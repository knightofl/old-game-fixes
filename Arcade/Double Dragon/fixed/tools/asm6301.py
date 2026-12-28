#!/usr/bin/env python3
"""Minimal strict HD6301/HD63701 assembler, same syntax rules as asm6809.py ('<' direct, '>' forced extended).

Opcode map: references/mame_6800dasm.cpp. usage: python3 -I tools/asm6301.py main.asm out.bin
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asm6809
from asm6809 import AsmError
INH = {"NOP": 1, "LSRD": 4, "ASLD": 5, "TAP": 6, "TPA": 7, "INX": 8, "DEX": 9, "CLV": 10, "SEV": 11, "CLC": 12, "SEC": 13, "CLI": 14,
       "SEI": 15, "SBA": 16, "CBA": 17, "TAB": 0x16, "TBA": 0x17, "XGDX": 0x18, "DAA": 0x19, "SLP": 0x1A, "ABA": 0x1B, "TSX": 0x30,
       "INS": 0x31, "PULA": 0x32, "PULB": 0x33, "DES": 0x34, "TXS": 0x35, "PSHA": 0x36, "PSHB": 0x37, "PULX": 0x38, "RTS": 0x39,
       "ABX": 0x3A, "RTI": 0x3B, "PSHX": 0x3C, "MUL": 0x3D, "WAI": 0x3E, "SWI": 0x3F}
RMW = {"NEG": 0, "COM": 3, "LSR": 4, "ROR": 6, "ASR": 7, "ASL": 8, "ROL": 9, "DEC": 10, "INC": 12, "TST": 13, "CLR": 15}
for n, v in RMW.items(): INH[n + "A"] = 0x40 + v; INH[n + "B"] = 0x50 + v
BR = {n: 0x20 + i for i, n in enumerate("BRA BRN BHI BLS BCC BCS BNE BEQ BVC BVS BPL BMI BGE BLT BGT BLE".split())}; BR["BSR"] = 0x8D
MEM = {}
for i, n in enumerate("SUB CMP SBC _ AND BIT LDA STA EOR ADC ORA ADD".split()):
    if n != "_": MEM[n + "A"] = (0x80 + i, 1); MEM[n + "B"] = (0xC0 + i, 1)
MEM.update(SUBD=(0x83, 2), CPX=(0x8C, 2), LDS=(0x8E, 2), STS=(0x8F, 2), ADDD=(0xC3, 2), LDD=(0xCC, 2), STD=(0xCD, 2), LDX=(0xCE, 2), STX=(0xCF, 2))
BITOP = {"AIM": 1, "OIM": 2, "EIM": 5, "TIM": 11}


class Asm(asm6809.Asm):
    def mem(self, op, final):
        """-> (mode 1 direct, 2 indexed, 3 extended; operand bytes)"""
        if op.upper().endswith(",X"):
            v = self.value(op[:-2], final)
            if final and not 0 <= v < 256: raise AsmError("bad X offset")
            return 2, bytes([v & 255])
        if op.startswith("<"):
            v = self.value(op[1:], final)
            if final and not 0 <= v < 256: raise AsmError("not a direct address")
            return 1, bytes([v & 255])
        v = self.value(op.lstrip(">"), final) & 0xFFFF
        if final and v < 256 and not op.startswith(">"): raise AsmError("page 0 address must be forced with < or >")
        return 3, v.to_bytes(2, "big")

    def instruction(self, mn, op, pc, final):
        if mn in INH:
            if op: raise AsmError("unexpected operand")
            return bytes([INH[mn]])
        if mn in BR:
            d = self.value(op, final) - pc - 2
            if final and not -128 <= d < 128: raise AsmError("branch out of range")
            return bytes([BR[mn], d & 255])
        if mn in BITOP:
            imm, addr = op.split(",", 1); m, b = self.mem(addr, final)
            if m == 3: raise AsmError("bad mode")
            return bytes([(0x60 if m == 2 else 0x70) + BITOP[mn], self.value(imm[1:], final) & 255]) + b
        if mn in RMW or mn == "JMP":
            m, b = self.mem(op, final)
            if m == 1: raise AsmError("no direct mode")
            return bytes([(0x60 if m == 2 else 0x70) + (14 if mn == "JMP" else RMW[mn])]) + b
        if mn == "JSR":
            m, b = self.mem(op, final); return bytes([0x8D + 16 * m]) + b
        if mn not in MEM: raise AsmError("unknown mnemonic " + mn)
        base, size = MEM[mn]
        if op.startswith("#"):
            if mn.startswith("ST"): raise AsmError("store immediate")
            return bytes([base]) + (self.value(op[1:], final) & (256 ** size - 1)).to_bytes(size, "big")
        m, b = self.mem(op, final); return bytes([base + 16 * m]) + b


def assemble(main, symbols=None):
    keep, asm6809.Asm = asm6809.Asm, Asm
    try: return asm6809.assemble(main, symbols)
    finally: asm6809.Asm = keep


if __name__ == "__main__":
    image, _ = assemble(sys.argv[1]); open(sys.argv[2], "wb").write(image); print(f"{len(image)} bytes -> {sys.argv[2]}")
