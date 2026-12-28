; CODE5: translated from the arcade code b0:79EB - b0:7E2F

; Once per pass: all items in the picture against both players and the nine enemies. All registers kept.
items_check:
        ; b0:79EB PSHS U,Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        ; b0:79ED LDY #items
        ldx #<(items)
        stx z:rY
        ldx #>(items)
        stx z:rY+1
b0_loc_79F1:
        ; b0:79F1 LDA ,Y
        lda (rY)
        ; b0:79F3 BPL b0_loc_7A74 ; b7 clear: record not in use
        bmi *+5
        jmp b0_loc_7A74
        ; b0:79F5 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:79F7 LDX #item_skip_tbl
        ldx #<(item_skip_tbl)
        stx z:rX
        ldx #>(item_skip_tbl)
        stx z:rX+1
        ; b0:79FA LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b0:79FD ANDA #$1F ; kind without the flags
        and #$1F
        ; b0:79FF LDA A,X
        tay
        lda (rX),y
        ; b0:7A01 PULS X ; kind that takes no part
        php
        ply
        sty z:rT
        plx
        stx z:rX+1
        plx
        stx z:rX
        ldy z:rT
        phy
        plp
        ; b0:7A03 BNE b0_loc_7A74 ; kind takes no part
        beq *+5
        jmp b0_loc_7A74
        ; b0:7A05 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b0:7A07 ANDA #$7F
        and #$7F
        ; b0:7A09 CMPA #$7F ; $7F = invisible
        cmp #$7F
        ; b0:7A0B BEQ b0_loc_7A74 ; not drawn
        bne *+5
        jmp b0_loc_7A74
        ; b0:7A0D LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:7A10 ANDA #$7F
        and #$7F
        ; b0:7A12 CMPA #$03
        cmp #$03
        ; b0:7A14 BEQ b0_loc_7A74 ; state 3 = burning dynamite on the ground
        bne *+5
        jmp b0_loc_7A74
        ; b0:7A16 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:7A18 CMPD <<4,Y ; left edge of the picture against x of the item
        ldy #4
        cmp (rY),y
        bne L197_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L197_:
        ; b0:7A1B BCC b0_loc_7A74 ; left of the picture
        bcc *+5
        jmp b0_loc_7A74
        ; b0:7A1D ADDD #$0100 ; right edge
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$01
        ; b0:7A20 CMPD <<4,Y
        ldy #4
        cmp (rY),y
        bne L198_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L198_:
        ; b0:7A23 BCS b0_loc_7A74 ; right of the picture
        bcs *+5
        jmp b0_loc_7A74
        ; b0:7A25 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b0:7A28 ANDA #$3F ; with b5: a kind $0E that has it is not cleared
        and #$3F
        ; b0:7A2A CMPA #$0E ; the whip
        cmp #$0E
        ; b0:7A2C BNE b0_loc_7A3E ; kind $0E = whip: outside of pose $13 (the lash) the marks of the last lash are cleared
        bne b0_loc_7A3E
        ; b0:7A2E LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b0:7A30 ANDA #$7F
        and #$7F
        ; b0:7A32 CMPA #$13 ; lash
        cmp #$13
        ; b0:7A34 BEQ b0_loc_7A3E
        beq b0_loc_7A3E
        ; b0:7A36 LDA <$1D,Y
        ldy #29
        lda (rY),y
        ; b0:7A39 ANDA #$3F ; b7 = owner got his score
        and #$3F
        ; b0:7A3B STA <$1D,Y
        ldy #29
        sta (rY),y
b0_loc_7A3E:
        ; b0:7A3E LDA #$01 ; 1 = the object is a player
        lda #$01
        ; b0:7A40 STA <tmp0
        sta z:tmp0
        ; b0:7A42 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b0:7A45 LDA ,X
        lda (rX)
        ; b0:7A47 ANDA #$C0
        and #$C0
        ; b0:7A49 CMPA #$C0
        cmp #$C0
        ; b0:7A4B BNE b0_loc_7A50 ; player 1 is not in play
        bne b0_loc_7A50
        ; b0:7A4D JSR item_check
        jsr item_check
b0_loc_7A50:
        ; b0:7A50 LDA #$01
        lda #$01
        ; b0:7A52 STA <tmp0
        sta z:tmp0
        ; b0:7A54 LDX #player2
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; b0:7A57 LDA ,X
        lda (rX)
        ; b0:7A59 ANDA #$C0
        and #$C0
        ; b0:7A5B CMPA #$C0
        cmp #$C0
        ; b0:7A5D BNE b0_loc_7A62 ; player 2 is not in play
        bne b0_loc_7A62
        ; b0:7A5F JSR item_check
        jsr item_check
b0_loc_7A62:
        ; b0:7A62 LDA #$02 ; 2 = the object is an enemy
        lda #$02
        ; b0:7A64 STA <tmp0
        sta z:tmp0
        ; b0:7A66 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
b0_loc_7A69:
        ; b0:7A69 JSR item_check
        jsr item_check
        ; b0:7A6C LEAX <$55,X
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L199_
        inc z:rX+1
L199_:
        tya
        ; b0:7A6F CMPX #$075B ; nine enemies
        ldx z:rX+1
        cpx #$07
        bne L200_
        ldx z:rX
        cpx #$5B
L200_:
        ; b0:7A72 BNE b0_loc_7A69
        bne b0_loc_7A69
b0_loc_7A74:
        ; b0:7A74 LEAY <$21,Y
        tay
        clc
        lda z:rY
        adc #33
        sta z:rY
        bcc L201_
        inc z:rY+1
