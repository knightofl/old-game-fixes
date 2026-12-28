; CODE5: translated from the arcade code b0:681B - b0:6EAA

; Once per pass, before anybody moves: players against enemies, player against player, items against everybody. U kept.
hits_check:
        ; b0:681B PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b0:681D LDA #$00
        lda #$00
        ; b0:681F STA hit_idx_a ; object A = player 1, then player 2
        sta a:hit_idx_a
        ; b0:6822 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b0:6825 STX hit_obj_a
        ldx z:rX
        stx a:hit_obj_a+1
        ldx z:rX+1
        stx a:hit_obj_a
b0_loc_6828:
        ; b0:6828 JSR hits_player_enemies
        jsr hits_player_enemies
        ; b0:682B LDD hit_obj_a
        ldx a:hit_obj_a+1
        stx z:rB
        lda a:hit_obj_a
        ; b0:682E ADDD #$005E ; next player record
        tax
        clc
        lda z:rB
        adc #$5E
        sta z:rB
        txa
        adc #$00
        ; b0:6831 STD hit_obj_a
        sta a:hit_obj_a
        ldx z:rB
        stx a:hit_obj_a+1
        ; b0:6834 INC hit_idx_a
        inc a:hit_idx_a
        ; b0:6837 LDA hit_idx_a
        lda a:hit_idx_a
        ; b0:683A CMPA #$02 ; two players
        cmp #$02
        ; b0:683C BNE b0_loc_6828
        bne b0_loc_6828
        ; b0:683E JSR hits_player_player
        jsr hits_player_player
        ; b0:6841 JSR items_check
        jsr items_check
        ; b0:6844 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Player hit_obj_a against all enemies.
hits_player_enemies:
        ; b0:6846 LDX hit_obj_a
        ldx a:hit_obj_a+1
        stx z:rX
        ldx a:hit_obj_a
        stx z:rX+1
        ; b0:6849 LDA ,X
        lda (rX)
        ; b0:684B ANDA #$C0
        and #$C0
        ; b0:684D CMPA #$C0
        cmp #$C0
        ; b0:684F LBNE b0_loc_690E ; not active or not in play (still blinking after a new life)
        beq *+5
        jmp b0_loc_690E
        ; b0:6853 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:6856 LBPL b0_loc_690E ; state not initialised yet: wait for the next pass
        bmi *+5
        jmp b0_loc_690E
        ; b0:685A LDA <<2,X
        ldy #2
        lda (rX),y
        ; b0:685C ANDA #$7F
        and #$7F
        ; b0:685E CMPA #$7F ; pose $7F: the partner shows both, use its record
        cmp #$7F
        ; b0:6860 BNE hits_a_enemies ; not hidden
        bne hits_a_enemies
        ; b0:6862 LDX <$2D,X ; record of the holder instead
        ldy #45
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1

; Object X (hit_obj_a, number hit_idx_a) against all nine enemies, in both directions. Entry for a thrown enemy: b0:6D8C, never used.
hits_a_enemies:
        ; b0:6865 JSR hit_set_get
        jsr hit_set_get
        ; b0:6868 STY hit_set_a ; the set of A stays the same for the loop
        ldx z:rY
        stx a:hit_set_a+1
        ldx z:rY+1
        stx a:hit_set_a
        ; b0:686C LDA #$02 ; enemies are the numbers 2-10
        lda #$02
        ; b0:686E STA hit_idx_b
        sta a:hit_idx_b
        ; b0:6871 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; b0:6874 STX hit_obj_b
        ldx z:rX
        stx a:hit_obj_b+1
        ldx z:rX+1
        stx a:hit_obj_b
b0_loc_6877:
        ; b0:6877 LDX hit_obj_b ; X = enemy
        ldx a:hit_obj_b+1
        stx z:rX
        ldx a:hit_obj_b
        stx z:rX+1
        ; b0:687A LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:687D BEQ b0_loc_6891 ; state 0: may be just set
        beq b0_loc_6891
        ; b0:687F CMPA #$07 ; state 7 = attack
        cmp #$07
        ; b0:6881 BEQ b0_loc_6891
        beq b0_loc_6891
        ; b0:6883 BITA #$80 ; only states that have been initialised, and 0 or 7
        bit #$80
        ; b0:6885 LBEQ b0_loc_68F9 ; state just set: not hit in this pass
        bne *+5
        jmp b0_loc_68F9
        ; b0:6889 ANDA #$7F
        and #$7F
        ; b0:688B CMPA #$05 ; state 5 = lying: cannot be hit and does not hit
        cmp #$05
        ; b0:688D LBEQ b0_loc_68F9
        bne *+5
        jmp b0_loc_68F9
b0_loc_6891:
        ; b0:6891 LDA ,X
        lda (rX)
        ; b0:6893 LBPL b0_loc_68F9 ; record not in use
        bmi *+5
        jmp b0_loc_68F9
        ; b0:6897 BITA #$40 ; not in play yet
        bit #$40
        ; b0:6899 LBEQ b0_loc_68F9
        bne *+5
        jmp b0_loc_68F9
        ; b0:689D LDY hit_obj_a ; Y = player
        ldx a:hit_obj_a+1
        stx z:rY
        ldx a:hit_obj_a
        stx z:rY+1
        ; b0:68A1 LDA <$31,Y ; +$31 b3/b4: one of the two is on a ladder
        ldy #49
        lda (rY),y
        ; b0:68A4 ORA <$31,X
        ldy #49
        ora (rX),y
        ; b0:68A7 BITA #$18 ; on a ladder: both ways use the same limit of 8, so the test has no effect
        bit #$18
        ; b0:68A9 BEQ b0_loc_68B9
        beq b0_loc_68B9
        ; b0:68AB LDB hit_idx_a
        ldx a:hit_idx_a
        stx z:rB
        ; b0:68AE LSLB  ; distance fields of player 1 or 2
        asl z:rB
        ; b0:68AF ADDB #$3B
        lda z:rB
        clc
        adc #$3B
        sta z:rB
        ; b0:68B1 LDA B,X ; distance in depth
        ldy z:rB
        lda (rX),y
        ; b0:68B3 CMPA #$08
        cmp #$08
        ; b0:68B5 BCC b0_loc_68F9 ; 8 pixels or more: no contact
        bcs b0_loc_68F9
        ; b0:68B7 BRA b0_loc_68C5
        bra b0_loc_68C5
b0_loc_68B9:
        ; b0:68B9 LDB hit_idx_a ; the same without a ladder
        ldx a:hit_idx_a
        stx z:rB
        ; b0:68BC LSLB
        asl z:rB
        ; b0:68BD ADDB #$3B ; +$3B = distance to player 1, +$3D = to player 2, limited to $FF
        lda z:rB
        clc
        adc #$3B
        sta z:rB
        ; b0:68BF LDA B,X
        ldy z:rB
        lda (rX),y
        ; b0:68C1 CMPA #$08 ; +$3B/+$3D = distance in y to player 1/2
        cmp #$08
        ; b0:68C3 BCC b0_loc_68F9 ; more than 7 pixels apart in depth: no contact
        bcs b0_loc_68F9
b0_loc_68C5:
        ; b0:68C5 LDB hit_idx_a
        ldx a:hit_idx_a
        stx z:rB
        ; b0:68C8 LSLB
        asl z:rB
        ; b0:68C9 ADDB #$3A ; +$3A and +$3C
        lda z:rB
        clc
        adc #$3A
        sta z:rB
        ; b0:68CB LDA B,X
        ldy z:rB
        lda (rX),y
        ; b0:68CD CMPA #$30 ; +$3A/+$3C = distance in x to player 1/2
        cmp #$30
        ; b0:68CF BCC b0_loc_68F9 ; 48 pixels or more apart in x: no contact
        bcs b0_loc_68F9
        ; b0:68D1 JSR hit_set_get ; Y = hit set of the enemy
        jsr hit_set_get
        ; b0:68D4 STY hit_set_b
        ldx z:rY
        stx a:hit_set_b+1
        ldx z:rY+1
        stx a:hit_set_b
        ; b0:68D8 LDA hit_idx_a
        lda a:hit_idx_a
        ; b0:68DB CMPA #$02 ; A is a player
        cmp #$02
        ; b0:68DD BCC b0_loc_68EC ; a thrown enemy is not hit by the others
        bcs b0_loc_68EC
        ; b0:68DF LDB #$02 ; enemy attacks
        ldx #$02
        stx z:rB
        ; b0:68E1 LDA #$01
        lda #$01
        ; b0:68E3 JSR hit_roles ; the enemy attacks first
        jsr hit_roles
        ; b0:68E6 JSR hit_test
        jsr hit_test
        ; b0:68E9 JSR hit_effects
        jsr hit_effects
