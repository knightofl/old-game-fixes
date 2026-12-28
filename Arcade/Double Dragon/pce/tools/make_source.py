#!/usr/bin/env python3
"""Write pce/src: the complete commented source of the port as a folder of its own. sh pce/src/build.sh assembles it with ca65 / ld65 alone
(no translator, no arcade ROM files) and compares the checksum. usage: python3 -I pce/tools/build.py; python3 -I pce/tools/make_source.py"""
import hashlib, os, re, shutil, struct, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ROOT = os.path.dirname(P); sys.path[:0] = [ROOT + "/tools", P + "/tools"]
import gen, sndlib  # noqa: E402
G, A, OUT = P + "/gen", P + "/asm", P + "/src"; rom = open(P + "/build/ddragon.pce", "rb").read(); g = gen.Gen("main")
NOTE = {"effect_end": " (the player of the port never had this one)", "lost_command": " (the port keeps the commands in a ring buffer anyway)", "drum_track": " (`fx_off` in `sound.asm`)"}
FIXED = os.path.exists(ROOT + "/bugfix.mark")
rdt = lambda p: re.sub(r"^\.ifdef FIXED\n(.*?)^\.else\n(.*?)^\.endif\n", r"\1" if FIXED else r"\2", open(p, encoding="utf-8").read(), flags=re.S | re.M); rdb = lambda n: open(f"{G}/{n}.bin", "rb").read()
shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT + "/gfx"); files = {}
def put(name, text, title=None):
    os.makedirs(os.path.dirname(f"{OUT}/{name}"), exist_ok=True); assert name not in files, name; files[name] = 1
    text = "\n".join(l.rstrip() for l in ("" if title is None else f"; {title}\n\n").__add__(text.strip("\n")).split("\n")) + "\n"
    open(f"{OUT}/{name}", "w", encoding="utf-8").write(re.sub(r"\n{3,}", "\n\n", text))
def names(t):                                               # comments that speak of files of pce/asm and pce/tools
    for a, b in (("in native.s", "in video/start.asm"), ("native.s:", "video/map.asm:"), ("pce/tools/make_gfx.py", "README.md"), (" by make_gfx.py", " when the data was made"), ("(make_gfx.py)", "(see README.md)"), ("see build.py", "see rom_gfx.asm")): t = t.replace(a, b)
    return t

# ---------------------------------------------------------------- hand written files
sections = [("start", "start"), ("frame hand-over", "frame"), ("palettes", "palettes"), ("clears", "clears"), ("pages of text", "text_pages"), ("title picture", "title"), ("sprites", "sprites"),
            ("text over the map", "text_sprites"), ("map", "map"), ("staff roll", "staff_roll"), ("data", "data"), ("keys", "keys")]
nat = re.split(r"^(?=; -{20,} )", names(rdt(A + "/native.s")), flags=re.M); assert len(nat) == len(sections) + 1; vid = []
for (t, n), body in zip(sections, nat[1:]):
    head, body = body.split("\n", 1); head = head.lstrip("; -"); assert head.startswith(t), (head, t)
    put(f"video/{n}.asm", re.sub(r'\.incbin "', '.incbin "gfx/', body), "Video, hand written - " + head); vid.append(n)
s = names(rdt(A + "/snd.s")).replace('.include "snd.inc"', '; tables S_... and I_...: rom_sound.asm'); put("sound.asm", s)
put("hw.inc", rdt(A + "/hw.inc")); put("gfx.inc", "; Numbers that belong to the files in gfx/\n" + names(rdt(G + "/gfx.inc")))
k = names(rdt(A + "/main.s"))
for a, b in (('.include "syms.inc"', '.include "ram.inc"'), ('.include "thunks.inc"', '.include "far_calls.asm"'), ('.include "snd.s"', '.include "sound.asm"'), ('"cellhdr.bin"', '"gfx/cellhdr.bin"'), ('.include "tables.inc"', '.include "tables.asm"')):
    assert a in k, a; k = k.replace(a, b)
