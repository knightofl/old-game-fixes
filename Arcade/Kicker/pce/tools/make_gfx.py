#!/usr/bin/env python3
"""Arcade graphics ROMs and PROMs -> PC Engine tiles, sprites, palettes and tables in pce/build/ (.bin).

Pictures are turned 90 degrees (the arcade monitor stands on its side), so the PC Engine shows them upright.
usage: python3 pce/tools/make_gfx.py [kicker|shaolins]      (the sets differ only in the title logo tiles)
"""
import os, struct, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
R, OUT = ROOT + "/roms/", os.environ.get("PCE_OUT", ROOT + "/pce/build") + "/"
rd = lambda *n: b"".join(open(R + x, "rb").read() for x in n)
SET = sys.argv[1] if len(sys.argv) > 1 else "shaolins"
tiles = rd("shaolinb/6.i1", "shaolins/477j07.a11") if SET == "shaolins" else rd("477k06.a10", "477k07.a11")
spr = rd("477k02.h15", "477k01.h14")
rom = rd("477l03.d9", "477l04.d10", "477l05.d11")
red, green, blue, clook, slook = (rd(n) for n in ("477j10.a12", "477j11.a13", "477j12.a14", "477j09.b8", "477j08.f16"))
b = lambda a: rom[a - 0x6000]
w = lambda a: b(a) << 8 | b(a + 1)

def decode(d, n, size, stride):
    half = len(d) * 4; xs = [g * 64 + i for g in range(size // 4) for i in range(4)]
    ys = [y * 8 for y in range(8)] + [y * 8 for y in range(32, 40)]
    out = []
    for y in range(size):
        row = []
        for x in range(size):
            v = 0
            for p in (half + 4, half, 4, 0):
                bit = n * stride * 8 + p + xs[x] + ys[y]; v = v * 2 + (d[bit >> 3] >> (7 - (bit & 7)) & 1)
            row.append(v)
        out.append(row)
    return [[out[size - 1 - x][y] for x in range(size)] for y in range(size)]          # upright

def pce_tile(px):
    o = bytearray(32)
    for y in range(8):
        for p in range(4):
            o[y * 2 + (p & 1) + (16 if p > 1 else 0)] = sum((px[y][x] >> p & 1) << (7 - x) for x in range(8))
    return bytes(o)
def pce_sprite(px):
    return b"".join(struct.pack("<H", sum((px[y][x] >> p & 1) << (15 - x) for x in range(16))) for p in range(4) for y in range(16))

T = [decode(tiles, n, 8, 16) for n in range(512)]
S = [decode(spr, n, 16, 64) for n in range(256)]

# mirrored background tiles: the PC Engine cannot mirror them, so the ones the stage maps need get their own copy
flips = set()
for s in range(5):
    end, ov, bank = w(0xC62B + 2 * s + 2), w(0xDC5D + 2 * s), (b(0xC0C9 + s) & 0x40) << 2
    for col in range(42):
        top = end - 27 * (41 - col); q = w(ov + 2 * col)
        while b(q) != 0xFF:
            r = b(q) & 127
            if r < 27: flips.add(b(top - 1 - r) | bank)
            if b(q) & 128: break
            q += 1
flips = sorted(flips); assert len(flips) <= 255
ftab = bytearray(512); fdata = bytes(32)                       # number 0 = no mirrored copy
for n, t in enumerate(flips, 1): ftab[t] = n; fdata += pce_tile([r[::-1] for r in T[t]])

# sprite pens that the colour lookup sends to colour 0 are transparent: separate patterns for the pairs in use
VARIANT = [(5, 0x20), (5, 0x23), (6, 0x23)]
var = b"".join(pce_sprite([[p if slook[c * 16 + p] & 15 else 0 for p in r] for r in S[n]]) for c, n in VARIANT)

W = [1 / 2200, 1 / 1000, 1 / 470, 1 / 220]
lvl = [sum(W[i] for i in range(4) if v >> i & 1) / sum(W) for v in range(16)]        # brightness 0..1 of a PROM value
def oklab(r, g, b_):                                           # perceptual colour space (Bjorn Ottosson), input 0..1 sRGB
    r, g, b_ = ((c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4) for c in (r, g, b_))
    l, m, s = ((x * r + y * g + z * b_) ** (1 / 3) for x, y, z in ((.4122214708, .5363325363, .0514459929), (.2119034982, .6806995451, .1073969566), (.0883024619, .2817188376, .6299787005)))
    return .2104542553 * l + .7936177850 * m - .0040720468 * s, 1.9779984951 * l - 2.4285922050 * m + .4505937099 * s, .0259040371 * l + .7827717662 * m - .8086757660 * s
PCE = {g << 6 | r << 3 | u: oklab(r / 7, g / 7, u / 7) for g in range(8) for r in range(8) for u in range(8)}
memo = {}
def colour(i):                                                 # nearest of the 512 colours
    k = red[i] & 15, green[i] & 15, blue[i] & 15
    if k not in memo:
        t = oklab(*(lvl[c] for c in k)); memo[k] = min(PCE, key=lambda n: sum(w * (x - y) ** 2 for w, x, y in zip((1, 2, 2), PCE[n], t)))
    return memo[k]
pal = b""
for bank in range(6):
    pal += b"".join(struct.pack("<H", colour(bank << 5 | 16 | clook[i] & 15)) for i in range(256))
    pal += b"".join(struct.pack("<H", colour(bank << 5 | slook[i] & 15) if i else 0) for i in range(256))

bat_hi = bytes((a & 15) << 4 | 1 + (a >> 6 & 1) for a in range(256))
# tone periods: SN76489 at 1.536 MHz (f = 48000 / p) -> PSG (f = 3579545 / 32 / p); the second chip uses half of it
per = [min(4095, round(3579545 / 32 / 48000 * (p or 1024))) for p in range(1024)]
out = {"tiles": b"".join(map(pce_tile, T)), "flips": fdata, "sprites": b"".join(map(pce_sprite, S)), "variants": var, "palettes": pal,
       "fliptab": bytes(ftab), "bathi": bat_hi, "perlo": bytes(p & 255 for p in per), "perhi": bytes(p >> 8 for p in per)}
os.makedirs(OUT, exist_ok=True)
for n, d in out.items(): open(OUT + n + ".bin", "wb").write(d)
print(SET, {n: len(d) for n, d in out.items()})
