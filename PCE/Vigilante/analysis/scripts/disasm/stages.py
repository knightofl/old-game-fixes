"""Per-stage enemy placement, decoded from the level data the spawners read.

  obj_type_65 -> $68/$69   every column (32 px, one metatile) with kind != 0 keeps spawning thugs, `delay` frames apart;
                           type = spawn_records[kind], except every (interval+1)th one, which takes
                           spawn_records[armed_kind_table[stage][n & 7]]
  sub_01_590F              column byte1 & $FC selects a record placed once when the column comes into view

usage: python3 -I stages.py   -> analysis/phase5/{stages.tsv,placements.tsv}
"""
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[3]
ROM = (ROOT / "Vigilante (Japan) (En).pce").read_bytes()
OUT = ROOT / "analysis" / "phase5"

main = lambda a: 0x2000 + a - 0x4000
w16 = lambda o: ROM[o] | ROM[o + 1] << 8
INTERVAL, ARMED, RECORDS, LEVELS = 0x6E80, 0x6E94, 0x6EBC, 0x6F6C


def record(n):
    return ROM[main(RECORDS) + 4 * n: main(RECORDS) + 4 * n + 4]


def main_():
    stages, placements = [], []
    for st in range(5):
        head = main(w16(main(LEVELS) + 2 * st))
        # the next header ends this stage's columns; the last one has 57 (objects_4 in disasm/src)
        end = main(w16(main(LEVELS) + 2 * st + 2)) if st < 4 else head + 16 + 2 * 57
        armed = [record(ROM[main(ARMED) + 8 * st + k])[0] for k in range(8)]
        waves = 0
        for col in range((end - head - 16) // 2):
            delay, b = ROM[head + 16 + 2 * col], ROM[head + 17 + 2 * col]
            kind, rec = b & 3, b >> 2
            waves += kind != 0
            if rec:
                t, x, y, p = record(rec)
                px = col * 32 + (x & 15) * 16 + (x >> 4)               # record byte 1
                py = ((y & 15) + 8) * 16 + (y >> 4)                     # record byte 2; the ground is 176
                placements.append((str(st + 1), str(col), str(px), str(py), str(rec), f"${t:02X}", f"${p:02X}"))
        # $2751 (loop counter) is only ever cleared by the code, so row 0 of the interval table is used
        stages.append((str(st + 1), str(ROM[main(INTERVAL) + st] + 1), " ".join(f"${t:02X}" for t in armed),
                       str(waves)))
    for name, header, rows in (("stages.tsv", ("stage", "every_nth_is_armed", "armed_type_cycle", "wave_columns"), stages),
                               ("placements.tsv", ("stage", "column", "x_px", "y_px", "record", "type", "param"), placements)):
        (OUT / name).write_text("\n".join("\t".join(r) for r in [header] + rows) + "\n")
        print(name, len(rows))
    print((OUT / "stages.tsv").read_text())


if __name__ == "__main__":
    main_()
