#!/usr/bin/env python3
"""콘트라의 그래픽을 PC 엔진용으로 바꾼다 -> pce/gen/*.bin, gfx.inc. 사용법: python3 -I pce/tools/make_gfx.py

원본은 화면을 90도 돌려 쓴다: 칩의 x = 모니터의 아래쪽, 칩의 y = 모니터의 왼쪽. 여기서 모든 그림을 미리 돌려 둔다.
배경: 칩 두 개의 층을 합쳐 한 장의 타일로 만든다. 점의 값은 "논리 색" L(0-63: 칩 1의 색 0-31, 칩 2의 색 32-63)이고,
PC 엔진 팔레트의 각 칸이 어느 L을 보이는지는 실행 중의 표(pal_map)가 정한다. 그래서 원본의 팔레트 애니메이션이 그대로 돈다.
  pat.bin     타일 무늬, 32바이트씩, 스테이지마다 이어진 번호
  slot.bin    스테이지의 무늬 번호 -> VRAM 타일 번호(워드). 같은 화면에 함께 나오는 무늬끼리는 겹치지 않게 미리 정한다
  pair.bin    32 x 32 블록 조합마다 워드 16개: 팔레트 << 12 | 스테이지의 무늬 번호
  strip.bin   스크롤 스테이지의 32픽셀 띠마다 조합 번호 8개, 팔레트 변경 목록의 주소
  scene.bin   한 화면짜리 그림(정지 스테이지, 기지의 방과 핵의 울타리, 타이틀), 블록 교체
  cells.bin, cellhdr.bin, celldir.bin    스프라이트 셀
"""
import collections, copy, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + "/../../tools")
import edit
ROOT = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + "/../.."); OUT = ROOT + "/pce/gen/"
B, T, _, _ = edit.load(); o = {k: v[4] for k, v in B.items()}; g = edit.Gfx(B, o); W = edit.words
TILE0 = 128                     # 첫 타일의 번호: VRAM $0800, BAT 뒤
WIN = 9                         # 동시에 살아 있는 띠의 수(화면 7-8개 + 가장자리)
strip = [W(o["map_strips"][i * 16:i * 16 + 16]) for i in range(len(o["map_strips"]) // 16)]; LEN = W(o["stage_lengths"])
cache = {}
def raw(chip, code, attr):
    """칩의 타일 -> 논리 색 64개, 칩의 줄 순서(y, x). None = 투명"""
    k = (chip, code, attr)
    if k not in cache:
        n = code | (attr >> 7) << 8 | (attr >> 3 & 15) << 9; d = g.g[chip][n * 32:n * 32 + 32]; p = 0x30 if chip else 0x10
        cache[k] = tuple(None if chip == 0 and v == 0 else p | g.prom[chip][(attr & 7) << 4 | v] & 15 for b in d for v in (b >> 4, b & 15))
    return cache[k]
over = lambda a, b: tuple(y if x is None else x for x, y in zip(a, b))
def block(chip, n, i): return raw(chip, g.t[n * 16 + i], g.c[n])
def comp(a, b, i): return over(block(0, a, i), block(1, b, i))

class Stage:
    """무늬 한 벌: 팔레트 배정, 무늬 번호, 슬롯"""
    def __init__(s, name, K, limit=16, reserve=()): s.name, s.K, s.limit, s.res = name, K, limit, set(reserve); s.pat = {}; s.wins = []; s.maxpal = 0; s.lossy = False
    def enc(s, p, pal):
        """논리 색의 타일 p를 팔레트 pal(색 -> 칸)로 부호화, 모니터 방향으로 돌린다: 32바이트"""
        r = bytearray(32)
        for y in range(8):
            for x in range(8):
                c = p[(7 - x) * 8 + y]; v = 0 if c == s.K else pal[c] if c in pal else s.near(c, pal)
                for q in range(4):
                    if v >> q & 1: r[y * 2 + (q & 1) + (q >> 1) * 16] |= 0x80 >> x
        return bytes(r)
    def near(s, c, pal):
        """팔레트에 없는 색: 가장 가까운 색의 칸(스테이지 6에서만 필요)"""
        s.miss = getattr(s, "miss", 0) + 1; q = s.rgb[c]
        return min([(sum((a - b) ** 2 for a, b in zip(q, s.rgb[v])), n) for v, n in pal.items()] + [(sum((a - b) ** 2 for a, b in zip(q, s.rgb[s.K])), 0)])[1]
    def cost(s, x, have):
        return sum(min(sum((a - b) ** 2 for a, b in zip(s.rgb[c], s.rgb[v])) for v in list(have) + [s.K]) for c in x if c not in have)
    def pid(s, e): return s.pat.setdefault(e, len(s.pat))
    def colour(s):
        adj = collections.defaultdict(set)
        for w in s.wins:
            for p in w: adj[p] |= w
        s.slot = {}
        for p in sorted(adj, key=lambda p: (-len(adj[p]), p)):
            u = {s.slot[q] for q in adj[p] if q in s.slot}; n = 0
            while n in u: n += 1
            s.slot[p] = n
        s.nslot = max(s.slot.values()) + 1

class Pals:
    """팔레트 16개. 색 묶음을 받으면 그것을 담은 팔레트 번호를 준다. t = 시각(띠), life = 마지막 사용 뒤 살아 있는 동안"""
    def __init__(s, st, life=10 ** 6): s.st, s.life = st, life; s.c = [dict() for _ in range(16)]; s.u = [-10 ** 9] * 16; s.log = []; s.fresh = [True] * 16
    def free(s, p, t): return s.u[p] < t - s.life
    def fits(s, q, p, t): return len(set(s.c[p]) | q) <= 15 if not s.free(p, t) else False
    def place(s, sets, t):
        """sets: 이 시각의 색 묶음(큰 것부터) -> {묶음: 팔레트} 또는 None"""
        K = s.st.K; r = {}; q = sorted({x - {K} for x in sets}, key=lambda x: (-len(x), sorted(x)))
        q = [x for x in q]
        lossy = s.st.lossy
        if not lossy and any(len(x) > 15 for x in q): return None
        for x in q:
            c = [p for p in range(16) if p not in s.st.res and x <= set(s.c[p])]        # 이미 다 들어 있음(살아 있지 않아도 됨)
            if c: p = max(c, key=lambda p: s.u[p])
            else:
                c = [p for p in range(16) if p not in s.st.res and s.fits(x, p, t)]
                if c: p = min(c, key=lambda p: (len(x - set(s.c[p])), -len(s.c[p])))
                else:
                    c = [p for p in range(16) if p not in s.st.res and s.free(p, t)]
                    if not c or len(x) > 15:
                        if not lossy: return None
                        p = min((p for p in range(16) if p not in s.st.res and not s.free(p, t)), key=lambda p: s.st.cost(x, s.c[p])); s.u[p] = t; r[x] = p; continue
                    p = min(c, key=lambda p: s.u[p]); s.c[p] = {}
                for v in sorted(x - set(s.c[p])):
                    used = set(s.c[p].values()); n = pref(s.st, x, v, used); s.c[p][v] = n; s.log.append((t, p * 16 + n, v))
            s.u[p] = t; r[x] = p
        s.st.maxpal = max(s.st.maxpal, sum(not s.free(p, t) for p in range(16)))
        return r
def pref(st, x, v, used):
    """색 v의 칸: 되도록 늘 같은 칸(무늬의 부호가 같아져 무늬 수가 준다)"""
    h = st.__dict__.setdefault("home", {})
    for n in h.setdefault(v, []):
        if n not in used: return n
    cnt = collections.Counter(n for l in h.values() for n in l[:1]); n = min((n for n in range(1, 16) if n not in used), key=lambda n: (cnt[n], n)); h[v].append(n); return n

pairs = {}; strips = bytearray(); scenes = bytearray(); info = {}; stages = []
def pairno(e): return pairs.setdefault(e, len(pairs))
# ---------------------------------------------------------------- 블록 교체: (스테이지, 기록, 칩 1/2 타일 주소, 그때의 거리). tools/mame/repl.lua 로 모았다
REPL = [(0, 1, 0x24CC, 595), (0, 2, 0x27CC, 664), (0, 3, 0x274C, 694), (0, 4, 0x244C, 625), (0, 5, 0x2450, 1551), (3, 8, 0x2593, 1262), (6, 9, 0x2723, 5204), (6, 10, 0x27D0, 5207), (6, 11, 0x2549, 6110),
        *[(2, 0x86, a, 0) for a in (0x452C, 0x4531, 0x45CC, 0x45D1, 0x466C, 0x4671)], *[(5, 0x86, a, 0) for a in (0x454D, 0x45C6, 0x45CD, 0x45D4, 0x464D)]]
RSIZE = {1: (1, 2), 2: (1, 2), 3: (1, 2), 4: (1, 2), 5: (3, 3), 6: (1, 1), 8: None, 9: None, 10: None, 11: None}
recs = o["map_replacements"]
for r in RSIZE: RSIZE[r] = (recs[r * 6 + 2], recs[r * 6 + 3])
def rblocks(r): n = {9: "9", 10: "0a", 11: "0b"}.get(r, str(r)); return W(o["blocks_replace_" + n])
repl_out = collections.defaultdict(list)

# ---------------------------------------------------------------- 먼 층의 분리(가로 스크롤 스테이지 0과 6)
# 화면의 위 SR 타일 줄("띠 하늘")은 래스터 분할로 따로 스크롤한다. 앞층이 비어 있는 동안은 아케이드처럼 절반 속도, 앞층이 위까지 올라오면 같은 속도로 고정한다.
# D = 앞층의 거리(scroll_y_dist, 화면의 오른쪽 끝), E(D) = 하늘의 거리. FREE = 절반 속도로 움직이는 D의 구간
SR = {0: 11, 6: 8}; FREE = {0: [(256, 672)], 6: [(256, 1296), (1992, 2280)]}
def segs(st):
    """구간: (시작 D, 그때의 E, 절반 속도인가)"""
    r = [(0, 0, 0)]; e = 0; d = 0
    for a, b in FREE[st]: e += a - d; r.append((a, e, 1)); assert (b - a) % 16 == 0; e += (b - a) // 2; d = b; r.append((b, e, 0))
    return r
def far(st, d):
    a, e, h = [x for x in segs(st) if x[0] <= d][-1]; return e + (d - a >> h)
def when(st, e):
    """하늘의 거리가 e가 되는 앞층의 거리(구간의 종류와 함께)"""
    a, b, h = [x for x in segs(st) if x[1] <= e][-1]; return a + (e - b << h), h
def backstrip(st, i, d):
    """뒤층의 띠: 앞층의 거리 d에서 아케이드가 보이는 종류를 고르고, 무늬의 차례는 i를 따른다"""
    b = W(o[f"map_b_stage{st}"])
    if st == 0: return b[i] if i < 12 else b[12]
    j = min(len(b) - 1, (256 + max(0, d - 256) // 2) // 32); return 234 + i % 4 if b[j] >= 234 else b[j] if b[j] == 215 else 216 + i % 2
PROPS = [(40, 48, 88), (208, 64, 248), (336, 64, 376), (624, 64, 664)]          # 스테이지 0: 하늘 앞의 철탑과 야자수(왼쪽 x, 위 y, 오른쪽 끝)는 스프라이트로
# ---------------------------------------------------------------- 스크롤 스테이지
def scroll(st, K, life=WIN):
    s = Stage(f"stage{st}", K, reserve=() if st == 6 else (15,)); s.lossy = st == 6; g.palette(st); s.rgb = list(g.pal); vert = st in (3, 7); a = W(o[f"map_a_stage{st}"]); b = W(o[f"map_b_stage{st}"]); n = min(len(a), LEN[2 * st + 1] // 32 + 2); pl = Pals(s, life)
    cell = {}                   # (거리의 8픽셀 줄 u, 가로지르는 타일 v) -> 교체 뒤의 타일
    def tile(u, v, rep=None):
        """v = 칩의 열(가로 스크롤) 또는 줄(세로 스크롤)"""
        i, sub = u // 4, u % 4; k = v // 4
        if not vert: q = ((3 - sub) * 4 + v % 4) if st != 7 else 0
        else: q = v % 4 * 4 + ((3 - sub) if st == 3 else sub)
        if st in SR and v < SR[st]:                          # 하늘: 교체(고정된 구간)에서만 여기로 온다
            e = far(st, u * 8); return over(rep, back(e // 32, u * 8, q, k))
        if st in SR: bk = sea(q, v, u * 8) if st == 0 else back(i, u * 8, q, k)
        elif st == 3: bk = block(1, strip[88][1], q)          # 폭포수: 32 x 32의 한 무늬를 되풀이하고 움직인다(water)
        else: bk = block(1, strip[b[i % len(b)]][k], q)
        return over(block(0, strip[a[i]][k], q) if rep is None else rep, bk)
    def back(i, d, q, k): return block(1, strip[backstrip(st, i, d)][k], q)
    def sea(q, v, d):
        """스테이지 0: 하늘의 아래는 모두 바다. 수평선이 128줄에서 88줄로 올라가지만 산이 갈라져 보이지 않는다. 904부터는 산이 화면을 떠난 뒤라 원래 높이"""
        v = v + 5 if v < 16 and d < 904 else v; return block(1, strip[77][v // 4], q // 4 * 4 + v % 4)
    def sky(u, v):
        """하늘의 타일. u = E / 8"""
        i, su = u // 4, u % 4; d, half = when(st, u * 8); w = v + 5 if st == 0 and i < 12 else v; t = back(i, d, (3 - su) * 4 + w % 4, w // 4); k = v // 4; x = d // 8   # 산은 5줄 올린다: 수평선 128줄이 분할 줄 88에 온다
        if half or d < 256: return t
        f = block(0, strip[a[min(n - 1, x // 4)]][k], (3 - x % 4) * 4 + v % 4)
        if st == 0 and any(x0 <= d < x1 and v * 8 >= y0 for x0, y0, x1 in PROPS): return t
        return over(f, t)
    reps = collections.defaultdict(list)
    for (S, r, adr, D) in REPL:
        if S != st: continue
        h, w = RSIZE[r]; bl = rblocks(r); row, col = adr >> 5 & 31, adr & 31; lst = []
        for x in range(w * 4):
            for y in range(h * 4):
                t = block(0, bl[x // 4 * h + y // 4], y % 4 * 4 + x % 4); R, C = row + y & 31, col + x & 31
                u, v = ((1 - R) & 31, C) if not vert else ((31 - C) & 31, R); u += ((D // 8 - u) // 32) * 32
                lst.append((u, v, tile(u, v, t))); reps[u // 4].append(lst[-1][2])
        repl_out[st].append((r, adr, w * 4, h * 4, lst))
    used = []; palof = []; idx = []; r0 = SR.get(st, 0); s.sky = []; sk = collections.defaultdict(list); alive = {}; water = None
    if st in SR:                                              # 하늘의 띠 j: 앞층의 띠 t가 그려진 뒤에 그려지고, 앞층의 띠 g에서 사라진다
        for j in range(far(st, n * 32 - 1) // 32 + 1):
            t = min(n - 1, when(st, j * 32)[0] // 32); g_ = when(st, j * 32 + 32 + 232)[0] // 32; alive[j] = (t, g_); sk[t].append((j, [sky(j * 4 + sub, v) for v in range(r0) for sub in range(4)]))
    if st == 3:
        water = {(u, v): block(1, strip[88][1], v * 4 + (3 - u)) for u in range(4) for v in range(4)}; m = pl.place({frozenset().union(*water.values())}, 0)
        if m is None: return None
        wp = list(m.values())[0]; pl.u[wp] = 10 ** 6; s.water = {k_: s.pid(s.enc(p, pl.c[wp])) for k_, p in water.items()}
    for i in range(n):
        ts = [tile(i * 4 + sub, v) if v >= r0 else None for v in range(32) for sub in range(4)]; lo = [p for p in ts if p] + reps[i]; m = pl.place({frozenset(p) for p in lo + [p for _, l in sk[i] for p in l]}, i)
        if m is None: return None
        palof.append(m); used.append({s.pid(s.enc(p, pl.c[m[frozenset(p) - {K}]])) for p in lo}); row = []; w_ = lambda p: (m[frozenset(p) - {K}], s.pid(s.enc(p, pl.c[m[frozenset(p) - {K}]])))
        ts = [p or lo[0] for p in ts]
        for j, l in sk[i]:                                    # 하늘은 천천히 지나가므로 팔레트를 더 오래 쓴다
            for p in l: x = m[frozenset(p) - {K}]; pl.u[x] = max(pl.u[x], alive[j][1] - life)
            c_ = [w_(p) for p in l]; s.sky.append((j, [tuple(c_[(k * 4 + v) * 4 + sub] if k * 4 + v < r0 else c_[0] for sub in range(4) for v in range(4)) for k in range(3)], {e for _, e in c_}))
        for k in range(8):      # 조합: 워드 16개, [sub * 4 + v % 4]
            row.append(tuple((lambda p: (m[frozenset(p) - {K}], s.pid(s.enc(p, pl.c[m[frozenset(p) - {K}]]))))(ts[(k * 4 + v) * 4 + sub]) for sub in range(4) for v in range(4)))
        idx.append(row)
    s.wins = [set().union(*used[i:i + WIN], *[e for j, _, e in s.sky if alive[j][0] <= i + WIN - 1 and alive[j][1] >= i], *([set(s.water.values())] if st == 3 else [])) for i in range(max(1, n - WIN + 1))]
    s.idx, s.log, s.n, s.pals = idx, pl.log, n, pl
    s.reps = []
    for r, adr, w, h, lst in repl_out[st]: s.reps.append((r, adr, w, h, [(palof[u // 4][frozenset(p) - {K}], s.pid(s.enc(p, enc_at(pl, palof, u // 4, p, K)))) for u, v, p in lst]))
    s.colour(); return s
def enc_at(pl, palof, i, p, K): return pl.snap[i][palof[i][frozenset(p) - {K}]] if hasattr(pl, "snap") else pl.c[palof[i][frozenset(p) - {K}]]
_place = Pals.place
def place(s, sets, t):
    r = _place(s, sets, t); s.__dict__.setdefault("snap", {})[t] = [dict(c) for c in s.c]; return r
Pals.place = place

# ---------------------------------------------------------------- 한 화면짜리 그림
BLANK2 = raw(1, 0x10, 0)        # 지운 칩 2의 칸
def grid(f): return {(29 - r, c): f(r, c) for r in range(2, 30) for c in range(30)}         # 모니터의 타일 x, y -> 논리 색
class Scenes:
    """한 벌의 무늬와 슬롯을 함께 쓰는 그림들"""
    def __init__(s, name, K, reserve=(15,)): s.st = Stage(name, K, reserve=reserve); s.pl = Pals(s.st); s.out = []
    def add(s, cells, x0, y0, w, h, pl=None, extra=()):
        """그림 하나: 팔레트를 정하고 (팔레트, 무늬)의 표를 만든다. extra = 같은 팔레트로 함께 만들 다른 그림들"""
        pl = pl or s.pl; all_ = [cells] + list(extra); m = pl.place({frozenset(p) for c in all_ for p in c.values()}, 0)
        if m is None: return None
        f = lambda p: (m[frozenset(p) - {s.st.K}], s.st.pid(s.st.enc(p, pl.c[m[frozenset(p) - {s.st.K}]])))
        return [[f(c[x, y]) for y in range(y0, y0 + h) for x in range(x0, x0 + w)] if n == 0 else {q: f(p) for q, p in c.items()} for n, c in enumerate(all_)]
def palmap(pl, K):
    r = bytearray(b"\xFF" * 256)
    for p in range(16):
        for v, n in pl.c[p].items(): r[p * 16 + n] = v
    r[0] = K
    for v in range(1, 16):
        if 15 in pl.st.res: r[240 + v] = 0x10 | g.prom[0][v] & 15          # 플레이 중의 글자(TIME UP)
    return bytes(r)
def still(st, K):
    x = W(o[f"map_a_stage{st}"]); y = W(o[f"map_b_stage{st}"]); s = Scenes(f"stage{st}", K); n = lambda r, c: c // 4 * 8 + r // 4; q = lambda r, c: r % 4 * 4 + c % 4
    base = grid(lambda r, c: comp(y[n(r, c)], x[n(r, c)], q(r, c))); reps = []
    for (S, r, adr, D) in REPL:
        if S != st: continue
        h, w = RSIZE[r & 127]; bl = rblocks(r & 127); row, col = adr >> 5 & 31, adr & 31; d = {}
        for i in range(w * 4):
            for j in range(h * 4): R, C = row + j, col + i; d[29 - R, C] = over(block(0, y[n(R, C)], q(R, C)), block(1, bl[i // 4 * h + j // 4], j % 4 * 4 + i % 4))
        reps.append((r, adr, w * 4, h * 4, d))
    z = s.add(base, 0, 0, 28, 30, extra=[d for *_, d in reps])
    if z is None: return None
    s.scene = z[0]; s.reps = [(r, adr, w, h, [z[1 + k][29 - ((adr >> 5 & 31) + j), (adr & 31) + i] for i in range(w) for j in range(h)]) for k, (r, adr, w, h, d) in enumerate(reps)]
    s.st.wins = [set(range(len(s.st.pat)))]; s.st.slot = {i: i for i in range(len(s.st.pat))}; s.st.nslot = len(s.st.pat); return s
wall = W(o["maze_wall_blocks"]); ROOMS = [o["maze_rooms"][i * 24:i * 24 + 24] for i in range(len(o["maze_rooms"]) // 24)]; RL, RC = o["room_lines"], o["room_line_colours"]
pics = [W(o["core_wall_pictures"])[i * 5:i * 5 + 5] for i in range(3)]
def base(K):
    """기지 두 곳(스테이지 1과 4)이 같은 무늬를 쓴다: 테두리와 지도, 방들, 핵이 있는 방의 전기 울타리 그림 3개"""
    s = Scenes("base", K); mz = [o["maze_stage1"], o["maze_stage4"]]; used = {}
    for m in mz:
        for v in m:
            if v & 63: used[v & 63] = used.get(v & 63, 0) | v & 128
    def wl(r, c, pic=None):
        b = wall[c // 4 * 8 + r // 4]; i = r % 4 * 4 + c % 4
        if pic is not None and 22 <= c < 26 and 6 <= r < 26: b = pics[pic][(r - 6) // 4]; i = (r - 6) % 4 * 4 + c - 22
        return raw(0, g.t[b * 16 + i], g.c[b])
    def frame(v):
        plan = o["base_plans"][v * 208:v * 208 + 208]
        return grid(lambda r, c: over(wl(r, c), raw(1, plan[(r - 3) * 8 + c - 1], 0xA8) if 3 <= r < 29 and 1 <= c < 9 else BLANK2))
    fr = [frame(0), frame(1)]; z = s.add(fr[0], 0, 0, 28, 30, extra=[fr[1]])
    if z is None: return None
    s.frames = [z[0], [z[1][x, y] for y in range(30) for x in range(28)]]; fixed = set(range(len(s.st.pat))); s.fpal = copy.deepcopy(s.pl); s.rooms = {}
    for n, core in sorted(used.items()):
        room = lambda pic: {(29 - r, c): over(wl(r, c, pic), raw(1, RL[ROOMS[n][r - 4] * 20 + c - 10], RC[ROOMS[n][r - 4]])) for r in range(4, 28) for c in range(10, 30)}
        pl = Pals(s.st); pl.c = copy.deepcopy(s.fpal.c); pl.u = list(s.fpal.u); z = s.add(room(None), 2, 10, 24, 20, pl, [room(k) for k in range(3)] if core else [])
        if z is None: return None
        s.rooms[n] = (z[0], pl, [[c[x, y] for y in range(22, 26) for x in range(4, 24)] for c in z[1:]])
    s.st.wins = [fixed | {p for l in [z] + cs for _, p in l} for z, pl, cs in s.rooms.values()]; s.st.colour(); return s
def title(K):
    s = Scenes("title", K, reserve=range(8)); c1, c2 = o["title_tiles_chip1"], o["title_tiles_chip2"]; d = {}
    for y in range(25):
        for x in range(28):
            t = raw(1, c2[y * 28 + x], 0x58) if y < 13 else BLANK2
            if 13 <= y and 6 <= x < 26: t = over(raw(0, c1[(y - 13) * 20 + x - 6], 0xB8), t)
            d[x, y] = t
    z = s.add(d, 0, 0, 28, 25)
    if z is None: return None
    s.scene = z[0]; n = len(s.st.pat); s.st.slot = {i: i for i in range(n)}; s.st.nslot = n; return s

# ---------------------------------------------------------------- 스프라이트
SP = [open(f"{ROOT}/roms/{n}", "rb").read() for n in ("633e08.10g", "633f10.18g")]          # 스프라이트의 색 PROM
SPRPAL = [(0, 0), (0, 1)] + [(1, c) for c in range(6)]          # 스프라이트 팔레트 0-7 = (칩, 색). 8-15 = 글자의 색 0-7
RANGES = [(0, 0, 0x10), (1, 0, 0x10), (0, 0x340, 0x380), (0, 0x800, 0x1000), (1, 0x600, 0xDA8)]          # 스프라이트가 쓰는 부분, 128바이트 단위. 앞의 둘 = CONTINUE, THE END의 글자와 숫자의 점
def cell(chip, n):
    """16 x 16 셀 -> PC 엔진 스프라이트 무늬(면 4개 x 16줄, 워드)"""
    d = g.g[chip][n * 128:n * 128 + 128]; r = [[0] * 16 for _ in range(4)]
    for t in range(4):
        for k in range(32):
            for h, v in enumerate((d[t * 32 + k] >> 4, d[t * 32 + k] & 15)):
                ax, ay = (t & 1) * 8 + k % 4 * 2 + h, (t >> 1) * 8 + k // 4; x, y = 15 - ay, ax
                if chip == 0 and n < 16 and v == 15: v = 14             # CONTINUE, THE END의 글자는 색 8번(점 15 = 색 0E)을 쓴다: 팔레트 0의 점 14와 같은 색
                for q in range(4):
                    if v >> q & 1: r[q][y] |= 0x8000 >> x
    return r
PCELL = {}                      # 배경에서 떼어 낸 물체의 셀: 번호(칩 1의 빈 번호 $10부터) -> 무늬
def props0():
    """스테이지 0의 철탑과 야자수 -> [x, y, 팔레트, 셀]. 스프라이트 팔레트 8 + n = 칩 1의 타일 색 n과 같은 색"""
    a = W(o["map_a_stage0"]); r = []; g.palette(0)
    for x0, y0, x1 in PROPS:
        px = {}
        for u in range(x0 // 8, x1 // 8):
            for v in range(y0 // 8, SR[0]):
                nb = strip[a[u // 4]][v // 4]; i = (3 - u % 4) * 4 + v % 4; cd, at = g.t[nb * 16 + i], g.c[nb]; n = cd | (at >> 7) << 8 | (at >> 3 & 15) << 9; d = g.g[0][n * 32:n * 32 + 32]; w = [z for y in d for z in (y >> 4, y & 15)]
                for y in range(8):
                    for x in range(8):
                        c = w[(7 - x) * 8 + y]
                        if c: px[u * 8 + x, v * 8 + y] = (at & 7, c)
        for y in range(SR[0] * 8 - 16, y0 - 16, -16):
            xs = sorted(x for (x, q) in px if y <= q < y + 16)
            while xs:
                x = xs[0]; at = sorted({px[p][0] for p in px if x <= p[0] < x + 16 and y <= p[1] < y + 16})
                for t in at:
                    m = [[0] * 16 for _ in range(4)]
                    for (X, Y), (A_, c) in px.items():
                        if A_ == t and x <= X < x + 16 and y <= Y < y + 16:
                            for q in range(4):
                                if c >> q & 1: m[q][Y - y] |= 0x8000 >> X - x
                    k = next((k for k, e in PCELL.items() if e == m), 0x10 + len(PCELL)); PCELL[k] = m; r.append((x, y, 8 + t, k))
                xs = [q for q in xs if q >= x + 16]
    print("배경에서 떼어 낸 스프라이트", len(r), "셀", len(PCELL)); return r
def sprites():
    dir_ = bytearray(4 * 8192); data = bytearray(); seen = {}
    for chip, lo, hi in RANGES + [(0, min(PCELL), max(PCELL) + 1)]:
        for n in range(lo, hi):
            r = PCELL[n] if chip == 0 and n in PCELL else cell(chip, n); rows = [y for y in range(16) if any(r[q][y] for q in range(4))]
            if not rows: continue
            a, b = rows[0], rows[-1] + 1; e = b"".join(w.to_bytes(2, "little") for q in range(4) for w in r[q][a:b]); k = (a, e)
            if k not in seen:
                if len(data) % 8192 + len(e) > 8192: data += b"\xFF" * (-len(data) % 8192)
                seen[k] = len(data); data += e
            p = seen[k]; i = (chip * 4096 + n) * 4; dir_[i:i + 4] = bytes([p & 255, 0x40 | p >> 8 & 0x1F, p >> 13, a << 4 | (b - a - 1)])
    open(OUT + "cells.bin", "wb").write(data); open(OUT + "celldir.bin", "wb").write(dir_)
    bad = [(c, i, v) for c in (0, 1) for i in range(6) for v in range(1, 16) if SP[c][i << 4 | v] & 15 == 0]; print("셀", len(seen), "바이트", len(data), "투명이 되는 색", bad[:20])
    return len(seen)

# ---------------------------------------------------------------- 출력
def best(f, Ks, lim=840):
    r = None
    for K in Ks:
        repl_out.clear(); s = f(K)
        if s is None: continue
        st = getattr(s, "st", s); q = (st.nslot > lim, len(st.pat) + getattr(st, "miss", 0) * 2)
        if r is None or q < r[0]: r = (q, K, s)
    st = getattr(r[2], "st", r[2]); print(f"{st.name}: 공통색 {r[1]} 무늬 {len(st.pat)} 슬롯 {st.nslot} 팔레트 {st.maxpal} 근사한 점 {getattr(st, 'miss', 0)}", flush=True); return r[2]
def main():
    os.makedirs(OUT, exist_ok=True); inc = []; pat = bytearray(); slot = bytearray(); sets = []
    def putset(st):
        """무늬와 슬롯 표를 ROM에 놓는다: 무늬 번호의 시작, 슬롯 표의 위치"""
        nonlocal slot
        n = len(st.pat)
        if len(slot) % 8192 + 2 * n > 8192: slot += b"\xFF" * (-len(slot) % 8192)
        r = (len(pat) // 32, len(slot)); inv = sorted(st.pat, key=st.pat.get)
        for i, e in enumerate(inv): pat.extend(e); slot.extend((TILE0 + st.slot.get(i, 0) | (0x8000 if i in getattr(st, "water", {}).values() else 0)).to_bytes(2, "little"))   # b15 = 폭포수: 움직이는 쪽이 올린다
        sets.append(r); return len(sets) - 1
    SC = bytearray(); sctab = []
    def putscene(b):
        nonlocal SC
        if len(SC) % 8192 + len(b) > 8192: SC += b"\xFF" * (-len(SC) % 8192)
        sctab.append(len(SC)); SC += b; return len(sctab) - 1
    w2 = lambda l: b"".join((p << 12 | i).to_bytes(2, "little") for p, i in l)
    S = {st: best(lambda K: scroll(st, K), Ks) for st, Ks in ((0, (17, 56, 55)), (3, (17, 28)), (6, (51, 54, 28)), (7, (28,)))}
    S[2] = best(lambda K: still(2, K), (28, 49, 17, 55)); S[5] = best(lambda K: still(5, K), (49, 28, 17)); S[1] = best(base, (58, 49, 17, 28)); ti = best(title, sorted(set(BLANK2)) + [48, 49])
    rep = []                    # 교체: 스테이지, 기록, 주소, 폭, 높이(칩 방향 타일), 장면 번호
    stab = bytearray(); logs = bytearray(); pairb = {}
    for st in (0, 3, 6, 7):
        s = S[st]; k = putset(s); s.set = k; s.first = len(stab) // 24; lg = collections.defaultdict(list)
        for t, i, v in s.log: lg[t].append((i, v))
        init = bytearray(b"\xFF" * 256); init[0] = s.K
        if st != 6:
            for v in range(1, 16): init[240 + v] = 0x10 | g.prom[0][v] & 15
        s.init = putscene(bytes(init))
        for i, row in enumerate(s.idx):
            l = lg.get(i, []); b = bytes([len(l)]) + bytes(v for e in l for v in e)
            if len(logs) % 8192 + len(b) > 8192: logs += b"\xFF" * (-len(logs) % 8192)
            for e in row: stab += pairb.setdefault(w2(e), len(pairb)).to_bytes(2, "little")
            stab += bytes([len(logs) & 255, 0x60 | len(logs) >> 8 & 31, len(logs) >> 13]) + bytes(5); logs += b
        for r, adr, w, h, l in s.reps: rep.append((st, r, adr, w, h, putscene(w2(l))))
    skyat = {}                                              # 하늘의 띠: 8바이트씩(블록 조합 3개), 팔레트 기록과 같은 뱅크에
    for st in SR:
        skyat[st] = len(logs); assert [j for j, *_ in S[st].sky] == list(range(len(S[st].sky)))
        for _, e, _ in S[st].sky: logs += b"".join(pairb.setdefault(w2(x), len(pairb)).to_bytes(2, "little") for x in e) + bytes(2)
    assert len(logs) <= 8192, len(logs)
    for st in (2, 5):
        s = S[st]; s.set = putset(s.st); s.init = putscene(palmap(s.pl, s.st.K)); s.sc = putscene(w2(s.scene))
        for r, adr, w, h, l in s.reps: rep.append((st, r, adr, w, h, putscene(w2(l))))
    b = S[1]; b.set = putset(b.st); fr = [putscene(palmap(b.fpal, b.st.K)), putscene(w2(b.frames[0])), putscene(w2(b.frames[1]))]; room = [(0, 0, 0)] * 35
    for n, (z, pl, cs) in b.rooms.items():
        m = putscene(palmap(pl, b.st.K)); q = putscene(w2(z)); c = 0
        if cs: c = putscene(b"".join((p << 12 | TILE0 + b.st.slot[i]).to_bytes(2, "little") for l in cs + [[]] for p, i in l))
        if cs:                  # 울타리의 무늬는 방과 함께 올린다: 목록
            ids = sorted({i for l in cs for _, i in l}); c2 = putscene(len(ids).to_bytes(2, "little") + b"".join(i.to_bytes(2, "little") for i in ids)); assert c2 == c + 1
        room[n] = (m, q, c)
    ti.set = putset(ti.st); m = bytearray(palmap(ti.pl, ti.st.K))
    for a in range(8):
        for v in range(1, 16): m[a * 16 + v] = 0x10 | g.prom[0][a << 4 | v] & 15
    m[0] = 0xFF; tk = ti.st.K; tis = (putscene(bytes(m)), putscene(w2(ti.scene)))
    f = Stage("font", -1); font = b""; hud = b""
    for c in range(256):
        d = g.g[0][c * 32:c * 32 + 32]; px = [v for x in d for v in (x >> 4, x & 15)]; e = f.enc(px, {v: v for v in range(16)}); font += e
        if c < 64: hud += bytes(e[y * 2 + (q & 1) + (q >> 1) * 16] for q in range(4) for y in range(8))
    sp = bytearray()
    for c, i in SPRPAL: sp += bytes([255] + [(0x20 if c else 0) | SP[c][i << 4 | v] & 15 for v in range(1, 16)])
    for a in range(8): sp += bytes([255] + [0x10 | g.prom[0][a << 4 | v] & 15 for v in range(1, 16)])
    # 폭포수: 세로 칸 4개, 칸마다 면 0-1의 40줄, 면 2-3의 40줄(32줄짜리 무늬를 잇달아 읽으려고 앞의 8줄을 되풀이)
    ip = sorted(S[3].pat, key=S[3].pat.get); wat = b""
    for c in range(4):
        col = [ip[S[3].water[3 - r, 3 - c]] for r in range(4)]
        for h in (0, 16): l = b"".join(e[h:h + 16] for e in col); wat += l + l[:16]
    props = props0(); nc = sprites(); pairs_ = b"".join(sorted(pairb, key=pairb.get))
    sp[0] = 0xFF                                                         # 색 $100 = 화면의 테두리와 꺼진 화면: 언제나 검정
    for n, d in (("pat", pat), ("slot", slot), ("pair", pairs_), ("strip", stab), ("plog", logs), ("scene", SC), ("font", font[:2048]), ("fontx", font[2048:]), ("water", wat), ("hudfont", hud), ("sprpal", sp)): open(OUT + n + ".bin", "wb").write(d); print(n, len(d))
    A = lambda n, l, d=".byte": inc.append(f"{n}: {d} " + ", ".join(map(str, l)))
    C = lambda n, v: inc.append(f"{n} = {v}")
    inc.append("; 하늘(먼 층)의 분리: 스테이지마다 타일 줄의 수(0 = 없음), 띠의 자리와 수, 구간의 시작 거리와 그때의 하늘의 거리, 절반 속도인가")
    inc.append(".macro sky_tables"); A("sky_sr", [SR.get(i, 0) for i in range(8)]); sg = []; sb = [0] * 8; se = [0] * 8
    for st in SR: sb[st] = len(sg); sg += segs(st); se[st] = len(sg) - 1
    A("sky_seg0", sb); A("sky_segn", se); A("sg_dl", [x[0] & 255 for x in sg]); A("sg_dh", [x[0] >> 8 for x in sg]); A("sg_el", [x[1] & 255 for x in sg]); A("sg_eh", [x[1] >> 8 for x in sg]); A("sg_half", [x[2] for x in sg])
    A("sky_at", [0x6000 + skyat.get(i, 0) for i in range(8)], ".word"); A("sky_n", [len(S[i].sky) if i in SR else 0 for i in range(8)])
    A("prop_x", [x & 255 for x, *_ in props]); A("prop_xh", [x >> 8 for x, *_ in props]); A("prop_y", [y for _, y, *_ in props]); A("prop_p", [p | 0x80 for _, _, p, _ in props]); A("prop_c", [c for *_, c in props]); inc.append(f"NPROP = {len(props)}")
    ws = [TILE0 + S[3].slot[S[3].water[3 - r, 3 - c]] for c in range(4) for r in range(4)]; A("wat_l", [(x * 16) & 255 for x in ws]); A("wat_h", [x * 16 >> 8 for x in ws]); inc.append(".endmacro")
    assert all((v.st if hasattr(v, "st") else v).nslot <= (880 if k == 1 else 840) for k, v in S.items()), "배경 타일이 글자의 자리를 덮는다"; C("FONT0", TILE0 + 880); C("TITLE_K", tk); C("BASE_PAL", fr[0]); C("TITLE_PAL", tis[0]); C("TITLE_SC", tis[1]); C("NREP", len(rep)); C("NSC", len(sctab)); C("TITLE_SET", ti.set)
    for st in range(8): S.setdefault(st, S[1])
    inc.append("; 스테이지 0-7(8 = 타이틀): 무늬 한 벌의 번호, 처음 팔레트, 첫 띠, 띠의 수, 정지 화면"); inc.append('.macro gfx_tables')
    A("st_set", [S[i].set for i in range(8)] + [ti.set]); A("st_pal", [f"<{S[i].init if hasattr(S[i], 'init') else fr[0]}" for i in range(8)])
    A("st_first", [getattr(S[i], "first", 0) for i in range(8)], ".word"); A("st_n", [getattr(S[i], "n", 0) for i in range(8)]); A("st_scene", [getattr(S[i], "sc", fr[1] if i == 1 else fr[2] if i == 4 else 0) for i in range(8)])
    A("set_plo", [f"<{a}" for a, b in sets]); A("set_phi", [f">{a}" for a, b in sets]); A("set_sbk", [b >> 13 for a, b in sets]); A("set_slo", [b & 255 for a, b in sets]); A("set_shi", [0x60 | b >> 8 & 31 for a, b in sets])
    A("sc_lo", [a & 255 for a in sctab]); A("sc_hi", [0x40 | a >> 8 & 31 for a in sctab]); A("sc_bk", [a >> 13 for a in sctab])
    A("room_pal", [r[0] for r in room]); A("room_sc", [r[1] for r in room]); A("room_core", [r[2] for r in room])
    A("rep_key", [st << 4 | r & 15 for st, r, *_ in rep]); A("rep_lo", [a & 255 for _, _, a, *_ in rep]); A("rep_hi", [a >> 8 for _, _, a, *_ in rep]); A("rep_w", [w for _, _, _, w, h, _ in rep]); A("rep_h", [h for _, _, _, w, h, _ in rep]); A("rep_sc", [n for *_, n in rep])
    inc.append(".endmacro"); open(OUT + "gfx.inc", "w").write("\n".join(inc) + "\n"); print("장면", len(sctab), "교체", len(rep), "벌", sets)
    import pickle; pickle.dump({"S": {k: (v.st if hasattr(v, "st") else v).slot for k, v in S.items()}}, open(OUT + "gfx.pickle", "wb"))
if __name__ == "__main__": main()
