#!/usr/bin/env python3
"""Build the Korean version:  python3 -I build.py  ->  build/hinotori-kr.rom (256KB, Konami mapper) and .ips

The sources in disassembly-source/ are not changed: they are copied to build/src and patched there.
Bank 6 gets a small stub in its unused area; glyphs and text live in the new bank 16.  Glyphs are loaded into
the game's kana tile cells (codes 60h-ADh) for one message or ending page at a time.
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
SRC = ROOT / "disassembly-source"
FONT = ROOT / "references" / "galmuri" / "Galmuri7.bdf"
ORIGINAL = ROOT / "Hinotori - Houou Hen (Japan).rom"
sys.path.insert(0, str(HERE))
import translation  # noqa: E402

SLOTS = 0xAE - 0x60             # draw codes 60h-ADh
BLANK = 0x5B                    # a blank tile of the game's font
PICTURE = {"転": 0x06, "生": 0x07, "斬": 0x08, "凶": 0x09, "邪": 0x0A, "狂": 0x0B, "武": 0x0C, "怒": 0x0D,
           "天": 0x16, "空": 0x17, "水": 0x18, "明": 0x19, "充": 0x1A, "鬼": 0x1B}
LATIN = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"      # draw codes 41h-5Ah, already in the font


def load_font():
    """{character: 8 rows of 8 bits} from the BDF."""
    glyphs = {}
    code = box = rows = None
    for line in FONT.read_text(encoding="utf-8").split("\n"):
        f = line.split()
        if not f:
            continue
        if f[0] == "ENCODING":
            code = int(f[1])
        elif f[0] == "BBX":
            box = [int(v) for v in f[1:5]]
        elif f[0] == "BITMAP":
            rows = []
        elif f[0] == "ENDCHAR":
            glyphs[code] = (box, rows)
            rows = None
        elif rows is not None:
            rows.append(int(f[0], 16) >> (len(f[0]) * 4 - 8) if len(f[0]) >= 2 else int(f[0], 16) << 4)
    return glyphs


BDF = load_font()


def glyph(ch):
    (w, h, x, y), rows = BDF[ord(ch)]
    assert w + max(x, 0) <= 8 and h <= 8, (ch, w, h)
    top = max(0, min(8 - h, 8 - h - y))           # baseline on the bottom row; descenders move up
    out = [0] * 8
    for i, bits in enumerate(rows):
        out[top + i] = bits >> max(x, 0) & 0xFF
    return out


class Page:
    """One screenful: allocates a slot to each different character."""

    def __init__(self):
        self.chars = []

    def code(self, ch):
        if ch not in self.chars:
            self.chars.append(ch)
            assert len(self.chars) <= SLOTS, "too many different characters on one page"
        return 0x60 + self.chars.index(ch)

    def font(self):
        return [len(self.chars)] + [b for c in self.chars for b in glyph(c)]


def tokens(line):
    return re.findall(r"\{(.)\}|(.)", line)


def width(line):
    return sum(2 if pic else 1 for pic, _ in tokens(line))


def original_length(index):
    """Characters the original types for this message: one per step, whatever it is."""
    rom = ORIGINAL.read_bytes()

    def word(a):
        o = 6 * 0x2000 + a - 0xA000
        return rom[o] | rom[o + 1] << 8

    def expand(a):
        o, n = 6 * 0x2000 + a - 0xA000, 0
        while rom[o] != 0xFF:
            if 0xC0 <= rom[o] <= 0xD2:
                n += expand(word(0xBD9E + 2 * (rom[o] - 0xC0)))
            elif rom[o] not in (0x7E, 0x7F):
                n += 1
            o += 1
        return n

    return expand(word(0xBE43 + 2 * index))


def pad(line_widths, out, count):
    """Add blanks until `count` characters are typed, so that the message lasts as long as the original (the
    title demo replays recorded input and would otherwise drift).  Blanks are drawn opaque, so they may only go
    where the window is black: after the text of lines 1-3 (a 4th line would cut into the frame).  The last
    lines are used first."""
    lines = [[]]
    for c in out:
        lines.append([]) if c == 0x7F else lines[-1].append(c)
    widths = list(line_widths)
    missing = count - sum(map(len, lines))
    while missing and len(lines) < 3 and missing > sum(22 - w for w in widths):
        lines.append([])
        widths.append(0)
    for i in range(len(lines) - 1, -1, -1):
        n = min(missing, 22 - widths[i])
        lines[i] += [BLANK - 0x30] * n
        missing -= n
    assert not missing, "no room for the padding"
    return sum(([0x7F] + line for line in lines), [])[1:]


def message(text, length):
    """Bytes in the game's message format: glyph = byte + 30h, 80h+ picture, 7Fh newline, FFh end."""
    page, out = Page(), []
    lines = text.split("\n")
    assert len(lines) <= 3, text
    for n, line in enumerate(lines):
        assert width(line) <= 22, (width(line), line)
        if n:
            out.append(0x7F)
        for pic, ch in tokens(line):
            if pic:
                out.append(0x80 + PICTURE[pic])
            elif ch == " ":
                out.append(BLANK - 0x30)
            else:
                out.append(page.code(ch) - 0x30)
    assert sum(c != 0x7F for c in out) <= length, ("longer than the original", text)
    return page, pad([width(x) for x in lines], out, length) + [0xFF]