b0_loc_68EC:
        ; b0:68EC LDB #$00 ; object A attacks
        stz z:rB
        ; b0:68EE LDA #$00
        lda #$00
        ; b0:68F0 JSR hit_roles ; then the player, even if he has been hit just now
        jsr hit_roles
        ; b0:68F3 JSR hit_test
        jsr hit_test
        ; b0:68F6 JSR hit_effects
        jsr hit_effects
b0_loc_68F9:
        ; b0:68F9 LDD hit_obj_b
        ldx a:hit_obj_b+1
        stx z:rB
        lda a:hit_obj_b
        ; b0:68FC ADDD #$0055 ; next enemy
        tax
        clc
        lda z:rB
        adc #$55
        sta z:rB
        txa
        adc #$00
        ; b0:68FF STD hit_obj_b
        sta a:hit_obj_b
        ldx z:rB
        stx a:hit_obj_b+1
        ; b0:6902 INC hit_idx_b
        inc a:hit_idx_b
        ; b0:6905 LDA hit_idx_b
        lda a:hit_idx_b
        ; b0:6908 CMPA #$0B ; 9 enemies
        cmp #$0B
        ; b0:690A LBNE b0_loc_6877
        beq *+5
        jmp b0_loc_6877
b0_loc_690E:
        ; b0:690E RTS
        rts

; Player 1 against player 2, in both directions: friendly fire is on.
hits_player_player:
        ; b0:690F LDA player1
        lda a:player1
        ; b0:6912 ANDA #$C0
        and #$C0
        ; b0:6914 CMPA #$C0
        cmp #$C0
        ; b0:6916 LBNE b0_loc_69E1 ; player 1 not in play
        beq *+5
        jmp b0_loc_69E1
        ; b0:691A LDA player2
        lda a:player2
        ; b0:691D ANDA #$C0
        and #$C0
        ; b0:691F CMPA #$C0
        cmp #$C0
        ; b0:6921 LBNE b0_loc_69E1 ; player 2 not in play
        beq *+5
        jmp b0_loc_69E1
        ; b0:6925 LDA #$00
        lda #$00
        ; b0:6927 STA hit_idx_a
        sta a:hit_idx_a
        ; b0:692A LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b0:692D STX hit_obj_a
        ldx z:rX
        stx a:hit_obj_a+1
        ldx z:rX+1
        stx a:hit_obj_a
        ; b0:6930 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:6933 LBPL b0_loc_69E1 ; state not initialised yet
        bmi *+5
        jmp b0_loc_69E1
        ; b0:6937 ANDA #$7F
        and #$7F
        ; b0:6939 CMPA #$06 ; state 6 = holds somebody
        cmp #$06
        ; b0:693B BNE b0_loc_6949
        bne b0_loc_6949
        ; b0:693D LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:6941 CMPY #$0400 ; not while player 1 holds player 2
        ldx z:rY+1
        cpx #$04
        bne L166_
        ldx z:rY
        cpx #$00
L166_:
        ; b0:6945 LBEQ b0_loc_69E1 ; the held one cannot be hit by his holder here
        bne *+5
        jmp b0_loc_69E1
b0_loc_6949:
        ; b0:6949 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b0:694B ANDA #$7F
        and #$7F
        ; b0:694D CMPA #$7F ; pose $7F: hidden, drawn by the partner
        cmp #$7F
        ; b0:694F BNE b0_loc_695B
        bne b0_loc_695B
        ; b0:6951 LDX <$2D,X ; holder of player 1
        ldy #45
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        ; b0:6954 CMPX #$0400 ; player 2 himself holds him: go on with his record
        ldx z:rX+1
        cpx #$04
        bne L167_
        ldx z:rX
        cpx #$00
L167_:
        ; b0:6957 LBNE b0_loc_69E1 ; player 1 is shown by an enemy: no test at all
        beq *+5
        jmp b0_loc_69E1
b0_loc_695B:
        ; b0:695B JSR hit_set_get
        jsr hit_set_get
        ; b0:695E STY hit_set_a ; set of player 1
        ldx z:rY
        stx a:hit_set_a+1
        ldx z:rY+1
        stx a:hit_set_a
        ; b0:6962 LDA #$01
        lda #$01
        ; b0:6964 STA hit_idx_b
        sta a:hit_idx_b
        ; b0:6967 LDX #player2
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; b0:696A STX hit_obj_b
        ldx z:rX
        stx a:hit_obj_b+1
        ldx z:rX+1
        stx a:hit_obj_b
        ; b0:696D LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:6970 BPL b0_loc_69E1 ; state not initialised yet
        bmi *+5
        jmp b0_loc_69E1
        ; b0:6972 ANDA #$7F
        and #$7F
        ; b0:6974 CMPA #$06 ; state 6 = holds somebody
        cmp #$06
        ; b0:6976 BNE b0_loc_6984
        bne b0_loc_6984
        ; b0:6978 LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:697C CMPY #$03A2 ; not while player 2 holds player 1
        ldx z:rY+1
        cpx #$03
        bne L168_
        ldx z:rY
        cpx #$A2
L168_:
        ; b0:6980 LBEQ b0_loc_69E1 ; the same the other way round
        bne *+5
        jmp b0_loc_69E1
b0_loc_6984:
        ; b0:6984 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b0:6986 ANDA #$7F
        and #$7F
        ; b0:6988 CMPA #$7F
        cmp #$7F
        ; b0:698A BNE b0_loc_698F ; player 2 is hidden
        bne b0_loc_698F
        ; b0:698C LDX <$2D,X ; unlike for player 1 the record of the holding enemy is used: player 1 can hit player 2 through the box of that enemy
        ldy #45
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
b0_loc_698F:
        ; b0:698F JSR hit_set_get
        jsr hit_set_get
        ; b0:6992 STY hit_set_b ; set of player 2 or of his holder
        ldx z:rY
        stx a:hit_set_b+1
        ldx z:rY+1
        stx a:hit_set_b
        ; b0:6996 LDX hit_obj_a
        ldx a:hit_obj_a+1
        stx z:rX
        ldx a:hit_obj_a
        stx z:rX+1
        ; b0:6999 LDY hit_obj_b
        ldx a:hit_obj_b+1
        stx z:rY
        ldx a:hit_obj_b
        stx z:rY+1
        ; b0:699D LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:699F SUBD <<6,Y ; distance in depth
        tax
        sec
        lda z:rB
        ldy #7
        sbc (rY),y
        sta z:rB
        txa
        dey
        sbc (rY),y
        tax
        ; b0:69A1 BPL b0_loc_69A6
        bpl b0_loc_69A6
        ; b0:69A3 JSR hit_negate_d ; absolute value
        jsr hit_negate_d
b0_loc_69A6:
        ; b0:69A6 LDA <$31,X
        ldy #49
        lda (rX),y
        ; b0:69A9 ORA <$31,Y
        ldy #49
        ora (rY),y
        ; b0:69AC BITA #$18 ; on a ladder: the same limit both ways
        bit #$18
        ; b0:69AE BEQ b0_loc_69B6
        beq b0_loc_69B6
        ; b0:69B0 CMPB #$08 ; only the low byte is compared: 256 pixels count as 0. The picture is too small for that
        ldx z:rB
        cpx #$08
        ; b0:69B2 BCC b0_loc_69E1 ; too far in depth
        bcs b0_loc_69E1
        ; b0:69B4 BRA b0_loc_69BA
        bra b0_loc_69BA
b0_loc_69B6:
        ; b0:69B6 CMPB #$08
        ldx z:rB
        cpx #$08
        ; b0:69B8 BCC b0_loc_69E1 ; 8 pixels or more apart in depth
        bcs b0_loc_69E1
