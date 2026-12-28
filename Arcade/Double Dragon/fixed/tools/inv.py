#!/usr/bin/env python3
"""Inventory for the port: instruction forms, code/data sizes, graphics used by poses and maps."""
import collections, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen
g = gen.Gen("main"); f = collections.Counter(); ex = {}
def mode(mn, op, k):
    if not op: return ""
    if mn in gen.NOVALUE: return " " + ",".join(re.split(r"[ ,]+", op))
    if gen.BRANCH.match(mn): return ""
    if op.startswith("#"): return " #"
    if op.startswith("<"): return " dp"
    if re.fullmatch(r"0x[0-9a-f]+", op): return " ext"
    m = re.fullmatch(r"(\[?)([^,\]]*),?([^\]]*)(\]?)", op); o = m[2]
    n = "n" if re.match(r"-?0x", o) else o
    return f" {m[1]}{n},{m[3]}{m[4]}"
for k, v in g.ins.items():
    mn, _, op = v[1].partition(" "); t = mn + mode(mn, op.strip(), k); f[t] += 1; ex.setdefault(t, k)
rare = [(t, n) for t, n in f.items() if re.search(r"S\]?$|PSH|PUL|TFR|EXG|\[|D,|MUL|DAA|SEX|ADC|SBC|U$|^L?B(VC|VS|GE|LT|GT|LE)|CC|ABX|SWI|SYNC|CWAI|NEG|COM", t)]
print(" | ".join(f"{t}:{n}" for t, n in sorted(rare)))
code = collections.Counter(); data = collections.Counter()
for b, ls in g.lines.items():
    for a, n, kind in ls: (code if kind == "code" else data)[b] += n
print("code bytes", dict(code), "data bytes", dict(data))
# sprites
sub = open(gen.ROOT + "/regions/sub_c000.bin", "rb").read(); B = lambda a: sub[a - 0xC000]; W = lambda a: B(a) << 8 | B(a + 1)
sets = [W(0xC2EF + 2 * i) for i in range(36)]; tabs = sorted(set(sets)); parts = set(); perpose = []; maxp = 0
gn = gen.Gen("sub").notes.data
for t in tabs:
    n = gn[None, t][0] // 2
    for p in range(n):
        a = W(t + 2 * p); h = B(a); a += 1; c = None; run = None; sh = None
        if h & 0x80: c = B(a); a += 1
        if h & 0x40: run = B(a); a += 1
        if h & 0x20: sh = W(a); a += 2
        cells = 0
        for i in range(h & 31):
            at = c
            if at is None: at = B(a); a += 1
            if run is not None: tl = run; run = run + (2 if at & 0x80 else 1) & 255
            else: tl = B(a); a += 1
            if not sh: a += 2
            parts.add(((at & 15) << 8 | tl, at >> 7)); cells += 1 + (at >> 7)
        perpose.append(cells)
cells = {(t & ~s) + i for t, s in parts for i in range(1 + s)}
spr = open(gen.ROOT + "/regions/sprites.bin", "rb").read(); H = len(spr) // 2
pat = {spr[c * 64:c * 64 + 64] + spr[H + c * 64:H + c * 64 + 64] for c in cells}
print("sprite parts", len(parts), "cells", len(cells), "distinct patterns", len(pat), "KB", len(pat) / 8, "cells per pose max", max(perpose), "poses", len(perpose))
# maps: screens 0-31 in bank 2, 32-53 in bank 3
til = open(gen.ROOT + "/regions/tiles.bin", "rb").read(); H = len(til) // 2; used = collections.defaultdict(set)
for s in range(54):
    d = g.img[2][1][s * 512:s * 512 + 512] if s < 32 else g.img[3][1][(s - 32) * 512:(s - 32) * 512 + 512]
    for i in range(0, 512, 2): used[s].add(((d[i] & 7) << 8 | d[i + 1], d[i] >> 4 & 15))
allt = set().union(*used.values())
def quad(t, fl):
    px = []
    for y in range(16):
        r = []
        for x in range(16):
            o = t * 64 + (32 if x >= 8 else 0) + (16 if x & 4 else 0) + y; bit = 3 - (x & 3); a, b = til[H + o], til[o]
            r.append((a >> bit & 1) << 3 | (a >> bit + 4 & 1) << 2 | (b >> bit & 1) << 1 | b >> bit + 4 & 1)
        px.append(r)
    if fl & 4 : px = [r[::-1] for r in px]
    if fl & 8 : px = px[::-1]
    return [bytes(px[y][x] for y in range(qy, qy + 8) for x in range(qx, qx + 8)) for qy in (0, 8) for qx in (0, 8)]
q = {}
for t, a in allt: q[t, a & 12] = quad(t, a & 12)
print("bg tiles", len({t for t, a in allt}), "with flip", len(q), "8x8 patterns", len({p for v in q.values() for p in v}), "KB", len({p for v in q.values() for p in v}) / 32, "blank", sum(p == bytes(64) for v in q.values() for p in v))
print("attr high nibbles", collections.Counter(a for t, a in allt))
