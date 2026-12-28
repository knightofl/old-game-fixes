; CODE0: translated from the arcade code b5:5391 - b5:55A8

; Takes player X out of the game when he is more than 32 pixels beside the picture or more than 40 below it (in play: falls from the containers
; and from the platform of mission 1). Also keeps his feet below the upper edge. Out: b7 of +$4C = lost, record switched off.
player_leave_screen:
        ; b5:5391 LEAS <<-4,S ; ,S = height on the screen
        phx
        phx
        phx
        phx
        ; b5:5393 LDD <<8,X ; height on the screen = y + z
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5395 ADDD <<6,X
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b5:5397 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b5:5399 LDD <cam_y ; upper edge: cam_y counts upwards from the lower edge
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b5:539B ADDD #$00FF
        tax
        clc
        lda z:rB
        adc #$FF
        sta z:rB
        txa
        adc #$00
        ; b5:539E CMPD ,S
        tsx
        cmp a:$2101+0,x
        bne L506_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L506_:
        ; b5:53A1 BCC b5_loc_53A7 ; below the upper edge: fine
        bcs b5_loc_53A7
        ; b5:53A3 SUBD <<6,X ; z = upper edge - y
        tax
        sec
        lda z:rB
        ldy #7
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b5:53A5 STD <<8,X ; feet lowered to the upper edge
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b5_loc_53A7:
        ; b5:53A7 LDD <cam_x ; 32 pixels left of the picture
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:53A9 ADDD #$FFE0 ; 32 pixels left of the screen
        tax
        clc
        lda z:rB
        adc #$E0
        sta z:rB
        txa
        adc #$FF
        tax
        ; b5:53AC BMI leave_screen_exit ; camera still at the very left (x below 32): no further tests at all
        bmi leave_screen_exit
        ; b5:53AE CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L507_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L507_:
        ; b5:53B1 BCC leave_screen_lost ; player is left of it: lost
        bcs leave_screen_lost
        ; b5:53B3 ADDD #$0140 ; $120 = 32 pixels right of the picture
        tax
        clc
        lda z:rB
        adc #$40
        sta z:rB
        txa
        adc #$01
        ; b5:53B6 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L508_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L508_:
        ; b5:53B9 BCS leave_screen_lost ; player is right of it: lost
        bcc leave_screen_lost
        ; b5:53BB LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:53BD ADDD <<6,X
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b5:53BF ADDD #$0028 ; 40 pixels of tolerance
        tax
        clc
        lda z:rB
        adc #$28
        sta z:rB
        txa
        adc #$00
        ; b5:53C2 CMPD <cam_y ; carry set = below the lower edge
        cmp z:cam_y
        bne L509_
        ldx z:rB
        cpx z:cam_y+1
L509_:
        rol a
        eor #1
        ror a
        ; b5:53C5 BCS leave_screen_lost
        bcs leave_screen_lost
leave_screen_exit:
        ; b5:53C7 LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b5:53C9 RTS
        rts
leave_screen_lost:
        ; b5:53CA CLR ,X ; record free
        cla
        sta (rX)
        clc
        ; b5:53CC LDA <$4C,X ; status of the player
        ldy #76
        lda (rX),y
        ; b5:53CF ORA #$80 ; b7 = life lost, $849C takes one life and calls b5:53D6
        ora #$80
        ; b5:53D1 STA <$4C,X
        ldy #76
        sta (rX),y
        ; b5:53D4 BRA leave_screen_exit
        bra leave_screen_exit

; Empty; called through $FD70 at the start of the player attacks ($942A, $98E2, $99B1).
b5_nop_55a8:
        ; b5:55A8 RTS
        rts
