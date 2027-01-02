#!/usr/bin/env python3
"""6809 프로그램 -> HuC6280용 ca65 소스(pce/gen): game.inc(세그먼트별 코드), thunks.inc(먼 호출), tables.inc(고정 ROM의 표), syms.inc(이름), arcbank.bin(자료 뱅크).
(ddragon/pce의 변환기를 콘트라에 맞게 고침)
사용법: python3 -I pce/tools/translate.py            모두 쓴다
        python3 -I pce/tools/translate.py b0:62D3 6384   그 범위만 화면에 보인다
"""
import collections, glob, json, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import config as cfg, ir, emit
gen = ir.gen; F = ir.F; key = gen.key; OUT = ir.ROOT + "/pce/gen/"
P = ir.Prog(cfg); g = P.g
code = {}
for i in P.p:
    k = i.k; f = F(k)
    if f in cfg.prefix: c = cfg.custom.pop(f); code[k] = list(c) + emit.emit(P, i); cfg.custom[f] = c
    else: code[k] = emit.emit(P, i)

# ------------------------------------------------------------ names
def cname(k): return g.name.get(k) or f"c{'f' if k[0] is None else '%X' % k[0]}_{k[1]:04X}"
def alias(k):
    """follow plain jumps"""
    n = 0
    while k in P.ix and F(k) not in cfg.custom and P.I(k).mn == "JMP" and P.I(k).op.kind == "code" and n < 5: k = P.I(k).op.key; n += 1
    return k
KEY = r"(?:b[0-9A-F]:)?[0-9A-F]{4}"
def targets(k):
    """(kind, key) of the code addresses in the text of instruction k"""
    for x in code[k]:
        m = re.search(rf"@({KEY})$", x)
        if m: yield x.split()[0], alias(key(m[1]))
for k in code:
    for n, x in enumerate(code[k]):
        m = re.match(rf"(\w+) @({KEY})$", x)
        if m: code[k][n] = f"{m[1]} @{F(alias(key(m[2])))}"
def tab(site):
    return [alias(x) if x else None for x in P.jt[key(site)][1]]
nest = {}                       # 적 탄의 상태 표: 이름 -> [대상]. 점프하는 세그먼트 안에 원래 이름으로 둔다
for a, n in cfg.ESHOT: nest[g.name[(None, a)]] = [alias(g.space(g.word((None, a + 2 * i)), None)) for i in range(n)]
NESTSITE = key("A194")

# ------------------------------------------------------------ what is still reachable when stubs are skipped
live = set(); st = [key(x) for x in cfg.entries]
while st:
    k = st.pop()
    if k in live or k not in P.ix: continue
    live.add(k); i = P.I(k); st += [t for _, t in targets(k)]
    if k in P.jt: st += [alias(t) for t in P.jt[k][1] if t]
    if i.mn == "PULS" and "PC" in i.regs or i.mn in ("JMP", "RTS", "RTI"): continue
    if code[k] and (code[k][-1] in ("rts", "bra *") or code[k][-1].startswith("jmp ")): continue
    if P.next[k] in P.ix: st.append(P.next[k])
ks = [k for k in P.ks if k in live]; order = {k: n for n, k in enumerate(ks)}

# ------------------------------------------------------------ clusters: fall-through and conditional branches stay together
uf = {k: k for k in ks}
def find(a):
    while uf[a] != a: uf[a] = uf[uf[a]]; a = uf[a]
    return a
def ends(k):
    c = code[k]; return P.I(k).mn in ("RTS", "RTI") or P.I(k).mn == "PULS" and "PC" in P.I(k).regs or P.I(k).mn == "JMP" or c and (c[-1] in ("rts", "bra *") or c[-1].startswith("jmp "))
for k in ks:
    if not ends(k) and P.next[k] in live: uf[find(P.next[k])] = find(k)
    for mn, t in targets(k):
        if mn[0] == "b" and t in live: uf[find(t)] = find(k)
for grp in cfg.together:
    r = [find(alias(key(x))) for x in grp]
    for x in r[1:]: uf[find(x)] = find(r[0])
# 스택에 PSHS 한 값이 남은 채 점프하는 곳은 먼 점프로 만들 수 없다: 먼 점프는 스택에 자기 것을 얹는다
for k in ks:
    if P.I(k).mn != "JSR":
        for mn, t in targets(k):
            if t in live and P.I(t).lay and find(t) != find(k): uf[find(t)] = find(k); print("스택 때문에 묶음", F(k), F(t))
