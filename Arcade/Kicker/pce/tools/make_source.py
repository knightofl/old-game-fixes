#!/usr/bin/env python3
"""Disassemble the finished PC Engine ROM into a commented source tree that ca65 / ld65 turn back into the identical ROM.

usage: python3 pce/tools/make_source.py [original]     pce/src (from pce/build) or pce/src_orig (from pce/build_orig)
Every instruction is decoded from the ROM bytes; the linker's debug file tells where code and data lie and gives the names, the arcade
source gives the explanations. Decoded and written instruction are compared, then the new source is assembled and compared with the ROM.
"""
import os, re, shutil, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ORIG = "original" in sys.argv[1:]
B, OUT = P + ("/build_orig" if ORIG else "/build"), P + ("/src_orig" if ORIG else "/src")
ARC = P + ("/../src" if ORIG else "/../build_fix/flame-score/src")
rom = open(B + "/shaolin.pce", "rb").read(); T = P + "/../runtime/dbg"; os.makedirs(T, exist_ok=True)
subprocess.run(["ld65", "-C", B + "/pce.cfg", "-o", T + "/t.pce", "--dbgfile", T + "/t.dbg", B + "/main.o"], check=True)
assert open(T + "/t.pce", "rb").read() == rom, "pce/build is not up to date"

# ---- HuC6280 instruction set
OPS = """brk|ora izx|sxy|st0 imm|tsb zp|ora zp|asl zp|rmb0 zp|php|ora imm|asl acc|-|tsb abs|ora abs|asl abs|bbr0 zr
bpl rel|ora izy|ora izp|st1 imm|trb zp|ora zpx|asl zpx|rmb1 zp|clc|ora aby|inc acc|-|trb abs|ora abx|asl abx|bbr1 zr
jsr abs|and izx|sax|st2 imm|bit zp|and zp|rol zp|rmb2 zp|plp|and imm|rol acc|-|bit abs|and abs|rol abs|bbr2 zr
bmi rel|and izy|and izp|-|bit zpx|and zpx|rol zpx|rmb3 zp|sec|and aby|dec acc|-|bit abx|and abx|rol abx|bbr3 zr
rti|eor izx|say|tma imm|bsr rel|eor zp|lsr zp|rmb4 zp|pha|eor imm|lsr acc|-|jmp abs|eor abs|lsr abs|bbr4 zr
bvc rel|eor izy|eor izp|tam imm|csl|eor zpx|lsr zpx|rmb5 zp|cli|eor aby|phy|-|-|eor abx|lsr abx|bbr5 zr
rts|adc izx|cla|-|stz zp|adc zp|ror zp|rmb6 zp|pla|adc imm|ror acc|-|jmp ind|adc abs|ror abs|bbr6 zr
bvs rel|adc izy|adc izp|tii blk|stz zpx|adc zpx|ror zpx|rmb7 zp|sei|adc aby|ply|-|jmp iax|adc abx|ror abx|bbr7 zr
bra rel|sta izx|clx|tst izp_|sty zp|sta zp|stx zp|smb0 zp|dey|bit imm|txa|-|sty abs|sta abs|stx abs|bbs0 zr
bcc rel|sta izy|sta izp|tst iab|sty zpx|sta zpx|stx zpy|smb1 zp|tya|sta aby|txs|-|stz abs|sta abx|stz abx|bbs1 zr
ldy imm|lda izx|ldx imm|tst izx_|ldy zp|lda zp|ldx zp|smb2 zp|tay|lda imm|tax|-|ldy abs|lda abs|ldx abs|bbs2 zr
bcs rel|lda izy|lda izp|tst iax_|ldy zpx|lda zpx|ldx zpy|smb3 zp|clv|lda aby|tsx|-|ldy abx|lda abx|ldx aby|bbs3 zr
cpy imm|cmp izx|cly|tdd blk|cpy zp|cmp zp|dec zp|smb4 zp|iny|cmp imm|dex|-|cpy abs|cmp abs|dec abs|bbs4 zr
bne rel|cmp izy|cmp izp|tin blk|csh|cmp zpx|dec zpx|smb5 zp|cld|cmp aby|phx|-|-|cmp abx|dec abx|bbs5 zr
cpx imm|sbc izx|-|tia blk|cpx zp|sbc zp|inc zp|smb6 zp|inx|sbc imm|nop|-|cpx abs|sbc abs|inc abs|bbs6 zr
beq rel|sbc izy|sbc izp|tai blk|set|sbc zpx|inc zpx|smb7 zp|sed|sbc aby|plx|-|-|sbc abx|inc abx|bbs7 zr"""
OPS = [(o.split() + [""])[:2] for r in OPS.split("\n") for o in r.split("|")]; assert len(OPS) == 256
LEN = {"": 1, "acc": 1, "abs": 3, "abx": 3, "aby": 3, "ind": 3, "iax": 3, "zr": 3, "blk": 7, "izp_": 3, "izx_": 3, "iab": 4, "iax_": 4}
FORM = {"acc": "a", "imm": "#{}", "zp": "{}", "zpx": "{},x", "zpy": "{},y", "izx": "({},x)", "izy": "({}),y", "izp": "({})", "abs": "{}", "abx": "{},x", "aby": "{},y", "ind": "({})", "iax": "({},x)"}
MNEM = {o for o, _ in OPS} - {"-"}