L201_:
        tya
        ; b0:7A77 CMPY #$096B ; 16 items
        ldx z:rY+1
        cpx #$09
        bne L202_
        ldx z:rY
        cpx #$6B
L202_:
        ; b0:7A7B LBNE b0_loc_79F1
        beq *+5
        jmp b0_loc_79F1
        ; b0:7A7F PULS A,B,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Item Y against object X. In: tmp0 = 1 player, 2 enemy. X and Y kept.
item_check:
        ; b0:7A81 LDA ,X
        lda (rX)
        ; b0:7A83 LBPL b0_loc_7B0C ; object not active
        bmi *+5
        jmp b0_loc_7B0C
        ; b0:7A87 ANDA #$C0
        and #$C0
        ; b0:7A89 CMPA #$C0
        cmp #$C0
        ; b0:7A8B LBNE b0_loc_7B0C ; not in play
        beq *+5
        jmp b0_loc_7B0C
        ; b0:7A8F LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b0:7A92 ANDA #$1F
        and #$1F
        ; b0:7A94 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:7A96 LDY #item_skip_tbl
        ldx #<(item_skip_tbl)
        stx z:rY
        ldx #>(item_skip_tbl)
        stx z:rY+1
        ; b0:7A9A LDA A,Y
        tay
        lda (rY),y
        ; b0:7A9C PULS Y
        php
        ply
        sty z:rT
        plx
        stx z:rY+1
        plx
        stx z:rY
        ldy z:rT
        phy
        plp
        ; b0:7A9E BNE b0_loc_7B0C ; kind takes no part; tested by the caller already
        beq *+5
        jmp b0_loc_7B0C
        ; b0:7AA0 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b0:7AA2 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L203_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L203_:
        ; b0:7AA5 BCC b0_loc_7B0C ; object is left of the picture
        bcc *+5
        jmp b0_loc_7B0C
        ; b0:7AA7 ADDD #$0130 ; up to 48 pixels outside of the right edge
        tax
        clc
        lda z:rB
        adc #$30
        sta z:rB
        txa
        adc #$01
        ; b0:7AAA CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L204_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L204_:
        ; b0:7AAD BCS b0_loc_7B0C ; object is too far right
        bcs *+5
        jmp b0_loc_7B0C
        ; b0:7AAF LDA <tmp0
        lda z:tmp0
        ; b0:7AB1 BEQ b0_loc_7ABB ; 0 would mean: test the state. Never taken, both callers give 1 or 2
        beq b0_loc_7ABB
        ; b0:7AB3 CMPY <$1F,X ; compares energy and damage of X with the address of the item; the owner +$1F of the item was meant (CMPX $1F,Y), so the owner is not left out
        tax
        lda z:rY+1
        ldy #31
        cmp (rX),y
        bne L205_
        lda z:rY
        iny
        cmp (rX),y
L205_:
        sax
        ; b0:7AB7 BEQ b0_loc_7B0C ; practically never equal, see above
        bne *+5
        jmp b0_loc_7B0C
        ; b0:7AB9 BRA b0_loc_7AC4
        bra b0_loc_7AC4
b0_loc_7ABB:
        ; b0:7ABB LDA <$1B,X ; never executed: state 3 (dazed) would be left out
        ldy #27
        lda (rX),y
        ; b0:7ABE ANDA #$7F
        and #$7F
        ; b0:7AC0 CMPA #$03
        cmp #$03
        ; b0:7AC2 BEQ b0_loc_7B0C
        beq b0_loc_7B0C
b0_loc_7AC4:
        ; b0:7AC4 JSR item_boxes
        jsr item_boxes
        ; b0:7AC7 BCC b0_loc_7B0C ; one of the two has no box in this pose
        bcc b0_loc_7B0C
        ; b0:7AC9 JSR item_overlap
        jsr item_overlap
        ; b0:7ACC BCS b0_loc_7AD3 ; they touch
        bcs b0_loc_7AD3
        ; b0:7ACE JSR item_hit_in_flight ; no contact: the player may have hit the item in flight
        jsr item_hit_in_flight
        ; b0:7AD1 BRA b0_loc_7B0C
        bra b0_loc_7B0C
b0_loc_7AD3:
        ; b0:7AD3 JSR item_contact ; effect by kind
        jsr item_contact
        ; b0:7AD6 LDA <$34,X
        ldy #52
        lda (rX),y
        ; b0:7AD9 BPL b0_loc_7B0C ; nothing noted: only the kinds that can be picked up or knock down go on
        bpl b0_loc_7B0C
        ; b0:7ADB LDA <$34,X
        ldy #52
        lda (rX),y
        ; b0:7ADE ANDA #$FD ; +$34 b1 = the item moves
        and #$FD
        ; b0:7AE0 STA <$34,X
        ldy #52
        sta (rX),y
        ; b0:7AE3 LDA <$34,Y ; +$34 of an item lies in the record behind it (its +$13), items are $21 long
        ldy #52
        lda (rY),y
        ; b0:7AE6 ANDA #$FE
        and #$FE
        ; b0:7AE8 STA <$34,Y
        ldy #52
        sta (rY),y
        ; b0:7AEB LDB <$1B,Y
        ldy #27
        lda (rY),y
        sta z:rB
        ; b0:7AEE ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; b0:7AF0 CMPB #$02 ; state 2 = thrown, flies
        ldx z:rB
        cpx #$02
        ; b0:7AF2 BNE b0_loc_7AFC ; not thrown
        bne b0_loc_7AFC
        ; b0:7AF4 LDA <$34,Y
        ldy #52
        lda (rY),y
        ; b0:7AF7 ORA #$01 ; b0 = the item flies, bank 5 lets it hit players then
        ora #$01
        ; b0:7AF9 STA <$34,Y
        ldy #52
        sta (rY),y
b0_loc_7AFC:
        ; b0:7AFC PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:7AFE LDY #item_moving_tbl
        ldx #<(item_moving_tbl)
        stx z:rY
        ldx #>(item_moving_tbl)
        stx z:rY+1
        ; b0:7B02 LDA <$34,X ; b1 = the item moves, see b5:66F1 and b5:6730
        ldy #52
        lda (rX),y
        ; b0:7B05 ORA B,Y ; the table has 12 entries: the states $11 (knife that has hit) and $13 (kicked drum) read code, $A6 and $1B, with b1 set by chance
        ldy z:rB
        ora (rY),y
        ; b0:7B07 STA <$34,X
        ldy #52
        sta (rX),y
        ; b0:7B0A PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
b0_loc_7B0C:
        ; b0:7B0C RTS
        rts

; Item Y touches X: effect by kind. An item at rest (state 5) is only noted. X, Y kept.
item_contact:
        ; b0:7B2D PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:7B2F STY <ptr_0e ; for the routines, Y is needed for the table
        ldx z:rY
        stx z:ptr_0e+1
        ldx z:rY+1
        stx z:ptr_0e
        ; b0:7B32 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:7B35 ANDA #$7F
        and #$7F
        ; b0:7B37 CMPA #$05 ; state 5 = at rest
        cmp #$05
        ; b0:7B39 BNE b0_loc_7B40 ; not at rest
        bne b0_loc_7B40
        ; b0:7B3B JSR set_item_touched ; can be picked up
        jsr set_item_touched
        ; b0:7B3E BRA b0_loc_7B4C
        bra b0_loc_7B4C
b0_loc_7B40:
        ; b0:7B40 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b0:7B43 ANDA #$1F
        and #$1F
        ; b0:7B45 LSLA  ; 2 bytes per entry
        asl a
        ; b0:7B46 LDY #item_contact_tbl
        ldx #<(item_contact_tbl)
        stx z:rY
        ldx #>(item_contact_tbl)
        stx z:rY+1
        ; b0:7B4A JSR [A,Y]
        tax
        jsr JT_b0_7B4A
b0_loc_7B4C:
        ; b0:7B4C PULS X,Y,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Oil drum (kind 0): damage 6; whether it hits is decided in bank 5 by b1 of +$34 (item_hit).
item_contact_0:
        ; b0:7B6E LDA #$06
        lda #$06
        ; b0:7B70 STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7B73 JSR set_item_touched
        jsr set_item_touched
        ; b0:7B76 RTS
        rts

; Rock (kind 3): damage 6. A rock that moves; at rest it does not come here.
item_contact_3:
        ; b0:7B77 LDA #$06
        lda #$06
        ; b0:7B79 STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7B7C JSR set_item_touched
        jsr set_item_touched
        ; b0:7B7F RTS
        rts

; Box (kind 4): damage 5.
item_contact_4:
        ; b0:7B80 LDA #$05
        lda #$05
        ; b0:7B82 STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7B85 JSR set_item_touched
        jsr set_item_touched
        ; b0:7B88 RTS
        rts

; Dynamite (kind 5): in state 4 (explosion) damage $20 and knocked down, friend and foe; no contact in state 1 (ejected).
item_contact_5:
        ; b0:7B89 LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b0:7B8C LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:7B8F ANDA #$7F
        and #$7F
        ; b0:7B91 CMPA #$01 ; state 1 = just knocked out of the hand
        cmp #$01
        ; b0:7B93 BEQ b0_loc_7BB3
        beq b0_loc_7BB3
        ; b0:7B95 CMPA #$04 ; state 4 = explosion
        cmp #$04
        ; b0:7B97 BNE b0_loc_7BB0 ; not exploding: only noted
        bne b0_loc_7BB0
        ; b0:7B99 LDA #$20 ; half of the full energy of a player ($40)
        lda #$20
        ; b0:7B9B STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7B9E LDA #$01 ; state 1 = knocked down
        lda #$01
        ; b0:7BA0 STA <$23,X
        ldy #35
        sta (rX),y
        ; b0:7BA3 LDA #$01 ; reaction 1
        lda #$01
        ; b0:7BA5 STA <$22,X
        ldy #34
        sta (rX),y
        ; b0:7BA8 LDA #$10 ; 16 hits in a row: nobody stays on his feet
        lda #$10
        ; b0:7BAA STA <$25,X
        ldy #37
        sta (rX),y
        ; b0:7BAD JSR set_hit_pending ; carried out by damage_apply
        jsr set_hit_pending
b0_loc_7BB0:
        ; b0:7BB0 JSR set_item_touched
        jsr set_item_touched
b0_loc_7BB3:
        ; b0:7BB3 RTS
        rts

; Knife (kind 6): damage $10, except in state 1 (ejected).
item_contact_6:
        ; b0:7BB4 LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b0:7BB7 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:7BBA ANDA #$7F
        and #$7F
        ; b0:7BBC CMPA #$01 ; just knocked out of the hand
        cmp #$01
        ; b0:7BBE BEQ b0_loc_7BC8
        beq b0_loc_7BC8
        ; b0:7BC0 LDA #$10 ; bank 5 decides whether it hits
        lda #$10
        ; b0:7BC2 STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7BC5 JSR set_item_touched
        jsr set_item_touched
b0_loc_7BC8:
        ; b0:7BC8 RTS
        rts

