; CODE1: translated from the arcade code A8DB - AE1C

; States 7 and 8 of the enemies: run attack +$1E after its wind-up time. In: X enemy. The attack routines get X only
; (Y = attack table, C clear) and end with state 0 by themselves.
enemy_state_attack:
        ; A8DB LDA <$1B,X ; b7 = attack has begun
        ldy #27
        lda (rX),y
        ; A8DE BMI loc_A8ED
        bmi loc_A8ED
        ; A8E0 LDA <$3E,X ; b7 of +$3E = wind-up time already loaded
        ldy #62
        lda (rX),y
        ; A8E3 BMI loc_A8E8
        bmi loc_A8E8
        ; A8E5 JSR far_attack_prepare ; load the wind-up time +$3F by type, mission and attack
        jsr far_attack_prepare
loc_A8E8:
        ; A8E8 JSR b5_attack_wait ; C set = wind-up over; C clear = wait, or the target walked away and the state is 0 now
        jsr b5_attack_wait
        ; A8EB BCC loc_A907 ; not yet
        bcc loc_A907
loc_A8ED:
        ; A8ED LDA <<1,X
        ldy #1
        lda (rX),y
        ; A8EF CMPA #$22 ; types $22 and $23 use the rows of $0B and $0C
        cmp #$22
        ; A8F1 BCS loc_A8F5
        bcc loc_A8F5
        ; A8F3 SUBA #$17
        sec
        sbc #$17
loc_A8F5:
        ; A8F5 SUBA #$02 ; the first enemy type is 2
        sec
        sbc #$02
        ; A8F7 LSLA
        asl a
        ; A8F8 LDY #enemy_attack_types ; table of the type, then entry by attack number
        ; A8FC LDY A,Y
        tax
        lda a:enemy_attack_ptrs,x
        sta z:rY
        lda a:enemy_attack_ptrs+1,x
        sta z:rY+1
        ; A8FF LDA <$1E,X
        ldy #30
        lda (rX),y
        ; A902 ANDA #$7F
        and #$7F
        ; A904 LSLA  ; word index; also leaves C clear, see $AC1D
        asl a
        ; A905 JMP [A,Y]
        tay
        lda (rY),y
        sta z:rJ
        iny
        lda (rY),y
        sta z:rJ+1
        jmp (rJ+$2000)
loc_A907:
        ; A907 RTS
        rts

; Attack 0 of all types but 2: punch, left and right hand in turn; is repeated while the player is still reeling from it.
; In: X enemy, +$18 step, +$19 timer. +$2F counts the repeats of types 8 and $22.
enemy_attack_punch:
        ; A996 PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; A998 LDU #enemy_punch_time_ptrs
        ldx #<(enemy_punch_time_ptrs)
        stx z:rU
        ldx #>(enemy_punch_time_ptrs)
        stx z:rU+1
        ; A99B LDA <mission ; speed by mission
        lda z:mission
        ; A99D LSLA
        asl a
        ; A99E LDU A,U ; U = frames per picture by type
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; A9A0 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; A9A3 BMI loc_A9CB ; started already
        bmi loc_A9CB
        ; A9A5 JSR state_begin
        jsr state_begin
        ; A9A8 LDB <$15,X ; b2 of +$15 = which hand
        ldy #21
        lda (rX),y
        sta z:rB
        ; A9AB EORB #$04 ; b2 of +$15 = other hand
        lda z:rB
        eor #$04
        sta z:rB
        ; A9AD STB <$15,X
        lda z:rB
        ldy #21
        sta (rX),y
        ; A9B0 LDA #$12
        lda #$12
        ; A9B2 BITB #$04 ; first picture of this hand: $12 or $14
        tax
        lda z:rB
        and #$04
        sax
        ; A9B4 BEQ loc_A9B8
        beq loc_A9B8
        ; A9B6 LDA #$14 ; $14 = first picture of the other hand
        lda #$14
loc_A9B8:
        ; A9B8 ORA <<3,X
        ldy #3
        ora (rX),y
        ; A9BA STA <<2,X
        ldy #2
        sta (rX),y
        ; A9BC LDA <<1,X ; types $22 and $23 use the rows of $0B and $0C
        ldy #1
        lda (rX),y
        ; A9BE CMPA #$22
        cmp #$22
        ; A9C0 BCS loc_A9C4
        bcc loc_A9C4
        ; A9C2 SUBA #$17
        sec
        sbc #$17
loc_A9C4:
        ; A9C4 SUBA #$02 ; first enemy type is 2
        sec
        sbc #$02
        ; A9C6 LDA A,U
        tay
        lda (rU),y
        ; A9C8 STA <$19,X ; frames of the first picture
        ldy #25
        sta (rX),y
