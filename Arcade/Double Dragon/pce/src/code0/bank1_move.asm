; CODE0: translated from the arcade code b1:529F - b1:6500

; One step of X: add its speed, then run the map collision. In: X object. The object gets the uncorrected position; obj_move_commit
; takes the corrected one, obj_move_undo the old one. Results: col_* and the copy at $0DEB-$0DF4. All registers kept.
obj_move_collide:
        ; b1:529F PSHS U,Y,X,DP,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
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
        pha
        ; b1:52A1 LDA stage_flags
        lda a:stage_flags
        ; b1:52A4 BMI b1_loc_52A9 ; boss is gone: enemies may leave the picture
        bmi b1_loc_52A9
        ; b1:52A6 JSR enemy_offscreen ; turns back or removes an enemy outside the picture
        jsr far_s_enemy_offscreen
b1_loc_52A9:
        ; b1:52A9 LDU #col_old_x ; U = query for the map
        ldx #<(col_old_x)
        stx z:rU
        ldx #>(col_old_x)
        stx z:rU+1
        ; b1:52AC LDY #move_old ; move_old = copy for obj_move_undo
        ldx #<(move_old)
        stx z:rY
        ldx #>(move_old)
        stx z:rY+1
        ; b1:52B0 LDD <<4,X ; old position: collision input and copy for undo
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:52B2 STD ,U++
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L272_
        inc z:rU+1
L272_:
        inc z:rU
        bne L273_
        inc z:rU+1
L273_:
        ; b1:52B4 STD ,Y++
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        inc z:rY
        bne L274_
        inc z:rY+1
L274_:
        inc z:rY
        bne L275_
        inc z:rY+1
L275_:
        ; b1:52B6 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:52B8 STD ,U++
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L276_
        inc z:rU+1
L276_:
        inc z:rU
        bne L277_
        inc z:rU+1
L277_:
        ; b1:52BA STD ,Y++
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        inc z:rY
        bne L278_
        inc z:rY+1
L278_:
        inc z:rY
        bne L279_
        inc z:rY+1
L279_:
        ; b1:52BC LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:52BE STD ,U++
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L280_
        inc z:rU+1
L280_:
        inc z:rU
        bne L281_
        inc z:rU+1
L281_:
        ; b1:52C0 STD ,Y++
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        inc z:rY
        bne L282_
        inc z:rY+1
L282_:
        inc z:rY
        bne L283_
        inc z:rY+1
L283_:
        ; b1:52C2 JSR far_object_move ; add the speed to the position
        jsr far_s_far_object_move
        ; b1:52C5 JSR clamp_y_mission_x0f ; limits for single places of missions 2 and 3
        jsr clamp_y_mission_x0f
        ; b1:52C8 JSR clamp_y_final
        jsr clamp_y_final
        ; b1:52CB LDD #$0020 ; x is kept at $20 and above
        ldx #$20
        stx z:rB
        lda #$00
        ; b1:52CE CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L284_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L284_:
        ; b1:52D1 BCS b1_loc_52E1 ; above $20: ok
        bcc b1_loc_52E1
        ; b1:52D3 STD <<4,X ; not seen in play: only the start of mission 0 has x near $20
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:52D5 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b1:52D8 BITA #$40 ; in the air: no x speed any more
        bit #$40
        ; b1:52DA BEQ b1_loc_52E1
        beq b1_loc_52E1
        ; b1:52DC LDD #$0000
        stz z:rB
        lda #$00
        ; b1:52DF STD <<$0F,X ; +$0F = x speed
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b1_loc_52E1:
        ; b1:52E1 LDD <<4,X ; new position
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:52E3 STD ,U++ ; rest of the query: new x, y, z, facing
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L285_
        inc z:rU+1
L285_:
        inc z:rU
        bne L286_
        inc z:rU+1
L286_:
        ; b1:52E5 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:52E7 STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L287_
        inc z:rU+1
L287_:
        inc z:rU
        bne L288_
        inc z:rU+1
L288_:
        ; b1:52E9 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:52EB STD ,U++
        sta (rU)
        lda z:rB
        ldy #1
        sta (rU),y
        inc z:rU
        bne L289_
        inc z:rU+1
L289_:
        inc z:rU
        bne L290_
        inc z:rU+1
L290_:
        ; b1:52ED LDA <<3,X ; only b7 = mirrored
        ldy #3
        lda (rX),y
        ; b1:52EF ANDA #$80
        and #$80
        ; b1:52F1 STA ,U+
        sta (rU)
        inc z:rU
        bne L291_
        inc z:rU+1
