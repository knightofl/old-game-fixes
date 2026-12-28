#!/usr/bin/env python3
"""Build pce/build/ddragon.pce (1 MB HuCard) with ca65 / ld65. usage: python3 -I pce/tools/build.py [gfx] [snd]
fixed/pce/tools/build.py (link to this file) builds the version with corrected bugs into fixed/pce/build."""
import os, re, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); G, B = P + "/gen", P + "/build"; os.makedirs(B, exist_ok=True)
def run(*a):
    r = subprocess.run(a, capture_output=True, text=True)
    if r.returncode: sys.exit((r.stdout + r.stderr)[:6000])
    return r.stdout
py = lambda n: run(sys.executable, "-I", f"{P}/tools/{n}")
if "gfx" in sys.argv or not os.path.exists(G + "/gfx.inc"): py("make_gfx.py")
if "snd" in sys.argv or not os.path.exists(G + "/sound.bin"): py("make_snd.py")
print(py("translate.py").strip())
rd = lambda n: open(f"{G}/{n}.bin", "rb").read(); arc = lambda b: open(f"{os.path.dirname(P)}/regions/main_bank{b}_4000.bin", "rb").read()
N = len(open(G + "/segs.txt").read().split()); pad = lambda d, n: d + b"\xFF" * (n - len(d))
font = pad(rd("font"), 0x4C00) + rd("fontidx"); assert len(rd("font")) <= 0x4C00
title = pad(rd("title_pat"), 0x2800) + pad(rd("title_spr"), 0x3E00) + rd("title_map"); assert len(title) == 0x6600 + 1920
snd = rd("sound") if os.path.exists(G + "/sound.bin") else b"\xFF"
text = arc(5); assert text[0x21D4:0x21DF] == b"INSERT COIN"; text = text[:0x21D4] + b" PUSH RUN! " + text[0x21DF:]      # title page
blocks = [("ARCBANK", b"".join(arc(b) for b in range(5)) + text), ("BGTAB", rd("bg_tab")), ("BGIDX", rd("bg_idx")), ("BGBANK", rd("bg_pat")), ("CELLIX", rd("cellix")), ("CELLBANK", rd("cells")), ("POSEBANK", rd("pose")),
          ("FONTBANK", font), ("TITLEBANK", title), ("SNDBANK", snd)]
bank = 4 + 2 * N; syms = {"TABBANK": 1, "NATIVEBANK": 2, "CODEBANK": 4}; data = b""
for n, d in blocks: syms[n] = bank; d = pad(d, -(-len(d) // 8192) * 8192); data += d; bank += len(d) // 8192
mem = [("B0", 0xE000, 0x2000), ("TAB", 0x8000, 0x2000), ("NAT", 0xA000, 0x4000)] + [(f"C{i}", 0xA000, 0x4000) for i in range(N)]
cfg = "MEMORY { ZP: start=$00D0,size=$30,type=rw; BS1: start=$3380,size=$480,type=rw; BS2: start=$2F00,size=$100,type=rw; BS3: start=$3180,size=$80,type=rw;\n"
cfg += "\n".join(f" {n}: start=${s:04X},size=${z:04X},file=%O,fill=yes,fillval=$FF;" for n, s, z in mem) + "\n}\nSEGMENTS { ZEROPAGE: load=ZP,type=zp; BSS: load=BS1,type=bss; BSS2: load=BS2,type=bss; BSS3: load=BS3,type=bss;\n"
cfg += " KERNEL: load=B0,type=ro; VECTORS: load=B0,type=ro,start=$FFF6; TABLES: load=TAB,type=ro; NATIVE: load=NAT,type=ro,align=$100;\n" + "".join(f" CODE{i}: load=C{i},type=ro;" for i in range(N))
cfg += "\n}\nSYMBOLS {" + " ".join(f"{k}: type=export,value={v};" for k, v in syms.items()) + "}\n"
open(B + "/pce.cfg", "w").write(cfg)
FIXED = ["-D", "FIXED=1"] if os.path.exists(P + "/../bugfix.mark") else []       # work folder of tools/make_fixed.py
run("ca65", *FIXED, "-g", "-I", P + "/asm", "-I", G, "--bin-include-dir", G, "-o", B + "/main.o", "-l", B + "/main.lst", P + "/asm/main.s")
run("ld65", "-C", B + "/pce.cfg", "-o", B + "/code.bin", "-m", B + "/ddragon.map", "-Ln", B + "/ddragon.lbl", B + "/main.o")
rom = open(B + "/code.bin", "rb").read() + data; print("banks used", bank, "of 128:", {k: v for k, v in syms.items()})
open(B + "/ddragon.pce", "wb").write(pad(rom, 1 << 20)); print(re.search(r"Segment list:.*?\n\n", open(B + "/ddragon.map").read(), re.S)[0])
if len(rom) > 1 << 20: print("TOO LARGE", len(rom) - (1 << 20))
