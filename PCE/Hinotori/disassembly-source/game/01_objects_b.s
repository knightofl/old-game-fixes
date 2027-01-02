; =============================================================================================
; 분기표에서 불리는 루틴 1: 객체 공용, 객체 B의 처리기, 아이템 효과, 탄 모양
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- add_hl_a   원본 0:40A4  (원본 파일 00A4h)
; HL에 A(0~255)를 더한다.
; 입력: HL, A. 출력: HL. 파괴: A, F. 뱅크 1, 2, 3, 6, 9에서도 부른다.
z_add_hl_a:
    clc                             ; 0:40A4 add a,l
    adc zL0
    sta zL0                         ; 0:40A5 ld l,a                             하위 바이트 합
    bcs r0_40A6                     ; 0:40A6 ret nc                             하위 바이트에서 자리올림이 없으면 끝
    clc
    rts
r0_40A6:
    inc zH0                         ; 0:40A7 inc h                              자리올림을 H에
    sec                             ; 0:40A8 ret
    rts

; ---- set_state   원본 0:432E  (원본 파일 032Eh)
; 게임 상태를 A로 바꾼다. 단계 = 0, g_state_timer = 20h.
; 입력: A = 새 상태. 파괴: A(0이 됨), F. 새 처리기는 다음 틱에 불린다. 뱅크 1, 2, 3, 9에서도 부른다.
z_set_state:
    sta g_state                     ; 0:432E ld (g_state),a
    lda #$20                        ; 0:4331 ld a,020h                          기본 타이머 32틱
    sta g_state_timer               ; 0:4333 ld (g_state_timer),a
    bra z_L_4399                    ; 0:4336 jp L_4399                          단계를 0으로 하고 복귀
z_L_4399:
    cla                             ; 0:4399 xor a                              set_state도 여기로 와서 단계를 0으로 한다
    sta g_substate                  ; 0:439A ld (g_substate),a
    rts                             ; 0:439D ret

; ---- terrain_solid_at   원본 0:48FB  (원본 파일 08FBh)
; 화면 좌표의 지형이 막혀 있는지 검사한다.
; 입력: D = x, E = 화면 y. 출력: carry = 속성 bit0(막힘), A = 타일 번호, D = 속성. 파괴: E, HL.
; 뱅크 2, 3에서 부른다.
z_terrain_solid_at:
    jsr z_screen_to_ring_addr       ; 0:48FB call screen_to_ring_addr           HL = 그 자리의 링 버퍼 주소
    lda (zHL0)                      ; 0:48FE ld e,(hl)                          타일 번호
    sta zE0
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 0:48FF~4900: ld d,0c9h
    ldx #>tbl_tile_attr             ; 0:48FF ld d,hi(0C900h)
    stx zD0
    lda (zDE0)                      ; 0:4901 ld a,(de)                          지형 속성
    sta zD0                         ; 0:4902 ld d,a                             속성 전체도 D로 돌려준다
    lsr a                           ; 0:4903 rrca                               bit0을 carry로
    lda zE0                         ; 0:4904 ld a,e                             A = 타일 번호
    rts                             ; 0:4905 ret

; ---- objA_upd_34   원본 1:68EA  (원본 파일 28EAh)
; 타입 34h~39h(보스의 부속 판정 객체)의 공용 갱신. 보스가 나타나는 동안에는 판정을 끈다.
; 입력: IX. 출력: +74h = 판정 종류. 파괴: A, B, F
z_objA_upd_34:
    lda g_boss_appearing            ; 1:68EA ld a,(g_boss_appearing)            타입 34h~39h 공용. 보스가 점멸하며 나타나는 중인가
                                    ; 1:68ED and a
    php                             ; 1:68EE ld b,002h                          판정 종류 2 = 플레이어와만 부딪침 (탄은 통과)
    ldx #$02
    stx zB0
    plp
    beq z_L_68F3                    ; 1:68F0 jr z,L_68F3                        등장이 끝났으면 2 그대로
    inc zB0                         ; 1:68F2 inc b                              판정 종류 3 = 판정 없음
z_L_68F3:
    ldy #$74                        ; 1:68F3 ld (ix+074h),b                     +74h: 판정 종류
    lda zB0
    sta (zIX),y
    rts                             ; 1:68F6 ret

; ---- objA_init_2C   원본 1:69CC  (원본 파일 29CCh)
; 폭발(타입 2Ch)의 초기화. 모양 47h부터 3틱 간격으로 시작하고 폭발음을 낸다. 화면에는 소용돌이처럼 보인다.
; 입력: IX. 파괴: AF, B. 699Dh에서 이어지거나, 타입 2Ch를 직접 만들 때 초기화 표에서 온다.
z_objA_init_2C:
    ldy #$06                        ; 1:69CC ld (ix+006h),000h                  +06h: 이동하지 않음
    cla
    sta (zIX),y
    ldy #$10                        ; 1:69D0 ld (ix+010h),047h                  +10h: 첫 모양 47h (bit7 = 0이면 다시 그림)
    lda #$47
    sta (zIX),y
    ldy #$11                        ; 1:69D4 ld (ix+011h),003h                  +11h: 다음 모양까지 3틱
    lda #$03
    sta (zIX),y
    ldy #$74                        ; 1:69D8 ld (ix+074h),003h                  +74h: 판정 없음
    lda #$03
    sta (zIX),y
    ldy #$62                        ; 1:69DC ld a,(ix+062h)                     +62h: 일괄 파괴로 터진 표시
    lda (zIX),y
                                    ; 1:69DF and a                              0이면 보통 격파
    php                             ; 1:69E0 ld b,012h                          보통 폭발음 12h
    ldx #$12
    stx zB0
    plp
    beq z_L_69EA                    ; 1:69E2 jr z,L_69EA
    ldx #$22                        ; 1:69E4 ld b,022h                          일괄 파괴 폭발음 22h
    stx zB0
    cla                             ; 1:69E6 ld (ix+062h),000h                  표시를 지운다
    sta (zIX),y
z_L_69EA:
    lda g_D400                      ; 1:69EA ld a,(g_D400)                      진행 중인 보스 번호
                                    ; 1:69ED and a
    php                             ; 1:69EE ld a,b
    lda zB0
    plp
    bne r1_69EF                     ; 1:69EF call z,sound_request               보스전이 아닐 때만 소리를 낸다
    jsr sound_request
r1_69EF:
    rts                             ; 1:69F2 ret

; ---- objA_upd_2C   원본 1:6A4E  (원본 파일 2A4Eh)
; 폭발(타입 2Ch)의 갱신. 모양 47h~4Ah를 차례로 보여 준 뒤 객체를 해제한다. 화면에는 소용돌이처럼 보인다.
; 입력: IX. 파괴: AF (해제할 때는 B, DE, HL도).
z_objA_upd_2C:
    ldy #$11                        ; 1:6A4E dec (ix+011h)                      +11h: 다음 모양까지 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r1_6A51                     ; 1:6A51 ret nz
    rts
r1_6A51:
    ldy #$01                        ; 1:6A52 ld a,(ix+001h)                     +01h: 지금까지 바꾼 횟수
    lda (zIX),y
    cmp #$03                        ; 1:6A55 cp 003h
    bcs z_obj_free                  ; 1:6A57 jp nc,obj_free                     세 번 바꾼 뒤면 끝: 객체 해제
    ldy #$10                        ; 1:6A5A res 7,(ix+010h)                    bit7(반영 완료)을 끄고
    lda (zIX),y
    and #$7F
    sta (zIX),y
    lda (zIX),y                     ; 1:6A5E inc (ix+010h)                      다음 모양 번호로
    inc a
    sta (zIX),y
    lda g_D400                      ; 1:6A61 ld a,(g_D400)                      보스전인가
                                    ; 1:6A64 and a
    php                             ; 1:6A65 ld a,003h                          평소: 3틱 간격
    lda #$03
    plp
    beq z_L_6A6B                    ; 1:6A67 jr z,L_6A6B
    lda #$0C                        ; 1:6A69 ld a,00ch                          보스전: 12틱 간격으로 천천히
z_L_6A6B:
    ldy #$11                        ; 1:6A6B ld (ix+011h),a                     다음 모양까지의 틱
    sta (zIX),y
    ldy #$01                        ; 1:6A6E inc (ix+001h)                      바꾼 횟수 증가
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 1:6A71 ret

; ---- obj_free   원본 1:6A83  (원본 파일 2A83h)
; 객체 A 하나(IX)를 해제한다. HL = IX로 두고 아래로 이어진다. 파괴: AF, B, DE, HL
z_obj_free:
    ldx zIX+1                       ; 1:6A83 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6A85 pop hl
    stx zL0
    plx
    stx zH0

; ---- obj_free_hl   원본 1:6A86  (원본 파일 2A86h)
; 객체 A 하나(HL = 칸의 시작)를 비우고 잡고 있던 스프라이트 항목을 모두 반납한다.
; 파괴: AF, B, DE, HL. 직접 호출: 뱅크 3 AF85h(객체 A 전부 해제).
z_obj_free_hl:
    cla                             ; 1:6A86 ld (hl),000h                       타입 0 = 빈 칸
    sta (zHL0)
    smb5 zL0                        ; 1:6A88 set 5,l                            칸 시작이 00h/80h이므로 L의 bit5를 켜면 +20h(스프라이트 수)
    lda (zHL0)                      ; 1:6A8A ld a,(hl)
                                    ; 1:6A8B and a
    bne r1_6A8C                     ; 1:6A8C ret z                              스프라이트가 없는 타입
    rts
r1_6A8C:
    sta zB0                         ; 1:6A8D ld b,a                             반납할 항목 수
    inc zL0                         ; 1:6A8E inc l                              +21h: 첫 항목의 속성표 위치
z_L_6A8F:
    lda (zHL0)                      ; 1:6A8F ld a,(hl)
    ldx #<g_sprite_attrs_enemyA     ; 1:6A90 ld de,g_sprite_attrs_enemyA        객체 A 몫의 속성 버퍼
    stx zE0
    ldx #>g_sprite_attrs_enemyA
    stx zD0
    clc                             ; 1:6A93 add a,e
    adc zE0
    sta zE0                         ; 1:6A94 ld e,a
    lda #$E0                        ; 1:6A95 ld a,0e0h                          Y = E0h: 비어 있는 항목 표시 (화면 밖)
    sta (zDE0)                      ; 1:6A97 ld (de),a                          스프라이트 항목 반납
    lda zL0                         ; 1:6A98 ld a,l
    clc                             ; 1:6A99 add a,005h                         다음 스프라이트 항목 (5바이트 간격)
    adc #$05
    sta zL0                         ; 1:6A9B ld l,a
    dec zB0                         ; 1:6A9C djnz L_6A8F                        모든 항목을 반납할 때까지
    bne z_L_6A8F
    rts                             ; 1:6A9E ret

; ---- objA_upd_3A   원본 1:6B0D  (원본 파일 2B0Dh)
; 타입 3Ah(일괄 파괴로 흩어지는 적)의 갱신. 10틱 뒤 폭발로 바뀐다. 입력: IX
z_objA_upd_3A:
    ldy #$11                        ; 1:6B0D dec (ix+011h)                      +11h: 폭발까지 남은 틱
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r1_6B10                     ; 1:6B10 ret nz
    rts
r1_6B10:
    ldy #$62                        ; 1:6B11 ld (ix+062h),001h                  +62h = 1: 일괄 파괴용 폭발음(22h)을 쓰게 한다
    lda #$01
    sta (zIX),y
    jmp z_obj_turn_into_explosion   ; 1:6B15 jp obj_turn_into_explosion         폭발로 바꾼다

; ---- object_a_alloc   원본 1:6D62  (원본 파일 2D62h)
; 인자 0으로 객체 A를 만드는 입구. 입력: C = 타입, E = Y, D = X. 아래로 이어진다.
z_object_a_alloc:
    cla                             ; 1:6D62 xor a
    sta zB0                         ; 1:6D63 ld b,a                             B = 인자 0

; ---- object_a_alloc_with_param   원본 1:6D64  (원본 파일 2D64h)
; 객체 A를 하나 만든다: 빈 칸 찾기 → 스프라이트 항목 확보 → 필드 초기화 → 타입별 초기화.
; 입력: B = 인자(+15h), C = 타입, E = Y, D = X. 출력: g_alloc_ok = 1 성공, 0 실패.
; 파괴: AF, BC, DE, HL, IX(= 새 객체). 뱅크 2, 3, 6의 적·보스 코드가 부른다.
; 임시 변수: g_scratch 타입, E801h 좌표(Y, X), E803h 칸 주소, E805h 인자.
z_object_a_alloc_with_param:
    lda zB0                         ; 1:6D64 ld a,b
    sta g_scratch+5                 ; 1:6D65 ld (0e805h),a                      인자 보관
    cla                             ; 1:6D68 xor a
    sta g_alloc_ok                  ; 1:6D69 ld (g_alloc_ok),a                  우선 실패로 둔다
    lda zC0                         ; 1:6D6C ld a,c
    sta g_scratch                   ; 1:6D6D ld (g_scratch),a                   타입 보관
    ldx zE0                         ; 1:6D70 ld (0e801h),de                     좌표 보관
    stx g_scratch+1
    ldx zD0
    stx g_scratch+1+1
    ldx #<g_enemyA                  ; 1:6D74 ld hl,g_enemyA
    stx zL0
    ldx #>g_enemyA
    stx zH0
    ldx #<$0080                     ; 1:6D77 ld de,00080h
    stx zE0
    stz zD0
    ldx #$0A                        ; 1:6D7A ld b,00ah                          객체 A 10칸
    stx zB0
    cla                             ; 1:6D7C xor a