b0_loc_69BA:
        ; b0:69BA LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:69BC SUBD <<4,Y ; distance in x
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rY),y
        sta z:rB
        txa
        dey
        sbc (rY),y
        tax
        ; b0:69BE BPL b0_loc_69C3
        bpl b0_loc_69C3
        ; b0:69C0 JSR hit_negate_d
        jsr hit_negate_d
b0_loc_69C3:
        ; b0:69C3 CMPB #$30 ; 48 pixels
        ldx z:rB
        cpx #$30
        ; b0:69C5 BCC b0_loc_69E1 ; too far in x
        bcs b0_loc_69E1
        ; b0:69C7 LDB #$02
        ldx #$02
        stx z:rB
        ; b0:69C9 LDA #$01
        lda #$01
        ; b0:69CB JSR hit_roles ; player 2 attacks
        jsr hit_roles
        ; b0:69CE JSR hit_test
        jsr hit_test
        ; b0:69D1 JSR hit_effects
        jsr hit_effects
        ; b0:69D4 LDB #$00
        stz z:rB
        ; b0:69D6 LDA #$00
        lda #$00
        ; b0:69D8 JSR hit_roles ; player 1 attacks
        jsr hit_roles
        ; b0:69DB JSR hit_test
        jsr hit_test
        ; b0:69DE JSR hit_effects
        jsr hit_effects
b0_loc_69E1:
        ; b0:69E1 RTS
        rts

; Choose attacker and defender for hit_test. In: A = 0, B = 0: object A attacks; A = 1, B = 2: object B attacks. Out: atk_ and def_ variables.
hit_roles:
        ; b0:69E2 LDX #hit_set_a
        ldx #<(hit_set_a)
        stx z:rX
        ldx #>(hit_set_a)
        stx z:rX+1
        ; b0:69E5 LDX B,X ; A is a byte index, B a word index into the pairs _a, _b
        ldy z:rB
        tax
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        sax
        ; b0:69E7 STX atk_set
        ldx z:rX
        stx a:atk_set+1
        ldx z:rX+1
        stx a:atk_set
        ; b0:69EA LDX #hit_obj_a ; the record
        ldx #<(hit_obj_a)
        stx z:rX
        ldx #>(hit_obj_a)
        stx z:rX+1
        ; b0:69ED LDX B,X
        ldy z:rB
        tax
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        sax
        ; b0:69EF STX atk_obj
        ldx z:rX
        stx a:atk_obj+1
        ldx z:rX+1
        stx a:atk_obj
        ; b0:69F2 PSHS A
        pha
        ; b0:69F4 LDX #hit_idx_a ; the number
        ldx #<(hit_idx_a)
        stx z:rX
        ldx #>(hit_idx_a)
        stx z:rX+1
        ; b0:69F7 LDA A,X
        tay
        lda (rX),y
        ; b0:69F9 STA atk_idx
        sta a:atk_idx
        ; b0:69FC PULS A
        pla
        ; b0:69FE EORB #$02 ; the other one is the defender
        tax
        lda z:rB
        eor #$02
        sta z:rB
        sax
        ; b0:6A00 EORA #$01
        eor #$01
        ; b0:6A02 LDX #hit_set_a ; its set
        ldx #<(hit_set_a)
        stx z:rX
        ldx #>(hit_set_a)
        stx z:rX+1
        ; b0:6A05 LDX B,X
        ldy z:rB
        tax
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        sax
        ; b0:6A07 STX def_set
        ldx z:rX
        stx a:def_set+1
        ldx z:rX+1
        stx a:def_set
        ; b0:6A0A LDX #hit_obj_a ; its record
        ldx #<(hit_obj_a)
        stx z:rX
        ldx #>(hit_obj_a)
        stx z:rX+1
        ; b0:6A0D LDX B,X
        ldy z:rB
        tax
        lda (rX),y
        sta z:rT
        iny
        lda (rX),y
        sta z:rX
        lda z:rT
        sta z:rX+1
        sax
        ; b0:6A0F STX def_obj
        ldx z:rX
        stx a:def_obj+1
        ldx z:rX+1
        stx a:def_obj
        ; b0:6A12 PSHS A
        ; b0:6A14 LDX #hit_idx_a ; its number
        ldx #<(hit_idx_a)
        stx z:rX
        ldx #>(hit_idx_a)
        stx z:rX+1
        ; b0:6A17 LDA A,X
        tay
        lda (rX),y
        ; b0:6A19 STA def_idx
        sta a:def_idx
        ; b0:6A1C PULS A
        ; b0:6A1E RTS
        rts

; In: X = object. Out: Y = hit set for its pose and type class. X kept.
; Pose $7F has no entry in hit_pose_tbl: the list is then taken from b0:6FEA, and types 8 and up get the address $FFFF.
hit_set_get:
        ; b0:6A1F LEAS <<-2,S ; locals: 0 type, 1 pose
        phx
        phx
        ; b0:6A21 LDA <$16,X
        ldy #22
        lda (rX),y
        ; b0:6A24 ANDA #$06 ; +$16 b1 = type and pose of the partner count, b2 = own pose with the type of the partner (holder)
        and #$06
        ; b0:6A26 CMPA #$02
        cmp #$02
        ; b0:6A28 BEQ b0_loc_6A38 ; b1: partner as a whole
        beq b0_loc_6A38
        ; b0:6A2A CMPA #$04
        cmp #$04
        ; b0:6A2C BEQ b0_loc_6A46 ; b2: type of the partner
        beq b0_loc_6A46
        ; b0:6A2E LDA <<1,X ; no hold: own type and own pose
        ldy #1
        lda (rX),y
        ; b0:6A30 STA ,S
        tsx
        sta a:$2101+0,x
        ; b0:6A32 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b0:6A34 STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b0:6A36 BRA b0_loc_6A52
        bra b0_loc_6A52
b0_loc_6A38:
        ; b0:6A38 LDY <$2D,X ; type and pose of the partner. Never executed: no code sets b1 of +$16
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:6A3C LDA <<1,Y
        ldy #1
        lda (rY),y
        ; b0:6A3E STA ,S
        tsx
        sta a:$2101+0,x
        ; b0:6A40 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b0:6A42 STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b0:6A44 BRA b0_loc_6A52
        bra b0_loc_6A52
b0_loc_6A46:
        ; b0:6A46 LDA <<2,X ; holder: own pose
        ldy #2
        lda (rX),y
        ; b0:6A48 STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b0:6A4A LDY <$2D,X ; the held one
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:6A4E LDA <<1,Y ; type of the held one
        ldy #1
        lda (rY),y
        ; b0:6A50 STA ,S
        tsx
        sta a:$2101+0,x
b0_loc_6A52:
        ; b0:6A52 LDA <<1,S
        tsx
        lda a:$2101+1,x
        ; b0:6A54 ANDA #$7F ; without the facing bit
        and #$7F
        ; b0:6A56 LSLA
        asl a
        ; b0:6A57 TFR A,B ; D = pose * 2
        sta z:rB
        ; b0:6A59 CLRA
        cla
        ; b0:6A5A LDY #hit_pose_tbl
        ldx #<(hit_pose_tbl)
        stx z:rY
        ldx #>(hit_pose_tbl)
        stx z:rY+1
        ; b0:6A5E LDY D,Y ; list of the pose; $7F reads the word behind the table and takes b0:6FEA as list, see the header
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
        ; b0:6A61 PSHU Y
        tay
        sec
        lda z:rU
        sbc #2
        sta z:rU
        bcs L169_
        dec z:rU+1
L169_:
        tya
        ldy #0
        lda z:rY+1
        sta (rU),y
        ldy #1
        lda z:rY
        sta (rU),y
        ; b0:6A63 LDY #hit_class_tbl
        ldx #<(hit_class_tbl)
        stx z:rY
        ldx #>(hit_class_tbl)
        stx z:rY+1
        ; b0:6A67 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b0:6A69 ANDA #$3F ; types up to $3F, the table ends at $23
        and #$3F
        ; b0:6A6B LDA A,Y ; class 0-4
        tay
        lda (rY),y
        ; b0:6A6D LSLA
        asl a
        ; b0:6A6E PULU Y
        sta z:rT
        ldy #0
        lda (rU),y
        sta z:rY+1
        ldy #1
        lda (rU),y
        sta z:rY
        lda z:rT
        inc z:rU
        bne L170_
        inc z:rU+1
