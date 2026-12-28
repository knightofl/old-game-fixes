#!/usr/bin/env python3
"""Check analysis/pseudocode: C syntax (cc -fsyntax-only) and that every @ADDR is a real line start in src/."""
import glob, os, re, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
lines, labels = set(), {}
for f in glob.glob(R + "/src/*.asm"):
    pend = []
    for l in open(f):
        m = re.search(r"; ([0-9A-F]{4})\b", l); n = re.match(r"(\w+)", l)
        if n: pend.append(n[1])
        if m and not l.startswith("*"):
            lines.add(int(m[1], 16))
            for p in pend: labels[p] = int(m[1], 16)
            pend = []
bad = 0
for f in sorted(glob.glob(R + "/analysis/pseudocode/*.[ch]")):
    t = open(f).read(); refs = [int(x, 16) for x in re.findall(r"@([0-9A-F]{4})\b", t)]
    miss = [f"{a:04X}" for a in refs if a not in lines]
    # "void name(...)  /* @ADDR": same name in src/ must be at that address
    wrong = [(n, a) for n, a in re.findall(r"^\w[\w \*]*?\b(\w+)\([^\n;]*\)\s*/\* @([0-9A-F]{4})", t, re.M) if n in labels and labels[n] != int(a, 16)]
    print(os.path.basename(f), len(refs), "addresses", "MISSING " + str(miss) if miss else "ok", "WRONG " + str(wrong) if wrong else ""); bad += len(miss) + len(wrong)
    if f.endswith(".c"):
        bad += subprocess.run(["cc", "-std=c2x", "-Wall", "-Wno-unused", "-fsyntax-only", f]).returncode != 0
# data tables quoted in the pseudocode against the ROM: file, declaration, address, bytes per entry
rom = open(R + "/analysis/maincpu_6000.bin", "rb").read()
for f, name, addr, w in (("01_main_loop.c", "lives_tbl[4]", 0xBA3B, 1), ("01_main_loop.c", "rank_tbl[4]", 0xBA9B, 1), ("01_main_loop.c", "t[6]", 0xC132, 1),
        ("03_enemies.c", "up[4]", 0xE04B, 2), ("04_boss.c", "counter[3][3]", 0xE45C, 1), ("04_boss.c", "range[6][3]", 0xE44A, 1),
        ("04_boss.c", "parts9[3][3]", 0xE2F6, 1), ("04_boss.c", "partsB[3][3]", 0xE30B, 1), ("05_hazards.c", "rate_mask[32]", 0xE28D, 1),
        ("07_attract_game_setup.c", "palette[5]", 0xBDCE, 1), ("08_screen.c", "attr[5]", 0xC0C9, 1), ("08_screen.c", "gauge[9]", 0xC0C0, 1),
        ("08_screen.c", "edge[16]", 0xBDDA, 2), ("08_screen.c", "value[12]", 0xBF97, 4), ("09_selftest_testmode.c", "expected[3]", 0xFC63, 2)):
    s = open(R + "/analysis/pseudocode/" + f).read(); i = s.index(name) + len(name)
    v = [int(x, 0) for x in re.findall(r"0x[0-9A-Fa-f]+|\b\d+\b", re.sub(r"/\*.*?\*/", "", s[i:s.index(";", i)], flags=re.S))]
    r = [int.from_bytes(rom[a - 0x6000:a - 0x6000 + w], "big") for a in range(addr, addr + len(v) * w, w)]
    if name == "value[12]": v, r = v[1:], r[1:]       # entry 0 is in RAM
    if v != r: print("TABLE", name, v, r); bad += 1
print("tables checked")
sys.exit(1 if bad else 0)
