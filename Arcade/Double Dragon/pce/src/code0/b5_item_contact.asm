; CODE0: translated from the arcade code b5:66F1 - b5:68CF

; Enemy X touches an item (+$34 b7, record in +$35, both set by b0:7AD3): a moving item that no enemy has thrown hits it.
enemy_item_contact:
        ; b5:66F1 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:66F3 LDY <$35,X ; Y = item
        ldy #53
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:66F7 LDA <$16,Y
        ldy #22
        lda (rY),y
        ; b5:66FA BMI b5_loc_672E ; item is being carried
        bmi b5_loc_672E
        ; b5:66FC LDA <$34,X ; +$34 of the enemy: b7 touches, b1 the item moves (states 1, 2, 6, 7; b0:7B21)
        ldy #52
        lda (rX),y
        ; b5:66FF BPL b5_loc_672E
        bpl b5_loc_672E
        ; b5:6701 LDB <$17,Y
        tax
        ldy #23
        lda (rY),y
        sta z:rB
        sax
        ; b5:6704 CMPB #$09 ; kind 9 = ambusher of the last mission: show a short flash (item kind 8)
        ldx z:rB
        cpx #$09
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6706 BNE b5_loc_670B
        bne b5_loc_670B
        ; b5:6708 JSR spawn_item8
        jsr far_s_spawn_item8
b5_loc_670B:
        ; b5:670B BITA #$02 ; b1 = the item is moving
        bit #$02
        ; b5:670D BEQ b5_loc_672E
        beq b5_loc_672E
        ; b5:670F LEAS <<-2,S ; two bytes of locals, taken away again by item_hit
        phx
        phx
        ; b5:6711 CLR ,S ; local 0: side the item comes from
        tsx
        stz a:$2101+0,x
        ; b5:6713 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b5:6716 CMPA #$07 ; kinds 7, $0E and 5 are not handled here
        cmp #$07
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6718 BEQ b5_loc_672C
        beq b5_loc_672C
        ; b5:671A CMPA #$0E
        cmp #$0E
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:671C BEQ b5_loc_672C
        beq b5_loc_672C
        ; b5:671E CMPA #$05
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6720 BEQ b5_loc_672C
        beq b5_loc_672C
        ; b5:6722 LDA <$34,Y ; +$34 of the item: b3 thrown by an enemy, b6/b5 by player 1/2, b2 by a player, b0 flies (state 2)
        ldy #52
        lda (rY),y
        ; b5:6725 BITA #$08 ; b3 = thrown by an enemy, does not hurt enemies
        bit #$08
        ; b5:6727 BNE b5_loc_672C
        bne b5_loc_672C
        ; b5:6729 JMP item_hit
        jmp item_hit
b5_loc_672C:
        ; b5:672C LEAS <<2,S
        plx
        plx
b5_loc_672E:
        ; b5:672E PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Player X touches an item (+$34 b7, record in +$35). Button 3 picks it up, button 1 kicks a heavy one away, a moving one hits the player.
; Runs on every second pass, before the state routine ($8ABA).
player_item_contact:
        ; b5:6730 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:6732 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; b5:6735 ANDA #$3F
        and #$3F
        ; b5:6737 CMPA #$01 ; state 1 with reaction 8 is the death reaction
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6739 BNE b5_loc_6742
        bne b5_loc_6742
        ; b5:673B LDA <$22,X ; reaction 8 = dying: no contact
        ldy #34
        lda (rX),y
        ; b5:673E CMPA #$08
        cmp #$08
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6740 BEQ b5_loc_672E
        beq b5_loc_672E
