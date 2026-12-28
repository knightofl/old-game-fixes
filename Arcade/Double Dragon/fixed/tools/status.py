#!/usr/bin/env python3
"""Coverage of the Ghidra dump: undefined runs, unresolved bank flows, indirect flows. args: cpu [min run length]"""
import os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def load(cpu):
    ins = {}
    for l in open(f"{ROOT}/analysis/dump/{cpu}/insns.tsv"):
        p = l.rstrip("\n").split("\t"); a = p[0]
        b, a = (int(a[1]), int(a[3:], 16)) if a[0] == "b" and ":" in a else (None, int(a, 16))
        ins[b, a] = (bytes.fromhex(p[1]), p[2], p[3], [x for x in p[4].split(",") if x], p[5])
    return ins
def fmt(k): return (f"b{k[0]}:" if k[0] is not None else "") + f"{k[1]:04X}"
if __name__ == "__main__":
    cpu = sys.argv[1]; mn = int(sys.argv[2]) if len(sys.argv) > 2 else 1 << 30
    ins = load(cpu)
    spaces = {"main": [(None, 0x8000, 0x10000)] + [(b, 0x4000, 0x8000) for b in range(6)], "sound": [(None, 0x8000, 0x10000)], "sub": [(None, 0xC000, 0x10000)]}[cpu]
    for b, lo, hi in spaces:
        cov = bytearray(hi - lo); n = 0
        for (bb, a), v in ins.items():
            if bb == b: n += 1; cov[a - lo:a - lo + len(v[0])] = b"\1" * len(v[0])
        runs, a = [], lo
        while a < hi:
            e = a
            while e < hi and not cov[e - lo]: e += 1
            if e > a: runs.append((a, e))
            a = e + 1
        print(f"bank {b}: instructions {n} code bytes {sum(cov)} of {hi-lo}, gaps {len(runs)}")
        if mn < 1 << 30: print("  " + " ".join(f"{s:04X}+{e-s:X}" for s, e in runs if e - s >= mn))
    for k, v in sorted(ins.items(), key=lambda x: (-1 if x[0][0] is None else x[0][0], x[0][1])):
        if "COMPUTED" in v[2] and not v[3] and not v[1].startswith("PUL"): print("indirect", fmt(k), v[1])
        for f in v[3]:
            if k[0] is None and ":" not in f and 0x4000 <= int(f, 16) < 0x8000 and cpu == "main": print("window", fmt(k), v[1])
