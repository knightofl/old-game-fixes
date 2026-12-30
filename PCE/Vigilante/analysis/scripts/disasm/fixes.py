"""Bug fixes as conditional assembly (.if BUGFIX). gen.py calls apply() on the finished text of each source file.

Each fix keeps every address: the replacement has exactly the size of the original lines (checked by .assert), extra code and
data go to $FF fill of the fixed bank / bank 7. With BUGFIX = 0 the ROM is byte-identical to the original.
A site is (file, anchor, expected original code lines, replacement lines). The anchor is an instruction address ("@A85D") or a
label plus number of lines below it ("anim7_C0FA+5").
"""
import re

HANG = "    jsr fix_hang_damage"

FIXES = [
 (1, "1면 보스가 연속 치기 뒤 너무 오래 굳는 문제", """
원본은 `lda $0040`, `lda $00A0`(메모리 읽기)이다. 이 주소는 I/O 영역이라 실행에서는 항상 0이 읽혔다.
바로 위 $A7EE가 `lda #$A0`을 쓰는 것으로 보아 즉시값 표시 `#`이 빠진 것으로 보인다[추정].
카운터가 0에서 시작하므로 $C0에 닿을 때까지 96프레임 동안 굳는다(프레임마다 2씩 증가).
수정: 즉시값으로 바꾼다. 2단째가 맞았으면 $40부터 64프레임, 빗나갔으면 $A0부터 16프레임 굳는다.""",
  [("main", "@A85D", ["lda a:$0040"], ["    lda #$40", "    nop"]),
   ("main", "@A86B", ["lda a:$00A0"], ["    lda #$A0", "    nop"])]),
 (2, "막대 적이 서서 친 펀치에 제대로 비틀거리지 않는 문제", """
원본은 player_attack_height가 A에 넣은 자세 값(0 앉아 킥, 1 앉아 펀치, 2 그 외)을 바로 다음 lda로 덮어쓴다.
A가 항상 $C0이 되어 뒤의 `cmp #$02 / beq`가 성립하지 않고, 상태 16(서서 친 펀치용 비틀거림)에 도달하지 못한다.
같은 구조인 clubman_take_hit($B235)은 pha/pla로 A를 지킨다.
수정: pha/pla를 넣는다. 두 애니의 상위 바이트가 같으므로 두 번째 상위 바이트 쓰기를 빼서 자리를 만든다.""",
  [("main", "@9B7F", ["lda #<anim7_C087", "sta $26", "lda #>anim7_C087", "sta $27", "cmp #$02", "bcc L_03_9B95", "pha",
                      "lda #<anim7_C08E", "sta $26", "lda #>anim7_C08E", "sta $27", "pla"],
    ["    pha                                         ; 자세 값을 보존한다", "    lda #<anim7_C087", "    sta $26",
     "    lda #>anim7_C087", "    sta $27", "    pla                                         ; 자세 값을 되돌린다", "    cmp #$02",
     "    bcc L_03_9B95                               ; 앉은 공격이면 anim7_C087 그대로", "    pha", "    lda #<anim7_C08E",
     "    sta $26                                     ; 상위 바이트는 anim7_C087과 같다", "    pla", "    nop", "    nop",
     "    .assert >anim7_C087 = >anim7_C08E, error, \"high bytes differ\""])]),
 (3, "5면 보스 펀치가 팔을 뻗기 전에, 엉뚱한 범위로 맞는 문제", """
원본은 이 상태에서 상자 목록 위치 $278E/F를 새 그림에 맞추지 않는다. enemy_attack_player는 부를 때마다 위치를 2바이트
전진시키므로, 직전 걷기 그림 뒤의 스프라이트 데이터를 판정 상자로 읽는다. 폭 213px짜리 상자까지 나온다.
쓰이지 않는 상태 4는 box_list_skip_player_attack을 불러 위치를 바르게 맞춘다.
수정: 같은 호출을 넣는다. 자리가 없어 고정 뱅크 빈 공간의 fix_boss5_punch_box를 거친다.""",
  [("main", "@DB49", ["jsr enemy_block_player"], ["    jsr fix_boss5_punch_box"])]),
 (4, "사슬·맨손 적의 공격 판정이 엉뚱한 상자를 읽는 문제", """
공격 동작에 쓰는 그림 중 frame7_CD66(사슬)과 frame7_D0CF(맨손)에는 공격 상자 포인터가 없다. 원본은 다음 그림의 머리 바이트를
포인터로 읽는다. 맨손은 주먹을 뻗기도 전에 앞뒤로 폭 206px인 상자로 맞고, 사슬은 땅속의 상자라 겉으로 드러나지 않는다.
수정: 공격 상자(빈 상자 boxes_bank7)를 붙인 복사본을 뱅크 7의 빈 공간에 두고, 공격 애니 4개만 그쪽을 가리키게 한다.""",
  [("bank07", "anim7_C0FA+5", [".word frame7_CD66"], ["    .word fix_frame7_CD66"]),
   ("bank07", "anim7_C103+5", [".word frame7_CD66"], ["    .word fix_frame7_CD66"]),
   ("bank07", "anim7_C15A+2", [".word frame7_D0CF"], ["    .word fix_frame7_D0CF"]),
   ("bank07", "anim7_C15A+5", [".word frame7_D0CF"], ["    .word fix_frame7_D0CF"]),
   ("bank07", "anim7_C165+2", [".word frame7_D0CF"], ["    .word fix_frame7_D0CF"]),
   ("bank07", "anim7_C165+5", [".word frame7_D0CF"], ["    .word fix_frame7_D0CF"])]),
 (5, "3면 보스의 뒷걸음질이 1프레임 만에 끝나는 문제", """
버그가 둘 겹쳐 있다. 고친 위치는 $B78B(속도), $B7C2(분기), $B7DD(벽)이다.
속도: 원본은 A에 $06(6/16px/프레임)을 넣고 face_player를 부르는데, 그 루틴이 A를 덮어쓴다. 실제 속도는 1/16px 안팎이고
플레이어 쪽으로 걷기도 한다. 수정: 호출을 먼저 하고 속도를 나중에 넣는다.
분기: 원본은 구슬 쪽 그림을 그린 직후의 캐리로 분기한다. 그리기는 성공하면 C=0을 돌려주므로 거의 항상 접근(상태 33)으로 빠지고,
아래의 몸통 그리기·피격 검사·거리 검사(80px 이상이면 상태 32)가 실행되지 않는다. 다른 쇠구슬 상태(28 등)에는 이 분기가 없다.
수정: 조건 없이 아래로 이어지게 한다. 80px까지 물러난 뒤 다음 투척을 준비한다.
벽에 막히면 80px를 벌릴 수 없어 계속 뒷걸음질만 하게 되므로, 그때는 fix_boss3_retreat_distance가 80px로 쳐서 다음으로 넘긴다.""",
  [("main", "@B78B", ["lda #$06", "jsr face_player"], ["    jsr face_player", "    lda #$06"]),
   ("main", "@B7C2", ["bcs L_04_B7C7"], ["    bra L_04_B7C7"]),
   ("main", "@B7DD", ["jsr obj_player_distance_div4"], ["    jsr fix_boss3_retreat_distance"])]),
 (6, "5면 틈에 매달렸을 때 좌우 키 오르기가 한쪽에서만 되는 문제", """
원본은 좌우 키 값을 오른쪽으로 한 칸 밀어 bit7이 항상 0이 된다. 그래서 어느 키를 누르든 왼쪽을 보고 있을 때만 오른다.
수정: 바라보는 쪽의 키(왼쪽=bit7, 오른쪽=bit5)를 누르면 오른다. 위 키로 오르는 동작은 그대로다.
원래 의도한 방향은 확인할 수 없어, 오르는 동작이 앞으로 나아가는 것에 맞춰 정했다[추정].""",
  [("main", "@559D", ["pha", "ror a", "pla", "ror a", "eor obj_dir_flags,x", "bmi L_01_55A9"],
    ["    eor obj_dir_flags,x                         ; 왼쪽 키(bit7)와 방향(bit7, 1=왼쪽)이 같으면 bit7=0",
     "    bpl L_01_55A9                               ; 바라보는 쪽을 눌렀다: 오른다", "    nop", "    nop", "    nop", "    nop"])]),
 (7, "5면 틈에 매달린 채 맞으면 63 피해가 매 프레임 반복되는 문제", """
원본은 피격 비트를 보면 player_apply_damage(63)를 부르는데, 그 루틴이 같은 비트(hit_events bit0)를 다시 세운다.
다음 프레임에도 피격으로 처리되어 가득 찬 체력도 2프레임에 0이 된다. 즉사가 의도였는지는 확인할 수 없다[추정].
수정: 추가 피해 63은 한 번만 준다. 고정 뱅크 빈 공간의 fix_hang_damage가 피해를 준 뒤 비트를 지운다.""",
  [("main", "@555A", ["jsr player_apply_damage"], [HANG]), ("main", "@557E", ["jsr player_apply_damage"], [HANG]),
   ("main", "@55F5", ["jsr player_apply_damage"], [HANG])]),
 (8, "오토바이 점수를 그래픽 칩 상태값으로 고르는 문제", """
원본은 `lda $0000`으로 VDC 상태 레지스터를 읽어 점수 번호로 쓴다. 관측한 값은 0(10점)이었지만 항상 그렇다는 보장이 없다.
수정: 관측된 값 0으로 고정한다. 원래 주려던 점수는 확인할 수 없다.""",
  [("main", "@93FD", ["lda a:VDC_AR"], ["    lda #$00                                    ; 점수 번호 0 = 10점", "    nop"])]),
 (9, "배경 타일을 저장된 것보다 많이 푸는 문제", """
원본의 1·3·4·5면 타일 수는 실제로 저장된 수보다 많아서, 뒤에 있는 다음 면의 타일이나 사운드 코드까지 그림으로 푼다.
맵이 쓰는 타일은 모두 저장된 범위 안이라 화면에는 드러나지 않고, 면 로드 시간만 길어진다.
수정: 실제로 저장된 타일 수로 고친다.""",
  [("bank00", "stage_tiles_count+1", [".word $030F"], ["    .word 778                               ; 1면 타일 수"]),
   ("bank00", "stage_tiles_bank_add+6", [".word $022A"], ["    .word 481                               ; 3면 타일 수"]),
   ("bank00", "stage_tiles_bank_add+9", [".word $0313"], ["    .word 569                               ; 4면 타일 수"]),
   ("bank00", "stage_tiles_bank_add+12", [".word $031F"], ["    .word 478                               ; 5면 타일 수"])]),
 (10, "다른 객체의 값을 읽거나 지우는 문제(색인 누락)", """
원본은 `,x`가 빠져 자기 자신이 아니라 0번 슬롯(게임 흐름 객체)의 값을 쓴다[추정: 바로 뒤의 상위 바이트 읽기에는 `,x`가 있다].
$8E81은 권총 적 출현 구역의 왼쪽 경계 하위 바이트, $9313은 오토바이가 감속을 시작할 때의 세로 속도다.
수정: 두 명령에 `,x`를 붙인다.""",
  [("main", "@8E81", ["lda obj_x_lo"], ["    lda obj_x_lo,x"]), ("main", "@9313", ["stz obj_vel_y"], ["    stz obj_vel_y,x"])]),
 (11, "올라오는 졸개가 떨어질 때 세로 속도가 무시되는 문제", """
원본은 A에 속도 $20(2px/프레임)을 넣은 뒤 face_player_move_back을 부르는데, 그 루틴이 A를 덮어쓴다.
그래서 세로 속도 자리에 엉뚱한 값(가로 속도 계산의 나머지)이 들어간다.
수정: 호출을 먼저 하고 속도를 나중에 넣는다. 졸개는 2px/프레임으로 떨어지기 시작한다.""",
  [("main", "@A3A1", ["lda #$20", "jsr face_player_move_back"], ["    jsr face_player_move_back", "    lda #$20"])]),
]

