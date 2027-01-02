"""이식 설정: 손으로 쓴 코드로 바꿀 범위, 진입점, 입출력 대응, RAM 재배치, 특별 처리할 명령."""
# ---- RAM 재배치: (아케이드 첫 주소, 끝, PC 엔진 주소). 표에 없는 주소는 그대로
RELOC = [(0x102B, 0x1100, 0x002B),      # 다이렉트 페이지 변수 -> 제로 페이지. $1000-$102A는 제자리
         (0x3300, 0x3500, 0x0200), (0x3B00, 0x3C40, 0x0400), (0x3FC0, 0x3FE8, 0x0540), (0x5B00, 0x5B60, 0x0570), (0x4800, 0x4C00, 0x0600)]
def reloc(a):
    for lo, hi, n in RELOC:
        if lo <= a < hi: return a - lo + n
    return a
def piece(a):
    """같은 덩어리 안에서만 이름 + 차이로 쓸 수 있다"""
    for lo, hi, n in RELOC:
        if lo <= a < hi: return lo
    return 0x1000 if 0x1000 <= a < 0x102B else 0x1100 if 0x1100 <= a < 0x2000 else a & 0xFC00
PTRNUM = {"b0:6EC7", "b0:7101"}         # 숫자로 적혔지만 RAM 주소인 비교값
# ---- 손으로 쓴 부분: 이름, 뱅크, 첫 주소, 끝
native = [("spr", 0, 0x6000, 0x60CF), ("divide", 0, 0x60CF, 0x6111), ("clear", None, 0x8805, 0x8856), ("service", None, 0x81F8, 0x8205),
          ("walls", None, 0xC5F9, 0xC606), ("stillb", None, 0xC61B, 0xC628), ("stilla", None, 0xC62D, 0xC634), ("blocks", None, 0xC634, 0xC6C4), ("coldraw", None, 0xC38D, 0xC392),
          ("title", 6, 0x713F, 0x718B), ("numbin", 0, 0x696E, 0x6A2B)]
# K = 커널 뱅크(보통 jsr), N = 손으로 쓴 세그먼트(먼 호출)
where = {"sprite_list_build": "K", "divide_word": "K", "cmd_clear_screen": "N", "mode_service": "K", "maze_draw_walls": "K", "still_draw_map_b": "K", "still_draw_map_a_tiles": "K",
         "block_column_draw": "K", "title_draw_tiles": "N", "number_draw_bin": "K"}
native_uses = {"divide": {"A", "B"}}
native_defs = {"divide": {"A", "B", "N", "Z", "C"}}
entries = ["b0:644C", "8186", "8126"]       # 초기화 뒷부분, 한 프레임(인터럽트 처리기), 명령 대기열
noreturn = set(); ret_live = {}; neutral = set()
def rec_col(g, off):
    """적의 죽음 기록 $F35F(7개 x 12바이트)의 코드 포인터 열"""
    return sorted({g.word((None, 0xF35F + 12 * i + off)) for i in range(7)})
def setup(g, F):
    k = lambda v: F(g.space(v, None)); jt = {}
    jt["CD31"] = (None, [k(g.word((None, 0xFA6D + 2 * i))) for i in range(67)])
    for site, off in (("D0FD", 0), ("D101", 2), ("D13E", 8), ("D141", 10)): jt[site] = (None, [k(v) for v in rec_col(g, off)])
    jt["bA:72DB"] = (None, ["bA:%04X" % g.word((10, 0x72FD + 2 * i)) for i in range(16)])
    jt["A194"] = (None, sorted({k(g.word((None, t + 2 * i))) for t, n in ESHOT for i in range(n)}))
    jt["8124"] = (None, ["8805" if i == 0 else "b0:%04X" % g.word((None, 0x812F + 2 * i)) if i != 7 else None for i in range(17)])       # 7번은 글자 자료(원본의 실수)
    jt["A132"] = (None, [k(g.word((None, 0xA151 + 2 * i))) if i != 6 else None for i in range(12)])                                    # 6번은 상태 표(원본의 버그)
    return jt
