#!/usr/bin/env python3
"""Translate the 6809 source in src/ to HuC6280 assembly (ca65) in pce/gen/.

Model: 6809 A = CPU A; B, X, Y, U = zero page (X, Y, U are stored little endian, minus BIAS, so that every 8 bit offset
from -BIAS on can be reached with (zp),y); S = hardware stack. The CPU registers X and Y are scratch inside one
translated instruction. RAM keeps its arcade addresses and byte order (words are big endian).
A liveness analysis over the whole program tells which registers and flags are still needed, so side effects nobody
looks at cost nothing. The 65xx borrow is the inverse of the 6809 one: a second analysis follows the carry polarity.
"""
import collections, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.environ.get("PCE_SRC", os.path.join(ROOT, "src")); GEN = os.environ.get("PCE_GEN", os.path.join(ROOT, "pce/gen"))
BIAS = 0x50
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import port_config as cfg  # noqa: E402

CODE = ["boot_main", "irq_coins", "attract", "task_anim", "game_flow", "screen_tasks", "player", "sprites_timers", "enemies",
        "boss", "doors_hud", "boss_intro", "stage_hazards", "sound_command", "sound"]
DATA = ["data_tables", "data_stage_maps", "data_actors", "data_sound", "data_misc"]


class Ins:
    __slots__ = "op arg addr labels file succ live_out live_in pol out native note snd".split()

    def __init__(s, op, arg, addr, labels, file):
        s.op, s.arg, s.addr, s.labels, s.file = op, arg, addr, labels, file
        s.succ, s.live_in, s.live_out, s.pol, s.out, s.note = [], set(), set(), None, [], ""
        s.snd = False


def parse(name):
    """yields (labels, op, operand, address)"""
    pend, last = [], 0
    for l in open(f"{SRC}/{name}.asm"):
        l = re.sub(r"\s*; FIX \w+$", "", l.rstrip("\n"))
        if l.startswith("*") or not l.strip():
            continue
        m = re.match(r"(\w+)?\s*(.*?)\s*(?:; ([0-9A-F]{4})\b.*)?$", l)
        if m[1]:
            pend.append(m[1])
        if not m[2]:
            continue
        if m[2].startswith("FCC"):
            q = l[l.index("FCC"):]; q = q[3:].strip(); d = q[0]; op, arg = "FCC", q[1:q.index(d, 1)]
            a = (re.search(r"; ([0-9A-F]{4})\b", l) or [0, None])[1]
        else:
            p = m[2].split(None, 1); op, arg, a = p[0], (p[1] if len(p) > 1 else ""), m[3]
            if op in ("FCB", "FDB", "FILL"): arg = arg.strip()
        last = int(a, 16) if a else last + 1          # lines of a bug fix carry no address: number them after the previous one
        yield pend, op, arg, last
        pend = []


equ = {}
for l in open(f"{SRC}/ram.inc"):
    m = re.match(r"(\w+)\s+EQU\s+\$([0-9A-F]+)", l)
    if m: equ[m[1]] = int(m[2], 16)

prog, label = [], {}
for f in CODE:
    for labs, op, arg, addr in parse(f):
        if op in ("FCB", "FDB", "FCC", "FILL"):
            cfg.code_data.setdefault(f, []).append((labs, op, arg, addr)); continue
        i = Ins(op, arg, addr, labs, f); i.snd = 0xA6D0 <= addr < 0xAE60 or f == "sound_command" and addr < 0xAE60      # $A6D0 lies in boss_intro.asm
        prog.append(i)
by_addr = {i.addr: i for i in prog}
for i in prog:
    for l in i.labels: label[l] = i
data, table = {}, {}
for f in DATA:
    cur = None
    for labs, op, arg, addr in parse(f):
        data.setdefault(f, []).append((labs, op, arg, addr))
        for l in labs: cur = l; table[l] = []
        if op == "FDB" and cur: table[cur] += re.split(r"\s*,\s*", arg)
for f, rows in cfg.code_data.items():
    cur = None
    for labs, op, arg, addr in rows:
        for l in labs: cur = l; table[l] = []
        if op == "FDB" and cur: table[cur] += re.split(r"\s*,\s*", arg)

# ---- native replacements: code between two addresses is dropped; the label is provided by hand written assembly
native = {}
for name, (lo, hi) in cfg.native.items():
    for i in prog:
        if lo <= i.addr < hi: i.native = name
def is_native(i): return getattr(i, "native", None)

# ---- control flow
BR = {"BEQ", "BNE", "BCS", "BCC", "BHI", "BLS", "BPL", "BMI"}
def norm(op): return op[1:] if op.startswith("LB") else op
code_targets_all = {t for v in table.values() for t in v if t in label}

def indirect_targets(idx):
    reg = prog[idx].arg.strip("[]").split(",")[1]
    for k in range(idx - 1, max(idx - 14, 0), -1):
        m = re.match(r"#(\w+)$", prog[k].arg)
        if prog[k].op == "LD" + reg and m and m[1] in table:
            return [t for t in table[m[1]] if t in label]
    note("indirect jump without table", prog[idx]); return sorted(code_targets_all)

