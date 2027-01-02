; =============================================================================================
; 적과 장치의 출현: 편대 표, 자동 출현, 배치 표, 아이템 놓기
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- formation_read_entry   원본 1:6CFA  (원본 파일 2CFAh)
; 편대 목록의 3바이트 항목을 읽는다. 입력: DE = 항목. 뱅크 9가 A000h 창에 있어야 한다.
; 형식: +0 위치 하위 8비트, +1 bit0 = 위치의 9번째 비트, bit1~7 = 편대 종류, +2 인자.
; 출력: 종류가 0이면 Z. 아니면 NZ, carry = 1, HL = 위치, DE = 항목+2, g_scratch = 종류, E801h = 인자. 파괴: A
z_formation_read_entry:
    lda (zDE0)                      ; 1:6CFA ld a,(de)
    sta zL0                         ; 1:6CFB ld l,a                             위치 하위 바이트
    inc zE0                         ; 1:6CFC inc de
    bne m1_6CFC
    inc zD0
m1_6CFC:
    lda (zDE0)                      ; 1:6CFD ld a,(de)
    lsr a                           ; 1:6CFE srl a                              종류 = 둘째 바이트 >> 1
    bne r1_6D00                     ; 1:6D00 ret z                              종류 0 = 끝
    rts
r1_6D00:
    sta g_scratch                   ; 1:6D01 ld (g_scratch),a                   편대 종류 (1~16)
    lda (zDE0)                      ; 1:6D04 ld a,(de)                          둘째 바이트를 다시 읽는다
    and #$01                        ; 1:6D05 and 001h                           위치의 9번째 비트
    sta zH0                         ; 1:6D07 ld h,a
    inc zE0                         ; 1:6D08 inc de
    bne m1_6D08
    inc zD0
m1_6D08:
    lda (zDE0)                      ; 1:6D09 ld a,(de)
    sta g_scratch+1                 ; 1:6D0A ld (0e801h),a                      인자
                                    ; 1:6D0D scf                                carry를 켜고
    clc                             ; 1:6D0E sbc a,a                            A = FFh: NZ이면서 carry = 1로 돌아간다
    lda #$00
    sbc #$00
    bcs n1_6D0Fa                    ; 1:6D0F ret
    sec
    bra n1_6D0Fb
n1_6D0Fa: clc
n1_6D0Fb:
    rts

; ---- formation_find_free_slot   원본 1:6D10  (원본 파일 2D10h)
; 빈 편대 슬롯을 찾는다. 출력: 있으면 Z와 HL = 슬롯, 없으면 NZ. 파괴: A, B, DE, HL
; 호출: 6CE0h, 자동 출현(7298h), 뱅크 2 9ABDh.
z_formation_find_free_slot:
    ldx #<g_formation_slots         ; 1:6D10 ld hl,g_formation_slots            편대 슬롯 10개, 간격 10h바이트
    stx zL0
    ldx #>g_formation_slots
    stx zH0
    ldx #<$0010                     ; 1:6D13 ld de,00010h
    stx zE0
    stz zD0
    ldx #$0A                        ; 1:6D16 ld b,00ah
    stx zB0
    cla                             ; 1:6D18 xor a                              0과 비교하려고 A = 0
z_L_6D19:
    cmp (zHL0)                      ; 1:6D19 cp (hl)                            +00h(남은 수)가 0이면 빈 슬롯
    bne r1_6D1A                     ; 1:6D1A ret z                              Z = 찾음
    rts
r1_6D1A:
    php                             ; 1:6D1B add hl,de
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plp
    php                             ; 1:6D1C djnz L_6D19                        다 찾아도 없으면 마지막 비교의 NZ가 남는다
    dec zB0
    beq j1_6D1C
    plp
    bra z_L_6D19
j1_6D1C:
    plp
    rts                             ; 1:6D1E ret

; ---- formation_init_dispatch   원본 1:6D1F  (원본 파일 2D1Fh)
; 편대 종류별 초기화 루틴으로 분기한다. 입력: IX = 편대 슬롯, g_scratch = 종류(1~16), IX+06h = 인자.
z_formation_init_dispatch:
    lda g_scratch                   ; 1:6D1F ld a,(g_scratch)                   편대 종류
    dec a                           ; 1:6D22 dec a                              표는 종류 1부터 시작한다
    asl a                           ; 1:6D23 call jump_inline_table             바로 뒤의 주소표로 분기
    tax
    jmp (t_1_6D23,x)

; ---- formation_slot_tick   원본 1:6D46  (원본 파일 2D46h)
; 편대 슬롯 하나를 진행한다. 타이머가 다 되면 남은 수를 줄이고 적 하나를 만든다.
; 입력: HL = 슬롯. 슬롯: +0 남은 수, +1 타이머, +2 간격, +3 타입, +4 Y, +5 X, +6 인자.
; 생성에 실패해도 남은 수는 이미 줄어 있으므로 그 적은 나오지 않는다. 끝에서 object_a_alloc 쪽으로 점프한다.
z_formation_slot_tick:
    lda (zHL0)                      ; 1:6D46 ld a,(hl)
                                    ; 1:6D47 and a
    bne r1_6D48                     ; 1:6D48 ret z                              남은 수 0 = 빈 슬롯
    rts
r1_6D48:
    inc zL0                         ; 1:6D49 inc l
    lda (zHL0)                      ; 1:6D4A dec (hl)                           +1: 타이머 감소
    dec a
    sta (zHL0)
    beq r1_6D4B                     ; 1:6D4B ret nz                             아직 때가 아님
    rts
r1_6D4B:
    dec zL0                         ; 1:6D4C dec l
    lda (zHL0)                      ; 1:6D4D dec (hl)                           +0: 남은 수 감소. 0이 되면 슬롯이 빈다
    dec a
    sta (zHL0)
    inc zL0                         ; 1:6D4E inc l
    inc zL0                         ; 1:6D4F inc l
    lda (zHL0)                      ; 1:6D50 ld a,(hl)                          +2: 생성 간격
    dec zL0                         ; 1:6D51 dec l
    sta (zHL0)                      ; 1:6D52 ld (hl),a                          +1: 타이머를 다시 건다
    inc zL0                         ; 1:6D53 inc l
    inc zL0                         ; 1:6D54 inc l
    lda (zHL0)                      ; 1:6D55 ld c,(hl)                          C = 타입 (+3)
    sta zC0
    inc zL0                         ; 1:6D56 inc l
    lda (zHL0)                      ; 1:6D57 ld e,(hl)                          E = Y 좌표 (+4)
    sta zE0
    inc zL0                         ; 1:6D58 inc l
    lda (zHL0)                      ; 1:6D59 ld d,(hl)                          D = X 좌표 (+5)
    sta zD0
    inc zL0                         ; 1:6D5A inc l
    lda (zHL0)                      ; 1:6D5B ld b,(hl)                          B = 인자 (+6)
    sta zB0
    lda zB0                         ; 1:6D5C ld a,b
                                    ; 1:6D5D and a
    bne *+5                         ; 1:6D5E jr z,object_a_alloc                인자가 0이면 인자 없는 입구로 (결과는 같다)
    jmp z_object_a_alloc
    jmp z_object_a_alloc_with_param ; 1:6D60 jr object_a_alloc_with_param

; z_obj_set_colors_x = 원본 1:6EF3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_set_colors_x:
    lda (zIX)                       ; 1:6EF3 ld a,(ix+000h)                     +00h: 타입
    jsr z_read_word_table_de_x      ; 1:6EF6 call read_word_table_de            DE = 표[타입]: 색 목록 주소
    ldy #$20                        ; 1:6EF9 ld b,(ix+020h)                     +20h: 스프라이트 수
    lda (zIX),y
    sta zB1
    lda zB1                         ; 1:6EFC ld a,b
                                    ; 1:6EFD and a
    bne r1_6EFE_2                   ; 1:6EFE ret z                              스프라이트가 없는 타입
    rts
r1_6EFE_2:
    ldx zIX+1                       ; 1:6EFF push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6F01 pop hl
    stx zL1
    plx
    stx zH1
    lda zL1                         ; 1:6F02 ld a,l
    clc                             ; 1:6F03 add a,025h                         +25h: 첫 스프라이트의 색
    adc #$25
    sta zL1                         ; 1:6F05 ld l,a

; z_L_6F06_x = 원본 1:6F06 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6F06_x:
    lda (zDE1)                      ; 1:6F06 ld a,(de)
    sta (zHL1)                      ; 1:6F07 ld (hl),a                          bit0~3 = 색, bit6 = CC
    inc zE1                         ; 1:6F08 inc de
    bne m1_6F08_2
    inc zD1
m1_6F08_2:
    lda zL1                         ; 1:6F09 ld a,l
    clc                             ; 1:6F0A add a,005h                         다음 항목의 색 칸
    adc #$05
    sta zL1                         ; 1:6F0C ld l,a
    dec zB1                         ; 1:6F0D djnz L_6F06                        스프라이트 수만큼
    bne z_L_6F06_x
    rts                             ; 1:6F0F ret

