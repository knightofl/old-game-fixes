; =============================================================================================
; 떨어진 아이템의 상태와 표시
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- item_update_all   원본 1:7B13  (원본 파일 3B13h)
; 아이템 16칸을 갱신한다. play_update가 충돌 판정(collision_all) 다음에 부른다. 파괴: AF, BC, DE, HL.
; 아이템 칸(10h바이트): +0 상태, +1 번호, +2 Y, +3 X, +4 배경 저장 칸 주소의 하위 바이트.
; 상태: 0 빈 칸, 1 배경 저장, 2 그림 표시, 3 대기(이때만 주울 수 있음), 4 주움(배경 복원).
z_item_update_all:
    ldx #<g_items                   ; 1:7B13 ld hl,g_items                      아이템 배열 CC00h
    stx zL0
    ldx #>g_items
    stx zH0
    ldx #<$0010                     ; 1:7B16 ld de,00010h                       칸 크기
    stx zE0
    stz zD0
    ldx #$10                        ; 1:7B19 ld b,010h                          16칸
    stx zB0
z_L_7B1B:
    lda (zHL0)                      ; 1:7B1B ld a,(hl)                          상태 0 = 빈 칸
                                    ; 1:7B1C or a
    beq z_L_7B2D                    ; 1:7B1D jr z,L_7B2D                        빈 칸은 건너뜀
    sta zC0                         ; 1:7B1F ld c,a                             C = 상태
    ldx zH0                         ; 1:7B20 push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:7B21 push bc
    phx
    ldx zC0
    phx
    jsr z_item_scroll_or_despawn    ; 1:7B22 call item_scroll_or_despawn        carry = 화면에 남아 있음
    bcc r1_7B25                     ; 1:7B25 call c,item_state_step             남아 있을 때만 상태 처리
    jsr z_item_state_step
r1_7B25:
    plx                             ; 1:7B28 pop bc
    plx
    stx zB0
    plx                             ; 1:7B29 pop hl
    stx zL0
    plx
    stx zH0
    ldx #<$0010                     ; 1:7B2A ld de,00010h                       호출이 DE를 깨므로 칸 크기를 다시 넣음
    stx zE0
    stz zD0
z_L_7B2D:
    clc                             ; 1:7B2D add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:7B2E djnz L_7B1B                        16칸 반복
    bne z_L_7B1B
    rts                             ; 1:7B30 ret

