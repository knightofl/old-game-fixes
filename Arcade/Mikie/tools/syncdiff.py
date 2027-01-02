#!/usr/bin/env python3
"""두 기계의 상태 기록을 견준다. 사용법: python3 tools/syncdiff.py 아케이드TAG PCE_TAG   (N = 보일 줄 수)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/pce/tools")
import arcade
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/log/"; g = arcade.Gen(); names = g.g if False else g.ram_names()
A, B = (open(R + t + ".sync", "rb").read() for t in sys.argv[1:3]); n = min(len(A), len(B)) // 4096
inv = {}
for k, a in names.items(): inv.setdefault(a, k)
def nm(a):
    b = max((x for x in inv if x <= a and a - x < 64), default=None); return "" if b is None else inv[b] + (f"+{a - b}" if a != b else "")
SKIP = set(range(0x3700 + 0x68, 0x3800))        # 아케이드의 스택
SKIP |= {int(x, 16) for x in os.environ.get("SKIP", "").split()}
first = {}; cnt = {}
for i in range(n):
    a, b = A[i * 4096:i * 4096 + 4096], B[i * 4096:i * 4096 + 4096]
    if a == b: continue
    for j in range(4096):
        if a[j] != b[j]:
            q = 0x2800 + j
            if q in SKIP: continue
            if q not in first: first[q] = (i, a[j], b[j])
            cnt[q] = cnt.get(q, 0) + 1
print("프레임", n, "다른 주소", len(first))
for q, (i, x, y) in sorted(first.items(), key=lambda v: v[1][0])[:int(os.environ.get("N", 30))]: print(f"{i:6d} {q:04X} {x:02X} {y:02X}  x{cnt[q]}  {nm(q)}")
