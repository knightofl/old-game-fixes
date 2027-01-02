#!/usr/bin/env python3
"""원본 RAM 스냅숏을 PCE 배치로 바꿔 시험 ROM에서 돌리고 비교한다.
사용법: python3 -I cases.py 작업폴더 캡처폴더..."""
import collections, os, struct, subprocess, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
CMD = {'player': 0, 'weapon': 1, 'sprites': 2, 'collide': 3, 'spawn': 4, 'enemyA': 5, 'eshot': 6, 'enemyB': 7, 'items': 8, 'area': 9}
cfg = {}
exec((ROOT / 'tools/phase2_cfg.py').read_text(encoding='utf-8'), cfg)
MAP = [r for r in cfg['rammap'] if r[0] != 0xEAFF]
PAGES = cfg['page_values']      # RAM에 저장되는 RAM 주소의 상위 바이트

def to_pce(m, seg):
    img = bytearray(8192)
    for lo, hi, dst in MAP:
        if lo == 0xE680:
            for k in range(32):
                img[dst - 0x2000 + k] = m[0xE400 + 16 * k + cfg['color_line'](k) - 0xC000]
        else:
            img[dst - 0x2000:dst - 0x2000 + hi - lo + 1] = m[lo - 0xC000:hi + 1 - 0xC000]
    for a in PAGES.get(seg, cfg['page_default']):             # 상위 바이트 자리
        v = m[a - 0xC000] << 8
        for lo, hi, dst in MAP:
            if lo <= v <= hi:
                img[pce(a) - 0x2000] = (dst + v - lo) >> 8
    for a in obj_pages(m):
        img[pce(a) - 0x2000] = page(m[a - 0xC000])
    for a in cfg['rom_words']:
        v = SPAWN.get(m[a - 0xC000] | m[a - 0xBFFF] << 8)
        if v:
            img[pce(a) - 0x2000:pce(a) - 0x1FFE] = struct.pack('<H', v)
    if len(m) > 0x3200:            # 난수 재생 자료: $3EC4 rnd 바이트, $3EE4 R 레지스터, $3EF4 카운터 + 1, $3EF6 차례
        img[0x1EC4:0x1EF4] = m[0x3200:0x3230]
        img[0x1EF4:0x1EF7] = struct.pack('<HB', ((m[0x4C0] | m[0x4C1] << 8) + 1) & 0xFFFF, 0)
    assert len(img) == 8192
    return img

def fix_mask(m, got, want):
    """원본은 가릴 줄의 색을 0으로 지우고, 변환 쪽은 3EA0h에 줄 수를 적는다. 뜻이 같으면 색 바이트를 맞춰 준다."""
    for k in range(32):
        c = m[0x2400 + 16 * k:0x2410 + 16 * k]
        v = got[0x1EA0 + k]
        if v and any(c):
            n = v & 0x7F
            blank = range(n) if v & 0x80 else range(16 - n, 16)
            if [j for j in range(16) if not c[j]] == list(blank):
                want[0x1E80 + k] = got[0x1E80 + k]
        elif v and not any(c):
            want[0x1E80 + k] = got[0x1E80 + k]

def spawn_map():
    import re
    if not (ROOT / 'build/test.lbl').exists():
        return {}
    pce_ = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(ROOT / 'build/test.lbl')}
    r = {}
    for l in open(Path(cfg['src']) / 'bank09.asm', encoding='utf-8'):
        m = re.match(r'; ---- (spawn_b_area\d\d) +([0-9A-F]{4})h', l)
        if m and 'd_' + m[1] in pce_:
            r[int(m[2], 16)] = pce_['d_' + m[1]]
    return r
SPAWN = spawn_map()

def obj_pages(m):
    """다른 객체의 주소가 들어 있는 칸(상위 바이트 자리): 뱀형 적 0Ah 0Bh의 링크와 그 작업 변수."""
    r = [0xD418, 0xD419]
    for o in range(0xD700, 0xDC00, 0x80):
        if m[o - 0xC000] in (0x0A, 0x0B):
            r += [o + 0x18, o + 0x1B]
        if m[o - 0xC000] == 0x0A:
            r += [o + x for x in range(0x51, 0x59, 2)]
    return [a for a in r if 0xD7 <= m[a - 0xC000] <= 0xDB]

