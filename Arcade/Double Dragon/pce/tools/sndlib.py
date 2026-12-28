"""Song data of the arcade sound ROM: walks the tracks (format: src/sound/sound.asm, snd_track_event)."""
import os, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); sys.path.insert(0, R + "/tools")
rom = open(R + "/regions/sound_8000.bin", "rb").read()
b = lambda a: rom[a - 0x8000]; w = lambda a: b(a) << 8 | b(a + 1)
def song(n):
    h = w(0x9000 + 2 * n); k = b(h); return (1 if k & 0x80 else k), bool(k & 0x80), b(h + 1), [(w(h + 2 + 4 * i), w(h + 4 + 4 * i)) for i in range(1 if k & 0x80 else k)]
LEN = {0x80: 1, 0x81: 1, 0x82: 2, 0x83: 2, 0x84: 3, 0x85: 2, 0x86: 2, 0x87: 1, 0x88: 2, 0x89: 2}
def walk(seq, voice, limit=20000, forever=False):
    """yield (tick, note after transpose or 0, duration, voice, level command state) ; loops with n = 0 end the walk"""
    p = seq; t = 0; la = lb = None; na = nb = 0; tr = b(voice + 5); v = voice; lev = None; vel = []; gate = 0
    while t < limit:
        c = b(p)
        if c < 0x80:
            d = b(p + 1); n = 0
            if c:
                n = c + tr
                if n >= 256: n -= 256; n = n if n < 0x5F else 1
                else: n = min(n, 0x5F)
            yield t, n, d, v, lev, tuple(vel), gate; t += d or 8; p += 2; continue
        if c == 0x80: la = p + 1; p += 1
        elif c == 0x81: lb = p + 1; p += 1
        elif c in (0x82, 0x83):
            n = b(p + 1); cur, mark = (na, la) if c == 0x82 else (nb, lb)
            if n == 0 and not forever: return
            cur = (n or 256) - 1 if cur == 0 else cur - 1
            if c == 0x82: na = cur
            else: nb = cur
            p = mark if cur else p + 2
        elif c == 0x84: v = w(p + 1); tr = b(v + 5); lev = None; vel = []; p += 3
        elif c == 0x85: lev = b(p + 1); vel = []; p += 2
        elif c == 0x86: tr = tr + b(p + 1) & 255; p += 2
        elif c == 0x87: return
        elif c == 0x88: gate = b(p + 1); p += 2
        elif c == 0x89: vel.append(b(p + 1)); p += 2
        else: raise ValueError(hex(p))
