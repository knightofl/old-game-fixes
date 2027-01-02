#!/usr/bin/env python3
"""Edit stages, enemies, mazes and texts as text files. src/, build/ and roms/ are never changed.

usage: python3 -I tools/edit.py extract [DIR]          src/ -> DIR (default edit/); refuses to overwrite changed files unless --force
       python3 -I tools/edit.py build OUTSET [DIR]     DIR -> runtime/OUTSET/contra.zip (OUTSET = roms_NAME). Options: --fixes all|ID,.. also applies tools/fix.py
       python3 -I tools/edit.py preview [DIR]          DIR -> DIR/preview/*.png (maps as seen on the monitor, enemies marked with their type)
       python3 -I tools/edit.py check                  unchanged round trip + map and colour decoding against tile RAM recorded in MAME (analysis/evidence/vram/vram_*.bin, tools/mame/vram.lua)

Files: texts.txt, enemies.txt, hitpoints.txt, maps.txt, blocks.txt, mazes.txt, palettes.txt. Each explains its format in the first lines. "#" starts a comment, [name] = label in src/main.
Only blocks that differ from the original are replaced, in a copy of the source; then it is assembled again. Lists may grow or shrink: the bytes come from the unused end of the
bank (texts 671, service texts 4930, enemies 253, strips / maps / blocks / mazes 2-4 KB) and all pointers move by themselves. The two ROM checksums are recomputed."""
import os, re, shutil, struct, subprocess, sys, zipfile, zlib
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, ROOT + "/tools")
import asm6809
from asm6809 import split
SRC = ROOT + "/src/main"
class Bad(Exception): pass

# ---------------------------------------------------------------- source: data blocks by label
def load():
    """label -> [file, first line, last line + 1, address, bytes]; files -> lines; sections of files between two ORG"""
    sym = {}; img, _ = asm6809.assemble(SRC + "/main.asm", sym); secs = []; T = {}
    for l in open(SRC + "/main.asm"):
        if re.match(r"\s+ORG", l): secs.append([])
        elif secs and (m := re.match(r'\s+INCLUDE\s+"([^"]+)"', l)): secs[-1].append(m[1]); T[m[1]] = open(f"{SRC}/{m[1]}").read().split("\n")
    B = {}
    for f, L in T.items():
        n = 0; bank = re.match(r"bank(\w)[_.]", f)
        while n < len(L):
            m = re.match(r"([A-Za-z_]\w*)(\s.*)?$", L[n])
            if not m: n += 1; continue
            a = n if m[2] and re.match(r"\s+(FCB|FDB|FCC|FILL)\b", m[2]) else n + 1; e = a; size = 0
            while e < len(L) and (e == n or re.match(r"\s+(FCB|FDB|FCC|FILL)\b", L[e])):
                _, mn, op = split(L[e]); size += op.count(",") + 1 if mn == "FCB" else 2 * op.count(",") + 2 if mn == "FDB" else len(op) if mn == "FCC" else int(op.split(",")[1]); e += 1
            if e > a and m[1] in sym:
                o = int(bank[1], 16) * 0x2000 + sym[m[1]] - 0x6000 if bank else 0x18000 + sym[m[1]] - 0x8000; B[m[1]] = [f, n, e, sym[m[1]], bytes(img[o:o + size])]
            n = max(e, n + 1)
    return B, T, secs, sym

# ---------------------------------------------------------------- formats: bytes <-> text
def words(b): return [b[i] << 8 | b[i + 1] for i in range(0, len(b), 2)]
def hexes(l, n=2):
    try: v = [int(x, 16) for x in l.split()]
    except ValueError: raise Bad(f"not hexadecimal: {l}")
    if any(x >> 4 * n for x in v): raise Bad(f"number too large: {l}")
    return v
def num(x, lo, hi, what):
    try: v = int(x)
    except ValueError: raise Bad(f"{what}: {x!r} is not a decimal number")
    if not lo <= v <= hi: raise Bad(f"{what} {v} is not in {lo}-{hi}")
    return v
def text_out(b, attr):
    o = []; i = 0
    while i < len(b):
        p = b[i] << 8 | b[i + 1]; i += 2; t = f"{p & 31} {p >> 5 & 31}" + ("" if p & 0xFC00 == 0x2400 else f" @{p & 0xFC00:04X}")
        if attr: t += f" a{b[i]:02X}"; i += 1
        s = ""
        while i < len(b) and b[i] not in (0x2F, 0x3F): c = b[i]; s += " " if c == 0x40 else chr(c) if 0x30 <= c <= 0x39 or 0x41 <= c <= 0x5A else f"\\{c:02X}"; i += 1
        o.append(f'{t} "{s}"'); 
        if i < len(b): last = b[i]; i += 1
        if last == 0x3F and i < len(b): raise Bad("data behind the end of a text")
    return o + ([] if last == 0x3F else ["continues"])
