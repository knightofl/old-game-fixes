#!/usr/bin/env python3
"""Extract the three per-area spawn tables from the ROM.

Layouts come from the IDA disassembly (see technical-notes.md):
  A130[area] 25 lists, object B (D000):  {u16 pos|id<<10, u8 param}, FFFF
  A162[area] 18 lists, object A (D700):  {u16 pos|kind<<9, u8 param}, kind 0
  A186[area] 18 x 6 bytes:               auto-spawn bitmask per 32-step segment
All three live in bank 9 mapped at A000h.

Usage: python3 -I extract_spawns.py ROM OUTDIR
"""
import csv
import hashlib
import sys
from pathlib import Path

SHA256 = "79bfdbbd0e9e6a6e6d49389339e02789538724fab0b8790ae0c52314887f05b3"
rom = Path(sys.argv[1]).read_bytes()
out = Path(sys.argv[2])
assert hashlib.sha256(rom).hexdigest() == SHA256, "unexpected ROM"
out.mkdir(parents=True, exist_ok=True)


def off9(cpu):  # bank 9 at A000h -> file offset
    assert 0xA000 <= cpu < 0xC000
    return 9 * 0x2000 + cpu - 0xA000


def off_low(cpu):  # banks 0-3 in the default mapping
    assert 0x4000 <= cpu < 0xC000
    return cpu - 0x4000


def word(o):
    return rom[o] | rom[o + 1] << 8


def area_info(area):  # table 6609h: (stage, group, column)
    o = off_low(0x6609) + 3 * area
    return rom[o], rom[o + 1], rom[o + 2]


def write(name, header, rows):
    with open(out / name, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)
    print(name, len(rows), "rows")


AREA = ["area", "stage", "group", "column"]

# object B
rows, ends = [], {}
for area in range(25):
    cpu = word(off9(0xA130) + 2 * area)
    highest, index = -1, 0
    while word(off9(cpu)) != 0xFFFF:
        o = off9(cpu)
        w = word(o)
        pos, ident, param = w & 0x1FF, w >> 10, rom[o + 2]
        assert not w & 0x200 and ident < 32 and index < 64, (area, hex(cpu))
        handler = word(off_low(0x737E) + 2 * (ident - 1)) if ident else 0
        update = word(off_low(0x7568) + 2 * (ident - 1)) if ident else 0
        note = "out_of_order_never_reached" if pos < highest else ""
        rows.append([area, *area_info(area), index, f"{cpu:04X}", f"{o:05X}", pos, ident,
                     f"{param:02X}", rom[o:o + 3].hex(),
                     f"{handler:04X}" if ident else "", f"{update:04X}" if ident else "",
                     "D300x2" if ident < 6 else "D000x6", note])
        highest = max(highest, pos)
        cpu += 3
        index += 1
    ends[area] = (word(off9(0xA130) + 2 * area), cpu + 2)
write("spawn_object_b.csv",
      AREA + ["index", "cpu", "file_offset", "pos", "id", "param", "raw",
              "spawn_handler", "update_handler", "slot_pool", "note"], rows)
# every list must end exactly where another list (or the next table's data) starts
starts = sorted({s for s, _ in ends.values()} | {word(off9(0xA162))})
for area, (start, end) in ends.items():
    following = [s for s in starts if s > start]
    if following and end != following[0]:
        print(f"  area {area}: ends {end:04X}, next list starts {following[0]:04X}")

# object A formations
TEMPLATE = {1: 0x9AE8, 2: 0x9B79, 3: 0x9C2D, 4: 0x9D4A, 5: 0x9E01, 6: 0x9FF1,
            7: 0xA112, 8: 0xA318, 9: 0xA451, 11: 0xA6B2, 12: 0xA91F, 15: 0xAA76}
DERIVED = {13: (7, 0x17), 14: (3, 0x18), 16: (15, 0x1A)}


def formation(kind):  # -> (object A type, count, period)
    if kind == 10:
        return 0x10, 4, 0  # 4 direct calls to 6D62
    if kind == 17:
        return None, 0, 0  # handler returns without allocating
    base, override = DERIVED.get(kind, (kind, None))
    o = off_low(TEMPLATE[base])
    count, _timer, period, ident = rom[o:o + 4]
    if kind == 1:
        count = 8  # loop of 8 slots at 9AB7
    return override or ident, count, period


rows, ends = [], {}
for area in range(18):
    start = cpu = word(off9(0xA162) + 2 * area)
    highest, index = -1, 0
    while rom[off9(cpu) + 1] >> 1:
        o = off9(cpu)
        w = word(o)
        pos, kind, param = w & 0x1FF, w >> 9, rom[o + 2]
        assert 1 <= kind <= 17 and index < 100, (area, hex(cpu), kind)
        ident, count, period = formation(kind)
        handler = word(off_low(0x6D26) + 2 * (kind - 1))
        note = "out_of_order_never_reached" if pos < highest else ""
        rows.append([area, *area_info(area), index, f"{cpu:04X}", f"{o:05X}", pos, kind,
                     f"{param:02X}", rom[o:o + 3].hex(), f"{handler:04X}",
                     "" if ident is None else f"{ident:02X}", count, period, note])
        highest = max(highest, pos)
        cpu += 3
        index += 1
    ends[area] = (start, cpu + 2)
write("formation_object_a.csv",
      AREA + ["index", "cpu", "file_offset", "pos", "kind", "param", "raw",
              "init_handler", "object_a_type", "count", "period", "note"], rows)
for area, (start, end) in ends.items():
    if area < 17 and end != ends[area + 1][0]:
        print(f"  area {area}: ends {end:04X}, next starts {ends[area + 1][0]:04X}")

# auto spawners
BIT_TYPES = [0x01, 0x09, 0x0E, 0x12, 0x13, 0x14]  # templates 72BD..72E0
rows = []
for area in range(18):
    cpu = word(off9(0xA186) + 2 * area)
    for segment in range(6):
        o = off9(cpu + segment)
        mask = rom[o]
        types = " ".join(f"{t:02X}" for b, t in enumerate(BIT_TYPES) if mask >> b & 1)
        rows.append([area, *area_info(area), segment, segment * 32, f"{cpu + segment:04X}",
                     f"{o:05X}", f"{mask:02X}", types])
write("autospawn_object_a.csv",
      AREA + ["segment", "pos_from", "cpu", "file_offset", "mask", "object_a_types"], rows)
print("auto-spawn bytes with bits 6-7 set:", sum(int(r[-2], 16) > 0x3F for r in rows))
