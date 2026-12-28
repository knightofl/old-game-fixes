; CODE1: translated from the arcade code A1EF - A276

loc_A1EF:
        ; A1EF PSHS U ; comes from $9F40 while +$22 is positive: another fighter has just hit the held object
        ; A1F1 LDA <$15,X ; b0 of +$15 = hit pending: accepted here, a held object loses no energy
        ldy #21
        lda (rX),y
        ; A1F4 ANDA #$FE
        and #$FE
        ; A1F6 STA <$15,X
        ldy #21
        sta (rX),y
        ; A1F9 LDA <$18,X ; b7 of the step = this reaction initialised
        ldy #24
        lda (rX),y
        ; A1FC BMI loc_A208
        bmi loc_A208
        ; A1FE ORA #$80
        ora #$80
        ; A200 STA <$18,X
        ldy #24
        sta (rX),y
        ; A203 LDA #$06 ; 6 frames
        lda #$06
        ; A205 STA <$19,X
        ldy #25
        sta (rX),y
loc_A208:
        ; A208 DEC <$19,X ; 6 frames of the hit picture
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; A20B BNE loc_A251 ; still in the hit picture
        bne loc_A251
        ; A20D LDA <$25,X ; +$25 = hits taken in a row
        ldy #37
        lda (rX),y
        ; A210 CMPA #$04 ; 4 are too many for the hold
        cmp #$04
        ; A212 BCS loc_A235
        bcc loc_A235
        ; A214 LDA #$01 ; knocked down with reaction 4 (forwards), holder goes to state 0
        lda #$01
        ; A216 STA <$1B,X
        ldy #27
        sta (rX),y
        ; A219 LDA #$04 ; 4 = knocked down forwards
        lda #$04
        ; A21B STA <$22,X
        ldy #34
        sta (rX),y
        ; A21E LDA #$7F ; invisible for one frame
        lda #$7F
        ; A220 STA <<2,X
        ldy #2
        sta (rX),y
        ; A222 LDY <$2D,X ; Y = holder
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A226 LDA #$00 ; state 0
        lda #$00
        ; A228 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; A22B LDA <$16,X ; clear the hold bits
        ldy #22
        lda (rX),y
        ; A22E ANDA #$F9
        and #$F9
        ; A230 STA <$16,X
        ldy #22
        sta (rX),y
        ; A233 PULS U,PC
        rol a
        eor #1
        ror a
        rts
loc_A235:
        ; A235 LDA #$FF ; $FF = no reaction pending, back to phase 1
        lda #$FF
        ; A237 STA <$22,X
        ldy #34
        sta (rX),y
        ; A23A LDA #$01 ; 1 = struggle
        lda #$01
        ; A23C STA <$2F,X
        ldy #47
        sta (rX),y
        ; A23F JSR hold_pairing ; picture of the struggle
        jsr hold_pairing
        ; A242 LDY #held_struggle_pose_tbl
        ldx #<(held_struggle_pose_tbl)
        stx z:rY
        ldx #>(held_struggle_pose_tbl)
        stx z:rY+1
        ; A246 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; A248 ORA <<3,X
        ldy #3
        ora (rX),y
        ; A24A STA <<2,X
        ldy #2
        sta (rX),y
        ; A24C CLR <$18,X ; step 0 for phase 1
        ldy #24
        tax
        cla
        sta (rX),y
        clc
        sax
        ; A24F PULS U,PC
        rts
loc_A251:
        ; A251 LDA <$22,X ; index = reaction (0, 1) * 2 + b3 of +$15 (which hand hit, alternates between two pictures)
        ldy #34
        lda (rX),y
        ; A254 LSLA
        asl a
        ; A255 STA <tmp0
        sta z:tmp0
        ; A257 LDA <$15,X ; b3 of +$15 to b0
        ldy #21
        lda (rX),y
        ; A25A ANDA #$08
        and #$08
        ; A25C LSRA
        lsr a
        ; A25D LSRA
        lsr a
        ; A25E LSRA
        lsr a
        ; A25F ORA <tmp0
        ora z:tmp0
        ; A261 STA <tmp0
        sta z:tmp0
        ; A263 JSR hold_pairing
        jsr hold_pairing
        ; A266 LDY #held_hit_pose_tbl ; 4 pictures per pair
        ldx #<(held_hit_pose_tbl)
        stx z:rY
        ldx #>(held_hit_pose_tbl)
        stx z:rY+1
        ; A26A LSLB
        asl z:rB
        ; A26B LSLB
        asl z:rB
        ; A26C LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L778_
        dex
L778_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; A26E LDA <tmp0 ; row, then column
        lda z:tmp0
        ; A270 LDA A,Y
        tay
        lda (rY),y
        ; A272 ORA <<3,X
        ldy #3
        ora (rX),y
        ; A274 STA <<2,X
        ldy #2
        sta (rX),y
        ; A276 PULS U,PC
        rts
