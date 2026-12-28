#!/usr/bin/env python3
"""Generate the assembly source tree (src/) from the Ghidra dump and the annotation files.

Inputs
  analysis/maincpu_6000.bin    program image at $6000
  analysis/dump/insns.tsv      Ghidra instruction listing (decides what is code)
  analysis/map/*.map           dispatch tables (table/ptrs directives -> FDB)
  analysis/notes/*.notes       names, comments and data layout (see NOTES FORMAT)

NOTES FORMAT (one directive per line, addresses in hex, '#' first column = comment)
  L addr name              label for a ROM address
  R addr name [comment]    name for a RAM / IO address ($0000-$5FFF)
  H addr text              header comment block line before addr (repeatable)
  C addr text              end-of-line comment at addr
  D addr len type [n]      data layout: type = fcb | fdb | ptr | str ; n = items per line
  N addr                   the immediate operand at addr is a number, not an address
  P addr                   the LDD immediate at addr is an address
  S addr file              a new source file starts at addr (file name without .asm)
"""
import glob
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE, END = 0x6000, 0x10000
DPAGE = 0x2A

rom = open(os.path.join(ROOT, "analysis/maincpu_6000.bin"), "rb").read()
assert len(rom) == END - BASE
byte = lambda a: rom[a - BASE]
word = lambda a: byte(a) << 8 | byte(a + 1)


class Notes:
    def __init__(self):
        self.labels, self.ram, self.ramc = {}, {}, {}
        self.header, self.comment, self.data, self.files = {}, {}, {}, {}
        self.numeric, self.pointer = set(), set()
        self.problems = []
        for path in sorted(glob.glob(os.path.join(ROOT, "analysis/notes/*.notes"))):
            for no, line in enumerate(open(path, encoding="utf-8"), 1):
                line = line.rstrip("\n")
                if not line.strip() or line.startswith("#"):
                    continue
                try:
                    self.parse(line)
                except (ValueError, IndexError, KeyError) as exc:
                    self.problems.append(f"{os.path.basename(path)}:{no}: {line!r} ({exc})")

    def parse(self, line):
        kind, addr, *rest = line.split(None, 2)
        a = int(addr, 16)
        text = rest[0] if rest else ""
        if kind == "L":
            self.labels[a] = ident(text.split()[0])
        elif kind == "R":
            p = text.split(None, 1)
            self.ram[a] = ident(p[0])
            if len(p) > 1:
                self.ramc[a] = p[1]
        elif kind == "H":
            self.header.setdefault(a, []).append(text)
        elif kind == "C":
            self.comment[a] = text
        elif kind == "D":
            p = text.split()
            if p[1] not in ("fcb", "fdb", "ptr", "str"):
                raise ValueError("bad type")
            self.data[a] = (int(p[0], 16), p[1], int(p[2]) if len(p) > 2 else 0)
        elif kind == "N":
            self.numeric.add(a)
        elif kind == "P":
            self.pointer.add(a)
        elif kind == "S":
            self.files[a] = text.split()[0]
        else:
            raise ValueError("unknown directive")


def ident(name):
    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", name):
        raise ValueError("bad identifier " + name)
    return name


def load_insns():
    ins = {}
    for line in open(os.path.join(ROOT, "analysis/dump/insns.tsv")):
        p = line.rstrip("\n").split("\t")
        a = int(p[0], 16)
        ins[a] = (bytes.fromhex(p[1]), p[2])
        assert ins[a][0] == rom[a - BASE:a - BASE + len(ins[a][0])]
    return ins


def load_tables():
    """address of every 16-bit pointer declared in analysis/map -> is it a code pointer"""
    ptr = {}
    for path in sorted(glob.glob(os.path.join(ROOT, "analysis/map/*.map"))):
        for line in open(path):
            p = line.split("#")[0].split()
            if p and p[0] in ("table", "ptrs"):
                for i in range(int(p[2])):
                    ptr[int(p[1], 16) + i * int(p[3])] = p[0] == "table"
    return ptr


