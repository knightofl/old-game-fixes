#!/usr/bin/env python3
"""Rebuild the background maps and overlay the static object spawns.

Formats come from the IDA disassembly (see technical-notes.md).
Usage: python3 -I render_maps.py ROM OUTDIR SPAWN_B_CSV
"""
import csv
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import decode_gfx as g  # noqa: E402

# 3x5 digits for the labels: rows of 3 bits, top to bottom
FONT = dict(zip("0123456789ABCDEF", (
    "75557", "26227", "71747", "71717", "55711", "74717", "74757", "71111",
    "75757", "75717", "25755", "65656", "34443", "65556", "74647", "74644")))


def word(off):
    return g.rom[off] | g.rom[off + 1] << 8


def low(cpu):  # banks 0-3 in the default mapping
    return cpu - 0x4000


def map_data(area):
    """Block indices of an area, bottom (pos 0) first, and the end command."""
    mem = g.Mem(10)  # banks 10-12, mapped by 5893h
    _, group, _ = g.area_info(area)
    lst = word(low(0x597B) + 2 * area)
    blocks = []
    while (b := mem.b(lst + len(blocks))) < 0xE0:
        blocks.append(b)
    end = mem.b(lst + len(blocks))
    return blocks, end, word(low(0x594B) + 2 * area), word(low(0x593B) + 2 * group)


def tile_numbers(area):
    """Full map as rows of 32 tile numbers, top row first."""
    mem = g.Mem(10)
    blocks, _, block_table, meta_table = map_data(area)
    rows, used = [], set()
    for b in reversed(blocks):
        for quarter in range(4):
            row = []
            for col in range(8):
                meta = mem.b(block_table + 8 * b + col)
                used.add(meta)
                row += [mem.b(meta_table + 16 * meta + 4 * quarter + k) for k in range(4)]
            rows.append(row)
    return rows, used


def render(area):
    machine, _ = g.load_area(area)
    rows, _ = tile_numbers(area)
    width, height = 256, 8 * len(rows)
    pix = [(0, 0, 0)] * (width * height)
    cache = {}
    for r, row in enumerate(rows):
        for c, t in enumerate(row):
            if t not in cache:  # tile t sits at ((t & 31) * 8, (t >> 5) * 8) of page 1
                cache[t] = []
                for y in range(8):
                    at = 0x8000 + ((t >> 5) * 8 + y) * 128 + (t & 31) * 4
                    cache[t].append([machine.palette[v] for byte in machine.vram[at:at + 4]
                                     for v in (byte >> 4, byte & 15)])
            for y in range(8):
                start = (r * 8 + y) * width + c * 8
                pix[start:start + 8] = cache[t][y]
    return width, height, pix


def overlay(width, height, pix, spawns):
    def dot(x, y, color):
        if 0 <= x < width:
            pix[y % height * width + x] = color

    for s in spawns:
        ident, pos, param = int(s["id"]), int(s["pos"]), int(s["param"], 16)
        if s["note"] or ident == 0:
            continue
        dy = 0
        if ident <= 5:  # X from table 827Eh
            x = g.rom[low(0x827E) + 2 * param + 1]
            if ident == 5:
                x, dy = x - 0x10, 0x24
        elif ident in (6, 15):
            x = param & 0xF8
        elif ident in (8, 10, 11, 12, 13, 14, 16):
            x = param & 0xF0
        else:
            continue  # handler returns (7) or position not traced (9)
        # spawned at Y=F8h when C302 == pos; see report section 4
        y = 8 * (height // 8 + 4 - pos) + dy
        color = (255, 255, 0) if ident >= 6 else (0, 255, 255)
        for i in range(16):
            for dx, ddy in ((i, 0), (i, 15), (0, i), (15, i)):
                dot(x + dx, y + ddy, color)
        for n, ch in enumerate(f"{ident:02X}"):
            for gy, bits in enumerate(FONT[ch]):
                for gx in range(3):
                    dot(x + 4 + n * 4 + gx, y + 5 + gy,
                        color if int(bits) >> (2 - gx) & 1 else (0, 0, 0))


def join(images):
    width, height = images[0][0], images[0][1]
    pix = []
    for y in range(height):
        for _, _, p in images:
            pix += p[y * width:(y + 1) * width]
    return width * len(images), height, pix


def main():
    g.load_rom(sys.argv[1])
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    with open(sys.argv[3], newline="") as f:
        spawns = list(csv.DictReader(f))

    usage, summary = {}, []
    for area in range(24):
        stage, group, column = g.area_info(area)
        blocks, end, block_table, meta_table = map_data(area)
        rows, used = tile_numbers(area)
        usage.setdefault(group, set()).update(used)
        summary.append([area, stage, group, column, len(blocks), 8 * len(rows), f"{end:02X}",
                        f"{block_table:04X}", f"{meta_table:04X}"])
    with open(out / "map_areas.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["area", "stage", "group", "column", "blocks", "height_px", "end_command",
                    "block_table_cpu", "metatile_table_cpu"])
        w.writerows(summary)

    for stage in range(1, 7):
        for suffix, mark in (("", False), ("_spawns", True)):
            images = []
            for area in range((stage - 1) * 3, stage * 3):
                width, height, pix = render(area)
                if mark:
                    overlay(width, height, pix, [s for s in spawns if int(s["area"]) == area])
                images.append((width, height, pix))
            g.png(out / f"map_stage{stage}{suffix}.png", *join(images))
    for area in range(18, 24):
        width, height, pix = render(area)
        overlay(width, height, pix, [s for s in spawns if int(s["area"]) == area])
        g.png(out / f"map_boss_area{area}.png", width, height, pix)

    # table boundaries bound the metatile count of each group
    starts = sorted({word(low(0x593B) + 2 * i) for i in range(8)}) + [word(low(0x594B))]
    for group, used in sorted(usage.items()):
        base = word(low(0x593B) + 2 * group)
        capacity = (starts[starts.index(base) + 1] - base) // 16
        print(f"group {group}: metatiles used {len(used)}, max {max(used)}, table capacity {capacity}")


if __name__ == "__main__":
    main()
