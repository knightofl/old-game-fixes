#!/usr/bin/env python3
"""빌드 결과에 원본 소스의 한글 주석을 합쳐 disassembly-source/를 만든다.
사용법: python3 -I make_disasm.py 일본어판_build 한글판_build 원본_banks폴더 출력폴더   (보통은 make_disasm.sh로 부른다)"""
import difflib, importlib.util, os, re, sys, unicodedata
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
JA, KR, BANKS, OUT = map(Path, sys.argv[1:5])
SRC = HERE.parent / 'src'
ns = {'__file__': str(HERE / 'disasm_notes.py')}
exec(compile((HERE / 'disasm_notes.py').read_text(encoding='utf-8'), 'disasm_notes.py', 'exec'), ns)
NOTES, TITLES, SPLIT, DOC = ns['NOTES'], ns['TITLES'], ns['SPLIT'], ns['DOC']

def cfg(name):
    sys_argv, sys.argv = sys.argv, ['x', str(HERE / name)]
    sys.argv[0] = str(HERE / 'z80to6280.py')
    g = {}
    exec(compile((HERE / name).read_text(encoding='utf-8'), name, 'exec'), g)
    sys.argv = sys_argv
    return g
width = lambda s: sum(2 if unicodedata.east_asian_width(c) in 'WF' else 1 for c in s)
pad = lambda s, n: s + ' ' * max(1, n - width(s))

# ---------------------------------------------------------------- 원본 소스의 주석
class Orig:
    """주소마다 {명령, 줄 끝 주석, 앞에 놓인 설명 묶음}"""
    def __init__(s, b):
        s.code, s.tail, s.head, s.label = {}, {}, {}, {}
        block, labels = [], []
        seen = False
        if b == 99: return              # 원본에 없는 자료
        for l in (BANKS / f'bank{b:02d}.asm').read_text(encoding='utf-8').split('\n'):
            if l.startswith(';'):
                if not l.startswith('; ===') and seen:
                    block.append(l)
                continue
            if re.match(r'\s+org\b', l):
                seen = True; block = []; continue
            if not l.strip():
                if block and block[-1] != '':
                    block.append('')
                continue
            m = re.match(r'(\w+):\s*(?:;.*)?$', l)
            if m:
                labels.append(m[1]); continue
            code, _, c = l.partition(';')
            if '"' in code and code.count('"') % 2:      # 따옴표 안의 ;
                q = re.match(r'((?:[^";]|"[^"]*")*);(.*)', l); code, c = (q[1], q[2]) if q else (code, c)
            m = re.match(r'\s*([0-9A-F]{4})\b(?:-[0-9A-F]{4})?\s*(.*)', c)
            if not m or not seen:
                continue
            a = int(m[1], 16)
            if a not in s.code:
                s.code[a] = re.sub(r'\s+', ' ', re.sub(r'^\w+:\s*', '', code)).strip()
                s.tail[a] = m[2].strip()
                while block and block[-1] == '': block.pop()
                s.head[a] = block; s.label[a] = labels
            block, labels = [], []
_o = {}
def orig(b):
    if b not in _o: _o[b] = Orig(b)
    return _o[b]

# ---------------------------------------------------------------- RAM 이름
ram = {}            # 원본 이름 → (원본 주소, 설명)
ram_lines = []
for l in (BANKS / 'ram.inc').read_text(encoding='utf-8').split('\n'):
    m = re.match(r'(\w+):\s+equ\s+([0-9A-F]+)h\s*(?:;\s*(.*))?$', l)
    if m:
        ram[m[1]] = (int(m[2], 16), m[3] or ''); ram_lines.append(m[1])
    elif l.startswith('; ----'):
        ram_lines.append(l)

class Ram:
    def __init__(s, rammap):
        s.map = rammap; s.addr = {}; s.by = {}
        for n, (a, _) in ram.items():
            p = s.pce(a)
            if p is not None:
                s.addr[n] = p; s.by.setdefault(p, n)
    def pce(s, a):
        for lo, hi, p in s.map:
            if lo <= a <= hi: return p + a - lo
    def name(s, num, instr):
        cand = [n for n in re.findall(r'[A-Za-z_]\w*', instr) if n in s.addr]
        for n in cand:
            k = num - s.addr[n]
            if 0 <= k < 0x100: return n + (f'+{k}' if k else '')
        return None
    def literal(s, num, instr):
        for h in re.findall(r'\b0?([0-9A-Fa-f]{4})h', instr):
            if s.pce(int(h, 16)) == num: return s.by.get(num)
        return None
    def sub(s, code, instr):
        """코드 한 줄의 RAM 주소를 이름으로. 값은 그대로다."""
        if code.lstrip().startswith('.byte'): return code
        def f(m):
            num = int(m[2], 16)
            r = s.name(num, instr)
            if not r and (m[1] or code.lstrip().startswith('.')):
                r = s.literal(num, instr)
            elif not r and 0x2200 <= num < 0x4000:
                r = s.by.get(num) or next((f'{s.by[num - k]}+{k}' for k in range(1, 32) if num - k in s.by), None)
            return m[0] if not r else (m[1] or '') + (f'({r})' if '+' in r and m[1] else r)
        c = re.sub(r'(#[<>]?)?(?<![\w$])\$([0-9A-F]{4})\b', f, code.replace('#<($', '#<$').replace('#>($', '#>$').rstrip(')') if re.search(r'#[<>]\(\$[0-9A-F]+\)$', code) else code)
        return c
    def inc(s, title):
        o = [f'; {title}', '; 이름과 설명은 MSX2 원본의 변수표(ram.inc)를 따르고, 값은 PC 엔진에서의 CPU 주소($2000~$3FFF)다.',
             '; 오른쪽의 "원본 xxxx"는 같은 변수의 MSX 주소. 이 이식판이 자리를 주지 않은 변수는 뺐다.']
        for l in ram_lines:
            if l.startswith(';'):
                while o and o[-1].startswith('; ----'): o.pop()
                if o[-1]: o.append('')
                o.append(l)
            elif l in s.addr:
                o.append(pad(f'{l} = ${s.addr[l]:04X}', 40) + f'; 원본 {ram[l][0]:04X}  {ram[l][1]}'.rstrip())
        if o[-1].startswith('; ----'): o.pop()
        return o