def ending(text):
    """Bytes of a text list: x, y, codes, FEh x y ..., FFh."""
    page, out = Page(), []
    lines = text.split("\n")
    assert len(lines) <= 4, text
    for n, line in enumerate(lines):
        assert len(line) <= 32, (len(line), line)
        if n:
            out.append(0xFE)
        out += [(256 - 8 * len(line)) // 2 & 0xF8, 0x90 + 0x10 * n]
        for ch in line:
            out.append(BLANK if ch == " " else ord(ch) if ch in LATIN else page.code(ch))
    return page, out + [0xFF]


def db(data):
    return "\n".join("        db   " + ",".join(f"0{b:02X}h" for b in data[i:i + 16]) for i in range(0, len(data), 16))


def bank16():
    asm = ["; generated by korean-patch/build.py", "glyph_run:  equ 4ED7h", "        org  8000h",
           "        jp   kr_message_text            ; 8000h", "        jp   kr_page_text               ; 8003h", """
kr_message_text:                        ; A = message number; HL = its text, glyphs loaded on the first frame
        ld   hl,msg_table
        call kr_record
        ld   a,(0C4BBh)                 ; position of the typewriter: 1 on the first frame
        dec  a
        jr   nz,kr_skip_font
        call kr_font
        ret
kr_skip_font:
        ld   a,(hl)
        inc  hl
        or   a
        ret  z
        ld   de,8
kr_skip_loop:
        add  hl,de
        dec  a
        jr   nz,kr_skip_loop
        ret
kr_page_text:                           ; A = ending page; HL = its text list, glyphs loaded
        ld   hl,page_table
        call kr_record
        jp   kr_font
kr_record:                              ; HL = word[HL + 2*A]
        add  a,a
        ld   e,a
        ld   d,0
        add  hl,de
        ld   e,(hl)
        inc  hl
        ld   d,(hl)
        ex   de,hl
        ret
kr_font:                                ; HL: count, count*8 bytes; returns HL behind them
        ld   b,(hl)
        inc  hl
        ld   de,08078h                  ; tile cell of code 60h
        ld   c,00Ch                     ; the colour of the game's font
        ld   a,b
        or   a
        ret  z
        jp   glyph_run
"""]
    records, stats = [], []
    for table, items in (("msg_table", {k: message(v, original_length(k)) for k, v in translation.MESSAGES.items()}),
                         ("page_table", dict(enumerate(map(ending, translation.ENDING))))):
        names = []
        for i in range(max(items) + 1):
            names.append(f"{table}_{i}" if i in items else "0")
        asm.append(f"{table}:")
        asm += [f"        dw   {n}" for n in names]
        for i, (page, text) in items.items():
            records.append(f"{table}_{i}:\n{db(page.font())}\n{db(text)}")
            stats.append((table, i, len(page.chars)))
    return "\n".join(asm + records) + "\n", stats


STUB = """
; ---- Korean text (korean-patch/build.py): bank 16 is mapped at 8000h while text is read
kr_map16:
        ld   a,(0F0F2h)                 ; shadow of the 8000h window
        push af
        di
        ld   a,16
        ld   (0F0F2h),a
        ld   (08000h),a
        ei
        pop  af
        ret
kr_unmap:
        di
        ld   (0F0F2h),a
        ld   (08000h),a
        ei
        ret
kr_message:
        call kr_map16
        push af
        ld   a,(0C4BDh)
        call 08000h
        call text_expand_to_e800
        pop  af
        jr   kr_unmap
kr_page:                                ; A = ending page
        ld   c,a
        call kr_map16
        push af
        ld   a,c
        call 08003h
        call draw_text_list_scrolled
        pop  af
        jr   kr_unmap
"""


def patch_bank6(path):
    text = path.read_text(encoding="utf-8")

    def sub(pattern, new):
        nonlocal text
        text, n = re.subn(pattern, lambda m: new, text, flags=re.M)
        assert n == 1, (pattern, n)

    def ops(*lines):            # instructions, ignoring the comments of the generated source
        return r"\n".join(r"[ \t]+" + r"[ \t]+".join(map(re.escape, x.split())) + r"[ \t]*(?:;[^\n]*)?" for x in lines)

    sub(ops("ld a,(g_message_no)", "ld hl,tbl_message_ptr", "call read_word_table_hl", "call text_expand_to_e800"),
        "        call kr_message\n        ds   9,0")     # nop: nothing may move
    sub(ops("ld hl,text_b06_A9D1", "call draw_text_list_scrolled"), "        xor  a\n        call kr_page\n        ds   2,0")
    sub(ops("ld hl,tbl_text_ptr_b06_A9CB", "call read_word_table_hl", "call draw_text_list_scrolled"),
        "        call kr_page\n        ds   6,0")
    sub(ops("ld hl,text_b06_AAB1", "call draw_text_list_scrolled"), "        ld   a,3\n        call kr_page\n        ds   1,0")
    fill = re.search(r"^([ \t]+ds[ \t]+)(\d+)(,0FFh[^\n]*)$(?=\n\n; ---- 뱅크 6 끝)", text, re.M)
    assert fill, "fill of bank 6 not found"
    text = text[:fill.start()] + STUB + "\n@@FILL@@\n" + text[fill.end():]
    text = text.replace("        org  ", "glyph_run:                           equ 4ED7h    ; bank 0\n\n        org  ", 1)
    # size of the stub and of the replaced instructions decides how much fill is left
    for size in range(0, int(fill[2]) + 64):
        trial = text.replace("@@FILL@@", f"        ds   {size},0FFh")
        path.write_text(trial, encoding="utf-8")
        out = path.with_suffix(".probe")
        r = subprocess.run(["sjasmplus", "--nologo", "--msg=war", f"--raw={out}", path.name], cwd=path.parent,
                           capture_output=True, text=True)
        assert not r.returncode, r.stdout + r.stderr
        n = out.stat().st_size
        out.unlink()
        if n <= 0x2000:
            path.write_text(text.replace("@@FILL@@", f"        ds   {size + 0x2000 - n},0FFh"), encoding="utf-8")
            return size + 0x2000 - n
    raise SystemExit("the stub does not fit into bank 6")


def ips(old, new):
    out, i, n = bytearray(b"PATCH"), 0, len(new)
    old = old + b"\0" * (n - len(old))
    while i < n:
        if old[i] == new[i] and i != n - 1:         # the last byte is always written: it sets the length
            i += 1
            continue
        j = i + 1
        while j < n and j - i < 0xFFFF and (old[j:j + 6] != new[j:j + 6]):
            j += 1
        assert i != 0x454F46
        out += i.to_bytes(3, "big") + (j - i).to_bytes(2, "big") + new[i:j]
        i = j
    return bytes(out + b"EOF")


def main():
    build = HERE / "build"
    shutil.rmtree(build, ignore_errors=True)
    (build / "src").mkdir(parents=True)
    for name in ("banks", "data"):
        shutil.copytree(SRC / name, build / "src" / name)
    shutil.copy(SRC / "link.py", build / "src" / "link.py")
    left = patch_bank6(build / "src" / "banks" / "bank06.asm")
    r = subprocess.run([sys.executable, "-I", build / "src" / "link.py", build / "linked"], capture_output=True, text=True)
    assert not r.returncode, r.stdout + r.stderr
    source, stats = bank16()
    (build / "bank16.asm").write_text(source, encoding="utf-8")
    r = subprocess.run(["sjasmplus", "--nologo", "--msg=war", "--raw=bank16.bin", "bank16.asm"], cwd=build,
                       capture_output=True, text=True)
    assert not r.returncode, r.stdout + r.stderr
    b16 = (build / "bank16.bin").read_bytes()
    assert len(b16) <= 0x2000, len(b16)
    base = (build / "linked" / "hinotori.rom").read_bytes()
    rom = base + b16 + b"\xFF" * (0x40000 - len(base) - len(b16))
    (build / "hinotori-kr.rom").write_bytes(rom)
    original = ORIGINAL.read_bytes()
    (build / "hinotori-kr.ips").write_bytes(ips(original, rom))
    changed = sum(a != b for a, b in zip(original, base))
    print(f"bank 6: {left} bytes of fill left; bytes changed in the first 128KB: {changed}")
    print(f"bank 16: {len(b16)} bytes; most different characters on a page: {max(s[2] for s in stats)} of {SLOTS}")
    for f in ("hinotori-kr.rom", "hinotori-kr.ips"):
        d = (build / f).read_bytes()
        print(f"{f}: {len(d)} bytes, sha256 {hashlib.sha256(d).hexdigest()}")


if __name__ == "__main__":
    main()
