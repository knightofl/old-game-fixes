#!/usr/bin/env python3
"""Independent validation: compare the SLEIGH decoder against MAME's HuC6280 opcode table
for all 256 opcodes (mnemonic, length, addressing mode). Run with: python3 -I."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
MAME = ROOT / "references/raw/mamedev_mame_6280dasm.cpp"
LOG = pathlib.Path(sys.argv[1])

LENGTH = {"imp": 1, "acc": 1, "non": 1, "imm": 2, "zpg": 2, "zpx": 2, "zpy": 2, "idx": 2, "idy": 2,
          "zpi": 2, "rel": 2, "abs": 3, "abx": 3, "aby": 3, "ind": 3, "iax": 3, "blk": 7,
          "zrl": 3, "imz": 3, "izx": 3, "ima": 4, "imx": 4}

text = MAME.read_text()
names = re.findall(r'"([a-z0-9]+)"', text.split("h6280_disassembler::token[]=")[1].split("};")[0])
# enum order in the header is replaced by the positional order of the token table
body = text.split("h6280_disassembler::op6280[512]=")[1].split("};")[0]
body = re.sub(r"/\*.*?\*/", "", body)
pairs = re.findall(r"_(\w+),\s*_(\w+)", body)
assert len(pairs) == 256, len(pairs)


def mnemonic(tag):
    if re.fullmatch(r"(rm|sm|br|bs)\d", tag):
        return {"rm": "RMB", "sm": "SMB", "br": "BBR", "bs": "BBS"}[tag[:2]] + tag[2]
    return {"dea": "DEC", "ina": "INC"}.get(tag, tag.upper())


# operand bytes following the opcode in the test image
B = [0x11, 0x22, 0x33, 0x44, 0x55, 0x66]


def expected(mode, pc):
    w = lambda i: B[i] | B[i + 1] << 8
    rel = lambda off, size: (pc + size + (off - 256 if off > 127 else off)) & 0xFFFF
    return {
        "imp": [], "non": [], "acc": ["A"],
        "imm": [f"#0x{B[0]:x}"], "zpg": [f"0x{B[0]:x}"], "zpx": [f"0x{B[0]:x}", "X"],
        "zpy": [f"0x{B[0]:x}", "Y"], "idx": [f"(0x{B[0]:x}", "X)"], "idy": [f"(0x{B[0]:x})", "Y"],
        "zpi": [f"(0x{B[0]:x})"], "rel": [f"0x{rel(B[0], 2):04x}"],
        "abs": [f"0x{w(0):x}"], "abx": [f"0x{w(0):x}", "X"], "aby": [f"0x{w(0):x}", "Y"],
        "ind": [f"(0x{w(0):x})"], "iax": [f"(0x{w(0):x}", "X)"],
        "blk": [f"0x{w(0):x}", f"0x{w(2):x}", f"0x{w(4):x}"],
        "zrl": [f"0x{B[0]:x}", f"0x{rel(B[1], 3):04x}"],
        "imz": [f"#0x{B[0]:x}", f"0x{B[1]:x}"], "izx": [f"#0x{B[0]:x}", f"0x{B[1]:x}", "X"],
        "ima": [f"#0x{B[0]:x}", f"0x{w(1):x}"], "imx": [f"#0x{B[0]:x}", f"0x{w(1):x}", "X"],
    }[mode]


def norm(s):
    return re.sub(r"\s+", "", s).lower().replace("0x00", "0x")


got = {}
for line in LOG.read_text(errors="replace").splitlines():
    m = re.search(r"OPD\|([0-9A-F]{2})\|(?:(\d+)\|([^(]*(?:\([^|]*)?)|-)", line)
    if m:
        got[int(m[1], 16)] = (int(m[2]), m[3].replace(" (GhidraScript)", "").strip()) if m[2] else None
assert len(got) == 256, f"only {len(got)} rows parsed"

bad = []
for op, (tag, mode) in enumerate(pairs):
    g = got[op]
    if tag == "ill":
        if g is not None:
            bad.append((op, "ILLEGAL", f"{g}"))
        continue
    ops = ["A"] if tag in ("dea", "ina") else expected(mode, 0x4000 + op * 8)
    exp = f"{mnemonic(tag)} {','.join(ops)}"
    if g is None:
        bad.append((op, exp, "not decoded"))
        continue
    length, asm = g
    if length != LENGTH[mode] or norm(asm) != norm(exp):
        bad.append((op, f"{exp} [{LENGTH[mode]}]", f"{asm} [{length}]"))

for op, e, g in bad:
    print(f"${op:02X}: expected {e} | got {g}")
legal = sum(t != "ill" for t, _ in pairs)
print(f"legal opcodes {legal}, illegal {256 - legal}, mismatches {len(bad)}")
sys.exit(1 if bad else 0)
