"""한글판 자료. 번역문과 글꼴은 ../../hinotori/korean-patch (translation.py, build.py, Galmuri7)의 것을 그대로 쓴다.
환경변수 PCE_LANG=kr일 때 screens.py와 phase5_cfg.py가 부른다.
글자는 가나 자리(코드 60h~ADh, 78칸)에 올린다. 메시지 11개와 엔딩 1~3쪽은 각각 한 벌, 숨은 엔딩 메시지는 따로 한 벌(시트 10)."""
import importlib.util, os, re, sys
from pathlib import Path
ON = os.environ.get('PCE_LANG') == 'kr'
KR = Path(__file__).resolve().parent.parent.parent / 'hinotori' / 'korean-patch'
HIDDEN_SHEET = 10
if ON:
    sys.dont_write_bytecode = True
    _sp = importlib.util.spec_from_file_location('krbuild', KR / 'build.py')
    kb = importlib.util.module_from_spec(_sp); _sp.loader.exec_module(kb)
    _Page = kb.Page
    def _shared(fn, items):
        page = _Page(); kb.Page = lambda: page
        out = [fn(*i)[1] for i in items]
        kb.Page = _Page
        return page, out
    _ids = list(kb.translation.MESSAGES)
    msg_page, _m = _shared(kb.message, [(kb.translation.MESSAGES[i], kb.original_length(i)) for i in _ids])
    messages = dict(zip(_ids, _m))
    end_page, _e = _shared(kb.ending, [(t,) for t in kb.translation.ENDING[:3]])
    hid_page, _h = _shared(kb.ending, [(kb.translation.ENDING[3],)])
    endings = _e + _h
    PAGES = {3: msg_page, 9: end_page, HIDDEN_SHEET: hid_page}      # 시트 번호 → 글꼴

def draw(m, page, mem_type):
    """시트의 가나 자리에 한글을 그린다 (타일 칸 x = 80h, y = 78h부터)."""
    data = [b for ch in page.chars for b in kb.glyph(ch)]
    mem = type('M', (), {'b': lambda s, a: data[a], 'off': lambda s, a: 0})()
    m.glyphs(mem, 0, 0x80, 0x78, len(page.chars), 12)

def compress(texts, limit=0x3F):
    """원본의 낱말 사전(코드 C0h~FEh)으로 줄인다. 반환 {번호: 글}, [낱말]."""
    t = {k: list(v[:-1]) for k, v in texts.items()}
    words = []
    while len(words) < limit:
        seen = {}
        for v in t.values():
            for i in range(len(v)):
                for n in range(2, min(30, len(v) - i) + 1): seen.setdefault(tuple(v[i:i + n]), 0)
        best, gain = None, 0
        for w in seen:
            n = len(w); c = 0
            for v in t.values():
                i = 0
                while i + n <= len(v):
                    if tuple(v[i:i + n]) == w: c += 1; i += n
                    else: i += 1
            g = c * (n - 1) - (n + 3)
            if g > gain: best, gain = w, g
        if not best: break
        code, n = 0xC0 + len(words), len(best); words.append(list(best))
        for v in t.values():
            i = 0
            while i + n <= len(v):
                if tuple(v[i:i + n]) == best: v[i:i + n] = [code]
                i += 1
    return {k: v + [0xFF] for k, v in t.items()}, [w + [0xFF] for w in words]

def expand(v, words):
    o = []
    for c in v[:-1]: o += expand(words[c - 0xC0], words) if c >= 0xC0 else [c]
    return o

def patches(src):
    db = lambda d: 'db ' + ','.join(map(str, d))
    L = (Path(src) / 'bank06.asm').read_text(encoding='utf-8').split('\n')
    addr, pend, last = {}, [], 0
    order = []
    for l in L:
        if q := re.match(r'(\w+):\s*(;.*)?$', l): pend.append(q[1]); continue
        if l.startswith(';'): continue
        if q := re.search(r';\s+([0-9A-F]{4})\b', l):
            a = int(q[1], 16)
            for p in pend: addr[p] = a; order.append(a)
            pend = []
    nxt = lambda a: min([x for x in order if x > a], default=0xBF8B)
    small, words = compress(messages)
    for k, v in messages.items(): assert expand(small[k], words) == v[:-1]
    P = {}
    a = addr['tbl_dictionary_ptr']
    P[a] = (6, addr['tbl_message_ptr'], ['dw ' + ','.join(f'KRW{i}' for i in range(len(words)))])
    for k, v in small.items():
        a = addr[f'message_text_{k:02d}']; P[a] = (6, min(nxt(a), 0xBF8B), [db(v)])
    for n, v in zip(('A9D1', 'AA26', 'AA7A', 'AAB1'), endings):
        a = addr['text_b06_' + n]; assert a == int(n, 16); P[a] = (6, nxt(a), [db(v)])
    P[0xAE4C] = (6, 0xAE4F, [f'ld hl,{HIDDEN_SHEET}', 'call load_tiles_at_block', 'ld hl,text_b06_AAB1'])
    return P, {f'KRW{i}': [db(w)] for i, w in enumerate(words)}
