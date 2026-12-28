#!/usr/bin/env python3
"""Instructions never executed in any runtime/log/*.log coverage section, grouped by routine."""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen
g = gen.Gen(); cov = set()
for f in glob.glob(os.path.join(gen.ROOT, "runtime/log/*.log")):
    t = open(f).read().split("---- coverage")
    if len(t) == 2:
        for l in t[1].split():
            a, b = (int(x, 16) for x in l.split("-")); cov |= set(range(a, b + 1))
ex = {a for a in g.ins if all(a + i in cov for i in range(len(g.ins[a][0])))}
print(f"executed {len(ex)} of {len(g.ins)} ({100 * len(ex) / len(g.ins):.1f}%)")
rt, cur = {}, "?"
for a in sorted(g.ins):
    n = g.name.get(a, "")
    if n and not re.match(r"loc_", n): cur = n
    r = rt.setdefault(cur, [a, 0, []]); r[1] += 1
    if a not in ex: r[2].append(a)
for n, (a, tot, miss) in rt.items():
    if miss: print(f"{a:04X} {n:30} {len(miss)}/{tot}  first {miss[0]:04X}")
