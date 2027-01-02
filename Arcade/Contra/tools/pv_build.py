#!/usr/bin/env python3
"""Compile the pseudocode of the main CPU (analysis/pseudocode/0[1-7]*.c) so that it runs on a 6809 memory image. First step of the pseudocode check, see tools/pv.py.
Variables and ROM tables become linker symbols inside one block `mem` (64 KB address space, then 12 banks of 8 KB); u16/s16 are big endian; stored pointers are 16 bit."""
import glob, os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, ROOT + "/tools"); W = ROOT + "/runtime/pv"; S = ROOT + "/tools/pv"
import asm6809
BANK = {}; sym = {}
asm6809.assemble(ROOT + "/src/main/main.asm", sym)
for f in glob.glob(ROOT + "/src/main/bank*.asm"):
    b = int(re.match(r"bank(\w)[_.]", os.path.basename(f))[1], 16)
    for l in open(f):
        m = re.match(r"([A-Za-z_]\w*)", l)
        if m: BANK[m[1]] = b
def place(n):
    if n not in sym: return None
    a = sym[n]; return a if not 0x6000 <= a < 0x8000 else 0x10000 + BANK[n] * 0x2000 + a - 0x6000 if n in BANK else a
extra = {}
if os.path.exists(S + "/extra.txt"):
    for l in open(S + "/extra.txt"):
        p = l.split("#")[0].split()
        if len(p) == 2: extra[p[0]] = p[1]
def fixups(name, t):
    for l in open(S + "/subst.txt") if os.path.exists(S + "/subst.txt") else []:
        l = l.rstrip("\n")
        if not l or l[0] == "#": continue
        f, a, b = l.split("\t"); 
        if re.match(f, name): t = re.sub(a, b, t, flags=re.M)
    return t
PT = {"enemies": 0x19C0, "enemies_chip1": 0x1AE0, "soldiers": 0x1660, "p1_shots": 0x1390, "enemy_shots_last4": 0x1600, "boss_mid": 0x1D50, "boss_obj": 0x1D50, "group1_rec": 0x1930, "group2_rec": 0x1978}
def externs(t):
    """extern variables: one per line; pointers become p16<>"""
    def one(m):
        body = re.sub(r"/\*.*?\*/", "", m[1], flags=re.S)
        if re.match(r"obj \w", body): OBJV.update(re.findall(r"\b(\w+)\s*(?=,|\[|$)", body))
        if "(" in body or "{" in body or "<" in body or "*" not in body: return m[0]
        k = re.match(r"((?:const |volatile |struct )*\w+)\s*(.*)$", body, re.S); ty, out = k[1], []
        for d in re.split(r",(?![^\[]*\])", k[2]):
            d = d.strip(); st = re.match(r"((?:\*\s*(?:const)?\s*)*)(\w+)(.*)$", d, re.S); n = st[1].count("*"); T = ty
            if n and st[2] in PT and ty == "obj": out.append(f"static obj *const {st[2]} = (obj *)(mem + 0x{PT[st[2]] - 16:X});"); continue
            for _ in range(n): T = f"p16<{T}>"
            out.append(f"extern {T} {st[2]}{st[3]};")
        return " ".join(out) + "\n" * m[0].count("\n")
    return re.sub(r"\bextern ([^;]*);", one, t)
OBJV = set()    # records: the 6809 address is the middle
objs, bad = [], 0
os.makedirs(W + "/cc", exist_ok=True)
open(W + "/cc/contra.h", "w").write(fixups("contra.h", open(ROOT + "/analysis/pseudocode/contra.h").read()).replace("#include <stdint.h>", '#include "be.h"').replace("typedef uint8_t u8; typedef int8_t s8; typedef uint16_t u16; typedef int16_t s16; typedef uint32_t u32;", ""))
files = [f for f in sorted(glob.glob(ROOT + "/analysis/pseudocode/0[1-7]*.c")) if len(sys.argv) < 2 or os.path.basename(f)[:-2] in sys.argv[1:]]
for f in files:
    n = os.path.basename(f)[:-2]; t = open(f).read(); t = externs(fixups(n, t))
    t = re.sub(r"\bstatic (?=void |bool |u8 |s8 |u16 |s16 |int |obj |const |inline |struct )(?![^;{=(]*\b(?:word|dead|half|contact_on|contact_off)\()(?=[^;{=]*\()", "", t, flags=re.M)                     # functions of all files must be callable from the test
    t = re.sub(r"^static (?=const|struct|void \(\*|u8|obj|bool)", "", t, flags=re.M) if False else t
    open(f"{W}/cc/{n}.cpp", "w").write('#include "be.h"\nextern "C" {\n#line 1 "' + n + '.c"\n' + t + "\n}\n")
    r = subprocess.run(["clang++", "-std=c++20", "-O0", "-g", "-w", "-fpermissive", "-fno-strict-aliasing", "-ferror-limit=400", "-I" + W, "-I" + S, "-I" + W + "/cc", *(["-Dgoto_ok"] if 0 else []), "-c", f"{W}/cc/{n}.cpp", "-o", f"{W}/cc/{n}.o"], capture_output=True, text=True)
    e = re.findall(r"^(\S+?:\d+):\d+: error: (.*)$", r.stderr, re.M)
    print(n, "errors", len(e)); bad += len(e)
    for a, b in e[:int(os.environ.get("NE", 12))]: print("   ", a, b[:190])
    if not r.returncode: objs.append(f"{W}/cc/{n}.o")
und, dfn = set(), {}
for o in objs:
    for l in subprocess.run(["nm", o], capture_output=True, text=True).stdout.split("\n"):
        p = l.split()
        if len(p) == 2 and p[0] == "U": und.add(p[1])
        elif len(p) == 3 and p[1] in "TDSC": dfn.setdefault(p[2], []).append(os.path.basename(o))
r = subprocess.run(["clang++", "-std=c++20", "-O1", "-w", "-I" + W, "-I" + S, "-I" + W + "/cc", "-c", S + "/support.cpp", "-o", W + "/cc/support.o"], capture_output=True, text=True)
if r.returncode: print(r.stderr[:1500])
for l in subprocess.run(["nm", W + "/cc/support.o"], capture_output=True, text=True).stdout.split("\n"):
    p = l.split()
    if len(p) == 3 and p[1] in "TDSC": dfn[p[2]] = ["support.o"]
    elif len(p) == 2 and p[0] == "U": und.add(p[1])
print("defined twice:", {k: v for k, v in dfn.items() if len(v) > 1})
sysl = {l.strip() for l in open(S + "/syslibs.txt")} if os.path.exists(S + "/syslibs.txt") else set()
s = [".globl _mem", ".zerofill __DATA,__common,_mem,0x28000,12"] ; miss = []
for u in sorted(und - set(dfn)):
    n = u[1:]
    if n in extra: s += [f".globl {u}", f".set {u}, _mem+{extra[n]}"]
    elif place(n) is not None: s += [f".globl {u}", f".set {u}, _mem+0x{place(n) - 16 * (n in OBJV):X}"]
    elif not u.startswith("__Z") and u != "_mem": miss.append(n)
open(W + "/syms.s", "w").write("\n".join(s) + "\n"); open(W + "/missing.txt", "w").write("\n".join(miss)); print("without address:", len(miss), " ".join(miss))
sys.exit(bad != 0)
