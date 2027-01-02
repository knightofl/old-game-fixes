; =============================================================================================
; 무기 구입 창
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- powerup_menu_update   원본 9:BD38  (원본 파일 13D38h)
; 무기 구입 창(F2)의 매 틱 처리. 뱅크 0 state13_key_F2가 뱅크 9를 A000h 창에 놓고 부른다.
; 입력: B = g_substate (0 = 창 열기, 1 = 입력과 구입, 2 = 깜박임 뒤 닫기). main_tick이 B에 넣어 준다.
; 단계 0은 창을 열고 무기 6종과 1UP의 값, 가진 깃털 수를 그린 다음 단계 1로 넘어간다.
z_powerup_menu_update:
    lda g_play_block_flag           ; 9:BD38 ld a,(g_play_block_flag)           0이 아니면 창을 열지 않는다 (0이 아닌 값을 쓰는 ROM 코드는 없음)
                                    ; 9:BD3B or a
    php                             ; 9:BD3C ld a,005h                          상태 5 = 플레이. ld는 플래그를 바꾸지 않는다
    lda #$05
    plp
    beq *+5                         ; 9:BD3E jp nz,set_state                    곧바로 플레이로 돌아간다
    jmp z_set_state
    lda zB0                         ; 9:BD41 ld a,b                             하위 상태 0, 1, 2를 구분한다
    dec a                           ; 9:BD42 dec a
    bne *+5                         ; 9:BD43 jp z,b09_L_BE98                    1: 입력 처리
    jmp z_b09_L_BE98
    bmi *+5                         ; 9:BD46 jp p,b09_L_BF3B                    2: 깜박임과 닫기. 0이면 아래로 이어진다
    jmp z_b09_L_BF3B
    lda #$2F                        ; 9:BD49 ld a,02fh                          창을 여는 효과음
    jsr sound_request               ; 9:BD4B call sound_request
    jsr z_powerup_fill_cursor_source_rect ; 9:BD4E call powerup_fill_cursor_source_rect 커서로 쓸 사각형을 VRAM 페이지 1에 만든다
    ldx #<$1720                     ; 9:BD51 ld hl,01720h                       창의 왼쪽 위: x 17h, y 20h
    stx zL0
    ldx #>$1720
    stx zH0
    lda #$CC                        ; 9:BD54 ld a,0cch                          테두리가 되는 색 CCh
    ldx #<$D040                     ; 9:BD56 ld bc,0d040h                       폭 D0h, 높이 40h
    stx zC0
    ldx #>$D040
    stx zB0
    jsr z_popup_window_open         ; 9:BD59 call popup_window_open             밑의 화면을 저장하고 채운다. 스크롤도 멈춘다
                                    ; 9:BD5C call sprites_disable               창 위에 스프라이트가 겹치지 않게 끈다
    lda #$FF                        ; 9:BD5F ld a,0ffh                          안쪽 색 FFh
    ldx #<$1923                     ; 9:BD61 ld hl,01923h                       안쪽의 왼쪽 위: x 19h, y 23h (3픽셀 안쪽)
    stx zL0
    ldx #>$1923
    stx zH0
    ldx #<$CA3A                     ; 9:BD64 ld bc,0ca3ah                       폭 CAh, 높이 3Ah
    stx zC0
    ldx #>$CA3A
    stx zB0
    jsr z_fill_rect_scrolled        ; 9:BD67 call fill_rect_scrolled
    ldx #<(d_text_b09_BD9D)         ; 9:BD6A ld hl,text_b09_BD9D                제목 "POWER UP"
    stx zL0
    ldx #>(d_text_b09_BD9D)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 9:BD6D call draw_text_list_scrolled
    jsr z_powerup_draw_menu         ; 9:BD70 call powerup_draw_menu             무기 그림, 값, 커서
    jsr z_powerup_print_currency    ; 9:BD73 call powerup_print_currency        가진 깃털 수
    ldx #<$D0C0                     ; 9:BD76 ld hl,0d0c0h                       원본: 페이지 1의 (D0h,C0h) (그림 내용은 미확인)
    stx zL0
    ldx #>$D0C0
    stx zH0
    ldx #<$A828                     ; 9:BD79 ld de,0a828h                       화면 x A8h, y 28h
    stx zE0
    ldx #>$A828
    stx zD0
    lda #$48                        ; 9:BD7C ld a,048h                          페이지 1에서 0으로, 색 0은 투명(TIMP)
    ldx #<$1010                     ; 9:BD7E ld bc,01010h                       16x16 픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    jsr q_vdp_copy_logical_scrolled ; 9:BD81 call vdp_copy_logical_scrolled
    ldx #<$B82C                     ; 9:BD84 ld de,0b82ch                       깃털 수의 첫 자리 칸
    stx zE0
    ldx #>$B82C
    stx zD0
    ldx #<(d_text_b09_BDA8)         ; 9:BD87 ld hl,text_b09_BDA8
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
    stz zC0                         ; 9:BD8A ld c,000h                          마스크 0: 글자 대신 빈칸을 그린다
    jsr z_draw_text_run_scrolled    ; 9:BD8C call draw_text_run_scrolled        항상 0인 천의 자리를 지운다
    ldx #<$B82C                     ; 9:BD8F ld de,0b82ch
    stx zE0
    ldx #>$B82C
    stx zD0
    ldx #<(d_text_b09_BDA8)         ; 9:BD92 ld hl,text_b09_BDA8
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
    ldx #$FF                        ; 9:BD95 ld c,0ffh                          마스크 FFh: 글자를 그대로 그린다
    stx zC0
    jsr z_draw_text_run_scrolled    ; 9:BD97 call draw_text_run_scrolled        그 칸에 글자 3Ch를 쓴다
    jmp z_next_substate             ; 9:BD9A jp next_substate                   다음 틱부터 입력 처리