loc_A9CB:
        ; A9CB LDA <$18,X ; steps 0 and 1 = pictures, step 2 = decide
        ldy #24
        lda (rX),y
        ; A9CE CMPA #$02 ; 2 and more: the blow is done
        cmp #$02
        ; A9D0 BCC loc_AA09
        bcc *+5
        jmp loc_AA09
        ; A9D2 DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; A9D5 BNE loc_AA07
        bne loc_AA07
        ; A9D7 INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; A9DA LDA <$18,X ; next picture number
        ldy #24
        lda (rX),y
        ; A9DD LDY #enemy_punch_pose_tbl
        ldx #<(enemy_punch_pose_tbl)
        stx z:rY
        ldx #>(enemy_punch_pose_tbl)
        stx z:rY+1
        ; A9E1 LDB <$15,X
        tax
        ldy #21
        lda (rX),y
        sta z:rB
        sax
        ; A9E4 BITB #$04 ; other hand: second half of the table
        tax
        lda z:rB
        and #$04
        sax
        ; A9E6 BEQ loc_A9EA
        beq loc_A9EA
        ; A9E8 ADDA #$03
        clc
        adc #$03
loc_A9EA:
        ; A9EA LDB A,Y ; picture with mirror bit
        tay
        lda (rY),y
        sta z:rB
        ; A9EC ORB <<3,X ; +3 = mirror bit
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; A9EE STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; A9F0 LDA <<1,X ; row by type as above
        ldy #1
        lda (rX),y
        ; A9F2 CMPA #$22
        cmp #$22
        ; A9F4 BCS loc_A9F8
        bcc loc_A9F8
        ; A9F6 SUBA #$17
        sec
        sbc #$17
loc_A9F8:
        ; A9F8 SUBA #$02
        sec
        sbc #$02
        ; A9FA LDA A,U ; frames of this picture
        tay
        lda (rU),y
        ; A9FC STA <$19,X
        ldy #25
        sta (rX),y
        ; A9FF LDA <$17,X
        ldy #23
        lda (rX),y
        ; AA02 BMI loc_AA07 ; b7 of +$17 = boss, all others are one frame slower
        bmi loc_AA07
        ; AA04 INC <$19,X
        ldy #25
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
loc_AA07:
        ; AA07 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rol a
        eor #1
        ror a
        rts
loc_AA09:
        ; AA09 CMPA #$02 ; step 2: load 3 frames, then step 3 waits in them for the result
        cmp #$02
        ; AA0B BNE loc_AA15
        bne loc_AA15
        ; AA0D INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; AA10 LDA #$03 ; 3 frames
        lda #$03
        ; AA12 STA <$19,X
        ldy #25
        sta (rX),y
loc_AA15:
        ; AA15 DEC <$19,X ; time over: nothing hit, state 0
        ldy #25
        lda (rX),y
        dec a
        sta (rX),y
        ; AA18 BEQ loc_AA65
        bne *+5
        jmp loc_AA65
        ; AA1A LDA <$25,X ; +$25 = hits taken by the enemy himself: stays in this state until the timer ends when he has taken 4
        ldy #37
        lda (rX),y
        ; AA1D CMPA #$04
        cmp #$04
        rol a
        eor #1
        ror a
        ; AA1F BCC loc_AA6D
        bcs *+5
        jmp loc_AA6D
        ; AA21 LDY #player1 ; Y = target player
        ldx #<(player1)
        stx z:rY
        ldx #>(player1)
        stx z:rY+1
        ; AA25 LDB <$14,X ; b6 of +$14 = the target is player 2
        ldy #20
        lda (rX),y
        sta z:rB
        ; AA28 BITB #$40
        lda z:rB
        and #$40
        ; AA2A BEQ loc_AA2F
        beq loc_AA2F
        ; AA2C LEAY <$5E,Y ; size of a player record
        tay
        clc
        lda z:rY
        adc #94
        sta z:rY
        bcc L788_
        inc z:rY+1
L788_:
        tya
loc_AA2F:
        ; AA2F LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; AA32 ANDA #$3F ; state of the target
        and #$3F
        ; AA34 CMPA #$02 ; must be reeling (2), dazed (3) or held ($0A)
        cmp #$02
        ; AA36 BEQ loc_AA40
        beq loc_AA40
        ; AA38 CMPA #$03
        cmp #$03
        ; AA3A BEQ loc_AA40
        beq loc_AA40
        ; AA3C CMPA #$0A
        cmp #$0A
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AA3E BNE loc_AA6D ; anything else: the blow had no lasting effect, wait
        bne loc_AA6D
