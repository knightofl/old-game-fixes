* data_stage - 시작 주소 $F0F9
* 스테이지 설정 표: 유형, 길이, 맵, 음악.

* ===== 고정 ROM F0F9-FFFF 의 표들. 아래에서 쓰는 용어: =====
* x = 기록의 워드 -$0D (모니터 가로, 0 = 오른쪽 끝, 왼쪽으로 커짐); y = +3 b0과 -$0A (모니터 세로, 아래로 커짐).
* 속도는 프레임당 8.8 픽셀 형식. 방향 0-15: 0 위, 4 오른쪽, 8 아래, 12 왼쪽. 스테이지 번호는 인덱스 0-7, 적 유형은 16진수.
* 적 탄의 소리, 종류 0, 1, 4, 5(표 eshoot_sound_ptrs)
eshoot_sound_09
        LDB    #$09                     ; F0F9 c609  소리 번호 $09
        JMP    sound_request            ; F0FB 7e89a3

* 종류 2, 3도 같은 식; 유형 27, 28 의 연발도 호출(E01E)
eshoot_sound_0c
        LDB    #$0C                     ; F0FE c60c  소리 번호 $0C
        JMP    sound_request            ; F100 7e89a3

* 쓰이지 않음, 모두 FF
fixed_free_1
        FILL   $FF,253                  ; F103

* diff_level 이 1 오를 때까지의 프레임 수. 인덱스: 난이도 DIP 설정 0-3 (3000, 2700, 2400, 2100)
diff_step_times
        FDB    $0BB8,$0A8C,$0960,$0834  ; F200

* diff_floor 가 1 오를 때까지의 프레임 수. 인덱스: 난이도 DIP 설정 0-3 (6000, 5400, 4800, 4200)
diff_floor_times
        FDB    $1770,$1518,$12C0,$1068  ; F208

* 쓰이지 않음: 읽는 곳을 찾지 못함. BCD로 된 수 0-15
bcd_0_to_15
        FCB    $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$11,$12,$13,$14,$15,$16 ; F210

* 인덱스: 스테이지 0-7. 스테이지 유형: 0 정지 화면, 1 x 스크롤 감소, 2 x 스크롤 증가, 3 y 스크롤 감소, 4 y 스크롤 증가, 5 미로
stage_type_by_stage
        FCB    $03,$05,$00,$01,$05,$00,$03,$02 ; F220

* 인덱스: 스테이지 0-7. 1 = 맵 B가 768 픽셀마다 반복
stage_bg_repeats
        FCB    $01,$00,$00,$01,$00,$00,$00,$00 ; F228

* 인덱스: 스테이지 0-7. 맵 A의 뱅크(stage_map_a_ptrs)
stage_map_a_banks
        FCB    $05,$09,$05,$05,$09,$05,$05,$05 ; F230

* 인덱스: 스테이지 0-7. stage_variant: 0 또는 1 = 같은 종류의 첫째 또는 둘째 스테이지
stage_variants
        FCB    $00,$00,$00,$00,$01,$01,$01,$00 ; F238

* 인덱스: 스테이지 0-7. 워드 0: 늘 0, 읽는 곳 없음. 워드 1: 스테이지가 끝나는 스크롤 거리(픽셀, 0 = 스크롤하지 않는 스테이지)
stage_lengths
        FDB    $0000,$0654              ; F240  스테이지 0
        FDB    $0000,$0000              ; F244  스테이지 1
        FDB    $0000,$0000              ; F248  스테이지 2
        FDB    $0000,$04EE              ; F24C  스테이지 3
        FDB    $0000,$0000              ; F250  스테이지 4
        FDB    $0000,$0000              ; F254  스테이지 5
        FDB    $0000,$17DE              ; F258  스테이지 6
        FDB    $0000,$05FF              ; F25C  스테이지 7

* 인덱스: 스테이지 0-7. 맵 A(바닥, 벽), 뱅크는 stage_map_a_banks 에서: 띠 번호, 블록 번호(스테이지 2, 5) 또는 미로 칸(스테이지 1, 4)
stage_map_a_ptrs
        FDB    map_a_stage0             ; F260  스테이지 0, 뱅크 5
        FDB    maze_stage1              ; F262  스테이지 1, 뱅크 9
        FDB    map_a_stage2             ; F264  스테이지 2, 뱅크 5
        FDB    map_a_stage3             ; F266  스테이지 3, 뱅크 5
        FDB    maze_stage4              ; F268  스테이지 4, 뱅크 9
        FDB    map_a_stage5             ; F26A  스테이지 5, 뱅크 5
        FDB    map_a_stage6             ; F26C  스테이지 6, 뱅크 5
        FDB    map_a_stage7             ; F26E  스테이지 7, 뱅크 5

