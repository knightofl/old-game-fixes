; CODE2: translated from the arcade code b1:4313 - b1:4AF6

; State 0 of an enemy = thinking: choose an AI mode (+$38) and run it once. In: X enemy, target_* set for this enemy. Every second frame.
; +$38: b3-0 mode, b7 mode initialised, b6 attack roll failed, wait (b5:51B4), b5 retreat in progress / mode 6 to the left, b4 mode 3 started.
; +$39: rank by distance to the target, 0 = nearest; b7 = already used for a decision.
enemy_state0_ai:
        ; b1:4313 LDA <$4B,X ; +$4B not 0: still waiting for a scripted entry
        ldy #75
        lda (rX),y
        ; b1:4316 BEQ b1_loc_4319 ; 0 = free to act
        beq b1_loc_4319
b1_loc_4318:
        ; b1:4318 RTS
        rts
b1_loc_4319:
        ; b1:4319 JSR far_enemy_attack_execute ; may start an attack; carry set = state changed
        jsr far_enemy_attack_execute
        ; b1:431C BCS b1_loc_4318 ; attack started: no walking in this call
        bcs b1_loc_4318
        ; b1:431E LDA ,X
        lda (rX)
        ; b1:4320 BITA #$40 ; b6 = fully in play
        tax
        and #$40
        sax
        ; b1:4322 BEQ b1_loc_4318
        beq b1_loc_4318
        ; b1:4324 LDA <$1B,X ; b7 set: goes on with the mode it has; clear: new decision (every 32 frames, $BAC2)
        ldy #27
        lda (rX),y
        ; b1:4327 BMI b1_loc_4397
        bpl *+5
        jmp b1_loc_4397
        ; b1:4329 JSR far_state_begin
        jsr far_s_state_begin
        ; b1:432C LDA #$07 ; pose 7 = standing
        lda #$07
        ; b1:432E ORA <<3,X
        ldy #3
        ora (rX),y
        ; b1:4330 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:4332 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b1:4335 ANDA #$BF ; not in the air
        and #$BF
        ; b1:4337 STA <$15,X
        ldy #21
        sta (rX),y
        ; b1:433A LDA ,X
        lda (rX)
        ; b1:433C ANDA #$F0
        and #$F0
        ; b1:433E ORA #$01 ; movement mode 1: direction +$0D and speed +$0E
        ora #$01
        ; b1:4340 STA ,X
        sta (rX)
        ; b1:4342 LDA <difficulty
        lda z:difficulty
        ; b1:4344 LSLA
        asl a
        ; b1:4345 ADDA #$0E ; speed $0E + 2 * difficulty
        clc
        adc #$0E
        ; b1:4347 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4349 JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:434C JSR far_walk_animate ; first picture of the walk
        jsr far_walk_animate
        ; b1:434F LDA <$13,X ; new decision: an attack may be planned again
        ldy #19
        lda (rX),y
        ; b1:4352 ANDA #$DF ; b5 of +$13 cleared
        and #$DF
        ; b1:4354 STA <$13,X
        ldy #19
        sta (rX),y
        ; b1:4357 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:435A ANDA #$0F
        and #$0F
        ; b1:435C CMPA #$0E ; mode $0E (detour) goes on up to its fourth time in a row
        cmp #$0E
        ; b1:435E BEQ b1_loc_4366
        beq b1_loc_4366
        ; b1:4360 CMPA #$06 ; mode 6 (circling) is finished first
        cmp #$06
        ; b1:4362 BEQ b1_loc_4397
        beq b1_loc_4397
        ; b1:4364 BNE b1_loc_436D ; any other mode: choose by rank
        bne b1_loc_436D
b1_loc_4366:
        ; b1:4366 LDA <$52,X ; +$52 = detours in a row
        ldy #82
        lda (rX),y
        ; b1:4369 CMPA #$04
        cmp #$04
        ; b1:436B BCS b1_loc_4397
        bcc b1_loc_4397
b1_loc_436D:
        ; b1:436D JSR ai_rank1_flank ; rank 1 goes round to the other side of the target
        jsr ai_rank1_flank
        ; b1:4370 BCS b1_loc_4397 ; mode 6 is set already
        bcs b1_loc_4397
        ; b1:4372 LDA <$39,X
        ldy #57
        lda (rX),y
        ; b1:4375 ANDA #$7F
        and #$7F
        ; b1:4377 CMPA #$06 ; ranks 5 and up use the last entry
        cmp #$06
        ; b1:4379 BCS b1_loc_437D
        bcc b1_loc_437D
        ; b1:437B LDA #$05 ; rank 5 needs six enemies after the same player; no script creates so many: not seen in play
        lda #$05
b1_loc_437D:
        ; b1:437D LDY #ai_mode_by_rank ; mode by rank: 0 comes closer, 1 circles, 2-4 keep a distance, 5 withdraws
        ldx #<(ai_mode_by_rank)
        stx z:rY
        ldx #>(ai_mode_by_rank)
        stx z:rY+1
        ; b1:4381 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; b1:4383 STB <$38,X
        lda z:rB
        ldy #56
        sta (rX),y
        ; b1:4386 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b1:4389 BPL b1_loc_4397 ; b7 of +$17 = the boss: always the attacker, whatever its rank
        bpl b1_loc_4397
        ; b1:438B BITA boss_wait_flag ; boss_wait_flag is always 0, so the branch is never taken and the boss gets mode 9, which becomes mode 0
        tax
        and a:boss_wait_flag
        sax
        ; b1:438E BMI b1_loc_4397
        bmi b1_loc_4397
        ; b1:4390 LDA #$09
        lda #$09
        ; b1:4392 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:4395 BRA b1_loc_43A3
        bra b1_loc_43A3
b1_loc_4397:
        ; b1:4397 LDA stage_flags
        lda a:stage_flags
        ; b1:439A ANDA #$C0 ; b7 or b6: the boss is gone, the rest of the gang flees
        and #$C0
        ; b1:439C BEQ b1_loc_43A3
        beq b1_loc_43A3
        ; b1:439E LDA #$0C ; mode $0C: leave the place
        lda #$0C
        ; b1:43A0 STA <$38,X
        ldy #56
        sta (rX),y
b1_loc_43A3:
        ; b1:43A3 LDA <$38,X ; run the mode
        ldy #56
        lda (rX),y
        ; b1:43A6 ANDA #$0F
        and #$0F
        ; b1:43A8 LSLA
        asl a
        ; b1:43A9 LDY #ai_mode_tbl
        ldx #<(ai_mode_tbl)
        stx z:rY
        ldx #>(ai_mode_tbl)
        stx z:rY+1
        ; b1:43AD JSR [A,Y]
        tax
        jsr JT_b1_43AD
        ; b1:43AF RTS
        rts

; The second nearest enemy goes round to the other side when the nearest one stands on the same side and the target looks at them.
; In: X enemy. Out: carry set = +$38 changed to mode 6.
ai_rank1_flank:
        ; b1:43D6 LDA <$39,X
        ldy #57
        lda (rX),y
        ; b1:43D9 ANDA #$7F
        and #$7F
        ; b1:43DB CMPA #$01 ; only rank 1
        cmp #$01
        ; b1:43DD BNE b1_loc_43F1
        bne b1_loc_43F1
        ; b1:43DF JSR rank0_same_side
        jsr rank0_same_side
        ; b1:43E2 BNE b1_loc_43F1 ; already on the other side of the target
        bne b1_loc_43F1
        ; b1:43E4 JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:43E7 BNE b1_loc_43F1 ; the target shows them the back: attack from here
        bne b1_loc_43F1
        ; b1:43E9 LDA #$06
        lda #$06
        ; b1:43EB STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:43EE ORCC #$01
        sec
        ; b1:43F0 RTS
        rts
b1_loc_43F1:
        ; b1:43F1 ANDCC #$FE ; no change
        clc
        ; b1:43F3 RTS
        rts

; The last step met a wall: change to mode $0E and walk away from the wall. If the target climbs, walk towards it instead.
; In: X enemy, col_blocked of obj_move_collide.
ai_wall_detour:
        ; b1:44B8 LDA col_blocked
        lda a:col_blocked
        ; b1:44BB ANDA #$0F ; b3-0 = side that is blocked
        and #$0F
        ; b1:44BD BEQ b1_loc_44FD ; no side blocked
        beq b1_loc_44FD
        ; b1:44BF LDB #$0E ; whatever the mode was, except that mode $0E starts its count again
        ldx #$0E
        stx z:rB
        ; b1:44C1 STB <$38,X
        tax
        lda z:rB
        ldy #56
        sta (rX),y
        sax
        ; b1:44C4 CLRB  ; B = number of the lowest bit set: 0 +x, 1 +y, 2 -x, 3 -y
        stz z:rB
        ; b1:44C5 LSRA  ; count to the lowest bit set
        lsr a
        ; b1:44C6 BCS b1_loc_44D1
        bcs b1_loc_44D1
        ; b1:44C8 INCB
        inc z:rB
        ; b1:44C9 LSRA  ; +y
        lsr a
        ; b1:44CA BCS b1_loc_44D1
        bcs b1_loc_44D1
        ; b1:44CC INCB  ; count goes on
        inc z:rB
        ; b1:44CD LSRA  ; -x
        lsr a
        ; b1:44CE BCS b1_loc_44D1
        bcs b1_loc_44D1
        ; b1:44D0 INCB
        inc z:rB
