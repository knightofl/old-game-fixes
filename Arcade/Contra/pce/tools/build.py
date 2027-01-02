#!/usr/bin/env python3
"""pce/build/contra.pce (1 MB HuCard)를 만든다. ca65 / ld65 필요. 사용법: python3 -I pce/tools/build.py [gfx] [snd]"""
import os, re, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); G, B = P + "/gen", P + "/build"; os.makedirs(B, exist_ok=True); os.makedirs(G, exist_ok=True)
def run(*a):
    r = subprocess.run(a, capture_output=True, text=True)
    if r.returncode: sys.exit((r.stdout + r.stderr)[:6000])
    return r.stdout
py = lambda n: run(sys.executable, "-I", f"{P}/tools/{n}")
if "gfx" in sys.argv or not os.path.exists(G + "/gfx.inc"): print(py("make_gfx.py").strip())
if os.path.exists(P + "/tools/make_snd.py") and ("snd" in sys.argv or not os.path.exists(G + "/sound.bin")): print(py("make_snd.py").strip())
print(py("translate.py").strip())
rd = lambda n: open(f"{G}/{n}.bin", "rb").read() if os.path.exists(f"{G}/{n}.bin") else b"\xFF"
N = len(open(G + "/segs.txt").read().split()); pad = lambda d, n: d + b"\xFF" * (n - len(d))
font = rd("font") + rd("hudfont") + rd("sprpal") + rd("fontx") + rd("water")
blocks = [("ARCBANK", rd("arcbank")[:0x4000] + rd("arcbank")[0xA000:]), ("STRIPBANK", rd("strip")), ("PLOGBANK", rd("plog")), ("SLOTBANK", rd("slot")), ("PAIRBANK", rd("pair")), ("SCENEBANK", rd("scene")), ("PATBANK", rd("pat")),
          ("CDIRBANK", rd("celldir")), ("CELLBANK", rd("cells")), ("FONTBANK", font), ("SNDBANK", rd("sound"))]
bank = 4 + 2 * N; syms = {"TABBANK": 1, "NATIVEBANK": 2, "CODEBANK": 4, "SNDFX": 4 + 2 * N - 1}; data = b""
for n, d in blocks: syms[n] = bank; d = pad(d, -(-len(d) // 8192) * 8192); data += d; bank += len(d) // 8192
mem = [("B0", 0xE000, 0x2000), ("TAB", 0x8000, 0x2000), ("NAT", 0xA000, 0x4000)] + [(f"C{i}", 0xA000, 0x4000) for i in range(N)]
bss = [("BSS", 0x2A00, 0x200), ("BSS2", 0x2D00, 0x300), ("BSS3", 0x3E00, 0x200), ("BSS4", 0x302B, 0xD5), ("BSS5", 0x25D0, 0x30)]
cfg = "MEMORY { ZP: start=$0000,size=$2B,type=rw;" + "".join(f" M{n}: start=${s:04X},size=${z:X},type=rw;" for n, s, z in bss) + "\n"
cfg += "\n".join(f" {n}: start=${s:04X},size=${z:04X},file=%O,fill=yes,fillval=$FF;" for n, s, z in mem) + "\n}\nSEGMENTS { ZEROPAGE: load=ZP,type=zp;" + "".join(f" {n}: load=M{n},type=bss,optional=yes;" for n, *_ in bss) + "\n"
cfg += " KERNEL: load=B0,type=ro; VECTORS: load=B0,type=ro,start=$FFF6; TABLES: load=TAB,type=ro; NATIVE: load=NAT,type=ro;\n" + "".join(f" CODE{i}: load=C{i},type=ro;" for i in range(N))
cfg += "\n}\nSYMBOLS {" + " ".join(f"{k}: type=export,value={v};" for k, v in syms.items()) + "}\n"
open(B + "/pce.cfg", "w").write(cfg)
run("ca65", "-g", "-I", P + "/asm", "-I", G, "--bin-include-dir", G, "-o", B + "/main.o", "-l", B + "/main.lst", P + "/asm/main.s")
run("ld65", "-C", B + "/pce.cfg", "-o", B + "/code.bin", "-m", B + "/contra.map", "-Ln", B + "/contra.lbl", B + "/main.o")
code = bytearray(open(B + "/code.bin", "rb").read()); assert set(code[-8192:]) == {255}, "마지막 코드 세그먼트의 둘째 뱅크가 비어 있지 않다"
code[-8192:] = pad(rd("sndfx"), 8192)          # 효과음과 드럼의 스트림이 그 자리에 들어간다
rom = bytes(code) + data; print("쓴 뱅크", bank, "/ 128:", syms)
open(B + "/contra.pce", "wb").write(pad(rom, 1 << 20)); print(re.search(r"Segment list:.*?\n\n", open(B + "/contra.map").read(), re.S)[0])
if len(rom) > 1 << 20: print("ROM이 1 MB를 넘음:", len(rom) - (1 << 20))
