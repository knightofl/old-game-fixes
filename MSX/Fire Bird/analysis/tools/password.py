#!/usr/bin/env python3
"""RC747 password codec, transcribed from 6B48B (encode) and 6B5FE (decode).

usage: password.py ROM decode PASSWORD
       password.py ROM encode name=value ...   (names: see FIELDS)
"""
import sys

# 0..31 -> character ('0' is written as 'Z', 'O' as 'Y')
ALPHABET = "Z123456789ABCDEFGHIJKLMNYPQRSTUV"
LEN = 21
FIELDS = ("key area pos rest x y speed item1B item15 map_c875_b5 keys10 keys16 "
          "power warp map_bits keys1C feathers4 keep area_maps keys24 weapon rank").split()


def clamp(v):
    return min(v & 0xFF, 31)


def pack5(flags):
    """flags[0] ends up in bit 4 (6B5B4)."""
    v = 0
    for f in flags:
        v = (v << 1) | (f & 1)
    return v


def unpack5(v):
    return [(v >> (4 - i)) & 1 for i in range(5)]


def scramble(rom, values):
    """XOR with bank 0 bytes at 5000h + key (6B46E); its own inverse."""
    key = values[0]
    return [key] + [(v ^ rom[0x1000 + key + i]) & 31 for i, v in enumerate(values[1:])]


def encode(rom, s):
    v = [0] * 20
    v[0] = s.get("key", 0) & 31
    v[1] = clamp(s.get("area", 1))
    pos = s.get("pos", 0x1F) & 0xFF
    v[2], v[3] = pos & 15, pos >> 4
    v[4] = clamp(s.get("rest", 2))
    v[5] = (s.get("x", 0x80) >> 3) & 31
    v[6] = (s.get("y", 0x80) >> 3) & 31
    v[7] = (s.get("speed", 0) & 3) | (s.get("item1B", 0) & 1) << 2 \
        | (s.get("item15", 0) & 1) << 3 | (s.get("map_c875_b5", 0) & 1) << 4
    v[8] = s.get("keys10", 0) & 31
    v[9] = s.get("keys16", 0) & 31
    maps = s.get("map_bits", 0) & 0x3F
    v[10] = (s.get("power", 0) & 7) | (8 if s.get("warp", 0) else 0) | (16 if maps & 0x20 else 0)
    v[11] = s.get("keys1C", 0) & 31
    v[12] = clamp(s.get("feathers4", 0) & 0x3F)
    v[13] = clamp(s.get("keep", 0))
    v[14] = s.get("area_maps", 0) & 31
    v[15] = maps & 31
    v[16] = (v[5] + v[6]) & 31
    v[17] = s.get("keys24", 0) & 31
    v[18] = clamp(s.get("weapon", 0))
    v[19] = clamp(s.get("rank", 0))
    check = 0
    for x in v:
        check ^= x
    v.append(check & 31)
    return "".join(ALPHABET[x] for x in scramble(rom, v))


def decode(rom, text):
    text = text.upper().replace("0", "Z").replace("O", "Y")
    if len(text) != LEN:
        raise ValueError(f"need {LEN} characters")
    v = scramble(rom, [ALPHABET.index(c) for c in text])
    check = 0
    for x in v:
        check ^= x
    if check:
        raise ValueError("XOR checksum mismatch")
    if (v[5] + v[6]) & 31 != v[16]:
        raise ValueError("position checksum mismatch")
    maps = v[15] | (v[10] & 16) << 1
    return dict(key=v[0], area=v[1], pos=v[2] | v[3] << 4, rest=v[4], x=v[5] << 3, y=v[6] << 3,
                speed=v[7] & 3, item1B=(v[7] >> 2) & 1, item15=(v[7] >> 3) & 1, map_c875_b5=v[7] >> 4,
                keys10=v[8], keys16=v[9], power=v[10] & 7, warp=(v[10] >> 3) & 1, map_bits=maps,
                keys1C=v[11], feathers4=v[12], keep=v[13], area_maps=v[14], keys24=v[17],
                weapon=v[18], rank=v[19])


def main(argv):
    if len(argv) < 3 or argv[2] not in ("decode", "encode"):
        sys.exit(__doc__)
    with open(argv[1], "rb") as fh:
        rom = fh.read()
    if argv[2] == "decode":
        for k, val in decode(rom, argv[3]).items():
            print(f"{k}={val}")
    else:
        state = {}
        for item in argv[3:]:
            k, val = item.split("=", 1)
            if k not in FIELDS:
                sys.exit(f"unknown field {k}")
            state[k] = int(val, 0)
        print(encode(rom, state))


if __name__ == "__main__":
    main(sys.argv)