# common fields of the $20-byte object / sprite records at $3100-$33FF ($10 = usual index register base)
REC_FIELDS = {0: "on", 4: "x", 6: "y", 8: "code", 9: "attr", 16: "ix"}
HW_NAMES = {
    0x0000: "IO_CTRL", 0x0100: "IO_WATCHDOG", 0x0200: "IO_SCANLINE", 0x0300: "IO_SN1_STROBE",
    0x0400: "IO_SN2_STROBE", 0x0500: "IO_DSW2", 0x0600: "IO_DSW3", 0x0700: "IO_SYSTEM",
    0x0701: "IO_P1", 0x0702: "IO_P2", 0x0703: "IO_DSW1", 0x0800: "IO_SN1_DATA",
    0x1000: "IO_SN2_DATA", 0x1800: "IO_PALBANK", 0x2000: "IO_SCROLL",
    0x2800: "SPRITERAM0", 0x3000: "SPRITERAM1", 0x3800: "COLORRAM", 0x3C00: "VIDEORAM",
}

BRANCH = re.compile(r"^(L?B(RA|SR|CC|CS|EQ|GE|GT|HI|LE|LS|LT|MI|NE|PL|VC|VS|RN|HS|LO))$")
NOVALUE = {"TFR", "EXG", "PSHS", "PULS", "PSHU", "PULU"}