b1_loc_44D1:
        ; b1:44D1 LDY #wall_detour_directions
        ldx #<(wall_detour_directions)
        stx z:rY
        ldx #>(wall_detour_directions)
        stx z:rY+1
        ; b1:44D5 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; b1:44D7 STA <<$0D,X ; away from the wall
        ldy #13
        sta (rX),y
        ; b1:44D9 STB <$54,X ; replaced by mode $0E when it starts
        lda z:rB
        ldy #84
        sta (rX),y
        ; b1:44DC LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:44E0 LDA <$31,Y
        ldy #49
        lda (rY),y
        ; b1:44E3 ANDA #$18 ; target is climbing: go towards it in x instead
        and #$18
        ; b1:44E5 BEQ b1_loc_44FD
        beq b1_loc_44FD
        ; b1:44E7 LDA target_side ; $3E = right and a little up, $C2 = left and a little up
        lda a:target_side
        ; b1:44EA LDB #$3E
        ldx #$3E
        stx z:rB
        ; b1:44EC ANDA #$01 ; b0 = target on the left
        and #$01
        ; b1:44EE BEQ b1_loc_44F2
        beq b1_loc_44F2
        ; b1:44F0 LDB #$C2
        ldx #$C2
        stx z:rB
b1_loc_44F2:
        ; b1:44F2 STB <<$0D,X
        tax
        lda z:rB
        ldy #13
        sta (rX),y
        sax
        ; b1:44F4 ROLA  ; 0 or 1 after shifting out the zero in A and the carry; replaced like B before
        rol a
        ; b1:44F5 ROLA
        rol a
        ; b1:44F6 ANDA #$01
        and #$01
        ; b1:44F8 EORA #$01
        eor #$01
        ; b1:44FA STA <$54,X
        ldy #84
        sta (rX),y
        tax
b1_loc_44FD:
        ; b1:44FD RTS
        rts

; AI mode 1: the target holds somebody. Walk round it, outside its row, to the side it does not look at and stand there.
; Set by ai_hold_followup (b1:59CD) for a circling enemy when rank 2 is on the same side. Not seen in play: needs three enemies and a player who holds one.
ai_mode1_get_behind:
        ; b1:4502 LDY target_obj ; not seen in play
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:4506 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:4509 ANDA #$7F
        and #$7F
        ; b1:450B CMPA #$06 ; states 6, 8, 9 (holding) and $0C (held), otherwise back to mode 0
        cmp #$06
        ; b1:450D BEQ b1_loc_451F ; 6 = holds from the front
        beq b1_loc_451F
        ; b1:450F CMPA #$08 ; 8 = attacks out of the hold
        cmp #$08
        ; b1:4511 BEQ b1_loc_451F
        beq b1_loc_451F
        ; b1:4513 CMPA #$09 ; 9 = holds from behind
        cmp #$09
        ; b1:4515 BEQ b1_loc_451F
        beq b1_loc_451F
        ; b1:4517 CMPA #$0C ; $0C = held from the front
        cmp #$0C
        ; b1:4519 BEQ b1_loc_451F
        beq b1_loc_451F
        ; b1:451B CLR <$38,X ; hold is over: approach
        ldy #56
        tax
        lda #0
        sta (rX),y
        clc
        sax
        ; b1:451E RTS
        rts
b1_loc_451F:
        ; b1:451F LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:4522 BMI b1_loc_452F ; initialised: direction up or down is chosen
        bmi b1_loc_452F
        ; b1:4524 JSR heading_to_middle ; first leave its row, up or down
        jsr heading_to_middle
        ; b1:4527 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:452A ORA #$80
        ora #$80
        ; b1:452C STA <$38,X
        ldy #56
        sta (rX),y
b1_loc_452F:
        ; b1:452F JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:4532 BEQ b1_loc_453B ; target looks this way
        beq b1_loc_453B
        ; b1:4534 LDA target_dx ; enemy is behind the target
        lda a:target_dx
        ; b1:4537 CMPA #$08
        cmp #$08
        ; b1:4539 BCC b1_loc_4556 ; on the right side and at least 8 away: line up
        bcs b1_loc_4556
b1_loc_453B:
        ; b1:453B LDA target_dy ; in front of the target or too close
        lda a:target_dy
        ; b1:453E CMPA #$10
        cmp #$10
        ; b1:4540 BCS b1_loc_4550 ; not yet $10 off the row: keep the direction
        bcc b1_loc_4550
        ; b1:4542 JSR heading_to_target_x ; far enough out of the row: walk in x
        rol a
        eor #1
        ror a
        jsr heading_to_target_x
        ; b1:4545 JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:4548 BEQ b1_loc_4550 ; pass the target
        beq b1_loc_4550
        ; b1:454A LDA <<$0D,X ; the target has turned round
        ldy #13
        lda (rX),y
        ; b1:454C EORA #$80 ; looked away from but too close: move off
        eor #$80
        ; b1:454E STA <<$0D,X
        ldy #13
        sta (rX),y
b1_loc_4550:
        ; b1:4550 JSR ai_walk
        jsr ai_walk
        ; b1:4553 JMP b1_loc_4589 ; speed for the difficulty, one step
        bra b1_loc_4589
b1_loc_4556:
        ; b1:4556 LDA target_dy ; depth distance left
        lda a:target_dy
        ; b1:4559 CMPA #$02
        cmp #$02
        ; b1:455B BCC b1_loc_456C ; in line: done
        bcs b1_loc_456C
        ; b1:455D LDA <$38,X ; arrived
        ldy #56
        lda (rX),y
        ; b1:4560 ANDA #$0F
        and #$0F
        ; b1:4562 CMPA #$06 ; mode 6 is not cleared (the mode is 1 here, so always cleared)
        cmp #$06
        ; b1:4564 BEQ b1_loc_4569
        beq b1_loc_4569
        ; b1:4566 CLR <$38,X
        ldy #56
        tax
        cla
        sta (rX),y
        sax
b1_loc_4569:
        ; b1:4569 CLR <<$0E,X ; stand still
        ldy #14
        tax
        lda #0
        sta (rX),y
        clc
        sax
        ; b1:456B RTS
        rts
b1_loc_456C:
        ; b1:456C LDB #$40 ; direction $40 - dy: away in x and towards its row, flatter the closer the row is
        ldx #$40
        stx z:rB
        ; b1:456E SUBB target_dy
        lda z:rB
        sec
        sbc a:target_dy
        sta z:rB
        ; b1:4571 LDA target_side ; b1 = target at lower y
        lda a:target_side
        ; b1:4574 BITA #$02
        bit #$02
        ; b1:4576 BEQ b1_loc_457F
        beq b1_loc_457F
        ; b1:4578 NEGB  ; mirror up/down: $40 - dy becomes $40 + dy
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
        ; b1:4579 ANDB #$7F
        tax
        lda z:rB
        and #$7F
        sta z:rB
        sax
        ; b1:457B BNE b1_loc_457F
        bne b1_loc_457F
        ; b1:457D LDB #$80 ; 0 (= up) becomes $80 (= down); can only follow from dy = $40
        ldx #$80
        stx z:rB
b1_loc_457F:
        ; b1:457F BITA #$01 ; b0 clear = target on the right: mirror left/right
        bit #$01
        ; b1:4581 BNE b1_loc_4584
        bne b1_loc_4584
        ; b1:4583 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
b1_loc_4584:
        ; b1:4584 STB <<$0D,X ; direction for the step
        lda z:rB
        ldy #13
        sta (rX),y
        ; b1:4586 JSR ai_walk
        jsr ai_walk
b1_loc_4589:
        ; b1:4589 LDA <$16,X ; b5 of +$16 set: mode 2. No code that sets this bit was found
        ldy #22
        lda (rX),y
        ; b1:458C ANDA #$20
        and #$20
        ; b1:458E BEQ b1_loc_4595
        beq b1_loc_4595
        ; b1:4590 LDA #$02
        lda #$02
        ; b1:4592 STA <$38,X
        ldy #56
        sta (rX),y
        tax
b1_loc_4595:
        ; b1:4595 RTS
        rts

; AI mode 2: like mode 1 for a target who is held from behind ($0A): walk round to the side it looks at, to hit it from the front.
; Set by b1:59B3. Out of it: mode 4 while the target is a holder, else mode 0.
ai_mode2_get_in_front:
        ; b1:4596 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:4599 BMI b1_loc_45A6 ; initialised
        bmi b1_loc_45A6
        ; b1:459B JSR heading_to_middle ; first leave the row, towards the middle of the picture
        jsr heading_to_middle
        ; b1:459E LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:45A1 ORA #$80
        ora #$80
        ; b1:45A3 STA <$38,X
        ldy #56
        sta (rX),y
b1_loc_45A6:
        ; b1:45A6 JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:45A9 BNE b1_loc_45B2 ; target looks away: go round
        bne b1_loc_45B2
        ; b1:45AB LDA target_dx ; enemy is in front of the target
        lda a:target_dx
        ; b1:45AE CMPA #$08
        cmp #$08
        ; b1:45B0 BCC b1_loc_45D3 ; far enough: line up
        bcs b1_loc_45D3
b1_loc_45B2:
        ; b1:45B2 LDA target_dy ; behind the target or too close
        lda a:target_dy
        ; b1:45B5 CMPA #$10
        cmp #$10
        ; b1:45B7 BCS b1_loc_45C7 ; less than 16 off the row: go on up or down
        bcc b1_loc_45C7
        ; b1:45B9 JSR heading_to_target_x
        rol a
        eor #1
        ror a
        jsr heading_to_target_x
        ; b1:45BC JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:45BF BNE b1_loc_45C7 ; still on the wrong side: pass the target
        bne b1_loc_45C7
        ; b1:45C1 LDA <<$0D,X ; right side but too close: move off
        ldy #13
        lda (rX),y
        ; b1:45C3 EORA #$80
        eor #$80
        ; b1:45C5 STA <<$0D,X
        ldy #13
        sta (rX),y