warnings = collections.Counter()
def note(msg, i): warnings[msg] += 1; report.append(f"{msg}: {i.addr:04X} {i.op} {i.arg}")
report = []
for i in prog:
    if i.addr in cfg.extra_labels: i.labels.append(cfg.extra_labels[i.addr])
index = {id(i): k for k, i in enumerate(prog)}
calls = []          # (call instruction index, callee instruction)
flow = [[] for _ in prog]
rets = set()
callext = {}
for k, i in enumerate(prog):
    if is_native(i): continue
    op = norm(i.op); nxt = [k + 1] if k + 1 < len(prog) and not is_native(prog[k + 1]) else []
    def to(name):
        t = label.get(name)
        if t is None: note("unknown target", i); return None
        return None if is_native(t) else index[id(t)]
    if op in BR: flow[k] = nxt + [x for x in [to(i.arg)] if x is not None]
    elif op in ("BRA", "JMP") and not i.arg.startswith("["):
        x = to(i.arg); flow[k] = [x] if x is not None else []; callext[k] = x is None
    elif op == "JMP":
        flow[k] = [index[id(label[t])] for t in indirect_targets(k) if not is_native(label[t])]
        callext[k] = len(flow[k]) == 0
    elif op in ("JSR", "BSR"):
        ts = [i.arg] if not i.arg.startswith("[") else indirect_targets(k)
        cs = [to(t) for t in ts]
        calls.append((k, [c for c in cs if c is not None])); flow[k] = nxt
        if None in cs or not cs: callext[k] = True
    elif op == "RTS" or (op == "PULS" and "PC" in i.arg): rets.add(k)
    elif op == "RTI": pass
    else: flow[k] = nxt

def reach(entry, memo={}):
    if entry in memo: return memo[entry]
    seen, st = {entry}, [entry]
    while st:
        for n in flow[st.pop()]:
            if n not in seen: seen.add(n); st.append(n)
    memo[entry] = seen & rets
    return memo[entry]
succ = [list(f) for f in flow]
callk = {k for k, _ in calls}
for k, cs in calls:
    after = flow[k]
    if cs: succ[k] = list(cs) + (after if callext.get(k) else [])
    for c in cs:
        for r in reach(c): succ[r] += after
native_entry = {t for i in prog if is_native(i) for t in i.labels}

# ---- operands
class Opnd: pass
def operand(i):
    a, o = i.arg, Opnd(); o.kind = None; o.post = o.pre = o.off = 0; o.acc = o.reg = None; o.far = False; o.ind = False
    if a.startswith("#"): o.kind, o.expr = "imm", cv(a[1:]); return o
    m = re.match(r"\[(.*)\]$", a)
    if m: o.ind = True; a = m[1]
    else: o.ind = False
    if "," in a and not i.op.startswith(("PSH", "PUL", "TFR")):
        off, r = a.split(",", 1); o.reg = r.strip("+-"); o.kind = "idx"; o.post = r.count("+"); o.pre = r.count("-"); o.off, o.acc = 0, None
        off = off.lstrip("<>")
        if off in ("A", "B", "D"): o.acc = off
        elif off: o.off = num(off)
        return o
    if a: o.kind, o.expr = "abs", cv(a.lstrip("<>"))
    return o
def num(s):
    neg = s.startswith("-"); s = s.lstrip("-"); v = int(s[1:], 16) if s[0] == "$" else int(s)
    return -v if neg else v
def cv(e): return e          # ca65 uses the same $hex notation