clus = collections.defaultdict(list)
for k in ks: clus[find(k)].append(k)

ZP = {f"r{r}" for r in "ABXYUPTJ"} | {f"r{r}+1" for r in "XYUPTJ"}
ram = {n: cfg.reloc(a) for a, n in {**gen.HW["main"], **g.notes.ram}.items()}
IOV = {v for v in cfg.io.values() if v and not v.startswith("jsr")}
def value(e):
    """numeric value of an operand in RAM or None"""
    e = e.strip(); m = re.match(r"([\w$]+)((?:[+-][$\w]+)*)$", e)
    if not m: return None
    v = ram.get(m[1]) if m[1][0] != "$" else int(m[1][1:], 16)
    if v is None: return int(m[1]) if m[1].isdigit() else None
    for sg, n in re.findall(r"([+-])(\$?\w+)", m[2]): n = int(n[1:], 16) if n[0] == "$" else int(n); v += n if sg == "+" else -n
    return v
def line(x):
    """-> (text with explicit address size, bytes)"""
    if x.endswith(":"): return x, 0
    mn, _, a = x.partition(" ")
    if not a or a == "a": return x, 1
    if a[0] == "#": return x, 2
    if a[0] == "(": return x, 3 if mn in ("jmp", "jsr") else 2
    if mn in ("jmp", "jsr"): return x, 3
    if a == "*" or mn in B2: return x, 2
    b, _, ix = a.partition(",")
    if b in ZP: return f"{mn} z:{a}", 2
    v = value(b)
    if v is not None and v < 0x100 and not ix: return f"{mn} z:{a}", 2
    return f"{mn} a:{a}", 3
B2 = {"bcc", "bcs", "beq", "bne", "bpl", "bmi", "bra", "bvc", "bvs"}; INV = dict(bcc="bcs", bcs="bcc", beq="bne", bne="beq", bpl="bmi", bmi="bpl")

# ------------------------------------------------------------ segments
def est(c): return sum((3 if x.split()[0] in B2 and "@" in x else 0) * 0.3 + line(x)[1] for k in c for x in code[k])
size = {c: est(v) for c, v in clus.items()}
prof = collections.Counter()
for f in glob.glob(os.path.dirname(os.path.abspath(__file__)) + "/prof/*.hist"):
    fr = 1; h = {}
    for l in open(f):
        a, n = l.split()
        if a == "frames": fr = int(n)
        else: h[key(a)] = int(n)
    for a, n in h.items(): prof[a] += n / fr / len(glob.glob(os.path.dirname(os.path.abspath(__file__)) + "/prof/*.hist"))
edge = collections.Counter()
def calls(k):
    r = [t for mn, t in targets(k)]
    if k in P.jt: r += [alias(t) for t in P.jt[k][1] if t]
    return r
for k in ks:
    for t in calls(k):
        if t in live and find(t) != find(k): edge[frozenset((find(k), find(t)))] += prof[k] / max(1, len(calls(k))) + 0.002
CAP = 15500; seg = {c: c for c in clus}; ssz = dict(size)
def sroot(a):
    while seg[a] != a: a = seg[a]
    return a
while True:
    w = collections.Counter()
    for e, n in edge.items():
        a, b = (sroot(x) for x in e)
        if a != b and ssz[a] + ssz[b] <= CAP: w[tuple(sorted((a, b), key=gen.sk))] += n
    if not w: break
    a, b = max(w, key=lambda x: (w[x] / (min(ssz[x[0]], ssz[x[1]]) + 50), x[0][1])); seg[b] = a; ssz[a] += ssz.pop(b)
bins = []
for r in sorted((c for c in clus if seg[c] == c), key=lambda c: -ssz[c]):
    for b in bins:
        if b[0] + ssz[r] <= CAP: b[0] += ssz[r]; b[1].append(r); break
    else: bins.append([ssz[r], [r]])
segof = {}
for n, (_, rs) in enumerate(bins):
    for c in clus:
        if sroot(c) in rs: segof[c] = n
segk = lambda k: segof[find(k)]
NSEG = len(bins)

# ------------------------------------------------------------ hot small leaf routines are copied into the segments that call them
far = collections.Counter(); farby = collections.defaultdict(collections.Counter)
for k in ks:
    for mn, t in targets(k):
        if t in live and segk(t) != segk(k): far[t] += prof[k]; farby[find(t)][segk(k)] += prof[k]
