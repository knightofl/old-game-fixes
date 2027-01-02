; 플레이 커널: 화면, 입력, 구역 적재, 그리기. 게임 로직은 z80code.s(원본에서 변환)가 맡는다.
; TEST를 정의하면 Mesen 스크립트가 루틴을 하나씩 부르는 시험 ROM이 된다.
.setcpu "huc6280"
.include "zregs.inc"
.include "play/data.inc"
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
    bne *+5
    jmp @one
    cpx #124                ; 마지막 장이면 짝이 없다
    bne *+5
    jmp @one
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
    bcs *+5
    jmp @s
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
    bne *+5
    jmp @n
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
    bmi *+5
    jmp @c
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
; 사운드 드라이버. 원본 뱅크 14의 snd_request(9400h), snd_tick(9497h)을 옮긴 것.
; 채널 구조체와 변수는 원본과 같은 자리($22xx = C0xxh)에 두고, 자료는 원본의 뱅크 14·15를
; 같은 주소($8000~$BFFF)에 띄워 읽는다. PSG 레지스터는 가상 레지스터(psg)에 쓴 뒤 snd_out이 PC 엔진 PSG로 바꾼다.
; 부르는 쪽이 인터럽트를 막고 $8000/$A000 창에 자료 뱅크를 올려 둔다. X = 채널 구조체의 위치(0, 20h, 40h, 60h).
.segment "ZEROPAGE"
sP:     .res 2          ; HL: 시퀀스를 읽는 위치
sC:     .res 1          ; C: 1/3/5 = PSG A/B/C, 7 = 효과음 채널
sB:     .res 1
sD:     .res 1
sE:     .res 1
sT:     .res 1
sTn:    .res 1
sX:     .res 1          ; snd_tick이 도는 채널
sN:     .res 1
psg:    .res 14         ; R0~R13
sEnvT:  .res 1          ; 1 = R13에 썼음 (포락선 다시 시작)
sEnvA:  .res 2          ; 포락선 진행 (정수부 = 단계)
sEnvL:  .res 1          ; 포락선이 정한 음량 0~15
sEnvS:  .res 1          ; 1 = 소리로 들리는 빠른 되풀이 포락선
sNoi:   .res 1
.exportzp psg, sEnvT

CHB = $2210
ch0_id   = $2212
; 채널 구조체의 칸 (원본과 같음):
;   +00 남은 틱       +01 음의 길이      +02 사운드 번호     +03/04 읽기 위치
;   +05 믹서와 포락선 +06 박자 단위      +07 시작 음량       +08 지금 음량
;   +09 옥타브        +0A 감쇠 카운터    +0B 반복 횟수       +0C 감쇠 시간 d
;   +0D 릴리스 틱 r   +0E 1 = 음악 모드  +0F bit0 비브라토 시작, bit2 비브라토, bit3 디튠
;   +10 리듬 세트     +11/12 타악의 위치 +13 타악의 남은 틱  +14 타악 단계의 길이
;   +15/16 톤 주기    +17 낼 음량        +18/19 돌아갈 위치  +1A~1C 비브라토 카운터, 방향, 값
ch2_id   = $2252            ; 채널 구조체 (채널마다 20h바이트)
ch3_id   = $2272            ; 채널 0에서 울리는 번호
mixer    = $22F0
resume   = $22F1            ; 채널 3 = 효과음
savelock = $22F2            ; PSG R7에 쓸 값
restored = $22F3            ; 1 = 보관한 음악을 되살려라
fadenext = $22F4            ; 1 = 보관해 둔 것을 덮지 않음
fadetick = $22F5            ; 이번 틱에 되살렸음
fadeatt  = $22F6            ; 페이드가 끝나면 낼 소리
snd_hold = $22F7            ; 페이드의 틱 수
SND_TAB  = $9C47        ; 원본 자료 뱅크 안의 표
RHY_TAB  = $9974            ; 1 = 새 음을 내지 않음
NOTE_TAB = $9854

.macro INCP
    inc sP                  ; 사운드 번호 → 시퀀스 주소 (번호 1부터)
    bne *+4                 ; 리듬 세트 표
    inc sP+1                ; 한 옥타브 12음의 톤 주기
.endmacro

.segment "OV_SYS"
snd_request:                    ; A = 사운드 번호
    sta sC                  ; 번호를 보관
    lda savelock            ; 이미 잠근 상태면 다시 보관하지 않는다
    bne @go
    lda sC
    cmp #$70                    ; 70h: 지금의 음악을 보관, 4Ch: 보관하고 잠금
    beq @save
    cmp #$4C
    bne @go
    lda #1
    sta savelock
@save:
    tii CHB, $2290, $60     ; 음악 채널 셋을 옆에 보관
    stz resume
@go:
    clx                     ; 첫 채널 0, 채널 수 1부터
    ldy #1
    lda sC
    cmp #$37                ; 37h보다 작으면 효과음
    bcc @fx
    cmp #$70                ; 70h 이상은 채널 넷
    bcc :+
    iny
:   iny                     ; 음악은 채널 셋
    iny
    cmp #$52                ; 52h 이상의 음악은 효과음도 끈다
    bcc @set
    stz ch3_id
    bra @set
@fx:
    ldx #$60                ; 효과음은 채널 3
    lda ch2_id              ; 52h 이상의 음악이 울리면 효과음을 받지 않는다
    cmp #$52
    bcs @ret
    lda ch3_id              ; 지금 울리는 효과음의 번호 = 우선순위
    sta sE
    ldy ch0_id
    cpy #$43                ; 음악 43h가 울릴 때 효과음 0Dh는
    bne :+
    cmp #$0D
    bne :+
    lda #$0B                ; 우선순위를 0Bh로 본다
    sta sE
:   ldy #1
    lda sC
    cmp sE                  ; 지금 것보다 번호가 작으면 무시
    bcc @ret
@set:
    sty sN
    lda sC                  ; 주소 표의 자리 = SND_TAB + 번호 x 2
    asl a
    clc
    adc #<SND_TAB
    sta sP
    lda #>SND_TAB
    adc #0
    sta sP+1
@l: lda #1                  ; 남은 틱 1: 다음 틱에 첫 명령을 읽는다
    sta CHB+$00,x
    sta CHB+$0E,x           ; 음악 모드로 시작
    lda sC
    sta CHB+$02,x
    lda (sP)                ; 채널마다 시퀀스가 하나씩 이어진다
    sta CHB+$03,x
    INCP
    lda (sP)
    sta CHB+$04,x
    INCP
    stz CHB+$0B,x           ; 반복, 비브라토, 리듬, 돌아갈 주소를 지운다
    stz CHB+$0F,x
    stz CHB+$10,x
    stz CHB+$19,x
    txa
    clc                     ; 다음 채널
    adc #$20
    tax
    dec sN
    bne @l
@ret:
    rts

; 사운드의 한 틱. 귀선마다 한 번 (초당 60번)
snd_tick:
    lda mixer
    sta psg+7
    stz restored
    lda resume              ; 되살리라는 요청이 있으면
    beq :+
    tii $2290, CHB, $60     ; 보관한 세 채널을 되돌린다
    stz resume
    stz savelock
    lda #1                  ; 이번 틱에는 PSG를 모두 다시 쓴다
    sta restored
:   lda fadenext            ; 페이드아웃 중이면 진행
    beq :+
    jsr fade_step
:   clx
    lda #1                  ; 채널 0 = PSG A
    sta sC
@l: stx sX
    lda CHB+$02,x           ; 쉬는 채널인가
    beq @idle
    jsr ch_step
    bra @n
@idle:
    lda sC
    cmp #7                  ; 효과음 채널은 쉬면 그만
    beq @n
    jsr end_or_return       ; 쉬는 음악 채널은 무음을 쓴다
@n: lda sX
    lsr a                   ; X / 16 = 0, 2, 4, 6
    lsr a
    lsr a
    lsr a
    clc
    adc #3
    sta sC                      ; C += 2
    lda sX
    clc
    adc #$20
    tax
    bpl @l                  ; 채널 0~3
    rts

; 채널 하나의 한 틱. X = 채널, sC = 1, 3, 5, 7
ch_step:
    lda CHB+$0E,x           ; 음악 모드인가
    beq :+
    jmp music_tick
:   stz CHB+$10,x           ; 효과음은 리듬 세트를 쓰지 않는다
    dec CHB+$00,x           ; 이 단계의 남은 틱
    beq read_cmd
    jmp refresh             ; 이어지는 동안은 되살린 틱에만 다시 쓴다
read_cmd:
    lda CHB+$03,x           ; 시퀀스의 읽기 위치
    sta sP
    lda CHB+$04,x
    sta sP+1
    lda (sP)
    cmp #$FE                ; FEh = 제어 명령, FFh = 끝
    bcc parse
    bne :+
    jmp cmd_FE
:   jmp end_or_return
parse:
    lda CHB+$0E,x
    beq parse_raw
    jmp parse_music

; 효과음과 타악의 한 단계: {20h~2Fh 믹서와 길이}, {10h~1Fh 노이즈 주기}, {음량 | 주기 상위, 주기 하위}
parse_raw:
    lda (sP)
    and #$F0
    cmp #$20                ; 2xh: 소리의 종류와 길이
    bne @noise
    lda (sP)
    sta CHB+$05,x           ; 믹서 비트
    INCP
    lda (sP)                ; 길이
    ldy CHB+$10,x           ; 타악이면 음의 길이를 덮지 않는다
    bne :+
    sta CHB+$01,x
:   sta CHB+$14,x
    INCP
    lda CHB+$05,x
    cmp #$20                ; 20h = 무음
    bne :+
    lda sP                      ; 무음 단계
    bne @d
    dec sP+1
@d: dec sP
    stz sB
    stz sD
    stz sE
    bra @store
:   and #$0C
    cmp #$08                    ; bit3만: 포락선 주기 두 바이트
    bne @noise
    lda (sP)                ; R12: 포락선 주기의 상위
    sta psg+12
    INCP
    lda (sP)                ; R11: 하위
    sta psg+11
    INCP
@noise:
    lda (sP)
    and #$F0
    cmp #$10                ; 1xh: 노이즈 주기
    bne @vol
    lda sC
    cmp #5                  ; 채널 C의 음악은
    bne :+
    lda ch3_id              ; 효과음이 울리면 노이즈를 건드리지 않는다
    bne @ns
:   lda (sP)
    and #$0F
    asl a                   ; x 2 = R6
    sta psg+6
@ns:
    INCP
