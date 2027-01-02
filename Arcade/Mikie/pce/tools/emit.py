"""6809 명령 하나를 HuC6280 명령 목록으로 바꾼다.
6809의 A = CPU A; B, X, Y, U는 제로 페이지(rB, rX, rY, rU, 아래 바이트 먼저); S = 하드웨어 스택; CPU의 X와 Y는 임시로 쓴다."""
import re
from ir import BR, F, ORDER, REGS, SIZE, UN
CLOB_C = {"clc", "sec", "adc", "sbc", "cmp", "cpx", "cpy", "asl", "lsr", "rol", "ror", "plp"}
CLOB_NZ = CLOB_C - {"clc", "sec"} | {"lda", "ldx", "ldy", "tax", "tay", "txa", "tya", "tsx", "inc", "dec", "inx", "iny", "dex", "dey", "and", "ora", "eor", "bit", "pla", "plx", "ply"}
MN = {"LD": "lda", "ST": "sta", "ADD": "adc", "ADC": "adc", "SUB": "sbc", "SBC": "sbc", "CMP": "cmp", "AND": "and", "OR": "ora", "EOR": "eor", "BIT": "bit"}
RM = {"INC": "inc", "DEC": "dec", "LSL": "asl", "LSR": "lsr", "ROR": "ror", "ROL": "rol"}


