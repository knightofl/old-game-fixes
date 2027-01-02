#!/usr/bin/env python3
"""Measure each fixed bug in the original and in the fixed ROM set (tools/fix.py). usage: fix_test.py [ID ...]   -> runtime/log/fix_ID.txt and stdout"""
import os, re, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); P = "K_PLAY=1 K_KEEP=1 K_GOD=1 K_WEAK=1 "
SND = "S_SHOW=602C:4,6036:2 "
CASE = {"8675": (90, "K_PLAY=1 K_STAGE=6 K_SEED=2"), "79A2": (24, "K_PLAY=1 K_KEEP=1 K_GOD=1 K_STAGE=6", "123"), "7C04": (20, "K_PLAY=1 K_TWO=1"), "8F56": (60, "K_PLAY=1 K_KEEP=1 K_GOD=1 K_STAGE=6", "1"), "EF9E": (80, P + "K_STAGE=0"), "E674": (60, P + "K_STAGE=5 K_WEAPON=4", "1"),
 "6414": (40, "K_PLAY=1 K_KEEP=1 K_STAGE=0"), "D51C": (110, P + "K_STAGE=3"), "B190": (120, P + "K_STAGE=4 K_WEAPON=2", "123"), "BC6F": (150, P + "K_STAGE=3"), "A5D6": (110, "K_PLAY=1 K_KEEP=1 K_GOD=1 K_ONLY2=1 K_TWO=1 K_STAGE=6"), "AC7E": (150, P + "K_STAGE=6 K_WEAPON=2", "123456"),
 "A859": (90, "K_PLAY=1 K_KEEP=1 K_GOD=1 K_STAGE=0 K_DSW=DSW2:60=00"), "A7A7": (150, P + "K_STAGE=3", "23456789"), "69B9": (150, P + "K_STAGE=6 K_WEAPON=1"), "6A7D": (170, "K_PLAY=1 K_KEEP=1 K_STAGE=6 K_WEAPON=0 K_WEAK=1", "12345678"), "6B8B": (150, P + "K_STAGE=6 K_WEAPON=2", "1234"), "6C8B": (150, P + "K_STAGE=6 K_WEAPON=4"),
 "C979": (30, P + "K_STAGE=1"), "6C37": (150, "K_SERVICE=1 K_DSW=DSW2:03=01"), "A2E8": (150, P + "K_STAGE=3", "23456789"), "DDD2": (150, P + "K_STAGE=1 K_WEAPON=2", "1234"), "8FB1": (60, P + "K_STAGE=6"), "BB9A": (150, P + "K_STAGE=6 K_WEAPON=2", "2345"), "AB11": (170, P + "K_STAGE=6 K_WEAPON=2", "23456"),
 "805D": (100, P + "K_STAGE=0 S_COUNT=1"), "82FA": (26, SND + "S_CMD=600:70,610:47,700:80,900:47,1000:80,1060:42,1250:80 S_PC=80be"), "D0FA": (14, "S_CMD=600:70,610:3B S_YM=1 S_REG=78 S_CH=0"), "89C4": (45, "S_CMD=600:70,610:42 S_PC=89c7,89f5 S_SHOW=60D5:3 S_N=4"), "8A06": (0, ""),
 "82F1": (16, "S_CMD=600:70,610:4D,680:40 S_YM=1 S_REG=08 S_CH=0 S_T=5714-7600"), "8080": (22, SND + "S_CMD=600:70,610:47,800:80 S_PC=8092,80be"), "80C3": (30, "S_CMD=600:70,610:43 S_SET=80C3/6028=01,80C3/601C=15 S_SHOW=601C S_T=5000-7600 S_PC=8323,80fb")}
BASE = "E674 6B8B 6C37".split()   # these need the watchdog reset of 79A2 out of the way: that fix is in both ROM sets
def one(i, fixed, seed):
    t, e = CASE[i][:2]; rs = f"roms_f79A2_{i}" if fixed and i in BASE else "roms_f" + i if fixed else "roms_f79A2" if i in BASE else "roms"; snd = "S_" in e and "S_COUNT" not in e or i == "805D"; snd = snd and "K_SERVICE" not in e
    env = dict(os.environ, **dict(x.split("=", 1) for x in e.split()), FC=i, K_ROMS=rs, K_TAG=f"fx_{i}_{int(fixed)}_{seed}", **({"K_SEED": seed} if seed else {}))
    r = subprocess.run([ROOT + "/tools/mame.sh", "snd.lua" if snd else "fixcase.lua", str(t)], env=env, capture_output=True, text=True); return r.stdout + r.stderr
def run(i, fixed):
    out = [one(i, fixed, s) for s in (CASE[i][2] if len(CASE[i]) > 2 else [""])]; open(f"{ROOT}/runtime/log/fix_{i}_{int(fixed)}.txt", "w").write("".join(out)); tot = {}; L = []
    for l in "".join(out).split("\n"):
        if l.startswith("R total |"):
            for x in l[9:].split(" | "):
                if ": " in x: k, v = x.strip().rsplit(": ", 1); tot[k] = tot.get(k, 0) + int(v)
        elif re.match(r"R |t\d+ |total|sent|\[LUA|.*rror", l): L.append(l)
    return L[-10:] + (["TOTAL " + " | ".join(f"{k}: {v}" for k, v in sorted(tot.items()))] if tot else [])
ids = sys.argv[1:] or [i for i in CASE if CASE[i][0]]
with ThreadPoolExecutor(5) as ex: res = {(i, f): ex.submit(run, i, f) for i in ids for f in (0, 1)}
for i in ids:
    print("==", i)
    for f in (0, 1): print("  fixed   :" if f else "  original:"); print("\n".join("     " + l[:230] for l in res[i, f].result()))
