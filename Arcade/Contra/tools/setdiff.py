#!/usr/bin/env python3
"""Compare the main program of another MAME set with contra although its addresses are shifted.
usage: python3 -I tools/setdiff.py SET [-v]    Walks the lines of the listing (instructions, data lines) and follows them in the other image. Address operands, pointers and
branch offsets are ignored while aligning, then checked with the address map found. Prints regions that are changed, inserted or removed. -v: hex of both sides."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen import *
S = sys.argv[1]; V = "-v" in sys.argv; g = Gen("main"); m = json.load(open(f"{ROOT}/analysis/rom_map.json"))["sets"][S]
img = bytearray(0x20000)
for e in m:
    if e["region"] == "maincpu":
        p = next(p for p in (f"{ROOT}/roms/{S}/{e['file']}", f"{ROOT}/roms/{e['file']}") if os.path.exists(p)); d = open(p, "rb").read(); img[e["offset"]:e["offset"] + len(d)] = d
def oth(b): return img[0x18000:] if b is None else img[b * 0x2000:(b + 1) * 0x2000]
def units(b):
    out = []
    for a, n, kind, *_ in g.lines[b]:
        d = g.bytes((b, a), n); mask = [1] * n; refs = []
        if kind == "code":
            mn = g.ins[(b, a)][1].split()[0]
            if BRANCH.match(mn) or mn in ("BSR", "LBSR"):
                k = 1 if n == 2 else 2; mask[-k:] = [0] * k; v = int.from_bytes(d[-k:], "big", signed=True); refs.append((n - k, k, a + n + v, True))
            elif n >= 3 and d[-2] << 8 | d[-1] >= 0x6000 and (d[-2] << 8 | d[-1]) != 0x7000: mask[-2:] = [0, 0]; refs.append((n - 2, 2, d[-2] << 8 | d[-1], False))
        elif kind == "ptr":
            for i in range(0, n - 1, 2): mask[i] = mask[i + 1] = 0; refs.append((i, 2, d[i] << 8 | d[i + 1], False))
        out.append((a, d, mask, refs, kind))
    return out
U = {b: units(b) for b in g.lines}; amap = {}; regions = []
for b, us in U.items():
    o = oth(b); base = g.img[b][0]
    def match(u, at):
        a, d, mk, *_ = u; at -= base
        return 0 <= at and at + len(d) <= len(o) and all(not q or o[at + i] == d[i] for i, q in enumerate(mk))
    def run(i, dl, need=20):
        s = n = 0
        while i < len(us) and s < need:
            if not match(us[i], us[i][0] + dl): return False
            sig = [us[i][1][j] for j, q in enumerate(us[i][2]) if q]; s += len(sig) if len(set(sig)) > 2 or us[i][4] == "code" else len(set(sig)); n += 1; i += 1
        return True
    i = dl = 0
    while i < len(us):
        if match(us[i], us[i][0] + dl): amap[(b, us[i][0])] = us[i][0] + dl; i += 1; continue
        best = None
        for j in range(i, min(len(us), i + 400)):
            if best and (us[j][0] - us[i][0]) * 1 >= best[0]: break
            for e in sorted(range(-1200, 1201), key=abs):
                if us[j][0] + dl + e < us[i][0] + dl: continue
                cost = us[j][0] - us[i][0] + abs(e)
                if best and cost >= best[0]: break
                if run(j, dl + e): best = (cost, j, dl + e); break
        if not best: regions.append((b, us[i][0], us[-1][0] + len(us[-1][1]), us[i][0] + dl, None)); break
        _, j, nd = best; end = us[j][0]; regions.append((b, us[i][0], end, us[i][0] + dl, end + nd)); i, dl = j, nd
bad = []
for b, us in U.items():
    o = oth(b); base = g.img[b][0]
    for a, d, mk, refs, kind in us:
        if (b, a) not in amap: continue
        at = amap[(b, a)] - base
        for off, k, tgt, rel in refs:
            v = int.from_bytes(o[at + off:at + off + k], "big", signed=rel); v = amap[(b, a)] + len(d) + v if rel else v
            c = [amap.get((x, tgt), None) for x in ([b] if rel else [None] if tgt >= 0x8000 else range(12))]; c = [x for x in c if x is not None]
            if v != tgt and v not in c: bad.append((b, a, tgt, v))
tot = [0, 0]
for b, a, e, x, y in regions:
    nm = max((k[1], n) for k, n in g.name.items() if k[0] == b and k[1] <= a)[1]
    tot[0] += e - a; tot[1] += (y or x) - x
    print(f"{fmt((b, a))}-{e:04X} ({e - a:3} bytes) -> {x:04X}-{'????' if y is None else format(y, '04X')} ({(y or x) - x:3} bytes)  in {nm}")
    if V:
        ob = oth(b); bs = g.img[b][0]; print("   contra:", g.bytes((b, a), e - a)[:64].hex(" ")); print(f"   {S}:", bytes(ob[x - bs:(y or x + 32) - bs][:64]).hex(" "))
print(f"{S}: {len(regions)} regions, {tot[0]} bytes of contra replaced by {tot[1]}; {len(bad)} references outside them lead elsewhere")
for b, a, t, v in bad[:40 if V else 12]: print(f"   {fmt((b, a))} {t:04X} -> {v:04X}")