class Em:
    lab = 0

    def __init__(s, P, i, adj=0): s.P, s.i, s.o, s.live, s.adj, s.y, s.k = P, i, [], i.live_out, adj, None, i.k; s.far = False
    def __call__(s, *a):
        for x in a:
            if x and "\x01" in x:
                h, adj, t = x.split("\x01"); s.o.append(adj); x = h + t
            if x: s.o.append(x)
    def now(s, n=0):
        """address of byte n, index register set up at once"""
        t = s.at(n)
        if t and "\x01" in t: _, adj, t = t.split("\x01"); s.o.append(adj)
        return t
    def L(s): Em.lab += 1; return f"L{Em.lab}_"
    def note(s, m): s.P.note(m, s.k)
    def fnote(s, m):
        """a problem with flags matters only when the next instruction looks at them"""
        n = s.P.next[s.k]
        if n in s.P.ix and s.P.I(n).mn in ("BEQ", "BNE", "BPL", "BMI", "BHI", "BLS", "BCC", "BCS", "BGE", "BLE", "BGT", "BLT"): s.note(m)
    def next_is(s, *m): n = s.P.next[s.k]; return n in s.P.ix and s.P.I(n).mn in m
    @property
    def A(s): return "A" in s.live
    @property
    def nz(s): return bool(s.live & {"N", "Z"})
    @property
    def c(s): return "C" in s.live

    # ---- operand addressing
    def smode(s): return s.i.op.kind == "idx" and s.i.op.reg == "S"
    def sv(s): return ("tay", "say") if s.smode() else ("tax", "sax")
    def prep(s):
        """everything needed before at(); never changes A"""
        o = s.i.op
        if o.kind != "idx": return
        if o.reg == "S":
            if o.post == 1: s("plx", "stx rT"); return
            if o.acc:
                if o.acc != "B": s.note("S,A operand")
                s("say", "tsx", "txa", "clc", "adc rB", "tax", "say"); return
            if o.pre: s.note("pre decrement on S")
            s("tsx"); return
        if o.pre: s.bump(o.reg, -o.pre)
        z = "r" + o.reg; s.p = z
        if o.ind and s.i.mn not in ("JSR", "JMP"):          # [A,Y] [D,Y] [n,Y]
            if o.acc == "B": s("tax", "ldy rB", f"lda ({z}),y", "sta rP+1", "iny", f"lda ({z}),y", "sta rP", "txa")
            elif not o.acc and not o.sym and 0 <= o.off < 250: s("tax", f"ldy #{o.off}", f"lda ({z}),y", "sta rP+1", "iny", f"lda ({z}),y", "sta rP", "txa")
            else: s.note("indirect")
            s.p = "rP"; s.far = True; return
        if o.acc == "A": s("tay"); s.y = 0
        elif o.acc == "B": s("ldy rB"); s.y = 0
        elif o.acc == "D": s("tax", "clc", "lda rB", f"adc {z}", "sta rP", "txa", f"adc {z}+1", "sta rP+1", "txa"); s.p = "rP"; s.far = True
        elif o.sym or o.off < 0 or o.off > 250:
            e = o.sym or f"{o.off}"
            s("tax", "clc", f"lda {z}", f"adc #<({e})", "sta rP", f"lda {z}+1", f"adc #>({e})", "sta rP+1", "txa"); s.p = "rP"; s.far = True
    def base(s): o = s.i.op; return 0 if s.far or o.acc else o.off
    def slot(s, n):
        i = s.i; o = i.op
        if o.acc: return f"$2101+{o.off + n},x"
        w = o.off + n
        return f"$2101+{s.P.depth(i, w) + s.adj if w < len(i.lay) else w - sum(s.P.dropped_slot(x) for x in i.lay) + s.adj},x"
    def at(s, n=0):
        o = s.i.op
        if o.kind == "imm": return None
        if o.kind == "abs": return o.expr + (f"+{n}" if n else "")
        if o.reg == "S": return "rT" if o.post == 1 else s.slot(n)
        w = s.base() + n
        if w == 0 and s.y is None: return f"({s.p})"
        adj = f"ldy #{w}" if s.y is None else {w - 1: "iny", w + 1: "dey", w: ""}.get(s.y)
        if adj is None: s.note("offset order")
        s.y = w; return (f"\x01{adj}\x01" if adj else "") + f"({s.p}),y"
    def fin(s):
        o = s.i.op
        if o.kind == "idx" and o.post:
            if o.reg == "S":
                if o.post == 2: s(*["plx"] * 2); s.fnote("post increment on S")
            elif s.next_is("BEQ", "BNE", "BPL", "BMI", "BCC", "BCS", "BHI", "BLS") and s.i.mn[:2] == "CM":
                s("php"); s.bump(o.reg, o.post); s("plp")
            else: s.bump(o.reg, o.post)
            return True
    def bump(s, r, n):
        z = "r" + r
        if n in (1, 2, 3) and (n < 3 or s.c):
            for _ in range(n): l = s.L(); s(f"inc {z}", f"bne {l}", f"inc {z}+1", l + ":")
        elif n == -1: l = s.L(); s(f"ldx {z}", f"bne {l}", f"dec {z}+1", l + ":", f"dec {z}")
        elif 0 < n < 256: l = s.L(); s("tay", "clc", f"lda {z}", f"adc #{n}", f"sta {z}", f"bcc {l}", f"inc {z}+1", l + ":", "tya")
        elif -256 < n < 0: l = s.L(); s("tay", "sec", f"lda {z}", f"sbc #{-n}", f"sta {z}", f"bcs {l}", f"dec {z}+1", l + ":", "tya")
        else: s("tay", "clc", f"lda {z}", f"adc #<({n})", f"sta {z}", f"lda {z}+1", f"adc #>({n})", f"sta {z}+1", "tya")

    def normalise(s, force=False):
        """turn the inverted carry into the 6809 one"""
        if s.nz: s("php", "say", "pla", "eor #1", "pha", "say", "plp") if not s.A or True else None
        else: s("rol a", "eor #1", "ror a")
    def adjust_in(s, want):
        if s.i.pol != want: s("rol a", "eor #1", "ror a")

    def flagsA(s): s("tax")      # N Z of A, X is scratch


def P_video(e): return e.P.cfg.is_video(e.k)


def imm(o, hi=False):
    if o.expr.startswith("$"): v = o.val; return f"#${(v >> 8 if hi else v) & 255:02X}"
    return f"#{'>' if hi else '<'}({o.expr})"