clones = collections.defaultdict(set); room = [CAP - b[0] for b in bins]
def leaf(c, s): return all(find(t) == c or t in P.native or t in live and (segk(t) == s or find(t) in clones[s]) for k in clus[c] for t in calls(k)) and not any(x in P.jt for x in clus[c])
for _ in range(3):
    for w, c, s in sorted(((w, c, s) for c, d in farby.items() for s, w in d.items()), reverse=True, key=lambda x: (x[0], gen.sk(x[1]))):
        if c not in clones[s] and w > 0.05 and size[c] <= min(700, room[s]) and leaf(c, s): clones[s].add(c); room[s] -= size[c]
left = sum(w for c, d in farby.items() for s, w in d.items() if c not in clones[s])

# ------------------------------------------------------------ text
thunks = {}
def label(k, s): n = cname(k); return n if segk(k) == s else f"{n}__s{s}"
def ref(t, s):
    """label to use in segment s for the code address t"""
    if t is None: return "no_state"
    if t in P.native:
        n = g.name[t]
        if cfg.where[n] == "K": return n
        thunks.setdefault((n, "N"), 0); return "far_n_" + n
    if t not in live: sys.exit("target not live " + F(t))
    if segk(t) == s or find(t) in clones[s]: return label(t, s)
    thunks.setdefault((cname(t), segk(t)), 0); return "far_s_" + cname(t)
used = set()                    # code labels needed: (seg, key)
def build(s):
    cl = sorted([c for c in clus if segof[c] == s] + list(clones[s]), key=gen.sk); items = []; tabs = []; jsrs = []; suf = f"_{s}"
    for c in cl:
        own = segof[c] == s; cs = suf if not own else ""
        for n, k in enumerate(clus[c]):
            items.append(("lab", label(k, s), k)); mark = len(items)
            loc = {}
            for x in code[k]:
                m = re.match(rf"(\w+) @({KEY})$", x)
                if m: items.append(("ref", m[1], ref(key(m[2]), s))); continue
                m = re.match(rf"(jmp|jsr) @T(.*)$", x)
                if m: t = f"T_{'' if own else 's%d_' % s}{m[2].replace(':', '_')}"; tabs.append((t, [ref(y, s) for y in tab(m[2])])); items.append(("txt", f"{m[1]} ({t},x)" if m[1] == "jmp" else f"jsr J{t}")); jsrs.append(t) if m[1] == "jsr" else None; continue
                x = re.sub(r"@([xy])\b", lambda m: f"Q{m[1]}{'f' if k[0] is None else k[0]}{k[1]:04X}", x); x = re.sub(r"\b(L\d+_)", rf"\1{cs}", x); items.append(("txt", x))
            if k == NESTSITE and own: tabs += [(nm, [ref(y, s) for y in ts]) for nm, ts in nest.items()]
            nx = P.next[k]
            if not ends(k) and (n + 1 >= len(clus[c]) or clus[c][n + 1] != nx):
                if nx in P.native: items.append(("ref", "jmp", ref(nx, s)))
                elif nx in live: items.append(("ref", "jmp", ref(nx, s)))
                else: sys.exit("falls out of the program " + F(k))
    for t in jsrs: items += [("txt", f"J{t}:"), ("txt", f"jmp ({t},x)")]
    return items, tabs
def relax(items):
    pos = {}; short = set(); locs = {}
    while True:
        a = 0; at = []
        for n, it in enumerate(items):
            at.append(a)
            if it[0] == "lab": pos[it[1]] = a
            elif it[0] == "txt":
                if it[1].endswith(":"): pos[it[1][:-1]] = a
                a += line(it[1])[1]
            else: a += 2 if n in short else 3 if it[1] in ("jmp", "jsr", "bra") else 5
        new = {n for n, it in enumerate(items) if it[0] == "ref" and it[1] != "jsr" and n not in short and it[2] in pos and -120 < pos[it[2]] - at[n] < 120}
        if not new: return short, a
        short |= new
if __name__ == "__main__" and len(sys.argv) > 1:
    a, b = key(sys.argv[1]), int(sys.argv[2], 16)
    for i in P.p:
        if i.k[0] == a[0] and a[1] <= i.k[1] <= b: print(F(i.k), " ".join(g.asm(i.k)), " => ", " / ".join(code[i.k]), "  live", "".join(sorted(i.live_out)))
    sys.exit()
