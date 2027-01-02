; =============================================================================================
; 아이템 그림, 지역 지도와 스테이지 지도, 이어 하기 준비
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- item_draw_icon   원본 1:7B66  (원본 파일 3B66h)
; 아이템 그림 하나를 화면에 그린다. 입력: A = 아이템 번호(그림 = 번호 + 1Fh), HL = 아이템 칸 + 1.
; 7B68h로 들어오면 A가 그림 번호 그 자체다. 색 0을 투명으로 하는 16x16 복사(페이지 1 → 0).
z_item_draw_icon:
    clc                             ; 1:7B66 add a,01fh                         아이템 1의 그림이 20h번
    adc #$1F
z_L_7B68:
    jsr z_tile16_index_to_sheet_xy  ; 1:7B68 call tile16_index_to_sheet_xy      D = 원본 X, E = 원본 Y
    ldx zD0                         ; 1:7B6B push de
    phx
    ldx zE0
    phx
    inc zL0                         ; 1:7B6C inc l
    lda g_vscroll_px                ; 1:7B6D ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 줄
    clc                             ; 1:7B70 add a,(hl)                         +2 = 화면 Y
    adc (zHL0)
    inc zL0                         ; 1:7B71 inc l
    sax                             ; 1:7B72 ld d,(hl)                          D = 화면 X (+3)
    lda (zHL0)
    sta zD0
    sax
    sta zE0                         ; 1:7B73 ld e,a                             E = 대상 줄
    plx                             ; 1:7B74 pop hl                             HL = 그림 원본 위치
    stx zL0
    plx
    stx zH0
    ldx #<$1010                     ; 1:7B75 ld bc,01010h                       16×16픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    lda #$48                        ; 1:7B78 ld a,048h                          상위 4비트는 페이지, 하위 4비트는 논리 연산
    jmp q_vdp_copy_logical_wrap_dy  ; 1:7B7A jp vdp_copy_logical_wrap_dy        대상이 256줄 경계에 걸리면 나누어 복사

; ---- item_check_limit   원본 1:7F62  (원본 파일 3F62h)
; 아이템을 더 가질 수 있는지 본다. 입력: C = 번호(1부터). 출력: carry = 1이면 한도 미만, HL = 칸 주소. 파괴: A, B, DE.
; item_spawn(73E1h)과 뱅크 2 96E2h도 불러서, 한도에 닿은 아이템은 내보내지 않는다.
z_item_check_limit:
    lda zC0                         ; 1:7F62 ld a,c
    dec a                           ; 1:7F63 dec a                              칸은 번호 1부터
    asl a                           ; 1:7F64 add a,a                            칸 간격 4바이트
    asl a                           ; 1:7F65 add a,a                            합쳐서 × 4: 칸 하나가 4바이트
    sta zL0                         ; 1:7F66 ld l,a
    stz zH0                         ; 1:7F67 ld h,000h
    ldx #<g_item_speed_lv           ; 1:7F69 ld de,g_item_speed_lv              번호 1의 칸 C850h
    stx zE0
    ldx #>g_item_speed_lv
    stx zD0
    clc                             ; 1:7F6C add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:7F6D ld a,(hl)                          현재 보유 수 (또는 타이머)
    ldx zL0                         ; 1:7F6E ex de,hl                           DE = 칸 주소
    stx zE0
    ldx zH0
    stx zD0
    stz zB0                         ; 1:7F6F ld b,000h                          BC = 번호 (한도 표 색인)
    ldx #<(d_tbl_item_limit)        ; 1:7F71 ld hl,tbl_item_limit               표는 번호 0부터
    stx zL0
    ldx #>(d_tbl_item_limit)
    stx zH0
    clc                             ; 1:7F74 add hl,bc
    sax
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    sax
    cmp (zHL0)                      ; 1:7F75 cp (hl)                            보유 수 < 한도면 carry
                                    ; 1:7F76 ex de,hl                           HL = 칸 주소로 되돌림
    bcs n1_7F77a                    ; 1:7F77 ret
    sec
    bra n1_7F77b
n1_7F77a: clc
n1_7F77b:
    rts

; ---- clear_timed_item_effects   원본 2:80CF  (원본 파일 40CFh)
; 시간제 아이템 효과(무적, 몸통 공격, 스크롤 정지)와 아이템 0Ch 칸을 모두 끈다.
; 저장해 둔 사운드 채널 0~2의 번호도 지운다. 파괴: A, B, F
; g_snd_save_lock은 스크롤 정지 효과가 없던 때만 지운다. 효과 중이었다면 잠금이 남는다.
; 호출: 보스 구역 입구(위에서 이어짐), 보스 구역 출구, 스테이지 이동, 뱅크 6의 암호 처리.
; 다른 판본(antxiko/Hinotori-disassembly의 ROM)에는 80E4h의 jr이 없어 잠금을 항상 지운다.
z_clear_timed_item_effects:
    lda g_scroll_stop_timer         ; 2:80CF ld a,(g_scroll_stop_timer)         지우기 전에 스크롤 정지 타이머를 기억
    sta zB0                         ; 2:80D2 ld b,a
    cla                             ; 2:80D3 xor a
    sta g_invincible_timer          ; 2:80D4 ld (g_invincible_timer),a          무적 끝
    sta g_ram_timer                 ; 2:80D7 ld (g_ram_timer),a                 몸통 공격 끝
    sta g_item_0c                   ; 2:80DA ld (g_item_0c),a                   아이템 0Ch 칸
    sta g_scroll_stop_timer         ; 2:80DD ld (g_scroll_stop_timer),a         스크롤 정지 끝
    lda zB0                         ; 2:80E0 ld a,b
                                    ; 2:80E1 or a                               스크롤 정지 중이었는지 판정
    cla                             ; 2:80E2 ld a,000h                          ld는 플래그를 바꾸지 않으므로 위 판정이 유지됨
    bne z_L_80E9                    ; 2:80E4 jr nz,L_80E9                       정지 중이었으면 잠금은 그대로 둔다
    sta g_snd_save_lock             ; 2:80E6 ld (g_snd_save_lock),a             채널 저장 잠금 해제
z_L_80E9:
    sta g_snd_saved0_id             ; 2:80E9 ld (g_snd_saved0_id),a             저장된 채널 0의 사운드 번호 = 없음
    sta g_snd_saved1_id             ; 2:80EC ld (g_snd_saved1_id),a             저장된 채널 1도 없음
    sta g_snd_saved2_id             ; 2:80EF ld (g_snd_saved2_id),a             저장된 채널 2도 없음
    rts                             ; 2:80F2 ret

; ---- draw_tile16_icon_on_screen   원본 2:818F  (원본 파일 418Fh)
; 16x16 그림 칸 하나를 화면에 투명 복사한다.
; 입력: A = 그림 칸 번호, HL = 화면 위치(H = X, L = Y). 세로 스크롤은 복사 루틴이 더한다.
; 호출: 뱅크 0 451Ah (일시정지 화면의 스테이지 한자 아이콘).
z_L_8186:
    jsr z_tile16_index_to_sheet_xy  ; 2:818F call tile16_index_to_sheet_xy      D, E = 그림 시트 안의 위치
    ldx zL0                         ; 2:8192 ex de,hl                           HL = 원본, DE = 화면 위치
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    ldx #<$1010                     ; 2:8193 ld bc,01010h                       16x16픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    lda #$48                        ; 2:8196 ld a,048h                          페이지 1 → 0, 논리 연산 8 (TIMP: 색 0은 건너뜀)
    jmp q_vdp_copy_logical_scrolled ; 2:8198 jp vdp_copy_logical_scrolled

