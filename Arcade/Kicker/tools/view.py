#!/usr/bin/env python3
"""Compact view of a source range for reading: view.py START END (hex addresses)."""
import glob, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
lo, hi = (int(x, 16) for x in sys.argv[1:3])
for f in ["boot_main","irq_coins","attract","task_anim","game_flow","screen_tasks","player","sprites_timers","enemies","boss","doors_hud","boss_intro","sound_command","sound","stage_hazards","test_mode","selftest","data_tables","data_stage_maps","data_actors","data_sound","data_misc"]:
    pend = []; line = ""
    for l in open(f"{R}/src/{f}.asm"):
        l = l.rstrip()
        m = re.search(r"; ([0-9A-F]{4})(?: ([0-9a-f]+))?(?:  (.*))?$", l)
        if l.startswith("*") or not m:
            if l: pend.append(l)
            continue
        a = int(m[1], 16)
        if lo <= a < hi:
            for p in pend:
                if line: print(line); line = ""
                print(p if p.startswith("*") else f"{p}: @{a:04X}")
            t = l[:l.rfind("; " + m[1])]
            t = " ".join(t.split()).replace("<<", "").replace("LOC_", "")
            t = re.sub(r"(?<=[ ,\[])[<>](?=[\w$-])", "", t)
            line += (" | " if line else "") + t
            if m[3] and m[2]: line += f"  ;{m[3]}"
            if len(line) > 150 or m[3] or not m[2] or re.search(r"\b(BRA|RTS|JMP|LBRA)\b", t): print(line); line = ""
        pend = []
    if line: print(line)
