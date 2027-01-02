; =============================================================================================
; 객체 B의 배열 갱신과 그리기 (배경에 겹쳐 그리는 부품)
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- obj_b_find_free_slot   원본 1:74B3  (원본 파일 34B3h)
; 객체 B의 0~5번 칸에서 빈 칸을 찾는다.
; 출력: Z = 찾음(HL = 빈 칸, B = 그 칸을 포함한 남은 칸 수), NZ = 모두 사용 중. 파괴: A, B, DE, HL
z_obj_b_find_free_slot:
    ldx #$06                        ; 1:74B3 ld b,006h                          여섯 칸을 검사
    stx zB0
    ldx #<g_enemyB                  ; 1:74B5 ld hl,g_enemyB                     0번 칸부터
    stx zL0
    ldx #>g_enemyB
    stx zH0
    bra z_L_74B8

; ---- spawn_entry_compare_pos   원본 1:752F  (원본 파일 352Fh)
; 배치 항목의 9비트 위치를 현재 위치와 비교한다.
; 입력: DE = 항목 워드, BC = 현재 위치. 출력: Z = 같음, 캐리 = 항목이 더 작음(이미 지남). 파괴: A
z_spawn_entry_compare_pos:
    lda zD0                         ; 1:752F ld a,d
    and #$01                        ; 1:7530 and 001h                           위치의 bit8만 남기고 종류를 제거
    cmp zB0                         ; 1:7532 cp b                               상위 비트부터 비교
    beq r1_7533                     ; 1:7533 ret nz                             다르면 여기서 대소가 정해짐
    bcs n1_7533a
    sec
    bra n1_7533b
n1_7533a: clc
n1_7533b:
    rts
r1_7533:
    lda zE0                         ; 1:7534 ld a,e
    cmp zC0                         ; 1:7535 cp c                               하위 8비트 비교
    bcs n1_7536a                    ; 1:7536 ret
    sec
    bra n1_7536b
n1_7536a: clc
n1_7536b:
    rts

; ---- enemyB_update_all   원본 1:7537  (원본 파일 3537h)
; 객체 B 8칸을 차례로 갱신한다.
; 호출: 뱅크 0 5C96h(플레이), 5CD5h(플레이어 사망 중), 뱅크 6 AF8Ch(엔딩). 파괴: 모든 주 레지스터
z_enemyB_update_all:
    ldx #<g_enemyB                  ; 1:7537 ld hl,g_enemyB                     0번 칸부터
    stx zL0
    ldx #>g_enemyB
    stx zH0
    ldx #$08                        ; 1:753A ld b,008h                          8칸
    stx zB0
z_L_753C:
    lda (zHL0)                      ; 1:753C ld a,(hl)                          A = 종류
                                    ; 1:753D or a
    beq z_L_7547                    ; 1:753E jr z,L_7547                        빈 칸은 건너뜀
    ldx zB0                         ; 1:7540 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:7541 push hl
    phx
    ldx zL0
    phx
    jsr z_enemyB_update             ; 1:7542 call enemyB_update                 HL = 객체, A = 종류, B = 남은 칸 수
    plx                             ; 1:7545 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:7546 pop bc
    stx zC0
    plx
    stx zB0
z_L_7547:
    ldx #<$0080                     ; 1:7547 ld de,00080h                       다음 칸까지의 간격
    stx zE0
    stz zD0
    clc                             ; 1:754A add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:754B djnz L_753C
    bne z_L_753C
    rts                             ; 1:754D ret

; ---- enemyB_update   원본 1:754E  (원본 파일 354Eh)
; 객체 B 하나를 스크롤만큼 내리고 종류별 갱신 루틴으로 점프한다.
; 입력: HL = 객체, A = 종류, B = 남은 칸 수(8~1). Y가 F0h~F3h가 되면 화면 아래로 나간 것으로 보고 없앤다.
; 새 객체의 Y는 F8h(화면 위 바깥)에서 시작하므로 이 범위에 걸리지 않는다.
z_enemyB_update:
    ldx zH0                         ; 1:754E push hl                            IX = 객체
    phx
    ldx zL0
    phx
    plx                             ; 1:754F pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$40                        ; 1:7551 ld (ix+040h),b                     +40h = 칸마다 다른 번호 8~1 (배경 저장 칸 번호로도 씀)
    sax
    lda zB0
    sta (zIX),y
    sax
    sta zA2                         ; 1:7554 ex af,af'                          종류를 보조 A에 보관
    lda g_scroll_delta              ; 1:7555 ld a,(g_scroll_delta)              이번 틱에 움직인 스크롤 픽셀
    inc zL0                         ; 1:7558 inc l                              HL = 객체 +3 (Y)
    inc zL0                         ; 1:7559 inc l
    inc zL0                         ; 1:755A inc l
    clc                             ; 1:755B add a,(hl)                         Y += 스크롤
    adc (zHL0)
    sta (zHL0)                      ; 1:755C ld (hl),a
    sec                             ; 1:755D sub 0f0h                           화면 아래 경계 F0h 기준
    sbc #$F0
    cmp #$04                        ; 1:755F cp 004h                            F0h~F3h인지 검사
    bcs *+5                         ; 1:7561 jr c,L_75D1                        화면을 벗어남: 칸을 비움
    jmp z_L_75D1
    ldx zA2                         ; 1:7563 ex af,af'                          종류를 되찾음
    sta zA2
    txa
    dec a                           ; 1:7564 dec a                              표는 종류 1부터 시작
    asl a                           ; 1:7565 call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_7565,x)