; ---- tile16_index_to_sheet_xy   원본 2:819B  (원본 파일 419Bh)
; 16x16 그림 칸 번호를 그림 시트(VRAM 페이지 1)의 좌표로 바꾼다. 한 줄에 16칸이고 Y 90h에서 시작한다.
; 입력: A = 칸 번호. 출력: D = X, E = Y, C = 칸 번호. 뱅크 1과 6에서도 부른다.
z_tile16_index_to_sheet_xy:
    sta zC0                         ; 2:819B ld c,a
    and #$0F                        ; 2:819C and 00fh                           하위 4비트 = 가로 칸
    asl a                           ; 2:819E add a,a                            이하 네 번 더하기로 x16
    asl a                           ; 2:819F add a,a
    asl a                           ; 2:81A0 add a,a
    asl a                           ; 2:81A1 add a,a
    sta zD0                         ; 2:81A2 ld d,a                             D = 시트의 X
    lda zC0                         ; 2:81A3 ld a,c
    and #$F0                        ; 2:81A4 and 0f0h                           상위 4비트 = 세로 칸 x 16
    clc                             ; 2:81A6 add a,090h                         시트의 첫 줄 위치
    adc #$90
    sta zE0                         ; 2:81A8 ld e,a
    rts                             ; 2:81A9 ret

; ---- area_map_draw_layout   원본 2:82DB  (원본 파일 42DBh)
; 지역 지도 화면을 그린다: 지도 타일을 올리고, 창 바탕을 칠하고, 현재 스테이지의 지도를 놓는다.
; 지도는 7x12타일(56x96픽셀)이고 화면 (38h, 18h)에 놓인다. 호출: state14_key_F4 단계 1.
z_area_map_draw_layout:
    ldx #<$0001                     ; 2:82DB ld hl,tilescript_area_map          지도용 타일 스크립트 (뱅크 4)
    stx zL0
    ldx #>$0001
    stx zH0
                                    ; 2:82DE ld a,004h                          타일 자리 = 4번째 블록 (블록당 타일 8행)
    jsr q_load_tiles_at_block       ; 2:82E0 call load_tiles_at_block
    ldx #<$3816                     ; 2:82E3 ld hl,03816h                       창 바탕의 위치: X = 38h, Y = 16h
    stx zL0
    ldx #>$3816
    stx zH0
    ldx #<$3264                     ; 2:82E6 ld bc,03264h                       폭 32h, 높이 64h
    stx zC0
    ldx #>$3264
    stx zB0
    lda g_vscroll_px                ; 2:82E9 ld a,(g_vscroll_px)                세로 스크롤만큼 아래로 옮겨 화면에 고정
    clc                             ; 2:82EC add a,l
    adc zL0
    sta zL0                         ; 2:82ED ld l,a
    lda #$FF                        ; 2:82EE ld a,0ffh                          색 15로 채움 (바이트당 2픽셀)
    stz zD0                         ; 2:82F0 ld d,000h                          D = VRAM 페이지 0
    jsr q_vdp_fill_rect_wrap_dy     ; 2:82F2 call vdp_fill_rect_wrap_dy         Y가 255를 넘으면 둘로 나누어 칠함
                                    ; 2:82F5 ld a,009h                          지도 타일맵이 있는 뱅크
                                    ; 2:82F7 call set_bank_A000
    lda g_stage                     ; 2:82FA ld a,(g_stage)
    dec a                           ; 2:82FD dec a                              표는 스테이지 1부터
    ldx #<(d_tbl_area_map_layout_ptr) ; 2:82FE ld hl,tbl_area_map_layout_ptr
    stx zL0
    ldx #>(d_tbl_area_map_layout_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 2:8301 call read_word_table_hl            HL = 스테이지의 타일맵
    ldx #<$3818                     ; 2:8304 ld de,03818h                       화면 위치 X = 38h, Y = 18h
    stx zE0
    ldx #>$3818
    stx zD0
    ldx #<$070C                     ; 2:8307 ld bc,0070ch                       가로 7타일, 세로 12타일
    stx zC0
    ldx #>$070C
    stx zB0
    jsr z_draw_tile_rect_scrolled   ; 2:830A call draw_tile_rect_scrolled       타일 0은 건너뛰며 그림
                                    ; 2:830D ld a,003h                          A000h 창을 기본 뱅크 3으로 되돌림
    rts                             ; 2:830F jp set_bank_A000

; ---- area_map_blink_player_marker   원본 2:831E  (원본 파일 431Eh)
; 지역 지도 위에 플레이어 위치를 2x2픽셀 점으로 찍는다. 부를 때마다 색을 정하므로 점이 깜박인다.
; X = 38h + 열x17 + 플레이어 X/16. 열(g_column)은 여기서 0~2이다.
; Y = 18h + ((192 - 스크롤 위치 + 플레이어 Y/8) mod 192)/2. 지도 1픽셀 = 지형 타일 2행.
z_area_map_blink_player_marker:
    lda g_player_x                  ; 2:831E ld a,(g_player_x)                  화면 X를
    lsr a                           ; 2:8321 srl a                              네 번 밀어 1/16로
    lsr a                           ; 2:8323 srl a
    lsr a                           ; 2:8325 srl a
    lsr a                           ; 2:8327 srl a
    sta zC0                         ; 2:8329 ld c,a
    lda g_column                    ; 2:832A ld a,(g_column)                    스테이지 안의 열 (0~2)
    sta zB0                         ; 2:832D ld b,a
    asl a                           ; 2:832E add a,a                            이하 네 번 더하기로 열 x 16
    asl a                           ; 2:832F add a,a
    asl a                           ; 2:8330 add a,a
    asl a                           ; 2:8331 add a,a
    clc                             ; 2:8332 add a,b                            열 x 17 (열 사이 간격 1픽셀 포함)
    adc zB0
    clc                             ; 2:8333 add a,c                            열 안에서의 위치
    adc zC0
    clc                             ; 2:8334 add a,038h                         지도 왼쪽 끝
    adc #$38
    sta zD0                         ; 2:8336 ld d,a
    lda g_scroll_pos                ; 2:8337 ld a,(g_scroll_pos)                스크롤 위치의 하위 바이트 (0~191)
    eor #$FF                        ; 2:833A neg                                위치는 아래에서 위로 늘어나므로 뒤집는다
    inc a
    clc                             ; 2:833C add a,0c0h                         192 - 위치
    adc #$C0
    sta zL0                         ; 2:833E ld l,a
    stz zH0                         ; 2:833F ld h,000h
    lda g_player_y                  ; 2:8341 ld a,(g_player_y)                  화면 Y를
    lsr a                           ; 2:8344 rrca                               8로 나누어 타일 행으로
    lsr a                           ; 2:8345 rrca
    lsr a                           ; 2:8346 rrca
    and #$1F                        ; 2:8347 and 01fh                           0~31행
    sta zC0                         ; 2:8349 ld c,a
    stz zB0                         ; 2:834A ld b,000h
    clc                             ; 2:834C add hl,bc                          플레이어가 있는 행
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    ldx #<$00C0                     ; 2:834D ld bc,000c0h                       192행 = 지도 한 바퀴
    stx zC0
    stz zB0
    clc                             ; 2:8350 add hl,bc                          나머지를 구하기 전에 한 바퀴 더함
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    jsr z_hl_mod_bc                 ; 2:8351 call hl_mod_bc                     HL = 0~191행
    lda zL0                         ; 2:8354 ld a,l
                                    ; 2:8355 or a                               carry를 지우고
    lsr a                           ; 2:8356 rra                                2로 나눔
    clc                             ; 2:8357 add a,018h                         지도 위쪽 끝
    adc #$18
    sta zE0                         ; 2:8359 ld e,a
    lda g_vscroll_px                ; 2:835A ld a,(g_vscroll_px)                세로 스크롤 보정
    clc                             ; 2:835D add a,e
    adc zE0
    sta zE0                         ; 2:835E ld e,a
    ldx zL0                         ; 2:835F ex de,hl                           H = 점의 X, L = 점의 Y
    ldy zE0
    stx zE0
    sty zL0
    ldx zD0
    stx zH0
    lda g_frame_counter             ; 2:8360 ld a,(g_frame_counter)
    and #$04                        ; 2:8363 and 004h                           4틱마다 바뀌는 비트
    php                             ; 2:8365 ld a,0ffh                          색 15
    lda #$FF
    plp
    beq z_L_836B                    ; 2:8367 jr z,L_836B
    lda #$CC                        ; 2:8369 ld a,0cch                          색 12