b1_loc_45C7:
        ; b1:45C7 JSR ai_walk
        jsr ai_walk
        ; b1:45CA LDA col_blocked
        lda a:col_blocked
        ; b1:45CD ANDA #$0F ; wall hit: mode 0
        and #$0F
        ; b1:45CF BEQ b1_loc_4620 ; free: go on next time
        bne *+5
        jmp b1_loc_4620
        ; b1:45D1 BRA b1_loc_461D ; stuck
        jmp b1_loc_461D
b1_loc_45D3:
        ; b1:45D3 LDA target_dy
        lda a:target_dy
        ; b1:45D6 CMPA #$02
        cmp #$02
        ; b1:45D8 BCC b1_loc_45F2 ; 2 or more off the row: walk there first
        bcs b1_loc_45F2
        ; b1:45DA LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:45DE LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b1:45E1 LDB #$04 ; mode 4 while the target holds somebody (6, 8), else mode 0
        ldx #$04
        stx z:rB
        ; b1:45E3 ANDA #$0F ; state without b7-4
        and #$0F
        ; b1:45E5 CMPA #$06
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:45E7 BEQ b1_loc_45EE
        beq b1_loc_45EE
        ; b1:45E9 CMPA #$08
        cmp #$08
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:45EB BEQ b1_loc_45EE
        beq b1_loc_45EE
        ; b1:45ED CLRB
        stz z:rB
        clc
b1_loc_45EE:
        ; b1:45EE STB <$38,X ; mode 4 = wait for the end of the hold
        tax
        lda z:rB
        ldy #56
        sta (rX),y
        sax
        ; b1:45F1 RTS
        rts
b1_loc_45F2:
        ; b1:45F2 LDB target_dx ; not in the row yet: approach diagonally
        ldx a:target_dx
        stx z:rB
        ; b1:45F5 CMPB #$40
        ldx z:rB
        cpx #$40
        ; b1:45F7 BCS b1_loc_45FB
        bcc b1_loc_45FB
        ; b1:45F9 LDB #$40 ; not seen in play: the mode ends its walk well inside $40
        ldx #$40
        stx z:rB
b1_loc_45FB:
        ; b1:45FB STB <tmp0
        ldx z:rB
        stx z:tmp0
        ; b1:45FD LDA #$40 ; angle from dx: $40 - min(dx,$40)
        lda #$40
        ; b1:45FF SUBA <tmp0 ; flat when far, steep when near
        sec
        sbc z:tmp0
        ; b1:4601 STA <tmp0
        sta z:tmp0
        ; b1:4603 LDA target_side
        lda a:target_side
        ; b1:4606 LDB <tmp0
        ldx z:tmp0
        stx z:rB
        ; b1:4608 BITA #$02 ; target at lower y: mirror up/down
        bit #$02
        ; b1:460A BEQ b1_loc_4611
        beq b1_loc_4611
        ; b1:460C EORB #$FF
        tax
        lda z:rB
        eor #$FF
        sta z:rB
        sax
        ; b1:460E INCB
        inc z:rB
        ; b1:460F ANDB #$7F
        tax
        lda z:rB
        and #$7F
        sta z:rB
        sax
b1_loc_4611:
        ; b1:4611 BITA #$01 ; target on the right: mirror left/right
        bit #$01
        ; b1:4613 BNE b1_loc_4618
        bne b1_loc_4618
        ; b1:4615 EORB #$FF
        lda z:rB
        eor #$FF
        sta z:rB
        ; b1:4617 INCB
        inc z:rB
b1_loc_4618:
        ; b1:4618 STB <<$0D,X
        lda z:rB
        ldy #13
        sta (rX),y
        ; b1:461A JSR ai_walk
        jsr ai_walk
b1_loc_461D:
        ; b1:461D CLR <$38,X ; one step only, then mode 0
        ldy #56
        tax
        lda #0
        sta (rX),y
        clc
        sax
b1_loc_4620:
        ; b1:4620 RTS
        rts

; AI mode 3: run to the item at +$41 and pick it up. Set by enemies_seek_items. Ends in state $0D or $16 (picking up), or in mode 0 when the item is gone.
ai_mode3_fetch_item:
        ; b1:4621 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:4624 BITA #$10 ; b4 of +$38: started
        bit #$10
        ; b1:4626 BNE b1_loc_463B
        bne b1_loc_463B
        ; b1:4628 ORA #$10 ; first call: choose the direction
        ora #$10
        ; b1:462A STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:462D LDD <$41,X ; tmp0 = pointer to the item
        ldy #66
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4630 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b1:4632 JSR far_object_direction8 ; one of 8 directions towards the item
        jsr far_object_direction8
        ; b1:4635 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:4637 ANDA #$80 ; $80-$FF = to the left: also the facing
        and #$80
        ; b1:4639 STA <<3,X
        ldy #3
        sta (rX),y
b1_loc_463B:
        ; b1:463B LDA <difficulty
        lda z:difficulty
        ; b1:463D LSLA
        asl a
        ; b1:463E ADDA #$18 ; speed $18 + 2 * difficulty
        clc
        adc #$18
        ; b1:4640 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4642 JSR ai_step
        jsr ai_step
        ; b1:4645 LDD <$41,X ; where is it now
        ldy #66
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4648 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b1:464A JSR far_object_delta_xy ; tmp0 side bits, tmp1 |dx|, tmp3 |dy|
        jsr far_object_delta_xy
        ; b1:464D TST <tmp1
        ldx z:tmp1
        ; b1:464F BNE b1_loc_4697 ; more than 255 pixels away in x or y: keep the direction
        beq *+5
        jmp b1_loc_4697
        ; b1:4651 TST <tmp3
        ldx z:tmp3
        ; b1:4653 BNE b1_loc_4697
        bne b1_loc_4697
        ; b1:4655 LDA <tmp2 ; low bytes = distance in pixels
        lda z:tmp2
        ; b1:4657 LDB <tmp4
        ldx z:tmp4
        stx z:rB
        ; b1:4659 CMPA #$14 ; reach: 20 in x, 4 in y
        cmp #$14
        ; b1:465B BCC b1_loc_467A
        bcs b1_loc_467A
        ; b1:465D CMPB #$04
        ldx z:rB
        cpx #$04
        ; b1:465F BCC b1_loc_4684
        bcs b1_loc_4684
        ; b1:4661 LDY <$41,X
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:4665 LDA <$17,Y ; item kind
        ldy #23
        lda (rY),y
        ; b1:4668 ANDA #$0F
        and #$0F
        ; b1:466A BEQ b1_loc_4674 ; item kinds 0 and 4: state $16, all others: state $0D
        beq b1_loc_4674
        ; b1:466C CMPA #$04
        cmp #$04
        ; b1:466E BEQ b1_loc_4674
        beq b1_loc_4674
        ; b1:4670 LDA #$0D ; state $0D = bends down and takes a small item
        lda #$0D
        ; b1:4672 BRA b1_loc_4676
        bra b1_loc_4676
b1_loc_4674:
        ; b1:4674 LDA #$16 ; state $16 = lifts a heavy item over the head
        lda #$16
b1_loc_4676:
        ; b1:4676 STA <$1B,X ; the state routine takes the item
        ldy #27
        sta (rX),y
        tax
        ; b1:4679 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts
b1_loc_467A:
        ; b1:467A CMPB #$04 ; close in y: straight in x
        ldx z:rB
        cpx #$04
        rol a
        eor #1
        ror a
        ; b1:467C BCC b1_loc_4697 ; neither row nor column reached: keep the direction
        bcc b1_loc_4697
        ; b1:467E LDA <tmp0 ; b0 = item on the left
        lda z:tmp0
        ; b1:4680 ANDA #$01
        and #$01
        ; b1:4682 BRA b1_loc_468B
        bra b1_loc_468B
b1_loc_4684:
        ; b1:4684 LDA <tmp0 ; close in x: straight in y
        lda z:tmp0
        ; b1:4686 LSRA
        lsr a
        ; b1:4687 ANDA #$01 ; b1 = item at lower y: entries 2 and 3
        and #$01
        ; b1:4689 ADDA #$02
        clc
        adc #$02
b1_loc_468B:
        ; b1:468B LDY #fetch_directions
        ldx #<(fetch_directions)
        stx z:rY
        ldx #>(fetch_directions)
        stx z:rY+1
        ; b1:468F LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; b1:4691 STB <<$0D,X
        lda z:rB
        ldy #13
        sta (rX),y
        ; b1:4693 ANDB #$80 ; facing; $00 and $80 (up, down) turn it as well
        lda z:rB
        and #$80
        sta z:rB
        ; b1:4695 STB <<3,X
        lda z:rB
        ldy #3
        sta (rX),y
b1_loc_4697:
        ; b1:4697 JSR target_item_check ; forget the item if somebody else took it
        jsr target_item_check
        ; b1:469A RTS
        rts

; AI mode 4: stand still while the target is busy (hit, on the ground, holding ...), then approach. With two players in the game turn to the other one at once.
ai_mode4_wait:
        ; b1:469F LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:46A3 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:46A6 ANDA #$3F
        and #$3F
        ; b1:46A8 CMPA #$00
        cmp #$00
        ; b1:46AA BEQ b1_loc_46C0 ; 0 = walks or stands: go
        beq b1_loc_46C0
        ; b1:46AC CMPA #$0A
        cmp #$0A
        ; b1:46AE BEQ b1_loc_46C0 ; $0A = held from behind: go, an easy victim
        beq b1_loc_46C0
        ; b1:46B0 LDA <player_mask
        lda z:player_mask
        ; b1:46B2 ANDA #$03
        and #$03
        ; b1:46B4 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:46B6 BNE b1_loc_46C8 ; one player: wait
        bne b1_loc_46C8
        ; b1:46B8 LDA <$14,X
        ldy #20
        lda (rX),y
        ; b1:46BB EORA #$40 ; b6 of +$14 = target is player 2
        eor #$40
        ; b1:46BD STA <$14,X
        ldy #20
        sta (rX),y
