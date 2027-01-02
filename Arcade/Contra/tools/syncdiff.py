#!/usr/bin/env python3
"""runtime/sync_<A>.bin(아케이드)과 sync_<B>.bin(PC 엔진)을 비교한다: 바이트마다 처음 달라진 프레임. 사용법: python3 -I tools/syncdiff.py [A B] (N=줄 수)"""
import os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); a, b = (sys.argv[1:3] + ["arc", "pce"][len(sys.argv) - 1:])[:2]
OUT = [(0x1000, 0x102B), (0x102B, 0x1100), (0x1100, 0x1E00), (0x3300, 0x3500), (0x3B00, 0x3C40), (0x3FC0, 0x3FE8), (0x5B00, 0x5B60), (0x4800, 0x4C00), (0x0C00, 0x0D00)]; ADR = [x for lo, hi in OUT for x in range(lo, hi)]; L = len(ADR)
A, B = (open(f"{R}/runtime/sync_{t}.bin", "rb").read() for t in (a, b)); n = min(len(A), len(B)) // L; names = {}
for l in open(R + "/src/main/ram.inc"):
    m = re.match(r"(\w+)\s+(?:EQU|SET)\s+\$([0-9A-F]+)", l)
    if m: names[int(m[2], 16)] = m[1]
SKIP = {int(x, 16) for x in os.environ.get("SKIP", "").split(",") if x}; first = {}; bad = []
RE = [(0x102B, 0x1100, 0x2B), (0x3300, 0x3500, 0x200), (0x3B00, 0x3C40, 0x400), (0x3FC0, 0x3FE8, 0x540), (0x5B00, 0x5B60, 0x570), (0x4800, 0x4C00, 0x600)]
def ptr(p, q):
    """옮긴 주소인가: 고정 ROM의 표(PC 엔진은 $8000-$8FFF)나 재배치된 RAM"""
    return p >= 0x8000 and 0x8000 <= q < 0x9000 or any(lo <= p < hi and q == p - lo + n for lo, hi, n in RE)
def moved(x, y, i): return ptr(x[i] << 8 | x[i + 1], y[i] << 8 | y[i + 1]) or i and ptr(x[i - 1] << 8 | x[i], y[i - 1] << 8 | y[i])
# 비교하지 않는 것: 하드웨어 레지스터의 사본(배경 층의 선택), 비교 중의 임시 변수
SKIP |= {0x1057, 0x1058, 0x1071, 0x10AE, 0x10AF, 0x10C9, 0x10CA, 0x10CB, 0x10CC, 0x10D5, 0x10D6, 0x10D7, 0x10D8, 0x10E8, 0x10F0, 0x10F1, 0x3320, 0x3321, 0x10AC, 0x10AD, 0x1056}
for f in range(n):
    x, y = A[f * L:f * L + L], B[f * L:f * L + L]
    if x == y: continue
    c = 0
    for i in range(L):
        if x[i] != y[i] and ADR[i] not in SKIP and not (i + 1 < L and moved(x, y, i)): first.setdefault(ADR[i], []).append((f + 1, x[i], y[i])); c += 1
    if c: bad.append(f + 1)
print(len(A) // L, len(B) // L, "프레임, 다른 프레임", len(bad), "처음", bad[:5], "다른 바이트", len(first))
for ad, l in sorted(first.items(), key=lambda t: t[1][0][0])[:int(os.environ.get("N", "30"))]:
    near = max((k for k in names if k <= ad), default=0); print(f"{ad:04X} {names.get(near)}+{ad - near:<3X} 처음 {l[0][0]} 아케이드 {l[0][1]:02X} pce {l[0][2]:02X}  프레임 {len(l)}")
