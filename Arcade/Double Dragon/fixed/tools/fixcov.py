#!/usr/bin/env python3
"""Which corrections of tools/bugfix.py ran in the recordings (covsync.lua) given as arguments; changed bytes only"""
import os, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, R + "/fixed/tools")
src = open(R + "/tools/bugfix.py").read(); ns = {}; exec(src[src.index("FIX = {"):src.index("P = [")], ns)
ins = {}
for l in open(R + "/fixed/analysis/dump/main/insns.tsv"):
    p = l.split("\t"); a = p[0]; k = (a[1], int(a[3:], 16)) if ":" in a else ("-", int(a, 16)); ins[k] = len(p[1]) // 2
done = {}
for f in sys.argv[1:]:
    for l in open(f):
        p = l.split()
        if p[0] == "X" and p[1] == "main": done.setdefault((p[2], int(p[3], 16)), set()).add(os.path.basename(f)[:-4])
for n, (d, t, ps) in ns["FIX"].items():
    if d != "+" or ps[0][0][0] == "s": continue
    for a, o, w in ps:
        b = a[1] if a[0] == "b" else "-"; x = int(a.split(":")[-1], 16); r = set(); c = [x + i for i in range(len(o) // 2) if o[2 * i:2 * i + 2] != w[2 * i:2 * i + 2]]; code = False
        for (bb, s), m in ins.items():
            if bb == b and any(s <= y < s + m for y in c): code = True; r |= done.get((bb, s), set())
        print(f"{n:14}{a:9}", " ".join(sorted(r)) or ("NOT RUN" if code else "data"))
