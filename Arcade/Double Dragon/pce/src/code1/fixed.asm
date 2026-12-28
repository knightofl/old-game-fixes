; CODE1: translated from the arcade code 8BA4 - 9F4E

; State 0: standing, walking, and climbing with the substate in +$37. In: X. Registers kept. Runs in every pass.
h_state_walk:
        ; 8BA4 PSHS U,Y,X,DP,B,A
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
        pha
        ; 8BA6 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; 8BA9 BMI loc_8BE4 ; b7 set: already initialised
        bmi loc_8BE4
        ; 8BAB JSR state_begin ; step and timer = 0, b7 of the state set
        jsr state_begin
        ; 8BAE LDA ,X
        lda (rX)
        ; 8BB0 ANDA #$F0 ; movement mode 1: angle and speed
        and #$F0
        ; 8BB2 ORA #$01
        ora #$01
        ; 8BB4 STA ,X
        sta (rX)
        ; 8BB6 LDA <$15,X
        ldy #21
        lda (rX),y
        ; 8BB9 ANDA #$BF ; $15 b6 off: on the ground
        and #$BF
        ; 8BBB STA <$15,X
        ldy #21
        sta (rX),y
        ; 8BBE LDA <$16,X
        ldy #22
        lda (rX),y
        ; 8BC1 ANDA #$F9 ; $16 b2-b1 off: no partner
        and #$F9
        ; 8BC3 STA <$16,X
        ldy #22
        sta (rX),y
        ; 8BC6 LDA #$07 ; pose 7: standing
        lda #$07
        ; 8BC8 ORA <<3,X ; b7 of the pose = mirrored
        ldy #3
        ora (rX),y
        ; 8BCA STA <<2,X
        ldy #2
        sta (rX),y
        ; 8BCC CLR <$37,X ; substate 0: walk
        ldy #55
        cla
        sta (rX),y
        ; 8BCF LDA <$21,X
        ldy #33
        lda (rX),y
        ; 8BD2 CMPA #$08 ; codes 8 and up do not exist
        cmp #$08
        ; 8BD4 BCC loc_8BE4
        bcs loc_8BE4
        ; 8BD6 LDY #weapon_plain_pose_tbl ; weapons carried in the hand have poses of their own
        ldx #<(weapon_plain_pose_tbl)
        stx z:rY
        ldx #>(weapon_plain_pose_tbl)
        stx z:rY+1
        ; 8BDA LDA A,Y ; 0: he carries something heavy
        tay
        lda (rY),y
        ; 8BDC BNE loc_8BE4
        bne loc_8BE4
        ; 8BDE LDA <<2,X
        ldy #2
        lda (rX),y
        ; 8BE0 ADDA #$4A ; the poses with raised arms are $4A higher
        clc
        adc #$4A
        ; 8BE2 STA <<2,X
        ldy #2
        sta (rX),y
loc_8BE4:
        ; 8BE4 LDA <$37,X ; substate
        ldy #55
        lda (rX),y
        ; 8BE7 LSLA
        asl a
        ; 8BE8 LDY #walk_substate_tbl
        ldx #<(walk_substate_tbl)
        stx z:rY
        ldx #>(walk_substate_tbl)
        stx z:rY+1
        ; 8BEC JSR [A,Y]
        tax
        jsr JT_8BEC
        ; 8BEE PULS A,B,DP,X,Y,U,PC
        pla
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

; Substates 2-7: climb. The movement itself is done by b1:4E4B, which gets the direction in tmp15. In: X.
h_walk_climb:
        ; 8DF5 CLR <<$0E,X ; no walking speed
        ldy #14
        cla
        sta (rX),y
        ; 8DF7 CLR <<3,X ; looks right, in mission 2 left
        ldy #3
        cla
        sta (rX),y
        ; 8DF9 LDA <mission
        lda z:mission
        ; 8DFB CMPA #$01
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8DFD BNE loc_8E03
        bne loc_8E03
        ; 8DFF LDA #$80
        lda #$80
        ; 8E01 STA <<3,X
        ldy #3
        sta (rX),y
loc_8E03:
        ; 8E03 LDA <$50,X
        ldy #80
        lda (rX),y
        ; 8E06 BEQ loc_8E2E ; joystick released: hang on
        beq loc_8E2E
        ; 8E08 LDY #climb_substate_dir_tbl ; substate by direction
        ldx #<(climb_substate_dir_tbl)
        stx z:rY
        ldx #>(climb_substate_dir_tbl)
        stx z:rY+1
        ; 8E0C LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 8E0E STB <$37,X ; the substate changes even when the step is refused below
        tax
        lda z:rB
        ldy #55
        sta (rX),y
        sax
        ; 8E11 LDB <$31,X
        tax
        ldy #49
        lda (rX),y
        sta z:rB
        sax
        ; 8E14 BITB #$08 ; b3: only up and down allowed
        tax
        lda z:rB
        and #$08
        sax
        ; 8E16 BEQ loc_8E20 ; fence: all four directions
        beq loc_8E20
        ; 8E18 CMPA #$01
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8E1A BEQ loc_8E20
        beq loc_8E20
        ; 8E1C CMPA #$05
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8E1E BNE loc_8E2E ; ladder: not up or down
        bne loc_8E2E
loc_8E20:
        ; 8E20 LDA <$50,X
        ldy #80
        lda (rX),y
        ; 8E23 TFR A,B
        sta z:rB
        ; 8E25 ANDB #$01 ; odd directions are up, right, down, left; diagonal: no step
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 8E27 BEQ loc_8E2E
        beq loc_8E2E
        ; 8E29 STA <tmp15
        sta z:tmp15
        ; 8E2B JSR far_climb_move ; one climbing step
        jsr far_climb_move
loc_8E2E:
        ; 8E2E JSR far_floor_probe_fd12 ; col_surface for the floor effects in player_update
        jsr far_s_far_floor_probe
        ; 8E31 RTS
        rts

; End of a jump or fall: when the ground was hit, land. In: X object, contacts of move_with_map. Out: state 0 (5 after state 1).
land_check:
        ; 8FCB LDA <$15,X
        ldy #21
        lda (rX),y
        ; 8FCE BITA #$40 ; $15 b6 = in the air
        bit #$40
        ; 8FD0 BEQ loc_9006 ; not in the air
        beq loc_9006
        ; 8FD2 LDA col_floor
        lda a:col_floor
        ; 8FD5 BITA #$F0 ; ground flags of the collision test
        bit #$F0
        ; 8FD7 BNE loc_8FE0
        bne loc_8FE0
        ; 8FD9 LDA col_floor2 ; second kind of ground
        lda a:col_floor2
        ; 8FDC ANDA #$F0
        and #$F0
        ; 8FDE BEQ loc_9006 ; nothing below: still in the air
        beq loc_9006
loc_8FE0:
        ; 8FE0 LDA <$15,X
        ldy #21
        lda (rX),y
        ; 8FE3 ANDA #$BF ; b6 off
        and #$BF
        ; 8FE5 STA <$15,X
        ldy #21
        sta (rX),y
        ; 8FE8 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; 8FEB ANDA #$7F
        and #$7F
        ; 8FED CMPA #$01 ; state 1 (knocked down) goes to state 5, all others to state 0
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8FEF BEQ loc_8FF8
        beq loc_8FF8
        ; 8FF1 LDA #$00 ; state 0: stand
        lda #$00
        ; 8FF3 STA <$1B,X
        ldy #27
        sta (rX),y
        ; 8FF6 BRA loc_9006
        bra loc_9006
loc_8FF8:
        ; 8FF8 LDA #$05 ; never: the two callers are attacks 2 and 6, that is state 7; state 1 lands in obj_knocked_land
        lda #$05
        ; 8FFA STA <$1B,X
        ldy #27
        sta (rX),y
        ; 8FFD LDA <<3,X ; $22 = 1 when facing left
        ldy #3
        lda (rX),y
        ; 8FFF ROLA
        rol a
        ; 9000 ROLA  ; facing bit 7 becomes the reaction 0/1 in +$22
        rol a
        ; 9001 ANDA #$01 ; never executed: land_check is only called by the two jump attacks (state 7), nobody lands here in state 1
        and #$01
        ; 9003 STA <$22,X ; reaction 1 = was facing left; state 5 uses it for the last turn
        ldy #34
        sta (rX),y
loc_9006:
        ; 9006 RTS
        rts

; State 5: lying on the ground. A living object gets up (state 4) when the timer ends; an enemy without energy blinks and its record is freed.
; In: X object, +$22 reaction that led here. Used by players and enemies.
obj_state_lying:
        ; 9186 LDA <$1B,X ; state byte, b7 = initialised
        ldy #27
        lda (rX),y
        ; 9189 LBMI lying_wait ; not the first call: go on with the timer
        bpl *+5
        jmp lying_wait
        ; 918D JSR state_begin
        jsr state_begin
        ; 9190 LDA <$22,X ; reaction number 0-7
        ldy #34
        lda (rX),y
        ; 9193 LDY #lying_facing_flip ; some fall types end with the facing reversed
        ldx #<(lying_facing_flip)
        stx z:rY
        ldx #>(lying_facing_flip)
        stx z:rY+1
        ; 9197 LDA A,Y
        tay
        lda (rY),y
        ; 9199 EORA <<3,X
        ldy #3
        eor (rX),y
        ; 919B STA <<3,X
        ldy #3
        sta (rX),y
        ; 919D LDA <$15,X ; b6 of +$15 = airborne: on the ground now
        ldy #21
        lda (rX),y
        ; 91A0 ANDA #$BF
        and #$BF
        ; 91A2 STA <$15,X
        ldy #21
        sta (rX),y
        ; 91A5 LDA ,X ; motion mode 1 = direction and speed
        lda (rX)
        ; 91A7 ANDA #$F0
        and #$F0
        ; 91A9 ORA #$01
        ora #$01
        ; 91AB STA ,X
        sta (rX)
        ; 91AD CLR <<$0E,X ; walking speed 0
        ldy #14
        cla
        sta (rX),y
        ; 91AF LDA #$0E ; pose $0E = lying
        lda #$0E
        ; 91B1 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 91B3 STA <<2,X
        ldy #2
        sta (rX),y
        ; 91B5 LDA <$15,X ; clear b7, b5 and b3 of +$15; b3 chose the recoil pose
        ldy #21
        lda (rX),y
        ; 91B8 ANDA #$57
        and #$57
        ; 91BA STA <$15,X
        ldy #21
        sta (rX),y
        ; 91BD LDA #$00 ; time base: 0 for an enemy
        lda #$00
        ; 91BF LDB <<1,X ; type, 0 and 1 = player
        tax
        ldy #1
        lda (rX),y
        sta z:rB
        sax
        ; 91C1 CMPB #$02
        ldx z:rB
        cpx #$02
        ; 91C3 BCC loc_91D5
        bcs loc_91D5
        ; 91C5 LDA #$08 ; 8 for a player
        lda #$08
        ; 91C7 LDB <$17,X ; +$17 of a player counts calls with the stick released and stops at $80 (b1:630D)
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; 91CA BPL loc_91D5 ; b7 clear: normal case
        bpl loc_91D5
        ; 91CC LDA #$00 ; only for a player who left the stick alone for 128 calls before the fall; seen when forced
        lda #$00
        ; 91CE LDB <$1F,X ; the energy is loaded, but the branch below tests the carry
        tax
        ldy #31
        lda (rX),y
        sta z:rB
        sax
        ; 91D1 BCC loc_91D5 ; never taken: carry is still set by the CMPB at $91C1
        bcs loc_91D5
        ; 91D3 LDA #$10 ; $10 instead of 8. b7 of +$17 means "boss" for enemies, so this was probably meant for them
        lda #$10
loc_91D5:
        ; 91D5 LDB <$1F,X ; plus 3 to $18 calls, more with little energy
        tax
        ldy #31
        lda (rX),y
        sta z:rB
        sax
        ; 91D8 LSRB  ; energy / 16
        lsr z:rB
        ; 91D9 LSRB
        lsr z:rB
        ; 91DA LSRB
        lsr z:rB
        ; 91DB LSRB
        lsr z:rB
        ; 91DC ANDB #$07 ; 8 entries
        tax
        lda z:rB
        and #$07
        sta z:rB
        sax
        ; 91DE LDY #lying_time_tbl
        ldx #<(lying_time_tbl)
        stx z:rY
        ldx #>(lying_time_tbl)
        stx z:rY+1
        ; 91E2 ADDA B,Y
        ldy z:rB
        clc
        adc (rY),y
        ; 91E4 STA <$19,X ; total time on the ground in calls
        ldy #25
        sta (rX),y
        ; 91E7 LDA #$82 ; sound $82: body hits the ground
        lda #$82
        ; 91E9 JSR far_sound_play
        jsr sound_play
        ; 91EC LDA <$1F,X ; energy left: will get up
        ldy #31
        lda (rX),y
        ; 91EF BNE lying_wait
        bne lying_wait
        ; 91F1 LDA <<1,X ; players never blink away here, they die in state 4
        ldy #1
        lda (rX),y
        ; 91F3 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 91F5 BCS lying_wait
        bcs lying_wait
        ; 91F7 LDA <$15,X ; b1 of +$15 = dead enemy, blinks from now on
        ldy #21
        lda (rX),y
        ; 91FA ORA #$02
        ora #$02
        ; 91FC STA <$15,X
        ldy #21
        sta (rX),y