L170_:
        inc z:rU
        bne L171_
        inc z:rU+1
L171_:
        ; b0:6A70 LDY A,Y ; hit set of this class
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6A73 LEAS <<2,S
        plx
        plx
        ; b0:6A75 RTS
        rts
b0_loc_6C1F:
        ; b0:6C1F LEAY <<4,Y ; skip the two pairs state, reaction
        tay
        clc
        lda z:rY
        adc #4
        sta z:rY
        bcc L185_
        inc z:rY+1
L185_:
        tya
        ; b0:6C21 BRA b0_loc_6BD3
        jmp b0_loc_6BD3

; Hit test between the attacker and the defender. In: the variables of hit_roles. Out: carry set = hit; new state +$23, reaction +$22, damage
; +$20 and attacker +$2A are stored in the defender, the hit is carried out later by damage_apply. Changes all registers but U.
hit_test:
        ; b0:6A9A LDA atk_idx
        lda a:atk_idx
        ; b0:6A9D CMPA def_idx ; nobody hits himself
        cmp a:def_idx
        ; b0:6AA0 LBEQ b0_loc_6D61 ; only possible with a thrown enemy
        bne *+5
        jmp b0_loc_6D61
        ; b0:6AA4 LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6AA7 LDY def_obj
        ldx a:def_obj+1
        stx z:rY
        ldx a:def_obj
        stx z:rY+1
        ; b0:6AAB LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:6AAE ANDA <$1B,Y ; both states initialised
        ldy #27
        and (rY),y
        ; b0:6AB1 BMI b0_loc_6AC8 ; b7 set in both
        bmi b0_loc_6AC8
        ; b0:6AB3 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:6AB6 BEQ b0_loc_6AC8 ; or one of the two is in state 0
        beq b0_loc_6AC8
        ; b0:6AB8 CMPA #$07 ; or 7, just set and not initialised yet
        cmp #$07
        ; b0:6ABA BEQ b0_loc_6AC8
        beq b0_loc_6AC8
        ; b0:6ABC LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:6ABF BEQ b0_loc_6AC8
        beq b0_loc_6AC8
        ; b0:6AC1 CMPA #$07 ; defender attacks as well
        cmp #$07
        ; b0:6AC3 BEQ b0_loc_6AC8
        beq b0_loc_6AC8
        ; b0:6AC5 JMP b0_loc_6D61 ; otherwise no hit in this pass
        jmp b0_loc_6D61
b0_loc_6AC8:
        ; b0:6AC8 LDA def_idx
        lda a:def_idx
        ; b0:6ACB CMPA #$01
        cmp #$01
        ; b0:6ACD BHI b0_loc_6AD6 ; the defender is an enemy
        beq L172_
        bcs b0_loc_6AD6
L172_:
        ; b0:6ACF LDA <$14,X
        ldy #20
        lda (rX),y
        ; b0:6AD2 LBMI b0_loc_6D61 ; b7 of +$14: this attack of the enemy has hit already; cleared by the next state_begin
        bpl *+5
        jmp b0_loc_6D61
b0_loc_6AD6:
        ; b0:6AD6 LDX atk_set
        ldx a:atk_set+1
        stx z:rX
        ldx a:atk_set
        stx z:rX+1
        ; b0:6AD9 LDY def_set
        ldx a:def_set+1
        stx z:rY
        ldx a:def_set
        stx z:rY+1
        ; b0:6ADD LDA ,X ; priority of the attack, 0 or 1 in the ROM. X or Y can be $FFFF here (pose $7F): reads the low byte of the reset vector, 0
        cla
        ldx z:rX+1
        inx
        beq Qx06ADD
        lda (rX)
Qx06ADD:
        ; b0:6ADF CMPA ,Y ; compared with the priority of the defender: the higher one wins, equal ones both hit
        ldx z:rY+1
        inx
        bne Qx06ADF
        cmp #0
        bra Qy06ADF
Qx06ADF:
        cmp (rY)
Qy06ADF:
        ; b0:6AE1 LBMI b0_loc_6D61 ; defender is stronger; with 0 and 1 only this means: no attack
        bpl *+5
        jmp b0_loc_6D61
        ; b0:6AE5 BNE b0_loc_6AED ; attacker is stronger
        bne b0_loc_6AED
        ; b0:6AE7 CMPA #$00 ; both 0: no attack
        cmp #$00
        ; b0:6AE9 LBEQ b0_loc_6D61
        bne *+5
        jmp b0_loc_6D61
b0_loc_6AED:
        ; b0:6AED LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6AF0 LDY def_obj
        ldx a:def_obj+1
        stx z:rY
        ldx a:def_obj
        stx z:rY+1
        ; b0:6AF4 LDD <$2A,Y
        ldy #43
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:6AF7 CMPD atk_obj ; same attacker as the last time
        cmp a:atk_obj
        bne L173_
        ldx z:rB
        cpx a:atk_obj+1
L173_:
        ; b0:6AFB BNE b0_loc_6B29 ; somebody else: no further question
        bne b0_loc_6B29
        ; b0:6AFD LDX <$2A,Y ; X = the attacker again
        ldy #42
        lda (rY),y
        sta z:rX+1
        iny
        lda (rY),y
        sta z:rX
        ; b0:6B00 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:6B03 ANDA #$7F
        and #$7F
        ; b0:6B05 CMPA #$00 ; attacker is in state 0 (grabs by walking into him): allowed
        cmp #$00
        ; b0:6B07 BEQ b0_loc_6B29
        beq b0_loc_6B29
        ; b0:6B09 CMPA #$07 ; not in the attack state
        cmp #$07
        ; b0:6B0B BNE b0_loc_6B18
        bne b0_loc_6B18
        ; b0:6B0D LDA <$1E,X
        ldy #30
        lda (rX),y
        ; b0:6B10 CMPA #$07 ; attacks 7 and 8 of a player (on a dazed opponent) may hit repeatedly
        cmp #$07
        ; b0:6B12 BEQ b0_loc_6B29 ; attack 7
        beq b0_loc_6B29
        ; b0:6B14 CMPA #$08
        cmp #$08
        ; b0:6B16 BEQ b0_loc_6B29 ; attack 8
        beq b0_loc_6B29
b0_loc_6B18:
        ; b0:6B18 LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6B1B LDY def_obj
        ldx a:def_obj+1
        stx z:rY
        ldx a:def_obj
        stx z:rY+1
        ; b0:6B1F LDA <$29,Y ; number of the attack that hit him last
        ldy #41
        lda (rY),y
        ; b0:6B22 CMPA <$1D,X ; the same swing: each one hits only once
        ldy #29
        cmp (rX),y
        ; b0:6B25 LBEQ b0_loc_6D61 ; no second hit by the same swing
        bne *+5
        jmp b0_loc_6D61
b0_loc_6B29:
        ; b0:6B29 LDX atk_set
        ldx a:atk_set+1
        stx z:rX
        ldx a:atk_set
        stx z:rX+1
        ; b0:6B2C LDD <<4,X ; pointer to the attack box
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:6B2E STD atk_box
        sta a:atk_box
        ldx z:rB
        stx a:atk_box+1
        ; b0:6B31 LDX def_set
        ldx a:def_set+1
        stx z:rX
        ldx a:def_set
        stx z:rX+1
        ; b0:6B34 LDD <<2,X ; pointer to the body box
        ldy #3
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:6B36 STD def_box
        sta a:def_box
        ldx z:rB
        stx a:def_box+1
        ; b0:6B39 CMPD #body_box_none ; empty body box: cannot be hit
        cmp #>(body_box_none)
        bne L174_
        ldx z:rB
        cpx #<(body_box_none)