loc_AA40:
        ; AA40 CMPX <$2A,Y ; and this enemy must be his last attacker (+$2A)
        tax
        lda z:rX+1
        ldy #42
        cmp (rY),y
        bne L789_
        lda z:rX
        iny
        cmp (rY),y
L789_:
        sax
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AA43 BNE loc_AA6D ; somebody else hit him
        bne loc_AA6D
        ; AA45 LDA <<1,X ; types 8 and $22 count the repeats, the third becomes attack 4
        ldy #1
        lda (rX),y
        ; AA47 CMPA #$08
        cmp #$08
        ; AA49 BEQ loc_AA4F
        beq loc_AA4F
        ; AA4B CMPA #$22
        cmp #$22
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AA4D BNE loc_AA61
        bne loc_AA61
loc_AA4F:
        ; AA4F INC <$2F,X ; repeats so far
        ldy #47
        lda (rX),y
        inc a
        sta (rX),y
        ; AA52 LDA <$2F,X
        ldy #47
        lda (rX),y
        ; AA55 CMPA #$03
        cmp #$03
        rol a
        eor #1
        ror a
        ; AA57 BCS loc_AA61
        bcs loc_AA61
        ; AA59 LDA #$04 ; rare: a series normally ends before, one repeat adds two hits to +$25 of the player and he falls at 5
        lda #$04
        ; AA5B STA <$1E,X
        ldy #30
        sta (rX),y
        ; AA5E CLR <$2F,X
        ldy #47
        cla
        sta (rX),y
        clc
loc_AA61:
        ; AA61 LDA #$07 ; state 7 without b7: the attack starts again with the other hand
        lda #$07
        ; AA63 BRA loc_AA6A
        bra loc_AA6A
loc_AA65:
        ; AA65 CLR <$2F,X ; end: no repeat, state 0
        ldy #47
        cla
        sta (rX),y
        clc
        ; AA68 LDA #$00
        lda #$00
loc_AA6A:
        ; AA6A STA <$1B,X
        ldy #27
        sta (rX),y
loc_AA6D:
        ; AA6D PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Type 2 attack 0: pictures $21-$24, 3 frames each, stub for b5:75A7. Types 2 attacks are only seen at the end of mission 4
enemy_t2_attack0:
        ; AAAF JSR bank5_or
        jsr far_s_bank5_or
        ; AAB2 JSR v_type2_attack_0 ; vector to b5:75A7
        jsr type2_attack_0
        ; AAB5 JSR bank0_select
        jsr far_s_bank0_select
        ; AAB8 RTS
        rts

; Type 2 attack 1: the same pictures backwards, stub for b5:75EA
enemy_t2_attack1:
        ; AAB9 JSR bank5_or
        jsr far_s_bank5_or
        ; AABC JSR v_type2_attack_1 ; vector to b5:75EA
        jsr type2_attack_1
        ; AABF JSR bank0_select
        jsr far_s_bank0_select
        ; AAC2 RTS
        rts

; Type 2 attack 2: turns round first, pictures $27, $28, stub for b5:762D
enemy_t2_attack2:
        ; AAC3 JSR bank5_or
        jsr far_s_bank5_or
        ; AAC6 JSR v_type2_attack_2 ; vector to b5:762D
        jsr type2_attack_2
        ; AAC9 JSR bank0_select
        jsr far_s_bank0_select
        ; AACC RTS
        rts

; Type 2 attack 3: pictures $25, $26 (guard against a kick, see $A8C6), stub for b5:7672. Seen with enemies forced to type 2 only
enemy_t2_attack3:
        ; AB81 JSR bank5_or
        jsr far_s_bank5_or
        ; AB84 JSR v_type2_attack_3 ; vector to b5:7672
        jsr type2_attack_3
        ; AB87 JSR bank0_select
        jsr far_s_bank0_select
        ; AB8A RTS
        rts

; Grab the player from the front: attack $0A of type 3, planned only against a dazed player (row 5 of b5:4609). In: X enemy.
; Out: enemy to state 6, player to state $0C (hidden, drawn with the enemy); or state 0 = given up.
enemy_attack_grab_front:
        ; AB8B PSHS U ; in the long runs it always gave up at $ABD1 or before: the player is dazed for 13 frames only; the grab itself was seen when forced
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; AB8D LDU #player1 ; U = target
        ldx #<(player1)
        stx z:rU
        ldx #>(player1)
        stx z:rU+1
        ; AB90 LDA <$14,X
        ldy #20
        lda (rX),y
        ; AB93 BITA #$40
        bit #$40
        ; AB95 BEQ loc_AB9A
        beq loc_AB9A
        ; AB97 LEAU <$5E,U
        tay
        clc
        lda z:rU
        adc #94
        sta z:rU
        bcc L792_
        inc z:rU+1