; Bat (kind 7): only noted when it is lying (state 5); item_contact handles that state itself.
item_contact_7:
        ; b0:7BC9 LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b0:7BCC LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:7BCF ANDA #$7F
        and #$7F
        ; b0:7BD1 CMPA #$05
        cmp #$05
        ; b0:7BD3 BNE b0_loc_7BD8
        bne b0_loc_7BD8
        ; b0:7BD5 JSR set_item_touched ; never executed, see the header
        jsr set_item_touched
b0_loc_7BD8:
        ; b0:7BD8 RTS
        rts

; Statue with spear (kind 9, mission 3): damage $20, reaction 7, at once.
item_contact_9:
        ; b0:7BD9 LDA #$20
        lda #$20
        ; b0:7BDB STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7BDE LDA #$07 ; reaction 7
        lda #$07
        ; b0:7BE0 STA <$22,X
        ldy #34
        sta (rX),y
        ; b0:7BE3 LDA #$01 ; state 1 = knocked down
        lda #$01
        ; b0:7BE5 STA <$23,X
        ldy #35
        sta (rX),y
        ; b0:7BE8 JSR set_hit_pending ; without asking bank 5
        jsr set_hit_pending
        ; b0:7BEB JSR set_item_touched
        jsr set_item_touched
        ; b0:7BEE RTS
        rts

; Stone block out of the wall (kind $0B, mission 3): damage $14, reaction 7, at once.
item_contact_B:
        ; b0:7BEF LDA #$14
        lda #$14
        ; b0:7BF1 STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7BF4 LDA #$07 ; reaction 7
        lda #$07
        ; b0:7BF6 STA <$22,X
        ldy #34
        sta (rX),y
        ; b0:7BF9 LDA #$01 ; state 1 = knocked down
        lda #$01
        ; b0:7BFB STA <$23,X
        ldy #35
        sta (rX),y
        ; b0:7BFE JSR set_hit_pending
        jsr set_hit_pending
        ; b0:7C01 JSR set_item_touched
        jsr set_item_touched
        ; b0:7C04 RTS
        rts

; Whip (kind $0E): held by its owner (state 0) it hits in pose $13 with damage 3. A player who swings it gets the score once per lash.
item_contact_E:
        ; b0:7C05 LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b0:7C08 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:7C0B ANDA #$7F
        and #$7F
        ; b0:7C0D CMPA #$05 ; lying: only noted; item_contact has done that already
        cmp #$05
        ; b0:7C0F BEQ b0_loc_7C62 ; lies on the floor
        bne *+5
        jmp b0_loc_7C62
        ; b0:7C11 CMPA #$00 ; only while it is held
        cmp #$00
        ; b0:7C13 BNE b0_loc_7C65
        beq *+5
        jmp b0_loc_7C65
        ; b0:7C15 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b0:7C17 ANDA #$7F
        and #$7F
        ; b0:7C19 CMPA #$13 ; $13 = the lash is stretched out
        cmp #$13
        ; b0:7C1B BNE b0_loc_7C65 ; not the lash
        bne b0_loc_7C65
        ; b0:7C1D LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:7C1F ANDA #$3F
        and #$3F
        ; b0:7C21 CMPA #$08 ; players and types below 8 become dazed (state 3), the others are hit (state 1)
        cmp #$08
        ; b0:7C23 BCC b0_loc_7C2F ; type 8 and up
        bcs b0_loc_7C2F
        ; b0:7C25 LDB #$03
        ldx #$03
        stx z:rB
        ; b0:7C27 STB <$23,X
        lda z:rB
        ldy #35
        sta (rX),y
        ; b0:7C2A INC <$25,X ; one more hit in a row
        ldy #37
        lda (rX),y
        inc a
        sta (rX),y
        ; b0:7C2D BRA b0_loc_7C34
        bra b0_loc_7C34
b0_loc_7C2F:
        ; b0:7C2F LDA #$01
        lda #$01
        ; b0:7C31 STA <$23,X
        ldy #35
        sta (rX),y
b0_loc_7C34:
        ; b0:7C34 LDA #$03
        lda #$03
        ; b0:7C36 STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7C39 LDA #$00
        lda #$00
        ; b0:7C3B STA <$22,X ; reaction 0
        ldy #34
        sta (rX),y
        ; b0:7C3E PSHS Y,X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:7C40 LDX <$1F,Y ; X = owner
        ldy #31
        lda (rY),y
        sta z:rX+1
        iny
        lda (rY),y
        sta z:rX
        ; b0:7C43 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:7C45 CMPA #$01 ; only players
        cmp #$01
        ; b0:7C47 BHI b0_loc_7C5B ; enemy as owner: no score
        beq L206_
        bcs b0_loc_7C5B
L206_:
        ; b0:7C49 LDA <$1D,Y
        ldy #29
        lda (rY),y
        ; b0:7C4C BMI b0_loc_7C5B ; b7 of +$1D of the item = score given
        bmi b0_loc_7C5B
        ; b0:7C4E LDA #$0B ; score entry $0B
        lda #$0B
        ; b0:7C50 JSR score_add
        rol a
        eor #1
        ror a
        jsr score_add
        ; b0:7C53 LDA <$1D,Y
        ldy #29
        lda (rY),y
        ; b0:7C56 ORA #$80
        ora #$80
        ; b0:7C58 STA <$1D,Y
        ldy #29
        sta (rY),y
b0_loc_7C5B:
        ; b0:7C5B PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:7C5D JSR set_hit_pending ; also repeated in the following passes of the same lash
        jsr set_hit_pending
        ; b0:7C60 BNE b0_loc_7C65 ; always
        bne b0_loc_7C65
b0_loc_7C62:
        ; b0:7C62 JSR set_item_touched ; never executed, see above
        jsr set_item_touched
b0_loc_7C65:
        ; b0:7C65 RTS
        rts

