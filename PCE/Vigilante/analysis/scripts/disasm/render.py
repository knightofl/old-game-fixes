"""Draw the graphics straight from the ROM with the formats documented in the source (no emulator involved).

usage: python3 -I render.py maps              -> analysis/phase6/gfx/map_stage<n>.png
       python3 -I render.py anims [set]       -> analysis/phase6/gfx/anim_bank<n>_<record>.png, one strip per animation record
       python3 -I render.py strip out.png set bank:record[+base] ...    several records below each other, with boxes
"""
import pathlib
import struct
import sys
import zlib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen  # noqa: E402
import data  # noqa: E402
from boxes import box, frames, rd, w  # noqa: E402

ROM = gen.ROM
OUT = gen.PH6 / "gfx"
w16 = data.w16


def write_png(path, rows):
    h, wd = len(rows), len(rows[0])
    raw = b"".join(b"\0" + bytes(v for px in r for v in px) for r in rows)
    ck = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + ck(b"IHDR", struct.pack(">IIBBBBB", wd, h, 8, 2, 0, 0, 0))
                     + ck(b"IDAT", zlib.compress(raw, 9)) + ck(b"IEND", b""))


def palette(n):
    res = []
    for i in range(16):
        c = w16(ROM, 0x5E000 + 0xE70 + 32 * n + 2 * i)
        g, r, b = c >> 6 & 7, c >> 3 & 7, c & 7
        res.append((r * 255 // 7, g * 255 // 7, b * 255 // 7))
    return res


def palette_set(base, n):
    return [palette(ROM[0x5E000 + base - 0xC000 + 16 * n + i]) for i in range(16)]


def unpack_tiles(o, count):
    """sub_00_EEF1: per 8 bytes a flag byte, MSB first; 1 = literal follows, 0 = repeat previous byte (0 at the start)."""
    res = []
    for _ in range(count):
        t = bytearray()
        for _ in range(4):
            flags, prev = ROM[o], 0
            o += 1
            for b in range(8):
                if flags >> (7 - b) & 1:
                    prev = ROM[o]
                    o += 1
                t.append(prev)
        res.append(bytes(t))
    return res


def stage_map(st):
    tiles = {0x80 + i: t for i, t in enumerate(unpack_tiles(0x40000, 0x50))}
    o = 0x0F9F + 5 * st
    src = (0x20 + (w16(ROM, o) >> 13 & 7) + ROM[o + 4]) * 0x2000 + (w16(ROM, o) & 0x1FFF)
    tiles.update({0xD0 + i: t for i, t in enumerate(unpack_tiles(src, w16(ROM, o + 2)))})
    pals = palette_set(0xCD60, ROM[0x0CAF + 2 * st])
    hdr = data.main_off(w16(ROM, data.main_off(0x6F6C) + 2 * st))
    meta = 0x16000 + w16(ROM, hdr + 8)
    m = 0x5E000 + w16(ROM, 0x0B26 + 2 * st) - 0xC000
    img = [[(0, 0, 0)] * (56 * 32) for _ in range(6 * 32)]
    for col in range(56):
        for row in range(6):
            mt = meta + 32 * w16(ROM, m + 12 * col + 2 * row)
            for k in range(16):
                e = w16(ROM, mt + 2 * k)
                t, pal = tiles.get((e & 0xFFF) + 0x50), pals[e >> 12]
                if t is None:
                    continue
                for y in range(8):
                    p = (t[2 * y], t[2 * y + 1], t[16 + 2 * y], t[17 + 2 * y])
                    for x in range(8):
                        c = sum((p[i] >> (7 - x) & 1) << i for i in range(4))
                        img[row * 32 + k // 4 * 8 + y][col * 32 + k % 4 * 8 + x] = pal[c] if c else pals[0][0]
    return img


def cell(n):
    o = 0x1A000 + 96 * n
    planes = [[w16(ROM, o + 32 * p + 2 * y) for y in range(16)] for p in range(3)]
    return [[sum((planes[p][y] >> (15 - x) & 1) << p for p in range(3)) for x in range(16)] for y in range(16)]


# banks 7 animations of the grabbing enemies use patterns that stay in VRAM: pattern -> cell through the sprite load lists
def vram_cells(stage):
    res, o = {}, w16(ROM, 0x0E37 + 2 * stage) - 0xE000
    while w16(ROM, o):
        rows, src, vram, add = w16(ROM, o), w16(ROM, o + 2), w16(ROM, o + 4), ROM[o + 6]
        start = (0x0D + (src >> 13 & 7) + add) * 0x2000 + (src & 0x1FFF)
        for i in range(rows):
            res[(vram - 0x4000) // 64 + i] = (start + 96 * i - 0x1A000) / 96
        o += 7
    return res


BASE = {6: 0x40, 7: 0x11B, 8: 0x304, 9: 0x304}
s8 = lambda v: v - 256 if v > 127 else v
W, H, FX, FY = 128, 112, 64, 92          # frame window, position of the feet


def draw_frame(bank, rec, i, pals, base, stage=None):
    img = [[(40, 44, 60)] * W for _ in range(H)]
    p = w(bank, rec + 1 + 2 * i)
    n = rd(bank, p) & 0x1F
    vram = vram_cells(stage) if stage is not None else None
    for k in reversed(range(n)):
        q = p + 1 + 6 * k
        y0, x0 = s8(rd(bank, q)), s8(rd(bank, q + 1))
        pat, attr = w(bank, q + 2) + base, w(bank, q + 4)
        if vram is not None:
            pat = vram.get(pat)
            if pat is None or pat != int(pat):
                continue
            pat = int(pat)
        if 0x1A000 + 96 * pat + 96 > 0x40000:
            continue
        c, pal = cell(pat), pals[attr & 15]
        for y in range(16):
            for x in range(16):
                v = c[15 - y if attr & 0x8000 else y][15 - x if attr & 0x0800 else x]
                X, Y = FX + x0 + x, FY + y0 + y
                if v and 0 <= X < W and 0 <= Y < H:
                    img[Y][X] = pal[v]
    for a, colour in zip(frames(bank, rec)[i][1], ((80, 255, 80), (255, 60, 60))):
        dx, bw, dy, bh = box(bank, a)
        if not bw or not bh:
            continue
        l, r, t, b = FX + dx - bw // 2, FX + dx + bw // 2, FY - dy - bh // 2, FY - dy + bh // 2
        for X in range(l, r + 1):
            for Y in (t, b):
                if 0 <= X < W and 0 <= Y < H:
                    img[Y][X] = colour
        for Y in range(t, b + 1):
            for X in (l, r):
                if 0 <= X < W and 0 <= Y < H:
                    img[Y][X] = colour
    for X in range(W):
        if img[FY][X] == (40, 44, 60):
            img[FY][X] = (70, 74, 96)
    return img


def strip(bank, rec, pals, base=None, cols=8, stage=None):
    n = len(frames(bank, rec))
    ims = [draw_frame(bank, rec, i, pals, BASE[bank] if base is None else base, stage) for i in range(n)]
    ims += [[[(20, 20, 24)] * W for _ in range(H)]] * (cols - n)
    return [sum((im[y] for im in ims[:cols]), []) for y in range(H)]


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    what = sys.argv[1]
    if what == "maps":
        for st in range(5):
            write_png(OUT / f"map_stage{st + 1}.png", stage_map(st))
    elif what == "strip":
        pals, rows = palette_set(0xCDF0, int(sys.argv[3])), []
        for a in sys.argv[4:]:
            bank, rec = a.split(":")
            rec, _, base = rec.partition("+")
            stage = None
            if base.startswith("v"):                       # patterns preloaded in VRAM
                stage, base = 0, base[1:]
            rows += strip(int(bank), int(rec, 16), pals, int(base, 16) if base else None, stage=stage) + [[(255, 255, 255)] * (W * 8)]
        write_png(pathlib.Path(sys.argv[2]), rows)
