#!/usr/bin/env python3
"""생성된 소스를 위한 작은 Z80 어셈블러 (문서화된 명령만 지원).

usage: python3 -I tools/asmz80.py src/sound/main.asm out.bin
지시어: ORG, EQU, DB, DW, DS 개수,값, INCLUDE, END. 숫자는 $16진 또는 10진.
"""
import os
import re
import sys

R = {"B": 0, "C": 1, "D": 2, "E": 3, "H": 4, "L": 5, "(HL)": 6, "A": 7}
RP = {"BC": 0, "DE": 1, "HL": 2, "SP": 3}
CC = {"NZ": 0, "Z": 1, "NC": 2, "C": 3, "PO": 4, "PE": 5, "P": 6, "M": 7}
ALU = {"ADD": 0, "ADC": 1, "SUB": 2, "SBC": 3, "AND": 4, "XOR": 5, "OR": 6, "CP": 7}
ROT = {"RLC": 0, "RRC": 1, "RL": 2, "RR": 3, "SLA": 4, "SRA": 5, "SRL": 7}
SIMPLE = {
    "NOP": "00", "RLCA": "07", "RRCA": "0f", "RLA": "17", "RRA": "1f", "DAA": "27", "CPL": "2f", "SCF": "37",
    "CCF": "3f", "HALT": "76", "RET": "c9", "EXX": "d9", "DI": "f3", "EI": "fb", "NEG": "ed44", "RETN": "ed45",
    "RETI": "ed4d", "LDI": "eda0", "CPI": "eda1", "LDD": "eda8", "CPD": "eda9", "LDIR": "edb0", "CPIR": "edb1",
    "LDDR": "edb8", "CPDR": "edb9", "RRD": "ed67", "RLD": "ed6f"}
FIXED = {
    "EX AF,AF'": "08", "EX DE,HL": "eb", "EX (SP),HL": "e3", "EX (SP),IX": "dde3", "EX (SP),IY": "fde3",
    "JP (HL)": "e9", "JP (IX)": "dde9", "JP (IY)": "fde9", "LD SP,HL": "f9", "LD SP,IX": "ddf9", "LD SP,IY": "fdf9",
    "LD (BC),A": "02", "LD (DE),A": "12", "LD A,(BC)": "0a", "LD A,(DE)": "1a", "LD I,A": "ed47", "LD R,A": "ed4f",
    "LD A,I": "ed57", "LD A,R": "ed5f", "IM 0": "ed46", "IM 1": "ed56", "IM 2": "ed5e"}


class AsmError(Exception):
    pass


