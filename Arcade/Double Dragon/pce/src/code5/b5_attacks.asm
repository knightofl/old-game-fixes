; CODE5: translated from the arcade code b5:755D - b5:7598

; Show a short flash where object X was hit by an ambusher of the last mission: item kind 8 in the first free item record. All registers kept.
spawn_item8:
        ; b5:755D PSHS U,Y,X,DP,B,A ; B counts the records
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b5:755F CLRB
        stz z:rB
        ; b5:7560 LDY #items
        ldx #<(items)
        stx z:rY
        ldx #>(items)
        stx z:rY+1
b5_loc_7564:
        ; b5:7564 LDA ,Y ; record in use
        lda (rY)
        ; b5:7566 BMI b5_loc_7590
        bmi b5_loc_7590
        ; b5:7568 LDA #$80 ; no free record: nothing happens
        lda #$80
        ; b5:756A STA ,Y ; active, motion mode 0
        sta (rY)
        ; b5:756C LDA #$08 ; kind 8
        lda #$08
        ; b5:756E STA <$17,Y
        ldy #23
        sta (rY),y
        ; b5:7571 LDA #$20 ; type $20 = picture set
        lda #$20
        ; b5:7573 STA <<1,Y
        ldy #1
        sta (rY),y
        ; b5:7575 LDA #$02 ; picture 2
        lda #$02
        ; b5:7577 STA <<2,Y
        ldy #2
        sta (rY),y
        ; b5:7579 LDD <<4,X ; 16 pixels to the left
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:757B SUBD #$0010 ; X - $10, +8 plus $20
        tax
        sec
        lda z:rB
        sbc #$10
        sta z:rB
        txa
        sbc #$00
        ; b5:757E STD <<4,Y
        ldy #4
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b5:7580 LDD <<6,X ; same depth
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:7582 STD <<6,Y
        ldy #6
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b5:7584 LDD <<8,X ; 32 pixels up
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:7586 ADDD #$0020
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$00
        ; b5:7589 STD <<8,Y
        ldy #8
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b5:758B CLR <$19,Y ; +$19 = age
        ldy #25
        cla
        sta (rY),y
        clc
        ; b5:758E BRA b5_loc_7598
        bra b5_loc_7598
b5_loc_7590:
        ; b5:7590 LEAY <$21,Y ; next record
        tay
        clc
        lda z:rY
        adc #33
        sta z:rY
        bcc L706_
        inc z:rY+1
L706_:
        tya
        ; b5:7593 INCB
        inc z:rB
        ; b5:7594 CMPB #$10 ; all 16 in use: no flash
        ldx z:rB
        cpx #$10
        rol a
        eor #1
        ror a
        ; b5:7596 BCS b5_loc_7564
        bcc *+5
        jmp b5_loc_7564
b5_loc_7598:
        ; b5:7598 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts
