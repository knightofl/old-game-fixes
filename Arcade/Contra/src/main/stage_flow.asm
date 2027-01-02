* stage_flow - 시작 주소 $BE50
* 스테이지 시작, 스크롤, 스테이지 끝의 처리.

* 게임 시작: DIP 스위치에서 진행 난이도를 정한다. diff_level = diff_floor = 2 * 설정.
* 긴 스테이지(스테이지 6)의 일회성 플래그 3FC9-3FCD 와 3FE0 (엔딩의 상태)도 지운다.
difficulty_init
        CLRA                            ; BE50 4f
        STA    stage6_sect1_done        ; BE51 b73fc9  CA92 가 쓰는 팔레트 / 음악 변경 플래그
        STA    stage6_sect2_done        ; BE54 b73fca
        STA    stage6_sect3_done        ; BE57 b73fcb
        STA    stage6_at_6fe            ; BE5A b73fcc
        STA    stage6_at_10fe           ; BE5D b73fcd
        STA    ending_step              ; BE60 b73fe0  마지막 장면의 상태, 표 F344
        LDA    <dsw2_inv                ; BE63 962c  b5-6 난이도, 이미 반전됨: 0 쉬움, 3 가장 어려움
        ROLA                            ; BE65 49  캐리를 거쳐 네 번 회전: b5 -> b0, b6 -> b1
        ROLA                            ; BE66 49
        ROLA                            ; BE67 49
        ROLA                            ; BE68 49
        ANDA   #$03                     ; BE69 8403  0-3
        STA    dip_difficulty           ; BE6B b73fc3
        LSLA                            ; BE6E 48  설정의 두 배가 시작 단계값이다
        STA    diff_level               ; BE6F b73fc0
        STA    diff_floor               ; BE72 b73fc2
        LDU    #diff_step_times         ; BE75 cef200  두 상승 사이의 초 * 60, 설정마다 워드 하나
        LDA    dip_difficulty           ; BE78 b63fc3
        LSLA                            ; BE7B 48
        STA    dip_difficulty_x2        ; BE7C b73fc8
        LDX    A,U                      ; BE7F aec6  3000 / 2700 / 2400 / 2100 프레임
        STX    diff_timer               ; BE81 bf3fc4
        LDU    #diff_floor_times        ; BE84 cef208  하한도 같음
        LDA    dip_difficulty_x2        ; BE87 b63fc8
        LDX    A,U                      ; BE8A aec6  6000 / 5400 / 4800 / 4200 프레임
        STX    diff_floor_timer         ; BE8C bf3fc6
        RTS                             ; BE8F 39

* 플레이의 매 프레임: 시간에 따라 diff_level 을 올리고(최대 15), 하한은 절반 속도로 올리며, 플레이어를 잃으면 내린다.
* two_players 와 weapon_bits 도 설정한다.
difficulty_update
        CLR    two_players              ; BE90 7f3b60
        LDA    <players_active          ; BE93 9615
        ANDA   #$03                     ; BE95 8403  두 플레이어 비트
        CMPA   #$03                     ; BE97 8103
        BNE    loc_BE9E                 ; BE99 2603
        INC    two_players              ; BE9B 7c3b60  플레이어 두 명
loc_BE9E
        CLRB                            ; BE9E 5f
        LDA    p1_obj                   ; BE9F b61200  상태 바이트 b7: 플레이어 1이 살아서 플레이 중
        BPL    loc_BEA7                 ; BEA2 2a03
        ORB    p1_weapon                ; BEA4 fa1215  플레이어 1의 무기(기록 +5)
loc_BEA7
        LDA    p2_obj                   ; BEA7 b612c0  플레이어 2도 같음
        BPL    loc_BEAF                 ; BEAA 2a03
        ORB    p2_weapon                ; BEAC fa12d5
loc_BEAF
        ANDB   #$FE                     ; BEAF c4fe  무기 번호만, b0 은 다른 용도
        STB    weapon_bits              ; BEB1 f73b61
        LDX    diff_timer               ; BEB4 be3fc4  다음 상승까지의 시간
        LEAX   <<-1,X                   ; BEB7 301f
        BNE    loc_BECE                 ; BEB9 2613
        LDA    diff_level               ; BEBB b63fc0
        CMPA   #$0F                     ; BEBE 810f  이미 최대
        BEQ    loc_BEC5                 ; BEC0 2703
        INC    diff_level               ; BEC2 7c3fc0  한 단계 어렵게
loc_BEC5
        LDU    #diff_step_times         ; BEC5 cef200  DIP 설정의 간격을 다시 읽는다
        LDA    dip_difficulty           ; BEC8 b63fc3
        LSLA                            ; BECB 48
        LDX    A,U                      ; BECC aec6
loc_BECE
        STX    diff_timer               ; BECE bf3fc4
        LDX    diff_floor_timer         ; BED1 be3fc6  하한에는 더 긴 자체 타이머가 있다
        LEAX   <<-1,X                   ; BED4 301f
        BNE    loc_BEEB                 ; BED6 2613
        LDA    diff_floor               ; BED8 b63fc2
        CMPA   #$0F                     ; BEDB 810f  최대 15
        BEQ    loc_BEE2                 ; BEDD 2703
        INC    diff_floor               ; BEDF 7c3fc2
loc_BEE2
        LDU    #diff_floor_times        ; BEE2 cef208  다시 읽기
        LDA    dip_difficulty           ; BEE5 b63fc3
        LSLA                            ; BEE8 48
        LDX    A,U                      ; BEE9 aec6
