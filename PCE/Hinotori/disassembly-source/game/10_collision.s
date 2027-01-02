; =============================================================================================
; 충돌 판정: 플레이어, 탄, 적, 아이템, 지형
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- probe_add_shots   원본 1:7C33  (원본 파일 3C33h)
; 판정 점 목록에 살아 있는 플레이어 탄의 위치를 차례로 넣고 FFh로 끝낸다.
; 빈 칸은 건너뛰므로 목록의 순서는 살아 있는 탄의 순서다(player_shots_mark_hit이 같은 순서로 읽는다).
; 파괴: AF, B, DE, HL, IX와 HL'.
z_probe_add_shots:
    ldx #<$2B09                     ; 1:7C33 ld hl,0ea09h                       HL' = 플레이어 3점 다음
    stx zL0
    ldx #>$2B09
    stx zH0
                                    ; 1:7C36 exx                                이후 HL' = 목록, HL = 탄 배열
    ldx #<g_player_shots            ; 1:7C37 ld hl,g_player_shots
    stx zL1
    ldx #>g_player_shots
    stx zH1
    ldx #$06                        ; 1:7C3A ld b,006h                          탄 6칸
    stx zB1
z_L_7C3C_x:
    lda (zHL1)                      ; 1:7C3C ld a,(hl)
                                    ; 1:7C3D or a
    beq z_L_7C52_x                  ; 1:7C3E jr z,L_7C52                        빈 칸은 목록에 넣지 않음
    ldx zH1                         ; 1:7C40 push hl
    phx
    ldx zL1
    phx
    plx                             ; 1:7C41 pop ix
    stx zIX
    plx
    stx zIX+1
                                    ; 1:7C43 exx
    cla                             ; 1:7C44 ld (hl),000h                       맞음 표시 지움
    sta (zHL0)
    inc zL0                         ; 1:7C46 inc l
    ldy #$03                        ; 1:7C47 ld a,(ix+003h)                     +03h = 탄 Y
    lda (zIX),y
    sta (zHL0)                      ; 1:7C4A ld (hl),a                          목록에 Y
    inc zL0                         ; 1:7C4B inc l
    ldy #$05                        ; 1:7C4C ld a,(ix+005h)                     +05h = 탄 X
    lda (zIX),y
    sta (zHL0)                      ; 1:7C4F ld (hl),a                          목록에 X
    inc zL0                         ; 1:7C50 inc l
                                    ; 1:7C51 exx
z_L_7C52_x:
    ldx #<$0020                     ; 1:7C52 ld de,00020h                       다음 탄 칸
    stx zE1
    stz zD1
    clc                             ; 1:7C55 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 1:7C56 djnz L_7C3C                        6칸 반복
    bne z_L_7C3C_x
                                    ; 1:7C58 exx
    lda #$FF                        ; 1:7C59 ld (hl),0ffh                       목록 끝 표시
    sta (zHL0)
                                    ; 1:7C5B exx
    rts                             ; 1:7C5C ret

; ---- collide_enemyB   원본 1:7C5D  (원본 파일 3C5Dh)
; 객체 B 8칸을 판정 점들과 비교한다. collision_all에서 부른다.
z_collide_enemyB_x:
    ldx #<g_enemyB                  ; 1:7C5D ld hl,g_enemyB
    stx zL1
    ldx #>g_enemyB
    stx zH1
    ldx #$08                        ; 1:7C60 ld b,008h                          객체 B 8칸
    stx zB1
z_L_7C62_x:
    lda (zHL1)                      ; 1:7C62 ld a,(hl)                          종류 0 = 빈 칸
                                    ; 1:7C63 or a
    beq z_L_7C6D_x                  ; 1:7C64 jr z,L_7C6D                        빈 칸은 건너뜀
    ldx zH1                         ; 1:7C66 push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:7C67 push bc
    phx
    ldx zC1
    phx
    jsr z_objB_vs_probes_x          ; 1:7C68 call objB_vs_probes                맞은 결과는 객체의 상자 레코드에 기록됨
    plx                             ; 1:7C6B pop bc
    stx zC1
    plx
    stx zB1
    plx                             ; 1:7C6C pop hl
    stx zL1
    plx
    stx zH1
z_L_7C6D_x:
    ldx #<$0080                     ; 1:7C6D ld de,00080h                       칸 크기 80h
    stx zE1
    stz zD1
    clc                             ; 1:7C70 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 1:7C71 djnz L_7C62
    bne z_L_7C62_x
    rts                             ; 1:7C73 ret

; ---- objB_vs_probes   원본 1:7C74  (원본 파일 3C74h)
; 객체 B 하나의 판정 상자들을 판정 점과 비교하고, 맞은 상자에 피격 플래그를 적는다.
; 입력: HL = 객체 B(+0). 파괴: AF, BC, DE, HL, IY와 C', DE', HL'.
; 상자(8바이트, +50h부터): +0 플래그, +1 dY, +2 dX, +3 높이, +4 너비, +5 피격 플래그, +6 판정 대상.
; 플래그 bit7: 상자 1개뿐. bit6: 상자 5개를 각각 검사. 둘 다 0: 첫 상자(바깥)에 맞았을 때만 나머지 4개를 검사.
z_objB_vs_probes_x:
    inc zL1                         ; 1:7C74 inc l
    inc zL1                         ; 1:7C75 inc l
    inc zL1                         ; 1:7C76 inc l
    lda (zHL1)                      ; 1:7C77 ld a,(hl)                          +03h = 객체 Y
    sta zE1                         ; 1:7C78 ld e,a
    cmp #$F0                        ; 1:7C79 cp 0f0h                            Y가 F0h 이상이면 화면 위쪽 밖
    bcc r1_7C7B                     ; 1:7C7B ret nc                             화면 위쪽 밖이면 검사하지 않음
    rts
r1_7C7B:
    inc zL1                         ; 1:7C7C inc l
    inc zL1                         ; 1:7C7D inc l
    lda (zHL1)                      ; 1:7C7E ld d,(hl)                          D = 객체 X (+05h)
    sta zD1
    ldx zD1                         ; 1:7C7F push de                            IY = 객체 위치 (상위 X, 하위 Y)
    phx
    ldx zE1
    phx
    plx                             ; 1:7C80 pop iy
    stx zIY
    plx
    stx zIY+1
    ldx #<$004B                     ; 1:7C82 ld de,0004bh                       +05h + 4Bh = +50h: 첫 상자
    stx zE1
    stz zD1
    clc                             ; 1:7C85 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 1:7C86 ld a,(hl)
                                    ; 1:7C87 or a                               플래그 0 = 상자 없음
    bne r1_7C88                     ; 1:7C88 ret z                              상자가 없는 객체
    rts
r1_7C88:
    cmp #$80                        ; 1:7C89 rlca                               bit7을 carry로
    rol a
    bcc *+5                         ; 1:7C8A jp c,L_7CC1                        상자 1개만
    jmp z_L_7CC1_x
    asl a                           ; 1:7C8D rlca                               bit6을 carry로
    bcs z_L_7CBD_x                  ; 1:7C8E jp c,L_7CBD                        상자 5개를 각각
    ldx zH1                         ; 1:7C91 push hl
    phx
    ldx zL1
    phx
    jsr z_probes_vs_objB_box_x      ; 1:7C92 call probes_vs_objB_box            먼저 바깥 상자
                                    ; 1:7C95 exx                                C' = 이번 상자의 피격 플래그
    lda zC0                         ; 1:7C96 ld a,c
                                    ; 1:7C97 exx
                                    ; 1:7C98 or a                               0 = 아무 점도 안 맞음
    php                             ; 1:7C99 pop hl
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
    bne r1_7C9A                     ; 1:7C9A ret z                              바깥에서 벗어나면 안쪽은 볼 필요 없음
    rts
r1_7C9A:
    ldx zH1                         ; 1:7C9B push hl
    phx
    ldx zL1
    phx
    jsr z_objB_store_hit_flags_x    ; 1:7C9C call objB_store_hit_flags          바깥 상자에도 피격을 기록
    plx                             ; 1:7C9F pop hl
    stx zL1
    plx
    stx zH1
    ldx #<$0008                     ; 1:7CA0 ld de,00008h                       상자 간격 8바이트
    stx zE1
    stz zD1
    ldx #$04                        ; 1:7CA3 ld b,004h                          안쪽 상자 4개
    stx zB1

; 상자를 차례로 검사하는 반복.
; 버그로 보임: 맞은 상자가 있으면 objB_store_hit_flags가 HL을 상자+5로 바꾸는데 되돌리지 않는다. 그 뒤의 상자는 5바이트
; 어긋난 자리에서 읽힌다. 첫 상자(7C9Bh)는 push/pop으로 보호한다. ROM의 객체에서 여기로 오는 상자 자료는 찾지 못함.
z_L_7CA5_x:
    clc                             ; 1:7CA5 add hl,de                          다음 상자
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
z_L_7CA6_x:
    lda (zHL1)                      ; 1:7CA6 ld a,(hl)
                                    ; 1:7CA7 or a                               플래그 0이면 상자 목록의 끝
    bne r1_7CA8                     ; 1:7CA8 ret z
    rts
r1_7CA8:
    ldx zH1                         ; 1:7CA9 push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:7CAA push bc
    phx
    ldx zC1
    phx
    jsr z_probes_vs_objB_box_x      ; 1:7CAB call probes_vs_objB_box            C' = 이 상자의 피격 플래그
                                    ; 1:7CAE exx
    lda zC0                         ; 1:7CAF ld a,c
                                    ; 1:7CB0 exx
                                    ; 1:7CB1 or a                               맞은 점이 있는가
    php                             ; 1:7CB2 pop bc
    ply
    plx
    stx zC1
    plx
    stx zB1
    phy
    plp
    php                             ; 1:7CB3 pop hl
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
    beq r1_7CB4                     ; 1:7CB4 call nz,objB_store_hit_flags       HL이 상자+5로 바뀐 채 돌아옴
    jsr z_objB_store_hit_flags_x
r1_7CB4:
    ldx #<$0008                     ; 1:7CB7 ld de,00008h                       다음 상자까지 8바이트
    stx zE1
    stz zD1
    dec zB1                         ; 1:7CBA djnz L_7CA5                        남은 상자 반복
    bne z_L_7CA5_x
    rts                             ; 1:7CBC ret
z_L_7CBD_x:
    ldx #$05                        ; 1:7CBD ld b,005h                          바깥 상자 없이 5개 모두
    stx zB1
    bra z_L_7CA6_x                  ; 1:7CBF jr L_7CA6                          첫 상자부터 검사 (HL을 더하지 않음)

; 상자가 하나뿐인 객체 B(플래그 bit7).
z_L_7CC1_x:
    ldx zH1                         ; 1:7CC1 push hl
    phx
    ldx zL1
    phx
    jsr z_probes_vs_objB_box_x      ; 1:7CC2 call probes_vs_objB_box            C' = 피격 플래그
    plx                             ; 1:7CC5 pop hl
    stx zL1
    plx
    stx zH1
                                    ; 1:7CC6 exx
    lda zC0                         ; 1:7CC7 ld a,c
                                    ; 1:7CC8 exx
                                    ; 1:7CC9 or a
    bne r1_7CCA                     ; 1:7CCA ret z                              맞지 않았으면 기록하지 않음
    rts
r1_7CCA:
    bra z_objB_store_hit_flags_x    ; 1:7CCB jp objB_store_hit_flags            HL = 상자(+0)를 넘김

; ---- objB_store_hit_flags   원본 1:7D64  (원본 파일 3D64h)
; 모아 둔 피격 플래그 C'를 상자의 +5에 적는다. 입력: HL = 상자(+0). 출력: HL = 상자 + 5(되돌리지 않음).
; 객체 B의 갱신 루틴이 이 값을 읽고 지운다(objB_hit_damage_lookup).
z_objB_store_hit_flags_x:
    smb2 zL1                        ; 1:7D64 set 2,l                            상자 주소의 L은 8의 배수이므로 +4
    inc zL1                         ; 1:7D66 inc l                              +5 = 피격 플래그
                                    ; 1:7D67 cp 004h                            결과를 쓰지 않는 비교
                                    ; 1:7D69 exx
    lda zC0                         ; 1:7D6A ld a,c                             A = C' (피격 플래그)
                                    ; 1:7D6B exx
    sta (zHL1)                      ; 1:7D6C ld (hl),a                          상자 +5에 기록
    rts                             ; 1:7D6D ret

