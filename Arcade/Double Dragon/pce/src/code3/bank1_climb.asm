; CODE3: translated from the arcade code b1:4D90 - b1:5031

; Enemy state $12: on a ladder, fence or rock face. In: X enemy. Phase +$37: 2/4 up, 3/5 down, 6 right, 7 left, 8 steps off at the top, 9 at the bottom.
; Started by b5:6CFC. Players have the same phases in state 0 ($8BFC) and share climb_move and the two step routines.
enemy_state12_climb:
        ; b1:4D90 PSHS U,Y,X,DP,B,A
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
        ; b1:4D92 CLR <<3,X ; seen from behind: no facing
        ldy #3
        cla
        sta (rX),y
        ; b1:4D94 LDA <mission
        lda z:mission
        ; b1:4D96 CMPA #$01
        cmp #$01
        ; b1:4D98 BNE b1_loc_4DA0 ; mission 1 shows the climbing poses mirrored
        bne b1_loc_4DA0
        ; b1:4D9A LDA <<3,X
        ldy #3
        lda (rX),y
        ; b1:4D9C EORA #$80
        eor #$80
        ; b1:4D9E STA <<3,X
        ldy #3
        sta (rX),y
b1_loc_4DA0:
        ; b1:4DA0 LDA <$37,X ; phase 2-9 to index 0-7
        ldy #55
        lda (rX),y
        ; b1:4DA3 SUBA #$02
        sec
        sbc #$02
        ; b1:4DA5 LSLA
        asl a
        ; b1:4DA6 LDY #climb_phase_tbl
        ldx #<(climb_phase_tbl)
        stx z:rY
        ldx #>(climb_phase_tbl)
        stx z:rY+1
        ; b1:4DAA JSR [A,Y]
        tax
        jsr JT_b1_4DAA
        ; b1:4DAC PULS A,B,DP,X,Y,U,PC
        php
        ply
        sty z:rT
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
        ldy z:rT
        phy
        plp
        rts

; Phases 2-7: climb after the player at +$2D. Stops near a player who is on the same ladder.
climb_enemy_follow:
        ; b1:4DBE LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; b1:4DC0 CLR <<$0E,X ; no walking speed: movement comes from climb_move
        ldy #14
        cla
        sta (rX),y
        ; b1:4DC2 LDY <$2D,X
        ldy #45
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b1:4DC6 LDA <$37,Y ; phase of the target
        ldy #55
        lda (rY),y
        ; b1:4DC9 CMPA #$04 ; target not on the ladder itself (phase 4-7): only up or down, by the height of the target
        cmp #$04
        ; b1:4DCB BCS b1_loc_4DD1
        bcc b1_loc_4DD1
        ; b1:4DCD CMPA #$08
        cmp #$08
        ; b1:4DCF BCS b1_loc_4DEA ; target climbs a fence (4-7): follow in all directions
        bcc b1_loc_4DEA
b1_loc_4DD1:
        ; b1:4DD1 LDD <<8,X ; heights
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4DD3 CMPD <<8,Y
        ldy #8
        cmp (rY),y
        bne L255_
        tax
        lda z:rB
        iny
        cmp (rY),y
        sax
L255_:
        ; b1:4DD6 BCS b1_loc_4DE1 ; target higher
        bcc b1_loc_4DE1
        ; b1:4DD8 LDA #$03 ; lower: phase 3 = down
        lda #$03
        ; b1:4DDA STA <$37,X
        ldy #55
        sta (rX),y
        ; b1:4DDD LDA #$05 ; direction 5 = down
        lda #$05
        ; b1:4DDF BRA b1_loc_4DFA
        bra b1_loc_4DFA
b1_loc_4DE1:
        ; b1:4DE1 LDA #$02 ; phase 2 = up
        lda #$02
        ; b1:4DE3 STA <$37,X
        ldy #55
        sta (rX),y
        ; b1:4DE6 LDA #$01 ; direction 1 = up
        lda #$01
        ; b1:4DE8 BRA b1_loc_4DFA
        bra b1_loc_4DFA
