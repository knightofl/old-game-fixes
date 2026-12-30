"""Group traced ROM reads by reading routine. usage: python3 -I xref_summary.py [glob]"""
import bisect
import collections
import sys
import pathlib

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen

code = gen.discover(gen.load_cdl()[0], gen.tables())
sym = gen.names()
subs = {o for o in sym if o in code.ins}
for i_off, i in code.ins.items():
    if i.mn in ("jsr", "bsr"):
        t = gen.off_of(gen.group_of(i_off), i.target)
        if t in code.ins:
            subs.add(t)
subs = sorted(subs)


def func(pc_off):
    k = bisect.bisect_right(subs, pc_off - 1) - 1
    o = subs[k]
    return sym.get(o, f"sub_{o // 0x2000:02X}_{gen.cpu_of(o):04X}")


x = gen.load_xref()
by = collections.defaultdict(list)
for off, (pc, vram, reg, stage) in x.items():
    if off != pc:                       # reads at PC are interrupt entry dummy reads
        by[func(pc)].append((off, vram, reg, stage))
for f, l in sorted(by.items(), key=lambda kv: -len(kv[1])):
    offs = sorted(o for o, *_ in l)
    runs = []
    for o in offs:
        if runs and o - runs[-1][1] <= 16:
            runs[-1][1] = o
        else:
            runs.append([o, o])
    banks = collections.Counter(o // 0x2000 for o in offs)
    vr = [v for _, v, r, _ in l if r == 2]
    print(f"{f:<34} {len(offs):6} bytes, {len(runs):4} runs, banks",
          " ".join(f"{b:02X}" for b in sorted(banks)),
          (f"| VRAM {min(vr):04X}-{max(vr):04X}" if vr else ""))