# ---- uses and definitions, for liveness. Flags N Z C
RW8 = {"ADD", "SUB", "CMP", "AND", "OR", "EOR", "BIT", "LD", "ST", "ADC", "SBC"}
ALL = set("ABXYU")
def usedef(k):
    i = prog[k]; op = norm(i.op); u, d = set(), set(); o = operand(i)
    if o.kind == "idx":
        if o.reg in "XYU": u.add(o.reg)
        if o.acc: u |= {"A", "B"} if o.acc == "D" else {o.acc}
        if (o.post or o.pre) and o.reg in "XYU": d.add(o.reg)
    if callext.get(k): u |= ALL | {"C"} if op in ("JMP", "BRA") else ALL
    if op in BR: u |= {"BEQ": {"Z"}, "BNE": {"Z"}, "BCS": {"C"}, "BCC": {"C"}, "BHI": {"C", "Z"}, "BLS": {"C", "Z"}, "BPL": {"N"}, "BMI": {"N"}}[op]
    elif op in ("BRA", "JMP", "JSR", "BSR", "RTS", "NOP"): pass
    elif op == "ORCC": d.add("C")
    elif op == "MUL": u |= {"A", "B"}; d |= {"A", "B", "Z", "C"}
    elif op == "ABX": u |= {"X", "B"}; d.add("X")
    elif op == "DAA": u |= {"A", "C"}; d |= {"A", "N", "Z", "C"}
    elif op.startswith("LEA"): d.add(op[3]) if op[3] != "S" else None
    elif op == "TFR":
        s, t = i.arg.split(","); u |= {"A", "B"} if s == "D" else {s}; d |= {"A", "B"} if t == "D" else {t}
    elif op in ("PSHS", "PSHU"): u |= set(i.arg.replace(",", ""))
    elif op in ("PULS", "PULU"): d |= set(i.arg.replace("PC", "").replace(",", ""))
    elif op[-1] in "AB" and op[:-1] in ("CLR", "INC", "DEC", "TST", "COM", "NEG", "LSL", "ASL", "LSR", "ROR", "ROL", "ASR"):
        r, b = op[-1], op[:-1]; d |= {r, "N", "Z"} if b != "TST" else {"N", "Z"}
        if b != "CLR": u.add(r)
        if b in ("ROR", "ROL"): u.add("C")
        if b not in ("INC", "DEC", "TST"): d.add("C")
    elif op in ("CLR", "INC", "DEC", "TST", "COM", "NEG", "LSL", "LSR", "ROR", "ROL"):
        d |= {"N", "Z"}
        if op in ("ROR", "ROL"): u.add("C")
        if op not in ("INC", "DEC", "TST"): d.add("C")
    else:
        m = re.match(r"(LD|ST|ADD|SUB|CMP|AND|OR|EOR|BIT|ADC|SBC)([ABDXYUS])$", op)
        if not m: note("no use/def", i); return u, d
        b, r = m[1], m[2]; R = {"A", "B"} if r == "D" else {r}
        if b != "LD": u |= R
        if b in ("ADC", "SBC"): u.add("C")
        if b not in ("ST", "CMP", "BIT"): d |= R
        d |= {"N", "Z"}
        if b in ("ADD", "SUB", "CMP", "ADC", "SBC"): d.add("C")
    return u, d
ud = [usedef(k) if not is_native(prog[k]) else (set(), set()) for k in range(len(prog))]
live_in = [set() for _ in prog]; live_out = [set() for _ in prog]
pred = collections.defaultdict(list)
for k, s in enumerate(succ):
    for n in s: pred[n].append(k)
work = collections.deque(range(len(prog) - 1, -1, -1)); inq = set(work)
while work:
    k = work.popleft(); inq.discard(k)
    if is_native(prog[k]): continue
    out = set()
    for n in succ[k]: out |= live_in[n]
    u, d = ud[k]; live_out[k] = out
    if k in callk and callext.get(k): out = out - set("NZC") if False else out
    new = u | (out - d if k not in callk else out)
    if new != live_in[k]:
        live_in[k] = new
        for p in pred[k]:
            if p not in inq: work.append(p); inq.add(p)

# ---- carry polarity: 'n' as on the 6809, 'i' inverted (after a 65xx compare or subtract)
def cdef(k):
    i = prog[k]; op = norm(i.op)
    if k in callk or "C" not in ud[k][1]: return None
    return "i" if re.match(r"(SUB|CMP|SBC)[ABDXYU]$", op) else "n"
pol = [set() for _ in prog]          # on entry
work = collections.deque(range(len(prog)))
while work:
    k = work.popleft()
    if is_native(prog[k]): continue
    c = cdef(k); out = {c} if c else pol[k]
    if callext.get(k) and k in callk: out = out | {"n"} if not succ[k][:-1] else out | {"n"}
    for n in succ[k]:
        if k in rets: out2 = {"n"} if out else set()   # returns are normalised
        else: out2 = out
        if not out2 <= pol[n]: pol[n] |= out2; work.append(n)

# ---- emission
lab = 0
class Em:
    def __init__(s, k): s.k, s.i, s.o, s.live = k, prog[k], [], live_out[k]; s.p = "s" if s.i.snd else "r"
    def __call__(s, *a): s.o += a
    def z(s, n): return s.p + n
    def L(s):
        global lab; lab += 1; return f"@{lab}" if False else f"L{lab}_"
    def alive(s, r): return r in s.live
    def flags(s): return bool(s.live & {"N", "Z"})

def at(o, e, k=0):
    """address text for byte k of a memory operand; indexed ones need Y, see sety"""
    if o.kind == "imm": return None
    if o.kind == "abs": return f"{o.expr}+{k}" if k else o.expr
    return f"({e.z('R' + o.reg)}),y" if not o.far else f"({e.z('P')}),y"
def prep(o, e, first=0, size=1):
    """make the operand addressable; may destroy CPU X, never A"""
    if o.kind != "idx": return
    o.far = False
    if o.reg == "S": note("S operand", e.i); return
    if o.pre: bump(o.reg, -o.pre, e)
    if o.acc:
        if o.acc == "A": e("sax" if False else "tax", "clc", f"adc #{BIAS + first}", "tay", "txa")
        elif o.acc == "B": e("tax", f"lda {e.z('B')}", "clc", f"adc #{BIAS + first}", "tay", "txa")
        else: note("D offset", e.i)
        return
    y = o.off + BIAS
    if y < 0 or y + size - 1 > 255:
        e("tax", "clc", f"lda {e.z('R' + o.reg)}", f"adc #<({o.off}+{BIAS})", f"sta {e.z('P')}", f"lda {e.z('R' + o.reg)}+1",
          f"adc #>({o.off}+{BIAS})", f"sta {e.z('P')}+1", "txa"); o.far = True; o.y = 0
        if e.live & {"C"} and "C" not in ud[e.k][1]: note("C lost, far offset", e.i)
    else: o.y = y
    e(f"ldy #{o.y + first}")
