; =============================================================================================
; 아이템 정보 창과 조각상 메시지
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- item_info_screen_update   원본 6:BA4B  (원본 파일 DA4Bh)
; 상태 17: F3 아이템 정보 화면. 단계 0 창 열기 → 1 보유 아이템 그리기 → 2 키 대기 → 3 닫고 플레이로.
; 입력: B = g_substate. 파괴: 모든 주 레지스터. 호출: 뱅크 0 state17_key_F3(4662h).
z_item_info_screen_update:
    lda zB0                         ; 6:BA4B ld a,b
    dec a                           ; 6:BA4C dec a
    beq z_b06_L_BA9A                ; 6:BA4D jp z,b06_L_BA9A                    단계 1: 아이템 그리기
    dec a                           ; 6:BA50 dec a
    beq z_b06_L_BAA0                ; 6:BA51 jp z,b06_L_BAA0                    단계 2: 키 대기
    bpl z_b06_L_BAA8                ; 6:BA54 jp p,b06_L_BAA8                    단계 3 이상: 닫기. 단계 0은 음수라 통과
    ldx #<$1720                     ; 6:BA57 ld hl,01720h                       창의 왼쪽 위: x = 17h, y = 20h
    stx zL0
    ldx #>$1720
    stx zH0
    ldx #<$1018                     ; 6:BA5A ld de,01018h                       가려질 화면을 페이지 1의 x = 10h, y = 18h에 보관
    stx zE0
    lda #$CC                        ; 6:BA5D ld a,0cch                          색 12로 채운 바탕(테두리가 됨)
    ldx #<$D058                     ; 6:BA5F ld bc,0d058h                       폭 D0h, 높이 58h
    stx zC0
    ldx #>$D058
    stx zB0
    jsr z_popup_window_open_at_de   ; 6:BA62 call popup_window_open_at_de       스크롤도 멈춤(g_scroll_freeze bit1)
    lda #$FF                        ; 6:BA65 ld a,0ffh                          색 15로 안쪽을 채움
    ldx #<$1923                     ; 6:BA67 ld hl,01923h                       테두리에서 안으로: x = 19h, y = 23h
    stx zL0
    ldx #>$1923
    stx zH0
    ldx #<$CA52                     ; 6:BA6A ld bc,0ca52h                       폭 CAh, 높이 52h
    stx zC0
    ldx #>$CA52
    stx zB0
    jsr z_fill_rect_scrolled        ; 6:BA6D call fill_rect_scrolled
    ldx #<(d_text_b06_BA87)         ; 6:BA70 ld hl,text_b06_BA87                제목 ITEM INFORMATION
    stx zL0
    ldx #>(d_text_b06_BA87)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 6:BA73 call draw_text_list_scrolled
    jsr z_next_substate             ; 6:BA76 call next_substate                 다음 틱부터 단계 1
                                    ; 6:BA79 ld de,06810h                       DE와 BC는 sprites_disable이 쓰지 않는 값
                                    ; 6:BA7C ld bc,0e068h
                                    ; 6:BA7F call sprites_disable               창을 가리지 않게 스프라이트를 끔
    lda #$34                        ; 6:BA82 ld a,034h                          34h = 창을 여는 효과음
    jmp sound_request_filtered      ; 6:BA84 jp sound_request_filtered

; 아이템 정보 화면 단계 1: 가진 아이템을 모두 그리고 다음 단계로 간다.
z_b06_L_BA9A:
    jsr z_item_info_draw_owned_items ; 6:BA9A call item_info_draw_owned_items    한 틱에 전부 그림
    jmp z_next_substate             ; 6:BA9D jp next_substate

; 아이템 정보 화면 단계 2: 아무 입력이나 새로 눌릴 때까지 기다린다.
z_b06_L_BAA0:
    lda g_input_pressed             ; 6:BAA0 ld a,(g_input_pressed)             새로 눌린 입력
                                    ; 6:BAA3 or a
    bne r6_BAA4                     ; 6:BAA4 ret z                              없으면 계속 표시
    rts
r6_BAA4:
    jmp z_next_substate             ; 6:BAA5 jp next_substate                   닫는 단계로

; 아이템 정보 화면 단계 3: 창을 닫고 팔레트, 스프라이트, 타일 그림을 되돌린 뒤 플레이로 돌아간다.
z_b06_L_BAA8:
    ldx #<$1720                     ; 6:BAA8 ld hl,01720h                       창의 왼쪽 위
    stx zL0
    ldx #>$1720
    stx zH0
    ldx #<$1018                     ; 6:BAAB ld de,01018h                       보관해 둔 페이지 1의 위치
    stx zE0
    ldx #>$1018
    stx zD0
    ldx #<$D058                     ; 6:BAAE ld bc,0d058h                       폭 D0h, 높이 58h
    stx zC0
    ldx #>$D058
    stx zB0
    jsr z_popup_window_close_from_de ; 6:BAB1 call popup_window_close_from_de    가려진 화면을 되돌림. 스크롤 정지 요청도 끔
    jsr z_load_area_palettes        ; 6:BAB4 call load_area_palettes
                                    ; 6:BAB7 call sprites_enable
                                    ; 6:BABA call reload_area_tile_graphics
    ldx #$05                        ; 6:BABD ld b,005h                          상태 5 = 플레이
    stx zB0
    jmp z_set_state_from_b          ; 6:BABF jp set_state_from_b

; ---- item_info_draw_owned_items   원본 6:BAC2  (원본 파일 DAC2h)
; 아이템 칸 41개를 훑어 0이 아닌 것만 그린다.
; 파괴: 모든 주 레지스터. 호출: 아이템 정보 화면 단계 1.
z_item_info_draw_owned_items:
    ldx #<g_item_speed_lv           ; 6:BAC2 ld hl,g_item_speed_lv              아이템 01h의 칸
    stx zL0
    ldx #>g_item_speed_lv
    stx zH0
    ldx #<$0004                     ; 6:BAC5 ld de,00004h                       칸의 간격 = 4바이트
    stx zE0
    stz zD0
    ldx #$29                        ; 6:BAC8 ld b,029h                          29h = 41개. B가 아이템 번호 계산에도 쓰임
    stx zB0
z_b06_L_BACA:
    lda (zHL0)                      ; 6:BACA ld a,(hl)                          칸의 첫 바이트 = 개수, 단계, 보유 표시
                                    ; 6:BACB or a
    php                             ; 6:BACC push hl
    ply
    ldx zH0
    phx
    ldx zL0
    phx
    phy
    plp
    php                             ; 6:BACD push de
    ply
    ldx zD0
    phx
    ldx zE0
    phx
    phy
    plp
    php                             ; 6:BACE push bc
    ply
    ldx zB0
    phx
    ldx zC0
    phx
    phy
    plp
    beq r6_BACF                     ; 6:BACF call nz,item_info_draw_one_item    가진 것만 그림
    jsr z_item_info_draw_one_item
r6_BACF:
    plx                             ; 6:BAD2 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 6:BAD3 pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 6:BAD4 pop hl
    stx zL0
    plx
    stx zH0
    clc                             ; 6:BAD5 add hl,de                          다음 아이템 칸
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 6:BAD6 djnz b06_L_BACA
    bne z_b06_L_BACA
    rts                             ; 6:BAD8 ret

; ---- item_info_draw_one_item   원본 6:BAD9  (원본 파일 DAD9h)
; 아이템 하나의 그림을 정해진 자리에 그리고, 필요하면 개수도 쓴다.
; 입력: A = 칸의 값, B = 2Ah - 아이템 번호. 파괴: AF, BC, DE, HL. 호출: item_info_draw_owned_items.
; 자리는 tbl_item_info_pos에서 읽는다. x가 0이면 그리지 않고, x의 bit0이 1이면 그림만 그린다.
z_item_info_draw_one_item:
    sta g_item_count_tmp            ; 6:BAD9 ld (g_item_count_tmp),a            개수를 숫자 출력용으로 보관
    lda #$2A                        ; 6:BADC ld a,02ah                          아이템 번호 = 2Ah - B (1~29h)
    sec                             ; 6:BADE sub b
    sbc zB0
    sta g_scratch+1                 ; 6:BADF ld (0e801h),a                      g_scratch에 만드는 임시 아이템 칸의 +1 = 번호
    ldx #<(d_tbl_item_info_pos)     ; 6:BAE2 ld de,tbl_item_info_pos
    stx zE0
    ldx #>(d_tbl_item_info_pos)
    stx zD0
    dec a                           ; 6:BAE5 dec a                              표 색인 = 번호 - 1
    jsr z_read_word_table_de        ; 6:BAE6 call read_word_table_de            E = 화면 y, D = 화면 x
    lda zD0                         ; 6:BAE9 ld a,d
                                    ; 6:BAEA or a                               x = 0이면 이 화면에 나오지 않는 아이템
    bne r6_BAEB                     ; 6:BAEB ret z
    rts
r6_BAEB:
    rmb0 zD0                        ; 6:BAEC res 0,d                            표시용 bit0을 지워 실제 x로
    lsr a                           ; 6:BAEE rrca                               원래 x의 bit0을 carry로
    bcs z_b06_L_BB03                ; 6:BAEF jr c,b06_L_BB03                    1이면 개수를 쓰지 않음
    ldx zD0                         ; 6:BAF1 push de
    phx
    ldx zE0
    phx
    ldx #<g_item_count_tmp          ; 6:BAF2 ld hl,g_item_count_tmp             숫자로 쓸 값 (BCD로 해석됨)
    stx zL0
    ldx #>g_item_count_tmp
    stx zH0
    ldx #$01                        ; 6:BAF5 ld b,001h                          1바이트 = 두 자리
    stx zB0
    lda zD0                         ; 6:BAF7 ld a,d
    clc                             ; 6:BAF8 add a,010h                         그림 오른쪽, x + 10h
    adc #$10
    sta zD0                         ; 6:BAFA ld d,a
    lda zE0                         ; 6:BAFB ld a,e
    clc                             ; 6:BAFC add a,004h                         그림 위쪽에서 4픽셀 아래
    adc #$04
    sta zE0                         ; 6:BAFE ld e,a
    jsr z_draw_bcd_digits           ; 6:BAFF call draw_bcd_digits               개수 두 자리
    plx                             ; 6:BB02 pop de
    stx zE0
    plx
    stx zD0

; 임시 아이템 칸을 채워 뱅크 1의 아이템 그림 루틴에 넘긴다.
z_b06_L_BB03:
    ldx #<g_scratch                 ; 6:BB03 ld hl,g_scratch                    임시 아이템 칸 E800h
    stx zL0
    ldx #>g_scratch
    stx zH0
    lda zE0                         ; 6:BB06 ld a,e
    sta g_scratch+2                 ; 6:BB07 ld (0e802h),a                      +2 = 화면 y
    lda zD0                         ; 6:BB0A ld a,d
    sta g_scratch+3                 ; 6:BB0B ld (0e803h),a                      +3 = 화면 x
    bra z_item_state2_show_icon     ; 6:BB0E jp item_state2_show_icon           번호에 맞는 16x16 그림을 그림

; ---- item_state2_show_icon   원본 1:7B5E  (원본 파일 3B5Eh)
; 상태 2: 아이템 그림을 그리고 상태 3(대기)으로 넘긴다. 입력: HL = 아이템 칸(+0).
; 뱅크 6의 아이템 정보 화면(BB0Eh)도 E800h에 임시 칸을 만들어 이 루틴으로 그림을 그린다.
z_item_state2_show_icon:
    lda #$03                        ; 1:7B5E ld (hl),003h                       상태 3: 이제 주울 수 있음
    sta (zHL0)
    inc zL0                         ; 1:7B60 inc l
    lda (zHL0)                      ; 1:7B61 ld a,(hl)                          +1 = 아이템 번호
    cmp #$10                        ; 1:7B62 cp 010h                            10h 이상은 바탕 위에 한자를 얹는 그림
    bcs z_L_7B7D                    ; 1:7B64 jr nc,L_7B7D                       영목과 마음의 구슬은 바탕부터
    jmp z_item_draw_icon

; 번호 10h 이상(영목, 마음의 구슬): 바탕 그림을 먼저 그리고 그 위에 한자 그림을 얹는다.
z_L_7B7D:
    ldx zH0                         ; 1:7B7D push hl
    phx
    ldx zL0
    phx
    pha                             ; 1:7B7E push af
    php
    cmp #$24                        ; 1:7B7F cp 024h                            24h 이상은 마음의 구슬
    lda #$0C                        ; 1:7B81 ld a,00ch                          0Ch + 1Fh = 그림 2Bh: 흰 구슬 (carry는 그대로)
    bcs z_L_7B87                    ; 1:7B83 jr nc,L_7B87                       구슬이면 0Ch 그대로
    lda #$06                        ; 1:7B85 ld a,006h                          06h + 1Fh = 그림 25h: 나무판
z_L_7B87:
    jsr z_item_draw_icon            ; 1:7B87 call item_draw_icon                바탕을 먼저 그림
    ply                             ; 1:7B8A pop af
    pla
    plx                             ; 1:7B8B pop hl
    stx zL0
    plx
    stx zH0
    sec                             ; 1:7B8C sub 010h                           표는 번호 10h부터
    sbc #$10
    ldx #<(d_tbl_item_icon)         ; 1:7B8E ld de,tbl_item_icon                한자 그림 번호 표
    stx zE0
    ldx #>(d_tbl_item_icon)
    stx zD0
    jsr z_add_de_a                  ; 1:7B91 call add_de_a
    lda (zDE0)                      ; 1:7B94 ld a,(de)                          A = 한자 그림 번호
    jmp z_L_7B68                    ; 1:7B95 jr L_7B68                          바탕 위에 겹쳐 그림

; ---- message_screen_update   원본 6:BB69  (원본 파일 DB69h)
; 상태 18: 조각상의 메시지 창. 단계 0 창 열기 → 1 한 틱에 한 글자씩 표시 → 2 이상 키를 기다려 닫기.
; 입력: B = g_substate, g_message_no. 파괴: 모든 주 레지스터. 호출: 뱅크 0 state18_message(4675h).
; 메시지 번호는 조각상(뱅크 2 95B1h)과, 구슬이 모자란 스테이지 6 보스 입구(뱅크 3 B077h, 40번)가 넣는다.
z_message_screen_update:
    lda zB0                         ; 6:BB69 ld a,b
    dec a                           ; 6:BB6A dec a
    bne *+5                         ; 6:BB6B jp z,b06_L_BBBF                    단계 1: 글자 표시
    jmp z_b06_L_BBBF
    bmi *+5                         ; 6:BB6E jp p,b06_L_BD0C                    단계 2 이상: 닫기 대기. 단계 0은 음수라 통과
    jmp z_b06_L_BD0C
    jsr z_load_message_window_tiles ; 6:BB71 call load_message_window_tiles     창에 넣을 그림의 타일을 올림 (지역 타일을 덮어 씀)
    ldx #<$1720                     ; 6:BB74 ld hl,01720h                       창의 왼쪽 위: x = 17h, y = 20h
    stx zL0
    ldx #>$1720
    stx zH0
    ldx #<$1018                     ; 6:BB77 ld de,01018h                       가려질 화면을 페이지 1의 x = 10h, y = 18h에 보관
    stx zE0
    lda #$CC                        ; 6:BB7A ld a,0cch                          색 12로 채운 바탕(테두리가 됨)
    ldx #<$D060                     ; 6:BB7C ld bc,0d060h                       폭 D0h, 높이 60h
    stx zC0
    ldx #>$D060
    stx zB0
    jsr z_popup_window_open_at_de   ; 6:BB7F call popup_window_open_at_de
    lda #$FF                        ; 6:BB82 ld a,0ffh                          색 15로 안쪽을 채움
    ldx #<$1923                     ; 6:BB84 ld hl,01923h                       테두리에서 안으로: x = 19h, y = 23h
    stx zL0
    ldx #>$1923
    stx zH0
    ldx #<$CA5A                     ; 6:BB87 ld bc,0ca5ah                       폭 CAh, 높이 5Ah
    stx zC0
    ldx #>$CA5A
    stx zB0
    jsr z_fill_rect_scrolled        ; 6:BB8A call fill_rect_scrolled
    jsr z_message_box_init          ; 6:BB8D call message_box_init              첫 글자부터 표시하도록 준비
    jsr z_next_substate             ; 6:BB90 call next_substate                 다음 틱부터 단계 1
                                    ; 6:BB93 call sprites_disable               창을 가리지 않게 스프라이트를 끔
    ldx #<g_probes                  ; 6:BB96 ld hl,g_probes                     32x32칸 타일 버퍼로 빌려 쓰는 영역 EA00h
    stx zL0
    ldx #>g_probes
    stx zH0
    ldx #<$03FF                     ; 6:BB99 ld bc,003ffh                       400h바이트를 0(빈칸)으로
    stx zC0
    ldx #>$03FF
    stx zB0
    jsr z_mem_clear_bc_plus_1       ; 6:BB9C call mem_clear_bc_plus_1
    ldx #<(d_tilemap_message_window) ; 6:BB9F ld hl,tilemap_message_window       글 위쪽에 놓을 그림의 타일 배치
    stx zL0
    ldx #>(d_tilemap_message_window)
    stx zH0
    ldx #<$4728                     ; 6:BBA2 ld de,04728h                       x = 47h, y = 28h → 8열, 5행
    stx zE0
    ldx #>$4728
    stx zD0
    ldx #<$1006                     ; 6:BBA5 ld bc,01006h                       가로 16칸, 세로 6칸
    stx zC0
    ldx #>$1006
    stx zB0
    jsr z_copy_tile_rect_to_buffer_ea00 ; 6:BBA8 call copy_tile_rect_to_buffer_ea00 EA00h 버퍼에 배치를 넣음
    ldx #<$0808                     ; 6:BBAB ld de,00808h                       여기의 DE와 BC는 아래 루틴이 쓰지 않음
    stx zE0
    ldx #>$0808
    stx zD0
    ldx #<$1006                     ; 6:BBAE ld bc,01006h
    stx zC0
    ldx #>$1006
    stx zB0
    ldx #<(d_palette_b05_9E18)      ; 6:BBB1 ld hl,palette_b05_9E18             메시지 창의 색 7, 11, 12 (뱅크 5)
    stx zL0
    ldx #>(d_palette_b05_9E18)
    stx zH0
    jsr z_palette_load_list_banked4 ; 6:BBB4 call palette_load_list_banked4
    jsr z_draw_buffer_ea00_screen   ; 6:BBB7 call draw_buffer_ea00_screen       버퍼에서 0이 아닌 칸만 화면에 그림
    lda #$34                        ; 6:BBBA ld a,034h                          34h = 창을 여는 효과음
    jmp sound_request               ; 6:BBBC jp sound_request