@vol:
    lda (sP)
    and #$F0                ; 상위 4비트 = 음량
    sta sB
    eor (sP)                ; 하위 4비트 = 톤 주기의 상위
    sta sD
    stz sE
    lda CHB+$05,x
    and #3                  ; 노이즈만이면 톤 주기의 하위가 없다
    cmp #1
    beq @store
    INCP
    lda (sP)                ; 톤 주기의 하위
    sta sE
@store:
    lda CHB+$10,x           ; 타악은 위치를 +11h에 따로 둔다
    beq :+
    INCP
    lda sP
    sta CHB+$11,x
    lda sP+1
    sta CHB+$12,x
    bra @out
:   jsr set_ptr
@out:
    lda sE
    sta CHB+$15,x           ; 톤 주기
    lda sD
    sta CHB+$16,x
    jsr tone_gated
    lda sB
    lsr a
    lsr a
    lsr a
    lsr a
    sta CHB+$17,x           ; 음량
    lda CHB+$10,x
    beq :+
    lda CHB+$14,x
    sta CHB+$13,x           ; 타악: 이 단계의 길이
    jmp vol_gated
:   lda CHB+$01,x           ; 효과음: 단계의 길이를 남은 틱으로
    sta CHB+$00,x
    jmp vol_gated

; 음악 채널의 한 틱: 음의 길이, 타악, 비브라토, 감쇠
music_tick:
    dec CHB+$00,x           ; 음이 끝났으면 다음 음
    bne :+
    jmp read_cmd
:   lda snd_hold            ; 정지 중이면 시간만 간다
    beq :+
    rts
:   lda CHB+$10,x           ; 타악 채널인가
    beq :+
    jmp drum_tick
:   lda CHB+$0F,x
    and #4                  ; bit2 = 비브라토
    beq :+
    jsr vibrato
:   dec CHB+$0A,x           ; 감쇠 카운터
    lda CHB+$0A,x
    cmp CHB+$00,x           ; 남은 틱과 같아지면 줄이기를 쉬고
    bne @dec
    sta sE
    lda CHB+$0D,x           ; 릴리스 틱 안으로 들어오면 다시 줄인다
    cmp sE
    bcs @rel
    jmp refresh
@dec:
    dec CHB+$0A,x           ; 감쇠 중에는 한 틱에 2씩
@rel:
    lda CHB+$08,x           ; 음량을 1 내린다
    dec a
    bmi @ref                ; 이미 0
    sta CHB+$08,x
    sta CHB+$17,x
    jmp vol_gated
@ref:
    jmp refresh

; 비브라토: 10틱 기다린 뒤, 값의 상위 4비트 틱마다 주기를 하위 4비트만큼 더하고 뺀다
vibrato:
    lda CHB+$0F,x
    lsr a                   ; bit0 = 기다리기가 끝남
    bcs @on
    lda CHB+$1A,x
    inc a
    cmp #10
    bcc @st
    inc CHB+$0F,x           ; bit0을 켠다
    cla
@st:
    sta CHB+$1A,x
    rts
@on:
    lda CHB+$1C,x           ; 전환 간격
    lsr a
    lsr a
    lsr a
    lsr a
    sta sE
    lda CHB+$1A,x
    inc a
    cmp sE
    bcc @st
    lda CHB+$1C,x           ; 폭
    and #$0F
    sta sB
    lda CHB+$1B,x           ; 방향을 뒤집는다
    eor #$FF
    sta CHB+$1B,x
    bne @sub
    lda CHB+$15,x           ; 주기를 늘리거나
    clc
    adc sB
    sta CHB+$15,x
    bcc @w
    inc CHB+$16,x
    bra @w
@sub:
    lda CHB+$15,x           ; 줄인다
    sec
    sbc sB
    sta CHB+$15,x
    bcs @w
    dec CHB+$16,x
@w: jsr tone_gated          ; 바뀐 주기를 PSG에
    stz CHB+$1A,x
    rts

; 음악의 명령: Dx 박자 단위, Fx yz 음량과 감쇠, E0~E7 옥타브, E8 디튠, EC 비브라토, EF 끔, 그 밖의 Ex는 리듬 세트, 0x~Cx 음표
parse_music:
    lda (sP)
    and #$F0
    cmp #$D0                ; Dx: 박자 단위(틱)
    bne @f
    lda (sP)
    and #$0F
    sta CHB+$06,x
    INCP
@f: lda (sP)
    cmp #$F0                ; Fx: 시작 음량 = x + 1
    bcc @e
    and #$0F
    inc a
    sta CHB+$07,x
    INCP
    lda (sP)                ; 감쇠 시간 d와 릴리스 r
    lsr a
    lsr a
    lsr a
    lsr a
    sta CHB+$0C,x
    lda (sP)
    and #$0F
    sta CHB+$0D,x
    INCP
    lda (sP)
@e: cmp #$E0                ; Ex
    bcc @note
    and #$0F
    cmp #8                  ; E0~E7 = 옥타브
    bcc @oct
    beq @det                ; E8 = 디튠
    cmp #$0C
    beq @vib                ; EC = 비브라토
    cmp #$0F
    beq @off                ; EF = 비브라토, 디튠, 리듬을 끔
    INCP                        ; 리듬 세트
    lda (sP)
    sta CHB+$10,x
    bra @nx
@off:
    stz CHB+$0F,x
    stz CHB+$10,x
    INCP
    lda snd_hold            ; 정지 중이면 무음도 쓴다
    beq parse_music
    stz CHB+$05,x
    stz CHB+$17,x
    jsr vol_gated
    bra parse_music
@vib:
    lda CHB+$0F,x
    ora #4                  ; bit2 = 비브라토
    sta CHB+$0F,x
    INCP
    lda (sP)                ; 간격과 폭
    sta CHB+$1C,x
    bra @c
@det:
    lda CHB+$0F,x
    ora #8                  ; bit3 = 디튠 (주기 + 1)
    sta CHB+$0F,x
@c: INCP
    jmp parse_music
@oct:
    sta CHB+$09,x
@nx:INCP
    lda (sP)
@note:
    and #$0F                ; 하위 4비트 = 길이 - 1
    tay
    lda CHB+$06,x           ; 길이 = 박자 단위 x (n + 1)
    cpy #0
    beq :++
:   clc
    adc CHB+$06,x
    dey
    bne :-
:   sta CHB+$01,x
    lda (sP)                ; 상위 4비트 = 음
    lsr a
    lsr a
    lsr a
    lsr a
    sta sB
    jsr set_ptr
    lda CHB+$10,x           ; 리듬 세트가 있으면 타악
    bne drum_start
    lda sB
    cmp #12                 ; 12 = 쉼표
    bne :+
    jmp rest
:   lda CHB+$07,x           ; 시작 음량
    sta CHB+$08,x
    sta CHB+$17,x
    lda CHB+$0F,x
    and #$FE                ; 비브라토를 처음부터
    sta CHB+$0F,x
    stz CHB+$1A,x
    stz CHB+$1B,x
    lda CHB+$01,x           ; 음의 길이
    sta CHB+$00,x
    ldy snd_hold            ; 정지 중이면 소리는 내지 않는다
    beq :+
    rts
:   clc
    adc CHB+$0C,x           ; 감쇠 카운터 = d + 길이
    sta CHB+$0A,x
    ldy sB
    stz CHB+$16,x
    lda NOTE_TAB,y          ; 맨 아래 옥타브의 주기
    ldy CHB+$09,x           ; 옥타브 수만큼 두 배로
    beq :++
:   asl a
    rol CHB+$16,x
    dey
    bne :-
:   sta CHB+$15,x
    jsr tone_gated
    jmp vol_gated

drum_start:                     ; A = 리듬 세트, sB = 타악 번호
    asl a
    tay
    lda RHY_TAB,y           ; 세트의 주소
    sta sP
    lda RHY_TAB+1,y
    sta sP+1
    lda CHB+$01,x           ; 음의 길이
    sta CHB+$00,x
    lda snd_hold
    beq :+
    rts
:   lda sB
    asl a                   ; 타악 번호 x 2
    tay
    lda (sP),y
    pha
    iny
    lda (sP),y              ; 타악 단계의 주소
    sta sP+1
    sta CHB+$12,x
    pla
    sta sP
    sta CHB+$11,x
    jmp parse_raw           ; 첫 단계를 바로 읽는다

; 타악의 다음 단계로
drum_tick:
    dec CHB+$13,x           ; 이 단계의 남은 틱
    beq :+
    rts
:   lda CHB+$11,x
    sta sP
    lda CHB+$12,x
    sta sP+1
    lda (sP)
    cmp #$FF                ; FFh = 타악의 끝
    beq :+
    jmp parse_raw
:   stz CHB+$05,x           ; 남은 시간은 무음
    stz CHB+$17,x
    jmp vol_gated

; 쉼표: 주기와 음량을 0으로
rest:
    stz CHB+$15,x
    stz CHB+$16,x
    stz CHB+$17,x
    lda CHB+$01,x
    sta CHB+$00,x
    jsr tone_gated
    jmp vol_gated

; 시퀀스의 끝(FFh). 호출한 곳이 있으면 돌아가고, 없으면 채널을 쉰다
end_or_return:
    lda CHB+$19,x           ; 돌아갈 주소가 있는가
    beq @end
    sta CHB+$04,x
    lda CHB+$18,x
    sta CHB+$03,x
    stz CHB+$19,x
    lda #1                  ; 바로 이어서 읽는다
    sta CHB+$00,x
    jmp ch_step
@end:
    stz CHB+$02,x           ; 채널을 비운다
    stz CHB+$05,x
    stz CHB+$0B,x
    stz CHB+$10,x
    stz CHB+$15,x
    stz CHB+$16,x
    stz CHB+$17,x
    stz CHB+$1B,x
    lda sC
    cmp #7
    bcc vol_gated
    dec sC                      ; 효과음이 끝남: PSG C를 음악 채널 2에 돌려준다
    dec sC
    ldx #$40                ; 음악 채널 2
    lda #8                  ; 음량 8에서 이어 간다
    sta CHB+$17,x
    jsr write_tone
    bra write_vol

; 되살린 틱에만 주기와 음량을 다시 쓴다
refresh:
    lda restored
    bne :+
    rts
:   jsr tone_gated
    ; 아래로 이어진다
; 음량을 쓴다. PSG C는 효과음이 먼저다
vol_gated:
    lda sC
    cmp #5                  ; 채널 A, B는 그대로
    bcc write_vol
    bne :+                  ; 7 = 효과음 채널
    lda ch3_id              ; 채널 C의 음악: 효과음이 울리면 쓰지 않는다
    beq write_vol
    rts
:   lda ch3_id
    beq vg_ret
    dec sC                  ; 효과음은 PSG C(5)에 쓴다
    dec sC