loc_BEEB
        STX    diff_floor_timer         ; BEEB bf3fc6
        LDA    player_died              ; BEEE b63b0c  이 프레임에 목숨을 잃은 플레이어가 있나?
        BEQ    loc_BF0F                 ; BEF1 271c
        LDA    diff_level               ; BEF3 b63fc0
        LDB    two_players              ; BEF6 f63b60  2인: 1단계 내림, 1인: 2단계
        BNE    loc_BEFF                 ; BEF9 2604
        SUBA   #$02                     ; BEFB 8002
        BRA    loc_BF01                 ; BEFD 2002
loc_BEFF
        SUBA   #$01                     ; BEFF 8001
loc_BF01
        BCC    loc_BF04                 ; BF01 2401  빌림: 0 미만
        CLRA                            ; BF03 4f  가장 쉬운 설정에서 게임 초반에 목숨을 잃을 때만
loc_BF04
        CMPA   diff_floor               ; BF04 b13fc2  하한보다 낮지 않게
        BCC    loc_BF0C                 ; BF07 2403
        LDA    diff_floor               ; BF09 b63fc2
loc_BF0C
        STA    diff_level               ; BF0C b73fc0  새 단계값
loc_BF0F
        RTS                             ; BF0F 39

* 스테이지의 상수(스테이지 종류, 맵, 뱅크)를 읽고 거리, 플래그, stage_step 을 지운다.
stage_init_vars
        LDU    #stage_type_by_stage     ; BF10 cef220
        LDB    <stage                   ; BF13 d6c6  표 인덱스: 스테이지 0-7
        LDA    B,U                      ; BF15 a6c5
        STA    <stage_type              ; BF17 97d4  스크롤 방향과 핸들러를 고른다
        LDU    #stage_variants          ; BF19 cef238
        LDA    B,U                      ; BF1C a6c5
        STA    <stage_variant           ; BF1E 97e4  스테이지 4-6은 1
        LDU    #stage_bg_repeats        ; BF20 cef228
        LDA    B,U                      ; BF23 a6c5
        STA    <bg_repeats              ; BF25 97ed  스테이지 0과 3: 맵 B가 반복된다
        LDU    #stage_map_a_ptrs        ; BF27 cef260
        LSLB                            ; BF2A 58  워드 표
        LDY    B,U                      ; BF2B 10aec5  맵 A: 바닥과 벽이 있는 레이어
        STY    <map_a_ptr               ; BF2E 109fde
        LDU    #stage_map_b_ptrs        ; BF31 cef270
        LDY    B,U                      ; BF34 10aec5  맵 B: 다른 레이어
        STY    map_b_ptr                ; BF37 10bf3b46
        LDU    #stage_map_a_banks       ; BF3B cef230
        LSRB                            ; BF3E 54  바이트 인덱스로 되돌린다
        LDA    B,U                      ; BF3F a6c5
        STA    <map_a_bank              ; BF41 97cd  뱅크 5, 미로 스테이지 1과 4는 9
        CLRA                            ; BF43 4f  모든 카운터용으로 D = 0
        CLRB                            ; BF44 5f
        STD    <scroll_y_dist           ; BF45 ddb0
        STD    <map_next_row            ; BF47 ddb2
        STD    <scroll_x_dist           ; BF49 ddb4
        STD    <map_next_col            ; BF4B ddb6  맵 A의 열 카운터
        STD    bg_scroll_y_dist         ; BF4D fd3b30
        STD    bg_next_row              ; BF50 fd3b34  맵 B의 값도
        STD    bg_scroll_x_dist         ; BF53 fd3b32
        STD    bg_next_col              ; BF56 fd3b36
        STA    <stage_clear             ; BF59 97d9  stage_clear
        STA    <scroll_done             ; BF5B 97e6
        STA    <auto_scroll             ; BF5D 97e5
        STA    <fight_lock              ; BF5F 97e3  보스 없음
        STA    boss_dead                ; BF61 b73b2d  boss_dead, kill_all_enemies
        STA    kill_all_enemies         ; BF64 b73b2c
        STA    <stage_step              ; BF67 97c7  핸들러는 초기화 단계부터 시작
        STA    spawn_list_pos           ; BF69 b73b00  적 목록의 다음 항목
        STA    maze_boss_new            ; BF6C b73b18
        STA    still_stage_new          ; BF6F b73b19
        RTS                             ; BF72 39

* 화면이 꺼진 동안 스테이지를 준비한다: 변수, 스크롤 0, 스크롤하는 종류는 맵의 첫 화면.
stage_start
        BSR    stage_init_vars          ; BF73 8d9b
        JSR    scroll_distance_reset    ; BF75 bdc274
        LDB    <stage_type              ; BF78 d6d4  종류 0: 정지 화면 하나, 핸들러가 그린다
        BEQ    loc_BF82                 ; BF7A 2706
        CMPB   #$05                     ; BF7C c105  종류 5: 미로, 방은 핸들러가 그린다
        BEQ    loc_BF82                 ; BF7E 2702
        BSR    stage_draw_first         ; BF80 8d01  종류 1-4: 맵 256 픽셀을 그린다
loc_BF82
        RTS                             ; BF82 39