z_L_6D7D:
    cmp (zHL0)                      ; 1:6D7D cp (hl)                            타입 0 = 빈 칸
    beq z_L_6D84                    ; 1:6D7E jr z,L_6D84
    clc                             ; 1:6D80 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:6D81 djnz L_6D7D
    bne z_L_6D7D
    rts                             ; 1:6D83 ret                                빈 칸이 없음 (g_alloc_ok = 0)

; 빈 칸을 찾은 뒤: 타입별 스프라이트 수를 읽고 0장, 1장, 2장 이상으로 나눈다.
z_L_6D84:
    ldx zH0                         ; 1:6D84 push hl
    phx
    ldx zL0
    phx
    plx                             ; 1:6D85 pop ix                             IX = 새 객체
    stx zIX
    plx
    stx zIX+1
    ldx zL0                         ; 1:6D87 ld (0e803h),hl                     칸 주소 보관
    stx g_scratch+3
    ldx zH0
    stx g_scratch+3+1
    lda g_scratch                   ; 1:6D8A ld a,(g_scratch)                   타입
    ldx #<(d_tbl_object_a_sprite_count) ; 1:6D8D ld hl,tbl_object_a_sprite_count
    stx zL0
    ldx #>(d_tbl_object_a_sprite_count)
    stx zH0
    jsr z_add_hl_a                  ; 1:6D90 call add_hl_a                      스프라이트 수 표 + 타입
    lda (zHL0)                      ; 1:6D93 ld a,(hl)                          이 타입의 스프라이트 수
    ldy #$20                        ; 1:6D94 ld (ix+020h),a                     +20h: 스프라이트 수
    sta (zIX),y
    sta zC0                         ; 1:6D97 ld c,a                             C = 앞으로 확보할 수
    ora #$00                        ; 1:6D98 and a
    bne *+5                         ; 1:6D99 jp z,L_6E25                        0장이면 항목을 확보하지 않는다
    jmp z_L_6E25
    dec a                           ; 1:6D9C dec a
    bne *+5                         ; 1:6D9D jr z,L_6E06                        1장이면 아무 빈 항목이나 쓴다
    jmp z_L_6E06

; 2장 이상: 속성표를 두 항목씩 묶어 훑으며 짝으로 확보한다(두 장을 겹쳐 색을 늘리므로 이웃해야 한다).
; E = 확보한 스프라이트 번호, D = 속성표 안의 위치, B = 남은 항목 수, C = 더 필요한 수.
; 버그: 짝의 첫 항목만 비어 있으면 E1h로 예약한 채 다음 짝으로 넘어가, 그 항목은 반납되지 않고 남는다.
    stz zE0                         ; 1:6D9F ld de,00000h
    stz zD0
    ldx #<g_sprite_attrs_enemyA     ; 1:6DA2 ld hl,g_sprite_attrs_enemyA        객체 A 몫의 첫 항목 (10번 스프라이트)
    stx zL0
    ldx #>g_sprite_attrs_enemyA
    stx zH0
    lda g_enemyA_sat_count          ; 1:6DA5 ld a,(g_enemyA_sat_count)          이 지역에서 객체 A가 쓸 항목 수 (모두 짝수)
    sta zB0                         ; 1:6DA8 ld b,a
z_L_6DA9:
    lda (zHL0)                      ; 1:6DA9 ld a,(hl)
    cmp #$E0                        ; 1:6DAA cp 0e0h                            E0h = 빈 항목
    bne z_L_6DDC                    ; 1:6DAC jr nz,L_6DDC                       첫 항목이 사용 중: 다음 짝으로
    lda #$E1                        ; 1:6DAE ld (hl),0e1h                       E1h = 예약됨 (화면 밖)
    sta (zHL0)
    jsr z_obj_set_sprite_sat_slot   ; 1:6DB0 call obj_set_sprite_sat_slot       스프라이트 E의 속성표 위치 = D
    dec zC0                         ; 1:6DB3 dec c                              필요한 수를 모두 확보했나 (홀수일 때 마지막 한 장)
    bne *+5                         ; 1:6DB4 jr z,L_6E25                        끝났으면 초기화로
    jmp z_L_6E25
    inc zC0                         ; 1:6DB6 inc c                              아니면 되돌리고 짝의 둘째 항목을 본다
    ldx zH0                         ; 1:6DB7 push hl                            첫 항목 주소 보관
    phx
    ldx zL0
    phx
    inc zL0                         ; 1:6DB8 inc l
    inc zL0                         ; 1:6DB9 inc l
    inc zL0                         ; 1:6DBA inc l
    inc zL0                         ; 1:6DBB inc l
    lda (zHL0)                      ; 1:6DBC ld a,(hl)
    cmp #$E0                        ; 1:6DBD cp 0e0h                            둘째 항목도 비었나
    php                             ; 1:6DBF pop hl
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
    bne z_L_6DDC                    ; 1:6DC0 jr nz,L_6DDC                       사용 중이면 첫 항목은 E1h로 남겨 두고 다음 짝으로
    ldx zB0                         ; 1:6DC2 push bc
    phx
    ldx zC0
    phx
    ldx #$02                        ; 1:6DC3 ld b,002h                          짝의 두 항목
    stx zB0
z_L_6DC5:
    lda #$E1                        ; 1:6DC5 ld (hl),0e1h                       예약 (첫 항목은 다시 씀)
    sta (zHL0)
    jsr z_obj_set_sprite_sat_slot   ; 1:6DC7 call obj_set_sprite_sat_slot       속성표 위치 기록
    inc zE0                         ; 1:6DCA inc e                              다음 스프라이트 번호
    inc zD0                         ; 1:6DCB inc d                              속성표 위치 += 4
    inc zD0                         ; 1:6DCC inc d
    inc zD0                         ; 1:6DCD inc d
    inc zD0                         ; 1:6DCE inc d
    inc zL0                         ; 1:6DCF inc l                              속성표 포인터 += 4
    inc zL0                         ; 1:6DD0 inc l
    inc zL0                         ; 1:6DD1 inc l
    inc zL0                         ; 1:6DD2 inc l
    dec zB0                         ; 1:6DD3 djnz L_6DC5
    bne z_L_6DC5
    plx                             ; 1:6DD5 pop bc
    stx zC0
    plx
    stx zB0
    dec zC0                         ; 1:6DD6 dec c                              두 장 확보
    dec zC0                         ; 1:6DD7 dec c
    bne *+5                         ; 1:6DD8 jr z,L_6E25                        모두 확보했으면 초기화로
    jmp z_L_6E25
    bra z_L_6DE4                    ; 1:6DDA jr L_6DE4                          다음 짝으로 (포인터는 이미 옮겼음)

; 짝 하나를 건너뛴다.
z_L_6DDC:
    lda #$08                        ; 1:6DDC ld a,008h                          두 항목 = 8바이트
    clc                             ; 1:6DDE add a,l
    adc zL0
    sta zL0                         ; 1:6DDF ld l,a
    lda #$08                        ; 1:6DE0 ld a,008h                          속성표 위치도 8 증가
    clc                             ; 1:6DE2 add a,d
    adc zD0
    sta zD0                         ; 1:6DE3 ld d,a
z_L_6DE4:
    dec zB0                         ; 1:6DE4 dec b                              dec와 djnz로 남은 항목 수를 2씩 줄인다
    dec zB0                         ; 1:6DE5 djnz L_6DA9                        남은 짝이 있으면 계속
    bne z_L_6DA9

; 항목이 모자라 실패: 이미 확보한 항목을 반납하고 g_alloc_ok = 0인 채 끝낸다.
    ldy #$20                        ; 1:6DE7 ld a,(ix+020h)
    lda (zIX),y
    sec                             ; 1:6DEA sub c                              확보한 수 = 필요한 수 - 남은 수
    sbc zC0
    bne r1_6DEB                     ; 1:6DEB ret z                              확보한 것이 없으면 그대로 끝
    rts
r1_6DEB:
    sta zB0                         ; 1:6DEC ld b,a
    ldx g_scratch+3                 ; 1:6DED ld de,(0e803h)                     만들던 객체의 칸
    stx zE0
    ldx g_scratch+3+1
    stx zD0
    lda zE0                         ; 1:6DF1 ld a,e
    clc                             ; 1:6DF2 add a,021h                         +21h: 첫 스프라이트의 속성표 위치
    adc #$21
    sta zE0                         ; 1:6DF4 ld e,a
z_L_6DF5:
    ldx #<g_sprite_attrs_enemyA     ; 1:6DF5 ld hl,g_sprite_attrs_enemyA
    stx zL0
    ldx #>g_sprite_attrs_enemyA
    stx zH0
    lda (zDE0)                      ; 1:6DF8 ld a,(de)                          확보했던 속성표 위치
    jsr z_add_hl_a                  ; 1:6DF9 call add_hl_a                      속성 버퍼의 항목 주소
    sax                             ; 1:6DFC ld (hl),0e0h                       빈 항목으로 되돌린다
    lda #$E0
    sta (zHL0)
    sax
    inc zE0                         ; 1:6DFE inc e                              다음 스프라이트 항목 (5바이트 간격)
    inc zE0                         ; 1:6DFF inc e
    inc zE0                         ; 1:6E00 inc e
    inc zE0                         ; 1:6E01 inc e
    inc zE0                         ; 1:6E02 inc e
    dec zB0                         ; 1:6E03 djnz L_6DF5                        확보한 수만큼 반납
    bne z_L_6DF5
    rts                             ; 1:6E05 ret

; 1장: 비어 있는 항목을 앞에서부터 하나 찾는다.
z_L_6E06:
    stz zE0                         ; 1:6E06 ld de,00000h
    stz zD0
    ldx #<g_sprite_attrs_enemyA     ; 1:6E09 ld hl,g_sprite_attrs_enemyA
    stx zL0
    ldx #>g_sprite_attrs_enemyA
    stx zH0
    lda g_enemyA_sat_count          ; 1:6E0C ld a,(g_enemyA_sat_count)          객체 A가 쓸 항목 수
    sta zB0                         ; 1:6E0F ld b,a
z_L_6E10:
    lda (zHL0)                      ; 1:6E10 ld a,(hl)
    cmp #$E0                        ; 1:6E11 cp 0e0h                            E0h = 빈 항목
    beq z_L_6E20                    ; 1:6E13 jr z,L_6E20
    inc zD0                         ; 1:6E15 inc d                              속성표 위치 += 4
    inc zD0                         ; 1:6E16 inc d
    inc zD0                         ; 1:6E17 inc d
    inc zD0                         ; 1:6E18 inc d
    inc zL0                         ; 1:6E19 inc l                              속성표 포인터 += 4
    inc zL0                         ; 1:6E1A inc l
    inc zL0                         ; 1:6E1B inc l
    inc zL0                         ; 1:6E1C inc l
    dec zB0                         ; 1:6E1D djnz L_6E10                        다음 항목
    bne z_L_6E10
    rts                             ; 1:6E1F ret                                빈 항목이 없음: 실패
z_L_6E20:
    lda #$E1                        ; 1:6E20 ld (hl),0e1h                       예약 (화면 밖)
    sta (zHL0)
    jsr z_obj_set_sprite_sat_slot   ; 1:6E22 call obj_set_sprite_sat_slot       스프라이트 0의 속성표 위치 기록

; 확보 성공: 공통 필드를 채운다. 여기서 정하지 않는 필드에는 앞 객체의 값이 남아 있을 수 있다.
z_L_6E25:
    lda #$01                        ; 1:6E25 ld a,001h
    sta g_alloc_ok                  ; 1:6E27 ld (g_alloc_ok),a                  생성 성공 표시
    ldx g_scratch+3                 ; 1:6E2A ld hl,(0e803h)
    stx zL0
    ldx g_scratch+3+1
    stx zH0
    lda g_scratch                   ; 1:6E2D ld a,(g_scratch)
    sta (zHL0)                      ; 1:6E30 ld (hl),a                          +00h: 타입
    cla                             ; 1:6E31 xor a
    inc zL0                         ; 1:6E32 inc l
    sta (zHL0)                      ; 1:6E33 ld (hl),a                          +01h: 단계 0
    ldx g_scratch+1                 ; 1:6E34 ld de,(0e801h)                     E = Y, D = X (보관해 둔 좌표)
    stx zE0
    ldx g_scratch+1+1
    stx zD0
    inc zL0                         ; 1:6E38 inc l
    sta (zHL0)                      ; 1:6E39 ld (hl),a                          +02h: Y 소수부 0
    inc zL0                         ; 1:6E3A inc l
    sax                             ; 1:6E3B ld (hl),e                          +03h: Y 정수부
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:6E3C inc l
    sta (zHL0)                      ; 1:6E3D ld (hl),a                          +04h: X 소수부 0
    inc zL0                         ; 1:6E3E inc l
    sax                             ; 1:6E3F ld (hl),d                          +05h: X 정수부
    lda zD0
    sta (zHL0)
    sax
    inc zL0                         ; 1:6E40 inc l
    sax                             ; 1:6E41 ld (hl),001h                       +06h: 속도 사용
    lda #$01
    sta (zHL0)
    sax
    ldy #$0B                        ; 1:6E43 ld (ix+00bh),a                     +0Bh: 가속 사용 안 함
    sta (zIX),y
    lda g_scratch                   ; 1:6E46 ld a,(g_scratch)
    ldx #<(d_tbl_obj_a_health_base) ; 1:6E49 ld hl,tbl_obj_a_health_base
    stx zL0
    ldx #>(d_tbl_obj_a_health_base)
    stx zH0
    jsr z_add_hl_a                  ; 1:6E4C call add_hl_a                      체력 표 + 타입
    lda (zHL0)                      ; 1:6E4F ld a,(hl)
    ldy #$12                        ; 1:6E50 ld (ix+012h),a                     +12h: 체력
    sta (zIX),y
    ldy #$13                        ; 1:6E53 ld (ix+013h),000h                  +13h: 피격 플래그 없음
    cla
    sta (zIX),y
    ldy #$14                        ; 1:6E57 ld (ix+014h),001h                  +14h: 보임
    lda #$01
    sta (zIX),y
    lda g_scratch+5                 ; 1:6E5B ld a,(0e805h)                      보관해 둔 인자
    ldy #$15                        ; 1:6E5E ld (ix+015h),a                     +15h: 생성 인자 (아이템 번호나 무리 번호)
    sta (zIX),y
    lda g_scratch                   ; 1:6E61 ld a,(g_scratch)
    stz zB0                         ; 1:6E64 ld b,000h                          타입 1Bh 이상은 +16h = 0
    cmp #$1B                        ; 1:6E66 cp 01bh                            표는 타입 1Ah까지만 있다
    bcs z_L_6E71                    ; 1:6E68 jr nc,L_6E71
    ldx #<(d_tbl_obj_a_f16_base)    ; 1:6E6A ld hl,tbl_obj_a_f16_base
    stx zL0
    ldx #>(d_tbl_obj_a_f16_base)
    stx zH0
    jsr z_add_hl_a                  ; 1:6E6D call add_hl_a                      +16h 값의 표 + 타입
    lda (zHL0)                      ; 1:6E70 ld b,(hl)
    sta zB0