; Bullet (kind $0F) of the last boss, players only: the damage is the whole energy, so one bullet kills.
item_contact_F:
        ; b0:7C66 LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b0:7C69 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:7C6B ANDA #$3F
        and #$3F
        ; b0:7C6D CMPA #$01
        cmp #$01
        ; b0:7C6F BHI b0_loc_7C8F ; enemies are not hit
        beq L207_
        bcs b0_loc_7C8F
L207_:
        ; b0:7C71 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b0:7C73 ANDA #$7F
        and #$7F
        ; b0:7C75 CMPA #$00 ; pose 0 = flying bullet
        cmp #$00
        ; b0:7C77 BNE b0_loc_7C8F
        bne b0_loc_7C8F
        ; b0:7C79 LDA <$1F,X ; damage = energy
        ldy #31
        lda (rX),y
        ; b0:7C7C STA <$20,X
        ldy #32
        sta (rX),y
        ; b0:7C7F LDA #$01 ; state 1, reaction 1
        lda #$01
        ; b0:7C81 STA <$23,X
        ldy #35
        sta (rX),y
        ; b0:7C84 LDA #$01
        lda #$01
        ; b0:7C86 STA <$22,X
        ldy #34
        sta (rX),y
        ; b0:7C89 JSR set_hit_pending
        jsr set_hit_pending
        ; b0:7C8C JSR set_item_touched ; bank 5 takes the bullet away (b5:68A2)
        jsr set_item_touched
b0_loc_7C8F:
        ; b0:7C8F RTS
        rts

; b0 of +$15 of X = hit pending, see damage_apply. Changes A.
set_hit_pending:
        ; b0:7C90 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b0:7C93 ORA #$01
        ora #$01
        ; b0:7C95 STA <$15,X
        ldy #21
        sta (rX),y
        tax
        ; b0:7C98 RTS
        rts

; +$34 b7 = touches an item, +$35 = the item. In: X, ptr_0e = item. Used by bank 5 for picking up and being hit. Changes A, Y.
set_item_touched:
        ; b0:7C9A LDY <ptr_0e
        ldx z:ptr_0e+1
        stx z:rY
        ldx z:ptr_0e
        stx z:rY+1
        ; b0:7C9D LDA <$34,X
        ldy #52
        lda (rX),y
        ; b0:7CA0 ORA #$80
        ora #$80
        ; b0:7CA2 STA <$34,X
        ldy #52
        sta (rX),y
        ; b0:7CA5 STY <$35,X
        lda z:rY+1
        ldy #53
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; b0:7CA9 RTS
        rts

; No contact with the body: a player can knock a flying knife (kind 6, state 2) out of the air with the attack box of his kick or blow.
; In: X, Y, the item box in tmp1-tmp6. Out: carry set = done. The poses are the hitting ones of a jump kick ($19) and the attacks 1, 3, 6 and 8.
item_hit_in_flight:
        ; b0:7CAA LDA <tmp0
        lda z:tmp0
        ; b0:7CAC CMPA #$01 ; players only
        cmp #$01
        ; b0:7CAE BNE b0_loc_7D11 ; enemies cannot do that
        beq *+5
        jmp b0_loc_7D11
        ; b0:7CB0 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b0:7CB3 ANDA #$1F
        and #$1F
        ; b0:7CB5 CMPA #$06 ; knives only
        cmp #$06
        ; b0:7CB7 BNE b0_loc_7D11
        beq *+5
        jmp b0_loc_7D11
        ; b0:7CB9 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:7CBC ANDA #$7F
        and #$7F
        ; b0:7CBE CMPA #$02 ; state 2 = thrown
        cmp #$02
        ; b0:7CC0 BNE b0_loc_7D11
        beq *+5
        jmp b0_loc_7D11
        ; b0:7CC2 LDB <<2,X
        ldy #2
        lda (rX),y
        sta z:rB
        ; b0:7CC4 ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; b0:7CC6 CMPB #$19 ; jump kick
        ldx z:rB
        cpx #$19
        ; b0:7CC8 BEQ b0_loc_7CD8
        beq b0_loc_7CD8
        ; b0:7CCA CMPB #$1F ; attack 1
        ldx z:rB
        cpx #$1F
        ; b0:7CCC BEQ b0_loc_7CD8
        beq b0_loc_7CD8
        ; b0:7CCE CMPB #$37 ; attacks 3 and 6
        ldx z:rB
        cpx #$37
        ; b0:7CD0 BEQ b0_loc_7CD8
        beq b0_loc_7CD8
        ; b0:7CD2 CMPB #$3A ; attack 8, turning blow on a dazed opponent
        ldx z:rB
        cpx #$3A
        ; b0:7CD4 BEQ b0_loc_7CD8
        beq b0_loc_7CD8
        ; b0:7CD6 BRA b0_loc_7D11
        jmp b0_loc_7D11
b0_loc_7CD8:
        ; b0:7CD8 PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:7CDA LSLB  ; pose * 2
        asl z:rB
        ; b0:7CDB CLRA
        cla
        ; b0:7CDC LDY #hit_pose_tbl
        ldx #<(hit_pose_tbl)
        stx z:rY
        ldx #>(hit_pose_tbl)
        stx z:rY+1
        ; b0:7CE0 LDY D,Y ; hit sets of the pose
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rP
        txa
        adc z:rY+1
        sta z:rP+1
        txa
        lda (rP)
        sta z:rY+1
        ldy #1
        lda (rP),y
        sta z:rY
        ; b0:7CE3 LDY ,Y ; set of class 0 = player
        lda (rY)
        sta z:rT
        ldy #1
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:7CE6 LDY <<4,Y ; attack box: x and z offset, width, height
        ldy #4
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:7CE9 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L208_
        inc z:rY+1
