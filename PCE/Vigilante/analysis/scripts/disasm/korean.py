"""Last step of gen.py: Korean comments. translate() turns the fixed English phrases of the data formats into Korean and
annotate_code() adds a note to instructions whose meaning follows directly from the operands (calls, state changes, flags,
comparisons, named variables). Notes come after " | ", behind the address and bytes. Nothing here changes code.
"""
import csv
import pathlib
import re
import unicodedata

ROOT = pathlib.Path(__file__).resolve().parents[3]

# (regex, replacement), applied to the comment part of a line
PHRASES = [(re.compile(a), b) for a, b in [
    (r"^(\w+): file (0x\w+)-(0x\w+), assembled at (\$\w+)$", r"\1: ROM 파일 \2-\3, CPU 주소 \4부터 배치"),
    (r"^==== file bank (\$\w+) \((0x\w+)\) ====$", r"==== ROM 파일 뱅크 \1 (\2) ===="),
    (r"^-- not reached: (\$\w+), (\d+) bytes$", r"-- 실행 중 읽힌 적 없는 바이트: \1, \2바이트"),
    (r"^-- read by (\S+): (\$\w+), (\d+) bytes$", r"-- \1이(가) 읽는 바이트: \2, \3바이트"),
    (r"^-- read as data: (\$\w+), (\d+) bytes$", r"-- 데이터로 읽히는 바이트: \1, \2바이트"),
    (r"^y +(\d+), x +(\d+), pattern (\$\w+), attr (\$\w+)$", r"조각: y \1, x \2, 그림 번호 \3, 속성 \4"),
    (r"^flags (\$\w+), (\d+) sprites$", r"플래그 \1, 스프라이트 조각 \2개"),
    (r"^frame mask (\$\w), speed mask (\$\w)$", r"프레임 마스크 \1, 속도 마스크 \2"),
    (r"^header without frame pointers$", "프레임 포인터가 없는 머리 바이트"),
    (r"^boxes: dx, width, dy, height$", "판정 상자: 중심 dx, 폭, 중심 dy(발에서 위로), 높이 (px)"),
    (r"^hurt box$", "피격 상자"), (r"^attack box$", "공격 상자"),
    (r"^note (\d+), ticks (\d+), gate (\d+), volume (\d+)$", r"음 \1, 길이 \2틱, 게이트 \3, 음량 \4"),
    (r"^note (\d+), ticks (\d+) \|$", r"음 \1, 길이 \2틱 (다음 뱅크로 이어짐)"),
    (r"^\| gate (\d+), volume (\d+)$", r"(앞 뱅크에서 이어짐) 게이트 \1, 음량 \2"),
    (r"^set restart point$", "재시작 위치 지정"), (r"^jump to restart point$", "재시작 위치로 점프"),
    (r"^stream header: channel *(.*)$", r"스트림 머리: PSG 채널 \1"), (r"^end of song header$", "곡 헤더 끝"),
    (r"^end of stream$|^end of channel$", "채널 끝"), (r"^channel stream (\d+)$", r"채널 스트림 \1"),
    (r"^attenuation \$3154(.*)$", r"음악 감쇠 $3154\1"), (r"^noise mode(.*)$", r"잡음 모드\1"), (r"^loop(.*)$", r"반복\1"),
    (r"^skip(.*)$", r"효과 없음\1"), (r"^instrument (\d+): envelope$", r"악기 \1: 엔벨로프(어택, 디케이, 서스테인, 감쇠, 릴리스)"),
    (r"^instrument(.*)$", r"악기\1"), (r"^tempo \$3153(.*)$", r"템포 $3153\1"),
    (r"^song (\d+): tempo, attenuation$", r"곡 \1: 템포, 감쇠"), (r"^wave (\d+)$", r"파형 \1"),
    (r"^32-sample waveforms, 5 bits each$", "표본 32개짜리 파형, 표본마다 5비트"),
    (r"^songs (\d+)-(\d+)$", r"곡 \1–\2"), (r"^unreachable leftover$", "도달하지 않는 나머지"),
    (r"^sound ids \$20 and up$", "소리 번호 $20 이상"),
    (r"^PCM sample pointers.*$", "PCM 샘플 포인터(뱅크 $09–$0A, $4000 창)"),
    (r"^5-bit PCM, played by (\S+) until a 0 byte$", r"5비트 PCM. \1이(가) 0을 만날 때까지 재생한다"),
    (r"^cell (\S+) plane (\d)$", r"셀 \1, 비트플레인 \2"),
    (r"^tile (\d+)$", r"타일 \1"), (r"^tile (\d+) \(start\)$", r"타일 \1 (앞부분)"), (r"^tile (\d+) \(end\)$", r"타일 \1 (뒷부분)"),
    (r"^compressed 8x8 tiles, (\d+) requested by the loader\. Per 8 bytes of a tile: .*$",
     r"압축된 8x8 타일. 로더가 \1개를 요청한다. 타일의 8바이트마다 제어 바이트가 하나씩 앞에 온다"),
    (r"^a flag byte, MSB first; 1 = next literal follows, 0 = repeat the previous byte$",
     "제어 바이트는 높은 비트부터: 1 = 새 바이트가 이어짐, 0 = 직전 바이트 반복"),
    (r"^16x16 sprite patterns, 96 bytes per cell.*$", "16x16 스프라이트 그림. 셀마다 96바이트(비트플레인 3장), 셀 n은 $1A000 + 96*n"),
    (r"^16x16 sprite patterns, 3 bit planes of 16 words each.*$", "16x16 스프라이트 그림. 16워드짜리 비트플레인 3장(네 번째는 저장하지 않음)"),
    (r"^\(the fourth plane is not stored\)$", "(네 번째 비트플레인은 저장하지 않는다)"),
    (r"^sprite load list per stage, last one for .*$", "스테이지별 스프라이트 로드 목록. 마지막 것은 5면 보스용"),
    (r"^records: rows, source, VRAM address, bank add.*$", "레코드: 줄 수, 원본, VRAM 주소, 뱅크 더하기"),
    (r"^rows of 48 words to copy$", "복사할 줄 수(한 줄 48워드)"), (r"^VRAM destination$", "VRAM 목적지"),
    (r"^end of list$", "목록 끝"), (r"^bank add$", "뱅크 더하기"), (r"^tiles$", "타일 수"),
    (r"^source -> ROM (0x\w+)$", r"원본 -> ROM \1"), (r"^stage (\d): source -> ROM (0x\w+)$", r"스테이지 \1: 원본 -> ROM \2"),
    (r"^stage (\d)$", r"스테이지 번호 \1"), (r"^record (\d+)$", r"레코드 \1"),
    (r"^4x4 BAT entries each.*$", "메타타일마다 4x4 BAT 항목. 타일 번호는 $50 기준"),
    (r"^metatile (\$\w+)$", r"메타타일 \1"), (r"^4x4 metatile indices.*$", "4x4 메타타일 번호(고정 화면)"),
    (r"^56 columns of 6 metatile indices, left to right.*$", "왼쪽부터 56열, 열마다 메타타일 번호 6개"), (r"^column (\d+)$", r"\1열"),
    (r"^16 palette numbers per set.*$", "세트마다 팔레트 번호 16개"), (r"^set (\d+)$", r"세트 \1"),
    (r"^16 VCE colours.*$", "팔레트마다 VCE 색 16개(9비트 GGGRRRBBB)"), (r"^palette (\$\w+)$", r"팔레트 \1"),
    (r"^text script per stage.*$", "스테이지별 문구 스크립트"), (r"^stage intro text$", "면 소개 문구"),
    (r"^map start per stage.*$", "스테이지별 지도 시작 주소"),
    (r"^5 bytes per stage .*$", "스테이지마다 5바이트: 원본, 타일 수, 뱅크 더하기"),
    (r"^background set, sprite set per stage.*$", "스테이지별 배경 팔레트 세트, 스프라이트 팔레트 세트"),
    (r"^\$26E7 .*argument$", "$26E7: 쓰는 곳에서 무시되는 인자"),
    (r"^\$2710 metatile base lo$", "$2710: 메타타일 기준 주소 하위"), (r"^\$2711 metatile base hi$", "$2711: 메타타일 기준 주소 상위"),
    (r"^row (\d) \(\$2751\), one value per stage$", r"\1행($2751 값), 스테이지마다 값 하나"),
    (r"^spawn_records index of the armed enemy, 8 per stage.*$", "무장 적의 spawn_records 번호. 스테이지마다 8개를 돌려 쓴다"),
    (r"^object type, then three placement bytes.*$", "객체 번호와 배치 값 3바이트"),
    (r"^one header per stage.*$", "스테이지별 레벨 헤더"),
    (r"^16 settings, then the object placement data.*$", "설정 16바이트, 이어서 $4B/$4C가 가리키는 배치 데이터"),
    (r"^one 2-byte record per map column.*$", "지도 열마다 2바이트: 출현 간격, 배치 레코드 번호와 졸개 종류"),
    (r"^text/tile script for .*$", "script_interpret이 실행하는 문구·그림 스크립트"),
    (r"^set attribute$", "속성 지정"), (r"^set position$", "위치 지정"), (r"^column, row$", "열, 행"),
    (r"^tile block (\d+)x(\d+)$", r"그림 블록 \1x\2"), (r"^print score \$2713$", "최고 점수 출력"),
    (r"^print score \$2781$", "점수 출력"), (r"^print timer$", "남은 시간 출력"), (r"^end$", "끝"),
    (r"^pad bytes replayed by .*$", "데모에서 $49 포인터로 재생하는 패드 입력. 범위는 실행 중 관측한 만큼이다"),
    (r"^demo input stream per stage.*$", "스테이지별 데모 입력"), (r"^stream .*bank.*$", "데모 입력 주소(면별)"),
    (r"^bytes indexed by the enemy variant \$2D7F$", "적의 변종 번호로 고르는 값"),
    (r"^4 values, picked by random & 3$", "난수 & 3으로 고르는 값 4개"),
    (r"^10 values, picked at random without repetition$", "중복 없이 뽑는 값 10개"),
    (r"^two 16-bit bounds$", "16비트 경계값 2개(상한, 하한)"), (r"^pointer table$", "포인터 표"), (r"^table$", "표"),
    (r"^animation record pointers$", "애니 레코드 포인터"),
    (r"^1/16 px per frame\^2$", "단위 1/16px/프레임²"), (r"^1/16 px per frame$", "단위 1/16px/프레임"),
    (r"^bit (\d)$", r"비트 \1"), (r"^5-bit random -> 0-9$", "5비트 난수를 0–9로"), (r"^frames$", "프레임 수"),
    (r"^command: high nibble.*$", "명령: 상위 4비트=변종 0, 하위 4비트=변종 1"), (r"^\(x, y\) offsets, px$", "(x, y) 거리, px"),
    (r"^BCD low$", "BCD 하위"), (r"^BCD high$", "BCD 상위"), (r"^'AEK', initials with no reader$", "글자 'AEK'. 읽는 코드가 없다"),
    (r"^BCD, shown x10$", "BCD. 화면에는 10배로 나온다"), (r"^unused$", "쓰이지 않음"), (r"^BCD (\w+)$", r"BCD \1"),
    (r"^BCD FFFF: never reached$", "BCD FFFF: 도달하지 않는 값"),
    (r"^1st victim of one attack: .*$", "한 공격의 첫째: 킥, 펀치, 점프 킥, 무기"),
    (r"^2nd victim of one attack: .*$", "한 공격의 둘째: 킥, 펀치, 점프 킥, 무기"),
    (r"^3rd\+ victim of one attack: .*$", "한 공격의 셋째 이후: 킥, 펀치, 점프 킥, 무기"),
    (r"^score index: .*$", "점수 번호: 킥, 펀치, 점프 킥, 무기"), (r"^damage: .*$", "피해: 킥, 펀치, 점프 킥, 무기"),
    (r"^gravity, bounces left (\d)$", r"중력, 남은 튐 횟수 \1"), (r"^lives by settings bits 0-1$", "설정 비트 0–1별 목숨"),
    (r"^empty, 1/8 \.\. 8/8$", "빈 칸, 1/8–8/8 칸"), (r"^entry 5: no stage uses it$", "5번 항목: 쓰는 스테이지 없음"),
    (r"^1 << (?:n|port)$", "비트 마스크 1 << n"), (r"^no sound header points here$", "이곳을 가리키는 소리 헤더가 없다"),
    (r"^zero bytes before the next stream$", "다음 데이터 앞의 0바이트"),
    (r"^RAM / hardware names.*$", "RAM과 하드웨어 이름. $00xx는 제로 페이지(CPU에서는 $20xx)이다"),
]]