; ---- obj_set_sprite_sat_slot   원본 1:6F10  (원본 파일 2F10h)
; 생성 중인 객체(E803h)의 스프라이트 E번 항목에 속성표 위치 D를 적는다. 파괴: AF (HL은 보존)
; 끝의 ret은 아래 6F1Fh에 있고, 그 바이트가 다음 표의 0번 항목을 겸한다.
z_obj_set_sprite_sat_slot:
    ldx zH0                         ; 1:6F10 push hl
    phx
    ldx zL0
    phx
    ldx g_scratch+3                 ; 1:6F11 ld hl,(0e803h)                     생성 중인 객체의 칸
    stx zL0
    ldx g_scratch+3+1
    stx zH0
    lda zE0                         ; 1:6F14 ld a,e
    asl a                           ; 1:6F15 add a,a                            A = E*5 (항목 크기)
    asl a                           ; 1:6F16 add a,a
    clc                             ; 1:6F17 add a,e
    adc zE0
    clc                             ; 1:6F18 add a,021h                         +21h + 5*E: 속성표 위치 칸
    adc #$21
    jsr z_add_hl_a                  ; 1:6F1A call add_hl_a
    lda zD0                         ; 1:6F1D ld (hl),d                          속성표 위치 기록
    sta (zHL0)
    plx                             ; 1:6F1E pop hl
    stx zL0
    plx
    stx zH0

; ---- tbl_object_a_sprite_count   원본 1:6F1F  (원본 파일 2F1Fh)
; 앞 루틴의 ret이자 스프라이트 수 표의 0번 항목. 타입은 1부터이므로 0번은 읽히지 않는다.
    rts                             ; 1:6F1F ret                                스프라이트 수 표의 기준 주소 (+타입)

; z_obj_set_sprite_sat_slot_x = 원본 1:6F10 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_set_sprite_sat_slot_x:
    ldx zH1                         ; 1:6F10 push hl
    phx
    ldx zL1
    phx
    ldx g_scratch+3                 ; 1:6F11 ld hl,(0e803h)                     생성 중인 객체의 칸
    stx zL1
    ldx g_scratch+3+1
    stx zH1
    lda zE1                         ; 1:6F14 ld a,e
    asl a                           ; 1:6F15 add a,a                            A = E*5 (항목 크기)
    asl a                           ; 1:6F16 add a,a
    clc                             ; 1:6F17 add a,e
    adc zE1
    clc                             ; 1:6F18 add a,021h                         +21h + 5*E: 속성표 위치 칸
    adc #$21
    jsr z_add_hl_a_x                ; 1:6F1A call add_hl_a
    lda zD1                         ; 1:6F1D ld (hl),d                          속성표 위치 기록
    sta (zHL1)
    plx                             ; 1:6F1E pop hl
    stx zL1
    plx
    stx zH1
    rts                             ; 1:6F1F ret                                스프라이트 수 표의 기준 주소 (+타입)

; ---- rank_update   원본 1:7047  (원본 파일 3047h)
; 난이도 랭크를 다시 계산한다: g_rank = min(15, g_stage_change_count + 무기별 값). 파괴: AF, C, HL
; 호출: 뱅크 0 5C75h(사망 중이 아닌 매 틱).
z_rank_update:
    lda g_stage_change_count        ; 1:7047 ld a,(g_stage_change_count)        스테이지를 옮길 때마다 1씩 느는 수 (최대 10)
    sta zC0                         ; 1:704A ld c,a
    lda g_weapon                    ; 1:704B ld a,(g_weapon)                    장비한 무기 번호
    ldx #<(d_tbl_rank_by_weapon)    ; 1:704E ld hl,tbl_rank_by_weapon
    stx zL0
    ldx #>(d_tbl_rank_by_weapon)
    stx zH0
    jsr z_add_hl_a                  ; 1:7051 call add_hl_a                      무기별 가산값
    lda (zHL0)                      ; 1:7054 ld a,(hl)                          이 무기의 가산값
    clc                             ; 1:7055 add a,c                            스테이지 쪽 값 + 무기 쪽 값
    adc zC0
    cmp #$0F                        ; 1:7056 cp 00fh                            상한 15
    bcc z_L_705C                    ; 1:7058 jr c,L_705C                        15 미만이면 그대로
    lda #$0F                        ; 1:705A ld a,00fh
z_L_705C:
    sta g_rank                      ; 1:705C ld (g_rank),a                      적 속도와 사격 간격 등에 쓰인다
    rts                             ; 1:705F ret

; ---- obj_set_hitbox   원본 1:7082  (원본 파일 3082h)
; 판정 상자 4바이트(HL)를 객체의 +70h~+73h에 넣고 판정 종류(+74h)를 0으로 둔다.
; 상자: dy, dx와 크기 두 바이트(Y쪽, X쪽 순서). 입력: IX, HL. 파괴: AF, AF', BC, DE, HL. 뱅크 2와 3에서 호출.
; 판정 종류: 0 = 플레이어와 탄 모두, 1 = 탄만, 2 = 플레이어만, 3 = 없음.
z_obj_set_hitbox:
    cla                             ; 1:7082 xor a                              판정 종류 0 = 플레이어와 탄 모두
    jmp z_L_7083
z_obj_set_hitbox_x:
    cla                             ; 1:7082 xor a
    jmp z_L_7083_x

; ---- neg_vy   원본 1:7093  (원본 파일 3093h)
; Y 속도(+07h/08h)의 부호를 뒤집는다. 입력: IX. 파괴: AF, DE, HL. 네 입구가 70A1h를 같이 쓴다. 뱅크 3에서 호출.
z_neg_vy:
    lda #$08                        ; 1:7093 ld a,008h                          Y 속도의 상위 바이트 위치
    jmp z_L_70A1                    ; 1:7095 jr L_70A1

; ---- abs_dy_player   원본 1:70B1  (원본 파일 30B1h)
; 플레이어와 객체의 Y 거리를 구한다. 입력: IX. 출력: A = |g_player_y - 객체 Y|. 파괴: F
z_abs_dy_player:
    lda g_player_y                  ; 1:70B1 ld a,(g_player_y)
    ldy #$03                        ; 1:70B4 sub (ix+003h)                      +03h: 객체 Y
    sec
    sbc (zIX),y
    bcc r1_70B7                     ; 1:70B7 ret nc                             플레이어가 같거나 아래쪽이면 그대로
    rts
r1_70B7:
    eor #$FF                        ; 1:70B8 neg                                음수면 부호를 뒤집는다
    inc a
    rts                             ; 1:70BA ret

; z_abs_dy_player_x = 원본 1:70B1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_abs_dy_player_x:
    lda g_player_y                  ; 1:70B1 ld a,(g_player_y)
    ldy #$03                        ; 1:70B4 sub (ix+003h)                      +03h: 객체 Y
    sec
    sbc (zIX),y
    bcc r1_70B7_2                   ; 1:70B7 ret nc                             플레이어가 같거나 아래쪽이면 그대로
    rts
r1_70B7_2:
    eor #$FF                        ; 1:70B8 neg                                음수면 부호를 뒤집는다
    inc a
    rts                             ; 1:70BA ret

; ---- abs_dx_player   원본 1:70BB  (원본 파일 30BBh)
; 플레이어와 객체의 X 거리를 구한다. 입력: IX. 출력: A = |g_player_x - 객체 X|. 파괴: F
z_abs_dx_player:
    lda g_player_x                  ; 1:70BB ld a,(g_player_x)
    ldy #$05                        ; 1:70BE sub (ix+005h)                      +05h: 객체 X
    sec
    sbc (zIX),y
    bcc r1_70C1                     ; 1:70C1 ret nc                             플레이어가 같거나 오른쪽이면 그대로
    rts
r1_70C1:
    eor #$FF                        ; 1:70C2 neg                                음수면 부호를 뒤집는다
    inc a
    rts                             ; 1:70C4 ret

; z_abs_dx_player_x = 원본 1:70BB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_abs_dx_player_x:
    lda g_player_x                  ; 1:70BB ld a,(g_player_x)
    ldy #$05                        ; 1:70BE sub (ix+005h)                      +05h: 객체 X
    sec
    sbc (zIX),y
    bcc r1_70C1_2                   ; 1:70C1 ret nc                             플레이어가 같거나 오른쪽이면 그대로
    rts
r1_70C1_2:
    eor #$FF                        ; 1:70C2 neg                                음수면 부호를 뒤집는다
    inc a
    rts                             ; 1:70C4 ret

; ---- cmp_player_y   원본 1:70CD  (원본 파일 30CDh)
; 플레이어와 객체의 Y를 비교한다. 입력: IX. 출력: carry = 플레이어가 위쪽(Y가 작음), Z = 같음. 파괴: A
z_cmp_player_y:
    lda g_player_y                  ; 1:70CD ld a,(g_player_y)                  carry = g_player_y < 객체 Y
    ldy #$03                        ; 1:70D0 cp (ix+003h)                       +03h: 객체 Y
    cmp (zIX),y
    bcs n1_70D3a                    ; 1:70D3 ret
    sec
    bra n1_70D3b
n1_70D3a: clc
n1_70D3b:
    rts