L291_:
        ; b1:52F3 JSR far_load_hitbox ; probe points for the pose
        jsr load_hitbox
        ; b1:52F6 JSR far_col_map_check ; collision test of bank 4
        jsr far_s_far_col_map_check
        ; b1:52F9 LDU #col_save_end ; copied downwards: PSHU
        ldx #<(col_save_end)
        stx z:rU
        ldx #>(col_save_end)
        stx z:rU+1
        ; b1:52FC LDX #col_object ; copies the results $0B4A-$0B53 to $0DEB-$0DF4
        ldx #<(col_object)
        stx z:rX
        ldx #>(col_object)
        stx z:rX+1
b1_loc_52FF:
        ; b1:52FF LDD ,--X
        tay
        sec
        lda z:rX
        sbc #2
        sta z:rX
        bcs L292_
        dec z:rX+1
L292_:
        tya
        ldy #1
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5301 PSHU B,A
        tay
        sec
        lda z:rU
        sbc #2
        sta z:rU
        bcs L293_
        dec z:rU+1
L293_:
        tya
        sta z:rT
        ldy #0
        lda z:rT
        sta (rU),y
        ldy #1
        lda z:rB
        sta (rU),y
        ; b1:5303 CMPX #$0B4A
        ldx z:rX+1
        cpx #$0B
        bne L294_
        ldx z:rX
        cpx #$4A
L294_:
        ; b1:5306 BNE b1_loc_52FF ; 10 bytes
        bne b1_loc_52FF
        ; b1:5308 PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
        pla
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
        plx
        stx z:rU+1
        plx
        stx z:rU
        ldy z:rT
        phy
        plp
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; For all 9 enemies in play: distance to each player, and entry into the near / far lists of that player.
enemies_measure:
        ; b1:56F5 LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; b1:56F8 CLR enemy_index ; number of the enemy, goes into the lists
        stz a:enemy_index
        ; b1:56FB CLR <near_p1_n ; empty lists; each holds pairs (distance, enemy number)
        stz z:near_p1_n
        ; b1:56FD CLR <far_p1_n
        stz z:far_p1_n
        ; b1:56FF CLR <near_p2_n
        stz z:near_p2_n
        ; b1:5701 CLR <far_p2_n
        stz z:far_p2_n
b1_loc_5703:
        ; b1:5703 LDA ,X ; b7 active and b6 in play are both needed
        lda (rX)
        ; b1:5705 ANDA #$C0
        and #$C0
        ; b1:5707 CMPA #$C0
        cmp #$C0
        ; b1:5709 BNE b1_loc_5716
        bne b1_loc_5716
        ; b1:570B LDY #measure_mask_tbl
        ldx #<(measure_mask_tbl)
        stx z:rY
        ldx #>(measure_mask_tbl)
        stx z:rY+1
        ; b1:570F LDA <player_mask
        lda z:player_mask
        ; b1:5711 ANDA #$03
        and #$03
        ; b1:5713 LSLA
        asl a
        ; b1:5714 JSR [A,Y] ; measure and enter it into a list
        tax
        jsr JT_b1_5714
b1_loc_5716:
        ; b1:5716 LDB #$55 ; size of an enemy record is $55, not $5E
        ldx #$55
        stx z:rB
        ; b1:5718 ABX
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L312_
        inc z:rX+1
L312_:
        txa
        ; b1:5719 INC enemy_index
        inc a:enemy_index
        ; b1:571C LDA enemy_index
        lda a:enemy_index
        ; b1:571F CMPA #$09 ; nine records
        cmp #$09
        ; b1:5721 BCS b1_loc_5703
        bcc b1_loc_5703
        ; b1:5723 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; No player in the game.
measure_none:
        ; b1:572C RTS  ; not reached: the game loop ends when nobody plays
        rts

; Only player 2.
measure_p2:
        ; b1:5738 LDY #player2 ; rare: only after player 1 has run out of lives and player 2 goes on
        ldx #<(player2)
        stx z:rY
        ldx #>(player2)
        stx z:rY+1
        ; b1:573C JSR enemy_measure_player
        jsr far_s_enemy_measure_player
        ; b1:573F JSR far_rank_add_p2 ; list of player 2
        jsr far_s_far_rank_add_p2
        ; b1:5742 RTS
        rts

