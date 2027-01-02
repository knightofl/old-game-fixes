#!/usr/bin/env python3
"""PC 엔진 주소(뱅크:논리 주소, 예 5:84F3)가 어느 줄인지 보인다. 사용법: pcwhere.py 뱅크:주소 .."""
import os, re, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + "/pce/"
lab = [(int(a, 16), n) for a, n in re.findall(r"al (\w+) \.(\S+)", open(P + "build/mikie.lbl").read())]
seg = {}; cur = None
for l in open(P + "gen/game.inc"):
    m = re.match(r'\s+\.segment "(CODE(\d))"', l)
    if m: cur = 2 + 2 * int(m[2]); continue
    m = re.match(r"(\w+):", l)
    if m and cur is not None: seg[m[1]] = cur
for q in sys.argv[1:]:
    b, a = (int(x, 16) for x in q.split(":")); b = b - (1 if 0xA000 <= a < 0xC000 else 0)
    c = [(x, n) for x, n in lab if x <= a and (a >= 0xC000 or seg.get(n) == b or n not in seg and b >= 12)]
    print(q, sorted(c)[-1] if c else None)