FLAGS = {
    "obj_hit_latch": "내 공격 적중|맞음|보스 HP 0|벽에 닿음|y 정점 지남|y 감속|x 정지|x 가감 방향",
    "game_events": "플레이어 처리 끝|마돈나 도착|목표 진행 신호|목표 도달|시간 0|체력 0||클리어 연출 시작",
    "spawn_flags": "졸개 출현 중지|구역 출현 중지|플레이어 사망~무적|클리어 연출||||",
    "hit_events": "정수 피해|소수 피해|앞이 막힘|보스1 붙잡기|보스5 들어올림|||공격 적중",
    "player_public_flags": "잡힌 채 새로 누름|걷기|앉기|공중|경직|펀치·무기|붙잡힘|킥",
    "boss_result_flags": "||||||적 공격으로 체력 0|보스 격파 완료",
    "pad_held": "I|II|Select|Run|위|오른쪽|아래|왼쪽", "pad_pressed": "I|II|Select|Run|위|오른쪽|아래|왼쪽",
    "obj_dir_flags": "|||||||왼쪽을 봄",
}
FLAGS = {k: v.split("|") for k, v in FLAGS.items()}
INS = re.compile(r"^    (\S+)(?: +(\S.*?))? *; ([0-9A-F]{4}) ((?:[0-9A-F]{2} ?)+)(\[\w+\])?$")


