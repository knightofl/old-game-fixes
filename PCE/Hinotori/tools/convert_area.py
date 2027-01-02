#!/usr/bin/env python3
"""구역·그룹 자료를 PC 엔진 뱅크로 만든다. 사용법: python3 -I convert_area.py 원본.rom build/area 출력폴더
뱅크 배치 (물리 번호): FIRST + 구역 = {지도 행 1800h, 1860h부터 스프라이트 그림 번호 128워드}, 그 뒤에 그룹(0~5, 보스 구역 6~11)*3 = {타일, 그림·팔레트 2뱅크},
PLBANK = 플레이어, +1 = 시작 RAM, SNDBANK = 사운드 자료 2뱅크, CELLBANK부터 = 서로 다른 16x16 스프라이트 그림(뱅크마다 64개)"""
import collections, importlib.util, re, sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
def load(name, path):
    sp = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(sp); sys.modules[name] = m; sp.loader.exec_module(m)
    return m
c = load('convert', HERE / 'convert.py')
FIRST = 12
# 배경에 겹쳐 그리는 객체 B 그림: (원본 x, y, 폭, 높이). 칸 번호는 4의 배수부터 (32x32 스프라이트의 제약)
RECTS = [(0x00, 0x48, 32, 32), (0x20, 0x48, 32, 32), (0xE0, 0x50, 32, 32), (0x40, 0x40, 16, 32)] + \
        [(x, 0x40, 16, 8) for x in (0, 0x10, 0x20, 0x30)] + [(x, 0x40, 16, 16) for x in (0x50, 0x60, 0x70, 0x80, 0x90)]
# 겹친 쌍과 한 장짜리의 색 → 스프라이트 팔레트. 번호 1의 색, 2의 색, 3의 색 = 둘의 OR
PAIRS = [(13, 14), (7, 11), (10, 12), (12, 15), (11, 12), (12, 12), (8, 15), (12, 11), (7, 12), (10, 14), (14, 13), (10, 13), (10, 11), (15, 12), (15, 15)]

def start_ram():              # 새 게임 직후의 원본 RAM. 객체는 구역 적재가 지운다
    ram = bytearray((HERE / '../build/vram/ram.bin').read_bytes())
    ram[0:0x100] = bytes(0x100)
    ram[0x4E2] = 0
    img = c.cases.to_pce(ram, 'player')
    for a in c.cases.cfg['rom_words']:      # 구역 적재가 새로 쓰는 ROM 주소. 이전 빌드의 라벨에 기대지 않게 비운다
        p = c.cases.pce(a) - 0x2000
        img[p:p + 2] = bytes(2)
    return bytes(img)