; In: X enemy. Copy its distances and side bits for the player it is after to target_*, and his address to target_obj.
enemy_load_target:
        ; b1:5BFD LDD #$03A2 ; first assume player 1
        ldx #$A2
        stx z:rB
        lda #$03
        ; b1:5C00 STD target_obj
        sta a:target_obj
        ldx z:rB
        stx a:target_obj+1
        ; b1:5C03 LDA <$3A,X ; |dx| to player 1
        ldy #58
        lda (rX),y
        ; b1:5C06 STA target_dx
        sta a:target_dx
        ; b1:5C09 LDA <$3B,X ; |dy|
        ldy #59
        lda (rX),y
        ; b1:5C0C STA target_dy
        sta a:target_dy
        ; b1:5C0F LDA <$13,X ; side bits b1-b0; the other bits of +$13 come along
        ldy #19
        lda (rX),y
        ; b1:5C12 STA target_side
        sta a:target_side
        ; b1:5C15 LDA <$14,X
        ldy #20
        lda (rX),y
        ; b1:5C18 BITA #$40 ; b6 = after player 2
        tax
        and #$40
        sax
        ; b1:5C1A BEQ b1_loc_5C31
        beq b1_loc_5C31
        ; b1:5C1C STA target_side ; player 2: side bits from +$14
        sta a:target_side
        ; b1:5C1F LDD #$0400
        stz z:rB
        lda #$04
        ; b1:5C22 STD target_obj
        sta a:target_obj
        ldx z:rB
        stx a:target_obj+1
        ; b1:5C25 LDA <$3C,X ; |dx| to player 2
        ldy #60
        lda (rX),y
        ; b1:5C28 STA target_dx
        sta a:target_dx
        ; b1:5C2B LDA <$3D,X ; |dy|
        ldy #61
        lda (rX),y
        ; b1:5C2E STA target_dy
        sta a:target_dy
        tax
b1_loc_5C31:
        ; b1:5C31 RTS
        rts

; Conveyor belts of mission 1 (from view_x $750 on, scroll_mode 3): floor kind 9 carries X by 1 pixel per call, players and enemies.
; Called for each object in each of its updates, after floor_probe. Also starts and stops the noise of the belt.
floor_conveyor:
        ; b1:5C88 LDA <mission
        lda z:mission
        ; b1:5C8A CMPA #$01 ; only mission 1
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5C8C BNE b1_loc_5CED
        beq *+5
        jmp b1_loc_5CED
        ; b1:5C8E LDA scroll_mode
        lda a:scroll_mode
        ; b1:5C91 CMPA #$03 ; area with free scrolling
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5C93 BNE b1_loc_5CED
        beq *+5
        jmp b1_loc_5CED
        ; b1:5C95 LDA col_floor2 ; not on a floor of the kinds 8-$0C: noise off
        lda a:col_floor2
        ; b1:5C98 ANDA #$F0
        and #$F0
        ; b1:5C9A BEQ belt_noise_off ; no
        beq belt_noise_off
        ; b1:5C9C LDA col_surface
        lda a:col_surface
        ; b1:5C9F CMPA #$09 ; 9 = belt (map box b4:587B, x $830-$887)
        cmp #$09
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:5CA1 BNE belt_noise_off
        bne belt_noise_off
        ; b1:5CA3 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5CA5 CMPD #$0125 ; y not above $125
        cmp #$01
        bne L335_
        ldx z:rB
        cpx #$25
L335_:
        ; b1:5CA9 BCS b1_loc_5CB0
        bcc b1_loc_5CB0
        ; b1:5CAB LDD #$0125
        ldx #$25
        stx z:rB
        lda #$01
        ; b1:5CAE STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b1_loc_5CB0:
        ; b1:5CB0 LDD <<4,X ; carried to the right
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5CB2 ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b1:5CB5 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5CB7 LDA lift_door_ctl ; no noise while the lift door moves
        lda a:lift_door_ctl
        ; b1:5CBA BITA #$20
        tax
        and #$20
        sax
        ; b1:5CBC BNE b1_loc_5CED
        bne b1_loc_5CED
        ; b1:5CBE LDA gate_flags
        lda a:gate_flags
        ; b1:5CC1 ANDA #$04 ; lift event over
        and #$04
        ; b1:5CC3 BNE b1_loc_5CED
        bne b1_loc_5CED
        ; b1:5CC5 LDA stage_flags ; last enemy gone
        lda a:stage_flags
        ; b1:5CC8 BMI b1_loc_5CED
        bmi b1_loc_5CED
        ; b1:5CCA LDA #$0F ; sound $0F: on the moving floor
        lda #$0F
        ; b1:5CCC JSR b1_sound_play
        jsr far_s_b1_sound_play
        ; b1:5CCF RTS
        rts
belt_noise_off:
        ; b1:5CD0 LDA lift_door_ctl ; not on the belt: noise off, under the same conditions
        lda a:lift_door_ctl
        ; b1:5CD3 BITA #$20
        tax
        and #$20
        sax
        ; b1:5CD5 BNE b1_loc_5CED
        bne b1_loc_5CED
        ; b1:5CD7 LDA gate_flags
        lda a:gate_flags
        ; b1:5CDA ANDA #$04
        and #$04
        ; b1:5CDC BNE b1_loc_5CED
        bne b1_loc_5CED
        ; b1:5CDE LDA stage_flags ; last enemy gone
        lda a:stage_flags
        ; b1:5CE1 BMI b1_loc_5CED
        bmi b1_loc_5CED
        ; b1:5CE3 LDA sign_active ; the go sign sounds now: leave it alone
        lda a:sign_active
        ; b1:5CE6 BNE b1_loc_5CED
        bne b1_loc_5CED
        ; b1:5CE8 LDA #$FE ; $FE = stop the effect channel. Sent on every update of every object off the belt: other effects and the belt noise of another object are cut off (bug)
        lda #$FE
        ; b1:5CEA STA IO_SOUNDLATCH
        jsr snd_cmd
