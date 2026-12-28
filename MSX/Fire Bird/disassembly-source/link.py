#!/usr/bin/env python3
"""Build the ROM with cross-bank references recomputed from the symbols of the target bank.

    python3 -I link.py [OUTDIR]          default OUTDIR = build/linked

build.sh assembles every bank on its own with the addresses written in its `equ` lines, so it only stays
correct while nothing moves.  Use this script after editing: it works on a copy in OUTDIR, assembles all
banks, puts the current address of each target label into the `; bank N` equ lines and repeats until the
values no longer change.
"""
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
BANKS = [f"{n:02d}" for n in range(16)]
CROSS = re.compile(r"^(\w+):(\s+)equ\s+(\w+)(\s*; bank (\d+).*)$")
RUNTIME = re.compile(r"^(run_(\w+):\s+equ\s+)(\w+)(\s*; runtime of \w+.*)$")
RUN_AT, RUN_ORG = 0xF220, "B92C"          # bank 9 code that is copied to RAM starts at the label at this address


def assemble(work, n):
    sym = work / f"bank{n}.sym"
    r = subprocess.run(["sjasmplus", "--nologo", "--msg=war", f"--raw={work / f'bank{n}.bin'}", f"--sym={sym}",
                        f"bank{n}.asm"], cwd=work / "banks", capture_output=True, text=True)
    if r.returncode:
        sys.exit(f"bank{n}: assembly failed\n{r.stdout}{r.stderr}")
    return {m[1]: int(m[2], 16) for m in re.finditer(r"^(\w+): EQU 0x([0-9A-Fa-f]+)", sym.read_text(), re.M)}


def hexz(v):
    s = f"{v:04X}"
    return ("0" if s[0] > "9" else "") + s + "h"


def main():
    out = Path(sys.argv[1] if len(sys.argv) > 1 else HERE / "build" / "linked").resolve()
    out.mkdir(parents=True, exist_ok=True)
    for name in ("banks", "data"):
        shutil.rmtree(out / name, ignore_errors=True)
        shutil.copytree(HERE / name, out / name)
    for turn in range(1, 7):
        syms = {int(n): assemble(out, n) for n in BANKS}
        changed, missing = 0, []
        for n in BANKS:
            path = out / "banks" / f"bank{n}.asm"
            lines = path.read_text(encoding="utf-8").split("\n")
            for i, line in enumerate(lines):
                if m := CROSS.match(line):
                    name, bank = m[1], int(m[5])
                    if bank == int(n):
                        continue                       # an address inside this bank's own code
                    if name not in syms[bank]:
                        missing.append(f"bank{n}: {name} (bank {bank})")
                        continue
                    new = f"{name}:{m[2]}equ {hexz(syms[bank][name])}{m[4]}"
                    if int(m[3].rstrip("h"), 16) != syms[bank][name]:
                        lines[i] = new
                        changed += 1
            base = next((m[1] for a, b in zip(lines, lines[1:]) if (m := re.match(r"^(\w+):\s*$", a))
                         and re.search(rf";\s*{RUN_ORG}(\s|$)", b)), None)
            for i, line in enumerate(lines):
                if m := RUNTIME.match(line):
                    if base is None or m[2] not in syms[int(n)]:
                        sys.exit(f"bank{n}: cannot locate the copied code for run_{m[2]}")
                    value = syms[int(n)][m[2]] - syms[int(n)][base] + RUN_AT
                    if int(m[3].rstrip("h"), 16) != value:
                        lines[i] = f"{m[1]}{hexz(value)}{m[4]}"
                        changed += 1
            path.write_text("\n".join(lines), encoding="utf-8")
        if missing:
            sys.exit("no such label in the target bank:\n  " + "\n  ".join(sorted(set(missing))))
        print(f"pass {turn}: {changed} cross-bank values updated")
        if not changed:
            break
    else:
        sys.exit("the cross-bank values do not settle")
    rom = b"".join((out / f"bank{n}.bin").read_bytes() for n in BANKS)
    bad = [n for n in BANKS if (out / f"bank{n}.bin").stat().st_size != 0x2000]
    if bad:
        sys.exit(f"bank size is not 8KB: {bad}")
    (out / "hinotori.rom").write_bytes(rom)
    print(out / "hinotori.rom")


if __name__ == "__main__":
    main()