; 메시지 창 단계 1: 원문을 E800h에 펼친 뒤, 이번 틱에 보일 글자 하나를 그린다.
; 매 틱 처음부터 다시 펼치고 다시 센다.
z_b06_L_BBBF:
    lda #$78                        ; 6:BBBF ld a,078h                          78h = 120. 상태 18에는 이 값을 줄이는 코드가 없음
    sta g_state_timer               ; 6:BBC1 ld (g_state_timer),a
    lda g_message_no                ; 6:BBC4 ld a,(g_message_no)                메시지 번호 = (스테이지-1)*8 + 조각상 번호
    ldx #<(d_tbl_message_ptr)       ; 6:BBC7 ld hl,tbl_message_ptr
    stx zL0
    ldx #>(d_tbl_message_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 6:BBCA call read_word_table_hl            HL = 메시지 원문
    jsr z_text_expand_to_e800       ; 6:BBCD call text_expand_to_e800           낱말 코드를 풀어 E800h로
    bra z_b06_L_BC13                ; 6:BBD0 jr b06_L_BC13                      글자 그리기로

; 펼친 글을 처음부터 세어 g_msg_char_count번째 글자까지 커서를 옮기고, 그 글자만 그린다.
; D = 글자 열, E = 글자 행, BC = 센 글자 수. 글이 끝나면 다음 단계로 넘어간다.
z_b06_L_BC13:
    jsr z_message_box_set_window    ; 6:BC13 call message_box_set_window
    stz zC0                         ; 6:BC16 ld bc,00000h                       센 글자 수
    stz zB0
    lda g_msg_win_left              ; 6:BC19 ld a,(g_msg_win_left)
    dec a                           ; 6:BC1C dec a                              커서는 먼저 움직이고 그리므로 한 칸 왼쪽에서 시작
    sta zD0                         ; 6:BC1D ld d,a
    lda g_msg_win_top               ; 6:BC1E ld a,(g_msg_win_top)
    sta zE0                         ; 6:BC21 ld e,a                             첫 줄
    ldx #<g_scratch                 ; 6:BC22 ld hl,g_scratch                    펼친 글
    stx zL0
    ldx #>g_scratch
    stx zH0
z_b06_L_BC25:
    ldx zB0                         ; 6:BC25 push bc
    phx
    ldx zC0
    phx
    jsr z_message_next_char         ; 6:BC26 call message_next_char             글자 하나만큼 커서를 옮김
    plx                             ; 6:BC29 pop bc
    stx zC0
    plx
    stx zB0
; [이식] 돌아갈 주소를 버리고 빠져나가던 것을 바로 뛰는 것으로 바꿨다.
;        원본 6:BC2A~BC2C: call c,message_end_next_substate_or_trap
    bcc *+5                         ; 6:BC2A jp c,next_substate
    jmp z_next_substate
    inc zC0                         ; 6:BC2D inc bc
    bne m6_BC2D
    inc zB0
m6_BC2D:
                                    ; 6:BC2E or a                               아래 뺄셈을 위해 carry를 0으로
    ldx zH0                         ; 6:BC2F push hl
    phx
    ldx zL0
    phx
    ldx g_msg_char_count            ; 6:BC30 ld hl,(g_msg_char_count)           이번 틱에 그릴 글자의 번호
    stx zL0
    ldx g_msg_char_count+1
    stx zH0
    sec                             ; 6:BC33 sbc hl,bc
    sax
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    ora zL0
    sax
    php                             ; 6:BC35 pop hl
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
    bne z_b06_L_BC25                ; 6:BC36 jr nz,b06_L_BC25                   아직 그 글자가 아님
    inc zC0                         ; 6:BC38 inc bc                             다음 틱에는 한 글자 더
    bne m6_BC38
    inc zB0
