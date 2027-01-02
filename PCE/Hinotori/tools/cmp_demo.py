"""demo.sh가 뜬 틱별 RAM을 비교한다. 사용법: python3 -I cmp_demo.py 폴더"""
import collections, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cases
D = Path(sys.argv[1]); M = (D / 'ticks.bin').read_bytes(); P = (D / 'pce.bin').read_bytes()
S = 0x3200; n = min(len(M) // S, len(P) // 8192)
skip = {p for lo, hi in cases.cfg['ignore'] for a in range(lo, hi + 1) for p in [cases.pce(a) - 0x2000]}
key = {'지역': 0xC480, '스크롤': 0xC302, '스크롤+1': 0xC303, '플레이어 상태': 0xC800, 'x': 0xC809, 'y': 0xC80B, '기록': 0xC10D, '남은 틱': 0xC10E, '난수': 0xC4BF, '난수 카운터': 0xC4C0}
first, tot, demo, kd = {}, collections.Counter(), None, 0
for t in range(n):
    m = M[t * S:(t + 1) * S]; g = bytearray(P[t * 8192:(t + 1) * 8192])
    if m[0x10B] != demo:
        demo = m[0x10B]; print(f'-- 데모 {demo} 틱 {t}~ (PCE 데모 {g[0x30B]})')
    w = cases.to_pce(m, 'player'); cases.fix_mask(m, g, w)
    k = [(q, m[a - 0xC000], g[cases.pce(a) - 0x2000]) for q, a in key.items() if m[a - 0xC000] != g[cases.pce(a) - 0x2000]]
    if k:
        kd += 1
        if kd <= 5: print('핵심 값 다름 틱', t, k)
    for p in range(0x200, 8192):
        if w[p] != g[p] and p not in skip:
            a = cases.back(p + 0x2000)
            if a is None or a in cases.cfg['ignore_seg']['area'] or cases.linked(p, w[p], g[p]): continue
            tot[a] += 1
            if a not in first: first[a] = (t, w[p], g[p])
print(f'비교한 틱 {n}, 핵심 값이 다른 틱 {kd}, 다른 주소 {len(tot)}개')
for a, (t, w, g) in sorted(first.items(), key=lambda q: q[1][0])[:40]:
    print(f'{a:04X} 처음 틱 {t} 원본 {w:02X} PCE {g:02X}, 모두 {tot[a]}틱')
