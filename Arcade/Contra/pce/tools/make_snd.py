#!/usr/bin/env python3
"""소리 자료 -> pce/gen/sound.bin, snd.inc. 음악은 아케이드의 음표 자료를 그대로(포인터만 바꿔) 쓰고, 음색은 YM2151 음색을 소리 내어 잰 32단계 파형과
음량 곡선으로, 효과음과 드럼은 프레임마다의 음높이, 음량, 잡음 값(스트림)으로 바꾼다. sound/driver.c = 사운드 프로그램의 의사코드(YM2151 쓰기를 찍는다),
sound/ymsim.c = YM2151의 모형. C 컴파일러가 필요하다."""
import math, os, subprocess, sys, tempfile
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); G = P + "/gen/"; S = P + "/tools/sound/"; R = os.path.dirname(P); ROMF = R + "/regions/sound_8000.bin"
rom = bytearray(open(ROMF, "rb").read()); b = lambda a: rom[a - 0x8000]; w = lambda a: b(a) << 8 | b(a + 1)
T = tempfile.mkdtemp(prefix="contra_snd"); run = lambda *a: subprocess.run(a, capture_output=True, text=True, check=True).stdout
run("cc", "-std=c2x", "-O1", "-w", "-I", S, "-o", T + "/drv", S + "driver.c"); run("cc", "-O2", "-w", "-o", T + "/sim", S + "ymsim.c", "-lm")
FR = 59.82; CLK = 3579545.0; TPF = 1 / FR / 0.0020025
def sim(log, ch, n):
    """프레임마다 (dB, 주파수, 상관, 영점 통과, 파형)"""
    open(T + "/log", "w").write(log); r = []
    for l in run(T + "/sim", T + "/log", str(ch), str(n)).splitlines():
        f = l.split(); r.append((20 * math.log10(max(float(f[0]), 1e-5)), CLK / 64 / float(f[1]) if float(f[1]) > 0 else 0, float(f[2]), int(f[3]), [int(x) for x in f[4:]]))
    return r
# ------------------------------------------------------------ 곡
LEN = [0x39, 0xFF, 3, 6, 12, 24, 48, 0xFF, 9, 18, 36, 72, 2, 4, 8, 16]
TUNES = [0x40, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47, 0x48, 0x49, 0x4A, 0x4B, 0x4C, 0x4D]      # 41은 게임이 쓰지 않는다
def track(t, i): return w(0x9667 + ((t & 0x3F) * 5 + i) * 2) if i < 5 else w(0x96F3 + ((t == 0x4D) * 3 + i - 5) * 2)
def parse(a0):
    """트랙 하나: 다시 적은 바이트열, 고칠 주소, 쓰인 음색과 음, 드럼"""
    out = bytearray(); pos = {}; fix = []; use = {}; drums = set(); a = a0; dm = False; oc = 0; v = None; units = 0; vol = {}
    while True:
        pos[a] = len(out); e = b(a)
        if e >= 0x10:
            out.append(e); units += LEN[e >> 4]
            if e & 15:
                if dm: drums.add(e & 15)
                else: n = oc * 12 + (e & 15) - 1; use.setdefault(v, []).extend([n] * LEN[e >> 4])
            a += 1; continue
        if e == 0: out.append(0x10); units += LEN[0]; a += 1; assert 0, "쉼표 00"
        if e < 8: oc = e - 1; out.append(e); a += 1; continue
        if e == 0xF: out.append(e); break
        if e in (8, 9, 0xB): out += bytes((e, b(a + 1))); dm = b(a + 1) != 0 if e == 8 else dm; a += 2
        elif e == 0xA: out += bytes((e, b(a + 2))); vol.setdefault(v, []).append(b(a + 2)); a += 3
        elif e == 0xE: v = w(a + 1); out += bytes((e, 0)); fix.append((len(out) - 1, "v", v)); a += 3
        elif e == 0xD:
            k = b(a + 1)
            if k == 3: a += 3; continue
            assert k == 0, hex(a); out += bytes((e, b(a + 2), 0, 0)); fix.append((len(out) - 2, "p", w(a + 3)))
            if b(a + 2) == 0: break
            a += 5
        else: raise SystemExit(f"명령 {e:X} {a:X}")
    return out, pos, fix, use, drums, units, vol
