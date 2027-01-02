; =============================================================================================
; 난수, 뱀형 적, 걷는 적의 공용 루틴
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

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

; ---- player_manhattan_distance   원본 2:9893  (원본 파일 5893h)
; 점 (D = X, E = Y)와 플레이어의 거리를 |dx|+|dy|로 구한다.
; 출력: A = 거리(넘치면 FFh), D = |dx|, E = |dy|. 파괴: F. 호출: 이 뱅크와 뱅크 1 7830h(적 탄 발사 전 검사).
z_player_manhattan_distance:
    lda g_player_x                  ; 2:9893 ld a,(g_player_x)                  플레이어 X 정수부
    sec                             ; 2:9896 sub d
    sbc zD0
    bcs z_L_989B                    ; 2:9897 jr nc,L_989B                       음수가 아니면 그대로
    eor #$FF                        ; 2:9899 neg                                절댓값
    inc a
z_L_989B:
    sta zD0                         ; 2:989B ld d,a                             X 거리
    lda g_player_y                  ; 2:989C ld a,(g_player_y)                  플레이어 Y 정수부
    sec                             ; 2:989F sub e
    sbc zE0
    bcs z_L_98A4                    ; 2:98A0 jr nc,L_98A4
    eor #$FF                        ; 2:98A2 neg                                절댓값
    inc a
z_L_98A4:
    sta zE0                         ; 2:98A4 ld e,a
    clc                             ; 2:98A5 add a,d                            두 거리의 합
    adc zD0
    bcs r2_98A6                     ; 2:98A6 ret nc
    rts
r2_98A6:
    clc                             ; 2:98A7 sbc a,a                            carry = 1이므로 A = FFh
    lda #$00
    sbc #$00
    rts                             ; 2:98A8 ret

; ---- obj_b_mask_take_damage   원본 2:98A9  (원본 파일 58A9h)
; 가면의 피해 처리. HP(+43h)에서 피해를 빼고 음수가 되면 다음 상태로 보낸다. 파괴: AF, BC, DE, HL
; obj_b_face_take_damage와 같은 방식이다(접촉한 플레이어 HP - 1, 무기 5의 피해는 8).
z_obj_b_mask_take_damage:
    ldx #<$0101                     ; 2:98A9 ld de,00101h                       D, E: 판정 bit0, bit1일 때의 피해 1
    stx zE0
    ldx #>$0101
    stx zD0
    stz zH0                         ; 2:98AC ld hl,00001h                       H: 접촉일 때의 피해 0. L은 호출된 쪽이 덮어씀
    ldy #$55                        ; 2:98AF ld a,(ix+055h)                     +55h: 판정 결과
    lda (zIX),y
    jsr z_objB_touch_damage_player  ; 2:98B2 call objB_touch_damage_player      A = 피해
    eor #$FF                        ; 2:98B5 neg                                HP에서 빼려고 부호를 바꿈
    inc a
    ldy #$43                        ; 2:98B7 add a,(ix+043h)
    clc
    adc (zIX),y
    sta (zIX),y                     ; 2:98BA ld (ix+043h),a
    bmi r2_98BD                     ; 2:98BD ret p                              0 이상이면 아직 살아 있음 (HP 8이면 피해 9에서 파괴)
    rts
r2_98BD:
    ldy #$01                        ; 2:98BE inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:98C1 ret

