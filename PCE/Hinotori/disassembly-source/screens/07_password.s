; =============================================================================================
; 암호: 입력, 만들기, 풀기, 키워드
; screens/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "SCRCODE"

; ---- password_check   원본 6:B7FA  (원본 파일 D7FAh)
; 암호 화면 단계 3: 입력을 판정해 CORRECT나 WRONG을 표시하고 다음 단계로 간다.
; 순서: 키워드 비교 → 글자를 값으로 → XOR 풀기 → 전체 XOR 검사 → password_decode_fields. 호출: password_screen.
; 성공 여부를 g_restart_flag = 80h로만 보므로, 들어올 때 이미 80h였다면 값 16 검사가 실패해도 CORRECT가 된다.
; 입력 길이는 확인하지 않는다.
z_password_check:
    jsr z_password_match_keywords   ; 6:B7FA call password_match_keywords       먼저 키워드 17개와 비교
    bne z_b06_L_B822                ; 6:B7FD jr nz,b06_L_B822                   NZ = 키워드로 처리함
    ldx #<g_password_input          ; 6:B7FF ld hl,g_password_input             키워드가 아니면 상태 암호로 해석
    stx zL0
    ldx #>g_password_input
    stx zH0
    jsr z_password_chars_to_values  ; 6:B802 call password_chars_to_values      글자 → 값 0~31
    ldx #<g_password_input          ; 6:B805 ld hl,g_password_input
    stx zL0
    ldx #>g_password_input
    stx zH0
    jsr z_password_xor              ; 6:B808 call password_xor                  첫 값을 열쇠로 하여 나머지의 XOR을 푼다
    jsr z_password_xor_check        ; 6:B80B call password_xor_check            모든 값의 XOR
    ora #$00                        ; 6:B80E or a
    bne z_b06_L_B827                ; 6:B80F jr nz,b06_L_B827                   0이 아니면 틀린 암호
    jsr z_password_decode_fields    ; 6:B811 call password_decode_fields        값을 풀어 게임 상태에 반영
    lda g_restart_flag              ; 6:B814 ld a,(g_restart_flag)
    cmp #$80                        ; 6:B817 cp 080h                            80h = 반영까지 끝남
    bne z_b06_L_B827                ; 6:B819 jr nz,b06_L_B827                   값 5+6 검사에서 실패
    lda g_password_out              ; 6:B81B ld a,(g_password_out)              화면에 보여 준 암호의 첫 글자. 입력 버퍼를 보려던 것으로 추정
    cmp #$FF                        ; 6:B81E cp 0ffh                            글자는 FFh가 될 수 없어 항상 통과
    beq z_b06_L_B827                ; 6:B820 jr z,b06_L_B827

; 맞은 경우: 제목 PASSWORD를 지우고 CORRECT를 쓴다.
z_b06_L_B822:
    jsr z_password_show_correct     ; 6:B822 call password_show_correct         CORRECT 표시
    bra z_b06_L_B833                ; 6:B825 jr b06_L_B833

; 틀린 경우: 제목 PASSWORD를 지우고 WRONG을 쓴다.
z_b06_L_B827:
    ldx #<(d_text_b06_B3EC)         ; 6:B827 ld hl,text_b06_B3EC                제목 PASSWORD
    stx zL0
    ldx #>(d_text_b06_B3EC)
    stx zH0
    jsr z_erase_text_list_scrolled  ; 6:B82A call erase_text_list_scrolled      같은 자리를 빈칸으로 지움
    ldx #<(d_text_b06_B84A)         ; 6:B82D ld hl,text_b06_B84A                글 WRONG을 같은 자리에
    stx zL0
    ldx #>(d_text_b06_B84A)
    stx zH0
    jsr z_draw_text_list_scrolled   ; 6:B830 call draw_text_list_scrolled

; 두 경우 공통: 소리를 줄이기 시작하고 다음 단계로 간다.
z_b06_L_B833:
    lda #$1E                        ; 6:B833 ld a,01eh                          이 화면에는 이 타이머를 읽는 코드가 없음
    sta g_state_timer               ; 6:B835 ld (g_state_timer),a
    lda #$5B                        ; 6:B838 ld a,05bh                          5Bh = 곧바로 끝나는 빈 소리. 지금 곡을 줄인 뒤 멈추게 한다
    sta g_snd_fade_next_id          ; 6:B83A ld (g_snd_fade_next_id),a
    jmp z_b06_L_B3E7                ; 6:B83D jp b06_L_B3E7                      단계를 1 올림. 다음은 소리가 끝나기를 기다리는 단계

; 암호 화면 단계 4: 소리가 끝나기를 기다렸다가 창을 닫는다. password_screen에서 온다.
; 창을 닫으면 단계 5가 되고, 뱅크 0의 일시정지 처리(45B2h)가 g_next_state에 따라 다음 상태로 보낸다.
z_b06_L_BA36:
    lda g_snd_ch0_id                ; 6:BA36 ld a,(g_snd_ch0_id)                채널 0에서 재생 중인 소리
                                    ; 6:BA39 or a
    beq r6_BA3A                     ; 6:BA3A ret nz                             아직 나고 있으면 다음 틱에 다시 확인
    rts
r6_BA3A:
    ldx #<$1720                     ; 6:BA3B ld hl,01720h                       창의 왼쪽 위: x = 17h, y = 20h
    stx zL0
    ldx #>$1720
    stx zH0
                                    ; 6:BA3E ld bc,0d040h                       창의 크기: 폭 D0h, 높이 40h
    jsr z_popup_window_close_reload_tiles ; 6:BA41 call popup_window_close_reload_tiles 가려진 화면을 되돌리고 타일 그림을 다시 올림
                                    ; 6:BA44 call sprites_enable                창을 열 때 끈 스프라이트를 켬
    jmp z_b06_L_B3E7                ; 6:BA47 jp b06_L_B3E7                      단계 5 = 끝

; 암호 화면 단계 5 이상: 할 일이 없다. password_screen에서 온다.
z_b06_L_BA4A:
    rts                             ; 6:BA4A ret

; ---- password_show_current_code   원본 6:B43E  (원본 파일 D43Eh)
; 현재 진행 상황을 암호 21글자로 만들어 표시하고 입력 버퍼를 준비한다.
; 순서: 값 21개 만들기, 첫 값을 열쇠로 XOR, 글자로 바꾸기, 그리기. 호출: password_screen 단계 0.
z_password_show_current_code:
    jsr z_password_encode           ; 6:B43E call password_encode               값 21개를 g_password_out에
    ldx #<g_password_out            ; 6:B441 ld hl,g_password_out
    stx zL0
    ldx #>g_password_out
    stx zH0
    jsr z_password_xor              ; 6:B444 call password_xor                  첫 값을 뺀 20개를 뒤섞는다
    ldx #<g_password_out            ; 6:B447 ld hl,g_password_out
    stx zL0
    ldx #>g_password_out
    stx zH0
    jsr z_password_values_to_chars  ; 6:B44A call password_values_to_chars      0~31을 글자로 바꾼다
    ldx #<g_password_print_pos      ; 6:B44D ld hl,g_password_print_pos         좌표 2바이트부터가 글 목록 형식이다
    stx zL0
    ldx #>g_password_print_pos
    stx zH0
    jsr z_draw_text_list_scrolled   ; 6:B450 call draw_text_list_scrolled
    jsr z_password_init_input_buffer ; 6:B453 call password_init_input_buffer    이어질 입력 단계 준비
    rts                             ; 6:B456 ret