L174_:
        ; b0:6B3D LBEQ b0_loc_6D61 ; no body, no hit
        bne *+5
        jmp b0_loc_6D61
        ; b0:6B41 LDX atk_box
        ldx a:atk_box+1
        stx z:rX
        ldx a:atk_box
        stx z:rX+1
        ; b0:6B44 LDA ,X ; x offset
        lda (rX)
        ; b0:6B46 LDB <<2,X ; width
        tax
        ldy #2
        lda (rX),y
        sta z:rB
        sax
        ; b0:6B48 LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6B4B JSR box_left_edge ; left edge of the attack box
        jsr box_left_edge
        ; b0:6B4E STD box1_x
        sta a:box1_x
        ldx z:rB
        stx a:box1_x+1
        ; b0:6B51 LDX def_box
        ldx a:def_box+1
        stx z:rX
        ldx a:def_box
        stx z:rX+1
        ; b0:6B54 LDA ,X
        lda (rX)
        ; b0:6B56 LDB <<2,X
        tax
        ldy #2
        lda (rX),y
        sta z:rB
        sax
        ; b0:6B58 LDX def_obj
        ldx a:def_obj+1
        stx z:rX
        ldx a:def_obj
        stx z:rX+1
        ; b0:6B5B JSR box_left_edge ; left edge of the body box
        jsr box_left_edge
        ; b0:6B5E STD box2_x
        sta a:box2_x
        ldx z:rB
        stx a:box2_x+1
        ; b0:6B61 LDD box1_x ; find the box that is further left
        ldx a:box1_x+1
        stx z:rB
        lda a:box1_x
        ; b0:6B64 CMPD box2_x
        cmp a:box2_x
        bne L175_
        ldx z:rB
        cpx a:box2_x+1
L175_:
        ; b0:6B68 BCS b0_loc_6B75
        bcc b0_loc_6B75
        ; b0:6B6A LDX def_box ; body box is on the left: its width counts
        ldx a:def_box+1
        stx z:rX
        ldx a:def_box
        stx z:rX+1
        ; b0:6B6D LDD box1_x
        ldx a:box1_x+1
        stx z:rB
        lda a:box1_x
        ; b0:6B70 SUBD box2_x ; how far the attack box is to the right
        tax
        sec
        lda z:rB
        sbc a:box2_x+1
        sta z:rB
        txa
        sbc a:box2_x
        ; b0:6B73 BRA b0_loc_6B7E
        bra b0_loc_6B7E
b0_loc_6B75:
        ; b0:6B75 LDX atk_box ; attack box is on the left
        ldx a:atk_box+1
        stx z:rX
        ldx a:atk_box
        stx z:rX+1
        ; b0:6B78 LDD box2_x
        ldx a:box2_x+1
        stx z:rB
        lda a:box2_x
        ; b0:6B7B SUBD box1_x ; how far the body box is to the right
        tax
        sec
        lda z:rB
        sbc a:box1_x+1
        sta z:rB
        txa
        sbc a:box1_x
b0_loc_6B7E:
        ; b0:6B7E CMPB <<2,X ; distance of the edges against the width of the left box; low byte only
        lda z:rB
        ldy #2
        cmp (rX),y
        ; b0:6B80 LBHI b0_loc_6D61 ; no overlap in x
        beq L176_
        bcc *+5
        jmp b0_loc_6D61
L176_:
        ; b0:6B84 LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6B87 LDY atk_box
        ldx a:atk_box+1
        stx z:rY
        ldx a:atk_box
        stx z:rY+1
        ; b0:6B8B CLRA
        cla
        ; b0:6B8C LDB <<1,Y ; height of the box above the feet
        tax
        ldy #1
        lda (rY),y
        sta z:rB
        sax
        ; b0:6B8E ADDD <<8,X ; bottom of the attack box
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:6B90 STD box1_pos
        sta a:box1_pos
        ldx z:rB
        stx a:box1_pos+1
        ; b0:6B93 LDX def_obj
        ldx a:def_obj+1
        stx z:rX
        ldx a:def_obj
        stx z:rX+1
        ; b0:6B96 LDY def_box
        ldx a:def_box+1
        stx z:rY
        ldx a:def_box
        stx z:rY+1
        ; b0:6B9A CLRA
        cla
        ; b0:6B9B LDB <<1,Y
        tax
        ldy #1
        lda (rY),y
        sta z:rB
        sax
        ; b0:6B9D ADDD <<8,X ; bottom of the body box
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b0:6B9F STD box2_pos
        sta a:box2_pos
        ldx z:rB
        stx a:box2_pos+1
        ; b0:6BA2 LDD box1_pos
        ldx a:box1_pos+1
        stx z:rB
        lda a:box1_pos
        ; b0:6BA5 CMPD box2_pos ; find the lower box
        cmp a:box2_pos
        bne L177_
        ldx z:rB
        cpx a:box2_pos+1
L177_:
        ; b0:6BA9 BCS b0_loc_6BB6
        bcc b0_loc_6BB6
        ; b0:6BAB LDX def_box ; body box is lower: its height counts
        ldx a:def_box+1
        stx z:rX
        ldx a:def_box
        stx z:rX+1
        ; b0:6BAE LDD box1_pos
        ldx a:box1_pos+1
        stx z:rB
        lda a:box1_pos
        ; b0:6BB1 SUBD box2_pos ; how far the attack box is higher
        tax
        sec
        lda z:rB
        sbc a:box2_pos+1
        sta z:rB
        txa
        sbc a:box2_pos
        ; b0:6BB4 BRA b0_loc_6BBF
        bra b0_loc_6BBF
b0_loc_6BB6:
        ; b0:6BB6 LDX atk_box ; attack box is lower
        ldx a:atk_box+1
        stx z:rX
        ldx a:atk_box
        stx z:rX+1
        ; b0:6BB9 LDD box2_pos
        ldx a:box2_pos+1
        stx z:rB
        lda a:box2_pos
        ; b0:6BBC SUBD box1_pos ; how far the body box is higher
        tax
        sec
        lda z:rB
        sbc a:box1_pos+1
        sta z:rB
        txa
        sbc a:box1_pos
b0_loc_6BBF:
        ; b0:6BBF CMPB <<3,X ; low byte only
        lda z:rB
        ldy #3
        cmp (rX),y
        ; b0:6BC1 LBHI b0_loc_6D61 ; no overlap in height
        beq L178_
        bcc *+5
        jmp b0_loc_6D61
L178_:
        ; b0:6BC5 LDY atk_set ; the boxes touch
        ldx a:atk_set+1
        stx z:rY
        ldx a:atk_set
        stx z:rY+1
        ; b0:6BC9 LDY <<6,Y ; now find the reaction for type and pose of the defender
        ldy #6
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6BCC STY atk_react
        ldx z:rY
        stx a:atk_react+1
        ldx z:rY+1
        stx a:atk_react
        ; b0:6BD0 LDX def_obj
        ldx a:def_obj+1
        stx z:rX
        ldx a:def_obj
        stx z:rX+1
b0_loc_6BD3:
        ; b0:6BD3 LDA ,Y ; next entry; the first one that fits decides
        lda (rY)
        ; b0:6BD5 CMPA #$FD ; end of the list: no hit
        cmp #$FD
        ; b0:6BD7 LBEQ b0_loc_6D61 ; nothing fits
        bne *+5
        jmp b0_loc_6D61
        ; b0:6BDB CMPA #$FC ; $FC: every type but this one; such entries are 7 bytes, but one is skipped as 6. Not used in the ROM
        cmp #$FC
        ; b0:6BDD BEQ b0_loc_6BFB
        beq b0_loc_6BFB
        ; b0:6BDF CMPA #$FE ; $FE: every type, the pose decides
        cmp #$FE
        ; b0:6BE1 BEQ b0_loc_6C11
        beq b0_loc_6C11
        ; b0:6BE3 CMPA #$FF ; $FF: always
        cmp #$FF
        ; b0:6BE5 BEQ b0_loc_6C23
        beq b0_loc_6C23
        ; b0:6BE7 LDA ,Y ; type of the entry
        lda (rY)
        ; b0:6BE9 JSR type_same_player ; type 1 counts as 0
        jsr type_same_player
        ; b0:6BEC PSHS A
        pha
        ; b0:6BEE LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:6BF0 JSR type_same_player
        jsr type_same_player
        ; b0:6BF3 CMPA ,S+ ; same type: now the pose
        plx
        stx z:rT
        cmp z:rT
        ; b0:6BF5 BEQ b0_loc_6C11 ; right type
        beq b0_loc_6C11
        ; b0:6BF7 LEAY <<2,Y ; skip type and pose
        inc z:rY
        bne L179_
        inc z:rY+1