# ---------------------------------------------------------------- 변환된 코드
AUTO = re.compile(r'^([rmnj])(\d+)([a-z]?)$')
def clean_labels(lines):
    """자동으로 붙은 일련번호 라벨을 원본 주소로 바꾼다 (r123 → r2_8600)."""
    ren, used, cur = {}, set(), '0_0000'
    for l in lines:
        m = re.match(r'; (\d+):([0-9A-F]{4,5}) ', l)
        if m: cur = f'{m[1]}_{m[2]}'; continue
        m = re.match(r'^(\w+):', l)
        if not m: continue
        a = AUTO.match(m[1])
        if a:
            k = 1
            new = f'{a[1]}{cur}{a[3]}'
            while new in used: k += 1; new = f'{a[1]}{cur}{a[3]}_{k}'
        else:
            a = re.match(r'^(z_i\d+_[0-9A-F]+)_\d+(_x)?$', m[1])
            if not a: continue
            new = a[1] + (a[2] or '')
        assert new not in used, new
        used.add(new); ren[m[1]] = new
    return [l if l.startswith(';') else re.sub(r'(?<![\w$])[A-Za-z_]\w*', lambda m: ren.get(m[0], m[0]), l) for l in lines]

def annotate(path, c, R):
    patches = c['patches']
    L = clean_labels((path).read_text(encoding='utf-8').split('\n'))
    i0 = next(i for i, l in enumerate(L) if l.startswith('.segment'))
    out, pend, shown = [], [], {}       # shown[주소] = 사본(_x)에서만 보였는가
    instr, tail, note = '', '', ''
    cur = None
    def header(b, a, labs):
        o = orig(b); h = [x for x in o.head.get(a, [])]
        names = ' '.join(labs)
        isx = names.endswith('_x')
        if (b, a) in shown and (isx or not shown[b, a]):
            r = []
            if labs: r = ['', f'; {names} = 원본 {b}:{a:04X}' + (' (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)' if names.endswith('_x') else '')]
            return r
        shown[b, a] = isx
        h = [re.sub(r'\s+\(파일 0?([0-9A-F]+)h(.*?)\)', r'  (원본 파일 \1h\2)', re.sub(r'^; ---- (\w+)\s+([0-9A-F]{4})h', rf'; ---- \1   원본 {b}:\2', x)) for x in h]
        if labs or h:
            h = [''] + h if h else (['', f'; {names} = 원본 {b}:{a:04X}'] if labs and not names.startswith('z_L_') and not re.match(r'z_b\d+_L_', names) else [])
        return h
    dataaddr = None
    extra_notes = dict(ns['EXTRA'])
    if os.environ['PCE_LANG'] == 'kr': extra_notes.update(korean_notes())
    def put(code):
        """코드 한 줄. 원본 명령의 첫 줄에만 주석을 붙인다"""
        nonlocal instr, tail, note
        t = note
        if t:
            out.append(pad(code, 36) + '; ' + t); note = ''
        else: out.append(code)
    def flush_note():
        nonlocal note
        if note: out.append(pad('', 36) + '; ' + note); note = ''
    for l in L[i0:]:
        if not l: continue
        m = re.match(r'; (\d+):([0-9A-F]{4,5}) (.*)', l)
        if m:
            flush_note()
            b, a, ins = int(m[1]), int(m[2], 16), re.sub(r'\s+', ' ', m[3]).strip()
            o = orig(b)
            if (b, a) != cur:
                out += header(b, a, pend)
                if a in patches and patches[a][0] == b:
                    n = NOTES.get((b, a))
                    if n is None: missing.add((b, a)); n = ''
                    end = patches[a][1]
                    old = [o.code[x] for x in sorted(o.code) if a <= x < end]
                    out.append(f'; [이식] {n}')
                    if old: out.append(f';        원본 {b}:{a:04X}~{end - 1:04X}: ' + ' / '.join(old[:6]) + (f' … 모두 {len(old)}개' if len(old) > 6 else ''))
                instr_tail = '' if a in patches and patches[a][0] == b else o.tail.get(a, '')
            else:
                instr_tail = ''
            out += [p + ':' for p in pend]; pend = []
            cur = (b, a); instr = ins; dataaddr = None
            s = f'{b}:{a:04X} {ins}'
            note = pad(s, 42) + instr_tail if instr_tail else s
            continue
        m = re.match(r'^m_(\d+)_([0-9A-F]+):$', l)
        if m:
            flush_note()
            b, a = int(m[1]), int(m[2], 16)
            if b != 99 and ((b, a) not in shown or pend): out += header(b, a, [p for p in pend])
            for p in pend:
                if p in extra_notes: out += ([''] if b == 99 else []) + ['; ' + extra_notes[p]]
            out += [p + ':' for p in pend]; pend = []
            cur = None; dataaddr = [b, a]; continue
        m = re.match(r'^(\w+):(.*)$', l)
        if m and not AUTOADDR.match(m[1]) and not m[2].strip():
            flush_note()
            t = re.match(r'^t_(\d+)_([0-9A-F]+)(_x)?$', m[1])
            if t:
                b, a = int(t[1]), int(t[2], 16)
                o = orig(b); who = next((o.label[x][-1] for x in sorted(o.label, reverse=True) if x <= a and o.label[x] and not o.label[x][-1].startswith('L_')), '')
                out += ['', f'; 분기표: {who} 안의 {b}:{a:04X}에서 쓴다.', l]
                dataaddr = [b, a + 3]; cur = None; continue
            if os.environ['PCE_LANG'] == 'kr' and m[1].startswith('d_dictionary_text_'): continue      # 한글판은 KRW 낱말을 쓴다
            pend.append(m[1]); continue
        if l.startswith('.segment'):
            flush_note(); out.append(''); out.append(l); cur = None; dataaddr = None; continue
        if pend:
            out += [''] + ['; ' + extra_notes[p] for p in pend if p in extra_notes] + [p + ':' for p in pend]; pend = []
            dataaddr = None
        m = re.match(r'\s*\.(byte|word|addr)\s+(.*)', l)
        if m and dataaddr:
            b, a = dataaddr; o = orig(b)
            body = m[2].split(';')[0].strip()
            n = len(body.split(',')) * (1 if m[1] == 'byte' else 2)
            t = ''
            if a in patches and patches[a][0] == b:
                if (b, a) not in NOTES and os.environ['PCE_LANG'] == 'ja': missing.add((b, a))
                t = f'{b}:{a:04X}  [이식] ' + NOTES.get((b, a), '한글판의 글'); code = R.sub(l.rstrip(), o.code.get(a, ''))
            elif a in o.code:
                t = f'{b}:{a:04X}' + ('  ' + o.tail[a] if o.tail[a] else '')
                code = R.sub(l.rstrip(), o.code[a])
            else:
                code = R.sub(l.rstrip(), '')
            if n > 16 and m[1] == 'byte':
                v = body.split(',')
                code, *more = ['    .byte ' + ','.join(v[q:q + 16]) for q in range(0, n, 16)]
            else: more = []
            out.append(pad(code, 52) + '; ' + t if t and ';' not in l else code); out += more
            dataaddr = [b, a + n]; continue
        if re.match(r'^\w+:', l): flush_note(); out.append(l); continue
        put(R.sub(l.rstrip(), instr))
    flush_note()
    return [x for x in L[:i0] if not x.startswith(';') and x], out