; 하위 상태 1: 좌우로 커서를 옮기고, 버튼 A로 산다. F2를 다시 누르면 창을 닫는다.
z_b09_L_BE98:
    lda #$01                        ; 9:BE98 ld a,001h                          사지 않고 닫을 때는 다음 틱에 바로 닫히게 한다
    sta g_state_timer               ; 9:BE9A ld (g_state_timer),a
    lda g_input_pressed             ; 9:BE9D ld a,(g_input_pressed)             이번 틱에 새로 눌린 입력
    sta zC0                         ; 9:BEA0 ld c,a
    and #$08                        ; 9:BEA1 and 008h                           bit3 = 오른쪽
    beq *+5                         ; 9:BEA3 jr nz,b09_L_BF24
    jmp z_b09_L_BF24
    lda zC0                         ; 9:BEA5 ld a,c
    and #$04                        ; 9:BEA6 and 004h                           bit2 = 왼쪽
    beq *+5                         ; 9:BEA8 jr nz,b09_L_BF1B
    jmp z_b09_L_BF1B
    lda zC0                         ; 9:BEAA ld a,c
    and #$10                        ; 9:BEAB and 010h                           bit4 = 버튼 A
    bne z_b09_L_BEB8                ; 9:BEAD jr nz,b09_L_BEB8                   고른 것을 산다
    lda g_fkey123_pressed           ; 9:BEAF ld a,(g_fkey123_pressed)
    lsr a                           ; 9:BEB2 rra
    ror a                           ; 9:BEB3 rra                                두 번 밀면 carry = bit1 (F2)
    bcs r9_BEB4                     ; 9:BEB4 ret nc                             F2도 아니면 창을 그대로 둔다
    rts
r9_BEB4:
    jmp z_next_substate             ; 9:BEB5 jp next_substate                   창 닫기 단계로

