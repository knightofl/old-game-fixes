#!/usr/bin/env python3
"""Which variables does the sound code (runs in the timer interrupt, may stop the game anywhere) share with the rest? usage: irqcheck.py [gen_orig]"""
import glob, os, re, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); G = P + "/" + (sys.argv[1] if len(sys.argv) > 1 else "gen")
W = "sta stx sty stz inc dec tsb trb".split() + [f"{a}{n}" for a in ("smb", "rmb") for n in range(8)]
def scan(files, skip=()):
    r, w = {}, {}
    for f in files:
        lab = "?"
        for l in open(f):
            l = l.split(";")[0].rstrip(); m = re.match(r"([A-Za-z_]\w*):", l)
            if m: lab = m[1] if not re.match(r"L\d+_$", m[1]) else lab
            l = re.sub(r"^\S*:", "", l).split()
            if len(l) < 2 or l[0][0] == "." or l[0][0] in "bj" and l[0] != "bit": continue
            v = re.search(r"[A-Za-z_]\w*", re.sub(r"\ba:", "", l[1])); 
            if not v or l[1][0] == "#" and l[0] not in ("tst",): continue
            (w if l[0] in W else r).setdefault(v[0], set()).add(lab)
            if l[0] in ("inc", "dec"): r.setdefault(v[0], set()).add(lab)
    return r, w
snd = [G + "/Csound.inc", P + "/asm/psg.s"]; oth = [f for f in glob.glob(G + "/C*.inc") if f not in snd] + [P + "/asm/main.s"]
(sr, sw), (gr, gw) = scan(snd), scan(oth)
for v in sorted((set(sw) & (set(gr) | set(gw))) | (set(sr) & set(gw))):
    print(f"{v:22} sound {'R' if v in sr else '-'}{'W' if v in sw else '-'}  game reads {sorted(gr.get(v, ()))[:5]} writes {sorted(gw.get(v, ()))[:5]}")
