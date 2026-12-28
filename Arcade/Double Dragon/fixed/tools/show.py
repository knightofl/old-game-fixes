#!/usr/bin/env python3
"""Compact listing with current names and callers. usage: python3 -I tools/show.py CPU START END   (b0:41BF 4260)"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen
g = gen.Gen(sys.argv[1]); b, lo = gen.key(sys.argv[2]); hi = gen.key(sys.argv[3])[1]
for l in g.lines[b]:
    if not lo <= l[0] <= hi: continue
    k = (b, l[0]); r = g.refs.get(k, set())
    if k in g.name and (r & {"call", "tcode"} or l[2] != "code"):
        x = g.xref.get(k, []); print(f"\n-- from {' '.join(gen.fmt(i) for i in x[:8])}{' ...' if len(x) > 8 else ''}")
    for t in g.render(b, l):
        body, _, c = t.partition(" ; "); c = c.split("  ", 1)
        print(f"{l[0]:04X} {' '.join(body.split())}" + (f"   ; {c[1]}" if len(c) > 1 else "") if not t.startswith("*") else t)
