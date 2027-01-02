#!/usr/bin/env python3
"""사운드 ROM의 모든 곡 자료를 따라가며 채널마다 쓰는 음색, 주기의 범위, 잡음의 높이를 적는다(PSG 대응을 정할 때 썼다)"""
import os
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); d = open(R + "/rom/n10.6e", "rb").read()
w = lambda a: d[a] | d[a + 1] << 8
def walk(p, sn1):
    key, tim, det, tims, per, noi, n = 0, 0, 0, set(), [], set(), 0; vol = set(); decay = set(); rep = None
    while n < 4000:
        n += 1; c = d[p]; note = c & 31
        if note == 0: p += 1; continue
        if c >= 32:
            tims.add(tim)
            if tim == 0: per.append(w(w((0x5B7 if sn1 else 0x5D1) + key * 2) + (note - 1) * 2) - det)
            else: noi.add({1: 0x18, 3: 1}.get(tim) or d[0x6DF + note - 1])
            p += 1; continue
        if c == 1: v = d[p + 1]; key = key + 4 if v == 32 else key - 4 if v == 33 else v; p += 2
        elif c == 3: tim = d[p + 1]; p += 2
        elif c == 2: p += 2
        elif c in (7, 8): det = c == 7; p += 1
        elif c == 9: break
        elif 0x11 <= c <= 0x18: p += 3
        elif c == 0x19: break
        else: p += 1
    return f"음색 {sorted(tims)} 주기 {min(per, default=0)}-{max(per, default=0)} 잡음 {sorted(noi)} 이벤트 {n}"
for i in range(22):
    c = i + 1 if i < 10 else i + 0x0B
    print(f"효과음 {c:02X}:", *(f"슬롯{s} {walk(w(0x88C + i * 4 + k * 2), s == 6)};" for k, s in ((0, 1), (1, 6))))
for i in range(9): print(f"음악4 {0x21 + i:02X}:", *(f"\n   슬롯{s} {walk(w(0x8E4 + i * 8 + k * 2), s > 3)}" for k, s in enumerate((2, 3, 4, 5))))
for i in range(6): print(f"음악6 {0x2A + i:02X}:", *(f"\n   슬롯{s} {walk(w(0x92C + i * 12 + k * 2), s > 3)}" for k, s in enumerate(range(1, 7))))
