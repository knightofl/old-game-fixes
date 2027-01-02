; =============================================================================================
; 뱅크 5 (OV_BOSS): 보스 여섯과 그 부속, 타입 1Bh~30h
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "OV_BOSS"

; ---- objA_init_2A   원본 3:AD77  (원본 파일 6D77h)
; 타입 2Ah의 초기화: 객체 B 종류 8이 뱉는 지그재그 선 모양의 탄. 8틱 멈췄다가 발사된다. 입력: IX = 객체.
z_objA_init_2A:
    ldx #<(d_objA2A_box)            ; 3:AD77 ld hl,objA2A_box
    stx zL0
    ldx #>(d_objA2A_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:AD7A call obj_set_hitbox
    ldy #$06                        ; 3:AD7D ld (ix+006h),000h                  처음에는 움직이지 않음
    sax
    cla
    sta (zIX),y
    sax
    ldy #$10                        ; 3:AD81 ld (ix+010h),04dh                  +10h: 그림 4Dh
    sax
    lda #$4D
    sta (zIX),y
    sax
    ldy #$11                        ; 3:AD85 ld (ix+011h),008h                  +11h: 멈춰 있는 8틱
    sax
    lda #$08
    sta (zIX),y
    sax
    rts                             ; 3:AD89 ret

; ---- objA_upd_2A   원본 3:AD8E  (원본 파일 6D8Eh)
; 타입 2Ah의 갱신: 상태 0에서 8틱 기다린 뒤 플레이어를 겨누어 날아간다(상태 1). 입력: IX = 객체.
; 첫 호출이 객체를 해제해도 돌아와서 나머지 처리를 계속하므로, 빈 칸에도 필드를 쓴다.
z_objA_upd_2A:
    jsr z_objA_shootable_no_score   ; 3:AD8E call objA_shootable_no_score       탄에 맞으면 피해 계산과 격파
    ldx #<$4D01                     ; 3:AD91 ld bc,04d01h                       그림 4Dh/4Eh를 매 틱 교대
    stx zC0
    ldx #>$4D01
    stx zB0
    jsr z_anim_two_frames           ; 3:AD94 call anim_two_frames
    ldy #$01                        ; 3:AD97 ld a,(ix+001h)
    lda (zIX),y
    dec a                           ; 3:AD9A dec a                              상태 1이면 정한 속도로 날아가기만 함
    bne r3_AD9B                     ; 3:AD9B ret z
    rts
r3_AD9B:
    jsr z_scroll_follow_y           ; 3:AD9C call scroll_follow_y               대기 중에는 배경과 함께 움직임
    ldy #$11                        ; 3:AD9F dec (ix+011h)                      남은 대기 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_ADA2                     ; 3:ADA2 ret nz
    rts
r3_ADA2:
    ldy #$01                        ; 3:ADA3 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:ADA6 inc (ix+006h)                      +06h = 1: 이동 시작
    lda (zIX),y
    inc a
    sta (zIX),y
    lda #$60                        ; 3:ADA9 ld a,060h                          빠르기 60h (루틴 안에서 랭크를 더함)
    jmp z_aim_velocity_at_player    ; 3:ADAB jp aim_velocity_at_player

; ---- objA_init_2B   원본 3:ADAE  (원본 파일 6DAEh)
; 타입 2Bh의 초기화: 얼굴 장치가 쏘는 흰 점 모양의 탄. 나오자마자 플레이어 쪽으로 날아간다. 입력: IX = 객체.
z_objA_init_2B:
    ldx #<(d_objA2B_box)            ; 3:ADAE ld hl,objA2B_box
    stx zL0
    ldx #>(d_objA2B_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:ADB1 call obj_set_hitbox
    ldy #$10                        ; 3:ADB4 ld (ix+010h),03ch                  +10h: 그림 3Ch
    lda #$3C
    sta (zIX),y
    lda #$58                        ; 3:ADB8 ld a,058h                          빠르기 58h (루틴 안에서 랭크를 더함)
    jmp z_aim_velocity_at_player    ; 3:ADBA jp aim_velocity_at_player

; ---- objA_upd_2B   원본 3:ADC1  (원본 파일 6DC1h)
; 타입 2Bh의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동은 공통 처리가 한다.
z_objA_upd_2B:
    bra z_objA_shootable_no_score   ; 3:ADC1 jp objA_shootable_no_score         피격과 격파만 처리

; ---- objA_init_30   원본 3:ADC4  (원본 파일 6DC4h)
; 타입 30h의 초기화: 타입 18h가 떨어뜨리는, 떨어지는 몸처럼 보이는 객체. 입력: IX = 객체.
; 플레이어와 너무 가까우면 해제하지만, 돌아와서 나머지 초기화는 그대로 실행한다.
z_objA_init_30:
    ldx #<$2810                     ; 3:ADC4 ld bc,02810h                       Y 차이 28h 미만, X 차이 10h 미만이면
    stx zC0
    ldx #>$2810
    stx zB0
    jsr z_free_if_within_bc         ; 3:ADC7 call free_if_within_bc             해제
    ldx #<(d_objA30_box)            ; 3:ADCA ld hl,objA30_box
    stx zL0
    ldx #>(d_objA30_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:ADCD call obj_set_hitbox
    lda g_stage                     ; 3:ADD0 ld a,(g_stage)
    cmp #$05                        ; 3:ADD3 cp 005h                            스테이지 5에서만
    bne z_L_ADDB                    ; 3:ADD5 jr nz,L_ADDB
    ldy #$25                        ; 3:ADD7 ld (ix+025h),00fh                  +25h: 첫 스프라이트의 색 = 0Fh
    lda #$0F
    sta (zIX),y
z_L_ADDB:
    jmp z_objA_30_init_motion       ; 3:ADDB jp objA_30_init_motion             아래로 5픽셀씩, 플레이어 쪽으로 가속하는 이동값

; ---- objA_upd_30   원본 3:ADE2  (원본 파일 6DE2h)
; 타입 30h의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동과 가속은 공통 처리가 한다.
z_objA_upd_30:
    bra z_objA_shootable_no_score   ; 3:ADE2 jp objA_shootable_no_score         피격과 격파만 처리

; ---- objA_shootable_no_score   원본 3:AE55  (원본 파일 6E55h)
; 탄에 맞으면 HP를 줄이고, 격파되면 점수나 폭발 없이 소리만 내고 사라진다. 입력: IX = 객체.
; 타입 24h, 2Ah, 2Bh, 30h와 다른 보스 탄들이 쓴다. 객체를 해제해도 호출자로 돌아간다.
z_objA_shootable_no_score:
    ldy #$13                        ; 3:AE55 ld a,(ix+013h)                     +13h: 피격 플래그
    lda (zIX),y
                                    ; 3:AE58 and a
    bne r3_AE59                     ; 3:AE59 ret z                              맞지 않았으면 끝
    rts
r3_AE59:
    jsr z_obj_apply_damage          ; 3:AE5A call obj_apply_damage              캐리 = HP가 다함
    bcs r3_AE5D                     ; 3:AE5D ret nc
    rts
r3_AE5D:
    lda #$11                        ; 3:AE5E ld a,011h                          격파음 11h
    jsr sound_request_filtered      ; 3:AE60 call sound_request_filtered
    jmp z_obj_free                  ; 3:AE63 jp obj_free

; ---- objA_init_21   원본 3:AFA8  (원본 파일 6FA8h)
; 타입 21h의 초기화: 보스가 나올 때 둘레를 도는 불꽃. 두 개가 서로 반대 방향에서 들어온다. 입력: IX = 객체.
z_objA_init_21:
    ldx #<(d_objA21_param)          ; 3:AFA8 ld hl,objA21_param
    stx zL0
    ldx #>(d_objA21_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:AFAB call obj_load_motion_template      속도, 가속, 그림, 비행 시간을 넣는다
    cla                             ; 3:AFAE xor a
    ldy #$16                        ; 3:AFAF ld (ix+016h),a                     +16h: 궤도 색인 0에서 시작
    sta (zIX),y
    ldy #$05                        ; 3:AFB2 bit 7,(ix+005h)                    X의 bit7: 오른쪽 끝에서 나온 것인가
    sax
    lda (zIX),y
    bit #$80
    sax
    bne r3_AFB6                     ; 3:AFB6 ret z
    rts
r3_AFB6:
    ldy #$16                        ; 3:AFB7 ld (ix+016h),006h                  오른쪽 것은 궤도의 반대편(색인 6)에서 시작
    lda #$06
    sta (zIX),y
    jsr z_neg_vy                    ; 3:AFBB call neg_vy                        속도와 Y 가속을 모두 반대로
    jsr z_neg_vx                    ; 3:AFBE call neg_vx
    jmp z_neg_ay                    ; 3:AFC1 jp neg_ay

; ---- objA_upd_21   원본 3:AFCF  (원본 파일 6FCFh)
; 타입 21h의 갱신: 상태 0은 궤도까지 날아가고, 상태 1은 12점 궤도를 56틱 돌다 사라진다. 입력: IX = 객체.
z_objA_upd_21:
    ldx #<$4B04                     ; 3:AFCF ld bc,04b04h                       그림 4Bh/4Ch를 4틱마다 교대
    stx zC0
    ldx #>$4B04
    stx zB0
    jsr z_anim_two_frames           ; 3:AFD2 call anim_two_frames
    ldy #$01                        ; 3:AFD5 ld b,(ix+001h)                     +01h: 상태
    lda (zIX),y
    sta zB0
    dec zB0                         ; 3:AFD8 djnz L_B002                        상태 1이 아니면(0이면) 날아가는 중
    bne z_L_B002
    ldy #$11                        ; 3:AFDA dec (ix+011h)                      궤도를 도는 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    bne z_L_AFE2                    ; 3:AFDD jr nz,L_AFE2
    jmp z_obj_free                  ; 3:AFDF jp obj_free                        다 돌았으면 해제
z_L_AFE2:
    ldy #$16                        ; 3:AFE2 ld a,(ix+016h)                     궤도 색인 0~11
    lda (zIX),y
    asl a                           ; 3:AFE5 add a,a                            항목은 2바이트
    ldx #<(d_tbl_objA21_orbit)      ; 3:AFE6 ld hl,tbl_objA21_orbit
    stx zL0
    ldx #>(d_tbl_objA21_orbit)
    stx zH0
    jsr z_add_hl_a                  ; 3:AFE9 call add_hl_a
    ldy #$16                        ; 3:AFEC ld a,(ix+016h)
    lda (zIX),y
    inc a                           ; 3:AFEF inc a
    cmp #$0C                        ; 3:AFF0 cp 00ch                            12점을 다 돌면 0으로
    bcc z_L_AFF5                    ; 3:AFF2 jr c,L_AFF5
    cla                             ; 3:AFF4 xor a
z_L_AFF5:
    ldy #$16                        ; 3:AFF5 ld (ix+016h),a                     다음 틱에 쓸 색인
    sta (zIX),y
    lda (zHL0)                      ; 3:AFF8 ld a,(hl)
    ldy #$03                        ; 3:AFF9 ld (ix+003h),a                     표의 Y를 그대로 좌표로
    sta (zIX),y
    inc zL0                         ; 3:AFFC inc hl
    bne m3_AFFC
    inc zH0
m3_AFFC:
    lda (zHL0)                      ; 3:AFFD ld a,(hl)
    ldy #$05                        ; 3:AFFE ld (ix+005h),a                     표의 X를 그대로 좌표로
    sta (zIX),y
    rts                             ; 3:B001 ret

; 상태 0: 7틱이 지나면 직선 이동을 끝내고 궤도 상태로 넘어간다.
z_L_B002:
    ldy #$11                        ; 3:B002 dec (ix+011h)                      +11h: 남은 비행 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B005                     ; 3:B005 ret nz
    rts
r3_B005:
    cla                             ; 3:B006 xor a
    ldy #$06                        ; 3:B007 ld (ix+006h),a                     속도 사용 안 함 (좌표는 표에서 직접 쓴다)
    sta (zIX),y
    ldy #$0B                        ; 3:B00A ld (ix+00bh),a                     가속 사용 안 함
    sta (zIX),y
    ldy #$11                        ; 3:B00D ld (ix+011h),038h                  궤도를 56틱 돈다
    lda #$38
    sta (zIX),y
    ldy #$01                        ; 3:B011 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:B014 ret

; ---- boss1_control   원본 3:B07F  (원본 파일 707Fh)
; 스테이지 1 보스(斬鬼로 추정)의 관리. g_boss_step: 0 = 생성, 1 = 격파 기다림, 2 이상 = 폭발 뒤 대기.
; 호출: boss_update의 분기표. 파괴: AF, BC, DE, HL, IX.
; L_B098(단계 +1)은 다른 보스의 관리 루틴도 쓰는 공용 꼬리이다.
z_boss1_control:
    lda g_boss_step                 ; 3:B07F ld a,(g_boss_step)
    dec a                           ; 3:B082 dec a                              단계 0이면 음수, 1이면 0
    beq z_L_B09D                    ; 3:B083 jr z,L_B09D                        단계 1: 격파 기다림
    bmi *+5                         ; 3:B085 jp p,boss_end_wait                 단계 2 이상: 폭발 뒤 대기
    jmp z_boss_end_wait
    ldx #$39                        ; 3:B088 ld c,039h                          짝 객체를 먼저 만든다 (본체의 바로 앞 칸이 되도록)
    stx zC0
    ldx #<$8030                     ; 3:B08A ld de,08030h                       위치 X = 80h, Y = 30h
    stx zE0
    ldx #>$8030
    stx zD0
    jsr z_object_a_alloc            ; 3:B08D call object_a_alloc
    ldx #$1B                        ; 3:B090 ld c,01bh                          보스 본체 타입 1Bh
    stx zC0
    ldx #<$8030                     ; 3:B092 ld de,08030h                       짝 객체와 같은 위치
    stx zE0
    ldx #>$8030
    stx zD0
    jsr z_object_a_alloc            ; 3:B095 call object_a_alloc
z_L_B098:
    ldx #<g_boss_step               ; 3:B098 ld hl,g_boss_step                  단계 +1 (공용 꼬리)
    stx zL0
    ldx #>g_boss_step
    stx zH0
    lda (zHL0)                      ; 3:B09B inc (hl)
    inc a
    sta (zHL0)
    rts                             ; 3:B09C ret

; 단계 1: 보스가 격파되면 영목, 점수, 폭발을 처리하고 다음 단계로 넘어간다.
z_L_B09D:
    lda g_boss_dead                 ; 3:B09D ld a,(g_boss_dead)
                                    ; 3:B0A0 and a
    bne r3_B0A1                     ; 3:B0A1 ret z                              아직 살아 있으면 끝
    rts
r3_B0A1:
    jsr z_boss_drop_item            ; 3:B0A2 call boss_drop_item                充의 영목(아이템 20h)
    ldx #<g_boss_defeated_bits      ; 3:B0A5 ld hl,g_boss_defeated_bits         격파한 보스 비트
    stx zL0
    ldx #>g_boss_defeated_bits
    stx zH0
    sax                             ; 3:B0A8 set 0,(hl)                         bit0 = 스테이지 1 보스 격파
    lda (zHL0)
    ora #$01
    sta (zHL0)
    sax
    ldx #<$0064                     ; 3:B0AA ld hl,00064h                       점수 +100
    stx zL0
    stz zH0
    jsr z_add_score                 ; 3:B0AD call add_score
    lda #$4F                        ; 3:B0B0 ld a,04fh                          격파음 4Fh
    jsr sound_request_filtered      ; 3:B0B2 call sound_request_filtered
    ldx #$06                        ; 3:B0B5 ld b,006h                          폭발 6개
    stx zB0
    ldx #<(d_tbl_boss1_explosions)  ; 3:B0B7 ld hl,tbl_boss1_explosions
    stx zL0
    ldx #>(d_tbl_boss1_explosions)
    stx zH0
    jsr z_boss_explode_at           ; 3:B0BA call boss_explode_at
    bra z_L_B098                    ; 3:B0BD jr L_B098

; ---- objA_init_1B   원본 3:B0CB  (원본 파일 70CBh)
; 스테이지 1 보스 본체(타입 1Bh, 푸른 거인)의 초기화. 기본 HP는 32. 입력: IX = 객체.
z_objA_init_1B:
    ldx #<(d_objA1B_box)            ; 3:B0CB ld hl,objA1B_box
    stx zL0
    ldx #>(d_objA1B_box)
    stx zH0
    jsr z_obj_set_hitbox_kind3      ; 3:B0CE call obj_set_hitbox_kind3          등장이 끝날 때까지 판정 없음
    ldx #<(d_objA1B_param)          ; 3:B0D1 ld hl,objA1B_param
    stx zL0
    ldx #>(d_objA1B_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:B0D4 call obj_load_motion_template      이동값과 등장 시간 64틱
    jsr z_boss_hp_carry_apply       ; 3:B0D7 call boss_hp_carry_apply           재도전이면 HP를 이어받는다
    cla                             ; 3:B0DA xor a
    ldy #$16                        ; 3:B0DB ld (ix+016h),a                     +16h: 갈 수 있는 방향 비트
    sta (zIX),y
    ldy #$19                        ; 3:B0DE ld (ix+019h),a                     +19h: 이번 이동에서 이미 쐈다는 표시
    sta (zIX),y
    ldy #$68                        ; 3:B0E1 ld (ix+068h),001h                  +68h bit0 = 1: 앞 칸의 짝 객체에 좌표를 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair     ; 3:B0E5 jp boss_spawn_intro_pair           등장 장식 두 개. 여기서 IX가 바뀐다

; ---- objA_upd_1B   원본 3:B0F7  (원본 파일 70F7h)
; 보스 1 본체의 갱신: 피격을 처리하고 살아 있으면 상태별로 분기한다. 입력: IX = 보스.
z_objA_upd_1B:
    jsr z_boss_body_damage          ; 3:B0F7 call boss_body_damage              피격색, HP 감소, 격파 기록
    lda g_boss_dead                 ; 3:B0FA ld a,(g_boss_dead)
                                    ; 3:B0FD and a
    beq r3_B0FE                     ; 3:B0FE ret nz                             격파되었으면 아무것도 하지 않음
    rts
r3_B0FE:
    jsr z_boss_hp_carry_publish     ; 3:B0FF call boss_hp_carry_publish         재도전용으로 남은 HP를 기록
    ldy #$01                        ; 3:B102 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    asl a                           ; 3:B105 call jump_inline_table             상태 0~4: B112 B123 B191 B1C0 B259
    tax
    jmp (t_3_B105,x)

; ---- boss1_st0_appear   원본 3:B112  (원본 파일 7112h)
; 상태 0: 등장 점멸이 끝나면 처음 9틱의 이동(오른쪽 8픽셀씩)을 시작한다.
z_boss1_st0_appear:
    jsr z_boss_appear_blink         ; 3:B112 call boss_appear_blink
    bne r3_B115                     ; 3:B115 ret z                              Z = 아직 등장 중
    rts
r3_B115:
    ldy #$06                        ; 3:B116 ld (ix+006h),001h                  이동 시작
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 3:B11A ld (ix+011h),009h                  +11h: 이동 9틱
    lda #$09
    sta (zIX),y
    ldy #$74                        ; 3:B11E ld (ix+074h),000h                  +74h = 0: 플레이어와 탄 모두 판정
    cla
    sta (zIX),y
    rts                             ; 3:B122 ret

; ---- boss1_st1_move   원본 3:B123  (원본 파일 7123h)
; 상태 1: 정해진 틱 동안 한 방향으로 움직인다. 좌우로 가다 플레이어와 X가 맞으면 멈춰서 쏜다.
; 이동이 끝나면 다음에 갈 수 있는 방향을 +16h에 모으고, 난수로 발사(3/4) 또는 바로 다음 이동(1/4)을 고른다.
z_boss1_st1_move:
    ldx #<$2E08                     ; 3:B123 ld bc,02e08h                       그림 2Eh/2Fh를 8틱마다 교대
    stx zC0
    ldx #>$2E08
    stx zB0
    jsr z_anim_two_frames           ; 3:B126 call anim_two_frames
    ldy #$0A                        ; 3:B129 ld a,(ix+00ah)                     +0Ah: X 속도의 정수부
    lda (zIX),y
                                    ; 3:B12C and a
    beq z_L_B14E                    ; 3:B12D jr z,L_B14E                        상하로 움직이는 중이면 조준 검사를 하지 않음
    ldy #$19                        ; 3:B12F bit 0,(ix+019h)                    이번 이동에서 이미 쐈는가
    lda (zIX),y
    and #$01
    bne z_L_B14E                    ; 3:B133 jr nz,L_B14E
    lda g_player_x                  ; 3:B135 ld a,(g_player_x)                  플레이어와의 X 차이
    ldy #$05                        ; 3:B138 sub (ix+005h)
    sec
    sbc (zIX),y
    clc                             ; 3:B13B add a,004h
    adc #$04
    cmp #$08                        ; 3:B13D cp 008h                            차이가 -4~+3이면
    bcc z_L_B187                    ; 3:B13F jr c,L_B187                        상태 4로 가서 발사
    lda (zIX),y                     ; 3:B141 ld a,(ix+005h)                     보스의 X
    clc                             ; 3:B144 add a,034h
    adc #$34
    cmp #$68                        ; 3:B146 cp 068h                            X가 34h 이상 CCh 미만인가
    bcs z_L_B14E                    ; 3:B148 jr nc,L_B14E
    ldy #$11                        ; 3:B14A ld (ix+011h),001h                  화면 끝에 가까우면 이번 틱에 이동을 끝낸다
    lda #$01
    sta (zIX),y
z_L_B14E:
    ldy #$11                        ; 3:B14E dec (ix+011h)                      남은 이동 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B151                     ; 3:B151 ret nz
    rts
r3_B151:
    ldy #$03                        ; 3:B152 ld a,(ix+003h)                     보스의 Y
    lda (zIX),y
    cmp #$48                        ; 3:B155 cp 048h                            위쪽 자리(48h 미만)인가
    ldx #$01                        ; 3:B157 ld c,001h                          bit0 = 아래로 갈 수 있음
    stx zC0
    bcc z_L_B15D                    ; 3:B159 jr c,L_B15D
    ldx #$02                        ; 3:B15B ld c,002h                          bit1 = 위로 갈 수 있음
    stx zC0
z_L_B15D:
    ldy #$05                        ; 3:B15D ld a,(ix+005h)
    lda (zIX),y
    cmp #$60                        ; 3:B160 cp 060h                            X가 60h 이상이면
    bcc z_L_B166                    ; 3:B162 jr c,L_B166
    smb3 zC0                        ; 3:B164 set 3,c                            bit3 = 왼쪽으로 갈 수 있음
z_L_B166:
    cmp #$A0                        ; 3:B166 cp 0a0h                            X가 A0h 미만이면
    bcs z_L_B16C                    ; 3:B168 jr nc,L_B16C
    smb2 zC0                        ; 3:B16A set 2,c                            bit2 = 오른쪽으로 갈 수 있음
z_L_B16C:
    ldy #$16                        ; 3:B16C ld (ix+016h),c                     +16h: 갈 수 있는 방향 비트
    lda zC0
    sta (zIX),y
    jsr z_rnd                       ; 3:B16F call rnd
    and #$03                        ; 3:B172 and 003h
    bne *+5                         ; 3:B174 jp z,L_B1DC                        1/4 확률: 쏘지 않고 바로 다음 이동을 고름
    jmp z_L_B1DC
    ldy #$0A                        ; 3:B177 ld (ix+00ah),000h                  X 속도 정지
    cla
    sta (zIX),y
    ldy #$08                        ; 3:B17B ld (ix+008h),000h                  Y 속도 정지
    cla
    sta (zIX),y
z_L_B17F:
    ldy #$18                        ; 3:B17F ld (ix+018h),008h                  +18h: 발사 동작 8틱
    lda #$08
    sta (zIX),y
    ldy #$01                        ; 3:B183 inc (ix+001h)                      상태 2로 (B187h에서 오면 4로)
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:B186 ret

; 이동 중 플레이어와 X가 맞은 경우: 이동을 멈추고 상태 4로 간다. 남은 이동 틱(+11h)과 속도는 그대로 둔다.
z_L_B187:
    ldy #$01                        ; 3:B187 ld (ix+001h),003h                  바로 뒤에서 1이 더해져 상태 4가 된다
    lda #$03
    sta (zIX),y
    ldy #$06                        ; 3:B18B ld (ix+006h),000h                  좌표를 멈춘다
    cla
    sta (zIX),y
    bra z_L_B17F                    ; 3:B18F jr L_B17F

; ---- boss1_st2_stop_and_fire   원본 3:B191  (원본 파일 7191h)
; 상태 2: 8틱 동안 멈춰 있고 그 가운데 한 번 쏜다. 끝나면 떠는 상태로 넘어간다. 상태 4도 L_B1A6으로 쏜다.
z_boss1_st2_stop_and_fire:
    ldy #$18                        ; 3:B191 dec (ix+018h)                      +18h: 발사 동작 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    lda (zIX),y                     ; 3:B194 ld a,(ix+018h)
    cmp #$06                        ; 3:B197 cp 006h
    beq z_L_B1A6                    ; 3:B199 jr z,L_B1A6                        6틱 남았을 때 발사
    bcc r3_B19B                     ; 3:B19B ret nc                             7이면 아직 기다림
    rts
r3_B19B:
    ora #$00                        ; 3:B19C and a
    beq r3_B19D                     ; 3:B19D ret nz                             1~5면 쏜 뒤의 대기
    rts
r3_B19D:
    ldy #$11                        ; 3:B19E ld (ix+011h),002h                  떠는 상태의 카운터는 2에서 시작
    lda #$02
    sta (zIX),y
    ldy #$01                        ; 3:B1A2 inc (ix+001h)                      상태 3으로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:B1A5 ret

; 보스 1의 발사: 던지는 그림으로 바꾸고 자기 자리에 타입 24h를 만든다. 입력: IX = 보스. 파괴에 IX 포함.
z_L_B1A6:
    ldy #$10                        ; 3:B1A6 ld (ix+010h),030h                  그림 30h (발사 자세)
    lda #$30
    sta (zIX),y
    lda g_snd_ch0_id                ; 3:B1AA ld a,(g_snd_ch0_id)                채널 0에서 무언가 재생 중일 때만
                                    ; 3:B1AD or a
    beq z_L_B1B5                    ; 3:B1AE jr z,L_B1B5
    lda #$29                        ; 3:B1B0 ld a,029h                          발사음 29h
    jsr sound_request_filtered      ; 3:B1B2 call sound_request_filtered
z_L_B1B5:
    ldx #$24                        ; 3:B1B5 ld c,024h                          낙하탄 타입 24h
    stx zC0
    ldy #$03                        ; 3:B1B7 ld e,(ix+003h)                     보스의 위치에서
    lda (zIX),y
    sta zE0
    ldy #$05                        ; 3:B1BA ld d,(ix+005h)
    lda (zIX),y
    sta zD0
    jmp z_object_a_alloc            ; 3:B1BD jp object_a_alloc

; ---- boss1_st3_shake_choose_move   원본 3:B1C0  (원본 파일 71C0h)
; 상태 3: 24틱 동안 좌우로 4픽셀씩 떨고, 끝나면 L_B1DC에서 다음 이동을 고른다.
z_boss1_st3_shake_choose_move:
    ldx #<$2E08                     ; 3:B1C0 ld bc,02e08h                       그림 2Eh/2Fh를 8틱마다 교대
    stx zC0
    ldx #>$2E08
    stx zB0
    jsr z_anim_two_frames           ; 3:B1C3 call anim_two_frames
    ldy #$11                        ; 3:B1C6 ld a,(ix+011h)                     +11h: 떠는 카운터 (2에서 1Ah까지)
    lda (zIX),y
    cmp #$1A                        ; 3:B1C9 cp 01ah
    bcs z_L_B1DC                    ; 3:B1CB jr nc,L_B1DC                       1Ah가 되면 다음 이동 선택
    bit #$04                        ; 3:B1CD bit 2,a                            4틱마다 방향이 바뀜
    php                             ; 3:B1CF ld a,004h                          오른쪽 +4
    lda #$04
    plp
    bne z_L_B1D5                    ; 3:B1D1 jr nz,L_B1D5
    eor #$FF                        ; 3:B1D3 neg                                왼쪽 -4
    inc a
z_L_B1D5:
    ldy #$0A                        ; 3:B1D5 ld (ix+00ah),a                     +0Ah: X 속도 정수부
    sta (zIX),y
    ldy #$11                        ; 3:B1D8 inc (ix+011h)
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:B1DB ret

; 다음 이동 방향을 고른다. 반은 플레이어 쪽 좌우 이동, 반은 상하 또는 좌우를 난수로 정한다.
; 입력: IX = 보스, +16h = 갈 수 있는 방향(bit0 아래, 1 위, 2 오른쪽, 3 왼쪽). 출력: 속도, 이동 틱, 상태 1.
z_L_B1DC:
    ldy #$19                        ; 3:B1DC ld (ix+019h),000h                  새 이동에서 다시 조준할 수 있게 한다
    cla
    sta (zIX),y
    jsr z_rnd                       ; 3:B1E0 call rnd
    and #$01                        ; 3:B1E3 and 001h
    beq z_L_B209                    ; 3:B1E5 jr z,L_B209                        1/2 확률: 플레이어 쪽으로
    jsr z_rnd                       ; 3:B1E7 call rnd
    ldx #$03                        ; 3:B1EA ld c,003h                          상하 방향 비트
    stx zC0
    and #$01                        ; 3:B1EC and 001h
    beq z_L_B1F2                    ; 3:B1EE jr z,L_B1F2
    ldx #$0C                        ; 3:B1F0 ld c,00ch                          좌우 방향 비트
    stx zC0