b1_loc_5CED:
        ; b1:5CED RTS
        rts

; Floor kind 4 (holes: end of the belts in mission 1, broken bridge at $BCC and $E1C in mission 2). In: X, collision result of floor_probe.
; Out: carry set = X falls, state $0B.
floor_pit_4:
        ; b1:5CEE LDA col_surface
        lda a:col_surface
        ; b1:5CF1 CMPA #$04 ; not a hole
        cmp #$04
        ; b1:5CF3 LBNE floor_effect_no
        beq *+5
        jmp floor_effect_no
        ; b1:5CF7 LDA <$4B,X ; enemy: number of the entrance, 4 and 6 leap in over the hole. A player has the last score digits here, never 4 or 6
        ldy #75
        lda (rX),y
        ; b1:5CFA CMPA #$04 ; +$4B = 4 or 6: ignored
        cmp #$04
        ; b1:5CFC BEQ floor_effect_no
        bne *+5
        jmp floor_effect_no
        ; b1:5CFE CMPA #$06 ; entrance 6
        cmp #$06
        ; b1:5D00 BEQ floor_effect_no
        bne *+5
        jmp floor_effect_no
floor_pit_common:
        ; b1:5D02 CLR col_surface ; used up; common part, also for floor kind 6
        stz a:col_surface
        ; b1:5D05 JSR floor_effect_blocked
        jsr far_s_floor_effect_blocked
        ; b1:5D08 BCS floor_effect_no ; lies with solid floor below the first point: no fall
        bcc *+5
        jmp floor_effect_no
        ; b1:5D0A LDA <mission
        lda z:mission
        ; b1:5D0C CMPA #$02 ; mission 2: an enemy who walks (state 0) steps back from the hole instead
        cmp #$02
        ; b1:5D0E BNE b1_loc_5D2D
        bne b1_loc_5D2D
        ; b1:5D10 LDA <<1,X
        ldy #1
        lda (rX),y
        ; b1:5D12 CMPA #$02 ; players do fall
        cmp #$02
        ; b1:5D14 BCS b1_loc_5D2D
        bcc b1_loc_5D2D
        ; b1:5D16 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b1:5D19 ANDA #$3F
        and #$3F
        ; b1:5D1B CMPA #$00 ; state 0
        cmp #$00
        ; b1:5D1D BNE b1_loc_5D2D
        bne b1_loc_5D2D
        ; b1:5D1F LDA #$00 ; AI mode 0, turned to direction $00 = away from the viewer, position before the step
        lda #$00
        ; b1:5D21 STA <$38,X
        ldy #56
        sta (rX),y
        ; b1:5D24 LDA #$00
        lda #$00
        ; b1:5D26 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:5D28 JSR obj_move_undo ; position before the move
        php
        say
        pla
        eor #1
        pha
        say
        plp
        jsr far_s_obj_move_undo
        ; b1:5D2B BRA floor_effect_no
        bra floor_effect_no
b1_loc_5D2D:
        ; b1:5D2D LDA <$1B,X ; state of X
        ldy #27
        lda (rX),y
        ; b1:5D30 ANDA #$3F
        and #$3F
        ; b1:5D32 CMPA #$0B ; already falling
        cmp #$0B
        ; b1:5D34 BEQ b1_loc_5D6E ; already falling
        beq b1_loc_5D6E
        ; b1:5D36 CMPA #$09 ; states of a hold: 9, $0A, 6, 8, $0C
        cmp #$09
        ; b1:5D38 BEQ pit_fall_pair ; stands behind the target and holds him
        beq pit_fall_pair
        ; b1:5D3A CMPA #$0A
        cmp #$0A
        ; b1:5D3C BEQ pit_fall_pair ; held from behind
        beq pit_fall_pair
        ; b1:5D3E CMPA #$06
        cmp #$06
        ; b1:5D40 BEQ pit_fall_pair ; holds from the front
        beq pit_fall_pair
        ; b1:5D42 CMPA #$08
        cmp #$08
        ; b1:5D44 BEQ pit_fall_pair ; attacks out of a hold
        beq pit_fall_pair
        ; b1:5D46 CMPA #$0C
        cmp #$0C
        ; b1:5D48 BNE pit_fall ; not in a hold: only X falls
        bne pit_fall