; 정한 색으로 2x2픽셀을 채운다.
z_L_836B:
    ldx #<$0202                     ; 2:836B ld bc,00202h                       폭 2, 높이 2
    stx zC0
    ldx #>$0202
    stx zB0
    stz zD0                         ; 2:836E ld d,000h                          VRAM 페이지 0
    jmp q_vdp_fill_rect_wrap_dy     ; 2:8370 jp vdp_fill_rect_wrap_dy

; ---- hl_mod_bc   원본 2:8373  (원본 파일 4373h)
; HL을 BC로 나눈 나머지를 뺄셈 반복으로 구한다.
; 입력: HL, BC. 출력: HL = HL mod BC. 파괴: A, F. 호출: area_map_blink_player_marker.
z_hl_mod_bc:
    jsr z_cp_hl_bc                  ; 2:8373 call cp_hl_bc                      부호 없는 16비트 비교
    bcc r2_8376                     ; 2:8376 ret c                              HL < BC면 끝
    rts
r2_8376:
                                    ; 2:8377 or a                               sbc를 위해 carry를 지움
    sec                             ; 2:8378 sbc hl,bc
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    sta zH0
    bra z_hl_mod_bc                 ; 2:837A jr hl_mod_bc

; ---- stage_map_draw_nodes   원본 2:837C  (원본 파일 437Ch)
; 스테이지 지도의 칸을 EA00h 버퍼에 놓는다. 화면에는 뒤에 draw_buffer_ea00_screen이 옮긴다.
; 칸 수: 이동권이 있으면 6, 없으면 g_stage_map_count(최대 6). 항상 칸 1부터 차례로 놓는다.
; 호출: state15_key_F5 단계 1. 커서 그림과 지도 팔레트도 여기서 준비한다.
z_stage_map_draw_nodes:
    jsr z_stage_map_make_cursor_block ; 2:837C call stage_map_make_cursor_block   커서용 단색 사각형을 만들어 둔다
    ldx #<(d_palette_stage_map)     ; 2:837F ld hl,palette_stage_map            지도용 팔레트 (뱅크 5)
    stx zL0
    ldx #>(d_palette_stage_map)
    stx zH0
    jsr z_palette_load_list_banked4 ; 2:8382 call palette_load_list_banked4
    ldx #<g_probes                  ; 2:8385 ld hl,g_probes                     임시로 쓰는 32x32타일 버퍼
    stx zL0
    ldx #>g_probes
    stx zH0
    ldx #<$03FF                     ; 2:8388 ld bc,003ffh                       1 + 3FFh = 400h바이트를 지움
    stx zC0
    ldx #>$03FF
    stx zB0
    jsr z_mem_clear_bc_plus_1       ; 2:838B call mem_clear_bc_plus_1
    lda g_warp_tickets              ; 2:838E ld a,(g_warp_tickets)              스테이지 이동권 수
                                    ; 2:8391 or a
    php                             ; 2:8392 ld a,006h                          이동권이 있으면 전체 6칸 (플래그는 유지)
    lda #$06
    plp
    bne z_L_8399                    ; 2:8394 jr nz,L_8399
    lda g_stage_map_count           ; 2:8396 ld a,(g_stage_map_count)           없으면 스테이지 지도를 얻은 수만큼
z_L_8399:
    ora #$00                        ; 2:8399 or a                               그릴 칸 수
    bne r2_839A                     ; 2:839A ret z
    rts
r2_839A:
    cmp #$06                        ; 2:839B cp 006h                            6을 넘으면
    bcc z_L_83A1                    ; 2:839D jr c,L_83A1
    lda #$06                        ; 2:839F ld a,006h                          6으로 제한

; 칸 C = 0부터 B개를 차례로 놓는다.
z_L_83A1:
    sta zB0                         ; 2:83A1 ld b,a                             남은 칸 수
    stz zC0                         ; 2:83A2 ld c,000h                          칸 번호 (0부터)
z_L_83A4:
    lda zC0                         ; 2:83A4 ld a,c
    inc zC0                         ; 2:83A5 inc c
    ldx #<(d_tbl_stage_map_node_ptr) ; 2:83A6 ld hl,tbl_stage_map_node_ptr       칸 기록 주소 표
    stx zL0
    ldx #>(d_tbl_stage_map_node_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 2:83A9 call read_word_table_hl            HL = 칸 기록
    ldx zB0                         ; 2:83AC push bc
    phx
    ldx zC0
    phx
    jsr z_stage_map_draw_node_tiles ; 2:83AD call stage_map_draw_node_tiles     6x6타일을 버퍼에 복사
    plx                             ; 2:83B0 pop bc
    stx zC0
    plx
    stx zB0
    dec zB0                         ; 2:83B1 djnz L_83A4
    bne z_L_83A4
    rts                             ; 2:83B3 ret

; ---- stage_map_draw_node_tiles   원본 2:83D1  (원본 파일 43D1h)
; 칸 기록 하나를 읽어 6x6타일 그림을 EA00h 버퍼에 복사한다.
; 입력: HL = 칸 기록. 파괴: A, BC, DE, HL, F. 타일맵이 있는 뱅크 9를 잠시 매핑한다.
z_stage_map_draw_node_tiles:
    jsr z_stage_map_read_node_record ; 2:83D1 call stage_map_read_node_record    B = X, C = Y, DE = 타일맵 주소
    ldx zB0                         ; 2:83D4 ld h,b                             H = 놓을 X
    stx zH0
    ldx zC0                         ; 2:83D5 ld l,c                             L = 놓을 Y
    stx zL0
    ldx #<$0606                     ; 2:83D6 ld bc,00606h                       가로 6타일, 세로 6타일
    stx zC0
    ldx #>$0606
    stx zB0
    ldx zL0                         ; 2:83D9 ex de,hl                           HL = 타일맵, DE = 놓을 위치
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    ldx zH0                         ; 2:83DA push hl
    phx
    ldx zL0
    phx
                                    ; 2:83DB ld a,009h                          칸 타일맵이 있는 뱅크
                                    ; 2:83DD call set_bank_A000
    plx                             ; 2:83E0 pop hl
    stx zL0
    plx
    stx zH0
    jsr z_copy_tile_rect_to_buffer_ea00 ; 2:83E1 call copy_tile_rect_to_buffer_ea00 32타일 폭의 버퍼에 복사
                                    ; 2:83E4 ld a,003h                          A000h 창을 기본 뱅크 3으로 되돌림
    rts                             ; 2:83E6 jp set_bank_A000

; ---- stage_map_read_node_record   원본 2:83FF  (원본 파일 43FFh)
; 5바이트 칸 기록을 푼다: {Y, X, 타일맵 주소(워드), 그림 칸 번호}.
; 입력: HL = 기록. 출력: C = Y+20h, B = X+40h, DE = 타일맵 주소, A = 그림 칸 번호. HL은 +4.
z_stage_map_read_node_record:
    ldx #<$4020                     ; 2:83FF ld de,04020h                       D = X에 더할 40h, E = Y에 더할 20h
    stx zE0
    ldx #>$4020
    stx zD0
    lda (zHL0)                      ; 2:8402 ld a,(hl)                          첫 바이트 = Y
    inc zL0                         ; 2:8403 inc hl
    bne m2_8403
    inc zH0
m2_8403:
    clc                             ; 2:8404 add a,e
    adc zE0
    sta zC0                         ; 2:8405 ld c,a                             C = 화면 Y
    lda (zHL0)                      ; 2:8406 ld a,(hl)                          둘째 바이트 = X
    inc zL0                         ; 2:8407 inc hl
    bne m2_8407
    inc zH0
m2_8407:
    clc                             ; 2:8408 add a,d
    adc zD0
    sta zB0                         ; 2:8409 ld b,a                             B = 화면 X
    lda (zHL0)                      ; 2:840A ld e,(hl)                          타일맵 주소 하위
    sta zE0
    inc zL0                         ; 2:840B inc hl
    bne m2_840B
    inc zH0
m2_840B:
    lda (zHL0)                      ; 2:840C ld d,(hl)                          타일맵 주소 상위
    sta zD0
                                    ; 2:840D inc hl
                                    ; 2:840E ld a,(hl)                          그림 칸 번호 (쓰는 곳은 호출자 없는 83EDh뿐)
    rts                             ; 2:840F ret

; ---- stage_map_make_cursor_block   원본 2:8410  (원본 파일 4410h)
; 커서로 쓸 16x16 단색 사각형을 VRAM 페이지 1의 (C0h, B0h)에 만든다.
; stage_map_toggle_cursor가 이것을 XOR로 화면에 겹친다. 호출: stage_map_draw_nodes.
z_stage_map_make_cursor_block:
    ldx #<$C0B0                     ; 2:8410 ld hl,0c0b0h                       만들 위치 X = C0h, Y = B0h
    stx zL0
    ldx #>$C0B0
    stx zH0
    ldx #<$1010                     ; 2:8413 ld bc,01010h                       16x16픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    ldx #$01                        ; 2:8416 ld d,001h                          VRAM 페이지 1
    stx zD0
    lda #$77                        ; 2:8418 ld a,077h                          색 7 (바이트당 2픽셀)
    jsr q_vdp_fill_rect_wrap_dy     ; 2:841A call vdp_fill_rect_wrap_dy
    rts                             ; 2:841D ret

; ---- load_stage_map_tiles   원본 2:8449  (원본 파일 4449h)
; 스테이지 지도 화면용 타일을 올린다. 호출: state15_key_F5 단계 0(화면을 여는 때).
z_load_stage_map_tiles:
    ldx #<$0002                     ; 2:8449 ld hl,tilescript_stage_map         타일 스크립트 (뱅크 4 62A5h)
    stx zL0
    ldx #>$0002
    stx zH0
                                    ; 2:844C ld a,004h                          타일 자리 = 4번째 블록
    jmp q_load_tiles_at_block       ; 2:844E jp load_tiles_at_block

; ---- map_screen_save_window   원본 2:8451  (원본 파일 4451h)
; 지도 창이 덮을 화면 부분을 VRAM 페이지 1의 (0, 30h)에 보관하고 스크롤 정지 비트를 켠다.
; 입력: H = 화면 X, L = 화면 Y, B = 폭, C = 높이. VDP 복사가 끝날 때까지 기다린다.
; 켜는 곳은 g_scroll_freeze이고 map_screen_restore_window가 끄는 곳은 g_scroll_freeze_req라 짝이 다르다.
; g_scroll_freeze는 플레이로 돌아간 첫 틱에 지워지므로 비트가 남지는 않는다.
z_map_screen_save_window:
    lda g_vscroll_px                ; 2:8451 ld a,(g_vscroll_px)                세로 스크롤 보정
                                    ; 2:8454 add a,l
                                    ; 2:8455 ld l,a
                                    ; 2:8456 ld de,00030h                       보관 위치 X = 0, Y = 30h
                                    ; 2:8459 ld a,004h                          페이지 0 → 페이지 1
; [이식] VRAM의 창 밑을 저장하고 되돌리는 대신, 배경을 비트맵 화면으로 바꾸고 되돌리는 kernel/screen.s의 루틴을 부른다.
;        원본 2:845B~845D: call vdp_copy_rect_wrap_sy
    jsr q_win_save                  ; 2:845B call win_save
    lda g_scroll_freeze             ; 2:845E ld a,(g_scroll_freeze)
    ora #$02                        ; 2:8461 set 1,a                            bit1 = 창 열림
    sta g_scroll_freeze             ; 2:8463 ld (g_scroll_freeze),a
    rts                             ; 2:8466 jp vdp_wait_command_end

; ---- map_screen_restore_window   원본 2:8469  (원본 파일 4469h)
; 보관해 둔 화면 부분을 되돌리고 g_scroll_freeze_req의 bit1을 끈다.
; 입력: D = 화면 X, E = 화면 Y, B = 폭, C = 높이. VDP 복사가 끝날 때까지 기다린다.
z_map_screen_restore_window:
    lda g_vscroll_px                ; 2:8469 ld a,(g_vscroll_px)                세로 스크롤 보정
    clc                             ; 2:846C add a,e
    adc zE0
    sta zE0                         ; 2:846D ld e,a
                                    ; 2:846E ld hl,00030h                       보관 위치 X = 0, Y = 30h
                                    ; 2:8471 ld a,001h                          페이지 1 → 페이지 0
; [이식] VRAM의 창 밑을 저장하고 되돌리는 대신, 배경을 비트맵 화면으로 바꾸고 되돌리는 kernel/screen.s의 루틴을 부른다.
;        원본 2:8473~8475: call vdp_copy_rect_wrap_dy
    jsr q_win_restore               ; 2:8473 call win_restore
    lda g_scroll_freeze_req         ; 2:8476 ld a,(g_scroll_freeze_req)
    and #$FD                        ; 2:8479 res 1,a                            bit1 = 창 열림
    sta g_scroll_freeze_req         ; 2:847B ld (g_scroll_freeze_req),a
    rts                             ; 2:847E jp vdp_wait_command_end

; ---- stage_map_init_cursor   원본 2:8481  (원본 파일 4481h)
; 이동권이 있으면 커서를 현재 스테이지에 놓고 그린다. 호출: state15_key_F5 단계 1.
z_stage_map_init_cursor:
    lda g_warp_tickets              ; 2:8481 ld a,(g_warp_tickets)
                                    ; 2:8484 or a
    bne r2_8485                     ; 2:8485 ret z                              이동권이 없으면 커서도 없음
    rts
r2_8485:
    lda g_stage                     ; 2:8486 ld a,(g_stage)
    sta g_stage_map_cursor          ; 2:8489 ld (g_stage_map_cursor),a          커서 = 현재 스테이지
    jsr z_stage_map_toggle_cursor   ; 2:848C call stage_map_toggle_cursor       XOR로 겹쳐 나타나게 함
    rts                             ; 2:848F ret

; ---- stage_map_move_cursor   원본 2:8490  (원본 파일 4490h)
; 좌우 입력으로 커서를 옮긴다. 1~6을 돌아가며, 옮겨졌으면 효과음 2를 낸다.
; 옛 자리를 XOR로 지우고 새 자리에 XOR로 그린다. 상하 입력이면 같은 자리에 두 번 그려 그대로 남는다.
; 끝에 ret이 없어 stage_map_wrap_stage_number로 이어지지만 그 결과는 쓰이지 않는다.
z_stage_map_move_cursor:
    lda g_stage_map_cursor          ; 2:8490 ld a,(g_stage_map_cursor)
    jsr z_stage_map_wrap_stage_number ; 2:8493 call stage_map_wrap_stage_number   B = C = 현재 커서
    lda g_input_pressed             ; 2:8496 ld a,(g_input_pressed)             새로 눌린 입력
    and #$0F                        ; 2:8499 and 00fh                           방향 입력만
    bne r2_849B                     ; 2:849B ret z                              방향 입력 없음
    rts
