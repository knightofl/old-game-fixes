; =============================================================================================
; 뱅크 6 (OV_ENEMY): 일반 적, 타입 01h~1Ah
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "OV_ENEMY"

; ---- objA_init_01   원본 2:999B  (원본 파일 599Bh)
; 객체 A 타입 01h(날개 달린 작은 괴물, 지그재그 비행) 초기화. 스테이지 1에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 파괴: AF, BC, DE, HL
; 랭크에 따라 속도와 가속도 묶음 셋 중 하나를 쓴다. 한 번의 선회(10틱)로 정확히 90도 돌도록 짝이 맞춰져 있다.
z_objA_init_01:
    ldx #<(d_objA01_box)            ; 2:999B ld hl,objA01_box                   판정 상자
    stx zL0
    ldx #>(d_objA01_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:999E call obj_set_hitbox
    lda g_rank                      ; 2:99A1 ld a,(g_rank)                      난이도 랭크 0~15
    ldx #<(d_objA01_param_0)        ; 2:99A4 ld hl,objA01_param_0               랭크 0~4
    stx zL0
    ldx #>(d_objA01_param_0)
    stx zH0
    cmp #$05                        ; 2:99A7 cp 005h
    bcc z_L_99B5                    ; 2:99A9 jr c,L_99B5
    ldx #<(d_objA01_param_1)        ; 2:99AB ld hl,objA01_param_1               랭크 5~9
    stx zL0
    ldx #>(d_objA01_param_1)
    stx zH0
    cmp #$0A                        ; 2:99AE cp 00ah
    bcc z_L_99B5                    ; 2:99B0 jr c,L_99B5
    ldx #<(d_objA01_param_2)        ; 2:99B2 ld hl,objA01_param_2               랭크 10 이상
    stx zL0
    ldx #>(d_objA01_param_2)
    stx zH0
z_L_99B5:
    jsr z_obj_load_motion_template  ; 2:99B5 call obj_load_motion_template      +07h~+11h에 속도, 가속도, 모양, 타이머를 넣음
    ldy #$05                        ; 2:99B8 bit 7,(ix+005h)                    X의 bit7: 화면 오른쪽 절반에서 나왔는가
    lda (zIX),y
    and #$80
    cla                             ; 2:99BC ld a,000h                          ld는 Z를 바꾸지 않음
    beq z_L_99C1                    ; 2:99BE jr z,L_99C1
    inc a                           ; 2:99C0 inc a
z_L_99C1:
    ldy #$18                        ; 2:99C1 ld (ix+018h),a                     +18h: 1이면 좌우를 뒤집은 경로
    sta (zIX),y
    ldy #$60                        ; 2:99C4 ld (ix+060h),000h                  +60h: 애니메이션 카운터
    cla
    sta (zIX),y
    ldx #$30                        ; 2:99C8 ld b,030h                          사격 간격의 기본값
    stx zB0
    jmp z_fire_timer_reload         ; 2:99CA jp fire_timer_reload               +61h에 첫 사격까지의 시간을 넣고 돌아감

; ---- objA_upd_01   원본 2:99F2  (원본 파일 59F2h)
; 타입 01h의 매 틱 처리. 직진과 90도 선회를 번갈아 하며 13단계의 정해진 경로를 난다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표. 랭크 5 이상일 때만 탄을 쏜다.
z_objA_upd_01:
    jsr z_obj_a01_animate_shape     ; 2:99F2 call obj_a01_animate_shape         날갯짓
    lda g_rank                      ; 2:99F5 ld a,(g_rank)
    cmp #$05                        ; 2:99F8 cp 005h                            랭크 5 미만이면 carry
    ldx #$30                        ; 2:99FA ld b,030h                          사격 간격의 기본값. ld는 carry를 바꾸지 않음
    stx zB0
    bcc r2_99FC                     ; 2:99FC call nc,fire_timer_tick            랭크 5 이상: 사격 타이머 진행
    jsr z_fire_timer_tick
r2_99FC:
    ldy #$01                        ; 2:99FF ld a,(ix+001h)                     +01h: 경로 단계 0~12
    lda (zIX),y
    asl a                           ; 2:9A02 call jump_inline_table             바로 뒤의 주소표로 분기
    tax
    jmp (t_2_9A02,x)

; ---- objA01_st0_straight_end   원본 2:9A1F  (원본 파일 5A1Fh)
; 단계 0: 아래로 직진하다가 첫 선회를 시작한다. 왼쪽에서 나왔으면 오른쪽으로, 오른쪽에서 나왔으면 왼쪽으로 돈다.
z_objA01_st0_straight_end:
    ldy #$11                        ; 2:9A1F dec (ix+011h)                      +11h: 단계 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9A22                     ; 2:9A22 ret nz
    rts
r2_9A22:
    ldy #$01                        ; 2:9A23 inc (ix+001h)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$0B                        ; 2:9A26 ld (ix+00bh),001h                  +0Bh bit0: 가속 켬 = 선회 시작
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 2:9A2A ld (ix+011h),00ah                  선회는 10틱
    lda #$0A
    sta (zIX),y
    ldy #$18                        ; 2:9A2E bit 0,(ix+018h)                    오른쪽 절반에서 나왔는가
    lda (zIX),y
    and #$01
    bne r2_9A32                     ; 2:9A32 ret z
    rts
r2_9A32:
    jmp z_neg_ax                    ; 2:9A33 jp neg_ax                          그렇다면 X 가속도를 왼쪽으로 뒤집음

; ---- objA01_turn_end_go_straight   원본 2:9A36  (원본 파일 5A36h)
; 단계 1, 5, 9: 선회가 끝나면 가속을 끄고 짧게 직진한다. 직진 시간은 랭크가 높을수록 짧다.
z_objA01_turn_end_go_straight:
    ldy #$11                        ; 2:9A36 dec (ix+011h)                      선회 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9A39                     ; 2:9A39 ret nz
    rts
r2_9A39:
    ldy #$01                        ; 2:9A3A inc (ix+001h)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$0B                        ; 2:9A3D ld (ix+00bh),000h                  가속 끔: 그때의 속도로 직진
    cla
    sta (zIX),y
    lda g_rank                      ; 2:9A41 ld a,(g_rank)
    ldx #$08                        ; 2:9A44 ld b,008h                          랭크 0~4: 8틱
    stx zB0
    cmp #$05                        ; 2:9A46 cp 005h
    bcc z_L_9A52                    ; 2:9A48 jr c,L_9A52
    ldx #$04                        ; 2:9A4A ld b,004h                          랭크 5~9: 4틱
    stx zB0
    cmp #$0A                        ; 2:9A4C cp 00ah
    bcc z_L_9A52                    ; 2:9A4E jr c,L_9A52
    ldx #$02                        ; 2:9A50 ld b,002h                          랭크 10 이상: 2틱
    stx zB0
z_L_9A52:
    ldy #$11                        ; 2:9A52 ld (ix+011h),b                     직진 시간
    lda zB0
    sta (zIX),y
    rts                             ; 2:9A55 ret

; ---- objA01_straight_end_turn_neg_xy   원본 2:9A56  (원본 파일 5A56h)
; 단계 2, 4, 8, 10: 직진이 끝나면 가속도의 Y와 X를 모두 뒤집어 다음 선회를 시작한다.
z_objA01_straight_end_turn_neg_xy:
    ldy #$11                        ; 2:9A56 dec (ix+011h)                      직진 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9A59                     ; 2:9A59 ret nz
    rts
r2_9A59:
    ldy #$01                        ; 2:9A5A inc (ix+001h)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$0B                        ; 2:9A5D ld (ix+00bh),001h                  가속 켬 = 선회 시작
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 2:9A61 ld (ix+011h),00ah                  선회는 10틱
    lda #$0A
    sta (zIX),y
    jsr z_neg_ay                    ; 2:9A65 call neg_ay                        Y 가속도 부호 반전
    jmp z_neg_ax                    ; 2:9A68 jp neg_ax                          X 가속도 부호 반전

; ---- objA01_turn_end_go_straight_long   원본 2:9A6B  (원본 파일 5A6Bh)
; 단계 3, 7, 11: 선회가 끝나면 가속을 끄고 조금 더 길게 직진한다.
z_objA01_turn_end_go_straight_long:
    ldy #$11                        ; 2:9A6B dec (ix+011h)                      선회 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9A6E                     ; 2:9A6E ret nz
    rts
r2_9A6E:
    ldy #$01                        ; 2:9A6F inc (ix+001h)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$0B                        ; 2:9A72 ld (ix+00bh),000h                  가속 끔
    cla
    sta (zIX),y
    lda g_rank                      ; 2:9A76 ld a,(g_rank)
    ldx #$0C                        ; 2:9A79 ld b,00ch                          랭크 0~4: 12틱
    stx zB0
    cmp #$05                        ; 2:9A7B cp 005h
    bcc z_L_9A87                    ; 2:9A7D jr c,L_9A87
    ldx #$08                        ; 2:9A7F ld b,008h                          랭크 5~9: 8틱
    stx zB0
    cmp #$0A                        ; 2:9A81 cp 00ah
    bcc z_L_9A87                    ; 2:9A83 jr c,L_9A87
    ldx #$06                        ; 2:9A85 ld b,006h                          랭크 10 이상: 6틱
    stx zB0
z_L_9A87:
    ldy #$11                        ; 2:9A87 ld (ix+011h),b                     직진 시간
    lda zB0
    sta (zIX),y
    rts                             ; 2:9A8A ret

; ---- objA01_st6_turn_neg_x   원본 2:9A8B  (원본 파일 5A8Bh)
; 단계 6: X 가속도만 뒤집어 선회한다. 여기서부터 경로의 좌우 방향이 바뀐다.
z_objA01_st6_turn_neg_x:
    ldy #$11                        ; 2:9A8B dec (ix+011h)                      직진 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9A8E                     ; 2:9A8E ret nz
    rts
r2_9A8E:
    ldy #$01                        ; 2:9A8F inc (ix+001h)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$0B                        ; 2:9A92 ld (ix+00bh),001h                  가속 켬 = 선회 시작
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 2:9A96 ld (ix+011h),00ah                  선회는 10틱
    lda #$0A
    sta (zIX),y
    jmp z_neg_ax                    ; 2:9A9A jp neg_ax                          X 가속도만 부호 반전

; ---- objA01_st12_fly_off   원본 2:9A9D  (원본 파일 5A9Dh)
; 단계 12: 아무것도 하지 않는다. 마지막 속도로 화면 밖까지 날아가면 공통 처리가 해제한다.
z_objA01_st12_fly_off:
    rts                             ; 2:9A9D ret                                상태도 타이머도 바꾸지 않음

; ---- objA_init_02   원본 2:9AF6  (원본 파일 5AF6h)
; 객체 A 타입 02h(괴물 얼굴) 초기화. 점멸하며 나타나 플레이어에게 돌진한다. 스테이지 2, 3, 4, 6에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 가까워서 해제되어도 돌아가지 않고 나머지를 끝까지 실행한다.
z_objA_init_02:
    ldx #<$2020                     ; 2:9AF6 ld bc,02020h                       Y 거리와 X 거리의 한계 20h
    stx zC0
    ldx #>$2020
    stx zB0
    jsr z_free_if_within_bc         ; 2:9AF9 call free_if_within_bc             플레이어 바로 옆이면 해제
    ldx #<(d_objA02_box)            ; 2:9AFC ld hl,objA02_box                   판정 상자
    stx zL0
    ldx #>(d_objA02_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9AFF call obj_set_hitbox
    ldy #$06                        ; 2:9B02 ld (ix+006h),000h                  +06h: 속도 사용 끔 (제자리)
    sax
    cla
    sta (zIX),y
    sax
    ldy #$10                        ; 2:9B06 ld (ix+010h),005h                  +10h: 모양 5
    sax
    lda #$05
    sta (zIX),y
    sax
    ldy #$11                        ; 2:9B0A ld (ix+011h),03ch                  +11h: 60틱 동안 점멸
    sax
    lda #$3C
    sta (zIX),y
    sax
    ldy #$74                        ; 2:9B0E ld (ix+074h),003h                  +74h: 3 = 판정 없음 (나타나는 동안)
    sax
    lda #$03
    sta (zIX),y
    sax
    rts                             ; 2:9B12 ret

; ---- objA_upd_02   원본 2:9B17  (원본 파일 5B17h)
; 타입 02h의 매 틱 처리. 상태 0 점멸 → 1 돌진 → 2 목표를 지난 뒤 16틱 후 사라짐.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표. 탄은 쏘지 않는다.
z_objA_upd_02:
    ldy #$01                        ; 2:9B17 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:9B1A dec a
    beq z_L_9B44                    ; 2:9B1B jr z,L_9B44                        상태 1
    bpl z_L_9B58                    ; 2:9B1D jp p,L_9B58                        상태 2
    jsr z_appear_blink_tick         ; 2:9B20 call appear_blink_tick             상태 0: 점멸. 끝나면 Z
    beq r2_9B23                     ; 2:9B23 ret nz
    rts
r2_9B23:
    ldy #$01                        ; 2:9B24 inc (ix+001h)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 2:9B27 ld (ix+006h),001h                  +06h: 속도 사용 켬
    lda #$01
    sta (zIX),y
    lda g_player_y                  ; 2:9B2B ld a,(g_player_y)                  이 순간의 플레이어 위치를 목표로 기억
    ldy #$17                        ; 2:9B2E ld (ix+017h),a                     +17h: 목표 Y
    sta (zIX),y
    lda g_player_x                  ; 2:9B31 ld a,(g_player_x)
    ldy #$18                        ; 2:9B34 ld (ix+018h),a                     +18h: 목표 X
    sta (zIX),y
    ldy #$74                        ; 2:9B37 ld (ix+074h),000h                  +74h: 0 = 플레이어와 탄 모두 판정
    cla
    sta (zIX),y
    lda g_rank                      ; 2:9B3B ld a,(g_rank)
    asl a                           ; 2:9B3E add a,a                            랭크 * 2
    clc                             ; 2:9B3F add a,080h                         호출된 쪽이 랭크를 한 번 더 더해 실제 속도는 80h + 3*랭크
    adc #$80
    jmp z_aim_velocity_at_player    ; 2:9B41 jp aim_velocity_at_player          플레이어 방향으로 속도를 정함

; 상태 1: 기억한 목표의 Y, X 20h 안쪽에 들어오면 사라질 준비를 한다. 속도는 그대로다.
z_L_9B44:
    jsr z_abs_dy_snapshot           ; 2:9B44 call abs_dy_snapshot               목표와의 Y 거리
    cmp #$20                        ; 2:9B47 cp 020h
    bcc r2_9B49                     ; 2:9B49 ret nc
    rts
r2_9B49:
    jsr z_abs_dx_snapshot           ; 2:9B4A call abs_dx_snapshot               목표와의 X 거리
    cmp #$20                        ; 2:9B4D cp 020h
    bcc r2_9B4F                     ; 2:9B4F ret nc
    rts
r2_9B4F:
    ldy #$01                        ; 2:9B50 inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 2:9B53 ld (ix+011h),010h                  16틱 더 날아감
    lda #$10
    sta (zIX),y
    rts                             ; 2:9B57 ret

; 상태 2: 남은 시간이 끝나면 해제한다.
z_L_9B58:
    ldy #$11                        ; 2:9B58 dec (ix+011h)                      남은 틱 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9B5B                     ; 2:9B5B ret nz
    rts
r2_9B5B:
    jmp z_obj_free                  ; 2:9B5C jp obj_free                        객체와 스프라이트 항목 해제

; ---- objA_init_03   원본 2:9B9C  (원본 파일 5B9Ch)
; 객체 A 타입 03h(뿔 난 머리) 초기화. 제자리에 숨어 있다 나타나 3발을 쏜다. 스테이지 1, 6에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 가까워서 해제되어도 나머지를 끝까지 실행한다.
z_objA_init_03:
    ldx #<$2020                     ; 2:9B9C ld bc,02020h                       Y 거리와 X 거리의 한계 20h
    stx zC0
    ldx #>$2020
    stx zB0
    jsr z_free_if_within_bc         ; 2:9B9F call free_if_within_bc             플레이어 바로 옆이면 해제
    ldx #<(d_objA03_box)            ; 2:9BA2 ld hl,objA03_box                   판정 상자
    stx zL0
    ldx #>(d_objA03_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9BA5 call obj_set_hitbox
    cla                             ; 2:9BA8 xor a
    ldy #$06                        ; 2:9BA9 ld (ix+006h),a                     +06h: 속도 사용 끔
    sta (zIX),y
    ldy #$14                        ; 2:9BAC ld (ix+014h),a                     +14h: 0 = 보이지 않음
    sta (zIX),y
    ldy #$10                        ; 2:9BAF ld (ix+010h),006h                  +10h: 모양 6
    lda #$06
    sta (zIX),y
    jsr r_reg                       ; 2:9BB3 ld a,r                             R 레지스터를 간단한 난수로 씀
    and #$1F                        ; 2:9BB5 and 01fh
    clc                             ; 2:9BB7 add a,010h
    adc #$10
    ldy #$11                        ; 2:9BB9 ld (ix+011h),a                     +11h: 숨어 있는 시간 10h~2Fh틱
    sta (zIX),y
    ldy #$74                        ; 2:9BBC ld (ix+074h),003h                  +74h: 3 = 판정 없음
    lda #$03
    sta (zIX),y
    lda g_type03_quick              ; 2:9BC0 ld a,(g_type03_quick)              바로 나타나라는 표시 (1을 쓰는 9B7Fh의 호출자를 찾지 못함)
                                    ; 2:9BC3 and a
    bne r2_9BC4                     ; 2:9BC4 ret z
    rts
r2_9BC4:
    cla                             ; 2:9BC5 xor a
    sta g_type03_quick              ; 2:9BC6 ld (g_type03_quick),a              표시는 한 번만 씀
    ldy #$11                        ; 2:9BC9 ld (ix+011h),001h                  1틱 뒤에 나타나기 시작
    sax
    lda #$01
    sta (zIX),y
    sax
    rts                             ; 2:9BCD ret

; ---- objA_upd_03   원본 2:9BD2  (원본 파일 5BD2h)
; 타입 03h의 매 틱 처리. 상태 0 숨음 → 1 점멸 → 2 사격(3발) → 0을 되풀이한다. 지형과 함께 움직인다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
z_objA_upd_03:
    jsr z_scroll_follow_y           ; 2:9BD2 call scroll_follow_y               스크롤만큼 Y를 더함
    ldy #$01                        ; 2:9BD5 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:9BD8 dec a
    beq z_L_9BEA                    ; 2:9BD9 jr z,L_9BEA                        상태 1
    dec a                           ; 2:9BDB dec a
    beq z_L_9BFA                    ; 2:9BDC jr z,L_9BFA                        상태 2
    ldy #$11                        ; 2:9BDE dec (ix+011h)                      상태 0: 숨어 있는 시간 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9BE1                     ; 2:9BE1 ret nz
    rts
r2_9BE1:
    lda #$10                        ; 2:9BE2 ld (ix+011h),010h                  16틱 동안 점멸
    sta (zIX),y
    ldy #$01                        ; 2:9BE6 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:9BE9 ret

; 상태 1: 점멸이 끝나면 모습을 드러내고 맞을 수 있게 된다.
z_L_9BEA:
    jsr z_appear_blink_tick         ; 2:9BEA call appear_blink_tick             끝나면 Z이고 +14h = 1(보임)
    beq r2_9BED                     ; 2:9BED ret nz
    rts
r2_9BED:
    ldy #$01                        ; 2:9BEE inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$74                        ; 2:9BF1 ld (ix+074h),000h                  +74h: 0 = 플레이어와 탄 모두 판정
    cla
    sta (zIX),y
    ldy #$11                        ; 2:9BF5 ld (ix+011h),01fh                  사격 단계의 길이
    lda #$1F
    sta (zIX),y
    rts                             ; 2:9BF9 ret

; 상태 2: 타이머가 18h, 10h, 08h일 때 한 발씩 쏜다.
z_L_9BFA:
    ldy #$11                        ; 2:9BFA ld a,(ix+011h)
    lda (zIX),y
    and #$07                        ; 2:9BFD and 007h                           8의 배수인 틱에만 발사
    bne z_L_9C08                    ; 2:9BFF jr nz,L_9C08
    ldy #$10                        ; 2:9C01 ld (ix+010h),007h                  +10h: 모양 7 (사격)
    lda #$07
    sta (zIX),y
    jsr z_enemy_fire_at_obj         ; 2:9C05 call enemy_fire_at_obj             플레이어를 겨냥해 발사. 아주 가까우면 쏘지 않음

; 사격 단계가 끝나면 다시 숨는다.
z_L_9C08:
    ldy #$11                        ; 2:9C08 dec (ix+011h)                      남은 틱 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9C0B                     ; 2:9C0B ret nz
    rts
r2_9C0B:
    cla                             ; 2:9C0C xor a
    ldy #$01                        ; 2:9C0D ld (ix+001h),a                     상태 0으로
    sta (zIX),y
    ldy #$10                        ; 2:9C10 ld (ix+010h),006h                  모양 6
    sax
    lda #$06
    sta (zIX),y
    sax
    ldy #$11                        ; 2:9C14 ld (ix+011h),018h                  다음에는 18h틱 동안 숨음
    sax
    lda #$18
    sta (zIX),y
    sax
    ldy #$14                        ; 2:9C18 ld (ix+014h),a                     +14h: 0 = 보이지 않음
    sta (zIX),y
    ldy #$74                        ; 2:9C1B ld (ix+074h),003h                  +74h: 3 = 판정 없음
    lda #$03
    sta (zIX),y
    rts                             ; 2:9C1F ret

; ---- objA_init_04   원본 2:9C33  (원본 파일 5C33h)
; 객체 A 타입 04h(붉은 뿔 악마, HP 10) 초기화. 내려와 좌우로 왕복하며 타입 05h를 떨어뜨리고 급강하한다.
; 스테이지 1, 2에 나온다. 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
z_objA_init_04:
    jsr z_free_if_near_after_column_change ; 2:9C33 call free_if_near_after_column_change 열이 바뀐 직후 가까이 나왔으면 해제
    ldx #<(d_objA04_box)            ; 2:9C36 ld hl,objA04_box                   판정 상자
    stx zL0
    ldx #>(d_objA04_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9C39 call obj_set_hitbox
    ldy #$15                        ; 2:9C3C ld (ix+015h),009h                  +15h: 쓰러뜨리면 아이템 09h(컨티뉴 때 장비 보존)
    lda #$09
    sta (zIX),y
    ldx #<(d_objA04_param)          ; 2:9C40 ld hl,objA04_param                 움직임 템플릿
    stx zL0
    ldx #>(d_objA04_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 2:9C43 jp obj_load_motion_template

; ---- objA_upd_04   원본 2:9C55  (원본 파일 5C55h)
; 타입 04h의 매 틱 처리. 상태 0 하강 → 1 좌우 왕복과 투하 → 2 급강하.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
z_objA_upd_04:
    jsr z_hit_sound                 ; 2:9C55 call hit_sound                     맞았으면 효과음 10h
    ldy #$01                        ; 2:9C58 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:9C5B dec a
    beq z_L_9C88                    ; 2:9C5C jr z,L_9C88                        상태 1
    bmi *+5                         ; 2:9C5E jp p,L_9CEC                        상태 2
    jmp z_L_9CEC
    ldx #<$0808                     ; 2:9C61 ld bc,00808h                       모양 8, 9를 8틱마다 번갈아 표시
    stx zC0
    ldx #>$0808
    stx zB0
    jsr z_anim_two_frames           ; 2:9C64 call anim_two_frames
    ldy #$11                        ; 2:9C67 dec (ix+011h)                      상태 0: 하강 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9C6A                     ; 2:9C6A ret nz
    rts
r2_9C6A:
    ldy #$01                        ; 2:9C6B inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 2:9C6E ld (ix+011h),078h                  왕복 시간 78h (두 틱에 1씩 줄어 240틱)
    lda #$78
    sta (zIX),y
    ldy #$17                        ; 2:9C72 ld (ix+017h),00ch                  +17h: 투하 간격 0Ch (24틱)
    lda #$0C
    sta (zIX),y
    stz zE0                         ; 2:9C76 ld de,00000h                       D = 0을 +18h에도 쓴다
    stz zD0
    ldy #$18                        ; 2:9C79 ld (ix+018h),d                     +18h: 1이면 급강하할 때를 기다림
    lda zD0
    sta (zIX),y
    jsr z_set_vy                    ; 2:9C7C call set_vy                        하강을 멈춤
    stz zE0                         ; 2:9C7F ld de,00200h                       오른쪽으로 2픽셀씩
    ldx #>$0200
    stx zD0
    jsr z_set_vx                    ; 2:9C82 call set_vx
    jmp z_obj_a_bounce_vx_on_wall   ; 2:9C85 jp obj_a_bounce_vx_on_wall         벽이 막고 있으면 왼쪽으로

; 상태 1: 벽이나 화면 가장자리에서 방향을 바꾸며 왕복한다. X 28h~D7h 사이를 오간다.
z_L_9C88:
    ldx #<$0808                     ; 2:9C88 ld bc,00808h                       모양 8, 9를 8틱마다 번갈아 표시
    stx zC0
    ldx #>$0808
    stx zB0
    jsr z_anim_two_frames           ; 2:9C8B call anim_two_frames
    jsr z_obj_a_bounce_vx_on_wall   ; 2:9C8E call obj_a_bounce_vx_on_wall       벽에 닿으면 반대로
    ldx #<$D828                     ; 2:9C91 ld bc,0d828h                       오른쪽 한계 D8h, 왼쪽 한계 28h
    stx zC0
    ldx #>$D828
    stx zB0
    stz zE0                         ; 2:9C94 ld de,00200h                       왼쪽 끝에서는 +2픽셀, 오른쪽 끝에서는 -2픽셀
    ldx #>$0200
    stx zD0
    jsr z_bounce_x_between          ; 2:9C97 call bounce_x_between
    ldy #$05                        ; 2:9C9A ld d,(ix+005h)
    lda (zIX),y
    sta zD0
    lda #$F0                        ; 2:9C9D ld a,0f0h                          Y - 10h: 몸통 가운데쯤
    ldy #$03                        ; 2:9C9F add a,(ix+003h)
    clc
    adc (zIX),y
    sta zE0                         ; 2:9CA2 ld e,a
    jsr z_terrain_solid_at          ; 2:9CA3 call terrain_solid_at              carry = 막힌 지형
    bcc z_L_9CAF                    ; 2:9CA6 jr nc,L_9CAF
    jsr z_scroll_follow_y           ; 2:9CA8 call scroll_follow_y               지형 안에 있으면 배경과 함께 내려감
    ldy #$18                        ; 2:9CAB ld (ix+018h),001h                  남은 왕복 시간과 상관없이 급강하 대기로
    lda #$01
    sta (zIX),y

; 아직 투하하는 중이면 타이머를 진행한다.
z_L_9CAF:
    ldy #$18                        ; 2:9CAF ld a,(ix+018h)                     +18h: 1 = 급강하 대기
    lda (zIX),y
    dec a                           ; 2:9CB2 dec a
    beq z_L_9CD7                    ; 2:9CB3 jr z,L_9CD7
    lda g_play_frame_counter        ; 2:9CB5 ld a,(g_play_frame_counter)
    and #$01                        ; 2:9CB8 and 001h                           두 틱에 한 번만 진행
    bne r2_9CBA                     ; 2:9CBA ret z
    rts
r2_9CBA:
    ldy #$11                        ; 2:9CBB dec (ix+011h)                      +11h: 왕복 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq z_L_9CD3                    ; 2:9CBE jr z,L_9CD3
    ldy #$17                        ; 2:9CC0 dec (ix+017h)                      +17h: 다음 투하까지
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9CC3                     ; 2:9CC3 ret nz
    rts
r2_9CC3:
    lda #$0C                        ; 2:9CC4 ld (ix+017h),00ch                  투하 간격 0Ch (24틱)
    sta (zIX),y
    ldx #$05                        ; 2:9CC8 ld c,005h                          객체 A 타입 05h
    stx zC0
    ldy #$05                        ; 2:9CCA ld d,(ix+005h)                     자기 위치에 만듦
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 2:9CCD ld e,(ix+003h)
    lda (zIX),y
    sta zE0
    jmp z_object_a_alloc            ; 2:9CD0 jp object_a_alloc

; 왕복 시간이 끝나면 급강하 대기로 바꾼다. 좌우 왕복은 계속한다.
z_L_9CD3:
    ldy #$18                        ; 2:9CD3 inc (ix+018h)                      +18h: 0에서 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:9CD6 ret

; 플레이어와 X가 거의 같아지면 곧장 아래로 떨어진다.
z_L_9CD7:
    jsr z_abs_dx_player             ; 2:9CD7 call abs_dx_player
    cmp #$02                        ; 2:9CDA cp 002h                            X 차이 2 미만
    bcc r2_9CDC                     ; 2:9CDC ret nc
    rts
r2_9CDC:
    ldy #$01                        ; 2:9CDD inc (ix+001h)                      상태 2로
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    stz zE0                         ; 2:9CE0 ld de,00500h                       아래로 5픽셀씩
    ldx #>$0500
    stx zD0
    jsr z_set_vy                    ; 2:9CE3 call set_vy
    stz zE0                         ; 2:9CE6 ld de,00000h                       좌우 이동 없음
    stz zD0
    jmp z_set_vx                    ; 2:9CE9 jp set_vx

; 상태 2: 급강하. 날갯짓을 두 배로 빠르게 하고 화면 밖으로 나가면 공통 처리가 해제한다.
z_L_9CEC:
    ldx #<$0804                     ; 2:9CEC ld bc,00804h                       모양 8, 9를 4틱마다 번갈아 표시
    stx zC0
    ldx #>$0804
    stx zB0
    jmp z_anim_two_frames           ; 2:9CEF jp anim_two_frames

; ---- obj_a_bounce_vx_on_wall   원본 2:9CF2  (원본 파일 5CF2h)
; 나아가는 쪽 앞이 막힌 지형이면 X 속도를 뒤집는다. 입력: IX. 파괴: AF, DE, HL
z_obj_a_bounce_vx_on_wall:
    lda #$08                        ; 2:9CF2 ld a,008h                          오른쪽으로 갈 때는 X + 8을 검사
    ldy #$0A                        ; 2:9CF4 bit 7,(ix+00ah)                    +0Ah: X 속도의 상위 바이트. bit7 = 왼쪽
    sax
    lda (zIX),y
    bit #$80
    sax
    beq z_L_9CFC                    ; 2:9CF8 jr z,L_9CFC
    lda #$F7                        ; 2:9CFA ld a,0f7h                          왼쪽으로 갈 때는 X - 9를 검사
z_L_9CFC:
    ldy #$05                        ; 2:9CFC add a,(ix+005h)
    clc
    adc (zIX),y
    sta zD0                         ; 2:9CFF ld d,a
    ldy #$03                        ; 2:9D00 ld e,(ix+003h)
    lda (zIX),y
    sta zE0
    jsr z_terrain_solid_at          ; 2:9D03 call terrain_solid_at              carry = 막힌 지형
    bcs r2_9D06                     ; 2:9D06 ret nc
    rts
r2_9D06:
    jmp z_neg_vx                    ; 2:9D07 jp neg_vx                          X 속도 부호 반전

; ---- objA_init_05   원본 2:9D0A  (원본 파일 5D0Ah)
; 객체 A 타입 05h(붉은 뿔 머리, HP 8) 초기화. 타입 04h가 떨어뜨린다. 입력: IX = 객체.
; 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
z_objA_init_05:
    ldx #<(d_objA05_box)            ; 2:9D0A ld hl,objA05_box                   판정 상자
    stx zL0
    ldx #>(d_objA05_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9D0D call obj_set_hitbox
    ldx #<(d_objA05_param)          ; 2:9D10 ld hl,objA05_param                 움직임 템플릿
    stx zL0
    ldx #>(d_objA05_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 2:9D13 jp obj_load_motion_template

; ---- objA_upd_05   원본 2:9D25  (원본 파일 5D25h)
; 타입 05h의 매 틱 처리. 8틱 떨어진 뒤 바닥에 놓인 것처럼 배경과 함께 움직인다. 두 색으로 깜박인다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
z_objA_upd_05:
    jsr z_hit_sound                 ; 2:9D25 call hit_sound                     맞았으면 효과음 10h
    ldx #$08                        ; 2:9D28 ld b,008h                          카운터의 bit3: 8틱마다 색을 바꿈
    stx zB0
    ldx #<(d_objA05_colours)        ; 2:9D2A ld de,objA05_colours
    stx zE0
    ldx #>(d_objA05_colours)
    stx zD0
    jsr z_anim_colors               ; 2:9D2D call anim_colors                   아래 표의 색과 원래 색을 번갈아 씀
    ldy #$01                        ; 2:9D30 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:9D33 dec a
    bne *+5                         ; 2:9D34 jp z,scroll_follow_y               상태 1: 스크롤만 따라감
    jmp z_scroll_follow_y
    ldy #$11                        ; 2:9D37 dec (ix+011h)                      낙하 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9D3A                     ; 2:9D3A ret nz
    rts
r2_9D3A:
    ldy #$01                        ; 2:9D3B inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 2:9D3E dec (ix+006h)                      +06h: 1 → 0, 속도 사용 끔
    lda (zIX),y
    dec a
    sta (zIX),y
    rts                             ; 2:9D41 ret

; ---- objA_init_06   원본 2:9D50  (원본 파일 5D50h)
; 객체 A 타입 06h(웃는 둥근 머리) 초기화. 빠르게 내려오며 탄을 뿌린다. 스테이지 3, 4에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
z_objA_init_06:
    jsr z_objA_set_column_x         ; 2:9D50 call objA_set_column_x             X를 30h, 50h, B0h, D0h에서 차례로 고름
    ldx #<(d_objA06_box)            ; 2:9D53 ld hl,objA06_box                   판정 상자
    stx zL0
    ldx #>(d_objA06_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9D56 call obj_set_hitbox
    ldx #<(d_objA06_param)          ; 2:9D59 ld hl,objA06_param                 움직임 템플릿
    stx zL0
    ldx #>(d_objA06_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 2:9D5C jp obj_load_motion_template

