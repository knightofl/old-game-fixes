#!/usr/bin/env python3
"""Show the current Ghidra listing for address ranges; gaps are shown as hex bytes.

usage: python3 -I tools/show.py START END [START END ...]     (hex)
       python3 -I tools/show.py --gaps                         list undecoded ranges
       python3 -I tools/show.py --ind                          list indirect dispatch sites
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load():
    rom = open(os.path.join(ROOT, "analysis/maincpu_6000.bin"), "rb").read()
    ins = {}
    with open(os.path.join(ROOT, "analysis/dump/insns.tsv")) as f:
        for line in f:
            p = line.rstrip("\n").split("\t")
            ins[int(p[0], 16)] = (bytes.fromhex(p[1]), p[2])
    return rom, ins


def gaps(ins, lo=0x6000, hi=0x10000):
    a = lo
    start = None
    out = []
    while a < hi:
        if a in ins:
            if start is not None:
                out.append((start, a))
                start = None
            a += len(ins[a][0])
        else:
            if start is None:
                start = a
            a += 1
    if start is not None:
        out.append((start, hi))
    return out


def main():
    rom, ins = load()
    args = sys.argv[1:]
    if args == ["--gaps"]:
        total = 0
        for s, e in gaps(ins):
            total += e - s
            print(f"{s:04x}-{e - 1:04x} {e - s:5d}  {rom[s - 0x6000:s - 0x6000 + 12].hex(' ')}")
        print("gap bytes:", total)
        return
    if args == ["--ind"]:
        for a in sorted(ins):
            t = ins[a][1]
            if re.match(r"(JMP|JSR) .*(\[|,[XYUS])|(TFR|EXG) .*PC", t):
                print(f"{a:04x} {t}")
        return
    for s, e in zip(args[::2], args[1::2]):
        a, end = int(s, 16), int(e, 16)
        while a < end:
            if a in ins:
                b, t = ins[a]
                print(f"{a:04x} {b.hex():10s} {t}")
                a += len(b)
                if re.match(r"(RTS|RTI|JMP|BRA|LBRA)\b|PULS.*PC", t):
                    print()
            else:
                g = a
                while g < end and g not in ins and g - a < 16:
                    g += 1
                chunk = rom[a - 0x6000:g - 0x6000]
                txt = "".join(chr(c) if 32 <= c < 127 else "." for c in chunk)
                print(f"{a:04x} :  {chunk.hex(' '):48s} {txt}")
                a = g


if __name__ == "__main__":
    main()
