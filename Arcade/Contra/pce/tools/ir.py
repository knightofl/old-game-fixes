"""6809 프로그램의 중간 표현과 변환에 필요한 분석: 스택 배치, 값 번호, 레지스터 수명, 캐리의 극성. (ddragon/pce의 변환기를 콘트라에 맞게 고침)"""
import collections, os, re, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, ROOT + "/tools")
import gen  # noqa: E402
F = gen.fmt
REGS = "ABXYU"
SIZE = {"A": 1, "B": 1, "DP": 1, "CC": 1, "X": 2, "Y": 2, "U": 2, "PC": 2}
ORDER = ["PC", "U", "Y", "X", "DP", "B", "A", "CC"]          # push order
BR = {"BEQ", "BNE", "BCS", "BCC", "BHI", "BLS", "BPL", "BMI", "BGE", "BLT", "BGT", "BLE"}
UN = ("CLR", "INC", "DEC", "TST", "COM", "NEG", "LSL", "ASL", "LSR", "ROR", "ROL", "ASR")


class Op:
    kind = None; expr = None; val = None; reg = None; off = 0; acc = None; pre = post = 0; ind = False; key = None; sym = None


class Ins:
    __slots__ = "k mn op regs succ calls ret ext live_in live_out pol lay noop_regs raw indirect norm".split()