# ---- debug file
rec = {}
for l in open(T + "/t.dbg"):
    k, r = l.rstrip("\n").split("\t"); rec.setdefault(k, []).append({a: b.strip('"') for a, b in re.findall(r'(\w+)=("[^"]*"|[^,]*)', r)})
files = {f["id"]: f["name"] for f in rec["file"]}; text = {i: open(n).read().split("\n") for i, n in files.items() if n.endswith((".s", ".inc"))}
num = lambda s: int(s, 0)
START = {"KERNEL": 0, "VECTORS": 0x1FF6, "GAME": 0x2000, "TILES": 0xC000, "SPRITES": 0x10000, "MISC": 0x18000, "SOUND": 0x1C000, "MAPS": 0x1E000}
segs = {s["id"]: (s["name"], num(s["start"]), num(s["size"])) for s in rec["seg"]}
spans = {s["id"]: (s["seg"], num(s["start"]), num(s["size"])) for s in rec["span"]}
ISLOCAL = re.compile(r"@|L\d+_$|loc_[0-9A-F]{4}$|vput_go$")
labels, equ, named, any_ = {}, {}, {}, {}                 # labels[seg][address] = names
for s in rec["sym"]:
    if s["type"] == "imp": continue
    v = num(s["val"]); sg = segs[s["seg"]][0] if "seg" in s else None; n = s["name"]
    if sg in START:
        if ISLOCAL.match(n): any_[(sg, n)] = v
        else: labels.setdefault(sg, {}).setdefault(v, []).append(n); named[n] = (sg, v)
    else: equ[n] = v
def space(sg, a):                                           # segment that address a belongs to when code of segment sg uses it
    if a >= 0xE000: return "VECTORS" if a >= 0xFFF6 else "KERNEL"
    if a >= 0xC000 and sg in ("SOUND", "MAPS"): return sg
    return "GAME" if a >= 0x4000 else None
auto = {}
def lab(sg, a):
    s = space(sg, a)
    if a in labels.get(s, {}): return labels[s][a][0]
    n = ("snd_" if s == "SOUND" else "loc_") + f"{a:04X}"; auto.setdefault(s, {})[a] = n; return n
HW = [m for m in re.findall(r"^(\w+)\s*=\s*\$(\w+)", open(P + "/asm/hw.inc").read(), re.M)]
IO = {int(v, 16): n for n, v in HW if not n.startswith("VR_") and n != "BIAS"}; HWN = {n for n, _ in HW}
ZP = {v: n for n, v in sorted(equ.items(), reverse=True) if n not in HWN and v < 0x100}
RAM = {v: n for n, v in sorted(equ.items(), reverse=True) if n not in HWN and 0x2000 <= v < 0x4000}
ZPN = {n for n in equ if n not in HWN and equ[n] < 0x100}
def zp(v): return ZP.get(v) or (ZP[v - 1] + "+1" if v - 1 in ZP else f"${v:02X}")
def ab(v, sg, op):
    if v < 0x2000: return "a:" + IO.get(v, f"${v:04X}")
    if 0x2000 <= v < 0x2100: return zp(v - 0x2000) + "+$2000"
    if v < 0x4000: return RAM.get(v) or (RAM[v - 1] + "+1" if v - 1 in RAM else f"${v:04X}")
    return lab(sg, v)