L792_:
        tya
loc_AB9A:
        ; AB9A LDA <$1B,X ; first frame
        ldy #27
        lda (rX),y
        ; AB9D BMI loc_ABA2
        bmi loc_ABA2
        ; AB9F JSR state_begin
        jsr state_begin
loc_ABA2:
        ; ABA2 LDA <$3B,X ; depth distance to the target, +$3B or +$3D
        ldy #59
        lda (rX),y
        ; ABA5 LDB <$14,X
        tax
        ldy #20
        lda (rX),y
        sta z:rB
        sax
        ; ABA8 BITB #$40
        tax
        lda z:rB
        and #$40
        sax
        ; ABAA BEQ loc_ABAF
        beq loc_ABAF
        ; ABAC LDA <$3D,X
        ldy #61
        lda (rX),y
loc_ABAF:
        ; ABAF CMPA #$04 ; 4 pixels and more: give up
        cmp #$04
        rol a
        eor #1
        ror a
        ; ABB1 BCC loc_AC07
        bcs *+5
        jmp loc_AC07
        ; ABB3 LDA <$15,U ; b6 = player in the air: give up
        ldy #21
        lda (rU),y
        ; ABB6 BITA #$40
        bit #$40
        ; ABB8 BNE loc_AC07
        beq *+5
        jmp loc_AC07
        ; ABBA LDY #enemy_grab_front_ok_tbl
        ldx #<(enemy_grab_front_ok_tbl)
        stx z:rY
        ldx #>(enemy_grab_front_ok_tbl)
        stx z:rY+1
        ; ABBE LDA <$1B,U ; states 0, 1 and 3 only
        ldy #27
        lda (rU),y
        ; ABC1 ANDA #$7F
        and #$7F
        ; ABC3 CMPA #$04
        cmp #$04
        rol a
        eor #1
        ror a
        ; ABC5 BCC loc_AC07
        bcs *+5
        jmp loc_AC07
        ; ABC7 LDA A,Y
        tay
        lda (rY),y
        ; ABC9 BNE loc_AC07 ; reeling: not now
        beq *+5
        jmp loc_AC07
        ; ABCB JSR far_heading_to_target_x ; turn the walking direction to the player
        jsr far_s_far_heading_to_target_x
        ; ABCE JSR far_target_faces_enemy ; Z clear = the player looks away: give up
        jsr far_s_far_target_faces_enemy
        ; ABD1 BNE loc_AC07
        beq *+5
        jmp loc_AC07
        ; ABD3 LDD <<4,X ; X distance
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; ABD5 SUBD <<4,U
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rU),y
        sta z:rB
        txa
        dey
        sbc (rU),y
        tax
        ; ABD7 BPL loc_ABE4
        bpl loc_ABE4
        ; ABD9 PSHS B,A ; absolute value
        ldx z:rB
        phx
        pha
        ; ABDB LDD #$0000
        stz z:rB
        lda #$00
        ; ABDE SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        ; ABE0 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; ABE2 PULS A,B
        pla
        plx
        stx z:rB
loc_ABE4:
        ; ABE4 CMPD #$0020 ; 32 pixels and more: walk closer
        cmp #$00
        bne L793_
        ldx z:rB
        cpx #$20
L793_:
        ; ABE8 BCC loc_AC02
        bcs loc_AC02
        ; ABEA CMPD #$0010 ; below 16: too close, give up
        cmp #$00
        bne L794_
        ldx z:rB
        cpx #$10
L794_:
        rol a
        eor #1
        ror a
        ; ABEE BCS loc_AC07
        bcs loc_AC07
        ; ABF0 LDA #$06 ; enemy: state 6 = holds
        lda #$06
        ; ABF2 STA <$1B,X
        ldy #27
        sta (rX),y
        ; ABF5 STU <$2D,X ; link both
        lda z:rU+1
        ldy #45
        sta (rX),y
        lda z:rU
        iny
        sta (rX),y
        ; ABF8 LDA #$0C ; $0C = invisible half of the pair
        lda #$0C
        ; ABFA STA <$1B,U
        ldy #27
        sta (rU),y
        ; ABFD STX <$2D,U
        tax
        lda z:rX+1
        ldy #45
        sta (rU),y
        lda z:rX
        iny
        sta (rU),y
        txa
        ; AC00 BRA loc_AC05
        bra loc_AC05
loc_AC02:
        ; AC02 JSR far_ai_walk ; one step towards the player, state stays 7
        rol a
        eor #1
        ror a
        jsr far_s_far_ai_walk
loc_AC05:
        ; AC05 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