z_L_B1F2:
    ldy #$16                        ; 3:B1F2 ld a,(ix+016h)
    lda (zIX),y
    and zC0                         ; 3:B1F5 and c                              고른 축에서 갈 수 있는 방향만
    cmp #$0C                        ; 3:B1F6 cp 00ch                            좌우 둘 다 가능할 때만 0Ch
    bcc z_L_B222                    ; 3:B1F8 jr c,L_B222                        하나로 정해졌으면 그 방향으로
    pha                             ; 3:B1FA push af                            좌우 둘 다 가능하면 난수로 하나를 고름
    php
    jsr z_rnd                       ; 3:B1FB call rnd
    and #$01                        ; 3:B1FE and 001h
    php                             ; 3:B200 ld c,008h                          왼쪽
    ldx #$08
    stx zC0
    plp
    beq z_L_B206                    ; 3:B202 jr z,L_B206
    ldx #$04                        ; 3:B204 ld c,004h                          오른쪽
    stx zC0
z_L_B206:
    ply                             ; 3:B206 pop af                             좌우 둘 다 가능한 값 0Ch를 되찾음
    pla
    bra z_L_B219                    ; 3:B207 jr L_B219

; 플레이어가 있는 쪽의 좌우 방향을 고른다. 그쪽으로 갈 수 없으면 상하로 움직인다.
z_L_B209:
    lda g_player_x                  ; 3:B209 ld a,(g_player_x)
    ldy #$05                        ; 3:B20C ld c,(ix+005h)                     보스의 X
    sax
    lda (zIX),y
    sta zC0
    sax
    cmp zC0                         ; 3:B20F cp c                               캐리 = 플레이어가 왼쪽
    ldx #$04                        ; 3:B210 ld c,004h                          오른쪽 (플래그는 그대로)
    stx zC0
    bcs z_L_B216                    ; 3:B212 jr nc,L_B216
    ldx #$08                        ; 3:B214 ld c,008h                          왼쪽
    stx zC0
z_L_B216:
    ldy #$16                        ; 3:B216 ld a,(ix+016h)
    lda (zIX),y
z_L_B219:
    and zC0                         ; 3:B219 and c                              갈 수 있는 방향인가
                                    ; 3:B21A and a
    bne z_L_B222                    ; 3:B21B jr nz,L_B222                       갈 수 있으면 그 방향
    ldy #$16                        ; 3:B21D ld a,(ix+016h)
    lda (zIX),y
    and #$03                        ; 3:B220 and 003h                           아니면 상하 가운데 가능한 쪽

; 방향 비트를 이동 기록으로 바꾸어 속도와 이동 틱을 넣고 상태 1로 간다. 입력: A = 방향 비트.
z_L_B222:
    bit #$01                        ; 3:B222 bit 0,a                            bit0: 아래
    php                             ; 3:B224 ld hl,rec_boss1_move_0
    ldx #<(d_rec_boss1_move_0)
    stx zL0
    ldx #>(d_rec_boss1_move_0)
    stx zH0
    plp
    bne z_L_B23A                    ; 3:B227 jr nz,L_B23A
    bit #$02                        ; 3:B229 bit 1,a                            bit1: 위
    php                             ; 3:B22B ld hl,rec_boss1_move_1
    ldx #<(d_rec_boss1_move_1)
    stx zL0
    ldx #>(d_rec_boss1_move_1)
    stx zH0
    plp
    bne z_L_B23A                    ; 3:B22E jr nz,L_B23A
    bit #$04                        ; 3:B230 bit 2,a                            bit2: 오른쪽
    php                             ; 3:B232 ld hl,rec_boss1_move_2
    ldx #<(d_rec_boss1_move_2)
    stx zL0
    ldx #>(d_rec_boss1_move_2)
    stx zH0
    plp
    bne z_L_B23A                    ; 3:B235 jr nz,L_B23A
    ldx #<(d_rec_boss1_move_3)      ; 3:B237 ld hl,rec_boss1_move_3             나머지: 왼쪽
    stx zL0
    ldx #>(d_rec_boss1_move_3)
    stx zH0
z_L_B23A:
    lda (zHL0)                      ; 3:B23A ld a,(hl)
    ldy #$08                        ; 3:B23B ld (ix+008h),a                     +08h: Y 속도 정수부
    sta (zIX),y
    inc zL0                         ; 3:B23E inc hl
    bne m3_B23E
    inc zH0
m3_B23E:
    lda (zHL0)                      ; 3:B23F ld a,(hl)
    ldy #$0A                        ; 3:B240 ld (ix+00ah),a                     +0Ah: X 속도 정수부
    sta (zIX),y
    inc zL0                         ; 3:B243 inc hl
    bne m3_B243
    inc zH0
m3_B243:
    lda (zHL0)                      ; 3:B244 ld a,(hl)
    ldy #$11                        ; 3:B245 ld (ix+011h),a                     +11h: 이동 틱
    sta (zIX),y
    ldy #$01                        ; 3:B248 ld (ix+001h),001h                  상태 1 = 이동
    lda #$01
    sta (zIX),y
    rts                             ; 3:B24C ret

; ---- boss1_st4_fire_in_line   원본 3:B259  (원본 파일 7259h)
; 상태 4: 플레이어와 X가 맞아 멈춘 동안 한 번 쏘고, 멈추기 전의 이동을 이어서 한다.
z_boss1_st4_fire_in_line:
    ldy #$18                        ; 3:B259 dec (ix+018h)                      +18h: 발사 동작 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    lda (zIX),y                     ; 3:B25C ld a,(ix+018h)
    cmp #$06                        ; 3:B25F cp 006h
    bne *+5                         ; 3:B261 jp z,L_B1A6                        6틱 남았을 때 발사
    jmp z_L_B1A6
    bcc r3_B264                     ; 3:B264 ret nc                             7이면 아직 기다림
    rts
r3_B264:
    ora #$00                        ; 3:B265 and a
    beq r3_B266                     ; 3:B266 ret nz                             1~5면 쏜 뒤의 대기
    rts
r3_B266:
    ldy #$19                        ; 3:B267 inc (ix+019h)                      이번 이동에서는 더 쏘지 않음
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:B26A inc (ix+006h)                      이동 다시 시작 (0 → 1)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$01                        ; 3:B26D ld (ix+001h),001h                  상태 1로
    lda #$01
    sta (zIX),y
    rts                             ; 3:B271 ret

; ---- objA_init_24   원본 3:B272  (원본 파일 7272h)
; 타입 24h의 초기화: 보스 1이 쏘는 떨어지는 불기둥. 입력: IX = 객체.
; X 가속은 처음의 X 차이에 비례하고 최대 0020h이며, 플레이어 쪽을 향한다.
z_objA_init_24:
    ldx #<(d_objA24_box)            ; 3:B272 ld hl,objA24_box
    stx zL0
    ldx #>(d_objA24_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:B275 call obj_set_hitbox                판정 종류 0: 플레이어와 탄 모두
    ldx #<(d_objA24_param)          ; 3:B278 ld hl,objA24_param
    stx zL0
    ldx #>(d_objA24_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:B27B call obj_load_motion_template
    lda g_player_x                  ; 3:B27E ld a,(g_player_x)                  X 차이 = 플레이어 - 탄
    ldy #$05                        ; 3:B281 ld c,(ix+005h)
    sax
    lda (zIX),y
    sta zC0
    sax
    sec                             ; 3:B284 sub c
    sbc zC0
    stz zB0                         ; 3:B285 ld b,000h                          B = 0: 플레이어가 오른쪽
    bcs z_L_B28C                    ; 3:B287 jr nc,L_B28C
    eor #$FF                        ; 3:B289 neg                                왼쪽이면 차이의 크기로
    inc a
    inc zB0                         ; 3:B28B inc b                              B = 1: 플레이어가 왼쪽
z_L_B28C:
    cmp #$20                        ; 3:B28C cp 020h                            최대 20h로 제한
    bcc z_L_B292                    ; 3:B28E jr c,L_B292
    lda #$20                        ; 3:B290 ld a,020h
z_L_B292:
    ldy #$0E                        ; 3:B292 ld (ix+00eh),a                     +0Eh: X 가속의 하위 바이트 (8.8의 소수부)
    sta (zIX),y
    tst #$01,zB0                    ; 3:B295 bit 0,b
    bne r3_B297                     ; 3:B297 ret z
    rts
r3_B297:
    jmp z_neg_ax                    ; 3:B298 jp neg_ax                          플레이어가 왼쪽이면 가속도 왼쪽으로

; ---- objA_upd_24   원본 3:B2AA  (원본 파일 72AAh)
; 타입 24h의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동과 가속은 공통 처리가 한다.
z_objA_upd_24:
    jmp z_objA_shootable_no_score   ; 3:B2AA jp objA_shootable_no_score         피격과 격파만 처리

; ---- boss3_control   원본 3:B2AD  (원본 파일 72ADh)
; 스테이지 3 보스(邪鬼)의 관리. 단계 구성은 boss1_control과 같다. 호출: boss_update의 분기표.
z_boss3_control:
    lda g_boss_step                 ; 3:B2AD ld a,(g_boss_step)
    dec a                           ; 3:B2B0 dec a                              단계 0이면 음수, 1이면 0
    beq z_L_B2C9                    ; 3:B2B1 jr z,L_B2C9                        단계 1: 격파 기다림
    bmi *+5                         ; 3:B2B3 jp p,boss_end_wait                 단계 2 이상: 폭발 뒤 대기
    jmp z_boss_end_wait
    ldx #$34                        ; 3:B2B6 ld c,034h                          짝 객체 타입 34h를 먼저 만든다
    stx zC0
    ldx #<$8030                     ; 3:B2B8 ld de,08030h                       위치 X = 80h, Y = 30h
    stx zE0
    ldx #>$8030
    stx zD0
    jsr z_object_a_alloc            ; 3:B2BB call object_a_alloc
    ldx #$1C                        ; 3:B2BE ld c,01ch                          보스 본체 타입 1Ch
    stx zC0
    ldx #<$8030                     ; 3:B2C0 ld de,08030h                       짝 객체와 같은 위치
    stx zE0
    ldx #>$8030
    stx zD0
    jsr z_object_a_alloc            ; 3:B2C3 call object_a_alloc
    jmp z_L_B098                    ; 3:B2C6 jp L_B098                          단계 +1

; 단계 1: 보스 3이 격파되면 영목, 점수, 폭발을 처리하고 다음 단계로 넘어간다.
z_L_B2C9:
    lda g_boss_dead                 ; 3:B2C9 ld a,(g_boss_dead)
                                    ; 3:B2CC and a
    bne r3_B2CD                     ; 3:B2CD ret z                              아직 살아 있으면 끝
    rts
r3_B2CD:
    jsr z_boss_drop_item            ; 3:B2CE call boss_drop_item                空의 영목(아이템 1Dh)
    ldx #<g_boss_defeated_bits      ; 3:B2D1 ld hl,g_boss_defeated_bits         격파한 보스 비트
    stx zL0
    ldx #>g_boss_defeated_bits
    stx zH0
    sax                             ; 3:B2D4 set 2,(hl)                         bit2 = 스테이지 3 보스 격파
    lda (zHL0)
    ora #$04
    sta (zHL0)
    sax
    ldx #<$0064                     ; 3:B2D6 ld hl,00064h                       점수 +100
    stx zL0
    stz zH0
    jsr z_add_score                 ; 3:B2D9 call add_score
    lda #$4F                        ; 3:B2DC ld a,04fh                          격파음 4Fh
    jsr sound_request_filtered      ; 3:B2DE call sound_request_filtered
    ldx #$06                        ; 3:B2E1 ld b,006h                          폭발 6개
    stx zB0
    ldx #<(d_tbl_boss3_explosions)  ; 3:B2E3 ld hl,tbl_boss3_explosions
    stx zL0
    ldx #>(d_tbl_boss3_explosions)
    stx zH0
    jsr z_boss_explode_at           ; 3:B2E6 call boss_explode_at
    jmp z_L_B098                    ; 3:B2E9 jp L_B098

; ---- objA_init_1C   원본 3:B2F8  (원본 파일 72F8h)
; 스테이지 3 보스 본체(타입 1Ch, 거대한 얼굴)의 초기화. 기본 HP는 30. 입력: IX = 객체.
; 끝에 닿았다는 표시 +18h는 여기서도 할당 루틴에서도 지우지 않는다. 옛 값이 남으면 첫 반전을 건너뛸 수 있다.
z_objA_init_1C:
    ldx #<(d_objA1C_box)            ; 3:B2F8 ld hl,objA1C_box
    stx zL0
    ldx #>(d_objA1C_box)
    stx zH0
    jsr z_obj_set_hitbox_kind3      ; 3:B2FB call obj_set_hitbox_kind3          등장이 끝날 때까지 판정 없음
    ldx #<(d_objA1C_param)          ; 3:B2FE ld hl,objA1C_param
    stx zL0
    ldx #>(d_objA1C_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:B301 call obj_load_motion_template      이동값과 등장 시간 64틱
    jsr z_boss_hp_carry_apply       ; 3:B304 call boss_hp_carry_apply           재도전이면 HP를 이어받는다
    ldy #$17                        ; 3:B307 ld (ix+017h),000h                  +17h: 물결의 반주기 번호 (짝수 = 하강, 홀수 = 상승)
    cla
    sta (zIX),y
    ldy #$16                        ; 3:B30B ld (ix+016h),034h                  +16h: 이동 시간 52틱
    lda #$34
    sta (zIX),y
    ldy #$68                        ; 3:B30F ld (ix+068h),001h                  +68h bit0 = 1: 앞 칸의 짝 객체에 좌표를 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair     ; 3:B313 jp boss_spawn_intro_pair           등장 장식 두 개

; ---- objA_upd_1C   원본 3:B325  (원본 파일 7325h)
; 보스 3 본체의 갱신. 상태 0 = 등장(B3CDh), 1 = 물결 모양으로 이동(여기), 2 = 멈춰서 발사(B3A0h). 입력: IX = 보스.
; 상태 1: 좌우로 4픽셀씩 가면서 Y는 14틱마다 표를 앞뒤로 번갈아 읽어 오르내린다. 52틱 뒤 발사 상태로 간다.
z_objA_upd_1C:
    jsr z_boss_body_damage          ; 3:B325 call boss_body_damage              피격색, HP 감소, 격파 기록
    lda g_boss_dead                 ; 3:B328 ld a,(g_boss_dead)
                                    ; 3:B32B and a                              여기서 지운 캐리를 B350h의 SBC까지 쓴다
    beq r3_B32C                     ; 3:B32C ret nz                             격파되었으면 끝
    rts
r3_B32C:
    jsr z_boss_hp_carry_publish     ; 3:B32D call boss_hp_carry_publish         재도전용으로 남은 HP를 기록
    ldy #$01                        ; 3:B330 ld b,(ix+001h)
    lda (zIX),y
    sta zB0
    dec zB0                         ; 3:B333 djnz L_B39E                        상태 1이 아니면 B39Eh로
    beq *+5
    jmp z_L_B39E
    ldy #$16                        ; 3:B335 dec (ix+016h)                      남은 이동 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    bne *+5                         ; 3:B338 jr z,L_B384                        다 되면 발사 상태로
    jmp z_L_B384
    ldy #$17                        ; 3:B33A ld a,(ix+017h)
    lda (zIX),y
    bit #$01                        ; 3:B33D bit 0,a                            반주기 번호의 짝홀 (플래그를 B345h까지 유지)
    php                             ; 3:B33F ld a,(ix+011h)                     +11h: 표 색인 0~13
    ldy #$11
    lda (zIX),y
    plp
    sta zE0                         ; 3:B342 ld e,a
    stz zD0                         ; 3:B343 ld d,000h
    bne z_L_B34D                    ; 3:B345 jr nz,L_B34D                       홀수면 표를 뒤에서부터
    ldx #<(d_tbl_boss3_wave_dy)     ; 3:B347 ld hl,tbl_boss3_wave_dy            짝수: 앞에서부터 읽어 내려간다
    stx zL0
    ldx #>(d_tbl_boss3_wave_dy)
    stx zH0
    clc                             ; 3:B34A add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    bra z_L_B352                    ; 3:B34B jr L_B352
z_L_B34D:
    ldx #<(d_tbl_boss3_wave_dy_last) ; 3:B34D ld hl,tbl_boss3_wave_dy_last       홀수: 마지막 항목에서 거꾸로 읽어 올라간다
    stx zL0
    ldx #>(d_tbl_boss3_wave_dy_last)
    stx zH0
    bcs n3_B350a                    ; 3:B350 sbc hl,de
    sec
    bra n3_B350b
n3_B350a: clc
n3_B350b:
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
z_L_B352:
    lda (zHL0)                      ; 3:B352 ld a,(hl)
    clc                             ; 3:B353 add a,030h                         기준 Y = 30h
    adc #$30
    ldy #$03                        ; 3:B355 ld (ix+003h),a                     Y는 속도가 아니라 표에서 직접 쓴다
    sta (zIX),y
    ldy #$05                        ; 3:B358 ld a,(ix+005h)
    lda (zIX),y
    clc                             ; 3:B35B add a,02bh
    adc #$2B
    cmp #$56                        ; 3:B35D cp 056h                            X가 2Bh 미만이거나 D5h 이상인가
    bcs z_L_B36F                    ; 3:B35F jr nc,L_B36F                       화면 안쪽이면 표시를 지우러
    ldy #$18                        ; 3:B361 ld a,(ix+018h)                     +18h: 이 끝에서 이미 방향을 바꿨는가
    lda (zIX),y
                                    ; 3:B364 and a
    bne z_L_B373                    ; 3:B365 jr nz,L_B373
    lda (zIX),y                     ; 3:B367 inc (ix+018h)                      끝에 있는 동안 한 번만 바꾼다
    inc a
    sta (zIX),y
    jsr z_neg_vx                    ; 3:B36A call neg_vx                        X 방향 반전
    bra z_L_B373                    ; 3:B36D jr L_B373

; 안쪽으로 돌아왔으면 끝 표시를 지우고, 물결의 색인을 한 칸 나아가게 한다.
z_L_B36F:
    ldy #$18                        ; 3:B36F ld (ix+018h),000h
    cla
    sta (zIX),y
z_L_B373:
    ldy #$11                        ; 3:B373 inc (ix+011h)                      표 색인 +1
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 3:B376 ld a,(ix+011h)
    cmp #$0E                        ; 3:B379 cp 00eh                            14틱 = 반주기
    bcs r3_B37B                     ; 3:B37B ret c
    rts
r3_B37B:
    cla                             ; 3:B37C ld (ix+011h),000h
    sta (zIX),y
    ldy #$17                        ; 3:B380 inc (ix+017h)                      다음 반주기는 반대 방향
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:B383 ret

; 이동 시간이 끝남: 멈추고 발사 상태(2)로 간다. 이때 +16h는 0이며 발사 카운터로 다시 쓰인다.
z_L_B384:
    cla                             ; 3:B384 xor a
    ldy #$01                        ; 3:B385 inc (ix+001h)                      상태 2로
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    ldy #$06                        ; 3:B388 ld (ix+006h),a                     좌표 이동 정지
    sta (zIX),y
    ldy #$10                        ; 3:B38B ld (ix+010h),032h                  그림 32h (발사 자세)
    lda #$32
    sta (zIX),y
    rts                             ; 3:B38F ret

; 상태 2: 64틱 동안 멈춰서 16틱마다 타입 29h를 하나씩, 모두 4발 쏜다. 끝나면 상태 1로 돌아간다.
z_L_B39E:
    dec zB0                         ; 3:B39E djnz L_B3CD                        상태 0이면 등장 처리로
    bne z_L_B3CD
    ldy #$16                        ; 3:B3A0 ld a,(ix+016h)                     +16h: 발사 카운터 0~3Fh
    lda (zIX),y
    and #$0F                        ; 3:B3A3 and 00fh                           16틱마다 Z (B3AFh까지 유지)
    php                             ; 3:B3A5 ld d,(ix+005h)                     보스의 X
    ldy #$05
    lda (zIX),y
    sta zD0
    plp

; ---- L_B3A8   원본 3:B3A8  (원본 파일 73A8h)
; 상태 2의 이어지는 부분. 따로 불리는 입구가 아니라 바로 위에서 이어진다. 입력: Z = 이번 틱에 쏨, D = X.
    php                             ; 3:B3A8 ld e,(ix+003h)                     보스의 Y
    ldy #$03
    lda (zIX),y
    sta zE0
    plp
    php                             ; 3:B3AB ld c,029h                          부메랑처럼 보이는 탄 (타입 29h)
    ldx #$29
    stx zC0
    plp
    php                             ; 3:B3AD push ix
    ply
    ldx zIX+1
    phx
    ldx zIX
    phx
    phy
    plp
    bne r3_B3AF                     ; 3:B3AF call z,object_a_alloc              16틱마다 한 번만
    jsr z_object_a_alloc
r3_B3AF:
    plx                             ; 3:B3B2 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$16                        ; 3:B3B4 inc (ix+016h)
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 3:B3B7 ld a,(ix+016h)
    cmp #$40                        ; 3:B3BA cp 040h                            64틱이 지났는가
    bcs r3_B3BC                     ; 3:B3BC ret c
    rts
r3_B3BC:
    ldy #$01                        ; 3:B3BD dec (ix+001h)                      상태 1로
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$06                        ; 3:B3C0 ld (ix+006h),001h                  이동 다시 시작
    lda #$01
    sta (zIX),y
    ldy #$10                        ; 3:B3C4 ld (ix+010h),031h                  그림 31h (평소 모습)
    lda #$31
    sta (zIX),y
    ldy #$16                        ; 3:B3C8 ld (ix+016h),034h                  이동 시간 52틱
    lda #$34
    sta (zIX),y
    rts                             ; 3:B3CC ret

; 상태 0: 등장 점멸이 끝나면 판정과 이동을 켠다. 상태 번호는 boss_appear_blink가 1로 올린다.
z_L_B3CD:
    jsr z_boss_appear_blink         ; 3:B3CD call boss_appear_blink
    bne r3_B3D0                     ; 3:B3D0 ret z                              Z = 아직 등장 중
    rts
r3_B3D0:
    ldy #$74                        ; 3:B3D1 ld (ix+074h),000h                  +74h = 0: 플레이어와 탄 모두 판정
    cla
    sta (zIX),y
    ldy #$06                        ; 3:B3D5 ld (ix+006h),001h                  이동 시작
    lda #$01
    sta (zIX),y
    rts                             ; 3:B3D9 ret

; ---- objA_init_29   원본 3:B3DA  (원본 파일 73DAh)
; 객체 A 타입 29h 초기화: 스테이지 3 보스 邪鬼가 던지는 부메랑 (붉은 소용돌이 모양).
; 입력: IX = 새 객체. 플레이어 쪽으로 출발하도록 속도와 가속도의 좌우를 정한다.
; 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_29:
    lda g_snd_ch0_id                ; 3:B3DA ld a,(g_snd_ch0_id)                채널 0에 재생 중인 소리가 있을 때만 효과음을 낸다
                                    ; 3:B3DD or a
    beq z_L_B3E5                    ; 3:B3DE jr z,L_B3E5
    lda #$2A                        ; 3:B3E0 ld a,02ah                          2Ah = 부메랑을 던지는 효과음
    jsr sound_request_filtered      ; 3:B3E2 call sound_request_filtered
z_L_B3E5:
    ldx #<(d_objA29_box)            ; 3:B3E5 ld hl,objA29_box                   판정 상자 {dy, dx, 높이, 폭}
    stx zL0
    ldx #>(d_objA29_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:B3E8 call obj_set_hitbox                상자를 +70h에 복사하고 +74h = 0 (탄·플레이어 모두 판정)
    ldx #<(d_objA29_param)          ; 3:B3EB ld hl,objA29_param                 왼쪽으로 던지는 값으로 된 초기값
    stx zL0
    ldx #>(d_objA29_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:B3EE call obj_load_motion_template      11바이트를 +07h~+11h에 복사
    lda g_player_x                  ; 3:B3F1 ld a,(g_player_x)
    ldy #$05                        ; 3:B3F4 ld c,(ix+005h)                     +5 = 부메랑의 X
    sax
    lda (zIX),y
    sta zC0
    sax
    cmp zC0                         ; 3:B3F7 cp c                               carry = 플레이어가 왼쪽에 있음
    ldy #$16                        ; 3:B3F8 ld (ix+016h),000h                  +16h = 0: 왼쪽으로 던짐 (ld는 플래그를 바꾸지 않음)
    sax
    cla
    sta (zIX),y
    sax
    bcs r3_B3FC                     ; 3:B3FC ret c                              왼쪽이면 초기값 그대로 쓴다
    rts
r3_B3FC:
    lda #$01                        ; 3:B3FD ld (ix+016h),001h                  +16h = 1: 오른쪽으로 던짐
    sta (zIX),y
    jsr z_neg_vx                    ; 3:B401 call neg_vx                        X 속도를 반대로
    jmp z_neg_ax                    ; 3:B404 jp neg_ax                          X 가속도도 반대로 하고 돌아감

; ---- objA_upd_29   원본 3:B416  (원본 파일 7416h)
; 객체 A 타입 29h 갱신: 邪鬼의 부메랑. 타이머가 끝날 때마다 가로 가속도를 뒤집어 좌우로 오가게 한다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; 다음 반전까지의 시간은 플레이어가 어느 쪽에 있는지에 따라 15h 또는 19h틱이다.
; 첫 호출에서 객체가 지워져도 돌아와 나머지 코드를 계속 실행한다 (지운 칸의 값만 바뀜).
z_objA_upd_29:
    jsr z_objA_shootable_no_score   ; 3:B416 call objA_shootable_no_score       맞았으면 HP를 줄이고, 0이 되면 지운다 (점수 없음)
    ldy #$11                        ; 3:B419 dec (ix+011h)                      +11h = 다음 반전까지의 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B41C                     ; 3:B41C ret nz
    rts
r3_B41C:
    ldy #$16                        ; 3:B41D ld a,(ix+016h)                     +16h = 처음 던진 방향 (0 왼쪽, 1 오른쪽)
    lda (zIX),y
                                    ; 3:B420 and a                              이 플래그를 B427h에서 쓴다
    php                             ; 3:B421 ld a,(g_player_x)
    lda g_player_x
    plp
    php                             ; 3:B424 ld c,(ix+005h)
    ldy #$05
    sax
    lda (zIX),y
    sta zC0
    sax
    plp
    beq z_L_B435                    ; 3:B427 jr z,L_B435                        왼쪽으로 던진 것
    cmp zC0                         ; 3:B429 cp c                               carry = 플레이어가 부메랑의 왼쪽
    lda #$15                        ; 3:B42A ld a,015h                          오른쪽으로 던졌고 플레이어가 왼쪽: 15h틱
    bcc z_L_B430                    ; 3:B42C jr c,L_B430
    lda #$19                        ; 3:B42E ld a,019h                          플레이어가 오른쪽이거나 같은 X: 19h틱
z_L_B430:
    ldy #$11                        ; 3:B430 ld (ix+011h),a                     다음 반전까지의 시간
    sta (zIX),y
    bra z_L_B43F                    ; 3:B433 jr L_B43F
z_L_B435:
    cmp zC0                         ; 3:B435 cp c                               carry = 플레이어가 부메랑의 왼쪽
    lda #$19                        ; 3:B436 ld a,019h                          왼쪽으로 던졌고 플레이어가 왼쪽: 19h틱
    bcc z_L_B43C                    ; 3:B438 jr c,L_B43C
    lda #$15                        ; 3:B43A ld a,015h                          플레이어가 오른쪽이거나 같은 X: 15h틱
z_L_B43C:
    ldy #$11                        ; 3:B43C ld (ix+011h),a                     다음 반전까지의 시간
    sta (zIX),y
z_L_B43F:
    jsr z_obj_apply_accel           ; 3:B43F call obj_apply_accel               뒤집기 전의 가속도를 한 번 더 더한다
    jmp z_neg_ax                    ; 3:B442 jp neg_ax                          가로 가속도의 방향을 뒤집음

; ---- boss2_control   원본 3:B445  (원본 파일 7445h)
; 스테이지 2 보스 凶鬼전의 진행 관리. boss_update가 g_D400 = 2일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 대기(boss_end_wait).
z_boss2_control:
    lda g_boss_step                 ; 3:B445 ld a,(g_boss_step)
    dec a                           ; 3:B448 dec a
    beq z_L_B461                    ; 3:B449 jr z,L_B461                        단계 1: 격파 확인
    bmi *+5                         ; 3:B44B jp p,boss_end_wait                 단계 2 이상: 폭발이 끝나기를 기다림
    jmp z_boss_end_wait
    ldx #$35                        ; 3:B44E ld c,035h                          35h = 凶鬼의 접촉 판정용 보조 객체. 본체보다 먼저 만들어 앞 칸을 차지하게 한다
    stx zC0
    ldx #<$8030                     ; 3:B450 ld de,08030h                       만들 자리: X 80h, Y 30h
    stx zE0
    ldx #>$8030
    stx zD0
    jsr z_object_a_alloc            ; 3:B453 call object_a_alloc
    ldx #$1D                        ; 3:B456 ld c,01dh                          1Dh = 凶鬼 본체
    stx zC0
    ldx #<$8030                     ; 3:B458 ld de,08030h                       보조 객체와 같은 자리
    stx zE0
    ldx #>$8030
    stx zD0
    jsr z_object_a_alloc            ; 3:B45B call object_a_alloc
    jmp z_L_B098                    ; 3:B45E jp L_B098                          g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 보상을 주고 폭발을 만든 뒤 다음 단계로 간다.
z_L_B461:
    lda g_boss_dead                 ; 3:B461 ld a,(g_boss_dead)
                                    ; 3:B464 and a                              아직 살아 있으면 끝
    bne r3_B465                     ; 3:B465 ret z
    rts
