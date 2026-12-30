"""Structured data formats of the ROM, each derived from the routine that reads it.

annotate() fills a Data object with "atoms" (offset, length, renderer). gen.py prints an atom instead of raw bytes.
Atoms never overlap code, pointer tables or each other; a byte that no format claims stays plain .byte data.
"""
import collections


def w16(d, o):
    return d[o] | d[o + 1] << 8


class Data:
    def __init__(self, rom, blocked, cpu_of):
        self.d = rom
        self.cpu_of = cpu_of
        self.used = bytearray(len(rom))
        for o in blocked:
            self.used[o] = 1
        self.atoms = {}                              # off -> (length, render(ref) -> [lines])
        self.names = {}                              # off -> label
        self.notes = collections.defaultdict(list)   # off -> comment lines printed above
        self.kind = {}                               # off -> category (for statistics)
        self.anim = {}                               # bank -> {cpu address: label} of animation records

    # ------------------------------------------------------------ primitives
    def atom(self, off, length, render, kind):
        if length <= 0 or off + length > len(self.d) or off // 0x2000 != (off + length - 1) // 0x2000:
            return False
        if any(self.used[off : off + length]):
            return False
        self.used[off : off + length] = b"\x01" * length
        self.atoms[off] = (length, render)
        self.kind[off] = kind
        return True

    def bytes_(self, off, length, kind, comment=""):
        d = self.d
        line = "    .byte " + ",".join(f"${b:02X}" for b in d[off : off + length])
        if comment:
            line = f"{line:<44}; {comment}"
        return self.atom(off, length, lambda ref: [line], kind)

    def words(self, off, n, kind, comment="", targets=None):
        """n little-endian words; targets[k] is the ROM offset word k points to (or None)."""
        d = self.d

        def render(ref):
            items = []
            for k in range(n):
                t = targets[k] if targets else None
                r = ref(t) if t is not None else None
                v = w16(d, off + 2 * k)
                if r and v != self.cpu_of(t):          # the word uses another bank window than the segment
                    r += f"+${(v - self.cpu_of(t)) & 0xFFFF:04X}"
                items.append(r or f"${v:04X}")
            line = "    .word " + ",".join(items)
            if comment:
                line = f"{line:<44}; {comment}"
            return [line]

        return self.atom(off, 2 * n, render, kind)

    def name(self, off, label, note=None):
        self.names.setdefault(off, label)
        if note:
            self.notes[off].append(note)


# ---------------------------------------------------------------- bank $4F: screens, maps, palettes
def bank4f(x):
    d, base = x.d, 0x5E000

    def at(cpu):
        return base + cpu - 0xC000

    for s in range(2):
        x.name(at(0xC000 + 32 * s), f"screen_{s}", "4x4 metatile indices (job_e910 / job_e915)")
        for r in range(4):
            x.words(at(0xC000 + 32 * s + 8 * r), 4, "map")
    for st in range(5):
        start = at(w16(d, 0x0B26 + 2 * st))          # table $EB26
        x.name(start, f"map_stage{st}", "56 columns of 6 metatile indices, left to right (job_eb30)")
        for c in range(56):
            x.words(start + 12 * c, 6, "map", f"column {c}")
    x.name(at(0xCD60), "bg_palette_sets", "16 palette numbers per set (sub_00_ECBB)")
    x.name(at(0xCDF0), "spr_palette_sets", "16 palette numbers per set (sub_00_ECDB)")
    for o in range(at(0xCD60), at(0xCE70), 16):
        x.bytes_(o, 16, "palette", f"set {(o - at(0xCD60 if o < at(0xCDF0) else 0xCDF0)) // 16}")
    count = max(d[at(0xCD60) : at(0xCE70)]) + 1
    x.name(at(0xCE70), "palettes", "16 VCE colours (9-bit GGGRRRBBB) per palette (sub_00_ECFB)")
    for p in range(count):
        o = at(0xCE70) + 32 * p
        if o + 32 > base + 0x2000:
            break
        x.words(o, 16, "palette", f"palette ${p:02X}")