; ---- cmp_player_x   원본 1:70D4  (원본 파일 30D4h)
; 플레이어와 객체의 X를 비교한다. 입력: IX. 출력: carry = 플레이어가 왼쪽(X가 작음), Z = 같음. 파괴: A
z_cmp_player_x:
    lda g_player_x                  ; 1:70D4 ld a,(g_player_x)                  carry = g_player_x < 객체 X
    ldy #$05                        ; 1:70D7 cp (ix+005h)                       +05h: 객체 X
    cmp (zIX),y
    bcs n1_70DAa                    ; 1:70DA ret
    sec
    bra n1_70DAb
n1_70DAa: clc
n1_70DAb:
    rts

; ---- anim_colors   원본 1:70FD  (원본 파일 30FDh)
; 두 색 목록을 번갈아 적용한다. 입력: IX, B = 카운터 마스크, DE = 다른 색 목록. 파괴: AF, B, DE, HL
; (카운터 & B)가 0이면 DE의 색, 아니면 타입의 원래 색. 뱅크 2, 3, 6에서 호출.
z_anim_colors:
    ldy #$60                        ; 1:70FD inc (ix+060h)                      +60h: 애니메이션 카운터
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 1:7100 ld a,(ix+060h)
    and zB0                         ; 1:7103 and b                              B는 바꾸는 주기를 정하는 비트
    bne *+5                         ; 1:7104 jp z,obj_write_sprite_colors       0이면 DE의 색 목록
    jmp z_obj_write_sprite_colors
    ldx #<(d_tbl_obj_a_colors)      ; 1:7107 ld de,tbl_obj_a_colors             아니면 타입의 원래 색
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    jmp z_obj_set_colors            ; 1:710A jp obj_set_colors

; ---- bounce_x_between   원본 1:7191  (원본 파일 3191h)
; 객체가 좌우 한계를 넘으면 X 속도를 화면 안쪽 방향으로 정한다. 한계 안이면 그대로 둔다.
; 입력: IX = 객체, B = 오른쪽 한계, C = 왼쪽 한계, DE = 오른쪽으로 가는 속도(양수). 파괴: A, DE, F
; 호출: 뱅크 2 9C97h(타입 04h), 뱅크 3 B511h, BBE9h.
z_bounce_x_between:
    ldy #$05                        ; 1:7191 ld a,(ix+005h)                     +05h = 객체 X
    lda (zIX),y
    cmp zB0                         ; 1:7194 cp b
    bcc j1_7195                     ; 1:7195 jr nc,L_719C                       X >= B: 오른쪽 한계에 닿음
    clc
    bra z_L_719C
j1_7195:
    cmp zC0                         ; 1:7197 cp c
    bcc r1_7198                     ; 1:7198 ret nc                             X >= C: 한계 안이므로 속도 유지
    rts
r1_7198:
    sec                             ; 1:7199 jp set_vx                          왼쪽 한계를 넘음: 오른쪽으로 (+DE)
    jmp z_set_vx

; 오른쪽 한계: 속도의 부호를 뒤집어 왼쪽으로 보낸다.
z_L_719C:
    jsr z_neg_de                    ; 1:719C call neg_de                        DE의 부호를 바꿈
    jmp z_set_vx                    ; 1:719F jp set_vx                          왼쪽으로 가는 속도

; ---- autospawn_update   원본 1:71AD  (원본 파일 31ADh)
; 지역 구간마다 정해진 비트에 따라 적 무리를 주기적으로 내보낸다(자동 출현).
; 호출: object_a_spawners에서 매 틱. g_autospawn_delay가 남아 있는 동안과 보스 구역(지역 18 이상)에서는 쉰다.
; 뱅크 9의 tbl_autospawn_mask가 지역별 6바이트 표를 가리킨다. 한 바이트가 스크롤 위치 32행 구간 하나를 맡는다.
; 비트와 적 타입: bit0 = 01h, bit1 = 09h, bit2 = 0Eh, bit3 = 12h, bit4 = 13h, bit5 = 14h.
z_autospawn_update:
    ldx #<g_autospawn_delay         ; 1:71AD ld hl,g_autospawn_delay            새 게임 때 B4h에서 시작하는 대기
    stx zL0
    ldx #>g_autospawn_delay
    stx zH0
    lda (zHL0)                      ; 1:71B0 ld a,(hl)                          남은 대기 시간
                                    ; 1:71B1 and a
    beq z_L_71B6                    ; 1:71B2 jr z,L_71B6                        대기가 끝났으면 진행
    lda (zHL0)                      ; 1:71B4 dec (hl)                           대기 1 감소
    dec a
    sta (zHL0)
    rts                             ; 1:71B5 ret                                기다리는 동안은 출현 없음

; 둘째 카운터도 줄이지만 결과로 분기하지 않는다. 출현에는 영향이 없다.
z_L_71B6:
    ldx #<g_unused_d43c             ; 1:71B6 ld hl,g_unused_d43c                새 게임 때 FFh에서 시작
    stx zL0
    ldx #>g_unused_d43c
    stx zH0
    lda (zHL0)                      ; 1:71B9 ld a,(hl)                          0이면 줄이지 않음
                                    ; 1:71BA and a
    beq z_L_71BE                    ; 1:71BB jr z,L_71BE                        0이어도 아니어도 아래로 이어짐
    lda (zHL0)                      ; 1:71BD dec (hl)                           줄이기만 함
    dec a
    sta (zHL0)
z_L_71BE:
    lda g_area                      ; 1:71BE ld a,(g_area)                      지역 번호
    cmp #$12                        ; 1:71C1 cp 012h                            18 이상 = 보스 구역
    bcc r1_71C3                     ; 1:71C3 ret nc                             보스 구역에는 자동 출현이 없음
    rts
r1_71C3:
    jsr z_autospawn_timers_reset_on_section ; 1:71C4 call autospawn_timers_reset_on_section 32행 구간이 새로 시작되면 타이머 6개를 초기화
                                    ; 1:71C7 ld a,009h                          자동 출현 표가 있는 뱅크 9
                                    ; 1:71C9 call set_bank_A000                 A000h 창에 뱅크 9
    lda g_area                      ; 1:71CC ld a,(g_area)                      지역 번호 = 표 색인 (0부터)
    ldx #<(d_tbl_autospawn_mask)    ; 1:71CF ld de,tbl_autospawn_mask           뱅크 9의 지역별 주소표
    stx zE0
    ldx #>(d_tbl_autospawn_mask)
    stx zD0
    jsr z_read_word_table_de        ; 1:71D2 call read_word_table_de            DE = 이 지역의 6바이트 표
    lda g_scroll_pos                ; 1:71D5 ld a,(g_scroll_pos)                위치의 하위 바이트 (0~191)
    cmp #$80                        ; 1:71D8 rlca                               세 번 돌려 상위 3비트를 아래로
    rol a
    cmp #$80                        ; 1:71D9 rlca
    rol a
    cmp #$80                        ; 1:71DA rlca
    rol a
    and #$07                        ; 1:71DB and 007h                           위치 / 32 = 구간 번호 0~5
    jsr z_add_de_a                  ; 1:71DD call add_de_a                      DE = 구간의 바이트 주소
    lda (zDE0)                      ; 1:71E0 ld a,(de)                          이 구간의 출현 비트
    sta zC0                         ; 1:71E1 ld c,a                             뱅크를 바꾸는 동안 보관
                                    ; 1:71E2 ld a,003h                          기본 뱅크 3으로 되돌림
                                    ; 1:71E4 call set_bank_A000
    lda zC0                         ; 1:71E7 ld a,c
    ror a                           ; 1:71E8 rra                                bit0을 캐리로
    pha                             ; 1:71E9 push af                            나머지 비트를 보관
    php
    bcc r1_71EA                     ; 1:71EA call c,autospawn_type01            bit0: 타입 01h 무리
    jsr z_autospawn_type01
r1_71EA:
    ply                             ; 1:71ED pop af
    pla
    phy
    plp
    ror a                           ; 1:71EE rra                                bit1을 캐리로
    pha                             ; 1:71EF push af
    php
    bcc r1_71F0                     ; 1:71F0 call c,autospawn_type09            bit1: 타입 09h 무리
    jsr z_autospawn_type09
r1_71F0:
    ply                             ; 1:71F3 pop af
    pla
    phy
    plp
    ror a                           ; 1:71F4 rra                                bit2를 캐리로
    pha                             ; 1:71F5 push af
    php
    bcc r1_71F6                     ; 1:71F6 call c,autospawn_type0E            bit2: 타입 0Eh 무리
    jsr z_autospawn_type0E
r1_71F6:
    ply                             ; 1:71F9 pop af
    pla
    phy
    plp
    ror a                           ; 1:71FA rra                                bit3을 캐리로
    pha                             ; 1:71FB push af
    php
    bcc r1_71FC                     ; 1:71FC call c,autospawn_type12            bit3: 타입 12h 무리
    jsr z_autospawn_type12
r1_71FC:
    ply                             ; 1:71FF pop af
    pla
    phy
    plp
    ror a                           ; 1:7200 rra                                bit4를 캐리로
    pha                             ; 1:7201 push af
    php
    bcc r1_7202                     ; 1:7202 call c,autospawn_type13            bit4: 타입 13h 무리
    jsr z_autospawn_type13
