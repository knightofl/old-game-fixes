"""Condense the boss defeat traces of probe_box.lua. usage: python3 -I defeat.py -> analysis/phase6/defeat.txt"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[3]
KEEP = {0x91, 0x93, 0x96, 0x99, 0x9B, 0xAE, 0xAF, 0x50, 0x51, 0x52, 0x54, 0x55, 0x5C, 0x5D, 0x5E, 0x58, 0x59, 0x5A, 0x5B, 0x78, 0x79,
        0x7A, 0x7B, 0x7C, 0xA4, 0xA5, 0xE4, 0xDC, 0xDD, 0xDE, 0xDF} | set(range(0x20, 0x50)) | set(range(0x10, 0x1E))
NOISE = set(range(0x20, 0x40)) - {0x31, 0x32} | {0x2C, 0x2D, 0x2E, 0x2F, 0xAE, 0xAF}
best = {}
for f in sorted((ROOT / "analysis/phase6/dynamic").rglob("*.box")):
    traces, cur = [], None
    for line in f.read_text().splitlines():
        if m := re.match(r"dead (\d+) stage (\d)", line):
            cur = {"file": f.name, "stage": int(m[2]), "rows": [], "ev": None, "done": False}
            traces.append(cur)
        elif cur is None:
            continue
        elif m := re.match(r"obj \+(\d+) slot (\d+) ([0-9A-F]{2})/(\d+)", line):
            t = int(m[3], 16)
            if t in KEEP and not (t in NOISE):
                cur["rows"].append((int(m[1]), f"${t:02X}" + (f".{m[4]}" if t >= 0x80 else "")))
        elif m := re.match(r"\+(\d+) ev ca=(..) db=(..) dd=(..) stage=(\d)", line):
            ev = m.groups()[1:]
            if ev != cur["ev"]:
                cur["rows"].append((int(m[1]), f"[events={ev[0]} spawn={ev[1]} boss={ev[2]} stage={ev[3]}]"))
                cur["done"] |= int(ev[1 - 1], 16) & 1 == 1
                cur["ev"] = ev
    for t in traces:
        old = best.get(t["stage"])
        if old is None or (t["done"], -len(t["rows"])) > (old["done"], -len(old["rows"])):
            best[t["stage"]] = t
out = ["# 보스 게이지 0 이후의 관측 (+프레임 객체.상태). 게이지는 시험용으로 3까지 낮췄고, 마지막 타격은 봇이 넣었다."]
for s, t in sorted(best.items()):
    out.append(f"\nstage {s + 1} ({t['file']})")
    frames = {}
    for fr, what in t["rows"]:
        frames.setdefault(fr, []).append(what)
    out += [f"  +{fr:<5}{' '.join(w)}" for fr, w in frames.items()]
(ROOT / "analysis/phase6/defeat.txt").write_text("\n".join(out) + "\n")
print("\n".join(out))