write_vol:
    jsr set_mixer           ; 톤과 노이즈를 켜고 끈다
    lda CHB+$17,x
    sta sT
    lda CHB+$0E,x           ; 효과음은 페이드하지 않는다
    beq @raw
    lda fadeatt             ; 페이드로 뺄 양
    beq @raw
    lda sT
    sec
    sbc fadeatt
    bmi vg_ret
    sta sT
    lda CHB+$05,x           ; 포락선을 쓰는 음은 페이드하지 않는다
    and #8
    bne vg_ret
@raw:
    lda CHB+$05,x           ; bit3 = 포락선
    and #8
    beq @w
    lda CHB+$05,x           ; bit2 = 이미 시작한 포락선을 이어 쓴다
    and #4
    bne vg_ret
    lda sT                  ; R13 = 포락선 모양
    sta psg+13
    lda #1                  ; 포락선을 처음부터
    sta sEnvT
    lda #$10                ; 음량 대신 포락선을 쓴다는 표시
    sta sT
@w: lda sC                  ; 1, 3, 5 → 0, 1, 2
    lsr a
    tay
    lda sT
    sta psg+8+$2000,y       ; R8~R10
vg_ret:
    rts

; 톤 주기를 쓴다. 효과음과 겹치는 규칙은 vol_gated와 같다
tone_gated:
    lda sC
    cmp #5
    bcc write_tone
    bne :+
    lda ch3_id
    beq write_tone
    rts
:   lda ch3_id
    beq vg_ret
    dec sC
    dec sC
    jsr write_tone
    inc sC
    inc sC
    rts

write_tone:
    ldy sC
    lda CHB+$0F,x
    and #8                  ; 디튠이면 1을 더한다
    beq :+
    lda #1
:   clc
    adc CHB+$15,x
    sta psg-1+$2000,y       ; R0, R2, R4
    lda CHB+$16,x
    adc #0
    sta psg+$2000,y         ; R1, R3, R5
    lda CHB+$10,x
    ora #0
    bne @x
    lda CHB+$0E,x           ; 음악의 음표면
    beq @x
    lda #2                  ; 톤만 켠다
    sta CHB+$05,x
@x: rts

; 페이드아웃: 16틱마다 음량을 1씩 내리고, 9가 되면 정해 둔 소리를 낸다
fade_step:
    inc fadetick
    lda fadetick
    cmp #$10                ; 16틱마다
    bcc @x
    stz fadetick
    inc fadeatt
    lda fadeatt
    cmp #9                  ; 다 줄었는가
    bcc @x
    lda fadenext            ; 이어서 낼 소리
    stz fadenext
    stz fadetick
    stz fadeatt
    jmp snd_request
@x: rts

; 제어 명령 FEh: 00 = 음악과 효과음 형식 바꾸기, FF 주소 = 부르기, n 주소 = n번 되풀이
cmd_FE:
    INCP
    lda (sP)
    beq @mode
    inc a
    beq @call
    lda CHB+$0B,x
    inc a                   ; 반복 횟수
    cmp (sP)                ; 정한 수만큼 했으면 다음으로
    beq @done
    bmi :+
    dec a                   ; n이 아주 크면(82h 이상) 횟수를 늘리지 않아 끝없이 되풀이한다
:   sta CHB+$0B,x
    INCP                    ; 되풀이할 주소
    lda (sP)
    sta CHB+$03,x
    INCP
    lda (sP)
    sta CHB+$04,x
    bra @again
@done:
    INCP                    ; 주소를 건너뛴다
    INCP
    stz CHB+$0B,x
@next:
    jsr set_ptr
@again:                     ; 이번 틱에 이어서 읽도록
    inc CHB+$00,x
    jmp ch_step
@mode:
    lda CHB+$0E,x           ; 모드를 뒤집는다
    eor #1
    sta CHB+$0E,x
    bra @next
@call:
    INCP                    ; 부를 주소
    lda (sP)
    sta CHB+$03,x
    pha
    INCP
    lda (sP)
    sta CHB+$04,x
    INCP
    lda sP                  ; 돌아올 위치를 적어 둔다
    sta CHB+$18,x
    lda sP+1
    sta CHB+$19,x
    lda CHB+$04,x
    sta sP+1
    pla
    sta sP                  ; 부른 곳에서 바로 읽는다
    jmp parse

; 읽던 자리의 다음을 채널에 적는다
set_ptr:
    INCP
    lda sP
    sta CHB+$03,x
    lda sP+1
    sta CHB+$04,x
    rts

set_mixer:                      ; +05h bit0 = 노이즈, bit1 = 톤. 믹서는 1 = 끔
    ldy sC                  ; 1, 3, 5
    cpy #1
    beq :+
    dey                     ; 1, 2, 4 = 톤 비트
:   sty sT
    tya                     ; x 8 = 노이즈 비트
    asl a
    asl a
    asl a
    sta sTn                     ; 노이즈 비트
    ora sT
    ora mixer                   ; 둘 다 끈 뒤
    sta sD
    lda CHB+$05,x           ; 이 음이 쓰는 것
    lsr a
    bcc :+
    pha
    lda sD                  ; 노이즈를 켠다
    eor sTn
    sta sD
    pla
:   lsr a
    bcc :+
    lda sD                  ; 톤을 켠다
    eor sT
    sta sD
:   lda sD
    sta mixer               ; R7
    sta psg+7
    rts

; ---- 가상 PSG 레지스터 → PC 엔진 PSG
; 채널 0~2 = 톤 A~C (사각파, 주기는 그대로), 3 = 빠른 포락선(감쇠 톱니파), 4 = 노이즈
; AY의 음량 한 단계는 3dB, PC 엔진은 1.5dB라 두 배로 한다. 크기는 원본과 비슷하다(사용자가 openMSX와 들어 비교)
ENV_STEP = 621                  ; 1/60초에 나아가는 단계 x 256 = 1789772 / 60 / (16 x 300h). 느린 포락선은 이 주기 하나뿐이다
snd_out:
    lda sEnvT               ; 포락선을 새로 시작했는가
    beq @noenv
    stz sEnvT
    stz sEnvA               ; 처음(가장 큰 소리)부터
    stz sEnvA+1
    stz sEnvS
    lda psg+12              ; 주기의 상위가 0이 아니면 느린 포락선
    bne @noenv
    inc sEnvS                   ; 주기가 짧아 되풀이 자체가 소리로 들린다
@noenv:
    lda #15                 ; 음량 = 15 - 단계
    sec
    sbc sEnvA+1
    bcs :+
    cla
:   sta sEnvL
    lda sEnvA+1             ; 끝까지 내려갔으면 멈춘다
    cmp #15
    bcs :+
    lda sEnvA               ; 이번 프레임만큼 나아간다
    clc
    adc #<ENV_STEP
    sta sEnvA
    lda sEnvA+1
    adc #>ENV_STEP
    sta sEnvA+1
:   stz sNoi
    stz sN                      ; 포락선 소리를 쓰는가
    clx                     ; 톤 채널 셋
@ch:
    stx $0800               ; 채널 고르기
    lda psg+8,x             ; R8~R10
    and #$1F
    cmp #$10                ; 10h = 포락선
    bcc :+
    lda sEnvS               ; 빠른 포락선은 채널 3이 낸다
    beq @env
    inc sN
    bra @off
@env:
    lda sEnvL               ; 느린 포락선의 지금 음량
:   and #$0F
    beq @off
    asl a                   ; x 2 + 1
    inc a
    sta sT                      ; PC 엔진 음량
    lda psg+7
    and bitn,x
    bne @tone                   ; 노이즈 꺼짐
    lda psg+7               ; 톤도 켜져 있는가
    and bitt,x
    beq @both
    lda sT                  ; 노이즈만: 노이즈 채널이 낸다
    jsr @nmax
    bra @off
@both:                          ; 톤과 노이즈가 서로 끊는다(AND): 톤 -6dB, 노이즈 -3dB
    lda sT
    dec a
    dec a
    jsr @nmax
    lda sT
    sec
    sbc #4
    bcs :+
    cla
:   sta sT
@tone:
    lda psg+7               ; 톤이 꺼졌으면 소리 끔
    and bitt,x
    bne @off
    txa
    asl a
    tay
    lda psg+1+$2000,y       ; 톤 주기의 상위
    and #$0F
    sta sD
    bne :+
    lda psg+$2000,y
    cmp #5                      ; 22kHz보다 높은 톤은 들리지 않는다
    bcc @off
:   lda psg+$2000,y         ; 주기는 그대로 쓸 수 있다
    sta $0802
    lda sD
    sta $0803
    lda sT
    ora #$80                ; bit7 = 채널 켬
    sta $0804
    bra @n
@off:
    lda #$80                ; 음량 0
    sta $0804
@n: inx
    cpx #3
    bne @ch
    ; 포락선 소리: 한 번 도는 데 256 x 주기 cycle = 32샘플 x (주기 x 16)
    stx $0800               ; 채널 3
    lda #$80
    ldy sN
    beq @es                 ; 빠른 포락선을 쓰지 않으면 끔
    lda psg+11              ; 포락선 주기 x 16
    stz sT
    ldy #4
:   asl a
    rol sT
    dey
    bne :-
    sta $0802
    lda sT
    sta $0803
    lda #$80+27                 ; 톤 주기 0은 평균하면 절반 = -6dB
@es:
    sta $0804
    inx
    stx $0800               ; 채널 4 = 노이즈
    lda psg+6               ; 노이즈 주기 / 2
    lsr a
    and #$0F
    eor #$1F                    ; 간격 (31 - 값) x 64 = AY의 노이즈 주기 x 32
    ora #$80                ; bit7 = 노이즈 켬
    sta $0807
    lda sNoi                ; 노이즈를 쓰는 채널 가운데 가장 큰 음량
    ora #$80
    sta $0804
    rts
; 노이즈의 음량을 더 큰 쪽으로. A = 음량
@nmax:
    bmi :+
    cmp sNoi
    bcc :+
    sta sNoi
:   rts
bitt: .byte $01,$02,$04     ; R7의 톤 비트
bitn: .byte $08,$10,$20     ; R7의 노이즈 비트

snd_init:                       ; 파형을 넣고 모두 끈다
    stz $0800
    stz $0808                   ; LFO 끔
    stz $0809
    lda #$FF                ; 전체 음량 최대
    sta $0801
    ldx #5                  ; 채널 5부터 0까지
@c: stx $0800
    stz $0804
    stz $0807
    lda #$FF
    sta $0805               ; 좌우 모두 최대
    lda #$40                    ; 파형 위치를 처음으로
    sta $0804
    stz $0804
    cly
