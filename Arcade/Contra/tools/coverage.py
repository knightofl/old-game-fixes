#!/usr/bin/env python3
"""Instructions never executed in analysis/coverage/*.cov and runtime/log/*.cov, by routine. args: main|sound [-v]  (-v lists the runs)"""
import glob, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, ROOT + "/tools")
from status import load, fmt
cpu = sys.argv[1]; tag = {"main": "main", "sound": "snd", }[cpu]
ins = load(cpu); done = set()
for f in glob.glob(f"{ROOT}/analysis/coverage/*.cov") + glob.glob(f"{ROOT}/runtime/log/*.cov"):
    for l in open(f):
        p = l.split()
        if p[0] == "X" and p[1] == tag: done.add((None if p[2] == "-" else int(p[2], 16), int(p[3], 16)))
lab = {}
for f in glob.glob(f"{ROOT}/analysis/notes/{cpu}/*.notes"):
    for l in open(f):
        m = re.match(r"L (?:b([0-9A-F]):)?([0-9A-F]{4}) (\S+)", l)
        if m: lab[None if m[1] is None else int(m[1], 16), int(m[2], 16)] = m[3]
key = lambda k: (-1 if k[0] is None else k[0], k[1])
ks = sorted(ins, key=key); miss = [k for k in ks if k not in done]
print(f"{cpu}: {len(ks) - len(miss)} of {len(ks)} executed ({100 - 100 * len(miss) / len(ks):.1f} %), {len(miss)} never")
cur, res, tot = None, {}, {}
for k in ks:
    if k in lab and not lab[k].startswith("loc_") or cur is None or cur[0] != k[0]: cur = k
    tot[cur] = tot.get(cur, 0) + 1
    if k not in done: res.setdefault(cur, []).append(k)
for c, v in res.items():
    runs, last = [], None; seq = {k: i for i, k in enumerate(ks)} if "-v" not in sys.argv else seq if "seq" in globals() else {k: i for i, k in enumerate(ks)}
    for k in v:
        if last is not None and seq[k] == seq[last] + 1: runs[-1][1] = k
        else: runs.append([k, k])
        last = k
    print(f"{fmt(c)} {lab.get(c, '-')} {len(v)}/{tot[c]}" + (" ALL" if len(v) == tot[c] else "  " + " ".join(f"{a[1]:04X}-{b[1]:04X}" if a != b else f"{a[1]:04X}" for a, b in runs)))