; 구입: 깃털이 충분하면 값을 빼고 무기를 바꾸거나 잔기를 1 늘린다.
; 잔기가 이미 99면 늘지 않지만 깃털은 줄어든다(코드에서 확인한 동작).
z_b09_L_BEB8:
    lda g_powerup_cursor            ; 9:BEB8 ld a,(g_powerup_cursor)
    ldx #<g_weapon                  ; 9:BEBB ld hl,g_weapon
    stx zL0
    ldx #>g_weapon
    stx zH0
    cmp (zHL0)                      ; 9:BEBE cp (hl)                            이미 가진 무기인가
    bne *+5                         ; 9:BEBF jp z,next_substate                 그렇다면 값을 치르지 않고 창만 닫는다
    jmp z_next_substate
    ldx #<(d_tbl_powerup_price)     ; 9:BEC2 ld hl,tbl_powerup_price
    stx zL0
    ldx #>(d_tbl_powerup_price)
    stx zH0
    jsr z_add_hl_a                  ; 9:BEC5 call add_hl_a                      고른 항목의 값
    lda g_powerup_currency          ; 9:BEC8 ld a,(g_powerup_currency)
    sec                             ; 9:BECB sub (hl)                           가진 깃털 - 값
    sbc (zHL0)
    bcc z_b09_L_BF13                ; 9:BECC jr c,b09_L_BF13                    모자라면 사지 못한다
    sta g_powerup_currency          ; 9:BECE ld (g_powerup_currency),a          먼저 값을 치른다
    lda g_powerup_cursor            ; 9:BED1 ld a,(g_powerup_cursor)
    cmp #$07                        ; 9:BED4 cp 007h                            7번 칸 = 1UP
    bne z_b09_L_BEEA                ; 9:BED6 jr nz,b09_L_BEEA                   1~6: 무기
    lda g_rest_bcd                  ; 9:BED8 ld a,(g_rest_bcd)                  잔기 (BCD)
    sed                             ; 9:BEDB add a,001h                         BCD로 1을 더한다
    clc
    adc #$01
    cld
                                    ; 9:BEDD daa                                99에 1을 더하면 00이 되어 zero
    beq z_b09_L_BEF2                ; 9:BEDE jr z,b09_L_BEF2                    99였으면 잔기도 효과음도 그대로 둔다
    sta g_rest_bcd                  ; 9:BEE0 ld (g_rest_bcd),a
    lda #$36                        ; 9:BEE3 ld a,036h                          1UP 구입 효과음
    jsr sound_request               ; 9:BEE5 call sound_request
    bra z_b09_L_BEF2                ; 9:BEE8 jr b09_L_BEF2

; 무기 구입: 고른 무기로 바꾼다. 탄 그림은 창을 닫을 때 올린다.
z_b09_L_BEEA:
    sta g_weapon                    ; 9:BEEA ld (g_weapon),a                    A = 커서 = 무기 번호 1~6
    lda #$33                        ; 9:BEED ld a,033h                          무기 구입 효과음
    jsr sound_request               ; 9:BEEF call sound_request

; 구입을 마쳤다: 남은 깃털을 다시 쓰고, 30틱 동안 커서를 깜박인 뒤 닫는다.
z_b09_L_BEF2:
    lda #$1E                        ; 9:BEF2 ld a,01eh                          닫기까지 30틱
    sta g_state_timer               ; 9:BEF4 ld (g_state_timer),a
    jsr z_powerup_print_currency    ; 9:BEF7 call powerup_print_currency        줄어든 깃털 수
    ldx #<$B82C                     ; 9:BEFA ld de,0b82ch                       첫 자리(천의 자리) 칸
    stx zE0
    ldx #>$B82C
    stx zD0
    ldx #<(d_text_b09_BDA8)         ; 9:BEFD ld hl,text_b09_BDA8
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
    stz zC0                         ; 9:BF00 ld c,000h                          마스크 0: 빈칸으로 지운다
    jsr z_draw_text_run_scrolled    ; 9:BF02 call draw_text_run_scrolled
    ldx #<$B82C                     ; 9:BF05 ld de,0b82ch                       같은 칸에
    stx zE0
    ldx #>$B82C
    stx zD0
    ldx #<(d_text_b09_BDA8)         ; 9:BF08 ld hl,text_b09_BDA8                글자 3Ch
    stx zL0
    ldx #>(d_text_b09_BDA8)
    stx zH0
    ldx #$FF                        ; 9:BF0B ld c,0ffh                          마스크 FFh: 글자 3Ch를 그린다
    stx zC0
    jsr z_draw_text_run_scrolled    ; 9:BF0D call draw_text_run_scrolled
    jmp z_next_substate             ; 9:BF10 jp next_substate                   깜박임과 닫기 단계로

