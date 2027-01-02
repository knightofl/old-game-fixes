#!/usr/bin/env python3
"""Generate src/<cpu>/ from the Ghidra dump, the table maps and analysis/notes/<cpu>/*.notes.

usage: python3 -I tools/gen.py main|sound     Addresses: HHHH, or bN:HHHH for bank N of the main CPU.
notes: L addr name | R addr name [comment] | H addr text | C addr text | D addr len(hex) fcb|fdb|ptr|str [n] [bN]
       N addr (immediate or 16 bit index offset is a number) | P addr [bN] [=BASE] (immediate, or extended operand in bank N, is an address; written as label of BASE +/- the rest) | S addr file
Derived from ddragon/tools/gen.py.
"""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from status import load, ROOT, fmt
CPU = {"main": dict(spaces=[(b, 0x6000, f"main_bank{b:X}_6000", f"bank{b:X}") for b in range(12)] + [(None, 0x8000, "main_fixed_8000", "fixed")], ram=0x6000),
       "sound": dict(spaces=[(None, 0x8000, "sound_8000", "sound")], ram=0x8000)}
HW = {"main": {**{0x00 + i: f"K1_CTRL{i}" for i in range(8)}, 0x08: "MATH_MUL_A", 0x09: "MATH_MUL_B", 0x0A: "MATH_DIVISOR_HI", 0x0B: "MATH_DIVISOR_LO", 0x0C: "MATH_DIVIDEND_HI", 0x0D: "MATH_DIVIDEND_LO",
               0x10: "IO_SYSTEM", 0x11: "IO_P1", 0x12: "IO_P2", 0x14: "IO_DSW1", 0x15: "IO_DSW2", 0x16: "IO_DSW3", 0x18: "IO_COIN_COUNTER", 0x1A: "IO_SOUND_IRQ", 0x1C: "IO_SOUNDLATCH", 0x1E: "IO_WATCHDOG",
               0x20: "K1_SCROLLRAM", **{0x60 + i: f"K2_CTRL{i}" for i in range(8)}, 0x80: "K2_SCROLLRAM", 0xC00: "PALETTE", 0x2000: "K1_COLOR_A", 0x2400: "K1_TILE_A", 0x2800: "K1_COLOR_B", 0x2C00: "K1_TILE_B",
               0x3000: "K1_SPRITES0", 0x3800: "K1_SPRITES1", 0x4000: "K2_COLOR_A", 0x4400: "K2_TILE_A", 0x4800: "K2_WORK", 0x5000: "K2_SPRITES0", 0x5800: "K2_SPRITES1", 0x7000: "IO_BANKSWITCH"},
      "sound": {0x0000: "IO_SOUNDLATCH", 0x2000: "IO_YM_ADDR", 0x2001: "IO_YM_DATA", 0x4000: "IO_IRQ_ACK"}}
DPDEF = {"main": 0x10, "sound": 0x60}
DP = {"main": [(None, 0x8000, 0x800C, 0), (0, 0x6111, 0x6170, 0)]}      # code running with another direct page: bank, first, end, DP
BRANCH = re.compile(r"^(L?B(RA|SR|CC|CS|EQ|GE|GT|HI|LE|LS|LT|MI|NE|PL|VC|VS|RN))$")
NOVALUE = {"TFR", "EXG", "PSHS", "PULS", "PSHU", "PULU"}


def key(s): return (int(s[1], 16), int(s[3:], 16)) if s[0] == "b" and ":" in s else (None, int(s, 16))
def sk(k): return (99 if k[0] is None else k[0], k[1])


def ident(n):
    if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", n): raise ValueError("bad identifier " + n)
    return n