b1_loc_4DEA:
        ; b1:4DEA STY <tmp0 ; tmp0 = the target
        ldx z:rY
        stx z:tmp0+1
        ldx z:rY+1
        stx z:tmp0
        ; b1:4DED JSR far_object_direction8 ; direction towards the target, turned into 1-8
        rol a
        eor #1
        ror a
        jsr far_s_far_object_direction8
        ; b1:4DF0 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:4DF2 LSRA  ; $00, $20 .. $E0 becomes 1-8: 1 = up, clockwise
        lsr a
        ; b1:4DF3 LSRA
        lsr a
        ; b1:4DF4 LSRA
        lsr a
        ; b1:4DF5 LSRA
        lsr a
        ; b1:4DF6 LSRA
        lsr a
        ; b1:4DF7 ANDA #$07
        and #$07
        ; b1:4DF9 INCA
        inc a
b1_loc_4DFA:
        ; b1:4DFA STA <tmp15 ; direction for climb_move
        sta z:tmp15
        ; b1:4DFC LDA <$31,X ; what is climbed
        ldy #49
        lda (rX),y
        ; b1:4DFF BITA #$08 ; b3 of +$31 = ladder: sideways is not possible, phase stays
        bit #$08
        ; b1:4E01 BNE b1_loc_4E0D ; only up and down
        bne b1_loc_4E0D
        ; b1:4E03 LDU #climb_phase_by_dir ; not reached: b5:6D09 always sets b3 for an enemy, so it climbs even a fence like a ladder
        ldx #<(climb_phase_by_dir)
        stx z:rU
        ldx #>(climb_phase_by_dir)
        stx z:rU+1
        ; b1:4E06 LDA <tmp15
        lda z:tmp15
        ; b1:4E08 LDA A,U
        tay
        lda (rU),y
        ; b1:4E0A STA <$37,X
        ldy #55
        sta (rX),y
b1_loc_4E0D:
        ; b1:4E0D LDU <$2D,X
        ldy #45
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; b1:4E10 LDA <$1B,U ; keep a gap to a target who climbs, too
        ldy #27
        lda (rU),y
        ; b1:4E13 ANDA #$7F
        and #$7F
        ; b1:4E15 CMPA #$00
        cmp #$00
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4E17 BNE b1_loc_4E45 ; target not in state 0: go on
        bne b1_loc_4E45
        ; b1:4E19 LDA <$37,U ; phase 0 or 1 = walks
        ldy #55
        lda (rU),y
        ; b1:4E1C CMPA #$02
        cmp #$02
        rol a
        eor #1
        ror a
        ; b1:4E1E BCS b1_loc_4E45 ; or not climbing
        bcs b1_loc_4E45
        ; b1:4E20 LDA <$38,X ; mode 0 in practice (b5:6CF4 stores 0 or $80)
        ldy #56
        lda (rX),y
        ; b1:4E23 ANDA #$0F ; AI mode 0 climbs always, others stop nearer than $30 to the target
        and #$0F
        ; b1:4E25 BEQ b1_loc_4E30
        beq b1_loc_4E30
        ; b1:4E27 LDA target_dx ; not reached
        lda a:target_dx
        ; b1:4E2A CMPA #$30
        cmp #$30
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4E2C LBCS b1_loc_4E48 ; near in x: stop
        bcs b1_loc_4E48
b1_loc_4E30:
        ; b1:4E30 LDD <<8,X ; height difference
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4E32 SUBD <<8,Y
        tax
        sec
        lda z:rB
        ldy #9
        sbc (rY),y
        sta z:rB
        txa
        dey
        sbc (rY),y
        tax
        ; b1:4E34 BPL b1_loc_4E3D ; |dz| below $30: stop. Y = target
        bpl b1_loc_4E3D
        ; b1:4E36 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b1:4E38 LDD #$0000 ; absolute value
        stz z:rB
        lda #$00
        ; b1:4E3B SUBD <tmp0
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
b1_loc_4E3D:
        ; b1:4E3D CMPD #$0030
        cmp #$00
        bne L256_
        ldx z:rB
        cpx #$30
L256_:
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4E41 LBCS b1_loc_4E48 ; less than 48 pixels: hang on, let the target go first
        bcs b1_loc_4E48
