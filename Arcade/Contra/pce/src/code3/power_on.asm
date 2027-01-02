; CODE3: 아케이드 코드 b0:644C - b0:6527 를 옮긴 것(원본: src/main/power_on.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

c0_644C:
        ; b0:644C LDX #snd_queue ; 사운드 큐 비움
        ldx #<(snd_queue)
        stx z:rX
        ldx #>(snd_queue)
        stx z:rX+1
        ; b0:644F STX <snd_q_read
        ldx z:rX
        stx a:snd_q_read+1
        ldx z:rX+1
        stx a:snd_q_read
        ; b0:6451 STX <snd_q_write
        ldx z:rX
        stx a:snd_q_write+1
        ldx z:rX+1
        stx a:snd_q_write
        ; b0:6453 LDX #cmd_queue ; 명령 큐 비움
        ldx #<(cmd_queue)
        stx z:rX
        ldx #>(cmd_queue)
        stx z:rX+1
        ; b0:6456 STX <cmd_q_read
        ldx z:rX
        stx a:cmd_q_read+1
        ldx z:rX+1
        stx a:cmd_q_read
        ; b0:6458 STX <cmd_q_write
        ldx z:rX
        stx a:cmd_q_write+1
        ldx z:rX+1
        stx a:cmd_q_write
        ; b0:645A LDD #$FFFF ; 워드의 b7이 1 = 빈 항목
        ldx #$FF
        stx z:rB
        lda #$FF
b0_loc_645D:
        ; b0:645D STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L1_
        inc z:rX+1
L1_:
        inc z:rX
        bne L2_
        inc z:rX+1
L2_:
        ; b0:645F STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L3_
        inc z:rX+1
L3_:
        inc z:rX
        bne L4_
        inc z:rX+1
L4_:
        ; b0:6461 CMPX #$11AF ; 큐 전체, $1170-$11AF
        ldx z:rX+1
        cpx #$11
        bne L5_
        ldx z:rX
        cpx #$AF
L5_:
        ; b0:6464 BLS b0_loc_645D
        bcc b0_loc_645D
        beq b0_loc_645D

; 기본 최고 점수표
        ; b0:6466 LDU #default_rank_table ; 기본값
        ldx #<(default_rank_table)
        stx z:rU
        ldx #>(default_rank_table)
        stx z:rU+1
        ; b0:6469 LDX #rank_table
        ldx #<(rank_table)
        stx z:rX
        ldx #>(rank_table)
        stx z:rX+1
        ; b0:646C LDB #$08 ; 기록 8개
        ldx #$08
        stx z:rB
        ; b0:646E STB ,-S
        ldx z:rB
        phx
        ; b0:6470 LEAY ,U ; 최고 점수용으로 시작 주소 보존
        ldx z:rU
        stx z:rY
        ldx z:rU+1
        stx z:rY+1
b0_loc_6472:
        ; b0:6472 LDB #$08 ; 각 8바이트
        ldx #$08
        stx z:rB
b0_loc_6474:
        ; b0:6474 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L6_
        inc z:rY+1
L6_:
        ; b0:6476 STA ,X+
        sta (rX)
        inc z:rX
        bne L7_
        inc z:rX+1
L7_:
        ; b0:6478 DECB
        dec z:rB
        ; b0:6479 BNE b0_loc_6474
        bne b0_loc_6474
        ; b0:647B DEC ,S ; 다음 기록
        tsx
        dec a:$2101+0,x
        ; b0:647D BNE b0_loc_6472
        bne b0_loc_6472
        ; b0:647F LEAS <<1,S
        plx
        ; b0:6481 LDX <<4,U ; 첫 기록의 점수
        ldy #4
        lda (rU),y
        sta z:rX+1
        iny
        lda (rU),y
        sta z:rX
        ; b0:6483 LDD <<6,U
        ldy #7
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b0:6485 STX high_score ; 화면에 표시할 최고 점수이기도 하다
        ldx z:rX
        stx a:high_score+1
        ldx z:rX+1
        stx a:high_score
        ; b0:6488 STD high_score_lo
        sta a:high_score_lo
        ldx z:rB
        stx a:high_score_lo+1
        ; b0:648B CLRB  ; 사운드 0 = 무음
        stz z:rB
        ; b0:648C STB >IO_SOUNDLATCH
        jsr snd_cmdB
        ; b0:648F STB >IO_SOUND_IRQ ; 사운드 CPU에 알린다

; DIP 스위치를 읽는다; 반전하므로 1 = 스위치 닫힘
        ; b0:6492 LDA >IO_DSW1 ; 코인 설정
        lda a:io_dsw1
        ; b0:6495 COMA
        eor #$FF
        ; b0:6496 STA <dsw1_inv
        sta z:dsw1_inv
        ; b0:6498 LDA >IO_DSW2 ; 목숨, 보너스, 난이도, 데모 소리
        lda a:io_dsw2
        ; b0:649B COMA
        eor #$FF
        ; b0:649C STA <dsw2_inv
        sta z:dsw2_inv
        ; b0:649E LDA >IO_DSW3 ; 반전, 서비스 모드, 소리
        lda a:io_dsw3
        ; b0:64A1 COMA
        eor #$FF
        ; b0:64A2 STA <dsw3_inv
        sta z:dsw3_inv
        ; b0:64A4 CLRB  ; 무료 플레이 아님
        stz z:rB
        ; b0:64A5 LDA <dsw1_inv
        lda z:dsw1_inv
        ; b0:64A7 ANDA #$0F ; 코인 투입구 1
        and #$0F
        ; b0:64A9 CMPA #$0F ; 네 개 모두 닫힘 = 무료 플레이
        cmp #$0F
        ; b0:64AB BNE b0_loc_64AE
        bne b0_loc_64AE
        ; b0:64AD INCB
        inc z:rB
b0_loc_64AE:
        ; b0:64AE STB <free_play
        ldx z:rB
        stx z:free_play
        ; b0:64B0 LSLA  ; 항목당 2바이트
        asl a
        ; b0:64B1 LDX #coin1_rate_table
        ldx #<(coin1_rate_table)
        stx z:rX
        ldx #>(coin1_rate_table)
        stx z:rX+1
        ; b0:64B4 LDD A,X
        tay
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; b0:64B6 STD <coin1_rate ; 코인과 크레디트
        sta a:coin1_rate
        ldx z:rB
        stx a:coin1_rate+1
        ; b0:64B8 LDA <dsw1_inv
        lda z:dsw1_inv
        ; b0:64BA ANDA #$F0 ; 코인 투입구 2는 상위 니블
        and #$F0
        ; b0:64BC LSRA  ; 니블 * 2
        lsr a
        ; b0:64BD LSRA
        lsr a
        ; b0:64BE LSRA
        lsr a
        ; b0:64BF LDX #coin2_rate_table
        ldx #<(coin2_rate_table)
        stx z:rX
        ldx #>(coin2_rate_table)
        stx z:rX+1
        ; b0:64C2 LDD A,X
        tay
        lda (rX),y
        tax
        iny
        lda (rX),y
        sta z:rB
        txa
        ; b0:64C4 STD <coin2_rate ; 코인과 크레디트
        sta a:coin2_rate
        ldx z:rB
        stx a:coin2_rate+1
        ; b0:64C6 BSR read_lives_switch ; DSW2 b0-1
        jsr read_lives_switch
        ; b0:64C8 CLRB
        stz z:rB
        ; b0:64C9 LDA <dsw2_inv
        lda z:dsw2_inv
        ; b0:64CB BITA #$04 ; 캐비닛 스위치
        bit #$04
        ; b0:64CD BNE b0_loc_64D1
        bne b0_loc_64D1
        ; b0:64CF LDB #$01 ; 열림
        ldx #$01
        stx z:rB
b0_loc_64D1:
        ; b0:64D1 STB <cabinet_flag ; 읽는 곳 없음
        ldx z:rB
        stx z:cabinet_flag
        ; b0:64D3 LDB <dsw2_inv
        ldx z:dsw2_inv
        stx z:rB
        ; b0:64D5 ANDB #$18 ; 보너스 목숨 설정 n * 8
        lda z:rB
        and #$18
        sta z:rB
        ; b0:64D7 LSRB  ; 4n
        lsr z:rB
        ; b0:64D8 PSHS B
        ldx z:rB
        phx
        ; b0:64DA LSRB  ; 2n
        lsr z:rB
        ; b0:64DB PSHS B
        ldx z:rB
        phx
        ; b0:64DD LSRB  ; n
        lsr z:rB
        ; b0:64DE ADDB ,S+ ; 합계 7n
        plx
        stx z:rT
        lda z:rB
        clc
        adc z:rT
        sta z:rB
        ; b0:64E0 ADDB ,S+
        plx
        stx z:rT
        lda z:rB
        clc
        adc z:rT
        sta z:rB
        ; b0:64E2 LDX #bonus_life_table ; 설정당 7바이트
        ldx #<(bonus_life_table)
        stx z:rX
        ldx #>(bonus_life_table)
        stx z:rX+1
        ; b0:64E5 LEAX B,X
        lda z:rB
        clx
        tay
        bpl L8_
        dex
L8_:
        clc
        adc z:rX
        sta z:rX
        txa
        adc z:rX+1
        sta z:rX+1
        ; b0:64E7 LDA ,X+
        lda (rX)
        inc z:rX
        bne L9_
        inc z:rX+1
L9_:
        ; b0:64E9 STA <bonus_repeat ; 반복 보너스인가 한 번뿐인가
        sta z:bonus_repeat
        ; b0:64EB LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L10_
        inc z:rX+1
L10_:
        inc z:rX
        bne L11_
        inc z:rX+1
L11_:
        ; b0:64ED STD <first_bonus ; 첫 보너스 목숨의 점수
        sta z:first_bonus
        ldx z:rB
        stx z:first_bonus+1
        ; b0:64EF LDB ,X+
        lda (rX)
        sta z:rB
        inc z:rX
        bne L12_
        inc z:rX+1
L12_:
        ; b0:64F1 STB <first_bonus_lo ; 그 셋째 바이트
        ldx z:rB
        stx z:first_bonus_lo
        ; b0:64F3 LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L13_
        inc z:rX+1
L13_:
        inc z:rX
        bne L14_
        inc z:rX+1
L14_:
        ; b0:64F5 STD <bonus_interval ; 이후 보너스의 간격
        sta z:bonus_interval
        ldx z:rB
        stx z:bonus_interval+1
        ; b0:64F7 LDB ,X+
        lda (rX)
        sta z:rB
        inc z:rX
        bne L15_
        inc z:rX+1
L15_:
        ; b0:64F9 STB <bonus_interval_lo
        ldx z:rB
        stx z:bonus_interval_lo
        ; b0:64FB BSR read_difficulty_switch ; DSW2 b5-6
        jsr read_difficulty_switch
        ; b0:64FD LDB <dsw2_inv
        ldx z:dsw2_inv
        stx z:rB
        ; b0:64FF ANDB #$80 ; 데모 소리, 1 = 켬
        lda z:rB
        and #$80
        sta z:rB
        ; b0:6501 SEX  ; A = FF 또는 0
        cla
        ldx z:rB
        bpl L16_
        lda #$FF
L16_:
        ; b0:6502 STA <demo_sound_on
        sta z:demo_sound_on
        ; b0:6504 CLRB
        stz z:rB
        clc
        ; b0:6505 STB >K1_CTRL0 ; B = 0
        ; b0:6508 STB >IO_COIN_COUNTER
        ; b0:650B STB <shadow_coin
        ldx z:rB
        stx z:shadow_coin
        ; b0:650D LDA #$B6 ; 스프라이트 버퍼 0 등, 시작 때와 같음; 첫 전환은 인터럽트가 한다
        lda #$B6
        ; b0:650F STA <shadow_ctrl3
        sta z:shadow_ctrl3
        ; b0:6511 LDA #$E4 ; 타일 뱅크 속성 비트
        lda #$E4
        ; b0:6513 STA <shadow_ctrl5
        sta z:shadow_ctrl5
        ; b0:6515 LDA #$00 ; 팔레트 뱅크 0
        lda #$00
        ; b0:6517 STA <shadow_k1_ctrl6
        sta z:shadow_k1_ctrl6
        ; b0:6519 LDA #$10 ; 팔레트 뱅크 1
        lda #$10
        ; b0:651B STA <shadow_k2_ctrl6
        sta z:shadow_k2_ctrl6
        ; b0:651D LDA <dsw3_inv
        lda z:dsw3_inv
        ; b0:651F BITA #$04 ; 서비스 모드 스위치
        bit #$04
        ; b0:6521 BEQ b0_loc_6527
        beq main_start
        ; b0:6523 LDA #$03 ; 3 = 어트랙트 대신 서비스 모드
        lda #$03
        ; b0:6525 STA <main_mode
        sta a:main_mode
b0_loc_6527:
        ; b0:6527 JMP main_start ; 메인 루프: 소리를 시작하고 인터럽트를 켠다
        bra main_start
