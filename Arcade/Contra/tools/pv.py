#!/usr/bin/env python3
"""Check the pseudocode of the main CPU by running it. Steps: tools/pv_build.py, traces (tools/mame/pvtrace.lua, runtime/pv/traces.sh), then this.
usage: pv.py [-v] [NAME,..]     Every recorded call is replayed: memory before -> compiled function -> compare $0C00-$5FFF with the memory after the original routine.
The registers for the parameters and for the result are found by trying (the combination that fits most calls); reported in runtime/pv/result.txt: file|function|calls|right|calls that change memory|registers|result|differing addresses"""
import glob, os, re, subprocess, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); W = ROOT + "/runtime/pv"; S = ROOT + "/tools/pv"; args = [a for a in sys.argv[1:] if a[0] != "-"]
rows = [l.rstrip("\n").split("|") for l in open(W + "/funcs.txt")]; by = {}; seen = set(); T = []
def kind(p):
    p = re.sub(r"\b(const|volatile|struct)\b", "", p).strip(); 
    if "*" in p or "[" in p: return 0 if p.startswith("obj") else 1
    return 3 if re.match(r"[us]16", p) else 2
for f, name, ret, a, b, ad in rows:
    if (f, name) in seen or ret.startswith("_Noreturn"): continue
    seen.add((f, name)); ps = [] if a.strip() in ("", "void") else [p.strip() for p in a.split(",")]; r = 0 if "void" in ret and "*" not in ret else 1 if "bool" in ret else (4 if "obj" in ret else 5) if "*" in ret else 3 if "16" in ret else 2
    ty = [re.sub(r"\[.*?\]", "", re.sub(r"\b\w+(\[.*)?$", "", p)) + ("*" if "[" in p else "") for p in ps]
    if any(re.search(r"layer|plr_limits|coin_slot|offs|gen_rec|death|\*\*|\*const|name_rec|s16 \*|bool \*|\]\[", p) for p in ps): continue
    call = f"{name}({', '.join(f'({t})a[{i}]' for i, t in enumerate(ty))})"
    by.setdefault(f, []).append(f"static long pv_{name}(const long *a) {{ {call + '; return 0;' if r == 0 else 'return (long)(int)' + call + ';' if r in (1, 2, 3) else 'return (long)' + call + ';'} }}")
    T.append((f, name, b, ad, ps, r))
open(W + "/pv.h", "w").write("#pragma once\nstruct Test { const char *file, *name; int bank, addr, n, kind[6], ret; long (*call)(const long *); };\nextern Test tests[]; extern int ntests;\n")
def pre(f): return open(f"{W}/cc/{f}.cpp").read().split("//PVTEST")[0].rstrip()
E_ = ""
objs = []
for f in by:
    t = pre(f); src = t + "\n//PVTEST\n" + '#include "pv.h"\n' + "\n".join(by[f]) + f"\nextern const Test tests_{f}[] = {{\n" + "\n".join(f'{{"{f}", "{n}", {-1 if b == "-" else int(b, 16)}, 0x{ad}, {len(ps)}, {{{",".join(str(kind(p)) for p in ps) or 0}}}, {r}, pv_{n}}},' for g, n, b, ad, ps, r in T if g == f) + "\n};\n" + f"extern const int n_{f} = sizeof tests_{f} / sizeof *tests_{f};\n"
    open(f"{W}/cc/{f}_t.cpp", "w").write(src); o = f"{W}/cc/{f}_t.o"; objs.append(o)
    r = subprocess.run(["clang++", "-std=c++20", "-O1", "-g", "-w", "-fpermissive", "-fno-strict-aliasing", "-I" + W, "-I" + S, "-I" + W + "/cc", "-c", f"{W}/cc/{f}_t.cpp", "-o", o], capture_output=True, text=True)
    if r.returncode: print(f, r.stderr[:1500]); sys.exit(1)
open(W + "/all.cpp", "w").write('#include "pv.h"\n#include <vector>\n' + "\n".join(f"extern const Test tests_{f}[]; extern const int n_{f};" for f in by) + "\nstatic Test T[2000]; Test tests[2000]; int ntests; static int init = [] { " + " ".join(f"for (int i = 0; i < n_{f}; i++) tests[ntests++] = tests_{f}[i];" for f in by) + " return 0; }();\n")
fx = {ad: n for f, n, ret, a, b, ad in rows if b == "-" and not ret.startswith("_Noreturn")}
open(W + "/fns.cpp", "w").write('#include <cstdint>\nextern "C" { void unsupported(void);\n' + "\n".join(f"void {n}(void);" for n in sorted(set(fx.values()))) + "\nvoid *fn_at(uint16_t a) { switch (a) {\n" + "\n".join(f"case 0x{a}: return (void *){n};" for a, n in fx.items()) + "\n} unsupported(); return 0; } }\n")
r = subprocess.run(["clang++", "-std=c++20", "-O1", "-w", "-I" + W, "-I" + S, "-I" + W + "/cc", "-o", W + "/pv", S + "/driver.cpp", W + "/fns.cpp", W + "/all.cpp", S + "/support.cpp", W + "/syms.s"] + objs, capture_output=True, text=True)
if r.returncode: print(r.stderr[:3000]); sys.exit(1)
env = dict(os.environ); 
if args: env["ONLY"] = args[0]
if "-v" in sys.argv: env["V"] = "1"
o = subprocess.run([W + "/pv", ROOT + "/roms/633i02.17a", ROOT + "/roms/633m03.18a"] + sorted(glob.glob(W + "/*.trc")), cwd=W, env=env, capture_output=True, text=True); print(o.stderr[:500])
if args: print(o.stdout); sys.exit()
open(W + "/result.txt", "w").write(o.stdout); R = [l.split("|") for l in o.stdout.split("\n") if l]; tested = [x for x in R if x[2] != "0"]; full = [x for x in tested if x[2] == x[3]]
print("functions", len(R), "with recorded calls", len(tested), "all calls right", len(full), "| calls", sum(int(x[2]) for x in tested), "right", sum(int(x[3]) for x in tested), "exit", o.returncode)
