#!/usr/bin/env python3
"""Print the instructions reachable from entry points in a listing, following branches and
in-function jumps (not calls). Usage: python3 -I flow.py <listing> <hexaddr> [...]"""
import re
import sys

LINE = re.compile(r"^(\S+)\s+(0x[0-9A-F]+)\s+((?:[0-9A-F]{2} )+)\s*(\S+)\s?(.*)$")
ins, order, entries, pending = {}, [], {}, None
for raw in open(sys.argv[1]):
    m = re.match(r"^; ---- (\S+) ----", raw)
    if m:
        pending = m[1]
        continue
    m = LINE.match(raw.rstrip("\n"))
    if not m:
        continue
    addr, off, data, mn, op = m.groups()
    ins[addr] = (off, len(data.split()), mn, op)
    order.append(addr)
    if pending:
        entries[addr], pending = pending, None


def target(addr, op):
    t = op.split(",")[-1].strip()
    if not t.startswith("0x"):
        return None
    prefix = addr.rsplit("::", 1)[0] + "::" if "::" in addr else ""
    key = prefix + f"{int(t, 16):04x}"
    return key if key in ins else f"{int(t, 16):04x}"


def nxt(addr, size):
    prefix = addr.rsplit("::", 1)[0] + "::" if "::" in addr else ""
    return prefix + f"{int(addr.split('::')[-1], 16) + size:04x}"


for start in sys.argv[2:]:
    seen, work = set(), [start]
    while work:
        a = work.pop()
        if a in seen or a not in ins:
            continue
        seen.add(a)
        _, size, mn, op = ins[a]
        if mn in ("RTS", "RTI"):
            continue
        if mn == "JMP":
            t = None if op.startswith("(") else target(a, op)
            if t and (t not in entries or t == start):
                work.append(t)
            continue
        branch = mn in ("BCC", "BCS", "BEQ", "BNE", "BMI", "BPL", "BVC", "BVS", "BRA") or mn[:3] in ("BBR", "BBS")
        if branch:
            t = target(a, op)
            if t:
                work.append(t)
        if mn != "BRA":
            work.append(nxt(a, size))
    print(f"\n=== {start} {entries.get(start, '')} ({len(seen)} instructions)")
    prev_end = None
    for a in sorted(seen):
        off, size, mn, op = ins[a]
        if prev_end and prev_end != a:
            print("      ...")
        note = ""
        if mn in ("JSR", "BSR", "JMP") and not op.startswith("("):
            t = target(a, op)
            if t in entries:
                note = f"   ; {entries[t]}"
        print(f"{a}  {mn} {op}{note}")
        prev_end = nxt(a, size)
