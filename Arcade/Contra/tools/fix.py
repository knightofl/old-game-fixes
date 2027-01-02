#!/usr/bin/env python3
"""Build a ROM set with fixes of original bugs (analysis/fixes/fixes.txt) under runtime/. src/, build/ and roms/ are not touched.
usage: python3 -I tools/fix.py OUTSET ID[,ID...] | all | none [-ID ...]      e.g.  fix.py roms_f_8675 8675      fix.py roms_fix all -C979
Code may grow: the bytes come from (or go to) the unused end of the bank. The checksums are recomputed. Output: runtime/OUTSET/contra.zip, source and symbols.txt in runtime/reloc/OUTSET/<cpu>."""
import os, re, shutil, sys, zipfile
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, ROOT + "/tools")
import asm6809
from asm6809 import split
out, want, minus = sys.argv[1], sys.argv[2], {a[1:] for a in sys.argv[3:]}; assert re.fullmatch(r"roms_\w+", out)
fixes = {}
for l in open(ROOT + "/analysis/fixes/fixes.txt"):
    l = l.rstrip("\n")
    if l.startswith("=="): _, i, cpu, *t = l.split(); fixes[i] = (cpu, []); cur = fixes[i][1]
    elif l and l[0] != "#": m = re.match(r"(?:b(\w):)?([0-9A-F]{4}) ([=+]) ?(.*)$", l); assert m, l; cur.append((m[1], m[2], m[3], [x.strip() for x in m[4].split("|") if x.strip()]))
ids = [i for i in fixes if i not in minus] if want == "all" else [] if want == "none" else want.split(","); assert set(ids) <= set(fixes), set(ids) - set(fixes)
ASM = asm6809.Asm()
def size(mn, op, sym, dp, pc):
    if mn in ("FCB",): return op.count(",") + 1
    if mn == "FDB": return 2 * op.count(",") + 2
    if mn == "FILL": return int(op.split(",")[1])
    ASM.sym = sym; sym["_here"] = pc; ASM.dp = dp; return len(ASM.instruction(mn, op, pc, False))
def build(cpu):
    W = f"{ROOT}/runtime/reloc/{out}/{cpu}"; shutil.rmtree(W, ignore_errors=True); src = os.environ.get("SRC_MAIN") if cpu == "main" and os.environ.get("SRC_MAIN") else f"{ROOT}/src/{cpu}"; shutil.copytree(src, W); osym = {}; asm6809.assemble(W + "/main.asm", osym); dp = 0x10 if cpu == "main" else 0x60
    secs = []; T = {}
    for l in open(W + "/main.asm"):
        if re.match(r"\s+ORG", l): secs.append([])
        elif secs and (m := re.match(r'\s+INCLUDE\s+"([^"]+)"', l)): secs[-1].append(m[1]); T[m[1]] = open(f"{W}/{m[1]}").read().split("\n")
    growth = {}
    for i in ids:
        if fixes[i][0] != cpu: continue
        for bank, ad, how, new in fixes[i][1]:
            hit = [(f, n) for f in T for n, l in enumerate(T[f]) if re.search(rf"; {ad}\b", l) and l[0] == " " and (bank is None and not f.startswith("bank") or bank and re.match(rf"bank{bank}[_.]", f))]
            assert len(hit) == 1, (i, ad, hit); f, n = hit[0]; old = T[f][n]; _, mn, op = split(old); o = []; k = 0
            for x in new:
                if x.endswith(":"): osym[x[:-1]] = int(ad, 16); o.append(x[:-1]); continue
                p = x.split(None, 1); o.append(f"        {p[0]:6} {p[1] if len(p) > 1 else ''}   ; FIX {i}")
            for x in o:
                _, m2, o2 = split(x)
                if m2: k += size(m2, o2, osym, dp, int(ad, 16))
            if how == "=": k -= size(mn, op, osym, dp, int(ad, 16)); o.append("* FIX " + i + " replaced: " + old.strip())
            else: o.append(old)
            T[f][n] = "\n".join(o); sec = next(j for j, s in enumerate(secs) if f in s); growth[sec] = growth.get(sec, 0) + k
    for sec, k in growth.items():
        fs = secs[sec]; fl = [(f, n) for f in fs for n, l in enumerate(T[f]) if not l.startswith("*") and re.search(r"^\s+FILL\b", l)]
        cand = [x for x in fl if int(split(T[x[0]][x[1]])[2].split(",")[1]) - k > 0]
        if cpu == "main" and sec == len(secs) - 1: cand = [x for x in cand if x[0] == "data_stage.asm"]
        assert cand, ("no room", sec, k); f, n = cand[0]; v = split(T[f][n])[2].split(","); T[f][n] = f"        FILL   {v[0]},{int(v[1]) - k}"
    for f in T: open(f"{W}/{f}", "w").write("\n".join(T[f]))
    sym = {}; img, _ = asm6809.assemble(W + "/main.asm", sym); assert len(img) == {"main": 0x20000, "sound": 0x8000}[cpu], hex(len(img)); img = bytearray(img)
    pc = bank = 0; amap = []                                        # old -> new address of every commented line, for the test scripts
    for path, no, line in asm6809.read(W + "/main.asm"):
        _, mn, op = split(line); b = re.match(r"bank(\w)[_.]", os.path.basename(path)); b = b[1] if b else "-"
        if mn == "ORG": pc = int(op.strip("$"), 16); continue
        if mn in (None, "EQU", "SETDP", "END", "INCLUDE"): continue
        m = re.search(r"; ([0-9A-F]{4})\b", line)
        if m and "* FIX" not in line and line[0] == " ": amap.append(f"{b} {m[1]} {pc:04X}")
        pc += len(op) if mn == "FCC" else size(mn, op, sym, dp, pc)
    open(f"{W}/addr.map", "w").write("\n".join(amap) + "\n")
    if cpu == "main" and growth or cpu == "main" and any(fixes[i][0] == cpu for i in ids):
        a = sym["rom_checksums"] - 0x8000 + 0x18000; w1 = sum(img[:0x10000]) & 0xffff; img[a:a + 2] = w1.to_bytes(2, "big"); img[a + 2:a + 6] = bytes(4); rest = sum(img[0x10000:])
        for w2 in range(0x10000):
            x = (w2 - rest - (w2 >> 8) - (w2 & 255)) & 0xffff
            if x <= 510: break
        img[a + 2:a + 6] = bytes([w2 >> 8, w2 & 255, min(x, 255), x - min(x, 255)]); assert sum(img[0x10000:]) & 0xffff == w2
    o0 = {}; asm6809.assemble(f"{ROOT}/src/{cpu}/main.asm", o0); open(f"{W}/symbols.txt", "w").write("\n".join(f"{v:04X} {sym[k]:04X} {k}" for k, v in o0.items() if v >= 0x6000 and k != "_here" and not re.match(r"IO_|K\d_", k)))
    return {"633i02.17a": img[:0x10000], "633m03.18a": img[0x10000:]} if cpu == "main" else {"633e01.12a": img}
parts = {**build("main"), **build("sound")}; os.makedirs(f"{ROOT}/runtime/{out}", exist_ok=True); diff = 0
with zipfile.ZipFile(f"{ROOT}/contra.zip") as z, zipfile.ZipFile(f"{ROOT}/runtime/{out}/contra.zip", "w") as o:
    for n in z.namelist(): d = z.read(n); e = bytes(parts.get(n, d)); assert len(e) == len(d); diff += sum(p != q for p, q in zip(d, e)); o.writestr(n, e)
print(out, len(ids), "fixes", diff, "ROM bytes differ")
