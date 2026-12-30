"""Compact view of the generated source for reading: several instructions per line, bytes dropped.
usage: view.py <group> <start hex> <end hex>      e.g. view.py main 4000 5000
A leading '?' marks code that was never executed in the recorded runs."""
import pathlib, re, sys
ROOT = pathlib.Path(__file__).resolve().parents[3]
g, a, b = sys.argv[1], int(sys.argv[2], 16), int(sys.argv[3], 16)
pat = re.compile(r"^    (\S.*?)\s*; ([0-9A-F]{4}) ([0-9A-F]{2}(?: [0-9A-F]{2})*)( \[\w+\])?$")
out, buf, pc, start = [], [], None, None
pend = []
def flush():
    global buf, start
    if buf:
        out.append(f" {start:04X} " + "; ".join(buf))
    buf, start = [], None
on = False
for line in (ROOT / "disasm/src" / f"{g}.s").read_text().splitlines():
    m = pat.match(line)
    if m:
        pc = int(m[2], 16)
        if pc >= b: break
        on = pc >= a
        if on:
            out += pend; pend = []
            if start is None: start = pc
            buf.append(("?" if m[4] else "") + re.sub(r"\s+", " ", m[1]))
            if m[1].split()[0] in ("rts","rti","jmp","bra","jsr") and len(buf) > 5 or len(buf) > 9: flush()
        else: pend = []
        continue
    flush()
    if not line.strip(): continue
    if line.startswith("; ===="): continue
    if on: out.append(line.strip()[:220])
    else: pend.append(line.strip()[:220])
flush()
print("\n".join(out))