# ---------------------------------------------------------------- loader parameter tables in bank 0
def loader_tables(x):
    d = x.d
    x.name(0x525A, "stage_intro_scripts", "text script per stage (sub_01_587D)")
    x.words(0x525A, 5, "loader", "stage intro text",
            targets=[0x2000 + w16(d, 0x525A + 2 * k) - 0x4000 for k in range(5)])
    x.name(0x0B26, "stage_map_table")
    x.words(0x0B26, 5, "loader", "map start per stage (job_e9b5)",
            targets=[0x5E000 + w16(d, 0x0B26 + 2 * k) - 0xC000 for k in range(5)])
    x.name(0x0F9F, "stage_tiles_table", "5 bytes per stage (sub_00_EEC6): source, tile count, bank add")
    for st in range(5):
        o = 0x0F9F + 5 * st
        rom = (0x20 + ((w16(d, o) >> 13) & 7) + d[o + 4]) * 0x2000 + (w16(d, o) & 0x1FFF)
        x.words(o, 1, "loader", f"stage {st}: source -> ROM 0x{rom:05X}")
        x.words(o + 2, 1, "loader", "tiles")
        x.bytes_(o + 4, 1, "loader", "bank add")
    x.name(0x0CAF, "stage_palette_sets", "background set, sprite set per stage (sub_00_EC9D)")
    for st in range(5):
        x.bytes_(0x0CAF + 2 * st, 2, "loader", f"stage {st}")


# ---------------------------------------------------------------- level headers and metatiles
HEADER = ["$270B", "$270C", "$270D", "$270E", "$270A", "$2709", "$2759", "$26E7 job_e88d argument",
          "$2710 metatile base lo", "$2711 metatile base hi", "$26E8", "$26E9", "$26EA", "$26EB", "$26EC", "$26ED"]


def main_off(cpu):
    return 0x2000 + cpu - 0x4000


def levels(x):
    d = x.d
    table = main_off(0x6F6C)
    ptrs = [main_off(w16(d, table + 2 * k)) for k in range(5)]
    x.name(main_off(0x6E80), "armed_spawn_interval")
    for r in range(4):
        x.bytes_(main_off(0x6E80 + 5 * r), 5, "level", f"row {r} ($2751), one value per stage")
    x.name(main_off(0x6E94), "armed_type_cycle", "spawn_records index of the armed enemy, 8 per stage (counter & 7)")
    for k in range(5):
        x.bytes_(main_off(0x6E94 + 8 * k), 8, "level", f"stage {k}")
    x.name(main_off(0x6EBC), "spawn_records", "object type, then three placement bytes ($58B9-$5AF3)")
    for k in range(44):
        x.bytes_(main_off(0x6EBC + 4 * k), 4, "level", f"record {k}")
    x.name(table, "level_table")
    x.words(table, 5, "level", "one header per stage (obj_type_12)", targets=ptrs)
    for k, p in enumerate(ptrs):
        x.name(p, f"level_header_{k}", "16 settings, then the object placement data pointed to by $4B/$4C")
        for i, what in enumerate(HEADER):
            if i < 8 or i > 9:
                x.bytes_(p + i, 1, "level", what)
        metatile_base(x, p + 8, k)
        x.name(p + 16, f"level_objects_{k}", "one 2-byte record per map column (read through ($4B),y; y < $70)")
        for c in range(56):
            x.bytes_(p + 16 + 2 * c, 2, "level", f"column {c}")


def metatile_base(x, o, stage):
    """$2710/$2711: byte offset of the stage's metatile set from the start of the metatiles (bank $0B)."""
    base = w16(x.d, o)
    t = 0x16000 + base
    x.name(t, f"metatiles_stage{stage}")
    for k, (op, what) in enumerate((("<", "lo"), (">", "hi"))):
        def render(ref, op=op, what=what, k=k):
            label = ref(t)
            expr = f"{op}({label}+${(base - x.cpu_of(t)) & 0xFFFF:04X})" if label else f"${x.d[o + k]:02X}"
            return [f"    .byte {expr:<33}; $271{k} metatile base {what}"]

        x.atom(o + k, 1, render, "level")


