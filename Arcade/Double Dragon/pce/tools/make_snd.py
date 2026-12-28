#!/usr/bin/env python3
"""Sound data of the port -> pce/gen/sound.bin, snd.inc: 16 KB for the player (songs with their original note data, instruments made from
the YM2151 voices: 32 step wave, envelope, release) and the ADPCM samples as 4 bit PCM at 3496 Hz."""
import collections, math, os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sndlib import *
G = R + "/pce/gen/"
SONGS = [1, 2, 3, 4, 6, 7, 9, 0xA, 0xC, 0xD, 0xE, 0xF, 0x10, 0x11, 0x12]     # 05, 08 and 0B are never started by the game
NOISE = {0xDE2D: 31, 0xDAB5: 31, 0xDDE3: 28, 0xDE52: 24, 0xDE08: 27}     # percussion voices played with the noise generator: rate
CLK = 3579545.0
OCT = {0: 1, 1: 2, 2: 3, 4: 4, 5: 5, 6: 6, 8: 7, 9: 8, 10: 9, 12: 10, 13: 11, 14: 12}         # YM2151 note codes, semitones above C
KC = 0; 
for l in open(R + "/analysis/notes/sound/sound.notes"):
    f = l.split()
    if len(f) == 3 and f[0] == "L" and f[2] == "snd_key_codes": KC = int(f[1], 16)
def freq(n): k = b(KC + n); return 440.0 * 2 ** (((k >> 4) - 4) + (OCT.get(k & 15, 12) - 9) / 12)
VC = 0
for l in open(R + "/analysis/notes/sound/sound.notes"):
    f = l.split()
    if len(f) == 3 and f[0] == "L" and f[2] == "snd_vel_curve_1": VC = int(f[1], 16)
curve = lambda c, v: b(VC + (c - 1) * 32 + v) if c else 0
# ------------------------------------------------------------ which voices, notes, levels
use = collections.defaultdict(collections.Counter); order = []
for s in SONGS:
    for q, v in song(s)[3]:
        if v not in order: order.append(v)
        for t, n, d, vo, lev, vel, gate in walk(q, v):
            if vo not in order: order.append(vo)
            if n: use[vo][n] += 1
FXV = {v for s in SONGS if song(s)[1] for q, v in song(s)[3]}
# ------------------------------------------------------------ voices
def rate(r, ks, note): return 0 if r == 0 else min(63, 2 * r + ((b(KC + note) >> 2) >> (3 - ks)))
def speed(R): return 0.0 if R < 4 else 18643.0 * (4 + (R & 3)) / 8 * 2.0 ** ((R >> 2) - 11)        # attenuation units (3/32 dB) per second
def envelope(v, op, note, n=400):
    """attenuation in dB per frame of 1/59.82 s, release speed in dB per frame"""
    ks, ar = b(v + 21 + op) >> 6, b(v + 21 + op) & 31; d1 = b(v + 25 + op) & 31; d2 = b(v + 29 + op) & 31; sr = b(v + 33 + op); sl = (~sr >> 4) & 15; rr = sr & 15
    a = 1023.0; out = []; st = 0; sl = 93 / .09375 if sl == 15 else sl * 32; sub = 40; dt = 1 / 59.82 / sub
    sa, s1, s2 = (speed(rate(x, ks, note)) for x in (ar, d1, d2))
    if rate(ar, ks, note) >= 60: a = 0; st = 1
    for f in range(n):
        m = 0
        for _ in range(sub):
            if st == 0:
                a -= a * sa / 16 * dt + 0.5 * sa / 16 * dt
                if a <= 1: a = 0; st = 1
            elif st == 1:
                a += s1 * dt
                if a >= sl: st = 2
            else: a = min(1023, a + s2 * dt)
            m += a
        out.append(m / sub * .09375)
    return out, speed(rate(2 * rr + 1, ks, note)) * .09375 / 59.82