; ---- formation01_init_slot   원본 2:9AC8  (원본 파일 5AC8h)
; 편대 슬롯 하나를 채운다. 입력: IX = 편대 슬롯, B = 위치 표 색인(1~8). 파괴: AF, BC, DE, HL
; 이름과 달리 대상은 객체 A가 아니라 편대 슬롯(D500h~)이다. +05h = X = 상위 니블*16, +04h = Y = 하위 니블*16.
z_formation01_init_slot:
    lda zB0                         ; 2:9AC8 ld a,b                             copy6_to_ix는 A를 바꾸지 않아 색인이 보존됨
    ldx #<(d_formation01_template)  ; 2:9AC9 ld hl,formation01_template
    stx zL0
    ldx #>(d_formation01_template)
    stx zH0
    jsr z_copy6_to_ix               ; 2:9ACC call copy6_to_ix                   +00h~+05h: 남은 수, 타이머, 간격, 타입, Y, X
    ldx #<(d_tbl_formation01_x)     ; 2:9ACF ld hl,tbl_formation01_x
    stx zL0
    ldx #>(d_tbl_formation01_x)
    stx zH0
    jsr z_add_hl_a                  ; 2:9AD2 call add_hl_a
    lda (zHL0)                      ; 2:9AD5 ld a,(hl)                          한 바이트에 묶은 X와 Y
    sta zB0                         ; 2:9AD6 ld b,a
    and #$F0                        ; 2:9AD7 and 0f0h                           상위 니블*16
    ldy #$05                        ; 2:9AD9 ld (ix+005h),a                     +05h: 나올 때의 X
    sta (zIX),y
    asl zB0                         ; 2:9ADC sla b                              네 번 밀어 하위 니블*16
    asl zB0                         ; 2:9ADE sla b
    asl zB0                         ; 2:9AE0 sla b
    asl zB0                         ; 2:9AE2 sla b
    ldy #$04                        ; 2:9AE4 ld (ix+004h),b                     +04h: 나올 때의 Y
    lda zB0
    sta (zIX),y
    rts                             ; 2:9AE7 ret

; ---- snake_redirect_hit   원본 2:9FA7  (원본 파일 5FA7h)
; 뱀이 받은 피격을 맨 끝 마디로 넘긴다. 마디가 남아 있으면 꼬리부터 하나씩 없어지고, 없으면 머리가 맞는다.
; 입력: IX = 머리. 머리의 +17h/+18h = 마지막 마디의 주소(마디가 없으면 자기 자신).
; 마디의 +17h/+18h = 바로 앞 마디의 주소. 머리의 +50h~+57h = 마디 주소 목록(4개), +58h = 끝 표시 FFh.
; 파괴: AF, BC, DE, HL, IX, IY
z_snake_redirect_hit:
    ldx zIX+1                       ; 2:9FA7 push ix                            IY = 머리
    phx
    ldx zIX
    phx
    plx                             ; 2:9FA9 pop iy
    stx zIY
    plx
    stx zIY+1
    ldy #$17                        ; 2:9FAB ld l,(ix+017h)                     HL = 마지막 마디
    lda (zIX),y
    sta zL0
    ldy #$18                        ; 2:9FAE ld h,(ix+018h)
    lda (zIX),y
    sta zH0
    ldx zH0                         ; 2:9FB1 push hl                            IX = 마지막 마디
    phx
    ldx zL0
    phx
    plx                             ; 2:9FB2 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$13                        ; 2:9FB4 ld (ix+013h),001h                  +13h: 피격 플래그 bit0 = 피해 1 (무기와 상관없음)
    lda #$01
    sta (zIX),y
    lda (zIX)                       ; 2:9FB8 ld a,(ix+000h)                     +00h: 타입
    cmp #$0A                        ; 2:9FBB cp 00ah                            0Ah = 머리 자신이면 남은 마디가 없음
    bne *+5                         ; 2:9FBD jp z,enemyA_on_hit                 머리에 피해를 주고 끝냄
    jmp z_enemyA_on_hit
    ldy #$17                        ; 2:9FC0 ld l,(ix+017h)                     HL = 앞 마디(또는 머리)
    lda (zIX),y
    sta zL0
    ldy #$18                        ; 2:9FC3 ld h,(ix+018h)
    lda (zIX),y
    sta zH0
    ldx zL0                         ; 2:9FC6 ld (g_snake_link_tmp),hl           아래에서 머리의 새 링크로 쓰려고 보관
    stx g_snake_link_tmp
    ldx zH0
    stx g_snake_link_tmp+1
    jsr z_enemyA_on_hit             ; 2:9FC9 call enemyA_on_hit                 꼬리에 피해. 마디의 HP는 1이라 바로 폭발함
    ldx zIY+1                       ; 2:9FCC push iy                            HL = 머리
    phx
    ldx zIY
    phx
    plx                             ; 2:9FCE pop hl
    stx zL0
    plx
    stx zH0
    lda #$56                        ; 2:9FCF ld a,056h                          목록 넷째 항목의 하위 바이트 위치(+56h)
    jsr z_add_hl_a                  ; 2:9FD1 call add_hl_a
    ldx #$04                        ; 2:9FD4 ld b,004h                          항목 4개
    stx zB0

