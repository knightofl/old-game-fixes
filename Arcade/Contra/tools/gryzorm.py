#!/usr/bin/env python3
"""Undo the scrambled wiring of the two program ROMs of the Modular System copy (MAME gryzorm) by comparing statistics with gryzor / gryzor1.
usage: python3 -I tools/gryzorm.py      -> build/gryzorm_17a.bin, build/gryzorm_18a.bin and the wiring; nothing in roms/ is changed.
Method: a permutation of data lines keeps the number of 1 bits of a byte, a permutation of the address lines A0-A11 stays inside a 4 KB page. So each line is recognised by its counts in the 16 pages."""
import os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def rd(p): return open(f"{ROOT}/roms/{p}", "rb").read()
M = {"17a": rd("gryzorm/mod_3-2_gz302_27512.ic13"), "18a": rd("gryzorm/mod_3-2_gz301_27512.ic14")}
G = {"gryzor": {"17a": rd("gryzor/633j02.17a"), "18a": rd("gryzor/633j03.18a")}, "gryzor1": {"17a": rd("gryzor1/633g3.17a"), "18a": rd("gryzor1/633g2.18a")}}
pc = [bin(i).count("1") for i in range(256)]
def dvec(d, b): return [sum(v >> b & 1 for v in d[p:p + 4096]) for p in range(0, 65536, 4096)]
def avec(d, l): return [sum(pc[d[p + x]] for x in range(4096) if x >> l & 1) for p in range(0, 65536, 4096)]
def match(A, B):
    """assign rows of A to rows of B, smallest distance first"""
    c = sorted((sum(abs(x - y) for x, y in zip(a, b)), i, j) for i, a in enumerate(A) for j, b in enumerate(B)); r, used, worst = {}, set(), 0
    for v, i, j in c:
        if i not in r and j not in used: r[i] = j; used.add(j); worst = max(worst, v)
    return [r[i] for i in range(len(A))], worst
def solve(m, g):
    db, w1 = match([dvec(m, b) for b in range(8)], [dvec(g, b) for b in range(8)]); al, w2 = match([avec(m, l) for l in range(12)], [avec(g, l) for l in range(12)])
    tab = [sum((v >> i & 1) << db[i] for i in range(8)) for v in range(256)]; out = bytearray(65536)
    for x in range(65536): out[(x & 0xF000) | sum((x >> i & 1) << al[i] for i in range(12))] = tab[m[x]]
    return bytes(out), db, al, w1, w2
DATA, ADDR = [3, 2, 4, 6, 1, 7, 0, 5], [5, 11, 9, 1, 3, 7, 2, 0, 4, 6, 8, 10]      # result for 17a; the same board, so the same wiring for 18a (checked: 18a then agrees best)
def undo(m, db=DATA, al=ADDR):
    tab = [sum((v >> i & 1) << db[i] for i in range(8)) for v in range(256)]; out = bytearray(65536)
    for x in range(65536): out[(x & 0xF000) | sum((x >> i & 1) << al[i] for i in range(12))] = tab[m[x]]
    return bytes(out)
if __name__ == "__main__":
    os.makedirs(ROOT + "/build", exist_ok=True); _, db, al, _, _ = solve(M["17a"], G["gryzor"]["17a"]); print("found from 17a:", db, al); assert (db, al) == (DATA, ADDR)
    for chip in M:
        o = undo(M[chip]); open(f"{ROOT}/build/gryzorm_{chip}.bin", "wb").write(o); print(chip, {s: sum(a == b for a, b in zip(o, G[s][chip])) for s in G}, "of 65536 bytes equal")
    d = undo(M["18a"])
    for name, pat in (("as in every other set", "81012208ee26a6548b102013"), ("as in gryzor1", "81012200ee26a6548b102813")):
        k = d.find(bytes.fromhex(pat)); print("cshot_aim", name, hex(k) if k >= 0 else "no")
