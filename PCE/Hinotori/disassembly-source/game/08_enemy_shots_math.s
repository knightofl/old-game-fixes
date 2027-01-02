; =============================================================================================
; 적 탄 만들기와 조준, 각도·사인·곱셈
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- enemy_shot_spawn   원본 1:7845  (원본 파일 3845h)
; 적 탄 하나를 만든다. 빈 칸과 빈 스프라이트를 잡아 필드를 채우고 종류별 속도 설정으로 점프한다.
; 입력: E800h = 탄 종류(0이면 H = 객체 타입으로 결정), E801h = 위치, E805h = Y 속도, E807h = X 속도
; 종류: 1 = 준 속도 그대로, 2 = 플레이어 조준, 3 = 지역 13h에서만 벽 통과, 4 = X 가속을 쓰는 탄.
; 빈 칸이나 빈 스프라이트가 없으면 만들지 않는다. IX를 새 탄으로 바꾼다.
z_enemy_shot_spawn:
    lda g_scratch                   ; 1:7845 ld a,(g_scratch)                   지정한 탄 종류
                                    ; 1:7848 and a
    bne z_L_7856                    ; 1:7849 jr nz,L_7856                       종류가 지정되어 있음
    lda zH0                         ; 1:784B ld a,h                             객체 타입
    ldx #<(d_tbl_shot_kind_base)    ; 1:784C ld hl,tbl_shot_kind_base           타입별 탄 종류 (타입 01h~1Ah)
    stx zL0
    ldx #>(d_tbl_shot_kind_base)
    stx zH0
    jsr z_add_hl_a                  ; 1:784F call add_hl_a                      색인 = 타입
    lda (zHL0)                      ; 1:7852 ld a,(hl)
    sta g_scratch                   ; 1:7853 ld (g_scratch),a                   정해진 탄 종류

; 빈 탄 칸을 찾는다.
z_L_7856:
    ldx #<g_enemy_shots             ; 1:7856 ld hl,g_enemy_shots                적 탄 배열
    stx zL0
    ldx #>g_enemy_shots
    stx zH0
    ldx #<$0080                     ; 1:7859 ld de,00080h                       칸 간격
    stx zE0
    stz zD0
    ldx #$08                        ; 1:785C ld b,008h                          8칸
    stx zB0
    cla                             ; 1:785E xor a
z_L_785F:
    cmp (zHL0)                      ; 1:785F cp (hl)                            종류 0 = 빈 칸
    beq z_L_7866                    ; 1:7860 jr z,L_7866
    clc                             ; 1:7862 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:7863 djnz L_785F
    bne z_L_785F
    rts                             ; 1:7865 ret                                빈 칸이 없음

; 30번 스프라이트부터 앞으로 가며 빈 스프라이트를 찾는다.
z_L_7866:
    ldx zH0                         ; 1:7866 push hl                            IX = 새 탄
    phx
    ldx zL0
    phx
    plx                             ; 1:7867 pop ix
    stx zIX
    plx
    stx zIX+1
    ldx zL0                         ; 1:7869 ld (0e803h),hl                     obj_set_sprite_sat_slot이 쓰는 주소
    stx g_scratch+3
    ldx zH0
    stx g_scratch+3+1
    stz zE0                         ; 1:786C ld de,05000h                       D = 속성 버퍼 안의 거리(E628h 기준 50h), E = 항목 번호 0
    ldx #>$5000
    stx zD0
    ldx #<g_sprite_attrs_shotE      ; 1:786F ld hl,g_sprite_attrs_shotE         30번 스프라이트의 Y
    stx zL0
    ldx #>g_sprite_attrs_shotE
    stx zH0
    lda g_enemy_shot_sat_count      ; 1:7872 ld a,(g_enemy_shot_sat_count)      이 지역에서 적 탄에 허용된 스프라이트 수
    sta zB0                         ; 1:7875 ld b,a                             검사할 개수
z_L_7876:
    lda (zHL0)                      ; 1:7876 ld a,(hl)                          스프라이트 Y
    cmp #$E0                        ; 1:7877 cp 0e0h                            E0h = 비어 있음
    beq z_L_7886                    ; 1:7879 jr z,L_7886
    dec zD0                         ; 1:787B dec d                              거리도 한 항목(4바이트)만큼 앞으로
    dec zD0                         ; 1:787C dec d
    dec zD0                         ; 1:787D dec d
    dec zD0                         ; 1:787E dec d
    dec zL0                         ; 1:787F dec l                              앞 스프라이트로
    dec zL0                         ; 1:7880 dec l
    dec zL0                         ; 1:7881 dec l
    dec zL0                         ; 1:7882 dec l
    dec zB0                         ; 1:7883 djnz L_7876
    bne z_L_7876
    rts                             ; 1:7885 ret                                빈 스프라이트가 없음

