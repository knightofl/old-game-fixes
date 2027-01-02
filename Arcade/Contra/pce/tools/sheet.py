#!/usr/bin/env python3
"""PNG 여러 장을 한 장으로 모은다. 사용법: python3 -I pce/tools/sheet.py 출력.png 열수 배율 그림.png ... (표준 라이브러리만 사용)"""
import struct, sys, zlib
def load(p):
    d = open(p, "rb").read(); i = 8; z = b""; pal = None
    while i < len(d):
        n = struct.unpack(">I", d[i:i + 4])[0]; t = d[i + 4:i + 8]; b = d[i + 8:i + 8 + n]; i += 12 + n
        if t == b"IHDR": w, h, bd, ct = struct.unpack(">IIBB", b[:10])
        elif t == b"PLTE": pal = b
        elif t == b"IDAT": z += b
    ch = {0: 1, 2: 3, 3: 1, 6: 4}[ct]; r = zlib.decompress(z); st = w * ch; prev = bytearray(st); out = []
    assert bd == 8
    for y in range(h):
        f = r[y * (st + 1)]; l = bytearray(r[y * (st + 1) + 1:(y + 1) * (st + 1)])
        for x in range(st):
            a = l[x - ch] if x >= ch else 0; b = prev[x]; c = prev[x - ch] if x >= ch else 0
            if f == 1: l[x] = l[x] + a & 255
            elif f == 2: l[x] = l[x] + b & 255
            elif f == 3: l[x] = l[x] + (a + b >> 1) & 255
            elif f == 4: q = a + b - c; pa, pb, pc = abs(q - a), abs(q - b), abs(q - c); l[x] = l[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c) & 255
        prev = l
        out.append(b"".join(bytes(pal[3 * v:3 * v + 3]) for v in l) if ct == 3 else b"".join(bytes([v] * 3) for v in l) if ct == 0 else bytes(l) if ct == 2 else b"".join(bytes(l[4 * x:4 * x + 3]) for x in range(w)))
    return w, h, out
def save(p, w, h, rows):
    c = lambda t, b: struct.pack(">I", len(b)) + t + b + struct.pack(">I", zlib.crc32(t + b))
    open(p, "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + c(b"IDAT", zlib.compress(b"".join(b"\0" + r for r in rows))) + c(b"IEND", b""))
if __name__ == "__main__":
    out, n, z = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); im = [load(p) for p in sys.argv[4:]]; W = max(i[0] for i in im) + 4; H = max(i[1] for i in im) + 4; R = []
    for a in range(0, len(im), n):
        for y in range(H):
            l = b"".join((i[2][y] if y < i[1] else b"\x40" * (3 * i[0])) + b"\x40" * (3 * (W - i[0])) for i in im[a:a + n]).ljust(3 * W * n, b"\x40")
            if z > 1: l = b"".join(l[k:k + 3] * z for k in range(0, len(l), 3))
            R += [l] * z
    save(out, len(R[0]) // 3, len(R), R)