; 깃털이 모자람: 효과음을 내고 창을 닫는다.
z_b09_L_BF13:
    lda #$04                        ; 9:BF13 ld a,004h                          구입 실패 효과음
    jsr sound_request               ; 9:BF15 call sound_request                 효과음 04h
    jmp z_next_substate             ; 9:BF18 jp next_substate                   g_state_timer = 1이라 다음 틱에 닫힌다

; 왼쪽: 커서를 한 칸 왼쪽으로.
z_b09_L_BF1B:
    lda g_powerup_cursor            ; 9:BF1B ld a,(g_powerup_cursor)
    cmp #$02                        ; 9:BF1E cp 002h                            1번 칸이 왼쪽 끝
    bcs r9_BF20                     ; 9:BF20 ret c                              더 갈 수 없다
    rts
r9_BF20:
    dec a                           ; 9:BF21 dec a
    bra z_b09_L_BF2B                ; 9:BF22 jr b09_L_BF2B

; 오른쪽: 커서를 한 칸 오른쪽으로.
z_b09_L_BF24:
    lda g_powerup_cursor            ; 9:BF24 ld a,(g_powerup_cursor)
    cmp #$07                        ; 9:BF27 cp 007h                            7번 칸(1UP)이 오른쪽 끝
    bcc r9_BF29                     ; 9:BF29 ret nc                             더 갈 수 없다
    rts
r9_BF29:
    inc a                           ; 9:BF2A inc a

; 커서를 새 칸으로 옮겨 그린다. 입력: A = 새 칸 번호
z_b09_L_BF2B:
    pha                             ; 9:BF2B push af
    php
    jsr z_powerup_toggle_cursor     ; 9:BF2C call powerup_toggle_cursor         이전 칸의 커서를 지운다 (XOR 두 번째)
    ply                             ; 9:BF2F pop af
    pla
    sta g_powerup_cursor            ; 9:BF30 ld (g_powerup_cursor),a
    jsr z_powerup_toggle_cursor     ; 9:BF33 call powerup_toggle_cursor         새 칸에 그린다. 돌아올 때 zero는 늘 0이다
    php                             ; 9:BF36 ld a,002h                          커서 이동 효과음
    lda #$02
    plp
    beq r9_BF38                     ; 9:BF38 jp nz,sound_request                그래서 항상 여기서 끝나고 아래로 내려가지 않는다
    jmp sound_request
r9_BF38:

; 하위 상태 2: 타이머가 끝날 때까지 커서를 깜박이고, 창을 닫아 플레이로 돌아간다.
z_b09_L_BF3B:
    lda g_frame_counter             ; 9:BF3B ld a,(g_frame_counter)
    and #$01                        ; 9:BF3E and 001h                           두 틱에 한 번
    bne r9_BF40                     ; 9:BF40 call z,powerup_toggle_cursor       커서를 켰다 껐다 한다
    jsr z_powerup_toggle_cursor
r9_BF40:
    ldx #<g_state_timer             ; 9:BF43 ld hl,g_state_timer
    stx zL0
    ldx #>g_state_timer
    stx zH0
    lda (zHL0)                      ; 9:BF46 dec (hl)                           구입했으면 30틱, 아니면 1틱
    dec a
    sta (zHL0)
    beq r9_BF47                     ; 9:BF47 ret nz                             아직 기다린다
    rts
r9_BF47:
    ldx #<$1720                     ; 9:BF48 ld hl,01720h                       창의 왼쪽 위: x 17h, y 20h
    stx zL0
    ldx #>$1720
    stx zH0
                                    ; 9:BF4B ld bc,0d040h                       폭 D0h, 높이 40h
    jsr z_popup_window_close        ; 9:BF4E call popup_window_close            저장해 둔 화면을 되돌리고 스크롤 정지 요청을 푼다
                                    ; 9:BF51 call sprites_enable                창을 닫았으니 스프라이트를 다시 켠다
                                    ; 9:BF54 call reload_area_tile_graphics     구역 타일과 글자 그림을 페이지 1에 다시 올린다
    ldx #$05                        ; 9:BF57 ld b,005h                          상태 5 = 플레이
    stx zB0
    jsr z_set_state_from_b          ; 9:BF59 call set_state_from_b              타이머와 하위 상태도 새로 정해진다
    rts                             ; 9:BF5C jp load_weapon_sprite_pattern      바뀐 무기의 탄 그림을 VRAM에 올리고 끝

