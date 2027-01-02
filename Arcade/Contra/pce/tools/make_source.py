#!/usr/bin/env python3
"""pce/src 를 만든다: 이식판의 완전한 주석 달린 소스. 이 폴더만 있으면 ca65 / ld65 로 조립된다(번역기도 아케이드 ROM도 필요 없다).
sh pce/src/build.sh 가 조립하고 체크섬을 견준다. 사용법: python3 -I pce/tools/build.py gfx snd; python3 -I pce/tools/make_source.py"""
import collections, hashlib, json, os, re, shutil, subprocess, sys
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); ROOT = os.path.dirname(P); G, A, OUT = P + "/gen", P + "/asm", P + "/src"
rom = open(P + "/build/contra.pce", "rb").read(); rdt = lambda p: open(p, encoding="utf-8").read(); rdb = lambda n: open(f"{G}/{n}.bin", "rb").read()
shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT + "/gfx"); files = {}
def put(name, text, title=None):
    os.makedirs(os.path.dirname(f"{OUT}/{name}"), exist_ok=True); assert name not in files, name; files[name] = 1
    t = ("" if title is None else f"; {title}\n\n") + text.strip("\n"); t = "\n".join(l.rstrip() for l in t.split("\n")) + "\n"
    open(f"{OUT}/{name}", "w", encoding="utf-8").write(re.sub(r"\n{3,}", "\n\n", t))
hx = lambda d: ",".join(f"${x:02X}" for x in d)

# ---------------------------------------------------------------- 손으로 쓴 부분
NAMES = [("시작", "start"), ("프레임의 끝", "frame"), ("배경 타일", "background"), ("한 화면짜리", "scenes"), ("글자 화면", "text_pages"), ("점수 줄", "score_line"), ("스프라이트", "sprites"), ("색", "colors")]
part = re.split(r"^(?=; -{20,} )", rdt(A + "/video.s"), flags=re.M); vid = []; assert len(part) == len(NAMES) + 1 and "\n        " not in part[0], [p[:90] for p in part]
for (t, n), body in zip(NAMES, part[1:]):
    head, body = body.split("\n", 1); head = head.lstrip("; -"); assert head.startswith(t), (head, t); put(f"video/{n}.asm", body, "화면, 손으로 쓴 부분 - " + head); vid.append(n)
put("sound.asm", rdt(A + "/snd.s").replace('.include "snd.inc"', '; 표 S_... 와 I_...: rom_sound.asm')); put("hw.inc", rdt(A + "/hw.inc")); put("gfx.inc", rdt(G + "/gfx.inc"), "gfx/ 의 그림 자료에 딸린 번호와 표")
k = rdt(A + "/main.s")
for a, b in (('.include "syms.inc"', '.include "ram.inc"'), ('.include "thunks.inc"', '.include "far_calls.asm"'), ('.include "snd.s"', '.include "sound.asm"'), ('.include "tables.inc"', '.include "tables.asm"')):
    assert k.count(a) == 1, a; k = k.replace(a, b)
k = re.sub(r'^ +\.include "video\.s".*$', "".join(f'        .include "video/{n}.asm"\n' for n in vid).rstrip(), k, flags=re.M)
put("far_calls.asm", rdt(G + "/thunks.inc"), "먼 호출: 다른 코드 세그먼트의 루틴을 부르는 작은 연결 루틴. 자주 불리는 것은 매크로 farcall, 나머지는 번호로 far_small 을 거친다")
put("tables.asm", rdt(G + "/tables.inc"), "아케이드의 고정 ROM($8000-$FFFF)에 있던 표. 여기서는 $8000부터 모아 놓는다. 오른쪽의 숫자 = 아케이드의 주소. 워드는 상위 바이트가 먼저(.dbyt)")