r1_7202:
    ply                             ; 1:7205 pop af
    pla
    phy
    plp
    ror a                           ; 1:7206 rra                                bit5를 캐리로
    bcs z_L_727C                    ; 1:7207 jr c,L_727C                        bit5: 타입 14h 무리
    rts                             ; 1:7209 ret

; bit5: 타입 14h 4마리를 내보내고 사운드 19h를 요청한다. 71ADh에서 점프해 온다.
z_L_727C:
    ldx #<g_autospawn_timer5        ; 1:727C ld hl,g_autospawn_timer5           이 무리의 간격 타이머
    stx zL0
    ldx #>g_autospawn_timer5
    stx zH0
    ldx #<(d_autospawn_rec_14)      ; 1:727F ld de,autospawn_rec_14             타입 14h 출현 기록
    stx zE0
    ldx #>(d_autospawn_rec_14)
    stx zD0
    ldx #$40                        ; 1:7282 ld c,040h                          간격 기본값 64틱
    stx zC0
    jsr z_autospawn_tick_alloc_slot ; 1:7284 call autospawn_tick_alloc_slot     때가 되면 편대 슬롯에 기록을 복사
    beq r1_7287                     ; 1:7287 ret nz                             아직이거나 빈 슬롯이 없음
    rts
r1_7287:
    lda #$19                        ; 1:7288 ld a,019h                          출현과 함께 내는 사운드 19h
    jmp sound_request_filtered      ; 1:728A jp sound_request_filtered

; ---- autospawn_type01   원본 1:720A  (원본 파일 320Ah)
; bit0: 타입 01h 4마리를 내보낸다. X는 플레이어의 반대쪽(30h 또는 D0h)이다.
; 무리 번호(0~3)를 편대 슬롯의 인자에 넣고 g_group_left에 마릿수를 적는다.
; 남은 수를 줄이는 697Eh 코드는 무리 번호 0만 다룬다. 다른 번호의 무리는 전멸 아이템이 나오지 않는다.
z_autospawn_type01:
    ldx #<g_autospawn_timer0        ; 1:720A ld hl,g_autospawn_timer0           이 무리의 간격 타이머
    stx zL0
    ldx #>g_autospawn_timer0
    stx zH0
    ldx #<(d_autospawn_rec_01)      ; 1:720D ld de,autospawn_rec_01             타입 01h 출현 기록
    stx zE0
    ldx #>(d_autospawn_rec_01)
    stx zD0

; 타입 01h와 0Eh가 함께 쓰는 부분. 입력: HL = 타이머, DE = 7바이트 기록.
z_L_7210:
    ldx zE0                         ; 1:7210 ld (g_scratch),de                  기록 주소를 보관 (뒤에서 마릿수를 읽음)
    stx g_scratch
    ldx zD0
    stx g_scratch+1
    ldx #$64                        ; 1:7214 ld c,064h                          간격 기본값 100틱
    stx zC0
    jsr z_autospawn_tick_alloc_slot ; 1:7216 call autospawn_tick_alloc_slot     때가 되면 편대 슬롯에 기록을 복사
    beq r1_7219                     ; 1:7219 ret nz                             아직이거나 빈 슬롯이 없음
    rts
r1_7219:
    lda g_player_x                  ; 1:721A ld a,(g_player_x)                  플레이어가 어느 쪽에 있는지 검사
    cmp #$80                        ; 1:721D cp 080h                            화면 가운데 80h
    lda #$30                        ; 1:721F ld a,030h                          왼쪽에서 출현 (LD라서 캐리는 유지됨)
    bcs z_L_7225                    ; 1:7221 jr nc,L_7225                       플레이어가 오른쪽 절반이면 왼쪽을 사용
    lda #$D0                        ; 1:7223 ld a,0d0h                          플레이어가 왼쪽 절반이면 오른쪽에서 출현
z_L_7225:
    sta (zDE0)                      ; 1:7225 ld (de),a                          슬롯 +5 = 출현 X
    ldx #<g_group_no                ; 1:7226 ld hl,g_group_no                   무리 번호 카운터
    stx zL0
    ldx #>g_group_no
    stx zH0
    lda (zHL0)                      ; 1:7229 ld a,(hl)
    sax                             ; 1:722A inc (hl)                           다음 무리를 위해 증가
    lda (zHL0)
    inc a
    sta (zHL0)
    sax
    and #$03                        ; 1:722B and 003h                           무리 번호 0~3
    inc zE0                         ; 1:722D inc de                             슬롯 +6으로
    bne m1_722D
    inc zD0
m1_722D:
    sta (zDE0)                      ; 1:722E ld (de),a                          슬롯 +6 = 인자 (객체의 +15h가 됨)
    ldx #<g_group_left              ; 1:722F ld hl,g_group_left                 무리별 남은 수 배열
    stx zL0
    ldx #>g_group_left
    stx zH0
    jsr z_add_hl_a                  ; 1:7232 call add_hl_a                      이 무리의 칸
    ldx g_scratch                   ; 1:7235 ld de,(g_scratch)                  보관한 기록 주소
    stx zE0
    ldx g_scratch+1
    stx zD0
    lda (zDE0)                      ; 1:7239 ld a,(de)                          기록의 첫 바이트 = 마릿수
    sta (zHL0)                      ; 1:723A ld (hl),a                          남은 수를 마릿수로 초기화
    rts                             ; 1:723B ret

; ---- autospawn_type09   원본 1:723C  (원본 파일 323Ch)
; bit1: 타입 09h 4마리를 내보낸다. X는 tbl_autospawn_x에서 차례로 고른다.
z_autospawn_type09:
    ldx #<g_autospawn_timer1        ; 1:723C ld hl,g_autospawn_timer1           이 무리의 간격 타이머
    stx zL0
    ldx #>g_autospawn_timer1
    stx zH0
    ldx #<(d_autospawn_rec_09)      ; 1:723F ld de,autospawn_rec_09             타입 09h 출현 기록
    stx zE0
    ldx #>(d_autospawn_rec_09)
    stx zD0
    ldx #$F0                        ; 1:7242 ld c,0f0h                          간격 기본값 240틱
    stx zC0
    jsr z_autospawn_tick_alloc_slot ; 1:7244 call autospawn_tick_alloc_slot     때가 되면 편대 슬롯에 기록을 복사
    beq r1_7247                     ; 1:7247 ret nz                             아직이거나 빈 슬롯이 없음
    rts
r1_7247:
    ldx #<g_autospawn_x_idx1        ; 1:7248 ld hl,g_autospawn_x_idx1           이 무리의 X 순환 색인
    stx zL0
    ldx #>g_autospawn_x_idx1
    stx zH0

; X 순환 색인을 먼저 1 늘리고 그 값으로 X를 고른다. 입력: HL = 색인 주소, DE = 슬롯 +5. 타입 13h도 쓴다.
z_L_724B:
    lda (zHL0)                      ; 1:724B inc (hl)                           늘린 다음에 쓰므로 처음 값은 색인 1
    inc a
    sta (zHL0)
    lda (zHL0)                      ; 1:724C ld a,(hl)
    and #$03                        ; 1:724D and 003h                           색인 0~3
    ldx #<(d_tbl_autospawn_x)       ; 1:724F ld hl,tbl_autospawn_x              출현 X 네 가지
    stx zL0
    ldx #>(d_tbl_autospawn_x)
    stx zH0
    jsr z_add_hl_a                  ; 1:7252 call add_hl_a
    lda (zHL0)                      ; 1:7255 ld a,(hl)                          고른 X
    sta (zDE0)                      ; 1:7256 ld (de),a                          슬롯 +5 = 출현 X
    rts                             ; 1:7257 ret

; ---- autospawn_type0E   원본 1:7258  (원본 파일 3258h)
; bit2: 타입 0Eh 4마리를 내보낸다. X와 무리 번호는 타입 01h와 같은 코드(7210h)로 정한다.
z_autospawn_type0E:
    ldx #<g_autospawn_timer2        ; 1:7258 ld hl,g_autospawn_timer2           이 무리의 간격 타이머
    stx zL0
    ldx #>g_autospawn_timer2
    stx zH0
    ldx #<(d_autospawn_rec_0E)      ; 1:725B ld de,autospawn_rec_0E             타입 0Eh 출현 기록
    stx zE0
    ldx #>(d_autospawn_rec_0E)
    stx zD0
    jmp z_L_7210                    ; 1:725E jr L_7210                          X와 무리 번호 처리는 공용

; ---- autospawn_type12   원본 1:7260  (원본 파일 3260h)
; bit3: 타입 12h 5마리를 내보낸다. 슬롯의 X는 0 그대로이며 타입 12h의 초기화가 X를 정한다.
z_autospawn_type12:
    ldx #<g_autospawn_timer3        ; 1:7260 ld hl,g_autospawn_timer3           이 무리의 간격 타이머
    stx zL0
    ldx #>g_autospawn_timer3
    stx zH0
    ldx #<(d_autospawn_rec_12)      ; 1:7263 ld de,autospawn_rec_12             타입 12h 출현 기록
    stx zE0
    ldx #>(d_autospawn_rec_12)
    stx zD0
    ldx #$40                        ; 1:7266 ld c,040h                          간격 기본값 64틱
    stx zC0
    bra z_autospawn_tick_alloc_slot ; 1:7268 jr autospawn_tick_alloc_slot       더 할 일이 없으므로 그대로 넘어감

