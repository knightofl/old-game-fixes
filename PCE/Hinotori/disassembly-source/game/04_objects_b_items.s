; =============================================================================================
; 문과 장치, 점수, 관문 이동, 객체 공용 보조 루틴
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- objB_upd_06   원본 3:BD08  (원본 파일 7D08h)
; 객체 B 종류 6 갱신: 순간이동 블록 한 쌍. 입력: IX = 객체. 호출: 뱅크 1의 객체 B 갱신 표.
; 숨은 블록을 쏘면 그 자리에 「転」이, 40h픽셀 떨어진 곳에 「生」이 나타난다. 「転」에 닿으면 「生」으로 옮겨진다
; (메시지 33번이 말하는 블록). +1(상태): 0 = 숨어 있음, 1 = 도착 쪽이 화면에 들어오길 기다림, 2 = 작동 중.
z_objB_upd_06:
    jsr z_objB_flush_pending_parts  ; 3:BD08 call objB_flush_pending_parts      그릴 차례인 부품이 있으면 표시한다
    ldy #$01                        ; 3:BD0B ld a,(ix+001h)                     +1 = 상태
    lda (zIX),y
    dec a                           ; 3:BD0E dec a
    beq z_L_BD40                    ; 3:BD0F jr z,L_BD40                        상태 1
    bmi *+5                         ; 3:BD11 jp p,L_BD78                        상태 2
    jmp z_L_BD78
    ldx #<$0101                     ; 3:BD14 ld de,00101h                       피격 비트별 피해: bit0 = 1, bit1 = 1
    stx zE0
    ldx #>$0101
    stx zD0
    ldx #<$0001                     ; 3:BD17 ld hl,00001h                       bit2(플레이어 접촉) = 0, bit3 = 1
    stx zL0
    stz zH0
    ldy #$55                        ; 3:BD1A ld a,(ix+055h)                     +55h = 판정 상자의 피격 표시
    lda (zIX),y
    jsr z_objB_hit_damage_lookup    ; 3:BD1D call objB_hit_damage_lookup        피해량을 A로 받고 피격 표시를 지운다
    eor #$FF                        ; 3:BD20 neg                                피해량을 빼려고 부호를 바꿈
    inc a
    ldy #$43                        ; 3:BD22 add a,(ix+043h)                    +43h = HP (처음에 1)
    clc
    adc (zIX),y
    sta (zIX),y                     ; 3:BD25 ld (ix+043h),a
    bcs r3_BD28                     ; 3:BD28 ret nc                             carry = 0: 탄에 맞지 않았음
    rts
r3_BD28:
    ldy #$46                        ; 3:BD29 ld (ix+046h),0a0h                  부품 0(원래 자리 블록)과 부품 2(「転」)를 그리게 함
    lda #$A0
    sta (zIX),y
    ldy #$01                        ; 3:BD2D ld (ix+001h),001h                  상태 1로
    lda #$01
    sta (zIX),y
    ldy #$56                        ; 3:BD31 ld (ix+056h),001h                  +56h = 1: 이제 플레이어 접촉만 판정
    lda #$01
    sta (zIX),y
    lda #$13                        ; 3:BD35 ld a,013h                          13h = 블록이 나타나는 효과음
    jsr sound_request_filtered      ; 3:BD37 call sound_request_filtered
    ldx #<$000A                     ; 3:BD3A ld hl,0000ah                       점수 0Ah(10)
    stx zL0
    stz zH0
    jmp z_add_score                 ; 3:BD3D jp add_score

; 상태 1: 「生」 쪽 블록이 화면에 들어오면 그리게 하고 상태 2로 간다. 먼저 원래 자리의 Y를 확인한다.
z_L_BD40:
    ldy #$29                        ; 3:BD40 ld a,(ix+029h)                     +29h = 도착 자리의 세로 차이 (0, 40h, C0h)
    lda (zIX),y
                                    ; 3:BD43 or a
    php                             ; 3:BD44 ld a,(ix+003h)                     A = 원래 자리의 Y (플래그는 그대로)
    ldy #$03
    lda (zIX),y
    plp
    beq z_L_BD59                    ; 3:BD47 jr z,L_BD59                        가로로 떨어진 쌍
    bpl z_L_BD53                    ; 3:BD49 jp p,L_BD53                        도착 자리가 아래쪽
    sec                             ; 3:BD4C sub 040h                           도착 자리가 40h 위쪽
    sbc #$40
    cmp #$98                        ; 3:BD4E cp 098h                            원래 자리의 Y가 40h~D7h일 때만 진행
    bcc r3_BD50                     ; 3:BD50 ret nc
    rts
r3_BD50:
    bra z_L_BD5C                    ; 3:BD51 jr L_BD5C
z_L_BD53:
    dec a                           ; 3:BD53 dec a
    cmp #$D8                        ; 3:BD54 cp 0d8h                            아래쪽이면 Y가 1~D8h일 때만 진행
    bcc r3_BD56                     ; 3:BD56 ret nc
    rts
r3_BD56:
    bra z_L_BD5C                    ; 3:BD57 jr L_BD5C
z_L_BD59:
    cmp #$D8                        ; 3:BD59 cp 0d8h                            가로 쌍이면 Y가 D8h 미만일 때만 진행
    bcc r3_BD5B                     ; 3:BD5B ret nc
    rts
r3_BD5B:

; 도착 자리의 Y가 화면 안인지 확인하고, 맞으면 도착 쪽 두 부품을 그리게 한다.
z_L_BD5C:
    ldy #$03                        ; 3:BD5C ld a,(ix+003h)
    lda (zIX),y
    ldy #$29                        ; 3:BD5F add a,(ix+029h)                    도착 자리의 Y
    clc
    adc (zIX),y
    clc                             ; 3:BD62 add a,018h                         위로 18h까지 벗어난 것도 허용
    adc #$18
    cmp #$C0                        ; 3:BD64 cp 0c0h
    bcc r3_BD66                     ; 3:BD66 ret nc                             도착 자리의 Y가 -18h~A7h가 아니면 기다림
    rts
r3_BD66:
    ldy #$28                        ; 3:BD67 set 7,(ix+028h)                    부품 1(도착 자리 블록)을 그리게 함
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$38                        ; 3:BD6B set 7,(ix+038h)                    부품 3(「生」)을 그리게 함
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$01                        ; 3:BD6F ld (ix+001h),002h                  상태 2로
    lda #$02
    sta (zIX),y
    ldy #$5E                        ; 3:BD73 set 0,(ix+05eh)                    +5Eh = 둘째 판정 상자의 종류. 상자가 하나뿐이라 효과 없음(추정)
    lda (zIX),y
    ora #$01
    sta (zIX),y
    rts                             ; 3:BD77 ret

; 상태 2: 플레이어가 「転」에 닿으면 「生」 자리로 옮기고 블록을 없앤다.
z_L_BD78:
    ldy #$55                        ; 3:BD78 ld a,(ix+055h)
    lda (zIX),y
    and #$04                        ; 3:BD7B and 004h                           bit2 = 플레이어가 닿음
    bne r3_BD7D                     ; 3:BD7D ret z
    rts
r3_BD7D:
    lda g_player_state              ; 3:BD7E ld a,(g_player_state)
    cmp #$01                        ; 3:BD81 cp 001h                            점프 중이면 무시
    bne r3_BD83                     ; 3:BD83 ret z
    rts
r3_BD83:
    cmp #$02                        ; 3:BD84 cp 002h                            사망 중이면 무시
    bne r3_BD86                     ; 3:BD86 ret z
    rts
r3_BD86:
    ldy #$03                        ; 3:BD87 ld a,(ix+003h)
    lda (zIX),y
    ldy #$29                        ; 3:BD8A add a,(ix+029h)                    도착 자리의 Y
    clc
    adc (zIX),y
    sta zC0                         ; 3:BD8D ld c,a                             아래에서 다시 쓰려고 C에 둔다
    sec                             ; 3:BD8E sub 020h                           화면 가장자리는 제외
    sbc #$20
    cmp #$A0                        ; 3:BD90 cp 0a0h
    bcc r3_BD92                     ; 3:BD92 ret nc                             도착 자리의 Y가 20h~BFh일 때만 옮긴다
    rts
r3_BD92:
    ldy #$05                        ; 3:BD93 ld a,(ix+005h)
    lda (zIX),y
    ldy #$2A                        ; 3:BD96 add a,(ix+02ah)                    도착 자리의 X
    clc
    adc (zIX),y
    clc                             ; 3:BD99 add a,008h                         16x16 블록의 가운데로
    adc #$08
    sta g_player_x                  ; 3:BD9B ld (g_player_x),a
    lda zC0                         ; 3:BD9E ld a,c
    clc                             ; 3:BD9F add a,008h                         세로도 가운데로
    adc #$08
    sta g_player_y                  ; 3:BDA1 ld (g_player_y),a
    ldy #$55                        ; 3:BDA4 ld (ix+055h),000h                  피격 표시를 지움
    cla
    sta (zIX),y
    lda #$02                        ; 3:BDA8 ld a,002h                          도착 직후 2틱 동안 몸통 공격 상태로 둔다 (적과 겹칠 때를 위한 것으로 추정)
    sta g_ram_timer                 ; 3:BDAA ld (g_ram_timer),a

; ---- obj_b06_teleport_finish   원본 3:BDAD  (원본 파일 7DADh)
; 순간이동을 마무리한다: 효과음을 내고 객체 B를 없앤다. 입력: IX = 객체.
; objB_upd_06에서 이어지기만 하며, 따로 호출하는 코드는 찾지 못함.
    lda #$27                        ; 3:BDAD ld a,027h                          27h = 순간이동 효과음
    jsr sound_request_filtered      ; 3:BDAF call sound_request_filtered
    jmp z_obj_b_free                ; 3:BDB2 jp obj_b_free                      한 번 쓰면 블록이 사라진다

; ---- objB_init_06   원본 3:BDB5  (원본 파일 7DB5h)
; 객체 B 종류 6 초기화: 순간이동 블록 한 쌍을 만든다. 처음에는 아무것도 그리지 않아 보이지 않는다.
; 입력: IX = 새 객체, g_spawn_param = 배치 인자. 호출: 뱅크 1의 객체 B 초기화 표.
; 인자의 bit7~3 = X, bit1~0 = 도착 방향 (0 아래, 1 위, 2 오른쪽, 3 왼쪽으로 40h픽셀).
; 부품 0 = 원래 자리 블록, 1 = 도착 자리 블록, 2 = 「転」, 3 = 「生」.
z_objB_init_06:
    jsr z_obj_b_init_slot           ; 3:BDB5 call obj_b_init_slot               칸을 지우고 종류와 Y(F8h)를 넣는다
    ldy #$43                        ; 3:BDB8 ld (ix+043h),001h                  +43h = 한 번 맞으면 나타나게 하는 HP 1
    lda #$01
    sta (zIX),y
    ldx #<(d_objB06_part_rec)       ; 3:BDBC ld de,objB06_part_rec              네 부품 모두 같은 자료에서 시작한다
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
    jsr z_obj_b_load_part           ; 3:BDBF call obj_b_load_part               부품 0을 +20h에
    ldx #<(d_objB06_part_rec)       ; 3:BDC2 ld de,objB06_part_rec
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
    jsr z_obj_b_load_next_part      ; 3:BDC5 call obj_b_load_next_part          부품 1을 +28h에
    ldx #<(d_objB06_part_rec)       ; 3:BDC8 ld de,objB06_part_rec
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
    jsr z_obj_b_load_next_part      ; 3:BDCB call obj_b_load_next_part          부품 2를 +30h에
    ldx #<(d_objB06_part_rec)       ; 3:BDCE ld de,objB06_part_rec
    stx zE0
    ldx #>(d_objB06_part_rec)
    stx zD0
    jsr z_obj_b_load_next_part      ; 3:BDD1 call obj_b_load_next_part          부품 3을 +38h에. 뒤이어 HL = +40h
    ldy #$36                        ; 3:BDD4 ld (ix+036h),060h                  부품 2의 원본 X 60h
    lda #$60
    sta (zIX),y
    ldy #$35                        ; 3:BDD8 ld (ix+035h),090h                  부품 2의 원본 Y 90h: 「転」 그림
    lda #$90
    sta (zIX),y
    ldy #$3E                        ; 3:BDDC ld (ix+03eh),070h                  부품 3의 원본 X 70h
    lda #$70
    sta (zIX),y
    ldy #$3D                        ; 3:BDE0 ld (ix+03dh),090h                  부품 3의 원본 Y 90h: 「生」 그림
    lda #$90
    sta (zIX),y
    jsr z_obj_b_list_terminate      ; 3:BDE4 call obj_b_list_terminate          +40h에 0을 써서 부품 목록을 끝냄
    ldx #<(d_objB06_hitbox_rec)     ; 3:BDE7 ld de,objB06_hitbox_rec
    stx zE0
    ldx #>(d_objB06_hitbox_rec)
    stx zD0
    jsr z_obj_b_load_hitbox         ; 3:BDEA call obj_b_load_hitbox             판정 상자 하나를 +50h에
    jsr z_obj_b_list_terminate      ; 3:BDED call obj_b_list_terminate          판정 상자 목록의 끝
    lda g_spawn_param               ; 3:BDF0 ld a,(g_spawn_param)               배치 인자
    sta zC0                         ; 3:BDF3 ld c,a
    and #$F8                        ; 3:BDF4 and 0f8h                           상위 5비트 = X (8픽셀 단위)
    ldy #$05                        ; 3:BDF6 ld (ix+005h),a                     +5 = 블록의 X
    sta (zIX),y
    eor zC0                         ; 3:BDF9 xor c                              X 부분을 지워 하위 3비트만 남김
    and #$03                        ; 3:BDFA and 003h                           bit1~0 = 도착 방향
    eor #$01                        ; 3:BDFC xor 001h                           bit0을 뒤집음
    sta zC0                         ; 3:BDFE ld c,a
    lda #$40                        ; 3:BDFF ld a,040h                          이동 거리 40h
    lsr zC0                         ; 3:BE01 rr c                               carry = 인자 bit0의 반대
; [이식] neg 명령의 가운데로 뛰어 부호 바꾸기를 건너뛰던 것을 보통 분기로 바꿨다.
;        원본 3:BE03~BE04: jr c,L_BE05+1
    bcc j3_BE03                     ; 3:BE03 jr c,P_BE07
    sec
    bra z_P_BE07
j3_BE03:
    eor #$FF                        ; 3:BE05 neg                                -40h (위나 왼쪽). BE06h로 들어오면 ld b,h로 실행되며 B는 쓰이지 않음
    clc
    adc #$01
    bcs n3_BE05a
    sec
    bra n3_BE05b
n3_BE05a: clc
n3_BE05b:

; z_P_BE07 = 원본 3:BE07
; [이식] 위 분기의 목적지.
;        원본 3:BE07~BE08: rr c
z_P_BE07:
    ror zC0                         ; 3:BE07 rr c
    bcs z_L_BE13                    ; 3:BE09 jr c,L_BE13
    ldy #$29                        ; 3:BE0B add a,(ix+029h)                    +29h = 부품 1의 세로 차이
    clc
    adc (zIX),y
    sta (zIX),y                     ; 3:BE0E ld (ix+029h),a
    bra z_L_BE19                    ; 3:BE11 jr L_BE19

; 도착 방향이 가로일 때: 부품 1의 가로 차이(+2Ah)에 더한다.
z_L_BE13:
    ldy #$2A                        ; 3:BE13 add a,(ix+02ah)                    +2Ah = 부품 1의 가로 차이
    clc
    adc (zIX),y
    sta (zIX),y                     ; 3:BE16 ld (ix+02ah),a

; 「生」 부품을 도착 자리 블록에 맞춘다. 뒤의 원본 좌표 네 줄은 앞에서 이미 넣은 값을 다시 쓰는 것이다.
z_L_BE19:
    ldy #$2A                        ; 3:BE19 ld a,(ix+02ah)                     도착 자리의 가로 차이
    lda (zIX),y
    ldy #$3A                        ; 3:BE1C ld (ix+03ah),a                     부품 3도 같은 가로 위치로
    sta (zIX),y
    ldy #$29                        ; 3:BE1F ld a,(ix+029h)                     도착 자리의 세로 차이
    lda (zIX),y
    ldy #$39                        ; 3:BE22 ld (ix+039h),a                     부품 3도 같은 세로 위치로
    sta (zIX),y
    ldy #$36                        ; 3:BE25 ld (ix+036h),060h                  BDD4h와 같은 값 (중복)
    lda #$60
    sta (zIX),y
    ldy #$35                        ; 3:BE29 ld (ix+035h),090h
    lda #$90
    sta (zIX),y
    ldy #$3E                        ; 3:BE2D ld (ix+03eh),070h
    lda #$70
    sta (zIX),y
    ldy #$3D                        ; 3:BE31 ld (ix+03dh),090h
    lda #$90
    sta (zIX),y
    rts                             ; 3:BE35 ret

; ---- add_score   원본 0:4815  (원본 파일 0815h)
; 점수에 HL을 더한다(이진, 100점 단위). 누적 1000(= 100,000점)마다 잔기를 1 늘린다.
; 입력: HL = 더할 값. 파괴: A, F, DE, HL. 뱅크 1, 2, 3에서 부른다.
; 한 번 부를 때 잔기는 최대 1개 늘고, 남은 누적은 다음 호출로 넘어간다.
z_add_score:
    ldx zH0                         ; 0:4815 push hl                            더할 값은 뒤에서 다시 쓴다
    phx
    ldx zL0
    phx
    ldx g_extend_counter            ; 0:4816 ld de,(g_extend_counter)
    stx zE0
    ldx g_extend_counter+1
    stx zD0
    clc                             ; 0:481A add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    ldx zL0                         ; 0:481B ld (g_extend_counter),hl           추가 잔기용 누적
    stx g_extend_counter
    ldx zH0
    stx g_extend_counter+1
    ldx #<$03E8                     ; 0:481E ld de,003e8h                       1000 (표시로는 100,000점)
    stx zE0
    ldx #>$03E8
    stx zD0
                                    ; 0:4821 or a
    sec                             ; 0:4822 sbc hl,de                          누적 - 1000
    sax
    lda zL0
    sbc zE0
    sta zL0
    lda zH0
    sbc zD0
    sta zH0
    sax
    bcc z_L_483B                    ; 0:4824 jr c,L_483B                        1000 미만이면 잔기 처리 생략
    ldx zL0                         ; 0:4826 ld (g_extend_counter),hl           1000을 뺀 나머지를 저장
    stx g_extend_counter
    ldx zH0
    stx g_extend_counter+1
    lda g_rest_bcd                  ; 0:4829 ld a,(g_rest_bcd)
    sed                             ; 0:482C add a,001h                         BCD 1 증가
    clc
    adc #$01
    cld
                                    ; 0:482E daa                                십진 보정. Z = 99에서 넘침
    bne z_L_4833                    ; 0:482F jr nz,L_4833
    lda #$99                        ; 0:4831 ld a,099h                          99에서 넘치면 99로 고정
z_L_4833:
    sta g_rest_bcd                  ; 0:4833 ld (g_rest_bcd),a
    lda #$36                        ; 0:4836 ld a,036h                          36h = 잔기 증가 효과음 (99여도 난다)
    jsr sound_request_filtered      ; 0:4838 call sound_request_filtered
z_L_483B:
    plx                             ; 0:483B pop hl                             HL = 더할 값
    stx zL0
    plx
    stx zH0
                                    ; 0:483C or a                               carry를 지운다 (adc를 쓰기 위해)
    ldx g_score                     ; 0:483D ld de,(g_score)
    stx zE0
    ldx g_score+1
    stx zD0
    clc                             ; 0:4841 adc hl,de                          점수 하위 16비트에 더한다
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    ldx zL0                         ; 0:4843 ld (g_score),hl
    stx g_score
    ldx zH0
    stx g_score+1
    bcs r0_4846                     ; 0:4846 ret nc                             넘치지 않으면 끝
    rts
r0_4846:
    lda g_score_hi                  ; 0:4847 ld a,(g_score_hi)
    inc a                           ; 0:484A inc a                              상위 바이트로 자리올림
    sta g_score_hi                  ; 0:484B ld (g_score_hi),a
    rts                             ; 0:484E ret

; ---- gate_warp   원본 1:6077  (원본 파일 2077h)
; 문이나 출구 객체에 닿았을 때 그 객체가 가리키는 지역으로 이동을 예약한다.
; 입력: IX = 객체 B(종류 4 보스 구역 입구, 종류 5 보스 구역 출구). 바로 아래 gate_warp_by_index로 이어진다.
; 호출: 뱅크 2 objB_boss_door_st3_enter, L_8115
z_gate_warp:
    ldy #$14                        ; 1:6077 ld a,(ix+014h)                     +14h = 관문 번호(배치 항목의 인자에서 옴)
    lda (zIX),y