; ---- probes_vs_objB_box   원본 1:7CCE  (원본 파일 3CCEh)
; 객체 B의 상자 하나를 판정 점들과 비교한다.
; 입력: HL = 상자 레코드, IY = 객체 위치(상위 X, 하위 Y). 출력: C' = 피격 플래그를 합친 값. 파괴: AF, BC, DE, HL.
; 상자 +6(판정 대상): 0 = 플레이어와 탄, bit0만 = 플레이어만, bit1만 = 탄만, 둘 다 = 판정 없음.
z_probes_vs_objB_box_x:
                                    ; 1:7CCE exx
    stz zC0                         ; 1:7CCF ld c,000h                          C' = 0: 아직 맞은 점 없음
                                    ; 1:7CD1 exx
    ldx zIY+1                       ; 1:7CD2 push iy                            E = 객체 Y, D = 객체 X
    phx
    ldx zIY
    phx
    plx                             ; 1:7CD4 pop de
    stx zE1
    plx
    stx zD1
    inc zL1                         ; 1:7CD5 inc l
    lda (zHL1)                      ; 1:7CD6 ld a,(hl)                          상자 +1 = Y 오프셋
    clc                             ; 1:7CD7 add a,e
    adc zE1
    sta zE1                         ; 1:7CD8 ld e,a                             E = 상자 위쪽
    inc zL1                         ; 1:7CD9 inc l
    lda (zHL1)                      ; 1:7CDA ld a,(hl)                          상자 +2 = X 오프셋
    clc                             ; 1:7CDB add a,d
    adc zD1
    sta zD1                         ; 1:7CDC ld d,a                             D = 상자 왼쪽
    inc zL1                         ; 1:7CDD inc l
    lda (zHL1)                      ; 1:7CDE ld c,(hl)                          C = 높이
    sta zC1
    inc zL1                         ; 1:7CDF inc l
    lda (zHL1)                      ; 1:7CE0 ld b,(hl)                          B = 너비
    sta zB1
    inc zL1                         ; 1:7CE1 inc l
    inc zL1                         ; 1:7CE2 inc l
    lda (zHL1)                      ; 1:7CE3 ld a,(hl)                          상자 +6 = 판정 대상
    lsr a                           ; 1:7CE4 rrca                               bit0을 carry로
    bcc m1_7CE4
    ora #$80
m1_7CE4:
    bcs z_L_7D13_x                  ; 1:7CE5 jr c,L_7D13                        bit0 = 1: 탄은 보지 않음
    lsr a                           ; 1:7CE7 rrca                               bit1을 carry로
    bcs z_L_7D0E_x                  ; 1:7CE8 jr c,L_7D0E                        bit1 = 1: 탄만
    ldx #<$2BFF                     ; 1:7CEA ld hl,0eaffh                       inc l로 L이 00h이 되어 EA00h부터 시작
    stx zL1
    ldx #>$2BFF
    stx zH1
    jsr z_probe_vs_box_x            ; 1:7CED call probe_vs_box                  플레이어의 점 3개
    jsr z_probe_vs_box_x            ; 1:7CF0 call probe_vs_box
    jsr z_probe_vs_box_x            ; 1:7CF3 call probe_vs_box

; 플레이어 탄의 점 최대 6개를 검사한다. probe_vs_box는 목록 끝(FFh)에서 carry = 1로 돌아온다.
z_L_7CF6_x:
    jsr z_probe_vs_box_x            ; 1:7CF6 call probe_vs_box                  첫 번째 탄
    bcc r1_7CF9                     ; 1:7CF9 ret c                              목록 끝이면 마침
    rts
r1_7CF9:
    jsr z_probe_vs_box_x            ; 1:7CFA call probe_vs_box
    bcc r1_7CFD                     ; 1:7CFD ret c
    rts
r1_7CFD:
    jsr z_probe_vs_box_x            ; 1:7CFE call probe_vs_box                  세 번째 탄
    bcc r1_7D01                     ; 1:7D01 ret c
    rts
r1_7D01:
    jsr z_probe_vs_box_x            ; 1:7D02 call probe_vs_box                  네 번째 탄
    bcc r1_7D05                     ; 1:7D05 ret c
    rts
r1_7D05:
    jsr z_probe_vs_box_x            ; 1:7D06 call probe_vs_box                  다섯 번째 탄
    bcc r1_7D09                     ; 1:7D09 ret c
    rts
r1_7D09:
    jsr z_probe_vs_box_x            ; 1:7D0A call probe_vs_box                  여섯 번째 탄이 마지막
    rts                             ; 1:7D0D ret
z_L_7D0E_x:
    ldx #<$2B08                     ; 1:7D0E ld hl,0ea08h                       플레이어 점을 건너뛰고 EA09h부터
    stx zL1
    ldx #>$2B08
    stx zH1
    bra z_L_7CF6_x                  ; 1:7D11 jr L_7CF6                          탄 6개 검사로
z_L_7D13_x:
    lsr a                           ; 1:7D13 rrca                               bit1 검사 (bit0은 이미 1)
    bcc r1_7D14                     ; 1:7D14 ret c                              bit0과 bit1이 모두 1: 판정 없음
    rts
r1_7D14:
    ldx #<$2BFF                     ; 1:7D15 ld hl,0eaffh                       bit0만: 플레이어의 점 3개만
    stx zL1
    ldx #>$2BFF
    stx zH1
    jsr z_probe_vs_box_x            ; 1:7D18 call probe_vs_box
    jsr z_probe_vs_box_x            ; 1:7D1B call probe_vs_box
    bra z_probe_vs_box_x            ; 1:7D1E jp probe_vs_box

; ---- probe_vs_box   원본 1:7D21  (원본 파일 3D21h)
; 판정 점 하나가 상자 안에 있는지 검사한다.
; 입력: HL = 직전 점의 마지막 바이트(목록은 EA00h~EAFFh 안에서 돈다), E = 위, D = 왼쪽, C = 높이, B = 너비.
; 상자 안: 위 < Y <= 위 + 높이, 왼쪽 < X <= 왼쪽 + 너비(8비트로 감김). 출력: HL = 이 점의 마지막 바이트.
; C'에 더하는 플래그: 탄이면 무기의 피해 플래그, 플레이어면 04h(접촉).
; carry = 1은 목록 끝(FFh)이거나 플레이어 접촉이 인정된 때다. 탄이 맞으면 0이다. 파괴: A, D'E', H'L'.
z_probe_vs_box_x:
    inc zL1                         ; 1:7D21 inc l
    lda (zHL1)                      ; 1:7D22 ld a,(hl)                          맞음 표시 자리. FFh = 목록 끝
    asl a                           ; 1:7D23 rlca                               FFh면 bit7이 carry로 나옴
    bcc r1_7D24                     ; 1:7D24 ret c                              목록 끝이면 carry = 1
    sec
    rts
r1_7D24:
    inc zL1                         ; 1:7D25 inc l
    lda zE1                         ; 1:7D26 ld a,e
    sec                             ; 1:7D27 sub (hl)                           위 - 점 Y
    sbc (zHL1)
    clc                             ; 1:7D28 add a,c                            높이를 더해 넘치면 Y가 범위 안
    adc zC1
    inc zL1                         ; 1:7D29 inc l
    bcs r1_7D2A                     ; 1:7D2A ret nc                             Y가 상자 밖 (carry = 0)
    clc
    rts
r1_7D2A:
    lda zD1                         ; 1:7D2B ld a,d
    sec                             ; 1:7D2C sub (hl)                           왼쪽 - 점 X
    sbc (zHL1)
    clc                             ; 1:7D2D add a,b                            너비를 더해 넘치면 X가 범위 안
    adc zB1
    bcs r1_7D2E                     ; 1:7D2E ret nc                             X가 상자 밖 (carry = 0)
    clc
    rts
r1_7D2E:
    dec zL1                         ; 1:7D2F dec l                              HL을 맞음 표시로 되돌림
    dec zL1                         ; 1:7D30 dec l
    lda #$01                        ; 1:7D31 ld (hl),001h                       점의 맞음 표시 = 1
    sta (zHL1)
    inc zL1                         ; 1:7D33 inc l
    inc zL1                         ; 1:7D34 inc l
    lda zL1                         ; 1:7D35 ld a,l                             점의 X 자리 주소로 종류를 구분
    cmp #$0A                        ; 1:7D36 cp 00ah                            02h, 05h, 08h = 플레이어, 0Bh 이상 = 탄
    bcc z_L_7D4A_x                  ; 1:7D38 jr c,L_7D4A                        플레이어의 점이면 접촉 처리로
                                    ; 1:7D3A exx
    lda g_weapon                    ; 1:7D3B ld a,(g_weapon)                    탄: 장비한 무기가 피해를 정함
    sta zE0                         ; 1:7D3E ld e,a
    stz zD0                         ; 1:7D3F ld d,000h
    ldx #<(d_tbl_weapon_damage_flag) ; 1:7D41 ld hl,tbl_weapon_damage_flag       무기별 피해 플래그 표
    stx zL0
    ldx #>(d_tbl_weapon_damage_flag)
    stx zH0
    clc                             ; 1:7D44 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:7D45 ld a,(hl)
    ora zC0                         ; 1:7D46 or c
    sta zC0                         ; 1:7D47 ld c,a                             C'에 피해 플래그를 합침 (carry = 0)
                                    ; 1:7D48 exx
    clc                             ; 1:7D49 ret
    rts

; 플레이어의 점이 상자에 들어왔을 때. 점프 중이거나 무적이면 접촉으로 치지 않는다(맞음 표시는 이미 1).
z_L_7D4A_x:
    lda g_player_height             ; 1:7D4A ld a,(g_player_height)
    cmp #$02                        ; 1:7D4D cp 002h                            높이 2 이상으로 떠 있으면 부딪히지 않음
    bcc r1_7D4F                     ; 1:7D4F ret nc                             접촉 아님 (carry = 0)
    clc
    rts
r1_7D4F:
    lda g_invincible_timer          ; 1:7D50 ld a,(g_invincible_timer)
                                    ; 1:7D53 or a                               아이템 03h의 무적 중
    beq r1_7D54                     ; 1:7D54 ret nz                             접촉 아님 (carry = 0)
    clc
    rts
r1_7D54:
                                    ; 1:7D55 exx
    lda #$04                        ; 1:7D56 ld a,004h                          bit2 = 플레이어 접촉
    ora zC0                         ; 1:7D58 or c
    sta zC0                         ; 1:7D59 ld c,a                             C'에 접촉 플래그를 합침
                                    ; 1:7D5A exx
                                    ; 1:7D5B scf                                carry = 1: 접촉 인정
    sec                             ; 1:7D5C ret
    rts

; ---- probe_vs_box   원본 1:7D21  (원본 파일 3D21h)
; 판정 점 하나가 상자 안에 있는지 검사한다.
; 입력: HL = 직전 점의 마지막 바이트(목록은 EA00h~EAFFh 안에서 돈다), E = 위, D = 왼쪽, C = 높이, B = 너비.
; 상자 안: 위 < Y <= 위 + 높이, 왼쪽 < X <= 왼쪽 + 너비(8비트로 감김). 출력: HL = 이 점의 마지막 바이트.
; C'에 더하는 플래그: 탄이면 무기의 피해 플래그, 플레이어면 04h(접촉).
; carry = 1은 목록 끝(FFh)이거나 플레이어 접촉이 인정된 때다. 탄이 맞으면 0이다. 파괴: A, D'E', H'L'.
z_probe_vs_box:
    inc zL0                         ; 1:7D21 inc l
    lda (zHL0)                      ; 1:7D22 ld a,(hl)                          맞음 표시 자리. FFh = 목록 끝
    asl a                           ; 1:7D23 rlca                               FFh면 bit7이 carry로 나옴
    bcc r1_7D24_2                   ; 1:7D24 ret c                              목록 끝이면 carry = 1
    sec
    rts
r1_7D24_2:
    inc zL0                         ; 1:7D25 inc l
    lda zE0                         ; 1:7D26 ld a,e
    sec                             ; 1:7D27 sub (hl)                           위 - 점 Y
    sbc (zHL0)
    clc                             ; 1:7D28 add a,c                            높이를 더해 넘치면 Y가 범위 안
    adc zC0
    inc zL0                         ; 1:7D29 inc l
    bcs r1_7D2A_2                   ; 1:7D2A ret nc                             Y가 상자 밖 (carry = 0)
    clc
    rts
r1_7D2A_2:
    lda zD0                         ; 1:7D2B ld a,d
    sec                             ; 1:7D2C sub (hl)                           왼쪽 - 점 X
    sbc (zHL0)
    clc                             ; 1:7D2D add a,b                            너비를 더해 넘치면 X가 범위 안
    adc zB0
    bcs r1_7D2E_2                   ; 1:7D2E ret nc                             X가 상자 밖 (carry = 0)
    clc
    rts
r1_7D2E_2:
    dec zL0                         ; 1:7D2F dec l                              HL을 맞음 표시로 되돌림
    dec zL0                         ; 1:7D30 dec l
    lda #$01                        ; 1:7D31 ld (hl),001h                       점의 맞음 표시 = 1
    sta (zHL0)
    inc zL0                         ; 1:7D33 inc l
    inc zL0                         ; 1:7D34 inc l
    lda zL0                         ; 1:7D35 ld a,l                             점의 X 자리 주소로 종류를 구분
    cmp #$0A                        ; 1:7D36 cp 00ah                            02h, 05h, 08h = 플레이어, 0Bh 이상 = 탄
    bcc z_L_7D4A                    ; 1:7D38 jr c,L_7D4A                        플레이어의 점이면 접촉 처리로
                                    ; 1:7D3A exx
    lda g_weapon                    ; 1:7D3B ld a,(g_weapon)                    탄: 장비한 무기가 피해를 정함
    sta zE1                         ; 1:7D3E ld e,a
    stz zD1                         ; 1:7D3F ld d,000h
    ldx #<(d_tbl_weapon_damage_flag) ; 1:7D41 ld hl,tbl_weapon_damage_flag       무기별 피해 플래그 표
    stx zL1
    ldx #>(d_tbl_weapon_damage_flag)
    stx zH1
    clc                             ; 1:7D44 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 1:7D45 ld a,(hl)
    ora zC1                         ; 1:7D46 or c
    sta zC1                         ; 1:7D47 ld c,a                             C'에 피해 플래그를 합침 (carry = 0)
                                    ; 1:7D48 exx
    clc                             ; 1:7D49 ret
    rts

