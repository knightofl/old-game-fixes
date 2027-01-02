#!/usr/bin/env python3
"""Minimal strict 6809 assembler for the generated source (lwasm-style syntax).

usage: python3 -I tools/asm6809.py src/main.asm out.bin

Deliberately strict: every operand width is either implied by the mnemonic or forced with
<< (5 bit), < (8 bit / direct) or > (16 bit / extended). Unforced constant offsets and
unforced addresses inside the direct page are rejected, so that the source cannot depend
on an assembler's size optimiser.
"""
import os
import re
import sys

INHERENT = {
    "NOP": 0x12, "SYNC": 0x13, "DAA": 0x19, "SEX": 0x1D, "RTS": 0x39, "ABX": 0x3A, "RTI": 0x3B,
    "MUL": 0x3D, "SWI": 0x3F,
}
RMW = {"NEG": 0, "COM": 3, "LSR": 4, "ROR": 6, "ASR": 7, "LSL": 8, "ASL": 8, "ROL": 9,
       "DEC": 10, "INC": 12, "TST": 13, "JMP": 14, "CLR": 15}
for n, v in RMW.items():
    if n != "JMP":
        INHERENT[n + "A"] = 0x40 + v
        INHERENT[n + "B"] = 0x50 + v
BR = ["BRA", "BRN", "BHI", "BLS", "BCC", "BCS", "BNE", "BEQ",
      "BVC", "BVS", "BPL", "BMI", "BGE", "BLT", "BGT", "BLE"]
# name: (opcodes for imm, direct, indexed, extended), immediate size
MEM = {}
for name, low in {"SUB": 0, "CMP": 1, "SBC": 2, "AND": 4, "BIT": 5, "LD": 6, "ST": 7,
                  "EOR": 8, "ADC": 9, "OR": 10, "ADD": 11}.items():
    for reg, base in (("A", 0x80), ("B", 0xC0)):
        n = name + ("A" if reg == "A" else "B")
        if name == "OR":
            n = "OR" + reg
        ops = [base + low, base + 0x10 + low, base + 0x20 + low, base + 0x30 + low]
        if name == "ST":
            ops[0] = None
        MEM[n] = (ops, 1)


def wide(name, imm, prefix=None, store=False):
    ops = [imm, imm + 0x10, imm + 0x20, imm + 0x30]
    if store:
        ops[0] = None
    if prefix:
        ops = [None if o is None else prefix << 8 | o for o in ops]
    MEM[name] = (ops, 2)


wide("SUBD", 0x83); wide("ADDD", 0xC3); wide("CMPX", 0x8C); wide("LDX", 0x8E)
wide("STX", 0x8F, store=True); wide("LDD", 0xCC); wide("STD", 0xCD, store=True)
wide("LDU", 0xCE); wide("STU", 0xCF, store=True); wide("CMPD", 0x83, 0x10)
wide("CMPY", 0x8C, 0x10); wide("LDY", 0x8E, 0x10); wide("STY", 0x8F, 0x10, True)
wide("LDS", 0xCE, 0x10); wide("STS", 0xCF, 0x10, True); wide("CMPU", 0x83, 0x11)
wide("CMPS", 0x8C, 0x11)
MEM["JSR"] = ([None, 0x9D, 0xAD, 0xBD], 2)
for n, v in RMW.items():
    MEM[n] = ([None, v, 0x60 + v, 0x70 + v], 1)
LEA = {"LEAX": 0x30, "LEAY": 0x31, "LEAS": 0x32, "LEAU": 0x33}
STACK = {"PSHS": 0x34, "PULS": 0x35, "PSHU": 0x36, "PULU": 0x37}
TREG = {"D": 0, "X": 1, "Y": 2, "U": 3, "S": 4, "PC": 5, "A": 8, "B": 9, "CC": 10, "DP": 11}
IREG = {"X": 0, "Y": 1, "U": 2, "S": 3}


class AsmError(Exception):
    pass