loc_AC07:
        ; AC07 LDA #$00 ; give up: state 0
        lda #$00
        ; AC09 STA <$1B,X
        ldy #27
        sta (rX),y
        ; AC0C PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Type 3 attack 2: jump forwards. Not chosen in play: attack 2 is only in the plan table of mission 1 (b5:4609), where no type 3 appears.
; When forced, the test at the start ends it at once (state 0) unless an item of kind 0-$0E is touched. In: X enemy. All registers kept.
enemy_attack_jump:
        ; AC12 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; AC14 LDY #enemy_jump_anim_tbl ; pairs pose, frames
        ldx #<(enemy_jump_anim_tbl)
        stx z:rY
        ldx #>(enemy_jump_anim_tbl)
        stx z:rY+1
        ; AC18 LDA <$1B,X ; jump has started
        ldy #27
        lda (rX),y
        ; AC1B BMI loc_AC5C
        bmi loc_AC5C
        ; AC1D JSR b5_item0f_hit ; b5:68A2 leaves C as the CMPA #$0F at b5:68AE had it when an item is touched, else C is still 0 from the LSLA at $A904
        jsr b5_item0f_hit
        ; AC20 BCS loc_AC2A ; touched
        bcs loc_AC2A
        ; AC22 LDA #$00 ; no jump: state 0. A bullet (kind $0F) comes here too, its hit reaction is lost
        lda #$00
        ; AC24 STA <$1B,X
        ldy #27
        sta (rX),y
        ; AC27 JMP loc_ACB5
        jmp loc_ACB5
loc_AC2A:
        ; AC2A JSR state_begin
        jsr state_begin
        ; AC2D LDA #$08 ; speed preset 8: 2 pixels forwards, 10 up, gravity 0.8
        lda #$08
        ; AC2F JSR far_ballistic_start_fed1
        jsr ballistic_start
        ; AC32 LDA ,X ; +0, low nibble = movement mode
        lda (rX)
        ; AC34 ANDA #$F0 ; movement mode 2: X and height speed with gravity
        and #$F0
        ; AC36 ORA #$02
        ora #$02
        ; AC38 STA ,X
        sta (rX)
        ; AC3A LDA ,Y+ ; first picture with mirror bit
        lda (rY)
        inc z:rY
        bne L795_
        inc z:rY+1
L795_:
        ; AC3C ORA <<3,X
        ldy #3
        ora (rX),y
        ; AC3E STA <<2,X
        ldy #2
        sta (rX),y
        ; AC40 LDA ,Y ; 8 frames
        lda (rY)
        ; AC42 STA <$19,X
        ldy #25
        sta (rX),y
        ; AC45 LDA <$15,X ; b6 of +$15 = in the air
        ldy #21
        lda (rX),y
        ; AC48 ORA #$40
        ora #$40
        ; AC4A STA <$15,X
        ldy #21
        sta (rX),y
        ; AC4D LDA <$13,X ; b6 of +$13 = stands on something of surface $0A-$0C, off during the jump
        ldy #19
        lda (rX),y
        ; AC50 ANDA #$BF
        and #$BF
        ; AC52 STA <$13,X
        ldy #19
        sta (rX),y
        ; AC55 TST <<3,X
        ldy #3
        tax
        lda (rX),y
        sax
        ; AC57 BPL loc_AC5C
        bpl loc_AC5C
        ; AC59 JSR far_speed_x_negate_fec2 ; presets are for facing right, negate the X speed for the left
        jsr speed_x_negate
loc_AC5C:
        ; AC5C DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; AC5F BNE loc_AC79
        bne loc_AC79
        ; AC61 LDA <$18,X
        ldy #24
        lda (rX),y
        ; AC64 CMPA #$02 ; the third and later pictures are the same, step stays at 2
        cmp #$02
        ; AC66 BCC loc_AC6C
        bcs loc_AC6C
        ; AC68 INCA  ; next picture
        inc a
        ; AC69 STA <$18,X
        ldy #24
        sta (rX),y
loc_AC6C:
        ; AC6C LSLA  ; pairs: pose
        asl a
        ; AC6D LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; AC6F ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; AC71 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; AC73 INCA  ; and frames
        inc a
        ; AC74 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; AC76 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