def emit(P, i, adj=0):
    e = Em(P, i, adj); custom = P.cfg.custom.get(F(i.k))
    if custom is not None: return list(custom)
    body(e)
    if i.norm and e.c: e.normalise()
    u, d = P.ud[P.ix[i.k]]; mn = i.mn; ops = {x.split()[0] for x in e.o if not x.endswith(":")}
    if mn in ("JMP", "JSR", "RTS", "PSHS", "PULS", "LEAS", "ANDCC", "ORCC", "BRN") or mn in BR: return e.o
    if adj: return e.o
    if e.nz and d & {"N", "Z"}:            # 검사: 결과의 플래그를 마지막으로 정하는 명령이 색인 준비여서는 안 된다
        last = next((x for x in reversed(e.o) if x.split()[0] in CLOB_NZ), "")
        if re.match(r"(ldy #|iny|dey|inx|dex|clx|cly|ldy rB|adc #>)", last): e.note(f"FLAGS set by '{last}'")
    cbad = e.c and "C" not in d and ops & CLOB_C; nzbad = e.nz and not d & {"N", "Z"} and ops & CLOB_NZ
    if cbad or nzbad:
        if cbad and e.nz and d & {"N", "Z"}:
            # C must survive and N/Z are results: keep C in the other direction
            e.note("carry kept across a flag result")
            return ["php"] + [x for x in emit(P, i, 1)] + ["php", "say", "pla", "sta rT", "pla", "and #1", "lsr rT", "asl rT", "ora rT", "pha", "say", "plp"] if False else ["php"] + emit(P, i, 1) + ["jsr merge_carry"]
        if e.smode(): return ["php"] + emit(P, i, 1) + ["plp"]
        return ["php"] + e.o + ["plp"]
    return e.o


def vstore(e):
    """화면 RAM에 쓰는 명령: 커널의 vst 루틴이 RAM 사본에 쓰고 그 칸을 BAT에도 쓴다. X, Y = 오프셋(또는 주소)"""
    i, o = e.i, e.i.op; src = i.mn[2:]; off = (o.val if o.kind == "abs" else o.off) & 0xFFFF; b = "0" if o.kind == "abs" else o.reg
    if o.pre or o.acc: e.note("video store form")
    if off: e(f"ldx #${off & 255:02X}", f"ldy #${off >> 8:02X}", f"jsr vst{src}_{b}")
    else: e(f"jsr vst{src}_{b}0")
    if o.post: e.bump(o.reg, o.post)


