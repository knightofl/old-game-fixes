#!/usr/bin/env python3
"""Compare runtime/sync_arc.bin and sync_pce.bin (tools/mame/sync.lua): first pass in which each byte of the game RAM differs. N = lines"""
import os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); a, b = (sys.argv[1:3] + ["arc", "pce"][len(sys.argv) - 1:])[:2]
ld = lambda t: open(f"{R}/runtime/sync_{t}.bin", "rb").read(); A, B = ld(a), ld(b); L = 8192; n = min(len(A), len(B)) // L
names = {}
for l in open(R + "/src/main/ram.inc"):
    m = re.match(r"(\w+)\s+EQU\s+\$([0-9A-F]+)", l)
    if m: names[int(m[2], 16)] = m[1]
SKIP = set(range(0, 0x20)) | {0x21, 0x20, 0x22, 0x2D, 0x2F, 0x3A, *range(0xD0, 0x281), 0x0E3E, 0x0E3D, 0xE72} | set(range(0xE80, 0x1000)) | set(range(0x1180, 0x1200)) | set(range(0x1380, 0x1800))
SKIP |= {0x760, 0x761, 0x762, *range(0xBC1, 0xDE1), 0x1F66, 0x1F67, 0xE43, 0xE44, 0xE45, 0xE46, *range(0xA65, 0xA6B), *(0xACE + 5 * i + j for i in range(6) for j in (3, 4)), *range(0x10D0, 0x10E0), *range(0x12D0, 0x12E0)}
if os.environ.get("NOVID"): SKIP |= set(range(0x1000, 0x2000))
first = {}; bad = []
for f in range(n):
    x, y = A[f * L:f * L + L], B[f * L:f * L + L]; c = 0
    if x == y: continue
    for i in range(0x2000):
        if x[i] != y[i] and i not in SKIP and not (0x1200 <= i < 0x1400 and (x[i] ^ y[i]) & 15 == 0): first.setdefault(i, []).append((f + 1, x[i], y[i])); c += 1
    if c: bad.append(f + 1)
hist = []
for f in range(0, n):
    r = A[f * L + 0x36: f * L + 0x39].hex()
    if not hist or hist[-1][1] != r: hist.append((f + 1, r))
print("route", " ".join(f"{a}:{b}" for a, b in hist)); z = A[(n - 1) * L:]; print("last pass: mission/section/area", z[0x36:0x39].hex(), "cam", z[0x3C:0x3E].hex(), z[0x3F:0x41].hex(), "energy", z[0x3C1], "lives", hex(z[0x3EA]), "phase", hex(z[0xE2D]))
print(len(A) // L, len(B) // L, "passes; passes with differences", len(bad), "first", bad[:5], "bytes", len(first))
for ad, l in sorted(first.items(), key=lambda t: t[1][0][0])[:int(os.environ.get("N", "30"))]:
    near = max((k for k in names if k <= ad), default=0)
    print(f"{ad:04X} {names[near]}+{ad - near:<3X} first {l[0][0]} arcade {l[0][1]:02X} pce {l[0][2]:02X}  passes {len(l)}")
