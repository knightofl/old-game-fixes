#!/usr/bin/env python3
"""원본 MSX2 ROM에서 PC 엔진판을 만드는 BPS 패치. 사용법: python3 -I make_patch.py 원본.rom 결과.pce 출력.bps
만든 뒤 따로 짠 적용 함수로 풀어 결과와 같은지 확인한다."""
import sys, zlib
MIN, KEY = 8, 6

def num(n):
    o = bytearray()
    while True:
        x = n & 0x7F; n >>= 7
        if not n: o.append(0x80 | x); return bytes(o)
        o.append(x); n -= 1

def make(src, dst):
    def same(a, i, b, j):
        n, m = 0, min(len(a) - i, len(b) - j)
        while n + 64 <= m and a[i + n:i + n + 64] == b[j + n:j + n + 64]: n += 64
        while n < m and a[i + n] == b[j + n]: n += 1
        return n
    S, T = {}, {}
    for i in range(len(src) - KEY): S.setdefault(src[i:i + KEY], []).append(i)
    out, i, lit, so, to, literal = bytearray(b'BPS1' + num(len(src)) + num(len(dst)) + num(0)), 0, 0, 0, 0, 0
    def put(mode, n): out.extend(num(n - 1 << 2 | mode))
    def flush():
        nonlocal lit, literal
        if lit < i: put(1, i - lit); out.extend(dst[lit:i]); literal += i - lit
    while i < len(dst):
        k = dst[i:i + KEY]; best = (0, 0, 0)
        if i < len(src): best = max(best, (same(src, i, dst, i), 0, i))
        for p in S.get(k, ())[:32]: best = max(best, (same(src, p, dst, i), 2, p))
        for p in ([i - 1] if i else []) + T.get(k, [])[-32:]: best = max(best, (same(dst, p, dst, i), 3, p))
        n, mode, p = best
        if n < MIN: n = 1
        else:
            flush(); put(mode, n)
            if mode == 2: d = p - so; out.extend(num(abs(d) << 1 | (d < 0))); so = p + n
            if mode == 3: d = p - to; out.extend(num(abs(d) << 1 | (d < 0))); to = p + n
            lit = i + n
        for q in range(i, min(i + n, i + 4096)): T.setdefault(dst[q:q + KEY], []).append(q)
        i += n
    flush()
    for d in (src, dst): out += zlib.crc32(d).to_bytes(4, 'little')
    return bytes(out + zlib.crc32(out).to_bytes(4, 'little')), literal

def apply(src, p):
    assert p[:4] == b'BPS1' and zlib.crc32(p[:-4]) == int.from_bytes(p[-4:], 'little')
    pos = 4
    def rd():
        nonlocal pos
        v, s = 0, 1
        while True:
            x = p[pos]; pos += 1; v += (x & 0x7F) * s
            if x & 0x80: return v
            s <<= 7; v += s
    assert rd() == len(src); size = rd(); assert rd() == 0
    o, a, b = bytearray(), 0, 0
    while pos < len(p) - 12:
        c = rd(); m, n = c & 3, (c >> 2) + 1
        if m == 0: o += src[len(o):len(o) + n]
        elif m == 1: o += p[pos:pos + n]; pos += n
        else:
            d = rd(); d = -(d >> 1) if d & 1 else d >> 1
            if m == 2: a += d; o += src[a:a + n]; a += n
            else:
                b += d
                for _ in range(n): o.append(o[b]); b += 1
    assert len(o) == size and zlib.crc32(o) == int.from_bytes(p[-8:-4], 'little')
    return bytes(o)

if __name__ == '__main__':
    src, dst = (open(f, 'rb').read() for f in sys.argv[1:3])
    patch, literal = make(src, dst)
    assert apply(src, patch) == dst
    open(sys.argv[3], 'wb').write(patch)
    print(f'{sys.argv[3]}: {len(patch):,}바이트, 직접 담은 자료 {literal:,}바이트, 적용 결과 일치')