; ---- enemyB_draw_all   원본 1:7601  (원본 파일 3601h)
; 객체 B 8칸의 그림 부품 가운데 다시 그릴 것을 그린다.
; 호출: 뱅크 0 5C99h, 5CD8h, 뱅크 6 AF8Fh. 항상 enemyB_update_all 바로 다음이다.
z_enemyB_draw_all:
    ldx #<g_enemyB                  ; 1:7601 ld hl,g_enemyB                     0번 칸부터
    stx zL0
    ldx #>g_enemyB
    stx zH0
    ldx #$08                        ; 1:7604 ld b,008h                          8칸
    stx zB0
z_L_7606:
    lda (zHL0)                      ; 1:7606 ld a,(hl)
                                    ; 1:7607 or a
    beq z_L_7611                    ; 1:7608 jr z,L_7611                        빈 칸은 건너뜀
    ldx zH0                         ; 1:760A push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:760B push bc
    phx
    ldx zC0
    phx
    jsr z_obj_b_draw_parts          ; 1:760C call obj_b_draw_parts              HL = 객체
    bbs0 zXP,z_i1_760F_x

; z_i1_760F = 원본 1:760F
z_i1_760F:
    plx                             ; 1:760F pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 1:7610 pop hl
    stx zL0
    plx
    stx zH0
z_L_7611:
    ldx #<$0080                     ; 1:7611 ld de,00080h                       다음 칸까지의 간격
    stx zE0
    stz zD0
    clc                             ; 1:7614 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:7615 djnz L_7606
    bne z_L_7606
    rmb0 zXP                        ; 1:7617 ret
    rts

; z_i1_760F_x = 원본 1:760F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i1_760F_x:
    plx                             ; 1:760F pop bc
    stx zC1
    plx
    stx zB1
    plx                             ; 1:7610 pop hl
    stx zL1
    plx
    stx zH1

; z_L_7611_x = 원본 1:7611 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7611_x:
    ldx #<$0080                     ; 1:7611 ld de,00080h                       다음 칸까지의 간격
    stx zE1
    stz zD1
    clc                             ; 1:7614 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 1:7615 djnz L_7606
    bne z_L_7606_x
    smb0 zXP                        ; 1:7617 ret
    rts

; z_L_7606_x = 원본 1:7606 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7606_x:
    lda (zHL1)                      ; 1:7606 ld a,(hl)
                                    ; 1:7607 or a
    beq z_L_7611_x                  ; 1:7608 jr z,L_7611                        빈 칸은 건너뜀
    ldx zH1                         ; 1:760A push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:760B push bc
    phx
    ldx zC1
    phx
    jsr z_obj_b_draw_parts_x        ; 1:760C call obj_b_draw_parts              HL = 객체
    bbs0 zXP,z_i1_760F_x
    bra z_i1_760F