z_L_6E71:
    ldy #$16                        ; 1:6E71 ld (ix+016h),b                     +16h: 타입 1Bh 미만에서 읽는 코드를 찾지 못함 (용도 미확인)
    lda zB0
    sta (zIX),y
    ldx #<(d_tbl_obj_a_colors)      ; 1:6E74 ld de,tbl_obj_a_colors
    stx zE0
    ldx #>(d_tbl_obj_a_colors)
    stx zD0
    jsr z_obj_set_colors            ; 1:6E77 call obj_set_colors                타입의 색 목록을 적용
    lda (zIX)                       ; 1:6E7A ld a,(ix+000h)
    dec a                           ; 1:6E7D dec a                              표는 타입 1부터 시작한다
    tax                             ; 1:6E7E call jump_inline_table             타입별 초기화 루틴으로 (끝나면 생성을 부른 곳으로 돌아감)
    lda t_1_6E7E_b,x
    sax
    asl a
    tay
    lda t_1_6E7E,y
    sta zFar
    lda t_1_6E7E+1,y
    sta zFar+1
    sax
    jmp far_call

; ---- obj_load_motion_template   원본 1:7071  (원본 파일 3071h)
; 움직임 템플릿 11바이트(HL)를 객체의 +07h~+11h에 복사한다. 파괴: AF, BC, DE, HL
; 순서: Y 속도(2), X 속도(2), 가속 사용(1), Y 가속도(2), X 가속도(2), 모양 번호(1), 타이머(1).
; 호출: 뱅크 1 초기화 코드, 뱅크 2와 3의 타입별 초기화.
z_obj_load_motion_template:
    ldx #<$000B                     ; 1:7071 ld bc,0000bh                       11바이트를 +07h~+11h에. 9번 바이트(0부터)가 모양 번호
    stx zC0
    stz zB0
    ldx zIX+1                       ; 1:7074 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:7076 pop de
    stx zE0
    plx
    stx zD0
    lda zE0                         ; 1:7077 ld a,e
    clc                             ; 1:7078 add a,007h                         +07h: Y 속도부터
    adc #$07
    sta zE0                         ; 1:707A ld e,a
    sax                             ; 1:707B ldir
    jsr n_ldir0
    sax
    rts                             ; 1:707D ret

; ---- neg_vx   원본 1:7097  (원본 파일 3097h)
; X 속도(+09h/0Ah)의 부호를 뒤집는다. 뱅크 2와 3에서 호출.
z_neg_vx:
    lda #$0A                        ; 1:7097 ld a,00ah                          X 속도의 상위 바이트 위치
    bra z_L_70A1                    ; 1:7099 jr L_70A1

; ---- neg_ay   원본 1:709B  (원본 파일 309Bh)
; Y 가속도(+0Ch/0Dh)의 부호를 뒤집는다. 뱅크 2와 3에서 호출.
z_neg_ay:
    lda #$0D                        ; 1:709B ld a,00dh                          Y 가속도의 상위 바이트 위치
    bra z_L_70A1                    ; 1:709D jr L_70A1

; ---- neg_ax   원본 1:709F  (원본 파일 309Fh)
; X 가속도(+0Eh/0Fh)의 부호를 뒤집는다. 뱅크 1, 2, 3에서 호출.
; 70A1h부터는 공용 부분: 객체의 +(A-1), +A에 있는 워드를 부호 반전한다.
z_neg_ax:
    lda #$0F                        ; 1:709F ld a,00fh                          X 가속도의 상위 바이트 위치
z_L_70A1:
    ldx zIX+1                       ; 1:70A1 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:70A3 pop hl
    stx zL0
    plx
    stx zH0
    jsr z_add_hl_a                  ; 1:70A4 call add_hl_a                      HL = 객체 + A
    lda (zHL0)                      ; 1:70A7 ld d,(hl)                          상위 바이트
    sta zD0
    ldx zL0                         ; 1:70A8 dec hl
    bne m1_70A8
    dec zH0
m1_70A8:
    dec zL0
    lda (zHL0)                      ; 1:70A9 ld e,(hl)                          하위 바이트
    sta zE0
    jsr z_neg_de                    ; 1:70AA call neg_de                        DE의 부호를 뒤집는다
    sax                             ; 1:70AD ld (hl),e                          뒤집은 값을 다시 저장
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:70AE inc hl
    bne m1_70AE
    inc zH0
m1_70AE:
    sax                             ; 1:70AF ld (hl),d
    lda zD0
    sta (zHL0)
    sax
    rts                             ; 1:70B0 ret

; ---- anim_two_frames   원본 1:70EF  (원본 파일 30EFh)
; 두 모양을 번갈아 보여 준다. 입력: IX, B = 첫 모양 번호, C = 카운터 마스크. 파괴: AF, B
; 모양 = (카운터 & C)가 0이면 B, 아니면 B+1. 뱅크 2와 3의 많은 타입이 매 틱 부른다.
z_anim_two_frames:
    ldy #$60                        ; 1:70EF inc (ix+060h)                      +60h: 애니메이션 카운터
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 1:70F2 ld a,(ix+060h)
    and zC0                         ; 1:70F5 and c                              C는 바꾸는 주기를 정하는 비트
    bne j1_70F6                     ; 1:70F6 jr z,L_70F9
    clc
    bra z_L_70F9
j1_70F6:
    inc zB0                         ; 1:70F8 inc b                              둘째 모양
    clc
z_L_70F9:
    ldy #$10                        ; 1:70F9 ld (ix+010h),b                     +10h: 모양 번호 (bit7이 꺼져 다시 반영됨)
    sax
    lda zB0
    sta (zIX),y
    sax
    rts                             ; 1:70FC ret

; ---- scroll_follow_y   원본 1:710D  (원본 파일 310Dh)
; 객체를 배경과 함께 움직인다: Y += 이번 틱의 스크롤 픽셀 수. 입력: IX. 파괴: AF
z_scroll_follow_y:
    lda g_scroll_delta              ; 1:710D ld a,(g_scroll_delta)              이번 틱에 움직인 스크롤 픽셀 수
    ldy #$03                        ; 1:7110 add a,(ix+003h)                    +03h: 객체 Y
    clc
    adc (zIX),y
    sta (zIX),y                     ; 1:7113 ld (ix+003h),a                     새 Y 저장
    rts                             ; 1:7116 ret

; ---- free_if_near_after_column_change   원본 1:7117  (원본 파일 3117h)
; 열이 바뀐 직후(g_column_change_timer = 1~20h)라면 플레이어 가까이 생긴 객체를 없앤다.
; 입력: IX. 파괴: AF, BC, DE, HL. 뱅크 2와 3의 타입별 초기화가 부른다.
; 이 타이머를 0에서 시작하게 하는 코드를 찾지 못해, 실제로는 늘 711Dh에서 돌아가는 것으로 보인다.
z_free_if_near_after_column_change:
    lda g_column_change_timer       ; 1:7117 ld a,(g_column_change_timer)       0이면 멈춰 있음
    dec a                           ; 1:711A dec a                              0은 FFh가 되어 아래에서 걸러진다
    cmp #$20                        ; 1:711B cp 020h
    bcc r1_711D                     ; 1:711D ret nc                             1~20h가 아니면 그대로 둔다
    rts
r1_711D:
    ldx #<$4020                     ; 1:711E ld bc,04020h                       Y 거리 한도 40h, X 거리 한도 20h
    stx zC0
    ldx #>$4020
    stx zB0

; ---- free_if_within_bc   원본 1:7121  (원본 파일 3121h)
; 플레이어와의 Y 거리가 B보다 작고 X 거리가 C보다 작으면 객체를 해제한다.
; 입력: IX, B, C. 파괴: AF (해제하면 B, DE, HL도). 뱅크 2와 3에서 직접 부르기도 한다.
z_free_if_within_bc:
    jsr z_abs_dy_player             ; 1:7121 call abs_dy_player                 A = Y 거리. B는 Y 한도, C는 X 한도
    cmp zB0                         ; 1:7124 cp b                               carry = Y 거리가 한도보다 작음
    bcc r1_7125                     ; 1:7125 ret nc                             Y가 충분히 멀다
    rts
r1_7125:
    jsr z_abs_dx_player             ; 1:7126 call abs_dx_player                 A = X 거리
    cmp zC0                         ; 1:7129 cp c                               carry = X 거리가 한도보다 작음
    bcc r1_712A                     ; 1:712A ret nc                             X가 충분히 멀다
    rts
r1_712A:
    jmp z_obj_free                  ; 1:712B jp obj_free                        너무 가까우므로 없앤다

; ---- aim_velocity_at_point   원본 1:7169  (원본 파일 3169h)
; 지정한 화면 좌표를 향하는 속도를 계산해 객체의 속도에 넣는다.
; 입력: IX = 객체, A = 속력, B = 목표 X, C = 목표 Y. 출력: ix+7~+0Ah(vy, vx)
; 호출: 뱅크 3 A8F5h(타입 13h), BCDBh(보스 탄). 플레이어 조준과 달리 속력에 랭크를 더하지 않는다.
z_aim_velocity_at_point:
    sta g_scratch                   ; 1:7169 ld (g_scratch),a                   속력을 계산 루틴에 넘김
    lda zB0                         ; 1:716C ld a,b                             목표 X
    sta g_scratch+11                ; 1:716D ld (0e80bh),a                      E80Bh = 목표 X
    lda zC0                         ; 1:7170 ld a,c                             목표 Y
    sta g_scratch+10                ; 1:7171 ld (0e80ah),a                      E80Ah = 목표 Y
    ldy #$05                        ; 1:7174 ld d,(ix+005h)                     +05h = 객체 X
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 1:7177 ld e,(ix+003h)                     +03h = 객체 Y
    lda (zIX),y
    sta zE0
    jsr z_calc_aim_angle_to_point   ; 1:717A call calc_aim_angle_to_point       목표와의 차이로 각도와 방향 부호를 구함
    jsr z_aim_velocity_from_angle   ; 1:717D call aim_velocity_from_angle       DE = X 속도, HL = Y 속도
    jsr z_set_vx                    ; 1:7180 call set_vx                        X 속도 저장 (ix+9, +0Ah)
    ldx zL0                         ; 1:7183 ex de,hl                           Y 속도를 DE로 옮김
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    jmp z_set_vy                    ; 1:7184 jp set_vy                          Y 속도 저장 (ix+7, +8)

; ---- aim_velocity_at_player   원본 1:7187  (원본 파일 3187h)
; 플레이어를 향하는 속도를 계산해 객체의 속도에 넣는다.
; 입력: IX = 객체, A = 속력. F0h보다 작으면 calc_aimed_velocity_with_speed가 g_rank를 더한다.
; 출력: ix+7~+0Ah(vy, vx). 호출: 뱅크 2, 3의 여러 적 처리.
z_aim_velocity_at_player:
    jsr z_calc_aimed_velocity_with_speed ; 1:7187 call calc_aimed_velocity_with_speed DE = X 속도, HL = Y 속도
    jsr z_set_vx                    ; 1:718A call set_vx                        X 속도 저장
    ldx zL0                         ; 1:718D ex de,hl                           Y 속도를 DE로 옮김
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    jmp z_set_vy                    ; 1:718E jp set_vy                          Y 속도 저장

; ---- spawn_obj_b_kind_none   원본 1:73BC  (원본 파일 33BCh)
; 표의 빈 종류가 오는 곳. 아무것도 하지 않는다.
z_spawn_obj_b_kind_none:
    rts                             ; 1:73BC ret

; ---- item_spawn   원본 1:73E1  (원본 파일 33E1h)
; 아이템을 내놓는다. 이미 한도만큼 가진 아이템이면 대신 점수 표시(객체 A 타입 2Fh)를 만든다.
; 입력: A = 아이템 번호, D = X, E = Y. IX는 보존한다.
; 호출: enemyA_on_hit(699Ah), 뱅크 2 96EEh와 9951h(객체 B), 뱅크 3 AE9Ch(보스).
z_item_spawn:
    sta zC0                         ; 1:73E1 ld c,a                             C = 아이템 번호
    ldx zD0                         ; 1:73E2 push de
    phx
    ldx zE0
    phx
    ldx zB0                         ; 1:73E3 push bc
    phx
    ldx zC0
    phx
    jsr z_item_check_limit          ; 1:73E4 call item_check_limit              캐리 = 보유 수가 한도보다 적음
    plx                             ; 1:73E7 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 1:73E8 pop de
    stx zE0
    plx
    stx zD0
    lda zC0                         ; 1:73E9 ld a,c                             A = 아이템 번호 (LD라서 캐리는 유지됨)
    bcc z_spawn_score_popup         ; 1:73EA jr nc,spawn_score_popup            한도에 도달함: 점수 표시로
    ldx zIX+1                       ; 1:73EC push ix
    phx
    ldx zIX
    phx
    jsr z_item_spawn_kind           ; 1:73EE call item_spawn_kind               번호에 맞는 방법으로 생성
    plx                             ; 1:73F1 pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 1:73F3 ret