# ---------------------------------------------------------------- 옮긴 게임: 세그먼트마다 폴더 하나
segs = re.split(r'^\s*\.segment "(CODE\d|NATIVE)"\n', rdt(G + "/game.inc"), flags=re.M); inc = []; home = {}; assert not segs[0].strip(); seen = collections.Counter()
for sg, body in zip(segs[1::2], segs[2::2]):
    inc += ["", f'        .segment "{sg}"' + (f"             ; 뱅크 {4 + 2 * int(sg[4:])}-{5 + 2 * int(sg[4:])}, $A000-$DFFF" if sg != "NATIVE" else "")]
    q = re.split(r"^;@file (\w+)\n", body, flags=re.M)
    if q[0].strip(): put(f"{sg.lower()}/start.asm", q[0], f"{sg}의 앞부분"); inc.append(f'        .include "{sg.lower()}/start.asm"')
    for n, t in zip(q[1::2], q[2::2]):
        seen[sg, n] += 1; f = f"{sg.lower()}/{n}{'_%d' % seen[sg, n] if seen[sg, n] > 1 else ''}.asm"; ad = re.findall(r"^\s+; ((?:b\w+:)?[0-9A-F]{4}) ", t, re.M)
        put(f, t, f"{sg}: 아케이드 코드 {ad[0]} - {ad[-1]} 를 옮긴 것(원본: src/main/{n}.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다" if ad else f"{sg}: {n}의 점프 표"); inc.append(f'        .include "{f}"')
        for l in re.findall(r"^(\w+):", t, re.M): home.setdefault(l, f)
k, c = re.subn(r'^ +\.include "game\.inc".*$', lambda m: "; 옮긴 게임: 6809 명령마다 그것을 대신하는 HuC6280 코드 위에 주석으로 남아 있다" + "\n".join(inc), k, flags=re.M); assert c == 1

# ---------------------------------------------------------------- 아케이드의 자료 뱅크
arcb = rdb("arcbank"); arc = []; order = collections.defaultdict(list); cur = 0; SRC = ROOT + "/src/main/"; nd = nc = 0
for n in re.findall(r'INCLUDE "(bank\w+)\.asm"', rdt(SRC + "main.asm")): order[int(re.match(r"bank([0-9A-F])", n)[1], 16)].append(n)
BANKS = [0, 1] + list(range(5, 12))
for b in BANKS:
    items = []; pend = []; data = arcb[b * 8192:b * 8192 + 8192]
    for n in order[b]:
        for l in rdt(SRC + n + ".asm").split("\n"):
            if not l.strip() or l.startswith("*"): pend.append(("; " + l[1:].strip()) if l else ""); continue
            m = re.match(r"^(\S*)\s*(.*?)\s*(?:; ([0-9A-F]{4})\b ?(.*))?$", l); lab, op, ad, com = m.groups()
            if lab: pend.append(lab + ":" if not ad or re.match(r"(FCB|FDB|FCC|RMB|ZMB)\b", op) else "")
            if ad: items.append((int(ad, 16), op, com.strip(), pend, lab)); pend = []
    L = []; items.sort(key=lambda x: x[0]); pos = 0x6000; code = None
    def flush(e):
        global code, nc
        if code is None: return
        d = data[code[0] - 0x6000:e - 0x6000]; nc += len(d); t = f"; 6809 코드 {code[0]:04X}-{e - 1:04X}, 실행되지 않음" + (": " + ", ".join(f"{x} ({home[x]})" if x in home else x for x in code[1]) if code[1] else "")
        while t: c = t if len(t) <= 150 else t[:t.rfind(" ", 0, 150)]; L.append(c if c[0] == ";" else "; " + c); t = t[len(c):].strip()
        L.extend("        .byte " + hx(d[i:i + 16]) for i in range(0, len(d), 16)); L.append(""); code = None
    for i, (a, op, com, pre, lab) in enumerate(items):
        e = items[i + 1][0] if i + 1 < len(items) else 0x8000
        assert a == pos and e >= a, (b, hex(a), hex(pos)); pos = e
        if not re.match(r"(FCB|FDB|FCC|RMB|ZMB)\b", op):
            names = [x[:-1] for x in pre if re.match(r"\w+:$", x)] + ([lab] if lab and not re.search(r"loc_[0-9A-F]{4}$", lab) else [])
            if code is None: L.append(""); code = (a, [])
            code[1].extend(x for x in names if not re.search(r"loc_[0-9A-F]{4}$", x)); continue
        flush(a); d = data[a - 0x6000:e - 0x6000]; nd += len(d); L += pre; arg = op.split(None, 1)[1] if " " in op else ""
        if len(set(d)) == 1 and len(d) > 32: x = f"        .res {len(d)},${d[0]:02X}"
        elif op.startswith("FDB") and len(d) % 2 == 0: x = "        .dbyt " + ",".join(f"${d[j] << 8 | d[j + 1]:04X}" for j in range(0, len(d), 2))
        else: x = "        .byte " + hx(d)
        ref = "  -> " + arg if op.startswith("FDB") and re.search(r"[a-z_]{3}", arg) else ""
        L.append(x.ljust(40) + f" ; {a:04X}{ref}" + (f"  {com}" if com else ""))
    flush(pos); assert pos == 0x8000, (b, hex(pos)); f = f"arcade_rom/bank{b:X}.asm"; arc.append(f)
    t = "\n".join(L); names_ = re.findall(r"^(\w+):", t, re.M); t = re.sub(r"^(\w+):$", r"; [\1]", t, flags=re.M)      # 이름은 ram.inc 가 정의한다
    put(f, f'        .segment "ARC{b:X}"\n\n' + t, f"아케이드 ROM의 뱅크 {b:X}. 게임은 여기의 표와 자료를 예전 주소 그대로 $6000의 창에서 읽는다. 워드는 상위 바이트가 먼저(.dbyt).\n"
        "; 사이에 있는 6809 코드는 실행되지 않는다(주소를 지키려고 남겨 두었다. 표의 끝 뒤를 읽는 루틴도 있다). [이름] = ram.inc 에 주소가 있는 이름")