pit_fall_pair:
        ; b1:5D4A LDY <$2D,X ; not reached: nobody came to a hole during a hold. The partner +$2D falls too
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:5D4E LDA <$16,X ; b2-b1 of +$16 = drawn as a pair: off in both
        ldy #22
        lda (rX),y
        ; b1:5D51 ANDA #$F9
        and #$F9
        ; b1:5D53 STA <$16,X
        ldy #22
        sta (rX),y
        ; b1:5D56 LDA <$16,Y ; the same for the partner
        ldy #22
        lda (rY),y
        ; b1:5D59 ANDA #$F9
        and #$F9
        ; b1:5D5B STA <$16,Y
        ldy #22
        sta (rY),y
        ; b1:5D5E LDA #$0B ; partner: state $0B
        lda #$0B
        ; b1:5D60 STA <$1B,Y
        ldy #27
        sta (rY),y
        ; b1:5D63 JSR fall_adjust_x ; meant for the partner, but X is still the first object, which is shifted twice (bug)
        jsr far_s_fall_adjust_x
pit_fall:
        ; b1:5D66 LDA #$0B ; state $0B = falls out of the picture
        lda #$0B
        ; b1:5D68 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:5D6B JSR fall_adjust_x ; put it over the hole
        jsr far_s_fall_adjust_x
b1_loc_5D6E:
        ; b1:5D6E ORCC #$01 ; carry set = falls
        sec
        ; b1:5D70 RTS
        rts
floor_effect_no:
        ; b1:5D71 ANDCC #$FE ; carry clear = nothing happened
        clc
        ; b1:5D73 RTS
        rts

; Floor kind 6: the drop along the front edge in mission 3 ($1700-$1BC0). Same as floor_pit_4, without the entrance test. Carry set = falls.
floor_pit_6:
        ; b1:5DD0 LDA col_surface
        lda a:col_surface
        ; b1:5DD3 CMPA #$06 ; no drop here
        cmp #$06
        ; b1:5DD5 BNE floor_effect_no
        bne floor_effect_no
        ; b1:5DD7 JMP floor_pit_common
        jmp floor_pit_common

; Floor kind 5: the water of mission 2 (x $C00-$D80 below the bridge). State $18: sinks. Carry set = done.
floor_hazard_5:
        ; b1:5DDA LDA col_surface
        lda a:col_surface
        ; b1:5DDD CMPA #$05 ; no water here
        cmp #$05
        ; b1:5DDF BNE floor_effect_no
        bne floor_effect_no
        ; b1:5DE1 CLR col_surface ; in the water; used up
        stz a:col_surface
        ; b1:5DE4 JSR floor_effect_blocked
        jsr far_s_floor_effect_blocked
        ; b1:5DE7 BCS floor_effect_no ; body with solid floor below the first point
        bcs floor_effect_no
        ; b1:5DE9 LDA <$1B,X ; state of X
        ldy #27
        lda (rX),y
        ; b1:5DEC ANDA #$3F
        and #$3F
        ; b1:5DEE CMPA #$18 ; sinks already
        cmp #$18
        ; b1:5DF0 LBEQ floor_effect_no
        beq floor_effect_no
        ; b1:5DF4 LDA #$18 ; state $18 = removed by the terrain
        lda #$18
        ; b1:5DF6 STA <$1B,X
        ldy #27
        sta (rX),y
        tax
        ; b1:5DF9 ORCC #$01 ; carry set = sinks
        sec
        ; b1:5DFB RTS
        rts

; Find out what X stands on. Collision query from the position of X to 2 pixels below it; result in col_surface, $0B4C and $0B4D for the floor effects.
floor_probe:
        ; b1:5E19 LDY #col_old_x
        ldx #<(col_old_x)
        stx z:rY
        ldx #>(col_old_x)
        stx z:rY+1
        ; b1:5E1D LDD <<4,X ; old position = position
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5E1F STD ,Y
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        ; b1:5E21 STD <<6,Y ; new x
        ldy #6
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b1:5E23 LDD <<6,X ; y, not changed
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5E25 STD <<2,Y
        ldy #2
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b1:5E27 STD <<8,Y
        ldy #8
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b1:5E29 LDD <<8,X ; old z
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5E2B STD <<4,Y
        ldy #4
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b1:5E2D SUBD #$0002 ; new z = z - 2
        tax
        sec
        lda z:rB
        sbc #$02
        sta z:rB
        txa
        sbc #$00
        ; b1:5E30 STD <<$0A,Y
        ldy #10
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; b1:5E32 LDA <<3,X ; facing: mirrors the probe points
        ldy #3
        lda (rX),y
        ; b1:5E34 STA <<$0C,Y
        ldy #12
        sta (rY),y
        ; b1:5E36 JSR far_load_hitbox ; probe points of the pose
        jsr load_hitbox
        ; b1:5E39 JSR far_col_map_check ; map collision
        jsr far_s_far_col_map_check
        ; b1:5E3C LDA col_surface ; on the moving floor y is limited to $125
        lda a:col_surface
        ; b1:5E3F CMPA #$09
        cmp #$09
        ; b1:5E41 BNE b1_loc_5E54 ; not on a belt
        bne b1_loc_5E54
        ; b1:5E43 LDD col_out_y ; corrected y; not used after this query
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b1:5E46 CMPD #$0125
        cmp #$01
        bne L338_
        ldx z:rB
        cpx #$25