class Asm:
    def __init__(self):
        self.sym = {}
        self.dp = 0

    def value(self, expr, final):
        total, sign = 0, 1
        for tok in re.findall(r"[+-]|\$[0-9A-Fa-f]+|%[01]+|\d+|[A-Za-z_]\w*|\S", expr):
            if tok == "+":
                continue
            if tok == "-":
                sign = -sign
                continue
            if tok[0] == "$":
                v = int(tok[1:], 16)
            elif tok[0] == "%":
                v = int(tok[1:], 2)
            elif tok.isdigit():
                v = int(tok)
            elif re.fullmatch(r"[A-Za-z_]\w*", tok):
                if tok in self.sym:
                    v = self.sym[tok]
                elif final:
                    raise AsmError("undefined symbol " + tok)
                else:
                    v = 0x8000
            else:
                raise AsmError("bad expression " + expr)
            total += sign * v
            sign = 1
        return total

    def indexed(self, op, pc_after_op, final):
        """postbyte and extension for an indexed / indirect operand"""
        ind = op.startswith("[")
        if ind:
            if not op.endswith("]"):
                raise AsmError("bad indirect")
            op = op[1:-1]
        flag = 0x10 if ind else 0
        if "," not in op:
            if not ind:
                raise AsmError("not indexed")
            v = self.value(op.lstrip(">"), final) & 0xFFFF
            return bytes([0x9F, v >> 8, v & 255])
        off, reg = op.split(",", 1)
        off, reg = off.strip(), reg.strip().upper()
        if reg in ("PCR", "PC"):
            size = {"<": 1, ">": 2}[off[0]]
            target = self.value(off[1:], final)
            disp = target - (pc_after_op + 1 + size)
            if size == 1 and final and not -128 <= disp < 128:
                raise AsmError("PCR out of range")
            pb = 0x8C if size == 1 else 0x8D
            return bytes([pb | flag]) + (disp & (256 ** size - 1)).to_bytes(size, "big")
        m = re.fullmatch(r"(-{0,2})([XYUS])(\+{0,2})", reg)
        if not m:
            raise AsmError("bad index register " + reg)
        pre, r, post = m.group(1), IREG[m.group(2)] << 5, m.group(3)
        if pre or post:
            if off or (pre and post):
                raise AsmError("offset with auto inc/dec")
            mode = {("", "+"): 0, ("", "++"): 1, ("-", ""): 2, ("--", ""): 3}[(pre, post)]
            if ind and mode in (0, 2):
                raise AsmError("no indirect single step")
            return bytes([0x80 | r | mode | flag])
        if not off:
            return bytes([0x84 | r | flag])
        if off.upper() in ("A", "B", "D"):
            mode = {"A": 6, "B": 5, "D": 11}[off.upper()]
            return bytes([0x80 | r | mode | flag])
        if off.startswith("<<"):
            v = self.value(off[2:], final)
            if ind or (final and not -16 <= v < 16):
                raise AsmError("bad 5 bit offset")
            return bytes([r | (v & 0x1F)])
        if off.startswith("<"):
            v = self.value(off[1:], final)
            if final and not -128 <= v < 128:
                raise AsmError("bad 8 bit offset")
            return bytes([0x88 | r | flag, v & 255])
        if off.startswith(">"):
            v = self.value(off[1:], final) & 0xFFFF
            return bytes([0x89 | r | flag, v >> 8, v & 255])
        raise AsmError("unforced offset " + off)

    def instruction(self, mn, op, pc, final):
        if mn in INHERENT:
            if op:
                raise AsmError("unexpected operand")
            return bytes([INHERENT[mn]])
        if mn in BR or mn == "BSR" or (mn[0] == "L" and (mn[1:] in BR or mn[1:] == "BSR")):
            long = mn[0] == "L"
            short = mn[1:] if long else mn
            if short == "BSR":
                opc = b"\x17" if long else b"\x8d"
            elif long and short == "BRA":
                opc = b"\x16"
            else:
                code = 0x20 + BR.index(short)
                opc = bytes([0x10, code]) if long else bytes([code])
            size = 2 if long else 1
            disp = self.value(op, final) - (pc + len(opc) + size)
            if final and not long and not -128 <= disp < 128:
                raise AsmError("branch out of range")
            if not final:
                disp = 0
            return opc + (disp & (256 ** size - 1)).to_bytes(size, "big")
        if mn in ("TFR", "EXG"):
            a, b = [TREG[x.strip().upper()] for x in op.split(",")]
            return bytes([0x1F if mn == "TFR" else 0x1E, a << 4 | b])
        if mn in STACK:
            bits = {"CC": 1, "A": 2, "B": 4, "D": 6, "DP": 8, "X": 16, "Y": 32, "PC": 128,
                    ("U" if mn.endswith("S") else "S"): 64}
            mask = 0
            for x in op.split(","):
                mask |= bits[x.strip().upper()]
            return bytes([STACK[mn], mask])
        if mn in ("ANDCC", "ORCC", "CWAI"):
            return bytes([{"ORCC": 0x1A, "ANDCC": 0x1C, "CWAI": 0x3C}[mn],
                          self.value(op[1:], final) & 255])
        if mn in LEA:
            x = self.indexed(op, pc + 1, final)
            return bytes([LEA[mn]]) + x
        if mn not in MEM:
            raise AsmError("unknown mnemonic " + mn)
        ops, immsize = MEM[mn]

        def opcode(i):
            if ops[i] is None:
                raise AsmError("addressing mode not available")
            return ops[i].to_bytes(2 if ops[i] > 255 else 1, "big")

        if op.startswith("#"):
            o = opcode(0)
            v = self.value(op[1:], final)
            return o + (v & (256 ** immsize - 1)).to_bytes(immsize, "big")
        if op.startswith("[") or "," in op:
            o = opcode(2)
            return o + self.indexed(op, pc + len(o), final)
        if op.startswith("<"):
            v = self.value(op[1:], final)
            if final and v > 255 and v >> 8 != self.dp:
                raise AsmError("direct address outside DP")
            return opcode(1) + bytes([v & 255])
        forced = op.startswith(">")
        v = self.value(op.lstrip(">"), final) & 0xFFFF
        if final and not forced and v >> 8 in (self.dp, 0):
            raise AsmError("address in direct page must be forced with < or >")
        return opcode(3) + v.to_bytes(2, "big")


