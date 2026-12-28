#!/usr/bin/env python3
"""Assemble src/main.asm and split it into the three program ROMs.

usage: python3 -I tools/build.py          compare with roms/, exit status 0 only if every byte matches
       python3 -I tools/build.py --mod    modified game: fix the self-test checksums, write build_mod/
"""
import hashlib
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from asm6809 import assemble  # noqa: E402

PARTS = [("477l03.d9", 0x6000, 0x2000), ("477l04.d10", 0x8000, 0x4000),
         ("477l05.d11", 0xC000, 0x4000)]


def fix_checksums(image, table):
    """rom_checksum_tbl holds the 16 bit byte sum of each ROM; the third ROM contains the table, so
    the two spare bytes after it are used to make its sum come out right."""
    image = bytearray(image)
    t = table - 0x6000
    if table < 0xC000:
        sys.exit("rom_checksum_tbl must stay in the third ROM")
    s1, s2 = sum(image[:0x2000]) & 0xFFFF, sum(image[0x2000:0x6000]) & 0xFFFF
    image[t:t + 8] = s1.to_bytes(2, "big") + s2.to_bytes(2, "big") + bytes(4)
    rest = sum(image[0x6000:])
    for spare in range(511):
        want = (rest + spare) & 0xFFFF
        for total in range(want, want + 511):
            v = total & 0xFFFF
            if (rest + spare + (v >> 8) + (v & 255)) & 0xFFFF == v:
                image[t + 4:t + 8] = v.to_bytes(2, "big") + bytes([min(spare, 255), max(spare - 255, 0)])
                assert sum(image[0x6000:]) & 0xFFFF == v
                return bytes(image)
    sys.exit("no checksum solution")


def build(main, outdir, mod):
    sym = {}
    image, start = assemble(main, sym)
    if start != 0x6000 or len(image) != 0xA000:
        sys.exit(f"bad image: start={start:#x} length={len(image):#x}")
    if mod:
        image = fix_checksums(image, sym["rom_checksum_tbl"])
    os.makedirs(outdir, exist_ok=True)
    ok = True
    for name, addr, size in PARTS:
        got = image[addr - 0x6000:addr - 0x6000 + size]
        ref = open(os.path.join(ROOT, "roms", name), "rb").read()
        open(os.path.join(outdir, name), "wb").write(got)
        diff = [i for i in range(size) if got[i] != ref[i]]
        ok &= not diff
        state = "OK" if not diff else f"{len(diff)} bytes differ from the original, first ${addr + diff[0]:04X}"
        print(f"{name:12} sha1 {hashlib.sha1(got).hexdigest()} {state}")
    return ok


if __name__ == "__main__":
    mod = sys.argv[1:] == ["--mod"]
    same = build(os.path.join(ROOT, "src/main.asm"), os.path.join(ROOT, "build_mod" if mod else "build"), mod)
    sys.exit(0 if same or mod else 1)
