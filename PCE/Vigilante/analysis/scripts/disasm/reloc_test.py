"""Relocation test: a byte-identical build cannot reveal pointers that are still plain numbers. Shift one segment by
K bytes (padding at its start, taken back from a $FF fill further on), rebuild, play the same inputs as with the
original ROM and compare hashes of video RAM, sprite table and palette. HuC6280 timing does not depend on code addresses, so
they must match; the variant "control" (no shift) shows the noise floor.

usage: python3 -I reloc_test.py [variant ...]      (results in analysis/phase4/reloc/)
"""
import concurrent.futures
import os
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
OUT = ROOT / "analysis/phase4/reloc"
TOOLS = ROOT / "analysis/tools/root/usr/bin"
RUN = ROOT / "analysis/scripts/mesen/run.sh"
BOT = ROOT / "analysis/scripts/mesen/bot.lua"
SHIFT = 16
# variant -> (source file, label before which the bytes are inserted; None = start of the segment)
# Contiguous arrays that are indexed by number or read across bank boundaries cannot be split, so the insertion point
# must be the start of an object: cfg4c after $591EF, up to where the last tile loader overruns; bank0D at the
# last metatile set; bank1F (sprite cells, index * 96) and bank2B (inside the last tile stream) have no such point.
VARIANTS = {"bank00": ("bank00", None), "main": ("main", None), "bank06": ("bank06", None),
            "bank07": ("bank07", None), "bank08": ("bank08", None), "snd": ("snd", None),
            "cfg4c": ("cfg4c", "song_00_ch1"), "bank0D": ("bank0D", "metatiles_stage4"), "bank2F": ("bank2F", None)}
SCENARIOS = {  # name: (mode, frames, seed, stage)
    "attract": ("attract", 12000, 41, ""), "s0": ("ghost", 36000, 11, ""), "s1": ("ghost", 18000, 1, "1"),
    "s2": ("ghost", 18000, 3, "2"), "s3": ("ghost", 18000, 5, "3"), "s4": ("ghost", 18000, 7, "4"),
}


def base_of(variant):
    """"<variant>_shim" is the same ROM as <variant>, played with shim.lua."""
    return variant.removesuffix("_shim")


def build(variant):
    """variant "original"/"control": unmodified sources ("control" checks that two runs of one ROM agree)."""
    d = OUT / "build" / variant
    shutil.rmtree(d, ignore_errors=True)
    shutil.copytree(ROOT / "disasm/src", d / "src")
    shutil.copy(ROOT / "disasm/rom.cfg", d / "rom.cfg")
    if base_of(variant) in VARIANTS:
        name, label = VARIANTS[base_of(variant)]
        f = d / "src" / f"{name}.s"
        s = f.read_text()
        where = rf"^({label}:)$" if label else r"^(\.org \$[0-9A-F]{4})$"
        pad = f"    .res {SHIFT}, $EA"
        s, n = re.subn(where, rf"{pad}\n\1" if label else rf"\1\n{pad}", s, count=1, flags=re.M)
        at = s.index(pad)
        fills = [m for m in re.finditer(r"^    \.res (\d+), \$FF$", s, flags=re.M) if int(m[1]) >= SHIFT and m.start() > at]
        assert n == 1 and fills, variant
        m = fills[-1]
        f.write_text(s[: m.start()] + f"    .res {int(m[1]) - SHIFT}, $FF" + s[m.end():])
    subprocess.run([TOOLS / "ca65", "-I", "src", "-o", "rom.o", "src/rom.s"], cwd=d, check=True)
    subprocess.run([TOOLS / "ld65", "-C", "rom.cfg", "-o", "rom.pce", "rom.o"], cwd=d, check=True)
    return d / "rom.pce"


def play(job):
    variant, rom, name = job
    mode, frames, seed, stage = SCENARIOS[name]
    out = OUT / "run" / variant / name
    shutil.rmtree(out, ignore_errors=True)
    out.mkdir(parents=True)
    env = dict(os.environ, ROM_PATH=str(rom), RUN_OUT=str(out), BOT_NAME=name, BOT_MODE=mode, BOT_FRAMES=str(frames),
               BOT_SEED=str(seed), BOT_STAGE=stage, BOT_SHOT="3000", BOT_HASH="30", BOT_SHIFT=str(SHIFT if variant == "bank00" else 0),
               RUN_HOME=str(ROOT / f"analysis/mesen_home/reloc_{variant}_{name}"),
               MESEN_SCRIPT_DIR=str(BOT.parent))
    script = BOT
    if variant.endswith("_shim"):
        script, env["SHIM_ORIG"] = BOT.parent / "shim.lua", str(OUT / "build/original/rom.pce")
        env["SHIM_KIND"] = base_of(variant)
    r = subprocess.run([RUN, script, "1800"], env=env, capture_output=True, text=True)
    return variant, name, r.returncode


def compare(variant, name):
    """(samples, samples that differ, first differing frame) of the video state hashes."""
    a, b = [(OUT / "run" / v / name / f"{name}.hash").read_text().splitlines() for v in ("original", variant)]
    bad = [x.split()[0] for x, y in zip(a, b) if x != y]
    return len(a), len(bad) + abs(len(a) - len(b)), bad[0] if bad else ""


def main():
    variants = sys.argv[1:] or list(VARIANTS)
    roms = {v: build(v) for v in ["original", *variants]}
    assert roms["original"].read_bytes() == (ROOT / "Vigilante (Japan) (En).pce").read_bytes()
    jobs = [(v, rom, n) for v, rom in roms.items() for n in SCENARIOS]
    with concurrent.futures.ThreadPoolExecutor(14) as ex:
        for v, n, code in ex.map(play, jobs):
            if code:
                print(f"{v}/{n}: emulator exit {code}")
    lines = ["variant\tscenario\tsamples\tdiffering\tfirst_differing_frame"]
    for v in variants:
        for n in SCENARIOS:
            total, bad, first = compare(v, n)
            lines.append(f"{v}\t{n}\t{total}\t{bad}\t{first}")
    (OUT / "result.tsv").write_text("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main()