def bump(r, n, e):
    z = e.z("R" + r)
    if n == 1:
        l = e.L(); e(f"inc {z}", f"bne {l}", f"inc {z}+1", l + ":")
    elif n == -1:
        l = e.L(); e(f"ldx {z}", f"bne {l}", f"dec {z}+1", l + ":", f"dec {z}")
    else:
        l = e.L()
        if e.live & {"C"} and "C" not in ud[e.k][1]: note("C lost, bump", e.i)
        if 0 < n < 256: e("tax", "clc", f"lda {z}", f"adc #{n}", f"sta {z}", f"bcc {l}", f"inc {z}+1", l + ":", "txa")
        elif -256 < n < 0: e("tax", "sec", f"lda {z}", f"sbc #{-n}", f"sta {z}", f"bcs {l}", f"dec {z}+1", l + ":", "txa")
        else: e("tax", "clc", f"lda {z}", f"adc #<({n})", f"sta {z}", f"lda {z}+1", f"adc #>({n})", f"sta {z}+1", "txa")
def post(o, e):
    if o.kind == "idx" and o.post: bump(o.reg, o.post, e); return True
    return False
def save(e, a_needed=True): return "tax" if a_needed else None

def in_vram(i): return any(lo <= i.addr < hi for lo, hi in cfg.vram_code)