b5_loc_6742:
        ; b5:6742 LDA <$34,X ; b7 of +$34 = touches an item
        ldy #52
        lda (rX),y
        ; b5:6745 BPL b5_loc_672E
        bpl b5_loc_672E
        ; b5:6747 LDU <$35,X ; U = item
        tax
        ldy #53
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        sax
        ; b5:674A LDB <$16,U
        tax
        ldy #22
        lda (rU),y
        sta z:rB
        sax
        ; b5:674D BMI b5_loc_672E ; item is being carried
        bmi b5_loc_672E
        ; b5:674F LDB <$17,U
        tax
        ldy #23
        lda (rU),y
        sta z:rB
        sax
        ; b5:6752 CMPB #$09 ; ambusher: flash as above
        ldx z:rB
        cpx #$09
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6754 BNE b5_loc_6759
        bne b5_loc_6759
        ; b5:6756 JSR spawn_item8
        jsr far_s_spawn_item8
b5_loc_6759:
        ; b5:6759 BITA #$02 ; b1 = the item is moving: it hits
        bit #$02
        ; b5:675B BNE b5_loc_67B1
        beq *+5
        jmp b5_loc_67B1
        ; b5:675D LDA <$43,X ; buttons held
        ldy #67
        lda (rX),y
        ; b5:6760 BITA #$40 ; button b6: pick up
        bit #$40
        ; b5:6762 BNE b5_loc_6781
        bne b5_loc_6781
        ; b5:6764 BITA #$10 ; button 1: kick
        bit #$10
        ; b5:6766 BEQ b5_loc_672E
        beq b5_loc_672E
        ; b5:6768 LDY #item_pickup_states
        ldx #<(item_pickup_states)
        stx z:rY
        ldx #>(item_pickup_states)
        stx z:rY+1
        ; b5:676C LDA <$17,U
        ldy #23
        lda (rU),y
        ; b5:676F LDA A,Y ; only the heavy ones, kinds 0, 3 and 4 (pick-up state $16)
        tay
        lda (rY),y
        ; b5:6771 CMPA #$16
        cmp #$16
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6773 BNE b5_loc_672E
        beq *+5
        jmp b5_loc_672E
        ; b5:6775 LDA #$07 ; state 7 = attack
        lda #$07
        ; b5:6777 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:677A LDA #$09 ; attack 9 = kick the item, $9754
        lda #$09
        ; b5:677C STA <$1E,X
        ldy #30
        sta (rX),y
        ; b5:677F BRA b5_loc_672E
        jmp b5_loc_672E
b5_loc_6781:
        ; b5:6781 LDA <$21,X ; hands are not free
        ldy #33
        lda (rX),y
        ; b5:6784 BNE b5_loc_672E
        beq *+5
        jmp b5_loc_672E
        ; b5:6786 LDA <$1B,X ; not while a pick-up runs
        ldy #27
        lda (rX),y
        ; b5:6789 ANDA #$3F
        and #$3F
        ; b5:678B CMPA #$0D ; already picking up
        cmp #$0D
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:678D BEQ b5_loc_672E
        bne *+5
        jmp b5_loc_672E
        ; b5:678F CMPA #$16 ; already lifting
        cmp #$16
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6791 BEQ b5_loc_672E
        bne *+5
        jmp b5_loc_672E
        ; b5:6793 LDY <$35,X ; Y = item
        ldy #53
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:6797 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b5:679A LDU #item_pickup_states
        ldx #<(item_pickup_states)
        stx z:rU
        ldx #>(item_pickup_states)
        stx z:rU+1
        ; b5:679D LDA A,U
        tay
        lda (rU),y
        ; b5:679F CMPA #$FF ; kind that cannot be taken
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:67A1 BEQ b5_loc_672E
        bne *+5
        jmp b5_loc_672E
        ; b5:67A3 STA <$1B,X ; state $0D bends down for it, $16 lifts it; the state routine takes the item
        ldy #27
        sta (rX),y
        ; b5:67A6 STY <$41,X ; +$41 = item to take
        tax
        lda z:rY+1
        ldy #65
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        txa
        ; b5:67AA JMP b5_loc_687F
        jmp b5_loc_687F