L179_:
        inc z:rY
        bne L180_
        inc z:rY+1
L180_:
        ; b0:6BF9 BRA b0_loc_6C1F
        jmp b0_loc_6C1F
b0_loc_6BFB:
        ; b0:6BFB LEAY <<1,Y ; never executed: no list contains $FC in the first byte
        inc z:rY
        bne L181_
        inc z:rY+1
L181_:
        ; b0:6BFD LDA ,Y
        lda (rY)
        ; b0:6BFF JSR type_same_player
        jsr type_same_player
        ; b0:6C02 PSHS A
        pha
        ; b0:6C04 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:6C06 JSR type_same_player
        jsr type_same_player
        ; b0:6C09 CMPA ,S+
        plx
        stx z:rT
        cmp z:rT
        ; b0:6C0B BNE b0_loc_6C11
        bne b0_loc_6C11
        ; b0:6C0D LEAY <<1,Y ; wrong by one if used: the pose byte is not skipped
        inc z:rY
        bne L182_
        inc z:rY+1
L182_:
        ; b0:6C0F BRA b0_loc_6C1F
        jmp b0_loc_6C1F
b0_loc_6C11:
        ; b0:6C11 LEAY <<1,Y
        inc z:rY
        bne L183_
        inc z:rY+1
L183_:
        ; b0:6C13 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b0:6C15 ANDA #$7F ; pose of the defender
        and #$7F
        ; b0:6C17 CMPA ,Y
        cmp (rY)
        ; b0:6C19 BEQ b0_loc_6C23 ; entry fits
        beq b0_loc_6C23
        ; b0:6C1B LEAY <<1,Y
        inc z:rY
        bne L184_
        inc z:rY+1
L184_:
        ; b0:6C1D BRA b0_loc_6C1F
        jmp b0_loc_6C1F
b0_loc_6C23:
        ; b0:6C23 LEAY <<1,Y ; found; Y = first pair
        inc z:rY
        bne L186_
        inc z:rY+1
L186_:
        ; b0:6C25 LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6C28 LDA <$15,X ; tmp4 = b3 for +$15 of the defender: inverted b2 of the attacker
        ldy #21
        lda (rX),y
        ; b0:6C2B EORA #$04 ; b2 of the attacker = left or right hand
        eor #$04
        ; b0:6C2D ANDA #$04
        and #$04
        ; b0:6C2F LSLA  ; b2 to b3
        asl a
        ; b0:6C30 STA <tmp4
        sta z:tmp4
        ; b0:6C32 LDA <<3,X
        ldy #3
        lda (rX),y
        ; b0:6C34 LDX def_obj
        ldx a:def_obj+1
        stx z:rX
        ldx a:def_obj
        stx z:rX+1
        ; b0:6C37 EORA <<3,X ; different facing = the defender looks at the attacker
        ldy #3
        eor (rX),y
        ; b0:6C39 ANDA #$80
        and #$80
        ; b0:6C3B BNE b0_loc_6C3F ; looking in opposite directions = hit from the front, else second pair (from behind)
        bne b0_loc_6C3F
        ; b0:6C3D LEAY <<2,Y ; same facing: second pair, hit from behind
        inc z:rY
        bne L187_
        inc z:rY+1
L187_:
        inc z:rY
        bne L188_
        inc z:rY+1
L188_:
b0_loc_6C3F:
        ; b0:6C3F LDA ,Y+ ; new state
        lda (rY)
        inc z:rY
        bne L189_
        inc z:rY+1
L189_:
        ; b0:6C41 CMPA #$FF ; $FF: no hit
        cmp #$FF
        ; b0:6C43 LBEQ b0_loc_6D61 ; not from this side
        bne *+5
        jmp b0_loc_6D61
        ; b0:6C47 CMPA #$FC ; $FC: hold is broken, both partners are hit
        cmp #$FC
        ; b0:6C49 BEQ b0_loc_6C5B
        beq b0_loc_6C5B
        ; b0:6C4B CMPA #$10 ; never true, the states of the lists are below $10
        cmp #$10
        ; b0:6C4D LBCC b0_loc_6D61
        bcc *+5
        jmp b0_loc_6D61
        ; b0:6C51 STA <$23,X ; +$23 = new state, +$22 = kind of reaction
        ldy #35
        sta (rX),y
        ; b0:6C54 LDA ,Y
        lda (rY)
        ; b0:6C56 STA <$22,X
        ldy #34
        sta (rX),y
        ; b0:6C59 BRA b0_loc_6C99
        bra b0_loc_6C99
b0_loc_6C5B:
        ; b0:6C5B LDA ,Y ; the holder of the other player is hit by a jump kick or by the attack in pose $45: both fall
        lda (rY)
        ; b0:6C5D STA <$22,X
        ldy #34
        sta (rX),y
        ; b0:6C60 LDA #$01
        lda #$01
        ; b0:6C62 STA <$23,X ; holder: knocked down
        ldy #35
        sta (rX),y
        ; b0:6C65 LDA <$16,X
        ldy #22
        lda (rX),y
        ; b0:6C68 ANDA #$F9 ; no hold any more
        and #$F9
        ; b0:6C6A STA <$16,X
        ldy #22
        sta (rX),y
        ; b0:6C6D LDA #$10 ; 16 hits in a row: he cannot stay on his feet
        lda #$10
        ; b0:6C6F STA <$25,X
        ldy #37
        sta (rX),y
        ; b0:6C72 PSHS Y
        ; b0:6C74 LDY <$2D,X ; Y = the player he holds
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:6C78 LDA <$22,X
        ldy #34
        lda (rX),y
        ; b0:6C7B ANDA #$01 ; partner falls with the other one of the reactions 0 and 1
        and #$01
        ; b0:6C7D EORA #$01
        eor #$01
        ; b0:6C7F STA <$22,Y
        ldy #34
        sta (rY),y
        ; b0:6C82 LDA #$01 ; at once, without damage
        lda #$01
        ; b0:6C84 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b0:6C87 LDA <$16,Y
        ldy #22
        lda (rY),y
        ; b0:6C8A ANDA #$F9
        and #$F9
        ; b0:6C8C STA <$16,Y
        ldy #22
        sta (rY),y
        ; b0:6C8F LDA #$10
        lda #$10
        ; b0:6C91 STA <$25,Y
        ldy #37
        sta (rY),y
        ; b0:6C94 PULS Y
        ; b0:6C96 JMP b0_loc_6D2B
        jmp b0_loc_6D2B
b0_loc_6C99:
        ; b0:6C99 LDA <$23,X ; the two grab states need more
        ldy #35
        lda (rX),y
        ; b0:6C9C CMPA #$0C ; $0C = grabbed (holder gets state 6)
        cmp #$0C
        ; b0:6C9E BEQ b0_loc_6CAC
        beq b0_loc_6CAC
        ; b0:6CA0 CMPA #$09 ; 9 = held in the second way (holder gets state 9, defender $0A)
        cmp #$09
        ; b0:6CA2 BEQ b0_loc_6CEA
        bne *+5
        jmp b0_loc_6CEA
        ; b0:6CA4 CMPA #$FF ; never true, tested at b0:6C41 already
        cmp #$FF
        ; b0:6CA6 LBEQ b0_loc_6D61
        bne *+5
        jmp b0_loc_6D61
        ; b0:6CAA BRA b0_loc_6D2B
        jmp b0_loc_6D2B
b0_loc_6CAC:
        ; b0:6CAC LDY atk_obj
        ldx a:atk_obj+1
        stx z:rY
        ldx a:atk_obj
        stx z:rY+1
        ; b0:6CB0 LDB <$21,X
        tax
        ldy #33
        lda (rX),y
        sta z:rB
        sax
        ; b0:6CB3 ORB <$21,Y ; neither may carry an item
        tax
        lda z:rB
        ldy #33
        ora (rY),y
        sta z:rB
        sax
        ; b0:6CB6 BEQ b0_loc_6CBE ; both have empty hands
        beq b0_loc_6CBE
        ; b0:6CB8 CLR <$23,X ; no grab, and no other hit either
        ldy #35
        cla
        sta (rX),y
        ; b0:6CBB JMP b0_loc_6D61
        jmp b0_loc_6D61
