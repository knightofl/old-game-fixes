; CODE5: 아케이드 코드 A1A8 - A347 를 옮긴 것(원본: src/main/enemy_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 상태 3: 더 강한 중력. 착지하면 폭발 시작
eshot1_roll:
        ; A1A8 JSR obj_animate
        jsr far_s_obj_animate
        ; A1AB LDA #$30 ; 프레임당 $30/256 픽셀
        lda #$30
        ; A1AD BSR eshot_fall_and_land
        jsr eshot_fall_and_land
        ; A1AF LDA <<-$0E,X ; 착지 코드는 상태를 4로 올렸을 뿐 ...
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
        ; A1B1 CMPA #$04
        cmp #$04
        ; A1B3 BNE loc_A1B9
        bne loc_A1B9
        ; A1B5 LDB #$01 ; ... 폭발은 상태 1이다
        ldx #$01
        stx z:rB
        ; A1B7 STB <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
loc_A1B9:
        ; A1B9 RTS
        rts

; 상태 0: 중력 $18/256 으로 낙하
eshot1_fall:
        ; A1CE LDA #$18
        lda #$18

; 중력 A, 이동, 떨어지다 바닥에 닿으면 폭발
eshot_fall_and_land:
        ; A1D0 JSR obj_fall
        jsr far_s_obj_fall
        ; A1D3 BCC loc_A200 ; 아직 상승 중: 바닥 검사 안 함
        bcs *+5
        jmp loc_A200

; 탄 X가 바닥 위면(맵 코드 1 또는 6): 32 프레임 폭발을 시작하고 다음 상태로
eshot_land:
        ; A1D5 LDA <<-$0C,X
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
        ; A1D7 LDB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A1D9 ADDB #$04 ; 위치에서 4픽셀 아래
        tax
        lda z:rB
        clc
        adc #$04
        sta z:rB
        sax
        ; A1DB JSR map_type_at ; 그 점의 맵 코드
        jsr far_s_map_type_at
        ; A1DE CMPA #$01 ; 1과 6 = 단단한 바닥
        cmp #$01
        ; A1E0 BEQ loc_A1E6
        beq loc_A1E6
        ; A1E2 CMPA #$06
        cmp #$06
        ; A1E4 BNE loc_A200
        beq *+5
        jmp loc_A200
loc_A1E6:
        ; A1E6 STA <<2,X ; 바닥 코드를 기억
        ldy #2
        sta (rX),y
        ; A1E8 LDU #eshot_explosion_script ; 폭발 스크립트
        ldx #<(eshot_explosion_script)
        stx z:rU
        ldx #>(eshot_explosion_script)
        stx z:rU+1
        ; A1EB JSR script_set
        jsr far_s_script_set
        ; A1EE LDA <<-$0C,X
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
        ; A1F0 LDB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A1F2 SUBA #$0C ; 폭발 그림이 더 크다: 위와 왼쪽으로 12 옮긴다
        sec
        sbc #$0C
        ; A1F4 SUBB #$0C
        tax
        lda z:rB
        sec
        sbc #$0C
        sta z:rB
        sax
        ; A1F6 STA <<-$0C,X
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; A1F8 STB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; A1FA LDA #$20 ; 32 프레임 지속
        lda #$20
        ; A1FC STA <<5,X
        ldy #5
        sta (rX),y
        ; A1FE INC <<-$0E,X ; 다음 상태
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
loc_A200:
        ; A200 RTS
        rts
eshot2_fly:
        ; A220 LDA #$80 ; 상태 바이트 $80: 나는 동안은 무해
        lda #$80
        ; A222 STA <<-$10,X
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
        ; A224 JSR obj_animate
        jsr far_s_obj_animate
        ; A227 LDA #$18 ; 중력 $18/256
        lda #$18
        ; A229 JSR obj_fall
        jsr far_s_obj_fall
        ; A22C BCC loc_A23C ; 올라가는 중
        bcc loc_A23C
        ; A22E LDU <<6,X ; 표적 기록
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; A230 LDA <<-$0A,U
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
        ; A232 ADDA #$20 ; 표적의 발 높이
        clc
        adc #$20
        ; A234 SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; A236 ADDA #$10 ; 그 위아래 16 픽셀 이내?
        clc
        adc #$10
        ; A238 CMPA #$20
        cmp #$20
        ; A23A BLS eshot_land ; 예: 바닥 검사, 아니면 발판을 통과해 떨어진다
        bcs *+5
        jmp eshot_land
        bne *+5
        jmp eshot_land
loc_A23C:
        ; A23C RTS
        rts
eshot3_rise:
        ; A247 LDA #$80 ; 무해
        lda #$80
        ; A249 STA <<-$10,X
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
        ; A24B LDA #$18 ; 중력 $18/256
        lda #$18
        ; A24D JSR obj_fall
        jsr far_s_obj_fall
        ; A250 BCC loc_A265 ; 아직 올라가는 중
        bcc loc_A265
        ; A252 LDU #eshot3_burst_script ; 꼭대기 도달: 파열 스크립트
        ldx #<(eshot3_burst_script)
        stx z:rU
        ldx #>(eshot3_burst_script)
        stx z:rU+1
        ; A255 JSR script_set
        jsr far_s_script_set
        ; A258 LDA #$3E ; 62 프레임 동안
        lda #$3E
        ; A25A STA <<5,X
        ldy #5
        sta (rX),y
        ; A25C STA <<2,X ; 기록의 표시도 겸한다(+2)
        ldy #2
        sta (rX),y
        ; A25E INC <<-$0E,X ; 상태 1
        php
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
        plp
        ; A260 LDB #$2D ; 파열 소리
        ldx #$2D
        stx z:rB
        ; A262 JMP sound_request
        jmp far_s_sound_request
loc_A265:
        ; A265 RTS
        rts

; 파열: 끝나기 24 프레임 전에 파편 셋을 던진다
eshot3_burst:
        ; A266 JSR obj_animate
        jsr far_s_obj_animate
        ; A269 DEC <<5,X
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A26B BEQ loc_A2C1 ; 끝남
        bne *+5
        jmp loc_A2C1
        ; A26D LDA <<5,X
        ldy #5
        lda (rX),y
        ; A26F CMPA #$18 ; 파편이 튀어 나가는 프레임
        cmp #$18
        ; A271 BNE loc_A265
        bne loc_A265
        ; A273 LDY #eshot3_piece_speeds ; 파편의 x 속도
        ldx #<(eshot3_piece_speeds)
        stx z:rY
        ldx #>(eshot3_piece_speeds)
        stx z:rY+1
        ; A277 LDU #enemy_shots
        ldx #<(enemy_shots)
        stx z:rU
        ldx #>(enemy_shots)
        stx z:rU+1
        ; A27A LDD #$0308 ; 파편 3개, 기록 8개를 찾는다
        ldx #$08
        stx z:rB
        lda #$03
        ; A27D STD <tmp55
        sta z:tmp55
        ldx z:rB
        stx z:tmp55+1
loc_A27F:
        ; A27F LDA <<-$10,U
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
        ; A281 BEQ loc_A28D ; 빈 기록
        beq loc_A28D
        ; A283 LDA <<-$0F,U
        tax
        clc
        lda z:rU
        adc #<(-15)
        sta z:rP
        lda z:rU+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; A285 CMPA #$04 ; 다른 파편이나 포탄의 기록은 남기고,
        cmp #$04
        ; A287 BEQ loc_A2B9
        bne *+5
        jmp loc_A2B9
        ; A289 CMPA #$03
        cmp #$03
        ; A28B BEQ loc_A2B9
        bne *+5
        jmp loc_A2B9
loc_A28D:
        ; A28D LDD #$8104 ; 그 밖의 탄은 덮어쓴다!
        ldx #$04
        stx z:rB
        lda #$81
        ; A290 STD <<-$10,U ; 상태 바이트 $81, 종류 4
        tax
        clc
        lda z:rU
        adc #<(-16)
        sta z:rP
        lda z:rU+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; A292 CLR <<-$0E,U ; 상태 0
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; A294 LDA <<-$0C,X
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
        ; A296 ADDA #$0F ; 파열 그림의 가운데에서(+15, +15)
        clc
        adc #$0F
        ; A298 LDB <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A29A ADDB #$0F
        tax
        lda z:rB
        clc
        adc #$0F
        sta z:rB
        sax
        ; A29C STA <<-$0C,U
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
        ; A29E STB <<-$0A,U
        tax
        clc
        lda z:rU
        adc #<(-10)
        sta z:rP
        lda z:rU+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; A2A0 LDD ,Y++ ; 다음 x 속도
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L341_
        inc z:rY+1
L341_:
        inc z:rY
        bne L342_
        inc z:rY+1
L342_:
        ; A2A2 STD <<-2,U
        tax
        clc
        lda z:rU
        adc #<(-2)
        sta z:rP
        lda z:rU+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; A2A4 LDD #$FE00 ; y 속도 -2: 위로 던짐
        stz z:rB
        lda #$FE
        ; A2A7 STD ,U
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        ; A2A9 PSHS U,Y,X
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; A2AB TFR U,X
        ldx z:rU
        stx z:rX
        ldx z:rU+1
        stx z:rX+1
        ; A2AD LDU #eshot3_piece_pic ; 파편 그림
        ldx #<(eshot3_piece_pic)
        stx z:rU
        ldx #>(eshot3_piece_pic)
        stx z:rU+1
        ; A2B0 JSR script_set
        jsr far_s_script_set
        ; A2B3 PULS X,Y,U
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; A2B5 DEC <tmp55 ; 셋 다 만들었나?
        dec z:tmp55
        ; A2B7 BEQ loc_A2C0
        beq loc_A2C0
loc_A2B9:
        ; A2B9 LEAU <$18,U ; 다음 기록
        tay
        clc
        lda z:rU
        adc #24
        sta z:rU
        bcc L343_
        inc z:rU+1
L343_:
        tya
        ; A2BC DEC <tmp56
        dec z:tmp56
        ; A2BE BNE loc_A27F
        beq *+5
        jmp loc_A27F
loc_A2C0:
        ; A2C0 RTS
        rts
loc_A2C1:
        ; A2C1 CLR <<-$10,X ; 포탄을 비운다
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        cla
        sta (rP)
        ; A2C3 RTS
        rts
eshot4_fly:
        ; A2D4 LDA #$C1 ; 나는 동안 위험
        lda #$C1
        ; A2D6 STA <<-$10,X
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
        ; A2D8 JSR obj_animate
        jsr far_s_obj_animate
        ; A2DB LDA #$18 ; 중력 $18/256
        lda #$18
        ; A2DD JSR obj_fall
        jsr far_s_obj_fall
        ; A2E0 BCC loc_A309 ; 올라가는 중
        bcs *+5
        jmp loc_A309
        ; A2E2 LDA <<-$0F,X
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        lda (rP)
        ; A2E4 CMPA #$05 ; 종류 5는 어떤 바닥에서든 폭발
        cmp #$05
        ; A2E6 BEQ loc_A2F6
        beq loc_A2F6
        ; A2E8 LDU <<6,X ; 버그: eshot3_burst 가 만든 종류 4는 표적을 받지 못한다. +6은 그 기록을 마지막에 쓴 쪽이 남긴 값이고, 측정한 검사 602 회 중 59 회가 0000 (이때는 FFF6 의 ROM 바이트 = 80 이 높이)
        ldy #6
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; A2EA LDA <<-$0A,U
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
        ; A2EC ADDA #$1C ; 표적의 발
        clc
        adc #$1C
        ; A2EE SUBA <<-$0A,X
        tax
        clc
        lda z:rX
        adc #<(-10)
        sta z:rP
        lda z:rX+1
        adc #>(-10)
        sta z:rP+1
        txa
        sec
        sbc (rP)
        ; A2F0 ADDA #$14 ; 20 픽셀 이내?
        clc
        adc #$14
        ; A2F2 CMPA #$29
        cmp #$29
        ; A2F4 BHI loc_A309 ; 아니오: 계속 낙하
        beq L344_
        bcs loc_A309
L344_:
loc_A2F6:
        ; A2F6 JSR eshot_land ; 바닥 검사
        jsr eshot_land
        ; A2F9 LDA <<-$0E,X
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
        ; A2FB CMPA #$01
        cmp #$01
        ; A2FD BNE loc_A309 ; 상태 1 = 착지함
        bne loc_A309
        ; A2FF LDU #eshot4_explosion_script ; 전용 폭발 스크립트
        ldx #<(eshot4_explosion_script)
        stx z:rU
        ldx #>(eshot4_explosion_script)
        stx z:rU+1
        ; A302 JSR script_set
        jsr far_s_script_set
        ; A305 LDA #$2C ; 44프레임
        lda #$2C
        ; A307 STA <<5,X
        ldy #5
        sta (rX),y
loc_A309:
        ; A309 RTS
        rts

; 상태 1: +5 프레임 뒤 고정된 x 속도로 떨어지기 시작
eshot5_wait:
        ; A320 JSR obj_animate
        jsr far_s_obj_animate
        ; A323 DEC <<5,X ; 기다릴 프레임
        ldy #5
        lda (rX),y
        dec a
        sta (rX),y
        ; A325 BNE loc_A33A
        bne loc_A33A
        ; A327 LDD #$0000
        stz z:rB
        lda #$00
        ; A32A STD ,X ; y 속도 0
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A32C LDU #$0130 ; 이전 속도의 상위 바이트가 0이면 프레임당 +1.1875 픽셀 ...
        ldx #$30
        stx z:rU
        ldx #$01
        stx z:rU+1
        ; A32F LDA <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda (rP)
        ; A331 BEQ loc_A336
        beq loc_A336
        ; A333 LDU #$0180 ; ... 아니면 +1.5
        ldx #$80
        stx z:rU
        ldx #$01
        stx z:rU+1
loc_A336:
        ; A336 STU <<-2,X
        tax
        clc
        lda z:rX
        adc #<(-2)
        sta z:rP
        lda z:rX+1
        adc #>(-2)
        sta z:rP+1
        txa
        lda z:rU+1
        sta (rP)
        lda z:rU
        ldy #1
        sta (rP),y
        ; A338 INC <<-$0E,X ; 상태 2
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
loc_A33A:
        ; A33A RTS
        rts

; 상태 2: 종류 4와 같고, 착지 뒤에는 표준 폭발 그림을 쓴다
eshot5_fall:
        ; A33B JSR eshot4_fly
        jsr eshot4_fly
        ; A33E LDA <<-$0E,X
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
        ; A340 CMPA #$03
        cmp #$03
        ; A342 BNE loc_A33A ; 아직 착지 안 함
        bne loc_A33A
        ; A344 LDU #eshot_explosion_script
        ldx #<(eshot_explosion_script)
        stx z:rU
        ldx #>(eshot_explosion_script)
        stx z:rU+1
        ; A347 JMP script_set
        jmp far_s_script_set
