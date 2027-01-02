#!/usr/bin/env python3
"""pce/build/mikie.pce와 mikiej.pce(신입사원 석돌이 = 新入社員とおるくん)를 만든다. 256 KB HuCard. ca65 / ld65 필요. 사용법: python3 -I pce/tools/build.py [gfx] [game]
중간 파일과 이름표(mikie.lbl)는 pce/gen/세트에 둔다.
gfx = 그림을 다시 바꾼다, game = 6809 코드를 다시 옮긴다(tools/config.py나 주석을 고쳤을 때)"""
import os, re, shutil, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ROOT = os.path.dirname(P); G, OUT = P + "/gen", P + "/build"; os.makedirs(OUT, exist_ok=True); os.makedirs(G, exist_ok=True)
def run(*a):
    r = subprocess.run(a, capture_output=True, text=True)
    if r.returncode: sys.exit((r.stdout + r.stderr)[:6000])
    return r.stdout
py = lambda n, *a: run(sys.executable, "-I", "-B", f"{P}/tools/{n}", *a)
if "game" in sys.argv or not os.path.exists(G + "/game.inc"): print(py("translate.py").strip())
rd = lambda n: open(f"{B}/{n}.bin", "rb").read()
N = len(open(G + "/segs.txt").read().split()); pad = lambda d, n: d + b"\xFF" * (n - len(d))
arc = open(ROOT + "/analysis/main/maincpu_6000.bin", "rb").read(); arc = lambda a, b, d=arc: d[a - 0x6000:b - 0x6000]
snd = open(ROOT + "/rom/n10.6e", "rb").read(); assert len(snd) == 0x2000
for SET in ("mikie", "mikiej"):
    B = f"{G}/{SET}"
    if "gfx" in sys.argv or not os.path.exists(B + "/gfx.inc"): print(py("make_gfx.py", SET).strip())
    blocks = [("COMBOBANK", rd("combo")), ("PALBANK", rd("palette")), ("TILEBANK", rd("tiles")), ("SPRBANK", rd("sprites")), ("SNDBANK", snd)]
    SEG = 2; syms = {"CODEBANK": SEG, "NATIVEBANK": SEG + 2 * N, "SNDCODE": SEG + 2 * N + 2}; bank = SEG + 2 * N + 3; data = b""
    for n, d in blocks: syms[n] = bank; d = pad(d, -(-len(d) // 8192) * 8192); data += d; bank += len(d) // 8192
    # 뱅크 0 = $E000, 1 = $C000. 아케이드의 자료 $CF59-$FB78은 제자리에, 커널은 그 앞뒤에 둔다
    D0, D1 = 0xCF59, 0xFB79
    mem = [("K2", D1, 0xFFF6 - D1), ("VEC", 0xFFF6, 10), ("K1", 0xC000, D0 - 0xC000)] + [(f"C{i}", 0x8000, 0x4000) for i in range(N)] + [("NAT", 0x8000, 0x4000), ("SND", 0x4000, 0x2000)]
    cfg = "MEMORY { ZP: start=$0000,size=$100,type=rw; RAM: start=$2200,size=$600,type=rw;\n" + "\n".join(f" {n}: start=${s:04X},size=${z:04X},file=%O,fill=yes,fillval=$FF;" for n, s, z in mem) + "\n}\n"
    cfg += "SEGMENTS { ZEROPAGE: load=ZP,type=zp; BSS: load=RAM,type=bss; KERNEL2: load=K2,type=ro; VECTORS: load=VEC,type=ro; KERNEL: load=K1,type=ro; NATIVE: load=NAT,type=ro; SNDCODE: load=SND,type=ro;\n" + "".join(f" CODE{i}: load=C{i},type=ro;" for i in range(N))
    cfg += "\n}\nSYMBOLS {" + " ".join(f"{k}: type=export,value={v};" for k, v in syms.items()) + "}\n"
    open(B + "/pce.cfg", "w").write(cfg)
    run("ca65", "-g", "-I", P + "/asm", "-I", B, "-I", G, "-o", B + "/main.o", "-l", B + "/main.lst", P + "/asm/main.s")
    run("ld65", "-C", B + "/pce.cfg", "-o", B + "/code.bin", "-m", B + "/mikie.map", "-Ln", B + "/mikie.lbl", B + "/main.o")
    c = open(B + "/code.bin", "rb").read(); k2, vec, k1 = 0xFFF6 - D1, 10, D0 - 0xC000
    e = c[:k2 + vec]; c = c[k2 + vec:]; k = c[:k1]; c = c[k1:]
    rom = arc(0xE000, D1) + e + k + arc(D0, 0xE000) + c + data; assert (SEG + 2 * N + 3) * 8192 == len(rom) - len(data), len(rom)
    size = 1 << 18; assert len(rom) <= size, len(rom)
    print(SET, "쓴 뱅크", bank, "/", size >> 13, syms)
    open(B + "/mikie.pce", "wb").write(pad(rom, size)); shutil.copy(B + "/mikie.pce", f"{OUT}/{SET}.pce"); print(re.search(r"Segment list:.*?\n\n", open(B + "/mikie.map").read(), re.S)[0])
