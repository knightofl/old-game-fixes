#!/usr/bin/env python3
"""List numeric operands / data words that could be ROM addresses still written as numbers."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen
g = gen.Gen()
print("== 16 bit immediates and absolute/offset operands in $6000-$FFFF left numeric")
for a in sorted(g.ins):
    mn, op = g.asm(a)
    if re.search(r"\$[6-9A-F][0-9A-F]{3}", op):
        v = int(re.search(r"\$([0-9A-F]{4})", op).group(1), 16)
        print(f"{a:04X} {mn} {op}  {'LABEL ' + g.name[v] if v in g.name else ''}")
print("== numeric fdb data holding values equal to a label")
for a, n, k, _ in g.lines:
    if k == "fdb":
        for i in range(0, n, 2):
            v = gen.word(a + i)
            if v in g.name:
                print(f"{a+i:04X} FDB ${v:04X} = {g.name[v]}")
print("== compare / arithmetic with 8 bit halves of addresses: LDA/LDB #hi next to STA pairs not checked")
print("== jumps into the middle of a line (label not at line start)")
starts = {l[0] for l in g.lines}
for t in sorted(g.refs):
    if t not in starts:
        print(f"{t:04X} {g.refs[t]}")