AUTOADDR = re.compile(r'^[rmnj]\d+_[0-9A-F]+[a-z]?(_\d+)?$')
missing = set()

def korean_notes():
    """한글판의 메시지·낱말·엔딩 글을 읽을 수 있는 글로"""
    sp = importlib.util.spec_from_file_location('korean', HERE / 'korean.py'); k = importlib.util.module_from_spec(sp); sp.loader.exec_module(k)
    small, wd = k.compress(k.messages)
    def text(v, page):
        o, i = '', 0
        while i < len(v):
            c = v[i]; i += 1
            if c == 0xFF: break
            if c in (0xFD, 0xFE): o += ' '; i += 2
            elif 0x60 <= c < 0x60 + len(page.chars): o += page.chars[c - 0x60]
            else: o += chr(c) if 0x21 <= c < 0x5B else ' '
        return re.sub(r'\s+', ' ', o).strip()
    pic = {v: c for c, v in k.kb.PICTURE.items()}
    def msg(v):                        # 메시지: 글자 = 바이트 + 30h, 80h~ = 그림 글자, 7Fh = 줄 바꿈
        o = ''
        for c in v:
            if c == 0xFF: break
            o += ' / ' if c == 0x7F else '[' + pic.get(c - 0x80, '?') + ']' if c >= 0x80 else ' ' if c == 0x2B else text([c + 0x30], k.PAGES[3])
        return re.sub(r' +', ' ', o).strip(' /')
    n = {f'd_KRW{i}': f'한글판 낱말 {i} (코드 {0xC0 + i:02X}h): "{msg(k.expand(w, wd))}"' for i, w in enumerate(wd)}
    n.update({f'd_message_text_{i:02d}': '한글판: ' + msg(v) for i, v in k.messages.items()})
    for a, v, pg in zip(('A9D1', 'AA26', 'AA7A', 'AAB1'), k.endings, (9, 9, 9, 10)): n['d_text_b06_' + a] = '한글판: ' + text(v[2:], k.PAGES[pg])
    return n

