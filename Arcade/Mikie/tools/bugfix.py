#!/usr/bin/env python3
"""원작 버그를 고친 ROM 세트를 만든다. src/와 원본 ROM은 바뀌지 않고, 고친 곳 밖의 주소도 그대로다.

usage (mikiehs는 hs/tools/bugfix.py): python3 -I tools/bugfix.py [path] [rank] [items] [aim] [patrol] [sound]     기본: sound를 뺀 다섯 가지
  path    $AB88, $ABB0  추적자가 없는 장애물을 피하거나 있는 장애물을 못 보던 길 찾기 (추적이 조금 더 정확해진다)
  rank    $7650         순위표의 STEP 8 이상이 2, 1280 등으로 나오던 것
  items   $8A62 등      물건이 떨어진 자리의 표시가 일찍 사라지던 것
  aim     $88B0         던질 상대로 없는 적을 고르던 것
  patrol  $B724         복도의 두 번째 추적자가 멈춘 채로 남던 것
  sound   사운드 $1DF9  효과음 $0B의 둘째 채널이 첫 음에서 끝나던 것. 원작에서 들리던 소리가 바뀌므로 기본에서 뺐다
출력: build_fix/<이름>/mikie.zip (전체 세트), 고친 소스는 build_fix/<이름>/src. 자가 진단의 ROM 합도 맞춘다.
"""
import os
import re
import shutil
import sys
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))
import asm6809  # noqa: E402
import asmz80  # noqa: E402
from build import CPUS  # noqa: E402

ORDER = ["path", "rank", "items", "aim", "patrol", "sound"]
SKIP = ["JSR    item_slot_skip", "NOP", "NOP", "NOP"]
# 이름: [(파일, 첫 주소, 끝 주소, 새 줄)]. 그 주소를 가진 소스 줄을 통째로 바꾼다. "이름:"은 라벨이다.
FIXES = {
    "path": [("main/enemy_path.asm", 0xAB88, 0xAB88, ["LDA    <tmp_55"]),
             ("main/enemy_path.asm", 0xABB0, 0xABB0, ["BHI    leg_up_blocked_next"])],
    "rank": [("main/screen_tasks.asm", 0x7650, 0x7650, ["BRA    rank_step_print"])],
    "items": [("main/item_throw.asm", 0x8A62, 0x8A64, SKIP), ("main/item_throw.asm", 0x8A9C, 0x8A9E, SKIP),
              ("main/item_throw.asm", 0x8B14, 0x8B16, SKIP), ("main/item_throw.asm", 0x8B4D, 0x8B4F, SKIP[:2])],
    "aim": [("main/item_throw.asm", 0x88B0, 0x88B1, ["aim_add:", "JMP    aim_add_check", "aim_add_go:"])],
    "patrol": [("main/enemies_hall2.asm", 0xB724, 0xB727, ["JSR    patrol_start_dir", "NOP"])],
    "sound": [("sound/sound_fx.asm", 0x1DF9, 0x1DF9, ["JR     Z,fx0c_next_group"])],
}
# 빈 공간(mikie $FB79)에 넣는 새 루틴
EXTRA = {
    "items": ["* 물건이 2개 이상 남은 자리도 한 자리로 센다. 1개면 부른 곳으로 돌아가지 않고 그리기로 간다",
              "item_slot_skip:", "CMPA   #$01", "BEQ    item_slot_one", "DEC    <tmp_51", "RTS",
              "item_slot_one:", "LEAS   <<2,S", "LDA    <stage", "CMPA   #$05", "LBEQ   loc_8B9E", "JMP    loc_8B89"],
    "aim": ["* 쓰고 있지 않은 객체(+0 = 0)는 조준 후보에 넣지 않는다",
            "aim_add_check:", "TST    <-$28,Y", "BEQ    aim_add_none", "CLRA", "LDB    <<4,U", "JMP    aim_add_go",
            "aim_add_none:", "RTS"],
    "patrol": ["* 멈춰 있었으면(방향 0) 마지막 가로 방향으로 다시 걷는다",
               "patrol_start_dir:", "LDA    <<8,X", "BNE    patrol_start_ok", "LDA    <<7,X", "STA    <<8,X",
               "patrol_start_ok:", "LSRA", "LSLA", "RTS"],
}
SUMS, FREE, LAST_SUM, PREFIX, ZIP = 0xFB6D, 0xFB79, 0x2DAF, "", os.path.join(ROOT, "mikie.zip")
if os.path.exists(os.path.join(ROOT, "analysis", "set.json")):      # mikiehs: 같은 코드가 다른 주소에 있다
    ORDER.remove("sound")
    MOVE = {0xAB88: 0xAB82, 0xABB0: 0xABAA, 0x7650: 0x763B, 0x8A62: 0x8A59, 0x8A64: 0x8A5B, 0x8A9C: 0x8A93, 0x8A9E: 0x8A95,
            0x8B14: 0x8B0B, 0x8B16: 0x8B0D, 0x8B4D: 0x8B44, 0x8B4F: 0x8B46, 0x88B0: 0x889B, 0x88B1: 0x889C,
            0xB724: 0xB6FE, 0xB727: 0xB701}
    FIXES = {k: [(f, MOVE[lo], MOVE[hi], new) for f, lo, hi, new in FIXES[k]] for k in ORDER}
    EXTRA["items"] = [x.replace("loc_8B9E", "loc_8B95").replace("loc_8B89", "loc_8B80") for x in EXTRA["items"]]
    SUMS, FREE, LAST_SUM, PREFIX, ZIP = 0xF9A3, 0xF9AF, 0x19DD, "mikiehs/", os.path.join(os.path.dirname(ROOT), "mikie.zip")