; ---- obj_b_draw_parts   원본 1:7618  (원본 파일 3618h)
; 객체 B 하나의 부품(최대 4개)을 훑어 다시 그리기 표시(bit7)가 있는 것만 그린다. 입력: HL = 객체.
; 부품 8바이트(객체 +20h부터): 종류, dy, dx, 높이, 너비, 원본 Y, 원본 X, 저장 칸 번호.
; 종류 0은 목록의 끝이다. 객체 좌표는 E900h(여기서는 g_password_print_pos와 다른 용도)에 둔다.
z_obj_b_draw_parts:
    ldx zH0                         ; 1:7618 push hl                            IX = 객체 (배경 저장에서 +40h를 읽음)
    phx
    ldx zL0
    phx
    plx                             ; 1:7619 pop ix
    stx zIX
    plx
    stx zIX+1
    inc zL0                         ; 1:761B inc l                              HL = 객체 +3
    inc zL0                         ; 1:761C inc l
    inc zL0                         ; 1:761D inc l
    lda (zHL0)                      ; 1:761E ld e,(hl)                          E = 객체 Y
    sta zE0
    inc zL0                         ; 1:761F inc l                              HL = 객체 +5
    inc zL0                         ; 1:7620 inc l
    lda (zHL0)                      ; 1:7621 ld d,(hl)                          D = 객체 X
    sta zD0
    ldx zE0                         ; 1:7622 ld (g_password_print_pos),de       E900h = 객체 Y, E901h = 객체 X
    stx g_password_print_pos
    ldx zD0
    stx g_password_print_pos+1
    ldx #<$001B                     ; 1:7626 ld de,0001bh                       +5에서 +20h까지의 거리
    stx zE0
    stz zD0
    ldx #$04                        ; 1:7629 ld b,004h                          부품은 최대 4개
    stx zB0

; 부품 하나를 검사한다. 두 번째부터는 DE = 8이다.
z_L_762B:
    clc                             ; 1:762B add hl,de                          HL = 다음 부품
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:762C ld a,(hl)                          부품의 종류
                                    ; 1:762D or a
    bne r1_762E                     ; 1:762E ret z                              0 = 목록 끝
    rmb0 zXP
    rts
r1_762E:
    bpl z_L_7639                    ; 1:762F jp p,L_7639                        bit7 = 0: 이번에는 그리지 않음
    ldx zH0                         ; 1:7632 push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:7633 push bc
    phx
    ldx zC0
    phx
    jsr z_obj_b_part_draw_dispatch  ; 1:7634 call obj_b_part_draw_dispatch      종류별로 그림
    bbs0 zXP,z_i1_7637_x

; z_i1_7637 = 원본 1:7637
z_i1_7637:
    plx                             ; 1:7637 pop bc                             처리 루틴이 EXX 상태를 바꿔도 스택에서 되찾음
    stx zC0
    plx
    stx zB0
    plx                             ; 1:7638 pop hl
    stx zL0
    plx
    stx zH0
z_L_7639:
    ldx #<$0008                     ; 1:7639 ld de,00008h                       부품 하나의 길이
    stx zE0
    stz zD0
    dec zB0                         ; 1:763C djnz L_762B
    bne z_L_762B
    rmb0 zXP                        ; 1:763E ret
    rts

; z_i1_7637_x = 원본 1:7637 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i1_7637_x:
    plx                             ; 1:7637 pop bc                             처리 루틴이 EXX 상태를 바꿔도 스택에서 되찾음
    stx zC1
    plx
    stx zB1
    plx                             ; 1:7638 pop hl
    stx zL1
    plx
    stx zH1

; z_L_7639_x = 원본 1:7639 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7639_x:
    ldx #<$0008                     ; 1:7639 ld de,00008h                       부품 하나의 길이
    stx zE1
    stz zD1
    dec zB1                         ; 1:763C djnz L_762B
    bne z_L_762B_x
    smb0 zXP                        ; 1:763E ret
    rts

; z_L_762B_x = 원본 1:762B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_762B_x:
    clc                             ; 1:762B add hl,de                          HL = 다음 부품
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 1:762C ld a,(hl)                          부품의 종류
                                    ; 1:762D or a
    bne r1_762E_2                   ; 1:762E ret z                              0 = 목록 끝
    smb0 zXP
    rts
r1_762E_2:
    bpl z_L_7639_x                  ; 1:762F jp p,L_7639                        bit7 = 0: 이번에는 그리지 않음
    ldx zH1                         ; 1:7632 push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:7633 push bc
    phx
    ldx zC1
    phx
    jsr z_obj_b_part_draw_dispatch_x ; 1:7634 call obj_b_part_draw_dispatch      종류별로 그림
    bbs0 zXP,z_i1_7637_x
    bra z_i1_7637