def merge(ja, kr):
    """두 판이 다른 곳만 .ifdef KOREAN으로 묶는다"""
    sm = difflib.SequenceMatcher(None, ja, kr, autojunk=False)
    o, n = [], 0
    for op, i1, i2, j1, j2 in sm.get_opcodes():
        if op == 'equal': o += ja[i1:i2]; continue
        n += 1
        code = lambda x: [y for y in x if y.strip() and not y.startswith(';')]
        if not code(ja[i1:i2]) and not code(kr[j1:j2]):
            o += kr[j1:j2] or ja[i1:i2]; continue
        o.append('.ifdef KOREAN                       ; 한글판'); o += kr[j1:j2]
        if i2 > i1: o.append('.else                               ; 일본어판'); o += ja[i1:i2]
        o.append('.endif')
    print('두 판이 다른 곳', n)
    return o

def write(p, lines):
    p = OUT / p; p.parent.mkdir(parents=True, exist_ok=True)
    o = []
    for l in lines:
        l = l.rstrip()
        if l == '' and (not o or o[-1] == ''): continue
        o.append(l)
    p.write_text('\n'.join(o).rstrip('\n') + '\n', encoding='utf-8')
    return len(o)
BAR = '; ' + '=' * 93
def head(title, *more): return [BAR, f'; {title}'] + [f'; {m}' for m in more] + [BAR, '']

def split(lines, unit, hdr, ramfile):
    """세그먼트와 SPLIT의 라벨에서 파일을 나눈다. 모두 한 번에 조립되므로 라벨은 서로 보인다"""
    names, files, cur, seg = [], {}, None, None
    starts = {lab: f for lab, f in SPLIT[unit]}
    i = 0
    hit = set()
    while i < len(lines):
        l = lines[i]
        if l.startswith('.segment'):
            seg = l; f = starts.get(l.split('"')[1] + ('' if (l, 1) not in hit else '2')); hit.add((l, 1))
            if f and f != cur: cur = f; names.append(f); files[f] = []
            files[cur].append(l); i += 1; continue
        m = re.match(r'^(\w+):$', l)
        if m and m[1] in starts and starts[m[1]] != cur:
            new = starts[m[1]]; hit.add(m[1])
            back = []                      # 설명 묶음도 함께 옮긴다
            while files[cur] and (files[cur][-1].startswith(';') or files[cur][-1] == '' or (re.match(r'^[a-z]_\w+:$', files[cur][-1]) )): back.insert(0, files[cur].pop())
            cur = new; names.append(cur); files[cur] = [seg] + back
        if cur: files[cur].append(l)
        i += 1
    for s in starts: assert s in hit or not s.startswith('z_'), s
    top = head(f'{TITLES[unit][0]}', *TITLES[unit][1:]) + ['.setcpu "huc6280"', '.include "zregs.inc"', f'.include "{ramfile}"', ''] + hdr + ['']
    top += [pad(f'.include "{unit}/{f}.s"', 44) + '; ' + TITLES[f'{unit}/{f}'][0] for f in names]
    write(f'{unit}/main.s', top)
    for f in names:
        n = write(f'{unit}/{f}.s', head(*TITLES[f'{unit}/{f}'], f'{unit}/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.') + files[f])
        print(f'  {unit}/{f}.s {n}줄')
    return files

