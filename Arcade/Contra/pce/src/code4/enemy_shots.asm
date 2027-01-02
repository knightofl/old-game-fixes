; CODE4: 아케이드 코드 A059 - A1CB 를 옮긴 것(원본: src/main/enemy_shots.asm). 주석의 6809 명령 하나를 아래의 HuC6280 명령들이 대신한다

; 적 탄을 만든다. 입력: X = 쏘는 쪽(-3 방향, +9 표적 기록). 출력: 캐리 1이고 Y = 새 탄, 캐리 0 = 없음.
; 탄은 종류 0(직선, 수평, 프레임당 2.25 픽셀에 랭크 배율). 종류, 위치, 속도는 호출한 쪽이 나중에 바꾼다.
eshot_fire:
        ; A059 LDA <<-$0C,X ; 화면 가장자리에서 바깥쪽으로는 쏘지 않는다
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
        ; A05B ADDA #$10
        clc
        adc #$10
        ; A05D LDB <<-3,X ; 방향의 b7 = 오른쪽(+x)을 봄
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sta z:rB
        sax
        ; A05F BMI loc_A067
        bmi loc_A067
        ; A061 CMPA #$30 ; 왼쪽을 봄: x + 16 이 $30 보다 커야 한다
        cmp #$30
        ; A063 BHI loc_A06D
        beq L338_
        bcs loc_A06D
L338_:
        ; A065 BRA loc_A06B
        bra loc_A06B
loc_A067:
        ; A067 CMPA #$C0 ; 오른쪽을 봄: x + 16 이 $C0 보다 작아야 한다
        cmp #$C0
        ; A069 BCS loc_A06D
        bcc loc_A06D
loc_A06B:
        ; A06B CLRB  ; 캐리 0: 쏘지 않음
        stz z:rB
        clc
        ; A06C RTS
        rts
loc_A06D:
        ; A06D LDY #enemy_shots
        ldx #<(enemy_shots)
        stx z:rY
        ldx #>(enemy_shots)
        stx z:rY+1
        ; A071 LDA #$08 ; 기록 12 개 중 앞의 8개만
        lda #$08
loc_A073:
        ; A073 STA <tmp57
        sta z:tmp57
loc_A075:
        ; A075 LDA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        lda (rP)
        ; A077 BNE loc_A0BF ; 0 = 빈 기록
        beq *+5
        jmp loc_A0BF
        ; A079 LDD #$C186 ; 상태 바이트 $C1: 표시됨, 위험함. 속성 $86
        ldx #$86
        stx z:rB
        lda #$C1
        ; A07C STA <<-$10,Y
        tax
        clc
        lda z:rY
        adc #<(-16)
        sta z:rP
        lda z:rY+1
        adc #>(-16)
        sta z:rP+1
        txa
        sta (rP)
        ; A07E STB <<3,Y
        lda z:rB
        ldy #3
        sta (rY),y
        ; A080 LDD <<9,X ; 쏘는 쪽의 표적을 ...
        ldy #10
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; A082 STD <<6,Y ; ... 탄에 넣어 둔다(+6)
        ldy #6
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; A084 PSHS U,Y,X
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
        ; A086 BSR eshot_set_muzzle ; 총구 위치
        jsr eshot_set_muzzle
        ; A088 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; A08A LDU #eshot_script ; 보통 탄 그림
        ldx #<(eshot_script)
        stx z:rU
        ldx #>(eshot_script)
        stx z:rU+1
        ; A08D LDA <stage_type
        lda z:stage_type
        ; A08F CMPA #$01
        cmp #$01
        ; A091 BNE loc_A096 ; 스테이지 종류 1은 다른 그림을 쓴다
        bne loc_A096
        ; A093 LDU #eshot_stage3_pic
        ldx #<(eshot_stage3_pic)
        stx z:rU
        ldx #>(eshot_stage3_pic)
        stx z:rU+1