; ---- objA_upd_06   원본 2:9D6E  (원본 파일 5D6Eh)
; 타입 06h의 매 틱 처리. 멈추지 않고 내려오면서 9틱 동안 4발을 쏘고 14틱 쉬기를 되풀이한다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
z_objA_upd_06:
    ldx #<$0C04                     ; 2:9D6E ld bc,00c04h                       모양 0Ch, 0Dh를 4틱마다 번갈아 표시
    stx zC0
    ldx #>$0C04
    stx zB0
    jsr z_anim_two_frames           ; 2:9D71 call anim_two_frames
    ldy #$01                        ; 2:9D74 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:9D77 dec a
    beq z_L_9D86                    ; 2:9D78 jr z,L_9D86                        상태 1: 사격 중
    ldy #$11                        ; 2:9D7A dec (ix+011h)                      상태 0: 쉬는 시간 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9D7D                     ; 2:9D7D ret nz
    rts
r2_9D7D:
    ldy #$01                        ; 2:9D7E inc (ix+001h)                      상태 1로 (+11h는 0에서 시작)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$17                        ; 2:9D81 ld (ix+017h),000h                  +17h: 방향 색인
    cla
    sta (zIX),y
    rts                             ; 2:9D85 ret

; 상태 1: 틱 2, 4, 6, 8에 한 발씩 쏜다. 발마다 아래 반원과 위 반원의 속도표 중 하나를 무작위로 고른다.
z_L_9D86:
    ldy #$11                        ; 2:9D86 inc (ix+011h)                      상태 1에서는 타이머가 늘어남
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 2:9D89 ld a,(ix+011h)
    cmp #$09                        ; 2:9D8C cp 009h                            9틱째에 끝냄
    bcs z_L_9DC1                    ; 2:9D8E jr nc,L_9DC1
    and #$01                        ; 2:9D90 and 001h
    beq r2_9D92                     ; 2:9D92 ret nz                             홀수 틱은 건너뜀
    rts
r2_9D92:
    jsr z_rnd                       ; 2:9D93 call rnd
    and #$01                        ; 2:9D96 and 001h                           난수의 bit0
    php                             ; 2:9D98 ld hl,tbl_objA06_shot_speed_0      0: 아래쪽 네 방향. ld는 Z를 바꾸지 않음
    ldx #<(d_tbl_objA06_shot_speed_0)
    stx zL0
    ldx #>(d_tbl_objA06_shot_speed_0)
    stx zH0
    plp
    beq z_L_9DA0                    ; 2:9D9B jr z,L_9DA0
    ldx #<(d_tbl_objA06_shot_speed_1) ; 2:9D9D ld hl,tbl_objA06_shot_speed_1      1: 위쪽 네 방향
    stx zL0
    ldx #>(d_tbl_objA06_shot_speed_1)
    stx zH0

; 표에서 속도를 꺼내 탄을 만든다. 방향 색인은 1, 2, 3, 0 순서로 쓰인다.
z_L_9DA0:
    ldy #$17                        ; 2:9DA0 inc (ix+017h)                      다음 방향
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 2:9DA3 ld a,(ix+017h)
    and #$03                        ; 2:9DA6 and 003h                           네 방향 반복
    asl a                           ; 2:9DA8 add a,a                            항목 하나가 4바이트
    asl a                           ; 2:9DA9 add a,a
    jsr z_add_hl_a                  ; 2:9DAA call add_hl_a
    lda (zHL0)                      ; 2:9DAD ld e,(hl)                          DE = X 속도
    sta zE0
    inc zL0                         ; 2:9DAE inc hl
    bne m2_9DAE
    inc zH0
m2_9DAE:
    lda (zHL0)                      ; 2:9DAF ld d,(hl)
    sta zD0
    inc zL0                         ; 2:9DB0 inc hl
    bne m2_9DB0
    inc zH0
m2_9DB0:
    lda (zHL0)                      ; 2:9DB1 ld c,(hl)                          BC = Y 속도
    sta zC0
    inc zL0                         ; 2:9DB2 inc hl
    bne m2_9DB2
    inc zH0
m2_9DB2:
    lda (zHL0)                      ; 2:9DB3 ld b,(hl)
    sta zB0
    ldx zB0                         ; 2:9DB4 ld h,b                             HL = Y 속도로 옮김
    stx zH0
    ldx zC0                         ; 2:9DB5 ld l,c
    stx zL0
    lda #$01                        ; 2:9DB6 ld a,001h                          적 탄 종류 1
    ldy #$05                        ; 2:9DB8 ld b,(ix+005h)                     발사 위치: 객체의 X
    sax
    lda (zIX),y
    sta zB0
    sax
    ldy #$03                        ; 2:9DBB ld c,(ix+003h)                     발사 위치: 객체의 Y
    sax
    lda (zIX),y
    sta zC0
    sax
    jmp z_enemy_fire_params         ; 2:9DBE jp enemy_fire_params               아주 가까우면 쏘지 않음

; 사격을 끝내고 쉰다.
z_L_9DC1:
    ldy #$01                        ; 2:9DC1 dec (ix+001h)                      상태 0으로
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$11                        ; 2:9DC4 ld (ix+011h),00eh                  14틱 쉼
    lda #$0E
    sta (zIX),y
    rts                             ; 2:9DC8 ret

; ---- objA_init_07   원본 2:9E07  (원본 파일 5E07h)
; 객체 A 타입 07h(웅크린 괴물, 지상 보행, HP 2) 초기화. 스테이지 1, 5, 6에 나온다.
; 드롭 번호가 0이 아닌 개체는 아이템을 주지 않는 대신 HP 5가 되고, 번호가 홀수면 자폭도 한다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
z_objA_init_07:
    jsr z_free_if_near_after_column_change ; 2:9E07 call free_if_near_after_column_change 열이 바뀐 직후 가까이 나왔으면 해제
    ldx #<(d_objA07_box)            ; 2:9E0A ld hl,objA07_box                   판정 상자
    stx zL0
    ldx #>(d_objA07_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9E0D call obj_set_hitbox
    ldy #$15                        ; 2:9E10 ld a,(ix+015h)                     +15h: 편대 인자의 하위 니블
    lda (zIX),y
    ldy #$17                        ; 2:9E13 ld (ix+017h),a                     +17h: 강한 개체 표시로 옮김 (bit0 = 자폭)
    sta (zIX),y
    ldy #$15                        ; 2:9E16 ld (ix+015h),000h                  쓰러뜨려도 아이템이 나오지 않게 함
    sax
    cla
    sta (zIX),y
    sax
    ora #$00                        ; 2:9E1A and a
    beq z_L_9E21                    ; 2:9E1B jr z,L_9E21
    ldy #$12                        ; 2:9E1D ld (ix+012h),005h                  +12h: 강한 개체의 HP 5
    lda #$05
    sta (zIX),y
z_L_9E21:
    ldx #$40                        ; 2:9E21 ld b,040h                          사격 간격의 기본값
    stx zB0
    jsr z_fire_timer_reload         ; 2:9E23 call fire_timer_reload             +61h에 첫 사격까지의 시간을 넣음
    ldx #<(d_objA07_param)          ; 2:9E26 ld hl,objA07_param                 움직임 템플릿
    stx zL0
    ldx #>(d_objA07_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 2:9E29 jp obj_load_motion_template

; ---- objA_upd_07   원본 2:9E3B  (원본 파일 5E3Bh)
; 타입 07h의 매 틱 처리. 상태 0 플레이어 쪽으로 걷기 → 1 잠깐 멈춤을 되풀이한다. 상태 2는 자폭 예고.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
; 버그: 플레이어가 오른쪽이면 9E69h의 분기가 한 바이트 어긋나 9E6Dh의 FFh를 rst 38h로 실행한다.
; 0038h(인터럽트 처리)를 한 번 부르고 9E6Eh로 돌아오므로 걷는 동작은 그대로 이어진다.
z_objA_upd_07:
    ldy #$01                        ; 2:9E3B ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:9E3E dec a
    bne *+5                         ; 2:9E3F jr z,L_9E9D                        상태 1: 멈춤
    jmp z_L_9E9D
    bmi *+5                         ; 2:9E41 jp p,L_9E9D                        상태 2: 자폭 예고도 같은 곳으로
    jmp z_L_9E9D
    ldx #<$0E10                     ; 2:9E44 ld bc,00e10h                       모양 0Eh, 0Fh를 16틱마다 번갈아 표시
    stx zC0
    ldx #>$0E10
    stx zB0
    jsr z_anim_two_frames           ; 2:9E47 call anim_two_frames
    jsr z_cmp_player_y              ; 2:9E4A call cmp_player_y                  carry = 플레이어가 위쪽
    ldx #$40                        ; 2:9E4D ld b,040h                          사격 간격의 기본값. ld는 carry를 바꾸지 않음
    stx zB0
    bcs r2_9E4F                     ; 2:9E4F call nc,fire_timer_tick            플레이어가 같은 높이거나 아래일 때만 사격 진행
    jsr z_fire_timer_tick
r2_9E4F:
    jsr z_abs_dx_player             ; 2:9E52 call abs_dx_player                 플레이어와의 X 거리
    ora #$00                        ; 2:9E55 and a
    stz zE0                         ; 2:9E56 ld de,00000h                       속도 0. ld는 Z를 바꾸지 않음
    stz zD0
    beq z_L_9E6E                    ; 2:9E59 jr z,L_9E6E                        X가 같으면 제자리
    jsr z_walker07_wall_ahead       ; 2:9E5B call walker07_wall_ahead           carry = 플레이어 쪽 앞이 막힘
    stz zE0                         ; 2:9E5E ld de,00000h
    stz zD0
    bcs z_L_9E6E                    ; 2:9E61 jr c,L_9E6E                        막혔으면 제자리
    jsr z_cmp_player_x              ; 2:9E63 call cmp_player_x                  carry = 플레이어가 왼쪽
    ldx #<$0050                     ; 2:9E66 ld de,00050h                       오른쪽으로 0.31픽셀
    stx zE0
    stz zD0
; [이식] 원본은 명령 가운데로 뛰어 rst 38h를 한 번 거친다. 인터럽트 처리를 한 번 더 하는 것 말고는 같아서 바로 뛴다.
;        원본 2:9E69~9E6A: jr nc,L_9E6B+2
    bcc z_L_9E6E                    ; 2:9E69 jr nc,L_9E6E
    ldx #<$FFB0                     ; 2:9E6B ld de,0ffb0h                       왼쪽으로 0.31픽셀. 마지막 바이트 FFh(9E6Dh)는 rst 38h로도 실행됨
    stx zE0
    ldx #>$FFB0
    stx zD0

; 속도를 정하고 걷는 시간이 끝나면 멈춘다. 강한 개체 중 번호가 홀수인 것은 자폭을 준비한다.
z_L_9E6E:
    jsr z_set_vx                    ; 2:9E6E call set_vx                        X 속도 = DE
    jsr z_walker07_gravity          ; 2:9E71 call walker07_gravity              발밑이 비었으면 낙하
    ldy #$11                        ; 2:9E74 dec (ix+011h)                      걷는 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9E77                     ; 2:9E77 ret nz
    rts
r2_9E77:
    ldy #$01                        ; 2:9E78 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 2:9E7B dec (ix+006h)                      +06h: 속도 사용 끔
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$11                        ; 2:9E7E ld (ix+011h),010h                  16틱 멈춤
    lda #$10
    sta (zIX),y
    ldy #$17                        ; 2:9E82 bit 0,(ix+017h)                    +17h bit0: 자폭하는 개체인가
    lda (zIX),y
    and #$01
    bne r2_9E86                     ; 2:9E86 ret z
    rts
r2_9E86:
    ldy #$03                        ; 2:9E87 ld a,(ix+003h)
    lda (zIX),y
    cmp #$40                        ; 2:9E8A cp 040h                            Y가 40h 미만(화면 위쪽)이면 자폭하지 않음
    bcs r2_9E8C                     ; 2:9E8C ret c
    rts
r2_9E8C:
    ldy #$01                        ; 2:9E8D inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 2:9E90 ld (ix+011h),018h                  24틱 뒤에 터짐
    lda #$18
    sta (zIX),y
    ldy #$25                        ; 2:9E94 ld (ix+025h),00eh                  +25h: 첫 스프라이트의 색 0Eh (자폭 예고)
    lda #$0E
    sta (zIX),y
    ldy #$2A                        ; 2:9E98 ld (ix+02ah),04dh                  +2Ah: 둘째 스프라이트의 색 0Dh, bit6 = 색 겹침
    lda #$4D
    sta (zIX),y
    rts                             ; 2:9E9C ret

; 상태 1, 2: 배경과 함께 움직이며 기다린다. 상태 2가 끝나면 8방향 탄을 뿌리고 사라진다.
; 빈 적 탄 칸이 4개 미만이면 burst_8way가 그냥 돌아와 상태 1로 이어진다. 이때 +06h가 두 번 올라 2가 되어
; 다음에 걸을 때 속도가 꺼진 채가 된다(bit0 = 0, 버그로 보임).
z_L_9E9D:
    jsr z_scroll_follow_y           ; 2:9E9D call scroll_follow_y               스크롤만큼 Y를 더함
    ldy #$11                        ; 2:9EA0 dec (ix+011h)                      남은 틱 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9EA3                     ; 2:9EA3 ret nz
    rts
r2_9EA3:
    ldy #$01                        ; 2:9EA4 bit 1,(ix+001h)                    bit1 = 1은 상태 2
    lda (zIX),y
    and #$02
    beq r2_9EA8                     ; 2:9EA8 call nz,burst_8way                 성공하면 자신을 해제하고 8방향 탄을 만듦
    jsr z_burst_8way
r2_9EA8:
    ldy #$01                        ; 2:9EAB dec (ix+001h)                      상태 1 → 0
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$06                        ; 2:9EAE inc (ix+006h)                      +06h: 속도 사용 켬
    lda (zIX),y
    inc a
    sta (zIX),y
    jsr z_walker07_reset_anim_counter ; 2:9EB1 call walker07_reset_anim_counter   애니메이션 카운터를 맞춤
    jsr z_rnd                       ; 2:9EB4 call rnd
    ldy #$05                        ; 2:9EB7 add a,(ix+005h)                    난수에 X를 더해 섞음
    clc
    adc (zIX),y
    and #$0F                        ; 2:9EBA and 00fh
    clc                             ; 2:9EBC add a,020h                         걷는 시간 20h~2Fh틱
    adc #$20
    ldy #$11                        ; 2:9EBE ld (ix+011h),a                     +11h: 단계 타이머
    sta (zIX),y
    rts                             ; 2:9EC1 ret

; ---- objA_init_09   원본 2:9EFB  (원본 파일 5EFBh)
; 객체 A 타입 09h(작은 도깨비, 포물선 도약) 초기화. 스테이지 4, 5에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 파괴: AF, BC, DE, HL
z_objA_init_09:
    jsr z_objA_set_column_x         ; 2:9EFB call objA_set_column_x             X를 30h, 50h, B0h, D0h에서 차례로 고름
    ldx #<(d_objA09_box)            ; 2:9EFE ld hl,objA09_box                   판정 상자
    stx zL0
    ldx #>(d_objA09_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9F01 call obj_set_hitbox
    ldx #<(d_objA09_param)          ; 2:9F04 ld hl,objA09_param                 움직임 템플릿
    stx zL0
    ldx #>(d_objA09_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 2:9F07 call obj_load_motion_template
    ldx #$30                        ; 2:9F0A ld b,030h                          사격 간격의 기본값
    stx zB0
    jmp z_fire_timer_reload         ; 2:9F0C jp fire_timer_reload               +61h에 첫 사격까지의 시간을 넣고 돌아감

; ---- objA_upd_09   원본 2:9F1F  (원본 파일 5F1Fh)
; 타입 09h의 매 틱 처리. 상태 0 멈춤 → 1 도약 → 2 멈춤 → 3 도약을 되풀이한다. 배경과 함께 움직이며 쏜다.
; 첫 도약은 오른쪽, 다음 도약은 왼쪽이다. 플레이어가 그쪽에 있으면 3픽셀씩, 아니면 1픽셀씩 움직인다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표. 생성 직후의 상태 0에서는 멈추지 않고 내려온다.
z_objA_upd_09:
    jsr z_scroll_follow_y           ; 2:9F1F call scroll_follow_y               스크롤만큼 Y를 더함
    ldx #$30                        ; 2:9F22 ld b,030h                          사격 간격의 기본값
    stx zB0
    jsr z_fire_timer_tick           ; 2:9F24 call fire_timer_tick               사격 타이머 진행 (랭크 0이면 쏘지 않음)
    ldy #$01                        ; 2:9F27 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    dec a                           ; 2:9F2A dec a
    beq z_L_9F5D                    ; 2:9F2B jr z,L_9F5D                        상태 1: 오른쪽 도약 중
    dec a                           ; 2:9F2D dec a
    beq z_L_9F70                    ; 2:9F2E jp z,L_9F70                        상태 2: 멈춤
    bmi *+5                         ; 2:9F31 jp p,L_9F8B                        상태 3: 왼쪽 도약 중
    jmp z_L_9F8B
    ldy #$11                        ; 2:9F34 dec (ix+011h)                      상태 0: 남은 틱 감소
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9F37                     ; 2:9F37 ret nz
    rts
r2_9F37:
    ldy #$01                        ; 2:9F38 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 2:9F3B ld (ix+006h),001h                  +06h: 속도 사용 켬
    lda #$01
    sta (zIX),y
    ldx #<(d_objA09_turn_param)     ; 2:9F3F ld hl,objA09_turn_param            도약 템플릿 (vx = +1픽셀)
    stx zL0
    ldx #>(d_objA09_turn_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 2:9F42 call obj_load_motion_template
    jsr z_cmp_player_x              ; 2:9F45 call cmp_player_x                  carry = 플레이어가 왼쪽
    bcc r2_9F48                     ; 2:9F48 ret c                              왼쪽에 있으면 오른쪽으로 짧게 뜀
    rts
r2_9F48:
    lda #$02                        ; 2:9F49 ld a,002h                          오른쪽에 있으면 vx = +3픽셀

; X 속도의 상위 바이트(정수부)에 A를 더한다. 상태 2의 끝에서도 이리 온다.
z_L_9F4B:
    ldy #$0A                        ; 2:9F4B add a,(ix+00ah)                    +0Ah: X 속도 상위 바이트
    clc
    adc (zIX),y
    sta (zIX),y                     ; 2:9F4E ld (ix+00ah),a
    rts                             ; 2:9F51 ret

; 상태 1: 오른쪽 도약이 끝나면 5틱 멈춘다.
z_L_9F5D:
    ldy #$11                        ; 2:9F5D dec (ix+011h)                      도약 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9F60                     ; 2:9F60 ret nz
    rts
r2_9F60:
    ldy #$01                        ; 2:9F61 inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 2:9F64 dec (ix+006h)                      +06h: 속도 사용 끔
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$10                        ; 2:9F67 ld (ix+010h),012h                  +10h: 모양 12h (멈춤)
    lda #$12
    sta (zIX),y
    ldy #$11                        ; 2:9F6B ld (ix+011h),005h                  5틱 멈춤
    lda #$05
    sta (zIX),y
    rts                             ; 2:9F6F ret

; 상태 2: 멈춤이 끝나면 왼쪽으로 뛴다.
z_L_9F70:
    ldy #$11                        ; 2:9F70 dec (ix+011h)                      멈춤 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9F73                     ; 2:9F73 ret nz
    rts
r2_9F73:
    ldy #$01                        ; 2:9F74 inc (ix+001h)                      상태 3으로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 2:9F77 inc (ix+006h)                      +06h: 속도 사용 켬
    lda (zIX),y
    inc a
    sta (zIX),y
    ldx #<(d_objA09_turn_param)     ; 2:9F7A ld hl,objA09_turn_param            도약 템플릿 (vx = +1픽셀)
    stx zL0
    ldx #>(d_objA09_turn_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 2:9F7D call obj_load_motion_template
    jsr z_neg_vx                    ; 2:9F80 call neg_vx                        왼쪽으로: vx = -1픽셀
    jsr z_cmp_player_x              ; 2:9F83 call cmp_player_x                  carry = 플레이어가 왼쪽
    bcs r2_9F86                     ; 2:9F86 ret nc                             오른쪽에 있거나 X가 같으면 왼쪽으로 짧게 뜀
    rts
r2_9F86:
    lda #$FE                        ; 2:9F87 ld a,0feh                          왼쪽에 있으면 vx = -3픽셀
    bra z_L_9F4B                    ; 2:9F89 jr L_9F4B

; 상태 3: 왼쪽 도약이 끝나면 5틱 멈추고 상태 0으로 돌아간다.
z_L_9F8B:
    ldy #$11                        ; 2:9F8B dec (ix+011h)                      도약 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_9F8E                     ; 2:9F8E ret nz
    rts
r2_9F8E:
    ldy #$01                        ; 2:9F8F ld (ix+001h),000h                  상태 0으로
    cla
    sta (zIX),y
    ldy #$06                        ; 2:9F93 dec (ix+006h)                      +06h: 속도 사용 끔
    lda (zIX),y
    dec a
    sta (zIX),y
    ldy #$10                        ; 2:9F96 ld (ix+010h),012h                  +10h: 모양 12h (멈춤)
    lda #$12
    sta (zIX),y
    ldy #$11                        ; 2:9F9A ld (ix+011h),005h                  5틱 멈춤
    lda #$05
    sta (zIX),y
    rts                             ; 2:9F9E ret

; ---- objA_init_0A   원본 2:9FF7  (원본 파일 5FF7h)
; 객체 A 타입 0Ah(뱀 머리, 눈알 모양) 초기화의 앞부분. 몸통(타입 0Bh) 4개를 만든다. 스테이지 2, 4, 6에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표.
; 끝에 ret이 없고 뱅크 3의 A000h로 그대로 이어진다. A000h 창이 뱅크 3이어야 한다.
z_objA_init_0A:
    jsr z_free_if_near_after_column_change ; 2:9FF7 call free_if_near_after_column_change 열이 바뀐 직후 가까이 나왔으면 해제
    ldx #<(d_objA_box_A05A)         ; 2:9FFA ld hl,objA_box_A05A                판정 상자 (뱅크 3 A05Ah)
    stx zL0
    ldx #>(d_objA_box_A05A)
    stx zH0
    jsr z_obj_set_hitbox            ; 2:9FFD call obj_set_hitbox                돌아온 뒤 뱅크 3 A000h에서 계속

; 타입 0Ah(뱀형 적의 머리) 초기화의 뒷부분. 뱅크 2 9FF7h objA_init_0A이 판정 상자까지 넣고 뱅크 경계를 넘어 이어진다.
; 이동 값과 목표점을 넣고, 몸통(타입 0Bh)을 최대 4개 만들어 사슬로 잇는다.
; 입력: IX = 머리. 파괴: A, BC, DE, HL, IY. 돌아갈 때 IX는 머리가 아니라 마지막에 다룬 객체 칸일 수 있다.
; 머리의 +50h부터 몸통 주소를 차례로 적고 FFh로 끝낸다. 머리의 +17h/+18h는 마지막 몸통을 가리킨다.
; 맞았을 때 이 목록과 연결을 snake_redirect_hit(뱅크 2 9FA7h)이 읽어, 꼬리부터 없어지게 한다.
    ldx #<(d_objA_param_A04F)       ; 3:A000 ld hl,objA_param_A04F              X 속도 0480h, 가속 켬, 모양 14h, 타이머 40h
    stx zL0
    ldx #>(d_objA_param_A04F)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:A003 call obj_load_motion_template      11바이트를 IX+07h~11h에 복사
    ldx zIX+1                       ; 3:A006 push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A008 pop iy                             IY = 머리 (IX는 생성 때 바뀜)
    stx zIY
    plx
    stx zIY+1
    ldy #$19                        ; 3:A00A ld (ix+019h),010h                  +19h = 목표 Y 10h
    lda #$10
    sta (zIX),y
    ldy #$1A                        ; 3:A00E ld (ix+01ah),080h                  +1Ah = 목표 X 80h (화면 가운데)
    lda #$80
    sta (zIX),y
    ldx zIX+1                       ; 3:A012 push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A014 pop hl
    stx zL0
    plx
    stx zH0
    ldx zL0                         ; 3:A015 ld (g_snake_prev_node),hl          직전 마디 = 머리. objA_init_0B가 읽음
    stx g_snake_prev_node
    ldx zH0
    stx g_snake_prev_node+1
    ldx zL0                         ; 3:A018 ld (0e810h),hl                     머리 주소. 각 몸통의 +1Ah에 들어감
    stx g_scratch+16
    ldx zH0
    stx g_scratch+16+1
    ldx #<$0050                     ; 3:A01B ld de,00050h                       +50h = 몸통 주소 목록
    stx zE0
    stz zD0
    clc                             ; 3:A01E add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx #$04                        ; 3:A01F ld b,004h                          몸통은 최대 4개
    stx zB0
z_L_A021:
    ldx zB0                         ; 3:A021 push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 3:A022 push hl
    phx
    ldx zL0
    phx
    ldy #$03                        ; 3:A023 ld e,(iy+003h)                     몸통의 시작 Y = 머리 Y
    lda (zIY),y
    sta zE0
    ldy #$05                        ; 3:A026 ld d,(iy+005h)                     시작 X = 머리 X
    lda (zIY),y
    sta zD0
    ldx #$0B                        ; 3:A029 ld c,00bh                          타입 0Bh
    stx zC0
    jsr z_object_a_alloc            ; 3:A02B call object_a_alloc                성공하면 IX = 새 몸통, 안에서 objA_init_0B 실행
    plx                             ; 3:A02E pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 3:A02F pop bc
    stx zC0
    plx
    stx zB0
    lda g_alloc_ok                  ; 3:A030 ld a,(g_alloc_ok)                  생성 결과 (1 성공, 0 실패)
                                    ; 3:A033 and a
    beq z_L_A043                    ; 3:A034 jr z,L_A043                        빈 칸이나 스프라이트가 없으면 여기까지만 잇는다
    ldx zIX+1                       ; 3:A036 push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A038 pop de                             DE = 새 몸통 주소
    stx zE0
    plx
    stx zD0
    sax                             ; 3:A039 ld (hl),e                          목록에 주소를 하위, 상위 순으로 적음
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 3:A03A inc l
    sax                             ; 3:A03B ld (hl),d
    lda zD0
    sta (zHL0)
    sax
    inc zL0                         ; 3:A03C inc l
    ldx zE0                         ; 3:A03D ld (g_snake_prev_node),de          다음 몸통이 따라갈 직전 마디를 갱신
    stx g_snake_prev_node
    ldx zD0
    stx g_snake_prev_node+1
    dec zB0                         ; 3:A041 djnz L_A021
    bne z_L_A021

; 목록을 닫고, 머리가 마지막 마디를 가리키게 한다.
z_L_A043:
    sax                             ; 3:A043 ld (hl),0ffh                       목록 끝 표시
    lda #$FF
    sta (zHL0)
    sax
    ldx g_snake_prev_node           ; 3:A045 ld hl,(g_snake_prev_node)          마지막 마디 (하나도 못 만들었으면 머리 자신)
    stx zL0
    ldx g_snake_prev_node+1
    stx zH0
    ldy #$17                        ; 3:A048 ld (iy+017h),l                     +17h/+18h = 마지막 마디 주소
    sax
    lda zL0
    sta (zIY),y
    sax
    ldy #$18                        ; 3:A04B ld (iy+018h),h
    sax
    lda zH0
    sta (zIY),y
    sax
    rts                             ; 3:A04E ret

; ---- objA_upd_0A   원본 3:A05E  (원본 파일 605Eh)
; 적 타입 0Ah(뱀의 머리, 눈알 모양, 스테이지 2·4·6)의 매 틱 갱신. 목표점 쪽으로 가속해 그 둘레를 흔들리며 난다.
; 입력: IX = 머리. 파괴: A, HL과 사격 루틴이 쓰는 레지스터. 호출: 뱅크 1 tbl_obj_a_update.
; 속도와 위치는 여기서 고치지 않는다. 뱅크 1 enemyA_update_slots가 가속도와 속도를 적용한다.
; 세로 가속도는 거리 x 16, 가로 가속도는 거리 그대로여서 세로로 훨씬 세게 당겨진다.
z_objA_upd_0A:
    jsr z_snake_fire_timer_tick     ; 3:A05E call snake_fire_timer_tick         40h틱마다 사격
    ldy #$19                        ; 3:A061 ld a,(ix+019h)                     +19h = 목표 Y
    lda (zIX),y
    ldy #$03                        ; 3:A064 sub (ix+003h)                      목표 Y - 현재 Y
    sec
    sbc (zIX),y
    stz zH0                         ; 3:A067 ld h,000h                          H = 부호 확장 (양수)
    bcs z_L_A06C                    ; 3:A069 jr nc,L_A06C                       목표가 아래이거나 같으면 양수
    dec zH0                         ; 3:A06B dec h                              목표가 위: H = FFh
z_L_A06C:
    sta zL0                         ; 3:A06C ld l,a
    asl zL0                         ; 3:A06D add hl,hl                          여기부터 네 번 두 배: 거리 x 16
    rol zH0
    asl zL0                         ; 3:A06E add hl,hl
    rol zH0
    asl zL0                         ; 3:A06F add hl,hl
    rol zH0
    asl zL0                         ; 3:A070 add hl,hl
    rol zH0
    ldy #$0C                        ; 3:A071 ld (ix+00ch),l                     +0Ch/+0Dh = Y 가속도
    lda zL0
    sta (zIX),y
    ldy #$0D                        ; 3:A074 ld (ix+00dh),h
    lda zH0
    sta (zIX),y
    ldy #$1A                        ; 3:A077 ld a,(ix+01ah)                     +1Ah = 목표 X
    lda (zIX),y
    ldy #$05                        ; 3:A07A sub (ix+005h)                      목표 X - 현재 X
    sec
    sbc (zIX),y
    stz zH0                         ; 3:A07D ld h,000h
    bcs z_L_A082                    ; 3:A07F jr nc,L_A082                       목표가 오른쪽이거나 같으면 양수
    dec zH0                         ; 3:A081 dec h                              목표가 왼쪽: H = FFh
z_L_A082:
    sta zL0                         ; 3:A082 ld l,a
    ldy #$0E                        ; 3:A083 ld (ix+00eh),l                     +0Eh/+0Fh = X 가속도 (배율 없음)
    lda zL0
    sta (zIX),y
    ldy #$0F                        ; 3:A086 ld (ix+00fh),h
    lda zH0
    sta (zIX),y
    lda g_scroll_delta              ; 3:A089 ld a,(g_scroll_delta)              이번 틱의 스크롤 픽셀 수
                                    ; 3:A08C and a
    bne r3_A08D                     ; 3:A08D ret z                              스크롤이 없으면 끝
    rts
r3_A08D:
    ldy #$03                        ; 3:A08E inc (ix+003h)                      화면을 따라 1픽셀 내림 (스크롤 양과 무관하게 1)
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$19                        ; 3:A091 inc (ix+019h)                      목표 Y도 함께 내림
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:A094 ret

; ---- objA_init_0B   원본 3:A095  (원본 파일 6095h)
; 적 타입 0Bh(뱀의 몸통)의 초기화. 직전 마디와 머리 주소를 기억하고 위치 기록 8칸을 현재 위치로 채운다.
; 입력: IX = 몸통, g_snake_prev_node = 직전 마디, E810h = 머리. 파괴: A, B, DE, HL.
; 호출: 뱅크 1 tbl_obj_a_init (A02Bh의 object_a_alloc을 거쳐 온다).
z_objA_init_0B:
    ldx #<(d_objA_box_A05A)         ; 3:A095 ld hl,objA_box_A05A                머리와 같은 상자
    stx zL0
    ldx #>(d_objA_box_A05A)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A098 call obj_set_hitbox
    ldx g_snake_prev_node           ; 3:A09B ld hl,(g_snake_prev_node)          바로 앞 마디 (첫 몸통이면 머리)
    stx zL0
    ldx g_snake_prev_node+1
    stx zH0
    ldy #$17                        ; 3:A09E ld (ix+017h),l                     +17h/+18h = 따라갈 앞 마디 주소
    lda zL0
    sta (zIX),y
    ldy #$18                        ; 3:A0A1 ld (ix+018h),h
    lda zH0
    sta (zIX),y
    cla                             ; 3:A0A4 xor a
    ldy #$19                        ; 3:A0A5 ld (ix+019h),a                     +19h = 위치 기록의 순환 색인
    sta (zIX),y
    ldy #$06                        ; 3:A0A8 ld (ix+006h),a                     +06h = 0: 속도로 움직이지 않음
    sta (zIX),y
    ldy #$10                        ; 3:A0AB ld (ix+010h),014h                  모양 14h
    sax
    lda #$14
    sta (zIX),y
    sax
    ldy #$11                        ; 3:A0AF ld (ix+011h),040h                  사격 타이머 40h
    sax
    lda #$40
    sta (zIX),y
    sax
    ldx g_scratch+16                ; 3:A0B3 ld hl,(0e810h)                     머리 주소
    stx zL0
    ldx g_scratch+16+1
    stx zH0
    ldy #$1A                        ; 3:A0B6 ld (ix+01ah),l                     +1Ah/+1Bh = 머리 주소. 몸통 공격에 맞을 때 뱅크 1 7E60h가 읽음
    sax
    lda zL0
    sta (zIX),y
    sax
    ldy #$1B                        ; 3:A0B9 ld (ix+01bh),h
    sax
    lda zH0
    sta (zIX),y
    sax
    ldx zIX+1                       ; 3:A0BC push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A0BE pop hl
    stx zL0
    plx
    stx zH0
    ldx #<$0040                     ; 3:A0BF ld de,00040h                       +40h = 위치 기록 {Y, X} 8칸
    stx zE0
    stz zD0
    clc                             ; 3:A0C2 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    ldy #$03                        ; 3:A0C3 ld e,(ix+003h)                     E = 현재 Y
    sax
    lda (zIX),y
    sta zE0
    sax
    ldy #$05                        ; 3:A0C6 ld d,(ix+005h)                     D = 현재 X
    sax
    lda (zIX),y
    sta zD0
    sax
    ldx #$08                        ; 3:A0C9 ld b,008h                          8칸 모두 같은 위치로
    stx zB0