* 8픽셀 스크롤을 32 번 흉내 내며 매번 스테이지 핸들러를 실행해 화면을 채운다.
* 기록(F280, 스테이지 종류 - 1 별): scroll_dx 의 부호, scroll_dy 의 부호, 거리 A, 거리 B, 스크롤 A, 스크롤 B의 포인터, 스크롤 양(+8 또는 -8).
* 이후 거리를 지우지 않으므로 플레이는 거리 256 지점에서 시작한다.
stage_draw_first
        LDU    #first_draw_ptrs         ; BF83 cef280
        LDA    <stage_type              ; BF86 96d4
        DECA                            ; BF88 4a  종류 1이 첫 기록
        LSLA                            ; BF89 48
        LDU    A,U                      ; BF8A eec6
        LDD    ,U                       ; BF8C ecc4  스크롤 부호, 방향만 의미가 있다
        STA    <scroll_dx               ; BF8E 97b8
        STA    bg_scroll_dx             ; BF90 b73b38  두 층이 같은 쪽으로 움직인다
        STB    <scroll_dy               ; BF93 d7b9
        STB    bg_scroll_dy             ; BF95 f73b39
        LDB    #$20                     ; BF98 c620  8픽셀짜리 줄 32 개
        STB    <turn_step               ; BF9A d7da
        STU    <tmp_ae                  ; BF9C dfae  루프에 쓸 기록을 보존
        JSR    stage_type_run           ; BF9E bdc05b  stage_step 0: 처리기의 초기화 부분만 실행된다
loc_BFA1
        JSR    stage_type_run           ; BFA1 bdc05b  차례가 된 행이나 열을 그린다
        LDU    <tmp_ae                  ; BFA4 deae
        LDD    [<2,U]                   ; BFA6 ecd802  맵 A의 거리 + 8
        ADDD   #$0008                   ; BFA9 c30008
        STD    [<2,U]                   ; BFAC edd802
        LDD    [<4,U]                   ; BFAF ecd804  맵 B의 거리 + 8
        ADDD   #$0008                   ; BFB2 c30008
        STD    [<4,U]                   ; BFB5 edd804
        LDA    [<6,U]                   ; BFB8 a6d806  맵 A의 스크롤 레지스터 값, +8 또는 -8
        ADDA   <<$0A,U                  ; BFBB ab4a
        STA    [<6,U]                   ; BFBD a7d806
        LDA    [<8,U]                   ; BFC0 a6d808  맵 B의 값도
        ADDA   <<$0A,U                  ; BFC3 ab4a
        STA    [<8,U]                   ; BFC5 a7d808
        DEC    <turn_step               ; BFC8 0ada
        BNE    loc_BFA1                 ; BFCA 26d5
        RTS                             ; BFCC 39

* 스테이지 플레이 한 프레임: 스크롤과 맵, 난이도, 적 배치와 모든 적(CD01).
stage_frame
        BSR    stage_scroll             ; BFCD 8d06  스크롤한 뒤 새로 보이게 된 줄을 그린다
        JSR    difficulty_update        ; BFCF bdbe90  난이도의 타이머
        JMP    enemy_update             ; BFD2 7ecd01  스테이지의 적

* 스크롤 값을 원하는 값 -> 다음 값 -> 칩 레지스터 순서로 한 단계씩 옮겨, 맵이 보이기 한 프레임 전에 그려지게 하고,
* 움직인 양을 거리에 더한다. 스테이지 종류별 처리기로 이어진다.
stage_scroll
        JSR    color_events             ; BFD5 bdca71  정해진 거리에서 팔레트와 음악 변경
        JSR    color_anim_step          ; BFD8 bdca00  팔레트 애니메이션
        CLR    <scroll_dx               ; BFDB 0fb8  다른 것이 발견되지 않는 한 움직임 없음
        CLR    <scroll_dy               ; BFDD 0fb9
        CLR    bg_scroll_dx             ; BFDF 7f3b38
        CLR    bg_scroll_dy             ; BFE2 7f3b39
        LDA    <scroll_done             ; BFE5 96e6  스테이지 끝에 도달: 스크롤은 멈추고 처리기만 실행
        BNE    stage_type_run           ; BFE7 2672
        LDA    <k1_scroll_x             ; BFE9 96be  x: 지금까지 표시된 값
        STA    <scroll_x_prev           ; BFEB 97c2
        LDA    <scroll_x_next           ; BFED 96ba  지난 프레임에 그린 것을 이제 보인다
        STA    <k1_scroll_x             ; BFEF 97be
        LDA    <k1_scroll_y             ; BFF1 96c0  y도 같음
        STA    <scroll_y_prev           ; BFF3 97c4
        LDA    <scroll_y_next           ; BFF5 96bc  지난 프레임에 그린 y
        STA    <k1_scroll_y             ; BFF7 97c0
        LDA    <scroll_x_want           ; BFF9 96d0  원하는 위치의 정수 픽셀
        STA    <scroll_x_next           ; BFFB 97ba
        LDA    <scroll_y_want           ; BFFD 96d2
        STA    <scroll_y_next           ; BFFF 97bc
        LDB    <scroll_x_next           ; C001 d6ba  이번 프레임의 움직임 = 새 값 - 표시된 값
        SUBB   <k1_scroll_x             ; C003 d0be
        STB    <scroll_dx               ; C005 d7b8  부호 있는 x 움직임
        BPL    loc_C00A                 ; C007 2a01  거리는 어느 방향이든 늘어난다
        NEGB                            ; C009 50
loc_C00A
        SEX                             ; C00A 1d  여기서 B는 0-127 이므로 A = 0과 같다
        ADDD   <scroll_x_dist           ; C00B d3b4  거리는 모든 움직임을 센다
        STD    <scroll_x_dist           ; C00D ddb4
        LDB    <scroll_y_next           ; C00F d6bc  y도 같음
        SUBB   <k1_scroll_y             ; C011 d0c0
        STB    <scroll_dy               ; C013 d7b9
        BPL    loc_C018                 ; C015 2a01  이미 양수
        NEGB                            ; C017 50
