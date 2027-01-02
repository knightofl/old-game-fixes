#!/usr/bin/env python3
"""원본 ROM의 그림과 지도를 PC 엔진 형식으로 바꾼다.
사용법: python3 -I convert.py 원본.rom 구역 시작RAM(msx_capture의 _in.bin) 출력폴더"""
import importlib.util, sys
from pathlib import Path
sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
def load(name, path):
    sp = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(sp); sys.modules[name] = m; sp.loader.exec_module(m)
    return m
TOOLS = HERE / '../../hinotori/analysis/tools'
g = load('decode_gfx', TOOLS / 'decode_gfx.py')
maps = load('render_maps', TOOLS / 'render_maps.py')
cases = load('cases', HERE / 'cases.py')

def bg_tile(px):              # 8줄 x 8점(0~15) → 32바이트
    pl = [[sum((v >> b & 1) << (7 - x) for x, v in enumerate(r)) for r in px] for b in range(4)]
    return bytes(v for y in range(8) for v in (pl[0][y], pl[1][y])) + bytes(v for y in range(8) for v in (pl[2][y], pl[3][y]))

def spr(px):                  # 16줄 x 16점 → 128바이트
    out = b''
    for b in range(4):
        for r in px:
            out += sum((v >> b & 1) << (15 - x) for x, v in enumerate(r)).to_bytes(2, 'little')
    return out

def mono(d):                  # MSX 16x16 1bpp 32바이트 → 16x16 0/1
    return [[(d[y] << 8 | d[y + 16]) >> (15 - x) & 1 for x in range(16)] for y in range(16)]

def pair(p, a, q, b):         # CC로 겹친 두 장: 겹친 점은 두 색 번호의 OR
    return [[(a if u else 0) | (b if v else 0) for u, v in zip(r, s)] for r, s in zip(p, q)]

def main():
    rom, area, ram, out = g.load_rom(sys.argv[1]), int(sys.argv[2]), bytearray(Path(sys.argv[3]).read_bytes()), Path(sys.argv[4])
    out.mkdir(parents=True, exist_ok=True)
    m, _ = g.load_area(area)
    tiles = b''
    for t in range(256):
        px = []
        for y in range(8):
            at = 0x8000 + ((t >> 5) * 8 + y) * 128 + (t & 31) * 4
            px.append([v for byte in m.vram[at:at + 4] for v in (byte >> 4, byte & 15)])
        tiles += bg_tile(px)
    (out / 'tiles.bin').write_bytes(tiles)
    (out / 'sheet.bin').write_bytes(b''.join(spr(mono(m.vram[0xF800 + 32 * n:0xF820 + 32 * n])) for n in range(64)))
    # 플레이어 20프레임: 위아래 두 장
    b6, b2 = (lambda a: 6 * 0x2000 + a - 0xA000), (lambda a: a - 0x4000)
    w = lambda o: rom[o] | rom[o + 1] << 8
    fr = b''
    for f in range(20):
        rec = rom[b2(w(b2(0x8CC4 + 2 * f))):][:16]
        d = b''.join(rom[b6(w(b6(0xA0BB + 4 * f + 2 * k))):][:64] for k in range(2))
        p = [mono(d[32 * k:32 * k + 32]) for k in range(4)]
        for k in (0, 2):
            assert rec[4 * k:4 * k + 2] == rec[4 * k + 4:4 * k + 6]
            a, b = rec[4 * k + 3], rec[4 * k + 7]
            assert b & 0x40 or a == b == 0      # 16번 프레임 아래쪽은 두 장 모두 색 0
            fr += spr(pair(p[k], a & 15, p[k + 1], b & 15))
    (out / 'frames.bin').write_bytes(fr)
    # 팔레트: 배경 0, 스프라이트 0 = 그대로, 스프라이트 k = 1번 색이 색 k (한 장짜리 스프라이트용)
    c = [(lambda r, gg, b: gg << 6 | r << 3 | b)(*(round(v * 7 / 255) for v in x)) for x in m.palette]
    pal = c + [x for k in range(16) for x in (c if k == 0 else [0, c[k]] + [0] * 14)]
    (out / 'pal.bin').write_bytes(b''.join(x.to_bytes(2, 'little') for x in pal))
    # 지도: 아래 행부터 한 행 32바이트
    rows, _ = maps.tile_numbers(area)
    rows = [bytes(r) for r in reversed(rows)]
    (out / 'map.bin').write_bytes(b''.join(rows))
    # 시작 RAM: 객체와 탄을 지운다
    assert ram[0x480] == area, ram[0x480]
    ring, pos, wr = ram[0x2000:0x2400], ram[0x302] | ram[0x303] << 8, (ram[0x30C] | ram[0x30D] << 8) & 0x3FF
    n = sum(ring[(wr + 32 * (k + 1)) & 0x3FF:][:32] == rows[pos - 1 - k] for k in range(min(pos, 32)))
    print(f'구역 {area}: 지도 {len(rows)}행, 시작 위치 {pos}, 링 버퍼와 맞는 행 {n}/{min(pos, 32)}')
    for lo, n, step in ((0x1700, 10, 128), (0x1C00, 8, 128), (0x1000, 8, 128), (0xC00, 16, 16), (0xA00, 6, 32)):
        for k in range(n):
            ram[lo + k * step] = 0
    for k in range(32):
        ram[0x2600 + 4 * k] = 0xE0
    ram[0x4E2] = 1            # 피격 무효
    img = cases.to_pce(ram, 'player')
    (out / 'ram.bin').write_bytes(img[0x200:])
    (out / 'demo.inc').write_text(f'MAP_ROWS = {len(rows)}\n')

if __name__ == "__main__":
    main()