def decode(b, a, sg):
    op, mode = OPS[b[0]]; n = LEN.get(mode, 2); w = b[1] | b[2] << 8 if n > 2 else 0
    if mode == "": t = ""
    elif mode == "rel": t = lab(sg, a + 2 + (b[1] ^ 128) - 128)
    elif mode == "zr": t = f"{zp(b[1])},{lab(sg, a + 3 + (b[2] ^ 128) - 128)}"
    elif mode == "blk": t = f"{ab(w, sg, op)},{ab(b[3] | b[4] << 8, sg, op).replace('a:', '')},${b[5] | b[6] << 8:04X}"
    elif mode in ("izp_", "izx_"): t = f"#${b[1]:02X},{zp(b[2])}" + (",x" if mode == "izx_" else "")
    elif mode in ("iab", "iax_"): t = f"#${b[1]:02X},{ab(b[2] | b[3] << 8, sg, op)}" + (",x" if mode == "iax_" else "")
    elif mode == "imm": t = f"#${b[1]:02X}"
    elif n == 3: t = FORM[mode].format(ab(w, sg, op))
    elif mode == "acc": t = "a"
    else: t = FORM[mode].format(zp(b[1]))
    return op, mode, n, t

# ---- explanations of the arcade source: comment block above a label, remark behind an instruction or label
head, remark = {}, {}
for f in sorted(os.listdir(ARC)):
    block = []
    for l in open(f"{ARC}/{f}"):
        l = l.rstrip()
        if l.startswith("*"):
            if " starts at $" not in l: block.append(l[1:].strip())
            continue
        if not l: continue
        m = re.match(r"([A-Za-z_]\w*)\s*(.*)", l)
        if m and " EQU " in l:
            if ";" in l: remark[m[1]] = l.split(";", 1)[1].strip()
        elif m and block and m[1] not in head: head[m[1]] = block
        x = re.search(r"; ([0-9A-F]{4})\b(?: ([0-9a-f]+)\b)?\s*(.*)$", l)
        if x and x[3]: remark[int(x[1], 16)] = x[3]
        block = []

# ---- pieces: (segment, address, size, file, line)
items = {}
for l in rec["line"]:
    if l.get("type", "0") != "0" or "span" not in l: continue
    ids = l["span"].split("+")
    for i in ids:
        sid, st, sz = spans[i]; sg, base, _ = segs[sid]
        if sg in START and sz: items.setdefault(sg, {})[st] = (sz, l["file"], int(l["line"]) - 1, len(ids) > 1)
def strip(l):
    q, o = False, ""
    for c in l:
        if c == '"': q = not q
        if c == ";" and not q: break
        o += c
    return o.strip()
NAMES = {"main.s": "kernel", "psg.s": "sound_chip"}
def modname(sg, f, seen):
    n = os.path.basename(files[f]); n = NAMES.get(n) or {"C": "", "D": "data_"}[n[0]] + n[1:-4]
    n = {"VECTORS": "vectors", "TILES": "gfx_tiles", "SPRITES": "gfx_sprites", "MISC": "gfx_misc", "data_maps": "data_stage_maps", "data_main": "data_main"}.get(sg if sg in ("VECTORS", "TILES", "SPRITES", "MISC") else n, n)
    if n == "req": n = "requests"
    if n == "kernel" and sg != "KERNEL": n = "kernel_" + sg.lower()
    if sg == "KERNEL" and n in seen: return {"kernel": "kernel_mirror_tables"}.get(n, n) if "kernel_mirror_tables" not in seen else "kernel_palette_table"
    k = n; c = 2
    while k in seen: k = f"{n}_{c}"; c += 1
    return k

stat = dict(ins=0, sym=0, data=0); mism = []
def fix(t, sg):                                              # local names in an operand -> address names
    def r(m):
        n = m[0]
        if (sg, n) in any_: return lab(sg, any_[(sg, n)])
        for s in START:
            if (s, n) in any_: return lab(s, any_[(s, n)])
        return n
    m = re.match(r"#<\((\$[0-9A-F]{1,2}|\d+)\)$", t)
    if m and (m[1][0] == "$" or int(m[1]) < 256): t = "#" + m[1]
    return re.sub(r"@\w+|\b(?:L\d+_|loc_[0-9A-F]{4}|vput_go)\b", r, t)