; ---- powerup_fill_cursor_source_rect   원본 9:BDAA  (원본 파일 13DAAh)
; 커서로 쓸 20x20 사각형을 VRAM 페이지 1의 (E0h,00h)에 색 77h로 그린다. 파괴: A, BC, DE, HL
; powerup_toggle_cursor가 이 사각형을 화면에 XOR로 겹쳐 커서를 만든다.
z_powerup_fill_cursor_source_rect:
    ldx #<g_map_ring                ; 9:BDAA ld hl,g_map_ring                   RAM 주소가 아니라 VRAM 좌표 x E0h, y 00h
    stx zL0
    ldx #>g_map_ring
    stx zH0
    ldx #<$1414                     ; 9:BDAD ld bc,01414h                       폭 14h, 높이 14h
    stx zC0
    ldx #>$1414
    stx zB0
    ldx #$01                        ; 9:BDB0 ld d,001h                          VRAM 페이지 1
    stx zD0
    lda #$77                        ; 9:BDB2 ld a,077h                          두 픽셀 모두 색 7
    jsr q_vdp_fill_rect_wrap_dy     ; 9:BDB4 call vdp_fill_rect_wrap_dy
    rts                             ; 9:BDB7 ret

; ---- powerup_print_currency   원본 9:BDB8  (원본 파일 13DB8h)
; 가진 깃털 수(g_powerup_currency)를 화면 (B8h,2Ch)에 4자리로 쓴다. 파괴: AF, BC, DE, HL
; 첫 자리(천의 자리)는 늘 0이며, 부르는 쪽이 그 칸을 글자 3Ch로 바꾼다.
z_powerup_print_currency:
    ldx #<$2CB8                     ; 9:BDB8 ld de,02cb8h                       메모리에는 B8h, 2Ch 순서로 놓인다 = 좌표 {x, y}
    stx zE0
    ldx #>$2CB8
    stx zD0
    ldx zE0                         ; 9:BDBB ld (g_scratch),de                  임시 문자열의 좌표
    stx g_scratch
    ldx zD0
    stx g_scratch+1
    ldx zE0                         ; 9:BDBF ld (0e802h),de                     나머지는 지울 칸 4개. 값은 무엇이든 된다
    stx g_scratch+2
    ldx zD0
    stx g_scratch+2+1
    ldx zE0                         ; 9:BDC3 ld (0e804h),de
    stx g_scratch+4
    ldx zD0
    stx g_scratch+4+1
    lda #$FF                        ; 9:BDC7 ld a,0ffh                          문자열 끝 표시 FFh
    sta g_scratch+6                 ; 9:BDC9 ld (0e806h),a                      문자열의 끝
    ldx #<g_scratch                 ; 9:BDCC ld hl,g_scratch                    방금 만든 문자열
    stx zL0
    ldx #>g_scratch
    stx zH0
    jsr z_erase_text_list_scrolled  ; 9:BDCF call erase_text_list_scrolled      (B8h,2Ch)부터 4칸을 빈칸으로 그린다
    lda g_powerup_currency          ; 9:BDD2 ld a,(g_powerup_currency)
    sta zL0                         ; 9:BDD5 ld l,a
    stz zH0                         ; 9:BDD6 ld h,000h                          8비트 값을 HL로 넓힌다
    ldx #<$B82C                     ; 9:BDD8 ld de,0b82ch                       화면 x B8h, y 2Ch
    stx zE0
    ldx #>$B82C
    stx zD0
    ldx zD0                         ; 9:BDDB push de
    phx
    ldx zE0
    phx
    jsr z_bin16_to_bcd              ; 9:BDDC call bin16_to_bcd                  DE = BCD 4자리
    ldx zE0                         ; 9:BDDF ld (0e802h),de                     E802h = 십·일의 자리, E803h = 천·백의 자리
    stx g_scratch+2
    ldx zD0
    stx g_scratch+2+1
    ldx #<$3F03                     ; 9:BDE3 ld hl,0e803h                       높은 자리부터 주소를 줄이며 읽는다
    stx zL0
    ldx #>$3F03
    stx zH0
    plx                             ; 9:BDE6 pop de
    stx zE0
    plx
    stx zD0
    ldx #$02                        ; 9:BDE7 ld b,002h                          2바이트 = 4자리
    stx zB0
    jmp z_draw_bcd_digits           ; 9:BDE9 jp draw_bcd_digits                 숫자 4자리를 쓰고 복귀

