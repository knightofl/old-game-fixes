"""Linear decode of a file range for inspection. usage: python3 -I peek.py <hex file offset> <count>"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen

o, end = int(sys.argv[1], 16), None
for _ in range(int(sys.argv[2])):
    i = gen.decode(o)
    if i is None:
        print(f"{o:05X} ${gen.cpu_of(o):04X} {gen.ROM[o]:02X} ??")
        o += 1
        continue
    print(f"{o:05X} ${gen.cpu_of(o):04X} {i.raw.hex(' '):<20} {i.text(gen.plain_addr, lambda v: f'${v:04X}')}")
    o += i.len
