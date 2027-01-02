#!/usr/bin/env python3
"""Comment density of the listing and never executed code. usage: density.py CPU [START END] [-g]   START/END as in show.py; -g lists the runs of more than 8 instructions without a comment"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen import *
a = [x for x in sys.argv[1:] if x[0] != "-"]; g = Gen(a[0]); lo, hi = (key(a[1]), key(a[2])) if len(a) > 2 else (None, None)
tag = {"main": "main", "sound": "snd", "sub": "sub"}[a[0]]; done = set()
for f in glob.glob(f"{ROOT}/analysis/coverage/*.cov") + glob.glob(f"{ROOT}/runtime/log/*.cov"):
    for l in open(f):
        p = l.split()
        if p[0] == "X" and p[1] == tag: done.add((None if p[2] == "-" else int(p[2], 16), int(p[3], 16)))
ks = [k for k in sorted(g.ins, key=sk) if lo is None or k[0] == lo[0] and lo[1] <= k[1] <= hi[1]]
c = sum(k in g.notes.comment for k in ks); q = sum(k not in done for k in ks)
print(f"{len(ks)} instructions, {c} with a comment ({100 * c / max(1, len(ks)):.0f} %)" + (f", {q} never executed" if done else ""))
if "-g" in sys.argv:
    run = []
    for k in ks + [None]:
        if k is None or k in g.notes.comment or k in g.notes.header or run and run[-1][0] != k[0]:
            if len(run) > 8: print(f"  {fmt(run[0])}-{run[-1][1]:04X} {len(run)}")
            run = [] if k is None or k in g.notes.comment or k in g.notes.header else [k]
        else: run.append(k)
    if not done: sys.exit()
    m = [k for k in ks if k not in done]; out = []
    for k in m:
        if out and out[-1][2] + 1 == ks.index(k): out[-1][1] = k; out[-1][2] += 1
        else: out.append([k, k, ks.index(k)])
    print("never executed:", " ".join(f"{fmt(x)}-{y[1]:04X}" for x, y, _ in out))