m6_BC38:
    ldx zC0                         ; 6:BC39 ld (g_msg_char_count),bc
    stx g_msg_char_count
    ldx zB0
    stx g_msg_char_count+1
    cmp #$7E                        ; 6:BC3D cp 07eh                            A는 글자가 아니라 커서 계산의 나머지라서 7Eh가 될 수 없음
    beq z_b06_L_BC86                ; 6:BC3F jr z,b06_L_BC86                    그래서 영역 지우기로는 가지 않음
    lda g_msg_win_top               ; 6:BC41 ld a,(g_msg_win_top)               몇째 줄인지 구함
    sec                             ; 6:BC44 sub e
    sbc zE0
    eor #$FF                        ; 6:BC45 neg                                줄 번호 = 현재 행 - 위쪽 행
    inc a
    asl a                           ; 6:BC47 add a,a                            4배
    asl a                           ; 6:BC48 add a,a
    sta zC0                         ; 6:BC49 ld c,a
    asl a                           ; 6:BC4A add a,a                            8배
    clc                             ; 6:BC4B add a,c                            줄 간격 = 12픽셀
    adc zC0
    sta zE0                         ; 6:BC4C ld e,a
    lda g_msg_win_top               ; 6:BC4D ld a,(g_msg_win_top)
    asl a                           ; 6:BC50 add a,a                            위쪽 행 * 8 = 픽셀
    asl a                           ; 6:BC51 add a,a
    asl a                           ; 6:BC52 add a,a
    clc                             ; 6:BC53 add a,e
    adc zE0
    sta zE0                         ; 6:BC54 ld e,a                             E = 화면 y
    lda zD0                         ; 6:BC55 ld a,d
    asl a                           ; 6:BC56 add a,a                            열 * 8
    asl a                           ; 6:BC57 add a,a
    asl a                           ; 6:BC58 add a,a
    sta zD0                         ; 6:BC59 ld d,a                             D = 화면 x
    ldx zL0                         ; 6:BC5A dec hl                             방금 처리한 글자로 되돌아감
    bne m6_BC5A
    dec zH0
m6_BC5A:
    dec zL0
    lda (zHL0)                      ; 6:BC5B ld a,(hl)
    cmp #$80                        ; 6:BC5C cp 080h                            80h 이상은 한자 그림
    bcs z_b06_L_BC65                ; 6:BC5E jr nc,b06_L_BC65
    clc                             ; 6:BC60 add a,030h                         메시지 글자 코드 + 30h = 글꼴의 문자 코드
    adc #$30
    jmp z_draw_char_scrolled        ; 6:BC62 jp draw_char_scrolled              글자 하나를 그리고 끝

; 80h 이상의 글자: 16x16 한자 그림을 복사한다. 두 칸을 차지하며 커서는 둘째 칸에 있다.
z_b06_L_BC65:
    sec                             ; 6:BC65 sub 080h                           그림 번호
    sbc #$80
    ldx zD0                         ; 6:BC67 push de
    phx
    ldx zE0
    phx
    jsr z_tile16_index_to_sheet_xy  ; 6:BC68 call tile16_index_to_sheet_xy      원본 그림 시트에서의 위치
    ldx zE0                         ; 6:BC6B ex de,hl                           HL = 원본 위치
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 6:BC6C pop de
    stx zE0
    plx
    stx zD0
    lda zD0                         ; 6:BC6D ld a,d
    sec                             ; 6:BC6E sub 008h                           첫째 칸으로 8픽셀 왼쪽
    sbc #$08
    sta zD0                         ; 6:BC70 ld d,a
    lda zE0                         ; 6:BC71 ld a,e
    sec                             ; 6:BC72 sub 004h                           줄 가운데에 맞게 4픽셀 위
    sbc #$04
    sta zE0                         ; 6:BC74 ld e,a
    lda #$48                        ; 6:BC75 ld a,048h                          48h = 색 0은 건너뛰는 복사 방식
    ldx #<$1010                     ; 6:BC77 ld bc,01010h                       16x16 픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    jmp q_vdp_copy_logical_scrolled ; 6:BC7A jp vdp_copy_logical_scrolled

; 글 영역 전체를 색 0으로 지운다. 제어 코드 7Eh용이지만 BC3Fh의 조건이 맞을 수 없어 실행되지 않는다.
z_b06_L_BC86:
    lda g_msg_win_left              ; 6:BC86 ld a,(g_msg_win_left)              왼쪽 열
    asl a                           ; 6:BC89 add a,a                            8배 = 픽셀
    asl a                           ; 6:BC8A add a,a
    asl a                           ; 6:BC8B add a,a
    sta zH0                         ; 6:BC8C ld h,a                             H = 픽셀 x
    lda g_msg_win_top               ; 6:BC8D ld a,(g_msg_win_top)
    asl a                           ; 6:BC90 add a,a                            8배 = 픽셀
    asl a                           ; 6:BC91 add a,a
    asl a                           ; 6:BC92 add a,a
    sta zL0                         ; 6:BC93 ld l,a                             L = y (세로 스크롤을 더하지 않음)
    lda g_msg_win_width             ; 6:BC94 ld a,(g_msg_win_width)
    asl a                           ; 6:BC97 add a,a                            8배 = 픽셀
    asl a                           ; 6:BC98 add a,a
    asl a                           ; 6:BC99 add a,a
    sta zB0                         ; 6:BC9A ld b,a                             B = 폭
    lda g_msg_win_height            ; 6:BC9B ld a,(g_msg_win_height)
    asl a                           ; 6:BC9E add a,a                            8배 = 픽셀
    asl a                           ; 6:BC9F add a,a
    asl a                           ; 6:BCA0 add a,a
    sta zC0                         ; 6:BCA1 ld c,a                             C = 높이
    stz zD0                         ; 6:BCA2 ld d,000h                          색 0
    jmp q_vdp_fill_rect             ; 6:BCA4 jp vdp_fill_rect

; 메시지 창 단계 2: 입력이 들어오면 창을 닫고 플레이로 돌아간다.
; 타이머가 0이고 데모 중이면 입력 없이 닫는 분기가 있으나, 상태 18에서 타이머를 줄이는 코드를 찾지 못했다.
z_b06_L_BD0C:
    lda g_state_timer               ; 6:BD0C ld a,(g_state_timer)
                                    ; 6:BD0F or a                               단계 1이 넣은 78h가 남아 있는가
    bne z_b06_L_BD19                ; 6:BD10 jr nz,b06_L_BD19                   남아 있으면 입력을 확인
    lda g_flags                     ; 6:BD12 ld a,(g_flags)
    and #$01                        ; 6:BD15 and 001h                           bit0 = 데모 재생 중
    bne z_b06_L_BD1E                ; 6:BD17 jr nz,b06_L_BD1E                   데모면 바로 닫음