; 스프라이트를 잡고 탄의 필드를 채운다.
z_L_7886:
    lda #$E1                        ; 1:7886 ld (hl),0e1h                       E1h = 사용 중이지만 아직 화면 밖
    sta (zHL0)
    jsr z_obj_set_sprite_sat_slot   ; 1:7888 call obj_set_sprite_sat_slot       +21h = 스프라이트까지의 거리 D
    ldx g_scratch+3                 ; 1:788B ld hl,(0e803h)                     새 탄 칸의 시작
    stx zL0
    ldx g_scratch+3+1
    stx zH0
    lda g_scratch                   ; 1:788E ld a,(g_scratch)                   탄 종류
    sta (zHL0)                      ; 1:7891 ld (hl),a                          +0 = 종류
    cla                             ; 1:7892 xor a
    inc zL0                         ; 1:7893 inc l
    sta (zHL0)                      ; 1:7894 ld (hl),a                          +1을 0으로
    ldx g_scratch+1                 ; 1:7895 ld de,(0e801h)                     E = 발사 Y, D = 발사 X
    stx zE0
    ldx g_scratch+1+1
    stx zD0
    inc zL0                         ; 1:7899 inc l
    sta (zHL0)                      ; 1:789A ld (hl),a                          +2 = Y 소수부 0
    inc zL0                         ; 1:789B inc l
    sax                             ; 1:789C ld (hl),e                          +3 = Y 정수부
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:789D inc l
    sta (zHL0)                      ; 1:789E ld (hl),a                          +4 = X 소수부 0
    inc zL0                         ; 1:789F inc l
    sax                             ; 1:78A0 ld (hl),d                          +5 = X 정수부
    lda zD0
    sta (zHL0)
    sax
    inc zL0                         ; 1:78A1 inc l
    sax                             ; 1:78A2 ld (hl),001h                       +6 = 이동 사용
    lda #$01
    sta (zHL0)
    sax
    inc zL0                         ; 1:78A4 inc l
    ldx g_scratch+5                 ; 1:78A5 ld de,(0e805h)                     Y 속도
    stx zE0
    ldx g_scratch+5+1
    stx zD0
    sax                             ; 1:78A9 ld (hl),e                          +7, +8 = Y 속도
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:78AA inc l
    sax                             ; 1:78AB ld (hl),d
    lda zD0
    sta (zHL0)
    sax
    ldx g_scratch+7                 ; 1:78AC ld de,(0e807h)                     X 속도
    stx zE0
    ldx g_scratch+7+1
    stx zD0
    inc zL0                         ; 1:78B0 inc l
    sax                             ; 1:78B1 ld (hl),e                          +9, +0Ah = X 속도
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:78B2 inc l
    sax                             ; 1:78B3 ld (hl),d
    lda zD0
    sta (zHL0)
    sax
    ldy #$0B                        ; 1:78B4 ld (ix+00bh),a                     +0Bh = 0: 가속 없음
    sta (zIX),y
    ldy #$10                        ; 1:78B7 ld (ix+010h),03ch                  +10h = 모양 번호 3Ch
    sax
    lda #$3C
    sta (zIX),y
    sax
    ldy #$11                        ; 1:78BB ld (ix+011h),a                     +11h = 0: 지형에 막힘
    sta (zIX),y
    ldy #$20                        ; 1:78BE ld (ix+020h),001h                  +20h = 스프라이트 한 장
    lda #$01
    sta (zIX),y
    ldy #$25                        ; 1:78C2 ld (ix+025h),00ah                  +25h = 스프라이트 색 0Ah
    lda #$0A
    sta (zIX),y
    lda (zIX)                       ; 1:78C6 ld a,(ix+000h)                     탄 종류
    dec a                           ; 1:78C9 dec a                              표는 종류 1부터 시작
    asl a                           ; 1:78CA call jump_inline_table             뒤의 tbl_shot_setup으로 점프 (돌아오지 않음)
    tax
    jmp (t_1_78CA,x)

; ---- calc_aimed_velocity   원본 1:7946  (원본 파일 3946h)
; 기본 속력 58h로 플레이어 조준 속도를 구한다. 아래 calc_aimed_velocity_with_speed로 이어진다.
z_calc_aimed_velocity:
    lda #$58                        ; 1:7946 ld a,058h                          속력 58h: 최대 약 2.7픽셀/틱