r2_849B:
    cmp #$08                        ; 2:849C cp 008h                            오른쪽
    bne z_L_84A1                    ; 2:849E jr nz,L_84A1
    inc zC0                         ; 2:84A0 inc c                              다음 스테이지
z_L_84A1:
    cmp #$04                        ; 2:84A1 cp 004h                            왼쪽
    bne z_L_84A6                    ; 2:84A3 jr nz,L_84A6
    dec zC0                         ; 2:84A5 dec c                              이전 스테이지

; 옛 커서를 지우고 새 커서를 그린다. B = 옛 번호, C = 새 번호(범위 정리 전).
z_L_84A6:
    lda zB0                         ; 2:84A6 ld a,b                             옛 번호
    ldx zB0                         ; 2:84A7 push bc
    phx
    ldx zC0
    phx
    jsr z_stage_map_toggle_cursor   ; 2:84A8 call stage_map_toggle_cursor       같은 자리에 XOR하면 지워짐
    plx                             ; 2:84AB pop bc
    stx zC0
    plx
    lda g_stage_map_cursor          ; 2:84AC ld a,(g_stage_map_cursor)
    pha                             ; 2:84AF push af
    php
    lda zC0                         ; 2:84B0 ld a,c                             새 번호
    jsr z_stage_map_wrap_stage_number ; 2:84B1 call stage_map_wrap_stage_number   0은 6으로, 7은 1로
    sta g_stage_map_cursor          ; 2:84B4 ld (g_stage_map_cursor),a
    pha                             ; 2:84B7 push af
    php
    jsr z_stage_map_toggle_cursor   ; 2:84B8 call stage_map_toggle_cursor       새 자리에 그림
    ply                             ; 2:84BB pop af                             A = 새 번호
    pla
    plx                             ; 2:84BC pop bc                             B = 옛 번호
    plx
    stx zB0
    cmp zB0                         ; 2:84BD cp b                               실제로 바뀌었는가
    bne r2_84BE                     ; 2:84BE ret z                              그대로면 소리 없음
    rts
r2_84BE:
                                    ; 2:84BF ld a,(g_stage_map_cursor)          바로 덮어써서 쓰이지 않는 읽기
    lda #$02                        ; 2:84C2 ld a,002h                          2 = 커서 이동 효과음
    jsr sound_request               ; 2:84C4 call sound_request

; ---- stage_map_wrap_stage_number   원본 2:84C7  (원본 파일 44C7h)
; 스테이지 번호를 1~6으로 돌려 맞춘다.
; 입력: A. 출력: A = B = C = 1~6 (0이면 6, 7 이상이면 1). stage_map_move_cursor의 끝에서도 이어진다.
z_stage_map_wrap_stage_number:
    ora #$00                        ; 2:84C7 or a                               0인가
    bne z_L_84CC                    ; 2:84C8 jr nz,L_84CC
    lda #$06                        ; 2:84CA ld a,006h                          1에서 왼쪽으로 가면 6
z_L_84CC:
    cmp #$07                        ; 2:84CC cp 007h                            7 이상인가
    bcc z_L_84D2                    ; 2:84CE jr c,L_84D2
    lda #$01                        ; 2:84D0 ld a,001h                          6에서 오른쪽으로 가면 1
z_L_84D2:
    sta zB0                         ; 2:84D2 ld b,a
    sta zC0                         ; 2:84D3 ld c,a
    rts                             ; 2:84D4 ret

; ---- stage_map_toggle_cursor   원본 2:84D5  (원본 파일 44D5h)
; 스테이지 A의 칸에 커서 사각형을 XOR로 겹친다. 두 번 부르면 원래 그림으로 돌아온다.
; 입력: A = 스테이지 1~6, g_stage_map_cursor = 같은 번호. 파괴: A, BC, DE, HL, F
; 위 줄(1~3)은 칸 위쪽에서 18h, 아래 줄(4~6)은 8만큼 내려간 곳에 놓는다.
z_stage_map_toggle_cursor:
    dec a                           ; 2:84D5 dec a                              표는 0부터
    ldx #<(d_tbl_stage_map_node_ptr) ; 2:84D6 ld hl,tbl_stage_map_node_ptr
    stx zL0
    ldx #>(d_tbl_stage_map_node_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 2:84D9 call read_word_table_hl            HL = 칸 기록
    jsr z_stage_map_read_node_record ; 2:84DC call stage_map_read_node_record    B = 칸의 X, C = 칸의 Y
    ldx #<$1008                     ; 2:84DF ld hl,01008h                       칸 안쪽으로 X +10h, Y +8
    stx zL0
    ldx #>$1008
    stx zH0
    clc                             ; 2:84E2 add hl,bc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    ldx zL0                         ; 2:84E3 ex de,hl                           DE = 그릴 위치
    stx zE0
    ldx zH0
    stx zD0
    ldx #<$C0B0                     ; 2:84E4 ld hl,0c0b0h                       커서 원본: 페이지 1의 (C0h, B0h)
    stx zL0
    ldx #>$C0B0
    stx zH0
    ldx #<$1010                     ; 2:84E7 ld bc,01010h                       16x16픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    lda g_stage_map_cursor          ; 2:84EA ld a,(g_stage_map_cursor)
    cmp #$04                        ; 2:84ED cp 004h                            아래 줄(4~6)인가
    bcs z_L_84F5                    ; 2:84EF jr nc,L_84F5
    lda zE0                         ; 2:84F1 ld a,e
    clc                             ; 2:84F2 add a,010h                         위 줄은 16픽셀 더 아래
    adc #$10
    sta zE0                         ; 2:84F4 ld e,a
z_L_84F5:
    lda #$43                        ; 2:84F5 ld a,043h                          페이지 1 → 0, 논리 연산 3 (XOR)
    jmp q_vdp_copy_logical_scrolled ; 2:84F7 jp vdp_copy_logical_scrolled       세로 스크롤을 더해 복사

; ---- state14_key_F4   원본 2:84FA  (원본 파일 44FAh)
; 게임 상태 14(F4 지역 지도)의 처리. B = 하위 상태, djnz로 나눈다.
; 단계: 0 조건 확인과 화면 보관, 1 지도 그리기, 2 점 깜박임과 입력 대기, 3 되돌리고 플레이로.
; 호출: 뱅크 0 main_tick의 상태 표. 여기는 단계 1이다.
z_state14_key_F4:
    dec zB0                         ; 2:84FA djnz L_8508                        B = 1일 때만 이어짐
    bne z_L_8508
                                    ; 2:84FC call sprites_disable               지도 위에 스프라이트가 겹치지 않게 함
    jsr z_area_map_draw_layout      ; 2:84FF call area_map_draw_layout          타일을 올리고 지도를 그림
    jsr z_area_map_blink_player_marker ; 2:8502 call area_map_blink_player_marker  플레이어 위치
    jmp z_next_substate             ; 2:8505 jp next_substate

; 단계 2: 플레이어 점을 깜박이며 아무 입력이나 기다린다.
z_L_8508:
    dec zB0                         ; 2:8508 djnz L_8515                        B = 2일 때만 이어짐
    bne z_L_8515
    jsr z_area_map_blink_player_marker ; 2:850A call area_map_blink_player_marker  틱마다 색을 다시 정해 찍음
    lda g_input_pressed             ; 2:850D ld a,(g_input_pressed)             방향이든 버튼이든 새로 눌린 입력
                                    ; 2:8510 or a
    bne r2_8511                     ; 2:8511 ret z                              없으면 계속 표시
    rts
r2_8511:
    jmp z_next_substate             ; 2:8512 jp next_substate