z_L_A0CB:
    sax                             ; 3:A0CB ld (hl),e                          Y 기록
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 3:A0CC inc l
    sax                             ; 3:A0CD ld (hl),d                          X 기록
    lda zD0
    sta (zHL0)
    sax
    inc zL0                         ; 3:A0CE inc l
    dec zB0                         ; 3:A0CF djnz L_A0CB
    bne z_L_A0CB
    rts                             ; 3:A0D1 ret

; ---- objA_upd_0B   원본 3:A0D2  (원본 파일 60D2h)
; 적 타입 0Bh(뱀의 몸통)의 매 틱 갱신. 앞 마디가 8틱 전에 있던 자리로 옮긴다.
; 위치 기록 8칸을 돌려 쓰며, 한 칸을 읽어 자기 위치로 삼고 그 칸에 앞 마디의 현재 위치를 적는다.
; 입력: IX = 몸통. 파괴: A, BC, DE, HL. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_0B:
    jsr z_snake_fire_timer_tick     ; 3:A0D2 call snake_fire_timer_tick         40h틱마다 사격
    ldy #$17                        ; 3:A0D5 ld l,(ix+017h)                     앞 마디의 주소
    lda (zIX),y
    sta zL0
    ldy #$18                        ; 3:A0D8 ld h,(ix+018h)
    lda (zIX),y
    sta zH0
    inc zL0                         ; 3:A0DB inc l                              세 번 더해 앞 마디의 +03h(Y)로
    inc zL0                         ; 3:A0DC inc l
    inc zL0                         ; 3:A0DD inc l
    lda (zHL0)                      ; 3:A0DE ld e,(hl)                          E = 앞 마디의 Y
    sta zE0
    inc zL0                         ; 3:A0DF inc l                              앞 마디의 +05h(X)로
    inc zL0                         ; 3:A0E0 inc l
    lda (zHL0)                      ; 3:A0E1 ld d,(hl)                          D = 앞 마디의 X
    sta zD0
    ldx zIX+1                       ; 3:A0E2 push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A0E4 pop hl
    stx zL0
    plx
    stx zH0
    ldx #<$0040                     ; 3:A0E5 ld bc,00040h                       +40h = 위치 기록
    stx zC0
    stz zB0
    clc                             ; 3:A0E8 add hl,bc
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    ldy #$19                        ; 3:A0E9 ld a,(ix+019h)                     이번에 쓸 칸
    lda (zIX),y
    sax                             ; 3:A0EC inc (ix+019h)                      다음 틱은 다음 칸
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    and #$07                        ; 3:A0EF and 007h                           8칸 순환
    asl a                           ; 3:A0F1 add a,a                            칸마다 2바이트
    jsr z_add_hl_a                  ; 3:A0F2 call add_hl_a
    lda (zHL0)                      ; 3:A0F5 ld a,(hl)                          8틱 전 앞 마디의 Y
    ldy #$03                        ; 3:A0F6 ld (ix+003h),a
    sta (zIX),y
    lda zE0                         ; 3:A0F9 ld (hl),e                          같은 칸에 현재 Y 저장
    sta (zHL0)
    inc zL0                         ; 3:A0FA inc l
    lda (zHL0)                      ; 3:A0FB ld a,(hl)                          8틱 전 앞 마디의 X
    ldy #$05                        ; 3:A0FC ld (ix+005h),a
    sta (zIX),y
    lda zD0                         ; 3:A0FF ld (hl),d                          현재 X 저장
    sta (zHL0)
    rts                             ; 3:A100 ret

; ---- objA_init_0C   원본 3:A118  (원본 파일 6118h)
; 적 타입 0Ch(네모난 이빨 얼굴, 네 방향 도약, 스테이지 1·2·6)의 초기화. 타입 17h의 초기화도 이 루틴을 부른다.
; 입력: IX = 객체. 파괴: A, BC, DE, HL, AF'. 호출: 뱅크 1 tbl_obj_a_init, objA_init_17.
z_objA_init_0C:
    jsr z_free_if_near_after_column_change ; 3:A118 call free_if_near_after_column_change 열 변경 직후 가까우면 제거. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA0C_box)            ; 3:A11B ld hl,objA0C_box
    stx zL0
    ldx #>(d_objA0C_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A11E call obj_set_hitbox
    ldy #$06                        ; 3:A121 ld (ix+006h),000h                  속도 적용을 끔. 도약은 표로 좌표를 직접 바꿈
    cla
    sta (zIX),y
    ldx #<(d_objA0C_param)          ; 3:A125 ld hl,objA0C_param
    stx zL0
    ldx #>(d_objA0C_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 3:A128 jp obj_load_motion_template

; ---- objA_upd_0C   원본 3:A13A  (원본 파일 613Ah)
; 적 타입 0Ch의 매 틱 갱신. 배경과 함께 내려가면서 상태(+01h)별 처리기로 간다.
; 상태: 0 대기, 1 방향 고르기, 2~5 위·아래·왼쪽·오른쪽 도약, 6 착지 뒤 다시 도약.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_0C:
    jsr z_scroll_follow_y           ; 3:A13A call scroll_follow_y               Y에 이번 틱의 스크롤을 더함
    ldy #$01                        ; 3:A13D ld a,(ix+001h)                     +01h = 상태
    lda (zIX),y
    asl a                           ; 3:A140 call jump_inline_table             바로 뒤 표에서 상태 0~6의 처리기로 점프
    tax
    jmp (t_3_A140,x)

; ---- jumper_st6_rechoose_jump   원본 3:A151  (원본 파일 6151h)
; 상태 6. 착지하고 4틱 뒤, 가로세로 중 플레이어와 더 멀리 떨어진 축으로 다시 뛴다. 상태 1과 달리 줄이 맞지 않아도 뛴다.
; 뛸 곳이 막히면 상태 6에 남아 다음 틱에 또 시도한다. 타입 0Ch와 17h가 함께 쓴다.
; 실패가 이어져 +11h가 80h에서 7Fh로 넘어가면 0이 될 때까지 다시 기다린다.
z_jumper_st6_rechoose_jump:
    ldy #$11                        ; 3:A151 dec (ix+011h)                      +11h = 남은 대기
    lda (zIX),y
    dec a
    sta (zIX),y
    bmi z_L_A158                    ; 3:A154 jp m,L_A158                        0을 지나 음수: 대기가 끝났으므로 계속 시도
    beq r3_A157                     ; 3:A157 ret nz                             아직 양수면 대기
    rts
r3_A157:
z_L_A158:
    lda g_player_y                  ; 3:A158 ld a,(g_player_y)                  여기부터 C = 플레이어와의 세로 거리
    ldy #$03                        ; 3:A15B sub (ix+003h)
    sec
    sbc (zIX),y
    bcs z_L_A162                    ; 3:A15E jr nc,L_A162                       음수면 부호를 뒤집어 절댓값
    eor #$FF                        ; 3:A160 neg
    inc a
z_L_A162:
    sta zC0                         ; 3:A162 ld c,a
    lda g_player_x                  ; 3:A163 ld a,(g_player_x)                  여기부터 A = 가로 거리
    ldy #$05                        ; 3:A166 sub (ix+005h)
    sec
    sbc (zIX),y
    bcs z_L_A16D                    ; 3:A169 jr nc,L_A16D                       음수면 절댓값으로
    eor #$FF                        ; 3:A16B neg
    inc a
z_L_A16D:
    cmp zC0                         ; 3:A16D cp c                               가로 거리와 세로 거리 비교
    bcs z_L_A191                    ; 3:A16E jr nc,L_A191                       가로가 더 멀거나 같으면 좌우 도약
    bra z_L_A1AF                    ; 3:A170 jr L_A1AF                          세로가 더 멀면 위아래 도약

; ---- jumper_st0_wait   원본 3:A172  (원본 파일 6172h)
; 상태 0. +11h틱을 기다린 뒤 상태 1로 간다. 타입 0Ch, 0Fh, 17h가 함께 쓴다.
z_jumper_st0_wait:
    ldy #$11                        ; 3:A172 dec (ix+011h)                      +11h = 대기 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A175                     ; 3:A175 ret nz
    rts
r3_A175:
    ldy #$01                        ; 3:A176 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:A179 ret

; ---- jumper_choose_dir   원본 3:A17A  (원본 파일 617Ah)
; 상태 1. 플레이어와 가로나 세로로 줄이 맞을 때(±10h)만 그쪽으로 뛴다. 맞지 않으면 기다린다.
; 도약할 상태 번호를 C에 넣고 jumper_set_state로 간다. 착지점(20h픽셀 앞)이 땅이 아니면 상태를 바꾸지 않고 돌아간다.
; 타입 0Ch의 상태 1이며, 타입 17h의 상태 1(AA15h)도 부른다.
z_jumper_choose_dir:
    lda g_player_x                  ; 3:A17A ld a,(g_player_x)
    ldy #$05                        ; 3:A17D sub (ix+005h)
    sec
    sbc (zIX),y
    clc                             ; 3:A180 add a,010h                         -10h~+0Fh를 0~1Fh로 옮겨 한 번에 비교
    adc #$10
    cmp #$20                        ; 3:A182 cp 020h
    bcc z_L_A1AF                    ; 3:A184 jr c,L_A1AF                        가로 위치가 거의 같으면 위아래 도약
    lda g_player_y                  ; 3:A186 ld a,(g_player_y)                  세로도 같은 방법으로 검사
    ldy #$03                        ; 3:A189 sub (ix+003h)
    sec
    sbc (zIX),y
    clc                             ; 3:A18C add a,010h
    adc #$10
    cmp #$20                        ; 3:A18E cp 020h
    bcc r3_A190                     ; 3:A190 ret nc                             둘 다 어긋나면 이번 틱은 그대로
    rts
r3_A190:

; 좌우 도약. 플레이어가 있는 쪽으로 20h픽셀 앞을 조사한다.
z_L_A191:
    lda g_player_x                  ; 3:A191 ld a,(g_player_x)
    ldy #$05                        ; 3:A194 sub (ix+005h)                      플레이어 X - 객체 X
    sec
    sbc (zIX),y
    bcc z_L_A1A4                    ; 3:A197 jr c,L_A1A4                        carry = 플레이어가 왼쪽
    stz zL0                         ; 3:A199 ld hl,02000h                       오른쪽 20h픽셀: H = X 변위 +20h, L = Y 변위 0
    ldx #>$2000
    stx zH0
    jsr z_jumper_probe_landing      ; 3:A19C call jumper_probe_landing
    bcc r3_A19F                     ; 3:A19F ret c                              착지할 수 없으면 포기
    rts
r3_A19F:
    ldx #$05                        ; 3:A1A0 ld c,005h                          상태 5: 오른쪽 도약
    stx zC0
    bra z_jumper_set_state          ; 3:A1A2 jr jumper_set_state
z_L_A1A4:
    ldx #<$E000                     ; 3:A1A4 ld hl,0e000h                       왼쪽 20h픽셀: 값 E000h(H = -20h). g_map_ring 주소로 쓰는 것이 아님
    stx zL0
    ldx #>$E000
    stx zH0
    jsr z_jumper_probe_landing      ; 3:A1A7 call jumper_probe_landing
    bcc r3_A1AA                     ; 3:A1AA ret c                              착지할 수 없으면 포기
    rts
r3_A1AA:
    ldx #$04                        ; 3:A1AB ld c,004h                          상태 4: 왼쪽 도약
    stx zC0
    bra z_jumper_set_state          ; 3:A1AD jr jumper_set_state

; 위아래 도약. 플레이어가 있는 쪽으로 20h픽셀 앞을 조사한다.
z_L_A1AF:
    lda g_player_y                  ; 3:A1AF ld a,(g_player_y)
    ldy #$03                        ; 3:A1B2 sub (ix+003h)                      플레이어 Y - 객체 Y
    sec
    sbc (zIX),y
    bcc z_L_A1C2                    ; 3:A1B5 jr c,L_A1C2                        carry = 플레이어가 위
    ldx #<$0020                     ; 3:A1B7 ld hl,00020h                       아래로 20h픽셀: L = Y 변위 +20h, H = X 변위 0
    stx zL0
    stz zH0
    jsr z_jumper_probe_landing      ; 3:A1BA call jumper_probe_landing
    bcc r3_A1BD                     ; 3:A1BD ret c
    rts
r3_A1BD:
    ldx #$03                        ; 3:A1BE ld c,003h                          상태 3: 아래로 도약
    stx zC0
    bra z_jumper_set_state          ; 3:A1C0 jr jumper_set_state
z_L_A1C2:
    ldx #<$00E0                     ; 3:A1C2 ld hl,000e0h                       위로 20h픽셀: L = Y 변위 -20h(E0h)
    stx zL0
    stz zH0
    jsr z_jumper_probe_landing      ; 3:A1C5 call jumper_probe_landing
    bcc r3_A1C8                     ; 3:A1C8 ret c
    rts
r3_A1C8:
    ldx #$02                        ; 3:A1C9 ld c,002h                          상태 2: 위로 도약. 아래로 이어짐
    stx zC0

; ---- jumper_set_state   원본 3:A1CB  (원본 파일 61CBh)
; 상태를 C로 바꾸고 도약용 변수를 지운다. 타입 0Fh의 방향 고르기(A561h)도 부른다.
; 입력: IX = 객체, C = 새 상태. 출력: A = 0. 파괴: F.
z_jumper_set_state:
    ldy #$01                        ; 3:A1CB ld (ix+001h),c
    lda zC0
    sta (zIX),y
    cla                             ; 3:A1CE xor a
    ldy #$11                        ; 3:A1CF ld (ix+011h),a                     +11h 타이머
    sta (zIX),y
    ldy #$17                        ; 3:A1D2 ld (ix+017h),a                     +17h = 도약 단계 (표의 색인)
    sta (zIX),y
    ldy #$18                        ; 3:A1D5 ld (ix+018h),a                     +18h = 착지 표시
    sta (zIX),y
    rts                             ; 3:A1D8 ret

; ---- hopper_short_jump_down   원본 3:A1EE  (원본 파일 61EEh)
; 타입 0Fh의 상태 7: 아래로 짧게(8단계, 모두 +15픽셀) 뛴다.
; 아래 도약이지만 전용 표가 있으므로 부호를 뒤집지 않고 그대로 더한다.
z_hopper_short_jump_down:
    ldx #<(d_tbl_jump_arc_8c)       ; 3:A1EE ld hl,tbl_jump_arc_8c              짧은 아래 도약 표
    stx zL0
    ldx #>(d_tbl_jump_arc_8c)
    stx zH0
    bra z_L_A1F6                    ; 3:A1F1 jr L_A1F6

; ---- hopper_short_jump_up   원본 3:A1F3  (원본 파일 61F3h)
; 타입 0Fh의 상태 6: 위로 짧게(8단계, 모두 -15픽셀) 뛴다.
z_hopper_short_jump_up:
    ldx #<(d_tbl_jump_arc_8b)       ; 3:A1F3 ld hl,tbl_jump_arc_8b              짧은 위 도약 표
    stx zL0
    ldx #>(d_tbl_jump_arc_8b)
    stx zH0
z_L_A1F6:
    ldx #$01                        ; 3:A1F6 ld c,001h                          C = 1: 표의 값을 부호 그대로 더함
    stx zC0
    ldy #$17                        ; 3:A1F8 ld a,(ix+017h)                     +17h = 도약 단계
    lda (zIX),y
    cmp #$08                        ; 3:A1FB cp 008h                            8단계를 다 썼는가
    beq z_L_A241                    ; 3:A1FD jr z,L_A241                        끝났으면 착지 처리
    bra z_L_A22E                    ; 3:A1FF jr L_A22E

; ---- hopper_long_jump_up   원본 3:A201  (원본 파일 6201h)
; 타입 0Fh의 상태 2: 위로 길게(32단계, 모두 -96픽셀) 뛴다.
z_hopper_long_jump_up:
    ldx #<(d_tbl_jump_arc_32b)      ; 3:A201 ld hl,tbl_jump_arc_32b             긴 위아래 도약 표
    stx zL0
    ldx #>(d_tbl_jump_arc_32b)
    stx zH0
    ldx #$20                        ; 3:A204 ld b,020h                          32단계
    stx zB0
    bra z_L_A20D                    ; 3:A206 jr L_A20D

; ---- jumper_jump_up   원본 3:A208  (원본 파일 6208h)
; 상태 2: 위로 뛴다(22단계, 모두 -37픽셀). 타입 0Ch와 17h가 쓴다.
z_jumper_jump_up:
    ldx #<(d_tbl_jump_arc_22b)      ; 3:A208 ld hl,tbl_jump_arc_22b             보통 위아래 도약 표
    stx zL0
    ldx #>(d_tbl_jump_arc_22b)
    stx zH0
    ldx #$16                        ; 3:A20B ld b,016h                          22단계
    stx zB0
z_L_A20D:
    ldx #$01                        ; 3:A20D ld c,001h                          C = 1: 부호 그대로
    stx zC0
    ldy #$17                        ; 3:A20F ld a,(ix+017h)                     +17h = 도약 단계
    lda (zIX),y
    cmp zB0                         ; 3:A212 cp b
    beq z_L_A241                    ; 3:A213 jr z,L_A241                        다 썼으면 착지 처리
    bra z_L_A22E                    ; 3:A215 jr L_A22E                          아직이면 한 단계 이동

; ---- hopper_long_jump_down   원본 3:A217  (원본 파일 6217h)
; 타입 0Fh의 상태 3: 아래로 길게(32단계, 모두 +92픽셀) 뛴다. 위 도약 표를 거꾸로 읽고 부호를 뒤집는다.
z_hopper_long_jump_down:
    ldx #<(d_tbl_jump_arc_32b)      ; 3:A217 ld hl,tbl_jump_arc_32b             긴 위아래 도약 표
    stx zL0
    ldx #>(d_tbl_jump_arc_32b)
    stx zH0
    ldx #$20                        ; 3:A21A ld b,020h                          32단계
    stx zB0
    bra z_L_A223                    ; 3:A21C jr L_A223

; ---- jumper_jump_down   원본 3:A21E  (원본 파일 621Eh)
; 상태 3: 아래로 뛴다(22단계, 모두 +37픽셀). 타입 0Ch와 17h가 쓴다.
; 위 도약 표를 뒤에서부터 읽고 부호를 뒤집는다. 색인이 단계 수부터 1까지여서 첫 값은 표 바로 뒤의 바이트다
; (22단계 표는 다음 표의 F8h, 32단계 표는 tbl_jump_arc_8의 FCh). 표의 0번 값은 쓰지 않는다.
z_jumper_jump_down:
    ldx #<(d_tbl_jump_arc_22b)      ; 3:A21E ld hl,tbl_jump_arc_22b             보통 위아래 도약 표
    stx zL0
    ldx #>(d_tbl_jump_arc_22b)
    stx zH0
    ldx #$16                        ; 3:A221 ld b,016h                          22단계
    stx zB0
z_L_A223:
    stz zC0                         ; 3:A223 ld c,000h                          C = 0: 부호를 뒤집어 더함
    ldy #$17                        ; 3:A225 ld a,(ix+017h)                     +17h = 도약 단계
    lda (zIX),y
    cmp zB0                         ; 3:A228 cp b
    beq z_L_A241                    ; 3:A229 jr z,L_A241                        다 썼으면 착지 처리
    sec                             ; 3:A22B sub b                              단계 - 전체
    sbc zB0
    eor #$FF                        ; 3:A22C neg                                부호를 바꿔 색인 = 전체 - 단계 (전체~1)
    inc a

; 도약 한 단계: 표에서 Y 변화량을 읽어 Y에 더한다.
; 입력: HL = 도약 표, A = 색인, C = 1이면 부호 그대로, 0이면 반전.
z_L_A22E:
    ldy #$17                        ; 3:A22E inc (ix+017h)                      다음 틱의 단계
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    jsr z_add_hl_a                  ; 3:A231 call add_hl_a
    lda (zHL0)                      ; 3:A234 ld a,(hl)                          이번 단계의 Y 변화량
    dec zC0                         ; 3:A235 dec c                              C가 1이었으면 zero
    beq z_L_A23A                    ; 3:A236 jr z,L_A23A                        부호 그대로
    eor #$FF                        ; 3:A238 neg                                아래 도약: 부호 반전
    inc a
z_L_A23A:
    ldy #$03                        ; 3:A23A add a,(ix+003h)                    Y에 더함 (X는 이미 바뀌었거나 그대로)
    clc
    adc (zIX),y
    sta (zIX),y                     ; 3:A23D ld (ix+003h),a
    rts                             ; 3:A240 ret

; 도약 끝(착지). 상태 6으로 바꾸고 4틱 쉰다. 타입 0Fh는 +18h를 보고 상태 0으로 다시 바꾼다(A4EDh).
z_L_A241:
    ldy #$01                        ; 3:A241 ld (ix+001h),006h                  상태 6: 착지 뒤
    lda #$06
    sta (zIX),y
    ldy #$18                        ; 3:A245 ld (ix+018h),001h                  +18h = 착지 표시
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 3:A249 ld (ix+011h),004h                  다음 행동까지 4틱
    lda #$04
    sta (zIX),y
    rts                             ; 3:A24D ret

; ---- hopper_long_jump_left   원본 3:A24E  (원본 파일 624Eh)
; 타입 0Fh의 상태 4: 왼쪽으로 길게(틱마다 3픽셀, 32단계) 뛴다.
z_hopper_long_jump_left:
    ldx #<$FD00                     ; 3:A24E ld de,0fd00h                       X 변화 -3.0
    stx zE0
    ldx #>$FD00
    stx zD0
z_L_A251:
    jsr z_obj_add_de_to_x           ; 3:A251 call obj_add_de_to_x               X(+04h/+05h)에 DE를 더함
    ldx #$20                        ; 3:A254 ld c,020h                          32단계
    stx zC0
    ldx #<(d_tbl_jump_arc_32)       ; 3:A256 ld hl,tbl_jump_arc_32              긴 좌우 도약의 Y 곡선
    stx zL0
    ldx #>(d_tbl_jump_arc_32)
    stx zH0
    bra z_L_A266                    ; 3:A259 jr L_A266

; ---- jumper_jump_left   원본 3:A25B  (원본 파일 625Bh)
; 상태 4: 왼쪽으로 뛴다(틱마다 2.5픽셀, 22단계). 타입 0Ch와 17h가 쓴다.
z_jumper_jump_left:
    ldx #<$FD80                     ; 3:A25B ld de,0fd80h                       X 변화 -2.5
    stx zE0
    ldx #>$FD80
    stx zD0
z_L_A25E:
    jsr z_obj_add_de_to_x           ; 3:A25E call obj_add_de_to_x               X에 더함
    ldx #$16                        ; 3:A261 ld c,016h                          22단계
    stx zC0
    ldx #<(d_tbl_jump_arc_22)       ; 3:A263 ld hl,tbl_jump_arc_22              보통 좌우 도약의 Y 곡선
    stx zL0
    ldx #>(d_tbl_jump_arc_22)
    stx zH0

; 좌우 도약 한 단계. X는 이미 옮겼고 여기서는 솟았다 내려오는 Y 곡선을 더한다.
; 입력: HL = 곡선 표, C = 단계 수. 끝나는 틱에도 X는 한 번 더 움직인다.
z_L_A266:
    ldy #$17                        ; 3:A266 ld a,(ix+017h)                     A = 이번 단계
    lda (zIX),y
    sax                             ; 3:A269 inc (ix+017h)                      다음 틱의 단계
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    cmp zC0                         ; 3:A26C cp c
    beq z_L_A241                    ; 3:A26D jr z,L_A241                        다 썼으면 착지 처리
    jsr z_add_hl_a                  ; 3:A26F call add_hl_a
    lda (zHL0)                      ; 3:A272 ld a,(hl)                          Y 변화량
    bra z_L_A23A                    ; 3:A273 jr L_A23A                          부호 그대로 Y에 더함

; ---- hopper_short_jump_left   원본 3:A275  (원본 파일 6275h)
; 타입 0Fh의 상태 8: 왼쪽으로 짧게(틱마다 1픽셀, 8단계) 뛴다.
z_hopper_short_jump_left:
    ldy #$05                        ; 3:A275 dec (ix+005h)                      X를 1픽셀 왼쪽으로
    lda (zIX),y
    dec a
    sta (zIX),y
z_L_A278:
    ldx #$08                        ; 3:A278 ld c,008h                          8단계
    stx zC0
    ldx #<(d_tbl_jump_arc_8)        ; 3:A27A ld hl,tbl_jump_arc_8               짧은 좌우 도약의 Y 곡선
    stx zL0
    ldx #>(d_tbl_jump_arc_8)
    stx zH0
    bra z_L_A266                    ; 3:A27D jr L_A266

; ---- hopper_short_jump_right   원본 3:A27F  (원본 파일 627Fh)
; 타입 0Fh의 상태 9: 오른쪽으로 짧게 뛴다. 방향 말고는 상태 8과 같다.
z_hopper_short_jump_right:
    ldy #$05                        ; 3:A27F inc (ix+005h)                      X를 1픽셀 오른쪽으로
    lda (zIX),y
    inc a
    sta (zIX),y
    bra z_L_A278                    ; 3:A282 jr L_A278

; ---- hopper_long_jump_right   원본 3:A284  (원본 파일 6284h)
; 타입 0Fh의 상태 5: 오른쪽으로 길게 뛴다. 방향 말고는 상태 4와 같다.
z_hopper_long_jump_right:
    stz zE0                         ; 3:A284 ld de,00300h                       X 변화 +3.0
    ldx #>$0300
    stx zD0
    bra z_L_A251                    ; 3:A287 jr L_A251

; ---- jumper_jump_right   원본 3:A289  (원본 파일 6289h)
; 상태 5: 오른쪽으로 뛴다. 방향 말고는 A25Bh와 같다. 타입 0Ch와 17h가 쓴다.
z_jumper_jump_right:
    ldx #<$0280                     ; 3:A289 ld de,00280h                       X 변화 +2.5
    stx zE0
    ldx #>$0280
    stx zD0
    bra z_L_A25E                    ; 3:A28C jr L_A25E

; ---- objA_init_0D   원본 3:A31E  (원본 파일 631Eh)
; 적 타입 0Dh(납작한 모양, 스테이지 1·2·4·5)의 초기화. 땅에서 솟아오른 뒤 플레이어에게 돌진하는 적이다.
; 플레이어와 가로세로 모두 20h픽셀 안이면 나오지 않는다. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_0D:
    ldx #<$2020                     ; 3:A31E ld bc,02020h                       B = 세로 20h, C = 가로 20h
    stx zC0
    ldx #>$2020
    stx zB0
    jsr z_free_if_within_bc         ; 3:A321 call free_if_within_bc             이 범위 안에 플레이어가 있으면 객체를 없앰
    ldx #<(d_objA0D_box)            ; 3:A324 ld hl,objA0D_box
    stx zL0
    ldx #>(d_objA0D_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A327 call obj_set_hitbox
    ldy #$10                        ; 3:A32A ld (ix+010h),019h                  모양 19h
    sax
    lda #$19
    sta (zIX),y
    sax
    ldy #$11                        ; 3:A32E ld (ix+011h),008h                  첫 모양으로 8틱
    sax
    lda #$08
    sta (zIX),y
    sax
    stz zE0                         ; 3:A332 ld de,00000h
    stz zD0
    ldy #$17                        ; 3:A335 ld (ix+017h),d                     +17h = 0: 모양 바꾸기 단계
    sax
    lda zD0
    sta (zIX),y
    sax
    jsr z_set_vy                    ; 3:A338 call set_vy                        Y 속도 0
    jmp z_set_vx                    ; 3:A33B jp set_vx                          X 속도 0

; ---- objA_upd_0D   원본 3:A342  (원본 파일 6342h)
; 적 타입 0Dh의 매 틱 갱신. 상태 0에서 모양을 19h, 18h로 바꾸며 솟고(8틱씩, 판정 없음),
; 상태 1에서 모양 17h로 10h틱 머문 뒤 플레이어를 조준한 속도로 날아간다(상태 2).
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_0D:
    ldy #$01                        ; 3:A342 ld a,(ix+001h)                     +01h = 상태
    lda (zIX),y
    dec a                           ; 3:A345 dec a
    beq z_L_A36F                    ; 3:A346 jr z,L_A36F                        상태 1: 다 솟은 뒤 대기
    bmi r3_A348                     ; 3:A348 ret p                              상태 2 이상: 속도대로 날기만 함
    rts
r3_A348:
    ldy #$74                        ; 3:A349 ld (ix+074h),003h                  상태 0: 솟는 동안 판정 없음(+74h = 3)
    lda #$03
    sta (zIX),y
    jsr z_scroll_follow_y           ; 3:A34D call scroll_follow_y               배경과 함께 내려감
    ldy #$11                        ; 3:A350 dec (ix+011h)                      현재 모양의 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A353                     ; 3:A353 ret nz
    rts
r3_A353:
    ldy #$17                        ; 3:A354 bit 0,(ix+017h)                    +17h bit0: 두 번째 모양까지 보였는가
    lda (zIX),y
    and #$01
    bne z_L_A362                    ; 3:A358 jr nz,L_A362
    lda (zIX),y                     ; 3:A35A inc (ix+017h)                      표시해 두고
    inc a
    sta (zIX),y
    ldx #<$1808                     ; 3:A35D ld bc,01808h                       모양 18h로 8틱
    stx zC0
    ldx #>$1808
    stx zB0
    bra z_L_A368                    ; 3:A360 jr L_A368
z_L_A362:
    ldy #$01                        ; 3:A362 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldx #<$1710                     ; 3:A365 ld bc,01710h                       모양 17h로 10h틱
    stx zC0
    ldx #>$1710
    stx zB0
z_L_A368:
    ldy #$10                        ; 3:A368 ld (ix+010h),b                     +10h = 모양
    lda zB0
    sta (zIX),y
    ldy #$11                        ; 3:A36B ld (ix+011h),c                     +11h = 타이머
    lda zC0
    sta (zIX),y
    rts                             ; 3:A36E ret

; 상태 1. 판정을 켜고 10h틱 기다렸다가 돌진한다.
z_L_A36F:
    ldy #$74                        ; 3:A36F ld (ix+074h),000h                  +74h = 0: 탄과 플레이어 모두 판정
    cla
    sta (zIX),y
    jsr z_scroll_follow_y           ; 3:A373 call scroll_follow_y
    ldy #$11                        ; 3:A376 dec (ix+011h)                      대기 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A379                     ; 3:A379 ret nz
    rts
r3_A379:
    ldy #$01                        ; 3:A37A inc (ix+001h)                      상태 2: 돌진
    lda (zIX),y
    inc a
    sta (zIX),y
    lda #$A0                        ; 3:A37D ld a,0a0h                          속력 A0h + 랭크
    jmp z_aim_velocity_at_player    ; 3:A37F jp aim_velocity_at_player          지금의 플레이어 위치를 향한 속도를 넣음

; ---- objA_init_0E   원본 3:A382  (원본 파일 6382h)
; 적 타입 0Eh(방울 모양 괴물, 스테이지 2·6)의 초기화. 위로 오른 뒤 원을 돌고 다시 위로 나간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_0E:
    ldx #<(d_objA0E_box)            ; 3:A382 ld hl,objA0E_box
    stx zL0
    ldx #>(d_objA0E_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A385 call obj_set_hitbox
    ldy #$05                        ; 3:A388 bit 7,(ix+005h)                    X가 80h 이상인가
    lda (zIX),y
    and #$80
    cla                             ; 3:A38C ld a,000h                          왼쪽 절반: 0
    beq z_L_A391                    ; 3:A38E jr z,L_A391                        zero = 왼쪽 절반 (ld는 플래그를 바꾸지 않음)
    inc a                           ; 3:A390 inc a                              오른쪽 절반: 1
z_L_A391:
    ldy #$17                        ; 3:A391 ld (ix+017h),a                     +17h = 도는 방향과 중심이 놓일 쪽
    sta (zIX),y
    ldx #$30                        ; 3:A394 ld b,030h                          첫 사격까지의 기본 틱
    stx zB0
    jsr z_fire_timer_reload         ; 3:A396 call fire_timer_reload             +61h = 기본값 + 난수(0~0Fh) - 랭크 x 2
    ldx #<(d_objA0E_param)          ; 3:A399 ld hl,objA0E_param
    stx zL0
    ldx #>(d_objA0E_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 3:A39C jp obj_load_motion_template

; ---- objA_upd_0E   원본 3:A3AE  (원본 파일 63AEh)
; 적 타입 0Eh의 매 틱 갱신. 상태 0 상승(20h틱), 1 원운동(약 192틱, 세 바퀴), 2 다시 상승해 화면 밖으로.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_0E:
    ldx #<$1A08                     ; 3:A3AE ld bc,01a08h                       모양 1Ah/1Bh를 8틱마다 번갈아
    stx zC0
    ldx #>$1A08
    stx zB0
    jsr z_anim_two_frames           ; 3:A3B1 call anim_two_frames
    ldx #$30                        ; 3:A3B4 ld b,030h                          사격 간격의 기본값
    stx zB0
    jsr z_fire_timer_tick           ; 3:A3B6 call fire_timer_tick               랭크 0이면 쏘지 않음
    ldy #$01                        ; 3:A3B9 ld a,(ix+001h)                     +01h = 상태
    lda (zIX),y
    dec a                           ; 3:A3BC dec a
    beq z_L_A3EA                    ; 3:A3BD jr z,L_A3EA                        상태 1: 원운동
    bmi r3_A3BF                     ; 3:A3BF ret p                              상태 2: 속도대로 올라가기만 함
    rts
r3_A3BF:
    ldy #$11                        ; 3:A3C0 dec (ix+011h)                      상태 0: 남은 상승 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A3C3                     ; 3:A3C3 ret nz
    rts
