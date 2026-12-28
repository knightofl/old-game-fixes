#!/usr/bin/env python3
"""Contact sheet of 8-bit RGB PNGs. usage: python3 -I tools/sheet.py OUT.png COLS IN.png..."""
import struct, sys, zlib
def read(p):
    b = open(p, "rb").read(); i, z = 8, b""
    while i < len(b):
        n, t = struct.unpack(">I4s", b[i:i+8]); d = b[i+8:i+8+n]; i += 12 + n
        if t == b"IHDR": w, h, bd, ct = struct.unpack(">IIBB", d[:10]); assert (bd, ct) == (8, 2)
        if t == b"IDAT": z += d
    r, s, prev, out = zlib.decompress(z), w*3, bytearray(w*3), []
    for y in range(h):
        f, l = r[y*(s+1)], bytearray(r[y*(s+1)+1:(y+1)*(s+1)])
        for x in range(s):
            a = l[x-3] if x > 2 else 0; u = prev[x]; c = prev[x-3] if x > 2 else 0
            if f == 1: l[x] = l[x]+a & 255
            elif f == 2: l[x] = l[x]+u & 255
            elif f == 3: l[x] = l[x]+(a+u >> 1) & 255
            elif f == 4:
                q = a+u-c; pa, pb, pc = abs(q-a), abs(q-u), abs(q-c)
                l[x] = l[x]+(a if pa <= pb and pa <= pc else u if pb <= pc else c) & 255
        out.append(bytes(l)); prev = l
    return w, h, out
def write(p, w, h, rows):
    k = lambda t, d: struct.pack(">I", len(d))+t+d+struct.pack(">I", zlib.crc32(t+d))
    open(p, "wb").write(b"\x89PNG\r\n\x1a\n"+k(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
        + k(b"IDAT", zlib.compress(b"".join(b"\0"+r for r in rows)))+k(b"IEND", b""))
if __name__ == "__main__":
    out, cols, ims = sys.argv[1], int(sys.argv[2]), [read(p) for p in sys.argv[3:]]
    w, h = ims[0][:2]; rows = []
    for i in range(0, len(ims), cols):
        g = ims[i:i+cols]
        for y in range(h): rows.append(b"".join(m[2][y] for m in g)+bytes(w*3*(cols-len(g))))
    write(out, w*cols, len(rows), rows)
