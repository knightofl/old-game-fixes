; CODE1: translated from the arcade code b5:735C - b5:77F8

; An attack begins (state 7 or 8 without b7, $A8E5): load its delay into +$3F and mark it as loaded (+$3E b7). Enemy types 3 and $0A turn
; their back to the target for the backward attacks 4 and $13. In: X enemy, +$1E attack number. All registers kept but CC.
attack_prepare:
        ; b5:735C PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; b5:735E LDY #attack_delay_types
        ldx #<(attack_delay_types)
        stx z:rY
        ldx #>(attack_delay_types)
        stx z:rY+1
        ; b5:7362 LDA <<1,X ; type
        ldy #1
        lda (rX),y
        ; b5:7364 CMPA #$22 ; types $22 and up use entries 9 and up
        cmp #$22
        ; b5:7366 BCS b5_loc_736A
        bcc b5_loc_736A
        ; b5:7368 SUBA #$17
        sec
        sbc #$17
b5_loc_736A:
        ; b5:736A SUBA #$02 ; first enemy type is 2
        sec
        sbc #$02
        ; b5:736C LSLA
        asl a
        ; b5:736D LDY A,Y ; table of the type
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:7370 LDA <mission ; mission
        lda z:mission
        ; b5:7372 LSLA
        asl a
        ; b5:7373 LDY A,Y ; table of the mission
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b5:7376 LDA <$1E,X ; attack number
        ldy #30
        lda (rX),y
        ; b5:7379 LDA A,Y
        tay
        lda (rY),y
        ; b5:737B STA <$3F,X ; +$3F = calls to wait, 1 = none
        ldy #63
        sta (rX),y
        ; b5:737E LDA <$3E,X
        ldy #62
        lda (rX),y
        ; b5:7381 ORA #$80 ; b7 = loaded; attack_wait clears it
        ora #$80
        ; b5:7383 STA <$3E,X
        ldy #62
        sta (rX),y
        ; b5:7386 LDA <<1,X ; type
        ldy #1
        lda (rX),y
        ; b5:7388 CMPA #$03 ; types 3 and $0A do attacks 4 and $13 with the back to the target
        cmp #$03
        ; b5:738A BEQ b5_loc_7390
        beq b5_loc_7390
        ; b5:738C CMPA #$0A ; type $0A
        cmp #$0A
        ; b5:738E BNE b5_loc_73A7
        bne b5_loc_73A7
b5_loc_7390:
        ; b5:7390 LDA <$1E,X
        ldy #30
        lda (rX),y
        ; b5:7393 CMPA #$04 ; attack 4: strike backwards
        cmp #$04
        ; b5:7395 BEQ b5_loc_739B
        beq b5_loc_739B
        ; b5:7397 CMPA #$13 ; attack $13: jump and turn
        cmp #$13
        ; b5:7399 BNE b5_loc_73A7
        bne b5_loc_73A7
b5_loc_739B:
        ; b5:739B LDA <<3,X
        ldy #3
        lda (rX),y
        ; b5:739D EORA #$80 ; turn round
        eor #$80
        ; b5:739F STA <<3,X
        ldy #3
        sta (rX),y
        ; b5:73A1 LDA <<2,X
        ldy #2
        lda (rX),y
        ; b5:73A3 EORA #$80 ; and the picture with it
        eor #$80
        ; b5:73A5 STA <<2,X
        ldy #2
        sta (rX),y
b5_loc_73A7:
        ; b5:73A7 PULS A,B,X,Y,PC
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        rol a
        eor #1
        ror a
        rts

; Count the delay of an attack (+$3F). Out: C = 1 attack now; C = 0 wait, or give up because the target has gone out of reach.
; Called through $B806 from $A8E8 on every call of state 7 or 8 until the attack begins; with a running attack it is skipped.
attack_wait:
        ; b5:7537 DEC <$3F,X ; calls left
        ldy #63
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:753A BEQ b5_loc_7557
        beq b5_loc_7557
        ; b5:753C CLR <<$0E,X ; stand still
        ldy #14
        cla
        sta (rX),y
        ; b5:753E LDA target_dy
        lda a:target_dy
        ; b5:7541 CMPA #$06 ; 6 or more off in depth: out of reach
        cmp #$06
        ; b5:7543 BCC b5_loc_754C
        bcs b5_loc_754C
        ; b5:7545 LDA target_dx
        lda a:target_dx
        ; b5:7548 CMPA #$2C ; $2C or more away across: out of reach
        cmp #$2C
        ; b5:754A BCS b5_loc_7554
        bcc b5_loc_7554
