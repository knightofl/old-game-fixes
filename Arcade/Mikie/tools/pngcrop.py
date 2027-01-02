#!/usr/bin/env python3
"""화면 PNG에서 일부를 잘라 확대하고 가로로 이어 붙인다 (외부 라이브러리 없음).

usage: python3 -I tools/pngcrop.py 출력.png 배율 파일:x,y,w,h [파일:x,y,w,h ...]     높이는 모두 같아야 한다
"""
import struct
import sys
import zlib


def load(path):
    d = open(path, "rb").read()
    at, idat, plte = 8, b"", None
    while at < len(d):
        n, t = struct.unpack(">I4s", d[at:at + 8])
        b = d[at + 8:at + 8 + n]
        if t == b"IHDR":
            w, h, depth, kind = struct.unpack(">IIBB", b[:10])
        elif t == b"PLTE":
            plte = b
        elif t == b"IDAT":
            idat += b
        at += 12 + n
    assert depth == 8 and kind in (2, 3, 6), (depth, kind)
    bpp = {2: 3, 3: 1, 6: 4}[kind]
    raw, rows, prev = zlib.decompress(idat), [], bytes(w * bpp)
    for y in range(h):
        f, line = raw[y * (w * bpp + 1)], bytearray(raw[y * (w * bpp + 1) + 1:(y + 1) * (w * bpp + 1)])
        for i in range(len(line)):
            a = line[i - bpp] if i >= bpp else 0
            u, c = prev[i], prev[i - bpp] if i >= bpp else 0
            p = a + u - c
            pa, pb, pc = abs(p - a), abs(p - u), abs(p - c)
            line[i] = line[i] + (0, a, u, (a + u) // 2, a if pa <= pb and pa <= pc else u if pb <= pc else c)[f] & 255
        prev = line
        rows.append([plte[3 * v:3 * v + 3] if kind == 3 else bytes(line[x * bpp:x * bpp + 3]) for x, v in enumerate(line[::bpp])])
    return rows


def main():
    out, scale = sys.argv[1], int(sys.argv[2])
    tiles = []
    for arg in sys.argv[3:]:
        path, box = arg.rsplit(":", 1)
        x, y, w, h = map(int, box.split(","))
        tiles.append([r[x:x + w] for r in load(path)[y:y + h]])
    raw = b""
    for y in range(len(tiles[0])):
        line = b"".join(b"".join(p * scale for p in t[y]) + b"\xff\0\xff" * 2 for t in tiles)
        raw += (b"\0" + line) * scale
    w = (len(line)) // 3
    ch = lambda t, b: struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b))
    open(out, "wb").write(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">IIBBBBB", w, len(tiles[0]) * scale, 8, 2, 0, 0, 0))
                          + ch(b"IDAT", zlib.compress(raw)) + ch(b"IEND", b""))


main()