; 단계 3: 화면을 되돌리고 플레이 상태로 돌아간다.
z_L_8515:
    dec zB0                         ; 2:8515 djnz L_852B                        B = 3일 때만 이어짐
    bne z_L_852B
    ldx #<$3814                     ; 2:8517 ld de,03814h                       화면 X = 38h, Y = 14h
    stx zE0
                                    ; 2:851A ld bc,04c7ch                       폭 4Ch, 높이 7Ch
    jsr z_map_screen_restore_window ; 2:851D call map_screen_restore_window     보관한 화면을 복원
                                    ; 2:8520 call sprites_enable
                                    ; 2:8523 call reload_all_tile_graphics      지도 타일이 덮은 지형·글자 타일을 다시 올림

; 상태 5(플레이)로 돌아간다. 단계 0의 조건이 맞지 않을 때도 이리로 온다.
z_L_8526:
    lda #$05                        ; 2:8526 ld a,005h                          5 = 플레이
    jmp z_set_state                 ; 2:8528 jp set_state

; 단계 0: 지도를 열 수 있는지 보고, 되면 횟수를 1 줄이고 화면을 보관한다.
; 보스 구역(열 3)이거나 지역 지도가 없으면 바로 플레이로 돌아간다.
z_L_852B:
    lda g_column                    ; 2:852B ld a,(g_column)
    cmp #$03                        ; 2:852E cp 003h                            일반 지역의 열은 0~2, 보스 구역은 3
    bcs z_L_8526                    ; 2:8530 jr nc,L_8526                       보스 구역에서는 열 수 없음
    ldx #<g_area_map_uses           ; 2:8532 ld hl,g_area_map_uses
    stx zL0
    ldx #>g_area_map_uses
    stx zH0
    lda (zHL0)                      ; 2:8535 ld a,(hl)
                                    ; 2:8536 or a                               남은 사용 횟수
    beq z_L_8526                    ; 2:8537 jr z,L_8526                        없으면 열지 않음
    lda (zHL0)                      ; 2:8539 dec (hl)                           한 번 사용
    dec a
    sta (zHL0)
    ldx zB0                         ; 2:853A push bc
    phx
    ldx zC0
    phx
    lda g_flags                     ; 2:853B ld a,(g_flags)                     bit0 = 데모 재생 중
    and #$01                        ; 2:853E and 001h
    beq r2_8540                     ; 2:8540 call nz,demo_input_step            데모면 재생 기록을 한 틱 더 진행 (이유 미확인)
    jsr z_demo_input_step
r2_8540:
    plx                             ; 2:8543 pop bc
    plx
    ldx #<$3814                     ; 2:8544 ld hl,03814h                       화면 X = 38h, Y = 14h
    stx zL0
                                    ; 2:8547 ld bc,04c7ch                       폭 4Ch, 높이 7Ch
    jsr z_map_screen_save_window    ; 2:854A call map_screen_save_window        덮을 부분을 보관
    lda #$2F                        ; 2:854D ld a,02fh                          2Fh = 지도 화면을 여는 효과음
    jsr sound_request               ; 2:854F call sound_request
    jmp z_next_substate             ; 2:8552 jp next_substate

; ---- state15_key_F5   원본 2:8555  (원본 파일 4555h)
; 게임 상태 15(F5 스테이지 지도)의 처리. B = 하위 상태, djnz로 나눈다.
; 단계: 0 화면 보관, 1 지도 그리기, 2 커서와 결정, 3 되돌리고 플레이로, 4 다른 스테이지로 이동.
; g_stage_map_count는 열어도 줄지 않는다. 줄어드는 것은 이동할 때의 g_warp_tickets뿐이다.
; 호출: 뱅크 0 main_tick의 상태 표. 여기는 단계 1이다.
z_state15_key_F5:
    dec zB0                         ; 2:8555 djnz L_857A                        B = 1일 때만 이어짐
    bne z_L_857A
    ldx zB0                         ; 2:8557 push bc
    phx
    ldx zC0
    phx
    lda g_flags                     ; 2:8558 ld a,(g_flags)                     bit0 = 데모 재생 중
    and #$01                        ; 2:855B and 001h
    beq r2_855D                     ; 2:855D call nz,demo_input_step            데모면 재생 기록을 한 틱 더 진행 (이유 미확인)
    jsr z_demo_input_step
r2_855D:
    plx                             ; 2:8560 pop bc
    plx
    jsr z_stage_map_draw_nodes      ; 2:8561 call stage_map_draw_nodes          칸을 버퍼에 놓음
                                    ; 2:8564 call sprites_disable
    jsr z_draw_buffer_ea00_screen   ; 2:8567 call draw_buffer_ea00_screen       버퍼를 화면에 그림
                                    ; 2:856A call stage_map_walk_nodes_nodraw   읽기만 하는 루틴 (효과 없음)
                                    ; 2:856D call stage_map_empty_hook          빈 루틴
    lda g_warp_tickets              ; 2:8570 ld a,(g_warp_tickets)              이동권이 있어야
                                    ; 2:8573 or a
    beq r2_8574                     ; 2:8574 call nz,stage_map_init_cursor      커서가 나타남
    jsr z_stage_map_init_cursor
r2_8574:
    jmp z_next_substate             ; 2:8577 jp next_substate

; 단계 2: 이동권이 있으면 커서를 움직이고, 버튼을 누르면 닫거나 이동을 시작한다.
z_L_857A:
    dec zB0                         ; 2:857A djnz L_85B1                        B = 2일 때만 이어짐
    bne z_L_85B1
    lda g_warp_tickets              ; 2:857C ld a,(g_warp_tickets)              이동권이 있을 때만
                                    ; 2:857F or a
    beq r2_8580                     ; 2:8580 call nz,stage_map_move_cursor      좌우로 커서 이동
    jsr z_stage_map_move_cursor
r2_8580:
    lda g_input_pressed             ; 2:8583 ld a,(g_input_pressed)
    and #$30                        ; 2:8586 and 030h                           bit4, bit5 = 버튼 A, B
    bne r2_8588                     ; 2:8588 ret z                              버튼을 누를 때까지 대기
    rts
r2_8588:
    lda g_warp_tickets              ; 2:8589 ld a,(g_warp_tickets)
                                    ; 2:858C or a
    bne *+5                         ; 2:858D jp z,next_substate                 이동권이 없으면 그냥 닫음 (단계 3)
    jmp z_next_substate
    lda g_stage_map_cursor          ; 2:8590 ld a,(g_stage_map_cursor)          고른 스테이지가
    ldx #<g_stage                   ; 2:8593 ld hl,g_stage
    stx zL0
    ldx #>g_stage
    stx zH0
    cmp (zHL0)                      ; 2:8596 cp (hl)                            현재 스테이지와 같으면
    bne *+5                         ; 2:8597 jp z,next_substate                 이동하지 않고 닫음 (단계 3)
    jmp z_next_substate
    lda #$58                        ; 2:859A ld a,058h                          58h = 스테이지 이동의 소리
    jsr sound_request               ; 2:859C call sound_request
    ldx #<g_warp_tickets            ; 2:859F ld hl,g_warp_tickets
    stx zL0
    ldx #>g_warp_tickets
    stx zH0
    lda (zHL0)                      ; 2:85A2 dec (hl)                           이동권 1장 사용
    dec a
    sta (zHL0)
    lda #$3C                        ; 2:85A3 ld a,03ch                          60틱 대기
    sta g_state_timer               ; 2:85A5 ld (g_state_timer),a
    lda #$04                        ; 2:85A8 ld a,004h                          단계 4로 바로 건너뜀
    sta g_substate                  ; 2:85AA ld (g_substate),a
    jsr q_screen_disable            ; 2:85AD call screen_disable                이동하는 동안 화면을 끔
    rts                             ; 2:85B0 ret

