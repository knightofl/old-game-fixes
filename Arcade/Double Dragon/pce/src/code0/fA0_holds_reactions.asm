; CODE0: translated from the arcade code A3A1 - A8DA

; State $0C and others: this object is invisible, the picture of the partner (+$2D) shows both. Held by an enemy of type 3 (front)
; or by the types 4-7. In: X object. Ends with state 0 when the partner no longer holds. Also entered for the unused states
; $0E, $10, $12-$15 and $17 of a player and 9, $0E, $0F of an enemy (they fall back to 0 if the partner does not hold).
obj_state_partner_hidden:
        ; A3A1 LDA #$7F ; $7F = invisible
        lda #$7F
        ; A3A3 STA <<2,X
        ldy #2
        sta (rX),y
        ; A3A5 LDY <$2D,X ; Y = partner
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; A3A9 LDA <$1B,Y
        ldy #27
        lda (rY),y
        ; A3AC ANDA #$7F
        and #$7F
        ; A3AE CMPA #$08 ; partner state 8 = attack out of the hold: stay
        cmp #$08
        ; A3B0 BEQ loc_A3D4
        beq loc_A3D4
        ; A3B2 CMPA #$06 ; state 6 = holds from the front: stay
        cmp #$06
        ; A3B4 BEQ loc_A3D4
        beq loc_A3D4
        ; A3B6 CMPA #$0A ; state $0A = partner is held himself (this object holds him from behind): stay
        cmp #$0A
        ; A3B8 BEQ loc_A3D4
        beq loc_A3D4
        ; A3BA CMPA #$07 ; state 7 (attack) counts only for types 4-7 with attack 1 (the throw at $AD85)
        cmp #$07
        ; A3BC BNE loc_A3CF
        bne loc_A3CF
        ; A3BE LDA <<1,Y ; types 4-7
        ldy #1
        lda (rY),y
        ; A3C0 CMPA #$04
        cmp #$04
        ; A3C2 BCS loc_A3CF
        bcc loc_A3CF
        ; A3C4 CMPA #$08
        cmp #$08
        ; A3C6 BCC loc_A3CF
        bcs loc_A3CF
        ; A3C8 LDA <$1E,Y ; +$1E = attack number, 1 = grab and throw
        ldy #30
        lda (rY),y
        ; A3CB CMPA #$01
        cmp #$01
        ; A3CD BEQ loc_A3D4
        beq loc_A3D4
loc_A3CF:
        ; A3CF LDA #$00 ; state 0
        lda #$00
        ; A3D1 STA <$1B,X
        ldy #27
        sta (rX),y
loc_A3D4:
        ; A3D4 RTS
        rol a
        eor #1
        ror a
        rts

; First frame of states $0F and $11: drop a heavy item, take off, turn the heading into a start speed.
; In: X player, +$0D heading (0 up, $40 right, $80 down, $C0 left). Out: movement mode 2 with speeds and gravity, b6 of +$15, step +$18.
obj_airborne_begin:
        ; A56F LEAS <<-1,S
        phx
        ; A571 LDA <$1B,X ; b7 = done before
        ldy #27
        lda (rX),y
        ; A574 BMI loc_A5F1 ; done before
        bpl *+5
        jmp loc_A5F1
        ; A576 JSR state_begin ; clears step and timer
        jsr far_s_state_begin
        ; A579 LDY #weapon_plain_pose_tbl ; only the heavy item codes 3, 5 and 6 (0 in the table at $8BF0) are dropped here, the others in the third picture
        ldx #<(weapon_plain_pose_tbl)
        stx z:rY
        ldx #>(weapon_plain_pose_tbl)
        stx z:rY+1
        ; A57D LDA <$21,X ; +$21 = code of the carried item
        ldy #33
        lda (rX),y
        ; A580 CMPA #$07 ; code 7 and up: beyond the table
        cmp #$07
        ; A582 BCC loc_A595
        bcs loc_A595
        ; A584 LDA A,Y
        tay
        lda (rY),y
        ; A586 BNE loc_A595 ; light item: keep it for now
        bne loc_A595
        ; A588 LDA <$21,X ; heavy item: seen seldom, a player with one must walk over an edge (climbing is not possible with it)
        ldy #33
        lda (rX),y
        ; A58B BEQ loc_A595
        beq loc_A595
        ; A58D JSR item_release
        rol a
        eor #1
        ror a
        jsr far_s_item_release
        ; A590 LDA #$01 ; item state 1: flies off
        lda #$01
        ; A592 STA <$1B,Y
        ldy #27
        sta (rY),y