k = re.sub(r'^ +\.include "native\.s".*$', "".join(f'        .include "video/{n}.asm"\n' for n in vid).rstrip(), k, flags=re.M)

# ---------------------------------------------------------------- translated game, one folder per segment
game = rdt(G + "/game.inc"); inc = []; segs = re.split(r'^\s*\.segment "(CODE\d)"\n', game, flags=re.M); src_of = {}
for sg, body in zip(segs[1::2], segs[2::2]):
    seen = {}; inc += ["", f'        .segment "{sg}"             ; bank {4 + 2 * int(sg[4:])}-{5 + 2 * int(sg[4:])} at $A000-$DFFF']
    parts = re.split(r"^;@file (\w+)\n", body, flags=re.M); assert not parts[0].strip()
    for n, t in zip(parts[1::2], parts[2::2]):
        seen[n] = seen.get(n, 0) + 1; f = f"{sg.lower()}/{n}{'_%d' % seen[n] if seen[n] > 1 else ''}.asm"
        ad = re.findall(r"^\s+; ((?:b\d:)?[0-9A-F]{4}) ", t, re.M)
        put(f, t, f"{sg}: translated from the arcade code {ad[0]} - {ad[-1]}" if ad else f"{sg}: jump tables"); inc.append(f'        .include "{f}"')
        for l in re.findall(r"^(\w+):", t, re.M): src_of.setdefault(l, f)
assert '.include "game.inc"' in k; k = re.sub(r'^ +\.include "game\.inc".*$', "; The translated game: every 6809 instruction stands as a comment above the HuC6280 code that replaces it" + "\n".join(inc), k, flags=re.M)

# ---------------------------------------------------------------- arcade ROM banks 0-5
labels = set(); INS = b"INSERT COIN"; arc = []; ndata = ncode = 0
by = lambda d: "        .byte " + ",".join(f"${x:02X}" for x in d)
allrefs = set()
for b in range(6):
    L = []; run = []
    def flush():
        global ncode
        if not run: return
        a, e = run[0][0], run[-1][0] + run[-1][1]; d = g.bytes((b, a), e - a); ns = [g.name[b, x] for x, *_ in run if (b, x) in g.name and not re.search(r"loc_[0-9A-F]{4}$", g.name[b, x])]
        L.append(""); txt = f"6809 code {a:04X}-{e - 1:04X}, not run" + (": " + ", ".join(f"{n} ({src_of[n]})" if n in src_of else n for n in ns) if ns else "")
        while txt:                                          # wrap
            c = txt if len(txt) <= 150 else txt[:txt.rfind(" ", 0, 150)]; L.append("; " + c); txt = txt[len(c):].strip()
        L.extend(by(d[i:i + 16]) for i in range(0, len(d), 16)); ncode += len(d); run.clear(); L.append("")
    for ln in g.lines[b]:
        a, n, kind = ln; key = (b, a)
        if kind == "code": run.append(ln); continue
        flush(); d = g.bytes(key, n); ndata += n
        if key in g.notes.header: L += [""] + [f"; {g.fix(h)}".rstrip() for h in g.notes.header[key]]
        if key in g.name: L.append(g.name[key] + ":"); labels.add(g.name[key])
        com = g.fix(g.notes.comment[key]) if key in g.notes.comment else ""
        if b == 5 and a <= 0x61D4 < a + n:
            i = 0x61D4 - a; assert d[i:i + 11] == INS, (hex(a), d); d = d[:i] + b" PUSH RUN! " + d[i + 11:]; com = (com + "  " if com else "") + '(arcade: "INSERT COIN")'
        if kind == "ptr":
            t = g.space(g.word(key), g.ptr[key][1]); nm = g.name.get(t)
            if nm and t[0] == b and t not in g.ins: x = f"        .dbyt {nm}"
            else: x = f"        .dbyt ${g.word(key):04X}"; com = (f"{nm}  " if nm else "") + com
        elif kind == "fdb": x = "        .dbyt " + ",".join(f"${d[i] << 8 | d[i + 1]:04X}" for i in range(0, n, 2))
        elif kind == "fill": x = f"        .res {n},${d[0]:02X}"
        elif kind == "str" and all(32 <= c < 127 and c != 34 for c in d): x = f'        .byte "{d.decode()}"'
        else: x = by(d)
        L.append(x.ljust(40) + f" ; {a:04X}" + (f"  {com}" if com.strip() else ""))
    flush(); f = f"arcade_rom/bank{b}.asm"; arc.append(f)
    put(f, f'        .segment "ARC{b}"\n\n' + "\n".join(L), f"Bank {b} of the arcade ROM ($4000-$7FFF), HuCard banks {16 + 2 * b}-{17 + 2 * b}. The game reads tables and data here at their old addresses; words are high byte first.\n"
        "; The 6809 code between them is never run. It stays because some routines of the original read behind the end of a table.")