ESHOT = [(0xA196, 5), (0xA21C, 2), (0xA243, 2), (0xA2D0, 2), (0xA310, 4), (0xA350, 3)]      # 적 탄의 상태 표: 표의 주소가 U로 온다
RECORDS = (0xF35F, 7, 12, {0: "D0FD", 2: "D101", 8: "D13E", 10: "D141"})                    # 이 열은 점프 표의 번호 * 2로 바뀐다
jump_tables = {}
get = lambda n: [f"ldy #{n + 1}", "lda (rY),y", "tax"]          # 기록의 워드 아래 바이트 = 점프 표 안의 위치
field = lambda off, *rest: ["sec", "lda rX", f"sbc #{off}", "sta rP", "lda rX+1", "sbc #0", "sta rP+1", "lda (rP)", *rest]
def field2(r, d): return ["tax", "clc", f"lda {r}", f"adc #<({d})", f"sta {r}", f"lda {r}+1", f"adc #>({d})", f"sta {r}+1", "txa"]
custom = {
    "BF10": ["jsr bg_reset"],
    "8125": ["rts"], "80FB": [], "80FE": [],
    "812D": ["rts"], "81EF": ["rts"], "b0:646E": ["ldx rB", "phx"],                                              # 대기열이 비면 커널로 돌아간다
    "8104": [], "8106": ["rts"],
    "CD25": [], "CD28": [], "CD29": [], "CD2B": [], "CD2C": [], "CD31": field(15, "asl a", "tax", "jsr @TCD31"),
    "D0FD": get(0) + ["jsr @TD0FD"], "D101": get(2) + ["jsr @TD101"], "D13E": get(8) + ["jmp @TD13E"], "D141": get(10) + ["jmp @TD141"],
    # 원본 버그(b0:79A2)로 상태가 -1이 되면 아케이드는 리셋된다. 여기서는 폭발시킨다
    "A194": ["tay", "bmi @A201", "lda (rU),y", "sta rJ", "iny", "lda (rU),y", "sta rJ+1", "jmp (rJ+$2000)"],
    **{a: ["jmp leave_handler"] for a in ("D183", "D18B", "D1B6", "D1D1")},
    **{a: ["clx", "phx", "phx", "ldx rB", "phx"] for a in ("E0F3", "E19D", "E1A6", "E2D7", "E2E0", "E660", "E67D")},      # PSHS PC,B: 가짜 복귀 주소(커널 밖이면 된다)
    "D78B": ["jsr @CFD5", "jmp leave_handler"],
    # 글자 층 읽기(이름 입력 화면)
    "b0:7C6A": ["ldx #0", "ldy #0", "jsr vpeekU"], "b0:7CA9": ["ldx #0", "ldy #0", "jsr vpeekU"], "b0:7D07": ["ldx #0", "ldy #$FC", "jsr vpeekU"], "b0:7D2E": ["ldx #0", "ldy #$FC", "jsr vpeekU"],
    # 기지: 방, 지도, 울타리 그림은 미리 합친 화면을 쓴다
    "C2B0": ["jsr room_draw", "jmp @C306"], "CB33": ["jmp @CB66"], "C98F": ["jsr core_draw"],
    # 부서진 벽 등의 블록 교체: 그림은 bg_replace, 유형 맵은 원래 코드
    "C770": ["jsr bg_replace", "jmp @C810"], "C411": field2("rX", -0x1E00), "C4D4": field2("rX", -0x1E00), "C815": field2("rX", -0x1E00),
    "C898": ["ldx rX+1", "cpx #$0A"],
    # 부호 있는 기록 오프셋(-13 또는 3, -12 또는 -10). 다른 A,r B,r 은 모두 양수의 표 번호다
    "bB:6F2B": ["clx", "tay", "bpl *+3", "dex", "clc", "adc rX", "sta rP", "txa", "adc rX+1", "sta rP+1", "lda (rP)"],
    "bB:6F2F": ["tay", "clc", "lda rB", "adc rX", "sta rP", "lda rX+1", "adc #$FF", "sta rP+1", "lda (rP)", "sta rB", "tya"],
    # 코사인은 표의 끝에서 음수 번호로 거꾸로 읽는다
    **{a: ["clx", "tay", "bpl *+3", "dex", "clc", "adc rU", "sta rP", "txa", "adc rU+1", "sta rP+1", "lda (rP)", "sta rB"] for a in ("b0:758C", "b0:75B7")},
    # 물체 기록 지우기: $1E00부터는 이 게임이 쓰지 않고 이식판의 색 대기열(BSS3)이 있다. 원작처럼 $1F7F까지 지우면 보낼 색이 사라진다
    **{a: ["ldx rX+1", "cpx #$1E"] for a in ("869A", "b0:721A")},
    # 크레디트 표시: 이식판은 언제나 무료 플레이라 "FREE PLAY"를 그리지 않는다
    "b0:6AFB": ["rts"],
    # 큰 지우기 루프: 재배치한 부분만 지운다
    "855A": ["jmp @8567"], "869F": ["jsr clear_work", "rts"], "b0:721F": ["jsr clear_work", "rts"], "86CA": ["jsr clear_carry", "rts"],
    # 스크롤로 드러난 줄: 타일은 배경 엔진(bg_scroll)이 그리므로 유형 맵 부분만 남긴다. 맵 B는 합쳐진 타일에 들어 있다
    "C392": ["jmp @C408"], "C465": ["jmp @C4CB"], "C0F8": [], "C0FB": [], "C0FE": [], "C18D": [], "C190": [], "C193": [],
}
def add_custom(io_entry): custom.update(io_entry)
prefix = {"BF10"}                             # 스테이지의 변수를 처음으로: 배경 엔진도 처음부터
io = {"IO_BANKSWITCH": "jsr setbank", "IO_SOUNDLATCH": "jsr snd_cmd", "IO_SOUND_IRQ": None, "IO_WATCHDOG": None, "IO_COIN_COUNTER": None,
      **{f"K{c}_CTRL{i}": None for c in (1, 2) for i in range(8)}, "IO_SYSTEM": "io_system", "IO_P1": "io_p1", "IO_P2": "io_p2", "IO_DSW1": "io_dsw1", "IO_DSW2": "io_dsw2", "IO_DSW3": "io_dsw3"}