def body(e):
    if P_video(e): return vstore(e)
    P, i, o, mn = e.P, e.i, e.i.op, e.i.mn; B = "rB"
    if o.kind == "abs" and o.expr in P.cfg.io:
        r = P.cfg.io[o.expr]
        if mn.startswith("ST") or mn == "CLR":
            if r is None: return
            if r.startswith("jsr"): return e(r + ("B" if mn == "STB" else "Z" if mn == "CLR" else ""))
        if r is None: e.note("read of a dropped register")
        o.expr = r or o.expr
    if mn in BR: return branch(e, mn)
    if mn == "BRN": return
    if mn == "JSR" and i.pol == "i" and any("C" in e.P.I(t).live_in for t in i.calls): e.note("carry into a call"); e.normalise()
    if mn in ("JMP", "JSR"): return jump(e, mn)
    if mn == "RTS":
        if e.c and i.pol == "i": e.normalise()
        return e("rts")
    if mn in ("ORCC", "ANDCC"):
        if o.val == 1: e("sec")
        elif o.val == 0xFE: e("clc")
        elif mn == "ORCC": e.note("interrupt mask")
        return
    if mn == "MUL": return e("jsr mul8")
    if mn == "ABX": l = e.L(); return e("tax", "clc", "lda rX", "adc rB", "sta rX", f"bcc {l}", "inc rX+1", l + ":", "txa")
    if mn == "SEX": l = e.L(); return e("cla", "ldx rB", f"bpl {l}", "lda #$FF", l + ":")
    if mn == "DAA": return
    if mn == "NOP": return
    if mn == "XPSHS": return e("ldx rB", "phx")
    if mn == "XPULS": return e("plx", "stx rB")
    if mn == "LDS": return e.note("LDS")
    if mn in ("PSHS", "PULS"): return pushpull(e)
    if mn in ("PSHU", "PULU"): return pushu(e)
    if mn == "TFR": return tfr(e, *i.regs)
    if mn == "EXG":
        if set(i.regs) == {"A", "B"}: return e("ldx rB", "sta rB", "txa")
        return e.note("EXG")
    if mn.startswith("LEA"): return lea(e, mn[3])
    m = re.match(r"(LD|ST|CMP)([XYU])$", mn)
    if m: return word(e, m[1], m[2])
    m = re.match(r"(LD|ST|ADD|SUB|CMP)D$", mn)
    if m: return dop(e, m[1])
    if mn[:-1] in UN and mn[-1] in "AB": return unary(e, mn[:-1], mn[-1])
    if mn in UN: return memop(e, mn)
    m = re.match(r"(LD|ST|ADD|SUB|CMP|AND|OR|EOR|BIT|ADC|SBC)([AB])$", mn)
    if not m: e.note("not translated"); return e(f'.error "{i.raw}"')
    b, r = m[1], m[2]; nxt = P.next[i.k]; daa = b in ("ADD", "ADC") and nxt in P.ix and P.I(nxt).mn == "DAA"
    if b == "ADC": e.adjust_in("n")
    if b == "SBC": e.adjust_in("i")
    pre = {"ADD": "clc", "SUB": "sec"}.get(b, "")
    if o.kind == "imm": ea = imm(o)
    else:
        n0 = len(e.o); e.prep()
        if b in ("ADC", "SBC") and e.far: e.o.insert(n0, "php"); e("plp")
    op = MN[b]
    if r == "A":
        if o.kind != "imm": ea = e.at()
        if b == "BIT" and "N" in e.live: a, z = e.sv(); e(a, f"and {ea}", z)
        elif b == "BIT" and o.kind == "idx" : a, z = e.sv(); e(a, f"and {ea}", z)
        elif b == "ST" and o.acc == "A" and False: pass
        else: e("sed" if daa else "", pre, f"{op} {ea}", "cld" if daa else "")
        if e.fin() and e.nz: e.flagsA() if b in ("LD", "ST") else e.fnote("flags after post increment") if b != "CMP" and o.reg != "S" else None
        elif b == "ST" and e.nz: e.flagsA()
        return
    if o.kind != "idx" and b in ("LD", "ST", "CMP"):
        if o.kind != "imm": ea = e.at()
        if b == "LD": e("stz rB") if o.kind == "imm" and o.val == 0 and not e.nz and not o.key else e(f"ldx {ea}", "stx rB")
        elif b == "ST": e("ldx rB", f"stx {ea}")
        else: e("ldx rB", f"cpx {ea}")
        return
    if e.smode() and b == "LD" and not o.acc:
        e(f"ldy {e.at()}", "sty rB")
        if e.fin() and e.nz: e("ldx rB")
        return
    a, z = e.sv() if e.A else ("", "")
    if o.kind != "imm": ea = e.now() if b == "ST" and e.nz else e.at()      # ldy #n 은 플래그를 정하는 lda rB 보다 앞에
    e(a)
    if b == "LD": e(f"lda {ea}", "sta rB")
    elif b == "ST": e("lda rB", f"sta {ea}")
    elif b == "CMP": e("lda rB", f"cmp {ea}")
    elif b == "BIT": e("lda rB", f"and {ea}")
    else: e("sed" if daa else "", "lda rB", pre, f"{op} {ea}", "sta rB", "cld" if daa else "")
    e(z)
    if e.fin() and e.nz: e("ldx rB") if b in ("LD", "ST") else e.fnote("flags after post increment")


def branch(e, mn):
    t = "@" + F(e.i.op.key); inv = e.i.pol == "i"
    if e.i.op.key not in e.P.ix: t = "@" + F(e.i.op.key)
    if mn in ("BCS", "BCC"): e(f"{'bcc' if (mn == 'BCS') == inv else 'bcs'} {t}")
    elif mn in ("BHI", "BLS"):
        if inv:
            if mn == "BHI": l = e.L(); e(f"beq {l}", f"bcs {t}", l + ":")
            else: e(f"bcc {t}", f"beq {t}")
        elif mn == "BHI": l = e.L(); e(f"beq {l}", f"bcc {t}", l + ":")
        else: e(f"bcs {t}", f"beq {t}")
    else: e({"BEQ": "beq", "BNE": "bne", "BPL": "bpl", "BMI": "bmi", "BGE": "bpl", "BLT": "bmi", "BGT": "bmi", "BLE": "bpl"}[mn] + " " + t)