; ---- item_state_step   원본 1:7B31  (원본 파일 3B31h)
; 아이템의 상태를 한 단계 처리한다. 입력: HL = 아이템 칸(+0), C = 상태.
; 상태 1은 여기서 화면의 16x16 배경을 페이지 1의 저장 칸에 복사하고 상태 2로 넘어간다.
; 저장 칸이 없으면 상태를 바꾸지 않아 다음 틱에 다시 시도한다.
z_item_state_step:
    lda zC0                         ; 1:7B31 ld a,c
    dec a                           ; 1:7B32 dec a                              두 번 줄여 0이면 상태 2
    dec a                           ; 1:7B33 dec a
    beq z_item_state2_show_icon     ; 1:7B34 jr z,item_state2_show_icon         상태 2: 그림을 그림
    dec a                           ; 1:7B36 dec a                              한 번 더 줄여 0이면 상태 3, 음수면 상태 1
    bne *+5                         ; 1:7B37 jp z,L_7BB1                        상태 3: 할 일 없음
    jmp z_L_7BB1
    bmi *+5                         ; 1:7B3A jp p,L_7BB2                        상태 4 이상: 배경을 되돌리고 없앰
    jmp z_L_7BB2
    ldx zH0                         ; 1:7B3D push hl
    phx
    ldx zL0
    phx
    jsr z_bg_save_alloc_vram_pos    ; 1:7B3E call bg_save_alloc_vram_pos        L = 저장 칸 주소 하위, DE = 저장 위치. NZ면 빈 칸 없음
    beq *+5                         ; 1:7B41 jp nz,L_7BDA                       저장 칸이 없으면 다음 틱으로 미룸
    jmp z_L_7BDA
    lda zL0                         ; 1:7B44 ld a,l                             A = 저장 칸 주소의 하위 바이트
    plx                             ; 1:7B45 pop hl
    stx zL0
    plx
    stx zH0
    sax                             ; 1:7B46 ld (hl),002h                       상태 2로
    lda #$02
    sta (zHL0)
    sax
    ldx zD0                         ; 1:7B48 push de                            저장 위치를 잠시 보관
    phx
    ldx zE0
    phx
    smb2 zL0                        ; 1:7B49 set 2,l                            L += 4: 배경 저장 칸 자리
    sta (zHL0)                      ; 1:7B4B ld (hl),a                          +4 = 저장 칸(CBxxh의 하위 바이트)
    dec zL0                         ; 1:7B4C dec l
    lda (zHL0)                      ; 1:7B4D ld d,(hl)                          D = 화면 X (+3)
    sta zD0
    dec zL0                         ; 1:7B4E dec l
    lda g_vscroll_px                ; 1:7B4F ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 줄
    clc                             ; 1:7B52 add a,(hl)                         +2 = 화면 Y
    adc (zHL0)
    sta zE0                         ; 1:7B53 ld e,a
    ldx zE0                         ; 1:7B54 ex de,hl                           HL = 화면 쪽 (H = X, L = 줄)
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 1:7B55 pop de                             DE = 저장 위치
    stx zE0
    plx
    stx zD0
    lda #$04                        ; 1:7B56 ld a,004h                          원본 페이지 0 → 대상 페이지 1
    ldx #<$1010                     ; 1:7B58 ld bc,01010h                       16×16픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    jmp vdp_copy_rect_wrap_sy       ; 1:7B5B jp vdp_copy_rect_wrap_sy           원본이 256줄 경계에 걸리면 나누어 복사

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
    jmp vdp_copy_logical_wrap_dy    ; 1:7B7A jp vdp_copy_logical_wrap_dy        대상이 256줄 경계에 걸리면 나누어 복사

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
    bra z_L_7B68                    ; 1:7B95 jr L_7B68                          바탕 위에 겹쳐 그림

; 상태 3: 플레이어가 주울 때까지 아무것도 하지 않는다.
z_L_7BB1:
    rts                             ; 1:7BB1 ret

; 상태 4: 저장해 둔 배경을 화면에 되돌리고 아이템 칸과 저장 칸을 비운다. 입력: HL = 아이템 칸(+0).
z_L_7BB2:
    cla                             ; 1:7BB2 ld (hl),000h                       상태 0: 아이템 칸을 비움
    sta (zHL0)
    inc zL0                         ; 1:7BB4 inc l
    inc zL0                         ; 1:7BB5 inc l
    lda g_vscroll_px                ; 1:7BB6 ld a,(g_vscroll_px)                화면 Y + 세로 스크롤 = VRAM의 줄
    clc                             ; 1:7BB9 add a,(hl)                         +2 = 화면 Y
    adc (zHL0)
    sta zE0                         ; 1:7BBA ld e,a                             E = 대상 줄
    inc zL0                         ; 1:7BBB inc l
    lda (zHL0)                      ; 1:7BBC ld d,(hl)                          D = 화면 X (+3)
    sta zD0
    inc zL0                         ; 1:7BBD inc l
    lda (zHL0)                      ; 1:7BBE ld l,(hl)                          +4 = 저장 칸 주소의 하위 바이트
    sta zL0
