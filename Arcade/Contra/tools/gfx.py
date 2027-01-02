#!/usr/bin/env python3
"""Graphics ROMs and PROMs <-> editable files, with byte-exact round trip.

usage: python3 -I tools/gfx.py extract     roms/ -> assets/ (indexed PNG sheets, PROM text)
       python3 -I tools/gfx.py build       assets/ -> build/ and compare with the ROMs

Format (gfx_8x8x4_packed_msb and ROM_LOAD16_BYTE in references/mame_contra.cpp): each 007121 has 512 KB, even bytes from the first ROM, odd bytes from the
second; a tile is 8x8 pixels, 32 bytes, 4 bytes per line, high nibble = left pixel. A 16x16 sprite is 4 tiles in a row: left top, right top, left bottom, right bottom.
Sheet: the picture is turned 90 degrees clockwise like the monitor of the cabinet, so figures stand upright. Before turning: 32 blocks of 4 tiles per line, 128 lines;
block n (= sprite code n) is at line n / 32, column n % 32. So in the PNG (2048 x 512) block n has its left edge at x = 2032 - 16 * (n / 32), upper edge at y = 16 * (n % 32).
PNG pixel value = the 4 bit pixel; the grey palette is only for viewing. (Derived from kicker/tools/gfx.py.)
"""
import os
import struct
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROMS, ASSETS, BUILD = (os.path.join(ROOT, d) for d in ("roms", "assets", "build"))
SHEETS = {"k007121_1": ("633e04.7d", "633e05.7f"), "k007121_2": ("633e06.16d", "633e07.16f")}
PROMS = {"prom_1_sprite": "633e08.10g", "prom_1_tile": "633e09.12g", "prom_2_sprite": "633f10.18g", "prom_2_tile": "633f11.20g"}
SIZE, WIDTH, HEIGHT = 0x80000, 2048, 512


def read(name):
    return open(os.path.join(ROMS, name), "rb").read()


def walk():
    """(PNG position, region offset, shift) of every pixel"""
    for off in range(SIZE):
        tile, line, col = off >> 5, off >> 2 & 7, off & 3
        block = tile >> 2
        x = (block & 31) * 16 + (tile & 1) * 8 + col * 2
        y = (block >> 5) * 16 + (tile >> 1 & 1) * 8 + line
        for i, shift in ((0, 4), (1, 0)):
            yield (x + i) * WIDTH + WIDTH - 1 - y, off, shift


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
    for sheet, files in SHEETS.items():
        region = bytearray(SIZE)
        region[0::2], region[1::2] = (read(f) for f in files)
        pixels = bytearray(WIDTH * HEIGHT)
        for pos, off, shift in walk():
            pixels[pos] = region[off] >> shift & 15
        png_write(os.path.join(ASSETS, sheet + ".png"), WIDTH, HEIGHT, pixels)
        print(f"{sheet}.png {WIDTH}x{HEIGHT} from {' + '.join(files)}")
    for name, f in PROMS.items():
        data = read(f)
        lines = [f"# {name} ({f}), {len(data)} bytes, index = palette bank or colour * 16 + pixel, 16 values per line"]
        lines += [" ".join(f"{b:02X}" for b in data[i:i + 16]) for i in range(0, len(data), 16)]
        open(os.path.join(ASSETS, name + ".hex"), "w").write("\n".join(lines) + "\n")


def check(name, got):
    os.makedirs(BUILD, exist_ok=True)
    open(os.path.join(BUILD, name), "wb").write(got)
    same = got == read(name)
    print(f"{name:12} {'IDENTICAL' if same else 'DIFFERENT'}")
    return same


def build():
    ok = True
    for sheet, files in SHEETS.items():
        width, height, pixels = png_read(os.path.join(ASSETS, sheet + ".png"))
        if (width, height) != (WIDTH, HEIGHT):
            sys.exit(f"{sheet}.png has the wrong size")
        region = bytearray(SIZE)
        for pos, off, shift in walk():
            region[off] |= pixels[pos] << shift
        for i, f in enumerate(files):
            ok &= check(f, bytes(region[i::2]))
    for name, f in PROMS.items():
        text = open(os.path.join(ASSETS, name + ".hex")).read().split("\n")
        ok &= check(f, bytes(int(v, 16) for line in text if not line.startswith("#") for v in line.split()))
    return ok


if __name__ == "__main__":
    if sys.argv[1:] == ["extract"]:
        extract()
    elif sys.argv[1:] == ["build"]:
        sys.exit(0 if build() else 1)
    else:
        sys.exit(__doc__)