@w: lda saw,y               ; 채널 3은 톱니파
    cpx #3
    beq :+                  ; 나머지는 앞 절반 0, 뒤 절반 31의 사각파
    cla
    cpy #16
    bcs :+
    lda #31
:   sta $0806
    iny
    cpy #32
    bne @w
    lda #$80                ; 켠 채 음량 0
    sta $0804
    dex
    bpl @c
    lda #$B8                    ; 원본의 처음 값: 톤만 켬
    sta mixer
    sta psg+7
    rts
saw:                            ; 31 x 10^(-0.15 x 단계): 포락선 모양 8의 한 바퀴
    .byte 31,31,22,22,16,16,11,11,8,8,6,6,4,4,3,3,2,2,1,1,1,1,1,1,0,0,0,0,0,0,0,0
.ifndef TEST
.include "play/screens.inc"
; ---- 화면 코드 (물리 뱅크 8~11, $4000~$BFFF). 상태 기계와 창은 scrcode.s(원본에서 변환)가 맡고,
; 여기서는 그 밑의 그리기를 한다. 창이나 화면이 열려 있는 동안 배경 전체를 타일 1024개짜리 비트맵으로 쓴다.
.import s_state00_boot_seq, s_state01_title, s_state02_demo, s_state03_play_start, s_state04_stage_setup, s_state05_play
.import s_state06_rest_check, s_state07_game_over, s_state08_rest_inc, s_state10_pause, s_state12_ending, s_state13_key_F2
.import s_state14_key_F4, s_state15_key_F5, s_state17_key_F3, s_state18_message, s_state_post, s_demo_input_step
.import s_draw_text_list_scrolled, s_draw_char_scrolled, s_draw_text_run_scrolled
.export q_SNSMAT, q_WRTVDP, q_read_joy_and_keys, q_win_save, q_win_restore, q_hide_all_sprites, q_vdp_copy_logical_scrolled
.export q_vdp_copy_logical_scrolled_x, q_vdp_copy_rect, q_vdp_copy_rect_x, q_vdp_copy_rect_logical, q_vdp_copy_rect_logical_x
.export q_vdp_fill_rect, q_vdp_fill_rect_x, q_vdp_copy_rect_wrap_dy, q_vdp_copy_rect_wrap_dy_x, q_vdp_copy_rect_wrap_sy, q_vdp_copy_rect_wrap_sy_x
.export q_vdp_copy_logical_wrap_dy, q_vdp_copy_logical_wrap_dy_x, q_vdp_fill_rect_wrap_dy, q_vdp_fill_rect_wrap_dy_x
.export q_screen_disable, q_screen_enable, q_clear_page0_color_00, q_clear_page0_color_ff, q_palette_fade_begin
.export q_play_update, q_play_area_setup, q_area_load_keep_tiles, q_area_load_tiles_and_bgm, q_ram_clear, q_load_tiles_at_block, q_load_tiles_at_row
.export q_pause_menu, q_boot_logo_draw, q_demo_caption, q_password_keyboard, q_sprite_upload, q_sprite_script_run_banked

V_BMP  = $2000          ; 비트맵 타일 1024개 = $2000~$5FFF
V_SBAT = $0400          ; 창을 여는 동안 치워 둔 BAT
V_SRAM = $0900          ; 치워 둔 RAM $3000~$3CFF
bA     = $3C00          ; 원본 타일의 위쪽, 아래쪽
bB     = $3C20
bC     = $3C40          ; 오른쪽 이웃 타일
bS     = $3C60          ; 맞춰 놓은 원본
bD     = $3C80          ; 대상
bRow   = $3CA0          ; BAT 한 줄
g_state    = $2300          ; C100h: 게임 상태 번호
g_substate = $2301          ; C101h: 상태 안의 단계
g_flags    = $2302          ; C102h: bit0 = 데모 재생 중
g_frcnt    = $2303          ; C103h: 틱 수
g_fkey     = $2308          ; C108h: F1~F3
g_row7     = $2324          ; C124h: F4, F5

.segment "ZEROPAGE"
bOp:   .res 1           ; 0 그대로, 1 색 0은 투명, 2 XOR
bKind: .res 1           ; 0 시트, 1 채우기, 2 겹친 그림 칸
bCell: .res 1               ; 겹친 그림의 칸 번호
bOx:   .res 1               ; 원본 x가 타일 경계에서 어긋난 점 수
bOy:   .res 1               ; 원본 y의 어긋난 줄 수
bNC:   .res 1           ; 남은 열 - 1
bNC0:  .res 1               ; 열 수 - 1
bNR:   .res 1               ; 남은 행 - 1
bML:   .res 1               ; 첫 열에서 바꿀 점
bMR:   .res 1               ; 마지막 열에서 바꿀 점
bL0:   .res 1           ; 이 타일에서 바뀌는 줄
bL1:   .res 1               ; 바뀌는 마지막 줄
bLast: .res 1               ; 맨 아랫행의 마지막 줄
bTy:   .res 1               ; 대상 행
bTx:   .res 1               ; 대상 열
bSx:   .res 1               ; 원본 x
bSy:   .res 1               ; 원본 y
bM:    .res 1               ; 이 타일에서 바꿀 점
bT:    .res 1               ; 임시
bAL:   .res 1               ; 대상 타일의 VRAM 주소
bAH:   .res 1

.segment "OV_SYS"          ; $C000 창에 늘 있는 뱅크. 이 창을 바꾸지 않는 것만 둔다
; ---- 한 틱 (원본 4200h)
scr_tick:
    lda g_flags             ; 데모 중이면 기록된 입력을 먼저 넣는다
    lsr a
    bcc :+
    jsr s_demo_input_step
    lda g_flags
    lsr a                   ; 아직 데모 중인가 (버튼을 누르면 끝난다)
    bcc :+
    lda g_state             ; 데모 중에 창을 닫으면 상태 5가 된다: 데모로 되돌린다
    cmp #5
    bne :+
    lda #2
    sta g_state
    lda #1
    sta g_substate
:   inc g_frcnt
    lda g_flags             ; 데모 중이거나
    lsr a
    bcs @post
    lda g_state             ; 상태 0~2(부팅, 타이틀, 데모)면
    cmp #3
    bcc @post               ; 뒤처리까지 부른다
    jsr @go
    lda zPmGo               ; 일시정지 메뉴에서 고른 창: 플레이로 돌아온 그 틱에 바로 연다
    beq @no
    lda g_state
    cmp #5
    bne @no
    lda zPmGo
    sta g_state
    stz zPmGo
@no:rts
@post:
    jsr @go
    jmp s_state_post
@go:
    lda g_substate          ; 원본처럼 B = 단계, C = 상태를 넘긴다
    sta zB0
    lda g_state
    sta zC0
    asl a                   ; 상태 번호 x 2로 분기
    tax
    jmp (states,x)
state_nop:
    rts
; 게임 상태 0~18의 처리기. 9, 11, 16은 쓰지 않는 번호
states:
    .addr s_state00_boot_seq, s_state01_title, s_state02_demo, s_state03_play_start, s_state04_stage_setup, s_state05_play
    .addr s_state06_rest_check, s_state07_game_over, s_state08_rest_inc, state_nop, s_state10_pause, state_nop, s_state12_ending
    .addr s_state13_key_F2, s_state14_key_F4, s_state15_key_F5, state_nop, s_state17_key_F3, s_state18_message

; ---- 커널로 넘기는 것
q_play_update:              jmp k_play_update
q_play_area_setup:          lda #1 ; 1 = 처음부터
                            bra area_go
q_area_load_tiles_and_bgm:  lda #2 ; 2 = 그룹이 바뀜
                            bra area_go
q_area_load_keep_tiles:     cla ; 0 = 타일은 그대로
area_go:                    jmp k_area_load
; PC 엔진에서는 할 일이 없는 것: 스프라이트 그림은 구역을 읽을 때 모두 올리고, 창 밑의 저장은 q_win_save가 한다
q_sprite_upload:
q_vdp_copy_rect_wrap_sy:
q_vdp_copy_rect_wrap_sy_x:
    rts
q_SNSMAT:                   ; 행 8: bit1 = HOME(SELECT). 0 = 눌림. RETURN(음소거)은 쓰지 않는다
    cmp #8                  ; 행 8만 쓴다
    bne @n
    lda zPad
    and #$40
    beq @n
    lda #$FD                ; bit1만 0
    rts
@n: lda #$FF
    rts
q_read_joy_and_keys:        ; 타이틀과 데모에서 보는 실제 입력. RUN도 버튼으로 친다
    jmp pad_bits
q_WRTVDP:                   ; R#7 = 테두리 색만 쓴다
    lda zC0                 ; 레지스터 번호
    cmp #7
    bne @x
    lda zB0                 ; 값의 아래 4비트 = 색
    and #15
    sta zBord
    tax
    lda #1                  ; 그 색을 다음 귀선에 다시 올려 테두리에도 쓰게 한다
    sta zPalF,x
    sta zPalN
@x: rts
q_hide_all_sprites:
    ldx #124                ; 32장의 Y를
    lda #$E0                ; 화면 밖으로
@l: sta sat,x
    dex
    dex
    dex
    dex
    bpl @l
    rts
; 타일 스크립트 대신 그림 시트를 고른다. HL = 시트 번호 (tools/phase5_cfg.py의 values)
q_load_tiles_at_block:
q_load_tiles_at_row:
    lda zL0
    sta zSheet
    rts
q_screen_disable:
    jmp screen_disable
q_screen_enable:
    ldy #$C8                ; 배경, 스프라이트, 귀선 인터럽트
    lda zMode               ; 1 = 비트맵만 쓰는 화면
    cmp #1
    bne set_cr
    ldy #$88                ; 배경과 귀선 인터럽트
; Y = VDC의 제어 레지스터(CR)에 쓸 값
set_cr:
    php
    sei
    st0 #5
    sty a:$0002
    st2 #0
    st0 #2
    plp
    rts
q_palette_fade_begin:       ; 지금 팔레트를 원본 형식 {빨강 << 4 | 파랑, 초록}으로
    clx
@l: lda zPal,x              ; 파랑 3비트
    and #7
    sta bT
    lda zPal+1,x            ; 초록의 맨 윗비트를 캐리로
    lsr a
    lda zPal,x
    ror a                   ; 초록 맨 윗비트를 끌어온다: G2 G1 G0 R2 R1 R0 B2 B1
    pha
    asl a                   ; 빨강을 bit4~6으로
    asl a
    and #$70
    ora bT
    sta $2500,x             ; g_fade_palette_now
    pla
    lsr a                   ; 초록을 아래로
    lsr a
    lsr a
    lsr a
    lsr a
    sta $2501,x
    inx
    inx
    cpx #32                 ; 16색
    bne @l
    lda #$80
    sta $24B0               ; g_fade_counter
    rts
