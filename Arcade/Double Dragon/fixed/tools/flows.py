#!/usr/bin/env python3
"""Decide the bank of every fixed-ROM jump into $4000-$7FFF.

static: nearest preceding bank selection in straight-line code (switch routine call or ORA/ANDA + STA $3808);
        the JMP stubs at $FE80-$FF0F run with the main loop's default bank 0.
dynamic: edges seen in MAME. Both are compared; a disagreement is an error. Writes analysis/map/main.flow
"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from status import load, ROOT
SW = {0xFF24: 0, 0xFC28: 5, 0xFDA0: 1, 0xFC82: 5, 0xFF4A: 3, 0xBB40: 1, 0xFB24: 0, 0xFF80: 4, 0xFF8D: 5, 0xFF9C: 3, 0xFA8A: 4,
      0xFF34: None, 0xFC3A: None, 0xFDB2: None, 0xFC8F: 0, 0xBB4D: 0, 0xFB34: None}
ins = load("main")
fixed = sorted(a for b, a in ins if b is None)
idx = {a: i for i, a in enumerate(fixed)}
dyn = {}
for f in glob.glob(f"{ROOT}/runtime/log/*.cov"):
    for l in open(f):
        p = l.split()
        if p[0] == "E" and p[1] == "main" and p[2] == "-" and p[4] != "-": dyn.setdefault((int(p[3], 16), int(p[5], 16)), set()).add(int(p[4]))
out, open_ = [], []
for a in fixed:
    v = ins[None, a]
    t = [int(x.split(":")[-1], 16) for x in v[3]]
    if not t or not 0x4000 <= t[0] < 0x8000: continue
    st, i = None, idx[a] - 1
    if 0xFE80 <= a < 0xFF10 and v[1].startswith("JMP"): st = 0
    n = 0
    while st is None and i >= 0 and n < 14:
        w = ins[None, fixed[i]]
        tt = [int(x.split(":")[-1], 16) for x in w[3]]
        if w[1].startswith("JSR") and tt and tt[0] in SW: st = SW[tt[0]]; st = -1 if st is None else st; break
        m = re.fullmatch(r"(ORA|ANDA) #0x([0-9a-f]+)", w[1])
        if m and int(m[2], 16) & 0x1F in (0, 0x1F):
            st = int(m[2], 16) >> 5 if m[1] == "ORA" else 0; break
        if "TERMINATOR" in w[2] or w[1][:3] in ("RTS", "RTI"): break
        i -= 1; n += 1
    d = dyn.get((a, t[0]), set())
    if d and st is not None and d != {st}: print(f"CONFLICT {a:04X} {v[1]} static {st} dynamic {d}")
    b = min(d) if d else st
    if b is None or b < 0: open_.append(f"{a:04X} {v[1]}"); continue
    out.append(f"flow {a:04X} b{b}   # {v[1]} static={st} seen={sorted(d)}")
open(f"{ROOT}/analysis/map/main.flow", "w").write("\n".join(out) + "\n")
print(len(out), "resolved,", sum("seen=[]" not in x for x in out), "seen in MAME; open:", open_)