; ---- password_init_input_buffer   원본 6:B457  (원본 파일 D457h)
; 암호 입력 버퍼 80h바이트를 FFh로 채우고, 표시 좌표와 커서를 처음으로 돌린다.
; 파괴: BC, DE, HL.
z_password_init_input_buffer:
    ldx #<$4830                     ; 6:B457 ld hl,04830h                       입력한 글자를 표시할 자리 x=30h, y=48h
    stx zL0
    ldx #>$4830
    stx zH0
    ldx zL0                         ; 6:B45A ld (g_password_input_pos),hl
    stx g_password_input_pos
    ldx zH0
    stx g_password_input_pos+1
    ldx #<g_password_input          ; 6:B45D ld hl,g_password_input
    stx zL0
    ldx #>g_password_input
    stx zH0
    ldx zL0                         ; 6:B460 ld (g_password_cursor),hl          커서를 첫 글자로
    stx g_password_cursor
    ldx zH0
    stx g_password_cursor+1
    ldx #<$3583                     ; 6:B463 ld de,0e983h                       버퍼의 둘째 바이트 (g_password_input + 1)
    stx zE0
    ldx #>$3583
    stx zD0
    ldx #<$007F                     ; 6:B466 ld bc,0007fh                       80h - 1바이트
    stx zC0
    stz zB0
    lda #$FF                        ; 6:B469 ld (hl),0ffh                       FFh = 글자 없음, 글 목록의 끝
    sta (zHL0)
    jsr n_ldir0                     ; 6:B46B ldir
    rts                             ; 6:B46D ret

; ---- password_xor   원본 6:B46E  (원본 파일 D46Eh)
; 값 배열을 ROM 바이트로 XOR한다. 첫 값(소금값)이 열쇠의 시작 위치를 정하고 자신은 바뀌지 않는다.
; 입력: HL = 값 배열(FFh로 끝남). 열쇠: 뱅크 0의 5000h + 첫 값부터 차례로. 결과는 5비트.
; 같은 계산을 두 번 하면 원래 값이 되므로 만들 때와 풀 때 함께 쓴다. 파괴: AF, DE, HL.
z_password_xor:
    lda (zHL0)                      ; 6:B46E ld a,(hl)                          소금값 0~31
    sta zE0                         ; 6:B46F ld e,a
    ldx zL0                         ; 6:B470 ex de,hl                           DE = 값 배열
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    stx zD0
; [이식] 원본은 뱅크 0의 코드(5000h~)를 글자 섞는 표로 쓴다. 그 바이트만 떼어 둔 pw_key에서 읽는다.
;        원본 6:B471~B472: ld h,050h
    stz zH0                         ; 6:B471 ld h,000h
    ldx zD0                         ; 6:B471 push de
    phx
    ldx zE0
    phx
    ldx #<(d_pw_key)                ; 6:B471 ld de,pw_key
    stx zE0
    ldx #>(d_pw_key)
    stx zD0
    clc                             ; 6:B471 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    plx                             ; 6:B471 pop de
    stx zE0
    plx
    stx zD0
    inc zE0                         ; 6:B473 inc de                             소금값은 건너뛴다
    bne m6_B473
    inc zD0
m6_B473:
z_b06_L_B474:
    lda (zDE0)                      ; 6:B474 ld a,(de)
    cmp #$FF                        ; 6:B475 cp 0ffh                            배열의 끝인지
    bne r6_B477                     ; 6:B477 ret z
    rts
r6_B477:
    eor (zHL0)                      ; 6:B478 xor (hl)                           ROM 바이트와 XOR
    and #$1F                        ; 6:B479 and 01fh                           5비트만 남긴다
    sta (zDE0)                      ; 6:B47B ld (de),a
    inc zE0                         ; 6:B47C inc de
    bne m6_B47C
    inc zD0
m6_B47C:
    inc zL0                         ; 6:B47D inc hl
    bne m6_B47D
    inc zH0
m6_B47D:
    bra z_b06_L_B474                ; 6:B47E jr b06_L_B474

; ---- password_put_value_and_xor   원본 6:B480  (원본 파일 D480h)
; 암호 값 하나를 기록하고 검사용 XOR에 더한다.
; 입력: A = 값, BC = 쓸 자리, D = 지금까지의 XOR. 출력: BC + 1, D 갱신. 파괴: AF.
; 31보다 큰 값은 31로 자른다. 호출: password_encode.
z_password_put_value_and_xor:
    cmp #$1F                        ; 6:B480 cp 01fh                            5비트에 들어가는지
    bcc z_b06_L_B486                ; 6:B482 jr c,b06_L_B486
    lda #$1F                        ; 6:B484 ld a,01fh                          넘치면 31
z_b06_L_B486:
    sta (zBC0)                      ; 6:B486 ld (bc),a
    inc zC0                         ; 6:B487 inc bc
    bne m6_B487
    inc zB0
m6_B487:
    eor zD0                         ; 6:B488 xor d                              자른 뒤의 값으로 검사값 계산
    sta zD0                         ; 6:B489 ld d,a
    clc                             ; 6:B48A ret
    rts

; ---- password_encode   원본 6:B48B  (원본 파일 D48Bh)
; 현재 진행 상황을 5비트 값 21개로 만들어 g_password_out에 쓴다. 끝은 FFh.
; 0 소금값, 1 지역, 2·3 스크롤 위치, 4 잔기, 5·6 플레이어 x·y, 7 속도와 여섯째 영목 등,
; 8·9 영목(보스 구역·문 2), 10 사격 단계와 이동권, 11 영목(문 3), 12 구입용 자원, 13 장비 유지,
; 14 지역 지도 횟수, 15 스테이지 지도, 16 좌표 검사값, 17 마음의 구슬, 18 무기, 19 랭크, 20 XOR.
; 출력: g_password_print_pos, g_password_out. 호출: password_show_current_code.
z_password_encode:
    jsr z_player_set_restart_after_death ; 6:B48B call player_set_restart_after_death 마지막 안전 위치로 재시작 기록을 만든다
    stz zD0                         ; 6:B48E ld d,000h                          검사용 XOR의 시작값
    ldx #<$3830                     ; 6:B490 ld bc,03830h                       표시 좌표 x=30h, y=38h
    stx zC0
    ldx #>$3830
    stx zB0
    ldx zC0                         ; 6:B493 ld (g_password_print_pos),bc
    stx g_password_print_pos
    ldx zB0
    stx g_password_print_pos+1
    ldx #<g_password_out            ; 6:B497 ld bc,g_password_out               BC = 값을 쓸 자리
    stx zC0
    ldx #>g_password_out
    stx zB0
    jsr r_reg                       ; 6:B49A ld a,r                             값 0: 소금값. R 레지스터를 난수로 쓴다
    lsr a                           ; 6:B49C rrca
    lsr a                           ; 6:B49D rrca
    and #$1F                        ; 6:B49E and 01fh                           5비트
    jsr z_password_put_value_and_xor ; 6:B4A0 call password_put_value_and_xor    31 이하이므로 그대로 들어간다
    lda g_restart_area              ; 6:B4A3 ld a,(g_restart_area)              값 1: 재시작 지역
    jsr z_password_put_value_and_xor ; 6:B4A6 call password_put_value_and_xor
    lda g_column                    ; 6:B4A9 ld a,(g_column)                    보스 구역(3)인지
    cmp #$03                        ; 6:B4AC cp 003h
    php                             ; 6:B4AE ld a,(g_restart_pos)               스크롤 위치의 하위 바이트 (플래그는 그대로)
    lda g_restart_pos
    plp
    bne z_b06_L_B4B5                ; 6:B4B1 jr nz,b06_L_B4B5
    lda #$1F                        ; 6:B4B3 ld a,01fh                          보스 구역은 항상 1Fh
z_b06_L_B4B5:
    sta zH0                         ; 6:B4B5 ld h,a
    and #$0F                        ; 6:B4B6 and 00fh                           값 2: 스크롤 위치의 하위 4비트
    jsr z_password_put_value_and_xor ; 6:B4B8 call password_put_value_and_xor    하위 4비트를 기록
    lda zH0                         ; 6:B4BB ld a,h                             상위 4비트를 내린다
    lsr a                           ; 6:B4BC rrca
    lsr a                           ; 6:B4BD rrca
    lsr a                           ; 6:B4BE rrca
    lsr a                           ; 6:B4BF rrca
    and #$0F                        ; 6:B4C0 and 00fh
    jsr z_password_put_value_and_xor ; 6:B4C2 call password_put_value_and_xor    값 3: 스크롤 위치의 상위 4비트
    lda g_rest_bcd                  ; 6:B4C5 ld a,(g_rest_bcd)                  값 4: 잔기, BCD를 이진수로
    sta zL0                         ; 6:B4C8 ld l,a
    and #$0F                        ; 6:B4C9 and 00fh                           일의 자리
    sta zH0                         ; 6:B4CB ld h,a
    eor zL0                         ; 6:B4CC xor l                              십의 자리만 남긴다
    lsr a                           ; 6:B4CD rrca
    bcc m6_B4CD
    ora #$80