; ---- gate_warp_by_index   원본 1:607A  (원본 파일 207Ah)
; 관문 번호로 도착지 기록을 찾아 재시작 기록에 복사하고 지역 변경을 요청한다.
; 입력: A = 관문 번호. 표 tbl_gate_dest(뱅크 9 A269h)는 한 항목이 6바이트: 지역, 위치 2, Y, X, 점프 높이
; 출력: g_restart_area~g_restart_height, g_restart_flag bit7 = 1. 파괴: A, BC, DE, HL, F
; 실제 지역 변경은 다음 틱에 상태 처리기가 bit7을 보고 area_change를 불러 한다.
; 배치 자료가 쓰는 관문은 0~13이다. 호출: gate_warp(이어짐), 뱅크 2 L_894C(관문 0)
z_gate_warp_by_index:
    pha                             ; 1:607A push af                            관문 번호 보관
    php
                                    ; 1:607B ld a,009h                          도착지 표가 있는 뱅크 9
                                    ; 1:607D call set_bank_A000                 A000h 창에 매핑
    ply                             ; 1:6080 pop af
    pla
    ldx #<(d_tbl_gate_dest)         ; 1:6081 ld de,tbl_gate_dest                도착지 표(뱅크 9, 한 항목 6바이트)
    stx zE0
    ldx #>(d_tbl_gate_dest)
    stx zD0
    sta zL0                         ; 1:6084 ld l,a                             HL = 관문 번호
    stz zH0                         ; 1:6085 ld h,000h
    asl zL0                         ; 1:6087 add hl,hl                          번호 x 2
    rol zH0
    ldx zH0                         ; 1:6088 ld b,h                             BC = 번호 x 2
    stx zB0
    ldx zL0                         ; 1:6089 ld c,l
    stx zC0
    asl zL0                         ; 1:608A add hl,hl                          번호 x 4
    rol zH0
    clc                             ; 1:608B add hl,bc                          번호 x 6
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    clc                             ; 1:608C add hl,de                          HL = 표의 해당 항목
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    ldx #<g_restart_flag            ; 1:608D ld de,g_restart_flag               재시작 기록의 첫 바이트(플래그)
    stx zE0
    ldx #>g_restart_flag
    stx zD0
    ldx zL0                         ; 1:6090 ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:6091 set 7,(hl)                         bit7 = 지역 변경 요청
    ora #$80
    sta (zHL0)
    ldx zL0                         ; 1:6093 ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    inc zE0                         ; 1:6094 inc de                             DE = g_restart_area(지역 번호 칸)
    bne m1_6094
    inc zD0
m1_6094:
    lda (zHL0)                      ; 1:6095 ldi                                지역 번호
    sta (zDE0)
    inc zL0
    bne m1_6095l
    inc zH0
m1_6095l:
    inc zE0
    bne m1_6095e
    inc zD0
m1_6095e:
    ldx zC0
    bne m1_6095c
    dec zB0
m1_6095c:
    dec zC0
    lda (zHL0)                      ; 1:6097 ldi                                스크롤 위치 하위
    sta (zDE0)
    inc zL0
    bne m1_6097l
    inc zH0
m1_6097l:
    inc zE0
    bne m1_6097e
    inc zD0
m1_6097e:
    ldx zC0
    bne m1_6097c
    dec zB0
m1_6097c:
    dec zC0
    lda (zHL0)                      ; 1:6099 ldi                                스크롤 위치 상위
    sta (zDE0)
    inc zL0
    bne m1_6099l
    inc zH0
m1_6099l:
    inc zE0
    bne m1_6099e
    inc zD0
m1_6099e:
    ldx zC0
    bne m1_6099c
    dec zB0
m1_6099c:
    dec zC0
    lda (zHL0)                      ; 1:609B ldi                                플레이어 Y
    sta (zDE0)
    inc zL0
    bne m1_609Bl
    inc zH0
m1_609Bl:
    inc zE0
    bne m1_609Be
    inc zD0
m1_609Be:
    ldx zC0
    bne m1_609Bc
    dec zB0
m1_609Bc:
    dec zC0
    lda (zHL0)                      ; 1:609D ldi                                플레이어 X
    sta (zDE0)
    inc zL0
    bne m1_609Dl
    inc zH0
m1_609Dl:
    inc zE0
    bne m1_609De
    inc zD0
m1_609De:
    ldx zC0
    bne m1_609Dc
    dec zB0
m1_609Dc:
    dec zC0
    lda (zHL0)                      ; 1:609F ldi                                점프 높이
    sta (zDE0)
    dec zC0
                                    ; 1:60A1 ld a,003h                          기본 뱅크 3
    rts                             ; 1:60A3 jp set_bank_A000                   A000h 창을 되돌리고 끝낸다

; ---- obj_b_list_terminate   원본 1:61CD  (원본 파일 21CDh)
; 파트나 충돌 상자 목록의 다음 자리에 0을 써서 목록을 끝낸다.
; 입력: HL = 끝낼 자리. 파괴: A, F. 호출: 뱅크 2·3·6의 objB_init_xx
z_obj_b_list_terminate:
    cla                             ; 1:61CD xor a
    sta (zHL0)                      ; 1:61CE ld (hl),a                          종류나 플래그가 0이면 목록의 끝
    rts                             ; 1:61CF ret

; ---- ring_fill_tile_rect   원본 1:631A  (원본 파일 231Ah)
; 지도 링 버퍼의 직사각형을 한 가지 타일로 채운다. VRAM은 바꾸지 않는다.
; 입력: A = 타일 번호, D/E = 화면 X/Y, B = 가로 타일 수, C = 세로 타일 수. 파괴: A, BC, DE, HL, AF'
; 세로는 링 끝에서 처음으로 돌지만 가로는 돌지 않는다. 오른쪽 끝을 넘으면 다음 행에 쓴다.
; 호출: obj_b_part_fill_ring, 뱅크 2 objB_door_clear_terrain(열린 문의 지형 제거)
z_ring_fill_tile_rect_x:
    sta zA2                         ; 1:631A ex af,af'                          타일 번호 보관
    jsr z_screen_to_ring_addr_x     ; 1:631B call screen_to_ring_addr           HL = 왼쪽 위 칸의 링 버퍼 주소
    lda zB1                         ; 1:631E ld a,b                             가로 수는 AF'에, 타일 번호는 A에 둔다
    ldx zA2                         ; 1:631F ex af,af'
    sta zA2
    txa
z_L_6320_x:
    ldx zA2                         ; 1:6320 ex af,af'                          행마다 가로 수를 꺼내
    sta zA2
    txa
    sta zB1                         ; 1:6321 ld b,a                             B에 다시 넣는다
    ldx zA2                         ; 1:6322 ex af,af'                          A = 타일 번호
    sta zA2
    txa
    ldx zH1                         ; 1:6323 push hl                            행의 첫 칸 보관
    phx
    ldx zL1
    phx
z_L_6324_x:
    sta (zHL1)                      ; 1:6324 ld (hl),a                          한 칸 채우기
    inc zL1                         ; 1:6325 inc hl
    bne m1_6325
    inc zH1
m1_6325:
    dec zB1                         ; 1:6326 djnz L_6324                        가로 수만큼 반복
    bne z_L_6324_x
    plx                             ; 1:6328 pop hl
    stx zL1
    plx
    stx zH1
    ldx #<$0020                     ; 1:6329 ld de,00020h                       링 버퍼 한 행 = 32칸
    stx zE1
    stz zD1
    clc                             ; 1:632C add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    rmb2 zH1                        ; 1:632D res 2,h                            E400h를 넘으면 E000h 쪽으로 되돌린다
    dec zC1                         ; 1:632F dec c                              남은 행 수
    bne z_L_6320_x                  ; 1:6330 jr nz,L_6320
    smb0 zXP                        ; 1:6332 ret
    rts

; ---- obj_turn_into_explosion   원본 1:699D  (원본 파일 299Dh)
; 객체를 폭발(타입 2Ch)로 바꾼다. 스프라이트를 모두 반납한 뒤 2장을 다시 예약하고 아래로 이어진다.
; 입력: IX. 파괴: AF, B, DE, HL. 호출: enemyA_on_hit, objA_upd_3A, 뱅크 3 AF6Eh(타입 1Bh 미만을 모두 폭발).
; 주의: 원래 스프라이트가 1장이던 객체라면 둘째 항목(+26h)은 이번에 배정받은 칸이 아니다.
z_obj_turn_into_explosion:
    jsr z_obj_free                  ; 1:699D call obj_free                      칸을 비우고 스프라이트 항목 반납
    lda #$2C                        ; 1:69A0 ld (ix+000h),02ch                  타입 2Ch = 폭발
    sta (zIX)
    ldy #$01                        ; 1:69A4 ld (ix+001h),000h                  +01h: 단계 0
    cla
    sta (zIX),y
    ldy #$20                        ; 1:69A8 ld (ix+020h),002h                  +20h: 스프라이트 2장
    lda #$02
    sta (zIX),y
    ldy #$25                        ; 1:69AC ld (ix+025h),00ah                  +25h: 첫째 스프라이트의 색
    lda #$0A
    sta (zIX),y
    ldy #$2A                        ; 1:69B0 ld (ix+02ah),04ch                  +2Ah: 둘째 스프라이트의 색 (bit6 = CC, 앞 스프라이트와 색을 섞음)
    lda #$4C
    sta (zIX),y
    ldx zIX+1                       ; 1:69B4 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:69B6 pop hl
    stx zL0
    plx
    stx zH0
    lda zL0                         ; 1:69B7 ld a,l
    clc                             ; 1:69B8 add a,021h                         +21h: 첫 항목의 속성표 위치
    adc #$21
    sta zL0                         ; 1:69BA ld l,a
    ldx #$02                        ; 1:69BB ld b,002h                          스프라이트 2장
    stx zB0
z_L_69BD:
    lda (zHL0)                      ; 1:69BD ld a,(hl)                          속성표 안의 위치 (g_sprite_attrs_enemyA 기준)
    ldx #<g_sprite_attrs_enemyA     ; 1:69BE ld de,g_sprite_attrs_enemyA        객체 A 몫의 속성 버퍼
    stx zE0
    ldx #>g_sprite_attrs_enemyA
    stx zD0
    clc                             ; 1:69C1 add a,e
    adc zE0
    sta zE0                         ; 1:69C2 ld e,a
    lda #$E1                        ; 1:69C3 ld a,0e1h                          Y = E1h: 사용 중이지만 화면 밖
    sta (zDE0)                      ; 1:69C5 ld (de),a                          방금 반납한 항목을 다시 예약
    lda zL0                         ; 1:69C6 ld a,l
    clc                             ; 1:69C7 add a,005h                         스프라이트 항목 간격 5바이트
    adc #$05
    sta zL0                         ; 1:69C9 ld l,a
    dec zB0                         ; 1:69CA djnz L_69BD                        두 항목 모두 예약할 때까지
    bne z_L_69BD
    jmp z_objA_init_2C

; z_objA_init_2C_x = 원본 1:69CC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_2C_x:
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
    stx zB1
    plp
    beq z_L_69EA_x                  ; 1:69E2 jr z,L_69EA
    ldx #$22                        ; 1:69E4 ld b,022h                          일괄 파괴 폭발음 22h
    stx zB1
    cla                             ; 1:69E6 ld (ix+062h),000h                  표시를 지운다
    sta (zIX),y