; z_obj_b_draw_parts_x = 원본 1:7618 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_draw_parts_x:
    ldx zH1                         ; 1:7618 push hl                            IX = 객체 (배경 저장에서 +40h를 읽음)
    phx
    ldx zL1
    phx
    plx                             ; 1:7619 pop ix
    stx zIX
    plx
    stx zIX+1
    inc zL1                         ; 1:761B inc l                              HL = 객체 +3
    inc zL1                         ; 1:761C inc l
    inc zL1                         ; 1:761D inc l
    lda (zHL1)                      ; 1:761E ld e,(hl)                          E = 객체 Y
    sta zE1
    inc zL1                         ; 1:761F inc l                              HL = 객체 +5
    inc zL1                         ; 1:7620 inc l
    lda (zHL1)                      ; 1:7621 ld d,(hl)                          D = 객체 X
    sta zD1
    ldx zE1                         ; 1:7622 ld (g_password_print_pos),de       E900h = 객체 Y, E901h = 객체 X
    stx g_password_print_pos
    ldx zD1
    stx g_password_print_pos+1
    ldx #<$001B                     ; 1:7626 ld de,0001bh                       +5에서 +20h까지의 거리
    stx zE1
    stz zD1
    ldx #$04                        ; 1:7629 ld b,004h                          부품은 최대 4개
    stx zB1
    bra z_L_762B_x

; ---- obj_b_part_draw_dispatch   원본 1:763F  (원본 파일 363Fh)
; 부품 종류의 하위 4비트로 그리기 방법을 골라 점프한다. 다시 그리기 표시(bit7)는 여기서 지워진다.
; 입력: A = 부품 종류, HL = 부품. 처리 루틴에는 보조 HL = 부품 +1(dy)로 넘어간다.
z_obj_b_part_draw_dispatch:
    and #$0F                        ; 1:763F and 00fh                           그리기 방법 1~12
    bne r1_7641                     ; 1:7641 ret z                              0이면 그릴 것이 없음
    rmb0 zXP
    rts
r1_7641:
    sta (zHL0)                      ; 1:7642 ld (hl),a                          bit4~7을 지워 저장 (bit7 = 다시 그리기 표시)
    inc zL0                         ; 1:7643 inc hl                             부품 +1 = dy
    bne m1_7643
    inc zH0
m1_7643:
    dec a                           ; 1:7644 dec a                              표는 1부터 시작
                                    ; 1:7645 exx                                부품 주소를 보조 레지스터에 보관
    asl a                           ; 1:7646 call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_7646_x,x)

; z_obj_b_part_draw_dispatch_x = 원본 1:763F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_draw_dispatch_x:
    and #$0F                        ; 1:763F and 00fh                           그리기 방법 1~12
    bne r1_7641_2                   ; 1:7641 ret z                              0이면 그릴 것이 없음
    smb0 zXP
    rts
r1_7641_2:
    sta (zHL1)                      ; 1:7642 ld (hl),a                          bit4~7을 지워 저장 (bit7 = 다시 그리기 표시)
    inc zL1                         ; 1:7643 inc hl                             부품 +1 = dy
    bne m1_7643_2
    inc zH1
m1_7643_2:
    dec a                           ; 1:7644 dec a                              표는 1부터 시작
                                    ; 1:7645 exx                                부품 주소를 보조 레지스터에 보관
    asl a                           ; 1:7646 call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_7646,x)

; ---- bg_save_alloc_vram_pos   원본 1:7701  (원본 파일 3701h)
; 16x16 배경 저장 칸을 하나 잡고 그 칸의 VRAM 위치를 구한다.
; 출력: Z = 성공(L = 칸의 하위 주소 80h~97h, D = X, E = Y), NZ = 빈 칸 없음. 호출: 아이템 표시(7B3Eh).
z_bg_save_alloc_vram_pos:
    jsr z_bg_save_slot_alloc        ; 1:7701 call bg_save_slot_alloc            빈 저장 칸을 잡음
    beq r1_7704                     ; 1:7704 ret nz                             빈 칸이 없음
    rts
r1_7704:
    bra z_L_770B                    ; 1:7705 jr L_770B                          L로 위치를 계산

; 칸 번호 n을 위치로 바꾼다. X = (n / 2) x 16, Y = C0h 또는 D0h(n이 홀수). n의 bit7은 계산에서 사라진다.
z_L_770B:
    lda zL0                         ; 1:770B ld a,l                             L = 칸 번호
    asl a                           ; 1:770C add a,a                            세 번 두 배로: 번호 x 8
    asl a                           ; 1:770D add a,a
    asl a                           ; 1:770E add a,a
    sta zC0                         ; 1:770F ld c,a                             번호 x 8을 보관
    and #$F0                        ; 1:7710 and 0f0h                           짝수 부분 x 8 = (번호 / 2) x 16
    sta zD0                         ; 1:7712 ld d,a                             D = 저장 칸 X
    lda zC0                         ; 1:7713 ld a,c
    and #$08                        ; 1:7714 and 008h                           번호의 bit0
    asl a                           ; 1:7716 add a,a                            홀수 칸이면 16픽셀 아래
    clc                             ; 1:7717 add a,0c0h                         저장 영역의 첫 Y = C0h
    adc #$C0
    sta zE0                         ; 1:7719 ld e,a                             E = 저장 칸 Y
    lda #$00                        ; 1:771A xor a                              Z = 성공
    rts                             ; 1:771B ret