m6_B4CD:
    lsr a                           ; 6:B4CE rrca
    bcc m6_B4CE
    ora #$80
m6_B4CE:
    lsr a                           ; 6:B4CF rrca
    bcc m6_B4CF
    ora #$80
m6_B4CF:
    lsr a                           ; 6:B4D0 rrca                               A = 십의 자리 숫자
    bcc m6_B4D0
    ora #$80
m6_B4D0:
    asl a                           ; 6:B4D1 add a,a                            십의 자리 x 2
    sta zL0                         ; 6:B4D2 ld l,a
    asl a                           ; 6:B4D3 add a,a
    asl a                           ; 6:B4D4 add a,a                            십의 자리 x 8
    clc                             ; 6:B4D5 add a,l                            8배 + 2배 = 10배
    adc zL0
    clc                             ; 6:B4D6 add a,h                            일의 자리를 더한다
    adc zH0
    jsr z_password_put_value_and_xor ; 6:B4D7 call password_put_value_and_xor    32 이상은 31로 잘린다
    lda g_restart_x                 ; 6:B4DA ld a,(g_restart_x)                 값 5: 재시작 x
    lsr a                           ; 6:B4DD rrca                               8픽셀 단위로 줄인다
    lsr a                           ; 6:B4DE rrca
    lsr a                           ; 6:B4DF rrca
    and #$1F                        ; 6:B4E0 and 01fh
    jsr z_password_put_value_and_xor ; 6:B4E2 call password_put_value_and_xor
    lda g_restart_y                 ; 6:B4E5 ld a,(g_restart_y)                 값 6: 재시작 y
    lsr a                           ; 6:B4E8 rrca                               8픽셀 단위로 줄인다
    lsr a                           ; 6:B4E9 rrca
    lsr a                           ; 6:B4EA rrca
    and #$1F                        ; 6:B4EB and 01fh
    jsr z_password_put_value_and_xor ; 6:B4ED call password_put_value_and_xor
    lda g_item_boss_door_keys_6     ; 6:B4F0 ld a,(g_item_boss_door_keys_6)     값 7 bit3: 보스 구역 입구의 여섯째 영목
    and #$01                        ; 6:B4F3 and 001h
    cmp #$80                        ; 6:B4F5 rlca
    rol a
    sta zL0                         ; 6:B4F6 ld l,a
    lda g_item_door2_keys_6         ; 6:B4F7 ld a,(g_item_door2_keys_6)         값 7 bit2: 문 2의 여섯째 영목
    and #$01                        ; 6:B4FA and 001h
    ora zL0                         ; 6:B4FC or l
    cmp #$80                        ; 6:B4FD rlca                               두 비트를 bit3·2 자리로
    rol a
    cmp #$80                        ; 6:B4FE rlca
    rol a
    sta zL0                         ; 6:B4FF ld l,a
    lda g_area_map_bits             ; 6:B500 ld a,(g_area_map_bits)             값 7 bit4: 스테이지 6의 지역 지도
    and #$20                        ; 6:B503 and 020h                           bit5 = 여섯째 스테이지
    lsr a                           ; 6:B505 rrca                               bit5를 bit4 자리로
    bcc m6_B505
    ora #$80
m6_B505:
    ora zL0                         ; 6:B506 or l
    sta zL0                         ; 6:B507 ld l,a
    lda g_item_speed_lv             ; 6:B508 ld a,(g_item_speed_lv)             값 7 bit1·0: 이동 속도 단계
    and #$03                        ; 6:B50B and 003h
    ora zL0                         ; 6:B50D or l
    jsr z_password_put_value_and_xor ; 6:B50E call password_put_value_and_xor
    ldx #<g_item_boss_door_keys     ; 6:B511 ld hl,g_item_boss_door_keys        값 8: 보스 구역 입구의 영목 1~5
    stx zL0
    ldx #>g_item_boss_door_keys
    stx zH0
    jsr z_password_pack5            ; 6:B514 call password_pack5                4바이트 간격 칸 5개의 bit0을 모은다
    jsr z_password_put_value_and_xor ; 6:B517 call password_put_value_and_xor
    ldx #<g_item_door2_keys         ; 6:B51A ld hl,g_item_door2_keys            값 9: 문 2의 영목 1~5
    stx zL0
    ldx #>g_item_door2_keys
    stx zH0
    jsr z_password_pack5            ; 6:B51D call password_pack5
    jsr z_password_put_value_and_xor ; 6:B520 call password_put_value_and_xor
    lda g_warp_tickets              ; 6:B523 ld a,(g_warp_tickets)              값 10 bit3: 스테이지 이동권 (수는 버리고 있는지만)
                                    ; 6:B526 or a
    stz zL0                         ; 6:B527 ld l,000h
    beq z_b06_L_B52D                ; 6:B529 jr z,b06_L_B52D                    이동권 없음
    ldx #$10                        ; 6:B52B ld l,010h                          아래에서 한 칸 내려가 bit3이 된다
    stx zL0
z_b06_L_B52D:
    lda g_stage_map_bits            ; 6:B52D ld a,(g_stage_map_bits)            값 10 bit4: 스테이지 6의 스테이지 지도
    and #$20                        ; 6:B530 and 020h                           bit5 = 여섯째 스테이지
    ora zL0                         ; 6:B532 or l
    lsr a                           ; 6:B533 rrca                               bit5·4를 bit4·3으로
    bcc m6_B533
    ora #$80
m6_B533:
    sta zL0                         ; 6:B534 ld l,a
    lda g_shot_power                ; 6:B535 ld a,(g_shot_power)                값 10 bit2~0: 사격 단계
    and #$07                        ; 6:B538 and 007h
    ora zL0                         ; 6:B53A or l
    jsr z_password_put_value_and_xor ; 6:B53B call password_put_value_and_xor    값 10을 기록
    ldx #<g_item_door3_keys         ; 6:B53E ld hl,g_item_door3_keys            값 11: 문 3의 영목 1~5
    stx zL0
    ldx #>g_item_door3_keys
    stx zH0
    jsr z_password_pack5            ; 6:B541 call password_pack5
    jsr z_password_put_value_and_xor ; 6:B544 call password_put_value_and_xor
    lda g_powerup_currency          ; 6:B547 ld a,(g_powerup_currency)          값 12: 구입용 자원을 4로 나눈 값
    lsr a                           ; 6:B54A rrca
    lsr a                           ; 6:B54B rrca
    and #$3F                        ; 6:B54C and 03fh                           여섯 비트지만 32 이상은 31로 잘린다
    jsr z_password_put_value_and_xor ; 6:B54E call password_put_value_and_xor
    lda g_keep_equip_stock          ; 6:B551 ld a,(g_keep_equip_stock)          값 13: 장비를 지키는 횟수
    jsr z_password_put_value_and_xor ; 6:B554 call password_put_value_and_xor
    lda g_area_map_uses             ; 6:B557 ld a,(g_area_map_uses)             값 14: 지역 지도 사용 횟수
    and #$1F                        ; 6:B55A and 01fh
    jsr z_password_put_value_and_xor ; 6:B55C call password_put_value_and_xor
    lda g_stage_map_bits            ; 6:B55F ld a,(g_stage_map_bits)            값 15: 스테이지 1~5의 스테이지 지도
    and #$1F                        ; 6:B562 and 01fh
    jsr z_password_put_value_and_xor ; 6:B564 call password_put_value_and_xor
    lda g_password_out+5            ; 6:B567 ld a,(0e907h)                      값 16: 이미 쓴 값 5 (재시작 x)
    sta zH0                         ; 6:B56A ld h,a
    lda g_password_out+6            ; 6:B56B ld a,(0e908h)                      값 6 (재시작 y)
    clc                             ; 6:B56E add a,h                            두 좌표의 합을 검사값으로
    adc zH0
    and #$1F                        ; 6:B56F and 01fh
    jsr z_password_put_value_and_xor ; 6:B571 call password_put_value_and_xor
    ldx #<g_item_hearts             ; 6:B574 ld hl,g_item_hearts                값 17: 마음의 구슬 5개
    stx zL0
    ldx #>g_item_hearts
    stx zH0
    jsr z_password_pack5            ; 6:B577 call password_pack5
    jsr z_password_put_value_and_xor ; 6:B57A call password_put_value_and_xor
    lda g_weapon                    ; 6:B57D ld a,(g_weapon)                    값 18: 장비한 무기
    jsr z_password_put_value_and_xor ; 6:B580 call password_put_value_and_xor
    lda g_rank                      ; 6:B583 ld a,(g_rank)                      값 19: 난이도 랭크
    jsr z_password_put_value_and_xor ; 6:B586 call password_put_value_and_xor
    lda zD0                         ; 6:B589 ld a,d                             값 20: 앞 20개 값의 XOR
    and #$1F                        ; 6:B58A and 01fh
    jsr z_password_put_value_and_xor ; 6:B58C call password_put_value_and_xor
    lda #$FF                        ; 6:B58F ld a,0ffh                          끝 표시
    sta (zBC0)                      ; 6:B591 ld (bc),a
    rts                             ; 6:B592 ret                                값 21개와 끝 표시가 완성됨

