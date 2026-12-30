"""HuC6280 opcode table (parsed from the MAME disassembler source kept in references/raw) and ca65 syntax."""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[3]
_text = (ROOT / "references/raw/mamedev_mame_6280dasm.cpp").read_text()
_body = _text.split("h6280_disassembler::op6280[512]=")[1].split("};")[0]
_body = re.sub(r"/\*.*?\*/", "", _body)

LENGTH = {"imp": 1, "acc": 1, "non": 1, "imm": 2, "zpg": 2, "zpx": 2, "zpy": 2, "idx": 2, "idy": 2,
          "zpi": 2, "rel": 2, "abs": 3, "abx": 3, "aby": 3, "ind": 3, "iax": 3, "blk": 7,
          "zrl": 3, "imz": 3, "izx": 3, "ima": 4, "imx": 4}


def _mnemonic(tag):
    if re.fullmatch(r"(rm|sm|br|bs)\d", tag):
        return {"rm": "rmb", "sm": "smb", "br": "bbr", "bs": "bbs"}[tag[:2]] + tag[2]
    return {"dea": "dec", "ina": "inc"}.get(tag, tag)


OPCODES = {}
for _i, (_tag, _mode) in enumerate(re.findall(r"_(\w+),\s*_(\w+)", _body)):
    if _tag != "ill":
        OPCODES[_i] = (_mnemonic(_tag), "acc" if _tag in ("dea", "ina") else _mode, LENGTH[_mode])

BRANCH = {"bcc", "bcs", "beq", "bne", "bmi", "bpl", "bvc", "bvs"}


class Ins:
    """One decoded instruction at CPU address pc."""

    def __init__(self, data, pc):
        self.op = data[0]
        self.mn, self.mode, self.len = OPCODES[data[0]]
        self.raw = bytes(data[: self.len])
        self.pc = pc
        r = self.raw
        w = lambda i: r[i] | r[i + 1] << 8
        rel = lambda b, size: (pc + size + (b - 256 if b > 127 else b)) & 0xFFFF
        self.target = None      # control-flow target
        self.addr = None        # memory operand (not control flow)
        m = self.mode
        if m == "rel":
            self.target = rel(r[1], 2)
        elif m == "zrl":
            self.addr, self.target = r[1], rel(r[2], 3)
        elif m in ("abs", "abx", "aby", "ind", "iax"):
            if self.mn in ("jsr", "jmp") and m == "abs":
                self.target = w(1)
            else:
                self.addr = w(1)
        elif m in ("zpg", "zpx", "zpy", "idx", "idy", "zpi"):
            self.addr = r[1]
        elif m in ("imz", "izx"):
            self.addr = r[2]
        elif m in ("ima", "imx"):
            self.addr = w(2)
        self.ends_flow = self.mn in ("rts", "rti", "brk", "jmp", "bra")

    def text(self, sym_addr, sym_target):
        """ca65 source. sym_addr(value, is_abs) and sym_target(value) return operand strings."""
        m, mn, r = self.mode, self.mn, self.raw
        a = None
        if self.addr is not None:
            a = sym_addr(self.addr, m in ("abs", "abx", "aby", "ima", "imx", "ind", "iax"))
            if m in ("ind", "iax") and a.startswith("a:"):
                a = a[2:]
        t = None if self.target is None else sym_target(self.target)
        imm = f"#${r[1]:02X}" if len(r) > 1 else ""
        if m in ("imp", "non"):
            return mn
        if m == "acc":
            return f"{mn} a"
        if mn in ("tam", "tma") and bin(r[1]).count("1") != 1:
            return f".byte ${self.op:02X}, ${r[1]:02X}  ; {mn} #${r[1]:02X} (ca65 accepts one bit only)"
        if m == "imm":
            return f"{mn} {imm}"
        if m == "rel":
            return f"{mn} {t}"
        if m == "zrl":
            return f"{mn} {a}, {t}"
        if mn in ("jsr", "jmp") and m == "abs":
            return f"{mn} {t}"
        if m in ("zpg", "abs"):
            return f"{mn} {a}"
        if m in ("zpx", "abx"):
            return f"{mn} {a},x"
        if m in ("zpy", "aby"):
            return f"{mn} {a},y"
        if m in ("zpi", "ind"):
            return f"{mn} ({a})"
        if m in ("idx", "iax"):
            return f"{mn} ({a},x)"
        if m == "idy":
            return f"{mn} ({a}),y"
        if m in ("imz", "ima"):
            return f"{mn} {imm}, {a}"
        if m in ("izx", "imx"):
            return f"{mn} {imm}, {a},x"
        if m == "blk":
            w = lambda i: r[i] | r[i + 1] << 8
            src, dst = (sym_addr(w(i), True).removeprefix("a:") for i in (1, 3))
            return f"{mn} {src}, {dst}, ${w(5):04X}"
        raise ValueError(m)


ABS_MODES = ("abs", "abx", "aby", "ima", "imx")


def plain_addr(value, is_abs):
    if is_abs:
        return f"a:${value:04X}" if value < 0x100 else f"${value:04X}"
    return f"${value:02X}"
