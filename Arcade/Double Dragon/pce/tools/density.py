#!/usr/bin/env python3
"""Comment density of ca65 sources. usage: density.py FILE...   Prints instructions, commented ones, lines inside runs of more than 8 without a comment"""
import os, re, sys
for f in sys.argv[1:]:
    n = c = run = 0; far = []
    for i, l in enumerate(open(f, encoding="utf-8"), 1):
        s = re.sub(r"^(@?\w*:)\s*", "", l.split(";")[0].strip())
        if re.match(r"[a-z]\w*\b", s) and "=" not in s:
            n += 1; run = 0 if ";" in l else run + 1; c += ";" in l
            if run == 9: far.append(i)
        elif ";" in l: run = 0
    print(f"{os.path.basename(f):28} {n:6} instructions {c:6} commented {100 * c / max(1, n):3.0f} %  long runs {len(far)} {far[:12]}")
