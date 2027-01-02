#!/usr/bin/env python3
"""Check the listing against analysis/coverage/*.cov and runtime/log/*.cov: executed addresses that are no instruction start in the listing, and instructions read as data."""
import glob, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen import *
for cpu, tag in (("main", "main"), ("sound", "snd")):
    g = Gen(cpu); inside = {}
    for k in g.ins:
        for i in range(len(g.bytes(k, next(l[1] for l in ()) if 0 else 1))): pass
    cover = {(b, a + i): (b, a) for b, ls in g.lines.items() for a, n, t, *_ in ls if t == "code" for i in range(n)}
    X, D = set(), {}
    for f in glob.glob(f"{ROOT}/analysis/coverage/*.cov") + glob.glob(f"{ROOT}/runtime/log/*.cov"):
        for l in open(f):
            p = l.split()
            if p[1] != tag: continue
            k = (None if p[2] == "-" else int(p[2], 16), int(p[3], 16))
            if p[0] == "X": X.add(k)
            else: D.setdefault(k, (None if p[4] == "-" else int(p[4], 16), int(p[5], 16)))
    bad = sorted((k for k in X if k not in g.ins), key=sk); print(cpu, "executed", len(X), "not an instruction start in the listing:", " ".join(map(fmt, bad[:40])) or "none")
    r = {}
    for k, p in D.items():
        if k in cover: r.setdefault(p, []).append(k)
    for p, v in sorted(r.items(), key=lambda x: sk(x[0])): print("  code read as data by", fmt(p), len(v), "bytes", " ".join(fmt(x) for x in sorted(v, key=sk)[:6]))
    for b, ls in g.lines.items():
        t = [n for a, n, ty, *_ in ls if ty != "code"]; h = sum(1 for a, n, ty, *_ in ls if ty != "code" for i in range(n) if (b, a + i) in D and D[(b, a + i)] is not None)
        print(f"  {'fixed' if b is None else f'bank {b:X}'}: {h} of {sum(t)} data bytes read", end=";")
    print()
