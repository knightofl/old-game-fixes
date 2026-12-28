; CODE0: translated from the arcade code b4:7D9D - b4:7E3A

; Animated fires in the background of mission 4, once per frame while mission 4 runs. bg_anim_state b7 = records set up.
bg_anim_update:
        ; b4:7D9D JSR bg_anim_init ; sets the records up when the camera is there
        jsr bg_anim_init
        ; b4:7DA0 LDA bg_anim_state
        lda a:bg_anim_state
        ; b4:7DA3 BPL b4_loc_7DAE ; not yet
        bpl b4_loc_7DAE
        ; b4:7DA5 JSR bg_anim_visible ; which of the two are in the view
        jsr bg_anim_visible
        ; b4:7DA8 JSR bg_anim_step
        jsr bg_anim_step
        ; b4:7DAB JSR bg_anim_draw
        jsr far_s_bg_anim_draw
b4_loc_7DAE:
        ; b4:7DAE RTS
        rts

; Once, from cam_x $1500 on (the start of mission 4): sets up the two animated objects, each 2 x 3 tiles.
; Record, 8 bytes: +0 b7 used, b6 = left edge not right of the view, b5 = right edge not left of the view;
; +1 word X, +3 word Y (lower edge), +5 frame counter, +6 animation step 0-3, +7 width $20
bg_anim_init:
        ; b4:7DAF LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b4:7DB1 CMPD #$1500 ; left limit of mission 4
        cmp #$15
        bne L480_
        ldx z:rB
        cpx #$00
L480_:
        ; b4:7DB5 BCS b4_loc_7DE2
        bcs *+5
        jmp b4_loc_7DE2
        ; b4:7DB7 LDA bg_anim_state
        lda a:bg_anim_state
        ; b4:7DBA BMI b4_loc_7DE2 ; already done
        bpl *+5
        jmp b4_loc_7DE2
        ; b4:7DBC LDX #bg_anim_recs ; X = record, Y = positions
        ldx #<(bg_anim_recs)
        stx z:rX
        ldx #>(bg_anim_recs)
        stx z:rX+1
        ; b4:7DBF LDY #bg_anim_pos
        ldx #<(bg_anim_pos)
        stx z:rY
        ldx #>(bg_anim_pos)
        stx z:rY+1
b4_loc_7DC3:
        ; b4:7DC3 LDA #$80 ; in use
        lda #$80
        ; b4:7DC5 STA ,X
        sta (rX)
        ; b4:7DC7 LDD ,Y++ ; X of the object
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L481_
        inc z:rY+1
L481_:
        inc z:rY
        bne L482_
        inc z:rY+1
L482_:
        ; b4:7DC9 STD <<1,X
        ldy #1
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b4:7DCB LDD ,Y++ ; Y of the object
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L483_
        inc z:rY+1
L483_:
        inc z:rY
        bne L484_
        inc z:rY+1
L484_:
        ; b4:7DCD STD <<3,X
        ldy #3
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b4:7DCF LDA #$20 ; width in pixels
        lda #$20
        ; b4:7DD1 STA <<7,X
        ldy #7
        sta (rX),y
        ; b4:7DD3 LEAX <<8,X
        tay
        clc
        lda z:rX
        adc #8
        sta z:rX
        bcc L485_
        inc z:rX+1
L485_:
        tya
        ; b4:7DD5 CMPX #$0ACD ; end of the 2 records
        ldx z:rX+1
        cpx #$0A
        bne L486_
        ldx z:rX
        cpx #$CD
L486_:
        ; b4:7DD8 BNE b4_loc_7DC3
        bne b4_loc_7DC3
        ; b4:7DDA LDA bg_anim_state ; done
        lda a:bg_anim_state
        ; b4:7DDD ORA #$80
        ora #$80
        ; b4:7DDF STA bg_anim_state
        sta a:bg_anim_state
b4_loc_7DE2:
        ; b4:7DE2 RTS
        rol a
        eor #1
        ror a
        rts

; Sets b6 and b5 of the records from cam_x; both set = object at least partly in the view
bg_anim_visible:
        ; b4:7DE3 LDX #bg_anim_recs
        ldx #<(bg_anim_recs)
        stx z:rX
        ldx #>(bg_anim_recs)
        stx z:rX+1
