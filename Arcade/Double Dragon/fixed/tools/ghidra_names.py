#!/usr/bin/env python3
"""usage: python3 -I tools/ghidra_names.py main|sound|sub    all labels and comments as TSV for ghidra_scripts/NamesDD.java"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen import *
g = Gen(sys.argv[1]); n = g.notes
for k, v in sorted(g.name.items(), key=lambda x: (x[0][0] or 0, x[0][1])):
    if g.has(k): print("L", fmt(k), v, sep="\t")
for a, v in sorted(n.ram.items()): print("R", f"{a:04X}", v, sep="\t")
for k, v in n.header.items(): print("H", fmt(k), "\\n".join(v), sep="\t")
for k, v in n.comment.items(): print("C", fmt(k), v, sep="\t")
