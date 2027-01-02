#!/usr/bin/env python3
"""pce/src 를 만든다: 이식판의 완전한 한글 주석 소스. 이 폴더만 있으면 ca65 / ld65 로 조립된다(번역기도 아케이드 ROM도 필요 없다).
sh pce/src/build.sh 가 조립하고 체크섬을 견준다. 사용법: python3 pce/tools/build.py; python3 -I pce/tools/make_source.py"""
import collections, hashlib, os, re, shutil, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ROOT = os.path.dirname(P); G, A, OUT = P + "/gen", P + "/asm", P + "/src"
SETS = ("mikie", "mikiej"); roms = {s: open(f"{P}/build/{s}.pce", "rb").read() for s in SETS}; rdt = lambda p: open(p, encoding="utf-8").read()
shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT + "/gfx"); files = {}
def put(name, text, title=None):
    os.makedirs(os.path.dirname(f"{OUT}/{name}"), exist_ok=True); assert name not in files, name; files[name] = 1
    t = ("" if title is None else f"; {title}\n\n") + text.strip("\n"); t = "\n".join(l.rstrip() for l in t.split("\n")) + "\n"
    open(f"{OUT}/{name}", "w", encoding="utf-8").write(re.sub(r"\n{3,}", "\n\n", t))
hx = lambda d: ",".join(f"${x:02X}" for x in d)

# ---------------------------------------------------------------- 손으로 쓴 부분
NAMES = [("시작", "start"), ("프레임의 끝", "frame"), ("스프라이트", "sprites")]
part = re.split(r"^(?=; -{20,} )", rdt(A + "/video.s"), flags=re.M); assert len(part) == len(NAMES) + 1 and "\n        " not in part[0], [p[:90] for p in part]
for (t, n), body in zip(NAMES, part[1:]):
    head, body = body.split("\n", 1); head = head.lstrip("; -"); assert head.startswith(t), (head, t); put(f"video/{n}.asm", body, "화면, 손으로 쓴 부분 - " + head)
put("sound.asm", rdt(A + "/snd.s")); put("hw.inc", rdt(A + "/hw.inc"))
for s in SETS: put(f"gfx/{s}/gfx.inc", rdt(f"{G}/{s}/gfx.inc"), "이 폴더의 그림 자료에 딸린 값")
k = rdt(A + "/main.s")
for a, b in (("syms.inc", "ram.inc"), ("thunks.inc", "far_calls.asm"), ("snd.s", "sound.asm"), ("lowdata.inc", "small_tables.asm")):
    assert k.count(f'.include "{a}"') == 1, a; k = k.replace(f'.include "{a}"', f'.include "{b}"')
k, c = re.subn(r'^ +\.include "video\.s".*$', "".join(f'        .include "video/{n}.asm"\n' for _, n in NAMES).rstrip(), k, flags=re.M); assert c == 1
put("far_calls.asm", rdt(G + "/thunks.inc"), "먼 호출: 다른 코드 세그먼트의 루틴을 부르는 작은 연결 루틴. 자주 불리는 것은 매크로 farcall, 나머지는 번호로 far_small 을 거친다")
put("small_tables.asm", rdt(G + "/lowdata.inc"), "아케이드에서 코드 사이에 놓여 있던 작은 표. 오른쪽의 숫자 = 아케이드의 주소")

# ---------------------------------------------------------------- 옮긴 게임: 세그먼트마다 폴더 하나
game, c = re.subn(r"(; 75BC .*\n +rts)\n", r"\1                     ; PC 엔진판: 언제나 무료이므로 FREE PLAY를 쓰지 않는다\n", rdt(G + "/game.inc")); assert c == 1
segs = re.split(r'^\s*\.segment "(CODE\d)"\n', game, flags=re.M); inc = []; assert not segs[0].strip(); seen = collections.Counter()
for sg, body in zip(segs[1::2], segs[2::2]):
    n = int(sg[4:]); inc += ["", f'        .segment "{sg}"             ; 뱅크 {2 + 2 * n}-{3 + 2 * n}, $8000-$BFFF']
    q = re.split(r"^;@file (\w+)\n", body, flags=re.M); assert not q[0].strip(), q[0][:200]
    for n, t in zip(q[1::2], q[2::2]):
        seen[sg, n] += 1; f = f"{sg.lower()}/{n}{'_%d' % seen[sg, n] if seen[sg, n] > 1 else ''}.asm"; ad = re.findall(r"^\s+; ([0-9A-F]{4}) ", t, re.M)
        put(f, t, f"{sg}: 아케이드 코드 {ad[0]} - {ad[-1]} 를 옮긴 것(원본: src/main/{n}.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다" if ad else f"{sg}: 점프 표"); inc.append(f'        .include "{f}"')