# ---------------------------------------------------------------- 직접 쓴 코드
def handwritten():
    """build/play.s(먼 분기까지 끝난 것)를 src의 파일들로 되돌리고 시험용 코드를 뺀다"""
    src = []
    for l in (SRC / 'play.s').read_text(encoding='utf-8').split('\n'):
        m = re.match(r'^\.include "(sound|screen)\.s"', l)
        if m:
            src.append(('play', l)); src += [(m[1], x) for x in (SRC / f'{m[1]}.s').read_text(encoding='utf-8').rstrip('\n').split('\n')]
        else: src.append(('play', l))
    built = (JA / 'play.s').read_text(encoding='utf-8').split('\n')
    res, j = {'play': [], 'sound': [], 'screen': []}, 0
    for f, l in src:
        if re.match(r'^\.include "(sound|screen)\.s"', l): res[f].append(l); continue
        fix = l
        for x in ('data.bin', 'data.inc', 'screens.inc', 'screens.bin'): fix = fix.replace(x, 'play/' + x)
        if built[j] == fix: res[f].append(l); j += 1; continue
        n = 1 if l.split()[0] == 'bra' else 2
        res[f] += built[j:j + n]; j += n
        assert n == 1 or '*+' in built[j - 2], (l, built[j - 2])
    assert j == len(built), (j, len(built))
    for f, ls in res.items():
        o, st = [], []
        for l in ls:
            w = l.split()
            if w and w[0] in ('.ifdef', '.ifndef', '.if'):
                st.append(None if w[1] != 'TEST' else w[0] == '.ifndef')
                if st[-1] is None and all(x is not False for x in st): o.append(l)
                continue
            if w and w[0] == '.else' and st[-1] is not None: st[-1] = not st[-1]; continue
            if w and w[0] == '.endif':
                v = st.pop()
                if v is None and all(x is not False for x in st): o.append(l)
                continue
            if any(x is False for x in st): continue
            o.append(l)
        res[f] = o
    p = res['play']
    p = [l for l in p if not re.match(r'^; TEST를', l) and not re.match(r'\s*\.incbin "(data|screens)\.bin"', l) and l not in ('.segment "BANKS"', '.include "screens.inc"')]
    p = [l.replace('"data.inc"', '"data.inc"') for l in p]
    for f in ('play', 'sound', 'screen'): write(f'kernel/{f}.s', p if f == 'play' else res[f])
    write('kernel/zregs.s', (SRC / 'zregs.s').read_text(encoding='utf-8').split('\n'))
    write('include/zregs.inc', (SRC / 'zregs.inc').read_text(encoding='utf-8').split('\n'))
    inc = (JA / 'play/data.inc').read_text().split('\n')
    o = head('자료 뱅크의 번호와 그림 배치에서 나온 작은 표', '표는 매크로로 적어 두고 kernel/play.s가 알맞은 자리에 편다.')
    for l in inc:
        k = l.split(' ')[1] if l.startswith('.macro') else l.split(' ')[0]
        if k in DOC['inc']:
            t = DOC['inc'][k]
            if l.startswith('.macro'): o += ['', '; ' + t, l]
            else: o.append(pad(l, 24) + '; ' + t)
        else: o.append(l)
    for l in (JA / 'play/screens.inc').read_text().split('\n'):
        if l: o.append(pad(l, 24) + '; ' + DOC['inc'][l.split(' ')[0]])
    write('include/data.inc', o)

# ---------------------------------------------------------------- 자료 뱅크
def rows(b, n=32, per=None, base=None):
    o = []
    for k in range(0, len(b), n):
        l = '    .byte ' + ','.join(f'${x:02X}' for x in b[k:k + n])
        o.append(l + (f'  ; {per(k // n)}' if per else ''))
    return o
def words(b, n=16, per=None):
    o = []
    for k in range(0, len(b), 2 * n):
        o.append('    .word ' + ','.join(str(b[i] | b[i + 1] << 8) for i in range(k, min(k + 2 * n, len(b)), 2)) + (f'  ; {per(k // 2 // n)}' if per else ''))
    return o
def fill(b):
    assert set(b) <= {0xFF}, 'fill'
    return [f'    .res {len(b)},$FF' + ' ' * 20 + '; 뱅크 끝까지 빈칸'] if b else []

def sound_bank(b, img, org, top):
    """원본 뱅크 14·15. 이식판의 드라이버는 자료만 읽지만 원본과 같은 주소에 통째로 둔다"""
    o = orig(b); labs = {}
    for bb in (14, 15):
        for a, ls in orig(bb).label.items():
            for n in ls: labs[n] = a
    out = top[:]
    ad = [a for a in sorted(o.code)] ; end = org + 0x2000
    mine = {n: a for a in ad for n in o.label[a]}
    out += ['', '; 다른 뱅크에 있는 시퀀스의 주소'] + [f'{n} = ${labs[n]:04X}' for n in sorted(ext_used)] if (ext_used := {w for a in ad for w in re.findall(r'\w+', o.code[a]) if o.code[a].startswith('dw') and w in labs and w not in mine}) else []
    for k, a in enumerate(ad):
        e = ad[k + 1] if k + 1 < len(ad) else end
        h = [re.sub(r'\s+\(파일 0?([0-9A-F]+)h(.*?)\)', r'  (원본 파일 \1h\2)', x) for x in o.head[a]]
        if h or o.label[a]: out.append('')
        out += h + [n + ':' for n in o.label[a]]
        d = img[a - org:e - org]; code = o.code[a]; t = o.tail[a]
        m = re.match(r'dw (.*)$', code)
        if m and all(x.strip() in labs for x in m[1].split(',')):
            out.append(pad('    .word ' + ','.join(x.strip() for x in m[1].split(',')), 52) + f'; {a:04X}  {t}'.rstrip()); continue
        isdata = re.match(r'(db|dw|ds|defs|incbin)\b', code)
        if code.startswith('incbin'):
            f = re.search(r'/([^/]+\.bin)"', code)[1]
            (OUT / 'data/bin/sound_bank').mkdir(parents=True, exist_ok=True)
            (OUT / 'data/bin/sound_bank' / f).write_bytes(d)
            out.append(pad(f'    .incbin "data/bin/sound_bank/{f}"', 52) + f'; {a:04X}  {t}'.rstrip()); continue
        for q in range(0, len(d), 16):
            s = '    .byte ' + ','.join(f'${x:02X}' for x in d[q:q + 16])
            c = (f'; {a:04X}  ' + ('' if isdata else code + '   ') + t).rstrip() if q == 0 else ''
            out.append(pad(s, 52) + c if c else s)
    return out