class Notes:
    def __init__(self, cpu):
        self.labels, self.ram, self.ramc, self.header, self.comment, self.data, self.files = {}, {}, {}, {}, {}, {}, {}
        self.numeric, self.pointer, self.based, self.problems = set(), {}, {}, []
        for path in sorted(glob.glob(f"{ROOT}/analysis/notes/{cpu}/*.notes")):
            for no, line in enumerate(open(path, encoding="utf-8"), 1):
                line = line.rstrip("\n")
                if not line.strip() or line.startswith("#"): continue
                try: self.parse(line)
                except (ValueError, IndexError, KeyError) as exc: self.problems.append(f"{os.path.basename(path)}:{no}: {line!r} ({exc})")

    def parse(self, line):
        kind, addr, *rest = line.split(None, 2)
        k = key(addr); text = rest[0] if rest else ""
        if kind == "L":
            if k in self.labels and self.labels[k] != text.split()[0]: raise ValueError(f"second name, first {self.labels[k]}")
            self.labels[k] = ident(text.split()[0])
        elif kind == "R":
            p = text.split(None, 1)
            if k[1] in self.ram and self.ram[k[1]] != p[0]: raise ValueError(f"second name, first {self.ram[k[1]]}")
            self.ram[k[1]] = ident(p[0])
            if len(p) > 1: self.ramc[k[1]] = p[1]
        elif kind == "H": self.header.setdefault(k, []).append(text)
        elif kind == "C": self.comment[k] = text
        elif kind == "D":
            p = text.split(); bank = k[0]
            if p[-1][0] == "b" and len(p[-1]) == 2: bank = int(p.pop()[1], 16)
            if p[1] not in ("fcb", "fdb", "ptr", "str"): raise ValueError("bad type")
            self.data[k] = (int(p[0], 16), p[1], int(p[2]) if len(p) > 2 else 0, bank)
        elif kind == "N": self.numeric.add(k)
        elif kind == "P":
            p = text.split(); self.pointer[k] = k[0]
            for q in p:
                if q[0] == "=": self.based[k] = int(q[1:], 16)
                else: self.pointer[k] = int(q[1], 16)
        elif kind == "S": self.files[k] = ident(text.split()[0])
        else: raise ValueError("unknown directive")