k, c = re.subn(r'^ +\.include "game\.inc".*$', lambda m: "; 옮긴 게임: 6809 명령마다 그것을 대신하는 HuC6280 코드 위에 주석으로 남아 있다" + "\n".join(inc), k, flags=re.M); assert c == 1

# ---------------------------------------------------------------- 아케이드의 자료 $CF59-$FB78
SRC = ROOT + "/src/main/"; arcrom = open(ROOT + "/analysis/main/maincpu_6000.bin", "rb").read(); D0, D1 = 0xCF59, 0xFB79; own = set(); arc = []; pos = D0
for n in re.findall(r'INCLUDE "(data_\w+)\.asm"', rdt(SRC + "main.asm")):
    items, pend = [], []
    for l in rdt(SRC + n + ".asm").split("\n"):
        if not l.strip() or l.startswith("*"): pend.append(("; " + l[1:].strip()) if l.strip() else ""); continue
        m = re.match(r"^(\S*)\s*(.*?)\s*(?:; ([0-9A-F]{4})\b ?(.*))?$", l); lab, op, ad, com = m.groups()
        if lab: pend.append(lab + ":"); own.add(lab)
        if ad and op:
            if int(ad, 16) < D1: items.append((int(ad, 16), op, com.strip(), pend))
            pend = []
    if not items: continue
    ends = [x[0] for x in items[1:]] + [None]; arc.append((n, items, ends))
order = sorted(arc, key=lambda x: x[1][0][0]); arc = []
for j, (n, items, ends) in enumerate(order):
    ends[-1] = order[j + 1][1][0][0] if j + 1 < len(order) else D1
    L = [f'        .segment "{"ARC_LOW" if items[0][0] < 0xE000 else "ARC_HIGH"}"', ""]
    for (a, op, com, pre), e in zip(items, ends):
        assert a == pos and e > a, (n, hex(a), hex(pos), e); pos = e; d = arcrom[a - 0x6000:e - 0x6000]; L += pre; arg = op.split(None, 1)[1] if " " in op else ""
        kind = lambda d, a: "        .dbyt " + ",".join(f"${d[i] << 8 | d[i + 1]:04X}" for i in range(0, len(d), 2)) if op.startswith("FDB") and len(d) % 2 == 0 else "        .byte " + hx(d)
        if a < 0xE000 < e: h = 0xE000 - a; pieces = [(d[:h], a), (d[h:], 0xE000)]
        else: pieces = [(d, a)]
        for i, (x, b) in enumerate(pieces):
            if b == 0xE000 and a < 0xE000: L += ["", '        .segment "ARC_HIGH"        ; 여기부터 ROM 뱅크 0']
            t = f"        .res {len(x)},${x[0]:02X}" if len(set(x)) == 1 and len(x) > 32 else kind(x, b)
            ref = "  -> " + arg if op.startswith("FDB") and re.search(r"[a-z_]{3}", arg) else ""; L.append(t.ljust(40) + f" ; {b:04X}{ref}" + (f"  {com}" if com and not i else ""))
        if e == 0xE000: L += ["", '        .segment "ARC_HIGH"        ; 여기부터 ROM 뱅크 0']
    put(f"arcade_data/{n}.asm", "\n".join(L), f"아케이드 ROM의 자료(원본: src/main/{n}.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴"); arc.append(f"arcade_data/{n}.asm")
assert pos == D1, hex(pos)

# ---------------------------------------------------------------- 이름
note = {}
for l in rdt(SRC + "ram.inc").split("\n"):
    m = re.match(r"(\w+)\s+EQU\s+\$([0-9A-F]+)\s*(?:;\s*(.*))?$", l)
    if m: note[m[1]] = m[3] or ""
R1, R2 = [], []
for l in rdt(G + "/syms.inc").split("\n"):
    m = re.match(r"(\w+) = (\S+)", l)
    if m and m[1] not in own: v = int(m[2][1:], 16); (R1 if v < 0x6000 else R2).append(f"{m[1]:<23} = {m[2]}" + (f"   ; {note[m[1]]}" if note.get(m[1]) else ""))