def levels(v):
    r = []
    for o in range(4):
        c = b(v + 13 + o) & 7; l = b(v + 17 + o) * 2
        if c: l = min(255, max(0, l - curve(c, 31)) + curve(c, 16))
        r.append(l)
    return r
CAR = {0: [3], 1: [3], 2: [3], 3: [3], 4: [2, 3], 5: [1, 2, 3], 6: [1, 2, 3], 7: [1, 2, 3]}        # operators M1 M2 C1 C2; M1 is never keyed on
def instrument(v):
    note = round(sum(n * c for n, c in use[v].items()) / max(1, sum(use[v].values()))); con = b(v + 6) & 7; lv = levels(v); env = [envelope(v, o, note) for o in range(4)]
    mul = [(b(v + 9 + o) & 15) or .5 for o in range(4)]; dt = [2 ** ([0, 600, 781, 950][b(v + 29 + o) >> 6] / 1200) for o in range(4)]
    mu = [max(1, round(m * d * 2)) for m, d in zip(mul, dt)]; g = 0
    ops = [1, 2, 3]
    for o in ops: g = math.gcd(g, mu[o])
    base = g / 2; h = [m // g for m in mu]             # wave = one period of base * note frequency
    # brightness: envelope of the modulators over the first tenth of a second
    amp = [10 ** (-((255 - lv[o]) / 2 * .75 + sum(env[o][0][1:7]) / 6) / 20) for o in range(4)]
    car = CAR[con]; best = min(sum(env[o][0][1:7]) / 6 for o in car)
    ca = {o: 10 ** (-(sum(env[o][0][1:7]) / 6 - best) / 20) for o in car}
    def smp(t):
        s = lambda o, m=0: math.sin(2 * math.pi * (h[o] * t + 4 * m))
        if con in (0, 1, 2): return s(3, amp[1] * s(1, amp[2] * s(2)))
        if con == 3: return s(3, amp[1] * s(1) + amp[2] * s(2))
        if con == 4: return ca[2] * s(2) + ca[3] * s(3, amp[1] * s(1))
        return sum(ca[o] * s(o) for o in (1, 2, 3))
    N = 32 * 16; x = [smp((i + .5) / N) for i in range(N)]
    # keep the harmonics that 32 steps can show
    H = [(sum(x[i] * math.cos(2 * math.pi * k * i / N) for i in range(N)) * 2 / N, sum(x[i] * math.sin(2 * math.pi * k * i / N) for i in range(N)) * 2 / N) for k in range(1, 15)]
    y = [sum(c * math.cos(2 * math.pi * (k + 1) * i / 32) + s * math.sin(2 * math.pi * (k + 1) * i / 32) for k, (c, s) in enumerate(H)) for i in range(32)]
    lo, hi = min(y), max(y); sc = 31 / max(hi - lo, 1e-6); wave = bytes(min(31, max(0, round((q - lo) * sc))) for q in y)
    rms = math.sqrt(sum(q * q for q in x) / N); rw = math.sqrt(sum((q - sum(wave) / 32) ** 2 for q in wave) / 32) / 11.0      # a sine over the full range has 11
    gain = 20 * math.log10(max(rms / .7071, .05) / max(rw, .1))
    # loudness: power sum of the carriers
    e = [-10 * math.log10(sum(ca[o] ** 2 * 10 ** (-(env[o][0][f] - 0) / 10) for o in car) / sum(ca[o] ** 2 for o in car)) for f in range(400)]
    rel = max(min(env[o][1] for o in car), .02)
    return note, base, wave, gain, e, rel
def steps(e):
    """run lengths of 1.5 dB steps; the last one holds"""
    q = [min(31, round(x / 1.5)) for x in e]; out = []
    for x in q:
        if out and out[-1][0] == x and out[-1][1] < 255: out[-1][1] += 1
        else: out.append([x, 1])
    if out[-1][0] >= 31 or len(out) < 2 or out[-1][1] > 60: out[-1][1] = 0
    else: out[-1][1] = 0
    r = [out[0]]                                       # join steps of a single frame in fast decays
    for x in out[1:]: r.append(x)
    return r
D = bytearray(8192); pos = 0; lab = {}
def put(name, data):
    global pos
    lab[name] = 0x4000 + pos; D[pos:pos + len(data)] = data; pos += len(data); assert pos <= 8192, (name, pos)
put("S_SONGS", bytes(2 * 20)); ni = len(order)
SEMI = 36                                            # first entry of the period table = note - 36
per = [min(4095, max(1, round(CLK / 32 / (freq(min(max(n, 0), 95)) * 2 ** ((n - min(max(n, 0), 95)) / 12))))) for n in range(-SEMI, 160)]
put("S_PERLO", bytes(p & 255 for p in per)); put("S_PERHI", bytes(p >> 8 for p in per)); put("S_CURVE", bytes(b(VC + i) for i in range(224)))
I = collections.defaultdict(list); waves = []; envs = []; envpos = []
for v in order:
    note, base, wave, gain, e, rel = instrument(v); c = b(v + 16) & 7
    nz = NOISE.get(v); semi = round(12 * math.log2(base) + b(v + 7) / 256)
    k = 31 + (8 if v in FXV else 3) + round(gain / 1.5) + (2 if nz else 0)
    if wave not in waves: waves.append(wave)
    st = b"".join(bytes(x) for x in steps(e)); envs.append(st)
    r = min(65535, round(rel / 1.5 * 256))
    for n, x in dict(TR=b(v + 5), LVL=levels(v)[3], CUR=c, K=k, WAVE=waves.index(wave), RELL=r & 255, RELH=r >> 8, NOISE=0x80 | nz if nz else 0, SEMI=semi + SEMI).items(): I[n].append(x & 255)
    print(f"voice {v:04X} base {base} semi {semi} k {k} rel {rel:.2f} dB/frame env {len(st)} bytes, {[tuple(x) for x in steps(e)][:7]}")
for n in I: put("I_" + n, bytes(I[n]))
ep = {}; blob = b""
for s in envs:
    if s not in ep: ep[s] = len(blob); blob += s
put("S_ENV", blob); E = lab["S_ENV"]
put("I_ENVL", bytes((E + ep[s]) & 255 for s in envs)); put("I_ENVH", bytes((E + ep[s]) >> 8 for s in envs))
put("S_WAVE", b"".join(waves)); print(ni, "voices", len(waves), "waves", len(blob), "envelope bytes; before the songs", pos)
# ------------------------------------------------------------ songs: note data as in the ROM, voice pointers become numbers
MB = [bytearray(), bytearray()]; sbank = [0] * 20; trk = {}
for s in SONGS:
    k, fx, tempo, tr = song(s); trk[s] = []
    for q, v in tr:
        out = b""; p = q
        while True:
            c = b(p)
            if c < 0x80: out += rom[p - 0x8000:p - 0x7FFE]; p += 2; continue
            if c == 0x84: out += bytes((0x84, order.index(w(p + 1)))); p += 3; continue
            out += rom[p - 0x8000:p - 0x8000 + LEN[c]]; p += LEN[c]
            if c == 0x87: break
        trk[s].append((out, order.index(v)))
for s in sorted(SONGS, key=lambda s: -sum(len(t[0]) for t in trk[s])):
    k, fx, tempo, tr = song(s); L = sum(len(t[0]) for t in trk[s]); ptrs = []; m = None if fx or L < 300 else 0 if len(MB[0]) + L <= 8192 else 1
    for n, (out, v) in enumerate(trk[s]):
        if m is None: ptrs.append((0x4000 + pos, v)); put(f"T_{s}_{n}", out)
        else: ptrs.append((0x6000 + len(MB[m]), v)); MB[m] += out; assert len(MB[m]) <= 8192
    if m: sbank[s] = m
    struct.pack_into("<H", D, 2 * s, 0x4000 + pos); put(f"H_{s}", bytes((k | (0x80 if fx else 0), 256 - tempo)) + b"".join(struct.pack("<HB", *x) for x in ptrs))
    print(f"song {s:02X} {L} bytes, bank {m}")
put("S_SBANK", bytes(sbank)); print("music banks", len(MB[0]), len(MB[1]))
print("player data", pos)
# ------------------------------------------------------------ samples
STEP = [math.floor(16 * (11 / 10) ** n) for n in range(49)]; ADJ = [-1, -1, -1, -1, 2, 4, 6, 8]
def adpcm(d):
    sig, st, out = 0, 0, []
    for B in d:
        for nb in (B >> 4, B & 15):
            s = STEP[st]; x = s // 8 + (s if nb & 4 else 0) + (s // 2 if nb & 2 else 0) + (s // 4 if nb & 1 else 0); sig = max(-2048, min(2047, sig + (-x if nb & 8 else x)))
            st = max(0, min(48, st + ADJ[nb & 7])); out.append(sig)
    return out
FS, FD = 375000 / 48, 7159090 / 1024 / 2
def resample(x):
    n = int(len(x) * FD / FS); out = []; W = 12; r = FD / FS
    for i in range(n):
        c = i / r; a = 0; s = 0
        for j in range(int(c - W), int(c + W) + 1):
            u = (j - c) * r * .95; k = (math.sin(math.pi * u) / (math.pi * u) if abs(u) > 1e-9 else 1) * (.5 + .5 * math.cos(math.pi * (j - c) / (W + 1)))
            s += k
            if 0 <= j < len(x): a += k * x[j]
        out.append(a / s)
    return out
chip = [open(R + f"/regions/adpcm{i}.bin", "rb").read() for i in (1, 2)]; S = bytearray(); tab = []
# The opening scene sends 80 (the blow, chip 1) and two frames later 99 (the scream of the woman, chip 0); the arcade plays both at once. With one converter
# the scream would cut the blow off, so 99, which is used nowhere else ($B492), contains the rest of the blow as well
def pcm(i): return resample(adpcm(chip[0 if b(0x8966 + 3 * i) & 1 else 1][(b(0x8967 + 3 * i) >> 1) * 512:(b(0x8968 + 3 * i) >> 1) * 512]))
for i in range(27):
    x = pcm(i)
    if i == 0x19: k = pcm(0)[int(FD / 30):]; x = [q * 1.4 + (k[j] * .8 if j < len(k) else 0) for j, q in enumerate(x)]
    dc = sum(x) / len(x); x = [q - dc for q in x]
    while len(x) > 200 and max(abs(q) for q in x[-100:]) < (25 if i == 0x19 else 60): del x[-100:]
    pk = max(abs(q) for q in x); g = min(7.4 / pk, 7.4 / 650); er = 0; o = []
    for q in x: o.append(max(0, min(15, math.floor(7.6 * math.tanh(2.2 * q * g / 7.4) + 8))))
    if len(o) & 1: o.append(8)
    d = bytes((o[j] | o[j + 1] << 4) or 0x11 for j in range(0, len(o), 2)) + b"\0"
    tab.append((len(S), pk, len(d))); S += d
print("samples", len(S), "bytes;", " ".join(f"{0x80 + i:02X}:{t[1]:.0f}" for i, t in enumerate(tab)))
B0 = pos + 27 * 3                                   # the samples follow in the same bank
tab = [(t[0] + B0,) + t[1:] for t in tab]
put("S_SMPB", bytes(2 + (t[0] >> 13) for t in tab)); put("S_SMPL", bytes(t[0] & 255 for t in tab)); put("S_SMPH", bytes(0x60 | t[0] >> 8 & 31 for t in tab))
open(G + "sound.bin", "wb").write(bytes(MB[0]).ljust(8192, b"\xFF") + bytes(MB[1]).ljust(8192, b"\xFF") + bytes(D[:pos]) + S); print("total", 16384 + pos + len(S))
open(G + "snd.inc", "w").write("; made by make_snd.py\n" + "".join(f"{k} = ${v:04X}\n" for k, v in lab.items() if k[:2] in ("S_", "I_")))