def text_in(L, attr):
    o = bytearray(); cont = L[-1:] == ["continues"]; L = L[:-1] if cont else L
    if not L: raise Bad("empty text")
    for k, l in enumerate(L):
        m = re.fullmatch(r'(\d+) (\d+)(?: @([0-9A-F]{4}))?(?: a([0-9A-F]{2}))? "(.*)"', l)
        if not m or bool(m[4]) != attr: raise Bad(f"need: line column {'aXX ' if attr else ''}\"TEXT\": {l}")
        p = (int(m[3], 16) if m[3] else 0x2400) | num(m[2], 0, 31, "column") << 5 | num(m[1], 0, 31, "line"); o += p.to_bytes(2, "big") + (bytes([int(m[4], 16)]) if attr else b"")
        for c in re.findall(r"\\[0-9A-F]{2}|.", m[5]):
            v = int(c[1:], 16) if len(c) == 3 else 0x40 if c == " " else ord(c)
            if len(c) == 1 and not re.match(r"[0-9A-Z ]", c): raise Bad(f"character {c!r}: only A-Z, 0-9, space and \\XX")
            if v in (0x2F, 0x3F): raise Bad("codes 2F and 3F end a text")
            o.append(v)
        o.append(0x2F if k < len(L) - 1 or cont else 0x3F)
    return bytes(o)
def scroll_out(b, N): return [f"{b[i] << 8 | b[i + 1]:5} {b[i + 2]:4} {b[i + 3]:02X}   # {N.get(b[i + 3], '')}" for i in range(0, len(b) - 4, 4)]
def scroll_in(L, old):
    o = bytearray(); last = -1
    for l in L:
        p = l.split()
        if len(p) != 3: raise Bad(f"need: distance position type: {l}")
        d = num(p[0], 0, 0xFFFE, "distance"); t = hexes(p[2])[0]
        if t > 0x42: raise Bad(f"enemy type {t:02X} is above 42")
        if d < last: print(f"  note: distance {d} comes after {last}: the list is read in order, so this enemy waits for the one before it")
        last = max(last, d); o += bytes([d >> 8, d & 255, num(p[1], 0, 255, "position"), t])
    if len(o) // 4 > 255: raise Bad("more than 255 enemies")
    return bytes(o) + old[-4:]                                   # end mark
def room_out(b, N): return [f"{b[i]:02X} {b[i + 1]:4} {b[i + 2]:4}   # {N.get(b[i], '')}" for i in range(0, len(b) - 1, 3)]
def room_in(L, old):
    o = bytearray()
    for l in L:
        p = l.split()
        if len(p) != 3: raise Bad(f"need: type x y: {l}")
        t = hexes(p[0])[0]
        if t > 0x42: raise Bad(f"enemy type {t:02X} is above 42")
        o += bytes([t, num(p[1], 0, 255, "x"), num(p[2], 0, 255, "y")])
    if not o: raise Bad("a room needs at least one enemy (the first type is read before the end mark)")
    return bytes(o) + b"\xff"
def byte_in(L): return bytes(v for l in L for v in hexes(l))
def word_in(L, hi):
    v = [v for l in L for v in hexes(l, 4)]
    if any(x >= hi for x in v): raise Bad(f"number above {hi - 1:X}")
    return b"".join(x.to_bytes(2, "big") for x in v)

# ---------------------------------------------------------------- the files
STRIPMAPS = ["map_a_stage0", "map_b_stage0", "map_a_stage3", "map_b_stage3", "map_a_stage6", "map_b_stage6", "map_a_stage7", "map_b_stage7"]; STILL = ["map_a_stage2", "map_b_stage2", "map_a_stage5", "map_b_stage5"]
SCROLL = ["enemy_list_stage0", "enemy_list_stage3", "enemy_list_stage6"]; ROOMS = ["enemy_list_stage2", "enemy_list_stage5"] + [f"room_layout_{i}" for i in range(10)]
HITS = [("flyer_init_data", "00 flying weapon box"), ("weapon_box_sizes", "01-06 weapon box, not yet open"), ("core0c_sizes", "0C core"), ("gun_d_sizes", "0D gun"), ("gun_e_sizes", "0E gun"), ("target_10_sizes", "10 target, while it appears (then 8, fixed in the code)"),
 ("target_11_sizes", "11 target, while it appears (then 16, fixed in the code)"), ("gun_13_sizes", "13 gun"), ("gun_14_sizes", "14 gun"), ("boss_15_init_data", "15 boss"), ("core18_sizes", "18 core"), ("sway_1b_sizes", "1B"), ("gun_1c_sizes", "1C gun"), ("gun_1d_sizes", "1D gun"),
 ("target_1e_sizes", "1E target, at the start"), ("bouncer_1f_init_data", "1F"), ("car_init_data", "20 car"), ("target_25_sizes", "25 target"), ("thrown_26_sizes", "26 thrown object"), ("burst_27_sizes", "27"), ("burst_28_sizes", "28"), ("boss_2d_init_data", "2D boss"), ("hatch_2f_sizes", "2F hatch"),
 ("boss_34_sizes", "34 boss"), ("flyer_35_sizes", "35"), ("egg_sizes", "36 37 egg"), ("creature_init_data", "38 39 creature"), ("boss_3a_sizes", "3A boss"), ("homing_sizes", "homing object")]
