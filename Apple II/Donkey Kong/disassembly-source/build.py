#!/usr/bin/env python3
"""Donkey Kong (Apple II) 디스크 이미지 빌드 스크립트.

사용법:
    python build.py                 세 버전을 모두 빌드하고 SHA-1 을 확인
    python build.py original        원본만 (original, v1.0, v1.0b)
    python build.py v1.0 --infinite-lives   목숨이 줄지 않는 테스트용
    python build.py v1.0 --no-check         소스를 고친 뒤 해시 비교 없이 빌드

cc65 패키지의 ca65 와 ld65 가 PATH 에 있거나, 환경 변수 CC65_BIN 에 폴더가 지정되어 있어야 한다.
"""
import hashlib, os, shutil, subprocess, sys

ROOT = os.path.dirname(os.path.abspath(__file__))
SRC, OUT = os.path.join(ROOT, "src"), os.path.join(ROOT, "build")
VERSIONS = {
    "original": (0, "430b_Donkey_Kong_original.dsk", "6c7928a9c6d64f2c659c343189664acca3be5c28"),
    "v1.0":     (1, "430b_Donkey_Kong_FIX.dsk",      "bb1e7559e11b2fce5b3495087e8bdbcf0a24fb42"),
    "v1.0b":    (2, "430b_Donkey_Kong_FIX_b.dsk",    "b297afbe2a02d5ebc576090af563fcc47d7cbddc"),
}
SECTOR, DISK = 256, 35 * 16 * 256


def tool(name):
    d = os.environ.get("CC65_BIN")
    p = shutil.which(name, path=d) if d else shutil.which(name)
    if not p:
        sys.exit(f"{name} 을(를) 찾을 수 없습니다. cc65 를 설치하거나 CC65_BIN 을 지정하세요.")
    return p


def run(*a):
    r = subprocess.run(a, cwd=ROOT)
    if r.returncode:
        sys.exit(r.returncode)


def read(p):
    with open(p, "rb") as f:
        return f.read()


def assemble(src, tag, *defs):
    obj = os.path.join(OUT, tag + ".o")
    run(tool("ca65"), "-g", *defs, "--list-bytes", "12", "-l", os.path.join(OUT, tag + ".lst"),
        os.path.join(SRC, src), "-o", obj)
    return obj


def put_down(disk, data, track, sector=15):
    """로더와 LoadStage 는 섹터 15 -> 0, 트랙 감소 순서로 읽는다. 같은 순서로 배치한다."""
    for i in range(0, len(data), SECTOR):
        o = (track * 16 + sector) * SECTOR
        disk[o:o + SECTOR] = data[i:i + SECTOR]
        sector -= 1
        if sector < 0:
            sector, track = 15, track - 1


def build(name, infinite, check):
    ver, fname, sha = VERSIONS[name]
    tag = name.replace(".", "_") + ("_inf" if infinite else "")
    base = os.path.join(OUT, tag)
    o = assemble("main.s", tag, "-D", f"VERSION={ver}", "-D", f"INFINITE_LIVES={int(infinite)}")
    run(tool("ld65"), "-C", "dkong.cfg", "-o", base, "-Ln", base + ".lbl", o)
    o = assemble("boot.s", "boot")
    run(tool("ld65"), "-C", "boot.cfg", "-o", os.path.join(OUT, "boot"), o)
    objs = [assemble(f"stage{i}.s", f"stage{i}") for i in range(4)]
    run(tool("ld65"), "-C", "stages.cfg", "-o", os.path.join(OUT, "stages"), *objs)

    disk = bytearray(DISK)
    b0, b1 = read(os.path.join(OUT, "boot.b0")), read(os.path.join(OUT, "boot.b1"))
    disk[0:len(b0)] = b0                                   # 트랙 0 섹터 0
    disk[SECTOR:SECTOR + len(b1)] = b1                     # 트랙 0 섹터 1-9
    put_down(disk, read(base + ".prog"), 14)               # 본체 $0800-$9FFF
    A = lambda n: read(os.path.join(ROOT, "assets", n))
    put_down(disk, A("menu.bin"), 0x10)                    # 타이틀 메뉴
    screens = ["stage0_barrels", "stage1_rivets", "stage2_elevators", "stage3_conveyors"]
    for i, s in enumerate(screens):
        put_down(disk, read(os.path.join(OUT, f"stages.s{i}")), 0x11 + 3 * i)  # 스프라이트 4KB
        put_down(disk, A(s + ".bin"), 0x13 + 3 * i)                           # 배경 8KB
    disk[(34 * 16 + 15) * SECTOR:] = A("t34s15.bin")       # 게임이 읽지 않는 마지막 섹터

    if infinite:
        fname = fname.replace(".dsk", "_infinite_lives.dsk")
    path = os.path.join(OUT, fname)
    with open(path, "wb") as f:
        f.write(disk)
    got = hashlib.sha1(disk).hexdigest()
    ok = "" if infinite or not check else ("  일치" if got == sha else f"  불일치! 기대값 {sha}")
    print(f"{fname}  SHA-1 {got}{ok}")
    return not check or infinite or got == sha


def main():
    args = sys.argv[1:]
    infinite, check = "--infinite-lives" in args, "--no-check" not in args
    names = [a for a in args if not a.startswith("-")] or list(VERSIONS)
    bad = [n for n in names if n not in VERSIONS]
    if bad:
        sys.exit(f"알 수 없는 버전: {bad}. {list(VERSIONS)} 중에서 고르세요.")
    os.makedirs(OUT, exist_ok=True)
    if not all([build(n, infinite, check) for n in names]):
        sys.exit(1)


if __name__ == "__main__":
    main()