r3_A3C3:
    ldy #$01                        ; 3:A3C4 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:A3C7 ld (ix+006h),000h                  속도 적용을 끄고 좌표를 직접 계산
    cla
    sta (zIX),y
    ldy #$11                        ; 3:A3CB ld (ix+011h),030h                  원운동 길이 30h (4틱마다 1 감소)
    lda #$30
    sta (zIX),y
    ldy #$18                        ; 3:A3CF ld (ix+018h),080h                  +18h = 각도 80h에서 시작
    lda #$80
    sta (zIX),y
    ldy #$03                        ; 3:A3D3 ld a,(ix+003h)
    lda (zIX),y
    ldy #$1A                        ; 3:A3D6 ld (ix+01ah),a                     +1Ah = 원의 중심 Y = 현재 Y
    sta (zIX),y
    ldy #$17                        ; 3:A3D9 bit 0,(ix+017h)                    왼쪽 절반에서 나왔는가
    lda (zIX),y
    and #$01
    php                             ; 3:A3DD ld a,040h                          왼쪽: 중심은 40h 오른쪽
    lda #$40
    plp
    beq z_L_A3E3                    ; 3:A3DF jr z,L_A3E3
    lda #$C0                        ; 3:A3E1 ld a,0c0h                          오른쪽: 중심은 40h 왼쪽
z_L_A3E3:
    ldy #$05                        ; 3:A3E3 add a,(ix+005h)
    clc
    adc (zIX),y
    ldy #$1B                        ; 3:A3E6 ld (ix+01bh),a                     +1Bh = 원의 중심 X
    sta (zIX),y
    rts                             ; 3:A3E9 ret

; 상태 1. 원을 돌다가 시간이 다 되면 속도를 되살려 위로 나간다.
z_L_A3EA:
    jsr z_orbit_position            ; 3:A3EA call orbit_position                이번 틱의 원 위 좌표
    lda g_play_frame_counter        ; 3:A3ED ld a,(g_play_frame_counter)
    and #$03                        ; 3:A3F0 and 003h                           플레이 4프레임마다 한 번만
    beq r3_A3F2                     ; 3:A3F2 ret nz
    rts
r3_A3F2:
    ldy #$11                        ; 3:A3F3 dec (ix+011h)                      남은 원운동 시간
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    beq r3_A3F6                     ; 3:A3F6 ret nz
    rts
r3_A3F6:
    ldy #$01                        ; 3:A3F7 inc (ix+001h)                      상태 2로
    sax
    lda (zIX),y
    inc a
    sta (zIX),y
    sax
    ldy #$06                        ; 3:A3FA ld (ix+006h),001h                  속도 적용을 다시 켬
    sax
    lda #$01
    sta (zIX),y
    sax
    stz zE0                         ; 3:A3FE ld de,00000h                       X 속도 0
    stz zD0
    jsr z_set_vx                    ; 3:A401 call set_vx
    ldx #<$FC00                     ; 3:A404 ld de,0fc00h                       Y 속도 -4: 위로 나감
    stx zE0
    ldx #>$FC00
    stx zD0
    jmp z_set_vy                    ; 3:A407 jp set_vy

; ---- objA_init_0F   원본 3:A457  (원본 파일 6457h)
; 적 타입 0Fh(크게 뛰는 괴물, 스테이지 3)의 초기화. 깊은 곳(속성 28h)만 골라 뛰어다닌다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_0F:
    jsr z_free_if_near_after_column_change ; 3:A457 call free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA0F_box)            ; 3:A45A ld hl,objA0F_box
    stx zL0
    ldx #>(d_objA0F_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A45D call obj_set_hitbox
    jsr z_obj_a0f_reload_fire_timer ; 3:A460 call obj_a0f_reload_fire_timer     사격 타이머 +1Fh
    ldx #<(d_objA0F_param)          ; 3:A463 ld hl,objA0F_param                 Y 속도 1.0: 늘 1픽셀씩 내려감 (+06h는 생성 때 1)
    stx zL0
    ldx #>(d_objA0F_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 3:A466 jp obj_load_motion_template

; ---- objA_upd_0F   원본 3:A485  (원본 파일 6485h)
; 적 타입 0Fh의 매 틱 갱신. 사격, 모양, 판정을 처리한 뒤 상태별 처리기로 간다.
; 상태: 0 대기, 1 방향 고르기, 2~5 긴 도약(위·아래·왼쪽·오른쪽), 6~9 짧은 도약(같은 순서).
; 상태가 2 이상이면 hopper_land_reset_state를 스택에 넣어, 도약 처리기의 ret 뒤에 이어서 실행되게 한다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_0F:
    jsr z_obj_a0f_fire_tick         ; 3:A485 call obj_a0f_fire_tick             타이머가 다 되면 발사
    jsr z_obj_a0f_set_shape_by_state ; 3:A488 call obj_a0f_set_shape_by_state    땅 위와 도약 중의 모양
    jsr z_obj_a0f_update_hitbox_kind ; 3:A48B call obj_a0f_update_hitbox_kind    높이 떠 있는 동안의 판정 대상
; [이식] 돌아갈 주소를 스택에 직접 쌓는 대신 보통 호출로 바꿨다. 착지 검사 뒤 hopper_land_reset_state로 가는 흐름은 같다.
;        원본 3:A48E~A498: ld hl,hopper_land_reset_state / ld a,(ix+001h) / cp 002h / jr c,L_A499 / push hl
    ldy #$01                        ; 3:A48E ld a,(ix+001h)
    lda (zIX),y
    cmp #$02                        ; 3:A48E cp 002h
    bcc z_P_A499                    ; 3:A48E jr c,P_A499
    jsr z_P_A499                    ; 3:A48E call P_A499
    bra z_hopper_land_reset_state   ; 3:A48E jp hopper_land_reset_state
z_P_A499:
                                    ; 3:A48E nop
    asl a                           ; 3:A499 call jump_inline_table             바로 뒤 표에서 상태 0~9의 처리기로 점프
    tax
    jmp (t_3_A499,x)

; ---- hopper_land_reset_state   원본 3:A4ED  (원본 파일 64EDh)
; 타입 0Fh의 착지 처리. A498h가 스택에 넣은 이 주소로 도약 처리기의 ret가 들어온다.
; 도약이 끝났으면(+18h = 1) 처리기가 넣은 상태 6을 0으로 덮어쓴다. 상태 6은 이 타입에서 위쪽 짧은 도약이기 때문이다.
z_hopper_land_reset_state:
    ldy #$18                        ; 3:A4ED ld a,(ix+018h)                     +18h = 착지 표시
    lda (zIX),y
                                    ; 3:A4F0 and a

; ---- hopper_land_reset_state_retz   원본 3:A4F1  (원본 파일 64F1h)
; 앞 루틴의 계속이다. 이 라벨로 직접 들어오는 코드는 찾지 못했다.
    bne r3_A4F1                     ; 3:A4F1 ret z                              아직 도약 중
    rts
r3_A4F1:
    ldy #$01                        ; 3:A4F2 ld (ix+001h),000h                  상태 0: 대기
    cla
    sta (zIX),y
    ldy #$11                        ; 3:A4F6 ld (ix+011h),004h                  4틱 쉼
    lda #$04
    sta (zIX),y
    rts                             ; 3:A4FA ret

; ---- hopper_choose_dir   원본 3:A4FB  (원본 파일 64FBh)
; 타입 0Fh의 상태 1. 플레이어와 더 멀리 떨어진 축부터 시도하고, 안 되면 다른 축, 그래도 안 되면 아무 방향이나 고른다.
; 입력: IX = 객체. 시도 루틴은 성공하면 상태까지 바꾸고 carry = 0으로 돌아온다.
z_hopper_choose_dir:
                                    ; 3:A4FB ld bc,00000h                       쓰이지 않음 (C는 조사할 때 다시 넣음)
    lda g_player_y                  ; 3:A4FE ld a,(g_player_y)
    ldy #$03                        ; 3:A501 sub (ix+003h)                      플레이어와의 세로 거리
    sec
    sbc (zIX),y
    bcs z_L_A508                    ; 3:A504 jr nc,L_A508                       음수면 절댓값으로
    eor #$FF                        ; 3:A506 neg
    inc a
z_L_A508:
    sta zE0                         ; 3:A508 ld e,a                             E = 세로 거리
    lda g_player_x                  ; 3:A509 ld a,(g_player_x)
    ldy #$05                        ; 3:A50C sub (ix+005h)                      가로 거리
    sec
    sbc (zIX),y
    bcs z_L_A513                    ; 3:A50F jr nc,L_A513                       음수면 절댓값으로
    eor #$FF                        ; 3:A511 neg
    inc a
z_L_A513:
    cmp zE0                         ; 3:A513 cp e                               가로 거리와 세로 거리 비교
    bcc z_L_A520                    ; 3:A514 jr c,L_A520                        세로가 더 멀면 위아래부터
    jsr z_hopper_try_horizontal     ; 3:A516 call hopper_try_horizontal         좌우부터 시도
    bcs r3_A519                     ; 3:A519 ret nc                             성공
    rts
r3_A519:
    jsr z_hopper_try_vertical_toward_player ; 3:A51A call hopper_try_vertical_toward_player 위아래 시도
    bcs r3_A51D                     ; 3:A51D ret nc
    rts
r3_A51D:
    bra z_L_A566                    ; 3:A51E jr L_A566                          둘 다 막힘: 무작위 순서로
z_L_A520:
    jsr z_hopper_try_vertical_toward_player ; 3:A520 call hopper_try_vertical_toward_player 위아래부터 시도
    bcs r3_A523                     ; 3:A523 ret nc                             성공
    rts
r3_A523:
    jsr z_hopper_try_horizontal     ; 3:A524 call hopper_try_horizontal         좌우 시도
    bcs r3_A527                     ; 3:A527 ret nc
    rts
r3_A527:
    bra z_L_A566                    ; 3:A528 jr L_A566                          둘 다 막힘: 무작위 순서로

; 두 축이 다 막혔을 때. 네 방향을 난수로 고른 순서대로 모두 시도한다. 전부 막히면 8틱 쉰다.
z_L_A566:
    jsr r_reg                       ; 3:A566 ld a,r                             R 레지스터를 난수로
    and #$0C                        ; 3:A568 and 00ch                           4바이트짜리 행 0~3의 시작 위치
    ldx #<(d_tbl_hopper_dir_order)  ; 3:A56A ld hl,tbl_hopper_dir_order
    stx zL0
    ldx #>(d_tbl_hopper_dir_order)
    stx zH0
    jsr z_add_hl_a                  ; 3:A56D call add_hl_a
    ldx #$04                        ; 3:A570 ld b,004h                          네 방향
    stx zB0
z_L_A572:
    ldx zH0                         ; 3:A572 push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 3:A573 push bc
    phx
    ldx zC0
    phx
    lda (zHL0)                      ; 3:A574 ld a,(hl)                          시도할 방향 (0 위, 1 아래, 2 왼쪽, 3 오른쪽)
    jsr z_hopper_try_dir            ; 3:A575 call hopper_try_dir
    plx                             ; 3:A578 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 3:A579 pop hl
    stx zL0
    plx
    stx zH0
    bcc z_L_A588                    ; 3:A57A jr nc,L_A588                       뛸 수 있음 (A = 0이나 4)
    inc zL0                         ; 3:A57C inc hl                             다음 방향
    bne m3_A57C
    inc zH0
m3_A57C:
    dec zB0                         ; 3:A57D djnz L_A572
    bne z_L_A572
    ldy #$01                        ; 3:A57F ld (ix+001h),000h                  모두 막힘: 상태 0
    cla
    sta (zIX),y
    ldy #$11                        ; 3:A583 ld (ix+011h),008h                  8틱 대기
    lda #$08
    sta (zIX),y
    rts                             ; 3:A587 ret
z_L_A588:
    sax                             ; 3:A588 ld c,(hl)                          C = 성공한 방향
    lda (zHL0)
    sta zC0
    sax
    inc zC0                         ; 3:A589 inc c                              두 번 더해 상태 = 방향 + 2
    inc zC0                         ; 3:A58A inc c
    jmp z_L_A55F                    ; 3:A58B jr L_A55F                          거리(A)를 더해 상태를 바꿈

; ---- objA_init_10   원본 3:A5FB  (원본 파일 65FBh)
; 적 타입 10h(땅속에서 솟는 머리, 스테이지 2·3·4·6)의 초기화. 숨은 상태로 시작한다. 끝은 아래로 이어진다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_10:
    ldx #<(d_objA10_box)            ; 3:A5FB ld hl,objA10_box
    stx zL0
    ldx #>(d_objA10_box)
    stx zH0
    jsr z_obj_set_hitbox_kind3      ; 3:A5FE call obj_set_hitbox_kind3          상자와 함께 +74h = 3(판정 없음)을 넣음
    ldy #$06                        ; 3:A601 ld (ix+006h),000h                  속도로 움직이지 않음
    cla
    sta (zIX),y
                                    ; 3:A605 ld a,(ix+015h)                     읽기만 하고 쓰지 않음 (바로 아래서 A를 지움)
    ldy #$15                        ; 3:A608 ld (ix+015h),000h                  +15h = 생성 인자를 지움 (부숴도 아이템 없음)
    cla
    sta (zIX),y

; ---- turret10_enter_hidden   원본 3:A60C  (원본 파일 660Ch)
; 포대를 숨긴다: 보이지 않고 맞지도 않는 채로 1Eh틱 기다리게 한다.
; 입력: IX = 객체. 파괴: A, F. 호출: objA_init_10에서 이어짐, objA_upd_10의 상태 4.
z_turret10_enter_hidden:
    cla                             ; 3:A60C xor a
    ldy #$10                        ; 3:A60D ld (ix+010h),021h                  모양 21h: 가장 낮게 솟은 그림
    sax
    lda #$21
    sta (zIX),y
    sax
    ldy #$14                        ; 3:A611 ld (ix+014h),a                     +14h = 0: 보이지 않음
    sta (zIX),y
    ldy #$17                        ; 3:A614 ld (ix+017h),001h                  +17h = 솟는 단계, 1부터
    sax
    lda #$01
    sta (zIX),y
    sax
    ldy #$25                        ; 3:A618 ld (ix+025h),a                     첫 스프라이트의 색 0
    sta (zIX),y
    ldy #$2A                        ; 3:A61B ld (ix+02ah),a                     둘째 스프라이트의 색 0
    sta (zIX),y
    ldy #$74                        ; 3:A61E ld (ix+074h),003h                  판정 없음
    sax
    lda #$03
    sta (zIX),y
    sax
    ldy #$11                        ; 3:A622 ld (ix+011h),01eh                  1Eh틱 숨어 있음
    sax
    lda #$1E
    sta (zIX),y
    sax
    rts                             ; 3:A626 ret

; ---- objA_upd_10   원본 3:A62B  (원본 파일 662Bh)
; 적 타입 10h의 매 틱 갱신. 배경에 붙어 내려가며 솟기, 사격, 숨기를 되풀이한다.
; 상태: 0 숨음(1Eh틱), 1 솟기, 2 사격, 3 내려가기, 4 사라지기 직전. 입력: IX = 객체.
; 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_10:
    jsr z_scroll_follow_y           ; 3:A62B call scroll_follow_y               배경과 함께 내려감
    ldy #$01                        ; 3:A62E ld a,(ix+001h)                     +01h = 상태
    lda (zIX),y
    dec a                           ; 3:A631 dec a
    beq z_L_A64D                    ; 3:A632 jr z,L_A64D                        상태 1: 솟기
    dec a                           ; 3:A634 dec a
    beq z_L_A665                    ; 3:A635 jr z,L_A665                        상태 2: 사격
    dec a                           ; 3:A637 dec a
    beq z_L_A677                    ; 3:A638 jr z,L_A677                        상태 3: 내려가기
    bmi *+5                         ; 3:A63A jp p,L_A68A                        상태 4: 사라지기 직전
    jmp z_L_A68A
    ldy #$11                        ; 3:A63D dec (ix+011h)                      상태 0: 남은 숨는 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A640                     ; 3:A640 ret nz
    rts
r3_A640:
    ldy #$14                        ; 3:A641 ld (ix+014h),001h                  보이게 함
    lda #$01
    sta (zIX),y
    ldy #$11                        ; 3:A645 ld (ix+011h),004h                  4틱 뒤 첫 단계
    lda #$04
    sta (zIX),y
    ldy #$01                        ; 3:A649 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:A64C ret

; 상태 1. 4틱마다 모양을 20h, 1Fh, 1Eh로 바꾸며 솟는다. 첫 단계부터 판정이 켜진다.
z_L_A64D:
    ldy #$11                        ; 3:A64D dec (ix+011h)                      단계의 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A650                     ; 3:A650 ret nz
    rts
r3_A650:
    ldy #$74                        ; 3:A651 ld (ix+074h),000h                  탄과 플레이어 모두 판정
    cla
    sta (zIX),y
    jsr z_turret10_set_step_shape   ; 3:A655 call turret10_set_step_shape       단계에 맞는 모양, 타이머 4틱
    ldy #$17                        ; 3:A658 inc (ix+017h)                      다음 단계
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 3:A65B ld a,(ix+017h)
    cmp #$04                        ; 3:A65E cp 004h                            단계 3까지 보였는가
    bcs r3_A660                     ; 3:A660 ret c
    rts
r3_A660:
    ldy #$01                        ; 3:A661 inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:A664 ret

; 상태 2. 다 솟고 4틱 뒤에 한 발 쏘고 상태 3으로 간다.
z_L_A665:
    ldy #$11                        ; 3:A665 dec (ix+011h)
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A668                     ; 3:A668 ret nz
    rts
r3_A668:
    ldy #$01                        ; 3:A669 inc (ix+001h)                      상태 3으로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 3:A66C ld (ix+011h),008h                  8틱 뒤 내려가기 시작
    lda #$08
    sta (zIX),y
    ldy #$17                        ; 3:A670 ld (ix+017h),002h                  단계 2(모양 1Fh)부터 거꾸로
    lda #$02
    sta (zIX),y
    jmp z_enemy_fire_at_obj         ; 3:A674 jp enemy_fire_at_obj               플레이어를 향해 발사

; 상태 3. 모양을 1Fh, 20h, 21h로 바꾸며 내려간다.
z_L_A677:
    ldy #$11                        ; 3:A677 dec (ix+011h)
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A67A                     ; 3:A67A ret nz
    rts
r3_A67A:
    jsr z_turret10_set_step_shape   ; 3:A67B call turret10_set_step_shape       단계에 맞는 모양, 타이머 4틱
    ldy #$17                        ; 3:A67E dec (ix+017h)                      이전 단계
    lda (zIX),y
    dec a
    sta (zIX),y
    bmi r3_A681                     ; 3:A681 ret p                              단계 0까지는 계속
    rts
r3_A681:
    ldy #$74                        ; 3:A682 ld (ix+074h),003h                  다 내려가면 판정 없음
    lda #$03
    sta (zIX),y
    ldy #$01                        ; 3:A686 inc (ix+001h)                      상태 4로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:A689 ret

; 상태 4. 4틱 뒤 완전히 숨고 처음으로 돌아간다.
z_L_A68A:
    ldy #$11                        ; 3:A68A dec (ix+011h)
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A68D                     ; 3:A68D ret nz
    rts
r3_A68D:
    jsr z_turret10_enter_hidden     ; 3:A68E call turret10_enter_hidden         보이지 않게 하고 1Eh틱 대기
    ldy #$01                        ; 3:A691 ld (ix+001h),000h                  상태 0으로
    cla
    sta (zIX),y
    rts                             ; 3:A695 ret

; ---- objA_init_11   원본 3:A6B8  (원본 파일 66B8h)
; 적 타입 11h(손가락이나 풀 같은 모양, 스테이지 2·5)의 초기화. 벽을 피해 배회하는 적이다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_11:
    jsr z_free_if_near_after_column_change ; 3:A6B8 call free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA11_box)            ; 3:A6BB ld hl,objA11_box
    stx zL0
    ldx #>(d_objA11_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A6BE call obj_set_hitbox
    ldx #<(d_objA11_param)          ; 3:A6C1 ld hl,objA11_param
    stx zL0
    ldx #>(d_objA11_param)
    stx zH0
    jsr z_obj_load_motion_template  ; 3:A6C4 call obj_load_motion_template
    ldy #$06                        ; 3:A6C7 ld (ix+006h),001h                  속도 적용을 켬: 내려오며 등장
    lda #$01
    sta (zIX),y
    ldx #$20                        ; 3:A6CB ld b,020h                          첫 사격까지의 기본 틱
    stx zB0
    jmp z_fire_timer_reload         ; 3:A6CD jp fire_timer_reload               +61h = 기본값 + 난수(0~0Fh) - 랭크 x 2

; ---- objA_upd_11   원본 3:A6DF  (원본 파일 66DFh)
; 적 타입 11h의 매 틱 갱신. 멈췄거나 가로로 갈 때는 배경과 함께 내려가고, 세로로 갈 때는 제 속도로만 움직인다.
; 상태: 0 내려오며 등장, 1 방향 고르기, 2 이동(최대 20h틱). 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_11:
    ldx #<$2208                     ; 3:A6DF ld bc,02208h                       모양 22h/23h를 8틱마다 번갈아
    stx zC0
    ldx #>$2208
    stx zB0
    jsr z_anim_two_frames           ; 3:A6E2 call anim_two_frames
    jsr z_obj_a11_fire_tick         ; 3:A6E5 call obj_a11_fire_tick             랭크 0에서도 쏨
    cla                             ; 3:A6E8 xor a
    ldy #$06                        ; 3:A6E9 cp (ix+006h)                       +06h = 0이면 멈춰 있음
    cmp (zIX),y
    beq z_L_A6F3                    ; 3:A6EC jr z,L_A6F3                        멈춤: 배경을 따라감
    ldy #$08                        ; 3:A6EE cp (ix+008h)                       Y 속도의 상위 바이트
    cmp (zIX),y
    bne z_L_A6F6                    ; 3:A6F1 jr nz,L_A6F6                       0이 아니면 세로로 이동 중
z_L_A6F3:
    jsr z_scroll_follow_y           ; 3:A6F3 call scroll_follow_y               Y에 스크롤을 더함
z_L_A6F6:
    ldy #$01                        ; 3:A6F6 ld a,(ix+001h)                     +01h = 상태
    lda (zIX),y
    asl a                           ; 3:A6F9 call jump_inline_table             바로 뒤 표에서 상태 0~2의 처리기로 점프
    tax
    jmp (t_3_A6F9,x)

; ---- wander_st0_initial_wait   원본 3:A702  (원본 파일 6702h)
; 상태 0. 10h틱 동안 내려온 뒤 상태 1로 간다.
z_wander_st0_initial_wait:
    ldy #$11                        ; 3:A702 dec (ix+011h)                      남은 등장 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A705                     ; 3:A705 ret nz
    rts
r3_A705:
    lda #$20                        ; 3:A706 ld (ix+011h),020h                  상태 1이 다시 넣는 값
    sta (zIX),y
    ldy #$7B                        ; 3:A70A ld (ix+07bh),000h                  +7Bh = 방향 고르기 횟수
    cla
    sta (zIX),y
    bra z_L_A71D                    ; 3:A70E jr L_A71D

; ---- wander_st1_choose_dir   원본 3:A710  (원본 파일 6710h)
; 상태 1. 멈춰서 방향을 고르고 상태 2로 간다.
z_wander_st1_choose_dir:
    ldy #$06                        ; 3:A710 ld (ix+006h),000h                  속도 적용을 끔. 이동은 상태 2가 다시 켬
    cla
    sta (zIX),y
    ldy #$11                        ; 3:A714 ld (ix+011h),020h                  한 번에 최대 20h틱 이동
    lda #$20
    sta (zIX),y
    jsr z_wander_choose_dir         ; 3:A718 call wander_choose_dir             X, Y 속도를 정함
    bra z_L_A71D                    ; 3:A71B jr L_A71D                          바로 다음 줄로 가므로 없어도 되는 점프

; 다음 상태로 간다.
z_L_A71D:
    ldy #$01                        ; 3:A71D inc (ix+001h)                      상태 0에서 1로, 1에서 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:A720 ret

; ---- wander_st2_move   원본 3:A740  (원본 파일 6740h)
; 상태 2. 벽에 닿거나 20h틱이 지나면 상태 1로 돌아가 방향을 다시 고른다.
z_wander_st2_move:
    jsr z_wander_step_check_wall    ; 3:A740 call wander_step_check_wall        carry = 벽
    bcc *+5                         ; 3:A743 jr c,L_A721                        벽: 다시 고르기
    jmp z_L_A721
    ldy #$11                        ; 3:A745 dec (ix+011h)                      남은 이동 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    bne *+5                         ; 3:A748 jr z,L_A721                        시간이 다 됨: 다시 고르기
    jmp z_L_A721
    rts                             ; 3:A74A ret

; ---- wander_turn_toward_player_x   원본 3:A75E  (원본 파일 675Eh)
; 플레이어가 있는 좌우 방향으로 속도를 정한다. 입력: IX = 객체. 출력: X가 같으면 zero(속도 그대로), 아니면 NZ.
z_wander_turn_toward_player_x:
    jsr z_cmp_player_x              ; 3:A75E call cmp_player_x                  플레이어 X와 객체 X 비교
    bne r3_A761                     ; 3:A761 ret z                              같으면 아무것도 하지 않음
    rts
r3_A761:
    bcc z_L_A76A                    ; 3:A762 jr nc,L_A76A                       플레이어가 오른쪽
    jsr z_wander_set_velocity_left  ; 3:A764 call wander_set_velocity_left      플레이어가 왼쪽
    ora #$01                        ; 3:A767 or 001h                            NZ로 만들어 정해졌음을 알림
    rts                             ; 3:A769 ret
z_L_A76A:
    jsr z_wander_set_velocity_right ; 3:A76A call wander_set_velocity_right     오른쪽 속도
    ora #$01                        ; 3:A76D or 001h                            NZ로 만들어 정해졌음을 알림
    rts                             ; 3:A76F ret

; ---- wander_turn_toward_player_y   원본 3:A770  (원본 파일 6770h)
; 플레이어가 있는 위아래 방향으로 속도를 정한다. 입력과 출력은 A75Eh와 같다(기준은 Y).
z_wander_turn_toward_player_y:
    jsr z_cmp_player_y              ; 3:A770 call cmp_player_y                  플레이어 Y와 객체 Y 비교
    bne r3_A773                     ; 3:A773 ret z                              같으면 아무것도 하지 않음
    rts
r3_A773:
    bcc z_L_A77C                    ; 3:A774 jr nc,L_A77C                       플레이어가 아래
    jsr z_wander_set_velocity_up    ; 3:A776 call wander_set_velocity_up        위로 가는 속도
    ora #$01                        ; 3:A779 or 001h                            NZ로 만듦
    rts                             ; 3:A77B ret
z_L_A77C:
    jsr z_wander_set_velocity_down  ; 3:A77C call wander_set_velocity_down      아래로 가는 속도
    ora #$01                        ; 3:A77F or 001h                            NZ로 만듦
    rts                             ; 3:A781 ret

; ---- wander_set_velocity_up   원본 3:A79A  (원본 파일 679Ah)
; 위로 가는 속도를 넣는다. 입력: IX = 객체. 파괴: DE, HL.
z_wander_set_velocity_up:
    ldx #<(d_tbl_wander_velocity)   ; 3:A79A ld hl,tbl_wander_velocity          위: X 0, Y -2.0
    stx zL0
    ldx #>(d_tbl_wander_velocity)
    stx zH0
    bra z_L_A7AC                    ; 3:A79D jr L_A7AC

; ---- wander_set_velocity_down   원본 3:A79F  (원본 파일 679Fh)
; 아래로 가는 속도를 넣는다.
z_wander_set_velocity_down:
    ldx #<(d_tbl_wander_velocity_1) ; 3:A79F ld hl,tbl_wander_velocity_1        아래: X 0, Y +2.0
    stx zL0
    ldx #>(d_tbl_wander_velocity_1)
    stx zH0
    bra z_L_A7AC                    ; 3:A7A2 jr L_A7AC

; ---- wander_set_velocity_right   원본 3:A7A4  (원본 파일 67A4h)
; 오른쪽으로 가는 속도를 넣는다. 플레이어가 오른쪽에 있거나 난수가 0·1일 때 쓴다.
z_wander_set_velocity_right:
    ldx #<(d_tbl_wander_velocity_2) ; 3:A7A4 ld hl,tbl_wander_velocity_2        오른쪽: X +2.0, Y 0
    stx zL0
    ldx #>(d_tbl_wander_velocity_2)
    stx zH0
    bra z_L_A7AC                    ; 3:A7A7 jr L_A7AC

; ---- wander_set_velocity_left   원본 3:A7A9  (원본 파일 67A9h)
; 왼쪽으로 가는 속도를 넣는다. 플레이어가 왼쪽에 있거나 난수가 2·3일 때 쓴다.
z_wander_set_velocity_left:
    ldx #<(d_tbl_wander_velocity_3) ; 3:A7A9 ld hl,tbl_wander_velocity_3        왼쪽: X -2.0, Y 0
    stx zL0
    ldx #>(d_tbl_wander_velocity_3)
    stx zH0
z_L_A7AC:
    sax                             ; 3:A7AC ld e,(hl)                          HL의 {X 속도, Y 속도}를 읽음. 먼저 X
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 3:A7AD inc hl
    bne m3_A7AD
    inc zH0
m3_A7AD:
    sax                             ; 3:A7AE ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    inc zL0                         ; 3:A7AF inc hl
    bne m3_A7AF
    inc zH0
m3_A7AF:
    ldx zH0                         ; 3:A7B0 push hl
    phx
    ldx zL0
    phx
    jsr z_set_vx                    ; 3:A7B1 call set_vx                        +09h/+0Ah에 저장
    plx                             ; 3:A7B4 pop hl                             이어서 Y 속도
    stx zL0
    plx
    stx zH0
    sax                             ; 3:A7B5 ld e,(hl)
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 3:A7B6 inc hl
    bne m3_A7B6
    inc zH0
m3_A7B6:
    sax                             ; 3:A7B7 ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    jmp z_set_vy                    ; 3:A7B8 jp set_vy                          +07h/+08h에 저장

; ---- objA_init_12   원본 3:A802  (원본 파일 6802h)
; 적 타입 12h(날벌레 모양, 스테이지 1·3·4)의 초기화. 나온 순간의 플레이어 위치로 곧장 날아간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_12:
    jsr z_obj_a12_init_common       ; 3:A802 call obj_a12_init_common           사격 지연, 상자, 시작 X
    lda #$80                        ; 3:A805 ld a,080h                          속력 80h + 랭크
    jsr z_aim_velocity_at_player    ; 3:A807 call aim_velocity_at_player        플레이어를 향한 X, Y 속도
    ldy #$0B                        ; 3:A80A ld (ix+00bh),000h                  가속 끔
    sax
    cla
    sta (zIX),y
    sax
    ldy #$10                        ; 3:A80E ld (ix+010h),024h                  모양 24h
    sax
    lda #$24
    sta (zIX),y
    sax
    rts                             ; 3:A812 ret

; ---- objA_upd_12   원본 3:A813  (원본 파일 6813h)
; 적 타입 12h의 매 틱 갱신. 날갯짓과 사격만 한다. 이동은 뱅크 1이 속도로 처리한다.
z_objA_upd_12:
    ldx #<$2404                     ; 3:A813 ld bc,02404h                       모양 24h/25h를 4틱마다 번갈아
    stx zC0
    ldx #>$2404
    stx zB0
    jsr z_anim_two_frames           ; 3:A816 call anim_two_frames
    bra z_obj_a_high_rank_fire_tick ; 3:A819 jp obj_a_high_rank_fire_tick       랭크 0Ch 이상에서만 쏨

; ---- objA_init_14   원본 3:A81C  (원본 파일 681Ch)
; 적 타입 14h(세 갈래 회전체, 스테이지 4·5·6)의 초기화. 좌우 가장자리에서 튕기며 위로 오른다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_14:
    ldx #<(d_objA14_param)          ; 3:A81C ld hl,objA14_param
    stx zL0
    ldx #>(d_objA14_param)
    stx zH0
    jsr z_objA_load_tpl_and_column  ; 3:A81F call objA_load_tpl_and_column      이동 값, 사격 지연, 상자, 시작 X
    ldy #$05                        ; 3:A822 ld a,(ix+005h)
    lda (zIX),y
    cmp #$80                        ; 3:A825 sra a                              산술 이동: 30h, 50h, B0h, D0h가 18h, 28h, D8h, E8h로
    ror a
    sta (zIX),y                     ; 3:A827 ld (ix+005h),a
    cmp #$80                        ; 3:A82A cp 080h                            화면 왼쪽인가
    ldx #<$0220                     ; 3:A82C ld de,00220h                       오른쪽에서 나오면 +2.125(바깥쪽)로 시작
    stx zE0
    ldx #>$0220
    stx zD0
    bcc j3_A82F                     ; 3:A82F jr nc,L_A834                       오른쪽 절반
    clc
    bra z_L_A834
j3_A82F:
    ldx #<$FDE0                     ; 3:A831 ld de,0fde0h                       왼쪽에서 나오면 -2.125(바깥쪽)로 시작
    stx zE0
    ldx #>$FDE0
    stx zD0
    sec
z_L_A834:
    jmp z_set_vx                    ; 3:A834 jp set_vx                          가장자리에서 곧 반대로 튕김

; ---- objA_upd_14   원본 3:A842  (원본 파일 6842h)
; 적 타입 14h의 매 틱 갱신. 효과음을 내며 오르고, 좌우 가장자리에 닿으면 X 속도를 뒤집는다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_14:
    lda g_snd_ch0_id                ; 3:A842 ld a,(g_snd_ch0_id)                채널 0에서 재생 중인 소리
                                    ; 3:A845 or a
    beq z_L_A852                    ; 3:A846 jr z,L_A852                        아무것도 없으면 효과음을 내지 않음
    lda g_snd_ch3_id                ; 3:A848 ld a,(g_snd_ch3_id)                채널 3의 소리
    sta zB0                         ; 3:A84B ld b,a
    lda #$0F                        ; 3:A84C ld a,00fh                          0Fh = 이 적의 효과음
    cmp zB0                         ; 3:A84E cp b
    beq r3_A84F                     ; 3:A84F call nz,sound_request_filtered     이미 나고 있지 않을 때만 요청
    jsr sound_request_filtered