b1_loc_46C0:
        ; b1:46C0 LDA #$00 ; mode 0 and one step in the old direction
        lda #$00
        ; b1:46C2 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:46C5 JSR ai_step
        jsr ai_step
b1_loc_46C8:
        ; b1:46C8 RTS
        rts

; AI mode 5: do not move, only the attack decisions. No code sets this mode.
ai_mode5_attack_only:
        ; b1:46C9 JSR far_enemy_attack_execute ; the mode is never set, so this code never runs
        jsr far_enemy_attack_execute
        ; b1:46CC BCS b1_loc_46D1 ; attack started
        bcs b1_loc_46D1
        ; b1:46CE JSR ai_try_state4
        jsr ai_try_state4
b1_loc_46D1:
        ; b1:46D1 RTS
        rts

; AI mode 6: walk round the target to its other side: out of the row, along x, past the target, back into the row. In: X enemy.
; +$50 = step (b7 = step initialised), +$4F = calls in step 0. Set for rank 1.
ai_mode6_circle:
        ; b1:46D2 LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:46D6 LDA <$1B,Y ; state of the target
        ldy #27
        lda (rY),y
        ; b1:46D9 ANDA #$3F
        and #$3F
        ; b1:46DB CMPA #$0A
        cmp #$0A
        ; b1:46DD BNE b1_loc_46E5 ; target held ($0A): may end the mode at once
        bne b1_loc_46E5
        ; b1:46DF JSR ai_hold_followup
        jsr ai_hold_followup
        ; b1:46E2 BCC b1_loc_46E5
        bcc b1_loc_46E5
        ; b1:46E4 RTS  ; the helper has chosen mode 0, 1 or 2
        rts
b1_loc_46E5:
        ; b1:46E5 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:46E8 BMI b1_loc_46FC ; initialised
        bmi b1_loc_46FC
        ; b1:46EA CLR <$4F,X ; start with step 0
        ldy #79
        cla
        sta (rX),y
        ; b1:46ED CLR <$50,X
        ldy #80
        cla
        sta (rX),y
        ; b1:46F0 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:46F3 ORA #$80
        ora #$80
        ; b1:46F5 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:46F8 LDA #$10 ; speed $10
        lda #$10
        ; b1:46FA STA <<$0E,X
        ldy #14
        sta (rX),y
b1_loc_46FC:
        ; b1:46FC LDA <$50,X ; run the step
        ldy #80
        lda (rX),y
        ; b1:46FF LDY #circle_step_tbl
        ldx #<(circle_step_tbl)
        stx z:rY
        ldx #>(circle_step_tbl)
        stx z:rY+1
        ; b1:4703 ANDA #$0F
        and #$0F
        ; b1:4705 LSLA
        asl a
        ; b1:4706 JMP [A,Y]
        tax
        jmp (T_b1_4706,x)

; Step 0: 8 calls away from the row of the target, less when something is in the way. An obstacle exactly in the eighth call makes step 1 walk
; in depth instead of x (b1:474C).
circle_0_leave_row:
        ; b1:4710 LDA <$50,X ; b7 set: direction is chosen
        ldy #80
        lda (rX),y
        ; b1:4713 BMI b1_loc_4723
        bmi b1_loc_4723
        ; b1:4715 ORA #$80
        ora #$80
        ; b1:4717 STA <$50,X
        ldy #80
        sta (rX),y
        ; b1:471A JSR heading_to_target_y ; up or down towards the target
        jsr heading_to_target_y
        ; b1:471D LDA <<$0D,X ; away from the target
        ldy #13
        lda (rX),y
        ; b1:471F EORA #$80
        eor #$80
        ; b1:4721 STA <<$0D,X
        ldy #13
        sta (rX),y
b1_loc_4723:
        ; b1:4723 LDA #$10
        lda #$10
        ; b1:4725 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4727 INC <$4F,X ; calls so far
        ldy #79
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:472A LDA <$4F,X
        ldy #79
        lda (rX),y
        ; b1:472D CMPA #$08
        cmp #$08
        ; b1:472F BCS b1_loc_4736 ; fewer than 8
        bcc b1_loc_4736
        ; b1:4731 LDA #$01 ; step 1
        lda #$01
        ; b1:4733 STA <$50,X
        ldy #80
        sta (rX),y
b1_loc_4736:
        ; b1:4736 JSR obj_move_collide ; step without look-ahead
        rol a
        eor #1
        ror a
        jsr far_s_obj_move_collide
        ; b1:4739 JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:473C JSR far_walk_animate
        jsr far_walk_animate
        ; b1:473F JSR move_is_blocked
        jsr move_is_blocked
        ; b1:4742 BCC b1_loc_4757 ; way is clear: the uncorrected position is right
        bcc b1_loc_4757
        ; b1:4744 JSR obj_move_undo ; back to the old position
        jsr obj_move_undo
        ; b1:4747 LDA <$50,X ; b7 clear = step 1 was set in this very call (eighth call)
        ldy #80
        lda (rX),y
        ; b1:474A BMI b1_loc_4758
        bmi b1_loc_4758
        ; b1:474C ORA #$80 ; step 1 counts as initialised, so it keeps the y direction set below
        ora #$80
        ; b1:474E STA <$50,X
        ldy #80
        sta (rX),y
        ; b1:4751 LDA <<$0D,X ; round: back towards the row
        ldy #13
        lda (rX),y
        ; b1:4753 EORA #$80
        eor #$80
        ; b1:4755 STA <<$0D,X
        ldy #13
        sta (rX),y
        tax
b1_loc_4757:
        ; b1:4757 RTS
        rts
b1_loc_4758:
        ; b1:4758 LDA #$01 ; obstacle during step 0: at once to step 1
        lda #$01
        ; b1:475A STA <$50,X
        ldy #80
        sta (rX),y
        tax
        ; b1:475D RTS
        rts

; Result of the last step. In: collision results. Out: carry set = zone or special floor, a side blocked, or no floor (edge). A changed.
move_is_blocked:
        ; b1:475E LDA col_surface
        lda a:col_surface
        ; b1:4761 BNE b1_loc_4774 ; any code: hole, belt, trap, ladder ...
        bne b1_loc_4774
        ; b1:4763 LDA col_blocked
        lda a:col_blocked
        ; b1:4766 ANDA #$0F
        and #$0F
        ; b1:4768 BNE b1_loc_4774 ; wall
        bne b1_loc_4774
        ; b1:476A LDA col_floor ; ordinary floor under the feet
        lda a:col_floor
        ; b1:476D ANDA #$F0
        and #$F0
        ; b1:476F BEQ b1_loc_4774 ; no floor
        beq b1_loc_4774
        ; b1:4771 ANDCC #$FE
        clc
        ; b1:4773 RTS
        rts
b1_loc_4774:
        ; b1:4774 ORCC #$01
        sec
        ; b1:4776 RTS
        rts

; Step 1: walk in x until less than 5 pixels from the target's x. Blocked: mode 0.
circle_1_to_target:
        ; b1:4777 LDA <$50,X
        ldy #80
        lda (rX),y
        ; b1:477A BMI b1_loc_4793 ; initialised
        bmi b1_loc_4793
        ; b1:477C ORA #$80
        ora #$80
        ; b1:477E STA <$50,X
        ldy #80
        sta (rX),y
        ; b1:4781 JSR heading_to_target_x
        jsr heading_to_target_x
        ; b1:4784 LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:4787 ANDA #$30 ; b5/b4 of +$38 could prescribe the direction; nothing sets them while mode 6 runs
        and #$30
        ; b1:4789 BEQ b1_loc_4793
        beq b1_loc_4793
        ; b1:478B LSLA  ; not reached. b5 set gives $C0 (left), b4 alone $40 (right)
        asl a
        ; b1:478C LSLA
        asl a
        ; b1:478D ANDA #$80
        and #$80
        ; b1:478F ORA #$40 ; $40 or $C0
        ora #$40
        ; b1:4791 STA <<$0D,X
        ldy #13
        sta (rX),y
b1_loc_4793:
        ; b1:4793 LDA #$10
        lda #$10
        ; b1:4795 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4797 JSR obj_move_collide ; one step without look-ahead
        jsr far_s_obj_move_collide
        ; b1:479A JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:479D JSR far_walk_animate
        jsr far_walk_animate
        ; b1:47A0 JSR move_is_blocked ; carry set = obstacle
        jsr move_is_blocked
        ; b1:47A3 BCC b1_loc_47AB ; free
        bcc b1_loc_47AB
        ; b1:47A5 CLR <$38,X ; obstacle: give up, approach directly
        ldy #56
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b1:47A8 JSR obj_move_undo
        jsr obj_move_undo
b1_loc_47AB:
        ; b1:47AB JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:47AE BEQ b1_loc_47B8 ; target looks at this enemy: go on past it
        beq b1_loc_47B8
        ; b1:47B0 JSR rank0_same_side ; target looks away and rank 0 stands on the other side: finished, mode 0
        jsr rank0_same_side
        ; b1:47B3 BEQ b1_loc_47B8
        beq b1_loc_47B8
        ; b1:47B5 CLR <$38,X
        ldy #56
        cla
        sta (rX),y
b1_loc_47B8:
        ; b1:47B8 LDA target_dx ; distance in x
        lda a:target_dx
        ; b1:47BB CMPA #$05 ; level with it
        cmp #$05
        ; b1:47BD BCC b1_loc_47C4
        bcs b1_loc_47C4
        ; b1:47BF LDA #$02 ; step 2
        lda #$02
        ; b1:47C1 STA <$50,X
        ldy #80
        sta (rX),y