def page(v):
    lo, hi, dst = next(r for r in MAP if r[0] <= v << 8 <= r[1])
    return (dst + (v << 8) - lo) >> 8

LINK = {0x18, 0x1B} | set(range(0x51, 0x59, 2))
def linked(p, w, g):          # 객체가 바뀐 뒤 남은 옛 주소
    a = back(p + 0x2000)
    return 0xD7 <= w <= 0xDB and g == page(w) and (a in (0xD418, 0xD419) or 0xD700 <= a < 0xDC00 and a & 0x7F in LINK)

def pce(a):
    return next(dst + a - lo for lo, hi, dst in MAP if lo <= a <= hi)

def back(p):
    for lo, hi, dst in MAP:
        if dst <= p <= dst + hi - lo:
            return lo + p - dst
    return None

def main():
    work = Path(sys.argv[1]); work.mkdir(parents=True, exist_ok=True)
    cases = []
    for d in sys.argv[2:]:
        for f in sorted(Path(d).glob('*_in.bin')):
            seg = f.name.split('_')[1]
            o = f.with_name(f.name.replace('_in', '_out'))
            if o.exists():
                cases.append((seg, f, o))
    with open(work / 'cases.bin', 'wb') as w:
        for seg, i, o in cases:
            w.write(bytes([CMD[seg]]) + to_pce(i.read_bytes(), seg))
    mh = ROOT / 'build/mesen_home'
    (mh / 'MesenCE').mkdir(parents=True, exist_ok=True)
    if not (mh / 'MesenCE/settings.json').exists():
        (mh / 'MesenCE/settings.json').write_text('{}')
    env = dict(os.environ, CASES=str((work / 'cases.bin').resolve()), RESULT=str((work / 'result.bin').resolve()),
               LBL=str(ROOT / 'build/test.lbl'), HOME=str(mh), XDG_CONFIG_HOME=str(mh))
    mesen = os.environ.get('MESEN_BIN', os.path.expanduser('~/apps/mesen/Mesen'))
    (work / 'result.bin').write_bytes(b'')
    (work / 'result.bin.snd').write_bytes(b'')
    first, hung = 0, set()
    while first < len(cases):          # 멈춘 사례는 건너뛰고 다음부터 다시 돌린다
        env['FIRST'] = str(first)
        r = subprocess.run([mesen, '--testrunner', str(ROOT / 'tools/run_cases.lua'), str(ROOT / 'build/test.pce'), '--timeout=500',
                            '--pcEngine.ramPowerOnState=AllZeros', '--debug.scriptWindow.allowIoOsAccess=true',
                            '--debug.scriptWindow.scriptTimeout=60'], env=env, capture_output=True, text=True)
        got = (work / 'result.bin').stat().st_size // 8196
        m = [l for l in (r.stdout + r.stderr).splitlines() if 'stuck' in l]
        if not m and got < len(cases) or len(hung) > 12:
            print('Mesen', r.returncode, got, (r.stdout + r.stderr)[-300:]); break
        if m:
            print(m[0], cases[got][1]); hung.add(got)
            with open(work / 'result.bin', 'ab') as w:
                w.write(bytes(8196))
        first = got + bool(m)
    snd = [bytes.fromhex(l.strip()) for l in open(work / 'result.bin.snd')] if (work / 'result.bin.snd').exists() else []
    res = (work / 'result.bin').read_bytes()
    n = len(res) // 8196
    bad, cyc = collections.defaultdict(list), collections.defaultdict(list)
    okc = collections.Counter()
    cov = work / 'result.bin.cov'
    if os.environ.get('COVER'):
        # 세그먼트의 ROM 위치. zregs.o의 ZCODE가 앞에 놓인다
        base = next(int(l.split()[1], 16) for l in open(ROOT / 'build/test.lbl') if l.split()[2] == '.z_add_hl_a') - 0x2000
        SEG = {'ZCODE': base, 'OV_BOSS': 0xA000, 'OV_ENEMY': 0xC000, 'OV_SYS': 0xE000}
        pcs = {int(x, 16) for x in cov.read_text().split()}
        import re
        cur, hit, tot, miss = None, collections.Counter(), collections.Counter(), []
        for ln in open(ROOT / 'build/z80code.lst', encoding='utf-8', errors='replace'):
            g = re.search(r'\.segment "(\w+)"', ln)
            if g:
                base = SEG.get(g[1])
            if base is None:
                continue
            m = re.match(r'([0-9A-F]{6})r \d+  (.. .*?)  +(\S.*)', ln)
            lab = re.match(r'[0-9A-F]{6}r \d+ +(z_\w+):', ln)
            if lab and not re.match(r'z_(L_|i\d_)', lab[1]):
                cur = lab[1].removesuffix('_x')
            if m and cur and ln[11:13].strip() and '.byte' not in ln and '.word' not in ln and '.addr' not in ln:
                tot[cur] += 1; hit[cur] += (int(m[1], 16) + base) in pcs
        print(f'명령 실행 비율 {sum(hit.values())}/{sum(tot.values())}, 루틴 {sum(1 for c in tot if hit[c])}/{len(tot)}')
        print('실행 안 됨:', ' '.join(c[2:] for c in tot if not hit[c]))
        print('일부만 실행:', ' '.join(f'{c[2:]}({hit[c]}/{tot[c]})' for c in tot if 0 < hit[c] < tot[c] * .8))
    skip = {p for lo, hi in cfg['ignore'] for p in (pce(a) - 0x2000 for a in range(lo, hi + 1))}
    sndc, sndn, sbad = collections.Counter(), collections.defaultdict(set), []
    for k in range(n):
        seg, i, o = cases[k]
        rec = res[k * 8196:(k + 1) * 8196]
        cyc[seg].append((struct.unpack('<I', rec[:4])[0], str(i)))
        want, got = to_pce(o.read_bytes(), seg), bytearray(rec[4:])
        fix_mask(o.read_bytes(), got, want)
        dif = [p for p in range(0x200, 8192) if want[p] != got[p] and p not in skip and back(p + 0x2000)
               and back(p + 0x2000) not in cfg['ignore_seg'].get(seg, ())
               and not linked(p, want[p], got[p])]
        ib = i.read_bytes()
        if len(ib) >= 0x3240 and k < len(snd) and o.read_bytes()[0x130] == ib[0x130]:      # 도중에 인터럽트가 돌지 않은 것만
            sw = ib[0x3231:0x3231 + min(ib[0x3230], 15)]
            sndc[seg, sw == snd[k][:15]] += 1; sndn[seg].update(sw)
            if sw != snd[k][:15]:
                sbad.append((str(i)[-24:], sw.hex(' '), snd[k].hex(' ')))
        okc[seg, not dif] += 1
        if dif:
            bad[seg].append((str(i)[-24:], [(f'{back(p + 0x2000):04X}', f'{want[p]:02X}', f'{got[p]:02X}') for p in dif]))
    with open(work / 'cycles.csv', 'w') as w:
        for seg in cyc:
            for c, nm in cyc[seg]:
                w.write(f'{seg},{c},{nm}\n')
    print(f'사례 {n}/{len(cases)}')
    if sndc:
        a = set().union(*sndn.values())
        print('사운드 요청:', '일치', sum(v for (x, y), v in sndc.items() if y), '불일치', len(sbad), ' 나온 번호', len(a), ' '.join(f'{x:02X}' for x in sorted(a)))
        for x in sbad[:6]:
            print('   ', *x)
    for seg in CMD:
        c = sorted(cyc[seg])
        if c:
            print(f"{seg:8} 일치 {okc[seg, True]:5} 불일치 {okc[seg, False]:4}  cycle 평균 {sum(x[0] for x in c) // len(c):6} 최대 {c[-1]}")
        for name, dif in bad[seg][:int(os.environ.get('SHOW', 3))]:
            print('   ', name, len(dif), ' '.join(f'{a}:{w}>{g}' for a, w, g in dif[:9]))
        cnt = collections.Counter(a for _, dif in bad[seg] for a, _, _ in dif)
        if cnt:
            print('    자주 다른 주소', cnt.most_common(8))

if __name__ == '__main__':
    main()
