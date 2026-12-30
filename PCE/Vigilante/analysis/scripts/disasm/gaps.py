"""List non-code regions in the code banks that were never read as data. usage: python3 -I gaps.py [min_len]"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen

cdl = gen.load_cdl()[0]
tabs = gen.tables()
code = gen.discover(cdl, tabs)
tb = {o for t, n, *_ in tabs for o in range(t, t + 2 * n)}
banks = [0, 1, 2, 3, 4, 5, 9, 10, 0x2C]
minimum = int(sys.argv[1]) if len(sys.argv) > 1 else 3
for b in banks:
    o, end = b * 0x2000, (b + 1) * 0x2000
    while o < end:
        if code.owner[o] is None and o not in tb and not cdl[o] & gen.CDL_DATA:
            s = o
            while o < end and code.owner[o] is None and o not in tb and not cdl[o] & gen.CDL_DATA:
                o += 1
            chunk = gen.ROM[s:o]
            if len(chunk) >= minimum and len(set(chunk)) > 1:
                print(f"0x{s:05X} ${gen.cpu_of(s):04X} {len(chunk):5}  {chunk[:20].hex(' ')}")
        else:
            o += 1