b1_loc_47C4:
        ; b1:47C4 LDA <<4,X ; x below 0: turn right
        ldy #4
        lda (rX),y
        ; b1:47C6 CMPA #$FF
        cmp #$FF
        ; b1:47C8 BNE b1_loc_47CE ; no
        bne b1_loc_47CE
        ; b1:47CA LDA #$40 ; not seen in play: x stays at $20 and above (b1:52CB)
        lda #$40
        ; b1:47CC STA <<$0D,X
        ldy #13
        sta (rX),y
        tax
b1_loc_47CE:
        ; b1:47CE RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; Step 2: go on in the same direction until 32 pixels past the target. Blocked: mode 0, but the step is not undone.
circle_2_past_target:
        ; b1:47CF LEAS <<-1,S
        phx
        ; b1:47D1 LDA #$10
        lda #$10
        ; b1:47D3 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:47D5 JSR obj_move_collide
        jsr far_s_obj_move_collide
        ; b1:47D8 JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:47DB JSR far_walk_animate
        jsr far_walk_animate
        ; b1:47DE JSR move_is_blocked
        jsr move_is_blocked
        ; b1:47E1 BCC b1_loc_47E6
        bcc b1_loc_47E6
        ; b1:47E3 CLR <$38,X ; obstacle: mode 0
        ldy #56
        cla
        sta (rX),y
b1_loc_47E6:
        ; b1:47E6 LDA target_dx
        lda a:target_dx
        ; b1:47E9 CMPA #$08 ; less than 8 pixels away
        cmp #$08
        ; b1:47EB BCS b1_loc_4806 ; still passing it
        bcc b1_loc_4806
        ; b1:47ED JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:47F0 BNE b1_loc_47FA ; it looks away: go on
        bne b1_loc_47FA
        ; b1:47F2 JSR rank0_same_side ; target looks this way and rank 0 is on this side: mode 0
        jsr rank0_same_side
        ; b1:47F5 BNE b1_loc_47FA
        bne b1_loc_47FA
        ; b1:47F7 CLR <$38,X ; the side is free of the nearest enemy: attack from here
        ldy #56
        cla
        sta (rX),y
b1_loc_47FA:
        ; b1:47FA LDA target_dx ; distance beyond the target
        lda a:target_dx
        ; b1:47FD CMPA #$20
        cmp #$20
        ; b1:47FF BCS b1_loc_4806 ; not far enough yet
        bcc b1_loc_4806
        ; b1:4801 LDA #$03 ; step 3
        lda #$03
        ; b1:4803 STA <$50,X
        ldy #80
        sta (rX),y
b1_loc_4806:
        ; b1:4806 LDA <<4,X ; x below 0, as in step 1
        ldy #4
        lda (rX),y
        ; b1:4808 CMPA #$FF
        cmp #$FF
        ; b1:480A BNE b1_loc_4810
        bne b1_loc_4810
        ; b1:480C LDA #$40
        lda #$40
        ; b1:480E STA <<$0D,X
        ldy #13
        sta (rX),y
        tax
b1_loc_4810:
        ; b1:4810 LEAS <<1,S
        php
        ply
        sty z:rT
        plx
        ldy z:rT
        phy
        plp
        ; b1:4812 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; Step 3: return to the row of the target. Ends in mode 0 when it looks this way; otherwise the enemy keeps walking into the row until mode 6 is chosen anew.
circle_3_back_to_row:
        ; b1:4813 LEAS <<-1,S
        phx
        ; b1:4815 JSR ai_hold_followup ; the target may hold or be held now
        jsr ai_hold_followup
        ; b1:4818 BCS b1_loc_4858 ; mode changed
        bcs b1_loc_4858
        ; b1:481A LDA <$50,X
        ldy #80
        lda (rX),y
        ; b1:481D BMI b1_loc_4827 ; initialised
        bmi b1_loc_4827
        ; b1:481F ORA #$80
        ora #$80
        ; b1:4821 STA <$50,X
        ldy #80
        sta (rX),y
        ; b1:4824 JSR heading_to_target_y ; up or down, towards the target
        jsr heading_to_target_y
b1_loc_4827:
        ; b1:4827 LDA #$10
        lda #$10
        ; b1:4829 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:482B JSR obj_move_collide
        jsr far_s_obj_move_collide
        ; b1:482E JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:4831 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:4834 JSR move_is_blocked
        jsr move_is_blocked
        ; b1:4837 BCC b1_loc_483F
        bcc b1_loc_483F
        ; b1:4839 CLR <$38,X ; obstacle: mode 0
        ldy #56
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b1:483C JSR obj_move_undo
        jsr obj_move_undo
b1_loc_483F:
        ; b1:483F LDA target_dy
        lda a:target_dy
        ; b1:4842 CMPA #$04
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4844 BCC b1_loc_4858 ; not within 4 of the row yet
        bcc b1_loc_4858
        ; b1:4846 JSR target_faces_enemy
        jsr target_faces_enemy
        ; b1:4849 BNE b1_loc_484E ; it still shows its back: stay in this mode
        bne b1_loc_484E
        ; b1:484B CLR <$38,X ; in the row and in front of it: attack from here
        ldy #56
        cla
        sta (rX),y
b1_loc_484E:
        ; b1:484E LDA target_dy
        lda a:target_dy
        ; b1:4851 CMPA #$20
        cmp #$20
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4853 BCS b1_loc_4858 ; never true, dy is below 4 here
        bcs b1_loc_4858
        ; b1:4855 CLR <$38,X ; not reached, see b1:4853
        ldy #56
        tax
        lda #0
        sta (rX),y
        clc
        sax
b1_loc_4858:
        ; b1:4858 LEAS <<1,S
        php
        ply
        sty z:rT
        plx
        ldy z:rT
        phy
        plp
        ; b1:485A RTS
        rts

; AI mode 0, the attacker: walk up to the target into its row, stop to attack, step back from its attacks. In: X enemy, target_*.
ai_mode0_approach:
        ; b1:43F4 JSR ai_check_player_hold ; target holds, is held or lies: other mode
        jsr ai_check_player_hold
        ; b1:43F7 BCS b1_loc_440F
        bcs b1_loc_440F
        ; b1:43F9 JSR ai_try_state4 ; target attacks above: state 4 (ducks)
        jsr ai_try_state4
        ; b1:43FC BCS b1_loc_440F
        bcs b1_loc_440F
        ; b1:43FE JSR far_enemy_attack_plan ; only the plan; the attack itself starts at b1:4319
        jsr far_enemy_attack_plan
        ; b1:4401 JSR ai_evade_attack ; target attacks towards this enemy
        jsr ai_evade_attack
        ; b1:4404 LBCS ai_back_away ; carry set: back away
        bcc *+5
        jmp ai_back_away
        ; b1:4408 LDA <$38,X ; the attack routine has not changed the mode
        ldy #56
        lda (rX),y
        ; b1:440B ANDA #$0F
        and #$0F
        ; b1:440D BEQ b1_loc_4410
        beq b1_loc_4410
b1_loc_440F:
        ; b1:440F RTS
        rts
b1_loc_4410:
        ; b1:4410 LDA <$38,X ; b7 set by the attack plan: walk on with the direction chosen before
        ldy #56
        lda (rX),y
        ; b1:4413 LBMI b1_loc_44A6 ; already moving: only the wall check
        bpl *+5
        jmp b1_loc_44A6
        ; b1:4417 LDA target_dx ; choose a direction by the distance in x and depth
        lda a:target_dx
        ; b1:441A CMPA #$14 ; 20 pixels
        cmp #$14
        rol a
        eor #1
        ror a
        ; b1:441C LBCS ai_back_away ; nearer than $14 in x: back away
        bcs ai_back_away
        ; b1:4420 LDA target_dy
        lda a:target_dy
        ; b1:4423 BNE b1_loc_4435 ; same depth: straight at the target
        bne b1_loc_4435
        ; b1:4425 LDA target_dx ; in the row of the target
        lda a:target_dx
        ; b1:4428 CMPA #$16
        cmp #$16
        ; b1:442A LBCS ai_step ; $14 or $15: keep direction and speed
        bcc ai_step
b1_loc_442E:
        ; b1:442E LDA target_side ; b0 = target on the left
        lda a:target_side
        ; b1:4431 ANDA #$01
        and #$01
        ; b1:4433 BRA b1_loc_445E
        bra b1_loc_445E
b1_loc_4435:
        ; b1:4435 CMPA #$02 ; 1 off in depth counts as level
        cmp #$02
        ; b1:4437 BCC b1_loc_443B
        bcs b1_loc_443B
        ; b1:4439 BRA b1_loc_442E
        bra b1_loc_442E
b1_loc_443B:
        ; b1:443B LDA target_dx ; not in the row: the distance in x decides
        lda a:target_dx
        ; b1:443E CMPA #$34 ; $34 and further: diagonal towards the target
        cmp #$34
        ; b1:4440 BCC b1_loc_4457 ; far: diagonal, both distances shrink
        bcs b1_loc_4457
        ; b1:4442 CMPA #$24 ; $24-$33: only up or down
        cmp #$24
        ; b1:4444 BCC b1_loc_444D
        bcs b1_loc_444D
        ; b1:4446 LDA target_side ; so near that it must gain room first
        lda a:target_side
        ; b1:4449 EORA #$01 ; $16-$23: diagonal, away from the target in x
        eor #$01
        ; b1:444B BRA b1_loc_445A
        bra b1_loc_445A
b1_loc_444D:
        ; b1:444D LDA target_side ; b1 = target at lower depth
        lda a:target_side
        ; b1:4450 ANDA #$02
        and #$02
        ; b1:4452 LSRA
        lsr a
        ; b1:4453 ADDA #$06 ; index 6/7: up or down
        clc
        adc #$06
        ; b1:4455 BRA b1_loc_445E
        bra b1_loc_445E