; ---- calc_aimed_velocity_with_speed   원본 1:7948  (원본 파일 3948h)
; 객체에서 플레이어로 향하는 속도를 구한다.
; 입력: IX = 객체, A = 속력. F0h 미만이면 g_rank를 더하고, F0h 이상이면 그대로 쓴다.
; 출력: HL = Y 속도, DE = X 속도(부호 있는 8.8). 파괴: AF, BC.
; 최종 속도 = 속력 × 사인값(0~FFh) / 32. 각도를 구한 뒤 aim_velocity_from_angle로 이어진다.
z_calc_aimed_velocity_with_speed:
    ldy #$03                        ; 1:7948 ld e,(ix+003h)                     E = 출발점 Y
    sax
    lda (zIX),y
    sta zE0
    sax
    ldy #$05                        ; 1:794B ld d,(ix+005h)                     D = 출발점 X
    sax
    lda (zIX),y
    sta zD0
    sax
    cmp #$F0                        ; 1:794E cp 0f0h                            F0h 이상은 난이도와 무관한 고정 속력
    bcs z_L_7956                    ; 1:7950 jr nc,L_7956                       F0h 이상이면 랭크를 더하지 않음
    ldx #<g_rank                    ; 1:7952 ld hl,g_rank                       난이도 랭크만큼 빨라짐
    stx zL0
    ldx #>g_rank
    stx zH0
    clc                             ; 1:7955 add a,(hl)
    adc (zHL0)
z_L_7956:
    sta g_scratch                   ; 1:7956 ld (g_scratch),a                   g_scratch(E800h) = 속력
    jsr z_calc_aim_angle_to_player  ; 1:7959 call calc_aim_angle_to_player      E801h/E802h = 방향 부호, E808h = 각도

; ---- aim_velocity_from_angle   원본 1:795C  (원본 파일 395Ch)
; 구해 둔 각도와 부호로 속도 두 성분을 만든다. aim_velocity_at_point(7169h)도 부른다.
; 입력: E800h = 속력, E801h = 위쪽이면 1, E802h = 왼쪽이면 1, E808h = 각도(0 수평 ~ 40h 수직).
; 출력: HL = Y 속도, DE = X 속도(8.8).
z_aim_velocity_from_angle:
    lda g_scratch+8                 ; 1:795C ld a,(0e808h)                      각도 θ (01h~3Eh)
    sta zE0                         ; 1:795F ld e,a
    stz zD0                         ; 1:7960 ld d,000h
    lda zE0                         ; 1:7962 ld a,e
    sec                             ; 1:7963 sub 03fh                           A = 3Fh - θ: 코사인용 색인
    sbc #$3F
    eor #$FF                        ; 1:7965 neg                                부호를 바꾸면 3Fh - θ
    inc a
    ldx #<(d_tbl_sine)              ; 1:7967 ld hl,tbl_sine                     4분원 사인 표
    stx zL0
    ldx #>(d_tbl_sine)
    stx zH0
    ldx zH0                         ; 1:796A push hl
    phx
    ldx zL0
    phx
    clc                             ; 1:796B add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    sax                             ; 1:796C ld c,(hl)                          C = sin θ 값
    lda (zHL0)
    sta zC0
    sax
    plx                             ; 1:796D pop hl
    stx zL0
    plx
    stx zH0
    sta zE0                         ; 1:796E ld e,a
    clc                             ; 1:796F add hl,de                          같은 표를 코사인용 색인으로 읽음
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 1:7970 ld a,(hl)                          A = sin(3Fh - θ), 곧 cos θ
    sta g_scratch+7                 ; 1:7971 ld (0e807h),a                      코사인값을 E807h에 보관
    ldx zC0                         ; 1:7974 ld e,c                             E = sin θ를 곱할 값으로
    stx zE0
    jsr z_scale_speed_by_sine       ; 1:7975 call scale_speed_by_sine           DE = 속력 × sin θ / 32
    lda g_scratch+1                 ; 1:7978 ld a,(0e801h)                      목표가 위쪽인가
                                    ; 1:797B and a
    beq r1_797C                     ; 1:797C call nz,neg_de                     위쪽이면 Y 속도를 음수로
    jsr z_neg_de
r1_797C:
    ldx zE0                         ; 1:797F ld (0e803h),de                     Y 속도를 E803h에 보관
    stx g_scratch+3
    ldx zD0
    stx g_scratch+3+1
    lda g_scratch+7                 ; 1:7983 ld a,(0e807h)                      E = cos θ를 곱할 값으로
    sta zE0                         ; 1:7986 ld e,a
    jsr z_scale_speed_by_sine       ; 1:7987 call scale_speed_by_sine           DE = 속력 × cos θ / 32
    lda g_scratch+2                 ; 1:798A ld a,(0e802h)                      목표가 왼쪽인가
                                    ; 1:798D and a
    beq r1_798E                     ; 1:798E call nz,neg_de                     왼쪽이면 X 속도를 음수로
    jsr z_neg_de
    bra r1_798E_2
r1_798E:
    clc
r1_798E_2:
    ldx g_scratch+3                 ; 1:7991 ld hl,(0e803h)                     HL = Y 속도, DE = X 속도로 반환
    stx zL0
    ldx g_scratch+3+1
    stx zH0
    rts                             ; 1:7994 ret