b5_loc_67AD:
        ; b5:67AD LEAS <<2,S
        plx
        plx
        ; b5:67AF PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rol a
        eor #1
        ror a
        rts
b5_loc_67B1:
        ; b5:67B1 LEAS <<-2,S ; moving item
        phx
        phx
        ; b5:67B3 LDA <$1B,X ; state 7: test for the pose in which the player hurls something himself
        ldy #27
        lda (rX),y
        ; b5:67B6 ANDA #$3F
        and #$3F
        ; b5:67B8 CMPA #$07
        cmp #$07
        ; b5:67BA BNE b5_loc_67C4
        bne b5_loc_67C4
        ; b5:67BC LDA <<2,X ; pose without the facing bit
        ldy #2
        lda (rX),y
        ; b5:67BE ANDA #$7F
        and #$7F
        ; b5:67C0 CMPA #$52 ; pose $52 of the attack state is immune
        cmp #$52
        ; b5:67C2 BEQ b5_loc_67AD
        beq b5_loc_67AD
b5_loc_67C4:
        ; b5:67C4 CLR ,S ; local 0: side the item comes from
        tsx
        stz a:$2101+0,x
        ; b5:67C6 LDY <$35,X
        ldy #53
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:67CA LDA <$17,Y ; kinds 7, $0E and 5 do not hurt by contact here
        ldy #23
        lda (rY),y
        ; b5:67CD CMPA #$07
        cmp #$07
        ; b5:67CF BEQ b5_loc_67AD
        beq b5_loc_67AD
        ; b5:67D1 CMPA #$0E
        cmp #$0E
        ; b5:67D3 BEQ b5_loc_67AD
        beq b5_loc_67AD
        ; b5:67D5 CMPA #$05 ; kind 5 hurts by its explosion instead (b0:7B89)
        cmp #$05
        ; b5:67D7 BEQ b5_loc_67AD
        beq b5_loc_67AD
        ; b5:67D9 LDB <$34,Y ; thrower bits of the item
        tax
        ldy #52
        lda (rY),y
        sta z:rB
        sax
        ; b5:67DC BITB #$01 ; b0 = item is in its flying state 2
        tax
        lda z:rB
        and #$01
        sax
        ; b5:67DE BEQ b5_loc_67AD
        beq b5_loc_67AD
        ; b5:67E0 BITB #$04 ; b2 = thrown by a player
        lda z:rB
        and #$04
        ; b5:67E2 BEQ item_hit
        beq item_hit
        ; b5:67E4 LDA <<1,X ; own thrower bit: type 0 gives b5, type 1 gives b6. No hit unless the other player threw it (see $6B9B)
        ldy #1
        lda (rX),y
        ; b5:67E6 INCA  ; type 0: 1 -> b5 after the rotation; type 1: 2 -> b6
        inc a
        ; b5:67E7 RORA
        ror a
        ; b5:67E8 RORA
        ror a
        ; b5:67E9 RORA
        ror a
        ; b5:67EA RORA
        ror a
        ; b5:67EB EORA <$34,Y ; result is 0 when only the bit of the other player is set: then it hits
        ldy #52
        eor (rY),y
        ; b5:67EE ANDA #$60
        and #$60
        ; b5:67F0 LBNE b5_loc_687D
        beq *+5
        jmp b5_loc_687D

; A thrown or kicked item hits. In: Y item, X object, +$20 of X = damage (set by the contact routine b0:7B2D), 2 bytes of locals and the
; saved U on the stack: entered by a jump, returns for the caller. Out: X in state 1 (knocked) with reaction 0 or 1, energy reduced
item_hit:
        ; b5:67F4 LDA <$34,Y
        ldy #52
        lda (rY),y
        ; b5:67F7 ANDA #$93 ; forget who threw it; done before $684E asks for it
        and #$93
        ; b5:67F9 STA <$34,Y
        ldy #52
        sta (rY),y
        ; b5:67FC LDD <<4,Y ; side the item comes from
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b5:67FE SUBD <<4,X
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rX),y
        txa
        dey
        sbc (rX),y
        tax
        ; b5:6800 BPL b5_loc_6806
        bpl b5_loc_6806
        ; b5:6802 LDA #$80 ; local 0 = $80: from the left
        lda #$80
        ; b5:6804 STA ,S
        tsx
        sta a:$2101+0,x
b5_loc_6806:
        ; b5:6806 CLR <<1,S ; local 1 = reaction
        tsx
        stz a:$2101+1,x
        ; b5:6808 LDA <<3,X ; facing $80 = looks left
        ldy #3
        lda (rX),y
        ; b5:680A EORA ,S
        tsx
        eor a:$2101+0,x
        ; b5:680C BEQ b5_loc_6810 ; the object does not look at the item: 0, else 1
        beq b5_loc_6810
        ; b5:680E INC <<1,S
        tsx
        inc a:$2101+1,x
b5_loc_6810:
        ; b5:6810 LDA <<$0F,X ; the reaction depends on item side, facing and own X speed
        ldy #15
        lda (rX),y
        ; b5:6812 EORA ,S
        tsx
        eor a:$2101+0,x
        ; b5:6814 BNE b5_loc_681C
        bne b5_loc_681C
        ; b5:6816 LDA <<1,S ; own speed points away from the side of the item: change the reaction
        tsx
        lda a:$2101+1,x
        ; b5:6818 EORA #$01
        eor #$01
        ; b5:681A STA <<1,S
        tsx
        sta a:$2101+1,x
b5_loc_681C:
        ; b5:681C LDA #$01
        lda #$01
        ; b5:681E STA <$1B,X ; state 1 = hit reaction
        ldy #27
        sta (rX),y
        ; b5:6821 LDA <<1,S
        tsx
        lda a:$2101+1,x
        ; b5:6823 STA <$22,X ; reaction 0 or 1
        ldy #34
        sta (rX),y
        ; b5:6826 LDA <$1F,X ; energy
        ldy #31
        lda (rX),y
        ; b5:6829 SUBA <$20,X ; +$20 = damage of the hit
        sec
        ldy #32
        sbc (rX),y
        ; b5:682C BCC b5_loc_682F
        bcs b5_loc_682F
        ; b5:682E CLRA  ; not below 0
        cla
b5_loc_682F:
        ; b5:682F STA <$1F,X
        ldy #31
        sta (rX),y
        ; b5:6832 LDU #item_hit_scores ; score code per item kind, $FF = none
        ldx #<(item_hit_scores)
        stx z:rU
        ldx #>(item_hit_scores)
        stx z:rU+1
        ; b5:6835 LDB <$17,Y
        ldy #23
        lda (rY),y
        sta z:rB
        ; b5:6838 ANDB #$3F
        lda z:rB
        and #$3F
        sta z:rB
        ; b5:683A LDA <<1,X ; only enemies give points
        ldy #1
        lda (rX),y
        ; b5:683C CMPA #$02 ; players give no score
        cmp #$02
        ; b5:683E BCS b5_loc_685A
        bcc b5_loc_685A
        ; b5:6840 LDA B,U
        ldy z:rB
        lda (rU),y
        ; b5:6842 CMPA #$FF ; kind without points
        cmp #$FF
        ; b5:6844 BEQ b5_loc_685A
        beq b5_loc_685A
        ; b5:6846 PSHS Y,X,B ; meant to be the player who threw it
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b5:6848 LDB <$34,Y
        tax
        ldy #52
        lda (rY),y
        sta z:rB
        sax
        ; b5:684B LDX #player1 ; player 1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b5:684E BITB #$20 ; b5 = thrown by player 2, but $67F7 has just cleared it: always 0
        tax
        lda z:rB
        and #$20
        sax
        ; b5:6850 BEQ b5_loc_6855
        beq b5_loc_6855
        ; b5:6852 LEAX <$5E,X ; never run: player 1 gets the points of player 2 as well, see analysis/bugs/b5b.md
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L653_
        inc z:rX+1