; 단계 3: 화면과 팔레트를 되돌리고 플레이로 돌아간다.
z_L_85B1:
    dec zB0                         ; 2:85B1 djnz L_85CA                        B = 3일 때만 이어짐
    bne z_L_85CA
    ldx #<$4020                     ; 2:85B3 ld de,04020h                       화면 X = 40h, Y = 20h
    stx zE0
    ldx #>$4020
    stx zD0
    ldx #<$F860                     ; 2:85B6 ld bc,0f860h                       폭 F8h, 높이 60h
    stx zC0
    ldx #>$F860
    stx zB0
    jsr z_map_screen_restore_window ; 2:85B9 call map_screen_restore_window     보관한 화면을 복원
    jsr z_load_area_palettes        ; 2:85BC call load_area_palettes            지도 팔레트를 지역 팔레트로 되돌림
                                    ; 2:85BF call sprites_enable
                                    ; 2:85C2 call reload_all_tile_graphics      지도 타일이 덮은 지형·글자 타일을 다시 올림

; 상태 5(플레이)로 돌아간다. 단계 0에서 지도가 없을 때도 이리로 온다.
z_L_85C5:
    lda #$05                        ; 2:85C5 ld a,005h                          5 = 플레이
    jmp z_set_state                 ; 2:85C7 jp set_state

; 단계 4: 60틱을 기다린 뒤 고른 스테이지의 시작 위치로 옮긴다.
; 옮기기 전에 g_stage를 새 번호로 바꿔 두므로 area_change는 스테이지가 바뀐 것으로 보지 않는다.
z_L_85CA:
    dec zB0                         ; 2:85CA djnz L_85E6                        B = 4일 때만 이어짐
    bne z_L_85E6
    ldx #<g_state_timer             ; 2:85CC ld hl,g_state_timer                단계 2에서 60으로 맞춘 타이머
    stx zL0
    ldx #>g_state_timer
    stx zH0
    lda (zHL0)                      ; 2:85CF dec (hl)
    dec a
    sta (zHL0)
    beq r2_85D0                     ; 2:85D0 ret nz
    rts
r2_85D0:
    jsr z_clear_timed_item_effects  ; 2:85D1 call clear_timed_item_effects      무적 등 시간제 효과를 끝냄
    cla                             ; 2:85D4 xor a
    sta g_snd_save_lock             ; 2:85D5 ld (g_snd_save_lock),a             채널 저장 잠금을 무조건 해제
    lda g_stage_map_cursor          ; 2:85D8 ld a,(g_stage_map_cursor)          고른 스테이지
    jsr z_restart_set_stage_start   ; 2:85DB call restart_set_stage_start       열 1, 스크롤 위치 1Fh, 좌표 (80h, 90h)로 재시작 기록
    jsr z_area_change               ; 2:85DE call area_change                   기록한 지역을 적재
    lda #$05                        ; 2:85E1 ld a,005h                          5 = 플레이
    jmp z_set_state                 ; 2:85E3 jp set_state

; 단계 0: 스테이지 지도가 있으면 지도 타일을 올리고 화면을 보관한다.
z_L_85E6:
    lda g_stage_map_count           ; 2:85E6 ld a,(g_stage_map_count)
                                    ; 2:85E9 or a
    beq z_L_85C5                    ; 2:85EA jr z,L_85C5                        지도가 없으면 바로 플레이로
    jsr z_load_stage_map_tiles      ; 2:85EC call load_stage_map_tiles          지도용 타일
    ldx #<$4020                     ; 2:85EF ld hl,04020h                       화면 X = 40h, Y = 20h
    stx zL0
                                    ; 2:85F2 ld bc,0f860h                       폭 F8h, 높이 60h
    jsr z_map_screen_save_window    ; 2:85F5 call map_screen_save_window        덮을 부분을 보관
    lda #$2F                        ; 2:85F8 ld a,02fh                          2Fh = 지도 화면을 여는 효과음
    jsr sound_request               ; 2:85FA call sound_request
    jmp z_next_substate             ; 2:85FD jp next_substate

; ---- player_set_restart_after_death   원본 2:882C  (원본 파일 482Ch)
; 사망 뒤 재시작할 위치를 정한다. 뱅크 6의 암호 만들기에서도 부른다.
; 일반 지역(열 0~2)은 안전 위치 g_safe_*를 화면 Y 50h에 맞춰 쓴다.
; 보스 구역(열 3)은 고정 위치를 쓰고 g_restart_area는 바꾸지 않는다. 출력: g_restart_*. 파괴: A, DE, HL, F
z_player_set_restart_after_death:
    lda g_column                    ; 2:882C ld a,(g_column)
    cmp #$03                        ; 2:882F cp 003h                            3 = 보스 구역
    bcs z_L_8845                    ; 2:8831 jr nc,L_8845                       고정 위치로
    lda g_stage                     ; 2:8833 ld a,(g_stage)
                                    ; 2:8836 cp 005h                            비교 결과를 쓰는 곳이 없음
    bra z_L_8854                    ; 2:8838 jr L_8854

; 고정 위치: 좌표 (80h, 80h), 스크롤 위치 1Fh.
z_L_8845:
    lda #$80                        ; 2:8845 ld a,080h                          화면 가운데
    sta g_restart_x                 ; 2:8847 ld (g_restart_x),a
    sta g_restart_y                 ; 2:884A ld (g_restart_y),a
    ldx #<$001F                     ; 2:884D ld hl,0001fh                       스테이지를 시작할 때와 같은 스크롤 위치
    stx zL0
    stz zH0
    ldx zL0                         ; 2:8850 ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    rts                             ; 2:8853 ret

; 안전 위치에서 재시작: 같은 지형 위에 서도록 스크롤 위치를 다시 계산한다.
; 재시작 스크롤 위치 = (안전 위치의 스크롤 위치 + 10 - 안전 Y/8) mod 192. 10은 화면 Y 50h의 타일 행이다.
z_L_8854:
    lda #$50                        ; 2:8854 ld a,050h                          재시작할 때의 화면 Y
    sta g_restart_y                 ; 2:8856 ld (g_restart_y),a
    lda g_safe_x                    ; 2:8859 ld a,(g_safe_x)                    X는 그대로
    sta g_restart_x                 ; 2:885C ld (g_restart_x),a
    lda g_safe_y                    ; 2:885F ld a,(g_safe_y)
    lsr a                           ; 2:8862 rrca                               세 번 돌려
    lsr a                           ; 2:8863 rrca
    lsr a                           ; 2:8864 rrca
    and #$1F                        ; 2:8865 and 01fh                           Y/8 = 화면에서의 타일 행
    sec                             ; 2:8867 sub 00ah                           50h/8 = 10행과의 차이
    sbc #$0A
    eor #$FF                        ; 2:8869 neg                                10 - 행. 위쪽에 있었으면 양수
    inc a
    sta zE0                         ; 2:886B ld e,a                             부호 있는 값을 DE로 넓힘
    asl a                           ; 2:886C rlca                               부호를 carry로
    lda #$00                        ; 2:886D sbc a,a                            0 또는 FFh
    adc #$FF
    eor #$FF
    sta zD0                         ; 2:886E ld d,a
    ldx g_safe_pos                  ; 2:886F ld hl,(g_safe_pos)
    stx zL0
    ldx g_safe_pos+1
    stx zH0
    clc                             ; 2:8872 add hl,de                          그만큼 스크롤 위치를 옮김
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    jsr z_mod_192                   ; 2:8873 call mod_192                       0~191로 맞춤
    ldx zL0                         ; 2:8876 ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    cla                             ; 2:8879 xor a
    sta g_restart_height            ; 2:887A ld (g_restart_height),a            땅에 선 채로 시작
    lda g_safe_area                 ; 2:887D ld a,(g_safe_area)
    sta g_restart_area              ; 2:8880 ld (g_restart_area),a
    rts                             ; 2:8883 ret