def main():
    rom, src, out = c.g.load_rom(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
    out.mkdir(parents=True, exist_ok=True)
    area_bin, group, pool = b'', {}, {}
    dumps = {}
    for f in src.glob('r*_*/a??_vram.bin'):
        if int(f.name[1:3]) == int(f.parent.name.split('_')[1]):      # 옮겨 간 쪽만 (첫 진입은 타일을 올리기 전일 수 있다)
            dumps[int(f.name[1:3])] = f
    ref = {}
    for a in range(24):
        f = dumps[a]
        vram, ram, pal = (Path(str(f).replace('vram', k)).read_bytes() for k in ('vram', 'ram', 'pal'))
        assert ram[0x480] == a
        grp = ram[0x482] if a < 18 else a - 12       # 보스 구역은 타일이 스테이지마다 조금씩 다르다
        rows, _ = c.maps.tile_numbers(a)
        rows = [bytes(r) for r in reversed(rows)]
        assert len(rows) in (192, 44)
        m = [c.mono(vram[0xF800 + 32 * n:0xF820 + 32 * n]) for n in range(64)] + [[[0] * 16] * 16]
        cs = [c.spr(m[n]) for n in range(64)] + [c.spr(c.pair(m[n], 1, m[n + 1], 2)) for n in range(64)]      # 한 장짜리 64칸, 겹친 쌍 64칸
        idx = b''.join(pool.setdefault(x, len(pool)).to_bytes(2, 'little') for x in cs)
        area_bin += ((b''.join(rows).ljust(0x1800, b'\0') + ram[0xF00:0xF50] + bytes([grp, len(rows)])).ljust(0x1860, b'\xff') + idx).ljust(0x2000, b'\xff')
        def rect(x, y, w, h):
            return [[(lambda v: v >> 4 if (x + i) % 2 == 0 else v & 15)(vram[0x8000 + (y + j) * 128 + (x + i) // 2]) for i in range(w)] for j in range(h)]
        tiles = b''.join(c.bg_tile(rect((t & 31) * 8, (t >> 5) * 8, 8, 8)) for t in range(256))
        cells = [rect(16 * (n & 15), 0x90 + 16 * (n >> 4), 16, 16) for n in range(48)]
        for x, y, w, h in RECTS:
            p = rect(x, y, w, h)
            if h == 8:
                p += [[0] * 16] * 8
            q = [[r[i:i + 16] for r in p[j:j + 16]] for j in range(0, len(p), 16) for i in range(0, w, 16)]
            cells += q if (w, h) != (16, 32) else [q[0], [[0] * 16] * 16, q[1], [[0] * 16] * 16]
        cells += [[[15] * k + [0] * (16 - k)] * 16 for k in range(1, 17)]
        cells += [[[0] * 16] * 16] * (96 - len(cells))
        if a == 21:            # 보스 4의 몸 32x48: 위 32x32는 92~95, 아래 32x16은 90, 91
            p = rect(0xE0, 0xB0, 32, 48)
            q = [[r[i:i + 16] for r in p[j:j + 16]] for j in range(0, 48, 16) for i in (0, 16)]
            cells[92:96], cells[90:92] = q[:4], q[4:]
        extra = b''.join(c.bg_tile(rect(x, 0xB8, 8, 8)) for x in (0, 8, 0x10, 0x18))
        # 스프라이트 팔레트 0의 0번은 화면 테두리 색: 원본처럼 검정
        col = [(pal[2 * k + 1] & 7) << 6 | (pal[2 * k] >> 4 & 7) << 3 | pal[2 * k] & 7 for k in range(16)]
        full = col + [0] + col[1:] + [x for u, v in PAIRS for x in ([0, col[u], col[v], col[u | v]] + [0] * 12)]
        gb = (tiles + b''.join(c.spr(x) for x in cells)).ljust(0x5000, b'\0')
        assert len(gb) == 0x5000, len(gb)
        gb += (extra + b''.join(x.to_bytes(2, 'little') for x in full)).ljust(0x400, b'\0') + ram[0x900:0xA00] + ram[0x440:0x447]
        if grp in group and group[grp] != gb:
            d = [k for k in range(len(gb)) if gb[k] != group[grp][k]]
            print(f'구역 {a}: 그룹 {grp} 자료가 구역 {ref[grp]}와 다른 곳 {len(d)}바이트', [hex(x) for x in d[:6]])
        else:
            group[grp] = gb; ref[grp] = a
    # 플레이어 20프레임 (convert.py와 같은 방법)
    b6, b2 = (lambda a: 6 * 0x2000 + a - 0xA000), (lambda a: a - 0x4000)
    w = lambda o: rom[o] | rom[o + 1] << 8
    fr = b''
    for f in range(20):
        rec = rom[b2(w(b2(0x8CC4 + 2 * f))):][:16]
        d = b''.join(rom[b6(w(b6(0xA0BB + 4 * f + 2 * k))):][:64] for k in range(2))
        p = [c.mono(d[32 * k:32 * k + 32]) for k in range(4)]
        for k in (0, 2):
            fr += c.spr(c.pair(p[k], rec[4 * k + 3] & 15, p[k + 1], rec[4 * k + 7] & 15))
    wp = b''.join(c.spr(c.mono(rom[7 * 0x2000 + a - 0x6000:][:32])) for a in (0x70D3, 0x70F3, 0x7113))     # 무기별 탄 그림
    assert len(fr) == 0x1400
    data = area_bin + b''.join(group[k].ljust(0x6000, b'\xff') for k in range(12)) + (fr + wp).ljust(0x2000, b'\xff') + start_ram() + rom[14 * 0x2000:16 * 0x2000]      # 사운드 자료(원본 뱅크 14, 15)는 그대로
    cells = b''.join(pool)
    data += cells.ljust(-(-len(cells) // 0x2000) * 0x2000, b'\xff')
    (out / 'data.bin').write_bytes(data)
    # 표: 색 조합 → 팔레트, 그림 목록
    keymap = []
    for v in range(256):
        a, b = v & 15, v >> 4
        s = next((k for k, x in enumerate(PAIRS) if x == (a, b)), None) if b else None
        if s is None:
            s = next((k for k, x in enumerate(PAIRS) if x[0] == a), 10)
        keymap.append(s + 1)
    lines = [f'FIRST = {FIRST}', f'GROUP0 = {FIRST + 24}', f'PLBANK = {FIRST + 60}', f'SNDBANK = {FIRST + 62}', f'CELLBANK = {FIRST + 64}', '.macro PALMAP']
    lines += ['    .byte ' + ','.join(map(str, keymap[k:k + 16])) for k in range(0, 256, 16)] + ['.endmacro', '.macro RECTTAB']
    n = 48
    # 색 번호마다 그 색을 쓰는 스프라이트 팔레트 칸 {개수, 칸...}
    pos = [[k] + [16 * (j + 1) + i + 1 for j, (u, v) in enumerate(PAIRS) for i, x in enumerate((u, v, u | v)) if x == k] for k in range(16)]
    tail = ['.endmacro', '.macro PALPOS'] + ['    .byte ' + ','.join(map(str, [len(x)] + x)) for x in pos]
    tail += ['.endmacro', '.macro PALPOSI', '    .byte ' + ','.join(str(sum(len(y) + 1 for y in pos[:k])) for k in range(16))]
    for x, y, ww, h in RECTS:
        lines.append(f'    .byte ${x:02X},${y:02X},{ww},{h},{n}')
        n += 4 if ww * h > 256 else 1
    lines += tail + ['.endmacro', f'NRECT = {len(RECTS)}', f'CELL_FILL = {n}']
    (out / 'data.inc').write_text('\n'.join(lines) + '\n')
    print('자료', len(data) // 0x2000, '뱅크, 스프라이트 그림', len(pool))

main()