b0_loc_6CBE:
        ; b0:6CBE LDB <<1,X
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; b0:6CC0 CMPB #$0A ; type $0A cannot be grabbed
        ldx z:rB
        cpx #$0A
        ; b0:6CC2 LBEQ b0_loc_6D61 ; the woman with the whip
        bne *+5
        jmp b0_loc_6D61
        ; b0:6CC6 STA <$1B,X ; victim: state $0C, hidden
        ldy #27
        sta (rX),y
        ; b0:6CC9 ORA #$80 ; +$23 for damage_apply
        ora #$80
        ; b0:6CCB STA <$23,X ; b7: no test of the pose in damage_apply
        ldy #35
        sta (rX),y
        ; b0:6CCE LDA #$00
        lda #$00
        ; b0:6CD0 STA <$25,X ; hits in a row start anew
        ldy #37
        sta (rX),y
        ; b0:6CD3 LDD atk_obj
        ldx a:atk_obj+1
        stx z:rB
        lda a:atk_obj
        ; b0:6CD6 STD <$2D,X ; +$2D links holder and victim
        ldy #45
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:6CD9 LDY atk_obj ; the holder
        ldx a:atk_obj+1
        stx z:rY
        ldx a:atk_obj
        stx z:rY+1
        ; b0:6CDD LDA #$06 ; attacker: state 6, holds
        lda #$06
        ; b0:6CDF STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b0:6CE2 LDD def_obj
        ldx a:def_obj+1
        stx z:rB
        lda a:def_obj
        ; b0:6CE5 STD <$2D,Y
        ldy #45
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b0:6CE8 BRA b0_loc_6D2B
        jmp b0_loc_6D2B
b0_loc_6CEA:
        ; b0:6CEA LDY atk_obj ; hold from behind. Never executed: no reaction list contains state 9, this hold is started by b5:55D4
        ldx a:atk_obj+1
        stx z:rY
        ldx a:atk_obj
        stx z:rY+1
        ; b0:6CEE LDD <<4,Y
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b0:6CF0 SUBD <<4,X ; side of the attacker
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b0:6CF2 BCC b0_loc_6CF8
        bcs b0_loc_6CF8
        ; b0:6CF4 LDA #$80
        lda #$80
        ; b0:6CF6 BRA b0_loc_6CF9
        bra b0_loc_6CF9
b0_loc_6CF8:
        ; b0:6CF8 CLRA
        cla
b0_loc_6CF9:
        ; b0:6CF9 EORA <<3,Y
        ldy #3
        eor (rY),y
        ; b0:6CFB ANDA #$80 ; the attacker must look at the defender
        and #$80
        ; b0:6CFD LBEQ b0_loc_6D61 ; looks away
        bne *+5
        jmp b0_loc_6D61
        ; b0:6D01 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:6D03 CMPA #$0A ; type $0A cannot be held
        cmp #$0A
        ; b0:6D05 BEQ b0_loc_6D61
        bne *+5
        jmp b0_loc_6D61
        ; b0:6D07 LDA #$0A ; victim: state $0A
        lda #$0A
        ; b0:6D09 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b0:6D0C ORA #$80
        ora #$80
        ; b0:6D0E STA <$23,X
        ldy #35
        sta (rX),y
        ; b0:6D11 LDA #$00
        lda #$00
        ; b0:6D13 STA <$25,X
        ldy #37
        sta (rX),y
        ; b0:6D16 LDD atk_obj
        ldx a:atk_obj+1
        stx z:rB
        lda a:atk_obj
        ; b0:6D19 STD <$2D,X
        ldy #45
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b0:6D1C LDY atk_obj
        ldx a:atk_obj+1
        stx z:rY
        ldx a:atk_obj
        stx z:rY+1
        ; b0:6D20 LDA #$09 ; attacker: state 9
        lda #$09
        ; b0:6D22 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b0:6D25 LDD def_obj
        ldx a:def_obj+1
        stx z:rB
        lda a:def_obj
        ; b0:6D28 STD <$2D,Y
        ldy #45
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
b0_loc_6D2B:
        ; b0:6D2B LDY atk_set ; common end of all hits
        ldx a:atk_set+1
        stx z:rY
        ldx a:atk_set
        stx z:rY+1
        ; b0:6D2F LDA <<1,Y
        ldy #1
        lda (rY),y
        ; b0:6D31 STA <$20,X ; +$20 = damage, byte 1 of the hit set
        ldy #32
        sta (rX),y
        ; b0:6D34 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b0:6D37 ANDA #$F7 ; b3 = which picture of the reaction
        and #$F7
        ; b0:6D39 ORA <tmp4 ; picture of the reaction
        ora z:tmp4
        ; b0:6D3B ORA #$01 ; b0 = hit pending, see damage_apply
        ora #$01
        ; b0:6D3D STA <$15,X
        ldy #21
        sta (rX),y
        ; b0:6D40 LDY atk_obj
        ldx a:atk_obj+1
        stx z:rY
        ldx a:atk_obj
        stx z:rY+1
        ; b0:6D44 LDA <$1D,Y ; number of this attack
        ldy #29
        lda (rY),y
        ; b0:6D47 STA <$29,X ; +$29 = number of the attack, +$2A = attacker
        ldy #41
        sta (rX),y
        ; b0:6D4A STY <$2A,X ; attacker, see b0:6AF4
        lda z:rY+1
        ldy #42
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
        ; b0:6D4E LDA atk_idx
        lda a:atk_idx
        ; b0:6D51 CMPA #$01 ; players
        cmp #$01
        ; b0:6D53 BLS b0_loc_6D5D ; only for enemies
        bcc b0_loc_6D5D
        beq b0_loc_6D5D
        ; b0:6D55 LDA #$80 ; this attack of the enemy hits only once
        lda #$80
        ; b0:6D57 ORA <$14,Y ; b7 of +$14 = has hit
        ldy #20
        ora (rY),y
        ; b0:6D5A STA <$14,Y
        ldy #20
        sta (rY),y
b0_loc_6D5D:
        ; b0:6D5D ORCC #$01 ; hit
        sec
        ; b0:6D5F BRA b0_loc_6D63
        bra b0_loc_6D63
b0_loc_6D61:
        ; b0:6D61 ANDCC #$FE ; no hit
        clc
b0_loc_6D63:
        ; b0:6D63 RTS
        rts

; After hit_test: with carry set play the sound, give the player his score and count the hits in +$25 of the defender.
hit_effects:
        ; b0:6D91 BCC b0_loc_6DF0 ; no hit
        bcs *+5
        jmp b0_loc_6DF0
        ; b0:6D93 LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6D96 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:6D99 ANDA #$7F
        and #$7F
        ; b0:6D9B CMPA #$07 ; only state 7 (attack) has a number for sound and score
        cmp #$07
        ; b0:6D9D BNE b0_loc_6DF1 ; grab: only a sound
        bne b0_loc_6DF1
        ; b0:6D9F JSR hit_sound
        jsr hit_sound
        ; b0:6DA2 JSR hit_score
        jsr hit_score
        ; b0:6DA5 LDY def_obj ; now count the hits
        ldx a:def_obj+1
        stx z:rY
        ldx a:def_obj
        stx z:rY+1
        ; b0:6DA9 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b0:6DAC ANDA #$7F
        and #$7F
        ; b0:6DAE CMPA #$0A ; held defender: reaction instead of the attack number
        cmp #$0A
        ; b0:6DB0 BNE b0_loc_6DB7 ; not held
        bne b0_loc_6DB7
        ; b0:6DB2 LDA <$22,Y ; 0 or 1
        ldy #34
        lda (rY),y
        ; b0:6DB5 BRA b0_loc_6DCB ; held defender: reaction instead of the attack number
        bra b0_loc_6DCB