loc_AC79:
        ; AC79 JSR far_obj_move_collide ; move, correct by the map, store the corrected position
        jsr far_s_far_obj_move_collide
        ; AC7C JSR far_obj_move_commit
        jsr far_obj_move_commit
        ; AC7F LDA col_floor ; b7-b4 = stands on normal floor
        lda a:col_floor
        ; AC82 ANDA #$F0
        and #$F0
        ; AC84 BNE loc_ACA0
        bne loc_ACA0
        ; AC86 LDA col_floor2 ; b7-b4 = stands on surface 8-$0C
        lda a:col_floor2
        ; AC89 ANDA #$F0
        and #$F0
        ; AC8B BEQ loc_ACB5
        beq loc_ACB5
        ; AC8D LDA col_surface ; surfaces $0A-$0C (map boxes that stand on the ground): note it in b6 of +$13
        lda a:col_surface
        ; AC90 CMPA #$0A
        cmp #$0A
        rol a
        eor #1
        ror a
        ; AC92 BCS loc_ACA0
        bcs loc_ACA0
        ; AC94 CMPA #$0D
        cmp #$0D
        rol a
        eor #1
        ror a
        ; AC96 BCC loc_ACA0
        bcc loc_ACA0
        ; AC98 LDA <$13,X
        ldy #19
        lda (rX),y
        ; AC9B ORA #$40
        ora #$40
        ; AC9D STA <$13,X
        ldy #19
        sta (rX),y
loc_ACA0:
        ; ACA0 LDA #$04 ; landed: state 4 (crouch, then up)
        lda #$04
        ; ACA2 STA <$1B,X
        ldy #27
        sta (rX),y
        ; ACA5 LDA ,X ; movement mode 1 = direction and speed
        lda (rX)
        ; ACA7 ANDA #$F0
        and #$F0
        ; ACA9 ORA #$01 ; mode 1
        ora #$01
        ; ACAB STA ,X
        sta (rX)
        ; ACAD LDA <$15,X ; b6 of +$15 off: on the ground
        ldy #21
        lda (rX),y
        ; ACB0 ANDA #$BF
        and #$BF
        ; ACB2 STA <$15,X
        ldy #21
        sta (rX),y
loc_ACB5:
        ; ACB5 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Jump kick: attack 3 of type 3, 1 of types 8 and $22, 5 of types 9 and $23. Same course as $AC12 without the item test, the X speed is
; limited to the distance of the target. In: X enemy. All registers kept.
enemy_attack_jump_kick:
        ; ACBF PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; ACC1 LDY #enemy_jump_kick_anim_tbl ; pairs pose, frames
        ldx #<(enemy_jump_kick_anim_tbl)
        stx z:rY
        ldx #>(enemy_jump_kick_anim_tbl)
        stx z:rY+1
        ; ACC5 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; ACC8 BMI loc_ACFF
        bmi loc_ACFF
        ; ACCA JSR state_begin
        jsr state_begin
        ; ACCD LDA #$09 ; speed preset 9: 2 pixels forwards, 9 up, gravity 1.0
        lda #$09
        ; ACCF JSR far_ballistic_start_fed1 ; X speed $0200, height speed $0900, gravity $0100
        jsr ballistic_start
        ; ACD2 LDA ,X
        lda (rX)
        ; ACD4 ANDA #$F0 ; movement mode 2: X and height speed with gravity
        and #$F0
        ; ACD6 ORA #$02
        ora #$02
        ; ACD8 STA ,X
        sta (rX)
        ; ACDA LDA ,Y+ ; first picture with mirror bit
        lda (rY)
        inc z:rY
        bne L796_
        inc z:rY+1
L796_:
        ; ACDC ORA <<3,X
        ldy #3
        ora (rX),y
        ; ACDE STA <<2,X
        ldy #2
        sta (rX),y
        ; ACE0 LDA ,Y
        lda (rY)
        ; ACE2 STA <$19,X
        ldy #25
        sta (rX),y
        ; ACE5 LDA <$15,X ; b6 of +$15 = in the air
        ldy #21
        lda (rX),y
        ; ACE8 ORA #$40
        ora #$40
        ; ACEA STA <$15,X
        ldy #21
        sta (rX),y
        ; ACED LDA <$13,X ; b6 of +$13 off: leaves the surface $0A-$0C
        ldy #19
        lda (rX),y
        ; ACF0 ANDA #$BF
        and #$BF
        ; ACF2 STA <$13,X
        ldy #19
        sta (rX),y
        ; ACF5 JSR enemy_jump_limit_speed ; shorten the jump when the target is near
        jsr enemy_jump_limit_speed
        ; ACF8 TST <<3,X ; facing left: negate the X speed
        ldy #3
        tax
        lda (rX),y
        sax
        ; ACFA BPL loc_ACFF
        bpl loc_ACFF
        ; ACFC JSR far_speed_x_negate_fec2
        jsr speed_x_negate
loc_ACFF:
        ; ACFF DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; AD02 BNE loc_AD1C
        bne loc_AD1C
        ; AD04 LDA <$18,X
        ldy #24
        lda (rX),y
        ; AD07 CMPA #$02 ; the last picture (kick) stays
        cmp #$02
        ; AD09 BCC loc_AD0F
        bcs loc_AD0F
        ; AD0B INCA
        inc a
        ; AD0C STA <$18,X
        ldy #24
        sta (rX),y
