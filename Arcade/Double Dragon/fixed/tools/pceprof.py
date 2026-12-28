#!/usr/bin/env python3
"""Profile of the port by routine: pceprof.py TAG [LINES] (see tools/mame/pceprof.lua). Labels come from the assembler listing."""
import bisect, collections, re, sys, os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/"
seg = "CODE"; lab = collections.defaultdict(list)
for l in open(R + "pce/build/main.lst", errors="replace"):
    m = re.match(r"^([0-9A-F]{6})r? +\d+ +(?:(?:[0-9A-Frx]{2} )+)? *(.*)$", l)
    if not m: continue
    t = m[2]; q = re.search(r'\.segment\s+"(\w+)"', t)
    if q: seg = q[1]; continue
    q = re.match(r"^([A-Za-z_]\w*):", t)
    if q: lab[seg].append((int(m[1], 16), q[1]))
bank = {"KERNEL": 0, "TABLES": 1, "NATIVE": 2, **{f"CODE{i}": 4 + 2 * i for i in range(6)}}; L = sorted((bank[s] * 8192 + a, n) for s in lab if s in bank for a, n in lab[s] if "loc_" not in n)
K = [a for a, _ in L]; h = collections.Counter(); tot = 0; f = open(R + f"runtime/prof/pce_{sys.argv[1]}.txt"); _, n, fr = f.readline().split()
for l in f:
    a, c = map(int, l.split()); tot += c; i = bisect.bisect_right(K, a) - 1
    h[L[i][1] if a < 16 * 8192 else "data"] += c
print(n, "passes", fr, "frames; accesses per pass", round(tot / int(n)))
for k, c in h.most_common(int(sys.argv[2]) if len(sys.argv) > 2 else 40): print(f"{c / int(n):8.0f} {100 * c / tot:5.1f} % {k}")