b1_loc_4E45:
        ; b1:4E45 JSR climb_move
        jsr climb_move
b1_loc_4E48:
        ; b1:4E48 LEAS <<4,S
        php
        ply
        sty z:rT
        plx
        plx
        plx
        plx
        ldy z:rT
        phy
        plp
        ; b1:4E4A RTS
        rts

; One climbing step for players and enemies. In: X object, +$37 phase 2-7, tmp15 direction 1-8. Moves only when the animation shows its next picture.
; Changes x and z, y stays; the map decides about the ends of the ladder. May end in phase 8, 9 or state $11.
climb_move:
        ; b1:4E4B LEAS <<-$0F,S
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b1:4E4D LDA <$18,X ; keep pose, step and position: S+0 step, +1 pose, +2 x, +4 y, +6 z
        ldy #24
        lda (rX),y
        ; b1:4E50 LDB <<2,X ; pose
        tax
        ldy #2
        lda (rX),y
        sta z:rB
        sax
        ; b1:4E52 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b1:4E54 LDD <<4,X ; x
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4E56 STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b1:4E58 LDD <<6,X ; y
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4E5A STD <<4,S
        tsx
        sta a:$2101+4,x
        ldy z:rB
        say
        sta a:$2101+5,x
        say
        ; b1:4E5C LDD <<8,X ; z
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4E5E STD <<6,S
        tsx
        sta a:$2101+6,x
        ldy z:rB
        say
        sta a:$2101+7,x
        say
        ; b1:4E60 JSR far_walk_animate ; +$18 changes every 4 calls (up) or 10 calls (down)
        jsr far_s_far_walk_animate
        ; b1:4E63 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b1:4E65 CMPA <$18,X ; animation did not advance
        ldy #24
        cmp (rX),y
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4E68 LBEQ b1_loc_4EA8 ; same picture: no step
        bne *+5
        jmp b1_loc_4EA8
        ; b1:4E6C LDY #climb_steps
        ldx #<(climb_steps)
        stx z:rY
        ldx #>(climb_steps)
        stx z:rY+1
        ; b1:4E70 LDA <tmp15
        lda z:tmp15
        ; b1:4E72 LDB #$04
        ldx #$04
        stx z:rB
        ; b1:4E74 MUL  ; 4 bytes per direction: dx, dz
        jsr mul8
        ; b1:4E75 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b1:4E77 LDU #col_old_x ; build the collision query
        ldx #<(col_old_x)
        stx z:rU
        ldx #>(col_old_x)
        stx z:rU+1
        ; b1:4E7A LDD <<2,S ; old x
        tsx
        ldy a:$2101+3,x
        sty z:rB
        lda a:$2101+2,x
        ; b1:4E7C STD ,U
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        ; b1:4E7E ADDD ,Y ; + dx = new x
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b1:4E80 STD <<6,U
        ldy #6
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:4E82 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4E84 LDD <<4,S ; old and new y are the same
        tsx
        ldy a:$2101+5,x
        sty z:rB
        lda a:$2101+4,x
        ; b1:4E86 STD <<2,U
        ldy #2
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:4E88 STD <<8,U
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:4E8A LDD <<6,S ; old z
        tsx
        ldy a:$2101+7,x
        sty z:rB
        lda a:$2101+6,x
        ; b1:4E8C STD <<4,U
        ldy #4
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:4E8E ADDD <<2,Y ; + dz = new z
        tax
        clc
        lda z:rB
        ldy #3
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        ; b1:4E90 STD <<$0A,U ; 6 bytes of old, 6 bytes of new position
        ldy #10
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:4E92 LDA <<3,X ; facing
        ldy #3
        lda (rX),y
        ; b1:4E94 STA <<$0C,U
        ldy #12
        sta (rU),y
        ; b1:4E96 JSR far_load_hitbox ; probe points of the pose
        jsr far_s_load_hitbox
        ; b1:4E99 JSR far_col_map_check ; results in col_surface, col_blocked, col_floor
        jsr far_col_map_check
        ; b1:4E9C LDA <$37,X
        ldy #55
        lda (rX),y
        ; b1:4E9F SUBA #$02 ; index phase - 2
        sec
        sbc #$02
        ; b1:4EA1 LSLA
        asl a
        ; b1:4EA2 LDY #climb_move_tbl
        ldx #<(climb_move_tbl)
        stx z:rY
        ldx #>(climb_move_tbl)
        stx z:rY+1
        ; b1:4EA6 JMP [A,Y]
        tax
        jmp (T_b1_4EA6,x)
