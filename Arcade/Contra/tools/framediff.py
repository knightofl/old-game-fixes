#!/usr/bin/env python3
"""Compare two recordings of tools/mame/frames.lua. usage: framediff.py NAME BASE OTHER.  Picture and state (video RAM, hardware writes, variables) and sound (YM2151 writes) are judged apart."""
import re, sys
n, a, b = sys.argv[1:4]; A, B = [open(p).read().split("\n")[:-1] for p in (a, b)]; cut = lambda l: re.sub(r" ym=\S+ n=\d+", "", l); ym = lambda l: re.search(r"ym=\S+ n=\d+", l)[0]
def first(f): return next((i for i, (x, y) in enumerate(zip(A, B)) if f(x) != f(y)), None)
p, s = first(cut), first(ym)
if len(A) != len(B): print(n, "LENGTH", len(A), len(B))
print(f"{n}: {len(A)} frames; picture and state", "same" if p is None else f"DIFFERENT from frame {p + 1}", "; sound", "same" if s is None else f"DIFFERENT from frame {s + 1}")
if p is not None: print("  <", A[p][:200]); print("  >", B[p][:200])
if s is not None: print("  <", ym(A[s]), " >", ym(B[s]))