; ---- password_char_swap_dec   원본 6:B593  (원본 파일 D593h)
; 입력한 암호 글자를 값으로 바꾸기 전에 바꿔 읽는다: 'Z' → '0', 'Y' → 'O'.
; 입력/출력: A = 글자. 파괴: F. 호출: password_chars_to_values.
; 화면의 암호는 0과 O 대신 Z와 Y로 나온다(password_char_swap_enc). 그래서 0과 Z, O와 Y는 같은 글자로 통한다.
z_password_char_swap_dec:
    cmp #$5A                        ; 6:B593 cp 05ah                            'Z'인가
    bne z_b06_L_B599                ; 6:B595 jr nz,b06_L_B599
    lda #$30                        ; 6:B597 ld a,030h                          'Z'는 숫자 '0'(값 0)
z_b06_L_B599:
    cmp #$59                        ; 6:B599 cp 059h                            'Y'인가
    beq r6_B59B                     ; 6:B59B ret nz                             다른 글자는 그대로
    rts
r6_B59B:
    lda #$4F                        ; 6:B59C ld a,04fh                          'Y'는 글자 'O'(값 24)
    rts                             ; 6:B59E ret

; ---- password_char_swap_enc   원본 6:B59F  (원본 파일 D59Fh)
; 표시할 암호 글자에서 헷갈리는 두 글자를 바꾼다: '0' → 'Z', 'O' → 'Y'.
; 입력/출력: A = 글자. 파괴: F. 호출: password_values_to_chars.
z_password_char_swap_enc:
    cmp #$30                        ; 6:B59F cp 030h                            숫자 '0'인가
    bne z_b06_L_B5A5                ; 6:B5A1 jr nz,b06_L_B5A5
    lda #$5A                        ; 6:B5A3 ld a,05ah                          '0' 대신 'Z'
z_b06_L_B5A5:
    cmp #$4F                        ; 6:B5A5 cp 04fh                            글자 'O'인가
    beq r6_B5A7                     ; 6:B5A7 ret nz                             다른 글자는 그대로
    rts
r6_B5A7:
    lda #$59                        ; 6:B5A8 ld a,059h                          'O' 대신 'Y'
    rts                             ; 6:B5AA ret

; ---- password_pack5   원본 6:B5B4  (원본 파일 D5B4h)
; 4바이트 간격으로 놓인 아이템 칸 5개의 bit0을 모아 5비트 값으로 만든다. 첫 칸이 bit4가 된다.
; 입력: HL = 첫 칸. 출력: A = 0~1Fh. 파괴: F와 대체 레지스터 BC, E, HL.
; 호출: password_encode. exx로 BC(출력 위치)와 D(검사용 누적값)를 보존한다.
z_password_pack5:
    ldx zH0                         ; 6:B5B4 push hl
    phx
    ldx zL0
    phx
                                    ; 6:B5B5 exx                                대체 레지스터로 작업. HL만 스택으로 넘긴다
    plx                             ; 6:B5B6 pop hl
    stx zL1
    plx
    stx zH1
    stz zE1                         ; 6:B5B7 ld e,000h                          E에 비트를 모은다
    ldx #<$0004                     ; 6:B5B9 ld bc,00004h                       아이템 칸의 간격 = 4바이트
    stx zC1
    stz zB1
    lda (zHL1)                      ; 6:B5BC ld a,(hl)                          첫째 칸
    ror a                           ; 6:B5BD rra                                보유 표시 bit0을 carry로
    rol zE1                         ; 6:B5BE rl e                               E의 아래쪽으로 밀어 넣음
    clc                             ; 6:B5C0 add hl,bc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    lda (zHL1)                      ; 6:B5C1 ld a,(hl)                          둘째 칸
    ror a                           ; 6:B5C2 rra
    rol zE1                         ; 6:B5C3 rl e                               bit3이 될 비트
    clc                             ; 6:B5C5 add hl,bc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    lda (zHL1)                      ; 6:B5C6 ld a,(hl)                          셋째 칸
    ror a                           ; 6:B5C7 rra
    rol zE1                         ; 6:B5C8 rl e                               bit2가 될 비트
    clc                             ; 6:B5CA add hl,bc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    lda (zHL1)                      ; 6:B5CB ld a,(hl)                          넷째 칸
    ror a                           ; 6:B5CC rra
    rol zE1                         ; 6:B5CD rl e                               bit1이 될 비트
    clc                             ; 6:B5CF add hl,bc
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    lda (zHL1)                      ; 6:B5D0 ld a,(hl)                          다섯째 칸
    ror a                           ; 6:B5D1 rra
    rol zE1                         ; 6:B5D2 rl e                               bit0이 될 비트
    lda zE1                         ; 6:B5D4 ld a,e
    and #$1F                        ; 6:B5D5 and 01fh                           5비트만 남김
                                    ; 6:B5D7 exx                                원래 레지스터로 복귀
    rts                             ; 6:B5D8 ret

; ---- password_unpack5   원본 6:B5D9  (원본 파일 D5D9h)
; password_pack5의 반대. 5비트 값을 4바이트 간격의 칸 5개에 한 비트씩 나눠 넣는다. bit4가 첫 칸.
; 입력: A = 값, HL = 첫 칸(미리 0이어야 0 또는 1이 된다). 파괴: AF와 대체 레지스터 BC, HL.
; 호출: password_decode_fields. 칸의 옛 값을 왼쪽으로 밀고 bit0에 넣는 방식이다.
z_password_unpack5:
    ldx zH0                         ; 6:B5D9 push hl
    phx
    ldx zL0
    phx
                                    ; 6:B5DA exx                                대체 레지스터로 작업. HL만 스택으로 넘긴다
    plx                             ; 6:B5DB pop hl
    stx zL1
    plx
    stx zH1
    ldx #<$0004                     ; 6:B5DC ld bc,00004h                       아이템 칸의 간격
    stx zC1
    stz zB1
    cmp #$80                        ; 6:B5DF rlca                               세 번 돌려 bit4를 bit7로 옮긴다
    rol a
    cmp #$80                        ; 6:B5E0 rlca
    rol a
    cmp #$80                        ; 6:B5E1 rlca
    rol a
    rol a                           ; 6:B5E2 rl a                               값의 bit4를 carry로
    sax                             ; 6:B5E4 rl (hl)                            첫째 칸의 bit0으로
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
    clc                             ; 6:B5E6 add hl,bc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
    rol a                           ; 6:B5E7 rl a                               값의 bit3
    sax                             ; 6:B5E9 rl (hl)                            둘째 칸
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
    clc                             ; 6:B5EB add hl,bc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
    rol a                           ; 6:B5EC rl a                               값의 bit2
    sax                             ; 6:B5EE rl (hl)                            셋째 칸
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
    clc                             ; 6:B5F0 add hl,bc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
    rol a                           ; 6:B5F1 rl a                               값의 bit1
    sax                             ; 6:B5F3 rl (hl)                            넷째 칸
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
    clc                             ; 6:B5F5 add hl,bc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
    rol a                           ; 6:B5F6 rl a                               값의 bit0
    sax                             ; 6:B5F8 rl (hl)                            다섯째 칸
    lda (zHL1)
    rol a
    sta (zHL1)
    sax
                                    ; 6:B5FA and 01fh                           이 결과를 쓰는 호출자는 없음
                                    ; 6:B5FC exx                                원래 레지스터로 복귀
    rts                             ; 6:B5FD ret