r3_A84F:
z_L_A852:
    ldx #<$2804                     ; 3:A852 ld bc,02804h                       모양 28h/29h를 4틱마다 번갈아
    stx zC0
    ldx #>$2804
    stx zB0
    jsr z_anim_two_frames           ; 3:A855 call anim_two_frames
    jsr z_obj_a_high_rank_fire_tick ; 3:A858 call obj_a_high_rank_fire_tick     랭크 0Ch 이상에서만 쏨
    jsr z_obj_a14_reached_side_edge ; 3:A85B call obj_a14_reached_side_edge     진행 방향의 가장자리에 닿았는가
    bcs r3_A85E                     ; 3:A85E ret nc                             아니면 그대로
    rts
r3_A85E:
    ldy #$09                        ; 3:A85F ld e,(ix+009h)                     X 속도
    lda (zIX),y
    sta zE0
    ldy #$0A                        ; 3:A862 ld d,(ix+00ah)
    lda (zIX),y
    sta zD0
    jsr z_neg_de                    ; 3:A865 call neg_de                        부호 반전
    jmp z_set_vx                    ; 3:A868 jp set_vx                          반대쪽으로

; ---- obj_a_high_rank_fire_tick   원본 3:A87B  (원본 파일 687Bh)
; 랭크가 0Ch 이상일 때만 도는 사격 타이머. +17h가 0이 되면 다시 채우고 쏜다.
; 입력: IX = 객체. 호출: objA_upd_12, objA_upd_14.
z_obj_a_high_rank_fire_tick:
    lda g_rank                      ; 3:A87B ld a,(g_rank)
    cmp #$0C                        ; 3:A87E cp 00ch                            랭크 0Ch 미만은 쏘지 않음
    bcs r3_A880                     ; 3:A880 ret c
    rts
r3_A880:
    ldy #$17                        ; 3:A881 dec (ix+017h)                      +17h = 사격 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A884                     ; 3:A884 ret nz
    rts
r3_A884:
    jsr z_obj_a_reload_fire_delay_30 ; 3:A885 call obj_a_reload_fire_delay_30    기본값 30h로 다시 채움
    jmp z_enemy_fire_at_obj_not_near ; 3:A888 jp enemy_fire_at_obj_not_near      가까우면 쏘지 않는 조건으로 발사

; ---- objA_init_13   원본 3:A8D0  (원본 파일 68D0h)
; 적 타입 13h(해골, 스테이지 2·5·6)의 초기화. 정해진 점을 향해 날다가 도중에 플레이어 쪽으로 방향을 바꾼다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
; 버그: 표의 기록은 3바이트인데 색인은 2씩 커져서, 네 번 중 두 번은 어긋난 자리를 읽는다.
; 실제 {타이머, 목표 Y, 목표 X}: {18h,50h,30h}, {30h,28h,70h}, {70h,D0h,18h}, {18h,50h,D0h}.
z_objA_init_13:
    jsr z_free_if_near_after_column_change ; 3:A8D0 call free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA13_box)            ; 3:A8D3 ld hl,objA13_box
    stx zL0
    ldx #>(d_objA13_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A8D6 call obj_set_hitbox
    ldy #$10                        ; 3:A8D9 ld (ix+010h),026h                  모양 26h
    lda #$26
    sta (zIX),y
    ldx #<g_autospawn_x_idx2        ; 3:A8DD ld hl,g_autospawn_x_idx2           자동 출현과 함께 쓰는 순환 색인
    stx zL0
    ldx #>g_autospawn_x_idx2
    stx zH0
    lda (zHL0)                      ; 3:A8E0 inc (hl)
    inc a
    sta (zHL0)
    lda (zHL0)                      ; 3:A8E1 ld a,(hl)
    and #$03                        ; 3:A8E2 and 003h                           경로 번호 0~3
    asl a                           ; 3:A8E4 add a,a                            x 2. 기록이 3바이트이므로 x 3이어야 함
    ldx #<(d_tbl_objA13_variant)    ; 3:A8E5 ld hl,tbl_objA13_variant
    stx zL0
    ldx #>(d_tbl_objA13_variant)
    stx zH0
    jsr z_add_hl_a                  ; 3:A8E8 call add_hl_a
    lda (zHL0)                      ; 3:A8EB ld a,(hl)
    ldy #$11                        ; 3:A8EC ld (ix+011h),a                     +11h = 방향을 바꿀 때까지의 틱
    sta (zIX),y
    inc zL0                         ; 3:A8EF inc hl
    bne m3_A8EF
    inc zH0
m3_A8EF:
    lda (zHL0)                      ; 3:A8F0 ld c,(hl)                          C = 목표 Y
    sta zC0
    inc zL0                         ; 3:A8F1 inc hl
    bne m3_A8F1
    inc zH0
m3_A8F1:
    lda (zHL0)                      ; 3:A8F2 ld b,(hl)                          B = 목표 X
    sta zB0
    lda #$90                        ; 3:A8F3 ld a,090h                          속력 90h (랭크를 더하지 않음)
    jmp z_aim_velocity_at_point     ; 3:A8F5 jp aim_velocity_at_point           그 점을 향한 속도를 넣음

; ---- objA_upd_13   원본 3:A908  (원본 파일 6908h)
; 적 타입 13h의 매 틱 갱신. +11h틱 뒤 한 번만 플레이어 쪽으로 방향을 바꾼다. 입력: IX = 객체.
z_objA_upd_13:
    ldy #$01                        ; 3:A908 ld a,(ix+001h)                     +01h = 상태
    lda (zIX),y
    dec a                           ; 3:A90B dec a
    bne r3_A90C                     ; 3:A90C ret z                              상태 1: 이미 바꿈. 곧장 날기만 함
    rts
r3_A90C:
    ldy #$11                        ; 3:A90D dec (ix+011h)                      방향 전환까지 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A910                     ; 3:A910 ret nz
    rts
r3_A910:
    ldy #$01                        ; 3:A911 inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    lda #$90                        ; 3:A914 ld a,090h                          속력 90h + 랭크
    jmp z_aim_velocity_at_player    ; 3:A916 jp aim_velocity_at_player

; ---- objA_init_15   원본 3:A925  (원본 파일 6925h)
; 적 타입 15h(회색 바위, 스테이지 1~6)의 초기화. 가만히 있다가 플레이어가 다가오면 옆으로 돌진한다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init.
z_objA_init_15:
    ldx #<(d_objA15_box)            ; 3:A925 ld hl,objA15_box
    stx zL0
    ldx #>(d_objA15_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A928 call obj_set_hitbox
    ldy #$06                        ; 3:A92B ld (ix+006h),000h                  속도 적용을 끔: 돌진할 때 켬
    cla
    sta (zIX),y
    ldx #<(d_objA15_param)          ; 3:A92F ld hl,objA15_param
    stx zL0
    ldx #>(d_objA15_param)
    stx zH0
    jmp z_obj_load_motion_template  ; 3:A932 jp obj_load_motion_template

; ---- objA_upd_15   원본 3:A944  (원본 파일 6944h)
; 적 타입 15h의 매 틱 갱신. 상태 0 매복, 1 떨며 기다림, 2 돌진(10h틱, 64픽셀), 3 멈춤(이후 배경만 따라감).
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update.
z_objA_upd_15:
    jsr z_hit_sound                 ; 3:A944 call hit_sound                     피해를 입은 틱이면 효과음 10h
    jsr z_scroll_follow_y           ; 3:A947 call scroll_follow_y               배경과 함께 내려감
    ldy #$01                        ; 3:A94A ld a,(ix+001h)                     +01h = 상태
    lda (zIX),y
    dec a                           ; 3:A94D dec a
    beq z_L_A962                    ; 3:A94E jr z,L_A962                        상태 1: 떨기
    dec a                           ; 3:A950 dec a
    beq z_L_A97E                    ; 3:A951 jr z,L_A97E                        상태 2: 돌진
    bmi r3_A953                     ; 3:A953 ret p                              상태 3 이상: 아무것도 하지 않음
    rts
r3_A953:
    jsr z_abs_dy_player             ; 3:A954 call abs_dy_player                 상태 0: 플레이어와의 세로 거리
    cmp #$30                        ; 3:A957 cp 030h                            30h픽셀 안으로 들어왔는가
    bcc r3_A959                     ; 3:A959 ret nc
    rts
r3_A959:
    ldy #$01                        ; 3:A95A inc (ix+001h)                      상태 1로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$11                        ; 3:A95D ld (ix+011h),010h                  돌진할 틱 수
    lda #$10
    sta (zIX),y
    rts                             ; 3:A961 ret

; 상태 1. 제자리에서 떨다가 세로 10h, 가로 40h픽셀 안에 플레이어가 들어오면 그쪽으로 돌진한다.
z_L_A962:
    jsr z_obj_a15_shake_x           ; 3:A962 call obj_a15_shake_x               좌우로 1픽셀씩 떪
    jsr z_abs_dy_player             ; 3:A965 call abs_dy_player
    cmp #$10                        ; 3:A968 cp 010h                            세로로 거의 나란한가
    bcc r3_A96A                     ; 3:A96A ret nc
    rts
r3_A96A:
    jsr z_abs_dx_player             ; 3:A96B call abs_dx_player
    cmp #$40                        ; 3:A96E cp 040h                            가로 40h픽셀 안인가
    bcc r3_A970                     ; 3:A970 ret nc
    rts
r3_A970:
    ldy #$01                        ; 3:A971 inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:A974 inc (ix+006h)                      +06h = 1: 속도 적용을 켬
    lda (zIX),y
    inc a
    sta (zIX),y
    jsr z_cmp_player_x              ; 3:A977 call cmp_player_x                  carry = 플레이어가 왼쪽
    bcs r3_A97A                     ; 3:A97A ret nc                             오른쪽이면 +4 그대로
    rts
r3_A97A:
    jmp z_neg_vx                    ; 3:A97B jp neg_vx                          왼쪽이면 X 속도 부호 반전

; 상태 2. 구르는 모양으로 10h틱 달린 뒤 멈춘다. 다시 움직이지는 않는다.
z_L_A97E:
    ldx #<$2A04                     ; 3:A97E ld bc,02a04h                       모양 2Ah/2Bh를 4틱마다 번갈아
    stx zC0
    ldx #>$2A04
    stx zB0
    jsr z_anim_two_frames           ; 3:A981 call anim_two_frames
    ldy #$11                        ; 3:A984 dec (ix+011h)                      남은 돌진 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A987                     ; 3:A987 ret nz
    rts
r3_A987:
    ldy #$01                        ; 3:A988 inc (ix+001h)                      상태 3으로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 3:A98B dec (ix+006h)                      +06h = 0: 멈춤
    lda (zIX),y
    dec a
    sta (zIX),y
    rts                             ; 3:A98E ret

; ---- objA_init_16   원본 3:A9CB  (원본 파일 69CBh)
; 적 타입 16h(갈색 괴물)의 초기화. 나온 순간의 플레이어 위치로 곧장 날아간다.
; 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_init. 타입 16h를 만드는 코드로는 호출 경로 없는 A9A1h만 확인했다.
z_objA_init_16:
    ldx #<(d_objA16_box)            ; 3:A9CB ld hl,objA16_box
    stx zL0
    ldx #>(d_objA16_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A9CE call obj_set_hitbox
    ldy #$10                        ; 3:A9D1 ld (ix+010h),02ch                  모양 2Ch
    lda #$2C
    sta (zIX),y
    lda #$90                        ; 3:A9D5 ld a,090h                          속력 90h + 랭크
    jmp z_aim_velocity_at_player    ; 3:A9D7 jp aim_velocity_at_player          플레이어를 향한 X, Y 속도

; ---- objA_upd_16   원본 3:A9DE  (원본 파일 69DEh)
; 타입 16h의 갱신: 두 그림을 번갈아 보여 주기만 한다. 플레이어 쪽으로 곧장 날아가는 속도는 초기화에서 정해진다.
; 입력: IX = 객체. 갈색 괴물로 보인다. 뱅크 1의 갱신 분기표에서 부른다.
z_objA_upd_16:
    ldx #<$2C04                     ; 3:A9DE ld bc,02c04h                       그림 2Ch/2Dh를 4틱마다 교대
    stx zC0
    ldx #>$2C04
    stx zB0
    jmp z_anim_two_frames           ; 3:A9E1 jp anim_two_frames

; ---- objA_init_17   원본 3:A9EC  (원본 파일 69ECh)
; 타입 17h의 초기화: 처음에는 보이지 않고 판정도 없다. 나머지는 타입 0Ch와 같다.
; 천을 뒤집어쓴 듯한 모습의 도약형 적. 스테이지 4, 5, 6에 나온다. 입력: IX = 객체.
z_objA_init_17:
    cla                             ; 3:A9EC xor a
    ldy #$14                        ; 3:A9ED ld (ix+014h),a                     +14h = 0: 보이지 않음
    sta (zIX),y
    ldy #$1A                        ; 3:A9F0 ld (ix+01ah),a                     +1Ah = 0: 아직 점멸을 시작하지 않음
    sta (zIX),y
    ldy #$1D                        ; 3:A9F3 ld (ix+01dh),a                     +1Dh = 0: 출현 점멸을 한 적 없음
    sta (zIX),y
    jsr z_objA_init_0C              ; 3:A9F6 call objA_init_0C                  상자, 그림, 대기 시간은 타입 0Ch와 공통
    ldy #$74                        ; 3:A9F9 ld (ix+074h),003h                  +74h = 3: 판정 없음
    sax
    lda #$03
    sta (zIX),y
    sax
    rts                             ; 3:A9FD ret

; ---- objA_upd_17   원본 3:A9FE  (원본 파일 69FEh)
; 타입 17h의 갱신. 배경을 따라 움직이며 상태별 처리로 분기한다.
; 상태 1만 고유하고 나머지는 타입 0Ch의 도약 루틴을 같이 쓴다. 입력: IX = 객체.
z_objA_upd_17:
    jsr z_scroll_follow_y           ; 3:A9FE call scroll_follow_y               스크롤만큼 Y를 옮겨 땅에 붙어 있게 한다
    ldy #$01                        ; 3:AA01 ld a,(ix+001h)                     +01h: 상태
    lda (zIX),y
    asl a                           ; 3:AA04 call jump_inline_table             상태 0~6: A172 AA15 A208 A21E A25B A289 A151
    tax
    jmp (t_3_AA04,x)

; ---- objA17_st1_blink_before_jump   원본 3:AA15  (원본 파일 6A15h)
; 타입 17h의 상태 1: 도약 방향을 고른다. 첫 도약 때만 고른 상태를 미뤄 두고 16틱 점멸하며 나타난다.
; 입력: IX = 객체. 다시 이 상태로 와도 +1Dh가 0이 아니면 점멸 없이 바로 도약한다.
z_objA17_st1_blink_before_jump:
    ldy #$1A                        ; 3:AA15 ld a,(ix+01ah)                     +1Ah: 점멸 중이면 0이 아님
    lda (zIX),y
                                    ; 3:AA18 and a
    bne z_L_AA3E                    ; 3:AA19 jr nz,L_AA3E
    jsr z_jumper_choose_dir         ; 3:AA1B call jumper_choose_dir             갈 수 있는 쪽이면 상태를 2~5로 바꾼다
    ldy #$01                        ; 3:AA1E ld a,(ix+001h)
    lda (zIX),y
    cmp #$01                        ; 3:AA21 cp 001h                            여전히 1이면 도약할 곳을 찾지 못한 것
    bne r3_AA23                     ; 3:AA23 ret z
    rts
r3_AA23:
    ldy #$1D                        ; 3:AA24 ld a,(ix+01dh)                     +1Dh: 출현 점멸을 이미 했는가
    lda (zIX),y
                                    ; 3:AA27 and a
    beq r3_AA28                     ; 3:AA28 ret nz                             했으면 고른 상태 그대로 도약
    rts
r3_AA28:
    ldy #$01                        ; 3:AA29 ld a,(ix+001h)
    lda (zIX),y
    ldy #$1B                        ; 3:AA2C ld (ix+01bh),a                     +1Bh: 고른 도약 상태를 보관
    sta (zIX),y
    ldy #$01                        ; 3:AA2F ld (ix+001h),001h                  점멸이 끝날 때까지 상태 1에 머문다
    lda #$01
    sta (zIX),y
    ldy #$1A                        ; 3:AA33 inc (ix+01ah)                      점멸 시작
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$1C                        ; 3:AA36 ld (ix+01ch),010h                  +1Ch: 점멸 16틱
    lda #$10
    sta (zIX),y
    ldy #$1D                        ; 3:AA3A inc (ix+01dh)                      다음부터는 점멸하지 않음
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 3:AA3D ret

; 출현 점멸 중: 한 틱 걸러 보였다 사라진다. 끝나면 판정을 켜고 보관한 도약 상태로 넘어간다.
z_L_AA3E:
    lda g_play_frame_counter        ; 3:AA3E ld a,(g_play_frame_counter)
    and #$01                        ; 3:AA41 and 001h                           홀수 틱에만 보임
    ldy #$14                        ; 3:AA43 ld (ix+014h),a                     +14h: 표시 여부
    sta (zIX),y
    ldy #$1C                        ; 3:AA46 dec (ix+01ch)                      점멸 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_AA49                     ; 3:AA49 ret nz
    rts
r3_AA49:
    ldy #$14                        ; 3:AA4A ld (ix+014h),001h                  이제부터 계속 보임
    lda #$01
    sta (zIX),y
    ldy #$74                        ; 3:AA4E ld (ix+074h),000h                  +74h = 0: 플레이어와 탄 모두 판정
    cla
    sta (zIX),y
    ldy #$1B                        ; 3:AA52 ld a,(ix+01bh)                     보관해 둔 도약 상태
    lda (zIX),y
    ldy #$01                        ; 3:AA55 ld (ix+001h),a
    sta (zIX),y
    rts                             ; 3:AA58 ret

; ---- objA_init_1A   원본 3:AAE6  (원본 파일 6AE6h)
; 타입 1Ah의 초기화: 위에서 비스듬히 내려와 플레이어 위에서 멈춰 쏘는 적. 마른 인간형, 스테이지 5와 6.
; 입력: IX = 객체. 4마리를 격파할 때마다 아이템 01h가 나온다(뱅크 1 6971h).
z_objA_init_1A:
    ldy #$1A                        ; 3:AAE6 ld (ix+01ah),002h                  +1Ah: 종류 구분 2 = 타입 1Ah
    lda #$02
    sta (zIX),y
    ldx #<(d_objA1A_param)          ; 3:AAEA ld hl,objA1A_param
    stx zL0
    ldx #>(d_objA1A_param)
    stx zH0
    jsr z_obj_a18_init_common       ; 3:AAED call obj_a18_init_common
    ldy #$05                        ; 3:AAF0 bit 7,(ix+005h)                    X의 bit7: 화면 오른쪽 절반인가
    sax
    lda (zIX),y
    bit #$80
    sax
    bne r3_AAF4                     ; 3:AAF4 ret z                              왼쪽에서 나왔으면 오른쪽으로 그대로 진행
    rts
r3_AAF4:
    jmp z_neg_vx                    ; 3:AAF5 jp neg_vx                          오른쪽에서 나왔으면 왼쪽으로 진행

; ---- objA_upd_1A   원본 3:AB58  (원본 파일 6B58h)
; 타입 1Ah의 갱신: 벽에서 X 속도를 뒤집고 상태별로 분기한다. 입력: IX = 객체.
; 내려오기(0) → 멈춰 사격(1) → 위로 올라감(2) → 떠나감(3) 순서로 한 번만 진행한다.
z_objA_upd_1A:
    jsr z_walker_wall_chase         ; 3:AB58 call walker_wall_chase             타입 1Ah는 벽 반전만 적용된다
    jsr z_obj_a_follow_scroll_get_state ; 3:AB5B call obj_a_follow_scroll_get_state
    asl a                           ; 3:AB5E call jump_inline_table             상태 0~3: AB69 AB85 AB95 ABB9
    tax
    jmp (t_3_AB5E,x)

; ---- objA1A_st0_fly_until_over_player   원본 3:AB69  (원본 파일 6B69h)
; 타입 1Ah의 상태 0: 비스듬히 내려오다가 플레이어 위쪽에서 X가 맞으면 멈춘다.
; L_AB81(상태 번호 +1)은 타입 18h~1Ah의 여러 상태가 같이 쓰는 꼬리이다.
z_objA1A_st0_fly_until_over_player:
    ldx #<$5A08                     ; 3:AB69 ld bc,05a08h                       그림 5Ah/5Bh를 8틱마다 교대
    stx zC0
    ldx #>$5A08
    stx zB0
    jsr z_anim_two_frames           ; 3:AB6C call anim_two_frames
    jsr z_cmp_player_y              ; 3:AB6F call cmp_player_y                  캐리 = 플레이어가 객체보다 위
    bcc r3_AB72                     ; 3:AB72 ret c                              이미 플레이어를 지나쳐 내려왔으면 계속 비행
    rts
r3_AB72:
    jsr z_abs_dx_player             ; 3:AB73 call abs_dx_player
    cmp #$08                        ; 3:AB76 cp 008h                            X 차이가 8픽셀 미만인가
    bcc r3_AB78                     ; 3:AB78 ret nc
    rts
r3_AB78:
    ldy #$06                        ; 3:AB79 ld (ix+006h),000h                  이동 정지
    cla
    sta (zIX),y
    ldy #$17                        ; 3:AB7D ld (ix+017h),030h                  멈춰 있는 시간 48틱
    lda #$30
    sta (zIX),y
    jmp z_L_AB81

; ---- objA1A_st1_hover_attack   원본 3:AB85  (원본 파일 6B85h)
; 타입 1Ah의 상태 1: 48틱 동안 멈춰 쏜 뒤 위로 방향을 바꾼다.
z_objA1A_st1_hover_attack:
    jsr z_walker_attack_timer       ; 3:AB85 call walker_attack_timer           간격마다 플레이어 쪽으로 사격
    ldy #$17                        ; 3:AB88 dec (ix+017h)                      남은 정지 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_AB8B                     ; 3:AB8B ret nz
    rts
r3_AB8B:
    jsr z_neg_vy                    ; 3:AB8C call neg_vy                        Y 속도 +3 → -3: 상승
    ldy #$06                        ; 3:AB8F ld (ix+006h),001h                  이동 다시 시작
    lda #$01
    sta (zIX),y
    jmp z_L_AB81                    ; 3:AB93 jr L_AB81

; ---- objA1A_st2_rise_to_ceiling   원본 3:AB95  (원본 파일 6B95h)
; 타입 1Ah의 상태 2: 위쪽 16픽셀에 벽이 나올 때까지 올라간 뒤 마지막 돌진 방향을 정한다.
; 플레이어가 자기보다 위에 있으면 똑바로 아래로, 아니면 플레이어를 겨누어 날아간다.
z_objA1A_st2_rise_to_ceiling:
    ldx #<$5A08                     ; 3:AB95 ld bc,05a08h                       그림 5Ah/5Bh를 8틱마다 교대
    stx zC0
    ldx #>$5A08
    stx zB0
    jsr z_anim_two_frames           ; 3:AB98 call anim_two_frames
    jsr z_obj_a_probe_solid_16px_above ; 3:AB9B call obj_a_probe_solid_16px_above  캐리 = 16픽셀 위가 벽
    bcs r3_AB9E                     ; 3:AB9E ret nc                             벽이 없으면 계속 상승
    rts
r3_AB9E:
    jsr z_cmp_player_y              ; 3:AB9F call cmp_player_y                  캐리 = 플레이어가 객체보다 위
    bcc z_L_ABB2                    ; 3:ABA2 jr nc,L_ABB2                       플레이어가 같은 높이거나 아래면 조준
    stz zE0                         ; 3:ABA4 ld de,00000h                       X 속도 0
    stz zD0
    jsr z_set_vx                    ; 3:ABA7 call set_vx
    stz zE0                         ; 3:ABAA ld de,00300h                       Y 속도 +3: 똑바로 아래로
    ldx #>$0300
    stx zD0
    jsr z_set_vy                    ; 3:ABAD call set_vy
    jmp z_L_AB81                    ; 3:ABB0 jr L_AB81
z_L_ABB2:
    lda #$80                        ; 3:ABB2 ld a,080h                          빠르기 80h (루틴 안에서 랭크를 더함)
    jsr z_aim_velocity_at_player    ; 3:ABB4 call aim_velocity_at_player
    jmp z_L_AB81                    ; 3:ABB7 jr L_AB81

; ---- objA1A_st3_leave_anim   원본 3:ABB9  (원본 파일 6BB9h)
; 타입 1Ah의 상태 3: 정한 속도로 계속 날아가며 그림만 바꾼다. 화면 밖에서 공통 처리가 해제한다.
z_objA1A_st3_leave_anim:
    ldx #<$5A08                     ; 3:ABB9 ld bc,05a08h                       그림 5Ah/5Bh를 8틱마다 교대
    stx zC0
    ldx #>$5A08
    stx zB0
    jmp z_anim_two_frames           ; 3:ABBC jp anim_two_frames

; ---- fire_timer_reload   원본 1:713D  (원본 파일 313Dh)
; 다음 사격까지의 간격을 +61h에 넣는다. 간격 = B + 난수(0~15) - 2 x 랭크, 최소 6.
; 입력: IX = 객체, B = 기본 간격. 출력: ix+61h. 파괴: A, D, HL, F
; 부르는 코드의 B는 20h, 30h, 40h이고 랭크는 최대 0Fh라서 뺄셈이 0 아래로 내려가지 않는다.
z_fire_timer_reload:
    lda g_rank                      ; 1:713D ld a,(g_rank)                      난이도 랭크
    asl a                           ; 1:7140 add a,a                            랭크 x 2
    sta zD0                         ; 1:7141 ld d,a                             간격에서 뺄 양을 보관
    jsr z_rnd                       ; 1:7142 call rnd                           A = 난수 (B, D는 보존됨)
    and #$0F                        ; 1:7145 and 00fh                           난수 0~15
    clc                             ; 1:7147 add a,b                            기본 간격을 더함
    adc zB0
    sec                             ; 1:7148 sub d                              랭크가 높을수록 짧아짐
    sbc zD0
    cmp #$06                        ; 1:7149 cp 006h                            6보다 짧은지 검사
    bcs z_L_714F                    ; 1:714B jr nc,L_714F                       6 이상이면 그대로 사용
    lda #$06                        ; 1:714D ld a,006h                          최소 간격 6
z_L_714F:
    ldy #$61                        ; 1:714F ld (ix+061h),a                     +61h = 사격 타이머
    sta (zIX),y
    rts                             ; 1:7152 ret

; ---- enemy_fire_at_obj_not_near   원본 1:7803  (원본 파일 3803h)
; 가까이에서 쏘기 허용(g_shot_near_ok)을 끄고 enemy_fire_at_obj로 이어진다.
; 호출: 뱅크 3 A4E5h(타입 0Fh)와 A888h(랭크 0Ch 이상의 사격).
z_enemy_fire_at_obj_not_near:
    cla                             ; 1:7803 xor a
    sta g_shot_near_ok              ; 1:7804 ld (g_shot_near_ok),a              플레이어가 가까우면 쏘지 않게 함
    jmp z_enemy_fire_at_obj

; z_objA_init_01_x = 원본 2:999B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_01_x:
    ldx #<(d_objA01_box)            ; 2:999B ld hl,objA01_box                   판정 상자
    stx zL1
    ldx #>(d_objA01_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:999E call obj_set_hitbox
    lda g_rank                      ; 2:99A1 ld a,(g_rank)                      난이도 랭크 0~15
    ldx #<(d_objA01_param_0)        ; 2:99A4 ld hl,objA01_param_0               랭크 0~4
    stx zL1
    ldx #>(d_objA01_param_0)
    stx zH1
    cmp #$05                        ; 2:99A7 cp 005h
    bcc z_L_99B5_x                  ; 2:99A9 jr c,L_99B5
    ldx #<(d_objA01_param_1)        ; 2:99AB ld hl,objA01_param_1               랭크 5~9
    stx zL1
    ldx #>(d_objA01_param_1)
    stx zH1
    cmp #$0A                        ; 2:99AE cp 00ah
    bcc z_L_99B5_x                  ; 2:99B0 jr c,L_99B5
    ldx #<(d_objA01_param_2)        ; 2:99B2 ld hl,objA01_param_2               랭크 10 이상
    stx zL1
    ldx #>(d_objA01_param_2)
    stx zH1

; z_L_99B5_x = 원본 2:99B5 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_99B5_x:
    jsr z_obj_load_motion_template_x ; 2:99B5 call obj_load_motion_template      +07h~+11h에 속도, 가속도, 모양, 타이머를 넣음
    ldy #$05                        ; 2:99B8 bit 7,(ix+005h)                    X의 bit7: 화면 오른쪽 절반에서 나왔는가
    lda (zIX),y
    and #$80
    cla                             ; 2:99BC ld a,000h                          ld는 Z를 바꾸지 않음
    beq z_L_99C1_x                  ; 2:99BE jr z,L_99C1
    inc a                           ; 2:99C0 inc a

; z_L_99C1_x = 원본 2:99C1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_99C1_x:
    ldy #$18                        ; 2:99C1 ld (ix+018h),a                     +18h: 1이면 좌우를 뒤집은 경로
    sta (zIX),y
    ldy #$60                        ; 2:99C4 ld (ix+060h),000h                  +60h: 애니메이션 카운터
    cla
    sta (zIX),y
    ldx #$30                        ; 2:99C8 ld b,030h                          사격 간격의 기본값
    stx zB1
    jmp z_fire_timer_reload_x       ; 2:99CA jp fire_timer_reload               +61h에 첫 사격까지의 시간을 넣고 돌아감

; z_objA_init_02_x = 원본 2:9AF6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_02_x:
    ldx #<$2020                     ; 2:9AF6 ld bc,02020h                       Y 거리와 X 거리의 한계 20h
    stx zC1
    ldx #>$2020
    stx zB1
    jsr z_free_if_within_bc_x       ; 2:9AF9 call free_if_within_bc             플레이어 바로 옆이면 해제
    ldx #<(d_objA02_box)            ; 2:9AFC ld hl,objA02_box                   판정 상자
    stx zL1
    ldx #>(d_objA02_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9AFF call obj_set_hitbox
    ldy #$06                        ; 2:9B02 ld (ix+006h),000h                  +06h: 속도 사용 끔 (제자리)
    cla
    sta (zIX),y
    ldy #$10                        ; 2:9B06 ld (ix+010h),005h                  +10h: 모양 5
    lda #$05
    sta (zIX),y
    ldy #$11                        ; 2:9B0A ld (ix+011h),03ch                  +11h: 60틱 동안 점멸
    lda #$3C
    sta (zIX),y
    ldy #$74                        ; 2:9B0E ld (ix+074h),003h                  +74h: 3 = 판정 없음 (나타나는 동안)
    lda #$03
    sta (zIX),y
    rts                             ; 2:9B12 ret

; z_objA_init_03_x = 원본 2:9B9C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_03_x:
    ldx #<$2020                     ; 2:9B9C ld bc,02020h                       Y 거리와 X 거리의 한계 20h
    stx zC1
    ldx #>$2020
    stx zB1
    jsr z_free_if_within_bc_x       ; 2:9B9F call free_if_within_bc             플레이어 바로 옆이면 해제
    ldx #<(d_objA03_box)            ; 2:9BA2 ld hl,objA03_box                   판정 상자
    stx zL1
    ldx #>(d_objA03_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9BA5 call obj_set_hitbox
    cla                             ; 2:9BA8 xor a
    ldy #$06                        ; 2:9BA9 ld (ix+006h),a                     +06h: 속도 사용 끔
    sta (zIX),y
    ldy #$14                        ; 2:9BAC ld (ix+014h),a                     +14h: 0 = 보이지 않음
    sta (zIX),y
    ldy #$10                        ; 2:9BAF ld (ix+010h),006h                  +10h: 모양 6
    lda #$06
    sta (zIX),y
    jsr r_reg                       ; 2:9BB3 ld a,r                             R 레지스터를 간단한 난수로 씀
    and #$1F                        ; 2:9BB5 and 01fh
    clc                             ; 2:9BB7 add a,010h
    adc #$10
    ldy #$11                        ; 2:9BB9 ld (ix+011h),a                     +11h: 숨어 있는 시간 10h~2Fh틱
    sta (zIX),y
    ldy #$74                        ; 2:9BBC ld (ix+074h),003h                  +74h: 3 = 판정 없음
    lda #$03
    sta (zIX),y
    lda g_type03_quick              ; 2:9BC0 ld a,(g_type03_quick)              바로 나타나라는 표시 (1을 쓰는 9B7Fh의 호출자를 찾지 못함)
                                    ; 2:9BC3 and a
    bne r2_9BC4_2                   ; 2:9BC4 ret z
    rts
r2_9BC4_2:
    cla                             ; 2:9BC5 xor a
    sta g_type03_quick              ; 2:9BC6 ld (g_type03_quick),a              표시는 한 번만 씀
    ldy #$11                        ; 2:9BC9 ld (ix+011h),001h                  1틱 뒤에 나타나기 시작
    lda #$01
    sta (zIX),y
    rts                             ; 2:9BCD ret

; z_objA_init_04_x = 원본 2:9C33 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_04_x:
    jsr z_free_if_near_after_column_change_x ; 2:9C33 call free_if_near_after_column_change 열이 바뀐 직후 가까이 나왔으면 해제
    ldx #<(d_objA04_box)            ; 2:9C36 ld hl,objA04_box                   판정 상자
    stx zL1
    ldx #>(d_objA04_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9C39 call obj_set_hitbox
    ldy #$15                        ; 2:9C3C ld (ix+015h),009h                  +15h: 쓰러뜨리면 아이템 09h(컨티뉴 때 장비 보존)
    lda #$09
    sta (zIX),y
    ldx #<(d_objA04_param)          ; 2:9C40 ld hl,objA04_param                 움직임 템플릿
    stx zL1
    ldx #>(d_objA04_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 2:9C43 jp obj_load_motion_template