; ---- powerup_draw_menu   원본 9:BDFD  (원본 파일 13DFDh)
; 구입 창의 내용을 그린다. 커서는 지금 가진 무기에서 시작한다.
z_powerup_draw_menu:
    lda g_weapon                    ; 9:BDFD ld a,(g_weapon)                    지금 가진 무기 (0 = 없음)
                                    ; 9:BE00 or a
    bne z_b09_L_BE04                ; 9:BE01 jr nz,b09_L_BE04                   있으면 그 번호가 커서 위치
    inc a                           ; 9:BE03 inc a                              없으면 1번(炎)

; 커서 위치를 정하고 무기 6종과 커서를 그린다.
z_b09_L_BE04:
    sta g_powerup_cursor            ; 9:BE04 ld (g_powerup_cursor),a            1~6 = 무기, 7 = 1UP
    ldx #$06                        ; 9:BE07 ld b,006h                          무기 6종
    stx zB0
    jsr z_powerup_draw_item_list    ; 9:BE09 call powerup_draw_item_list
    bra z_powerup_toggle_cursor     ; 9:BE0C jp powerup_toggle_cursor           커서를 처음 그린다

; ---- powerup_toggle_cursor   원본 9:BE0F  (원본 파일 13E0Fh)
; 커서 사각형을 XOR로 겹친다. 같은 자리에 두 번 부르면 지워진다. 파괴: AF, BC, DE, HL
; 화면 x = 25h + 1Ah x (g_powerup_cursor - 1), y = 3Ch
; [이식] 연산 종류를 보조 A에 맡기지 않고 아래에서 바로 넣는다.
;        원본 9:BE0F~BE11: ld a,043h / ex af,af'
z_powerup_toggle_cursor:
                                    ; 9:BE0F nop
    lda g_powerup_cursor            ; 9:BE12 ld a,(g_powerup_cursor)
    dec a                           ; 9:BE15 dec a                              0부터 센 칸 번호 k
    asl a                           ; 9:BE16 add a,a                            칸 간격 26k를 만든다: 2k
    sta zB0                         ; 9:BE17 ld b,a                             B에 2k 보관
    asl a                           ; 9:BE18 add a,a
    asl a                           ; 9:BE19 add a,a
    sta zC0                         ; 9:BE1A ld c,a                             C에 8k 보관
    asl a                           ; 9:BE1B add a,a                            이제 16k
    clc                             ; 9:BE1C add a,c                            8k를 더해 24k
    adc zC0
    clc                             ; 9:BE1D add a,b                            2k를 더해 26k. 한 칸의 간격은 1Ah픽셀
    adc zB0
    ldx #<$253C                     ; 9:BE1E ld de,0253ch                       첫 칸의 커서: x 25h, y 3Ch
    stx zE0
    ldx #>$253C
    stx zD0
    clc                             ; 9:BE21 add a,d
    adc zD0
    sta zD0                         ; 9:BE22 ld d,a
; [이식] 원본 이름은 g_map_ring이지만 실제로는 그림 좌표 E000h다. RAM 주소로 바뀌지 않게 숫자로 적었다.
;        원본 9:BE23~BE25: ld hl,g_map_ring
    php                             ; 9:BE23 ld h,0e0h
    ldx #$E0
    stx zH0
    plp
    stz zL0                         ; 9:BE23 ld l,000h
    php                             ; 9:BE26 ld bc,01414h                       20x20 픽셀
    ldx #<$1414
    stx zC0
    ldx #>$1414
    stx zB0
    plp
