#!/usr/bin/env python3
"""Graphics ROMs and PROMs <-> editable files, with byte-exact round trip.

usage: python3 -I tools/gfx.py extract     roms/ -> assets/ (indexed PNG sheets, PROM text)
       python3 -I tools/gfx.py build       assets/ -> build/ and compare with roms/

Formats follow MAME's gfx_layout for konami/shaolins.cpp (references/mame-shaolins-hardware.md):
4 bits per pixel, planes (most significant first) {half+4, half+0, 4, 0}, MSB-first bit numbering.
PNG pixel value = the 4 bit pixel; the grey palette is only for viewing (real colours depend on
the lookup PROMs and the palette bank).
"""
import os
import struct
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROMS, ASSETS, BUILD = (os.path.join(ROOT, d) for d in ("roms", "assets", "build"))

CHAR = dict(size=8, stride=16, xs=[0, 1, 2, 3, 64, 65, 66, 67], ys=[y * 8 for y in range(8)], cols=32)
SPRITE = dict(size=16, stride=64,
              xs=[b + i for b in (0, 64, 128, 192) for i in range(4)],
              ys=[y * 8 for y in range(8)] + [y * 8 for y in range(32, 40)], cols=16)

# sheet name -> (layout, ROM files forming the region in order)
SHEETS = {
    "tiles": (CHAR, ["477k06.a10", "477k07.a11"]),
    "tiles_shaolins": (CHAR, ["shaolinb/6.i1", "shaolins/477j07.a11"]),
    "sprites": (SPRITE, ["477k02.h15", "477k01.h14"]),
    "sprites_bootleg": (SPRITE, ["shaolinb/2.m8", "shaolinb/1.l8"]),
}
PROMS = {
    "palette_red": "477j10.a12", "palette_green": "477j11.a13", "palette_blue": "477j12.a14",
    "char_lookup": "477j09.b8", "sprite_lookup": "477j08.f16",
}


def read(name):
    return open(os.path.join(ROMS, name), "rb").read()


def pixel_bits(layout, region_len, tile, x, y):
    """(byte offset, mask) of the 4 planes of one pixel, most significant plane first"""
    half = region_len * 4  # bits
    base = tile * layout["stride"] * 8 + layout["xs"][x] + layout["ys"][y]
    for plane in (half + 4, half, 4, 0):
        bit = base + plane
        yield bit >> 3, 0x80 >> (bit & 7)


def walk(layout, region_len):
    size, cols = layout["size"], layout["cols"]
    count = region_len // 2 // layout["stride"]
    width, height = cols * size, (count + cols - 1) // cols * size
    for t in range(count):
        for y in range(size):
            for x in range(size):
                pos = (t // cols * size + y) * width + t % cols * size + x
                yield pos, list(pixel_bits(layout, region_len, t, x, y))
    return width, height


def dims(layout, region_len):
    count = region_len // 2 // layout["stride"]
    return layout["cols"] * layout["size"], (count + layout["cols"] - 1) // layout["cols"] * layout["size"]


def png_write(path, width, height, pixels):
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))
    raw = b"".join(b"\0" + bytes(pixels[y * width:(y + 1) * width]) for y in range(height))
    pal = b"".join(bytes([i * 17] * 3) for i in range(16))
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 3, 0, 0, 0))
                           + chunk(b"PLTE", pal) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def png_read(path):
    data = open(path, "rb").read()
    pos, idat, head = 8, b"", None
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        tag, body = data[pos + 4:pos + 8], data[pos + 8:pos + 8 + n]
        pos += 12 + n
        if tag == b"IHDR":
            head = struct.unpack(">IIBBBBB", body)
        elif tag == b"IDAT":
            idat += body
    width, height, depth, ctype, _, _, interlace = head
    if (depth, ctype, interlace) != (8, 3, 0):
        sys.exit(f"{path}: need a non-interlaced 8 bit indexed PNG")
    raw, prev, out = zlib.decompress(idat), bytearray(width), bytearray()
    for y in range(height):
        kind = raw[y * (width + 1)]
        row = bytearray(raw[y * (width + 1) + 1:(y + 1) * (width + 1)])
        for x in range(width):
            a = row[x - 1] if x else 0
            b, c = prev[x], prev[x - 1] if x else 0
            if kind == 1:
                row[x] = (row[x] + a) & 255
            elif kind == 2:
                row[x] = (row[x] + b) & 255
            elif kind == 3:
                row[x] = (row[x] + (a + b) // 2) & 255
            elif kind == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                row[x] = (row[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        out += row
        prev = row
    if max(out) > 15:
        sys.exit(f"{path}: pixel index above 15")
    return width, height, out


def extract():
    os.makedirs(ASSETS, exist_ok=True)
    for sheet, (layout, files) in SHEETS.items():
        region = b"".join(read(f) for f in files)
        width, height = dims(layout, len(region))
        pixels = bytearray(width * height)
        for pos, bits in walk(layout, len(region)):
            v = 0
            for off, mask in bits:
                v = v << 1 | bool(region[off] & mask)
            pixels[pos] = v
        png_write(os.path.join(ASSETS, sheet + ".png"), width, height, pixels)
        print(f"{sheet}.png {width}x{height} from {' + '.join(files)}")
    for name, f in PROMS.items():
        data = read(f)
        lines = [f"# {name} ({f}), 256 x 4 bit, 16 values per line"]
        lines += [" ".join(f"{b:02X}" for b in data[i:i + 16]) for i in range(0, len(data), 16)]
        open(os.path.join(ASSETS, name + ".hex"), "w").write("\n".join(lines) + "\n")


def check(name, got):
    path = os.path.join(BUILD, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "wb").write(got)
    same = got == read(name)
    print(f"{name:22} {'OK' if same else 'DIFF'}")
    return same


def build():
    ok = True
    for sheet, (layout, files) in SHEETS.items():
        sizes = [len(read(f)) for f in files]
        total = sum(sizes)
        width, height, pixels = png_read(os.path.join(ASSETS, sheet + ".png"))
        if (width, height) != dims(layout, total):
            sys.exit(f"{sheet}.png has the wrong size")
        region = bytearray(total)
        for pos, bits in walk(layout, total):
            for i, (off, mask) in enumerate(bits):
                if pixels[pos] & (8 >> i):
                    region[off] |= mask
        at = 0
        for f, n in zip(files, sizes):
            ok &= check(f, bytes(region[at:at + n]))
            at += n
    for name, f in PROMS.items():
        text = open(os.path.join(ASSETS, name + ".hex")).read().split("\n")
        ok &= check(f, bytes(int(v, 16) for line in text if not line.startswith("#") for v in line.split()))
    # bootleg character ROM 7.j1 is 477j07 written twice (16K part instead of 8K)
    ok &= check("shaolinb/7.j1", open(os.path.join(BUILD, "shaolins/477j07.a11"), "rb").read() * 2)
    return ok


if __name__ == "__main__":
    if sys.argv[1:] == ["extract"]:
        extract()
    elif sys.argv[1:] == ["build"]:
        sys.exit(0 if build() else 1)
    else:
        sys.exit(__doc__)