class Prog:
    def __init__(s, cfg, cpu="main"):
        s.cfg = cfg; s.g = g = gen.Gen(cpu); s.notes = collections.Counter(); s.report = []
        s.native = {}
        for name, b, lo, hi in cfg.native:
            for k in g.ins:
                if k[0] == b and lo <= k[1] < hi: s.native[k] = name
        s.ks = [k for k in sorted(g.ins, key=gen.sk) if k not in s.native]; s.ix = {k: i for i, k in enumerate(s.ks)}
        cfg.jump_tables.update(cfg.setup(g, F)); s.tables()
        s.p = [s.ins(k) for k in s.ks]
        s.flow(); s.prune(); s.stack(); s.values()
        s.drop = set(); s.liveness(); s.drop_equal(); s.liveness(); s.drop_dead(); s.liveness(); s.polarity()

    def note(s, msg, k): s.notes[msg] += 1; s.report.append(f"{msg}: {F(k)} {' '.join(s.g.asm(k))}")

    def name(s, k):
        n = s.g.sym(k)
        return n

    # ---- jump tables
    def tables(s):
        s.jt = {}                                  # site -> (table key, [target keys])
        s.negsite = {}; on = False; s.neg = {}
        for l in open(ROOT + "/analysis/map/main.map"):
            if l.startswith("#"): on = "states -2 and -1" in l
            elif on and l.startswith("table"): s.neg[gen.key(l.split()[1])] = int(l.split()[2])
        for l in open(ROOT + "/analysis/map/main.flow_tables"):
            f = l.split(); t = gen.key(f[1]); site = gen.key(f[-1]); n = int(f[2])
            for c in (1, 2):                   # 음수 상태(-1 또는 -2, -1)의 항목이 표 앞에 있다
                if s.neg.get((t[0], t[1] - 2 * c)) == c: t = (t[0], t[1] - 2 * c); n += c; s.negsite[site] = c; break
            s.jt[site] = (t, [s.g.space(s.g.word((t[0], t[1] + 2 * i)), s.g.ptr.get((t[0], t[1] + 2 * i), (0, t[0]))[1]) for i in range(n)])
        for site, (t, tg) in s.jt.items():         # entries behind unused (zero) ones
            b, a0 = t; x = a0 + 2 * len(tg); add = []
            while s.g.has((b, x + 1)) and (b, x) not in s.g.name and (b, x) not in s.g.ins:
                w = s.g.word((b, x)); k = s.g.space(w, b)
                if w == 0: add.append(None)
                elif k in s.g.ins and w >= 0x4000: add.append(k)
                else: break
                x += 2
            while add and add[-1] is None: add.pop()
            if any(add): s.report.append(f"table {F(t)} longer: {len(tg)} + {[F(k) if k else 0 for k in add]}"); tg += add
        for site, (t, tg) in s.cfg.jump_tables.items():
            k = gen.key(site); s.jt[k] = (gen.key(t) if t else None, [gen.key(x) if x else None for x in tg])

    # ---- RAM 주소의 표기: 재배치한 이름, 또는 같은 덩어리 안의 이름 + 차이
    def ram(s, a):
        n = s.g.ram_sym(a); R = s.g.notes.ram; hw = gen.HW["main"]
        if a in R or a in hw: return R.get(a) or hw[a]
        c = s.cfg; best = max((x for x in R if x <= a and c.piece(x) == c.piece(a) and a - x < 0x100), default=None)
        return f"{R[best]}+${a - best:02X}" if best is not None else f"${c.reloc(a):04X}"
    def ishot(s, a): return 0xC00 <= a < 0x6000 or a == 0x7000 or a < 0x100

    # ---- instructions
    def ins(s, k):
        i = Ins(); g = s.g; b, text, *_ = g.ins[k]; mn, _, op = text.partition(" "); op = op.strip(); i.k = k; i.raw = text
        i.regs = None; i.op = o = Op(); i.indirect = False; i.norm = False
        if mn.startswith("LB") and mn[1:] in BR | {"BRA", "BSR", "BRN"}: mn = mn[1:]
        if mn == "BSR": mn = "JSR"
        if mn == "BRA": mn = "JMP"
        if mn == "ASLA": mn = "LSLA"
        if k in s.cfg.neutral: mn = "X" + mn       # push or pull in a loop: no part of the static stack layout
        i.mn = mn
        if not op: return i
        if mn.lstrip("X") in gen.NOVALUE: i.regs = [x for x in re.split(r"[ ,]+", op) if x and not (mn == 'PSHS' and x == 'PC')]; return i
        v = g.operand(k); atext = g.asm(k)[1]
        if v and v[0] in ("call", "jump"): o.kind = "code"; o.key = v[1]; return i
        if op.startswith("#"):
            o.kind = "imm"; o.val = int(op[1:], 16); o.expr = atext[1:]; o.key = v[1] if v and not atext.startswith("#$") else None
            if F(k) in s.cfg.PTRNUM or o.key and o.key[0] is None and 0x1000 <= o.val < 0x6000: o.expr = s.ram(o.val); o.key = o.key or (None, o.val); o.val = s.cfg.reloc(o.val)
            return i
        if op.startswith("["): o.ind = True; op = op.strip("[]"); atext = atext.strip("[]")
        if "," not in op:
            o.kind = "abs"; o.key = v[1]; o.val = v[1][1]; o.expr = atext.lstrip("<>")
            if o.key[0] is None and s.ishot(o.val): o.expr = s.ram(o.val)
            return i
        off, r = op.split(",", 1); o.kind = "idx"; o.reg = r.strip("+-"); o.post = r.count("+"); o.pre = r.count("-")
        if off in ("A", "B", "D"): o.acc = off
        elif off:
            o.off = int(off, 16)
            if o.off >= 0x8000: o.off -= 0x10000
            if v and v[0] == "idx": o.sym = atext.split(",")[0].lstrip("<>"); o.key = v[1]
        return i

    # ---- control flow
    def flow(s):
        s.callers = collections.defaultdict(list); s.next = {}
        order = {}
        for n, i in enumerate(s.p):
            k = i.k; nk = (k[0], k[1] + len(s.g.ins[k][0])); i.succ = []; i.calls = []; i.ret = False; i.ext = None
            nx = [nk] if nk in s.ix else []; s.next[k] = nk
            def tgt(t):
                if t in s.ix: return t
                if t in s.native or t in s.cfg_labels(): i.ext = t; return None
                s.note("target is not code", k); return None
            mn = i.mn
            if mn in BR: i.succ = nx + [t for t in [tgt(i.op.key)] if t]
            elif mn == "BRN": i.succ = nx
            elif mn in ("JMP", "JSR"):
                if i.op.kind == "code": ts = [tgt(i.op.key)]
                else:
                    i.indirect = True
                    if k not in s.jt: s.note("indirect jump without table", k); ts = []
                    else: ts = [tgt(t) for t in s.jt[k][1] if t]
                ts = [t for t in ts if t]
                if mn == "JMP": i.succ = ts
                else:
                    i.calls = ts; i.succ = nx if k not in s.cfg.noreturn else []
                    for t in ts: s.callers[t].append(k)
            elif mn in ("RTS", "RTI") or mn == "PULS" and "PC" in i.regs: i.ret = True
            else: i.succ = nx
            if not i.ret and mn not in ("JMP",) and not nx and k not in s.cfg.noreturn: s.note("runs into native code or data", k); i.ext = nk
        s.pred = collections.defaultdict(list)
        for i in s.p:
            for t in i.succ: s.pred[t].append(i.k)

    def cfg_labels(s): return ()

    def I(s, k): return s.p[s.ix[k]]

    def prune(s):
        """keep only what is reachable from the entries: call stubs that only native code used, dead routines"""
        st = [gen.key(x) for x in s.cfg.entries]; seen = set()
        for x in st:
            if x not in s.ix: sys.exit("entry missing " + F(x))
        while st:
            k = st.pop()
            if k in seen: continue
            seen.add(k); i = s.I(k); st += i.succ + i.calls
        s.dead = len(s.p) - len(seen); s.ks = [k for k in s.ks if k in seen]; s.ix = {k: n for n, k in enumerate(s.ks)}
        s.p = [i for i in s.p if i.k in seen]
        for t in list(s.pred): s.pred[t] = [k for k in s.pred[t] if k in seen]
        for t in list(s.callers): s.callers[t] = [k for k in s.callers[t] if k in seen]
        s.entry = set(k for k in s.callers if s.callers[k]) | {gen.key(x) for x in s.cfg.entries}
        # returns of each routine
        s.rets = {}
        for e in s.entry:
            sn, st = {e}, [e]
            while st:
                for t in s.I(st.pop()).succ:
                    if t not in sn: sn.add(t); st.append(t)
            s.rets[e] = [k for k in sn if s.I(k).ret]

    # ---- stack layout: slot = (key of the push, index, register or 'L')
    def stack(s):
        s.uf = {}
        def find(a):
            while s.uf.setdefault(a, a) != a: a = s.uf[a]
            return a
        s.find = find
        for i in s.p: i.lay = None
        s.touched = set(); s.popped = collections.defaultdict(list); s.escape = set()
        st = [(e, ()) for e in s.entry]
        while st:
            k, lay = st.pop(); i = s.I(k)
            if i.lay is not None:
                if len(i.lay) != len(lay): s.note(f"stack depth {len(i.lay)} / {len(lay)}", k)
                for a, b in zip(i.lay, lay):
                    if find(a) != find(b): s.uf[find(b)] = find(a)
                continue
            i.lay = lay
            for t in i.succ: st.append((t, s.step(i, lay)))
            if i.ret and len(s.step(i, lay)): s.note("return with data on the stack", k)
        for i in s.p:          # second pass: what is done with the slots
            o = i.op; lay = i.lay
            if i.mn == "PULS":
                n = 0
                for r in reversed(ORDER):
                    if r in i.regs and r != "PC":
                        for j in range(SIZE[r]):
                            if n < len(lay): s.popped[find(lay[n])].append((i.k, r, j, find(lay[n]) and lay[n][2] == r and lay[n][3] == j))
                            n += 1
            elif i.mn == "TFR" and i.regs[0] == "S": s.touched |= {find(x) for x in lay}
            elif o.kind == "idx" and o.reg == "S":
                if i.mn == "LEAS": continue
                n = max(s.width(i), 1); base = o.off - o.pre
                if o.acc: s.touched |= {find(x) for x in lay}; continue
                if o.pre: continue
                for j in range(n):
                    if 0 <= base + j < len(lay): s.touched.add(find(lay[base + j]))
                    else: s.note("access above the own frame", i.k); s.escape.add(i.k)
                for j in range(o.post): s.touched.add(find(lay[j]))

    def width(s, i): return 2 if i.mn[-1] in "DXYUS" and i.mn[:2] in ("LD", "ST", "AD", "SU", "CM") and i.mn not in ("AND",) else 1

    def step(s, i, lay):
        o = i.op; k = i.k
        if i.mn == "PSHS":
            for r in ORDER:
                if r in i.regs:
                    new = tuple((k, r, r, j) for j in range(SIZE[r])); lay = new + lay
        elif i.mn == "PULS":
            n = sum(SIZE[r] for r in i.regs if r != "PC")
            if n > len(lay): s.note("pull below the frame", k)
            lay = lay[n:]
        elif i.mn == "LEAS":
            if o.off < 0: lay = tuple((k, j, "L", 0) for j in range(-o.off)) + lay
            else:
                if o.off > len(lay): s.note("LEAS below the frame", k)
                lay = lay[o.off:]
        elif o.kind == "idx" and o.reg == "S" and (o.pre or o.post):
            lay = tuple((k, j, "L", 0) for j in range(o.pre)) + lay if o.pre else lay[o.post:]
        elif i.mn == "LDS": lay = ()
        return lay

    # ---- uses and definitions
    def usedef(s, i, dropped=True):
        u, d = set(), set(); mn, o = i.mn, i.op
        if o.kind == "idx":
            if o.reg in "XYU": u.add(o.reg)
            if o.acc: u |= {"A", "B"} if o.acc == "D" else {o.acc}
            if (o.pre or o.post) and o.reg in "XYU": d.add(o.reg)
        if i.ext is not None or i.indirect and not (i.succ or i.calls):
            u |= s.cfg.native_uses.get(s.native.get(i.ext), set(REGS)) | ({"C"} if mn == "JMP" else set())
            if mn == "JSR": d |= s.cfg.native_defs.get(s.native.get(i.ext), set(REGS) | set("NZC"))
        if mn in BR: u |= {"BEQ": {"Z"}, "BNE": {"Z"}, "BCS": {"C"}, "BCC": {"C"}, "BHI": {"C", "Z"}, "BLS": {"C", "Z"}, "BPL": {"N"}, "BMI": {"N"}}.get(mn, {"N"})
        elif mn in ("JMP", "JSR", "RTS", "NOP", "BRN", "RTI", "LDS"): pass
        elif mn == "XPSHS": u.add("B")
        elif mn == "XPULS": d.add("B")
        elif mn in ("ORCC", "ANDCC"):
            if i.op.val in (1, 0xFE): d.add("C")
        elif mn == "MUL": u |= {"A", "B"}; d |= {"A", "B", "Z", "C"}
        elif mn == "ABX": u |= {"X", "B"}; d.add("X")
        elif mn == "SEX": u.add("B"); d |= {"A", "N", "Z"}
        elif mn == "DAA": u |= {"A", "C"}; d |= {"A", "N", "Z", "C"}
        elif mn.startswith("LEA"):
            if mn[3] != "S": d.add(mn[3]); d |= {"Z"} if mn[3] in "XY" else set()
        elif mn == "TFR":
            a, b = i.regs; x = lambda r: {"A", "B"} if r == "D" else {r} if r in REGS else set(); u |= x(a); d |= x(b)
        elif mn == "EXG":
            x = {"A", "B"} if "D" in i.regs else set(); x |= {r for r in i.regs if r in REGS}; u |= x; d |= x
        elif mn in ("PSHS", "PSHU"):
            for r in i.regs:
                if mn == "PSHS" and dropped and (i.k, r) in s.drop: continue
                u |= {r} if r in REGS else {"N", "Z", "C"} if r == "CC" else set()
            if mn == "PSHU": u.add("U"); d.add("U")
        elif mn in ("PULS", "PULU"):
            for r in i.regs:
                if mn == "PULS" and dropped and (i.k, r) in s.drop: continue
                d |= {r} if r in REGS else {"N", "Z", "C"} if r == "CC" else set()
            if mn == "PULU": u.add("U"); d.add("U")
        elif mn[:-1] in UN and mn[-1] in "AB":
            r, b = mn[-1], mn[:-1]; d |= {"N", "Z"}
            if b != "TST": d.add(r)
            if b != "CLR": u.add(r)
            if b in ("ROR", "ROL"): u.add("C")
            if b not in ("INC", "DEC", "TST"): d.add("C")
        elif mn in UN:
            d |= {"N", "Z"}
            if mn in ("ROR", "ROL"): u.add("C")
            if mn not in ("INC", "DEC", "TST"): d.add("C")
        else:
            m = re.match(r"(LD|ST|ADD|SUB|CMP|AND|OR|EOR|BIT|ADC|SBC)([ABDXYU])$", mn)
            if not m: s.note("no use/def", i.k); return u, d
            b, r = m[1], m[2]; R = {"A", "B"} if r == "D" else {r}
            if b != "LD": u |= R
            if b in ("ADC", "SBC"): u.add("C")
            if b not in ("ST", "CMP", "BIT"): d |= R
            d |= {"N", "Z"}
            if b in ("ADD", "SUB", "CMP", "ADC", "SBC"): d.add("C")
        return u, d

    # ---- value numbers: which register still holds which pushed value
    def values(s):
        mod = {e: set() for e in s.entry}
        while True:
            s.vn = {}; work = collections.deque()
            for e in s.entry: s.vn[e] = ({r: ("E", r) for r in REGS}, {}); work.append(e)
            while work:
                k = work.popleft(); i = s.I(k); regs, slots = s.vn[k]; regs, slots = dict(regs), dict(slots); lay = i.lay
                if i.mn == "PSHS":
                    for r in i.regs:
                        if r in REGS:
                            for j in range(SIZE[r]): slots[s.find((k, r, r, j))] = regs[r]
                elif i.mn == "PULS":
                    n = 0
                    for r in reversed(ORDER):
                        if r in i.regs and r != "PC":
                            if r in REGS:
                                v = {slots.get(s.find(lay[n + j])) for j in range(SIZE[r])} if n + SIZE[r] <= len(lay) else {None}
                                ok = all(lay[n + j][2] == r and lay[n + j][3] == j and s.find(lay[n + j]) not in s.touched for j in range(SIZE[r])) if n + SIZE[r] <= len(lay) else False
                                regs[r] = v.pop() if ok and len(v) == 1 and None not in v else (k, r)
                            n += SIZE[r]
                else:
                    _, d = s.usedef(i, False)
                    for r in d & set(REGS): regs[r] = (k, r)
                    if i.calls:
                        for r in set().union(*(mod[t] for t in i.calls)): regs[r] = (k, r)
                for t in i.succ:
                    if t not in s.vn: s.vn[t] = (dict(regs), dict(slots)); work.append(t); continue
                    R, S = s.vn[t]; ch = False
                    for a, b in ((R, regs), (S, slots)):
                        for x in set(a) | set(b):
                            if a.get(x) != b.get(x) and a.get(x) != ("phi", t, x): a[x] = ("phi", t, x); ch = True
                    if ch: work.append(t)
            new = {}
            for e in s.entry:
                m = set()
                for k in s.rets[e]:
                    i = s.I(k); regs, slots = s.vn[k]; lay = i.lay; out = dict(regs); n = 0
                    if i.mn == "PULS":
                        for r in reversed(ORDER):
                            if r in i.regs and r != "PC":
                                if r in REGS:
                                    v = {slots.get(s.find(lay[n + j])) if n + j < len(lay) else None for j in range(SIZE[r])}
                                    out[r] = v.pop() if len(v) == 1 and s.find(lay[n]) not in s.touched else None
                                n += SIZE[r]
                    m |= {r for r in REGS if out[r] != ("E", r)}
                new[e] = m | mod[e]
            if new == mod: break
            mod = new
        s.mod = mod

    # ---- unnecessary saves
    def classes(s):
        """push classes: class id -> (pushes {(k, r)}, pops {(k, r)}, clean)"""
        c = collections.defaultdict(lambda: [set(), set(), True])
        for i in s.p:
            if i.mn == "PSHS":
                for r in i.regs:
                    for j in range(SIZE[r]): c[s.find((i.k, r, r, 0))][0].add((i.k, r))
                    if s.find((i.k, r, r, 0)) in s.touched or SIZE[r] == 2 and s.find((i.k, r, r, 1)) in s.touched: c[s.find((i.k, r, r, 0))][2] = False
            elif i.mn == "PULS":
                n = 0
                for r in reversed(ORDER):
                    if r in i.regs and r != "PC":
                        for j in range(SIZE[r]):
                            x = i.lay[n + j] if n + j < len(i.lay) else None
                            if x is None: continue
                            f = s.find((x[0], x[1], x[2], 0)) if x[2] != "L" else s.find(x)
                            if x[2] != r or x[3] != j: c[f][2] = False
                            c[f][1].add((i.k, r))
                        n += SIZE[r]
            elif i.mn == "LEAS" and i.op.off > 0 or i.op.kind == "idx" and i.op.reg == "S" and i.op.post:
                for x in i.lay[:i.op.off or i.op.post]:
                    if x[2] != "L" and i.op.off:
                        f = s.find((x[0], x[1], x[2], 0)); c[f][1].add((i.k, "LEAS"))
        return c

    def drop_equal(s): s.drop_if(lambda k, r: r in REGS and s.pull_vn(k, r))
    def drop_dead(s): s.drop_if(lambda k, r: r in REGS and r not in s.I(k).live_out or r == "CC" and not s.I(k).live_out & set("NZC"))
    def pull_vn(s, k, r):
        i = s.I(k); n = 0; regs, slots = s.vn[k]
        for q in reversed(ORDER):
            if q in i.regs:
                if q == r: return slots.get(s.find(i.lay[n])) == regs[r] and regs[r] is not None
                n += SIZE[q]
    def drop_if(s, test):
        for f, (push, pop, clean) in s.classes().items():
            if not clean or not push or next(iter(push)) in s.drop: continue
            if not pop: continue
            r = next(iter(push))[1]
            if any(q != r for _, q in push): continue
            if r == "DP" or all(q == "LEAS" or test(k, q) for k, q in pop):
                s.drop |= push | {(k, q) if q != "LEAS" else (k, "LEAS", f) for k, q in pop}

    def dropped_slot(s, x): return x[2] != "L" and (x[0], x[2]) in s.drop

    def depth(s, i, n):
        """offset of slot n after dropping"""
        return n - sum(s.dropped_slot(x) for x in i.lay[:n])

    # ---- liveness over the whole program, through calls
    def liveness(s):
        ud = [s.usedef(i) for i in s.p]; s.ud = ud
        succ = []; ret_to = collections.defaultdict(set)
        for i in s.p:
            for t in i.calls:
                for r in s.rets[t]: ret_to[r] |= set(i.succ)
        for i in s.p:
            x = list(i.succ)
            if i.calls: x = list(i.calls) + (x if i.ext is not None else [])
            elif i.ret: x = list(ret_to.get(i.k, ()))
            succ.append([s.ix[t] for t in x])
        pred = collections.defaultdict(list)
        for n, x in enumerate(succ):
            for t in x: pred[t].append(n)
        for i in s.p: i.live_in = frozenset()
        work = collections.deque(range(len(s.p) - 1, -1, -1)); inq = set(work)
        while work:
            n = work.popleft(); inq.discard(n); i = s.p[n]; out = set()
            for t in succ[n]: out |= s.p[t].live_in
            if i.ret and i.k in s.cfg.ret_live: out |= s.cfg.ret_live[i.k]
            u, d = ud[n]; i.live_out = out; new = frozenset(u | (out - d))
            if new != i.live_in:
                i.live_in = new
                for q in pred[n]:
                    if q not in inq: work.append(q); inq.add(q)
        for i in s.p:                 # for a call: what is needed after it returns
            if i.mn == "JSR": i.live_out = set().union(*(s.I(t).live_in for t in i.succ)) if i.succ else set()

    # ---- carry polarity: 'n' = as on the 6809, 'i' = inverted (65xx borrow)
    def polarity(s):
        forced = set()
        while True:
            pol = {k: set() for k in s.ks}; work = collections.deque(s.ks)
            def cdef(i):
                if i.k in forced: return "n"
                return "i" if re.match(r"(SUB|CMP|SBC)[ABDXYU]$|NEG", i.mn) else "n"
            for e in s.entry: pol[e] = {"n"}
            while work:
                k = work.popleft(); i = s.I(k)
                if i.mn == "JSR" or i.mn == "PULS" and "CC" in i.regs: out = {"n"}
                elif "C" in s.ud[s.ix[k]][1]: out = {cdef(i)}
                else: out = pol[k]
                for t in i.succ:
                    if not out <= pol[t]: pol[t] |= out; work.append(t)
            bad = [k for k in s.ks if len(pol[k]) > 1 and "C" in s.I(k).live_in]
            if not bad: break
            # normalise every inverted definition that reaches such a merge
            n0 = len(forced); seen = set(); st = list(bad)
            while st:
                k = st.pop()
                for q in s.pred[k]:
                    if q in seen: continue
                    seen.add(q); i = s.I(q)
                    if i.mn == "JSR": continue
                    if "C" in s.ud[s.ix[q]][1]:
                        if cdef(i) == "i": forced.add(q)
                    else: st.append(q)
            if len(forced) == n0: s.report.append("polarity unresolved " + " ".join(F(k) for k in bad)); s.notes["polarity unresolved"] += len(bad); break
        for i in s.p: i.pol = next(iter(pol[i.k]), "n") if len(pol[i.k]) < 2 else "n"; i.norm = i.k in forced