loc_A595:
        ; A595 LDA ,X
        lda (rX)
        ; A597 ANDA #$F0 ; movement mode 2 = X and height speed with gravity
        and #$F0
        ; A599 ORA #$02
        ora #$02
        ; A59B STA ,X
        sta (rX)
        ; A59D LDA <$15,X ; b6 of +$15 = in the air
        ldy #21
        lda (rX),y
        ; A5A0 ORA #$40
        ora #$40
        ; A5A2 STA <$15,X
        ldy #21
        sta (rX),y
        ; A5A5 LDB <<$0D,X ; heading / 32 = one of 8 directions
        ldy #13
        lda (rX),y
        sta z:rB
        ; A5A7 LSRB
        lsr z:rB
        ; A5A8 LSRB
        lsr z:rB
        ; A5A9 LSRB
        lsr z:rB
        ; A5AA LSRB
        lsr z:rB
        ; A5AB LSRB  ; B = 0-7, 0 = up, 2 = right, 4 = down, 6 = left
        lsr z:rB
        ; A5AC LDY #obj_airborne_dir_tbl
        ldx #<(obj_airborne_dir_tbl)
        stx z:rY
        ldx #>(obj_airborne_dir_tbl)
        stx z:rY+1
        ; A5B0 LDA <$32,X ; b0, b1 of +$32 = 0 right, 1 left, 2 without X speed
        ldy #50
        lda (rX),y
        ; A5B3 ANDA #$FC
        and #$FC
        ; A5B5 ORA B,Y
        ldy z:rB
        ora (rY),y
        ; A5B7 STA <$32,X ; +$32 keeps its other bits
        ldy #50
        sta (rX),y
        ; A5BA LDY #obj_airborne_depth_tbl ; jump of 16 pixels in depth for headings with an up or down part: clears the edge
        ldx #<(obj_airborne_depth_tbl)
        stx z:rY
        ldx #>(obj_airborne_depth_tbl)
        stx z:rY+1
        ; A5BE LSLB  ; word index
        asl z:rB
        ; A5BF LDD B,Y
        ldy z:rB
        lda (rY),y
        tax
        iny
        lda (rY),y
        sta z:rB
        txa
        ; A5C1 ADDD <<6,X ; +6 = depth
        tax
        clc
        lda z:rB
        ldy #7
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; A5C3 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A5C5 LDY #obj_airborne_speed_tbl
        ldx #<(obj_airborne_speed_tbl)
        stx z:rY
        ldx #>(obj_airborne_speed_tbl)
        stx z:rY+1
        ; A5C9 LDA <$32,X ; A = direction 0-2
        ldy #50
        lda (rX),y
        ; A5CC ANDA #$03
        and #$03
        ; A5CE STA ,S
        tsx
        sta a:$2101+0,x
        ; A5D0 LSLA  ; 3 words = 6 bytes per direction
        asl a
        ; A5D1 ADDA ,S
        tsx
        clc
        adc a:$2101+0,x
        ; A5D3 LSLA
        asl a
        ; A5D4 LEAY A,Y
        clx
        tay
        bpl L782_
        dex
L782_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; A5D6 LDD ,Y++ ; X speed, +$0F
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L783_
        inc z:rY+1
L783_:
        inc z:rY
        bne L784_
        inc z:rY+1
L784_:
        ; A5D8 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A5DA LDD ,Y++ ; height speed, +$11
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L785_
        inc z:rY+1
L785_:
        inc z:rY
        bne L786_
        inc z:rY+1