def data():
    D = (JA / 'play/data.bin').read_bytes()
    assert D == (KR / 'play/data.bin').read_bytes()
    bank = lambda n: D[(n - 12) * 0x2000:(n - 11) * 0x2000]
    binp = OUT / 'data/bin'; binp.mkdir(parents=True, exist_ok=True)
    main = head('자료 뱅크 (물리 뱅크 12~)', '이 순서가 그대로 ROM의 순서다. 한 조각이 뱅크 하나(8KB) 또는 몇 개를 채운다.') + ['.include "data.inc"', '.segment "BANKS"', '']
    AREA = DOC['areas']
    for a in range(24):
        b = bank(12 + a); g, n = b[0x1850], b[0x1851]
        o = head(f'구역 {a}: {AREA[a]}', f'물리 뱅크 {12 + a}, CPU $C000에 올려 읽는다.') + [f'area{a:02d}_map:', f'; 지도 {n}행 x 32칸 (배경 타일 번호). 0행이 구역의 처음(가장 아래)이고, 스크롤되어 나오는 순서대로 이어진다.']
        o += rows(b[:n * 32], 32, lambda k: f'{k}행')
        if n * 32 < 0x1800: o += [f'    .res {0x1800 - n * 32},0']; assert not any(b[n * 32:0x1800])
        o += ['', f'area{a:02d}_type_base:', '; 객체 타입별 스프라이트 패턴 시작 번호 (원본 CF00h의 표). 구역에 들어갈 때 RAM으로 옮긴다.'] + rows(b[0x1800:0x1850], 16, lambda k: f'타입 {k * 16:02X}h~')
        o += ['', f'    .byte {g}' + ' ' * 20 + '; 그림 묶음(graphics_NN)의 번호', f'    .byte {n}' + ' ' * 20 + '; 지도의 행 수'] + fill(b[0x1852:0x1860])
        o += ['', f'area{a:02d}_cells:', '; 원본의 16x16 스프라이트 패턴 번호 → sprite_cells의 그림 번호. 앞 64개는 한 장짜리, 뒤 64개는 n번과 n+1번을 겹친 2색 그림.'] + words(b[0x1860:0x1960], 16, lambda k: ('겹친 쌍 ' if k >= 4 else '한 장 ') + f'{k % 4 * 16}~') + fill(b[0x1960:])
        write(f'data/area_{a:02d}.s', o); main.append(pad(f'.include "data/area_{a:02d}.s"', 40) + f'; 뱅크 {12 + a}: {AREA[a]}')
    for g in range(12):
        b = D[(24 + 3 * g) * 0x2000:][:0x6000]; who = DOC['groups'][g]
        (binp / f'graphics_{g:02d}_tiles.bin').write_bytes(b[:0x2000]); (binp / f'graphics_{g:02d}_cells.bin').write_bytes(b[0x2000:0x5000])
        o = head(f'그림 묶음 {g}: {who}', f'물리 뱅크 {36 + 3 * g}~{38 + 3 * g}.')
        o += [f'graphics_{g:02d}:', pad(f'    .incbin "data/bin/graphics_{g:02d}_tiles.bin"', 56) + '; 배경 타일 256개 (8x8, 32바이트씩, PC 엔진 배경 형식)',
              pad(f'    .incbin "data/bin/graphics_{g:02d}_cells.bin"', 56) + '; 16x16 스프라이트 칸 96개 (128바이트씩): 배경에서 떼어 쓰던 그림, 무기·아이템 그림 등',
              '', '; 덧붙인 배경 타일 4개 (원본 그림 페이지의 (0,B8h)~(18h,B8h))'] + rows(b[0x5000:0x5080], 32)
        o += ['', '; 팔레트. 한 줄이 16색 한 벌이고 색은 9비트 GRB (G 3비트, R 3비트, B 3비트).']
        o += ['    .word ' + ','.join(f'${b[i] | b[i + 1] << 8:03X}' for i in range(0x5080 + 32 * r, 0x50A0 + 32 * r, 2)) + '  ; ' + ('배경' if r == 0 else '스프라이트 0: 단색용' if r == 1 else f'스프라이트 {r - 1}: 겹친 색 조합') for r in range(17)]
        z = b[0x50A0 + 32 * 16:0x5400]
        assert not any(z); o += [f'    .res {len(z)},0']
        o += ['', '; 타일 번호별 지형 속성 (원본 C900h의 tbl_tile_attr)'] + rows(b[0x5400:0x5500], 16, lambda k: f'타일 {k * 16:02X}h~')
        o += ['', '; 부서진 지형 자리에 놓을 타일 번호 7개 (원본 C440h~C446h, g_break_tile_*)'] + rows(b[0x5500:0x5507], 7) + fill(b[0x5507:])
        write(f'data/graphics_{g:02d}.s', o); main.append(pad(f'.include "data/graphics_{g:02d}.s"', 40) + f'; 뱅크 {36 + 3 * g}~{38 + 3 * g}: {who}')
    b = bank(72); (binp / 'player.bin').write_bytes(b[:0x1400]); (binp / 'weapons.bin').write_bytes(b[0x1400:0x1580])
    write('data/player.s', head('플레이어와 무기 그림', '물리 뱅크 72.') + ['player_gfx:', pad('    .incbin "data/bin/player.bin"', 44) + '; 20프레임 x 16x16 두 장 (위, 아래). 원본의 두 색 겹침을 한 장에 합쳤다', pad('    .incbin "data/bin/weapons.bin"', 44) + '; 무기별 탄 그림 3장'] + fill(b[0x1580:]))
    main.append(pad('.include "data/player.s"', 40) + '; 뱅크 72: 플레이어와 무기 그림')
    b = bank(73); R = Ram(cfg('phase2_cfg.py')['rammap']); at = {}
    for n, p in R.addr.items(): at.setdefault(p, []).append(n)
    o = head('새 게임을 시작할 때 RAM에 그대로 옮기는 8KB', '물리 뱅크 73 → CPU $2000~$3FFF. 원본이 새 게임 직후 만들어 두는 RAM을 PC 엔진 배치로 옮긴 것이다.', '앞 200h바이트(제로 페이지와 스택)는 비워 두었고 옮기지 않는다.') + ['start_ram:']
    k = 0
    while k < 0x2000:
        p = 0x2000 + k
        e = k
        while e < 0x2000 and b[e] == 0: e += 1
        if e - k >= 16 or e == 0x2000:
            o.append(pad(f'    .res {e - k},0', 52) + f'; ${p:04X}'); k = e; continue
        e = min(k + 16 - (k & 15), 0x2000)
        nm = [f'{n}=${b[q - 0x2000]:02X}' for q in range(p, 0x2000 + e) for n in at.get(q, []) if b[q - 0x2000]]
        o.append(pad('    .byte ' + ','.join(f'${x:02X}' for x in b[k:e]), 76) + f'; ${p:04X}' + ('  ' + ', '.join(nm) if nm else '')); k = e
    write('data/start_ram.s', o); main.append(pad('.include "data/start_ram.s"', 40) + '; 뱅크 73: 새 게임 RAM')
    for n, org, t in ((14, 0x8000, '원본 뱅크 14: 사운드 표와 시퀀스'), (15, 0xA000, '원본 뱅크 15: 사운드 시퀀스')):
        top = head(t, f'물리 뱅크 {60 + n}, CPU ${org:04X}에 올려 읽는다. 시퀀스 안의 주소가 절대 주소라서 원본과 같은 자리에 통째로 둔다.',
                   '줄 끝 주석 = 원본의 CPU 주소와 설명. 시퀀스 해석은 kernel/sound.s의 드라이버가 한다.', *(['앞쪽의 그림·자막과 Z80 드라이버 코드(Z80 명령이 적힌 줄)는 PC 엔진에서 실행하거나 읽지 않는다.'] if n == 14 else []))
        write(f'data/sound_{n}.s', sound_bank(n, bank(60 + n), org, top + [f'.scope sound_{n}', pad(f'.org ${org:04X}', 32) + '; 라벨이 실행할 때의 주소를 갖게 한다']) + ['.reloc', '.endscope'])
        main.append(pad(f'.include "data/sound_{n}.s"', 40) + f'; 뱅크 {60 + n}: {t}')
    c = D[(76 - 12) * 0x2000:]; used = 11
    while c[-128:] == b'\xff' * 128: c = c[:-128]
    (binp / 'sprite_cells.bin').write_bytes(c); rest = len(D) - 64 * 0x2000 - len(c)
    main += ['', f'; 뱅크 76~86: 서로 다른 16x16 스프라이트 그림 {len(c) // 128}개 (128바이트씩, 뱅크마다 64개). 번호는 area_NN의 cells 표가 가리킨다.', 'sprite_cells:', '    .incbin "data/bin/sprite_cells.bin"', f'    .res {rest},$FF']
    sj, sk = (JA / 'play/screens.bin').read_bytes(), (KR / 'play/screens.bin').read_bytes()
    SH = DOC['sheets']
    main += ['', '; 뱅크 87~: 비트맵 화면(창, 타이틀, 엔딩)의 그림. 시트 하나 = 256x256 그림의 8x8 타일 1024칸이 가리키는 타일 번호 (2바이트씩).']
    for lang, s, ns_ in (('ko', sk, 11), ('ja', sj, 10)):
        d = binp / lang; d.mkdir(exist_ok=True)
        main.append('.ifdef KOREAN                       ; 한글판' if lang == 'ko' else '.else                               ; 일본어판')
        for k in range(ns_):
            x = s[k * 0x800:(k + 1) * 0x800]
            same = k < 3 and sj[k * 0x800:(k + 1) * 0x800] == x == sk[k * 0x800:(k + 1) * 0x800]
            f = f'sheet_{k:02d}.bin' if same else f'{lang}/sheet_{k:02d}.bin'
            (binp / f).write_bytes(x); main.append(pad(f'    .incbin "data/bin/{f}"', 48) + f'; 시트 {k}: {SH[k]}')
        main.append(f'    .res {0x6000 - 0x800 - ns_ * 0x800},$FF'); assert set(s[ns_ * 0x800:0x5800]) <= {255}
        (binp / 'ending_sprites.bin').write_bytes(s[0x5800:0x6000]); main.append(pad('    .incbin "data/bin/ending_sprites.bin"', 48) + '; 엔딩의 스프라이트 그림 16칸')
        t = s[0x6000:]
        n = len(t)
        while t[:n][-32:] == b'\xff' * 32: n -= 32
        (d / 'sheet_tiles.bin').write_bytes(t[:n]); main.append(pad(f'    .incbin "data/bin/{lang}/sheet_tiles.bin"', 48) + f'; 시트가 가리키는 서로 다른 8x8 타일 {n // 32}개')
        if len(t) > n: main.append(f'    .res {len(t) - n},$FF')
    assert sj[0x5800:0x6000] == sk[0x5800:0x6000]
    main.append('.endif')
    write('data/main.s', main)

