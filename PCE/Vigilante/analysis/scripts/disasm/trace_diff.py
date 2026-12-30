"""Find the first ROM read that differs between the original and a shifted ROM built by reloc_test.py.
usage: python3 -I trace_diff.py <variant> <scenario> <from_frame> <to_frame>"""
import concurrent.futures
import os
import pathlib
import re
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import reloc_test as rt

GROUP_START = {"bank00": 0x0000, "main": 0x2000, "bank06": 0xC000, "bank07": 0xE000, "bank08": 0x10000,
               "snd": 0x12000, "bank0D": 0x1A000, "bank2F": 0x5E000, "cfg4c": 0x58000}


def moved_range(variant):
    """[start, end) of the shifted bytes in the shifted ROM (pointers elsewhere also differ, so look in the segment)."""
    base = GROUP_START[variant]
    size = {"main": 0xA000, "cfg4c": 0x6000, "snd": 0x4000}.get(variant, 0x2000)
    orig = (rt.OUT / "build/original/rom.pce").read_bytes()
    new = (rt.OUT / "build" / variant / "rom.pce").read_bytes()
    pad = bytes([0xEA]) * rt.SHIFT
    start = next(i for i in range(base, base + size) if new[i : i + rt.SHIFT] == pad and orig[i : i + rt.SHIFT] != pad)
    src = (rt.ROOT / "disasm/src" / f"{rt.VARIANTS[variant][0]}.s").read_text()
    fill = [int(n) for n in re.findall(r"^    \.res (\d+), \$FF$", src, flags=re.M) if int(n) >= rt.SHIFT][-1]
    end = base + orig[base : base + size].rindex(b"\xff" * fill)
    return start + rt.SHIFT, end + rt.SHIFT


def play(variant, name, lo, hi, tag):
    mode, frames, seed, stage = rt.SCENARIOS[name]
    out = rt.OUT / "trace" / tag / variant          # one directory per call: calls run in parallel
    out.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, ROM_PATH=str(rt.OUT / "build" / variant / "rom.pce"), RUN_OUT=str(out), BOT_NAME=name,
               BOT_MODE=mode, BOT_FRAMES=str(frames), BOT_SEED=str(seed), BOT_STAGE=stage,
               BOT_SHIFT=str(rt.SHIFT if variant == "bank00" else 0), TRACE_FROM=str(lo), TRACE_TO=str(hi),
               RUN_HOME=str(rt.ROOT / f"analysis/mesen_home/trace_{tag}_{variant}"), MESEN_SCRIPT_DIR=str(rt.BOT.parent))
    subprocess.run([rt.RUN, rt.BOT.parent / "trace.lua", "1800"], env=env, capture_output=True, check=True)
    return (out / "trace.txt").read_text().splitlines()


def main():
    variant, name, lo, hi = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
    a0, a1 = moved_range(variant)
    with concurrent.futures.ThreadPoolExecutor(2) as ex:
        orig, new = ex.map(lambda v: play(v, name, lo, hi, f"{variant}_{name}"), ["original", variant])
    back = lambda o: o - rt.SHIFT if a0 <= o < a1 else o
    print(f"reads: original {len(orig)}, {variant} {len(new)}; moved 0x{a0:05X}-0x{a1:05X}")
    for k, (x, y) in enumerate(zip(orig, new)):
        f, pc, off = y.split()
        y_norm = f"{f} {back(int(pc, 16)):X} {back(int(off, 16)):X}"
        if x != y_norm:
            print("first difference at read", k)
            for j in range(max(k - 6, 0), k + 3):
                f2, pc2, off2 = new[j].split()
                print(f"  {'>' if j == k else ' '} original {orig[j]:<22} shifted(normalised) {f2} {back(int(pc2, 16)):X} "
                      f"{back(int(off2, 16)):X}   raw {off2}")
            return
    print("no difference in this window")


if __name__ == "__main__":
    main()