DEFAULT = [n for n in ORDER if n != "sound"]


def fmt(line, tag, main):
    if line.startswith("*"):
        return line + "\n"
    if line.endswith(":"):
        return (line[:-1] if main else line) + "\n"
    return f"        {line:32}; FIX {tag}\n"


def replace(path, lo, hi, new):
    out, seen = [], []
    for line in open(path):
        m = None if line[0] in "*;" else re.search(r"; ([0-9A-F]{4})\b", line)
        a = int(m[1], 16) if m else -1
        if lo <= a <= hi:
            out += [] if seen else new
            seen.append(a)
        else:
            out.append(line)
    if not seen or seen[0] != lo or seen[-1] != hi:
        sys.exit(f"${lo:04X}-${hi:04X} not found in {path}")
    open(path, "w").write("".join(out))


def total(b):
    return sum(b) & 0xFFFF


def main():
    want = [n for n in ORDER if n in (sys.argv[1:] or DEFAULT)]
    if set(sys.argv[1:]) - set(ORDER):
        sys.exit(__doc__)
    out = os.path.join(ROOT, "build_fix", "-".join(want))
    src = os.path.join(out, "src")
    shutil.rmtree(out, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, "src"), src)
    for name in want:
        for file, lo, hi, new in FIXES[name]:
            replace(os.path.join(src, file), lo, hi, [fmt(n, name, file.startswith("main")) for n in new])
    extra = [fmt(n, name, True) for name in want for n in EXTRA.get(name, [])]
    asm = lambda: asm6809.assemble(os.path.join(src, "main", "main.asm"))[0]
    snd = lambda: asmz80.assemble(os.path.join(src, "sound", "main.asm"))[0]
    # 메인: 앞 네 구간은 표의 합을 고치고, 표가 들어 있는 마지막 구간은 빈 공간의 바이트로 합을 맞춘다
    misc = os.path.join(src, "main", "data_misc.asm")
    fill = "        FILL   $FF,$FFF0-*\n"
    replace(misc, FREE, FREE, extra + [fill])
    img = asm()
    sums = [total(img[i:i + 0x2000]) for i in range(0, 0x8000, 0x2000)] + [LAST_SUM]
    replace(misc, SUMS, SUMS, ["        FDB    " + ",".join(f"${s:04X}" for s in sums) + "  ; 고친 ROM의 합\n"])
    less = (total(asm()[0x8000:]) - sums[4]) & 0xFFFF
    if less:
        s = open(misc).read()
        n, rest = divmod(less, 0xFF)
        pad = (f"        FILL   $00,{n}\n" if n else "") + f"        FCB    ${0xFF - rest:02X}\n"
        open(misc, "w").write(s.replace(fill, "* 자가 진단의 합을 맞추는 값\n" + pad + fill))
    img = asm()
    assert len(img) == 0xA000 and [total(img[i:i + 0x2000]) for i in range(0, 0xA000, 0x2000)] == sums
    # 사운드: $0141의 비교값(상위)과 끝의 빈 공간으로 맞춘다
    z = bytearray(snd())
    old = open(os.path.join(ROOT, "rom", CPUS[1][4][0][0]), "rb").read()
    if bytes(z) != old:
        assert z[0x141] == 0xFE and z[0x142] == 0xDF and z[0x146] == 0xFE and set(z[0x1F2B:]) == {0xFF}
        for high in range(0xDF, 0xC0, -1):
            z[0x142] = high
            less = (total(z) - (high << 8 | z[0x147])) & 0xFFFF
            if less <= 0xFF * 100:
                break
        for i in range(0x1F2B, 0x2000):
            d = min(less, 0xFF)
            z[i] -= d
            less -= d
        assert not less and total(z) == z[0x142] << 8 | z[0x147]
        print(f"사운드 ROM 합 ${total(z):04X} ($0142와 $1F2B 뒤는 조립한 뒤에 고침)")
    new = {}
    for cpu, _, base, _, parts in CPUS:
        for name, addr, n in parts:
            new[name] = bytes((img if cpu == "main" else z)[addr - base:addr - base + n])
            ref = open(os.path.join(ROOT, "rom", name), "rb").read()
            runs = []
            for a in (i + addr for i in range(n) if new[name][i] != ref[i]):
                if runs and a - runs[-1][1] <= 4:
                    runs[-1][1] = a
                else:
                    runs.append([a, a])
            print(f"{name:9}", " ".join(f"${a:04X}-${b:04X}" for a, b in runs) or "원본과 같음")
    with zipfile.ZipFile(ZIP) as a, \
            zipfile.ZipFile(os.path.join(out, "mikie.zip"), "w", zipfile.ZIP_DEFLATED) as b:
        for n in a.namelist():
            b.writestr(n, n.startswith(PREFIX) and new.pop(n[len(PREFIX):], None) or a.read(n))
    assert not new, "zip에 없는 ROM: " + " ".join(new)
    print("수정:", *want, "->", os.path.relpath(os.path.join(out, "mikie.zip"), ROOT))


main()
