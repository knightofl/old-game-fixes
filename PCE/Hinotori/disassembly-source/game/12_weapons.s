; =============================================================================================
; 무기 발사와 플레이어 탄의 이동
; game/main.s가 읽는 조각. 줄 끝 주석 = 원본 뱅크:주소, 원본 Z80 명령, 설명. 읽는 법은 README.md.
; =============================================================================================

.segment "ZCODE"

; ---- weapon_update   원본 2:8F46  (원본 파일 4F46h)
; 플레이어 무기의 한 틱: 발사 입력, 탄 이동, 탄 정리와 그리기.
; 호출: 뱅크 0 play_update. 플레이어 사망 중에는 play_update가 뒤의 두 루틴만 직접 부른다.
z_weapon_update:
    jsr z_weapon_fire_input         ; 2:8F46 call weapon_fire_input             발사 입력과 새 탄 만들기
    jsr z_player_shots_update_motion ; 2:8F49 call player_shots_update_motion    날고 있는 탄 이동
    bbs0 zXP,z_i2_8F4C_x
    bra z_player_shots_release_and_draw ; 2:8F4C jp player_shots_release_and_draw   끝난 탄 반납과 스프라이트 만들기
z_i2_8F4C_x:
    bra z_player_shots_release_and_draw_x ; 2:8F4C jp player_shots_release_and_draw

; ---- player_shots_release_and_draw   원본 2:9368  (원본 파일 5368h)
; 탄 6칸을 돌며 소멸 대기인 칸을 비우고, 살아 있거나 방금 비운 칸의 스프라이트를 만든다.
; 파괴: 주·보조 레지스터. 호출: weapon_update, 뱅크 0 play_update(플레이어 사망 중).
z_player_shots_release_and_draw:
    ldx #<g_player_shots            ; 2:9368 ld hl,g_player_shots               탄 칸의 시작
    stx zL0
    ldx #>g_player_shots
    stx zH0
    ldx #<$0020                     ; 2:936B ld de,00020h                       탄 한 칸 = 20h바이트
    stx zE0
    stz zD0
    ldx #$06                        ; 2:936E ld b,006h                          6칸
    stx zB0
z_L_9370:
    lda (zHL0)                      ; 2:9370 ld a,(hl)
                                    ; 2:9371 or a                               0이면 빈 칸, bit7이면 소멸 대기
    beq z_L_937E                    ; 2:9372 jr z,L_937E
    php                             ; 2:9374 push hl
    ply
    ldx zH0
    phx
    ldx zL0
    phx
    phy
    plp
                                    ; 2:9375 exx                                반복용 HL, DE, B를 보관 (플래그는 그대로)
    php                             ; 2:9376 pop hl
    ply
    plx
    stx zL1
    plx
    stx zH1
    phy
    plp
    bpl r2_9377                     ; 2:9377 call m,player_shot_release         FFh면 칸을 비우고 y를 화면 밖으로
    jsr z_player_shot_release_x
r2_9377:
    jsr z_player_shot_draw_sprite_x ; 2:937A call player_shot_draw_sprite       비운 칸도 한 번 그려 화면에서 치운다
                                    ; 2:937D exx
z_L_937E:
    clc                             ; 2:937E add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 2:937F djnz L_9370                        6칸 반복
    bne z_L_9370
    rmb0 zXP                        ; 2:9381 ret
    rts

; z_player_shots_release_and_draw_x = 원본 2:9368 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shots_release_and_draw_x:
    ldx #<g_player_shots            ; 2:9368 ld hl,g_player_shots               탄 칸의 시작
    stx zL1
    ldx #>g_player_shots
    stx zH1
    ldx #<$0020                     ; 2:936B ld de,00020h                       탄 한 칸 = 20h바이트
    stx zE1
    stz zD1
    ldx #$06                        ; 2:936E ld b,006h                          6칸
    stx zB1

; z_L_9370_x = 원본 2:9370 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_9370_x:
    lda (zHL1)                      ; 2:9370 ld a,(hl)
                                    ; 2:9371 or a                               0이면 빈 칸, bit7이면 소멸 대기
    beq z_L_937E_x                  ; 2:9372 jr z,L_937E
    php                             ; 2:9374 push hl
    ply
    ldx zH1
    phx
    ldx zL1
    phx
    phy
    plp
                                    ; 2:9375 exx                                반복용 HL, DE, B를 보관 (플래그는 그대로)
    php                             ; 2:9376 pop hl
    ply
    plx
    stx zL0
    plx
    stx zH0
    phy
    plp
    bpl r2_9377_2                   ; 2:9377 call m,player_shot_release         FFh면 칸을 비우고 y를 화면 밖으로
    jsr z_player_shot_release
r2_9377_2:
    jsr z_player_shot_draw_sprite   ; 2:937A call player_shot_draw_sprite       비운 칸도 한 번 그려 화면에서 치운다
                                    ; 2:937D exx

; z_L_937E_x = 원본 2:937E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_937E_x:
    clc                             ; 2:937E add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 2:937F djnz L_9370                        6칸 반복
    bne z_L_9370_x
    smb0 zXP                        ; 2:9381 ret
    rts

; ---- weapon_fire_input   원본 2:8F4F  (원본 파일 4F4Fh)
; 버튼 A(입력 bit4)로 탄을 쏜다. 보통은 누른 순간만, 자동 연사 치트와 무기 6은 누르는 동안 쏜다.
; 제한은 두 가지: 날고 있는 탄이 g_shot_max를 넘지 않을 것, 무기에 필요한 빈 칸이 있을 것.
; 같을 때도 쏘므로 한 발짜리 무기는 g_shot_max보다 하나 많이 떠 있을 수 있다.
; 파괴: AF, BC, DE, HL과 보조 레지스터.
z_weapon_fire_input:
    lda g_weapon                    ; 2:8F4F ld a,(g_weapon)                    장비한 무기
    cmp #$06                        ; 2:8F52 cp 006h                            무기 6(広)은 따로 처리
    beq z_L_8FAC                    ; 2:8F54 jr z,L_8FAC
    lda g_cheat_autofire            ; 2:8F56 ld a,(g_cheat_autofire)            자동 연사 치트 (키워드 AUTOSHOT)
                                    ; 2:8F59 or a
    beq z_L_8F73                    ; 2:8F5A jr z,L_8F73                        꺼져 있으면 보통 발사
    lda #$04                        ; 2:8F5C ld a,004h                          사격 단계 4 = tbl_shot_power(항목 0~2)의 범위 밖
    sta g_shot_power                ; 2:8F5E ld (g_shot_power),a
    jsr z_shot_power_apply          ; 2:8F61 call shot_power_apply              뒤쪽 코드 바이트를 읽어 최대 B7h발, 수명 C8h가 된다
    lda g_play_frame_counter        ; 2:8F64 ld a,(g_play_frame_counter)
    and #$07                        ; 2:8F67 and 007h                           8틱에 한 번
    bne z_L_8F73                    ; 2:8F69 jr nz,L_8F73                       나머지 틱에는 새로 누른 것만 본다
    lda g_input_held                ; 2:8F6B ld a,(g_input_held)
    and #$10                        ; 2:8F6E and 010h                           bit4 = 버튼 A (누르고 있음)
    bne r2_8F70                     ; 2:8F70 ret z
    rts
