#!/usr/bin/env python3
"""같은 틱의 원본 시간과 변환 코드 cycle을 견주고 틱 전체를 추정한다. 사용법: python3 -I speed.py cycles.csv 캡처폴더..."""
import collections, csv, pathlib, sys
T = 3.579545
us, tick = {}, collections.defaultdict(dict)
for d in sys.argv[2:]:
    for r in csv.DictReader(open(pathlib.Path(d) / 'times.csv')):
        k = (pathlib.Path(d).name, int(r['tick']))
        tick[k][r['seg']] = (float(r['us']), r['isr'] == '1')
rat = collections.defaultdict(list); sz = collections.Counter(); sp = collections.Counter()
for seg, c, nm in csv.reader(open(sys.argv[1])):
    p = pathlib.Path(nm); k = (p.parent.name, int(p.name[:5]))
    t = tick.get(k, {}).get(seg)
    if t and not t[1]:
        rat[seg].append(int(c) / (t[0] * T)); sz[seg] += t[0] * T; sp[seg] += int(c)
for s, v in rat.items():
    v.sort(); print(f'{s:8} 표본 {len(v):5}  PCE cycle / Z80 cycle: 합계 기준 {sp[s]/sz[s]:.3f}  최대 {v[-1]:.3f}')
R = sum(sp.values()) / sum(sz.values()); W = max(v[-1] for v in rat.values())
print(f'전체 비율 {R:.3f}, 가장 나쁜 표본 {W:.3f}')
SEG = ['scroll', 'spawn', 'enemyA', 'eshot', 'player', 'weapon', 'sprites', 'enemyB', 'collide', 'items']
tot = []
for k, d in tick.items():
    if all(s in d for s in SEG):
        tot.append((sum(d[s][0] for s in SEG), sum(d[s][1] for s in SEG), k))
tot.sort(reverse=True)
for n in (0, len(tot) // 1000, len(tot) // 100, len(tot) // 2):
    t = tot[n]; z = t[0] * T
    print(f'로직 구간 합 (인터럽트 {t[1]}번 포함) 상위 {n + 1}번째/{len(tot)}: {t[0]:7.0f}us = Z80 {z:6.0f} → PCE 약 {z * R:6.0f} (나쁜 비율로 {z * W:6.0f})  {t[2]}')