; [이식] 논리 연산 EOR(XOR) 복사.
;        원본 9:BE29~BE29: ex af,af'
    php                             ; 9:BE29 ld a,043h
    lda #$43
    plp
    jmp q_vdp_copy_logical_scrolled ; 9:BE2A jp vdp_copy_logical_scrolled

; ---- powerup_draw_item_list   원본 9:BE2D  (원본 파일 13E2Dh)
; 무기 그림 B개와 값을 가로로 그리고, 끝 칸에 "1UP"과 값 36을 쓴다.
; 입력: B = 무기 수(6). 0이면 아무것도 그리지 않는다. 파괴: AF, BC, DE, HL
z_powerup_draw_item_list:
    ldx #<$0090                     ; 9:BE2D ld hl,00090h                       원본 x 00h, y 90h: 무기 이름 그림 炎 双 散 円 六 広 (그림 00h~05h)
    stx zL0
    stz zH0
    ldx #<$273E                     ; 9:BE30 ld de,0273eh                       첫 칸: 화면 x 27h, y 3Eh
    stx zE0
    ldx #>$273E
    stx zD0
    lda zB0                         ; 9:BE33 ld a,b                             개수가 0인지 검사
                                    ; 9:BE34 or a
    bne r9_BE35                     ; 9:BE35 ret z                              그릴 것이 없음
    rts
r9_BE35:

; 무기 한 칸을 그리고 원본과 화면 위치를 옮긴다.
z_b09_L_BE36:
    ldx zB0                         ; 9:BE36 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 9:BE37 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 9:BE38 push de
    phx
    ldx zE0
    phx
    jsr z_powerup_draw_icon_and_price ; 9:BE39 call powerup_draw_icon_and_price   그림과 그 아래의 값
    plx                             ; 9:BE3C pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 9:BE3D pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 9:BE3E pop bc
    stx zC0
    plx
    stx zB0
    lda zH0                         ; 9:BE3F ld a,h
    clc                             ; 9:BE40 add a,010h                         다음 그림은 16픽셀 오른쪽
    adc #$10
    sta zH0                         ; 9:BE42 ld h,a
    lda zD0                         ; 9:BE43 ld a,d
    clc                             ; 9:BE44 add a,01ah                         다음 칸은 26픽셀 오른쪽
    adc #$1A
    sta zD0                         ; 9:BE46 ld d,a
    dec zB0                         ; 9:BE47 djnz b09_L_BE36
    bne z_b09_L_BE36
    ldx zD0                         ; 9:BE49 push de                            7번째 칸의 위치를 보관
    phx
    ldx zE0
    phx
    lda zD0                         ; 9:BE4A ld a,d
    clc                             ; 9:BE4B add a,004h                         "1"은 4픽셀 오른쪽에
    adc #$04
    sta zD0                         ; 9:BE4D ld d,a
    ldx #<(d_text_b09_BE6A)         ; 9:BE4E ld hl,text_b09_BE6A                글자 "1"
    stx zL0
    ldx #>(d_text_b09_BE6A)
    stx zH0
    ldx #$FF                        ; 9:BE51 ld c,0ffh                          마스크 FFh: 글자를 그대로 그린다
    stx zC0
    jsr z_draw_text_run_scrolled    ; 9:BE53 call draw_text_run_scrolled
    plx                             ; 9:BE56 pop de
    stx zE0
    plx
    stx zD0
    ldx zD0                         ; 9:BE57 push de
    phx
    ldx zE0
    phx
    lda zE0                         ; 9:BE58 ld a,e
    clc                             ; 9:BE59 add a,008h                         한 줄(8픽셀) 아래에
    adc #$08
    sta zE0                         ; 9:BE5B ld e,a
    ldx #<(d_text_b09_BE6C)         ; 9:BE5C ld hl,text_b09_BE6C                글자 "UP"
    stx zL0
    ldx #>(d_text_b09_BE6C)
    stx zH0
    ldx #$FF                        ; 9:BE5F ld c,0ffh
    stx zC0
    jsr z_draw_text_run_scrolled    ; 9:BE61 call draw_text_run_scrolled
    plx                             ; 9:BE64 pop de
    stx zE0
    plx
    stx zD0
    ldx #<$0024                     ; 9:BE65 ld hl,00024h                       1UP의 값 36. tbl_powerup_price의 7번과 같은 값을 따로 적었다
    stx zL0
    stz zH0
    bra z_b09_L_BE87                ; 9:BE68 jr b09_L_BE87                      값 쓰는 부분을 함께 쓴다