L208_:
        inc z:rY
        bne L209_
        inc z:rY+1
L209_:
        ; b0:7CEB STA <tmp7 ; replaces the body box in $07-$0C
        sta z:tmp7
        ; b0:7CED STB <tmp9
        ldx z:rB
        stx z:tmp9
        ; b0:7CEF LDD #$0006 ; offset 0 and size 6 in depth
        ldx #$06
        stx z:rB
        lda #$00
        ; b0:7CF2 STA <tmp8
        sta z:tmp8
        ; b0:7CF4 STB <tmp11
        ldx z:rB
        stx z:tmp11
        ; b0:7CF6 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L210_
        inc z:rY+1
L210_:
        inc z:rY
        bne L211_
        inc z:rY+1
L211_:
        ; b0:7CF8 STA <tmp10
        sta z:tmp10
        ; b0:7CFA STB <tmp12
        ldx z:rB
        stx z:tmp12
        ; b0:7CFC PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b0:7CFE JSR item_overlap ; attack box against the item box
        jsr item_overlap
        ; b0:7D01 BCC b0_loc_7D11 ; missed
        bcc b0_loc_7D11
        ; b0:7D03 LDA #$01 ; state 1 = ejected: it falls down harmless
        lda #$01
        ; b0:7D05 STA <$1B,Y ; state 1
        ldy #27
        sta (rY),y
        ; b0:7D08 LDA #$90 ; clash
        lda #$90
        ; b0:7D0A JSR sound_play
        jsr sound_play
        ; b0:7D0D ORCC #$01
        sec
        ; b0:7D0F BRA b0_loc_7D13
        bra b0_loc_7D13
b0_loc_7D11:
        ; b0:7D11 ANDCC #$FE
        clc
b0_loc_7D13:
        ; b0:7D13 RTS
        rts

; Item box of Y to tmp1-tmp6, body box of X to tmp7-tmp12: offsets x, y, z, then sizes x, y, z. Out: carry clear = one of them has none.
; X, Y, U kept.
item_boxes:
        ; b0:7D14 PSHS U,Y,X
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:7D16 LDU #item_box_tbl
        ldx #<(item_box_tbl)
        stx z:rU
        ldx #>(item_box_tbl)
        stx z:rU+1
        ; b0:7D19 LDA <$17,Y ; list of the kind
        ldy #23
        lda (rY),y
        ; b0:7D1C ANDA #$1F
        and #$1F
        ; b0:7D1E LSLA
        asl a
        ; b0:7D1F LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b0:7D21 CLRA
        cla
        ; b0:7D22 LDB <<2,Y
        tax
        ldy #2
        lda (rY),y
        sta z:rB
        sax
        ; b0:7D24 ANDB #$7F
        tax
        lda z:rB
        and #$7F
        sta z:rB
        sax
        ; b0:7D26 CMPB #$7F
        ldx z:rB
        cpx #$7F
        ; b0:7D28 BEQ b0_loc_7D8E ; pose $7F: not drawn
        bne *+5
        jmp b0_loc_7D8E
        ; b0:7D2A LSLB
        asl z:rB
        ; b0:7D2B ROLA
        rol a
        ; b0:7D2C LDU D,U ; box of the pose
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; b0:7D2E LDA ,U+ ; offset x
        lda (rU)
        inc z:rU
        bne L212_
        inc z:rU+1
L212_:
        ; b0:7D30 STA <tmp1
        sta z:tmp1
        ; b0:7D32 LDA ,U+ ; offset y (depth)
        lda (rU)
        inc z:rU
        bne L213_
        inc z:rU+1
L213_:
        ; b0:7D34 STA <tmp2
        sta z:tmp2
        ; b0:7D36 LDA ,U+ ; offset z (height)
        lda (rU)
        inc z:rU
        bne L214_
        inc z:rU+1
L214_:
        ; b0:7D38 STA <tmp3
        sta z:tmp3
        ; b0:7D3A LDA ,U+ ; size x
        lda (rU)
        inc z:rU
        bne L215_
        inc z:rU+1
L215_:
        ; b0:7D3C STA <tmp4
        sta z:tmp4
        ; b0:7D3E LDA ,U+ ; size y
        lda (rU)
        inc z:rU
        bne L216_
        inc z:rU+1
L216_:
        ; b0:7D40 STA <tmp5
        sta z:tmp5
        ; b0:7D42 LDA ,U+ ; size z
        lda (rU)
        inc z:rU
        bne L217_
        inc z:rU+1
L217_:
        ; b0:7D44 STA <tmp6
        sta z:tmp6
        ; b0:7D46 LDB <<2,X
        ldy #2
        lda (rX),y
        sta z:rB
        ; b0:7D48 ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; b0:7D4A CMPB #$7F ; the object is not drawn: the partner shows both
        ldx z:rB
        cpx #$7F
        ; b0:7D4C BEQ b0_loc_7D8E ; no box
        bne *+5
        jmp b0_loc_7D8E
        ; b0:7D4E LSLB
        asl z:rB
        ; b0:7D4F CLRA
        cla
        ; b0:7D50 LDU #hit_pose_tbl
        ldx #<(hit_pose_tbl)
        stx z:rU
        ldx #>(hit_pose_tbl)
        stx z:rU+1
        ; b0:7D53 LDU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rP
        txa
        adc z:rU+1
        sta z:rP+1
        txa
        lda (rP)
        sta z:rU+1
        ldy #1
        lda (rP),y
        sta z:rU
        ; b0:7D55 CMPU #hit_pose_none ; pose without a body
        ldx z:rU+1
        cpx #>(hit_pose_none)
        bne L218_
        ldx z:rU
        cpx #<(hit_pose_none)
