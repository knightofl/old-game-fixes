#!/usr/bin/env python3
"""Propose dispatch tables: for each indexed JMP/JSR find the preceding LD{X,Y,U} #imm.

The output is a proposal only; every table is reviewed before being added to analysis/map.
Heuristic end of table: the next decoded instruction, the lowest target above the base,
or a word outside the ROM.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from show import load

rom, ins = load()
word = lambda a: rom[a - 0x6000] << 8 | rom[a - 0x6000 + 1]
order = sorted(ins)
known = set()
import glob, os
from show import ROOT
for f in glob.glob(os.path.join(ROOT, "analysis/map/*.map")):
    for line in open(f):
        p = line.split("#")[0].split()
        if p and p[0] in ("table", "ptrs"):
            known.add(int(p[1], 16))

for i, a in enumerate(order):
    m = re.match(r"(JMP|JSR) \[[AB],([XYU])\]", ins[a][1])
    if not m:
        continue
    reg = m.group(2)
    base = None
    for b in reversed(order[max(0, i - 8):i]):
        t = re.match(r"LD%s #(0x[0-9a-f]+)" % reg, ins[b][1])
        if t:
            base = int(t.group(1), 16)
            break
    if base is None:
        print(f"{a:04x} no immediate base")
        continue
    if base in known:
        continue
    ents, end = [], 0x10000
    p = base
    while p < end and p + 1 < 0x10000 and p not in ins and p + 1 not in ins:
        w = word(p)
        if not 0x6000 <= w < 0xfff0:
            break
        ents.append(w)
        if w > base:
            end = min(end, w)
        p += 2
    print(f"{a:04x} table {base:04x} {len(ents)} 2   -> " + " ".join(f"{e:04x}" for e in ents))