def metatiles(x):
    d = x.d
    top = 0
    for st in range(5):
        hdr = main_off(w16(d, main_off(0x6F6C) + 2 * st))
        base = d[hdr + 8] | d[hdr + 9] << 8
        start = 0x5E000 + w16(d, 0x0B26 + 2 * st) - 0xC000
        for o in range(start, start + 56 * 12, 2):
            top = max(top, (base + 32 * w16(d, o)) & 0xFFFF)
    for o in range(0x5E000, 0x5E040, 2):
        top = max(top, (32 * w16(d, o)) & 0xFFFF)
    x.name(0x16000, "metatiles", "4x4 BAT entries each, tile number relative to $50 (sub_00_EC51)")
    for o in range(0x16000, 0x16000 + top + 32, 32):
        x.words(o, 16, "metatile", f"metatile ${(o - 0x16000) // 32:04X}")


# ---------------------------------------------------------------- compressed background tiles
def rle_streams(d):
    """(name, ROM offset, tile count): every caller of the decompressor sub_00_EEF1."""
    def src(ptr, add):
        return (0x20 + ((ptr >> 13) & 7) + add) * 0x2000 + (ptr & 0x1FFF)

    res = [("common", src(0x0000, 0), 0x50), ("e8c9", src(0x082C, 0), 0x13F), ("e915", src(0x2DC2, 0), 0x75),
           ("e898", src(0x3A6A, 0), 0x21)]
    for st in range(5):                               # table $EF9F
        o = 0x0F9F + 5 * st
        res.append((f"stage{st}", src(w16(d, o), d[o + 4]), w16(d, o + 2)))
    return sorted(res, key=lambda r: r[1])


def tiles(x):
    d = x.d
    streams = rle_streams(d)
    # the last stage asks for more tiles than are stored: its data ends where bank $2B is filled with $FF
    data_end = 0x56000 + len(d[0x56000:0x58000].rstrip(b"\xff")) + 1       # the last tile ends with $FF
    for k, (name, o, count) in enumerate(streams):
        limit = streams[k + 1][1] if k + 1 < len(streams) else data_end
        x.name(o, f"tiles_{name}", f"compressed 8x8 tiles, {count} requested by the loader. Per 8 bytes of a tile: "
               "a flag byte, MSB first; 1 = next literal follows, 0 = repeat the previous byte")
        for t in range(count):
            p, chunks = o, []
            for _ in range(4):
                n = 1 + bin(d[p]).count("1")
                chunks.append((p, n))
                p += n
            if o < limit < p or o >= limit:           # the rest belongs to the next stream
                break
            if o // 0x2000 == (p - 1) // 0x2000:
                x.bytes_(o, p - o, "tiles", f"tile {t}")
            else:                                     # tile crosses a bank boundary: split there
                cut = (p - 1) // 0x2000 * 0x2000
                x.bytes_(o, cut - o, "tiles", f"tile {t} (start)")
                x.bytes_(cut, p - cut, "tiles", f"tile {t} (end)")
            o = p