; z_calc_aimed_velocity_with_speed_x = 원본 1:7948 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_calc_aimed_velocity_with_speed_x:
    ldy #$03                        ; 1:7948 ld e,(ix+003h)                     E = 출발점 Y
    sax
    lda (zIX),y
    sta zE1
    sax
    ldy #$05                        ; 1:794B ld d,(ix+005h)                     D = 출발점 X
    sax
    lda (zIX),y
    sta zD1
    sax
    cmp #$F0                        ; 1:794E cp 0f0h                            F0h 이상은 난이도와 무관한 고정 속력
    bcs z_L_7956_x                  ; 1:7950 jr nc,L_7956                       F0h 이상이면 랭크를 더하지 않음
    ldx #<g_rank                    ; 1:7952 ld hl,g_rank                       난이도 랭크만큼 빨라짐
    stx zL1
    ldx #>g_rank
    stx zH1
    clc                             ; 1:7955 add a,(hl)
    adc (zHL1)

; z_L_7956_x = 원본 1:7956 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7956_x:
    sta g_scratch                   ; 1:7956 ld (g_scratch),a                   g_scratch(E800h) = 속력
    jsr z_calc_aim_angle_to_player_x ; 1:7959 call calc_aim_angle_to_player      E801h/E802h = 방향 부호, E808h = 각도

; z_aim_velocity_from_angle_x = 원본 1:795C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_aim_velocity_from_angle_x:
    lda g_scratch+8                 ; 1:795C ld a,(0e808h)                      각도 θ (01h~3Eh)
    sta zE1                         ; 1:795F ld e,a
    stz zD1                         ; 1:7960 ld d,000h
    lda zE1                         ; 1:7962 ld a,e
    sec                             ; 1:7963 sub 03fh                           A = 3Fh - θ: 코사인용 색인
    sbc #$3F
    eor #$FF                        ; 1:7965 neg                                부호를 바꾸면 3Fh - θ
    inc a
    ldx #<(d_tbl_sine)              ; 1:7967 ld hl,tbl_sine                     4분원 사인 표
    stx zL1
    ldx #>(d_tbl_sine)
    stx zH1
    ldx zH1                         ; 1:796A push hl
    phx
    ldx zL1
    phx
    clc                             ; 1:796B add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    sax                             ; 1:796C ld c,(hl)                          C = sin θ 값
    lda (zHL1)
    sta zC1
    sax
    plx                             ; 1:796D pop hl
    stx zL1
    plx
    stx zH1
    sta zE1                         ; 1:796E ld e,a
    clc                             ; 1:796F add hl,de                          같은 표를 코사인용 색인으로 읽음
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 1:7970 ld a,(hl)                          A = sin(3Fh - θ), 곧 cos θ
    sta g_scratch+7                 ; 1:7971 ld (0e807h),a                      코사인값을 E807h에 보관
    ldx zC1                         ; 1:7974 ld e,c                             E = sin θ를 곱할 값으로
    stx zE1
    jsr z_scale_speed_by_sine_x     ; 1:7975 call scale_speed_by_sine           DE = 속력 × sin θ / 32
    lda g_scratch+1                 ; 1:7978 ld a,(0e801h)                      목표가 위쪽인가
                                    ; 1:797B and a
    beq r1_797C_2                   ; 1:797C call nz,neg_de                     위쪽이면 Y 속도를 음수로
    jsr z_neg_de_x
r1_797C_2:
    ldx zE1                         ; 1:797F ld (0e803h),de                     Y 속도를 E803h에 보관
    stx g_scratch+3
    ldx zD1
    stx g_scratch+3+1
    lda g_scratch+7                 ; 1:7983 ld a,(0e807h)                      E = cos θ를 곱할 값으로
    sta zE1                         ; 1:7986 ld e,a
    jsr z_scale_speed_by_sine_x     ; 1:7987 call scale_speed_by_sine           DE = 속력 × cos θ / 32
    lda g_scratch+2                 ; 1:798A ld a,(0e802h)                      목표가 왼쪽인가
                                    ; 1:798D and a
    beq r1_798E_3                   ; 1:798E call nz,neg_de                     왼쪽이면 X 속도를 음수로
    jsr z_neg_de_x
r1_798E_3:
    ldx g_scratch+3                 ; 1:7991 ld hl,(0e803h)                     HL = Y 속도, DE = X 속도로 반환
    stx zL1
    ldx g_scratch+3+1
    stx zH1
    rts                             ; 1:7994 ret