lying_wait:
        ; 91FF LDA <$15,X ; from here on every call
        ldy #21
        lda (rX),y
        ; 9202 ANDA #$02 ; dead: blink instead of getting up
        and #$02
        ; 9204 BNE lying_dead_blink
        bne lying_dead_blink
        ; 9206 DEC <$19,X
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 9209 BNE loc_9210
        bne loc_9210
        ; 920B LDA #$04 ; time over: state 4, get up
        lda #$04
        ; 920D STA <$1B,X
        ldy #27
        sta (rX),y
loc_9210:
        ; 9210 RTS
        rts

; A dead enemy: pose $0E and invisible in turn, 16 phases of 4 calls; the timer counts on from the lying time, so the first phase lasts one call
lying_dead_blink:
        ; 9211 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; 9214 LDA <$19,X
        ldy #25
        lda (rX),y
        ; 9217 CMPA #$04 ; blink phase of 4 calls
        cmp #$04
        rol a
        eor #1
        ror a
        ; 9219 BCS loc_9259
        bcs loc_9259
        ; 921B CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; 921E LDB #$7F ; odd phase: pose $7F = invisible
        ldx #$7F
        stx z:rB
        ; 9220 INC <$18,X ; count the phases
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9223 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9226 BITA #$01
        bit #$01
        ; 9228 BNE loc_922E
        bne loc_922E
        ; 922A LDB #$0E ; even phase: lying
        ldx #$0E
        stx z:rB
        ; 922C ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
loc_922E:
        ; 922E STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9230 CMPA #$10 ; 16 phases: free the record
        cmp #$10
        rol a
        eor #1
        ror a
        ; 9232 BCS loc_9259
        bcs loc_9259
        ; 9234 CLR ,X ; record free: neither active nor in play
        cla
        sta (rX)
        ; 9236 CLR <$13,X
        ldy #19
        cla
        sta (rX),y
        ; 9239 LDA <$17,X ; b7 of +$17 = boss
        ldy #23
        lda (rX),y
        ; 923C BPL lying_remove
        bpl lying_remove
        ; 923E LDA stage_flags ; b7 of stage_flags = the boss is gone, the mission ends
        lda a:stage_flags
        ; 9241 ORA #$80
        ora #$80
        ; 9243 STA stage_flags
        sta a:stage_flags
lying_remove:
        ; 9246 CLR ,X
        cla
        sta (rX)
        ; 9248 CLR <$13,X
        ldy #19
        cla
        sta (rX),y
        ; 924B CLR <$15,X
        ldy #21
        cla
        sta (rX),y
        clc
        ; 924E DEC enemy_count ; one enemy less
        dec a:enemy_count
        ; 9251 LDA <$45,X ; enemies with +$45 not 0 are counted separately as well
        ldy #69
        lda (rX),y
        ; 9254 BEQ loc_9259
        beq loc_9259
        ; 9256 DEC enemy_flag45_n
        dec a:enemy_flag45_n
loc_9259:
        ; 9259 RTS
        rts

; State 6 of a player: holds the dazed opponent at +$2D by the head. Reached by walking into it from the front (b0:7024).
; The holder is drawn with a pose that shows both, the victim (state $0C) is invisible. In: X player.
; Stick away from the victim: let go. Button 2 or 3: throw. Button 1: knee. Strong victims break free.
player_state_hold:
        ; 926A LDA <$1B,X ; state byte, b7 = initialised
        ldy #27
        lda (rX),y
        ; 926D BMI player_hold_run
        bmi player_hold_run
        ; 926F LDA <$15,X ; b4 of +$15 = victim is breaking free: not yet
        ldy #21
        lda (rX),y
        ; 9272 ANDA #$EF
        and #$EF
        ; 9274 STA <$15,X
        ldy #21
        sta (rX),y
        ; 9277 JSR state_begin
        jsr state_begin
        ; 927A JSR far_face_partner ; look at the partner
        jsr far_face_partner
        ; 927D LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9281 LDA <$21,Y ; what the victim carries
        ldy #33
        lda (rY),y
        ; 9284 BEQ player_hold_run ; always 0: b0:6CB0 refuses to grab when either of the two carries something
        beq player_hold_run
        ; 9286 PSHS X ; never executed for that reason: drop the weapon of the victim
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9288 TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 928A JSR item_release ; returns Y = the item
        jsr item_release
        ; 928D LDA #$01 ; item state 1 = falls out of the hand
        lda #$01
        ; 928F STA <$1B,Y
        ldy #27
        sta (rY),y
        ; 9292 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
player_hold_run:
        ; 9294 LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9298 LDB <<1,Y ; type without b7-b5
        ldy #1
        lda (rY),y
        sta z:rB
        ; 929A ANDB #$1F
        lda z:rB
        and #$1F
        sta z:rB
        ; 929C CMPB #$02 ; the victim is the other player
        ldx z:rB
        cpx #$02
        ; 929E BCS loc_92A8
        bcc loc_92A8
        ; 92A0 LDA <$16,X ; b2 of +$16: hit boxes = own pose with the type of the victim (b0:6A1F)
        ldy #22
        lda (rX),y
        ; 92A3 ORA #$04
        ora #$04
        ; 92A5 STA <$16,X
        ldy #22
        sta (rX),y
loc_92A8:
        ; 92A8 LDA <$15,X ; b4 of +$15 = victim is breaking free, set below
        ldy #21
        lda (rX),y
        ; 92AB ANDA #$10
        and #$10
        ; 92AD LBNE player_hold_breaks_free ; victim is breaking free
        bne player_hold_breaks_free
        ; 92B1 JSR hold_pairing ; B = pairing 0-5
        jsr hold_pairing
        ; 92B4 LDY #hold_poses ; 3 poses per pairing
        ldx #<(hold_poses)
        stx z:rY
        ldx #>(hold_poses)
        stx z:rY+1
        ; 92B8 STB <tmp0 ; 3 poses per pairing
        ldx z:rB
        stx z:tmp0
        ; 92BA LSLB
        asl z:rB
        ; 92BB ADDB <tmp0
        lda z:rB
        clc
        adc z:tmp0
        sta z:rB
        ; 92BD LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L738_
        dex
L738_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 92BF LDA <$19,X ; calls in this pose
        ldy #25
        lda (rX),y
        ; 92C2 CMPA #$08 ; 8 calls, then the next pose
        cmp #$08
        ; 92C4 BCS loc_92D3
        bcc loc_92D3
        ; 92C6 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 92C9 CMPA #$02 ; step 2 is the last pose, it stays
        cmp #$02
        ; 92CB BCC loc_92D3
        bcs loc_92D3
        ; 92CD INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 92D0 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
loc_92D3:
        ; 92D3 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; 92D6 LDA <$18,X ; pose of this step
        ldy #24
        lda (rX),y
        ; 92D9 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; 92DB ORB <<3,X
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; 92DD STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; 92DF TST <$18,X ; result not used
        ldy #24
        lda (rX),y
        ; 92E2 JSR hold_check_break_free ; decides about the next call only, the carry is not used
        jsr hold_check_break_free
        ; 92E5 BRA loc_92E8
        jmp loc_92E8

; Victim breaks free: two poses of 3 calls, then both are in state 0. In: X holder, +$18 and +$19 cleared by hold_check_break_free
player_hold_breaks_free:
        ; 933B PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 933D LDY #break_free_poses
        ldx #<(break_free_poses)
        stx z:rY
        ldx #>(break_free_poses)
        stx z:rY+1
        ; 9341 LDU <$2D,X ; U = victim
        ldy #45
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 9344 LDA <<1,U ; row = victim type - 2, 4 bytes per row
        ldy #1
        lda (rU),y
        ; 9346 SUBA #$02 ; only types 2 and 3 can get here: type 6 would read behind the table ($93DC), but cannot be grabbed
        sec
        sbc #$02
        ; 9348 LSLA
        asl a
        ; 9349 LSLA
        asl a
        ; 934A LEAY A,Y
        clx
        tay
        bpl L739_
        dex
L739_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 934C INC <$19,X ; calls in this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; 934F LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9352 LDB <$19,X
        ldy #25
        lda (rX),y
        sta z:rB
        ; 9355 CMPB #$03 ; 3 calls per pose
        ldx z:rB
        cpx #$03
        rol a
        eor #1
        ror a
        ; 9357 BCS loc_938F
        bcs loc_938F
        ; 9359 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 935C LDA <$18,X
        ldy #24
        lda (rX),y
        ; 935F CMPA #$02 ; two poses shown: free
        cmp #$02
        ; 9361 BCS loc_938C
        bcc loc_938C
        ; 9363 JSR hold_separate_pair ; the holder steps back 16 pixels
        jsr hold_separate_pair
        ; 9366 LDA #$00 ; victim and holder to state 0
        lda #$00
        ; 9368 STA <$1B,U ; victim and holder to state 0
        ldy #27
        sta (rU),y
        ; 936B STA <$1B,X
        ldy #27
        sta (rX),y
        ; 936E LDA #$07 ; pose 7 has no effect, $7F is written six bytes later
        lda #$07
        ; 9370 ORA <<3,X ; pose 7, overwritten by $7F at $9378
        ldy #3
        ora (rX),y
        ; 9372 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9374 LDA #$7F ; both invisible for one call
        lda #$7F
        ; 9376 STA <<2,U
        ldy #2
        sta (rU),y
        ; 9378 STA <<2,X
        ldy #2
        sta (rX),y
        ; 937A LDA <$16,X ; clear the hold bits of both
        ldy #22
        lda (rX),y
        ; 937D ANDA #$F9
        and #$F9
        ; 937F STA <$16,X
        ldy #22
        sta (rX),y
        ; 9382 LDA <$16,U
        ldy #22
        lda (rU),y
        ; 9385 ANDA #$F9
        and #$F9
        ; 9387 STA <$16,U
        ldy #22
        sta (rU),y
        ; 938A BRA loc_9398
        bra loc_9398
loc_938C:
        ; 938C CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        clc
loc_938F:
        ; 938F LDA <$18,X ; current pose
        ldy #24
        lda (rX),y
        ; 9392 LDA A,Y
        tay
        lda (rY),y
        ; 9394 ORA <<3,X ; with the facing of the holder
        ldy #3
        ora (rX),y
        ; 9396 STA <<2,X
        ldy #2
        sta (rX),y
loc_9398:
        ; 9398 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
loc_92E8:
        ; 92E8 LDA <$45,X ; stick direction 0-8
        ldy #69
        lda (rX),y
        ; 92EB LDY #stick_facing_tbl
        ldx #<(stick_facing_tbl)
        stx z:rY
        ldx #>(stick_facing_tbl)
        stx z:rY+1
        ; 92EF LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 92F1 CMPB #$FF ; $FF: only right and left count
        ldx z:rB
        cpx #$FF
        ; 92F3 BEQ player_hold_buttons
        beq player_hold_buttons
        ; 92F5 CMPB <<3,X ; toward the victim: go on holding
        tax
        lda z:rB
        ldy #3
        cmp (rX),y
        sax
        ; 92F7 BEQ player_hold_buttons
        beq player_hold_buttons
        ; 92F9 JSR hold_separate_pair ; step back 16 pixels; the victim is in state $0C and stays where it is
        jsr hold_separate_pair
        ; 92FC LDA #$00 ; both to state 0, not initialised
        lda #$00
        ; 92FE STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9301 LDY <$2D,X
        tax
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        sax
        ; 9305 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; 9308 LDA #$7F ; both invisible for one call, state 0 sets the real pose
        lda #$7F
        ; 930A STA <<2,X
        ldy #2
        sta (rX),y
        ; 930C STA <<2,Y
        ldy #2
        sta (rY),y
        ; 930E LDA <$16,X
        ldy #22
        lda (rX),y
        ; 9311 ANDA #$F9 ; clear b2 and b1 of +$16, the hold bits
        and #$F9
        ; 9313 STA <$16,X
        ldy #22
        sta (rX),y
        ; 9316 RTS
        rts
player_hold_buttons:
        ; 9317 LDB <$43,X ; buttons as they are held down, not new presses
        tax
        ldy #67
        lda (rX),y
        sta z:rB
        sax
        ; 931A BITB #$60 ; button 2 or 3: throw
        tax
        lda z:rB
        and #$60
        sax
        ; 931C BEQ loc_9327
        beq loc_9327
        ; 931E LDA #$00 ; +$1D = attack variant
        lda #$00
        ; 9320 STA <$1D,X
        ldy #29
        sta (rX),y
        ; 9323 LDA #$14 ; attack $14 = attack_hold_throw
        lda #$14
        ; 9325 BRA loc_9332
        bra loc_9332
loc_9327:
        ; 9327 BITB #$10 ; button 1: knee
        tax
        lda z:rB
        and #$10
        sax
        ; 9329 BEQ loc_933A
        beq loc_933A
        ; 932B LDA #$00
        lda #$00
        ; 932D STA <$1D,X
        ldy #29
        sta (rX),y
        ; 9330 LDA #$15 ; attack $15 = attack_hold_hit
        lda #$15
loc_9332:
        ; 9332 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 9335 LDA #$08 ; state 8 = attack out of a hold, same handler as state 7
        lda #$08
        ; 9337 STA <$1B,X
        ldy #27
        sta (rX),y
loc_933A:
        ; 933A RTS
        rol a
        eor #1
        ror a
        rts

; Strong victims break free at once: type 2, 3 or 6 with energy of 8 or more. In: X holder.
; Out: b4 of the holder's +$15 set, step and timer cleared, carry set; else carry clear
hold_check_break_free:
        ; 939A LDY <$2D,X ; victim
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 939E LDA <<1,Y
        ldy #1
        lda (rY),y
        ; 93A0 CMPA #$02 ; type 2 = the enemy that shoots
        cmp #$02
        ; 93A2 BEQ loc_93AC
        beq loc_93AC
        ; 93A4 CMPA #$03 ; type 3 = the enemy with the poses and attacks of a player
        cmp #$03
        ; 93A6 BEQ loc_93AC
        beq loc_93AC
        ; 93A8 CMPA #$06 ; type 6 is never held, no reaction list of a grab names it (b0:7024)
        cmp #$06
        ; 93AA BNE loc_93C9
        bne loc_93C9
loc_93AC:
        ; 93AC LDA <$1F,Y ; energy of the victim
        ldy #31
        lda (rY),y
        ; 93AF CMPA #$08 ; below 8: too weak
        cmp #$08
        ; 93B1 BCS loc_93C9
        bcc loc_93C9
        ; 93B3 LDA <$15,X ; b4 of +$15 = breaking free from the next call on
        ldy #21
        lda (rX),y
        ; 93B6 ORA #$10
        ora #$10
        ; 93B8 STA <$15,X
        ldy #21
        sta (rX),y
        ; 93BB CLR <$19,X ; timer and step for the break free poses
        ldy #25
        cla
        sta (rX),y
        ; 93BE CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        ; 93C1 LDA #$03 ; +$1A = 3, not read in this state
        lda #$03
        ; 93C3 STA <$1A,X
        ldy #26
        sta (rX),y
        ; 93C6 ORCC #$01 ; carry set = breaks free
        sec
        ; 93C8 RTS
        rts
loc_93C9:
        ; 93C9 ANDCC #$FE ; carry clear = stays in the hold
        clc
        ; 93CB RTS
        rts

; Attack 0 (button 3): three punch poses of 3 calls, left and right hand in turn. In: X player, state 7 or $87.
; Button 3 pressed again during the last pose queues the next attack: another punch, or attack 7 if the opponent is dazed by then
attack_alternating:
        ; 9427 JSR player_check_dazed_target ; a dazed enemy closer than 8 pixels: state 7 with attack 7 from the next call on
        jsr far_s_player_check_dazed_target
        ; 942A JSR far_b5_nop_55a8 ; empty routine
        jsr far_s_far_b5_nop_55a8
        ; 942D LDY #attack_alternating_seq
        ldx #<(attack_alternating_seq)
        stx z:rY
        ldx #>(attack_alternating_seq)
        stx z:rY+1
        ; 9431 LDA <$15,X ; b2 of +$15 = which hand
        ldy #21
        lda (rX),y
        ; 9434 ANDA #$04
        and #$04
        ; 9436 BEQ loc_943A
        beq loc_943A
        ; 9438 LEAY <<6,Y ; second set
        tay
        clc
        lda z:rY
        adc #6
        sta z:rY
        bcc L740_
        inc z:rY+1
L740_:
        tya
loc_943A:
        ; 943A LDA <$1B,X
        ldy #27
        lda (rX),y
        ; 943D BMI loc_944D ; already running
        bmi loc_944D
        ; 943F JSR state_begin
        jsr state_begin
        ; 9442 LDA ,Y+ ; first pose of the set
        lda (rY)
        inc z:rY
        bne L741_
        inc z:rY+1
L741_:
        ; 9444 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9446 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9448 LDA ,Y ; calls it lasts
        lda (rY)
        ; 944A STA <$19,X
        ldy #25
        sta (rX),y
        tax
loc_944D:
        ; 944D BEQ loc_946B ; remark: never taken, Z is clear on both ways in
        beq loc_946B
        ; 944F DEC <$19,X ; calls left in this pose
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9452 BNE loc_946B
        bne loc_946B
        ; 9454 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9457 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 945A CMPA #$03 ; steps 0-2 have poses
        cmp #$03
        ; 945C BCC loc_946B
        bcs loc_946B
        ; 945E LSLA  ; 2 bytes per step
        asl a
        ; 945F LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9461 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 9463 STB <<2,X ; pose with the facing
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9465 INCA
        inc a
        ; 9466 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; 9468 STB <$19,X ; calls of the new pose
        lda z:rB
        ldy #25
        sta (rX),y
loc_946B:
        ; 946B LDA <$18,X ; the queue is only open in step 2
        ldy #24
        lda (rX),y
        ; 946E CMPA #$02 ; steps 0 and 1: a press is ignored
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9470 BCS loc_94B4
        bcs loc_94B4
        ; 9472 CMPA #$03
        cmp #$03
        rol a
        eor #1
        ror a
        ; 9474 BCC loc_9484 ; step 3: the punch is over
        bcc loc_9484
        ; 9476 LDA <$40,X ; +$40 = newly pressed buttons, b2 = button 3
        ldy #64
        lda (rX),y
        ; 9479 BITA #$04
        bit #$04
        ; 947B BEQ loc_94B4
        beq loc_94B4
        ; 947D LDA #$01
        lda #$01
        ; 947F STA <$51,X ; remember the press
        ldy #81
        sta (rX),y
        ; 9482 BRA loc_94B4
        bra loc_94B4
loc_9484:
        ; 9484 LDA <$51,X ; +$51 = a press was remembered
        ldy #81
        lda (rX),y
        ; 9487 BEQ loc_94A4
        beq loc_94A4
        ; 9489 LDY <$3C,X ; nearest enemy; it may be 0 (nobody near), then this reads zero page $1B
        ldy #60
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 948D LDA <$1B,Y ; its state
        ldy #27
        lda (rY),y
        ; 9490 ANDA #$3F
        and #$3F
        ; 9492 CMPA #$03 ; state 3 = dazed
        cmp #$03
        ; 9494 BNE loc_94A0
        bne loc_94A0
        ; 9496 LDA #$07 ; then go on with attack 7
        lda #$07
        ; 9498 STA <$1E,X
        ldy #30
        sta (rX),y
        ; 949B LDA #$00 ; attack variant 0
        lda #$00
        ; 949D STA <$1D,X
        ldy #29
        sta (rX),y
loc_94A0:
        ; 94A0 LDA #$07 ; state 7 without b7: starts the next attack at once
        lda #$07
        ; 94A2 BRA loc_94A6
        bra loc_94A6
loc_94A4:
        ; 94A4 LDA #$00 ; no press: stand
        lda #$00
loc_94A6:
        ; 94A6 STA <$1B,X
        ldy #27
        sta (rX),y
        ; 94A9 CLR <$51,X ; queue empty
        ldy #81
        cla
        sta (rX),y
        clc
        ; 94AC LDA <$15,X
        ldy #21
        lda (rX),y
        ; 94AF EORA #$04 ; other hand next time; the attacker's b2 also picks the recoil pose of the victim (b0:6C28)
        eor #$04
        ; 94B1 STA <$15,X
        ldy #21
        sta (rX),y
loc_94B4:
        ; 94B4 RTS
        rts

; Attack 1 (button 1): kick, poses $1E and $1F of 5 calls each. In: X player, also enemy type 3.
attack_strike_1e:
        ; 94CB LDY #attack_strike_1e_seq
        ldx #<(attack_strike_1e_seq)
        stx z:rY
        ldx #>(attack_strike_1e_seq)
        stx z:rY+1
        ; 94CF LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 94D2 BMI loc_94E2
        bmi loc_94E2
        ; 94D4 JSR state_begin ; first call: clears step and timer
        jsr state_begin
        ; 94D7 LDA ,Y+ ; first pose
        lda (rY)
        inc z:rY
        bne L742_
        inc z:rY+1
L742_:
        ; 94D9 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 94DB STA <<2,X
        ldy #2
        sta (rX),y
        ; 94DD LDA ,Y ; calls it lasts
        lda (rY)
        ; 94DF STA <$19,X
        ldy #25
        sta (rX),y
loc_94E2:
        ; 94E2 DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 94E5 BNE loc_9505
        bne loc_9505
        ; 94E7 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 94EA LDA <$18,X
        ldy #24
        lda (rX),y
        ; 94ED CMPA #$02 ; two poses
        cmp #$02
        rol a
        eor #1
        ror a
        ; 94EF BCC loc_9500
        bcc loc_9500
        ; 94F1 LSLA  ; 2 bytes per step
        asl a
        ; 94F2 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 94F4 ORB <<3,X ; with the facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 94F6 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 94F8 INCA
        inc a
        ; 94F9 LDB A,Y ; calls of the new pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 94FB STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 94FE BRA loc_9505
        bra loc_9505
loc_9500:
        ; 9500 LDA #$00 ; kick over: state 0, the pose stays until state 0 sets its own
        lda #$00
        ; 9502 STA <$1B,X
        ldy #27
        sta (rX),y
loc_9505:
        ; 9505 RTS
        rts

; Attack 2 (button 2): jump. 4 calls crouching, then ballistic flight until land_check finds the ground. In: X player.
; Button 1 (left) or 3 (right) in the air turns it into a jump kick, against the direction of flight neither counts.
; +$18: b7 crouching, b6 kick pressed, b1-b0 index of the pose
attack_jump:
        ; 950A LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 950D BMI loc_951C
        bmi loc_951C
        ; 950F JSR state_begin
        jsr state_begin
        ; 9512 LDA #$04 ; 4 calls crouching
        lda #$04
        ; 9514 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9517 LDA #$80 ; b7 of +$18 = still crouching
        lda #$80
        ; 9519 STA <$18,X
        ldy #24
        sta (rX),y
loc_951C:
        ; 951C LDA <$18,X
        ldy #24
        lda (rX),y
        ; 951F BPL loc_9554 ; in the air already
        bpl loc_9554
        ; 9521 DEC <$19,X
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9524 LBNE attack_jump_show ; still crouching: only show the pose
        beq *+5
        jmp attack_jump_show
        ; 9528 LDA <$18,X ; take off
        ldy #24
        lda (rX),y
        ; 952B ANDA #$7F
        and #$7F
        ; 952D STA <$18,X
        ldy #24
        sta (rX),y
        ; 9530 LDA #$0B ; entry $0B: height speed 9.94, side speed 2.0, gravity 1.0 pixels per call
        lda #$0B
        ; 9532 JSR far_ballistic_start_fed1
        jsr ballistic_start
        ; 9535 LDA <<3,X ; facing
        ldy #3
        lda (rX),y
        ; 9537 BPL loc_953C ; the table is made for the right side
        bpl loc_953C
        ; 9539 JSR far_speed_x_negate_fec2 ; facing left: negate the X speed
        jsr speed_x_negate
loc_953C:
        ; 953C LDA <$45,X ; stick direction at take-off
        ldy #69
        lda (rX),y
        ; 953F CMPA #$01 ; BUG: only 0 is below 1, so direction 1 (up) jumps sideways; attack_buttons tests 0, 1 and 5
        cmp #$01
        ; 9541 BCS loc_9547
        bcc loc_9547
        ; 9543 CMPA #$05 ; 5 = down: straight up
        cmp #$05
        ; 9545 BNE loc_954C
        bne loc_954C
loc_9547:
        ; 9547 LDD #$0000 ; straight up: no side speed
        stz z:rB
        lda #$00
        ; 954A STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_954C:
        ; 954C LDA <$15,X
        ldy #21
        lda (rX),y
        ; 954F ORA #$40 ; b6 of +$15 = airborne
        ora #$40
        ; 9551 STA <$15,X
        ldy #21
        sta (rX),y
loc_9554:
        ; 9554 JSR move_with_map ; fly, with map collision
        jsr far_s_move_with_map
        ; 9557 LDA <$43,X ; buttons 1 and 3, held down
        ldy #67
        lda (rX),y
        ; 955A ANDA #$50 ; neither: no kick
        and #$50
        ; 955C BEQ loc_9588
        beq loc_9588
        ; 955E LDD <<$0F,X ; X speed
        ldy #16
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        tax
        bne L743_
        ldx z:rB
        beq L743_
        ldx #1
L743_:
        ; 9560 BEQ attack_jump_kick_turn ; straight jump: both sides allowed
        beq attack_jump_kick_turn
        ; 9562 BPL loc_956D ; flying right: only button 3
        bpl loc_956D
        ; 9564 LDA <$43,X ; flying left: only button 1
        ldy #67
        lda (rX),y
        ; 9567 ANDA #$10
        and #$10
        ; 9569 BEQ loc_9588
        beq loc_9588
        ; 956B BRA attack_jump_kick_turn
        bra attack_jump_kick_turn