; ---- bg_save_vram_pos_from_ix40   원본 1:7707  (원본 파일 3707h)
; 객체 B의 +40h(1~8)를 저장 칸 번호로 삼아 VRAM 위치를 구한다. 호출: obj_b_part_save_bg.
; 출력: L = 칸 번호, D = X, E = Y(페이지 1), Z. 파괴: A, C
z_bg_save_vram_pos_from_ix40:
    ldy #$40                        ; 1:7707 ld a,(ix+040h)                     갱신 때 적은 칸 번호 8~1
    lda (zIX),y
    sta zL0                         ; 1:770A ld l,a                             이 번호를 저장 칸으로 사용
    bra z_L_770B

; z_bg_save_vram_pos_from_ix40_x = 원본 1:7707 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_bg_save_vram_pos_from_ix40_x:
    ldy #$40                        ; 1:7707 ld a,(ix+040h)                     갱신 때 적은 칸 번호 8~1
    lda (zIX),y
    sta zL1                         ; 1:770A ld l,a                             이 번호를 저장 칸으로 사용
    lda zL1                         ; 1:770B ld a,l                             L = 칸 번호
    asl a                           ; 1:770C add a,a                            세 번 두 배로: 번호 x 8
    asl a                           ; 1:770D add a,a
    asl a                           ; 1:770E add a,a
    sta zC1                         ; 1:770F ld c,a                             번호 x 8을 보관
    and #$F0                        ; 1:7710 and 0f0h                           짝수 부분 x 8 = (번호 / 2) x 16
    sta zD1                         ; 1:7712 ld d,a                             D = 저장 칸 X
    lda zC1                         ; 1:7713 ld a,c
    and #$08                        ; 1:7714 and 008h                           번호의 bit0
    asl a                           ; 1:7716 add a,a                            홀수 칸이면 16픽셀 아래
    clc                             ; 1:7717 add a,0c0h                         저장 영역의 첫 Y = C0h
    adc #$C0
    sta zE1                         ; 1:7719 ld e,a                             E = 저장 칸 Y
                                    ; 1:771A xor a                              Z = 성공
    rts                             ; 1:771B ret

; ---- bg_save_slot_alloc   원본 1:771C  (원본 파일 371Ch)
; 배경 저장 칸 24개를 뒤(CB97h)에서부터 살펴 빈 칸을 잡는다.
; 출력: Z = 성공(HL = 칸), NZ = 모두 사용 중. 파괴: A, B, HL
; 객체 B는 표시 없이 앞쪽 칸(1~8)을 쓰므로 뒤에서부터 잡아 겹침을 피하는 것으로 보인다(추정).
z_bg_save_slot_alloc:
    ldx #<g_bg_save_slots_last      ; 1:771C ld hl,g_bg_save_slots_last         마지막 칸부터
    stx zL0
    ldx #>g_bg_save_slots_last
    stx zH0
    ldx #$18                        ; 1:771F ld b,018h                          칸 수 24
    stx zB0
    cla                             ; 1:7721 xor a
z_L_7722:
    cmp (zHL0)                      ; 1:7722 cp (hl)                            0 = 빈 칸
    beq z_L_7729                    ; 1:7723 jr z,L_7729
    php                             ; 1:7725 dec hl                             앞 칸으로
    ldx zL0
    bne m1_7725
    dec zH0
m1_7725:
    dec zL0
    plp
    php                             ; 1:7726 djnz L_7722
    dec zB0
    beq j1_7726
    plp
    bra z_L_7722
j1_7726:
    plp
    rts                             ; 1:7728 ret                                NZ = 빈 칸 없음
z_L_7729:
    php                             ; 1:7729 ld (hl),001h                       사용 중으로 표시 (Z는 유지됨)
    lda #$01
    sta (zHL0)
    plp
    rts                             ; 1:772B ret