b1_loc_4EA8:
        ; b1:4EA8 LEAS <<$0F,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; b1:4EAA RTS
        rts

; Phases 2 and 4: 10 pixels up, or onto the top when the ladder ends. Stack as in climb_move.
climb_move_up:
        ; b1:4EB7 LDA col_blocked
        lda a:col_blocked
        ; b1:4EBA BITA #$0F
        bit #$0F
        ; b1:4EBC LBNE climb_fall_off ; blocked: fall off
        beq *+5
        jmp climb_fall_off
        ; b1:4EC0 LDA col_floor
        lda a:col_floor
        ; b1:4EC3 ANDA #$0F ; low nibble = still on the ladder
        and #$0F
        ; b1:4EC5 BEQ b1_loc_4ED0 ; front not climbable any more: top reached
        beq b1_loc_4ED0
        ; b1:4EC7 LDD <<6,S ; old z + 10; the step table is only the look-ahead (32 pixels)
        tsx
        ldy a:$2101+7,x
        sty z:rB
        lda a:$2101+6,x
        ; b1:4EC9 ADDD #$000A
        tax
        clc
        lda z:rB
        adc #$0A
        sta z:rB
        txa
        adc #$00
        ; b1:4ECC STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        tax
        bne L257_
        ldx z:rB
        beq L257_
        ldx #1
L257_:
        ; b1:4ECE BRA b1_loc_4EE5
        bra b1_loc_4EA8
b1_loc_4ED0:
        ; b1:4ED0 LDD <<6,S
        tsx
        ldy a:$2101+7,x
        sty z:rB
        lda a:$2101+6,x
        ; b1:4ED2 ADDD #$0019 ; top: z + $19, phase 8, pose $26 for 8 calls
        tax
        clc
        lda z:rB
        adc #$19
        sta z:rB
        txa
        adc #$00
        ; b1:4ED5 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4ED7 LDA #$08
        lda #$08
        ; b1:4ED9 STA <$37,X
        ldy #55
        sta (rX),y
        ; b1:4EDC LDA #$26 ; $26 = pulls himself up
        lda #$26
        ; b1:4EDE STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:4EE0 LDA #$08
        lda #$08
        ; b1:4EE2 STA <$19,X
        ldy #25
        sta (rX),y
        tax
b1_loc_4EE5:
        ; b1:4EE5 JMP b1_loc_4EA8
        jmp b1_loc_4EA8

; Phases 3 and 5: 10 pixels down, or off the ladder when there is floor below.
climb_move_down:
        ; b1:4EE8 LDA col_blocked
        lda a:col_blocked
        ; b1:4EEB BITA #$0F
        bit #$0F
        ; b1:4EED BNE climb_fall_off ; side blocked: fall off
        beq *+5
        jmp climb_fall_off
        ; b1:4EEF LDA col_floor
        lda a:col_floor
        ; b1:4EF2 ANDA #$F0 ; floor
        and #$F0
        ; b1:4EF4 BNE b1_loc_4F1F
        bne b1_loc_4F1F
        ; b1:4EF6 LDA col_floor2 ; special floors 8-$0C count too
        lda a:col_floor2
        ; b1:4EF9 ANDA #$F0
        and #$F0
        ; b1:4EFB BEQ b1_loc_4F12 ; no floor: go on
        beq b1_loc_4F12
        ; b1:4EFD LDA col_surface ; not seen in play: down to a floor of kind 8-$0C
        lda a:col_surface
        ; b1:4F00 CMPA #$0A
        cmp #$0A
        ; b1:4F02 BCS b1_loc_4F1F
        bcc b1_loc_4F1F
        ; b1:4F04 CMPA #$0D
        cmp #$0D
        ; b1:4F06 BCC b1_loc_4F1F
        bcs b1_loc_4F1F
        ; b1:4F08 LDA <$13,X
        ldy #19
        lda (rX),y
        ; b1:4F0B ORA #$40 ; stands on surface $0A-$0C
        ora #$40
        ; b1:4F0D STA <$13,X
        ldy #19
        sta (rX),y
        ; b1:4F10 BRA b1_loc_4F1F
        bra b1_loc_4F1F
