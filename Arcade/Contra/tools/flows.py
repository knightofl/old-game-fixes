#!/usr/bin/env python3
"""Static bank and jump-table resolver for the main CPU (nothing is executed).

Interprocedural data flow over the Ghidra listing: constants in A B X Y U and the set of banks that can be selected.
Rules: a write to $7000 selects the bank in A/B (unknown value = '?'); code in the window runs with its own bank
selected; a call returns with the exit bank of the callee. Tables: JSR/JMP through [r,X] or a pointer loaded from a table.
Writes analysis/map/main.flow and main.flow_tables; prints everything it could not decide.
analysis/map/main.fix: 'len ADDR N' table length, 'skip ADDR' not a table, 'bank ADDR bN' bank of an indirect call or table.
usage: python3 -I tools/flows.py [-v]"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from status import load, ROOT, fmt
ins = load("main")
img = {None: (0x8000, open(f"{ROOT}/regions/main_fixed_8000.bin", "rb").read())}
for b in range(12): img[b] = (0x6000, open(f"{ROOT}/regions/main_bank{b:X}_6000.bin", "rb").read())
def key(s): return (int(s[1], 16), int(s[3:], 16)) if s[0] == "b" and ":" in s else (None, int(s, 16))
def word(k):
    o, d = img[k[0]]; i = k[1] - o
    return d[i] << 8 | d[i + 1] if 0 <= i < len(d) - 1 else None
fix = {}
if os.path.exists(p := f"{ROOT}/analysis/map/main.fix"):
    for l in open(p):
        f = l.split("#")[0].split()
        if f: fix[f[0], key(f[1])] = f[2:]
inside = {(k[0], k[1] + i) for k, v in ins.items() for i in range(1, len(v[0]))}
REG = "ABXYU"
NOCODE = set()
for l in open(f"{ROOT}/analysis/map/main.map"):
    p = l.split("#")[0].split()
    if p and p[0] == "nocode": NOCODE.add(key(p[1]))
def writes(mn, op):
    if mn in ("TFR", "EXG"):
        a, b = [x.strip() for x in re.split("[ ,]+", op.strip())][:2]; r = {b} | ({a} if mn == "EXG" else set())
    elif mn.startswith("PUL"): r = set(re.split("[ ,]+", op.strip()))
    elif mn in ("MUL", "SEX", "LDD", "ADDD", "SUBD"): r = {"D"}
    elif mn in ("DAA",): r = {"A"}
    elif mn == "ABX": r = {"X"}
    elif mn[:2] == "LD" or mn[:3] == "LEA": r = {mn[-1]}
    elif mn[:3] in ("CMP", "BIT", "TST") or mn[:2] == "ST" or mn[:3] in ("AND", "OR") and "CC" in mn: r = set()
    elif mn[-1] in "ABD" and mn not in ("BRA", "LBRA", "SUBA"[:0]) and len(mn) > 2: r = {mn[-1]}
    else: r = set()
    if "D" in r: r |= {"A", "B"}
    m = re.search(r"(--?([XYU])$)|(([XYU])\+\+?$)", op.strip("[]"))
    if m: r.add(m[2] or m[4])
    return r & set(REG)
def resolve(k, st, tb):
    """table base reached through a constant pointer -> key"""
    if tb >= 0x8000: return [(None, tb)]
    if k[0] is not None: return [(k[0], tb)]
    f = fix.get(("bank", k)); return [(int(f[0][1], 16), tb)] if f else [(b, tb) for b in st["bank"] if isinstance(b, int)]
summary, entry, tables, flow, unres, callers = {}, {}, {}, {}, {}, {}
def targets(k, v, st):
    """list of target keys of a call/jump and whether all are known"""
    if v[3]:
        t = [key(x) for x in v[3]]; a = t[0][1]
        if k[0] is None and 0x6000 <= a < 0x8000:
            f = fix.get(("bank", k)); bs = {int(f[0][1], 16)} if f else st["bank"]
            flow.setdefault(k, set()).update(bs); return [(b, a) for b in bs if isinstance(b, int)], all(isinstance(b, int) for b in bs)
        return [x for x in t if x[1] == a][:1], True
    op = v[1].split(None, 1)[1].strip(); tb = None
    m = re.fullmatch(r"\[([ABD]),([XYU])\]", op); n = re.fullmatch(r",([XYU])", op)
    if m and isinstance(st[m[2]], int): tb = st[m[2]]
    elif n and isinstance(st[n[1]], tuple): tb = st[n[1]][1]
    elif n and isinstance(st[n[1]], int): return [(None if st[n[1]] >= 0x8000 else k[0] if k[0] is not None else next(iter(st["bank"])), st[n[1]])], True
    elif re.fullmatch(r"\[(0x[0-9a-f]+)\]", op): tb = None
    if tb is None or tb < 0x6000: unres[k] = v[1]; return [], False
    out = []
    for t in resolve(k, st, tb): tables.setdefault(t, set()).add(k); out += [("T", t, frozenset(st["bank"]) if k[0] is None else frozenset({k[0]}))]
    return out, bool(out)
def extent(t, bases):
    if ("skip", t) in fix: return 0
    if ("len", t) in fix: return int(fix["len", t][0])
    a, n, lo = t[1], 0, 0x10000
    while n < 128 and a < lo:
        k = (t[0], a); w = word(k)
        if w is None or n and k in bases or k in ins or k in inside or (t[0], a + 1) in ins or w < 0x6000: break
        if t[0] is None and w < 0x8000 and not any(isinstance(b, int) for b in tbank.get(t, ())): break
        tg = [(None, w)] if w >= 0x8000 else [(b, w) for b in ([t[0]] if t[0] is not None else tbank.get(t, ()))]
        if any(x in inside and x not in NOCODE for x in tg): break
        if w > t[1] and (w >= 0x8000) == (t[1] >= 0x8000): lo = min(lo, w)
        a += 2; n += 1
    return n
tbank = {}
def tab(t, banks):
    tbank.setdefault(t, set()).update(b for b in banks if isinstance(b, int)); out = []
    for i in range(extent(t, tables)):
        w = word((t[0], t[1] + 2 * i))
        out += [(None, w)] if w >= 0x8000 else [(b, w) for b in ([t[0]] if t[0] is not None else sorted(tbank[t]))]
    return [x for x in out if x not in NOCODE]
def run(f):
    ent = entry.get(f, {"IN"}) if f[0] is None else {f[0]}
    start = dict.fromkeys(REG); start["bank"] = set(ent); seen = {f: start}; todo = [f]; ex = set(); calls = {}
    while todo:
        k = todo.pop(); v = ins.get(k)
        if v is None: continue
        st = dict(seen[k]); st["bank"] = {k[0]} if k[0] is not None else set(st["bank"])
        mn, _, op = v[1].partition(" "); op = op.strip(); nxt = []; ft = key(v[4]) if v[4] else None
        if ft and ft[0] is None and 0x6000 <= ft[1] < 0x8000: ft = (k[0], ft[1])
        if mn in ("JSR", "BSR", "LBSR"):
            ts, ok = targets(k, v, st); xb = set()
            ex2 = []
            for t in ts: ex2 += [(x, t[2]) for x in tab(t[1], t[2])] if t[0] == "T" else [(t, None)]
            for t, _ in ex2:
                calls.setdefault(t, set()).update(st["bank"]); s = summary.get(t)
                if t[0] is not None: xb |= {t[0]} if not s else s
                else: xb |= (st["bank"] if s is None else {y for x in s for y in (st["bank"] if x == "IN" else {x})})
            if not ex2: xb = {"?"} if k[0] is None else {k[0]}
            for r in REG: st[r] = None
            st["bank"] = xb; nxt = [ft] if ft else []
        elif mn == "JMP":
            ts, ok = targets(k, v, st)
            for t in ts: nxt += tab(t[1], t[2]) if t[0] == "T" else [t]
            if not nxt: ex |= st["bank"]
        elif mn in ("RTS", "RTI") or mn.startswith("PUL") and "PC" in op: ex |= st["bank"]
        else:
            if mn in ("STA", "STB") and op == "0x7000":
                c = st[mn[-1]]; st["bank"] = {c & 15} if isinstance(c, int) else {"?"}
            else:
                new = {}
                if op.startswith("#") and mn in ("LDA", "LDB", "LDX", "LDY", "LDU"): new[mn[-1]] = int(op[1:], 16)
                elif mn == "LDD" and op.startswith("#"): c = int(op[1:], 16); new = {"A": c >> 8, "B": c & 255}
                elif mn in ("CLRA", "CLRB"): new[mn[-1]] = 0
                elif mn in ("LDX", "LDY", "LDU") and (m := re.fullmatch(r"[ABD],([XYU])", op)) and isinstance(st[m[1]], int): new[mn[-1]] = ("T", st[m[1]])
                elif mn == "TFR" and (m := re.split("[ ,]+", op)) and m[0] in REG and m[1] in REG: new[m[1]] = st[m[0]]
                for r in writes(mn, op): st[r] = None
                st.update(new)
            nxt = [ft] if ft else []
            if v[3]: 
                ts, ok = targets(k, v, st); nxt += ts
                if mn in ("BRA", "LBRA"): nxt = ts
        for t in nxt:
            s = seen.get(t); ns = {r: st[r] for r in REG}; ns["bank"] = set(st["bank"])
            if t[0] is not None: ns["bank"] = {t[0]}
            if s is None: seen[t] = ns; todo.append(t)
            else:
                ch = False
                for r in REG:
                    if s[r] is not None and s[r] != ns[r]: s[r] = None; ch = True
                if not ns["bank"] <= s["bank"]: s["bank"] |= ns["bank"]; ch = True
                if ch: todo.append(t)
    return ex, calls, seen
def main():
    vec = [(None, word((None, a))) for a in range(0xFFF2, 0x10000, 2)]; extra = []
    for l in open(f"{ROOT}/analysis/map/main.map"):
        p = l.split("#")[0].split()
        if p and p[0] == "code": extra.append(key(p[1]))
        if p and p[0] == "table":
            t = key(p[1])
            for i in range(int(p[2])):
                w = word((t[0], t[1] + i * int(p[3]))); extra.append((None, w) if w >= 0x8000 else (int(p[4][1], 16) if len(p) > 4 else t[0], w))
    for r in vec + extra: entry[r] = {"IN"} if r[0] is None and r not in vec else {0}
    given = set(extra)
    work = list(entry); infn = {}; dep = {}; rounds = 0
    while work and rounds < 60000:
        f = work.pop(0); rounds += 1; ex, calls, seen = run(f); infn[f] = set(seen)
        if ex != summary.get(f, None):
            summary[f] = ex; work += [c for c in dep.get(f, ()) if c not in work]
        for t, b in calls.items():
            dep.setdefault(t, set()).add(f)
            old = entry.get(t); b = set(b)
            if t[0] is not None: b = {t[0]}
            new = (old or set()) | b
            if t in given and "IN" in new and len(new) > 1: new -= {"IN"}
            if new != old: entry[t] = new; work += [t] if t not in work else []
    out, amb = [], []
    for k, bs in sorted(flow.items(), key=lambda x: x[0][1]):
        c = sorted(b for b in bs if isinstance(b, int)); 
        if len(c) != 1 or len(bs) != 1: amb.append(f"{fmt(k)} {ins[k][1]} banks {sorted(map(str, bs))}")
        if len(c) == 1: out.append(f"flow {fmt(k)} b{c[0]:X}   # {ins[k][1]}")
    open(f"{ROOT}/analysis/map/main.flow", "w").write("\n".join(out) + "\n")
    tl = []
    for t, u in sorted(tables.items(), key=lambda x: (-1 if x[0][0] is None else x[0][0], x[0][1])):
        n = extent(t, tables); b = sorted(tbank.get(t, ()))
        ws = [word((t[0], t[1] + 2 * i)) for i in range(n)]; need = t[0] is None and any(w < 0x8000 for w in ws)
        if need and len(b) != 1: amb.append(f"table {fmt(t)} banks {b}")
        if n: tl.append(f"table {fmt(t)} {n} 2" + (f" b{b[0]:X}" if need and b else "") + "   # " + " ".join(fmt(x) for x in sorted(u, key=str)))
        else: amb.append(f"table {fmt(t)} EMPTY used by {[fmt(x) for x in u]}")
    open(f"{ROOT}/analysis/map/main.flow_tables", "w").write("\n".join(tl) + "\n")
    prev = {(k[0], k[1] + len(v[0])): k for k, v in ins.items() if v[4]}; seenp = set()
    for t, u in tables.items():
        for i in range(extent(t, tables)):
            w = word((t[0], t[1] + 2 * i))
            for x in [(None, w)] if w >= 0x8000 else [(b, w) for b in ([t[0]] if t[0] is not None else sorted(tbank[t]))]:
                if x in NOCODE or x in seenp: continue
                seenp.add(x)
                if x not in ins or x in prev and ins[prev[x]][1].split()[0] not in ("JMP", "BRA", "RTS"): amb.append(f"SUSPECT entry {i} of table {fmt(t)} -> {fmt(x)} {'falls in from ' + ins[prev[x]][1] if x in prev else 'not code'}")
    print("rounds", rounds, "functions", len(summary), "flows", len(out), "tables", len(tl))
    for a in amb: print("AMBIGUOUS", a)
    for k, s in sorted(unres.items(), key=str):
        if k not in {x for u in tables.values() for x in u}: print("INDIRECT", fmt(k), s)
    return dict(summary=summary, entry=entry, tables=tables)
if __name__ == "__main__": main()
