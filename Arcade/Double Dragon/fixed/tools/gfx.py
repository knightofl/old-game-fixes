#!/usr/bin/env python3
"""Graphics ROMs and PROMs <-> editable files, with byte-exact round trip; ADPCM samples -> WAV for listening (one way).

usage: python3 -I tools/gfx.py extract     roms/ddragon -> assets/ (indexed PNG sheets, PROM text, samples/*.wav)
       python3 -I tools/gfx.py build       assets/ -> build/ and compare with the ROMs

Formats: references/graphics.md (after gfx_layout and ROM_LOAD of MAME's technos/ddragon.cpp, references/mame_ddragon.cpp).
PNG pixel value = the 4 bit pixel, 0 = transparent; the grey palette is only for viewing. (Derived from kicker/tools/gfx.py.)
"""
import os
import struct
import sys
import wave
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROMS, ASSETS, BUILD = (os.path.join(ROOT, d) for d in ("roms/ddragon", "assets", "build"))

# bit offsets inside one tile; planes: most significant first; half = the planes 3 and 2 are in the second half of the region
CHAR = dict(size=8, stride=32, xs=[1, 0, 65, 64, 129, 128, 193, 192], ys=[y * 8 for y in range(8)], cols=32, planes=[(0, 0), (0, 2), (0, 4), (0, 6)])
TILE = dict(size=16, stride=64, xs=[b + i for b in (0, 128, 256, 384) for i in (3, 2, 1, 0)], ys=[y * 8 for y in range(16)], cols=16, planes=[(1, 0), (1, 4), (0, 0), (0, 4)])
SHEETS = {"chars": (CHAR, ["21j-5"]), "tiles": (TILE, ["21j-8", "21j-9", "21j-i", "21j-j"]), "sprites": (dict(TILE, cols=32), ["21j-" + c for c in "abcdefgh"])}
PROMS = {"prom_layer_priority": "21j-k-0.101", "prom_sprite_timing": "21j-l-0.16"}
SAMPLES = {"adpcm1": "21j-6", "adpcm2": "21j-7"}


def read(name):
    return open(os.path.join(ROMS, name), "rb").read()


def halves(layout):
    return 2 if any(h for h, _ in layout["planes"]) else 1


def pixel_bits(layout, region_len, tile, x, y):
    """(byte offset, mask) of the 4 planes of one pixel, most significant plane first"""
    base = tile * layout["stride"] * 8 + layout["xs"][x] + layout["ys"][y]
    for half, off in layout["planes"]:
        bit = base + off + half * region_len * 4
        yield bit >> 3, 0x80 >> (bit & 7)


def dims(layout, region_len):
    count = region_len // halves(layout) // layout["stride"]
    return layout["cols"] * layout["size"], (count + layout["cols"] - 1) // layout["cols"] * layout["size"]