b1_loc_4457:
        ; b1:4457 LDA target_side ; b1-0 = side bits
        lda a:target_side
b1_loc_445A:
        ; b1:445A ANDA #$03 ; index 2-5: diagonals
        and #$03
        ; b1:445C ADDA #$02
        clc
        adc #$02
b1_loc_445E:
        ; b1:445E LDY #approach_directions
        ldx #<(approach_directions)
        stx z:rY
        ldx #>(approach_directions)
        stx z:rY+1
        ; b1:4462 LDA A,Y
        tay
        lda (rY),y
        ; b1:4464 STA <<$0D,X ; +$0D = direction for ai_walk
        ldy #13
        sta (rX),y

; Set the walking speed for the difficulty, then one step in the direction +$0D (falls into ai_step).
ai_walk:
        ; b1:4466 LDA <difficulty
        lda z:difficulty
        ; b1:4468 LSLA
        asl a
        ; b1:4469 ADDA #$0E ; speed $0E, $10, $12, $14
        clc
        adc #$0E
        ; b1:446B STA <<$0E,X
        ldy #14
        sta (rX),y

; One step of an enemy with everything that belongs to it: look ahead, move, face the target, animate, walls, edges, ladders.
ai_step:
        ; b1:446D JSR enemy_look_ahead ; obstacle ahead: jump up or begin a detour
        jsr enemy_look_ahead
        ; b1:4470 BCS b1_loc_4487 ; has started a jump
        bcs b1_loc_4487
        ; b1:4472 JSR obj_move_collide ; new position, not yet corrected by the map
        jsr far_s_obj_move_collide
        ; b1:4475 JSR far_enemy_face_target ; face the target even when walking backwards
        jsr far_enemy_face_target
        ; b1:4478 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:447B JSR ai_wall_detour ; side blocked: detour
        jsr ai_wall_detour
        ; b1:447E JSR enemy_wall_react ; accepts the new position or undoes it
        jsr enemy_wall_react
        ; b1:4481 JSR far_enemy_mode_f_check ; ladder of mission 2
        jsr far_enemy_mode_f_check
        ; b1:4484 JSR far_enemy_try_ladder ; at a ladder with the target higher or lower: climb
        jsr far_enemy_try_ladder
b1_loc_4487:
        ; b1:4487 RTS
        rts

; One step away from the target in x, a little faster than the normal speed. In: X enemy.
ai_back_away:
        ; b1:4488 JSR heading_to_target_x ; direction to the target, turned round
        jsr heading_to_target_x
        ; b1:448B JSR heading_reverse
        jsr heading_reverse
        ; b1:448E LDA <difficulty
        lda z:difficulty
        ; b1:4490 LSLA
        asl a
        ; b1:4491 ADDA #$12 ; speed $12 + 2 * difficulty
        clc
        adc #$12
        ; b1:4493 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4495 JSR enemy_look_ahead
        jsr enemy_look_ahead
        ; b1:4498 BCS b1_loc_44AF
        bcs b1_loc_44AF
        ; b1:449A JSR obj_move_collide
        jsr far_s_obj_move_collide
        ; b1:449D JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:44A0 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:44A3 JSR ai_wall_detour
        jsr ai_wall_detour
b1_loc_44A6:
        ; b1:44A6 JSR enemy_wall_react ; entry for +$38 negative: without a move
        jsr enemy_wall_react
        ; b1:44A9 JSR far_enemy_mode_f_check ; the same end as in ai_step
        jsr far_enemy_mode_f_check
        ; b1:44AC JSR far_enemy_try_ladder
        jsr far_enemy_try_ladder
b1_loc_44AF:
        ; b1:44AF RTS
        rts

; AI mode 7 (ranks 2-4): hold a distance that depends on the rank: come closer, stand, or move away.
ai_mode7_keep_distance:
        ; b1:485B JSR ai_rank2_attack
        jsr ai_rank2_attack
        ; b1:485E BCC b1_loc_4861 ; no reason to join in
        bcc b1_loc_4861
        ; b1:4860 RTS  ; not reached: the helper never sets carry, because it compares +$39 with its b7 set (b1:59F0)
        rts
b1_loc_4861:
        ; b1:4861 JSR heading_to_target_x
        jsr heading_to_target_x
        ; b1:4864 LDA <$39,X
        ldy #57
        lda (rX),y
        ; b1:4867 ANDA #$7F
        and #$7F
        ; b1:4869 LDB target_dx ; distance in x only, depth does not count
        ldx a:target_dx
        stx z:rB
        ; b1:486C LDY #keep_distance_tbl
        ldx #<(keep_distance_tbl)
        stx z:rY
        ldx #>(keep_distance_tbl)
        stx z:rY+1
        ; b1:4870 LSLA  ; 4 bytes per rank
        asl a
        ; b1:4871 LSLA
        asl a
        ; b1:4872 INCA
        inc a
        ; b1:4873 CMPB A,Y
        tay
        tax
        lda z:rB
        cmp (rY),y
        sax
        ; b1:4875 BCC b1_loc_487F ; not nearer than byte 1: approach
        bcs ai_walk
        ; b1:4877 INCA
        inc a
        ; b1:4878 CMPB A,Y
        tay
        tax
        lda z:rB
        cmp (rY),y
        sax
        ; b1:487A BCC b1_loc_4882 ; not nearer than byte 2: stay
        bcs b1_loc_4882
        ; b1:487C JSR heading_reverse ; too near: away
        jsr heading_reverse
b1_loc_487F:
        ; b1:487F JMP ai_walk
        jmp ai_walk
b1_loc_4882:
        ; b1:4882 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; AI mode 8 (rank 5): walk away until 144 pixels from the target. Not seen in play: needs six enemies with the same target.
ai_mode8_retreat:
        ; b1:489B LDA target_dx
        lda a:target_dx
        ; b1:489E CMPA #$90
        cmp #$90
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:48A0 BCC b1_loc_48B5 ; far enough: stand
        bcc b1_loc_48B5
        ; b1:48A2 JSR heading_to_target_x
        jsr heading_to_target_x
        ; b1:48A5 JSR heading_reverse
        jsr heading_reverse
        ; b1:48A8 LDA <difficulty
        lda z:difficulty
        ; b1:48AA LSLA
        asl a
        ; b1:48AB ADDA #$1A ; speed $1A + 2 * difficulty
        clc
        adc #$1A
        ; b1:48AD STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:48AF JSR ai_step ; step with everything that belongs to it
        jsr ai_step
        ; b1:48B2 JSR ai_wall_detour ; ai_step has asked this already; does no harm
        jsr ai_wall_detour
b1_loc_48B5:
        ; b1:48B5 RTS
        rts

; AI modes 9 and $0A: change to mode 0, which runs from the next call on. The boss gets mode 9 at each decision.
ai_mode9_reset:
        ; b1:48B6 CLR <$38,X
        ldy #56
        tax
        lda #0
        sta (rX),y
        clc
        sax
        ; b1:48B9 RTS
        rts

; AI mode $0B: the target lies on the ground (state 5): step back to 40 pixels + enemy index, then wait in mode 4.
ai_modeB_back_off:
        ; b1:48BA LEAS <<-1,S
        phx
        ; b1:48BC LDY target_obj
        ldx a:target_obj+1
        stx z:rY
        ldx a:target_obj
        stx z:rY+1
        ; b1:48C0 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; b1:48C3 ANDA #$3F ; state of the target
        and #$3F
        ; b1:48C5 CMPA #$05
        cmp #$05
        ; b1:48C7 BNE b1_loc_48E0 ; it gets up
        bne b1_loc_48E0
        ; b1:48C9 JSR heading_to_target_x ; away from it
        rol a
        eor #1
        ror a
        jsr heading_to_target_x
        ; b1:48CC JSR heading_reverse
        jsr heading_reverse
        ; b1:48CF JSR ai_walk
        jsr ai_walk
        ; b1:48D2 LDA enemy_index ; every enemy stops at a distance of its own
        lda a:enemy_index
        ; b1:48D5 ADDA #$28
        clc
        adc #$28
        ; b1:48D7 STA <tmp0
        sta z:tmp0
        ; b1:48D9 LDA target_dx
        lda a:target_dx
        ; b1:48DC CMPA <tmp0
        cmp z:tmp0
        ; b1:48DE BCS b1_loc_48E5 ; not there yet
        bcc b1_loc_48E5
b1_loc_48E0:
        ; b1:48E0 LDA #$04 ; mode 4 = wait
        lda #$04
        ; b1:48E2 STA <$38,X
        ldy #56
        sta (rX),y
        tax
b1_loc_48E5:
        ; b1:48E5 LEAS <<1,S
        php
        ply
        sty z:rT
        plx
        ldy z:rT
        phy
        plp
        ; b1:48E7 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; AI mode $0C: the boss is gone, the rest of the gang flees and is removed. The stage ends when enemy_count is 0 ($83E6).
