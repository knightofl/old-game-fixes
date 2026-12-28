#!/usr/bin/env python3
"""Contact sheet of MAME PC Engine snapshots, reduced to one pixel per dot. usage: python3 -I tools/pce_sheet.py OUT.png COLS IN.png..."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import sheet
ims = []
for p in sys.argv[3:]:
    w, h, r = sheet.read(p); f = 4 if w == 1088 else 1
    ims.append([b"".join(bytes(l[x * 3:x * 3 + 3]) for x in range(1, w, f)) for l in r]); W = len(ims[-1][0]); H = h
cols = int(sys.argv[2]); rows = []
for i in range(0, len(ims), cols):
    for y in range(H): rows.append(b"".join(m[y] for m in ims[i:i + cols]) + bytes(W * (cols - len(ims[i:i + cols]))))
sheet.write(sys.argv[1], W // 3 * cols, len(rows), rows)