loc_C018
        SEX                             ; C018 1d
        ADDD   <scroll_y_dist           ; C019 d3b0
        STD    <scroll_y_dist           ; C01B ddb0
        LDA    bg_scroll_x_next         ; C01D b63b3a  맵 B도 같은 순서(둘째 칩)
        STA    k2_scroll_x              ; C020 b73b3e
        LDA    bg_scroll_y_next         ; C023 b63b3c
        STA    k2_scroll_y              ; C026 b73b40
        LDA    bg_scroll_x_want         ; C029 b63b42  맵 B가 원하는 정수 픽셀
        STA    bg_scroll_x_next         ; C02C b73b3a
        LDA    bg_scroll_y_want         ; C02F b63b44
        STA    bg_scroll_y_next         ; C032 b73b3c
        LDB    bg_scroll_x_next         ; C035 f63b3a  맵 B의 x 움직임
        SUBB   k2_scroll_x              ; C038 f03b3e
        STB    bg_scroll_dx             ; C03B f73b38
        BPL    loc_C041                 ; C03E 2a01
        NEGB                            ; C040 50
loc_C041
        SEX                             ; C041 1d
        ADDD   bg_scroll_x_dist         ; C042 f33b32  맵 B의 x 거리
        STD    bg_scroll_x_dist         ; C045 fd3b32
        LDB    bg_scroll_y_next         ; C048 f63b3c  y로도 따라간다
        SUBB   k2_scroll_y              ; C04B f03b40
        STB    bg_scroll_dy             ; C04E f73b39
        BPL    loc_C054                 ; C051 2a01
        NEGB                            ; C053 50
loc_C054
        SEX                             ; C054 1d
        ADDD   bg_scroll_y_dist         ; C055 f33b30  맵 B의 y 거리
        STD    bg_scroll_y_dist         ; C058 fd3b30

* 스테이지 종류별 처리기를 부른다. 입력: 없음. 처리기는 B = stage_step 을 받으며 플래그는 아직 설정되지 않았다.
stage_type_run
        LDB    <stage_step              ; C05B d6c7
        LDA    <stage_type              ; C05D 96d4
        LSLA                            ; C05F 48  워드 인덱스
        LDU    #stage_run_table         ; C060 cef2b4
        JMP    [A,U]                    ; C063 6ed6  표 F2B4: 정지, x, x, y, y, 미로

* 스테이지 종류 0(스테이지 2와 5): 스크롤 없는 한 화면.
stage_run_still
        TSTB                            ; C065 5d
        BNE    loc_C076                 ; C066 260e  단계 1: 진행 중
        JSR    stage_color_anim         ; C068 bdcc78  스테이지의 팔레트 애니메이션
        INC    <stage_step              ; C06B 0cc7
        INC    still_stage_new          ; C06D 7c3b19  CD42 쪽에 적을 배치하라고 알린다
        JSR    still_draw_map_b         ; C070 bdc61b  맵 B를 칩 1로
        JMP    still_draw_map_a         ; C073 7ec628  맵 A를 블록 종류와 함께 칩 2로
loc_C076
        LDA    <stage_clear             ; C076 96d9  적이나 플레이어 코드가 설정
        BNE    loc_C07B                 ; C078 2601
        RTS                             ; C07A 39
loc_C07B
        LDA    #$05                     ; C07B 8605  단계 5: 다음 스테이지
        STA    <game_step               ; C07D 9705
        CLR    <sub_step                ; C07F 0f07  첫 하위 단계
        RTS                             ; C081 39

* 스테이지 종류 1(스테이지 3, x 스크롤 감소)과 2(스테이지 7, x 스크롤 증가).
stage_run_scroll_x
        TSTB                            ; C082 5d
        BNE    loc_C098                 ; C083 2613  단계 0: 초기화
        JSR    stage_color_anim         ; C085 bdcc78
        LDU    #stage_lengths           ; C088 cef240  스테이지마다 4바이트: 쓰이지 않는 워드, 길이
        LDB    <stage                   ; C08B d6c6
        LSLB                            ; C08D 58
        LSLB                            ; C08E 58
        LEAU   B,U                      ; C08F 33c5
        LDD    <<2,U                    ; C091 ec42  스테이지가 끝나는 거리
        STD    <stage_length            ; C093 ddce
        INC    <stage_step              ; C095 0cc7  단계 1: 스크롤 중
        RTS                             ; C097 39
loc_C098
        DECB                            ; C098 5a  단계 2: 끝에 도달
        BNE    stage_wait_clear         ; C099 266d
        LDD    <scroll_x_dist           ; C09B dcb4
        CMPD   <stage_length            ; C09D 1093ce
        BCC    stage_scroll_end         ; C0A0 2460  맵의 끝
        LDA    <scroll_dx               ; C0A2 96b8  움직임 없음, 새로 그릴 것 없음
        BEQ    loc_C0C4                 ; C0A4 271e
        STA    <script_event            ; C0A6 97a1  부호가 방향을 나타낸다
        LDD    <map_next_col            ; C0A8 dcb6  다음 열의 거리
        CMPD   <scroll_x_dist           ; C0AA 1093b4
        BHI    loc_C0C4                 ; C0AD 2215  아직 도달하지 않음
        ADDD   #$0008                   ; C0AF c30008  열의 폭은 8픽셀
        STD    <map_next_col            ; C0B2 ddb6
        LDD    <scroll_x_dist           ; C0B4 dcb4  D = 맵 위치
        JSR    map_a_find_strip         ; C0B6 bdc336  띠를 찾는다
        JSR    map_a_dest_col           ; C0B9 bdc51f  타일 RAM의 열을 찾는다
        JSR    map_draw_col_chip1       ; C0BC bdc392  그린다
        LDA    #$01                     ; C0BF 8601  BC40 의 검사용
        STA    spawn_row_new            ; C0C1 b7341f