; ---- calc_aim_angle_to_player   원본 1:7995  (원본 파일 3995h)
; 점(D = X, E = Y)에서 플레이어로 향하는 각도를 구한다. 목표 좌표를 채우고 calc_aim_angle_to_point로 이어진다.
z_calc_aim_angle_to_player:
    lda g_player_y                  ; 1:7995 ld a,(g_player_y)                  목표 Y(E80Ah) = 플레이어 Y
    sta g_scratch+10                ; 1:7998 ld (0e80ah),a
    lda g_player_x                  ; 1:799B ld a,(g_player_x)                  목표 X(E80Bh) = 플레이어 X
    sta g_scratch+11                ; 1:799E ld (0e80bh),a

; ---- calc_aim_angle_to_point   원본 1:79A1  (원본 파일 39A1h)
; 점(D = X, E = Y)에서 목표(E80Bh = X, E80Ah = Y)로 향하는 각도를 표로 구한다. 파괴: AF, BC, E, HL.
; 출력: E801h = 목표가 위면 1, E802h = 왼쪽이면 1, E808h = 각도(0 수평 ~ 40h 수직).
; E809h(= A) = 전 방향 각도: 0 오른쪽, 40h 아래, 80h 왼쪽, C0h 위. E809h를 읽는 코드는 찾지 못함.
; 거리를 32픽셀 단위 8단계로만 나누므로 각도는 대략값이다.
z_calc_aim_angle_to_point:
    ldx #<$3F01                     ; 1:79A1 ld hl,0e801h                       HL = Y 부호 자리
    stx zL0
    ldx #>$3F01
    stx zH0
    cla                             ; 1:79A4 ld (hl),000h                       우선 아래쪽(0)으로 둠
    sta (zHL0)
    lda g_scratch+10                ; 1:79A6 ld a,(0e80ah)                      목표 Y
    sec                             ; 1:79A9 sub e                              dy = 목표 Y - 출발 Y
    sbc zE0
    bcc j1_79AA                     ; 1:79AA jr nc,L_79AF                       carry가 없으면 목표가 아래(또는 같은 높이)
    clc
    bra z_L_79AF
j1_79AA:
    eor #$FF                        ; 1:79AC neg                                음수면 부호를 바꿔 |dy|
    clc
    adc #$01
    sax                             ; 1:79AE inc (hl)                           E801h = 1: 목표가 위
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    bcs n1_79AEa
    sec
    bra n1_79AEb
n1_79AEa: clc
n1_79AEb:
z_L_79AF:
    inc zL0                         ; 1:79AF inc hl                             HL = X 부호 자리(E802h)
    bne m1_79AF
    inc zH0
m1_79AF:
    sax                             ; 1:79B0 ld (hl),000h                       우선 오른쪽(0)으로 둠
    cla
    sta (zHL0)
    sax
    ror a                           ; 1:79B2 rra                                두 번 오른쪽으로 밀고 38h를 남기면 (|dy| / 32) × 8
    ror a                           ; 1:79B3 rra
    and #$38                        ; 1:79B4 and 038h                           회전으로 섞인 carry도 여기서 버려짐
    sta zE0                         ; 1:79B6 ld e,a                             E = 표의 행 위치
    lda g_scratch+11                ; 1:79B7 ld a,(0e80bh)                      목표 X
    sec                             ; 1:79BA sub d                              dx = 목표 X - 출발 X
    sbc zD0
    bcc j1_79BB                     ; 1:79BB jr nc,L_79C0                       carry가 없으면 목표가 오른쪽(또는 같은 X)
    clc
    bra z_L_79C0
j1_79BB:
    eor #$FF                        ; 1:79BD neg                                음수면 부호를 바꿔 |dx|
    clc
    adc #$01
    sax                             ; 1:79BF inc (hl)                           E802h = 1: 목표가 왼쪽
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    bcs n1_79BFa
    sec
    bra n1_79BFb
n1_79BFa: clc
n1_79BFb:
z_L_79C0:
    ror a                           ; 1:79C0 rra                                다섯 번 밀어 |dx| / 32
    ror a                           ; 1:79C1 rra
    ror a                           ; 1:79C2 rra
    ror a                           ; 1:79C3 rra
    ror a                           ; 1:79C4 rra
    and #$07                        ; 1:79C5 and 007h                           열 0~7만 남김
    clc                             ; 1:79C7 add a,e                            색인 = 행 × 8 + 열
    adc zE0
    ldx #<(d_tbl_atan)              ; 1:79C8 ld hl,tbl_atan                     8×8 각도 표
    stx zL0
    ldx #>(d_tbl_atan)
    stx zH0
    jsr z_add_hl_a                  ; 1:79CB call add_hl_a
    lda (zHL0)                      ; 1:79CE ld a,(hl)                          A = 1사분면 각도
    sta g_scratch+8                 ; 1:79CF ld (0e808h),a                      속도 계산이 읽는 각도
    sta zC0                         ; 1:79D2 ld c,a                             C에 θ를 보관
    ldx g_scratch+1                 ; 1:79D3 ld hl,(0e801h)                     L = Y 부호, H = X 부호
    stx zL0
    ldx g_scratch+1+1
    stx zH0
    lda zH0                         ; 1:79D6 ld a,h
    stz zB0                         ; 1:79D7 ld b,000h                          기본은 오른쪽: 더할 값 0
                                    ; 1:79D9 and a                              X 부호 검사
    beq z_L_79DE                    ; 1:79DA jr z,L_79DE                        오른쪽이면 그대로
    ldx #$80                        ; 1:79DC ld b,080h                          왼쪽이면 80h(반 바퀴)를 더함
    stx zB0
