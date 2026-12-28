#!/usr/bin/env python3
"""Check analysis/pseudocode: C syntax, that every @ADDR / @bN:ADDR is the start of a line in src, and that a function with an @ADDR behind its head has the name of the label there."""
import glob, os, re, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen import *
bad = 0; G = {}
def gen(cpu):
    if cpu not in G: g = Gen(cpu); G[cpu] = ({(b, l[0]) for b, ls in g.lines.items() for l in ls}, {n.lower(): k for k, n in g.name.items()})
    return G[cpu]
for f in sys.argv[1:] or sorted(glob.glob(f"{ROOT}/analysis/pseudocode/*.c")):
    t = open(f).read(); cpu = "sound" if "sound" in os.path.basename(f) else "sub" if "sub_cpu" in f else "main"; lines, names = gen(cpu)
    refs = re.findall(r"@((?:b\d:)?[0-9A-F]{4})\b", t); miss = [r for r in refs if key(r) not in lines]
    wrong = [(n, a) for n, a in re.findall(r"^\w[\w \*]*?\b(\w+)\([^\n;]*\)[^\n;]*?/\* @((?:b\d:)?[0-9A-F]{4})", t, re.M) if names.get(n.lower()) != key(a)]
    c = subprocess.run(["cc", "-std=c2x", "-Wall", "-Wno-unused", "-fsyntax-only", f], capture_output=True, text=True)
    print(os.path.basename(f), len(t.split("\n")), "lines", len(refs), "addresses", "MISSING " + " ".join(miss) if miss else "", "NAME " + str(wrong) if wrong else "", "ok" if not (miss or wrong or c.returncode) else "")
    if c.stderr: print(c.stderr[:3000])
    bad += len(miss) + len(wrong) + (c.returncode != 0)
sys.exit(bad != 0)
