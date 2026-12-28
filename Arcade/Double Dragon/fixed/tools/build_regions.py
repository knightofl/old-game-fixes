#!/usr/bin/env python3
"""Verify the ddragon parent-set ROMs against the MAME driver and build CPU images.

Independent validation tooling, not REA evidence. Run: python3 -I tools/build_regions.py
"""
import hashlib, json, re, zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ROMS, OUT = ROOT / "roms/ddragon", ROOT / "regions"
OUT.mkdir(exist_ok=True)

driver = (ROOT / "references/mame_ddragon.cpp").read_text()
block = driver.split("ROM_START( ddragon )")[1].split("ROM_END")[0]
regions, table, bad = {}, [], 0
cur = None
for line in block.splitlines():
    if m := re.search(r'ROM_REGION\(\s*(0x[0-9a-f]+),\s*"(\w+)"', line):
        cur = m[2]
        regions[cur] = bytearray(b"\xff" * int(m[1], 16))
    elif m := re.search(r'ROM_LOAD\(\s*"([^"]+)",\s*(0x\w+),\s*(0x\w+),\s*CRC\((\w+)\)\s*SHA1\((\w+)\)', line):
        name, off, size = m[1], int(m[2], 16), int(m[3], 16)
        data = (ROMS / name).read_bytes()
        ok = (len(data) == size and zlib.crc32(data) == int(m[4], 16)
              and hashlib.sha1(data).hexdigest() == m[5])
        bad += not ok
        regions[cur][off:off + size] = data
        table.append(dict(region=cur, file=name, region_offset=off, size=size, crc32=m[4],
                          sha256=hashlib.sha256(data).hexdigest(), match=ok))
        print("OK " if ok else "BAD", cur.ljust(9), name.ljust(12), f"{off:05x} {size:05x}")

main, snd, sub = regions["maincpu"], regions["soundcpu"], regions["sub"]
images = {"main_fixed_8000.bin": main[0x8000:0x10000],
          "sound_8000.bin": snd[0x8000:0x10000],
          "sub_c000.bin": sub}
# bankswitch_w: bank = (data & 0xe0) >> 5, 0x4000 bytes each from region offset 0x10000
for b in range(8):
    images[f"main_bank{b}_4000.bin"] = main[0x10000 + b * 0x4000:0x14000 + b * 0x4000]
for n, d in images.items():
    (OUT / n).write_bytes(d)
    top = max(set(d), key=d.count)
    print(n.ljust(24), len(d), f"fill {top:02x}: {d.count(top) * 100 // len(d)}%",
          hashlib.sha256(d).hexdigest()[:16])
for n in ("chars", "sprites", "tiles", "adpcm1", "adpcm2", "proms"):
    (OUT / f"{n}.bin").write_bytes(regions[n])

w = lambda d, o: d[o] << 8 | d[o + 1]
v6809 = ["reserved/illegal", "SWI3", "SWI2", "FIRQ", "IRQ", "SWI", "NMI", "RESET"]
vectors = {}
for n, d in (("main", main[0x8000:0x10000]), ("sound", snd[0x8000:0x10000])):
    vectors[n] = {v: f"{w(d, 0x7ff0 + 2 * i):04x}" for i, v in enumerate(v6809)}
vectors["sub_raw_ffe0_ffff"] = {f"{0xffe0 + 2 * i:04x}": f"{w(sub, 0x3fe0 + 2 * i):04x}" for i in range(16)}
print(json.dumps(vectors, indent=1))
(ROOT / "analysis/rom_map.json").write_text(json.dumps(dict(roms=table, vectors=vectors), indent=1))
print("mismatches:", bad)