class Gen:
    def __init__(self):
        self.ins = load_insns()
        self.ptr = load_tables()
        self.notes = Notes()
        self.data = {}
        for a, (n, t, per) in self.notes.data.items():
            self.data[a] = (n, t, per)
        for a, (n, t, _) in self.data.items():
            if t == "ptr":
                for i in range(n // 2):
                    self.ptr.setdefault(a + 2 * i, False)
        for a in list(self.ptr):
            if a in self.ins or a + 1 in self.ins:
                sys.exit(f"pointer at {a:04x} overlaps code")
        self.refs = {}      # ROM address -> set of reference kinds
        self.ramrefs = set()
        self.collect()
        self.lines = self.layout()
        self.name = self.make_names()

    # ---- pass 1: references -------------------------------------------------
    def ref(self, target, kind):
        if BASE <= target < END:
            self.refs.setdefault(target, set()).add(kind)

    def operand_value(self, a):
        """(kind, value) for the address-like operand of the instruction at a, or None"""
        b, text = self.ins[a]
        mn, _, op = text.partition(" ")
        op = op.strip()
        if not op or mn in NOVALUE:
            return None
        if BRANCH.match(mn):
            return ("call" if mn.endswith("BSR") else "jump", int(op, 16))
        if op.startswith("#"):
            if a in self.notes.numeric:
                return None
            if mn in ("LDX", "LDY", "LDU", "CMPX", "CMPY", "CMPU") or a in self.notes.pointer:
                v = int(op[1:], 16)
                return ("imm", v) if not mn.startswith("CMP") else ("cmp", v)
            return None
        if op.startswith("<"):
            return ("dp", DPAGE << 8 | int(op[1:], 16))
        m = re.fullmatch(r"\[?(-?0x[0-9a-f]+)\]?", op)
        if m:
            v = int(m.group(1), 16) & 0xFFFF
            kind = {"JSR": "call", "JMP": "jump"}.get(mn, "ext")
            if op.startswith("["):
                kind = "ext"
            return (kind, v)
        m = re.fullmatch(r"\[?(-?0x[0-9a-f]+),(PCR|[XYUS])\]?", op)
        if m:
            pb = self.postbyte(a)
            v = int(m.group(1), 16)
            if m.group(2) == "PCR":
                return ("pcr", v & 0xFFFF)
            if pb & 0x80 and pb & 0x0F == 0x09 and (v >= 0x2800 or v < -0x800):
                return ("idx", v & 0xFFFF)
        return None

    def postbyte(self, a):
        b = self.ins[a][0]
        return b[2] if b[0] in (0x10, 0x11) else b[1]

    def collect(self):
        for a in self.ins:
            v = self.operand_value(a)
            if not v:
                continue
            kind, t = v
            if t < BASE:
                if kind in ("dp", "ext", "imm", "idx", "call", "jump"):
                    if kind != "imm" or 0x2800 <= t < 0x4000:
                        self.ramrefs.add(t)
            elif kind != "cmp" and not (kind == "imm" and t >= 0xFFF0):
                self.ref(t, kind)
        for a, is_code in self.ptr.items():
            self.ref(word(a), "tcode" if is_code else "tdata")

    # ---- pass 2: split the image into lines ---------------------------------
    def layout(self):
        """list of (address, size, type, items-per-line)"""
        forced = set(self.refs) | set(self.notes.labels) | set(self.notes.header)
        forced |= set(self.notes.files) | set(self.ptr) | set(self.data)
        out = []
        a = BASE
        block_end, block_type, per = 0, None, 0
        while a < END:
            if a in self.ins:
                out.append((a, len(self.ins[a][0]), "code", 0))
                a += len(self.ins[a][0])
                continue
            if a in self.data:
                n, block_type, per = self.data[a]
                block_end = a + n
            if a in self.ptr:
                out.append((a, 2, "ptr", 0))
                a += 2
                continue
            kind = block_type if a < block_end else None
            limit = END
            if kind:
                limit = block_end
            stop = a + 1
            while stop < limit and stop not in forced and stop not in self.ins:
                stop += 1
            avail = stop - a
            if kind == "fdb" and avail >= 2:
                n = min(avail // 2, per or 8) * 2
                out.append((a, n, "fdb", 0))
            elif kind == "str":
                n = avail if not per else min(avail, per)
                out.append((a, n, "str", 0))
            elif kind == "fcb":
                n = min(avail, per or 16)
                out.append((a, n, "fcb", 0))
            else:
                run = 1
                while run < avail and byte(a + run) == byte(a):
                    run += 1
                if run >= 64:
                    n, kind = run, "fill"
                else:
                    n, kind = min(avail, 16), "fcb"
                out.append((a, n, kind, 0))
            a += n
        return out

    def make_names(self):
        starts = {l[0] for l in self.lines}
        name = {}
        for a in set(self.refs) | set(self.notes.labels):
            if a not in starts:
                continue
            if a in self.notes.labels:
                name[a] = self.notes.labels[a]
            elif a in self.ins:
                k = self.refs.get(a, set())
                prefix = "sub" if "call" in k else "h" if "tcode" in k else "loc"
                name[a] = f"{prefix}_{a:04X}"
            else:
                name[a] = f"dat_{a:04X}"
        dup = {}
        for a, n in name.items():
            dup.setdefault(n.lower(), []).append(a)
        for a in set(self.ramrefs) | set(self.notes.ram) | set(HW_NAMES):
            dup.setdefault(self.ram_sym(a).lower(), []).append(a)
        for n, addrs in dup.items():
            if len(addrs) > 1:
                if min(addrs) < BASE:   # EQU symbols: a clash would change the bytes
                    sys.exit(f"name {n} used for several addresses: " + " ".join(f"{a:04x}" for a in addrs))
                self.notes.problems.append(f"duplicate label {n}: " + " ".join(f"{a:04x}" for a in addrs))
                for a in addrs[1:]:
                    name[a] = f"{name[a]}_{a:04X}"
        return name

    # ---- symbols ------------------------------------------------------------
    def rom_sym(self, v):
        return self.name.get(v, f"${v:04X}")

    def ram_sym(self, v):
        if v in self.notes.ram:
            return self.notes.ram[v]
        if v in HW_NAMES:
            return HW_NAMES[v]
        if v >> 8 == DPAGE:
            return f"dp_{v & 255:02X}"
        if 0x3800 <= v < 0x3C00:
            return f"cram_{v:04X}"          # colour byte of a screen cell
        if 0x3C00 <= v < 0x4000:
            return f"vram_{v:04X}"          # tile code of a screen cell
        if 0x3100 <= v < 0x3400 and not 0x3200 <= v < 0x3220 and (v & 31) in REC_FIELDS:
            return f"spr{v & 0xFFE0:04X}_{REC_FIELDS[v & 31]}"
        if 0x2800 <= v < 0x4000:
            return f"ram_{v:04X}"
        return f"${v:04X}"

    def sym(self, v):
        return self.rom_sym(v) if v >= BASE else self.ram_sym(v)

    # ---- instruction text ---------------------------------------------------
    def asm(self, a):
        b, text = self.ins[a]
        mn, _, op = text.partition(" ")
        op = op.strip()
        if not op:
            return mn, ""
        if mn in NOVALUE:
            return mn, ",".join(re.split(r"[ ,]+", op))
        v = self.operand_value(a)
        if BRANCH.match(mn):
            return mn, self.rom_sym(int(op, 16))
        if op.startswith("#"):
            if v and v[0] in ("imm", "cmp") and (v[1] >= BASE and v[1] in self.name and v[1] < 0xFFF0):
                return mn, "#" + self.name[v[1]]
            if v and 0x2800 <= v[1] < 0x4000 and v[0] == "imm":
                return mn, "#" + self.ram_sym(v[1])
            n = int(op[1:], 16)
            width = 4 if len(b) - (2 if b[0] in (0x10, 0x11) else 1) == 2 else 2
            return mn, f"#${n & (16 ** width - 1):0{width}X}"
        if op.startswith("<"):
            return mn, "<" + self.ram_sym(v[1])
        m = re.fullmatch(r"(-?0x[0-9a-f]+)", op)
        if m:
            t = v[1]
            force = ">" if t >> 8 in (DPAGE, 0) else ""
            return mn, force + self.sym(t)
        m = re.fullmatch(r"\[(-?0x[0-9a-f]+)\]", op)
        if m:
            return mn, "[" + self.sym(v[1]) + "]"
        # indexed
        ind = op.startswith("[")
        inner = op[1:-1] if ind else op
        off, reg = inner.split(",", 1)
        pb = self.postbyte(a)
        if re.fullmatch(r"-?0x[0-9a-f]+", off):
            n = int(off, 16)
            if reg == "PCR":
                prefix = "<" if pb & 0x0F == 0x0C else ">"
                disp = self.rom_sym(n & 0xFFFF)
            else:
                if not pb & 0x80:
                    prefix = "<<"
                elif pb & 0x0F == 0x08:
                    prefix = "<"
                else:
                    prefix = ">"
                if v and v[0] == "idx":
                    disp = self.sym(v[1])
                else:
                    disp = ("-" if n < 0 else "") + (f"${abs(n):02X}" if abs(n) > 9 else str(abs(n)))
            inner = f"{prefix}{disp},{reg}"
        return mn, "[" + inner + "]" if ind else inner

    def fix_names(self, text):
        """notes may cite automatic names (dat_E185, dp_B9); show the current name instead"""
        def one(m):
            a = int(m.group(2), 16) | (DPAGE << 8 if m.group(1) == "dp" else 0)
            known = self.name if a >= BASE else self.notes.ram
            return known.get(a, m.group(0))
        text = re.sub(r"\b(sub|h|dat|loc|ram)_([0-9A-F]{4})\b", one, text)
        return re.sub(r"\b(dp)_([0-9A-F]{2})\b", one, text)

    # ---- output -------------------------------------------------------------
    def render(self, line):
        a, n, kind, _ = line
        out = []
        for h in self.notes.header.get(a, []):
            out.append(f"* {self.fix_names(h)}".rstrip())
        label = self.name.get(a, "")
        if label and len(label) > 7:
            out.append(label)
            label = ""
        if kind == "code":
            mn, op = self.asm(a)
            body = f"{mn:<6} {op}".rstrip()
        elif kind == "ptr":
            body = f"FDB    {self.sym(word(a))}"
        elif kind == "fdb":
            body = "FDB    " + ",".join(f"${word(a + i):04X}" for i in range(0, n, 2))
        elif kind == "fill":
            size = "$FFF0-*" if a + n == 0xFFF0 else n   # free space: shrinks when code grows
            body = f"FILL   ${byte(a):02X},{size}"
        elif kind == "str":
            body = "FCC    " + quote(rom[a - BASE:a - BASE + n])
        else:
            body = "FCB    " + ",".join(f"${byte(a + i):02X}" for i in range(n))
        text = f"{label:<8}{body}"
        com = self.notes.comment.get(a)
        inner = [c for c in range(a + 1, a + n) if c in self.notes.comment]
        if inner:
            com = "; ".join(([com] if com else []) + [f"[{c:04X}] {self.notes.comment[c]}" for c in inner])
        listing = f"; {a:04X}"
        if kind == "code":
            listing += f" {self.ins[a][0].hex()}"
        if com:
            listing += f"  {self.fix_names(com)}"
        out.append(f"{text:<39} {listing}")
        return out

    def write(self):
        src = os.path.join(ROOT, "src")
        os.makedirs(src, exist_ok=True)
        for old in glob.glob(os.path.join(src, "*.asm")) + glob.glob(os.path.join(src, "*.inc")):
            os.remove(old)
        files = dict(self.notes.files)
        files.setdefault(BASE, "prg_6000")
        parts, cur, prev = [], None, None
        for line in self.lines:
            a = line[0]
            if a in files:
                cur = (files[a] + ".asm", [f"* {files[a]} - starts at ${a:04X}", ""])
                parts.append(cur)
                prev = None
            text = self.render(line)
            if prev and (self.notes.header.get(a) or line[2] == "code" and a in self.name
                         and self.refs.get(a, set()) & {"call", "tcode"}):
                cur[1].append("")
            cur[1].extend(text)
            prev = line
        for fname, body in parts:
            open(os.path.join(src, fname), "w", encoding="utf-8").write("\n".join(body) + "\n")

        ram = set(self.ramrefs) | set(self.notes.ram) | set(HW_NAMES)
        for a in self.ptr:
            if word(a) < BASE:
                ram.add(word(a))
        inc = ["* Hardware registers and RAM variables", "* Direct page register = $2A", ""]
        for a in sorted(ram):
            s = self.ram_sym(a)
            if s.startswith("$"):
                continue
            c = self.notes.ramc.get(a)
            inc.append(f"{s:<24}EQU    ${a:04X}" + (f"   ; {self.fix_names(c)}" if c else ""))
        open(os.path.join(src, "ram.inc"), "w", encoding="utf-8").write("\n".join(inc) + "\n")

        main = ["* Kicker / Shao-lin's Road (Konami GX477) - program ROM, 6809 @ $6000-$FFFF",
                "* Build: lwasm --raw -o kicker.bin main.asm   (or tools/build.py)", "",
                "        SETDP  $2A", '        INCLUDE "ram.inc"', "",
                f"        ORG    ${BASE:04X}", ""]
        main += [f'        INCLUDE "{f}"' for f, _ in parts]
        main += ["", "        END"]
        open(os.path.join(src, "main.asm"), "w", encoding="utf-8").write("\n".join(main) + "\n")
        code = sum(n for _, n, k, _ in self.lines if k == "code")
        auto = sum(1 for n in self.name.values() if re.fullmatch(r"(sub|h|loc|dat)_[0-9A-F]{4}", n))
        print(f"files={len(parts)} instructions={len(self.ins)} code_bytes={code} "
              f"labels={len(self.name)} auto_named={auto}")
        for p in self.notes.problems:
            print("PROBLEM", p)


def quote(bs):
    s = bs.decode("latin-1")
    for d in "/\"'|":
        if d not in s and all(32 <= c < 127 for c in bs):
            return d + s + d
    raise ValueError("unquotable string " + bs.hex())


if __name__ == "__main__":
    Gen().write()