q_boot_logo_draw:           ; 시트 7에 조립해 둔 로고
    lda #7
    sta zSheet
    rts
q_ram_clear:                ; 새 게임: C155h부터 끝까지 0
    stz $2355               ; $2355부터
    tii $2355, $2356, $1CA9 ; 1CA9h바이트를 0으로
    stz zNd                 ; 겹친 그림과 바꿀 칸의 목록도 비운다
    stz zNt
    rts

; ---- 화면 전체를 비트맵으로
q_clear_page0_color_00:
    cla
    bra clear_all
; 화면을 색 0이나 15로 지우고 비트맵 모드로 들어간다
q_clear_page0_color_ff:
    lda #15
clear_all:
    jsr fill_src            ; 색으로 찬 타일을 만든다
    lda zWin                ; 창이 열린 채로 넘어왔으면 치워 둔 RAM을 되돌릴 일이 없다
    stz zWin
    stz scroll_fin          ; 스크롤을 0으로
    stz vscroll
    ldy #$08                ; 화면을 끄고 지운다
    jsr set_cr
    lda #2
    ldx g_state             ; 엔딩은 스프라이트도 쓴다
    cpx #12
    beq :+
    lda #1
:   sta zMode               ; 1 비트맵, 2 비트맵과 스프라이트
    jsr bmp_bat             ; 배경 지도를 비트맵 타일로
    php
    sei
    VREG 0, V_BMP
    st0 #2
    plp
    ldx #0                  ; 256 x 4 = 1024타일
    ldy #4
@l: tia bS, $0002, 32
    dex
    bne @l
    dey
    bne @l
    php
    sei
    VREG 8, 0               ; BYR = 0
    st0 #2
    plp
    rts
bmp_bat:                    ; BAT의 n번 칸 = 비트맵 타일 n
    php
    sei
    VREG 0, 0
    st0 #2
    clx
    ldy #>(V_BMP >> 4)      ; 타일 번호의 상위
@b: stx a:$0002
    sty a:$0003
    inx
    bne @b
    iny
    cpy #>(V_BMP >> 4)+4    ; 4 x 256칸
    bne @b
    plp
    rts

.segment "SCRCODE"
; ---- 창 열기: 지금 화면을 비트맵으로 옮긴다
q_win_save:
    lda zMode               ; 이미 비트맵 화면이면 그대로
    beq :+
    rts
:   inc a                   ; 스프라이트 표에 배경 그림만 남긴다
    sta zHide
    sta zReady              ; 다음 귀선에 표를 만들게 하고
@w: lda zReady              ; 끝나기를 기다린다
    bne @w
    lda zFrame
@w2:cmp zFrame              ; 표가 VDC로 넘어갈 때까지
    beq @w2
    stz zHide
    php
    sei
    VREG 0, V_SRAM          ; 플레이 RAM의 뒷부분을 VRAM에 치우고 작업 공간으로 쓴다
    st0 #2
    tia $3000, $0002, $0D00
    plp
    lda #1
    sta zWin
    stz zKb                 ; 가상 키보드와 메뉴를 새로 그리게
    tma #$40
    pha
    lda #$E3                ; tia
    sta zTia
    lda #2
    sta zTia+3
    stz zTia+4
    lda #32
    sta zTia+5
    stz zTia+6
    lda #$60
    sta zTia+7
    stz bTy                 ; 첫 행부터
@row:
    lda bTy                 ; BAT 한 줄을 읽어 옆에 치워 두고
    jsr row_addr
    jsr set_marr
    tai $0002, bRow, 64
    lda bTy
    jsr row_addr
    ora #>V_SBAT
    jsr set_mawr
    tia bRow, $0002, 64     ; 치워 둔 BAT에 쓴다
    lda bTy                 ; 그 타일들을 비트맵의 같은 자리로 복사한다
    asl a                   ; 행 x 512 = 비트맵의 그 행
    adc #>V_BMP
    ldx #0
    jsr set_mawr
    stz bTx
@col:
    ldx bTx                 ; BAT 값
    lda bRow,x
    ldy bRow+1,x
    jsr bg_tile_ptr         ; 타일 그림이 있는 곳
    jsr $2000+zTia          ; 비트맵의 다음 타일로 복사
    inc bTx
    inc bTx
    lda bTx
    cmp #64                 ; 32칸 x 2바이트
    bne @col
    inc bTy
    lda bTy
    cmp #32                 ; 32행
    bne @row
    pla
    tam #$40
    lda #1
    sta zMode               ; 이제 비트맵 화면
    clx                     ; 겹쳐 그린 그림을 굽는다
@dc:                        ; 플레이 중 스프라이트로 그리던 조각을 비트맵에 그려 넣는다
    cpx zNd
    beq @end
    phx
    stz zV
    stz zV+1
    lda dc_x,x              ; 대상 x, y, 폭, 높이
    sta zV+2
    lda dc_y,x
    sta zV+3
    lda dc_w,x
    sta zV+4
    lda dc_h,x
    sta zV+5
    lda dc_cel,x
    bmi @f                  ; 80h 이상 = 색으로 채우기
    sta bCell
    lda #2                  ; 그림 칸에서
    sta bKind
    lda #1                  ; 색 0은 투명
    sta bOp
    jsr blit
    bra @n
@f: lda #15                 ; 색 15로 채운다
    jsr fill_src
    jsr fill_go
@n: plx
    inx
    bra @dc
@end:
    jsr bmp_bat             ; 배경 지도를 비트맵으로 바꾸고
    ldy #$88                ; 스프라이트를 끈다
    jmp set_cr

row_addr:                   ; A = 행 → A:X = 행 x 32
    stz bT
    lsr a                   ; A:bT를 세 번 밀어 행 x 32
    ror bT
    lsr a
    ror bT
    lsr a
    ror bT
    ldx bT
    rts
set_marr:                   ; A:X = VRAM 읽기 주소
    php
    sei
    st0 #1
    stx a:$0002
    sta a:$0003
    st0 #2
    plp
    rts
; A:X = VRAM 쓰기 주소
set_mawr:
    php
    sei
    st0 #0
    stx a:$0002
    sta a:$0003
    st0 #2
    plp
    rts
bg_tile_ptr:                ; BAT 값 Y:A의 그림 주소를 zTia에, 뱅크를 $C000에
    pha
    phy
    lda g_group             ; 그림 묶음 번호
    ldx g_area              ; 보스 구역은 구역마다 그룹이 따로 있다
    cpx #18
    bcc :+
    txa
    sbc #12
:   sta bT
    asl a                   ; 묶음마다 3뱅크
    adc bT
    adc #GROUP0
    ply
    cpy #>(V_EXTRA >> 4)    ; 부서진 지형 타일인가
    beq @ex
    tam #$40                ; 배경 타일 뱅크
    pla
    sta zTia+1
    lda #$C0 >> 5           ; 아래에서 다섯 번 밀면 $C000 + 번호 x 32
    bra @s
@ex:
    clc
    adc #2                  ; 셋째 뱅크의 $D000에 있다
    tam #$40
    pla
    sta zTia+1
    lda #$D0 >> 5
@s: ldx #5                  ; 번호 x 32
@l: asl zTia+1
    rol a
    dex
    bne @l
    sta zTia+2
    rts

.segment "OV_SYS"
; ---- 창 닫기
q_win_restore:
    lda zWin                ; 창을 연 적이 없으면 할 일 없음
    bne :+
    rts
:   stz bTy                 ; BAT을 되돌리면 원래 배경이 바로 보인다
@row:
    lda bTy
    jsr row_addr
    ora #>V_SBAT            ; 치워 둔 BAT에서 읽어
    jsr set_marr
    tai $0002, bRow, 64
    lda bTy
    jsr row_addr
    jsr set_mawr
    tia bRow, $0002, 64     ; 제자리에 쓴다
    inc bTy
    lda bTy
    cmp #32
    bne @row
    ldy #$C8                ; 표에는 겹쳐 그린 그림만 들어 있다
    jsr set_cr
    jmp k_win_close         ; 스프라이트 그림과 RAM을 되돌린다 (play.s)

.segment "OV_SYS"
; ---- 원본의 VDP 명령
q_vdp_copy_rect:
q_vdp_copy_rect_wrap_dy:
    jsr args0
    bra copy
q_vdp_copy_rect_x:
q_vdp_copy_rect_wrap_dy_x:
    jsr args1
copy:
    and #$0C                ; 대상이 페이지 1인 복사는 시트에 이미 들어 있다
    bne copy_x
    rmb0 zV                 ; 고속 명령(HMMM, HMMV)은 x와 폭의 맨 아랫비트를 버린다
    rmb0 zV+2
    rmb0 zV+4
    stz bOp                 ; 그대로 덮기
    stz bKind               ; 시트에서
    jmp blit
copy_x:
    rts
; 화면 좌표로 받는 논리 복사: 스크롤을 더해 VRAM 줄로 바꾼다
q_vdp_copy_logical_scrolled:
    jsr args0
    bra lsc
q_vdp_copy_logical_scrolled_x:
    jsr args1
lsc:
    tax                     ; 연산 종류를 보관
    lda zV+3
    clc
    adc vscroll
    sta zV+3
    txa
    bra logic
q_vdp_copy_rect_logical:
q_vdp_copy_logical_wrap_dy:
    jsr args0
    bra logic
q_vdp_copy_rect_logical_x:
q_vdp_copy_logical_wrap_dy_x:
    jsr args1
logic:
    and #$0F                ; 연산 종류
    cmp #3                  ; 3 = XOR
    beq :+
    lda #1                  ; 나머지는 모두 투명 복사로 친다
    bra @g
:   lda #2
@g: sta bOp
    stz bKind
    jmp blit
q_vdp_fill_rect:            ; HL = 대상, D = 페이지, BC = 크기, A = 색 두 점
q_vdp_fill_rect_wrap_dy:
    ldx zD0                 ; 페이지 0이 아니면 보이지 않는 곳이다
    bne copy_x
    jsr args0
    bra fil
q_vdp_fill_rect_x:
q_vdp_fill_rect_wrap_dy_x:
    ldx zD1
    bne copy_x
    jsr args1
fil:
    ldx zV                  ; 채우기의 대상은 HL로 온다
    stx zV+2
    ldx zV+1
    stx zV+3
    rmb0 zV+2
    rmb0 zV+4
    jsr fill_src
fill_go:
    stz bOp
    lda #1                  ; 채우기
    sta bKind
    jmp blit