r2_8F70:
    bra z_L_8F79                    ; 2:8F71 jr L_8F79                          연사: 누른 순간인지 보지 않고 발사
z_L_8F73:
    lda g_input_pressed             ; 2:8F73 ld a,(g_input_pressed)
    and #$10                        ; 2:8F76 and 010h                           bit4 = 버튼 A (새로 눌림)
    bne r2_8F78                     ; 2:8F78 ret z                              누르지 않았으면 끝
    rts
r2_8F78:

; 발사 조건을 검사하고 탄을 만든다. 무기 6의 반복 발사도 이곳으로 들어온다.
z_L_8F79:
    lda g_weapon                    ; 2:8F79 ld a,(g_weapon)
    cmp #$06                        ; 2:8F7C cp 006h
    beq z_L_8F8D                    ; 2:8F7E jr z,L_8F8D                        무기 6은 탄 수 제한을 보지 않는다
    lda g_bullet_slots_free         ; 2:8F80 ld a,(g_bullet_slots_free)         남은 탄 칸 수
    eor #$FF                        ; 2:8F83 neg                                6 - 빈 칸 수
    inc a
    clc                             ; 2:8F85 add a,006h                         탄 칸은 모두 6개
    adc #$06
    sta zC0                         ; 2:8F87 ld c,a                             C = 날고 있는 탄 수
    lda g_shot_max                  ; 2:8F88 ld a,(g_shot_max)
    cmp zC0                         ; 2:8F8B cp c                               제한 < 날고 있는 수면 carry
    bcs r2_8F8C                     ; 2:8F8C ret c                              제한과 같을 때는 아직 쏠 수 있다
    rts
r2_8F8C:
z_L_8F8D:
    jsr z_weapon_get_record         ; 2:8F8D call weapon_get_record             DE = 무기 기록
    ldx zE0                         ; 2:8F90 ex de,hl                           HL = 무기 기록 {탄 수, 틀 번호들}
    stx zL0
    ldx zD0
    stx zH0
    lda g_bullet_slots_free         ; 2:8F91 ld a,(g_bullet_slots_free)         남은 탄 칸 수
    sec                             ; 2:8F94 sub (hl)                           빈 칸이 모자라면 쏘지 않음
    sbc (zHL0)
    bcs r2_8F95                     ; 2:8F95 ret c
    rts
r2_8F95:
    sta g_bullet_slots_free         ; 2:8F96 ld (g_bullet_slots_free),a         쓸 칸을 미리 뺀 값
    jsr z_weapon_spawn_bullets      ; 2:8F99 call weapon_spawn_bullets          기록에 적힌 탄을 모두 만든다
    lda g_weapon                    ; 2:8F9C ld a,(g_weapon)
    ldx #<(d_tbl_weapon_sound)      ; 2:8F9F ld hl,tbl_weapon_sound             무기 번호로 효과음을 고른다
    stx zL0
    ldx #>(d_tbl_weapon_sound)
    stx zH0
    sta zE0                         ; 2:8FA2 ld e,a
    stz zD0                         ; 2:8FA3 ld d,000h
    clc                             ; 2:8FA5 add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    lda (zHL0)                      ; 2:8FA6 ld a,(hl)
    jsr sound_request_filtered      ; 2:8FA7 call sound_request_filtered        발사음
                                    ; 2:8FAA xor a
    rts                             ; 2:8FAB ret

; 무기 6(広): 버튼 A를 누르는 동안 3틱마다 한 발씩, 방향을 바꿔 가며 쏜다.
z_L_8FAC:
    lda g_input_held                ; 2:8FAC ld a,(g_input_held)
    and #$10                        ; 2:8FAF and 010h                           누르고 있는가
    bne r2_8FB1                     ; 2:8FB1 ret z
    rts
r2_8FB1:
    lda g_input_pressed             ; 2:8FB2 ld a,(g_input_pressed)
    and #$10                        ; 2:8FB5 and 010h                           이번에 새로 눌렀는가
    beq r2_8FB7                     ; 2:8FB7 call nz,weapon6_reset_repeat_counter 새로 눌렀으면 방향 순서를 처음부터
    jsr z_weapon6_reset_repeat_counter
r2_8FB7:
    lda g_weapon6_interval          ; 2:8FBA ld a,(g_weapon6_interval)          다음 발사까지 남은 틱
                                    ; 2:8FBD or a
    beq z_L_8FCB                    ; 2:8FBE jr z,L_8FCB                        간격이 다 지났으면 발사
    dec a                           ; 2:8FC0 dec a
    sta g_weapon6_interval          ; 2:8FC1 ld (g_weapon6_interval),a          아직이면 1 줄이고 끝
    rts                             ; 2:8FC4 ret

; 무기 6의 다음 발사를 준비하고 공통 발사 코드로 간다.
z_L_8FCB:
    lda #$02                        ; 2:8FCB ld a,002h                          다음 발사까지 2틱 쉼 = 3틱에 한 발
    sta g_weapon6_interval          ; 2:8FCD ld (g_weapon6_interval),a
    ldx #<g_weapon6_angle           ; 2:8FD0 ld hl,g_weapon6_angle
    stx zL0
    ldx #>g_weapon6_angle
    stx zH0
    lda (zHL0)                      ; 2:8FD3 inc (hl)                           순번 + 1. 하위 3비트가 발사 방향이 된다
    inc a
    sta (zHL0)
    jmp z_L_8F79                    ; 2:8FD4 jr L_8F79                          공통 발사 검사로

; ---- weapon6_reset_repeat_counter   원본 2:8FC5  (원본 파일 4FC5h)
; 무기 6의 발사 순번을 0으로 되돌린다. 발사 직전에 1을 더하므로 첫 발은 순번 1이다. 파괴: HL.
z_weapon6_reset_repeat_counter:
    ldx #<g_weapon6_angle           ; 2:8FC5 ld hl,g_weapon6_angle
    stx zL0
    ldx #>g_weapon6_angle
    stx zH0
    cla                             ; 2:8FC8 ld (hl),000h
    sta (zHL0)
    rts                             ; 2:8FCA ret

; ---- weapon_get_record   원본 2:8FDD  (원본 파일 4FDDh)
; 현재 무기의 기록 주소를 구한다. 출력: DE = 기록. 파괴: AF, HL.
z_weapon_get_record:
    lda g_weapon                    ; 2:8FDD ld a,(g_weapon)
    ldx #<(d_tbl_weapon_ptr)        ; 2:8FE0 ld de,tbl_weapon_ptr               무기 번호별 포인터 표
    stx zE0
    ldx #>(d_tbl_weapon_ptr)
    stx zD0
    jmp z_read_word_table_de        ; 2:8FE3 jp read_word_table_de              DE = 표[무기 번호]

; ---- find_free_player_shot   원본 2:8FE6  (원본 파일 4FE6h)
; 비어 있는 플레이어 탄 칸을 찾는다.
; 출력: Z면 HL = 빈 칸, B = 6 - 칸 번호. 빈 칸이 없으면 NZ. 파괴: AF, DE.
; 호출자가 빈 칸 수를 먼저 확인하므로 결과를 검사하지 않는다.
z_find_free_player_shot_x:
    ldx #<g_player_shots            ; 2:8FE6 ld hl,g_player_shots
    stx zL1
    ldx #>g_player_shots
    stx zH1
    ldx #<$0020                     ; 2:8FE9 ld de,00020h                       탄 한 칸 = 20h바이트
    stx zE1
    stz zD1
    ldx #$06                        ; 2:8FEC ld b,006h                          6칸
    stx zB1
    cla                             ; 2:8FEE xor a
