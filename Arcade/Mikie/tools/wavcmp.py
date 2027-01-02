#!/usr/bin/env python3
"""두 녹음을 견준다: 가장 센 음 네 개(Hz)와 크기. 사용법: wavcmp.py a.wav b.wav 시작초a 시작초b 길이   길이 0 = 0.1초마다 크기만"""
import array, cmath, math, sys, wave
def load(p):
    w = wave.open(p); c = w.getnchannels(); d = array.array("h", w.readframes(w.getnframes())); return [sum(d[i:i + c]) / c for i in range(0, len(d), c)], w.getframerate()
def fft(x):
    n = len(x)
    if n == 1: return x
    e, o = fft(x[::2]), fft(x[1::2]); t = [cmath.exp(-2j * math.pi * k / n) * o[k] for k in range(n // 2)]
    return [e[k] + t[k] for k in range(n // 2)] + [e[k] - t[k] for k in range(n // 2)]
def rms(x): m = sum(x) / len(x); return math.sqrt(sum((v - m) ** 2 for v in x) / len(x))
def peaks(x, r):
    N = 8192; x = x[:N]; m = sum(x) / N; s = [abs(v) for v in fft([(v - m) * (.5 - .5 * math.cos(2 * math.pi * i / N)) for i, v in enumerate(x)])[:N // 4]]; o = []
    for _ in range(4):
        i = max(range(len(s)), key=s.__getitem__); o.append(round(i * r / N)); s[max(0, i - 4):i + 5] = [0] * len(s[max(0, i - 4):i + 5])
    return o, round(rms(x))
(a, r), (b, q) = load(sys.argv[1]), load(sys.argv[2]); sa, sb, L = map(float, sys.argv[3:6])
if L == 0:
    for n, d, k in (("a", a, r), ("b", b, q)): print(n, round(len(d) / k, 2), [round(rms(d[i:i + k // 10])) for i in range(0, len(d) - k // 10, k // 10)])
else:
    t = 0
    while t < L: print(round(t, 1), *peaks(a[int((sa + t) * r):][:8192], r), " | ", *peaks(b[int((sb + t) * q):][:8192], q)); t += .5