fill_src:                   ; 색 A로 찬 타일을 bS에. A 파괴
    and #15
    sta bT                  ; 색의 비트마다 판 하나를 00h나 FFh로
    ldx #14
@l: cla
    bbr0 bT, :+
    dec a
:   sta bS,x
    cla
    bbr1 bT, :+
    dec a
:   sta bS+1,x
    cla
    bbr2 bT, :+
    dec a
:   sta bS+16,x
    cla
    bbr3 bT, :+
    dec a
:   sta bS+17,x
    dex
    dex
    bpl @l
    rts

.segment "SCRCODE"
; ---- 사각형 복사. zV = 원본 x y, 대상 x y, 폭, 높이 (0 = 256). 대상의 8x8 칸마다 한 번씩 처리한다
maskl: .byte $FF,$7F,$3F,$1F,$0F,$07,$03,$01 ; 첫 열: 왼쪽 n점을 뺀 나머지
maskr: .byte $80,$C0,$E0,$F0,$F8,$FC,$FE,$FF ; 마지막 열: 왼쪽부터 n + 1점
blit:
    lda zMode               ; 플레이 화면이면 그리지 않는다
    bne :+
    rts
:   tma #$40
    pha
    lda #$73                ; tii 원본, 대상, 32 / rts
    sta zTia
    lda #32
    sta zTia+5
    stz zTia+6
    lda #$60
    sta zTia+7
    lda zV+2                ; 대상 x의 어긋난 점 수
    and #7
    sta bT
    tax
    lda maskl,x
    sta bML
    lda zV
    sec
    sbc bT
    sta zV                  ; 원본 x = 첫 칸의 왼쪽 끝에 해당하는 점
    and #7
    sta bOx
    lda zV+4                ; 폭 - 1 + 어긋난 점 = 마지막 점
    dec a
    clc
    adc bT
    tax
    ror a                   ; /8 = 열 수 - 1 (캐리까지 9비트)
    lsr a
    lsr a
    sta bNC0
    txa
    and #7
    tax
    lda maskr,x             ; 마지막 열에서 남길 점
    sta bMR
    lda zV+2
    lsr a
    lsr a
    lsr a
    sta zV+2                ; 대상 열
    clc
    adc bNC0
    cmp #32
    bcc :+
    lda #31                 ; 오른쪽 끝을 넘는 부분은 자른다
    sec
    sbc zV+2
    sta bNC0
    lda #$FF
    sta bMR
:   lda zV+3                ; 세로도 같은 방법으로
    and #7
    sta bL0
    lda zV+1                ; 원본 y도 첫 타일의 윗줄에 맞춘다
    sec
    sbc bL0
    sta bSy
    and #7
    sta bOy
    lda zV+5
    dec a
    clc
    adc bL0
    tax
    ror a
    lsr a
    lsr a
    sta bNR
    txa
    and #7
    sta bLast
    lda zV+3                ; 대상 행
    lsr a
    lsr a
    lsr a
    sta bTy
@row:
    lda #7                  ; 가운데 행은 7줄까지
    ldx bNR
    bne :+                  ; 마지막 행이면
    lda bLast
:   sta bL1
    lda zV                  ; 행마다 왼쪽 끝부터
    sta bSx
    lda zV+2
    sta bTx
    lda bNC0
    sta bNC
    lda bML                 ; 첫 열의 점
@col:
    ldx bNC                 ; 마지막 열이면
    bne :+
    and bMR                 ; 오른쪽 점도 제한
:   sta bM
    lda bTx                 ; VRAM 주소 = V_BMP + 행 x 512 + 열 x 16
    asl a
    asl a
    asl a
    asl a
    sta bAL
    lda bTy
    rol a
    clc
    adc #>V_BMP
    sta bAH
    jsr blit_tile
    inc bTx
    lda bSx
    clc                     ; 원본은 8점씩 오른쪽
    adc #8
    sta bSx
    lda #$FF                ; 가운데 열은 모든 점
    dec bNC
    bpl @col
    lda bSy
    clc                     ; 원본 8줄 아래
    adc #8
    sta bSy
    lda bTy
    inc a
    and #31                 ; 세로는 32행에서 돈다
    sta bTy
    stz bL0                 ; 둘째 행부터는 첫 줄부터
    dec bNR
    bpl @row
    pla
    tam #$40
    rts

; 대상 타일 하나를 만든다: 원본을 bS에 맞추고, 필요하면 대상과 섞어 VRAM에 쓴다
blit_tile:
    lda bKind               ; 채우기면 bS가 이미 준비됨
    cmp #1
    beq @have
    lda bOx                 ; 원본이 타일 경계에 맞으면
    ora bOy
    bne @part
    lda bSx                 ; 타일 하나를 그대로 읽는다
    ldy bSy
    ldx #<bS
    jsr fetch
    bra @have
@part:
    ldy bSy                 ; 위쪽 타일 (가로로 민 것)
    ldx #<bA
    jsr fetch_x
    lda bOy                 ; 세로도 어긋났으면
    beq @one
    lda bSy                 ; 아래쪽 타일도
    clc
    adc #8
    tay
    ldx #<bB
    jsr fetch_x
@one:
    lda bOy                 ; 위쪽 타일의 bOy줄부터
    asl a
    tax
    cly
@u: lda bA,x                ; bS의 처음으로
    sta bS,y
    lda bA+16,x
    sta bS+16,y
    iny
    inx
    cpx #16
    bne @u
    clx                     ; 모자란 줄은 아래쪽 타일의 윗부분으로
@d: cpy #16
    beq @have
    lda bB,x
    sta bS,y
    lda bB+16,x
    sta bS+16,y
    iny
    inx
    bra @d
@have:
    lda bOp                 ; 가득 찬 칸이면 그대로 쓴다
    ora bL0
    bne @mix
    lda bM                  ; 점이 모두 바뀌고
    and #$FF
    cmp #$FF
    bne @mix
    lda bL1                 ; 여덟 줄 모두면 읽을 필요가 없다
    cmp #7
    bne @mix
    ldx bAL
    lda bAH
    php                     ; VRAM에 바로 쓴다
    sei
    st0 #0
    stx a:$0002
    sta a:$0003
    st0 #2
    tia bS, $0002, 32
    plp
    rts
@mix:
    ldx bAL                 ; 섞기: 지금 그림을 읽어 온다
    lda bAH
    php
    sei
    st0 #1
    stx a:$0002
    sta a:$0003
    st0 #2
    tai $0002, bD, 32
    plp
    lda bL0
@line:                      ; 바뀌는 줄마다
    asl a
    tax
    lda bM                  ; 바꿀 점
    ldy bOp
    beq @m
    lda bS,x                ; 투명 복사: 네 판을 OR한 것 = 색이 0이 아닌 점
    ora bS+1,x
    ora bS+16,x
    ora bS+17,x
    and bM
    beq @next
@m: sta bT
    cpy #2
    beq @xor
    ; d ^= (d ^ s) & m
.repeat 2, p                ; 판 네 장 (2바이트씩 두 묶음)
.repeat 2, q
    lda bS+16*p+q,x
    eor bD+16*p+q,x
    and bT
    eor bD+16*p+q,x
    sta bD+16*p+q,x
.endrepeat
.endrepeat
    bra @next
@xor:
.repeat 2, p
.repeat 2, q
    lda bS+16*p+q,x
    and bT
    eor bD+16*p+q,x
    sta bD+16*p+q,x
.endrepeat
.endrepeat
@next:
    txa                     ; X / 2 = 줄 번호
    lsr a
    cmp bL1
    inc a
    bcs *+5
    jmp @line
    ldx bAL                 ; 섞은 타일을 다시 쓴다
    lda bAH
    php
    sei
    st0 #0
    stx a:$0002
    sta a:$0003
    st0 #2
    tia bD, $0002, 32
    plp
    rts

fetch_x:                    ; 가로로 어긋난 타일: 왼쪽과 오른쪽 타일을 bOx만큼 밀어 X에. Y = 원본 줄
    phx
    phy
    lda bSx                 ; 왼쪽 타일
    jsr fetch
    ply
    plx
    lda bOx                 ; 어긋나지 않았으면 그대로
    beq @x
    phx
    lda bSx                 ; 오른쪽 이웃
    clc
    adc #8
    ldx #<bC
    jsr fetch
    plx
    cly
@l: lda bC,y                ; 오른쪽 타일의 바이트를
    sta bT
    lda bA,x                ; X = 0 또는 32
    phy
    ldy bOx
@s: asl bT                  ; bOx점만큼 왼쪽으로 민다
    rol a
    dey
    bne @s
    ply
    sta bA,x
    inx
    iny
    cpy #32                 ; 32바이트 모두
    bne @l
@x: rts

fetch:                      ; 원본 (A, Y)가 든 8x8 타일을 bA+X에 (X = 낮은 주소)
    stx zTia+3              ; 받을 주소
    ldx #>bA
    stx zTia+4
    ldx bKind               ; 겹친 그림이면 따로
    bne fetch_cell
    lsr a                   ; 열 x 2
    lsr a
    and #$3E
    sta zPtr
    tya                     ; 행 x 64의 하위
    asl a
    asl a
    asl a
    and #$C0
    ora zPtr
    sta zPtr                ; 색인 주소 = $C000 + (시트 & 3) x 800h + 칸 x 2
    lda zSheet
    and #3
    asl a
    asl a
    asl a
    ora #$C0
    sta zPtr+1
    tya                     ; 행 x 64의 상위
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    ora zPtr+1
    sta zPtr+1
    lda zSheet              ; 시트 4개마다 뱅크 하나
    lsr a
    lsr a
    clc
    adc #SHEETBANK
    tam #$40
    ldy #1
    lda (zPtr),y            ; 타일 번호의 상위
    tax
    lda (zPtr)              ; 하위
    stz zTia+1              ; 번호 x 32 → 뱅크 안의 주소
    lsr a
    ror zTia+1
    lsr a
    ror zTia+1
    lsr a
    ror zTia+1
    ora #$C0
    sta zTia+2
    txa                     ; 번호의 상위 = 뱅크 (256개마다)
    clc
    adc #TILEBANK
    tam #$40
    jmp $2000+zTia          ; 32바이트를 가져오고 돌아간다

fetch_cell:                 ; 겹친 그림: 16x16 스프라이트 칸의 4분의 1을 타일 형식으로. A = x, Y = y (0~31)
    tax                     ; x를 보관
    lda #1
    sta bT                  ; 왼쪽 절반 = 상위 바이트
    txa                     ; x의 bit3 = 칸의 오른쪽 절반
    and #8
    beq :+
    stz bT
