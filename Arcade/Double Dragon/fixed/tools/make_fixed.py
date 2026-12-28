#!/usr/bin/env python3
"""Work folder fixed/ for the version with the original bugs corrected (tools/bugfix.py): the same tools (links), but patched regions, notes and listing.

usage: python3 -I tools/make_fixed.py        then  fixed/tools/iterate.sh ; python3 -I tools/make_fixed.py notes ; python3 -I fixed/tools/gen.py main ...
Everything in fixed/ is generated except fixed/notes (comments for the changed instructions, edited by hand)."""
import glob, os, re, shutil, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); X = ROOT + "/fixed"
src = open(ROOT + "/tools/bugfix.py", encoding="utf-8").read(); ns = {}; exec(src[src.index("FIX = {"):src.index("P = [")], ns); FIX = {n: f for n, f in ns["FIX"].items() if f[0] == "+"}
rng = {}                                                    # (cpu, bank, address) of every byte inside a patch -> name
for n, (_, t, ps) in FIX.items():
    for a, old, new in ps:
        cpu = "sound" if a[0] == "s" else "main"; b = int(a[1]) if a[0] == "b" else None; a = int(a.split(":")[-1], 16)
        for i in range(len(old) // 2): rng[cpu, b, a + i] = (n, old[2 * i:2 * i + 2] != new[2 * i:2 * i + 2])
def link(to, at):
    if os.path.lexists(at): os.remove(at)
    os.makedirs(os.path.dirname(at), exist_ok=True); os.symlink(os.path.relpath(to, os.path.dirname(at)), at)
def key(s): return (int(s[1]), int(s[3:], 16)) if s[0] == "b" and ":" in s else (None, int(s, 16))
def notes():
    import importlib.util
    ld = {}
    for cpu in ("main", "sound", "sub"):
        ins = {}
        for l in open(f"{X}/analysis/dump/{cpu}/insns.tsv"): p = l.split("\t"); ins[key(p[0])] = len(p[1]) // 2
        out = f"{X}/analysis/notes/{cpu}"; shutil.rmtree(out, ignore_errors=True); os.makedirs(out); drop = []
        for f in sorted(glob.glob(f"{ROOT}/analysis/notes/{cpu}/*.notes")):
            keep = []
            for l in open(f, encoding="utf-8"):
                m = re.match(r"([LHCDNPS]) ((?:b\d:)?[0-9A-F]{4})\b", l)
                if m:
                    b, a = key(m[2]); n = ins.get((b, a), 1)
                    if m[1] == "D":
                        if any((b, a + i) in ins for i in range(int(l.split()[2], 16))): drop.append(l.strip()); continue
                    elif (cpu, b, a) in rng and (m[1] in "CNP" and any(rng.get((cpu, b, a + i), (0, 0))[1] for i in range(n)) or any((b, a - i) in ins and ins[b, a - i] > i for i in (1, 2, 3, 4))): drop.append(l.strip()); continue
                keep.append(l)
            open(f"{out}/{os.path.basename(f)}", "w", encoding="utf-8").writelines(keep)
        if os.path.exists(f"{X}/notes/{cpu}.notes"): shutil.copy(f"{X}/notes/{cpu}.notes", f"{out}/zzz_fixed.notes")
        print(cpu, "notes left out:", len(drop)); print("\n".join("  " + d[:200] for d in drop))
if sys.argv[1:] == ["notes"]: notes(); sys.exit()
subprocess.run([sys.executable, "-I", ROOT + "/tools/bugfix.py"], check=True)
os.makedirs(X + "/notes", exist_ok=True); open(X + "/bugfix.mark", "w").write("marks this folder for pce/tools/build.py\n")
link(ROOT + "/tools", X + "/tools"); link(ROOT + "/pce/tools", X + "/pce/tools"); link(ROOT + "/pce/asm", X + "/pce/asm"); link(ROOT + "/build_fix/ddragon", X + "/roms/ddragon"); link(ROOT + "/runtime/prof", X + "/runtime/prof")
link(ROOT + "/ghidra/config", X + "/ghidra/config"); link(ROOT + "/ghidra/ext", X + "/ghidra/ext")
R = lambda n: open(f"{ROOT}/build_fix/ddragon/{n}", "rb").read(); os.makedirs(X + "/regions", exist_ok=True)
new = {"main_fixed_8000": R("21j-1.26"), "sound_8000": R("21j-0-1"), **{f"main_bank{b}_4000": (R("21j-2-3.25") + R("21a-3.24") + R("21j-4.23"))[b * 0x4000:(b + 1) * 0x4000] for b in range(6)}}
for f in glob.glob(ROOT + "/regions/*.bin"):
    n = os.path.basename(f)[:-4]
    if n in new:
        old = open(f, "rb").read(); assert len(old) == len(new[n]); d = sum(x != y for x, y in zip(old, new[n]))
        if os.path.lexists(f"{X}/regions/{n}.bin"): os.remove(f"{X}/regions/{n}.bin")
        open(f"{X}/regions/{n}.bin", "wb").write(new[n]); print(n, d, "bytes changed")
    else: link(f, f"{X}/regions/{n}.bin")
for d in ("map", "dump"): shutil.rmtree(f"{X}/analysis/{d}", ignore_errors=True); shutil.copytree(f"{ROOT}/analysis/{d}", f"{X}/analysis/{d}")
os.makedirs(X + "/runtime/log", exist_ok=True)              # execution records without the patched places
for f in glob.glob(ROOT + "/runtime/log/*.cov"):
    o = []
    for l in open(f):
        p = l.split()
        if p[0] == "X" and p[1] in ("main", "snd") and ({"main": "main", "snd": "sound"}[p[1]], None if p[2] == "-" else int(p[2]), int(p[3], 16)) in rng: continue
        o.append(l)
    open(f"{X}/runtime/log/{os.path.basename(f)}", "w").writelines(o)
notes()