; ---- spawn_score_popup   원본 1:73F4  (원본 파일 33F4h)
; 점수 표시용 객체 A(타입 2Fh)를 만든다. 입력: D = X, E = Y. IX는 보존한다.
; 호출: 뱅크 2 9701h. item_spawn에서도 온다.
z_spawn_score_popup:
    ldx #$2F                        ; 1:73F4 ld c,02fh                          객체 A 타입 2Fh
    stx zC0
    ldx zIX+1                       ; 1:73F6 push ix
    phx
    ldx zIX
    phx
    jsr z_object_a_alloc            ; 1:73F8 call object_a_alloc                빈 객체 A 칸이 없으면 만들지 않음
    plx                             ; 1:73FB pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 1:73FD ret

; ---- obj_b_upd_none   원본 1:75A6  (원본 파일 35A6h)
; 표의 빈 종류가 오는 곳. 아무것도 하지 않는다.
z_obj_b_upd_none:
    rts                             ; 1:75A6 ret

; ---- obj_b_free   원본 1:75CC  (원본 파일 35CCh)
; 객체 B를 없앤다. 입력: IX = 객체. 호출: 뱅크 2, 3, 6의 객체 B 처리. 파괴: A, B, DE, HL
; 실제 효과는 종류 바이트를 0으로 만드는 것뿐이다. 이미 그려진 배경 그림은 지우지 않는다.
z_obj_b_free:
    ldx zIX+1                       ; 1:75CC push ix                            HL = 객체
    phx
    ldx zIX
    phx
    plx                             ; 1:75CE pop hl
    stx zL0
    plx
    stx zH0
    bra z_L_75D4                    ; 1:75CF jr L_75D4                          종류를 지우는 곳으로

; 화면을 벗어난 경우의 입구. HL이 객체 +3을 가리키므로 처음으로 되돌린다.
z_L_75D1:
    dec zL0                         ; 1:75D1 dec l                              +3에서 객체의 시작으로
    dec zL0                         ; 1:75D2 dec l
    dec zL0                         ; 1:75D3 dec l

; 종류를 지우고 부품 4개를 훑는다. 이 루프는 메모리를 바꾸지 않으며 의도대로 동작하지 않는다.
; RET Z가 LD 뒤에 있어 부품 종류가 아니라 앞 명령의 Z를 본다. bit6이 없는 부품을 만나면 다음 부품에서 끝난다.
z_L_75D4:
    sax                             ; 1:75D4 ld (hl),000h                       종류 0 = 빈 칸
    cla
    sta (zHL0)
    sax
                                    ; 1:75D6 set 5,l                            HL = 객체 +20h (첫 부품)
; [이식] 이 뒤의 부품 훑기는 아무 효과가 없는 코드(원본의 버그)라서 여기서 돌아간다.
;        원본 1:75D8~75F0: ld de,00008h / ld b,004h / ld a,(hl) / ret z / and 040h / jr z,L_75ED … 모두 15개
    rts                             ; 1:75D8 ret

; ---- obj_b_part_draw_none   원본 1:7661  (원본 파일 3661h)
; 부품 종류 1: 아무것도 그리지 않는다.
z_obj_b_part_draw_none:
    rmb0 zXP                        ; 1:7661 ret
    rts
z_obj_b_part_draw_none_x:
    smb0 zXP                        ; 1:7661 ret
    rts

; ---- obj_b_part_save_bg   원본 1:7662  (원본 파일 3662h)
; 부품 종류 2: 부품이 덮을 화면 영역을 VRAM 페이지 1의 저장 칸에 복사한다.
; 부품을 47h(종류 7 = 복원, bit7 꺼짐)로 바꾸고 화면 위치, 저장 위치, 칸 번호를 적어 둔다.
; 저장 칸 번호는 객체 +40h이며 g_bg_save_slots의 사용 표시는 켜지 않는다.
z_obj_b_part_save_bg:
                                    ; 1:7662 exx                                HL = 부품 +1
    ldx zH1                         ; 1:7663 push hl
    phx
    ldx zL1
    phx
                                    ; 1:7664 exx                                보조 쪽에서 저장 위치를 계산
    jsr z_bg_save_vram_pos_from_ix40 ; 1:7665 call bg_save_vram_pos_from_ix40    L = 저장 칸 번호, DE = 저장 위치 (D = X, E = Y)
                                    ; 1:7668 exx                                부품 주소를 다시 보관
    plx                             ; 1:7669 pop hl
    stx zL1
    plx
    stx zH1
    ldx zH1                         ; 1:766A push hl
    phx
    ldx zL1
    phx
                                    ; 1:766B exx
    ldx zH0                         ; 1:766C push hl                            저장 칸 번호를 보관
    phx
    ldx zL0
    phx
    ldx zD0                         ; 1:766D push de                            저장 위치를 보관
    phx
    ldx zE0
    phx
                                    ; 1:766E exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:766F call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기
    lda #$04                        ; 1:7672 ld a,004h                          원본 페이지 0, 대상 페이지 1
    ldx zE1                         ; 1:7674 ex de,hl                           HL = 화면 위치 (복사 원본)
    stx zL1
    ldx zD1
    stx zH1
    plx                             ; 1:7675 pop de                             DE = 저장 위치 (복사 대상)
    stx zE1
    plx
    stx zD1
    ldx zD1                         ; 1:7676 push de
    phx
    ldx zE1
    phx
    ldx zH1                         ; 1:7677 push hl                            화면 위치를 뒤에서 쓰려고 보관
    phx
    ldx zL1
    phx
    jsr vdp_copy_rect_wrap_sy_x     ; 1:7678 call vdp_copy_rect_wrap_sy         원본 Y가 256을 넘으면 둘로 나누어 복사
    plx                             ; 1:767B pop bc                             BC = 화면 위치 (B = X, C = Y)
    stx zC1
    plx
    stx zB1
    plx                             ; 1:767C pop de                             DE = 저장 위치
    stx zE1
    plx
    stx zD1
    plx                             ; 1:767D pop hl
    stx zL1
    plx
    lda zL1                         ; 1:767E ld a,l                             A = 저장 칸 번호
    plx                             ; 1:767F pop hl                             HL = 부품 +1
    stx zL1
    plx
    stx zH1
    dec zL1                         ; 1:7680 dec l
    sax                             ; 1:7681 ld (hl),047h                       종류 7(복원) + bit6(배경을 저장해 둠)
    lda #$47
    sta (zHL1)
    sax
    inc zL1                         ; 1:7683 inc l
    sax                             ; 1:7684 ld (hl),c                          dy 자리에 VRAM Y (스크롤이 더해진 값)
    lda zC1
    sta (zHL1)
    sax
    inc zL1                         ; 1:7685 inc l
    sax                             ; 1:7686 ld (hl),b                          dx 자리에 화면 X
    lda zB1
    sta (zHL1)
    sax
    inc zL1                         ; 1:7687 inc l                              높이와 너비는 그대로 둠
    inc zL1                         ; 1:7688 inc l
    inc zL1                         ; 1:7689 inc l
    sax                             ; 1:768A ld (hl),e                          원본 Y 자리에 저장 위치 Y
    lda zE1
    sta (zHL1)
    sax
    inc zL1                         ; 1:768B inc l
    sax                             ; 1:768C ld (hl),d                          원본 X 자리에 저장 위치 X
    lda zD1
    sta (zHL1)
    sax
    inc zL1                         ; 1:768D inc l
    sta (zHL1)                      ; 1:768E ld (hl),a                          마지막 바이트에 저장 칸 번호
    smb0 zXP                        ; 1:768F ret
    rts

; ---- obj_b_part_copy_page1   원본 1:7690  (원본 파일 3690h)
; 부품 종류 3과 8: VRAM 페이지 1의 그림을 화면에 그대로 복사한다.
z_obj_b_part_copy_page1:
                                    ; 1:7690 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:7691 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$01                        ; 1:7694 ld a,001h                          원본 페이지 1, 대상 페이지 0
    smb0 zXP                        ; 1:7696 jp vdp_copy_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 복사
    jmp vdp_copy_rect_wrap_dy_x

; ---- obj_b_part_copy_page1_transparent   원본 1:7699  (원본 파일 3699h)
; 부품 종류 4: VRAM 페이지 1의 그림을 투명색(색 0)을 빼고 복사한다.
z_obj_b_part_copy_page1_transparent:
                                    ; 1:7699 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:769A call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$48                        ; 1:769D ld a,048h                          원본 페이지 1, 대상 페이지 0, 논리 연산 TIMP
    smb0 zXP                        ; 1:769F jp vdp_copy_logical_wrap_dy        LMMM 복사 (Y가 넘으면 둘로 나눔)
    jmp vdp_copy_logical_wrap_dy_x

; ---- obj_b_part_draw_scan_only   원본 1:76A2  (원본 파일 36A2h)
; 부품 종류 5와 6: 76F8h의 검색으로 간다. EXX 없이 가므로 HL은 부품이 아니라 이 코드의 주소이다.
; 메모리나 화면을 바꾸지 않으므로 효과가 없다.
z_obj_b_part_draw_scan_only:
    jmp z_L_76F8                    ; 1:76A2 jr L_76F8                          읽기만 하는 검색 루프
z_obj_b_part_draw_scan_only_x:
    jmp z_L_76F8_x                  ; 1:76A2 jr L_76F8

; ---- obj_b_part_restore_bg   원본 1:76A4  (원본 파일 36A4h)
; 부품 종류 7: 저장해 둔 배경을 화면에 되돌리고 저장 칸을 반납한다.
; 7662h가 적은 VRAM 위치를 그대로 쓰므로 객체의 현재 좌표나 스크롤을 더하지 않는다.
z_obj_b_part_restore_bg:
                                    ; 1:76A4 exx                                HL = 부품 +1
    lda (zHL1)                      ; 1:76A5 ld e,(hl)                          E = 저장해 둔 VRAM Y
    sta zE1
    inc zL1                         ; 1:76A6 inc l
    lda (zHL1)                      ; 1:76A7 ld d,(hl)                          D = 화면 X
    sta zD1
    inc zL1                         ; 1:76A8 inc l
    lda (zHL1)                      ; 1:76A9 ld c,(hl)                          C = 높이
    sta zC1
    inc zL1                         ; 1:76AA inc l
    lda (zHL1)                      ; 1:76AB ld b,(hl)                          B = 너비
    sta zB1
    inc zL1                         ; 1:76AC inc l
    ldx zD1                         ; 1:76AD push de                            화면 위치를 보관
    phx
    ldx zE1
    phx
    lda (zHL1)                      ; 1:76AE ld e,(hl)                          저장 위치 Y
    sta zE1
    inc zL1                         ; 1:76AF inc l
    lda (zHL1)                      ; 1:76B0 ld d,(hl)                          저장 위치 X
    sta zD1
    inc zL1                         ; 1:76B1 inc l
    lda (zHL1)                      ; 1:76B2 ld a,(hl)                          저장 칸 번호
    ldx zE1                         ; 1:76B3 ex de,hl                           HL = 저장 위치 (복사 원본)
    stx zL1
    ldx zD1
    stx zH1
    plx                             ; 1:76B4 pop de                             DE = 화면 위치 (복사 대상)
    stx zE1
    plx
    stx zD1
    pha                             ; 1:76B5 push af
    php
    lda #$01                        ; 1:76B6 ld a,001h                          원본 페이지 1, 대상 페이지 0
    jsr vdp_copy_rect_wrap_dy_x     ; 1:76B8 call vdp_copy_rect_wrap_dy         배경 복원
    ply                             ; 1:76BB pop af
    pla
    ora #$80                        ; 1:76BC or 080h                            칸 번호를 CB80h 배열의 하위 주소로
    sta zL1                         ; 1:76BE ld l,a
; [이식] 저장 칸 사용표가 RAM의 다른 페이지로 옮겨져서 상위 바이트를 새 자리로 바꿨다 (값은 어셈블러가 계산).
;        원본 1:76BF~76C0: ld h,0cbh
    ldx #>g_spawn_index             ; 1:76BF ld h,hi(0CB00h)
    stx zH1
    cla                             ; 1:76C1 ld (hl),000h                       0 = 빈 저장 칸
    sta (zHL1)
    smb0 zXP                        ; 1:76C3 ret
    rts

; ---- obj_b_part_draw_none_kind9   원본 1:76C4  (원본 파일 36C4h)
; 부품 종류 9: 아무것도 하지 않는다.
z_obj_b_part_draw_none_kind9:
    rmb0 zXP                        ; 1:76C4 ret
    rts
z_obj_b_part_draw_none_kind9_x:
    smb0 zXP                        ; 1:76C4 ret
    rts

; ---- obj_b_part_draw_none_kind10   원본 1:76C5  (원본 파일 36C5h)
; 부품 종류 0Ah: 아무것도 하지 않는다. 75FEh의 점프 대상이기도 하다.
z_obj_b_part_draw_none_kind10:
    rmb0 zXP                        ; 1:76C5 ret
    rts