L218_:
        ; b0:7D59 BEQ b0_loc_7D8E
        bne *+5
        jmp b0_loc_7D8E
        ; b0:7D5B PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b0:7D5D LDY #hit_class_tbl
        ldx #<(hit_class_tbl)
        stx z:rY
        ldx #>(hit_class_tbl)
        stx z:rY+1
        ; b0:7D61 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:7D63 LDA A,Y ; class of the type; b1/b2 of +$16 are not looked at here
        tay
        lda (rY),y
        ; b0:7D65 LSLA
        asl a
        ; b0:7D66 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; b0:7D68 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b0:7D6A CMPU #hit_set_none ; no body for this class
        ldx z:rU+1
        cpx #>(hit_set_none)
        bne L219_
        ldx z:rU
        cpx #<(hit_set_none)
L219_:
        ; b0:7D6E BEQ b0_loc_7D8E
        beq b0_loc_7D8E
        ; b0:7D70 LDU <<2,U ; body box
        ldy #2
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b0:7D72 LDA ,U+
        lda (rU)
        inc z:rU
        bne L220_
        inc z:rU+1
L220_:
        ; b0:7D74 STA <tmp7 ; offset x
        sta z:tmp7
        ; b0:7D76 LDA #$00 ; offset 0 in depth
        lda #$00
        ; b0:7D78 STA <tmp8
        sta z:tmp8
        ; b0:7D7A LDA ,U+
        lda (rU)
        inc z:rU
        bne L221_
        inc z:rU+1
L221_:
        ; b0:7D7C STA <tmp9 ; offset z
        sta z:tmp9
        ; b0:7D7E LDA ,U+
        lda (rU)
        inc z:rU
        bne L222_
        inc z:rU+1
L222_:
        ; b0:7D80 STA <tmp10 ; size x
        sta z:tmp10
        ; b0:7D82 LDA #$04 ; a body is 4 deep
        lda #$04
        ; b0:7D84 STA <tmp11
        sta z:tmp11
        ; b0:7D86 LDA ,U+
        lda (rU)
        inc z:rU
        bne L223_
        inc z:rU+1
L223_:
        ; b0:7D88 STA <tmp12 ; size z
        sta z:tmp12
        ; b0:7D8A ORCC #$01
        sec
        ; b0:7D8C BRA b0_loc_7D90
        bra b0_loc_7D90
b0_loc_7D8E:
        ; b0:7D8E ANDCC #$FE ; no test possible
        clc
b0_loc_7D90:
        ; b0:7D90 PULS X,Y,U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Overlap test of the box of item Y (tmp1-tmp6) and the box of object X (tmp7-tmp12) in x, y and z. Out: carry set = overlap. X, Y kept.
; On each axis the distance of the lower edges must not exceed the size of the lower box. Only the low byte is compared: 256 pixels apart count as 0.
item_overlap:
        ; b0:7D92 LDA <tmp1
        lda z:tmp1
        ; b0:7D94 LDB <tmp4
        ldx z:tmp4
        stx z:rB
        ; b0:7D96 PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; b0:7D98 TFR Y,X ; X = item for the subroutine
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; b0:7D9A JSR box_left_edge ; left edge of the item, mirrored with its facing
        jsr box_left_edge
        ; b0:7D9D PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
        ; b0:7D9F STD box1_x
        sta a:box1_x
        ldx z:rB
        stx a:box1_x+1
        ; b0:7DA2 LDA <tmp7
        lda z:tmp7
        ; b0:7DA4 LDB <tmp10
        ldx z:tmp10
        stx z:rB
        ; b0:7DA6 JSR box_left_edge ; left edge of the body
        jsr box_left_edge
        ; b0:7DA9 STD box2_x
        sta a:box2_x
        ldx z:rB
        stx a:box2_x+1
        ; b0:7DAC LDD box1_x
        ldx a:box1_x+1
        stx z:rB
        lda a:box1_x
        ; b0:7DAF CMPD box2_x ; find the box that is further left
        cmp a:box2_x
        bne L224_
        ldx z:rB
        cpx a:box2_x+1
L224_:
        ; b0:7DB3 BCS b0_loc_7DC1
        bcc b0_loc_7DC1
        ; b0:7DB5 LDD box1_x
        ldx a:box1_x+1
        stx z:rB
        lda a:box1_x
        ; b0:7DB8 SUBD box2_x ; how far the item is to the right
        tax
        sec
        lda z:rB
        sbc a:box2_x+1
        sta z:rB
        txa
        sbc a:box2_x
        ; b0:7DBB CMPB <tmp10 ; the body: against its width
        ldx z:rB
        cpx z:tmp10
        ; b0:7DBD BHI b0_loc_7E2D ; apart in x
        beq L225_
        bcc *+5
        jmp b0_loc_7E2D
L225_:
        ; b0:7DBF BRA b0_loc_7DCB
        bra b0_loc_7DCB
b0_loc_7DC1:
        ; b0:7DC1 LDD box2_x
        ldx a:box2_x+1
        stx z:rB
        lda a:box2_x
        ; b0:7DC4 SUBD box1_x ; how far the body is to the right
        tax
        sec
        lda z:rB
        sbc a:box1_x+1
        sta z:rB
        txa
        sbc a:box1_x
        ; b0:7DC7 CMPB <tmp4 ; the item: against its width
        ldx z:rB
        cpx z:tmp4
        ; b0:7DC9 BHI b0_loc_7E2D
        beq L226_
        bcc *+5
        jmp b0_loc_7E2D
