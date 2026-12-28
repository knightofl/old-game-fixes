#!/usr/bin/env python3
"""Compare two recordings of tools/mame/sync.lua (arcade, PC Engine): first frame in which each RAM byte differs."""
import re, sys, os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
a, b = (sys.argv[1:3] + ["arc", "pce"][len(sys.argv) - 1:])[:2]
def load(t):
    d = open(f"{R}/runtime/sync_{t}.bin", "rb").read(); n = 2 + 0x1800
    return {d[i] << 8 | d[i + 1]: d[i + 2:i + n] for i in range(0, len(d) - n + 1, n)}
A, B = load(a), load(b); both = sorted(set(A) & set(B)); print(len(A), len(B), "frames, common", len(both), "first", both[:1], "missing in second", sorted(set(A) - set(B))[:10])
names = {}
for l in open(R + "/src/ram.inc"):
    m = re.match(r"(\w+)\s+EQU\s+\$([0-9A-F]+)", l)
    if m: names[int(m[2], 16)] = m[1]
SKIP = set(range(0x2800, 0x2A02)) | set(range(0x2A50, 0x2A72)) | set(range(0x2B40, 0x2BC0)) | {0x2A12, 0x2A13, 0x2A14, 0x2A15, 0x2A3B, 0x2A3C, *range(0x2A16, 0x2A1B)}
first = {}
for f in both:
    x, y = A[f], B[f]
    if x == y: continue
    for i in range(0x200, 0x1800):
        if x[i] != y[i] and i + 0x2800 not in SKIP: first.setdefault(i + 0x2800, []).append((f, x[i], y[i]))
for ad, l in sorted(first.items(), key=lambda t: t[1][0][0])[:int(os.environ.get("N", "40"))]:
    near = max((k for k in names if k <= ad), default=0)
    print(f"{ad:04X} {names[near]}+{ad - near:<3} first f{l[0][0]} arcade {l[0][1]:02X} pce {l[0][2]:02X}  frames {len(l)}")
print(len(first), "bytes differ")