* 인덱스: 스테이지 0-7. 맵 B(배경 레이어): 정지 스테이지 2, 5는 뱅크 5, 나머지는 뱅크 9. 미로 스테이지 1, 4는 쓰지 않음
stage_map_b_ptrs
        FDB    map_b_stage0             ; F270  스테이지 0, 뱅크 9
        FDB    map_b_stage0             ; F272  스테이지 1, 뱅크 9
        FDB    map_b_stage2             ; F274  스테이지 2, 뱅크 5
        FDB    map_b_stage3             ; F276  스테이지 3, 뱅크 9
        FDB    map_b_stage0             ; F278  스테이지 4, 뱅크 9
        FDB    map_b_stage5             ; F27A  스테이지 5, 뱅크 5
        FDB    map_b_stage6             ; F27C  스테이지 6, 뱅크 9
        FDB    map_b_stage7             ; F27E  스테이지 7, 뱅크 9

* stage_draw_first 의 기록들. 인덱스: 스테이지 유형 - 1(유형 1-4)
first_draw_ptrs
        FDB    first_draw_x_down        ; F280  스테이지 종류 1
        FDB    first_draw_x_up          ; F282  스테이지 종류 2
        FDB    first_draw_y_down        ; F284  스테이지 종류 3
        FDB    first_draw_y_up          ; F286  스테이지 종류 4

* 스테이지 유형 1: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_x_down
        FCB    $FF,$00                  ; F288
        FDB    scroll_x_dist            ; F28A
        FDB    bg_scroll_x_dist         ; F28C
        FDB    scroll_x_next            ; F28E
        FDB    bg_scroll_x_next         ; F290
        FCB    $F8                      ; F292

* 스테이지 유형 2: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_x_up
        FCB    $01,$00                  ; F293
        FDB    scroll_x_dist            ; F295
        FDB    bg_scroll_x_dist         ; F297
        FDB    scroll_x_next            ; F299
        FDB    bg_scroll_x_next         ; F29B
        FCB    $08                      ; F29D

* 스테이지 유형 3: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_y_down
        FCB    $00,$FF                  ; F29E
        FDB    scroll_y_dist            ; F2A0
        FDB    bg_scroll_y_dist         ; F2A2
        FDB    scroll_y_next            ; F2A4
        FDB    bg_scroll_y_next         ; F2A6
        FCB    $F8                      ; F2A8

* 스테이지 유형 4: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_y_up
        FCB    $00,$01                  ; F2A9
        FDB    scroll_y_dist            ; F2AB
        FDB    bg_scroll_y_dist         ; F2AD
        FDB    scroll_y_next            ; F2AF
        FDB    bg_scroll_y_next         ; F2B1
        FCB    $08                      ; F2B3

* 스테이지 처리기. 인덱스: 스테이지 유형
stage_run_table
        FDB    stage_run_still          ; F2B4  유형 0
        FDB    stage_run_scroll_x       ; F2B6  유형 1
        FDB    stage_run_scroll_x       ; F2B8  유형 2
        FDB    stage_run_scroll_y       ; F2BA  유형 3
        FDB    stage_run_scroll_y       ; F2BC  유형 4
        FDB    stage_run_maze           ; F2BE  유형 5

* 미로 스테이지. 인덱스: stage_step
maze_step_table
        FDB    maze_step_init           ; F2C0  단계 0
        FDB    maze_step_first          ; F2C2  단계 1
        FDB    maze_step_play           ; F2C4  단계 2
        FDB    maze_step_end            ; F2C6  단계 3

* 한 방 앞으로 갈 때 칸 배열의 부호 있는 주소 증분. 인덱스: 방향(0 열-1, 1 열+1, 2 행+1, 3 행-1)
maze_cell_steps
        FCB    $C0,$40,$04,$FC          ; F2C8

* 행과 열의 부호 있는 증분. 인덱스: 방향
maze_row_col_steps
        FCB    $00,$FF                  ; F2CC  방향 0
        FCB    $00,$01                  ; F2CE  방향 1
        FCB    $01,$00                  ; F2D0  방향 2
        FCB    $FF,$00                  ; F2D2  방향 3

* 첫 방의 행과 열. 인덱스: stage_variant; 셋째 항목은 쓰이지 않음
maze_start_cells
        FCB    $00,$0A                  ; F2D4
        FCB    $00,$0A                  ; F2D6
        FCB    $00,$0A                  ; F2D8

* 첫 방향. 인덱스: stage_variant; 셋째 항목은 쓰이지 않음
maze_start_dirs
        FCB    $00,$02,$00              ; F2DA