def width(s):
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in s)


def short(text, limit=84):
    """First sentence, without a trailing full stop."""
    t = re.split(r"(?<=[^\d.])\.(?: |$)| \| ", text.strip())[0].strip().rstrip(".")
    if width(t) <= limit:
        return t
    out = ""
    for word in t.split():
        if width(out) + 1 + width(word) > limit - 1:
            break
        out = f"{out} {word}".strip()
    return out.rstrip(",(") + "…"


def translate(lines):
    left = {}
    res = []
    for t in lines:
        m = re.match(r"^(.*?)(; ?)(.*)$", t) if ";" in t and '"' not in t.split(";")[0] else None
        if m and not INS.match(t):
            c = m[3]
            for a, b in PHRASES:
                if a.search(c):
                    c = a.sub(b, c)
                    break
            else:
                if re.search(r"[a-z]{3}", c) and not re.search(r"[가-힣]", c) and not re.match(r"\[ *\d+\]|bit\d", c):
                    left[re.sub(r"\d+", "#", c)] = t
            t = m[1] + m[2] + c
        res.append(t)
    return res, left


def bits(v, var):
    names = FLAGS.get(var, [""] * 8)
    return ", ".join(f"bit{n}" + (f"({names[n]})" if names[n] else "") for n in range(8) if v >> n & 1)