; ---- obj_b_part_read_copy_params   원본 1:7739  (원본 파일 3739h)
; 부품의 필드를 VDP 복사에 쓸 값으로 바꾼다.
; 입력: HL = 부품 +1, E900h/E901h = 객체 Y/X. 파괴: A
; 출력: E = VRAM Y(세로 스크롤 포함), D = X, C = 높이, B = 너비, L = 원본 Y, H = 원본 X
z_obj_b_part_read_copy_params:
    lda g_password_print_pos        ; 1:7739 ld a,(g_password_print_pos)        객체 Y
    clc                             ; 1:773C add a,(hl)                         dy를 더함
    adc (zHL0)
    sta zE0                         ; 1:773D ld e,a
    lda g_vscroll_px                ; 1:773E ld a,(g_vscroll_px)                세로 스크롤
    clc                             ; 1:7741 add a,e                            화면 Y를 VRAM Y로 (256에서 돌아감)
    adc zE0
    sta zE0                         ; 1:7742 ld e,a
    inc zL0                         ; 1:7743 inc l                              부품 +2 = dx
    lda g_password_print_pos+1      ; 1:7744 ld a,(0e901h)                      객체 X
    clc                             ; 1:7747 add a,(hl)                         dx를 더함
    adc (zHL0)
    sta zD0                         ; 1:7748 ld d,a                             D = 화면 X
    inc zL0                         ; 1:7749 inc l
    lda (zHL0)                      ; 1:774A ld c,(hl)                          부품 +3 = 높이
    sta zC0
    inc zL0                         ; 1:774B inc l
    lda (zHL0)                      ; 1:774C ld b,(hl)                          부품 +4 = 너비
    sta zB0
    inc zL0                         ; 1:774D inc l
    ldx zD0                         ; 1:774E push de                            화면 위치를 보관
    phx
    ldx zE0
    phx
    lda (zHL0)                      ; 1:774F ld e,(hl)                          부품 +5 = 원본 Y
    sta zE0
    inc zL0                         ; 1:7750 inc l
    lda (zHL0)                      ; 1:7751 ld d,(hl)                          부품 +6 = 원본 X
    sta zD0
    ldx zE0                         ; 1:7752 ex de,hl                           HL = 원본 위치
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 1:7753 pop de                             DE = 화면 위치
    stx zE0
    plx
    stx zD0
    rts                             ; 1:7754 ret

; z_obj_b_part_read_copy_params_x = 원본 1:7739 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_read_copy_params_x:
    lda g_password_print_pos        ; 1:7739 ld a,(g_password_print_pos)        객체 Y
    clc                             ; 1:773C add a,(hl)                         dy를 더함
    adc (zHL1)
    sta zE1                         ; 1:773D ld e,a
    lda g_vscroll_px                ; 1:773E ld a,(g_vscroll_px)                세로 스크롤
    clc                             ; 1:7741 add a,e                            화면 Y를 VRAM Y로 (256에서 돌아감)
    adc zE1
    sta zE1                         ; 1:7742 ld e,a
    inc zL1                         ; 1:7743 inc l                              부품 +2 = dx
    lda g_password_print_pos+1      ; 1:7744 ld a,(0e901h)                      객체 X
    clc                             ; 1:7747 add a,(hl)                         dx를 더함
    adc (zHL1)
    sta zD1                         ; 1:7748 ld d,a                             D = 화면 X
    inc zL1                         ; 1:7749 inc l
    lda (zHL1)                      ; 1:774A ld c,(hl)                          부품 +3 = 높이
    sta zC1
    inc zL1                         ; 1:774B inc l
    lda (zHL1)                      ; 1:774C ld b,(hl)                          부품 +4 = 너비
    sta zB1
    inc zL1                         ; 1:774D inc l
    ldx zD1                         ; 1:774E push de                            화면 위치를 보관
    phx
    ldx zE1
    phx
    lda (zHL1)                      ; 1:774F ld e,(hl)                          부품 +5 = 원본 Y
    sta zE1
    inc zL1                         ; 1:7750 inc l
    lda (zHL1)                      ; 1:7751 ld d,(hl)                          부품 +6 = 원본 X
    sta zD1
    ldx zE1                         ; 1:7752 ex de,hl                           HL = 원본 위치
    stx zL1
    ldx zD1
    stx zH1
    plx                             ; 1:7753 pop de                             DE = 화면 위치
    stx zE1
    plx
    stx zD1
    rts                             ; 1:7754 ret

; ---- enemy_shot_update_all   원본 1:7755  (원본 파일 3755h)
; 적 탄 8개를 움직이고, 지형에 막히거나 화면을 벗어난 탄을 없앤다.
; 호출: 뱅크 0 5C81h(플레이), 5CC3h(플레이어 사망 중). 파괴: 모든 주 레지스터, IX
; 탄 칸: +0 종류, +2 Y, +4 X, +6 이동 여부, +7 vy, +9 vx, +0Bh 가속 여부, +0Ch ay, +0Eh ax, +11h 지형 무시.
; 좌표, 속도, 가속도는 모두 8.8 고정소수점 워드이다.
z_enemy_shot_update_all:
    ldx #<g_enemy_shots             ; 1:7755 ld ix,g_enemy_shots                적 탄 배열
    stx zIX
    ldx #>g_enemy_shots
    stx zIX+1
    ldx #$08                        ; 1:7759 ld b,008h                          8칸
    stx zB0
