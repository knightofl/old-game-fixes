; CODE3: translated from the arcade code b5:5C9C - b5:5F35

; Item kind 1, the lift of mission 1. In: X = item, called on every second frame, as all item handlers here ($BB91). +$1B = state, b7 = started.
item_lift:
        ; b5:5C9C LDY #item_lift_tbl ; handler by state
        ldx #<(item_lift_tbl)
        stx z:rY
        ldx #>(item_lift_tbl)
        stx z:rY+1
        ; b5:5CA0 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b5:5CA3 ANDA #$7F
        and #$7F
        ; b5:5CA5 LSLA
        asl a
        ; b5:5CA6 JMP [A,Y]
        tax
        jmp (T_b5_5CA6,x)

; State 0: down at z $100. Goes up when the waves of enemies from the other lift are over (gate_flags b2).
lift_wait_call:
        ; b5:5CB2 LDA gate_flags
        lda a:gate_flags
        ; b5:5CB5 ANDA #$04
        and #$04
        ; b5:5CB7 BEQ b5_loc_5CBE
        beq b5_loc_5CBE
        ; b5:5CB9 LDA #$01 ; state 1
        lda #$01
        ; b5:5CBB STA <$1B,X
        ldy #27
        sta (rX),y
b5_loc_5CBE:
        ; b5:5CBE RTS
        rts

; State 1: up by 2 pixels per call to z $1C0. The boss (ninth enemy record) stands on it, in pose 3 turned to the left; at the top he comes into play.
lift_go_up:
        ; b5:5CBF PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:5CC1 LDU #enemies ; address of enemy record 8
        ldx #<(enemies)
        stx z:rU
        ldx #>(enemies)
        stx z:rU+1
        ; b5:5CC4 LDB #$08
        ldx #$08
        stx z:rB
        ; b5:5CC6 LDA #$55
        lda #$55
        ; b5:5CC8 MUL
        jsr mul8
        ; b5:5CC9 LEAU D,U
        tax
        clc
        lda z:rB
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b5:5CCB LDA #$83 ; pose 3, mirrored
        lda #$83
        ; b5:5CCD STA <<2,U
        ldy #2
        sta (rU),y
        ; b5:5CCF LDA #$80 ; looks to the left
        lda #$80
        ; b5:5CD1 STA <<3,U
        ldy #3
        sta (rU),y
        ; b5:5CD3 LDA <$1B,X ; b7 clear = first call
        ldy #27
        lda (rX),y
        ; b5:5CD6 BMI b5_loc_5CE2
        bmi b5_loc_5CE2
        ; b5:5CD8 ORA #$80
        ora #$80
        ; b5:5CDA STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:5CDD LDA #$10 ; sound $10: lift moves, sent past the attract mode test
        lda #$10
        ; b5:5CDF STA IO_SOUNDLATCH
        jsr snd_cmd
b5_loc_5CE2:
        ; b5:5CE2 LDD <<8,X ; 2 pixels up
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5CE4 ADDD #$0002
        tax
        clc
        lda z:rB
        adc #$02
        sta z:rB
        txa
        adc #$00
        ; b5:5CE7 STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:5CE9 CMPD #$01C0
        cmp #$01
        bne L585_
        ldx z:rB
        cpx #$C0
L585_:
        ; b5:5CED BCS b5_loc_5CFF ; not yet at the top
        bcc b5_loc_5CFF
        ; b5:5CEF LDD #$01C0 ; height of the platform in the hall
        ldx #$C0
        stx z:rB
        lda #$01
        ; b5:5CF2 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5CF4 LDA #$02 ; state 2: wait for the players
        lda #$02
        ; b5:5CF6 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:5CF9 LDA ,U ; b6 = in play: the boss may act and be hit
        lda (rU)
        ; b5:5CFB ORA #$40
        ora #$40
        ; b5:5CFD STA ,U
        sta (rU)
b5_loc_5CFF:
        ; b5:5CFF LDA ,U ; active, movement by direction and speed; b6 stays off on the way
        lda (rU)
        ; b5:5D01 ORA #$81
        ora #$81
        ; b5:5D03 STA ,U
        sta (rU)
        ; b5:5D05 LDD <<4,X ; stands in the middle of the lift ...
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5D07 ADDD #$0000
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$00
        ; b5:5D0A STD <<4,U ; x of the boss
        ldy #4
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b5:5D0C LDD <<6,X ; ... 4 pixels nearer to the viewer
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5D0E ADDD #$FFFC
        tax
        clc
        lda z:rB
        adc #$FC
        sta z:rB
        txa
        adc #$FF
        ; b5:5D11 STD <<6,U
        ldy #6
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b5:5D13 LDD <<8,X ; same height
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5D15 ADDD #$0000
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$00
        ; b5:5D18 STD <<8,U
        ldy #8
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b5:5D1A LDA <$1B,X ; state 2 = arrived in this call
        ldy #27
        lda (rX),y
        ; b5:5D1D CMPA #$02
        cmp #$02
        ; b5:5D1F BNE b5_loc_5D2B
        bne b5_loc_5D2B
        ; b5:5D21 LDB #$FF ; short pause, so that the sound CPU has read the last command
        ldx #$FF
        stx z:rB
b5_loc_5D23:
        ; b5:5D23 DECB
        dec z:rB
        ; b5:5D24 BNE b5_loc_5D23
        bne b5_loc_5D23
        ; b5:5D26 LDA #$FE ; sound $FE: effect off
        lda #$FE
        ; b5:5D28 STA IO_SOUNDLATCH
        jsr snd_cmd
b5_loc_5D2B:
        ; b5:5D2B PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rol a
        eor #1
        ror a
        rts

; State 2: the lift waits at the top until both players have walked onto it at the end of the mission ($AFC6; a missing player counts as ready).
lift_wait_players:
        ; b5:5D2D LDA <$1B,X ; b7 clear = first call
        ldy #27
        lda (rX),y
        ; b5:5D30 BMI b5_loc_5D41
        bmi b5_loc_5D41
        ; b5:5D32 ORA #$80
        ora #$80
        ; b5:5D34 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:5D37 LDB #$FF ; short pause for the sound CPU
        ldx #$FF
        stx z:rB
b5_loc_5D39:
        ; b5:5D39 DECB
        dec z:rB
        ; b5:5D3A BNE b5_loc_5D39
        bne b5_loc_5D39
        ; b5:5D3C LDA #$03 ; sound $03
        lda #$03
        ; b5:5D3E JSR sound_play_b5
        jsr sound_play_b5
b5_loc_5D41:
        ; b5:5D41 LDA lift_flags ; b0, b1 = players ready
        lda a:lift_flags
        ; b5:5D44 ANDA #$03
        and #$03
        ; b5:5D46 CMPA #$03
        cmp #$03
        ; b5:5D48 BNE b5_loc_5D4F
        bne b5_loc_5D4F
        ; b5:5D4A LDA #$03 ; state 3
        lda #$03
        ; b5:5D4C STA <$1B,X
        ldy #27
        sta (rX),y
b5_loc_5D4F:
        ; b5:5D4F RTS
        rol a
        eor #1
        ror a
        rts

; State 3: down by 2 pixels per call to z $100. The players are not updated meanwhile ($AFD0); their height is copied from the lift.
lift_go_down:
        ; b5:5D50 LDA <$1B,X ; b7 clear = first call
        ldy #27
        lda (rX),y
        ; b5:5D53 BMI b5_loc_5D5F
        bmi b5_loc_5D5F
        ; b5:5D55 ORA #$80
        ora #$80
        ; b5:5D57 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:5D5A LDA #$10 ; sound $10: lift moves
        lda #$10
        ; b5:5D5C JSR sound_play_b5
        jsr sound_play_b5
