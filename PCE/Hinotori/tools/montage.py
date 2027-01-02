"""PNG 여러 장을 한 장으로 모은다. 사용법: python3 -I montage.py 출력.png 열수 파일..."""
import struct, sys, zlib
def rd(p):
    b = open(p, 'rb').read(); i = 8; d = b''; pal = None
    while i < len(b):
        n, t = struct.unpack('>I4s', b[i:i + 8]); c = b[i + 8:i + 8 + n]; i += 12 + n
        if t == b'IHDR': w, h, bd, ct = struct.unpack('>IIBB', c[:10])
        if t == b'IDAT': d += c
        if t == b'PLTE': pal = c
    bpp = {2: 3, 6: 4, 3: 1}[ct]; r = zlib.decompress(d); o = []; prev = bytearray(w * bpp)
    for y in range(h):
        f = r[y * (w * bpp + 1)]; l = bytearray(r[y * (w * bpp + 1) + 1:(y + 1) * (w * bpp + 1)])
        for x in range(w * bpp):
            a = l[x - bpp] if x >= bpp else 0; u = prev[x]; q = prev[x - bpp] if x >= bpp else 0
            if f == 1: l[x] = l[x] + a & 255
            elif f == 2: l[x] = l[x] + u & 255
            elif f == 3: l[x] = l[x] + (a + u) // 2 & 255
            elif f == 4:
                e = a + u - q; pa, pb, pc = abs(e - a), abs(e - u), abs(e - q)
                l[x] = l[x] + (a if pa <= pb and pa <= pc else u if pb <= pc else q) & 255
        prev = l
        o.append(b''.join(bytes(l[k:k + 3]) for k in range(0, w * bpp, bpp)) if bpp > 1 else b''.join(pal[3 * v:3 * v + 3] for v in l))
    return w, h, o
out, n, fs = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
im = [rd(f) for f in fs]; w, h = im[0][:2]; rows = []
for k in range(0, len(im), n):
    g = im[k:k + n]
    for y in range(h): rows.append(b'\0' + b''.join(x[2][y] for x in g).ljust(w * n * 3, b'\0'))
def ch(t, d): return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
open(out, 'wb').write(b'\x89PNG\r\n\x1a\n' + ch(b'IHDR', struct.pack('>IIBBBBB', w * n, len(rows), 8, 2, 0, 0, 0)) + ch(b'IDAT', zlib.compress(b''.join(rows))) + ch(b'IEND', b''))