def emit(k):
    e = Em(k); i = e.i; op = norm(i.op); live = e.live; o = operand(i); B = e.z("B")
    A, Bl = "A" in live, "B" in live
    if op == "ORCC": return ["sec"]
    if o.ind and op not in ("JSR", "JMP"):
        if op not in ("LDA", "LDD") or o.acc or o.post or o.pre: note("indirect operand", i)
        P, R_ = e.z("P"), e.z("R" + o.reg)
        return [f"ldy #{o.off + BIAS + 1}", f"lda ({R_}),y", f"sta {P}", "dey", f"lda ({R_}),y", f"sta {P}+1"] + ([f"ldy #1", f"lda ({P}),y", f"sta {B}"] if op == "LDD" else []) + [f"lda ({P})"]
    if op == "STA" and o.kind == "abs" and o.expr in cfg.call_store:
        if live & {"C", "N", "Z"}: note("flags after sound store", i)
        return [f"jsr {cfg.call_store[o.expr]}"]
    if op in ("LDA", "LDB", "STA", "STB", "LDD", "STD", "CLR") and o.kind == "abs" and o.expr in cfg.io:
        r = cfg.io[o.expr]
        if r is None: return e.o or [""]
        o.expr = r
    if o.kind == "idx" and o.reg == "S": return stack_op(e, op, o)
    vr = in_vram(i) and op in ("STA", "STB", "STD", "CLR", "STY") and ((o.kind == "idx" and o.reg in cfg.vram_regs(i.addr)) or (o.kind == "abs" and o.expr in ("cram_39C3",)))
    if vr or (o.kind == "abs" and o.expr == "cram_39C3"): return vram_store(e, op, o)
    if op in BR: return branch(e, op, i.arg)
    if op in ("BRA", "JMP") and not i.arg.startswith("["): e(f"jmp {tgt(e, i.arg)}"); return e.o
    if op in ("JSR", "BSR") and not i.arg.startswith("["): e(f"jsr {tgt(e, i.arg)}"); return e.o
    if op in ("JSR", "JMP"):
        acc = o.acc
        e(f"lda {B}" if acc == "B" else "", "clc", f"adc #{BIAS}", "tay", f"lda ({e.z('R' + o.reg)}),y", f"sta {e.z('J')}+1", "iny",
          f"lda ({e.z('R' + o.reg)}),y", f"sta {e.z('J')}")
        e(f"jmp ({e.z('J')}+$2000)" if op == "JMP" else f"jsr {e.z('call_J')}"); return e.o
    if op == "RTS":
        cret(e); e("rts"); return e.o
    if op == "NOP": return [""]
    if op == "MUL": e("jsr mul8" if not i.snd else ""); return e.o
    if op == "ABX": l = e.L(); e("tax", "clc", f"lda {e.z('RX')}", f"adc {B}", f"sta {e.z('RX')}", f"bcc {l}", f"inc {e.z('RX')}+1", l + ":", "txa"); return e.o
    if op == "DAA": return [""]
    if op in ("PSHS", "PULS"): return pushpull(e, op, i.arg)
    if op == "TFR": return tfr(e, i.arg)
    if op.startswith("LEA"): return lea(e, op[3], o)
    m = re.match(r"(LD|ST|CMP)([XYU])$", op)
    if m: return word(e, m[1], m[2], o)
    if op[-1] == "D" and op != "AND" and op[:-1] in ("LD", "ST", "ADD", "SUB", "CMP"): return dop(e, op[:-1], o)
    if op[:-1] in ("CLR", "INC", "DEC", "TST", "COM", "NEG", "LSL", "LSR", "ROR", "ROL") and op[-1] in "AB":
        b, r = op[:-1], op[-1]; f = e.flags()
        if r == "A":
            if b == "CLR": e("lda #0" if f else "cla")
            elif b == "TST": e("ora #0" if f else "")
            elif b == "COM": e("eor #$FF")
            elif b == "NEG": e("eor #$FF", "inc a")
            else: e({"INC": "inc a", "DEC": "dec a", "LSL": "asl a", "LSR": "lsr a", "ROR": "ror a", "ROL": "rol a"}[b])
        else:
            if b == "CLR": e(f"stz {B}"); e("ldx #0" if f else "")
            elif b == "TST": e(f"ldx {B}" if f else "")
            elif b in ("COM", "NEG"): e("tax", f"lda {B}", "eor #$FF", "inc a" if b == "NEG" else "", f"sta {B}", "sax")
            else: e({"INC": "inc", "DEC": "dec", "LSL": "asl", "LSR": "lsr", "ROR": "ror", "ROL": "rol"}[b] + " " + B)
        if "C" in live:
            if b == "CLR": e("clc")
            elif b == "COM": e("sec")
            elif b == "NEG": note("C after NEG", i)
        return e.o
    if op in ("CLR", "INC", "DEC", "TST", "NEG", "COM"):
        if o.kind == "abs":
            if op in ("NEG", "COM"): note("memory op", i)
            e({"CLR": "stz", "INC": "inc", "DEC": "dec", "TST": "ldx"}[op] + " " + o.expr)
            if op == "CLR": e("ldx #0" if e.flags() else "", "clc" if "C" in live else "")
            return e.o
        prep(o, e); ea = at(o, e)
        if A: e("tax")
        if op == "CLR": e("lda #0" if e.flags() else "cla", f"sta {ea}", "clc" if "C" in live else "")
        elif op == "TST": e(f"lda {ea}")
        elif op == "NEG": e("lda #0", "sec", f"sbc {ea}", f"sta {ea}")
        else: e(f"lda {ea}", "inc a" if op == "INC" else "dec a", f"sta {ea}")
        if A: e("sax")
        if post(o, e) and e.flags(): note("flags after post increment", i)
        return e.o
    m = re.match(r"(LD|ST|ADD|SUB|CMP|AND|OR|EOR|BIT|ADC|SBC)([AB])$", op)
    if not m: note("not translated", i); return [f".error \"{i.op} {i.arg}\""]
    b, r = m[1], m[2]
    daa = b in ("ADD", "ADC") and k + 1 < len(prog) and prog[k + 1].op == "DAA"
    if b in ("ADC",) and pol[k] != {"n"}: note("carry polarity " + "".join(sorted(pol[k])), i)
    prep(o, e)
    ea = o.expr if o.kind == "imm" else at(o, e)
    if o.kind == "imm": ea = f"#<({o.expr})"
    mn = {"LD": "lda", "ST": "sta", "ADD": "adc", "ADC": "adc", "SUB": "sbc", "SBC": "sbc", "CMP": "cmp", "AND": "and", "OR": "ora", "EOR": "eor", "BIT": "bit"}[b]
    pre = {"ADD": "clc", "SUB": "sec"}.get(b, "")
    if r == "A":
        if b == "BIT" and o.kind == "idx": e("tax", f"and {ea}", "sax")
        elif b == "BIT" and "N" in live: note("N after BIT", i); e(f"bit {ea}")
        else: e("sed" if daa else "", pre, f"{mn} {ea}", "cld" if daa else "")
        if post(o, e) and e.flags():
            if b in ("LD", "ST"): e("ora #0")
            else: note("flags after post increment", i)
        elif b == "ST" and e.flags(): e("ora #0")
    else:
        if b in ("LD", "ST", "CMP") and o.kind != "idx" and (b == "ST" or o.kind in ("imm", "abs")):
            if b == "LD":
                if o.kind == "imm" and re.match(r"\$?0+$", o.expr) and not e.flags(): e(f"stz {B}")
                else: e(f"ldx {ea}", f"stx {B}")
            elif b == "ST": e(f"ldx {B}", f"stx {ea}")
            else: e(f"ldx {B}", f"cpx {ea}")
        else:
            if A: e("tax")
            if b == "LD": e(f"lda {ea}", f"sta {B}")
            elif b == "ST": e(f"lda {B}", f"sta {ea}")
            elif b == "CMP": e(f"lda {B}", f"cmp {ea}")
            elif b == "BIT": e(f"lda {B}", f"and {ea}")
            else: e(f"lda {B}", pre, f"{mn} {ea}", f"sta {B}")
            if A: e("sax")
        if post(o, e) and e.flags():
            if b in ("LD", "ST"): e(f"ldx {B}")
            else: note("flags after post increment", i)
    return e.o