:   tya                     ; 칸 = bCell + (y >> 4) x 2 + (x >> 4)
    and #$10
    lsr a
    lsr a
    lsr a
    clc
    adc bCell
    cpx #$10
    adc #0                  ; x >= 16이면 +1 (cpx의 캐리)
    pha                     ; 칸 번호
    asl a                   ; 칸 / 64 = 그림 묶음 안의 뱅크
    rol a
    rol a
    and #3
    sta zPtr
    lda g_group             ; 그림 묶음의 뱅크
    ldx g_area
    cpx #18
    bcc :+
    txa
    sbc #12
:   sta zPtr+1
    asl a
    adc zPtr+1
    adc #GROUP0+1           ; 묶음의 둘째 뱅크부터가 그림 칸
    adc zPtr
    tam #$40
    pla
    and #$3F                ; 뱅크 안의 번호 x 128
    lsr a
    ora #$C0
    sta zPtr+1
    cla
    ror a
    ora bT                  ; 왼쪽, 오른쪽 절반의 바이트
    sta zPtr
    tya
    and #8                  ; 아래 절반이면 8줄 아래
    asl a
    ora zPtr
    sta zPtr
    lda zTia+3              ; bA에서의 자리
    tax
    ldy #0
@l: lda (zPtr),y            ; 판 0~3은 32바이트 간격
    sta bA,x
    phy
    tya
    ora #32
    tay
    lda (zPtr),y
    sta bA+1,x              ; 판 1
    tya
    clc
    adc #32
    tay
    lda (zPtr),y
    sta bA+16,x             ; 판 2
    tya
    adc #32
    tay
    lda (zPtr),y
    sta bA+17,x             ; 판 3
    ply
    iny
    iny
    inx
    inx                     ; 한 줄에 2바이트
    cpy #16                 ; 8줄
    bne @l
    rts

.segment "OV_SYS"
; ---- 데모 자막: 게임을 멈추고 글자를 스프라이트로 얹는다. HL = 글, D = x, E = y (화면). 원본은 2초쯤 기다린다
; 자막 글자를 그릴 스프라이트 그림의 자리
V_CAP = $3400
q_demo_caption:
    php
    sei
    VREG 0, V_CAP           ; 16x16 칸 8개를 지운다
    st0 #2
    ldy #2
    clx
:   st1 #0
    st2 #0
    dex
    bne :-
    dey
    bne :-
    plp
    php                     ; 작업 칸 bS, bD는 적 탄 배열의 끝이다. 치워 두었다가 되돌린다
    sei
    VREG 0, V_SRAM
    st0 #2
    plp
    tia bS, $0002, 64
    stz bTx                 ; 글자 칸 (0~15)
@ch:
    lda (zHL0)              ; 글자 하나
    inc zL0
    bne :+
    inc zH0
:   cmp #$FF                ; 끝
    beq @show
    cmp #$FD                ; FDh = 자리 옮기기
    bne @glyph
    lda (zHL0)              ; 옆으로 dx, 아래로 dy(늘 0)
    lsr a                   ; dx / 8 = 건너뛸 글자 수
    lsr a
    lsr a
    clc
    adc bTx
    sta bTx
    lda zL0                 ; 인자 두 바이트를 건너뜀
    clc
    adc #2
    sta zL0
    bcc @ch
    inc zH0
    bra @ch
@glyph:
    jsr cap_glyph           ; 글자 모양을 bD에
    lda bTx
    tax                     ; 칸 x 40h, 오른쪽 절반이면 하위 바이트
    lsr a
    lsr a
    lsr a
    clc
    adc #>V_CAP
    sta bAH
    txa
    lsr a
    lsr a
    ror a
    ror a
    and #$C0
    sta bAL
    cly
@r: ldx bAL
    lda bAH                 ; 지금 값을 읽어 다른 절반을 지킨다
    jsr set_marr2
    lda a:$0002
    sta bT
    lda a:$0003
    sta bM
    ldx bAL
    lda bAH
    php
    sei
    st0 #0
    stx a:$0002
    sta a:$0003
    st0 #2
    lda bD,y                ; 이 줄의 모양
    bbr0 bTx, @hi           ; 짝수 번째 글자 = 칸의 왼쪽 = 상위 바이트
    sta a:$0002
    lda bM
    bra @w
@hi:
    ldx bT
    stx a:$0002
@w: sta a:$0003
    plp
    inc bAL
    iny
    cpy #8
    bne @r
    inc bTx                 ; 다음 글자
    jmp @ch
@show:
    ldx #<V_SRAM
    lda #>V_SRAM
    jsr set_marr2
    tai $0002, bS, 64       ; 빌린 작업 칸을 되돌린다
    php
    sei
    VREG 0, V_SATB+56*4     ; 스프라이트 표의 마지막 8칸
    st0 #2
    clx
@s: lda zE0                 ; y
    clc
    adc #64
    sta a:$0002
    cla
    adc #0
    sta a:$0003
    txa                     ; 칸마다 16점 오른쪽
    asl a
    asl a
    asl a
    asl a
    clc
    adc zD0
    bcs @o                  ; 화면 오른쪽 밖
    adc #32
    sta a:$0002
    cla
    adc #0
    sta a:$0003
    bra @p
@o: st1 #0
    st2 #0
@p: txa
    asl a
    adc #<(V_CAP >> 5)      ; 그림 번호
    sta a:$0002
    st2 #>(V_CAP >> 5)
    lda palmap+12           ; 색 12의 팔레트
    ora #$80
    sta a:$0002
    st2 #0
    inx
    cpx #8                  ; 8칸
    bne @s
    plp
    stz zFrame
; 110프레임 동안 보여 준다. 버튼을 누르면 바로 끝낸다
@wait:
    lda zFrame
:   cmp zFrame
    beq :-
    jsr read_pad
    lda zPadN
    and #$B0                ; I, II, RUN
    bne @end
    lda zFrame              ; 지난 프레임 수
    cmp #110
    bcc @wait
@end:
    php                     ; 자막의 스프라이트를 지운다
    sei
    VREG 0, V_SATB+56*4
    st0 #2
    ldx #32
:   st1 #0
    st2 #0
    dex
    bne :-
    plp
    lda #2                  ; 틱 사이의 간격을 맞춘다
    sta zFrame
    rts
; A:X = VRAM 읽기 주소 (이 뱅크에서 쓰는 사본)
set_marr2:
    php
    sei
    st0 #1
    stx a:$0002
    sta a:$0003
    st0 #2
    plp
    rts

; ---- 엔딩의 스프라이트 그림을 비트맵 뒤의 VRAM에
q_sprite_script_run_banked:
    jsr load_end_spr
    ldx #15                 ; 색마다 스프라이트 팔레트를 하나씩 쓴다
    lda #1
:   sta zPalF,x             ; 모든 색을 다시 올린다
    dex
    bpl :-
    sta zPalN
    ldy #$C8                ; 스프라이트도 켠다
    jmp set_cr

; ---- 일시정지 메뉴. 결과 A: 0 대기, 1 닫기, 2 암호 화면
PMY = $68                   ; 첫 줄과 줄 간격
PMH = 12
AMAPS = $2674               ; 지도의 남은 횟수
SMAPS = $2678
q_pause_menu:
    lda zKb                 ; 이미 그렸으면 입력만 본다
    bne @run
    inc zKb                 ; 처음: 줄을 그린다
    lda zPm
    cmp #5                  ; 고른 줄이 범위를 넘으면 첫 줄로
    bcc :+
    stz zPm
:   ldx #$48                ; 가르는 선
    ldy #$61                ; y
    lda #$70                ; 폭 112, 높이 1
    sta zV+4
    lda #1
    sta zV+5
    lda #12                 ; 색 12
    jsr box
    lda #<@txt              ; 메뉴의 글
    sta zL0
    lda #>@txt
    sta zH0
    jsr s_draw_text_list_scrolled
    lda AMAPS               ; 지역 지도의 남은 횟수
    ldy #PMY+2*PMH
    jsr @num
    lda SMAPS               ; 스테이지 지도의 남은 횟수
    ldy #PMY+3*PMH
    jsr @num
    jsr @bar                ; 고른 줄의 막대
@wait:
    cla
    rts
; 남은 횟수 한 자리를 그린다. A = 수, Y = 줄
@num:
    cmp #10                 ; 9보다 크면 9로
    bcc :+
    lda #9
:   ora #$30                ; 숫자의 문자 코드
    ldx #$B0
    stx zD0
    sty zE0
    jmp s_draw_char_scrolled
@bar:                       ; 고른 줄을 뒤집는다. 두 번이면 원래대로
    lda #$54
    sta zV+2
    lda #$68
    sta zV+4
    lda #PMH
    sta zV+5
    lda zPm                 ; 줄 번호 x 12 + 첫 줄
    asl a
    asl a
    sta bT
    asl a
    adc bT
    adc #PMY-2
    jmp xorbar
@run:
    lda zPadN
    and #$C0                ; SELECT나 RUN: 게임으로
    bne @close
    lda in_pressed          ; 새로 눌린 것
    bit #$10                ; 사격 버튼 = 고르기
    bne @ok
    bit #$20                ; 점프 버튼 = 닫기
    bne @close
    and #3                  ; 상, 하
    beq @wait
    pha
    jsr @bar                ; 옛 막대를 지운다
    pla
    ldx zPm
    lsr a                   ; bit0 = 위
    bcc @dn
    dex                     ; 맨 위에서 위로 가면 맨 아래로
    bpl @set
    ldx #4
    bra @set
@dn:inx                     ; 맨 아래에서는 맨 위로
    cpx #5
    bcc @set
    ldx #0
@set:
    stx zPm
    jsr @bar
    lda #2                  ; 2 = 커서 소리
    jsr sound_request_filtered
    bra @wait
@ok:
    ldx zPm
    cpx #4                  ; 마지막 줄 = 암호
    beq @pw
    cpx #2                  ; 지역 지도인가
    bne @sm
    lda $2583               ; 보스 구역(열 3)에는 지역 지도가 없다
    cmp #3
    bcs @none
    lda AMAPS
    bra @chk
@sm:
    lda SMAPS               ; 스테이지 지도 (구입과 정보에는 상관없는 값)
    cpx #3
    bne @go
@chk:
    ora #0                  ; 횟수가 0이면 열 수 없다
    beq @none
@go:lda @st,x
    sta zPmGo               ; 일시정지를 닫은 뒤 이 상태로
@close:
    lda #1                  ; 1 = 닫기
    rts
@pw:lda #2                  ; 2 = 암호 화면
    rts
@none:                      ; 지도가 없다
    lda #4                  ; 4 = 안 된다는 소리
    jsr sound_request_filtered
    jmp @wait
