#!/usr/bin/env python3
"""Relocation test build: insert unused bytes between routines so that all addresses move.

usage: python3 -I tools/relocate.py code|data SEED
Pads go only where execution cannot fall through, so instruction timing is unchanged and a run can
be compared frame by frame with the original. Output: runtime/reloc/src and runtime/roms_reloc/kicker.zip
  code  pads after RTS/JMP/BRA... in the code files and at the start of every data file
  data  additionally pads before every documented data block (header comment + label)
"""
import glob, os, random, re, shutil, sys, zipfile
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
from build import build  # noqa: E402

mode, seed = sys.argv[1], int(sys.argv[2])
rnd = random.Random(seed)
src, dst = os.path.join(ROOT, "src"), os.path.join(ROOT, "runtime/reloc/src")
shutil.rmtree(dst, ignore_errors=True)
shutil.copytree(src, dst)
END = re.compile(r"(RTS|RTI|JMP|BRA|LBRA)\b|PULS.*PC")
budget, count = 860, 0
for path in sorted(glob.glob(dst + "/*.asm")):
    name = os.path.basename(path)
    if name == "main.asm":
        continue
    isdata = name.startswith("data_")
    out, prev, header, addr = [], None, False, 0
    for line in open(path):
        body = "" if line.startswith("*") or not line.strip() else line.split(";")[0]
        label = re.match(r"\w+", body)
        pad = 0
        if prev is None and body and isdata:
            pad = rnd.randint(1, 9)
        elif body and prev and not isdata and END.match(prev) and rnd.random() < 0.18:
            pad = rnd.randint(1, 3)
        elif body and isdata and mode == "data" and label and header and rnd.random() < 0.7:
            pad = rnd.randint(1, 3)
        at = re.search(r"; ([0-9A-F]{4})\b", line)
        if at:
            addr = int(at.group(1), 16)
        if name == "sound.asm" and 0xAEBD <= addr < 0xAFA0:
            pad = 0          # sound check ($B777) steps through these 6-byte stubs
        if body and "vectors" in body:
            pad = 0
        if pad and pad <= budget:
            out.append("        FCB    " + ",".join(["$FF"] * pad) + " ; PAD\n")
            budget -= pad
            count += 1
        out.append(line)
        if line.startswith("*"):
            header = True
        elif body.strip():
            header = False
            text = re.sub(r"^\w+\s*", "", body).strip() if label else body.strip()
            prev = text or "label"   # never pad between a label and what it names
    open(path, "w").write("".join(out))
print(f"{count} pads, {860 - budget} bytes")
romdir = os.path.join(ROOT, "runtime/reloc/roms")
build(os.path.join(dst, "main.asm"), romdir, True)
os.makedirs(os.path.join(ROOT, "runtime/roms_reloc"), exist_ok=True)
with zipfile.ZipFile(os.path.join(ROOT, "runtime/roms_rebuilt/kicker.zip")) as a, \
        zipfile.ZipFile(os.path.join(ROOT, "runtime/roms_reloc/kicker.zip"), "w") as b:
    for n in a.namelist():
        p = os.path.join(romdir, n)
        b.writestr(n, open(p, "rb").read() if os.path.exists(p) else a.read(n))