def imm(op):
    m = re.fullmatch(r"#\$([0-9A-F]{2})", op or "")
    return int(m[1], 16) if m else None


# object family (label prefix) -> object number whose meaning in object_fields.tsv applies
FAMILY = dict(stickman=0xBF, clubman=0xB9, boss1=0x91, boss34=0x99, boss3=0x99, boss4=0x99, boss2=0x96, boss2_ctl=0x93, boss5=0x9B,
              armed=0xB1, gunman=0xBD, gunman_trigger=0x8B, bullet=0x8F, biker=0xC7, biker_spawner=0xCF, ledge_jumper=0xC1,
              dropper=0xC3, dropper_zone=0x9D, riser=0xC5, riser_zone=0x9F, grabber=0xA1, ball=0x85, dynamite=0x87,
              no_spawn_zone=0x8D, bonus=0xA5)
REACTION = {0x00: "제자리 경직 16프레임", 0x04: "뒤로 밀리며 경직 32프레임", 0x08: "뒤로 밀리며 경직 16프레임", 0x10: "제자리 경직 8프레임",
            0x20: "제자리 경직 8프레임", 0x80: "뒤로 밀리며 경직 48프레임"}
SPEED = {"set_vel_x_forward": "앞으로", "set_vel_x_forward_save_y": "앞으로", "set_vel_x_backward": "뒤로",
         "set_vel_y": "위로", "set_vel_y_neg": "아래로"}
