#!/usr/bin/env python3
"""ca65로 조립하면서 짧은 분기가 닿지 않는 줄을 (반대 분기 + jmp)로 바꾼다. 사용법: python3 -I asm_far.py ca65 파일.s 출력.o 목록.lst 포함폴더"""
import re, subprocess, sys
ca, src, obj, lst, inc = sys.argv[1:]
INV = dict(beq='bne', bne='beq', bcs='bcc', bcc='bcs', bmi='bpl', bpl='bmi', bbs0='bbr0', bbr0='bbs0', bra=None)
INV.update({f'bb{a}{n}': f'bb{b}{n}' for a, b in ('sr', 'rs') for n in range(8)})
# bbr/bbs에서 ca65는 *를 거리 바이트의 주소로 본다: 다음 jmp를 건너뛰려면 *+6이 아니라 *+4
total = 0
while True:
    r = subprocess.run([ca, '-g', '-I', inc, '-o', obj, '-l', lst, src], capture_output=True, text=True)
    if r.returncode == 0:
        break
    bad = [int(m[1]) for m in re.finditer(r'\((\d+)\): Error: Range error', r.stderr)]
    if not bad or len(bad) != r.stderr.count('Error:'):
        sys.exit(r.stderr[:3000])
    lines = open(src, encoding='utf-8').read().split('\n')
    for n in bad:
        body, _, note = lines[n - 1].partition(';')
        op, arg = body.split()
        note = '    ; ' + note.strip() if note else ''
        total += 1
        if op == 'bra':
            lines[n - 1] = f'    jmp {arg}{note}'
        else:
            pre, _, t = arg.rpartition(',')
            lines[n - 1] = f'    {INV[op]} {pre + "," if pre else ""}*+{4 if pre else 5}{note} \\\n    jmp {t}'.replace(' \\\n', '\n')
    open(src, 'w', encoding='utf-8').write('\n'.join(lines))
print(f'긴 분기로 바꾼 곳: {total}')