for e in cfg.entries: thunks.setdefault((cname(key(e)), segk(key(e))), 0)
os.makedirs(OUT, exist_ok=True); game = []; tot = []
built = [build(s) for s in range(NSEG)]
for s, (items, tabs) in enumerate(built):
    need = {it[2] for it in items if it[0] == "ref"} | {x for _, ts in tabs for x in ts} | {n for n, sg in thunks if sg == s}
    where = None
    short, n = relax(items); n += sum(2 * len(t) for _, t in tabs); tot.append(n); game.append(f'\n        .segment "CODE{s}"')
    for j, it in enumerate(items):
        if it[0] == "lab":
            k = it[2]; own = segk(k) == s
            if own:
                fl = max((f for f in list(g.notes.files.items()) + [((k[0], 0), f"bank{k[0]:X}" if k[0] is not None else "fixed")] if f[0][0] == k[0] and f[0][1] <= k[1]), key=lambda f: f[0][1])[1]
                if fl != where: game.append(f";@file {fl}"); where = fl        # tools/make_source.py splits here
            if own and k in g.notes.header: game += [""] + [f"; {g.fix(h)}".rstrip() for h in g.notes.header[k]]
            if it[1] in need or (own and k in g.name): game.append(f"{it[1]}:")
            if own: game.append(f"        ; {F(k)} {' '.join(g.asm(k))}" + (f" ; {g.fix(g.notes.comment[k])}" if k in g.notes.comment else ""))
        elif it[0] == "txt": game.append(it[1] if it[1].endswith(":") else "        " + line(it[1])[0])
        elif j in short: game.append(f"        {'bra' if it[1] == 'jmp' else it[1]} {it[2]}")
        elif it[1] in ("jmp", "jsr", "bra"): game.append(f"        {'jmp' if it[1] == 'bra' else it[1]} {it[2]}")
        else: game += [f"        {INV[it[1]]} *+5", f"        jmp {it[2]}"]
    if tabs: game += [";@file jump_tables", "; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2"]
    for t, ts in tabs: game += [f"{t}:"] + [f"        .word {x}" for x in ts]
open(OUT + "game.inc", "w").write("\n".join(game) + "\n")

# ------------------------------------------------------------ far calls
for (n, s) in [(cname(key(e)), segk(key(e))) for e in cfg.entries]: thunks.setdefault((n, s), 0)
for n in cfg.kernel_far: thunks.setdefault((n, 'N'), 0)
weight = {(cname(t), segk(t)): w for t, w in far.items()}; T = []; small = []
for n, s in sorted(thunks, key=lambda x: -weight.get(x, 0)):
    lab = ("far_n_" if s == "N" else "far_s_") + n; b = "NATIVEBANK" if s == "N" else f"CODEBANK+{2 * s}"
    if weight.get((n, s), 9 if s == "N" else 0) > 0.3 and n not in ("name",): T.append(f"{lab}:\n        farcall {n}, {b}")
    else: small.append((lab, n, b))
for j, (lab, n, b) in enumerate(small): T.append(f"{lab}:\n        ldy #{j & 255}\n        jmp far_small{j >> 8 or ''}")
T += ["NSMALL = %d" % len(small), "fs_lo:  .byte " + ", ".join(f"<({n})" for _, n, _ in small), "fs_hi:  .byte " + ", ".join(f">({n})" for _, n, _ in small), "fs_bank: .byte " + ", ".join(f"<({b})" for *_, b in small)]
open(OUT + "thunks.inc", "w").write("\n".join(T) + "\n")

# ------------------------------------------------------------ 고정 ROM의 표: 주소가 바뀐다. fixmap = 아케이드 주소 -> $8000부터의 새 주소
D = []; pos = 0x8000; fixmap = {}; zero = []; prev = None; nestk = {n for n in nest}; rec = {}
b0_, n0_, st_, cols = cfg.RECORDS
for i in range(n0_):
    for off, site in cols.items(): rec[b0_ + st_ * i + off] = (site, g.word((None, b0_ + st_ * i + off)))
