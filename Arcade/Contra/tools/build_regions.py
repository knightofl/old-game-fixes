#!/usr/bin/env python3
"""Verify the ROMs of every set in roms/ against the MAME driver and build the CPU images of set contra.
Independent validation tooling, not REA evidence. Run: python3 -I tools/build_regions.py"""
import hashlib, json, re, zlib
from pathlib import Path
R = Path(__file__).resolve().parent.parent
byhash = {}
for p in sorted((R / "roms").rglob("*")):
    if p.is_file(): d = p.read_bytes(); byhash.setdefault(hashlib.sha1(d).hexdigest(), []).append((str(p.relative_to(R / "roms")), d))
drv = (R / "references/mame_contra.cpp").read_text(); sets = {}; bad = 0
for name, body in re.findall(r"ROM_START\( *(\w+) *\)(.*?)ROM_END", drv, re.S):
    cur = None; regs = {}; tab = []
    for l in body.splitlines():
        if l.strip().startswith("//"): continue
        if m := re.search(r'ROM_REGION\(\s*(0x[0-9a-f]+),\s*"(\w+)"', l): cur = m[2]; regs[cur] = bytearray(b"\xff" * int(m[1], 16))
        elif m := re.search(r'ROM_LOAD(16_BYTE)?\(\s*"([^"]+)",\s*(0x\w+),\s*(0x\w+),\s*CRC\((\w+)\)\s*SHA1\((\w+)\)', l):
            off, size = int(m[3], 16), int(m[4], 16); hit = byhash.get(m[6]); ok = bool(hit) and len(hit[0][1]) == size and zlib.crc32(hit[0][1]) == int(m[5], 16)
            if not ok: bad += 1; print("MISSING", name, m[2]); continue
            regs[cur][off:off + size * (2 if m[1] else 1):2 if m[1] else 1] = hit[0][1]
            tab.append(dict(region=cur, rom=m[2], file=hit[0][0], offset=off, size=size, step=2 if m[1] else 1, sha1=m[6]))
    sets[name] = (regs, tab)
base = sets["contra"][0]
print("sets:", " ".join(sets), " missing:", bad)
for n, (regs, _) in sets.items():
    print(f"{n:10}", " ".join(f"{r}:{'same' if regs[r] == base[r] else str(sum(a != b for a, b in zip(regs[r], base[r]))) + ' bytes differ'}" for r in regs if r in base and r != "pals" and len(regs[r])))
main = bytes(base["maincpu"]); out = {f"main_bank{b:X}_6000.bin": main[b * 0x2000:b * 0x2000 + 0x2000] for b in range(12)}
out["main_fixed_8000.bin"] = main[0x18000:]; out["sound_8000.bin"] = bytes(base["audiocpu"]); out["gfx1.bin"] = bytes(base["k007121_1"]); out["gfx2.bin"] = bytes(base["k007121_2"]); out["proms.bin"] = bytes(base["proms"][:0x400])
sha = {}
for n, d in out.items(): (R / "regions" / n).write_bytes(d); sha[n] = hashlib.sha256(d).hexdigest(); t = max(set(d), key=d.count); print(f"{n:22} {len(d):6} fill {t:02x} {d.count(t) * 100 // len(d):3}% {sha[n]}")
vec = {n: {v: d[0x7ff0 + 2 * i:0x7ff2 + 2 * i].hex() for i, v in enumerate("ILLEGAL SWI3 SWI2 FIRQ IRQ SWI NMI RESET".split())} for n, d in (("main", out["main_fixed_8000.bin"]), ("sound", out["sound_8000.bin"]))}
print(json.dumps(vec)); (R / "analysis/rom_map.json").write_text(json.dumps(dict(sets={n: t for n, (_, t) in sets.items()}, images=sha, vectors=vec), indent=1))