; Missions 0-2: down to a fixed y, then to the left edge. Mission 3: through the door the boss came out of.
ai_modeC_leave:
        ; b1:48E8 LDA <mission
        lda z:mission
        ; b1:48EA CMPA #$03
        cmp #$03
        ; b1:48EC BEQ b1_loc_493C
        bne *+5
        jmp b1_loc_493C
        ; b1:48EE LDA #$80 ; missions 0-2: walk down to a fixed y, then left
        lda #$80
        ; b1:48F0 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:48F2 LDA <$16,X ; marks the enemy as fleeing
        ldy #22
        lda (rX),y
        ; b1:48F5 ORA #$08 ; b3 of +$16: only cleared again when it is hit (A72E), no code tests it
        ora #$08
        ; b1:48F7 STA <$16,X
        ldy #22
        sta (rX),y
        ; b1:48FA LDA <difficulty ; normal walking speed
        lda z:difficulty
        ; b1:48FC LSLA
        asl a
        ; b1:48FD ADDA #$0E
        clc
        adc #$0E
        ; b1:48FF STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4901 LDA <mission ; y limit of the mission
        lda z:mission
        ; b1:4903 LDY #leave_y_tbl
        ldx #<(leave_y_tbl)
        stx z:rY
        ldx #>(leave_y_tbl)
        stx z:rY+1
        ; b1:4907 LSLA
        asl a
        ; b1:4908 LDD A,Y
        tay
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; b1:490A CMPD <<6,X
        ldy #6
        cmp (rX),y
        bne L241_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L241_:
        ; b1:490D BCS b1_loc_4913 ; y above the limit: keep on down
        bcc b1_loc_4913
        ; b1:490F LDA #$C0 ; direction $C0 = left
        lda #$C0
        ; b1:4911 STA <<$0D,X
        ldy #13
        sta (rX),y
b1_loc_4913:
        ; b1:4913 JSR enemy_look_ahead
        jsr enemy_look_ahead
        ; b1:4916 BCS b1_loc_4921 ; jumps over an obstacle: no step in this call
        bcs b1_loc_4921
        ; b1:4918 JSR obj_move_collide
        jsr far_s_obj_move_collide
        ; b1:491B JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:491E JSR far_walk_animate
        jsr far_walk_animate
b1_loc_4921:
        ; b1:4921 LDD <cam_x ; wraps for cam_x below $10 (then all go at once), but no boss stands there
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:4923 ADDD #$FFF0 ; more than $10 left of the picture
        tax
        clc
        lda z:rB
        adc #$F0
        sta z:rB
        txa
        adc #$FF
        ; b1:4926 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L242_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L242_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4929 BCS b1_loc_493B ; still visible
        bcs b1_loc_493B
        ; b1:492B JSR held_item_remove ; the item goes with him
        jsr held_item_remove
        ; b1:492E CLR ,X ; record free
        cla
        sta (rX)
        clc
        ; b1:4930 DEC enemy_count
        dec a:enemy_count
        ; b1:4933 LDA <$45,X
        ldy #69
        lda (rX),y
        ; b1:4936 BEQ b1_loc_493B ; +$45 not 0: counted separately
        beq b1_loc_493B
        ; b1:4938 DEC enemy_flag45_n ; only for enemies that came from outside the picture; not seen in play
        dec a:enemy_flag45_n
b1_loc_493B:
        ; b1:493B RTS
        rts
b1_loc_493C:
        ; b1:493C LEAS <<-3,S ; the last boss dies after his gang in normal play: this part was seen only with stage_flags forced to $C0
        phx
        phx
        phx
        ; b1:493E LDA gate_flags
        lda a:gate_flags
        ; b1:4941 BITA #$40 ; b6 = the door moves: wait
        bit #$40
        ; b1:4943 BNE b1_loc_494E
        bne b1_loc_494E
        ; b1:4945 BITA #$01
        bit #$01
        ; b1:4947 BNE b1_loc_494E ; b0 = open already
        bne b1_loc_494E
        ; b1:4949 ORA #$80 ; b7 of gate_flags = start request: open the door
        ora #$80
        ; b1:494B STA gate_flags
        sta a:gate_flags
b1_loc_494E:
        ; b1:494E LDA #$10 ; speed $10
        lda #$10
        ; b1:4950 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4952 LDA #$40 ; $40 = right
        lda #$40
        ; b1:4954 STA ,S
        tsx
        sta a:$2101+0,x
        ; b1:4956 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4958 CMPD #$1AD0 ; towards x = $1AD0
        cmp #$1A
        bne L243_
        ldx z:rB
        cpx #$D0
L243_:
        ; b1:495C BCS b1_loc_4962
        bcc b1_loc_4962
        ; b1:495E LDA #$C0 ; $C0 = left
        lda #$C0
        ; b1:4960 STA ,S
        tsx
        sta a:$2101+0,x
b1_loc_4962:
        ; b1:4962 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b1:4964 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:4966 LDD <<4,X ; distance to the door
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4968 SUBD #$1AD0
        tax
        sec
        lda z:rB
        sbc #$D0
        sta z:rB
        txa
        sbc #$1A
        tax
        ; b1:496B BPL b1_loc_4974 ; positive
        bpl b1_loc_4974
        ; b1:496D STD ,S ; negate by 0 - value; the direction byte at S+0 is not needed any more
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b1:496F LDD #$0000
        stz z:rB
        lda #$00
        ; b1:4972 SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
b1_loc_4974:
        ; b1:4974 CMPD #$0008
        cmp #$00
        bne L244_
        ldx z:rB
        cpx #$08
L244_:
        rol a
        eor #1
        ror a
        ; b1:4978 BCC b1_loc_49A6 ; less than 8 from the door in x
        bcc b1_loc_49A6
        ; b1:497A CLRB
        stz z:rB
        ; b1:497B LDA gate_flags
        lda a:gate_flags
        ; b1:497E BITA #$40
        bit #$40
        ; b1:4980 BNE b1_loc_4988 ; door moves: stand still
        bne b1_loc_4988
        ; b1:4982 BITA #$01 ; wait in front of it until b0 is set
        bit #$01
        ; b1:4984 BEQ b1_loc_4988
        beq b1_loc_4988
        ; b1:4986 LDB #$10
        ldx #$10
        stx z:rB
b1_loc_4988:
        ; b1:4988 STB <<$0E,X ; speed 0 or $10
        lda z:rB
        ldy #14
        sta (rX),y
        ; b1:498A LDA #$00 ; up through the door
        lda #$00
        ; b1:498C STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:498E LDD <<6,X ; depth
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4990 CMPD #$00A8 ; y = $A8: gone
        cmp #$00
        bne L245_
        ldx z:rB
        cpx #$A8
L245_:
        rol a
        eor #1
        ror a
        ; b1:4994 BCS b1_loc_49A6 ; not through yet
        bcs b1_loc_49A6
        ; b1:4996 JSR held_item_remove
        jsr held_item_remove
        ; b1:4999 CLR ,X
        cla
        sta (rX)
        clc
        ; b1:499B DEC enemy_count
        dec a:enemy_count
        ; b1:499E LDA <$45,X
        ldy #69
        lda (rX),y
        ; b1:49A1 BEQ b1_loc_49A6
        beq b1_loc_49A6
        ; b1:49A3 DEC enemy_flag45_n
        dec a:enemy_flag45_n
b1_loc_49A6:
        ; b1:49A6 TST enemy_count ; the last one is through:
        ldx a:enemy_count
        ; b1:49A9 BNE b1_loc_49B7
        bne b1_loc_49B7
        ; b1:49AB LDA gate_flags ; b0 = open
        lda a:gate_flags
        ; b1:49AE BITA #$01
        bit #$01
        ; b1:49B0 BEQ b1_loc_49B7
        beq b1_loc_49B7
        ; b1:49B2 ORA #$80 ; the next request closes it (b0:5670 toggles b0)
        ora #$80
        ; b1:49B4 STA gate_flags
        sta a:gate_flags
b1_loc_49B7:
        ; b1:49B7 JSR far_object_move ; step without collision
        jsr far_object_move
        ; b1:49BA JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:49BD JSR far_walk_animate
        jsr far_walk_animate
        ; b1:49C0 LEAS <<3,S
        php
        ply
        sty z:rT
        plx
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:49C2 RTS
        rts

; Delete the item in the hand of enemy X and count it off. Called for enemies that flee (mode $0C). All registers kept.
held_item_remove:
        ; b1:49C9 PSHS U,Y,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        ; b1:49CB LDA <$21,X ; item code
        ldy #33
        lda (rX),y
        ; b1:49CE BEQ b1_loc_49FB ; empty hands
        beq b1_loc_49FB
        ; b1:49D0 CMPA #$07
        cmp #$07
        ; b1:49D2 BCC b1_loc_49EA ; code 7 (whip): U is not loaded, the CLR part below hits $0EFF, $0F15, $0F1E in RAM instead of the item (bug)
        bcs b1_loc_49EA
        ; b1:49D4 LDU <$41,X ; U = the item
        tax
        ldy #65
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        sax
        ; b1:49D7 LDY #item_count_offsets
        ldx #<(item_count_offsets)
        stx z:rY
        ldx #>(item_count_offsets)
        stx z:rY+1
        ; b1:49DB LDA A,Y ; by item code; codes 4 and 5 are exchanged (bug): 4 = dynamite lowers item4_n, 5 = kind 4 lowers item5_free_n
        tay
        lda (rY),y
        ; b1:49DD CMPA #$FF
        cmp #$FF
        ; b1:49DF BEQ b1_loc_49EA ; $FF = no counter
        beq b1_loc_49EA
        ; b1:49E1 LDY #item_count_ptrs ; pointer list
        ldx #<(item_count_ptrs)
        stx z:rY
        ldx #>(item_count_ptrs)
        stx z:rY+1
        ; b1:49E5 LDY A,Y
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; b1:49E8 DEC ,Y ; no test for 0: a carried knife is not counted as free, so item6_free_n can become $FF (bug)
        lda (rY)
        dec a
        sta (rY)
b1_loc_49EA:
        ; b1:49EA LDD #$0000
        stz z:rB
        lda #$00
        ; b1:49ED STA ,U ; item: flags, holder and energy, +$16 cleared
        sta (rU)
        ; b1:49EF STD <$1F,U
        ldy #31
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:49F2 STA <$16,U
        ldy #22
        sta (rU),y
        ; b1:49F5 STD <$41,X ; enemy: no item
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:49F8 STA <$21,X
        ldy #33
        sta (rX),y
