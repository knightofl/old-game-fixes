#!/usr/bin/env python3
"""Relocation test build: insert unused bytes between routines and data blocks so that addresses move. The original src/, build/ and roms/ are not touched.

usage: python3 -I tools/relocate.py main|sound code|data SEED OUTSET [BASESET]
  code  pads only after code that cannot fall through (RTS, JMP, BRA ...) and at the start of a bank
  SEED  a number (random places and sizes) or K/N: part K of N, together the N parts use every possible place once
  data  also in front of every documented data block (comment + label)
Places listed in analysis/map/keep_together.txt are left alone. Timing is unchanged, so a run can be compared frame by frame with the original. The bytes come from the unused end of each bank (bank 3 has none).
Output: runtime/reloc/OUTSET/src and runtime/OUTSET/contra.zip (other ROMs from runtime/BASESET, default roms); map of the pads: runtime/reloc/OUTSET/pads.txt
The two checksums at rom_checksums are corrected ($80EA is used to balance ROM 18A)."""
import os, random, re, shutil, sys, zipfile
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, ROOT + "/tools")
import asm6809
from asm6809 import AsmError, split
cpu, mode, seed, out = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]; base = sys.argv[5] if len(sys.argv) > 5 else "roms"
PART = [int(x) for x in seed.split("/")] if "/" in seed else None; rnd = random.Random(int(seed) if not PART else 0); CNT = [0, 0]; W = f"{ROOT}/runtime/reloc/{out}"; D = f"{W}/src"
assert out != base and not os.path.isabs(out) and ".." not in out
shutil.rmtree(W, ignore_errors=True); shutil.copytree(f"{ROOT}/src/{cpu}", D)
END = re.compile(r"(RTS|RTI|JMP|BRA|LBRA)$"); NODATA = {"EQU", "SETDP", "ORG", "INCLUDE", "END"}
# sections = files between two ORG
secs, cur = [], None
for l in open(D + "/main.asm"):
    if re.match(r"\s+ORG", l): cur = []; secs.append(cur)
    elif cur is not None and (m := re.match(r'\s+INCLUDE\s+"([^"]+)"', l)): cur.append(m[1])
def size(mn, op):
    if mn == "FCB": return op.count(",") + 1
    if mn == "FDB": return 2 * op.count(",") + 2
    if mn == "FILL": return int(op.split(",")[1])
    return None