z_obj_b_part_draw_none_kind10_x:
    smb0 zXP                        ; 1:76C5 ret
    rts

; ---- obj_b_part_fill_rect   원본 1:76D0  (원본 파일 36D0h)
; 부품 종류 0Bh: 사각형을 한 가지 색으로 칠한다. 원본 X 자리의 바이트가 색이다.
z_obj_b_part_fill_rect:
                                    ; 1:76D0 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:76D1 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본 필드
    ldx zL1                         ; 1:76D4 ex de,hl                           HL = 화면 위치, D = 원본 X 필드
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    lda zD1                         ; 1:76D5 ld a,d                             색 바이트 (두 픽셀)
    stz zD1                         ; 1:76D6 ld d,000h                          대상 페이지 0
    smb0 zXP                        ; 1:76D8 jp vdp_fill_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 칠함
    jmp vdp_fill_rect_wrap_dy_x

; ---- obj_b_part_fill_ring   원본 1:76DB  (원본 파일 36DBh)
; 부품 종류 0Ch: 배경 타일 링 버퍼의 사각형을 한 타일로 채운다. 원본 Y 자리의 바이트가 타일 번호이다.
; 화면 그림이 아니라 지형 판정에 쓰는 지도 자료를 바꾼다.
z_obj_b_part_fill_ring:
                                    ; 1:76DB exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params_x ; 1:76DC call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, L = 타일 번호
    lda g_vscroll_px                ; 1:76DF ld a,(g_vscroll_px)                앞에서 더한 세로 스크롤
    eor #$FF                        ; 1:76E2 neg                                부호를 바꿈
    inc a
    clc                             ; 1:76E4 add a,e                            스크롤을 빼서 화면 기준 Y로 되돌림
    adc zE1
    sta zE1                         ; 1:76E5 ld e,a
    lda zB1                         ; 1:76E6 ld a,b                             너비 (픽셀)
    lsr a                           ; 1:76E7 rrca                               8로 나눔
    lsr a                           ; 1:76E8 rrca
    lsr a                           ; 1:76E9 rrca
    and #$1F                        ; 1:76EA and 01fh                           너비 (타일 수)
    sta zB1                         ; 1:76EC ld b,a
    lda zC1                         ; 1:76ED ld a,c                             높이 (픽셀)
    lsr a                           ; 1:76EE rrca                               8로 나눔
    lsr a                           ; 1:76EF rrca
    lsr a                           ; 1:76F0 rrca
    and #$1F                        ; 1:76F1 and 01fh                           높이 (타일 수)
    sta zC1                         ; 1:76F3 ld c,a
    lda zL1                         ; 1:76F4 ld a,l                             채울 타일 번호
    jmp z_ring_fill_tile_rect_x     ; 1:76F5 jp ring_fill_tile_rect             ring_fill_tile_rect가 스크롤을 다시 더함

; HL부터 4바이트 간격으로 B개를 읽어 A 이하인 첫 바이트를 찾는다.
; 부품 종류 5·6에서만 오고, 결과를 쓰는 곳이 없다.
z_L_76F8:
    ldx #<$0004                     ; 1:76F8 ld de,00004h                       읽는 간격 4바이트
    stx zE0
    stz zD0
z_L_76FB:
    cmp (zHL0)                      ; 1:76FB cp (hl)
    bcc r1_76FC                     ; 1:76FC ret nc                             값이 A 이하이면 끝
    rmb0 zXP
    rts
r1_76FC:
    clc                             ; 1:76FD add hl,de                          다음 바이트
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    dec zB0                         ; 1:76FE djnz L_76FB
    bne z_L_76FB
    rmb0 zXP                        ; 1:7700 ret
    rts

; ---- enemy_fire_at_obj   원본 1:7807  (원본 파일 3807h)
; 객체의 현재 위치에서 탄을 쏜다. 탄 종류는 객체 타입으로 tbl_shot_kind_base에서 고른다.
; 입력: IX = 쏘는 객체 A. HL과 DE는 넘겨받은 값이 속도 칸에 들어가지만 종류 2와 4는 다시 계산한다.
; 호출: fire_timer_tick, 뱅크 2와 3의 적 처리.
z_enemy_fire_at_obj:
    ldy #$03                        ; 1:7807 ld c,(ix+003h)                     C = 발사 Y
    lda (zIX),y
    sta zC0
    ldy #$05                        ; 1:780A ld b,(ix+005h)                     B = 발사 X
    lda (zIX),y
    sta zB0
    lda (zIX)                       ; 1:780D ld a,(ix+000h)                     쏘는 객체의 타입
    sta g_scratch+15                ; 1:7810 ld (0e80fh),a                      기록만 함 (읽는 코드를 찾지 못함)
    pha                             ; 1:7813 push af                            타입을 스택으로 넘김
    php
    cla                             ; 1:7814 xor a                              탄 종류 0 = 타입으로 정하라는 뜻
    bra z_L_7818                    ; 1:7815 jr L_7818                          위치 저장부터는 공용

; ---- enemy_fire_params   원본 1:7817  (원본 파일 3817h)
; 종류, 위치, 속도를 지정하여 적 탄을 쏜다. IX는 보존한다.
; 입력: A = 탄 종류, B = X, C = Y, HL = Y 속도, DE = X 속도 (8.8)
; 호출: 뱅크 2 9DBEh(종류 1), 뱅크 3 B65Ah(8방향 탄, 종류 3).
z_enemy_fire_params:
    pha                             ; 1:7817 push af                            탄 종류를 스택으로 넘김
    php

; 두 입구의 공통 부분. 플레이어와 가로세로 모두 30h 미만으로 가까우면 쏘지 않는다.
z_L_7818:
    sta g_scratch                   ; 1:7818 ld (g_scratch),a                   0이면 객체 타입으로 종류를 정함
    ply                             ; 1:781B pop af                             객체 타입 또는 탄 종류
    pla
    ldx zC0                         ; 1:781C ld (0e801h),bc                     발사 위치 (E801h = Y, E802h = X)
    stx g_scratch+1
    ldx zB0
    stx g_scratch+1+1
    ldx zL0                         ; 1:7820 ld (0e805h),hl                     Y 속도
    stx g_scratch+5
    ldx zH0
    stx g_scratch+5+1
    ldx zE0                         ; 1:7823 ld (0e807h),de                     X 속도
    stx g_scratch+7
    ldx zD0
    stx g_scratch+7+1
    sta zH0                         ; 1:7827 ld h,a                             H = 종류 표의 색인으로 쓸 객체 타입
    lda g_shot_near_ok              ; 1:7828 ld a,(g_shot_near_ok)              가까이에서도 쏘도록 허용되었는지 검사
                                    ; 1:782B and a
    bne z_L_783D                    ; 1:782C jr nz,L_783D                       허용이면 거리 검사 생략
    ldx zB0                         ; 1:782E ld d,b                             D = 발사 X
    stx zD0
    ldx zC0                         ; 1:782F ld e,c                             E = 발사 Y
    stx zE0
    jsr z_player_manhattan_distance ; 1:7830 call player_manhattan_distance     D = 가로 거리, E = 세로 거리
    lda zD0                         ; 1:7833 ld a,d
    cmp #$30                        ; 1:7834 cp 030h                            48픽셀
    bcs z_L_783D                    ; 1:7836 jp nc,L_783D                       가로로 충분히 멂
    lda zE0                         ; 1:7839 ld a,e                             세로 거리
    cmp #$30                        ; 1:783A cp 030h
    bcs r1_783C                     ; 1:783C ret c                              둘 다 48픽셀 미만이면 쏘지 않음
    rts
r1_783C:
z_L_783D:
    ldx zIX+1                       ; 1:783D push ix
    phx
    ldx zIX
    phx
    jsr z_enemy_shot_spawn          ; 1:783F call enemy_shot_spawn              빈 칸이 있으면 탄을 만듦
    plx                             ; 1:7842 pop ix
    stx zIX
    plx
    stx zIX+1
    rts                             ; 1:7844 ret

; ---- shot1_setup_given_velocity   원본 1:78D5  (원본 파일 38D5h)
; 탄 종류 1의 초기화. enemy_shot_spawn이 이미 HL/DE로 받은 속도를 넣었으므로 할 일이 없다.
z_shot1_setup_given_velocity:
    rts                             ; 1:78D5 ret

; ---- shot2_setup_aimed   원본 1:78D6  (원본 파일 38D6h)
; 탄 종류 2의 초기화. 기본 속력 58h(+랭크)로 플레이어를 향하는 속도를 넣는다.
; 입력: IX = 탄 객체. 끝은 set_vy로 점프한다.
z_shot2_setup_aimed:
    jsr z_calc_aimed_velocity       ; 1:78D6 call calc_aimed_velocity           HL = Y 속도, DE = X 속도
    jsr z_set_vx                    ; 1:78D9 call set_vx                        DE를 +09h/+0Ah(X 속도)에
    ldx zL0                         ; 1:78DC ex de,hl                           set_vy가 받는 DE로 Y 속도를 옮김
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    bra z_set_vy                    ; 1:78DD jp set_vy

; ---- shot3_setup_wall_pass_area13   원본 1:78E0  (원본 파일 38E0h)
; 탄 종류 3의 초기화. 지역 13h(스테이지 2의 보스 구역)에서만 탄이 지형을 통과하게 한다. 속도는 받은 값 그대로다.
z_shot3_setup_wall_pass_area13:
    lda g_area                      ; 1:78E0 ld a,(g_area)
    cmp #$13                        ; 1:78E3 cp 013h                            13h = 지역 19, 스테이지 2 보스 구역
    beq r1_78E5                     ; 1:78E5 ret nz                             다른 지역이면 보통 탄과 같음
    rts
r1_78E5:
    ldy #$11                        ; 1:78E6 ld (ix+011h),001h                  +11h bit0 = 1: 적 탄 갱신(77BBh)이 지형 검사를 건너뜀
    lda #$01
    sta (zIX),y
    rts                             ; 1:78EA ret

; ---- objA_30_init_motion   원본 1:78EB  (원본 파일 38EBh)
; 아래로 떨어지면서 플레이어 쪽으로 가속하는 움직임을 넣는다. 탄 종류 4와 객체 타입 30h(뱅크 3 ADDBh)가 함께 쓴다.
; 입력: IX = 객체. 파괴: A, BC, DE, HL, AF'.
; cmp_player_x는 거리가 아니라 플레이어 X 자체를 돌려주므로, 아래의 10h 비교도 거리가 아니라 X 좌표로 한다.
; 거리 비교를 하려던 것으로 보인다(추정). 플레이어가 오른쪽이면서 X < 10h이거나, 왼쪽이면서 X = 0 또는 X > F0h일 때만
; 가속이 꺼진다.
z_objA_30_init_motion:
    ldx #<(d_tbl_motion_30)         ; 1:78EB ld hl,tbl_motion_30                Y 속도 0500h, X 가속도 0010h, 모양 3Dh
    stx zL0
    ldx #>(d_tbl_motion_30)
    stx zH0
    jsr z_obj_load_motion_template  ; 1:78EE call obj_load_motion_template      11바이트를 IX+07h~11h에 복사
    jsr z_cmp_player_x              ; 1:78F1 call cmp_player_x                  A = 플레이어 X(거리 아님), carry = 플레이어가 왼쪽
    bcc z_L_78FD                    ; 1:78F4 jr nc,L_78FD                       오른쪽이거나 같은 X면 가속도 부호 그대로
    eor #$FF                        ; 1:78F6 neg                                왼쪽: A = -플레이어 X
    inc a
    sta zA2                         ; 1:78F8 ex af,af'                          neg_ax가 A를 깨므로 AF'에 보관
    jsr z_neg_ax                    ; 1:78F9 call neg_ax                        X 가속도(+0Eh/+0Fh) 부호 반전
    ldx zA2                         ; 1:78FC ex af,af'                          A = -플레이어 X로 되돌림
    sta zA2
    txa
z_L_78FD:
    cmp #$10                        ; 1:78FD cp 010h                            거리로 여긴 듯한 비교지만 실제로는 X 좌표
    bcc r1_78FF                     ; 1:78FF ret nc                             10h 이상이면 가속 유지
    rts
r1_78FF:
    ldy #$0B                        ; 1:7900 ld (ix+00bh),000h                  +0Bh = 0: 가속도 적용 끔
    sax
    cla
    sta (zIX),y
    sax
    rts                             ; 1:7904 ret

; ---- set_vy   원본 1:792A  (원본 파일 392Ah)
; 객체의 Y 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 아래가 양수). 여러 뱅크에서 부른다.
z_set_vy:
    ldy #$07                        ; 1:792A ld (ix+007h),e                     +07h = Y 속도 소수부
    sax
    lda zE0
    sta (zIX),y
    sax
    ldy #$08                        ; 1:792D ld (ix+008h),d                     +08h = Y 속도 정수부
    sax
    lda zD0
    sta (zIX),y
    sax
    rts                             ; 1:7930 ret

; ---- set_vx   원본 1:7931  (원본 파일 3931h)
; 객체의 X 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 오른쪽이 양수). 여러 뱅크에서 부른다.
z_set_vx:
    ldy #$09                        ; 1:7931 ld (ix+009h),e                     +09h = X 속도 소수부
    sax
    lda zE0
    sta (zIX),y
    sax
    ldy #$0A                        ; 1:7934 ld (ix+00ah),d                     +0Ah = X 속도 정수부
    sax
    lda zD0
    sta (zIX),y
    sax
    rts                             ; 1:7937 ret