r3_B465:
    jsr z_boss_drop_item            ; 3:B466 call boss_drop_item                이 스테이지의 영목을 이미 갖고 있지 않으면 떨어뜨린다
    ldx #<g_boss_defeated_bits      ; 3:B469 ld hl,g_boss_defeated_bits
    stx zL0
    ldx #>g_boss_defeated_bits
    stx zH0
    sax                             ; 3:B46C set 1,(hl)                         bit1 = 보스 2 격파
    lda (zHL0)
    ora #$02
    sta (zHL0)
    sax
    ldx #<$0064                     ; 3:B46E ld hl,00064h                       점수 64h(100)
    stx zL0
    stz zH0
    jsr z_add_score                 ; 3:B471 call add_score
    lda #$4F                        ; 3:B474 ld a,04fh                          4Fh = 보스 격파음
    jsr sound_request_filtered      ; 3:B476 call sound_request_filtered
    ldx #<(d_tbl_boss2_explosions)  ; 3:B479 ld hl,tbl_boss2_explosions         폭발 위치 표
    stx zL0
    ldx #>(d_tbl_boss2_explosions)
    stx zH0
    ldx #$06                        ; 3:B47C ld b,006h                          폭발 6개
    stx zB0
    jsr z_boss_explode_at           ; 3:B47E call boss_explode_at               객체 A를 모두 지우고, 죽은 자리 둘레에 폭발을 만든다
    jmp z_L_B098                    ; 3:B481 jp L_B098                          g_boss_step을 1 올리고 끝

; ---- objA_init_1D   원본 3:B490  (원본 파일 7490h)
; 객체 A 타입 1Dh 초기화: 스테이지 2 보스 凶鬼 본체 (주황색의 땅딸막한 괴물).
; 입력: IX = 새 객체. 플레이어 쪽으로 수평 이동하도록 속도를 정한다. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_1D:
    ldx #<(d_objA1D_box)            ; 3:B490 ld hl,objA1D_box
    stx zL0
    ldx #>(d_objA1D_box)
    stx zH0
    jsr z_obj_set_hitbox_kind3      ; 3:B493 call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    jsr z_boss_hp_carry_apply       ; 3:B496 call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    ldy #$11                        ; 3:B499 ld (ix+011h),040h                  +11h = 등장 연출 40h틱
    lda #$40
    sta (zIX),y
    ldy #$10                        ; 3:B49D ld (ix+010h),034h                  +10h = 모양 34h
    lda #$34
    sta (zIX),y
    ldy #$68                        ; 3:B4A1 ld (ix+068h),001h                  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 35h)에 복사
    lda #$01
    sta (zIX),y
    lda g_player_x                  ; 3:B4A5 ld a,(g_player_x)
    ldy #$05                        ; 3:B4A8 sub (ix+005h)                      carry = 플레이어가 왼쪽
    sec
    sbc (zIX),y
    stz zE0                         ; 3:B4AB ld de,00300h                       오른쪽으로 3.0
    ldx #>$0300
    stx zD0
    bcs z_L_B4B3                    ; 3:B4AE jr nc,L_B4B3
    ldx #<$FD00                     ; 3:B4B0 ld de,0fd00h                       왼쪽으로 -3.0
    stx zE0
    ldx #>$FD00
    stx zD0
z_L_B4B3:
    jsr z_set_vx                    ; 3:B4B3 call set_vx                        +9 = X 속도 (등장이 끝난 뒤에 쓰임)
    stz zE0                         ; 3:B4B6 ld de,00000h                       세로로는 움직이지 않음
    stz zD0
    jsr z_set_vy                    ; 3:B4B9 call set_vy
    jmp z_boss_spawn_intro_pair     ; 3:B4BC jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; ---- objA_upd_1D   원본 3:B4C3  (원본 파일 74C3h)
; 객체 A 타입 1Dh 갱신: 스테이지 2 보스 凶鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; +1(상태): 0 = 점멸하며 등장, 1 = 좌우 왕복하며 공격, 2 = 폭탄을 던지고 잠깐 멈춤.
z_objA_upd_1D:
    jsr z_boss_body_damage          ; 3:B4C3 call boss_body_damage              탄에 맞았으면 HP를 줄이고 죽음을 판정한다
    lda g_boss_dead                 ; 3:B4C6 ld a,(g_boss_dead)
                                    ; 3:B4C9 and a
    beq r3_B4CA                     ; 3:B4CA ret nz                             죽었으면 뒷일은 boss2_control이 맡는다
    rts
r3_B4CA:
    jsr z_boss_hp_carry_publish     ; 3:B4CB call boss_hp_carry_publish         현재 HP를 g_boss_hp_now에 기록
    ldy #$01                        ; 3:B4CE ld a,(ix+001h)                     +1 = 상태
    lda (zIX),y
    dec a                           ; 3:B4D1 dec a
    beq z_L_B4EF                    ; 3:B4D2 jr z,L_B4EF                        상태 1
    bpl z_L_B515                    ; 3:B4D4 jp p,L_B515                        상태 2
    jsr z_boss_appear_blink         ; 3:B4D7 call boss_appear_blink             상태 0: 점멸. 끝나면 상태를 1로 올린다
    bne r3_B4DA                     ; 3:B4DA ret z                              zero = 아직 등장 중
    rts
r3_B4DA:
    ldy #$06                        ; 3:B4DB ld (ix+006h),001h                  +6 bit0 = 1: 이동 시작
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 3:B4DF ld (ix+011h),040h                  +11h = 첫 방향 전환까지 40h틱
    lda #$40
    sta (zIX),y
    cla                             ; 3:B4E3 xor a
    ldy #$16                        ; 3:B4E4 ld (ix+016h),a                     +16h = 공격 단계 0
    sta (zIX),y
    ldy #$17                        ; 3:B4E7 ld (ix+017h),020h                  +17h = 첫 공격까지 20h틱
    sax
    lda #$20
    sta (zIX),y
    sax
    ldy #$74                        ; 3:B4EB ld (ix+074h),a                     +74h = 0: 충돌 판정을 켬
    sta (zIX),y
    rts                             ; 3:B4EE ret

; 상태 1: 좌우로 오가며 공격 단계를 진행한다. 무작위 간격으로 방향을 바꾼다.
z_L_B4EF:
    ldx #<$3308                     ; 3:B4EF ld bc,03308h                       모양 33h/34h를 8틱마다 번갈아
    stx zC0
    ldx #>$3308
    stx zB0
    jsr z_anim_two_frames           ; 3:B4F2 call anim_two_frames
    jsr z_boss2_attack_substate     ; 3:B4F5 call boss2_attack_substate         낙하탄과 폭탄 공격
    ldy #$11                        ; 3:B4F8 dec (ix+011h)                      방향 전환 타이머. 상태 2로 막 넘어간 틱에도 실행되어 8이 7이 된다
    lda (zIX),y
    dec a
    sta (zIX),y
    bne z_L_B50B                    ; 3:B4FB jr nz,L_B50B
    jsr z_neg_vx                    ; 3:B4FD call neg_vx                        반대 방향으로
    jsr z_rnd                       ; 3:B500 call rnd
    and #$0F                        ; 3:B503 and 00fh                           난수 0~0Fh
    asl a                           ; 3:B505 add a,a
    clc                             ; 3:B506 add a,040h                         다음 전환까지 40h~5Eh틱 (짝수)
    adc #$40
    ldy #$11                        ; 3:B508 ld (ix+011h),a
    sta (zIX),y
z_L_B50B:
    ldx #<$DA26                     ; 3:B50B ld bc,0da26h                       X가 DAh 이상이면 왼쪽으로, 26h 미만이면 오른쪽으로
    stx zC0
    ldx #>$DA26
    stx zB0
    stz zE0                         ; 3:B50E ld de,00300h                       튕긴 뒤의 속력 3.0
    ldx #>$0300
    stx zD0
    jsr z_bounce_x_between          ; 3:B511 call bounce_x_between
    rts                             ; 3:B514 ret

; 상태 2: 폭탄을 던진 뒤의 정지. 시간이 끝나면 상태 1로 돌아간다.
z_L_B515:
    ldy #$11                        ; 3:B515 dec (ix+011h)                      +11h = 정지 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B518                     ; 3:B518 ret nz
    rts
r3_B518:
    ldy #$01                        ; 3:B519 dec (ix+001h)                      상태 1로
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$06                        ; 3:B51C ld (ix+006h),001h                  다시 이동 시작
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 3:B520 ld (ix+011h),040h                  방향 전환까지 40h틱
    lda #$40
    sta (zIX),y
    ldy #$16                        ; 3:B524 ld (ix+016h),000h                  공격 단계를 처음(대기)으로
    cla
    sta (zIX),y
    jsr z_rnd                       ; 3:B528 call rnd
    and #$0F                        ; 3:B52B and 00fh                           난수 0~0Fh
    asl a                           ; 3:B52D add a,a
    clc                             ; 3:B52E add a,020h                         다음 공격까지 20h~3Eh틱 (짝수)
    adc #$20
    ldy #$17                        ; 3:B530 ld (ix+017h),a                     +17h = 공격 대기 시간
    sta (zIX),y
    rts                             ; 3:B533 ret

; ---- objA_init_22   원본 3:B5AC  (원본 파일 75ACh)
; 객체 A 타입 22h 초기화: 凶鬼의 낙하탄 (단검 모양). 속도 5.0으로 곧게 떨어진다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_22:
    ldx #<(d_objA22_box)            ; 3:B5AC ld hl,objA22_box
    stx zL0
    ldx #>(d_objA22_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:B5AF call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:B5B2 ld (ix+010h),03fh                  +10h = 모양 3Fh
    sax
    lda #$3F
    sta (zIX),y
    sax
    stz zE0                         ; 3:B5B6 ld de,00500h                       아래로 5.0
    ldx #>$0500
    stx zD0
    jsr z_set_vy                    ; 3:B5B9 call set_vy
    stz zE0                         ; 3:B5BC ld de,00000h                       가로로는 움직이지 않음
    stz zD0
    jmp z_set_vx                    ; 3:B5BF jp set_vx

; ---- objA_init_23   원본 3:B5C6  (원본 파일 75C6h)
; 객체 A 타입 23h 초기화: 凶鬼의 둥근 폭탄. 보스에서 플레이어 쪽으로 10h만큼 옆에서 출발한다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_23:
    ldx #<(d_objA23_box)            ; 3:B5C6 ld hl,objA23_box
    stx zL0
    ldx #>(d_objA23_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:B5C9 call obj_set_hitbox
    ldx #<(d_objA23_param)          ; 3:B5CC ld hl,objA23_param                 오른쪽으로 던지는 값으로 된 초기값
    stx zL0
    ldx #>(d_objA23_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:B5CF call obj_load_motion_template      11바이트를 +07h~+11h에 복사
    jsr z_cmp_player_x              ; 3:B5D2 call cmp_player_x                  carry = 플레이어가 왼쪽
    ldy #$05                        ; 3:B5D5 ld a,(ix+005h)                     ld는 플래그를 바꾸지 않아 B5DAh까지 carry가 남는다
    lda (zIX),y
    ldx #$10                        ; 3:B5D8 ld b,010h                          오른쪽으로 10h
    stx zB0
    bcc z_L_B5DE                    ; 3:B5DA jr nc,L_B5DE
    ldx #$F0                        ; 3:B5DC ld b,0f0h                          왼쪽으로 10h
    stx zB0
z_L_B5DE:
    clc                             ; 3:B5DE add a,b
    adc zB0
    ldy #$05                        ; 3:B5DF ld (ix+005h),a                     +5 = 출발 X
    sta (zIX),y
    tst #$80,zB0                    ; 3:B5E2 bit 7,b                            bit7 = 1: 왼쪽으로 던짐
    bne r3_B5E4                     ; 3:B5E4 ret z                              오른쪽이면 초기값 그대로
    rts
r3_B5E4:
    jsr z_neg_vx                    ; 3:B5E5 call neg_vx                        왼쪽이면 속도와 가속도를 모두 반대로
    jmp z_neg_ax                    ; 3:B5E8 jp neg_ax

; ---- objA_upd_22   원본 3:B5FA  (원본 파일 75FAh)
; 객체 A 타입 22h 갱신: 凶鬼의 낙하탄. 피격 처리만 하고, 이동은 객체 A 공통 갱신이 맡는다.
; 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_22:
    jmp z_objA_shootable_no_score   ; 3:B5FA jp objA_shootable_no_score         맞으면 HP를 줄이고 0이 되면 지운다 (점수 없음)

; ---- objA_upd_23   원본 3:B5FD  (원본 파일 75FDh)
; 객체 A 타입 23h 갱신: 凶鬼의 폭탄. 28h틱 날아가고 3Ch틱 멈춘 뒤 8방향으로 터진다.
; 입력: IX = 객체. 탄에 맞거나 플레이어에 닿으면 바로 터진다. 호출: 뱅크 1 tbl_obj_a_update.
; 마지막에는 바로 아래 burst_8way로 이어진다.
z_objA_upd_23:
    ldy #$13                        ; 3:B5FD ld a,(ix+013h)                     +13h = 이번 틱의 피격 표시 (탄 또는 플레이어 접촉)
    lda (zIX),y
                                    ; 3:B600 and a
    cla                             ; 3:B601 ld (ix+013h),000h                  표시를 지움 (플래그는 그대로)
    sta (zIX),y
    beq *+5                         ; 3:B605 jr nz,burst_8way                   맞았으면 바로 폭발
    jmp z_burst_8way
    ldy #$01                        ; 3:B607 ld a,(ix+001h)
    lda (zIX),y
    dec a                           ; 3:B60A dec a
    beq z_L_B61D                    ; 3:B60B jr z,L_B61D                        상태 1: 멈춘 채 폭발을 기다림
    ldy #$11                        ; 3:B60D dec (ix+011h)                      상태 0: 날아가는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B610                     ; 3:B610 ret nz
    rts
r3_B610:
    ldy #$01                        ; 3:B611 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:B614 ld (ix+006h),000h                  +6 = 0: 그 자리에 멈춤
    cla
    sta (zIX),y
    ldy #$11                        ; 3:B618 ld (ix+011h),03ch                  폭발까지 3Ch틱
    lda #$3C
    sta (zIX),y
    rts                             ; 3:B61C ret
z_L_B61D:
    ldy #$11                        ; 3:B61D dec (ix+011h)                      폭발까지 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B620                     ; 3:B620 ret nz
    rts
r3_B620:
    lda #$0A                        ; 3:B621 ld (ix+011h),00ah                  적 탄 칸이 모자라 터지지 못하면 0Ah틱 뒤에 다시 시도
    sta (zIX),y
    jmp z_burst_8way

; ---- boss4_control   원본 3:B690  (원본 파일 7690h)
; 스테이지 4 보스 狂鬼전의 진행 관리. boss_update가 g_D400 = 4일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 대기(boss_end_wait).
z_boss4_control:
    lda g_boss_step                 ; 3:B690 ld a,(g_boss_step)
    dec a                           ; 3:B693 dec a
    beq z_L_B6AC                    ; 3:B694 jr z,L_B6AC                        단계 1: 격파 확인
    bmi *+5                         ; 3:B696 jp p,boss_end_wait                 단계 2 이상: 폭발이 끝나기를 기다림
    jmp z_boss_end_wait
    ldx #$36                        ; 3:B699 ld c,036h                          36h = 狂鬼의 접촉 판정용 보조 객체 (본체의 앞 칸)
    stx zC0
    ldx #<$8046                     ; 3:B69B ld de,08046h                       만들 자리: X 80h, Y 46h
    stx zE0
    ldx #>$8046
    stx zD0
    jsr z_object_a_alloc            ; 3:B69E call object_a_alloc
    ldx #$1E                        ; 3:B6A1 ld c,01eh                          1Eh = 狂鬼 본체
    stx zC0
    ldx #<$8046                     ; 3:B6A3 ld de,08046h
    stx zE0
    ldx #>$8046
    stx zD0
    jsr z_object_a_alloc            ; 3:B6A6 call object_a_alloc
    jmp z_L_B098                    ; 3:B6A9 jp L_B098                          g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 보상을 주고 폭발을 만든 뒤 다음 단계로 간다.
z_L_B6AC:
    lda g_boss_dead                 ; 3:B6AC ld a,(g_boss_dead)
                                    ; 3:B6AF and a
    bne r3_B6B0                     ; 3:B6B0 ret z                              아직 살아 있으면 끝
    rts
r3_B6B0:
    jsr z_boss_drop_item            ; 3:B6B1 call boss_drop_item                이 스테이지의 영목을 이미 갖고 있지 않으면 떨어뜨린다
    ldx #<g_boss_defeated_bits      ; 3:B6B4 ld hl,g_boss_defeated_bits
    stx zL0
    ldx #>g_boss_defeated_bits
    stx zH0
    sax                             ; 3:B6B7 set 3,(hl)                         bit3 = 보스 4 격파
    lda (zHL0)
    ora #$08
    sta (zHL0)
    sax
    ldx #<$0064                     ; 3:B6B9 ld hl,00064h                       점수 64h(100)
    stx zL0
    stz zH0
    jsr z_add_score                 ; 3:B6BC call add_score
    lda #$4F                        ; 3:B6BF ld a,04fh                          4Fh = 보스 격파음
    jsr sound_request_filtered      ; 3:B6C1 call sound_request_filtered
    ldx #<(d_tbl_boss45_explosions) ; 3:B6C4 ld hl,tbl_boss45_explosions
    stx zL0
    ldx #>(d_tbl_boss45_explosions)
    stx zH0
    ldx #$08                        ; 3:B6C7 ld b,008h                          폭발 8개
    stx zB0
    jsr z_boss_explode_at           ; 3:B6C9 call boss_explode_at               객체 A를 모두 지우고 폭발을 만든다
    lda #$08                        ; 3:B6CC ld a,008h                          색 8번
    ldx #<$4404                     ; 3:B6CE ld de,04404h                       D = 빨강 4·파랑 4, E = 초록 4 (회색)
    stx zE0
    ldx #>$4404
    stx zD0
    jsr palette_set                 ; 3:B6D1 call palette_set                   피격 점멸로 흰색일 수 있는 색 8만 다시 정한다
    jmp z_L_B098                    ; 3:B6D4 jp L_B098                          g_boss_step을 1 올리고 끝

; ---- objA_init_1E   원본 3:B6E7  (원본 파일 76E7h)
; 객체 A 타입 1Eh 초기화: 스테이지 4 보스 狂鬼 본체 (큰 낫을 든 황갈색 무사).
; 스프라이트가 아니라 32x48 그림을 배경에 복사해 그린다. 나타날 자리의 배경을 먼저 저장한다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_1E:
    ldx #<(d_objA1E_box)            ; 3:B6E7 ld hl,objA1E_box
    stx zL0
    ldx #>(d_objA1E_box)
    stx zH0
    jsr z_obj_set_hitbox_kind3      ; 3:B6EA call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    jsr z_boss_hp_carry_apply       ; 3:B6ED call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    cla                             ; 3:B6F0 xor a
    ldy #$06                        ; 3:B6F1 ld (ix+006h),a                     +6 = 0: 속도로 움직이지 않음 (순간이동만 함)
    sta (zIX),y
    ldy #$10                        ; 3:B6F4 ld (ix+010h),037h                  +10h = 모양 37h (이 타입은 스프라이트 수가 0)
    sax
    lda #$37
    sta (zIX),y
    sax
    ldy #$11                        ; 3:B6F8 ld (ix+011h),040h                  +11h = 등장 연출 40h틱
    sax
    lda #$40
    sta (zIX),y
    sax
    ldy #$16                        ; 3:B6FC ld (ix+016h),a                     +16h = 위치 번호 0
    sta (zIX),y
    inc a                           ; 3:B6FF inc a
    ldy #$68                        ; 3:B700 ld (ix+068h),a                     +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 36h)에 복사
    sta (zIX),y
    sta g_boss_appearing            ; 3:B703 ld (g_boss_appearing),a            등장 중 표시. 보조 객체의 접촉 판정이 꺼진다
    jsr z_boss4_save_bg             ; 3:B706 call boss4_save_bg                 나타날 자리의 배경을 저장
    jmp z_boss_spawn_intro_pair     ; 3:B709 jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; ---- objA_upd_1E   원본 3:B710  (원본 파일 7710h)
; 객체 A 타입 1Eh 갱신: 스테이지 4 보스 狂鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; 다른 보스와 달리 죽은 틱에도 돌아가지 않고 상태 처리를 계속한다.
; 상태 0 점멸 등장, 1 대기 뒤 발사, 2 대기 뒤 사라짐, 3 다음 자리로 이동, 4 다시 나타남.
z_objA_upd_1E:
    jsr z_boss4_palette_flash       ; 3:B710 call boss4_palette_flash           피격 표시(+13h)가 지워지기 전에 색을 정한다
    jsr z_boss_body_damage          ; 3:B713 call boss_body_damage              탄에 맞았으면 HP를 줄이고 죽음을 판정한다
    lda g_boss_dead                 ; 3:B716 ld a,(g_boss_dead)                 이번 틱에 죽었는가
                                    ; 3:B719 and a
    beq z_L_B71F                    ; 3:B71A jr z,L_B71F                        살아 있음
    jsr z_boss4_restore_bg          ; 3:B71C call boss4_restore_bg              죽었으면 배경을 되돌려 보스 그림을 지운다
z_L_B71F:
    jsr z_boss_hp_carry_publish     ; 3:B71F call boss_hp_carry_publish         현재 HP를 g_boss_hp_now에 기록
    ldy #$01                        ; 3:B722 ld a,(ix+001h)                     +1 = 상태 (0~4)
    lda (zIX),y
    asl a                           ; 3:B725 call jump_inline_table             뒤따르는 표로 분기. 돌아오지 않음
    tax
    jmp (t_3_B725,x)

; ---- boss4_st0_blink_in   원본 3:B732  (원본 파일 7732h)
; 상태 0: 배경과 보스 그림을 번갈아 그려 깜박이며 나타난다. 입력: IX = 보스.
z_boss4_st0_blink_in:
    ldy #$11                        ; 3:B732 dec (ix+011h)                      +11h = 남은 등장 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq z_L_B741                    ; 3:B735 jr z,L_B741
    lda (zIX),y                     ; 3:B737 bit 1,(ix+011h)                    2틱마다 바뀌는 비트
    and #$02
    beq *+5                         ; 3:B73B jp nz,boss4_restore_bg             배경만 보이게 그린다
    jmp z_boss4_restore_bg
    jmp z_boss4_draw_body           ; 3:B73E jp boss4_draw_body                 보스 그림을 그린다
z_L_B741:
    ldy #$01                        ; 3:B741 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 3:B744 ld (ix+011h),018h                  발사까지 18h틱
    lda #$18
    sta (zIX),y
    cla                             ; 3:B748 xor a
    ldy #$74                        ; 3:B749 ld (ix+074h),a                     +74h = 0: 충돌 판정을 켬
    sta (zIX),y
    sta g_boss_appearing            ; 3:B74C ld (g_boss_appearing),a            등장 끝. 보조 객체의 접촉 판정도 켜진다
    jmp z_boss4_draw_body           ; 3:B74F jp boss4_draw_body                 보스 그림을 남긴다

; ---- boss4_st1_wait_then_fire   원본 3:B752  (원본 파일 7752h)
; 상태 1: 18h틱 기다렸다가 7방향 탄을 쏘고 상태 2로 간다.
z_boss4_st1_wait_then_fire:
    ldy #$11                        ; 3:B752 dec (ix+011h)                      +11h = 발사까지 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B755                     ; 3:B755 ret nz
    rts
r3_B755:
    ldy #$01                        ; 3:B756 inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 3:B759 ld (ix+011h),018h                  사라질 때까지 18h틱
    lda #$18
    sta (zIX),y
    jmp z_boss4_fire_spread         ; 3:B75D jp boss4_fire_spread

; ---- boss4_st2_wait_then_vanish   원본 3:B760  (원본 파일 7760h)
; 상태 2: 18h틱 기다렸다가 배경을 되돌려 사라지고 상태 3으로 간다.
z_boss4_st2_wait_then_vanish:
    ldy #$11                        ; 3:B760 dec (ix+011h)                      +11h = 사라질 때까지 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B763                     ; 3:B763 ret nz
    rts
r3_B763:
    ldy #$01                        ; 3:B764 inc (ix+001h)                      상태 3으로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 3:B767 ld (ix+011h),030h                  숨어 있는 시간 30h틱
    lda #$30
    sta (zIX),y
    ldy #$74                        ; 3:B76B ld (ix+074h),003h                  +74h = 3: 충돌 판정을 끔
    lda #$03
    sta (zIX),y
    lda #$01                        ; 3:B76F ld a,001h
    sta g_boss_appearing            ; 3:B771 ld (g_boss_appearing),a            보조 객체의 접촉 판정도 끔
    jmp z_boss4_restore_bg          ; 3:B774 jr boss4_restore_bg                저장한 배경으로 덮어 지움

; ---- boss4_st3_relocate   원본 3:B776  (원본 파일 7776h)
; 상태 3: 숨은 시간이 끝나면 다음 위치 번호의 좌표로 옮기고 그 자리의 배경을 저장한다.
; 위치는 1, 2, … 9 차례로 돌고 다시 1로 간다. 상태 4는 다음 틱에 실행된다.
z_boss4_st3_relocate:
    ldy #$11                        ; 3:B776 dec (ix+011h)                      +11h = 숨어 있는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B779                     ; 3:B779 ret nz
    rts
r3_B779:
    ldy #$01                        ; 3:B77A inc (ix+001h)                      상태 4로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$16                        ; 3:B77D inc (ix+016h)                      +16h = 다음 위치 번호
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 3:B780 ld a,(ix+016h)
    cmp #$09                        ; 3:B783 cp 009h                            carry = 아직 1~8
    bcc z_L_B78B                    ; 3:B785 jr c,L_B78B
    sax                             ; 3:B787 ld (ix+016h),000h                  9가 되면 0으로. A에는 9가 남아 이번에는 9번 위치를 쓴다
    cla
    sta (zIX),y
    sax
z_L_B78B:
    asl a                           ; 3:B78B add a,a                            항목 하나가 2바이트
; [이식] 표 기준을 명령의 피연산자 주소 대신 표 이름으로 적었다. 항목 0은 읽히지 않는다.
;        원본 3:B78C~B78E: ld hl,L_B79B+1
    ldx #<(d_P_B79E-2)              ; 3:B78C ld hl,P_B79E-2
    stx zL0
    ldx #>(d_P_B79E-2)
    stx zH0
    jsr z_add_hl_a                  ; 3:B78F call add_hl_a
    lda (zHL0)                      ; 3:B792 ld a,(hl)                          첫 바이트 = X
    ldy #$05                        ; 3:B793 ld (ix+005h),a
    sta (zIX),y
    inc zL0                         ; 3:B796 inc hl
    bne m3_B796
    inc zH0
m3_B796:
    lda (zHL0)                      ; 3:B797 ld a,(hl)                          둘째 바이트 = Y
    ldy #$03                        ; 3:B798 ld (ix+003h),a
    sta (zIX),y
    bra z_boss4_save_bg             ; 3:B79B jp boss4_save_bg                   새 자리의 배경을 저장

; ---- boss4_st4_reappear   원본 3:B7B0  (원본 파일 77B0h)
; 상태 4: 새 자리에 보스 그림을 그리고 판정을 켠 뒤 상태 1로 간다.
z_boss4_st4_reappear:
    ldy #$01                        ; 3:B7B0 ld (ix+001h),001h                  상태 1(발사 대기)로
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 3:B7B4 ld (ix+011h),018h                  발사까지 18h틱
    lda #$18
    sta (zIX),y
    cla                             ; 3:B7B8 xor a
    ldy #$74                        ; 3:B7B9 ld (ix+074h),a                     +74h = 0: 충돌 판정을 켬
    sta (zIX),y
    sta g_boss_appearing            ; 3:B7BC ld (g_boss_appearing),a            보조 객체의 접촉 판정도 켬
    bra z_boss4_draw_body           ; 3:B7BF jr boss4_draw_body                 보스 그림을 그린다

; ---- boss4_save_bg   원본 3:B7C1  (원본 파일 77C1h)
; 보스가 설 자리의 배경 32x48을 화면에서 페이지 1의 (E0h, 40h)로 저장한다. 입력: IX = 보스.
; 호출: objA_init_1E, boss4_st3_relocate. boss4_restore_bg가 같은 자리로 되돌린다.
z_boss4_save_bg:
    ldy #$05                        ; 3:B7C1 ld a,(ix+005h)
    lda (zIX),y
    sec                             ; 3:B7C4 sub 010h                           그림 왼쪽 = 보스 X - 10h
    sbc #$10
    sta zH0                         ; 3:B7C6 ld h,a                             H = 원본 X
    lda g_vscroll_px                ; 3:B7C7 ld a,(g_vscroll_px)                세로 스크롤을 더해 VRAM의 Y로 바꾼다
    ldy #$03                        ; 3:B7CA add a,(ix+003h)
    clc
    adc (zIX),y
    sec                             ; 3:B7CD sub 02fh                           그림 위쪽 = 보스 Y - 2Fh
    sbc #$2F
    sta zL0                         ; 3:B7CF ld l,a                             L = 원본 Y
    ldx #<$E040                     ; 3:B7D0 ld de,0e040h                       대상: X E0h, Y 40h
    stx zE0
    ldx #>$E040
    stx zD0
    ldx #<$2030                     ; 3:B7D3 ld bc,02030h                       폭 20h, 높이 30h
    stx zC0
    ldx #>$2030
    stx zB0
    lda #$04                        ; 3:B7D6 ld a,004h                          4 = 페이지 0에서 페이지 1로
    jmp vdp_copy_rect_wrap_sy       ; 3:B7D8 jp vdp_copy_rect_wrap_sy           원본이 256행 경계를 넘으면 둘로 나눠 복사