; ---- autospawn_tick_alloc_slot   원본 1:728D  (원본 파일 328Dh)
; 자동 출현 타이머를 줄이고, 0이 되면 7바이트 기록을 빈 편대 슬롯에 복사한다.
; 입력: HL = 타이머, C = 간격 기본값, DE = 기록. 다음 간격 = C - 2 x 랭크.
; 출력: Z = 복사함(DE = 슬롯 +5), NZ = 아직이거나 빈 슬롯 없음. 파괴: A, BC, DE, HL
; 빈 슬롯이 없어도 타이머는 이미 다시 채워졌으므로 그 회차는 그냥 건너뛴다.
z_autospawn_tick_alloc_slot:
    lda (zHL0)                      ; 1:728D dec (hl)                           남은 간격 1 감소
    dec a
    sta (zHL0)
    beq r1_728E                     ; 1:728E ret nz                             아직 때가 아님
    rts
r1_728E:
    lda g_rank                      ; 1:728F ld a,(g_rank)                      난이도 랭크
    asl a                           ; 1:7292 add a,a                            랭크 x 2
    sec                             ; 1:7293 sub c                              2 x 랭크 - 간격 기본값
    sbc zC0
    eor #$FF                        ; 1:7294 neg                                부호를 바꿔 C - 2 x 랭크
    inc a
    sta (zHL0)                      ; 1:7296 ld (hl),a                          랭크가 높을수록 자주 나옴
    ldx zD0                         ; 1:7297 push de
    phx
    ldx zE0
    phx
    jsr z_formation_find_free_slot  ; 1:7298 call formation_find_free_slot      Z이면 HL = 빈 편대 슬롯 (10칸)
    php                             ; 1:729B pop de
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
    beq r1_729C                     ; 1:729C ret nz                             빈 슬롯이 없음 (NZ로 복귀)
    rts
r1_729C:
    ldx zL0                         ; 1:729D ex de,hl                           HL = 기록, DE = 슬롯
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    ldx #<$0007                     ; 1:729E ld bc,00007h                       기록 한 개의 길이
    stx zC0
    stz zB0
    jsr n_ldir0                     ; 1:72A1 ldir                               마릿수, 타이머, 간격, 타입, Y, X, 인자 복사
    ldx zE0                         ; 1:72A3 dec de                             DE = 슬롯 +7에서 +5(X)로 되돌림
    bne m1_72A3
    dec zD0
m1_72A3:
    dec zE0
    ldx zE0                         ; 1:72A4 dec de
    bne m1_72A4
    dec zD0
m1_72A4:
    dec zE0
    lda #$00                        ; 1:72A5 xor a                              Z = 성공
    rts                             ; 1:72A6 ret

; ---- autospawn_type13   원본 1:726A  (원본 파일 326Ah)
; bit4: 타입 13h 5마리를 내보낸다. X는 g_autospawn_x_idx2로 차례로 고른다.
z_autospawn_type13:
    ldx #<g_autospawn_timer4        ; 1:726A ld hl,g_autospawn_timer4           이 무리의 간격 타이머
    stx zL0
    ldx #>g_autospawn_timer4
    stx zH0
    ldx #<(d_autospawn_rec_13)      ; 1:726D ld de,autospawn_rec_13             타입 13h 출현 기록
    stx zE0
    ldx #>(d_autospawn_rec_13)
    stx zD0
    ldx #$40                        ; 1:7270 ld c,040h                          간격 기본값 64틱
    stx zC0
    jsr z_autospawn_tick_alloc_slot ; 1:7272 call autospawn_tick_alloc_slot     때가 되면 편대 슬롯에 기록을 복사
    beq r1_7275                     ; 1:7275 ret nz                             아직이거나 빈 슬롯이 없음
    rts
r1_7275:
    ldx #<g_autospawn_x_idx2        ; 1:7276 ld hl,g_autospawn_x_idx2           타입 13h의 초기화(뱅크 3)도 늘리는 색인
    stx zL0
    ldx #>g_autospawn_x_idx2
    stx zH0
    jmp z_L_724B                    ; 1:7279 jp L_724B                          X를 골라 슬롯에 넣음

; ---- autospawn_timers_reset_on_section   원본 1:72A7  (원본 파일 32A7h)
; 새 타일 행이 나온 틱이고 스크롤 위치가 32의 배수이면 자동 출현 타이머를 초기화한다.
; 조건이 맞으면 autospawn_timers_reset으로 이어진다.
z_autospawn_timers_reset_on_section:
    lda g_new_row_flag              ; 1:72A7 ld a,(g_new_row_flag)              새 행이 만들어진 틱에만 1
    dec a                           ; 1:72AA dec a                              1이면 Z
    beq r1_72AB                     ; 1:72AB ret nz                             새 행이 아님
    rts
r1_72AB:
    lda g_scroll_pos                ; 1:72AC ld a,(g_scroll_pos)                스크롤 위치의 하위 바이트
    and #$1F                        ; 1:72AF and 01fh                           32행 구간의 시작인지 검사
    beq r1_72B1                     ; 1:72B1 ret nz                             구간 중간이면 그대로 둠
    rts
r1_72B1:

; ---- autospawn_timers_reset   원본 1:72B2  (원본 파일 32B2h)
; 자동 출현 타이머 6개(D430h~D435h)를 모두 20h로 맞춘다.
; 호출: 뱅크 0 5DD4h(지역을 불러오기 전 화면 지우기). 앞 루틴에서도 이어진다. 파괴: B, HL
z_autospawn_timers_reset:
    ldx #<g_autospawn_timer0        ; 1:72B2 ld hl,g_autospawn_timer0           타이머 6개의 첫 주소
    stx zL0
    ldx #>g_autospawn_timer0
    stx zH0
    ldx #$06                        ; 1:72B5 ld b,006h                          타이머 개수
    stx zB0
z_L_72B7:
    lda #$20                        ; 1:72B7 ld (hl),020h                       32틱 뒤에 첫 출현
    sta (zHL0)
    inc zL0                         ; 1:72B9 inc hl
    bne m1_72B9
    inc zH0
m1_72B9:
    dec zB0                         ; 1:72BA djnz L_72B7                        여섯 개를 모두 채움
    bne z_L_72B7
    rts                             ; 1:72BC ret

; ---- spawn_update   원본 1:72EB  (원본 파일 32EBh)
; 객체 B의 생성을 매 틱 처리한다. 따로 요청이 있으면 그것을, 없으면 배치 목록을 본다.
; 호출: play_update(뱅크 0 5C78h). g_objB_request_kind에 0이 아닌 값을 쓰는 코드는 ROM에서 찾지 못했다.
z_spawn_update:
    lda g_objB_request_kind         ; 1:72EB ld a,(g_objB_request_kind)         직접 생성 요청의 종류
                                    ; 1:72EE or a
    beq z_spawn_check_new_row       ; 1:72EF jr z,spawn_check_new_row           요청이 없으면 배치 목록 처리
    sta g_spawn_kind                ; 1:72F1 ld (g_spawn_kind),a                만들 종류
    lda g_objB_request_param        ; 1:72F4 ld a,(g_objB_request_param)        요청의 인자
    sta g_spawn_param               ; 1:72F7 ld (g_spawn_param),a               초기화 루틴이 읽는 인자
    stz zL0                         ; 1:72FA ld hl,00000h                       종류와 인자를 함께 지움
    stz zH0
    ldx zL0                         ; 1:72FD ld (g_objB_request_kind),hl        요청을 처리한 것으로 표시
    stx g_objB_request_kind
    ldx zH0
    stx g_objB_request_kind+1
    lda g_spawn_kind                ; 1:7300 ld a,(g_spawn_kind)
    jmp z_spawn_obj_b_by_kind       ; 1:7303 jp spawn_obj_b_by_kind             요청한 종류를 바로 생성

; ---- spawn_check_new_row   원본 1:7306  (원본 파일 3306h)
; 새 타일 행이 나온 틱에만 배치 목록을 확인한다.
; 현재 위치를 BC에, 다음 항목의 주소를 HL에 넣고 spawn_replay_at_pos로 이어진다.
z_spawn_check_new_row:
    lda g_new_row_flag              ; 1:7306 ld a,(g_new_row_flag)              새 행이 만들어진 틱인지 검사
                                    ; 1:7309 or a
    bne r1_730A                     ; 1:730A ret z                              새 행이 아니면 할 일이 없음
    rts
