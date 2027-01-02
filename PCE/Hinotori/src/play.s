; 플레이 커널: 화면, 입력, 구역 적재, 그리기. 게임 로직은 z80code.s(원본에서 변환)가 맡는다.
; TEST를 정의하면 Mesen 스크립트가 루틴을 하나씩 부르는 시험 ROM이 된다.
.setcpu "huc6280"
.include "zregs.inc"
.include "data.inc"
.global z_player_update, z_weapon_update, z_collision_all
.global z_enemy_shot_apply_shapes, z_enemy_shot_sprites_to_sat, z_enemyA_apply_shapes, z_enemyA_sprites_to_sat
.global z_rank_update, z_spawn_update, z_boss_update, z_enemyA_update_all, z_enemy_shot_update_all
.global z_enemyB_update_all, z_enemyB_draw_all, z_item_update_all, z_column_wrap_check
.global z_player_shots_update_motion, z_player_shots_release_and_draw, z_enemyA_update_slots
.global z_play_latch_destroy_freeze_requests, z_area_info_lookup, z_area_info_store, z_autospawn_timers_reset
.global z_reset_d413_d439, z_clear_item_timers, z_clear_sat_buffer, z_set_default_scroll_speed
.global z_player_init_at_current_pos, z_player_init_from_restart_point, z_area_objects_reset, z_stage_spawn_init, z_reset_spawn_indices

; 원본 변수의 새 자리 (tools/phase2_cfg.py의 rammap)
in_pressed = $2306      ; C106h
in_held    = $2307      ; C107h
play_act   = $2363      ; C163h
stage_chg  = $2372      ; C172h
freeze     = $2384      ; C204h
scroll_pos = $2402      ; C302h
ring_wr    = $240C      ; C30Ch
row_step   = $2480      ; C380h
low3_prev  = $2481      ; C381h
scroll_spd = $2482      ; C382h
scroll_fin = $2484      ; C384h
vscroll    = $2485      ; C385h
scroll_del = $2488      ; C388h
new_row    = $2489      ; C389h
freeze_req = $24B9      ; C581h
brk_tiles  = $2540      ; C440h
g_area     = $2580      ; C480h
g_stage    = $2581          ; C481h: 스테이지 1~6
g_group    = $2582          ; C482h: 그룹 (일반 구역은 스테이지 - 1, 보스 구역은 6 이상)
AREA_MAPS  = $2674      ; C874h
STAGE_MAPS = $2678          ; C878h: 스테이지 지도의 남은 횟수
WARPS      = $2684          ; C884h: 순간이동의 남은 횟수
rst_flag   = $2585      ; C485h
rst_area   = $2586          ; C486h: 다시 시작할 구역
rst_pos    = $2587          ; C487h: 스크롤 위치 (워드)
rst_y      = $2589          ; C489h
rst_x      = $258A          ; C48Ah
rst_h      = $258B          ; C48Bh: 높이
play_cnt   = $25B0      ; C4B0h
mask_timer = $25BE      ; C4BEh
start_tmr  = $25D0      ; C4D0h
init_state = $25D8      ; C4D8h
invinc     = $25E2      ; C4E2h
pl_state   = $2600      ; C800h
g_weapon   = $2640      ; C840h
pl_frame   = $261C      ; C81Ch
stop_tmr   = $2680      ; C880h
attr       = $2700      ; C900h
type_base  = $29B0      ; CF00h
ring       = $3000      ; E000h
sat        = $3E00      ; E600h
sat_col    = $3E80          ; E680h: 스프라이트마다 색 1바이트 (bit6 = 바로 앞 장과 겹쳐 쓰는 장)
sat_msk    = $3EA0      ; 가릴 줄 수 (bit7 = 위쪽부터)

; 배경에 겹쳐 그린 그림 목록. 원본이 비트맵에 직접 그리던 것을 스프라이트로 내보낸다.
NDEC   = 20
dc_cel = $2388
dc_x   = dc_cel+NDEC
dc_y   = dc_x+NDEC      ; VRAM 줄 (세로 스크롤이 더해진 값)
dc_w   = dc_y+NDEC
dc_h   = dc_w+NDEC
; 바꿀 배경 칸 {주소 하위, 상위, 타일} x 12
NTQ    = 12
tq     = $2BB0

BAT_TILE = $100         ; 타일 VRAM $1000
V_EXTRA  = $3000        ; 부서진 지형 타일 4개
V_MONO   = $2000            ; 한 장짜리 스프라이트 그림 64개
V_PAIR   = $4000            ; 두 장을 겹친 2색 그림 64개
V_FRAME  = $5000            ; 플레이어의 몸
V_CELL   = $6000            ; 배경에서 떼어 쓰는 그림 칸 96개
V_SCR    = $7800        ; 일부만 보이는 스프라이트: 16칸씩 두 벌을 번갈아 쓴다
V_SATB   = $0800            ; 스프라이트 속성표
V_ESPR   = $6000        ; 엔딩의 스프라이트 그림
SYS      = 7                ; $C000 창에 평소 놓이는 물리 뱅크
START_AREA = 1              ; 새 게임의 첫 구역
START_POS  = $1F            ; 새 게임의 스크롤 위치