; ---- item_fx_02_screen_clear   원본 1:7F04  (원본 파일 3F04h)
; 아이템 02h(붉은 잎): 화면의 적 일괄 파괴를 요청한다. 보유 칸은 늘리지 않는다.
; 다음 플레이 틱에 mass_destroy_latch(666Eh)가 g_screen_clear_now로 옮기고 효과음 21h를 낸다.
z_item_fx_02_screen_clear:
    lda #$01                        ; 1:7F04 ld a,001h
    sta g_mass_destroy_req          ; 1:7F06 ld (g_mass_destroy_req),a          요청만 남김
    rts                             ; 1:7F09 ret

; ---- item_fx_0D_scroll_stop   원본 1:7F0A  (원본 파일 3F0Ah)
; 아이템 0Dh(모래시계): 5Ah틱 동안 스크롤을 멈춘다. scroll_update가 타이머를 줄이고, 끝나면 원래 곡을 되살린다.
; 사운드 4Ch는 연주 중이던 채널을 저장하고 시작하는 곡이다.
z_item_fx_0D_scroll_stop:
    jsr z_item_count_inc            ; 1:7F0A call item_count_inc                HL = 이 아이템의 칸(g_scroll_stop_timer)
    lda #$5A                        ; 1:7F0D ld (hl),05ah                       90틱. 늘린 개수는 이 값으로 덮어씀
    sta (zHL0)
    lda g_snd_save_lock             ; 1:7F0F ld a,(g_snd_save_lock)             이미 다른 곡 위에 겹쳐 연주 중인가
                                    ; 1:7F12 or a
    beq r1_7F13                     ; 1:7F13 ret nz                             그렇다면 곡을 다시 시작하지 않음
    rts
r1_7F13:
    lda #$4C                        ; 1:7F14 ld a,04ch                          스크롤 정지 중의 곡
    jmp sound_request_filtered      ; 1:7F16 jp sound_request_filtered

; ---- item_fx_03_invincible   원본 1:7F19  (원본 파일 3F19h)
; 아이템 03h(항아리): 무적 타이머를 건다. 몸통 공격은 해제된다(두 효과는 함께 켜지지 않는다).
z_item_fx_03_invincible:
    cla                             ; 1:7F19 xor a                              두 타이머는 함께 켜지지 않음
    sta g_ram_timer                 ; 1:7F1A ld (g_ram_timer),a                 몸통 공격 해제
    bra z_item_fx_set_timer_13      ; 1:7F1D jr item_fx_set_timer_13            C = 03h이므로 g_invincible_timer에 0Dh

; ---- item_fx_05_ram_invincible   원본 1:7F1F  (원본 파일 3F1Fh)
; 아이템 05h(호리병): 몸통 공격 타이머를 건다. 무적은 해제된다. 아래 item_fx_set_timer_13로 이어진다.
z_item_fx_05_ram_invincible:
    cla                             ; 1:7F1F xor a
    sta g_invincible_timer          ; 1:7F20 ld (g_invincible_timer),a          무적 해제. 이어서 g_ram_timer에 0Dh

; ---- item_fx_set_timer_13   원본 1:7F23  (원본 파일 3F23h)
; 아이템 칸을 타이머로 써서 0Dh를 넣는다. 입력: C = 번호(03h, 05h, 07h). 07h의 칸(C868h)을 읽는 코드는 찾지 못함.
; 03h와 05h의 타이머는 32프레임마다 1씩 준다(뱅크 2 8967h). 이름의 0D는 아이템 번호가 아니라 넣는 값이다.
z_item_fx_set_timer_13:
    jsr z_item_count_inc            ; 1:7F23 call item_count_inc                HL = 이 번호의 칸
    lda #$0D                        ; 1:7F26 ld (hl),00dh                       0Dh × 32프레임. 늘린 개수는 덮어씀
    sta (zHL0)
    lda #$18                        ; 1:7F28 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F2A jp sound_request_filtered

; ---- item_fx_counter_01_0C   원본 1:7F2D  (원본 파일 3F2Dh)
; 아이템 01h(신발, 이동 속도 단계)와 0Ch(효과를 읽는 코드 없음): 개수만 늘린다.
z_item_fx_counter_01_0C:
    jsr z_item_count_inc            ; 1:7F2D call item_count_inc                한도: 01h는 3, 0Ch는 1
    bcc r1_7F30                     ; 1:7F30 call c,noop_hook_item_counter      늘었을 때 부르지만 내용이 없는 루틴
    jsr z_noop_hook_item_counter
r1_7F30:
    lda #$18                        ; 1:7F33 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F35 jp sound_request_filtered

; ---- item_fx_0A_0B_map   원본 1:7F38  (원본 파일 3F38h)
; 아이템 0Ah(지역 지도)와 0Bh(스테이지 지도): 사용 횟수를 늘리고 현재 스테이지의 비트를 켠다.
; 횟수가 한도(6)에 닿아 있으면 비트도 켜지 않고 소리도 내지 않는다.
z_item_fx_0A_0B_map:
    jsr z_item_count_inc            ; 1:7F38 call item_count_inc                HL = g_area_map_uses 또는 g_stage_map_count
    bcs r1_7F3B                     ; 1:7F3B ret nc                             한도에 닿아 있음
    rts
r1_7F3B:
    inc zL0                         ; 1:7F3C inc hl                             다음 바이트 = 지도를 얻은 스테이지 비트
    bne m1_7F3C
    inc zH0
m1_7F3C:
    lda g_stage                     ; 1:7F3D ld a,(g_stage)
    sta zB0                         ; 1:7F40 ld b,a                             B = 스테이지 번호(1~6)
    jsr z_bit_mask_from_index       ; 1:7F41 call bit_mask_from_index           A = 1 << (스테이지 - 1)
    ora (zHL0)                      ; 1:7F44 or (hl)                            이미 얻은 스테이지에 더함
    sta (zHL0)                      ; 1:7F45 ld (hl),a                          지도를 볼 수 있는 스테이지 기록
    lda #$18                        ; 1:7F46 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F48 jp sound_request_filtered

; ---- item_fx_0E_warp_ticket   원본 1:7F4B  (원본 파일 3F4Bh)
; 아이템 0Eh(나침반): 스테이지 이동권(g_warp_tickets)을 늘린다.
z_item_fx_0E_warp_ticket:
    jsr z_item_count_inc            ; 1:7F4B call item_count_inc                한도 1
    lda #$18                        ; 1:7F4E ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F50 jp sound_request_filtered

; ---- item_fx_count_only   원본 1:7F53  (원본 파일 3F53h)
; 아이템 06h, 08h, 09h: 칸의 수만 늘린다. 09h는 g_keep_equip_stock(장비 유지)이다.
; 06h와 08h(깃털)는 item_spawn_kind가 객체 A 2Dh/2Eh로 바꾸어 내보내므로 보통 이 길로 오지 않는다.
z_item_fx_count_only:
    jsr z_item_count_inc            ; 1:7F53 call item_count_inc                한도: 06h와 08h는 C8h, 09h는 5
    lda #$18                        ; 1:7F56 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F58 jp sound_request_filtered

; ---- item_fx_04_shot_power   원본 1:7FA1  (원본 파일 3FA1h)
; 아이템 04h(붉은 벌레): 사격 단계를 올리고 탄 성능을 다시 정한다. 아래 shot_power_apply로 이어진다.
z_item_fx_04_shot_power:
    jsr z_item_count_inc            ; 1:7FA1 call item_count_inc                g_shot_power + 1 (한도 3)
    lda #$18                        ; 1:7FA4 ld a,018h                          효과음 18h
    jsr sound_request_filtered      ; 1:7FA6 call sound_request_filtered

; ---- shot_power_apply   원본 1:7FA9  (원본 파일 3FA9h)
; 사격 단계에 맞는 동시 발사 수와 탄 수명을 정한다. 입력: g_shot_power. 파괴: A, DE, HL.
; 단계의 범위 검사는 없다. 뱅크 1(데모), 2(자동 연사), 6(암호, 키워드)에서도 부른다.
z_shot_power_apply:
    lda g_shot_power                ; 1:7FA9 ld a,(g_shot_power)                사격 단계 (0~2가 정상 항목)
    ldx #<(d_tbl_shot_power)        ; 1:7FAC ld de,tbl_shot_power
    stx zE0
    ldx #>(d_tbl_shot_power)
    stx zD0
    jsr z_read_word_table_de        ; 1:7FAF call read_word_table_de            E = 동시 발사 수, D = 수명
    lda zE0                         ; 1:7FB2 ld a,e
    sta g_shot_max                  ; 1:7FB3 ld (g_shot_max),a                  화면에 함께 있을 수 있는 탄 수
    lda zD0                         ; 1:7FB6 ld a,d
    sta g_shot_lifetime             ; 1:7FB7 ld (g_shot_lifetime),a             탄 수명(틱)
    rts                             ; 1:7FBA ret

; ---- objB_upd_01   원본 2:801B  (원본 파일 401Bh)
; 객체 B 종류 1 갱신: 아래로 지나가는 스프라이트를 가린다.
; 사각형 크기(폭 40h, 높이 38h)를 정해 objB_mask_sprites_in_rect로 이어진다. 호출: 뱅크 1의 객체 B 갱신 표.
z_objB_upd_01:
    jsr z_objB_flush_pending_parts  ; 2:801B call objB_flush_pending_parts      다시 그릴 부품이 있으면 표시한다
    bcc r2_801E                     ; 2:801E ret c                              carry = 그릴 부품이 남아 있던 틱. 가림은 다음 틱부터
    rts
r2_801E:
    ldx #<$4038                     ; 2:801F ld bc,04038h                       B = 폭 40h, C = 높이 38h
    stx zC0
    ldx #>$4038
    stx zB0
    jmp z_objB_mask_sprites_in_rect ; 2:8022 jp objB_mask_sprites_in_rect       가리고 돌아감

; ---- objB_upd_03   원본 2:8025  (원본 파일 4025h)
; 객체 B 종류 3 갱신: 보스가 주는 영목(아이템 1Ch~20h)으로 열리는 문.
; +1(상태)로 바로 뒤의 표를 골라 뛴다. 종류 2와는 상태 0에서 확인하는 아이템만 다르다.
z_objB_upd_03:
    jsr z_objB_flush_pending_parts  ; 2:8025 call objB_flush_pending_parts      다시 그릴 부품이 있으면 표시한다
    bcc r2_8028                     ; 2:8028 ret c                              그릴 것이 있던 틱은 여기서 끝
    rts
r2_8028:
    ldy #$01                        ; 2:8029 ld a,(ix+001h)                     +1 = 문의 상태 (0~3)
    lda (zIX),y
    asl a                           ; 2:802C call jump_inline_table             뒤따르는 표로 분기. 돌아오지 않음
    tax
    jmp (t_2_802C,x)

; ---- objB_upd_02   원본 2:8037  (원본 파일 4037h)
; 객체 B 종류 2 갱신: 숨은 영목(아이템 16h~1Bh)으로 열리는 문.
; +1(상태)로 바로 뒤의 표를 골라 뛴다.
z_objB_upd_02:
    jsr z_objB_flush_pending_parts  ; 2:8037 call objB_flush_pending_parts      다시 그릴 부품이 있으면 표시한다
    bcc r2_803A                     ; 2:803A ret c                              그릴 것이 있던 틱은 여기서 끝
    rts
r2_803A:
    ldy #$01                        ; 2:803B ld a,(ix+001h)                     +1 = 문의 상태 (0~3)
    lda (zIX),y
    asl a                           ; 2:803E call jump_inline_table             뒤따르는 표로 분기
    tax
    jmp (t_2_803E,x)

; ---- objB_door_key_boss_room   원본 2:8049  (원본 파일 4049h)
; 종류 4(보스 구역 입구) 상태 0: 아이템 10h~15h 칸을 골라 objB_door_wait_item으로 간다.
z_objB_door_key_boss_room:
    ldx #<g_item_boss_door_keys     ; 2:8049 ld hl,g_item_boss_door_keys        스테이지 1의 칸 = 아이템 10h
    stx zL0
    ldx #>g_item_boss_door_keys
    stx zH0
    bra z_objB_door_wait_item       ; 2:804C jr objB_door_wait_item

; ---- objB_door_key_c8bc   원본 2:804E  (원본 파일 404Eh)
; 종류 3 문 상태 0: 아이템 1Ch~20h 칸을 골라 objB_door_wait_item으로 간다.
; 칸은 스테이지 1~5용 다섯 개뿐이다. 스테이지 6에는 종류 3 문이 배치되어 있지 않다.
z_objB_door_key_c8bc:
    ldx #<g_item_door3_keys         ; 2:804E ld hl,g_item_door3_keys            스테이지 1의 칸 = 아이템 1Ch
    stx zL0
    ldx #>g_item_door3_keys
    stx zH0
    bra z_objB_door_wait_item       ; 2:8051 jr objB_door_wait_item

; ---- objB_door_key_c8a4   원본 2:8053  (원본 파일 4053h)
; 종류 2 문 상태 0: 아이템 16h~1Bh 칸을 골라 바로 아래 objB_door_wait_item으로 이어진다.
z_objB_door_key_c8a4:
    ldx #<g_item_door2_keys         ; 2:8053 ld hl,g_item_door2_keys            스테이지 1의 칸 = 아이템 16h
    stx zL0
    ldx #>g_item_door2_keys
    stx zH0