# ---------------------------------------------------------------- 3-plane sprite cells
def sprites(x):
    d = x.d
    table = 0x0E37                                    # $EE37: one record list per stage, plus one for job_ed73
    lists = [w16(d, table + 2 * k) - 0xE000 for k in range(6)]
    x.words(table, 6, "sprite_list", "sprite load list per stage, last one for job_ed73", targets=lists)
    x.name(table, "sprite_list_table")
    for k, o in enumerate(lists):
        x.name(o, f"sprite_list_{k}", "records: rows, source, VRAM address, bank add (sub_00_ED77)")
        while w16(d, o):
            rows, src, vram, add = w16(d, o), w16(d, o + 2), w16(d, o + 4), d[o + 6]
            start = (0x0D + ((src >> 13) & 7) + add) * 0x2000 + (src & 0x1FFF)
            x.words(o, 1, "sprite_list", f"rows of 48 words to copy")
            x.words(o + 2, 1, "sprite_list", f"source -> ROM 0x{start:05X}")
            x.words(o + 4, 1, "sprite_list", "VRAM destination")
            x.bytes_(o + 6, 1, "sprite_list", "bank add")
            x.name(start, f"sprites_{start:05X}", "16x16 sprite patterns, 3 bit planes of 16 words each "
                   "(the fourth plane is not stored)")
            for cell in range(rows):
                for plane in range(3):
                    p = start + 96 * cell + 32 * plane
                    cut = (p // 0x2000 + 1) * 0x2000
                    note = f"cell {cell} plane {plane}"
                    if p + 32 <= cut:
                        x.bytes_(p, 32, "sprites", note)
                    else:
                        x.bytes_(p, cut - p, "sprites", note)
                        x.bytes_(cut, p + 32 - cut, "sprites", note)
            o += 7
        x.words(o, 1, "sprite_list", "end of list")


# ---------------------------------------------------------------- text / tile scripts
def parse_script(d, o):
    """List of (offset, length, kind, extra) up to and including the terminator, or None."""
    res, p = [], o
    while p - o < 2000:
        c = d[p]
        if c == 0:
            res.append((p, 1, "end", None))
            return res
        if c < 0x80:
            q = p
            while 0 < d[q] < 0x80:
                q += 1
            res.append((p, q - p, "chars", None))
        else:
            op = c & 7
            if op == 1:
                q = p + 2
                res.append((p, 2, "attr", None))
            elif op == 2:
                q = p + 3
                res.append((p, 3, "addr", None))
            elif op == 3:
                wd, ht = d[p + 1], d[p + 2]
                if not (0 < wd <= 64 and 0 < ht <= 32):
                    return None
                q = p + 3 + 2 * wd * ht
                res.append((p, q - p, "block", (wd, ht)))
            else:
                q = p + 1
                res.append((p, 1, "op", op))
        p = q
    return None


def script(x, o):
    parts = parse_script(x.d, o)
    if parts is None or any(x.used[o : parts[-1][0] + 1]):
        return False
    d = x.d
    x.name(o, f"script_{o:05X}", "text/tile script for script_interpret")
    for p, n, kind, extra in parts:
        if kind == "end":
            x.bytes_(p, 1, "script", "end")
        elif kind == "chars":
            raw = d[p : p + n]
            out, lit = [], ""
            for b in raw:
                if 0x20 <= b < 0x7F and b != 0x22:
                    lit += chr(b)
                else:
                    if lit:
                        out.append(f'"{lit}"')
                        lit = ""
                    out.append(f"${b:02X}")
            if lit:
                out.append(f'"{lit}"')
            line = "    .byte " + ",".join(out)
            x.atom(p, n, lambda ref, line=line: [line], "script")
        elif kind == "attr":
            x.bytes_(p, 2, "script", "set attribute")
        elif kind == "addr":
            x.bytes_(p, 1, "script", "set position")
            x.words(p + 1, 1, "script", "column, row")
        elif kind == "block":
            wd, ht = extra
            x.bytes_(p, 3, "script", f"tile block {wd}x{ht}")
            for r in range(ht):
                x.words(p + 3 + 2 * wd * r, wd, "script")
        else:
            x.bytes_(p, 1, "script", {4: "print score $2713", 5: "print score $2781", 6: "print timer"}.get(extra, "char"))
    return True


# ---------------------------------------------------------------- sound
def snd_off(cpu):
    return 0x58000 + cpu - 0x4000


def sound_stream(x, o, label):
    d = x.d
    x.name(o, label)
    if d[o] & 0xF0 == 0xC0:
        x.bytes_(o, 2, "music", "stream header: channel")
        o += 2
    ops = {8: "attenuation $3154", 9: "noise mode", 10: "loop", 11: "skip", 12: "instrument", 13: "tempo $3153", 14: "skip"}
    ext = {5: "set restart point", 6: "jump to restart point", 7: "end"}
    while o < 0x5E000:
        c = d[o]
        if c < 0x80:
            x.bytes_(o, 4, "music", f"note {c}, ticks {d[o + 1]}, gate {d[o + 2]}, volume {d[o + 3]}")
            o += 4
        elif c >= 0xF0 and c & 7 in (6, 7):
            x.bytes_(o, 1, "music", ext[c & 7])
            return o + 1
        else:
            what = ext.get(c & 7, "skip") if c >= 0xF0 else ops.get(c >> 4)
            x.bytes_(o, 2, "music", what)
            o += 2
    return o


def sound(x):
    d = x.d
    x.name(snd_off(0x460D), "period_table")
    for o in range(snd_off(0x460D), snd_off(0x46CD), 24):
        x.words(o, 12, "sound_table")
    x.name(snd_off(0x46CD), "tempo_volume_table")
    for i in range(16):
        x.bytes_(snd_off(0x46CD) + 2 * i, 2, "sound_table", f"song {i}: tempo, attenuation")
    x.name(snd_off(0x46ED), "wave_table", "32-sample waveforms, 5 bits each")
    for i in range((0x4CCD - 0x46ED) // 32):
        x.bytes_(snd_off(0x46ED) + 32 * i, 32, "sound_table", f"wave {i}")
    x.name(snd_off(0x4CCD), "instrument_table")
    for i in range((0x4E45 - 0x4CCD) // 8):
        x.bytes_(snd_off(0x4CCD) + 8 * i, 8, "sound_table", f"instrument {i}: envelope")

    ends = {}
    for tab, first in ((0x4E45, 0), (0x9C09, 16)):
        t = snd_off(tab)
        headers = [snd_off(w16(d, t + 2 * i)) for i in range(16)]
        x.name(t, f"song_table_{tab:04X}")
        x.words(t, 16, "music", f"songs {first}-{first + 15}", targets=headers)
        for i, h in enumerate(headers):
            sid = first + i
            x.name(h, f"song_{sid:02d}")
            o, streams = h, []
            while w16(d, o):
                streams.append(snd_off(w16(d, o)))
                o += 2
            for k, s in enumerate(streams):
                x.words(h + 2 * k, 1, "music", f"channel stream {k}", targets=[s])
            x.words(o, 1, "music", "end of song header")
            for k, s in enumerate(streams):
                if s not in ends:
                    ends[s] = sound_stream(x, s, f"song_{sid:02d}_ch{k}")
    starts = set(ends)
    for e in ends.values():                           # dead bytes between a terminator and the next stream
        if e + 4 in starts and d[e + 3] == 0xFF:
            x.bytes_(e, 4, "music", "unreachable leftover")

    t = snd_off(0x9F55)
    n = 0
    while w16(d, t + 2 * n) != 0xFFFF:
        n += 1
    samples = [0x12000 + w16(d, t + 2 * i) - 0x4000 for i in range(n)]
    x.name(t, "pcm_table", "sound ids $20 and up")
    x.words(t, n, "pcm", "PCM sample pointers (banks $09-$0A at $4000)", targets=samples)
    for i, s in enumerate(samples):
        x.name(s, f"pcm_{i:02d}", "5-bit PCM, played by snd_timer until a 0 byte")
        end = d.index(0, s) + 1
        o = s
        while o < end:
            step = min(16 - o % 16, end - o)
            x.bytes_(o, step, "pcm")
            o += step


# ---------------------------------------------------------------- animation data, banks 6-9
# bank -> upper limit of the animation data inside the 8 KiB bank (bank 9 shares space with sound code)
ANIM_BANKS = {6: 0x2000, 7: 0x2000, 8: 0x2000, 9: 0x1100}


def animations(x, forced=None):
    d = x.d
    forced = forced or {}
    for bank, limit in ANIM_BANKS.items():
        base = bank * 0x2000
        starts = set(forced.get(bank, ()))
        off = lambda a, base=base: base + a - 0xC000
        u = lambda a: d[off(a)]
        w = lambda a: u(a) | u(a + 1) << 8
        used = 0xC000 + len(d[base : base + limit].rstrip(b"\xff"))

        def size(p):
            if not 0xC000 <= p < used:
                return 0
            c = u(p) & 0x1F
            return 1 + 6 * c if c and p + 1 + 6 * c <= used else 0

        def pointers(a, end):
            res = []
            while len(res) < (u(a) >> 4) + 1 and a + 1 + 2 * len(res) < end:
                q = a + 1 + 2 * len(res)
                p = w(q)
                if p <= a + 2 or not size(p) or any(s in starts and s + 2 < w(s + 1) and size(w(s + 1)) for s in (q, q + 1)):
                    break
                res.append(p)
            return res

        def records():
            recs, dummies, a, end = [], [], 0xC000, used
            while a < end:
                ps = pointers(a, end)
                if ps:
                    end = min(end, *ps)
                    recs.append((a, ps))
                    a += 1 + 2 * len(ps)
                elif pointers(a + 1, end):            # a header byte without pointers
                    dummies.append(a)
                    a += 1
                else:
                    break
            return recs, dummies, a

        # A record may list fewer pointers than its frame mask allows, so the next record looks like one more pointer.
        # Such a "pointer" is used nowhere else while the word one byte later is a popular frame: split there.
        while True:
            recs, dummies, a = records()
            used_by = collections.Counter(p for _, ps in recs for p in ps)
            more = {r + 1 + 2 * i for r, ps in recs for i, p in enumerate(ps)
                    if used_by[p] == 1 and size(w(r + 2 + 2 * i)) and used_by[w(r + 2 + 2 * i)] >= 2} - starts
            if not more:
                break
            starts |= more
        refs = {p for _, ps in recs for p in ps}
        box_lo, box_hi = a, min(refs)

        frames, pos = {}, box_hi
        while pos < used:
            s = 1 + 6 * (u(pos) & 0x1F)
            k = 0
            while (k < 2 and pos + s not in refs and pos + s + 2 <= used and box_lo <= w(pos + s) < box_hi
                   and (w(pos + s) - box_lo) % 4 == 0):
                s += 2
                k += 1
            if pos + s > used:
                break
            frames[pos] = (s, k)
            pos += s

        x.anim[bank] = {}
        for a, ps in recs:
            label = f"anim{bank}_{a:04X}"
            x.anim[bank][a] = label
            h = u(a)
            x.name(off(a), label)
            x.bytes_(off(a), 1, "anim", f"frame mask ${h >> 4:X}, speed mask ${h & 15:X}")
            for i, p in enumerate(ps):
                x.words(off(a) + 1 + 2 * i, 1, "anim", targets=[off(p)])
        for a in dummies:
            x.bytes_(off(a), 1, "anim", "header without frame pointers")
        if box_hi - box_lo >= 4:
            x.name(off(box_lo), f"boxes_bank{bank}", "boxes: dx, width, dy, height")
        for a in range(box_lo, box_hi - 3, 4):
            x.name(off(a), f"box{bank}_{a:04X}")
            s8 = lambda v: v - 256 if v > 127 else v
            x.bytes_(off(a), 4, "anim", f"dx {s8(u(a))}, w {u(a + 1)}, dy {s8(u(a + 2))}, h {u(a + 3)}")
        for p, (s, k) in frames.items():
            count = u(p) & 0x1F
            x.name(off(p), f"frame{bank}_{p:04X}")
            x.bytes_(off(p), 1, "anim", f"flags ${u(p) & 0xE0:02X}, {count} sprites")
            for i in range(count):
                q = off(p) + 1 + 6 * i
                x.bytes_(q, 6, "anim", f"y {d[q]:3}, x {d[q + 1]:3}, pattern ${w16(d, q + 2):04X}, attr ${w16(d, q + 4):04X}")
            for j in range(k):
                q = off(p) + 1 + 6 * count + 2 * j
                x.words(q, 1, "anim", ("hurt box", "attack box")[j], targets=[off(w16(d, q))])


# ---------------------------------------------------------------- sprite pattern cells
SPRITE_BASE, FIRST_CELL, LAST_CELL = 0x1A000, 64, 1614


def sprite_cells(x):
    """Cells streamed one at a time by the RAM routine at $2200 (tia src,$0002,96): source = base + cell * 96."""
    x.name(SPRITE_BASE + 96 * FIRST_CELL, "sprite_cells",
           "16x16 sprite patterns, 96 bytes per cell (3 bit planes); cell n is at $1A000 + 96*n")
    for cell in range(FIRST_CELL, LAST_CELL + 1):
        for plane in range(3):
            p = SPRITE_BASE + 96 * cell + 32 * plane
            cut = (p // 0x2000 + 1) * 0x2000
            note = f"cell {cell} plane {plane}"
            if p + 32 <= cut:
                x.bytes_(p, 32, "sprites", note)
            else:
                x.bytes_(p, cut - p, "sprites", note)
                x.bytes_(cut, p + 32 - cut, "sprites", note)


def demo_input(x, offsets):
    """Recorded pad bytes replayed by sub_00_E1C7 in the attract demo; only the observed range is known."""
    if not offsets:
        return
    lo, hi = min(offsets), max(offsets) + 1
    x.name(lo, "demo_input", "pad bytes replayed by sub_00_E1C7 through ($49); extent = range observed at run time")
    o = lo
    starts = [0x2000 + w16(x.d, 0x2EF5 + 2 * k) - 0x4000 for k in range(4)]
    x.name(0x2EF5, "demo_input_table", "demo input stream per stage (player_30_enter)")
    x.words(0x2EF5, 4, "loader", "stream", targets=starts)
    for k, s in enumerate(starts):
        if lo < s < hi:
            x.name(s, f"demo_input_{k}")
    while o < hi:
        step = min([16 - o % 16, hi - o] + [s - o for s in starts if s > o])
        x.bytes_(o, step, "demo")
        o += step


# ---------------------------------------------------------------- per-object-type parameter tables (banks 1-5)
# kind: "rank" bytes indexed by $2D7F, "rnd4"/"rnd10" random picks, "range" two words,
#       ("ptr", child) word table whose entries are tables of kind child (child None = unknown)
SIZES = {"rnd4": 4, "rnd10": 10, "range": 4}
KIND_NOTE = {"rank": "bytes indexed by the enemy variant $2D7F", "rnd4": "4 values, picked by random & 3",
             "rnd10": "10 values, picked at random without repetition", "range": "two 16-bit bounds", None: "table"}


def param_tables(x, roots, bank_of=None):
    d = x.d
    main = lambda a: 0x2000 + a - 0x4000
    in_main = lambda a: 0x4000 <= a < 0xE000                    # banks 1-4, and bank 5 at $C000
    # $C000-$DFFF is either bank 5 or an animation bank; record starts are recognised by the parsed animation data
    record = lambda v: any(v in recs for recs in x.anim.values())
    heads = {}                                                  # cpu address -> kind
    hint = dict(bank_of or {})                                  # table address -> animation bank
    work = [(a, k) for a, k in sorted(roots.items()) if in_main(a)]
    while work:                                                 # first find every table head
        a, kind = work.pop()
        if a in heads or x.used[main(a)]:
            continue
        heads[a] = kind
        if isinstance(kind, tuple):
            lowest, o = 0xE000, a
            while o + 1 < lowest and not x.used[main(o)] and not x.used[main(o) + 1]:
                v = w16(d, main(o))
                if not (0x4000 <= v < 0xE000):
                    break
                if in_main(v) and not x.used[main(v)] and not (v >= 0xC000 and record(v)):
                    work.append((v, kind[1]))
                    if a in hint:
                        hint.setdefault(v, hint[a])
                    if v > a:
                        lowest = min(lowest, v)
                o += 2

    def stop(o, start):
        return x.used[main(o)] or (o != start and o in heads)

    for a, kind in sorted(heads.items()):
        o = main(a)
        label = f"{'ptr' if isinstance(kind, tuple) else (kind or 'tbl')}_{o // 0x2000:02X}_{a:04X}"
        if isinstance(kind, tuple):
            values, p = [], a
            while p + 1 < 0xE000 and not stop(p, a) and not stop(p + 1, a):
                v = w16(d, main(p))
                if not (0x4000 <= v < 0xE000):
                    break
                values.append(v)
                p += 2
            if not values:
                continue
            anim = [v for v in values if v >= 0xC000 and record(v)]
            banks = [b for b, recs in x.anim.items() if anim and all(v in recs for v in anim)]
            if hint.get(a) in banks:
                banks = [hint[a]]
            x.name(o, label, "pointer table")
            for k, v in enumerate(values):
                if v in anim:
                    t = banks[0] * 0x2000 + v - 0xC000 if len(banks) == 1 else None
                else:
                    t = main(v) if in_main(v) else None
                note = "" if t is not None else "animation pointer (bank not determined here)"
                x.words(o + 2 * k, 1, "param", note, targets=[t])
        else:
            if kind is None:                                    # leaf of unknown type: animation pointers?
                values, p, banks = [], a, set(x.anim)
                while p + 1 < 0xE000 and not stop(p, a) and not stop(p + 1, a):
                    v = w16(d, main(p))
                    both = {n for n in banks if v in x.anim[n]}
                    if not both:
                        break
                    banks, values, p = both, values + [v], p + 2
                if hint.get(a) in banks:
                    banks = {hint[a]}
                if values:
                    x.name(o, f"anims_{o // 0x2000:02X}_{a:04X}", "animation record pointers")
                    for k, v in enumerate(values):
                        t = min(banks) * 0x2000 + v - 0xC000 if len(banks) == 1 else None
                        note = "" if t is not None else "banks " + "/".join(str(n) for n in sorted(banks))
                        x.words(o + 2 * k, 1, "param", note, targets=[t])
                    continue
            n = SIZES.get(kind, 16)
            k = 0
            while k < n and not stop(a + k, a):
                k += 1
            if k:
                x.name(o, label, KIND_NOTE.get(kind))
                x.bytes_(o, k, "param")


ATTACK_KINDS = "kick, punch, jump kick, weapon"


def constants(x):
    """Small tables and tuning constants; each is read by the routine named in routines.tsv next to its label."""
    m, b = main_off, lambda cpu: cpu - 0xE000
    rows = [(m(0x4000), 1, "1/16 px per frame"), (m(0x4001), 1, "1/16 px per frame"), (m(0x4002), 1, "1/16 px per frame^2"),
            (m(0x4003), 1, "1/16 px per frame")]
    rows += [(m(0x4C7B + i), 1, f"bit {7 - i}") for i in range(8)]
    rows += [(m(0x6526), 10, "5-bit random -> 0-9"), (m(0x6540), 6, "")]
    rows += [(m(0xB541), 13, "frames"), (m(0xC935), 8, "command: high nibble variant 0, low nibble variant 1")]
    rows += [(m(0xC721 + 8 * i), 8, "(x, y) offsets, px") for i in range(4)]
    rows += [(m(0x6C37), 1, "BCD low"), (m(0x6C38), 1, "BCD high"), (m(0x6C39), 3, "'AEK', initials with no reader"),
             (m(0x6C3C), 5, "BCD, shown x10"), (m(0x6C41), 3, "unused"),
             (m(0x6C44), 2, "BCD 0500"), (m(0x6C46), 2, "BCD FFFF: never reached")]
    rows += [(m(0x7F98 + 4 * i), 4, f"{n} victim of one attack: {ATTACK_KINDS}") for i, n in enumerate(("1st", "2nd", "3rd+"))]
    rows += [(m(a), 4, f"score index: {ATTACK_KINDS}") for a in (0x880A, 0x8D65, 0x94ED, 0x9C7C)]
    rows += [(m(0xA1AF), 8, "1 << n")]
    rows += [(m(a), 4, f"damage: {ATTACK_KINDS}") for a in (0xA3F0, 0xB517, 0xCB8D, 0xD9CD)]
    rows += [(m(0xA406 + 2 * i), 2, f"gravity, bounces left {i}") for i in range(4)]
    rows += [(b(0xE183), 4, "lives by settings bits 0-1"), (b(0xE187), 1, ""), (b(0xEB14), 9, "empty, 1/8 .. 8/8"),
             (b(0xEB1D), 9, "empty, 1/8 .. 8/8"), (b(0xECB9), 2, "entry 5: no stage uses it"), (b(0xF865), 5, "1 << port")]
    regs = "CR RCR BXR BYR MWR HSR HDR VPR VDW VCR DCR DVSSR".split()
    rows += [(b(0xF8A8 + 3 * i), 3, f"VDC R{x.d[b(0xF8A8 + 3 * i)]:02d} {r}") for i, r in enumerate(regs)]
    for off, n, text in rows:
        x.bytes_(off, n, "param", text)
    # one note record lies across the bank boundary, so it cannot be a single atom
    x.bytes_(0x5BFFE, 2, "music", "note 27, ticks 24 |")
    x.bytes_(0x5C000, 2, "music", "| gate 25, volume 221")
    x.bytes_(0x5DC05, 4, "music", "no sound header points here")
    x.bytes_(0x40828, 4, "tiles", "zero bytes before the next stream")


def annotate(rom, blocked, script_seeds, cpu_of, demo=(), tables=None, forced=None, bank_of=None):
    x = Data(rom, blocked, cpu_of)
    loader_tables(x)
    bank4f(x)
    levels(x)
    metatiles(x)
    sprites(x)
    sprite_cells(x)
    tiles(x)
    sound(x)
    animations(x, forced)
    param_tables(x, tables or {}, bank_of)
    for o in sorted(script_seeds):
        script(x, o)
    demo_input(x, demo)
    constants(x)
    return x