loc_C0C4
        LDA    bg_scroll_dx             ; C0C4 b63b38  이제 둘째 칩의 맵 B
        BEQ    loc_C101                 ; C0C7 2738
        STA    <script_event            ; C0C9 97a1
        LDD    bg_next_col              ; C0CB fc3b36  차례가 된 맵 B의 열
        CMPD   bg_scroll_x_dist         ; C0CE 10b33b32
        BHI    loc_C101                 ; C0D2 222d  차례 아님
        ADDD   #$0008                   ; C0D4 c30008
        TST    <bg_repeats              ; C0D7 0ded  이 맵은 반복되는가?
        BEQ    loc_C0F2                 ; C0D9 2717
        CMPD   #$0308                   ; C0DB 10830308  32 픽셀짜리 띠 24 개 = $300
        BCS    loc_C0F2                 ; C0DF 2511
        SUBD   #$0300                   ; C0E1 830300  맵 B의 처음으로
        STD    bg_next_col              ; C0E4 fd3b36  띠 24 개만큼 뒤로
        LDD    bg_scroll_x_dist         ; C0E7 fc3b32
        SUBD   #$0300                   ; C0EA 830300  다음 열과 거리를 함께
        STD    bg_scroll_x_dist         ; C0ED fd3b32
        BRA    loc_C0F8                 ; C0F0 2006
loc_C0F2
        STD    bg_next_col              ; C0F2 fd3b36
        LDD    bg_scroll_x_dist         ; C0F5 fc3b32
loc_C0F8
        JSR    map_b_find_strip         ; C0F8 bdc329  맵 B의 띠, 뱅크 9
        JSR    map_b_dest_col           ; C0FB bdc53d  칩 2 타일 RAM의 열
        JSR    map_draw_col_chip2       ; C0FE bdc38d  이 층에는 블록 종류가 없다
loc_C101
        RTS                             ; C101 39

* 스크롤 구간의 끝: 자동 스크롤을 멈추고 위치를 고정, 단계 2.
stage_scroll_end
        CLR    <auto_scroll             ; C102 0fe5
        INC    <scroll_done             ; C104 0ce6  이제부터 stage_scroll 은 아무것도 하지 않는다
        INC    <stage_step              ; C106 0cc7

* 단계 2: 스테이지가 끝나기를 기다린다.
stage_wait_clear
        LDA    <stage_clear             ; C108 96d9
        BNE    loc_C10D                 ; C10A 2601
        RTS                             ; C10C 39
loc_C10D
        LDA    #$05                     ; C10D 8605  단계 5: 다음 스테이지
        STA    <game_step               ; C10F 9705
        CLR    <sub_step                ; C111 0f07
        RTS                             ; C113 39

* 쓰이지 않음: 호출한 쪽을 찾지 못함. 화면을 지우지 않고 다음 스테이지 번호로 간다.
stage_skip_unused
        INC    <stage                   ; C114 0cc6
        JSR    stage_init_vars          ; C116 bdbf10
        JMP    stage_enemy_list_init    ; C119 7e8874

* 스테이지 종류 3(스테이지 0과 6, y 스크롤 감소)과 4(스테이지 표에서 쓰이지 않음, y 스크롤 증가).
stage_run_scroll_y
        TSTB                            ; C11C 5d
        BNE    loc_C132                 ; C11D 2613  단계 0: 초기화
        JSR    stage_color_anim         ; C11F bdcc78
        LDU    #stage_lengths           ; C122 cef240  표 F240, 둘째 워드 = 길이
        LDB    <stage                   ; C125 d6c6
        LSLB                            ; C127 58
        LSLB                            ; C128 58
        LEAU   B,U                      ; C129 33c5
        LDD    <<2,U                    ; C12B ec42
        STD    <stage_length            ; C12D ddce
        INC    <stage_step              ; C12F 0cc7  단계 1: 스크롤 중
        RTS                             ; C131 39
loc_C132
        DECB                            ; C132 5a  단계 2는 x 종류와 코드를 함께 쓴다
        BNE    stage_wait_clear         ; C133 26d3
        LDD    <scroll_y_dist           ; C135 dcb0
        CMPD   <stage_length            ; C137 1093ce
        BCC    stage_scroll_end         ; C13A 24c6  맵의 끝
        LDA    <scroll_dy               ; C13C 96b9  움직임 없음
        BEQ    loc_C159                 ; C13E 2719
        STA    <script_event            ; C140 97a1  방향
        LDD    <map_next_row            ; C142 dcb2  다음 행
        CMPD   <scroll_y_dist           ; C144 1093b0
        BHI    loc_C159                 ; C147 2210  아직 도달하지 않음
        ADDD   #$0008                   ; C149 c30008  행의 높이는 8픽셀
        STD    <map_next_row            ; C14C ddb2
        LDD    <scroll_y_dist           ; C14E dcb0
        JSR    map_a_find_strip         ; C150 bdc336  맵 A의 띠
        JSR    map_a_dest_row           ; C153 bdc55d  타일 RAM의 행
        JSR    map_draw_row             ; C156 bdc465  타일과 블록 종류를 그린다