; z_objA_init_05_x = 원본 2:9D0A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_05_x:
    ldx #<(d_objA05_box)            ; 2:9D0A ld hl,objA05_box                   판정 상자
    stx zL1
    ldx #>(d_objA05_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9D0D call obj_set_hitbox
    ldx #<(d_objA05_param)          ; 2:9D10 ld hl,objA05_param                 움직임 템플릿
    stx zL1
    ldx #>(d_objA05_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 2:9D13 jp obj_load_motion_template

; z_objA_init_06_x = 원본 2:9D50 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_06_x:
    jsr z_objA_set_column_x_x       ; 2:9D50 call objA_set_column_x             X를 30h, 50h, B0h, D0h에서 차례로 고름
    ldx #<(d_objA06_box)            ; 2:9D53 ld hl,objA06_box                   판정 상자
    stx zL1
    ldx #>(d_objA06_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9D56 call obj_set_hitbox
    ldx #<(d_objA06_param)          ; 2:9D59 ld hl,objA06_param                 움직임 템플릿
    stx zL1
    ldx #>(d_objA06_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 2:9D5C jp obj_load_motion_template

; z_objA_init_07_x = 원본 2:9E07 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_07_x:
    jsr z_free_if_near_after_column_change_x ; 2:9E07 call free_if_near_after_column_change 열이 바뀐 직후 가까이 나왔으면 해제
    ldx #<(d_objA07_box)            ; 2:9E0A ld hl,objA07_box                   판정 상자
    stx zL1
    ldx #>(d_objA07_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9E0D call obj_set_hitbox
    ldy #$15                        ; 2:9E10 ld a,(ix+015h)                     +15h: 편대 인자의 하위 니블
    lda (zIX),y
    ldy #$17                        ; 2:9E13 ld (ix+017h),a                     +17h: 강한 개체 표시로 옮김 (bit0 = 자폭)
    sta (zIX),y
    ldy #$15                        ; 2:9E16 ld (ix+015h),000h                  쓰러뜨려도 아이템이 나오지 않게 함
    sax
    cla
    sta (zIX),y
    sax
    ora #$00                        ; 2:9E1A and a
    beq z_L_9E21_x                  ; 2:9E1B jr z,L_9E21
    ldy #$12                        ; 2:9E1D ld (ix+012h),005h                  +12h: 강한 개체의 HP 5
    lda #$05
    sta (zIX),y

; z_L_9E21_x = 원본 2:9E21 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_9E21_x:
    ldx #$40                        ; 2:9E21 ld b,040h                          사격 간격의 기본값
    stx zB1
    jsr z_fire_timer_reload_x       ; 2:9E23 call fire_timer_reload             +61h에 첫 사격까지의 시간을 넣음
    ldx #<(d_objA07_param)          ; 2:9E26 ld hl,objA07_param                 움직임 템플릿
    stx zL1
    ldx #>(d_objA07_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 2:9E29 jp obj_load_motion_template

; z_objA_init_09_x = 원본 2:9EFB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_09_x:
    jsr z_objA_set_column_x_x       ; 2:9EFB call objA_set_column_x             X를 30h, 50h, B0h, D0h에서 차례로 고름
    ldx #<(d_objA09_box)            ; 2:9EFE ld hl,objA09_box                   판정 상자
    stx zL1
    ldx #>(d_objA09_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9F01 call obj_set_hitbox
    ldx #<(d_objA09_param)          ; 2:9F04 ld hl,objA09_param                 움직임 템플릿
    stx zL1
    ldx #>(d_objA09_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 2:9F07 call obj_load_motion_template
    ldx #$30                        ; 2:9F0A ld b,030h                          사격 간격의 기본값
    stx zB1
    jmp z_fire_timer_reload_x       ; 2:9F0C jp fire_timer_reload               +61h에 첫 사격까지의 시간을 넣고 돌아감

; z_objA_init_0A_x = 원본 2:9FF7 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_0A_x:
    jsr z_free_if_near_after_column_change_x ; 2:9FF7 call free_if_near_after_column_change 열이 바뀐 직후 가까이 나왔으면 해제
    ldx #<(d_objA_box_A05A)         ; 2:9FFA ld hl,objA_box_A05A                판정 상자 (뱅크 3 A05Ah)
    stx zL1
    ldx #>(d_objA_box_A05A)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 2:9FFD call obj_set_hitbox                돌아온 뒤 뱅크 3 A000h에서 계속
    ldx #<(d_objA_param_A04F)       ; 3:A000 ld hl,objA_param_A04F              X 속도 0480h, 가속 켬, 모양 14h, 타이머 40h
    stx zL1
    ldx #>(d_objA_param_A04F)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:A003 call obj_load_motion_template      11바이트를 IX+07h~11h에 복사
    ldx zIX+1                       ; 3:A006 push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A008 pop iy                             IY = 머리 (IX는 생성 때 바뀜)
    stx zIY
    plx
    stx zIY+1
    ldy #$19                        ; 3:A00A ld (ix+019h),010h                  +19h = 목표 Y 10h
    lda #$10
    sta (zIX),y
    ldy #$1A                        ; 3:A00E ld (ix+01ah),080h                  +1Ah = 목표 X 80h (화면 가운데)
    lda #$80
    sta (zIX),y
    ldx zIX+1                       ; 3:A012 push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A014 pop hl
    stx zL1
    plx
    stx zH1
    ldx zL1                         ; 3:A015 ld (g_snake_prev_node),hl          직전 마디 = 머리. objA_init_0B가 읽음
    stx g_snake_prev_node
    ldx zH1
    stx g_snake_prev_node+1
    ldx zL1                         ; 3:A018 ld (0e810h),hl                     머리 주소. 각 몸통의 +1Ah에 들어감
    stx g_scratch+16
    ldx zH1
    stx g_scratch+16+1
    ldx #<$0050                     ; 3:A01B ld de,00050h                       +50h = 몸통 주소 목록
    stx zE1
    stz zD1
    clc                             ; 3:A01E add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    ldx #$04                        ; 3:A01F ld b,004h                          몸통은 최대 4개
    stx zB1

; z_L_A021_x = 원본 3:A021 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_A021_x:
    ldx zB1                         ; 3:A021 push bc
    phx
    ldx zC1
    phx
    ldx zH1                         ; 3:A022 push hl
    phx
    ldx zL1
    phx
    ldy #$03                        ; 3:A023 ld e,(iy+003h)                     몸통의 시작 Y = 머리 Y
    lda (zIY),y
    sta zE1
    ldy #$05                        ; 3:A026 ld d,(iy+005h)                     시작 X = 머리 X
    lda (zIY),y
    sta zD1
    ldx #$0B                        ; 3:A029 ld c,00bh                          타입 0Bh
    stx zC1
    jsr z_object_a_alloc_x          ; 3:A02B call object_a_alloc                성공하면 IX = 새 몸통, 안에서 objA_init_0B 실행
    plx                             ; 3:A02E pop hl
    stx zL1
    plx
    stx zH1
    plx                             ; 3:A02F pop bc
    stx zC1
    plx
    stx zB1
    lda g_alloc_ok                  ; 3:A030 ld a,(g_alloc_ok)                  생성 결과 (1 성공, 0 실패)
                                    ; 3:A033 and a
    beq z_L_A043_x                  ; 3:A034 jr z,L_A043                        빈 칸이나 스프라이트가 없으면 여기까지만 잇는다
    ldx zIX+1                       ; 3:A036 push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A038 pop de                             DE = 새 몸통 주소
    stx zE1
    plx
    stx zD1
    lda zE1                         ; 3:A039 ld (hl),e                          목록에 주소를 하위, 상위 순으로 적음
    sta (zHL1)
    inc zL1                         ; 3:A03A inc l
    lda zD1                         ; 3:A03B ld (hl),d
    sta (zHL1)
    inc zL1                         ; 3:A03C inc l
    ldx zE1                         ; 3:A03D ld (g_snake_prev_node),de          다음 몸통이 따라갈 직전 마디를 갱신
    stx g_snake_prev_node
    ldx zD1
    stx g_snake_prev_node+1
    dec zB1                         ; 3:A041 djnz L_A021
    bne z_L_A021_x

; z_L_A043_x = 원본 3:A043 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_A043_x:
    lda #$FF                        ; 3:A043 ld (hl),0ffh                       목록 끝 표시
    sta (zHL1)
    ldx g_snake_prev_node           ; 3:A045 ld hl,(g_snake_prev_node)          마지막 마디 (하나도 못 만들었으면 머리 자신)
    stx zL1
    ldx g_snake_prev_node+1
    stx zH1
    ldy #$17                        ; 3:A048 ld (iy+017h),l                     +17h/+18h = 마지막 마디 주소
    lda zL1
    sta (zIY),y
    ldy #$18                        ; 3:A04B ld (iy+018h),h
    lda zH1
    sta (zIY),y
    rts                             ; 3:A04E ret

; z_objA_init_0B_x = 원본 3:A095 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_0B_x:
    ldx #<(d_objA_box_A05A)         ; 3:A095 ld hl,objA_box_A05A                머리와 같은 상자
    stx zL1
    ldx #>(d_objA_box_A05A)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A098 call obj_set_hitbox
    ldx g_snake_prev_node           ; 3:A09B ld hl,(g_snake_prev_node)          바로 앞 마디 (첫 몸통이면 머리)
    stx zL1
    ldx g_snake_prev_node+1
    stx zH1
    ldy #$17                        ; 3:A09E ld (ix+017h),l                     +17h/+18h = 따라갈 앞 마디 주소
    lda zL1
    sta (zIX),y
    ldy #$18                        ; 3:A0A1 ld (ix+018h),h
    lda zH1
    sta (zIX),y
    cla                             ; 3:A0A4 xor a
    ldy #$19                        ; 3:A0A5 ld (ix+019h),a                     +19h = 위치 기록의 순환 색인
    sta (zIX),y
    ldy #$06                        ; 3:A0A8 ld (ix+006h),a                     +06h = 0: 속도로 움직이지 않음
    sta (zIX),y
    ldy #$10                        ; 3:A0AB ld (ix+010h),014h                  모양 14h
    lda #$14
    sta (zIX),y
    ldy #$11                        ; 3:A0AF ld (ix+011h),040h                  사격 타이머 40h
    lda #$40
    sta (zIX),y
    ldx g_scratch+16                ; 3:A0B3 ld hl,(0e810h)                     머리 주소
    stx zL1
    ldx g_scratch+16+1
    stx zH1
    ldy #$1A                        ; 3:A0B6 ld (ix+01ah),l                     +1Ah/+1Bh = 머리 주소. 몸통 공격에 맞을 때 뱅크 1 7E60h가 읽음
    lda zL1
    sta (zIX),y
    ldy #$1B                        ; 3:A0B9 ld (ix+01bh),h
    lda zH1
    sta (zIX),y
    ldx zIX+1                       ; 3:A0BC push ix
    phx
    ldx zIX
    phx
    plx                             ; 3:A0BE pop hl
    stx zL1
    plx
    stx zH1
    ldx #<$0040                     ; 3:A0BF ld de,00040h                       +40h = 위치 기록 {Y, X} 8칸
    stx zE1
    stz zD1
    clc                             ; 3:A0C2 add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    ldy #$03                        ; 3:A0C3 ld e,(ix+003h)                     E = 현재 Y
    lda (zIX),y
    sta zE1
    ldy #$05                        ; 3:A0C6 ld d,(ix+005h)                     D = 현재 X
    lda (zIX),y
    sta zD1
    ldx #$08                        ; 3:A0C9 ld b,008h                          8칸 모두 같은 위치로
    stx zB1

; z_L_A0CB_x = 원본 3:A0CB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_A0CB_x:
    lda zE1                         ; 3:A0CB ld (hl),e                          Y 기록
    sta (zHL1)
    inc zL1                         ; 3:A0CC inc l
    lda zD1                         ; 3:A0CD ld (hl),d                          X 기록
    sta (zHL1)
    inc zL1                         ; 3:A0CE inc l
    dec zB1                         ; 3:A0CF djnz L_A0CB
    bne z_L_A0CB_x
    rts                             ; 3:A0D1 ret

; z_objA_init_0C_x = 원본 3:A118 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_0C_x:
    jsr z_free_if_near_after_column_change_x ; 3:A118 call free_if_near_after_column_change 열 변경 직후 가까우면 제거. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA0C_box)            ; 3:A11B ld hl,objA0C_box
    stx zL1
    ldx #>(d_objA0C_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A11E call obj_set_hitbox
    ldy #$06                        ; 3:A121 ld (ix+006h),000h                  속도 적용을 끔. 도약은 표로 좌표를 직접 바꿈
    cla
    sta (zIX),y
    ldx #<(d_objA0C_param)          ; 3:A125 ld hl,objA0C_param
    stx zL1
    ldx #>(d_objA0C_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 3:A128 jp obj_load_motion_template

; z_objA_init_0D_x = 원본 3:A31E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_0D_x:
    ldx #<$2020                     ; 3:A31E ld bc,02020h                       B = 세로 20h, C = 가로 20h
    stx zC1
    ldx #>$2020
    stx zB1
    jsr z_free_if_within_bc_x       ; 3:A321 call free_if_within_bc             이 범위 안에 플레이어가 있으면 객체를 없앰
    ldx #<(d_objA0D_box)            ; 3:A324 ld hl,objA0D_box
    stx zL1
    ldx #>(d_objA0D_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A327 call obj_set_hitbox
    ldy #$10                        ; 3:A32A ld (ix+010h),019h                  모양 19h
    lda #$19
    sta (zIX),y
    ldy #$11                        ; 3:A32E ld (ix+011h),008h                  첫 모양으로 8틱
    lda #$08
    sta (zIX),y
    stz zE1                         ; 3:A332 ld de,00000h
    stz zD1
    ldy #$17                        ; 3:A335 ld (ix+017h),d                     +17h = 0: 모양 바꾸기 단계
    lda zD1
    sta (zIX),y
    jsr z_set_vy_x                  ; 3:A338 call set_vy                        Y 속도 0
    jmp z_set_vx_x                  ; 3:A33B jp set_vx                          X 속도 0

; z_objA_init_0E_x = 원본 3:A382 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_0E_x:
    ldx #<(d_objA0E_box)            ; 3:A382 ld hl,objA0E_box
    stx zL1
    ldx #>(d_objA0E_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A385 call obj_set_hitbox
    ldy #$05                        ; 3:A388 bit 7,(ix+005h)                    X가 80h 이상인가
    lda (zIX),y
    and #$80
    cla                             ; 3:A38C ld a,000h                          왼쪽 절반: 0
    beq z_L_A391_x                  ; 3:A38E jr z,L_A391                        zero = 왼쪽 절반 (ld는 플래그를 바꾸지 않음)
    inc a                           ; 3:A390 inc a                              오른쪽 절반: 1

; z_L_A391_x = 원본 3:A391 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_A391_x:
    ldy #$17                        ; 3:A391 ld (ix+017h),a                     +17h = 도는 방향과 중심이 놓일 쪽
    sta (zIX),y
    ldx #$30                        ; 3:A394 ld b,030h                          첫 사격까지의 기본 틱
    stx zB1
    jsr z_fire_timer_reload_x       ; 3:A396 call fire_timer_reload             +61h = 기본값 + 난수(0~0Fh) - 랭크 x 2
    ldx #<(d_objA0E_param)          ; 3:A399 ld hl,objA0E_param
    stx zL1
    ldx #>(d_objA0E_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 3:A39C jp obj_load_motion_template

; z_objA_init_0F_x = 원본 3:A457 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_0F_x:
    jsr z_free_if_near_after_column_change_x ; 3:A457 call free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA0F_box)            ; 3:A45A ld hl,objA0F_box
    stx zL1
    ldx #>(d_objA0F_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A45D call obj_set_hitbox
    jsr z_obj_a0f_reload_fire_timer_x ; 3:A460 call obj_a0f_reload_fire_timer     사격 타이머 +1Fh
    ldx #<(d_objA0F_param)          ; 3:A463 ld hl,objA0F_param                 Y 속도 1.0: 늘 1픽셀씩 내려감 (+06h는 생성 때 1)
    stx zL1
    ldx #>(d_objA0F_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 3:A466 jp obj_load_motion_template

; 상태를 정한다. 입력: C = 긴 도약의 상태(2~5), A = 0(길게)이나 4(짧게). 출력: carry = 0(성공).
z_L_A55F:
    clc                             ; 3:A55F add a,c                            짧은 도약이면 상태 6~9
    adc zC0
    sta zC0                         ; 3:A560 ld c,a
    jsr z_jumper_set_state          ; 3:A561 call jumper_set_state              단계와 착지 표시도 지움
                                    ; 3:A564 xor a                              carry = 0: 성공
    clc                             ; 3:A565 ret
    rts

; z_objA_init_10_x = 원본 3:A5FB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_10_x:
    ldx #<(d_objA10_box)            ; 3:A5FB ld hl,objA10_box
    stx zL1
    ldx #>(d_objA10_box)
    stx zH1
    jsr z_obj_set_hitbox_kind3_x    ; 3:A5FE call obj_set_hitbox_kind3          상자와 함께 +74h = 3(판정 없음)을 넣음
    ldy #$06                        ; 3:A601 ld (ix+006h),000h                  속도로 움직이지 않음
    cla
    sta (zIX),y
                                    ; 3:A605 ld a,(ix+015h)                     읽기만 하고 쓰지 않음 (바로 아래서 A를 지움)
    ldy #$15                        ; 3:A608 ld (ix+015h),000h                  +15h = 생성 인자를 지움 (부숴도 아이템 없음)
    cla
    sta (zIX),y
    cla                             ; 3:A60C xor a
    ldy #$10                        ; 3:A60D ld (ix+010h),021h                  모양 21h: 가장 낮게 솟은 그림
    sax
    lda #$21
    sta (zIX),y
    sax
    ldy #$14                        ; 3:A611 ld (ix+014h),a                     +14h = 0: 보이지 않음
    sta (zIX),y
    ldy #$17                        ; 3:A614 ld (ix+017h),001h                  +17h = 솟는 단계, 1부터
    sax
    lda #$01
    sta (zIX),y
    sax
    ldy #$25                        ; 3:A618 ld (ix+025h),a                     첫 스프라이트의 색 0
    sta (zIX),y
    ldy #$2A                        ; 3:A61B ld (ix+02ah),a                     둘째 스프라이트의 색 0
    sta (zIX),y
    ldy #$74                        ; 3:A61E ld (ix+074h),003h                  판정 없음
    lda #$03
    sta (zIX),y
    ldy #$11                        ; 3:A622 ld (ix+011h),01eh                  1Eh틱 숨어 있음
    lda #$1E
    sta (zIX),y
    rts                             ; 3:A626 ret

; z_objA_init_11_x = 원본 3:A6B8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_11_x:
    jsr z_free_if_near_after_column_change_x ; 3:A6B8 call free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA11_box)            ; 3:A6BB ld hl,objA11_box
    stx zL1
    ldx #>(d_objA11_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A6BE call obj_set_hitbox
    ldx #<(d_objA11_param)          ; 3:A6C1 ld hl,objA11_param
    stx zL1
    ldx #>(d_objA11_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:A6C4 call obj_load_motion_template
    ldy #$06                        ; 3:A6C7 ld (ix+006h),001h                  속도 적용을 켬: 내려오며 등장
    lda #$01
    sta (zIX),y
    ldx #$20                        ; 3:A6CB ld b,020h                          첫 사격까지의 기본 틱
    stx zB1
    jmp z_fire_timer_reload_x       ; 3:A6CD jp fire_timer_reload               +61h = 기본값 + 난수(0~0Fh) - 랭크 x 2

; 이전 상태로 돌아간다. 이동(상태 2)을 마치고 방향을 다시 고를 때 쓴다.
z_L_A721:
    ldy #$01                        ; 3:A721 dec (ix+001h)                      상태 2에서 1로
    lda (zIX),y
    dec a
    sta (zIX),y
    rts                             ; 3:A724 ret

; z_objA_init_12_x = 원본 3:A802 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_12_x:
    jsr z_obj_a12_init_common_x     ; 3:A802 call obj_a12_init_common           사격 지연, 상자, 시작 X
    lda #$80                        ; 3:A805 ld a,080h                          속력 80h + 랭크
    jsr z_aim_velocity_at_player_x  ; 3:A807 call aim_velocity_at_player        플레이어를 향한 X, Y 속도
    ldy #$0B                        ; 3:A80A ld (ix+00bh),000h                  가속 끔
    cla
    sta (zIX),y
    ldy #$10                        ; 3:A80E ld (ix+010h),024h                  모양 24h
    lda #$24
    sta (zIX),y
    rts                             ; 3:A812 ret

; z_objA_init_14_x = 원본 3:A81C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_14_x:
    ldx #<(d_objA14_param)          ; 3:A81C ld hl,objA14_param
    stx zL1
    ldx #>(d_objA14_param)
    stx zH1
    jsr z_objA_load_tpl_and_column_x ; 3:A81F call objA_load_tpl_and_column      이동 값, 사격 지연, 상자, 시작 X
    ldy #$05                        ; 3:A822 ld a,(ix+005h)
    lda (zIX),y
    cmp #$80                        ; 3:A825 sra a                              산술 이동: 30h, 50h, B0h, D0h가 18h, 28h, D8h, E8h로
    ror a
    sta (zIX),y                     ; 3:A827 ld (ix+005h),a
    cmp #$80                        ; 3:A82A cp 080h                            화면 왼쪽인가
    ldx #<$0220                     ; 3:A82C ld de,00220h                       오른쪽에서 나오면 +2.125(바깥쪽)로 시작
    stx zE1
    ldx #>$0220
    stx zD1
    bcs z_L_A834_x                  ; 3:A82F jr nc,L_A834                       오른쪽 절반
    ldx #<$FDE0                     ; 3:A831 ld de,0fde0h                       왼쪽에서 나오면 -2.125(바깥쪽)로 시작
    stx zE1
    ldx #>$FDE0
    stx zD1

; z_L_A834_x = 원본 3:A834 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_A834_x:
    jmp z_set_vx_x                  ; 3:A834 jp set_vx                          가장자리에서 곧 반대로 튕김

; z_objA_init_13_x = 원본 3:A8D0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_13_x:
    jsr z_free_if_near_after_column_change_x ; 3:A8D0 call free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음
    ldx #<(d_objA13_box)            ; 3:A8D3 ld hl,objA13_box
    stx zL1
    ldx #>(d_objA13_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A8D6 call obj_set_hitbox
    ldy #$10                        ; 3:A8D9 ld (ix+010h),026h                  모양 26h
    lda #$26
    sta (zIX),y
    ldx #<g_autospawn_x_idx2        ; 3:A8DD ld hl,g_autospawn_x_idx2           자동 출현과 함께 쓰는 순환 색인
    stx zL1
    ldx #>g_autospawn_x_idx2
    stx zH1
    lda (zHL1)                      ; 3:A8E0 inc (hl)
    inc a
    sta (zHL1)
    lda (zHL1)                      ; 3:A8E1 ld a,(hl)
    and #$03                        ; 3:A8E2 and 003h                           경로 번호 0~3
    asl a                           ; 3:A8E4 add a,a                            x 2. 기록이 3바이트이므로 x 3이어야 함
    ldx #<(d_tbl_objA13_variant)    ; 3:A8E5 ld hl,tbl_objA13_variant
    stx zL1
    ldx #>(d_tbl_objA13_variant)
    stx zH1
    jsr z_add_hl_a_x                ; 3:A8E8 call add_hl_a
    lda (zHL1)                      ; 3:A8EB ld a,(hl)
    ldy #$11                        ; 3:A8EC ld (ix+011h),a                     +11h = 방향을 바꿀 때까지의 틱
    sta (zIX),y
    inc zL1                         ; 3:A8EF inc hl
    bne m3_A8EF_2
    inc zH1
m3_A8EF_2:
    lda (zHL1)                      ; 3:A8F0 ld c,(hl)                          C = 목표 Y
    sta zC1
    inc zL1                         ; 3:A8F1 inc hl
    bne m3_A8F1_2
    inc zH1
m3_A8F1_2:
    lda (zHL1)                      ; 3:A8F2 ld b,(hl)                          B = 목표 X
    sta zB1
    lda #$90                        ; 3:A8F3 ld a,090h                          속력 90h (랭크를 더하지 않음)
    jmp z_aim_velocity_at_point_x   ; 3:A8F5 jp aim_velocity_at_point           그 점을 향한 속도를 넣음

; z_objA_init_15_x = 원본 3:A925 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_15_x:
    ldx #<(d_objA15_box)            ; 3:A925 ld hl,objA15_box
    stx zL1
    ldx #>(d_objA15_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A928 call obj_set_hitbox
    ldy #$06                        ; 3:A92B ld (ix+006h),000h                  속도 적용을 끔: 돌진할 때 켬
    cla
    sta (zIX),y
    ldx #<(d_objA15_param)          ; 3:A92F ld hl,objA15_param
    stx zL1
    ldx #>(d_objA15_param)
    stx zH1
    jmp z_obj_load_motion_template_x ; 3:A932 jp obj_load_motion_template

; z_objA_init_16_x = 원본 3:A9CB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_16_x:
    ldx #<(d_objA16_box)            ; 3:A9CB ld hl,objA16_box
    stx zL1
    ldx #>(d_objA16_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A9CE call obj_set_hitbox
    ldy #$10                        ; 3:A9D1 ld (ix+010h),02ch                  모양 2Ch
    lda #$2C
    sta (zIX),y
    lda #$90                        ; 3:A9D5 ld a,090h                          속력 90h + 랭크
    jmp z_aim_velocity_at_player_x  ; 3:A9D7 jp aim_velocity_at_player          플레이어를 향한 X, Y 속도

; z_objA_init_17_x = 원본 3:A9EC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_17_x:
    cla                             ; 3:A9EC xor a
    ldy #$14                        ; 3:A9ED ld (ix+014h),a                     +14h = 0: 보이지 않음
    sta (zIX),y
    ldy #$1A                        ; 3:A9F0 ld (ix+01ah),a                     +1Ah = 0: 아직 점멸을 시작하지 않음
    sta (zIX),y
    ldy #$1D                        ; 3:A9F3 ld (ix+01dh),a                     +1Dh = 0: 출현 점멸을 한 적 없음
    sta (zIX),y
    jsr z_objA_init_0C_x            ; 3:A9F6 call objA_init_0C                  상자, 그림, 대기 시간은 타입 0Ch와 공통
    ldy #$74                        ; 3:A9F9 ld (ix+074h),003h                  +74h = 3: 판정 없음
    lda #$03
    sta (zIX),y
    rts                             ; 3:A9FD ret

; z_objA_init_1A_x = 원본 3:AAE6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_1A_x:
    ldy #$1A                        ; 3:AAE6 ld (ix+01ah),002h                  +1Ah: 종류 구분 2 = 타입 1Ah
    lda #$02
    sta (zIX),y
    ldx #<(d_objA1A_param)          ; 3:AAEA ld hl,objA1A_param
    stx zL1
    ldx #>(d_objA1A_param)
    stx zH1
    jsr z_obj_a18_init_common_x     ; 3:AAED call obj_a18_init_common
    ldy #$05                        ; 3:AAF0 bit 7,(ix+005h)                    X의 bit7: 화면 오른쪽 절반인가
    lda (zIX),y
    and #$80
    bne r3_AAF4_2                   ; 3:AAF4 ret z                              왼쪽에서 나왔으면 오른쪽으로 그대로 진행
    rts
r3_AAF4_2:
    jmp z_neg_vx_x                  ; 3:AAF5 jp neg_vx                          오른쪽에서 나왔으면 왼쪽으로 진행

; z_fire_timer_reload_x = 원본 1:713D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_fire_timer_reload_x:
    lda g_rank                      ; 1:713D ld a,(g_rank)                      난이도 랭크
    asl a                           ; 1:7140 add a,a                            랭크 x 2
    sta zD1                         ; 1:7141 ld d,a                             간격에서 뺄 양을 보관
    jsr z_rnd_x                     ; 1:7142 call rnd                           A = 난수 (B, D는 보존됨)
    and #$0F                        ; 1:7145 and 00fh                           난수 0~15
    clc                             ; 1:7147 add a,b                            기본 간격을 더함
    adc zB1
    sec                             ; 1:7148 sub d                              랭크가 높을수록 짧아짐
    sbc zD1
    cmp #$06                        ; 1:7149 cp 006h                            6보다 짧은지 검사
    bcs z_L_714F_x                  ; 1:714B jr nc,L_714F                       6 이상이면 그대로 사용
    lda #$06                        ; 1:714D ld a,006h                          최소 간격 6

; z_L_714F_x = 원본 1:714F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_714F_x:
    ldy #$61                        ; 1:714F ld (ix+061h),a                     +61h = 사격 타이머
    sta (zIX),y
    rts                             ; 1:7152 ret

; ---- fire_timer_tick   원본 1:712E  (원본 파일 312Eh)
; 적의 사격 타이머를 1 줄이고, 0이 되면 타이머를 다시 정한 뒤 자기 위치에서 탄을 쏜다.
; 입력: IX = 객체 A, B = 다음 간격의 기본값(fire_timer_reload가 사용). 랭크 0이면 타이머도 줄지 않고 쏘지 않는다.
; 호출: 뱅크 2의 타입 01h, 07h, 09h 갱신, 뱅크 3의 타입 0Eh 갱신.
z_fire_timer_tick:
    lda g_rank                      ; 1:712E ld a,(g_rank)                      난이도 랭크
                                    ; 1:7131 and a
    bne r1_7132                     ; 1:7132 ret z                              랭크 0이면 쏘지 않음
    rts
r1_7132:
    ldy #$61                        ; 1:7133 dec (ix+061h)                      +61h = 사격 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r1_7136                     ; 1:7136 ret nz                             아직 시간이 남음
    rts
r1_7136:
    jsr z_fire_timer_reload         ; 1:7137 call fire_timer_reload             호출자가 준 B로 다음 간격을 정함
    jmp z_enemy_fire_at_obj         ; 1:713A jp enemy_fire_at_obj               탄 종류는 객체 타입으로 결정

; ---- appear_blink_tick   원본 1:7153  (원본 파일 3153h)
; 적이 나타날 때의 점멸을 처리한다. 2프레임마다 표시 여부를 바꾸고 +11h를 1 줄인다.
; 입력: IX = 객체 A. 출력: Z = 점멸이 끝남(표시 상태로 고정), NZ = 진행 중. 파괴: A, B
; 호출: 뱅크 2의 타입 02h와 03h 갱신. +14h가 0이면 obj_update_colors가 색을 0으로 만들어 보이지 않게 한다.
z_appear_blink_tick:
    lda g_play_frame_counter        ; 1:7153 ld a,(g_play_frame_counter)        점멸 위상으로 쓰는 프레임 카운터
    and #$02                        ; 1:7156 and 002h                           bit1: 2프레임마다 바뀜
    stz zB0                         ; 1:7158 ld b,000h                          0 = 보이지 않음
    beq z_L_715D                    ; 1:715A jr z,L_715D                        bit1이 0이면 숨김
    inc zB0                         ; 1:715C inc b                              1 = 보임
z_L_715D:
    ldy #$14                        ; 1:715D ld (ix+014h),b                     +14h = 표시 여부
    lda zB0
    sta (zIX),y
    ldy #$11                        ; 1:7160 dec (ix+011h)                      +11h = 점멸 남은 시간
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r1_7163                     ; 1:7163 ret nz                             NZ = 아직 점멸 중
    rts
r1_7163:
    php                             ; 1:7164 ld (ix+014h),001h                  끝나면 항상 보이게 함 (LD라서 Z는 유지됨)
    ldy #$14
    lda #$01
    sta (zIX),y
    plp
    rts                             ; 1:7168 ret

; ---- hit_sound   원본 1:71A2  (원본 파일 31A2h)
; 이번에 맞은 표시가 있으면 피격음(사운드 10h)을 요청한다.
; 입력: IX = 객체 A. 호출: 뱅크 2의 타입 04h와 05h 갱신, 뱅크 3의 타입 15h 갱신.
z_hit_sound:
    ldy #$13                        ; 1:71A2 ld a,(ix+013h)                     +13h = 이번에 받은 피격 플래그
    lda (zIX),y
    and #$0B                        ; 1:71A5 and 00bh                           피해를 주는 비트 0, 1, 3만 검사 (피해 1, 2, 3)
    php                             ; 1:71A7 ld a,010h                          사운드 10h (LD라서 플래그는 유지됨)
    lda #$10
    plp
    beq r1_71A9                     ; 1:71A9 jp nz,sound_request_filtered       맞았으면 재생 요청하고 복귀
    jmp sound_request_filtered
r1_71A9:
    rts                             ; 1:71AC ret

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

; ---- obj_a01_animate_shape   원본 2:9A9E  (원본 파일 5A9Eh)
; 타입 01h의 날갯짓. 4틱마다 모양을 1 → 2 → 3 → 4 차례로 바꾼다. 파괴: AF, HL
z_obj_a01_animate_shape:
    ldx #<(d_tbl_objA01_anim)       ; 2:9A9E ld hl,tbl_objA01_anim
    stx zL0
    ldx #>(d_tbl_objA01_anim)
    stx zH0
    ldy #$60                        ; 2:9AA1 inc (ix+060h)                      +60h: 애니메이션 카운터
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 2:9AA4 ld a,(ix+060h)
    ror a                           ; 2:9AA7 rra                                두 번 회전하고 하위 2비트만 남겨 카운터/4를 구함
    ror a                           ; 2:9AA8 rra
    and #$03                        ; 2:9AA9 and 003h                           표 색인 0~3
    jsr z_add_hl_a                  ; 2:9AAB call add_hl_a
    lda (zHL0)                      ; 2:9AAE ld a,(hl)
    ldy #$10                        ; 2:9AAF ld (ix+010h),a                     +10h: 모양 번호 (bit7 = 0이라 다시 적용됨)
    sta (zIX),y
    rts                             ; 2:9AB2 ret

; ---- abs_dy_snapshot   원본 2:9B5F  (원본 파일 5B5Fh)
; 기억한 목표와의 Y 거리. 입력: IX. 출력: A = |(+17h) - Y|. 파괴: F
z_abs_dy_snapshot:
    ldy #$17                        ; 2:9B5F ld a,(ix+017h)                     +17h: 목표 Y
    lda (zIX),y
    ldy #$03                        ; 2:9B62 sub (ix+003h)
    sec
    sbc (zIX),y
    bcc r2_9B65                     ; 2:9B65 ret nc                             음수가 아니면 그대로
    rts
