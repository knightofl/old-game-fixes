#!/usr/bin/env python3
"""Relocation test: move all code and data by unused bytes and rebuild, to prove that no address is hidden in the source as a plain number.

usage: python3 -I tools/relocate.py SEED [code|data]  -> runtime/reloc/src, runtime/roms_reloc/ddragon (run with K_ROMS=roms_reloc, compare with tools/mame/frames.lua)
Pads go where execution cannot fall through (code) and before documented data blocks (data). The same number of bytes is taken from fill and stale areas of the
same bank, so every bank keeps its size. Afterwards the ROM checksums of the self-test are corrected.
"""
import glob, os, random, re, shutil, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, ROOT + "/tools")
import asm6301, asm6809
from build import P
from status import load
seed = int(sys.argv[1]); mode = sys.argv[2] if len(sys.argv) > 2 else "data"; rnd = random.Random(seed); dst = ROOT + "/runtime/reloc/src"
shutil.rmtree(dst, ignore_errors=True); shutil.copytree(ROOT + "/src", dst)
# areas that may be shortened: fill, stale code of an older build, sprite data left in the sound ROM. None of them is read by the program.
CUT = {("main", "bank0"): [(0x7FDD, 0x8000)], ("main", "bank1"): [(0x7280, 0x7800), (0x7AB0, 0x8000)], ("main", "bank3"): [(0x7E7C, 0x8000)], ("main", "bank4"): [(0x73E7, 0x7800), (0x45E4, 0x4800)],
       ("main", "bank5"): [(0x7C92, 0x7CFE), (0x7D0E, 0x7D90)], ("main", "fixed"): [(0xF9ED, 0xFFF0), (0xE06D, 0xE080), (0xB99E, 0xB9B0)], ("sound", "sound"): [(0x8B1A, 0x9000)], ("sub", "sub"): [(0xF374, 0xF390)]}
END = re.compile(r"(RTS|RTI|JMP|BRA|LBRA)\b|PULS.*PC|PULU.*PC"); pads = {}
TIGHT = {}                                           # spans of short branches that are nearly at their limit: no pads inside
for cpu in P:
    for (b, a), (code, text, _, flows, _) in load(cpu).items():
        if len(code) == 2 and (0x20 <= code[0] <= 0x2F or code[0] == 0x8D):
            d = code[1] - 256 if code[1] > 127 else code[1]
            if d > 95 or d < -96: TIGHT.setdefault((cpu, f"bank{b}" if b is not None else "fixed" if cpu == "main" else cpu), []).append((min(a + 2, a + 2 + d), max(a + 2, a + 2 + d)))
# data the original reads outside of its tables (bugs): must stay together, or play differs. b1:5A8F attack number $FF, b1:5B6C last boss
for sp, lo, hi in (("bank1", 0x5AC8, 0x5AD8), ("bank1", 0x5B80, 0x5B86)): TIGHT.setdefault(("main", sp), []).append((lo, hi))
TIGHT.setdefault(("main", "bank3"), []).append((0x3FFF, 0x6BFF))          # map screens: the program computes $4000 + $200 x number ($E8B4)
def size(body):
    m = re.match(r"\s*(FCB|FDB|FCC|FILL)\s+(.*?)\s*$", body)
    if not m: return None
    k, a = m[1], m[2]; return len(a.split(",")) * (2 if k == "FDB" else 1) if k in ("FCB", "FDB") else int(a.split(",")[1]) if k == "FILL" else len(a) - 2
