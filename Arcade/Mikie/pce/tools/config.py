"""이식 설정: 손으로 쓴 코드로 바꿀 범위, 진입점, 입출력 대응, 특별 처리할 명령."""
KRAM = {}
# ---- 손으로 쓴 부분: 이름, 뱅크(None), 첫 주소, 끝
native = [("swap", None, 0x6CA6, 0x6CD8),          # 두 플레이어의 상태 블록 맞바꾸기(스택을 자료 창고로 쓴다)
          ("digits", None, 0x727F, 0x72D4),        # 이진 -> 십진. 숫자 6개를 스택에 남기고 돌아간다
          ("number", None, 0x72D4, 0x731F),        # 위의 결과를 쓰는 두 출력 루틴
          ("rankstep", None, 0x7649, 0x76A7)]
where = {"swap_player_states": "K", "print_number": "K", "print_rank_step": "K"}
native_uses, native_defs = {}, {}
entries = ["6097", "620A", "61BC"]      # 초기화의 뒷부분, 한 프레임(수직 귀선 처리기), 작업 큐
cut = {"6211", "6225", "6233", "6657", "6659", "6E7D", "6E80"}      # 복제 방지, 추가 ROM, 테스트 모드로 가는 갈래
noreturn = set(); ret_live = {}; neutral = set()
def setup(g, F):
    words = lambda t, n: ["%04X" % g.word((None, t + 2 * i)) for i in range(n)]
    return {"91F8": (None, words(0xDC0C, 4)),       # 박치기 방향별 판정 루틴
            "61BA": (None, [w if i != 7 else None for i, w in enumerate(words(0xCFBD, 17))]),      # 작업 표. 7번은 글자 자료다(쓰이지 않는다)
            "8308": (None, words(0xDA2D, 14)),      # 방 1(앞 7개)과 방 3(뒤 7개)의 구간별 루틴
            "B72C": (None, [w if w != "0000" else None for w in words(0xF295, 5)]),      # obj13의 순찰: 방향 0, 2, 4, (6), 8
            "AD4C": (None, words(0xF1F3, 7))}       # 방별 장애물 검사 루틴
jump_tables = {}
custom = {
    "60C0": [],                                     # LDS: 스택은 커널의 것을 쓴다
    "61A2": ["rts"],                                # 초기화 끝: 커널로 돌아간다
    "61C5": ["rts"],                                # 큐가 비었으면 커널로 돌아가 다음 프레임을 기다린다
    "60E6": ["ldx rB", "phx"],                      # STB ,-S
    "91CA": ["tay", "sty rY"],                      # Y = 판정 루틴의 주소 대신 방향 x 2
    "91F8": ["ldx rY", "jsr @T91F8"],
    "AD4C": ["pha", "lda stage", "asl a", "tax", "pla", "jmp @TAD4C"],      # zone_func는 방 번호로 정해진다($681D)
    # 대기 화면에서는 이동 목록의 포인터가 0부터 시작한다. 아케이드의 그 자리는 0이 든 RAM이고 여기서는 하드웨어 레지스터다: 0으로 읽는다
    "C803": ["ldy #1", "ldx rU+1", "cpx #$40", "bcc *+10", "lda (rU),y", "sta rB", "lda (rU)", "bra *+5", "cla", "stz rB"]
            + ["tax", "clc", "lda rU", "adc #2", "sta rU", "bcc *+4", "inc rU+1", "txa"],
    "6687": ["ldx rY+1", "cpx #$40", "bcs *+5", "jmp anim_null"],            # 쓰이지 않는 객체의 애니메이션 포인터도 0부터 시작한다
    "8308": ["clc", "adc rY", "sec", "sbc #$2D", "tax", "jsr @T8308"],     # Y = $DA2D 또는 $DA3B
    "BAD4": ["ldx rU", "ldy rX", "stx rX", "sty rU", "ldx rU+1", "ldy rX+1", "stx rX+1", "sty rU+1"],      # EXG U,X
    "6211": ["jmp @6228"],                          # $5FF0의 추가 ROM 검사는 뺀다
    "6233": [],                                     # 테스트 모드는 없다
    "624A": [], "624D": ["rts"],                    # 처리기의 끝: RTI 대신 RTS
    "75BC": ["rts"],                                # "FREE PLAY"는 쓰지 않는다: 언제나 무료이고, 맨 아랫줄이라 화면에 따라 잘린다
    "6657": ["rts"], "6E7D": ["rts"],               # 복제 방지의 일부러 만든 폭주: 이식판에서는 일어나지 않는다
    "6FFF": ["jsr frame_wait"],                     # CWAI: 그림 하나를 내보내고 다음 프레임의 처리기를 부른 뒤 이어서 한다
}
prefix = {"6687"}                       # 명령 앞에 custom을 덧붙이는 곳
io = {"IO_COIN1": None, "IO_COIN2": None, "IO_SOUNDON": None, "IO_END": None, "IO_FLIP": None, "IO_IRQ_ENABLE": None, "IO_WATCHDOG": None, "IO_2300": None,
      "IO_PALBANK": "jsr set_palbank", "IO_SOUNDLATCH": "jsr snd_cmd", "IO_SYSTEM": "io_system", "IO_P1": "io_p1", "IO_P2": "io_p2",
      "IO_DSW1": "io_dsw1", "IO_DSW2": "io_dsw2", "IO_DSW3": "io_dsw3"}
# ---- 화면 RAM($3840-$3FBF)에 쓰는 명령. 앞의 것은 MAME 기록(tools/mame/portprof.lua)에서 본 것, 뒤의 것은 실행되지 않아 소스를 읽고 고른 것
VIDEO = set("""61E1 61E3 61F4 61F8 6420 65EF 661D 6FF5 6FF9 7073 7075 709D 70A1 70BF 70C1 71E3 71E7 72D9 72DB 72DE 72E1 72E4 72E8 72EE 72F2 72F6 72FA 72FE 7302
7311 7316 7339 733B 737A 737C 737F 7382 7390 7392 73EB 73F1 73F7 73F9 7413 7416 7458 745E 74AA 74B0 74E4 74E6 74F0 756F 75B6 761C 7620 7624 762A 762E 7633 7677
768B 7698 7BD7 7BDB 7C06 7C37 7C39 8BBB 8BC1 8C69 8D77 8D7B 8E26 8E2A 8F93 8F97 9022 903D 9052 906C 906E 9123 9125 A02B A02D A836 A841 BEF3 BEF5 C0A2 C0A4 C0BD
C0BF C474 C505 C517
6B99 6BAC 6BB0 6BB4 6BC5 7359 735B 8EC2 8F09 8F26 8F2A BDE6 BDE8 BE01""".split())
def is_video(k): return "%04X" % k[1] in VIDEO
kernel_far = ('frame_end',)          # 커널이 부르는 손으로 쓴 세그먼트의 루틴
together = []