; ---- password_decode_fields   원본 6:B5FE  (원본 파일 D5FEh)
; 해독된 암호 값(E982h부터, 한 글자에 5비트)을 풀어 게임 상태에 넣는다.
; 입력: g_password_input에 XOR을 푼 값들. 첫 값(E982h)은 XOR 열쇠라서 건너뛴다. 값 0 = 열쇠로 센다.
; 값: 1 지역, 2·3 스크롤 위치 하위/상위 4비트, 4 잔기, 5 X/8, 6 Y/8, 7~11 플래그 묶음, 12 자원/4, 13 장비 유지,
; 14 지역 지도 횟수, 15 스테이지 지도 비트, 16 검사값, 17 마음의 구슬, 18 무기, 19 랭크, 20 전체 XOR 검사값.
; 값 5와 6의 합이 값 16과 다르면 아무것도 넣지 않고 돌아간다. 성공은 g_restart_flag = 80h로만 알린다.
; 지역, 무기, 랭크의 범위는 확인하지 않는다. 호출: password_check. 만드는 쪽은 password_encode.
z_password_decode_fields:
    ldx #<$3583                     ; 6:B5FE ld bc,0e983h                       값 1부터. BC = 읽을 위치
    stx zC0
    ldx #>$3583
    stx zB0
    lda (zBC0)                      ; 6:B601 ld a,(bc)                          값 1: 재시작 지역
    inc zC0                         ; 6:B602 inc bc
    bne m6_B602
    inc zB0
m6_B602:
    sta g_password_values+10        ; 6:B603 ld (0ec0ah),a                      EC00h~EC14h에 풀어 두고 검사한 뒤 반영
    lda (zBC0)                      ; 6:B606 ld a,(bc)                          값 2: 스크롤 위치의 하위 4비트
    inc zC0                         ; 6:B607 inc bc
    bne m6_B607
    inc zB0
m6_B607:
    sta zH0                         ; 6:B608 ld h,a
    lda (zBC0)                      ; 6:B609 ld a,(bc)                          값 3: 스크롤 위치의 상위 4비트
    inc zC0                         ; 6:B60A inc bc
    bne m6_B60A
    inc zB0
m6_B60A:
    asl a                           ; 6:B60B add a,a                            네 번 두 배 = 상위 4비트 자리로
    asl a                           ; 6:B60C add a,a
    asl a                           ; 6:B60D add a,a
    asl a                           ; 6:B60E add a,a
    ora zH0                         ; 6:B60F or h                               두 니블을 합침
    sta zL0                         ; 6:B610 ld l,a
    stz zH0                         ; 6:B611 ld h,000h                          상위 바이트는 항상 0
    ldx zL0                         ; 6:B613 ld (0ec10h),hl                     재시작 스크롤 위치
    stx g_password_values+16
    ldx zH0
    stx g_password_values+16+1
    lda (zBC0)                      ; 6:B616 ld a,(bc)                          값 4: 잔기 (이진 0~31)
    inc zC0                         ; 6:B617 inc bc
    bne m6_B617
    inc zB0
m6_B617:
    sta g_password_values+18        ; 6:B618 ld (0ec12h),a
    lda (zBC0)                      ; 6:B61B ld a,(bc)                          값 5: 재시작 X / 8
    asl a                           ; 6:B61C add a,a                            세 번 두 배 = 픽셀로
    asl a                           ; 6:B61D add a,a
    asl a                           ; 6:B61E add a,a
    inc zC0                         ; 6:B61F inc bc
    bne m6_B61F
    inc zB0
m6_B61F:
    sta g_password_values+19        ; 6:B620 ld (0ec13h),a                      재시작 X
    lda (zBC0)                      ; 6:B623 ld a,(bc)                          값 6: 재시작 Y / 8
    asl a                           ; 6:B624 add a,a                            세 번 두 배 = 픽셀로
    asl a                           ; 6:B625 add a,a
    asl a                           ; 6:B626 add a,a
    inc zC0                         ; 6:B627 inc bc
    bne m6_B627
    inc zB0
m6_B627:
    sta g_password_values+20        ; 6:B628 ld (0ec14h),a                      재시작 Y
    lda (zBC0)                      ; 6:B62B ld a,(bc)                          값 7: bit0-1 속도, bit2 아이템 1Bh, bit3 아이템 15h, bit4 지역 지도
    inc zC0                         ; 6:B62C inc bc
    bne m6_B62C
    inc zB0
m6_B62C:
    sta g_password_values           ; 6:B62D ld (g_password_values),a
    lda (zBC0)                      ; 6:B630 ld a,(bc)                          값 8: 아이템 10h~14h (보스 구역 입구의 영목)
    inc zC0                         ; 6:B631 inc bc
    bne m6_B631
    inc zB0
m6_B631:
    sta g_password_values+1         ; 6:B632 ld (0ec01h),a
    lda (zBC0)                      ; 6:B635 ld a,(bc)                          값 9: 아이템 16h~1Ah (종류 2 문의 영목)
    inc zC0                         ; 6:B636 inc bc
    bne m6_B636
    inc zB0
m6_B636:
    sta g_password_values+2         ; 6:B637 ld (0ec02h),a
    lda (zBC0)                      ; 6:B63A ld a,(bc)                          값 10: bit0-2 사격 단계, bit3 이동권, bit4 스테이지 지도 bit5
    inc zC0                         ; 6:B63B inc bc
    bne m6_B63B
    inc zB0
m6_B63B:
    sta g_password_values+3         ; 6:B63C ld (0ec03h),a
    lda (zBC0)                      ; 6:B63F ld a,(bc)                          값 11: 아이템 1Ch~20h (보스가 주는 영목)
    inc zC0                         ; 6:B640 inc bc
    bne m6_B640
    inc zB0
m6_B640:
    sta g_password_values+4         ; 6:B641 ld (0ec04h),a
    lda (zBC0)                      ; 6:B644 ld a,(bc)                          값 12: 무기 구입용 자원 / 4
    inc zC0                         ; 6:B645 inc bc
    bne m6_B645
    inc zB0
m6_B645:
    sta g_password_values+5         ; 6:B646 ld (0ec05h),a
    lda (zBC0)                      ; 6:B649 ld a,(bc)                          값 13: 장비 유지 횟수
    inc zC0                         ; 6:B64A inc bc
    bne m6_B64A
    inc zB0
m6_B64A:
    sta g_password_values+6         ; 6:B64B ld (0ec06h),a
    lda (zBC0)                      ; 6:B64E ld a,(bc)                          값 14: 지역 지도 횟수
    inc zC0                         ; 6:B64F inc bc
    bne m6_B64F
    inc zB0
m6_B64F:
    sta g_password_values+7         ; 6:B650 ld (0ec07h),a
    lda (zBC0)                      ; 6:B653 ld a,(bc)                          값 15: 스테이지 지도 비트 0~4
    inc zC0                         ; 6:B654 inc bc
    bne m6_B654
    inc zB0
m6_B654:
    sta g_password_values+8         ; 6:B655 ld (0ec08h),a
    lda g_password_input+5          ; 6:B658 ld a,(0e987h)                      값 5 (X / 8)
    sta zH0                         ; 6:B65B ld h,a
    lda g_password_input+6          ; 6:B65C ld a,(0e988h)                      값 6 (Y / 8)
    clc                             ; 6:B65F add a,h                            두 값의 합의 하위 5비트가 검사값
    adc zH0
    and #$1F                        ; 6:B660 and 01fh
    sta zH0                         ; 6:B662 ld h,a
    lda (zBC0)                      ; 6:B663 ld a,(bc)                          값 16: 암호에 든 검사값
    inc zC0                         ; 6:B664 inc bc
    bne m6_B664
    inc zB0
