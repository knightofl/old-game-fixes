; CODE5: 아케이드 코드 AF80 - B113 를 옮긴 것(원본: src/main/foes_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

foe14_drive:
        ; AF80 JSR obj_animate
        jsr far_s_obj_animate
        ; AF83 LDA <<-$0C,X ; 이전 x, 움직인 거리를 알기 위해
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; AF85 STA <tmp56
        sta z:tmp56
        ; AF87 JSR obj_move
        jsr far_s_obj_move
        ; AF8A BSR foe14_bob ; 흔들림; tmp56 = 움직인 픽셀
        jsr foe14_bob
        ; AF8C BRA loc_AFB9
        bra loc_AFB9

; tmp56 = 이번 프레임의 x 이동; 흔들림: 3프레임 동안 1픽셀 위, 다시 16 프레임 동안 아래
foe14_bob:
        ; AF8E LDA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; AF90 SUBA <tmp56 ; 새 x - 이전 x
        sec
        sbc z:tmp56
        ; AF92 STA <tmp56
        sta z:tmp56
        ; AF94 LDA <$16,X ; 단계
        ldy #22
        lda (rX),y
        ; AF97 BNE loc_AFA9
        bne loc_AFA9
        ; AF99 DEC <$17,X ; 단계 0: 남은 프레임
        ldy #23
        lda (rX),y
        dec a
        sta (rX),y
        ; AF9C BNE loc_AFB8
        bne loc_AFB8
        ; AF9E DEC <<-$0A,X ; 1픽셀 위로
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        dec a
        sta (rP)
        ; AFA0 LDA #$03 ; 3 프레임 동안
        lda #$03
        ; AFA2 STA <$17,X
        ldy #23
        sta (rX),y
        ; AFA5 INC <$16,X
        ldy #22
        lda (rX),y
        inc a
        sta (rX),y
        ; AFA8 RTS
        rts
loc_AFA9:
        ; AFA9 DEC <$17,X ; 국면 1
        ldy #23
        lda (rX),y
        dec a
        sta (rX),y
        ; AFAC BNE loc_AFB8
        bne loc_AFB8
        ; AFAE INC <<-$0A,X ; 1픽셀 아래로
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; AFB0 LDA #$10 ; 16 프레임 동안
        lda #$10
        ; AFB2 STA <$17,X
        ldy #23
        sta (rX),y
        ; AFB5 DEC <$16,X
        ldy #22
        lda (rX),y
        dec a
        sta (rX),y
loc_AFB8:
        ; AFB8 RTS
        rts
loc_AFB9:
        ; AFB9 LDU #p1_rec ; 두 플레이어 모두
        ldx #<(p1_rec)
        stx z:rU
        ldx #>(p1_rec)
        stx z:rU+1
        ; AFBC BSR foe14_carry_player
        jsr foe14_carry_player
        ; AFBE LDU #p2_rec
        ldx #<(p2_rec)
        stx z:rU
        ldx #>(p2_rec)
        stx z:rU+1

; 플레이어 U를 발판 X 위에 서게 한다. 플레이어의 +$1F = 실려 가는 동안 1, +$4E = 발판. tmp56 = x 이동
foe14_carry_player:
        ; AFC1 LDA <<-$10,U ; 플레이어가 게임 중인가?
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; AFC3 BEQ loc_B00B
        bne *+5
        jmp loc_B00B
        ; AFC5 LDA ,U ; y 속도의 상위 바이트
        lda (rU)
        ; AFC7 BMI loc_B00B ; 상승 중: 점프
        bpl *+5
        jmp loc_B00B
        ; AFC9 LDA <$1F,U ; 이미 발판 위인가?
        ldy #31
        lda (rU),y
        ; AFCC BNE loc_B00C
        beq *+5
        jmp loc_B00C
loc_AFCE:
        ; AFCE LDB <<-$0C,X ; 발판의 가운데
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; AFD0 ADDB #$18
        lda z:rB
        clc
        adc #$18
        sta z:rB
        ; AFD2 STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; AFD4 LDA <<-$0C,U ; 플레이어의 가운데
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        lda (rP)
        ; AFD6 ADDA #$10
        clc
        adc #$10
        ; AFD8 SUBA <tmp54
        sec
        sbc z:tmp54
        ; AFDA ADDA #$1C ; 28 픽셀 이내
        clc
        adc #$1C
        ; AFDC CMPA #$39
        cmp #$39
        ; AFDE BHI loc_B007
        beq L366_
        bcc *+5
        jmp loc_B007
L366_:
        ; AFE0 LDB <<-$0A,X ; 윗면의 높이
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        sta z:rB
        ; AFE2 ADDB #$03
        lda z:rB
        clc
        adc #$03
        sta z:rB
        ; AFE4 STB <tmp54
        ldx z:rB
        stx z:tmp54
        ; AFE6 LDA <<-$0A,U ; 플레이어의 발
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; AFE8 ADDA #$1F
        clc
        adc #$1F
        ; AFEA SUBA <tmp54
        sec
        sbc z:tmp54
        ; AFEC ADDA #$03 ; -3 ~ +4 픽셀
        clc
        adc #$03
        ; AFEE CMPA #$07
        cmp #$07
        ; AFF0 BHI loc_B007
        beq L367_
        bcs loc_B007
L367_:
        ; AFF2 STX <$4E,U ; 발판을 기억
        lda z:rX+1
        ldy #78
        sta (rU),y
        lda z:rX
        iny
        sta (rU),y
        ; AFF5 LDA <tmp56 ; 플레이어를 함께 옮긴다
        lda z:tmp56
        ; AFF7 ADDA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; AFF9 STA <<-$0C,U
        tax
        clc
        lda z:rU
        adc #<(-12)
        sta z:rP
        lda z:rU+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; AFFB LDA <<-$0A,X ; 발을 윗면에 정확히 맞춘다
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; AFFD SUBA #$1D
        sec
        sbc #$1D
        ; AFFF STA <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        sta (rP)
        ; B001 LDA #$01 ; 실려 가는 중
        lda #$01
        ; B003 STA <$1F,U
        ldy #31
        sta (rU),y
        ; B006 RTS
        rts
loc_B007:
        ; B007 CLRA  ; 그 위에 없음
        cla
        ; B008 STA <$1F,U
        ldy #31
        sta (rU),y
loc_B00B:
        ; B00B RTS
        rts
loc_B00C:
        ; B00C CMPX <$4E,U ; 이 발판 위인가? 아니면 건드리지 않는다
        tax
        lda z:rX+1
        ldy #78
        cmp (rU),y
        bne L368_
        lda z:rX
        iny
        cmp (rU),y
L368_:
        sax
        ; B00F BNE loc_B00B
        bne loc_B00B
        ; B011 BRA loc_AFCE
        jmp loc_AFCE

; 탄 종류 1: 곡선으로 나는 수류탄. 장갑판이 막고 있을 때(종류 0)와 미로의 마지막 구간(종류 3, 6)에서 던진다
cshot1_lob:
        ; B0C2 LSLB
        asl z:rB
        ; B0C3 LDU #cshot1_states
        ldx #<(cshot1_states)
        stx z:rU
        ldx #>(cshot1_states)
        stx z:rU+1
        ; B0C6 JMP [B,U]
        ldx z:rB
        jmp (T_B0C6,x)
cshot1_start:
        ; B0D0 LDA #$80 ; 오르는 동안은 맞힐 수 없다
        lda #$80
        ; B0D2 STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; B0D4 LDU #eshot8_script
        ldx #<(eshot8_script)
        stx z:rU
        ldx #>(eshot8_script)
        stx z:rU+1
        ; B0D7 JSR script_set
        jsr far_s_script_set
        ; B0DA LDD #$FE40 ; y 속도 -1.75 픽셀: 위로
        ldx #$40
        stx z:rB
        lda #$FE
        ; B0DD STD ,X
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; B0DF LDD #$0010 ; 프레임당 1/16 픽셀씩 흐른다
        ldx #$10
        stx z:rB
        lda #$00
        ; B0E2 TST <<-$0C,X ; 화면 오른쪽 절반: 오른쪽으로
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; B0E4 BMI loc_B0EB
        bmi loc_B0EB
        ; B0E6 COMA  ; 왼쪽 절반: 왼쪽으로
        eor #$FF
        ; B0E7 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; B0E8 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
loc_B0EB:
        ; B0EB STD <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; B0ED INC <<-$0E,X ; 상승
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
loc_B0EF:
        ; B0EF RTS
        rts
cshot1_rise:
        ; B0F0 JSR obj_animate
        jsr far_s_obj_animate
        ; B0F3 LDA #$08 ; 약한 중력 8/256
        lda #$08
        ; B0F5 JSR obj_fall
        jsr far_s_obj_fall
        ; B0F8 BCC loc_B0EF ; 아직 올라가는 중
        bcc loc_B0EF
        ; B0FA LDA #$C1 ; 꼭대기 도달: 이제부터 맞힐 수 있다
        lda #$C1
        ; B0FC STA <<-$10,X
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; B0FE INC <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; B100 RTS
        rts

; 다음 상태로 가고 폭발 스크립트를 시작
cshot_explode:
        ; B0BA INC <<-$0E,X ; -2에서 -1로, 포물선 탄이면 2에서 3으로
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        inc a
        sta (rP)
        ; B0BC LDU #eshot_explosion_script
        ldx #<(eshot_explosion_script)
        stx z:rU
        ldx #>(eshot_explosion_script)
        stx z:rU+1
        ; B0BF JMP script_set
        jmp far_s_script_set
cshot1_fall:
        ; B101 JSR obj_animate
        jsr far_s_obj_animate
        ; B104 LDA #$28 ; 중력 $28/256
        lda #$28
        ; B106 JSR obj_fall
        jsr far_s_obj_fall
        ; B109 LDA #$20 ; 폭발 길이, 32 프레임
        lda #$20
        ; B10B STA <<5,X
        ldy #5
        sta (rX),y
        ; B10D LDA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda (rP)
        ; B10F CMPA #$C8 ; 바닥
        cmp #$C8
        ; B111 BHI cshot_explode
        beq L370_
        bcs cshot_explode
L370_:
        ; B113 RTS
        rts