; ---- boss4_restore_bg   원본 3:B7DB  (원본 파일 77DBh)
; 저장해 둔 배경 32x48을 화면에 되돌려 보스를 지운다. 입력: IX = 보스.
; 호출: objA_upd_1E(격파), boss4_st0_blink_in, boss4_st2_wait_then_vanish.
z_boss4_restore_bg:
    ldy #$05                        ; 3:B7DB ld a,(ix+005h)
    lda (zIX),y
    sec                             ; 3:B7DE sub 010h                           그림 왼쪽 = 보스 X - 10h
    sbc #$10
    sta zD0                         ; 3:B7E0 ld d,a                             D = 대상 X
    lda g_vscroll_px                ; 3:B7E1 ld a,(g_vscroll_px)                세로 스크롤을 더해 VRAM의 Y로 바꾼다
    ldy #$03                        ; 3:B7E4 add a,(ix+003h)
    clc
    adc (zIX),y
    sec                             ; 3:B7E7 sub 02fh                           그림 위쪽 = 보스 Y - 2Fh
    sbc #$2F
    sta zE0                         ; 3:B7E9 ld e,a                             E = 대상 Y
    ldx #<$E040                     ; 3:B7EA ld hl,0e040h                       원본: 저장 자리 (E0h, 40h)
    stx zL0
    ldx #>$E040
    stx zH0
    ldx #<$2030                     ; 3:B7ED ld bc,02030h                       폭 20h, 높이 30h
    stx zC0
    ldx #>$2030
    stx zB0
    lda #$01                        ; 3:B7F0 ld a,001h                          1 = 페이지 1에서 페이지 0으로
    jmp vdp_copy_rect_wrap_dy       ; 3:B7F2 jp vdp_copy_rect_wrap_dy           대상이 256행 경계를 넘으면 둘로 나눠 복사

; ---- boss4_draw_body   원본 3:B7F5  (원본 파일 77F5h)
; 보스 그림 32x48을 색 0을 투명하게 하여 화면에 그린다. 입력: IX = 보스.
; 호출: boss4_st0_blink_in, boss4_st4_reappear.
z_boss4_draw_body:
    ldy #$05                        ; 3:B7F5 ld a,(ix+005h)
    lda (zIX),y
    sec                             ; 3:B7F8 sub 010h                           그림 왼쪽 = 보스 X - 10h
    sbc #$10
    sta zD0                         ; 3:B7FA ld d,a                             D = 대상 X
    lda g_vscroll_px                ; 3:B7FB ld a,(g_vscroll_px)                세로 스크롤을 더해 VRAM의 Y로 바꾼다
    ldy #$03                        ; 3:B7FE add a,(ix+003h)
    clc
    adc (zIX),y
    sec                             ; 3:B801 sub 02fh                           그림 위쪽 = 보스 Y - 2Fh
    sbc #$2F
    sta zE0                         ; 3:B803 ld e,a                             E = 대상 Y
    ldx #<$E0B0                     ; 3:B804 ld hl,0e0b0h                       원본: 그림 시트의 (E0h, B0h)
    stx zL0
    ldx #>$E0B0
    stx zH0
    ldx #<$2030                     ; 3:B807 ld bc,02030h                       폭 20h, 높이 30h
    stx zC0
    ldx #>$2030
    stx zB0
    lda #$48                        ; 3:B80A ld a,048h                          페이지 1에서 페이지 0으로, 논리 연산 8(TIMP: 색 0은 건너뜀)
    jmp vdp_copy_logical_wrap_dy    ; 3:B80C jp vdp_copy_logical_wrap_dy        대상이 256행 경계를 넘으면 둘로 나눠 복사

; ---- boss4_fire_spread   원본 3:B80F  (원본 파일 780Fh)
; 보스 자리에서 타입 25h 탄 7발을 반원 모양으로 쏜다. 입력: IX = 보스. 호출: boss4_st1_wait_then_fire.
z_boss4_fire_spread:
    ldx #<$0725                     ; 3:B80F ld bc,00725h                       B = 7발, C = 타입 25h
    stx zC0
    ldx #>$0725
    stx zB0
    ldy #$05                        ; 3:B812 ld d,(ix+005h)                     D = 발사 X
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 3:B815 ld e,(ix+003h)                     E = 발사 Y
    lda (zIX),y
    sta zE0
z_L_B818:
    lda zB0                         ; 3:B818 ld a,b
    sta g_boss_shot_no              ; 3:B819 ld (g_boss_shot_no),a              탄 번호 7~1. objA_init_25가 속도를 고를 때 읽는다
    ldx zB0                         ; 3:B81C push bc
    phx
    ldx zC0
    phx
    ldx zD0                         ; 3:B81D push de
    phx
    ldx zE0
    phx
    ldx zIX+1                       ; 3:B81E push ix                            object_a_alloc이 IX를 바꾸므로 보존
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc            ; 3:B820 call object_a_alloc
    plx                             ; 3:B823 pop ix
    stx zIX
    plx
    stx zIX+1
    plx                             ; 3:B825 pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 3:B826 pop bc
    stx zC0
    plx
    stx zB0
    dec zB0                         ; 3:B827 djnz L_B818
    bne z_L_B818
    lda g_snd_ch0_id                ; 3:B829 ld a,(g_snd_ch0_id)
                                    ; 3:B82C or a
    bne r3_B82D                     ; 3:B82D ret z                              채널 0이 비어 있으면 효과음 생략
    rts
r3_B82D:
    lda #$1D                        ; 3:B82E ld a,01dh                          1Dh = 보스가 탄을 쏘는 효과음
    jmp sound_request_filtered      ; 3:B830 jp sound_request_filtered

; ---- objA_init_25   원본 3:B85D  (원본 파일 785Dh)
; 객체 A 타입 25h 초기화: 狂鬼의 부채꼴 탄 (푸른 가시 모양).
; 입력: IX = 새 객체, g_boss_shot_no = 1~7. 호출: 뱅크 1 tbl_obj_a_init.
; 표는 아래쪽 반원의 속도이며, 플레이어가 보스보다 위에 있으면 위아래를 뒤집는다.
z_objA_init_25:
    ldx #<(d_objA25_box)            ; 3:B85D ld hl,objA25_box
    stx zL0
    ldx #>(d_objA25_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:B860 call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:B863 ld (ix+010h),042h                  +10h = 모양 42h
    lda #$42
    sta (zIX),y
; [이식] 표 바로 앞 4바이트를 표 이름에서 뺄셈으로 적었다.
;        원본 3:B867~B869: ld hl,L_B87F+2
    ldx #<(d_tbl_objA25_velocity-4) ; 3:B867 ld hl,tbl_objA25_velocity-4
    stx zL0
    ldx #>(d_tbl_objA25_velocity-4)
    stx zH0
    lda g_boss_shot_no              ; 3:B86A ld a,(g_boss_shot_no)              탄 번호 1~7
    asl a                           ; 3:B86D add a,a                            항목 하나가 4바이트
    asl a                           ; 3:B86E add a,a
    jsr z_add_hl_a                  ; 3:B86F call add_hl_a
    lda (zHL0)                      ; 3:B872 ld e,(hl)                          앞 워드 = X 속도
    sta zE0
    inc zL0                         ; 3:B873 inc hl
    bne m3_B873
    inc zH0
m3_B873:
    lda (zHL0)                      ; 3:B874 ld d,(hl)
    sta zD0
    jsr z_set_vx                    ; 3:B875 call set_vx
    inc zL0                         ; 3:B878 inc hl
    bne m3_B878
    inc zH0
m3_B878:
    lda (zHL0)                      ; 3:B879 ld e,(hl)                          뒤 워드 = Y 속도
    sta zE0
    inc zL0                         ; 3:B87A inc hl
    bne m3_B87A
    inc zH0
m3_B87A:
    lda (zHL0)                      ; 3:B87B ld d,(hl)
    sta zD0
    jsr z_cmp_player_y              ; 3:B87C call cmp_player_y                  carry = 플레이어가 탄보다 위
    bcc r3_B87F                     ; 3:B87F call c,neg_de                      위에 있으면 위로 쏜다
    jsr z_neg_de
    bra r3_B87F_2
r3_B87F:
    clc
r3_B87F_2:
    jmp z_set_vy                    ; 3:B882 jp set_vy

; ---- objA_upd_25   원본 3:B8A5  (원본 파일 78A5h)
; 객체 A 타입 25h 갱신: 狂鬼의 부채꼴 탄. 피격 처리만 하고, 이동은 객체 A 공통 갱신이 맡는다.
; 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_25:
    jmp z_objA_shootable_no_score   ; 3:B8A5 jp objA_shootable_no_score         맞으면 HP를 줄이고 0이 되면 지운다 (점수 없음)

; ---- boss5_control   원본 3:B8A8  (원본 파일 78A8h)
; 스테이지 5 보스 武鬼전의 진행 관리. boss_update가 g_D400 = 5일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 대기(boss_end_wait).
z_boss5_control:
    lda g_boss_step                 ; 3:B8A8 ld a,(g_boss_step)
    dec a                           ; 3:B8AB dec a
    beq z_L_B8C4                    ; 3:B8AC jr z,L_B8C4                        단계 1: 격파 확인
    bmi *+5                         ; 3:B8AE jp p,boss_end_wait                 단계 2 이상: 폭발이 끝나기를 기다림
    jmp z_boss_end_wait
    ldx #$37                        ; 3:B8B1 ld c,037h                          37h = 武鬼의 접촉 판정용 보조 객체 (본체의 앞 칸)
    stx zC0
    ldx #<$8046                     ; 3:B8B3 ld de,08046h                       만들 자리: X 80h, Y 46h
    stx zE0
    ldx #>$8046
    stx zD0
    jsr z_object_a_alloc            ; 3:B8B6 call object_a_alloc
    ldx #$1F                        ; 3:B8B9 ld c,01fh                          1Fh = 武鬼 본체
    stx zC0
    ldx #<$8046                     ; 3:B8BB ld de,08046h
    stx zE0
    ldx #>$8046
    stx zD0
    jsr z_object_a_alloc            ; 3:B8BE call object_a_alloc
    jmp z_L_B098                    ; 3:B8C1 jp L_B098                          g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 보상을 주고 폭발을 만든 뒤 다음 단계로 간다.
z_L_B8C4:
    lda g_boss_dead                 ; 3:B8C4 ld a,(g_boss_dead)
                                    ; 3:B8C7 and a
    bne r3_B8C8                     ; 3:B8C8 ret z                              아직 살아 있으면 끝
    rts
r3_B8C8:
    jsr z_boss_drop_item            ; 3:B8C9 call boss_drop_item                이 스테이지의 영목을 이미 갖고 있지 않으면 떨어뜨린다
    ldx #<g_boss_defeated_bits      ; 3:B8CC ld hl,g_boss_defeated_bits
    stx zL0
    ldx #>g_boss_defeated_bits
    stx zH0
    sax                             ; 3:B8CF set 4,(hl)                         bit4 = 보스 5 격파
    lda (zHL0)
    ora #$10
    sta (zHL0)
    sax
    ldx #<$0064                     ; 3:B8D1 ld hl,00064h                       점수 64h(100)
    stx zL0
    stz zH0
    jsr z_add_score                 ; 3:B8D4 call add_score
    lda #$4F                        ; 3:B8D7 ld a,04fh                          4Fh = 보스 격파음
    jsr sound_request_filtered      ; 3:B8D9 call sound_request_filtered
    ldx #$08                        ; 3:B8DC ld b,008h                          폭발 8개
    stx zB0
    ldx #<(d_tbl_boss45_explosions) ; 3:B8DE ld hl,tbl_boss45_explosions        狂鬼와 같은 위치 표를 쓴다
    stx zL0
    ldx #>(d_tbl_boss45_explosions)
    stx zH0
    jsr z_boss_explode_at           ; 3:B8E1 call boss_explode_at
    jmp z_L_B098                    ; 3:B8E4 jp L_B098                          g_boss_step을 1 올리고 끝

; ---- objA_init_1F   원본 3:B8E7  (원본 파일 78E7h)
; 객체 A 타입 1Fh 초기화: 스테이지 5 보스 武鬼 본체 (금빛 뿔 괴물).
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_1F:
    ldx #<(d_objA1F_box)            ; 3:B8E7 ld hl,objA1F_box
    stx zL0
    ldx #>(d_objA1F_box)
    stx zH0
    jsr z_obj_set_hitbox_kind3      ; 3:B8EA call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    jsr z_boss_hp_carry_apply       ; 3:B8ED call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    ldy #$10                        ; 3:B8F0 ld (ix+010h),038h                  +10h = 모양 38h
    lda #$38
    sta (zIX),y
    ldy #$11                        ; 3:B8F4 ld (ix+011h),040h                  +11h = 등장 연출 40h틱
    lda #$40
    sta (zIX),y
    ldy #$18                        ; 3:B8F8 ld (ix+018h),005h                  +18h = 정해진 이동을 할 때까지 5번
    lda #$05
    sta (zIX),y
    ldy #$68                        ; 3:B8FC ld (ix+068h),001h                  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 37h)에 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair     ; 3:B900 jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; ---- objA_upd_1F   원본 3:B907  (원본 파일 7907h)
; 객체 A 타입 1Fh 갱신: 스테이지 5 보스 武鬼. 다섯 자리 사이를 도약하며 다섯 갈래 탄을 쏜다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; +1(상태): 0 = 등장, 1~5 = 그 번호의 자리에서 대기, 6 = 이동 중. +16h = 도착할 자리.
; +17h = 발사까지 남은 도착 횟수, +18h = 정해진 이동까지 남은 횟수.
; 자리(속도로 계산): 1 = (80h, 46h), 2 = (38h, 5Eh), 3 = (80h, 5Eh), 4 = (C8h, 5Eh), 5 = (80h, 76h).
z_objA_upd_1F:
    jsr z_boss_body_damage          ; 3:B907 call boss_body_damage              탄에 맞았으면 HP를 줄이고 죽음을 판정한다
    lda g_boss_dead                 ; 3:B90A ld a,(g_boss_dead)
                                    ; 3:B90D and a
    beq r3_B90E                     ; 3:B90E ret nz                             죽었으면 뒷일은 boss5_control이 맡는다
    rts
r3_B90E:
    jsr z_boss_hp_carry_publish     ; 3:B90F call boss_hp_carry_publish         현재 HP를 g_boss_hp_now에 기록
    ldx #<$3810                     ; 3:B912 ld bc,03810h                       모양 38h/39h를 10h틱마다 번갈아
    stx zC0
    ldx #>$3810
    stx zB0
    jsr z_anim_two_frames           ; 3:B915 call anim_two_frames
    ldy #$01                        ; 3:B918 ld a,(ix+001h)                     +1 = 상태 (0~6)
    lda (zIX),y
    asl a                           ; 3:B91B call jump_inline_table             뒤따르는 표로 분기. 돌아오지 않음
    tax
    jmp (t_3_B91B,x)

; ---- boss5_st0_appear   원본 3:B92C  (원본 파일 792Ch)
; 상태 0: 점멸하며 나타난다. 끝나면 boss_appear_blink가 상태를 1로 올린다.
z_boss5_st0_appear:
    jsr z_boss_appear_blink         ; 3:B92C call boss_appear_blink
    bne r3_B92F                     ; 3:B92F ret z                              zero = 아직 등장 중
    rts
r3_B92F:
    cla                             ; 3:B930 xor a
    ldy #$74                        ; 3:B931 ld (ix+074h),a                     +74h = 0: 충돌 판정을 켬
    sta (zIX),y
    inc a                           ; 3:B934 inc a
    ldy #$06                        ; 3:B935 ld (ix+006h),a                     +6 = 1: 이동 허용 (속도는 아직 정하지 않음)
    sta (zIX),y
    ldy #$11                        ; 3:B938 ld (ix+011h),a                     다음 틱에 바로 첫 이동을 고른다
    sta (zIX),y
    ldy #$17                        ; 3:B93B ld (ix+017h),a                     +17h = 1: 첫 도착 때 바로 발사
    sta (zIX),y
    rts                             ; 3:B93E ret

; ---- boss5_st1_pos1_choose_move   원본 3:B93F  (원본 파일 793Fh)
; 자리 1(위 가운데)에서 다음 이동을 고른다. 이동 번호는 tbl_boss5_moves의 1~16.
; +18h = 0이면 이동 1. 가로로 10h 이상, 세로로 50h 이상 떨어졌으면 이동 1(아래로), 아니면 플레이어 쪽 2나 3.
z_boss5_st1_pos1_choose_move:
    ldy #$11                        ; 3:B93F dec (ix+011h)                      +11h = 이 자리에서 기다리는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B942                     ; 3:B942 ret nz
    rts
r3_B942:
    ldy #$18                        ; 3:B943 ld a,(ix+018h)                     +18h = 0이면 정해진 이동을 할 차례
    lda (zIX),y
                                    ; 3:B946 and a
    php                             ; 3:B947 ld a,001h                          이동 1: 아래의 자리 3으로
    lda #$01
    plp
    php                             ; 3:B949 ld (ix+011h),004h                  세로 이동은 4틱
    ldy #$11
    sax
    lda #$04
    sta (zIX),y
    sax
    plp
    bne *+5                         ; 3:B94D jp z,L_BA14                        정해진 이동 (ld는 플래그를 바꾸지 않음)
    jmp z_L_BA14
    jsr z_abs_dx_player             ; 3:B950 call abs_dx_player                 플레이어와의 가로 거리
    cmp #$10                        ; 3:B953 cp 010h
    bcc z_L_B965                    ; 3:B955 jr c,L_B965                        10h 미만: 옆으로 비킨다
    jsr z_abs_dy_player             ; 3:B957 call abs_dy_player                 플레이어와의 세로 거리
    cmp #$50                        ; 3:B95A cp 050h
    lda #$01                        ; 3:B95C ld a,001h                          이동 1: 자리 3으로
    ldy #$11                        ; 3:B95E ld (ix+011h),004h                  세로 이동 4틱
    sax
    lda #$04
    sta (zIX),y
    sax
    bcc *+5                         ; 3:B962 jp nc,L_BA14                       세로로 50h 이상 떨어져 있으면 이동 1
    jmp z_L_BA14
z_L_B965:
    jsr z_cmp_player_x              ; 3:B965 call cmp_player_x                  carry = 플레이어가 왼쪽
    lda #$02                        ; 3:B968 ld a,002h                          이동 2: 왼쪽 자리 2로
    bcs z_L_B96D                    ; 3:B96A jr c,L_B96D
    inc a                           ; 3:B96C inc a                              이동 3: 오른쪽 자리 4로
z_L_B96D:
    jmp z_L_BA10                    ; 3:B96D jp L_BA10

; ---- boss5_st2_pos2_choose_move   원본 3:B970  (원본 파일 7970h)
; 자리 2(왼쪽)에서 다음 이동을 고른다. +18h = 0이면 이동 6, 세로로 50h 이상 떨어졌으면 4, 아니면 5.
; B987h는 거리가 아니라 방금 A에 넣은 이동 번호 4를 30h와 비교하므로 늘 carry가 켜진다(버그로 보임).
; 그래서 이동 6은 정해진 차례에만 나온다.
z_boss5_st2_pos2_choose_move:
    ldy #$11                        ; 3:B970 dec (ix+011h)                      +11h = 이 자리에서 기다리는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B973                     ; 3:B973 ret nz
    rts
r3_B973:
    ldy #$18                        ; 3:B974 ld a,(ix+018h)                     +18h = 0이면 정해진 이동을 할 차례
    lda (zIX),y
                                    ; 3:B977 and a
    php                             ; 3:B978 ld a,006h                          이동 6: 오른쪽의 자리 3으로
    lda #$06
    plp
    bne *+5                         ; 3:B97A jp z,L_BA10
    jmp z_L_BA10
    jsr z_abs_dy_player             ; 3:B97D call abs_dy_player                 플레이어와의 세로 거리
    cmp #$50                        ; 3:B980 cp 050h
    lda #$04                        ; 3:B982 ld a,004h                          이동 4: 자리 5(아래 가운데)로
    bcc *+5                         ; 3:B984 jp nc,L_BA10                       세로로 50h 이상 떨어져 있음
    jmp z_L_BA10
    cmp #$30                        ; 3:B987 cp 030h                            A가 이미 4라서 항상 carry = 1 (거리를 비교하려던 것으로 보임)
    lda #$05                        ; 3:B989 ld a,005h                          이동 5: 자리 1(위 가운데)로
    bcc z_L_B98E                    ; 3:B98B jr c,L_B98E
    inc a                           ; 3:B98D inc a                              실행되지 않음: 이동 6
z_L_B98E:
    jmp z_L_BA10                    ; 3:B98E jp L_BA10

; ---- boss5_st3_pos3_choose_move   원본 3:B991  (원본 파일 7991h)
; 자리 3(가운데)에서 다음 이동을 고른다. +18h = 0이면 이동 9. 가로 10h 이상, 세로 50h 이상 떨어졌으면 이동 7,
; 아니면 플레이어 쪽 9나 10. B9B2h도 이동 번호를 비교하는 같은 실수라서 이동 8은 한 번도 선택되지 않는다.
z_boss5_st3_pos3_choose_move:
    ldy #$11                        ; 3:B991 dec (ix+011h)                      +11h = 이 자리에서 기다리는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B994                     ; 3:B994 ret nz
    rts
r3_B994:
    ldy #$18                        ; 3:B995 ld a,(ix+018h)                     +18h = 0이면 정해진 이동을 할 차례
    lda (zIX),y
                                    ; 3:B998 and a
    php                             ; 3:B999 ld a,009h                          이동 9: 왼쪽의 자리 2로
    lda #$09
    plp
    bne *+5                         ; 3:B99B jp z,L_BA10
    jmp z_L_BA10
    jsr z_abs_dx_player             ; 3:B99E call abs_dx_player                 플레이어와의 가로 거리
    cmp #$10                        ; 3:B9A1 cp 010h
    bcc z_L_B9BC                    ; 3:B9A3 jr c,L_B9BC                        10h 미만: 옆으로 비킨다
    jsr z_abs_dy_player             ; 3:B9A5 call abs_dy_player                 플레이어와의 세로 거리
    cmp #$50                        ; 3:B9A8 cp 050h
    lda #$07                        ; 3:B9AA ld a,007h                          이동 7: 아래의 자리 5로
    ldy #$11                        ; 3:B9AC ld (ix+011h),004h                  세로 이동 4틱
    sax
    lda #$04
    sta (zIX),y
    sax
    bcc *+5                         ; 3:B9B0 jr nc,L_BA14                       세로로 50h 이상 떨어져 있음
    jmp z_L_BA14
    cmp #$30                        ; 3:B9B2 cp 030h                            A가 이미 7이라서 항상 carry = 1
    lda #$08                        ; 3:B9B4 ld a,008h                          이동 8: 위의 자리 1로 (선택되지 않음)
    sax                             ; 3:B9B6 ld (ix+011h),004h                  아래로 이어지면 L_BA10이 0Ch로 덮어쓴다
    lda #$04
    sta (zIX),y
    sax
    bcs z_L_BA14                    ; 3:B9BA jr nc,L_BA14                       성립하지 않는 분기
z_L_B9BC:
    jsr z_cmp_player_x              ; 3:B9BC call cmp_player_x                  carry = 플레이어가 왼쪽
    lda #$09                        ; 3:B9BF ld a,009h                          이동 9: 왼쪽 자리 2로
    bcs z_L_B9C4                    ; 3:B9C1 jr c,L_B9C4
    inc a                           ; 3:B9C3 inc a                              이동 10: 오른쪽 자리 4로
z_L_B9C4:
    bra z_L_BA10                    ; 3:B9C4 jr L_BA10

; ---- boss5_st4_pos4_choose_move   원본 3:B9C6  (원본 파일 79C6h)
; 자리 4(오른쪽)에서 다음 이동을 고른다. +18h = 0이면 이동 13, 세로로 50h 이상 떨어졌으면 11, 아니면 12.
; B9DBh도 이동 번호를 비교하는 같은 실수라서 이동 13은 정해진 차례에만 나온다.
z_boss5_st4_pos4_choose_move:
    ldy #$11                        ; 3:B9C6 dec (ix+011h)                      +11h = 이 자리에서 기다리는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B9C9                     ; 3:B9C9 ret nz
    rts
r3_B9C9:
    ldy #$18                        ; 3:B9CA ld a,(ix+018h)                     +18h = 0이면 정해진 이동을 할 차례
    lda (zIX),y
                                    ; 3:B9CD and a
    php                             ; 3:B9CE ld a,00dh                          이동 13: 왼쪽의 자리 3으로
    lda #$0D
    plp
    beq z_L_BA10                    ; 3:B9D0 jr z,L_BA10
    jsr z_abs_dy_player             ; 3:B9D2 call abs_dy_player                 플레이어와의 세로 거리
    cmp #$50                        ; 3:B9D5 cp 050h
    lda #$0B                        ; 3:B9D7 ld a,00bh                          이동 11: 자리 5(아래 가운데)로
    bcs z_L_BA10                    ; 3:B9D9 jr nc,L_BA10                       세로로 50h 이상 떨어져 있음
    cmp #$30                        ; 3:B9DB cp 030h                            A가 이미 0Bh라서 항상 carry = 1
    lda #$0C                        ; 3:B9DD ld a,00ch                          이동 12: 자리 1(위 가운데)로
    bcc z_L_B9E2                    ; 3:B9DF jr c,L_B9E2
    inc a                           ; 3:B9E1 inc a                              실행되지 않음: 이동 13
z_L_B9E2:
    bra z_L_BA10                    ; 3:B9E2 jr L_BA10

; ---- boss5_st5_pos5_choose_move   원본 3:B9E4  (원본 파일 79E4h)
; 자리 5(아래 가운데)에서 다음 이동을 고른다. +18h = 0이면 이동 14.
; 가로로 10h 이상, 세로로 30h 이상 떨어졌으면 14(위로), 아니면 플레이어 쪽 15나 16. 여기서는 거리를 바르게 비교한다.
z_boss5_st5_pos5_choose_move:
    ldy #$11                        ; 3:B9E4 dec (ix+011h)                      +11h = 이 자리에서 기다리는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B9E7                     ; 3:B9E7 ret nz
    rts
r3_B9E7:
    ldy #$18                        ; 3:B9E8 ld a,(ix+018h)                     +18h = 0이면 정해진 이동을 할 차례
    lda (zIX),y
                                    ; 3:B9EB and a
    php                             ; 3:B9EC ld a,00eh                          이동 14: 위의 자리 3으로
    lda #$0E
    plp
    php                             ; 3:B9EE ld (ix+011h),004h                  세로 이동 4틱
    ldy #$11
    sax
    lda #$04
    sta (zIX),y
    sax
    plp
    beq z_L_BA14                    ; 3:B9F2 jr z,L_BA14
    jsr z_abs_dx_player             ; 3:B9F4 call abs_dx_player                 플레이어와의 가로 거리
    cmp #$10                        ; 3:B9F7 cp 010h
    bcc z_L_BA08                    ; 3:B9F9 jr c,L_BA08                        10h 미만: 옆으로 비킨다
    jsr z_abs_dy_player             ; 3:B9FB call abs_dy_player                 플레이어와의 세로 거리
    cmp #$30                        ; 3:B9FE cp 030h
    lda #$0E                        ; 3:BA00 ld a,00eh                          이동 14
    ldy #$11                        ; 3:BA02 ld (ix+011h),004h
    sax
    lda #$04
    sta (zIX),y
    sax
    bcs z_L_BA14                    ; 3:BA06 jr nc,L_BA14                       세로로 30h 이상 떨어져 있음
z_L_BA08:
    jsr z_cmp_player_x              ; 3:BA08 call cmp_player_x                  carry = 플레이어가 왼쪽
    lda #$0F                        ; 3:BA0B ld a,00fh                          이동 15: 왼쪽 자리 2로
    bcs z_L_BA10                    ; 3:BA0D jr c,L_BA10
    inc a                           ; 3:BA0F inc a                              이동 16: 오른쪽 자리 4로

; 고른 이동을 시작한다. 입력: A = 이동 번호(1~16). 가로·대각선 이동은 L_BA10, 세로 이동은 L_BA14로 들어온다.
z_L_BA10:
    ldy #$11                        ; 3:BA10 ld (ix+011h),00ch                  가로·대각선 이동은 12틱
    sax
    lda #$0C
    sta (zIX),y
    sax
z_L_BA14:
    ldy #$01                        ; 3:BA14 ld (ix+001h),006h                  상태 6(이동 중)으로
    sax
    lda #$06
    sta (zIX),y
    sax
    ldy #$06                        ; 3:BA18 ld (ix+006h),001h                  +6 bit0 = 1: 이동 시작
    sax
    lda #$01
    sta (zIX),y
    sax
    bra z_boss5_start_move          ; 3:BA1C jr boss5_start_move                이동 번호로 목적지와 속도를 정한다

; ---- boss5_st6_moving   원본 3:BA1E  (원본 파일 7A1Eh)
; 상태 6: 이동 시간이 끝나면 멈춰 도착한 자리의 상태로 바꾼다. 첫 도착과 그 뒤 5번째 도착마다 탄을 쏜다.
z_boss5_st6_moving:
    ldy #$11                        ; 3:BA1E dec (ix+011h)                      +11h = 이동에 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_BA21                     ; 3:BA21 ret nz
    rts
r3_BA21:
    ldy #$18                        ; 3:BA22 ld a,(ix+018h)                     +18h = 0이면 방금 정해진 이동을 마친 것
    lda (zIX),y
                                    ; 3:BA25 and a
    bne z_L_BA2C                    ; 3:BA26 jr nz,L_BA2C
    lda #$06                        ; 3:BA28 ld (ix+018h),006h                  다시 센다. 바로 아래에서 1 줄어 5가 된다
    sta (zIX),y
z_L_BA2C:
    ldy #$18                        ; 3:BA2C dec (ix+018h)                      정해진 이동까지 남은 횟수
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$06                        ; 3:BA2F ld (ix+006h),000h                  +6 = 0: 멈춤
    cla
    sta (zIX),y
    ldy #$11                        ; 3:BA33 ld (ix+011h),00ah                  도착한 자리에서 0Ah틱 기다림
    lda #$0A
    sta (zIX),y
    ldy #$16                        ; 3:BA37 ld a,(ix+016h)                     +16h = 도착한 자리 번호
    lda (zIX),y
    ldy #$01                        ; 3:BA3A ld (ix+001h),a                     그 번호가 곧 다음 상태
    sta (zIX),y
    ldy #$17                        ; 3:BA3D dec (ix+017h)                      +17h = 발사까지 남은 도착 횟수
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_BA40                     ; 3:BA40 ret nz
    rts
r3_BA40:
    lda #$05                        ; 3:BA41 ld (ix+017h),005h                  다음 발사는 5번 도착한 뒤
    sta (zIX),y
    bra z_boss5_fire_spread         ; 3:BA45 jp boss5_fire_spread               다섯 갈래 탄을 쏘고 끝