for cpu in P:
    space = None; files = {}
    for l in open(f"{dst}/{cpu}/main.asm"):
        m = re.match(r"\* (bank\d|fixed|sound|sub)$", l)
        if m: space = m[1]
        m = re.match(r'\s+INCLUDE "(.*\.asm)"', l)
        if m: files.setdefault(space, []).append(m[1])
    for sp, fs in files.items():
        cuts = CUT.get((cpu, sp)); 
        if not cuts: continue
        text = {f: open(f"{dst}/{cpu}/{f}").read().split("\n") for f in fs}; cand = []; room = []
        for f in fs:
            prev = None; head = False; joined = False
            for i, l in enumerate(text[f]):
                if l.startswith("*"): head = True; joined = joined or "of the record before" in l or "Rest of the table" in l; continue
                body = l.split(";")[0]
                if not body.strip(): continue
                at = re.search(r"; ([0-9A-F]{4})\b", l); lab = re.match(r"\w+", body); rest = re.sub(r"^\w+", "", body).strip(); a = int(at[1], 16) if at else None; data = bool(re.match(r"(FCB|FDB|FCC|FILL)\b", rest))
                if a is None:                                             # line with only a label: belongs to the next line
                    j = i + 1
                    while not re.search(r"; [0-9A-F]{4}\b", text[f][j]): j += 1
                    q = text[f][j]; data = bool(re.match(r"\s*(FCB|FDB|FCC|FILL)\b", q.split(";")[0])); a = int(re.search(r"; ([0-9A-F]{4})\b", q)[1], 16)
                incut = any(lo <= a < hi for lo, hi in cuts); 
                if incut and at and not lab and data and (cpu, sp) != ("main", "fixed") or incut and at and not lab and data and set(re.findall(r"\$..", rest)) == {"$FF"} and prev != "label":
                    n = size(rest); room.append((f, i, n))
                elif not incut or (cpu, sp) == ("main", "fixed"):
                    if not any(x < a <= y for x, y in TIGHT.get((cpu, sp), ())) and prev and prev != "label" and not (a >= 0xFFE0) and not (cpu == "main" and sp != "fixed" and a < 0x4100):
                        if not data and END.match(prev): cand.append((f, i))
                        elif data and lab and head and not joined and mode == "data" and prev[:3] in ("FCB", "FDB", "FCC", "RTS", "JMP", "BRA", "FIL"): cand.append((f, i))
                prev = "label" if at is None else rest; head = joined = False
        # headers stand above the label: a pad line in between is harmless
        total = sum(r[2] for r in room); rnd.shuffle(cand); put = {}; used = 0; limit = min(total, 3 * len(cand))
        for c in cand:
            n = min(rnd.randint(1, 3), limit - used)
            if n <= 0: break
            put[c] = n; used += n
        left = used
        for f, i, n in reversed(room):
            if not left: break
            k = min(n, left); left -= k; l = text[f][i]; body = l.split(";")[0].rstrip(); op, a = body.split(None, 1)
            if k == n: text[f][i] = "* cut " + l.strip()
            elif op == "FILL": text[f][i] = f"        FILL   {a.split(',')[0]},{n - k}"
            elif op == "FCB": text[f][i] = "        FCB    " + ",".join(a.split(",")[:n - k])
            else: raise SystemExit("cannot cut " + l)
        assert left == 0
        for f in fs: open(f"{dst}/{cpu}/{f}", "w").write("\n".join(("        FCB    " + ",".join(["$FF"] * put[f, i]) + " ; PAD\n" if (f, i) in put else "") + l for i, l in enumerate(text[f])))
        pads[cpu, sp] = (len(put), used, len(cand))
print(pads)
# the self-test adds up the bytes from reset to selftest_sum_end: same number of bytes as before, otherwise all later timing shifts
old = {}; asm6809.assemble(f"{ROOT}/src/main/main.asm", old); q = dst + "/main/selftest.asm"; z = open(q).read(); assert z.count("CMPX   #selftest_sum_end") == 1
open(q, "w").write(z.replace("CMPX   #selftest_sum_end", f"CMPX   #reset+{old['selftest_sum_end'] - old['reset']}"))
img = {}; sym = {}
for cpu in P: sym[cpu] = {}; img[cpu] = bytearray((asm6301 if cpu == "sub" else asm6809).assemble(f"{dst}/{cpu}/main.asm", sym[cpu])[0])
for cpu in P: assert len(img[cpu]) == sum(x[2] for x in P[cpu]), (cpu, len(img[cpu]))
M, S = img["main"], sym["main"]; F = 0x18000 - 0x8000; t = S["rom_checksums"] + F
for i in range(3): M[t + i] = sum(M[i * 0x8000:(i + 1) * 0x8000]) & 255
end = S["reset"] + old["selftest_sum_end"] - old["reset"]; lo = S["reset"]
s = lambda: sum(M[lo + F:end + F]) & 255
tail = [i for i in range(S["selftest_ram_patterns"] + 4, S["selftest_ram_patterns"] + 5)]          # fifth test pattern, not used by the program: takes up the difference
M[t + 3] = 0x5A; M[tail[0] + F] = (M[tail[0] + F] + 0x5A - s()) & 255; assert s() == M[t + 3]
U = img["sub"]; U[0xFFE0 - 0xC000] = (U[0xFFE0 - 0xC000] + 0x84 - sum(U)) & 255; assert sum(U) & 255 == 0x84
out = ROOT + "/runtime/roms_reloc/ddragon"; shutil.rmtree(out, ignore_errors=True); shutil.copytree(os.path.realpath(ROOT + "/roms/ddragon"), out)
for cpu in P:
    for n, o, z in P[cpu]: open(f"{out}/{n}", "wb").write(img[cpu][o:o + z])
open(ROOT + "/runtime/roms_reloc/item_pc.txt", "w").write(f"{S['items_place']:04X}")          # for frames.lua: K_ITEMFIX
print("built", out)