b5_loc_754C:
        ; b5:754C LDA #$00 ; target lost: idle state, AI mode 0
        lda #$00
        ; b5:754E STA <$1B,X ; state 0 = free to act
        ldy #27
        sta (rX),y
        ; b5:7551 CLR <$38,X ; AI mode 0 = approach; +$3E keeps b7 and +$3F its rest, so the next attack goes on with this delay
        ldy #56
        tax
        lda #0
        sta (rX),y
        sax
b5_loc_7554:
        ; b5:7554 ANDCC #$FE ; C = 0: not yet
        clc
        ; b5:7556 RTS
        rts
b5_loc_7557:
        ; b5:7557 CLR <$3E,X ; delay is over: forget the mark
        ldy #62
        tax
        lda #0
        sta (rX),y
        sax
        ; b5:755A ORCC #$01 ; C = 1: start the attack
        sec
        ; b5:755C RTS
        rts

; Attack 0 of the last boss (enemy type 2): poses $21-$24, 3 calls each, then state 0. Each call = 2 passes. In: X. Changes D, Y.
type2_attack_0:
        ; b5:75A7 LDY #type2_attack_0_steps
        ldx #<(type2_attack_0_steps)
        stx z:rY
        ldx #>(type2_attack_0_steps)
        stx z:rY+1
        ; b5:75AB LDA <$1B,X ; b7 clear: the attack begins. Attacks 0, 1 and 3 were only seen with the boss kept alive: he dies too soon in the recorded play
        ldy #27
        lda (rX),y
        ; b5:75AE BMI b5_loc_75BE
        bmi b5_loc_75BE
        ; b5:75B0 JSR far_state_begin ; clear timer and step, set b7 of the state
        jsr state_begin
        ; b5:75B3 LDA ,Y+ ; first pose, with the facing in b7
        lda (rY)
        inc z:rY
        bne L707_
        inc z:rY+1
L707_:
        ; b5:75B5 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:75B7 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:75B9 LDA ,Y ; its time
        lda (rY)
        ; b5:75BB STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_75BE:
        ; b5:75BE DEC <$19,X ; pose not over yet: leave
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:75C1 BNE b5_loc_75E1
        bne b5_loc_75E1
        ; b5:75C3 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:75C6 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:75C9 CMPA #$04 ; all poses shown
        cmp #$04
        rol a
        eor #1
        ror a
        ; b5:75CB BCC b5_loc_75DC
        bcc b5_loc_75DC
        ; b5:75CD LSLA  ; 2 bytes per step
        asl a
        ; b5:75CE LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:75D0 ORB <<3,X ; facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:75D2 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:75D4 INCA
        inc a
        ; b5:75D5 LDB A,Y ; time of the pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:75D7 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:75DA BRA b5_loc_75E1
        bra b5_loc_75E1
b5_loc_75DC:
        ; b5:75DC LDA #$00 ; finished: state 0
        lda #$00
        ; b5:75DE STA <$1B,X
        ldy #27
        sta (rX),y
b5_loc_75E1:
        ; b5:75E1 RTS
        rts

; Attack 1 of the last boss: the poses of attack 0 in reverse order, otherwise the same code
type2_attack_1:
        ; b5:75EA LDY #type2_attack_1_steps
        ldx #<(type2_attack_1_steps)
        stx z:rY
        ldx #>(type2_attack_1_steps)
        stx z:rY+1
        ; b5:75EE LDA <$1B,X ; b7 clear: the attack begins; seen only with the boss kept alive
        ldy #27
        lda (rX),y
        ; b5:75F1 BMI b5_loc_7601
        bmi b5_loc_7601
        ; b5:75F3 JSR far_state_begin ; clear timer and step, set b7 of the state
        jsr state_begin
        ; b5:75F6 LDA ,Y+ ; first pose, with the facing in b7
        lda (rY)
        inc z:rY
        bne L708_
        inc z:rY+1
