#!/usr/bin/env python3
"""src/를 조립해 프로그램 ROM으로 나누고 원본과 비교한다.

usage: python3 -I tools/build.py     모든 바이트가 원본과 같을 때만 종료 코드 0
"""
import hashlib
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import asm6809  # noqa: E402
import asmz80  # noqa: E402

CPUS = [("main", asm6809, 0x6000, 0xA000,
         [("n14.11c", 0x6000, 0x2000), ("o13.12a", 0x8000, 0x4000), ("o17.12d", 0xC000, 0x4000)]),
        ("sound", asmz80, 0x0000, 0x2000, [("n10.6e", 0x0000, 0x2000)])]
if os.path.exists(os.path.join(ROOT, "rom", "l14.11c")):        # hs/ (mikiehs)
    CPUS = [CPUS[0][:4] + ([("l14.11c", 0x6000, 0x2000), ("m13.12a", 0x8000, 0x4000), ("m17.12d", 0xC000, 0x4000)],),
            CPUS[1][:4] + ([("h10.6e", 0x0000, 0x2000)],)]


def main():
    ok = True
    os.makedirs(os.path.join(ROOT, "build"), exist_ok=True)
    for cpu, asm, base, size, parts in CPUS:
        image, start = asm.assemble(os.path.join(ROOT, "src", cpu, "main.asm"))
        if start != base or len(image) != size:
            print(f"{cpu}: bad image start={start:#x} length={len(image):#x}")
            ok = False
        for name, addr, n in parts:
            got = image[addr - base:addr - base + n]
            ref = open(os.path.join(ROOT, "rom", name), "rb").read()
            open(os.path.join(ROOT, "build", name), "wb").write(got)
            diff = [i for i in range(min(len(got), n)) if got[i] != ref[i]]
            same = got == ref
            ok &= same
            print(f"{cpu:6}{name:9} sha1 {hashlib.sha1(got).hexdigest()} "
                  + ("OK" if same else f"DIFF {len(diff)} bytes, first ${addr + diff[0]:04X}" if diff else "DIFF size"))
    return ok


if __name__ == "__main__":
    sys.exit(0 if main() else 1)