# ---------------------------------------------------------------- 실행
for unit, name, f, ramfile, title in (('game', 'phase2_cfg.py', 'z80code.s', 'ram_play.inc', '플레이 중의 RAM 이름표 (game/이 쓴다)'),
                                      ('screens', 'phase5_cfg.py', 'scrcode.s', 'ram_screen.inc', '창·타이틀·엔딩 코드의 RAM 이름표 (screens/가 쓴다)')):
    os.environ['PCE_LANG'] = 'ja'; c = cfg(name); R = Ram(c['rammap'])
    hdr, ja = annotate(JA / f, c, R)
    if unit == 'screens':
        os.environ['PCE_LANG'] = 'kr'; h2, kr = annotate(KR / f, cfg(name), R)
        assert h2 == hdr; ja = merge(ja, kr)
    write(f'include/{ramfile}', R.inc(title))
    hdr = [h for h in hdr if not h.startswith(('.setcpu', '.include'))]
    fs = split(ja, unit, hdr, ramfile)
handwritten(); data()
def index():
    o = ['# 루틴과 자료 찾아보기', '', '원본 이름이 있는 것은 `z_`(코드), `d_`(자료)를 뺀 나머지가 MSX2 원본 디스어셈블리의 이름이다. `(x)`는 보조 레지스터 묶음에서 부르는 사본이 따로 있다는 표시다.', '']
    for p in sorted([*OUT.glob('kernel/*.s'), *OUT.glob('game/[01]*.s'), *OUT.glob('screens/[01]*.s')], key=lambda p: ({'kernel': 0, 'game': 1, 'screens': 2}[p.parent.name], p.name)):
        L = p.read_text(encoding='utf-8').split('\n'); rel = f'{p.parent.name}/{p.name}'; rowsx = []; seg = ''
        alll = {m[1] for l in L if (m := re.match(r'^(\w+):', l))}
        for i, l in enumerate(L):
            m = re.match(r'^([A-Za-z]\w*):(?!=)\s*([^;]*)(?:;\s*(.*))?$', l)
            if l.startswith('.segment'): seg = l
            if not m or '.res' in m[2] or 'ZEROPAGE' in seg: continue
            n = m[1]
            if re.match(r'^(z_(b\d+_)?L_|z_i\d|z_P_|t_\d|m\d)', n) or AUTOADDR.match(n) or n.endswith('_x'): continue
            j = i - 1
            while j >= 0 and re.match(r'^\w+:\s*(\.endif)?$', L[j]): j -= 1
            h = []
            while j >= 0 and L[j].startswith(';'): h.insert(0, L[j][2:].strip()); j -= 1
            at = next((q[1] for x in h if (q := re.search(r'원본 (\d+:[0-9A-F]{4})', x))), '')
            t = m[3] or next((x for x in h if x and not x.startswith('----') and not re.match(r'z_\w+ = 원본', x) and not x.startswith('[이식]')), '') or next((re.sub(r'^-+\s*', '', x) for x in h if x.startswith('----') and not at), '')
            if p.parent.name == 'kernel' and not t: continue
            rowsx.append(f'| `{n}`{" (x)" if n + "_x" in alll else ""} | {at} | {t.replace("|", "/")} |')
        if rowsx: o += [f'## {rel}', '', '| 이름 | 원본 | 하는 일 |', '|---|---|---|'] + rowsx + ['']
    write('INDEX.md', o); print('찾아보기', len(o), '줄')
index()
if missing: print('설명 없는 이식 자리', sorted((b, hex(a)) for b, a in missing))
