#!/usr/bin/env python3
"""Sound CPU: handler addresses stored as constants (LDU/LDX/LDD #code followed by a store of the same register into a
handler slot) and the two start tables. Writes analysis/map/sound.flow. A constant whose store is not a known slot is printed."""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from status import load, ROOT
ins = load("sound"); ks = sorted(k[1] for k in ins); ix = {a: i for i, a in enumerate(ks)}
SLOT = {",Y", "0x9,X"}; out, odd = {}, {}
for a in ks:
    m = re.match(r"LD([XUD]) #0x([0-9a-f]+)$", ins[None, a][1])
    if not m or int(m[2], 16) < 0x8000 or int(m[2], 16) >= 0xFF00: continue
    r, v = m[1], int(m[2], 16)
    for b in ks[ix[a] + 1:ix[a] + 4]:
        t = ins[None, b][1]
        if s := re.match(rf"ST{r} (.*)$", t): (out if s[1].strip() in SLOT else odd).setdefault(v, []).append((a, s[1])); break
        if re.match(rf"(LD{r}|JSR|LEA{r}|BSR|RTS)", t): break
open(f"{ROOT}/analysis/map/sound.flow", "w").write("".join(f"code {v:04X}   # {' '.join(f'{x:04X}' for x, _ in u)}\n" for v, u in sorted(out.items())))
print("handlers", len(out)); [print(f"odd {v:04X} {[(hex(x), s) for x, s in u]}") for v, u in sorted(odd.items())]
