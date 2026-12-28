#!/usr/bin/env python3
"""Parts of snapshots next to each other, enlarged: crop.py OUT.png SCALE FILE:x:y:w:h ...  (dots of the picture; PC Engine files are reduced to dots)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import sheet
z = int(sys.argv[2]); out = []; 
for a in sys.argv[3:]:
    p, x, y, w, h = a.split(":"); x, y, w, h = map(int, (x, y, w, h)); W, H, r = sheet.read(p); f = 4 if W == 1088 else 1
    out.append([b"".join(bytes(l[((x + i) * f) * 3 + (3 if f > 1 else 0):((x + i) * f) * 3 + (6 if f > 1 else 3)]) * z for i in range(w)) + bytes(12) for l in r[y:y + h]])
rows = [b"".join(o[i] for o in out) for i in range(min(map(len, out))) for _ in range(z)]
sheet.write(sys.argv[1], len(rows[0]) // 3, len(rows), rows)