tr = {(t, i): parse(track(t, i)) for t in TUNES for i in range(8 if t in (0x49, 0x4D) else 5)}
# 트랙이 8개인 두 곡은 PSG의 여섯 채널에 맞게 고른다. 값 = 채널 0-5의 트랙
PICK = {0x49: [2, 5, 6, 3, 0, 4]}                                       # 엔딩: 선율 둘, 베이스, 화음 둘, 드럼. 느린 화음(1)과 둘째 드럼(7)을 뺀다
def splice(i, j, gong=False):
    """타이틀의 곡 4D: 트랙 i의 앞부분(60단위까지) + 트랙 j의 뒷부분. gong = 뒷부분을 드럼 15(징) 하나로, None = 앞부분만"""
    def cut(k):
        o, pos, fix, *_ = tr[(0x4D, k)]; u = 0; p = 0
        while u < 60: e = o[p]; u += LEN[e >> 4] if e >= 16 else 0; p += 1 if e >= 16 or e < 8 else 2
        return p
    a, b_ = cut(i), cut(j); A_, B_ = tr[(0x4D, i)], tr[(0x4D, j)]; ua = {}; n = 0
    if gong: o = A_[0][:a] + bytes((9, 0x1F, 0x6F, 0xF)); return (o, {}, [], {}, A_[4] | {15}, 108, {})
    if gong is None: return (A_[0][:a] + b"\x0F", {}, [x for x in A_[2] if x[0] < a], {}, set(), 60, {})
    o = A_[0][:a] + B_[0][b_:]; return (o, {}, [x for x in A_[2] if x[0] < a] + [(x[0] - b_ + a,) + x[1:] for x in B_[2] if x[0] >= b_], {}, set(), 108, {})
def loud(x, up, voice=None):
    """트랙의 감쇠를 up(0.75 dB 단위)만큼 줄인다. voice = 음색도 이것으로 바꾼다"""
    o = bytearray(x[0]); p = 0
    while p < len(o):
        e = o[p]
        if e == 0xA: o[p + 1] = max(0, o[p + 1] - up)
        p += 1 if e >= 16 or e < 8 or e == 0xF else 4 if e == 0xD else 2
    return (bytes(o), x[1], [(a, k, voice if voice and k == "v" else v) for a, k, v in x[2]]) + tuple(x[3:])
# 타이틀은 원작에서 가장 큰 곡이고 트랙 둘이 같은 베이스를 겹쳐 낸다. PSG의 두 채널은 위상이 어긋나면 서로 지우므로,
# 베이스(음색 8D3A)를 배음이 많은 파형 하나와 그 한 옥타브 위 하나로 나누어 낸다. 느린 화음(트랙 1)은 뺀다
BASS, BASS8 = 0x18D3A, 0x28D3A
MIX = {0x4D: [loud(splice(6, 6), 8), loud(splice(5, 5), 8), loud(splice(7, 4), 8), loud(splice(3, 3, None), 0, BASS), splice(0, 0, True), loud(splice(4, 4, None), 0, BASS8)]}
VO = []; notes = {}; vols = {}
for k, (o, pos, fix, use, dr, u, vol) in tr.items():
    for v, l in use.items(): notes.setdefault(v, []).extend(l)
    for v, l in vol.items(): vols.setdefault(v, []).extend(l)
    for f in fix:
        if f[1] == "v" and f[2] not in VO: VO.append(f[2])
