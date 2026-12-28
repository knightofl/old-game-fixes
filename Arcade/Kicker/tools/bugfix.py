#!/usr/bin/env python3
"""Build a game with original bugs corrected. src/ is not touched; no code outside the edited routines moves.

usage: python3 -I tools/bugfix.py [flame] [throw] [score]     default: flame score
  flame  $A065 boss fire: the first step shows its small flame (table pointer was not loaded)
  throw  $B09B enemies throw at the rate of the difficulty level (original: by boss_state; intent unknown). A harder VARIANT, not a proven bug. Much HARDER from level 6 on:
         14 times as many throws in the test runs, so it is not in the default set
  score  $7AA1 an award is no longer replaced by the previous one while a popup or the time warning is shown
Output: build_fix/<fixes>/kicker.zip (complete set) and the edited source in build_fix/<fixes>/src
"""
import os, re, shutil, sys, zipfile
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from build import build  # noqa: E402

# (first address, last address, new lines): replaces the source lines carrying those addresses
FIXES = {
    "flame": [("boss.asm", 0xA065, 0xA065, ["LDY    #boss_st9_parts", "STB    <tmp_51"]),
              ("boss.asm", 0xA0EC, 0xA0EC, []),
              ("boss.asm", 0xA100, 0xA100, []),
              ("boss.asm", 0xA109, 0xA109, ["RTS", "FCB    $FF,$FF,$FF,$FF"])],     # keeps later addresses
    "throw": [("stage_hazards.asm", 0xB095, 0xB0A4,
               ["LDA    boss_state", "CMPA   #$09", "BEQ    throw_scan_end", "CMPA   #$0B", "BEQ    throw_scan_end",
                "LDA    <difficulty", "CMPA   #$06", "BCS    throw_scan_end"])],
    "score": [("player.asm", 0x7AA1, 0x7AAC,
               ["STA    <popup_points_index", "LDB    hurry_active", "BNE    loc_7B02", "PSHS   A",
                "LDY    #popup_score_sprite"])],                                   # drops the unused LDB #$02
}


def main():
    want = sorted(set(sys.argv[1:] or ["flame", "score"]))
    if set(want) - set(FIXES):
        sys.exit(__doc__)
    out = os.path.join(ROOT, "build_fix", "-".join(want))
    src = os.path.join(out, "src")
    shutil.rmtree(out, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, "src"), src)
    for name in want:
        for file, lo, hi, new in FIXES[name]:
            path, res, seen = os.path.join(src, file), [], []
            for line in open(path):
                m = None if line.startswith("*") else re.search(r"; ([0-9A-F]{4})\b", line)
                a = int(m[1], 16) if m else -1
                if lo <= a <= hi:
                    if not seen:
                        res += [f"        {n:32}; FIX {name}\n" for n in new]
                    seen.append(a)
                else:
                    res.append(line)
            if not seen or seen[0] != lo or seen[-1] != hi:
                sys.exit(f"{name}: lines ${lo:04X}-${hi:04X} not found in {file}")
            open(path, "w").write("".join(res))
    build(os.path.join(src, "main.asm"), out, True)
    new, old = (b"".join(open(os.path.join(d, n), "rb").read() for n in ("477l03.d9", "477l04.d10", "477l05.d11"))
                for d in (out, os.path.join(ROOT, "roms")))
    diff = [i + 0x6000 for i in range(len(old)) if new[i] != old[i]]
    runs = []
    for a in diff:
        if runs and a - runs[-1][1] <= 8: runs[-1][1] = a
        else: runs.append([a, a])
    print("fixes:", *want, "| changed:", " ".join(f"${a:04X}-${b:04X}" for a, b in runs))
    with zipfile.ZipFile(os.path.join(ROOT, "runtime/roms_rebuilt/kicker.zip")) as a, \
            zipfile.ZipFile(os.path.join(out, "kicker.zip"), "w", zipfile.ZIP_DEFLATED) as b:
        for n in a.namelist():
            p = os.path.join(out, n)
            b.writestr(n, open(p, "rb").read() if os.path.isfile(p) else a.read(n))


main()