@st:.byte 13, 17, 14, 15    ; 구입, 아이템 정보, 지역 지도, 스테이지 지도의 상태 번호
@txt:
    .byte $58,PMY,"POWER",$40,"UP",$FE, $58,PMY+PMH,"ITEM",$FE
    .byte $58,PMY+2*PMH,"AREA",0,"MAP",$FE, $58,PMY+3*PMH,"STAGE",0,"MAP",$FE, $58,PMY+4*PMH,"PASSWORD",$FF

; ---- 암호를 넣는 가상 키보드. 틱마다 한 번 불린다 (원본 B78Ch의 키보드 대기 대신)
kc     = $3B00              ; 열, 행, 반복 시간
kr     = $3B01              ; 행
kt     = $3B02              ; 이어 누름의 남은 틱
pw_cur = $25B4              ; 입력 커서(주소)
pw_step = $2337             ; 암호 창의 단계
KX     = $20                ; 첫 글자의 자리와 간격
KY     = $68
q_password_keyboard:
    lda zKb                 ; 이미 그렸으면 입력만
    beq *+5
    jmp @run
    inc zKb                 ; 처음: 자판을 그린다
    stz kc
    stz kr
    stz kt
    ldx #$16                ; 바깥 상자: 색 12 (테두리)
    ldy #$60
    lda #$D0
    sta zV+4
    lda #$40
    sta zV+5
    lda #12
    jsr box
    ldx #$18                ; 안쪽 상자: 색 15 (바탕)
    ldy #$63
    lda #$CA
    sta zV+4
    lda #$3A
    sta zV+5
    lda #15
    jsr box
    lda #$30                ; 0~9, A~Z
@k: pha
    jsr @pos                ; 글자의 자리를 정하고
    pla
    pha
    jsr s_draw_char_scrolled ; 그린다
    pla
    inc a
    cmp #$3A                ; 9 다음은
    bne :+
    lda #$41                ; A
:   cmp #$5B                ; Z까지
    bne @k
    clx
@e: lda @txt,x              ; 아래쪽의 DEL과 END
    beq @ed
    pha
    lda @txt+1,x
    sta zD0
    lda #KY+36
    sta zE0
    pla
    phx
    jsr s_draw_char_scrolled
    plx
    inx
    inx
    bra @e
@ed:
    jmp @cursor
@txt: .byte 'D',KX+$20,'E',KX+$28,'L',KX+$30,'E',KX+$80,'N',KX+$88,'D',KX+$90,0 ; 글자와 x 좌표
@pos:                       ; 글자 A의 자리
    sec
    sbc #$30
    cmp #10                 ; 숫자 0~9
    bcc :+
    sbc #7                  ; A~Z = 10~35
:   ldx #KY
@pl:cmp #12                 ; 한 줄에 열둘
    bcc :+
    sbc #12
    pha
    txa
    clc
    adc #12
    tax
    pla
    bra @pl
:   stx zE0
    asl a                   ; 열 x 16
    asl a
    asl a
    asl a
    adc #KX
    sta zD0
    rts

@run:
    bbr6 zPadN, :+          ; SELECT: 그만두고 창을 닫는다
    lda #$5B
    sta $22F4               ; 페이드가 끝나면 낼 소리 = 5Bh
    lda #4                  ; 단계 4 = 창 닫기
    sta pw_step
    rts
:   bbr7 zPadN, :+          ; RUN: 확정
@enter:
    jsr @cursor
    inc pw_step             ; 다음 단계 = 암호 확인
    rts
:   lda in_pressed
    and #$20                ; 점프 버튼 = 지우기
    bne @del
    lda in_pressed
    and #$10                ; 사격 버튼 = 고르기
    bne *+5
    jmp @move
    lda kr                  ; 맨 아랫줄이면
    cmp #3
    bcc @put
    lda kc                  ; 왼쪽은 DEL
    cmp #6
    bcs @enter              ; 오른쪽은 END
@del:
    lda pw_cur
    cmp #$82                ; 지울 글자가 없음
    beq @ret
    dec a                   ; 커서를 한 칸 앞으로
    sta pw_cur
    sta zPtr
    lda pw_cur+1
    sta zPtr+1
    lda #$FF                ; 원본은 여기에 00h를 남겨 지운 뒤의 확정이 틀린 암호가 된다
    sta (zPtr)
    jsr @cell
    ldx zD0                 ; 그 자리를 바탕색으로 지운다
    ldy #$48
    lda #8
    sta zV+4
    sta zV+5
    lda #15
    jmp box
@put:
    lda pw_cur
    cmp #$97                ; 21자까지
    bcs @ret
    pha
    jsr @key                ; 고른 글자
    pha
    jsr @cell
    pla
    plx
    stx zPtr
    ldx pw_cur+1
    stx zPtr+1
    sta (zPtr)              ; 입력 칸에 넣고
    jsr s_draw_char_scrolled ; 화면에도 그린다
    inc pw_cur
    lda #1                  ; 1 = 입력 소리
    jmp sound_request_filtered
@ret:
    rts
@cell:                      ; 입력 줄에서 커서의 자리
    lda pw_cur
    sec                     ; 입력 칸의 처음(..82h)에서 몇 번째인가
    sbc #$82
    asl a
    asl a
    asl a
    clc
    adc #$30
    sta zD0
    lda #$48
    sta zE0
    rts
@key:                       ; 커서 밑의 글자
    lda kr                  ; 행 x 12 + 열
    asl a
    asl a
    sta bT
    asl a
    adc bT
    adc kc
    adc #$30                ; 숫자
    cmp #$3A
    bcc :+
    adc #6                  ; 캐리까지 더해 A부터
:   rts
@move:
    lda in_pressed          ; 새로 눌린 방향
    and #$0F
    bne @first
    lda in_held             ; 누르고 있는 방향
    and #$0F
    beq @ret
    dec kt                  ; 기다렸다가 되풀이한다
    bne @ret
    ldx #3                  ; 되풀이 간격
    bra @go
@first:
    ldx #9                  ; 처음에는 더 길게 기다린다
@go:
    stx kt
    pha
    jsr @cursor             ; 옛 자리의 커서를 지운다
    pla
    lsr a                   ; 상
    bcc :+
    dec kr
:   lsr a                   ; 하
    bcc :+
    inc kr
:   lsr a                   ; 좌
    bcc :+
    dec kc
    ldx kr                  ; 맨 아랫줄은 글쇠가 둘뿐이다
    cpx #3
    bne :+
    ldx kc
    cpx #6                  ; 오른쪽 글쇠(END)에 있었으면
    ldx #0                  ; 왼쪽 글쇠(DEL)로
    bcc @kc
    ldx #11                 ; DEL에서는 END로 돈다
    bra @kc
:   lsr a                   ; 우
    bcc :+
    inc kc
    ldx kr
    cpx #3
    bne :+
    ldx kc
    cpx #6                  ; DEL이면 END로
    ldx #11                 ; END에서는 DEL 쪽으로 돈다
    bcs @kc
    ldx #6
@kc:
    stx kc
:   lda kr                  ; 행은 4로 나눈 나머지
    and #3
    sta kr
    lda kc                  ; 열은 0~11에서 돈다
    bpl :+
    lda #11
:   cmp #12
    bcc :+
    cla
:   sta kc
    jsr @cursor
    lda #2                  ; 2 = 커서 소리
    jmp sound_request_filtered
@cursor:                    ; 색 3과 XOR: 바탕 15 <-> 글자 12가 뒤바뀐다. 두 번 그리면 지워진다
    lda kr                  ; 맨 아랫줄의 글쇠는 넓다
    cmp #3
    bcs @wide
    lda kc                  ; 열 x 16
    asl a
    asl a
    asl a
    asl a
    adc #KX-2
    ldx #12                 ; 글자 글쇠의 폭
    bra @cw
@wide:
    lda kc
    cmp #6
    lda #KX+$1E             ; DEL
    bcc :+
    lda #KX+$7E             ; END
:   ldx #28                 ; 넓은 글쇠의 폭
@cw:
    sta zV+2
    stx zV+4
    lda #12
    sta zV+5
    lda kr                  ; 행 x 12
    asl a
    asl a
    sta bT
    asl a
    adc bT
    adc #KY-2
xorbar:                     ; zV+2, zV+4, zV+5 = x, 폭, 높이. A = 화면 y
    clc
    adc vscroll
    sta zV+3
    lda #3                  ; 색 3
    jsr fill_src
    lda #1
    sta bKind
    lda #2                  ; XOR
    sta bOp
    jmp blit
box:                        ; (X, Y)부터 zV+4 x zV+5를 색 A로. 화면 좌표
    stx zV+2
    pha
    tya
    clc
    adc vscroll             ; 화면 좌표 → VRAM 줄
    sta zV+3
    pla
    jsr fill_src
    jmp fill_go

.segment "KERNEL"
load_end_spr:
    tma #$40
    pha
    lda #SHEETBANK+2        ; 색인 뱅크의 셋째
    tam #$40
    php
    sei
    VREG 0, V_ESPR
    st0 #2
    tia $D800, $0002, $0800 ; 엔딩의 스프라이트 그림 16칸
    plp
    pla
    tam #$40
    rts
cap_glyph:                  ; 글꼴의 글자 A를 한 색 8줄로 bD에. 시트 0 (글자색 12: 판 2가 모양)
    clc
    adc #$10                ; 글꼴 타일의 번호
    tax
    and #$1F                ; 열 x 8
    asl a
    asl a
    asl a
    sta bSx
    txa
    lsr a                   ; 행 x 8
    lsr a
    and #$38
    clc
    adc #$60                ; 글꼴은 시트의 60h줄부터
    sta bSy
    lda #$73                ; 타일을 RAM으로 가져오는 전송 명령
    sta zTia
    lda #32
    sta zTia+5
    stz zTia+6
    lda #$60
    sta zTia+7
    stz bKind
    stz zSheet              ; 시트 0 = 공용
    tma #$40
    pha
    lda bSx
    ldy bSy
    ldx #<bS
    jsr fetch
    pla
    tam #$40
    clx
    cly
:   lda bS+16,x             ; 판 2의 여덟 줄만
    sta bD,y
    inx
    inx
    iny
    cpy #8
    bne :-
    rts
.segment "KERNEL"
.endif
.segment "VECTORS"
.ifdef TEST
    .addr nmi, nmi, nmi, nmi, reset
.else
    .addr nmi, vbl, nmi, nmi, reset ; IRQ2, IRQ1(VDC), 타이머, NMI, 리셋
.endif
.segment "BANKS"
    .incbin "play/data.bin"
    .incbin "play/screens.bin"
