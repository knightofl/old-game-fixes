"""Hit boxes per object state: state -> animation record -> frame -> hurt/attack box, checked against emulator records.

usage: python3 -I boxes.py  -> analysis/phase6/hitboxes.tsv (static), hitboxes_seen.tsv (observed), summary on stdout
Box semantics (box_to_screen $E233): centre x = x + dx (mirrored when facing left), y above the feet = dy, size w x h.
"""
import collections
import csv
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen  # noqa: E402

ROM = gen.ROM
PH5, PH6 = gen.PH4.parent / "phase5", gen.PH6
s8 = lambda v: v - 256 if v > 127 else v


def rd(bank, a):
    return ROM[bank * 0x2000 + a - 0xC000]


def w(bank, a):
    return rd(bank, a) | rd(bank, a + 1) << 8


def box(bank, a):
    b = [rd(bank, a + i) for i in range(4)]
    return s8(b[0]), b[1], s8(b[2]), b[3]


_hints = None


def layout():
    """(records {bank: {address: number of frames}}, {(bank, frame address): number of box pointers}) as emitted in the source."""
    global _hints
    if _hints is None:
        recs, count, cur, bank = {6: {}, 7: {}, 8: {}, 9: {}}, {}, None, None
        for b, f in ((6, "bank06"), (7, "bank07"), (8, "bank08"), (9, "snd")):
            for line in (gen.ROOT / "disasm/src" / f"{f}.s").read_text().splitlines():
                m = re.match(r"(anim|frame)(\d)_([0-9A-F]{4})\w*:", line)
                if m:
                    cur = (m[1], int(m[3], 16))
                    if m[1] == "anim":
                        recs[b][cur[1]] = 0
                    else:
                        count[b, cur[1]] = 0
                elif cur and line.startswith("    .word") and cur[0] == "anim":
                    recs[b][cur[1]] += 1
                elif cur and cur[0] == "frame" and re.search(r"; (hurt|attack) box$", line):
                    count[b, cur[1]] += 1
        _hints = recs, count
    return _hints


def frames(bank, rec):
    """[(frame no., [box pointers])]: first box is tested against the player's attack, second against the player's body."""
    recs, count = layout()
    res = []
    for i in range(recs[bank].get(rec, (rd(bank, rec) >> 4) + 1)):
        p = w(bank, rec + 1 + 2 * i)
        q = p + 1 + 6 * (rd(bank, p) & 0x1F)
        res.append((i, [w(bank, q + 2 * j) for j in range(count.get((bank, p), 0))]))
    return res


seen = collections.defaultdict(set)      # (kind, bank, ptr) -> {(type, state, frame)}
raw = {}
for f in sorted((PH6 / "dynamic").rglob("*.box")):
    for line in f.read_text().splitlines():
        p = line.split()
        if p and p[0] == "box":
            k = (p[1], gen.phys_bank(int(p[2], 16)), int(p[3], 16))
            seen[k].add((int(p[4], 16), int(p[5]), int(p[6])))
            raw[k] = tuple(map(int, p[7:11]))

if __name__ == "__main__":
    bad = [k for k, b in raw.items() if 0xC000 <= k[2] < 0xE000 and k[1] in (6, 7, 8, 9)
           and tuple(rd(k[1], k[2] + i) for i in range(4)) != b]
    print("observed box pointers:", len(raw), "| bytes differ from ROM:", len(bad))
    with (PH6 / "hitboxes.tsv").open("w") as f:
        f.write("bank\trecord\tframe\tbox\taddress\tdx\tw\tdy\th\n")
        for bank, recs in layout()[0].items():
            for rec in sorted(recs):
                for i, ptrs in frames(bank, rec):
                    for j, a in enumerate(ptrs):
                        dx, wd, dy, h = box(bank, a)
                        f.write(f"{bank}\t${rec:04X}\t{i}\t{('hurt', 'attack')[j]}\t${a:04X}\t{dx}\t{wd}\t{dy}\t{h}\n")
    with (PH6 / "hitboxes_seen.tsv").open("w") as f:
        f.write("type\tstate\tkind\tframe\tbank\tbox\tdx\tw\tdy\th\n")
        rows = sorted((t, st, k, fr, bank, ptr) for (k, bank, ptr), who in seen.items() for t, st, fr in who)
        for t, st, k, fr, bank, ptr in rows:
            b = raw[k, bank, ptr]
            f.write(f"${t:02X}\t{st}\t{'attack' if k == 'A' else 'hurt'}\t{fr}\t{bank}\t${ptr:04X}\t{s8(b[0])}\t{b[1]}\t{s8(b[2])}\t{b[3]}\n")
    print("rows", len(rows))