for v in (BASS, BASS8): VO.append(v); notes[v] = notes[0x8D3A]
DR = sorted(set().union(*(x[4] for x in tr.values())))
# ------------------------------------------------------------ PSG의 눈금
KCODE = [0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14]                         # C#부터
def kc(n): n -= 1; return max(0, (n // 12) * 16 + KCODE[n % 12])         # n = 옥타브 * 12 + 음(C = 0)
def freq(n): return 440 * 2 ** (n // 12 - 5 + (n % 12 + 3) / 12) if n % 12 else 440 * 2 ** (n / 12 - 5 + .25)
def quant(wv):
    """파형 32점 -> 0-31. 가운데를 맞추고 꽉 채운다. 돌려주는 값: 바이트열, 꽉 찬 사각파에 대한 크기(dB)"""
    lo, hi = min(wv), max(wv); q = bytes(max(0, min(31, round((x - lo) * 31 / max(1, hi - lo)))) for x in wv); m = sum(q) / 32
    return q, 20 * math.log10(max(.05, math.sqrt(sum((x - m) ** 2 for x in q) / 32) / 15.5))
GONG = (8, 7)                                                           # 징의 두 음역을 더 키우는 dB
GAIN = 9.5                                                              # FM의 0 dB(오퍼레이터 하나, 감쇠 0) -> PSG
waves = []
def wave(q):
    for i, x in enumerate(waves):                                       # 거의 같은 파형은 함께 쓴다
        if min(sum(abs(x[(j + r) % 32] - q[j]) for j in range(32)) for r in range(0, 32, 1)) < 48: return i
    waves.append(q); return len(waves) - 1
# ------------------------------------------------------------ 음색
def carriers(con): return [3] if con < 4 else [2, 3] if con == 4 else [1, 2, 3] if con < 7 else [0, 1, 2, 3]
def patchlog(v, n, off):
    con = b(v) & 7; l = [f"0 20 {b(v) | 0xC0:X}", f"0 30 {b(v + 1):X}", f"0 38 {b(v + 2):X}"]; p = v + 3; order = [0, 2, 1, 3]             # 음색 안의 순서 M1 C1 M2 C2
    for o in order:
        for k, r in enumerate((0x40, 0x60, 0x80, 0xA0, 0xC0, 0xE0)): l.append(f"0 {r + o * 8:X} {0 if k == 1 and o in carriers(con) else b(p + k):X}")
        p += 6
    return "\n".join(l + [f"0 28 {kc(n):X}", "1 08 78", f"{off} 08 00"]) + "\n"
def steps(db):
    q = [max(0, round(-x / 1.5)) for x in db]; out = []
    for x in q:
        if x > 31: break
        if out and out[-1][0] == x and out[-1][1] < 250: out[-1][1] += 1
        else: out.append([x, 1])
    if len(out) > 24:                                                    # 떨림은 줄인다
        o2 = [out[0]]
        for x in out[1:]:
            if abs(x[0] - o2[-1][0]) < 2 and o2[-1][1] < 200: o2[-1][1] += x[1]
            else: o2.append(x)
        out = o2
    if not out: out = [[0, 1]]
    out = out[:40]; end = out[-1]; dead = len(q) and any(x > 31 for x in q)
    if dead: out.append([63, 0])
    else: end[1] = 0
    return out
FAT = {BASS: (0, 31, lambda t: math.tanh(2.5 * math.sin(t))), BASS8: (12, 29, lambda t: sum(math.sin(k * t) / k for k in range(1, 9)))}   # 옥타브, 크기, 파형
I = {k: [] for k in ("WAVE", "SHIFT", "LEV", "REL", "ENVL", "ENVH")}; envs = []
for v_ in VO:
    v = v_ & 0xFFFF; n = sorted(notes.get(v, [48]))[len(notes.get(v, [48])) // 2]; r = sim(patchlog(v, n, 999999), 0, 150); top = max(x[0] for x in r[:12]); f0 = freq(n)
    k = max(range(1, 8), key=lambda i: r[i][2] + r[i][0] / 60); ratio = r[k][1] / f0 if r[k][1] else 1; sh = round(12 * math.log2(max(ratio, .1))); 
    if r[k][2] < .75: sh = 0
    sh = max(-24, min(36, sh)); q, wl = quant(r[k][4] or [0] * 16 + [99] * 16); r2 = sim(patchlog(v, n, 80), 0, 60); i0 = int(80 / TPF) + 2
    rel = max(.3, min(24, (r2[i0][0] - r2[i0 + 6][0]) / 6 / 1.5)) if r2[i0 + 6][0] > -70 else 12
    I["WAVE"].append(wave(q)); I["SHIFT"].append(sh & 255); I["LEV"].append(max(0, min(63, round(31 + (top - wl + GAIN - 7 * .75 - 4.5) / 1.5))))
    I["REL"].append(max(1, min(255, round(rel * 8)))); envs.append(b"".join(bytes(x) for x in steps([x[0] - top for x in r])))
    if v_ in FAT: sh8, lev, fw = FAT[v_]; I["WAVE"][-1] = wave(quant([fw(2 * math.pi * i / 32) for i in range(32)])[0]); I["SHIFT"][-1] = sh + sh8 & 255; I["LEV"][-1] = lev
    vv = vols.get(v, [0]); print(f"음색 {v:04X} 음 {n} 비율 {ratio:.2f} 상관 {r[k][2]:.2f} 크기 {I['LEV'][-1]} 음량 {min(vv)}-{max(vv)} -> {I['LEV'][-1] - min(vv) // 2} 놓음 {rel:.1f} 곡선 {len(envs[-1])}")
# ------------------------------------------------------------ 스트림: 효과음과 드럼. 기록 = 프레임 수(0 = 끝), 음량 | b7 잡음, 잡음 값 또는 주기 2바이트
def stream(r, cut=-44):
    n = max([i for i, x in enumerate(r) if x[0] > cut], default=0) + 1; r = r[:n]
    wsum = sum(10 ** (x[0] / 20) for x in r); tone = sum(10 ** (x[0] / 20) * (x[2] > .72) for x in r) / wsum > .5
    best = max(r, key=lambda x: x[2] * 10 ** (x[0] / 40)); q, wl = quant(best[4] or [0] * 16 + [99] * 16); wn = wave(q) if tone else 0; out = []
    z = [x[3] for x in r]; z = [sum(z[max(0, i - 1):i + 2]) / len(z[max(0, i - 1):i + 2]) for i in range(n)]; f = 0
    for i, x in enumerate(r):
        if tone:
            if x[2] > .6 or not f: f = x[1] or 100
            vol = round(31 + (x[0] - wl + GAIN) / 1.5); p = max(20, min(4095, round(CLK / 32 / f))); e = (max(0, min(31, vol)), p)
        else: vol = round(31 + (x[0] + GAIN - 3) / 1.5); d = max(1, min(31, round(CLK / 64 / max(1, 2 * z[i] * FR)))); e = (max(0, min(31, vol)) | 0x80, 31 - d)
        o = out[-1] if out else None; near = o and o[0] < 250 and (o[1] == e or o[0] < 4 and abs(o[1][0] - e[0]) < 2 and (abs(o[1][1] - e[1]) < 2 if not tone else o[1][1] == e[1]))
        if near: o[0] += 1
        else: out.append([1, e])
    d = bytearray((wn,))
    for c, (vo, p) in out: d += bytes((c, vo)) + (bytes((p,)) if vo & 0x80 else bytes((p & 255, p >> 8)))
    return bytes(d) + b"\0", tone, n
fxs = {}; mono = [b(0xF34F + i) for i in range(0x3C)]
USED = [3, 4, 5, 6, 7, 9, 0xC, 0xD, 0xE, 0xF, 0x10, 0x11, 0x12, 0x13, 0x14, 0x15, 0x17, 0x19, 0x1A, 0x1B, 0x1E, 0x1F, 0x21, 0x22, 0x23, 0x24, 0x27, 0x28, 0x29, 0x2D, 0x2E, 0x2F, 0x30, 0x31, 0x32, 0x33, 0x35, 0x36, 0x37, 0x39, 0x3A, 0x3B]
for c in USED:
    m = mono[c]
    if m in fxs: continue
    log = run(T + "/drv", ROMF, "1300", "3:71", f"5:{c:X}"); rs = []
    for ch in range(3):
        if any(l.split()[1] == "08" and int(l.split()[2], 16) & 7 == ch and int(l.split()[2], 16) > 7 for l in log.splitlines()): rs.append(sim(log, ch, 110))
    r = [max(x, key=lambda q: q[0]) for x in zip(*rs)]
    while r[0][0] < -40: r = r[1:]
    d, tone, n = stream(r); fxs[m] = d; print(f"효과 {m:02X} {'음' if tone else '잡음'} {n}프레임 {len(d)}바이트")
drs = {}
fake = bytearray(rom); at = track(0x41, 0)
for d in DR:
    fake[at - 0x8000:at - 0x8000 + 8] = bytes((8, 1, 9, 8, 0x60 | d, 0x60, 0x60, 0xF)); open(T + "/rom", "wb").write(fake)
    log = run(T + "/drv", T + "/rom", "900", "3:71", "5:41"); log = "\n".join(l for l in log.splitlines() if not (l.split()[1] == "08" and int(l.split()[2], 16) & 7 != 3))
    r = sim(log, 3, 60)
    while r[0][0] < -40: r = r[1:]
    x, tone, n = stream(r, -40); drs[d] = x; print(f"드럼 {d} {'음' if tone else '잡음'} {n}프레임 {len(x)}바이트")
# 징: 곡 4D 끝의 네 트랙이 함께 내는 음색 8C47. 높이가 없는 변조음이라 프레임마다 가장 센 주파수를 두 음역에서 골라 두 채널로 낸다
log = run(T + "/drv", ROMF, "6000", "3:71", "5:4D"); NG = 430; raw = None
for ch in (3, 4, 5, 6):
    l = [x for x in log.splitlines()]; open(T + "/log", "w").write("\n".join(l)); run(T + "/sim", T + "/log", str(ch), str(NG), T + "/raw"); import array
    d = array.array("h"); d.frombytes(open(T + "/raw", "rb").read()); raw = list(d) if raw is None else [x + y for x, y in zip(raw, d)]
DS = 8; low = [sum(raw[i:i + DS]) / DS / 7000 for i in range(0, len(raw) - DS, DS)]; fs = CLK / 64 / DS; W = int(fs / FR * 2)
g0 = round(60 * 26 * 0.0020025 * FR) + 1                                # 앞부분 60단위의 끝
def band(f0, f1, n):
    out = []; win = [.5 - .5 * math.cos(2 * math.pi * i / W) for i in range(W)]; fq = [f0 * (f1 / f0) ** (i / (n - 1)) for i in range(n)]
    for k in range(g0, NG - 3, 2):
        a = int(k * fs / FR); x = [p * q for p, q in zip(low[a:a + W], win)]; best_ = (0, f0); tot = 0
        for f in fq:
            c = 2 * math.cos(2 * math.pi * f / fs); s1 = s2 = 0
            for v in x: s1, s2 = v + c * s1 - s2, s1
            e = s1 * s1 + s2 * s2 - c * s1 * s2; tot += e; best_ = max(best_, (e, f))
        out.append((20 * math.log10(max(1e-5, math.sqrt(tot / n) / W * 4)), best_[1]))
    return out
def gong(bn, wv, gain):
    d = bytearray((wave(wv),)); last = 31
    for i, (db, f) in enumerate(bn):
        v = max(0, min(31, round(31 + (db + GAIN + gain) / 1.5))); p = max(20, min(4095, round(CLK / 32 / f))); d += bytes((2, v, p & 255, p >> 8))
    while len(d) > 5 and d[-3] == 0: del d[-4:]
    return bytes(d) + b"\0"
import random; rnd_ = random.Random(7)
sq_ = quant([math.sin(2 * math.pi * i / 32) + .5 * math.sin(4 * math.pi * i / 32 + 1) + .3 * math.sin(6 * math.pi * i / 32 + 2) for i in range(32)])[0]
drs[15] = gong(band(45, 260, 40), sq_, GONG[0]); drs[12] = gong(band(260, 1600, 40), sq_, GONG[1]); print("징", len(drs[15]), len(drs[12]))
# ------------------------------------------------------------ 배치: 뱅크 0($4000) = 표, 스트림, 음색, 짧은 곡, 뱅크 1-($6000) = 긴 곡
D = bytearray(); lab = {}
def put(n, d): lab[n] = 0x4000 + len(D); D.extend(d)
order = {}                                                             # 트랙 -> PSG 채널: 드럼은 잡음이 나는 4번
SNDTAB = {}
Z = lambda a: bytes(x & 255 for x in a); H = lambda a: bytes(x >> 8 for x in a)
put("S_WAVE", b"".join(waves))
for k in ("WAVE", "SHIFT", "LEV", "REL"): put("I_" + k, bytes(I[k]))
ep = {}
for e in envs:
    if e not in ep: ep[e] = 0x4000 + len(D); D.extend(e)
put("I_ENVL", Z([ep[e] for e in envs])); put("I_ENVH", H([ep[e] for e in envs]))
F = bytearray(); sp = {}                                               # 스트림의 뱅크($6000)
for c, d in fxs.items(): sp[c] = 0x6000 + len(F); F.extend(d)
dp = {}
for c, d in drs.items(): dp[c] = 0x6000 + len(F); F.extend(d)
fa = [sp.get(mono[c], 0) if c in USED else 0 for c in range(0x3C)]; put("S_FXL", Z(fa)); put("S_FXH", H(fa))
da = [dp.get(c, 0) for c in range(16)]; put("S_DRL", Z(da)); put("S_DRH", H(da)); put("S_LEN", bytes(LEN))
NP = 150; per = [max(1, min(4095, round(CLK / 32 / freq(n - 24)))) for n in range(NP)]; put("S_PERL", Z(per)); put("S_PERH", H(per))   # 번호 = 음 + 24
M = bytearray(); hdr = {}
for t in sorted(TUNES, key=lambda t: -sum(len(tr[k][0]) for k in tr if k[0] == t)):
    ks = [k for k in tr if k[0] == t]; dk = [k for k in ks if tr[k][4]]; mel = [k for k in ks if k not in dk]; ch = {}; free = [0, 1, 2, 3] + ([] if dk else [4]) + [5]
    for k in dk[:1]: ch[4] = k                                          # 드럼은 잡음이 나는 채널 4
    for k in mel:
        if free: ch[free.pop(0)] = k
    if t in PICK: ch = {c: (t, i) for c, i in enumerate(PICK[t])}
    if t in MIX: ch = {c: (t, 100 + c) for c, x in enumerate(MIX[t]) if x and x[0]}; tr.update({(t, 100 + c): x for c, x in enumerate(MIX[t]) if x and x[0]})
    n = sum(len(tr[k][0]) for k in ch.values()); big = len(M) + n <= 8192; to, org = (M, 0x6000) if big else (D, 0x4000); h = []
    for c in range(6):
        if c not in ch: h.append(0); continue
        o, pos, fix, *_ = tr[ch[c]]; base = org + len(to); o = bytearray(o)
        for at_, kind, x in fix:
            if kind == "v": o[at_] = VO.index(x)
            else: q = base + pos[x]; o[at_:at_ + 2] = bytes((q & 255, q >> 8))
        to += o; h.append(base)
    hdr[t] = h; print(f"곡 {t:02X} {n}바이트 {org:X} 채널 {''.join('-' if x == 0 else str(c) for c, x in enumerate(h))} 드럼 {len(dk)} 길이 {max(tr[k][5] for k in ks)}")
ho = [0] * 14
for t, h in hdr.items(): ho[t & 0x3F] = 0x4000 + len(D); D.extend(b"".join(bytes((x & 255, x >> 8)) for x in h))
put("S_TUNL", Z(ho)); put("S_TUNH", H(ho)); print("파형", len(waves), "음색", len(VO), "표", len(D), "음악", len(M), "스트림", len(F)); assert max(len(D), len(M), len(F)) <= 8192
for n, x in (("sound", bytes(D).ljust(8192, b"\xFF") + bytes(M).ljust(8192, b"\xFF")), ("sndfx", bytes(F).ljust(8192, b"\xFF"))): open(G + n + ".bin", "wb").write(x)
import json                                                            # 자리의 목록: make_source.py 가 주석 달린 소스로 풀어 쓸 때 쓴다
json.dump({"lab": lab, "org": {"D": 0x4000, "M": 0x6000}, "tracks": [[t, c, a] for t, h in hdr.items() for c, a in enumerate(h) if a], "fx": sp, "drum": dp, "env": [[ep[e], len(e)] for e in ep],
           "voices": VO, "len": [len(D), len(M), len(F)]}, open(G + "sound.json", "w"))
open(G + "snd.inc", "w").write("; make_snd.py 가 만든다\n" + "".join(f"{k} = ${v:04X}\n" for k, v in lab.items())); subprocess.run(["rm", "-rf", T])