; 이동 번호로 도착할 자리와 속도를 정한다. 입력: IX = 보스, A = 이동 번호(1~16).
z_boss5_start_move:
    asl a                           ; 3:BA48 add a,a                            항목 하나가 2바이트
; [이식] 표 기준을 명령의 피연산자 주소 대신 표 이름으로 적었다. 항목 0은 쓰이지 않는다.
;        원본 3:BA49~BA4B: ld hl,L_BA67+1
    ldx #<(d_P_BA6A-2)              ; 3:BA49 ld hl,P_BA6A-2
    stx zL0
    ldx #>(d_P_BA6A-2)
    stx zH0
    jsr z_add_hl_a                  ; 3:BA4C call add_hl_a
    lda (zHL0)                      ; 3:BA4F ld a,(hl)                          첫 바이트 = 도착할 자리
    ldy #$16                        ; 3:BA50 ld (ix+016h),a                     +16h에 기억해 두고 도착할 때 상태로 쓴다
    sta (zIX),y
    inc zL0                         ; 3:BA53 inc hl
    bne m3_BA53
    inc zH0
m3_BA53:
    lda (zHL0)                      ; 3:BA54 ld a,(hl)                          둘째 바이트 = 속도 번호 (0~7)
    asl a                           ; 3:BA55 add a,a                            속도 항목은 4바이트
    asl a                           ; 3:BA56 add a,a
    ldx #<(d_tbl_boss5_velocity)    ; 3:BA57 ld hl,tbl_boss5_velocity
    stx zL0
    ldx #>(d_tbl_boss5_velocity)
    stx zH0
    jsr z_add_hl_a                  ; 3:BA5A call add_hl_a
    sax                             ; 3:BA5D ld e,(hl)                          앞 워드 = X 속도
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 3:BA5E inc hl
    bne m3_BA5E
    inc zH0
m3_BA5E:
    sax                             ; 3:BA5F ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    jsr z_set_vx                    ; 3:BA60 call set_vx
    inc zL0                         ; 3:BA63 inc hl
    bne m3_BA63
    inc zH0
m3_BA63:
    sax                             ; 3:BA64 ld e,(hl)                          뒤 워드 = Y 속도
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 3:BA65 inc hl
    bne m3_BA65
    inc zH0
m3_BA65:
    sax                             ; 3:BA66 ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    jmp z_set_vy                    ; 3:BA67 jp set_vy

; 武鬼의 자리에서 타입 26h 탄 5발을 쏜다. 입력: IX = 보스. 호출: boss5_st6_moving (BA45h).
; object_a_alloc이 IX를 바꾸는데 되돌리지 않는다. 뒤에서 IX를 쓰지 않아 문제는 없다.
z_boss5_fire_spread:
    ldx #<$0526                     ; 3:BAAA ld bc,00526h                       B = 5발, C = 타입 26h
    stx zC0
    ldx #>$0526
    stx zB0
    ldy #$05                        ; 3:BAAD ld d,(ix+005h)                     D = 발사 X
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 3:BAB0 ld e,(ix+003h)                     E = 발사 Y
    lda (zIX),y
    sta zE0
z_L_BAB3:
    lda zB0                         ; 3:BAB3 ld a,b
    sta g_boss_shot_no              ; 3:BAB4 ld (g_boss_shot_no),a              탄 번호 5~1. objA_init_26이 속도를 고를 때 읽는다
    ldx zB0                         ; 3:BAB7 push bc
    phx
    ldx zC0
    phx
    ldx zD0                         ; 3:BAB8 push de
    phx
    ldx zE0
    phx
    jsr z_object_a_alloc            ; 3:BAB9 call object_a_alloc
    plx                             ; 3:BABC pop de
    stx zE0
    plx
    stx zD0
    plx                             ; 3:BABD pop bc
    stx zC0
    plx
    stx zB0
    dec zB0                         ; 3:BABE djnz L_BAB3
    bne z_L_BAB3
    lda g_snd_ch0_id                ; 3:BAC0 ld a,(g_snd_ch0_id)
                                    ; 3:BAC3 or a
    bne r3_BAC4                     ; 3:BAC4 ret z                              채널 0이 비어 있으면 효과음 생략
    rts
r3_BAC4:
    lda #$1D                        ; 3:BAC5 ld a,01dh                          1Dh = 보스가 탄을 쏘는 효과음
    jmp sound_request_filtered      ; 3:BAC7 jp sound_request_filtered

; ---- objA_init_26   원본 3:BACA  (원본 파일 7ACAh)
; 객체 A 타입 26h 초기화: 武鬼의 탄 (회색 갈고리 모양). 아래로 4.0, 가로 속도는 탄 번호마다 다르다.
; 입력: IX = 새 객체, g_boss_shot_no = 1~5. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_26:
    ldx #<(d_objA26_box)            ; 3:BACA ld hl,objA26_box
    stx zL0
    ldx #>(d_objA26_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:BACD call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:BAD0 ld (ix+010h),043h                  +10h = 모양 43h
    lda #$43
    sta (zIX),y
    lda g_boss_shot_no              ; 3:BAD4 ld a,(g_boss_shot_no)              탄 번호 1~5
    ldx #<(d_tbl_objA26_vx_base)    ; 3:BAD7 ld de,tbl_objA26_vx_base           표 기준 = 표 바로 앞 워드 (항목 0은 쓰이지 않음)
    stx zE0
    ldx #>(d_tbl_objA26_vx_base)
    stx zD0
    jsr z_read_word_table_de        ; 3:BADA call read_word_table_de            DE = 가로 속도
    jsr z_set_vx                    ; 3:BADD call set_vx
    stz zE0                         ; 3:BAE0 ld de,00400h                       아래로 4.0
    ldx #>$0400
    stx zD0
    jmp z_set_vy                    ; 3:BAE3 jp set_vy

; ---- objA_upd_26   원본 3:BAF4  (원본 파일 7AF4h)
; 객체 A 타입 26h 갱신: 武鬼의 탄. 화면 아래쪽에 닿으면 한 번만 튀어 곧장 위로 올라간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_26:
    jsr z_objA_shootable_no_score   ; 3:BAF4 call objA_shootable_no_score       맞았으면 HP를 줄이고, 0이 되면 지운다
    ldx #<$4304                     ; 3:BAF7 ld bc,04304h                       모양 43h/44h를 4틱마다 번갈아
    stx zC0
    ldx #>$4304
    stx zB0
    jsr z_anim_two_frames           ; 3:BAFA call anim_two_frames
    ldy #$60                        ; 3:BAFD ld a,(ix+060h)                     +60h = 애니메이션 카운터
    lda (zIX),y
    and #$03                        ; 3:BB00 and 003h                           4틱에 한 번만 소리를 낸다
    bne z_L_BB14                    ; 3:BB02 jr nz,L_BB14
    lda g_snd_ch0_id                ; 3:BB04 ld a,(g_snd_ch0_id)
                                    ; 3:BB07 or a
    beq z_L_BB14                    ; 3:BB08 jr z,L_BB14                        채널 0이 비어 있으면 효과음 생략
    lda g_snd_ch3_id                ; 3:BB0A ld a,(g_snd_ch3_id)                채널 3에서 재생 중인 소리
    sta zB0                         ; 3:BB0D ld b,a
    lda #$2B                        ; 3:BB0E ld a,02bh                          2Bh = 탄이 나는 효과음
    cmp zB0                         ; 3:BB10 cp b
    beq r3_BB11                     ; 3:BB11 call nz,sound_request_filtered     이미 나고 있으면 다시 요청하지 않는다
    jsr sound_request_filtered
r3_BB11:
z_L_BB14:
    ldy #$01                        ; 3:BB14 ld a,(ix+001h)                     +1 = 상태 (0 내려감, 1 올라감)
    lda (zIX),y
    dec a                           ; 3:BB17 dec a
    bne r3_BB18                     ; 3:BB18 ret z                              이미 튀었으면 그대로 올라간다
    rts
r3_BB18:
    ldy #$03                        ; 3:BB19 ld a,(ix+003h)
    lda (zIX),y
    cmp #$CF                        ; 3:BB1C cp 0cfh                            Y가 CFh 이상이면 화면 아래쪽에 닿은 것
    bcs r3_BB1E                     ; 3:BB1E ret c
    rts
r3_BB1E:
    ldy #$01                        ; 3:BB1F inc (ix+001h)                      상태 1로
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    stz zE0                         ; 3:BB22 ld de,00000h                       가로 이동을 멈춤
    stz zD0
    jsr z_set_vx                    ; 3:BB25 call set_vx
    ldx #<$FC00                     ; 3:BB28 ld de,0fc00h                       위로 4.0
    stx zE0
    ldx #>$FC00
    stx zD0
    jmp z_set_vy                    ; 3:BB2B jp set_vy

; ---- boss6_control   원본 3:BB2E  (원본 파일 7B2Eh)
; 스테이지 6 보스 怒鬼전의 진행 관리. boss_update가 g_D400 = 6일 때 매 틱 부른다.
; g_boss_step: 0 = 보스 생성, 1 = 격파를 기다림, 2 이상 = 폭발 뒤 엔딩으로 (boss6_end_wait).
z_boss6_control:
    lda g_boss_step                 ; 3:BB2E ld a,(g_boss_step)
    dec a                           ; 3:BB31 dec a
    beq z_L_BB4A                    ; 3:BB32 jr z,L_BB4A                        단계 1: 격파 확인
    bpl z_boss6_end_wait            ; 3:BB34 jp p,boss6_end_wait                단계 2 이상: 엔딩을 기다림
    ldx #$38                        ; 3:BB37 ld c,038h                          38h = 怒鬼의 접촉 판정용 보조 객체 (본체의 앞 칸)
    stx zC0
    ldx #<$8046                     ; 3:BB39 ld de,08046h                       만들 자리: X 80h, Y 46h
    stx zE0
    ldx #>$8046
    stx zD0
    jsr z_object_a_alloc            ; 3:BB3C call object_a_alloc
    ldx #$20                        ; 3:BB3F ld c,020h                          20h = 怒鬼 본체
    stx zC0
    ldx #<$8046                     ; 3:BB41 ld de,08046h
    stx zE0
    ldx #>$8046
    stx zD0
    jsr z_object_a_alloc            ; 3:BB44 call object_a_alloc
    jmp z_L_B098                    ; 3:BB47 jp L_B098                          g_boss_step을 1 올리고 끝

; 단계 1: 보스가 죽었으면 폭발을 만들고 다음 단계로 간다.
; 다른 보스와 달리 아이템을 떨어뜨리지 않고 g_boss_defeated_bits에도 기록하지 않는다.
z_L_BB4A:
    lda g_boss_dead                 ; 3:BB4A ld a,(g_boss_dead)
                                    ; 3:BB4D and a
    bne r3_BB4E                     ; 3:BB4E ret z                              아직 살아 있으면 끝
    rts
r3_BB4E:
    ldx #<$0064                     ; 3:BB4F ld hl,00064h                       점수 64h(100)
    stx zL0
    stz zH0
    jsr z_add_score                 ; 3:BB52 call add_score
    lda #$52                        ; 3:BB55 ld a,052h                          52h = 마지막 보스 격파음 (다른 보스는 4Fh)
    jsr sound_request_filtered      ; 3:BB57 call sound_request_filtered
    ldx #<(d_tbl_boss6_explosions)  ; 3:BB5A ld hl,tbl_boss6_explosions
    stx zL0
    ldx #>(d_tbl_boss6_explosions)
    stx zH0
    ldx #$0A                        ; 3:BB5D ld b,00ah                          폭발 10개
    stx zB0
    jsr z_boss_explode_at           ; 3:BB5F call boss_explode_at               객체 A를 모두 지우고 폭발을 만든다
    jmp z_L_B098                    ; 3:BB62 jp L_B098                          g_boss_step을 1 올리고 끝

; 단계 2 이상: 폭발 뒤 3Ch틱이 지나면 보스전을 끝내고 게임 상태 0Ch(엔딩)로 간다. 호출: boss6_control.
; boss_end_wait를 거치지 않으므로 스크롤 정지 요청과 보스 HP 기록은 여기서 지우지 않는다.
z_boss6_end_wait:
    ldx #<g_boss_end_timer          ; 3:BB79 ld hl,g_boss_end_timer             boss_explode_at이 3Ch로 정한 대기 시간
    stx zL0
    ldx #>g_boss_end_timer
    stx zH0
    lda (zHL0)                      ; 3:BB7C dec (hl)
    dec a
    sta (zHL0)
    beq r3_BB7D                     ; 3:BB7D ret nz
    rts
r3_BB7D:
    cla                             ; 3:BB7E xor a
    sta g_D400                      ; 3:BB7F ld (g_D400),a                      진행 중인 보스 없음
    lda #$0C                        ; 3:BB82 ld a,00ch                          상태 0Ch = 엔딩
    jmp z_set_state                 ; 3:BB84 jp set_state

; ---- objA_init_20   원본 3:BB87  (원본 파일 7B87h)
; 객체 A 타입 20h 초기화: 스테이지 6 보스 怒鬼 본체 (팔이 여럿인 푸른 무사).
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_20:
    ldx #<(d_objA20_box)            ; 3:BB87 ld hl,objA20_box
    stx zL0
    ldx #>(d_objA20_box)
    stx zH0
    jsr z_obj_set_hitbox_kind3      ; 3:BB8A call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    ldx #<(d_objA20_param)          ; 3:BB8D ld hl,objA20_param
    stx zL0
    ldx #>(d_objA20_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:BB90 call obj_load_motion_template      11바이트를 +07h~+11h에 복사
    jsr z_boss_hp_carry_apply       ; 3:BB93 call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    ldy #$16                        ; 3:BB96 ld (ix+016h),050h                  +16h = 방향 전환 카운터 50h
    lda #$50
    sta (zIX),y
    ldy #$17                        ; 3:BB9A ld (ix+017h),020h                  +17h = 첫 투하까지 20h틱
    lda #$20
    sta (zIX),y
    ldy #$68                        ; 3:BB9E ld (ix+068h),001h                  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 38h)에 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair     ; 3:BBA2 jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; ---- objA_upd_20   원본 3:BBB4  (원본 파일 7BB4h)
; 객체 A 타입 20h 갱신: 스테이지 6 보스 怒鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
; +1(상태): 0 = 점멸하며 등장, 1 = 좌우 왕복, 2 = 내려옴, 3 = 올라감. 1~3에서 20h틱마다 탄을 떨어뜨린다.
; 탄을 만든 틱에는 boss6_drop_projectiles가 IX를 새 탄의 칸으로 바꾼 채 돌아온다(버그로 보임).
; 그 틱의 타이머 감소는 보스가 아니라 마지막에 만든 탄에 적용된다.
z_objA_upd_20:
    jsr z_boss_body_damage          ; 3:BBB4 call boss_body_damage              탄에 맞았으면 HP를 줄이고 죽음을 판정한다
    lda g_boss_dead                 ; 3:BBB7 ld a,(g_boss_dead)
                                    ; 3:BBBA and a
    beq r3_BBBB                     ; 3:BBBB ret nz                             죽었으면 뒷일은 boss6_control이 맡는다
    rts
r3_BBBB:
    jsr z_boss_hp_carry_publish     ; 3:BBBC call boss_hp_carry_publish         현재 HP를 g_boss_hp_now에 기록
    ldy #$01                        ; 3:BBBF ld a,(ix+001h)                     +1 = 상태
    lda (zIX),y
    dec a                           ; 3:BBC2 dec a
    beq z_L_BBDD                    ; 3:BBC3 jr z,L_BBDD                        상태 1: 좌우 왕복
    dec a                           ; 3:BBC5 dec a
    bne *+5                         ; 3:BBC6 jp z,L_BC18                        상태 2: 내려옴
    jmp z_L_BC18
    bmi *+5                         ; 3:BBC9 jp p,L_BC32                        상태 3: 올라감
    jmp z_L_BC32
    jsr z_boss_appear_blink         ; 3:BBCC call boss_appear_blink             상태 0: 점멸. 끝나면 상태를 1로 올린다
    bne r3_BBCF                     ; 3:BBCF ret z                              zero = 아직 등장 중
    rts
r3_BBCF:
    ldy #$06                        ; 3:BBD0 ld (ix+006h),001h                  +6 = 1: 이동 시작
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 3:BBD4 ld (ix+011h),070h                  +11h = 내려올 때까지의 카운터 70h (2틱에 1씩 감소)
    lda #$70
    sta (zIX),y
    ldy #$74                        ; 3:BBD8 ld (ix+074h),000h                  +74h = 0: 충돌 판정을 켬
    cla
    sta (zIX),y
    rts                             ; 3:BBDC ret

; 상태 1: 속력 3.0으로 좌우를 오가며 탄을 떨어뜨리고, 때가 되면 내려온다.
z_L_BBDD:
    ldx #<$3A08                     ; 3:BBDD ld bc,03a08h                       모양 3Ah/3Bh를 8틱마다 번갈아
    stx zC0
    ldx #>$3A08
    stx zB0
    jsr z_anim_two_frames           ; 3:BBE0 call anim_two_frames
    ldx #<$D030                     ; 3:BBE3 ld bc,0d030h                       X가 D0h 이상이면 왼쪽으로, 30h 미만이면 오른쪽으로
    stx zC0
    ldx #>$D030
    stx zB0
    stz zE0                         ; 3:BBE6 ld de,00300h                       튕긴 뒤의 속력 3.0
    ldx #>$0300
    stx zD0
    jsr z_bounce_x_between          ; 3:BBE9 call bounce_x_between
    jsr z_boss6_drop_projectiles    ; 3:BBEC call boss6_drop_projectiles        탄을 만든 틱에는 여기서부터 IX가 탄을 가리킨다
    lda g_play_frame_counter        ; 3:BBEF ld a,(g_play_frame_counter)
    and #$01                        ; 3:BBF2 and 001h                           아래 카운터는 2틱에 한 번만 줄인다
    beq r3_BBF4                     ; 3:BBF4 ret nz
    rts
r3_BBF4:
    ldy #$16                        ; 3:BBF5 dec (ix+016h)                      +16h = 방향 전환까지 남은 수
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    beq j3_BBF8                     ; 3:BBF8 jr nz,L_BC01
    clc
    bra z_L_BC01
j3_BBF8:
    lda #$50                        ; 3:BBFA ld (ix+016h),050h                  다시 50h (160틱)
    sta (zIX),y
    jmp z_neg_vx                    ; 3:BBFE jp neg_vx                          좌우 방향을 바꾸고 끝
z_L_BC01:
    ldy #$11                        ; 3:BC01 dec (ix+011h)                      +11h = 내려올 때까지 남은 수
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    beq r3_BC04                     ; 3:BC04 ret nz
    rts
r3_BC04:
    ldy #$01                        ; 3:BC05 inc (ix+001h)                      상태 2로
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    ldy #$11                        ; 3:BC08 ld (ix+011h),028h                  내려오는 시간 28h틱
    sax
    lda #$28
    sta (zIX),y
    sax
    stz zE0                         ; 3:BC0C ld de,00000h                       가로 이동을 멈춤
    stz zD0
    jsr z_set_vx                    ; 3:BC0F call set_vx
    stz zE0                         ; 3:BC12 ld de,00300h                       아래로 3.0
    ldx #>$0300
    stx zD0
    jmp z_set_vy                    ; 3:BC15 jp set_vy

; 상태 2: 28h틱 동안 내려온다.
z_L_BC18:
    ldx #<$3A08                     ; 3:BC18 ld bc,03a08h                       모양 3Ah/3Bh를 8틱마다 번갈아
    stx zC0
    ldx #>$3A08
    stx zB0
    jsr z_anim_two_frames           ; 3:BC1B call anim_two_frames
    jsr z_boss6_drop_projectiles    ; 3:BC1E call boss6_drop_projectiles        탄을 만든 틱에는 IX가 탄으로 바뀐다
    ldy #$11                        ; 3:BC21 dec (ix+011h)                      +11h = 내려오는 데 남은 시간
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    beq r3_BC24                     ; 3:BC24 ret nz
    rts
r3_BC24:
    ldy #$01                        ; 3:BC25 inc (ix+001h)                      상태 3으로
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    ldy #$11                        ; 3:BC28 ld (ix+011h),028h                  올라가는 시간 28h틱
    sax
    lda #$28
    sta (zIX),y
    sax
    ldx #<$FD00                     ; 3:BC2C ld de,0fd00h                       위로 3.0
    stx zE0
    ldx #>$FD00
    stx zD0
    jmp z_set_vy                    ; 3:BC2F jp set_vy

; 상태 3: 28h틱 동안 올라간 뒤 상태 1로 돌아간다.
z_L_BC32:
    ldx #<$3A08                     ; 3:BC32 ld bc,03a08h                       모양 3Ah/3Bh를 8틱마다 번갈아
    stx zC0
    ldx #>$3A08
    stx zB0
    jsr z_anim_two_frames           ; 3:BC35 call anim_two_frames
    jsr z_boss6_drop_projectiles    ; 3:BC38 call boss6_drop_projectiles        탄을 만든 틱에는 IX가 탄으로 바뀐다
    ldy #$11                        ; 3:BC3B dec (ix+011h)                      +11h = 올라가는 데 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_BC3E                     ; 3:BC3E ret nz
    rts
r3_BC3E:
    ldy #$01                        ; 3:BC3F ld (ix+001h),001h                  상태 1로
    lda #$01
    sta (zIX),y
    jsr z_rnd                       ; 3:BC43 call rnd
    and #$1F                        ; 3:BC46 and 01fh                           난수 0~1Fh
    clc                             ; 3:BC48 add a,070h                         다음에 내려올 때까지의 카운터 70h~8Fh
    adc #$70
    ldy #$11                        ; 3:BC4A ld (ix+011h),a
    sta (zIX),y
    ldy #$16                        ; 3:BC4D ld (ix+016h),050h                  방향 전환 카운터
    sax
    lda #$50
    sta (zIX),y
    sax
    stz zE0                         ; 3:BC51 ld de,00300h                       오른쪽으로 3.0
    ldx #>$0300
    stx zD0
    jsr z_set_vx                    ; 3:BC54 call set_vx
    stz zE0                         ; 3:BC57 ld de,00000h                       세로 이동을 멈춤
    stz zD0
    jmp z_set_vy                    ; 3:BC5A jp set_vy

; ---- objA_init_27   원본 3:BC8C  (원본 파일 7C8Ch)
; 객체 A 타입 27h 초기화: 怒鬼의 낙하탄 (푸른 표창 모양). 속도 4.0으로 곧게 떨어진다.
; 입력: IX = 새 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_27:
    ldx #<(d_objA27_box)            ; 3:BC8C ld hl,objA27_box
    stx zL0
    ldx #>(d_objA27_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:BC8F call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:BC92 ld (ix+010h),045h                  +10h = 모양 45h
    sax
    lda #$45
    sta (zIX),y
    sax
    stz zE0                         ; 3:BC96 ld de,00000h                       가로로는 움직이지 않음
    stz zD0
    jsr z_set_vx                    ; 3:BC99 call set_vx
    stz zE0                         ; 3:BC9C ld de,00400h                       아래로 4.0
    ldx #>$0400
    stx zD0
    jmp z_set_vy                    ; 3:BC9F jp set_vy

; ---- objA_upd_27   원본 3:BCA6  (원본 파일 7CA6h)
; 객체 A 타입 27h 갱신: 怒鬼의 낙하탄. 피격 처리와 회전 그림만 맡는다. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_27:
    jsr z_objA_shootable_no_score   ; 3:BCA6 call objA_shootable_no_score       맞았으면 HP를 줄이고, 0이 되면 지운다
    ldx #<$4504                     ; 3:BCA9 ld bc,04504h                       모양 45h/46h를 4틱마다 번갈아
    stx zC0
    ldx #>$4504
    stx zB0
    jmp z_anim_two_frames           ; 3:BCAC jp anim_two_frames

; ---- objA_init_28   원본 3:BCAF  (원본 파일 7CAFh)
; 객체 A 타입 28h 초기화: 怒鬼의 조준탄 (푸른 표창 모양). 먼저 왼쪽이나 오른쪽의 정해진 지점으로 날아간다.
; 입력: IX = 새 객체, +15h = 2 또는 1, g_boss_shot_no = 투하 횟수. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_28:
    ldx #<(d_objA27_box)            ; 3:BCAF ld hl,objA27_box
    stx zL0
    ldx #>(d_objA27_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:BCB2 call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:BCB5 ld (ix+010h),045h                  +10h = 모양 45h
    lda #$45
    sta (zIX),y
    ldx #<(d_tbl_objA28_variant)    ; 3:BCB9 ld hl,tbl_objA28_variant
    stx zL0
    ldx #>(d_tbl_objA28_variant)
    stx zH0
    lda g_boss_shot_no              ; 3:BCBC ld a,(g_boss_shot_no)
    and #$03                        ; 3:BCBF and 003h                           투하할 때마다 0~3을 차례로
    asl a                           ; 3:BCC1 add a,a
    asl a                           ; 3:BCC2 add a,a                            항목 하나가 4바이트
    jsr z_add_hl_a                  ; 3:BCC3 call add_hl_a
    lda (zHL0)                      ; 3:BCC6 ld a,(hl)
    ldy #$11                        ; 3:BCC7 ld (ix+011h),a                     +11h = 플레이어를 다시 조준할 때까지의 시간
    sta (zIX),y
    inc zL0                         ; 3:BCCA inc hl
    bne m3_BCCA
    inc zH0
m3_BCCA:
    lda (zHL0)                      ; 3:BCCB ld c,(hl)                          C = 목표 Y
    sta zC0
    ldy #$15                        ; 3:BCCC bit 0,(ix+015h)                    +15h: 1이면 두 번째로 만든 탄
    lda (zIX),y
    and #$01
    cla                             ; 3:BCD0 ld (ix+015h),000h                  다 쓴 값을 지움 (플래그는 그대로)
    sta (zIX),y
    php                             ; 3:BCD4 inc hl
    inc zL0
    bne m3_BCD4
    inc zH0
m3_BCD4:
    plp
    beq z_L_BCD8                    ; 3:BCD5 jr z,L_BCD8                        +15h = 2(첫 번째 탄): 왼쪽 목표
    inc zL0                         ; 3:BCD7 inc hl                             두 번째 탄: 오른쪽 목표
    bne m3_BCD7
    inc zH0
m3_BCD7:
z_L_BCD8:
    lda (zHL0)                      ; 3:BCD8 ld b,(hl)                          B = 목표 X
    sta zB0
    lda #$B0                        ; 3:BCD9 ld a,0b0h                          속력 값 B0h
    jmp z_aim_velocity_at_point     ; 3:BCDB jp aim_velocity_at_point           목표를 향한 속도를 계산해 넣고 돌아감

; ---- objA_upd_28   원본 3:BCEE  (원본 파일 7CEEh)
; 객체 A 타입 28h 갱신: 怒鬼의 조준탄. 정해진 시간이 지나면 한 번만 플레이어 쪽으로 방향을 바꾼다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_28:
    jsr z_objA_shootable_no_score   ; 3:BCEE call objA_shootable_no_score       맞았으면 HP를 줄이고, 0이 되면 지운다
    ldx #<$4504                     ; 3:BCF1 ld bc,04504h                       모양 45h/46h를 4틱마다 번갈아
    stx zC0
    ldx #>$4504
    stx zB0
    jsr z_anim_two_frames           ; 3:BCF4 call anim_two_frames
    ldy #$01                        ; 3:BCF7 ld a,(ix+001h)                     +1 = 상태 (0 정해진 지점으로, 1 플레이어 쪽으로)
    lda (zIX),y
    dec a                           ; 3:BCFA dec a
    bne r3_BCFB                     ; 3:BCFB ret z                              이미 방향을 바꿨으면 그대로 날아간다
    rts
r3_BCFB:
    ldy #$11                        ; 3:BCFC dec (ix+011h)                      방향을 바꿀 때까지 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_BCFF                     ; 3:BCFF ret nz
    rts
r3_BCFF:
    ldy #$01                        ; 3:BD00 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    lda #$B0                        ; 3:BD03 ld a,0b0h                          속력 값 B0h (랭크만큼 더해진다)
    jmp z_aim_velocity_at_player    ; 3:BD05 jp aim_velocity_at_player          플레이어를 향한 속도를 계산해 넣고 돌아감

; z_objA_init_2A_x = 원본 3:AD77 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_2A_x:
    ldx #<(d_objA2A_box)            ; 3:AD77 ld hl,objA2A_box
    stx zL1
    ldx #>(d_objA2A_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:AD7A call obj_set_hitbox
    ldy #$06                        ; 3:AD7D ld (ix+006h),000h                  처음에는 움직이지 않음
    cla
    sta (zIX),y
    ldy #$10                        ; 3:AD81 ld (ix+010h),04dh                  +10h: 그림 4Dh
    lda #$4D
    sta (zIX),y
    ldy #$11                        ; 3:AD85 ld (ix+011h),008h                  +11h: 멈춰 있는 8틱
    lda #$08
    sta (zIX),y
    rts                             ; 3:AD89 ret