HEAD = {
 "hitpoints.txt": """Sizes and hit points, decimal: name contact shot hits. contact / shot = half the side of the square (pixels) that touches a player / takes shots; 0 = never.
hits = hit points at the start, 1-240 (255 = as in the original, for states in which the object cannot be destroyed). Some types add the difficulty (0-3) or twice that. The lines cannot be added or removed; the soldiers fall at the first hit and have no entry.""",
 "palettes.txt": """Palettes. colours_XX: 16 colours r,g,b (0-31 each, decimal); colour 0 is transparent in front. palette_set_N: the 8 colour lists of a set, in the order of the palette RAM.
Sets 0-7 = stages 0-7, 8 ending, 9 title and ranking, 10 attract picture. Colour lists are shared by several sets. Palette 1 colours the front layer, 3 the background; which of the 16 colours a tile uses goes through the PROMs.""",
 "texts.txt": """Screen texts. One line for each piece: line column "TEXT" (line 0-31 from the top, column 0-31 counted from the right: the text runs to lower columns; decimal).
Characters: A-Z 0-9 and space; \\XX = another code (tile + 30, hexadecimal). aXX = attribute (colour) in the lists that have one; @XXXX = other layer than 2400.
"continues" = the text runs on into the next block of the source; keep it.""",
 "enemies.txt": """Enemies. Stages are counted from 0. Numbers decimal, enemy types hexadecimal (00-42; names: src/main/data_types_and_lists.asm). Lines may be added and removed.
enemy_list_stage0, 6: distance y type; stage 3: distance x type. distance = place in the map in pixels (strip number * 32), the same scale as the preview. Keep them in rising order.
enemy_list_stage2, 5 and room_layout_N: type x y, all made at once. room_layouts_stage1, 4: room_layout number for each of the 16 maze rows y; used only in rooms with a core.
x counts from the right edge to the left, y from the top. Chip 1 has 26 record slots for enemies, chip 2 has 12; an enemy uses 2-9. The fight of a stage ends with its last target, so keep types 0C, 10, 11, 15, 18, 2D and so on unless you know what they do.""",
 "maps.txt": """Maps, hexadecimal. map_X_stageN of the scrolling stages 0 3 6 7: strip numbers, one for each 32 pixels of distance. a = front layer with the floors, b = background.
map_X_stage2, 5 (one screen): block numbers, 8 lines from top to bottom, each from right to left. a = background with the types, b = front.
map_strips: "number: 8 block numbers" across the screen (stages 0, 6: top to bottom; 3, 7: right to left). Strips can be added at the end, up to 1FF.
stage_lengths: end of the stage in pixels, two words for each stage 0-7 (the first is never read).""",
 "blocks.txt": """Blocks of 32 x 32 pixels, hexadecimal. "number: colour | 16 tile codes | 16 tile types". Tiles in 4 lines of 4 in the order of the chip (turned 90 degrees on the monitor).
colour byte: b0-2 palette, b3-6 bits 9-12 of the tile code, b7 bit 8. Types: 0 free, 1 and 6 floor, 2 3 5 7 see docs/overview.md and src/main. Blocks can be added at the end, up to 5FF.""",
 "mazes.txt": """Mazes of the bases, hexadecimal. maze_stage1, 4: "x: 16 cells (y 0-15)", a cell has 4 digits pairs for the directions x-1, x+1, y+1, y-1: 00 no room, 01 / 02 corner with the way out right / left,
others room picture, +80 = room with a core. Rules and the way through: docs/mazes.md. Start at x 10, y 0. maze_start_dirs: first direction of the two mazes (third not used).
maze_rooms: picture number: 24 line numbers. room_lines: 20 tile codes. room_line_colours: colour byte of each line."""}
def rows(b, n): return [b[i:i + n] for i in range(0, len(b), n)]
NAMES = {0x00: 'flyer', 0x02: 'weapon_box', 0x03: 'weapon_box', 0x04: 'weapon_box', 0x05: 'weapon_box', 0x08: 'blast', 0x0B: 'blast_b', 0x0C: 'core0c', 0x0D: 'gun_d', 0x0E: 'gun_e', 0x10: 'target_10', 0x11: 'target_11', 0x12: 'after_blast', 0x13: 'gun_13', 0x14: 'gun_14', 0x15: 'boss_15', 0x16: 'loop16', 0x17: 'mover17', 0x18: 'core18', 0x19: 'platform', 0x1A: 'dropper_1a', 0x1C: 'gun_1c', 0x1D: 'gun_1d', 0x1E: 'target_1e', 0x20: 'car', 0x22: 'lift_right', 0x23: 'lift_left', 0x25: 'target_25', 0x27: 'burst_27', 0x28: 'burst_28', 0x2A: 'loop2a', 0x2B: 'loop2b', 0x2D: 'boss_2d', 0x2F: 'hatch_2f', 0x30: 'emitter', 0x31: 'emitter', 0x32: 'emitter', 0x33: 'emitter', 0x34: 'boss_34', 0x35: 'flyer_35', 0x36: 'egg_36', 0x37: 'egg_37', 0x38: 'creature_38', 0x39: 'creature_39', 0x3A: 'boss_3a', 0x3D: 'press_3d', 0x3E: 'press_3e', 0x3F: 'press_3f', 0x41: 'switch_41', 0x42: 'switch_42'}       # 적 종류의 짧은 이름 (edit/enemies.txt의 설명용)
def names(T): return NAMES
def numbered(L):
    o = []
    for k, l in enumerate(L):
        m = re.fullmatch(r"([0-9A-Fa-f]+): *(.*)", l)
        if not m or int(m[1], 16) != k: raise Bad(f"expected number {k:X}: {l[:30]}")
        o.append(m[2])
    return o