loc_C159
        LDA    bg_scroll_dy             ; C159 b63b39  이제 맵 B
        BEQ    loc_C196                 ; C15C 2738
        STA    <script_event            ; C15E 97a1
        LDD    bg_next_row              ; C160 fc3b34  차례가 된 맵 B의 행
        CMPD   bg_scroll_y_dist         ; C163 10b33b30
        BHI    loc_C196                 ; C167 222d  차례 아님
        ADDD   #$0008                   ; C169 c30008
        TST    <bg_repeats              ; C16C 0ded
        BEQ    loc_C187                 ; C16E 2717
        CMPD   #$0308                   ; C170 10830308  $300 픽셀마다 반복
        BCS    loc_C187                 ; C174 2511
        SUBD   #$0300                   ; C176 830300
        STD    bg_next_row              ; C179 fd3b34
        LDD    bg_scroll_y_dist         ; C17C fc3b30  거리도 같은 양만큼 뒤로
        SUBD   #$0300                   ; C17F 830300
        STD    bg_scroll_y_dist         ; C182 fd3b30
        BRA    loc_C18D                 ; C185 2006
loc_C187
        STD    bg_next_row              ; C187 fd3b34  되돌림 없음: 다음 행을 저장
        LDD    bg_scroll_y_dist         ; C18A fc3b30
loc_C18D
        JSR    map_b_find_strip         ; C18D bdc329
        JSR    map_b_dest_row           ; C190 bdc580  칩 2 타일 RAM의 행
        JSR    map_draw_row             ; C193 bdc465  맵 B의 종류는 6800-6BFF, 즉 ROM으로 가게 된다: 효과 없음
loc_C196
        RTS                             ; C196 39

* 스테이지 종류 5(스테이지 1과 4): 뒤에서 본 방들이 11 x 16 칸의 미로로 이어진다. 이 종류에서는
* scroll_x_dist 와 scroll_y_dist 의 상위 바이트가 칸의 열(0-10)과 행(0-15)을 담는다.
stage_run_maze
        CLR    maze_room_new            ; C197 7f3b17  한 프레임짜리 펄스
        LDU    #maze_step_table         ; C19A cef2c0
        LDA    <stage_step              ; C19D 96c7  표 F2C0: 초기화, 첫 방, 플레이, 끝
        LSLA                            ; C19F 48
        JMP    [A,U]                    ; C1A0 6ed6

* 단계 0: 시작 칸, 시작 방향, 벽 그림.
maze_step_init
        JSR    stage_color_anim         ; C1A2 bdcc78
        CLRB                            ; C1A5 5f
        STB    <maze_byte_e2            ; C1A6 d7e2
        STB    <maze_walk               ; C1A8 d7e0  방을 바꾸라는 요청 없음
        JSR    scroll_distance_reset    ; C1AA bdc274  스크롤 0
        LDU    #maze_start_cells        ; C1AD cef2d4  변형별 시작 칸: 행, 열
        LDA    <stage_variant           ; C1B0 96e4
        LSLA                            ; C1B2 48
        LDD    A,U                      ; C1B3 ecc6
        STA    <scroll_y_dist           ; C1B5 97b0  행(상위 바이트만)
        STB    <scroll_x_dist           ; C1B7 d7b4  열
        LDU    #maze_start_dirs         ; C1B9 cef2da  시작 방향, 두 변형 모두 0 또는 2
        LDA    <stage_variant           ; C1BC 96e4
        LDA    A,U                      ; C1BE a6c6
        STA    <maze_dir                ; C1C0 97e1
        JSR    maze_draw_walls          ; C1C2 bdc5f9  방의 벽은 칩 1에
        INC    <stage_step              ; C1C5 0cc7
        RTS                             ; C1C7 39

* 단계 1: 시작 칸의 주소, 첫 방, 미로 평면도와 시계.
maze_step_first
        CLRA                            ; C1C8 4f  A = 0, B = 행
        LDB    <scroll_y_dist           ; C1C9 d6b0
        STD    <tmpa4                   ; C1CB dda4
        LDB    <scroll_x_dist           ; C1CD d6b4
        LDA    #$10                     ; C1CF 8610  열마다 16 행
        MUL                             ; C1D1 3d
        ADDD   <tmpa4                   ; C1D2 d3a4  칸 번호 = 열 * 16 + 행
        LDU    <map_a_ptr               ; C1D4 dede
        LSLB                            ; C1D6 58  칸마다 4바이트
        ROLA                            ; C1D7 49
        LSLB                            ; C1D8 58
        ROLA                            ; C1D9 49
        LEAU   D,U                      ; C1DA 33cb
        STU    <map_a_ptr               ; C1DC dfde  이제부터 현재 칸
        STA    <saved_a                 ; C1DE 97e7
        LDA    <map_a_bank              ; C1E0 96cd
        STA    IO_BANKSWITCH            ; C1E2 b77000
        LDA    <saved_a                 ; C1E5 96e7
        LDB    <maze_dir                ; C1E7 d6e1  이 방향으로 보이는 모습
        LDB    B,U                      ; C1E9 e6c5  방 그림, b7 = 핵이 있는 방
        JSR    maze_draw_room           ; C1EB bdc2a3
        JSR    base_map_draw            ; C1EE bdcb33  미로 평면도는 칩 2에
        JSR    base_timer_start         ; C1F1 bdcbb1  제한 시간 표시
        INC    <stage_step              ; C1F4 0cc7
        RTS                             ; C1F6 39