# ---------------------------------------------------------------- symbols and tables
code = "\n".join(rdt(f"{OUT}/{f}") for f in files if f.endswith(".asm")) + k + rdt(G + "/tables.inc"); code = re.sub(r";.*", "", code); words = set(re.findall(r"\b\w+\b", code)); R = ["; Variables of the arcade program at their old addresses. The RAM of the PC Engine starts at $2000 (direct page and stack must be there);\n; the same RAM is seen at $0000. name+R (R = $2000) is used by hand written code while the hardware registers cover $0000.", "; The variables of the port itself are in ddragon.asm, sound.asm and video/data.asm.", ""]
addr = {}
for a in range(0x4000):
    n = g.ram_sym(a)
    if a in g.notes.ram: addr[n] = a
miss = []
for l in rdt(G + "/syms.inc").split("\n"):
    if not l: continue
    n, v = l.split(" = "); v = int(v[1:], 16) if v[0] == "$" else 0
    if n in labels: continue
    if v == 0 and n not in addr:
        if n in words: miss.append(n)
        continue
    assert v < 0x4000, l; c = g.notes.ramc.get(addr.get(n, -1), "")
    R.append(f"{n:24}= ${v:04X}" + (f"   ; {g.fix(c)}" if c else ""))
if miss: R += ["", "; Jump tables of the arcade. The port has its own (T_..., jump_tables.asm): the value loaded here is not used"] + [f"{n} = 0" for n in miss]
put("ram.inc", "\n".join(R))
put("tables.asm", rdt(G + "/tables.inc"), "Tables of the fixed arcade ROM ($8000-$FFFF), HuCard bank 1 at $8000. The number behind a line is the arcade address. Words are high byte first.")
th = rdt(G + "/thunks.inc"); i = th.index("        ldy #0\n"); i = th.rindex("\n", 0, th.rindex("\n", 0, i)) + 1; j = th.index("fs_lo:"); tb = re.split(r"\n(?=fs_)", th[j:].strip()); T = ""
for t, c in zip(tb, ("Addresses of these routines, low bytes", "high bytes", "and their banks")): n, v = t.split(".byte "); v = v.split(", "); T += f"; {c}\n{n.strip()}\n" + "".join("        .byte " + ", ".join(v[q:q + 6]) + "\n" for q in range(0, len(v), 6))
put("far_calls.asm", th[:i] + "\n; Rarely used routines: Y = number in the tables below, far_small does the call\n" + th[i:j] + "\n" + T, "Calls from one code segment into another. far_s_NAME: routine of the game, far_n_NAME: hand written routine.\n; Often used ones have their own copy of the bank switching (macro farcall in hw.inc)")

