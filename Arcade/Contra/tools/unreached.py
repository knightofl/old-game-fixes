#!/usr/bin/env python3
"""Check analysis/map/unreached.txt against the coverage (analysis/coverage/*.cov and runtime/log/*.cov) and write docs/unreached-code.md. Reports never executed code without a class and entries that do run."""
import os, re, subprocess
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAME = {"N": "참조 없음", "T": "게임 데이터가 고르지 않음", "I": "조건이 성립할 수 없음", "H": "하드웨어 불량일 때만", "F": "기록 부족이나 넘침", "R": "플레이에서 가능하지만 만나지 못함"}
E = [re.match(r"(\w+) ((?:b\w:)?)(\w{4})-(\w{4}) (\w) (.*)", l).groups() for l in open(ROOT + "/analysis/map/unreached.txt") if l[0] != "#"]
out, bad, table = {}, [], {}
for cpu in ("main", "sound"):
    import sys; sys.argv = ["", cpu]; import importlib.util, io, contextlib
    spec = importlib.util.spec_from_file_location("cov_" + cpu, ROOT + "/tools/coverage.py"); M = importlib.util.module_from_spec(spec); sys.path.insert(0, ROOT + "/tools")
    with contextlib.redirect_stdout(io.StringIO()): spec.loader.exec_module(M)
    n = [0] * len(E)
    for b, a in M.miss:
        h = [i for i, e in enumerate(E) if e[0] == cpu and (int(e[1][1:-1], 16) if e[1] else None) == b and int(e[2], 16) <= a <= int(e[3], 16)]
        if h: n[h[0]] += 1
        else: bad.append(f"no class: {cpu} {M.fmt((b, a))}")
    rows = [(e, k) for e, k in zip(E, n) if e[0] == cpu]; bad += [f"runs now: {cpu} {e[1]}{e[2]}" for e, k in rows if not k]; table[cpu] = ([r for r in rows if r[1]], len(M.miss), len(M.ks))
print("\n".join(bad) or "all never executed code has a class")
L = ["# 한 번도 실행되지 않은 코드", "", "`tools/unreached.py`가 `analysis/map/unreached.txt`와 실행 기록(`analysis/coverage/*.cov`, `runtime/log/*.cov`)으로 만든다. 실행 여부는 관찰(OBSERVED), 이유는 리스팅에서 얻은 판단(INFERRED)이다.", ""]
L += ["| 이유 | 메인 (명령 수) | 사운드 (명령 수) |", "|---|---|---|"]
for c, t in NAME.items(): L.append(f"| {t} | " + " | ".join(str(sum(k for e, k in table[x][0] if e[4] == c)) for x in ("main", "sound")) + " |")
L.append("| 합계 / 전체 명령 | " + " | ".join(f"{table[x][1]} / {table[x][2]}" for x in ("main", "sound")) + " |")
for x, t in (("main", "메인 CPU"), ("sound", "사운드 CPU")):
    for c, u in NAME.items():
        r = [(e, k) for e, k in table[x][0] if e[4] == c]
        if r: L += ["", f"## {t}: {u}", "", "| 주소 | 명령 수 | 내용 |", "|---|---|---|"] + [f"| {e[1]}{e[2]}{'-' + e[3] if e[3] != e[2] else ''} | {k} | {e[5]} |" for e, k in r]
open(ROOT + "/docs/unreached-code.md", "w").write("\n".join(L) + "\n")