z_L_8FEF_x:
    cmp (zHL1)                      ; 2:8FEF cp (hl)                            타입 0 = 빈 칸
    bne r2_8FF0                     ; 2:8FF0 ret z
    rts
r2_8FF0:
    clc                             ; 2:8FF1 add hl,de                          다음 칸
    sax
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    sax
    dec zB1                         ; 2:8FF2 djnz L_8FEF
    bne z_L_8FEF_x
    rts                             ; 2:8FF4 ret

; ---- weapon_spawn_bullets   원본 2:8FF5  (원본 파일 4FF5h)
; 무기 기록에 적힌 탄 틀마다 빈 칸을 찾아 탄을 만든다.
; 입력: HL = 무기 기록 {탄 수, 틀 번호(1부터)...}. 파괴: 주·보조 레지스터.
z_weapon_spawn_bullets:
    lda (zHL0)                      ; 2:8FF5 ld b,(hl)                          B = 만들 탄 수
    sta zB0
z_L_8FF6:
    inc zL0                         ; 2:8FF6 inc hl
    bne m2_8FF6
    inc zH0
m2_8FF6:
    lda (zHL0)                      ; 2:8FF7 ld a,(hl)                          틀 번호
    dec a                           ; 2:8FF8 dec a                              표는 0부터이므로 1을 뺀다
                                    ; 2:8FF9 exx                                기록 쪽 HL, B를 보조 레지스터에 보관
    ldx #<(d_tbl_bullet_tmpl_ptr)   ; 2:8FFA ld de,tbl_bullet_tmpl_ptr          탄 틀 포인터 표
    stx zE1
    ldx #>(d_tbl_bullet_tmpl_ptr)
    stx zD1
    jsr z_read_word_table_de_x      ; 2:8FFD call read_word_table_de            DE = 탄 틀
    ldx zD1                         ; 2:9000 push de
    phx
    ldx zE1
    phx
    jsr z_find_free_player_shot_x   ; 2:9001 call find_free_player_shot         HL = 빈 칸, B = 6 - 칸 번호
    ldx zL1                         ; 2:9004 ex de,hl                           DE = 빈 칸
    stx zE1
    ldx zH1
    stx zD1
    plx                             ; 2:9005 pop hl                             HL = 탄 틀
    stx zL1
    plx
    stx zH1
    jsr z_player_shot_init_from_template_x ; 2:9006 call player_shot_init_from_template
                                    ; 2:9009 exx                                기록 쪽으로 돌아옴
    dec zB0                         ; 2:900A djnz L_8FF6                        기록의 탄 수만큼 반복
    bne z_L_8FF6
    rts                             ; 2:900C ret

; ---- player_shot_init_from_template   원본 2:900D  (원본 파일 500Dh)
; 탄 틀을 탄 칸에 풀고, 플레이어 위치에 놓고, 수명과 스프라이트 자리를 정한다.
; 입력: DE = 탄 칸, HL = 틀(12바이트), B = 6 - 칸 번호. 파괴: AF, BC, DE, HL, AF'.
; 탄 칸: +0 타입(bit6 = 높은 곳에서 쏨), +1 카운터, +2 y, +4 x, +6 vy, +8 vx (8.8), +0Ah 관통 횟수,
; +0Bh 수명, +10h 속성 버퍼 위치, +11h 패턴, +12h와 +13h 번갈아 쓰는 두 색.
; 좌표는 정수부(+3, +5)만 쓰고 소수부는 앞 탄의 값이 남는다.
z_player_shot_init_from_template_x:
    lda zB1                         ; 2:900D ld a,b                             6 - 칸 번호를 A'에 보관
    sta zA2                         ; 2:900E ex af,af'
    lda (zHL1)                      ; 2:900F ldi                                +0 타입
    sta (zDE1)
    inc zL1
    bne m2_900Fl
    inc zH1
m2_900Fl:
    inc zE1
    bne m2_900Fe
    inc zD1
m2_900Fe:
    ldx zC1
    bne m2_900Fc
    dec zB1
m2_900Fc:
    dec zC1
    lda g_player_height             ; 2:9011 ld a,(g_player_height)             점프 높이 정수부
    cmp #$07                        ; 2:9014 cp 007h                            점프 높이가 7 이상인가
    bcc z_L_901E_x                  ; 2:9016 jr c,L_901E                        낮으면 보통 탄
    dec zE1                         ; 2:9018 dec e                              E를 되돌려 방금 쓴 타입으로
    ldx zL1                         ; 2:9019 ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    lda (zHL1)                      ; 2:901A set 6,(hl)                         bit6: 벽에 막히지 않는 탄
    ora #$40
    sta (zHL1)
    ldx zL1                         ; 2:901C ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    inc zE1                         ; 2:901D inc e
z_L_901E_x:
    lda (zHL1)                      ; 2:901E ldi                                +1 카운터 = 0
    sta (zDE1)
    inc zL1
    bne m2_901El
    inc zH1
m2_901El:
    inc zE1
    bne m2_901Ee
    inc zD1
m2_901Ee:
    inc zE1                         ; 2:9020 inc e                              +2(y 소수부)는 건너뜀
    lda g_player_draw_y             ; 2:9021 ld a,(g_player_draw_y)             플레이어를 그린 y (점프 높이 반영)
    clc                             ; 2:9024 add a,(hl)                         틀의 상대 y + 플레이어를 그린 y
    adc (zHL1)
    sta (zDE1)                      ; 2:9025 ld (de),a
    inc zL1                         ; 2:9026 inc hl
    bne m2_9026
    inc zH1
m2_9026:
    inc zE1                         ; 2:9027 inc e                              +4(x 소수부)는 건너뜀
    inc zE1                         ; 2:9028 inc e
    lda g_player_draw_x             ; 2:9029 ld a,(g_player_draw_x)             플레이어를 그린 x
    clc                             ; 2:902C add a,(hl)                         틀의 상대 x + 플레이어를 그린 x
    adc (zHL1)
    sta (zDE1)                      ; 2:902D ld (de),a
    inc zL1                         ; 2:902E inc hl
    bne m2_902E
    inc zH1
m2_902E:
    inc zE1                         ; 2:902F inc e
    ldx #<$0005                     ; 2:9030 ld bc,00005h                       y 속도, x 속도, 관통 횟수
    stx zC1
    stz zB1
    jsr n_ldir1                     ; 2:9033 ldir                               +6~+0Ah를 한꺼번에
    lda g_weapon                    ; 2:9035 ld a,(g_weapon)
    cmp #$05                        ; 2:9038 cp 005h                            무기 5(六)인가
    php                             ; 2:903A ld a,(g_shot_lifetime)             ld는 플래그를 바꾸지 않는다
    lda g_shot_lifetime
    plp
    bne z_L_9048_x                  ; 2:903D jr nz,L_9048                       무기 5가 아니면 수명 그대로
    lsr a                           ; 2:903F rrca                               무기 5: 수명/4
    lsr a                           ; 2:9040 rrca
    and #$3F                        ; 2:9041 and 03fh                           회전으로 올라온 비트를 지움
    sta zB1                         ; 2:9043 ld b,a
    lsr a                           ; 2:9044 rrca                               수명/8
    and #$7F                        ; 2:9045 and 07fh                           회전으로 올라온 비트를 지움
    clc                             ; 2:9047 add a,b                            수명/4 + 수명/8 = 약 3/8
    adc zB1
