; CODE4: translated from the arcade code b5:55D4 - b5:5691

; X takes hold of U from behind if everything fits. In: X = holder, U = object to hold.
; Out: carry set = done: X in state 9, U in state $0A, +$2D of both = partner. Carry clear = no.
grab_try:
        ; b5:55D4 PSHS U,Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b5:55D6 LEAS <<-6,S ; ,S = scratch, ,S+2 = side of U
        phx
        phx
        phx
        phx
        phx
        phx
        ; b5:55D8 LDA <$1B,X ; own state
        ldy #27
        lda (rX),y
        ; b5:55DB ANDA #$3F
        and #$3F
        ; b5:55DD CMPA #$08 ; states 0-7 have an entry
        cmp #$08
        ; b5:55DF LBCC grab_try_no
        bcc *+5
        jmp grab_try_no
        ; b5:55E3 LDY #grab_own_state ; own state must be free for it
        ldx #<(grab_own_state)
        stx z:rY
        ldx #>(grab_own_state)
        stx z:rY+1
        ; b5:55E7 LDA A,Y
        tay
        lda (rY),y
        ; b5:55E9 LBNE grab_try_no
        beq *+5
        jmp grab_try_no
        ; b5:55ED LDA ,U ; victim must be active and in play
        lda (rU)
        ; b5:55EF ANDA #$C0
        and #$C0
        ; b5:55F1 CMPA #$C0 ; b7 active, b6 in play
        cmp #$C0
        ; b5:55F3 LBNE grab_try_no
        beq *+5
        jmp grab_try_no
        ; b5:55F7 LDY #grab_type_tbl
        ldx #<(grab_type_tbl)
        stx z:rY
        ldx #>(grab_type_tbl)
        stx z:rY+1
        ; b5:55FB LDA <<1,U ; type to index
        ldy #1
        lda (rU),y
        ; b5:55FD CMPA #$02 ; players: refused
        cmp #$02
        ; b5:55FF LBCS grab_try_no
        bcs *+5
        jmp grab_try_no
        ; b5:5603 CMPA #$22
        cmp #$22
        ; b5:5605 BCS b5_loc_5609
        bcc b5_loc_5609
        ; b5:5607 SUBA #$17 ; $22 -> $0B
        sec
        sbc #$17
b5_loc_5609:
        ; b5:5609 SUBA #$02
        sec
        sbc #$02
        ; b5:560B LDA A,Y ; 0 = this type can be held
        tay
        lda (rY),y
        ; b5:560D BNE grab_try_no
        beq *+5
        jmp grab_try_no
        ; b5:560F LDA <$1B,U ; state of U
        ldy #27
        lda (rU),y
        ; b5:5612 LDY #grab_target_state
        ldx #<(grab_target_state)
        stx z:rY
        ldx #>(grab_target_state)
        stx z:rY+1
        ; b5:5616 ANDA #$3F
        and #$3F
        ; b5:5618 CMPA #$0A ; only states 0-9 have an entry
        cmp #$0A
        ; b5:561A BCC grab_try_no
        bcc *+5
        jmp grab_try_no
        ; b5:561C LDA A,Y
        tay
        lda (rY),y
        ; b5:561E BNE grab_try_no
        beq *+5
        jmp grab_try_no
        ; b5:5620 LDD <<8,U ; height
        ldy #9
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b5:5622 CMPD <<8,X ; same floor
        ldy #8
        cmp (rX),y
        bne L542_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L542_:
        ; b5:5625 BNE grab_try_no
        beq *+5
        jmp grab_try_no
        ; b5:5627 LDD <<6,U ; depth
        ldy #7
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b5:5629 SUBD <<6,X
        tax
        sec
        lda z:rB
        ldy #7
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        tax
        ; b5:562B BPL b5_loc_5634 ; absolute value
        bpl b5_loc_5634
        ; b5:562D STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b5:562F LDD #$0000
        stz z:rB
        lda #$00
        ; b5:5632 SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
b5_loc_5634:
        ; b5:5634 CMPD #$0006 ; less than 6 pixels
        cmp #$00
        bne L543_
        ldx z:rB
        cpx #$06
L543_:
        ; b5:5638 BCC grab_try_no
        bcc *+5
        jmp grab_try_no
        ; b5:563A CLR <<2,S ; ,S+2 = $80 when U is on the left
        tsx
        stz a:$2101+2,x
        ; b5:563C LDD <<4,U ; across
        ldy #5
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b5:563E SUBD <<4,X
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        tax
        ; b5:5640 BPL b5_loc_564D ; absolute value
        bpl b5_loc_564D
        ; b5:5642 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b5:5644 LDA #$80
        lda #$80
        ; b5:5646 STA <<2,S
        tsx
        sta a:$2101+2,x
        ; b5:5648 LDD #$0000
        stz z:rB
        lda #$00
        ; b5:564B SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
b5_loc_564D:
        ; b5:564D CMPD #$0010 ; less than 16 pixels
        cmp #$00
        bne L544_
        ldx z:rB
        cpx #$10
L544_:
        ; b5:5651 BCC grab_try_no
        bcs grab_try_no
        ; b5:5653 LDA <<3,X ; both must look the same way ...
        ldy #3
        lda (rX),y
        ; b5:5655 EORA <<3,U
        ldy #3
        eor (rU),y
        ; b5:5657 BNE grab_try_no
        bne grab_try_no
        ; b5:5659 LDA <<3,X ; ... and U must be on the side X looks to: X stands behind its back
        ldy #3
        lda (rX),y
        ; b5:565B EORA <<2,S
        tsx
        eor a:$2101+2,x
        ; b5:565D BNE grab_try_no
        bne grab_try_no
        ; b5:565F LDA <$1B,U ; state of the victim
        ldy #27
        lda (rU),y
        ; b5:5662 ANDA #$3F
        and #$3F
        ; b5:5664 CMPA #$09 ; U itself holds somebody (the other player) from behind:
        cmp #$09
        ; b5:5666 BNE grab_try_link
        bne grab_try_link
        ; b5:5668 LDY <$2D,U ; not reached in play, needs a grab in the back of an enemy who holds the other player: free that one
        ldy #45
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        ; b5:566C LDA #$00 ; state 0
        lda #$00
        ; b5:566E STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b5:5671 LDA <$16,Y ; its hold bits b1, b2 off
        ldy #22
        lda (rY),y
        ; b5:5674 ANDA #$F9
        and #$F9
        ; b5:5676 STA <$16,Y
        ldy #22
        sta (rY),y
grab_try_link:
        ; b5:5679 LDA #$09 ; X: state 9 = holds from behind
        lda #$09
        ; b5:567B STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:567E LDA #$0A ; U: state $0A = held
        lda #$0A
        ; b5:5680 STA <$1B,U
        ldy #27
        sta (rU),y
        ; b5:5683 STX <$2D,U ; partners point to each other
        tax
        lda z:rX+1
        ldy #45
        sta (rU),y
        lda z:rX
        iny
        sta (rU),y
        txa
        ; b5:5686 STU <$2D,X
        tax
        lda z:rU+1
        ldy #45
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
        ; b5:5689 ORCC #$01 ; carry set = got it
        sec
        ; b5:568B BRA b5_loc_568F
        bra b5_loc_568F
grab_try_no:
        ; b5:568D ANDCC #$FE ; carry clear
        clc
b5_loc_568F:
        ; b5:568F LEAS <<6,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #6
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b5:5691 PULS Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts
