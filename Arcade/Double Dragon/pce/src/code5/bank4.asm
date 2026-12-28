; CODE5: translated from the arcade code b4:780C - b4:7C04

; Fade to black at the end of the ending: waits until the pair scene is over (ending_flags b7), then one step every 32 frames.
; fade_state: b7 = started, b0 = finished. Out: ending_flags b6 when finished.
fade_update:
        ; b4:780C LDA ending_flags
        lda a:ending_flags
        ; b4:780F BITA #$80 ; $0B03 b7: the ending scene has finished
        tax
        and #$80
        sax
        ; b4:7811 BPL b4_loc_782F ; b7 of ending_flags is the sign: scene still running
        bpl b4_loc_782F
        ; b4:7813 LDA fade_state
        lda a:fade_state
        ; b4:7816 BITA #$01 ; already done
        bit #$01
        ; b4:7818 BNE b4_loc_782F ; finished
        bne b4_loc_782F
        ; b4:781A BITA #$80
        bit #$80
        ; b4:781C BNE b4_loc_782C ; running
        bne b4_loc_782C
        ; b4:781E CLR fade_timer ; first frame: start with step 0
        stz a:fade_timer
        ; b4:7821 CLR fade_step
        stz a:fade_step
        ; b4:7824 LDA fade_state
        lda a:fade_state
        ; b4:7827 ORA #$80
        ora #$80
        ; b4:7829 STA fade_state
        sta a:fade_state
b4_loc_782C:
        ; b4:782C JSR fade_tick
        jsr fade_tick
b4_loc_782F:
        ; b4:782F RTS
        rts

; One frame of the fade: every 32 frames the next darker set of the five palette rows 0, 2, 5, 6, 7 of the background.
; The first call of step n loads set n (1-5); set 0 is never loaded. After 6 * 32 frames ending_flags b6 = fade finished.
fade_tick:
        ; b4:7830 INC fade_timer
        inc a:fade_timer
        ; b4:7833 LDA fade_timer
        lda a:fade_timer
        ; b4:7836 CMPA #$20 ; 32 frames per step
        cmp #$20
        ; b4:7838 BNE b4_loc_7886
        beq *+5
        jmp b4_loc_7886
        ; b4:783A CLR fade_timer ; next step
        stz a:fade_timer
        ; b4:783D INC fade_step
        inc a:fade_step
        ; b4:7840 LDA fade_step
        lda a:fade_step
        ; b4:7843 CMPA #$06 ; step 6: all sets shown
        cmp #$06
        ; b4:7845 BCS b4_loc_7859
        bcc b4_loc_7859
        ; b4:7847 LDA fade_state
        lda a:fade_state
        ; b4:784A ORA #$01 ; fade finished
        ora #$01
        ; b4:784C STA fade_state
        sta a:fade_state
        ; b4:784F LDA ending_flags
        lda a:ending_flags
        ; b4:7852 ORA #$40 ; lets the staff roll start (b3:7590)
        ora #$40
        ; b4:7854 STA ending_flags
        sta a:ending_flags
        ; b4:7857 BRA b4_loc_7886
        jmp b4_loc_7886
b4_loc_7859:
        ; b4:7859 LDX #fade_sets ; X = colours of the step
        ldx #<(fade_sets)
        stx z:rX
        ldx #>(fade_sets)
        stx z:rX+1
        ; b4:785C LDB fade_step
        ldx a:fade_step
        stx z:rB
        ; b4:785F LSLB
        asl z:rB
        ; b4:7860 LDX B,X
        ldy z:rB
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b4:7862 LDY #fade_rows
        ldx #<(fade_rows)
        stx z:rY
        ldx #>(fade_rows)
        stx z:rY+1
        ; b4:7866 LDA ,Y+ ; 5 rows
        lda (rY)
        inc z:rY
        bne L466_
        inc z:rY+1
L466_:
        ; b4:7868 STA <tmp0
        sta z:tmp0
b4_loc_786A:
        ; b4:786A LDD ,Y++ ; palette address of the row
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L467_
        inc z:rY+1
L467_:
        inc z:rY
        bne L468_
        inc z:rY+1
L468_:
        ; b4:786C PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b4:786E TFR D,Y
        ldx z:rB
        stx z:rY
        sta z:rY+1
        ; b4:7870 LDA #$10 ; 16 colours per row
        lda #$10
        ; b4:7872 STA <tmp1
        sta z:tmp1
b4_loc_7874:
        ; b4:7874 LDD ,X++ ; A = green and red, B = blue
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L469_
        inc z:rX+1
L469_:
        inc z:rX
        bne L470_
        inc z:rX+1
