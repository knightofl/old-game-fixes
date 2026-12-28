#!/usr/bin/env python3
"""Compare runtime/arc.wav and pce.wav made by tools/mame/sndtest.lua (same command times). Needs numpy:
../kicker/runtime/venv/bin/python tools/sndcmp.py "01:20,02:1" """
import os, sys, wave, numpy as np
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/"
def rd(n):
    w = wave.open(R + n); d = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, w.getnchannels()).mean(1); return w.getframerate(), d
(ra, a), (rb, b) = rd("arc.wav"), rd("pce.wav"); H = ra // int(os.getenv("W", "20"))
def spec(d):
    n = len(d) // H; f = d[:n * H].reshape(n, H) * np.hanning(H); return np.abs(np.fft.rfft(f, 4 * H))
q = np.arange(2 * H + 1) * ra / (4 * H); t = 3.0
def bands(S, lo, hi): return S[:, (q >= lo) & (q < hi)]
for c in sys.argv[1].split(","):
    n, s = c.split(":"); s = float(s); x, y = (d[int(t * ra):int((t + s) * ra)] for d in (a, b)); t += s
    X, Y = spec(x), spec(y); m = min(len(X), len(Y)); X, Y = X[:m], Y[:m]
    # chroma-like comparison: energy per semitone 55-1760 Hz
    e = 55 * 2 ** (np.arange(61) / 12 - 1 / 24); CX, CY = (np.stack([np.sqrt((bands(S, e[i], e[i + 1] + 5) ** 2).sum(1)) for i in range(60)], 1) for S in (X, Y))
    nn = lambda S: S / (np.linalg.norm(S, axis=1, keepdims=True) + 1e2); sim = (nn(CX) * nn(CY)).sum(1); L = CX.max(1) > CX.max() / 30
    base = (np.roll(nn(CX), 20, 0) * nn(CY)).sum(1)
    db = lambda S, lo, hi: 10 * np.log10((bands(S, lo, hi) ** 2).sum() + 1) - 10 * np.log10((bands(S, 60, 8000) ** 2).sum() + 1)
    print(n, f"rms arcade {x.std():6.0f} port {y.std():6.0f} peak {abs(x).max():6.0f} {abs(y - y.mean()).max():6.0f} similarity {sim[L].mean():.2f} (shifted {base[L].mean():.2f}) bands dB <250/1k/3k/8k arcade",
          " ".join(f"{db(X, *r):.0f}" for r in ((60, 250), (250, 1000), (1000, 3000), (3000, 8000))), "port", " ".join(f"{db(Y, *r):.0f}" for r in ((60, 250), (250, 1000), (1000, 3000), (3000, 8000))))