* 입력: A = 방향 0-3. 출력: 캐리 설정 = 현재 칸에서 그 방향으로 길이 없음(방 번호가 3 미만).
maze_dir_blocked
        STA    <saved_a                 ; C1F7 97e7
        LDA    <map_a_bank              ; C1F9 96cd
        STA    IO_BANKSWITCH            ; C1FB b77000
        LDA    <saved_a                 ; C1FE 96e7
        LDU    <map_a_ptr               ; C200 dede  현재 칸
        LDB    A,U                      ; C202 e6c6
        CMPB   #$03                     ; C204 c103  0 = 방 없음, 1 = 출구가 오른쪽인 모퉁이, 2 = 출구가 왼쪽인 모퉁이
        RTS                             ; C206 39

* 단계 2: 시계와 보스 애니메이션. 플레이어들이 방을 나가면 다음 칸으로 가서 그것을 보인다.
maze_step_play
        JSR    base_timer_tick          ; C207 bdcc13  시계
        JSR    core_update              ; C20A bdc8c1  핵이 있는 방의 전기 울타리
        LDA    boss_dead                ; C20D b63b2d  보스 파괴: 미로의 끝
        BNE    loc_C25B                 ; C210 2649
        LDA    <maze_walk               ; C212 96e0  b6:6129 와 9CA8 이 설정
        BNE    loc_C217                 ; C214 2601
        RTS                             ; C216 39
loc_C217
        CLR    <maze_walk               ; C217 0fe0
        INC    maze_room_new            ; C219 7c3b17  이전 방의 적은 제거된다(D785)
        STA    <saved_a                 ; C21C 97e7
        LDA    <map_a_bank              ; C21E 96cd  칸 배열의 뱅크
        STA    IO_BANKSWITCH            ; C220 b77000
        LDA    <saved_a                 ; C223 96e7
        LDU    <map_a_ptr               ; C225 dede
        LDA    <maze_dir                ; C227 96e1
        LDB    A,U                      ; C229 e6c6  떠나는 방
        CMPB   #$04                     ; C22B c104  값 4는 어느 미로에도 없어 여기서 스테이지가 끝나는 일은 없다: 실행되지 않는 분기, analysis/bugs/maps.md
        BEQ    loc_C25B                 ; C22D 272c

* 입력: A = 방향, U = 현재 칸. 칸, 평면도 위치, 방 그림을 바꾼다. 방향은 이동 전에 이미 바뀌어 있으므로 모퉁이에서 그림 0C / 0D (출구 쪽을 본 모습)는 절대 표시되지 않는다.
maze_go_forward
        LDY    #maze_row_col_steps      ; C22F 108ef2cc
        LSLA                            ; C233 48
        LDD    A,Y                      ; C234 eca6  행(A)과 열(B)의 이동량
        ADDA   <scroll_y_dist           ; C236 9bb0
        STA    <scroll_y_dist           ; C238 97b0
        ADDB   <scroll_x_dist           ; C23A dbb4
        STB    <scroll_x_dist           ; C23C d7b4
        LDY    #maze_cell_steps         ; C23E 108ef2c8  칸 배열에서 -64, +64, +4, -4 바이트
        LDA    <maze_dir                ; C242 96e1
        LDB    A,Y                      ; C244 e6a6
        LEAU   B,U                      ; C246 33c5  B는 부호 있음
        STU    <map_a_ptr               ; C248 dfde
        STA    <saved_a                 ; C24A 97e7
        LDA    <map_a_bank              ; C24C 96cd  칸 배열의 뱅크, A는 saved_a 에 보존
        STA    IO_BANKSWITCH            ; C24E b77000
        LDA    <saved_a                 ; C251 96e7
        LDB    A,U                      ; C253 e6c6  새 칸에서 같은 방향으로 보이는 것
        JSR    maze_draw_room           ; C255 bdc2a3
        JMP    base_map_marker_place    ; C258 7ecb82  평면도의 표지를 옮긴다
loc_C25B
        INC    <stage_step              ; C25B 0cc7  단계 3
        RTS                             ; C25D 39

* 단계 3: 보스 파괴. 플레이어들이 방 4개를 더 걸어간다(9CA8). 평면도의 표지만 움직이고 그림은 그대로다(C2A3). 그다음 stage_clear 를 기다린다.
maze_step_end
        LDA    <stage_clear             ; C25E 96d9
        BNE    loc_C26D                 ; C260 260b
        LDA    <maze_walk               ; C262 96e0
        BEQ    loc_C26C                 ; C264 2706
        CLR    <maze_walk               ; C266 0fe0
        LDA    <maze_dir                ; C268 96e1  여기서는 벽 검사 없음
        BSR    maze_go_forward          ; C26A 8dc3
loc_C26C
        RTS                             ; C26C 39
loc_C26D
        LDA    #$05                     ; C26D 8605  단계 5: 다음 스테이지
        STA    <game_step               ; C26F 9705
        CLR    <sub_step                ; C271 0f07
        RTS                             ; C273 39

