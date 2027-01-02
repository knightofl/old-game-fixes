#!/usr/bin/env python3
"""연속으로 찍은 두 기계의 사진에서 가장 잘 맞는 짝과 이동량을 찾는다. 사용법: framematch.py 아케이드폴더 PCE폴더"""
import sys, os, glob
from collections import Counter
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import shots
A, B = ([[[tuple(p) for p in l] for l in shots.load(f)] for f in sorted(glob.glob(d + "/*/*.png"))] for d in sys.argv[1:3])
LINES = [(y, y + 16) for y in range(24, 238)] + [(y, y + 8) for y in range(16)]     # 방(나누는 줄 24부터), 그 위의 표시판
if "text" in sys.argv: LINES = [(y, y) for y in range(8)] + [(y, y + 16) for y in range(8, 238)]      # 글자 화면이면 맨 위까지
def bad(a, b, dx=0, dy=0): return [(x, y) for y, v in LINES for x in range(3, 221) if any(abs(p - q) > 40 for p, q in zip(a[v + dy][x + dx], b[y][x]))]
for i, a in enumerate(A):
    r = sorted((len(bad(a, b)), j - i) for j, b in enumerate(B) if abs(j - i) < 5)[:3]; j = i + r[0][1]
    c = Counter((x // 16 * 16, y // 16 * 16) for x, y in bad(a, B[j])).most_common(4)
    print(i, r, c)
