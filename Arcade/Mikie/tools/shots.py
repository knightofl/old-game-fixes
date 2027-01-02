#!/usr/bin/env python3
"""화면 사진을 가로로 이어 붙인다. PC 엔진 사진(가로 1088)은 224 x 240으로 줄인다. 사용법: python3 tools/shots.py 출력.png 배율 파일 ..."""
import struct, sys, zlib, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.dirname(os.path.abspath(__file__)) + "/pngcrop.py").read().rsplit("main()", 1)[0]; ns = {}; exec(src, ns)
X0 = int(os.environ.get("PCE_X", "96")); Y0 = int(os.environ.get("PCE_Y", "0"))
def load(p):
    r = ns["load"](p)
    if len(r[0]) == 1088: r = [[l[X0 + 4 * x] for x in range(224)] for l in r[Y0:Y0 + 240]]
    return r
if __name__ == "__main__":
    out, sc = sys.argv[1], int(sys.argv[2]); im = [load(p) for p in sys.argv[3:]]; H = max(map(len, im)); raw = b""
    for y in range(H):
        line = b"".join((b"".join(p * sc for p in t[y]) if y < len(t) else b"\x40\x40\x40" * sc * len(t[0])) + b"\xff\0\xff" * 2 for t in im); raw += (b"\0" + line) * sc
    ch = lambda t, b: struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b))
    open(out, "wb").write(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">IIBBBBB", len(line) // 3, H * sc, 8, 2, 0, 0, 0)) + ch(b"IDAT", zlib.compress(raw)) + ch(b"IEND", b""))