def build():
    """one pass; run twice so that all generated labels are known"""
    out, seen = [], set()
    for sg in START:
        base = [s for s in segs.values() if s[0] == sg][0]; cur = None; it = items[sg]; a = 0; body = None
        while a < base[2]:
            if a not in it:                                    # alignment
                e = a
                while e < base[2] and e not in it: e += 1
                if e - a: body.append(f"        .res {e - a},${rom[START[sg] + a]:02X}"); a = e; continue
            sz, f, ln, multi = it[a]; at = base[1] + a; off = START[sg] + a
            if f != cur:
                n = modname(sg, f, seen); seen.add(n); body = []; out.append((sg, n, body, at)); cur = f; prev = max(ln - 1, -1)
                while prev >= 0 and (not strip(text[f][prev]) or strip(text[f][prev]).endswith(":") and " " not in strip(text[f][prev])): prev -= 1
            L = text[f]; note, own = None, []
            for k in range(prev + 1, ln) if ln > prev else ():
                c = L[k].strip(); m = re.match(r"; ([0-9A-F]{4}) (.*)", c)
                if m:
                    if note: own.append(note)
                    note = (m[1], m[2].strip())
                elif c.startswith(";"): own.append(c)
                elif strip(c) == "" and ";" in c: own.append(c)
            prev = max(prev, ln)
            line = L[ln]; st = strip(line); lm = re.match(r"(@?\w*:)\s*(.*)", st)
            stmt = lm[2] if lm else st; tail = line[len(line.rstrip()) if ";" not in line else line.index(";"):].strip("; ") if '"' not in line else ""
            names = labels.get(sg, {}).get(at, [])
            for o in own: body.append("        ; " + f"{o[0]} {o[1]}  (no code needed here)" if isinstance(o, tuple) else o)
            for n in names:
                if n in head: body += [""] + ["; " + x for x in head[n]]
                elif names[0] == n and sg != "KERNEL" and OPS and stmt and stmt.split()[0] in MNEM and body and body[-1] != "": pass
                body.append(n + ":")
            if not names and at in auto.get(sg, {}): body.append(auto[sg][at] + ":")
            w = stmt.split()[0] if stmt else ""
            rem = f"{note[0]} {note[1]}" + ("   ; " + remark[int(note[0], 16)] if int(note[0], 16) in remark else "") if note else tail
            if w and w[0] != "." :
                p, single = 0, w.lower() in MNEM and w[0] != "."
                while p < sz:
                    b = rom[off + p:off + p + 7]; pa = at + p
                    if p and (pa in labels.get(sg, {}) or pa in auto.get(sg, {})): body += [n + ":" for n in labels.get(sg, {}).get(pa, [auto.get(sg, {}).get(pa)])]
                    op, mode, n, t = decode(b, pa, sg)
                    if single:
                        assert n == sz, (sg, hex(pa), line)
                        if w.lower() != op: mism.append((hex(pa), line, op))
                        src = stmt[len(w):].strip()
                        if mode not in ("rel", "zr", "", "acc") and ":+" not in src and ":-" not in src: t = fix(src, sg); stat["sym"] += 1
                    body.append(f"        {op:4}{' ' + t if t else '':32} ; {pa:04X} {b[:n].hex(' ').upper():20}" + (" " + rem if rem else "")); rem = ""; p += n; stat["ins"] += 1
                assert p == sz, line
            elif w == ".incbin":
                body.append(f"        {fix(stmt, sg)}   ; {at:04X}, {sz} bytes" + (" " + tail if tail else ""))
            elif multi or w not in (".byte", ".word", ".dbyt", ".res"):
                body.append("        .byte " + ",".join(f"${x:02X}" for x in rom[off:off + sz]).ljust(24) + f" ; {at:04X}" + (" " + tail if tail else ""))
            else: body.append(f"        {fix(stmt, sg):36} ; {at:04X}" + (" " + tail if tail else "")); stat["data"] += sz
            a += sz
        body += [n + ":" for n in labels.get(sg, {}).get(base[1] + base[2], [])]
    return out
build(); stat = dict(ins=0, sym=0, data=0); mism = []; out = build()
assert not mism, mism[:5]

# ---- files
shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT + "/gfx")
for b in ("tiles sprites palettes flips variants bathi fliptab perlo perhi").split(): shutil.copy(f"{B}/{b}.bin", OUT + "/gfx/")
WHERE = {"KERNEL": "bank 0, always at $E000", "VECTORS": "bank 0", "GAME": "banks 1-5 at $4000-$DFFF", "TILES": "banks 6-7", "SPRITES": "banks 8-11", "MISC": "banks 12-13", "SOUND": "bank 14, switched to $C000 by the timer interrupt", "MAPS": "bank 15, switched to $C000 while a stage is drawn"}
for sg, n, body, at in out:
    while body and not body[0]: body.pop(0)
    open(f"{OUT}/{n}.asm", "w").write(f"; {n} - {WHERE[sg]}, starts at ${at:04X}\n        .segment \"{sg}\"\n\n" + "\n".join(x.rstrip() for x in body) + "\n")