z_L_9048_x:
    sta (zDE1)                      ; 2:9048 ld (de),a                          +0Bh 수명 (틱)
    inc zE1                         ; 2:9049 inc e
    inc zE1                         ; 2:904A inc e                              +0Ch~+0Fh는 쓰지 않음
    inc zE1                         ; 2:904B inc e
    inc zE1                         ; 2:904C inc e
    inc zE1                         ; 2:904D inc e
    ldx zA2                         ; 2:904E ex af,af'                          보관해 둔 (6 - 칸 번호)
    sta zA2
    txa
    dec a                           ; 2:904F dec a                              5 - 칸 번호
    asl a                           ; 2:9050 add a,a                            x 4 = 속성 버퍼 안의 위치
    asl a                           ; 2:9051 add a,a
    sta (zDE1)                      ; 2:9052 ld (de),a                          +10h: 칸 0은 5번, 칸 5는 0번 스프라이트
    inc zE1                         ; 2:9053 inc e
    lda (zHL1)                      ; 2:9054 ldi                                +11h 패턴 번호
    sta (zDE1)
    inc zL1
    bne m2_9054l
    inc zH1
m2_9054l:
    inc zE1
    bne m2_9054e
    inc zD1
m2_9054e:
    ldx zC1
    bne m2_9054c
    dec zB1
m2_9054c:
    dec zC1
    lda (zHL1)                      ; 2:9056 ldi                                +12h 홀수 틱의 색
    sta (zDE1)
    inc zL1
    bne m2_9056l
    inc zH1
m2_9056l:
    inc zE1
    bne m2_9056e
    inc zD1
m2_9056e:
    ldx zC1
    bne m2_9056c
    dec zB1
m2_9056c:
    dec zC1
    lda (zHL1)                      ; 2:9058 ldi                                +13h 짝수 틱의 색
    sta (zDE1)
    dec zC1
; [이식] 탄을 만들 때 쓰는 색은 같은 틱에 덮이므로 뺐다.
;        원본 2:905A~9069: add a,a / add a,a / ld e,a / ld d,000h / ld a,(hl) / ld hl,g_sprite_colors … 모두 11개
                                    ; 2:905A nop
    rts                             ; 2:906A ret

; ---- player_shots_update_motion   원본 2:9162  (원본 파일 5162h)
; 플레이어 탄 6칸을 한 번씩 움직이고, 화면 밖으로 나간 탄을 표시한다.
; 파괴: 주·보조 레지스터, IX. 호출: weapon_update, 뱅크 0 play_update(플레이어 사망 중).
z_player_shots_update_motion:
    ldx #<g_player_shots            ; 2:9162 ld hl,g_player_shots               탄 칸의 시작
    stx zL0
    ldx #>g_player_shots
    stx zH0
    ldx #$06                        ; 2:9165 ld b,006h                          6칸
    stx zB0
z_L_9167:
    lda (zHL0)                      ; 2:9167 ld a,(hl)
    and #$3F                        ; 2:9168 and 03fh                           bit6(높은 곳에서 쏨) 등을 뺀 타입 번호
    beq z_L_9179                    ; 2:916A jr z,L_9179                        빈 칸
    ldx zH0                         ; 2:916C push hl
    phx
    ldx zL0
    phx
    ldx zB0                         ; 2:916D push bc
    phx
    ldx zC0
    phx
    ldx zH0                         ; 2:916E push hl
    phx
    ldx zL0
    phx
    plx                             ; 2:916F pop ix                             IX = 탄 칸
    stx zIX
    plx
    stx zIX+1
    jsr z_player_shot_update_one    ; 2:9171 call player_shot_update_one        A = 타입 번호를 넘긴다
    bbs0 zXP,z_i2_9174_x

; z_i2_9174 = 원본 2:9174
z_i2_9174:
    plx                             ; 2:9174 pop bc
    stx zC0
    plx
    stx zB0
    plx                             ; 2:9175 pop hl
    stx zL0
    plx
    stx zH0
    jsr z_player_shot_mark_offscreen ; 2:9176 call player_shot_mark_offscreen    화면 밖이면 타입을 FFh로
z_L_9179:
    ldx #<$0020                     ; 2:9179 ld de,00020h                       다음 칸
    stx zE0
    stz zD0
    clc                             ; 2:917C add hl,de
    lda zL0
    adc zE0
    sta zL0
    lda zH0
    adc zD0
    sta zH0
    dec zB0                         ; 2:917D djnz L_9167                        6칸 반복
    bne z_L_9167
    rmb0 zXP                        ; 2:917F ret
    rts

; z_i2_9174_x = 원본 2:9174 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_i2_9174_x:
    plx                             ; 2:9174 pop bc
    stx zC1
    plx
    stx zB1
    plx                             ; 2:9175 pop hl
    stx zL1
    plx
    stx zH1
    jsr z_player_shot_mark_offscreen_x ; 2:9176 call player_shot_mark_offscreen    화면 밖이면 타입을 FFh로

; z_L_9179_x = 원본 2:9179 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_9179_x:
    ldx #<$0020                     ; 2:9179 ld de,00020h                       다음 칸
    stx zE1
    stz zD1
    clc                             ; 2:917C add hl,de
    lda zL1
    adc zE1
    sta zL1
    lda zH1
    adc zD1
    sta zH1
    dec zB1                         ; 2:917D djnz L_9167                        6칸 반복
    bne z_L_9167_x
    smb0 zXP                        ; 2:917F ret
    rts

; z_L_9167_x = 원본 2:9167 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_9167_x:
    lda (zHL1)                      ; 2:9167 ld a,(hl)
    and #$3F                        ; 2:9168 and 03fh                           bit6(높은 곳에서 쏨) 등을 뺀 타입 번호
    beq z_L_9179_x                  ; 2:916A jr z,L_9179                        빈 칸
    ldx zH1                         ; 2:916C push hl
    phx
    ldx zL1
    phx
    ldx zB1                         ; 2:916D push bc
    phx
    ldx zC1
    phx
    ldx zH1                         ; 2:916E push hl
    phx
    ldx zL1
    phx
    plx                             ; 2:916F pop ix                             IX = 탄 칸
    stx zIX
    plx
    stx zIX+1
    jsr z_player_shot_update_one_x  ; 2:9171 call player_shot_update_one        A = 타입 번호를 넘긴다
    bbs0 zXP,z_i2_9174_x
    bra z_i2_9174