def jump(e, mn):
    P, i, o = e.P, e.i, e.i.op; x = "jmp" if mn == "JMP" else "jsr"
    if not i.indirect: return e(f"{x} @{F(o.key)}")
    if o.acc and o.ind: return e("tax" if o.acc == "A" else "ldx rB", *["inx"] * (2 * P.negsite.get(i.k, 0)), f"{x} @T{F(i.k)}")
    if o.reg == "X" and not o.off and mn == "JMP": return e("jmp (rX+$2000)")
    e.note("indirect jump form")


def unary(e, b, r):
    if r == "A":
        if b == "CLR": e("lda #0" if e.nz else "cla")
        elif b == "TST": e("tax" if e.nz else "")
        elif b == "COM": e("eor #$FF")
        elif b == "NEG":
            if e.c: e("eor #$FF", "sec", "adc #0"); e.note("carry of NEG")
            else: e("eor #$FF", "inc a")
        elif b == "ASR": e("cmp #$80", "ror a")
        else: e(RM[b] + " a")
    else:
        if b == "CLR": e("stz rB"); e("ldx #0" if e.nz else "")
        elif b == "TST": e("ldx rB" if e.nz else "")
        elif b in ("COM", "NEG"):
            e("tax" if e.A else "", "lda rB", "eor #$FF", "inc a" if b == "NEG" else "", "sta rB", "sax" if e.A else "")
            if b == "NEG" and e.c: e.note("carry of NEG")
        elif b == "ASR": e("tax", "lda rB", "asl a", "txa", "ror rB")
        else: e(RM[b] + " rB")
    if e.c:
        if b == "CLR": e("clc")
        elif b == "COM": e("sec")


def memop(e, b):
    o = e.i.op; e.prep()
    if o.kind == "abs" and b in ("CLR", "INC", "DEC", "TST", "LSL", "LSR", "ROR", "ROL"):
        ea = e.now(); e({"CLR": "stz", "TST": "ldx"}.get(b) or RM[b], ) if False else e(({"CLR": "stz", "TST": "ldx"}.get(b) or RM.get(b)) + " " + ea)
        if b == "CLR": e("ldx #0" if e.nz else "", "clc" if e.c else "")
        return
    if e.smode() and b in RM: return e(f"{RM[b]} {e.at()}")
    if e.smode() and b == "CLR": e(f"stz {e.at()}", "clx" if False else "", "ldx #0" if e.nz else "", "clc" if e.c else ""); return
    a, z = e.sv() if e.A else ("", ""); ea = e.now(); e(a)
    if o.kind == "abs": ea = o.expr
    if b == "CLR": e("lda #0" if e.nz else "cla", f"sta {ea}", "clc" if e.c else "")
    elif b == "TST": e(f"lda {ea}")
    elif b == "NEG": e("lda #0", "sec", f"sbc {ea}", f"sta {ea}")
    elif b == "COM": e(f"lda {ea}", "eor #$FF", f"sta {ea}", "sec" if e.c else "")
    else:
        if b in ("ROR", "ROL") and e.far: e.note("carry lost in address")
        e(f"lda {ea}", *(["cmp #$80", "ror a"] if b == "ASR" else [RM[b] + " a"]), f"sta {ea}")
    if e.fin() and e.nz: e.fnote("flags after post increment") if b != "CLR" else e("ldx #0")
    e(z)


def dflags(e):
    f = e.live & {"N", "Z"}
    if f == {"Z"}: e("tax", "ora rB", "sax")
    elif f == {"N"}: e("tax")
    elif f: l = e.L(); e("tax", f"bne {l}", "ldx rB", f"beq {l}", "ldx #1", l + ":")