m6_B664:
    sec                             ; 6:B665 sub h
    sbc zH0
    beq r6_B666                     ; 6:B666 ret nz                             다르면 실패. g_restart_flag를 건드리지 않음
    rts
r6_B666:

; 값 5+6 검사를 통과한 뒤. 아이템 칸을 모두 비우고 풀어 둔 값을 게임 변수에 넣는다.
    ldx zH0                         ; 6:B667 push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 6:B668 push de
    phx
    ldx zE0
    phx
    ldx zB0                         ; 6:B669 push bc
    phx
    ldx zC0
    phx
    ldx #<g_item_speed_lv           ; 6:B66A ld hl,g_item_speed_lv              아이템 보유 칸 전체
    stx zL0
    ldx #>g_item_speed_lv
    stx zH0
    ldx #<$00AF                     ; 6:B66D ld bc,000afh                       C850h~C8FFh의 B0h바이트를 0으로
    stx zC0
    stz zB0
    jsr z_mem_clear_bc_plus_1       ; 6:B670 call mem_clear_bc_plus_1
    plx                             ; 6:B673 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 6:B674 pop de
    plx
    plx                             ; 6:B675 pop hl
    plx
    lda (zBC0)                      ; 6:B676 ld a,(bc)                          값 17: 마음의 구슬 5개
    inc zC0                         ; 6:B677 inc bc
    bne m6_B677
    inc zB0
m6_B677:
    sta g_password_values+9         ; 6:B678 ld (0ec09h),a
    lda (zBC0)                      ; 6:B67B ld a,(bc)                          값 18: 장비한 무기 (범위 검사 없음)
    inc zC0                         ; 6:B67C inc bc
    bne m6_B67C
    inc zB0
m6_B67C:
    sta g_weapon                    ; 6:B67D ld (g_weapon),a
    lda (zBC0)                      ; 6:B680 ld a,(bc)                          값 19: 난이도 랭크 (범위 검사 없음)
    sta g_rank                      ; 6:B681 ld (g_rank),a
    lda g_password_values+10        ; 6:B684 ld a,(0ec0ah)
    sta g_restart_area              ; 6:B687 ld (g_restart_area),a              암호로 받은 지역에서 재시작
    ldx g_password_values+16        ; 6:B68A ld hl,(0ec10h)
    stx zL0
    ldx g_password_values+16+1
    stx zH0
    ldx zL0                         ; 6:B68D ld (g_restart_pos),hl              재시작할 스크롤 위치
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    lda g_password_values+18        ; 6:B690 ld a,(0ec12h)                      잔기는 이진값으로 들어 있음
    sta zL0                         ; 6:B693 ld l,a
    stz zH0                         ; 6:B694 ld h,000h
    jsr z_bin16_to_bcd              ; 6:B696 call bin16_to_bcd                  BCD로 되돌림. E = 하위 두 자리
    lda zE0                         ; 6:B699 ld a,e
    sta g_rest_bcd                  ; 6:B69A ld (g_rest_bcd),a                  남은 수
    lda g_password_values+19        ; 6:B69D ld a,(0ec13h)
    sta g_restart_x                 ; 6:B6A0 ld (g_restart_x),a                 재시작 X
    lda g_password_values+20        ; 6:B6A3 ld a,(0ec14h)
    sta g_restart_y                 ; 6:B6A6 ld (g_restart_y),a                 재시작 Y
    lda g_password_values           ; 6:B6A9 ld a,(g_password_values)
    and #$03                        ; 6:B6AC and 003h                           bit0-1 = 이동 속도 단계
    sta g_item_speed_lv             ; 6:B6AE ld (g_item_speed_lv),a
    lda g_password_values+3         ; 6:B6B1 ld a,(0ec03h)
    and #$07                        ; 6:B6B4 and 007h                           bit0-2 = 사격 단계
    sta g_shot_power                ; 6:B6B6 ld (g_shot_power),a
    lda g_password_values+5         ; 6:B6B9 ld a,(0ec05h)                      자원은 4로 나눈 값 (한 글자라서 최대 31)
    asl a                           ; 6:B6BC add a,a                            네 배로 되돌림. 나머지 1~3은 잃는다
    asl a                           ; 6:B6BD add a,a
    sta g_powerup_currency          ; 6:B6BE ld (g_powerup_currency),a          최대 124
    lda g_password_values+6         ; 6:B6C1 ld a,(0ec06h)
    sta g_keep_equip_stock          ; 6:B6C4 ld (g_keep_equip_stock),a          장비 유지 횟수
    lda g_password_values+7         ; 6:B6C7 ld a,(0ec07h)
    sta g_area_map_uses             ; 6:B6CA ld (g_area_map_uses),a             지역 지도 횟수만 복원. g_area_map_bits는 0으로 남음
    lda g_password_values+3         ; 6:B6CD ld a,(0ec03h)                      스테이지 지도의 여섯째 비트는 값 10에 있음
    and #$10                        ; 6:B6D0 and 010h                           bit4 = 스테이지 6의 지도
    cmp #$80                        ; 6:B6D2 rlca                               bit5 자리로
    rol a
    sta zL0                         ; 6:B6D3 ld l,a
    lda g_password_values+8         ; 6:B6D4 ld a,(0ec08h)
    ora zL0                         ; 6:B6D7 or l                               비트 0~4와 합침
    sta g_stage_map_bits            ; 6:B6D8 ld (g_stage_map_bits),a
    clc                             ; 6:B6DB call count_set_bits_a              얻은 지도 수를 셈
    jsr z_count_set_bits_a
    sta g_stage_map_count           ; 6:B6DE ld (g_stage_map_count),a           지도 화면에 그릴 스테이지 수(F5로 열어도 줄지 않음)
    lda g_password_values+3         ; 6:B6E1 ld a,(0ec03h)
    and #$08                        ; 6:B6E4 and 008h                           bit3 = 이동권을 갖고 있었음
    beq z_b06_L_B6ED                ; 6:B6E6 jr z,b06_L_B6ED
    lda #$01                        ; 6:B6E8 ld a,001h                          원래 몇 장이든 1장만 돌려줌
    sta g_warp_tickets              ; 6:B6EA ld (g_warp_tickets),a

; 영목과 구슬 칸을 되살리고, 점수를 지우고, 재시작을 요청한다. password_decode_fields의 뒷부분.
z_b06_L_B6ED:
    lda g_password_values           ; 6:B6ED ld a,(g_password_values)
    and #$04                        ; 6:B6F0 and 004h                           값 7의 bit2 = 아이템 1Bh
    lsr a                           ; 6:B6F2 rrca                               두 번 돌려 bit0으로
    bcc m6_B6F2
    ora #$80
m6_B6F2:
    lsr a                           ; 6:B6F3 rrca
    bcc m6_B6F3
    ora #$80
m6_B6F3:
    sta g_item_door2_keys_6         ; 6:B6F4 ld (g_item_door2_keys_6),a         종류 2 문의 여섯째 영목
    lda g_password_values+1         ; 6:B6F7 ld a,(0ec01h)                      값 8
    ldx #<g_item_boss_door_keys     ; 6:B6FA ld hl,g_item_boss_door_keys        아이템 10h~14h
    stx zL0
    ldx #>g_item_boss_door_keys
    stx zH0
    jsr z_password_unpack5          ; 6:B6FD call password_unpack5
    lda g_password_values+2         ; 6:B700 ld a,(0ec02h)
    ldx #<g_item_door2_keys         ; 6:B703 ld hl,g_item_door2_keys            아이템 16h~1Ah
    stx zL0
    ldx #>g_item_door2_keys
    stx zH0
    jsr z_password_unpack5          ; 6:B706 call password_unpack5
    lda g_password_values           ; 6:B709 ld a,(g_password_values)
    and #$08                        ; 6:B70C and 008h                           값 7의 bit3 = 아이템 15h
    lsr a                           ; 6:B70E rrca                               세 번 돌려 bit0으로
    bcc m6_B70E
    ora #$80
m6_B70E:
    lsr a                           ; 6:B70F rrca
    bcc m6_B70F
    ora #$80
