#!/usr/bin/env python3
"""현재 notes를 반영한 소스를 화면에 보여준다 (파일은 쓰지 않는다).

usage: python3 -I tools/view.py [sound] START END [START END ...]     목록
       python3 -I tools/view.py [sound] --check START END [START END ...]  문제와 주석 비율
       python3 -I tools/view.py [sound] --xref ADDR ...               참조하는 주소
"""
import os
import re
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen  # noqa: E402

args = sys.argv[1:]
cpu = gen.Sound if args[:1] == ["sound"] else gen.Main
args = args[args[:1] == ["sound"]:]
g = cpu()
opt = args.pop(0) if args and args[0].startswith("--") else ""
nums = [int(x, 16) for x in args]
if opt == "--xref":
    for v in nums:
        print(f"{v:04X} {g.sym(v)}: " + " ".join(
            f"{a:04X}({g.ins[a][1].split()[0] if a in g.ins else 'data'})" for a in sorted(g.xref.get(v, []))))
    sys.exit()
for s, e in zip(nums[::2], nums[1::2]):
    if opt == "--check":
        code = [a for a in g.ins if s <= a < e]
        done = [a for a in code if a in g.notes.comment]
        run = best = at = 0
        for a in sorted(code):
            run = 0 if a in g.notes.comment or a in g.notes.header else run + 1
            if run > best:
                best, at = run, a
        auto = [n for a, n in sorted(g.name.items()) if s <= a < e and re.fullmatch(r"(sub|h|dat)_[0-9A-F]{4}", n)]
        nohead = [g.name[a] for a in sorted(code) if g.refs.get(a, set()) & {"call", "tcode"}
                  and a not in g.notes.header]
        print(f"{s:04X}-{e:04X}: 명령 {len(code)}, 주석 {len(done)} ({100 * len(done) // max(1, len(code))}%), "
              f"주석 없는 최장 구간 {best}개(끝 {at:04X})")
        print("  자동 이름 남음:", " ".join(auto) or "없음")
        print("  머리 주석 없는 루틴:", " ".join(nohead) or "없음")
        continue
    for line in g.lines:
        if s <= line[0] < e:
            print("\n".join(g.render(line)))
if opt == "--check":
    for p in g.notes.problems:
        print("PROBLEM", p)