b1_loc_49FB:
        ; b1:49FB PULS A,B,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; AI modes $0D and $0E: walk on in the direction set by the wall or edge check for a few calls, then mode 0. No code sets $0D.
; +$52 = detours in a row, +$54 = calls left.
ai_modeE_detour:
        ; b1:4A0E LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:4A11 BMI b1_loc_4A46 ; initialised
        bmi b1_loc_4A46
        ; b1:4A13 ORA #$80
        ora #$80
        ; b1:4A15 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:4A18 INC <$52,X ; number of detours, every fourth one bends the direction at random
        ldy #82
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:4A1B LDA <$52,X
        ldy #82
        lda (rX),y
        ; b1:4A1E CMPA #$04
        cmp #$04
        ; b1:4A20 BCS b1_loc_4A36 ; first to third: keep the direction, A = 1-3
        bcc b1_loc_4A36
        ; b1:4A22 CLR <$52,X
        ldy #82
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b1:4A25 JSR far_random
        jsr far_random
        ; b1:4A28 ANDA #$8F ; random turn of -15 to +15
        and #$8F
        ; b1:4A2A TFR A,B
        sta z:rB
        ; b1:4A2C ANDB #$0F ; 0-15
        tax
        lda z:rB
        and #$0F
        sta z:rB
        sax
        ; b1:4A2E TSTA  ; b7 = sign
        tax
        ; b1:4A2F BPL b1_loc_4A32
        bpl b1_loc_4A32
        ; b1:4A31 NEGB
        tax
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
        sax
b1_loc_4A32:
        ; b1:4A32 ADDB <<$0D,X
        tax
        lda z:rB
        clc
        ldy #13
        adc (rX),y
        sta z:rB
        sax
        ; b1:4A34 STB <<$0D,X ; direction bent
        tax
        lda z:rB
        ldy #13
        sta (rX),y
        sax
b1_loc_4A36:
        ; b1:4A36 LDY #detour_times ; 24, 16, 8, 2 calls were meant
        ldx #<(detour_times)
        stx z:rY
        ldx #>(detour_times)
        stx z:rY+1
        ; b1:4A3A LDB A,Y ; the table value goes to B, but A is stored (bug): lasts 1-3 calls, after the random turn 1-15 or 128-143 calls (0 = 256)
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b1:4A3C STA <$54,X
        ldy #84
        sta (rX),y
        ; b1:4A3F LDB <difficulty ; normal speed
        ldx z:difficulty
        stx z:rB
        ; b1:4A41 LSLB
        asl z:rB
        ; b1:4A42 ADDB #$0E
        lda z:rB
        clc
        adc #$0E
        sta z:rB
        ; b1:4A44 STB <<$0E,X
        lda z:rB
        ldy #14
        sta (rX),y
b1_loc_4A46:
        ; b1:4A46 DEC <$54,X ; calls left
        ldy #84
        lda (rX),y
        dec a
        sta (rX),y
        ; b1:4A49 BEQ b1_loc_4A59
        beq b1_loc_4A59
        ; b1:4A4B LDA target_dx ; the target decides: near in x or 20 and more off in depth ends the detour
        lda a:target_dx
        ; b1:4A4E CMPA #$14
        cmp #$14
        ; b1:4A50 BCS b1_loc_4A59 ; near in x or far in y: ends early
        bcc b1_loc_4A59
        ; b1:4A52 LDA target_dy ; distance in depth
        lda a:target_dy
        ; b1:4A55 CMPA #$14
        cmp #$14
        ; b1:4A57 BCS b1_loc_4A5E
        bcc b1_loc_4A5E
b1_loc_4A59:
        ; b1:4A59 LDA #$00 ; mode 0
        lda #$00
        ; b1:4A5B STA <$38,X
        ldy #56
        sta (rX),y
b1_loc_4A5E:
        ; b1:4A5E JSR enemy_look_ahead
        jsr enemy_look_ahead
        ; b1:4A61 BCS b1_loc_4A75 ; has jumped
        bcs b1_loc_4A75
        ; b1:4A63 JSR obj_move_collide
        jsr far_s_obj_move_collide
        ; b1:4A66 JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:4A69 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:4A6C JSR enemy_wall_react ; edge check
        jsr enemy_wall_react
        ; b1:4A6F JSR far_enemy_mode_f_check ; ladder of mission 2
        jsr far_enemy_mode_f_check
        ; b1:4A72 JSR far_enemy_try_ladder
        jsr far_enemy_try_ladder
b1_loc_4A75:
        ; b1:4A75 RTS
        rts

; AI mode $0F, mission 2 section 1: follow the players down to the ladder at x = $1000-$101F, then climb down. Set by b5:6D5B.
; Not seen in play. Needs cam_x from $1100 on, nobody on a ladder, and an enemy in state 0 with b3 of +$31 still set: only after it fell off a ladder.
ai_modeF_go_to_ladder:
        ; b1:4A7A LEAS <<-2,S
        phx
        phx
        ; b1:4A7C LDA #$40 ; $40 = right
        lda #$40
        ; b1:4A7E STA <tmp0
        sta z:tmp0
        ; b1:4A80 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4A82 CMPD #$1000 ; not at the x of the ladder yet
        cmp #$10
        bne L246_
        ldx z:rB
        cpx #$00
L246_:
        ; b1:4A86 BCS b1_loc_4A92
        bcc b1_loc_4A92
        ; b1:4A88 CMPD #$1020
        cmp #$10
        bne L247_
        ldx z:rB
        cpx #$20
L247_:
        ; b1:4A8C BCS b1_loc_4AA5 ; at the ladder
        bcc b1_loc_4AA5
        ; b1:4A8E LDA #$C0 ; $C0 = left
        lda #$C0
        ; b1:4A90 STA <tmp0
        sta z:tmp0
b1_loc_4A92:
        ; b1:4A92 LDA <tmp0 ; walk in x, speed $10, no wall or edge check
        lda z:tmp0
        ; b1:4A94 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:4A96 LDA #$10
        lda #$10
        ; b1:4A98 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4A9A JSR obj_move_collide
        rol a
        eor #1
        ror a
        jsr far_s_obj_move_collide
        ; b1:4A9D JSR far_enemy_face_target
        jsr far_enemy_face_target
        ; b1:4AA0 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:4AA3 BRA b1_loc_4AE7
        bra b1_loc_4AE7
b1_loc_4AA5:
        ; b1:4AA5 LDA #$80 ; direction down (-y)
        lda #$80
        ; b1:4AA7 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:4AA9 LDA #$10
        lda #$10
        ; b1:4AAB STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b1:4AAD JSR obj_move_collide
        rol a
        eor #1
        ror a
        jsr far_s_obj_move_collide
        ; b1:4AB0 JSR far_enemy_face_target ; as in the other branch
        jsr far_enemy_face_target
        ; b1:4AB3 JSR far_walk_animate
        jsr far_walk_animate
        ; b1:4AB6 LDA col_surface ; what the feet touch now
        lda a:col_surface
        ; b1:4AB9 CMPA #$03 ; surface 3, or no floor of the special kind below
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4ABB BEQ b1_loc_4AC4 ; surface 3 = rock face: climb
        beq b1_loc_4AC4
        ; b1:4ABD LDA col_floor
        lda a:col_floor
        ; b1:4AC0 ANDA #$F0
        and #$F0
        ; b1:4AC2 BEQ b1_loc_4AE7 ; still on the floor: walk on
        beq b1_loc_4AE7
b1_loc_4AC4:
        ; b1:4AC4 LDA #$03 ; over the edge, or at the rock face
        lda #$03
        ; b1:4AC6 STA <$37,X ; climb phase 3 = down
        ldy #55
        sta (rX),y
        ; b1:4AC9 LDA #$12 ; state $12
        lda #$12
        ; b1:4ACB STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:4ACE LDA <$31,X
        ldy #49
        lda (rX),y
        ; b1:4AD1 ORA #$10 ; b4 of +$31 = climbing
        ora #$10
        ; b1:4AD3 STA <$31,X
        ldy #49
        sta (rX),y
        ; b1:4AD6 LDY #player1 ; whom to follow: player 1, or player 2 if player 1 is out
        ldx #<(player1)
        stx z:rY
        ldx #>(player1)
        stx z:rY+1
        ; b1:4ADA LDA ,X ; LDA ,Y was meant: X, the enemy, is always active, so the partner is always player 1 (bug)
        lda (rX)
        ; b1:4ADC ANDA #$C0
        and #$C0
        ; b1:4ADE BNE b1_loc_4AE3
        bne b1_loc_4AE3
        ; b1:4AE0 LEAY <$5E,Y ; never taken
        php
        tay
        clc
        lda z:rY
        adc #94
        sta z:rY
        bcc L248_
        inc z:rY+1
L248_:
        tya
        plp
b1_loc_4AE3:
        ; b1:4AE3 STY <$2D,X ; whom to follow
        lda z:rY+1
        ldy #45
        sta (rX),y
        lda z:rY
        iny
        sta (rX),y
b1_loc_4AE7:
        ; b1:4AE7 LDA p1_climb_flags ; b3 = on a ladder
        lda a:p1_climb_flags
        ; b1:4AEA ORA p2_climb_flags
        ora a:p2_climb_flags
        ; b1:4AED ANDA #$08 ; a player is on a ladder: mode 0
        and #$08
        ; b1:4AEF BEQ b1_loc_4AF4
        beq b1_loc_4AF4
        ; b1:4AF1 CLR <$38,X
        ldy #56
        tax
        lda #0
        sta (rX),y
        clc
        sax
b1_loc_4AF4:
        ; b1:4AF4 LEAS <<2,S
        php
        ply
        sty z:rT
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:4AF6 RTS
        rts