CARRY = {  # routine -> (meaning of C=0, meaning of C=1)
    "enemy_check_player_attack": ("플레이어 공격에 맞았으면", "맞지 않았으면"), "enemy_attack_player": ("공격이 적중했으면", "빗나갔으면"),
    "obj_to_screen_check": ("화면 밖이면", "화면 안이면"), "obj_on_screen": ("화면 밖이면", "화면 안이면"),
    "obj_move_check": ("화면 밖이면", "화면 안이면"), "obj_move_check_camera": ("화면 밖이면", "화면 안이면"),
    "obj_move_check_range": ("화면 밖이면", "화면 안이면"), "boss_take_damage": ("보스 HP가 0이면", "보스 HP가 남았으면"),
    "enemy_block_player": ("플레이어와 24px 미만이면", "24px 이상이면"), "obj_has_no_child": ("자식 객체가 있으면", "자식 객체가 없으면"),
    "cmp_26_with_24": ("$26/27 < $24/25이면", "$26/27 >= $24/25이면"), "player_apply_damage": ("체력이 다했으면", "체력이 남았으면")}
CALLS = {"obj_player_distance_div4": "A = 플레이어까지의 거리(px) / 4", "enemy_block_player": "플레이어가 지나가지 못하게 막는다. 24px 미만이면 C=0",
         "enemy_check_player_attack": "플레이어 공격에 맞았는지 검사한다. 맞았으면 C=0",
         "player_set_state": "$22=플래그, A=애니 속도로 상태에 들어간다"}


def load_fields():
    """(field name, object number) -> use, from analysis/phase6/object_fields.tsv."""
    res = {}
    head = re.compile(r"((?:\$[0-9A-F]{2}(?![0-9A-F])(?: 변종\d)?[/–·, ]*)+) ?[:=] ?")
    for r in csv.reader((ROOT / "analysis/phase6/object_fields.tsv").open(), delimiter="\t", quoting=csv.QUOTE_NONE):
        ms = list(head.finditer(r[3]))
        for m, nxt in zip(ms, ms[1:] + [None]):
            text = r[3][m.end() : nxt.start() if nxt else None].strip(" |,")
            nums = [int(x, 16) for x in re.findall(r"\$([0-9A-F]{2})", m[1])]
            if "–" in m[1]:
                nums = range(nums[0], nums[-1] + 1)
            for n in nums:
                if text:
                    old = res.get((r[1], n))
                    res[r[1], n] = f"{old}; {text}" if old else text
    return res


def family_of(top, names):
    """Longest known prefix of a label."""
    top = re.sub(r"^obj_[0-9a-f]{2}_", "", top)
    p = top.split("_")
    return next((k for n in range(len(p), 0, -1) if (k := "_".join(p[:n])) in names), None)


