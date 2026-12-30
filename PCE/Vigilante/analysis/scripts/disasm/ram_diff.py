"""Compare work RAM of the original and a shifted ROM frame by frame and list when each address first differs.
usage: python3 -I ram_diff.py <variant> <scenario> <to_frame> [max_lines]"""
import concurrent.futures
import os
import pathlib
import subprocess
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import reloc_test as rt


def play(variant, name, hi, tag):
    mode, frames, seed, stage = rt.SCENARIOS[name]
    out = rt.OUT / "ram" / tag / variant
    out.mkdir(parents=True, exist_ok=True)
    env = dict(os.environ, ROM_PATH=str(rt.OUT / "build" / variant / "rom.pce"), RUN_OUT=str(out), BOT_NAME=name,
               BOT_MODE=mode, BOT_FRAMES=str(frames), BOT_SEED=str(seed), BOT_STAGE=stage,
               BOT_SHIFT=str(rt.SHIFT if variant == "bank00" else 0), TRACE_TO=str(hi),
               RUN_HOME=str(rt.ROOT / f"analysis/mesen_home/ram_{tag}_{variant}"), MESEN_SCRIPT_DIR=str(rt.BOT.parent))
    subprocess.run([rt.RUN, rt.BOT.parent / "ramdump.lua", "1800"], env=env, capture_output=True, check=True)
    return (out / "ram.bin").read_bytes()


def main():
    variant, name, hi = sys.argv[1], sys.argv[2], int(sys.argv[3])
    limit = int(sys.argv[4]) if len(sys.argv) > 4 else 60
    with concurrent.futures.ThreadPoolExecutor(2) as ex:
        a, b = ex.map(lambda v: play(v, name, hi, f"{variant}_{name}"), ["original", variant])
    seen, n = set(), 0
    for f in range(min(len(a), len(b)) // 0x2000):
        x, y = a[f * 0x2000 : (f + 1) * 0x2000], b[f * 0x2000 : (f + 1) * 0x2000]
        if x == y:
            continue
        for i in range(0x2000):
            if x[i] != y[i] and i not in seen and not 0x100 <= i < 0x200:      # skip the stack
                seen.add(i)
                delta = (y[i] - x[i]) & 0xFF
                pointer = delta in (rt.SHIFT, (-rt.SHIFT) & 0xFF)
                if not pointer:
                    print(f"frame {f + 1}: ${0x2000 + i:04X} original {x[i]:02X} shifted {y[i]:02X}")
                    n += 1
        if n >= limit:
            break


if __name__ == "__main__":
    main()
