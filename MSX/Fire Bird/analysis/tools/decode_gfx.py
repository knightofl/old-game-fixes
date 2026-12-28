#!/usr/bin/env python3
"""Decode the ROM's graphics formats into a simulated VRAM and render PNGs.

Formats come from the IDA disassembly (see technical-notes.md).
Usage: python3 -I decode_gfx.py ROM OUTDIR
"""
import csv
import hashlib
import struct
import sys
import zlib
from pathlib import Path

SHA256 = "79bfdbbd0e9e6a6e6d49389339e02789538724fab0b8790ae0c52314887f05b3"
rom = b""
log = []  # (loader, file offset, packed bytes, vram dest, output bytes)


class Mem:
    """CPU view of three consecutive banks at 6000h/8000h/A000h."""

    def __init__(self, first_bank):
        self.first = first_bank

    def off(self, cpu):
        assert 0x6000 <= cpu < 0xC000, hex(cpu)
        return (self.first + (cpu - 0x6000) // 0x2000) * 0x2000 + (cpu & 0x1FFF)

    def b(self, cpu):
        return rom[self.off(cpu)]

    def w(self, cpu):
        return self.b(cpu) | self.b(cpu + 1) << 8


class Machine:
    def __init__(self):
        self.vram = bytearray(0x10000)
        self.colors = [0] * 8          # C500h
        self.attr = bytearray(256)     # C900h
        self.palette = [(0, 0, 0)] * 16

    def put(self, dest, data):
        assert dest + len(data) <= 0x10000, (hex(dest), len(data))
        self.vram[dest:dest + len(data)] = data

    # 4A8Dh: run-length stream
    def rle(self, mem, src, dest, tag="rle"):
        start, total, first = src, 0, dest
        while True:
            c = mem.b(src)
            src += 1
            if c == 0:
                break
            if c == 0x80:              # new VRAM address
                dest = mem.w(src)
                src += 2
                continue
            if c < 0x80:               # repeat next byte c times
                data = bytes([mem.b(src)]) * c
                src += 1
            else:                      # c & 7Fh literal bytes
                data = bytes(mem.b(src + i) for i in range(c & 0x7F))
                src += c & 0x7F
            self.put(dest, data)
            dest += len(data)
            total += len(data)
        log.append((tag, mem.off(start), src - start, first, total))

    # 4AB0h: sprite pattern script
    def script(self, mem, p):
        while (cmd := mem.b(p)) != 0xFF:
            p += 1
            if cmd == 0:               # RLE: src16, dst16
                self.rle(mem, mem.w(p), mem.w(p + 2), "script-rle")
                p += 4
            elif cmd == 1:             # mirrored 16x16 copy: vsrc16, n, vdst16
                vsrc, n, vdst = mem.w(p), mem.b(p + 2), mem.w(p + 3)
                self.put(vdst, mirror16(bytes(self.vram[vsrc:vsrc + 32 * n])))
                log.append(("script-mirror", mem.off(p - 1), 6, vdst, 32 * n))
                p += 5
            else:                      # raw: src16, len16, dst16
                src, n, dest = mem.w(p), mem.w(p + 2), mem.w(p + 4)
                self.put(dest, bytes(mem.b(src + i) for i in range(n)))
                log.append(("script-raw", mem.off(src), n, dest, n))
                p += 6

    # 4D3Fh: palette records {index, 0RRR0BBB, 00000GGG}
    def load_palette(self, mem, p):
        while (i := mem.b(p)) != 0xFF:
            rb, g = mem.b(p + 1), mem.b(p + 2)
            scale = lambda v: (v & 7) * 255 // 7
            self.palette[i & 15] = (scale(rb >> 4), scale(g), scale(rb))
            p += 3

    # 54CCh: background tile script, always read through banks 4-6
    def tiles(self, p, base_high, tag):
        mem = Mem(4)
        while (n := mem.b(p)) != 0:
            if n >= 0xFD:              # colour map for 1/2/3 bpp sources
                pairs = {0xFD: 4, 0xFE: 2, 0xFF: 1}[n]
                for i in range(pairs):
                    v = mem.b(p + 1 + i)
                    self.colors[2 * i:2 * i + 2] = [v >> 4, v & 15]
                p += 1 + pairs
                continue
            tile, attr = mem.b(p + 1), mem.b(p + 2)
            src, mode = mem.w(p + 3), mem.b(p + 5)
            for i in range(n):
                self.attr[(tile + i) & 0xFF] = attr
            kind, mirrored = mode >> 6, mode >> 5 & 1
            bpp = [4, 1, 2, 3][kind]
            count = n if bpp == 4 else min(n, 0x40)
            data = Mem(mode & 15)
            x, y = (tile & 31) * 4, (base_high + (tile >> 5) * 4) & 0xFF
            first = y << 8 | x
            for t in range(count):
                q = src + t * 8 * bpp
                px = []
                for row in range(8):
                    raw = [data.b(q + row * bpp + k) for k in range(bpp)]
                    if bpp == 4:
                        line = [v for byte in raw for v in (byte >> 4, byte & 15)]
                    else:
                        line = [self.colors[sum((raw[k] >> (7 - c) & 1) << k
                                                for k in range(bpp))]
                                for c in range(8)]
                    if mirrored:
                        line.reverse()
                    px.append(line)
                for row, line in enumerate(px):
                    self.put((y << 8 | x) + row * 128,
                             bytes(line[c] << 4 | line[c + 1] for c in range(0, 8, 2)))
                x += 4
                if x == 0x80:
                    x, y = 0, (y + 4) & 0xFF
            log.append((f"{tag}-{bpp}bpp{'-mirror' if mirrored else ''}",
                        data.off(src), count * 8 * bpp, first, count * 32))
            p += 6

    # 4ED7h: 1bpp glyphs expanded with a fg/bg colour byte
    def glyphs(self, mem, src, x, y, count, color):
        first = 0x8000 + y * 128 + x // 2
        for t in range(count):
            for row in range(8):
                bits = mem.b(src + t * 8 + row)
                line = [color & 15 if bits >> (7 - c) & 1 else color >> 4 for c in range(8)]
                self.put(0x8000 + (y + row) * 128 + x // 2,
                         bytes(line[c] << 4 | line[c + 1] for c in range(0, 8, 2)))
            x += 8
            if x == 256:
                x, y = 0, y + 8
        log.append(("glyph-1bpp", mem.off(src), count * 8, first, count * 32))


def mirror16(data):
    """4B1Bh: horizontal flip of 16x16 1bpp sprites (two 16-byte columns)."""
    rev = bytes(int(f"{v:08b}"[::-1], 2) for v in range(256))
    res = bytearray()
    for i in range(0, len(data), 32):
        res += data[i + 16:i + 32].translate(rev) + data[i:i + 16].translate(rev)
    return bytes(res)


def png(path, width, height, pixels):
    raw = b"".join(b"\0" + bytes(c for px in pixels[y * width:(y + 1) * width] for c in px)
                   for y in range(height))
    chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    path.write_bytes(b"\x89PNG\r\n\x1a\n"
                     + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
                     + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def upscale(width, height, pixels, k):
    return (width * k, height * k,
            [pixels[(y // k) * width + x // k] for y in range(height * k) for x in range(width * k)])


def tile_sheet(m):
    """VRAM 8000h-F7FFh: page 1, lines 256-495."""
    pix = []
    for byte in m.vram[0x8000:0xF800]:
        pix += [m.palette[byte >> 4], m.palette[byte & 15]]
    return 256, 240, pix


def sprite_sheet(m):
    """64 16x16 sprites from F800h, monochrome (colours live in a separate table)."""
    cols, cell = 8, 17
    w = h = cols * cell
    pix = [(40, 40, 90)] * (w * h)
    for s in range(64):
        base = 0xF800 + 32 * s
        ox, oy = s % cols * cell, s // cols * cell
        for y in range(16):
            row = m.vram[base + y] << 8 | m.vram[base + 16 + y]
            for x in range(16):
                pix[(oy + y) * w + ox + x] = (255, 255, 255) if row >> (15 - x) & 1 else (0, 0, 0)
    return w, h, pix


def load_rom(path):
    global rom
    rom = Path(path).read_bytes()
    assert hashlib.sha256(rom).hexdigest() == SHA256, "unexpected ROM"
    return rom


def area_info(area):  # table 6609h
    return rom[0x2609 + 3 * area: 0x2609 + 3 * area + 3]


def load_area(area):
    """Same order as the stage setup calls at 5D31h-5D5Ch."""
    stage, group, column = area_info(area)
    m = Machine()
    bank4, bank7, bank13 = Mem(4), Mem(7), Mem(13)
    # 5582h..: shared tile sets, then 5473h: per-group tile sets
    for p, high in ((0x63A3, 0xC8), (0x632C, 0x80), (0x6371, 0x80), (0x638A, 0x80)):
        m.tiles(p, high, "common")
    for p, high in ((0x63F9, 0xD8), (0x6423, 0xE0)):
        m.tiles(p, high, "common")
    if column != 3:
        m.tiles(0x6430, 0xA8, "common")
    m.tiles(0x61E9, 0xA0, "common")
    if group < 6:
        m.tiles(0x6271, 0x80, "common")
    m.tiles(bank4.w(0x6000 + 2 * group), 0x80, "area")
    # 55F9h: fill the sprite pattern table with a shared block
    for i in range(16):
        dest = 0xF800 + 0x80 * i
        m.put(dest, bytes(bank13.b(0x6000 + k) for k in range(0x50)))
        m.put(dest + 0x50, bytes(bank13.b(0x6088 + k) for k in range(0x30)))
    # 55A2h: palettes
    m.load_palette(bank4, 0x9D58)
    m.load_palette(bank4, bank4.w(0x9D77 + 2 * group))
    m.load_palette(bank4, bank4.w(0x9E2C + 2 * area))
    # 5647h: sprite patterns (common script, then the per-area list)
    m.script(bank7, 0x6030)
    types = []
    p = bank7.w(0x6000 + 2 * area)
    while (ident := bank7.b(p)) != 0xFF:
        pattern = bank7.b(p + 1)
        p += 2
        d = 0x6173 + 6 * ident
        otype, kind = bank7.b(d), bank7.b(d + 1)
        dest = 0xF800 + 8 * pattern
        if kind == 0:
            m.rle(bank7, bank7.w(d + 2), dest, "type-rle")
        elif kind not in (1, 0xFF):
            src, n = bank7.w(d + 2), bank7.w(d + 4)
            m.put(dest, bytes(bank7.b(src + i) for i in range(n)))
            log.append(("type-raw", bank7.off(src), n, dest, n))
        types.append((area, ident, otype, kind, pattern, f"{bank7.off(d):05X}"))
    return m, types


def main():
    load_rom(sys.argv[1])
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    all_types, seen_groups = [], set()
    for area in range(24):
        m, types = load_area(area)
        all_types += types
        png(out / f"sprites_area{area:02d}.png", *upscale(*sprite_sheet(m), 3))
        group = area_info(area)[1]
        if group not in seen_groups:
            seen_groups.add(group)
            png(out / f"tiles_group{group}.png", *upscale(*tile_sheet(m), 3))

    # title/HUD font (55DCh, 562Bh)
    m = Machine()
    m.load_palette(Mem(4), 0x9D58)
    m.palette[12] = (255, 255, 255)
    m.glyphs(Mem(13), 0x6158, 0, 0, 1, 0x00)
    m.glyphs(Mem(13), 0x6000, 0, 0x70, 0x2B, 0x0C)
    m.glyphs(Mem(13), 0x61B8, 0x80, 0x78, 0x36, 0x0C)
    png(out / "font.png", *upscale(*tile_sheet(m), 3))

    # non-stage screens: tile scripts loaded at 8000h (5469h with A=4) and script 604Ch.
    # Their own palettes are not traced; the area 0 palette is borrowed for viewing.
    area0, _ = load_area(0)
    for p in (0x62A5, 0x62D2, 0x6443, 0x6458, 0x6468):
        m = Machine()
        m.palette = area0.palette
        m.tiles(p, 0x80, "screen")
        png(out / f"tiles_screen_{p:04X}.png", *upscale(*tile_sheet(m), 3))
    # 5A84h (title): three layers = tile script + tile-number map in bank 13
    # (mapped 13-15), drawn over each other. Tile t comes from sheet position
    # ((t & 31) * 8, (t >> 5) * 8); 0 is skipped.
    pix = [(0, 0, 0)] * (256 * 192)
    for script, maps in (
            (0x6443, [(0x7640, 32, 18, 0, 0x28)]),
            (0x6458, [(0x79A0, 32, 18, 0, 0x28)]),
            (0x6468, [(0x7D00, 12, 4, 0x20, 0x08), (0x7D30, 9, 3, 0x88, 0x10)])):
        m = Machine()
        m.palette = area0.palette
        m.tiles(script, 0x80, "screen")
        for src, cols, rows, left, top in maps:
            for i in range(cols * rows):
                t = Mem(13).b(src + i)
                if not t:
                    continue
                for y in range(8):
                    for x in range(8):
                        at = 0x8000 + ((t >> 5) * 8 + y) * 128 + ((t & 31) * 8 + x) // 2
                        v = m.vram[at] >> 4 if x % 2 == 0 else m.vram[at] & 15
                        pix[(top + i // cols * 8 + y) * 256 + left + i % cols * 8 + x] = m.palette[v]
    png(out / "screen_title_5A84.png", *upscale(256, 192, pix, 3))

    m = Machine()
    m.script(Mem(7), 0x604C)
    png(out / "sprites_script_604C.png", *upscale(*sprite_sheet(m), 3))

    with open(out / "object_sprite_map.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["area", "descriptor_id", "object_type", "kind", "pattern", "descriptor_offset"])
        for a, i, t, k, p, o in all_types:
            w.writerow([a, f"{i:02X}", f"{t:02X}", k, f"{p:02X}", o])

    unique = sorted(set(log), key=lambda r: (r[1], r[3], r[0], r[2], r[4]))
    with open(out / "gfx_blocks.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["loader", "file_offset", "source_bytes", "vram_dest", "output_bytes"])
        for r in unique:
            w.writerow([r[0], f"{r[1]:05X}", r[2], f"{r[3]:04X}", r[4]])
    print("areas 24, blocks", len(unique), "type entries", len(all_types))
    # distinct RLE streams: end detection is consistent if streams abut without overlapping
    spans = sorted({(r[1], r[1] + r[2]) for r in unique if "rle" in r[0]})
    print("distinct rle streams", len(spans),
          "abutting", sum(a[1] == b[0] for a, b in zip(spans, spans[1:])),
          "partially overlapping", sum(a[1] > b[0] for a, b in zip(spans, spans[1:])),
          "outputs not x32", sum(r[4] % 32 != 0 for r in unique if "rle" in r[0]))
    covered = set()
    for r in unique:
        if r[0] != "script-mirror":
            covered.update(range(r[1], r[1] + r[2]))
    for bank in range(16):
        n = sum(1 for o in covered if o // 0x2000 == bank)
        if n:
            print(f"bank {bank:2d}: {n} source bytes read")


if __name__ == "__main__":
    main()