# ---------------------------------------------------------------- sound data, decoded
snd = rdb("sound"); lab = {n: int(v, 16) for n, v in re.findall(r"^(\w+) = \$(\w+)", rdt(G + "/snd.inc"), re.M)}; labels_s = sorted(lab, key=lab.get); D = snd[0x4000:]
KC = next(a for (b, a), n in gen.Gen("sound").name.items() if n == "snd_key_codes"); ST = {0: 1, 1: 2, 2: 3, 4: 4, 5: 5, 6: 6, 8: 7, 9: 8, 10: 9, 12: 10, 13: 11, 14: 12}; NN = "C C# D D# E F F# G G# A A# B".split()
def pitch(n):
    if n > 0x5F: return "?"
    c = sndlib.b(KC + n); s = ST.get(c & 15, 12); return f"{NN[s % 12]}{(c >> 4) + s // 12}"
NV = lab["I_LVL"] - lab["I_TR"]; bk = {}; I_ = lambda a, bank=2: (snd[a - 0x4000 + 0x4000] if bank == 2 else snd[(a - 0x6000) + 0x2000 * bank])
CMD = {0x80: "mark A: loop A starts here", 0x81: "mark B: loop B starts here", 0x82: "back to mark A, {} passes in all", 0x83: "back to mark B, {} passes in all", 0x84: "voice {}", 0x85: "level {}", 0x86: "transpose by {} more", 0x87: "end of the track", 0x88: "gate time, value {}", 0x89: "velocity {}"}
def track(a, bank):
    o = []; p = a
    while True:
        c = I_(p, bank); n = 1 if c in (0x80, 0x81, 0x87) else 2; v = I_(p + 1, bank) if n == 2 else 0
        if c < 0x80: t = f"{'rest' if c == 0 else 'note ' + pitch(c)}, {v or 8} ticks"
        else: t = CMD[c].format(v - 256 if c == 0x86 and v > 127 else v)
        o.append((f"        .byte ${c:02X}" + (f",${v:02X}" if n == 2 else "")).ljust(32) + "; " + t); p += n
        if c == 0x87: return o, p
rows = {}                                                  # (bank, address) -> (lines, end)
for s in range(20):
    h = struct.unpack_from("<H", D, 2 * s)[0]
    if not h: continue
    n = I_(h); tr = (n & 0x7F) if not n & 0x80 else 1; bank = D[lab["S_SBANK"] - 0x4000 + s]; o = [f"H_{s:02X}:", f"        .byte ${n:02X},{I_(h + 1)}".ljust(32) + f"; {tr} track{'s' * (tr > 1)}{', effect' if n & 0x80 else ''}, {I_(h + 1)} timer periods per tick"]
    for q in range(tr):
        a = I_(h + 2 + 3 * q) | I_(h + 3 + 3 * q) << 8; v = I_(h + 4 + 3 * q); bb = 2 if a < 0x6000 else bank; o += [f"        .word T_{s:02X}_{q}".ljust(32) + f"; track {q}", f"        .byte {v}".ljust(32) + "; its voice"]
        if (bb, a) not in rows: l, e = track(a, bb); rows[bb, a] = (["", f"; Command {s:02X}, track {q}", f"T_{s:02X}_{q}:"] + l, e)
        else: rows[bb, a][0].insert(2, f"T_{s:02X}_{q}:")
    rows[2, h] = (["", f"; Command {s:02X}: header"] + o, h + 2 + 3 * tr)
DOC = dict(S_SONGS="Header of each song or effect, by command number; 0 = not in the HuCard", S_PERLO="Period of the PSG for the notes -36 to 159: 3579545 / (32 x frequency). Low bytes", S_PERHI="High bytes",
           S_CURVE="Velocity curves 1-7 of the arcade sound program, 32 steps each: part of the level", I_TR=f"The {NV} voices, one table per property, made from the FM voices of the arcade. Transposing in half tones", I_LVL="Level of the arcade voice", I_CUR="Velocity curve, 0 = none",
           I_K="Loudness", I_WAVE="Number of the wave", I_RELL="Release: attenuation per frame, 1/256 of 1.5 dB. Low bytes", I_RELH="High bytes", I_NOISE="0 = tone, else b7 and the noise frequency", I_SEMI="Added to the note: octave of the wave, and 36 for the period table",
           S_ENV="Envelopes: pairs of attenuation (1.5 dB steps) and frames; 0 frames = hold", I_ENVL="First envelope pair of each voice: low bytes", I_ENVH="High bytes", S_WAVE="Waves of 32 values, 0-31", S_SBANK="Music bank (0, 1) of each song",
           S_SMPB="Samples 80-9A: bank, counted from SNDBANK", S_SMPL="Address in the window at $6000, low bytes", S_SMPH="High bytes")