r1_730A:
                                    ; 1:730B call debug_draw_scroll_pos         디버그 표시가 켜져 있으면 위치를 그림
    ldx g_scroll_pos                ; 1:730E ld bc,(g_scroll_pos)               BC = 현재 스크롤 위치
    stx zC0
    ldx g_scroll_pos+1
    stx zB0
    lda g_spawn_index               ; 1:7312 ld a,(g_spawn_index)               다음에 볼 항목 번호
    sta zL0                         ; 1:7315 ld l,a
    stz zH0                         ; 1:7316 ld h,000h                          HL = 번호 (16비트)
    sta zE0                         ; 1:7318 ld e,a                             DE = 번호
    ldx zH0                         ; 1:7319 ld d,h
    stx zD0
    asl zL0                         ; 1:731A add hl,hl                          번호 x 2
    rol zH0
    clc                             ; 1:731B add hl,de                          번호 x 3 (항목이 3바이트)
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx g_spawn_list                ; 1:731C ld de,(g_spawn_list)               이 지역의 배치 목록 (뱅크 9)
    stx zE0
    ldx g_spawn_list+1
    stx zD0
    clc                             ; 1:7320 add hl,de                          HL = 다음 항목의 주소
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0

; ---- spawn_replay_at_pos   원본 1:7321  (원본 파일 3321h)
; 배치 목록에서 현재 위치와 같은 항목을 모두 생성하고, 이미 지난 항목은 건너뛴다.
; 입력: HL = 항목 주소(뱅크 9), BC = 스크롤 위치. 처리한 항목마다 g_spawn_index를 1 늘린다.
; 항목 3바이트: 워드(bit0~8 = 위치, bit10~15 = 종류), 인자. 목록 끝 FFFFh는 위치 1FFh로 비교되어 항상 멈춘다.
; 지역 0의 넷째 항목(종류 0, 위치 1)은 앞의 위치 26h보다 작아서 늘 건너뛰므로 만들어지지 않는다.
z_spawn_replay_at_pos:
                                    ; 1:7321 ld a,009h                          배치 목록이 있는 뱅크 9
                                    ; 1:7323 call set_bank_A000
    lda (zHL0)                      ; 1:7326 ld e,(hl)                          위치의 하위 8비트
    sta zE0
    inc zL0                         ; 1:7327 inc hl
    bne m1_7327
    inc zH0
m1_7327:
    lda (zHL0)                      ; 1:7328 ld d,(hl)                          bit0 = 위치 bit8, bit2~7 = 종류
    sta zD0
    inc zL0                         ; 1:7329 inc hl
    bne m1_7329
    inc zH0
m1_7329:
    lda (zHL0)                      ; 1:732A ld a,(hl)                          항목의 인자
    sta g_spawn_param               ; 1:732B ld (g_spawn_param),a               비교 결과와 관계없이 미리 저장
    inc zL0                         ; 1:732E inc hl
    bne m1_732E
    inc zH0
m1_732E:
                                    ; 1:732F ld a,003h                          기본 뱅크 3으로 되돌림
                                    ; 1:7331 call set_bank_A000
    jsr z_spawn_entry_compare_pos   ; 1:7334 call spawn_entry_compare_pos       항목 위치와 현재 위치를 비교
    bcs z_L_7341                    ; 1:7337 jr c,L_7341                        캐리: 이미 지난 항목이므로 건너뜀
    beq r1_7339                     ; 1:7339 ret nz                             아직 앞에 있는 항목이면 끝
    rts
r1_7339:
    ldx zB0                         ; 1:733A push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 1:733B push hl
    phx
    ldx zL0
    phx
    jsr z_spawn_object              ; 1:733C call spawn_object                  위치가 같으면 생성
    plx                             ; 1:733F pop hl
    stx zL0
    plx
    stx zH0
    plx                             ; 1:7340 pop bc
    stx zC0
    plx
    stx zB0

; 다음 항목으로 넘어간다. HL을 보존하려고 보조 레지스터로 색인을 늘린다.
z_L_7341:
                                    ; 1:7341 exx                                HL(다음 항목 주소)을 지킴
    ldx #<g_spawn_index             ; 1:7342 ld hl,g_spawn_index
    stx zL1
    ldx #>g_spawn_index
    stx zH1
    lda (zHL1)                      ; 1:7345 inc (hl)                           처리한 항목 수 1 증가
    inc a
    sta (zHL1)
                                    ; 1:7346 exx
    bra z_spawn_replay_at_pos       ; 1:7347 jr spawn_replay_at_pos             같은 위치의 항목이 더 있는지 확인

; ---- spawn_obj_b_by_kind   원본 1:735F  (원본 파일 335Fh)
; 종류에 맞는 빈 칸을 찾아 IX로 잡고 종류별 초기화 루틴으로 점프한다.
; 입력: A = 종류(칸 선택용), g_spawn_kind = 종류(분기용), g_spawn_param = 인자. 출력: IX = 새 객체 B
; 종류 6~1Fh는 0~5번 칸, 1~5는 6·7번 칸을 쓴다. 빈 칸이 없으면 아무것도 만들지 않는다.
z_spawn_obj_b_by_kind:
    cmp #$20                        ; 1:735F cp 020h                            표에 있는 범위(1Fh 이하)인지 검사
    bcs z_L_73BD                    ; 1:7361 jp nc,L_73BD                       20h 이상: 표를 쓰지 않는 경로
    cmp #$06                        ; 1:7364 cp 006h                            6보다 작은지 검사
    bcc z_L_7450                    ; 1:7366 jp c,L_7450                        종류 1~5: 6·7번 칸에서 찾음
    jsr z_obj_b_find_free_slot      ; 1:7369 call obj_b_find_free_slot          0~5번 칸에서 빈 칸을 찾음
    beq r1_736C                     ; 1:736C ret nz                             빈 칸이 없음
    rts
r1_736C:
    ldx zH0                         ; 1:736D push hl                            IX = 새 객체
    phx
    ldx zL0
    phx
    plx                             ; 1:736E pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$40                        ; 1:7370 ld (ix+040h),b                     +40h = 남은 칸 수 (6~1). 갱신 때 칸 번호로 다시 씀
    lda zB0
    sta (zIX),y

; 그림 부품을 비우고 종류별 초기화로 간다. HL = 객체의 시작 주소.
z_L_7373:
    smb5 zL0                        ; 1:7373 set 5,l                            객체 +20h = 첫 부품
    cla                             ; 1:7375 xor a
    sta (zHL0)                      ; 1:7376 ld (hl),a                          부품 종류 0 = 부품 없음
    lda g_spawn_kind                ; 1:7377 ld a,(g_spawn_kind)                만들 종류
    dec a                           ; 1:737A dec a                              표는 종류 1부터 시작
    asl a                           ; 1:737B call jump_inline_table             바로 뒤의 주소표로 점프 (돌아오지 않음)
    tax
    jmp (t_1_737B,x)

; 종류 20h 이상일 때의 경로. 빈 칸을 찾지만 결과 HL을 IX로 옮기지 않아 호출자의 IX가 가리키는 곳을 초기화한다.
; 배치 목록에는 이런 종류가 없어 실제로 오는 경우를 찾지 못했다.
z_L_73BD:
    jsr z_obj_b_find_free_slot      ; 1:73BD call obj_b_find_free_slot          찾은 결과(HL, Z)를 쓰지 않음
    jmp z_obj_b_init_slot           ; 1:73C0 jp obj_b_init_slot                 IX가 가리키는 칸을 초기화

; 종류 1~5의 생성: 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다. 735Fh에서 온다.
; 종류 0이 오면 표 색인이 FFh가 되어 코드 바이트를 주소로 읽지만, 실제로 오는 배치 항목은 없다.
z_L_7450:
    jsr z_obj_b_find_free_slot_d300 ; 1:7450 call obj_b_find_free_slot_d300     6·7번 칸에서 빈 칸을 찾음
    beq r1_7453                     ; 1:7453 ret nz                             빈 칸이 없음
    rts
r1_7453:
    ldx zH0                         ; 1:7454 push hl                            IX = 새 객체
    phx
    ldx zL0
    phx
    plx                             ; 1:7455 pop ix
    stx zIX
    plx
    stx zIX+1
    ldy #$40                        ; 1:7457 ld (ix+040h),b                     +40h = 남은 칸 수 (2~1)
    lda zB0
    sta (zIX),y
    bra z_L_7373                    ; 1:745A jp L_7373                          부품을 비우고 초기화로

; ---- spawn_object   원본 1:7350  (원본 파일 3350h)
; 배치 항목의 상위 바이트에서 종류를 꺼내 객체 B를 만든다.
; 입력: D = 항목 워드의 상위 바이트. spawn_obj_b_by_kind로 이어진다.
z_spawn_object:
    lda g_spawn_index               ; 1:7350 ld a,(g_spawn_index)               처리 중인 항목 번호
    sta g_unused_cb4c               ; 1:7353 ld (g_unused_cb4c),a               기록만 함 (읽는 코드를 찾지 못함)
                                    ; 1:7356 dec hl                             HL은 뒤에서 덮어쓰이므로 효과 없음
    lda zD0                         ; 1:7357 ld a,d                             bit2~7에 종류가 있음
    lsr a                           ; 1:7358 rrca                               두 번 돌려 종류를 하위 비트로
    lsr a                           ; 1:7359 rrca
    and #$3F                        ; 1:735A and 03fh                           종류 0~63
    sta g_spawn_kind                ; 1:735C ld (g_spawn_kind),a                초기화 분기에서 쓸 종류
    bra z_spawn_obj_b_by_kind