L470_:
        ; b4:7876 STB >pal_offset,Y ; blue half of the palette, $200 above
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
        jsr pal_touchY
        ; b4:787A STA ,Y+ ; green and red
        sta (rY)
        inc z:rY
        bne L471_
        inc z:rY+1
L471_:
        ; b4:787C DEC <tmp1
        dec z:tmp1
        ; b4:787E BNE b4_loc_7874
        bne b4_loc_7874
        ; b4:7880 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b4:7882 DEC <tmp0 ; next row
        dec z:tmp0
        ; b4:7884 BNE b4_loc_786A
        bne b4_loc_786A
b4_loc_7886:
        ; b4:7886 RTS
        rts

; Loads the colours of the title letters for brightness step $0AF8 (0-5) into the palette rows $1010 and $1070, straight into
; the palette RAM. Used for the fade in of the title (b0:49CE), one step every 12 frames.
intro_palette_load:
        ; b4:7BBE LDX #intro_pal_row1 ; row 1
        ldx #<(intro_pal_row1)
        stx z:rX
        ldx #>(intro_pal_row1)
        stx z:rX+1
        ; b4:7BC1 LDB trap_door_flags ; step
        ldx a:trap_door_flags
        stx z:rB
        ; b4:7BC4 LSLB
        asl z:rB
        ; b4:7BC5 LDX B,X
        ldy z:rB
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b4:7BC7 LDY #palette_lo+$10
        ldx #<(palette_lo+$10)
        stx z:rY
        ldx #>(palette_lo+$10)
        stx z:rY+1
b4_loc_7BCB:
        ; b4:7BCB LDD ,X++ ; 0GRB: A = green, B = red and blue
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L472_
        inc z:rX+1
L472_:
        inc z:rX
        bne L473_
        inc z:rX+1
L473_:
        ; b4:7BCD STB >pal_offset,Y ; blue in the low nibble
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
        jsr pal_touchY
        ; b4:7BD1 LSLB  ; shift D left by 4: A = green * 16 + red
        asl z:rB
        ; b4:7BD2 ROLA
        rol a
        ; b4:7BD3 LSLB
        asl z:rB
        ; b4:7BD4 ROLA
        rol a
        ; b4:7BD5 LSLB
        asl z:rB
        ; b4:7BD6 ROLA
        rol a
        ; b4:7BD7 LSLB
        asl z:rB
        ; b4:7BD8 ROLA
        rol a
        ; b4:7BD9 STA ,Y+ ; green and red half of the palette
        sta (rY)
        inc z:rY
        bne L474_
        inc z:rY+1
L474_:
        ; b4:7BDB CMPY #$1020 ; 16 colours
        ldx z:rY+1
        cpx #$10
        bne L475_
        ldx z:rY
        cpx #$20
L475_:
        ; b4:7BDF BNE b4_loc_7BCB
        bne b4_loc_7BCB
        ; b4:7BE1 LDX #intro_pal_row7 ; the same for row 7 with its own table, which names the same colours
        ldx #<(intro_pal_row7)
        stx z:rX
        ldx #>(intro_pal_row7)
        stx z:rX+1
        ; b4:7BE4 LDB trap_door_flags
        ldx a:trap_door_flags
        stx z:rB
        ; b4:7BE7 LSLB
        asl z:rB
        ; b4:7BE8 LDX B,X
        ldy z:rB
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b4:7BEA LDY #palette_lo+$70
        ldx #<(palette_lo+$70)
        stx z:rY
        ldx #>(palette_lo+$70)
        stx z:rY+1
b4_loc_7BEE:
        ; b4:7BEE LDD ,X++
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        inc z:rX
        bne L476_
        inc z:rX+1
L476_:
        inc z:rX
        bne L477_
        inc z:rX+1
L477_:
        ; b4:7BF0 STB >pal_offset,Y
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
        jsr pal_touchY
        ; b4:7BF4 LSLB  ; shift D left by 4
        asl z:rB
        ; b4:7BF5 ROLA
        rol a
        ; b4:7BF6 LSLB
        asl z:rB
        ; b4:7BF7 ROLA
        rol a
        ; b4:7BF8 LSLB
        asl z:rB
        ; b4:7BF9 ROLA
        rol a
        ; b4:7BFA LSLB
        asl z:rB
        ; b4:7BFB ROLA
        rol a
        ; b4:7BFC STA ,Y+
        sta (rY)
        inc z:rY
        bne L478_
        inc z:rY+1
L478_:
        ; b4:7BFE CMPY #$1080 ; 16 colours
        ldx z:rY+1
        cpx #$10
        bne L479_
        ldx z:rY
        cpx #$80
L479_:
        ; b4:7C02 BNE b4_loc_7BEE
        bne b4_loc_7BEE
        ; b4:7C04 RTS
        rol a
        eor #1
        ror a
        rts