b1_loc_4F12:
        ; b1:4F12 LDD <<6,S ; old z - 10
        tsx
        ldy a:$2101+7,x
        sty z:rB
        lda a:$2101+6,x
        ; b1:4F14 ADDD #$FFF6 ; z - 10, y unchanged
        tax
        clc
        lda z:rB
        adc #$F6
        sta z:rB
        txa
        adc #$FF
        ; b1:4F17 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4F19 LDD <<4,S
        tsx
        ldy a:$2101+5,x
        sty z:rB
        lda a:$2101+4,x
        ; b1:4F1B STD <<6,X
        ldy #6
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        tax
        bne L258_
        ldx z:rB
        beq L258_
        ldx #1
L258_:
        ; b1:4F1D BRA b1_loc_4F30
        jmp b1_loc_4EA8
b1_loc_4F1F:
        ; b1:4F1F LDD <<6,S ; floor: z - 8
        tsx
        ldy a:$2101+7,x
        sty z:rB
        lda a:$2101+6,x
        ; b1:4F21 ADDD #$FFF8
        tax
        clc
        lda z:rB
        adc #$F8
        sta z:rB
        txa
        adc #$FF
        ; b1:4F24 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4F26 LDA #$09 ; phase 9 for 8 calls
        lda #$09
        ; b1:4F28 STA <$37,X ; 9 = steps off at the bottom
        ldy #55
        sta (rX),y
        ; b1:4F2B LDA #$08
        lda #$08
        ; b1:4F2D STA <$19,X
        ldy #25
        sta (rX),y
        tax
b1_loc_4F30:
        ; b1:4F30 JMP b1_loc_4EA8
        jmp b1_loc_4EA8

; Phases 6 and 7: along a fence. Take the corrected position; no fence (surface 2 or 3) any more: fall off.
climb_move_side:
        ; b1:4F33 LDY #col_surface
        ldx #<(col_surface)
        stx z:rY
        ldx #>(col_surface)
        stx z:rY+1
        ; b1:4F37 LDD <<4,Y ; corrected x
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:4F39 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4F3B LDD <<6,Y ; corrected y
        ldy #7
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:4F3D STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4F3F LDD <<8,Y ; corrected z
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:4F41 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4F43 LDA ,Y ; surface touched
        lda (rY)
        ; b1:4F45 CMPA #$02
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4F47 BEQ b1_loc_4F4D
        beq b1_loc_4F4D
        ; b1:4F49 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:4F4B BNE climb_fall_off
        bne climb_fall_off
b1_loc_4F4D:
        ; b1:4F4D LDA <<1,Y ; b0 and b2 = blocked in x
        ldy #1
        lda (rY),y
        ; b1:4F4F ANDA #$05 ; blocked in x: restore step and pose
        and #$05
        ; b1:4F51 BEQ b1_loc_4F77
        bne *+5
        jmp b1_loc_4EA8
        ; b1:4F53 LDD ,S ; same picture as before
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b1:4F55 STA <$18,X
        ldy #24
        sta (rX),y
        ; b1:4F58 STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b1:4F5A BRA b1_loc_4F77
        jmp b1_loc_4EA8