loc_956D:
        ; 956D LDA <$43,X ; flying right
        ldy #67
        lda (rX),y
        ; 9570 ANDA #$40 ; button 3
        and #$40
        ; 9572 BEQ loc_9588
        beq loc_9588
attack_jump_kick_turn:
        ; 9574 LDA <$43,X ; button 1 kicks to the left, button 3 to the right
        ldy #67
        lda (rX),y
        ; 9577 CLRB
        stz z:rB
        clc
        ; 9578 ANDA #$10
        and #$10
        ; 957A BEQ loc_957E
        beq loc_957E
        ; 957C LDB #$80 ; left
        ldx #$80
        stx z:rB
loc_957E:
        ; 957E STB <<3,X ; look that way
        lda z:rB
        ldy #3
        sta (rX),y
        ; 9580 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9583 ORA #$40 ; b6 of +$18 = kick
        ora #$40
        ; 9585 STA <$18,X
        ldy #24
        sta (rX),y
loc_9588:
        ; 9588 LDA <$18,X ; choose the pose index 1-3
        ldy #24
        lda (rX),y
        ; 958B ANDA #$FC
        and #$FC
        ; 958D ORA #$03 ; 3 = pose $19, the kick
        ora #$03
        ; 958F STA <$18,X
        ldy #24
        sta (rX),y
        ; 9592 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9595 ANDA #$40 ; no kick pressed: 2
        and #$40
        ; 9597 BEQ loc_95A3
        beq loc_95A3
        ; 9599 LDA <$11,X ; high byte of the height speed
        ldy #17
        lda (rX),y
        ; 959C BPL loc_959F ; absolute value
        bpl loc_959F
        ; 959E NEGA
        eor #$FF
        inc a
loc_959F:
        ; 959F CMPA #$08 ; the kick shows only below 8 pixels per call, so not in the first two and the last calls
        cmp #$08
        rol a
        eor #1
        ror a
        ; 95A1 BCS attack_jump_show
        bcs attack_jump_show
loc_95A3:
        ; 95A3 DEC <$18,X ; index 2
        ldy #24
        lda (rX),y
        dec a
        sta (rX),y
        ; 95A6 LDA <$11,X
        ldy #17
        lda (rX),y
        ; 95A9 BMI attack_jump_show ; falling: stays 2
        bmi attack_jump_show
        ; 95AB NEGA  ; remark: negates a positive speed, probably meant for the falling half
        eor #$FF
        inc a
        ; 95AC CMPA #$08
        cmp #$08
        rol a
        eor #1
        ror a
        ; 95AE BCS attack_jump_show
        bcs attack_jump_show
        ; 95B0 DEC <$18,X ; index 1; no difference, 1 and 2 are the same pose
        ldy #24
        lda (rX),y
        dec a
        sta (rX),y
attack_jump_show:
        ; 95B3 LDA <$18,X ; index of the pose; 0 while crouching
        ldy #24
        lda (rX),y
        ; 95B6 ANDA #$0F
        and #$0F
        ; 95B8 LDY #attack_jump_poses
        ldx #<(attack_jump_poses)
        stx z:rY
        ldx #>(attack_jump_poses)
        stx z:rY+1
        ; 95BC LDA A,Y
        tay
        lda (rY),y
        ; 95BE ORA <<3,X ; with the facing
        ldy #3
        ora (rX),y
        ; 95C0 STA <<2,X
        ldy #2
        sta (rX),y
        ; 95C2 JSR land_check ; state 0 when the feet touch the ground
        jsr land_check
        ; 95C5 RTS
        rts

; Attack 3, two poses. Never executed: no table gives a player attack 3, and none gives enemy type 3 its attacks 5 and 6
attack_strike_36:
        ; 95CB LDY #attack_strike_36_seq ; two pairs pose, calls: the same code as attack_strike_1e
        ldx #<(attack_strike_36_seq)
        stx z:rY
        ldx #>(attack_strike_36_seq)
        stx z:rY+1
        ; 95CF LDA <$1B,X
        ldy #27
        lda (rX),y
        ; 95D2 BMI loc_95E2
        bmi loc_95E2
        ; 95D4 JSR state_begin ; first call
        jsr state_begin
        ; 95D7 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L744_
        inc z:rY+1
L744_:
        ; 95D9 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 95DB STA <<2,X
        ldy #2
        sta (rX),y
        ; 95DD LDA ,Y ; calls of the first pose
        lda (rY)
        ; 95DF STA <$19,X
        ldy #25
        sta (rX),y
loc_95E2:
        ; 95E2 DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 95E5 BNE loc_9605
        bne loc_9605
        ; 95E7 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 95EA LDA <$18,X
        ldy #24
        lda (rX),y
        ; 95ED CMPA #$02 ; two poses
        cmp #$02
        rol a
        eor #1
        ror a
        ; 95EF BCC loc_9600
        bcc loc_9600
        ; 95F1 LSLA  ; 2 bytes per step
        asl a
        ; 95F2 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 95F4 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 95F6 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 95F8 INCA
        inc a
        ; 95F9 LDB A,Y ; calls of the new pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 95FB STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 95FE BRA loc_9605
        bra loc_9605
loc_9600:
        ; 9600 LDA #$00 ; over: state 0
        lda #$00
        ; 9602 STA <$1B,X
        ldy #27
        sta (rX),y
loc_9605:
        ; 9605 RTS
        rts

; Attack 5 (buttons 2 + 3): blow with poses $1C and $1D, 5 and 9 calls. In: X object, also types 3 and 10.
attack_strike_1c:
        ; 960B LDY #attack_strike_1c_seq
        ldx #<(attack_strike_1c_seq)
        stx z:rY
        ldx #>(attack_strike_1c_seq)
        stx z:rY+1
        ; 960F LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9612 BMI loc_962D
        bmi loc_962D
        ; 9614 JSR state_begin ; first call
        jsr state_begin
        ; 9617 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L745_
        inc z:rY+1
L745_:
        ; 9619 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 961B STA <<2,X
        ldy #2
        sta (rX),y
        ; 961D LDA ,Y ; calls of the first pose
        lda (rY)
        ; 961F STA <$19,X
        ldy #25
        sta (rX),y
        ; 9622 LDA <<1,X ; enemies are silent here
        ldy #1
        lda (rX),y
        ; 9624 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9626 BCC loc_962D
        bcc loc_962D
        ; 9628 LDA #$86 ; sound $86 for a player only
        lda #$86
        ; 962A JSR far_sound_play
        jsr sound_play
loc_962D:
        ; 962D DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 9630 BNE loc_9650
        bne loc_9650
        ; 9632 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9635 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9638 CMPA #$02 ; two poses
        cmp #$02
        rol a
        eor #1
        ror a
        ; 963A BCC loc_964B
        bcc loc_964B
        ; 963C LSLA  ; 2 bytes per step
        asl a
        ; 963D LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 963F ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 9641 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9643 INCA
        inc a
        ; 9644 LDB A,Y ; calls of the new pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9646 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 9649 BRA loc_9650
        bra loc_9650
loc_964B:
        ; 964B LDA #$00 ; over: state 0
        lda #$00
        ; 964D STA <$1B,X
        ldy #27
        sta (rX),y
loc_9650:
        ; 9650 RTS
        rts

; Attack 6 (buttons 1 + 2): jump kick straight up that turns round in the air. In: X player, also enemy type 3.
; A player gets sound $86. The flight lasts about 17 calls on level ground, the five poses 22 calls.
attack_jump_turn:
        ; 9655 LDY #attack_jump_turn_seq
        ldx #<(attack_jump_turn_seq)
        stx z:rY
        ldx #>(attack_jump_turn_seq)
        stx z:rY+1
        ; 9659 LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 965C BMI loc_968C
        bmi loc_968C
        ; 965E JSR state_begin ; first call
        jsr state_begin
        ; 9661 LDA ,Y+ ; first pose: crouch
        lda (rY)
        inc z:rY
        bne L746_
        inc z:rY+1
L746_:
        ; 9663 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9665 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9667 LDA ,Y ; calls of the first pose
        lda (rY)
        ; 9669 STA <$19,X
        ldy #25
        sta (rX),y
        ; 966C LDA ,X ; motion flags
        lda (rX)
        ; 966E ANDA #$F0 ; motion mode 2 = ballistic
        and #$F0
        ; 9670 ORA #$02
        ora #$02
        ; 9672 STA ,X
        sta (rX)
        ; 9674 LDA <$15,X ; b6 of +$15 = airborne
        ldy #21
        lda (rX),y
        ; 9677 ORA #$40
        ora #$40
        ; 9679 STA <$15,X
        ldy #21
        sta (rX),y
        ; 967C LDA #$0C ; entry $0C: height speed 7.0, no side speed, gravity 0.875 pixels per call
        lda #$0C
        ; 967E JSR far_ballistic_start_fed1
        jsr ballistic_start
        ; 9681 LDA <<1,X ; enemies are silent here
        ldy #1
        lda (rX),y
        ; 9683 CMPA #$02
        cmp #$02
        ; 9685 BCC loc_968C
        bcs loc_968C
        ; 9687 LDA #$86
        lda #$86
        ; 9689 JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
loc_968C:
        ; 968C DEC <$19,X ; calls left in this pose
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 968F BNE loc_96B5
        bne loc_96B5
        ; 9691 LDA <$18,X ; step
        ldy #24
        lda (rX),y
        ; 9694 CMPA #$05 ; BUG: the last step is 4. After 22 calls in the air (a kick that ends lower) step 5 reads the pair behind the table
        cmp #$05
        ; 9696 BCC loc_96A8
        bcs loc_96A8
        ; 9698 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 969B LDA <$18,X
        ldy #24
        lda (rX),y
        ; 969E CMPA #$04 ; step 4: the second kick, to the other side
        cmp #$04
        ; 96A0 BNE loc_96A8
        bne loc_96A8
        ; 96A2 LDB <<3,X ; turn round
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; 96A4 EORB #$80
        tax
        lda z:rB
        eor #$80
        sta z:rB
        sax
        ; 96A6 STB <<3,X
        tax
        lda z:rB
        ldy #3
        sta (rX),y
        sax
loc_96A8:
        ; 96A8 LSLA  ; 2 bytes per step; step 5 gives pose $10 for $8E calls, the opcode at $96C6
        asl a
        ; 96A9 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 96AB ORB <<3,X ; with the facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 96AD STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 96AF INCA
        inc a
        ; 96B0 LDB A,Y ; calls of the new pose
        tay
        lda (rY),y
        sta z:rB
        ; 96B2 STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
loc_96B5:
        ; 96B5 JSR move_with_map ; fly, with map collision
        jsr far_s_move_with_map
        ; 96B8 JSR land_check ; state 0 when the feet touch the ground
        jsr land_check
        ; 96BB RTS
        rts

; Attack 7 (button 3 at a dazed opponent): poses $2C-$2E, 8 calls. Also started by attack 0, and used by enemy type 3. In: X object.
attack_strike_2c:
        ; 96C6 LDY #attack_strike_2c_seq
        ldx #<(attack_strike_2c_seq)
        stx z:rY
        ldx #>(attack_strike_2c_seq)
        stx z:rY+1
        ; 96CA LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 96CD BMI loc_96DD
        bmi loc_96DD
        ; 96CF JSR state_begin ; first call
        jsr state_begin
        ; 96D2 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L747_
        inc z:rY+1
L747_:
        ; 96D4 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 96D6 STA <<2,X
        ldy #2
        sta (rX),y
        ; 96D8 LDA ,Y ; calls of the first pose
        lda (rY)
        ; 96DA STA <$19,X
        ldy #25
        sta (rX),y
loc_96DD:
        ; 96DD DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 96E0 BNE loc_9700
        bne loc_9700
        ; 96E2 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 96E5 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 96E8 CMPA #$03 ; three poses
        cmp #$03
        rol a
        eor #1
        ror a
        ; 96EA BCC loc_96FB
        bcc loc_96FB
        ; 96EC LSLA  ; 2 bytes per step
        asl a
        ; 96ED LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 96EF ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 96F1 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 96F3 INCA
        inc a
        ; 96F4 LDB A,Y ; calls of the new pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 96F6 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 96F9 BRA loc_9700
        bra loc_9700
loc_96FB:
        ; 96FB LDA #$00 ; over: state 0
        lda #$00
        ; 96FD STA <$1B,X
        ldy #27
        sta (rX),y
loc_9700:
        ; 9700 RTS
        rts

; Attack 8 (button 1 at a dazed opponent): six poses of 3 calls while the body turns, ends facing the other way. In: X object.
; Also entry 7 of enemy type 3, which none of its attack tables chooses
attack_strike_turn:
        ; 9707 LDY #attack_strike_turn_seq
        ldx #<(attack_strike_turn_seq)
        stx z:rY
        ldx #>(attack_strike_turn_seq)
        stx z:rY+1
        ; 970B LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 970E BMI loc_971E
        bmi loc_971E
        ; 9710 JSR state_begin ; first call
        jsr state_begin
        ; 9713 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L748_
        inc z:rY+1