L226_:
b0_loc_7DCB:
        ; b0:7DCB LDB <tmp2 ; depth
        ldx z:tmp2
        stx z:rB
        ; b0:7DCD SEX
        cla
        ldx z:rB
        bpl L227_
        lda #$FF
L227_:
        ; b0:7DCE ADDD <<6,Y
        tax
        clc
        lda z:rB
        ldy #7
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b0:7DD0 STD box1_pos ; front edge of the item
        sta a:box1_pos
        ldx z:rB
        stx a:box1_pos+1
        ; b0:7DD3 LDB <tmp8
        ldx z:tmp8
        stx z:rB
        ; b0:7DD5 SEX
        cla
        ldx z:rB
        bpl L228_
        lda #$FF
L228_:
        ; b0:7DD6 ADDD <<6,X
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:7DD8 STD box2_pos ; front edge of the body
        sta a:box2_pos
        ldx z:rB
        stx a:box2_pos+1
        ; b0:7DDB LDD box1_pos
        ldx a:box1_pos+1
        stx z:rB
        lda a:box1_pos
        ; b0:7DDE CMPD box2_pos
        cmp a:box2_pos
        bne L229_
        ldx z:rB
        cpx a:box2_pos+1
L229_:
        ; b0:7DE2 BCS b0_loc_7DF0
        bcc b0_loc_7DF0
        ; b0:7DE4 LDD box1_pos
        ldx a:box1_pos+1
        stx z:rB
        lda a:box1_pos
        ; b0:7DE7 SUBD box2_pos ; how far the item is behind
        tax
        sec
        lda z:rB
        sbc a:box2_pos+1
        sta z:rB
        txa
        sbc a:box2_pos
        ; b0:7DEA CMPB <tmp11 ; against the depth of the body
        ldx z:rB
        cpx z:tmp11
        ; b0:7DEC BHI b0_loc_7E2D ; apart in depth
        beq L230_
        bcc *+5
        jmp b0_loc_7E2D
L230_:
        ; b0:7DEE BRA b0_loc_7DFA
        bra b0_loc_7DFA
b0_loc_7DF0:
        ; b0:7DF0 LDD box2_pos
        ldx a:box2_pos+1
        stx z:rB
        lda a:box2_pos
        ; b0:7DF3 SUBD box1_pos ; how far the body is behind
        tax
        sec
        lda z:rB
        sbc a:box1_pos+1
        sta z:rB
        txa
        sbc a:box1_pos
        ; b0:7DF6 CMPB <tmp5 ; against the depth of the item
        ldx z:rB
        cpx z:tmp5
        ; b0:7DF8 BHI b0_loc_7E2D
        beq L231_
        bcc *+5
        jmp b0_loc_7E2D
L231_:
b0_loc_7DFA:
        ; b0:7DFA LDB <tmp3 ; height
        ldx z:tmp3
        stx z:rB
        ; b0:7DFC SEX
        cla
        ldx z:rB
        bpl L232_
        lda #$FF
L232_:
        ; b0:7DFD ADDD <<8,Y
        tax
        clc
        lda z:rB
        ldy #9
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b0:7DFF STD box1_pos ; bottom of the item
        sta a:box1_pos
        ldx z:rB
        stx a:box1_pos+1
        ; b0:7E02 LDB <tmp9
        ldx z:tmp9
        stx z:rB
        ; b0:7E04 SEX
        cla
        ldx z:rB
        bpl L233_
        lda #$FF
L233_:
        ; b0:7E05 ADDD <<8,X
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:7E07 STD box2_pos ; bottom of the body
        sta a:box2_pos
        ldx z:rB
        stx a:box2_pos+1
        ; b0:7E0A LDD box1_pos
        ldx a:box1_pos+1
        stx z:rB
        lda a:box1_pos
        ; b0:7E0D CMPD box2_pos
        cmp a:box2_pos
        bne L234_
        ldx z:rB
        cpx a:box2_pos+1
L234_:
        ; b0:7E11 BCS b0_loc_7E1F
        bcc b0_loc_7E1F
        ; b0:7E13 LDD box1_pos
        ldx a:box1_pos+1
        stx z:rB
        lda a:box1_pos
        ; b0:7E16 SUBD box2_pos ; how far the item is higher
        tax
        sec
        lda z:rB
        sbc a:box2_pos+1
        sta z:rB
        txa
        sbc a:box2_pos
        ; b0:7E19 CMPB <tmp12 ; against the height of the body
        ldx z:rB
        cpx z:tmp12
        ; b0:7E1B BHI b0_loc_7E2D ; apart in height
        beq L235_
        bcs b0_loc_7E2D
L235_:
        ; b0:7E1D BRA b0_loc_7E29
        bra b0_loc_7E29
b0_loc_7E1F:
        ; b0:7E1F LDD box2_pos
        ldx a:box2_pos+1
        stx z:rB
        lda a:box2_pos
        ; b0:7E22 SUBD box1_pos ; how far the body is higher
        tax
        sec
        lda z:rB
        sbc a:box1_pos+1
        sta z:rB
        txa
        sbc a:box1_pos
        ; b0:7E25 CMPB <tmp6 ; against the height of the item
        ldx z:rB
        cpx z:tmp6
        ; b0:7E27 BHI b0_loc_7E2D
        beq L236_
        bcs b0_loc_7E2D
L236_:
b0_loc_7E29:
        ; b0:7E29 ORCC #$01 ; contact
        sec
        ; b0:7E2B BRA b0_loc_7E2F
        bra b0_loc_7E2F
b0_loc_7E2D:
        ; b0:7E2D ANDCC #$FE ; no contact
        clc
b0_loc_7E2F:
        ; b0:7E2F RTS
        rts