L786_:
        ; A5DC STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A5DF LDD ,Y ; gravity, +$0D (the heading is overwritten)
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; A5E1 STD <<$0D,X
        ldy #13
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; A5E3 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; A5E6 ANDA #$7F
        and #$7F
        ; A5E8 CMPA #$11 ; state $11 = start of a fall
        cmp #$11
        ; A5EA BEQ loc_A5F1
        beq loc_A5F1
        ; A5EC LDA #$02 ; never executed: only for a fall that begins in state $0F, but every caller sets $11 (b1:4F5C, $8D8B, $B207)
        lda #$02
        ; A5EE STA <$18,X
        ldy #24
        sta (rX),y
loc_A5F1:
        ; A5F1 LEAS <<1,S
        plx
        ; A5F3 RTS
        rts

; States $0F and $11 of a player: falling without floor. In: X player. $11 becomes $0F when the third picture starts.
; Short fall (still $11): lands on the feet, state 4. Long fall ($0F): lands lying down, state 5. Items of kind 0, 3, 4 in the way knock him down.
obj_state_airborne:
        ; A61E PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; A620 JSR obj_airborne_begin ; start values on the first frame
        jsr obj_airborne_begin
        ; A623 LDY #obj_airborne_anim_tbl ; pairs pose, frames
        ldx #<(obj_airborne_anim_tbl)
        stx z:rY
        ldx #>(obj_airborne_anim_tbl)
        stx z:rY+1
        ; A627 INC <$19,X ; the timer counts up here
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; A62A LDA <$18,X ; step 2 is reached 16 calls after the start
        ldy #24
        lda (rX),y
        ; A62D CMPA #$02 ; every frame of step 2
        cmp #$02
        ; A62F BNE loc_A64C
        bne loc_A64C
        ; A631 LDB <$1B,X ; b7 = initialised, kept
        tax
        ldy #27
        lda (rX),y
        sta z:rB
        sax
        ; A634 ANDB #$80
        tax
        lda z:rB
        and #$80
        sta z:rB
        sax
        ; A636 ORB #$0F ; state $0F: now a long fall, b7 kept so it does not start again
        tax
        lda z:rB
        ora #$0F
        sta z:rB
        sax
        ; A638 STB <$1B,X
        tax
        lda z:rB
        ldy #27
        sta (rX),y
        sax
        ; A63B PSHS Y,A ; A = step
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; A63D LDA <$21,X
        ldy #33
        lda (rX),y
        ; A640 BEQ loc_A64A ; empty hands
        beq loc_A64A
        ; A642 JSR item_release
        rol a
        eor #1
        ror a
        jsr far_s_item_release
        ; A645 LDA #$01 ; item state 1: flies off
        lda #$01
        ; A647 STA <$1B,Y
        ldy #27
        sta (rY),y
loc_A64A:
        ; A64A PULS A,Y
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
loc_A64C:
        ; A64C LSLA  ; picture and time of this step
        asl a
        ; A64D LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; A64F ORB <<3,X
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; A651 STB <<2,X ; +2 = picture
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; A653 INCA
        inc a
        ; A654 LDA A,Y
        tay
        lda (rY),y
        ; A656 CMPA <$19,X ; frames of this step not over yet
        ldy #25
        cmp (rX),y
        ; A659 BCC loc_A668
        bcs loc_A668
        ; A65B CLR <$19,X ; next step
        ldy #25
        cla
        sta (rX),y
        ; A65E LDA <$18,X
        ldy #24
        lda (rX),y
        ; A661 CMPA #$04 ; the last picture stays
        cmp #$04
        ; A663 BCC loc_A668
        bcs loc_A668
        ; A665 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_A668:
        ; A668 JSR move_with_map ; move by the speeds and correct by the map
        jsr move_with_map
        ; A66B LDA col_floor ; b7-b4 of $0B4D = stands on normal floor
        lda a:col_floor
        ; A66E ANDA #$F0
        and #$F0
        ; A670 BNE loc_A679 ; stands on normal floor
        bne loc_A679
        ; A672 LDA col_floor2 ; floor of surface 8-$0C. Original bug: its bits are b7-b4 too (b4:44F7), $F0 was meant as at $8FDC; $0F is never set
        lda a:col_floor2
        ; A675 ANDA #$0F ; always 0
        and #$0F
        ; A677 BEQ loc_A690
        beq loc_A690