z_b06_L_BD19:
    lda g_input_pressed             ; 6:BD19 ld a,(g_input_pressed)             새로 눌린 입력
                                    ; 6:BD1C or a
    bne r6_BD1D                     ; 6:BD1D ret z                              없으면 계속 표시
    rts
r6_BD1D:
z_b06_L_BD1E:
    ldx #<$1720                     ; 6:BD1E ld hl,01720h                       창의 왼쪽 위
    stx zL0
    ldx #>$1720
    stx zH0
    ldx #<$1018                     ; 6:BD21 ld de,01018h                       보관해 둔 페이지 1의 위치
    stx zE0
    ldx #>$1018
    stx zD0
    ldx #<$D060                     ; 6:BD24 ld bc,0d060h                       폭 D0h, 높이 60h
    stx zC0
    ldx #>$D060
    stx zB0
    jsr z_popup_window_close_from_de ; 6:BD27 call popup_window_close_from_de    가려진 화면을 되돌림. 스크롤 정지 요청도 끔
    jsr z_load_area_palettes        ; 6:BD2A call load_area_palettes            메시지 창이 바꾼 색을 되돌림
                                    ; 6:BD2D call sprites_enable
                                    ; 6:BD30 call reload_font_and_area_tiles    덮어 쓴 글꼴과 지역 타일을 다시 올림
    cla                             ; 6:BD33 xor a
    sta g_message_no                ; 6:BD34 ld (g_message_no),a                메시지 번호를 지움
    ldx #<$0005                     ; 6:BD37 ld hl,00005h                       상태 5(플레이), 하위 상태 0
    stx zL0
    stz zH0
    ldx zL0                         ; 6:BD3A ld (g_state),hl                    워드로 써서 g_substate도 함께 지움
    stx g_state
    ldx zH0
    stx g_state+1
    rts                             ; 6:BD3D ret

; ---- text_expand_to_e800   원본 6:BBD2  (원본 파일 DBD2h)
; 메시지 원문을 펼쳐 g_scratch(E800h)에 넣고 끝에 FFh를 붙인다.
; 입력: HL = 원문. 파괴: AF, DE, HL. 호출: 메시지 창 단계 1.
z_text_expand_to_e800:
    ldx #<g_scratch                 ; 6:BBD2 ld de,g_scratch                    펼친 글을 놓을 곳
    stx zE0
    ldx #>g_scratch
    stx zD0
    jsr z_text_expand_tokens        ; 6:BBD5 call text_expand_tokens
    lda #$FF                        ; 6:BBD8 ld a,0ffh                          끝 표시
    sta (zDE0)                      ; 6:BBDA ld (de),a
    rts                             ; 6:BBDB ret

; ---- text_expand_tokens   원본 6:BBDC  (원본 파일 DBDCh)
; FFh가 나올 때까지 복사하면서 C0h 이상의 바이트는 사전의 낱말로 펼친다.
; 입력: HL = 원문, DE = 쓸 곳. 출력: DE = 다음에 쓸 곳. FFh는 복사하지 않는다. 파괴: AF, HL.
; 호출: text_expand_to_e800, 그리고 text_expand_dictionary_word가 되부른다(낱말 안에 낱말이 올 수 있음).
z_text_expand_tokens:
    lda (zHL0)                      ; 6:BBDC ld a,(hl)
    cmp #$FF                        ; 6:BBDD cp 0ffh                            글의 끝인가
    bne r6_BBDF                     ; 6:BBDF ret z
    rts
r6_BBDF:
    inc zL0                         ; 6:BBE0 inc hl
    bne m6_BBE0
    inc zH0
m6_BBE0:
    cmp #$C0                        ; 6:BBE1 cp 0c0h                            C0h 이상이면 carry가 0
    bcc r6_BBE3                     ; 6:BBE3 call nc,text_expand_dictionary_word 낱말을 펼쳐 씀. carry 0으로 돌아옴
    jsr z_text_expand_dictionary_word
    bra r6_BBE3_2
r6_BBE3:
    sec
r6_BBE3_2:
    bcc z_text_expand_tokens        ; 6:BBE6 jr nc,text_expand_tokens           낱말이었으면 다음 바이트로
    sta (zDE0)                      ; 6:BBE8 ld (de),a                          보통 글자와 제어 코드는 그대로 복사
    inc zE0                         ; 6:BBE9 inc de
    bne m6_BBE9
    inc zD0
m6_BBE9:
    bra z_text_expand_tokens        ; 6:BBEA jr text_expand_tokens

; ---- text_expand_dictionary_word   원본 6:BBEC  (원본 파일 DBECh)
; 낱말 코드(C0h~D2h) 하나를 사전에서 찾아 펼친다.
; 입력: A = 낱말 코드, DE = 쓸 곳. 출력: DE = 다음에 쓸 곳, carry = 0. HL 보존. 파괴: AF.
; 호출: text_expand_tokens.
z_text_expand_dictionary_word:
    ldx zH0                         ; 6:BBEC push hl                            원문의 읽기 위치를 보존
    phx
    ldx zL0
    phx
    ldx zD0                         ; 6:BBED push de
    phx
    ldx zE0
    phx
    sec                             ; 6:BBEE sub 0c0h                           사전 색인 = 코드 - C0h
    sbc #$C0
    ldx #<(d_tbl_dictionary_ptr)    ; 6:BBF0 ld hl,tbl_dictionary_ptr
    stx zL0
    ldx #>(d_tbl_dictionary_ptr)
    stx zH0
    jsr z_read_word_table_hl        ; 6:BBF3 call read_word_table_hl            HL = 낱말 문자열. DE가 바뀔 수 있어 앞에서 보존
    plx                             ; 6:BBF6 pop de
    stx zE0
    plx
    stx zD0
    jsr z_text_expand_tokens        ; 6:BBF7 call text_expand_tokens            낱말 안의 낱말까지 펼침(재귀)
    plx                             ; 6:BBFA pop hl
    stx zL0
    plx
    stx zH0
                                    ; 6:BBFB or a                               carry = 0. 호출자가 낱말 처리였음을 알게 함
    clc                             ; 6:BBFC ret
    rts