b5_loc_5D5F:
        ; b5:5D5F LDD <<8,X ; 2 pixels down
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5D61 SUBD #$0002
        tax
        sec
        lda z:rB
        sbc #$02
        sta z:rB
        txa
        sbc #$00
        ; b5:5D64 STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:5D66 CMPD #$0100
        cmp #$01
        bne L586_
        ldx z:rB
        cpx #$00
L586_:
        rol a
        eor #1
        ror a
        ; b5:5D6A BCC lift_carry_players ; not yet at the bottom
        bcc lift_carry_players
        ; b5:5D6C LDD #$0100 ; ground
        stz z:rB
        lda #$01
        ; b5:5D6F STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5D71 LDA #$04 ; state 4
        lda #$04
        ; b5:5D73 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:5D76 LDA lift_flags
        lda a:lift_flags
        ; b5:5D79 ORA #$04 ; b2 = arrived, the walk-out script goes on
        ora #$04
        ; b5:5D7B STA lift_flags
        sta a:lift_flags
        ; b5:5D7E LDA #$FE ; sound $FE: effect off
        lda #$FE
        ; b5:5D80 JSR sound_play_b5
        jsr sound_play_b5
        ; b5:5D83 LDA #$02 ; sprite palette set 2, for the next mission
        lda #$02
        ; b5:5D85 STA <pal_set_spr
        sta z:pal_set_spr
lift_carry_players:
        ; b5:5D87 LDD <<8,X ; carry both players
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5D89 STD p1_z ; z of player 1
        sta a:p1_z
        ldx z:rB
        stx a:p1_z+1
        ; b5:5D8C STD player2+$08 ; z of player 2, also when he does not play
        sta a:player2+$08
        ldx z:rB
        stx a:player2+$08+1
        ; b5:5D8F RTS
        rts

; State 4: free the item when it is more than 64 pixels left of the camera.
lift_free:
        ; b5:5D90 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5D92 ADDD #$0040
        tax
        clc
        lda z:rB
        adc #$40
        sta z:rB
        txa
        adc #$00
        ; b5:5D95 CMPD <cam_x
        cmp z:cam_x
        bne L587_
        ldx z:rB
        cpx z:cam_x+1
L587_:
        ; b5:5D98 BCC b5_loc_5DA5
        bcs b5_loc_5DA5
        ; b5:5D9A LDD #$0000 ; record free, lift_flags and pointer cleared
        stz z:rB
        lda #$00
        ; b5:5D9D STA ,X
        sta (rX)
        ; b5:5D9F STA lift_flags
        sta a:lift_flags
        ; b5:5DA2 STD lift_item
        sta a:lift_item
        ldx z:rB
        stx a:lift_item+1
b5_loc_5DA5:
        ; b5:5DA5 RTS
        rol a
        eor #1
        ror a
        rts

; Item kind $0D: door of the lift that brings enemies in mission 1. Steps 0-4 (closed - open), 8 frames each.
; In: lift_door_ctl from b0:5E05 (b4 = open) and b0:5E98 (b3 = close). Out: b7 = fully open, b5 = moving; b2-b0 are the floor lamps and stay.
item_lift_door:
        ; b5:5EB4 LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b5:5EB7 TFR A,B
        sta z:rB
        ; b5:5EB9 ANDA #$20 ; b5 = already moving
        and #$20
        ; b5:5EBB BNE lift_door_step
        bne lift_door_step
        ; b5:5EBD BITB #$18 ; b4, b3 = a request
        tax
        lda z:rB
        and #$18
        sax
        ; b5:5EBF BEQ b5_loc_5EEB ; nothing to do
        beq b5_loc_5EEB
        ; b5:5EC1 LDA lift_door_ctl ; b4 = open, else close
        lda a:lift_door_ctl
        ; b5:5EC4 BITA #$10 ; b4: open
        bit #$10
        ; b5:5EC6 BEQ b5_loc_5ED2
        beq b5_loc_5ED2
        ; b5:5EC8 LDA <$16,X ; +$16 b7 clear = opening
        ldy #22
        lda (rX),y
        ; b5:5ECB ANDA #$7F
        and #$7F
        ; b5:5ECD STA <$16,X
        ldy #22
        sta (rX),y
        ; b5:5ED0 BRA b5_loc_5EDA
        bra b5_loc_5EDA