b0_loc_6DB7:
        ; b0:6DB7 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; b0:6DBA ANDA #$0F
        and #$0F
        ; b0:6DBC CMPA #$02 ; attacks 0 and 1 always count
        cmp #$02
        ; b0:6DBE BCS b0_loc_6DCB ; players count attacks 0 and 1 only
        bcc b0_loc_6DCB
        ; b0:6DC0 LDB atk_idx
        ldx a:atk_idx
        stx z:rB
        ; b0:6DC3 CMPB #$02 ; of an enemy every attack counts
        ldx z:rB
        cpx #$02
        ; b0:6DC5 BCC b0_loc_6DCB
        bcs b0_loc_6DCB
        ; b0:6DC7 BRA b0_loc_6DF0
        bra b0_loc_6DF0
b0_loc_6DCB:
        ; b0:6DCB STA <tmp15 ; second index of the table
        sta z:tmp15
        ; b0:6DCD LDX def_obj
        ldx a:def_obj+1
        stx z:rX
        ldx a:def_obj
        stx z:rX+1
        ; b0:6DD0 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b0:6DD2 ANDA #$3F
        and #$3F
        ; b0:6DD4 CMPA #$22 ; types $22 and up follow after $0A
        cmp #$22
        ; b0:6DD6 BCS b0_loc_6DDA
        bcc b0_loc_6DDA
        ; b0:6DD8 SUBA #$17 ; $22 becomes $0B
        sec
        sbc #$17
b0_loc_6DDA:
        ; b0:6DDA LSLA
        asl a
        ; b0:6DDB ORA <tmp15 ; two entries per type; an attack above 1 runs into the entries of the next types, which are all 2 as well
        ora z:tmp15
        ; b0:6DDD LDY #hit_count_tbl
        ldx #<(hit_count_tbl)
        stx z:rY
        ldx #>(hit_count_tbl)
        stx z:rY+1
        ; b0:6DE1 LDA A,Y
        tay
        lda (rY),y
        ; b0:6DE3 BEQ b0_loc_6DF0 ; 0 = does not count, not in the ROM
        beq b0_loc_6DF0
        ; b0:6DE5 ADDA <$25,X ; +$25 = hits in a row, forgotten after $40 frames
        clc
        ldy #37
        adc (rX),y
        ; b0:6DE8 STA <$25,X
        ldy #37
        sta (rX),y
        ; b0:6DEB LDA #$40 ; forgotten after $40 updates without a hit
        lda #$40
        ; b0:6DED STA <$24,X
        ldy #36
        sta (rX),y
b0_loc_6DF0:
        ; b0:6DF0 RTS
        rts
b0_loc_6DF1:
        ; b0:6DF1 LDA #$80 ; grab or attack out of a hold: sound $80
        lda #$80
        ; b0:6DF3 JSR sound_play
        jsr sound_play
        ; b0:6DF6 RTS
        rts

; Sound of attack +$1E of the attacker. Changes A, X, Y.
hit_sound:
        ; b0:6DF7 LDY #hit_sounds
        ldx #<(hit_sounds)
        stx z:rY
        ldx #>(hit_sounds)
        stx z:rY+1
        ; b0:6DFB LDX atk_obj
        ldx a:atk_obj+1
        stx z:rX
        ldx a:atk_obj
        stx z:rX+1
        ; b0:6DFE LDA <$1E,X
        ldy #30
        lda (rX),y
        ; b0:6E01 BMI b0_loc_6E0E ; b7: no sound
        bmi b0_loc_6E0E
        ; b0:6E03 ANDA #$1F
        and #$1F
        ; b0:6E05 LDA A,Y
        tay
        lda (rY),y
        ; b0:6E07 CMPA #$00 ; 0 = silent
        cmp #$00
        ; b0:6E09 BEQ b0_loc_6E0E ; silent attack
        beq b0_loc_6E0E
        ; b0:6E0B JSR sound_play
        jsr sound_play
b0_loc_6E0E:
        ; b0:6E0E RTS
        rts

; Score of attack +$1E, if the attacker is a player.
hit_score:
        ; b0:6E0F LDA atk_idx
        lda a:atk_idx
        ; b0:6E12 CMPA #$01 ; number 0 or 1 = player
        cmp #$01
        ; b0:6E14 BHI b0_loc_6E24 ; enemies get no score
        beq L190_
        bcs b0_loc_6E24
L190_:
        ; b0:6E16 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; b0:6E19 ANDA #$1F
        and #$1F
        ; b0:6E1B LDY #hit_score_codes
        ldx #<(hit_score_codes)
        stx z:rY
        ldx #>(hit_score_codes)
        stx z:rY+1
        ; b0:6E1F LDA A,Y ; index into the score table
        tay
        lda (rY),y
        ; b0:6E21 JSR score_add ; X = the player
        rol a
        eor #1
        ror a
        jsr score_add
b0_loc_6E24:
        ; b0:6E24 RTS
        rts

; Out: D = left edge of a box of object X in the world. In: A signed offset from x, B width. Mirrored if X looks to the left. X, Y kept.
box_left_edge:
        ; b0:6E6F LEAS <<-6,S ; locals: 0-1 offset, 2-3 width, 4-5 result
        phx
        phx
        phx
        phx
        phx
        phx
        ; b0:6E71 PSHU B
        ldx z:rU
        bne L191_
        dec z:rU+1
L191_:
        dec z:rU
        sta z:rT
        ldy #0
        lda z:rB
        sta (rU),y
        lda z:rT
        ; b0:6E73 TFR A,B
        sta z:rB
        ; b0:6E75 SEX  ; offset as 16 bit value
        cla
        ldx z:rB
        bpl L192_
        lda #$FF
L192_:
        ; b0:6E76 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b0:6E78 PULU B
        ldy #0
        lda (rU),y
        sta z:rB
        lda z:rT
        inc z:rU
        bne L193_
        inc z:rU+1
L193_:
        ; b0:6E7A CLR <<2,S ; width as 16 bit value
        tsx
        stz a:$2101+2,x
        ; b0:6E7C STB <<3,S
        tsx
        lda z:rB
        sta a:$2101+3,x
        ; b0:6E7E LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b0:6E80 STD <<4,S
        tsx
        sta a:$2101+4,x
        ldy z:rB
        say
        sta a:$2101+5,x
        say
        ; b0:6E82 LDA <<3,X
        ldy #3
        lda (rX),y
        ; b0:6E84 BPL b0_loc_6E96 ; looks to the right
        bpl b0_loc_6E96
        ; b0:6E86 LDD <<2,S
        tsx
        ldy a:$2101+3,x
        sty z:rB
        lda a:$2101+2,x
        ; b0:6E88 JSR hit_negate_d ; mirrored: x - offset - width
        jsr hit_negate_d
        ; b0:6E8B ADDD <<4,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+5,x
        sta z:rB
        tya
        adc a:$2101+4,x
        ; b0:6E8D STD <<4,S
        tsx
        sta a:$2101+4,x
        ldy z:rB
        say
        sta a:$2101+5,x
        say
        ; b0:6E8F LDD ,S
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b0:6E91 JSR hit_negate_d
        jsr hit_negate_d
        ; b0:6E94 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
b0_loc_6E96:
        ; b0:6E96 LDD <<4,S ; x + offset
        tsx
        ldy a:$2101+5,x
        sty z:rB
        lda a:$2101+4,x
        ; b0:6E98 ADDD ,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+1,x
        sta z:rB
        tya
        adc a:$2101+0,x
        ; b0:6E9A LEAS <<6,S
        tay
        tsx
        txa
        clc
        adc #6
        tax
        txs
        tya
        ; b0:6E9C RTS
        rts

; D = -D. Changes only D.
hit_negate_d:
        ; b0:6E9D COMA
        eor #$FF
        ; b0:6E9E COMB
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b0:6E9F ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b0:6EA2 RTS
        rts

; In and out: A = type. Player 2 counts as player 1, b7 and b6 are removed.
type_same_player:
        ; b0:6EA3 ANDA #$3F
        and #$3F
        ; b0:6EA5 CMPA #$01
        cmp #$01
        ; b0:6EA7 BNE b0_loc_6EAA
        bne b0_loc_6EAA
        ; b0:6EA9 CLRA
        cla
b0_loc_6EAA:
        ; b0:6EAA RTS
        rts
