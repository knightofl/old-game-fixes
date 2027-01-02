; CODE1: 아케이드 코드 AF32 - B416 를 옮긴 것(원본: src/main/foes_corridor.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 종류 $14 와 $15: 승객을 태운 바퀴 달린 수레($14 에는 종류 $13, $15 에는 종류 $12). 플레이어가 올라설 수 있고 함께 실려 간다. 7번 맞으면 파괴. 관찰: 스테이지 6
foe14_carrier:
        ; AF32 LDU #foe14_states
        ldx #<(foe14_states)
        stx z:rU
        ldx #>(foe14_states)
        stx z:rU+1
        ; AF35 LSLB  ; 상태 * 2
        asl z:rB
        ; AF36 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_AF36,x)

; 종류 $13: 수레 위의 소총수. 종류 3처럼 행동하며(조준탄) 자신을 태운 수레를 따라간다
foe13_passenger:
        ; B016 JSR foe3_aimer
        jsr foe3_aimer
foe_follow_carrier:
        ; B019 LDA <<-$0E,X ; 상태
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
        ; B01B BMI loc_B034 ; 죽는 중: 따라가지 않는다
        bpl *+5
        jmp loc_B034
        ; B01D LDU <$18,X ; 태운 수레
        ldy #24
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; B020 LDA <<-$0C,U ; 8픽셀 오른쪽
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
        ; B022 ADDA #$08
        clc
        adc #$08
        ; B024 STA <<-$0C,X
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
        ; B026 LDB <<-$0A,U ; 24 픽셀 위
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
        sta z:rB
        ; B028 SUBB #$18
        lda z:rB
        sec
        sbc #$18
        sta z:rB
        ; B02A STB <<-$0A,X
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
        ; B02C LDA <<-$0E,U ; 태운 수레가 파괴됨
        tax
        clc
        lda z:rU
        adc #<(-14)
        sta z:rP
        lda z:rU+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda (rP)
        ; B02E BPL loc_B034
        bpl loc_B034
        ; B030 LDA #$FF ; 그러면 승객도 죽는다
        lda #$FF
        ; B032 STA <<-$0E,X
        tax
        clc
        lda z:rX
        adc #<(-14)
        sta z:rP
        lda z:rX+1
        adc #>(-14)
        sta z:rP+1
        txa
        sta (rP)
loc_B034:
        ; B034 RTS
        rts

; 종류 $12: 수레 위의 수류탄병(종류 $0B 의 상태들), 태운 수레를 따라간다
foe12_passenger:
        ; B035 LDU #foe12_states
        ldx #<(foe12_states)
        stx z:rU
        ldx #>(foe12_states)
        stx z:rU+1
        ; B038 LSLB
        asl z:rB
        ; B039 JSR [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jsr JT_B039
        ; B03B BRA foe_follow_carrier
        jmp foe_follow_carrier

; 통로 스테이지: 적 탄 기록 12 개를 실행한다
cshots_update:
        ; B048 LDX #enemy_shots
        ldx #<(enemy_shots)
        stx z:rX
        ldx #>(enemy_shots)
        stx z:rX+1
        ; B04B LDA #$0C ; 기록 12개
        lda #$0C
        ; B04D STA <tmp54
        sta z:tmp54
loc_B04F:
        ; B04F LDA <<-$10,X ; 상태 바이트
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; B051 BEQ loc_B05B ; 비어 있음
        beq loc_B05B
        ; B053 LDD <<-$0F,X ; A = 종류, B = 상태
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; B055 LSLA
        asl a
        ; B056 LDU #cshot_types
        ldx #<(cshot_types)
        stx z:rU
        ldx #>(cshot_types)
        stx z:rU+1
        ; B059 JSR [A,U]
        tax
        inx
        inx
        jsr JT_B059
loc_B05B:
        ; B05B LEAX <$18,X ; 다음 기록
        tay
        clc
        lda z:rX
        adc #24
        sta z:rX
        bcc L369_
        inc z:rX+1
L369_:
        tya
        ; B05E DEC <tmp54
        dec z:tmp54
        ; B060 BNE loc_B04F
        bne loc_B04F

; 쓰이지 않음: 종류 표의 항목 -1
cshot_none:
        ; B062 RTS
        rts

; 탄 종류 0. +2: b0 표적 높이(실제로는 항상 0), b7 플레이어가 쏠 수 있는 통. 경로의 끝 근처에서만 맞힐 수 있다
cshot0_straight:
        ; B069 LSLB
        asl z:rB
        ; B06A LDU #cshot0_states
        ldx #<(cshot0_states)
        stx z:rU
        ldx #>(cshot0_states)
        stx z:rU+1
        ; B06D JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B06D,x)

; 통로 스테이지: 앞의 보병 기록 8개를 실행한다
cfoes_update:
        ; B114 LDX #soldiers
        ldx #<(soldiers)
        stx z:rX
        ldx #>(soldiers)
        stx z:rX+1
        ; B117 LDA #$08 ; 기록 8개
        lda #$08
        ; B119 STA <tmp58
        sta z:tmp58
loc_B11B:
        ; B11B LDA <<-$10,X ; 상태 바이트
        tax
        clc
        lda z:rX
        adc #<(-16)
        sta z:rP
        lda z:rX+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; B11D BEQ loc_B12D
        beq loc_B12D
        ; B11F LDA <<-$0A,X ; 지난 프레임의 y를 보관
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
        ; B121 STA <<$0B,X
        ldy #11
        sta (rX),y
        ; B123 LDU #cfoe_types
        ldx #<(cfoe_types)
        stx z:rU
        ldx #>(cfoe_types)
        stx z:rU+1
        ; B126 LDD <<-$0F,X ; A = 종류, B = 상태
        tax
        clc
        lda z:rX
        adc #<(-15)
        sta z:rP
        lda z:rX+1
        adc #>(-15)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; B128 LSLA
        asl a
        ; B129 JSR [A,U]
        tax
        jsr JT_B129
        ; B12B BSR cfoe_remove_at_side ; 통로를 벗어났나?
        jsr far_s_cfoe_remove_at_side
loc_B12D:
        ; B12D LEAX <$48,X ; 다음 보병
        tay
        clc
        lda z:rX
        adc #72
        sta z:rX
        bcc L371_
        inc z:rX+1
L371_:
        tya
        ; B130 DEC <tmp58
        dec z:tmp58
        ; B132 BNE loc_B11B
        bne loc_B11B
        ; B134 RTS
        rts
cfoe1_jumper:
        ; B27F LDU #cfoe1_states
        ldx #<(cfoe1_states)
        stx z:rU
        ldx #>(cfoe1_states)
        stx z:rU+1
        ; B282 LSLB
        asl z:rB
        ; B283 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B283,x)
cfoe3_thrower:
        ; B412 LDU #cfoe3_states
        ldx #<(cfoe3_states)
        stx z:rU
        ldx #>(cfoe3_states)
        stx z:rU+1
        ; B415 LSLB
        asl z:rB
        ; B416 JMP [B,U]
        ldx z:rB
        inx
        inx
        inx
        inx
        jmp (T_B416,x)