; ---- player_shot_mark_offscreen   원본 2:9180  (원본 파일 5180h)
; 탄이 화면 밖이면 타입을 FFh(소멸 대기)로 바꾼다. 조건: y가 E0h 이상이거나 x가 E8h~F7h.
; 입력: HL = 탄 칸(보존). 파괴: AF, DE.
z_player_shot_mark_offscreen:
    ldx zH0                         ; 2:9180 ld d,h
    stx zD0
    ldx zL0                         ; 2:9181 ld e,l
    stx zE0
    inc zE0                         ; 2:9182 inc e                              +3 = y의 정수부
    inc zE0                         ; 2:9183 inc e
    inc zE0                         ; 2:9184 inc e
    lda (zDE0)                      ; 2:9185 ld a,(de)
    cmp #$E0                        ; 2:9186 cp 0e0h                            아래로 나갔거나 위로 넘어 돌아간 y
    bcs z_L_9192                    ; 2:9188 jr nc,L_9192
    inc zE0                         ; 2:918A inc e                              +5 = x의 정수부
    inc zE0                         ; 2:918B inc e
    lda (zDE0)                      ; 2:918C ld a,(de)
    clc                             ; 2:918D add a,008h                         x F8h 이상은 0~7로 넘어가 화면 안으로 친다
    adc #$08
    cmp #$F0                        ; 2:918F cp 0f0h
    bcs r2_9191                     ; 2:9191 ret c                              화면 안이면 그대로
    rts
r2_9191:
z_L_9192:
    lda #$FF                        ; 2:9192 ld a,0ffh                          소멸 대기 표시
    sta (zHL0)                      ; 2:9194 ld (hl),a
    rts                             ; 2:9195 ret

; z_player_shot_mark_offscreen_x = 원본 2:9180 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_mark_offscreen_x:
    ldx zH1                         ; 2:9180 ld d,h
    stx zD1
    ldx zL1                         ; 2:9181 ld e,l
    stx zE1
    inc zE1                         ; 2:9182 inc e                              +3 = y의 정수부
    inc zE1                         ; 2:9183 inc e
    inc zE1                         ; 2:9184 inc e
    lda (zDE1)                      ; 2:9185 ld a,(de)
    cmp #$E0                        ; 2:9186 cp 0e0h                            아래로 나갔거나 위로 넘어 돌아간 y
    bcs z_L_9192_x                  ; 2:9188 jr nc,L_9192
    inc zE1                         ; 2:918A inc e                              +5 = x의 정수부
    inc zE1                         ; 2:918B inc e
    lda (zDE1)                      ; 2:918C ld a,(de)
    clc                             ; 2:918D add a,008h                         x F8h 이상은 0~7로 넘어가 화면 안으로 친다
    adc #$08
    cmp #$F0                        ; 2:918F cp 0f0h
    bcs r2_9191_2                   ; 2:9191 ret c                              화면 안이면 그대로
    rts
r2_9191_2:

; z_L_9192_x = 원본 2:9192 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_9192_x:
    lda #$FF                        ; 2:9192 ld a,0ffh                          소멸 대기 표시
    sta (zHL1)                      ; 2:9194 ld (hl),a
    rts                             ; 2:9195 ret

; ---- player_shot_update_one   원본 2:9196  (원본 파일 5196h)
; 탄 하나의 수명을 줄이고 타입별 이동 루틴으로 분기한다.
; 입력: A = 타입(하위 6비트), HL = IX = 탄 칸. HL은 exx로 보관하고 이동 루틴이 exx로 꺼내 쓴다.
; 타입 15의 첫 틱처럼 exx가 홀수 번으로 끝나는 길도 있으나 호출자가 BC, HL, DE를 다시 채운다.
z_player_shot_update_one:
                                    ; 2:9196 exx                                탄 주소(HL)를 보조 레지스터로
    ldy #$0B                        ; 2:9197 dec (ix+00bh)                      +0Bh 수명
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    bne *+5                         ; 2:919A jp z,L_9333                        수명이 끝나면 소멸
    jmp z_L_9333_x
    cmp #$1E                        ; 2:919D cp 01eh                            소멸 대기 중(FFh는 여기서 3Fh)인 탄
    bcc r2_919F                     ; 2:919F ret nc                             움직이지 않는다
    smb0 zXP
    rts
r2_919F:
    dec a                           ; 2:91A0 dec a                              표는 타입 1부터
    asl a                           ; 2:91A1 call jump_inline_table             바로 뒤의 표로 분기
    tax
    jmp (t_2_91A1_x,x)

; z_player_shot_update_one_x = 원본 2:9196 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_update_one_x:
                                    ; 2:9196 exx                                탄 주소(HL)를 보조 레지스터로
    ldy #$0B                        ; 2:9197 dec (ix+00bh)                      +0Bh 수명
    sax
    lda (zIX),y
    dec a
    sta (zIX),y
    sax
    bne *+5                         ; 2:919A jp z,L_9333                        수명이 끝나면 소멸
    jmp z_L_9333
    cmp #$1E                        ; 2:919D cp 01eh                            소멸 대기 중(FFh는 여기서 3Fh)인 탄
    bcc r2_919F_2                   ; 2:919F ret nc                             움직이지 않는다
    rmb0 zXP
    rts
r2_919F_2:
    dec a                           ; 2:91A0 dec a                              표는 타입 1부터
    asl a                           ; 2:91A1 call jump_inline_table             바로 뒤의 표로 분기
    tax
    jmp (t_2_91A1,x)

; ---- screen_pos_align8_scrolled   원본 2:9322  (원본 파일 5322h)
; 화면 좌표를 세로 스크롤을 더한 VRAM 좌표로 바꾸고 8픽셀 칸에 맞춘다.
; 입력, 출력: D = x, E = y. 파괴: A, F.
z_screen_pos_align8_scrolled:
    lda g_vscroll_px                ; 2:9322 ld a,(g_vscroll_px)                세로 스크롤 픽셀값
    clc                             ; 2:9325 add a,e                            화면 y -> VRAM y
    adc zE0
    and #$F8                        ; 2:9326 and 0f8h                           8의 배수로 내림
    sta zE0                         ; 2:9328 ld e,a
    lda zD0                         ; 2:9329 ld a,d
    and #$F8                        ; 2:932A and 0f8h                           x도 8의 배수로
    sta zD0                         ; 2:932C ld d,a
    rts                             ; 2:932D ret

; z_screen_pos_align8_scrolled_x = 원본 2:9322 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_screen_pos_align8_scrolled_x:
    lda g_vscroll_px                ; 2:9322 ld a,(g_vscroll_px)                세로 스크롤 픽셀값
    clc                             ; 2:9325 add a,e                            화면 y -> VRAM y
    adc zE1
    and #$F8                        ; 2:9326 and 0f8h                           8의 배수로 내림
    sta zE1                         ; 2:9328 ld e,a
    lda zD1                         ; 2:9329 ld a,d
    and #$F8                        ; 2:932A and 0f8h                           x도 8의 배수로
    sta zD1                         ; 2:932C ld d,a
    rts                             ; 2:932D ret

; ---- player_shot_expire_if_negative_0a   원본 2:932E  (원본 파일 532Eh)
; 관통 횟수(+0Ah)가 음수면 탄을 없앤다. 호출자가 방금 1을 뺀 값이다. 입력: IX. 파괴: A, F.
z_player_shot_expire_if_negative_0a:
    ldy #$0A                        ; 2:932E ld a,(ix+00ah)                     관통 횟수
    lda (zIX),y
                                    ; 2:9331 or a
    bmi r2_9332                     ; 2:9332 ret p                              0 이상이면 살아 있다
    rts
r2_9332:
    jmp z_L_9333

