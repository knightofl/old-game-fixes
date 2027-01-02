#!/usr/bin/env python3
"""그래픽 ROM과 PROM -> PC 엔진 자료(pce/gen/세트). 사용법: make_gfx.py [mikie | mikiej]. 두 세트는 프로그램과 색이 같고 그림만 다르다.
만드는 것: tiles.bin(VRAM 배경 타일), combo.bin(타일 번호와 뒤집기 -> BAT의 타일 번호), sprites.bin, palette.bin, gfx.inc.
아케이드 모니터는 돌려 놓았으므로 그림도 여기서 돌린다. 배경 타일의 뒤집기는 PC 엔진에 없어서, 쓰이는 (번호, 뒤집기) 조합마다 타일을 만든다.
조합 목록 pce/tools/combos.txt는 MAME 기록(tools/mame/portprof.lua)에서 모은 것이다."""
import os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); SET = (sys.argv[1:] or ["mikie"])[0]; G = f"{ROOT}/pce/gen/{SET}/"
sys.path.insert(0, ROOT + "/tools")
import gfx
os.makedirs(G, exist_ok=True)
CHR, SPR = (files for files, _ in gfx.SHEETS[SET])      # 배경 ROM, 스프라이트 ROM 네 개
TILE0 = 64                              # BAT(32 x 32칸) 다음의 첫 타일


def sheet(files, layout):
    d = b"".join(gfx.read(f) for f in files); w, h = gfx.dims(layout, len(d)); px = bytearray(w * h); n = layout["size"]
    if layout["regs"] == 2: d = bytes(x for i in range(len(d) // 2) for x in (d[i], d[i + len(d) // 2])) if False else d
    for p, bits in gfx.pixels(layout, len(d)): px[p] = sum((1 << 3 - i) for i, (b, m) in enumerate(bits) if d[b] & m)
    return [[[px[(t // layout["cols"] * n + y) * w + t % layout["cols"] * n + x] for x in range(n)] for y in range(n)] for t in range(w * h // n // n)]


def turn(t):                            # 칩의 (x, y) -> 모니터의 (y, n-1-x)
    n = len(t); return [[t[x][n - 1 - y] for x in range(n)] for y in range(n)]


def bgtile(t):
    row = lambda y, p: sum(((t[y][x] >> p) & 1) << 7 - x for x in range(8))
    return bytes(b for p in (0, 2) for y in range(8) for b in (row(y, p), row(y, p + 1)))


def sprite(t):
    out = bytearray()
    for p in range(4):
        for y in range(16): w = sum(((t[y][x] >> p) & 1) << 15 - x for x in range(16)); out += bytes([w & 255, w >> 8])
    return bytes(out)


def main():
    tiles = [turn(t) for t in sheet(CHR, gfx.CHAR)]
    # ---- 배경: 조합 = 번호(9비트) | 색 RAM 비트 6(칩의 좌우 = 모니터의 상하) << 9 | 비트 7(모니터의 좌우) << 10
    def combo(c):
        t = tiles[c & 511]
        if c & 0x200: t = t[::-1]
        if c & 0x400: t = [r[::-1] for r in t]
        return bgtile(t)
    seen = [int(x, 16) for x in open(ROOT + "/pce/tools/combos.txt").read().split()]
    slot, pat = {}, []
    def add(c):
        b = combo(c)
        if b not in slot: slot[b] = TILE0 + len(pat); pat.append(b)
    add(0x10)                           # 첫 타일 = 빈칸
    for c in seen: add(c)
    n0 = len(pat)
    for c in range(512): add(c)
    n1 = len(pat)
    allpat = len({combo(c) for c in range(2048)})
    word, miss = [], 0
    for c in range(2048):
        s = slot.get(combo(c))
        if s is None: miss += 1; s = slot[combo(c & 511)]      # 본 적 없는 뒤집기: 뒤집지 않은 그림으로
        word.append(s)
    # BAT에 쓰기 좋은 차례: 색 RAM 비트 5(번호 비트 8), 6, 7이 쪽 번호 0-7
    idx = lambda page, code: code | (page & 1) << 8 | (page & 2) << 8 | (page & 4) << 8
    lo = bytes(word[idx(p, c)] & 255 for p in range(8) for c in range(256)); hi = bytes(word[idx(p, c)] >> 8 for p in range(8) for c in range(256))
    open(G + "combo.bin", "wb").write(lo + hi); open(G + "tiles.bin", "wb").write(b"".join(pat))
    # ---- 스프라이트: 번호 0-255 = 첫 묶음, 256-511 = 둘째 묶음
    spr = []
    for lay in (gfx.SPRITE, gfx.SPRITE2): spr += [turn(t) for t in sheet(SPR, lay)]
    open(G + "sprites.bin", "wb").write(b"".join(sprite(t) for t in spr))
    # ---- 색: 뱅크 8개 x (배경 256색, 스프라이트 256색), 한 색이 2바이트
    R, Gr, B, CL, SL = (gfx.read(gfx.PROMS[n]) for n in ("palette_red", "palette_green", "palette_blue", "char_lookup", "sprite_lookup"))
    lev = lambda v: (v & 1) * 0x0E + (v >> 1 & 1) * 0x1F + (v >> 2 & 1) * 0x43 + (v >> 3 & 1) * 0x8F
    memo = {}
    def col(i):
        """4비트 세 개를 3비트 세 개로. 채널마다 반올림하면 회색이 녹색을 띠므로 밝기와 색 차이를 함께 견줘 고른다"""
        c = (lev(R[i]), lev(Gr[i]), lev(B[i]))
        if c not in memo:
            def err(q):
                d = [q[k] * 255 / 7 - c[k] for k in range(3)]; y = .3 * d[0] + .59 * d[1] + .11 * d[2]
                return y * y + (d[0] - y) ** 2 + (d[2] - y) ** 2
            memo[c] = min(((r, g, b) for r in range(8) for g in range(8) for b in range(8)), key=err)
        r, g, b = memo[c]; return g << 6 | r << 3 | b
    pal = b""
    for bank in range(8):
        for look, add16 in ((CL, 16), (SL, 0)):
            for i in range(256): pal += col(bank * 32 + add16 + (look[i] & 15)).to_bytes(2, "little")
    open(G + "palette.bin", "wb").write(pal)
    end = (TILE0 + len(pat)) * 16; cache = (end + 63) // 64 * 64
    ncell = min(252, (0x7F00 - cache) // 64)
    # 마스크 스프라이트의 색: 뱅크마다 검정인 (팔레트, 펜)
    black = {b: [(p, i) for p in range(16) for i in range(1, 16) if pal[b * 1024 + 512 + (p * 16 + i) * 2:][:2] == b"\0\0"] for b in range(8)}
    common = set.intersection(*(set(v) for v in black.values()))
    mpal, mpen = max(sorted(common), key=lambda v: v[0] == 0)
    open(G + "gfx.inc", "w").write(f"NTILE   = {len(pat)}                   ; 배경 타일의 수\nTILE0   = {TILE0}                     ; 첫 배경 타일의 번호. 빈칸이다\nVR_TILE = TILE0 * 16\nVR_SPR  = ${cache:04X}                  ; 스프라이트 무늬 캐시\nNCELL   = {ncell}                    ; 그 칸의 수(16 x 16, 64워드씩)\nMASKPAL = {mpal}\nMASKPEN = {mpen}                      ; 여덟 색 뱅크 모두에서 검정인 스프라이트 색\n")
    print(SET, "조합", len(seen), "무늬", n0, "뒤집지 않은 것까지", n1, "전체", allpat, "없는 조합", miss, "캐시 칸", ncell, "검정", sorted(common)[:8], {b: len(v) for b, v in black.items()})


if __name__ == "__main__": main()