def tgt(e, name): return cfg.rename.get(name, name)
def cret(e):
    """returns hand over the carry with 6809 polarity"""
    if "C" in e.live and "i" in pol[e.k]:
        if "n" in pol[e.k]: note("mixed carry at return", e.i)
        e("rol a", "eor #1", "ror a")
        if e.flags(): note("flags and inverted carry at return", e.i)

def branch(e, op, t):
    p = pol[e.k]; t = tgt(e, t)
    if op in ("BCS", "BCC", "BHI", "BLS"):
        if len(p) != 1: note(f"branch on carry of polarity '{''.join(sorted(p))}'", e.i)
        inv = "i" in p
        if op in ("BCS", "BCC"): e(f"{'bcc' if (op == 'BCS') == inv else 'bcs'} {t}")
        elif inv:
            if op == "BHI": l = e.L(); e(f"beq {l}", f"bcs {t}", l + ":")
            else: e(f"bcc {t}", f"beq {t}")
        else:
            if op == "BHI": l = e.L(); e(f"beq {l}", f"bcc {t}", l + ":")
            else: e(f"bcs {t}", f"beq {t}")
    else: e({"BEQ": "beq", "BNE": "bne", "BPL": "bpl", "BMI": "bmi"}[op] + " " + t)
    return e.o

def dflags(e):
    """N and Z of D"""
    f = e.live & {"N", "Z"}
    if f == {"Z"}: e("tax", f"ora {e.z('B')}", "sax")
    elif f == {"N"}: e("ora #0")
    elif f: l = e.L(); e("ora #0", f"bne {l}", f"ldx {e.z('B')}", f"beq {l}", "ldx #1", l + ":")
def dop(e, b, o):
    B = e.z("B"); i = e.i; bump_after = False
    if o.kind == "imm": lo, hi = f"#<({o.expr})", f"#>({o.expr})"
    elif o.kind == "abs": lo, hi = at(o, e, 1), at(o, e, 0)
    if o.kind == "idx":
        prep(o, e, 0 if b == "ST" else 1, 2); lo = hi = at(o, e)
    A, Bl = "A" in e.live, "B" in e.live
    if b == "LD":
        if o.kind == "idx": e(f"lda {lo}", f"sta {B}", "dey", f"lda {hi}") if Bl or e.flags() else e("dey", f"lda {hi}")
        else:
            if o.kind == "imm" and re.match(r"\$\w\w00$", o.expr): e(f"stz {B}")
            else: e(f"ldx {lo}", f"stx {B}")
            e(f"lda {hi}")
    elif b == "ST":
        if o.kind == "idx": e(f"sta {hi}", "iny", "tax" if A or e.flags() else "", f"lda {B}", f"sta {lo}", "sax" if A or e.flags() else "")
        else: e(f"sta {hi}", f"ldx {B}", f"stx {lo}")
    elif b in ("ADD", "SUB"):
        mn, c = ("adc", "clc") if b == "ADD" else ("sbc", "sec")
        e("tax", c, f"lda {B}", f"{mn} {lo}", f"sta {B}" if Bl or e.live & {"Z"} else "", "txa", "dey" if o.kind == "idx" else "", f"{mn} {hi}")
    elif b == "CMP":
        l = e.L()
        if o.kind == "idx": e("dey", f"cmp {hi}", f"bne {l}", "iny", "tax", f"lda {B}", f"cmp {lo}", "sax", l + ":")
        else: e(f"cmp {hi}", f"bne {l}", f"ldx {B}", f"cpx {lo}", l + ":")
    if post(o, e) and o.post and "C" in e.live: note("C after post increment", i)
    if e.flags() and b != "CMP":
        if b in ("ADD", "SUB") and "C" in e.live and e.live & {"Z"}: pass
        dflags(e)
    return e.o

def word(e, b, r, o):
    z = e.z("R" + r); A = "A" in e.live
    if e.flags() and b != "CMP": note("flags of a pointer load", e.i)
    if b == "LD":
        if o.kind == "imm":
            e(f"ldx #<({o.expr}-{BIAS})", f"stx {z}", f"ldx #>({o.expr}-{BIAS})", f"stx {z}+1"); return e.o
        if "C" in e.live: note("C lost, pointer load", e.i)
        prep(o, e, 1, 2); same = o.kind == "idx" and o.reg == r
        lo, hi = at(o, e, 1), at(o, e, 0)
        if o.kind == "idx" and o.far: note("far word", e.i)
        if A: e("tax")
        e(f"lda {lo}", "sec", f"sbc #{BIAS}", f"sta {e.z('T') if same or o.post else z}", "dey" if o.kind == "idx" else "", f"lda {hi}", "sbc #0")
        if same: e(f"sta {z}+1", f"lda {e.z('T')}", f"sta {z}")
        elif o.post: e(f"sta {z}+1", f"lda {e.z('T')}", f"sta {z}")
        else: e(f"sta {z}+1")
        if A: e("sax")
        if o.kind == "idx" and o.post and not same: bump(o.reg, o.post, e)
    elif b == "ST":
        if "C" in e.live: note("C lost, pointer store", e.i)
        prep(o, e, 1, 2); lo, hi = at(o, e, 1), at(o, e, 0)
        if A: e("tax")
        e("clc", f"lda {z}", f"adc #{BIAS}", f"sta {lo}", "dey" if o.kind == "idx" else "", f"lda {z}+1", "adc #0", f"sta {hi}")
        if A: e("sax")
        post(o, e)
    else:
        l = e.L()
        if o.kind == "imm": e(f"ldx {z}+1", f"cpx #>({o.expr}-{BIAS})", f"bne {l}", f"ldx {z}", f"cpx #<({o.expr}-{BIAS})", l + ":")
        else:
            prep(o, e, 1, 2); lo, hi = at(o, e, 1), at(o, e, 0)
            if o.kind == "idx": note("indexed pointer compare", e.i)
            e("pha", "clc", f"lda {z}", f"adc #{BIAS}", f"sta {e.z('T')}", f"lda {z}+1", "adc #0", f"cmp {hi}", f"bne {l}", f"lda {e.z('T')}", f"cmp {lo}", l + ":")
            e("plx", "txa" if False else "", "")
            e.o[-3:] = ["php", "plx", "pla", "phx", "plp"]     # A back without touching the flags
    return e.o