def dop(e, b):
    o = e.i.op; P = e.P; Bl = "B" in e.live; S = e.smode()
    if o.ind and o.kind == "abs":       # LDD [abs]
        return e(f"lda {o.expr}+1", "sta rP", f"lda {o.expr}", "sta rP+1", "ldy #1", "lda (rP),y", "sta rB", "lda (rP)") or dflags(e)
    if o.kind == "imm": lo, hi = imm(o), imm(o, True)
    nxt = P.next[e.k]; sg = P.I(nxt).mn if b == "CMP" and nxt in P.ix else ""
    if sg in ("BGE", "BLT", "BGT", "BLE"):
        if o.kind != "abs": e.note("signed compare")
        l = e.L(); z = any("Z" in P.I(t).live_in for t in P.I(nxt).succ)        # a second branch may ask for equality
        end = ("and #$80", "ora #1", "sax") if z else ("and #$80", "sax"); q = e.L(); g = e.L()
        if z: e(f"cmp {o.expr}", f"bne {g}", "ldx rB", f"cpx {o.expr}+1", f"beq {q}", g + ":")
        if sg in ("BGE", "BLT"): e("tax", "sec", "lda rB", f"sbc {o.expr}+1", "txa", f"sbc {o.expr}", f"bvc {l}", "eor #$80", l + ":", *end)
        else: e("sta rT", "tax", "sec", f"lda {o.expr}+1", "sbc rB", f"lda {o.expr}", "sbc rT", f"bvc {l}", "eor #$80", l + ":", *end)
        if z: e(q + ":")
        return
    e.prep()
    if b == "LD":
        if o.kind == "imm": e("stz rB" if lo == "#$00" else f"ldx {lo}", "" if lo == "#$00" else "stx rB") if Bl or e.nz else None; e(f"lda {hi}")
        elif o.kind == "abs": e(f"ldx {e.at(1)}", "stx rB", f"lda {e.at(0)}")
        elif S: e(f"ldy {e.at(1)}", "sty rB", f"lda {e.at(0)}")
        else:
            if o.acc: e(f"lda {e.at(0)}", "tax", f"lda {e.at(1)}", "sta rB", "txa")
            else: e(f"lda {e.at(1)}", "sta rB", f"lda {e.at(0)}")
    elif b == "ST":
        if o.kind == "abs": e(f"sta {e.at(0)}", "ldx rB", f"stx {e.at(1)}")
        elif S: e(f"sta {e.at(0)}", "ldy rB", "say", f"sta {e.at(1)}", "say")
        else: e(f"sta {e.at(0)}"); ea = e.at(1); k = e.A or e.nz; e("tax" if k else "", "lda rB", f"sta {ea}", "sax" if k else "")
    elif b in ("ADD", "SUB"):
        m, c = ("adc", "clc") if b == "ADD" else ("sbc", "sec"); sv, rs = ("tay", "tya") if S else ("tax", "txa")
        need = Bl or "Z" in e.live
        if o.kind != "imm": lo = e.at(1)
        e(sv, c, "lda rB", f"{m} {lo}", "sta rB" if need else "", rs)
        if o.kind != "imm": hi = e.at(0)
        e(f"{m} {hi}")
    elif e.next_is("BMI", "BPL"):          # sign of the 16 bit difference
        if S or "Z" in e.live and False: e.note("sign of a stack compare")
        if o.kind != "imm": lo = e.at(1)
        e("tax", "sec", "lda rB", f"sbc {lo}", "txa")
        if o.kind != "imm": hi = e.at(0)
        e(f"sbc {hi}", "sax")
    else:
        l = e.L()
        if o.kind != "imm": hi = e.at(0)
        e(f"cmp {hi}", f"bne {l}")
        if o.kind == "imm": e("ldx rB", f"cpx {lo}", l + ":")
        elif o.kind == "abs": e("ldx rB", f"cpx {e.at(1)}", l + ":")
        else: ea = e.at(1); e("tay" if S else "tax", "lda rB", f"cmp {ea}", "say" if S else "sax", l + ":")
    e.fin()
    if e.nz and b != "CMP": dflags(e)


