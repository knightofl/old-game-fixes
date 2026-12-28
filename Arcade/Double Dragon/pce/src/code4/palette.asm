; CODE4: translated from the arcade code ED77 - EE0F

; In: X = RAM record. Count, take the next step every 16 passes and queue one colour
col_cycle_step:
        ; ED77 PSHS X
        ; ED79 LDY <<3,X
        ldy #3
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; ED7C INC <<2,X
        ldy #2
        lda (rX),y
        inc a
        sta (rX),y
        ; ED7E LDA <<2,X ; timer
        ldy #2
        lda (rX),y
        ; ED80 CMPA <<4,Y ; passes per step
        ldy #4
        cmp (rY),y
        ; ED82 BCS loc_EDAA ; not yet
        bcc loc_EDAA
        ; ED84 CLR <<2,X
        ldy #2
        cla
        sta (rX),y
        ; ED86 INC <<1,X
        ldy #1
        lda (rX),y
        inc a
        sta (rX),y
        ; ED88 LDA <<1,X
        ldy #1
        lda (rX),y
        ; ED8A CMPA <<5,Y ; number of steps
        ldy #5
        cmp (rY),y
        ; ED8C BCS loc_ED90
        bcc loc_ED90
        ; ED8E CLR <<1,X ; back to the first colour
        ldy #1
        cla
        sta (rX),y
loc_ED90:
        ; ED90 LDA #$01 ; one colour, background plane
        lda #$01
        ; ED92 STA <tmp2
        sta z:tmp2
        ; ED94 LDA <<6,Y ; palette row
        ldy #6
        lda (rY),y
        ; ED96 STA <tmp3
        sta z:tmp3
        ; ED98 LDA <<7,Y ; colour in the row
        ldy #7
        lda (rY),y
        ; ED9A STA <tmp4
        sta z:tmp4
        ; ED9C LDY <<8,Y
        ldy #8
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; ED9F LDA <<1,X ; word index
        ldy #1
        lda (rX),y
        ; EDA1 LSLA
        asl a
        ; EDA2 LEAY A,Y
        clx
        tay
        bpl L929_
        dex
L929_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; EDA4 STY <tmp0 ; address of the colour
        ldx z:rY
        stx z:tmp0+1
        ldx z:rY+1
        stx z:tmp0
        ; EDA7 JSR far_palette_queue_add ; written by the next NMI
        jsr palette_queue_add
loc_EDAA:
        ; EDAA PULS X,PC
        rts

; Mission 2, section 4, once: replace sprite palette row 3 by stage_pal_patch_colors, so that the boss that comes out of the gate
; (type 7, b0:560D) has a green skin. Written straight into the palette RAM, not through the queue.
stage_pal_patch:
        ; EDDE LEAS <<-1,S
        phx
        ; EDE0 LDD spawn_mission
        ldx a:spawn_mission+1
        stx z:rB
        lda a:spawn_mission
        ; EDE3 CMPD #$0204 ; enemies of mission 2, section 4
        cmp #$02
        bne L930_
        ldx z:rB
        cpx #$04
L930_:
        ; EDE7 BNE loc_EE0D ; any other section
        bne loc_EE0D
        ; EDE9 LDA stage_pal_done ; reached in section 4 only
        lda a:stage_pal_done
        ; EDEC BMI loc_EE0D ; already done
        bmi loc_EE0D
        ; EDEE LDX #stage_pal_patch_colors
        ldx #<(stage_pal_patch_colors)
        stx z:rX
        ldx #>(stage_pal_patch_colors)
        stx z:rX+1
        ; EDF1 LDY #palette_lo+$B0 ; sprite row 3
        ldx #<(palette_lo+$B0)
        stx z:rY
        ldx #>(palette_lo+$B0)
        stx z:rY+1
        ; EDF5 LDB #$10 ; 16 colours
        ldx #$10
        stx z:rB
        ; EDF7 STB ,S
        tsx
        lda z:rB
        sta a:$2101+0,x
loc_EDF9:
        ; EDF9 LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L931_
        inc z:rX+1
L931_:
        inc z:rX
        bne L932_
        inc z:rX+1
L932_:
        ; EDFB STB >pal_offset,Y ; blue plane
        php
        tax
        clc
        lda z:rY
        adc #<(pal_offset)
        sta z:rP
        lda z:rY+1
        adc #>(pal_offset)
        sta z:rP+1
        txa
        tax
        lda z:rB
        sta (rP)
        sax
        plp
        jsr pal_touchY
        ; EDFF STA ,Y+ ; green and red plane
        sta (rY)
        inc z:rY
        bne L933_
        inc z:rY+1
L933_:
        ; EE01 DEC ,S
        tsx
        dec a:$2101+0,x
        ; EE03 BNE loc_EDF9
        bne loc_EDF9
        ; EE05 LDA stage_pal_done
        lda a:stage_pal_done
        ; EE08 ORA #$80 ; done; cleared at the start of a mission (b0:4DD6)
        ora #$80
        ; EE0A STA stage_pal_done
        sta a:stage_pal_done
loc_EE0D:
        ; EE0D LEAS <<1,S ; the main loop runs this during the picture: one frame can show a mixture of old and new colours
        plx
        ; EE0F RTS
        rol a
        eor #1
        ror a
        rts