; ---- message_box_init   원본 6:BBFD  (원본 파일 DBFDh)
; 메시지 창의 표시 글자 수를 1로 하고, 아래로 이어져 글 영역을 정한다.
; 파괴: BC. 호출: 메시지 창 단계 0.
z_message_box_init:
    ldx #<$0001                     ; 6:BBFD ld bc,00001h                       첫 틱에는 한 글자까지
    stx zC0
    stz zB0
    ldx zC0                         ; 6:BC00 ld (g_msg_char_count),bc
    stx g_msg_char_count
    ldx zB0
    stx g_msg_char_count+1

; ---- message_box_set_window   원본 6:BC04  (원본 파일 DC04h)
; 메시지의 글 영역을 정한다: 왼쪽 05h열, 폭 16h칸, 위 0Bh행, 높이 4줄.
; 파괴: BC. 호출: b06_L_BC13과 제어 코드 7Eh 처리. message_box_init에서도 이어진다.
z_message_box_set_window:
    ldx #<$1605                     ; 6:BC04 ld bc,01605h                       하위 = 왼쪽 열 05h, 상위 = 폭 16h
    stx zC0
    ldx #>$1605
    stx zB0
    ldx zC0                         ; 6:BC07 ld (g_msg_win_left),bc             g_msg_win_left와 g_msg_win_width
    stx g_msg_win_left
    ldx zB0
    stx g_msg_win_left+1
    ldx #<$040B                     ; 6:BC0B ld bc,0040bh                       하위 = 위쪽 행 0Bh, 상위 = 높이 04h
    stx zC0
    ldx #>$040B
    stx zB0
    ldx zC0                         ; 6:BC0E ld (g_msg_win_top),bc              g_msg_win_top과 g_msg_win_height
    stx g_msg_win_top
    ldx zB0
    stx g_msg_win_top+1
    rts                             ; 6:BC12 ret

; ---- message_next_char   원본 6:BCA7  (원본 파일 DCA7h)
; 펼친 글에서 글자 하나를 읽고 그 글자 자리로 커서를 옮긴다.
; 입력: HL = 읽을 위치, D/E = 커서. 출력: HL, D/E 갱신, carry = 1이면 A = 0(끝) 또는 1(영역이 가득 참).
; 제어 코드: 7Eh 처음 위치로, 7Fh 줄바꿈, FFh 끝. 80h 이상은 두 칸짜리 한자 그림이다.
; 20h는 직전 글자가 영역의 첫 열에 놓였을 때만 건너뛴다. 줄 앞의 20h를 모두 건너뛰는 것은 아니다.
; 호출: BC26h.
z_message_next_char:
    lda (zHL0)                      ; 6:BCA7 ld a,(hl)
    inc zL0                         ; 6:BCA8 inc hl
    bne m6_BCA8
    inc zH0
m6_BCA8:
    cmp #$7E                        ; 6:BCA9 cp 07eh                            7Eh: 영역 처음으로
    bne j6_BCAB                     ; 6:BCAB jr z,b06_L_BCDF
    bcs n6_BCABa
    sec
    bra n6_BCABb
n6_BCABa: clc
n6_BCABb:
    bra z_b06_L_BCDF
j6_BCAB:
    cmp #$7F                        ; 6:BCAD cp 07fh                            7Fh: 줄바꿈
    beq z_b06_L_BCD4                ; 6:BCAF jr z,b06_L_BCD4
    cmp #$FF                        ; 6:BCB1 cp 0ffh                            FFh: 글의 끝
    beq z_b06_L_BCD1                ; 6:BCB3 jr z,b06_L_BCD1
    cmp #$80                        ; 6:BCB5 cp 080h                            80h 이상: 두 칸 글자
    bcs z_b06_L_BCC5                ; 6:BCB7 jr nc,b06_L_BCC5
    cmp #$20                        ; 6:BCB9 cp 020h                            20h인가
    bne z_message_advance_cursor_check_full ; 6:BCBB jr nz,message_advance_cursor_check_full 보통 글자는 한 칸 옮김
    lda g_msg_win_left              ; 6:BCBD ld a,(g_msg_win_left)
    cmp zD0                         ; 6:BCC0 cp d                               커서가 아직 첫 열에 있는가
    bne z_message_advance_cursor_check_full ; 6:BCC1 jr nz,message_advance_cursor_check_full 아니면 보통 글자처럼 처리
    bra z_message_next_char         ; 6:BCC3 jr message_next_char               건너뛰고 다음 글자

; 두 칸 글자: 커서를 두 번 옮긴다(한 번은 호출, 한 번은 아래로 이어져서).
; 첫 이동에서 영역이 가득 차도 그 carry는 둘째 이동이 덮어써서 알 수 없다.
z_b06_L_BCC5:
    jsr z_message_advance_cursor_check_full ; 6:BCC5 call message_advance_cursor_check_full 첫째 칸

; ---- message_advance_cursor_check_full   원본 6:BCC8  (원본 파일 DCC8h)
; 커서를 한 칸 옮긴다. 영역이 가득 찼으면 A = 1, carry = 1로 돌아간다.
; 입력/출력: D/E = 커서. HL 보존. 파괴: AF. 호출: message_next_char(이어지기도 함).
z_message_advance_cursor_check_full:
    ldx zH0                         ; 6:BCC8 push hl
    phx
    ldx zL0
    phx
    jsr z_message_cursor_advance    ; 6:BCC9 call message_cursor_advance
    plx                             ; 6:BCCC pop hl
    stx zL0
    plx
    stx zH0
    bcs r6_BCCD                     ; 6:BCCD ret nc                             아직 자리가 있음
    clc
    rts