# ---------------------------------------------------------------- 이름
note = {}
for l in rdt(SRC + "ram.inc").split("\n"):
    m = re.match(r"(\w+)\s+EQU\s+\$([0-9A-F]+)\s*(?:;\s*(.*))?$", l)
    if m: note[m[1]] = (int(m[2], 16), m[3] or "")
R1, R2 = [], []
for l in rdt(G + "/syms.inc").split("\n"):
    m = re.match(r"(\w+) = (\S+)", l)
    if not m: continue
    if m[1] in note: a, c = note[m[1]]; v = int(m[2].strip("$"), 16); c = c if v == a else f"(아케이드 ${a:04X}) {c}"; R1.append(f"{m[1]:<23} = {m[2]}" + (f"   ; {c}" if c else ""))
    else: R2.append(f"{m[1]:<31} = {m[2]}" + ("   ; 이식판이 쓰지 않는 표" if m[2] == "0" else ""))
put("ram.inc", "; 아케이드 프로그램의 변수. $102B-$10FF 의 변수는 제로 페이지로 옮겼고($2000을 더하면 실제 RAM), 나머지는 예전 주소에 $2000을 더한 곳에 있다(hw.inc 의 R)\n" + "\n".join(R1)
    + "\n\n; 아케이드 자료 뱅크 안의 이름($6000-$7FFF, arcade_rom/)\n" + "\n".join(R2))