loc_AD0F:
        ; AD0F LSLA  ; pairs: pose
        asl a
        ; AD10 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; AD12 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; AD14 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; AD16 INCA  ; and frames
        inc a
        ; AD17 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; AD19 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
loc_AD1C:
        ; AD1C JSR far_obj_move_collide ; move, correct by the map
        jsr far_s_far_obj_move_collide
        ; AD1F JSR far_obj_move_commit ; take the corrected position
        jsr far_obj_move_commit
        ; AD22 LDA col_floor ; normal floor
        lda a:col_floor
        ; AD25 ANDA #$F0
        and #$F0
        ; AD27 BNE loc_AD43
        bne loc_AD43
        ; AD29 LDA col_floor2 ; surface 8-$0C
        lda a:col_floor2
        ; AD2C ANDA #$F0
        and #$F0
        ; AD2E BEQ loc_AD58
        beq loc_AD58
        ; AD30 LDA col_surface ; surface $0A-$0C as at $AC8D; not seen in play
        lda a:col_surface
        ; AD33 CMPA #$0A
        cmp #$0A
        rol a
        eor #1
        ror a
        ; AD35 BCS loc_AD43
        bcs loc_AD43
        ; AD37 CMPA #$0D
        cmp #$0D
        rol a
        eor #1
        ror a
        ; AD39 BCC loc_AD43
        bcc loc_AD43
        ; AD3B LDA <$13,X
        ldy #19
        lda (rX),y
        ; AD3E ORA #$40
        ora #$40
        ; AD40 STA <$13,X
        ldy #19
        sta (rX),y
loc_AD43:
        ; AD43 LDA #$04 ; landed: state 4
        lda #$04
        ; AD45 STA <$1B,X
        ldy #27
        sta (rX),y
        ; AD48 LDA ,X ; movement mode 1 = direction and speed
        lda (rX)
        ; AD4A ANDA #$F0
        and #$F0
        ; AD4C ORA #$01
        ora #$01
        ; AD4E STA ,X
        sta (rX)
        ; AD50 LDA <$15,X ; b6 of +$15 off: on the ground
        ldy #21
        lda (rX),y
        ; AD53 ANDA #$BF
        and #$BF
        ; AD55 STA <$15,X
        ldy #21
        sta (rX),y
loc_AD58:
        ; AD58 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Limit the X speed +$0F of a jump so that it does not fly over the target. In: X enemy. Changes A, B.
; Distance below 8 pixels: straight up, below 16: half the speed
enemy_jump_limit_speed:
        ; AD62 LDA <$3A,X ; X distance to player 1 at +$3A, to player 2 at +$3C
        ldy #58
        lda (rX),y
        ; AD65 LDB <$14,X
        tax
        ldy #20
        lda (rX),y
        sta z:rB
        sax
        ; AD68 BITB #$40 ; b6 of +$14 = the target is player 2
        tax
        lda z:rB
        and #$40
        sax
        ; AD6A BEQ loc_AD6F
        beq loc_AD6F
        ; AD6C LDA <$3C,X
        ldy #60
        lda (rX),y
loc_AD6F:
        ; AD6F CMPA #$10 ; far enough: full speed
        cmp #$10
        rol a
        eor #1
        ror a
        ; AD71 BCC loc_AD84
        bcc loc_AD84
        ; AD73 CMPA #$08
        cmp #$08
        rol a
        eor #1
        ror a
        ; AD75 BCS loc_AD7F
        bcs loc_AD7F
        ; AD77 LDD <<$0F,X ; half of it; the speed is still positive here
        ldy #16
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; AD79 LSRA
        lsr a
        ; AD7A RORB
        ror z:rB
        ; AD7B STD <<$0F,X
        ldy #15
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; AD7D BRA loc_AD84
        bra loc_AD84
loc_AD7F:
        ; AD7F LDD #$0000 ; straight up
        stz z:rB
        lda #$00
        ; AD82 STD <<$0F,X
        ldy #15
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
loc_AD84:
        ; AD84 RTS
        rts

; Types 4-7 attack 1: lift the player (+$2D, already in state $0C since the start of the wind-up) and throw him behind, 4 pictures of
; 4 frames. In: X enemy. Out: player state 1 with reaction 7 and 4 energy points less, enemy state 0.
enemy_attack_throw:
        ; AD85 LDY #enemy_throw_anim_tbl
        ldx #<(enemy_throw_anim_tbl)
        stx z:rY
        ldx #>(enemy_throw_anim_tbl)
        stx z:rY+1
        ; AD89 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; AD8C BMI loc_ADB8
        bmi loc_ADB8
        ; AD8E JSR state_begin
        jsr state_begin
        ; AD91 LDA ,Y+ ; first picture
        lda (rY)
        inc z:rY
        bne L797_
        inc z:rY+1