L748_:
        ; 9715 EORA <<3,X ; EOR: the last entry of the table turns the picture round
        ldy #3
        eor (rX),y
        ; 9717 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9719 LDA ,Y ; calls of the first pose
        lda (rY)
        ; 971B STA <$19,X
        ldy #25
        sta (rX),y
loc_971E:
        ; 971E DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 9721 BNE loc_9747
        bne loc_9747
        ; 9723 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9726 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9729 CMPA #$06 ; six poses
        cmp #$06
        rol a
        eor #1
        ror a
        ; 972B BCC loc_973C
        bcc loc_973C
        ; 972D LSLA  ; 2 bytes per step
        asl a
        ; 972E LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9730 EORB <<3,X
        tax
        lda z:rB
        ldy #3
        eor (rX),y
        sta z:rB
        sax
        ; 9732 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9734 INCA
        inc a
        ; 9735 LDB A,Y ; calls of the new pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9737 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 973A BRA loc_9747
        bra loc_9747
loc_973C:
        ; 973C LDA #$00 ; over: state 0
        lda #$00
        ; 973E STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9741 LDA <<3,X
        ldy #3
        lda (rX),y
        ; 9743 EORA #$80 ; now the facing follows the picture
        eor #$80
        ; 9745 STA <<3,X
        ldy #3
        sta (rX),y
loc_9747:
        ; 9747 RTS
        rts

; Attack 9 (button 1 at a lying item): poses $20 and $21, 2 calls each; a heavy item (kind 0, 3, 4) starts to roll away. In: X object.
; b5:6764 starts it again on every call while button 1 is held at the item, so the kick ends only after the button is released
attack_kick_item:
        ; 9754 LDY #attack_kick_item_poses
        ldx #<(attack_kick_item_poses)
        stx z:rY
        ldx #>(attack_kick_item_poses)
        stx z:rY+1
        ; 9758 LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 975B BMI loc_976B
        bmi loc_976B
        ; 975D JSR state_begin ; first call
        jsr state_begin
        ; 9760 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L749_
        inc z:rY+1
L749_:
        ; 9762 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9764 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9766 LDA #$02 ; 2 calls per pose
        lda #$02
        ; 9768 STA <$19,X
        ldy #25
        sta (rX),y
loc_976B:
        ; 976B DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 976E BNE loc_97BB
        beq *+5
        jmp loc_97BB
        ; 9770 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9773 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9776 CMPA #$02 ; two poses
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9778 BCC loc_97B6
        bcs *+5
        jmp loc_97B6
        ; 977A CMPA #$01 ; always true here
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 977C BNE loc_97A9
        bne loc_97A9
        ; 977E PSHS U,Y,X,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; 9780 LDA <$34,X ; b7 of +$34 = touches the item at +$35
        ldy #52
        lda (rX),y
        ; 9783 BPL loc_97A7 ; not at an item (any more)
        bpl loc_97A7
        ; 9785 LDU <$35,X ; U = the item
        ldy #53
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 9788 LDA <$1B,U ; its state
        ldy #27
        lda (rU),y
        ; 978B ANDA #$3F
        and #$3F
        ; 978D CMPA #$05 ; state 5 = lying still
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 978F BNE loc_97A7
        bne loc_97A7
        ; 9791 LDA <$17,U ; kind of the item
        ldy #23
        lda (rU),y
        ; 9794 LDY #item_kickable_tbl
        ldx #<(item_kickable_tbl)
        stx z:rY
        ldx #>(item_kickable_tbl)
        stx z:rY+1
        ; 9798 LDA A,Y ; by kind
        tay
        lda (rY),y
        ; 979A BNE loc_97A7 ; cannot be kicked
        bne loc_97A7
        ; 979C LDA #$40 ; heading $40 = right, $C0 = left
        lda #$40
        ; 979E ORA <<3,X
        ldy #3
        ora (rX),y
        ; 97A0 STA <<$0D,U
        ldy #13
        sta (rU),y
        ; 97A2 LDA #$13 ; item state $13 = rolls along the heading with speed $30
        lda #$13
        ; 97A4 STA <$1B,U
        ldy #27
        sta (rU),y
loc_97A7:
        ; 97A7 PULS A,B,X,Y,U
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
loc_97A9:
        ; 97A9 LDB A,Y ; second pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 97AB ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 97AD STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 97AF LDB #$02 ; 2 calls
        ldx #$02
        stx z:rB
        ; 97B1 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 97B4 BRA loc_97BB
        bra loc_97BB
loc_97B6:
        ; 97B6 LDA #$00 ; over: state 0
        lda #$00
        ; 97B8 STA <$1B,X
        ldy #27
        sta (rX),y
loc_97BB:
        ; 97BB RTS
        rts

; Attack $0B (double tap to the side): poses $1A and $1B, 5 and 8 calls. Also attacks 8 and $10 of enemy type 3. In: X object.
attack_strike_1a:
        ; 97CD LDY #attack_strike_1a_seq
        ldx #<(attack_strike_1a_seq)
        stx z:rY
        ldx #>(attack_strike_1a_seq)
        stx z:rY+1
        ; 97D1 LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 97D4 BMI loc_97E4
        bmi loc_97E4
        ; 97D6 JSR state_begin ; first call
        jsr state_begin
        ; 97D9 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L750_
        inc z:rY+1
L750_:
        ; 97DB ORA <<3,X
        ldy #3
        ora (rX),y
        ; 97DD STA <<2,X
        ldy #2
        sta (rX),y
        ; 97DF LDA ,Y ; calls of the first pose
        lda (rY)
        ; 97E1 STA <$19,X
        ldy #25
        sta (rX),y
loc_97E4:
        ; 97E4 DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 97E7 BNE loc_9807
        bne loc_9807
        ; 97E9 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 97EC LDA <$18,X
        ldy #24
        lda (rX),y
        ; 97EF CMPA #$02 ; two poses
        cmp #$02
        rol a
        eor #1
        ror a
        ; 97F1 BCC loc_9802
        bcc loc_9802
        ; 97F3 LSLA  ; 2 bytes per step
        asl a
        ; 97F4 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 97F6 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 97F8 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 97FA INCA
        inc a
        ; 97FB LDB A,Y ; calls of the new pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 97FD STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 9800 BRA loc_9807
        bra loc_9807
loc_9802:
        ; 9802 LDA #$00 ; over: state 0
        lda #$00
        ; 9804 STA <$1B,X
        ldy #27
        sta (rX),y
loc_9807:
        ; 9807 RTS
        rts

; Attack $0C: throw the carried knife or dynamite (weapon code 1, 4) forwards. 5 steps of 2 calls, the item leaves the hand at step 3.
; In: X object with the item at +$41, also enemy types 3, 8 and 9. target_side is set for enemies.
attack_throw_item:
        ; 980C LDY #attack_throw_item_poses
        ldx #<(attack_throw_item_poses)
        stx z:rY
        ldx #>(attack_throw_item_poses)
        stx z:rY+1
        ; 9810 LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9813 LBMI throw_run ; go on
        bmi throw_run
        ; 9817 JSR state_begin
        jsr state_begin
        ; 981A LDA <$21,X ; nothing in the hand any more: stop
        ldy #33
        lda (rX),y
        ; 981D LBEQ loc_98BD
        bne *+5
        jmp loc_98BD
        ; 9821 LDA <$34,X
        ldy #52
        lda (rX),y
        ; 9824 ORA #$10 ; b4 of +$34 = throwing; nobody reads it, and the callers clear it at the end of each call
        ora #$10
        ; 9826 STA <$34,X
        ldy #52
        sta (rX),y
        ; 9829 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 982B CMPA #$02 ; players keep their facing
        cmp #$02
        ; 982D BCS throw_begin
        bcc throw_begin
        ; 982F LDA target_side ; b0 = target is on the left
        lda a:target_side
        ; 9832 RORA
        ror a
        ; 9833 RORA
        ror a
        ; 9834 ANDA #$80 ; facing $80 = left
        and #$80
        ; 9836 STA <<3,X
        ldy #3
        sta (rX),y
throw_begin:
        ; 9838 LDA ,Y ; first pose
        lda (rY)
        ; 983A ORA <<3,X
        ldy #3
        ora (rX),y
        ; 983C STA <<2,X
        ldy #2
        sta (rX),y
        ; 983E LDA #$02 ; 2 calls
        lda #$02
        ; 9840 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9843 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9845 CMPA #$02 ; only enemies take longer
        cmp #$02
        ; 9847 BCS throw_run
        bcc throw_run
        ; 9849 LDA <$21,X
        ldy #33
        lda (rX),y
        ; 984C CMPA #$01 ; weapon code 1 = knife
        cmp #$01
        ; 984E BNE throw_run
        bne throw_run
        ; 9850 LDA #$06 ; an enemy shows the knife for 6 calls before it throws
        lda #$06
        ; 9852 STA <$19,X
        ldy #25
        sta (rX),y
throw_run:
        ; 9855 DEC <$19,X ; calls left in this pose
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9858 BNE loc_98D9
        beq *+5
        jmp loc_98D9
        ; 985A INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 985D LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9860 CMPA #$05 ; five steps
        cmp #$05
        ; 9862 BCC loc_98BD
        bcc *+5
        jmp loc_98BD
        ; 9864 CMPA #$03 ; step 3 = the arm is stretched
        cmp #$03
        ; 9866 BNE loc_9878
        bne loc_9878
        ; 9868 LDB <$21,X
        tax
        ldy #33
        lda (rX),y
        sta z:rB
        sax
        ; 986B CMPB #$01 ; only the knife makes a sound
        ldx z:rB
        cpx #$01
        ; 986D BNE loc_9878
        bne loc_9878
        ; 986F PSHS A ; keep the step, the sound call destroys A
        pha
        ; 9871 LDA #$8F ; sound $8F, knife only
        lda #$8F
        ; 9873 JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
        ; 9876 PULS A
        pla
loc_9878:
        ; 9878 CMPA #$03 ; other steps: only the pose
        cmp #$03
        ; 987A BNE loc_98B0
        bne loc_98B0
        ; 987C PSHS Y,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; 987E JSR item_release ; the item leaves the hand; returns Y = item in state 2 (thrown)
        rol a
        eor #1
        ror a
        jsr item_release
        ; 9881 LDA <$34,Y
        ldy #52
        lda (rY),y
        ; 9884 ANDA #$93 ; forget the last thrower
        and #$93
        ; 9886 STA <$34,Y
        ldy #52
        sta (rY),y
        ; 9889 LDB #$08 ; thrower: b3 = an enemy
        ldx #$08
        stx z:rB
        ; 988B LDA <<1,X
        ldy #1
        lda (rX),y
        ; 988D CMPA #$02 ; enemy
        cmp #$02
        ; 988F BCC loc_9898
        bcs loc_9898
        ; 9891 LDB #$44 ; b2 = a player, b6 = player 1
        ldx #$44
        stx z:rB
        ; 9893 TSTA
        tax
        ; 9894 BEQ loc_9898
        beq loc_9898
        ; 9896 LDB #$24 ; b5 = player 2
        ldx #$24
        stx z:rB
loc_9898:
        ; 9898 ORB <$34,Y
        lda z:rB
        ldy #52
        ora (rY),y
        sta z:rB
        ; 989B STB <$34,Y
        lda z:rB
        ldy #52
        sta (rY),y
        ; 989E LDA #$40 ; heading $40 = right, $C0 = left
        lda #$40
        ; 98A0 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 98A2 STA <<$0D,Y
        ldy #13
        sta (rY),y
        ; 98A4 LDA <$17,X ; enemy with an endless supply, b5 of +$17
        ldy #23
        lda (rX),y
        ; 98A7 BITA #$20 ; +$17 of a player is the stick timer, item_refill refuses types below 8
        bit #$20
        ; 98A9 BEQ loc_98AE
        beq loc_98AE
        ; 98AB JSR item_refill ; a new item of the same kind goes to the hand
        jsr item_refill
loc_98AE:
        ; 98AE PULS A,B,Y
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
loc_98B0:
        ; 98B0 LDB A,Y ; pose of the step
        tay
        lda (rY),y
        sta z:rB
        ; 98B2 ORB <<3,X
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; 98B4 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; 98B6 LDB #$02 ; 2 calls
        ldx #$02
        stx z:rB
        ; 98B8 STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; 98BB BRA loc_98D9
        bra loc_98D9
loc_98BD:
        ; 98BD LDA <$4B,X ; enemy: entrance number, 0 = already in the scene. Player: last score byte, always a multiple of $10, never 4 or 6
        ldy #75
        lda (rX),y
        ; 98C0 CMPA #$04 ; entrances 4 and 6
        cmp #$04
        ; 98C2 BEQ loc_98C8
        beq loc_98C8
        ; 98C4 CMPA #$06
        cmp #$06
        ; 98C6 BNE loc_98CC
        bne loc_98CC
loc_98C8:
        ; 98C8 LDA #$10 ; state $10 = the enemy stays at its entrance and may throw again
        lda #$10
        ; 98CA BRA loc_98CE
        bra loc_98CE
loc_98CC:
        ; 98CC LDA #$00 ; all others: state 0
        lda #$00