L653_:
        tya
        plp
b5_loc_6855:
        ; b5:6855 JSR far_score_add ; add score A to player X
        rol a
        eor #1
        ror a
        jsr far_s_far_score_add
        ; b5:6858 PULS B,X,Y
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
b5_loc_685A:
        ; b5:685A CMPB #$06 ; kind 6 goes to state $11 when it hits something
        ldx z:rB
        cpx #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:685C BNE b5_loc_687D
        bne b5_loc_687D
        ; b5:685E LDA #$11 ; knife: state $11 = has hit, it disappears
        lda #$11
        ; b5:6860 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b5:6863 LDA <$16,Y ; never b7 here: a carried item has been sorted out at $66FA and $674D, so the rest is never run
        ldy #22
        lda (rY),y
        ; b5:6866 BPL b5_loc_687D
        bpl b5_loc_687D
        ; b5:6868 LDU <$1F,Y ; U = holder
        ldy #31
        lda (rY),y
        sta z:rU+1
        iny
        lda (rY),y
        sta z:rU
        ; b5:686B LDD #$0000
        stz z:rB
        lda #$00
        ; b5:686E STA <$16,X ; writes to the object that was hit, not to the item; the sister code $5C41 and $6B7E clears +$16 of the item
        ldy #22
        sta (rX),y
        ; b5:6871 STD <$1F,Y ; the holder forgets the item
        ldy #31
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b5:6874 STD <$41,U
        ldy #65
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b5:6877 STA <$21,U
        ldy #33
        sta (rU),y
        ; b5:687A DEC item6_free_n ; not counted as free any more
        dec a:item6_free_n
b5_loc_687D:
        ; b5:687D LEAS <<2,S ; drop the locals
        plx
        plx
b5_loc_687F:
        ; b5:687F PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Object X touches an item: if it is kind $0F (bullet of the last boss) the object is knocked down (state 1, reaction 1), its energy
; falls by +$20 and the bullet is marked as used. Called for the players ($8ABD) and for the jump of enemy type 3 ($AC1D).
object_bullet_contact:
        ; b5:68A2 LDA <$34,X ; touches an item
        ldy #52
        lda (rX),y
        ; b5:68A5 BPL b5_loc_68CF
        bpl b5_loc_68CF
        ; b5:68A7 LDY <$35,X ; Y = item
        ldy #53
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:68AB LDA <$17,Y
        ldy #23
        lda (rY),y
        ; b5:68AE ANDA #$7F ; kind
        and #$7F
        ; b5:68B0 CMPA #$0F
        cmp #$0F
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:68B2 BNE b5_loc_68CF
        bne b5_loc_68CF
        ; b5:68B4 LDA #$01 ; a bullet of the last boss has hit: state 1 = knocked down
        lda #$01
        ; b5:68B6 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:68B9 LDA #$01 ; reaction 1
        lda #$01
        ; b5:68BB STA <$22,X
        ldy #34
        sta (rX),y
        ; b5:68BE LDA <$1F,X ; energy minus damage; the contact routine sets the damage to the whole energy (b0:7C66)
        ldy #31
        lda (rX),y
        ; b5:68C1 SUBA <$20,X
        sec
        ldy #32
        sbc (rX),y
        rol a
        eor #1
        ror a
        ; b5:68C4 BCC b5_loc_68C7
        bcc b5_loc_68C7
        ; b5:68C6 CLRA  ; not below 0
        cla
        clc
b5_loc_68C7:
        ; b5:68C7 STA <$1F,X
        ldy #31
        sta (rX),y
        ; b5:68CA LDA #$02
        lda #$02
        ; b5:68CC STA <$31,Y ; bullet +$31 = 2: hit something
        ldy #49
        sta (rY),y
        tax
b5_loc_68CF:
        ; b5:68CF RTS
        rts