; z_L_69EA_x = 원본 1:69EA (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_69EA_x:
    lda g_D400                      ; 1:69EA ld a,(g_D400)                      진행 중인 보스 번호
                                    ; 1:69ED and a
    php                             ; 1:69EE ld a,b
    lda zB1
    plp
    bne r1_69EF_2                   ; 1:69EF call z,sound_request               보스전이 아닐 때만 소리를 낸다
    jsr sound_request
r1_69EF_2:
    rts                             ; 1:69F2 ret

; z_object_a_alloc_x = 원본 1:6D62 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_object_a_alloc_x:
    cla                             ; 1:6D62 xor a
    sta zB1                         ; 1:6D63 ld b,a                             B = 인자 0
    lda zB1                         ; 1:6D64 ld a,b
    sta g_scratch+5                 ; 1:6D65 ld (0e805h),a                      인자 보관
    cla                             ; 1:6D68 xor a
    sta g_alloc_ok                  ; 1:6D69 ld (g_alloc_ok),a                  우선 실패로 둔다
    lda zC1                         ; 1:6D6C ld a,c
    sta g_scratch                   ; 1:6D6D ld (g_scratch),a                   타입 보관
    ldx zE1                         ; 1:6D70 ld (0e801h),de                     좌표 보관
    stx g_scratch+1
    ldx zD1
    stx g_scratch+1+1
    ldx #<g_enemyA                  ; 1:6D74 ld hl,g_enemyA
    stx zL1
    ldx #>g_enemyA
    stx zH1
    ldx #<$0080                     ; 1:6D77 ld de,00080h
    stx zE1
    stz zD1
    ldx #$0A                        ; 1:6D7A ld b,00ah                          객체 A 10칸
    stx zB1
    cla                             ; 1:6D7C xor a

; z_L_6D7D_x = 원본 1:6D7D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6D7D_x:
    cmp (zHL1)                      ; 1:6D7D cp (hl)                            타입 0 = 빈 칸
    beq z_L_6D84_x                  ; 1:6D7E jr z,L_6D84
    clc                             ; 1:6D80 add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    dec zB1                         ; 1:6D81 djnz L_6D7D
    bne z_L_6D7D_x
    rts                             ; 1:6D83 ret                                빈 칸이 없음 (g_alloc_ok = 0)

; z_L_6D84_x = 원본 1:6D84 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6D84_x:
    ldx zH1                         ; 1:6D84 push hl
    phx
    ldx zL1
    phx
    plx                             ; 1:6D85 pop ix                             IX = 새 객체
    stx zIX
    plx
    stx zIX+1
    ldx zL1                         ; 1:6D87 ld (0e803h),hl                     칸 주소 보관
    stx g_scratch+3
    ldx zH1
    stx g_scratch+3+1
    lda g_scratch                   ; 1:6D8A ld a,(g_scratch)                   타입
    ldx #<(d_tbl_object_a_sprite_count) ; 1:6D8D ld hl,tbl_object_a_sprite_count
    stx zL1
    ldx #>(d_tbl_object_a_sprite_count)
    stx zH1
    jsr z_add_hl_a_x                ; 1:6D90 call add_hl_a                      스프라이트 수 표 + 타입
    lda (zHL1)                      ; 1:6D93 ld a,(hl)                          이 타입의 스프라이트 수
    ldy #$20                        ; 1:6D94 ld (ix+020h),a                     +20h: 스프라이트 수
    sta (zIX),y
    sta zC1                         ; 1:6D97 ld c,a                             C = 앞으로 확보할 수
    ora #$00                        ; 1:6D98 and a
    bne *+5                         ; 1:6D99 jp z,L_6E25                        0장이면 항목을 확보하지 않는다
    jmp z_L_6E25_x
    dec a                           ; 1:6D9C dec a
    bne *+5                         ; 1:6D9D jr z,L_6E06                        1장이면 아무 빈 항목이나 쓴다
    jmp z_L_6E06_x
    stz zE1                         ; 1:6D9F ld de,00000h
    stz zD1
    ldx #<g_sprite_attrs_enemyA     ; 1:6DA2 ld hl,g_sprite_attrs_enemyA        객체 A 몫의 첫 항목 (10번 스프라이트)
    stx zL1
    ldx #>g_sprite_attrs_enemyA
    stx zH1
    lda g_enemyA_sat_count          ; 1:6DA5 ld a,(g_enemyA_sat_count)          이 지역에서 객체 A가 쓸 항목 수 (모두 짝수)
    sta zB1                         ; 1:6DA8 ld b,a

; z_L_6DA9_x = 원본 1:6DA9 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DA9_x:
    lda (zHL1)                      ; 1:6DA9 ld a,(hl)
    cmp #$E0                        ; 1:6DAA cp 0e0h                            E0h = 빈 항목
    bne z_L_6DDC_x                  ; 1:6DAC jr nz,L_6DDC                       첫 항목이 사용 중: 다음 짝으로
    lda #$E1                        ; 1:6DAE ld (hl),0e1h                       E1h = 예약됨 (화면 밖)
    sta (zHL1)
    jsr z_obj_set_sprite_sat_slot_x ; 1:6DB0 call obj_set_sprite_sat_slot       스프라이트 E의 속성표 위치 = D
    dec zC1                         ; 1:6DB3 dec c                              필요한 수를 모두 확보했나 (홀수일 때 마지막 한 장)
    bne *+5                         ; 1:6DB4 jr z,L_6E25                        끝났으면 초기화로
    jmp z_L_6E25_x
    inc zC1                         ; 1:6DB6 inc c                              아니면 되돌리고 짝의 둘째 항목을 본다
    ldx zH1                         ; 1:6DB7 push hl                            첫 항목 주소 보관
    phx
    ldx zL1
    phx
    inc zL1                         ; 1:6DB8 inc l
    inc zL1                         ; 1:6DB9 inc l
    inc zL1                         ; 1:6DBA inc l
    inc zL1                         ; 1:6DBB inc l
    lda (zHL1)                      ; 1:6DBC ld a,(hl)
    cmp #$E0                        ; 1:6DBD cp 0e0h                            둘째 항목도 비었나
    php                             ; 1:6DBF pop hl
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
    bne z_L_6DDC_x                  ; 1:6DC0 jr nz,L_6DDC                       사용 중이면 첫 항목은 E1h로 남겨 두고 다음 짝으로
    ldx zB1                         ; 1:6DC2 push bc
    phx
    ldx zC1
    phx
    ldx #$02                        ; 1:6DC3 ld b,002h                          짝의 두 항목
    stx zB1

; z_L_6DC5_x = 원본 1:6DC5 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DC5_x:
    lda #$E1                        ; 1:6DC5 ld (hl),0e1h                       예약 (첫 항목은 다시 씀)
    sta (zHL1)
    jsr z_obj_set_sprite_sat_slot_x ; 1:6DC7 call obj_set_sprite_sat_slot       속성표 위치 기록
    inc zE1                         ; 1:6DCA inc e                              다음 스프라이트 번호
    inc zD1                         ; 1:6DCB inc d                              속성표 위치 += 4
    inc zD1                         ; 1:6DCC inc d
    inc zD1                         ; 1:6DCD inc d
    inc zD1                         ; 1:6DCE inc d
    inc zL1                         ; 1:6DCF inc l                              속성표 포인터 += 4
    inc zL1                         ; 1:6DD0 inc l
    inc zL1                         ; 1:6DD1 inc l
    inc zL1                         ; 1:6DD2 inc l
    dec zB1                         ; 1:6DD3 djnz L_6DC5
    bne z_L_6DC5_x
    plx                             ; 1:6DD5 pop bc
    stx zC1
    plx
    stx zB1
    dec zC1                         ; 1:6DD6 dec c                              두 장 확보
    dec zC1                         ; 1:6DD7 dec c
    bne *+5                         ; 1:6DD8 jr z,L_6E25                        모두 확보했으면 초기화로
    jmp z_L_6E25_x
    bra z_L_6DE4_x                  ; 1:6DDA jr L_6DE4                          다음 짝으로 (포인터는 이미 옮겼음)

; z_L_6DDC_x = 원본 1:6DDC (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DDC_x:
    lda #$08                        ; 1:6DDC ld a,008h                          두 항목 = 8바이트
    clc                             ; 1:6DDE add a,l
    adc zL1
    sta zL1                         ; 1:6DDF ld l,a
    lda #$08                        ; 1:6DE0 ld a,008h                          속성표 위치도 8 증가
    clc                             ; 1:6DE2 add a,d
    adc zD1
    sta zD1                         ; 1:6DE3 ld d,a

; z_L_6DE4_x = 원본 1:6DE4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DE4_x:
    dec zB1                         ; 1:6DE4 dec b                              dec와 djnz로 남은 항목 수를 2씩 줄인다
    dec zB1                         ; 1:6DE5 djnz L_6DA9                        남은 짝이 있으면 계속
    bne z_L_6DA9_x
    ldy #$20                        ; 1:6DE7 ld a,(ix+020h)
    lda (zIX),y
    sec                             ; 1:6DEA sub c                              확보한 수 = 필요한 수 - 남은 수
    sbc zC1
    bne r1_6DEB_2                   ; 1:6DEB ret z                              확보한 것이 없으면 그대로 끝
    rts
r1_6DEB_2:
    sta zB1                         ; 1:6DEC ld b,a
    ldx g_scratch+3                 ; 1:6DED ld de,(0e803h)                     만들던 객체의 칸
    stx zE1
    ldx g_scratch+3+1
    stx zD1
    lda zE1                         ; 1:6DF1 ld a,e
    clc                             ; 1:6DF2 add a,021h                         +21h: 첫 스프라이트의 속성표 위치
    adc #$21
    sta zE1                         ; 1:6DF4 ld e,a

; z_L_6DF5_x = 원본 1:6DF5 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6DF5_x:
    ldx #<g_sprite_attrs_enemyA     ; 1:6DF5 ld hl,g_sprite_attrs_enemyA
    stx zL1
    ldx #>g_sprite_attrs_enemyA
    stx zH1
    lda (zDE1)                      ; 1:6DF8 ld a,(de)                          확보했던 속성표 위치
    jsr z_add_hl_a_x                ; 1:6DF9 call add_hl_a                      속성 버퍼의 항목 주소
    lda #$E0                        ; 1:6DFC ld (hl),0e0h                       빈 항목으로 되돌린다
    sta (zHL1)
    inc zE1                         ; 1:6DFE inc e                              다음 스프라이트 항목 (5바이트 간격)
    inc zE1                         ; 1:6DFF inc e
    inc zE1                         ; 1:6E00 inc e
    inc zE1                         ; 1:6E01 inc e
    inc zE1                         ; 1:6E02 inc e
    dec zB1                         ; 1:6E03 djnz L_6DF5                        확보한 수만큼 반납
    bne z_L_6DF5_x
    rts                             ; 1:6E05 ret

; z_L_6E06_x = 원본 1:6E06 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E06_x:
    stz zE1                         ; 1:6E06 ld de,00000h
    stz zD1
    ldx #<g_sprite_attrs_enemyA     ; 1:6E09 ld hl,g_sprite_attrs_enemyA
    stx zL1
    ldx #>g_sprite_attrs_enemyA
    stx zH1
    lda g_enemyA_sat_count          ; 1:6E0C ld a,(g_enemyA_sat_count)          객체 A가 쓸 항목 수
    sta zB1                         ; 1:6E0F ld b,a

; z_L_6E10_x = 원본 1:6E10 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E10_x:
    lda (zHL1)                      ; 1:6E10 ld a,(hl)
    cmp #$E0                        ; 1:6E11 cp 0e0h                            E0h = 빈 항목
    beq z_L_6E20_x                  ; 1:6E13 jr z,L_6E20
    inc zD1                         ; 1:6E15 inc d                              속성표 위치 += 4
    inc zD1                         ; 1:6E16 inc d
    inc zD1                         ; 1:6E17 inc d
    inc zD1                         ; 1:6E18 inc d
    inc zL1                         ; 1:6E19 inc l                              속성표 포인터 += 4
    inc zL1                         ; 1:6E1A inc l
    inc zL1                         ; 1:6E1B inc l
    inc zL1                         ; 1:6E1C inc l
    dec zB1                         ; 1:6E1D djnz L_6E10                        다음 항목
    bne z_L_6E10_x
    rts                             ; 1:6E1F ret                                빈 항목이 없음: 실패

; z_L_6E20_x = 원본 1:6E20 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E20_x:
    lda #$E1                        ; 1:6E20 ld (hl),0e1h                       예약 (화면 밖)
    sta (zHL1)
    jsr z_obj_set_sprite_sat_slot_x ; 1:6E22 call obj_set_sprite_sat_slot       스프라이트 0의 속성표 위치 기록

; z_L_6E25_x = 원본 1:6E25 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E25_x:
    lda #$01                        ; 1:6E25 ld a,001h
    sta g_alloc_ok                  ; 1:6E27 ld (g_alloc_ok),a                  생성 성공 표시
    ldx g_scratch+3                 ; 1:6E2A ld hl,(0e803h)
    stx zL1
    ldx g_scratch+3+1
    stx zH1
    lda g_scratch                   ; 1:6E2D ld a,(g_scratch)
    sta (zHL1)                      ; 1:6E30 ld (hl),a                          +00h: 타입
    cla                             ; 1:6E31 xor a
    inc zL1                         ; 1:6E32 inc l
    sta (zHL1)                      ; 1:6E33 ld (hl),a                          +01h: 단계 0
    ldx g_scratch+1                 ; 1:6E34 ld de,(0e801h)                     E = Y, D = X (보관해 둔 좌표)
    stx zE1
    ldx g_scratch+1+1
    stx zD1
    inc zL1                         ; 1:6E38 inc l
    sta (zHL1)                      ; 1:6E39 ld (hl),a                          +02h: Y 소수부 0
    inc zL1                         ; 1:6E3A inc l
    sax                             ; 1:6E3B ld (hl),e                          +03h: Y 정수부
    lda zE1
    sta (zHL1)
    sax
    inc zL1                         ; 1:6E3C inc l
    sta (zHL1)                      ; 1:6E3D ld (hl),a                          +04h: X 소수부 0
    inc zL1                         ; 1:6E3E inc l
    sax                             ; 1:6E3F ld (hl),d                          +05h: X 정수부
    lda zD1
    sta (zHL1)
    sax
    inc zL1                         ; 1:6E40 inc l
    sax                             ; 1:6E41 ld (hl),001h                       +06h: 속도 사용
    lda #$01
    sta (zHL1)
    sax
    ldy #$0B                        ; 1:6E43 ld (ix+00bh),a                     +0Bh: 가속 사용 안 함
    sta (zIX),y
    lda g_scratch                   ; 1:6E46 ld a,(g_scratch)
    ldx #<(d_tbl_obj_a_health_base) ; 1:6E49 ld hl,tbl_obj_a_health_base
    stx zL1
    ldx #>(d_tbl_obj_a_health_base)
    stx zH1
    jsr z_add_hl_a_x                ; 1:6E4C call add_hl_a                      체력 표 + 타입
    lda (zHL1)                      ; 1:6E4F ld a,(hl)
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
    stz zB1                         ; 1:6E64 ld b,000h                          타입 1Bh 이상은 +16h = 0
    cmp #$1B                        ; 1:6E66 cp 01bh                            표는 타입 1Ah까지만 있다
    bcs z_L_6E71_x                  ; 1:6E68 jr nc,L_6E71
    ldx #<(d_tbl_obj_a_f16_base)    ; 1:6E6A ld hl,tbl_obj_a_f16_base
    stx zL1
    ldx #>(d_tbl_obj_a_f16_base)
    stx zH1
    jsr z_add_hl_a_x                ; 1:6E6D call add_hl_a                      +16h 값의 표 + 타입
    lda (zHL1)                      ; 1:6E70 ld b,(hl)
    sta zB1

; z_L_6E71_x = 원본 1:6E71 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6E71_x:
    ldy #$16                        ; 1:6E71 ld (ix+016h),b                     +16h: 타입 1Bh 미만에서 읽는 코드를 찾지 못함 (용도 미확인)
    lda zB1
    sta (zIX),y
    ldx #<(d_tbl_obj_a_colors)      ; 1:6E74 ld de,tbl_obj_a_colors
    stx zE1
    ldx #>(d_tbl_obj_a_colors)
    stx zD1
    jsr z_obj_set_colors_x          ; 1:6E77 call obj_set_colors                타입의 색 목록을 적용
    lda (zIX)                       ; 1:6E7A ld a,(ix+000h)
    dec a                           ; 1:6E7D dec a                              표는 타입 1부터 시작한다
    tax                             ; 1:6E7E call jump_inline_table             타입별 초기화 루틴으로 (끝나면 생성을 부른 곳으로 돌아감)
    lda t_1_6E7E_x_b,x
    sax
    asl a
    tay
    lda t_1_6E7E_x,y
    sta zFar
    lda t_1_6E7E_x+1,y
    sta zFar+1
    sax
    jmp far_call

; ---- copy6_to_ix   원본 1:7068  (원본 파일 3068h)
; 템플릿 6바이트(HL)를 IX가 가리키는 곳에 복사한다. 파괴: BC, DE, HL
; 편대 슬롯의 +00h~+05h(남은 수, 타이머, 간격, 타입, Y, X)를 채우는 데 쓴다. 뱅크 2와 3에서 호출.
z_copy6_to_ix:
    ldx #<$0006                     ; 1:7068 ld bc,00006h                       6바이트: 인자(+06h)는 건드리지 않는다
    stx zC0
    stz zB0
    ldx zIX+1                       ; 1:706B push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:706D pop de                             DE = 편대 슬롯
    stx zE0
    plx
    stx zD0
    sax                             ; 1:706E ldir
    jsr n_ldir0
    sax
    rts                             ; 1:7070 ret

; z_obj_load_motion_template_x = 원본 1:7071 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_load_motion_template_x:
    ldx #<$000B                     ; 1:7071 ld bc,0000bh                       11바이트를 +07h~+11h에. 9번 바이트(0부터)가 모양 번호
    stx zC1
    stz zB1
    ldx zIX+1                       ; 1:7074 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:7076 pop de
    stx zE1
    plx
    stx zD1
    lda zE1                         ; 1:7077 ld a,e
    clc                             ; 1:7078 add a,007h                         +07h: Y 속도부터
    adc #$07
    sta zE1                         ; 1:707A ld e,a
    sax                             ; 1:707B ldir
    jsr n_ldir1
    sax
    rts                             ; 1:707D ret

; ---- obj_set_hitbox_kind3   원본 1:707E  (원본 파일 307Eh)
; 판정 상자를 넣되 판정 종류를 3(없음)으로 둔다. 입력과 파괴는 obj_set_hitbox와 같다. 뱅크 3에서 호출.
z_obj_set_hitbox_kind3:
    lda #$03                        ; 1:707E ld a,003h                          판정 종류 3 = 판정 없음
    bra z_L_7083                    ; 1:7080 jr L_7083
z_L_7083:
    sta zA2                         ; 1:7083 ex af,af'                          판정 종류를 AF'에 보관
    ldx zIX+1                       ; 1:7084 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:7086 pop de
    stx zE0
    plx
    stx zD0
    lda #$70                        ; 1:7087 ld a,070h                          +70h: 상자 자리
    clc                             ; 1:7089 add a,e
    adc zE0
    sta zE0                         ; 1:708A ld e,a
    ldx #<$0004                     ; 1:708B ld bc,00004h                       상자 4바이트
    stx zC0
    stz zB0
    sax                             ; 1:708E ldir
    jsr n_ldir0
    sax
    ldx zA2                         ; 1:7090 ex af,af'                          보관한 판정 종류
    sta zA2
    txa
    sta (zDE0)                      ; 1:7091 ld (de),a                          +74h: 판정 종류
    rts                             ; 1:7092 ret

; z_neg_vx_x = 원본 1:7097 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_neg_vx_x:
    lda #$0A                        ; 1:7097 ld a,00ah                          X 속도의 상위 바이트 위치
    bra z_L_70A1_x                  ; 1:7099 jr L_70A1

; z_L_70A1_x = 원본 1:70A1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_70A1_x:
    ldx zIX+1                       ; 1:70A1 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:70A3 pop hl
    stx zL1
    plx
    stx zH1
    jsr z_add_hl_a_x                ; 1:70A4 call add_hl_a                      HL = 객체 + A
    lda (zHL1)                      ; 1:70A7 ld d,(hl)                          상위 바이트
    sta zD1
    ldx zL1                         ; 1:70A8 dec hl
    bne m1_70A8_2
    dec zH1
m1_70A8_2:
    dec zL1
    lda (zHL1)                      ; 1:70A9 ld e,(hl)                          하위 바이트
    sta zE1
    jsr z_neg_de_x                  ; 1:70AA call neg_de                        DE의 부호를 뒤집는다
    sax                             ; 1:70AD ld (hl),e                          뒤집은 값을 다시 저장
    lda zE1
    sta (zHL1)
    sax
    inc zL1                         ; 1:70AE inc hl
    bne m1_70AE_2
    inc zH1
m1_70AE_2:
    sax                             ; 1:70AF ld (hl),d
    lda zD1
    sta (zHL1)
    sax
    rts                             ; 1:70B0 ret

; z_free_if_near_after_column_change_x = 원본 1:7117 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_free_if_near_after_column_change_x:
    lda g_column_change_timer       ; 1:7117 ld a,(g_column_change_timer)       0이면 멈춰 있음
    dec a                           ; 1:711A dec a                              0은 FFh가 되어 아래에서 걸러진다
    cmp #$20                        ; 1:711B cp 020h
    bcc r1_711D_2                   ; 1:711D ret nc                             1~20h가 아니면 그대로 둔다
    rts
r1_711D_2:
    ldx #<$4020                     ; 1:711E ld bc,04020h                       Y 거리 한도 40h, X 거리 한도 20h
    stx zC1
    ldx #>$4020
    stx zB1

; z_free_if_within_bc_x = 원본 1:7121 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_free_if_within_bc_x:
    jsr z_abs_dy_player_x           ; 1:7121 call abs_dy_player                 A = Y 거리. B는 Y 한도, C는 X 한도
    cmp zB1                         ; 1:7124 cp b                               carry = Y 거리가 한도보다 작음
    bcc r1_7125_2                   ; 1:7125 ret nc                             Y가 충분히 멀다
    rts
r1_7125_2:
    jsr z_abs_dx_player_x           ; 1:7126 call abs_dx_player                 A = X 거리
    cmp zC1                         ; 1:7129 cp c                               carry = X 거리가 한도보다 작음
    bcc r1_712A_2                   ; 1:712A ret nc                             X가 충분히 멀다
    rts
r1_712A_2:
    jmp z_obj_free_x                ; 1:712B jp obj_free                        너무 가까우므로 없앤다

; z_aim_velocity_at_point_x = 원본 1:7169 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_aim_velocity_at_point_x:
    sta g_scratch                   ; 1:7169 ld (g_scratch),a                   속력을 계산 루틴에 넘김
    lda zB1                         ; 1:716C ld a,b                             목표 X
    sta g_scratch+11                ; 1:716D ld (0e80bh),a                      E80Bh = 목표 X
    lda zC1                         ; 1:7170 ld a,c                             목표 Y
    sta g_scratch+10                ; 1:7171 ld (0e80ah),a                      E80Ah = 목표 Y
    ldy #$05                        ; 1:7174 ld d,(ix+005h)                     +05h = 객체 X
    lda (zIX),y
    sta zD1
    ldy #$03                        ; 1:7177 ld e,(ix+003h)                     +03h = 객체 Y
    lda (zIX),y
    sta zE1
    jsr z_calc_aim_angle_to_point_x ; 1:717A call calc_aim_angle_to_point       목표와의 차이로 각도와 방향 부호를 구함
    jsr z_aim_velocity_from_angle_x ; 1:717D call aim_velocity_from_angle       DE = X 속도, HL = Y 속도
    jsr z_set_vx_x                  ; 1:7180 call set_vx                        X 속도 저장 (ix+9, +0Ah)
    ldx zL1                         ; 1:7183 ex de,hl                           Y 속도를 DE로 옮김
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    jmp z_set_vy_x                  ; 1:7184 jp set_vy                          Y 속도 저장 (ix+7, +8)

; z_aim_velocity_at_player_x = 원본 1:7187 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_aim_velocity_at_player_x:
    jsr z_calc_aimed_velocity_with_speed_x ; 1:7187 call calc_aimed_velocity_with_speed DE = X 속도, HL = Y 속도
    jsr z_set_vx_x                  ; 1:718A call set_vx                        X 속도 저장
    ldx zL1                         ; 1:718D ex de,hl                           Y 속도를 DE로 옮김
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    jmp z_set_vy_x                  ; 1:718E jp set_vy                          Y 속도 저장

; z_obj_b_part_save_bg_x = 원본 1:7662 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_save_bg_x:
                                    ; 1:7662 exx                                HL = 부품 +1
    ldx zH0                         ; 1:7663 push hl
    phx
    ldx zL0
    phx
                                    ; 1:7664 exx                                보조 쪽에서 저장 위치를 계산
    jsr z_bg_save_vram_pos_from_ix40_x ; 1:7665 call bg_save_vram_pos_from_ix40    L = 저장 칸 번호, DE = 저장 위치 (D = X, E = Y)
                                    ; 1:7668 exx                                부품 주소를 다시 보관
    plx                             ; 1:7669 pop hl
    stx zL0
    plx
    stx zH0
    ldx zH0                         ; 1:766A push hl
    phx
    ldx zL0
    phx
                                    ; 1:766B exx
    ldx zH1                         ; 1:766C push hl                            저장 칸 번호를 보관
    phx
    ldx zL1
    phx
    ldx zD1                         ; 1:766D push de                            저장 위치를 보관
    phx
    ldx zE1
    phx
                                    ; 1:766E exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:766F call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기
    lda #$04                        ; 1:7672 ld a,004h                          원본 페이지 0, 대상 페이지 1
    ldx zE0                         ; 1:7674 ex de,hl                           HL = 화면 위치 (복사 원본)
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 1:7675 pop de                             DE = 저장 위치 (복사 대상)
    stx zE0
    plx
    stx zD0
    ldx zD0                         ; 1:7676 push de
    phx
    ldx zE0
    phx
    ldx zH0                         ; 1:7677 push hl                            화면 위치를 뒤에서 쓰려고 보관
    phx
    ldx zL0
    phx
    jsr vdp_copy_rect_wrap_sy       ; 1:7678 call vdp_copy_rect_wrap_sy         원본 Y가 256을 넘으면 둘로 나누어 복사
    plx                             ; 1:767B pop bc                             BC = 화면 위치 (B = X, C = Y)
    stx zC0
    plx
    stx zB0
    plx                             ; 1:767C pop de                             DE = 저장 위치
    stx zE0
    plx
    stx zD0
    plx                             ; 1:767D pop hl
    stx zL0
    plx
    lda zL0                         ; 1:767E ld a,l                             A = 저장 칸 번호
    plx                             ; 1:767F pop hl                             HL = 부품 +1
    stx zL0
    plx
    stx zH0
    dec zL0                         ; 1:7680 dec l
    sax                             ; 1:7681 ld (hl),047h                       종류 7(복원) + bit6(배경을 저장해 둠)
    lda #$47
    sta (zHL0)
    sax
    inc zL0                         ; 1:7683 inc l
    sax                             ; 1:7684 ld (hl),c                          dy 자리에 VRAM Y (스크롤이 더해진 값)
    lda zC0
    sta (zHL0)
    sax
    inc zL0                         ; 1:7685 inc l
    sax                             ; 1:7686 ld (hl),b                          dx 자리에 화면 X
    lda zB0
    sta (zHL0)
    sax
    inc zL0                         ; 1:7687 inc l                              높이와 너비는 그대로 둠
    inc zL0                         ; 1:7688 inc l
    inc zL0                         ; 1:7689 inc l
    sax                             ; 1:768A ld (hl),e                          원본 Y 자리에 저장 위치 Y
    lda zE0
    sta (zHL0)
    sax
    inc zL0                         ; 1:768B inc l
    sax                             ; 1:768C ld (hl),d                          원본 X 자리에 저장 위치 X
    lda zD0
    sta (zHL0)
    sax
    inc zL0                         ; 1:768D inc l
    sta (zHL0)                      ; 1:768E ld (hl),a                          마지막 바이트에 저장 칸 번호
    rmb0 zXP                        ; 1:768F ret
    rts

; z_obj_b_part_copy_page1_x = 원본 1:7690 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_copy_page1_x:
                                    ; 1:7690 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:7691 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$01                        ; 1:7694 ld a,001h                          원본 페이지 1, 대상 페이지 0
    rmb0 zXP                        ; 1:7696 jp vdp_copy_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 복사
    jmp vdp_copy_rect_wrap_dy

; z_obj_b_part_copy_page1_transparent_x = 원본 1:7699 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_copy_page1_transparent_x:
                                    ; 1:7699 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:769A call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본
    lda #$48                        ; 1:769D ld a,048h                          원본 페이지 1, 대상 페이지 0, 논리 연산 TIMP
    rmb0 zXP                        ; 1:769F jp vdp_copy_logical_wrap_dy        LMMM 복사 (Y가 넘으면 둘로 나눔)
    jmp vdp_copy_logical_wrap_dy

; z_obj_b_part_restore_bg_x = 원본 1:76A4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_restore_bg_x:
                                    ; 1:76A4 exx                                HL = 부품 +1
    lda (zHL0)                      ; 1:76A5 ld e,(hl)                          E = 저장해 둔 VRAM Y
    sta zE0
    inc zL0                         ; 1:76A6 inc l
    lda (zHL0)                      ; 1:76A7 ld d,(hl)                          D = 화면 X
    sta zD0
    inc zL0                         ; 1:76A8 inc l
    lda (zHL0)                      ; 1:76A9 ld c,(hl)                          C = 높이
    sta zC0
    inc zL0                         ; 1:76AA inc l
    lda (zHL0)                      ; 1:76AB ld b,(hl)                          B = 너비
    sta zB0
    inc zL0                         ; 1:76AC inc l
    ldx zD0                         ; 1:76AD push de                            화면 위치를 보관
    phx
    ldx zE0
    phx
    lda (zHL0)                      ; 1:76AE ld e,(hl)                          저장 위치 Y
    sta zE0
    inc zL0                         ; 1:76AF inc l
    lda (zHL0)                      ; 1:76B0 ld d,(hl)                          저장 위치 X
    sta zD0
    inc zL0                         ; 1:76B1 inc l
    lda (zHL0)                      ; 1:76B2 ld a,(hl)                          저장 칸 번호
    ldx zE0                         ; 1:76B3 ex de,hl                           HL = 저장 위치 (복사 원본)
    stx zL0
    ldx zD0
    stx zH0
    plx                             ; 1:76B4 pop de                             DE = 화면 위치 (복사 대상)
    stx zE0
    plx
    stx zD0
    pha                             ; 1:76B5 push af
    php
    lda #$01                        ; 1:76B6 ld a,001h                          원본 페이지 1, 대상 페이지 0
    jsr vdp_copy_rect_wrap_dy       ; 1:76B8 call vdp_copy_rect_wrap_dy         배경 복원
    ply                             ; 1:76BB pop af
    pla
    ora #$80                        ; 1:76BC or 080h                            칸 번호를 CB80h 배열의 하위 주소로
    sta zL0                         ; 1:76BE ld l,a
; [이식] 저장 칸 사용표가 RAM의 다른 페이지로 옮겨져서 상위 바이트를 새 자리로 바꿨다 (값은 어셈블러가 계산).
;        원본 1:76BF~76C0: ld h,0cbh
    ldx #>g_spawn_index             ; 1:76BF ld h,hi(0CB00h)
    stx zH0
    cla                             ; 1:76C1 ld (hl),000h                       0 = 빈 저장 칸
    sta (zHL0)
    rmb0 zXP                        ; 1:76C3 ret
    rts

; z_obj_b_part_fill_rect_x = 원본 1:76D0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_fill_rect_x:
                                    ; 1:76D0 exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:76D1 call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, HL = 원본 필드
    ldx zL0                         ; 1:76D4 ex de,hl                           HL = 화면 위치, D = 원본 X 필드
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda zD0                         ; 1:76D5 ld a,d                             색 바이트 (두 픽셀)
    stz zD0                         ; 1:76D6 ld d,000h                          대상 페이지 0
    rmb0 zXP                        ; 1:76D8 jp vdp_fill_rect_wrap_dy           대상 Y가 256을 넘으면 둘로 나누어 칠함
    jmp vdp_fill_rect_wrap_dy

; z_obj_b_part_fill_ring_x = 원본 1:76DB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_b_part_fill_ring_x:
                                    ; 1:76DB exx                                HL = 부품 +1
    jsr z_obj_b_part_read_copy_params ; 1:76DC call obj_b_part_read_copy_params   DE = 화면 위치, BC = 크기, L = 타일 번호
    lda g_vscroll_px                ; 1:76DF ld a,(g_vscroll_px)                앞에서 더한 세로 스크롤
    eor #$FF                        ; 1:76E2 neg                                부호를 바꿈
    inc a
    clc                             ; 1:76E4 add a,e                            스크롤을 빼서 화면 기준 Y로 되돌림
    adc zE0
    sta zE0                         ; 1:76E5 ld e,a
    lda zB0                         ; 1:76E6 ld a,b                             너비 (픽셀)
    lsr a                           ; 1:76E7 rrca                               8로 나눔
    lsr a                           ; 1:76E8 rrca
    lsr a                           ; 1:76E9 rrca
    and #$1F                        ; 1:76EA and 01fh                           너비 (타일 수)
    sta zB0                         ; 1:76EC ld b,a
    lda zC0                         ; 1:76ED ld a,c                             높이 (픽셀)
    lsr a                           ; 1:76EE rrca                               8로 나눔
    lsr a                           ; 1:76EF rrca
    lsr a                           ; 1:76F0 rrca
    and #$1F                        ; 1:76F1 and 01fh                           높이 (타일 수)
    sta zC0                         ; 1:76F3 ld c,a
    lda zL0                         ; 1:76F4 ld a,l                             채울 타일 번호
    jmp z_ring_fill_tile_rect       ; 1:76F5 jp ring_fill_tile_rect             ring_fill_tile_rect가 스크롤을 다시 더함

; z_L_76F8_x = 원본 1:76F8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_76F8_x:
    ldx #<$0004                     ; 1:76F8 ld de,00004h                       읽는 간격 4바이트
    stx zE1
    stz zD1

; z_L_76FB_x = 원본 1:76FB (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_76FB_x:
    cmp (zHL1)                      ; 1:76FB cp (hl)
    bcc r1_76FC_2                   ; 1:76FC ret nc                             값이 A 이하이면 끝
    smb0 zXP
    rts
r1_76FC_2:
    clc                             ; 1:76FD add hl,de                          다음 바이트
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    dec zB1                         ; 1:76FE djnz L_76FB
    bne z_L_76FB_x
    smb0 zXP                        ; 1:7700 ret
    rts

; z_set_vy_x = 원본 1:792A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_set_vy_x:
    ldy #$07                        ; 1:792A ld (ix+007h),e                     +07h = Y 속도 소수부
    lda zE1
    sta (zIX),y
    ldy #$08                        ; 1:792D ld (ix+008h),d                     +08h = Y 속도 정수부
    lda zD1
    sta (zIX),y
    rts                             ; 1:7930 ret

; z_set_vx_x = 원본 1:7931 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_set_vx_x:
    ldy #$09                        ; 1:7931 ld (ix+009h),e                     +09h = X 속도 소수부
    lda zE1
    sta (zIX),y
    ldy #$0A                        ; 1:7934 ld (ix+00ah),d                     +0Ah = X 속도 정수부
    lda zD1
    sta (zIX),y
    rts                             ; 1:7937 ret

; z_item_fx_02_screen_clear_x = 원본 1:7F04 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_02_screen_clear_x:
    lda #$01                        ; 1:7F04 ld a,001h
    sta g_mass_destroy_req          ; 1:7F06 ld (g_mass_destroy_req),a          요청만 남김
    rts                             ; 1:7F09 ret

; z_item_fx_0D_scroll_stop_x = 원본 1:7F0A (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_0D_scroll_stop_x:
    jsr z_item_count_inc_x          ; 1:7F0A call item_count_inc                HL = 이 아이템의 칸(g_scroll_stop_timer)
    lda #$5A                        ; 1:7F0D ld (hl),05ah                       90틱. 늘린 개수는 이 값으로 덮어씀
    sta (zHL1)
    lda g_snd_save_lock             ; 1:7F0F ld a,(g_snd_save_lock)             이미 다른 곡 위에 겹쳐 연주 중인가
                                    ; 1:7F12 or a
    beq r1_7F13_2                   ; 1:7F13 ret nz                             그렇다면 곡을 다시 시작하지 않음
    rts
r1_7F13_2:
    lda #$4C                        ; 1:7F14 ld a,04ch                          스크롤 정지 중의 곡
    jmp sound_request_filtered      ; 1:7F16 jp sound_request_filtered

; z_item_fx_03_invincible_x = 원본 1:7F19 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_03_invincible_x:
    cla                             ; 1:7F19 xor a                              두 타이머는 함께 켜지지 않음
    sta g_ram_timer                 ; 1:7F1A ld (g_ram_timer),a                 몸통 공격 해제
    bra z_item_fx_set_timer_13_x    ; 1:7F1D jr item_fx_set_timer_13            C = 03h이므로 g_invincible_timer에 0Dh

; z_item_fx_05_ram_invincible_x = 원본 1:7F1F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_05_ram_invincible_x:
    cla                             ; 1:7F1F xor a
    sta g_invincible_timer          ; 1:7F20 ld (g_invincible_timer),a          무적 해제. 이어서 g_ram_timer에 0Dh

; z_item_fx_set_timer_13_x = 원본 1:7F23 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_set_timer_13_x:
    jsr z_item_count_inc_x          ; 1:7F23 call item_count_inc                HL = 이 번호의 칸
    lda #$0D                        ; 1:7F26 ld (hl),00dh                       0Dh × 32프레임. 늘린 개수는 덮어씀
    sta (zHL1)
    lda #$18                        ; 1:7F28 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F2A jp sound_request_filtered

; z_item_fx_counter_01_0C_x = 원본 1:7F2D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_counter_01_0C_x:
    jsr z_item_count_inc_x          ; 1:7F2D call item_count_inc                한도: 01h는 3, 0Ch는 1
    bcc r1_7F30_2                   ; 1:7F30 call c,noop_hook_item_counter      늘었을 때 부르지만 내용이 없는 루틴
    jsr z_noop_hook_item_counter_x
r1_7F30_2:
    lda #$18                        ; 1:7F33 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F35 jp sound_request_filtered

; z_item_fx_0A_0B_map_x = 원본 1:7F38 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_0A_0B_map_x:
    jsr z_item_count_inc_x          ; 1:7F38 call item_count_inc                HL = g_area_map_uses 또는 g_stage_map_count
    bcs r1_7F3B_2                   ; 1:7F3B ret nc                             한도에 닿아 있음
    rts
r1_7F3B_2:
    inc zL1                         ; 1:7F3C inc hl                             다음 바이트 = 지도를 얻은 스테이지 비트
    bne m1_7F3C_2
    inc zH1
m1_7F3C_2:
    lda g_stage                     ; 1:7F3D ld a,(g_stage)
    sta zB1                         ; 1:7F40 ld b,a                             B = 스테이지 번호(1~6)
    jsr z_bit_mask_from_index_x     ; 1:7F41 call bit_mask_from_index           A = 1 << (스테이지 - 1)
    ora (zHL1)                      ; 1:7F44 or (hl)                            이미 얻은 스테이지에 더함
    sta (zHL1)                      ; 1:7F45 ld (hl),a                          지도를 볼 수 있는 스테이지 기록
    lda #$18                        ; 1:7F46 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F48 jp sound_request_filtered

; z_item_fx_0E_warp_ticket_x = 원본 1:7F4B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_0E_warp_ticket_x:
    jsr z_item_count_inc_x          ; 1:7F4B call item_count_inc                한도 1
    lda #$18                        ; 1:7F4E ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F50 jp sound_request_filtered

; z_item_fx_count_only_x = 원본 1:7F53 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_count_only_x:
    jsr z_item_count_inc_x          ; 1:7F53 call item_count_inc                한도: 06h와 08h는 C8h, 09h는 5
    lda #$18                        ; 1:7F56 ld a,018h                          효과음 18h
    jmp sound_request_filtered      ; 1:7F58 jp sound_request_filtered

; z_item_fx_04_shot_power_x = 원본 1:7FA1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_item_fx_04_shot_power_x:
    jsr z_item_count_inc_x          ; 1:7FA1 call item_count_inc                g_shot_power + 1 (한도 3)
    lda #$18                        ; 1:7FA4 ld a,018h                          효과음 18h
    jsr sound_request_filtered      ; 1:7FA6 call sound_request_filtered
    lda g_shot_power                ; 1:7FA9 ld a,(g_shot_power)                사격 단계 (0~2가 정상 항목)
    ldx #<(d_tbl_shot_power)        ; 1:7FAC ld de,tbl_shot_power
    stx zE1
    ldx #>(d_tbl_shot_power)
    stx zD1
    jsr z_read_word_table_de_x      ; 1:7FAF call read_word_table_de            E = 동시 발사 수, D = 수명
    lda zE1                         ; 1:7FB2 ld a,e
    sta g_shot_max                  ; 1:7FB3 ld (g_shot_max),a                  화면에 함께 있을 수 있는 탄 수
    lda zD1                         ; 1:7FB6 ld a,d
    sta g_shot_lifetime             ; 1:7FB7 ld (g_shot_lifetime),a             탄 수명(틱)
    rts                             ; 1:7FBA ret

; z_player_shot15_init_then_move_x = 원본 2:91C2 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot15_init_then_move_x:
    ldy #$01                        ; 2:91C2 ld a,(ix+001h)                     +1 = 속도를 정했는지
    lda (zIX),y
                                    ; 2:91C5 or a
    bne z_player_shot_move_xy_x     ; 2:91C6 jr nz,player_shot_move_xy          이미 정했으면 이동
    lda g_weapon6_angle             ; 2:91C8 ld a,(g_weapon6_angle)             발사 순번
    and #$07                        ; 2:91CB and 007h                           8가지 방향
    asl a                           ; 2:91CD add a,a                            항목이 4바이트라 워드 색인으로 2배
    ldx #<(d_tbl_shot6_speed)       ; 2:91CE ld de,tbl_shot6_speed              순번별 속도 표
    stx zE1
    ldx #>(d_tbl_shot6_speed)
    stx zD1
    jsr z_read_word_table_de_x      ; 2:91D1 call read_word_table_de            DE = vy, HL = vy의 상위 바이트 주소
    ldy #$06                        ; 2:91D4 ld (ix+006h),e                     +6, +7 = y 속도
    lda zE1
    sta (zIX),y
    ldy #$07                        ; 2:91D7 ld (ix+007h),d
    lda zD1
    sta (zIX),y
    inc zL1                         ; 2:91DA inc hl                             이어지는 vx 워드
    bne m2_91DA_2
    inc zH1
m2_91DA_2:
    lda (zHL1)                      ; 2:91DB ld e,(hl)
    sta zE1
    inc zL1                         ; 2:91DC inc hl
    bne m2_91DC_2
    inc zH1
m2_91DC_2:
    lda (zHL1)                      ; 2:91DD ld d,(hl)
    sta zD1
    ldy #$08                        ; 2:91DE ld (ix+008h),e                     +8, +9 = x 속도
    lda zE1
    sta (zIX),y
    ldy #$09                        ; 2:91E1 ld (ix+009h),d
    lda zD1
    sta (zIX),y
    ldy #$01                        ; 2:91E4 inc (ix+001h)                      속도를 정했다는 표시
    lda (zIX),y
    inc a
    sta (zIX),y
    smb0 zXP                        ; 2:91E7 ret
    rts

; z_player_shot_move_stop_vx_at_wall_x = 원본 2:91E8 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_move_stop_vx_at_wall_x:
    jsr z_player_shot_move_xy_x     ; 2:91E8 call player_shot_move_xy           DE = 새 y, BC = y 속도로 돌아온다
    jmp z_L_921E                    ; 2:91EB jr L_921E

; z_player_shot_move_xy_x = 원본 2:91ED (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_move_xy_x:
                                    ; 2:91ED exx                                HL = 탄 칸
    ldx zH0                         ; 2:91EE push hl
    phx
    ldx zL0
    phx
    jsr z_player_shot_terrain_interact ; 2:91EF call player_shot_terrain_interact  부서지는 타일과 벽 처리
    plx                             ; 2:91F2 pop hl
    stx zL0
    plx
    stx zH0
    inc zL0                         ; 2:91F3 inc l                              +4로
    inc zL0                         ; 2:91F4 inc l
    inc zL0                         ; 2:91F5 inc l
    inc zL0                         ; 2:91F6 inc l
    lda (zHL0)                      ; 2:91F7 ld e,(hl)                          DE = 현재 x (8.8)
    sta zE0
    inc zL0                         ; 2:91F8 inc l
    lda (zHL0)                      ; 2:91F9 ld d,(hl)                          DE의 상위 = x 정수부
    sta zD0
    inc zL0                         ; 2:91FA inc l                              +8로
    inc zL0                         ; 2:91FB inc l
    inc zL0                         ; 2:91FC inc l
    ldx zL0                         ; 2:91FD ld (0e804h),hl                     x 속도 칸의 주소를 보관
    stx g_scratch+4
    ldx zH0
    stx g_scratch+4+1
    ldx zE0                         ; 2:9200 ld (0e806h),de
    stx g_scratch+6
    ldx zD0
    stx g_scratch+6+1
    lda (zHL0)                      ; 2:9204 ld c,(hl)                          BC = x 속도
    sta zC0
    inc zL0                         ; 2:9205 inc l
    lda (zHL0)                      ; 2:9206 ld b,(hl)
    sta zB0
    ldx zL0                         ; 2:9207 ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    clc                             ; 2:9208 add hl,bc                          새 x = x + x 속도
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    ldx zL0                         ; 2:9209 ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    dec zL0                         ; 2:920A dec l                              +5로 되돌아감
    dec zL0                         ; 2:920B dec l
    dec zL0                         ; 2:920C dec l
    dec zL0                         ; 2:920D dec l
    lda zD0                         ; 2:920E ld (hl),d                          새 x 저장
    sta (zHL0)
    dec zL0                         ; 2:920F dec l
    lda zE0                         ; 2:9210 ld (hl),e
    sta (zHL0)
    dec zL0                         ; 2:9211 dec l                              +2로
    dec zL0                         ; 2:9212 dec l
    ldx zE0                         ; 2:9213 ld (g_scratch),de                  새 x
    stx g_scratch
    ldx zD0
    stx g_scratch+1
    ldx zC0                         ; 2:9217 ld (0e802h),bc                     x 속도
    stx g_scratch+2
    ldx zB0
    stx g_scratch+2+1
    bra z_player_shot_add_y_velocity ; 2:921B jp player_shot_add_y_velocity      y 속도를 더하고 복귀

; 散의 좌우 탄: 두 틱 뒤의 자리에 벽이 있으면 x 속도를 지운다.
; 입력: DE = 새 y, BC = y 속도, 임시 영역 = 새 x와 x 속도.
z_L_921E:
    ldx zB0                         ; 2:921E ld h,b
    stx zH0
    ldx zC0                         ; 2:921F ld l,c
    stx zL0
    asl zL0                         ; 2:9220 add hl,hl                          y 속도의 두 배
    rol zH0
    clc                             ; 2:9221 add hl,de                          두 틱 뒤의 y
    lda zL0
    adc zE0
    lda zH0
    adc zD0
    sta zH0
    lda zH0                         ; 2:9222 ld a,h
    clc                             ; 2:9223 add a,008h                         그보다 8픽셀 아래를 본다
    adc #$08
    ldx g_scratch                   ; 2:9225 ld de,(g_scratch)                  새 x
    stx zE0
    ldx g_scratch+1
    stx zD0
    ldx g_scratch+2                 ; 2:9229 ld hl,(0e802h)                     x 속도
    stx zL0
    ldx g_scratch+2+1
    stx zH0
    asl zL0                         ; 2:922C add hl,hl                          x 속도의 두 배
    rol zH0
    clc                             ; 2:922D add hl,de                          두 틱 뒤의 x
    sax
    lda zL0
    adc zE0
    lda zH0
    adc zD0
    sta zH0
    sax
    ldx zH0                         ; 2:922E ld d,h                             D = 검사할 x
    stx zD0
    sta zE0                         ; 2:922F ld e,a                             E = 검사할 y
    jsr z_terrain_shot_block_at     ; 2:9230 call terrain_shot_block_at         carry = 탄을 막는 지형 (속성 bit2)
    bcs r2_9233_2                   ; 2:9233 ret nc                             막지 않으면 그대로
    rmb0 zXP
    rts
r2_9233_2:
    ldx g_scratch+4                 ; 2:9234 ld hl,(0e804h)                     +8 = x 속도 칸
    stx zL0
    ldx g_scratch+4+1
    stx zH0
    cla                             ; 2:9237 xor a
    sta (zHL0)                      ; 2:9238 ld (hl),a                          x 속도를 0으로
    inc zL0                         ; 2:9239 inc l
    sta (zHL0)                      ; 2:923A ld (hl),a
    rmb0 zXP                        ; 2:923B ret
    rts

; z_player_shot_move_vertical_x = 원본 2:923C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_move_vertical_x:
                                    ; 2:923C exx                                HL = 탄 칸
    inc zL0                         ; 2:923D inc l                              +2로
    inc zL0                         ; 2:923E inc l
    jsr z_player_shot_add_y_velocity ; 2:923F call player_shot_add_y_velocity
    jmp z_L_927E                    ; 2:9242 jr L_927E                          지형 검사

; ---- player_shot_add_y_velocity   원본 2:9244  (원본 파일 5244h)
; 탄의 y에 y 속도를 더한다 (8.8).
; 입력: HL = 탄 칸 + 2. 출력: DE = 새 y, BC = y 속도, HL = 처음 값. 파괴: F.
z_player_shot_add_y_velocity:
    lda (zHL0)                      ; 2:9244 ld e,(hl)                          DE = 현재 y (8.8)
    sta zE0
    inc zL0                         ; 2:9245 inc l
    lda (zHL0)                      ; 2:9246 ld d,(hl)
    sta zD0
    inc zL0                         ; 2:9247 inc l                              +6으로
    inc zL0                         ; 2:9248 inc l
    inc zL0                         ; 2:9249 inc l
    lda (zHL0)                      ; 2:924A ld c,(hl)                          BC = y 속도
    sta zC0
    inc zL0                         ; 2:924B inc l
    lda (zHL0)                      ; 2:924C ld b,(hl)                          상위 바이트
    sta zB0
    ldx zL0                         ; 2:924D ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    clc                             ; 2:924E add hl,bc                          새 y = y + y 속도
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    ldx zL0                         ; 2:924F ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    dec zL0                         ; 2:9250 dec l                              +3으로 되돌아감
    dec zL0                         ; 2:9251 dec l
    dec zL0                         ; 2:9252 dec l
    dec zL0                         ; 2:9253 dec l
    lda zD0                         ; 2:9254 ld (hl),d                          새 y 저장
    sta (zHL0)
    dec zL0                         ; 2:9255 dec l
    lda zE0                         ; 2:9256 ld (hl),e
    sta (zHL0)
    rmb0 zXP                        ; 2:9257 ret
    rts

; z_player_shot_orbit_player_x = 원본 2:9258 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_orbit_player_x:
                                    ; 2:9258 exx                                HL = 탄 칸
    inc zL0                         ; 2:9259 inc l
    lda (zHL0)                      ; 2:925A inc (hl)                           +1 회전 카운터
    inc a
    sta (zHL0)
    lda (zHL0)                      ; 2:925B ld a,(hl)
    cmp #$80                        ; 2:925C cp 080h                            80h틱이 지났는가
    beq z_L_928D                    ; 2:925E jp z,L_928D                        지났으면 소멸
    and #$07                        ; 2:9261 and 007h                           8자리
    ldx zH0                         ; 2:9263 push hl
    phx
    ldx zL0
    phx
    ldx #<(d_tbl_shot_orbit_offset) ; 2:9264 ld de,tbl_shot_orbit_offset        8자리의 상대 좌표 표
    stx zE0
    ldx #>(d_tbl_shot_orbit_offset)
    stx zD0
    jsr z_read_word_table_de        ; 2:9267 call read_word_table_de            E = 상대 y, D = 상대 x
    plx                             ; 2:926A pop hl
    stx zL0
    plx
    stx zH0
    inc zL0                         ; 2:926B inc l                              +3 = y로
    inc zL0                         ; 2:926C inc l
    lda g_player_draw_y             ; 2:926D ld a,(g_player_draw_y)
    clc                             ; 2:9270 add a,e                            플레이어를 그린 y + 상대 y
    adc zE0
    clc                             ; 2:9271 add a,0fch                         4픽셀 위로 보정
    adc #$FC
    sta (zHL0)                      ; 2:9273 ld (hl),a                          새 y
                                    ; 2:9274 ld e,a
    inc zL0                         ; 2:9275 inc l                              +5 = x로
    inc zL0                         ; 2:9276 inc l
    lda g_player_draw_x             ; 2:9277 ld a,(g_player_draw_x)
    clc                             ; 2:927A add a,d                            플레이어를 그린 x + 상대 x
    adc zD0
    sta (zHL0)                      ; 2:927B ld (hl),a                          새 x
                                    ; 2:927C ld d,a
    rmb0 zXP                        ; 2:927D ret
    rts

; 새 자리의 지형이 탄을 막으면 없앤다. 점프 높이 7 이상에서 쏜 탄은 막히지 않는다.
z_L_927E:
    lda (zIX)                       ; 2:927E bit 6,(ix+000h)                    bit6 = 높은 곳에서 쏨 (소멸 대기 FFh도 해당)
    and #$40
    beq r2_9282_2                   ; 2:9282 ret nz
    rmb0 zXP
    rts
r2_9282_2:
    ldy #$05                        ; 2:9283 ld d,(ix+005h)                     검사할 x (정수부)
    lda (zIX),y
    sta zD0
    ldy #$03                        ; 2:9286 ld e,(ix+003h)                     검사할 y (정수부)
    lda (zIX),y
    sta zE0
    jsr z_terrain_shot_block_at     ; 2:9289 call terrain_shot_block_at         탄을 막는 지형이면 carry (속성 bit2)
    bcs r2_928C_2                   ; 2:928C ret nc
    rmb0 zXP
    rts
r2_928C_2:
z_L_928D:
    lda #$FF                        ; 2:928D ld (ix+000h),0ffh                  소멸 대기 표시
    sta (zIX)
    rmb0 zXP                        ; 2:9291 ret
    rts

; z_player_shot_move_vert_break_tiles_x = 원본 2:9292 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_move_vert_break_tiles_x:
    jsr z_player_shot_move_vertical_x ; 2:9292 call player_shot_move_vertical     벽에 막혀 소멸 표시가 되어도 아래 처리는 한다

; ---- player_shot_terrain_interact   원본 2:9295  (원본 파일 5295h)
; 탄이 있는 타일과 바로 아래 타일을 보고, 부서지는 지형을 다른 타일로 바꾼다.
; 아래 타일의 속성이 50h면 바꾸고, 탄 자리의 속성이 51h나 61h면 관통 횟수를 1 줄이고 바꾼다.
; 그 밖에 탄을 막는 지형(bit2)이면 탄을 없앤다(bit6 탄은 예외).
; 새 타일 번호 C440h, C442h는 쓰는 코드의 호출자를 찾지 못해 늘 0으로 보인다(추정).
; 입력: IX = 탄 칸. 파괴: 주·보조 AF, BC, DE, HL. 임시: E830h 좌표, E812h와 E814h {타일, 속성}.
z_player_shot_terrain_interact:
    ldy #$03                        ; 2:9295 ld a,(ix+003h)
    lda (zIX),y
    sta zE0                         ; 2:9298 ld e,a                             탄의 y
    ldy #$05                        ; 2:9299 ld a,(ix+005h)
    lda (zIX),y
    sta zD0                         ; 2:929C ld d,a                             탄의 x
    ldx zE0                         ; 2:929D ld (0e830h),de                     좌표 보관
    stx $3F30
    ldx zD0
    stx $3F30+1
    jsr z_screen_to_ring_addr       ; 2:92A1 call screen_to_ring_addr           HL = 링 버퍼에서 탄 자리의 타일
    lda (zHL0)                      ; 2:92A4 ld e,(hl)                          타일 번호
    sta zE0
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 2:92A5~92A6: ld d,0c9h
    ldx #>tbl_tile_attr             ; 2:92A5 ld d,hi(0C900h)
    stx zD0
    lda (zDE0)                      ; 2:92A7 ld a,(de)                          탄 자리의 속성
    sta zD0                         ; 2:92A8 ld d,a
    ldx zE0                         ; 2:92A9 ld (0e812h),de                     E812h = 타일, E813h = 속성
    stx g_scratch+18
    ldx zD0
    stx g_scratch+18+1
    ldx #<$0020                     ; 2:92AD ld de,00020h                       한 행 = 20h바이트
    stx zE0
    stz zD0
    clc                             ; 2:92B0 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    rmb2 zH0                        ; 2:92B1 res 2,h                            링 버퍼 끝(E400h)을 넘으면 E000h로
    lda (zHL0)                      ; 2:92B3 ld e,(hl)                          바로 아래 타일
    sta zE0
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 2:92B4~92B5: ld d,0c9h
    ldx #>tbl_tile_attr             ; 2:92B4 ld d,hi(0C900h)
    stx zD0
    lda (zDE0)                      ; 2:92B6 ld a,(de)
    sta zD0                         ; 2:92B7 ld d,a
    ldx zE0                         ; 2:92B8 ld (0e814h),de                     E814h = 타일, E815h = 속성
    stx g_scratch+20
    ldx zD0
    stx g_scratch+20+1
    lda zD0                         ; 2:92BC ld a,d
    cmp #$50                        ; 2:92BD cp 050h                            아래가 50h: 51h 블록의 아래쪽으로 보임 (추정)
    bne z_L_92E6                    ; 2:92BF jr nz,L_92E6
    ldx $3F30                       ; 2:92C1 ld de,(0e830h)                     탄의 좌표
    stx zE0
    ldx $3F30+1
    stx zD0
    lda zE0                         ; 2:92C5 ld a,e
    clc                             ; 2:92C6 add a,008h                         8픽셀 아래의 좌표
    adc #$08
    sta zE0                         ; 2:92C8 ld e,a
    ldx zD0                         ; 2:92C9 push de
    phx
    ldx zE0
    phx
    lda g_break_tile_50             ; 2:92CA ld a,(g_break_tile_50)             대신 놓을 타일 번호
    jsr z_ring_set_tile             ; 2:92CD call ring_set_tile                 지도 버퍼의 타일 교체
    plx                             ; 2:92D0 pop de
    stx zE0
    plx
    stx zD0
    ldx #<$00B8                     ; 2:92D1 ld hl,000b8h                       원본 그림 (0, B8h)
    stx zL0
    stz zH0
    jsr r_reg                       ; 2:92D4 ld a,r                             R 레지스터를 난수로 쓴다
    lsr a                           ; 2:92D6 rrca
    bcs z_L_92DB                    ; 2:92D7 jr c,L_92DB                        bit0이 1이면 그대로
    smb3 zH0                        ; 2:92D9 set 3,h                            0이면 원본 x = 8 (두 그림 가운데 하나)
z_L_92DB:
    jsr z_screen_pos_align8_scrolled ; 2:92DB call screen_pos_align8_scrolled    화면의 타일 칸에 맞춘 대상 좌표
    lda #$01                        ; 2:92DE ld a,001h                          원본 페이지 1, 대상 페이지 0
    ldx #<$0808                     ; 2:92E0 ld bc,00808h                       크기 8x8
    stx zC0
    ldx #>$0808
    stx zB0
    jsr vdp_copy_rect_wrap_dy       ; 2:92E3 call vdp_copy_rect_wrap_dy         바뀐 타일을 화면에 그린다
z_L_92E6:
    lda g_scratch+19                ; 2:92E6 ld a,(0e813h)                      탄 자리의 속성
    cmp #$61                        ; 2:92E9 cp 061h                            61h = 부서지는 지형
    beq z_L_92F1                    ; 2:92EB jr z,L_92F1
    cmp #$51                        ; 2:92ED cp 051h                            51h = 부서지는 지형
    bne z_L_9314                    ; 2:92EF jr nz,L_9314                       둘 다 아니면 벽 검사로
z_L_92F1:
    ldy #$0A                        ; 2:92F1 dec (ix+00ah)                      +0Ah 관통 횟수
    lda (zIX),y
    dec a
    sta (zIX),y
    jsr z_player_shot_expire_if_negative_0a ; 2:92F4 call player_shot_expire_if_negative_0a 음수가 되면 탄 소멸
    lda g_break_tile_51             ; 2:92F7 ld a,(g_break_tile_51)             대신 놓을 타일 번호
    ldx $3F30                       ; 2:92FA ld de,(0e830h)
    stx zE0
    ldx $3F30+1
    stx zD0
    jsr z_ring_set_tile             ; 2:92FE call ring_set_tile                 탄이 사라져도 타일은 바꾼다
    ldx $3F30                       ; 2:9301 ld de,(0e830h)                     탄의 좌표
    stx zE0
    ldx $3F30+1
    stx zD0
    ldx #<$18B8                     ; 2:9305 ld hl,018b8h                       원본 그림 (18h, B8h)
    stx zL0
    ldx #>$18B8
    stx zH0
    jsr z_screen_pos_align8_scrolled ; 2:9308 call screen_pos_align8_scrolled    화면의 타일 칸에 맞춘 대상 좌표
    lda #$01                        ; 2:930B ld a,001h                          원본 페이지 1, 대상 페이지 0
    ldx #<$0808                     ; 2:930D ld bc,00808h                       크기 8x8
    stx zC0
    ldx #>$0808
    stx zB0
    jsr vdp_copy_rect_wrap_dy       ; 2:9310 call vdp_copy_rect_wrap_dy         바뀐 타일을 화면에 그린다
    rmb0 zXP                        ; 2:9313 ret
    rts
z_L_9314:
    lda (zIX)                       ; 2:9314 bit 6,(ix+000h)                    높은 곳에서 쏜 탄은 벽을 무시
    and #$40
    beq r2_9318_2                   ; 2:9318 ret nz
    rmb0 zXP
    rts
r2_9318_2:
    lda g_scratch+19                ; 2:9319 ld a,(0e813h)                      탄 자리의 속성
    lsr a                           ; 2:931C rrca                               세 번 돌려 bit2(탄을 막음)를 carry로
    bcc m2_931C_2
    ora #$80
m2_931C_2:
    lsr a                           ; 2:931D rrca
    bcc m2_931D_2
    ora #$80
m2_931D_2:
    lsr a                           ; 2:931E rrca
    bcs r2_931F_2                   ; 2:931F ret nc                             막지 않으면 끝
    rmb0 zXP
    rts
r2_931F_2:
    bra z_L_9333                    ; 2:9320 jr L_9333                          탄 소멸

; 탄을 소멸 대기로 표시한다. 수명 끝, 벽 충돌도 이곳으로 온다.
z_L_9333:
    lda #$FF                        ; 2:9333 ld (ix+000h),0ffh                  FFh = 소멸 대기. 그리기 루틴이 칸을 비운다
    sta (zIX)
    rmb0 zXP                        ; 2:9337 ret
    rts

; z_objA_init_18_x = 원본 3:AA84 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_18_x:
    jsr z_free_if_near_after_column_change_x ; 3:AA84 call free_if_near_after_column_change 열을 옮긴 직후 플레이어 근처면 해제 (아래는 계속 실행)
    ldy #$1A                        ; 3:AA87 ld (ix+01ah),000h                  +1Ah: 종류 구분 0 = 타입 18h
    cla
    sta (zIX),y
    ldx #<(d_objA18_param)          ; 3:AA8B ld hl,objA18_param
    stx zL1
    ldx #>(d_objA18_param)
    stx zH1
    jsr z_obj_a18_init_common_x     ; 3:AA8E call obj_a18_init_common           이동값, 상자, 타이머 공통 설정
    lda g_rank                      ; 3:AA91 ld a,(g_rank)
    sta zB1                         ; 3:AA94 ld b,a
    lda #$15                        ; 3:AA95 ld a,015h                          투하 간격 = 21 - 랭크
    sec                             ; 3:AA97 sub b
    sbc zB1
    ldy #$1B                        ; 3:AA98 ld (ix+01bh),a                     +1Bh: 공격 간격 (공통 설정값을 덮어씀)
    sta (zIX),y
    ldy #$19                        ; 3:AA9B ld (ix+019h),a                     +19h: 공격까지 남은 틱
    sta (zIX),y
    rts                             ; 3:AA9E ret

; z_objA_init_19_x = 원본 3:AAAA (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_19_x:
    ldy #$1A                        ; 3:AAAA ld (ix+01ah),001h                  +1Ah: 종류 구분 1 = 타입 19h
    lda #$01
    sta (zIX),y
    ldx #<(d_objA19_param)          ; 3:AAAE ld hl,objA19_param                 그림만 타입 18h와 다름
    stx zL1
    ldx #>(d_objA19_param)
    stx zH1

; z_obj_a18_init_common_x = 원본 3:AAB1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_a18_init_common_x:
    jsr z_obj_load_motion_template_x ; 3:AAB1 call obj_load_motion_template      HL의 11바이트를 +07h~+11h에 복사
    ldx #<(d_objA18_box)            ; 3:AAB4 ld hl,objA18_box
    stx zL1
    ldx #>(d_objA18_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:AAB7 call obj_set_hitbox                판정 종류도 0(플레이어와 탄)으로 둔다
    lda g_rank                      ; 3:AABA ld a,(g_rank)
    sta zB1                         ; 3:AABD ld b,a
    lda #$1A                        ; 3:AABE ld a,01ah                          공격 간격 = 26 - 랭크
    sec                             ; 3:AAC0 sub b
    sbc zB1
    ldy #$1B                        ; 3:AAC1 ld (ix+01bh),a                     +1Bh: 공격 간격
    sta (zIX),y
    ldy #$19                        ; 3:AAC4 ld (ix+019h),a                     +19h: 공격까지 남은 틱
    sta (zIX),y
    lda zB1                         ; 3:AAC7 ld a,b
    lsr a                           ; 3:AAC8 srl a                              랭크 / 4
    lsr a                           ; 3:AACA srl a
    sta zB1                         ; 3:AACC ld b,a
    lda #$09                        ; 3:AACD ld a,009h                          가속·감속 시간 = 9 - 랭크/4틱
    sec                             ; 3:AACF sub b
    sbc zB1
    ldy #$18                        ; 3:AAD0 ld (ix+018h),a                     +18h: 가속 시간의 기준값
    sta (zIX),y
    ldy #$17                        ; 3:AAD3 ld (ix+017h),a                     +17h: 현재 상태의 남은 틱
    sta (zIX),y
    rts                             ; 3:AAD6 ret

; z_objA_init_2F_x = 원본 3:AC4E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_2F_x:
    ldx #<(d_objA2F_box)            ; 3:AC4E ld hl,objA2F_box                   크기 0인 상자
    stx zL1
    ldx #>(d_objA2F_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:AC51 call obj_set_hitbox                판정 종류는 0이지만 크기가 없다
    ldx #<(d_objA2F_param)          ; 3:AC54 ld hl,objA2F_param
    stx zL1
    ldx #>(d_objA2F_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:AC57 call obj_load_motion_template      위로 1픽셀씩, 8틱
    ldx #<$000A                     ; 3:AC5A ld hl,0000ah                       점수 +10
    stx zL1
    stz zH1
    jmp z_add_score_x               ; 3:AC5D jp add_score

; z_objA_init_2D_x = 원본 3:AC8F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_2D_x:
    lda g_cheat_big_pickups         ; 3:AC8F ld a,(g_cheat_big_pickups)         큰 깃털 치트 (init_2D, init_2E 공용)
                                    ; 3:AC92 or a
    beq z_L_AC99_x                  ; 3:AC93 jr z,L_AC99
    lda #$2D                        ; 3:AC95 ld (ix+000h),02dh                  치트면 2Eh도 2Dh(+10)로 바꾼다
    sta (zIX)

; z_L_AC99_x = 원본 3:AC99 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_AC99_x:
    ldx #<(d_objA2D_box)            ; 3:AC99 ld hl,objA2D_box
    stx zL1
    ldx #>(d_objA2D_box)
    stx zH1
    jsr z_obj_set_hitbox_x          ; 3:AC9C call obj_set_hitbox
    ldy #$17                        ; 3:AC9F ld (ix+017h),000h                  +17h: 버튼 누른 횟수 (읽는 코드를 찾지 못함)
    cla
    sta (zIX),y
    ldy #$74                        ; 3:ACA3 ld (ix+074h),001h                  +74h = 1: 탄과만 판정. 줍기는 갱신 루틴이 직접 검사
    lda #$01
    sta (zIX),y
    lda (zIX)                       ; 3:ACA7 ld a,(ix+000h)
    cmp #$2D                        ; 3:ACAA cp 02dh                            큰 깃털인가
    php                             ; 3:ACAC ld hl,0000ah                       큰 깃털은 점수 10 (플래그는 그대로)
    ldx #<$000A
    stx zL1
    stz zH1
    plp
    beq z_L_ACB4_x                  ; 3:ACAF jr z,L_ACB4
    ldx #<$0001                     ; 3:ACB1 ld hl,00001h                       작은 깃털은 점수 1
    stx zL1
    stz zH1

; z_L_ACB4_x = 원본 3:ACB4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_ACB4_x:
    jsr z_add_score_x               ; 3:ACB4 call add_score                     줍기 전에 미리 점수를 준다
    ldx #<(d_objA2D_param)          ; 3:ACB7 ld hl,objA2D_param
    stx zL1
    ldx #>(d_objA2D_param)
    stx zH1
    jsr z_obj_load_motion_template_x ; 3:ACBA call obj_load_motion_template      좌우로 흔들리며 내려오는 이동값
    ldy #$05                        ; 3:ACBD ld a,(ix+005h)
    lda (zIX),y
    cmp #$80                        ; 3:ACC0 cp 080h                            왼쪽 절반에서 나왔으면 오른쪽으로 출발
    bcs r3_ACC2_2                   ; 3:ACC2 ret c
    rts
r3_ACC2_2:
    jmp z_neg_vx_x                  ; 3:ACC3 jp neg_vx                          오른쪽 절반이면 왼쪽으로 출발

; z_objA_init_34_x = 원본 3:AF1D (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_34_x:
    ldx #<(d_objA3x_box_1)          ; 3:AF1D ld hl,objA3x_box_1                 보스 3의 몸통 상자
    stx zL1
    ldx #>(d_objA3x_box_1)
    stx zH1
    bra z_L_AF39_x                  ; 3:AF20 jr L_AF39

; z_objA_init_35_x = 원본 3:AF22 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_35_x:
    ldx #<(d_objA3x_box_2)          ; 3:AF22 ld hl,objA3x_box_2                 보스 2의 몸통 상자
    stx zL1
    ldx #>(d_objA3x_box_2)
    stx zH1
    bra z_L_AF39_x                  ; 3:AF25 jr L_AF39

; z_objA_init_36_x = 원본 3:AF27 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_36_x:
    ldx #<(d_objA3x_box_3)          ; 3:AF27 ld hl,objA3x_box_3                 보스 4의 몸통 상자
    stx zL1
    ldx #>(d_objA3x_box_3)
    stx zH1
    bra z_L_AF39_x                  ; 3:AF2A jr L_AF39

; z_objA_init_37_x = 원본 3:AF2C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_37_x:
    ldx #<(d_objA3x_box_4)          ; 3:AF2C ld hl,objA3x_box_4                 보스 5의 몸통 상자
    stx zL1
    ldx #>(d_objA3x_box_4)
    stx zH1
    bra z_L_AF39_x                  ; 3:AF2F jr L_AF39

; z_objA_init_38_x = 원본 3:AF31 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_38_x:
    ldx #<(d_objA3x_box_5)          ; 3:AF31 ld hl,objA3x_box_5                 보스 6의 몸통 상자
    stx zL1
    ldx #>(d_objA3x_box_5)
    stx zH1
    bra z_L_AF39_x                  ; 3:AF34 jr L_AF39

; z_objA_init_39_x = 원본 3:AF36 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_objA_init_39_x:
    ldx #<(d_objA3x_box_0)          ; 3:AF36 ld hl,objA3x_box_0                 보스 1의 몸통 상자
    stx zL1
    ldx #>(d_objA3x_box_0)
    stx zH1

; z_L_AF39_x = 원본 3:AF39 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_AF39_x:
    ldy #$06                        ; 3:AF39 ld (ix+006h),000h                  스스로는 움직이지 않음
    cla
    sta (zIX),y
    ldy #$10                        ; 3:AF3D ld (ix+010h),037h                  +10h: 그림 37h
    lda #$37
    sta (zIX),y
    jmp z_obj_set_hitbox_kind3_x    ; 3:AF41 jp obj_set_hitbox_kind3            처음에는 판정 없음. 등장이 끝나면 플레이어와만 판정

; z_add_score_x = 원본 0:4815 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_add_score_x:
    ldx zH1                         ; 0:4815 push hl                            더할 값은 뒤에서 다시 쓴다
    phx
    ldx zL1
    phx
    ldx g_extend_counter            ; 0:4816 ld de,(g_extend_counter)
    stx zE1
    ldx g_extend_counter+1
    stx zD1
    clc                             ; 0:481A add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    ldx zL1                         ; 0:481B ld (g_extend_counter),hl           추가 잔기용 누적
    stx g_extend_counter
    ldx zH1
    stx g_extend_counter+1
    ldx #<$03E8                     ; 0:481E ld de,003e8h                       1000 (표시로는 100,000점)
    stx zE1
    ldx #>$03E8
    stx zD1
                                    ; 0:4821 or a
    sec                             ; 0:4822 sbc hl,de                          누적 - 1000
    sax
    lda zL1
    sbc zE1
    sta zL1
    lda zH1
    sbc zD1
    sta zH1
    sax
    bcc z_L_483B_x                  ; 0:4824 jr c,L_483B                        1000 미만이면 잔기 처리 생략
    ldx zL1                         ; 0:4826 ld (g_extend_counter),hl           1000을 뺀 나머지를 저장
    stx g_extend_counter
    ldx zH1
    stx g_extend_counter+1
    lda g_rest_bcd                  ; 0:4829 ld a,(g_rest_bcd)
    sed                             ; 0:482C add a,001h                         BCD 1 증가
    clc
    adc #$01
    cld
                                    ; 0:482E daa                                십진 보정. Z = 99에서 넘침
    bne z_L_4833_x                  ; 0:482F jr nz,L_4833
    lda #$99                        ; 0:4831 ld a,099h                          99에서 넘치면 99로 고정

; z_L_4833_x = 원본 0:4833 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_4833_x:
    sta g_rest_bcd                  ; 0:4833 ld (g_rest_bcd),a
    lda #$36                        ; 0:4836 ld a,036h                          36h = 잔기 증가 효과음 (99여도 난다)
    jsr sound_request_filtered      ; 0:4838 call sound_request_filtered

; z_L_483B_x = 원본 0:483B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_483B_x:
    plx                             ; 0:483B pop hl                             HL = 더할 값
    stx zL1
    plx
    stx zH1
                                    ; 0:483C or a                               carry를 지운다 (adc를 쓰기 위해)
    ldx g_score                     ; 0:483D ld de,(g_score)
    stx zE1
    ldx g_score+1
    stx zD1
    clc                             ; 0:4841 adc hl,de                          점수 하위 16비트에 더한다
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    ldx zL1                         ; 0:4843 ld (g_score),hl
    stx g_score
    ldx zH1
    stx g_score+1
    bcs r0_4846_2                   ; 0:4846 ret nc                             넘치지 않으면 끝
    rts
r0_4846_2:
    lda g_score_hi                  ; 0:4847 ld a,(g_score_hi)
    inc a                           ; 0:484A inc a                              상위 바이트로 자리올림
    sta g_score_hi                  ; 0:484B ld (g_score_hi),a
    rts                             ; 0:484E ret

; ---- ring_fill_tile_rect   원본 1:631A  (원본 파일 231Ah)
; 지도 링 버퍼의 직사각형을 한 가지 타일로 채운다. VRAM은 바꾸지 않는다.
; 입력: A = 타일 번호, D/E = 화면 X/Y, B = 가로 타일 수, C = 세로 타일 수. 파괴: A, BC, DE, HL, AF'
; 세로는 링 끝에서 처음으로 돌지만 가로는 돌지 않는다. 오른쪽 끝을 넘으면 다음 행에 쓴다.
; 호출: obj_b_part_fill_ring, 뱅크 2 objB_door_clear_terrain(열린 문의 지형 제거)
z_ring_fill_tile_rect:
    sta zA2                         ; 1:631A ex af,af'                          타일 번호 보관
    jsr z_screen_to_ring_addr       ; 1:631B call screen_to_ring_addr           HL = 왼쪽 위 칸의 링 버퍼 주소
    lda zB0                         ; 1:631E ld a,b                             가로 수는 AF'에, 타일 번호는 A에 둔다
    ldx zA2                         ; 1:631F ex af,af'
    sta zA2
    txa
z_L_6320:
    ldx zA2                         ; 1:6320 ex af,af'                          행마다 가로 수를 꺼내
    sta zA2
    txa
    sta zB0                         ; 1:6321 ld b,a                             B에 다시 넣는다
    ldx zA2                         ; 1:6322 ex af,af'                          A = 타일 번호
    sta zA2
    txa
    ldx zH0                         ; 1:6323 push hl                            행의 첫 칸 보관
    phx
    ldx zL0
    phx
z_L_6324:
    sta (zHL0)                      ; 1:6324 ld (hl),a                          한 칸 채우기
    inc zL0                         ; 1:6325 inc hl
    bne m1_6325_2
    inc zH0
m1_6325_2:
    dec zB0                         ; 1:6326 djnz L_6324                        가로 수만큼 반복
    bne z_L_6324
    plx                             ; 1:6328 pop hl
    stx zL0
    plx
    stx zH0
    ldx #<$0020                     ; 1:6329 ld de,00020h                       링 버퍼 한 행 = 32칸
    stx zE0
    stz zD0
    clc                             ; 1:632C add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    rmb2 zH0                        ; 1:632D res 2,h                            E400h를 넘으면 E000h 쪽으로 되돌린다
    dec zC0                         ; 1:632F dec c                              남은 행 수
    bne z_L_6320                    ; 1:6330 jr nz,L_6320
    rmb0 zXP                        ; 1:6332 ret
    rts

; z_obj_free_x = 원본 1:6A83 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_free_x:
    ldx zIX+1                       ; 1:6A83 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6A85 pop hl
    stx zL1
    plx
    stx zH1
    cla                             ; 1:6A86 ld (hl),000h                       타입 0 = 빈 칸
    sta (zHL1)
    smb5 zL1                        ; 1:6A88 set 5,l                            칸 시작이 00h/80h이므로 L의 bit5를 켜면 +20h(스프라이트 수)
    lda (zHL1)                      ; 1:6A8A ld a,(hl)
                                    ; 1:6A8B and a
    bne r1_6A8C_2                   ; 1:6A8C ret z                              스프라이트가 없는 타입
    rts
r1_6A8C_2:
    sta zB1                         ; 1:6A8D ld b,a                             반납할 항목 수
    inc zL1                         ; 1:6A8E inc l                              +21h: 첫 항목의 속성표 위치

; z_L_6A8F_x = 원본 1:6A8F (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_6A8F_x:
    lda (zHL1)                      ; 1:6A8F ld a,(hl)
    ldx #<g_sprite_attrs_enemyA     ; 1:6A90 ld de,g_sprite_attrs_enemyA        객체 A 몫의 속성 버퍼
    stx zE1
    ldx #>g_sprite_attrs_enemyA
    stx zD1
    clc                             ; 1:6A93 add a,e
    adc zE1
    sta zE1                         ; 1:6A94 ld e,a
    lda #$E0                        ; 1:6A95 ld a,0e0h                          Y = E0h: 비어 있는 항목 표시 (화면 밖)
    sta (zDE1)                      ; 1:6A97 ld (de),a                          스프라이트 항목 반납
    lda zL1                         ; 1:6A98 ld a,l
    clc                             ; 1:6A99 add a,005h                         다음 스프라이트 항목 (5바이트 간격)
    adc #$05
    sta zL1                         ; 1:6A9B ld l,a
    dec zB1                         ; 1:6A9C djnz L_6A8F                        모든 항목을 반납할 때까지
    bne z_L_6A8F_x
    rts                             ; 1:6A9E ret

; z_obj_set_hitbox_kind3_x = 원본 1:707E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_obj_set_hitbox_kind3_x:
    lda #$03                        ; 1:707E ld a,003h                          판정 종류 3 = 판정 없음
    bra z_L_7083_x                  ; 1:7080 jr L_7083

; z_L_7083_x = 원본 1:7083 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_7083_x:
    sta zA2                         ; 1:7083 ex af,af'                          판정 종류를 AF'에 보관
    ldx zIX+1                       ; 1:7084 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:7086 pop de
    stx zE1
    plx
    stx zD1
    lda #$70                        ; 1:7087 ld a,070h                          +70h: 상자 자리
    clc                             ; 1:7089 add a,e
    adc zE1
    sta zE1                         ; 1:708A ld e,a
    ldx #<$0004                     ; 1:708B ld bc,00004h                       상자 4바이트
    stx zC1
    stz zB1
    sax                             ; 1:708E ldir
    jsr n_ldir1
    sax
    ldx zA2                         ; 1:7090 ex af,af'                          보관한 판정 종류
    sta zA2
    txa
    sta (zDE1)                      ; 1:7091 ld (de),a                          +74h: 판정 종류
    rts                             ; 1:7092 ret

; z_add_hl_a_x = 원본 0:40A4 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_add_hl_a_x:
    clc                             ; 0:40A4 add a,l
    adc zL1
    sta zL1                         ; 0:40A5 ld l,a                             하위 바이트 합
    bcs r0_40A6_2                   ; 0:40A6 ret nc                             하위 바이트에서 자리올림이 없으면 끝
    rts
r0_40A6_2:
    inc zH1                         ; 0:40A7 inc h                              자리올림을 H에
    rts                             ; 0:40A8 ret

; ---- add_de_a   원본 0:40A9  (원본 파일 00A9h)
; DE에 A(0~255)를 더한다. add_hl_a의 DE판.
; 입력: DE, A. 출력: DE. 파괴: A, F. 뱅크 1, 9에서도 부른다.
z_add_de_a:
    clc                             ; 0:40A9 add a,e
    adc zE0
    sta zE0                         ; 0:40AA ld e,a
    bcs r0_40AB                     ; 0:40AB ret nc                             자리올림이 없으면 끝
    clc
    rts
r0_40AB:
    inc zD0                         ; 0:40AC inc d                              자리올림을 D에
    sec                             ; 0:40AD ret
    rts

; ---- set_state_from_b   원본 0:43ED  (원본 파일 03EDh)
; 상태를 B로 바꾼다. 입력: B = 새 상태. 단계와 타이머는 set_state가 정한다. 뱅크 2, 6, 9에서도 부른다.
z_set_state_from_b:
    lda zB0                         ; 0:43ED ld a,b
    jmp z_set_state                 ; 0:43EE jp set_state

; ---- read_word_table_de   원본 0:486C  (원본 파일 086Ch)
; DE가 가리키는 워드 표에서 A번째 항목을 읽는다.
; 입력: DE = 표, A = 색인(0~255). 출력: DE = 항목. 파괴: HL, F. 뱅크 1, 2, 3, 6에서 부른다.
z_read_word_table_de:
    sta zL0                         ; 0:486C ld l,a
    stz zH0                         ; 0:486D ld h,000h                          HL = 색인
    asl zL0                         ; 0:486F add hl,hl                          16비트로 2배 하므로 색인 80h 이상도 안전
    rol zH0
    clc                             ; 0:4870 add hl,de                          표의 항목 주소
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    sax                             ; 0:4871 ld e,(hl)                          하위 바이트부터 읽는다
    lda (zHL0)
    sta zE0
    sax
    inc zL0                         ; 0:4872 inc hl
    bne m0_4872
    inc zH0
m0_4872:
    sax                             ; 0:4873 ld d,(hl)
    lda (zHL0)
    sta zD0
    sax
    rts                             ; 0:4874 ret

; z_read_word_table_de_x = 원본 0:486C (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_read_word_table_de_x:
    sta zL1                         ; 0:486C ld l,a
    stz zH1                         ; 0:486D ld h,000h                          HL = 색인
    asl zL1                         ; 0:486F add hl,hl                          16비트로 2배 하므로 색인 80h 이상도 안전
    rol zH1
    clc                             ; 0:4870 add hl,de                          표의 항목 주소
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    lda (zHL1)                      ; 0:4871 ld e,(hl)                          하위 바이트부터 읽는다
    sta zE1
    inc zL1                         ; 0:4872 inc hl
    bne m0_4872_2
    inc zH1
m0_4872_2:
    lda (zHL1)                      ; 0:4873 ld d,(hl)
    sta zD1
    rts                             ; 0:4874 ret

; ---- read_word_table_hl   원본 0:4875  (원본 파일 0875h)
; HL이 가리키는 워드 표에서 A번째 항목을 읽는다. 아래로 이어진다.
; 입력: HL = 표, A = 색인. 출력: HL = 항목. 8비트로 2배 하므로 색인은 7Fh까지만 맞다.
z_read_word_table_hl:
    asl a                           ; 0:4875 add a,a                            항목 하나가 2바이트

; ---- read_word_at_hl_plus_a   원본 0:4876  (원본 파일 0876h)
; HL + A에 있는 워드를 읽는다. 입력: HL, A = 바이트 거리. 출력: HL = 워드, A = 하위 바이트.
    jsr z_add_hl_a                  ; 0:4876 call add_hl_a
    lda (zHL0)                      ; 0:4879 ld a,(hl)                          하위 바이트
    inc zL0                         ; 0:487A inc hl
    bne m0_487A
    inc zH0
m0_487A:
    sax                             ; 0:487B ld h,(hl)                          상위 바이트
    lda (zHL0)
    sta zH0
    sax
    sta zL0                         ; 0:487C ld l,a
    rts                             ; 0:487D ret

; ---- screen_to_ring_addr   원본 0:48BF  (원본 파일 08BFh)
; 화면 좌표의 타일이 든 지도 링 버퍼 주소를 구한다. 세로 스크롤을 더하고 아래로 이어진다.
; 입력: D = x, E = 화면 y. 출력: HL = 링 주소. 파괴: A, F, DE. 뱅크 1, 2에서도 부른다.
z_screen_to_ring_addr:
    lda g_vscroll_px                ; 0:48BF ld a,(g_vscroll_px)                현재 세로 스크롤
    clc                             ; 0:48C2 add a,e                            화면 y → 스크롤된 그림의 y (256에서 순환)
    adc zE0

; ---- ring_addr_from_xy   원본 0:48C3  (원본 파일 08C3h)
; 픽셀 좌표를 링 버퍼 주소로 바꾼다: HL = g_map_ring + (A/8)*32 + D/8.
; 입력: A = y, D = x. 출력: HL. 파괴: A, F, DE.
    lsr a                           ; 0:48C3 rrca                               y / 8 = 타일 행 0~31
    lsr a                           ; 0:48C4 rrca
    lsr a                           ; 0:48C5 rrca
    and #$1F                        ; 0:48C6 and 01fh                           회전으로 들어온 비트를 지운다
    sta zH0                         ; 0:48C8 ld h,a                             H = 행, A = x로 두고 H:A를 3비트 오른쪽으로 민다
    lda zD0                         ; 0:48C9 ld a,d
    lsr zH0                         ; 0:48CA srl h
    ror a                           ; 0:48CC rra                                H에서 나온 비트가 A의 위로 들어간다
    lsr zH0                         ; 0:48CD srl h
    ror a                           ; 0:48CF rra
    lsr zH0                         ; 0:48D0 srl h
    ror a                           ; 0:48D2 rra
    sta zL0                         ; 0:48D3 ld l,a                             L = (행 x 32 + x / 8)의 하위 바이트
    ldx #<g_map_ring                ; 0:48D4 ld de,g_map_ring                   링 버퍼의 시작 E000h
    stx zE0
    ldx #>g_map_ring
    stx zD0
    clc                             ; 0:48D7 add hl,de
    sax
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    sax
    rts                             ; 0:48D8 ret

; z_screen_to_ring_addr_x = 원본 0:48BF (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_screen_to_ring_addr_x:
    lda g_vscroll_px                ; 0:48BF ld a,(g_vscroll_px)                현재 세로 스크롤
    clc                             ; 0:48C2 add a,e                            화면 y → 스크롤된 그림의 y (256에서 순환)
    adc zE1
    lsr a                           ; 0:48C3 rrca                               y / 8 = 타일 행 0~31
    lsr a                           ; 0:48C4 rrca
    lsr a                           ; 0:48C5 rrca
    and #$1F                        ; 0:48C6 and 01fh                           회전으로 들어온 비트를 지운다
    sta zH1                         ; 0:48C8 ld h,a                             H = 행, A = x로 두고 H:A를 3비트 오른쪽으로 민다
    lda zD1                         ; 0:48C9 ld a,d
    lsr zH1                         ; 0:48CA srl h
    ror a                           ; 0:48CC rra                                H에서 나온 비트가 A의 위로 들어간다
    lsr zH1                         ; 0:48CD srl h
    ror a                           ; 0:48CF rra
    lsr zH1                         ; 0:48D0 srl h
    ror a                           ; 0:48D2 rra
    sta zL1                         ; 0:48D3 ld l,a                             L = (행 x 32 + x / 8)의 하위 바이트
    ldx #<g_map_ring                ; 0:48D4 ld de,g_map_ring                   링 버퍼의 시작 E000h
    stx zE1
    ldx #>g_map_ring
    stx zD1
    clc                             ; 0:48D7 add hl,de
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    rts                             ; 0:48D8 ret

; ---- terrain_shot_block_at   원본 0:4906  (원본 파일 0906h)
; 화면 좌표의 지형이 탄을 막는지 검사한다.
; 입력: D = x, E = 화면 y. 출력: carry = 속성 bit2(탄을 막음), A = 타일 번호, D = 속성. 파괴: E, HL.
; 뱅크 1, 2에서 부른다.
z_terrain_shot_block_at:
    jsr z_screen_to_ring_addr       ; 0:4906 call screen_to_ring_addr           HL = 그 자리의 링 버퍼 주소
    lda (zHL0)                      ; 0:4909 ld e,(hl)                          타일 번호
    sta zE0
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 0:490A~490B: ld d,0c9h
    ldx #>tbl_tile_attr             ; 0:490A ld d,hi(0C900h)
    stx zD0
    lda (zDE0)                      ; 0:490C ld a,(de)                          지형 속성
                                    ; 0:490D ld d,a                             속성 전체도 D로 돌려준다
    lsr a                           ; 0:490E rrca                               세 번 돌려 bit2를 carry로
    bcc m0_490E
    ora #$80
m0_490E:
    lsr a                           ; 0:490F rrca
    bcc m0_490F
    ora #$80
m0_490F:
    lsr a                           ; 0:4910 rrca
                                    ; 0:4911 ld a,e                             A = 타일 번호
    rts                             ; 0:4912 ret

; z_terrain_shot_block_at_x = 원본 0:4906 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_terrain_shot_block_at_x:
    jsr z_screen_to_ring_addr_x     ; 0:4906 call screen_to_ring_addr           HL = 그 자리의 링 버퍼 주소
    lda (zHL1)                      ; 0:4909 ld e,(hl)                          타일 번호
    sta zE1
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 0:490A~490B: ld d,0c9h
    ldx #>tbl_tile_attr             ; 0:490A ld d,hi(0C900h)
    stx zD1
    lda (zDE1)                      ; 0:490C ld a,(de)                          지형 속성
                                    ; 0:490D ld d,a                             속성 전체도 D로 돌려준다
    lsr a                           ; 0:490E rrca                               세 번 돌려 bit2를 carry로
    bcc m0_490E_2
    ora #$80
m0_490E_2:
    lsr a                           ; 0:490F rrca
    bcc m0_490F_2
    ora #$80
m0_490F_2:
    lsr a                           ; 0:4910 rrca
                                    ; 0:4911 ld a,e                             A = 타일 번호
    rts                             ; 0:4912 ret

; ---- terrain_attr_at   원본 0:4913  (원본 파일 0913h)
; 화면 좌표에 있는 배경 타일의 지형 속성을 읽는다.
; 입력: D = 화면 X, E = 화면 Y. 출력: A = 속성, DE = tbl_tile_attr 안의 주소. 파괴: HL, F
; 속성 값의 예: 00h 땅, 05h 벽, 20h 얕은 곳, 28h 깊은 곳.
; 호출: 뱅크 2(플레이어 이동 등), 뱅크 3
z_terrain_attr_at:
    jsr z_screen_to_ring_addr       ; 0:4913 call screen_to_ring_addr           HL = 그 좌표의 타일이 든 g_map_ring 주소 (세로 스크롤 반영)
    lda (zHL0)                      ; 0:4916 ld e,(hl)                          E = 타일 번호 = 속성표의 색인
    sta zE0
; [이식] 지형 속성표 tbl_tile_attr의 상위 바이트를 새 자리로 바꿨다.
;        원본 0:4917~4918: ld d,0c9h
    ldx #>tbl_tile_attr             ; 0:4917 ld d,hi(0C900h)
    stx zD0
    lda (zDE0)                      ; 0:4919 ld a,(de)                          A = 그 타일의 지형 속성
    rts                             ; 0:491A ret

; ---- cp_hl_de   원본 0:4921  (원본 파일 0921h)
; HL과 DE를 부호 없는 16비트로 비교한다. carry = HL < DE, zero = 같음.
; 파괴: A. 호출: 뱅크 2 player_st3_drawn_in
z_cp_hl_de:
    lda zH0                         ; 0:4921 ld a,h
    cmp zD0                         ; 0:4922 cp d                               상위 바이트부터 비교
    beq r0_4923                     ; 0:4923 ret nz                             상위가 다르면 그 결과로 끝
    bcs n0_4923a
    sec
    bra n0_4923b
n0_4923a: clc
n0_4923b:
    rts
r0_4923:
    lda zL0                         ; 0:4924 ld a,l
    cmp zE0                         ; 0:4925 cp e                               상위가 같으면 하위 바이트로 결정
    bcs n0_4926a                    ; 0:4926 ret
    sec
    bra n0_4926b
n0_4926a: clc
n0_4926b:
    rts

; ---- collision_all   원본 0:5CE1  (원본 파일 1CE1h)
; 플레이어와 탄의 판정 상자를 목록에 넣고 모든 대상과 충돌을 검사한다.
; 판정 상자 목록은 g_probes. 호출: play_update의 두 순서.
z_collision_all:
    jsr z_probe_add_player          ; 0:5CE1 call probe_add_player              목록을 지우고 플레이어의 상자를 넣는다
    jsr z_probe_add_shots           ; 0:5CE4 call probe_add_shots               플레이어 탄의 상자를 넣는다
    jsr z_collide_enemyB_x          ; 0:5CE7 call collide_enemyB                객체 B와 판정
    jsr z_collide_enemyA_x          ; 0:5CEA call collide_enemyA                객체 A와 판정
    bbs0 zXP,z_i0_5CED_x
    jsr z_collide_enemy_shots       ; 0:5CED call collide_enemy_shots           적 탄과 판정
    bbs0 zXP,z_i0_5CF0_x

; z_i0_5CF0 = 원본 0:5CF0
z_i0_5CF0:
    jsr z_collide_items             ; 0:5CF0 call collide_items                 아이템과 판정
    bbs0 zXP,z_i0_5CF3_x

; z_i0_5CF3 = 원본 0:5CF3
z_i0_5CF3:
    jsr z_player_shots_mark_hit     ; 0:5CF3 call player_shots_mark_hit         맞은 탄에 표시한다
    smb0 zXP                        ; 0:5CF6 ret
    rts

; z_i0_5CED_x = 원본 0:5CED (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i0_5CED_x:
    jsr z_collide_enemy_shots_x     ; 0:5CED call collide_enemy_shots           적 탄과 판정
    bbs0 zXP,z_i0_5CF0_x
    bra z_i0_5CF0

; z_i0_5CF0_x = 원본 0:5CF0 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i0_5CF0_x:
    jsr z_collide_items_x           ; 0:5CF0 call collide_items                 아이템과 판정
    bbs0 zXP,z_i0_5CF3_x
    bra z_i0_5CF3

; z_i0_5CF3_x = 원본 0:5CF3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i0_5CF3_x:
    jsr z_player_shots_mark_hit_x   ; 0:5CF3 call player_shots_mark_hit         맞은 탄에 표시한다
    rmb0 zXP                        ; 0:5CF6 ret
    rts

; ---- player_in_rect_of_obj   원본 1:610C  (원본 파일 210Ch)
; 플레이어가 객체에 딸린 사각형 안에 있는지 검사한다.
; 입력: IX = 객체, D/E = 사각형 왼쪽 위의 X/Y 오프셋(부호 있음). +16h = 폭, +15h = 높이
; 출력: carry = 1이면 안. 파괴: A, F
; 호출: 뱅크 2 objB_boss_door_st3_enter(보스 구역 입구), objB_upd_05(출구)
z_player_in_rect_of_obj:
    lda g_player_draw_x             ; 1:610C ld a,(g_player_draw_x)             플레이어의 화면 X
    ldy #$05                        ; 1:610F sub (ix+005h)                      +05h = 객체 X
    sec
    sbc (zIX),y
    sec                             ; 1:6112 sub d                              사각형 왼쪽 끝에서의 거리
    sbc zD0
    ldy #$16                        ; 1:6113 cp (ix+016h)                       +16h = 폭. 왼쪽 밖이면 큰 수가 되어 걸러진다
    cmp (zIX),y
    bcc r1_6116                     ; 1:6116 ret nc                             좌우로 벗어나면 carry = 0
    clc
    rts
r1_6116:
    lda g_player_draw_y             ; 1:6117 ld a,(g_player_draw_y)             플레이어의 화면 Y(점프 높이 반영)
    ldy #$03                        ; 1:611A sub (ix+003h)                      +03h = 객체 Y
    sec
    sbc (zIX),y
    sec                             ; 1:611D sub e                              사각형 위쪽 끝에서의 거리
    sbc zE0
    ldy #$15                        ; 1:611E cp (ix+015h)                       +15h = 높이. 안쪽이면 carry = 1
    cmp (zIX),y
    bcs n1_6121a                    ; 1:6121 ret
    sec
    bra n1_6121b
n1_6121a: clc
n1_6121b:
    rts

; ---- obj_b_init_slot   원본 1:6134  (원본 파일 2134h)
; 객체 B 한 칸(80h바이트)을 초기화한다. 종류를 쓰고 나머지는 0, Y는 F8h(화면 바로 위)로 둔다.
; 입력: IX = 칸 주소, g_spawn_kind. 파괴: A, B, HL, F
; 칸이 80h바이트 경계에 있어 L만 올린다. 호출: 뱅크 2·3·6의 objB_init_xx, 뱅크 1 L_73BD
z_obj_b_init_slot:
    ldx zIX+1                       ; 1:6134 push ix                            HL = 칸의 첫 바이트
    phx
    ldx zIX
    phx
    plx                             ; 1:6136 pop hl
    stx zL0
    plx
    stx zH0
    lda g_spawn_kind                ; 1:6137 ld a,(g_spawn_kind)                만들 종류
    sta (zHL0)                      ; 1:613A ld (hl),a                          +00h = 종류
    cla                             ; 1:613B xor a
    inc zL0                         ; 1:613C inc l
    sta (zHL0)                      ; 1:613D ld (hl),a                          +01h 상태 = 0
    inc zL0                         ; 1:613E inc l
    sta (zHL0)                      ; 1:613F ld (hl),a                          +02h도 0
    inc zL0                         ; 1:6140 inc l
    sax                             ; 1:6141 ld (hl),0f8h                       +03h Y = F8h: 화면 위 8픽셀에서 시작
    lda #$F8
    sta (zHL0)
    sax
    ldx #$1F                        ; 1:6143 ld b,01fh                          31회 x 4바이트 = +04h~+7Fh
    stx zB0
z_L_6145:
    inc zL0                         ; 1:6145 inc l
    sta (zHL0)                      ; 1:6146 ld (hl),a                          A = 0으로 지운다
    inc zL0                         ; 1:6147 inc l
    sta (zHL0)                      ; 1:6148 ld (hl),a
    inc zL0                         ; 1:6149 inc l
    sta (zHL0)                      ; 1:614A ld (hl),a
    inc zL0                         ; 1:614B inc l
    sta (zHL0)                      ; 1:614C ld (hl),a
    dec zB0                         ; 1:614D djnz L_6145                        칸 끝까지 반복
    bne z_L_6145
    rts                             ; 1:614F ret

; ---- obj_b_load_part   원본 1:6160  (원본 파일 2160h)
; 객체 B의 첫 그림 조각(파트 0, +20h~+27h)을 원본 기록에서 채운다.
; 파트 8바이트: 종류(bit7 = 그리기 요청), dY, dX, 높이, 폭, 원본 그림 Y, 원본 그림 X, 보조값
; 입력: IX = 객체, DE = 원본 7바이트. 출력: HL = 객체+28h(다음 파트), DE = 원본+8. 파괴: A, BC, F
; 호출: 뱅크 2·3·6의 objB_init_xx. 이어서 obj_b_load_next_part와 obj_b_list_terminate를 쓴다.
z_obj_b_load_part:
    ldx zIX+1                       ; 1:6160 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6162 pop hl
    stx zL0
    plx
    stx zH0
    smb5 zL0                        ; 1:6163 set 5,l                            L의 bit5를 켜서 +20h로
    ldx zL0                         ; 1:6165 ex de,hl                           HL = 원본, DE = 파트 0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:6166 ldi                                +20h 종류(bit7 = 그리기 요청)
    sta (zDE0)
    inc zL0
    bne m1_6166l
    inc zH0
m1_6166l:
    inc zE0
    bne m1_6166e
    inc zD0
m1_6166e:
    ldx zC0
    bne m1_6166c
    dec zB0
m1_6166c:
    dec zC0
    lda (zHL0)                      ; 1:6168 ldi                                +21h 객체 기준 Y 오프셋
    sta (zDE0)
    inc zL0
    bne m1_6168l
    inc zH0
m1_6168l:
    inc zE0
    bne m1_6168e
    inc zD0
m1_6168e:
    ldx zC0
    bne m1_6168c
    dec zB0
m1_6168c:
    dec zC0
    lda (zHL0)                      ; 1:616A ldi                                +22h 객체 기준 X 오프셋
    sta (zDE0)
    inc zL0
    bne m1_616Al
    inc zH0
m1_616Al:
    inc zE0
    bne m1_616Ae
    inc zD0
m1_616Ae:
    ldx zC0
    bne m1_616Ac
    dec zB0
m1_616Ac:
    dec zC0
    lda (zHL0)                      ; 1:616C ldi                                +23h 높이
    sta (zDE0)
    inc zL0
    bne m1_616Cl
    inc zH0
m1_616Cl:
    inc zE0
    bne m1_616Ce
    inc zD0
m1_616Ce:
    ldx zC0
    bne m1_616Cc
    dec zB0
m1_616Cc:
    dec zC0
    lda (zHL0)                      ; 1:616E ldi                                +24h 폭
    sta (zDE0)
    inc zL0
    bne m1_616El
    inc zH0
m1_616El:
    inc zE0
    bne m1_616Ee
    inc zD0
m1_616Ee:
    ldx zC0
    bne m1_616Ec
    dec zB0
m1_616Ec:
    dec zC0
    lda (zHL0)                      ; 1:6170 ldi                                +25h 원본 그림의 Y
    sta (zDE0)
    inc zL0
    bne m1_6170l
    inc zH0
m1_6170l:
    inc zE0
    bne m1_6170e
    inc zD0
m1_6170e:
    ldx zC0
    bne m1_6170c
    dec zB0
m1_6170c:
    dec zC0
    lda (zHL0)                      ; 1:6172 ldi                                +26h 원본 그림의 X
    sta (zDE0)
    inc zL0
    bne m1_6172l
    inc zH0
m1_6172l:
    inc zE0
    bne m1_6172e
    inc zD0
m1_6172e:
    ldx zC0
    bne m1_6172c
    dec zB0
m1_6172c:
    dec zC0
    cla                             ; 1:6174 xor a
    sta (zDE0)                      ; 1:6175 ld (de),a                          +27h 보조값 = 0
    inc zL0                         ; 1:6176 inc hl                             원본도 8바이트로 맞춰 건너뛴다
    bne m1_6176
    inc zH0
m1_6176:
    inc zE0                         ; 1:6177 inc e
    ldx zE0                         ; 1:6178 ex de,hl                           HL = 다음 파트 자리로 되돌려 준다
    stx zL0
    ldx zD0
    stx zH0
    rts                             ; 1:6179 ret

; ---- obj_b_load_hitbox   원본 1:6184  (원본 파일 2184h)
; 객체 B의 첫 충돌 상자(+50h~+57h)를 원본 기록에서 채운다.
; 상자 8바이트: 플래그, dY, dX, 높이, 폭, 맞은 결과, 판정 대상(bit0 플레이어만, bit1 탄만, 0 둘 다), 0
; 플래그 bit7 = 이 상자 하나만 검사, bit6 = 상자 5개를 모두 검사. 읽는 곳은 objB_vs_probes이다.
; 입력: IX = 객체, DE = 원본 6바이트. 출력: HL = 객체+59h, DE = 원본+9. 파괴: A, BC, F
; 둘째 상자의 플래그(+58h)까지 0으로 만들어 목록을 끝낸다. 호출: 뱅크 2·3의 objB_init_xx
z_obj_b_load_hitbox:
    ldx zIX+1                       ; 1:6184 push ix
    phx
    ldx zIX
    phx
    plx                             ; 1:6186 pop hl
    stx zL0
    plx
    stx zH0
    smb6 zL0                        ; 1:6187 set 6,l                            bit6과 bit4를 켜서 +50h로
    smb4 zL0                        ; 1:6189 set 4,l
    ldx zL0                         ; 1:618B ex de,hl                           HL = 원본, DE = 상자 0
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:618C ldi                                +50h 플래그
    sta (zDE0)
    inc zL0
    bne m1_618Cl
    inc zH0
m1_618Cl:
    inc zE0
    bne m1_618Ce
    inc zD0
m1_618Ce:
    ldx zC0
    bne m1_618Cc
    dec zB0
m1_618Cc:
    dec zC0
    lda (zHL0)                      ; 1:618E ldi                                +51h Y 오프셋
    sta (zDE0)
    inc zL0
    bne m1_618El
    inc zH0
m1_618El:
    inc zE0
    bne m1_618Ee
    inc zD0
m1_618Ee:
    ldx zC0
    bne m1_618Ec
    dec zB0
m1_618Ec:
    dec zC0
    lda (zHL0)                      ; 1:6190 ldi                                +52h X 오프셋
    sta (zDE0)
    inc zL0
    bne m1_6190l
    inc zH0
m1_6190l:
    inc zE0
    bne m1_6190e
    inc zD0
m1_6190e:
    ldx zC0
    bne m1_6190c
    dec zB0
m1_6190c:
    dec zC0
    lda (zHL0)                      ; 1:6192 ldi                                +53h 높이
    sta (zDE0)
    inc zL0
    bne m1_6192l
    inc zH0
m1_6192l:
    inc zE0
    bne m1_6192e
    inc zD0
m1_6192e:
    ldx zC0
    bne m1_6192c
    dec zB0
m1_6192c:
    dec zC0
    lda (zHL0)                      ; 1:6194 ldi                                +54h 폭
    sta (zDE0)
    inc zL0
    bne m1_6194l
    inc zH0
m1_6194l:
    inc zE0
    bne m1_6194e
    inc zD0
m1_6194e:
    ldx zC0
    bne m1_6194c
    dec zB0
m1_6194c:
    dec zC0
    inc zE0                         ; 1:6196 inc de                             +55h(맞은 결과)는 건너뛴다
    bne m1_6196
    inc zD0
m1_6196:
    lda (zHL0)                      ; 1:6197 ldi                                +56h 판정 대상
    sta (zDE0)
    inc zL0
    bne m1_6197l
    inc zH0
m1_6197l:
    inc zE0
    bne m1_6197e
    inc zD0
m1_6197e:
    ldx zC0
    bne m1_6197c
    dec zB0
m1_6197c:
    dec zC0
    cla                             ; 1:6199 xor a
    sta (zDE0)                      ; 1:619A ld (de),a                          +57h도 0
    inc zE0                         ; 1:619B inc e
    sta (zDE0)                      ; 1:619C ld (de),a                          +58h = 0: 다음 상자 없음
    inc zE0                         ; 1:619D inc e
    inc zL0                         ; 1:619E inc hl                             여기부터 원본 포인터를 +9까지 넘긴다
    bne m1_619E
    inc zH0
m1_619E:
    inc zL0                         ; 1:619F inc hl
    bne m1_619F
    inc zH0
m1_619F:
    inc zL0                         ; 1:61A0 inc hl
    bne m1_61A0
    inc zH0
m1_61A0:
    ldx zE0                         ; 1:61A1 ex de,hl                           HL = 객체+59h
    stx zL0
    ldx zD0
    stx zH0
    rts                             ; 1:61A2 ret

; ---- obj_b_load_next_part   원본 1:61A3  (원본 파일 21A3h)
; 객체 B의 다음 그림 조각 하나를 8바이트 그대로 복사한다.
; 입력: HL = 대상(앞 호출이 돌려준 주소), DE = 원본. 출력: HL, DE 모두 +8. 파괴: BC, F
; 원본 기록이 7바이트인 곳에서는 +7에 바로 뒤 자료의 첫 바이트가 들어간다.
; 호출: 뱅크 2·3·6의 objB_init_xx
z_obj_b_load_next_part:
    ldx zL0                         ; 1:61A3 ex de,hl                           HL = 원본, DE = 파트
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    lda (zHL0)                      ; 1:61A4 ldi                                종류(bit7 = 그리기 요청)
    sta (zDE0)
    inc zL0
    bne m1_61A4l
    inc zH0
m1_61A4l:
    inc zE0
    bne m1_61A4e
    inc zD0
m1_61A4e:
    ldx zC0
    bne m1_61A4c
    dec zB0
m1_61A4c:
    dec zC0
    lda (zHL0)                      ; 1:61A6 ldi                                Y 오프셋
    sta (zDE0)
    inc zL0
    bne m1_61A6l
    inc zH0
m1_61A6l:
    inc zE0
    bne m1_61A6e
    inc zD0
m1_61A6e:
    ldx zC0
    bne m1_61A6c
    dec zB0
m1_61A6c:
    dec zC0
    lda (zHL0)                      ; 1:61A8 ldi                                X 오프셋
    sta (zDE0)
    inc zL0
    bne m1_61A8l
    inc zH0
m1_61A8l:
    inc zE0
    bne m1_61A8e
    inc zD0
m1_61A8e:
    ldx zC0
    bne m1_61A8c
    dec zB0
m1_61A8c:
    dec zC0
    lda (zHL0)                      ; 1:61AA ldi                                높이
    sta (zDE0)
    inc zL0
    bne m1_61AAl
    inc zH0
m1_61AAl:
    inc zE0
    bne m1_61AAe
    inc zD0
m1_61AAe:
    ldx zC0
    bne m1_61AAc
    dec zB0
m1_61AAc:
    dec zC0
    lda (zHL0)                      ; 1:61AC ldi                                폭
    sta (zDE0)
    inc zL0
    bne m1_61ACl
    inc zH0
m1_61ACl:
    inc zE0
    bne m1_61ACe
    inc zD0
m1_61ACe:
    ldx zC0
    bne m1_61ACc
    dec zB0
m1_61ACc:
    dec zC0
    lda (zHL0)                      ; 1:61AE ldi                                원본 그림의 Y
    sta (zDE0)
    inc zL0
    bne m1_61AEl
    inc zH0
m1_61AEl:
    inc zE0
    bne m1_61AEe
    inc zD0
m1_61AEe:
    ldx zC0
    bne m1_61AEc
    dec zB0
m1_61AEc:
    dec zC0
    lda (zHL0)                      ; 1:61B0 ldi                                원본 그림의 X
    sta (zDE0)
    inc zL0
    bne m1_61B0l
    inc zH0
m1_61B0l:
    inc zE0
    bne m1_61B0e
    inc zD0
m1_61B0e:
    ldx zC0
    bne m1_61B0c
    dec zB0
m1_61B0c:
    dec zC0
    lda (zHL0)                      ; 1:61B2 ldi                                보조값(배경 저장 칸 번호로 다시 쓰임)
    sta (zDE0)
    inc zL0
    bne m1_61B2l
    inc zH0
m1_61B2l:
    inc zE0
    bne m1_61B2e
    inc zD0
m1_61B2e:
    ldx zC0
    bne m1_61B2c
    dec zB0
m1_61B2c:
    dec zC0
    ldx zL0                         ; 1:61B4 ex de,hl                           HL = 다음 파트 자리
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    rts                             ; 1:61B5 ret

; ---- objB_flush_pending_parts   원본 1:623C  (원본 파일 223Ch)
; 그리기를 미룬 파트 가운데 화면 안에 다 들어온 것을 그리게 한다.
; 입력: IX = 객체, +46h = 대기 비트(bit7~4 = 파트 0~3)
; 출력: carry = 1이면 이번 틱에 대기 파트가 있었음(부른 쪽은 이때 나머지 처리를 미루기도 한다). 파괴: A, C, F
; 호출: 뱅크 2·3·6의 객체 B 갱신 루틴(objB_upd_xx)
z_objB_flush_pending_parts:
    ldy #$46                        ; 1:623C ld c,(ix+046h)                     +46h = 그리기를 기다리는 파트
    lda (zIX),y
    sta zC0
    lda zC0                         ; 1:623F ld a,c
                                    ; 1:6240 or a
    bne r1_6241                     ; 1:6241 ret z                              없으면 carry = 0으로 끝
    clc
    rts
r1_6241:
    tst #$80,zC0                    ; 1:6242 bit 7,c                            파트 0 대기
    beq r1_6244                     ; 1:6244 call nz,objB_part0_flush_if_visible
    jsr z_objB_part0_flush_if_visible
r1_6244:
    tst #$40,zC0                    ; 1:6247 bit 6,c                            파트 1 대기
    beq r1_6249                     ; 1:6249 call nz,objB_part1_flush_if_visible
    jsr z_objB_part1_flush_if_visible
r1_6249:
    tst #$20,zC0                    ; 1:624C bit 5,c                            파트 2 대기
    beq r1_624E                     ; 1:624E call nz,objB_part2_flush_if_visible
    jsr z_objB_part2_flush_if_visible
r1_624E:
    tst #$10,zC0                    ; 1:6251 bit 4,c                            파트 3 대기
    beq r1_6253                     ; 1:6253 call nz,objB_part3_flush_if_visible
    jsr z_objB_part3_flush_if_visible
r1_6253:
                                    ; 1:6256 scf                                carry = 1: 대기 파트가 있었다
    sec                             ; 1:6257 ret
    rts

; ---- objB_part0_flush_if_visible   원본 1:6258  (원본 파일 2258h)
; 파트 0이 그릴 수 있는 높이에 있으면 그리기를 요청하고 대기 비트를 지운다.
; 조건: 아래 끝 < D0h, 위 끝이 -20h 이상 C8h 미만(8비트 계산). 아니면 다음 틱에 다시 본다.
; 입력: IX = 객체. 파괴: A, F
z_objB_part0_flush_if_visible:
    ldy #$03                        ; 1:6258 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$21                        ; 1:625B add a,(ix+021h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$23                        ; 1:625E add a,(ix+023h)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:6261 cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:6263 ccf                                carry = 1로 바꾸어
    bcc r1_6264                     ; 1:6264 ret c                              아직 그리지 않는다
    rts
r1_6264:
    sec                             ; 1:6265 sub (ix+023h)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:6268 add a,020h                         위로 20h까지 벗어난 위치를 0~1Fh로 옮긴다
    adc #$20
    cmp #$E8                        ; 1:626A cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:626C ccf
    bcc r1_626D                     ; 1:626D ret c                              그리지 않는다
    rts
r1_626D:
    ldy #$20                        ; 1:626E set 7,(ix+020h)                    파트 0에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:6272 res 7,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$7F
    sta (zIX),y
    rts                             ; 1:6276 ret

; ---- objB_part1_flush_if_visible   원본 1:6277  (원본 파일 2277h)
; 파트 1(+28h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit6이다.
z_objB_part1_flush_if_visible:
    ldy #$03                        ; 1:6277 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$29                        ; 1:627A add a,(ix+029h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$2B                        ; 1:627D add a,(ix+02bh)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:6280 cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:6282 ccf
    bcc r1_6283                     ; 1:6283 ret c                              아직 그리지 않는다
    rts
r1_6283:
    sec                             ; 1:6284 sub (ix+02bh)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:6287 add a,020h                         위로 20h까지 벗어난 위치도 허용
    adc #$20
    cmp #$E8                        ; 1:6289 cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:628B ccf
    bcc r1_628C                     ; 1:628C ret c                              그리지 않는다
    rts
r1_628C:
    ldy #$28                        ; 1:628D set 7,(ix+028h)                    파트 1에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:6291 res 6,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$BF
    sta (zIX),y
    rts                             ; 1:6295 ret

; ---- objB_part2_flush_if_visible   원본 1:6296  (원본 파일 2296h)
; 파트 2(+30h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit5이다.
z_objB_part2_flush_if_visible:
    ldy #$03                        ; 1:6296 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$31                        ; 1:6299 add a,(ix+031h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$33                        ; 1:629C add a,(ix+033h)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:629F cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:62A1 ccf
    bcc r1_62A2                     ; 1:62A2 ret c                              아직 그리지 않는다
    rts
r1_62A2:
    sec                             ; 1:62A3 sub (ix+033h)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:62A6 add a,020h                         위로 20h까지 벗어난 위치도 허용
    adc #$20
    cmp #$E8                        ; 1:62A8 cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:62AA ccf
    bcc r1_62AB                     ; 1:62AB ret c                              그리지 않는다
    rts
r1_62AB:
    ldy #$30                        ; 1:62AC set 7,(ix+030h)                    파트 2에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:62B0 res 5,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$DF
    sta (zIX),y
    rts                             ; 1:62B4 ret

; ---- objB_part3_flush_if_visible   원본 1:62B5  (원본 파일 22B5h)
; 파트 3(+38h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit4이다.
z_objB_part3_flush_if_visible:
    ldy #$03                        ; 1:62B5 ld a,(ix+003h)                     객체 Y
    lda (zIX),y
    ldy #$39                        ; 1:62B8 add a,(ix+039h)                    + 파트 dY
    clc
    adc (zIX),y
    ldy #$3B                        ; 1:62BB add a,(ix+03bh)                    + 파트 높이 = 아래 끝
    clc
    adc (zIX),y
    cmp #$D0                        ; 1:62BE cp 0d0h                            아래 끝이 D0h 이상이면
                                    ; 1:62C0 ccf
    bcc r1_62C1                     ; 1:62C1 ret c                              아직 그리지 않는다
    rts
r1_62C1:
    sec                             ; 1:62C2 sub (ix+03bh)                      높이를 빼서 위 끝으로
    sbc (zIX),y
    clc                             ; 1:62C5 add a,020h                         위로 20h까지 벗어난 위치도 허용
    adc #$20
    cmp #$E8                        ; 1:62C7 cp 0e8h                            위 끝이 C8h~DFh이면
                                    ; 1:62C9 ccf
    bcc r1_62CA                     ; 1:62CA ret c                              그리지 않는다
    rts
r1_62CA:
    ldy #$38                        ; 1:62CB set 7,(ix+038h)                    파트 3에 그리기 요청
    lda (zIX),y
    ora #$80
    sta (zIX),y
    ldy #$46                        ; 1:62CF res 4,(ix+046h)                    대기 비트 해제
    lda (zIX),y
    and #$EF
    sta (zIX),y
    rts                             ; 1:62D3 ret

; ---- objB_touch_damage_player   원본 1:62D4  (원본 파일 22D4h)
; 객체 B가 맞은 결과로 피해량을 구하고, 플레이어와 닿았으면 플레이어의 피격 허용 횟수도 1 줄인다.
; 입력: A = 맞은 결과(+55h), D/E/H = bit0/1/2의 피해량. 출력: A = 객체가 받을 피해. 파괴: L, F(닿으면 HL)
; L을 플래그 보관에 쓰므로 부른 쪽이 L에 넣은 bit3의 피해량은 사라진다. bit3만 켜지면 08h가 피해가 된다.
; bit3은 무기 5의 탄이다. 부른 쪽은 L = 1을 주지만 실제 피해는 8이 되어 얼굴(HP 3)과 가면(HP 8)에 크게 든다.
; 호출: 뱅크 2 obj_b_face_take_damage, obj_b_mask_take_damage
z_objB_touch_damage_player:
    sta zL0                         ; 1:62D4 ld l,a                             플래그를 보관(부른 쪽의 L 값은 없어짐)
    jsr z_objB_hit_damage_lookup    ; 1:62D5 call objB_hit_damage_lookup        A = 켜진 비트에 해당하는 피해량
    tst #$04,zL0                    ; 1:62D8 bit 2,l                            bit2 = 플레이어 몸과 접촉
    bne r1_62DA                     ; 1:62DA ret z                              접촉이 아니면 끝
    rts
r1_62DA:
    ldx #<g_player_hp               ; 1:62DB ld hl,g_player_hp
    stx zL0
    ldx #>g_player_hp
    stx zH0
    sax                             ; 1:62DE dec (hl)                           플레이어의 피격 허용 횟수 - 1 (A의 피해량은 유지)
    lda (zHL0)
    dec a
    sta (zHL0)
    sax
    rts                             ; 1:62DF ret

; ---- objB_hit_damage_lookup   원본 1:62E0  (원본 파일 22E0h)
; 맞은 결과에서 가장 낮은 비트를 찾아 그에 해당하는 피해량을 고르고, 상자 5개의 결과를 지운다.
; 입력: A = 맞은 결과, D/E/H/L = bit0/1/2/3의 피해량, IX = 객체. 출력: A = 피해량(결과가 0이면 0). 파괴: A, F
; bit0 = 무기 0, bit1 = 무기 1~4와 6, bit2 = 플레이어 몸, bit3 = 무기 5
; 결과가 0이 아닌데 bit0~3이 모두 0이면 니블이 바뀐 값이 그대로 나간다(그런 입력이 있는지는 미확인).
; 호출: objB_touch_damage_player, 뱅크 3 objB_upd_06
z_objB_hit_damage_lookup:
    ora #$00                        ; 1:62E0 or a
    bne r1_62E1                     ; 1:62E1 ret z                              맞지 않았으면 피해 0
    rts
r1_62E1:
    ldy #$55                        ; 1:62E2 ld (ix+055h),000h                  상자 0의 맞은 결과를 지운다
    sax
    cla
    sta (zIX),y
    sax
    ldy #$5D                        ; 1:62E6 ld (ix+05dh),000h                  상자 1
    sax
    cla
    sta (zIX),y
    sax
    ldy #$65                        ; 1:62EA ld (ix+065h),000h                  상자 2
    sax
    cla
    sta (zIX),y
    sax
    ldy #$6D                        ; 1:62EE ld (ix+06dh),000h                  상자 3
    sax
    cla
    sta (zIX),y
    sax
    ldy #$75                        ; 1:62F2 ld (ix+075h),000h                  상자 4
    sax
    cla
    sta (zIX),y
    sax
    lsr a                           ; 1:62F6 rrca                               bit0: 무기 0
    bcc m1_62F6
    ora #$80
m1_62F6:
    bcs z_L_6303                    ; 1:62F7 jr c,L_6303
    lsr a                           ; 1:62F9 rrca                               bit1: 무기 1~4, 6
    bcc m1_62F9
    ora #$80
m1_62F9:
    bcs z_L_6305                    ; 1:62FA jr c,L_6305
    lsr a                           ; 1:62FC rrca                               bit2: 플레이어 몸
    bcc m1_62FC
    ora #$80
m1_62FC:
    bcs z_L_6307                    ; 1:62FD jr c,L_6307
    lsr a                           ; 1:62FF rrca                               bit3: 무기 5
    bcc m1_62FF
    ora #$80
m1_62FF:
    bcs z_L_6309                    ; 1:6300 jr c,L_6309
    rts                             ; 1:6302 ret                                해당 비트가 없으면 회전된 값 그대로
z_L_6303:
    lda zD0                         ; 1:6303 ld a,d                             bit0의 피해량
    rts                             ; 1:6304 ret
z_L_6305:
    lda zE0                         ; 1:6305 ld a,e                             bit1의 피해량
    rts                             ; 1:6306 ret
z_L_6307:
    lda zH0                         ; 1:6307 ld a,h                             bit2의 피해량
    rts                             ; 1:6308 ret
z_L_6309:
    lda zL0                         ; 1:6309 ld a,l                             bit3의 피해량
    rts                             ; 1:630A ret

; ---- ring_set_tile   원본 1:630B  (원본 파일 230Bh)
; 화면 좌표에 해당하는 지도 링 버퍼 칸의 타일 번호를 바꾼다. VRAM은 바꾸지 않는다.
; 입력: A = 타일 번호, D = 화면 X, E = 화면 Y. 출력: HL = 링 버퍼 주소. 파괴: DE, AF', F
; 호출: 뱅크 2 player_shot_terrain_interact, L_92F1 (탄으로 부순 지형)
z_ring_set_tile:
    sta zA2                         ; 1:630B ex af,af'                          타일 번호를 AF'에 보관
    jsr z_screen_to_ring_addr       ; 1:630C call screen_to_ring_addr           HL = 스크롤을 반영한 링 버퍼 주소
    ldx zA2                         ; 1:630F ex af,af'
    sta zA2
    txa
    sta (zHL0)                      ; 1:6310 ld (hl),a                          타일 교체. 지형 판정도 이 번호를 따른다
    rts                             ; 1:6311 ret

; z_ring_set_tile_x = 원본 1:630B (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_ring_set_tile_x:
    sta zA2                         ; 1:630B ex af,af'                          타일 번호를 AF'에 보관
    jsr z_screen_to_ring_addr_x     ; 1:630C call screen_to_ring_addr           HL = 스크롤을 반영한 링 버퍼 주소
    ldx zA2                         ; 1:630F ex af,af'
    sta zA2
    txa
    sta (zHL1)                      ; 1:6310 ld (hl),a                          타일 교체. 지형 판정도 이 번호를 따른다
    rts                             ; 1:6311 ret

; ---- column_wrap_check   원본 1:6506  (원본 파일 2506h)
; 플레이어가 화면 왼쪽·오른쪽 끝에 닿으면 같은 스테이지의 옆 열로 이동을 예약한다. 열 0~2는 좌우로 이어진다.
; 매 플레이 틱에 play_update(뱅크 0)가 부른다. 사망 중(상태 2)이거나 벽에 끼였으면 하지 않는다.
; 출력: g_restart_flag bit7과 재시작 기록, g_column. 파괴: A, BC, DE, HL, F
z_column_wrap_check:
    lda g_restart_mark              ; 1:6506 ld a,(g_restart_mark)              지난 틱에 열 변경 기록을 만들었는가
                                    ; 1:6509 or a
    beq r1_650A                     ; 1:650A call nz,restart_record_mark_clear  그렇다면 표시를 지운다
    jsr z_restart_record_mark_clear
r1_650A:
    lda g_player_state              ; 1:650D ld a,(g_player_state)
    cmp #$02                        ; 1:6510 cp 002h                            상태 2 = 사망
    bne r1_6512                     ; 1:6512 ret z
    rts
r1_6512:
    lda g_player_stuck              ; 1:6513 ld a,(g_player_stuck)
                                    ; 1:6516 or a                               점프 중 벽에 끼인 상태인가
    beq r1_6517                     ; 1:6517 ret nz
    rts
r1_6517:
    ldx #<g_column_change_timer     ; 1:6518 ld hl,g_column_change_timer        열이 바뀐 뒤의 카운터
    stx zL0
    ldx #>g_column_change_timer
    stx zH0
    lda (zHL0)                      ; 1:651B ld a,(hl)
                                    ; 1:651C or a
    beq z_L_6520                    ; 1:651D jr z,L_6520                        0이면 그대로 둔다(0에서 켜는 코드를 찾지 못함)
    lda (zHL0)                      ; 1:651F inc (hl)                           켜져 있으면 1 증가
    inc a
    sta (zHL0)
z_L_6520:
    lda g_player_x                  ; 1:6520 ld a,(g_player_x)
    cmp #$F5                        ; 1:6523 cp 0f5h                            X >= F5h: 오른쪽 끝
    bcs z_L_6532                    ; 1:6525 jr nc,L_6532
    cmp #$0C                        ; 1:6527 cp 00ch                            X < 0Ch: 왼쪽 끝
    bcc r1_6529                     ; 1:6529 ret nc                             그 사이면 이동 없음
    rts
r1_6529:
    ldx #$F2                        ; 1:652A ld d,0f2h                          왼쪽으로 나가면 새 열의 오른쪽 끝 X = F2h
    stx zD0
    lda g_column                    ; 1:652C ld a,(g_column)
    dec a                           ; 1:652F dec a                              왼쪽 열
    bra z_L_6538                    ; 1:6530 jr L_6538
z_L_6532:
    ldx #$0E                        ; 1:6532 ld d,00eh                          오른쪽으로 나가면 새 열의 왼쪽 끝 X = 0Eh
    stx zD0
    lda g_column                    ; 1:6534 ld a,(g_column)
    inc a                           ; 1:6537 inc a                              오른쪽 열
z_L_6538:
    cmp #$03                        ; 1:6538 cp 003h                            0~2면 carry = 1, 3이면 zero = 1
    bcc z_L_653E                    ; 1:653A jr c,L_653E                        0~2는 그대로
    php                             ; 1:653C ld a,002h                          3 이상(FFh 포함)의 후보 값 2. 플래그는 유지
    lda #$02
    plp
z_L_653E:
    bne z_L_6541                    ; 1:653E jr nz,L_6541                       FFh(0에서 왼쪽)는 2
    cla                             ; 1:6540 xor a                              3(2에서 오른쪽)은 0

; 새 열의 지역과 현재 위치·높이를 재시작 기록에 넣고 지역 변경을 요청한다.
z_L_6541:
    sta g_column                    ; 1:6541 ld (g_column),a
    jsr z_area_from_stage_column    ; 1:6544 call area_from_stage_column        A = 스테이지와 열로 구한 지역 번호
    sta g_restart_area              ; 1:6547 ld (g_restart_area),a              들어갈 지역
    ldx g_scroll_pos                ; 1:654A ld hl,(g_scroll_pos)               같은 높이에서 이어지도록 스크롤 위치를 유지
    stx zL0
    ldx g_scroll_pos+1
    stx zH0
    ldx zL0                         ; 1:654D ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    lda zD0                         ; 1:6550 ld a,d
    sta g_restart_x                 ; 1:6551 ld (g_restart_x),a                 반대쪽 끝의 X
    lda #$80                        ; 1:6554 ld a,080h                          bit7 = 지역 변경 요청
    sta g_restart_flag              ; 1:6556 ld (g_restart_flag),a
    ldx #<g_restart_mark            ; 1:6559 ld hl,g_restart_mark
    stx zL0
    ldx #>g_restart_mark
    stx zH0
    lda #$01                        ; 1:655C ld (hl),001h                       다음 틱에 지울 표시
    sta (zHL0)
    lda g_player_height             ; 1:655E ld a,(g_player_height)             점프 중이면 높이도 이어받는다
    sta g_restart_height            ; 1:6561 ld (g_restart_height),a
    lda g_vscroll_px                ; 1:6564 ld a,(g_vscroll_px)
    and #$07                        ; 1:6567 and 007h                           타일 안에서 남은 스크롤 픽셀(0~7)
    sta zC0                         ; 1:6569 ld c,a
    lda g_player_y                  ; 1:656A ld a,(g_player_y)
    clc                             ; 1:656D add a,c                            새 지도는 타일 경계에서 시작하므로 그만큼 Y를 내린다(추정)
    adc zC0
    inc a                           ; 1:656E inc a                              1픽셀 더 내린다
    sta g_restart_y                 ; 1:656F ld (g_restart_y),a
    lda g_player_y                  ; 1:6572 ld a,(g_player_y)
    cmp #$C0                        ; 1:6575 cp 0c0h                            화면 아래쪽(C0h 이상)인가
    bcs r1_6577                     ; 1:6577 ret c                              아니면 끝
    rts
r1_6577:
    lda g_restart_y                 ; 1:6578 ld a,(g_restart_y)
    sec                             ; 1:657B sub 008h                           아래쪽이면 Y를 8픽셀 올리고
    sbc #$08
    sta g_restart_y                 ; 1:657D ld (g_restart_y),a
    ldx g_scroll_pos                ; 1:6580 ld hl,(g_scroll_pos)
    stx zL0
    ldx g_scroll_pos+1
    stx zH0
    ldx zL0                         ; 1:6583 dec hl                             스크롤 위치를 한 행 내려 맞춘다
    bne m1_6583
    dec zH0
m1_6583:
    dec zL0
    ldx zL0                         ; 1:6584 ld (g_restart_pos),hl
    stx g_restart_pos
    ldx zH0
    stx g_restart_pos+1
    rts                             ; 1:6587 ret

; ---- restart_record_mark_clear   원본 1:6588  (원본 파일 2588h)
; 열 변경 기록의 표시를 지운다. 먼저 부르는 noop_hook_restart_mark는 빈 루틴이다.
; 호출: column_wrap_check. 파괴: HL
z_restart_record_mark_clear:
    jsr z_noop_hook_restart_mark    ; 1:6588 call noop_hook_restart_mark        빈 루틴
    ldx #<g_restart_mark            ; 1:658B ld hl,g_restart_mark
    stx zL0
    ldx #>g_restart_mark
    stx zH0
    cla                             ; 1:658E ld (hl),000h                       열 변경 기록 표시 해제
    sta (zHL0)
    rts                             ; 1:6590 ret

; ---- noop_hook_restart_mark   원본 1:6591  (원본 파일 2591h)
; 아무 일도 하지 않는 빈 루틴이다. restart_record_mark_clear만 부른다.
z_noop_hook_restart_mark:
    rts                             ; 1:6591 ret

; ---- area_from_stage_column   원본 1:65F3  (원본 파일 25F3h)
; 스테이지와 열로 일반 지역 번호를 구한다: (스테이지 - 1) x 3 + 열
; 입력: g_stage, g_column. 출력: A = 지역(0~17). 파괴: BC, F
; 열이 3이면 0, 4 이상이면 2로 바꿔 계산한다. g_column 자체는 고치지 않는다.
; 호출: column_wrap_check, restart_set_stage_start, 뱅크 0 L_5FEC, 뱅크 2 player_set_restart_column1
z_area_from_stage_column:
    lda g_column                    ; 1:65F3 ld a,(g_column)
    cmp #$03                        ; 1:65F6 cp 003h                            0~2면 그대로
    bcc z_L_65FC                    ; 1:65F8 jr c,L_65FC
    php                             ; 1:65FA ld a,002h                          3 이상의 후보 값 2 (플래그는 유지)
    lda #$02
    plp
z_L_65FC:
    bne z_L_65FF                    ; 1:65FC jr nz,L_65FF                       3이 아니면 이 값을 사용
    cla                             ; 1:65FE xor a                              3은 0으로
z_L_65FF:
    sta zC0                         ; 1:65FF ld c,a                             C = 열
    lda g_stage                     ; 1:6600 ld a,(g_stage)
    dec a                           ; 1:6603 dec a                              스테이지를 0부터 세어
    sta zB0                         ; 1:6604 ld b,a
    asl a                           ; 1:6605 add a,a                            3을 곱한다
    clc                             ; 1:6606 add a,b
    adc zB0
    clc                             ; 1:6607 add a,c                            열을 더한다
    adc zC0
    rts                             ; 1:6608 ret
