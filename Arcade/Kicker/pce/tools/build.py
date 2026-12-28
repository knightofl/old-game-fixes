#!/usr/bin/env python3
"""Build the PC Engine ROM with ca65 / ld65 (cc65 2.18 or later): graphics, translation, assembly, link.

usage: python3 pce/tools/build.py             pce/build/shaolin.pce       with the bug fixes flame and score (tools/bugfix.py)
       python3 pce/tools/build.py original    pce/build_orig/shaolin.pce  behaves exactly like the arcade program
"""
import glob, os, re, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ORIG = "original" in sys.argv[1:]
G, B = (P + "/gen_orig", P + "/build_orig") if ORIG else (P + "/gen", P + "/build"); SRC = P + ("/../src" if ORIG else "/../build_fix/flame-score/src")
if not ORIG: subprocess.run([sys.executable, "-I", P + "/../tools/bugfix.py"], check=True, stdout=subprocess.DEVNULL)
os.environ.update(PCE_SRC=SRC, PCE_GEN=G, PCE_OUT=B)
os.makedirs(G, exist_ok=True); os.makedirs(B, exist_ok=True)
py = lambda *a: subprocess.run([sys.executable, P + "/tools/" + a[0], *a[1:]], check=True)
py("make_gfx.py", "kicker" if "kicker" in sys.argv[1:] else "shaolins")
seg = lambda n: "SOUND" if "sound" in n else "MAPS" if "maps" in n else "KERNEL" if n in KERNEL else "GAME"
KERNEL = ["Creq.inc", "Cboot_main.inc", "Cirq_coins.inc", "Ctask_anim.inc"]          # always mapped, fills the rest of bank 0
CFG = """MEMORY { ZP: start=$0000,size=$100,type=rw; BSS: start=$2200,size=$600,type=rw;
%s
}
SEGMENTS { ZEROPAGE: load=ZP,type=zp; BSS: load=BSS,type=bss,define=yes;
 KERNEL: load=B0,type=ro,align=$100; VECTORS: load=B0,type=ro,start=$FFF6;
 GAME: load=GAME,type=ro; SOUND: load=SOUND,type=ro; MAPS: load=MAPS,type=ro; TILES: load=TILES,type=ro; SPRITES: load=SPR,type=ro; MISC: load=MISC,type=ro; }
SYMBOLS { MAINBANK: type=export,value=1; TILEBANK: type=export,value=6; SPRBANK: type=export,value=8; MISCBANK: type=export,value=12; SOUNDBANK: type=export,value=14; MAPBANK: type=export,value=15; }
"""
mem = [("B0", 0xE000, 0x2000), ("GAME", 0x4000, 0xA000), ("TILES", 0x4000, 0x4000), ("SPR", 0x4000, 0x8000), ("MISC", 0x4000, 0x4000), ("SOUND", 0xC000, 0x2000), ("MAPS", 0xC000, 0x2000)]
open(B + "/pce.cfg", "w").write(CFG % "\n".join(f" {n}: start=${s:04X},size=${z:04X},file=%O,fill=yes,fillval=$FF;" for n, s, z in mem))
lf, sf = G + "/long.txt", G + "/short.txt"
for f in (lf, sf):
    if not os.path.exists(f): open(f, "w").close()
if not os.path.getsize(sf):
    open(sf, "w").write("\n".join(re.findall(r"; ([0-9A-F]{4}) ", "".join(l for f in glob.glob(SRC + "/*.asm") for l in open(f) if re.search(r"\s(BRA|LBRA|JMP) ", l) and "[" not in l))))
for attempt in range(40):
    r = subprocess.run([sys.executable, P + "/tools/translate.py"], capture_output=True, text=True)
    if r.returncode: sys.exit(r.stderr)
    names = sorted(os.path.basename(f) for f in glob.glob(G + "/[CD]*.inc"))
    open(G + "/game.inc", "w").write("".join(f'        .segment "{seg(n)}"\n        .include "{n}"\n' for n in names))
    a = subprocess.run(["ca65", "-g", "-I", P + "/asm", "-I", G, "--bin-include-dir", B, "-o", B + "/main.o", "-l", B + "/main.lst", P + "/asm/main.s"], capture_output=True, text=True)
    if not a.returncode: break
    new, drop = set(), set()
    for f, n, msg in re.findall(r"(\S+?)[:(](\d+)\)?: Error: (.*)", a.stderr):
        if "Range error" not in msg and "range" not in msg.lower(): continue
        if not os.path.basename(f).startswith("C"): continue
        L = open(f if os.path.exists(f) else G + "/" + os.path.basename(f)).read().split("\n")
        k = int(n) - 1
        while not re.match(r"\s+; ([0-9A-F]{4}) ", L[k]): k -= 1
        at = re.match(r"\s+; ([0-9A-F]{4}) ", L[k])[1]
        if "bra " in L[int(n) - 1]: drop.add(at)
        else: new.add(at)
    if not new and not drop: sys.exit(a.stderr[:4000])
    old = set(open(lf).read().split())
    sh = set(open(sf).read().split())
    if new <= old and not drop & sh: sys.exit("no progress: " + a.stderr[:3000])
    open(lf, "w").write("\n".join(sorted(old | new)))
    open(sf, "w").write("\n".join(sorted(sh - drop)))
print(r.stdout.strip())
l = subprocess.run(["ld65", "-C", B + "/pce.cfg", "-o", B + "/shaolin.pce", "-m", B + "/shaolin.map", "-Ln", B + "/shaolin.lbl", B + "/main.o"], capture_output=True, text=True)
print(l.stdout, l.stderr[:3000])
if l.returncode: sys.exit(1)
print(os.path.getsize(B + "/shaolin.pce"), "bytes")
print(re.search(r"Segment list:.*?\n\n", open(B + "/shaolin.map").read(), re.S)[0])