L708_:
        ; b5:75F8 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:75FA STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:75FC LDA ,Y ; its time
        lda (rY)
        ; b5:75FE STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_7601:
        ; b5:7601 DEC <$19,X ; pose not over yet: leave
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:7604 BNE b5_loc_7624
        bne b5_loc_7624
        ; b5:7606 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:7609 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:760C CMPA #$04 ; all poses shown
        cmp #$04
        rol a
        eor #1
        ror a
        ; b5:760E BCC b5_loc_761F
        bcc b5_loc_761F
        ; b5:7610 LSLA  ; 2 bytes per step
        asl a
        ; b5:7611 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:7613 ORB <<3,X ; facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:7615 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:7617 INCA
        inc a
        ; b5:7618 LDB A,Y ; time of the pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:761A STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:761D BRA b5_loc_7624
        bra b5_loc_7624
b5_loc_761F:
        ; b5:761F LDA #$00 ; finished: state 0
        lda #$00
        ; b5:7621 STA <$1B,X
        ldy #27
        sta (rX),y
b5_loc_7624:
        ; b5:7624 RTS
        rts

; Attack 2 of the last boss: turns round, then poses $27 and $28, 3 calls each
type2_attack_2:
        ; b5:762D LDY #type2_attack_2_steps
        ldx #<(type2_attack_2_steps)
        stx z:rY
        ldx #>(type2_attack_2_steps)
        stx z:rY+1
        ; b5:7631 LDA <$1B,X ; b7 clear: the attack begins
        ldy #27
        lda (rX),y
        ; b5:7634 BMI b5_loc_764A
        bmi b5_loc_764A
        ; b5:7636 JSR far_state_begin ; clear timer and step, set b7 of the state
        jsr state_begin
        ; b5:7639 LDA <<3,X ; turn round
        ldy #3
        lda (rX),y
        ; b5:763B EORA #$80
        eor #$80
        ; b5:763D STA <<3,X
        ldy #3
        sta (rX),y
        ; b5:763F LDA ,Y+ ; first pose, with the facing in b7
        lda (rY)
        inc z:rY
        bne L709_
        inc z:rY+1
L709_:
        ; b5:7641 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:7643 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:7645 LDA ,Y ; its time
        lda (rY)
        ; b5:7647 STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_764A:
        ; b5:764A DEC <$19,X ; pose not over yet: leave
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:764D BNE b5_loc_766D
        bne b5_loc_766D
        ; b5:764F INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:7652 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:7655 CMPA #$02 ; all poses shown
        cmp #$02
        rol a
        eor #1
        ror a
        ; b5:7657 BCC b5_loc_7668
        bcc b5_loc_7668
        ; b5:7659 LSLA  ; 2 bytes per step
        asl a
        ; b5:765A LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:765C ORB <<3,X ; facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:765E STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:7660 INCA
        inc a
        ; b5:7661 LDB A,Y ; time of the pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:7663 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:7666 BRA b5_loc_766D
        bra b5_loc_766D
b5_loc_7668:
        ; b5:7668 LDA #$00 ; finished: state 0
        lda #$00
        ; b5:766A STA <$1B,X
        ldy #27
        sta (rX),y
b5_loc_766D:
        ; b5:766D RTS
        rts

; Attack 3 of the last boss: poses $25 (2 calls) and $26 (15 calls)
type2_attack_3:
        ; b5:7672 LDY #type2_attack_3_steps
        ldx #<(type2_attack_3_steps)
        stx z:rY
        ldx #>(type2_attack_3_steps)
        stx z:rY+1
        ; b5:7676 LDA <$1B,X ; b7 clear: the attack begins; seen only with the boss kept alive
        ldy #27
        lda (rX),y
        ; b5:7679 BMI b5_loc_7689
        bmi b5_loc_7689
        ; b5:767B JSR far_state_begin ; clear timer and step, set b7 of the state
        jsr state_begin
        ; b5:767E LDA ,Y+ ; first pose, with the facing in b7
        lda (rY)
        inc z:rY
        bne L710_
        inc z:rY+1
L710_:
        ; b5:7680 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:7682 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:7684 LDA ,Y ; its time
        lda (rY)
        ; b5:7686 STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_7689:
        ; b5:7689 DEC <$19,X ; pose not over yet: leave
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:768C BNE b5_loc_76A5
        bne b5_loc_76A5
        ; b5:768E INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:7691 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:7694 CMPA #$02 ; all poses shown
        cmp #$02
        ; b5:7696 BCC b5_loc_76A6
        bcs b5_loc_76A6
        ; b5:7698 LSLA  ; 2 bytes per step
        asl a
        ; b5:7699 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:769B ORB <<3,X ; facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:769D STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:769F INCA
        inc a
        ; b5:76A0 LDB A,Y ; time of the pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:76A2 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
b5_loc_76A5:
        ; b5:76A5 RTS
        rts
b5_loc_76A6:
        ; b5:76A6 LDA #$00 ; finished: state 0
        lda #$00
        ; b5:76A8 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:76AB RTS
        rol a
        eor #1
        ror a
        rts

; Attack 4 of enemy types 8 and $22, every third punch that hits ($AA59): poses $2C-$2E. Ends at once with item code 2 (kind 7) in the hand.
; In: X. Changes D, Y; U kept.
enemy_attack_2c:
        ; b5:76B0 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:76B2 LDU #enemy_attack_2c_times
        ldx #<(enemy_attack_2c_times)
        stx z:rU
        ldx #>(enemy_attack_2c_times)
        stx z:rU+1
        ; b5:76B5 LDY #enemy_attack_2c_poses
        ldx #<(enemy_attack_2c_poses)
        stx z:rY
        ldx #>(enemy_attack_2c_poses)
        stx z:rY+1
        ; b5:76B9 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b5:76BC BMI b5_loc_76D3 ; b7 clear: the attack begins
        bmi b5_loc_76D3
        ; b5:76BE JSR far_state_begin ; clear timer and step, set b7 of the state
        jsr state_begin
        ; b5:76C1 LDA <$21,X
        ldy #33
        lda (rX),y
        ; b5:76C4 CMPA #$02 ; carries kind 7: no attack
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:76C6 BEQ b5_loc_76EF
        beq b5_loc_76EF
        ; b5:76C8 LDA ,Y ; first pose, with the facing in b7
        lda (rY)
        ; b5:76CA ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:76CC STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:76CE LDA ,U ; its time
        lda (rU)
        ; b5:76D0 STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_76D3:
        ; b5:76D3 DEC <$19,X ; pose not over yet: leave
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:76D6 BNE b5_loc_76F4
        bne b5_loc_76F4
        ; b5:76D8 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:76DB LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:76DE CMPA #$03 ; all poses shown
        cmp #$03
        rol a
        eor #1
        ror a
        ; b5:76E0 BCC b5_loc_76EF
        bcc b5_loc_76EF
        ; b5:76E2 LDB A,Y ; next pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:76E4 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:76E6 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:76E8 LDB A,U ; and its time
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b5:76EA STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:76ED BRA b5_loc_76F4
        bra b5_loc_76F4
b5_loc_76EF:
        ; b5:76EF LDA #$00 ; finished: state 0
        lda #$00
        ; b5:76F1 STA <$1B,X
        ldy #27
        sta (rX),y
b5_loc_76F4:
        ; b5:76F4 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Attack 2 of enemy types 4-7: poses $43-$46, faster in later missions. In: X. Changes D, Y; U kept.
enemy_attack_43:
        ; b5:76FC PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:76FE LDU #enemy_attack_43_times
        ldx #<(enemy_attack_43_times)
        stx z:rU
        ldx #>(enemy_attack_43_times)
        stx z:rU+1
        ; b5:7701 LDA <mission ; row of the mission, 4 bytes
        lda z:mission
        ; b5:7703 LSLA
        asl a
        ; b5:7704 LSLA
        asl a
        ; b5:7705 LEAU A,U
        php
        clx
        tay
        bpl L711_
        dex