; Let go: state $11, to the right or left by the phase. For an enemy +$4E should become 2 here but keeps its old value (bug).
climb_fall_off:
        ; b1:4F5C LDA #$11 ; state $11
        lda #$11
        ; b1:4F5E STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:4F61 LDA <$37,X ; only b0 of the phase counts
        ldy #55
        lda (rX),y
        ; b1:4F64 SUBA #$06 ; even phases fall to the right, odd ones to the left. +$4E is not set here
        sec
        sbc #$06
        ; b1:4F66 ANDA #$01
        and #$01
        ; b1:4F68 LSLA
        asl a
        ; b1:4F69 LDY #climb_fall_dirs
        ldx #<(climb_fall_dirs)
        stx z:rY
        ldx #>(climb_fall_dirs)
        stx z:rY+1
        ; b1:4F6D LEAY A,Y
        php
        clx
        tay
        bpl L259_
        dex
L259_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; b1:4F6F LDA ,Y+ ; direction
        lda (rY)
        inc z:rY
        bne L260_
        inc z:rY+1
L260_:
        ; b1:4F71 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b1:4F73 LDA ,Y ; facing
        lda (rY)
        ; b1:4F75 STA <<3,X
        ldy #3
        sta (rX),y
        tax
b1_loc_4F77:
        ; b1:4F77 JMP b1_loc_4EA8
        jmp b1_loc_4EA8

; Phase 8: when the timer +$19 is out (8 calls), step onto the upper floor: y + 8, z + 7, corrected by the map. In: X player or enemy.
climb_step_top:
        ; b1:4F7E DEC <$19,X
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:4F81 LBNE b1_loc_4FFC ; still pulling himself up
        beq *+5
        jmp b1_loc_4FFC
        ; b1:4F85 LDU #col_old_x ; collision query: x stays
        ldx #<(col_old_x)
        stx z:rU
        ldx #>(col_old_x)
        stx z:rU+1
        ; b1:4F88 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4F8A STD ,U
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        ; b1:4F8C STD <<6,U
        ldy #6
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:4F8E LDD <<6,X ; old y
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4F90 STD <<2,U
        ldy #2
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:4F92 ADDD #$0008 ; 8 further back
        tax
        clc
        lda z:rB
        adc #$08
        sta z:rB
        txa
        adc #$00
        ; b1:4F95 STD <<8,U
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:4F97 LDD <<8,X ; old z
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:4F99 STD <<4,U
        ldy #4
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:4F9B ADDD #$0007 ; 7 higher
        tax
        clc
        lda z:rB
        adc #$07
        sta z:rB
        txa
        adc #$00
        ; b1:4F9E STD <<$0A,U
        ldy #10
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:4FA0 LDA <<3,X ; facing
        ldy #3
        lda (rX),y
        ; b1:4FA2 STA <<$0C,U
        ldy #12
        sta (rU),y
        ; b1:4FA4 JSR far_load_hitbox ; probe points, then the map
        jsr far_s_load_hitbox
        ; b1:4FA7 JSR far_col_map_check
        jsr far_col_map_check
        ; b1:4FAA LDD col_out_y ; corrected y, + 1
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b1:4FAD ADDD #$0001
        tax
        clc
        lda z:rB
        adc #$01
        sta z:rB
        txa
        adc #$00
        ; b1:4FB0 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4FB2 LDD col_out_z ; corrected z
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b1:4FB5 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y

; End of climbing. In: X object. Out: state 0, phase 0, AI mode 0, not climbing; an enemy frees the ladder for the next one.
climb_end:
        ; b1:4FB7 LDA <<1,X ; enemies give their place on the ladder free
        ldy #1
        lda (rX),y
        ; b1:4FB9 CMPA #$02
        cmp #$02
        ; b1:4FBB BCS b1_loc_4FE9 ; players are not counted
        bcc b1_loc_4FE9
        ; b1:4FBD LDA <$38,X
        ldy #56
        lda (rX),y
        ; b1:4FC0 ANDA #$0F
        and #$0F
        ; b1:4FC2 BNE b1_loc_4FD2 ; always so (b5:6CF4)
        bne b1_loc_4FD2
        ; b1:4FC4 LDD #$0000 ; AI mode 0: clear the user count
        stz z:rB
        lda #$00
        ; b1:4FC7 STD climb_list_0 ; this word and the list at $0E0F are only cleared and shifted, no code fills them
        sta a:climb_list_0
        ldx z:rB
        stx a:climb_list_0+1
        ; b1:4FCA STA climb_users
        sta a:climb_users
        ; b1:4FCD STD <$2D,X ; nobody to follow
        ldy #45
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:4FD0 BRA b1_loc_4FE9
        bra b1_loc_4FE9