; ---- objB_door_wait_item   원본 2:8056  (원본 파일 4056h)
; 현재 스테이지의 영목을 가졌으면 문의 상태를 1 올린다. 없으면 그대로 둔다.
; 입력: HL = 스테이지 1에 해당하는 아이템 칸. 칸은 스테이지마다 4바이트 간격이다. 파괴: A, HL, F
z_objB_door_wait_item:
    lda g_stage                     ; 2:8056 ld a,(g_stage)                     스테이지 번호 1~6
    dec a                           ; 2:8059 dec a                              0부터 세는 번호로
    asl a                           ; 2:805A add a,a                            두 배
    asl a                           ; 2:805B add a,a                            x4 = 아이템 칸 간격
    jsr z_add_hl_a                  ; 2:805C call add_hl_a                      HL = 현재 스테이지의 영목 칸
    lda (zHL0)                      ; 2:805F ld a,(hl)
                                    ; 2:8060 or a                               0 = 아직 없음
    bne r2_8061                     ; 2:8061 ret z                              없으면 계속 닫힌 채
    rts
r2_8061:
    bra z_L_809E                    ; 2:8062 jr L_809E                          다음 상태(열기)로

; ---- objB_door_open_anim   원본 2:8064  (원본 파일 4064h)
; 문 상태 1: 단색 틈(부품 1)을 가운데에서 양쪽으로 넓혀 문이 열리는 모습을 만든다.
; 한 걸음마다 폭 +2, 왼쪽 시작점 -1. 폭 1, 시작점 10h에서 출발해 시작점이 4가 되면 다음 상태로 간다.
z_objB_door_open_anim:
    ldy #$46                        ; 2:8064 ld a,(ix+046h)                     +46h = 다시 그릴 부품 표시 (bit7~4 = 부품 0~3)
    lda (zIX),y
                                    ; 2:8067 or a
    beq r2_8068                     ; 2:8068 ret nz                             지난 걸음을 아직 그리지 않았으면 기다림
    rts
r2_8068:
    lda #$40                        ; 2:8069 ld (ix+046h),040h                  bit6 = 부품 1을 다시 그림
    sta (zIX),y
    ldy #$28                        ; 2:806D ld (ix+028h),00bh                  +28h = 부품 1의 종류. 0Bh = 단색으로 사각형 채우기
    lda #$0B
    sta (zIX),y
    ldy #$2C                        ; 2:8071 inc (ix+02ch)                      +2Ch = 부품 1의 폭, +2
    lda (zIX),y
    inc a
    sta (zIX),y
    lda (zIX),y                     ; 2:8074 inc (ix+02ch)
    inc a
    sta (zIX),y
    ldy #$2A                        ; 2:8077 dec (ix+02ah)                      +2Ah = 부품 1의 가로 위치, -1
    lda (zIX),y
    dec a
    sta (zIX),y
    lda (zIX),y                     ; 2:807A ld a,(ix+02ah)
    cmp #$04                        ; 2:807D cp 004h                            4까지 왔으면 (폭 19h) 다 열림
    beq z_L_809E                    ; 2:807F jr z,L_809E                        다음 상태로
    ldy #$2C                        ; 2:8081 ld a,(ix+02ch)                     폭으로 첫 걸음인지 확인
    lda (zIX),y
    cmp #$03                        ; 2:8084 cp 003h                            1 + 2 = 첫 걸음
    beq r2_8086                     ; 2:8086 ret nz                             첫 걸음에만 소리를 낸다
    rts
r2_8086:
    lda #$23                        ; 2:8087 ld a,023h                          23h = 문이 열리는 효과음
    jmp sound_request_filtered      ; 2:8089 jp sound_request_filtered

; ---- objB_door_clear_terrain   원본 2:808C  (원본 파일 408Ch)
; 문 상태 2: 문이 있던 자리의 지형을 타일 0으로 채워 지나갈 수 있게 한다.
; 범위는 (X+8, Y-20h)부터 가로 2타일, 세로 5타일(16x40픽셀). 화면 그림이 아니라 지도 링 버퍼를 바꾼다.
z_objB_door_clear_terrain:
    ldx #<$0205                     ; 2:808C ld bc,00205h                       B = 가로 2타일, C = 세로 5타일
    stx zC0
    ldx #>$0205
    stx zB0
    jsr z_obj_b_get_pos_de          ; 2:808F call obj_b_get_pos_de              D = 객체 X, E = 객체 Y
    lda zD0                         ; 2:8092 ld a,d
    clc                             ; 2:8093 add a,008h                         문틀 안쪽으로 8픽셀
    adc #$08
    sta zD0                         ; 2:8095 ld d,a
    lda zE0                         ; 2:8096 ld a,e
    clc                             ; 2:8097 add a,0e0h                         0E0h = -20h, 문의 위쪽부터
    adc #$E0
    sta zE0                         ; 2:8099 ld e,a
    cla                             ; 2:809A xor a                              타일 0
    jsr z_ring_fill_tile_rect       ; 2:809B call ring_fill_tile_rect           링 버퍼의 사각형을 타일 0으로

; 문의 공통 마무리: 상태(+1)를 하나 올린다. 상태 0과 1에서도 이리로 온다.
z_L_809E:
    ldy #$01                        ; 2:809E inc (ix+001h)                      +1 = 상태
    lda (zIX),y
    inc a
    sta (zIX),y
    rts                             ; 2:80A1 ret

; ---- objB_door_st3_mask_sprites   원본 2:80A2  (원본 파일 40A2h)
; 문 상태 3(종류 2, 3): 열린 문 안쪽에 들어간 스프라이트를 계속 가린다.
z_objB_door_st3_mask_sprites:
    ldx #<$2020                     ; 2:80A2 ld bc,02020h                       B = 폭 20h, C = 높이 20h
    stx zC0
    ldx #>$2020
    stx zB0
    jmp z_objB_mask_sprites_in_rect ; 2:80A5 jr objB_mask_sprites_in_rect

; ---- objB_upd_04   원본 2:80A7  (원본 파일 40A7h)
; 객체 B 종류 4 갱신: 보스 구역 입구. 숨은 영목(아이템 10h~15h)으로 열린다.
; 상태 3에서 플레이어가 들어오면 보스 구역으로 옮긴다.
z_objB_upd_04:
    jsr z_objB_flush_pending_parts  ; 2:80A7 call objB_flush_pending_parts      다시 그릴 부품이 있으면 표시한다
    bcc r2_80AA                     ; 2:80AA ret c                              그릴 것이 있던 틱은 여기서 끝
    rts
r2_80AA:
    ldy #$01                        ; 2:80AB ld a,(ix+001h)                     +1 = 문의 상태 (0~3)
    lda (zIX),y
    asl a                           ; 2:80AE call jump_inline_table             뒤따르는 표로 분기
    tax
    jmp (t_2_80AE,x)

; ---- objB_boss_door_st3_enter   원본 2:80B9  (원본 파일 40B9h)
; 보스 구역 입구 상태 3: 스프라이트를 가리면서, 플레이어가 문 안에 들어오면 지역을 옮긴다.
; gate_warp는 +14h(관문 번호)의 목적지를 재시작 기록에 넣고 지역 변경을 요청한다.
; 끝에 ret이 없고 바로 아래 clear_timed_item_effects로 이어져 시간제 아이템 효과도 함께 끝난다.
z_objB_boss_door_st3_enter:
    ldx #<$2020                     ; 2:80B9 ld bc,02020h                       B = 폭 20h, C = 높이 20h
    stx zC0
    ldx #>$2020
    stx zB0
    jsr z_objB_mask_sprites_in_rect ; 2:80BC call objB_mask_sprites_in_rect     문 안쪽의 스프라이트를 가림
    lda g_player_state              ; 2:80BF ld a,(g_player_state)
    cmp #$02                        ; 2:80C2 cp 002h                            2 = 사망 중
    bne r2_80C4                     ; 2:80C4 ret z                              사망 중이면 옮기지 않음
    rts
r2_80C4:
    ldx #<$FFE0                     ; 2:80C5 ld de,0ffe0h                       D = -1, E = -20h: 객체 기준 판정 상자의 시작점
    stx zE0
    ldx #>$FFE0
    stx zD0
    jsr z_player_in_rect_of_obj     ; 2:80C8 call player_in_rect_of_obj         상자 크기는 +16h(폭 40h) x +15h(높이 20h)
    bcs r2_80CB                     ; 2:80CB ret nc                             carry = 안에 있음
    rts
r2_80CB:
    jsr z_gate_warp                 ; 2:80CC call gate_warp                     관문 +14h의 목적지로 지역 변경 요청

; ---- clear_timed_item_effects   원본 2:80CF  (원본 파일 40CFh)
; 시간제 아이템 효과(무적, 몸통 공격, 스크롤 정지)와 아이템 0Ch 칸을 모두 끈다.
; 저장해 둔 사운드 채널 0~2의 번호도 지운다. 파괴: A, B, F
; g_snd_save_lock은 스크롤 정지 효과가 없던 때만 지운다. 효과 중이었다면 잠금이 남는다.
; 호출: 보스 구역 입구(위에서 이어짐), 보스 구역 출구, 스테이지 이동, 뱅크 6의 암호 처리.
; 다른 판본(antxiko/Hinotori-disassembly의 ROM)에는 80E4h의 jr이 없어 잠금을 항상 지운다.
z_clear_timed_item_effects:
    lda g_scroll_stop_timer         ; 2:80CF ld a,(g_scroll_stop_timer)         지우기 전에 스크롤 정지 타이머를 기억
    sta zB0                         ; 2:80D2 ld b,a
    cla                             ; 2:80D3 xor a
    sta g_invincible_timer          ; 2:80D4 ld (g_invincible_timer),a          무적 끝
    sta g_ram_timer                 ; 2:80D7 ld (g_ram_timer),a                 몸통 공격 끝
    sta g_item_0c                   ; 2:80DA ld (g_item_0c),a                   아이템 0Ch 칸
    sta g_scroll_stop_timer         ; 2:80DD ld (g_scroll_stop_timer),a         스크롤 정지 끝
    lda zB0                         ; 2:80E0 ld a,b
                                    ; 2:80E1 or a                               스크롤 정지 중이었는지 판정
    cla                             ; 2:80E2 ld a,000h                          ld는 플래그를 바꾸지 않으므로 위 판정이 유지됨
    bne z_L_80E9                    ; 2:80E4 jr nz,L_80E9                       정지 중이었으면 잠금은 그대로 둔다
    sta g_snd_save_lock             ; 2:80E6 ld (g_snd_save_lock),a             채널 저장 잠금 해제
z_L_80E9:
    sta g_snd_saved0_id             ; 2:80E9 ld (g_snd_saved0_id),a             저장된 채널 0의 사운드 번호 = 없음
    sta g_snd_saved1_id             ; 2:80EC ld (g_snd_saved1_id),a             저장된 채널 1도 없음
    sta g_snd_saved2_id             ; 2:80EF ld (g_snd_saved2_id),a             저장된 채널 2도 없음
    rts                             ; 2:80F2 ret

; ---- objB_upd_05   원본 2:80F3  (원본 파일 40F3h)
; 객체 B 종류 5 갱신: 보스 구역 출구(세계 지도의 화살표에 해당).
; 플레이어가 들어오면 화면을 끄고 효과음 55h를 낸 뒤 60틱 후 +14h의 관문으로 옮긴다.
; 다른 종류와 달리 다시 그릴 부품이 있던 틱에도 판정을 계속한다.
z_objB_upd_05:
    jsr z_objB_flush_pending_parts  ; 2:80F3 call objB_flush_pending_parts      carry 결과를 보지 않는다
    ldy #$01                        ; 2:80F6 ld a,(ix+001h)                     +1 = 상태 (0 대기, 1 나가는 중)
    lda (zIX),y
                                    ; 2:80F9 or a
    bne z_L_8115                    ; 2:80FA jr nz,L_8115                       이미 나가는 중
    ldx #<$FFD8                     ; 2:80FC ld de,0ffd8h                       D = -1, E = -28h: 판정 상자의 시작점
    stx zE0
    ldx #>$FFD8
    stx zD0
    jsr z_player_in_rect_of_obj     ; 2:80FF call player_in_rect_of_obj         상자 크기는 +16h(폭 40h) x +15h(높이 10h)
    bcs r2_8102                     ; 2:8102 ret nc                             carry = 안에 있음
    rts
r2_8102:
    ldy #$01                        ; 2:8103 inc (ix+001h)                      나가는 중으로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$06                        ; 2:8106 ld (ix+006h),03ch                  +6 = 대기 타이머, 60틱
    lda #$3C
    sta (zIX),y
    jsr screen_disable              ; 2:810A call screen_disable                화면 표시를 끔
    jsr z_clear_timed_item_effects  ; 2:810D call clear_timed_item_effects      무적 등 시간제 효과를 끝냄
    lda #$55                        ; 2:8110 ld a,055h                          55h = 보스 구역 출구의 소리
    jmp sound_request_filtered      ; 2:8112 jp sound_request_filtered

; 나가는 중: 60틱을 기다린 뒤 지역을 옮긴다.
z_L_8115:
    ldy #$06                        ; 2:8115 dec (ix+006h)
    lda (zIX),y
    dec a
    sta (zIX),y
    beq r2_8118                     ; 2:8118 ret nz                             아직 대기
    rts
r2_8118:
    jmp z_gate_warp                 ; 2:8119 jp gate_warp                       관문 +14h의 목적지로 지역 변경 요청

; ---- objB_mask_sprites_in_rect   원본 2:811C  (원본 파일 411Ch)
; 객체 B 근처의 사각형에 들어온 스프라이트를 가린다. 32개 전부를 검사하며 끝은 L_812D에 있다.
; 입력: IX = 객체 B, B = 폭, C = 높이. 파괴: A, DE, HL, F
; 사각형 위쪽을 T = 객체 Y-30h로 두면 실제로 지워지는 줄은 T+10h부터 T+C-1까지다.
z_objB_mask_sprites_in_rect:
    jsr z_obj_b_get_pos_de          ; 2:811C call obj_b_get_pos_de              D = 객체 X, E = 객체 Y
    lda zE0                         ; 2:811F ld a,e
    sec                             ; 2:8120 sub 030h                           T = 객체 Y - 30h
    sbc #$30
    sta zE0                         ; 2:8122 ld e,a
    bra z_L_812D                    ; 2:8123 jp L_812D                          아래 짧은 루틴을 건너뛰어 계속