end = lab["S_SMPH"] + 27
def dump(bank, lo, hi):
    o = []; a = lo; raw = 0
    at = {v: n for n, v in lab.items()} if bank == 2 else {}
    while a < hi:
        if (bank, a) in rows: l, a = rows[bank, a]; o += l; continue
        if a in at:
            n = at[a]; nx = min([v for v in list(at) + [x for q, x in rows if q == bank] + [hi] if v > a]); d = snd[a:nx]; w = {"S_CURVE": 32, "S_WAVE": 32, "S_ENV": 2}.get(n, 16); o += ["", "; " + DOC[n], n + ":"]
            if n == "S_SONGS": o += [f"        .word {'H_%02X' % i if struct.unpack_from('<H', d, 2 * i)[0] else '0'}".ljust(32) + f"; {i:02X}" for i in range(20)]
            elif n == "S_ENV":
                e0 = {snd[lab["I_ENVL"] + i] | snd[lab["I_ENVH"] + i] << 8: 0 for i in range(NV)}
                for i in range(NV): q = snd[lab["I_ENVL"] + i] | snd[lab["I_ENVH"] + i] << 8; e0[q] = f"{e0[q]}, {i}" if e0[q] != 0 else str(i)
                q = sorted(e0) + [nx]
                for x, y in zip(q, q[1:]): z = snd[x:y]; o.append(f"; voice {e0[x]}"); o += ["        .byte " + ", ".join(f"{z[i]},{z[i + 1]}" for i in range(r, min(r + 24, len(z)), 2)) for r in range(0, len(z), 24)]
            else: o += ["        .byte " + ",".join((f"{x:2}" if n == "S_WAVE" else f"${x:02X}") for x in d[i:i + w]) + (f"  ; {'wave' if n == 'S_WAVE' else 'curve'} {i // 32 + (n == 'S_CURVE')}" if w == 32 else "") for i in range(0, len(d), w)]
            a = nx; continue
        sys.exit(f"sound byte without meaning {bank}:{a:04X}")
    return "\n".join(o)
m = []
for b in (0, 1):
    e = max(e for (q, a), (l, e) in rows.items() if q == b); m.append(f'        .segment "MUSIC{b}"             ; seen at $6000\n' + dump(b, 0x6000, e))
open(OUT + "/gfx/samples.bin", "wb").write(snd[end:]); os.makedirs(OUT + "/snd"); shutil.move(OUT + "/gfx/samples.bin", OUT + "/snd/samples.bin")
put("rom_sound.asm", "\n\n".join(m) + '\n\n        .segment "SOUND"              ; seen at $4000\n' + dump(2, 0x4000, end) + '\n\n; 27 samples, 3496 values per second, two per byte (low digit first), a byte 0 ends each. They go on through the next banks\n        .incbin "snd/samples.bin"',
    "Sound data. Songs and effects are the note data of the arcade sound ROM; only the voice pointers have become numbers.\n; An event is a note (01-7F) or rest (00) with its length in ticks, or a command 80-89 for the track. Note names are before transposing:\n; the transpose value of the voice is added when the note is played.")