; z_item_spawn_x = 원본 1:73E1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_spawn_x:
    sta zC1                         ; 1:73E1 ld c,a                             C = 아이템 번호
    ldx zD1                         ; 1:73E2 push de
    phx
    ldx zE1
    phx
    ldx zB1                         ; 1:73E3 push bc
    phx
    ldx zC1
    phx
    jsr z_item_check_limit_x        ; 1:73E4 call item_check_limit              캐리 = 보유 수가 한도보다 적음
    plx                             ; 1:73E7 pop bc
    stx zC1
    plx
    plx                             ; 1:73E8 pop de
    stx zE1
    plx
    stx zD1
    lda zC1                         ; 1:73E9 ld a,c                             A = 아이템 번호 (LD라서 캐리는 유지됨)
    bcc z_spawn_score_popup_x       ; 1:73EA jr nc,spawn_score_popup            한도에 도달함: 점수 표시로
    ldx zIX+1                       ; 1:73EC push ix
    phx
    ldx zIX
    phx
    jsr z_item_spawn_kind_x         ; 1:73EE call item_spawn_kind               번호에 맞는 방법으로 생성
    plx                             ; 1:73F1 pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 1:73F3 ret

; z_spawn_score_popup_x = 원본 1:73F4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_spawn_score_popup_x:
    ldx #$2F                        ; 1:73F4 ld c,02fh                          객체 A 타입 2Fh
    stx zC1
    ldx zIX+1                       ; 1:73F6 push ix
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc_x          ; 1:73F8 call object_a_alloc                빈 객체 A 칸이 없으면 만들지 않음
    plx                             ; 1:73FB pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 1:73FD ret

; ---- item_spawn_kind   원본 1:73FE  (원본 파일 33FEh)
; 아이템 번호에 따라 객체 A 또는 배경에 그리는 타일 아이템을 만든다.
; 입력: A = 아이템 번호, D = X, E = Y, IX = 내놓는 객체. 깃털(6, 8)은 스프라이트 객체이고 나머지는 타일이다.
z_item_spawn_kind:
    cmp #$06                        ; 1:73FE cp 006h                            6 = 큰 깃털(자원 +10)인지 검사
    bne z_L_7407                    ; 1:7400 jr nz,L_7407
    ldx #$2D                        ; 1:7402 ld c,02dh                          객체 A 타입 2Dh
    stx zC0
    jmp z_object_a_alloc            ; 1:7404 jp object_a_alloc                  큰 깃털 객체 생성
z_L_7407:
    cmp #$08                        ; 1:7407 cp 008h                            8 = 깃털(자원 +1)인지 검사
    php                             ; 1:7409 ld c,02eh                          객체 A 타입 2Eh (LD라서 Z는 유지됨)
    ldx #$2E
    stx zC0
    plp
    bne *+5                         ; 1:740B jp z,object_a_alloc                깃털 객체 생성
    jmp z_object_a_alloc
    ldx zD0                         ; 1:740E push de
    phx
    ldx zE0
    phx
    pha                             ; 1:740F push af                            아이템 번호를 보관
    php
    jsr z_item_spawn_tile_check     ; 1:7410 call item_spawn_tile_check         놓을 자리의 타일을 검사
    php                             ; 1:7413 pop bc                             B = 아이템 번호 (Z는 유지됨)
    ply
    plx
    stx zC0
    plx
    stx zB0
    phy
    plp
    php                             ; 1:7414 pop de
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
    bne r1_7415                     ; 1:7415 ret z                              놓을 수 없는 자리면 포기
    rts
r1_7415:
    ldx zB0                         ; 1:7416 push bc
    phx
    ldx zC0
    phx
    ldx zD0                         ; 1:7417 push de
    phx
    ldx zE0
    phx
    jsr z_item_find_free_slot       ; 1:7418 call item_find_free_slot           빈 아이템 칸을 찾음
    php                             ; 1:741B pop de
    ply
    plx
    stx zE0
    plx
    stx zD0
    phy
    plp
    php                             ; 1:741C pop bc
    ply
    plx
    stx zC0
    plx
    stx zB0
    phy
    plp
    beq r1_741D                     ; 1:741D ret nz                             빈 칸이 없음 (16개 모두 사용 중)
    rts
r1_741D:
    lda #$01                        ; 1:741E ld (hl),001h                       +0 = 상태 1 (배경 저장 단계)
    sta (zHL0)
    inc zL0                         ; 1:7420 inc l
    lda zB0                         ; 1:7421 ld (hl),b                          +1 = 아이템 번호
    sta (zHL0)
    inc zL0                         ; 1:7422 inc l
    lda g_vscroll_px                ; 1:7423 ld a,(g_vscroll_px)                세로 스크롤 값
    and #$0F                        ; 1:7426 and 00fh                           16픽셀 안에서의 어긋남
    sta zC0                         ; 1:7428 ld c,a
    clc                             ; 1:7429 add a,e                            지도 기준의 Y로 바꿈
    adc zE0
    and #$F8                        ; 1:742A and 0f8h                           8픽셀 타일 경계에 맞춤
    sec                             ; 1:742C sub c                              다시 화면 기준으로 되돌림
    sbc zC0
    sta (zHL0)                      ; 1:742D ld (hl),a                          +2 = Y 좌표
    inc zL0                         ; 1:742E inc l
    lda zD0                         ; 1:742F ld a,d
    and #$F8                        ; 1:7430 and 0f8h                           X도 8픽셀 경계에 맞춤
    sta (zHL0)                      ; 1:7432 ld (hl),a                          +3 = X 좌표
    rts                             ; 1:7433 ret