b4_loc_7DE6:
        ; b4:7DE6 LDA ,X
        lda (rX)
        ; b4:7DE8 ANDA #$9F ; clear b6 and b5
        and #$9F
        ; b4:7DEA STA ,X
        sta (rX)
        ; b4:7DEC LDD <<1,X ; distance from the left side of the view, unsigned: also false when the object starts left of it
        ldy #2
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b4:7DEE SUBD <cam_x
        tax
        sec
        lda z:rB
        sbc z:cam_x+1
        sta z:rB
        txa
        sbc z:cam_x
        ; b4:7DF0 CMPD #$0100
        cmp #$01
        bne L487_
        ldx z:rB
        cpx #$00
L487_:
        ; b4:7DF4 BHI b4_loc_7DFC ; more than 256 pixels
        beq L488_
        bcs b4_loc_7DFC
L488_:
        ; b4:7DF6 LDA ,X
        lda (rX)
        ; b4:7DF8 ORA #$40 ; left edge inside the view
        ora #$40
        ; b4:7DFA STA ,X
        sta (rX)
b4_loc_7DFC:
        ; b4:7DFC CLRA  ; right edge = X + width
        cla
        ; b4:7DFD LDB <<7,X
        tax
        ldy #7
        lda (rX),y
        sta z:rB
        sax
        ; b4:7DFF ADDD <<1,X
        tax
        clc
        lda z:rB
        ldy #2
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b4:7E01 CMPD <cam_x
        cmp z:cam_x
        bne L489_
        ldx z:rB
        cpx z:cam_x+1
L489_:
        ; b4:7E04 BCS b4_loc_7E0C ; already scrolled out on the left
        bcc b4_loc_7E0C
        ; b4:7E06 LDA ,X
        lda (rX)
        ; b4:7E08 ORA #$20 ; right edge not passed
        ora #$20
        ; b4:7E0A STA ,X
        sta (rX)
b4_loc_7E0C:
        ; b4:7E0C LEAX <<8,X
        tay
        clc
        lda z:rX
        adc #8
        sta z:rX
        bcc L490_
        inc z:rX+1
L490_:
        tya
        ; b4:7E0E CMPX #$0ACD ; 2 records
        ldx z:rX+1
        cpx #$0A
        bne L491_
        ldx z:rX
        cpx #$CD
L491_:
        ; b4:7E11 BNE b4_loc_7DE6
        bne b4_loc_7DE6
        ; b4:7E13 RTS
        rts

; Objects with both bits set: next animation step every 5 frames, 4 steps (pictures 0, 1, 2, 1)
bg_anim_step:
        ; b4:7E14 LDX #bg_anim_recs
        ldx #<(bg_anim_recs)
        stx z:rX
        ldx #>(bg_anim_recs)
        stx z:rX+1
b4_loc_7E17:
        ; b4:7E17 LDA ,X
        lda (rX)
        ; b4:7E19 EORA #$60 ; 0 when both visibility bits are set
        eor #$60
        ; b4:7E1B ANDA #$60
        and #$60
        ; b4:7E1D BNE b4_loc_7E33 ; not fully in the view: the picture stands still
        bne b4_loc_7E33
        ; b4:7E1F INC <<5,X ; frame counter
        ldy #5
        lda (rX),y
        inc a
        sta (rX),y
        ; b4:7E21 LDA <<5,X
        ldy #5
        lda (rX),y
        ; b4:7E23 CMPA #$05 ; 5 frames per step
        cmp #$05
        ; b4:7E25 BNE b4_loc_7E33
        bne b4_loc_7E33
        ; b4:7E27 CLR <<5,X
        ldy #5
        cla
        sta (rX),y
        ; b4:7E29 INC <<6,X ; next step, 0-3 for ever
        ldy #6
        lda (rX),y
        inc a
        sta (rX),y
        ; b4:7E2B LDA <<6,X
        ldy #6
        lda (rX),y
        ; b4:7E2D CMPA #$04
        cmp #$04
        ; b4:7E2F BNE b4_loc_7E33
        bne b4_loc_7E33
        ; b4:7E31 CLR <<6,X
        ldy #6
        cla
        sta (rX),y
b4_loc_7E33:
        ; b4:7E33 LEAX <<8,X
        tay
        clc
        lda z:rX
        adc #8
        sta z:rX
        bcc L492_
        inc z:rX+1
L492_:
        tya
        ; b4:7E35 CMPX #$0ACD ; 2 records
        ldx z:rX+1
        cpx #$0A
        bne L493_
        ldx z:rX
        cpx #$CD
L493_:
        ; b4:7E38 BNE b4_loc_7E17
        bne b4_loc_7E17
        ; b4:7E3A RTS
        rol a
        eor #1
        ror a
        rts