loc_A096:
        ; A096 JSR script_set
        jsr far_s_script_set
        ; A099 PULS X,Y,U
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
        ; A09B LDD #$0240 ; 오른쪽으로 프레임당 +2.25 픽셀
        ldx #$40
        stx z:rB
        lda #$02
        ; A09E TST <<-3,X ; 쏘는 쪽이 어디를 보는가?
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        tax
        lda (rP)
        sax
        ; A0A0 BMI loc_A0A5
        bmi loc_A0A5
        ; A0A2 LDD #$FDC0 ; 왼쪽으로 -2.25
        ldx #$C0
        stx z:rB
        lda #$FD
loc_A0A5:
        ; A0A5 STD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        lda z:rB
        ldy #1
        sta (rP),y
        ; A0A7 LDD #$0000
        stz z:rB
        lda #$00
        ; A0AA STD <<-$0F,Y ; 유형 0, 상태 0
        tax
        clc
        lda z:rY
        adc #<(-15)
        sta z:rP
        lda z:rY+1
        adc #>(-15)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; A0AC STD ,Y ; y 속도 0
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        ; A0AE STA <<2,Y
        ldy #2
        sta (rY),y
        ; A0B0 LDD #$0C00
        stz z:rB
        lda #$0C
        ; A0B3 STA <<5,Y ; 움직이기 전 총구에서 12 프레임
        ldy #5
        sta (rY),y
        ; A0B5 STB <<-$0E,Y
        tax
        clc
        lda z:rY
        adc #<(-14)
        sta z:rP
        lda z:rY+1
        adc #>(-14)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; A0B7 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; A0B9 BSR eshot_scale_speed ; 속도에 랭크 배율을 적용
        jsr eshot_scale_speed
        ; A0BB PULS U
        plx
        stx z:rU+1
        plx
        stx z:rU
        ; A0BD COMB  ; 캐리 1: 쏘았음
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        sec
        ; A0BE RTS
        rts
loc_A0BF:
        ; A0BF LEAY <$18,Y ; 다음 기록
        tay
        clc
        lda z:rY
        adc #24
        sta z:rY
        bcc L339_
        inc z:rY+1
L339_:
        tya
        ; A0C2 DEC <tmp57
        dec z:tmp57
        ; A0C4 BNE loc_A075
        beq *+5
        jmp loc_A075
        ; A0C6 CLRB  ; 빈 기록 없음: 캐리 0
        stz z:rB
        clc
        ; A0C7 RTS
        rts

; 탄 Y의 x 속도에 랭크 rank (0-15) 배율을 적용한다
eshot_scale_speed:
        ; A0C8 LDA <rank
        lda z:rank
        ; A0CA LSRA
        lsr a
        ; A0CB ANDA #$FE ; 랭크 / 4, 표 오프셋으로
        and #$FE
        ; A0CD LDU #eshot_scale_table
        ldx #<(eshot_scale_table)
        stx z:rU
        ldx #>(eshot_scale_table)
        stx z:rU+1
        ; A0D0 JMP [A,U]
        tax
        jmp (T_A0D0,x)

; 속도 = -(속도 / 4 - 속도)
eshot_speed_x3_4:
        ; A0DA LDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; A0DC ASRA  ; 산술 시프트 두 번: / 4
        cmp #$80
        ror a
        ; A0DD RORB
        ror z:rB
        ; A0DE ASRA
        cmp #$80
        ror a
        ; A0DF RORB
        ror z:rB
        ; A0E0 SUBD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        sec
        lda z:rB
        ldy #1
        sbc (rP),y
        sta z:rB
        txa
        dey
        sbc (rP),y
        ; A0E2 COMA  ; 부호 반전
        eor #$FF
        ; A0E3 COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; A0E4 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; A0E7 STD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
eshot_speed_x1:
        ; A0E9 RTS
        rts