def walk(layout, region_len):
    size, cols = layout["size"], layout["cols"]
    width = cols * size
    for t in range(region_len // halves(layout) // layout["stride"]):
        for y in range(size):
            for x in range(size):
                yield (t // cols * size + y) * width + t % cols * size + x, list(pixel_bits(layout, region_len, t, x, y))


def png_write(path, width, height, pixels):
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))
    raw = b"".join(b"\0" + bytes(pixels[y * width:(y + 1) * width]) for y in range(height))
    pal = b"".join(bytes([i * 17] * 3) for i in range(16))
    open(path, "wb").write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 3, 0, 0, 0))
                           + chunk(b"PLTE", pal) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def png_read(path):
    data = open(path, "rb").read()
    pos, idat, head = 8, b"", None
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        tag, body = data[pos + 4:pos + 8], data[pos + 8:pos + 8 + n]
        pos += 12 + n
        if tag == b"IHDR":
            head = struct.unpack(">IIBBBBB", body)
        elif tag == b"IDAT":
            idat += body
    width, height, depth, ctype, _, _, interlace = head
    if (depth, ctype, interlace) != (8, 3, 0):
        sys.exit(f"{path}: need a non-interlaced 8 bit indexed PNG")
    raw, prev, out = zlib.decompress(idat), bytearray(width), bytearray()
    for y in range(height):
        kind = raw[y * (width + 1)]
        row = bytearray(raw[y * (width + 1) + 1:(y + 1) * (width + 1)])
        for x in range(width):
            a = row[x - 1] if x else 0
            b, c = prev[x], prev[x - 1] if x else 0
            if kind == 1:
                row[x] = (row[x] + a) & 255
            elif kind == 2:
                row[x] = (row[x] + b) & 255
            elif kind == 3:
                row[x] = (row[x] + (a + b) // 2) & 255
            elif kind == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                row[x] = (row[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        out += row
        prev = row
    if max(out) > 15:
        sys.exit(f"{path}: pixel index above 15")
    return width, height, out


def extract():
    os.makedirs(ASSETS, exist_ok=True)
    for sheet, (layout, files) in SHEETS.items():
        region = b"".join(read(f) for f in files)
        width, height = dims(layout, len(region))
        pixels = bytearray(width * height)
        for pos, bits in walk(layout, len(region)):
            v = 0
            for off, mask in bits:
                v = v << 1 | bool(region[off] & mask)
            pixels[pos] = v
        png_write(os.path.join(ASSETS, sheet + ".png"), width, height, pixels)
        print(f"{sheet}.png {width}x{height} from {' + '.join(files)}")
    for name, f in PROMS.items():
        data = read(f)
        lines = [f"# {name} ({f}), {len(data)} bytes, 16 values per line"]
        lines += [" ".join(f"{b:02X}" for b in data[i:i + 16]) for i in range(0, len(data), 16)]
        open(os.path.join(ASSETS, name + ".hex"), "w").write("\n".join(lines) + "\n")


STEP = [int(16 * 1.1 ** n) for n in range(49)]
SHIFT = [-1, -1, -1, -1, 2, 4, 6, 8]


def adpcm_step(state, n):
    """MSM5205 decoder: state (signal, step index), nibble n"""
    sig, i = state
    s = STEP[i]
    d = s // 8 + (s if n & 4 else 0) + (s // 2 if n & 2 else 0) + (s // 4 if n & 1 else 0)
    return max(-2048, min(2047, sig + (-d if n & 8 else d))), max(0, min(48, i + SHIFT[n & 7]))


def samples():
    """the 27 samples of the table snd_samples ($89CC.. in the sound ROM, found through its label) as 16 bit WAV"""
    notes = open(os.path.join(ROOT, "analysis/notes/sound/sound.notes")).read()
    table = int(notes.split(" snd_samples\n")[0].split("L ")[-1], 16) - 0x8000
    rom = open(os.path.join(ROMS, "21j-0-1"), "rb").read()
    chips = [read(SAMPLES["adpcm1"]), read(SAMPLES["adpcm2"])]
    os.makedirs(os.path.join(ASSETS, "samples"), exist_ok=True)
    for i in range(27):
        flags, first, last = rom[table + 3 * i:table + 3 * i + 3]
        chip = 0 if flags & 1 else 1
        data = chips[chip][(first >> 1) * 0x200:(last >> 1) * 0x200]
        state, pcm = (0, 0), []
        for b in data:
            for n in (b >> 4, b & 15):
                state = adpcm_step(state, n)
                pcm.append(state[0] * 16)
        with wave.open(os.path.join(ASSETS, "samples", f"{0x80 + i:02X}.wav"), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(7812)
            w.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))
        print(f"sample {0x80 + i:02X} chip {chip} {(first >> 1) * 0x200:05X}-{(last >> 1) * 0x200:05X} {len(pcm) / 7812.5:.2f} s flags {flags:02X}")


def check(name, got):
    path = os.path.join(BUILD, name)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "wb").write(got)
    same = got == read(name)
    print(f"{name:22} {'OK' if same else 'DIFF'}")
    return same


def build():
    ok = True
    for sheet, (layout, files) in SHEETS.items():
        sizes = [len(read(f)) for f in files]
        total = sum(sizes)
        width, height, pixels = png_read(os.path.join(ASSETS, sheet + ".png"))
        if (width, height) != dims(layout, total):
            sys.exit(f"{sheet}.png has the wrong size")
        region = bytearray(total)
        for pos, bits in walk(layout, total):
            for i, (off, mask) in enumerate(bits):
                if pixels[pos] & (8 >> i):
                    region[off] |= mask
        at = 0
        for f, n in zip(files, sizes):
            ok &= check(f, bytes(region[at:at + n]))
            at += n
    for name, f in PROMS.items():
        text = open(os.path.join(ASSETS, name + ".hex")).read().split("\n")
        ok &= check(f, bytes(int(v, 16) for line in text if not line.startswith("#") for v in line.split()))
    return ok


if __name__ == "__main__":
    if sys.argv[1:] == ["extract"]:
        extract()
        samples()
    elif sys.argv[1:] == ["build"]:
        sys.exit(0 if build() else 1)
    else:
        sys.exit(__doc__)