texts = {f: open(f"{D}/{f}").read().split("\n") for s in secs for f in s}
pads = []   # [section, file, line index, bytes]
def trim(f, end, n):
    """take n unused bytes away in front of line index end"""
    i = end; t = texts[f]
    while n:
        i -= 1; lab, mn, op = split(t[i]); k = mn and size(mn, op)
        if not k: continue
        assert not lab or mn == "FILL" or n < k, (f, i, t[i])
        assert set(x.strip() for x in (op.split(",")[:1] if mn == "FILL" else op.split(","))) <= {"$FF", "$00"}, (f, i, t[i])   # only unused bytes
        c = min(k, n); n -= c; vals = op.split(",")
        if mn == "FILL": t[i] = f"        FILL   {vals[0]},{k - c}"
        elif c == k: t[i] = "* trimmed"
        else: q = k - c; w = 1 if mn == "FCB" else 2; assert q % w == 0; t[i] = f"        {mn}    " + ",".join(vals[:q // w])
def places(sec, files, lo=None, hi=None):
    r = []; prev = None; first = True; fresh = True; head = False
    for f in files:
        for i, l in enumerate(texts[f]):
            if (f, i) == lo: r = []; first = False
            if (f, i) == hi: return r
            if l.startswith("*"): head = True; continue
            lab, mn, op = split(l)
            if mn in NODATA or (mn is None and not lab): continue
            if fresh:
                if first and lo is None: r.append((f, i, "start"))
                elif prev in ("FCB", "FDB", "FCC", "FILL"):
                    if lab and head and mode == "data": r.append((f, i, "data"))
                elif prev and END.match(prev): r.append((f, i, "code"))
                first = False
            if mn: prev = mn + ("" if mn not in ("PULS", "PULU") or "PC" not in op.split(",") else ""); prev = "RTS" if mn == "PULS" and "PC" in op.split(",") else mn; fresh = True; head = False
            else: fresh = False
    return r
KEEP = {f.split()[1] for f in open(f"{ROOT}/analysis/map/keep_together.txt") if f.startswith(cpu + " ")}
def choose(cand, budget):
    keep = {(f, i) for f, i, k in cand if split(texts[f][i])[0] in KEEP}
    only = os.environ.get("RELOC_ONLY"); only = None if only is None else set(only.split(","))   # FILE:LINE,... only these pads (tools/reloc_bisect.py)
    got = choose_all(cand, budget); return [g for g in got if (g[0], g[1]) not in keep and (only is None or f"{g[0]}:{g[1] + 1}" in only)]
def choose_all(cand, budget):
    if PART:                                                        # every place once: part k of n, one byte each
        c = cand[PART[0]::PART[1]]; CNT[0] += len(cand); CNT[1] += max(0, len(c) - budget); return [[f, i, 1, k] for f, i, k in c[:budget]]
    got = []; must = [c for c in cand if c[2] == "start"]; rest = [c for c in cand if c[2] != "start"]; rnd.shuffle(rest)
    for f, i, k in must + rest:
        n = rnd.randint(1, 3) if k != "start" else rnd.randint(1, 9)
        if n > budget: continue
        got.append([f, i, n, k]); budget -= n
        if budget <= 0: break
    return got
plan = []
for si, files in enumerate(secs):
    if cpu == "main" and si == len(secs) - 1:                       # fixed ROM: two unused areas; everything between them also moves down
        f1 = "data_stage.asm"; i1 = next(i for i, l in enumerate(texts[f1]) if "FILL" in l and not l.startswith("*"))
        f2 = files[-1]; i2 = next(i for i, l in enumerate(texts[f2]) if "FILL" in l and not l.startswith("*"))
        a = [p for p in places(si, files, None, (f1, i1)) if p[2] != "start"]; b = places(si, files, (f1, i1 + 1), (f2, i2))
        plan.append((choose(a, 200), f1, i1 + 1, 0)); plan.append((choose(b, 100), f2, i2 + 1, rnd.randint(43, 50)))
        continue
    if cpu == "sound":                                              # one unused area in front of the vectors
        f = files[-1]; e = next(i for i, l in enumerate(texts[f]) if "FILL" in l and not l.startswith("*"))
        plan.append((choose(places(si, files, None, (f, e)), 1500), f, e + 1, 0)); continue
    f = files[-1]; t = texts[f]; n, i, last = 0, len(t), None       # length of the unused end
    while i:
        i -= 1; lab, mn, op = split(t[i]); k = mn and size(mn, op)
        if mn is None or mn in NODATA:
            if lab: break
            continue
        if not k: break
        v = op.split(","); v = v[:1] if mn == "FILL" else v; w = {x.strip() for x in v}
        if mn == "FDB" or len(w) != 1 or (last and w != last) or not w <= {"$FF", "$00"}: break
        last = w; n += k
        if lab: break
    n = min(n, 1000 if cpu == "sound" else 300); cand = places(si, files)
    if n < 4: print(f"section {si}: no unused bytes, {len(cand)} places not tested"); continue
    plan.append((choose(cand, n - 2), f, len(t), 0))
class Err(Exception): pass
def write(plan):
    sv = {f: list(t) for f, t in texts.items()}; tot = 0
    for got, f, end, extra in plan:
        n = sum(g[2] for g in got); tot += n
        if extra:                                                   # move the part between the free areas down by extra bytes
            trim("data_stage.asm", 1 + next(i for i, l in enumerate(texts["data_stage.asm"]) if "FILL" in l and not l.startswith("*")), extra); t = texts[f]; k = end - 1; v = split(t[k])[2].split(","); t[k] = f"        FILL   {v[0]},{int(v[1]) + extra}"
        trim(f, end, n)
    byf = {}
    for got, *_ in plan:
        for f, i, n, k in got: byf.setdefault(f, []).append((i, n))
    lines = {}
    for f, t in texts.items():
        o = []; add = dict(byf.get(f, [])); mp = {}
        for i, l in enumerate(t):
            if i in add: o.append("        FCB    " + ",".join(["$FF"] * add[i]) + " ; PAD")
            mp[len(o) + 1] = i; o.append(l)
        open(f"{D}/{f}", "w").write("\n".join(o)); lines[f] = mp
    texts.update(sv); return tot, lines
bad = []
orig = asm6809.Asm.instruction
def ins(self, mn, op, pc, final):
    try: return orig(self, mn, op, pc, final)
    except AsmError as e:
        if "branch out of range" not in str(e): raise
        bad.append((pc, self.value(op, False))); return b"\x20\x00"
asm6809.Asm.instruction = ins
for rnd_no in range(60):
    tot, _ = write(plan); bad.clear(); sym = {}; img, _s = asm6809.assemble(D + "/main.asm", sym)
    if not bad: break
    # drop one pad inside each branch that no longer reaches: addresses of the pads from the source labels are not known, so assemble with marks
    pos = {}; pc = 0; n = 0
    for path, no, line in asm6809.read(D + "/main.asm"):
        lab, mn, op = split(line)
        if mn == "ORG": pc = int(op.strip("$"), 16); n += 1
        elif mn in NODATA or mn is None: pass
        else:
            if "; PAD" in line: pos[(n - 1, pc)] = (os.path.basename(path), no)
            a = asm6809.Asm(); a.sym = sym; a.dp = 0x10 if cpu == "main" else 0; k = size(mn, op)
            pc += k if k is not None else (len(op) if mn == "FCC" else 0)
            if k is None and mn != "FCC":
                a.sym["_here"] = pc; pc += len(orig(a, mn, op, pc, False))
    drop = set()
    for p, tgt in bad:
        lo, hi = min(p, tgt), max(p, tgt); inside = [v for (s, x), v in pos.items() if lo <= x < hi]
        if inside: drop.add(rnd.choice(inside))
    # translate line numbers of the written files into pads
    kill = set()
    for f, no in drop:
        cnt = sum(1 for l in open(f"{D}/{f}").read().split("\n")[:no] if "; PAD" in l); kill.add((f, cnt))
    order = {}
    for got, *_ in plan:
        for g in got: order.setdefault(g[0], []).append(g)
    dead = [sorted(v, key=lambda g: g[1])[c - 1] for f, v in order.items() for (ff, c) in kill if ff == f]
    for got, *_ in plan: got[:] = [g for g in got if g not in dead]
else: sys.exit("branches still out of range")
size_ok = {"main": 0x20000, "sound": 0x8000}[cpu]; assert len(img) == size_ok, len(img); img = bytearray(img)
if cpu == "main":
    a = sym["rom_checksums"] - 0x8000 + 0x18000; w1 = sum(img[:0x10000]) & 0xffff; img[a:a + 2] = w1.to_bytes(2, "big"); img[a + 2:a + 6] = bytes(4); rest = sum(img[0x10000:]); 
    for w2 in range(0x10000):
        x = (w2 - rest - (w2 >> 8) - (w2 & 255)) & 0xffff
        if x <= 510: break
    img[a + 2:a + 6] = bytes([w2 >> 8, w2 & 255, min(x, 255), x - min(x, 255)]); assert sum(img[0x10000:]) & 0xffff == w2
parts = {"633i02.17a": img[:0x10000], "633m03.18a": img[0x10000:]} if cpu == "main" else {"633e01.12a": img}
os.makedirs(f"{ROOT}/runtime/{out}", exist_ok=True); diff = 0
with zipfile.ZipFile(f"{ROOT}/contra.zip" if base == "roms" else f"{ROOT}/runtime/{base}/contra.zip") as z, zipfile.ZipFile(f"{ROOT}/runtime/{out}/contra.zip", "w") as o:
    for n in z.namelist():
        d = z.read(n); e = bytes(parts.get(n, d)); diff += sum(p != q for p, q in zip(d, e)); o.writestr(n, e)
np = [g for got, *_ in plan for g in got]
osym = {}; asm6809.assemble(f"{ROOT}/src/{cpu}/main.asm", osym); lab = [k for k, v in osym.items() if v >= 0x6000 and k != "_here" and not re.match(r"IO_|K\d_", k)]
open(W + "/pads.txt", "w").write("\n".join(f"{f}:{i + 1} {n} {k}" for f, i, n, k in np)); open(W + "/symbols.txt", "w").write("\n".join(f"{osym[k]:04X} {sym[k]:04X} {k}" for k in lab))
print(f"{cpu} {mode} seed {seed}: {len(np)} pads, {tot} bytes, {sum(osym[k] != sym[k] for k in lab)} of {len(lab)} labels moved, {diff} ROM bytes differ, passes {rnd_no + 1}" + (f", {CNT[0]} possible places, {CNT[1]} of this part without room" if PART else ""))