L338_:
        ; b1:5E4A LBCS b1_loc_5E54
        bcc b1_loc_5E54
        ; b1:5E4E LDD #$0125 ; front edge of the belt
        ldx #$25
        stx z:rB
        lda #$01
        ; b1:5E51 STD col_out_y
        sta a:col_out_y
        ldx z:rB
        stx a:col_out_y+1
        tax
        bne L339_
        ldx z:rB
        beq L339_
        ldx #1
L339_:
b1_loc_5E54:
        ; b1:5E54 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts

; In: X enemy, enemy_index. Carry set = update this enemy in this pass. Each enemy runs in every second pass: even numbers in odd passes and the reverse.
enemy_frame_check:
        ; b1:5E91 LDA <frame_count
        lda z:frame_count
        ; b1:5E93 EORA enemy_index ; b0 differs: its turn
        eor a:enemy_index
        ; b1:5E96 ANDA #$01
        and #$01
        ; b1:5E98 BEQ frame_check_no
        beq frame_check_no
        ; b1:5E9A LDA ,X ; only enemies active and in play
        lda (rX)
        ; b1:5E9C ANDA #$C0
        and #$C0
        ; b1:5E9E CMPA #$C0
        cmp #$C0
        ; b1:5EA0 BNE b1_loc_5EC5 ; waiting for its entrance, or removed
        bne b1_loc_5EC5
        ; b1:5EA2 LDA player1 ; a player in play: go on
        lda a:player1
        ; b1:5EA5 ORA player2
        ora a:player2
        ; b1:5EA8 ANDA #$C0 ; b7 and b6 of either player
        and #$C0
        ; b1:5EAA BNE frame_check_yes
        bne frame_check_yes
        ; b1:5EAC TST clock_flags ; nobody in play after time over: idle enemies (state 0) and the boss entrance ($19, $1A) stand still, the rest is played to its end
        ldx a:clock_flags
        ; b1:5EAF BPL frame_check_yes
        bpl frame_check_yes
        ; b1:5EB1 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; b1:5EB4 ANDA #$3F
        and #$3F
        ; b1:5EB6 CMPA #$00
        cmp #$00
        ; b1:5EB8 BEQ b1_loc_5EC5
        beq b1_loc_5EC5
        ; b1:5EBA CMPA #$19 ; not reached: time over with nobody in play while an enemy is in another state
        cmp #$19
        ; b1:5EBC BCS frame_check_yes
        bcc frame_check_yes
        ; b1:5EBE CMPA #$1B ; $1B and up go on
        cmp #$1B
        ; b1:5EC0 BCS b1_loc_5EC5
        bcc b1_loc_5EC5
frame_check_yes:
        ; b1:5EC2 ORCC #$01 ; carry set = run
        sec
        ; b1:5EC4 RTS
        rts
b1_loc_5EC5:
        ; b1:5EC5 TST ,X ; not active at all
        tax
        lda (rX)
        sax
        ; b1:5EC7 BPL frame_check_no
        bpl frame_check_no
        ; b1:5EC9 LDA <mission ; exception: mission 3 with area_no, b6 is set again and the enemy runs
        lda z:mission
        ; b1:5ECB CMPA #$03 ; last mission
        cmp #$03
        ; b1:5ECD BNE frame_check_no
        bne frame_check_no
        ; b1:5ECF TST <area_no ; last area
        ldx z:area_no
        ; b1:5ED1 BEQ frame_check_no
        beq frame_check_no
        ; b1:5ED3 LDA ,X ; not in play yet: here it counts as in play at once
        lda (rX)
        ; b1:5ED5 ORA #$C0
        ora #$C0
        ; b1:5ED7 STA ,X
        sta (rX)
        tax
        ; b1:5ED9 BRA frame_check_yes
        bra frame_check_yes
frame_check_no:
        ; b1:5EDB ANDCC #$FE ; carry clear = not in this pass
        clc
        ; b1:5EDD RTS
        rts

