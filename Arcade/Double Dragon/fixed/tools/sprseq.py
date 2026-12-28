#!/usr/bin/env python3
"""Lines with more than 16 sprite cells in the frames recorded by tools/mame/satseq.lua (runtime/sq): dots that are lost, by text sprites (HUD) and figures. usage: sprseq.py [show N]"""
import glob, os, struct, sys, collections
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, R + "/tools"); from sprlimit import comp
tot = collections.Counter(); worst = []
for f in sorted(glob.glob(R + "/runtime/sq/*.bin")):
    d = open(f, "rb").read(); w = struct.unpack("<32768H", d[:65536]); best = None
    for b in (0x800, 0x7F00):                    # the table that is not being written loses least
        A, m = comp(w, b, 0); B, _ = comp(w, b, 1); lost = [k for k in A if A[k] != B.get(k)]; best = min(best or (1 << 30, 0, 0), (len(lost), m, sorted(lost, key=lambda k: k[1])[:1]), key=lambda z: z[0])
    tot["frames"] += 1; tot["frames with loss"] += best[0] > 0; tot["dots"] += best[0]; worst.append((best[0], os.path.basename(f)[:-4], best[1], best[2]))
print(dict(tot)); print("worst", sorted(worst, reverse=True)[:8])