L711_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        plp
        ; b5:7707 LDY #enemy_attack_43_poses
        ldx #<(enemy_attack_43_poses)
        stx z:rY
        ldx #>(enemy_attack_43_poses)
        stx z:rY+1
        ; b5:770B LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b5:770E BMI b5_loc_771E ; b7 clear: the attack begins
        bmi b5_loc_771E
        ; b5:7710 JSR far_state_begin ; clear timer and step, set b7 of the state
        jsr state_begin
        ; b5:7713 LDA ,Y+ ; first pose, with the facing in b7
        lda (rY)
        inc z:rY
        bne L712_
        inc z:rY+1
L712_:
        ; b5:7715 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:7717 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:7719 LDA ,U ; its time
        lda (rU)
        ; b5:771B STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_771E:
        ; b5:771E DEC <$19,X ; pose not over yet: leave
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:7721 BNE b5_loc_773F
        bne b5_loc_773F
        ; b5:7723 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:7726 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:7729 CMPA #$04 ; all poses shown
        cmp #$04
        rol a
        eor #1
        ror a
        ; b5:772B BCC b5_loc_773A
        bcc b5_loc_773A
        ; b5:772D LDB A,Y ; next pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:772F ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:7731 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:7733 LDB A,U ; and its time
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b5:7735 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:7738 BRA b5_loc_773F
        bra b5_loc_773F
b5_loc_773A:
        ; b5:773A LDA #$00 ; finished: state 0
        lda #$00
        ; b5:773C STA <$1B,X
        ldy #27
        sta (rX),y
b5_loc_773F:
        ; b5:773F PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Attack 4 of the last boss: turn to the target and fire the machine gun. One bullet per 8 passes; goes on while the target is within $0C in depth
; and the boss is in the picture; ends when the target lies on the floor. +$31 = 1 while a burst runs. In: X. Changes D, Y.
type2_attack_shoot:
        ; b5:7755 LDY target_obj ; Y = target
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b5:7759 LDA <$1B,Y ; its state
        ldy #27
        lda (rY),y
        ; b5:775C ANDA #$3F
        and #$3F
        ; b5:775E CMPA #$05 ; target is on the ground: stop
        cmp #$05
        ; b5:7760 LBEQ b5_loc_77F0
        bne *+5
        jmp b5_loc_77F0
        ; b5:7764 LDA target_side ; turn to the target
        lda a:target_side
        ; b5:7767 RORA  ; b0 of target_side = target on the left -> b7
        ror a
        ; b5:7768 RORA
        ror a
        ; b5:7769 ANDA #$80
        and #$80
        ; b5:776B STA <<3,X ; faces the target on every call, also in the middle of a shot
        ldy #3
        sta (rX),y
        ; b5:776D LDY #type2_attack_shoot_poses
        ldx #<(type2_attack_shoot_poses)
        stx z:rY
        ldx #>(type2_attack_shoot_poses)
        stx z:rY+1
        ; b5:7771 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b5:7774 BMI b5_loc_77B7 ; b7 clear: a new shot
        bpl *+5
        jmp b5_loc_77B7
        ; b5:7776 JSR far_state_begin ; clear timer and step, set b7 of the state
        jsr state_begin
        ; b5:7779 LDA ,Y+ ; pose $1F with the facing in b7
        lda (rY)
        inc z:rY
        bne L713_
        inc z:rY+1
L713_:
        ; b5:777B ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:777D STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:777F LDA #$02 ; 2 calls
        lda #$02
        ; b5:7781 STA <$19,X
        ldy #25
        sta (rX),y
        ; b5:7784 CLR <<$0E,X ; stand still
        ldy #14
        cla
        sta (rX),y
        ; b5:7786 LDD #$0020 ; muzzle is $20 in front and $29 up
        ldx #$20
        stx z:rB
        lda #$00
        ; b5:7789 TST <<3,X
        ldy #3
        tax
        lda (rX),y
        sax
        ; b5:778B BEQ b5_loc_7790
        beq b5_loc_7790
        ; b5:778D LDD #$FFE0 ; looks to the left: $20 to the left
        ldx #$E0
        stx z:rB
        lda #$FF
b5_loc_7790:
        ; b5:7790 ADDD <<4,X
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b5:7792 STD <tmp0 ; tmp0 = X of the bullet
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b5:7794 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:7796 STD <tmp2 ; tmp2 = depth, the same as the boss
        sta z:tmp2
        ldx z:rB
        stx z:tmp2+1
        ; b5:7798 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:779A ADDD #$0029 ; $29 up
        tax
        clc
        lda z:rB
        adc #$29
        sta z:rB
        txa
        adc #$00
        ; b5:779D STD <tmp4 ; tmp4 = height
        sta z:tmp4
        ldx z:rB
        stx z:tmp4+1
        ; b5:779F LDA #$40 ; tmp6 = direction: $40 right, $C0 left
        lda #$40
        ; b5:77A1 ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:77A3 STA <tmp6
        sta z:tmp6
        ; b5:77A5 JSR far_bullet_spawn ; create the bullet, item kind $0F (bank 3 $6FBF)
        jsr far_bullet_spawn
        ; b5:77A8 LDA <$31,X ; 0 = first shot of the burst
        ldy #49
        lda (rX),y
        ; b5:77AB BNE b5_loc_77B7
        bne b5_loc_77B7
        ; b5:77AD LDA #$96 ; the sound lasts for the whole burst
        lda #$96
        ; b5:77AF JSR sound_play_b5
        jsr far_s_sound_play_b5
        ; b5:77B2 LDA #$01 ; burst runs
        lda #$01
        ; b5:77B4 STA <$31,X
        ldy #49
        sta (rX),y
b5_loc_77B7:
        ; b5:77B7 DEC <$19,X ; pose not over yet: leave
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:77BA BNE b5_loc_77F8
        beq *+5
        jmp b5_loc_77F8
        ; b5:77BC INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:77BF LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:77C2 CMPA #$02 ; both poses shown
        cmp #$02
        rol a
        eor #1
        ror a
        ; b5:77C4 BCC b5_loc_77D3
        bcc b5_loc_77D3
        ; b5:77C6 LDB A,Y ; pose $20
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:77C8 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:77CA STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:77CC LDB #$02 ; 2 calls
        ldx #$02
        stx z:rB
        ; b5:77CE STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:77D1 BRA b5_loc_77F8
        bra b5_loc_77F8
b5_loc_77D3:
        ; b5:77D3 LDA target_dy ; the shot is over: is the target still in line
        lda a:target_dy
        ; b5:77D6 CMPA #$0C ; $0C or more off in depth: stop
        cmp #$0C
        ; b5:77D8 BCC b5_loc_77F0
        bcs b5_loc_77F0
        ; b5:77DA LDD <cam_x ; boss between cam_x + $10 ...
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:77DC ADDD #$0010
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$00
        ; b5:77DF CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L714_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L714_:
        ; b5:77E2 BCC b5_loc_77F0 ; no: stop
        bcs b5_loc_77F0
        ; b5:77E4 ADDD #$00E0 ; ... and cam_x + $F0
        tax
        clc
        lda z:rB
        adc #$E0
        sta z:rB
        txa
        adc #$00
        ; b5:77E7 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L715_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L715_:
        rol a
        eor #1
        ror a
        ; b5:77EA BCS b5_loc_77F0 ; no: stop
        bcs b5_loc_77F0
        ; b5:77EC LDA #$07 ; state 7 without b7, +$1E is still 4: next shot
        lda #$07
        ; b5:77EE BRA b5_loc_77F5
        bra b5_loc_77F5
b5_loc_77F0:
        ; b5:77F0 CLR <$31,X ; end of the burst
        ldy #49
        cla
        sta (rX),y
        clc
        ; b5:77F3 LDA #$00 ; state 0 = free to act
        lda #$00
b5_loc_77F5:
        ; b5:77F5 STA <$1B,X ; 7 or 0
        ldy #27
        sta (rX),y
b5_loc_77F8:
        ; b5:77F8 RTS
        rts