; objB_mask_sprites_in_rect의 뒷부분: 스프라이트 32개를 하나씩 검사한다.
z_L_812D:
    lda #$20                        ; 2:812D ld a,020h                          비교할 때 음수를 피하려고 양쪽에 20h를 더한다
    clc                             ; 2:812F add a,e
    adc zE0
    sta zE0                         ; 2:8130 ld e,a
    lda #$02                        ; 2:8131 ld a,002h                          2틱 동안 유지
    sta g_sprite_mask_timer         ; 2:8133 ld (g_sprite_mask_timer),a         객체 A의 스프라이트 색을 다시 쓰게 해서 가린 색이 남지 않게 한다
    ldx #<g_sprite_attrs            ; 2:8136 ld hl,g_sprite_attrs               속성 버퍼 첫 항목 (Y, X, 패턴, 0)
    stx zL0
    ldx #>g_sprite_attrs
    stx zH0
z_L_8139:
    jsr z_mask_sprite_lines_in_rect ; 2:8139 call mask_sprite_lines_in_rect     겹치는 줄을 지움
    inc zL0                         ; 2:813C inc l                              다음 항목으로 (항목당 4바이트)
    inc zL0                         ; 2:813D inc l
    inc zL0                         ; 2:813E inc l
    inc zL0                         ; 2:813F inc l
    lda zL0                         ; 2:8140 ld a,l
    and #$7F                        ; 2:8141 and 07fh                           80h바이트 = 32개를 다 돌면 0
    bne z_L_8139                    ; 2:8143 jr nz,L_8139
    rts                             ; 2:8145 ret

; ---- objB_init_05   원본 2:81AA  (원본 파일 41AAh)
; 객체 B 종류 5(보스 구역 출구) 생성: 부품을 싣고 위치, 관문 번호, 판정 상자를 정한다.
; 부품 1에는 82D3h를 읽고, 이어서 부품 2를 읽을 때 DE가 82DBh로 넘어가 코드 8바이트를 자료로 싣는다.
; 그 첫 바이트는 21h라서 그리기 표시(bit7)가 꺼져 있고 +46h도 부품 2를 켜지 않으므로 그려지지 않는다.
z_objB_init_05:
    jsr z_obj_b_init_slot           ; 2:81AA call obj_b_init_slot               칸을 지우고 종류를 기록, Y는 F8h로 시작
    ldy #$46                        ; 2:81AD ld (ix+046h),080h                  bit7 = 부품 0을 그림
    lda #$80
    sta (zIX),y
    ldx #<(d_objB_part_rec_82BE)    ; 2:81B1 ld de,objB_part_rec_82BE           부품 0 자료: 화면 위쪽 그림
    stx zE0
    ldx #>(d_objB_part_rec_82BE)
    stx zD0
    jsr z_obj_b_load_part           ; 2:81B4 call obj_b_load_part               +20h에 7바이트를 싣고 표시 바이트는 0
    ldx #<(d_objB_part_rec_82D3)    ; 2:81B7 ld de,objB_part_rec_82D3           부품 1 자료 (단색 채우기)
    stx zE0
    ldx #>(d_objB_part_rec_82D3)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:81BA call obj_b_load_next_part
    jsr z_obj_b_load_next_part      ; 2:81BD call obj_b_load_next_part          버그: DE가 82DBh(코드)로 넘어간 상태에서 부품 2를 읽음
    jsr z_obj_b_list_terminate      ; 2:81C0 call obj_b_list_terminate          부품 목록의 끝 표시
    ldx #<(d_tbl_objB_place)        ; 2:81C3 ld hl,tbl_objB_place               배치 표
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
    jsr z_object_b_place_by_param   ; 2:81C6 call object_b_place_by_param       X와 부품 0의 그림 위치를 정함
    lda g_spawn_param               ; 2:81C9 ld a,(g_spawn_param)               배치 인자 = 관문 번호 (06h~0Dh)
    ldy #$14                        ; 2:81CC ld (ix+014h),a                     +14h = gate_warp가 쓸 관문 번호
    sta (zIX),y
    ldy #$05                        ; 2:81CF ld a,(ix+005h)                     배치 표에서 읽은 X를
    lda (zIX),y
    sec                             ; 2:81D2 sub 010h                           16픽셀 왼쪽으로
    sbc #$10
    sta (zIX),y                     ; 2:81D4 ld (ix+005h),a
    ldy #$03                        ; 2:81D7 ld a,(ix+003h)                     +3 = Y (생성 직후 F8h)
    lda (zIX),y
    clc                             ; 2:81DA add a,024h                         24h 더해 1Ch로
    adc #$24
    sta (zIX),y                     ; 2:81DC ld (ix+003h),a
    ldy #$16                        ; 2:81DF ld (ix+016h),040h                  +16h = 판정 상자 폭
    lda #$40
    sta (zIX),y
    ldy #$15                        ; 2:81E3 ld (ix+015h),010h                  +15h = 판정 상자 높이
    lda #$10
    sta (zIX),y
    rts                             ; 2:81E7 ret

; ---- objB_init_04   원본 2:81E8  (원본 파일 41E8h)
; 객체 B 종류 4(보스 구역 입구) 생성. 부품 0 = 스테이지 한자, 1 = 열리는 틈, 2 = 둘째 글자(추정).
; 배치 인자 00h~05h가 그대로 관문 번호가 된다.
; 부품 2는 7바이트 자료 82CCh를 8바이트로 읽어 여덟째 값이 82D3h의 0Bh가 된다.
z_objB_init_04:
    jsr z_obj_b_init_slot           ; 2:81E8 call obj_b_init_slot               칸을 지우고 종류를 기록
    ldx #<(d_objB_part_rec_82CC)    ; 2:81EB ld de,objB_part_rec_82CC           부품 0 자료
    stx zE0
    ldx #>(d_objB_part_rec_82CC)
    stx zD0
    jsr z_obj_b_load_part           ; 2:81EE call obj_b_load_part
    ldx #<(d_objB_part_rec_82D3)    ; 2:81F1 ld de,objB_part_rec_82D3           부품 1 자료 (단색 채우기)
    stx zE0
    ldx #>(d_objB_part_rec_82D3)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:81F4 call obj_b_load_next_part
    ldx #<(d_objB_part_rec_82CC)    ; 2:81F7 ld de,objB_part_rec_82CC           부품 2 자료 (부품 0과 같은 것)
    stx zE0
    ldx #>(d_objB_part_rec_82CC)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:81FA call obj_b_load_next_part
    jsr z_obj_b_list_terminate      ; 2:81FD call obj_b_list_terminate          부품 목록의 끝 표시
    ldy #$22                        ; 2:8200 ld a,(ix+022h)                     +22h = 부품 0의 가로 위치
    lda (zIX),y
    sec                             ; 2:8203 sub 007h                           두 글자가 나란히 들어가게 왼쪽으로 7
    sbc #$07
    sta (zIX),y                     ; 2:8205 ld (ix+022h),a
    ldx #<(d_tbl_objB_place)        ; 2:8208 ld hl,tbl_objB_place               배치 표
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
    jsr z_object_b_place_by_param   ; 2:820B call object_b_place_by_param       X와 부품 0의 그림 위치를 정함
    ldy #$32                        ; 2:820E ld a,(ix+032h)                     +32h = 부품 2의 가로 위치
    lda (zIX),y
    clc                             ; 2:8211 add a,005h                         오른쪽으로 5
    adc #$05
    sta (zIX),y                     ; 2:8213 ld (ix+032h),a
    ldy #$36                        ; 2:8216 ld (ix+036h),0b0h                  +36h = 부품 2의 원본 X
    lda #$B0
    sta (zIX),y
    ldy #$35                        ; 2:821A ld (ix+035h),0a0h                  +35h = 부품 2의 원본 Y (그림 칸 1Bh)
    lda #$A0
    sta (zIX),y
    ldy #$46                        ; 2:821E ld (ix+046h),0a0h                  bit7, bit5 = 부품 0과 2를 그림
    lda #$A0
    sta (zIX),y
    lda g_spawn_param               ; 2:8222 ld a,(g_spawn_param)               배치 인자 = 관문 번호
    ldy #$14                        ; 2:8225 ld (ix+014h),a                     +14h = gate_warp가 쓸 관문 번호
    sta (zIX),y
    ldy #$16                        ; 2:8228 ld (ix+016h),040h                  +16h = 판정 상자 폭
    lda #$40
    sta (zIX),y
    ldy #$15                        ; 2:822C ld (ix+015h),020h                  +15h = 판정 상자 높이
    lda #$20
    sta (zIX),y
    rts                             ; 2:8230 ret

; ---- objB_init_01   원본 2:8231  (원본 파일 4231h)
; 객체 B 종류 1(스프라이트 가림) 생성. 부품은 그림 한 개뿐이다.
z_objB_init_01:
    jsr z_obj_b_init_slot           ; 2:8231 call obj_b_init_slot               칸을 지우고 종류를 기록
    ldy #$46                        ; 2:8234 ld (ix+046h),080h                  bit7 = 부품 0을 그림
    lda #$80
    sta (zIX),y
    ldx #<(d_objB_part_rec_82C5)    ; 2:8238 ld de,objB_part_rec_82C5           부품 0 자료 (다른 문보다 아래쪽에 놓임)
    stx zE0
    ldx #>(d_objB_part_rec_82C5)
    stx zD0
    jsr z_obj_b_load_part           ; 2:823B call obj_b_load_part
    jsr z_obj_b_list_terminate      ; 2:823E call obj_b_list_terminate          부품 목록의 끝 표시
    ldx #<(d_tbl_objB_place)        ; 2:8241 ld hl,tbl_objB_place               배치 표
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
    bra z_object_b_place_by_param   ; 2:8244 jp object_b_place_by_param

; ---- objB_init_02   원본 2:8247  (원본 파일 4247h)
; 객체 B 종류 2와 3(영목 문) 생성. 두 종류가 함께 쓴다.
; 부품 0 = 문의 한자 그림, 부품 1 = 열릴 때 넓어지는 단색 사각형. 이어서 object_b_place_by_param으로 간다.
z_objB_init_02:
    jsr z_obj_b_init_slot           ; 2:8247 call obj_b_init_slot               칸을 지우고 종류를 기록
    ldy #$46                        ; 2:824A ld (ix+046h),080h                  bit7 = 부품 0만 먼저 그림. 부품 1은 문이 열릴 때 그린다
    lda #$80
    sta (zIX),y
    ldx #<(d_objB_part_rec_82CC)    ; 2:824E ld de,objB_part_rec_82CC           부품 0 자료
    stx zE0
    ldx #>(d_objB_part_rec_82CC)
    stx zD0
    jsr z_obj_b_load_part           ; 2:8251 call obj_b_load_part
    ldx #<(d_objB_part_rec_82D3)    ; 2:8254 ld de,objB_part_rec_82D3           부품 1 자료
    stx zE0
    ldx #>(d_objB_part_rec_82D3)
    stx zD0
    jsr z_obj_b_load_next_part      ; 2:8257 call obj_b_load_next_part
    jsr z_obj_b_list_terminate      ; 2:825A call obj_b_list_terminate          부품 목록의 끝 표시
    ldx #<(d_tbl_objB_place)        ; 2:825D ld hl,tbl_objB_place               배치 표
    stx zL0
    ldx #>(d_tbl_objB_place)
    stx zH0
    bra z_object_b_place_by_param   ; 2:8260 jr object_b_place_by_param

; ---- object_b_place_by_param   원본 2:8262  (원본 파일 4262h)
; 배치 인자로 표를 찾아 객체의 X와 부품 0의 그림 위치를 정한다.
; 입력: HL = {그림 칸 번호, X} 표, g_spawn_param = 색인, IX = 객체 B. 파괴: A, BC, DE, HL, F
; 마지막 +2Eh는 부품 1의 채우기 색이다. 부품이 하나뿐인 종류 1에서는 쓰이지 않는 바이트에 쓴다.
z_object_b_place_by_param:
    lda g_spawn_param               ; 2:8262 ld a,(g_spawn_param)               배치 목록이 준 인자
    asl a                           ; 2:8265 add a,a                            항목당 2바이트
    sta zE0                         ; 2:8266 ld e,a
    stz zD0                         ; 2:8267 ld d,000h
    clc                             ; 2:8269 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 2:826A ld a,(hl)                          그림 칸 번호
    inc zL0                         ; 2:826B inc hl
    bne m2_826B
    inc zH0
m2_826B:
    sax                             ; 2:826C ld b,(hl)
    lda (zHL0)
    sta zB0
    sax
    ldy #$05                        ; 2:826D ld (ix+005h),b                     +5 = 객체 X
    sax
    lda zB0
    sta (zIX),y
    sax
    jsr z_tile16_index_to_sheet_xy  ; 2:8270 call tile16_index_to_sheet_xy      D, E = 그림 시트 안의 위치
    ldy #$26                        ; 2:8273 ld (ix+026h),d                     +26h = 부품 0의 원본 X
    lda zD0
    sta (zIX),y
    ldy #$25                        ; 2:8276 ld (ix+025h),e                     +25h = 부품 0의 원본 Y
    lda zE0
    sta (zIX),y
    ldy #$2E                        ; 2:8279 ld (ix+02eh),0ffh                  +2Eh: 단색 채우기 부품에서는 색 바이트 (FFh)
    lda #$FF
    sta (zIX),y
    rts                             ; 2:827D ret
