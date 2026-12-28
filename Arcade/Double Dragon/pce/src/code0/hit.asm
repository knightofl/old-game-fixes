; CODE0: translated from the arcade code b0:675D - b0:67EB

; Object X (player or enemy), once per update: carry out a pending hit (b0 of +$15): reaction state from +$23, damage +$20 off the energy +$1F.
; Without one: count down the memory for hits in a row. In: X. Changes A, B, Y, tmp0.
damage_apply:
        ; b0:675D LDA <$15,X
        ldy #21
        lda (rX),y
        ; b0:6760 ANDA #$01 ; b0 = hit pending
        and #$01
        ; b0:6762 BEQ b0_loc_67C4 ; no hit
        bne *+5
        jmp b0_loc_67C4
        ; b0:6764 LDA <$23,X
        ldy #35
        lda (rX),y
        ; b0:6767 BMI b0_loc_6797 ; b7 of +$23 = forced, no test of the pose
        bmi b0_loc_6797
        ; b0:6769 LDA <<1,X ; type, $22 and up folded to $0B and up
        ldy #1
        lda (rX),y
        ; b0:676B CMPA #$22
        cmp #$22
        ; b0:676D BCS b0_loc_6771
        bcc b0_loc_6771
        ; b0:676F SUBA #$17 ; $22 becomes $0B
        sec
        sbc #$17
b0_loc_6771:
        ; b0:6771 LSLA
        asl a
        ; b0:6772 LDY #immune_pose_tbl
        ldx #<(immune_pose_tbl)
        stx z:rY
        ldx #>(immune_pose_tbl)
        stx z:rY+1
        ; b0:6776 LDY A,Y ; Y = list of the poses in which this type cannot be hit
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b0:6779 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b0:677B ANDA #$7F ; pose without the facing bit
        and #$7F
        ; b0:677D CMPA #$7F
        cmp #$7F
        ; b0:677F BNE b0_loc_6789 ; pose $7F: not drawn itself, use the pose of the partner
        bne b0_loc_6789
        ; b0:6781 LDY <$2D,X ; never executed: a hidden partner (state $0C) is not hit through its own record
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b0:6785 LDA <<2,Y
        ldy #2
        lda (rY),y
        ; b0:6787 ANDA #$7F
        and #$7F
b0_loc_6789:
        ; b0:6789 STA <tmp0
        sta z:tmp0
        ; b0:678B CLRA
        cla
b0_loc_678C:
        ; b0:678C LDB A,Y ; next pose of the list
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b0:678E BMI b0_loc_6797 ; end of the list: the hit takes effect
        bmi b0_loc_6797
        ; b0:6790 CMPB <tmp0
        ldx z:rB
        cpx z:tmp0
        ; b0:6792 BEQ b0_loc_67C3 ; pose that cannot be hit: the hit stays pending until the pose is over
        beq b0_loc_67C3
        ; b0:6794 INCA
        inc a
        ; b0:6795 BRA b0_loc_678C
        bra b0_loc_678C
b0_loc_6797:
        ; b0:6797 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:679A STA <tmp0 ; tmp0 = state before the hit
        sta z:tmp0
        ; b0:679C ANDA #$7F
        and #$7F
        ; b0:679E CMPA #$0A
        cmp #$0A
        ; b0:67A0 BEQ b0_loc_67E2 ; state $0A (held): no new state, no damage here; the hold code looks at +$22
        beq b0_loc_67E2
        ; b0:67A2 LDA <$23,X
        ldy #35
        lda (rX),y
        ; b0:67A5 ANDA #$7F
        and #$7F
        ; b0:67A7 STA <$1B,X ; +$23 without b7 = new state, to be initialised
        ldy #27
        sta (rX),y
        ; b0:67AA JSR hit_release_partner ; a holder lets go instead
        jsr far_s_hit_release_partner
        ; b0:67AD LDA <$15,X
        ldy #21
        lda (rX),y
        ; b0:67B0 ANDA #$FE ; hit is done
        and #$FE
        ; b0:67B2 STA <$15,X
        ldy #21
        sta (rX),y
        ; b0:67B5 LDA <$1F,X
        ldy #31
        lda (rX),y
        ; b0:67B8 BEQ b0_loc_67C3 ; no energy left: nothing to subtract
        beq b0_loc_67C3
        ; b0:67BA SUBA <$20,X ; damage of the hit
        sec
        ldy #32
        sbc (rX),y
        ; b0:67BD BCC b0_loc_67C0 ; not below 0
        bcs b0_loc_67C0
        ; b0:67BF CLRA
        cla
b0_loc_67C0:
        ; b0:67C0 STA <$1F,X
        ldy #31
        sta (rX),y
b0_loc_67C3:
        ; b0:67C3 RTS
        rts
b0_loc_67C4:
        ; b0:67C4 LDA <$24,X
        ldy #36
        lda (rX),y
        ; b0:67C7 BEQ b0_loc_67D1 ; +$24 = updates until the hits in +$25 are forgotten
        beq b0_loc_67D1
        ; b0:67C9 DEC <$24,X
        ldy #36
        lda (rX),y
        dec a
        sta (rX),y
        ; b0:67CC BNE b0_loc_67D1
        bne b0_loc_67D1
        ; b0:67CE CLR <$25,X ; time over: no hits in a row
        ldy #37
        cla
        sta (rX),y
b0_loc_67D1:
        ; b0:67D1 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b0:67D4 ANDA #$7F
        and #$7F
        ; b0:67D6 CMPA #$02 ; state 2 = reeling, 3 = dazed, $0A = held
        cmp #$02
        ; b0:67D8 BEQ b0_loc_67EB ; reeling: he can be hit by the same attack only once
        beq b0_loc_67EB
        ; b0:67DA CMPA #$03
        cmp #$03
        ; b0:67DC BEQ b0_loc_67EB ; dazed: the same
        beq b0_loc_67EB
        ; b0:67DE CMPA #$0A
        cmp #$0A
        ; b0:67E0 BEQ b0_loc_67EB ; held: the same
        beq b0_loc_67EB
b0_loc_67E2:
        ; b0:67E2 LDD #$FFFF ; any other state: forget the last attacker, so that the same attack can hit again
        ldx #$FF
        stx z:rB
        lda #$FF
        ; b0:67E5 STD <$29,X
        ldy #41
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b0:67E8 STA <$2B,X
        ldy #43
        sta (rX),y
b0_loc_67EB:
        ; b0:67EB RTS
        rts
