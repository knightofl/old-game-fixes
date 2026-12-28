; CODE0: translated from the arcade code b1:4100 - b1:411C

; Enter object X in the list of things to draw in this frame. In: X object. All registers kept.
; Ignored when 16 are listed already or when the pose is $7F (invisible).
draw_list_add:
        ; b1:4100 PSHS Y,B,A ; keeps A, B and Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b1:4102 LDY #draw_list
        ldx #<(draw_list)
        stx z:rY
        ldx #>(draw_list)
        stx z:rY+1
        ; b1:4106 LDA draw_list_n ; length in bytes = offset of the free place
        lda a:draw_list_n
        ; b1:4109 CMPA #$20 ; $20 bytes = 16 pointers
        cmp #$20
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:410B BCC b1_loc_411C ; list full: this object is not drawn in this frame
        bcc b1_loc_411C
        ; b1:410D LDB <<2,X
        tax
        ldy #2
        lda (rX),y
        sta z:rB
        sax
        ; b1:410F ANDB #$7F ; b7 of the pose is the facing
        tax
        lda z:rB
        and #$7F
        sta z:rB
        sax
        ; b1:4111 CMPB #$7F
        ldx z:rB
        cpx #$7F
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4113 BEQ b1_loc_411C ; invisible
        beq b1_loc_411C
        ; b1:4115 STX A,Y
        tay
        tax
        lda z:rX+1
        sta (rY),y
        lda z:rX
        iny
        sta (rY),y
        txa
        ; b1:4117 ADDA #$02 ; one pointer = 2 bytes
        clc
        adc #$02
        ; b1:4119 STA draw_list_n
        sta a:draw_list_n
        tax
b1_loc_411C:
        ; b1:411C PULS A,B,Y,PC
        php
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        rts
