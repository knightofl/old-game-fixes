#!/usr/bin/env python3
"""Pictures for the PC Engine from the arcade ROMs: pce/gen/*.bin and gfx.inc.

bg:   16x16 background tiles become 4 patterns; every (tile, flip) gets a fixed VRAM slot such that tiles that can be on the
      screen together never share a slot (graph colouring over all camera positions).
spr:  poses of the sprite CPU become PCE sprites (16x16 .. 32x32) over blocks of 4 cells.
"""
import collections, os, struct, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); sys.path.insert(0, ROOT + "/tools")
import gen  # noqa: E402
OUT = ROOT + "/pce/gen/"; os.makedirs(OUT, exist_ok=True)
rd = lambda n: open(f"{ROOT}/regions/{n}.bin", "rb").read()
g = gen.Gen("main"); inc = []; blobs = {}
def fx(a, n, b=None): return g.bytes((b, a), n)
def w16(a, b=None): return g.word((b, a))
def lab(n): return next(k for k, v in g.name.items() if v == n)

# ---------------------------------------------------------------- pixels
def tile16(d, t):
    H = len(d) // 2; px = []
    for y in range(16):
        r = []
        for x in range(16):
            o = t * 64 + (32 if x & 8 else 0) + (16 if x & 4 else 0) + y; s = 3 - (x & 3); a, b = d[H + o], d[o]
            r.append((a >> s & 1) << 3 | (a >> s + 4 & 1) << 2 | (b >> s & 1) << 1 | b >> s + 4 & 1)
        px.append(r)
    return px
# MAME: planes { RGN/2+0, RGN/2+4, 0, 4 }, first plane = most significant bit; bit offsets count from the msb of a byte
def tile16(d, t):   # noqa: F811
    H = len(d) // 2; px = []
    for y in range(16):
        r = []
        for x in range(16):
            o = t * 64 + (x >> 2) * 16 + y; s = 7 - (3 - (x & 3)); v = 0
            for base, add in ((H, 0), (H, 4), (0, 0), (0, 4)): v = v << 1 | d[base + o] >> (s - add) & 1
            r.append(v)
        px.append(r)
    return px
def char8(d, c):
    px = []
    for y in range(8):
        r = []
        for x in range(8):
            o = {0: 1, 1: 0, 2: 65, 3: 64, 4: 129, 5: 128, 6: 193, 7: 192}[x]; v = 0
            for p in (0, 2, 4, 6): b = o + p + y * 8; v = v << 1 | d[c * 32 + (b >> 3)] >> (7 - (b & 7)) & 1
            r.append(v)
        px.append(r)
    return px
def bgpat(px):          # 8x8 -> 32 bytes
    o = bytearray(32)
    for y in range(8):
        for p in range(4): o[(p >> 1) * 16 + y * 2 + (p & 1)] = sum((px[y][x] >> p & 1) << 7 - x for x in range(8))
    return bytes(o)
def sprcell(px):        # 16x16 -> 128 bytes
    o = b""
    for p in range(4):
        for y in range(16): o += struct.pack("<H", sum((px[y][x] >> p & 1) << 15 - x for x in range(16)))
    return o

# ---------------------------------------------------------------- background
til, spr, chars = rd("tiles"), rd("sprites"), rd("chars")
wm = fx(0xEA44, 2 + 28 * 6); W, H = wm[0], wm[1]; scr = {}
for r in range(H):
    for c in range(W):
        v = wm[2 + r * W + c]
        if not v: continue
        n = g.byte((None, w16(0xEC24 + 2 * (v >> 5)) + (v & 31))); d = w16(0xEC66 + 2 * n); a = 0x4000 + ((d & 255) << 9)
        scr[c, H - 1 - r] = [w16(a + 2 * i, d >> 13) for i in range(256)]
key_map = lambda w: (w & 0x7FF, w >> 15)
key_ram = lambda w: (w & 0x7FF, w >> 14 & 1)
def tile(x, y):
    s = scr.get((x >> 4, y >> 4)); return None if s is None else key_map(s[(15 - (y & 15)) * 16 + (x & 15)])