# ---------------------------------------------------------------- 소리
J = json.load(open(G + "/sound.json")); snd = rdb("sound"); fx = rdb("sndfx"); lab = {v: n for n, v in J["lab"].items()}; NN = "C C# D D# E F F# G G# A A# B C' C#' D'".split(); LEN = snd[J["lab"]["S_LEN"] - 0x4000:][:16]
def trk(d, org, a):
    """트랙 하나 -> 줄들과 끝 주소"""
    b = lambda x: d[x - org]; o = []; run = []; txt = []; drum = False
    def fl():
        if run: o.append(("        .byte " + hx(run)).ljust(58) + " ; " + " ".join(txt)); run.clear(); txt.clear()
    while True:
        e = b(a)
        if e >= 0x10:
            n = e & 15; run.append(e); txt.append(("-" if not n else f"드럼{n}" if drum else NN[n - 1]) + f"/{LEN[e >> 4]}"); a += 1
            if len(run) == 12: fl()
            continue
        fl(); n = {8: 2, 9: 2, 0xA: 2, 0xB: 2, 0xE: 2, 0xD: 4}.get(e, 1); v = [b(a + i) for i in range(n)]
        t = f"옥타브 {e - 1}" if e < 8 else {8: lambda: "드럼 모드" if v[1] else "선율 모드", 9: lambda: f"템포: 한 단위 = {v[1]}틱", 0xA: lambda: f"감쇠 {v[1]}(0.75 dB 단위)", 0xB: lambda: f"음의 끝에서 {v[1]}/256 은 놓는다",
            0xE: lambda: f"음색 {v[1]}", 0xF: lambda: "끝", 0xD: lambda: f"${v[3] << 8 | v[2]:04X}부터 " + ("끝없이 반복" if not v[1] else f"{v[1]}번 연주될 때까지 반복")}[e]()
        if e == 8: drum = v[1] != 0
        o.append(("        .byte " + hx(v)).ljust(58) + f" ; {t}"); a += n
        if e == 0xF or e == 0xD and not v[1]: return o, a
def stm(d, org, a):
    o = [f"        .byte {d[a - org]}".ljust(40) + " ; 파형"]; a += 1
    while d[a - org]:
        c, v = d[a - org], d[a - org + 1]; n = 3 if v & 0x80 else 4; w = d[a - org:a - org + n]; o.append(("        .byte " + hx(w)).ljust(40) + f" ; {c}프레임 음량 {v & 31} " + (f"잡음 {w[2]}" if v & 0x80 else f"주기 {w[2] | w[3] << 8}")); a += n
    return o + ["        .byte 0"], a + 1
ab = collections.defaultdict(list)
for t, c, a in J["tracks"]: ab[a].append(f"곡 {t:02X}, PSG 채널 {c}")
DESC = {"S_WAVE": "파형: 32단계 x 32점", "I_WAVE": "음색마다: 파형 번호", "I_SHIFT": "음색의 소리가 적힌 음보다 몇 반음 높은가", "I_LEV": "음색의 크기, 1.5 dB 단위(31 = PSG의 최대)", "I_REL": "놓은 뒤의 감쇠, 프레임마다 1/8 단계",
        "I_ENVL": "음량 곡선의 주소, 아래 바이트", "I_ENVH": "위 바이트", "S_FXL": "명령 00-3B의 스트림($6000의 창), 아래 바이트", "S_FXH": "위 바이트, 0 = 이 게임이 쓰지 않는 효과음", "S_DRL": "드럼 0-15의 스트림, 아래 바이트", "S_DRH": "위 바이트",
        "S_LEN": "음 길이 0-15, 템포의 단위로", "S_PERL": "음 -24부터의 PSG 주기, 아래 바이트", "S_PERH": "위 바이트", "S_TUNL": "곡 40-4D의 머리(채널 0-5 트랙의 주소, 0 = 없음), 아래 바이트", "S_TUNH": "위 바이트"}
def dump(d, org, n):
    o = []; a = org; env = {x: l for x, l in J["env"]}; stops = sorted(set(lab) | set(ab) | set(env) | {org + n})
    while a < org + n:
        if org == 0x4000 and a in lab: o += ["", f"; {DESC[lab[a]]}", lab[a] + ":"]
        if a in ab: l, e = trk(d, org, a); o += ["", "; " + "; ".join(ab[a]) + f" (${a:04X})"] + l; a = e; continue
        if org == 0x4000 and a in env: v = d[a - org:a - org + env[a]]; o.append(("        .byte " + hx(v)).ljust(70) + f" ; 곡선 ${a:04X}: (감쇠 1.5 dB, 프레임 수), 0 = 계속"); a += env[a]; continue
        e = min(x for x in stops if x > a); w = 32 if lab.get(a) == "S_WAVE" else 16; o += [f"        .byte " + (",".join(f"{x:2}" for x in d[i - org:min(i + w, e) - org]) if w == 32 else hx(d[i - org:min(i + w, e) - org])) for i in range(a, e, w)]; a = e
    return "\n".join(o)
