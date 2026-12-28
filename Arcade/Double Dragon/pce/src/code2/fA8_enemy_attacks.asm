; CODE2: translated from the arcade code AACD - AB74

; Grab the player from behind: attack $0B of type 3, 5 of types 8 and $22, 4 of types 9 and $23. Walks closer until 20 pixels away.
; In: X enemy, distances +$3A to +$3D. Out: enemy to state 9, player to state $0A, linked through +$2D; or state 0 = given up.
enemy_attack_grab_behind:
        ; AACD PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; AACF LDU #player1 ; U = target
        ldx #<(player1)
        stx z:rU
        ldx #>(player1)
        stx z:rU+1
        ; AAD2 LDA <$14,X ; b6 of +$14 = the target is player 2
        ldy #20
        lda (rX),y
        ; AAD5 BITA #$40
        bit #$40
        ; AAD7 BEQ loc_AADC
        beq loc_AADC
        ; AAD9 LEAU <$5E,U
        tay
        clc
        lda z:rU
        adc #94
        sta z:rU
        bcc L790_
        inc z:rU+1
L790_:
        tya
loc_AADC:
        ; AADC LDA <$1B,X ; first frame
        ldy #27
        lda (rX),y
        ; AADF BMI loc_AAE4 ; not the first frame
        bmi loc_AAE4
        ; AAE1 JSR state_begin
        jsr far_s_state_begin
loc_AAE4:
        ; AAE4 LDA <$3B,X ; +$3B = depth distance to player 1, +$3D to player 2
        ldy #59
        lda (rX),y
        ; AAE7 LDB <$14,X
        tax
        ldy #20
        lda (rX),y
        sta z:rB
        sax
        ; AAEA BITB #$40
        tax
        lda z:rB
        and #$40
        sax
        ; AAEC BEQ loc_AAF1
        beq loc_AAF1
        ; AAEE LDA <$3D,X
        ldy #61
        lda (rX),y
loc_AAF1:
        ; AAF1 CMPA #$04 ; 4 pixels and more: give up
        cmp #$04
        rol a
        eor #1
        ror a
        ; AAF3 BCC loc_AB6F
        bcs *+5
        jmp loc_AB6F
        ; AAF5 LDA <$15,U ; b6 = player in the air: give up
        ldy #21
        lda (rU),y
        ; AAF8 BITA #$40
        bit #$40
        ; AAFA BNE loc_AB6F ; in the air
        beq *+5
        jmp loc_AB6F
        ; AAFC LDY #enemy_grab_behind_ok_tbl
        ldx #<(enemy_grab_behind_ok_tbl)
        stx z:rY
        ldx #>(enemy_grab_behind_ok_tbl)
        stx z:rY+1
        ; AB00 LDA <$1B,U ; states of the player that allow it
        ldy #27
        lda (rU),y
        ; AB03 ANDA #$7F
        and #$7F
        ; AB05 CMPA #$0B ; only the states 0-$0A are in the table
        cmp #$0B
        rol a
        eor #1
        ror a
        ; AB07 BCC loc_AB6F
        bcs *+5
        jmp loc_AB6F
        ; AB09 LDA A,Y
        tay
        lda (rY),y
        ; AB0B BNE loc_AB6F ; wrong state
        beq *+5
        jmp loc_AB6F
        ; AB0D LDD <<8,X ; +8 = height, must be equal
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; AB0F CMPD <<8,U
        ldy #8
        cmp (rU),y
        bne L791_
        tax
        lda z:rB
        iny
        cmp (rU),y
        sax
L791_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AB12 BNE loc_AB6F
        beq *+5
        jmp loc_AB6F
        ; AB14 JSR far_heading_to_target_x ; heading towards the player
        jsr far_heading_to_target_x
        ; AB17 JSR far_target_faces_enemy ; Z set = the player looks at this enemy: no grab from behind
        jsr far_s_far_target_faces_enemy
        ; AB1A BEQ loc_AB6F ; he looks at the enemy
        bne *+5
        jmp loc_AB6F
        ; AB1C JSR far_ai_walk ; walk closer
        jsr far_ai_walk
        ; AB1F LDA <$3A,X ; +$3A = X distance to player 1, +$3C to player 2
        ldy #58
        lda (rX),y
        ; AB22 LDB <$14,X
        tax
        ldy #20
        lda (rX),y
        sta z:rB
        sax
        ; AB25 BITB #$40
        tax
        lda z:rB
        and #$40
        sax
        ; AB27 BEQ loc_AB2C
        beq loc_AB2C
        ; AB29 LDA <$3C,X
        ldy #60
        lda (rX),y
loc_AB2C:
        ; AB2C CMPA #$14 ; 20 pixels and more: walk on, try again in the next frame
        cmp #$14
        rol a
        eor #1
        ror a
        ; AB2E BCC loc_AB6D ; still too far
        bcc loc_AB6D
        ; AB30 LDA <$1B,U ; the player may be holding somebody; states 6 and 8 cannot get here (refused by the table)
        ldy #27
        lda (rU),y
        ; AB33 ANDA #$7F
        and #$7F
        ; AB35 CMPA #$06
        cmp #$06
        ; AB37 BEQ loc_AB41
        beq loc_AB41
        ; AB39 CMPA #$08
        cmp #$08
        ; AB3B BEQ loc_AB41
        beq loc_AB41
        ; AB3D CMPA #$09 ; 9 = he holds an enemy from behind
        cmp #$09
        ; AB3F BNE loc_AB57
        bne loc_AB57
loc_AB41:
        ; AB41 LDY <$2D,U ; not seen in play: Y = the held one, he is set free
        ldy #45
        lda (rU),y
        sta z:rY+1
        iny
        lda (rU),y
        sta z:rY
        ; AB45 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; AB48 ANDA #$7F
        and #$7F
        ; AB4A CMPA #$0C ; only if he is really held (state $0C or $0A)
        cmp #$0C
        ; AB4C BEQ loc_AB52
        beq loc_AB52
        ; AB4E CMPA #$0A
        cmp #$0A
        ; AB50 BNE loc_AB57
        bne loc_AB57
loc_AB52:
        ; AB52 LDA #$00 ; back to state 0
        lda #$00
        ; AB54 STA <$1B,Y
        ldy #27
        sta (rY),y
loc_AB57:
        ; AB57 LDA #$0A ; player: held from behind
        lda #$0A
        ; AB59 STA <$1B,U
        ldy #27
        sta (rU),y
        ; AB5C LDA #$09 ; enemy: holder
        lda #$09
        ; AB5E STA <$1B,X
        ldy #27
        sta (rX),y
        ; AB61 STX <$2D,U ; the two objects point to each other
        tax
        lda z:rX+1
        ldy #45
        sta (rU),y
        lda z:rX
        iny
        sta (rU),y
        txa
        ; AB64 STU <$2D,X ; +$2D = partner
        tax
        lda z:rU+1
        ldy #45
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        txa
        ; AB67 CLR <$2F,X ; grapple phase 0
        ldy #47
        tax
        cla
        sta (rX),y
        sax
        ; AB6A CLR <$25,X ; forget the hits taken
        ldy #37
        tax
        cla
        sta (rX),y
        clc
        sax
loc_AB6D:
        ; AB6D PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
loc_AB6F:
        ; AB6F LDA #$00 ; give up
        lda #$00
        ; AB71 STA <$1B,X
        ldy #27
        sta (rX),y
        ; AB74 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