# 글자 층에 쓰는 명령이 있는 범위(뱅크, 첫 주소, 끝)
VIDEO = [(0, 0x65EB, 0x6637), (0, 0x68F4, 0x6900), (0, 0x6A2B, 0x6A70), (0, 0x6B34, 0x6B4E), (0, 0x6BF3, 0x6BFD), (0, 0x6CFC, 0x6D10), (0, 0x6DE7, 0x6E13), (0, 0x6E75, 0x6EA2), (0, 0x74C8, 0x74F7),
         (0, 0x7BCD, 0x7BD1), (0, 0x7C87, 0x7C89), (0, 0x7CA5, 0x7CA9), (0, 0x7D11, 0x7D15), (0, 0x7D38, 0x7D3C), (None, 0xCC60, 0xCC75)]
def is_video(k): return any(k[0] == b and lo <= k[1] < hi for b, lo, hi in VIDEO)
drop_data = []
kernel_far = ('boot', 'frame_end', 'bg_reset_n', 'still_n', 'walls_n', 'room_n', 'core_n', 'repl_n')          # 커널이 부르는 손으로 쓴 세그먼트의 루틴
together = [["A194", "A191"], ["D08F", "D144", "D15D", "D16A", "D16F", "D172", "D18E", "D1B9", "E19D", "E1A6", "E660", "E67D"]]     # 뒤쪽: 적의 죽음. B가 스택에 있는 채로 옮겨 다닌다