; Two taps in the same horizontal direction, the second within 8 passes after letting go: attack $0B (state 7). In: X player. Carry set = started.
; Players only: +$17 = passes since the stick went back to the middle (stops at $80), +$47 = last direction that was held (1-8).
player_double_tap:
        ; b1:630D LDY #double_tap_item_tbl
        ldx #<(double_tap_item_tbl)
        stx z:rY
        ldx #>(double_tap_item_tbl)
        stx z:rY+1
        ; b1:6311 LDA <$21,X ; item code in the hand, 7 and up = allowed
        ldy #33
        lda (rX),y
        ; b1:6314 CMPA #$07
        cmp #$07
        ; b1:6316 BCC b1_loc_631C
        bcs b1_loc_631C
        ; b1:6318 LDA A,Y ; heavy items in the hand (3, 5, 6): no
        tay
        lda (rY),y
        ; b1:631A BEQ double_tap_no
        beq double_tap_no
b1_loc_631C:
        ; b1:631C LDA <$45,X ; direction 0-8, 0 = middle
        ldy #69
        lda (rX),y
        ; b1:631F BNE b1_loc_632C ; stick in the middle: count, stops at $80
        bne b1_loc_632C
        ; b1:6321 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b1:6324 BMI double_tap_no ; long ago
        bmi double_tap_no
        ; b1:6326 INC <$17,X
        ldy #23
        tax
        lda (rX),y
        inc a
        sta (rX),y
        sax
double_tap_no:
        ; b1:6329 ANDCC #$FE ; carry clear = no attack
        clc
        ; b1:632B RTS
        rts
b1_loc_632C:
        ; b1:632C CMPA <$47,X ; other direction than the last one: first tap
        ldy #71
        cmp (rX),y
        ; b1:632F BNE double_tap_first
        bne double_tap_first
        ; b1:6331 STA <$47,X ; no change
        ldy #71
        sta (rX),y
        ; b1:6334 CMPA #$03 ; only directions 3 and 7
        cmp #$03
        ; b1:6336 BEQ b1_loc_633C
        beq b1_loc_633C
        ; b1:6338 CMPA #$07
        cmp #$07
        ; b1:633A BNE b1_loc_6369
        bne b1_loc_6369
b1_loc_633C:
        ; b1:633C LDA <$17,X ; still held since the first tap: no second one yet
        ldy #23
        lda (rX),y
        ; b1:633F BEQ double_tap_no
        beq double_tap_no
        ; b1:6341 CMPA #$08
        cmp #$08
        ; b1:6343 BCC b1_loc_6369 ; too slow: this is a new first tap
        bcs b1_loc_6369
        ; b1:6345 CLRB  ; facing right for direction 3
        stz z:rB
        ; b1:6346 LDA <$45,X
        ldy #69
        lda (rX),y
        ; b1:6349 CMPA #$03
        cmp #$03
        ; b1:634B BEQ b1_loc_634F
        beq b1_loc_634F
        ; b1:634D LDB #$80 ; direction 7: facing $80
        ldx #$80
        stx z:rB
b1_loc_634F:
        ; b1:634F STB <<3,X ; look to that side
        lda z:rB
        ldy #3
        sta (rX),y
        ; b1:6351 LDA #$07 ; state 7 = attack
        lda #$07
        ; b1:6353 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:6356 LDA #$0B ; attack code
        lda #$0B
        ; b1:6358 STA <$1E,X
        ldy #30
        sta (rX),y
        ; b1:635B LDA #$00
        lda #$00
        ; b1:635D STA <$1D,X
        ldy #29
        sta (rX),y
        ; b1:6360 CLR <$17,X ; timer off
        ldy #23
        tax
        lda #0
        sta (rX),y
        sax
        ; b1:6363 ORCC #$01 ; carry set = started
        sec
        ; b1:6365 RTS
        rts
double_tap_first:
        ; b1:6366 STA <$47,X ; other direction: remember it
        ldy #71
        sta (rX),y
b1_loc_6369:
        ; b1:6369 CLR <$17,X ; a first tap: the timer starts when the stick is let go
        ldy #23
        tax
        lda #0
        sta (rX),y
        sax
        ; b1:636C BRA double_tap_no
        bra double_tap_no

; Mission 2, upper way (cam_x $0F00-$0FFF with cam_y $16C and more): keep y at $88 or above. In: X object. The place is known by the view only; mission is not tested.
clamp_y_mission_x0f:
        ; b1:6486 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:6488 CMPD #$0F00 ; left of the place
        cmp #$0F
        bne L364_
        ldx z:rB
        cpx #$00
L364_:
        ; b1:648C BCS b1_loc_64A9
        bcc b1_loc_64A9
        ; b1:648E CMPD #$1000
        cmp #$10
        bne L365_
        ldx z:rB
        cpx #$00