def word(e, b, r):
    o = e.i.op; z = "r" + r; S = e.smode()
    if o.ind:       # LDY [abs]
        return e("tax", f"lda {o.expr}+1", "sta rP", f"lda {o.expr}", "sta rP+1", f"lda (rP)", f"sta {z}+1", "ldy #1", "lda (rP),y", f"sta {z}", "txa")
    if b == "LD":
        if o.kind == "imm":
            if r not in e.live and not e.nz: return
            lo, hi = imm(o), imm(o, True)
            if e.nz: e.fnote("flags of a pointer load")
            for v, t in ((lo, z), (hi, z + "+1")): e(f"stz {t}") if v == "#$00" else e(f"ldx {v}", f"stx {t}")
            return
        e.prep(); a, x = e.sv() if e.A else ("", "")
        if o.kind == "abs": e(f"ldx {e.at(1)}", f"stx {z}", f"ldx {e.at(0)}", f"stx {z}+1")
        elif S: e(f"ldy {e.at(1)}", f"sty {z}", f"ldy {e.at(0)}", f"sty {z}+1")
        else:
            same = o.reg == r and not e.far
            if o.post and not same: pass
            f = e.at(0); e(a, f"lda {f}", f"sta {'rT' if same else z + '+1'}"); e(f"lda {e.at(1)}", f"sta {z}")
            if same: e("lda rT", f"sta {z}+1")
            e(x)
            if o.post and not same: e.fin()
        if e.nz: e(*(("tay", f"lda {z}", f"ora {z}+1", "say"))) if e.live & {"N", "Z"} == {"Z"} else e.fnote("flags of a pointer load")
    elif b == "ST":
        e.prep()
        if o.kind == "abs": e(f"ldx {z}", f"stx {e.at(1)}", f"ldx {z}+1", f"stx {e.at(0)}")
        elif S: a, x = ("tay", "tya") if e.A else ("", ""); e(a, f"lda {z}", f"sta {e.at(1)}", f"lda {z}+1", f"sta {e.at(0)}", x)
        else: ea = e.at(0); e("tax" if e.A else "", f"lda {z}+1", f"sta {ea}", f"lda {z}"); ea = e.at(1); e(f"sta {ea}", "txa" if e.A else ""); e.fin()
        if e.nz: e.fnote("flags of a pointer store")
    else:
        l = e.L()
        if o.kind == "imm": e(f"ldx {z}+1", f"cpx {imm(o, True)}", f"bne {l}", f"ldx {z}", f"cpx {imm(o)}", l + ":")
        elif o.kind == "abs": e(f"ldx {z}+1", f"cpx {e.at(0)}", f"bne {l}", f"ldx {z}", f"cpx {e.at(1)}", l + ":")
        else: e.prep(); a, x = e.sv(); ea = e.at(0); e(a, f"lda {z}+1", f"cmp {ea}", f"bne {l}", f"lda {z}"); ea = e.at(1); e(f"cmp {ea}", l + ":", x)


def lea(e, r):
    i, o, P = e.i, e.i.op, e.P; z = "r" + r
    if r == "S":
        n = -o.off
        if o.off < 0:
            if n <= 6: return e(*["phx"] * n)
            w = ("php", "sty rT") if False else ()
            return e("tay", "tsx", "txa", "sec", f"sbc #{n}", "tax", "txs", "tya")
        lay = i.lay; n = sum(not P.dropped_slot(x) for x in lay[:o.off])
        if not n: return
        f = e.nz or e.c and n > 5
        if f: e("php", "ply", "sty rT")
        if n <= 5: e(*["plx"] * n)
        else: e("tay", "tsx", "txa", "clc", f"adc #{n}", "tax", "txs", "tya")
        if f: e("ldy rT", "phy", "plp")
        return
    if o.ind:       # LEAY [A,Y] [D,Y] [A,U]
        q = "r" + o.reg
        if o.acc == "A": e("tay", "tax")
        else: e("tax", "clc", "lda rB", f"adc {q}", "sta rP", "txa", f"adc {q}+1", "sta rP+1"); q = "rP"; e("cly")
        return e(f"lda ({q}),y", "sta rT", "iny", f"lda ({q}),y", f"sta {z}", "lda rT", f"sta {z}+1", "txa")
    q = "r" + o.reg
    if o.acc in ("A", "B"):
        l = e.L(); e("sta rT" if e.A else "", "lda rB" if o.acc == "B" else "", "clx", "cmp #0" if False else "tay", f"bpl {l}", "dex", l + ":", "clc", f"adc {q}", f"sta {z}", "txa", f"adc {q}+1", f"sta {z}+1", "lda rT" if e.A else "")
    elif o.acc == "D": e("tax" if e.A else "tax", "clc", "lda rB", f"adc {q}", f"sta {z}", "txa", f"adc {q}+1", f"sta {z}+1", "txa" if e.A else "")
    elif o.reg == r: e.bump(r, o.off) if o.off else None
    elif o.off == 0: e(f"ldx {q}", f"stx {z}", f"ldx {q}+1", f"stx {z}+1")
    else: e("tax" if e.A else "", "clc", f"lda {q}", f"adc #<({o.off})", f"sta {z}", f"lda {q}+1", f"adc #>({o.off})", f"sta {z}+1", "txa" if e.A else "")
    if "Z" in e.live and r in "XY": e("tay", f"lda {z}", f"ora {z}+1", "say")