r2_9B65:
    eor #$FF                        ; 2:9B66 neg                                절댓값
    inc a
    rts                             ; 2:9B68 ret

; ---- abs_dx_snapshot   원본 2:9B69  (원본 파일 5B69h)
; 기억한 목표와의 X 거리. 입력: IX. 출력: A = |(+18h) - X|. 파괴: F
z_abs_dx_snapshot:
    ldy #$18                        ; 2:9B69 ld a,(ix+018h)                     +18h: 목표 X
    lda (zIX),y
    ldy #$05                        ; 2:9B6C sub (ix+005h)
    sec
    sbc (zIX),y
    bcc r2_9B6F                     ; 2:9B6F ret nc                             음수가 아니면 그대로
    rts
r2_9B6F:
    eor #$FF                        ; 2:9B70 neg                                절댓값
    inc a
    rts                             ; 2:9B72 ret

; ---- walker07_wall_ahead   원본 2:9EC2  (원본 파일 5EC2h)
; 플레이어 쪽으로 8픽셀 앞이 막혔는지 본다. 입력: IX. 출력: carry = 막힌 지형. 파괴: A, DE, HL
z_walker07_wall_ahead:
    jsr z_cmp_player_x              ; 2:9EC2 call cmp_player_x                  carry = 플레이어가 왼쪽
    lda #$08                        ; 2:9EC5 ld a,008h                          오른쪽 8픽셀. ld는 carry를 바꾸지 않음
    bcc z_L_9ECB                    ; 2:9EC7 jr nc,L_9ECB
    eor #$FF                        ; 2:9EC9 neg                                왼쪽 8픽셀
    inc a
z_L_9ECB:
    ldy #$05                        ; 2:9ECB add a,(ix+005h)                    검사할 X
    clc
    adc (zIX),y
    sta zD0                         ; 2:9ECE ld d,a
    ldy #$03                        ; 2:9ECF ld e,(ix+003h)
    lda (zIX),y
    sta zE0
    jmp z_terrain_solid_at          ; 2:9ED2 jp terrain_solid_at                carry = 막힌 지형

; ---- walker07_gravity   원본 2:9ED5  (원본 파일 5ED5h)
; 타입 07h의 낙하 처리. 자기 위치가 막힌 지형이면 서서 배경과 함께 움직이고, 아니면 떨어진다.
; 입력: IX. 파괴: AF, DE, HL
z_walker07_gravity:
    ldy #$05                        ; 2:9ED5 ld d,(ix+005h)
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 2:9ED8 ld e,(ix+003h)
    lda (zIX),y
    sta zE0
    jsr z_terrain_solid_at          ; 2:9EDB call terrain_solid_at              carry = 막힌 지형 (땅 위)
    ldx #<$0180                     ; 2:9EDE ld de,00180h                       아래로 1.5픽셀. ld는 carry를 바꾸지 않음
    stx zE0
    ldx #>$0180
    stx zD0
    bcs j2_9EE1                     ; 2:9EE1 jr nc,L_9EE6
    clc
    bra z_L_9EE6
j2_9EE1:
    stz zE0                         ; 2:9EE3 ld de,00000h                       땅 위: 낙하 없음
    stz zD0
    sec
z_L_9EE6:
    jsr z_set_vy                    ; 2:9EE6 call set_vy                        set_vy는 플래그를 바꾸지 않음
    bcs r2_9EE9                     ; 2:9EE9 ret nc                             떨어지는 중이면 끝
    rts
r2_9EE9:
    jmp z_scroll_follow_y           ; 2:9EEA jp scroll_follow_y                 땅 위: 스크롤만큼 Y를 더함

; ---- walker07_reset_anim_counter   원본 2:9EED  (원본 파일 5EEDh)
; +60h(anim_two_frames의 카운터)를 다시 정한다. 이름과 달리 타이머가 아니다. 파괴: AF
; 모양이 0Eh이면 10h로 하여 다음 걸음을 다른 모양으로 시작하려는 코드로 보인다(추정).
; 실제로는 sprite_shape_apply가 +10h의 bit7을 세워 8Eh나 8Fh가 되어 있으므로 비교가 맞지 않아 늘 0이 된다.
z_walker07_reset_anim_counter:
    ldy #$10                        ; 2:9EED ld a,(ix+010h)                     +10h: 모양 번호. bit7 = 적용 끝
    lda (zIX),y
    cmp #$0E                        ; 2:9EF0 cp 00eh                            bit7을 지우지 않고 비교함
    php                             ; 2:9EF2 ld a,010h                          다음 걸음을 모양 0Fh부터. ld는 Z를 바꾸지 않음
    lda #$10
    plp
    beq z_L_9EF7                    ; 2:9EF4 jr z,L_9EF7
    cla                             ; 2:9EF6 xor a                              다음 걸음을 모양 0Eh부터
z_L_9EF7:
    ldy #$60                        ; 2:9EF7 ld (ix+060h),a                     +60h: 애니메이션 카운터
    sta (zIX),y
    rts                             ; 2:9EFA ret

; ---- snake_fire_timer_tick   원본 3:A101  (원본 파일 6101h)
; 뱀의 사격 타이머. +11h를 줄여 0이 되면 40h로 되돌리고 플레이어를 향해 쏜다.
; 입력: IX = 객체. 호출: objA_upd_0A, objA_upd_0B. 랭크와 상관없이 간격이 같다.
z_snake_fire_timer_tick:
    ldy #$11                        ; 3:A101 dec (ix+011h)                      +11h = 사격 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A104                     ; 3:A104 ret nz
    rts
r3_A104:
    lda #$40                        ; 3:A105 ld (ix+011h),040h                  64틱 간격
    sta (zIX),y
    jmp z_enemy_fire_at_obj         ; 3:A109 jp enemy_fire_at_obj               플레이어가 가로세로 모두 30h 안이면 보통 쏘지 않음

; ---- jumper_probe_landing   원본 3:A1D9  (원본 파일 61D9h)
; 도약의 착지점을 검사한다. 지형 속성이 00h(땅)나 20h(얕은 곳)면 뛸 수 있다.
; 입력: IX = 객체, L = Y 변위, H = X 변위(부호 있는 바이트). 출력: carry = 1이면 착지 불가. 파괴: A, DE, HL.
z_jumper_probe_landing:
    ldy #$03                        ; 3:A1D9 ld a,(ix+003h)
    lda (zIX),y
    clc                             ; 3:A1DC add a,l
    adc zL0
    sta zE0                         ; 3:A1DD ld e,a                             E = 조사할 Y
    ldy #$05                        ; 3:A1DE ld a,(ix+005h)
    lda (zIX),y
    clc                             ; 3:A1E1 add a,h
    adc zH0
    sta zD0                         ; 3:A1E2 ld d,a                             D = 조사할 X
    jsr z_terrain_attr_at           ; 3:A1E3 call terrain_attr_at               A = 그 자리 타일의 지형 속성
    cmp #$00                        ; 3:A1E6 cp 000h
    bne r3_A1E8                     ; 3:A1E8 ret z                              땅: carry = 0으로 돌아감
    bcs n3_A1E8a
    sec
    bra n3_A1E8b
n3_A1E8a: clc
n3_A1E8b:
    rts
r3_A1E8:
    cmp #$20                        ; 3:A1E9 cp 020h                            20h = 얕은 곳
    bne r3_A1EB                     ; 3:A1EB ret z
    bcs n3_A1EBa
    sec
    bra n3_A1EBb
n3_A1EBa: clc
n3_A1EBb:
    rts
r3_A1EB:
                                    ; 3:A1EC scf                                그 밖은 착지 불가
    sec                             ; 3:A1ED ret
    rts

; ---- orbit_position   원본 3:A40A  (원본 파일 640Ah)
; 각도를 4 늘리고 중심에서 최대 63픽셀 떨어진 원 위의 좌표를 구해 넣는다. 한 바퀴는 256(64틱)이다.
; 왼쪽 절반에서 나온 적은 시계 방향, 오른쪽 절반에서 나온 적은 시계 반대 방향으로 돈다.
; 입력: IX = 객체. 파괴: A, C, HL. 호출: objA_upd_0E.
z_orbit_position:
    lda #$04                        ; 3:A40A ld a,004h                          틱마다 각도 +4
    ldy #$18                        ; 3:A40C add a,(ix+018h)
    clc
    adc (zIX),y
    sta (zIX),y                     ; 3:A40F ld (ix+018h),a                     +18h = 각도
    jsr z_sine_quarter_lookup       ; 3:A412 call sine_quarter_lookup           sin(각도) / 4
    ldy #$1A                        ; 3:A415 add a,(ix+01ah)                    중심 Y를 더함
    clc
    adc (zIX),y
    ldy #$03                        ; 3:A418 ld (ix+003h),a
    sta (zIX),y
    ldy #$17                        ; 3:A41B bit 0,(ix+017h)                    도는 방향
    lda (zIX),y
    and #$01
    php                             ; 3:A41F ld a,040h                          왼쪽 절반: 90도 앞선 각도
    lda #$40
    plp
    beq z_L_A425                    ; 3:A421 jr z,L_A425
    lda #$C0                        ; 3:A423 ld a,0c0h                          오른쪽 절반: 90도 늦은 각도
z_L_A425:
    ldy #$18                        ; 3:A425 add a,(ix+018h)                    X에 쓸 각도
    clc
    adc (zIX),y
    jsr z_sine_quarter_lookup       ; 3:A428 call sine_quarter_lookup
    ldy #$1B                        ; 3:A42B add a,(ix+01bh)                    중심 X를 더함
    clc
    adc (zIX),y
    ldy #$05                        ; 3:A42E ld (ix+005h),a
    sta (zIX),y
    rts                             ; 3:A431 ret

; ---- sine_quarter_lookup   원본 3:A432  (원본 파일 6432h)
; 각도의 사인값을 1/4로 줄여 돌려준다.
; 입력: A = 각도(256 = 한 바퀴). 출력: A = 부호 있는 값(-63~63). 파괴: C, F, HL.
z_sine_quarter_lookup:
    sta zC0                         ; 3:A432 ld c,a                             부호 판정용으로 보관
    bit #$40                        ; 3:A433 bit 6,a                            bit6 = 90~180도, 270~360도 구간
    beq z_L_A438                    ; 3:A435 jr z,L_A438
    eor #$FF                        ; 3:A437 cpl                                이 구간은 표를 거꾸로 읽음
z_L_A438:
    and #$3F                        ; 3:A438 and 03fh                           사분면 안의 위치 0~3Fh
    ldx #<(d_tbl_sine)              ; 3:A43A ld hl,tbl_sine                     0~90도의 사인 표 (0~FFh)
    stx zL0
    ldx #>(d_tbl_sine)
    stx zH0
    jsr z_add_hl_a                  ; 3:A43D call add_hl_a
    lda (zHL0)                      ; 3:A440 ld a,(hl)
    lsr a                           ; 3:A441 srl a                              두 번 밀어 1/4로
    lsr a                           ; 3:A443 srl a
    tst #$80,zC0                    ; 3:A445 bit 7,c                            bit7 = 180도 이상
    bne r3_A447                     ; 3:A447 ret z                              180도 미만이면 양수 그대로
    rts
r3_A447:
    eor #$FF                        ; 3:A448 neg
    inc a
    rts                             ; 3:A44A ret

; ---- obj_a0f_reload_fire_timer   원본 3:A469  (원본 파일 6469h)
; 타입 0Fh의 사격 타이머를 다시 채운다: +1Fh = 17h - 랭크/2. 입력: IX = 객체. 파괴: A, F.
z_obj_a0f_reload_fire_timer:
    lda g_rank                      ; 3:A469 ld a,(g_rank)
    lsr a                           ; 3:A46C srl a                              랭크의 절반
    sec                             ; 3:A46E sub 017h                           절반 - 17h
    sbc #$17
    eor #$FF                        ; 3:A470 neg                                부호를 뒤집어 17h - 절반
    inc a
    ldy #$1F                        ; 3:A472 ld (ix+01fh),a                     랭크가 높을수록 자주 쏨
    sta (zIX),y
    rts                             ; 3:A475 ret

; z_obj_a0f_reload_fire_timer_x = 원본 3:A469 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_a0f_reload_fire_timer_x:
    lda g_rank                      ; 3:A469 ld a,(g_rank)
    lsr a                           ; 3:A46C srl a                              랭크의 절반
    sec                             ; 3:A46E sub 017h                           절반 - 17h
    sbc #$17
    eor #$FF                        ; 3:A470 neg                                부호를 뒤집어 17h - 절반
    inc a
    ldy #$1F                        ; 3:A472 ld (ix+01fh),a                     랭크가 높을수록 자주 쏨
    sta (zIX),y
    rts                             ; 3:A475 ret

; ---- obj_a0f_update_hitbox_kind   원본 3:A4B0  (원본 파일 64B0h)
; 긴 도약으로 높이 떠 있는 동안(상태 2~5, 단계 04h~1Bh)은 플레이어와 부딪히지 않고 탄에만 맞게 한다.
; 그 밖에는 +74h를 0으로 되돌려 둘 다 판정한다. 입력: IX = 객체. 파괴: A, F. 호출: objA_upd_0F.
z_obj_a0f_update_hitbox_kind:
    ldy #$01                        ; 3:A4B0 ld a,(ix+001h)
    lda (zIX),y
    sec                             ; 3:A4B3 sub 002h                           상태 2~5를 0~3으로
    sbc #$02
    cmp #$04                        ; 3:A4B5 cp 004h
    bcs z_L_A4C7                    ; 3:A4B7 jr nc,L_A4C7                       긴 도약이 아님
    ldy #$17                        ; 3:A4B9 ld a,(ix+017h)                     +17h = 도약 단계
    lda (zIX),y
    sec                             ; 3:A4BC sub 004h                           단계 4~1Bh를 0~17h로
    sbc #$04
    cmp #$18                        ; 3:A4BE cp 018h
    bcs z_L_A4C7                    ; 3:A4C0 jr nc,L_A4C7                       뛰기 직후이거나 착지 직전
    ldy #$74                        ; 3:A4C2 set 0,(ix+074h)                    +74h = 1: 탄만 판정
    lda (zIX),y
    ora #$01
    sta (zIX),y
    rts                             ; 3:A4C6 ret
z_L_A4C7:
    cla                             ; 3:A4C7 xor a
    ldy #$74                        ; 3:A4C8 ld (ix+074h),a                     +74h = 0: 탄과 플레이어 모두 판정
    sta (zIX),y
    rts                             ; 3:A4CB ret

; ---- obj_a0f_set_shape_by_state   원본 3:A4CC  (원본 파일 64CCh)
; 타입 0Fh의 모양을 정한다: 상태 0·1이면 1Ch, 도약 중(2 이상)이면 1Dh. 파괴: A, C, F.
z_obj_a0f_set_shape_by_state:
    ldx #$1C                        ; 3:A4CC ld c,01ch                          멈춰 있을 때의 모양
    stx zC0
    ldy #$01                        ; 3:A4CE ld a,(ix+001h)
    lda (zIX),y
    cmp #$02                        ; 3:A4D1 cp 002h
    bcc z_L_A4D7                    ; 3:A4D3 jr c,L_A4D7                        상태 0, 1
    ldx #$1D                        ; 3:A4D5 ld c,01dh                          도약 중의 모양
    stx zC0
z_L_A4D7:
    ldy #$10                        ; 3:A4D7 ld (ix+010h),c                     +10h = 모양
    lda zC0
    sta (zIX),y
    rts                             ; 3:A4DA ret

; ---- obj_a0f_fire_tick   원본 3:A4DB  (원본 파일 64DBh)
; 타입 0Fh의 사격 타이머. +1Fh를 줄여 0이 되면 쏘고 다시 채운다. 입력: IX = 객체.
; 버그: 상태를 읽은 뒤 플래그를 만드는 명령이 없어 A4DEh의 ret z는 앞에서 온 플래그를 본다.
; 이곳까지 오는 길(jump_inline_table의 덧셈)에서는 늘 zero = 0이라 상태 0에서도 타이머가 줄고 쏜다.
z_obj_a0f_fire_tick:
                                    ; 3:A4DB ld a,(ix+001h)                     +01h = 상태. ld는 플래그를 바꾸지 않음
    bne r3_A4DE                     ; 3:A4DE ret z                              상태 0이면 쉬려던 것(추정). 실제로는 돌아가지 않음
    rts
r3_A4DE:
    ldy #$1F                        ; 3:A4DF dec (ix+01fh)                      +1Fh = 사격 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A4E2                     ; 3:A4E2 ret nz
    rts
r3_A4E2:
    ldx zIX+1                       ; 3:A4E3 push ix
    phx
    ldx zIX
    phx
    jsr z_enemy_fire_at_obj_not_near ; 3:A4E5 call enemy_fire_at_obj_not_near    가까우면 쏘지 않는 조건으로 발사
    plx                             ; 3:A4E8 pop ix
    stx zIX
    plx
    stx zIX+1
    bra z_obj_a0f_reload_fire_timer ; 3:A4EA jp obj_a0f_reload_fire_timer       타이머를 다시 채움

; ---- hopper_try_horizontal   원본 3:A52A  (원본 파일 652Ah)
; 좌우 도약을 시도한다. 되면 긴 도약(상태 4·5)이나 짧은 도약(8·9)으로 바꾼다. 출력: carry = 1이면 실패.
; 버그: 플레이어 X를 객체의 X(+05h)가 아니라 Y(+03h)와 비교한다. 그래서 플레이어 반대쪽으로 뛸 수 있다.
z_hopper_try_horizontal:
    lda g_player_x                  ; 3:A52A ld a,(g_player_x)
    ldy #$03                        ; 3:A52D cp (ix+003h)                       +03h는 객체의 Y다. X라면 +05h여야 함
    cmp (zIX),y
    bcc z_L_A53C                    ; 3:A530 jr c,L_A53C                        플레이어 X < 객체 Y면 왼쪽
    lda #$03                        ; 3:A532 ld a,003h                          방향 3 = 오른쪽
    jsr z_hopper_try_dir            ; 3:A534 call hopper_try_dir
    bcc r3_A537                     ; 3:A537 ret c                              뛸 곳이 없음
    sec
    rts
r3_A537:
    ldx #$05                        ; 3:A538 ld c,005h                          상태 5의 기준값 (짧으면 +4)
    stx zC0
    jmp z_L_A55F                    ; 3:A53A jr L_A55F
z_L_A53C:
    lda #$02                        ; 3:A53C ld a,002h                          방향 2 = 왼쪽
    jsr z_hopper_try_dir            ; 3:A53E call hopper_try_dir
    bcc r3_A541                     ; 3:A541 ret c                              뛸 곳이 없음
    sec
    rts
r3_A541:
    ldx #$04                        ; 3:A542 ld c,004h                          상태 4의 기준값 (짧으면 +4)
    stx zC0
    jmp z_L_A55F                    ; 3:A544 jr L_A55F

; ---- hopper_try_vertical_toward_player   원본 3:A546  (원본 파일 6546h)
; 플레이어 쪽 위아래 도약을 시도한다. 되면 상태 2·3(길게)이나 6·7(짧게)로 바꾼다. 출력: carry = 1이면 실패.
z_hopper_try_vertical_toward_player:
    lda g_player_y                  ; 3:A546 ld a,(g_player_y)
    ldy #$03                        ; 3:A549 cp (ix+003h)                       플레이어 Y와 객체 Y 비교
    cmp (zIX),y
    bcc z_L_A558                    ; 3:A54C jr c,L_A558                        carry = 플레이어가 위
    lda #$01                        ; 3:A54E ld a,001h                          방향 1 = 아래
    jsr z_hopper_try_dir            ; 3:A550 call hopper_try_dir
    bcc r3_A553                     ; 3:A553 ret c                              뛸 곳이 없음
    sec
    rts
r3_A553:
    ldx #$03                        ; 3:A554 ld c,003h                          상태 3의 기준값
    stx zC0
    jmp z_L_A55F                    ; 3:A556 jr L_A55F
z_L_A558:
    cla                             ; 3:A558 xor a                              방향 0 = 위
    jsr z_hopper_try_dir            ; 3:A559 call hopper_try_dir
    bcc r3_A55C                     ; 3:A55C ret c                              뛸 곳이 없음
    sec
    rts
r3_A55C:
    ldx #$02                        ; 3:A55D ld c,002h                          상태 2의 기준값
    stx zC0
    jmp z_L_A55F

; ---- hopper_try_dir   원본 3:A59D  (원본 파일 659Dh)
; 한 방향의 착지점을 60h픽셀 앞(긴 도약), 10h픽셀 앞(짧은 도약) 순서로 조사한다.
; 입력: A = 방향(0~3), IX = 객체. 출력: carry = 0이면 A = 0(길게)이나 4(짧게), carry = 1이면 실패.
z_hopper_try_dir:
    sta g_scratch                   ; 3:A59D ld (g_scratch),a                   두 번째 조사를 위해 방향 보관
    ldx #$60                        ; 3:A5A0 ld c,060h                          긴 도약의 거리
    stx zC0
    jsr z_hopper_probe_spot_attr28  ; 3:A5A2 call hopper_probe_spot_attr28
    cla                             ; 3:A5A5 ld a,000h                          0 = 긴 도약 (ld는 carry를 바꾸지 않음)
    bcs r3_A5A7                     ; 3:A5A7 ret nc                             긴 도약 가능
    clc
    rts
r3_A5A7:
    lda g_scratch                   ; 3:A5A8 ld a,(g_scratch)
    ldx #$10                        ; 3:A5AB ld c,010h                          짧은 도약의 거리
    stx zC0
    jsr z_hopper_probe_spot_attr28  ; 3:A5AD call hopper_probe_spot_attr28
    lda #$04                        ; 3:A5B0 ld a,004h                          4 = 짧은 도약. carry는 조사 결과 그대로
    rts                             ; 3:A5B2 ret

; ---- hopper_probe_spot_attr28   원본 3:A5B3  (원본 파일 65B3h)
; 조사점의 지형 속성이 28h(깊은 곳)인지 본다. 입력: A = 방향, C = 거리. 출력: carry = 0이면 28h, 1이면 아님.
z_hopper_probe_spot_attr28:
    jsr z_hopper_calc_probe_point   ; 3:A5B3 call hopper_calc_probe_point       DE = 조사할 좌표
    bcc r3_A5B6                     ; 3:A5B6 ret c                              화면을 벗어나면 실패
    sec
    rts
r3_A5B6:
    jsr z_terrain_attr_at           ; 3:A5B7 call terrain_attr_at               A = 지형 속성
    cmp #$28                        ; 3:A5BA cp 028h
    bne r3_A5BC                     ; 3:A5BC ret z                              깊은 곳: carry = 0
    bcs n3_A5BCa
    sec
    bra n3_A5BCb
n3_A5BCa: clc
n3_A5BCb:
    rts
r3_A5BC:
                                    ; 3:A5BD scf                                그 밖은 실패
    sec                             ; 3:A5BE ret
    rts

; ---- hopper_calc_probe_point   원본 3:A5BF  (원본 파일 65BFh)
; 객체에서 A 방향으로 C픽셀 떨어진 좌표를 구한다.
; 입력: IX = 객체, A = 방향(0 위, 1 아래, 2 왼쪽, 3 오른쪽), C = 거리.
; 출력: D = X, E = Y, carry = 1이면 화면 밖(아래쪽만 D0h, 나머지는 바이트 범위 기준). 파괴: A, F.
z_hopper_calc_probe_point:
    ldy #$03                        ; 3:A5BF ld e,(ix+003h)                     E = 객체 Y
    sax
    lda (zIX),y
    sta zE0
    sax
    ldy #$05                        ; 3:A5C2 ld d,(ix+005h)                     D = 객체 X
    sax
    lda (zIX),y
    sta zD0
    sax
    dec a                           ; 3:A5C5 dec a
    beq z_L_A5D2                    ; 3:A5C6 jr z,L_A5D2                        방향 1: 아래
    dec a                           ; 3:A5C8 dec a
    beq z_L_A5D9                    ; 3:A5C9 jr z,L_A5D9                        방향 2: 왼쪽
    dec a                           ; 3:A5CB dec a
    beq z_L_A5DD                    ; 3:A5CC jr z,L_A5DD                        방향 3: 오른쪽
    lda zE0                         ; 3:A5CE ld a,e                             방향 0: 위
    sec                             ; 3:A5CF sub c                              0보다 작아지면 carry
    sbc zC0
    sta zE0                         ; 3:A5D0 ld e,a
    bcs n3_A5D1a                    ; 3:A5D1 ret
    sec
    bra n3_A5D1b
n3_A5D1a: clc
n3_A5D1b:
    rts
z_L_A5D2:
    lda zE0                         ; 3:A5D2 ld a,e
    clc                             ; 3:A5D3 add a,c                            아래쪽 좌표
    adc zC0
    sta zE0                         ; 3:A5D4 ld e,a
    cmp #$D0                        ; 3:A5D5 cp 0d0h                            D0h 이상이면 화면 밖
                                    ; 3:A5D7 ccf                                D0h 이상일 때 carry = 1이 되게 뒤집음
    rts                             ; 3:A5D8 ret
z_L_A5D9:
    lda zD0                         ; 3:A5D9 ld a,d
    sec                             ; 3:A5DA sub c                              0보다 작아지면 carry
    sbc zC0
    sta zD0                         ; 3:A5DB ld d,a
    bcs n3_A5DCa                    ; 3:A5DC ret
    sec
    bra n3_A5DCb
n3_A5DCa: clc
n3_A5DCb:
    rts
z_L_A5DD:
    lda zD0                         ; 3:A5DD ld a,d
    clc                             ; 3:A5DE add a,c                            FFh를 넘으면 carry
    adc zC0
    sta zD0                         ; 3:A5DF ld d,a
    rts                             ; 3:A5E0 ret

; ---- turret10_set_step_shape   원본 3:A696  (원본 파일 6696h)
; 솟는 단계(+17h)에 맞는 모양을 넣고 타이머를 4틱으로 한다. 입력: IX = 객체. 파괴: A, F, HL. 호출: objA_upd_10.
z_turret10_set_step_shape:
    ldx #<(d_tbl_objA10_shape_step) ; 3:A696 ld hl,tbl_objA10_shape_step
    stx zL0
    ldx #>(d_tbl_objA10_shape_step)
    stx zH0
    ldy #$17                        ; 3:A699 ld a,(ix+017h)                     +17h = 단계 0~3
    lda (zIX),y
    jsr z_add_hl_a                  ; 3:A69C call add_hl_a
    lda (zHL0)                      ; 3:A69F ld a,(hl)
    ldy #$10                        ; 3:A6A0 ld (ix+010h),a                     +10h = 모양
    sta (zIX),y
    ldy #$11                        ; 3:A6A3 ld (ix+011h),004h                  한 단계 4틱
    lda #$04
    sta (zIX),y
    rts                             ; 3:A6A7 ret

; ---- wander_advance_choice_counter   원본 3:A72A  (원본 파일 672Ah)
; 방향 고르기 횟수(+7Bh)를 0~3에서 돌린다. 출력: A = 새 값, 0이면 zero. 파괴: F.
z_wander_advance_choice_counter:
    ldy #$7B                        ; 3:A72A ld a,(ix+07bh)
    lda (zIX),y
    inc a                           ; 3:A72D inc a                              다음 횟수
    and #$03                        ; 3:A72E and 003h                           네 번에 한 번 0이 됨
    sta (zIX),y                     ; 3:A730 ld (ix+07bh),a
    rts                             ; 3:A733 ret

; ---- obj_a11_fire_tick   원본 3:A734  (원본 파일 6734h)
; 타입 11h의 사격 타이머. +61h가 0이 되면 다시 채우고 플레이어를 향해 쏜다. 입력: IX = 객체.
; 공용 fire_timer_tick과 달리 랭크 0에서도 쏜다.
z_obj_a11_fire_tick:
    ldy #$61                        ; 3:A734 dec (ix+061h)                      +61h = 사격 타이머
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r3_A737                     ; 3:A737 ret nz
    rts
r3_A737:
    ldx #$30                        ; 3:A738 ld b,030h                          간격의 기본값 30h
    stx zB0
    jsr z_fire_timer_reload         ; 3:A73A call fire_timer_reload             난수를 더하고 랭크 x 2를 뺌
    jmp z_enemy_fire_at_obj         ; 3:A73D jp enemy_fire_at_obj

; ---- wander_choose_dir   원본 3:A74B  (원본 파일 674Bh)
; 이동 방향을 고른다. 네 번에 한 번은 플레이어 쪽(가로 먼저), 나머지 세 번은 난수다. 입력: IX = 객체.
z_wander_choose_dir:
    jsr z_wander_advance_choice_counter ; 3:A74B call wander_advance_choice_counter 횟수를 늘림
    ldy #$7B                        ; 3:A74E ld a,(ix+07bh)                     0이면 플레이어를 쫓을 차례
    lda (zIX),y
                                    ; 3:A751 or a
    bne z_L_A782                    ; 3:A752 jr nz,L_A782                       1~3: 난수로 고르기
    jsr z_wander_turn_toward_player_x ; 3:A754 call wander_turn_toward_player_x   가로 방향으로 쫓기
    beq r3_A757                     ; 3:A757 ret nz                             X가 달라 방향이 정해짐
    rts
r3_A757:
    jsr z_wander_turn_toward_player_y ; 3:A758 call wander_turn_toward_player_y   X가 같으면 세로로 쫓기
    beq r3_A75B                     ; 3:A75B ret nz
    rts
r3_A75B:
    jmp z_wander_turn_toward_player_x ; 3:A75C jr wander_turn_toward_player_x     둘 다 같음: 속도를 바꾸지 않고 돌아감

; 난수로 여덟 가지 중 하나를 고른다: 오른쪽 2, 왼쪽 2, 아래 1, 위 1, 플레이어 쪽 세로 1, 플레이어 쪽 가로 1.
z_L_A782:
    jsr z_rnd                       ; 3:A782 call rnd
    and #$07                        ; 3:A785 and 007h                           난수 0~7
    asl a                           ; 3:A787 call jump_inline_table             바로 뒤 표에서 난수 0~7의 루틴으로 점프
    tax
    jmp (t_3_A787,x)

; ---- wander_step_check_wall   원본 3:A7CB  (원본 파일 67CBh)
; 다음 틱의 위치에서 벽에 닿는지 본다. 오른쪽 아래(+8, +8)와 왼쪽 위(-8, -8) 두 점을 조사한다.
; 입력: IX = 객체. 출력: carry = 1이면 벽(속도 적용도 끔), 0이면 이동 가능(속도 적용 켬). 파괴: A, B, DE, HL.
z_wander_step_check_wall:
    ldy #$06                        ; 3:A7CB ld (ix+006h),001h                  +06h = 1: 속도 적용을 켬
    lda #$01
    sta (zIX),y
    ldx #$08                        ; 3:A7CF ld b,008h                          첫 점은 중심에서 +8
    stx zB0
    ldy #$08                        ; 3:A7D1 ld a,(ix+008h)                     Y 속도의 정수부
    lda (zIX),y
    clc                             ; 3:A7D4 add a,b
    adc zB0
    sta zL0                         ; 3:A7D5 ld l,a                             L = Y 변위
    ldy #$0A                        ; 3:A7D6 ld a,(ix+00ah)                     X 속도의 정수부
    lda (zIX),y
    clc                             ; 3:A7D9 add a,b
    adc zB0
    sta zH0                         ; 3:A7DA ld h,a                             H = X 변위
    ldy #$03                        ; 3:A7DB ld e,(ix+003h)                     E = 객체 Y
    lda (zIX),y
    sta zE0
    ldy #$05                        ; 3:A7DE ld d,(ix+005h)                     D = 객체 X
    lda (zIX),y
    sta zD0
    clc                             ; 3:A7E1 add hl,de                          X와 Y를 한꺼번에 더함
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zD0                         ; 3:A7E2 push de
    phx
    ldx zE0
    phx
    ldx zL0                         ; 3:A7E3 ex de,hl                           D = X, E = Y로 맞춤
    stx zE0
    ldx zH0
    stx zD0
    jsr z_terrain_solid_at          ; 3:A7E4 call terrain_solid_at              carry = 막힌 타일(속성 bit0)
    plx                             ; 3:A7E7 pop de
    stx zE0
    plx
    stx zD0
    bcs z_L_A7FC                    ; 3:A7E8 jr c,L_A7FC                        막힘
    ldx #$F8                        ; 3:A7EA ld b,0f8h                          둘째 점은 중심에서 -8
    stx zB0
    ldy #$08                        ; 3:A7EC ld a,(ix+008h)
    lda (zIX),y
    clc                             ; 3:A7EF add a,b
    adc zB0
    sta zL0                         ; 3:A7F0 ld l,a                             L = Y 변위
    ldy #$0A                        ; 3:A7F1 ld a,(ix+00ah)
    lda (zIX),y
    clc                             ; 3:A7F4 add a,b
    adc zB0
    sta zH0                         ; 3:A7F5 ld h,a                             H = X 변위
    clc                             ; 3:A7F6 add hl,de                          Y 합의 자리올림이 X에 1 더해질 수 있음
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx zL0                         ; 3:A7F7 ex de,hl
    stx zE0
    ldx zH0
    stx zD0
    jsr z_terrain_solid_at          ; 3:A7F8 call terrain_solid_at
    bcs r3_A7FB                     ; 3:A7FB ret nc                             두 점 모두 비었으면 이동
    clc
    rts
r3_A7FB:
z_L_A7FC:
    cla                             ; 3:A7FC xor a
    ldy #$06                        ; 3:A7FD ld (ix+006h),a                     멈춤: 속도 적용을 끔
    sta (zIX),y
                                    ; 3:A800 scf                                carry = 1: 벽
    sec                             ; 3:A801 ret
    rts