; 목록을 뒤에서부터 훑어 아직 지우지 않은 첫 항목을 찾는다.
; 생성 때 객체 칸이 모자라 마디가 4개보다 적었다면 쓰지 않은 항목을 지울 수 있다.
z_L_9FD6:
    lda (zHL0)                      ; 2:9FD6 ld a,(hl)
    inc a                           ; 2:9FD7 inc a                              FFh면 0이 됨 = 이미 지운 항목
    bne z_L_9FDF                    ; 2:9FD8 jr nz,L_9FDF                       아직 남은 항목을 찾음
    ldx zL0                         ; 2:9FDA dec hl                             앞 항목으로 (항목마다 2바이트)
    bne m2_9FDA
    dec zH0
m2_9FDA:
    dec zL0
    ldx zL0                         ; 2:9FDB dec hl
    bne m2_9FDB
    dec zH0
m2_9FDB:
    dec zL0
    dec zB0                         ; 2:9FDC djnz L_9FD6
    bne z_L_9FD6
    rts                             ; 2:9FDE ret

; 항목을 지우고 머리의 링크를 한 마디 앞으로 옮긴다.
z_L_9FDF:
    lda #$FF                        ; 2:9FDF ld (hl),0ffh                       하위 바이트만 FFh로 표시
    sta (zHL0)
    ldx g_snake_link_tmp            ; 2:9FE1 ld hl,(g_snake_link_tmp)           HL = 앞 마디
    stx zL0
    ldx g_snake_link_tmp+1
    stx zH0
    ldy #$17                        ; 2:9FE4 ld (iy+017h),l                     머리의 +17h/+18h = 새 마지막 마디
    lda zL0
    sta (zIY),y
    ldy #$18                        ; 2:9FE7 ld (iy+018h),h
    lda zH0
    sta (zIY),y
    rts                             ; 2:9FEA ret

; z_snake_redirect_hit_x = 원본 2:9FA7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_snake_redirect_hit_x:
    ldx zIX+1                       ; 2:9FA7 push ix                            IY = 머리
    phx
    ldx zIX
    phx
    plx                             ; 2:9FA9 pop iy
    stx zIY
    plx
    stx zIY+1
    ldy #$17                        ; 2:9FAB ld l,(ix+017h)                     HL = 마지막 마디
    lda (zIX),y
    sta zL1
    ldy #$18                        ; 2:9FAE ld h,(ix+018h)
    lda (zIX),y
    sta zH1
    ldx zH1                         ; 2:9FB1 push hl                            IX = 마지막 마디
    phx
    ldx zL1
    phx
    plx                             ; 2:9FB2 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$13                        ; 2:9FB4 ld (ix+013h),001h                  +13h: 피격 플래그 bit0 = 피해 1 (무기와 상관없음)
    lda #$01
    sta (zIX),y
    lda (zIX)                       ; 2:9FB8 ld a,(ix+000h)                     +00h: 타입
    cmp #$0A                        ; 2:9FBB cp 00ah                            0Ah = 머리 자신이면 남은 마디가 없음
    bne *+5                         ; 2:9FBD jp z,enemyA_on_hit                 머리에 피해를 주고 끝냄
    jmp z_enemyA_on_hit_x
    ldy #$17                        ; 2:9FC0 ld l,(ix+017h)                     HL = 앞 마디(또는 머리)
    lda (zIX),y
    sta zL1
    ldy #$18                        ; 2:9FC3 ld h,(ix+018h)
    lda (zIX),y
    sta zH1
    ldx zL1                         ; 2:9FC6 ld (g_snake_link_tmp),hl           아래에서 머리의 새 링크로 쓰려고 보관
    stx g_snake_link_tmp
    ldx zH1
    stx g_snake_link_tmp+1
    jsr z_enemyA_on_hit_x           ; 2:9FC9 call enemyA_on_hit                 꼬리에 피해. 마디의 HP는 1이라 바로 폭발함
    ldx zIY+1                       ; 2:9FCC push iy                            HL = 머리
    phx
    ldx zIY
    phx
    plx                             ; 2:9FCE pop hl
    stx zL1
    plx
    stx zH1
    lda #$56                        ; 2:9FCF ld a,056h                          목록 넷째 항목의 하위 바이트 위치(+56h)
    jsr z_add_hl_a_x                ; 2:9FD1 call add_hl_a
    ldx #$04                        ; 2:9FD4 ld b,004h                          항목 4개
    stx zB1