z_L_79DE:
    cmp zL0                         ; 1:79DE cp l                               두 부호가 같은가
    php                             ; 1:79DF ld a,c                             A = θ (플래그는 유지)
    lda zC0
    plp
    beq z_L_79E4                    ; 1:79E0 jr z,L_79E4                        같으면 +θ
    eor #$FF                        ; 1:79E2 neg                                다르면 -θ
    inc a
z_L_79E4:
    clc                             ; 1:79E4 add a,b                            오른쪽 아래 θ, 왼쪽 위 80h+θ, 오른쪽 위 -θ, 왼쪽 아래 80h-θ
    adc zB0
    sta g_scratch+9                 ; 1:79E5 ld (0e809h),a                      전 방향 각도 (읽는 코드를 찾지 못함)
    rts                             ; 1:79E8 ret

; z_calc_aim_angle_to_player_x = 원본 1:7995 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_calc_aim_angle_to_player_x:
    lda g_player_y                  ; 1:7995 ld a,(g_player_y)                  목표 Y(E80Ah) = 플레이어 Y
    sta g_scratch+10                ; 1:7998 ld (0e80ah),a
    lda g_player_x                  ; 1:799B ld a,(g_player_x)                  목표 X(E80Bh) = 플레이어 X
    sta g_scratch+11                ; 1:799E ld (0e80bh),a

; z_calc_aim_angle_to_point_x = 원본 1:79A1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_calc_aim_angle_to_point_x:
    ldx #<$3F01                     ; 1:79A1 ld hl,0e801h                       HL = Y 부호 자리
    stx zL1
    ldx #>$3F01
    stx zH1
    cla                             ; 1:79A4 ld (hl),000h                       우선 아래쪽(0)으로 둠
    sta (zHL1)
    lda g_scratch+10                ; 1:79A6 ld a,(0e80ah)                      목표 Y
    sec                             ; 1:79A9 sub e                              dy = 목표 Y - 출발 Y
    sbc zE1
    bcc j1_79AA_2                   ; 1:79AA jr nc,L_79AF                       carry가 없으면 목표가 아래(또는 같은 높이)
    clc
    bra z_L_79AF_x
j1_79AA_2:
    eor #$FF                        ; 1:79AC neg                                음수면 부호를 바꿔 |dy|
    clc
    adc #$01
    sax                             ; 1:79AE inc (hl)                           E801h = 1: 목표가 위
    lda (zHL1)
    inc a
    sta (zHL1)
    sax
    bcs n1_79AEa_2
    sec
    bra n1_79AEb_2
n1_79AEa_2: clc
n1_79AEb_2:

