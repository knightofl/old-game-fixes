#!/usr/bin/env python3
"""Contact sheet of raw screen dumps (tools/mame/shot.lua): shots.py OUT.png COLUMNS PATTERN...
Arcade dumps are turned upright; PC Engine dumps are reduced to one pixel per dot and cut to the 224 x 240 picture."""
import glob, os, struct, sys, zlib
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/"
def load(p):
    d = open(p, "rb").read(); h = d.index(b"\n"); w, n = map(int, d[:h].split()); d = d[h + 1:]
    rows = [[d[4 * (y * w + x):4 * (y * w + x) + 3][::-1] for x in range(w)] for y in range(n)]
    if (w, n) == (256, 224): rows = [[rows[n - 1 - x][y] for x in range(n)] for y in range(w)]
    elif w > 1000: rows = [r[PX:PX + 224 * 4:4] for r in rows]
    return rows
PX = int(os.environ.get("PX", "96"))
def png(p, rows):
    w = len(rows[0]); raw = b"".join(b"\0" + b"".join(r) for r in rows)
    ch = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    open(p, "wb").write(b"\x89PNG\r\n\x1a\n" + ch(b"IHDR", struct.pack(">IIBBBBB", w, len(rows), 8, 2, 0, 0, 0)) + ch(b"IDAT", zlib.compress(raw)) + ch(b"IEND", b""))
if __name__ == "__main__":
    out, cols = sys.argv[1], int(sys.argv[2]); im = [load(f) for a in sys.argv[3:] for f in sorted(glob.glob(R + "shots/" + a))]
    w, h = max(len(i[0]) for i in im), max(len(i) for i in im); print(len(im), "pictures", {(len(i[0]), len(i)) for i in im})
    k = b"\x40\x40\x40"; rows = []
    for g in range(0, len(im), cols):
        q = im[g:g + cols]
        for y in range(h): rows.append([c for i in q for c in ((i[y] if y < len(i) else []) + [k] * w)[:w] + [k] * 4] + [k] * ((cols - len(q)) * (w + 4)))
    png(out, rows)