; z_L_9FD6_x = 원본 2:9FD6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_9FD6_x:
    lda (zHL1)                      ; 2:9FD6 ld a,(hl)
    inc a                           ; 2:9FD7 inc a                              FFh면 0이 됨 = 이미 지운 항목
    bne z_L_9FDF_x                  ; 2:9FD8 jr nz,L_9FDF                       아직 남은 항목을 찾음
    ldx zL1                         ; 2:9FDA dec hl                             앞 항목으로 (항목마다 2바이트)
    bne m2_9FDA_2
    dec zH1
m2_9FDA_2:
    dec zL1
    ldx zL1                         ; 2:9FDB dec hl
    bne m2_9FDB_2
    dec zH1
m2_9FDB_2:
    dec zL1
    dec zB1                         ; 2:9FDC djnz L_9FD6
    bne z_L_9FD6_x
    rts                             ; 2:9FDE ret

; z_L_9FDF_x = 원본 2:9FDF (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_9FDF_x:
    lda #$FF                        ; 2:9FDF ld (hl),0ffh                       하위 바이트만 FFh로 표시
    sta (zHL1)
    ldx g_snake_link_tmp            ; 2:9FE1 ld hl,(g_snake_link_tmp)           HL = 앞 마디
    stx zL1
    ldx g_snake_link_tmp+1
    stx zH1
    ldy #$17                        ; 2:9FE4 ld (iy+017h),l                     머리의 +17h/+18h = 새 마지막 마디
    lda zL1
    sta (zIY),y
    ldy #$18                        ; 2:9FE7 ld (iy+018h),h
    lda zH1
    sta (zIY),y
    rts                             ; 2:9FEA ret

; ---- walker_anim   원본 3:ABBF  (원본 파일 6BBFh)
; 타입 18h와 19h의 걷는 그림을 8틱마다 바꾼다. 입력: IX = 객체. 파괴: AF, BC.
z_walker_anim:
    ldy #$1A                        ; 3:ABBF ld a,(ix+01ah)                     +1Ah: 0 = 타입 18h, 1 = 타입 19h
    lda (zIX),y
                                    ; 3:ABC2 and a
    php                             ; 3:ABC3 ld b,056h                          타입 18h: 그림 56h/57h
    ldx #$56
    stx zB0
    plp
    beq z_L_ABC9                    ; 3:ABC5 jr z,L_ABC9
    ldx #$58                        ; 3:ABC7 ld b,058h                          타입 19h: 그림 58h/59h
    stx zB0
z_L_ABC9:
    ldx #$08                        ; 3:ABC9 ld c,008h                          8틱마다 교대
    stx zC0
    jmp z_anim_two_frames           ; 3:ABCB jp anim_two_frames

; ---- obj_a_follow_scroll_get_state   원본 3:ABCE  (원본 파일 6BCEh)
; 스크롤만큼 Y를 옮기고 상태 번호를 돌려준다. 입력: IX = 객체. 출력: A = +01h(상태).
; 호출: objA_upd_18, objA_upd_1A.
z_obj_a_follow_scroll_get_state:
    jsr z_scroll_follow_y           ; 3:ABCE call scroll_follow_y               땅에 붙어 있는 것처럼 Y를 옮긴다
    ldy #$01                        ; 3:ABD1 ld a,(ix+001h)
    lda (zIX),y
    rts                             ; 3:ABD4 ret

; ---- walker_attack_timer   원본 3:ABD5  (원본 파일 6BD5h)
; 공격 간격을 세고, 때가 되면 공격한다. 타입 18h는 타입 30h를 만들고 19h·1Ah는 탄을 쏜다.
; 입력: IX = 객체. 보존: IX. 호출: 타입 18h/19h의 상태 2, 타입 1Ah의 상태 1.
z_walker_attack_timer:
    ldy #$19                        ; 3:ABD5 dec (ix+019h)                      +19h: 공격까지 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_ABD8                     ; 3:ABD8 ret nz
    rts
r3_ABD8:
    ldy #$1B                        ; 3:ABD9 ld a,(ix+01bh)                     +1Bh: 공격 간격으로 다시 채움
    lda (zIX),y
    ldy #$19                        ; 3:ABDC ld (ix+019h),a
    sta (zIX),y
    ldy #$1A                        ; 3:ABDF ld a,(ix+01ah)                     +1Ah: 0 = 타입 18h
    lda (zIX),y
                                    ; 3:ABE2 and a
    beq *+5                         ; 3:ABE3 jp nz,enemy_fire_at_obj            타입 19h, 1Ah는 플레이어 쪽으로 사격
    jmp z_enemy_fire_at_obj
    ldy #$05                        ; 3:ABE6 ld d,(ix+005h)                     X = 자기 위치
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 3:ABE9 ld e,(ix+003h)                     Y = 자기 위치
    lda (zIX),y
    sta zE0
    ldx #$30                        ; 3:ABEC ld c,030h                          떨어지는 객체 (타입 30h)
    stx zC0
    ldx zIX+1                       ; 3:ABEE push ix                            할당 루틴이 IX를 새 객체로 바꾸므로 보관
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc            ; 3:ABF0 call object_a_alloc
    plx                             ; 3:ABF3 pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 3:ABF5 ret

; ---- obj_a19_rush_toward_player_x   원본 3:ABF6  (원본 파일 6BF6h)
; 타입 19h가 다시 움직일 때 X 속도를 플레이어 쪽 4픽셀로 정한다. 플레이어가 위에 있으면 바꾸지 않는다.
; 입력: IX = 객체. L_AC02는 walker_wall_chase도 쓴다: DE = 속도 크기, 플레이어가 왼쪽이면 부호를 뒤집는다.
z_obj_a19_rush_toward_player_x:
    ldy #$1A                        ; 3:ABF6 ld a,(ix+01ah)
    lda (zIX),y
                                    ; 3:ABF9 or a
    bne r3_ABFA                     ; 3:ABFA ret z                              타입 18h(+1Ah = 0)는 적용하지 않음
    rts
r3_ABFA:
    jsr z_cmp_player_y              ; 3:ABFB call cmp_player_y                  캐리 = 플레이어가 객체보다 위
    bcc r3_ABFE                     ; 3:ABFE ret c
    rts
r3_ABFE:
    stz zE0                         ; 3:ABFF ld de,00400h                       0400h = 틱마다 4픽셀
    ldx #>$0400
    stx zD0
z_L_AC02:
    jsr z_cmp_player_x              ; 3:AC02 call cmp_player_x                  캐리 = 플레이어가 왼쪽
    bcc r3_AC05                     ; 3:AC05 call c,neg_de                      왼쪽이면 음수 속도로
    jsr z_neg_de
    bra r3_AC05_2
r3_AC05:
    clc
r3_AC05_2:
    jmp z_set_vx                    ; 3:AC08 jp set_vx                          X 속도 = DE

; ---- walker_wall_chase   원본 3:AC0B  (원본 파일 6C0Bh)
; 진행 방향 8픽셀 앞이 벽이면 X 속도를 뒤집는다. 타입 18h는 이어서 X 속도를 플레이어 쪽 1픽셀로 다시 정한다.
; 입력: IX = 객체. 호출: objA_upd_18, objA_upd_1A.
; 둘째 검사는 뒤집힌 방향을 본다. 그래서 한쪽에만 벽이 있으면 타입 18h는 벽 쪽이라도 플레이어를 향한다(버그로 추정).
z_walker_wall_chase:
    jsr z_walker_probe_wall_ahead   ; 3:AC0B call walker_probe_wall_ahead       캐리 = 진행 방향 앞이 벽
    bcc r3_AC0E                     ; 3:AC0E call c,neg_vx                      벽이면 X 속도 반전
    jsr z_neg_vx
r3_AC0E:
    ldy #$1A                        ; 3:AC11 ld a,(ix+01ah)                     +1Ah: 0 = 타입 18h
    lda (zIX),y
                                    ; 3:AC14 and a
    beq r3_AC15                     ; 3:AC15 ret nz                             타입 19h, 1Ah는 반전만 하고 끝
    rts
r3_AC15:
    jsr z_abs_dx_player             ; 3:AC16 call abs_dx_player
    ora #$00                        ; 3:AC19 and a                              Z = 플레이어와 X가 같음
    stz zE0                         ; 3:AC1A ld de,00000h                       같으면 X 속도 0
    stz zD0
    beq z_L_AC02                    ; 3:AC1D jr z,L_AC02
    jsr z_walker_probe_wall_ahead   ; 3:AC1F call walker_probe_wall_ahead       뒤집었다면 반대 방향을 검사하게 된다
    stz zE0                         ; 3:AC22 ld de,00000h                       그쪽도 벽이면 X 속도 0
    stz zD0
    bcs z_L_AC02                    ; 3:AC25 jr c,L_AC02
    stz zE0                         ; 3:AC27 ld de,00100h                       0100h = 플레이어 쪽으로 틱마다 1픽셀
    ldx #>$0100
    stx zD0
    bra z_L_AC02                    ; 3:AC2A jr L_AC02

; ---- walker_probe_wall_ahead   원본 3:AC2C  (원본 파일 6C2Ch)
; X 속도의 방향으로 8픽셀 떨어진 곳이 벽인지 검사한다. 입력: IX = 객체. 출력: 캐리 = 벽. 파괴: AF, DE, HL.
z_walker_probe_wall_ahead:
    ldy #$0A                        ; 3:AC2C bit 7,(ix+00ah)                    X 속도(상위 바이트)의 부호
    lda (zIX),y
    and #$80
    php                             ; 3:AC30 ld a,008h                          오른쪽이나 정지면 +8
    lda #$08
    plp
    beq z_L_AC36                    ; 3:AC32 jr z,L_AC36
    eor #$FF                        ; 3:AC34 neg                                왼쪽이면 -8
    inc a
z_L_AC36:
    ldy #$05                        ; 3:AC36 add a,(ix+005h)
    clc
    adc (zIX),y
    sta zD0                         ; 3:AC39 ld d,a                             D = 검사할 X
    ldy #$03                        ; 3:AC3A ld e,(ix+003h)                     E = 객체 Y
    lda (zIX),y
    sta zE0
    jsr z_terrain_solid_at          ; 3:AC3D call terrain_solid_at              캐리 = 지형 속성 bit0 (막힌 지형)
    rts                             ; 3:AC40 ret

; ---- obj_a2d_count_fire_presses   원본 3:ACF1  (원본 파일 6CF1h)
; 버튼 A가 새로 눌릴 때마다 +17h를 1 늘린다. 입력: IX = 객체. 이 값을 읽는 코드를 찾지 못함.
z_obj_a2d_count_fire_presses:
    lda g_input_pressed             ; 3:ACF1 ld a,(g_input_pressed)
    and #$10                        ; 3:ACF4 and 010h                           bit4 = 버튼 A
    bne r3_ACF6                     ; 3:ACF6 ret z
    rts
r3_ACF6:
    ldy #$17                        ; 3:ACF7 inc (ix+017h)                      누른 횟수
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:ACFA ret

; ---- obj_a2d_oscillate_x   원본 3:AD38  (원본 파일 6D38h)
; 깃털을 좌우로 흔든다: X를 화면 가운데로 당기고, X 속도의 크기가 0600h를 넘으면 X 가속을 뒤집는다.
; 입력: IX = 객체. 파괴: AF, BC, DE, HL.
z_obj_a2d_oscillate_x:
    jsr z_obj_a2d_ease_x_to_center  ; 3:AD38 call obj_a2d_ease_x_to_center      가운데 쪽으로 차이의 1/16만큼 이동
    ldy #$05                        ; 3:AD3B ld a,(ix+005h)
    lda (zIX),y
    ldy #$78                        ; 3:AD3E ld (ix+078h),a                     +78h: 현재 X (읽는 코드를 찾지 못함)
    sta (zIX),y
    ldy #$09                        ; 3:AD41 ld c,(ix+009h)                     BC = X 속도 (8.8)
    lda (zIX),y
    sta zC0
    ldy #$0A                        ; 3:AD44 ld b,(ix+00ah)
    lda (zIX),y
    sta zB0
    lda zB0                         ; 3:AD47 ld a,b
                                    ; 3:AD48 or a                               부호 검사. 캐리도 0으로 만든다
    bmi j3_AD49                     ; 3:AD49 jp p,L_AD53                        양수면 그대로
    clc
    bra z_L_AD53
j3_AD49:
    lda zC0                         ; 3:AD4C ld a,c                             음수면 부호를 뒤집어 크기로
    eor #$FF                        ; 3:AD4D cpl
    sta zC0                         ; 3:AD4E ld c,a
    lda zB0                         ; 3:AD4F ld a,b
    eor #$FF                        ; 3:AD50 cpl
    sta zB0                         ; 3:AD51 ld b,a
    inc zC0                         ; 3:AD52 inc bc
    bne m3_AD52
    inc zB0
m3_AD52:
    clc
z_L_AD53:
    stz zL0                         ; 3:AD53 ld hl,00600h                       한도 0600h = 6픽셀
    ldx #>$0600
    stx zH0
    bcs n3_AD56a                    ; 3:AD56 sbc hl,bc                          캐리 = 한도를 넘음
    sec
    bra n3_AD56b
n3_AD56a: clc
n3_AD56b:
    lda zL0
    sbc zC0
    sta zL0
    lda zH0
    sbc zB0
    sta zH0
    bcc r3_AD58                     ; 3:AD58 ret nc
    rts
r3_AD58:
    jmp z_neg_ax                    ; 3:AD59 jp neg_ax                          가속 방향 반전

; ---- obj_a2d_ease_x_to_center   원본 3:AD5C  (원본 파일 6D5Ch)
; X(8.8)에 (80h - X)의 1/16을 더해 화면 가운데로 끌어당긴다. 입력: IX = 객체. 파괴: AF, DE, HL.
z_obj_a2d_ease_x_to_center:
    lda #$80                        ; 3:AD5C ld a,080h                          화면 가운데 X = 80h
    ldy #$05                        ; 3:AD5E sub (ix+005h)                      가운데까지의 차이 (부호 있음)
    sec
    sbc (zIX),y
    sta zL0                         ; 3:AD61 ld l,a
    asl a                           ; 3:AD62 rlca                               부호 비트를 캐리로
    lda #$00                        ; 3:AD63 sbc a,a                            음수면 FFh, 아니면 0: 16비트로 부호 확장
    adc #$FF
    eor #$FF
    sta zH0                         ; 3:AD64 ld h,a
    lda (zIX),y                     ; 3:AD65 ld d,(ix+005h)                     DE = 현재 X (8.8)
    sta zD0
    ldy #$04                        ; 3:AD68 ld e,(ix+004h)
    lda (zIX),y
    sta zE0
    asl zL0                         ; 3:AD6B add hl,hl                          네 번 더해 16배 = 8.8로는 차이의 1/16
    rol zH0
    asl zL0                         ; 3:AD6C add hl,hl
    rol zH0
    asl zL0                         ; 3:AD6D add hl,hl
    rol zH0
    asl zL0                         ; 3:AD6E add hl,hl
    rol zH0
    clc                             ; 3:AD6F add hl,de                          새 X (8.8)
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldy #$05                        ; 3:AD70 ld (ix+005h),h                     X 정수부
    lda zH0
    sta (zIX),y
    ldy #$04                        ; 3:AD73 ld (ix+004h),l                     X 소수부
    lda zL0
    sta (zIX),y
    rts                             ; 3:AD76 ret