; ---- obj_a14_reached_side_edge   원본 3:A86B  (원본 파일 686Bh)
; 진행 방향의 화면 가장자리에 닿았는지 본다. 입력: IX = 객체.
; 출력: carry = 1이면 닿음(왼쪽으로 가며 X < 20h, 오른쪽으로 가며 X >= E0h). 파괴: A.
z_obj_a14_reached_side_edge:
    ldy #$05                        ; 3:A86B ld a,(ix+005h)
    lda (zIX),y
    ldy #$0A                        ; 3:A86E bit 7,(ix+00ah)                    X 속도의 부호
    sax
    lda (zIX),y
    bit #$80
    sax
    beq z_L_A877                    ; 3:A872 jr z,L_A877                        오른쪽으로 가는 중
    cmp #$20                        ; 3:A874 cp 020h                            왼쪽: 20h 미만이면 carry
    bcs n3_A876a                    ; 3:A876 ret
    sec
    bra n3_A876b
n3_A876a: clc
n3_A876b:
    rts
z_L_A877:
    cmp #$E0                        ; 3:A877 cp 0e0h                            오른쪽 경계 E0h
                                    ; 3:A879 ccf                                E0h 이상일 때 carry가 되게 뒤집음
    rts                             ; 3:A87A ret

; ---- obj_a_reload_fire_delay_30   원본 3:A88B  (원본 파일 688Bh)
; 사격 지연을 기본값 30h로 정한다. 아래로 이어진다.
z_obj_a_reload_fire_delay_30:
    ldx #$30                        ; 3:A88B ld c,030h                          기본값 30h
    stx zC0

; ---- obj_a_set_random_fire_delay   원본 3:A88D  (원본 파일 688Dh)
; 사격 지연을 정한다: +17h = C + 난수(0~7) - 랭크 x 2, 최소 6.
; 입력: IX = 객체, C = 기본값. 파괴: A, C, F.
z_obj_a_set_random_fire_delay:
    jsr r_reg                       ; 3:A88D ld a,r                             R 레지스터를 난수로
    and #$07                        ; 3:A88F and 007h                           난수 0~7
    clc                             ; 3:A891 add a,c
    adc zC0
    sta zC0                         ; 3:A892 ld c,a                             C = 기본값 + 난수
    lda g_rank                      ; 3:A893 ld a,(g_rank)
    asl a                           ; 3:A896 add a,a                            랭크 x 2
    sec                             ; 3:A897 sub c
    sbc zC0
    eor #$FF                        ; 3:A898 neg                                부호를 뒤집어 C - 랭크 x 2
    inc a
    sta zC0                         ; 3:A89A ld c,a
    cmp #$06                        ; 3:A89B cp 006h                            부호 있는 비교: 6보다 작은가
    bpl z_L_A8A2                    ; 3:A89D jp p,L_A8A2                        6 이상이면 그대로
    ldx #$06                        ; 3:A8A0 ld c,006h                          최소 6틱
    stx zC0
z_L_A8A2:
    ldy #$17                        ; 3:A8A2 ld (ix+017h),c
    lda zC0
    sta (zIX),y
    rts                             ; 3:A8A5 ret

; z_obj_a_set_random_fire_delay_x = 원본 3:A88D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_a_set_random_fire_delay_x:
    jsr r_reg                       ; 3:A88D ld a,r                             R 레지스터를 난수로
    and #$07                        ; 3:A88F and 007h                           난수 0~7
    clc                             ; 3:A891 add a,c
    adc zC1
    sta zC1                         ; 3:A892 ld c,a                             C = 기본값 + 난수
    lda g_rank                      ; 3:A893 ld a,(g_rank)
    asl a                           ; 3:A896 add a,a                            랭크 x 2
    sec                             ; 3:A897 sub c
    sbc zC1
    eor #$FF                        ; 3:A898 neg                                부호를 뒤집어 C - 랭크 x 2
    inc a
    sta zC1                         ; 3:A89A ld c,a
    cmp #$06                        ; 3:A89B cp 006h                            부호 있는 비교: 6보다 작은가
    bpl z_L_A8A2_x                  ; 3:A89D jp p,L_A8A2                        6 이상이면 그대로
    ldx #$06                        ; 3:A8A0 ld c,006h                          최소 6틱
    stx zC1

; z_L_A8A2_x = 원본 3:A8A2 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_A8A2_x:
    ldy #$17                        ; 3:A8A2 ld (ix+017h),c
    lda zC1
    sta (zIX),y
    rts                             ; 3:A8A5 ret

; ---- objA_load_tpl_and_column   원본 3:A8A6  (원본 파일 68A6h)
; 이동 템플릿을 넣고 이어서 사격 지연, 상자, 시작 X까지 정한다. 입력: IX = 객체, HL = 템플릿. 호출: objA_init_14.
z_objA_load_tpl_and_column:
    jsr z_obj_load_motion_template  ; 3:A8A6 call obj_load_motion_template      11바이트를 IX+07h~11h에 복사

; ---- obj_a12_init_common   원본 3:A8A9  (원본 파일 68A9h)
; 타입 12h와 14h의 공통 초기화: 사격 지연과 판정 상자를 넣는다. 아래 objA_set_column_x로 이어진다.
z_obj_a12_init_common:
    ldx #$10                        ; 3:A8A9 ld c,010h                          첫 사격은 기본값 10h로 빠르게
    stx zC0
    jsr z_obj_a_set_random_fire_delay ; 3:A8AB call obj_a_set_random_fire_delay
    ldx #<(d_objA12_box)            ; 3:A8AE ld hl,objA12_box                   두 타입이 같은 상자를 씀
    stx zL0
    ldx #>(d_objA12_box)
    stx zH0
    jsr z_obj_set_hitbox            ; 3:A8B1 call obj_set_hitbox

; ---- objA_set_column_x   원본 3:A8B4  (원본 파일 68B4h)
; 시작 X를 네 자리에서 돌아가며 정한다. 나올 때마다 다음 자리로 넘어가고 여러 타입이 순환 색인을 함께 쓴다.
; 입력: IX = 객체. 파괴: A, BC, F, HL. 호출: A8A9h에서 이어짐, 뱅크 2 objA_init_06과 objA_init_09.
z_objA_set_column_x:
    ldx #<g_objA12_x_idx            ; 3:A8B4 ld hl,g_objA12_x_idx
    stx zL0
    ldx #>g_objA12_x_idx
    stx zH0
    lda (zHL0)                      ; 3:A8B7 inc (hl)                           먼저 늘리고 읽으므로 첫 값은 색인 1(50h)
    inc a
    sta (zHL0)
    lda (zHL0)                      ; 3:A8B8 ld a,(hl)
    and #$03                        ; 3:A8B9 and 003h                           네 자리 순환
    ldx #<(d_tbl_objA_column_x)     ; 3:A8BB ld hl,tbl_objA_column_x
    stx zL0
    ldx #>(d_tbl_objA_column_x)
    stx zH0
    jsr z_add_hl_a                  ; 3:A8BE call add_hl_a
    lda (zHL0)                      ; 3:A8C1 ld a,(hl)
    ldy #$05                        ; 3:A8C2 ld (ix+005h),a                     X 좌표
    sta (zIX),y
    jmp z_free_if_near_after_column_change ; 3:A8C5 jp free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음

; z_objA_load_tpl_and_column_x = 원본 3:A8A6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_load_tpl_and_column_x:
    jsr z_obj_load_motion_template_x ; 3:A8A6 call obj_load_motion_template      11바이트를 IX+07h~11h에 복사

; z_obj_a12_init_common_x = 원본 3:A8A9 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_a12_init_common_x:
    ldx #$10                        ; 3:A8A9 ld c,010h                          첫 사격은 기본값 10h로 빠르게
    stx zC1
    jsr z_obj_a_set_random_fire_delay_x ; 3:A8AB call obj_a_set_random_fire_delay
    ldx #<(d_objA12_box)            ; 3:A8AE ld hl,objA12_box                   두 타입이 같은 상자를 씀
    stx zL1
    ldx #>(d_objA12_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:A8B1 call obj_set_hitbox

; z_objA_set_column_x_x = 원본 3:A8B4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_set_column_x_x:
    ldx #<g_objA12_x_idx            ; 3:A8B4 ld hl,g_objA12_x_idx
    stx zL1
    ldx #>g_objA12_x_idx
    stx zH1
    lda (zHL1)                      ; 3:A8B7 inc (hl)                           먼저 늘리고 읽으므로 첫 값은 색인 1(50h)
    inc a
    sta (zHL1)
    lda (zHL1)                      ; 3:A8B8 ld a,(hl)
    and #$03                        ; 3:A8B9 and 003h                           네 자리 순환
    ldx #<(d_tbl_objA_column_x)     ; 3:A8BB ld hl,tbl_objA_column_x
    stx zL1
    ldx #>(d_tbl_objA_column_x)
    stx zH1
    jsr z_add_hl_a_x                ; 3:A8BE call add_hl_a
    lda (zHL1)                      ; 3:A8C1 ld a,(hl)
    ldy #$05                        ; 3:A8C2 ld (ix+005h),a                     X 좌표
    sta (zIX),y
    jmp z_free_if_near_after_column_change_x ; 3:A8C5 jp free_if_near_after_column_change 열 변경 직후용. 타이머를 켜는 코드가 없어 효과 없음

; ---- obj_a15_shake_x   원본 3:A98F  (원본 파일 698Fh)
; X를 1픽셀씩 흔든다. 2프레임은 오른쪽, 다음 2프레임은 왼쪽이다. 입력: IX = 객체. 파괴: A, F. 호출: objA_upd_15.
z_obj_a15_shake_x:
    lda g_play_frame_counter        ; 3:A98F ld a,(g_play_frame_counter)
    and #$02                        ; 3:A992 and 002h                           2프레임마다 바뀌는 비트
    php                             ; 3:A994 ld a,001h                          오른쪽 +1
    lda #$01
    plp
    beq z_L_A99A                    ; 3:A996 jr z,L_A99A
    eor #$FF                        ; 3:A998 neg                                왼쪽 -1
    inc a
z_L_A99A:
    ldy #$05                        ; 3:A99A add a,(ix+005h)                    X에 더함
    clc
    adc (zIX),y
    sta (zIX),y                     ; 3:A99D ld (ix+005h),a
    rts                             ; 3:A9A0 ret

; ---- obj_a_probe_solid_16px_above   원본 3:AC41  (원본 파일 6C41h)
; 객체의 16픽셀 위가 벽인지 검사한다. 입력: IX = 객체. 출력: 캐리 = 벽. 호출: objA1A_st2_rise_to_ceiling.
z_obj_a_probe_solid_16px_above:
    ldy #$05                        ; 3:AC41 ld d,(ix+005h)
    lda (zIX),y
    sta zD0
    lda #$F0                        ; 3:AC44 ld a,0f0h                          F0h = -16: 위쪽으로 16픽셀
    ldy #$03                        ; 3:AC46 add a,(ix+003h)
    clc
    adc (zIX),y
    sta zE0                         ; 3:AC49 ld e,a                             E = 검사할 Y
    jsr z_terrain_solid_at          ; 3:AC4A call terrain_solid_at              캐리 = 막힌 지형
    rts                             ; 3:AC4D ret

; ---- objA01_param_0   원본 2:99CD-99D7h  (원본 파일 59CDh, 11바이트)
; 타입 01h의 움직임 템플릿(랭크 0~4). 11바이트를 obj_load_motion_template이 객체 +07h~+11h에 복사한다.
; 형식: {vy 워드, vx 워드, 가속 사용, ay 워드, ax 워드, 모양 번호, 타이머}. 속도와 가속도는 8.8 고정소수점.
d_objA01_param_0:
    .byte $52,$03,$00,$00,$00,$AB,$FF,$55,$00,$01,$10 ; 2:99CD  vy 0352h, vx 0, ay -55h, ax +55h, 모양 1, 직진 10h틱

; ---- objA01_param_1   원본 2:99D8-99E2h  (원본 파일 59D8h, 11바이트)
; 타입 01h의 움직임 템플릿(랭크 5~9). 형식은 objA01_param_0과 같다.
d_objA01_param_1:
    .byte $6A,$04,$00,$00,$00,$8F,$FF,$71,$00,$01,$0C ; 2:99D8  vy 046Ah, vx 0, ay -71h, ax +71h, 모양 1, 직진 0Ch틱

; ---- objA01_param_2   원본 2:99E3-99EDh  (원본 파일 59E3h, 11바이트)
; 타입 01h의 움직임 템플릿(랭크 10 이상). 형식은 objA01_param_0과 같다.
d_objA01_param_2:
    .byte $8C,$05,$00,$00,$00,$72,$FF,$8E,$00,$01,$0A ; 2:99E3  vy 058Ch, vx 0, ay -8Eh, ax +8Eh, 모양 1, 직진 0Ah틱

; ---- objA01_box   원본 2:99EE-99F1h  (원본 파일 59EEh, 4바이트)
; 타입 01h의 판정 상자 4바이트 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 +70h에 복사하고 +74h를 0으로 둔다.
d_objA01_box:
    .byte $ED,$F5,$18,$15                           ; 2:99EE  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA02_box   원본 2:9B13-9B16h  (원본 파일 5B13h, 4바이트)
; 타입 02h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
d_objA02_box:
    .byte $ED,$F5,$18,$15                           ; 2:9B13  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA03_box   원본 2:9BCE-9BD1h  (원본 파일 5BCEh, 4바이트)
; 타입 03h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
d_objA03_box:
    .byte $ED,$F5,$18,$15                           ; 2:9BCE  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA04_param   원본 2:9C46-9C50h  (원본 파일 5C46h, 11바이트)
; 타입 04h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
d_objA04_param:
    .byte $00,$02,$00,$00,$00,$00,$00,$00,$00,$08,$20 ; 2:9C46  vy 0200h(아래로 2픽셀), 모양 8, 20h틱 동안 하강

; ---- objA04_box   원본 2:9C51-9C54h  (원본 파일 5C51h, 4바이트)
; 타입 04h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. 다른 적보다 세로로 길다.
d_objA04_box:
    .byte $DD,$F5,$28,$15                           ; 2:9C51  dy -23h, dx -0Bh, 크기 28h x 15h

; ---- objA05_param   원본 2:9D16-9D20h  (원본 파일 5D16h, 11바이트)
; 타입 05h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
d_objA05_param:
    .byte $00,$02,$00,$00,$00,$00,$00,$00,$00,$0A,$08 ; 2:9D16  vy 0200h(아래로 2픽셀), 모양 0Ah, 8틱 동안 낙하

; ---- objA05_box   원본 2:9D21-9D24h  (원본 파일 5D21h, 4바이트)
; 타입 05h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
d_objA05_box:
    .byte $ED,$F5,$18,$15                           ; 2:9D21  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA05_colours   원본 2:9D42-9D43h  (원본 파일 5D42h, 2바이트)
; 타입 05h가 깜박일 때 쓰는 색 2바이트(스프라이트마다 하나). anim_colors가 읽는다.
; 하위 4비트 = 색 번호, bit6 = 앞 스프라이트와 색을 OR.
d_objA05_colours:
    .byte $0A,$4D                                   ; 2:9D42  색 0Ah와 색 0Dh(겹침)

; ---- objA06_param   원본 2:9D5F-9D69h  (원본 파일 5D5Fh, 11바이트)
; 타입 06h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
d_objA06_param:
    .byte $00,$06,$00,$00,$00,$00,$00,$00,$00,$22,$04 ; 2:9D5F  vy 0600h(아래로 6픽셀), 모양 22h, 첫 사격까지 4틱

; ---- objA06_box   원본 2:9D6A-9D6Dh  (원본 파일 5D6Ah, 4바이트)
; 타입 06h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
d_objA06_box:
    .byte $ED,$F5,$18,$15                           ; 2:9D6A  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- tbl_objA06_shot_speed_0   원본 2:9DC9-9DD8h  (원본 파일 5DC9h, 16바이트)
; 타입 06h의 탄 속도표(아래쪽). 항목 {vx 워드, vy 워드}(8.8) 4개, 색인 0~3.
d_tbl_objA06_shot_speed_0:
    .byte $00,$00,$00,$02                           ; 2:9DC9  색인 0: 아래
    .byte $6B,$01,$6B,$01                           ; 2:9DCD  색인 1: 오른쪽 아래
    .byte $95,$FE,$6B,$01                           ; 2:9DD1  색인 2: 왼쪽 아래
    .byte $00,$02,$00,$00                           ; 2:9DD5  색인 3: 오른쪽

; ---- tbl_objA06_shot_speed_1   원본 2:9DD9-9DE8h  (원본 파일 5DD9h, 16바이트)
; 타입 06h의 탄 속도표(위쪽). 항목 {vx 워드, vy 워드}(8.8) 4개, 색인 0~3.
d_tbl_objA06_shot_speed_1:
    .byte $00,$00,$00,$FE                           ; 2:9DD9  색인 0: 위
    .byte $6B,$01,$95,$FE                           ; 2:9DDD  색인 1: 오른쪽 위
    .byte $95,$FE,$95,$FE                           ; 2:9DE1  색인 2: 왼쪽 위
    .byte $00,$FE,$00,$00                           ; 2:9DE5  색인 3: 왼쪽

; ---- objA07_param   원본 2:9E2C-9E36h  (원본 파일 5E2Ch, 11바이트)
; 타입 07h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
d_objA07_param:
    .byte $80,$01,$00,$00,$00,$00,$00,$00,$00,$0E,$20 ; 2:9E2C  vy 0180h(아래로 1.5픽셀), 모양 0Eh, 첫 걷기 20h틱

; ---- objA07_box   원본 2:9E37-9E3Ah  (원본 파일 5E37h, 4바이트)
; 타입 07h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
d_objA07_box:
    .byte $ED,$F5,$18,$15                           ; 2:9E37  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA09_param   원본 2:9F0F-9F19h  (원본 파일 5F0Fh, 11바이트)
; 타입 09h의 처음 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
d_objA09_param:
    .byte $00,$02,$00,$00,$00,$00,$00,$00,$00,$12,$0A ; 2:9F0F  vy 0200h(아래로 2픽셀), 모양 12h, 10틱 동안 하강

; ---- unused_9F1A   원본 2:9F1A-9F1Ah  (원본 파일 5F1Ah, 1바이트)
; 읽는 코드를 찾지 못한 1바이트(용도 미확인).
d_unused_9F1A:
    .byte $00                                       ; 2:9F1A  앞 템플릿은 11바이트라 여기까지 읽지 않음

; ---- objA09_box   원본 2:9F1B-9F1Eh  (원본 파일 5F1Bh, 4바이트)
; 타입 09h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
d_objA09_box:
    .byte $ED,$F5,$18,$15                           ; 2:9F1B  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA09_turn_param   원본 2:9F52-9F5Ch  (원본 파일 5F52h, 11바이트)
; 타입 09h의 도약 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
d_objA09_turn_param:
    .byte $00,$FE,$00,$01,$01,$38,$00,$00,$00,$13,$14 ; 2:9F52  vy -2픽셀, vx +1픽셀, 가속 켬, ay +38h, 모양 13h, 14h틱

; ---- objA_param_A04F   원본 3:A04F-A059h  (원본 파일 604Fh, 11바이트)
; 타입 0Ah의 이동 템플릿 11바이트. obj_load_motion_template이 IX+07h~11h에 복사한다.
; 순서(이하 모든 템플릿 공통): Y 속도, X 속도(각 8.8), 가속 켬(+0Bh), Y 가속도, X 가속도(각 8.8), 모양, 타이머.
d_objA_param_A04F:
    .byte $00,$00,$80,$04,$01,$00,$00,$00,$00,$14,$40 ; 3:A04F  Y 속도 0, X 속도 0480h(4.5), 가속 켬, 모양 14h, 타이머 40h

; ---- objA_box_A05A   원본 3:A05A-A05Dh  (원본 파일 605Ah, 4바이트)
; 타입 0Ah와 0Bh의 판정 상자 4바이트. obj_set_hitbox가 IX+70h~73h에 복사한다.
; 순서(이하 모든 상자 공통): 위 끝 dY, 왼쪽 끝 dX(부호 있음), 높이, 너비.
d_objA_box_A05A:
    .byte $ED,$F5,$18,$15                           ; 3:A05A  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA0C_param   원본 3:A12B-A135h  (원본 파일 612Bh, 11바이트)
; 타입 0Ch의 이동 템플릿(형식은 A04Fh와 같음).
d_objA0C_param:
    .byte $00,$01,$00,$00,$00,$00,$00,$00,$00,$16,$10 ; 3:A12B  Y 속도 0100h(+06h = 0이라 쓰이지 않음), 모양 16h, 대기 10h틱

; ---- objA0C_box   원본 3:A136-A139h  (원본 파일 6136h, 4바이트)
; 타입 0Ch의 판정 상자(형식은 A05Ah와 같음).
d_objA0C_box:
    .byte $ED,$F5,$18,$15                           ; 3:A136  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- tbl_jump_arc_22   원본 3:A28E-A2A3h  (원본 파일 628Eh, 22바이트)
; 보통 좌우 도약의 Y 변화량 22개(부호 있는 바이트, 음수 = 위). 색인 = 도약 단계(+17h, 0부터).
; 가장 높을 때 -32픽셀, 합은 0이다. 읽는 곳: A263h.
d_tbl_jump_arc_22:
    .byte $F7,$FB,$FC,$FC,$FE,$FE,$FE,$FE,$FF,$FF,$00,$00,$01,$01,$02,$02 ; 3:A28E
    .byte $02,$02,$04,$04,$05,$09                   ; 3:A29E

; ---- tbl_jump_arc_32   원본 3:A2A4-A2C3h  (원본 파일 62A4h, 32바이트)
; 긴 좌우 도약의 Y 변화량 32개. 가장 높을 때 -32픽셀, 합은 0이다. 읽는 곳: A256h(타입 0Fh).
d_tbl_jump_arc_32:
    .byte $FA,$FC,$FD,$FD,$FE,$FD,$FE,$FE,$FE,$FF,$FF,$FF,$FF,$00,$FF,$00 ; 3:A2A4
    .byte $00,$01,$00,$01,$01,$01,$01,$02,$02,$02,$03,$02,$03,$03,$04,$06 ; 3:A2B4

; ---- tbl_jump_arc_22b   원본 3:A2C4-A2D9h  (원본 파일 62C4h, 22바이트)
; 보통 위 도약의 Y 변화량 22개. 합 -37픽셀, 가장 높을 때 -44픽셀. 읽는 곳: A208h(위), A21Eh(아래, 거꾸로).
d_tbl_jump_arc_22b:
    .byte $F8,$FA,$FB,$FC,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FE,$FF,$FF,$FF,$FF ; 3:A2C4
    .byte $FF,$00,$01,$02,$02,$02                   ; 3:A2D4

; ---- tbl_jump_arc_32b   원본 3:A2DA-A2F9h  (원본 파일 62DAh, 32바이트)
; 긴 위 도약의 Y 변화량 32개. 합 -96픽셀, 가장 높을 때 -111픽셀. 읽는 곳: A201h(위), A217h(아래, 거꾸로).
; 첫 바이트 F8h는 바로 앞 22개짜리 표를 거꾸로 읽을 때의 첫 값으로도 쓰인다.
d_tbl_jump_arc_32b:
    .byte $F8,$F9,$F9,$FA,$FA,$FA,$FB,$FB,$FB,$FB,$FB,$FB,$FC,$FC,$FC,$FC ; 3:A2DA
    .byte $FC,$FD,$FD,$FD,$FD,$FD,$FD,$FE,$FF,$00,$01,$02,$02,$03,$03,$04 ; 3:A2EA

; ---- tbl_jump_arc_8   원본 3:A2FA-A301h  (원본 파일 62FAh, 8바이트)
; 짧은 좌우 도약의 Y 변화량 8개. 가장 높을 때 -7픽셀, 합은 0이다. 읽는 곳: A27Ah(타입 0Fh).
; 첫 바이트 FCh는 바로 앞 32개짜리 표를 거꾸로 읽을 때의 첫 값으로도 쓰인다.
d_tbl_jump_arc_8:
    .byte $FC,$FE,$FF,$00,$00,$01,$02,$04           ; 3:A2FA

; ---- tbl_jump_arc_8b   원본 3:A302-A309h  (원본 파일 6302h, 8바이트)
; 짧은 위 도약의 Y 변화량 8개. 합 -15픽셀, 가장 높을 때 -21픽셀. 읽는 곳: A1F3h(타입 0Fh).
d_tbl_jump_arc_8b:
    .byte $FA,$FB,$FB,$FD,$FE,$00,$03,$03           ; 3:A302

; ---- tbl_jump_arc_8c   원본 3:A30A-A311h  (원본 파일 630Ah, 8바이트)
; 짧은 아래 도약의 Y 변화량 8개. 조금 솟았다가(-6픽셀) 내려가며 합은 +15픽셀이다. 읽는 곳: A1EEh(타입 0Fh).
d_tbl_jump_arc_8c:
    .byte $FD,$FD,$00,$02,$03,$05,$05,$06           ; 3:A30A

; ---- objA0D_box   원본 3:A33E-A341h  (원본 파일 633Eh, 4바이트)
; 타입 0Dh의 판정 상자(형식은 A05Ah와 같음).
d_objA0D_box:
    .byte $ED,$F5,$18,$15                           ; 3:A33E  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA0E_param   원본 3:A39F-A3A9h  (원본 파일 639Fh, 11바이트)
; 타입 0Eh의 이동 템플릿(형식은 A04Fh와 같음).
d_objA0E_param:
    .byte $00,$FC,$00,$00,$00,$00,$00,$00,$00,$1A,$20 ; 3:A39F  Y 속도 FC00h(-4, 위로), 모양 1Ah, 20h틱

; ---- objA0E_box   원본 3:A3AA-A3ADh  (원본 파일 63AAh, 4바이트)
; 타입 0Eh의 판정 상자(형식은 A05Ah와 같음).
d_objA0E_box:
    .byte $ED,$F5,$18,$15                           ; 3:A3AA  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA0F_param   원본 3:A476-A480h  (원본 파일 6476h, 11바이트)
; 타입 0Fh의 이동 템플릿(형식은 A04Fh와 같음).
d_objA0F_param:
    .byte $00,$01,$00,$00,$00,$00,$00,$00,$00,$1C,$14 ; 3:A476  Y 속도 0100h(1.0), 모양 1Ch, 대기 14h틱

; ---- objA0F_box   원본 3:A481-A484h  (원본 파일 6481h, 4바이트)
; 타입 0Fh의 판정 상자(형식은 A05Ah와 같음). 다른 적보다 위아래로 길다.
d_objA0F_box:
    .byte $DD,$F5,$28,$15                           ; 3:A481  dY -23h, dX -0Bh, 높이 28h, 너비 15h

; ---- tbl_hopper_dir_order   원본 3:A58D-A59Ch  (원본 파일 658Dh, 16바이트)
; 방향을 시도할 순서 4행 x 4개(0 위, 1 아래, 2 왼쪽, 3 오른쪽). A566h가 R & 0Ch로 행을 고른다.
d_tbl_hopper_dir_order:
    .byte $00,$01,$02,$03                           ; 3:A58D  위, 아래, 왼쪽, 오른쪽
    .byte $03,$01,$02,$00                           ; 3:A591  오른쪽, 아래, 왼쪽, 위
    .byte $01,$03,$00,$02                           ; 3:A595  아래, 오른쪽, 위, 왼쪽
    .byte $02,$00,$03,$01                           ; 3:A599  왼쪽, 위, 오른쪽, 아래

; ---- objA10_box   원본 3:A627-A62Ah  (원본 파일 6627h, 4바이트)
; 타입 10h의 판정 상자(형식은 A05Ah와 같음).
d_objA10_box:
    .byte $ED,$F5,$18,$15                           ; 3:A627  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA11_param   원본 3:A6D0-A6DAh  (원본 파일 66D0h, 11바이트)
; 타입 11h의 이동 템플릿(형식은 A04Fh와 같음).
d_objA11_param:
    .byte $80,$01,$00,$00,$00,$00,$00,$00,$00,$22,$10 ; 3:A6D0  Y 속도 0180h(1.5), 모양 22h, 10h틱

; ---- objA11_box   원본 3:A6DB-A6DEh  (원본 파일 66DBh, 4바이트)
; 타입 11h의 판정 상자(형식은 A05Ah와 같음).
d_objA11_box:
    .byte $ED,$F5,$18,$15                           ; 3:A6DB  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- tbl_wander_velocity   원본 3:A7BB-A7CAh  (원본 파일 67BBh, 16바이트)
; 타입 11h의 방향별 속도 {X 속도, Y 속도}(각 8.8 워드) 네 벌. 위, 아래, 오른쪽, 왼쪽 순서다. 읽는 곳: A7ACh.
d_tbl_wander_velocity:
    .word $0000                                     ; 3:A7BB  위: X 속도 0
    .word $FE00                                     ; 3:A7BD  위: Y 속도 -2.0

; d_tbl_wander_velocity_1 = 원본 3:A7BF
d_tbl_wander_velocity_1:
    .word $0000                                     ; 3:A7BF  아래: X 속도 0
    .word $0200                                     ; 3:A7C1  아래: Y 속도 +2.0

; d_tbl_wander_velocity_2 = 원본 3:A7C3
d_tbl_wander_velocity_2:
    .word $0200                                     ; 3:A7C3  오른쪽: X 속도 +2.0
    .word $0000                                     ; 3:A7C5  오른쪽: Y 속도 0

; d_tbl_wander_velocity_3 = 원본 3:A7C7
d_tbl_wander_velocity_3:
    .word $FE00                                     ; 3:A7C7  왼쪽: X 속도 -2.0
    .word $0000                                     ; 3:A7C9  왼쪽: Y 속도 0

; ---- objA14_param   원본 3:A837-A841h  (원본 파일 6837h, 11바이트)
; 타입 14h의 이동 템플릿(형식은 A04Fh와 같음).
d_objA14_param:
    .byte $80,$FE,$00,$00,$00,$00,$00,$00,$00,$28,$00 ; 3:A837  Y 속도 FE80h(-1.5, 위로), 모양 28h

; ---- tbl_objA13_variant   원본 3:A8F8-A903h  (원본 파일 68F8h, 12바이트)
; 타입 13h의 경로 기록 4개. 한 기록은 {방향 전환까지 틱, 목표 Y, 목표 X} 3바이트로 보인다. 읽는 곳: A8E5h.
; 읽는 간격이 2바이트여서 기록이 겹쳐 읽히고, 마지막 기록(A901h~A903h)은 읽히지 않는다.
d_tbl_objA13_variant:
    .byte $18,$50,$30                               ; 3:A8F8  18h틱, Y 50h, X 30h
    .byte $28,$70,$D0                               ; 3:A8FB  28h틱, Y 70h, X D0h
    .byte $18,$50,$D0                               ; 3:A8FE  18h틱, Y 50h, X D0h
    .byte $28,$70,$30                               ; 3:A901  28h틱, Y 70h, X 30h (읽히지 않음)

; ---- objA13_box   원본 3:A904-A907h  (원본 파일 6904h, 4바이트)
; 타입 13h의 판정 상자(형식은 A05Ah와 같음).
d_objA13_box:
    .byte $ED,$F5,$18,$15                           ; 3:A904  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- objA15_param   원본 3:A935-A93Fh  (원본 파일 6935h, 11바이트)
; 타입 15h의 이동 템플릿(형식은 A04Fh와 같음).
d_objA15_param:
    .byte $00,$00,$00,$04,$00,$00,$00,$00,$00,$2A,$10 ; 3:A935  X 속도 0400h(+4), 모양 2Ah, 10h틱

; ---- objA15_box   원본 3:A940-A943h  (원본 파일 6940h, 4바이트)
; 타입 15h의 판정 상자(형식은 A05Ah와 같음). 다른 적보다 작다.
d_objA15_box:
    .byte $F1,$F8,$10,$10                           ; 3:A940  dY -0Fh, dX -08h, 높이 10h, 너비 10h

; ---- objA16_box   원본 3:A9DA-A9DDh  (원본 파일 69DAh, 4바이트)
; 타입 16h의 판정 상자 {dY, dX, 높이, 너비}. 바로 앞의 objA_init_16이 obj_set_hitbox로 +70h~+73h에 복사한다.
d_objA16_box:
    .byte $ED,$F5,$18,$15                           ; 3:A9DA  객체 기준 Y -19~+4, X -11~+9

; ---- objA1A_param   원본 3:AAF8-AB02h  (원본 파일 6AF8h, 11바이트)
; 타입 1Ah의 이동값 11바이트 (형식은 AA9Fh와 같음).
d_objA1A_param:
    .byte $00,$03,$00,$04,$00,$00,$00,$00,$00,$5A,$00 ; 3:AAF8  Y 속도 0300h(+3), X 속도 0400h(+4), 가속 없음, 그림 5Ah

; ---- tbl_objA01_anim   원본 2:9AB3-9AB6h  (원본 파일 5AB3h, 4바이트)
; 타입 01h의 모양 번호 4개. obj_a01_animate_shape이 (카운터/4) & 3으로 읽는다.
d_tbl_objA01_anim:
    .byte $01,$02,$03,$04                           ; 2:9AB3  모양 1, 2, 3, 4

; ---- tbl_objA10_shape_step   원본 3:A6A8-A6ABh  (원본 파일 66A8h, 4바이트)
; 타입 10h의 단계별 모양 번호. 색인 = +17h(0 가장 낮음 ~ 3 다 솟음). 읽는 루틴: turret10_set_step_shape.
d_tbl_objA10_shape_step:
    .byte $21,$20,$1F,$1E                           ; 3:A6A8  단계 0, 1, 2, 3

; ---- objA12_box   원본 3:A8C8-A8CBh  (원본 파일 68C8h, 4바이트)
; 타입 12h와 14h의 판정 상자(형식은 A05Ah와 같음).
d_objA12_box:
    .byte $ED,$F5,$18,$15                           ; 3:A8C8  dY -13h, dX -0Bh, 높이 18h, 너비 15h

; ---- tbl_objA_column_x   원본 3:A8CC-A8CFh  (원본 파일 68CCh, 4바이트)
; 시작 X 4개. 색인 = g_objA12_x_idx & 3(0부터). 읽는 루틴: objA_set_column_x.
d_tbl_objA_column_x:
    .byte $30,$50,$B0,$D0                           ; 3:A8CC  왼쪽 둘, 오른쪽 둘