b1_loc_4FD2:
        ; b1:4FD2 DEC climb_users_2 ; not reached: +$38 is always 0 or $80 while climbing. Meant for a second kind of ladder with room for two (list at $0E0F)
        dec a:climb_users_2
        ; b1:4FD5 LDY #climb_list_2 ; this enemy first in the list: the second one moves up
        ldx #<(climb_list_2)
        stx z:rY
        ldx #>(climb_list_2)
        stx z:rY+1
        ; b1:4FD9 CMPX ,Y
        tax
        lda z:rX+1
        cmp (rY)
        bne L261_
        lda z:rX
        ldy #1
        cmp (rY),y
L261_:
        sax
        ; b1:4FDB BNE b1_loc_4FE1
        bne b1_loc_4FE1
        ; b1:4FDD LDD <<2,Y
        ldy #3
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b1:4FDF STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
b1_loc_4FE1:
        ; b1:4FE1 LDD #$0000
        stz z:rB
        lda #$00
        ; b1:4FE4 STD <<2,Y ; second place free
        ldy #2
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b1:4FE6 STD <$2D,X
        ldy #45
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b1_loc_4FE9:
        ; b1:4FE9 LDA #$00 ; state 0
        lda #$00
        ; b1:4FEB STA <$1B,X
        ldy #27
        sta (rX),y
        ; b1:4FEE LDA <$31,X ; flags of climbing
        ldy #49
        lda (rX),y
        ; b1:4FF1 ANDA #$E7 ; b4 and b3: not climbing
        and #$E7
        ; b1:4FF3 STA <$31,X
        ldy #49
        sta (rX),y
        ; b1:4FF6 CLR <$38,X ; thinks anew
        ldy #56
        tax
        cla
        sta (rX),y
        sax
        ; b1:4FF9 CLR <$37,X ; walking pictures again
        ldy #55
        tax
        lda #0
        sta (rX),y
        clc
        sax
b1_loc_4FFC:
        ; b1:4FFC RTS
        rts

; Phase 9: when the timer +$19 is out (8 calls), step onto the lower floor: y - 2, z - 8, corrected by the map. In: X player or enemy.
climb_step_bottom:
        ; b1:4FFD DEC <$19,X
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:5000 BNE b1_loc_4FFC ; still stepping down (shared RTS)
        bne b1_loc_4FFC
        ; b1:5002 LDU #col_old_x ; collision query: x stays
        ldx #<(col_old_x)
        stx z:rU
        ldx #>(col_old_x)
        stx z:rU+1
        ; b1:5005 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5007 STD ,U
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        ; b1:5009 STD <<6,U
        ldy #6
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:500B LDD <<6,X ; old y
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:500D STD <<2,U
        ldy #2
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:500F ADDD #$FFFE ; 2 nearer to the viewer
        tax
        clc
        lda z:rB
        adc #$FE
        sta z:rB
        txa
        adc #$FF
        ; b1:5012 STD <<8,U
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:5014 LDD <<8,X ; old z
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b1:5016 STD <<4,U
        ldy #4
        sta (rU),y
        tax
        lda z:rB
        iny
        sta (rU),y
        sax
        ; b1:5018 ADDD #$FFF8 ; 8 lower
        tax
        clc
        lda z:rB
        adc #$F8
        sta z:rB
        txa
        adc #$FF
        ; b1:501B STD <<$0A,U
        ldy #10
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b1:501D LDA <<3,X ; facing
        ldy #3
        lda (rX),y
        ; b1:501F STA <<$0C,U
        ldy #12
        sta (rU),y
        ; b1:5021 JSR far_load_hitbox ; probe points, then the map
        jsr far_s_load_hitbox
        ; b1:5024 JSR far_col_map_check
        jsr far_col_map_check
        ; b1:5027 LDD col_out_y ; corrected y and z
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; b1:502A STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:502C LDD col_out_z
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; b1:502F STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:5031 JMP climb_end
        jmp climb_end