loc_98CE:
        ; 98CE STA <$1B,X
        ldy #27
        sta (rX),y
        ; 98D1 LDA <$34,X
        ldy #52
        lda (rX),y
        ; 98D4 ANDA #$EF ; no longer throwing
        and #$EF
        ; 98D6 STA <$34,X
        ldy #52
        sta (rX),y
loc_98D9:
        ; 98D9 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 98DB CMPA #$02 ; player only
        cmp #$02
        rol a
        eor #1
        ror a
        ; 98DD BCC loc_98E5
        bcc loc_98E5
        ; 98DF JSR player_check_dazed_target ; no effect: it only acts on attack 0
        jsr far_s_player_check_dazed_target
        ; 98E2 JSR far_b5_nop_55a8
        jsr far_s_far_b5_nop_55a8
loc_98E5:
        ; 98E5 RTS
        rts

; Attack $0D (buttons 2 + 3): turn round, then as attack $0C. Players only.
attack_throw_item_back:
        ; 98E6 LDY #attack_throw_item_poses
        ldx #<(attack_throw_item_poses)
        stx z:rY
        ldx #>(attack_throw_item_poses)
        stx z:rY+1
        ; 98EA LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 98ED LBMI throw_run
        bpl *+5
        jmp throw_run
        ; 98F1 LDA <$21,X ; nothing in the hand any more: stop
        ldy #33
        lda (rX),y
        ; 98F4 LBEQ loc_98BD
        beq loc_98BD
        ; 98F8 JSR state_begin
        jsr state_begin
        ; 98FB LDA <<3,X ; turn round
        ldy #3
        lda (rX),y
        ; 98FD EORA #$80
        eor #$80
        ; 98FF STA <<3,X
        ldy #3
        sta (rX),y
        ; 9901 JMP throw_begin ; no throwing mark here, see $9824
        jmp throw_begin

; Give the thrower a new item with the type and kind of item Y, in a free record. In: X enemy, Y item. Out: +$21 and +$41 set, or nothing done.
; Refused for an enemy without energy and for types below 8, so types 8 and up get one (types $22 and $23 included)
item_refill:
        ; 990A PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 990C LDA <$1F,X ; dead enemies get nothing
        ldy #31
        lda (rX),y
        ; 990F BEQ loc_993D
        beq loc_993D
        ; 9911 LDA <<1,X ; type
        ldy #1
        lda (rX),y
        ; 9913 CMPA #$08
        cmp #$08
        ; 9915 BCS loc_993D
        bcc loc_993D
        ; 9917 CLRB
        stz z:rB
        clc
        ; 9918 LDU #items ; look for a free item record
        ldx #<(items)
        stx z:rU
        ldx #>(items)
        stx z:rU+1
loc_991B:
        ; 991B LDA ,U
        lda (rU)
        ; 991D BPL loc_9929 ; b7 clear = free
        bpl loc_9929
        ; 991F LEAU <$21,U
        tay
        clc
        lda z:rU
        adc #33
        sta z:rU
        bcc L751_
        inc z:rU+1
L751_:
        tya
        ; 9922 INCB
        inc z:rB
        ; 9923 CMPB #$10 ; 16 records
        ldx z:rB
        cpx #$10
        rol a
        eor #1
        ror a
        ; 9925 BCS loc_991B
        bcs loc_991B
        ; 9927 BRA loc_993D ; never executed: needs all 16 item records in use at that moment
        bra loc_993D
loc_9929:
        ; 9929 LDA #$80 ; active
        lda #$80
        ; 992B STA ,U
        sta (rU)
        ; 992D STU <$41,X ; now the item of the enemy
        lda z:rU+1
        ldy #65
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; 9930 LDA <<1,Y ; type and kind as the old one
        ldy #1
        lda (rY),y
        ; 9932 STA <<1,U
        ldy #1
        sta (rU),y
        ; 9934 LDA <$17,Y
        ldy #23
        lda (rY),y
        ; 9937 STA <$17,U
        ldy #23
        sta (rU),y
        ; 993A JSR item_take ; mark it as carried; its position comes from the hand
        jsr item_take
loc_993D:
        ; 993D PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Let go of the carried item. In: X object with the item at +$41. Out: Y = item, in state 2; +$21 and +$41 cleared (bank 1 $5C32).
item_release:
        ; 993F JSR bank1_push ; select bank 1, keeps the old bank
        jsr far_s_bank1_push
        ; 9942 JSR v_drop_held_item
        jsr drop_held_item
        ; 9945 JSR bank1_pop
        jsr far_s_bank1_pop
        ; 9948 RTS
        rts

; Attack $10 (button 1 or 3 with a heavy item, code 3, 5, 6): hurl it, pose $52 for 8 calls. In: X object, also enemies.
attack_hurl_item:
        ; 99FE LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9A01 BMI hurl_run
        bpl *+5
        jmp hurl_run
hurl_begin:
        ; 9A03 JSR state_begin
        jsr state_begin
        ; 9A06 LDA <$21,X ; nothing in the hand any more: stop
        ldy #33
        lda (rX),y
        ; 9A09 BEQ loc_9A4E
        bne *+5
        jmp loc_9A4E
        ; 9A0B LDA #$52 ; pose $52; it cannot be hit by flying items (b5:67C0)
        lda #$52
        ; 9A0D ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9A0F STA <<2,X
        ldy #2
        sta (rX),y
        ; 9A11 LDA #$08 ; 8 calls
        lda #$08
        ; 9A13 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9A16 JSR item_release ; the item leaves the hand at once; returns Y = item
        jsr item_release
        ; 9A19 LDA <$34,Y
        ldy #52
        lda (rY),y
        ; 9A1C ANDA #$93 ; forget the last thrower
        and #$93
        ; 9A1E STA <$34,Y
        ldy #52
        sta (rY),y
        ; 9A21 LDB #$08 ; thrower: b3 = an enemy
        ldx #$08
        stx z:rB
        ; 9A23 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9A25 CMPA #$02
        cmp #$02
        ; 9A27 BCC loc_9A30
        bcs loc_9A30
        ; 9A29 LDB #$44 ; b2 = a player, b6 = player 1
        ldx #$44
        stx z:rB
        ; 9A2B TSTA
        tax
        ; 9A2C BEQ loc_9A30
        beq loc_9A30
        ; 9A2E LDB #$24 ; b5 = player 2
        ldx #$24
        stx z:rB
loc_9A30:
        ; 9A30 ORB <$34,Y
        lda z:rB
        ldy #52
        ora (rY),y
        sta z:rB
        ; 9A33 STB <$34,Y
        lda z:rB
        ldy #52
        sta (rY),y
        ; 9A36 LDY #hurl_sound_tbl ; sound by the type of the thrower
        ldx #<(hurl_sound_tbl)
        stx z:rY
        ldx #>(hurl_sound_tbl)
        stx z:rY+1
        ; 9A3A LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9A3C CMPA #$08 ; types 8 and up are silent
        cmp #$08
        rol a
        eor #1
        ror a
        ; 9A3E BCC hurl_run
        bcc hurl_run
        ; 9A40 LDA A,Y
        tay
        lda (rY),y
        ; 9A42 CMPA #$FF ; $FF = no sound
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9A44 BEQ hurl_run
        beq hurl_run
        ; 9A46 JSR far_sound_play
        jsr sound_play
hurl_run:
        ; 9A49 DEC <$19,X ; calls left
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 9A4C BNE loc_9A53
        bne loc_9A53
loc_9A4E:
        ; 9A4E LDA #$00 ; over: state 0
        lda #$00
        ; 9A50 STA <$1B,X
        ldy #27
        sta (rX),y
loc_9A53:
        ; 9A53 RTS
        rts

; Attack $11 (buttons 2 + 3 with a heavy item): turn round, then as attack $10. In: X player.
attack_hurl_item_back:
        ; 9A5C LDA <$1B,X ; state byte
        ldy #27
        lda (rX),y
        ; 9A5F BMI hurl_run
        bmi hurl_run
        ; 9A61 LDA <<3,X ; turn round
        ldy #3
        lda (rX),y
        ; 9A63 EORA #$80
        eor #$80
        ; 9A65 STA <<3,X
        ldy #3
        sta (rX),y
        ; 9A67 BRA hurl_begin
        jmp hurl_begin

; Attack $14 of a player, $11 of enemy type 3: throw the held victim over the shoulder. In: X holder, victim at +$2D.
; Steps 0 and 1: poses of 4 calls. Step 2: the victim is let go, 4 energy points, 50 points for a player. Step 3: last pose.
attack_hold_throw:
        ; 9A6A JSR hold_pairing ; B = pairing 0-5
        jsr hold_pairing
        ; 9A6D LDY #hold_throw_poses ; 3 poses per pairing
        ldx #<(hold_throw_poses)
        stx z:rY
        ldx #>(hold_throw_poses)
        stx z:rY+1
        ; 9A71 PSHS B
        ldx z:rB
        phx
        ; 9A73 LSLB
        asl z:rB
        ; 9A74 ADDB ,S ; 3 poses per pairing
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; 9A76 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L754_
        dex
L754_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; 9A78 PULS B
        plx
        stx z:rB
        ; 9A7A LDA <$1B,X ; state byte
        ldy #27
        lda (rX),y
        ; 9A7D BMI loc_9A8D
        bmi loc_9A8D
        ; 9A7F JSR state_begin ; first call
        jsr state_begin
        ; 9A82 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L755_
        inc z:rY+1
L755_:
        ; 9A84 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9A86 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9A88 LDA #$04 ; 4 calls per pose
        lda #$04
        ; 9A8A STA <$19,X
        ldy #25
        sta (rX),y
loc_9A8D:
        ; 9A8D DEC <$19,X ; calls left in this pose
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9A90 BNE loc_9AAE
        bne loc_9AAE
        ; 9A92 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9A95 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9A98 CMPA #$03 ; step 4 comes after 3
        cmp #$03
        ; 9A9A BCS loc_9AA3
        bcc loc_9AA3
        ; 9A9C LDA #$00 ; over: state 0
        lda #$00
        ; 9A9E STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9AA1 BRA loc_9AF6
        jmp loc_9AF6
loc_9AA3:
        ; 9AA3 LDB A,Y ; pose of the step
        tay
        lda (rY),y
        sta z:rB
        ; 9AA5 ORB <<3,X
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; 9AA7 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; 9AA9 LDB #$04
        ldx #$04
        stx z:rB
        ; 9AAB STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
loc_9AAE:
        ; 9AAE LDA <$18,X ; step 2 lasts only this moment
        ldy #24
        lda (rX),y
        ; 9AB1 CMPA #$02
        cmp #$02
        ; 9AB3 BNE loc_9AF6 ; no: nothing more to do
        beq *+5
        jmp loc_9AF6
        ; 9AB5 LDD #$0010 ; the victim appears 16 pixels behind the thrower
        ldx #$10
        stx z:rB
        lda #$00
        ; 9AB8 TST <<3,X
        ldy #3
        tax
        lda (rX),y
        sax
        ; 9ABA BMI loc_9ABF ; facing left: behind is at the right
        bmi loc_9ABF
        ; 9ABC LDD #$FFF0 ; facing right: 16 pixels to the left
        ldx #$F0
        stx z:rB
        lda #$FF
loc_9ABF:
        ; 9ABF INC <$18,X ; step 3, so this happens once
        ldy #24
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
        ; 9AC2 LDY <$2D,X
        tax
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        sax
        ; 9AC6 ADDD <<4,X ; position of the thrower
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; 9AC8 STD <<4,Y
        ldy #4
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 9ACA LDA #$01 ; victim state 1 = knocked down
        lda #$01
        ; 9ACC STA <$1B,Y
        ldy #27
        sta (rY),y
        ; 9ACF LDA #$7F ; invisible until state 1 has run
        lda #$7F
        ; 9AD1 STA <<2,Y
        ldy #2
        sta (rY),y
        ; 9AD3 LDA #$06 ; reaction 6 = thrown; a flying victim knocks over other enemies (b0:6D64)
        lda #$06
        ; 9AD5 STA <$22,Y
        ldy #34
        sta (rY),y
        ; 9AD8 LDA #$04 ; 4 energy points
        lda #$04
        ; 9ADA JSR obj_damage_partner
        jsr obj_damage_partner
        ; 9ADD LDA <<3,X ; the victim looks where the thrower looked
        ldy #3
        lda (rX),y
        ; 9ADF STA <<3,Y
        ldy #3
        sta (rY),y
        ; 9AE1 EORA #$80 ; the thrower turns around
        eor #$80
        ; 9AE3 STA <<3,X
        ldy #3
        sta (rX),y
        ; 9AE5 LDA <<2,X
        ldy #2
        lda (rX),y
        ; 9AE7 EORA #$80 ; and so does the picture
        eor #$80
        ; 9AE9 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9AEB LDA <<1,X ; enemies get no points
        ldy #1
        lda (rX),y
        ; 9AED CMPA #$02
        cmp #$02
        ; 9AEF BCC loc_9AF6
        bcs loc_9AF6
        ; 9AF1 LDA #$05 ; score entry 5 = 50 points
        lda #$05
        ; 9AF3 JSR far_score_add_faf8
        rol a
        eor #1
        ror a
        jsr far_s_score_add
