#!/usr/bin/env python3
"""그래픽 ROM과 PROM <-> 편집할 수 있는 파일. 왕복하면 바이트 단위로 같다.

usage: python3 -I tools/gfx.py extract     rom/ -> assets/ (색인 PNG, PROM 텍스트)
       python3 -I tools/gfx.py build       assets/ -> build/, rom/과 비교

형식은 MAME konami/mikie.cpp의 gfx_layout을 따른다 (references/mame-mikie-hardware.md).
PNG의 픽셀 값 = 4비트 픽셀. 회색 팔레트는 보기용이다(실제 색은 PROM과 팔레트 뱅크로 정해진다).
그림은 ROM에 저장된 방향 그대로이며 실제 모니터는 270도 돌려 놓는다.
"""
import os
import struct
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROMS, ASSETS, BUILD = (os.path.join(ROOT, d) for d in ("rom", "assets", "build"))

CHAR = dict(size=8, stride=32, xs=[x * 4 for x in range(8)], ys=[y * 32 for y in range(8)], cols=32,
            planes=lambda half: (0, 1, 2, 3), regs=1, first=0)
SPRITE = dict(size=16, stride=128, xs=[b + i for b in (256, 128, 0, 384) for i in range(4)],
              ys=[y * 16 for y in range(8)] + [y * 16 for y in range(32, 40)], cols=16,
              planes=lambda half: (0, 4, half, half + 4), regs=2, first=0)
SPRITE2 = dict(SPRITE, first=8)     # 둘째 뱅크는 홀수 바이트

SPR = ["001.f1", "003.f3", "005.h1", "007.h3"]
SPR_J = ["mikiej/q01.f1", "mikiej/q03.f3", "mikiej/q05.h1", "mikiej/q07.h3"]
SPR_K = ["mikiej/q01.f1", "mikiek/q03.f3", "mikiej/q05.h1", "mikiek/q07.h3"]
SPR_HS = ["mikiehs/i01.f1", "mikiehs/i03.f3", "mikiehs/i05.h1", "mikiehs/i07.h3"]
# 시트 이름 -> 영역을 이루는 ROM 파일, (레이아웃, PNG 이름) 목록
SHEETS = {
    "mikie": [(["o11.8i"], [(CHAR, "tiles")]), (SPR, [(SPRITE, "sprites_a"), (SPRITE2, "sprites_b")])],
    "mikiej": [(["mikiej/q11.8i"], [(CHAR, "tiles")]), (SPR_J, [(SPRITE, "sprites_a"), (SPRITE2, "sprites_b")])],
    "mikiek": [(["mikiek/q11.8i"], [(CHAR, "tiles")]), (SPR_K, [(SPRITE, "sprites_a"), (SPRITE2, "sprites_b")])],
    "mikiehs": [(["mikiehs/l11.8i"], [(CHAR, "tiles")]), (SPR_HS, [(SPRITE, "sprites_a"), (SPRITE2, "sprites_b")])],
}
PROMS = {"palette_red": "d19.1i", "palette_green": "d21.3i", "palette_blue": "d20.2i",
         "char_lookup": "d22.12h", "sprite_lookup": "d18.f9"}


def read(name):
    return open(os.path.join(ROMS, name), "rb").read()


def pixels(layout, region_len):
    """(PNG 위치, [(바이트, 비트 마스크) x 4]) - 상위 평면부터"""
    size, cols, width = layout["size"], layout["cols"], layout["cols"] * layout["size"]
    planes = layout["planes"](region_len * 4)
    for t in range(region_len // layout["regs"] // layout["stride"]):
        for y in range(size):
            for x in range(size):
                base = layout["first"] + t * layout["stride"] * 8 + layout["xs"][x] + layout["ys"][y]
                yield ((t // cols * size + y) * width + t % cols * size + x,
                       [((base + p) >> 3, 0x80 >> (base + p & 7)) for p in planes])


def dims(layout, region_len):
    count = region_len // layout["regs"] // layout["stride"]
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
    for game, regions in SHEETS.items():
        os.makedirs(os.path.join(ASSETS, game), exist_ok=True)
        for files, sheets in regions:
            region = b"".join(read(f) for f in files)
            for layout, sheet in sheets:
                width, height = dims(layout, len(region))
                out = bytearray(width * height)
                for pos, bits in pixels(layout, len(region)):
                    v = 0
                    for off, mask in bits:
                        v = v << 1 | bool(region[off] & mask)
                    out[pos] = v
                png_write(os.path.join(ASSETS, game, sheet + ".png"), width, height, out)
                print(f"{game}/{sheet}.png {width}x{height} <- {' + '.join(files)}")
    for name, f in PROMS.items():
        data = read(f)
        lines = [f"# {name} ({f}), 256 x 4비트, 한 줄에 16개"]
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
    for game, regions in SHEETS.items():
        for files, sheets in regions:
            sizes = [len(read(f)) for f in files]
            region = bytearray(sum(sizes))
            for layout, sheet in sheets:
                width, height, px = png_read(os.path.join(ASSETS, game, sheet + ".png"))
                if (width, height) != dims(layout, len(region)):
                    sys.exit(f"{game}/{sheet}.png has the wrong size")
                for pos, bits in pixels(layout, len(region)):
                    for i, (off, mask) in enumerate(bits):
                        if px[pos] & (8 >> i):
                            region[off] |= mask
            at = 0
            for f, n in zip(files, sizes):
                ok &= check(f, bytes(region[at:at + n]))
                at += n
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