class Asm:
    def __init__(self):
        self.sym, self.pc, self.final = {}, 0, False

    def val(self, expr):
        total, sign = 0, 1
        for t in re.findall(r"[+-]|\$[0-9A-Fa-f]+|\d+|[A-Za-z_]\w*|\S", expr):
            if t == "+":
                continue
            if t == "-":
                sign = -sign
                continue
            if t[0] == "$" and len(t) > 1:
                v = int(t[1:], 16)
            elif t.isdigit():
                v = int(t)
            elif re.fullmatch(r"[A-Za-z_]\w*", t):
                if t in self.sym:
                    v = self.sym[t]
                elif self.final:
                    raise AsmError("undefined symbol " + t)
                else:
                    v = 0
            else:
                raise AsmError("bad expression " + expr)
            total, sign = total + sign * v, 1
        return total

    def b(self, expr):
        v = self.val(expr)
        if self.final and not -128 <= v < 256:
            raise AsmError("byte out of range " + expr)
        return bytes([v & 255])

    def w(self, expr):
        v = self.val(expr) & 0xFFFF
        return bytes([v & 255, v >> 8])

    def rel(self, expr):
        d = self.val(expr) - (self.pc + 2)
        if self.final and not -128 <= d < 128:
            raise AsmError("relative jump out of range")
        return bytes([d & 255])

    def ix(self, op):
        """(prefix, displacement) of an (IX+d) operand or None"""
        m = re.fullmatch(r"\((IX|IY)([+-].+)?\)", op)
        if not m:
            return None
        v = self.val(m.group(2) or "0")
        if self.final and not -128 <= v < 128:
            raise AsmError("displacement out of range")
        return bytes([0xDD if m.group(1) == "IX" else 0xFD]), bytes([v & 255])

    def reg8(self, op):
        """(prefix, code, displacement) of an 8 bit operand or None"""
        if op in R:
            return b"", R[op], b""
        x = self.ix(op)
        return (x[0], 6, x[1]) if x else None

    def rp(self, op, last="SP"):
        if op in ("IX", "IY"):
            return bytes([0xDD if op == "IX" else 0xFD]), 2
        if op == last:
            return b"", 3
        return (b"", RP[op]) if op in RP and op != "SP" else None

    def ins(self, mn, op):
        text = (mn + " " + op).strip()
        if not op and mn in SIMPLE:
            return bytes.fromhex(SIMPLE[mn])
        if text in FIXED:
            return bytes.fromhex(FIXED[text])
        a = [x.strip() for x in op.split(",")]
        if mn == "LD":
            return self.ld(*a)
        if mn in ("PUSH", "POP"):
            p, r = self.rp(a[0], "AF")
            return p + bytes([(0xC5 if mn == "PUSH" else 0xC1) | r << 4])
        if mn in ("INC", "DEC"):
            r = self.reg8(a[0])
            if r:
                return r[0] + bytes([(4 if mn == "INC" else 5) | r[1] << 3]) + r[2]
            p, r = self.rp(a[0])
            return p + bytes([(3 if mn == "INC" else 11) | r << 4])
        if mn in ("ADD", "ADC", "SBC") and a[0] in ("HL", "IX", "IY"):
            p, _ = self.rp(a[0])
            q, r = self.rp(a[1])
            if q != p and not (r != 2 and q == b""):
                raise AsmError("bad pair")
            if mn == "ADD":
                return p + bytes([9 | r << 4])
            return bytes([0xED, (0x4A if mn == "ADC" else 0x42) | r << 4])
        if mn in ALU:
            if len(a) == 2:
                if a[0] != "A":
                    raise AsmError("bad operand")
                a = a[1:]
            r = self.reg8(a[0])
            if r:
                return r[0] + bytes([0x80 | ALU[mn] << 3 | r[1]]) + r[2]
            return bytes([0xC6 | ALU[mn] << 3]) + self.b(a[0])
        if mn in ROT or mn in ("BIT", "RES", "SET"):
            if mn in ROT:
                code, r = ROT[mn] << 3, self.reg8(a[0])
            else:
                n = self.val(a[0])
                if not 0 <= n < 8:
                    raise AsmError("bad bit")
                code, r = {"BIT": 0x40, "RES": 0x80, "SET": 0xC0}[mn] | n << 3, self.reg8(a[1])
            return r[0] + b"\xcb" + r[2] + bytes([code | r[1]])
        if mn == "JR":
            if len(a) == 1:
                return b"\x18" + self.rel(a[0])
            if CC[a[0]] > 3:
                raise AsmError("bad condition")
            return bytes([0x20 | CC[a[0]] << 3]) + self.rel(a[1])
        if mn == "DJNZ":
            return b"\x10" + self.rel(a[0])
        if mn in ("JP", "CALL"):
            if len(a) == 1:
                return (b"\xc3" if mn == "JP" else b"\xcd") + self.w(a[0])
            return bytes([(0xC2 if mn == "JP" else 0xC4) | CC[a[0]] << 3]) + self.w(a[1])
        if mn == "RET":
            return bytes([0xC0 | CC[a[0]] << 3])
        if mn == "RST":
            n = self.val(a[0])
            if n & ~0x38:
                raise AsmError("bad RST")
            return bytes([0xC7 | n])
        if mn == "OUT" and a[1] == "A":
            return b"\xd3" + self.b(a[0][1:-1])
        if mn == "IN" and a[0] == "A":
            return b"\xdb" + self.b(a[1][1:-1])
        raise AsmError("unknown instruction " + text)

    def ld(self, d, s):
        rd, rs = self.reg8(d), self.reg8(s)
        if rd and rs:
            if rd[1] == 6 and rs[1] == 6:
                raise AsmError("bad LD")
            return (rd[0] or rs[0]) + bytes([0x40 | rd[1] << 3 | rs[1]]) + (rd[2] or rs[2])
        if d == "A" and s.startswith("("):
            return b"\x3a" + self.w(s[1:-1])
        if s == "A" and d.startswith("("):
            return b"\x32" + self.w(d[1:-1])
        if rd:
            return rd[0] + bytes([6 | rd[1] << 3]) + rd[2] + self.b(s)
        if d.startswith("("):
            p, r = self.rp(s)
            return (p + b"\x22" if r == 2 else bytes([0xED, 0x43 | r << 4])) + self.w(d[1:-1])
        p, r = self.rp(d)
        if s.startswith("("):
            return (p + b"\x2a" if r == 2 else bytes([0xED, 0x4B | r << 4])) + self.w(s[1:-1])
        return p + bytes([1 | r << 4]) + self.w(s)


def read(path):
    for no, line in enumerate(open(path, encoding="utf-8"), 1):
        m = re.match(r'\s+INCLUDE\s+"([^"]+)"', line)
        if m:
            yield from read(os.path.join(os.path.dirname(path), m.group(1)))
        else:
            yield path, no, line.rstrip("\n")


def assemble(main, symbols=None):
    lines, asm = list(read(main)), Asm()
    for asm.final in (False, True):
        asm.pc, start, out = 0, None, bytearray()
        for path, no, line in lines:
            try:
                m = re.match(r"(\w*):?\s*(.*)", line.split(";")[0].rstrip())
                label, rest = m.group(1), m.group(2)
                mn, _, op = rest.partition(" ")
                op = op.strip()
                if mn == "EQU":
                    asm.sym[label] = asm.val(op)
                    continue
                if label:
                    if not asm.final and label in asm.sym:
                        raise AsmError("duplicate label " + label)
                    if asm.final and asm.sym[label] != asm.pc:
                        raise AsmError("phase error " + label)
                    asm.sym[label] = asm.pc
                if not mn or mn == "END":
                    continue
                if mn == "ORG":
                    asm.pc = asm.val(op)
                    start = asm.pc if start is None else start
                    continue
                if mn == "DB":
                    data = b"".join(asm.b(x) for x in op.split(","))
                elif mn == "DW":
                    data = b"".join(asm.w(x) for x in op.split(","))
                elif mn == "DS":
                    n, v = op.split(",")
                    asm.sym["_here"] = asm.pc
                    n = asm.val(n.replace("*", "_here"))
                    if n < 0:
                        raise AsmError(f"program too large by {-n} bytes")
                    data = asm.b(v) * n
                else:
                    data = asm.ins(mn, op)
                out += data
                asm.pc += len(data)
            except (AsmError, KeyError, ValueError, IndexError, TypeError) as exc:
                sys.exit(f"{path}:{no}: {line.strip()}: {type(exc).__name__}: {exc}")
    if symbols is not None:
        symbols.update(asm.sym)
    return bytes(out), start


if __name__ == "__main__":
    image, _ = assemble(sys.argv[1])
    open(sys.argv[2], "wb").write(image)
    print(f"{len(image)} bytes -> {sys.argv[2]}")
