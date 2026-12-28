#!/usr/bin/env python3
"""Contact sheet of runtime/snap/kicker/*.png -> runtime/sheet.png (4 per row, standard library only)."""
import glob, os, struct, zlib
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def rd(p):
    d = open(p, 'rb').read(); i = 8; z = b''
    while i < len(d):
        n = struct.unpack('>I', d[i:i+4])[0]; t = d[i+4:i+8]; b = d[i+8:i+8+n]; i += 12 + n
        if t == b'IHDR': w, h, bd, ct = struct.unpack('>IIBB', b[:10])
        if t == b'PLTE': pal = b
        if t == b'IDAT': z += b
    r = zlib.decompress(z); bpp = {2: 3, 3: 1, 6: 4}[ct]; s = w * bpp; pv = bytearray(s); rows = []
    for y in range(h):
        f = r[y*(s+1)]; l = bytearray(r[y*(s+1)+1:(y+1)*(s+1)])
        for x in range(s):
            a = l[x-bpp] if x >= bpp else 0; b = pv[x]; c = pv[x-bpp] if x >= bpp else 0
            e = a + b - c
            q = (0, a, b, (a+b)//2, min((abs(e-a), 0, a), (abs(e-b), 1, b), (abs(e-c), 2, c))[2])[f]
            l[x] = (l[x] + q) & 255
        pv = l
        rows.append(bytes(l) if ct == 2 else b''.join(pal[3*v:3*v+3] for v in l) if ct == 3 else b''.join(bytes(l[k:k+3]) for k in range(0, s, 4)))
    return w, h, rows
im = [rd(f) for f in sorted(glob.glob(R + '/runtime/snap/' + (__import__('sys').argv + ['kicker'])[1] + '/*.png'))]
if im:
    w, h, _ = im[0]; out = b''
    for r in range(0, len(im), 4):
        g = im[r:r+4]
        for y in range(h): out += b'\0' + b''.join(i[2][y] for i in g) + b'\0' * (3*w*(4-len(g)))
    ch = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t+d))
    open(R + '/runtime/sheet.png', 'wb').write(b'\x89PNG\r\n\x1a\n' + ch(b'IHDR', struct.pack('>IIBBBBB', 4*w, h*((len(im)+3)//4), 8, 2, 0, 0, 0)) + ch(b'IDAT', zlib.compress(out)) + ch(b'IEND', b''))
print(len(im), 'snapshots')