; [이식] 저장 칸 사용표가 RAM의 다른 페이지로 옮겨져서 상위 바이트를 새 자리로 바꿨다 (값은 어셈블러가 계산).
;        원본 1:7BBF~7BC0: ld h,0cbh
    ldx #>g_spawn_index             ; 1:7BBF ld h,hi(0CB00h)
    stx zH0
    cla                             ; 1:7BC1 ld (hl),000h                       저장 칸 반납
    sta (zHL0)
    lda zL0                         ; 1:7BC3 ld a,l                             칸 번호로 저장 위치를 다시 계산
    asl a                           ; 1:7BC4 add a,a                            × 8 (80h 비트는 넘쳐서 사라짐)
    asl a                           ; 1:7BC5 add a,a
    asl a                           ; 1:7BC6 add a,a
    sta zC0                         ; 1:7BC7 ld c,a
    and #$F0                        ; 1:7BC8 and 0f0h                           원본 X = (칸 / 2) × 16
    sta zH0                         ; 1:7BCA ld h,a                             H = 원본 X
    lda zC0                         ; 1:7BCB ld a,c
    and #$08                        ; 1:7BCC and 008h                           홀수 칸이면 8
    asl a                           ; 1:7BCE add a,a                            홀수 칸이면 16줄 아래
    clc                             ; 1:7BCF add a,0c0h                         저장 영역은 C0h줄부터
    adc #$C0
    sta zL0                         ; 1:7BD1 ld l,a                             L = 원본 줄 C0h 또는 D0h
    lda #$01                        ; 1:7BD2 ld a,001h                          원본 페이지 1 → 대상 페이지 0
    ldx #<$1010                     ; 1:7BD4 ld bc,01010h                       16×16픽셀
    stx zC0
    ldx #>$1010
    stx zB0
    jmp vdp_copy_rect_wrap_dy       ; 1:7BD7 jp vdp_copy_rect_wrap_dy           대상이 256줄 경계에 걸리면 나누어 복사
z_L_7BDA:
    plx                             ; 1:7BDA pop hl
    plx
    rts                             ; 1:7BDB ret

; ---- item_scroll_or_despawn   원본 1:7BDC  (원본 파일 3BDCh)
; 스크롤에 맞춰 아이템을 내리고, 화면 아래로 나가면 없앤다. 입력: HL = 아이템 칸(+0).
; 출력: carry = 1이면 남아 있음(HL 보존), 0이면 없어짐. 파괴: A(없앨 때는 DE도).
; 스크롤이 움직인 틱마다 양과 상관없이 1픽셀만 내린다. 나갈 때 배경은 복원하지 않고 저장 칸만 반납한다.
; 배경을 저장하기 전(상태 1)에 나가면 +4에 남은 예전 값으로 엉뚱한 저장 칸을 비울 수 있다(발생은 확인 안 됨).
z_item_scroll_or_despawn:
    lda g_scroll_delta              ; 1:7BDC ld a,(g_scroll_delta)
                                    ; 1:7BDF or a                               스크롤이 움직였는가
                                    ; 1:7BE0 scf                                carry = 1: 남아 있음 (Z는 그대로)
    bne r1_7BE1                     ; 1:7BE1 ret z                              멈춰 있으면 그대로 둠
    sec
    rts
r1_7BE1:
    inc zL0                         ; 1:7BE2 inc l
    inc zL0                         ; 1:7BE3 inc l
    lda (zHL0)                      ; 1:7BE4 ld a,(hl)                          +2 = 화면 Y
    inc a                           ; 1:7BE5 inc a                              스크롤 양과 무관하게 1만 더함
    sta (zHL0)                      ; 1:7BE6 ld (hl),a
    sec                             ; 1:7BE7 sub 0d0h                           Y가 D0h~D7h인가
    sbc #$D0
    cmp #$08                        ; 1:7BE9 cp 008h                            범위 안이면 carry
    dec zL0                         ; 1:7BEB dec l
    dec zL0                         ; 1:7BEC dec l
                                    ; 1:7BED ccf                                carry를 뒤집어 범위 밖이면 1
    bcc r1_7BEE                     ; 1:7BEE ret c                              아직 화면 안
    sec
    rts
r1_7BEE:
    cla                             ; 1:7BEF ld (hl),000h                       상태 0: 아이템 제거
    sta (zHL0)
    smb2 zL0                        ; 1:7BF1 set 2,l                            L += 4: 배경 저장 칸 자리
    lda (zHL0)                      ; 1:7BF3 ld e,(hl)                          저장 칸 주소의 하위 바이트
    sta zE0
; [이식] 저장 칸 사용표가 RAM의 다른 페이지로 옮겨져서 상위 바이트를 새 자리로 바꿨다 (값은 어셈블러가 계산).
;        원본 1:7BF4~7BF5: ld d,0cbh
    ldx #>g_spawn_index             ; 1:7BF4 ld d,hi(0CB00h)
    stx zD0
    cla                             ; 1:7BF6 xor a                              carry = 0: 없어졌음을 알림
    sta (zDE0)                      ; 1:7BF7 ld (de),a                          배경 저장 칸 반납
    clc                             ; 1:7BF8 ret
    rts