r6_BCCD:
    lda #$01                        ; 6:BCCE ld a,001h                          1 = 넘침 표시. carry는 그대로 1
    sec                             ; 6:BCD0 ret
    rts

; FFh: 글의 끝을 알린다.
z_b06_L_BCD1:
    cla                             ; 6:BCD1 xor a                              A = 0은 끝이라는 뜻
                                    ; 6:BCD2 scf                                carry = 1: 더 그릴 글자가 없음
    sec                             ; 6:BCD3 ret
    rts

; 7Fh: 줄바꿈. 커서를 오른쪽 끝 바깥에 두어 다음 글자가 아랫줄 첫 열로 가게 한다.
z_b06_L_BCD4:
    ldx zH0                         ; 6:BCD4 push hl
    phx
    ldx zL0
    phx
    ldx #<g_msg_win_left            ; 6:BCD5 ld hl,g_msg_win_left               왼쪽 열
    stx zL0
    ldx #>g_msg_win_left
    stx zH0
    lda (zHL0)                      ; 6:BCD8 ld a,(hl)
    inc zL0                         ; 6:BCD9 inc hl                             바로 뒤 바이트 = 폭
    bne m6_BCD9
    inc zH0
m6_BCD9:
    clc                             ; 6:BCDA add a,(hl)
    adc (zHL0)
    sta zD0                         ; 6:BCDB ld d,a                             D = 왼쪽 + 폭
    plx                             ; 6:BCDC pop hl
    stx zL0
    plx
    stx zH0
    bra z_message_next_char         ; 6:BCDD jr message_next_char               줄바꿈 다음 글자를 이어서 처리

; 7Eh: 커서를 영역의 처음으로 되돌린다. 지금 있는 메시지에는 쓰이지 않는다.
z_b06_L_BCDF:
    jsr z_message_box_set_window    ; 6:BCDF call message_box_set_window
                                    ; 6:BCE2 ld bc,00000h                       호출자가 BC를 복원하므로 효과 없음
    lda g_msg_win_left              ; 6:BCE5 ld a,(g_msg_win_left)
    dec a                           ; 6:BCE8 dec a                              첫 글자 바로 왼쪽
    sta zD0                         ; 6:BCE9 ld d,a
    lda g_msg_win_top               ; 6:BCEA ld a,(g_msg_win_top)
    sta zE0                         ; 6:BCED ld e,a
    rts                             ; 6:BCEE ret                                carry = 0. A에는 위쪽 행 0Bh가 남음

; ---- message_cursor_advance   원본 6:BCEF  (원본 파일 DCEFh)
; 커서를 오른쪽으로 한 칸 옮기고, 폭을 넘으면 다음 줄 첫 열로 보낸다.
; 입력/출력: D = 열, E = 행. 출력: carry = 1이면 아래로도 넘쳐 왼쪽 위로 되돌렸음. 파괴: A, HL.
; 호출: message_advance_cursor_check_full.
z_message_cursor_advance:
    inc zD0                         ; 6:BCEF inc d                              다음 열
    lda zD0                         ; 6:BCF0 ld a,d
    ldx #<g_msg_win_left            ; 6:BCF1 ld hl,g_msg_win_left
    stx zL0
    ldx #>g_msg_win_left
    stx zH0
    sec                             ; 6:BCF4 sub (hl)                           영역 안에서의 열
    sbc (zHL0)
    inc zL0                         ; 6:BCF5 inc hl
    bne m6_BCF5
    inc zH0
m6_BCF5:
    cmp (zHL0)                      ; 6:BCF6 cp (hl)                            폭과 비교
                                    ; 6:BCF7 ccf                                carry = 폭을 벗어남
    bcs r6_BCF8                     ; 6:BCF8 ret nc                             같은 줄에 자리가 있음
    clc
    rts
r6_BCF8:
    lda g_msg_win_left              ; 6:BCF9 ld a,(g_msg_win_left)
    sta zD0                         ; 6:BCFC ld d,a                             첫 열로
    inc zE0                         ; 6:BCFD inc e                              다음 줄
    lda zE0                         ; 6:BCFE ld a,e
    inc zL0                         ; 6:BCFF inc hl
    bne m6_BCFF
    inc zH0
m6_BCFF:
    sec                             ; 6:BD00 sub (hl)                           영역 안에서의 줄
    sbc (zHL0)
    inc zL0                         ; 6:BD01 inc hl
    bne m6_BD01
    inc zH0
m6_BD01:
    cmp (zHL0)                      ; 6:BD02 cp (hl)                            높이와 비교
                                    ; 6:BD03 ccf                                carry = 높이를 벗어남
    bcs r6_BD04                     ; 6:BD04 ret nc                             새 줄에 자리가 있음
    clc
    rts
r6_BD04:
    ldx zL0                         ; 6:BD05 dec hl                             HL을 위쪽 행으로
    bne m6_BD05
    dec zH0
m6_BD05:
    dec zL0
    sax                             ; 6:BD06 ld e,(hl)                          E = 첫 줄
    lda (zHL0)
    sta zE0
    sax
    ldx zL0                         ; 6:BD07 dec hl                             HL을 왼쪽 열로
    bne m6_BD07
    dec zH0
m6_BD07:
    dec zL0
    ldx zL0                         ; 6:BD08 dec hl
    bne m6_BD08
    dec zH0
m6_BD08:
    dec zL0
    sax                             ; 6:BD09 ld d,(hl)                          D = 첫 열
    lda (zHL0)
    sta zD0
    sax
                                    ; 6:BD0A scf                                영역이 가득 찼음
    sec                             ; 6:BD0B ret
    rts