m6_B70F:
    lsr a                           ; 6:B710 rrca
    bcc m6_B710
    ora #$80
m6_B710:
    sta g_item_boss_door_keys_6     ; 6:B711 ld (g_item_boss_door_keys_6),a     보스 구역 입구의 여섯째 영목
    lda g_password_values+4         ; 6:B714 ld a,(0ec04h)
    ldx #<g_item_door3_keys         ; 6:B717 ld hl,g_item_door3_keys            아이템 1Ch~20h
    stx zL0
    ldx #>g_item_door3_keys
    stx zH0
    jsr z_password_unpack5          ; 6:B71A call password_unpack5
    lda g_password_values+9         ; 6:B71D ld a,(0ec09h)
    ldx #<g_item_hearts             ; 6:B720 ld hl,g_item_hearts                아이템 24h~28h
    stx zL0
    ldx #>g_item_hearts
    stx zH0
    jsr z_password_unpack5          ; 6:B723 call password_unpack5
    ldx #<g_score                   ; 6:B726 ld hl,g_score                      점수는 암호에 없으므로 0으로
    stx zL0
    ldx #>g_score
    stx zH0
    ldx #<$0002                     ; 6:B729 ld bc,00002h                       C158h~C15Ah의 3바이트
    stx zC0
    stz zB0
    jsr z_mem_clear_bc_plus_1       ; 6:B72C call mem_clear_bc_plus_1
    lda #$80                        ; 6:B72F ld a,080h                          80h: 지역 변경 요청이자 성공 표시
    sta g_stage                     ; 6:B731 ld (g_stage),a                     있을 수 없는 번호. 지역에 들어갈 때 스테이지가 바뀐 것으로 처리됨
    sta g_restart_flag              ; 6:B734 ld (g_restart_flag),a              bit7 = 다음 틱에 g_restart_area로 이동
    jsr z_shot_power_apply          ; 6:B737 call shot_power_apply              사격 단계에 맞춰 탄 수와 수명을 정함
                                    ; 6:B73A call load_weapon_sprite_pattern    장비한 무기의 탄 그림을 올림
    jsr z_clear_timed_item_effects  ; 6:B73D call clear_timed_item_effects      시간제 아이템 효과를 끔
    lda #$05                        ; 6:B740 ld a,005h
    sta g_next_state                ; 6:B742 ld (g_next_state),a                암호 화면이 끝나면 상태 5(플레이)로
    lda #$58                        ; 6:B745 ld a,058h                          58h = 암호 수락 곡
    jsr sound_request_filtered      ; 6:B747 call sound_request_filtered
    jmp q_screen_disable            ; 6:B74A jp screen_disable                  새 지역을 그릴 때까지 화면을 끔

; ---- count_set_bits_a   원본 6:B74D  (원본 파일 D74Dh)
; A에서 1인 비트의 수를 센다.
; 입력: A. 출력: A = 0~8. 파괴: BC, F. 호출: password_decode_fields(얻은 스테이지 지도 수 계산).
z_count_set_bits_a:
    stz zC0                         ; 6:B74D ld bc,00800h                       B = 8비트, C = 개수 0
    ldx #>$0800
    stx zB0
z_b06_L_B750:
    ror a                           ; 6:B750 rra                                다음 비트를 carry로
    bcs j6_B751                     ; 6:B751 jr nc,b06_L_B754                   0인 비트는 세지 않음
    clc
    bra z_b06_L_B754
j6_B751:
    inc zC0                         ; 6:B753 inc c
    sec
z_b06_L_B754:
    dec zB0                         ; 6:B754 djnz b06_L_B750                    8비트 반복
    bne z_b06_L_B750
    lda zC0                         ; 6:B756 ld a,c
    rts                             ; 6:B757 ret

; ---- password_values_to_chars   원본 6:B758  (원본 파일 D758h)
; 값 문자열을 화면에 보일 암호 글자로 그 자리에서 바꾼다.
; 입력: HL = 값들(FFh로 끝남). 파괴: AF, C, HL. 호출: password_show_current_code.
z_password_values_to_chars:
    lda (zHL0)                      ; 6:B758 ld a,(hl)
    cmp #$FF                        ; 6:B759 cp 0ffh                            문자열의 끝인가
    bne r6_B75B                     ; 6:B75B ret z
    rts
r6_B75B:
    jsr z_password_value_to_char    ; 6:B75C call password_value_to_char        값 0~31 → '0'~'9', 'A'~'V'
    jsr z_password_char_swap_enc    ; 6:B75F call password_char_swap_enc        헷갈리는 '0'과 'O'를 'Z'와 'Y'로
    sta (zHL0)                      ; 6:B762 ld (hl),a
    inc zL0                         ; 6:B763 inc hl
    bne m6_B763
    inc zH0
m6_B763:
    bra z_password_values_to_chars  ; 6:B764 jr password_values_to_chars        다음 글자

; ---- password_value_to_char   원본 6:B766  (원본 파일 D766h)
; 값을 글자로 바꾼다: 0~9는 '0'~'9', 10 이상은 'A'부터.
; 입력: A = 값. 출력: A = 글자. 파괴: C, F. 호출: password_values_to_chars.
z_password_value_to_char:
    cmp #$0A                        ; 6:B766 cp 00ah                            숫자로 나타낼 값인가
    ldx #$30                        ; 6:B768 ld c,030h                          숫자의 시작 '0'
    stx zC0
    bcc z_b06_L_B76E                ; 6:B76A jr c,b06_L_B76E
    ldx #$37                        ; 6:B76C ld c,037h                          37h = 'A' - 10. 10이 'A'가 되게 함
    stx zC0
z_b06_L_B76E:
    clc                             ; 6:B76E add a,c                            글자 코드
    adc zC0
    rts                             ; 6:B76F ret

; ---- password_chars_to_values   원본 6:B770  (원본 파일 D770h)
; 입력한 암호 글자들을 값으로 그 자리에서 바꾼다. FFh에서 멈춘다.
; 입력: HL = 글자들. 파괴: AF, HL. 호출: password_check. 범위를 벗어난 글자의 carry는 확인하지 않는다.
z_password_chars_to_values:
    lda (zHL0)                      ; 6:B770 ld a,(hl)
    cmp #$FF                        ; 6:B771 cp 0ffh                            입력의 끝인가
    bne r6_B773                     ; 6:B773 ret z
    rts
r6_B773:
    jsr z_password_char_swap_dec    ; 6:B774 call password_char_swap_dec        'Z'와 'Y'를 '0'과 'O'로
    jsr z_password_char_to_value    ; 6:B777 call password_char_to_value        글자 → 값. carry는 쓰지 않음
    sta (zHL0)                      ; 6:B77A ld (hl),a
    inc zL0                         ; 6:B77B inc hl
    bne m6_B77B
    inc zH0
m6_B77B:
    bra z_password_chars_to_values  ; 6:B77C jr password_chars_to_values        다음 글자

; ---- password_char_to_value   원본 6:B77E  (원본 파일 D77Eh)
; 글자를 값으로 바꾼다: '0'~'9' → 0~9, 'A'부터 → 10 이상.
; 입력: A = 글자. 출력: A = 값, carry = '0'보다 작거나 값이 23h 이상. 파괴: F.
; 3Ah~40h는 걸러지지 않고 3~9가 되지만, 입력 단계에서 막으므로 들어오지 않는다. 호출: password_chars_to_values.
z_password_char_to_value:
    sec                             ; 6:B77E sub 030h                           '0'을 뺀다
    sbc #$30
    bcs r6_B780                     ; 6:B780 ret c                              '0'보다 작은 글자
    rts
r6_B780:
    cmp #$0A                        ; 6:B781 cp 00ah                            숫자였는가
                                    ; 6:B783 ccf                                carry를 뒤집어 정상이면 0이 되게 함
    bcs r6_B784                     ; 6:B784 ret nc                             숫자면 끝
    rts
r6_B784:
    sec                             ; 6:B785 sub 007h                           'A'가 10이 되도록
    sbc #$07
    bcs r6_B787                     ; 6:B787 ret c                              10 이상에서 7을 빼므로 성립하지 않음
    rts