extra = collections.defaultdict(set)      # animated cells: (x, y) in tiles -> tiles
def ex(X, Y, w): assert w >> 15 == 0, hex(w); extra[X >> 4, Y >> 4].add(key_ram(w))
words = lambda a, n, b=0: [w16(a + 2 * i, b) for i in range(n)]
for place, tabs in ((0x5413, (0x5459, 0x5495)), (0x5419, (0x5477, 0x5495))):
    X, Y = w16(place, 0), w16(place + 4, 0)
    for t in tabs:
        for i, v in enumerate(words(t, 15)): ex(X + g.byte((0, 0x541F + 2 * i)), Y + g.byte((0, 0x541F + 2 * i + 1)), v)
for a in (0x56F4, 0x5707):
    X, Y = w16(a, 0), w16(a + 2, 0); fr, n = g.byte((0, a + 7)), g.byte((0, a + 8)); cells = w16(a + 9, 0)
    for f in range(fr):
        for i, v in enumerate(words(w16(a + 11 + 2 * f, 0), n)): c = g.byte((0, cells + i)); ex(X + (c & 0xF0), Y + ((c & 15) << 4), v)
for a in range(0x5BF7, 0x5C39, 11):
    X, Y = w16(a, 0), w16(a + 4, 0); n = g.byte((0, a + 6)) + 1
    for i, v in enumerate(words(w16(a + 9, 0), n)): ex(X + g.byte((0, 0x5C39 + 2 * i)), Y + g.byte((0, 0x5C39 + 2 * i + 1)), v)
for a in (0x7EA5, 0x7EA9):
    for t in (0x7EB5, 0x7EC1, 0x7ECD):
        for i, v in enumerate(words(t, 6, 4)): ex(w16(a, 4) + g.byte((4, 0x7ED9 + 2 * i)), w16(a + 2, 4) + g.byte((4, 0x7ED9 + 2 * i + 1)), v)
wins = []
for (c, r) in sorted(scr):
    for x0 in range(c * 16, c * 16 + 16):
        for y0 in range(r * 16, r * 16 + 16):
            t = set(); void = 0
            for y in range(y0, y0 + 16):
                for x in range(x0, x0 + 18):
                    v = tile(x, y)
                    if v is None: void += 1
                    else: t.add(v)
                    if (x, y) in extra: t |= extra[x, y]
            if void <= 76: wins.append(((x0, y0), t))
rows = []                                 # staff roll: 16 tiles per row, page number = high byte of the scroll position
for p in range(9):
    pg = g.byte((3, 0x76C0 + p)); ta, aa = w16(0x76DB + 2 * pg, 3), w16(0x76C9 + 2 * pg, 3)
    for r in range(16): rows.append({key_ram(g.byte((3, aa + r)) << 8 | g.byte((3, ta + r * 16 + i))) for i in range(16)})
rows[16].add(key_ram(0x5500 | g.byte((3, w16(0x76DB + 2 * g.byte((3, 0x76C1)), 3) + 11))))      # b3:7654 corrects one tile
for i in range(len(rows) - 15): wins.append(((0x1000, i), set().union(*rows[i:i + 16]) | {(0, 0), (0x7FF, 0)}))
adj = collections.defaultdict(set); first = {}
for p, t in wins:
    t.add((0, 0))
    for a in t: adj[a] |= t; first.setdefault(a, p)
best = None
for order in (sorted(adj, key=lambda a: (-len(adj[a]), a)), sorted(adj, key=lambda a: (first[a], a))):
    col = {}
    for a in order:
        used = {col[b] for b in adj[a] if b in col}; k = 0
        while k in used: k += 1
        col[a] = k
    if best is None or max(col.values()) < max(best.values()): best = col
col = best; nslot = max(col.values()) + 1
ids = sorted(col); share = collections.Counter(); K = {}
for a in ids: K[a] = share[col[a]]; share[col[a]] += 1
assert max(share.values()) < 255
pats = {}; idx = []
for t, f in ids:
    px = tile16(til, t)
    if f: px = [r[::-1] for r in px]
    idx.append([pats.setdefault(bgpat([r[qx:qx + 8] for r in px[qy:qy + 8]]), len(pats)) for qy in (0, 8) for qx in (0, 8)])