loc_A679:
        ; A679 LDA <$1B,X ; how long was the fall
        ldy #27
        lda (rX),y
        ; A67C ANDA #$7F
        and #$7F
        ; A67E CMPA #$0F ; $0F = more than two pictures
        cmp #$0F
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; A680 BEQ loc_A686
        beq loc_A686
        ; A682 LDA #$04 ; short fall: state 4 (crouches and gets up)
        lda #$04
        ; A684 BRA loc_A68D
        bra loc_A68D
loc_A686:
        ; A686 LDA #$01 ; long fall: state 5 (lying), reaction 1 = no change of the facing
        lda #$01
        ; A688 STA <$22,X
        ldy #34
        sta (rX),y
        ; A68B LDA #$05 ; 5 = lying
        lda #$05
loc_A68D:
        ; A68D STA <$1B,X
        ldy #27
        sta (rX),y
loc_A690:
        ; A690 LDA <$34,X ; b7 of +$34 = touches an item, +$35 = that item
        ldy #52
        lda (rX),y
        ; A693 BPL loc_A6BE ; no contact
        bpl loc_A6BE
        ; A695 LDU <$35,X
        ldy #53
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; A698 LDA <$17,U ; item kinds 0, 3 and 4 only (heavy ones)
        ldy #23
        lda (rU),y
        ; A69B CMPA #$05
        cmp #$05
        rol a
        eor #1
        ror a
        ; A69D BCC loc_A6BE
        bcc loc_A6BE
        ; A69F LDY #obj_airborne_item_tbl
        ldx #<(obj_airborne_item_tbl)
        stx z:rY
        ldx #>(obj_airborne_item_tbl)
        stx z:rY+1
        ; A6A3 LDA A,Y
        tay
        lda (rY),y
        ; A6A5 BNE loc_A6BE ; light item: no effect
        bne loc_A6BE
        ; A6A7 LDA #$01 ; knocked down: state 1, reaction 0
        lda #$01
        ; A6A9 STA <$1B,X
        ldy #27
        sta (rX),y
        ; A6AC LDA #$00 ; 0 = thrown backwards
        lda #$00
        ; A6AE STA <$22,X
        ldy #34
        sta (rX),y
        ; A6B1 LDA #$06 ; the item goes to state 6 = pushed away
        lda #$06
        ; A6B3 STA <$1B,U
        ldy #27
        sta (rU),y
        ; A6B6 LDA #$40 ; heading $40 or $C0: right when he looks left, so away from behind him
        lda #$40
        ; A6B8 ORA <<3,X
        ldy #3
        ora (rX),y
        ; A6BA EORA #$80
        eor #$80
        ; A6BC STA <<$0D,U ; store as heading +$0D of the item
        ldy #13
        sta (rU),y
loc_A6BE:
        ; A6BE PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Stub for b1:5EDE: bounce at walls, on the floor bounce or go to state 5 (lying). In: X object. The carry is not used by the caller.
obj_knocked_land:
        ; A8A4 JSR bank1_push
        jsr bank1_push
        ; A8A7 JSR v_knockback_bounce
        jsr far_s_knockback_bounce
        ; A8AA PSHS CC
        ; A8AC JSR bank1_pop
        jsr bank1_pop
        ; A8AF PULS CC,PC
        rts

; Stub for b5:6730: player X picks up, kicks or is hit by the item he touches
player_touch_item:
        ; A8BC JSR bank5_or
        jsr bank5_or
        ; A8BF JSR v_player_item_contact
        jsr player_item_contact
        ; A8C2 JSR bank0_select
        jsr bank0_select
        ; A8C5 RTS
        rts

; Stub for b5:6DD0: kills player X when the BCD timer at $0E5D is 0
player_time_over_stub:
        ; A8D1 JSR bank5_or
        jsr bank5_or
        ; A8D4 JSR v_player_time_over
        jsr player_time_over
        ; A8D7 JSR bank0_select
        jsr bank0_select
        ; A8DA RTS
        rts