r6_B787:
    cmp #$23                        ; 6:B788 cp 023h                            23h = 'Z'의 값. 여기부터 범위 밖
                                    ; 6:B78A ccf                                carry = 23h 이상
    rts                             ; 6:B78B ret

; ---- password_xor_check   원본 6:B7EE  (원본 파일 D7EEh)
; 입력한 암호 값 전체의 XOR을 구한다. 올바른 암호면 0이다(마지막 값이 앞 값들의 XOR이므로).
; 입력: g_password_input(FFh로 끝남). 출력: A. 파괴: D, HL, F. 호출: password_check.
z_password_xor_check:
    cla                             ; 6:B7EE xor a                              누적값 0에서 시작
    ldx #<g_password_input          ; 6:B7EF ld hl,g_password_input
    stx zL0
    ldx #>g_password_input
    stx zH0
z_b06_L_B7F2:
    sax                             ; 6:B7F2 ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    inc zL0                         ; 6:B7F3 inc hl
    bne m6_B7F3
    inc zH0
m6_B7F3:
    inc zD0                         ; 6:B7F4 inc d                              FFh면 0이 됨
    bne r6_B7F5                     ; 6:B7F5 ret z                              끝. A = 누적 XOR
    rts
r6_B7F5:
    dec zD0                         ; 6:B7F6 dec d                              원래 값으로
    eor zD0                         ; 6:B7F7 xor d                              누적
    bra z_b06_L_B7F2                ; 6:B7F8 jr b06_L_B7F2

; ---- password_show_correct   원본 6:B852  (원본 파일 D852h)
; 제목 PASSWORD를 지우고 같은 자리에 CORRECT를 쓴다.
; 파괴: AF, BC, DE, HL. 호출: password_check.
z_password_show_correct:
    ldx #<(d_text_b06_B3EC)         ; 6:B852 ld hl,text_b06_B3EC                제목 PASSWORD
    stx zL0
    ldx #>(d_text_b06_B3EC)
    stx zH0
    jsr z_erase_text_list_scrolled  ; 6:B855 call erase_text_list_scrolled      같은 길이만큼 빈칸으로 지움
    ldx #<(d_text_b06_B840)         ; 6:B858 ld hl,text_b06_B840                글 CORRECT를 같은 자리에
    stx zL0
    ldx #>(d_text_b06_B840)
    stx zH0
    jmp z_draw_text_list_scrolled   ; 6:B85B jp draw_text_list_scrolled

; ---- password_match_keywords   원본 6:B85E  (원본 파일 D85Eh)
; 입력을 키워드 17개와 차례로 비교하고, 맞으면 그 효과를 실행한다.
; 출력: A = g_password_keyword_matched, NZ = 키워드로 처리함. 파괴: 모든 주 레지스터. 호출: password_check.
z_password_match_keywords:
    cla                             ; 6:B85E xor a
    sta g_password_keyword_matched  ; 6:B85F ld (g_password_keyword_matched),a  일치 표시를 지움
    stz zL0                         ; 6:B862 ld hl,00000h                       0 = 다음 상태를 정하지 않음
    stz zH0
    ldx zL0                         ; 6:B865 ld (g_next_state),hl               하위 상태까지 함께 지움
    stx g_next_state
    ldx zH0
    stx g_next_state+1
    ldx #$11                        ; 6:B868 ld b,011h                          11h = 17개. 번호 16부터 0까지 거꾸로
    stx zB0
z_b06_L_B86A:
    ldx zB0                         ; 6:B86A push bc
    phx
    ldx zC0
    phx
    jsr z_password_try_keyword      ; 6:B86B call password_try_keyword          B-1번 키워드와 비교. 효과 코드의 ret도 여기로 돌아옴
    plx                             ; 6:B86E pop bc
    stx zC0
    plx
    stx zB0
    dec zB0                         ; 6:B86F djnz b06_L_B86A
    bne z_b06_L_B86A
    lda g_password_keyword_matched  ; 6:B871 ld a,(g_password_keyword_matched)  하나라도 맞았는가
                                    ; 6:B874 or a
    rts                             ; 6:B875 ret

; ---- password_try_keyword   원본 6:B876  (원본 파일 D876h)
; 키워드 하나를 입력과 비교하고, 맞으면 문자열 바로 뒤의 효과 코드로 뛴다.
; 입력: B = 키워드 번호 + 1. 파괴: AF, DE, HL(효과 코드는 BC도). 호출: password_match_keywords.
; 한 키워드는 한 번만 쓸 수 있다. 사용 표시는 g_keyword_used + B(C601h~C611h)에 남고 새 게임 때 지워진다.
; 길이 검사가 한 글자 뒤를 보므로 키워드 뒤에 아무 글자나 하나 더 붙여도 맞는 것으로 친다.
; 반대로 그 뒤쪽 자리에 BS가 남긴 00h가 있으면 맞지 않는다.
z_password_try_keyword:
    ldx #<(d_password_keyword_ptrs) ; 6:B876 ld de,password_keyword_ptrs        키워드 주소표 (색인 0부터)
    stx zE0
    ldx #>(d_password_keyword_ptrs)
    stx zD0
    lda zB0                         ; 6:B879 ld a,b
    dec a                           ; 6:B87A dec a                              표 색인 = B - 1
    jsr z_read_word_table_de        ; 6:B87B call read_word_table_de            DE = 키워드 문자열
    ldx #<g_password_input          ; 6:B87E ld hl,g_password_input
    stx zL0
    ldx #>g_password_input
    stx zH0
z_b06_L_B881:
    lda (zDE0)                      ; 6:B881 ld a,(de)                          키워드의 다음 글자
    inc zE0                         ; 6:B882 inc de
    bne m6_B882
    inc zD0
m6_B882:
    ora #$00                        ; 6:B883 or a                               00h면 키워드의 끝
    bne z_b06_L_B89B                ; 6:B884 jr nz,b06_L_B89B                   아직 비교할 글자가 남음
    inc zL0                         ; 6:B886 inc hl                             입력[길이]를 보지 않고 한 칸 건너뜀
    bne m6_B886
    inc zH0
m6_B886:
    lda (zHL0)                      ; 6:B887 ld a,(hl)                          입력[길이+1]
    inc a                           ; 6:B888 inc a                              FFh면 0이 됨
    beq r6_B889                     ; 6:B889 ret nz                             입력이 더 길면 불일치
    rts
r6_B889:
    ldx #<g_keyword_used            ; 6:B88A ld hl,g_keyword_used               사용 여부 배열
    stx zL0
    ldx #>g_keyword_used
    stx zH0
    lda zB0                         ; 6:B88D ld a,b                             B는 1~17이므로 첫 바이트는 쓰지 않음
    jsr z_add_hl_a                  ; 6:B88E call add_hl_a
    lda (zHL0)                      ; 6:B891 ld a,(hl)                          이미 쓴 키워드인가
                                    ; 6:B892 or a
    beq r6_B893                     ; 6:B893 ret nz                             두 번째부터는 불일치로 처리
    rts
r6_B893:
    inc a                           ; 6:B894 inc a
    sta g_password_keyword_matched  ; 6:B895 ld (g_password_keyword_matched),a  일치 표시 = 1
    sta (zHL0)                      ; 6:B898 ld (hl),a                          이 키워드를 사용함으로 표시
; [이식] 키워드의 효과 코드로 뛰는 자리. 계산한 주소 대신 분기표를 쓴다.
;        원본 6:B899~B89A: ex de,hl / jp (hl)
    lda zB0                         ; 6:B899 ld a,b
    dec a                           ; 6:B899 dec a
    asl a                           ; 6:B899 call jump_inline_table
    tax
    jmp (t_6_B899,x)
z_b06_L_B89B:
    cmp (zHL0)                      ; 6:B89B cp (hl)                            입력 글자와 비교
    php                             ; 6:B89C inc hl
    inc zL0
    bne m6_B89C
    inc zH0
m6_B89C:
    plp
    beq r6_B89D                     ; 6:B89D ret nz                             다르면 불일치
    rts
r6_B89D:
    bra z_b06_L_B881                ; 6:B89E jr b06_L_B881                      다음 글자