* 두 칩의 모든 스크롤 위치와 움직임을 0으로.
scroll_distance_reset
        CLRA                            ; C274 4f
        CLRB                            ; C275 5f
        STD    <scroll_x_want           ; C276 ddd0  칩 1, x: 원하는 값, 다음, 표시된 값, 이전
        STD    <scroll_x_next           ; C278 ddba
        STD    <k1_scroll_x             ; C27A ddbe
        STD    <scroll_x_prev           ; C27C ddc2
        STD    <scroll_y_want           ; C27E ddd2  칩 1, y
        STD    <scroll_y_next           ; C280 ddbc
        STD    <k1_scroll_y             ; C282 ddc0
        STD    <scroll_y_prev           ; C284 ddc4
        STA    <scroll_dx               ; C286 97b8
        STA    <scroll_dy               ; C288 97b9
        STD    bg_scroll_x_want         ; C28A fd3b42  칩 2, x
        STD    bg_scroll_x_next         ; C28D fd3b3a
        STD    k2_scroll_x              ; C290 fd3b3e
        STD    bg_scroll_y_want         ; C293 fd3b44  칩 2, y
        STD    bg_scroll_y_next         ; C296 fd3b3c
        STD    k2_scroll_y              ; C299 fd3b40
        STA    bg_scroll_dx             ; C29C b73b38
        STA    bg_scroll_dy             ; C29F b73b39
        RTS                             ; C2A2 39

* 입력: B = 방 그림 b0-5, b7 = 핵이 있는 방(마지막 방만이 아님). 방의 20 x 24 타일을 칩 2의 행 4, 열 10 위치에 그린다.
* 방 = b9:6280 의 24 바이트, 각각 줄 번호. 줄 = b7:6000 의 타일 코드 20 개와 b7:72D4 의 색 바이트 하나.
* 두 미로에서 b7이 켜진 칸 9개는 각 모퉁이 다음의 첫 방이다. 배치의 종류는 모두 10 이고 마지막 방(8B)만 11 이다. 두 미로의 경로: docs/mazes.md
maze_draw_room
        LDA    boss_dead                ; C2A3 b63b2d  보스 파괴: 그림 유지
        BEQ    loc_C2A9                 ; C2A6 2701
        RTS                             ; C2A8 39
loc_C2A9
        STB    <tmpa4                   ; C2A9 d7a4
        ANDB   #$3F                     ; C2AB c43f
        STB    maze_view                ; C2AD f73b1a  적 코드가 방 번호를 요구한다
        LDY    #maze_rooms              ; C2B0 108e6280  방 표, 방 35 개
        LDA    #$18                     ; C2B4 8618  24줄
        STA    <tmpa3                   ; C2B6 97a3
        MUL                             ; C2B8 3d
        LEAY   D,Y                      ; C2B9 31ab
        LDX    #K2_TILE_A+$8A           ; C2BB 8e448a  행 4, 열 10
loc_C2BE
        STX    <tmpa8                   ; C2BE 9fa8  줄의 시작
        STA    <saved_a                 ; C2C0 97e7
        LDA    #$09                     ; C2C2 8609  방 표는 뱅크 9에 있다
        STA    IO_BANKSWITCH            ; C2C4 b77000
        LDA    <saved_a                 ; C2C7 96e7
        LDB    ,Y+                      ; C2C9 e6a0  줄 번호
        STA    <saved_a                 ; C2CB 97e7
        LDA    #$07                     ; C2CD 8607  줄 데이터는 뱅크 7에 있다
        STA    IO_BANKSWITCH            ; C2CF b77000
        LDA    <saved_a                 ; C2D2 96e7
        LDU    #room_line_colours       ; C2D4 ce72d4  각 줄의 색 바이트
        CLRA                            ; C2D7 4f
        LDA    D,U                      ; C2D8 a6cb
        STA    <tmpa0                   ; C2DA 97a0
        LDA    #$14                     ; C2DC 8614  타일 20개
        STA    <tmpa2                   ; C2DE 97a2
        LDU    #room_lines              ; C2E0 ce6000
        MUL                             ; C2E3 3d  줄 번호 * 20
        LEAU   D,U                      ; C2E4 33cb
        LDB    <tmpa0                   ; C2E6 d6a0  B = 색
        STA    <saved_a                 ; C2E8 97e7
        LDA    #$07                     ; C2EA 8607
        STA    IO_BANKSWITCH            ; C2EC b77000
        LDA    <saved_a                 ; C2EF 96e7
loc_C2F1
        STB    >-$400,X                 ; C2F1 e789fc00  색 RAM은 타일 RAM보다 $400 아래
        LDA    ,U+                      ; C2F5 a6c0
        STA    ,X+                      ; C2F7 a780
        DEC    <tmpa2                   ; C2F9 0aa2
        BNE    loc_C2F1                 ; C2FB 26f4
        LDX    <tmpa8                   ; C2FD 9ea8
        LEAX   <$20,X                   ; C2FF 308820  다음 타일 줄
        DEC    <tmpa3                   ; C302 0aa3
        BNE    loc_C2BE                 ; C304 26b8
        LDB    <tmpa4                   ; C306 d6a4  b7: 핵이 있는 방
        BMI    loc_C31D                 ; C308 2b13
        CLR    group1_part0             ; C30A 7f1920  아님: 전기 울타리의 스프라이트 여섯 개를 없앤다
        CLR    group1_part1             ; C30D 7f1938
        CLR    group1_part2             ; C310 7f1950
        CLR    group2_part0             ; C313 7f1968
        CLR    group2_part1             ; C316 7f1980
        CLR    group2_part2             ; C319 7f1998
        RTS                             ; C31C 39
loc_C31D
        INC    <fight_lock              ; C31D 0ce3  핵이 있는 방: 핵이 파괴될 때까지 앞길이 없다(97AC)
        INC    core_active              ; C31F 7c3b20  전기 울타리를 켠다
        INC    maze_boss_new            ; C322 7c3b18  CDEC 에 적을 배치하라고 알린다
        CLR    core_state               ; C325 7f3b21
        RTS                             ; C328 39