blobs["bg_pat"] = b"".join(pats)
# tab bank: tile -> first id (lo, hi; b7 = the first id is the mirrored one, b6 = both exist), id -> slot; 3 banks of 8 byte pattern records, K behind them
firstid = {}; fl = {}
for n, (t, f) in enumerate(ids): firstid.setdefault(t, n); fl.setdefault(t, []).append(f)
assert len(ids) <= 0x900
blobs["bg_tab"] = bytes(firstid.get(t, 0) & 255 for t in range(2048)) + bytes(firstid.get(t, 0) >> 8 | (0x80 if fl.get(t, [0])[0] else 0) | (0x40 if len(fl.get(t, [])) == 2 else 0) for t in range(2048)) + bytes(col[a] for a in ids).ljust(0x900, b"\0")
blobs["bg_idx"] = b"".join(struct.pack("<4H", *i) for i in idx).ljust(0x5000, b"\0") + bytes(K[a] + 1 for a in ids).ljust(0x900, b"\0")
# world map: screen -> high byte of the address in the 4000 window, bank (0 = nothing there)
sc = [[0, 0] for _ in range(28 * 6)]
for r in range(H):
    for c in range(W):
        v = wm[2 + r * W + c]
        if v: n = g.byte((None, w16(0xEC24 + 2 * (v >> 5)) + (v & 31))); d = w16(0xEC66 + 2 * n); sc[(H - 1 - r) * 28 + c] = [0x40 + ((d & 255) << 1), d >> 13]
blobs["screens"] = bytes(x[0] for x in sc) + bytes(x[1] for x in sc)
# palettes: rows as in the ROM (0GRB words), sets of 8 row numbers
prow = {}; ps = []
for base_, n in ((0xEED5, 6), (0xF7E5, 1), (0xF215, 13)):
    for i in range(n * 8):
        a = w16(base_ + 2 * i); a = a if a >= 0xEE00 else w16(0xF215); ps.append(prow.setdefault(bytes(fx(a, 32)), len(prow)))
blobs["palsets"] = bytes(ps); blobs["palrows"] = b"".join(prow)
print("palette rows", len(prow), "pal_sets_fg at", hex(lab("pal_sets_fg")[1]))
# staff roll rows: per row attribute and 16 tiles, 9 pages of 16 rows
cr = b""
for p in range(9):
    pg = g.byte((3, 0x76C0 + p)); ta, aa = w16(0x76DB + 2 * pg, 3), w16(0x76C9 + 2 * pg, 3)
    for r in range(16): cr += bytes([g.byte((3, aa + r))]) + bytes(fx(ta + r * 16, 16, 3))
blobs["credits"] = cr
inc += [f"BG_SLOTS = {nslot}", f"; {len(ids)} tiles with flips, {len(pats)} patterns, at most {max(share.values())} tiles per slot"]
print("background:", len(ids), "tiles,", nslot, "slots,", len(pats), "patterns")

# ---------------------------------------------------------------- sprites
sub = rd("sub_c000"); B = lambda a: sub[a - 0xC000]; SW = lambda a: B(a) << 8 | B(a + 1); s8 = lambda v: v - 256 if v > 127 else v
gn = gen.Gen("sub").notes.data; sets = [SW(0xC2EF + 2 * i) for i in range(36)]; tabs = sorted(set(sets)); cellno = {}; cells = []
def cell(t):
    d = sprcell(tile16(spr, t) if isinstance(t, int) else t)      # number of a tile, or 16 rows of dots (tighten)
    if d not in cellno: cellno[d] = len(cellno)
    return cellno[d]
def pose(a):
    h = B(a); a += 1; c = run = sh = None; out = []
    if h & 0x80: c = B(a); a += 1
    if h & 0x40: run = B(a); a += 1
    if h & 0x20: sh = SW(a); a += 2
    for _ in range(h & 31):
        at = c
        if at is None: at = B(a); a += 1
        if run is not None: tl = run; run = run + (2 if at & 0x80 else 1) & 255
        else: tl = B(a); a += 1
        if sh is not None: dx, dy = s8(B(sh)), s8(B(sh + 1)); sh += 2
        else: dx, dy = s8(B(a)), s8(B(a + 1)); a += 2
        tall = at >> 7; t = ((at & 15) << 8 | tl) & ~tall
        out.append(dict(t=t, tall=tall, flip=at >> 6 & 1, sel=at >> 4 & 3, dx=dx, e=-dy + (0 if tall else 8)))     # e: top line, larger = lower
    return out