; z_objA_init_2B_x = 원본 3:ADAE (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_2B_x:
    ldx #<(d_objA2B_box)            ; 3:ADAE ld hl,objA2B_box
    stx zL1
    ldx #>(d_objA2B_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:ADB1 call obj_set_hitbox
    ldy #$10                        ; 3:ADB4 ld (ix+010h),03ch                  +10h: 그림 3Ch
    lda #$3C
    sta (zIX),y
    lda #$58                        ; 3:ADB8 ld a,058h                          빠르기 58h (루틴 안에서 랭크를 더함)
    jmp z_aim_velocity_at_player_x  ; 3:ADBA jp aim_velocity_at_player

; z_objA_init_30_x = 원본 3:ADC4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_30_x:
    ldx #<$2810                     ; 3:ADC4 ld bc,02810h                       Y 차이 28h 미만, X 차이 10h 미만이면
    stx zC1
    ldx #>$2810
    stx zB1
    jsr z_free_if_within_bc_x       ; 3:ADC7 call free_if_within_bc             해제
    ldx #<(d_objA30_box)            ; 3:ADCA ld hl,objA30_box
    stx zL1
    ldx #>(d_objA30_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:ADCD call obj_set_hitbox
    lda g_stage                     ; 3:ADD0 ld a,(g_stage)
    cmp #$05                        ; 3:ADD3 cp 005h                            스테이지 5에서만
    bne z_L_ADDB_x                  ; 3:ADD5 jr nz,L_ADDB
    ldy #$25                        ; 3:ADD7 ld (ix+025h),00fh                  +25h: 첫 스프라이트의 색 = 0Fh
    lda #$0F
    sta (zIX),y

; z_L_ADDB_x = 원본 3:ADDB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_ADDB_x:
    jmp z_objA_30_init_motion_x     ; 3:ADDB jp objA_30_init_motion             아래로 5픽셀씩, 플레이어 쪽으로 가속하는 이동값

; ---- boss_end_wait   원본 3:AE66  (원본 파일 6E66h)
; 보스 1~5의 관리 단계 2: 폭발 뒤 대기가 끝나면 보스전을 끝내고 스크롤을 다시 움직인다.
; 보스 6의 관리 루틴은 이 루틴을 쓰지 않는다.
z_boss_end_wait:
    ldx #<g_boss_end_timer          ; 3:AE66 ld hl,g_boss_end_timer             폭발 뒤 대기 (3Ch틱에서 감소)
    stx zL0
    ldx #>g_boss_end_timer
    stx zH0
    lda (zHL0)                      ; 3:AE69 dec (hl)
    dec a
    sta (zHL0)
    beq r3_AE6A                     ; 3:AE6A ret nz
    rts
r3_AE6A:
    cla                             ; 3:AE6B xor a
    sta g_D400                      ; 3:AE6C ld (g_D400),a                      진행 중인 보스 없음
    sta g_boss_hp_now               ; 3:AE6F ld (g_boss_hp_now),a               남은 HP 기록 지움
    sta g_boss_hp_carry             ; 3:AE72 ld (g_boss_hp_carry),a             이어받을 HP도 지움
    ldx #<g_scroll_freeze_req       ; 3:AE75 ld hl,g_scroll_freeze_req
    stx zL0
    ldx #>g_scroll_freeze_req
    stx zH0
    lda (zHL0)                      ; 3:AE78 res 0,(hl)                         bit0 = 보스전의 스크롤 정지 요청 해제
    and #$FE
    sta (zHL0)
    lda #$43                        ; 3:AE7A ld a,043h                          소리 43h (보스전 뒤의 음악으로 추정)
    jmp sound_request_filtered      ; 3:AE7C jp sound_request_filtered

; ---- boss_spawn_intro_pair   원본 3:AF91  (원본 파일 6F91h)
; 보스 등장 장식(타입 21h) 두 개를 화면 양 끝에 만든다. 둘째는 아래 루틴으로 이어져 만든다.
; 파괴: AF, BC, DE, HL, IX. 보스의 초기화가 마지막에 부른다.
z_boss_spawn_intro_pair:
    ldx #<(d_rec_boss_intro_a)      ; 3:AF91 ld hl,rec_boss_intro_a             왼쪽 끝에서 시작하는 것
    stx zL0
    ldx #>(d_rec_boss_intro_a)
    stx zH0
    jsr z_obj_a_alloc_from_3byte_record ; 3:AF94 call obj_a_alloc_from_3byte_record
    ldx #<(d_rec_boss_intro_b)      ; 3:AF97 ld hl,rec_boss_intro_b             오른쪽 끝에서 시작하는 것
    stx zL0
    ldx #>(d_rec_boss_intro_b)
    stx zH0

; ---- obj_a_alloc_from_3byte_record   원본 3:AF9A  (원본 파일 6F9Ah)
; 3바이트 기록 {타입, X, Y}로 객체 A 하나를 만든다. 입력: HL = 기록. 출력: g_alloc_ok(1 = 성공), IX = 새 객체.
z_obj_a_alloc_from_3byte_record:
    lda (zHL0)                      ; 3:AF9A ld c,(hl)                          타입
    sta zC0
    inc zL0                         ; 3:AF9B inc hl
    bne m3_AF9B
    inc zH0
m3_AF9B:
    lda (zHL0)                      ; 3:AF9C ld d,(hl)                          나올 X 좌표
    sta zD0
    inc zL0                         ; 3:AF9D inc hl
    bne m3_AF9D
    inc zH0
m3_AF9D:
    lda (zHL0)                      ; 3:AF9E ld e,(hl)                          나올 Y 좌표
    sta zE0
    jmp z_object_a_alloc            ; 3:AF9F jp object_a_alloc

; z_objA_init_21_x = 원본 3:AFA8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_21_x:
    ldx #<(d_objA21_param)          ; 3:AFA8 ld hl,objA21_param
    stx zL1
    ldx #>(d_objA21_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:AFAB call obj_load_motion_template      속도, 가속, 그림, 비행 시간을 넣는다
    cla                             ; 3:AFAE xor a
    ldy #$16                        ; 3:AFAF ld (ix+016h),a                     +16h: 궤도 색인 0에서 시작
    sta (zIX),y
    ldy #$05                        ; 3:AFB2 bit 7,(ix+005h)                    X의 bit7: 오른쪽 끝에서 나온 것인가
    lda (zIX),y
    and #$80
    bne r3_AFB6_2                   ; 3:AFB6 ret z
    rts
r3_AFB6_2:
    ldy #$16                        ; 3:AFB7 ld (ix+016h),006h                  오른쪽 것은 궤도의 반대편(색인 6)에서 시작
    lda #$06
    sta (zIX),y
    jsr z_neg_vy_x                  ; 3:AFBB call neg_vy                        속도와 Y 가속을 모두 반대로
    jsr z_neg_vx_x                  ; 3:AFBE call neg_vx
    jmp z_neg_ay_x                  ; 3:AFC1 jp neg_ay

; z_objA_init_1B_x = 원본 3:B0CB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_1B_x:
    ldx #<(d_objA1B_box)            ; 3:B0CB ld hl,objA1B_box
    stx zL1
    ldx #>(d_objA1B_box)
    stx zH1
    jsr z_obj_set_hitbox_kind3_x    ; 3:B0CE call obj_set_hitbox_kind3          등장이 끝날 때까지 판정 없음
    ldx #<(d_objA1B_param)          ; 3:B0D1 ld hl,objA1B_param
    stx zL1
    ldx #>(d_objA1B_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:B0D4 call obj_load_motion_template      이동값과 등장 시간 64틱
    jsr z_boss_hp_carry_apply_x     ; 3:B0D7 call boss_hp_carry_apply           재도전이면 HP를 이어받는다
    cla                             ; 3:B0DA xor a
    ldy #$16                        ; 3:B0DB ld (ix+016h),a                     +16h: 갈 수 있는 방향 비트
    sta (zIX),y
    ldy #$19                        ; 3:B0DE ld (ix+019h),a                     +19h: 이번 이동에서 이미 쐈다는 표시
    sta (zIX),y
    ldy #$68                        ; 3:B0E1 ld (ix+068h),001h                  +68h bit0 = 1: 앞 칸의 짝 객체에 좌표를 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair_x   ; 3:B0E5 jp boss_spawn_intro_pair           등장 장식 두 개. 여기서 IX가 바뀐다

; z_objA_init_24_x = 원본 3:B272 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_24_x:
    ldx #<(d_objA24_box)            ; 3:B272 ld hl,objA24_box
    stx zL1
    ldx #>(d_objA24_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:B275 call obj_set_hitbox                판정 종류 0: 플레이어와 탄 모두
    ldx #<(d_objA24_param)          ; 3:B278 ld hl,objA24_param
    stx zL1
    ldx #>(d_objA24_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:B27B call obj_load_motion_template
    lda g_player_x                  ; 3:B27E ld a,(g_player_x)                  X 차이 = 플레이어 - 탄
    ldy #$05                        ; 3:B281 ld c,(ix+005h)
    sax
    lda (zIX),y
    sta zC1
    sax
    sec                             ; 3:B284 sub c
    sbc zC1
    stz zB1                         ; 3:B285 ld b,000h                          B = 0: 플레이어가 오른쪽
    bcs z_L_B28C_x                  ; 3:B287 jr nc,L_B28C
    eor #$FF                        ; 3:B289 neg                                왼쪽이면 차이의 크기로
    inc a
    inc zB1                         ; 3:B28B inc b                              B = 1: 플레이어가 왼쪽

; z_L_B28C_x = 원본 3:B28C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_B28C_x:
    cmp #$20                        ; 3:B28C cp 020h                            최대 20h로 제한
    bcc z_L_B292_x                  ; 3:B28E jr c,L_B292
    lda #$20                        ; 3:B290 ld a,020h

; z_L_B292_x = 원본 3:B292 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_B292_x:
    ldy #$0E                        ; 3:B292 ld (ix+00eh),a                     +0Eh: X 가속의 하위 바이트 (8.8의 소수부)
    sta (zIX),y
    tst #$01,zB1                    ; 3:B295 bit 0,b
    bne r3_B297_2                   ; 3:B297 ret z
    rts
r3_B297_2:
    jmp z_neg_ax_x                  ; 3:B298 jp neg_ax                          플레이어가 왼쪽이면 가속도 왼쪽으로

; z_objA_init_1C_x = 원본 3:B2F8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_1C_x:
    ldx #<(d_objA1C_box)            ; 3:B2F8 ld hl,objA1C_box
    stx zL1
    ldx #>(d_objA1C_box)
    stx zH1
    jsr z_obj_set_hitbox_kind3_x    ; 3:B2FB call obj_set_hitbox_kind3          등장이 끝날 때까지 판정 없음
    ldx #<(d_objA1C_param)          ; 3:B2FE ld hl,objA1C_param
    stx zL1
    ldx #>(d_objA1C_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:B301 call obj_load_motion_template      이동값과 등장 시간 64틱
    jsr z_boss_hp_carry_apply_x     ; 3:B304 call boss_hp_carry_apply           재도전이면 HP를 이어받는다
    ldy #$17                        ; 3:B307 ld (ix+017h),000h                  +17h: 물결의 반주기 번호 (짝수 = 하강, 홀수 = 상승)
    cla
    sta (zIX),y
    ldy #$16                        ; 3:B30B ld (ix+016h),034h                  +16h: 이동 시간 52틱
    lda #$34
    sta (zIX),y
    ldy #$68                        ; 3:B30F ld (ix+068h),001h                  +68h bit0 = 1: 앞 칸의 짝 객체에 좌표를 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair_x   ; 3:B313 jp boss_spawn_intro_pair           등장 장식 두 개

; z_objA_init_29_x = 원본 3:B3DA (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_29_x:
    lda g_snd_ch0_id                ; 3:B3DA ld a,(g_snd_ch0_id)                채널 0에 재생 중인 소리가 있을 때만 효과음을 낸다
                                    ; 3:B3DD or a
    beq z_L_B3E5_x                  ; 3:B3DE jr z,L_B3E5
    lda #$2A                        ; 3:B3E0 ld a,02ah                          2Ah = 부메랑을 던지는 효과음
    jsr sound_request_filtered      ; 3:B3E2 call sound_request_filtered

; z_L_B3E5_x = 원본 3:B3E5 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_B3E5_x:
    ldx #<(d_objA29_box)            ; 3:B3E5 ld hl,objA29_box                   판정 상자 {dy, dx, 높이, 폭}
    stx zL1
    ldx #>(d_objA29_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:B3E8 call obj_set_hitbox                상자를 +70h에 복사하고 +74h = 0 (탄·플레이어 모두 판정)
    ldx #<(d_objA29_param)          ; 3:B3EB ld hl,objA29_param                 왼쪽으로 던지는 값으로 된 초기값
    stx zL1
    ldx #>(d_objA29_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:B3EE call obj_load_motion_template      11바이트를 +07h~+11h에 복사
    lda g_player_x                  ; 3:B3F1 ld a,(g_player_x)
    ldy #$05                        ; 3:B3F4 ld c,(ix+005h)                     +5 = 부메랑의 X
    sax
    lda (zIX),y
    sta zC1
    sax
    cmp zC1                         ; 3:B3F7 cp c                               carry = 플레이어가 왼쪽에 있음
    ldy #$16                        ; 3:B3F8 ld (ix+016h),000h                  +16h = 0: 왼쪽으로 던짐 (ld는 플래그를 바꾸지 않음)
    cla
    sta (zIX),y
    bcs r3_B3FC_2                   ; 3:B3FC ret c                              왼쪽이면 초기값 그대로 쓴다
    rts
r3_B3FC_2:
    lda #$01                        ; 3:B3FD ld (ix+016h),001h                  +16h = 1: 오른쪽으로 던짐
    sta (zIX),y
    jsr z_neg_vx_x                  ; 3:B401 call neg_vx                        X 속도를 반대로
    jmp z_neg_ax_x                  ; 3:B404 jp neg_ax                          X 가속도도 반대로 하고 돌아감

; z_objA_init_1D_x = 원본 3:B490 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_1D_x:
    ldx #<(d_objA1D_box)            ; 3:B490 ld hl,objA1D_box
    stx zL1
    ldx #>(d_objA1D_box)
    stx zH1
    jsr z_obj_set_hitbox_kind3_x    ; 3:B493 call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    jsr z_boss_hp_carry_apply_x     ; 3:B496 call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    ldy #$11                        ; 3:B499 ld (ix+011h),040h                  +11h = 등장 연출 40h틱
    lda #$40
    sta (zIX),y
    ldy #$10                        ; 3:B49D ld (ix+010h),034h                  +10h = 모양 34h
    lda #$34
    sta (zIX),y
    ldy #$68                        ; 3:B4A1 ld (ix+068h),001h                  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 35h)에 복사
    lda #$01
    sta (zIX),y
    lda g_player_x                  ; 3:B4A5 ld a,(g_player_x)
    ldy #$05                        ; 3:B4A8 sub (ix+005h)                      carry = 플레이어가 왼쪽
    sec
    sbc (zIX),y
    stz zE1                         ; 3:B4AB ld de,00300h                       오른쪽으로 3.0
    ldx #>$0300
    stx zD1
    bcs z_L_B4B3_x                  ; 3:B4AE jr nc,L_B4B3
    ldx #<$FD00                     ; 3:B4B0 ld de,0fd00h                       왼쪽으로 -3.0
    stx zE1
    ldx #>$FD00
    stx zD1

; z_L_B4B3_x = 원본 3:B4B3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_B4B3_x:
    jsr z_set_vx_x                  ; 3:B4B3 call set_vx                        +9 = X 속도 (등장이 끝난 뒤에 쓰임)
    stz zE1                         ; 3:B4B6 ld de,00000h                       세로로는 움직이지 않음
    stz zD1
    jsr z_set_vy_x                  ; 3:B4B9 call set_vy
    jmp z_boss_spawn_intro_pair_x   ; 3:B4BC jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; z_objA_init_22_x = 원본 3:B5AC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_22_x:
    ldx #<(d_objA22_box)            ; 3:B5AC ld hl,objA22_box
    stx zL1
    ldx #>(d_objA22_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:B5AF call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:B5B2 ld (ix+010h),03fh                  +10h = 모양 3Fh
    lda #$3F
    sta (zIX),y
    stz zE1                         ; 3:B5B6 ld de,00500h                       아래로 5.0
    ldx #>$0500
    stx zD1
    jsr z_set_vy_x                  ; 3:B5B9 call set_vy
    stz zE1                         ; 3:B5BC ld de,00000h                       가로로는 움직이지 않음
    stz zD1
    jmp z_set_vx_x                  ; 3:B5BF jp set_vx

; z_objA_init_23_x = 원본 3:B5C6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_23_x:
    ldx #<(d_objA23_box)            ; 3:B5C6 ld hl,objA23_box
    stx zL1
    ldx #>(d_objA23_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:B5C9 call obj_set_hitbox
    ldx #<(d_objA23_param)          ; 3:B5CC ld hl,objA23_param                 오른쪽으로 던지는 값으로 된 초기값
    stx zL1
    ldx #>(d_objA23_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:B5CF call obj_load_motion_template      11바이트를 +07h~+11h에 복사
    jsr z_cmp_player_x_x            ; 3:B5D2 call cmp_player_x                  carry = 플레이어가 왼쪽
    ldy #$05                        ; 3:B5D5 ld a,(ix+005h)                     ld는 플래그를 바꾸지 않아 B5DAh까지 carry가 남는다
    lda (zIX),y
    ldx #$10                        ; 3:B5D8 ld b,010h                          오른쪽으로 10h
    stx zB1
    bcc z_L_B5DE_x                  ; 3:B5DA jr nc,L_B5DE
    ldx #$F0                        ; 3:B5DC ld b,0f0h                          왼쪽으로 10h
    stx zB1

; z_L_B5DE_x = 원본 3:B5DE (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_B5DE_x:
    clc                             ; 3:B5DE add a,b
    adc zB1
    ldy #$05                        ; 3:B5DF ld (ix+005h),a                     +5 = 출발 X
    sta (zIX),y
    tst #$80,zB1                    ; 3:B5E2 bit 7,b                            bit7 = 1: 왼쪽으로 던짐
    bne r3_B5E4_2                   ; 3:B5E4 ret z                              오른쪽이면 초기값 그대로
    rts
r3_B5E4_2:
    jsr z_neg_vx_x                  ; 3:B5E5 call neg_vx                        왼쪽이면 속도와 가속도를 모두 반대로
    jmp z_neg_ax_x                  ; 3:B5E8 jp neg_ax

; z_objA_init_1E_x = 원본 3:B6E7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_1E_x:
    ldx #<(d_objA1E_box)            ; 3:B6E7 ld hl,objA1E_box
    stx zL1
    ldx #>(d_objA1E_box)
    stx zH1
    jsr z_obj_set_hitbox_kind3_x    ; 3:B6EA call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    jsr z_boss_hp_carry_apply_x     ; 3:B6ED call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    cla                             ; 3:B6F0 xor a
    ldy #$06                        ; 3:B6F1 ld (ix+006h),a                     +6 = 0: 속도로 움직이지 않음 (순간이동만 함)
    sta (zIX),y
    ldy #$10                        ; 3:B6F4 ld (ix+010h),037h                  +10h = 모양 37h (이 타입은 스프라이트 수가 0)
    sax
    lda #$37
    sta (zIX),y
    sax
    ldy #$11                        ; 3:B6F8 ld (ix+011h),040h                  +11h = 등장 연출 40h틱
    sax
    lda #$40
    sta (zIX),y
    sax
    ldy #$16                        ; 3:B6FC ld (ix+016h),a                     +16h = 위치 번호 0
    sta (zIX),y
    inc a                           ; 3:B6FF inc a
    ldy #$68                        ; 3:B700 ld (ix+068h),a                     +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 36h)에 복사
    sta (zIX),y
    sta g_boss_appearing            ; 3:B703 ld (g_boss_appearing),a            등장 중 표시. 보조 객체의 접촉 판정이 꺼진다
    jsr z_boss4_save_bg_x           ; 3:B706 call boss4_save_bg                 나타날 자리의 배경을 저장
    jmp z_boss_spawn_intro_pair_x   ; 3:B709 jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; z_objA_init_25_x = 원본 3:B85D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_25_x:
    ldx #<(d_objA25_box)            ; 3:B85D ld hl,objA25_box
    stx zL1
    ldx #>(d_objA25_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:B860 call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:B863 ld (ix+010h),042h                  +10h = 모양 42h
    lda #$42
    sta (zIX),y
; [이식] 표 바로 앞 4바이트를 표 이름에서 뺄셈으로 적었다.
;        원본 3:B867~B869: ld hl,L_B87F+2
    ldx #<(d_tbl_objA25_velocity-4) ; 3:B867 ld hl,tbl_objA25_velocity-4
    stx zL1
    ldx #>(d_tbl_objA25_velocity-4)
    stx zH1
    lda g_boss_shot_no              ; 3:B86A ld a,(g_boss_shot_no)              탄 번호 1~7
    asl a                           ; 3:B86D add a,a                            항목 하나가 4바이트
    asl a                           ; 3:B86E add a,a
    jsr z_add_hl_a_x                ; 3:B86F call add_hl_a
    lda (zHL1)                      ; 3:B872 ld e,(hl)                          앞 워드 = X 속도
    sta zE1
    inc zL1                         ; 3:B873 inc hl
    bne m3_B873_2
    inc zH1
m3_B873_2:
    lda (zHL1)                      ; 3:B874 ld d,(hl)
    sta zD1
    jsr z_set_vx_x                  ; 3:B875 call set_vx
    inc zL1                         ; 3:B878 inc hl
    bne m3_B878_2
    inc zH1
m3_B878_2:
    lda (zHL1)                      ; 3:B879 ld e,(hl)                          뒤 워드 = Y 속도
    sta zE1
    inc zL1                         ; 3:B87A inc hl
    bne m3_B87A_2
    inc zH1
m3_B87A_2:
    lda (zHL1)                      ; 3:B87B ld d,(hl)
    sta zD1
    jsr z_cmp_player_y_x            ; 3:B87C call cmp_player_y                  carry = 플레이어가 탄보다 위
    bcc r3_B87F_3                   ; 3:B87F call c,neg_de                      위에 있으면 위로 쏜다
    jsr z_neg_de_x
r3_B87F_3:
    jmp z_set_vy_x                  ; 3:B882 jp set_vy

; z_objA_init_1F_x = 원본 3:B8E7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_1F_x:
    ldx #<(d_objA1F_box)            ; 3:B8E7 ld hl,objA1F_box
    stx zL1
    ldx #>(d_objA1F_box)
    stx zH1
    jsr z_obj_set_hitbox_kind3_x    ; 3:B8EA call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    jsr z_boss_hp_carry_apply_x     ; 3:B8ED call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    ldy #$10                        ; 3:B8F0 ld (ix+010h),038h                  +10h = 모양 38h
    lda #$38
    sta (zIX),y
    ldy #$11                        ; 3:B8F4 ld (ix+011h),040h                  +11h = 등장 연출 40h틱
    lda #$40
    sta (zIX),y
    ldy #$18                        ; 3:B8F8 ld (ix+018h),005h                  +18h = 정해진 이동을 할 때까지 5번
    lda #$05
    sta (zIX),y
    ldy #$68                        ; 3:B8FC ld (ix+068h),001h                  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 37h)에 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair_x   ; 3:B900 jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; z_objA_init_26_x = 원본 3:BACA (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_26_x:
    ldx #<(d_objA26_box)            ; 3:BACA ld hl,objA26_box
    stx zL1
    ldx #>(d_objA26_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:BACD call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:BAD0 ld (ix+010h),043h                  +10h = 모양 43h
    lda #$43
    sta (zIX),y
    lda g_boss_shot_no              ; 3:BAD4 ld a,(g_boss_shot_no)              탄 번호 1~5
    ldx #<(d_tbl_objA26_vx_base)    ; 3:BAD7 ld de,tbl_objA26_vx_base           표 기준 = 표 바로 앞 워드 (항목 0은 쓰이지 않음)
    stx zE1
    ldx #>(d_tbl_objA26_vx_base)
    stx zD1
    jsr z_read_word_table_de_x      ; 3:BADA call read_word_table_de            DE = 가로 속도
    jsr z_set_vx_x                  ; 3:BADD call set_vx
    stz zE1                         ; 3:BAE0 ld de,00400h                       아래로 4.0
    ldx #>$0400
    stx zD1
    jmp z_set_vy_x                  ; 3:BAE3 jp set_vy

; z_objA_init_20_x = 원본 3:BB87 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_20_x:
    ldx #<(d_objA20_box)            ; 3:BB87 ld hl,objA20_box
    stx zL1
    ldx #>(d_objA20_box)
    stx zH1
    jsr z_obj_set_hitbox_kind3_x    ; 3:BB8A call obj_set_hitbox_kind3          +74h = 3: 나타나는 동안에는 충돌 판정이 없다
    ldx #<(d_objA20_param)          ; 3:BB8D ld hl,objA20_param
    stx zL1
    ldx #>(d_objA20_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:BB90 call obj_load_motion_template      11바이트를 +07h~+11h에 복사
    jsr z_boss_hp_carry_apply_x     ; 3:BB93 call boss_hp_carry_apply           재도전이면 전에 깎은 HP를 반영한다
    ldy #$16                        ; 3:BB96 ld (ix+016h),050h                  +16h = 방향 전환 카운터 50h
    lda #$50
    sta (zIX),y
    ldy #$17                        ; 3:BB9A ld (ix+017h),020h                  +17h = 첫 투하까지 20h틱
    lda #$20
    sta (zIX),y
    ldy #$68                        ; 3:BB9E ld (ix+068h),001h                  +68h bit0: 매 틱 좌표를 앞 칸(보조 객체 38h)에 복사
    lda #$01
    sta (zIX),y
    jmp z_boss_spawn_intro_pair_x   ; 3:BBA2 jp boss_spawn_intro_pair           등장 연출용 객체 2개를 만들고 돌아감

; z_objA_init_27_x = 원본 3:BC8C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_27_x:
    ldx #<(d_objA27_box)            ; 3:BC8C ld hl,objA27_box
    stx zL1
    ldx #>(d_objA27_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:BC8F call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:BC92 ld (ix+010h),045h                  +10h = 모양 45h
    lda #$45
    sta (zIX),y
    stz zE1                         ; 3:BC96 ld de,00000h                       가로로는 움직이지 않음
    stz zD1
    jsr z_set_vx_x                  ; 3:BC99 call set_vx
    stz zE1                         ; 3:BC9C ld de,00400h                       아래로 4.0
    ldx #>$0400
    stx zD1
    jmp z_set_vy_x                  ; 3:BC9F jp set_vy

; z_objA_init_28_x = 원본 3:BCAF (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_28_x:
    ldx #<(d_objA27_box)            ; 3:BCAF ld hl,objA27_box
    stx zL1
    ldx #>(d_objA27_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:BCB2 call obj_set_hitbox                탄과 플레이어 모두에 판정이 있다
    ldy #$10                        ; 3:BCB5 ld (ix+010h),045h                  +10h = 모양 45h
    lda #$45
    sta (zIX),y
    ldx #<(d_tbl_objA28_variant)    ; 3:BCB9 ld hl,tbl_objA28_variant
    stx zL1
    ldx #>(d_tbl_objA28_variant)
    stx zH1
    lda g_boss_shot_no              ; 3:BCBC ld a,(g_boss_shot_no)
    and #$03                        ; 3:BCBF and 003h                           투하할 때마다 0~3을 차례로
    asl a                           ; 3:BCC1 add a,a
    asl a                           ; 3:BCC2 add a,a                            항목 하나가 4바이트
    jsr z_add_hl_a_x                ; 3:BCC3 call add_hl_a
    lda (zHL1)                      ; 3:BCC6 ld a,(hl)
    ldy #$11                        ; 3:BCC7 ld (ix+011h),a                     +11h = 플레이어를 다시 조준할 때까지의 시간
    sta (zIX),y
    inc zL1                         ; 3:BCCA inc hl
    bne m3_BCCA_2
    inc zH1
m3_BCCA_2:
    lda (zHL1)                      ; 3:BCCB ld c,(hl)                          C = 목표 Y
    sta zC1
    ldy #$15                        ; 3:BCCC bit 0,(ix+015h)                    +15h: 1이면 두 번째로 만든 탄
    lda (zIX),y
    and #$01
    cla                             ; 3:BCD0 ld (ix+015h),000h                  다 쓴 값을 지움 (플래그는 그대로)
    sta (zIX),y
    php                             ; 3:BCD4 inc hl
    inc zL1
    bne m3_BCD4_2
    inc zH1
m3_BCD4_2:
    plp
    beq z_L_BCD8_x                  ; 3:BCD5 jr z,L_BCD8                        +15h = 2(첫 번째 탄): 왼쪽 목표
    inc zL1                         ; 3:BCD7 inc hl                             두 번째 탄: 오른쪽 목표
    bne m3_BCD7_2
    inc zH1
m3_BCD7_2:

; z_L_BCD8_x = 원본 3:BCD8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_BCD8_x:
    lda (zHL1)                      ; 3:BCD8 ld b,(hl)                          B = 목표 X
    sta zB1
    lda #$B0                        ; 3:BCD9 ld a,0b0h                          속력 값 B0h
    jmp z_aim_velocity_at_point_x   ; 3:BCDB jp aim_velocity_at_point           목표를 향한 속도를 계산해 넣고 돌아감

; z_neg_ay_x = 원본 1:709B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_neg_ay_x:
    lda #$0D                        ; 1:709B ld a,00dh                          Y 가속도의 상위 바이트 위치
    jmp z_L_70A1_x                  ; 1:709D jr L_70A1

; z_neg_ax_x = 원본 1:709F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_neg_ax_x:
    lda #$0F                        ; 1:709F ld a,00fh                          X 가속도의 상위 바이트 위치
    jmp z_L_70A1_x

; z_objA_30_init_motion_x = 원본 1:78EB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_30_init_motion_x:
    ldx #<(d_tbl_motion_30)         ; 1:78EB ld hl,tbl_motion_30                Y 속도 0500h, X 가속도 0010h, 모양 3Dh
    stx zL1
    ldx #>(d_tbl_motion_30)
    stx zH1
    jsr z_obj_load_motion_template_x ; 1:78EE call obj_load_motion_template      11바이트를 IX+07h~11h에 복사
    jsr z_cmp_player_x_x            ; 1:78F1 call cmp_player_x                  A = 플레이어 X(거리 아님), carry = 플레이어가 왼쪽
    bcc z_L_78FD_x                  ; 1:78F4 jr nc,L_78FD                       오른쪽이거나 같은 X면 가속도 부호 그대로
    eor #$FF                        ; 1:78F6 neg                                왼쪽: A = -플레이어 X
    inc a
    sta zA2                         ; 1:78F8 ex af,af'                          neg_ax가 A를 깨므로 AF'에 보관
    jsr z_neg_ax_x                  ; 1:78F9 call neg_ax                        X 가속도(+0Eh/+0Fh) 부호 반전
    ldx zA2                         ; 1:78FC ex af,af'                          A = -플레이어 X로 되돌림
    sta zA2
    txa

; z_L_78FD_x = 원본 1:78FD (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_78FD_x:
    cmp #$10                        ; 1:78FD cp 010h                            거리로 여긴 듯한 비교지만 실제로는 X 좌표
    bcc r1_78FF_2                   ; 1:78FF ret nc                             10h 이상이면 가속 유지
    rts
r1_78FF_2:
    ldy #$0B                        ; 1:7900 ld (ix+00bh),000h                  +0Bh = 0: 가속도 적용 끔
    cla
    sta (zIX),y
    rts                             ; 1:7904 ret

; z_boss_spawn_intro_pair_x = 원본 3:AF91 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_boss_spawn_intro_pair_x:
    ldx #<(d_rec_boss_intro_a)      ; 3:AF91 ld hl,rec_boss_intro_a             왼쪽 끝에서 시작하는 것
    stx zL1
    ldx #>(d_rec_boss_intro_a)
    stx zH1
    jsr z_obj_a_alloc_from_3byte_record_x ; 3:AF94 call obj_a_alloc_from_3byte_record
    ldx #<(d_rec_boss_intro_b)      ; 3:AF97 ld hl,rec_boss_intro_b             오른쪽 끝에서 시작하는 것
    stx zL1
    ldx #>(d_rec_boss_intro_b)
    stx zH1

; z_obj_a_alloc_from_3byte_record_x = 원본 3:AF9A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_a_alloc_from_3byte_record_x:
    lda (zHL1)                      ; 3:AF9A ld c,(hl)                          타입
    sta zC1
    inc zL1                         ; 3:AF9B inc hl
    bne m3_AF9B_2
    inc zH1
m3_AF9B_2:
    lda (zHL1)                      ; 3:AF9C ld d,(hl)                          나올 X 좌표
    sta zD1
    inc zL1                         ; 3:AF9D inc hl
    bne m3_AF9D_2
    inc zH1
m3_AF9D_2:
    lda (zHL1)                      ; 3:AF9E ld e,(hl)                          나올 Y 좌표
    sta zE1
    jmp z_object_a_alloc_x          ; 3:AF9F jp object_a_alloc

; z_neg_vy_x = 원본 1:7093 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_neg_vy_x:
    lda #$08                        ; 1:7093 ld a,008h                          Y 속도의 상위 바이트 위치
    jmp z_L_70A1_x                  ; 1:7095 jr L_70A1

; z_cmp_player_y_x = 원본 1:70CD (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_cmp_player_y_x:
    lda g_player_y                  ; 1:70CD ld a,(g_player_y)                  carry = g_player_y < 객체 Y
    ldy #$03                        ; 1:70D0 cp (ix+003h)                       +03h: 객체 Y
    cmp (zIX),y
    bcs n1_70D3a_2                  ; 1:70D3 ret
    sec
    bra n1_70D3b_2
n1_70D3a_2: clc
n1_70D3b_2:
    rts

; z_cmp_player_x_x = 원본 1:70D4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_cmp_player_x_x:
    lda g_player_x                  ; 1:70D4 ld a,(g_player_x)                  carry = g_player_x < 객체 X
    ldy #$05                        ; 1:70D7 cp (ix+005h)                       +05h: 객체 X
    cmp (zIX),y
    bcs n1_70DAa_2                  ; 1:70DA ret
    sec
    bra n1_70DAb_2
n1_70DAa_2: clc
n1_70DAb_2:
    rts

; ---- boss_body_damage   원본 3:ADFC  (원본 파일 6DFCh)
; 보스 본체가 맞았을 때의 처리: 피격색, 소리, HP 감소, 격파 기록. 여섯 보스의 갱신 루틴이 매 틱 처음에 부른다.
; 입력: IX = 보스 본체. 출력: 격파되면 g_boss_dead = 1, g_boss_dead_yx = 격파된 자리.
; g_boss_kill_count는 여기서 늘리기만 하고, 다른 곳에서 읽는 코드를 찾지 못함.
z_boss_body_damage:
    ldy #$25                        ; 3:ADFC ld a,(ix+025h)                     +25h: 첫 스프라이트의 색 (bit7 = 전송 완료)
    lda (zIX),y
    cmp #$8C                        ; 3:ADFF cp 08ch                            피격색 0Ch가 이미 화면에 나갔는가
    php                             ; 3:AE01 ld de,tbl_obj_a_colors
    ldx #<(d_tbl_obj_a_colors)
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    plp
    bne r3_AE04                     ; 3:AE04 call z,obj_set_colors              나갔으면 타입의 원래 색으로 복구
    jsr z_obj_set_colors
r3_AE04:
    lda g_player_state              ; 3:AE07 ld a,(g_player_state)
    cmp #$02                        ; 3:AE0A cp 002h                            플레이어 사망 중이면
    bne z_L_AE12                    ; 3:AE0C jr nz,L_AE12
    ldy #$13                        ; 3:AE0E ld (ix+013h),000h                  피격을 무시
    cla
    sta (zIX),y
z_L_AE12:
    ldy #$13                        ; 3:AE12 ld a,(ix+013h)                     +13h: 피격 플래그
    lda (zIX),y
    and #$0B                        ; 3:AE15 and 00bh                           탄 비트(0, 1, 3)만. bit2(몸 접촉)는 제외
    bne r3_AE17                     ; 3:AE17 ret z
    rts
r3_AE17:
    lda g_area                      ; 3:AE18 ld a,(g_area)
    cmp #$17                        ; 3:AE1B cp 017h                            지역 17h = 스테이지 6 보스 구역
    php                             ; 3:AE1D ld a,030h                          보통 피격음 30h
    lda #$30
    plp
    bne z_L_AE23                    ; 3:AE1F jr nz,L_AE23
    lda #$31                        ; 3:AE21 ld a,031h                          스테이지 6 보스는 31h
z_L_AE23:
    jsr sound_request_filtered      ; 3:AE23 call sound_request_filtered
    ldx #<(d_tbl_colors_boss_hit)   ; 3:AE26 ld de,tbl_colors_boss_hit          스프라이트를 모두 색 12로
    stx zE0
    ldx #>(d_tbl_colors_boss_hit)
    stx zD0
    jsr z_obj_write_sprite_colors   ; 3:AE29 call obj_write_sprite_colors
    jsr z_obj_apply_damage          ; 3:AE2C call obj_apply_damage              HP를 줄인다. 캐리 = 격파
    bcs r3_AE2F                     ; 3:AE2F ret nc
    rts
r3_AE2F:
    ldy #$03                        ; 3:AE30 ld l,(ix+003h)                     격파된 Y
    lda (zIX),y
    sta zL0
    ldy #$05                        ; 3:AE33 ld h,(ix+005h)                     격파된 X
    lda (zIX),y
    sta zH0
    ldx zL0                         ; 3:AE36 ld (g_boss_dead_yx),hl
    stx g_boss_dead_yx
    ldx zH0
    stx g_boss_dead_yx+1
    cla                             ; 3:AE39 xor a
    ldy #$68                        ; 3:AE3A ld (ix+068h),a                     +68h = 0: 짝 객체와 좌표 공유를 끊음
    sta (zIX),y
    inc a                           ; 3:AE3D inc a
    sta g_boss_dead                 ; 3:AE3E ld (g_boss_dead),a                 보스 격파 표시
    lda g_boss_kill_count           ; 3:AE41 ld a,(g_boss_kill_count)           격파 수 +1
    inc a                           ; 3:AE44 inc a
    sta g_boss_kill_count           ; 3:AE45 ld (g_boss_kill_count),a
    rts                             ; 3:AE48 ret

; ---- boss_drop_item   원본 3:AE7F  (원본 파일 6E7Fh)
; 격파한 자리에 스테이지별 영목(다른 스테이지의 문을 여는 아이템)을 놓는다. 이미 가졌으면 놓지 않는다.
; 호출: 보스 1~5의 관리 루틴. 스테이지 6에서 부르면 표 밖을 읽지만 그런 호출은 없다.
z_boss_drop_item:
    lda g_stage                     ; 3:AE7F ld a,(g_stage)
; [이식] 표 바로 앞 주소를 표 이름에서 뺄셈으로 적었다. 스테이지가 1부터라서 앞 칸은 읽히지 않는다.
;        원본 3:AE82~AE84: ld hl,L_AE9C+2
    ldx #<(d_tbl_boss_item_by_stage-1) ; 3:AE82 ld hl,tbl_boss_item_by_stage-1
    stx zL0
    ldx #>(d_tbl_boss_item_by_stage-1)
    stx zH0
    jsr z_add_hl_a                  ; 3:AE85 call add_hl_a
    lda (zHL0)                      ; 3:AE88 ld a,(hl)                          표 값 n = 1~5
    sta zB0                         ; 3:AE89 ld b,a
    asl a                           ; 3:AE8A add a,a
    asl a                           ; 3:AE8B add a,a                            아이템 보유 칸은 4바이트 간격
    ldx #<g_item_door2_keys_6       ; 3:AE8C ld hl,g_item_door2_keys_6          아이템 1Bh의 칸 + 4n = 아이템 1Bh + n의 칸
    stx zL0
    ldx #>g_item_door2_keys_6
    stx zH0
    jsr z_add_hl_a                  ; 3:AE8F call add_hl_a
    lda (zHL0)                      ; 3:AE92 ld a,(hl)                          가진 개수
                                    ; 3:AE93 and a
    beq r3_AE94                     ; 3:AE94 ret nz                             이미 가졌으면 놓지 않음
    rts
r3_AE94:
    lda #$1B                        ; 3:AE95 ld a,01bh
    clc                             ; 3:AE97 add a,b                            아이템 번호 = 1Bh + n
    adc zB0
    ldx g_boss_dead_yx              ; 3:AE98 ld de,(g_boss_dead_yx)             D = X, E = Y: 격파된 자리
    stx zE0
    ldx g_boss_dead_yx+1
    stx zD0

; 영목을 놓고 끝낸다. 이 JP 명령의 마지막 바이트 주소(AE9Eh)가 바로 뒤 표의 기준(색인 0)으로 쓰인다.
    jmp z_item_spawn                ; 3:AE9C jp item_spawn                      한도에 걸리면 아이템 대신 점수 표시가 나온다

; ---- boss_appear_blink   원본 3:AEA4  (원본 파일 6EA4h)
; 보스의 등장 연출: 처음에는 계속 보이고, 남은 시간이 38h 아래면 2틱 간격으로 점멸한다. 끝나면 상태를 1 늘린다.
; 입력: IX = 보스. 출력: Z = 아직 등장 중, NZ = 이번 틱에 끝남. 호출: 보스 1, 2, 3, 5, 6의 상태 0.
z_boss_appear_blink:
    ldy #$06                        ; 3:AEA4 ld (ix+006h),000h                  등장 중에는 움직이지 않음
    cla
    sta (zIX),y
    ldy #$11                        ; 3:AEA8 dec (ix+011h)                      +11h: 등장 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq z_L_AEC7                    ; 3:AEAB jr z,L_AEC7
    lda (zIX),y                     ; 3:AEAD ld a,(ix+011h)
    cmp #$38                        ; 3:AEB0 cp 038h                            38h틱 이상 남았으면 점멸하지 않음
    bcs z_L_AEC2                    ; 3:AEB2 jr nc,L_AEC2
    lda g_play_frame_counter        ; 3:AEB4 ld a,(g_play_frame_counter)
    and #$02                        ; 3:AEB7 and 002h                           프레임 카운터 bit1: 2틱마다 바뀜
    stz zC0                         ; 3:AEB9 ld c,000h                          0 = 안 보임
    beq z_L_AEBE                    ; 3:AEBB jr z,L_AEBE
    inc zC0                         ; 3:AEBD inc c                              1 = 보임
z_L_AEBE:
    lda #$01                        ; 3:AEBE ld a,001h                          A = 1: 등장 중
    bra z_L_AECD                    ; 3:AEC0 jr L_AECD
z_L_AEC2:
    lda #$01                        ; 3:AEC2 ld a,001h                          계속 보이고 등장 중
    sta zC0                         ; 3:AEC4 ld c,a
    bra z_L_AECD                    ; 3:AEC5 jr L_AECD
z_L_AEC7:
    ldy #$01                        ; 3:AEC7 inc (ix+001h)                      상태를 1 늘림
    lda (zIX),y
    inc a
    sta (zIX),y
    cla                             ; 3:AECA xor a                              A = 0: 등장 끝
    ldx #$01                        ; 3:AECB ld c,001h                          끝나면 항상 보이게
    stx zC0
z_L_AECD:
    ldy #$14                        ; 3:AECD ld (ix+014h),c                     +14h: 표시 여부
    sax
    lda zC0
    sta (zIX),y
    sax
    sta g_boss_appearing            ; 3:AED0 ld (g_boss_appearing),a            짝 객체(34h~39h)는 이 값이 0이 되어야 부딪침
    eor #$01                        ; 3:AED3 xor 001h                           등장 중 1 → Z, 끝 0 → NZ
    rts                             ; 3:AED5 ret

; ---- boss_hp_carry_apply   원본 3:AED6  (원본 파일 6ED6h)
; 보스를 다시 만났을 때 HP를 이어받는다. 보스전 도중에 끊긴 기록이 없으면 타입의 기본 HP 그대로 둔다.
; 새 HP = (직전에 이어받은 HP 또는 기본 HP + 끊길 때의 HP) / 2. 재도전을 쉽게 하려는 것으로 보인다(추정).
; 입력: IX = 보스. 호출: 각 보스의 초기화.
z_boss_hp_carry_apply:
    lda g_boss_hp_now               ; 3:AED6 ld a,(g_boss_hp_now)               지난번에 끊길 때 남은 HP
                                    ; 3:AED9 and a
    bne r3_AEDA                     ; 3:AEDA ret z                              0이면 처음 만난 것
    rts
r3_AEDA:
    sta zB0                         ; 3:AEDB ld b,a
    lda g_boss_hp_carry             ; 3:AEDC ld a,(g_boss_hp_carry)             직전에 이어받은 HP
                                    ; 3:AEDF and a
    bne z_L_AEE5                    ; 3:AEE0 jr nz,L_AEE5                       두 번째 재도전부터는 이 값을 쓴다
    ldy #$12                        ; 3:AEE2 ld a,(ix+012h)                     첫 재도전이면 +12h: 타입의 기본 HP
    lda (zIX),y
z_L_AEE5:
    clc                             ; 3:AEE5 add a,b
    adc zB0
    lsr a                           ; 3:AEE6 srl a                              두 값의 평균
    ldy #$12                        ; 3:AEE8 ld (ix+012h),a                     +12h: 시작 HP
    sta (zIX),y
    lda zB0                         ; 3:AEEB ld a,b
    sta g_boss_hp_carry             ; 3:AEEC ld (g_boss_hp_carry),a             다음 재도전의 기준 = 이번에 끊긴 HP
    rts                             ; 3:AEEF ret

; z_boss_hp_carry_apply_x = 원본 3:AED6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_boss_hp_carry_apply_x:
    lda g_boss_hp_now               ; 3:AED6 ld a,(g_boss_hp_now)               지난번에 끊길 때 남은 HP
                                    ; 3:AED9 and a
    bne r3_AEDA_2                   ; 3:AEDA ret z                              0이면 처음 만난 것
    rts
r3_AEDA_2:
    sta zB1                         ; 3:AEDB ld b,a
    lda g_boss_hp_carry             ; 3:AEDC ld a,(g_boss_hp_carry)             직전에 이어받은 HP
                                    ; 3:AEDF and a
    bne z_L_AEE5_x                  ; 3:AEE0 jr nz,L_AEE5                       두 번째 재도전부터는 이 값을 쓴다
    ldy #$12                        ; 3:AEE2 ld a,(ix+012h)                     첫 재도전이면 +12h: 타입의 기본 HP
    lda (zIX),y

; z_L_AEE5_x = 원본 3:AEE5 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_AEE5_x:
    clc                             ; 3:AEE5 add a,b
    adc zB1
    lsr a                           ; 3:AEE6 srl a                              두 값의 평균
    ldy #$12                        ; 3:AEE8 ld (ix+012h),a                     +12h: 시작 HP
    sta (zIX),y
    lda zB1                         ; 3:AEEB ld a,b
    sta g_boss_hp_carry             ; 3:AEEC ld (g_boss_hp_carry),a             다음 재도전의 기준 = 이번에 끊긴 HP
    rts                             ; 3:AEEF ret

; ---- boss_hp_carry_publish   원본 3:AEF0  (원본 파일 6EF0h)
; 보스의 현재 HP를 매 틱 기록해 둔다. 재도전 때 boss_hp_carry_apply가 읽는다. 입력: IX = 보스.
z_boss_hp_carry_publish:
    ldy #$12                        ; 3:AEF0 ld a,(ix+012h)                     +12h: 현재 HP
    lda (zIX),y
    sta g_boss_hp_now               ; 3:AEF3 ld (g_boss_hp_now),a
    rts                             ; 3:AEF6 ret

; ---- boss_explode_at   원본 3:AEF7  (원본 파일 6EF7h)
; 보스 폭발: 객체 A를 모두 지우고, 격파된 자리 둘레에 폭발(타입 2Ch)을 B개 만든다.
; 입력: HL = {dY, dX} 쌍의 표, B = 개수. 출력: g_boss_end_timer = 60틱. 파괴: AF, BC, DE, HL, IX.
; 호출: 보스 1~6의 관리 루틴.
z_boss_explode_at:
    ldx zH0                         ; 3:AEF7 push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 3:AEF8 push bc
    phx
    ldx zC0
    phx
    jsr z_objA_free_all             ; 3:AEF9 call objA_free_all                 보스 본체, 짝 객체, 탄까지 모두 제거
    plx                             ; 3:AEFC pop bc
    plx
    stx zB0
    plx                             ; 3:AEFD pop hl
    stx zL0
    plx
    stx zH0
    ldx #$2C                        ; 3:AEFE ld c,02ch                          폭발 객체 (타입 2Ch)
    stx zC0
z_L_AF00:
    lda g_boss_dead_yx              ; 3:AF00 ld a,(g_boss_dead_yx)              격파된 Y (워드의 하위 바이트)
    sax                             ; 3:AF03 ld e,(hl)                          표의 dY (부호 있음)
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 3:AF04 inc hl
    bne m3_AF04
    inc zH0
m3_AF04:
    clc                             ; 3:AF05 add a,e
    adc zE0
    sta zE0                         ; 3:AF06 ld e,a                             E = 폭발 Y
    lda g_boss_dead_x               ; 3:AF07 ld a,(g_boss_dead_x)               격파된 X
    sax                             ; 3:AF0A ld d,(hl)                          표의 dX (부호 있음)
    lda (zHL0)
    sta zD0
    sax
    inc zL0                         ; 3:AF0B inc hl
    bne m3_AF0B
    inc zH0
m3_AF0B:
    clc                             ; 3:AF0C add a,d
    adc zD0
    sta zD0                         ; 3:AF0D ld d,a                             D = 폭발 X
    ldx zH0                         ; 3:AF0E push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 3:AF0F push bc
    phx
    ldx zC0
    phx
    jsr z_object_a_alloc            ; 3:AF10 call object_a_alloc                폭발 하나 생성
    plx                             ; 3:AF13 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 3:AF14 pop hl
    stx zL0
    plx
    stx zH0
    dec zB0                         ; 3:AF15 djnz L_AF00                        폭발 개수만큼
    bne z_L_AF00
    lda #$3C                        ; 3:AF17 ld a,03ch                          폭발 뒤 60틱 대기
    sta g_boss_end_timer            ; 3:AF19 ld (g_boss_end_timer),a
    rts                             ; 3:AF1C ret

; ---- objA_free_all   원본 3:AF7A  (원본 파일 6F7Ah)
; 객체 A 10칸을 모두 해제하고 쓰던 스프라이트를 화면에서 치운다. 파괴: AF, BC, DE, HL. 호출: boss_explode_at.
z_objA_free_all:
    ldx #<g_enemyA                  ; 3:AF7A ld hl,g_enemyA                     객체 A 10칸
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #$0A                        ; 3:AF7D ld b,00ah
    stx zB0
z_L_AF7F:
    lda (zHL0)                      ; 3:AF7F ld a,(hl)
                                    ; 3:AF80 and a
    beq z_L_AF8A                    ; 3:AF81 jr z,L_AF8A                        빈 칸은 건너뜀
    ldx zB0                         ; 3:AF83 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 3:AF84 push hl
    phx
    ldx zL0
    phx
    jsr z_obj_free_hl               ; 3:AF85 call obj_free_hl                   타입을 0으로, 스프라이트는 숨김
    plx                             ; 3:AF88 pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 3:AF89 pop bc
    stx zC0
    plx
    stx zB0
z_L_AF8A:
    ldx #<$0080                     ; 3:AF8A ld de,00080h                       칸 간격 80h바이트
    stx zE0
    stz zD0
    clc                             ; 3:AF8D add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 3:AF8E djnz L_AF7F
    bne z_L_AF7F
    rts                             ; 3:AF90 ret

; ---- boss2_attack_substate   원본 3:B534  (원본 파일 7534h)
; 凶鬼의 공격 단계(+16h)를 진행한다. 입력: IX = 보스. 호출: 상태 1의 L_B4EF.
; 0 = 대기, 1 = 1Fh틱 동안 낙하탄 3발(타입 22h), 2 = 20h틱 뒤 폭탄 1발(타입 23h)을 던지고 멈춤.
z_boss2_attack_substate:
    ldy #$16                        ; 3:B534 ld a,(ix+016h)                     +16h = 공격 단계
    lda (zIX),y
    dec a                           ; 3:B537 dec a
    beq z_L_B549                    ; 3:B538 jr z,L_B549                        단계 1: 낙하탄
    bpl z_L_B56C                    ; 3:B53A jp p,L_B56C                        단계 2: 폭탄
    ldy #$17                        ; 3:B53D dec (ix+017h)                      단계 0: +17h = 남은 대기 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B540                     ; 3:B540 ret nz
    rts
r3_B540:
    lda #$1F                        ; 3:B541 ld (ix+017h),01fh                  낙하탄 단계의 길이 1Fh틱
    sta (zIX),y
z_L_B545:
    ldy #$16                        ; 3:B545 inc (ix+016h)                      다음 공격 단계로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:B548 ret

; 공격 단계 1: 남은 시간이 18h, 10h, 08h일 때 한 발씩 떨어뜨린다.
z_L_B549:
    ldy #$17                        ; 3:B549 ld a,(ix+017h)
    lda (zIX),y
    and #$07                        ; 3:B54C and 007h                           8의 배수일 때만 발사
    bne z_L_B562                    ; 3:B54E jr nz,L_B562
    ldx #$22                        ; 3:B550 ld c,022h                          22h = 낙하탄(단검 모양)
    stx zC0
    jsr z_alloc_child_at_self       ; 3:B552 call alloc_child_at_self           보스 자리에 만든다
    beq z_L_B562                    ; 3:B555 jr z,L_B562                        zero = 빈 칸이 없어 만들지 못함
    lda g_snd_ch0_id                ; 3:B557 ld a,(g_snd_ch0_id)                채널 0에 재생 중인 소리가 있을 때만
                                    ; 3:B55A or a
    beq z_L_B562                    ; 3:B55B jr z,L_B562
    lda #$1C                        ; 3:B55D ld a,01ch                          1Ch = 낙하탄 효과음
    jsr sound_request_filtered      ; 3:B55F call sound_request_filtered
z_L_B562:
    ldy #$17                        ; 3:B562 dec (ix+017h)                      단계의 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B565                     ; 3:B565 ret nz
    rts
r3_B565:
    lda #$20                        ; 3:B566 ld (ix+017h),020h                  폭탄을 던지기 전 대기 20h틱
    sta (zIX),y
    bra z_L_B545                    ; 3:B56A jr L_B545                          공격 단계 2로

; 공격 단계 2: 대기가 끝나면 상태 2로 옮기고 플레이어 쪽을 보며 폭탄을 던진다.
z_L_B56C:
    ldy #$17                        ; 3:B56C dec (ix+017h)                      던지기 전 대기
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_B56F                     ; 3:B56F ret nz
    rts
r3_B56F:
    ldy #$01                        ; 3:B570 inc (ix+001h)                      +1: 상태 2 (정지)로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:B573 ld (ix+006h),000h                  +6 = 0: 이동을 멈춤
    cla
    sta (zIX),y
    ldy #$11                        ; 3:B577 ld (ix+011h),008h                  정지 시간 8틱 (돌아가서 바로 1 줄어 7이 됨)
    lda #$08
    sta (zIX),y
    jsr z_boss2_set_facing_shape    ; 3:B57B call boss2_set_facing_shape        플레이어 쪽을 보는 모양으로
    ldx #$23                        ; 3:B57E ld c,023h                          23h = 폭탄
    stx zC0
    jsr z_alloc_child_at_self       ; 3:B580 call alloc_child_at_self
    bne r3_B583                     ; 3:B583 ret z                              만들지 못했으면 소리도 없음
    rts
r3_B583:
    lda g_snd_ch0_id                ; 3:B584 ld a,(g_snd_ch0_id)
                                    ; 3:B587 or a
    bne r3_B588                     ; 3:B588 ret z                              채널 0이 비어 있으면 효과음 생략
    rts
r3_B588:
    lda #$1D                        ; 3:B589 ld a,01dh                          1Dh = 보스가 탄을 쏘는 효과음
    jmp sound_request_filtered      ; 3:B58B jp sound_request_filtered

; ---- alloc_child_at_self   원본 3:B58E  (원본 파일 758Eh)
; IX 객체와 같은 자리에 타입 C의 객체 A를 만든다. IX는 보존한다.
; 입력: IX = 부모, C = 타입. 출력: zero = 실패, A = g_alloc_ok. 파괴: A, BC, DE, HL, F
; 호출: boss2_attack_substate 두 곳 (B552h, B580h).
z_alloc_child_at_self:
    ldy #$05                        ; 3:B58E ld d,(ix+005h)                     부모의 X
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 3:B591 ld e,(ix+003h)                     부모의 Y
    lda (zIX),y
    sta zE0
    ldx zIX+1                       ; 3:B594 push ix                            object_a_alloc이 IX를 새 객체로 바꾸므로 보존
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc            ; 3:B596 call object_a_alloc
    plx                             ; 3:B599 pop ix
    stx zIX
    plx
    stx zIX+1
    lda g_alloc_ok                  ; 3:B59B ld a,(g_alloc_ok)                  1 = 성공, 0 = 실패
                                    ; 3:B59E and a                              결과를 zero 플래그로 전함
    rts                             ; 3:B59F ret

; ---- boss2_set_facing_shape   원본 3:B5A0  (원본 파일 75A0h)
; 凶鬼가 플레이어 쪽을 보게 한다. 입력: IX = 보스. 출력: +10h(모양). 파괴: A, B, F
; 플레이어가 왼쪽이면 36h, 오른쪽이거나 같은 X면 35h.
z_boss2_set_facing_shape:
    jsr z_cmp_player_x              ; 3:B5A0 call cmp_player_x                  carry = 플레이어가 왼쪽
    ldx #$35                        ; 3:B5A3 ld b,035h                          35h = 오른쪽을 보는 모양
    stx zB0
    bcc z_L_B5A8                    ; 3:B5A5 jr nc,L_B5A8
    inc zB0                         ; 3:B5A7 inc b                              36h = 왼쪽을 보는 모양
z_L_B5A8:
    ldy #$10                        ; 3:B5A8 ld (ix+010h),b                     +10h = 모양
    lda zB0
    sta (zIX),y
    rts                             ; 3:B5AB ret

; z_boss4_save_bg_x = 원본 3:B7C1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_boss4_save_bg_x:
    ldy #$05                        ; 3:B7C1 ld a,(ix+005h)
    lda (zIX),y
    sec                             ; 3:B7C4 sub 010h                           그림 왼쪽 = 보스 X - 10h
    sbc #$10
    sta zH1                         ; 3:B7C6 ld h,a                             H = 원본 X
    lda g_vscroll_px                ; 3:B7C7 ld a,(g_vscroll_px)                세로 스크롤을 더해 VRAM의 Y로 바꾼다
    ldy #$03                        ; 3:B7CA add a,(ix+003h)
    clc
    adc (zIX),y
    sec                             ; 3:B7CD sub 02fh                           그림 위쪽 = 보스 Y - 2Fh
    sbc #$2F
    sta zL1                         ; 3:B7CF ld l,a                             L = 원본 Y
    ldx #<$E040                     ; 3:B7D0 ld de,0e040h                       대상: X E0h, Y 40h
    stx zE1
    ldx #>$E040
    stx zD1
    ldx #<$2030                     ; 3:B7D3 ld bc,02030h                       폭 20h, 높이 30h
    stx zC1
    ldx #>$2030
    stx zB1
    lda #$04                        ; 3:B7D6 ld a,004h                          4 = 페이지 0에서 페이지 1로
    jmp vdp_copy_rect_wrap_sy_x     ; 3:B7D8 jp vdp_copy_rect_wrap_sy           원본이 256행 경계를 넘으면 둘로 나눠 복사

; ---- boss4_palette_flash   원본 3:B833  (원본 파일 7833h)
; 狂鬼가 탄에 맞은 틱에는 색 6~9를 흰색으로, 아니면 원래 색으로 매 틱 다시 정한다.
; 입력: IX = 보스. 호출: objA_upd_1E. 보스 그림은 그림 시트 (E0h, B0h)의 32x48 블록이라 팔레트로 점멸시킨다.
; 격파된 틱에 흰색으로 바뀐 색 6, 7, 9는 이 보스전 코드가 되돌리지 않는다.
z_boss4_palette_flash:
    ldy #$13                        ; 3:B833 ld a,(ix+013h)                     +13h = 이번 틱의 피격 표시
    lda (zIX),y
    and #$0B                        ; 3:B836 and 00bh                           탄에 맞은 비트만 본다 (bit2 = 플레이어 접촉은 제외)
    php                             ; 3:B838 ld hl,palette_boss4_normal         맞지 않았을 때의 색
    ldx #<(d_palette_boss4_normal)
    stx zL0
    ldx #>(d_palette_boss4_normal)
    stx zH0
    plp
    beq z_L_B840                    ; 3:B83B jr z,L_B840
    ldx #<(d_palette_boss4_hit)     ; 3:B83D ld hl,palette_boss4_hit            맞았을 때의 색
    stx zL0
    ldx #>(d_palette_boss4_hit)
    stx zH0
z_L_B840:
    jmp palette_load_list           ; 3:B840 jp palette_load_list

; ---- boss6_drop_projectiles   원본 3:BC5D  (원본 파일 7C5Dh)
; 怒鬼가 20h틱마다 탄 3발을 만든다: 곧장 떨어지는 27h 하나, 조준하는 28h 둘.
; 입력: IX = 보스. 호출: 상태 1, 2, 3 (BBECh, BC1Eh, BC38h). 파괴: A, BC, DE, HL, F
; IX를 보존하지 않는다. 탄을 만들면 IX는 마지막으로 잡은 객체 칸을 가리킨 채 돌아간다.
z_boss6_drop_projectiles:
    ldy #$17                        ; 3:BC5D dec (ix+017h)                      +17h = 다음 투하까지 남은 시간
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    beq r3_BC60                     ; 3:BC60 ret nz
    rts
r3_BC60:
    lda #$20                        ; 3:BC61 ld (ix+017h),020h                  다음 투하는 20h틱 뒤
    sta (zIX),y
    ldy #$05                        ; 3:BC65 ld d,(ix+005h)                     D = 발사 X
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 3:BC68 ld e,(ix+003h)                     E = 발사 Y
    lda (zIX),y
    sta zE0
    ldx #$27                        ; 3:BC6B ld c,027h                          27h = 곧장 떨어지는 탄
    stx zC0
    ldx zD0                         ; 3:BC6D push de
    phx
    ldx zE0
    phx
    jsr z_object_a_alloc            ; 3:BC6E call object_a_alloc                빈 칸이 있으면 IX가 새 객체로 바뀐다
    plx                             ; 3:BC71 pop de
    stx zE0
    plx
    stx zD0
    ldx #<$0228                     ; 3:BC72 ld bc,00228h                       B = 2발, C = 타입 28h
    stx zC0
    ldx #>$0228
    stx zB0
z_L_BC75:
    ldx zD0                         ; 3:BC75 push de                            만들 자리를 다시 쓰려고 보존
    phx
    ldx zE0
    phx
    ldx zB0                         ; 3:BC76 push bc
    phx
    ldx zC0
    phx
    jsr z_object_a_alloc_with_param ; 3:BC77 call object_a_alloc_with_param     B(2, 1)가 새 객체의 +15h에 들어가 목표 쪽을 가른다
    plx                             ; 3:BC7A pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 3:BC7B pop de
    stx zE0
    plx
    stx zD0
    dec zB0                         ; 3:BC7C djnz L_BC75
    bne z_L_BC75
    ldx #<g_boss_shot_no            ; 3:BC7E ld hl,g_boss_shot_no               다음 투하 때 28h의 조준 자리를 바꾸는 번호
    stx zL0
    ldx #>g_boss_shot_no
    stx zH0
    lda (zHL0)                      ; 3:BC81 inc (hl)
    inc a
    sta (zHL0)
    lda g_snd_ch0_id                ; 3:BC82 ld a,(g_snd_ch0_id)
                                    ; 3:BC85 or a
    bne r3_BC86                     ; 3:BC86 ret z                              채널 0이 비어 있으면 효과음 생략
    clc
    rts
r3_BC86:
    lda #$19                        ; 3:BC87 ld a,019h                          19h = 탄을 떨어뜨리는 효과음
    jmp sound_request_filtered      ; 3:BC89 jp sound_request_filtered

; ---- objA2A_box   원본 3:AD8A-AD8Dh  (원본 파일 6D8Ah, 4바이트)
; 타입 2Ah의 판정 상자 {dY, dX, 높이, 너비}.
d_objA2A_box:
    .byte $F1,$F8,$10,$10                           ; 3:AD8A  객체 기준 Y -15~0, X -8~+7

; ---- objA2B_box   원본 3:ADBD-ADC0h  (원본 파일 6DBDh, 4바이트)
; 타입 2Bh의 판정 상자 {dY, dX, 높이, 너비}.
d_objA2B_box:
    .byte $F6,$FD,$07,$07                           ; 3:ADBD  객체 기준 Y -10~-4, X -3~+3

; ---- objA30_box   원본 3:ADDE-ADE1h  (원본 파일 6DDEh, 4바이트)
; 타입 30h의 판정 상자 {dY, dX, 높이, 너비}.
d_objA30_box:
    .byte $F1,$F8,$10,$10                           ; 3:ADDE  객체 기준 Y -15~0, X -8~+7

; ---- objA21_param   원본 3:AFC4-AFCEh  (원본 파일 6FC4h, 11바이트)
; 타입 21h의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
; X는 8비트라 왼쪽 끝을 넘으면 화면 오른쪽으로 돌아 나온다.
d_objA21_param:
    .byte $00,$F0,$00,$F0,$01,$C8,$00,$00,$00,$4B,$07 ; 3:AFC4  Y 속도 -16, X 속도 -16, Y 가속 00C8h(+0.78), 그림 4Bh, 7틱

; ---- tbl_objA21_orbit   원본 3:B015-B02Ch  (원본 파일 7015h, 24바이트)
; 등장 장식의 궤도 {Y, X} 12점. objA_upd_21이 매 틱 한 점씩 옮긴다. 색인 0이 위쪽, 6이 아래쪽이다.
d_tbl_objA21_orbit:
    .byte $11,$77                                   ; 3:B015
    .byte $19,$69                                   ; 3:B017
    .byte $27,$61                                   ; 3:B019
    .byte $37,$61                                   ; 3:B01B
    .byte $46,$69                                   ; 3:B01D
    .byte $4E,$77                                   ; 3:B01F
    .byte $4E,$88                                   ; 3:B021
    .byte $49,$97                                   ; 3:B023
    .byte $37,$9F                                   ; 3:B025
    .byte $27,$9F                                   ; 3:B027
    .byte $19,$97                                   ; 3:B029
    .byte $11,$88                                   ; 3:B02B

; ---- tbl_boss1_explosions   원본 3:B0BF-B0CAh  (원본 파일 70BFh, 12바이트)
; 보스 1의 폭발 위치 {dY, dX} 6쌍. 격파된 자리에 더한다. boss_explode_at이 읽는다.
d_tbl_boss1_explosions:
    .byte $00,$00                                   ; 3:B0BF  0, 0
    .byte $F7,$F5                                   ; 3:B0C1  -9, -11
    .byte $F6,$01                                   ; 3:B0C3  -10, +1
    .byte $F8,$0B                                   ; 3:B0C5  -8, +11
    .byte $F0,$FB                                   ; 3:B0C7  -16, -5
    .byte $EE,$05                                   ; 3:B0C9  -18, +5

; ---- objA1B_param   원본 3:B0E8-B0F2h  (원본 파일 70E8h, 11바이트)
; 보스 1의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
d_objA1B_param:
    .byte $00,$00,$00,$08,$00,$00,$00,$00,$00,$2E,$40 ; 3:B0E8  X 속도 0800h(+8), 그림 2Eh, 등장 시간 64틱

; ---- objA1B_box   원본 3:B0F3-B0F6h  (원본 파일 70F3h, 4바이트)
; 보스 1 본체의 판정 상자 {dY, dX, 높이, 너비}.
d_objA1B_box:
    .byte $E1,$F6,$20,$19                           ; 3:B0F3  Y -31~0, X -10~+14

; ---- rec_boss1_move_0   원본 3:B24D-B24Fh  (원본 파일 724Dh, 3바이트)
; 보스 1의 이동 기록: 아래 {Y 속도, X 속도, 틱 수}. 속도는 정수부만. L_B23A가 읽는다.
d_rec_boss1_move_0:
    .byte $06,$00,$09                               ; 3:B24D  아래로 6픽셀씩 9틱

; ---- rec_boss1_move_1   원본 3:B250-B252h  (원본 파일 7250h, 3바이트)
; 보스 1의 이동 기록: 위 {Y 속도, X 속도, 틱 수}.
d_rec_boss1_move_1:
    .byte $FA,$00,$09                               ; 3:B250  위로 6픽셀씩 9틱

; ---- rec_boss1_move_2   원본 3:B253-B255h  (원본 파일 7253h, 3바이트)
; 보스 1의 이동 기록: 오른쪽 {Y 속도, X 속도, 틱 수}.
d_rec_boss1_move_2:
    .byte $00,$08,$09                               ; 3:B253  오른쪽으로 8픽셀씩 9틱

; ---- rec_boss1_move_3   원본 3:B256-B258h  (원본 파일 7256h, 3바이트)
; 보스 1의 이동 기록: 왼쪽 {Y 속도, X 속도, 틱 수}.
d_rec_boss1_move_3:
    .byte $00,$F8,$09                               ; 3:B256  왼쪽으로 8픽셀씩 9틱

; ---- objA24_param   원본 3:B29B-B2A5h  (원본 파일 729Bh, 11바이트)
; 타입 24h의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
d_objA24_param:
    .byte $00,$05,$00,$00,$01,$00,$00,$00,$00,$3E,$00 ; 3:B29B  Y 속도 0500h(+5), 가속 사용, 그림 3Eh

; ---- objA24_box   원본 3:B2A6-B2A9h  (원본 파일 72A6h, 4바이트)
; 타입 24h의 판정 상자 {dY, dX, 높이, 너비}.
d_objA24_box:
    .byte $E6,$F8,$1A,$10                           ; 3:B2A6  Y -26~-1, X -8~+7

; ---- tbl_boss3_explosions   원본 3:B2EC-B2F7h  (원본 파일 72ECh, 12바이트)
; 보스 3의 폭발 위치 {dY, dX} 6쌍. 격파된 자리에 더한다. boss_explode_at이 읽는다.
d_tbl_boss3_explosions:
    .byte $01,$FD                                   ; 3:B2EC  +1, -3
    .byte $FD,$05                                   ; 3:B2EE  -3, +5
    .byte $F9,$FA                                   ; 3:B2F0  -7, -6
    .byte $F7,$00                                   ; 3:B2F2  -9, 0
    .byte $F5,$06                                   ; 3:B2F4  -11, +6
    .byte $EF,$FF                                   ; 3:B2F6  -17, -1

; ---- objA1C_param   원본 3:B316-B320h  (원본 파일 7316h, 11바이트)
; 보스 3의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}.
d_objA1C_param:
    .byte $00,$00,$00,$04,$00,$00,$00,$00,$00,$31,$40 ; 3:B316  X 속도 0400h(+4), 그림 31h, 등장 시간 64틱

; ---- objA1C_box   원본 3:B321-B324h  (원본 파일 7321h, 4바이트)
; 보스 3 본체의 판정 상자 {dY, dX, 높이, 너비}. 몸통(짝 객체의 상자)보다 작아 탄에 맞는 곳이 좁다.
d_objA1C_box:
    .byte $F8,$F8,$07,$11                           ; 3:B321  Y -8~-2, X -8~+8

; ---- tbl_boss3_wave_dy   원본 3:B390-B39Dh  (원본 파일 7390h, 14바이트)
; 보스 3의 물결 이동용 Y 변위 14개(부호 있음, -7~+48). Y = 30h + 값.
; +17h가 짝수면 B390h + n, 홀수면 B39Dh - n을 읽는다 (n = 0~13).
d_tbl_boss3_wave_dy:
    .byte $F9,$FB,$FE,$02,$07,$0D,$14,$1B,$21,$26,$2A,$2D,$2F ; 3:B390  앞의 13개: 위에서 아래로

; d_tbl_boss3_wave_dy_last = 원본 3:B39D
d_tbl_boss3_wave_dy_last:
    .byte $30                                       ; 3:B39D  마지막 항목 = 거꾸로 읽을 때의 시작

; ---- objA29_param   원본 3:B407-B411h  (원본 파일 7407h, 11바이트)
; 타입 29h의 초기값 11바이트. obj_load_motion_template이 +07h~+11h에 복사한다.
; vy = 0100h(1.0), vx = FC00h(-4.0), 가속 켬(1), ay = 0, ax = 0050h(+0.3125), 모양 41h, 타이머 17h.
d_objA29_param:
    .byte $00,$01,$00,$FC,$01,$00,$00,$50,$00,$41,$17 ; 3:B407

; ---- objA29_box   원본 3:B412-B415h  (원본 파일 7412h, 4바이트)
; 타입 29h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
d_objA29_box:
    .byte $F1,$F8,$10,$10                           ; 3:B412

; ---- tbl_boss2_explosions   원본 3:B484-B48Fh  (원본 파일 7484h, 12바이트)
; 凶鬼 격파 폭발 6개의 위치. {dy, dx}, 죽은 자리(g_boss_dead_yx)에 더한다. boss_explode_at이 읽는다.
d_tbl_boss2_explosions:
    .byte $00,$FA                                   ; 3:B484  dy 0, dx -6
    .byte $FE,$06                                   ; 3:B486  dy -2, dx +6
    .byte $F6,$FF                                   ; 3:B488  dy -0Ah, dx -1
    .byte $F0,$F5                                   ; 3:B48A  dy -10h, dx -0Bh
    .byte $F1,$0A                                   ; 3:B48C  dy -0Fh, dx +0Ah
    .byte $ED,$02                                   ; 3:B48E  dy -13h, dx +2

; ---- objA1D_box   원본 3:B4BF-B4C2h  (원본 파일 74BFh, 4바이트)
; 凶鬼 본체의 판정 상자 {dy = -14h, dx = -9, 높이 0Bh, 폭 12h}.
d_objA1D_box:
    .byte $EC,$F7,$0B,$12                           ; 3:B4BF

; ---- objA22_box   원본 3:B5C2-B5C5h  (원본 파일 75C2h, 4바이트)
; 타입 22h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
d_objA22_box:
    .byte $F1,$F8,$10,$10                           ; 3:B5C2

; ---- objA23_param   원본 3:B5EB-B5F5h  (원본 파일 75EBh, 11바이트)
; 타입 23h의 초기값 11바이트 (+07h~+11h).
; vy = 0200h(2.0), vx = 0199h(약 1.6), 가속 켬, ay = 0, ax = FFEDh(약 -0.07), 모양 40h, 타이머 28h.
d_objA23_param:
    .byte $00,$02,$99,$01,$01,$00,$00,$ED,$FF,$40,$28 ; 3:B5EB

; ---- objA23_box   원본 3:B5F6-B5F9h  (원본 파일 75F6h, 4바이트)
; 타입 23h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
d_objA23_box:
    .byte $F1,$F8,$10,$10                           ; 3:B5F6

; ---- tbl_boss45_explosions   원본 3:B6D7-B6E6h  (원본 파일 76D7h, 16바이트)
; 狂鬼와 武鬼가 함께 쓰는 격파 폭발 8개의 위치. {dy, dx}, 죽은 자리에 더한다. boss_explode_at이 읽는다.
d_tbl_boss45_explosions:
    .byte $02,$03                                   ; 3:B6D7  dy +2, dx +3
    .byte $FB,$F8                                   ; 3:B6D9  dy -5, dx -8
    .byte $F5,$FF                                   ; 3:B6DB  dy -0Bh, dx -1
    .byte $EF,$09                                   ; 3:B6DD  dy -11h, dx +9
    .byte $E9,$F7                                   ; 3:B6DF  dy -17h, dx -9
    .byte $EB,$01                                   ; 3:B6E1  dy -15h, dx +1
    .byte $E2,$04                                   ; 3:B6E3  dy -1Eh, dx +4
    .byte $DE,$F9                                   ; 3:B6E5  dy -22h, dx -7

; ---- objA1E_box   원본 3:B70C-B70Fh  (원본 파일 770Ch, 4바이트)
; 狂鬼 본체의 판정 상자 {dy = -2Dh, dx = -7, 높이 0Ch, 폭 12h}.
d_objA1E_box:
    .byte $D3,$F9,$0C,$12                           ; 3:B70C

; ---- tbl_boss4_positions   원본 3:B79E-B7AFh  (원본 파일 779Eh, 18바이트)
; 狂鬼가 나타나는 위치 9개 {X, Y}. boss4_st3_relocate가 B79Ch + 2*n (n = 1~9)으로 읽는다.
; 항목 0은 B79Bh에 있는 jp의 피연산자이며 읽히지 않는다. +16h가 9에서 0으로 돌아가는 틱에도 A는 9라서
; 항목 9(B7AEh)가 쓰인다. 항목 9는 처음 나타나는 자리와 같다.
d_tbl_boss4_positions:
d_P_B79E:
    .byte $C0,$42                                   ; 3:B79E  [이식] 위 표의 첫 항목에 이름을 붙이려고 나눈 자리. 값은 원본과 같다.
    .byte $90,$59                                   ; 3:B7A0  [2] X 90h, Y 59h
    .byte $40,$4F                                   ; 3:B7A2  [3] X 40h, Y 4Fh
    .byte $60,$3C                                   ; 3:B7A4  [4] X 60h, Y 3Ch
    .byte $B0,$50                                   ; 3:B7A6  [5] X B0h, Y 50h
    .byte $70,$38                                   ; 3:B7A8  [6] X 70h, Y 38h
    .byte $A0,$45                                   ; 3:B7AA  [7] X A0h, Y 45h
    .byte $50,$5D                                   ; 3:B7AC  [8] X 50h, Y 5Dh
    .byte $80,$46                                   ; 3:B7AE

; ---- tbl_objA25_velocity   원본 3:B885-B8A0h  (원본 파일 7885h, 28바이트)
; 타입 25h의 속도 7개 {vx, vy}, 8.8 고정소수점, 속력 5.0. B881h + 4*g_boss_shot_no(1~7)로 읽는다.
; 1 = 오른쪽부터 4 = 아래를 거쳐 7 = 왼쪽까지 30도 간격이다.
d_tbl_objA25_velocity:
    .word $0500                                     ; 3:B885  [1] vx = +5.0
    .word $0000                                     ; 3:B887  vy = 0
    .word $0453                                     ; 3:B889  [2] vx = 약 +4.3
    .word $0280                                     ; 3:B88B  vy = +2.5
    .word $0280                                     ; 3:B88D  [3] vx = +2.5
    .word $0453                                     ; 3:B88F  vy = 약 +4.3
    .word $0000                                     ; 3:B891  [4] vx = 0
    .word $0500                                     ; 3:B893  vy = +5.0
    .word $FD80                                     ; 3:B895
    .word $0453                                     ; 3:B897
    .word $FBAD                                     ; 3:B899
    .word $0280                                     ; 3:B89B
    .word $FB00                                     ; 3:B89D
    .word $0000                                     ; 3:B89F

; ---- objA25_box   원본 3:B8A1-B8A4h  (원본 파일 78A1h, 4바이트)
; 타입 25h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
d_objA25_box:
    .byte $F1,$F8,$10,$10                           ; 3:B8A1

; ---- objA1F_box   원본 3:B903-B906h  (원본 파일 7903h, 4바이트)
; 武鬼 본체의 판정 상자 {dy = -2Ch, dx = -9, 높이 0Fh, 폭 12h}.
d_objA1F_box:
    .byte $D4,$F7,$0F,$12                           ; 3:B903

; ---- tbl_boss5_moves   원본 3:BA6A-BA89h  (원본 파일 7A6Ah, 32바이트)
; 武鬼의 이동 16가지 {도착할 자리, 속도 번호}. boss5_start_move이 BA68h + 2*이동 번호(1~16)로 읽는다.
; 1~3은 자리 1, 4~6은 자리 2, 7~10은 자리 3, 11~13은 자리 4, 14~16은 자리 5에서 출발한다.
; 9~16의 {자리, 속도}: {2,6} {4,2} {5,5} {1,7} {3,6} {3,0} {2,7} {4,1}.
d_tbl_boss5_moves:
d_P_BA6A:
    .byte $03,$04                                   ; 3:BA6A  [이식] 위 표의 첫 항목에 이름을 붙이려고 나눈 자리. 값은 원본과 같다.
    .byte $02,$05                                   ; 3:BA6C  [2] 자리 1 → 2, 왼쪽 아래
    .byte $04,$03                                   ; 3:BA6E  [3] 자리 1 → 4, 오른쪽 아래
    .byte $05,$03                                   ; 3:BA70  [4] 자리 2 → 5, 오른쪽 아래
    .byte $01,$01                                   ; 3:BA72  [5] 자리 2 → 1, 오른쪽 위
    .byte $03,$02                                   ; 3:BA74  [6] 자리 2 → 3, 오른쪽
    .byte $05,$04                                   ; 3:BA76  [7] 자리 3 → 5, 아래
    .byte $01,$00                                   ; 3:BA78  [8] 자리 3 → 1, 위 (선택되지 않음)
    .byte $02,$06                                   ; 3:BA7A
    .byte $04,$02                                   ; 3:BA7C
    .byte $05,$05                                   ; 3:BA7E
    .byte $01,$07                                   ; 3:BA80
    .byte $03,$06                                   ; 3:BA82
    .byte $03,$00                                   ; 3:BA84
    .byte $02,$07                                   ; 3:BA86
    .byte $04,$01                                   ; 3:BA88

; ---- tbl_boss5_velocity   원본 3:BA8A-BAA9h  (원본 파일 7A8Ah, 32바이트)
; 武鬼의 속도 8가지 {vx, vy}, 8.8 고정소수점. 0 위, 1 오른쪽 위, 2 오른쪽, 3 오른쪽 아래,
; 4 아래, 5 왼쪽 아래, 6 왼쪽, 7 왼쪽 위. 가로·세로는 6.0, 대각선의 세로 성분은 2.0.
d_tbl_boss5_velocity:
    .word $0000                                     ; 3:BA8A  [0] 위: vx = 0
    .word $FA00                                     ; 3:BA8C  vy = -6.0
    .word $0600                                     ; 3:BA8E  [1] 오른쪽 위: vx = +6.0
    .word $FE00                                     ; 3:BA90  vy = -2.0
    .word $0600                                     ; 3:BA92  [2] 오른쪽: vx = +6.0
    .word $0000                                     ; 3:BA94  vy = 0
    .word $0600                                     ; 3:BA96  [3] 오른쪽 아래: vx = +6.0
    .word $0200                                     ; 3:BA98  vy = +2.0
    .word $0000                                     ; 3:BA9A
    .word $0600                                     ; 3:BA9C
    .word $FA00                                     ; 3:BA9E
    .word $0200                                     ; 3:BAA0
    .word $FA00                                     ; 3:BAA2
    .word $0000                                     ; 3:BAA4
    .word $FA00                                     ; 3:BAA6
    .word $FE00                                     ; 3:BAA8

; ---- objA26_box   원본 3:BAE6-BAE9h  (원본 파일 7AE6h, 4바이트)
; 타입 26h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
; 뒤 2바이트(BAE8h)는 가로 속도 표의 기준 주소를 겸하지만 속도로 읽히지는 않는다.
d_objA26_box:
    .byte $F1,$F8                                   ; 3:BAE6  dy = -0Fh, dx = -8

; d_tbl_objA26_vx_base = 원본 3:BAE8
d_tbl_objA26_vx_base:
    .byte $10,$10                                   ; 3:BAE8  높이 10h, 폭 10h

; ---- tbl_objA26_vx   원본 3:BAEA-BAF3h  (원본 파일 7AEAh, 10바이트)
; 타입 26h의 가로 속도 5개 (8.8 고정소수점). objA_init_26이 BAE8h + 2*g_boss_shot_no(1~5)로 읽는다.
d_tbl_objA26_vx:
    .word $01B6                                     ; 3:BAEA  [1] 약 +1.7
    .word $FE4A                                     ; 3:BAEC  [2] 약 -1.7
    .word $FC94                                     ; 3:BAEE  [3] 약 -3.4
    .word $0000                                     ; 3:BAF0  [4] 0 (바로 아래로)
    .word $036C                                     ; 3:BAF2  [5] 약 +3.4

; ---- tbl_boss6_explosions   원본 3:BB65-BB78h  (원본 파일 7B65h, 20바이트)
; 怒鬼 격파 폭발 10개의 위치. {dy, dx}, 죽은 자리에 더한다. boss_explode_at이 읽는다.
d_tbl_boss6_explosions:
    .byte $01,$F8                                   ; 3:BB65  dy +1, dx -8
    .byte $FF,$0A                                   ; 3:BB67  dy -1, dx +0Ah
    .byte $FC,$02                                   ; 3:BB69  dy -4, dx +2
    .byte $F6,$FB                                   ; 3:BB6B  dy -0Ah, dx -5
    .byte $F1,$08                                   ; 3:BB6D  dy -0Fh, dx +8
    .byte $ED,$F9                                   ; 3:BB6F  dy -13h, dx -7
    .byte $EC,$02                                   ; 3:BB71  dy -14h, dx +2
    .byte $E3,$00                                   ; 3:BB73  dy -1Dh, dx 0
    .byte $E1,$09                                   ; 3:BB75
    .byte $DF,$F7                                   ; 3:BB77

; ---- objA20_param   원본 3:BBA5-BBAFh  (원본 파일 7BA5h, 11바이트)
; 怒鬼 본체의 초기값 11바이트 (+07h~+11h).
; vy = 0, vx = 0300h(3.0), 가속 끔, ay = 0, ax = 0, 모양 3Ah, 타이머 40h(등장 연출).
d_objA20_param:
    .byte $00,$00,$00,$03,$00,$00,$00,$00,$00,$3A,$40 ; 3:BBA5

; ---- objA20_box   원본 3:BBB0-BBB3h  (원본 파일 7BB0h, 4바이트)
; 怒鬼 본체의 판정 상자 {dy = -2Bh, dx = -6, 높이 0Eh, 폭 0Bh}.
d_objA20_box:
    .byte $D5,$FA,$0E,$0B                           ; 3:BBB0

; ---- objA27_box   원본 3:BCA2-BCA5h  (원본 파일 7CA2h, 4바이트)
; 타입 27h와 28h가 함께 쓰는 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}.
d_objA27_box:
    .byte $F1,$F8,$10,$10                           ; 3:BCA2

; ---- tbl_objA28_variant   원본 3:BCDE-BCEDh  (원본 파일 7CDEh, 16바이트)
; 타입 28h의 첫 목표 4가지. {시간, 목표 Y, 왼쪽 목표 X, 오른쪽 목표 X}. 색인 = g_boss_shot_no & 3.
d_tbl_objA28_variant:
    .byte $10,$50,$30,$D0                           ; 3:BCDE  [0] 10h틱, Y 50h, X 30h 또는 D0h
    .byte $10,$70,$30,$D0                           ; 3:BCE2  [1] 10h틱, Y 70h, X 30h 또는 D0h
    .byte $20,$C0,$30,$D0                           ; 3:BCE6  [2] 20h틱, Y C0h, X 30h 또는 D0h
    .byte $20,$B0,$30,$D0                           ; 3:BCEA  [3] 20h틱, Y B0h, X 30h 또는 D0h

; ---- rec_boss_intro_a   원본 3:AFA2-AFA4h  (원본 파일 6FA2h, 3바이트)
; 등장 장식 1의 기록 {타입, X, Y}. obj_a_alloc_from_3byte_record가 읽는다.
d_rec_boss_intro_a:
    .byte $21,$06,$5D                               ; 3:AFA2  타입 21h, X = 06h, Y = 5Dh

; ---- rec_boss_intro_b   원본 3:AFA5-AFA7h  (원본 파일 6FA5h, 3바이트)
; 등장 장식 2의 기록 {타입, X, Y}.
d_rec_boss_intro_b:
    .byte $21,$FA,$03                               ; 3:AFA5  타입 21h, X = FAh, Y = 03h

; ---- tbl_colors_boss_hit   원본 3:AE49-AE54h  (원본 파일 6E49h, 12바이트)
; 보스가 맞았을 때 쓰는 스프라이트 색 12개. AE26h에서 obj_write_sprite_colors에 넘긴다.
d_tbl_colors_boss_hit:
    .byte $0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C,$0C ; 3:AE49  모두 색 12

; ---- tbl_boss_item_by_stage   원본 3:AE9F-AEA3h  (원본 파일 6E9Fh, 5바이트)
; 스테이지 1~5의 보스가 주는 영목 번호 n (아이템 번호 = 1Bh + n). 기준 주소는 AE9Eh, 색인은 스테이지(1부터).
; 차례로 充(20h), 天(1Ch), 空(1Dh), 水(1Eh), 明(1Fh).
d_tbl_boss_item_by_stage:
    .byte $05,$01,$02,$03,$04                       ; 3:AE9F  스테이지 1~5

; ---- palette_boss4_normal   원본 3:B843-B84Fh  (원본 파일 7843h, 13바이트)
; 狂鬼의 평소 색 4개. {색 번호, 빨강·파랑, 초록}, FFh로 끝. palette_load_list가 읽는다.
d_palette_boss4_normal:
    .byte $06,$63,$05                               ; 3:B843  색 6: R6 G5 B3
    .byte $07,$31,$02                               ; 3:B846  색 7: R3 G2 B1
    .byte $08,$42,$02                               ; 3:B849  색 8: R4 G2 B2
    .byte $09,$42,$03                               ; 3:B84C  색 9: R4 G3 B2
    .byte $FF                                       ; 3:B84F  목록 끝

; ---- palette_boss4_hit   원본 3:B850-B85Ch  (원본 파일 7850h, 13바이트)
; 狂鬼가 맞았을 때의 색. 색 6~9를 모두 흰색(R7 G7 B7)으로. 형식은 위와 같다.
d_palette_boss4_hit:
    .byte $06,$77,$07                               ; 3:B850  색 6: 흰색
    .byte $07,$77,$07                               ; 3:B853  색 7: 흰색
    .byte $08,$77,$07                               ; 3:B856  색 8: 흰색
    .byte $09,$77,$07                               ; 3:B859  색 9: 흰색
    .byte $FF                                       ; 3:B85C  목록 끝