def texts(B, T):
    o = []
    for lab in B:
        f = B[lab][0]
        if f == "bank0_text_commands.asm" and lab.startswith("txt_"): o.append((lab, any(re.search(rf"FDB\s+{lab}\s+; 6A[78]", l) or re.search(rf"FDB\s+{lab}\s+; 6A7", l) for l in T[f])))
        elif f == "bank2_service_texts.asm" and re.match(r"svc_text_\d|svc_text_[0-9a-f]{2}_", lab): o.append((lab, False))
    return o
def dump(B, T):
    """file -> [(label, lines)]"""
    N = names(T); b = lambda l: B[l][4]; F = {}
    F["texts.txt"] = [(l, text_out(b(l), a)) for l, a in texts(B, T)]
    F["enemies.txt"] = [(l, scroll_out(b(l), N)) for l in SCROLL] + [(l, room_out(b(l), N)) for l in ROOMS] + [(l, [b(l).hex(" ").upper()]) for l in ("room_layouts_stage1", "room_layouts_stage4")]
    W = lambda x, n: [" ".join(f"{v:03X}" for v in r) for r in rows(words(x), n)]
    F["maps.txt"] = [(l, W(b(l), 8)) for l in STRIPMAPS + STILL] + [("stage_lengths", [f"{r[0]:04X} {r[1]:04X}" for r in rows(words(b("stage_lengths")), 2)]), ("map_strips", [f"{i:03X}: {x}" for i, x in enumerate(W(b("map_strips"), 8))])]
    tl = rows(b("block_tiles_000") + b("block_tiles_200") + b("block_tiles_400"), 16); ty = rows(b("block_types_000") + b("block_types_400"), 8); co = b("block_colours")
    F["blocks.txt"] = [("blocks", [f"{i:03X}: {co[i]:02X} | {' '.join(r.hex() for r in rows(t, 4)).upper()} | {' '.join(r.hex() for r in rows(ty[i], 2)).upper()}" for i, t in enumerate(tl)])]
    M = lambda l: [f"{i:X}: " + " ".join(c.hex().upper() for c in rows(r, 4)) for i, r in enumerate(rows(b(l), 64))]
    H = lambda l, n: [f"{i:X}: " + r.hex(" ").upper() for i, r in enumerate(rows(b(l), n))]
    F["mazes.txt"] = [("maze_stage1", M("maze_stage1")), ("maze_stage4", M("maze_stage4")), ("maze_start_dirs", [b("maze_start_dirs").hex(" ").upper()]), ("maze_rooms", H("maze_rooms", 24)), ("room_lines", H("room_lines", 20)), ("room_line_colours", H("room_line_colours", 16))]
    F["hitpoints.txt"] = [("hitpoints", [f"{l:22} {b(l)[0]:3} {b(l)[1]:3} {b(l)[2]:3}   # {t}" for l, t in HITS])]
    ca = {B[l][3]: l[8:] for l in colour_lists(B)}
    F["palettes.txt"] = [(l, [" ".join(ca[w] for w in words(b(l)))]) for l in colour_sets(B)] + [(l, [" ".join(f"{w & 31},{w >> 5 & 31},{w >> 10 & 31}" for w in words(b(l))[k:k + 8]) for k in (0, 8)]) for l in colour_lists(B)]
    return F
def colour_lists(B): return sorted(l for l in B if re.fullmatch(r"colours_[0-9A-F]{2}", l))
def colour_sets(B): return sorted((l for l in B if re.fullmatch(r"palette_set_\d+", l)), key=lambda l: int(l[12:]))
def size(x, n, l):
    if len(x) != n: raise Bad(f"{l}: {len(x)} bytes, must be {n}")
    return x