; z_item_spawn_kind_x = 원본 1:73FE (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_spawn_kind_x:
    cmp #$06                        ; 1:73FE cp 006h                            6 = 큰 깃털(자원 +10)인지 검사
    bne z_L_7407_x                  ; 1:7400 jr nz,L_7407
    ldx #$2D                        ; 1:7402 ld c,02dh                          객체 A 타입 2Dh
    stx zC1
    jmp z_object_a_alloc_x          ; 1:7404 jp object_a_alloc                  큰 깃털 객체 생성

; z_L_7407_x = 원본 1:7407 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7407_x:
    cmp #$08                        ; 1:7407 cp 008h                            8 = 깃털(자원 +1)인지 검사
    php                             ; 1:7409 ld c,02eh                          객체 A 타입 2Eh (LD라서 Z는 유지됨)
    ldx #$2E
    stx zC1
    plp
    bne *+5                         ; 1:740B jp z,object_a_alloc                깃털 객체 생성
    jmp z_object_a_alloc_x
    ldx zD1                         ; 1:740E push de
    phx
    ldx zE1
    phx
    pha                             ; 1:740F push af                            아이템 번호를 보관
    php
    jsr z_item_spawn_tile_check_x   ; 1:7410 call item_spawn_tile_check         놓을 자리의 타일을 검사
    php                             ; 1:7413 pop bc                             B = 아이템 번호 (Z는 유지됨)
    ply
    plx
    stx zC1
    plx
    stx zB1
    phy
    plp
    php                             ; 1:7414 pop de
    ply
    plx
    stx zE1
    plx
    stx zD1
    phy
    plp
    bne r1_7415_2                   ; 1:7415 ret z                              놓을 수 없는 자리면 포기
    rts
r1_7415_2:
    ldx zB1                         ; 1:7416 push bc
    phx
    ldx zC1
    phx
    ldx zD1                         ; 1:7417 push de
    phx
    ldx zE1
    phx
    jsr z_item_find_free_slot_x     ; 1:7418 call item_find_free_slot           빈 아이템 칸을 찾음
    php                             ; 1:741B pop de
    ply
    plx
    stx zE1
    plx
    stx zD1
    phy
    plp
    php                             ; 1:741C pop bc
    ply
    plx
    plx
    stx zB1
    phy
    plp
    beq r1_741D_2                   ; 1:741D ret nz                             빈 칸이 없음 (16개 모두 사용 중)
    rts
r1_741D_2:
    lda #$01                        ; 1:741E ld (hl),001h                       +0 = 상태 1 (배경 저장 단계)
    sta (zHL1)
    inc zL1                         ; 1:7420 inc l
    lda zB1                         ; 1:7421 ld (hl),b                          +1 = 아이템 번호
    sta (zHL1)
    inc zL1                         ; 1:7422 inc l
    lda g_vscroll_px                ; 1:7423 ld a,(g_vscroll_px)                세로 스크롤 값
    and #$0F                        ; 1:7426 and 00fh                           16픽셀 안에서의 어긋남
    sta zC1                         ; 1:7428 ld c,a
    clc                             ; 1:7429 add a,e                            지도 기준의 Y로 바꿈
    adc zE1
    and #$F8                        ; 1:742A and 0f8h                           8픽셀 타일 경계에 맞춤
    sec                             ; 1:742C sub c                              다시 화면 기준으로 되돌림
    sbc zC1
    sta (zHL1)                      ; 1:742D ld (hl),a                          +2 = Y 좌표
    inc zL1                         ; 1:742E inc l
    lda zD1                         ; 1:742F ld a,d
    and #$F8                        ; 1:7430 and 0f8h                           X도 8픽셀 경계에 맞춤
    sta (zHL1)                      ; 1:7432 ld (hl),a                          +3 = X 좌표
    rts                             ; 1:7433 ret

; ---- item_spawn_tile_check   원본 1:7434  (원본 파일 3434h)
; 아이템(16x16)이 덮을 타일 2x2칸 가운데 타일 0이 있으면 놓지 못하게 한다.
; 입력: IX = 내놓는 객체, D = X, E = Y. 출력: Z = 놓을 수 없음, NZ = 가능. 파괴: A, DE, HL
; IX가 객체 B(D000h~D3FFh)이면 검사하지 않고 허용한다.
z_item_spawn_tile_check:
    ldx zIX+1                       ; 1:7434 push ix                            IX의 상위 바이트를 A로 얻음
    phx
    ldx zIX
    phx
    ply                             ; 1:7436 pop af
    pla
; [이식] 객체 B 배열의 페이지 번호를 새 자리로 바꿨다.
;        원본 1:7437~7438: sub 0d0h
    sec                             ; 1:7437 sub hi(0D000h)
    sbc #>g_enemyB
    cmp #$04                        ; 1:7439 cp 004h                            D0h~D3h인지 검사
    bcs r1_743B                     ; 1:743B ret c                              객체 B가 내놓음: NZ로 복귀하여 허용
    rts
r1_743B:
    jsr z_screen_to_ring_addr       ; 1:743C call screen_to_ring_addr           HL = 그 자리의 배경 타일 (링 버퍼)
    cla                             ; 1:743F xor a
    cmp (zHL0)                      ; 1:7440 cp (hl)                            왼쪽 위 타일이 0인지 검사
    bne r1_7441                     ; 1:7441 ret z                              타일 0이면 거절
    rts
r1_7441:
    inc zL0                         ; 1:7442 inc hl                             오른쪽 위 타일
    bne m1_7442
    inc zH0
m1_7442:
    cmp (zHL0)                      ; 1:7443 cp (hl)
    bne r1_7444                     ; 1:7444 ret z
    rts
r1_7444:
    ldx #<$0020                     ; 1:7445 ld de,00020h                       링 버퍼의 한 행 = 20h
    stx zE0
    stz zD0
    clc                             ; 1:7448 add hl,de                          아래 행의 오른쪽 타일
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    rmb2 zH0                        ; 1:7449 res 2,h                            버퍼 끝(E400h)을 넘으면 처음으로 돌림
    cmp (zHL0)                      ; 1:744B cp (hl)                            오른쪽 아래 타일이 0인지 검사
    bne r1_744C                     ; 1:744C ret z
    rts
r1_744C:
    ldx zL0                         ; 1:744D dec hl                             왼쪽 아래 타일
    bne m1_744D
    dec zH0
m1_744D:
    dec zL0
    cmp (zHL0)                      ; 1:744E cp (hl)                            Z이면 거절
    rts                             ; 1:744F ret

; z_item_spawn_tile_check_x = 원본 1:7434 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_spawn_tile_check_x:
    ldx zIX+1                       ; 1:7434 push ix                            IX의 상위 바이트를 A로 얻음
    phx
    ldx zIX
    phx
    ply                             ; 1:7436 pop af
    pla
; [이식] 객체 B 배열의 페이지 번호를 새 자리로 바꿨다.
;        원본 1:7437~7438: sub 0d0h
    sec                             ; 1:7437 sub hi(0D000h)
    sbc #>g_enemyB
    cmp #$04                        ; 1:7439 cp 004h                            D0h~D3h인지 검사
    bcs r1_743B_2                   ; 1:743B ret c                              객체 B가 내놓음: NZ로 복귀하여 허용
    rts
r1_743B_2:
    jsr z_screen_to_ring_addr_x     ; 1:743C call screen_to_ring_addr           HL = 그 자리의 배경 타일 (링 버퍼)
    cla                             ; 1:743F xor a
    cmp (zHL1)                      ; 1:7440 cp (hl)                            왼쪽 위 타일이 0인지 검사
    bne r1_7441_2                   ; 1:7441 ret z                              타일 0이면 거절
    rts
r1_7441_2:
    inc zL1                         ; 1:7442 inc hl                             오른쪽 위 타일
    bne m1_7442_2
    inc zH1
m1_7442_2:
    cmp (zHL1)                      ; 1:7443 cp (hl)
    bne r1_7444_2                   ; 1:7444 ret z
    rts
r1_7444_2:
    ldx #<$0020                     ; 1:7445 ld de,00020h                       링 버퍼의 한 행 = 20h
    stx zE1
    stz zD1
    clc                             ; 1:7448 add hl,de                          아래 행의 오른쪽 타일
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    rmb2 zH1                        ; 1:7449 res 2,h                            버퍼 끝(E400h)을 넘으면 처음으로 돌림
    cmp (zHL1)                      ; 1:744B cp (hl)                            오른쪽 아래 타일이 0인지 검사
    bne r1_744C_2                   ; 1:744C ret z
    rts
r1_744C_2:
    ldx zL1                         ; 1:744D dec hl                             왼쪽 아래 타일
    bne m1_744D_2
    dec zH1
m1_744D_2:
    dec zL1
    cmp (zHL1)                      ; 1:744E cp (hl)                            Z이면 거절
    rts                             ; 1:744F ret

; ---- item_find_free_slot   원본 1:749D  (원본 파일 349Dh)
; 아이템 배열(16칸, 칸마다 10h바이트)에서 빈 칸을 찾는다.
; 출력: Z = 찾음(HL = 빈 칸), NZ = 모두 사용 중. 파괴: A, B, DE, HL
z_item_find_free_slot:
    ldx #<g_items                   ; 1:749D ld hl,g_items                      아이템 배열의 시작
    stx zL0
    ldx #>g_items
    stx zH0
    ldx #<$0010                     ; 1:74A0 ld de,00010h                       칸 간격
    stx zE0
    stz zD0
    ldx #$10                        ; 1:74A3 ld b,010h                          칸 수 16
    stx zB0
    cla                             ; 1:74A5 xor a
z_L_74A6:
    cmp (zHL0)                      ; 1:74A6 cp (hl)                            상태 0 = 빈 칸
    bne r1_74A7                     ; 1:74A7 ret z                              Z로 복귀
    rts
r1_74A7:
    php                             ; 1:74A8 add hl,de                          다음 칸
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plp
    php                             ; 1:74A9 djnz L_74A6
    dec zB0
    beq j1_74A9
    plp
    bra z_L_74A6
j1_74A9:
    plp
    rts                             ; 1:74AB ret

; z_item_find_free_slot_x = 원본 1:749D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_find_free_slot_x:
    ldx #<g_items                   ; 1:749D ld hl,g_items                      아이템 배열의 시작
    stx zL1
    ldx #>g_items
    stx zH1
    ldx #<$0010                     ; 1:74A0 ld de,00010h                       칸 간격
    stx zE1
    stz zD1
    ldx #$10                        ; 1:74A3 ld b,010h                          칸 수 16
    stx zB1
    cla                             ; 1:74A5 xor a

; z_L_74A6_x = 원본 1:74A6 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_74A6_x:
    cmp (zHL1)                      ; 1:74A6 cp (hl)                            상태 0 = 빈 칸
    bne r1_74A7_2                   ; 1:74A7 ret z                              Z로 복귀
    rts
r1_74A7_2:
    php                             ; 1:74A8 add hl,de                          다음 칸
    clc
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    plp
    php                             ; 1:74A9 djnz L_74A6
    dec zB1
    beq j1_74A9_2
    plp
    bra z_L_74A6_x
j1_74A9_2:
    plp
    rts                             ; 1:74AB ret

; ---- obj_b_find_free_slot_d300   원본 1:74AC  (원본 파일 34ACh)
; 종류 1~5가 쓰는 객체 B의 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다.
; 출력은 obj_b_find_free_slot과 같다.
z_obj_b_find_free_slot_d300:
    ldx #<g_enemyB_slot6            ; 1:74AC ld hl,g_enemyB_slot6               6번 칸부터
    stx zL0
    ldx #>g_enemyB_slot6
    stx zH0
    ldx #$02                        ; 1:74AF ld b,002h                          두 칸만 검사
    stx zB0
    bra z_L_74B8                    ; 1:74B1 jr L_74B8                          찾기 루프는 공용
z_L_74B8:
    ldx #<$0080                     ; 1:74B8 ld de,00080h                       칸 간격 80h
    stx zE0
    stz zD0
    cla                             ; 1:74BB xor a
z_L_74BC:
    cmp (zHL0)                      ; 1:74BC cp (hl)                            종류 0 = 빈 칸
    bne r1_74BD                     ; 1:74BD ret z                              Z로 복귀
    rts
r1_74BD:
    php                             ; 1:74BE add hl,de                          다음 칸
    clc
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    plp
    php                             ; 1:74BF djnz L_74BC
    dec zB0
    beq j1_74BF
    plp
    bra z_L_74BC
j1_74BF:
    plp
    rts                             ; 1:74C1 ret
