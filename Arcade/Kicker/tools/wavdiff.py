#!/usr/bin/env python3
"""Compare two recordings (runtime/arc.wav, runtime/pce.wav): align the end of the recordings by loudness, then compare the strongest
frequencies per 1/20 s. Needs numpy: runtime/venv/bin/python tools/wavdiff.py"""
import os, wave, numpy as np
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/"
def rd(n):
    w = wave.open(R + n); d = np.frombuffer(w.readframes(w.getnframes()), "<i2").reshape(-1, w.getnchannels()).mean(1); return w.getframerate(), d
(ra, a), (rb, b) = rd("arc.wav"), rd("pce.wav"); N = 20; H = ra // N
print("rate", ra, rb, "seconds", len(a) / ra, len(b) / rb, "peak", abs(a).max(), abs(b).max())
RATE = 60.606 / 59.826                                            # the PC Engine runs 1.3 % slower: longer steps
def spec(d, k=1.0):
    n = int((len(d) - H) / (H * k)); f = np.stack([d[int(i * H * k):int(i * H * k) + H] for i in range(n)]) * np.hanning(H); return np.abs(np.fft.rfft(f, 8 * H))
A, B = spec(a), spec(b, RATE); q = np.arange(A.shape[1]) * ra / (8 * H); lo = (q > 100) & (q < 2500)
la, lb = A[:, lo], B[:, lo]; norm = lambda x: x / (np.linalg.norm(x, axis=1, keepdims=True) + 1e3)
na, nb = norm(la), norm(lb); best = (-1, 0)
for s in range(-len(na), len(nb)):
    i0, i1 = max(0, -s), min(len(na), len(nb) - s)
    if i1 - i0 < 200: continue
    c = (na[i0:i1] * nb[i0 + s:i1 + s]).sum(1); best = max(best, (c.mean(), s))
s = best[1]; i0, i1 = max(0, -s), min(len(na), len(nb) - s); print("shift", s / N, "s, mean spectral similarity", round(best[0], 3))
x, y = la[i0:i1], lb[i0 + s:i1 + s]; loud = (x.max(1) > x.max() / 20) & (y.max(1) > y.max() / 20); fq = q[lo]
# notes are chords: is the strongest arcade tone also a strong tone of the port?
near = lambda k, f: y[k][(fq > f * .98) & (fq < f * 1.02)].max() / y[k].max()
print("strongest arcade tone at least half as strong as the port's strongest:", round(float(np.mean([near(k, fq[x[k].argmax()]) > .5 for k in np.where(loud)[0]])), 3))
cents = 1200 * np.log2(fq[y.argmax(1)] / fq[x.argmax(1)])[loud]
print("loud slices", loud.sum(), "same strongest tone (within 35 cents):", round(float((abs(cents) < 35).mean()), 3), "median cents", round(float(np.median(cents)), 1))
rms = lambda d, k: d[int(k * H):int(k * H) + H].std(); r = [rms(b, (k + s) * RATE) / rms(a, k) for k in range(i0, i1) if rms(a, k) > 200]
print("loudness port / arcade: median", round(float(np.median(r)), 2), "10%-90%", np.round(np.percentile(r, [10, 90]), 2))
for k in range(i0 + 100, i0 + 400, 30): print(k, "arcade", np.round(np.sort(fq[np.argsort(A[k][lo])[-1:]])), "port", np.round(fq[np.argsort(B[k + s][lo])[-1:]]), "rms", round(rms(a, k)), round(rms(b, (k + s) * RATE)))
# timing of single notes may differ by a driver tick or a frame: best match within +-2 slices, and the drift of the best offset
c = np.stack([[(na[k] * nb[min(max(k + s + o, 0), len(nb) - 1)]).sum() for o in range(-6, 7)] for k in range(i0, i1)])
print("similarity with the best offset within +-2 slices: mean", round(float(c[:, 4:9].max(1).mean()), 3), "| share above 0.8:", round(float((c[:, 4:9].max(1) > .8).mean()), 3))
print("mean similarity per offset -6..6:", np.round(c.mean(0), 2)); print("by time (20 parts):", [round(float(z[:, 4:9].max(1).mean()), 2) for z in np.array_split(c, 20)])
w = np.argsort(c[:, 4:9].max(1))[:400:40] + i0
for k in w:
    top = lambda M: [int(fq[j]) for j in sorted([j for j in range(1, M.size - 1) if M[j] > M[j - 1] and M[j] >= M[j + 1] and M[j] > M.max() * .3], key=lambda j: -M[j])[:6]]
    print(k, round(float(c[k - i0].max()), 2), "arcade", top(la[k]), "port", top(lb[k + s]))