L797_:
        ; AD93 ORA <<3,X
        ldy #3
        ora (rX),y
        ; AD95 STA <<2,X
        ldy #2
        sta (rX),y
        ; AD97 LDA ,Y
        lda (rY)
        ; AD99 STA <$19,X
        ldy #25
        sta (rX),y
        ; AD9C LDA #$98 ; sound $98
        lda #$98
        ; AD9E JSR far_sound_play
        jsr sound_play
        ; ADA1 LDY <$2D,X ; Y = player
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; ADA5 LDA <$21,Y ; the player drops his item
        ldy #33
        lda (rY),y
        ; ADA8 BEQ loc_ADB8
        beq loc_ADB8
        ; ADAA PSHS X
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ; ADAC TFR Y,X
        ldx z:rY
        stx z:rX
        ldx z:rY+1
        stx z:rX+1
        ; ADAE JSR item_release ; item in Y
        jsr item_release
        ; ADB1 LDA #$01 ; item state 1: flies off
        lda #$01
        ; ADB3 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; ADB6 PULS X
        plx
        stx z:rX+1
        plx
        stx z:rX
loc_ADB8:
        ; ADB8 DEC <$19,X ; picture still running
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; ADBB BNE loc_AE0A
        beq *+5
        jmp loc_AE0A
        ; ADBD INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; ADC0 LDA <$18,X
        ldy #24
        lda (rX),y
        ; ADC3 CMPA #$04
        cmp #$04
        rol a
        eor #1
        ror a
        ; ADC5 BCS loc_ADCE
        bcs loc_ADCE
        ; ADC7 LDA #$00 ; after the fourth picture: state 0 (reached one step early, see $ADEC)
        lda #$00
        ; ADC9 STA <$1B,X
        ldy #27
        sta (rX),y
        ; ADCC BRA loc_AE0A
        jmp loc_AE0A
loc_ADCE:
        ; ADCE LSLA  ; pairs: pose
        asl a
        ; ADCF LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; ADD1 ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; ADD3 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; ADD5 INCA  ; and frames
        inc a
        ; ADD6 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; ADD8 STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; ADDB LDA <$18,X
        ldy #24
        lda (rX),y
        ; ADDE CMPA #$03 ; fourth picture: let go
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; ADE0 BNE loc_AE0A
        bne loc_AE0A
        ; ADE2 LDD #$0010 ; player is put 16 pixels behind the enemy: +16 when he looks left (b7 of +3 set)
        ldx #$10
        stx z:rB
        lda #$00
        ; ADE5 TST <<3,X
        ldy #3
        tax
        lda (rX),y
        sax
        ; ADE7 BMI loc_ADEC
        bmi loc_ADEC
        ; ADE9 LDD #$FFF0
        ldx #$F0
        stx z:rB
        lda #$FF
loc_ADEC:
        ; ADEC INC <$18,X ; step 4, so the next timer end closes the attack
        ldy #24
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
        ; ADEF LDY <$2D,X
        tax
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        sax
        ; ADF3 ADDD <<4,X ; X of the player
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; ADF5 STD <<4,Y ; +4 = X of the player
        ldy #4
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; ADF7 LDA #$01 ; state 1 = knocked down
        lda #$01
        ; ADF9 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; ADFC LDA #$07 ; reaction 7 = thrown, 40 pixels up in two steps
        lda #$07
        ; ADFE STA <$22,Y
        ldy #34
        sta (rY),y
        ; AE01 LDA #$04 ; 4 energy points
        lda #$04
        ; AE03 JSR obj_damage_partner
        jsr obj_damage_partner
        ; AE06 LDA <<3,X ; the player looks the same way as the enemy, so reaction 7 carries him on backwards
        ldy #3
        lda (rX),y
        ; AE08 STA <<3,Y
        ldy #3
        sta (rY),y
loc_AE0A:
        ; AE0A RTS
        rts

; Attack 4 of types 8 and $22, used on a dazed or held player: pictures $2C-$2E (3, 3, 8 frames), stub for b5:76B0. Not while carrying weapon 2
enemy_t8_attack4:
        ; AE13 JSR bank5_or
        jsr far_s_bank5_or
        ; AE16 JSR v_enemy_attack_2c ; vector to b5:76B0
        jsr enemy_attack_2c
        ; AE19 JSR bank0_select
        jsr far_s_bank0_select
        ; AE1C RTS
        rts