loc_9AF6:
        ; 9AF6 LDA <$18,X ; from step 2 on
        ldy #24
        lda (rX),y
        ; 9AF9 CMPA #$02
        cmp #$02
        ; 9AFB BCS loc_9B05
        bcc loc_9B05
        ; 9AFD LDA <$16,X ; clear the hold bits b2 and b1
        ldy #22
        lda (rX),y
        ; 9B00 ANDA #$F9
        and #$F9
        ; 9B02 STA <$16,X
        ldy #22
        sta (rX),y
loc_9B05:
        ; 9B05 RTS
        rol a
        eor #1
        ror a
        rts

; Attack $15 of a player, $12 of enemy type 3: knee into the held victim. In: X holder, U = victim inside.
; Two poses of 4 calls, then 2 energy points and 50 points for a player. The third knee of a player, or the first of an enemy, drops the victim
; (hits are forgotten when +$24 of the victim runs out, 64 of its calls after the last blow); otherwise back to holding
attack_hold_hit:
        ; 9B18 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; 9B1A JSR hold_pairing ; B = pairing 0-5
        jsr hold_pairing
        ; 9B1D LDU <$2D,X ; victim
        ldy #45
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; 9B20 LDY #hold_hit_poses ; 2 poses per pairing
        ldx #<(hold_hit_poses)
        stx z:rY
        ldx #>(hold_hit_poses)
        stx z:rY+1
        ; 9B24 LSLB  ; 2 poses per pairing
        asl z:rB
        ; 9B25 LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L756_
        dex
L756_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; 9B27 LDA <$1B,X ; state byte
        ldy #27
        lda (rX),y
        ; 9B2A BMI loc_9B3D
        bmi loc_9B3D
        ; 9B2C JSR state_begin ; first call
        jsr state_begin
        ; 9B2F LDA ,Y+
        lda (rY)
        inc z:rY
        bne L757_
        inc z:rY+1
L757_:
        ; 9B31 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9B33 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9B35 LDA #$04 ; 4 calls per pose
        lda #$04
        ; 9B37 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9B3A INC <$25,U ; one more hit in a row for the victim
        ldy #37
        tax
        lda (rU),y
        inc a
        sta (rU),y
        sax
loc_9B3D:
        ; 9B3D DEC <$19,X ; calls left in this pose
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 9B40 BNE loc_9B57
        bne loc_9B57
        ; 9B42 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9B45 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 9B48 CMPA #$02 ; both poses shown: the blow lands
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9B4A BCC loc_9B59
        bcc loc_9B59
        ; 9B4C LDB A,Y ; second pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9B4E ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 9B50 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9B52 LDB #$04
        ldx #$04
        stx z:rB
        ; 9B54 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
loc_9B57:
        ; 9B57 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
loc_9B59:
        ; 9B59 CMPA #$02 ; always 2 here
        cmp #$02
        ; 9B5B BNE loc_9BA1
        bne loc_9BA1
        ; 9B5D INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 9B60 LDA #$02 ; remnant of a version that hit several times, see $9BA1
        lda #$02
        ; 9B62 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9B65 LDA #$81 ; sound $81: blow
        lda #$81
        ; 9B67 JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
        ; 9B6A LDA <<1,X ; enemies get no points
        ldy #1
        lda (rX),y
        ; 9B6C CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9B6E BCC loc_9B75
        bcc loc_9B75
        ; 9B70 LDA #$05 ; score entry 5 = 50 points
        lda #$05
        ; 9B72 JSR far_score_add_faf8
        jsr far_s_score_add
loc_9B75:
        ; 9B75 LDA #$02 ; 2 energy points
        lda #$02
        ; 9B77 JSR obj_damage_partner
        jsr obj_damage_partner
        ; 9B7A LDA <<1,X ; an enemy drops the victim at once
        ldy #1
        lda (rX),y
        ; 9B7C CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9B7E BCC loc_9B87
        bcc loc_9B87
        ; 9B80 LDA <$25,U ; hits in a row
        ldy #37
        lda (rU),y
        ; 9B83 CMPA #$03 ; fewer than 3: keep holding
        cmp #$03
        rol a
        eor #1
        ror a
        ; 9B85 BCS loc_9BA1
        bcs loc_9BA1
loc_9B87:
        ; 9B87 LDA #$01 ; victim state 1 = knocked down
        lda #$01
        ; 9B89 STA <$1B,U
        ldy #27
        sta (rU),y
        ; 9B8C LDA #$00 ; reaction 0
        lda #$00
        ; 9B8E STA <$22,U
        ldy #34
        sta (rU),y
        ; 9B91 LDA <$16,X
        ldy #22
        lda (rX),y
        ; 9B94 ANDA #$F9 ; clear the hold bits b2 and b1
        and #$F9
        ; 9B96 STA <$16,X
        ldy #22
        sta (rX),y
        ; 9B99 LDA #$7F ; invisible until state 1 has run
        lda #$7F
        ; 9B9B STA <<2,U
        ldy #2
        sta (rU),y
        ; 9B9D LDA #$00 ; holder to state 0
        lda #$00
        ; 9B9F BRA loc_9BD8
        jmp loc_9BD8

; Rest of an older version: enemies would repeat the damage here, but they have left at $9B87
loc_9BA1:
        ; 9BA1 DEC <$19,X ; 2 to 1, so the next branch is never taken
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9BA4 BEQ loc_9BAE
        beq loc_9BAE
        ; 9BA6 LDA <<1,X ; only a player gets here
        ldy #1
        lda (rX),y
        ; 9BA8 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9BAA LBCC loc_9B75 ; never taken: enemies have left at $9B87
        bcc loc_9B75
loc_9BAE:
        ; 9BAE LDA #$06 ; back to state 6, already initialised
        lda #$06
        ; 9BB0 STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9BB3 JSR state_begin
        jsr state_begin
        ; 9BB6 JSR hold_pairing ; B = pairing
        jsr hold_pairing
        ; 9BB9 LDY #hold_poses
        ldx #<(hold_poses)
        stx z:rY
        ldx #>(hold_poses)
        stx z:rY+1
        ; 9BBD PSHS B
        ldx z:rB
        phx
        ; 9BBF LSLB  ; 3 poses per pairing
        asl z:rB
        ; 9BC0 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; 9BC2 LEAY B,Y
        php
        lda z:rB
        clx
        tay
        bpl L758_
        dex
L758_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; 9BC4 PULS B
        plx
        stx z:rB
        ; 9BC6 LDA #$02 ; last pose of the hold
        lda #$02
        ; 9BC8 STA <$18,X
        ldy #24
        sta (rX),y
        ; 9BCB LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 9BCD ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; 9BCF STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9BD1 LDB #$04 ; calls count from 4
        ldx #$04
        stx z:rB
        ; 9BD3 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; 9BD6 BRA loc_9BDB
        bra loc_9BDB
loc_9BD8:
        ; 9BD8 STA <$1B,X ; state 0
        ldy #27
        sta (rX),y
loc_9BDB:
        ; 9BDB PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; State 2: recoils from a light hit for 6 calls, then state 0, or state 3 (dazed) after enough hits. In: X object.
; Falls instead (state 1) when airborne, pushed with 4 pixels per call or more, or after 5 hits (obj_hit_stays_up). A normal blow counts 2 hits.
obj_state_hit:
        ; 9BEF LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9BF2 BMI hit_recoil_run
        bmi hit_recoil_run
        ; 9BF4 JSR obj_hit_stays_up ; carry set = stays on its feet
        jsr obj_hit_stays_up
        ; 9BF7 BCS loc_9C01
        bcs loc_9C01
        ; 9BF9 LDA #$01 ; cannot stay up: state 1
        lda #$01
        ; 9BFB STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9BFE LBRA obj_state_knocked ; run it in the same call
        jmp obj_state_knocked
loc_9C01:
        ; 9C01 JSR state_begin ; stays up
        jsr state_begin
        ; 9C04 LDA #$06 ; 6 calls
        lda #$06
        ; 9C06 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9C09 LDY #weapon_plain_pose_tbl
        ldx #<(weapon_plain_pose_tbl)
        stx z:rY
        ldx #>(weapon_plain_pose_tbl)
        stx z:rY+1
        ; 9C0D LDA <$21,X ; weapon code
        ldy #33
        lda (rX),y
        ; 9C10 CMPA #$07 ; code 7 stays in the hand
        cmp #$07
        ; 9C12 BCC hit_recoil_run
        bcs hit_recoil_run
        ; 9C14 LDA A,Y ; 0 = heavy item (codes 3, 5, 6): dropped by a hit ($8BF0); entry 0 = empty hands is $FF
        tay
        lda (rY),y
        ; 9C16 BNE hit_recoil_run
        bne hit_recoil_run
        ; 9C18 JSR item_release
        rol a
        eor #1
        ror a
        jsr item_release
        ; 9C1B LDA #$01 ; item state 1 = falls out of the hand
        lda #$01
        ; 9C1D STA <$1B,Y
        ldy #27
        sta (rY),y
hit_recoil_run:
        ; 9C20 DEC <$19,X ; calls left
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9C23 BNE loc_9C42
        bne loc_9C42
        ; 9C25 LDA #$00 ; over: state 0, unless dazed
        lda #$00
        ; 9C27 STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9C2A LDB <<1,X
        ldy #1
        lda (rX),y
        sta z:rB
        ; 9C2C LDA <$25,X ; hits in a row
        ldy #37
        lda (rX),y
        ; 9C2F CMPB #$22 ; types from $22 follow behind the low types in the table
        ldx z:rB
        cpx #$22
        ; 9C31 BCS loc_9C35
        bcc loc_9C35
        ; 9C33 SUBB #$17
        tax
        lda z:rB
        sec
        sbc #$17
        sta z:rB
        sax
loc_9C35:
        ; 9C35 LDY #hits_to_dazed_tbl
        ldx #<(hits_to_dazed_tbl)
        stx z:rY
        ldx #>(hits_to_dazed_tbl)
        stx z:rY+1
        ; 9C39 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; 9C3B BCS loc_9C42
        bcc loc_9C42
        ; 9C3D LDA #$03 ; enough hits (3, so the second blow): state 3, dazed
        lda #$03
        ; 9C3F STA <$1B,X
        ldy #27
        sta (rX),y
loc_9C42:
        ; 9C42 LDA <$15,X ; b3 of +$15 = which hand hit, set by b0:6D39
        ldy #21
        lda (rX),y
        ; 9C45 LSRA
        lsr a
        ; 9C46 LSRA
        lsr a
        ; 9C47 LSRA
        lsr a
        ; 9C48 ANDA #$01
        and #$01
        ; 9C4A LDY #hit_poses
        ldx #<(hit_poses)
        stx z:rY
        ldx #>(hit_poses)
        stx z:rY+1
        ; 9C4E LDB <<3,X ; facing only
        tax
        ldy #3
        lda (rX),y
        sta z:rB
        sax
        ; 9C50 ANDB #$80
        tax
        lda z:rB
        and #$80
        sta z:rB
        sax
        ; 9C52 ORB A,Y
        tay
        tax
        lda z:rB
        ora (rY),y
        sta z:rB
        sax
        ; 9C54 STB <<2,X ; pose 8 or 9
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; 9C56 RTS
        rts

; State 3: stands dazed (pose $0F) for 13 calls, 8 if b7 of +$17 is set; can be grabbed or hit with attacks 7 and 8 meanwhile. In: X object.
; Falls instead (state 1) under the conditions of state 2; enemy type $0A always falls
obj_state_dazed:
        ; 9C66 PSHS U
        ; 9C68 LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9C6B BMI dazed_run
        bmi dazed_run
        ; 9C6D LDA <$21,X ; the hand opens in any case
        ldy #33
        lda (rX),y
        ; 9C70 BEQ loc_9C7A
        beq loc_9C7A
        ; 9C72 JSR item_release
        jsr item_release
        ; 9C75 LDA #$01 ; item state 1 = falls out of the hand
        lda #$01
        ; 9C77 STA <$1B,Y
        ldy #27
        sta (rY),y
loc_9C7A:
        ; 9C7A LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9C7C CMPA #$0A ; type $0A always falls instead
        cmp #$0A
        ; 9C7E BEQ loc_9C85
        beq loc_9C85
        ; 9C80 JSR obj_hit_stays_up ; carry set = stays on its feet
        jsr obj_hit_stays_up
        ; 9C83 BCS loc_9C8F
        bcs loc_9C8F
loc_9C85:
        ; 9C85 LDA #$01 ; state 1 = knocked down
        lda #$01
        ; 9C87 STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9C8A JSR obj_state_knocked ; run it in the same call
        jsr obj_state_knocked
        ; 9C8D PULS U,PC
        rts
loc_9C8F:
        ; 9C8F JSR state_begin ; stays up, dazed
        jsr state_begin
        ; 9C92 LDA #$0A ; 10 calls
        lda #$0A
        ; 9C94 LDB <$17,X ; b7 of +$17 = boss; for a player: stick not touched for 128 calls
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; 9C97 BPL loc_9C9A
        bpl loc_9C9A
        ; 9C99 LSRA  ; 5 calls
        lsr a