def read(path):
    for no, line in enumerate(open(path, encoding="utf-8"), 1):
        m = re.match(r'\s+INCLUDE\s+"([^"]+)"', line)
        if m:
            yield from read(os.path.join(os.path.dirname(path), m.group(1)))
        else:
            yield path, no, line.rstrip("\n")


def split(line):
    """label, mnemonic, operand; ';' and leading '*' start comments"""
    if line.startswith("*") or not line.strip():
        return None, None, ""
    m = re.match(r"(\w*)\s*(.*)", line)
    label, rest = m.group(1), m.group(2)
    if not rest or rest.startswith(";"):
        return label, None, ""
    mn, _, tail = rest.partition(" ")
    tail = tail.strip()
    if mn.upper() == "FCC":
        d = tail[0]
        return label, "FCC", tail[1:tail.index(d, 1)]
    return label, mn.upper(), tail.split(";")[0].strip()


def assemble(main, symbols=None):
    lines = list(read(main))
    asm = Asm()
    for final in (False, True):
        pc, start, out = 0, None, bytearray()
        for path, no, line in lines:
            try:
                label, mn, op = split(line)
                if mn == "EQU":
                    if not final and label in asm.sym:
                        raise AsmError("duplicate symbol " + label)
                    asm.sym[label] = asm.value(op, final)
                    continue
                if label:
                    if not final:
                        if label in asm.sym:
                            raise AsmError("duplicate label " + label)
                        asm.sym[label] = pc
                    elif asm.sym[label] != pc:
                        raise AsmError(f"phase error {label}")
                if mn is None or mn == "END":
                    continue
                asm.sym["_here"] = pc
                if mn == "SETDP":
                    asm.dp = asm.value(op, final)
                    continue
                if mn == "ORG":
                    pc = asm.value(op, final)
                    start = pc if start is None else start
                    continue
                if mn == "FCB":
                    data = bytes(asm.value(x, final) & 255 for x in op.split(","))
                elif mn == "FDB":
                    data = b"".join((asm.value(x, final) & 0xFFFF).to_bytes(2, "big")
                                    for x in op.split(","))
                elif mn == "FCC":
                    data = op.encode("latin-1")
                elif mn == "FILL":
                    v, n = op.split(",")
                    count = asm.value(n.replace("*", "_here"), final)
                    if count < 0:
                        raise AsmError(f"program too large by {-count} bytes")
                    data = bytes([asm.value(v, final)]) * count
                else:
                    data = asm.instruction(mn, op, pc, final)
                out += data
                pc += len(data)
            except (AsmError, KeyError, ValueError, IndexError) as exc:
                sys.exit(f"{path}:{no}: {line.strip()}: {type(exc).__name__}: {exc}")
    if symbols is not None:
        symbols.update(asm.sym)
    return bytes(out), start


if __name__ == "__main__":
    image, _ = assemble(sys.argv[1])
    open(sys.argv[2], "wb").write(image)
    print(f"{len(image)} bytes -> {sys.argv[2]}")
