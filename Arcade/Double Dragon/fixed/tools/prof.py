#!/usr/bin/env python3
"""Port study from runtime/prof/<tag>.vid/.hist: sprites per line, distinct sprite and background tiles in view, palettes.
usage: python3 -I tools/prof.py TAG..."""
import collections, os, struct, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/prof/"
S = 8 + 128 + 1024 + 2048 + 384 + 2048
def q(v): v = sorted(v); n = len(v); return f"median {v[n//2]} 95% {v[n*95//100]} 99% {v[n*99//100]} max {v[-1]}" if v else "-"
for t in sys.argv[1:]:
    d = open(R + t + ".vid", "rb").read(); st = collections.defaultdict(list); prev = set(); pal = set(); allspr = set(); stage = collections.defaultdict(set); npal = collections.Counter()
    for o in range(0, len(d) - S + 1, S):
        fr, sx, sy = struct.unpack("<IHH", d[o:o + 8]); o += 8; ram = d[o:o + 128]; p = d[o + 128:o + 1152]; fg = d[o + 1152:o + 3200]; sp = d[o + 3200:o + 3584]; bg = d[o + 3584:o + 5632]
        if not ram[0x26]: continue
        cells = set(); line = [0] * 512; n = 0; pals = set()
        for i in range(0, 380, 5):
            y, at, c, co, x = sp[i:i + 5]
            if not at & 0x80: continue
            size = at >> 4 & 3; px = 240 - x + ((at & 2) << 7); py = 232 - y + ((at & 1) << 8); w = (co | (c & 15) << 8) & ~size; n += 1; pals.add(c >> 4 & 7)
            for cx in range(1 + (size >> 1)):
                for cy in range(1 + (size & 1)):
                    X = px - 16 * (size >> 1) + 16 * cx; Y = py - 16 * (size & 1) + 16 * cy
                    if not (-16 < X < 256 or X > 496): continue
                    cells.add(w + 2 * cx + cy)
                    for l in range(Y, Y + 16): line[l & 511] += 1
        st["hw sprites"].append(n); st["cells per line"].append(max(line[8:248])); st["distinct cells"].append(len(cells)); st["new cells per 4 frames"].append(len(cells - prev)); prev = cells; allspr |= cells; st["sprite palettes"].append(len(pals))
        bt = set()
        for ty in range(17):
            for tx in range(18):
                c, r = (tx + sx // 16 - 0) & 31, (ty + sy // 16) & 31
                j = 2 * ((c & 15) + ((r & 15) << 4) + ((c & 16) << 4) + ((r & 16) << 5)); bt.add((bg[j + 1] | (bg[j] & 7) << 8, bg[j] >> 6))
        st["bg tiles in view"].append(len(bt)); k = (ram[0x36], ram[0x37]); stage[k] |= bt
        st["bg tiles in map"].append(len({(bg[j + 1] | (bg[j] & 7) << 8, bg[j] >> 6) for j in range(0, 2048, 2)}))
        st["fg cells used"].append(sum(1 for j in range(0, 2048, 2) if (fg[j + 1] | (fg[j] & 7) << 8) not in (0, 0x20)))
        pal.add(p)
    print(t, "states", len(st["hw sprites"]), "all sprite cells", len(allspr), "palette states", len(pal))
    for k, v in st.items(): print(f"  {k:24} {q(v)}")
    print("  bg tiles per (mission, section):", {k: len(v) for k, v in stage.items()})
    if os.path.exists(R + t + ".hist"):
        h = {}; fr = 1
        for l in open(R + t + ".hist"):
            a, n = l.split()
            if a == "frames": fr = int(n)
            else: h[a] = int(n)
        tot = sum(h.values()); print(f"  instructions per frame {tot/fr:.0f}; hot:", " ".join(f"{a}:{n/fr:.0f}" for a, n in sorted(h.items(), key=lambda x: -x[1])[:24]))
