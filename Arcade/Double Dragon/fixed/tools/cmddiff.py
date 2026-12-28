#!/usr/bin/env python3
"""Compare the sound commands of arcade and port recorded by cmdsync.lua. args: tagA tagB"""
import collections, difflib, os, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/log/"
a, b = ([l.split()[:2] for l in open(R + t + ".cmd")] for t in sys.argv[1:3])
print(len(a), len(b), "commands; used:", " ".join(f"{k}:{v}" for k, v in sorted(collections.Counter(x[1] for x in a).items())))
n = 0
for op, i, j, k, l in difflib.SequenceMatcher(None, [x[1] for x in a], [x[1] for x in b], False).get_opcodes():
    if op != "equal":
        n += 1
        if n <= 12: print(op, "arcade", [" ".join(x) for x in a[i:j]][:8], "port", [" ".join(x) for x in b[k:l]][:8])
print("differences", n)