loc_9C9A:
        ; 9C9A ADDA #$03 ; plus 3
        clc
        adc #$03
        ; 9C9C STA <$19,X
        ldy #25
        sta (rX),y
dazed_run:
        ; 9C9F LDA <$16,X ; hold bits
        ldy #22
        lda (rX),y
        ; 9CA2 BITA #$10 ; never set: no code writes b4 of +$16 of a player or enemy
        bit #$10
        ; 9CA4 BNE loc_9CB0
        bne loc_9CB0
        ; 9CA6 DEC <$19,X ; calls left
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; 9CA9 BNE loc_9CB0
        bne loc_9CB0
        ; 9CAB LDA #$00 ; over: state 0
        lda #$00
        ; 9CAD STA <$1B,X
        ldy #27
        sta (rX),y
loc_9CB0:
        ; 9CB0 LDA #$0F ; pose $0F = dazed
        lda #$0F
        ; 9CB2 ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9CB4 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9CB6 PULS U,PC
        rts

; State $0D: bends down for 8 calls (pose $10) and takes the item at +$41. In: X object. Used for item kinds 5, 6, 7 and $0E, see b5:6881.
obj_state_pick_up:
        ; 9DEC LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9DEF BMI loc_9E07
        bmi loc_9E07
        ; 9DF1 JSR state_begin ; first call
        jsr state_begin
        ; 9DF4 LDA #$08 ; 8 calls
        lda #$08
        ; 9DF6 STA <$19,X
        ldy #25
        sta (rX),y
        ; 9DF9 LDA #$10 ; pose $10 = kneeling
        lda #$10
        ; 9DFB ORA <<3,X
        ldy #3
        ora (rX),y
        ; 9DFD STA <<2,X
        ldy #2
        sta (rX),y
        ; 9DFF LDA <$16,X ; no hold
        ldy #22
        lda (rX),y
        ; 9E02 ANDA #$F9
        and #$F9
        ; 9E04 STA <$16,X
        ldy #22
        sta (rX),y
loc_9E07:
        ; 9E07 LDY <$41,X ; the item wanted
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9E0B LDA <$16,Y ; b7 of +$16 = somebody else has it
        ldy #22
        lda (rY),y
        ; 9E0E BMI pick_up_failed
        bpl *+5
        jmp pick_up_failed
        ; 9E10 LDD <<8,Y ; height
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; 9E12 CMPD <<8,X
        ldy #8
        cmp (rX),y
        bne L761_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L761_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9E15 BNE pick_up_failed ; fell to another level: give up
        bne pick_up_failed
        ; 9E17 DEC <$19,X ; calls left
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; 9E1A BNE loc_9E47
        bne loc_9E47
        ; 9E1C JSR item_take ; got it
        jsr item_take
        ; 9E1F LDY <$41,X
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9E23 LDA ,Y ; record of the item freed meanwhile
        lda (rY)
        ; 9E25 BPL pick_up_done
        bpl pick_up_done
        ; 9E27 LDA <<1,X ; only enemies: an item in the hand of a player still counts as lying around, so enemies do not throw another one (b5:694C)
        ldy #1
        lda (rX),y
        ; 9E29 CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; 9E2B BCS pick_up_done
        bcs pick_up_done
        ; 9E2D LDA <$17,Y
        ldy #23
        lda (rY),y
        ; 9E30 ANDA #$1F ; kind of the item
        and #$1F
        ; 9E32 CMPA #$05 ; kind 5
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9E34 BEQ loc_9E3F
        beq loc_9E3F
        ; 9E36 CMPA #$06 ; kind 6
        cmp #$06
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 9E38 BNE pick_up_done
        bne pick_up_done
        ; 9E3A DEC item6_free_n ; one lying item of kind 6 less
        dec a:item6_free_n
        ; 9E3D BRA pick_up_done
        bra pick_up_done
loc_9E3F:
        ; 9E3F DEC item5_free_n ; never executed: no enemy picks up kind 5, it is in none of the lists at b1:526C
        dec a:item5_free_n
pick_up_done:
        ; 9E42 LDA #$00 ; state 0
        lda #$00
        ; 9E44 STA <$1B,X
        ldy #27
        sta (rX),y
loc_9E47:
        ; 9E47 RTS
        rts
pick_up_failed:
        ; 9E48 LDD #$0000 ; forget the item
        stz z:rB
        lda #$00
        ; 9E4B STD <$41,X
        ldy #65
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; 9E4E STA <$21,X ; hands stay empty
        ldy #33
        sta (rX),y
        ; 9E51 BRA pick_up_done
        bra pick_up_done

; The object takes the item at +$41. In: X object. Out: +$21 = weapon code; item: +$1F = owner, b7 of +$16 = carried, state 0
item_take:
        ; 9E53 LDY <$41,X
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9E57 LDA ,Y ; b7 clear = the item is gone: nothing happens
        lda (rY)
        ; 9E59 BPL loc_9E77
        bpl loc_9E77
        ; 9E5B STX <$1F,Y ; owner
        lda z:rX+1
        ldy #31
        sta (rY),y
        lda z:rX
        iny
        sta (rY),y
        ; 9E5E LDA <$16,Y
        ldy #22
        lda (rY),y
        ; 9E61 ORA #$80 ; b7 of +$16 = carried
        ora #$80
        ; 9E63 STA <$16,Y
        ldy #22
        sta (rY),y
        ; 9E66 LDA #$00 ; item state 0 = in the hand
        lda #$00
        ; 9E68 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; 9E6B LDA <$17,Y ; kind of the item
        ldy #23
        lda (rY),y
        ; 9E6E LDY #item_carry_code_tbl
        ldx #<(item_carry_code_tbl)
        stx z:rY
        ldx #>(item_carry_code_tbl)
        stx z:rY+1
        ; 9E72 LDA A,Y
        tay
        lda (rY),y
        ; 9E74 STA <$21,X ; weapon code of the holder
        ldy #33
        sta (rX),y
loc_9E77:
        ; 9E77 RTS
        rts

; State $0A: X is held from behind by the partner at +$2D, who is in state 9 or a corresponding enemy state and invisible;
; the pose of X shows both. A held player loses 1 energy point in every 8 calls. +$2F = step of the grapple, b7 = step initialised.
; Steps: 0 grabbed, 1 struggle, 2 break free, 3 kick, 4 released (no code sets 4)
obj_state_grapple:
        ; 9E87 LDY <$2D,X ; partner = the holder
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9E8B LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; 9E8E ANDA #$7F ; state of the holder
        and #$7F
        ; 9E90 CMPA #$09 ; state 9 = holds somebody
        cmp #$09
        ; 9E92 BEQ loc_9E9A
        beq loc_9E9A
        ; 9E94 LDA #$00 ; not seen in the long runs: the held object normally ends the hold itself. Needs a holder that is hit or removed alone: X to state 0
        lda #$00
        ; 9E96 STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9E99 RTS
        rol a
        eor #1
        ror a
        rts
loc_9E9A:
        ; 9E9A LDA <$1B,X ; state byte, b7 = running
        ldy #27
        lda (rX),y
        ; 9E9D BMI loc_9EF5
        bpl *+5
        jmp loc_9EF5
        ; 9E9F JSR state_begin ; first call
        jsr state_begin
        ; 9EA2 LDA <$21,X ; X drops its weapon
        ldy #33
        lda (rX),y
        ; 9EA5 BEQ loc_9EAF
        beq loc_9EAF
        ; 9EA7 JSR item_release ; both drop what they carry
        jsr item_release
        ; 9EAA LDA #$01 ; item state 1 = falls out of the hand
        lda #$01
        ; 9EAC STA <$1B,Y
        ldy #27
        sta (rY),y
loc_9EAF:
        ; 9EAF LDY <$2D,X ; the holder drops its weapon too
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 9EB3 PSHS Y,X
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; 9EB5 LDA <$21,Y
        ldy #33
        lda (rY),y
        ; 9EB8 BEQ loc_9EC4
        beq loc_9EC4
        ; 9EBA TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; 9EBC JSR item_release
        jsr item_release
        ; 9EBF LDA #$01
        lda #$01
        ; 9EC1 STA <$1B,Y
        ldy #27
        sta (rY),y
loc_9EC4:
        ; 9EC4 PULS X,Y
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; 9EC6 CLR <$2F,X ; +$2F = step of the grapple, b7 = step initialised
        ldy #47
        cla
        sta (rX),y
        ; 9EC9 LDA <<1,X ; only a held player
        ldy #1
        lda (rX),y
        ; 9ECB CMPA #$02
        cmp #$02
        ; 9ECD BCC loc_9ED7
        bcs loc_9ED7
        ; 9ECF LDA <$16,X
        ldy #22
        lda (rX),y
        ; 9ED2 ORA #$04 ; b2 of +$16: hit boxes = own pose with the type of the partner (b0:6A1F)
        ora #$04
        ; 9ED4 STA <$16,X
        ldy #22
        sta (rX),y
loc_9ED7:
        ; 9ED7 LDA <$2F,X ; step
        ldy #47
        lda (rX),y
        ; 9EDA ANDA #$7F
        and #$7F
        ; 9EDC BNE loc_9EF5
        bne loc_9EF5
        ; 9EDE LDA #$FF ; no reaction pending; a hit during the grapple writes a value below $80 here
        lda #$FF
        ; 9EE0 STA <$22,X
        ldy #34
        sta (rX),y
        ; 9EE3 CLR <$25,X ; no hits yet
        ldy #37
        cla
        sta (rX),y
        ; 9EE6 CLR <$30,X ; timer of the energy loss
        ldy #48
        cla
        sta (rX),y
        ; 9EE9 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9EEB CMPA #$02
        cmp #$02
        ; 9EED BCC loc_9EF5
        bcs loc_9EF5
        ; 9EEF LDA <$45,X ; keep the stick direction of the start
        ldy #69
        lda (rX),y
        ; 9EF2 STA <$47,X ; last direction for the double tap test
        ldy #71
        sta (rX),y
loc_9EF5:
        ; 9EF5 INC <$30,X ; every call
        ldy #48
        lda (rX),y
        inc a
        sta (rX),y
        ; 9EF8 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9EFA CMPA #$02 ; enemies lose nothing
        cmp #$02
        ; 9EFC BCC loc_9F10
        bcs loc_9F10
        ; 9EFE LDA <$30,X
        ldy #48
        lda (rX),y
        ; 9F01 CMPA #$08 ; 8 calls
        cmp #$08
        ; 9F03 BCS loc_9F10
        bcc loc_9F10
        ; 9F05 CLR <$30,X ; start again
        ldy #48
        cla
        sta (rX),y
        ; 9F08 LDA <$1F,X
        ldy #31
        lda (rX),y
        ; 9F0B BEQ loc_9F10 ; empty already
        beq loc_9F10
        ; 9F0D DEC <$1F,X ; 1 point
        ldy #31
        lda (rX),y
        dec a
        sta (rX),y
loc_9F10:
        ; 9F10 LDA <<1,X
        ldy #1
        lda (rX),y
        ; 9F12 CMPA #$02
        cmp #$02
        ; 9F14 BCC loc_9F3D
        bcs loc_9F3D
        ; 9F16 TST <$1F,X ; energy left: go on
        ldy #31
        lda (rX),y
        ; 9F19 BNE loc_9F3D
        bne loc_9F3D
        ; 9F1B LDA #$04 ; out of energy: state 4, which leads to the death reaction
        lda #$04
        ; 9F1D STA <$1B,X
        ldy #27
        sta (rX),y
        ; 9F20 LDA #$00 ; the holder is free
        lda #$00
        ; 9F22 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; 9F25 LDA <$16,X ; clear the hold bits of both
        ldy #22
        lda (rX),y
        ; 9F28 ANDA #$F9
        and #$F9
        ; 9F2A STA <$16,X
        ldy #22
        sta (rX),y
        ; 9F2D LDA <$16,Y
        ldy #22
        lda (rY),y
        ; 9F30 ANDA #$F9
        and #$F9
        ; 9F32 STA <$16,Y
        ldy #22
        sta (rY),y
        ; 9F35 LDA #$7F ; both invisible for one call
        lda #$7F
        ; 9F37 STA <<2,X
        ldy #2
        sta (rX),y
        ; 9F39 STA <<2,Y
        ldy #2
        sta (rY),y
        ; 9F3B BRA loc_9F50
        jmp loc_9F50
loc_9F3D:
        ; 9F3D LDA <$22,X ; reaction
        ldy #34
        lda (rX),y
        ; 9F40 LBPL loc_A1EF ; b7 clear: X was hit while held
        bpl loc_A1EF
        ; 9F44 LDA <$2F,X ; step
        ldy #47
        lda (rX),y
        ; 9F47 ANDA #$7F
        and #$7F
        ; 9F49 LDY #grapple_step_tbl
        ldx #<(grapple_step_tbl)
        stx z:rY
        ldx #>(grapple_step_tbl)
        stx z:rY+1
        ; 9F4D LSLA
        asl a
        ; 9F4E JMP [A,Y] ; the handler returns to the caller of the state
        tax
        jmp (T_9F4E,x)