def tighten(parts):
    """Rows of single cells cut again from their first used column on, if that saves a cell. The garage door of mission 1 is 78 dots wide but
    lies across 6 cells; with the kidnappers beside it the line had 19 cells, more than the 16 of the PC Engine, and a hole appeared in the door."""
    out = []
    for e in sorted({p["e"] for p in parts}):
        row = [p for p in parts if p["e"] == e]; assert not any(p["tall"] for p in row) and len({p["sel"] for p in row}) == 1; dots = {}
        for p in row:                                                   # later parts are in front
            for y, r in enumerate(tile16(spr, p["t"])):
                for x, v in enumerate(r[::-1] if p["flip"] else r):
                    if v: dots[p["dx"] + x, y] = v
        if not dots: continue
        l, r = min(x for x, _ in dots), max(x for x, _ in dots); n = (r - l) // 16 + 1
        if n >= len(row): out += row; continue
        for i in range(n):
            out.append(dict(t=[[dots.get((l + 16 * i + x, y), 0) for x in range(16)] for y in range(16)], tall=0, flip=0, sel=row[0]["sel"], dx=l + 16 * i, e=e))
    return out
TIGHT = {(sets[0x14], p) for p in range(1, 6)}            # poses of the door panels: closed and four steps of opening
def pack(parts):
    """-> blocks (lists of 4 cells), sprites (cell position, attribute, sel, e, dx, mirrored dx)"""
    parts = parts[::-1]; used = set(); units = []        # first PCE sprite is in front
    for i, p in enumerate(parts):
        if i in used: continue
        used.add(i); m = None
        for j in range(i + 1, len(parts)):
            q = parts[j]
            if j in used or any(p[k] != q[k] for k in ("tall", "flip", "sel", "e")): continue
            if abs(p["dx"] - q["dx"]) == 16: m = j; break
        if m is not None: used.add(m); q = parts[m]; units.append((p, q) if p["dx"] < q["dx"] else (q, p))
        else: units.append((p,))
    # two single 16x16 above each other -> 16x32
    blocks = []; free = {2: [], 1: []}; spr_ = []
    size = lambda u: len(u) * (1 + u[0]["tall"])
    def new(): blocks.append([None] * 4); return len(blocks) - 1
    for u in sorted(units, key=lambda u: -size(u)):
        l, w, tall, fl = u[0], len(u), u[0]["tall"], u[0]["flip"]; order = u[::-1] if fl else u
        if w == 2 and tall: b = new(); pos = b * 4; put = {0: 0, 1: 2, 2: 1, 3: 3}; cs = [(0, order[0]["t"]), (2, order[0]["t"] + 1), (1, order[1]["t"]), (3, order[1]["t"] + 1)]
        elif w == 2 or tall:
            want = (0, 1) if w == 2 else (0, 2); pos = None
            for b, bl in enumerate(blocks):
                for base in ((0, 2) if w == 2 else (0, 1)):
                    if bl[base] is None and bl[base + want[1]] is None: pos = b * 4 + base; break
                if pos is not None: break
            if pos is None: pos = new() * 4
            cs = [(pos % 4, order[0]["t"]), (pos % 4 + want[1], order[1]["t"] if w == 2 else order[0]["t"] + 1)]
        else:
            pos = next((b * 4 + i for b, bl in enumerate(blocks) for i in range(4) if bl[i] is None), None)
            if pos is None: pos = new() * 4
            cs = [(pos % 4, l["t"])]
        for i, t in cs: blocks[pos // 4][i] = cell(t)
        dxm = -l["dx"] - (16 if w == 2 else 0)
        spr_.append((units.index(u), (pos, fl << 3 | (w - 1) | tall << 4, l["sel"], l["e"], l["dx"], dxm)))
    return blocks, [x for _, x in sorted(spr_, key=lambda z: z[0])]
bad = []
def safe(a, tight=False):
    if a < 0xC337 or a > 0xFFF0 or not 0 < (B(a) & 31) <= 24: bad.append(a); return [], []
    try: return pack(tighten(pose(a)) if tight else pose(a))
    except IndexError: bad.append(a); return [], []
recs = []; base = {}; nspr = []; nblk = []
for t in tabs:
    n = gn[None, t][0] // 2; base[t] = len(recs)
    for p in range(n):
        a = SW(t + 2 * p); bl, sp = safe(a, (t, p) in TIGHT)
        if len(sp) > 24 or len(bl) > 8: bl, sp = [], []
        r = bytes([len(bl), len(sp)])
        for b in bl:
            for c in b: r += struct.pack("<H", 0xFFFF if c is None else c)
        for pos, at, sel, e, dx, dxm in sp:
            if not (-128 <= e <= 127 and -128 <= dx <= 127 and -128 <= dxm <= 127): print("range", hex(t), hex(p), e, dx, dxm); e, dx, dxm = (max(-128, min(127, v)) for v in (e, dx, dxm))
            r += struct.pack("BBBbbb", pos * 2, at, sel, e, dx, dxm)
        recs.append(r); nspr.append(len(sp)); nblk.append(len(bl))
data = bytearray(); ptr = []
for r in recs:
    if (len(data) & 0x1FFF) + len(r) > 0x2000: data += bytes(0x2000 - (len(data) & 0x1FFF))
    ptr.append(len(data)); data += r
blobs["pose"] = bytes(data); 
cd = bytearray(); cp, ch = [], []         # cells without their empty rows at the top and the bottom; units of 8 bytes, never across a bank
for c in sorted(cellno, key=cellno.get):
    r = [y for y in range(16) if any(c[q * 32 + y * 2 + j] for q in range(4) for j in (0, 1))] or [0]; a, n = r[0], r[-1] - r[0] + 1
    if len(cd) // 8192 != (len(cd) + 8 * n - 1) // 8192: cd += bytes(-len(cd) % 8192)
    cp.append(len(cd) // 8); ch.append(a << 4 | n - 1); cd += b"".join(c[q * 32 + a * 2:q * 32 + (a + n) * 2] for q in range(4))
assert len(cp) <= 0xE00 and max(cp) < 65536
blobs["cells"] = bytes(cd); blobs["cellix"] = bytes(x & 255 for x in cp).ljust(0xE00, b"\0") + bytes(x >> 8 for x in cp); blobs["cellhdr"] = bytes(ch)
P = len(ptr); blobs["posetab"] = bytes(p & 255 for p in ptr).ljust(1024, b"\0") + bytes(p >> 8 & 31 for p in ptr).ljust(1024, b"\0") + bytes(p >> 13 for p in ptr).ljust(1024, b"\0") \
    + bytes(base[t] & 255 for t in sets) + bytes(base[t] >> 8 for t in sets) + bytes(sub[0x27F:0x27F + 108])
inc += [f"; {P} poses, {len(cellno)} cells", "PT_LO = 0", "PT_HI = $400", "PT_BANK = $800", "PT_SETLO = $C00", "PT_SETHI = $C24", "PT_COL = $C48"]
print("sprites:", P, "poses,", len(cellno), "cells, sprites per pose max", max(nspr), "sum parts", sum(nspr), "blocks max", max(nblk), "pose data", len(data))

# ---------------------------------------------------------------- title: dragon (sprites + tiles) as background, letters as sprites
dr = {}; pal = {}                          # 8x8 cells on the screen grid (arcade tile map coordinates)
a = lab("title_bg_tbl")[1]
for r in range(9):
    v = (w16(a, 0) - 0x3000) >> 1; a += 2; cx, cy = v & 15 | v >> 4 & 16, v >> 4 & 15 | v >> 5 & 16
    for i in range(4):
        t = 0x700 | g.byte((0, a)); a += 1; px = tile16(til, t)
        for q in range(4): dr[(cx + i) * 2 + (q & 1), cy * 2 + (q >> 1)] = ([l[(q & 1) * 8:(q & 1) * 8 + 8] for l in px[(q >> 1) * 8:(q >> 1) * 8 + 8]], 0)
a = lab("title_sprite_tbl")[1]
for row in range(13, 4, -1):
    for c in range(13, 4, -1):
        t = g.byte((0, a)); a += 1
        if t == 0xFF: continue
        px = tile16(spr, 0x300 | t); sx = 240 - (c * 16 & 255); sy = 232 - (row * 16 & 255) + 8       # tile map line = bitmap line + 8
        for q in range(4): dr[sx // 8 + (q & 1), sy // 8 + (q >> 1)] = ([l[(q & 1) * 8:(q & 1) * 8 + 8] for l in px[(q >> 1) * 8:(q >> 1) * 8 + 8]], 1)
solid = {v for l in tile16(til, 0x7FF) for v in l}; assert len(solid) == 1; tv = solid.pop()      # colour of the empty tile <-> colour 0: the backdrop follows the flash
inc.append(f"TITLE_BACK = {tv}"); print("title backdrop colour", tv)
for k, (px, p) in dr.items():
    if p == 0: dr[k] = ([[tv if v == 0 else 0 if v == tv else v for v in l] for l in px], 0)
tp = {bytes(32): 0}; tm = {}
for k, (px, p) in dr.items(): tm[k] = (tp.setdefault(bgpat(px), len(tp)), p)
ys = [y for _, y in tm]; print("title: cells", len(tm), "patterns", len(tp), "x", min(x for x, _ in tm), max(x for x, _ in tm), "y", min(ys), max(ys))
blobs["title_pat"] = b"".join(tp)
blobs["title_map"] = b"".join(struct.pack("<H", (lambda t: t[0] | (15 if t[1] else 0) << 12)(tm.get((x, y), (0, 0)))) for y in range(32) for x in range(1, 31))
lt = {}
for n in range(4):
    a = w16(lab("title_block_tbl")[1] + 2 * n, 0); v = (w16(a, 0) - 0x1800) >> 1; w, h, at = fx(a + 2, 3, 0); a += 5
    for y in range(h):
        for x in range(w):
            c = g.byte((0, a)); a += 1
            if c != 0xFF: lt[(v & 31) + x, (v >> 5) + y] = ((at & 7) << 8 | c, at >> 5)
print("letters", len(lt), "palettes", collections.Counter(p for _, p in lt.values()), "x", min(x for x, _ in lt), max(x for x, _ in lt), "y", min(y for _, y in lt), max(y for _, y in lt))
tcells = []; tsat = []
y0 = min(y for _, y in lt) & ~1
for cy in range(y0, 32, 4):               # 32x32 sprites
    for cx in range(1, 31, 4):
        for p in sorted({v[1] for v in lt.values()}):
            blk = []
            for q in range(4):
                bx, by = cx + 2 * (q & 1), cy + 2 * (q >> 1); px = [[0] * 16 for _ in range(16)]
                for j in range(4):
                    c = lt.get((bx + (j & 1), by + (j >> 1)))
                    if c and c[1] == p:
                        d = char8(chars, c[0] & 1023)
                        for yy in range(8):
                            for xx in range(8): px[yy + 8 * (j >> 1)][xx + 8 * (j & 1)] = d[yy][xx]
                blk.append(sprcell(px))
            if any(any(b) for b in blk): tsat.append((64 + cy * 8 - 16, 32 + cx * 8 - 8, len(tcells) // 4, p)); tcells += blk
print("title letters:", len(tsat), "sprites of 32x32,", len(tcells), "cells; most per line", max(collections.Counter(s[0] for s in tsat).values()) * 2)
blobs["title_spr"] = b"".join(tcells); blobs["title_sat"] = b"".join(struct.pack("<HHBB", *s) for s in tsat)
inc += [f"TITLE_PATS = {len(tp)}", f"TITLE_LET = {len(tsat)}", f"TITLE_CELLS = {len(tcells)}"]
font = [bgpat(char8(chars, c)) for c in range(1024)]; tl = {c[0] & 1023 for c in lt.values()}; fx_ = {bytes(32): 0}; fi = []
for c in range(1024): fi.append(0 if c in tl else fx_.setdefault(font[c], len(fx_)))
fi[0x62] = 0                              # the black frame around the picture lies outside of the 240 x 224 picture
blobs["font"] = b"".join(fx_); blobs["fontidx"] = bytes(i & 255 for i in fi) + bytes(i >> 8 for i in fi)
inc.append(f"FONT_N = {len(fx_)}")
for n, d in blobs.items(): open(OUT + n + ".bin", "wb").write(d); print(f"  {n:10} {len(d):7}")
print("total", sum(map(len, blobs.values()))); open(OUT + "gfx.inc", "w").write("\n".join(inc) + "\n")