; 플레이어의 점이 상자에 들어왔을 때. 점프 중이거나 무적이면 접촉으로 치지 않는다(맞음 표시는 이미 1).
z_L_7D4A:
    lda g_player_height             ; 1:7D4A ld a,(g_player_height)
    cmp #$02                        ; 1:7D4D cp 002h                            높이 2 이상으로 떠 있으면 부딪히지 않음
    bcc r1_7D4F_2                   ; 1:7D4F ret nc                             접촉 아님 (carry = 0)
    clc
    rts
r1_7D4F_2:
    lda g_invincible_timer          ; 1:7D50 ld a,(g_invincible_timer)
                                    ; 1:7D53 or a                               아이템 03h의 무적 중
    beq r1_7D54_2                   ; 1:7D54 ret nz                             접촉 아님 (carry = 0)
    clc
    rts
r1_7D54_2:
                                    ; 1:7D55 exx
    lda #$04                        ; 1:7D56 ld a,004h                          bit2 = 플레이어 접촉
    ora zC1                         ; 1:7D58 or c
    sta zC1                         ; 1:7D59 ld c,a                             C'에 접촉 플래그를 합침
                                    ; 1:7D5A exx
                                    ; 1:7D5B scf                                carry = 1: 접촉 인정
    sec                             ; 1:7D5C ret
    rts

; ---- player_hit_allowance_dec   원본 1:7D5D  (원본 파일 3D5Dh)
; 남은 피격 횟수(g_player_hp)를 1 줄인다. exx로 HL을 보존한다. objA_vs_probes가 접촉한 점마다 부른다.
; 음수가 되면 player_timers_and_death_check(뱅크 2 8967h)가 사망 상태로 바꾼다.
z_player_hit_allowance_dec:
                                    ; 1:7D5D exx
    ldx #<g_player_hp               ; 1:7D5E ld hl,g_player_hp
    stx zL1
    ldx #>g_player_hp
    stx zH1
    lda (zHL1)                      ; 1:7D61 dec (hl)                           접촉한 점 하나마다 1
    dec a
    sta (zHL1)
                                    ; 1:7D62 exx
    rts                             ; 1:7D63 ret

; z_player_hit_allowance_dec_x = 원본 1:7D5D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_hit_allowance_dec_x:
                                    ; 1:7D5D exx
    ldx #<g_player_hp               ; 1:7D5E ld hl,g_player_hp
    stx zL0
    ldx #>g_player_hp
    stx zH0
    lda (zHL0)                      ; 1:7D61 dec (hl)                           접촉한 점 하나마다 1
    dec a
    sta (zHL0)
                                    ; 1:7D62 exx
    rts                             ; 1:7D63 ret

; ---- player_shots_mark_hit   원본 1:7D75  (원본 파일 3D75h)
; 무언가에 맞은 플레이어 탄을 없앨 탄으로 표시한다. collision_all의 마지막 단계다.
; probe_add_shots와 같은 순서로 배열과 목록을 함께 따라간다.
z_player_shots_mark_hit:
    ldx #<$2B09                     ; 1:7D75 ld hl,0ea09h                       HL' = 첫 탄의 맞음 표시
    stx zL0
    ldx #>$2B09
    stx zH0
                                    ; 1:7D78 exx
    ldx #<g_player_shots            ; 1:7D79 ld hl,g_player_shots
    stx zL1
    ldx #>g_player_shots
    stx zH1
    ldx #$06                        ; 1:7D7C ld b,006h                          탄 6칸
    stx zB1
z_L_7D7E_x:
    lda (zHL1)                      ; 1:7D7E ld a,(hl)
                                    ; 1:7D7F or a                               빈 칸은 목록에도 없음
    beq z_L_7D8D_x                  ; 1:7D80 jr z,L_7D8D                        빈 칸은 목록도 넘기지 않음
                                    ; 1:7D82 exx
    lda (zHL0)                      ; 1:7D83 ld a,(hl)                          A = 맞음 표시
    inc zL0                         ; 1:7D84 inc l                              다음 점으로 (3바이트)
    inc zL0                         ; 1:7D85 inc l
    inc zL0                         ; 1:7D86 inc l
    dec a                           ; 1:7D87 dec a                              표시가 1이면 Z
                                    ; 1:7D88 exx
    bne z_L_7D8D_x                  ; 1:7D89 jr nz,L_7D8D                       맞지 않은 탄은 그대로
    lda #$FF                        ; 1:7D8B ld (hl),0ffh                       종류 FFh = 제거할 탄
    sta (zHL1)
z_L_7D8D_x:
    ldx #<$0020                     ; 1:7D8D ld de,00020h                       다음 탄 칸
    stx zE1
    stz zD1
    clc                             ; 1:7D90 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 1:7D91 djnz L_7D7E
    bne z_L_7D7E_x
    rts                             ; 1:7D93 ret

; z_player_shots_mark_hit_x = 원본 1:7D75 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shots_mark_hit_x:
    ldx #<$2B09                     ; 1:7D75 ld hl,0ea09h                       HL' = 첫 탄의 맞음 표시
    stx zL1
    ldx #>$2B09
    stx zH1
                                    ; 1:7D78 exx
    ldx #<g_player_shots            ; 1:7D79 ld hl,g_player_shots
    stx zL0
    ldx #>g_player_shots
    stx zH0
    ldx #$06                        ; 1:7D7C ld b,006h                          탄 6칸
    stx zB0
z_L_7D7E:
    lda (zHL0)                      ; 1:7D7E ld a,(hl)
                                    ; 1:7D7F or a                               빈 칸은 목록에도 없음
    beq z_L_7D8D                    ; 1:7D80 jr z,L_7D8D                        빈 칸은 목록도 넘기지 않음
                                    ; 1:7D82 exx
    lda (zHL1)                      ; 1:7D83 ld a,(hl)                          A = 맞음 표시
    inc zL1                         ; 1:7D84 inc l                              다음 점으로 (3바이트)
    inc zL1                         ; 1:7D85 inc l
    inc zL1                         ; 1:7D86 inc l
    dec a                           ; 1:7D87 dec a                              표시가 1이면 Z
                                    ; 1:7D88 exx
    bne z_L_7D8D                    ; 1:7D89 jr nz,L_7D8D                       맞지 않은 탄은 그대로
    lda #$FF                        ; 1:7D8B ld (hl),0ffh                       종류 FFh = 제거할 탄
    sta (zHL0)
z_L_7D8D:
    ldx #<$0020                     ; 1:7D8D ld de,00020h                       다음 탄 칸
    stx zE0
    stz zD0
    clc                             ; 1:7D90 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:7D91 djnz L_7D7E
    bne z_L_7D7E
    rts                             ; 1:7D93 ret

; ---- collide_enemyA   원본 1:7D94  (원본 파일 3D94h)
; 객체 A 10칸을 판정 점들과 비교하고 맞은 객체에 피격을 적용한다. collision_all에서 부른다.
; exx를 한 번만 하고 pop하므로 검사할 때마다 레지스터 묶음이 바뀐다. HL, BC, DE를 모두 새로 채우므로 문제는 없다.
z_collide_enemyA_x:
    ldx #<g_enemyA                  ; 1:7D94 ld hl,g_enemyA
    stx zL1
    ldx #>g_enemyA
    stx zH1
    ldx #$0A                        ; 1:7D97 ld b,00ah                          객체 A 10칸
    stx zB1
z_L_7D99_x:
    lda (zHL1)                      ; 1:7D99 ld a,(hl)
                                    ; 1:7D9A or a                               타입 0 = 빈 칸
    beq z_L_7DAA_x                  ; 1:7D9B jr z,L_7DAA                        빈 칸은 건너뜀
    ldx zH1                         ; 1:7D9D push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:7D9E push bc
    phx
    ldx zC1
    phx
    jsr z_objA_vs_probes_x          ; 1:7D9F call objA_vs_probes                IX = 객체, C' = 피격 플래그
                                    ; 1:7DA2 exx                                C = 피격 플래그가 되도록 묶음을 바꿈
    lda zC0                         ; 1:7DA3 ld a,c
                                    ; 1:7DA4 or a
    beq r1_7DA5                     ; 1:7DA5 call nz,objA_apply_hit_flags       하나라도 맞았으면 적용
    jsr z_objA_apply_hit_flags
r1_7DA5:
    plx                             ; 1:7DA8 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 1:7DA9 pop hl
    stx zL0
    plx
    stx zH0
z_L_7DAA:
    ldx #<$0080                     ; 1:7DAA ld de,00080h                       칸 크기 80h
    stx zE0
    stz zD0
    clc                             ; 1:7DAD add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:7DAE djnz L_7D99                        10칸 반복
    bne z_L_7D99
    rmb0 zXP                        ; 1:7DB0 ret
    rts
z_L_7D99:
    lda (zHL0)                      ; 1:7D99 ld a,(hl)
                                    ; 1:7D9A or a                               타입 0 = 빈 칸
    beq z_L_7DAA                    ; 1:7D9B jr z,L_7DAA                        빈 칸은 건너뜀
    ldx zH0                         ; 1:7D9D push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:7D9E push bc
    phx
    ldx zC0
    phx
    jsr z_objA_vs_probes            ; 1:7D9F call objA_vs_probes                IX = 객체, C' = 피격 플래그
                                    ; 1:7DA2 exx                                C = 피격 플래그가 되도록 묶음을 바꿈
    lda zC1                         ; 1:7DA3 ld a,c
                                    ; 1:7DA4 or a
    beq r1_7DA5_2                   ; 1:7DA5 call nz,objA_apply_hit_flags       하나라도 맞았으면 적용
    jsr z_objA_apply_hit_flags_x
r1_7DA5_2:
    plx                             ; 1:7DA8 pop bc
    stx zC1
    plx
    stx zB1
    plx                             ; 1:7DA9 pop hl
    stx zL1
    plx
    stx zH1

