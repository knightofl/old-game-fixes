#!/usr/bin/env python3
"""Executed instruction addresses (runtime/log/*.cov) plus vectors, as disassembly seeds."""
import glob, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
cpu = sys.argv[1]; tag = {"main": "main", "sound": "snd", "sub": "sub"}[cpu]
img = open(f"{ROOT}/regions/" + {"main": "main_fixed_8000", "sound": "sound_8000", "sub": "sub_c000"}[cpu] + ".bin", "rb").read()
s = set()
for a in range(0xFFEA if cpu == "sub" else 0xFFF2, 0x10000, 2):
    o = a - 0x10000 + len(img); s.add(f"{img[o]:02X}{img[o+1]:02X}")
for f in glob.glob(f"{ROOT}/runtime/log/*.cov"):
    for l in open(f):
        p = l.split()
        # the 6801 core also matches on the first operand byte, so the sub CPU gets no execution seeds
        if p[0] == "X" and p[1] == tag != "sub": s.add(p[3] if p[2] == "-" else f"b{p[2]}:{p[3]}")
print("\n".join(sorted(s)))
