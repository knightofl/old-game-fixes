; CODE1: translated from the arcade code b0:47DB - b0:482C

; Turn the X speed (+$0F) round. In: X = object. The presets of ballistic_tbl are for facing right; callers use this for the left. Changes D.
speed_x_negate:
        ; b0:47DB LDD #$0000
        stz z:rB
        lda #$00
        ; b0:47DE SUBD <<$0F,X
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:47E0 STD <<$0F,X
        ldy #15
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b0:47E2 RTS
        rol a
        eor #1
        ror a
        rts

; Start a ballistic movement (jump, throw, knock back, fall). In: A = index 0-14 into ballistic_tbl, X = object. Out: Z speed, X speed and gravity set,
; motion mode 2. All registers kept. X speeds are for facing right; the caller turns them round with speed_x_negate.
ballistic_start:
        ; b0:4804 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b0:4806 STA <tmp0
        sta z:tmp0
        ; b0:4808 LDB <tmp0
        ldx z:tmp0
        stx z:rB
        ; b0:480A LSLB  ; 6 bytes per entry: index * 4 + index + index
        asl z:rB
        ; b0:480B LSLB
        asl z:rB
        ; b0:480C ADDB <tmp0
        lda z:rB
        clc
        adc z:tmp0
        sta z:rB
        ; b0:480E ADDB <tmp0 ; D = offset
        lda z:rB
        clc
        adc z:tmp0
        sta z:rB
        ; b0:4810 CLRA
        cla
        clc
        ; b0:4811 LDY #ballistic_tbl
        ldx #<(ballistic_tbl)
        stx z:rY
        ldx #>(ballistic_tbl)
        stx z:rY+1
        ; b0:4815 LEAY D,Y
        php
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; b0:4817 LDD ,Y++ ; Z speed, upwards
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L21_
        inc z:rY+1
L21_:
        inc z:rY
        bne L22_
        inc z:rY+1
L22_:
        ; b0:4819 STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:481C LDD ,Y++ ; X speed, to the right
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L23_
        inc z:rY+1
L23_:
        inc z:rY
        bne L24_
        inc z:rY+1
L24_:
        ; b0:481E STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:4820 LDD ,Y++ ; gravity; the bytes are angle and speed in mode 1
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L25_
        inc z:rY+1
L25_:
        inc z:rY
        bne L26_
        inc z:rY+1
L26_:
        ; b0:4822 STD <<$0D,X
        ldy #13
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:4824 LDA ,X
        lda (rX)
        ; b0:4826 ANDA #$F0 ; b7-4 of the flags stay
        and #$F0
        ; b0:4828 ORA #$02 ; motion mode 2
        ora #$02
        ; b0:482A STA ,X
        sta (rX)
        ; b0:482C PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts
