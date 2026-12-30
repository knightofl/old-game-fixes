#!/usr/bin/env python3
"""Summarize moves.tsv: per scenario, runs of player state with duration, x/y movement and the
frame offsets (0 = first frame of the run) on which each attack box was present.
Usage: python3 -I summarize.py moves.tsv"""
import sys

rows = [l.rstrip("\n").split("\t") for l in open(sys.argv[1])]
head, rows = rows[0], rows[1:]
rows = [dict(zip(head, r)) for r in rows]


def ranges(nums):
    out = []
    for n in nums:
        if out and n == out[-1][1] + 1:
            out[-1][1] = n
        else:
            out.append([n, n])
    return ",".join(f"{a}-{b}" if a != b else str(a) for a, b in out)


scen = {}
for r in rows:
    scen.setdefault(r["scen"], []).append(r)
for name, rs in scen.items():
    bad = sorted({(r["calls"]) for r in rs if int(r["t"]) > 0} - {"1"})
    y0 = int(rs[0]["y"])
    print(f"== {name}  handler calls/frame other than 1: {bad or 'none'}  "
          f"peak height {(max(int(r['y']) for r in rs) - y0) / 16:.2f}px")
    i = 0
    while i < len(rs):
        j = i
        while j < len(rs) and rs[j]["state"] == rs[i]["state"] and rs[j]["anim"] == rs[i]["anim"]:
            j += 1
        run = rs[i:j]
        boxes = {}
        for k, r in enumerate(run):
            if int(r["bw"]):
                boxes.setdefault((r["bdx"], r["bw"], r["bdy"], r["bh"]), []).append(k)
        before = rs[i - 1] if i else rs[i]
        b = " ".join(f"box({','.join(key)})@{ranges(v)}" for key, v in boxes.items())
        print(f"  t={run[0]['t']:>3} state=${run[0]['state']} anim=${run[0]['anim']} frames={len(run):>2} "
              f"dx={(int(run[-1]['x']) - int(before['x'])) / 16:+.2f}px vx={run[-1]['vx']} "
              f"cnt={run[0]['cnt']}..{run[-1]['cnt']} {b}")
        i = j