; z_L_7DAA_x = 원본 1:7DAA (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7DAA_x:
    ldx #<$0080                     ; 1:7DAA ld de,00080h                       칸 크기 80h
    stx zE1
    stz zD1
    clc                             ; 1:7DAD add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 1:7DAE djnz L_7D99                        10칸 반복
    bne z_L_7D99_x
    smb0 zXP                        ; 1:7DB0 ret
    rts

; ---- objA_vs_probes   원본 1:7DB1  (원본 파일 3DB1h)
; 객체 A의 판정 상자(+70h)를 판정 점들과 비교한다. 입력: HL = 객체(+0). 출력: IX = 객체, C' = 피격 플래그.
; 상자: +70h dY, +71h dX, +72h 높이, +73h 너비, +74h 대상(1 탄만, 2 플레이어만, 3 없음, 그 밖(보통 0) 둘 다).
; 플레이어 접촉은 점마다 g_player_hp를 1 줄인다. 점 3개가 모두 닿으면 한 번에 3이 준다.
z_objA_vs_probes:
                                    ; 1:7DB1 exx
    stz zC1                         ; 1:7DB2 ld c,000h                          C' = 0: 아직 맞은 점 없음
                                    ; 1:7DB4 exx
    ldx zH0                         ; 1:7DB5 push hl                            IX = 객체
    phx
    ldx zL0
    phx
    plx                             ; 1:7DB6 pop ix
    stx zIX
    plx
    stx zIX+1
    inc zL0                         ; 1:7DB8 inc l
    inc zL0                         ; 1:7DB9 inc l
    inc zL0                         ; 1:7DBA inc l
    lda (zHL0)                      ; 1:7DBB ld e,(hl)                          E = 객체 Y (+03h)
    sta zE0
    inc zL0                         ; 1:7DBC inc l
    inc zL0                         ; 1:7DBD inc l
    lda (zHL0)                      ; 1:7DBE ld d,(hl)                          D = 객체 X (+05h)
    sta zD0
    lda zL0                         ; 1:7DBF ld a,l
    clc                             ; 1:7DC0 add a,06bh                         +05h + 6Bh = +70h: 판정 상자
    adc #$6B
    sta zL0                         ; 1:7DC2 ld l,a
    lda (zHL0)                      ; 1:7DC3 ld a,(hl)
    clc                             ; 1:7DC4 add a,e                            Y 오프셋을 더해 상자 위쪽
    adc zE0
    sta zE0                         ; 1:7DC5 ld e,a
    inc zL0                         ; 1:7DC6 inc l
    lda (zHL0)                      ; 1:7DC7 ld a,(hl)
    clc                             ; 1:7DC8 add a,d                            X 오프셋을 더해 상자 왼쪽
    adc zD0
    sta zD0                         ; 1:7DC9 ld d,a
    inc zL0                         ; 1:7DCA inc l
    lda (zHL0)                      ; 1:7DCB ld c,(hl)                          C = 높이
    sta zC0
    inc zL0                         ; 1:7DCC inc l
    lda (zHL0)                      ; 1:7DCD ld b,(hl)                          B = 너비
    sta zB0
    inc zL0                         ; 1:7DCE inc l
    lda (zHL0)                      ; 1:7DCF ld a,(hl)                          +74h = 판정 대상
    dec a                           ; 1:7DD0 dec a
    beq z_L_7E05                    ; 1:7DD1 jr z,L_7E05                        1: 탄만
    dec a                           ; 1:7DD3 dec a
    beq z_L_7E0A                    ; 1:7DD4 jr z,L_7E0A                        2: 플레이어만
    dec a                           ; 1:7DD6 dec a
    bne r1_7DD7                     ; 1:7DD7 ret z                              3: 판정 없음
    rts
r1_7DD7:
    ldx #<$2BFF                     ; 1:7DD8 ld hl,0eaffh                       그 밖: 플레이어 점부터 모두
    stx zL0
    ldx #>$2BFF
    stx zH0
    jsr z_probe_vs_box              ; 1:7DDB call probe_vs_box                  플레이어의 점 1
    bcc r1_7DDE                     ; 1:7DDE call c,player_hit_allowance_dec    carry = 접촉 인정
    jsr z_player_hit_allowance_dec
r1_7DDE:
    jsr z_probe_vs_box              ; 1:7DE1 call probe_vs_box                  플레이어의 점 2
    bcc r1_7DE4                     ; 1:7DE4 call c,player_hit_allowance_dec    점마다 따로 감소
    jsr z_player_hit_allowance_dec
r1_7DE4:
    jsr z_probe_vs_box              ; 1:7DE7 call probe_vs_box                  플레이어의 점 3
    bcc r1_7DEA                     ; 1:7DEA call c,player_hit_allowance_dec    점마다 따로 감소
    jsr z_player_hit_allowance_dec
r1_7DEA:

; 플레이어 탄의 점 최대 6개를 검사한다. 목록 끝(FFh)에서 carry = 1로 마친다.
z_L_7DED:
    jsr z_probe_vs_box              ; 1:7DED call probe_vs_box                  첫 번째 탄
    bcc r1_7DF0                     ; 1:7DF0 ret c                              목록 끝
    rts
r1_7DF0:
    jsr z_probe_vs_box              ; 1:7DF1 call probe_vs_box
    bcc r1_7DF4                     ; 1:7DF4 ret c
    rts
r1_7DF4:
    jsr z_probe_vs_box              ; 1:7DF5 call probe_vs_box                  세 번째 탄
    bcc r1_7DF8                     ; 1:7DF8 ret c
    rts
r1_7DF8:
    jsr z_probe_vs_box              ; 1:7DF9 call probe_vs_box                  네 번째 탄
    bcc r1_7DFC                     ; 1:7DFC ret c
    rts
r1_7DFC:
    jsr z_probe_vs_box              ; 1:7DFD call probe_vs_box                  다섯 번째 탄
    bcc r1_7E00                     ; 1:7E00 ret c
    rts
r1_7E00:
    jsr z_probe_vs_box              ; 1:7E01 call probe_vs_box                  여섯 번째 탄이 마지막
    rts                             ; 1:7E04 ret
z_L_7E05:
    ldx #<$2B08                     ; 1:7E05 ld hl,0ea08h                       플레이어 점을 건너뛰고 EA09h부터
    stx zL0
    ldx #>$2B08
    stx zH0
    bra z_L_7DED                    ; 1:7E08 jr L_7DED                          탄 6개 검사로
z_L_7E0A:
    ldx #<$2BFF                     ; 1:7E0A ld hl,0eaffh                       플레이어의 점 3개만 검사
    stx zL0
    ldx #>$2BFF
    stx zH0
    jsr z_probe_vs_box              ; 1:7E0D call probe_vs_box
    bcc r1_7E10                     ; 1:7E10 call c,player_hit_allowance_dec    접촉이면 피격 횟수 감소
    jsr z_player_hit_allowance_dec
r1_7E10:
    jsr z_probe_vs_box              ; 1:7E13 call probe_vs_box
    bcc r1_7E16                     ; 1:7E16 call c,player_hit_allowance_dec    점마다 따로 감소
    jsr z_player_hit_allowance_dec
r1_7E16:
    jsr z_probe_vs_box              ; 1:7E19 call probe_vs_box
    bcc r1_7E1C                     ; 1:7E1C call c,player_hit_allowance_dec
    jsr z_player_hit_allowance_dec
r1_7E1C:
    rts                             ; 1:7E1F ret

; z_objA_vs_probes_x = 원본 1:7DB1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_vs_probes_x:
                                    ; 1:7DB1 exx
    stz zC0                         ; 1:7DB2 ld c,000h                          C' = 0: 아직 맞은 점 없음
                                    ; 1:7DB4 exx
    ldx zH1                         ; 1:7DB5 push hl                            IX = 객체
    phx
    ldx zL1
    phx
    plx                             ; 1:7DB6 pop ix
    stx zIX
    plx
    stx zIX+1
    inc zL1                         ; 1:7DB8 inc l
    inc zL1                         ; 1:7DB9 inc l
    inc zL1                         ; 1:7DBA inc l
    lda (zHL1)                      ; 1:7DBB ld e,(hl)                          E = 객체 Y (+03h)
    sta zE1
    inc zL1                         ; 1:7DBC inc l
    inc zL1                         ; 1:7DBD inc l
    lda (zHL1)                      ; 1:7DBE ld d,(hl)                          D = 객체 X (+05h)
    sta zD1
    lda zL1                         ; 1:7DBF ld a,l
    clc                             ; 1:7DC0 add a,06bh                         +05h + 6Bh = +70h: 판정 상자
    adc #$6B
    sta zL1                         ; 1:7DC2 ld l,a
    lda (zHL1)                      ; 1:7DC3 ld a,(hl)
    clc                             ; 1:7DC4 add a,e                            Y 오프셋을 더해 상자 위쪽
    adc zE1
    sta zE1                         ; 1:7DC5 ld e,a
    inc zL1                         ; 1:7DC6 inc l
    lda (zHL1)                      ; 1:7DC7 ld a,(hl)
    clc                             ; 1:7DC8 add a,d                            X 오프셋을 더해 상자 왼쪽
    adc zD1
    sta zD1                         ; 1:7DC9 ld d,a
    inc zL1                         ; 1:7DCA inc l
    lda (zHL1)                      ; 1:7DCB ld c,(hl)                          C = 높이
    sta zC1
    inc zL1                         ; 1:7DCC inc l
    lda (zHL1)                      ; 1:7DCD ld b,(hl)                          B = 너비
    sta zB1
    inc zL1                         ; 1:7DCE inc l
    lda (zHL1)                      ; 1:7DCF ld a,(hl)                          +74h = 판정 대상
    dec a                           ; 1:7DD0 dec a
    beq z_L_7E05_x                  ; 1:7DD1 jr z,L_7E05                        1: 탄만
    dec a                           ; 1:7DD3 dec a
    beq z_L_7E0A_x                  ; 1:7DD4 jr z,L_7E0A                        2: 플레이어만
    dec a                           ; 1:7DD6 dec a
    bne r1_7DD7_2                   ; 1:7DD7 ret z                              3: 판정 없음
    rts
r1_7DD7_2:
    ldx #<$2BFF                     ; 1:7DD8 ld hl,0eaffh                       그 밖: 플레이어 점부터 모두
    stx zL1
    ldx #>$2BFF
    stx zH1
    jsr z_probe_vs_box_x            ; 1:7DDB call probe_vs_box                  플레이어의 점 1
    bcc r1_7DDE_2                   ; 1:7DDE call c,player_hit_allowance_dec    carry = 접촉 인정
    jsr z_player_hit_allowance_dec_x
r1_7DDE_2:
    jsr z_probe_vs_box_x            ; 1:7DE1 call probe_vs_box                  플레이어의 점 2
    bcc r1_7DE4_2                   ; 1:7DE4 call c,player_hit_allowance_dec    점마다 따로 감소
    jsr z_player_hit_allowance_dec_x
r1_7DE4_2:
    jsr z_probe_vs_box_x            ; 1:7DE7 call probe_vs_box                  플레이어의 점 3
    bcc r1_7DEA_2                   ; 1:7DEA call c,player_hit_allowance_dec    점마다 따로 감소
    jsr z_player_hit_allowance_dec_x
r1_7DEA_2:

; z_L_7DED_x = 원본 1:7DED (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7DED_x:
    jsr z_probe_vs_box_x            ; 1:7DED call probe_vs_box                  첫 번째 탄
    bcc r1_7DF0_2                   ; 1:7DF0 ret c                              목록 끝
    rts
r1_7DF0_2:
    jsr z_probe_vs_box_x            ; 1:7DF1 call probe_vs_box
    bcc r1_7DF4_2                   ; 1:7DF4 ret c
    rts
r1_7DF4_2:
    jsr z_probe_vs_box_x            ; 1:7DF5 call probe_vs_box                  세 번째 탄
    bcc r1_7DF8_2                   ; 1:7DF8 ret c
    rts
r1_7DF8_2:
    jsr z_probe_vs_box_x            ; 1:7DF9 call probe_vs_box                  네 번째 탄
    bcc r1_7DFC_2                   ; 1:7DFC ret c
    rts
r1_7DFC_2:
    jsr z_probe_vs_box_x            ; 1:7DFD call probe_vs_box                  다섯 번째 탄
    bcc r1_7E00_2                   ; 1:7E00 ret c
    rts
r1_7E00_2:
    jsr z_probe_vs_box_x            ; 1:7E01 call probe_vs_box                  여섯 번째 탄이 마지막
    rts                             ; 1:7E04 ret

; z_L_7E05_x = 원본 1:7E05 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7E05_x:
    ldx #<$2B08                     ; 1:7E05 ld hl,0ea08h                       플레이어 점을 건너뛰고 EA09h부터
    stx zL1
    ldx #>$2B08
    stx zH1
    bra z_L_7DED_x                  ; 1:7E08 jr L_7DED                          탄 6개 검사로

; z_L_7E0A_x = 원본 1:7E0A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7E0A_x:
    ldx #<$2BFF                     ; 1:7E0A ld hl,0eaffh                       플레이어의 점 3개만 검사
    stx zL1
    ldx #>$2BFF
    stx zH1
    jsr z_probe_vs_box_x            ; 1:7E0D call probe_vs_box
    bcc r1_7E10_2                   ; 1:7E10 call c,player_hit_allowance_dec    접촉이면 피격 횟수 감소
    jsr z_player_hit_allowance_dec_x
r1_7E10_2:
    jsr z_probe_vs_box_x            ; 1:7E13 call probe_vs_box
    bcc r1_7E16_2                   ; 1:7E16 call c,player_hit_allowance_dec    점마다 따로 감소
    jsr z_player_hit_allowance_dec_x
r1_7E16_2:
    jsr z_probe_vs_box_x            ; 1:7E19 call probe_vs_box
    bcc r1_7E1C_2                   ; 1:7E1C call c,player_hit_allowance_dec
    jsr z_player_hit_allowance_dec_x
r1_7E1C_2:
    rts                             ; 1:7E1F ret

; ---- objA_apply_hit_flags   원본 1:7E20  (원본 파일 3E20h)
; 객체 A에 피격을 적용한다. 입력: IX = 객체, C = 피격 플래그(bit0, 1, 3 탄의 피해, bit2 플레이어 접촉).
; 보통 객체: +13h에 플래그를 적어 두면 다음 갱신 때 obj_apply_damage가 HP(+12h)에서 뺀다.
; 몸통 공격(g_ram_timer) 중의 접촉은 HP를 1, 피해를 2로 만들어 반드시 쓰러뜨린다.
; 뱀형 적(0Ah 머리, 0Bh 몸통)은 snake_redirect_hit이 꼬리 쪽 마디부터 없앤다.
z_objA_apply_hit_flags:
    lda (zIX)                       ; 1:7E20 ld a,(ix+000h)                     +00h = 객체 타입
    sta g_unused_hit_obj_type       ; 1:7E23 ld (g_unused_hit_obj_type),a       방금 맞은 타입 (읽는 코드를 찾지 못함)
    cmp #$0A                        ; 1:7E26 cp 00ah                            0Ah = 뱀형 적의 머리
    beq z_L_7E47                    ; 1:7E28 jp z,L_7E47
    cmp #$0B                        ; 1:7E2B cp 00bh                            0Bh = 뱀형 적의 몸통
    beq z_L_7E59                    ; 1:7E2D jp z,L_7E59
    lda g_ram_timer                 ; 1:7E30 ld a,(g_ram_timer)                 몸통 공격 중인가
                                    ; 1:7E33 or a
    beq z_L_7E3A                    ; 1:7E34 jr z,L_7E3A                        아니면 피격 플래그만 적음
    tst #$04,zC0                    ; 1:7E36 bit 2,c                            플레이어가 부딪쳤는가
    bne z_L_7E3E                    ; 1:7E38 jr nz,L_7E3E                       몸통 공격 중의 접촉이면 처치
z_L_7E3A:
    ldy #$13                        ; 1:7E3A ld (ix+013h),c                     +13h = 피격 플래그. 접촉(bit2)만으로는 HP가 줄지 않음
    lda zC0
    sta (zIX),y
    rts                             ; 1:7E3D ret
z_L_7E3E:
    ldy #$12                        ; 1:7E3E ld (ix+012h),001h                  +12h = HP를 1로
    lda #$01
    sta (zIX),y
    ldy #$13                        ; 1:7E42 ld (ix+013h),002h                  +13h = 피해 2: HP가 음수가 되어 처치됨
    lda #$02
    sta (zIX),y
    rts                             ; 1:7E46 ret

; 뱀의 머리(타입 0Ah): 탄에 맞거나 몸통 공격으로 부딪치면 마디 하나를 없앤다. 보통 접촉은 무시한다.
z_L_7E47:
    lda g_ram_timer                 ; 1:7E47 ld a,(g_ram_timer)                 몸통 공격 타이머
                                    ; 1:7E4A or a
    beq z_L_7E52                    ; 1:7E4B jr z,L_7E52                        몸통 공격이 아니면 탄 피격만 봄
    tst #$04,zC0                    ; 1:7E4D bit 2,c                            플레이어 접촉
    bne z_snake_redirect_hit_keep_ix ; 1:7E4F jp nz,snake_redirect_hit_keep_ix   +17h가 가리키는 마지막 마디로 피격을 넘김
z_L_7E52:
    lda zC0                         ; 1:7E52 ld a,c
    and #$0B                        ; 1:7E53 and 00bh                           탄의 피해 비트만 (접촉 04h 제외)
    bne r1_7E55                     ; 1:7E55 ret z                              접촉뿐이면 무시
    rts
r1_7E55:
    bra z_snake_redirect_hit_keep_ix ; 1:7E56 jp snake_redirect_hit_keep_ix      탄에 맞은 머리도 마지막 마디로 피격을 넘김

; 뱀의 몸통(타입 0Bh): 몸통 공격 중일 때만 반응하며, 머리를 통해 마지막 마디를 없앤다. 탄은 피해를 주지 못한다.
; 이때 플래그가 접촉인지 탄인지는 따지지 않는다.
z_L_7E59:
    lda g_ram_timer                 ; 1:7E59 ld a,(g_ram_timer)                 몸통 공격 타이머
                                    ; 1:7E5C or a
    bne r1_7E5D                     ; 1:7E5D ret z                              몸통 공격이 아니면 무시
    rts
r1_7E5D:
    ldx zIX+1                       ; 1:7E5E push ix
    phx
    ldx zIX
    phx
    ldy #$1A                        ; 1:7E60 ld l,(ix+01ah)                     +1Ah/+1Bh = 머리 객체의 주소
    lda (zIX),y
    sta zL0
    ldy #$1B                        ; 1:7E63 ld h,(ix+01bh)
    lda (zIX),y
    sta zH0
    ldx zH0                         ; 1:7E66 push hl                            IX = 머리
    phx
    ldx zL0
    phx
    plx                             ; 1:7E67 pop ix
    stx zIX
    plx
    stx zIX+1
    jsr z_snake_redirect_hit_keep_ix ; 1:7E69 call snake_redirect_hit_keep_ix    머리의 +17h가 가리키는 마디를 처치
    plx                             ; 1:7E6C pop ix
    plx
    rts                             ; 1:7E6E ret

; ---- snake_redirect_hit_keep_ix   원본 2:9F9F  (원본 파일 5F9Fh)
; IX를 보존하고 snake_redirect_hit을 부른다. 입력: IX = 뱀 머리(타입 0Ah). 파괴: AF, BC, DE, HL, IY
; 호출: 뱅크 1 objA_apply_hit_flags(7E4Fh, 7E56h, 7E69h). 몸통을 맞힌 경우에는 호출자가 머리로 바꿔 부른다.
z_snake_redirect_hit_keep_ix:
    ldx zIX+1                       ; 2:9F9F push ix
    phx
    ldx zIX
    phx
    jsr z_snake_redirect_hit        ; 2:9FA1 call snake_redirect_hit            피격을 꼬리로 넘김
    plx                             ; 2:9FA4 pop ix
    plx
    rts                             ; 2:9FA6 ret

; z_objA_apply_hit_flags_x = 원본 1:7E20 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_apply_hit_flags_x:
    lda (zIX)                       ; 1:7E20 ld a,(ix+000h)                     +00h = 객체 타입
    sta g_unused_hit_obj_type       ; 1:7E23 ld (g_unused_hit_obj_type),a       방금 맞은 타입 (읽는 코드를 찾지 못함)
    cmp #$0A                        ; 1:7E26 cp 00ah                            0Ah = 뱀형 적의 머리
    beq z_L_7E47_x                  ; 1:7E28 jp z,L_7E47
    cmp #$0B                        ; 1:7E2B cp 00bh                            0Bh = 뱀형 적의 몸통
    beq z_L_7E59_x                  ; 1:7E2D jp z,L_7E59
    lda g_ram_timer                 ; 1:7E30 ld a,(g_ram_timer)                 몸통 공격 중인가
                                    ; 1:7E33 or a
    beq z_L_7E3A_x                  ; 1:7E34 jr z,L_7E3A                        아니면 피격 플래그만 적음
    tst #$04,zC1                    ; 1:7E36 bit 2,c                            플레이어가 부딪쳤는가
    bne z_L_7E3E_x                  ; 1:7E38 jr nz,L_7E3E                       몸통 공격 중의 접촉이면 처치

; z_L_7E3A_x = 원본 1:7E3A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7E3A_x:
    ldy #$13                        ; 1:7E3A ld (ix+013h),c                     +13h = 피격 플래그. 접촉(bit2)만으로는 HP가 줄지 않음
    lda zC1
    sta (zIX),y
    rts                             ; 1:7E3D ret

; z_L_7E3E_x = 원본 1:7E3E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7E3E_x:
    ldy #$12                        ; 1:7E3E ld (ix+012h),001h                  +12h = HP를 1로
    lda #$01
    sta (zIX),y
    ldy #$13                        ; 1:7E42 ld (ix+013h),002h                  +13h = 피해 2: HP가 음수가 되어 처치됨
    lda #$02
    sta (zIX),y
    rts                             ; 1:7E46 ret

; z_L_7E47_x = 원본 1:7E47 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7E47_x:
    lda g_ram_timer                 ; 1:7E47 ld a,(g_ram_timer)                 몸통 공격 타이머
                                    ; 1:7E4A or a
    beq z_L_7E52_x                  ; 1:7E4B jr z,L_7E52                        몸통 공격이 아니면 탄 피격만 봄
    tst #$04,zC1                    ; 1:7E4D bit 2,c                            플레이어 접촉
    bne z_snake_redirect_hit_keep_ix_x ; 1:7E4F jp nz,snake_redirect_hit_keep_ix   +17h가 가리키는 마지막 마디로 피격을 넘김

; z_L_7E52_x = 원본 1:7E52 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7E52_x:
    lda zC1                         ; 1:7E52 ld a,c
    and #$0B                        ; 1:7E53 and 00bh                           탄의 피해 비트만 (접촉 04h 제외)
    bne r1_7E55_2                   ; 1:7E55 ret z                              접촉뿐이면 무시
    rts
r1_7E55_2:
    bra z_snake_redirect_hit_keep_ix_x ; 1:7E56 jp snake_redirect_hit_keep_ix      탄에 맞은 머리도 마지막 마디로 피격을 넘김

; z_L_7E59_x = 원본 1:7E59 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7E59_x:
    lda g_ram_timer                 ; 1:7E59 ld a,(g_ram_timer)                 몸통 공격 타이머
                                    ; 1:7E5C or a
    bne r1_7E5D_2                   ; 1:7E5D ret z                              몸통 공격이 아니면 무시
    rts
r1_7E5D_2:
    ldx zIX+1                       ; 1:7E5E push ix
    phx
    ldx zIX
    phx
    ldy #$1A                        ; 1:7E60 ld l,(ix+01ah)                     +1Ah/+1Bh = 머리 객체의 주소
    lda (zIX),y
    sta zL1
    ldy #$1B                        ; 1:7E63 ld h,(ix+01bh)
    lda (zIX),y
    sta zH1
    ldx zH1                         ; 1:7E66 push hl                            IX = 머리
    phx
    ldx zL1
    phx
    plx                             ; 1:7E67 pop ix
    stx zIX
    plx
    stx zIX+1
    jsr z_snake_redirect_hit_keep_ix_x ; 1:7E69 call snake_redirect_hit_keep_ix    머리의 +17h가 가리키는 마디를 처치
    plx                             ; 1:7E6C pop ix
    plx
    rts                             ; 1:7E6E ret

; z_snake_redirect_hit_keep_ix_x = 원본 2:9F9F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_snake_redirect_hit_keep_ix_x:
    ldx zIX+1                       ; 2:9F9F push ix
    phx
    ldx zIX
    phx
    jsr z_snake_redirect_hit_x      ; 2:9FA1 call snake_redirect_hit            피격을 꼬리로 넘김
    plx                             ; 2:9FA4 pop ix
    plx
    rts                             ; 2:9FA6 ret

; ---- collide_items   원본 1:7E6F  (원본 파일 3E6Fh)
; 플레이어가 닿은 아이템을 줍는다. collision_all에서 부른다. 사망 상태(2)면 아무것도 하지 않는다.
; 버그로 보임: item_check_pickup은 실패하면 기준점 묶음, 성공하면 반복용 묶음으로 돌아오는데 7E91h는 늘 exx를 한다.
; 그래서 하나를 주운 뒤에는 두 묶음이 뒤바뀌고, 같은 틱의 나머지 아이템은 틀린 기준점(예: X 00h, Y 10h)으로 검사된다.
; 다음 틱에는 기준점을 새로 계산하므로 정상으로 돌아온다.
z_collide_items:
    lda g_player_state              ; 1:7E6F ld a,(g_player_state)
    cmp #$02                        ; 1:7E72 cp 002h                            2 = 사망
    bne r1_7E74                     ; 1:7E74 ret z                              사망 중에는 줍지 못함
    rmb0 zXP
    rts
r1_7E74:
    lda g_player_draw_y             ; 1:7E75 ld a,(g_player_draw_y)             화면에 그리는 좌표를 씀 (점프 높이 반영)
    sec                             ; 1:7E78 sub 002h
    sbc #$02
    sta zE0                         ; 1:7E7A ld e,a                             E = 기준 Y = 그리기 Y - 2
    lda g_player_draw_x             ; 1:7E7B ld a,(g_player_draw_x)
    sec                             ; 1:7E7E sub 002h
    sbc #$02
    sta zD0                         ; 1:7E80 ld d,a                             D = 기준 X = 그리기 X - 2
                                    ; 1:7E81 exx                                기준점은 다른 묶음(D', E')에 둠
    ldx #<g_items                   ; 1:7E82 ld hl,g_items
    stx zL1
    ldx #>g_items
    stx zH1
    ldx #$10                        ; 1:7E85 ld b,010h                          아이템 16칸
    stx zB1
z_L_7E87_x:
    lda (zHL1)                      ; 1:7E87 ld a,(hl)
    cmp #$03                        ; 1:7E88 cp 003h                            상태 3(대기)만 주울 수 있음
    bne z_L_7E94_x                  ; 1:7E8A jr nz,L_7E94                       다른 상태는 건너뜀
    ldx zH1                         ; 1:7E8C push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 1:7E8D push bc
    phx
    ldx zC1
    phx
    jsr z_item_check_pickup_x       ; 1:7E8E call item_check_pickup             실패하면 기준점 묶음인 채로 돌아옴
    bbs0 zXP,z_i1_7E91_x

; z_i1_7E91 = 원본 1:7E91
z_i1_7E91:
                                    ; 1:7E91 exx                                실패를 전제로 반복용 묶음으로 되돌림
    plx                             ; 1:7E92 pop bc
    stx zC1
    plx
    stx zB1
    plx                             ; 1:7E93 pop hl
    stx zL1
    plx
    stx zH1
z_L_7E94_x:
    ldx #<$0010                     ; 1:7E94 ld de,00010h                       칸 크기 10h
    stx zE1
    stz zD1
    clc                             ; 1:7E97 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 1:7E98 djnz L_7E87                        16칸 반복
    bne z_L_7E87_x
    smb0 zXP                        ; 1:7E9A ret
    rts

; z_i1_7E91_x = 원본 1:7E91 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i1_7E91_x:
                                    ; 1:7E91 exx                                실패를 전제로 반복용 묶음으로 되돌림
    plx                             ; 1:7E92 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 1:7E93 pop hl
    stx zL0
    plx
    stx zH0
z_L_7E94:
    ldx #<$0010                     ; 1:7E94 ld de,00010h                       칸 크기 10h
    stx zE0
    stz zD0
    clc                             ; 1:7E97 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 1:7E98 djnz L_7E87                        16칸 반복
    bne z_L_7E87
    rmb0 zXP                        ; 1:7E9A ret
    rts
z_L_7E87:
    lda (zHL0)                      ; 1:7E87 ld a,(hl)
    cmp #$03                        ; 1:7E88 cp 003h                            상태 3(대기)만 주울 수 있음
    bne z_L_7E94                    ; 1:7E8A jr nz,L_7E94                       다른 상태는 건너뜀
    ldx zH0                         ; 1:7E8C push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 1:7E8D push bc
    phx
    ldx zC0
    phx
    jsr z_item_check_pickup         ; 1:7E8E call item_check_pickup             실패하면 기준점 묶음인 채로 돌아옴
    bbs0 zXP,z_i1_7E91_x
    bra z_i1_7E91

; z_collide_items_x = 원본 1:7E6F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_collide_items_x:
    lda g_player_state              ; 1:7E6F ld a,(g_player_state)
    cmp #$02                        ; 1:7E72 cp 002h                            2 = 사망
    bne r1_7E74_2                   ; 1:7E74 ret z                              사망 중에는 줍지 못함
    smb0 zXP
    rts
r1_7E74_2:
    lda g_player_draw_y             ; 1:7E75 ld a,(g_player_draw_y)             화면에 그리는 좌표를 씀 (점프 높이 반영)
    sec                             ; 1:7E78 sub 002h
    sbc #$02
    sta zE1                         ; 1:7E7A ld e,a                             E = 기준 Y = 그리기 Y - 2
    lda g_player_draw_x             ; 1:7E7B ld a,(g_player_draw_x)
    sec                             ; 1:7E7E sub 002h
    sbc #$02
    sta zD1                         ; 1:7E80 ld d,a                             D = 기준 X = 그리기 X - 2
                                    ; 1:7E81 exx                                기준점은 다른 묶음(D', E')에 둠
    ldx #<g_items                   ; 1:7E82 ld hl,g_items
    stx zL0
    ldx #>g_items
    stx zH0
    ldx #$10                        ; 1:7E85 ld b,010h                          아이템 16칸
    stx zB0
    bra z_L_7E87

; ---- item_check_pickup   원본 1:7E9B  (원본 파일 3E9Bh)
; 아이템 하나가 플레이어에 닿았는지 보고, 닿았으면 효과를 적용하고 1점을 더한다.
; 입력: HL = 아이템 칸(+0), D' = 기준 X, E' = 기준 Y.
; 닿는 범위: 아이템 X가 기준 X-14h~기준 X-1, Y가 기준 Y-14h~기준 Y-1.
; 실패하면 exx가 한 번 된 상태로, 성공하면 들어올 때의 묶음으로 돌아온다(위 collide_items의 버그 원인).
z_item_check_pickup:
    inc zL0                         ; 1:7E9B inc l
    inc zL0                         ; 1:7E9C inc l
    lda (zHL0)                      ; 1:7E9D ld a,(hl)                          +2 = 아이템 Y
    sta zA2                         ; 1:7E9E ex af,af'                          Y는 AF'에 보관
    inc zL0                         ; 1:7E9F inc l
    lda (zHL0)                      ; 1:7EA0 ld a,(hl)                          +3 = 아이템 X
                                    ; 1:7EA1 exx                                기준점 묶음으로
    sec                             ; 1:7EA2 sub d                              X 차이
    sbc zD1
    clc                             ; 1:7EA3 add a,014h                         넘치면 차이가 -14h~-1
    adc #$14
    bcs r1_7EA5                     ; 1:7EA5 ret nc                             X가 범위 밖: 묶음이 바뀐 채 복귀
    smb0 zXP
    rts
r1_7EA5:
    ldx zA2                         ; 1:7EA6 ex af,af'                          A = 아이템 Y
    sta zA2
    txa
    sec                             ; 1:7EA7 sub e                              Y 차이
    sbc zE1
    clc                             ; 1:7EA8 add a,014h                         넘치면 차이가 -14h~-1
    adc #$14
    bcs r1_7EAA                     ; 1:7EAA ret nc                             Y가 범위 밖
    smb0 zXP
    rts
r1_7EAA:
                                    ; 1:7EAB exx                                반복용 묶음으로 되돌아옴
    pha                             ; 1:7EAC push af
    php
    ldx zH0                         ; 1:7EAD push hl
    phx
    ldx zL0
    phx
    ldx zD0                         ; 1:7EAE push de
    phx
    ldx zE0
    phx
    ldx zB0                         ; 1:7EAF push bc
    phx
    ldx zC0
    phx
    jsr z_item_pickup               ; 1:7EB0 call item_pickup                   HL = 아이템 칸 + 3을 넘김
    ldx #<$0001                     ; 1:7EB3 ld hl,00001h                       줍기만 해도 1점
    stx zL0
    stz zH0
    jsr z_add_score                 ; 1:7EB6 call add_score
    plx                             ; 1:7EB9 pop bc
    plx
    plx                             ; 1:7EBA pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 1:7EBB pop hl
    plx
    ply                             ; 1:7EBC pop af
    pla
    rmb0 zXP                        ; 1:7EBD ret
    rts

; z_item_check_pickup_x = 원본 1:7E9B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_check_pickup_x:
    inc zL1                         ; 1:7E9B inc l
    inc zL1                         ; 1:7E9C inc l
    lda (zHL1)                      ; 1:7E9D ld a,(hl)                          +2 = 아이템 Y
    sta zA2                         ; 1:7E9E ex af,af'                          Y는 AF'에 보관
    inc zL1                         ; 1:7E9F inc l
    lda (zHL1)                      ; 1:7EA0 ld a,(hl)                          +3 = 아이템 X
                                    ; 1:7EA1 exx                                기준점 묶음으로
    sec                             ; 1:7EA2 sub d                              X 차이
    sbc zD0
    clc                             ; 1:7EA3 add a,014h                         넘치면 차이가 -14h~-1
    adc #$14
    bcs r1_7EA5_2                   ; 1:7EA5 ret nc                             X가 범위 밖: 묶음이 바뀐 채 복귀
    rmb0 zXP
    rts
r1_7EA5_2:
    ldx zA2                         ; 1:7EA6 ex af,af'                          A = 아이템 Y
    sta zA2
    txa
    sec                             ; 1:7EA7 sub e                              Y 차이
    sbc zE0
    clc                             ; 1:7EA8 add a,014h                         넘치면 차이가 -14h~-1
    adc #$14
    bcs r1_7EAA_2                   ; 1:7EAA ret nc                             Y가 범위 밖
    rmb0 zXP
    rts
r1_7EAA_2:
                                    ; 1:7EAB exx                                반복용 묶음으로 되돌아옴
    pha                             ; 1:7EAC push af
    php
    ldx zH1                         ; 1:7EAD push hl
    phx
    ldx zL1
    phx
    ldx zD1                         ; 1:7EAE push de
    phx
    ldx zE1
    phx
    ldx zB1                         ; 1:7EAF push bc
    phx
    ldx zC1
    phx
    jsr z_item_pickup_x             ; 1:7EB0 call item_pickup                   HL = 아이템 칸 + 3을 넘김
    ldx #<$0001                     ; 1:7EB3 ld hl,00001h                       줍기만 해도 1점
    stx zL1
    stz zH1
    jsr z_add_score_x               ; 1:7EB6 call add_score
    plx                             ; 1:7EB9 pop bc
    plx
    plx                             ; 1:7EBA pop de
    stx zE1
    plx
    stx zD1
    plx                             ; 1:7EBB pop hl
    plx
    ply                             ; 1:7EBC pop af
    pla
    smb0 zXP                        ; 1:7EBD ret
    rts

; ---- item_pickup   원본 1:7EBE  (원본 파일 3EBEh)
; 아이템을 주웠을 때의 처리. 입력: HL = 아이템 칸 + 3. 상태를 4로 바꾸어 다음 갱신에서 지워지게 한다.
; 번호 01h~0Eh: 5점을 더하고 효과 루틴으로 분기(C = 번호). 0Fh~29h: 보유 표시와 10점. 호출자가 1점을 더 준다.
z_item_pickup:
    dec zL0                         ; 1:7EBE dec l
    dec zL0                         ; 1:7EBF dec l
    lda (zHL0)                      ; 1:7EC0 ld a,(hl)                          +1 = 아이템 번호
    sta zC0                         ; 1:7EC1 ld c,a                             C = 번호: item_count_inc가 씀
    dec zL0                         ; 1:7EC2 dec l
    sax                             ; 1:7EC3 ld (hl),004h                       상태 4: 배경 복원 후 제거
    lda #$04
    sta (zHL0)
    sax
    cmp #$0F                        ; 1:7EC5 cp 00fh                            0Fh부터는 효과 없이 갖기만 하는 아이템
    bcs z_L_7EF1                    ; 1:7EC7 jr nc,L_7EF1
    pha                             ; 1:7EC9 push af
    php
    ldx #<$0005                     ; 1:7ECA ld hl,00005h                       5점 (점수는 이진값)
    stx zL0
    stz zH0
    jsr z_add_score                 ; 1:7ECD call add_score                     추가 잔기 계산도 함께 처리됨
    ply                             ; 1:7ED0 pop af
    pla
    dec a                           ; 1:7ED1 dec a                              분기표 색인 = 번호 - 1
    asl a                           ; 1:7ED2 call jump_inline_table             바로 뒤의 분기표로 점프
    tax
    jmp (t_1_7ED2,x)

; 번호 0Fh 이상(영목, 마음의 구슬): 보유 칸을 1 늘리고 효과음 28h와 10점.
z_L_7EF1:
    cmp #$2A                        ; 1:7EF1 cp 02ah                            2Ah 이상은 없는 번호
    bcs z_L_7BF9                    ; 1:7EF3 jp nc,L_7BF9                       처리하지 않고 돌아감
    jsr z_item_count_inc            ; 1:7EF6 call item_count_inc                한도(대부분 1)까지만 늘어남
    lda #$28                        ; 1:7EF9 ld a,028h                          효과음 28h
    jsr sound_request_filtered      ; 1:7EFB call sound_request_filtered
    ldx #<$000A                     ; 1:7EFE ld hl,0000ah                       10점
    stx zL0
    stz zH0
    jmp z_add_score                 ; 1:7F01 jp add_score

; item_pickup에서 번호가 2Ah 이상일 때 오는 곳. A = 3으로 돌아가지만 이 값을 쓰는 호출자는 없다.
z_L_7BF9:
    lda #$03                        ; 1:7BF9 ld a,003h                          호출자가 쓰지 않는 값
    rts                             ; 1:7BFB ret

; z_item_pickup_x = 원본 1:7EBE (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_pickup_x:
    dec zL1                         ; 1:7EBE dec l
    dec zL1                         ; 1:7EBF dec l
    lda (zHL1)                      ; 1:7EC0 ld a,(hl)                          +1 = 아이템 번호
    sta zC1                         ; 1:7EC1 ld c,a                             C = 번호: item_count_inc가 씀
    dec zL1                         ; 1:7EC2 dec l
    sax                             ; 1:7EC3 ld (hl),004h                       상태 4: 배경 복원 후 제거
    lda #$04
    sta (zHL1)
    sax
    cmp #$0F                        ; 1:7EC5 cp 00fh                            0Fh부터는 효과 없이 갖기만 하는 아이템
    bcs z_L_7EF1_x                  ; 1:7EC7 jr nc,L_7EF1
    pha                             ; 1:7EC9 push af
    php
    ldx #<$0005                     ; 1:7ECA ld hl,00005h                       5점 (점수는 이진값)
    stx zL1
    stz zH1
    jsr z_add_score_x               ; 1:7ECD call add_score                     추가 잔기 계산도 함께 처리됨
    ply                             ; 1:7ED0 pop af
    pla
    dec a                           ; 1:7ED1 dec a                              분기표 색인 = 번호 - 1
    asl a                           ; 1:7ED2 call jump_inline_table             바로 뒤의 분기표로 점프
    tax
    jmp (t_1_7ED2_x,x)

; z_L_7EF1_x = 원본 1:7EF1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7EF1_x:
    cmp #$2A                        ; 1:7EF1 cp 02ah                            2Ah 이상은 없는 번호
    bcs z_L_7BF9_x                  ; 1:7EF3 jp nc,L_7BF9                       처리하지 않고 돌아감
    jsr z_item_count_inc_x          ; 1:7EF6 call item_count_inc                한도(대부분 1)까지만 늘어남
    lda #$28                        ; 1:7EF9 ld a,028h                          효과음 28h
    jsr sound_request_filtered      ; 1:7EFB call sound_request_filtered
    ldx #<$000A                     ; 1:7EFE ld hl,0000ah                       10점
    stx zL1
    stz zH1
    jmp z_add_score_x               ; 1:7F01 jp add_score

; z_L_7BF9_x = 원본 1:7BF9 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7BF9_x:
    lda #$03                        ; 1:7BF9 ld a,003h                          호출자가 쓰지 않는 값
    rts                             ; 1:7BFB ret

; ---- item_count_inc   원본 1:7F5B  (원본 파일 3F5Bh)
; 아이템 칸을 한도 안에서 1 늘린다. 입력: C = 번호.
; 출력: HL = 칸 주소(C84Ch + 4 × 번호), carry = 1이면 늘렸음. 파괴: A, B, DE.
z_item_count_inc:
    jsr z_item_check_limit          ; 1:7F5B call item_check_limit              carry = 한도 미만, HL = 칸 주소
    bcs r1_7F5E                     ; 1:7F5E ret nc                             이미 한도
    clc
    rts
r1_7F5E:
    sax                             ; 1:7F5F inc (hl)                           보유 수 + 1
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
                                    ; 1:7F60 scf                                inc와 상관없이 늘렸음을 알림
    sec                             ; 1:7F61 ret
    rts

; z_item_count_inc_x = 원본 1:7F5B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_count_inc_x:
    jsr z_item_check_limit_x        ; 1:7F5B call item_check_limit              carry = 한도 미만, HL = 칸 주소
    bcs r1_7F5E_2                   ; 1:7F5E ret nc                             이미 한도
    clc
    rts
r1_7F5E_2:
    sax                             ; 1:7F5F inc (hl)                           보유 수 + 1
    lda (zHL1)
    inc a
    sta (zHL1)
    sax
                                    ; 1:7F60 scf                                inc와 상관없이 늘렸음을 알림
    sec                             ; 1:7F61 ret
    rts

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
    ldx zE0                         ; 1:7F76 ex de,hl                           HL = 칸 주소로 되돌림
    stx zL0
    ldx zD0
    stx zH0
    bcs n1_7F77a                    ; 1:7F77 ret
    sec
    bra n1_7F77b
n1_7F77a: clc
n1_7F77b:
    rts

; z_item_check_limit_x = 원본 1:7F62 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_check_limit_x:
    lda zC1                         ; 1:7F62 ld a,c
    dec a                           ; 1:7F63 dec a                              칸은 번호 1부터
    asl a                           ; 1:7F64 add a,a                            칸 간격 4바이트
    asl a                           ; 1:7F65 add a,a                            합쳐서 × 4: 칸 하나가 4바이트
    sta zL1                         ; 1:7F66 ld l,a
    stz zH1                         ; 1:7F67 ld h,000h
    ldx #<g_item_speed_lv           ; 1:7F69 ld de,g_item_speed_lv              번호 1의 칸 C850h
    stx zE1
    ldx #>g_item_speed_lv
    stx zD1
    clc                             ; 1:7F6C add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 1:7F6D ld a,(hl)                          현재 보유 수 (또는 타이머)
    ldx zL1                         ; 1:7F6E ex de,hl                           DE = 칸 주소
    stx zE1
    ldx zH1
    stx zD1
    stz zB1                         ; 1:7F6F ld b,000h                          BC = 번호 (한도 표 색인)
    ldx #<(d_tbl_item_limit)        ; 1:7F71 ld hl,tbl_item_limit               표는 번호 0부터
    stx zL1
    ldx #>(d_tbl_item_limit)
    stx zH1
    clc                             ; 1:7F74 add hl,bc
    sax
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    sax
    cmp (zHL1)                      ; 1:7F75 cp (hl)                            보유 수 < 한도면 carry
    ldx zE1                         ; 1:7F76 ex de,hl                           HL = 칸 주소로 되돌림
    stx zL1
    ldx zD1
    stx zH1
    bcs n1_7F77a_2                  ; 1:7F77 ret
    sec
    bra n1_7F77b_2
n1_7F77a_2: clc
n1_7F77b_2:
    rts

; ---- noop_hook_item_counter   원본 1:7F78  (원본 파일 3F78h)
; 내용이 없는 루틴. item_fx_counter_01_0C가 개수를 늘렸을 때 부른다.
z_noop_hook_item_counter:
    rts                             ; 1:7F78 ret
z_noop_hook_item_counter_x:
    rts                             ; 1:7F78 ret

; ---- bit_mask_from_index   원본 1:7FCA  (원본 파일 3FCAh)
; 번호를 비트값으로 바꾼다. 입력: B = 번호(1부터). 출력: A = 1 << (B - 1), B = 0.
; 지도 아이템이 스테이지 비트를 만들 때 쓴다.
z_bit_mask_from_index:
    lda #$80                        ; 1:7FCA ld a,080h                          한 번 돌리면 01h
z_L_7FCC:
    cmp #$80                        ; 1:7FCC rlca                               B번 왼쪽으로 회전
    rol a
    dec zB0                         ; 1:7FCD djnz L_7FCC                        끝나면 1 << (B - 1)
    bne z_L_7FCC
    rts                             ; 1:7FCF ret

; z_bit_mask_from_index_x = 원본 1:7FCA (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_bit_mask_from_index_x:
    lda #$80                        ; 1:7FCA ld a,080h                          한 번 돌리면 01h

; z_L_7FCC_x = 원본 1:7FCC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7FCC_x:
    cmp #$80                        ; 1:7FCC rlca                               B번 왼쪽으로 회전
    rol a
    dec zB1                         ; 1:7FCD djnz L_7FCC                        끝나면 1 << (B - 1)
    bne z_L_7FCC_x
    rts                             ; 1:7FCF ret

; ---- collide_enemy_shots   원본 1:7FD0  (원본 파일 3FD0h)
; 적 탄 8칸이 플레이어에 맞았는지 검사한다. collision_all에서 부른다.
; 맞는 범위: 탄 X가 플레이어 X-6~X+5, Y가 플레이어 Y-10h~Y-1. 맞으면 탄을 없애고 g_player_hp를 1 줄인다.
; 점프 높이가 3 이상이거나 무적이면 검사하지 않는다. 마지막 djnz가 뱅크 경계에 걸쳐 있어 뱅크 2가 8000h에 있어야 한다.
z_collide_enemy_shots:
    lda g_player_height             ; 1:7FD0 ld a,(g_player_height)             점프 높이(픽셀)
    cmp #$03                        ; 1:7FD3 cp 003h                            높이 3 이상이면 탄이 아래로 지나감
    bcc r1_7FD5                     ; 1:7FD5 ret nc
    rmb0 zXP
    rts
r1_7FD5:
    lda g_invincible_timer          ; 1:7FD6 ld a,(g_invincible_timer)
                                    ; 1:7FD9 or a                               아이템 03h의 무적 중
    beq r1_7FDA                     ; 1:7FDA ret nz                             무적이면 탄이 그대로 지나감
    rmb0 zXP
    rts
r1_7FDA:
    lda g_player_y                  ; 1:7FDB ld a,(g_player_y)
    sec                             ; 1:7FDE sub 010h                           판정 상자 위쪽
    sbc #$10
    sta zE0                         ; 1:7FE0 ld e,a
    lda g_player_x                  ; 1:7FE1 ld a,(g_player_x)
    sec                             ; 1:7FE4 sub 006h                           판정 상자 왼쪽
    sbc #$06
    sta zD0                         ; 1:7FE6 ld d,a
                                    ; 1:7FE7 exx                                기준점은 다른 묶음(D', E')에 둠
    ldx #<g_enemy_shots             ; 1:7FE8 ld ix,g_enemy_shots                적 탄 배열
    stx zIX
    ldx #>g_enemy_shots
    stx zIX+1
    ldx #$08                        ; 1:7FEC ld b,008h                          8칸
    stx zB1
z_L_7FEE_x:
    lda (zIX)                       ; 1:7FEE ld a,(ix+000h)
                                    ; 1:7FF1 or a                               종류 0 = 빈 칸
    beq z_L_7FFA_x                  ; 1:7FF2 jr z,L_7FFA                        빈 칸은 건너뜀
    ldx zB1                         ; 1:7FF4 push bc
    phx
    ldx zC1
    phx
    jsr z_enemy_shot_hit_player_check_x ; 1:7FF5 call enemy_shot_hit_player_check   뱅크 2 8002h. exx로 기준점 묶음에 들어가 그대로 돌아옴
                                    ; 1:7FF8 exx                                반복용 묶음으로 되돌림
    plx                             ; 1:7FF9 pop bc
    stx zC1
    plx
    stx zB1
z_L_7FFA_x:
    ldx #<$0080                     ; 1:7FFA ld de,00080h                       칸 크기 80h
    stx zE1
    stz zD1
    clc                             ; 1:7FFD add ix,de
    lda zIX
    adc zE1
    sta zIX
    lda zIX+1
    adc zD1
    sta zIX+1

; 뱅크 경계에 걸친 명령. DJNZ L_7FEE의 첫 바이트만 여기 있고, 변위(0EDh)는 뱅크 2의 첫 바이트다.
; 이 코드가 실행될 때 8000h에는 항상 뱅크 2가 있어야 한다.
; [이식] 뱅크 1과 2에 걸쳐 있던 djnz와 그 뒤의 ret을 한데 적었다.
;        원본 1:7FFF~7FFF: db 010h
    dec zB1                         ; 1:7FFF djnz L_7FEE
    bne z_L_7FEE_x
    smb0 zXP                        ; 1:7FFF ret
    rts

; z_collide_enemy_shots_x = 원본 1:7FD0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_collide_enemy_shots_x:
    lda g_player_height             ; 1:7FD0 ld a,(g_player_height)             점프 높이(픽셀)
    cmp #$03                        ; 1:7FD3 cp 003h                            높이 3 이상이면 탄이 아래로 지나감
    bcc r1_7FD5_2                   ; 1:7FD5 ret nc
    smb0 zXP
    rts
r1_7FD5_2:
    lda g_invincible_timer          ; 1:7FD6 ld a,(g_invincible_timer)
                                    ; 1:7FD9 or a                               아이템 03h의 무적 중
    beq r1_7FDA_2                   ; 1:7FDA ret nz                             무적이면 탄이 그대로 지나감
    smb0 zXP
    rts
r1_7FDA_2:
    lda g_player_y                  ; 1:7FDB ld a,(g_player_y)
    sec                             ; 1:7FDE sub 010h                           판정 상자 위쪽
    sbc #$10
    sta zE1                         ; 1:7FE0 ld e,a
    lda g_player_x                  ; 1:7FE1 ld a,(g_player_x)
    sec                             ; 1:7FE4 sub 006h                           판정 상자 왼쪽
    sbc #$06
    sta zD1                         ; 1:7FE6 ld d,a
                                    ; 1:7FE7 exx                                기준점은 다른 묶음(D', E')에 둠
    ldx #<g_enemy_shots             ; 1:7FE8 ld ix,g_enemy_shots                적 탄 배열
    stx zIX
    ldx #>g_enemy_shots
    stx zIX+1
    ldx #$08                        ; 1:7FEC ld b,008h                          8칸
    stx zB0
z_L_7FEE:
    lda (zIX)                       ; 1:7FEE ld a,(ix+000h)
                                    ; 1:7FF1 or a                               종류 0 = 빈 칸
    beq z_L_7FFA                    ; 1:7FF2 jr z,L_7FFA                        빈 칸은 건너뜀
    ldx zB0                         ; 1:7FF4 push bc
    phx
    ldx zC0
    phx
    jsr z_enemy_shot_hit_player_check ; 1:7FF5 call enemy_shot_hit_player_check   뱅크 2 8002h. exx로 기준점 묶음에 들어가 그대로 돌아옴
                                    ; 1:7FF8 exx                                반복용 묶음으로 되돌림
    plx                             ; 1:7FF9 pop bc
    stx zC0
    plx
    stx zB0
z_L_7FFA:
    ldx #<$0080                     ; 1:7FFA ld de,00080h                       칸 크기 80h
    stx zE0
    stz zD0
    clc                             ; 1:7FFD add ix,de
    lda zIX
    adc zE0
    sta zIX
    lda zIX+1
    adc zD0
    sta zIX+1
; [이식] 뱅크 1과 2에 걸쳐 있던 djnz와 그 뒤의 ret을 한데 적었다.
;        원본 1:7FFF~7FFF: db 010h
    dec zB0                         ; 1:7FFF djnz L_7FEE
    bne z_L_7FEE
    rmb0 zXP                        ; 1:7FFF ret
    rts

; ---- enemy_shot_hit_player_check   원본 2:8002  (원본 파일 4002h)
; 적 탄 하나가 플레이어에 닿았는지 보고, 닿았으면 탄을 지우고 g_player_hp를 1 줄인다.
; 입력: IX = 적 탄, 대체 레지스터 E' = 플레이어 Y-10h, D' = 플레이어 X-6. 파괴: A, HL, F
; 호출: 뱅크 1 collide_enemy_shots. exx를 켠 채 돌아가며, 호출자가 다시 exx로 되돌린다.
; 맞는 범위: 탄의 Y가 플레이어 Y-10h~Y-1, X가 플레이어 X-6~X+5일 때.
z_enemy_shot_hit_player_check:
                                    ; 2:8002 exx                                호출자가 넣어 둔 판정 기준점(D, E)을 꺼낸다
    ldy #$03                        ; 2:8003 ld a,(ix+003h)                     +3 = 탄의 Y
    lda (zIX),y
    sec                             ; 2:8006 sub e                              판정 상자 위쪽과의 차이
    sbc zE1
    cmp #$10                        ; 2:8007 cp 010h                            세로 16픽셀 안인가
    bcc r2_8009                     ; 2:8009 ret nc                             벗어남 (위쪽으로 벗어나도 부호 없는 비교로 걸러짐)
    rts
r2_8009:
    ldy #$05                        ; 2:800A ld a,(ix+005h)                     +5 = 탄의 X
    lda (zIX),y
    sec                             ; 2:800D sub d
    sbc zD1
    cmp #$0C                        ; 2:800E cp 00ch                            가로 12픽셀 안인가
    bcc r2_8010                     ; 2:8010 ret nc                             벗어남
    rts
r2_8010:
    ldx zD1                         ; 2:8011 push de                            다음 탄 판정에 쓸 기준점 보존
    phx
    ldx zE1
    phx
    jsr z_obj_free_x                ; 2:8012 call obj_free                      맞은 탄의 칸을 비움
    plx                             ; 2:8015 pop de
    stx zE1
    plx
    stx zD1
    ldx #<g_player_hp               ; 2:8016 ld hl,g_player_hp                  피격 허용 횟수
    stx zL1
    ldx #>g_player_hp
    stx zH1
    lda (zHL1)                      ; 2:8019 dec (hl)                           음수가 되면 player_timers_and_death_check가 사망 처리
    dec a
    sta (zHL1)
    rts                             ; 2:801A ret

; z_enemy_shot_hit_player_check_x = 원본 2:8002 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_enemy_shot_hit_player_check_x:
                                    ; 2:8002 exx                                호출자가 넣어 둔 판정 기준점(D, E)을 꺼낸다
    ldy #$03                        ; 2:8003 ld a,(ix+003h)                     +3 = 탄의 Y
    lda (zIX),y
    sec                             ; 2:8006 sub e                              판정 상자 위쪽과의 차이
    sbc zE0
    cmp #$10                        ; 2:8007 cp 010h                            세로 16픽셀 안인가
    bcc r2_8009_2                   ; 2:8009 ret nc                             벗어남 (위쪽으로 벗어나도 부호 없는 비교로 걸러짐)
    rts
r2_8009_2:
    ldy #$05                        ; 2:800A ld a,(ix+005h)                     +5 = 탄의 X
    lda (zIX),y
    sec                             ; 2:800D sub d
    sbc zD0
    cmp #$0C                        ; 2:800E cp 00ch                            가로 12픽셀 안인가
    bcc r2_8010_2                   ; 2:8010 ret nc                             벗어남
    rts
r2_8010_2:
    ldx zD0                         ; 2:8011 push de                            다음 탄 판정에 쓸 기준점 보존
    phx
    ldx zE0
    phx
    jsr z_obj_free                  ; 2:8012 call obj_free                      맞은 탄의 칸을 비움
    plx                             ; 2:8015 pop de
    stx zE0
    plx
    stx zD0
    ldx #<g_player_hp               ; 2:8016 ld hl,g_player_hp                  피격 허용 횟수
    stx zL0
    ldx #>g_player_hp
    stx zH0
    lda (zHL0)                      ; 2:8019 dec (hl)                           음수가 되면 player_timers_and_death_check가 사망 처리
    dec a
    sta (zHL0)
    rts                             ; 2:801A ret

; ---- obj_b_get_pos_de   원본 2:8126  (원본 파일 4126h)
; 객체 B의 위치를 읽는다. 출력: D = +5(X), E = +3(Y). 객체 B 처리 루틴 여러 곳이 부른다.
z_obj_b_get_pos_de:
    ldy #$05                        ; 2:8126 ld d,(ix+005h)                     +5 = 객체 X
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 2:8129 ld e,(ix+003h)                     +3 = 객체 Y
    lda (zIX),y
    sta zE0
    rts                             ; 2:812C ret

; ---- mask_sprite_lines_in_rect   원본 2:8146  (원본 파일 4146h)
; 스프라이트 하나가 사각형과 겹치면 겹친 줄의 색을 0(투명)으로 만든다.
; 입력: HL = 속성 항목, D = 사각형 왼쪽, E = 사각형 위쪽+20h, B = 폭, C = 높이. 파괴: A, F
; d = 스프라이트 Y - 사각형 위쪽. 0~0Fh면 아래쪽 d줄, 10h 이상이면 위쪽 C-d줄(최대 16줄)을 지운다.
; 색 버퍼 g_sprite_colors는 스프라이트마다 16바이트, 한 줄에 한 바이트다.
z_mask_sprite_lines_in_rect:
    inc zL0                         ; 2:8146 inc l                              X 바이트로
    lda (zHL0)                      ; 2:8147 ld a,(hl)
    dec zL0                         ; 2:8148 dec l                              HL은 다시 Y를 가리킴
    sec                             ; 2:8149 sub d                              사각형 왼쪽과의 차이
    sbc zD0
    cmp zB0                         ; 2:814A cp b
    bcc r2_814B                     ; 2:814B ret nc                             가로로 벗어남
    rts
r2_814B:
    lda (zHL0)                      ; 2:814C ld a,(hl)                          스프라이트 Y
    clc                             ; 2:814D add a,020h                         E에 더한 20h와 맞춤
    adc #$20
    sec                             ; 2:814F sub e                              A = 사각형 위쪽에서 떨어진 거리 d
    sbc zE0
    bcs r2_8150                     ; 2:8150 ret c                              사각형보다 위
    rts
r2_8150:
    cmp #$10                        ; 2:8151 cp 010h                            위쪽 경계에 걸쳤는가
    beq z_L_8157                    ; 2:8153 jr z,L_8157
    bcc z_L_8163                    ; 2:8155 jr c,L_8163                        d < 10h: 아래쪽 d줄만 지움

; 사각형 위쪽에서 10h 이상 내려온 스프라이트: 남은 높이 C-d를 구한다.
z_L_8157:
    sec                             ; 2:8157 sub c
    sbc zC0
    bcc r2_8158                     ; 2:8158 ret nc                             d >= C: 사각형보다 아래
    rts
r2_8158:
    eor #$FF                        ; 2:8159 neg                                A = C - d (사각형 끝까지 남은 줄)
    inc a
    cmp #$10                        ; 2:815B cp 010h
    beq z_L_8161                    ; 2:815D jr z,L_8161
    bcc z_L_8171                    ; 2:815F jr c,L_817A                        10h 미만: 위쪽 C-d줄만 지움
z_L_8161:
    lda #$10                        ; 2:8161 ld a,010h                          완전히 안에 있으면 16줄 전부

; 색 버퍼의 마지막 줄부터 거꾸로 A줄을 지운다.
z_L_8163:
    ora #$00                        ; 2:8163 or a                               지울 줄 수
    bne r2_8164                     ; 2:8164 ret z                              d = 0이면 지울 줄이 없음
    rts
r2_8164:
; [이식] 스프라이트의 아래쪽 줄을 가리기. 원본은 줄마다의 색을 지우고, 여기서는 장마다 가릴 줄 수만 적어 두면 커널이 스프라이트를 잘라 그린다.
;        원본 2:8165~8179: push hl / push de / push bc / ld b,a / ld h,000h / add hl,hl … 모두 16개
    ldx zH0                         ; 2:8165 push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 2:8165 push bc
    phx
    ldx zC0
    phx
    sta zB0                         ; 2:8165 ld b,a
    lda zL0                         ; 2:8165 ld a,l
    lsr a                           ; 2:8165 rrca
    lsr a                           ; 2:8165 rrca
    and #$3F                        ; 2:8165 and 03fh
    clc                             ; 2:8165 add a,0a0h
    adc #$A0
    sta zL0                         ; 2:8165 ld l,a
    ldx #>g_sprite_attrs            ; 2:8165 ld h,hi(0E600h)
    stx zH0
    lda zB0                         ; 2:8165 ld (hl),b
    sta (zHL0)
    plx                             ; 2:8165 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 2:8165 pop hl
    stx zL0
    plx
    stx zH0
    rts                             ; 2:8165 ret

; 색 버퍼의 첫 줄부터 A줄을 지운다.
; [이식] 스프라이트의 위쪽 줄을 가리기. 80h를 더해 위쪽임을 표시한다.
;        원본 2:817A~818E: push hl / push de / push bc / ld b,a / ld h,000h / add hl,hl … 모두 16개
z_L_8171:
    ldx zH0                         ; 2:817A push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 2:817A push bc
    phx
    ldx zC0
    phx
    ora #$80                        ; 2:817A or 080h
    sta zB0                         ; 2:817A ld b,a
    lda zL0                         ; 2:817A ld a,l
    lsr a                           ; 2:817A rrca
    lsr a                           ; 2:817A rrca
    and #$3F                        ; 2:817A and 03fh
    clc                             ; 2:817A add a,0a0h
    adc #$A0
    sta zL0                         ; 2:817A ld l,a
    ldx #>g_sprite_attrs            ; 2:817A ld h,hi(0E600h)
    stx zH0
    lda zB0                         ; 2:817A ld (hl),b
    sta (zHL0)
    plx                             ; 2:817A pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 2:817A pop hl
    stx zL0
    plx
    stx zH0
    rts                             ; 2:817A ret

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

; ---- player_update   원본 2:8600  (원본 파일 4600h)
; 플레이어의 한 틱: 상태 처리, 타이머와 사망 판정, 화면 좌표, 스프라이트, 안전 위치 기록.
; 파괴: 전부. 호출: 뱅크 0의 플레이 갱신.
; 새 타일 행이 나온 틱에만 뒷부분에서 재시작용 안전 위치(g_safe_*)를 갱신한다.
z_player_update:
    lda g_cheat_invincible          ; 2:8600 ld a,(g_cheat_invincible)          무적 치트
    sta zC0                         ; 2:8603 ld c,a
    lda g_cheat_C4D1                ; 2:8604 ld a,(g_cheat_C4D1)                디버그 치트
    ora zC0                         ; 2:8607 or c                               둘 중 하나라도 켜져 있으면
    beq z_L_860F                    ; 2:8608 jr z,L_860F
    lda #$7F                        ; 2:860A ld a,07fh                          매 틱 최대값으로 채워 죽지 않게 함
    sta g_player_hp                 ; 2:860C ld (g_player_hp),a

; 상태 처리와 그리기 준비.
z_L_860F:
    jsr z_player_scroll_adjust_prev_y ; 2:860F call player_scroll_adjust_prev_y   스크롤된 만큼 직전 Y도 옮겨 비교 기준을 맞춤
    jsr z_player_state_dispatch     ; 2:8612 call player_state_dispatch         g_player_state별 처리
    jsr z_player_timers_and_death_check ; 2:8615 call player_timers_and_death_check 무적·몸통 공격 타이머, HP가 음수면 사망
    jsr z_player_save_prev_pos      ; 2:8618 call player_save_prev_pos          다음 틱의 벽 충돌 처리에 쓸 위치
    lda g_player_state              ; 2:861B ld a,(g_player_state)
    cmp #$03                        ; 2:861E cp 003h                            3 = 끌려가는 상태. 화면 Y를 스스로 정한다
    beq r2_8620                     ; 2:8620 call nz,player_update_screen_pos   그릴 위치와 점프 그림자
    jsr z_player_update_screen_pos
r2_8620:
    jsr z_player_build_sprites      ; 2:8623 call player_build_sprites          스프라이트 속성과 색을 만듦
    lda g_new_row_flag              ; 2:8626 ld a,(g_new_row_flag)              새 타일 행으로 넘어간 틱인가
                                    ; 2:8629 or a
    bne r2_862A                     ; 2:862A ret z                              아니면 안전 위치는 그대로
    rts
r2_862A:
    lda g_player_x                  ; 2:862B ld a,(g_player_x)
    sta zD0                         ; 2:862E ld d,a                             D = 플레이어 X
    lda g_player_y                  ; 2:862F ld a,(g_player_y)
    sta zE0                         ; 2:8632 ld e,a                             E = 플레이어 Y
    jsr z_terrain_attr_at           ; 2:8633 call terrain_attr_at               A = 지형 속성, E = 타일 번호
    dec zE0                         ; 2:8636 dec e                              E가 0인지 플래그만 세움
    inc zE0                         ; 2:8637 inc e
    bne r2_8638                     ; 2:8638 ret z                              타일 0은 안전 위치로 쓰지 않음
    rts
r2_8638:
    cmp #$00                        ; 2:8639 cp 000h                            00h = 보통 땅
    beq z_L_8644                    ; 2:863B jr z,L_8644
    cmp #$28                        ; 2:863D cp 028h                            28h = 깊은 물
    beq z_L_8644                    ; 2:863F jr z,L_8644
    cmp #$20                        ; 2:8641 cp 020h                            20h = 얕은 물
    beq r2_8643                     ; 2:8643 ret nz                             그 밖의 지형은 기록하지 않음
    rts
r2_8643:

; 화면 양 끝이 아니면 현재 위치를 안전 위치로 기록한다.
z_L_8644:
    lda g_player_x                  ; 2:8644 ld a,(g_player_x)
    sec                             ; 2:8647 sub 00dh                           X가 0Dh~F2h인지 한 번에 비교
    sbc #$0D
    cmp #$E6                        ; 2:8649 cp 0e6h
    bcc r2_864B                     ; 2:864B ret nc                             옆 열로 넘어가는 가장자리는 제외
    rts
r2_864B:
    lda g_vscroll_px                ; 2:864C ld a,(g_vscroll_px)
    and #$07                        ; 2:864F and 007h                           타일 행 안의 미세 스크롤 (0~7)
    sta zC0                         ; 2:8651 ld c,a
    lda g_player_x                  ; 2:8652 ld a,(g_player_x)
    sta g_safe_x                    ; 2:8655 ld (g_safe_x),a
    lda g_player_y                  ; 2:8658 ld a,(g_player_y)
    clc                             ; 2:865B add a,c                            Y를 타일 행 기준으로 맞춤
    adc zC0
    sta g_safe_y                    ; 2:865C ld (g_safe_y),a
    ldx g_scroll_pos                ; 2:865F ld hl,(g_scroll_pos)               스크롤 위치 (타일 행)
    stx zL0
    ldx g_scroll_pos+1
    stx zH0
    ldx zL0                         ; 2:8662 ld (g_safe_pos),hl
    stx g_safe_pos
    ldx zH0
    stx g_safe_pos+1
    lda g_scroll_fine               ; 2:8665 ld a,(g_scroll_fine)
    sta g_safe_fine                 ; 2:8668 ld (g_safe_fine),a
    lda g_area                      ; 2:866B ld a,(g_area)
    sta g_safe_area                 ; 2:866E ld (g_safe_area),a
    rts                             ; 2:8671 ret
