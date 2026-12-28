; CODE5: translated from the arcade code ECF2 - ED27

; Build the RAM records from col_cycle_tbl. Done once per game: $82DA clears col_cycle_state
col_cycle_init:
        ; ECF2 TST col_cycle_state ; tested again, cannot be set here
        ldx a:col_cycle_state
        ; ECF5 BMI loc_ED27
        bmi loc_ED27
        ; ECF7 LDY #col_cycle_tbl ; Y = table in the ROM, X = records in the RAM
        ldx #<(col_cycle_tbl)
        stx z:rY
        ldx #>(col_cycle_tbl)
        stx z:rY+1
        ; ECFB LDX #col_cycle_recs
        ldx #<(col_cycle_recs)
        stx z:rX
        ldx #>(col_cycle_recs)
        stx z:rX+1
        ; ECFE CLR <tmp0
        stz z:tmp0
loc_ED00:
        ; ED00 LDD ,Y
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; ED02 CMPD #$FFFF ; end of the table
        cmp #$FF
        bne L923_
        ldx z:rB
        cpx #$FF
L923_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; ED06 BEQ loc_ED1D
        beq loc_ED1D
        ; ED08 LDA #$80 ; record in use
        lda #$80
        ; ED0A STA ,X
        sta (rX)
        ; ED0C CLR <<2,X ; timer and step
        ldy #2
        cla
        sta (rX),y
        ; ED0E CLR <<1,X
        ldy #1
        cla
        sta (rX),y
        ; ED10 STY <<3,X ; address of the ROM record
        lda z:rY+1
        ldy #3
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; ED13 INC <tmp0 ; count them
        inc z:tmp0
        ; ED15 LEAY >$0A,Y ; next record of 10 bytes
        tay
        clc
        lda z:rY
        adc #10
        sta z:rY
        bcc L924_
        inc z:rY+1
L924_:
        tya
        ; ED19 LEAX <<5,X ; 5 bytes per RAM record
        tay
        clc
        lda z:rX
        adc #5
        sta z:rX
        bcc L925_
        inc z:rX+1
L925_:
        tya
        ; ED1B BRA loc_ED00
        bra loc_ED00
loc_ED1D:
        ; ED1D LDA <tmp0
        lda z:tmp0
        ; ED1F STA col_cycle_n ; 3
        sta a:col_cycle_n
        ; ED22 LDA #$80
        lda #$80
        ; ED24 STA col_cycle_state
        sta a:col_cycle_state
loc_ED27:
        ; ED27 RTS
        rts