sf = []; a = 0x6000; who = collections.defaultdict(list)
for c, x in J["fx"].items(): who[x].append(f"효과음 {int(c):02X}")
for c, x in J["drum"].items(): who[x].append(f"드럼 {c}")
while a < 0x6000 + J["len"][2]: l, e = stm(fx, 0x6000, a); sf += ["", f"; {', '.join(who[a])} (${a:04X})"] + l; a = e
put("rom_sound.asm", '        .segment "SOUND"              ; $4000의 창에서 보인다: 표, 음색, 짧은 곡\n' + dump(snd[:8192], 0x4000, J["len"][0]) + '\n\n        .segment "MUSIC"              ; $6000의 창에서 보인다: 긴 곡\n' + dump(snd[8192:], 0x6000, J["len"][1])
    + '\n\n; 효과음과 드럼: 파형 번호, 이어서 (프레임 수, 음량 | $80 = 잡음, 잡음의 높이 또는 주기 2바이트)가 되풀이된다. 0 = 끝\n        .segment "SNDFX"              ; $6000의 창에서 보인다\n' + "\n".join(sf),
    "소리 자료. 곡은 아케이드 사운드 ROM의 음표 자료 그대로이고 포인터와 음색 번호만 고쳤다.\n; 음 하나 = 1바이트: 위 니블 = 길이의 번호(S_LEN), 아래 니블 = 0 쉼표, 1-15 음(C부터 반음씩) 또는 드럼 번호. 01-0F = 명령. 주석의 C/6 = 음 C, 6단위.\n; 음색과 효과음은 YM2151의 소리를 계산해 잰 값으로 만들었다(README.md)")

# ---------------------------------------------------------------- 그림
cfg = rdt(P + "/build/pce.cfg"); bank = {n: int(v) for n, v in re.findall(r"(\w+): type=export,value=(\d+)", cfg)}
PIC = [("STRIPS", "STRIPBANK", ["strip"], "맵의 띠(32픽셀)마다 24바이트: 블록 조합 8개의 번호(pair.bin), 팔레트 변경 목록의 위치 3바이트, 빈 5바이트"),
       ("PALLOG", "PLOGBANK", ["plog"], "띠마다 바뀌는 팔레트 칸: 수, 이어서 (칸 번호, 논리 색)"),
       ("SLOTS", "SLOTBANK", ["slot"], "무늬의 번호 -> VRAM의 타일 번호. 스테이지마다 한 벌. 함께 보이는 무늬들이 겹치지 않게 미리 배정했다"),
       ("PAIRS", "PAIRBANK", ["pair"], "두 배경 층의 블록 조합: 4 x 4 타일의 워드(팔레트 << 12 | 무늬 번호)"),
       ("SCENES", "SCENEBANK", ["scene"], "한 화면짜리 그림(타이틀, 기지의 방, 보스 방), 블록 교체, 처음 팔레트. 위치: gfx.inc 의 sc_lo, sc_hi, sc_bk"),
       ("PATTERNS", "PATBANK", ["pat"], "배경의 무늬, VDC 형식으로 32바이트씩"),
       ("CELLDIR", "CDIRBANK", ["celldir"], "스프라이트 셀의 목록, 칩 << 12 | 번호마다 4바이트: 주소, 뱅크, 빈 줄 수 << 4 | (줄 수 - 1). 0 = 빈 셀"),
       ("CELLS", "CELLBANK", ["cells"], "16 x 16 스프라이트 셀: 면 0-3, 빈 줄은 뺐다"),
       ("FONT", "FONTBANK", ["font", "hudfont", "sprpal", "fontx", "water"], "글자 0-63, 점수 줄의 글자, 스프라이트 팔레트 16개의 논리 색, 글자 64-255(로고), 폭포수")]
g = ["; 모두 아케이드의 그래픽 ROM에서 만들었다. 논리 색 = 아케이드 팔레트의 번호 0-63(칩 1은 0-31, 칩 2는 32-63); 실제 색은 실행 중에 옮긴다(video/colors.asm)"]
for sg, sy, l, t in PIC:
    g += ["", f'        .segment "{sg}"             ; 뱅크 {bank[sy]}부터', f"; {t}"] + [f'        .incbin "gfx/{n}.bin"' for n in l]
    for n in l: shutil.copy(f"{G}/{n}.bin", OUT + "/gfx/")
put("rom_gfx.asm", "\n".join(g), "그림 자료")

# ---------------------------------------------------------------- 맨 위 파일, 링커 설정, 조립 스크립트
k = k.rstrip("\n") + "\n\n; 아케이드 ROM의 자료, 그림, 소리\n" + "".join(f'        .include "{f}"\n' for f in arc) + '        .include "rom_gfx.asm"\n        .include "rom_sound.asm"\n'; put("contra.asm", k)
m1, rest = cfg.split("\n}\nSEGMENTS {"); s1, sy = rest.split("\n}\nSYMBOLS"); last = max(int(x) for x in re.findall(r"\bC(\d+): start", m1)); m1, c = re.subn(rf"( C{last}: start=\$A000,size=)\$4000", r"\1$2000", m1); assert c == 1
areas = [("SNDFX", bank["SNDFX"])] + [(f"ARC{b:X}", bank["ARCBANK"] + i) for i, b in enumerate(BANKS)] + [(sg, bank[sy]) for sg, sy, *_ in PIC] + [("SOUND", bank["SNDBANK"]), ("MUSIC", bank["SNDBANK"] + 1)]; areas.sort(key=lambda x: x[1])
for (n, b), e in zip(areas, [x[1] for x in areas[1:]] + [128]): m1 += f"\n R{n}: start=$0000,size=${(e - b) * 8192:X},file=%O,fill=yes,fillval=$FF;"
s1 += "".join(f"\n {n}: load=R{n},type=ro" + (",start=$0000" if 0 else "") + ";" for n, _ in areas)
m1 = re.sub(r"R(SOUND): start=\$0000", r"R\1: start=$4000", m1); put("contra.cfg", "# 1 MB HuCard: 8 KB 뱅크 128개가 이 순서로 놓인다. 뱅크 0 커널, 1 표, 2-3 손으로 쓴 코드, 4부터 옮긴 게임(16 KB씩), 이어서 자료\n" + m1 + "\n}\nSEGMENTS {" + s1 + "\n}\nSYMBOLS" + sy)
put("build.sh", """#!/bin/sh
# 이 폴더에 contra.pce 를 조립하고(cc65의 ca65, ld65) 완성된 ROM의 체크섬과 견준다
cd "$(dirname "$0")" || exit 1
ca65 -g -o contra.o contra.asm && ld65 -C contra.cfg -o contra.pce -m contra.map -Ln contra.lbl contra.o && rm contra.o || exit 1
shasum -a 256 -c contra.sha256
"""); os.chmod(OUT + "/build.sh", 0o755); open(OUT + "/contra.sha256", "w").write(hashlib.sha256(rom).hexdigest() + "  contra.pce\n"); shutil.copy(P + "/tools/src_readme.md", OUT + "/README.md")
r = subprocess.run(["sh", OUT + "/build.sh"], capture_output=True, text=True, cwd="/"); print((r.stdout + r.stderr)[:3000]); f = OUT + "/contra.pce"; new = open(f, "rb").read() if os.path.exists(f) else b""
df = [i for i in range(min(len(new), len(rom))) if new[i] != rom[i]]; allt = "".join(rdt(f"{OUT}/{f}") for f in files); n = allt.count("\n")
print(len(files), "개 파일", n, "줄; 한글 주석 줄", sum(bool(re.search(r";.*[가-힣]", l)) for l in allt.split("\n")), "; 아케이드 뱅크: 자료", nd, "코드", nc, "바이트 | 같은 ROM:", new == rom, len(new), [hex(x) for x in df[:8]]); sys.exit(new != rom)
