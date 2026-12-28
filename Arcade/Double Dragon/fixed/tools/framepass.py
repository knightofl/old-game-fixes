#!/usr/bin/env python3
"""args: A.frames B.frames (tools/mame/frames.lua)   passes of the main loop in which the two builds have no picture in common. A read outside of a table may cost other cycles
after moving code (falling objects, b4:4154); frames then shift by one while the game stays the same."""
import sys
def rd(f):
    v = {}
    for l in open(f): a = l.split(); v.setdefault(a[3], set()).add(a[1])
    v.pop("pass=0", 0); return v
A, B = rd(sys.argv[1]), rd(sys.argv[2]); bad = [k for k in A if k in B and not A[k] & B[k]]
print(f"  by pass: {len(A)} and {len(B)} passes, {len(bad)} without a common picture", bad[:5])