BANK00_FILL = ("    .res 238, $FF", """; 버그 수정판에서만 쓰는 보조 루틴. 고정 뱅크는 언제나 매핑돼 있으므로 어느 뱅크의 코드에서든 부를 수 있다.
fix_area_start:
; [수정 3] 플레이어를 막는 원래 호출을 한 뒤, 방금 그린 그림의 상자 목록 위치를 $278E/F에 저장한다.
fix_boss5_punch_box:
    jsr enemy_block_player
    jmp box_list_skip_player_attack

; [수정 5] 3면 보스가 뒷걸음질할 때의 거리/4를 A로 돌려준다. 벽에 막혔으면(obj_hit_latch bit3) $14(80px)를 준다.
fix_boss3_retreat_distance:
    lda obj_hit_latch,x
    and #$08
    bne @wall
    jmp obj_player_distance_div4
@wall:
    lda #$14
    rts

; [수정 7] A의 추가 피해를 준 뒤 hit_events bit0(정수 피해)을 지워 다음 프레임에 반복되지 않게 한다.
fix_hang_damage:
    jsr player_apply_damage
    lda #$01
    trb hit_events
    rts
fix_area_end:
    .res 238 - (fix_area_end - fix_area_start), $FF""")


def frame_copy(lines, label):
    """Source lines of a sprite frame, to be repeated with an added attack box."""
    i = lines.index(label + ":") + 1
    out = []
    while re.match(r"    \.", lines[i]):
        out.append(lines[i])
        i += 1
    return out