.segment "ZEROPAGE"
zFrame: .res 1              ; 수직 귀선마다 1 증가
zReady: .res 1              ; 1 = 이 틱의 그림이 준비됨 (귀선에서 올리고 0으로)
zRow:   .res 1          ; 올릴 행 + 1, 0 = 없음
zPad:   .res 1          ; 2버튼 패드 값 (1 = 눌림): 상 우 하 좌 I II SELECT RUN
zPad6:  .res 1          ; III IV V VI = bit0~3
zPtr:   .res 2              ; 읽는 쪽 포인터
zDst:   .res 2              ; 쓰는 쪽 포인터
zT:     .res 1              ; 임시
zN:     .res 1              ; 임시
zFar:   .res 2              ; 먼 호출의 목적지 주소
zBy:    .res 1          ; 다음 귀선에 쓸 세로 스크롤
zByP:   .res 1              ; 지금 VDC에 들어 있는 세로 스크롤
zNd:    .res 1          ; 그림 목록의 개수
zNt:    .res 1          ; 바꿀 칸 수 x 3
zV:     .res 6          ; 복사 인자: 원본 x y, 대상 x y, 폭, 높이
zRnd:   .res 1              ; 난수의 씨 (Z80 R 레지스터 대신)
zFull:  .res 1          ; 1 = 처음부터 시작하는 적재
zGrp:   .res 1          ; 올려 둔 그룹 + 1
zRowN:  .res 1          ; 이 구역의 지도 행 수
zYs:    .res 1          ; 스프라이트를 만들 때의 스크롤
zK:     .res 1              ; 임시 (스프라이트 색)
zVptr:  .res 2          ; 인터럽트 전용
zPal:   .res 32         ; 지금의 16색 (PCE 형식)
zPalF:  .res 16         ; 1 = 다음 귀선에 올릴 색
zPalN:  .res 1              ; 1 = 올릴 색이 있음
zK2:    .res 1              ; 임시
zLo:    .res 1          ; 보이는 줄 x 2: 시작, 끝
zHi:    .res 1
zCel:   .res 1          ; 가린 그림의 칸
zSrcB:  .res 1              ; 그림이 들어 있는 물리 뱅크
zMpr:   .res 3          ; 사운드를 부르는 동안 원래 뱅크
zLoad:  .res 1          ; 1 = 구역을 읽는 중: 귀선에서는 소리만
zBgm:   .res 1              ; 1 = 구역에 들어가며 음악도 새로 튼다
zCMD:   .res 1              ; VDC에 주는 명령의 임시값
zTia:   .res 8          ; RAM에서 돌리는 블록 전송
zSn:    .res 1          ; 남은 스프라이트 자리 (인터럽트 전용)
zMode:  .res 1          ; 0 플레이, 1 비트맵 화면, 2 비트맵과 스프라이트(엔딩)
zWin:   .res 1          ; 1 = 플레이 RAM을 VRAM에 치워 두고 창을 연 상태
zHide:  .res 1          ; 1 = 스프라이트 표에 배경 그림만 넣는다
zBord:  .res 1          ; 테두리 색 번호
zTP:    .res 1          ; 1 = 색 0을 그대로 보임(원본 R#8 bit5, 구역 그룹 6·7). 0이면 테두리 색으로 보인다
zPadP:  .res 1          ; 앞 틱의 zPad, zPad6
zPad6P: .res 1
zPadN:  .res 1          ; 새로 눌린 것
zPad6N: .res 1
zPm:    .res 1          ; 일시정지 메뉴에서 고른 줄 (다음에 열 때도 남는다)
zPmGo:  .res 1          ; 일시정지를 닫은 뒤 이어서 열 상태
zKb:    .res 1          ; 1 = 자판을 그려 두었음
zSheet: .res 1          ; 그림 시트 번호
.exportzp zN, zFrame, zReady, zPad, zPad6, zNd, zCMD

; VDC 레지스터 r에 16비트 값 v를 쓴다
.macro VREG r, v
    st0 #r
    st1 #<(v)
    st2 #>(v)
.endmacro

.segment "KERNEL"
; 전원을 켰을 때. 뱅크 0이 $E000에 있고 나머지는 정해지지 않은 상태다
reset:
    sei                     ; 인터럽트를 막고
    csh                     ; CPU를 7.16MHz로
    cld                     ; 10진 모드 끔
    lda #$FF                ; $0000~$1FFF = 입출력 (뱅크 FFh)
    tam #$01
    lda #$F8                ; $2000~$3FFF = 작업 RAM (뱅크 F8h)
    tam #$02
    ldx #$FF                ; 스택 초기화
    txs
    lda #$01                ; $4000~$BFFF = 플레이 코드 뱅크 1~4
    tam #$04
    inc a
    tam #$08
    inc a
    tam #$10
    inc a
    tam #$20
    lda #SYS                ; $C000 창은 평소에 SYS 뱅크. 바꾸는 쪽이 되돌린다
    tam #$40
.ifdef TEST
    .export ready, t_start, t_end, sound_request
    lda #$07
    sta $1402
ready:
    nop
    ldx zCMD
    jsr t_start
t_end:
    nop
    bra ready
t_start:
    jmp (tab,x)
tab:
    .addr z_player_update, z_weapon_update, sprites, z_collision_all
    .addr spawn, z_enemyA_update_all, z_enemy_shot_update_all, enemyB, items, t_area, t_snd, t_req
t_snd:                      ; 사운드 비교: A = 번호는 zN
    jsr snd_map
    jsr snd_tick
    jmp snd_unmap
t_req:
    lda zN
    jsr snd_map
    jsr snd_request
    jmp snd_unmap
t_area:
    stz zGrp
    jmp area_change
.else
        .export snd_done, build_masks, tick_done, tick, tick_end, vbl, vbl_end
    stz $2000               ; RAM 8KB를 0으로
    tii $2000, $2001, $01FF
    lda #PLBANK+1           ; 원본 새 게임 직후의 RAM
    tam #$40
    tii $C200, $2200, $1E00 ; $2200~$3FFF를 미리 만들어 둔 RAM 그림으로 채운다
    lda #SYS
    tam #$40
    lda #$05                ; IRQ2와 타이머를 막고 IRQ1(VDC)만 쓴다
    sta $1402
    stz $0C01               ; 타이머 멈춤
    jsr vdc_init
    jsr load_fixed
    jsr snd_init
    jsr z_reset_d413_d439   ; 스크롤 속도 등의 초기값
    stz $2300               ; 상태 0부터
    stz $2301
    stz $2302
    lda #15                 ; 테두리는 색 15 (검정)
    sta zBord
    VREG 5, $0008           ; 수직 귀선 인터럽트만
    lda a:$0000             ; VDC 상태를 읽어 밀린 인터럽트 요청을 지움
    cli
    jsr map_scr             ; 시작은 화면 코드 묶음에서
main:
    lda zReady
    bne main                ; 앞 틱의 그림이 아직 안 올라감
    lda zFrame
    cmp #2                  ; 원본처럼 두 프레임에 한 틱
    bcc main
    stz zFrame
tick:                       ; 게임의 한 틱
    jsr read_pad
    jsr scr_tick            ; 상태 기계 (screen.s). 플레이 중이면 여기서 k_play_update를 부른다
tick_done:
    lda #1
    sta zReady              ; 다음 귀선에 그림을 올려도 된다는 표시
    jmp main

map_scr:                    ; $4000~$BFFF = 화면 코드. A와 X 보존 안 함
    lda #8
    bra map4
map_play:                   ; $4000~$BFFF = 플레이 코드
    lda #1
map4:
    tam #$04
    inc a
    tam #$08
    inc a
    tam #$10
    inc a
    tam #$20
    rts

; 플레이 코드 묶음으로 바꿔 한 틱을 돌리고 화면 코드로 돌아온다
k_play_update:              ; 상태 기계가 부르는 플레이의 한 틱 (원본 5C38h)
    jsr map_play
    jsr play_update
    jmp map_scr
k_area_load:                ; A: 0 = 타일은 그대로, 1 = 처음부터, 2 = 그룹이 바뀜 (원본 5D05h, 5D20h, 5D0Eh)
    pha                     ; 적재 방식을 보관
    jsr screen_disable      ; 바꾸는 동안 화면을 끔
    lda zWin                ; 창을 열며 치워 둔 플레이 RAM이 있으면 먼저 되돌림
    beq :+
    jsr ram_back
:   jsr map_play
    lda zMode               ; 비트맵이 스프라이트 그림을 덮었다
    beq :+
    stz zGrp                ; 배경 타일을 다시 올리게 함
    stz zMode
    jsr load_fixed          ; 플레이어 그림 등 늘 같은 것
:   pla
    sta zBgm                ; 0이 아니면 음악도 새로
    stz zFull
    cmp #1                  ; 1 = 처음부터
    bne :+
    sta zFull               ; z_player_init 등도 처음부터 하게 표시
    stz zGrp
    jsr z_reset_d413_d439
    jsr z_clear_item_timers
:   lda #15                 ; 테두리 검정
    sta zBord
    stz zSheet              ; 비트맵 화면의 그림 시트는 더 쓰지 않음
    jsr area_load
    jmp map_scr
ram_back:                   ; 치워 둔 플레이 RAM을 되돌린다
    php                     ; 인터럽트 상태를 보관
    sei
    VREG 1, V_SRAM          ; VRAM의 보관 자리에서
    st0 #2
    tai $0002, $3000, $0D00 ; $3000부터 D00h바이트 (링 버퍼, 객체 배열, 상태 버퍼)
    plp
    stz zWin
    rts
k_win_close:                ; 창이 덮은 스프라이트 그림을 다시 올리고 플레이 화면으로
    jsr ram_back
    lda #1
    sta zLoad               ; 읽는 동안 귀선에서는 소리만
    tma #$40
    pha
    jsr area_bank
    jsr load_cells
    jsr load_weapon
    lda g_group             ; 그림 묶음 번호: 보스 구역(18~23)은 구역 번호 - 12
    ldx g_area
    cpx #18
    bcc :+
    txa
    sbc #12
:   sta zT
    asl a                   ; 묶음마다 3뱅크
    adc zT
    adc #GROUP0+2           ; 세 번째 뱅크의 뒷부분에 추가 타일이 있다
    tam #$40
    php
    sei
    VREG 0, V_EXTRA
    st0 #2
    tia $D000, $0002, $80   ; 부서진 지형 타일 4개 (128바이트)
    plp
    pla
    tam #$40
    jsr load_fixed
    stz zLoad
    stz zMode
    stz zSheet
    rts

; 플레이의 한 틱 (원본 5C38h). 순서가 결과를 바꾸므로 원본과 똑같이 부른다
play_update:
    inc play_cnt
    jsr clear_masks         ; 가릴 줄 수를 0으로
    lda $25D1               ; 키워드 aaaaa의 치트 (C4D1h)
    beq :+
    lda #6                  ; 지도와 순간이동 횟수를 늘 6으로
    sta AREA_MAPS
    sta STAGE_MAPS
    sta WARPS
:   jsr z_play_latch_destroy_freeze_requests
    lda pl_state
    cmp #2                  ; 2 = 사망 중
    beq @dead
    jsr scroll
    jsr spawn
    jsr z_enemyA_update_all
    jsr z_enemy_shot_update_all
    jsr z_player_update
    jsr z_weapon_update
    jsr sprites
    jsr enemyB
    jsr z_collision_all
    jsr items
    lda mask_timer          ; 스프라이트 가리기가 남은 틱
    beq tick_end
    dec mask_timer
    bra tick_end
@dead:                      ; 사망 중 (원본 5CB0h의 순서)
    stz scroll_del
    jsr z_player_update
    jsr z_player_shots_update_motion
    jsr z_player_shots_release_and_draw
    jsr z_enemyA_update_slots
    jsr z_enemy_shot_update_all
    jsr z_enemyA_apply_shapes
    jsr z_boss_update
    jsr z_enemyA_sprites_to_sat
    jsr z_enemy_shot_apply_shapes
    jsr z_enemy_shot_sprites_to_sat
    jsr enemyB
    jsr z_collision_all
tick_end:
    jmp build_masks         ; 링 버퍼의 지형으로 스프라이트를 가릴 줄 수를 정하고 끝
.endif

sprites:                    ; 적과 적 탄의 모양을 정하고 스프라이트 표에 넣는다 (원본 5C8Ah~5C95h)
    jsr z_enemy_shot_apply_shapes
    jsr z_enemy_shot_sprites_to_sat
    jsr z_enemyA_apply_shapes
    jmp z_enemyA_sprites_to_sat
spawn:                      ; 난이도 갱신, 적 출현, 보스 (원본 5C75h~5C7Dh)
    jsr z_rank_update
    jsr z_spawn_update
    jmp z_boss_update
enemyB:                     ; 객체 B의 갱신과 그리기 (원본 5C96h~5C9Bh)
    jsr z_enemyB_update_all
    jmp z_enemyB_draw_all
items:                      ; 아이템, 옆 구역으로 넘어갔는지 검사 (원본 5C9Fh~5CA4h)
    jsr z_item_update_all
    jmp z_column_wrap_check

; 갈아 끼우는 뱅크의 루틴으로 간다. A = 물리 뱅크(0이면 늘 보이는 코드), zFar = 주소
far_call:
    cmp #0
    beq @go
    tay                     ; 부르는 쪽의 A를 Y에 잠시
    tma #$40                ; 지금 뱅크를 보관
    pha
    tya
    tam #$40
    jsr @go
    sta zFar                ; 돌려주는 A를 보관
    pla                     ; 뱅크를 되돌림
    tam #$40
    lda zFar
    rts
@go:
    jmp ($2000+zFar)        ; zFar에 든 주소로 (제로 페이지 = CPU $2000)

.ifdef TEST                 ; 난수: 원본에서 기록한 값을 차례로 돌려준다 (cases.py의 to_pce)
rnd_xor:
    phy
    pha
    lda zL0
    sec
    sbc $3EF4
    and #$1F
    tay
    pla
    eor $3EC4,y
    ply
    rts
r_reg:
    phy
    ldy $3EF6
    inc $3EF6
    lda $3EE4,y
    ply
    rts
.else
; 난수에 메모리 한 바이트를 섞는다. 입력 A, HL. 출력 A
rnd_xor:                    ; 원본은 카운터를 주소로 메모리를 읽는다. 여기서는 코드 영역을 읽는다
    phy
    pha
    lda zL0
    sta zPtr                ; 포인터 = 4000h + (HL & 7FFFh)
    lda zH0
    and #$7F
    clc
    adc #$40
    sta zPtr+1
    pla
    eor (zPtr)              ; 읽은 바이트를 xor
    ply
    rts
r_reg:                      ; Z80의 R 대신: 7비트 값
    lda zRnd
    asl a                   ; x 5 + 1Dh, 프레임 수와 xor
    asl a
    clc
    adc zRnd
    clc
    adc #$1D
    eor zFrame
    sta zRnd
    lsr a                   ; R처럼 0~127
    rts
.endif

clear_masks:
    ldx #31
:   stz sat_msk,x
    dex
    bpl :-
    rts

; ---- 스크롤. 원본 56EEh와 570Fh의 계산과 같고, 새 행은 풀어 둔 지도에서 가져온다.
scroll:
    lda stop_tmr            ; 적을 멈추는 아이템의 남은 시간
    beq @1
    dec stop_tmr
    lda #1
    sta freeze              ; 멈춰 있는 동안 스크롤도 멈춤
    lda stop_tmr
    bne @1
    lda #1
    sta $22F1               ; 정지가 끝남: 보관한 음악을 되살린다
@1: lda freeze
    beq @go
    stz scroll_del          ; 멈춤: 이 틱의 이동량은 0
    rts
@go:
    ldx vscroll             ; 앞 틱의 스크롤 값
    clc
    lda scroll_fin          ; 소수부를 더하고
    adc scroll_spd
    sta scroll_fin
    txa
    adc scroll_spd+1        ; 정수부는 자리올림까지
    sta vscroll
    stx zT
    sec                     ; 이동량 = 앞 값 - 새 값
    lda zT
    sbc vscroll
    sta scroll_del
    lda vscroll
    and #7                  ; 아래 3비트가 0에서 7로 넘어간 틱 = 새 타일 행이 필요
    cmp low3_prev
    sta low3_prev
    beq @step
    cmp #7
    bne @step
    stz row_step            ; 행 만들기를 0단계부터
@step:
    lda row_step
    beq @new                ; 0단계: 새 행을 놓는다
    cmp #8                  ; 8단계면 끝
    bcs @end
    cmp #1
    bne :+
    stz new_row             ; 1단계: 새 행 표시를 내린다
:   inc row_step
@end:
    rts
@new:
    lda scroll_pos
    jsr row_to_ring         ; 지도의 다음 행을 링 버퍼로
    lda ring_wr             ; 쓰기 위치를 한 행 위로
    sec
    sbc #$20
    sta ring_wr
    lda ring_wr+1
    sbc #0
    and #3                  ; 400h바이트 안에서 돈다
    ora #>ring
    sta ring_wr+1
    lda vscroll             ; 화면 위로 4행 자리에 그린다
    sec
    sbc #$20
    and #$F8
    pha
    jsr dec_drop_row        ; 그 줄에 남은 옛 겹침 그림을 목록에서 뺀다
    pla
    lsr a                   ; 픽셀 줄 → 타일 행
    lsr a
    lsr a
    inc a
    sta zRow                ; 다음 귀선에 이 행을 VRAM에 올린다
    ; 위치 +1, 목록 끝의 제어 코드
    inc scroll_pos          ; 옆 구역에 위치 -1(FFFFh)로 들어올 수 있으므로 16비트로 센다
    bne :+
    inc scroll_pos+1
:   lda scroll_pos
    cmp zRowN               ; 지도 끝인가
    bne @ok
    cmp #192                ; 192행 = 일반 구역: 처음으로 돌아가고 배치 목록도 처음부터
    bne @boss
    stz scroll_pos
    jsr z_reset_spawn_indices
    bra @ok
@boss:                      ; 보스 구역: 스크롤 정지 요청
    lda #1
    sta freeze_req
@ok:
    lda #1
    sta new_row             ; 적 배치를 이 행에 맞춰 살피게 함
    inc row_step
    rts

; 지도 행 A를 링 버퍼의 쓰기 위치에 넣는다
row_to_ring:
    cmp zRowN               ; 0행보다 아래는 지도 끝에서 이어진다 (원본도 같은 그림이 나온다)
    bcc :+
    clc
    adc zRowN
:   stz zPtr                ; 주소 = $C000 + 행 x 32
    lsr a
    ror zPtr
    lsr a
    ror zPtr
    lsr a
    ror zPtr
    ora #$C0
    sta zPtr+1
    lda ring_wr             ; 쓸 자리
    sta zDst
    lda ring_wr+1
    sta zDst+1
    tma #$40                ; $C000 창의 뱅크를 보관
    pha
    jsr area_bank
    ldy #31                 ; 32칸
@c: lda (zPtr),y
    sta (zDst),y
    dey
    bpl @c
    pla                     ; 창을 되돌림
    tam #$40
    rts
area_bank:                  ; 구역 자료 뱅크 = FIRST + 구역
    lda g_area
    clc
    adc #FIRST
    tam #$40
    rts
cell_of:                    ; X = 스프라이트 그림 번호(0~63 한 장짜리, 64~127 겹친 쌍) → zSrcB, zPtr. MPR6는 구역 자료 뱅크
    txa
    asl a
    tay
    lda $D860,y             ; cells 표에서 그림 번호 (워드)
    pha
    asl a
    lda $D861,y
    rol a
    sta zSrcB               ; 번호 >> 7, 아래 자리는 뒤에서
    pla
    pha
    asl a
    asl a
    rol zSrcB
    lda zSrcB
    clc                     ; 64개마다 뱅크 하나
    adc #CELLBANK
    sta zSrcB
    pla
    and #$3F                ; 뱅크 안의 번호 x 128
    lsr a
    stz zPtr
    ror zPtr
    ora #$C0
    sta zPtr+1
    rts

; ---- 구역 적재 (원본 64CBh, 5D05h~5D7Dh)
.ifdef TEST
area_change:
    lda rst_flag
    and #$7F
    sta rst_flag
    lda rst_area
    sta g_area
    jsr z_area_info_lookup
    pha                     ; 열 번호 (area_info_store의 입력)
    ldx zD0
    stz zBgm
    lda zE0                 ; 스테이지나 그룹이 바뀌면 음악도 새로 튼다
    cmp g_group
    beq :+
    inc zBgm
:   cpx g_stage
    beq @same
    inc zBgm
    lda #1                  ; 다른 스테이지: 원본은 스테이지 준비를 처음부터 한다
    sta zFull
    ldx stage_chg           ; 스테이지를 옮긴 횟수 (상한 10)
    cpx #10
    bcs @same
    inc stage_chg
@same:
    pla
    jsr z_area_info_store
    lda zFull               ; 처음부터 시작하면 팔레트까지 다시 올린다
    beq :+
    stz zGrp
    inc zBgm
    jsr z_reset_d413_d439
    jsr z_clear_item_timers
:
.endif
area_load:
    sei                     ; 새 구역을 읽는 동안 귀선 처리는 소리만
    lda #1
    sta zLoad
    VREG 5, $0008           ; 화면 끔. 읽는 동안에도 소리는 이어진다
.ifndef TEST
    cli
.endif
    lda zBgm
    beq :+
    jsr play_area_bgm       ; 구역 그룹의 음악
:
    ldx #124                ; 스프라이트를 모두 숨김
    lda #$E0
:   sta sat,x               ; Y = E0h: 화면 밖
    dex
    dex
    dex
    dex
    bpl :-
    jsr z_autospawn_timers_reset
    jsr load_area_video     ; 타일, 스프라이트 그림, 팔레트, 지형 속성
    jsr z_clear_sat_buffer
    jsr z_set_default_scroll_speed
    ; 스크롤 상태와 지도 (5900h, 5893h)
    lda rst_pos             ; 다시 시작할 스크롤 위치
    sta scroll_pos
    lda rst_pos+1
    sta scroll_pos+1
    stz rst_pos
    stz rst_pos+1
    stz scroll_fin
    stz vscroll
    stz row_step
    stz freeze_req
    stz zRow
    stz zNd
    stz zNt
    lda #<(ring+27*32)      ; 링 버퍼의 28번째 행에서 시작해 아래로 채운다
    sta ring_wr
    lda #>(ring+27*32)
    sta ring_wr+1
    lda scroll_pos
    ldx #32                 ; 32행을 모두 채운다
@fill:
    pha
    phx
    jsr row_to_ring         ; 지도 행 A를 쓰기 위치에
    lda ring_wr             ; 쓰기 위치를 한 행 아래로
    clc
    adc #$20
    sta ring_wr
    lda ring_wr+1
    adc #0
    and #3
    ora #>ring
    sta ring_wr+1
    plx
    pla
    dec a                   ; 지도에서는 한 행 앞 (아래쪽)
    dex
    bne @fill
    jsr draw_bat            ; 링 버퍼를 화면에
    lda zFull               ; 새로 시작할 때만 높이와 상태도 정한다
    sta init_state
    beq :+
    jsr z_player_init_at_current_pos ; 높이와 플레이어 상태까지 초기화
:   stz zFull
    jsr z_player_init_from_restart_point
    jsr z_area_objects_reset
    jsr z_stage_spawn_init
    st0 #8                  ; 세로 스크롤 0
    st1 #0
    st2 #0
    stz zByP
    lda #2                  ; 다시 시작할 때의 대기 틱
    sta start_tmr
    lda #$24                ; 24h = 구역 시작음
    jsr sound_request_filtered
    sei
    VREG 5, $00C8           ; 배경, 스프라이트, 수직 귀선 인터럽트
    stz zLoad               ; 이제부터 귀선에서 그림도 올린다
.ifndef TEST
    cli
.endif
    rts

draw_bat:                   ; 링 버퍼 전체 → BAT
    VREG 0, 0               ; BAT의 처음부터
    st0 #2
    stz zDst
    lda #>ring
    sta zDst+1
    ldx #4                  ; 4 x 256칸 = 32 x 32
    cly
@b: lda (zDst),y
    sta a:$0002             ; 타일 번호의 하위
    st2 #>BAT_TILE          ; 상위는 타일 시작 번호 100h
    iny
    bne @b
    inc zDst+1
    dex
    bne @b
    rts

; 구역 자료 뱅크를 읽어 VRAM과 표를 채운다
load_area_video:
    tma #$40
    pha
    jsr area_bank
    tii $D800, type_base, $50 ; 객체 타입별 패턴 시작 번호
    lda $D851               ; 지도의 행 수
    sta zRowN
    ldx $D850               ; 그룹
    phx
    jsr load_cells          ; 이 구역의 스프라이트 그림
    jsr load_weapon         ; 지금 무기의 탄 그림
    pla
    tax
    inc a
    cmp zGrp                ; 그룹 + 1을 지금 올려 둔 것과 비교
    beq @done               ; 같은 그룹이면 타일은 그대로
    sta zGrp
    stx zT
    txa                     ; 묶음마다 3뱅크
    asl a
    adc zT
    adc #GROUP0
    tam #$40
    pha
    VREG 0, BAT_TILE*16     ; 배경 타일 256개
    st0 #2
    tia $C000, $0002, $2000
    pla
    inc a
    tam #$40
    pha
    VREG 0, V_CELL          ; 배경에서 떼어 쓰는 그림 칸
    st0 #2
    tia $C000, $0002, $2000
    pla
    inc a
    tam #$40
    tia $C000, $0002, $1000
    VREG 0, V_EXTRA         ; 부서진 지형 타일 4개
    st0 #2
    tia $D000, $0002, $80
    tii $D400, attr, $100   ; 타일별 지형 속성
    tii $D500, brk_tiles, 7 ; 부서진 자리에 놓을 타일 번호
    tii $D080, zPal+$2000, 32 ; 배경 팔레트를 작업용 사본에
    stz $0402               ; 팔레트 0번부터 배경 16색
    stz $0403
    tia $D080, $0404, 32
    stz $0402               ; 팔레트 100h번부터 스프라이트 16벌
    lda #1
    sta $0403
    tia $D0A0, $0404, 512   ; 스프라이트 팔레트 16벌 (512바이트)
@done:
    stz zTP
    lda g_group             ; 그룹 6 이상(보스 구역)은 색 0을 그대로 보인다
    cmp #6
    bcc :+
    inc zTP
:   lda #1                  ; 색 0과 테두리 색을 다음 귀선에 다시 정한다
    sta zPalF
    sta zPalF+15
    sta zPalN
    pla
    tam #$40
    rts

load_cells:                 ; 이 구역의 스프라이트 그림 128칸
    lda #$E3                ; RAM에서 돌리는 tia 그림, $0002, 128 / rts
    sta zTia
    lda #2
    sta zTia+3
    stz zTia+4              ; 대상 = VDC 자료 포트 $0002
    lda #128                ; 길이 128
    sta zTia+5
    stz zTia+6
    lda #$60                ; rts
    sta zTia+7
    VREG 0, V_MONO
    clx
@l: cpx #64                 ; 앞 64개는 한 장짜리
    bne :+
    VREG 0, V_PAIR          ; 뒤 64개는 겹친 쌍
:   st0 #2
    phx                     ; 그림 번호를 보관
    jsr area_bank
    jsr cell_of             ; 번호 X의 그림이 있는 뱅크와 주소
    lda zPtr
    sta zTia+1
    lda zPtr+1
    sta zTia+2
    lda zSrcB
    tam #$40
    jsr $2000+zTia          ; RAM에 만든 전송 명령을 실행
    plx
    inx
    bpl @l                  ; 127번까지
    rts

; ---- 배경에 겹쳐 그리기. 인자는 원본과 같다: A = 명령, HL = 원본 x y, DE = 대상 x y, BC = 폭 높이
.macro ARGS s
    ldx zH&s
    stx zV
    ldx zL&s
    stx zV+1
    ldx zD&s
    stx zV+2
    ldx zE&s
    stx zV+3
    ldx zB&s
    stx zV+4
    ldx zC&s
    stx zV+5
.endmacro
; 보통 레지스터 묶음의 인자를 zV로: 원본 x y, 대상 x y, 폭, 높이
args0:
    ldx zH0
    stx zV
    ldx zL0
    stx zV+1
    ldx zD0
    stx zV+2
    ldx zE0
    stx zV+3
    ldx zB0
    stx zV+4
    ldx zC0
    stx zV+5
    rts
; 보조 묶음(exx)의 인자를 zV로
args1:
    ldx zH1
    stx zV
    ldx zL1
    stx zV+1
    ldx zD1
    stx zV+2
    ldx zE1
    stx zV+3
    ldx zB1
    stx zV+4
    ldx zC1
    stx zV+5
    rts

vdp_copy_rect_wrap_sy:      ; 배경 저장: 배경은 바뀌지 않으므로 할 일이 없다
vdp_copy_rect_wrap_sy_x:
    rts

; 되돌리기 또는 타일 하나 놓기
vdp_copy_rect_wrap_dy:
    jsr args0
    bra copy_dy
vdp_copy_rect_wrap_dy_x:
    jsr args1
copy_dy:
    lda zV+5                ; 높이
    cmp #48                 ; 보스 4의 몸을 지운다
    beq @rm
    lda zV+1                ; 원본 그림의 y
    cmp #$C0                ; C0h줄부터는 배경 저장 칸: 되돌리기 = 그 자리의 그림을 목록에서 뺀다
    bcc :+
@rm:
    jmp dec_remove
:   cmp #$B8                ; B8h줄의 작은 조각 = 부서진 지형 타일
    bne @x
    ; 8x8 타일 하나: 부서진 지형
    ldy zNt                 ; 바꿀 칸 목록의 끝
    cpy #NTQ*3
    bcs @x                  ; 가득 차면 버림
    lda zV+3                ; 대상 y
    and #$F8
    stz zT                  ; BAT 주소 = (y / 8) x 32 + x / 8
    asl a
    rol zT
    asl a
    rol zT
    sta tq,y
    lda zV+2                ; 대상 x
    lsr a
    lsr a
    lsr a
    ora tq,y
    sta tq,y
    lda zT
    sta tq+1,y
    lda zV                  ; 원본 x / 8 = 추가 타일의 번호
    lsr a
    lsr a
    lsr a
    sta tq+2,y
    iny                     ; 항목 하나가 3바이트
    iny
    iny
    sty zNt
@x: rts

vdp_fill_rect_wrap_dy:      ; HL = 대상, BC = 크기
    jsr args0
    bra fill
vdp_fill_rect_wrap_dy_x:
    jsr args1
fill:
    lda zV                  ; 채우기의 인자는 대상이 HL에 온다
    sta zV+2
    lda zV+1
    sta zV+3
    lda zV+4
    cmp #33                 ; 큰 사각형(보스 화면)은 아직 다루지 않는다
    bcs @x
    jsr dec_remove          ; 그 자리의 옛 그림을 빼고
    lda #$80                ; 80h = 색 15로 채운 칸
    bra dec_add
@x: rts

; 투명 복사 = 그림을 목록에 넣는다
vdp_copy_logical_wrap_dy:
    jsr args0
    bra trans
vdp_copy_logical_wrap_dy_x:
    jsr args1
trans:
    lda zV+5
    cmp #48                 ; 32x48 = 보스 4의 몸: 위 32x32와 아래 32x16으로 나눈다
    bne :+
    lda #32
    sta zV+5
    lda #92                 ; 몸 위쪽의 칸 번호
    jsr dec_add
    lda #16
    sta zV+5
    lda zV+3                ; 아래쪽은 32줄 아래
    clc
    adc #32
    sta zV+3
    lda #90                 ; 몸 아래쪽의 칸 번호
    jmp dec_add
:   lda zV+1                ; 원본 y가 90h 이상이면 16x16 칸 묶음
    cmp #$90
    bcc @tab
    sbc #$90                ; 16x16 그림 칸
    and #$30                ; 칸 = (y - 90h)의 행 x 16
    sta zT
    lda zV                  ; + x / 16
    lsr a
    lsr a
    lsr a
    lsr a
    ora zT
    bra dec_add
; 그 밖의 조각은 RECTTAB에서 찾는다
@tab:
    clx
@l: lda rects,x             ; 원본 x
    cmp zV
    bne @n
    lda rects+1,x           ; 원본 y
    cmp zV+1
    bne @n
    lda rects+2,x           ; 폭
    cmp zV+4
    bne @n
    lda rects+4,x           ; 칸 번호
    bra dec_add
@n: inx                     ; 다음 항목 (5바이트)
    inx
    inx
    inx
    inx
    cpx #NRECT*5
    bne @l
    rts                     ; 표에 없으면 그리지 않음

dec_add:                    ; A = 칸 (80h = 색 15로 채우기)
    sta zT                  ; 칸 번호
    ldx zNd                 ; 목록이 비었으면 바로 넣는다
    beq @new
@dup:                       ; 같은 그림을 같은 자리에 다시 그리면 그대로 둔다
    dex
    bmi @new0               ; 끝까지 같은 것이 없음
    lda dc_cel,x
    cmp zT
    bne @dup
    lda dc_x,x
    cmp zV+2
    bne @dup
    lda dc_y,x
    cmp zV+3
    bne @dup
    lda dc_w,x
    cmp zV+4
    bne @dup
    rts
@new0:
    ldx zNd                 ; 맨 뒤에 넣는다
    cpx #NDEC
    bcc @new
    clx                     ; 가득 차면 가장 오래된 것을 버린다
    jsr dec_del
    ldx zNd
@new:
    lda zT                  ; 칸, 대상 x y, 폭, 높이를 적는다
    sta dc_cel,x
    lda zV+2
    sta dc_x,x
    lda zV+3
    sta dc_y,x
    lda zV+4
    sta dc_w,x
    lda zV+5
    sta dc_h,x
    inc zNd
    rts

dec_del:                    ; X번을 빼고 뒤를 당긴다. X 보존
    phx
@l: inx                     ; 다음 항목을
    cpx zNd                 ; 목록 끝까지
    bcs @e
    lda dc_cel,x            ; 한 칸씩 앞으로
    sta dc_cel-1,x
    lda dc_x,x
    sta dc_x-1,x
    lda dc_y,x
    sta dc_y-1,x
    lda dc_w,x
    sta dc_w-1,x
    lda dc_h,x
    sta dc_h-1,x
    bra @l
@e: dec zNd
    plx
    rts

dec_remove:                 ; 대상 사각형 안에 다 들어가는 그림을 뺀다
    ldx zNd                 ; 뒤에서부터 살핀다
@l: dex
    bmi @x
    lda dc_x,x              ; 그림의 오른쪽 끝 - 사각형의 왼쪽
    sec
    sbc zV+2
    clc
    adc dc_w,x
    bcs @l                  ; 사각형의 왼쪽으로 삐져나감
    dec a
    cmp zV+4                ; 폭 안인가
    bcs @l
    lda dc_y,x              ; 세로도 같은 방법으로
    sec
    sbc zV+3
    clc
    adc dc_h,x
    bcs @l
    dec a
    cmp zV+5                ; 높이 안인가
    bcs @l
    jsr dec_del             ; 완전히 들어가면 뺀다
    bra @l
@x: rts

dec_drop_row:               ; A = 새 행의 VRAM 줄: 거기서 시작하는 그림은 덮여 없어진다
    sta zT
    ldx zNd                 ; 뒤에서부터
@l: dex
    bmi @x
    lda dc_y,x
    sec
    sbc zT                  ; 그림의 첫 줄이 새 행(8줄) 안인가
    cmp #8
    bcs @l
    jsr dec_del
    bra @l
@x: rts

rects: RECTTAB              ; {원본 x, y, 폭, 높이, 칸 번호}
palmap: PALMAP              ; 색 두 개 → 팔레트 번호

; ---- 패드: 두 번 스캔해서 방향이 모두 눌린 쪽을 6버튼 패드의 추가 버튼으로 본다.
read_pad:
    stz zPad6
    lda #2                  ; 두 번 스캔
    sta zN
@scan:
    lda #$01                ; SEL = 1
    sta $1000
    lda #$03                ; SEL = 1, CLR = 1: 멀티탭과 6버튼 회로를 처음으로
    sta $1000
    lda #$01                ; SEL = 1, CLR = 0: 방향을 읽는다
    sta $1000
    jsr pad_wait
    lda $1000
    and #$0F
    sta zT                  ; 방향 (0 = 눌림)
    stz $1000               ; SEL = 0: 버튼을 읽는다
    jsr pad_wait
    lda $1000               ; I II SELECT RUN (0 = 눌림)
    and #$0F
    ldx zT                  ; 방향 네 개가 모두 눌림 = 6버튼 패드의 둘째 묶음
    beq @ext
    asl a                   ; 버튼을 상위 4비트로
    asl a
    asl a
    asl a
    ora zT
    eor #$FF                ; 1 = 눌림으로 뒤집음
    sta zPad
    bra @next
@ext:
    eor #$0F                ; III IV V VI
    sta zPad6
@next:
    dec zN
    bne @scan
    lda zPad                ; 새로 눌린 것
    tax
    eor zPadP               ; 바뀐 것 가운데 지금 눌린 것
    and zPad
    sta zPadN
    stx zPadP
    lda zPad6               ; 추가 버튼도 같은 방법
    tax
    eor zPad6P
    and zPad6
    sta zPad6N
    stx zPad6P
.ifndef TEST
    lda $2302               ; 데모 중에는 기록된 입력을 쓴다
    lsr a                   ; bit0 = 데모 재생 중
    bcs @x
.endif
    jsr pad_play            ; MSX의 입력 비트로
    tax
    eor in_held             ; 바뀐 비트 가운데 지금 눌린 것 = 새로 눌림
    stx in_held
    and in_held
    sta in_pressed
    ; 기능 키. RUN = F1(일시정지). 6버튼: III IV V VI = F2~F5. 2버튼: SELECT를 누른 채 상 우 하 좌 = F2~F5
    lda zPad6N              ; 6버튼: III~VI가 새로 눌림
    bbr6 zPad, :+           ; SELECT를 누르고 있으면
    ora zPadN               ; 방향의 새 눌림도 기능 키로
:   and #$0F
    tax
    and #3                  ; bit0, 1 = F2, F3
    asl a
    bbr7 zPadN, :+          ; RUN이 새로 눌림 = F1
    inc a
:   sta $2308               ; C108h: F1~F3
    txa                     ; bit2, 3 = F4, F5
    lsr a
    lsr a
    ldx $2300               ; 게임 상태 번호
    cpx #7                  ; 게임 오버: RUN도 컨티뉴
    bne :+
    bbr7 zPadN, :+
    ora #2                  ; 게임 오버의 컨티뉴 키(F5)와 같은 비트
:   sta $2324               ; C124h: F4, F5
    cpx #13                 ; 구입 창은 F2로 닫는다: RUN도 같게
    bne :+
    bbr7 zPadN, :+
    lda #2                  ; F2
    sta $2308
:   cpx #15                 ; 스테이지 지도: 버튼은 이동이므로 RUN은 커서를 지금 자리로 되돌려 그냥 닫는다
    bne :+
    bbr7 zPadN, @x
    lda $2581               ; g_stage
    sta $2687               ; g_stage_map_cursor
    lda #$10                ; 사격 버튼 = 확인
    sta in_pressed
    rts
:   cpx #10                 ; 창이 열려 있으면 RUN으로 닫는다
    beq @run
    cpx #14                 ; 14 = 지역 지도
    beq @run
    cpx #17                 ; 17 이상 = 아이템 정보, 메시지
    bcc @x
@run:
    bbr7 zPadN, @x
    lda in_pressed
    ora #$10                ; 사격 버튼을 눌렀다고 전한다
    sta in_pressed
@x: rts
pad_play:                   ; MSX 입력: bit0 상, 1 하, 2 좌, 3 우, 4 사격(II), 5 점프(I). SELECT를 누른 동안 방향은 뺀다
    jsr pad_conv
    bbr6 zPad, :+
    and #$30                ; 방향을 빼고 버튼만
:   rts
pad_bits:                   ; 타이틀용: RUN도 버튼
    jsr pad_conv
    bbr7 zPad, :+
    ora #$10
:   rts
; 패드의 비트 8개를 msxb 표로 바꿔 모은다. 출력 A
pad_conv:
    cla
    ldx #7
@m: pha
    lda zPad
    and bits,x              ; 이 버튼이 눌렸는가
    beq @no
    pla
    ora msxb,x              ; 눌렸으면 대응하는 MSX 비트를 더한다
    bra @k
@no: pla
@k: dex
    bpl @m
    rts
; 패드 회로가 안정될 때까지 잠깐 기다린다
pad_wait:
    pha
    pla
    nop
    rts
bits: .byte $01,$02,$04,$08,$10,$20,$40,$80
msxb: .byte $01,$08,$02,$04,$20,$10,$00,$00

; ---- 귀선 구간. 스프라이트 표는 다음 귀선에 복사되므로 세로 스크롤도 한 프레임 늦춰 맞춘다.
vbl:
    pha
    phx
    phy
    lda a:$0000             ; 상태를 읽어 인터럽트를 확인
    inc zFrame
    bne :+                  ; FFh에서 0으로 넘어가지 않게 멈춘다
    dec zFrame
:   lda zLoad               ; 구역을 읽는 중이면 소리만
    beq :+
    jsr snd_vbl
    ply
    plx
    pla
    rti
:   lda zByP                ; 앞 프레임에 올린 스프라이트에 맞춰 이제 스크롤을 바꾼다
    beq :+
    stz zByP
    st0 #8                  ; BYR
    lda zBy
    sta a:$0002
    st2 #0
:   lda zPalN
    beq :+
    jsr vbl_pal             ; 바뀐 색을 팔레트에
:   lda zReady              ; 그릴 것이 없으면 소리만
    bne :+
    jmp vbl_end
:   ldx zMode
    dex
    bne :+                  ; 비트맵 화면: 세로 스크롤만
    st0 #8
    lda vscroll
    sta a:$0002
    st2 #0
    stz zReady
    jmp vbl_end
:   lda vscroll             ; 이 틱의 스크롤은 다음 귀선에 적용
    sta zBy
    sta zYs
    inc zByP
    lda zRow                ; 새 타일 행이 있는가
    beq @tq
    dec a
    stz zRow
    pha
    stz zVptr               ; BAT 주소 = 행 x 32
    lsr a
    ror zVptr
    lsr a
    ror zVptr
    lsr a
    ror zVptr
    st0 #0                  ; MAWR = 그 행의 처음
    ldx zVptr
    stx a:$0002
    sta a:$0003
    clc
    adc #>ring
    sta zVptr+1
    pla
    st0 #2
    cly
@b: lda (zVptr),y           ; 링 버퍼의 같은 자리에서
    sta a:$0002
    st2 #>BAT_TILE
    iny
    cpy #32                 ; 32칸
    bne @b
@tq:
    ldy zNt                 ; 바꿀 배경 칸
    beq @spr
@t: dey
    dey
    dey
    st0 #0
    lda tq,y                ; BAT 주소
    sta a:$0002
    lda tq+1,y
    sta a:$0003
    st0 #2
    lda tq+2,y              ; 추가 타일의 번호
    sta a:$0002
    st2 #>(V_EXTRA >> 4)    ; 상위 = V_EXTRA의 타일 번호
    cpy #0
    bne @t
    stz zNt
@spr:
    lda pl_frame            ; 원본은 여기서 그림을 올리고 bit0을 켠다. 그림은 VRAM에 모두 있다
    ora #1
    sta pl_frame
    VREG 0, V_SATB          ; 스프라이트 속성표의 처음부터
    st0 #2
    lda #63                 ; 스프라이트는 64장까지. 남은 수 - 1
    sta zSn
.ifndef TEST
    lda zMode
    beq :+
    jsr end_sprites         ; 엔딩은 따로 만든 그림을 쓴다
    ldx #255                ; 배경 그림은 없다
    jmp @clr
.endif
:   lda zHide               ; 스프라이트를 숨긴 상태면 배경 그림만
    beq :+
    jmp @dec
:   clx                     ; X = sat 안의 위치, Y = 번호
    cly
@s: lda sat_msk,y           ; FFh = 모두 가려짐
    cmp #$FF
    beq @skip
    lda sat,x               ; 화면 줄
    cmp #212
    bcc @vis
    cmp #$F0                ; 212~239줄 = 화면 밖
    bcc @skip
@vis:
    lda sat_col+1,y         ; 다음 장이 겹침 표시를 가졌는가
    and #$40
    beq @one
    cpx #124                ; 마지막 장이면 짝이 없다
    beq @one
    lda sat+1,x             ; 다음 장이 숨었거나 다른 자리면 겹친 쌍이 아니다(색 표에는 옛 값이 남는다)
    cmp sat+5,x
    bne @one
    lda sat,x
    cmp sat+4,x
    bne @one
    lda sat_col,y           ; 겹친 쌍: 색 A | 색 B << 4
    and #$0F
    sta zK
    lda sat_col+1,y
    asl a
    asl a
    asl a
    asl a
    ora zK
    beq @skip2              ; 둘 다 투명
    sta zK
    cpy #6                  ; 6, 8번 = 플레이어의 몸
    beq @body
    cpy #8
    beq @body
    lda zK
    and #$0F
    beq @second             ; 앞 장이 투명
    jsr put_yx
    lda sat_msk,y           ; 일부가 가려졌으면 잘라 만든 그림을 쓴다
    beq :+
    jsr mask_pat
    bra @pal
:   lda sat+2,x             ; 패턴 번호 = 원본 번호 / 4 → VRAM 주소 / 32
    lsr a
    and #$7E
    sta a:$0002
    st2 #>(V_PAIR >> 5)     ; 겹친 쌍의 그림 묶음
@pal:
    phy
    ldy zK
    lda palmap,y            ; 두 색의 조합에 맞는 팔레트
    ply
    ora #$80                ; bit7 = 배경보다 앞
    sta a:$0002
    st2 #0
    dec zSn
@skip2:
    inx                     ; 짝을 함께 그렸으니 한 장 더 건너뛴다
    inx
    inx
    inx
    iny
@skip:
    inx                     ; 속성 4바이트씩
    inx
    inx
    inx
    iny
    cpy #32
    bcc @s
    jmp @dec
@second:
    lda zK                  ; 뒷장의 색만 쓴다
    lsr a
    lsr a
    lsr a
    lsr a
    sta zK
    inx                     ; 뒷장의 좌표와 패턴
    inx
    inx
    inx
    jsr put_yx
    jsr mono_pat
    dex
    dex
    dex
    dex
    bra @pal
@one:
    lda sat_col,y           ; 한 장짜리
    and #$0F
    beq @skip               ; 색 0 = 투명
    sta zK
    jsr put_yx
    jsr mono_pat
    phy
    ldy zK
    lda palmap,y
    ply
    ora #$80
    sta a:$0002
    st2 #0
    dec zSn
    bra @skip
@body:                      ; 플레이어 몸: 원래 색 그대로
    jsr put_yx
    lda sat_msk,y
    beq :+
    jsr mask_pat
    bra @bp
:   lda pl_frame            ; 플레이어 프레임 x 4
    and #$FC
    cpy #6
    beq :+
    ora #2                  ; 둘째 쌍은 그다음 칸
:   ora #<(V_FRAME >> 5)
    sta a:$0002
    st2 #>(V_FRAME >> 5)
@bp:
    st1 #$80                ; 배경보다 앞, 팔레트 0
    st2 #0
    dec zSn
    bra @skip2
@fill:                      ; 색 15 사각형: 폭 k인 16줄짜리 칸으로 덮는다
    jsr fill_col            ; 높이가 16을 넘으면 아래에 한 띠 더
    lda dc_h,x
    cmp #17
    bcc @d
    sbc #16
    clc
    adc zK                  ; 16이 아니라 (높이 - 16)줄 아래: 끝을 맞춘다
    sta zK
    jsr fill_col
    bra @d
@dec:                       ; 배경에 겹친 그림: 나중에 그린 것이 위
    ldx zNd
@d: dex
    bmi @clr
    lda zSn
    cmp #5                  ; 자리가 5개보다 적으면 그만
    bcc @clr
    lda dc_y,x              ; 그림의 VRAM 줄 - 지금 스크롤
    sec
    sbc zYs
    sta zK                  ; 화면 줄
    cmp #212                ; 화면 안이거나
    bcc :+
    cmp #224                ; 위로 걸친 것만 그린다
    bcc @d
:   lda dc_cel,x
    bmi @fill               ; 80h 이상 = 색으로 채우기
    jsr put_dec
    lda dc_cel,x
    asl a
    sta a:$0002             ; 칸 번호 x 2 = 스프라이트 패턴 번호
    lda #>(V_CELL >> 5)
    sta a:$0003
    st1 #$80                ; 배경보다 앞, 팔레트 0
    lda dc_h,x              ; 32높이 = bit4, 32폭 = bit0 (상위 바이트)
    and #$20
    lsr a                   ; 높이 32면 bit4
    ldy dc_w,x
    cpy #32                 ; 폭 32면 bit0
    bne :+
    inc a
:
    sta a:$0003
    dec zSn
    bra @d
@clr:                       ; 남은 자리는 화면 밖으로
    ldy zSn
    beq @end
@e: st1 #0                  ; Y = 0이면 보이지 않는다
    st2 #0
    st1 #0
    st2 #0
    st1 #0
    st2 #0
    st1 #0
    st2 #0
    dey
    bpl @e
@end:
    stz zReady
vbl_end:
    jsr snd_vbl
    st0 #2                  ; 끊긴 쪽이 VRAM에 쓰던 중일 수 있다
    ply
    plx
    pla
    rti
.ifndef TEST
end_sprites:                ; 엔딩: 스프라이트마다 한 장씩. 팔레트 = 색 번호
    clx
    cly
@s: lda sat,x               ; 화면 밖은 건너뜀
    cmp #212
    bcc :+
    cmp #$F0
    bcc @n
:   lda sat_col,y
    bit #$40                ; 겹쳐 쓰는 둘째 장은 앞 장에 합쳐 두었다
    bne @n
    and #$0F
    beq @n
    jsr put_yx
    lda sat+2,x
    lsr a
    and #$7E
    sta a:$0002
    st2 #>(V_ESPR >> 5)
    lda sat_col,y           ; 팔레트 번호 = 색 번호
    and #$0F
    ora #$80
    sta a:$0002
    st2 #0
    dec zSn
@n: inx
    inx
    inx
    inx
    iny
    cpy #32
    bcc @s
    rts
.endif
; zK줄에 폭 dc_w의 띠(16줄 높이)
fill_col:
    jsr put_dec
    lda dc_w,x
    cmp #17
    bcc @one                ; 폭 16 이하면 한 칸으로
    lda #16
    jsr @cell
    lda dc_x,x              ; 오른쪽 끝에 맞춘 둘째 칸
    clc
    adc dc_w,x
    sec
    sbc #16
    jsr put_y_a
    lda #16
@one:
@cell:
    clc
    adc #CELL_FILL-1        ; 폭 k의 칸 = CELL_FILL + k - 1
    asl a
    sta a:$0002
    lda #>(V_CELL >> 5)     ; 상위 바이트에는 캐리까지
    adc #0
    sta a:$0003
    st1 #$80                ; 배경보다 앞, 팔레트 0
    st2 #0
    dec zSn
    rts

put_dec:                    ; zK = 화면 줄, dc_x = 화면 열
    lda dc_x,x
put_y_a:
    pha
    lda zK
    clc
    adc #64                 ; 화면 0줄 = 스프라이트 좌표 64
    sta a:$0002
    cla
    adc #0
    ldy zK
    cpy #224
    bcc :+
    cla                     ; 화면 위로 걸친 그림
:   sta a:$0003
    pla
    clc
    adc #32                 ; 화면 0열 = 32
    sta a:$0002
    cla
    adc #0
    sta a:$0003
    rts

put_yx:                     ; X = sat 안의 위치. 화면 0줄 = 64, 0열 = 32. MSX는 y + 1에 그린다
    lda sat,x               ; MSX의 Y
    cmp #$F0                ; F0h 이상은 화면 위로 걸친 것
    php
    clc
    adc #65
    sta a:$0002
    cla
    adc #0
    plp
    bcc :+
    cla
:   sta a:$0003
    lda sat+1,x
    clc
    adc #32
    sta a:$0002
    cla
    adc #0
    sta a:$0003
    rts
mask_pat:                   ; A = 만들어 둔 칸 번호 + 1
    dec a
    asl a                   ; 칸 하나가 패턴 번호 2
    ora #<(V_SCR >> 5)
    sta a:$0002
    st2 #>(V_SCR >> 5)
    rts
; 한 장짜리 그림의 패턴 번호를 쓴다
mono_pat:
    lda sat_msk,y
    bne mask_pat            ; 잘라 만든 그림이 있으면 그쪽
    lda sat+2,x
    lsr a
    and #$7E
    sta a:$0002
    st2 #>(V_MONO >> 5)
    rts

; ---- VDC와 스프라이트 표의 초기화
vdc_init:
    clx
@l: lda regs,x              ; 레지스터 번호
    sta a:$0000
    lda regs+1,x            ; 값의 하위, 상위
    sta a:$0002
    lda regs+2,x
    sta a:$0003
    inx
    inx
    inx
    cpx #regs_end-regs
    bne @l
    stz $0400               ; 5.37MHz
    stz $0401
    VREG 0, V_SATB          ; 스프라이트 속성표를 비운다
    st0 #2
    clx
:   st1 #0
    st2 #0
    dex
    bne :-
    rts
; VDC 레지스터의 첫 값 {번호, 값}
regs:
    .byte 5                 ; CR: 화면과 인터럽트 끔
    .word 0
    .byte 6                 ; RCR: 줄 인터럽트 없음
    .word 0
    .byte 7                 ; BXR
    .word 0
    .byte 8                 ; BYR
    .word 0
    .byte 9                 ; MWR
    .word $0000             ; BAT 32x32
    .byte 10                ; HSR
    .word $0202
    .byte 11                ; HDR: 가로 32칸
    .word $041F
    .byte 12                ; VPR
    .word $1802             ; 세로 212줄 (MSX와 같음)
    .byte 13                ; VDW
    .word 211
    .byte 14                ; VCR
    .word 18
    .byte 15                ; DCR
    .word $0010             ; SATB를 매 프레임 복사
    .byte 19                ; DVSSR
    .word V_SATB
regs_end:

load_fixed:                 ; 구역이 바뀌어도 그대로인 그림: 플레이어 20프레임을 VRAM에
    tma #$40
    pha
    lda #PLBANK
    tam #$40
    VREG 0, V_FRAME
    st0 #2
    tia $C000, $0002, 20*256 ; 프레임마다 16x16 두 장 (256바이트)
    pla
    tam #$40
    rts

; 보스 구역 출구에 들어간 뒤: 구역을 옮길 때까지 화면을 끈다
screen_disable:
    php
    sei
    VREG 5, $0008           ; 귀선 인터럽트만 남긴다
    st0 #2                  ; 끼어든 쪽이 쓰던 레지스터 선택을 되돌림
    plp
    rts

; 색 A를 바꾼다. D = 빨강 << 4 | 파랑, E = 초록. 실제로 달라진 것만 다음 귀선에 올린다
palette_set:
    and #$0F
    tay                     ; Y = 색 번호
    asl a
    tax                     ; X = 표의 위치
    lda zE0                 ; 초록
    and #7
    asl a                   ; bit3~5로
    asl a
    asl a
    sta zT
    lda zD0                 ; 빨강
    lsr a
    lsr a
    lsr a
    lsr a
    and #7
    ora zT                  ; 초록 << 3 | 빨강
    stz zT
    asl a                   ; 세 번 밀어 초록을 bit6~8로
    asl a
    asl a
    rol zT                  ; 초록의 맨 윗비트
    sta zN
    lda zD0                 ; 파랑
    and #7
    ora zN
    cmp zPal,x              ; 하위가 같은가
    bne @set
    lda zT
    cmp zPal+1,x            ; 상위도 같으면 할 일 없음
    beq @x
    lda zPal,x
@set:
    php
    sei                     ; 귀선에서 반쯤 바뀐 값을 읽지 않게
    sta zPal,x
    lda zT
    sta zPal+1,x
    phy
    plx
    lda #1                  ; 올릴 색으로 표시
    sta zPalF,x
    sta zPalN
    plp
@x: rts

palette_load_list:          ; HL = {색, 빨강·파랑, 초록}..., FFh
@l: lda (zHL0)
    cmp #$FF                ; 목록 끝
    beq @x
    pha                     ; 색 번호를 보관
    jsr @inc
    lda (zHL0)
    sta zD0                 ; 빨강과 파랑
    jsr @inc
    lda (zHL0)
    sta zE0                 ; 초록
    jsr @inc
    pla
    jsr palette_set
    bra @l
@x: rts
@inc:
    inc zL0
    bne :+
    inc zH0
:   rts

vbl_pal:                    ; 바뀐 색을 배경과, 그 색이 든 스프라이트 팔레트 칸에 쓴다
    stz zPalN
    ldx #15                 ; 색 15부터 0까지
@c: lda zPalF,x             ; 바뀐 색만
    beq @n
    stz zPalF,x
    txa
    asl a
    tay
    lda zPal+$2000,y        ; 새 값을 zVptr로
    sta zVptr
    lda zPal+$2001,y
    sta zVptr+1
    txa
    bne @bg
    lda zTP                 ; 색 0을 그대로 보이는 구역이면 배경에도
    bne @bg
    lda zBord               ; 색 0은 투명: 테두리 색을 쓸 때 함께 쓴다
    bne @sp
@bg:stx $0402
    stz $0403               ; 배경 팔레트의 같은 번호
    jsr @cw
@sp:
    lda zMode               ; 엔딩: 스프라이트 팔레트 k의 1번 색 = 색 k
    cmp #2
    bne :+
    txa
    asl a                   ; 팔레트 k = 번호 k x 16
    asl a
    asl a
    asl a
    inc a
    sta $0402               ; 스프라이트 쪽 (번호 100h~)
    lda #1
    sta $0403
    jsr @cw
    cpx #14                 ; 주인공(팔레트 13)의 둘째 판과 겹친 곳
    bcc @bd
    txa
    clc
    adc #$D0-12
    sta $0402
    lda #1
    sta $0403
    jsr @cw
    bra @bd
; zVptr의 색을 팔레트 자료 포트에
@cw:lda zVptr
    sta $0404
    lda zVptr+1
    sta $0405
    rts
:   cpx #0                  ; 색 0은 스프라이트에 쓰이지 않는다(표의 그 자리는 테두리다)
    beq @bd
    ldy palposi,x
    lda palpos,y            ; 이 색이 들어 있는 칸의 수
    sta zSn
@p: iny
    lda palpos,y
    sta $0402               ; 그 칸마다 새 색을 쓴다
    lda #1
    sta $0403
    lda zVptr
    sta $0404
    lda zVptr+1
    sta $0405
    dec zSn
    bne @p
@bd:cpx zBord               ; 테두리
    bne @n
    lda zTP
    bne :+
    stz $0402               ; 배경 0번 = 투명한 자리의 색
    stz $0403
    jsr @cw
:
    stz $0402               ; 스프라이트 팔레트의 0번 = 화면 밖 테두리
    lda #1
    sta $0403
    lda zVptr
    sta $0404
    lda zVptr+1
    sta $0405
@n: dex
    bpl @c
    rts
palpos:  PALPOS             ; 색 번호마다 {칸 수, 칸...}
palposi: PALPOSI            ; palpos 안의 시작 위치

; ---- 장비한 무기의 탄 그림을 5번 칸에 (원본 566Eh)
load_weapon:
    tma #$40
    pha
    lda #PLBANK
    tam #$40
    VREG 0, V_MONO+5*64
    st0 #2
    ldx g_weapon            ; 무기 번호 → 탄 그림 종류
    lda wkind,x
    beq @0
    dec a
    beq @1
    tia $D500, $0002, 128
    bra @e
@0: tia $D400, $0002, 128
    bra @e
@1: tia $D480, $0002, 128
@e: pla
    tam #$40
    rts
wkind: .byte 0,1,1,2,2,2,2  ; 무기 0~6의 탄 그림 종류

; ---- 일부 줄만 보이는 스프라이트의 그림을 만든다. sat_msk의 줄 수를 {0 = 그대로, 1~32 = 칸 번호 + 1, FFh = 안 보임}으로 바꾼다
build_masks:
    lda zCel                ; 화면에 나가 있는 벌과 다른 쪽을 쓴다
    and #$10
    eor #$10
    sta zCel
    cly
@l: lda sat_msk,y           ; 가릴 줄 수 (0 = 그대로)
    bne @m
@n: iny
    cpy #32
    bcc @l
    rts
@m: tax
    and #$7F                ; 가릴 줄 수
    cmp #16                 ; 16줄 이상이면 모두 가려짐
    bcc @part
@hide:
    lda #$FF
    sta sat_msk,y
    bra @n
@part:
    txa                     ; 보이는 줄
    bmi @top                ; bit7 = 위쪽부터 가림
    asl a                   ; 아래 n줄이 가려짐
    eor #$FF
    sec
    adc #32
    sta zHi                 ; 보이는 줄의 끝 = 32 - 2n
    stz zLo
    bra @src
@top:
    asl a                   ; 보이는 줄의 시작 = 2n
    sta zLo
    lda #32
    sta zHi
@src:
    phy
    tya
    asl a
    asl a
    tax                     ; X = sat 안의 위치
    lda sat_col,y           ; 앞 장의 색
    and #$0F
    sta zK2
    cpy #31                 ; 마지막 장은 짝이 없다
    beq @mono
    lda sat_col+1,y         ; 겹친 쌍인지: 표시와 좌표가 모두 맞아야 한다
    and #$40
    beq @mono
    lda sat+1,x
    cmp sat+5,x
    bne @mono
    lda sat,x
    cmp sat+4,x
    bne @mono
    cpy #6
    beq @body
    cpy #8
    beq @body
    lda zK2                 ; 앞 장이 투명하면 뒷장만
    beq @second
    lda sat+2,x             ; 겹친 쌍
    lsr a
    lsr a
    ora #$40                ; 64번부터가 겹친 쌍
    jsr @go
    ply
    lda #0                  ; 짝의 몫은 함께 만들었다
    sta sat_msk+1,y
    iny
    bra @n
@second:
    lda sat+6,x             ; 뒷장의 패턴
    bra @m1
@mono:
    lda sat+2,x
@m1:
    ldx #PLBANK             ; 무기 그림은 플레이어 뱅크에 있다
    stx zSrcB
    cmp #$14                ; 5번 칸은 무기에 따라 다르다
    beq @wp
    lsr a                   ; 패턴 번호 / 4 = 그림 번호
    lsr a
    jsr @go
    ply
    jmp @n
@wp:
    ldx g_weapon
    lda wkind,x             ; 종류 x 80h를 $D400에 더한다
    lsr a
    ror a
    sta zPtr
    lda wkind,x
    lsr a
    clc
    adc #$D4
    bra @go2
@body:                      ; 플레이어 몸: 프레임 x 256 + (둘째 쌍이면 128)
    lda #PLBANK             ; 플레이어 그림 뱅크
    sta zSrcB
    stz zPtr
    cpy #6
    beq :+
    lda #$80
    sta zPtr
:   lda pl_frame            ; 프레임 x 4 → 프레임
    lsr a
    lsr a
    clc
    adc #$C0
    jsr @copy
    ply
    lda #0
    sta sat_msk+1,y
    iny
    jmp @n
@go2:
    jsr @copy
    ply
    jmp @n
@go:                        ; A = 칸 번호
    tax
    tma #$40                ; 창의 뱅크를 보관
    pha
    jsr area_bank
    jsr cell_of             ; 그림이 있는 뱅크와 주소
    pla
    tam #$40
    lda zPtr+1
@copy:                      ; A = 주소 상위. 스택: 부른 곳, 그 아래에 번호 Y
    sta zPtr+1
    lda zCel                ; 이번에 만든 칸이 16개면 더 못 만든다
    and #$0F
    cmp #$0F
    bcs @full
    tsx
    ldy $2103,x             ; 저장해 둔 Y
    lda zCel
    inc a
    sta sat_msk,y           ; 쓸 칸 번호 + 1
    sta zCel
    dec a
    lsr a                   ; VRAM 주소 = V_SCR + 칸 x 64
    sta zT
    cla
    ror a
    lsr zT
    ror a
    tax
    lda zT
    clc
    adc #>V_SCR
    tay
    tma #$40
    pha                     ; 그림 뱅크를 창에
    lda zSrcB
    tam #$40
    php                     ; VRAM 주소를 정하는 동안만 인터럽트를 막는다
    sei
    st0 #0
    stx a:$0002
    sty a:$0003
    st0 #2
    plp
    ldx #4                  ; 비트 평면 4장
@pl:cly
@w: cpy zLo                 ; 보이는 줄 안이면 복사
    bcc @z
    cpy zHi
    bcs @z
    lda (zPtr),y
    sta a:$0002
    iny
    lda (zPtr),y
    sta a:$0003
    iny
    bra @nx
@z: st1 #0                  ; 가린 줄은 0
    st2 #0
    iny
    iny
@nx:cpy #32                 ; 한 평면이 32바이트
    bne @w
    tya                     ; 다음 평면
    clc
    adc zPtr
    sta zPtr
    bcc :+
    inc zPtr+1
:   dex
    bne @pl
    pla
    tam #$40
    rts
@full:                      ; 칸이 모자라면 예전처럼 절반을 기준으로
    tsx                     ; 부른 곳이 쌓아 둔 번호를 읽는다
    ldy $2103,x
    lda zHi                 ; 보이는 줄이 절반을 넘으면 통째로 보인다
    sec
    sbc zLo
    cmp #17
    cla
    bcs :+
    lda #$FF                ; 아니면 통째로 숨긴다
:   sta sat_msk,y
    rts

; ---- 사운드. A = 번호
sound_request_filtered:     ; 게임 중(C102h bit6)이 아니고 음소거(C13Ah bit0)면 버린다 (원본 41ACh)
    bit $2302               ; bit6 = 게임 중
    bvs sound_request
    pha
    lda $233A
    lsr a                   ; bit0 = 음소거
    pla
    bcc sound_request
    rts
sound_request:
    php                     ; 귀선의 드라이버와 겹치지 않게
    sei
    cmp #$37                    ; 새 음악이 오면 남은 페이드를 버린다. 두면 페이드 끝의 정지 요청이 새 음악을 끈다
    bcc :+
    stz $22F4               ; C0F4h~C0F6h: 페이드 상태
    stz $22F5
    stz $22F6
:
    jsr snd_map
    jsr snd_request
    jsr snd_unmap
    plp
    rts
snd_vbl:                    ; 귀선마다 한 번
    jsr snd_map             ; 사운드 자료와 드라이버를 창에
    jsr snd_tick            ; 시퀀스를 한 틱 진행
    jsr snd_out             ; 가상 PSG를 실제 PSG로
snd_done:
    ; 아래로 이어진다
snd_unmap:
    pha
    lda zMpr                ; 부르기 전의 뱅크로 되돌린다
    tam #$10
    lda zMpr+1
    tam #$20
    lda zMpr+2
    tam #$40
    pla
    rts
snd_map:                    ; $8000, $A000 = 원본 뱅크 14, 15 그대로, $C000 = 드라이버. A 보존
    pha
    tma #$10                ; 지금 뱅크 셋을 보관
    sta zMpr
    tma #$20
    sta zMpr+1
    tma #$40
    sta zMpr+2
    lda #SNDBANK            ; 원본 뱅크 14, 15의 사본
    tam #$10
    inc a
    tam #$20
    lda #SYS                ; 드라이버가 든 뱅크
    tam #$40
    pla
    rts

; 구역 그룹의 음악 (원본 60AEh)
play_area_bgm:
    ldx g_group
    lda bgm_tab,x
    jmp sound_request_filtered
bgm_tab: .byte $37,$37,$37,$37,$37,$3A,$3D,$40,$3A ; 그룹 0~8

; 쓰지 않는 인터럽트
nmi:
    rti
.include "sound.s"
.ifndef TEST
.include "screens.inc"
.include "screen.s"
.endif
.segment "VECTORS"
.ifdef TEST
    .addr nmi, nmi, nmi, nmi, reset
.else
    .addr nmi, vbl, nmi, nmi, reset ; IRQ2, IRQ1(VDC), 타이머, NMI, 리셋
.endif
.segment "BANKS"
    .incbin "data.bin"
    .incbin "screens.bin"