def annotate_code(lines, desc, ram, objects, sounds):
    """desc: label -> description, ram: name -> comment, objects: type -> label, sounds: id -> text."""
    fields = load_fields()
    tables, cur = {}, None                          # state family -> {number: label}
    for t in lines:
        if m := re.match(r"(\w+)_state_table:", t):
            cur = tables.setdefault(m[1], {})
        elif (m := re.match(r"    \.word (\w+) *; \[ *(\d+)\]", t)) and cur is not None:
            cur[int(m[2])] = m[1]
        elif re.match(r"\w+:", t):
            cur = None
    if "boss34" in tables:
        tables["boss3"] = tables["boss4"] = tables["boss34"]
    top, ins, notes = "", [], {}
    for k, t in enumerate(lines):
        if m := re.match(r"(\w+):", t):
            if m[1].startswith("fix_"):
                continue
            if not m[1].startswith("L_"):
                top = m[1]
            ins.append((k, "label", m[1], top))
        elif m := INS.match(t):
            ins.append((k, m[1], m[2] or "", top))
    base = lambda op: re.sub(r"^\(|^a:|[,)].*$|\+.*$", "", op)

    def about(var, top, other=False):
        fam = family_of(top, FAMILY)
        num = FAMILY.get(fam)
        if other:                                   # indexed by Y: a different object, known only for the two pairs below
            num = {"boss2": 0x93, "clubman": 0x91}.get(fam)
            use = fields.get((var, num))
            return "다른 객체(Y)의 값. " + short(use or ram[var], 66)
        if not other and (m := re.match(r"[a-z]\w*?_([0-9a-f]{2})_", top)):
            num = int(m[1], 16)
        use = fields.get((var, num))
        return short(use if use else ram[var], 76)

    def arg_note(n, v, slot, top):
        """Meaning of a constant stored to a zero page argument, from the next call."""
        for x in ins[n + 1 : n + 12]:
            if x[1] == "label" or x[1] in ("rts", "jmp"):
                return None
            if x[1] == "jsr":
                if x[2] == "enemy_attack_player":
                    if slot == "$23":
                        return f"공격 피해 {v}"
                    if slot == "$22":
                        return f"적중 효과음 ${v:02X}" + (f": {sounds[v]}" if v in sounds else "") if v else "적중 효과음 없음"
                    if slot == "$25":
                        return f"맞은 플레이어의 반응 ${v:02X}: {REACTION.get(v, '여러 반응의 조합')}"
                if x[2] == "obj_spawn" and slot in ("$22", "$23"):
                    return f"새 객체의 인자 {'obj_param0' if slot == '$22' else 'obj_param1'} = ${v:02X}"
                if x[2] == "obj_get_ancestor" and slot == "$22":
                    return f"{v}단계 위의 조상을 찾는다"
                return None
        return None

    def flag_source(n):
        """Index of the instruction that set the flags tested at n, looking through php ... plp."""
        k = n - 1
        while k >= 0 and ins[k][1] in ("sta", "stx", "sty", "stz"):
            k -= 1
        if k >= 0 and ins[k][1] == "plp":
            while k >= 0 and ins[k][1] != "php":
                if ins[k][1] == "label":
                    return None
                k -= 1
            k -= 1
        return k if k >= 0 and ins[k][1] != "label" else None

    seen = set()
    blank = (0, "", "", "")
    for n, (k, mn, op, top) in enumerate(ins):
        if mn == "label":
            if not op.startswith("L_"):
                seen = set()
            continue
        back = ins[max(0, n - 6) : n]
        prev = back[-1] if back else blank
        nxt = (ins[n + 1 : n + 8] + [blank] * 7)[:7]
        v, note = imm(op), None
        if mn in ("jsr", "jmp", "bra", "bsr") and (op in desc or op in CALLS):
            note = ("" if mn in ("jsr", "bsr") else "→ ") + (CALLS.get(op) or short(desc[op]))
        elif mn == "lda" and v is not None:
            a, call = nxt[0], nxt[0][1] in ("jsr", "jmp")
            if call and a[2] == "sound_request" and v in sounds:
                note = f"소리 ${v:02X}: {sounds[v]}"
            elif call and a[2] == "obj_spawn" and v in objects:
                note = f"객체 ${v:02X} 생성: {objects[v]}"
            elif call and a[2] in SPEED:
                note = f"{SPEED[a[2]]} {v / 16:g} px/프레임"
            elif call and a[2] == "player_apply_damage":
                note = f"추가 피해 {v & 63}"
            elif a[1] == "sta" and a[2] == "obj_state,x" and not top.startswith("player_"):
                fam = family_of(top, tables)
                name = tables.get(fam, {}).get(v)
                note = f"상태 전환: {v}" + (f" = {name}" if name else "번")
            elif a[1] == "sta" and a[2] == "obj_type,x" and v in objects:
                note = f"객체 번호 변경: ${v:02X} = {objects[v]}"
            elif a[1] == "sta" and a[2] in ("$22", "$23", "$25"):
                note = arg_note(n + 1, v, a[2], top)
            elif a[1] == "eor" and a[2] == "#$FF" and nxt[1][1] == "and" and nxt[2][1] == "sta" and nxt[1][2] == nxt[2][2]:
                var = base(nxt[1][2])
                note = f"{var} 비트 끄기: {bits(v, var)}"
            elif a[1] == "ora" and nxt[1][1] == "sta" and a[2] == nxt[1][2] and imm(a[2]) is None:
                note = f"{base(a[2])} 비트 켜기: {bits(v, base(a[2]))}"
        elif mn == "lda" and op.startswith("#<") and (m := re.match(r"#<\(?(\w+)", op)):
            name = m[1]
            slot = nxt[0][2] if nxt[0][1] == "sta" else ""
            if name in desc:
                note = f"{name}의 주소: {short(desc[name], 60)}"
            elif re.match(r"anim\d_", name):
                note = f"애니 레코드 {name}의 주소"
        elif mn in ("and", "bit") and v is not None:
            src = next((x for x in reversed(back) if x[1] in ("lda", "label")), None)
            if src and src[1] == "lda" and base(src[2]) in FLAGS and not any(
                    x[1] in ("adc", "sbc", "eor", "asl", "lsr", "rol", "ror", "jsr", "ora", "pla") for x in back[back.index(src) :]):
                var = base(src[2])
                note = f"{var} 검사: {bits(v, var)}" if var != "obj_dir_flags" or v & 0x80 else None
        elif mn == "ora" and v is not None and prev[1] == "lda" and base(prev[2]) in FLAGS:
            note = f"{base(prev[2])} 비트 켜기: {bits(v, base(prev[2]))}"
        elif mn == "cmp" and v is not None and prev[1] == "jsr" and prev[2] == "obj_player_distance_div4":
            note = f"거리 {v * 4}px와 비교"
        elif mn == "cmp" and v is not None and prev[1] == "lda" and base(prev[2]) == "obj_anim_count":
            note = f"애니 카운터 ${v:02X}(그림 {v >> 4}번 시작)과 비교" if not v & 15 else None
        elif mn in ("bcc", "bcs", "beq", "bne", "bmi", "bpl"):
            f = flag_source(n)
            s = ins[f] if f is not None else blank
            c = imm(s[2])
            what = None
            if s[1] in ("cmp", "cpx", "cpy"):
                r = s[1][2].upper().replace("P", "A")
                x = f"${c:02X}" if c is not None else base(s[2])
                what = {"bcc": f"{r} < {x}이면", "bcs": f"{r} >= {x}이면", "beq": f"{r} = {x}이면", "bne": f"{r} ≠ {x}이면"}.get(mn)
                if f and ins[f - 1][1] == "jsr" and ins[f - 1][2] == "obj_player_distance_div4" and c is not None:
                    what = {"bcc": f"거리 {c * 4}px 미만이면", "bcs": f"거리 {c * 4}px 이상이면"}.get(mn, what)
            elif mn in ("bcc", "bcs"):
                if s[1] == "jsr":
                    what = CARRY[s[2]][mn == "bcs"] if s[2] in CARRY else f"{s[2]} 결과가 C={int(mn == 'bcs')}이면"
                elif s[1] in ("adc", "sbc"):
                    what = {"adc": ("올림이 없으면", "올림이 있으면"), "sbc": ("빌림이 있으면(음수)", "빌림이 없으면(0 이상)")}[s[1]][mn == "bcs"]
            elif s[1] in ("and", "bit") and c is not None and mn in ("beq", "bne"):
                n_bits = bin(c).count("1")
                what = ("비트가 꺼져 있으면" if mn == "beq" else "비트가 켜져 있으면") if n_bits == 1 else \
                    (f"${c:02X} 비트가 모두 0이면" if mn == "beq" else f"${c:02X} 비트 중 하나라도 1이면")
            elif s[1] in ("dec", "dex", "dey") and mn in ("beq", "bne"):
                x = {"dex": "X", "dey": "Y"}.get(s[1]) or base(s[2])
                what = f"{'A' if x == 'a' else x} 감소 결과가 0이면" if mn == "beq" else f"{'A' if x == 'a' else x} 감소 결과가 아직 0이 아니면"
            elif s[1] in ("lda", "ldx", "ldy") and s[2]:
                x = base(s[2])
                what = {"beq": f"{x} = 0이면", "bne": f"{x} ≠ 0이면", "bmi": f"{x}의 bit7이 1이면", "bpl": f"{x}의 bit7이 0이면"}[mn]
            elif s[1] == "jsr" and s[2] == "player_attack_is_strong":
                what = {"beq": "맨손 펀치였으면", "bne": "킥이나 무기였으면"}.get(mn)
            if what:
                note = f"{what} → {op}"
        elif m := re.fullmatch(r"bb([rs])(\d)", mn):
            z = op.split(",")[0].strip()
            note = f"{z}의 bit{m[2]}이 {int(m[1] == 's')}이면 → {op.split(',')[-1].strip()}"
        var = base(op)
        if note is None and ram.get(var) and var not in seen and mn[:3] not in ("jsr", "jmp"):
            note = f"{var}: {about(var, top, op.endswith(',y') and var.startswith('obj_'))}"
        if var in ram and note and note.startswith(var + ": "):
            if not op.endswith(",y"):
                seen.add(var)
        if note:
            notes[k] = note
    for k, note in notes.items():
        t = lines[k]
        lines[k] = t + " " * max(1, 72 - len(t)) + "| " + note
    return lines, len(notes)


def load_sounds():
    res = {}
    f = ROOT / "analysis/phase6/parts/sound.ids.tsv"
    for r in csv.reader(f.open(), delimiter="\t"):
        if r and re.fullmatch(r"\$[0-9A-F]{2}", r[0]) and r[-1] != "-":
            res[int(r[0][1:], 16)] = short(r[-1], 50)
    return res