; z_L_79AF_x = 원본 1:79AF (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_79AF_x:
    inc zL1                         ; 1:79AF inc hl                             HL = X 부호 자리(E802h)
    bne m1_79AF_2
    inc zH1
m1_79AF_2:
    sax                             ; 1:79B0 ld (hl),000h                       우선 오른쪽(0)으로 둠
    cla
    sta (zHL1)
    sax
    ror a                           ; 1:79B2 rra                                두 번 오른쪽으로 밀고 38h를 남기면 (|dy| / 32) × 8
    ror a                           ; 1:79B3 rra
    and #$38                        ; 1:79B4 and 038h                           회전으로 섞인 carry도 여기서 버려짐
    sta zE1                         ; 1:79B6 ld e,a                             E = 표의 행 위치
    lda g_scratch+11                ; 1:79B7 ld a,(0e80bh)                      목표 X
    sec                             ; 1:79BA sub d                              dx = 목표 X - 출발 X
    sbc zD1
    bcc j1_79BB_2                   ; 1:79BB jr nc,L_79C0                       carry가 없으면 목표가 오른쪽(또는 같은 X)
    clc
    bra z_L_79C0_x
j1_79BB_2:
    eor #$FF                        ; 1:79BD neg                                음수면 부호를 바꿔 |dx|
    clc
    adc #$01
    sax                             ; 1:79BF inc (hl)                           E802h = 1: 목표가 왼쪽
    lda (zHL1)
    inc a
    sta (zHL1)
    sax
    bcs n1_79BFa_2
    sec
    bra n1_79BFb_2
n1_79BFa_2: clc
n1_79BFb_2:

; z_L_79C0_x = 원본 1:79C0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_79C0_x:
    ror a                           ; 1:79C0 rra                                다섯 번 밀어 |dx| / 32
    ror a                           ; 1:79C1 rra
    ror a                           ; 1:79C2 rra
    ror a                           ; 1:79C3 rra
    ror a                           ; 1:79C4 rra
    and #$07                        ; 1:79C5 and 007h                           열 0~7만 남김
    clc                             ; 1:79C7 add a,e                            색인 = 행 × 8 + 열
    adc zE1
    ldx #<(d_tbl_atan)              ; 1:79C8 ld hl,tbl_atan                     8×8 각도 표
    stx zL1
    ldx #>(d_tbl_atan)
    stx zH1
    jsr z_add_hl_a_x                ; 1:79CB call add_hl_a
    lda (zHL1)                      ; 1:79CE ld a,(hl)                          A = 1사분면 각도
    sta g_scratch+8                 ; 1:79CF ld (0e808h),a                      속도 계산이 읽는 각도
    sta zC1                         ; 1:79D2 ld c,a                             C에 θ를 보관
    ldx g_scratch+1                 ; 1:79D3 ld hl,(0e801h)                     L = Y 부호, H = X 부호
    stx zL1
    ldx g_scratch+1+1
    stx zH1
    lda zH1                         ; 1:79D6 ld a,h
    stz zB1                         ; 1:79D7 ld b,000h                          기본은 오른쪽: 더할 값 0
                                    ; 1:79D9 and a                              X 부호 검사
    beq z_L_79DE_x                  ; 1:79DA jr z,L_79DE                        오른쪽이면 그대로
    ldx #$80                        ; 1:79DC ld b,080h                          왼쪽이면 80h(반 바퀴)를 더함
    stx zB1

; z_L_79DE_x = 원본 1:79DE (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_79DE_x:
    cmp zL1                         ; 1:79DE cp l                               두 부호가 같은가
    php                             ; 1:79DF ld a,c                             A = θ (플래그는 유지)
    lda zC1
    plp
    beq z_L_79E4_x                  ; 1:79E0 jr z,L_79E4                        같으면 +θ
    eor #$FF                        ; 1:79E2 neg                                다르면 -θ
    inc a

; z_L_79E4_x = 원본 1:79E4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_79E4_x:
    clc                             ; 1:79E4 add a,b                            오른쪽 아래 θ, 왼쪽 위 80h+θ, 오른쪽 위 -θ, 왼쪽 아래 80h-θ
    adc zB1
    sta g_scratch+9                 ; 1:79E5 ld (0e809h),a                      전 방향 각도 (읽는 코드를 찾지 못함)
    rts                             ; 1:79E8 ret

; ---- neg_de   원본 1:79E9  (원본 파일 39E9h)
; DE의 부호를 바꾼다(2의 보수). 파괴: A. 뱅크 3에서도 부른다.
z_neg_de:
    lda zD0                         ; 1:79E9 ld a,d
    eor #$FF                        ; 1:79EA cpl                                비트를 뒤집고
    sta zD0                         ; 1:79EB ld d,a
    lda zE0                         ; 1:79EC ld a,e
    eor #$FF                        ; 1:79ED cpl
    sta zE0                         ; 1:79EE ld e,a
    inc zE0                         ; 1:79EF inc de                             1을 더해 부호 반전
    bne m1_79EF
    inc zD0
m1_79EF:
    rts                             ; 1:79F0 ret

; z_neg_de_x = 원본 1:79E9 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_neg_de_x:
    lda zD1                         ; 1:79E9 ld a,d
    eor #$FF                        ; 1:79EA cpl                                비트를 뒤집고
    sta zD1                         ; 1:79EB ld d,a
    lda zE1                         ; 1:79EC ld a,e
    eor #$FF                        ; 1:79ED cpl
    sta zE1                         ; 1:79EE ld e,a
    inc zE1                         ; 1:79EF inc de                             1을 더해 부호 반전
    bne m1_79EF_2
    inc zD1
m1_79EF_2:
    rts                             ; 1:79F0 ret

; ---- scale_speed_by_sine   원본 1:79F1  (원본 파일 39F1h)
; 속력에 사인값을 곱해 속도로 바꾼다. DE = (g_scratch × E) >> 5.
; 입력: g_scratch(E800h) = 속력, E = 사인값(0~FFh). 출력: DE = 속도(8.8). 파괴: AF, B, HL.
z_scale_speed_by_sine:
    lda g_scratch                   ; 1:79F1 ld a,(g_scratch)                   H = 속력
    sta zH0                         ; 1:79F4 ld h,a
    jsr z_mul8_h_by_e               ; 1:79F5 call mul8_h_by_e                   HL = 속력 × 사인값
    cla                             ; 1:79F8 xor a                              A = 17번째 이후의 비트를 받을 자리
    asl zL0                         ; 1:79F9 add hl,hl                          A:HL을 세 번 왼쪽으로 밀어 × 8
    rol zH0
    rol a                           ; 1:79FA adc a,a                            넘친 비트를 A에 모음
    asl zL0                         ; 1:79FB add hl,hl
    rol zH0
    rol a                           ; 1:79FC adc a,a
    asl zL0                         ; 1:79FD add hl,hl
    rol zH0
    rol a                           ; 1:79FE adc a,a
    ldx zH0                         ; 1:79FF ld l,h                             하위 바이트를 버려 / 256, 합쳐서 >> 5
    stx zL0
    sta zH0                         ; 1:7A00 ld h,a                             넘친 비트가 속도의 정수부가 됨
    ldx zL0                         ; 1:7A01 ex de,hl                           결과를 DE로
    stx zE0
    ldx zH0
    stx zD0
    rts                             ; 1:7A02 ret

; z_scale_speed_by_sine_x = 원본 1:79F1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_scale_speed_by_sine_x:
    lda g_scratch                   ; 1:79F1 ld a,(g_scratch)                   H = 속력
    sta zH1                         ; 1:79F4 ld h,a
    jsr z_mul8_h_by_e_x             ; 1:79F5 call mul8_h_by_e                   HL = 속력 × 사인값
    cla                             ; 1:79F8 xor a                              A = 17번째 이후의 비트를 받을 자리
    asl zL1                         ; 1:79F9 add hl,hl                          A:HL을 세 번 왼쪽으로 밀어 × 8
    rol zH1
    rol a                           ; 1:79FA adc a,a                            넘친 비트를 A에 모음
    asl zL1                         ; 1:79FB add hl,hl
    rol zH1
    rol a                           ; 1:79FC adc a,a
    asl zL1                         ; 1:79FD add hl,hl
    rol zH1
    rol a                           ; 1:79FE adc a,a
    ldx zH1                         ; 1:79FF ld l,h                             하위 바이트를 버려 / 256, 합쳐서 >> 5
    stx zL1
    sta zH1                         ; 1:7A00 ld h,a                             넘친 비트가 속도의 정수부가 됨
    ldx zL1                         ; 1:7A01 ex de,hl                           결과를 DE로
    stx zE1
    ldx zH1
    stx zD1
    rts                             ; 1:7A02 ret

; ---- mul8_h_by_e   원본 1:7A03  (원본 파일 3A03h)
; 8비트 곱셈. HL = H × E. 파괴: B, D(= 0), F.
z_mul8_h_by_e:
    ldx #$08                        ; 1:7A03 ld b,008h                          곱하는 수의 8비트
    stx zB0
    stz zL0                         ; 1:7A05 ld l,000h                          L = 0, D = 0 (DE = 곱해지는 수)
    ldx zL0                         ; 1:7A07 ld d,l
    stx zD0
z_L_7A08:
    asl zL0                         ; 1:7A08 add hl,hl                          결과를 밀면서 H의 최상위 비트를 carry로
    rol zH0
    bcc z_L_7A0C                    ; 1:7A09 jr nc,L_7A0C                       비트가 0이면 더하지 않음
    clc                             ; 1:7A0B add hl,de                          비트가 1이면 E를 더함
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
z_L_7A0C:
    dec zB0                         ; 1:7A0C djnz L_7A08                        8비트 반복
    bne z_L_7A08
    rts                             ; 1:7A0E ret

; z_mul8_h_by_e_x = 원본 1:7A03 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_mul8_h_by_e_x:
    ldx #$08                        ; 1:7A03 ld b,008h                          곱하는 수의 8비트
    stx zB1
    stz zL1                         ; 1:7A05 ld l,000h                          L = 0, D = 0 (DE = 곱해지는 수)
    ldx zL1                         ; 1:7A07 ld d,l
    stx zD1

; z_L_7A08_x = 원본 1:7A08 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7A08_x:
    asl zL1                         ; 1:7A08 add hl,hl                          결과를 밀면서 H의 최상위 비트를 carry로
    rol zH1
    bcc z_L_7A0C_x                  ; 1:7A09 jr nc,L_7A0C                       비트가 0이면 더하지 않음
    clc                             ; 1:7A0B add hl,de                          비트가 1이면 E를 더함
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1

; z_L_7A0C_x = 원본 1:7A0C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7A0C_x:
    dec zB1                         ; 1:7A0C djnz L_7A08                        8비트 반복
    bne z_L_7A08_x
    rts                             ; 1:7A0E ret
