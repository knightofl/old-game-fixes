#!/usr/bin/env python3
"""Compare the recordings of tools/mame/play.lua: playdiff.py TAG. Script pointers differ by relocation: they only have to
correspond one to one."""
import os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); tag = sys.argv[1]
def load(t):
    d = open(f"{R}/runtime/play_{tag}_{t}.bin", "rb").read(); n = 3 + 0x1800
    return {(d[i], d[i + 1] << 8 | d[i + 2]): d[i + 3:i + n] for i in range(0, len(d) - n + 1, n)}
A, B = load("arc"), load("pce"); both = [k for k in A if k in B]
names = {}
for l in open(R + "/src/ram.inc"):
    m = re.match(r"(\w+)\s+EQU\s+\$([0-9A-F]+)", l)
    if m: names[int(m[2], 16)] = m[1]
SKIP = set(range(0x2A00, 0x2A78)) | set(range(0x2B40, 0x2BC0)) | set(range(0x2C00, 0x3030)) | {0x2AFA} | set(range(0x3400, 0x3800)) 
PTR = {0x3100 + 0x20 * r + 0xA for r in range(24)} | {0x3203}
ptr, first, bad = {}, {}, []
LATE = set(range(0x2A81, 0x2A85)) | set(range(0x2A7D, 0x2A81)) | set(range(0x2AF0, 0x2AF4)) | set(range(0x3800, 0x4000))      # written by main loop tasks: one frame of delay is allowed
for f in both:
    x, y = A[f], B[f]; near = [A[g] for d in (-1, 1) if (g := (f[0], f[1] + d)) in A]
    for i in range(0x200, 0x1800):
        a = i + 0x2800
        if a in SKIP or a - 1 in PTR or a in PTR or x[i] == y[i] or a in LATE and any(z[i] == y[i] for z in near): continue
        first.setdefault(a, []).append((f, x[i], y[i]))
    for a in PTR:
        i = a - 0x2800; p, q = x[i] << 8 | x[i + 1], y[i] << 8 | y[i + 1]
        if p >= 0x6000 and ptr.setdefault(p, q) != q: bad.append((f, hex(a), hex(p), hex(q), hex(ptr[p])))
print(tag, len(A), len(B), "frames, common", len(both), "rounds", sorted({k[0] for k in both}), "stages", sorted({A[k][0x279] for k in both}), "boss", sum(A[k][0x298] == 1 for k in both),
      "| pointers", len(ptr), "bad", bad[:3], "|", len(first), "bytes differ")
col = {(x[i] & 15, x[i + 3]) for x in A.values() for i in range(0x8A0, 0x900, 4) if x[i + 1]}
print("   sprite colours above 4 (colour, code):", sorted((c, hex(n)) for c, n in col if c > 4))
for ad, l in sorted(first.items(), key=lambda t: t[1][0][0])[:int(os.environ.get("N", "14"))]:
    near = max((k for k in names if k <= ad), default=0)
    print(f"  {ad:04X} {names[near]}+{ad - near:<3} first {l[0][0]} arcade {l[0][1]:02X} pce {l[0][2]:02X}  frames {len(l)}")