unused = {a for a, *_ in g.lines[None]} - {a for a, n, k in g.lines[None]}
for a, n, kind in g.lines[None]:
    k = (None, a); nm = g.name.get(k)
    if kind == "code":
        if prev == "data":                                                  # 원본은 표의 끝 뒤를 읽기도 한다(99E4: 빔의 기울기): 뒤따르는 코드의 바이트를 붙인다
            D.append("        .byte " + ",".join(f"${x:02X}" for x in g.bytes(k, 16)) + f" ; 표 뒤의 원본 바이트 {a:04X}"); pos += 16
        prev = "code"; continue
    iscode = kind == "ptr" and (g.ptr[k][0] or g.space(g.word(k), g.ptr[k][1]) in g.ins)
    if iscode and a not in rec:
        if nm and nm not in nestk: zero.append(nm)
        prev = "drop"; continue
    if nm is None and prev in ("code", "drop") and kind in ("fill", "fcb"): continue      # 루틴 사이의 쓰이지 않는 바이트
    if kind == "fill" and n > 16:
        if nm: zero.append(nm)
        prev = "drop"; continue
    prev = "data"
    if k in g.notes.header: D += [""] + [f"; {g.fix(h)}".rstrip() for h in g.notes.header[k]]
    if nm: D.append(f"{nm}:")
    rem = f" ; {a:04X}" + (f"  {g.fix(g.notes.comment[k])}" if k in g.notes.comment else "")
    for i in range(n if kind != "ptr" else 2): fixmap[a + i] = pos + i
    if a in rec: site, w = rec[a]; ts = tab(site); v = 2 * ts.index(alias(g.space(w, None))); D.append(f"        .dbyt {v}".ljust(40) + rem + f"  점프 표 T_{site}의 위치: {g.name[g.space(w, None)]}"); pos += 2
    elif kind == "ptr": v = g.sym(g.space(g.word(k), g.ptr[k][1])); D.append(f"        .dbyt {v}".ljust(40) + rem); pos += 2
    else: D.append("        .byte " + ",".join(f"${x:02X}" for x in g.bytes(k, n)).ljust(32) + rem); pos += n
dsz = pos - 0x8000
S = [f"{n} = ${a:04X}" for n, a in sorted(ram.items(), key=lambda x: x[1]) if not n.startswith(("IO_", "K1_CTRL", "K2_CTRL", "MATH_"))]
S += [f"{n} = ${k[1]:04X}" for k, n in sorted(g.name.items(), key=lambda x: gen.sk(x[0])) if k[0] is not None and k not in g.ins] + [f"{z} = 0" for z in zero]
# 자료 뱅크: 고정 ROM의 표를 가리키는 포인터를 새 주소로 고친다. 뱅크 2(서비스 모드)는 넣지 않는다
arc = []; pat = 0; bad = []
for b in range(12):
    d = bytearray(g.data[b] if hasattr(g, "data") else open(f"{ir.ROOT}/regions/main_bank{b:X}_6000.bin", "rb").read())
    for (pb, pa), (isc, tb) in g.ptr.items():
        if pb != b or isc: continue
        w = g.word((pb, pa))
        if w >= 0x8000:
            if w in fixmap: n = fixmap[w]; d[pa - 0x6000:pa - 0x5FFE] = bytes([n >> 8, n & 255]); pat += 1
            elif (None, w) not in g.ins: bad.append((b, hex(pa), hex(w)))
        elif 0x1000 <= w < 0x6000 and cfg.reloc(w) != w: n = cfg.reloc(w); d[pa - 0x6000:pa - 0x5FFE] = bytes([n >> 8, n & 255]); pat += 1
    arc.append(bytes(d))
open(OUT + "arcbank.bin", "wb").write(b"".join(arc))
open(OUT + "tables.inc", "w").write("\n".join(D) + "\n"); open(OUT + "syms.inc", "w").write("\n".join(S) + "\n")
open(OUT + "report.txt", "w").write("\n".join(P.report) + "\n" + "\n".join(f"far {F(t)} {cname(t)} {w:.2f} size {size[find(t)]:.0f}" for t, w in far.most_common(60)) + "\n")
open(OUT + "segs.txt", "w").write("\n".join(map(str, tot))); json.dump({"fix": fixmap}, open(OUT + "maps.json", "w"))
if max(tot) > 16384: print("SEGMENT TOO LARGE")
print("세그먼트", tot, sum(tot), "프레임당 먼 호출", round(sum(far.values()), 1), "복사 뒤", round(left, 1), "복사", sum(map(len, clones.values())), "연결", len(thunks), "작은 것", len(small), "표", dsz, "뱅크 포인터 수정", pat, bad[:10])
