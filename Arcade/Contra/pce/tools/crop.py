#!/usr/bin/env python3
"""MAME의 PC 엔진 화면 사진(가로로 늘어난 것)을 224 x 240 점으로 되돌린다. 사용법: python3 -I pce/tools/crop.py 그림.png ... (제자리에서 바꾼다)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import sheet
for p in sys.argv[1:]:
    w, h, r = sheet.load(p)
    if w > 600: sheet.save(p, 224, h, [b"".join(l[x * 3:x * 3 + 3] for x in range(96, 992, 4)) for l in r])
