#!/usr/bin/env python3
"""Gaps in the code with their first bytes and how much of them MAME read as data. args: cpu min_len [all]"""
import glob, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from status import load, ROOT, fmt
cpu, mn = sys.argv[1], int(sys.argv[2])
files = {"main": [(None, 0x8000, "main_fixed_8000")] + [(b, 0x6000, f"main_bank{b:X}_6000") for b in range(12)], "sound": [(None, 0x8000, "sound_8000")]}[cpu]
rd = set()
for f in glob.glob(f"{ROOT}/analysis/coverage/*.cov") + glob.glob(f"{ROOT}/runtime/log/*.cov"):
    for l in open(f):
        p = l.split()
        if p[0] == "D" and p[1] == {"main": "main", "sound": "snd", "sub": "sub"}[cpu]: rd.add((None if p[2] == "-" else int(p[2]), int(p[3], 16)))
ins = load(cpu)
for b, lo, name in files:
    img = open(f"{ROOT}/regions/{name}.bin", "rb").read(); cov = bytearray(len(img))
    for (bb, a), v in ins.items():
        if bb == b: cov[a - lo:a - lo + len(v[0])] = b"\1" * len(v[0])
    a = 0
    while a < len(img):
        e = a
        while e < len(img) and not cov[e]: e += 1
        if e - a >= mn:
            r = sum((b, lo + i) in rd for i in range(a, e))
            if len(sys.argv) > 3 or r < (e - a) // 3: print(f"{fmt((b, lo + a))} len {e-a:5X} read {r*100//(e-a):3d}%  {img[a:min(e, a + 24)].hex(' ', 2)}")
        a = e + 1