def parse(B, T, D):
    """DIR -> label -> bytes"""
    o = {}; at = dict(texts(B, T)); L = {}
    for f in HEAD:
        cur = None
        for n, l in enumerate(open(f"{D}/{f}"), 1):
            q = l.split('"'); l = l.rstrip("\n") if len(q) > 2 and "#" not in q[0] else l.split("#")[0]; l = (l[:l.rindex('"') + 1] if len(q) > 2 and "#" not in q[0] else l).strip()
            if not l: continue
            if (m := re.fullmatch(r"\[(\w+)\]", l)):
                if m[1] in L: raise Bad(f"{f} line {n}: {m[1]} twice")
                cur = L[m[1]] = []
            elif cur is None: raise Bad(f"{f} line {n}: text in front of the first [label]")
            else: cur.append(l)
    want = {l for v in dump(B, T).values() for l, _ in v}
    if set(L) != want: raise Bad(f"missing labels {sorted(want - set(L))}, unknown labels {sorted(set(L) - want)}")
    for l, x in L.items():
        try:
            old = B[l][4] if l in B else b""
            if l in at: o[l] = text_in(x, at[l]); assert (x[-1] == "continues") == (old[-1] == 0x2F), "the mark 'continues' must stay as it was"
            elif l in SCROLL: o[l] = scroll_in(x, old)
            elif l in ROOMS: o[l] = room_in(x, old)
            elif l.startswith("room_layouts"):
                o[l] = size(byte_in(x), 16, l)
                if max(o[l]) > 9: raise Bad("room layouts are 0-9")
            elif l in STRIPMAPS: o[l] = word_in(x, 0x200)
            elif l in STILL: o[l] = size(word_in(x, 0x600), 128, l)
            elif l == "stage_lengths": o[l] = size(word_in(x, 0x10000), 32, l)
            elif l == "map_strips":
                y = numbered(x); o[l] = b"".join(size(word_in([r], 0x600), 16, "strip") for r in y)
                if len(y) > 0x200: raise Bad("more than 200 strips")
            elif l == "blocks":
                co, tl, ty = bytearray(), bytearray(), bytearray(); y = numbered(x)
                for r in y:
                    p = r.split("|"); q = lambda s: bytes.fromhex(s.replace(" ", ""))
                    if len(p) != 3: raise Bad(f"need: colour | tiles | types: {r}")
                    co += size(q(p[0]), 1, "colour"); tl += size(q(p[1]), 16, "tiles"); ty += size(q(p[2]), 8, "types")
                n = len(B["block_tiles_400"][4]) // 16 + 0x400
                if not n <= len(y) <= 0x600: raise Bad(f"{len(y):X} blocks, must be {n:X}-600")
                o["block_tiles_000"], o["block_tiles_200"], o["block_tiles_400"] = bytes(tl[:0x2000]), bytes(tl[0x2000:0x4000]), bytes(tl[0x4000:]); k = 0x400 * 8
                o["block_colours"] = bytes(co) + B["block_colours"][4][len(co):]; o["block_types_000"] = bytes(ty[:k]); o["block_types_400"] = bytes(ty[k:]) + B["block_types_400"][4][len(ty) - k:]
            elif l == "maze_start_dirs":
                o[l] = size(byte_in(x), 3, l)
                if max(o[l]) > 3: raise Bad("directions are 0-3")
            elif l.startswith("maze_stage"): o[l] = b"".join(size(bytes.fromhex(r.replace(" ", "")), 64, "row of cells") for r in numbered(x)); size(o[l], 704, l)
            elif l == "hitpoints":
                if [r.split()[0] for r in x] != [n for n, _ in HITS]: raise Bad("the names and their order must stay as they were")
                for r in x:
                    p = r.split()
                    if len(p) != 4: raise Bad(f"need: name contact shot hits: {r}")
                    if int(p[3]) > 240 and int(p[3]) != B[p[0]][4][2]: raise Bad(f"{p[0]}: more than 240 hits, the difficulty added to it could pass 255")
                    o[p[0]] = bytes([num(p[1], 0, 127, p[0] + " contact"), num(p[2], 0, 127, p[0] + " shot"), num(p[3], 1, 255, p[0] + " hits")]) + B[p[0]][4][3:]
            elif l.startswith("palette_set_"):
                y = " ".join(x).split(); cl = colour_lists(B)
                if len(y) != 8 or any("colours_" + c not in cl for c in y): raise Bad("need 8 numbers of existing colour lists")
                o[l] = b"".join(B["colours_" + c][3].to_bytes(2, "big") for c in y)
            elif l.startswith("colours_"):
                y = [c.split(",") for c in " ".join(x).split()]
                if len(y) != 16 or any(len(c) != 3 for c in y): raise Bad("need 16 colours r,g,b")
                v = [[num(q, 0, 31, "colour value") for q in c] for c in y]; o[l] = b"".join((c[0] | c[1] << 5 | c[2] << 10).to_bytes(2, "big") for c in v)
            else: o[l] = size(byte_in(numbered(x)), len(old), l)
        except (Bad, AssertionError, ValueError) as e: raise Bad(f"[{l}] {e}")
    nb = len(o["block_tiles_400"]) // 16 + 0x400; ns = len(o["map_strips"]) // 16
    for l in STRIPMAPS:
        if max(words(o[l])) >= ns: raise Bad(f"[{l}] strip {max(words(o[l])):X} does not exist")
    for l in STILL + ["map_strips"]:
        if max(words(o[l])) >= max(nb, 0x450 if o[l] == B[l][4] else 0): raise Bad(f"[{l}] block {max(words(o[l])):X} does not exist")
    for s, l in ((0, "map_a_stage0"), (3, "map_a_stage3"), (6, "map_a_stage6"), (7, "map_a_stage7")):
        n = words(o["stage_lengths"])[2 * s + 1]
        if n // 32 >= len(o[l]) // 2: raise Bad(f"stage_lengths: stage {s} ends at {n:X}, but {l} has only {len(o[l]) // 2} strips")
    for k in (0, 1): maze(o, k)
    return o

def maze(o, k):
    """walk maze k (0 = stage 1, 1 = stage 4) as the players must: straight on while the byte is 3 or more, else to the open side (rules: C1F7, docs/mazes.md). Returns the plan"""
    c = o[("maze_stage1", "maze_stage4")[k]]; d = o["maze_start_dirs"][k]; x, y, n = 10, 0, 0; G = [["."] * 16 for _ in range(11)]; seen = set(); step = ((-1, 0), (1, 0), (0, 1), (0, -1)); side = ((3, 2), (2, 3), (0, 1), (1, 0)); st = (1, 4)[k]; lay = o[f"room_layouts_stage{st}"]
    while True:
        if not (0 <= x < 11 and 0 <= y < 16): raise Bad(f"maze of stage {st}: the way leaves the field after {n} rooms")
        if (x, y, d) in seen: raise Bad(f"maze of stage {st}: the way goes in a circle at x {x} y {y}")
        seen.add((x, y, d)); n += 1; v = c[(x * 16 + y) * 4 + d]; m = "S" if n == 1 else "^v><"[d]; nd = d
        if v == 0: raise Bad(f"maze of stage {st}: no room at x {x} y {y} in direction {d}")
        if v & 0x3F > 0x22: raise Bad(f"maze of stage {st}: picture {v & 0x3F:02X} at x {x} y {y} does not exist (0-22)")
        if v & 0x80:
            r = room_types(o, lay[y]); m = "B" if 0x11 in r else "C"
            if not {0x10, 0x11} & set(r): raise Bad(f"maze of stage {st}: core room at x {x} y {y}, but room_layout_{lay[y]} (row {y}) has no target of type 10 or 11")
        if v < 3:
            op = [q for q in side[d] if c[(x * 16 + y) * 4 + q] >= 3]
            if not op: raise Bad(f"maze of stage {st}: dead end at x {x} y {y}")
            nd = op[0]; m = "L" if nd == side[d][0] else "R"
        G[x][y] = m
        if m == "B": return n, ["".join(r) for r in G]
        d = nd; x += step[d][0]; y += step[d][1]
def room_types(o, i): b = o[f"room_layout_{i}"]; return [b[j] for j in range(0, len(b) - 1, 3)]
# ---------------------------------------------------------------- build
def build(out, D, fixes=None):
    if not re.fullmatch(r"roms_\w+", out): raise Bad("the set name must look like roms_NAME")
    B, T, secs, _ = load(); new = parse(B, T, D); ch = [l for l in new if new[l] != B[l][4]]; W = f"{ROOT}/runtime/edit/{out}"; shutil.rmtree(W, ignore_errors=True); shutil.copytree(SRC, W + "/main")
    grow = {}; ca = {B[l][3]: l for l in colour_lists(B)}
    for l in sorted(ch, key=lambda l: (B[l][0], -B[l][1])):
        f, a, e, _, old = B[l]; T[f][a:e] = [l] + [f"        FDB    {ca[w]}" for w in words(new[l])] if l.startswith("palette_set_") else [l] + [f"        FCB    {','.join(f'${v:02X}' for v in r)}" for r in rows(new[l], 16)]; s = next(i for i, x in enumerate(secs) if f in x); grow[s] = grow.get(s, 0) + len(new[l]) - len(old)
        print(f"  {l}: {len(old)} -> {len(new[l])} bytes")
    for s, k in grow.items():
        if not k: continue
        for f in secs[s]:                                        # the unused end of the bank: a FILL, or a block bN_free
            c = [(n, m) for n, l in enumerate(T[f]) if (m := re.match(r"(b\w_free)\s+FCB|\s+(FILL)\s+\$FF,(\d+)", l))]
            if c and not (s == len(secs) - 1 and f != "data_stage.asm"): break
        else: raise Bad(f"bank {s:X} has no unused end")
        n, m = c[0]
        if m[1]: have = len(B[m[1]][4]); e = n + 1; 
        else: have = int(m[3])
        if m[1]:
            while e < len(T[f]) and re.match(r"\s+FCB", T[f][e]): e += 1
        if have <= k: raise Bad(f"bank {s:X}: {k} bytes more than before, only {have} are free")
        T[f][n:e if m[1] else n + 1] = [f"{m[1] or '':7} FILL   $FF,{have - k}"]
    for f in T: open(f"{W}/main/{f}", "w").write("\n".join(T[f]))
    if fixes:
        r = subprocess.run([sys.executable, "-I", ROOT + "/tools/fix.py", out, fixes], env=dict(os.environ, SRC_MAIN=W + "/main"), capture_output=True, text=True)
        if r.returncode: raise Bad("tools/fix.py: " + r.stderr[-600:])
        print("  " + r.stdout.strip())
    else:
        sym = {}; img, _ = asm6809.assemble(W + "/main/main.asm", sym); img = bytearray(img); assert len(img) == 0x20000, hex(len(img))
        if ch: sums(img, sym["rom_checksums"])
        P = {"633i02.17a": img[:0x10000], "633m03.18a": img[0x10000:]}; os.makedirs(f"{ROOT}/runtime/{out}", exist_ok=True); diff = 0
        with zipfile.ZipFile(f"{ROOT}/contra.zip") as z, zipfile.ZipFile(f"{ROOT}/runtime/{out}/contra.zip", "w") as o:
            for n in z.namelist(): d = z.read(n); e = bytes(P.get(n, d)); diff += sum(p != q for p, q in zip(d, e)); o.writestr(n, e)
        print(f"  {diff} ROM bytes differ")
    print(f"runtime/{out}/contra.zip: {len(ch)} blocks changed.  Run: K_ROMS={out} tools/mame.sh lib.lua 60   or   mame contra -rompath runtime/{out}"); return ch
def sums(img, at):
    """the power-on test compares the byte sums of both ROMs with the first two words at rom_checksums; the third word is free and balances ROM 18A (as in tools/fix.py)"""
    a = at - 0x8000 + 0x18000; img[a:a + 2] = (sum(img[:0x10000]) & 0xFFFF).to_bytes(2, "big"); img[a + 2:a + 6] = bytes(4); rest = sum(img[0x10000:])
    for w in range(0x10000):
        x = (w - rest - (w >> 8) - (w & 255)) & 0xFFFF
        if x <= 510: break
    img[a + 2:a + 6] = bytes([w >> 8, w & 255, min(x, 255), x - min(x, 255)]); assert sum(img[0x10000:]) & 0xFFFF == w