def lea(e, r, o):
    if e.live & {"Z"} and "Z" in e.live and k_is_z(e): note("Z of LEA", e.i)
    z = e.z("R" + r); s = e.z("R" + o.reg)
    if "C" in e.live and not (o.reg == r and abs(o.off) == 1 and not o.acc): note("C lost, LEA", e.i)
    if o.acc in ("A", "B"):
        l = e.L(); keep = "A" in e.live
        if keep: e("pha")
        if o.acc == "B": e(f"lda {e.z('B')}")
        e("clx", "ora #0", f"bpl {l}", "dex", l + ":", "clc", f"adc {s}", f"sta {z}", "txa", f"adc {s}+1", f"sta {z}+1")
        if keep: e("pla")
    elif o.acc == "D":
        e("tax", "clc", f"lda {e.z('B')}", f"adc {s}", f"sta {z}", "txa", f"adc {s}+1", f"sta {z}+1")
        if "A" in e.live: e("txa")
    elif o.reg == r:
        if o.off: bump(r, o.off, e)
    elif o.off == 0: e(f"ldx {s}", f"stx {z}", f"ldx {s}+1", f"stx {z}+1")
    else: e("tax", "clc", f"lda {s}", f"adc #<({o.off})", f"sta {z}", f"lda {s}+1", f"adc #>({o.off})", f"sta {z}+1", "txa")
    return e.o
def k_is_z(e): return False

def tfr(e, a):
    s, t = a.split(","); B = e.z("B")
    if a == "A,B": e(f"sta {B}")
    elif a == "B,A": e(f"lda {B}")
    elif s == "D": z = e.z("R" + t); e("tax", "sec", f"lda {B}", f"sbc #{BIAS}", f"sta {z}", "txa", "sbc #0", f"sta {z}+1", "txa" if "A" in e.live else "")
    elif t == "D": z = e.z("R" + s); e("clc", f"lda {z}", f"adc #{BIAS}", f"sta {B}", f"lda {z}+1", "adc #0")
    else: note("TFR", e.i)
    if e.flags() or "C" in e.live: note("flags across TFR", e.i)
    return e.o

ORDER = ["PC", "U", "Y", "X", "DP", "B", "A", "CC"]
def pushpull(e, op, a):
    rs = [r for r in ORDER if r in a.split(",")]; pc = "PC" in rs; rs = [r for r in rs if r != "PC"]
    if op == "PSHS":
        for r in rs:
            if r == "A": e("pha")
            elif r == "B": e(f"ldx {e.z('B')}", "phx")
            else: e(f"ldx {e.z('R' + r)}", "phx", f"ldx {e.z('R' + r)}+1", "phx")
        if e.flags(): note("flags across PSHS", e.i)
    else:
        f = e.flags() or "C" in e.live and False
        if f: e("php", "pla", f"sta {e.z('T')}")
        for r in reversed(rs):
            if r == "A": e("pla")
            elif r == "B": e("plx", f"stx {e.z('B')}")
            else: e("plx", f"stx {e.z('R' + r)}+1", "plx", f"stx {e.z('R' + r)}")
        if f: e(f"ldx {e.z('T')}", "phx", "plp")
        if pc: cret(e); e("rts")
    return e.o

def stack_op(e, op, o):
    """single bytes on the hardware stack; everything more complicated is replaced by native code"""
    S = f"$2101+{o.off},x"
    if op == "LEAS": e(*["plx"] * o.off) if o.off > 0 else note("LEAS", e.i)
    elif op in ("DEC", "INC"): e("tsx", f"{op.lower()} {S}")
    elif op == "STB" and o.pre == 1: e(f"ldx {e.z('B')}", "phx")
    elif op == "CMPA" and o.post == 1: e("plx", f"stx {e.z('T')}", f"cmp {e.z('T')}")
    elif op == "LDA" and not o.post: e("tsx", f"lda {S}")
    elif op == "LDB" and not o.post: e("sta " + e.z("T"), "tsx", f"lda {S}", f"sta {e.z('B')}", "tax", f"lda {e.z('T')}", f"ldx {e.z('B')}")
    else: note("stack operand", e.i)
    return e.o