L365_:
        ; b1:6492 BCC b1_loc_64A9 ; right of it
        bcs b1_loc_64A9
        ; b1:6494 LDD <cam_y ; upper part of the way only
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b1:6496 CMPD #$016C
        cmp #$01
        bne L366_
        ldx z:rB
        cpx #$6C
L366_:
        ; b1:649A BCS b1_loc_64A9
        bcc b1_loc_64A9
        ; b1:649C LDD <<6,X ; depth
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:649E CMPD #$0088
        cmp #$00
        bne L367_
        ldx z:rB
        cpx #$88
L367_:
        ; b1:64A2 BCC b1_loc_64A9 ; far enough back
        bcs b1_loc_64A9
        ; b1:64A4 LDD #$0088
        ldx #$88
        stx z:rB
        lda #$00
        ; b1:64A7 STD <<6,X ; pushed back to y = $88
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b1_loc_64A9:
        ; b1:64A9 RTS
        rts

; Mission 3, last area: y at most $55 while x is below $1A10: in front of the outer wall. In: X object.
clamp_y_final:
        ; b1:64AB LDA <mission
        lda z:mission
        ; b1:64AD CMPA #$03
        cmp #$03
        ; b1:64AF BNE b1_loc_64CC ; last mission
        bne b1_loc_64CC
        ; b1:64B1 LDA <area_no
        lda z:area_no
        ; b1:64B3 CMPA #$01
        cmp #$01
        ; b1:64B5 BNE b1_loc_64CC ; last area
        bne b1_loc_64CC
        ; b1:64B7 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:64B9 CMPD #$1A10
        cmp #$1A
        bne L368_
        ldx z:rB
        cpx #$10
L368_:
        ; b1:64BD BCC b1_loc_64CC ; past the corner
        bcs b1_loc_64CC
        ; b1:64BF LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:64C1 CMPD #$0055
        cmp #$00
        bne L369_
        ldx z:rB
        cpx #$55
L369_:
        ; b1:64C5 BCS b1_loc_64CC ; low enough
        bcc b1_loc_64CC
        ; b1:64C7 LDD #$0055
        ldx #$55
        stx z:rB
        lda #$00
        ; b1:64CA STD <<6,X ; held at the wall
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b1_loc_64CC:
        ; b1:64CC RTS
        rts

; Mission 1, end of the way down (cam_x $6E0 and cam_y $2B5 on): keep the feet at least 4 pixels above the lower edge of the picture. In: X player.
clamp_bottom_mission1:
        ; b1:64CD LEAS <<-2,S
        phx
        phx
        ; b1:64CF LDA <mission
        lda z:mission
        ; b1:64D1 CMPA #$01
        cmp #$01
        ; b1:64D3 BNE b1_loc_64FE ; mission 1 only
        beq *+5
        jmp b1_loc_64FE
        ; b1:64D5 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b1:64D7 CMPD #$06E0
        cmp #$06
        bne L370_
        ldx z:rB
        cpx #$E0
L370_:
        ; b1:64DB BCS b1_loc_64FE ; left of the place
        bcs *+5
        jmp b1_loc_64FE
        ; b1:64DD LDD <cam_y
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b1:64DF CMPD #$02B5
        cmp #$02
        bne L371_
        ldx z:rB
        cpx #$B5
L371_:
        ; b1:64E3 BCS b1_loc_64FE ; view too low
        bcs *+5
        jmp b1_loc_64FE
        ; b1:64E5 LDD <<6,X ; not reached: the view was never that high at this x. y+z = height in the map
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:64E7 ADDD <<8,X
        tax
        clc
        lda z:rB
        ldy #9
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; b1:64E9 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b1:64EB LDD <cam_y ; lowest height allowed
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b1:64ED ADDD #$0004
        tax
        clc
        lda z:rB
        adc #$04
        sta z:rB
        txa
        adc #$00
        ; b1:64F0 CMPD ,S
        tsx
        cmp a:$2101+0,x
        bne L372_
        tay
        lda z:rB
        cmp a:$2101+1,x
        say
L372_:
        ; b1:64F3 BCS b1_loc_64FE ; high enough
        bcc b1_loc_64FE
        ; b1:64F5 LDD <cam_y
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b1:64F7 ADDD #$0004
        tax
        clc
        lda z:rB
        adc #$04
        sta z:rB
        txa
        adc #$00
        ; b1:64FA SUBD <<8,X ; y = cam_y + 4 - z
        tax
        sec
        lda z:rB
        ldy #9
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b1:64FC STD <<6,X
        ldy #6
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        tax
        bne L373_
        ldx z:rB
        beq L373_
        ldx #1
L373_:
b1_loc_64FE:
        ; b1:64FE LEAS <<2,S
        php
        ply
        sty z:rT
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:6500 RTS
        php
        say
        pla
        eor #1
        pha
        say
        plp
        rts
