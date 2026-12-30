"""Summarise the bytes still emitted as raw data: per bank, and per reading routine."""
import collections
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[3]
head = re.compile(r"; -- (not reached|read by (\S+)|read as data): \$([0-9A-F]{4}), (\d+) bytes")
who, banks, big = collections.Counter(), collections.defaultdict(collections.Counter), []
for f in sorted((ROOT / "disasm/src").glob("*.s")):
    for line in f.read_text().splitlines():
        m = head.search(line)
        if m:
            tag, n = m[2] or m[1], int(m[4])
            who[tag] += n
            banks[f.stem][tag] += n
            big.append((n, f.stem, m[3], tag))
for g, c in banks.items():
    print(f"{g:7} {sum(c.values()):6} ", ", ".join(f"{t} {n}" for t, n in c.most_common(4)))
print("by reader:", ", ".join(f"{t} {n}" for t, n in who.most_common(14)))