* 한 점 아래의 맵 칸과 그 유형을 찾는 루틴들(map_type_at). 인덱스: 스테이지 유형
map_cell_table
        FDB    map_cell_still           ; F2DD  유형 0
        FDB    map_cell_scroll_x        ; F2DF  유형 1
        FDB    map_cell_scroll_x        ; F2E1  유형 2
        FDB    map_cell_scroll_y        ; F2E3  유형 3
        FDB    map_cell_scroll_y        ; F2E5  유형 4
        FDB    map_cell_none            ; F2E7  유형 5

* 기지의 핵 방에 있는 전기 울타리(core_update). 인덱스: core_state
core_state_table
        FDB    core_state_start         ; F2E9  상태 0
        FDB    core_state_run           ; F2EB  상태 1
        FDB    core_state_stop          ; F2ED  상태 2
        FDB    core_state_end           ; F2EF  상태 3

* 팔레트 블록 4개(색 32 개씩)의 팔레트 RAM. 인덱스: 제어 레지스터 6 사본의 비트 4-5
color_anim_palettes
        FDB    PALETTE                  ; F2F1
        FDB    PALETTE+$40              ; F2F3
        FDB    PALETTE+$80              ; F2F5
        FDB    PALETTE+$C0              ; F2F7

* 제어 레지스터 6 사본의 RAM 주소. 인덱스: 칩
ctrl6_shadow_ptrs
        FDB    shadow_k1_ctrl6          ; F2F9  칩 1
        FDB    shadow_k2_ctrl6          ; F2FB  칩 2

* 스크롤 거리에 따른 팔레트 변경. 인덱스: 스테이지
color_event_table
        FDB    color_events_none        ; F2FD  스테이지 0
        FDB    color_events_none        ; F2FF  스테이지 1
        FDB    color_events_none        ; F301  스테이지 2
        FDB    color_events_stage3      ; F303  스테이지 3
        FDB    color_events_none        ; F305  스테이지 4
        FDB    color_events_none        ; F307  스테이지 5
        FDB    color_events_stage6      ; F309  스테이지 6
        FDB    color_events_none        ; F30B  스테이지 7

* 미로 평면도의 모서리(픽셀): x(칩 y), y(칩 x). 인덱스: stage_variant; 셋째 항목은 쓰이지 않음
base_map_corners
        FCB    $62,$14                  ; F30D
        FCB    $62,$14                  ; F30F
        FCB    $54,$1A                  ; F311

* 적 유형 0F 의 상태 처리기. 인덱스: 상태(-$0E)
map_marker_states
        FDB    map_marker_init          ; F313  상태 0
        FDB    map_marker_run           ; F315  상태 1

* 카운트다운의 시작 값: 분, 십초 자리, 초. 인덱스: stage_variant
base_timer_start_times
        FCB    $01,$01,$00              ; F317  스테이지 1: 1:10
        FCB    $01,$05,$00              ; F31A  스테이지 4: 1:50

* 숫자의 x: 분, 십초 자리, 초
base_timer_digit_x
        FCB    $38,$28,$20              ; F31D

* base_timer_text 의 글: "@" = 빈칸, $3F 로 끝남
text_time_up
        FCC    /@TIME@UP@?/             ; F320

* 빈칸 아홉 개, 같은 형식
text_time_up_erase
        FCC    /@@@@@@@@@?/             ; F32A

* 팔레트 애니메이션의 시작. 인덱스: 스테이지
stage_color_table
        FDB    stage0_color_anim        ; F334  스테이지 0
        FDB    base_color_anim          ; F336  스테이지 1
        FDB    stage2_color_anim        ; F338  스테이지 2
        FDB    stage3_color_anim        ; F33A  스테이지 3
        FDB    base_color_anim          ; F33C  스테이지 4
        FDB    stage5_color_anim        ; F33E  스테이지 5
        FDB    stage6_color_anim        ; F340  스테이지 6
        FDB    stage6_color_anim        ; F342  스테이지 7

* 마지막 보스 뒤의 진행. 인덱스: ending_step
finale_table
        FDB    finale_off               ; F344  단계 0
        FDB    finale_redraw            ; F346  단계 1
        FDB    finale_scroll            ; F348  단계 2
        FDB    finale_wait              ; F34A  단계 3

* enemy_list_ptrs 의 적 배치. 인덱스: 스테이지 유형
enemy_place_table
        FDB    place_screen             ; F34C  유형 0
        FDB    place_scroll_x           ; F34E  유형 1
        FDB    place_none               ; F350  유형 2
        FDB    place_scroll_y           ; F352  유형 3
        FDB    place_none               ; F354  유형 4
        FDB    place_room               ; F356  유형 5

* 적 하나가 쓰는 기록 자리 수. 인덱스: 배치 0-6 (enemy_layouts)
layout_slots
        FCB    $02,$02,$04,$09,$02,$06,$02 ; F358