; 속도 + 속도 / 4
eshot_speed_x5_4:
        ; A0EA LDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; A0EC ASRA
        cmp #$80
        ror a
        ; A0ED RORB
        ror z:rB
        ; A0EE ASRA
        cmp #$80
        ror a
        ; A0EF RORB
        ror z:rB
        ; A0F0 ADDD <<-2,Y ; + 원래 속도
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; A0F2 STD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; A0F4 RTS
        rts

; 속도 + 속도 / 2
eshot_speed_x3_2:
        ; A0F5 LDD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        ldy #1
        lda (rP),y
        sta z:rB
        dey
        lda (rP),y
        ; A0F7 ASRA
        cmp #$80
        ror a
        ; A0F8 RORB
        ror z:rB
        ; A0F9 ADDD <<-2,Y ; + 원래 속도
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        tax
        clc
        lda z:rB
        ldy #1
        adc (rP),y
        sta z:rB
        txa
        dey
        adc (rP),y
        ; A0FB STD <<-2,Y
        tax
        clc
        lda z:rY
        adc #<(-2)
        sta z:rP
        lda z:rY+1
        adc #>(-2)
        sta z:rP+1
        txa
        sta (rP)
        tax
        lda z:rB
        ldy #1
        sta (rP),y
        sax
        ; A0FD RTS
        rts

; 탄 Y의 위치 = 쏘는 쪽 X의 위치 + 방향별 오프셋
eshot_set_muzzle:
        ; A0FE LDU #muzzle_offset_table
        ldx #<(muzzle_offset_table)
        stx z:rU
        ldx #>(muzzle_offset_table)
        stx z:rU+1
        ; A101 LDA <<-3,X
        tax
        clc
        lda z:rX
        adc #<(-3)
        sta z:rP
        lda z:rX+1
        adc #>(-3)
        sta z:rP+1
        txa
        lda (rP)
        ; A103 ANDA #$07 ; 하위 3비트 = 섹터, 0 오른쪽, 2 위, 4 왼쪽, 6 아래
        and #$07
        ; A105 LSLA
        asl a
        ; A106 LDD A,U
        tay
        lda (rU),y
        tax
        iny
        lda (rU),y
        sta z:rB
        txa
        ; A108 ADDA <<-$0C,X ; x 오프셋
        tax
        clc
        lda z:rX
        adc #<(-12)
        sta z:rP
        lda z:rX+1
        adc #>(-12)
        sta z:rP+1
        txa
        clc
        adc (rP)
        ; A10A STA <<-$0C,Y
        tax
        clc
        lda z:rY
        adc #<(-12)
        sta z:rP
        lda z:rY+1
        adc #>(-12)
        sta z:rP+1
        txa
        sta (rP)
        ; A10C ADDB <<-$0A,X ; y 오프셋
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
        clc
        adc (rP)
        sta z:rB
        ; A10E STB <<-$0A,Y
        tax
        clc
        lda z:rY
        adc #<(-10)
        sta z:rP
        lda z:rY+1
        adc #>(-10)
        sta z:rP+1
        txa
        lda z:rB
        sta (rP)
        ; A110 RTS
        rts

; 상태 4: x 이동을 멈추고 처음에 프레임당 1/4 픽셀로 떨어진 뒤 상태 3과 같다
eshot1_drop:
        ; A1BA LDA #$03
        lda #$03
        ; A1BC STA <<-$0E,X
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
        ; A1BE LDD #$0000
        stz z:rB
        lda #$00
        ; A1C1 STD <<-2,X ; x 속도 0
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
        ; A1C3 LDD #$0040
        ldx #$40
        stx z:rB
        lda #$00
        ; A1C6 STD ,X ; y 속도 $0040
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        ; A1C8 LDU #eshot1_script
        ldx #<(eshot1_script)
        stx z:rU
        ldx #>(eshot1_script)
        stx z:rU+1
        ; A1CB JMP script_set
        jmp far_s_script_set
