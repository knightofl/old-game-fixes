#!/usr/bin/env python3
"""소리 기록 두 개를 명령마다 견준다. 사용법: snddiff.py 아케이드TAG PCE_TAG 틱수 명령들"""
import sys, os
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/runtime/log/"
A, B = (open(R + t + ".snd", "rb").read() for t in sys.argv[1:3]); T = int(sys.argv[3]) + 40 - 3; C = sys.argv[4].split()
rec = lambda d, i: d[i * 20:i * 20 + 20]
def audible(r):
    """들리는 것만: 무음인 채널의 주기는 견주지 않는다(슬롯 3은 잡음의 높이이기도 하다)"""
    return tuple((r[2 * i] | r[2 * i + 1] << 8, r[12 + i]) if r[12 + i] < 15 or i == 2 and r[18] < 15 else None for i in range(6)) + (r[18], r[19])
for k, c in enumerate(C):
    a = [audible(rec(A, k * T + i)) for i in range(T) if len(rec(A, k * T + i)) == 20]; b = [audible(rec(B, k * T + i)) for i in range(T) if len(rec(B, k * T + i)) == 20]
    best = min(((sum(x != y for x, y in zip(a[max(0, -s):], b[max(0, s):])), s) for s in range(-3, 4)), key=lambda v: (v[0], abs(v[1])))
    f = next((i for i in range(min(len(a), len(b)) - 4) if a[max(0, -best[1]) + i] != b[max(0, best[1]) + i]), None)
    print(c, "틱", len(a), len(b), "다른 틱", best[0], "어긋남", best[1], "소리 난 틱", sum(any(x is not None for x in r[:6]) for r in a), *(() if f is None else ("첫 차이", f, a[max(0, -best[1]) + f], b[max(0, best[1]) + f])))
