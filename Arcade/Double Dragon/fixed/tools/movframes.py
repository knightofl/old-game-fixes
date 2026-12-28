#!/usr/bin/env python3
"""Take pictures out of runtime/mdfn/out.mov: movframes.py OUT.png COLUMNS FRAME...   (negative = every n-th frame)"""
import os, re, struct, sys, zlib
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, R + "/tools")
from shots import png
def decode(d):
    i, z = 8, b""
    while i < len(d):
        n = struct.unpack(">I", d[i:i + 4])[0]; t, b = d[i + 4:i + 8], d[i + 8:i + 8 + n]; i += 12 + n
        if t == b"IHDR": w, h, bd, ct = struct.unpack(">IIBB", b[:10])
        if t == b"IDAT": z += b
        if t == b"IEND": break
    r = zlib.decompress(z); bpp = {2: 3, 6: 4}[ct]; s = w * bpp; pv = bytearray(s); rows = []
    for y in range(h):
        f = r[y * (s + 1)]; l = bytearray(r[y * (s + 1) + 1:(y + 1) * (s + 1)])
        for x in range(s) if f else ():
            a = l[x - bpp] if x >= bpp else 0; b = pv[x]; c = pv[x - bpp] if x >= bpp else 0; e = a + b - c
            q = (0, a, b, (a + b) // 2, min((abs(e - a), 0, a), (abs(e - b), 1, b), (abs(e - c), 2, c))[2])[f]; l[x] = (l[x] + q) & 255
        pv = l; rows.append([bytes(l[k:k + 3]) for k in range(0, s, bpp)])
    return rows
d = open(R + "/runtime/mdfn/out.mov", "rb").read(); pos = [m.start() for m in re.finditer(b"\x89PNG\r\n\x1a\n", d)]
want = [int(x) for x in sys.argv[3:]]
if want[0] < 0: want = list(range(-want[0], len(pos), -want[0]))
im = [decode(d[pos[i]:]) for i in want if i < len(pos)]; print(len(pos), "frames; picture", len(im[0][0]), "x", len(im[0]))
if len(im[0][0]) == 1024: im = [[r[64:960:4] for r in i] for i in im]        # one pixel per dot, the 224 dots of the picture
cols = int(sys.argv[2]); w, h = len(im[0][0]), len(im[0]); out = []
for g in range(0, len(im), cols):
    for y in range(h): out.append([c for i in im[g:g + cols] for c in (i[y] + [b"\x40\x40\x40"] * w)[:w]] + [b"\0\0\0"] * w * (cols - len(im[g:g + cols])))
png(sys.argv[1], out)
