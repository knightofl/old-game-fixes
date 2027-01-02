#!/usr/bin/env python3
"""Show each indirect jump with context, the table base (LDY/LDX #) and which entries MAME has seen."""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from status import load, ROOT, fmt
cpu = sys.argv[1]; ins = load(cpu); ctx = 8
img = {None: open(f"{ROOT}/regions/main_fixed_8000.bin", "rb").read()} if cpu == "main" else {None: open(f"{ROOT}/regions/sound_8000.bin", "rb").read()}
if cpu == "main":
    for b in range(6): img[b] = open(f"{ROOT}/regions/main_bank{b}_4000.bin", "rb").read()
def w(b, a):
    if a >= 0x8000: d, o = img[None], a - 0x8000
    elif a >= 0x4000 and b is not None: d, o = img[b], a - 0x4000
    else: return None
    return d[o] << 8 | d[o + 1] if o + 1 < len(d) else None
SKIP = {(None, 0xB004), (None, 0xA905), (4, 0x4361), (4, 0x452B)}   # described in main.map
auto = []
dyn = {}
for f in glob.glob(f"{ROOT}/analysis/coverage/*.cov") + glob.glob(f"{ROOT}/runtime/log/*.cov"):
    for l in open(f):
        p = l.split()
        if p[0] == "E" and p[1] == {"main": "main", "sound": "snd"}[cpu]:
            k = lambda b, a: (None if b == "-" else int(b), int(a, 16)); dyn.setdefault(k(p[2], p[3]), set()).add(k(p[4], p[5]))
for k, v in sorted(ins.items(), key=lambda x: (-1 if x[0][0] is None else x[0][0], x[0][1])):
    if "COMPUTED" not in v[2] or v[3] or v[1].startswith("PUL"): continue
    prev = sorted(a for b, a in ins if b == k[0] and k[1] - 40 < a < k[1])[-ctx:]
    print(f"## {fmt(k)} {v[1]}   <-  " + " | ".join(ins[k[0], a][1] for a in prev))
    base = None; tb = None
    for a in prev:
        m = re.match(r"(LDY|LDX|LDU) #0x([0-9a-f]+)", ins[k[0], a][1])
        if m: base = int(m[2], 16)
    if k == (None, 0xBC21): tb = 5   # runs with bank 5 selected at $FC82
    if k in SKIP: base = None
    if base:
        seen = {a for b, a in dyn.get(k, ())}
        row, a, mn = [], base, 0x10000
        while len(row) < 70 and a < mn:
            if ((None if a >= 0x8000 else k[0]), a) in ins: break   # known code follows
            t = w(k[0], a); eb = k[0] if k[0] is not None else tb
            if t is None: break
            ok = (t >= 0x8000 or eb is not None and t >= 0x4000)
            if not ok: row.append(f"!{t:04X}"); break
            if t > base: mn = min(mn, t)
            row.append(f"{t:04X}" + ("*" if t in seen else "") + ("" if (None if t >= 0x8000 else eb, t) in ins else "?")); a += 2
        print(f"   table {base:04X} n={len(row)}: " + " ".join(row))
        n = sum(not x.startswith("!") for x in row)
        auto.append(f"table {fmt((k[0] if base < 0x8000 else None, base))} {n} 2" + (f" b{tb}" if tb else "") + f"   # {fmt(k)}")
if "--write" in sys.argv: open(f"{ROOT}/analysis/map/{cpu}.flow_tables", "w").write("\n".join(auto) + "\n")
