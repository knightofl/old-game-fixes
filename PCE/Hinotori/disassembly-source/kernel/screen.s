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