main_s = open(P + "/asm/main.s").read(); zc = dict(re.findall(r"^(\w+):\s*\.res \d+[ \t]*;[ \t]*(.*)$", main_s, re.M))
used = "\n".join("\n".join(b) for _, _, b, _ in out)
with open(OUT + "/ram.inc", "w") as f:
    f.write("; Variables. Zero page ($2000-$20FF of the CPU) first, then work RAM; $2800-$3FFF keeps the addresses of the arcade board.\n"
            "; rB, rRX.. stand for the 6809 registers B, X, Y, U of the game, sB, sRX.. for those of the sound driver (timer interrupt).\n"
            "; rRX, rRY, rRU hold the 6809 pointer minus $50, so that the 6809 offsets -$10..$1F become Y = $40..$6F.\n")
    for n, v in sorted(((n, v) for n, v in equ.items() if n not in HWN and (v < 0x100 or 0x2000 <= v < 0x4000) and re.search(rf"\b{n}\b", used)), key=lambda x: (x[1], x[0])):
        c = zc.get(n) or remark.get(n, ""); f.write(((f"{n:24}= ${v:0{2 if v < 256 else 4}X}").ljust(34) + ("; " + c if c else "")).rstrip() + "\n")
BANKS = "".join(f"{n:9}= {v}\n" for n, v in (("MAINBANK", 1), ("TILEBANK", 6), ("SPRBANK", 8), ("MISCBANK", 12), ("SOUNDBANK", 14), ("MAPBANK", 15)))
hw = open(P + "/asm/hw.inc").read(); open(OUT + "/hw.inc", "w").write(re.sub(r"^\.macro.*?^\.endmacro[^\n]*\n?", "", hw, flags=re.S | re.M).rstrip() + "\n; ROM banks\n" + BANKS)
others = {n: v for n, v in equ.items() if n not in HWN and not (v < 0x100 or 0x2000 <= v < 0x4000) and re.search(rf"\b{n}\b", used)}
with open(OUT + "/shaolin.asm", "w") as f:
    f.write("; Shao-lin's Road for the PC Engine: complete source. Build: sh build.sh (ca65 / ld65 of cc65)\n        .setcpu \"HuC6280\"\n        .include \"hw.inc\"\n        .include \"ram.inc\"\n")
    f.write("".join(f"{n} = ${v:04X}\n" for n, v in others.items()) + "".join(f"        .include \"{n}.asm\"\n" for _, n, _, _ in out))
cfg = open(B + "/pce.cfg").read()
for x in (" ZP: start=$0000,size=$100,type=rw;", " BSS: start=$2200,size=$600,type=rw;", " ZEROPAGE: load=ZP,type=zp;", " BSS: load=BSS,type=bss,define=yes;"): assert x in cfg, x; cfg = cfg.replace(x, "")
cfg = re.sub(r"SYMBOLS.*", "", cfg, flags=re.S)
open(OUT + "/shaolin.cfg", "w").write(cfg)
open(OUT + "/build.sh", "w").write("""#!/bin/sh
# assembles shaolin.pce in this folder and compares its checksum with the ROM this source was made from
cd "$(dirname "$0")" || exit 1
ca65 --bin-include-dir gfx -o shaolin.o shaolin.asm && ld65 -C shaolin.cfg -o shaolin.pce shaolin.o && rm shaolin.o || exit 1
shasum -a 256 -c shaolin.sha256
"""); os.chmod(OUT + "/build.sh", 0o755)
shutil.copy(P + "/tools/src_readme.txt", OUT + "/README.md")
import hashlib; open(OUT + "/shaolin.sha256", "w").write(hashlib.sha256(rom).hexdigest() + "  shaolin.pce\n")
r = subprocess.run(["sh", OUT + "/build.sh"], capture_output=True, text=True); print(r.stdout, r.stderr[:3000])
print("instructions", stat["ins"], "data bytes in tables", stat["data"], "files", len(out), "| identical:", os.path.exists(OUT + "/shaolin.pce") and open(OUT + "/shaolin.pce", "rb").read() == rom)
sys.exit(r.returncode)
