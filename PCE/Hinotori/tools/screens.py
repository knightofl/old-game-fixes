#!/usr/bin/env python3
"""화면(창, 타이틀, 엔딩)이 쓰는 그림 시트를 만든다. 사용법: python3 -I screens.py 원본.rom 출력폴더
시트 = 원본이 그 화면을 그릴 때의 VRAM 페이지 1(256x256)을 8x8 타일 1024칸으로 나눈 색인(칸마다 2바이트).
서로 다른 타일은 한데 모은다. 출력: screens.bin = {색인 시트마다 800h, 뱅크 경계까지 채움, 타일 모음}, screens.inc"""
import importlib.util, sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sp = importlib.util.spec_from_file_location('convert', HERE / 'convert.py')
c = importlib.util.module_from_spec(sp); sys.modules['convert'] = c; sp.loader.exec_module(c)
_ks = importlib.util.spec_from_file_location('korean', HERE / 'korean.py')
korean = importlib.util.module_from_spec(_ks); _ks.loader.exec_module(korean)

def main():
    rom, out = c.g.load_rom(sys.argv[1]), Path(sys.argv[2])
    g = c.g
    b9, b13, b6 = g.Mem(8), g.Mem(13), g.Mem(4)
    base = g.load_area(1)
    base = base[0] if isinstance(base, tuple) else base
    def fill(v, x, y, w, h, col):
        for j in range(y, y + h):
            for i in range(x, x + w):
                k = 0x8000 + (j & 255) * 128 + i // 2
                v[k] = v[k] & 0x0F | col << 4 if i % 2 == 0 else v[k] & 0xF0 | col
    def tile(m, n, x, y):        # 시트의 타일 n을 같은 페이지의 (x, y)로
        for j in range(8):
            s, d = 0x8000 + ((n >> 5) * 8 + j) * 128 + (n & 31) * 4, 0x8000 + (y + j) * 128 + x // 2
            m.vram[d:d + 4] = m.vram[s:s + 4]
    def fonts(m):
        m.glyphs(b13, 0x6000, 0, 0x70, 43, 12)
        m.glyphs(b13, 0x61B8, 0x80, 0x78, 54, 12)
    def copy():
        m = g.Machine(); m.vram[:] = base.vram; m.colors[:] = base.colors
        return m
    fonts(base)
    sheets = []
    def add(m):
        sheets.append(bytes(m.vram[0x8000:0xF000]) + bytes(0x1000))      # F000h부터는 스프라이트 표
    m = copy(); fill(m.vram, 0xE0, 0, 20, 20, 7); add(m)              # 0 공용: 일시정지, 구입, 정보, 암호
    m = copy(); m.tiles(0x62D2, 0x80, 'x'); add(m)                    # 1 지역 지도
    m = copy(); m.tiles(0x62A5, 0x80, 'x'); fill(m.vram, 0xC0, 0xB0, 16, 16, 7); add(m)   # 2 스테이지 지도와 커서
    m = copy(); m.tiles(0x638A, 0x80, 'x'); add(m)                    # 3 메시지 창
    m = copy()
    fill(m.vram, 0, 0, 8, 8, 0)
    for p in (0x6443, 0x6458, 0x6468):                                # 4 5 6 타이틀 그림 둘과 로고
        m.tiles(p, 0x80, 'x'); add(m)
    m = g.Machine()                                                   # 7 부팅 로고
    fill(m.vram, 0x28, 0x40, 0xA8, 0x48, 15)
    src9 = lambda a: 9 * 0x2000 + a - 0xA000
    lab = {}
    import re
    for ln in open(HERE.parent.parent / 'hinotori/disassembly-source/banks/bank09.asm', encoding='utf-8'):
        q = re.match(r'(gfx_boot_logo_\d):', ln)
        if q: lab[q[1]] = None; last = q[1]; continue
        q = re.search(r';\s+([0-9A-F]{4})\b', ln)
        if q and lab and lab[last] is None and not ln.startswith(';'): lab[last] = int(q[1], 16)
    mem9 = type('M', (), {'b': lambda s, a: rom[src9(a)], 'off': lambda s, a: src9(a)})()
    for k, x, n, col in ((1, 0x08, 13, 1), (2, 0x70, 13, 2), (3, 0xD8, 26, 3)):
        m.glyphs(mem9, lab[f'gfx_boot_logo_{k}'], x, 0, n, col)
    p, x0, y = 0x675C - 0x6000 + 0x2000, 0x40, 0x40
    x = x0
    while rom[p] != 0xFF:
        if rom[p] == 0xFE:
            x0 = x = x0 + rom[p + 1] & 255; y += 8; p += 2
            continue
        tile(m, rom[p], x, y); x += 8; p += 1
    add(m)
    m = copy(); m.tiles(0x6371, 0x80, 'x')                            # 8 엔딩 1: 불사조를 (0, 90h)에 조립
    t = next(int(q[1], 16) for ln, prev in zip(L6[1:], L6) if prev.startswith('tilemap_ending_phoenix:') and (q := re.search(r';\s+([0-9A-F]{4})\b', ln)))
    t = 6 * 0x2000 + t - 0xA000
    keep = m.vram[:]
    for j in range(8):
        for i in range(24):
            tile(m, rom[t + j * 24 + i], i * 8, 0x90 + j * 8)
    add(m)
    m = copy(); m.tiles(0x632C, 0x80, 'x'); add(m)                    # 9 엔딩 2
    if korean.ON:                                                     # 한글판: 가나 자리에 한글. 10 = 숨은 엔딩 메시지
        def kr(m, k):
            korean.draw(m, korean.PAGES[k], None); return bytes(m.vram[0x8000:0xF000]) + bytes(0x1000)
        m = copy(); m.tiles(0x638A, 0x80, 'x'); sheets[3] = kr(m, 3)
        for k in (9, 10):
            m = copy(); m.tiles(0x632C, 0x80, 'x')
            if k == 9: sheets[9] = kr(m, 9)
            else: sheets.append(kr(m, 10))
    pool, idx = {}, b''
    for s in sheets:
        for ty in range(32):
            for tx in range(32):
                px = [[(lambda v: v >> 4 if i % 2 == 0 else v & 15)(s[(ty * 8 + j) * 128 + (tx * 8 + i) // 2]) for i in range(8)] for j in range(8)]
                idx += pool.setdefault(c.bg_tile(px), len(pool)).to_bytes(2, 'little')
        assert len(idx) % 0x800 == 0
    nb = -(-len(idx) // 0x2000)
    es = g.Machine(); es.script(g.Mem(7), 0x604C)                      # 엔딩의 스프라이트 그림 16칸: 색인 뱅크들의 뒤 800h바이트
    end = b''.join(c.spr(c.mono(es.vram[0xF800 + 32 * n:0xF820 + 32 * n])) for n in range(16))
    end = bytearray(end)
    for n in (0, 2):                                                   # 주인공: 겹쳐 쓰는 두 장(색 13, 14)을 한 장의 두 판으로
        end[128 * n + 32:128 * n + 64] = end[128 * n + 128:128 * n + 160]
    end = bytes(end)
    assert nb * 0x2000 - len(idx) >= 0x800
    idx = idx.ljust(nb * 0x2000 - 0x800, b'\xff') + end
    data = idx.ljust(nb * 0x2000, b'\xff') + b''.join(pool)
    data = data.ljust(-(-len(data) // 0x2000) * 0x2000, b'\xff')
    (out / 'screens.bin').write_bytes(data)
    (out / 'screens.inc').write_text(f'SHEETBANK = {int(sys.argv[3])}\nTILEBANK = {int(sys.argv[3]) + nb}\n')
    print('화면 그림', len(data) // 0x2000, '뱅크, 타일', len(pool))
    if len(sys.argv) > 4:
        for k, s in enumerate(sheets):
            Path(sys.argv[4], f'sheet{k}.bin').write_bytes(s)

L6 = open(HERE.parent.parent / 'hinotori/disassembly-source/banks/bank06.asm', encoding='utf-8').read().split('\n')
main()