b5_loc_5ED2:
        ; b5:5ED2 LDA <$16,X ; +$16 b7 set = closing
        ldy #22
        lda (rX),y
        ; b5:5ED5 ORA #$80
        ora #$80
        ; b5:5ED7 STA <$16,X ; closing
        ldy #22
        sta (rX),y
b5_loc_5EDA:
        ; b5:5EDA LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b5:5EDD ANDA #$C7 ; b5-b3 off, lamps and b7 kept
        and #$C7
        ; b5:5EDF ORA #$20 ; moving
        ora #$20
        ; b5:5EE1 STA lift_door_ctl
        sta a:lift_door_ctl
        ; b5:5EE4 LDA #$11 ; sound $11: door
        lda #$11
        ; b5:5EE6 JSR sound_play_b5
        jsr sound_play_b5
        ; b5:5EE9 BRA lift_door_step
        bra lift_door_step
b5_loc_5EEB:
        ; b5:5EEB RTS
        rts
lift_door_step:
        ; b5:5EEC DEC <$19,X ; time of the picture
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:5EEF BNE b5_loc_5EEB
        bne b5_loc_5EEB
        ; b5:5EF1 LDA <$16,X
        ldy #22
        lda (rX),y
        ; b5:5EF4 BMI b5_loc_5F13
        bmi b5_loc_5F13
        ; b5:5EF6 LDA <$18,X ; opening
        ldy #24
        lda (rX),y
        ; b5:5EF9 CMPA #$04 ; fully open already
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5EFB BEQ lift_door_show_step
        beq lift_door_show_step
        ; b5:5EFD INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:5F00 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5F03 CMPA #$04 ; not yet fully open
        cmp #$04
        rol a
        eor #1
        ror a
        ; b5:5F05 BCS lift_door_show_step
        bcs lift_door_show_step
        ; b5:5F07 LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b5:5F0A ANDA #$07
        and #$07
        ; b5:5F0C ORA #$80 ; b7 = open, no longer moving: the enemies come out (b0:5E47)
        ora #$80
        ; b5:5F0E STA lift_door_ctl
        sta a:lift_door_ctl
        ; b5:5F11 BRA lift_door_show_step
        bra lift_door_show_step
b5_loc_5F13:
        ; b5:5F13 LDA <$18,X ; closing
        ldy #24
        lda (rX),y
        ; b5:5F16 BEQ lift_door_show_step ; closed already
        beq lift_door_show_step
        ; b5:5F18 DEC <$18,X
        ldy #24
        lda (rX),y
        dec a
        sta (rX),y
        ; b5:5F1B BNE lift_door_show_step
        bne lift_door_show_step
        ; b5:5F1D LDA lift_door_ctl
        lda a:lift_door_ctl
        ; b5:5F20 ANDA #$07 ; b7 and b5 off = closed
        and #$07
        ; b5:5F22 STA lift_door_ctl ; report: closed
        sta a:lift_door_ctl
lift_door_show_step:
        ; b5:5F25 LDY #lift_door_pose ; show the step
        ldx #<(lift_door_pose)
        stx z:rY
        ldx #>(lift_door_pose)
        stx z:rY+1
        ; b5:5F29 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5F2C LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5F2E STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:5F30 LDB #$04 ; 4 updates = 8 frames
        ldx #$04
        stx z:rB
        ; b5:5F32 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
        ; b5:5F35 RTS
        rts