class Gen:
    def __init__(self, cpu):
        self.cpu = cpu; self.c = CPU[cpu]; self.ins = load(cpu); self.notes = Notes(cpu); self.hw = HW[cpu]
        self.img = {b: (org, open(f"{ROOT}/regions/{f}.bin", "rb").read()) for b, org, f, _ in self.c["spaces"]}
        for k, v in self.ins.items(): assert self.bytes(k, len(v[0])) == v[0], k
        self.ptr = {}                     # (bank, addr) -> (is code, bank used for $6000-$7FFF targets)
        for name in ("map", "flow_tables"):
            p = f"{ROOT}/analysis/map/{cpu}.{name}"
            for l in open(p) if os.path.exists(p) else []:
                f = l.split("#")[0].split()
                if f and f[0] == "table":
                    b, a = key(f[1])
                    for i in range(int(f[2])): self.ptr[b, a + int(f[3]) * i] = (True, int(f[4][1], 16) if len(f) > 4 else b)
        for (b, a), (n, t, _, tb) in self.notes.data.items():
            if t == "ptr":
                for i in range(n // 2): self.ptr.setdefault((b, a + 2 * i), (False, tb))
        self.auto_ptr()
        for k in list(self.ptr):
            if k in self.ins or (k[0], k[1] + 1) in self.ins: sys.exit("pointer overlaps code " + fmt(k))
        self.refs, self.ramrefs, self.xref = {}, set(), {}
        for k in self.ins:
            v = self.operand(k)
            if v:
                if self.isram(v[1]): self.ramrefs.add(v[1][1])
                self.ref(v[1], v[0], k)
        for k, (code, tb) in self.ptr.items(): self.ref(self.space(self.word(k), tb), "tcode" if code else "tdata", k)
        self.inner = {(k[0], k[1] + i): (k, i) for k, v in self.ins.items() for i in range(1, len(v[0]))}
        self.lines = {b: self.layout(b) for b in self.img}
        start = {(b, l[0]) for b, ls in self.lines.items() for l in ls}
        for what, d in (("L", self.notes.labels), ("C", self.notes.comment), ("H", self.notes.header), ("S", self.notes.files)):
            for k in d:
                if k not in start: self.notes.problems.append(f"{what} {fmt(k)} is not the start of a line")
        for k, (n, *_) in self.notes.data.items():
            if any((k[0], k[1] + i) in self.ins for i in range(n)): self.notes.problems.append(f"D {fmt(k)} covers code")
        self.name = self.make_names()

    def has(self, k): return k[0] in self.img and self.img[k[0]][0] <= k[1] < self.img[k[0]][0] + len(self.img[k[0]][1])
    def bytes(self, k, n): o, d = self.img[k[0]]; return d[k[1] - o:k[1] - o + n]
    def byte(self, k): return self.bytes(k, 1)[0]
    def word(self, k): d = self.bytes(k, 2); return d[0] << 8 | d[1]
    def isram(self, k): return k[0] is None and (k[1] < self.c["ram"] or self.cpu == "main" and k[1] == 0x7000)
    def space(self, v, bank):
        """address value -> key; None bank for the fixed ROM, 'num' when the bank is not known"""
        if self.cpu != "main" or v >= 0x8000 or v < 0x6000: return (None, v)
        return (bank, v) if bank is not None else ("num", v)

    def auto_ptr(self):
        """LDr #T ... LDs [ABD],r : T is a table of data pointers; it ends where its lowest target starts"""
        self.auto = {}
        ks = sorted(self.ins, key=sk); at = {k: i for i, k in enumerate(ks)}
        starts = {}
        for k in ks:
            m = re.match(r"LD([XYU]) #0x([0-9a-f]+)$", self.ins[k][1])
            if m: starts.setdefault(self.space(int(m[2], 16), k[0]), []).append((k, m[1]))
        for t, uses in starts.items():
            if not self.has(t) or t in self.ins or t in self.ptr or any(t[1] - i > 0 and (t[0], t[1] - i) in self.notes.data and self.notes.data[t[0], t[1] - i][0] > i for i in range(0, 64)): continue
            hit = False
            for k, r in uses:
                for j in range(at[k] + 1, min(at[k] + 6, len(ks))):
                    x = self.ins[ks[j]][1]
                    if re.match(rf"LD[XYU] [ABD],{r}$", x): hit = True; break
                    if re.match(rf"(LD{r}|LEA{r}|TFR .,{r})", x) or "TERMINATOR" in self.ins[ks[j]][2]: break
            if not hit: continue
            a, end, n = t[1], 0x10000, 0
            while a + 1 < end and n < 128 and self.has((t[0], a + 1)) and (t[0], a) not in self.ins and (a == t[1] or (t[0], a) not in starts):
                v = self.word((t[0], a)); s = self.space(v, t[0])
                if not (s[0] != "num" and self.has(s) and v != 0xFFFF and v >= self.c["ram"] and s not in getattr(self, "inner", ())): break
                if s[0] == t[0] and v > a: end = min(end, v)
                a += 2; n += 1
            if n >= 2:
                self.auto[t] = n
                for i in range(n): self.ptr.setdefault((t[0], t[1] + 2 * i), (False, t[0]))

    def ref(self, k, kind, frm):
        if k[0] != "num" and self.has(k): self.refs.setdefault(k, set()).add(kind); self.xref.setdefault(k, []).append(frm)

    def dp(self, k):
        for b, lo, hi, v in DP.get(self.cpu, ()):
            if k[0] == b and lo <= k[1] < hi: return v
        return DPDEF[self.cpu]

    def post(self, k): b = self.ins[k][0]; return b[2] if b[0] in (0x10, 0x11) else b[1]

    def operand(self, k):
        """(kind, key) of the address-like operand or None"""
        b, text, _, flows, _ = self.ins[k]; mn, _, op = text.partition(" "); op = op.strip()
        if not op or mn in NOVALUE: return None
        if mn in ("AIM", "OIM", "EIM", "TIM"): op = op.split(",", 1)[1]
        if flows and (BRANCH.match(mn) or mn in ("JSR", "JMP")) and re.fullmatch(r"0x[0-9a-f]+", op):
            v = int(op, 16); t = [key(f) for f in flows]; t = [x for x in t if x[1] == v]
            banked = [x for x in t if x[0] is not None]
            s = banked[0] if banked else self.space(v, k[0] if k[0] is not None else self.flowbank(k))
            return ("call" if mn.endswith("SR") else "jump", s)
        if op.startswith("#"):
            v = int(op[1:], 16)
            if k in self.notes.numeric: return None
            if k in self.notes.pointer: return ("imm", self.space(self.notes.based.get(k, v), self.notes.pointer[k]))
            if mn in ("LDX", "LDY", "LDU") and v >= 0x100: return ("imm", self.space(v, k[0]))
            if mn[:3] in ("CMP", "CPX") and len(b) >= 3 and mn[-1] in "XYU": return ("cmp", self.space(v, k[0]))
            return None
        if op.startswith("<"): return ("dp", (None, self.dp(k) << 8 | int(op[1:], 16)))
        m = re.fullmatch(r"\[?(0x[0-9a-f]+)\]?", op)
        if m: v = int(m[1], 16); return ("ext", (None, v) if self.cpu == "main" and v == 0x7000 and mn[:2] == "ST" else self.space(v, self.notes.pointer.get(k, k[0])))
        m = re.fullmatch(r"\[?(-?0x[0-9a-f]+),(PCR|[XYUS])\]?", op)
        if m:
            v = int(m[1], 16)
            if m[2] == "PCR": return ("pcr", self.space(v & 0xFFFF, k[0]))
            if self.post(k) & 0x8F == 0x89 and (v >= 0x200 or v < -0x800) and k not in self.notes.numeric: return ("idx", self.space(v & 0xFFFF, k[0]))
        return None

    def flowbank(self, k):
        if not hasattr(self, "_fl"):
            self._fl = {}; p = f"{ROOT}/analysis/map/{self.cpu}.flow"
            for l in open(p) if os.path.exists(p) else []:
                f = l.split()
                if f and f[0] == "flow": self._fl[key(f[1])] = int(f[2][1], 16)
        return self._fl.get(k)

    def layout(self, b):
        org, d = self.img[b]; end = org + len(d); out = []; a = org; bend = 0; bt = None; per = 0
        forced = {x[1] for s in (self.refs, self.notes.labels, self.notes.header, self.notes.files, self.ptr, self.notes.data, self.notes.comment) for x in s if x[0] == b}
        while a < end:
            k = (b, a)
            if k in self.ins: n = len(self.ins[k][0]); out.append((a, n, "code")); a += n; continue
            if k in self.notes.data: n, bt, per, _ = self.notes.data[k]; bend = a + n
            if k in self.ptr: out.append((a, 2, "ptr")); a += 2; continue
            kind = bt if a < bend else None; lim = bend if kind else end; s = a + 1
            while s < lim and s not in forced and (b, s) not in self.ins: s += 1
            av = s - a
            if kind == "fdb" and av >= 2: n = min(av // 2, per or 8) * 2
            elif kind == "str": n = min(av, per or av)
            elif kind == "fcb": n = min(av, per or 16)
            else:
                run = 1
                while run < av and d[a - org + run] == d[a - org]: run += 1
                n, kind = (run, "fill") if run >= 32 else (min(av, 16), "fcb")
            if kind == "ptr": kind = "fcb"
            out.append((a, n, kind)); a += n
        return out

    def make_names(self):
        starts = {(b, l[0]) for b, ls in self.lines.items() for l in ls}; name = {}
        for k in set(self.refs) | set(self.notes.labels):
            if k not in starts: continue
            pre = f"b{k[0]:X}_" if k[0] is not None else ""
            if k in self.notes.labels: name[k] = self.notes.labels[k]; continue
            r = self.refs.get(k, set())
            t = ("sub" if "call" in r else "h" if "tcode" in r else "loc") if k in self.ins else "dat"
            name[k] = f"{pre}{t}_{k[1]:04X}"
        dup = {}
        for k, n in name.items(): dup.setdefault(n.lower(), []).append(k)
        for a in set(self.ramrefs) | set(self.notes.ram) | set(self.hw):
            s = self.ram_sym(a)
            if s[0] != "$" and "+" not in s: dup.setdefault(s.lower(), []).append(("ram", a))
        for n, ks in dup.items():
            if len(ks) > 1:
                self.notes.problems.append(f"duplicate name {n}: " + " ".join(f"{x[0]}:{x[1]:04X}" for x in ks))
                for x in sorted((x for x in ks if x[0] != "ram"), key=sk)[0 if any(x[0] == "ram" for x in ks) else 1:]: name[x] = f"{name[x]}_{'' if x[0] is None else 'b%X_' % x[0]}{x[1]:04X}"
        return name

    def ram_sym(self, v):
        if v in self.notes.ram: return self.notes.ram[v]
        if v in self.hw: return self.hw[v]
        if self.cpu == "main":
            for b, e in ((0xC00, 0xD00), (0x2000, 0x2400), (0x2400, 0x2800), (0x2800, 0x2C00), (0x2C00, 0x3000), (0x3000, 0x3800), (0x3800, 0x4000), (0x4000, 0x4400), (0x4400, 0x4800), (0x5000, 0x5800), (0x5800, 0x6000), (0x20, 0x60), (0x80, 0xC0)):
                if b < v < e: return f"{self.notes.ram.get(b, self.hw[b])}+${v - b:02X}"
        return f"ram_{v:04X}" if (0x1000 <= v < 0x2000 or 0x4800 <= v < 0x5000 if self.cpu == "main" else 0x6000 <= v < 0x6800) else f"${v:04X}"

    def sym(self, k):
        if k[0] == "num": return f"${k[1]:04X}"
        if self.isram(k): return self.ram_sym(k[1])
        if k in self.name: return self.name[k]
        if k in self.inner:
            s, i = self.inner[k]
            if s in self.name: return f"{self.name[s]}+{i}"
        return f"${k[1]:04X}"

    def asm(self, k):
        b, text, *_ = self.ins[k]; mn, _, op = text.partition(" "); op = op.strip()
        if not op: return mn, ""
        if mn in NOVALUE: return mn, ",".join(re.split(r"[ ,]+", op))
        v = self.operand(k); pre = ""
        if mn in ("AIM", "OIM", "EIM", "TIM"): i, op = op.split(",", 1); pre = f"#${int(i[1:], 16):02X},"
        if v and v[0] in ("call", "jump"): return mn, (">" if v[1][1] >> 8 in (self.dp(k), 0) else "") + self.sym(v[1])
        if op.startswith("#"):
            n = int(op[1:], 16); w = 4 if len(b) - (2 if b[0] in (0x10, 0x11) else 1) == 2 else 2
            if v and (v[0] == "imm" or v[1] in self.name):
                s = self.sym(v[1])
                if not (v[0] == "imm" and v[1][1] < self.c["ram"] and v[1][1] not in self.ramrefs | set(self.notes.ram) | set(self.hw)): 
                    d = n - v[1][1] if k in self.notes.based else 0
                    return mn, "#" + s + (f"{'-' if d < 0 else '+'}${abs(d):02X}" if d else "")
            return mn, f"#${n & (16 ** w - 1):0{w}X}"
        if op.startswith("<"): return mn, pre + "<" + self.sym(v[1])
        m = re.fullmatch(r"(\[?)(0x[0-9a-f]+)\]?", op)
        if m:
            s = self.sym(v[1])
            return mn, f"[{s}]" if m[1] else pre + (">" if v[1][1] >> 8 in (self.dp(k), 0) else "") + s
        ind = op.startswith("["); inner = op.strip("[]"); off, reg = inner.split(",", 1)
        if re.fullmatch(r"-?0x[0-9a-f]+", off):
            n = int(off, 16); num = ("-" if n < 0 else "") + (f"${abs(n):02X}" if abs(n) > 9 else str(abs(n)))
            pb = self.post(k)
            if reg == "PCR": f, num = "<" if pb & 15 == 12 else ">", self.sym(v[1])
            else:
                f = "<<" if not pb & 0x80 else "<" if pb & 15 == 8 else ">"
                if v and v[0] == "idx": num = self.sym(v[1])
            inner = f"{f}{num},{reg}"
        return mn, f"[{inner}]" if ind else pre + inner

    def fix(self, text):
        """automatic names quoted in notes follow later renames"""
        def one(m):
            k = (int(m[1][1], 16) if m[1] else None, int(m[3], 16)); return self.name.get(k, m[0]) if len(m[3]) == 4 and k[1] >= self.c["ram"] else self.notes.ram.get(k[1], m[0])
        return re.sub(r"\b(b[0-9AB]_)?(sub|h|dat|loc|ram|zp)_([0-9A-F]{2,4})\b", one, text)

    def render(self, b, line):
        a, n, kind = line; k = (b, a); out = [f"* {self.fix(h)}".rstrip() for h in self.notes.header.get(k, [])]
        for _, lo, hi, v in (x for x in DP.get(self.cpu, ()) if x[0] == b and a in x[1:3]): out.append(f"        SETDP  {f'${v if a == lo else DPDEF[self.cpu]:02X}'}")
        label = self.name.get(k, "")
        if len(label) > 7: out.append(label); label = ""
        if kind == "code": mn, op = self.asm(k); body = f"{mn:<6} {op}".rstrip()
        elif kind == "ptr": body = f"FDB    {self.sym(self.space(self.word(k), self.ptr[k][1]))}"
        elif kind == "fdb": body = "FDB    " + ",".join(f"${self.word((b, a + i)):04X}" for i in range(0, n, 2))
        elif kind == "fill": body = f"FILL   ${self.byte(k):02X},{n}"
        elif kind == "str" and all(32 <= c < 127 and c != 47 for c in self.bytes(k, n)): body = "FCC    /" + self.bytes(k, n).decode() + "/"
        else: body = "FCB    " + ",".join(f"${x:02X}" for x in self.bytes(k, n))
        com = self.notes.comment.get(k); lst = f"; {a:04X}" + (f" {self.ins[k][0].hex()}" if kind == "code" else "")
        out.append(f"{label:<8}{body} ".ljust(40) + lst + (f"  {self.fix(com)}" if com else ""))
        return out

    def write(self):
        src = f"{ROOT}/src/{self.cpu}"; os.makedirs(src, exist_ok=True); self.about = {}      # 파일 머리말: analysis/notes/<cpu>/files.txt
        for l in open(f"{ROOT}/analysis/notes/{self.cpu}/files.txt", encoding="utf-8") if os.path.exists(f"{ROOT}/analysis/notes/{self.cpu}/files.txt") else ():
            if "|" in l and l[0] != "#": n, t = l.rstrip("\n").split("|", 1); self.about.setdefault(n.strip(), []).append(t.strip())
        for old in glob.glob(src + "/*"): os.remove(old)
        main = [f"* 콘트라(Contra, Konami GX633, 1987, MAME 세트 contra) - {'메인 CPU (HD6309E, 6809 명령만 사용)' if self.cpu == 'main' else '사운드 CPU (6809)'}", "* tools/gen.py가 만든 파일이다. 고칠 때는 이 파일이 아니라 analysis/notes를 고친다", ""]
        main += [f"        SETDP  ${DPDEF[self.cpu]:02X}"]
        main += ['        INCLUDE "ram.inc"', ""]
        for b, org, _, title in self.c["spaces"]:
            main += [f"* {title}: {'고정 ROM' if b is None else '뱅크 창 $6000-$7FFF'}", f"        ORG    ${org:04X}"]; files = {k[1]: f for k, f in self.notes.files.items() if k[0] == b}; files.setdefault(org, title); cur = None; prev = None
            for line in self.lines[b]:
                a = line[0]
                if a in files:
                    if cur: open(cur[0], "w", encoding="utf-8").write("\n".join(cur[1]) + "\n")
                    fn = (title + "_" if b is not None and files[a] != title else "") + files[a] + ".asm"
                    cur = (f"{src}/{fn}", [f"* {fn[:-4]} - 시작 주소 ${a:04X}" + (f", 뱅크 {b:X}" if b is not None else "")] + [f"* {x}" for x in self.about.get(fn[:-4], [])] + [""]); main.append(f'        INCLUDE "{fn}"'); prev = None
                if prev and ((b, a) in self.notes.header or line[2] == "code" and self.refs.get((b, a), set()) & {"call", "tcode"}): cur[1].append("")
                cur[1].extend(self.render(b, line)); prev = line
            open(cur[0], "w", encoding="utf-8").write("\n".join(cur[1]) + "\n"); main.append("")
        open(f"{src}/main.asm", "w").write("\n".join(main + ["        END"]) + "\n")
        inc = ["* 하드웨어 레지스터와 RAM 변수", ""]
        for a in sorted(set(self.ramrefs) | set(self.notes.ram) | set(self.hw)):
            s = self.ram_sym(a); c = self.notes.ramc.get(a)
            if s[0] != "$" and "+" not in s: inc.append(f"{s:<24}EQU    ${a:04X}" + (f"   ; {self.fix(c)}" if c else ""))
        open(f"{src}/ram.inc", "w", encoding="utf-8").write("\n".join(inc) + "\n")
        au = lambda t: sum(bool(re.fullmatch(rf"(b[0-9AB]_)?{t}_[0-9A-F]{{4}}", n)) for n in self.name.values())
        rn = [self.ram_sym(a) for a in self.ramrefs]
        print(f"{self.cpu}: instructions {len(self.ins)} labels {len(self.name)}; automatic: routines {au('(sub|h)')} local {au('loc')} data {au('dat')} ram {sum(bool(re.match('(ram)_[0-9A-F]+$', x)) for x in rn)}/{len(rn)}")
        for p in self.notes.problems: print("PROBLEM", p)


if __name__ == "__main__":
    g = Gen(sys.argv[1])
    if "--check" in sys.argv: print("\n".join(g.notes.problems) or "no problems")
    else: g.write()
