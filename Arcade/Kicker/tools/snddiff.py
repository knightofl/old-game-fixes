#!/usr/bin/env python3
"""Compare the sound chip writes recorded by tools/mame/snd.lua (snddiff.py TAG): commands and, per chip channel, the byte stream."""
import os, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/snd_%s_%s.txt"
def load(t):
    cmd, ch, latch = [], {}, {1: 0, 2: 0}
    for l in open(R % (sys.argv[1], t)):
        w = l.split()
        if w[0] != "-": cmd.append(w[0])
        for x in w[1:]:
            c, v = int(x[0]), int(x[1:], 16)
            if v & 0x80: latch[c] = v >> 5 & 3
            ch.setdefault((c, latch[c]), []).append(v)
    return cmd, ch
def same(a, b, w=12):
    """walk both streams, resynchronise after a difference; returns equal, only arcade, only port, first places"""
    i = j = eq = oa = ob = 0; where = []
    while i < len(a) and j < len(b):
        if a[i] == b[j]: i += 1; j += 1; eq += 1; continue
        hit = next(((n - m, m) for n in range(1, 900) for m in range(max(0, n - 450), min(n, 450) + 1) if a[i + n - m:i + n - m + w] == b[j + m:j + m + w]), None)
        if len(where) < 5: where.append((i, j, hit))
        if not hit: break
        oa += hit[0]; ob += hit[1]; i += hit[0]; j += hit[1]
    return dict(equal=eq, arcade=oa, port=ob, rest=(len(a) - i, len(b) - j), first=where)
(ca, a), (cb, b) = load("arc"), load("pce")
print("commands ", same(ca, cb))
for k in sorted(a): print("chip", k[0], "channel", k[1], "", same(a[k], b.get(k, [])))
