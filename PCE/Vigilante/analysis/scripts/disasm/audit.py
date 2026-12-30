"""Checks that a byte-identical build cannot make: code/data misclassification and unsymbolised references.
usage: python3 -I audit.py   (writes analysis/phase4/audit.txt)"""
import collections
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import gen

cdl = gen.load_cdl()[0]
code = gen.discover(cdl, gen.tables())
xref = gen.load_xref()
sym = gen.names()
reader = gen.reader_names(code, sym)
out = []

src = collections.Counter()
for o, i in code.ins.items():
    src[code.source[o]] += i.len
out.append(f"instruction bytes by evidence: {dict(src)}")

# 1. never-executed instructions whose bytes some routine read as data
sus = collections.defaultdict(list)
for o, i in code.ins.items():
    if cdl[o] & gen.CDL_CODE:
        continue
    for k in range(o, o + i.len):
        r = xref.get(k)
        if r and r[0] != k and not (k - 8 <= r[0] <= k + 8):     # reads right at the PC are interrupt entry
            sus[reader(r[0])].append(k)
out.append(f"\n[1] unexecuted instruction bytes that were read as data: {sum(map(len, sus.values()))}")
for f, l in sorted(sus.items(), key=lambda kv: -len(kv[1])):
    out.append(f"    by {f}: {len(l)} bytes, 0x{min(l):05X}-0x{max(l):05X}")

# 2. unexecuted code by 8 KiB bank and provenance
per = collections.Counter()
for o, i in code.ins.items():
    if not cdl[o] & gen.CDL_CODE:
        per[(o // 0x2000, code.source[o])] += i.len
out.append("\n[2] never-executed instruction bytes (bank, evidence): " +
           ", ".join(f"{b:02X}/{s}={n}" for (b, s), n in sorted(per.items())))

# 4. does every format get read by the routine it was derived from?
ann = gen.data.annotate(gen.ROM, {o for o in range(gen.SIZE) if code.owner[o] is not None}
                        | {o for t, n, *_ in gen.tables() for o in range(t, t + 2 * n)}, gen.all_script_seeds(code, xref, sym)[0], gen.cpu_of,
                        tables=gen.table_roots(code))
matrix = collections.defaultdict(collections.Counter)
for start, (n, _) in ann.atoms.items():
    for k in range(start, start + n):
        r = xref.get(k)
        if r and r[0] != k:
            matrix[ann.kind[start]][reader(r[0])] += 1
out.append("\n[4] format -> routines that actually read it (bytes, first reader only)")
for kind, c in sorted(matrix.items()):
    total = sum(c.values())
    out.append(f"    {kind:12} {total:7}  " + ", ".join(f"{f} {v}" for f, v in c.most_common(7)))

# 3. source operands that still name a ROM address by number
rows = collections.Counter()
examples = []
for f in sorted((gen.OUT / "src").glob("*.s")):
    for line in f.read_text().splitlines():
        line = line.replace("+$8000)", ")")             # offset of an animation label, not an address
        m = re.match(r"    [a-z]{3}\d? +.*?(?<![#<>a-zA-Z_])\$([4-9A-F][0-9A-F]{3})\b.*; [0-9A-F]{4} ", line)
        if m:
            rows[f.stem] += 1
            examples.append(f"{f.stem}: {line.strip()}")
out.append(f"\n[3] instructions with a numeric operand in $4000-$FFFF: {sum(rows.values())} {dict(rows)}")
out += ["    " + e for e in examples]
(gen.PH4 / "audit.txt").write_text("\n".join(out) + "\n")
print("\n".join(out[: out.index(next(x for x in out if x.startswith(chr(10) + "[3]"))) + 1]))
