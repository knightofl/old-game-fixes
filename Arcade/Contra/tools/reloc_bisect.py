#!/usr/bin/env python3
"""Find the inserted bytes that change the behaviour. usage: reloc_bisect.py K/N SCENARIO SECONDS   (part K of N of `relocate.py main data`; SCENARIO as in reloc_test.sh)
Splits the pads into 8 groups, runs each group alone and goes on with the groups that differ from the original."""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); part, sc, sec = sys.argv[1], sys.argv[2], int(sys.argv[3])
P = "K_PLAY=1 K_KEEP=1 K_GOD=1 K_WEAK=1"; t = open(ROOT + "/tools/reloc_test.sh").read(); m = re.search(rf"\br {sc} ([^&]*)&", t); env0 = dict(x.split("=") for x in m[1].replace("$P", P).split())
def run(tag, only, romset=None):
    e = dict(os.environ, **env0, K_TAG="bis_" + tag, K_OUT="bis_" + tag)
    if romset: e["K_ROMS"] = romset
    else:
        r = subprocess.run([sys.executable, "-I", ROOT + "/tools/relocate.py", "main", "data", part, "roms_bis_" + tag], env=dict(os.environ, RELOC_ONLY=",".join(only)), capture_output=True, text=True); assert r.returncode == 0, r.stderr + r.stdout
        e["K_ROMS"] = "roms_bis_" + tag
    subprocess.run([ROOT + "/tools/mame.sh", "frames.lua", str(sec)], env=e, capture_output=True); return open(f"{ROOT}/runtime/log/bis_{tag}.frames").read()
subprocess.run([sys.executable, "-I", ROOT + "/tools/relocate.py", "main", "data", part, "roms_bis_all"], check=True, capture_output=True)
pads = [l.split()[0] for l in open(f"{ROOT}/runtime/reloc/roms_bis_all/pads.txt")]; f, tag = "", f"{part[0]}{sc}"; base = run(tag + "base", [], "roms"); n = 0; todo = [pads]; found = []
with ThreadPoolExecutor(8) as ex:
    while todo:
        jobs = []
        for g in todo: k = max(1, -(-len(g) // 8)); jobs += [g[i:i + k] for i in range(0, len(g), k)]
        res = list(ex.map(lambda x: run(f"{tag}{x[0] % 8}_{x[0]}", x[1]), enumerate(jobs))); todo = []
        for j, r in zip(jobs, res):
            if r != base: found.append(j[0]) if len(j) == 1 else todo.append(j)
for x in found:
    fn, no = x.split(":"); L = open(f"{ROOT}/src/main/{fn}").read().split("\n"); no = int(no); print("CULPRIT", part, sc, x); print("\n".join("   " + l[:150] for l in L[max(0, no - 4):no + 3]))
if not found: print("no single culprit", part, sc)