z_L_775B:
    lda (zIX)                       ; 1:775B ld a,(ix+000h)                     +0 = 탄 종류
                                    ; 1:775E and a
    bne *+5                         ; 1:775F jp z,L_77F9                        0 = 빈 칸
    jmp z_L_77F9
    ldx zB0                         ; 1:7762 push bc
    phx
    ldx zC0
    phx
    ldy #$0B                        ; 1:7763 bit 0,(ix+00bh)                    +0Bh bit0 = 가속 사용
    lda (zIX),y
    and #$01
    beq z_L_778F                    ; 1:7767 jr z,L_778F                        가속하지 않는 탄
    ldy #$0C                        ; 1:7769 ld e,(ix+00ch)                     DE = Y 가속도
    lda (zIX),y
    sta zE0
    ldy #$0D                        ; 1:776C ld d,(ix+00dh)
    lda (zIX),y
    sta zD0
    ldy #$07                        ; 1:776F ld l,(ix+007h)                     HL = Y 속도
    lda (zIX),y
    sta zL0
    ldy #$08                        ; 1:7772 ld h,(ix+008h)
    lda (zIX),y
    sta zH0
    clc                             ; 1:7775 add hl,de                          Y 속도 += Y 가속도
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$07                        ; 1:7776 ld (ix+007h),l                     새 Y 속도 저장
    lda zL0
    sta (zIX),y
    ldy #$08                        ; 1:7779 ld (ix+008h),h
    lda zH0
    sta (zIX),y
    ldy #$0E                        ; 1:777C ld e,(ix+00eh)                     DE = X 가속도
    lda (zIX),y
    sta zE0
    ldy #$0F                        ; 1:777F ld d,(ix+00fh)
    lda (zIX),y
    sta zD0
    ldy #$09                        ; 1:7782 ld l,(ix+009h)                     HL = X 속도
    lda (zIX),y
    sta zL0
    ldy #$0A                        ; 1:7785 ld h,(ix+00ah)
    lda (zIX),y
    sta zH0
    clc                             ; 1:7788 add hl,de                          X 속도 += X 가속도
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$09                        ; 1:7789 ld (ix+009h),l                     새 X 속도 저장
    lda zL0
    sta (zIX),y
    ldy #$0A                        ; 1:778C ld (ix+00ah),h
    lda zH0
    sta (zIX),y

; 속도를 좌표에 더한다.
z_L_778F:
    ldy #$06                        ; 1:778F bit 0,(ix+006h)                    +6 bit0 = 이동 사용
    lda (zIX),y
    and #$01
    beq z_L_77BB                    ; 1:7793 jr z,L_77BB                        움직이지 않는 탄
    ldy #$07                        ; 1:7795 ld e,(ix+007h)                     DE = Y 속도
    lda (zIX),y
    sta zE0
    ldy #$08                        ; 1:7798 ld d,(ix+008h)
    lda (zIX),y
    sta zD0
    ldy #$02                        ; 1:779B ld l,(ix+002h)                     HL = Y 좌표 (8.8)
    lda (zIX),y
    sta zL0
    ldy #$03                        ; 1:779E ld h,(ix+003h)
    lda (zIX),y
    sta zH0
    clc                             ; 1:77A1 add hl,de                          Y += Y 속도
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$02                        ; 1:77A2 ld (ix+002h),l                     새 Y 저장
    lda zL0
    sta (zIX),y
    ldy #$03                        ; 1:77A5 ld (ix+003h),h
    lda zH0
    sta (zIX),y
    ldy #$09                        ; 1:77A8 ld e,(ix+009h)                     DE = X 속도
    lda (zIX),y
    sta zE0
    ldy #$0A                        ; 1:77AB ld d,(ix+00ah)
    lda (zIX),y
    sta zD0
    ldy #$04                        ; 1:77AE ld l,(ix+004h)                     HL = X 좌표 (8.8)
    lda (zIX),y
    sta zL0
    ldy #$05                        ; 1:77B1 ld h,(ix+005h)
    lda (zIX),y
    sta zH0
    clc                             ; 1:77B4 add hl,de                          X += X 속도
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$04                        ; 1:77B5 ld (ix+004h),l                     새 X 저장
    lda zL0
    sta (zIX),y
    ldy #$05                        ; 1:77B8 ld (ix+005h),h
    lda zH0
    sta (zIX),y

