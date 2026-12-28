; CODE0: translated from the arcade code ECE6 - ED75

; Mission 1, once per pass (b0:4E07): moving conveyor belt of the warehouse. Three colours of background palette row 7 rotate.
col_cycle_update:
        ; ECE6 TST col_cycle_state ; b7 = records ready
        ldx a:col_cycle_state
        ; ECE9 BMI loc_ECEE
        bmi loc_ECEE
        ; ECEB JSR col_cycle_init
        jsr far_s_col_cycle_init
loc_ECEE:
        ; ECEE JSR col_cycle_run
        jsr col_cycle_run
        ; ECF1 RTS
        rts

; Run all colour cycling records whose X range contains cam_x
col_cycle_run:
        ; ED28 TST col_cycle_n
        ldx a:col_cycle_n
        ; ED2B BEQ loc_ED4F ; empty table
        beq loc_ED4F
        ; ED2D CLR <tmp15 ; record number
        stz z:tmp15
        ; ED2F LDX #col_cycle_recs
        ldx #<(col_cycle_recs)
        stx z:rX
        ldx #>(col_cycle_recs)
        stx z:rX+1
loc_ED32:
        ; ED32 LDA ,X
        lda (rX)
        ; ED34 BPL loc_ED44 ; not in use
        bpl loc_ED44
        ; ED36 JSR col_cycle_range ; sets b6 and b5
        jsr col_cycle_range
        ; ED39 LDA ,X
        lda (rX)
        ; ED3B EORA #$60 ; both range flags set: the camera is inside
        eor #$60
        ; ED3D ANDA #$60
        and #$60
        ; ED3F BNE loc_ED44 ; outside of the range: the colour stays
        bne loc_ED44
        ; ED41 JSR col_cycle_step ; inside the range: count
        jsr far_s_col_cycle_step
loc_ED44:
        ; ED44 LEAX <<5,X
        tay
        clc
        lda z:rX
        adc #5
        sta z:rX
        bcc L926_
        inc z:rX+1
L926_:
        tya
        ; ED46 INC <tmp15
        inc z:tmp15
        ; ED48 LDA <tmp15
        lda z:tmp15
        ; ED4A CMPA col_cycle_n ; all records done
        cmp a:col_cycle_n
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; ED4D BNE loc_ED32
        bne loc_ED32
loc_ED4F:
        ; ED4F RTS
        rts

; In: X = RAM record. b6 = cam_x at or behind the start, b5 = cam_x in front of the end
col_cycle_range:
        ; ED50 PSHS X
        ; ED52 LDA ,X ; clear both flags
        lda (rX)
        ; ED54 ANDA #$9F
        and #$9F
        ; ED56 STA ,X
        sta (rX)
        ; ED58 LDY <<3,X ; Y = ROM record
        ldy #3
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; ED5B LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; ED5D CMPD ,Y
        cmp (rY)
        bne L927_
        tax
        lda z:rB
        ldy #1
        cmp (rY),y
        sax
L927_:
        ; ED60 BCS loc_ED6A ; in front of the start
        bcc loc_ED6A
        ; ED62 LDA ,X
        lda (rX)
        ; ED64 ORA #$40
        ora #$40
        ; ED66 STA ,X
        sta (rX)
        ; ED68 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
loc_ED6A:
        ; ED6A CMPD <<2,Y ; end X
        ldy #2
        cmp (rY),y
        bne L928_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L928_:
        ; ED6D BCC loc_ED75
        bcs loc_ED75
        ; ED6F LDA ,X
        lda (rX)
        ; ED71 ORA #$20
        ora #$20
        ; ED73 STA ,X
        sta (rX)
loc_ED75:
        ; ED75 PULS X,PC
        rts