# ---------------------------------------------------------------- pictures
def png(path, w, h, px):
    c = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + c(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + c(b"IDAT", zlib.compress(b"".join(b"\0" + bytes(px[y * w * 3:(y + 1) * w * 3]) for y in range(h)), 6)) + c(b"IEND", b""))
class Gfx:
    """Tiles as in references/mame_contra.cpp with the registers that all stages use (control 3 = B6, 4 = 00, 5 = E4, 6 = 00 for chip 1 and 10 for chip 2; recorded with tools/mame/vram.lua)"""
    def __init__(s, B, o):
        rd = lambda n: open(f"{ROOT}/roms/{n}", "rb").read(); s.g = [bytes(v for p in zip(rd(a), rd(b)) for v in p) for a, b in (("633e04.7d", "633e05.7f"), ("633e06.16d", "633e07.16f"))]
        s.prom = [rd("633e09.12g"), rd("633f11.20g")]; s.B = B; s.o = o; s.t = o["block_tiles_000"] + o["block_tiles_200"] + o["block_tiles_400"]; s.c = o["block_colours"]; s.cache = {}
    def palette(s, stage):
        at = {v[3]: s.o.get(k, v[4]) for k, v in s.B.items() if v[0].startswith("bank9")}; r = b"".join(at[p][:32] for p in words(at[words(s.B["palette_sets_stage"][4])[stage]])[:8])
        s.pal = []; s.cache = {}
        for i in range(128): v = r[2 * i] << 8 | r[2 * i + 1]; s.pal.append(tuple((v >> k & 31) * 255 // 31 for k in (0, 5, 10)))
    def tile(s, chip, code, attr):
        """8 lines (chip y) of 8 colours, None = transparent"""
        k = (chip, code, attr)
        if k not in s.cache:
            n = code | (attr >> 7) << 8 | (attr >> 3 & 15) << 9; d = s.g[chip][n * 32:n * 32 + 32]; L = []
            for y in range(8):
                q = [v for b in d[y * 4:y * 4 + 4] for v in (b >> 4, b & 15)]; L.append([None if chip == 0 and v == 0 else s.pal[(3 if chip else 1) << 4 | s.prom[chip][(attr & 7) << 4 | v] & 15] for v in q])
            s.cache[k] = L
        return s.cache[k]
    def block(s, img, W, chip, n, X, Y):
        """block n with its left upper corner at X, Y of the monitor picture (chip x = down, chip y = to the left)"""
        if n * 16 + 16 > len(s.t): return
        for i in range(16):
            t = s.tile(chip, s.t[n * 16 + i], s.c[n]); ox, oy = i % 4 * 8, i // 4 * 8
            for y in range(8):
                for x in range(8):
                    c = t[y][x]
                    if c: p = ((Y + ox + x) * W + X + 31 - oy - y) * 3; img[p:p + 3] = bytes(c)
GLYPH = dict(zip("0123456789ABCDEF", (("111", "101", "101", "101", "111"), ("010", "110", "010", "010", "111"), ("111", "001", "111", "100", "111"), ("111", "001", "111", "001", "111"), ("101", "101", "111", "001", "001"), ("111", "100", "111", "001", "111"), ("111", "100", "111", "101", "111"),
    ("111", "001", "010", "010", "010"), ("111", "101", "111", "101", "111"), ("111", "101", "111", "001", "111"), ("111", "101", "111", "101", "101"), ("110", "101", "110", "101", "110"), ("111", "100", "100", "100", "111"), ("110", "101", "101", "101", "110"), ("111", "100", "111", "100", "111"), ("111", "100", "111", "100", "100"))))
def label(img, W, H, x, y, s, col=(255, 255, 0)):
    w = 4 * 2 * len(s) + 2
    for j in range(14):
        for i in range(w):
            if 0 <= x + i < W and 0 <= y + j < H: p = ((y + j) * W + x + i) * 3; k, a = divmod(i - 2, 8); on = 0 <= i - 2 and a < 6 and 2 <= j < 12 and GLYPH[s[k]][(j - 2) // 2][a // 2] == "1"; img[p:p + 3] = bytes(col if on else (0, 0, 0))
def preview(D):
    B, T, _, _ = load(); o = parse(B, T, D); g = Gfx(B, o); P = D + "/preview"; os.makedirs(P, exist_ok=True); M = 16; ln = words(o["stage_lengths"]); done = []
    for st in (0, 6, 3, 7):
        g.palette(st)
        for lay in "ab":
            m = words(o[f"map_{lay}_stage{st}"]); n = min(len(m), ln[2 * st + 1] // 32 + 1) if lay == "a" else len(m); wide = st in (0, 6); W, H = (n * 32, 256 + M) if wide else (256 + 3 * M, n * 32); img = bytearray(b"\x30\x00\x30" * (W * H))
            for i, sn in enumerate(m[:n]):
                for k, b in enumerate(words(o["map_strips"][sn * 16:sn * 16 + 16])): g.block(img, W, lay == "b", b, *((i * 32, k * 32) if wide else (224 - k * 32, H - 32 - i * 32)))
                label(img, W, H, *((i * 32, 258) if wide else (258, H - 32 - i * 32)), f"{sn:03X}", (255, 255, 255))
            if lay == "a" and st != 7:
                e = o[f"enemy_list_stage{st}"]
                for i in range(0, len(e) - 4, 4): d = e[i] << 8 | e[i + 1]; label(img, W, H, *((d - 26, e[i + 2]) if wide else (238 - e[i + 2], H - d - 8)), f"{e[i + 3]:02X}")
            png(f"{P}/stage{st}_{lay}.png", W, H, img); done.append(f"stage{st}_{lay}.png")
    for st in (2, 5):
        g.palette(st); W = H = 256; img = bytearray(W * H * 3)
        for lay in "ab":                                         # still stages: a = chip 2 (behind), b = chip 1
            for i, b in enumerate(words(o[f"map_{lay}_stage{st}"])): g.block(img, W, lay == "a", b, 224 - i % 8 * 32, i // 8 * 32)
        e = o[f"enemy_list_stage{st}"]
        for i in range(0, len(e) - 1, 3): label(img, W, H, 238 - e[i + 1], e[i + 2], f"{e[i]:02X}")
        png(f"{P}/stage{st}.png", W, H, img); done.append(f"stage{st}.png")
    for k in (0, 1): n, G = maze(o, k); print(f"maze of stage {(1, 4)[k]}: {n} rooms (x down, y to the right; S start, C core, B last room, L / R corner)\n   " + "\n   ".join(G))
    print(P + ":", *done)

# ---------------------------------------------------------------- check
def check():
    import tempfile; os.makedirs(ROOT + "/runtime/edit", exist_ok=True)
    B, T, _, _ = load(); ok = True
    with tempfile.TemporaryDirectory(dir=ROOT + "/runtime/edit") as D:
        write(dump(B, T), D); o = parse(B, T, D); bad = [l for l in o if o[l] != B[l][4]]; print("round trip:", len(o), "blocks,", sum(map(len, o.values())), "bytes,", "IDENTICAL" if not bad else bad); ok &= not bad
    g = Gfx(B, o)
    for st in range(7):
        f = f"{ROOT}/analysis/evidence/vram/vram_st{st}.bin"
        if not os.path.exists(f): continue
        d = open(f, "rb").read(); r = d[16:272]; pal = d[272:528]; g.palette(min(st, 7)); mine = g.pal
        hw = [tuple((pal[2 * i + 1] << 8 | pal[2 * i]) >> k & 31 for k in (0, 5, 10)) for i in range(128)]; hw = [tuple(x * 255 // 31 for x in c) for c in hw]
        same = sum(x == y for x, y in zip(hw, mine)); t = ""
        if st in (0, 3, 2, 5, 6) and r[0xC6] == st:
            for lay in "ab":
                chip = (lay == "b") != (st in (2, 5)); v = d[528 + (0x1000 if chip else 0):][:0x800]
                n = hit = 0; m = words(o[f"map_{lay}_stage{st}"]); bs = {bytes(o_t[16 * b + i * 4:16 * b + i * 4 + 4]) + bytes([o["block_colours"][b]]) for o_t in [g.t] for b in {x for s in m for x in (words(o["map_strips"][s * 16:s * 16 + 16]) if st in (0, 3, 6) else [s])} for i in range(4)}
                for y in range(32):
                    for x in range(8): n += 1; hit += v[0x400 + y * 32 + x * 4:0x404 + y * 32 + x * 4] + v[y * 32 + x * 4:y * 32 + x * 4 + 1] in bs
                if st in (2, 5): e = sum(v[0x400 + (i % 8 * 4 + j) * 32 + i // 8 * 4 + k] == g.t[16 * b + j * 4 + k] for i, b in enumerate(m) for j in range(4) for k in range(4)); t += f" ({e} of 1024 tiles at the right place)"
                t += f", map {lay}: {hit} of {n} block lines on the screen found"
        print(f"stage {st}: {same} of 128 colours equal{t}")
    return ok
def write(F, D):
    os.makedirs(D, exist_ok=True)
    for f, v in F.items(): open(f"{D}/{f}", "w").write("".join(f"# {l}\n" for l in HEAD[f].split("\n")) + "".join(f"\n[{l}]\n" + "\n".join(x) + "\n" for l, x in v))
def main():
    a = sys.argv[1:]; force = "--force" in a; a = [x for x in a if x != "--force"]; fx = None
    if "--fixes" in a: i = a.index("--fixes"); fx = a[i + 1]; del a[i:i + 2]
    try:
        if a[:1] == ["extract"]:
            D = a[1] if len(a) > 1 else ROOT + "/edit"; B, T, _, _ = load(); F = dump(B, T)
            old = [f for f in F if os.path.exists(f"{D}/{f}")]
            if old and not force: raise Bad(f"{D} already has {', '.join(old)}; --force overwrites your changes")
            write(F, D); print(D + ":", *F)
        elif a[:1] == ["build"] and len(a) > 1: build(a[1], a[2] if len(a) > 2 else ROOT + "/edit", fx)
        elif a[:1] == ["preview"]: preview(a[1] if len(a) > 1 else ROOT + "/edit")
        elif a == ["check"]: sys.exit(0 if check() else 1)
        else: sys.exit(__doc__)
    except Bad as e: sys.exit(f"error: {e}")
if __name__ == "__main__": main()