; ---- probe_add_player   원본 1:7BFC  (원본 파일 3BFCh)
; 충돌 판정 점 목록(g_probes)에 플레이어의 점 3개를 넣는다. collision_all이 매번 처음에 부른다.
; 목록 항목은 3바이트 {맞음 표시, Y, X}. EA00h~EA08h가 플레이어, EA09h부터가 플레이어 탄, FFh가 끝이다.
; 점: (x, y-4), (x+2, y-7), (x-2, y-7). 점프 높이는 빼지 않은 땅 위의 좌표다. 파괴: AF, BC, DE, HL.
z_probe_add_player:
    ldx #<g_probes                  ; 1:7BFC ld hl,g_probes                     EA00h의 값으로 목록 28바이트를 채움
    stx zL0
    ldx #>g_probes
    stx zH0
    ldx #<g_probes_1                ; 1:7BFF ld de,g_probes_1
    stx zE0
    ldx #>g_probes_1
    stx zD0
    ldx #<$001B                     ; 1:7C02 ld bc,0001bh                       플레이어 3점 + 탄 6점 + 끝 표시 = 28바이트
    stx zC0
    stz zB0
    jsr n_ldir0                     ; 1:7C05 ldir                               바로 앞 바이트를 계속 복사해 채움
    lda g_player_x                  ; 1:7C07 ld a,(g_player_x)                  D = 플레이어 X
    sta zD0                         ; 1:7C0A ld d,a
    lda g_player_y                  ; 1:7C0B ld a,(g_player_y)                  E = 플레이어 Y
    sta zE0                         ; 1:7C0E ld e,a
    ldx #<g_probes                  ; 1:7C0F ld hl,g_probes
    stx zL0
    ldx #>g_probes
    stx zH0
    sax                             ; 1:7C12 ld (hl),000h                       점 0: 맞음 표시 지움
    cla
    sta (zHL0)
    sax
    inc zL0                         ; 1:7C14 inc l
    clc                             ; 1:7C15 add a,0fch                         점 0의 Y = 플레이어 Y - 4
    adc #$FC
    sta (zHL0)                      ; 1:7C17 ld (hl),a                          점 0의 Y
    inc zL0                         ; 1:7C18 inc l                              X는 그대로
    lda zD0                         ; 1:7C19 ld (hl),d
    sta (zHL0)
    inc zL0                         ; 1:7C1A inc l
    lda #$F9                        ; 1:7C1B ld a,0f9h                          점 1과 2의 Y = 플레이어 Y - 7
    clc                             ; 1:7C1D add a,e
    adc zE0
    sta zE0                         ; 1:7C1E ld e,a
    lda #$02                        ; 1:7C1F ld a,002h
    clc                             ; 1:7C21 add a,d                            점 1의 X = 플레이어 X + 2
    adc zD0
    sax                             ; 1:7C22 ld (hl),000h                       점 1: 맞음 표시 지움
    cla
    sta (zHL0)
    sax
    inc zL0                         ; 1:7C24 inc l
    sax                             ; 1:7C25 ld (hl),e                          점 1의 Y
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:7C26 inc l
    sta (zHL0)                      ; 1:7C27 ld (hl),a                          점 1의 X
    inc zL0                         ; 1:7C28 inc l
    lda #$FE                        ; 1:7C29 ld a,0feh                          점 2의 X = 플레이어 X - 2
    clc                             ; 1:7C2B add a,d
    adc zD0
    sax                             ; 1:7C2C ld (hl),000h                       점 2: 맞음 표시 지움
    cla
    sta (zHL0)
    sax
    inc zL0                         ; 1:7C2E inc l
    sax                             ; 1:7C2F ld (hl),e                          점 2의 Y (점 1과 같음)
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:7C30 inc l
    sta (zHL0)                      ; 1:7C31 ld (hl),a                          점 2의 X
    rts                             ; 1:7C32 ret
