"""Assemble one instance of every legal opcode with ca65 and compare the bytes. python3 -I test_opcodes.py"""
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from huc6280 import OPCODES, ROOT, Ins, plain_addr

CA65, LD65 = [ROOT / "analysis/tools/root/usr/bin" / n for n in ("ca65", "ld65")]
work = ROOT / "analysis/phase4/work"
work.mkdir(parents=True, exist_ok=True)
failed = []
for variant, operands in (("low", bytes([0x11, 0x00, 0x22, 0x00, 0x33, 0x00])), ("high", bytes([0x11, 0x82, 0x33, 0x94, 0x55, 0xA6]))):
    pc, lines, want = 0x4000, ['.setcpu "huc6280"', ".org $4000"], []
    for op in sorted(OPCODES):
        data = bytes([op]) + operands
        if OPCODES[op][0] in ("tam", "tma"):
            data = bytes([op, 0x20]) + operands
        ins = Ins(data, pc)
        lines.append("    " + ins.text(plain_addr, lambda v: f"${v:04X}"))
        want.append((op, ins.raw, lines[-1]))
        pc += ins.len
    (work / "op.s").write_text("\n".join(lines) + "\n")
    (work / "op.cfg").write_text("MEMORY { R: start=$4000, size=$4000; }\nSEGMENTS { CODE: load=R; }\n")
    a = subprocess.run([CA65, "-o", work / "op.o", work / "op.s"], capture_output=True, text=True)
    if a.returncode:
        print(variant, "assembler errors:\n" + a.stderr[:3000])
        sys.exit(1)
    subprocess.run([LD65, "-C", work / "op.cfg", "-o", work / "op.bin", work / "op.o"], check=True)
    out, i = (work / "op.bin").read_bytes(), 0
    for op, raw, src in want:
        got = out[i : i + len(raw)]
        if got != raw:
            failed.append((variant, f"${op:02X}", src.strip(), raw.hex(" "), got.hex(" ")))
            break
        i += len(raw)
    print(f"{variant}: {len(want)} opcodes, {len(out)} bytes, expected {pc - 0x4000}")
for f in failed:
    print("FIRST MISMATCH", f)
sys.exit(1 if failed else 0)
