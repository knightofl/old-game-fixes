"""Compare the Phase 8 runs of the original and the bug-fixed ROM. usage: python3 -I fix_compare.py  -> stdout"""
import collections
import pathlib
import re

D = pathlib.Path(__file__).resolve().parents[2] / "phase8/dynamic"
WATCH = {("91", "19"), ("91", "20"), ("BF", "16"), ("BF", "11"), ("99", "34"), ("99", "32"), ("99", "33"), ("12", "0"), ("C5", "4"), ("9B", "3")}
data = {}
for rom in ("orig", "fixed"):
    dwell, vals, hits, stages, dead = collections.defaultdict(list), collections.Counter(), collections.Counter(), {}, collections.Counter()
    for f in sorted((D / rom).glob("*.dwell")):
        for l in f.read_text().splitlines():
            p = l.split()
            if p[0] == "dwell":
                dwell[p[1], p[2], p[3]].append(tuple(map(int, p[4:])))
            else:
                vals[p[1], p[2]] += int(p[3])
    for f in sorted((D / rom).glob("*.box")):
        for l in f.read_text().splitlines():
            if l.startswith("hit A "):
                hits[" ".join(l.split()[2:7])] += 1
            if l.startswith("dead"):
                dead[l.split()[-1]] += 1
    for f in sorted((D / rom).glob("*.log")):
        stages[f.stem] = [int(x) for x in re.findall(r"^frame \d+ stage (\d+) state \w+$", f.read_text(), re.M)]
    data[rom] = (dwell, vals, hits, stages, dead)
for rom, (dwell, vals, hits, stages, dead) in data.items():
    print("==", rom)
    for k in sorted(dwell):
        if k[:2] in WATCH:
            v = dwell[k]
            print("  dwell $%s state %s -> %s:" % k, "n", sum(x[0] for x in v), "min", min(x[1] for x in v), "medians", sorted(x[2] for x in v), "max", max(x[3] for x in v))
    for k, n in sorted(vals.items()):
        print("  val", *k, n)
    print("  boss defeats per stage", dict(sorted(dead.items())))
    print("  attack hits in fixed states (type state frame bank ptr):", sorted(h for h in hits if h.split()[:2] in (["9B", "3"], ["B1", "10"], ["B1", "12"])))
for n in data["orig"][3]:
    print("stages", n, data["orig"][3][n], data["fixed"][3].get(n))
a, b = ({k[:2] for k in data[r][0]} for r in ("orig", "fixed"))
print("states only in orig:", sorted(a - b), "\nstates only in fixed:", sorted(b - a))