; 탄을 없앨 조건을 검사한다. 지형 다음에 화면 경계를 본다.
z_L_77BB:
    ldy #$11                        ; 1:77BB bit 0,(ix+011h)                    +11h bit0 = 지형을 무시하는 탄
    lda (zIX),y
    and #$01
    bne z_L_77CC                    ; 1:77BF jr nz,L_77CC                       벽을 통과하는 탄은 지형 검사를 생략
    ldy #$03                        ; 1:77C1 ld e,(ix+003h)                     E = Y 정수부
    lda (zIX),y
    sta zE0
    ldy #$05                        ; 1:77C4 ld d,(ix+005h)                     D = X 정수부
    lda (zIX),y
    sta zD0
    jsr z_terrain_shot_block_at     ; 1:77C7 call terrain_shot_block_at         캐리 = 탄을 막는 지형 (타일 속성 bit2)
    bcs z_L_77DE                    ; 1:77CA jr c,L_77DE                        벽에 맞음: 제거
z_L_77CC:
    ldy #$03                        ; 1:77CC ld a,(ix+003h)                     Y 정수부
    lda (zIX),y
    cmp #$DF                        ; 1:77CF cp 0dfh                            화면 아래쪽 경계
    bcs z_L_77DE                    ; 1:77D1 jr nc,L_77DE                       Y >= DFh: 제거 (위로 넘어간 값도 포함)
    ldy #$05                        ; 1:77D3 ld a,(ix+005h)                     X 정수부
    lda (zIX),y
    cmp #$F8                        ; 1:77D6 cp 0f8h                            오른쪽 경계
    bcs z_L_77DE                    ; 1:77D8 jr nc,L_77DE                       X >= F8h: 제거
    cmp #$07                        ; 1:77DA cp 007h                            왼쪽 경계
    bcs z_L_77F8                    ; 1:77DC jr nc,L_77F8                       X >= 7: 화면 안이므로 유지

; 탄을 없애고 쓰던 스프라이트를 화면 밖으로 보낸다.
z_L_77DE:
    cla                             ; 1:77DE xor a
    sta (zIX)                       ; 1:77DF ld (ix+000h),a                     종류 0 = 빈 칸
    ldx zIX+1                       ; 1:77E2 push ix                            HL = 탄 칸의 시작
    phx
    ldx zIX
    phx
    plx                             ; 1:77E4 pop hl
    stx zL0
    plx
    stx zH0
    smb5 zL0                        ; 1:77E5 set 5,l                            +20h = 스프라이트 수
    lda (zHL0)                      ; 1:77E7 ld b,(hl)
    sta zB0
    inc zL0                         ; 1:77E8 inc l                              +21h = 첫 스프라이트 항목 (5바이트씩)
z_L_77E9:
    lda (zHL0)                      ; 1:77E9 ld a,(hl)                          항목의 첫 바이트 = 속성 버퍼 안의 거리
    ldx #<g_sprite_attrs_enemyA     ; 1:77EA ld de,g_sprite_attrs_enemyA        거리의 기준은 E628h (10번 스프라이트)
    stx zE0
    ldx #>g_sprite_attrs_enemyA
    stx zD0
    clc                             ; 1:77ED add a,e
    adc zE0
    sta zE0                         ; 1:77EE ld e,a                             DE = 이 스프라이트의 Y 주소
    lda #$E0                        ; 1:77EF ld a,0e0h                          E0h = 숨김이자 빈 스프라이트 표시
    sta (zDE0)                      ; 1:77F1 ld (de),a                          스프라이트 반납
    lda zL0                         ; 1:77F2 ld a,l
    clc                             ; 1:77F3 add a,005h                         다음 5바이트 항목
    adc #$05
    sta zL0                         ; 1:77F5 ld l,a
    dec zB0                         ; 1:77F6 djnz L_77E9                        이 탄의 스프라이트를 모두 반납
    bne z_L_77E9
z_L_77F8:
    plx                             ; 1:77F8 pop bc
    stx zC0
    plx
    stx zB0
z_L_77F9:
    ldx #<$0080                     ; 1:77F9 ld de,00080h                       다음 탄 칸까지의 간격
    stx zE0
    stz zD0
    clc                             ; 1:77FC add ix,de
    lda zIX
    adc zE0
    sta zIX
    lda zIX+1
    adc zD0
    sta zIX+1
    dec zB0                         ; 1:77FE dec b
    beq *+5                         ; 1:77FF jp nz,L_775B                       8칸을 모두 처리
    jmp z_L_775B
    rts                             ; 1:7802 ret