; ---- mod_192   원본 2:8884  (원본 파일 4884h)
; 스크롤 위치를 0~191로 맞춘다. 지도 한 바퀴 = 48블록 x 4행 = 192행.
; 입력: HL(부호 있음). 출력: HL = 0~191. 파괴: A, DE, F. 뱅크 1에서도 부른다.
z_mod_192:
    lda zH0                         ; 2:8884 ld a,h                             부호 확인
                                    ; 2:8885 or a
    php                             ; 2:8886 ld de,000c0h                       192행
    ldx #<$00C0
    stx zE0
    stz zD0
    plp
    bmi z_L_8896                    ; 2:8889 jp m,L_8896                        음수면 더해 가는 쪽으로

; 0 이상: 192보다 작아질 때까지 뺀다.
z_L_888C:
                                    ; 2:888C or a                               carry를 지우고 빼고 다시 더해 HL < 192인지 본다
    sec                             ; 2:888D sbc hl,de
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    clc                             ; 2:888F add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    bcc r2_8890                     ; 2:8890 ret c                              HL < 192면 끝
    rts
r2_8890:
                                    ; 2:8891 or a
    sec                             ; 2:8892 sbc hl,de                          192를 뺌
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    bra z_L_888C                    ; 2:8894 jr L_888C

; 음수: 0~191에 들어올 때까지 192를 더한다.
z_L_8896:
                                    ; 2:8896 or a                               위와 같은 방법의 비교
    sec                             ; 2:8897 sbc hl,de
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    clc                             ; 2:8899 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    bcc r2_889A                     ; 2:889A ret c                              0~191에 들어옴
    rts
r2_889A:
    clc                             ; 2:889B add hl,de                          192를 더함
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    bra z_L_8896                    ; 2:889C jr L_8896

; ---- equip_reset_on_continue   원본 2:8EB4  (원본 파일 4EB4h)
; 컨티뉴할 때 장비를 정리한다. 장비 보존 횟수(아이템 09h)가 있으면 1회 쓰고 전부 지킨다.
; 없으면 L_8F2B로 가서 무기, 구입용 자원, 아이템 효과를 지운다.
; 파괴: AF, HL (지울 때는 BC, DE도). 호출: 뱅크 0 4487h(컨티뉴를 골랐을 때).
z_equip_reset_on_continue:
    ldx #<g_keep_equip_stock        ; 2:8EB4 ld hl,g_keep_equip_stock           장비 보존 횟수
    stx zL0
    ldx #>g_keep_equip_stock
    stx zH0
    lda (zHL0)                      ; 2:8EB7 ld a,(hl)
                                    ; 2:8EB8 or a
    beq z_L_8F2B                    ; 2:8EB9 jp z,L_8F2B                        0이면 장비를 지운다
    lda (zHL0)                      ; 2:8EBC dec (hl)                           1회 쓰고 모두 유지
    dec a
    sta (zHL0)
    rts                             ; 2:8EBD ret

; 장비 보존이 없을 때의 정리. 무기, 구입용 자원, 탄 수와 수명, 아이템 칸을 지운다.
; 탄 수명을 0으로 두므로, 수명을 다시 정하기 전의 탄은 0에서 1씩 빼며 세어 256틱 동안 난다.
z_L_8F2B:
    cla                             ; 2:8F2B xor a
    sta g_weapon_flag_c847          ; 2:8F2C ld (g_weapon_flag_c847),a          쓰기만 하는 값
    sta g_weapon                    ; 2:8F2F ld (g_weapon),a                    기본 무기
    sta g_powerup_currency          ; 2:8F32 ld (g_powerup_currency),a          구입용 자원 0
    sta g_shot_lifetime             ; 2:8F35 ld (g_shot_lifetime),a             0은 실제로 256틱 (새 게임은 10h)
    inc a                           ; 2:8F38 inc a
    sta g_shot_max                  ; 2:8F39 ld (g_shot_max),a                  탄 수 제한 1
    ldx #<g_item_speed_lv           ; 2:8F3C ld hl,g_item_speed_lv              아이템 01h의 칸부터
    stx zL0
    ldx #>g_item_speed_lv
    stx zH0
    ldx #<$0037                     ; 2:8F3F ld bc,00037h                       38h바이트 = C850h~C887h (아이템 01h~0Eh)
    stx zC0
    stz zB0
    jsr z_mem_clear_bc_plus_1       ; 2:8F42 call mem_clear_bc_plus_1           HL부터 BC+1바이트를 0으로
    rts                             ; 2:8F45 ret

; ---- rnd   원본 2:987F  (원본 파일 587Fh)
; 의사 난수를 만든다. 출력: A = g_rnd_value(이전 값 XOR 카운터가 가리키는 주소의 바이트). 파괴: F, HL
; 호출: 뱅크 1, 2, 3, 6의 여러 곳.
; 9886h~9889h의 계산 결과는 쓰이지 않는다. H를 50h~5Fh로 제한하려던 ld h,a가 빠진 것으로 보인다(추정).
; 그래서 0000h~FFFFh의 아무 주소나 읽는다.
z_rnd:
    ldx g_rnd_counter               ; 2:987F ld hl,(g_rnd_counter)              부를 때마다 1 늘어나는 16비트 주소
    stx zL0
    ldx g_rnd_counter+1
    stx zH0
    inc zL0                         ; 2:9882 inc hl
    bne m2_9882
    inc zH0
m2_9882:
    ldx zL0                         ; 2:9883 ld (g_rnd_counter),hl
    stx g_rnd_counter
    ldx zH0
    stx g_rnd_counter+1
    lda zH0                         ; 2:9886 ld a,h                             여기부터 세 명령의 결과는 버려짐
    and #$0F                        ; 2:9887 and 00fh
                                    ; 2:9889 or 050h
    lda g_rnd_value                 ; 2:988B ld a,(g_rnd_value)                 바로 앞의 계산을 덮어씀
; [이식] 원본은 카운터를 주소 삼아 읽은 바이트를 xor하는 난수다. 읽히는 메모리가 달라지므로 커널의 rnd_xor에 맡긴다.
;        원본 2:988E~988E: xor (hl)
    jsr rnd_xor                     ; 2:988E call rnd_xor
    sta g_rnd_value                 ; 2:988F ld (g_rnd_value),a                 다음 난수의 바탕값
    rts                             ; 2:9892 ret

; z_rnd_x = 원본 2:987F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_rnd_x:
    ldx g_rnd_counter               ; 2:987F ld hl,(g_rnd_counter)              부를 때마다 1 늘어나는 16비트 주소
    stx zL1
    ldx g_rnd_counter+1
    stx zH1
    inc zL1                         ; 2:9882 inc hl
    bne m2_9882_2
    inc zH1
m2_9882_2:
    ldx zL1                         ; 2:9883 ld (g_rnd_counter),hl
    stx g_rnd_counter
    ldx zH1
    stx g_rnd_counter+1
    lda zH1                         ; 2:9886 ld a,h                             여기부터 세 명령의 결과는 버려짐
    and #$0F                        ; 2:9887 and 00fh
                                    ; 2:9889 or 050h
    lda g_rnd_value                 ; 2:988B ld a,(g_rnd_value)                 바로 앞의 계산을 덮어씀
; [이식] 원본은 카운터를 주소 삼아 읽은 바이트를 xor하는 난수다. 읽히는 메모리가 달라지므로 커널의 rnd_xor에 맡긴다.
;        원본 2:988E~988E: xor (hl)
    jsr rnd_xor                     ; 2:988E call rnd_xor
    sta g_rnd_value                 ; 2:988F ld (g_rnd_value),a                 다음 난수의 바탕값
    rts                             ; 2:9892 ret