put("ram.inc", "; 아케이드 프로그램의 변수. 주소가 아케이드와 같다: 작업 RAM $2800-$37FF, 색 RAM과 비디오 RAM의 사본 $3800-$3FFF. 워드는 상위 바이트가 먼저\n" + "\n".join(R1) + ("\n\n; 자료 중간의 이름\n" + "\n".join(R2) if R2 else ""))

# ---------------------------------------------------------------- 사운드 ROM: 자료만 읽히고 Z80 코드는 주소를 지키려고 남겨 둔다
snd = open(ROOT + "/rom/n10.6e", "rb").read(); items, pend = [], []
for n in re.findall(r'INCLUDE "(\w+)\.asm"', rdt(ROOT + "/src/sound/main.asm")):
    for l in rdt(f"{ROOT}/src/sound/{n}.asm").split("\n"):
        if not l.strip() or l.startswith(";"): pend.append(l); continue
        m = re.match(r"^(?:(\w+):)?\s*(.*?)\s*(?:; ([0-9A-F]{4})\b ?(.*))?$", l); lab, op, ad, com = m.groups()
        if lab: pend.append(f"; [{lab}]")
        if ad and op: items.append((int(ad, 16), op, com.strip(), pend, lab)); pend = []
items.sort(key=lambda x: x[0]); L = ['        .segment "ARCSND"', ""]; code = None; pos = 0
def flush(e):
    global code
    if code is None: return
    d = snd[code:e]; L.append(f"; Z80 코드 {code:04X}-{e - 1:04X}, 실행되지 않음(옮긴 것: sound.asm)"); L.extend("        .byte " + hx(d[i:i + 16]) for i in range(0, len(d), 16)); L.append(""); code = None
for i, (a, op, com, pre, lab) in enumerate(items):
    e = items[i + 1][0] if i + 1 < len(items) else 0x2000; assert a == pos and e > a, (hex(a), hex(pos)); pos = e
    if not re.match(r"(DB|DW|DS)\b", op):
        if code is None: code = a
        continue
    flush(a); d = snd[a:e]; L += pre; arg = op.split(None, 1)[1]
    t = f"        .res {len(d)},${d[0]:02X}" if len(set(d)) == 1 and len(d) > 32 else "        .word " + ",".join(f"${d[j] | d[j + 1] << 8:04X}" for j in range(0, len(d), 2)) if op.startswith("DW") and len(d) % 2 == 0 else "        .byte " + hx(d)
    L.append(t.ljust(40) + f" ; {a:04X}" + ("  -> " + arg if op.startswith("DW") and re.search(r"[a-z_]{3}", arg) else "") + (f"  {com}" if com else ""))
flush(0x2000)
put("rom_sound.asm", "\n".join(L), "아케이드 사운드 ROM(8 KB) 그대로. 소리 루틴(sound.asm)이 $6000의 창에서 음높이 표와 곡 자료를 읽는다: 원래 주소 | $6000.\n; 음표 = 길이와 음 번호가 든 한 바이트, $01-$19 = 명령. [이름] = 아케이드 소스(src/sound)의 이름")

# ---------------------------------------------------------------- 그림
cfg = rdt(G + "/mikie/pce.cfg"); assert cfg == rdt(G + "/mikiej/pce.cfg"); bank = {n: int(v) for n, v in re.findall(r"(\w+): type=export,value=(\d+)", cfg)}
PIC = [("COMBOS", "COMBOBANK", "combo", "타일 조합 표 2048개: (색 RAM 비트 5-7 = 번호 비트 8과 두 뒤집기, 타일 번호) -> BAT 워드. 앞 2 KB = 아래 바이트, 뒤 2 KB = 위 바이트. PC 엔진의 타일은 뒤집을 수 없어 뒤집은 그림을 따로 둔다"),
       ("PALETTES", "PALBANK", "palette", "색 뱅크 8개 x (배경 256색 + 스프라이트 256색), 9비트 색 G R B"),
       ("TILES", "TILEBANK", "tiles", "배경 타일, VDC 형식으로 32바이트씩. 시작할 때 모두 VRAM에 올린다"),
       ("SPRITES", "SPRBANK", "sprites", "스프라이트 무늬 512개(두 묶음 x 256), 16 x 16, 128바이트씩. 쓰일 때 캐시에 올린다")]