; z_player_shot_expire_if_negative_0a_x = 원본 2:932E (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_expire_if_negative_0a_x:
    ldy #$0A                        ; 2:932E ld a,(ix+00ah)                     관통 횟수
    lda (zIX),y
                                    ; 2:9331 or a
    bmi r2_9332_2                   ; 2:9332 ret p                              0 이상이면 살아 있다
    rts
r2_9332_2:
    jmp z_L_9333_x

; ---- player_shot_draw_sprite   원본 2:9382  (원본 파일 5382h)
; 탄 하나의 속성(y, x, 패턴)과 색 16줄을 버퍼에 쓴다. 색은 틱마다 두 가지를 번갈아 쓴다.
; 입력: HL = 탄 칸. 파괴: AF, BC, DE, HL, AF'.
z_player_shot_draw_sprite:
    smb4 zL0                        ; 2:9382 set 4,l                            +10h로
    ldx zH0                         ; 2:9384 push hl
    phx
    ldx zL0
    phx
    lda (zHL0)                      ; 2:9385 ld c,(hl)                          +10h: 속성 버퍼 안의 위치 (4바이트 단위)
    sta zC0
    stz zB0                         ; 2:9386 ld b,000h
    ldx #<g_sprite_attrs            ; 2:9388 ld de,g_sprite_attrs               스프라이트 속성 버퍼
    stx zE0
    ldx #>g_sprite_attrs
    stx zD0
    ldx zL0                         ; 2:938B ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    clc                             ; 2:938C add hl,bc                          속성 버퍼의 항목 주소
    lda zL0
    adc zC0
    sta zL0
    lda zH0
    adc zB0
    sta zH0
    ldx zL0                         ; 2:938D ex de,hl
    ldy zE0
    stx zE0
    sty zL0
    ldx zH0
    ldy zD0
    stx zD0
    sty zH0
    inc zL0                         ; 2:938E inc l
    lda (zHL0)                      ; 2:938F ld a,(hl)                          +11h 패턴 번호
    rmb4 zL0                        ; 2:9390 res 4,l                            +1로 되돌아감
    inc zL0                         ; 2:9392 inc l                              +3 = y로
    inc zL0                         ; 2:9393 inc l
    sta zA2                         ; 2:9394 ex af,af'                          패턴 번호를 A'에
    lda (zHL0)                      ; 2:9395 ld a,(hl)                          탄의 y
    clc                             ; 2:9396 add a,0f8h                         y - 8: 16x16 그림의 가운데 맞춤
    adc #$F8
    sta zC0                         ; 2:9398 ld c,a
    inc zL0                         ; 2:9399 inc l                              +5 = x로
    inc zL0                         ; 2:939A inc l
    lda (zHL0)                      ; 2:939B ld a,(hl)                          탄의 x
    clc                             ; 2:939C add a,0f8h                         x도 8을 뺀다
    adc #$F8
    sta zB0                         ; 2:939E ld b,a
    ldx zA2                         ; 2:939F ex af,af'
    sta zA2
    txa
    ldx zE0                         ; 2:93A0 ex de,hl
    stx zL0
    ldx zD0
    stx zH0
    sax                             ; 2:93A1 ld (hl),c                          버퍼에 Y
    lda zC0
    sta (zHL0)
    sax
    inc zL0                         ; 2:93A2 inc l
    sax                             ; 2:93A3 ld (hl),b                          버퍼에 X
    lda zB0
    sta (zHL0)
    sax
    inc zL0                         ; 2:93A4 inc l
    sta (zHL0)                      ; 2:93A5 ld (hl),a                          패턴
    plx                             ; 2:93A6 pop hl                             다시 +10h
    stx zL0
    plx
    stx zH0
    lda (zHL0)                      ; 2:93A7 ld b,(hl)                          속성 버퍼 안의 위치
    sta zB0
    inc zL0                         ; 2:93A8 inc l                              +12h로
    inc zL0                         ; 2:93A9 inc l
    lda g_play_frame_counter        ; 2:93AA ld a,(g_play_frame_counter)
    lsr a                           ; 2:93AD rrca                               플레이 틱의 bit0
    bcs z_L_93B1                    ; 2:93AE jr c,L_93B1                        홀수 틱: +12h의 색
    inc zL0                         ; 2:93B0 inc l                              짝수 틱: +13h의 색
z_L_93B1:
    lda (zHL0)                      ; 2:93B1 ld c,(hl)                          이번 틱의 색
    sta zC0
; [이식] 플레이어 탄의 색. 한 장에 한 바이트만 넣는다.
;        원본 2:93B2~93C1: ld a,b / add a,a / add a,a / ld e,a / ld d,000h / ld hl,g_sprite_colors … 모두 11개
    lda zB0                         ; 2:93B2 ld a,b
    lsr a                           ; 2:93B2 rrca
    lsr a                           ; 2:93B2 rrca
    and #$3F                        ; 2:93B2 and 03fh
    ora #$80                        ; 2:93B2 or 080h
    sta zL0                         ; 2:93B2 ld l,a
    ldx #>g_sprite_attrs            ; 2:93B2 ld h,hi(0E600h)
    stx zH0
    lda zC0                         ; 2:93B2 ld (hl),c
    sta (zHL0)
    rts                             ; 2:93C2 ret

; z_player_shot_draw_sprite_x = 원본 2:9382 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_draw_sprite_x:
    smb4 zL1                        ; 2:9382 set 4,l                            +10h로
    ldx zH1                         ; 2:9384 push hl
    phx
    ldx zL1
    phx
    lda (zHL1)                      ; 2:9385 ld c,(hl)                          +10h: 속성 버퍼 안의 위치 (4바이트 단위)
    sta zC1
    stz zB1                         ; 2:9386 ld b,000h
    ldx #<g_sprite_attrs            ; 2:9388 ld de,g_sprite_attrs               스프라이트 속성 버퍼
    stx zE1
    ldx #>g_sprite_attrs
    stx zD1
    ldx zL1                         ; 2:938B ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    clc                             ; 2:938C add hl,bc                          속성 버퍼의 항목 주소
    lda zL1
    adc zC1
    sta zL1
    lda zH1
    adc zB1
    sta zH1
    ldx zL1                         ; 2:938D ex de,hl
    ldy zE1
    stx zE1
    sty zL1
    ldx zH1
    ldy zD1
    stx zD1
    sty zH1
    inc zL1                         ; 2:938E inc l
    lda (zHL1)                      ; 2:938F ld a,(hl)                          +11h 패턴 번호
    rmb4 zL1                        ; 2:9390 res 4,l                            +1로 되돌아감
    inc zL1                         ; 2:9392 inc l                              +3 = y로
    inc zL1                         ; 2:9393 inc l
    sta zA2                         ; 2:9394 ex af,af'                          패턴 번호를 A'에
    lda (zHL1)                      ; 2:9395 ld a,(hl)                          탄의 y
    clc                             ; 2:9396 add a,0f8h                         y - 8: 16x16 그림의 가운데 맞춤
    adc #$F8
    sta zC1                         ; 2:9398 ld c,a
    inc zL1                         ; 2:9399 inc l                              +5 = x로
    inc zL1                         ; 2:939A inc l
    lda (zHL1)                      ; 2:939B ld a,(hl)                          탄의 x
    clc                             ; 2:939C add a,0f8h                         x도 8을 뺀다
    adc #$F8
    sta zB1                         ; 2:939E ld b,a
    ldx zA2                         ; 2:939F ex af,af'
    sta zA2
    txa
    ldx zE1                         ; 2:93A0 ex de,hl
    stx zL1
    ldx zD1
    stx zH1
    sax                             ; 2:93A1 ld (hl),c                          버퍼에 Y
    lda zC1
    sta (zHL1)
    sax
    inc zL1                         ; 2:93A2 inc l
    sax                             ; 2:93A3 ld (hl),b                          버퍼에 X
    lda zB1
    sta (zHL1)
    sax
    inc zL1                         ; 2:93A4 inc l
    sta (zHL1)                      ; 2:93A5 ld (hl),a                          패턴
    plx                             ; 2:93A6 pop hl                             다시 +10h
    stx zL1
    plx
    stx zH1
    lda (zHL1)                      ; 2:93A7 ld b,(hl)                          속성 버퍼 안의 위치
    sta zB1
    inc zL1                         ; 2:93A8 inc l                              +12h로
    inc zL1                         ; 2:93A9 inc l
    lda g_play_frame_counter        ; 2:93AA ld a,(g_play_frame_counter)
    lsr a                           ; 2:93AD rrca                               플레이 틱의 bit0
    bcs z_L_93B1_x                  ; 2:93AE jr c,L_93B1                        홀수 틱: +12h의 색
    inc zL1                         ; 2:93B0 inc l                              짝수 틱: +13h의 색

; z_L_93B1_x = 원본 2:93B1 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_L_93B1_x:
    lda (zHL1)                      ; 2:93B1 ld c,(hl)                          이번 틱의 색
    sta zC1
; [이식] 플레이어 탄의 색. 한 장에 한 바이트만 넣는다.
;        원본 2:93B2~93C1: ld a,b / add a,a / add a,a / ld e,a / ld d,000h / ld hl,g_sprite_colors … 모두 11개
    lda zB1                         ; 2:93B2 ld a,b
    lsr a                           ; 2:93B2 rrca
    lsr a                           ; 2:93B2 rrca
    and #$3F                        ; 2:93B2 and 03fh
    ora #$80                        ; 2:93B2 or 080h
    sta zL1                         ; 2:93B2 ld l,a
    ldx #>g_sprite_attrs            ; 2:93B2 ld h,hi(0E600h)
    stx zH1
    lda zC1                         ; 2:93B2 ld (hl),c
    sta (zHL1)
    rts                             ; 2:93C2 ret

; ---- player_shot_release   원본 2:93C3  (원본 파일 53C3h)
; 탄 칸을 비운다: 빈 칸 수를 늘리고, 타입을 0으로, y를 화면 밖(E5h)으로 한다.
; 입력: HL = 탄 칸(보존). 파괴: AF.
z_player_shot_release:
    lda g_bullet_slots_free         ; 2:93C3 ld a,(g_bullet_slots_free)
    inc a                           ; 2:93C6 inc a                              빈 칸 수 + 1
    sta g_bullet_slots_free         ; 2:93C7 ld (g_bullet_slots_free),a
    cla                             ; 2:93CA xor a
    sta (zHL0)                      ; 2:93CB ld (hl),a                          타입 0 = 빈 칸
    inc zL0                         ; 2:93CC inc l                              +3 = y로
    inc zL0                         ; 2:93CD inc l
    inc zL0                         ; 2:93CE inc l
    lda #$E5                        ; 2:93CF ld a,0e5h                          8을 뺀 DDh가 스프라이트 y가 되어 화면 밖
    sta (zHL0)                      ; 2:93D1 ld (hl),a
    dec zL0                         ; 2:93D2 dec l                              HL을 칸의 처음으로
    dec zL0                         ; 2:93D3 dec l
    dec zL0                         ; 2:93D4 dec l
    rts                             ; 2:93D5 ret

; z_player_shot_release_x = 원본 2:93C3 (보조 레지스터 묶음에서 부르는 사본. 설명은 본판을 볼 것)
z_player_shot_release_x:
    lda g_bullet_slots_free         ; 2:93C3 ld a,(g_bullet_slots_free)
    inc a                           ; 2:93C6 inc a                              빈 칸 수 + 1
    sta g_bullet_slots_free         ; 2:93C7 ld (g_bullet_slots_free),a
    cla                             ; 2:93CA xor a
    sta (zHL1)                      ; 2:93CB ld (hl),a                          타입 0 = 빈 칸
    inc zL1                         ; 2:93CC inc l                              +3 = y로
    inc zL1                         ; 2:93CD inc l
    inc zL1                         ; 2:93CE inc l
    lda #$E5                        ; 2:93CF ld a,0e5h                          8을 뺀 DDh가 스프라이트 y가 되어 화면 밖
    sta (zHL1)                      ; 2:93D1 ld (hl),a
    dec zL1                         ; 2:93D2 dec l                              HL을 칸의 처음으로
    dec zL1                         ; 2:93D3 dec l
    dec zL1                         ; 2:93D4 dec l
    rts                             ; 2:93D5 ret

; ---- obj_b_face_player_within_80   원본 2:9624  (원본 파일 5624h)
; 플레이어가 가까운지 본다. 출력: carry = 거리(|dx|+|dy|)가 80h 미만. 파괴: A, DE
z_obj_b_face_player_within_80:
    jsr z_obj_b_get_pos_de          ; 2:9624 call obj_b_get_pos_de              얼굴의 위치 (D = X, E = Y)
    jsr z_player_manhattan_distance ; 2:9627 call player_manhattan_distance     A = |dx|+|dy| (넘치면 FFh)
    cmp #$80                        ; 2:962A cp 080h
    bcs n2_962Ca                    ; 2:962C ret
    sec
    bra n2_962Cb
n2_962Ca: clc
n2_962Cb:
    rts

; ---- obj_b_face_take_damage   원본 2:967A  (원본 파일 567Ah)
; 얼굴의 피해 처리. HP(+43h)에서 피해를 빼고, 음수가 되면 다음 상태로 보낸다. 파괴: AF, BC, DE, HL
; 닿은 플레이어의 HP도 1 줄어든다. 피해는 무기 0~4, 6이 1이다.
; 무기 5(판정 비트 3)는 피해가 8이 된다: 62D4h가 여기서 넣은 L = 1을 판정 비트로 덮어쓰기 때문이다.
z_obj_b_face_take_damage:
    ldx #<$0101                     ; 2:967A ld de,00101h                       D, E: 판정 bit0, bit1일 때의 피해 1
    stx zE0
    ldx #>$0101
    stx zD0
    stz zH0                         ; 2:967D ld hl,00001h                       H: 접촉일 때의 피해 0. L은 호출된 쪽이 덮어씀
    ldy #$55                        ; 2:9680 ld a,(ix+055h)                     +55h: 판정 결과
    lda (zIX),y
    jsr z_objB_touch_damage_player  ; 2:9683 call objB_touch_damage_player      A = 피해. 접촉이면 g_player_hp - 1
    eor #$FF                        ; 2:9686 neg                                HP에서 빼려고 부호를 바꿈
    inc a
    ldy #$43                        ; 2:9688 add a,(ix+043h)
    clc
    adc (zIX),y
    sta (zIX),y                     ; 2:968B ld (ix+043h),a
    bmi r2_968E                     ; 2:968E ret p                              0 이상이면 아직 살아 있음 (HP 3이면 피해 4에서 파괴)
    rts
r2_968E:
    ldy #$01                        ; 2:968F inc (ix+001h)                      상태 2로
    lda (zIX),y
    inc a
    sta (zIX),y
    ldy #$46                        ; 2:9692 ld (ix+046h),010h                  +46h = 부품 3만 요청: 자리의 지형을 다시 타일 0으로
    lda #$10
    sta (zIX),y
    rts                             ; 2:9696 ret

; ---- test_bit_by_stage_number   원본 2:971C  (원본 파일 571Ch)
; HL이 가리키는 바이트에서 현재 스테이지의 비트를 읽는다. 출력: carry = bit(g_stage-1). 파괴: A, B
z_test_bit_by_stage_number:
    lda g_stage                     ; 2:971C ld a,(g_stage)                     스테이지 번호 1~6
    sta zB0                         ; 2:971F ld b,a
    lda (zHL0)                      ; 2:9720 ld a,(hl)
z_L_9721:
    lsr a                           ; 2:9721 rrca                               스테이지 번호만큼 오른쪽으로 회전
    bcc m2_9721
    ora #$80
m2_9721:
    dec zB0                         ; 2:9722 djnz L_9721
    bne z_L_9721
    rts                             ; 2:9724 ret

; ---- objB_face_despawn_if_near_at_start   원본 2:9725  (원본 파일 5725h)
; 플레이어와의 거리가 30h 미만이면 얼굴을 해제한다. 지역 시작 직후 2틱 동안만 불린다. 파괴: AF, BC, DE, HL
z_objB_face_despawn_if_near_at_start:
    jsr z_obj_b_get_pos_de          ; 2:9725 call obj_b_get_pos_de              얼굴의 위치 (D = X, E = Y)
    jsr z_player_manhattan_distance ; 2:9728 call player_manhattan_distance
    cmp #$30                        ; 2:972B cp 030h                            거리 30h
    bcc r2_972D                     ; 2:972D ret nc
    rts
r2_972D:
    jmp z_obj_b_free                ; 2:972E jp obj_b_free                      객체 B 해제

; ---- objB_despawn_if_near_at_start   원본 2:97C1  (원본 파일 57C1h)
; 플레이어와의 거리가 40h 미만이면 가면을 해제한다. 지역 시작 직후 2틱 동안만 불린다. 파괴: AF, BC, DE, HL
z_objB_despawn_if_near_at_start:
    jsr z_obj_b_get_pos_de          ; 2:97C1 call obj_b_get_pos_de              가면의 위치 (D = X, E = Y)
    jsr z_player_manhattan_distance ; 2:97C4 call player_manhattan_distance
    cmp #$40                        ; 2:97C7 cp 040h                            거리 40h
    bcc r2_97C9                     ; 2:97C9 ret nc
    rts
r2_97C9:
    jmp z_obj_b_free                ; 2:97CA jp obj_b_free                      객체 B 해제

; ---- obj_b_mask_player_within_60   원본 2:97F2  (원본 파일 57F2h)
; 플레이어가 가까운지 본다. 출력: carry = 거리(|dx|+|dy|)가 60h 미만. 파괴: A, DE
z_obj_b_mask_player_within_60:
    jsr z_obj_b_get_pos_de          ; 2:97F2 call obj_b_get_pos_de              가면의 위치 (D = X, E = Y)
    jsr z_player_manhattan_distance ; 2:97F5 call player_manhattan_distance     A = |dx|+|dy| (넘치면 FFh)
    cmp #$60                        ; 2:97F8 cp 060h
    bcs n2_97FAa                    ; 2:97FA ret
    sec
    bra n2_97FAb
n2_97FAa: clc
n2_97FAb:
    rts

; ---- objB_mask_eyes_track   원본 2:97FB  (원본 파일 57FBh)
; 가면의 눈동자 그림을 플레이어 쪽으로 바꾼다. 부품 1의 원본 X: 00h 가운데, 10h 왼쪽, 20h 오른쪽.
; 거리 60h 밖이면 왼쪽이나 오른쪽, 안이면 가운데. 28h보다 가까우면 네 번에 한 번씩은 왼쪽, 오른쪽을 본다.
z_objB_mask_eyes_track:
    lda g_play_frame_counter        ; 2:97FB ld a,(g_play_frame_counter)        플레이 프레임 카운터
    and #$0F                        ; 2:97FE and 00fh
    ldy #$40                        ; 2:9800 cp (ix+040h)                       +40h: 갱신 루프의 남은 칸 수 (칸마다 다른 틱에 처리)
    cmp (zIX),y
    beq r2_9803                     ; 2:9803 ret nz
    bcs n2_9803a
    sec
    bra n2_9803b
n2_9803a: clc
n2_9803b:
    rts
r2_9803:
    ldy #$28                        ; 2:9804 set 7,(ix+028h)                    +28h bit7: 부품 1(눈동자)을 다시 그림
    lda (zIX),y
    ora #$80
    sta (zIX),y
    jsr z_obj_b_get_pos_de          ; 2:9808 call obj_b_get_pos_de
    jsr z_player_manhattan_distance ; 2:980B call player_manhattan_distance     D = |dx|, E = |dy|, A = 합
    cmp #$60                        ; 2:980E cp 060h
    bcc z_L_9824                    ; 2:9810 jr c,L_9824                        가까우면 따로 처리
    lda g_player_x                  ; 2:9812 ld a,(g_player_x)
    ldy #$05                        ; 2:9815 sub (ix+005h)                      플레이어 X - 가면 X
    sec
    sbc (zIX),y
    bcs j2_9818                     ; 2:9818 jr c,L_981F                        음수면 플레이어가 왼쪽
    sec
    bra z_L_981F
j2_9818:
    clc

; 오른쪽을 보는 그림.
z_L_981A:
    ldy #$2E                        ; 2:981A ld (ix+02eh),020h                  +2Eh: 부품 1의 원본 X
    lda #$20
    sta (zIX),y
    rts                             ; 2:981E ret

; 왼쪽을 보는 그림.
z_L_981F:
    ldy #$2E                        ; 2:981F ld (ix+02eh),010h                  +2Eh: 부품 1의 원본 X
    lda #$10
    sta (zIX),y
    rts                             ; 2:9823 ret

; 가까이 있을 때: 기본은 가운데, 거리 28h 미만이면 R 레지스터로 방향을 섞는다.
z_L_9824:
    ldy #$2E                        ; 2:9824 ld (ix+02eh),000h                  가운데를 보는 그림
    cla
    sta (zIX),y
    lda zD0                         ; 2:9828 ld a,d                             |dx|+|dy| (위에서 60h 미만임을 확인함)
    clc                             ; 2:9829 add a,e
    adc zE0
    cmp #$28                        ; 2:982A cp 028h
    bcc r2_982C                     ; 2:982C ret nc                             28h 이상이면 가운데 그대로
    clc
    rts
r2_982C:
    jsr r_reg                       ; 2:982D ld a,r                             R 레지스터를 간단한 난수로 씀
    lsr a                           ; 2:982F rrca
    bcc m2_982F
    ora #$80
m2_982F:
    bcc r2_9830                     ; 2:9830 ret c                              절반은 가운데 그대로
    sec
    rts
r2_9830:
    lsr a                           ; 2:9831 rrca
    bcc j2_9832                     ; 2:9832 jr c,L_981F                        1/4은 왼쪽
    sec
    bra z_L_981F
j2_9832:
    clc                             ; 2:9834 jr L_981A                          1/4은 오른쪽
    bra z_L_981A