def vram_store(e, op, o):
    """stores into the tile map: helper routines keep the shadow and mark changed columns"""
    if e.live & {"C"}: note("C lost, video store", e.i)
    B = e.z("B"); far = False
    if o.kind == "abs":
        e(f"ldx #<({o.expr})", f"stx rP", f"ldx #>({o.expr})", "stx rP+1", "cly", "jsr vputP"); return e.o
    if o.pre: note("video store pre-decrement", e.i)
    y, page = o.off + BIAS, 0
    if o.acc: page = 0
    while y < 0: y += 0x100; page -= 1
    while y > 255: y -= 0x100; page += 1
    fn = {0: "vput", -4: "vput4", -5: "vput5", -6: "vput6"}.get(page)
    if fn is None: note(f"video store page {page}", e.i); fn = "vput"
    def one(val, yy):
        if o.acc == "A": e("tax", "clc", f"adc #{BIAS}", "tay", "txa")
        else: e(f"ldy #{yy}")
        if val == B: e("tax" if "A" in e.live or op == "STD" or True else "", f"lda {B}", f"phx", f"jsr {fn}{o.reg}", "plx", "sax")
        else: e(f"jsr {fn}{o.reg}")
    if op == "STA": one("A", y)
    elif op == "STB": one(B, y)
    elif op == "STD":
        one("A", y); one(B, y + 1)
        if y == 255: note("page end", e.i)
    elif op == "STY": e("jsr vputYX")
    else: note("video op", e.i)
    if o.post: bump(o.reg, o.post, e)
    if e.flags(): e("ora #0" if op == "STA" else f"ldx {B}")
    return e.o

def main():
    os.makedirs(GEN, exist_ok=True)
    long = set(open(GEN + "/long.txt").read().split()) if os.path.exists(GEN + "/long.txt") else set()
    code = {}; files = collections.defaultdict(list)
    for k, i in enumerate(prog):
        if is_native(i): continue
        out = files[cfg.segment(i)]
        for l in i.labels: out.append(f"{l}:")
        src = f"{i.op} {i.arg}"
        lines = [x for x in emit(k) if x]
        # fall through into native code or another segment
        if k + 1 < len(prog) and flow_falls(k) and (is_native(prog[k + 1]) or cfg.segment(prog[k + 1]) != cfg.segment(i)):
            lines.append(f"jmp {prog[k + 1].labels[0]}")
        out.append(f"        ; {i.addr:04X} {src}")
        if i.addr in cfg.inject: out.append("        " + cfg.inject[i.addr])
        for x in lines:
            if x.endswith(":"): out.append(x); continue
            m = re.match(r"(b(?:eq|ne|cc|cs|pl|mi)) (\w+)$", x)
            if m and m[2][0] != "L" or m and not m[2].endswith("_"):
                out.append(f"        {'j' if f'{i.addr:04X}' in long else 'b'}{m[1][1:]} {m[2]}")
            elif x.startswith("jmp ") and f"{i.addr:04X}" in short: out.append("        bra " + x[4:])
            else: out.append("        " + x)
    for s, out in files.items():
        open(f"{GEN}/{s}.inc", "w").write("\n".join(out) + "\n")
    # ---- data
    for rows in data.values():
        for n, (labs, op, arg, addr) in enumerate(rows):
            for l in labs:
                if l in cfg.text:
                    v, t = cfg.text[l]; rows[n] = (labs, op, v or arg, addr); rows[n + 1] = (rows[n + 1][0], "FCC", t, rows[n + 1][3])
    for f, rows in list(data.items()) + list(cfg.code_data.items()):
        for labs, op, arg, addr in rows:
            s = cfg.data_segment(f, addr)
            if s is None: continue
            out = files["D" + s]
            for l in labs: out.append(f"{l}:")
            if op == "FCB": out.append("        .byte " + arg)
            elif op == "FDB":
                out.append("        .dbyt " + ",".join(cfg.rename.get(x, x) for x in re.split(r"\s*,\s*", arg)))
            elif op == "FCC": out.append("        .byte " + ",".join(f"${ord(c):02X}" for c in arg))
    for s, out in files.items():
        if s[0] == "D": open(f"{GEN}/{s}.inc", "w").write("\n".join(out) + "\n")
    with open(GEN + "/ram.inc", "w") as f:
        for n, v in equ.items():
            if not n.startswith("IO_"): f.write(f"{n} = ${v:04X}\n")
    open(GEN + "/report.txt", "w").write("\n".join(report) + "\n")
    print("translated", sum(1 for i in prog if not is_native(i)), "instructions, notes:", dict(warnings))
def flow_falls(k): return norm(prog[k].op) not in ("BRA", "JMP", "RTS", "RTI") and not (prog[k].op == "PULS" and "PC" in prog[k].arg)
short = set(open(GEN + "/short.txt").read().split()) if os.path.exists(GEN + "/short.txt") else set()
main()