g = ["; 모두 아케이드의 그래픽 ROM과 색 PROM에서 만들었다(pce/tools/make_gfx.py). build.sh가 고른 세트의 폴더 gfx/mikie 나 gfx/mikiej 에서 읽는다"]
for sg, sy, n, t in PIC: g += ["", f'        .segment "{sg}"             ; 뱅크 {bank[sy]}부터', f"; {t}", f'        .incbin "{n}.bin"']; [shutil.copy(f"{G}/{s}/{n}.bin", f"{OUT}/gfx/{s}/") for s in SETS]
put("rom_gfx.asm", "\n".join(g), "그림 자료")

# ---------------------------------------------------------------- 맨 위 파일, 링커 설정, 조립 스크립트
put("mikie.asm", k.rstrip("\n") + "\n\n; 아케이드 ROM의 자료, 그림, 소리\n" + "".join(f'        .include "{f}"\n' for f in arc) + '        .include "rom_gfx.asm"\n        .include "rom_sound.asm"\n')
m1, rest = cfg.split("\n}\nSEGMENTS {"); s1, sy = rest.split("\n}\nSYMBOLS"); f = "file=%O,fill=yes,fillval=$FF;"; ml = m1.split("\n")
assert "K2:" in ml[1] and "K1:" in ml[3]
ml.insert(3, f" AL: start=${D0:04X},size=${0xE000 - D0:04X},{f}"); ml[3], ml[4] = ml[4], ml[3]; ml.insert(1, f" AH: start=$E000,size=${D1 - 0xE000:04X},{f}")
areas = sorted([(sg, bank[s]) for sg, s, *_ in PIC] + [("ARCSND", bank["SNDBANK"])], key=lambda x: x[1])
for (n, b), e in zip(areas, [x[1] for x in areas[1:]] + [32]): ml.append(f" R{n}: start=${'6000' if n == 'ARCSND' else '0000'},size=${(e - b) * 8192:X},{f}")
s1 += "\n ARC_LOW: load=AL,type=ro; ARC_HIGH: load=AH,type=ro;" + "".join(f"\n {n}: load=R{n},type=ro;" for n, _ in areas)
put("mikie.cfg", "# 256 KB HuCard: 8 KB 뱅크 32개가 이 차례로 놓인다. 뱅크 0 = $E000, 1 = $C000(아케이드 자료와 커널), 2부터 옮긴 게임(16 KB씩), 손으로 쓴 코드, 소리, 자료\n" + "\n".join(ml) + "\n}\nSEGMENTS {" + s1 + "\n}\nSYMBOLS" + sy)
put("build.sh", """#!/bin/sh
# 이 폴더에 mikie.pce 와 mikiej.pce(신입사원 석돌이)를 조립하고(cc65의 ca65, ld65) 완성된 ROM의 체크섬과 견준다. 하나만: sh build.sh mikiej
cd "$(dirname "$0")" || exit 1
for s in ${1:-mikie mikiej}; do
  ca65 -g -I gfx/$s --bin-include-dir gfx/$s -o $s.o mikie.asm && ld65 -C mikie.cfg -o $s.pce -m $s.map -Ln $s.lbl $s.o && rm $s.o || exit 1
  grep " $s.pce" checksums.sha256 | shasum -a 256 -c - || exit 1
done
"""); os.chmod(OUT + "/build.sh", 0o755); open(OUT + "/checksums.sha256", "w").write("".join(hashlib.sha256(roms[s]).hexdigest() + f"  {s}.pce\n" for s in SETS))
if os.path.exists(P + "/tools/src_readme.md"): shutil.copy(P + "/tools/src_readme.md", OUT + "/README.md")
r = subprocess.run(["sh", OUT + "/build.sh"], capture_output=True, text=True, cwd="/"); print((r.stdout + r.stderr)[:3000]); bad = 0
for s in SETS:
    rom = roms[s]; f = f"{OUT}/{s}.pce"; new = open(f, "rb").read() if os.path.exists(f) else b""; bad |= new != rom
    print(s, "같은 ROM:", new == rom, len(new), [hex(i) for i in range(min(len(new), len(rom))) if new[i] != rom[i]][:8])
    for x in ("pce", "lbl", "map"):
        if os.path.exists(f"{OUT}/{s}.{x}"): os.remove(f"{OUT}/{s}.{x}")
allt = "".join(rdt(f"{OUT}/{f}") for f in files); print(len(files), "개 파일", allt.count("\n"), "줄; 한글 주석 줄", sum(bool(re.search(r";.*[가-힣]", l)) for l in allt.split("\n"))); sys.exit(bad)