def code_of(line):
    return re.sub(r"\s+", " ", line.split(";")[0].strip())


def apply(group, lines):
    """Return the lines of source file `group` with the conditional blocks inserted."""
    edits = []
    for no, title, why, sites in FIXES:
        first = True
        for g, anchor, old, new in sites:
            if g != group:
                first = False
                continue
            if anchor[0] == "@":
                i = next(k for k, t in enumerate(lines) if re.search(rf"; {anchor[1:]} [0-9A-F]{{2}}( |$)", t))
            else:
                label, n = anchor.split("+")
                i, n = lines.index(label + ":"), int(n)
                while n:
                    i += 1
                    n -= bool(re.match(r"    \S", lines[i]))
            seg = lines[i : i + len(old)]
            assert [code_of(t) for t in seg] == old, (no, anchor, seg)
            size = sum(2 if ".word" in t else len(re.search(r"; [0-9A-F]{4} ((?:[0-9A-F]{2} ?)+)", t)[1].split()) for t in seg)
            note = [f"; ┌ [버그 수정 {no}] {title}"]
            note += [f"; │ {t}" for t in why.strip().splitlines()] if first else ["; │ 설명은 이 수정의 첫 번째 위치를 볼 것."]
            tag = f"fix_{no}_{anchor.strip('@').replace('+', '_')}"
            edits.append((i, len(old), note + [f"{tag}:", ".if BUGFIX", *new, ".else", *seg, ".endif", f"; └ 크기 확인: 뒤쪽 주소는 바뀌지 않는다.",
                                               f"    .assert * - {tag} = {size}, error, \"size of {tag}\""], tag))
            first = False
    for i, n, text, tag in sorted(edits, reverse=True):
        lines[i : i + n] = text
    if group == "bank00":
        i = lines.index(BANK00_FILL[0])
        lines[i : i + 1] = [".if BUGFIX", *BANK00_FILL[1].splitlines(), ".else", BANK00_FILL[0], ".endif"]
    if group == "bank07":
        i = max(k for k, t in enumerate(lines) if t.startswith("    .res "))
        size = int(re.search(r"\.res (\d+)", lines[i])[1])
        new = ["; [수정 4] 공격 상자 포인터를 덧붙인 그림 복사본. 원래 그림은 공격이 아닌 동작에서도 쓰므로 그대로 둔다.", "fix_frames_start:"]
        for f in ("frame7_CD66", "frame7_D0CF"):
            new += [f"fix_{f}:", *frame_copy(lines, f), "    .word boxes_bank7                       ; 추가한 공격 상자(크기 0 = 공격 없음)"]
        new += ["fix_frames_end:", f"    .res {size} - (fix_frames_end - fix_frames_start), $FF"]
        lines[i : i + 1] = [".if BUGFIX", *new, ".else", lines[i], ".endif"]
    return lines