; 그림의 18픽셀 아래에 값 HL을 두 자리로 쓴다. 1UP 칸도 여기로 온다.
z_b09_L_BE87:
    lda zE0                         ; 9:BE87 ld a,e
    clc                             ; 9:BE88 add a,012h                         그림 높이 16 + 2픽셀
    adc #$12
    sta zE0                         ; 9:BE8A ld e,a
                                    ; 9:BE8B ld b,001h                          아래 루틴이 다시 정하므로 쓰이지 않는다
    bra z_b09_L_BDEC                ; 9:BE8D jp b09_L_BDEC

; 값을 두 자리 십진수로 쓴다. 입력: HL = 값(0~99), DE = 화면 좌표(D = x, E = y)
z_b09_L_BDEC:
    ldx zD0                         ; 9:BDEC push de
    phx
    ldx zE0
    phx
    jsr z_bin16_to_bcd              ; 9:BDED call bin16_to_bcd                  DE = BCD로 바꾼 값
    ldx zE0                         ; 9:BDF0 ld (0e802h),de
    stx g_scratch+2
    ldx zD0
    stx g_scratch+2+1
    ldx #<$3F02                     ; 9:BDF4 ld hl,0e802h                       아래 두 자리만
    stx zL0
    ldx #>$3F02
    stx zH0
    plx                             ; 9:BDF7 pop de
    stx zE0
    plx
    stx zD0
    ldx #$01                        ; 9:BDF8 ld b,001h                          1바이트 = 2자리
    stx zB0
    jmp z_draw_bcd_digits           ; 9:BDFA jp draw_bcd_digits

; ---- powerup_draw_icon_and_price   원본 9:BE6F  (원본 파일 13E6Fh)
; 무기 그림 16x16 하나와 그 아래에 두 자리 값을 그린다.
; 입력: B = 남은 개수(6~1), HL = 그림 원본 좌표, DE = 화면 좌표. 무기 번호는 7 - B
z_powerup_draw_icon_and_price:
    ldx zD0                         ; 9:BE6F push de
    phx
    ldx zE0
    phx
    ldx zB0                         ; 9:BE70 push bc
    phx
    ldx zC0
    phx
    lda #$48                        ; 9:BE71 ld a,048h                          페이지 1에서 0으로, 색 0은 투명(TIMP)
    ldx #<$1010                     ; 9:BE73 ld bc,01010h                       16x16 픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    jsr q_vdp_copy_logical_scrolled ; 9:BE76 call vdp_copy_logical_scrolled
    plx                             ; 9:BE79 pop bc
    plx
    stx zB0
    lda #$07                        ; 9:BE7A ld a,007h                          무기 번호 = 7 - B (1~6)
    sec                             ; 9:BE7C sub b
    sbc zB0
    ldx #<(d_tbl_powerup_price)     ; 9:BE7D ld hl,tbl_powerup_price
    stx zL0
    ldx #>(d_tbl_powerup_price)
    stx zH0
    jsr z_add_hl_a                  ; 9:BE80 call add_hl_a                      표의 색인은 무기 번호 그대로 (0번은 안 씀)
    lda (zHL0)                      ; 9:BE83 ld l,(hl)                          값(깃털 수)
    sta zL0
    stz zH0                         ; 9:BE84 ld h,000h
    plx                             ; 9:BE86 pop de
    stx zE0
    plx
    stx zD0
    bra z_b09_L_BE87
