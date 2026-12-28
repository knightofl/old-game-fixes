#!/usr/bin/env python3
"""Assemble src/ and compare with the ROMs. Output build/. Exit status 0 only if every byte matches. usage: python3 -I tools/build.py [cpu]"""
import hashlib, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, ROOT + "/tools")
import asm6301, asm6809
P = {"main": [("21j-2-3.25", 0, 0x8000), ("21a-3.24", 0x8000, 0x8000), ("21j-4.23", 0x10000, 0x8000), ("21j-1.26", 0x18000, 0x8000)],
     "sound": [("21j-0-1", 0, 0x8000)], "sub": [("21jm-0.ic55", 0, 0x4000)]}
def main():
    os.makedirs(ROOT + "/build", exist_ok=True); ok = True
    for cpu in sys.argv[1:] or P:
        img, _ = (asm6301 if cpu == "sub" else asm6809).assemble(f"{ROOT}/src/{cpu}/main.asm"); open(f"{ROOT}/build/{cpu}.img", "wb").write(img)
        size = sum(p[2] for p in P[cpu]); ok &= len(img) == size
        if len(img) != size: print(cpu, "SIZE", len(img), "expected", size)
        for n, o, s in P[cpu]:
            got, ref = img[o:o + s], open(f"{ROOT}/roms/ddragon/{n}", "rb").read(); open(f"{ROOT}/build/{n}", "wb").write(got); ok &= got == ref
            bad = [i for i in range(min(len(got), s)) if got[i] != ref[i]]
            print(cpu, n, hashlib.sha256(got).hexdigest(), "IDENTICAL" if got == ref else f"{len(bad)} bytes differ, first offset {bad[:1]}")
    sys.exit(0 if ok else 1)


if __name__ == "__main__": main()