# ---------------------------------------------------------------- pictures
for n in "bg_tab bg_idx bg_pat cellix cells cellhdr pose posetab font fontidx title_pat title_spr title_map title_sat screens palsets palrows credits".split(): shutil.copy(f"{G}/{n}.bin", OUT + "/gfx/")
sz = lambda n: len(rdb(n))
put("rom_gfx.asm", f"""        .segment "BGTAB"                ; seen at $4000
; 2048 bytes: first id of each arcade tile, low byte. 2048 bytes: high byte, b7 = this id is the mirrored tile, b6 = the next id is the other form.
; {sz('bg_tab') - 4096} bytes: VRAM slot of each id
        .incbin "gfx/bg_tab.bin"

        .segment "BGIDX"                ; three banks, seen at $4000
; 8 bytes per id: numbers of its four 8 x 8 patterns (words): top left, top right, bottom left, bottom right. From offset $5000 on: one byte per id,
; its place among the tiles that share the slot + 1; map_tile compares it with slot_k to see whether the tile is in the VRAM
        .incbin "gfx/bg_idx.bin"

        .segment "BGPAT"                ; seen at $4000, 256 patterns per bank
; Patterns of the background, 32 bytes each in the format of the VDC (planes 0 / 1 of the 8 lines, then planes 2 / 3)
        .incbin "gfx/bg_pat.bin"

        .segment "CELLIX"
; Position of each 16 x 16 sprite cell in units of 8 bytes: 3584 low bytes, then the high bytes
        .incbin "gfx/cellix.bin"

        .segment "CELLS"
; Sprite cells: planes 0-3 one after the other, 2 bytes per line, without the empty lines at the top and bottom (cellhdr.bin tells which)
        .incbin "gfx/cells.bin"

        .segment "POSES"
; Records of the poses: number of blocks, number of sprites; 4 cell numbers (words, $FFFF = none) per block; per sprite 6 bytes: place in the blocks * 2,
; size and mirroring (b0 32 wide, b3 mirrored, b4 32 high), palette 0-2, line, x offset, x offset when the pose is mirrored. Addresses: posetab.bin
        .incbin "gfx/pose.bin"

        .segment "FONT"
; Different characters of the arcade font, 32 bytes each
        .incbin "gfx/font.bin"
        .res $4C00-{sz('font')},$FF
; Character 0-1023 -> pattern: 1024 low bytes, 1024 high bytes (fontidx_lo, fontidx_hi)
        .incbin "gfx/fontidx.bin"

        .segment "TITLE"
; Title page: patterns of the dragon
        .incbin "gfx/title_pat.bin"
        .res $2800-{sz('title_pat')},$FF
; Letters: sprites of 32 x 32, 512 bytes each
        .incbin "gfx/title_spr.bin"
        .res $3E00-{sz('title_spr')},$FF
; Map of the dragon: 32 rows of 30 words
        .incbin "gfx/title_map.bin"
""", "Pictures. All of them were made from the arcade ROMs; sizes and numbers: gfx.inc")

# ---------------------------------------------------------------- top file, linker file, build script
k = k.rstrip("\n") + '\n\n; Data of the arcade ROM, pictures and sound\n' + "".join(f'        .include "{f}"\n' for f in arc) + '        .include "rom_gfx.asm"\n        .include "rom_sound.asm"\n'
first = k.split("\n"); put("ddragon.asm", k)
cfg = rdt(P + "/build/pce.cfg"); m1, rest = cfg.split("\n}\nSEGMENTS {"); s1, sy = rest.split("\n}\nSYMBOLS"); bank = {n: int(v) for n, v in re.findall(r"(\w+): type=export,value=(\d+)", sy)}
R2 = [(f"ARC{b}", 0x4000, 2, bank["ARCBANK"] + 2 * b) for b in range(6)] + [("BGTAB", 0x4000, 1, bank["BGTAB"]), ("BGIDX", 0x4000, 3, bank["BGIDX"])]
def upto(n, sym, nxt): return (n, 0x4000, bank[nxt] - bank[sym], bank[sym])
R2 += [upto("BGPAT", "BGBANK", "CELLIX"), upto("CELLIX", "CELLIX", "CELLBANK"), upto("CELLS", "CELLBANK", "POSEBANK"), upto("POSES", "POSEBANK", "FONTBANK"), upto("FONT", "FONTBANK", "TITLEBANK"), upto("TITLE", "TITLEBANK", "SNDBANK"),
       ("MUSIC0", 0x6000, 1, bank["SNDBANK"]), ("MUSIC1", 0x6000, 1, bank["SNDBANK"] + 1), ("SOUND", 0x4000, 126 - bank["SNDBANK"], bank["SNDBANK"] + 2)]
q = 16
for n, _, c, b in R2: assert b == q, (n, b, q); q += c
assert q == 128
cfg = "# HuCard of 1 MB: 128 banks of 8 KB in this order\n" + m1.replace("MEMORY {", "MEMORY {\n# RAM: zero page of the kernel, three gaps the arcade program does not use\n").replace("\n B0:", "\n# bank 0 kernel, 1 tables, 2-3 hand written code, 4-15 translated game\n B0:") + "\n# 16-127 data: start = address of the window it is seen in\n" + "\n".join(f" M_{n}: start=${s:04X},size=${c * 0x2000:X},file=%O,fill=yes,fillval=$FF;  # bank {b}" for n, s, c, b in R2) + "\n}\nSEGMENTS {" + s1 + "\n" + "\n".join(f" {n}: load=M_{n},type=ro;" for n, *_ in R2) + "\n}\n# bank numbers\nSYMBOLS" + sy.replace("; ", ";\n ")
put("ddragon.cfg", cfg)
NAME = "ddragon_fixed" if FIXED else "ddragon"
put("build.sh", """#!/bin/sh
# assembles @.pce in this folder (ca65 and ld65 of cc65) and compares its checksum with the finished ROM
cd "$(dirname "$0")" || exit 1
ca65 -g -o ddragon.o ddragon.asm && ld65 -C ddragon.cfg -o @.pce -m ddragon.map -Ln ddragon.lbl ddragon.o && rm ddragon.o || exit 1
shasum -a 256 -c @.sha256
""".replace("@", NAME)); os.chmod(OUT + "/build.sh", 0o755)
open(f"{OUT}/{NAME}.sha256", "w").write(hashlib.sha256(rom).hexdigest() + f"  {NAME}.pce\n")
rm = rdt(P + "/tools/src_readme.txt")
if FIXED:                                                   # list of the corrections, from tools/bugfix.py
    t = rdt(ROOT + "/tools/bugfix.py"); ns = {}; exec(t[t.index("FIX = {"):t.index("P = [")], ns)
    rm = rm.replace("complete source\n", "source of the version with corrected bugs\n", 1).replace("ddragon.pce", "ddragon_fixed.pce").replace("The folder is written by `pce/tools/make_source.py`", "The folder is written by `fixed/pce/tools/make_source.py`").replace("arcade source `src/main`", "arcade source `fixed/src/main`").replace("in `src/main`", "in `fixed/src/main`") + "\n## Corrected bugs of the arcade game\nThe places are marked `FIX name` in the source. Reasons: `analysis/BUGS.md`.\n" + "".join(f"- `{n}`: {f[1].replace('sound: ', '')}{NOTE.get(n, '')}\n" for n, f in ns["FIX"].items() if f[0] == "+")
open(OUT + "/README.md", "w", encoding="utf-8").write(rm)
r = subprocess.run(["sh", OUT + "/build.sh"], capture_output=True, text=True, cwd="/"); print((r.stdout + r.stderr)[:3000])
new = open(f"{OUT}/{NAME}.pce", "rb").read() if r.returncode in (0, 1) and os.path.exists(f"{OUT}/{NAME}.pce") else b""
df = [i for i in range(min(len(new), len(rom))) if new[i] != rom[i]]
print(len(files), "files; arcade banks: data", ndata, "code", ncode, "bytes; unneeded tables named in the code:", miss, "| identical:", new == rom, len(new), [hex(x) for x in df[:8]]); sys.exit(new != rom)