def tfr(e, a, b):
    if b in ("DP",) or a == "DP": return
    if (a, b) == ("A", "B"): e("sta rB")
    elif (a, b) == ("B", "A"): e("lda rB")
    elif a == "D": e("ldx rB", f"stx r{b}", f"sta r{b}+1")
    elif b == "D": e(f"ldx r{a}", "stx rB", f"lda r{a}+1")
    elif a == "S": e("tsx", "inx" if not e.adj else "", f"stx r{b}", "ldx #$21", f"stx r{b}+1")
    else: e(f"ldx r{a}", f"stx r{b}", f"ldx r{a}+1", f"stx r{b}+1")


def pushpull(e):
    P, i = e.P, e.i; rs = [r for r in ORDER if r in i.regs and r != "PC" and (i.k, r) not in P.drop]
    if i.mn == "PSHS":
        cc = "CC" in rs
        if cc and i.pol == "i" and "C" in e.live | {"C"}: e("rol a", "eor #1", "ror a") if not i.live_in & {"N", "Z"} else e.normalise()
        f = (e.nz or e.c and False or cc) and any(r not in ("A", "CC") for r in rs)
        if f: e("php", "ply", "sty rT")
        for r in rs:
            if r == "A": e("pha")
            elif r == "B": e("ldx rB", "phx")
            elif r == "CC": e("ldy rT", "phy") if f else e("php")
            elif r == "DP": e("phx")
            else: e(f"ldx r{r}", "phx", f"ldx r{r}+1", "phx")
        if e.nz and f: e("ldy rT", "phy", "plp")
        return
    pc = "PC" in i.regs; cc = "CC" in rs; rs = [r for r in reversed(rs) if r != "CC"]
    f = e.nz and rs
    if cc and rs: e("ply", "sty rT")
    elif cc: e("plp")
    elif f: e("php", "ply", "sty rT")
    for r in rs:
        if r == "A": e("pla")
        elif r == "B": e("plx", "stx rB")
        elif r == "DP": e("plx")
        else: e("plx", f"stx r{r}+1", "plx", f"stx r{r}")
    if rs and (cc or f): e("ldy rT", "phy", "plp")
    if pc:
        if not cc and e.c and i.pol == "i": e.normalise()
        e("rts")


def pushu(e):
    i = e.i
    if i.mn == "PSHU":
        n = sum(SIZE[r] for r in i.regs); e.bump("U", -n); k = n
        if e.A or "A" in i.regs: e("sta rT")
        off = {}; k = 0
        for r in reversed(ORDER):
            if r in i.regs: off[r] = k; k += SIZE[r]
        for r, k in off.items():
            for j, src in enumerate({"A": ["rT"], "B": ["rB"]}.get(r, [f"r{r}+1", f"r{r}"])): e(f"ldy #{k + j}", f"lda {src}", "sta (rU),y")
        if e.A: e("lda rT")
    else:
        k = 0
        if e.A and "A" not in i.regs: e("sta rT")
        for r in reversed(ORDER):
            if r in i.regs:
                for dst in {"A": ["rT"], "B": ["rB"]}.get(r, [f"r{r}+1", f"r{r}"]): e(f"ldy #{k}", "lda (rU),y", f"sta {dst}"); k += 1
        e("lda rT"); e.bump("U", k)
