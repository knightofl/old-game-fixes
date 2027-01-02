#!/usr/bin/env python3
"""Hex of every undefined run with its data references. args: cpu space(- 0..B) [from to]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen
g = gen.Gen(sys.argv[1]); b = None if sys.argv[2] == "-" else int(sys.argv[2], 16); lo, hi = (int(x, 16) for x in (sys.argv[3:5] or ("0", "FFFF")))
org, d = g.img[b]; a = max(org, lo); cov = set()
for k, v in g.ins.items():
    if k[0] == b: cov |= set(range(k[1], k[1] + len(v[0])))
for k in g.ptr:
    if k[0] == b: cov |= {k[1], k[1] + 1}
end = min(org + len(d), hi + 1)
while a < end:
    if a in cov: a += 1; continue
    e = a
    while e < end and e not in cov: e += 1
    refs = [f"{x:04X}<{gen.fmt(g.xref[b, x][0])}" for x in range(a, e) if (b, x) in g.xref]
    print(f"{a:04X}+{e-a:X} refs {' '.join(refs[:12])}{' ...' if len(refs) > 12 else ''}\n    {d[a-org:min(e, a+72)-org].hex(' ', 2)}"); a = e
