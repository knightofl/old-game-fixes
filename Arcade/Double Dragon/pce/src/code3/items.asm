; CODE3: translated from the arcade code BC63 - CED3

; Item kind 0 (oil drum), one update every second pass: first frame of a state, movement, state routine, choice of the next state.
; States: 0 carried, 1 knocked loose, 2 thrown, 5 at rest, 6 rolls, 7 rebound from a wall, 8 rolls on, 9 on a conveyor belt,
; $0A into a pit, $0B over an edge, $0C sinks in water, $0D-$0F bounces 1-3, $12 removed, $13 kicked. The states are changed at $CBC1
item0_update:
        ; BC63 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; BC65 LBSR item0_state_begin
        jsr item0_state_begin
        ; BC68 LBSR item_move ; move, collision with the map
        jsr item_move
        ; BC6B LBSR item0_state_run
        jsr item0_state_run
        ; BC6E LBSR item_next_state ; next state from the collision result
        jsr item_next_state
        ; BC71 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; First frame of a state: b7 = initialised, run the set-up, clear the timers
item0_state_begin:
        ; BC73 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; BC76 BMI loc_BC8C ; already initialised
        bmi loc_BC8C
        ; BC78 ORA #$80
        ora #$80
        ; BC7A STA <$1B,X
        ldy #27
        sta (rX),y
        ; BC7D ANDA #$7F ; state number
        and #$7F
        ; BC7F LSLA
        asl a
        ; BC80 LDY #item0_begin_tbl
        ldx #<(item0_begin_tbl)
        stx z:rY
        ldx #>(item0_begin_tbl)
        stx z:rY+1
        ; BC84 JSR [A,Y] ; set-up routine
        tax
        jsr JT_BC84
        ; BC86 CLR <$19,X ; step and timer start at 0
        ldy #25
        cla
        sta (rX),y
        ; BC89 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
loc_BC8C:
        ; BC8C RTS
        rts

; States 3, 4, $10, $11
item0_begin_none:
        ; BCB5 RTS  ; never run: these states belong to dynamite (3, 4, $10) and knife (3, $11)
        rts

; States 0 and $0C: motion mode 1, speed 0
item0_begin_stop:
        ; BCB6 LDA ,X
        lda (rX)
        ; BCB8 ANDA #$F0
        and #$F0
        ; BCBA ORA #$01 ; low nibble of +0 = motion mode for b0:401E: 1 = heading and speed, 2 = velocity with gravity
        ora #$01
        ; BCBC STA ,X
        sta (rX)
        ; BCBE CLR <<$0E,X
        ldy #14
        cla
        sta (rX),y
        ; BCC0 RTS
        rts

; State 1: ballistic flight, parameter set 0
item0_begin_eject:
        ; BCC1 LDA #$00 ; launch entry 0: X 2.00, up 6.00, gravity 0.50
        lda #$00
        ; BCC3 LBSR item_launch ; sets motion mode 2 and the speeds, X speed by facing
        jsr item_launch
        ; BCC6 RTS
        rts

; State 2 (thrown by its owner): ballistic flight, parameter set 1
item0_begin_throw:
        ; BCC7 LDA #$01 ; launch entry 1: X 3.50, up 2.25, gravity 1.00
        lda #$01
        ; BCC9 LBSR item_launch
        jsr item_launch
        ; BCCC RTS
        rts

; State 5: stop
item0_begin_rest:
        ; BCCD LBSR item0_begin_stop
        jsr item0_begin_stop
        ; BCD0 RTS
        rts

; State 6: move along the heading with speed $10
item0_begin_slide:
        ; BCD1 CLR <$1E,X ; forget who threw it
        ldy #30
        cla
        sta (rX),y
        ; BCD4 LDA ,X
        lda (rX)
        ; BCD6 ANDA #$F0 ; motion mode 1
        and #$F0
        ; BCD8 ORA #$01
        ora #$01
        ; BCDA STA ,X
        sta (rX)
        ; BCDC LDA #$10 ; speed $10 = 2 pixels per update, 1 per frame
        lda #$10
        ; BCDE STA <<$0E,X
        ldy #14
        sta (rX),y
        ; BCE0 RTS
        rts

; State 7: turn round, X speed $200 less. Only a negative result becomes $100: a speed of $200-$2FF comes out as 0-$FF (same in the
; other kinds). In the air after a throw ($380) this gives 1.50 pixels per update. Not seen in play: no drum was thrown against a wall
item0_begin_rebound:
        ; BCE1 LEAS <<-1,S
        phx
        ; BCE3 CLR ,S ; ,S = 1 when it was moving to the left
        tsx
        stz a:$2101+0,x
        ; BCE5 LDA <<$0F,X
        ldy #15
        lda (rX),y
        ; BCE7 BPL loc_BCF2
        bpl loc_BCF2
        ; BCE9 LDD #$0000
        stz z:rB
        lda #$00
        ; BCEC SUBD <<$0F,X ; the absolute X speed
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; BCEE STD <<$0F,X ; keep it for the subtraction
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; BCF0 INC ,S
        tsx
        inc a:$2101+0,x
loc_BCF2:
        ; BCF2 LDD <<$0F,X
        ldy #16
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; BCF4 SUBD #$0200 ; loses 2.00 pixels per update
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$02
        tax
        ; BCF7 BPL loc_BCFC
        bpl loc_BCFC
        ; BCF9 LDD #$0100 ; slower than 2.00: 1.00
        stz z:rB
        lda #$01
loc_BCFC:
        ; BCFC STD <<$0F,X ; new speed, still positive
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; BCFE LDA ,S
        tsx
        lda a:$2101+0,x
        ; BD00 BNE loc_BD09 ; it moved to the left: positive now
        bne loc_BD09
        ; BD02 LDD #$0000 ; it was moving to the right: now to the left
        stz z:rB
        lda #$00
        ; BD05 SUBD <<$0F,X ; negate
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; BD07 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_BD09:
        ; BD09 LEAS <<1,S
        plx
        ; BD0B LDA <<3,X
        ldy #3
        lda (rX),y
        ; BD0D EORA #$80 ; turn the picture round too
        eor #$80
        ; BD0F STA <<3,X
        ldy #3
        sta (rX),y
        ; BD11 RTS
        rts

; State 8: rolls on after landing; kind 0 bounces instead (states $0D-$0F), so it is never set for it
item0_begin_roll:
        ; BD12 LBSR item0_begin_slide
        jsr item0_begin_slide
        ; BD15 RTS
        rts

; State 9: a conveyor belt (floor kind 9) moves it to the right, 2 pixels per update
item0_begin_carried:
        ; BD16 LDA ,X
        lda (rX)
        ; BD18 ANDA #$F0
        and #$F0
        ; BD1A ORA #$01 ; motion mode 1
        ora #$01
        ; BD1C STA ,X
        sta (rX)
        ; BD1E LDA #$10
        lda #$10
        ; BD20 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; BD22 LDA #$40 ; heading $40 = +X
        lda #$40
        ; BD24 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; BD26 RTS
        rts

; State $0A: over a pit (floor kind 4 or 7): launch entry $11, to the right and down. Freed at once in mission 1 ($CD1E), so only
; the holes of the bridge in mission 2 can lead here
item0_begin_fall:
        ; BD27 LDA #$11
        lda #$11
        ; BD29 LBSR item_launch
        jsr item_launch
        ; BD2C RTS
        rts

; State $0B: rolled over an edge: straight fall, launch entry $10
item0_begin_edge:
        ; BD2D LDA #$10
        lda #$10
        ; BD2F LBSR item_launch
        jsr item_launch
        ; BD32 RTS
        rts

; State $0D: first floor contact: sound, vertical speed reversed and reduced by $600
item0_begin_bounce1:
        ; BD33 LDA #$84 ; sound $84, an oil drum hits the floor
        lda #$84
        ; BD35 LBSR far_sound_play ; only here; the later bounces are silent
        jsr sound_play
        ; BD38 LDD #$0000
        stz z:rB
        lda #$00
        ; BD3B SUBD <$11,X ; +$11 = vertical speed, 1/256 pixel
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; BD3E STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; BD41 SUBD #$0600 ; 6.00 of the speed is lost
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$06
        ; BD44 STD <$11,X ; what is left of it now points upwards
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; BD47 RTS
        rts

; State $0E: second floor contact, 5.00 lost
item0_begin_bounce2:
        ; BD48 LDD #$0000
        stz z:rB
        lda #$00
        ; BD4B SUBD <$11,X
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; BD4E STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; BD51 SUBD #$0500
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$05
        ; BD54 STD <$11,X ; 7.25 in, 2.25 out, for instance
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; BD57 RTS
        rts

; State $0F: third floor contact, 1.00 lost
item0_begin_bounce3:
        ; BD58 LDD #$0000
        stz z:rB
        lda #$00
        ; BD5B SUBD <$11,X
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; BD5E STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; BD61 SUBD #$0100
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$01
        ; BD64 STD <$11,X ; slower than 1.00 on arrival: the item goes on downwards and the next contact follows at once
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; BD67 RTS
        rts

; State $12: set at $CD1B, but the record is freed in the same moment, so this is never run
item0_begin_fall2:
        ; BD68 LDA #$11
        lda #$11
        ; BD6A LBSR item_launch
        jsr item_launch
        ; BD6D RTS
        rts

; State $13: kicked by a player ($97A2): rolls along the heading with speed $30 = 6 pixels per update.
; The RTS is missing: it runs on into item0_state_run and does one update more than it should (kinds 3 and 4 have the RTS)
item0_begin_fast_slide:
        ; BD6E LDA ,X
        lda (rX)
        ; BD70 ANDA #$F0
        and #$F0
        ; BD72 ORA #$01 ; motion mode 1
        ora #$01
        ; BD74 STA ,X
        sta (rX)
        ; BD76 LDA #$30
        lda #$30
        ; BD78 STA <<$0E,X ; no RTS: runs on into item0_state_run
        ldy #14
        sta (rX),y

; State routine sets the picture; b7 of the picture is turned when the item faces left. In: X item
item0_state_run:
        ; BD7A LDA <$1B,X
        ldy #27
        lda (rX),y
        ; BD7D ANDA #$7F ; state number
        and #$7F
        ; BD7F LSLA
        asl a
        ; BD80 LDY #item0_state_tbl
        ldx #<(item0_state_tbl)
        stx z:rY
        ldx #>(item0_state_tbl)
        stx z:rY+1
        ; BD84 JSR [A,Y]
        tax
        jsr JT_BD84
        ; BD86 LDA <<3,X
        ldy #3
        lda (rX),y
        ; BD88 BPL loc_BD90 ; faces right
        bpl loc_BD90
        ; BD8A LDA <<2,X ; turn b7 of the picture
        ldy #2
        lda (rX),y
        ; BD8C EORA #$80 ; mirror
        eor #$80
        ; BD8E STA <<2,X
        ldy #2
        sta (rX),y
loc_BD90:
        ; BD90 RTS
        rts

; States 3, 4, $10, $11
item0_state_none:
        ; BDB9 RTS
        rts

; State 0: placed at the hand of the owner, by the pose of the owner
item0_held:
        ; BDBA LBSR item_follow_holder ; position and picture by holder type and pose ($CE38)
        jsr item_follow_holder
        ; BDBD RTS
        rts

; State 1: spins, 4 updates per picture; the third picture stays until the floor is reached
item0_ejected:
        ; BDBE LDY #item0_ejected_pose ; picture by step
        ldx #<(item0_ejected_pose)
        stx z:rY
        ldx #>(item0_ejected_pose)
        stx z:rY+1
        ; BDC2 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BDC5 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BDC7 STA <<2,X
        ldy #2
        sta (rX),y
        ; BDC9 INC <$19,X ; updates in this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BDCC LDY #item0_ejected_time ; updates by step
        ldx #<(item0_ejected_time)
        stx z:rY
        ldx #>(item0_ejected_time)
        stx z:rY+1
        ; BDD0 LDA <$18,X
        ldy #24
        lda (rX),y
        ; BDD3 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; BDD6 CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; BDD8 BCS loc_BDE0 ; not over yet
        bcc loc_BDE0
        ; BDDA CLR <$19,X ; next step
        ldy #25
        cla
        sta (rX),y
        ; BDDD INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_BDE0:
        ; BDE0 RTS
        rts

; State 2: as state 1
item0_thrown:
        ; BDE9 LDY #item0_thrown_pose ; picture by step
        ldx #<(item0_thrown_pose)
        stx z:rY
        ldx #>(item0_thrown_pose)
        stx z:rY+1
        ; BDED LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BDF0 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BDF2 STA <<2,X
        ldy #2
        sta (rX),y
        ; BDF4 INC <$19,X ; updates in this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BDF7 LDY #item0_thrown_time ; updates by step
        ldx #<(item0_thrown_time)
        stx z:rY
        ldx #>(item0_thrown_time)
        stx z:rY+1
        ; BDFB LDA <$18,X
        ldy #24
        lda (rX),y
        ; BDFE LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; BE01 CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; BE03 BCS loc_BE0B ; not over yet
        bcc loc_BE0B
        ; BE05 CLR <$19,X ; next step
        ldy #25
        cla
        sta (rX),y
        ; BE08 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_BE0B:
        ; BE0B RTS
        rts

; State 5: lies on the floor, pose 5
item0_rest:
        ; BE14 LDA #$05 ; picture 5 = lying
        lda #$05
        ; BE16 STA <<2,X
        ldy #2
        sta (rX),y
        ; BE18 RTS
        rts

; States 6 and $13: rolls and loses speed, then state 5. From speed $10 this takes about 32 passes, from $30 96
item0_slide:
        ; BE19 LDA <<$0E,X
        ldy #14
        lda (rX),y
        ; BE1B BNE loc_BE24 ; still rolling
        bne loc_BE24
        ; BE1D LDA #$05 ; standing still: at rest. The picture is not stored again, so a drum facing left flips for this update (bug)
        lda #$05
        ; BE1F STA <$1B,X
        ldy #27
        sta (rX),y
        ; BE22 BRA loc_BE55
        bra loc_BE55
loc_BE24:
        ; BE24 LDA <frame_count
        lda z:frame_count
        ; BE26 ANDA #$04 ; friction only in 4 of 8 passes, that is in 2 of 4 updates
        and #$04
        ; BE28 BEQ loc_BE30
        beq loc_BE30
        ; BE2A LDA <<$0E,X
        ldy #14
        lda (rX),y
        ; BE2C SUBA #$02 ; friction: 2 less while bit 2 of the frame counter is set
        sec
        sbc #$02
        ; BE2E STA <<$0E,X ; goes down to exactly 0
        ldy #14
        sta (rX),y
loc_BE30:
        ; BE30 LDY #item0_slide_pose ; three pictures of 4 updates in turn
        ldx #<(item0_slide_pose)
        stx z:rY
        ldx #>(item0_slide_pose)
        stx z:rY+1
        ; BE34 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BE37 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BE39 STA <<2,X
        ldy #2
        sta (rX),y
        ; BE3B INC <$19,X ; updates in this picture
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BE3E LDA <$19,X
        ldy #25
        lda (rX),y
        ; BE41 CMPA #$04
        cmp #$04
        ; BE43 BCS loc_BE55 ; not over yet
        bcc loc_BE55
        ; BE45 CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; BE48 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; BE4B LDA <$18,X
        ldy #24
        lda (rX),y
        ; BE4E CMPA #$03 ; 3 pictures
        cmp #$03
        ; BE50 BCS loc_BE55
        bcc loc_BE55
        ; BE52 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
loc_BE55:
        ; BE55 RTS
        rts

; State 7: tumbles back, 3 updates per picture. Not seen in play: a drum was never thrown against a wall
item0_rebound:
        ; BE5A LDY #item0_rebound_pose
        ldx #<(item0_rebound_pose)
        stx z:rY
        ldx #>(item0_rebound_pose)
        stx z:rY+1
        ; BE5E LDB <$18,X ; picture by step
        ldy #24
        lda (rX),y
        sta z:rB
        ; BE61 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BE63 STA <<2,X
        ldy #2
        sta (rX),y
        ; BE65 INC <$19,X ; updates in this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BE68 LDY #item0_rebound_time ; updates by step
        ldx #<(item0_rebound_time)
        stx z:rY
        ldx #>(item0_rebound_time)
        stx z:rY+1
        ; BE6C LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BE6F LDA <$19,X
        ldy #25
        lda (rX),y
        ; BE72 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; BE74 BCS loc_BE7C ; not over yet
        bcc loc_BE7C
        ; BE76 CLR <$19,X ; next step
        ldy #25
        cla
        sta (rX),y
        ; BE79 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_BE7C:
        ; BE7C RTS
        rts

; State 8: five pictures, 2 updates each, then state 6. Never run for kind 0, see $BD12
item0_roll:
        ; BE89 LDY #item0_roll_pose
        ldx #<(item0_roll_pose)
        stx z:rY
        ldx #>(item0_roll_pose)
        stx z:rY+1
        ; BE8D LDB <$18,X ; picture by step
        ldy #24
        lda (rX),y
        sta z:rB
        ; BE90 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BE92 STA <<2,X
        ldy #2
        sta (rX),y
        ; BE94 INC <$19,X ; updates in this picture
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BE97 LDA <$19,X
        ldy #25
        lda (rX),y
        ; BE9A CMPA #$02
        cmp #$02
        ; BE9C BCS loc_BEB0 ; 2 updates
        bcc loc_BEB0
        ; BE9E CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; BEA1 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; BEA4 LDA <$18,X
        ldy #24
        lda (rX),y
        ; BEA7 CMPA #$05 ; 5 pictures
        cmp #$05
        ; BEA9 BCS loc_BEB0
        bcc loc_BEB0
        ; BEAB LDA #$06 ; state 6 = rolls
        lda #$06
        ; BEAD STA <$1B,X
        ldy #27
        sta (rX),y
loc_BEB0:
        ; BEB0 RTS
        rts

; States 9 and $0A: pose 5
item0_carried:
        ; BEB6 LDA #$05 ; picture 5 = lying
        lda #$05
        ; BEB8 STA <<2,X
        ldy #2
        sta (rX),y
        ; BEBA RTS
        rts

; State $0B: pose 5
item0_edge:
        ; BEBB LDA #$05 ; picture 5 = lying
        lda #$05
        ; BEBD STA <<2,X
        ldy #2
        sta (rX),y
        ; BEBF RTS
        rts

; State $0C of all item kinds that can be carried: sinks in the water of mission 2: type $16 (splash), pictures 0-2, 2 updates each, then
; the record is freed. Only the counter of loose knives is corrected; the counters of kinds 0, 3, 4 and 5 stay one too high (bug).
; No item fell into the water in play; seen forced only
item_vanish:
        ; BEC0 LDA #$16 ; type $16 = splash
        lda #$16
        ; BEC2 STA <<1,X
        ldy #1
        sta (rX),y
        ; BEC4 LDA #$00
        lda #$00
        ; BEC6 ADDA <$18,X ; picture 0 + step
        clc
        ldy #24
        adc (rX),y
        ; BEC9 STA <<2,X
        ldy #2
        sta (rX),y
        ; BECB INC <$19,X ; updates in this picture
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BECE LDA <$19,X
        ldy #25
        lda (rX),y
        ; BED1 CMPA #$02 ; 2 updates
        cmp #$02
        ; BED3 BCS loc_BEEE
        bcc loc_BEEE
        ; BED5 CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; BED8 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; BEDB LDA <$18,X
        ldy #24
        lda (rX),y
        ; BEDE CMPA #$03 ; 3 pictures
        cmp #$03
        ; BEE0 BCS loc_BEEE
        bcc loc_BEEE
        ; BEE2 CLR ,X ; free the record
        cla
        sta (rX)
        ; BEE4 LDA <$17,X
        ldy #23
        lda (rX),y
        ; BEE7 CMPA #$06 ; kind 6, knife: one loose knife less
        cmp #$06
        ; BEE9 BNE loc_BEEE
        bne loc_BEEE
        ; BEEB DEC item6_free_n ; kind 5 has the same counter at $0E38, kinds 0, 4, 3 at $0E39-$0E3B: not corrected here
        dec a:item6_free_n
loc_BEEE:
        ; BEEE RTS
        rts

; State $0D: picture $0A for 4 updates, then 5 until the next floor contact
item0_bounce1:
        ; BEEF LDY #item0_bounce1_pose ; picture by step
        ldx #<(item0_bounce1_pose)
        stx z:rY
        ldx #>(item0_bounce1_pose)
        stx z:rY+1
        ; BEF3 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BEF6 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BEF8 STA <<2,X
        ldy #2
        sta (rX),y
        ; BEFA INC <$19,X ; updates in this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BEFD LDY #item0_bounce1_time ; updates by step
        ldx #<(item0_bounce1_time)
        stx z:rY
        ldx #>(item0_bounce1_time)
        stx z:rY+1
        ; BF01 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BF04 LDA <$19,X
        ldy #25
        lda (rX),y
        ; BF07 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; BF09 BCS loc_BF11 ; not over yet
        bcc loc_BF11
        ; BF0B CLR <$19,X ; next step
        ldy #25
        cla
        sta (rX),y
        ; BF0E INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_BF11:
        ; BF11 RTS
        rts

; State $0E: picture 7 for 4 updates, then 5 until the next floor contact
item0_bounce2:
        ; BF18 LDY #item0_bounce2_pose ; picture by step
        ldx #<(item0_bounce2_pose)
        stx z:rY
        ldx #>(item0_bounce2_pose)
        stx z:rY+1
        ; BF1C LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BF1F LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BF21 STA <<2,X
        ldy #2
        sta (rX),y
        ; BF23 INC <$19,X ; updates in this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BF26 LDY #item0_bounce2_time ; updates by step
        ldx #<(item0_bounce2_time)
        stx z:rY
        ldx #>(item0_bounce2_time)
        stx z:rY+1
        ; BF2A LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BF2D LDA <$19,X
        ldy #25
        lda (rX),y
        ; BF30 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; BF32 BCS loc_BF3A ; not over yet
        bcc loc_BF3A
        ; BF34 CLR <$19,X ; next step
        ldy #25
        cla
        sta (rX),y
        ; BF37 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_BF3A:
        ; BF3A RTS
        rts

; State $0F: picture 7 until the floor contact, then state 6
item0_bounce3:
        ; BF41 LDY #item0_bounce3_pose ; picture by step
        ldx #<(item0_bounce3_pose)
        stx z:rY
        ldx #>(item0_bounce3_pose)
        stx z:rY+1
        ; BF45 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BF48 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; BF4A STA <<2,X
        ldy #2
        sta (rX),y
        ; BF4C INC <$19,X ; updates in this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BF4F LDY #item0_bounce3_time ; updates by step
        ldx #<(item0_bounce3_time)
        stx z:rY
        ldx #>(item0_bounce3_time)
        stx z:rY+1
        ; BF53 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; BF56 LDA <$19,X
        ldy #25
        lda (rX),y
        ; BF59 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; BF5B BCS loc_BF63 ; not over yet
        bcc loc_BF63
        ; BF5D CLR <$19,X ; next step
        ldy #25
        cla
        sta (rX),y
        ; BF60 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_BF63:
        ; BF63 RTS
        rts

; State $12: picture 5 for 4 updates, then freed. Never run, see $BD68
item0_fall_gone:
        ; BF6C LDA #$05
        lda #$05
        ; BF6E STA <<2,X
        ldy #2
        sta (rX),y
        ; BF70 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; BF73 LDA <$19,X
        ldy #25
        lda (rX),y
        ; BF76 CMPA #$04 ; 4 updates
        cmp #$04
        ; BF78 BCS loc_BF7C
        bcc loc_BF7C
        ; BF7A CLR ,X
        cla
        sta (rX)
loc_BF7C:
        ; BF7C RTS
        rts

; Item kind 4 (box): same structure and state numbers as kind 0
item4_update:
        ; BF7D PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; BF7F LBSR item4_state_begin
        jsr item4_state_begin
        ; BF82 LBSR item_move ; move, collision with the map
        jsr item_move
        ; BF85 LBSR item4_animate ; picture of the state
        jsr item4_animate
        ; BF88 LBSR item_next_state ; next state from the collision result
        jsr item_next_state
        ; BF8B PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; First frame of a state: b7 = initialised, run the set-up, clear the timers
item4_state_begin:
        ; BF8D LDA <$1B,X
        ldy #27
        lda (rX),y
        ; BF90 BMI loc_BFA6 ; already initialised
        bmi loc_BFA6
        ; BF92 ORA #$80
        ora #$80
        ; BF94 STA <$1B,X
        ldy #27
        sta (rX),y
        ; BF97 ANDA #$7F ; state number
        and #$7F
        ; BF99 LSLA
        asl a
        ; BF9A LDY #item4_begin_tbl
        ldx #<(item4_begin_tbl)
        stx z:rY
        ldx #>(item4_begin_tbl)
        stx z:rY+1
        ; BF9E JSR [A,Y] ; set-up routine
        tax
        jsr JT_BF9E
        ; BFA0 CLR <$19,X ; step and timer start at 0
        ldy #25
        cla
        sta (rX),y
        ; BFA3 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
loc_BFA6:
        ; BFA6 RTS
        rts

; States 3, 4, $10, $11
item4_begin_none:
        ; BFCF RTS  ; never run: states of dynamite and knife
        rts

; States 0 and $0C: motion mode 1, speed 0
item4_begin_stop:
        ; BFD0 LDA ,X
        lda (rX)
        ; BFD2 ANDA #$F0
        and #$F0
        ; BFD4 ORA #$01 ; motion mode 1
        ora #$01
        ; BFD6 STA ,X
        sta (rX)
        ; BFD8 CLR <<$0E,X
        ldy #14
        cla
        sta (rX),y
        ; BFDA RTS
        rts

; State 1, knocked loose: ballistic flight, parameter set 3
item4_begin_eject:
        ; BFDB LDA #$03 ; launch entry 3: X 2.00, up 6.00, gravity 0.50
        lda #$03
        ; BFDD LBSR item_launch
        jsr item_launch
        ; BFE0 RTS
        rts

; State 2, thrown by its owner: ballistic flight, parameter set 4
item4_begin_throw:
        ; BFE1 LDA #$04 ; launch entry 4: X 3.50, up 2.00, gravity 1.00
        lda #$04
        ; BFE3 LBSR item_launch
        jsr item_launch
        ; BFE6 RTS
        rts

; State 5: stop
item4_begin_rest:
        ; BFE7 LBSR item4_begin_stop
        jsr item4_begin_stop
        ; BFEA RTS
        rts

; State 6: move along the heading with speed $10
item4_begin_slide:
        ; BFEB LDA ,X
        lda (rX)
        ; BFED ANDA #$F0
        and #$F0
        ; BFEF ORA #$01 ; motion mode 1
        ora #$01
        ; BFF1 STA ,X
        sta (rX)
        ; BFF3 LDA #$10 ; speed $10 = 2 pixels per update
        lda #$10
        ; BFF5 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; BFF7 RTS
        rts

; State 7: turn round, X speed $200 less, as at $BCE1; continues at $C000
item4_begin_rebound:
        ; BFF8 LEAS <<-1,S
        phx
        ; BFFA CLR ,S ; ,S = 1 when it moved to the left
        tsx
        stz a:$2101+0,x
        ; BFFC LDA <<$0F,X
        ldy #15
        lda (rX),y
        ; BFFE BPL loc_C009 ; it moves to the right
        bpl loc_C009
        ; C000 LDD #$0000 ; it flew to the left: absolute value of the speed
        stz z:rB
        lda #$00
        ; C003 SUBD <<$0F,X ; absolute value of the speed
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C005 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C007 INC ,S ; remember that the speed was negative
        tsx
        inc a:$2101+0,x
loc_C009:
        ; C009 LDD <<$0F,X ; speed without its sign, 1/256 pixel
        ldy #16
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; C00B SUBD #$0200 ; 2.00 pixels per update slower
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$02
        tax
        ; C00E BPL loc_C013 ; still positive: use it
        bpl loc_C013
        ; C010 LDD #$0100 ; but keep at least 1.00: only when it hits a second wall
        stz z:rB
        lda #$01
loc_C013:
        ; C013 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C015 LDA ,S ; was negative: leave it positive, was positive: negate, so the direction is reversed
        tsx
        lda a:$2101+0,x
        ; C017 BNE loc_C020
        bne loc_C020
        ; C019 LDD #$0000
        stz z:rB
        lda #$00
        ; C01C SUBD <<$0F,X
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C01E STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_C020:
        ; C020 LEAS <<1,S
        plx
        ; C022 LDA <<3,X ; the picture turns too
        ldy #3
        lda (rX),y
        ; C024 EORA #$80
        eor #$80
        ; C026 STA <<3,X
        ldy #3
        sta (rX),y
        ; C028 RTS
        rts

; State 8: same start as state 6. Nothing leads here, see item4_land
item4_init_land:
        ; C029 LBSR item4_begin_slide
        jsr item4_begin_slide
        ; C02C RTS
        rts

; State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item4_init_belt:
        ; C02D LDA ,X
        lda (rX)
        ; C02F ANDA #$F0
        and #$F0
        ; C031 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C033 STA ,X
        sta (rX)
        ; C035 LDA #$04 ; speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        lda #$04
        ; C037 STA <<$0E,X ; 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        ldy #14
        sta (rX),y
        ; C039 LDA #$40 ; angle $40 = +X, the direction of the belt
        lda #$40
        ; C03B STA <<$0D,X
        ldy #13
        sta (rX),y
        ; C03D RTS
        rts

; State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
; so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item4_init_belt_end:
        ; C03E LDA #$11 ; 4.00 forward; not reached, boxes exist only in mission 2
        lda #$11
        ; C040 LBSR item_launch
        jsr item_launch
        ; C043 RTS
        rts

; State $0B: straight fall, launch entry $10
item4_init_fall:
        ; C044 LDA #$10 ; a box kicked over the edge of the upper floor: straight down, gravity 1.00
        lda #$10
        ; C046 LBSR item_launch
        jsr item_launch
        ; C049 RTS
        rts

; State $0D: bounce, Z speed = -Z speed - 6.00, with sound $8A
item4_init_bounce1:
        ; C04A LDA #$8A ; sound of the first contact
        lda #$8A
        ; C04C LBSR far_sound_play
        jsr sound_play
        ; C04F LDD #$0000
        stz z:rB
        lda #$00
        ; C052 SUBD <$11,X ; reverse the Z speed: up again
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C055 STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; C058 SUBD #$0600 ; loses 6.00 pixels per update
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$06
        ; C05B STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C05E RTS
        rts

; State $0E: bounce, Z speed = -Z speed - 2.00
item4_init_bounce2:
        ; C05F LDD #$0000
        stz z:rB
        lda #$00
        ; C062 SUBD <$11,X ; reverse the Z speed: up again
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C065 STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; C068 SUBD #$0200 ; loses 2.00 pixels per update
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$02
        ; C06B STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C06E RTS
        rts

; State $0F: bounce, Z speed = -Z speed - 2.00
item4_init_bounce3:
        ; C06F LDD #$0000
        stz z:rB
        lda #$00
        ; C072 SUBD <$11,X ; reverse the Z speed: up again
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C075 STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; C078 SUBD #$0200 ; loses 2.00 pixels per update
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$02
        ; C07B STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C07E RTS
        rts

; State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item4_init_removed:
        ; C07F LDA #$11 ; 4.00 forward, no Z speed, gravity 1.00
        lda #$11
        ; C081 LBSR item_launch
        jsr item_launch
        ; C084 RTS
        rts

; State $13: like state 6 but speed $30
item4_init_fast_slide:
        ; C085 LDA ,X
        lda (rX)
        ; C087 ANDA #$F0
        and #$F0
        ; C089 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C08B STA ,X
        sta (rX)
        ; C08D LDA #$30 ; speed $30 = 6 pixels per update
        lda #$30
        ; C08F STA <<$0E,X ; 6 pixels per update
        ldy #14
        sta (rX),y
        ; C091 RTS
        rts

; Box (kind 4): run the per-update handler of the state, then apply the facing to the pose
item4_animate:
        ; C092 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; C095 ANDA #$7F ; without the set-up flag
        and #$7F
        ; C097 LSLA
        asl a
        ; C098 LDY #item4_state_tbl
        ldx #<(item4_state_tbl)
        stx z:rY
        ldx #>(item4_state_tbl)
        stx z:rY+1
        ; C09C JSR [A,Y] ; stores the pose in +2
        tax
        jsr JT_C09C
        ; C09E LDA <<3,X ; facing: b7 = to the left
        ldy #3
        lda (rX),y
        ; C0A0 BPL loc_C0A8
        bpl loc_C0A8
        ; C0A2 LDA <<2,X
        ldy #2
        lda (rX),y
        ; C0A4 EORA #$80 ; mirror the picture
        eor #$80
        ; C0A6 STA <<2,X
        ldy #2
        sta (rX),y
loc_C0A8:
        ; C0A8 RTS
        rts

; States 3, 4, $10, $11: nothing
item4_state_nop:
        ; C0D1 RTS  ; never set for a box
        rts

; State 0: follow the hand of the holder
item4_held:
        ; C0D2 LBSR item_follow_holder
        jsr item_follow_holder
        ; C0D5 RTS
        rts

; State 1: knocked or dropped out of the hand
; Pose from the first table by step +$18, held for the updates in the second table
item4_eject:
        ; C0D6 LDY #item4_eject_poses
        ldx #<(item4_eject_poses)
        stx z:rY
        ldx #>(item4_eject_poses)
        stx z:rY+1
        ; C0DA LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C0DD LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C0DF STA <<2,X
        ldy #2
        sta (rX),y
        ; C0E1 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C0E4 LDY #item4_eject_times
        ldx #<(item4_eject_times)
        stx z:rY
        ldx #>(item4_eject_times)
        stx z:rY+1
        ; C0E8 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C0EB LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C0EE CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C0F0 BCS loc_C0F8 ; its time is not over
        bcc loc_C0F8
        ; C0F2 CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C0F5 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C0F8:
        ; C0F8 RTS
        rts

; State 2: thrown
; Pose from the first table by step +$18, held for the updates in the second table
item4_throw:
        ; C0FD LDY #item4_throw_poses
        ldx #<(item4_throw_poses)
        stx z:rY
        ldx #>(item4_throw_poses)
        stx z:rY+1
        ; C101 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C104 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C106 STA <<2,X
        ldy #2
        sta (rX),y
        ; C108 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C10B LDY #item4_throw_times
        ldx #<(item4_throw_times)
        stx z:rY
        ldx #>(item4_throw_times)
        stx z:rY+1
        ; C10F LDA <$18,X
        ldy #24
        lda (rX),y
        ; C112 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C115 CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C117 BCS loc_C11F ; its time is not over
        bcc loc_C11F
        ; C119 INC <$18,X ; not reached: the time of the pose is $FF
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C11C CLR <$19,X
        ldy #25
        cla
        sta (rX),y
loc_C11F:
        ; C11F RTS
        rts

; State 5: lies on the floor, pose 0
item4_rest:
        ; C124 LDA #$00
        lda #$00
        ; C126 STA <<2,X
        ldy #2
        sta (rX),y
        ; C128 RTS
        rts

; States 6 and $13: slide along the floor, slowing down, then rest
; The item rests after 16 updates even if some speed is left
item4_slide:
        ; C129 LDA <<$0E,X ; polar speed, 8 = 1 pixel per update
        ldy #14
        lda (rX),y
        ; C12B BEQ loc_C139 ; stands already
        beq loc_C139
        ; C12D LDA <frame_count
        lda z:frame_count
        ; C12F ANDA #$04 ; slow down by 2 only while frame counter bit 2 is set
        and #$04
        ; C131 BEQ loc_C139
        beq loc_C139
        ; C133 LDA <<$0E,X
        ldy #14
        lda (rX),y
        ; C135 SUBA #$02
        sec
        sbc #$02
        ; C137 STA <<$0E,X ; 6 -> 0 in 24 updates at most
        ldy #14
        sta (rX),y
loc_C139:
        ; C139 LDA #$00
        lda #$00
        ; C13B STA <<2,X
        ldy #2
        sta (rX),y
        ; C13D INC <$19,X ; updates since the slide began
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C140 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C143 CMPA #$10 ; 16 updates = 32 frames
        cmp #$10
        ; C145 BCS loc_C14C
        bcc loc_C14C
        ; C147 LDA #$05 ; rest
        lda #$05
        ; C149 STA <$1B,X
        ldy #27
        sta (rX),y
loc_C14C:
        ; C14C RTS
        rts

; State 7: thrown back from a wall
; Pose from the first table by step +$18, held for the updates in the second table
item4_rebound:
        ; C14D LDY #item4_rebound_poses
        ldx #<(item4_rebound_poses)
        stx z:rY
        ldx #>(item4_rebound_poses)
        stx z:rY+1
        ; C151 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C154 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C156 STA <<2,X
        ldy #2
        sta (rX),y
        ; C158 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C15B LDY #item4_rebound_times
        ldx #<(item4_rebound_times)
        stx z:rY
        ldx #>(item4_rebound_times)
        stx z:rY+1
        ; C15F LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C162 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C165 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C167 BCS loc_C16F ; its time is not over
        bcc loc_C16F
        ; C169 CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C16C INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C16F:
        ; C16F RTS
        rts

; State 8: 3 poses of 4 updates, then rest. Nothing leads here: a box bounces instead of landing (item_check_floor)
item4_land:
        ; C178 LDY #item4_land_poses ; three tilted pictures
        ldx #<(item4_land_poses)
        stx z:rY
        ldx #>(item4_land_poses)
        stx z:rY+1
        ; C17C LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C17F LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C181 STA <<2,X
        ldy #2
        sta (rX),y
        ; C183 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C186 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C189 CMPA #$04
        cmp #$04
        ; C18B BCS loc_C19F ; 4 updates for each
        bcc loc_C19F
        ; C18D CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; C190 INC <$18,X ; next picture
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C193 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C196 CMPA #$03
        cmp #$03
        ; C198 BCS loc_C19F
        bcc loc_C19F
        ; C19A LDA #$05 ; rest
        lda #$05
        ; C19C STA <$1B,X
        ldy #27
        sta (rX),y
loc_C19F:
        ; C19F RTS
        rts

; States 9 and $0A: pose 0
item4_belt:
        ; C1A3 LDA #$00 ; closed box on the conveyor
        lda #$00
        ; C1A5 STA <<2,X
        ldy #2
        sta (rX),y
        ; C1A7 RTS
        rts

; State $0B: pose 0
item4_fall:
        ; C1A8 LDA #$00 ; closed box falling
        lda #$00
        ; C1AA STA <<2,X
        ldy #2
        sta (rX),y
        ; C1AC RTS
        rts

; State $0D: bounce 1
; Pose from the first table by step +$18, held for the updates in the second table
item4_bounce1:
        ; C1AD LDY #item4_bounce1_poses
        ldx #<(item4_bounce1_poses)
        stx z:rY
        ldx #>(item4_bounce1_poses)
        stx z:rY+1
        ; C1B1 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C1B4 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C1B6 STA <<2,X
        ldy #2
        sta (rX),y
        ; C1B8 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C1BB LDY #item4_bounce1_times
        ldx #<(item4_bounce1_times)
        stx z:rY
        ldx #>(item4_bounce1_times)
        stx z:rY+1
        ; C1BF LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C1C2 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C1C5 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C1C7 BCS loc_C1CF ; its time is not over
        bcc loc_C1CF
        ; C1C9 CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C1CC INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C1CF:
        ; C1CF RTS
        rts

; State $0E: bounce 2
; Pose from the first table by step +$18, held for the updates in the second table
item4_bounce2:
        ; C1D4 LDY #item4_bounce2_poses
        ldx #<(item4_bounce2_poses)
        stx z:rY
        ldx #>(item4_bounce2_poses)
        stx z:rY+1
        ; C1D8 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C1DB LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C1DD STA <<2,X
        ldy #2
        sta (rX),y
        ; C1DF INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C1E2 LDY #item4_bounce2_times
        ldx #<(item4_bounce2_times)
        stx z:rY
        ldx #>(item4_bounce2_times)
        stx z:rY+1
        ; C1E6 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C1E9 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C1EC CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C1EE BCS loc_C1F6 ; its time is not over
        bcc loc_C1F6
        ; C1F0 CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C1F3 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C1F6:
        ; C1F6 RTS
        rts

; State $0F: bounce 3
; Pose from the first table by step +$18, held for the updates in the second table
item4_bounce3:
        ; C1FB LDY #item4_bounce3_poses
        ldx #<(item4_bounce3_poses)
        stx z:rY
        ldx #>(item4_bounce3_poses)
        stx z:rY+1
        ; C1FF LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C202 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C204 STA <<2,X
        ldy #2
        sta (rX),y
        ; C206 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C209 LDY #item4_bounce3_times
        ldx #<(item4_bounce3_times)
        stx z:rY
        ldx #>(item4_bounce3_times)
        stx z:rY+1
        ; C20D LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C210 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C213 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C215 BCS loc_C21D ; its time is not over
        bcc loc_C21D
        ; C217 CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C21A INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C21D:
        ; C21D RTS
        rts

; State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item4_removed:
        ; C222 LDA #$00 ; not reached, see the head
        lda #$00
        ; C224 STA <<2,X
        ldy #2
        sta (rX),y
        ; C226 INC <$19,X ; updates in this state
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C229 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C22C CMPA #$04 ; 4 updates
        cmp #$04
        ; C22E BCS loc_C232
        bcc loc_C232
        ; C230 CLR ,X ; free the record
        cla
        sta (rX)
loc_C232:
        ; C232 RTS
        rts

; Rock (kind 3): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item3_state_init:
        ; C243 LDA <$1B,X ; state; b7 = already set up
        ldy #27
        lda (rX),y
        ; C246 BMI loc_C25C ; the state is not new
        bmi loc_C25C
        ; C248 ORA #$80 ; mark it as set up
        ora #$80
        ; C24A STA <$1B,X
        ldy #27
        sta (rX),y
        ; C24D ANDA #$7F
        and #$7F
        ; C24F LSLA  ; two bytes per table entry
        asl a
        ; C250 LDY #item3_init_tbl
        ldx #<(item3_init_tbl)
        stx z:rY
        ldx #>(item3_init_tbl)
        stx z:rY+1
        ; C254 JSR [A,Y] ; motion mode, speed and sound of the new state
        tax
        jsr JT_C254
        ; C256 CLR <$19,X ; updates spent on this pose
        ldy #25
        cla
        sta (rX),y
        ; C259 CLR <$18,X ; index of the pose
        ldy #24
        cla
        sta (rX),y
loc_C25C:
        ; C25C RTS
        rts

; States 3 and 4: nothing
item3_init_nop:
        ; C285 RTS  ; states 3 and 4 are never set for a rock
        rts

; States 0, 5, 8, $0C: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item3_init_ground:
        ; C286 LDA ,X
        lda (rX)
        ; C288 ANDA #$F0 ; keep the flags, replace the motion mode
        and #$F0
        ; C28A ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C28C STA ,X
        sta (rX)
        ; C28E CLR <<$0E,X ; speed 0: stands still
        ldy #14
        cla
        sta (rX),y
        ; C290 RTS
        rts

; State 1: knocked or dropped out of the hand, launch entry 6
item3_init_eject:
        ; C291 LDA #$06 ; 2.00 forward, 6.00 up, heavier than the box
        lda #$06
        ; C293 LBSR item_launch
        jsr item_launch
        ; C296 RTS
        rts

; State 2: thrown, launch entry 7
item3_init_throw:
        ; C297 LDA #$07 ; 4.00 forward, 2.00 up
        lda #$07
        ; C299 LBSR item_launch
        jsr item_launch
        ; C29C RTS
        rts

; State 6: move along the floor, motion mode 1 at speed $18
item3_init_roll:
        ; C29D LDA ,X
        lda (rX)
        ; C29F ANDA #$F0
        and #$F0
        ; C2A1 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C2A3 STA ,X
        sta (rX)
        ; C2A5 LDA #$18 ; speed $18 = 3 pixels per update
        lda #$18
        ; C2A7 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; C2A9 RTS
        rts

; State 7: after a wall contact reduce the X speed and turn the item around
item3_init_rebound:
        ; C2AA LEAS <<-1,S
        phx
        ; C2AC CLR ,S
        tsx
        stz a:$2101+0,x
        ; C2AE LDA <<$0F,X ; X speed, 1/256 pixel
        ldy #15
        lda (rX),y
        ; C2B0 BPL loc_C2BB
        bpl loc_C2BB
        ; C2B2 LDD #$0000 ; it flew to the left
        stz z:rB
        lda #$00
        ; C2B5 SUBD <<$0F,X ; absolute value of the speed
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C2B7 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C2B9 INC ,S ; remember that the speed was negative
        tsx
        inc a:$2101+0,x
loc_C2BB:
        ; C2BB LDD <<$0F,X
        ldy #16
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; C2BD SUBD #$0200 ; 2.00 pixels per update slower
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$02
        tax
        ; C2C0 BPL loc_C2C5 ; still positive: use it
        bpl loc_C2C5
        ; C2C2 LDD #$0100 ; but keep at least 1.00
        stz z:rB
        lda #$01
loc_C2C5:
        ; C2C5 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C2C7 LDA ,S ; was negative: leave it positive, was positive: negate, so the direction is reversed
        tsx
        lda a:$2101+0,x
        ; C2C9 BNE loc_C2D2
        bne loc_C2D2
        ; C2CB LDD #$0000
        stz z:rB
        lda #$00
        ; C2CE SUBD <<$0F,X
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C2D0 STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_C2D2:
        ; C2D2 LEAS <<1,S
        plx
        ; C2D4 LDA <<3,X ; turn the item around
        ldy #3
        lda (rX),y
        ; C2D6 EORA #$80
        eor #$80
        ; C2D8 STA <<3,X
        ldy #3
        sta (rX),y
        ; C2DA RTS
        rts

; State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item3_init_belt:
        ; C2DB LDA ,X ; rocks lie only in mission 3, where there is no conveyor: not reached
        lda (rX)
        ; C2DD ANDA #$F0
        and #$F0
        ; C2DF ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C2E1 STA ,X
        sta (rX)
        ; C2E3 LDA #$04 ; speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        lda #$04
        ; C2E5 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; C2E7 LDA #$40 ; angle $40 = +X, the direction of the belt
        lda #$40
        ; C2E9 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; C2EB RTS
        rts

; State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
; so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item3_init_belt_end:
        ; C2EC LDA #$11 ; rocks lie behind the bridge of mission 3: not reached unless carried back
        lda #$11
        ; C2EE LBSR item_launch
        jsr item_launch
        ; C2F1 RTS
        rts

; State $0B: straight fall, launch entry $10
item3_init_fall:
        ; C2F2 LDA #$10 ; kicked over the edge of the upper way
        lda #$10
        ; C2F4 LBSR item_launch
        jsr item_launch
        ; C2F7 RTS
        rts

; State $0D: bounce, Z speed = -Z speed - 8.00, with sound $85
item3_init_bounce1:
        ; C2F8 LDA #$85 ; sound of the first contact
        lda #$85
        ; C2FA LBSR far_sound_play
        jsr sound_play
        ; C2FD LDD #$0000
        stz z:rB
        lda #$00
        ; C300 SUBD <$11,X ; reverse the Z speed: up again
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C303 STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; C306 SUBD #$0800 ; loses 8.00 pixels per update, a rock hardly jumps
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$08
        ; C309 STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C30C RTS
        rts

; State $0E: bounce, Z speed = -Z speed - 2.00
item3_init_bounce2:
        ; C30D LDD #$0000
        stz z:rB
        lda #$00
        ; C310 SUBD <$11,X ; reverse the Z speed: up again
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C313 STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; C316 SUBD #$0200 ; loses 2.00 pixels per update
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$02
        ; C319 STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C31C RTS
        rts

; State $0F: bounce, Z speed = -Z speed - 2.00
item3_init_bounce3:
        ; C31D LDD #$0000
        stz z:rB
        lda #$00
        ; C320 SUBD <$11,X ; reverse the Z speed: up again
        tax
        sec
        lda z:rB
        ldy #18
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; C323 STD <$11,X
        ldy #17
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; C326 SUBD #$0200 ; loses 2.00 pixels per update
        tax
        sec
        lda z:rB
        sbc #$00
        sta z:rB
        txa
        sbc #$02
        ; C329 STD <$11,X
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C32C RTS
        rts

; State $13: like state 6 but speed $30
item3_init_fast_roll:
        ; C32D LDA ,X
        lda (rX)
        ; C32F ANDA #$F0
        and #$F0
        ; C331 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C333 STA ,X
        sta (rX)
        ; C335 LDA #$30 ; speed $30 = 6 pixels per update
        lda #$30
        ; C337 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; C339 RTS
        rts

; Rock (kind 3): run the per-update handler of the state, then apply the facing to the pose
item3_animate:
        ; C33A LDA <$1B,X
        ldy #27
        lda (rX),y
        ; C33D ANDA #$7F ; without the set-up flag
        and #$7F
        ; C33F LSLA
        asl a
        ; C340 LDY #item3_state_tbl
        ldx #<(item3_state_tbl)
        stx z:rY
        ldx #>(item3_state_tbl)
        stx z:rY+1
        ; C344 JSR [A,Y] ; stores the pose in +2
        tax
        jsr JT_C344
        ; C346 LDA <<3,X ; facing: b7 = to the left
        ldy #3
        lda (rX),y
        ; C348 BPL loc_C350
        bpl loc_C350
        ; C34A LDA <<2,X
        ldy #2
        lda (rX),y
        ; C34C EORA #$80 ; mirror the picture
        eor #$80
        ; C34E STA <<2,X
        ldy #2
        sta (rX),y
loc_C350:
        ; C350 RTS
        rts

; States 3 and 4: nothing
item3_state_nop:
        ; C379 RTS  ; states 3 and 4 are never set for a rock
        rts

; State 0: follow the hand of the holder
item3_held:
        ; C37A LBSR item_follow_holder
        jsr item_follow_holder
        ; C37D RTS
        rts

; State 1: knocked or dropped out of the hand
; Pose from the first table by step +$18, held for the updates in the second table
item3_eject:
        ; C37E LDY #item3_eject_poses
        ldx #<(item3_eject_poses)
        stx z:rY
        ldx #>(item3_eject_poses)
        stx z:rY+1
        ; C382 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C385 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C387 STA <<2,X
        ldy #2
        sta (rX),y
        ; C389 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C38C LDY #item3_eject_times
        ldx #<(item3_eject_times)
        stx z:rY
        ldx #>(item3_eject_times)
        stx z:rY+1
        ; C390 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C393 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C396 CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C398 BCS loc_C3A0 ; its time is not over
        bcc loc_C3A0
        ; C39A CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C39D INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C3A0:
        ; C3A0 RTS
        rts

; State 2: thrown
; Pose from the first table by step +$18, held for the updates in the second table
item3_throw:
        ; C3A5 LDY #item3_throw_poses
        ldx #<(item3_throw_poses)
        stx z:rY
        ldx #>(item3_throw_poses)
        stx z:rY+1
        ; C3A9 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C3AC LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C3AE STA <<2,X
        ldy #2
        sta (rX),y
        ; C3B0 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C3B3 LDY #item3_throw_times
        ldx #<(item3_throw_times)
        stx z:rY
        ldx #>(item3_throw_times)
        stx z:rY+1
        ; C3B7 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C3BA LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C3BD CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C3BF BCS loc_C3C7 ; its time is not over
        bcc loc_C3C7
        ; C3C1 CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C3C4 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C3C7:
        ; C3C7 RTS
        rts

; State 5: lies on the floor, pose 4
item3_rest:
        ; C3CC LDA #$04 ; rock at rest
        lda #$04
        ; C3CE STA <<2,X
        ldy #2
        sta (rX),y
        ; C3D0 RTS
        rts

; States 6 and $13: 3 poses of 4 updates while slowing down, then rest
item3_roll:
        ; C3D1 LDA <<$0E,X ; polar speed, 8 = 1 pixel per update
        ldy #14
        lda (rX),y
        ; C3D3 BEQ loc_C3E1 ; stands already
        beq loc_C3E1
        ; C3D5 LDA <frame_count
        lda z:frame_count
        ; C3D7 ANDA #$04 ; slow down by 2 only while frame counter bit 2 is set
        and #$04
        ; C3D9 BEQ loc_C3E1
        beq loc_C3E1
        ; C3DB LDA <<$0E,X
        ldy #14
        lda (rX),y
        ; C3DD SUBA #$02
        sec
        sbc #$02
        ; C3DF STA <<$0E,X
        ldy #14
        sta (rX),y
loc_C3E1:
        ; C3E1 LDY #item3_roll_poses
        ldx #<(item3_roll_poses)
        stx z:rY
        ldx #>(item3_roll_poses)
        stx z:rY+1
        ; C3E5 LDB <$18,X ; index of the pose, 0-2
        ldy #24
        lda (rX),y
        sta z:rB
        ; C3E8 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C3EA STA <<2,X
        ldy #2
        sta (rX),y
        ; C3EC INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C3EF LDA <$19,X
        ldy #25
        lda (rX),y
        ; C3F2 CMPA #$04
        cmp #$04
        ; C3F4 BCS loc_C408 ; its time is not over
        bcc loc_C408
        ; C3F6 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; C3F9 INC <$18,X ; next pose
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C3FC LDA <$18,X
        ldy #24
        lda (rX),y
        ; C3FF CMPA #$03
        cmp #$03
        ; C401 BCS loc_C408 ; not all three shown
        bcc loc_C408
        ; C403 LDA #$05 ; rest
        lda #$05
        ; C405 STA <$1B,X
        ldy #27
        sta (rX),y
loc_C408:
        ; C408 RTS
        rts

; State 7: thrown back from a wall
; Pose from the first table by step +$18, held for the updates in the second table
item3_rebound:
        ; C40C LDY #item3_rebound_poses ; not seen in the runs: no rock met a wall
        ldx #<(item3_rebound_poses)
        stx z:rY
        ldx #>(item3_rebound_poses)
        stx z:rY+1
        ; C410 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C413 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C415 STA <<2,X
        ldy #2
        sta (rX),y
        ; C417 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C41A LDY #item3_rebound_times
        ldx #<(item3_rebound_times)
        stx z:rY
        ldx #>(item3_rebound_times)
        stx z:rY+1
        ; C41E LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C421 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C424 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C426 BCS loc_C42E ; its time is not over
        bcc loc_C42E
        ; C428 CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C42B INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C42E:
        ; C42E RTS
        rts

; State 8: goes on to state 6 at once. Nothing leads here: a rock bounces instead of landing (item_check_floor)
item3_land:
        ; C433 LDA #$06 ; roll
        lda #$06
        ; C435 STA <$1B,X
        ldy #27
        sta (rX),y
        ; C438 RTS
        rts

; States 9 and $0A: pose 4
item3_belt:
        ; C439 LDA #$04 ; rock at rest
        lda #$04
        ; C43B STA <<2,X
        ldy #2
        sta (rX),y
        ; C43D RTS
        rts

; State $0B: pose 4; the record is freed after 4 updates, so a rock that rolls over an edge vanishes in the air. Box and drum land instead
item3_fall:
        ; C43E LDA #$04 ; rock at rest
        lda #$04
        ; C440 STA <<2,X
        ldy #2
        sta (rX),y
        ; C442 INC <$19,X ; updates in this state
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C445 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C448 CMPA #$04 ; 4 updates
        cmp #$04
        ; C44A BCS loc_C44E ; not yet
        bcc loc_C44E
        ; C44C CLR ,X ; free the record: the rock never reaches the floor below
        cla
        sta (rX)
loc_C44E:
        ; C44E RTS
        rts

; State $0D: bounce 1
; Pose from the first table by step +$18, held for the updates in the second table
item3_bounce1:
        ; C44F LDY #item3_bounce1_poses
        ldx #<(item3_bounce1_poses)
        stx z:rY
        ldx #>(item3_bounce1_poses)
        stx z:rY+1
        ; C453 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C456 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C458 STA <<2,X
        ldy #2
        sta (rX),y
        ; C45A INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C45D LDY #item3_bounce1_times
        ldx #<(item3_bounce1_times)
        stx z:rY
        ldx #>(item3_bounce1_times)
        stx z:rY+1
        ; C461 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C464 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C467 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C469 BCS loc_C471 ; its time is not over
        bcc loc_C471
        ; C46B CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C46E INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C471:
        ; C471 RTS
        rts

; State $0E: bounce 2
; Pose from the first table by step +$18, held for the updates in the second table
item3_bounce2:
        ; C478 LDY #item3_bounce2_poses
        ldx #<(item3_bounce2_poses)
        stx z:rY
        ldx #>(item3_bounce2_poses)
        stx z:rY+1
        ; C47C LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C47F LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C481 STA <<2,X
        ldy #2
        sta (rX),y
        ; C483 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C486 LDY #item3_bounce2_times
        ldx #<(item3_bounce2_times)
        stx z:rY
        ldx #>(item3_bounce2_times)
        stx z:rY+1
        ; C48A LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C48D LDA <$19,X
        ldy #25
        lda (rX),y
        ; C490 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C492 BCS loc_C49A ; its time is not over
        bcc loc_C49A
        ; C494 CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C497 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C49A:
        ; C49A RTS
        rts

; State $0F: bounce 3
; Pose from the first table by step +$18, held for the updates in the second table
item3_bounce3:
        ; C49F LDY #item3_bounce3_poses
        ldx #<(item3_bounce3_poses)
        stx z:rY
        ldx #>(item3_bounce3_poses)
        stx z:rY+1
        ; C4A3 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C4A6 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C4A8 STA <<2,X
        ldy #2
        sta (rX),y
        ; C4AA INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C4AD LDY #item3_bounce3_times
        ldx #<(item3_bounce3_times)
        stx z:rY
        ldx #>(item3_bounce3_times)
        stx z:rY+1
        ; C4B1 LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C4B4 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C4B7 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C4B9 BCS loc_C4C1 ; its time is not over
        bcc loc_C4C1
        ; C4BB CLR <$19,X ; not reached: the time of the pose is $FF
        ldy #25
        cla
        sta (rX),y
        ; C4BE INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C4C1:
        ; C4C1 RTS
        rts

; Knife (kind 6): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item6_state_init:
        ; C4D6 LDA <$1B,X ; state; b7 = already set up
        ldy #27
        lda (rX),y
        ; C4D9 BMI loc_C4EF ; the state is not new
        bmi loc_C4EF
        ; C4DB ORA #$80 ; mark it as set up
        ora #$80
        ; C4DD STA <$1B,X
        ldy #27
        sta (rX),y
        ; C4E0 ANDA #$7F
        and #$7F
        ; C4E2 LSLA  ; two bytes per table entry
        asl a
        ; C4E3 LDY #item6_init_tbl
        ldx #<(item6_init_tbl)
        stx z:rY
        ldx #>(item6_init_tbl)
        stx z:rY+1
        ; C4E7 JSR [A,Y] ; motion mode, speed and sound of the new state
        tax
        jsr JT_C4E7
        ; C4E9 CLR <$19,X ; updates spent on this pose
        ldy #25
        cla
        sta (rX),y
        ; C4EC CLR <$18,X ; index of the pose
        ldy #24
        cla
        sta (rX),y
loc_C4EF:
        ; C4EF RTS
        rts

; States 4, 6, $0D-$10: nothing
item6_init_nop:
        ; C516 RTS  ; never set for a knife
        rts

; States 0, 3, 5, 8, $0C, $11: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item6_init_ground:
        ; C517 LDA ,X
        lda (rX)
        ; C519 ANDA #$F0 ; keep the flags, replace the motion mode
        and #$F0
        ; C51B ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C51D STA ,X
        sta (rX)
        ; C51F CLR <<$0E,X ; speed 0: stands still
        ldy #14
        cla
        sta (rX),y
        ; C521 RTS
        rts

; State 1: knocked out of the hand or deflected (b0:7D03), launch entry 9
item6_init_eject:
        ; C522 LDA #$09 ; 2.00 forward, 6.00 up
        lda #$09
        ; C524 LBSR item_launch
        jsr item_launch
        ; C527 RTS
        rts

; State 2: straight flight without gravity, speed $40, starting 16 lower
item6_init_throw:
        ; C528 LDA ,X ; keep the flags, replace the motion mode
        lda (rX)
        ; C52A ANDA #$F0
        and #$F0
        ; C52C ORA #$01 ; mode 1: a straight line at constant height
        ora #$01
        ; C52E STA ,X
        sta (rX)
        ; C530 LDA #$40
        lda #$40
        ; C532 STA <<$0E,X ; speed $40 = 8 pixels per update
        ldy #14
        sta (rX),y
        ; C534 LDD <<8,X ; Z of the hand
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; C536 SUBD #$0010 ; 16 pixels lower: breast height
        tax
        sec
        lda z:rB
        sbc #$10
        sta z:rB
        txa
        sbc #$00
        ; C539 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; C53B RTS
        rts

; State 7: turned around after a wall contact, launch entry $0A
item6_init_rebound:
        ; C53C LDA <<3,X
        ldy #3
        lda (rX),y
        ; C53E EORA #$80 ; turn around
        eor #$80
        ; C540 STA <<3,X
        ldy #3
        sta (rX),y
        ; C542 LDA #$0A ; entry of item_launch_tbl: 2.00 back, 6.00 up
        lda #$0A
        ; C544 LBSR item_launch
        jsr item_launch
        ; C547 RTS
        rts

; State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item6_init_belt:
        ; C548 LDA ,X
        lda (rX)
        ; C54A ANDA #$F0
        and #$F0
        ; C54C ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C54E STA ,X
        sta (rX)
        ; C550 LDA #$04 ; speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        lda #$04
        ; C552 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; C554 LDA #$40 ; angle $40 = +X, the direction of the belt
        lda #$40
        ; C556 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; C558 RTS
        rts

; State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
; so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item6_init_belt_end:
        ; C559 LDA #$11 ; dropped at the end of the bridge in mission 3
        lda #$11
        ; C55B LBSR item_launch
        jsr item_launch
        ; C55E RTS
        rts

; State $0B: straight fall, launch entry $10
item6_init_fall:
        ; C55F LDA #$10 ; not reached: a loose knife rests in state 5, which is never tested for a floor
        lda #$10
        ; C561 LBSR item_launch
        jsr item_launch
        ; C564 RTS
        rts

; State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item6_init_removed:
        ; C565 LDA #$11 ; 4.00 forward, no Z speed, gravity 1.00
        lda #$11
        ; C567 LBSR item_launch
        jsr item_launch
        ; C56A RTS
        rts

; Knife (kind 6): run the per-update handler of the state, then apply the facing to the pose
item6_animate:
        ; C56B LDA <$1B,X
        ldy #27
        lda (rX),y
        ; C56E ANDA #$7F ; without the set-up flag
        and #$7F
        ; C570 LSLA
        asl a
        ; C571 LDY #item6_state_tbl
        ldx #<(item6_state_tbl)
        stx z:rY
        ldx #>(item6_state_tbl)
        stx z:rY+1
        ; C575 JSR [A,Y] ; stores the pose in +2
        tax
        jsr JT_C575
        ; C577 LDA <<3,X ; facing: b7 = to the left
        ldy #3
        lda (rX),y
        ; C579 BPL loc_C581
        bpl loc_C581
        ; C57B LDA <<2,X
        ldy #2
        lda (rX),y
        ; C57D EORA #$80 ; mirror the picture
        eor #$80
        ; C57F STA <<2,X
        ldy #2
        sta (rX),y
loc_C581:
        ; C581 RTS
        rts

; States 4, 6, $0D-$10: nothing
item6_state_nop:
        ; C5A8 RTS  ; never set for a knife
        rts

; State 0: follow the hand of the holder
item6_held:
        ; C5A9 LBSR item_follow_holder
        jsr item_follow_holder
        ; C5AC RTS
        rts

; State 1: tumbles out of the hand
; Pose from the first table by step +$18, held for the updates in the second table
item6_eject:
        ; C5AD LDY #item6_eject_poses
        ldx #<(item6_eject_poses)
        stx z:rY
        ldx #>(item6_eject_poses)
        stx z:rY+1
        ; C5B1 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C5B4 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C5B6 STA <<2,X
        ldy #2
        sta (rX),y
        ; C5B8 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C5BB LDY #item6_eject_times
        ldx #<(item6_eject_times)
        stx z:rY
        ldx #>(item6_eject_times)
        stx z:rY+1
        ; C5BF LDA <$18,X
        ldy #24
        lda (rX),y
        ; C5C2 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C5C5 CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C5C7 BCS loc_C5CF ; its time is not over
        bcc loc_C5CF
        ; C5C9 CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C5CC INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C5CF:
        ; C5CF RTS
        rts

; State 2: spins, 8 poses, one update each
item6_throw:
        ; C5DC LDY #item6_throw_poses
        ldx #<(item6_throw_poses)
        stx z:rY
        ldx #>(item6_throw_poses)
        stx z:rY+1
        ; C5E0 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C5E3 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C5E5 STA <<2,X
        ldy #2
        sta (rX),y
        ; C5E7 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C5EA LDA <$19,X
        ldy #25
        lda (rX),y
        ; C5ED CMPA #$01 ; 1 update: a full turn takes 16 frames
        cmp #$01
        ; C5EF BCS loc_C601
        bcc loc_C601
        ; C5F1 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; C5F4 INC <$18,X ; next pose
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C5F7 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C5FA CMPA #$08
        cmp #$08
        ; C5FC BCS loc_C601 ; turn not complete
        bcc loc_C601
        ; C5FE CLR <$18,X ; restart the spin
        ldy #24
        cla
        sta (rX),y
loc_C601:
        ; C601 RTS
        rts

; State 3: blinks 16 steps of 2 updates, then the record is freed.
; No code sets state 3 for a knife (only item5_fuse sets it, for dynamite), so a loose knife stays until it is off the screen
item6_expire:
        ; C60A LDA #$11 ; knife on the floor
        lda #$11
        ; C60C LDB <$18,X
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; C60F ANDB #$01 ; odd steps: invisible
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; C611 BEQ loc_C615
        beq loc_C615
        ; C613 LDA #$7F ; pose $7F = invisible
        lda #$7F
loc_C615:
        ; C615 STA <<2,X
        ldy #2
        sta (rX),y
        ; C617 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C61A LDA <$19,X
        ldy #25
        lda (rX),y
        ; C61D CMPA #$02 ; 2 updates
        cmp #$02
        ; C61F BCS loc_C633
        bcc loc_C633
        ; C621 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; C624 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C627 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C62A CMPA #$10 ; 16 steps
        cmp #$10
        ; C62C BNE loc_C633
        bne loc_C633
        ; C62E CLR ,X ; free the record
        cla
        sta (rX)
        ; C630 DEC item6_free_n ; one loose knife less
        dec a:item6_free_n
loc_C633:
        ; C633 RTS
        rts

; State 5: lies on the floor
item6_rest:
        ; C634 LDA #$91 ; flat on the floor
        lda #$91
        ; C636 STA <<2,X
        ldy #2
        sta (rX),y
        ; C638 RTS
        rts

; State 7: tumbles back from a wall
; Pose from the first table by step +$18, held for the updates in the second table
item6_rebound:
        ; C639 LDY #item6_rebound_poses
        ldx #<(item6_rebound_poses)
        stx z:rY
        ldx #>(item6_rebound_poses)
        stx z:rY+1
        ; C63D LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C640 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C642 STA <<2,X
        ldy #2
        sta (rX),y
        ; C644 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C647 LDY #item6_rebound_times
        ldx #<(item6_rebound_times)
        stx z:rY
        ldx #>(item6_rebound_times)
        stx z:rY+1
        ; C64B LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C64E LDA <$19,X
        ldy #25
        lda (rX),y
        ; C651 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C653 BCS loc_C65B ; its time is not over
        bcc loc_C65B
        ; C655 CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C658 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C65B:
        ; C65B RTS
        rts

; State 8: rests at once
item6_land:
        ; C668 LDA #$05 ; rest
        lda #$05
        ; C66A STA <$1B,X
        ldy #27
        sta (rX),y
        ; C66D RTS
        rts

; States 9, $0A, $0B: resting pose
item6_belt:
        ; C66E LDA #$91 ; on the conveyor
        lda #$91
        ; C670 STA <<2,X
        ldy #2
        sta (rX),y
        ; C672 RTS
        rts

; State $11, set at b5:685E when the knife has hit somebody: shows the burst (sprite type $20 pose 2) for 4 updates, then frees the record
item6_hit_effect:
        ; C673 LDA #$20 ; sprite type +1
        lda #$20
        ; C675 STA <<1,X
        ldy #1
        sta (rX),y
        ; C677 LDA #$02 ; the burst shown by a hit
        lda #$02
        ; C679 STA <<2,X
        ldy #2
        sta (rX),y
        ; C67B INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C67E LDA <$19,X ; 4 updates
        ldy #25
        lda (rX),y
        ; C681 CMPA #$04
        cmp #$04
        ; C683 BCS loc_C68A
        bcc loc_C68A
        ; C685 CLR ,X ; free the record
        cla
        sta (rX)
        ; C687 DEC item6_free_n ; one loose knife less
        dec a:item6_free_n
loc_C68A:
        ; C68A RTS
        rts

; State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item6_removed:
        ; C68B LDA #$91 ; flat on the floor
        lda #$91
        ; C68D STA <<2,X
        ldy #2
        sta (rX),y
        ; C68F INC <$19,X ; updates in this state
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C692 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C695 CMPA #$04 ; 4 updates
        cmp #$04
        ; C697 BCS loc_C69B
        bcc loc_C69B
        ; C699 CLR ,X ; item6_free_n is not reduced on this path
        cla
        sta (rX)
loc_C69B:
        ; C69B RTS
        rts

; Baseball bat (kind 7, sprite type $10): one update of the record, X = item. It is swung, never thrown.
item7_update:
        ; C69C PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; C69E LBSR item7_state_init ; new state: set-up
        jsr item7_state_init
        ; C6A1 LBSR item_move ; move and test the map (not when held or at rest)
        jsr item_move
        ; C6A4 LBSR item7_animate ; pose for the state, may change the state
        jsr item7_animate
        ; C6A7 LBSR item_next_state ; state change by floor, wall, belt, edge and water
        jsr item_next_state
        ; C6AA PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Bat (kind 7): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item7_state_init:
        ; C6AC LDA <$1B,X ; state; b7 = already set up
        ldy #27
        lda (rX),y
        ; C6AF BMI loc_C6C5 ; the state is not new
        bmi loc_C6C5
        ; C6B1 ORA #$80 ; mark it as set up
        ora #$80
        ; C6B3 STA <$1B,X
        ldy #27
        sta (rX),y
        ; C6B6 ANDA #$7F
        and #$7F
        ; C6B8 LSLA  ; two bytes per table entry
        asl a
        ; C6B9 LDY #item7_init_tbl
        ldx #<(item7_init_tbl)
        stx z:rY
        ldx #>(item7_init_tbl)
        stx z:rY+1
        ; C6BD JSR [A,Y] ; motion mode, speed and sound of the new state
        tax
        jsr JT_C6BD
        ; C6BF CLR <$19,X ; updates spent on this pose
        ldy #25
        cla
        sta (rX),y
        ; C6C2 CLR <$18,X ; index of the pose
        ldy #24
        cla
        sta (rX),y
loc_C6C5:
        ; C6C5 RTS
        rts

; States 2-4, 6, $0D-$11: nothing
item7_init_nop:
        ; C6EC RTS  ; never set for a bat
        rts

; States 0, 5, 8, $0C: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item7_init_ground:
        ; C6ED LDA ,X
        lda (rX)
        ; C6EF ANDA #$F0 ; keep the flags, replace the motion mode
        and #$F0
        ; C6F1 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C6F3 STA ,X
        sta (rX)
        ; C6F5 CLR <<$0E,X ; speed 0: stands still
        ldy #14
        cla
        sta (rX),y
        ; C6F7 RTS
        rts

; State 1: knocked or dropped out of the hand, launch entry $0B
item7_init_eject:
        ; C6F8 LDA #$0B ; 2.00 forward, 4.00 up
        lda #$0B
        ; C6FA LBSR item_launch
        jsr item_launch
        ; C6FD RTS
        rts

; State 7: turned around after a wall contact, launch entry $0B
item7_init_rebound:
        ; C6FE LDA <<3,X
        ldy #3
        lda (rX),y
        ; C700 EORA #$80 ; turn around
        eor #$80
        ; C702 STA <<3,X
        ldy #3
        sta (rX),y
        ; C704 LDA #$0B ; entry of item_launch_tbl: 2.00 back, 4.00 up
        lda #$0B
        ; C706 LBSR item_launch
        jsr item_launch
        ; C709 RTS
        rts

; State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item7_init_belt:
        ; C70A LDA ,X
        lda (rX)
        ; C70C ANDA #$F0
        and #$F0
        ; C70E ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C710 STA ,X
        sta (rX)
        ; C712 LDA #$04 ; speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        lda #$04
        ; C714 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; C716 LDA #$40 ; angle $40 = +X, the direction of the belt
        lda #$40
        ; C718 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; C71A RTS
        rts

; State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
; so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item7_init_belt_end:
        ; C71B LDA #$11 ; dropped at the end of the bridge in mission 3
        lda #$11
        ; C71D LBSR item_launch
        jsr item_launch
        ; C720 RTS
        rts

; State $0B: straight fall, launch entry $10
item7_init_fall:
        ; C721 LDA #$10 ; not reached: a loose bat rests in state 5, which is never tested for a floor
        lda #$10
        ; C723 LBSR item_launch
        jsr item_launch
        ; C726 RTS
        rts

; State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item7_init_removed:
        ; C727 LDA #$11 ; 4.00 forward, no Z speed, gravity 1.00
        lda #$11
        ; C729 LBSR item_launch
        jsr item_launch
        ; C72C RTS
        rts

; Bat (kind 7): run the per-update handler of the state, then apply the facing to the pose
item7_animate:
        ; C72D LDA <$1B,X
        ldy #27
        lda (rX),y
        ; C730 ANDA #$7F ; without the set-up flag
        and #$7F
        ; C732 LSLA
        asl a
        ; C733 LDY #item7_state_tbl
        ldx #<(item7_state_tbl)
        stx z:rY
        ldx #>(item7_state_tbl)
        stx z:rY+1
        ; C737 JSR [A,Y] ; stores the pose in +2
        tax
        jsr JT_C737
        ; C739 LDA <<3,X ; facing: b7 = to the left
        ldy #3
        lda (rX),y
        ; C73B BPL loc_C743
        bpl loc_C743
        ; C73D LDA <<2,X
        ldy #2
        lda (rX),y
        ; C73F EORA #$80 ; mirror the picture
        eor #$80
        ; C741 STA <<2,X
        ldy #2
        sta (rX),y
loc_C743:
        ; C743 RTS
        rts

; States 2-4, 6, $0D-$11: nothing
item7_state_nop:
        ; C76A RTS  ; never set for a bat
        rts

; State 0: follow the hand of the holder
item7_held:
        ; C76B LBSR item_follow_holder
        jsr item_follow_holder
        ; C76E RTS
        rts

; State 1: flies out of the hand
; Pose from the first table by step +$18, held for the updates in the second table
item7_eject:
        ; C76F LDY #item7_eject_poses
        ldx #<(item7_eject_poses)
        stx z:rY
        ldx #>(item7_eject_poses)
        stx z:rY+1
        ; C773 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C776 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C778 STA <<2,X
        ldy #2
        sta (rX),y
        ; C77A INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C77D LDY #item7_eject_times
        ldx #<(item7_eject_times)
        stx z:rY
        ldx #>(item7_eject_times)
        stx z:rY+1
        ; C781 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C784 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C787 CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C789 BCS loc_C791 ; its time is not over
        bcc loc_C791
        ; C78B CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C78E INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C791:
        ; C791 RTS
        rts

; State 5: lies on the floor
item7_rest:
        ; C79A LDA #$8A ; flat on the floor
        lda #$8A
        ; C79C STA <<2,X
        ldy #2
        sta (rX),y
        ; C79E RTS
        rts

; State 7: same poses as state 1
item7_rebound:
        ; C79F LBSR item7_eject
        jsr item7_eject
        ; C7A2 RTS
        rts

; State 8: rests at once
item7_land:
        ; C7A3 LDA #$05 ; rest
        lda #$05
        ; C7A5 STA <$1B,X
        ldy #27
        sta (rX),y
        ; C7A8 RTS
        rts

; States 9, $0A, $0B: resting pose
item7_belt:
        ; C7A9 LDA #$8A ; flat on the floor
        lda #$8A
        ; C7AB STA <<2,X
        ldy #2
        sta (rX),y
        ; C7AD RTS
        rts

; State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item7_removed:
        ; C7AE LDA #$8A ; flat on the floor
        lda #$8A
        ; C7B0 STA <<2,X
        ldy #2
        sta (rX),y
        ; C7B2 INC <$19,X ; updates in this state
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C7B5 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C7B8 CMPA #$04 ; 4 updates
        cmp #$04
        ; C7BA BCS loc_C7BE
        bcc loc_C7BE
        ; C7BC CLR ,X ; free the record
        cla
        sta (rX)
loc_C7BE:
        ; C7BE RTS
        rts

; Stick of dynamite (kind 5, sprite type $11): one update of the record, X = item.
; It explodes 104 frames after it came to rest, or 112 frames after a player took it. Enemies can hold it for ever.
item5_update:
        ; C7BF PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; C7C1 LBSR item5_state_init ; new state: set-up
        jsr item5_state_init
        ; C7C4 LBSR item_move ; move and test the map (not when held or at rest)
        jsr item_move
        ; C7C7 LBSR item5_animate ; pose for the state, may change the state
        jsr item5_animate
        ; C7CA LBSR item_next_state ; state change by floor, wall, belt, edge and water
        jsr item_next_state
        ; C7CD LBSR item5_fuse ; at rest: burn after 32 updates
        jsr item5_fuse
        ; C7D0 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Dynamite (kind 5): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item5_state_init:
        ; C7D2 LDA <$1B,X ; state; b7 = already set up
        ldy #27
        lda (rX),y
        ; C7D5 BMI loc_C7EB ; the state is not new
        bmi loc_C7EB
        ; C7D7 ORA #$80 ; mark it as set up
        ora #$80
        ; C7D9 STA <$1B,X
        ldy #27
        sta (rX),y
        ; C7DC ANDA #$7F
        and #$7F
        ; C7DE LSLA  ; two bytes per table entry
        asl a
        ; C7DF LDY #item5_init_tbl
        ldx #<(item5_init_tbl)
        stx z:rY
        ldx #>(item5_init_tbl)
        stx z:rY+1
        ; C7E3 JSR [A,Y] ; motion mode, speed and sound of the new state
        tax
        jsr JT_C7E3
        ; C7E5 CLR <$19,X ; updates spent on this pose
        ldy #25
        cla
        sta (rX),y
        ; C7E8 CLR <$18,X ; index of the pose
        ldy #24
        cla
        sta (rX),y
loc_C7EB:
        ; C7EB RTS
        rts

; States 6 and $11: nothing
item5_init_nop:
        ; C812 RTS  ; never set for dynamite
        rts

; States 0, 3, 5, 8, $0C, $10: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item5_init_ground:
        ; C813 LDA ,X
        lda (rX)
        ; C815 ANDA #$F0 ; keep the flags, replace the motion mode
        and #$F0
        ; C817 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C819 STA ,X
        sta (rX)
        ; C81B CLR <<$0E,X ; speed 0: stands still
        ldy #14
        cla
        sta (rX),y
        ; C81D RTS
        rts

; State 1: knocked or dropped out of the hand, launch entry 0
item5_init_eject:
        ; C81E LDA #$00 ; 2.00 forward, 6.00 up
        lda #$00
        ; C820 LBSR item_launch
        jsr item_launch
        ; C823 RTS
        rts

; State 2: thrown, launch entry $0D
item5_init_throw:
        ; C824 LDA #$0D ; 6.00 forward, 6.00 up
        lda #$0D
        ; C826 LBSR item_launch
        jsr item_launch
        ; C829 RTS
        rts

; State 4: explosion sound $93, no motion
item5_init_explode:
        ; C82A LDA #$93
        lda #$93
        ; C82C LBSR far_sound_play
        jsr sound_play
        ; C82F LBSR item5_init_ground ; stay where it is
        jsr item5_init_ground
        ; C832 RTS
        rts

; State 7: turned around after a wall contact, launch entry $0E
item5_init_rebound:
        ; C833 LDA <<3,X
        ldy #3
        lda (rX),y
        ; C835 EORA #$80 ; turn around
        eor #$80
        ; C837 STA <<3,X
        ldy #3
        sta (rX),y
        ; C839 LDA #$0E ; entry of item_launch_tbl: 2.00 back, 4.00 up
        lda #$0E
        ; C83B LBSR item_launch
        jsr item_launch
        ; C83E RTS
        rts

; State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item5_init_belt:
        ; C83F LDA ,X
        lda (rX)
        ; C841 ANDA #$F0
        and #$F0
        ; C843 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; C845 STA ,X
        sta (rX)
        ; C847 LDA #$04 ; speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        lda #$04
        ; C849 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; C84B LDA #$40 ; angle $40 = +X, the direction of the belt
        lda #$40
        ; C84D STA <<$0D,X
        ldy #13
        sta (rX),y
        ; C84F RTS
        rts

; State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
; so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item5_init_belt_end:
        ; C850 LDA #$11 ; dropped at the end of the bridge in mission 3
        lda #$11
        ; C852 LBSR item_launch
        jsr item_launch
        ; C855 RTS
        rts

; State $0B: straight fall, launch entry $10
item5_init_fall:
        ; C856 LDA #$10 ; not reached: dynamite at rest is never tested for a floor
        lda #$10
        ; C858 LBSR item_launch
        jsr item_launch
        ; C85B RTS
        rts

; State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item5_init_removed:
        ; C85C LDA #$11 ; 4.00 forward, no Z speed, gravity 1.00
        lda #$11
        ; C85E LBSR item_launch
        jsr item_launch
        ; C861 RTS
        rts

; Dynamite (kind 5): run the per-update handler of the state, then apply the facing to the pose
item5_animate:
        ; C862 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; C865 ANDA #$7F ; without the set-up flag
        and #$7F
        ; C867 LSLA
        asl a
        ; C868 LDY #item5_state_tbl
        ldx #<(item5_state_tbl)
        stx z:rY
        ldx #>(item5_state_tbl)
        stx z:rY+1
        ; C86C JSR [A,Y] ; stores the pose in +2
        tax
        jsr JT_C86C
        ; C86E LDA <<3,X ; facing: b7 = to the left
        ldy #3
        lda (rX),y
        ; C870 BPL loc_C878
        bpl loc_C878
        ; C872 LDA <<2,X
        ldy #2
        lda (rX),y
        ; C874 EORA #$80 ; mirror the picture
        eor #$80
        ; C876 STA <<2,X
        ldy #2
        sta (rX),y
loc_C878:
        ; C878 RTS
        rts

; States 6 and $11: nothing
item5_state_nop:
        ; C89F RTS  ; never set for dynamite
        rts

; States 0 and $10: follow the hand; in the hand of a player it burns down.
; State 0 lasts 32 updates, then state $10 blinks for 24 updates and the item explodes. Out: +$1B = 4 at the end
item5_held:
        ; C8A0 LBSR item_follow_holder
        jsr item_follow_holder
        ; C8A3 LDY <$1F,X ; item +$1F = pointer to the holder
        ldy #31
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; C8A7 LDA <<1,Y
        ldy #1
        lda (rY),y
        ; C8A9 CMPA #$02 ; holder type 2 and up = enemy: no countdown
        cmp #$02
        ; C8AB BCC loc_C8EC
        bcs loc_C8EC
        ; C8AD LDA <$1B,X ; state 0 = burning unnoticed, $10 = blinking
        ldy #27
        lda (rX),y
        ; C8B0 ANDA #$7F
        and #$7F
        ; C8B2 CMPA #$10
        cmp #$10
        ; C8B4 BEQ loc_C8C5 ; blinks already
        beq loc_C8C5
        ; C8B6 INC <$19,X ; updates in the hand
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C8B9 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C8BC CMPA #$20 ; 32 updates in the hand
        cmp #$20
        ; C8BE BCS loc_C8EC
        bcc loc_C8EC
        ; C8C0 LDA #$10 ; start blinking; not seen in the long runs, players threw it earlier (forced)
        lda #$10
        ; C8C2 STA <$1B,X ; the set-up of the next update clears step and timer
        ldy #27
        sta (rX),y
loc_C8C5:
        ; C8C5 LDA <$18,X ; step of the blinking
        ldy #24
        lda (rX),y
        ; C8C8 ANDA #$01 ; even step: the pose of the hand table stays
        and #$01
        ; C8CA BEQ loc_C8D0
        beq loc_C8D0
        ; C8CC LDA #$7F ; every other step invisible
        lda #$7F
        ; C8CE STA <<2,X
        ldy #2
        sta (rX),y
loc_C8D0:
        ; C8D0 INC <$19,X ; updates spent on this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C8D3 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C8D6 CMPA #$01
        cmp #$01
        ; C8D8 BCS loc_C8EC
        bcc loc_C8EC
        ; C8DA CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; C8DD INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C8E0 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C8E3 CMPA #$18 ; 24 steps, one update each
        cmp #$18
        ; C8E5 BCS loc_C8EC
        bcc loc_C8EC
        ; C8E7 LDA #$04 ; explode
        lda #$04
        ; C8E9 STA <$1B,X
        ldy #27
        sta (rX),y
loc_C8EC:
        ; C8EC RTS
        rts

; State 1: tumbles out of the hand
; Pose from the first table by step +$18, held for the updates in the second table
item5_eject:
        ; C8ED LDY #item5_eject_poses
        ldx #<(item5_eject_poses)
        stx z:rY
        ldx #>(item5_eject_poses)
        stx z:rY+1
        ; C8F1 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C8F4 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C8F6 STA <<2,X
        ldy #2
        sta (rX),y
        ; C8F8 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C8FB LDY #item5_eject_times
        ldx #<(item5_eject_times)
        stx z:rY
        ldx #>(item5_eject_times)
        stx z:rY+1
        ; C8FF LDA <$18,X
        ldy #24
        lda (rX),y
        ; C902 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C905 CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C907 BCS loc_C90F ; its time is not over
        bcc loc_C90F
        ; C909 CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C90C INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C90F:
        ; C90F RTS
        rts

; State 2: thrown, tumbling
; Pose from the first table by step +$18, held for the updates in the second table
item5_throw:
        ; C922 LDY #item5_throw_poses
        ldx #<(item5_throw_poses)
        stx z:rY
        ldx #>(item5_throw_poses)
        stx z:rY+1
        ; C926 LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C929 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C92B STA <<2,X
        ldy #2
        sta (rX),y
        ; C92D INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C930 LDY #item5_throw_times
        ldx #<(item5_throw_times)
        stx z:rY
        ldx #>(item5_throw_times)
        stx z:rY+1
        ; C934 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C937 LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; C93A CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; C93C BCS loc_C944 ; its time is not over
        bcc loc_C944
        ; C93E CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C941 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C944:
        ; C944 RTS
        rts

; State 3: the fuse sparks, 10 steps of 2 updates, then the explosion
item5_burn:
        ; C957 LDA #$16 ; fuse burning, spark small
        lda #$16
        ; C959 LDB <$18,X
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; C95C ANDB #$01 ; odd steps: the other spark
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; C95E BEQ loc_C962 ; even step
        beq loc_C962
        ; C960 LDA #$17
        lda #$17
loc_C962:
        ; C962 STA <<2,X
        ldy #2
        sta (rX),y
        ; C964 INC <$19,X ; updates spent on this step
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C967 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C96A CMPA #$02 ; 2 updates
        cmp #$02
        ; C96C BCS loc_C980
        bcc loc_C980
        ; C96E CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; C971 INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C974 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C977 CMPA #$0A ; 10 steps: 40 frames from the first spark
        cmp #$0A
        ; C979 BNE loc_C980
        bne loc_C980
        ; C97B LDA #$04 ; explode
        lda #$04
        ; C97D STA <$1B,X
        ldy #27
        sta (rX),y
loc_C980:
        ; C980 RTS
        rts

; State 4: poses $1A-$1E, 2 updates each, then the record is freed.
; While it runs b0:7B89 knocks down everybody it touches with damage $20
item5_explode:
        ; C981 LDA #$1A ; first cloud, five in a row
        lda #$1A
        ; C983 ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; C986 STA <<2,X
        ldy #2
        sta (rX),y
        ; C988 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C98B LDA <$19,X
        ldy #25
        lda (rX),y
        ; C98E CMPA #$02 ; 2 updates
        cmp #$02
        ; C990 BCS loc_C9A4
        bcc loc_C9A4
        ; C992 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; C995 INC <$18,X ; next cloud
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; C998 LDA <$18,X
        ldy #24
        lda (rX),y
        ; C99B CMPA #$05 ; after the fifth
        cmp #$05
        ; C99D BCS loc_C9A4
        bcc loc_C9A4
        ; C99F CLR ,X ; free the record
        cla
        sta (rX)
        ; C9A1 DEC item5_free_n ; one loose dynamite stick less
        dec a:item5_free_n
loc_C9A4:
        ; C9A4 RTS
        rts

; State 5: lies on the floor; item5_fuse counts the time
item5_rest:
        ; C9A5 LDA #$16 ; flat on the floor
        lda #$16
        ; C9A7 STA <<2,X
        ldy #2
        sta (rX),y
        ; C9A9 RTS
        rts

; State 7: tumbles back from a wall
; Pose from the first table by step +$18, held for the updates in the second table
item5_rebound:
        ; C9AA LDY #item5_rebound_poses
        ldx #<(item5_rebound_poses)
        stx z:rY
        ldx #>(item5_rebound_poses)
        stx z:rY+1
        ; C9AE LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; C9B1 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; C9B3 STA <<2,X
        ldy #2
        sta (rX),y
        ; C9B5 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C9B8 LDY #item5_rebound_times
        ldx #<(item5_rebound_times)
        stx z:rY
        ldx #>(item5_rebound_times)
        stx z:rY+1
        ; C9BC LDB <$18,X
        ldy #24
        lda (rX),y
        sta z:rB
        ; C9BF LDA <$19,X
        ldy #25
        lda (rX),y
        ; C9C2 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        ; C9C4 BCS loc_C9CC ; its time is not over
        bcc loc_C9CC
        ; C9C6 CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; C9C9 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_C9CC:
        ; C9CC RTS
        rts

; State 8: rests at once
item5_land:
        ; C9DF LDA #$05 ; rest
        lda #$05
        ; C9E1 STA <$1B,X
        ldy #27
        sta (rX),y
        ; C9E4 RTS
        rts

; States 9, $0A, $0B: resting pose
item5_belt:
        ; C9E5 LDA #$16 ; on the conveyor or in the gap
        lda #$16
        ; C9E7 STA <<2,X
        ldy #2
        sta (rX),y
        ; C9E9 RTS
        rts

; State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item5_removed:
        ; C9EA LDA #$16 ; flat on the floor
        lda #$16
        ; C9EC STA <<2,X
        ldy #2
        sta (rX),y
        ; C9EE INC <$19,X ; updates in this state
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; C9F1 LDA <$19,X
        ldy #25
        lda (rX),y
        ; C9F4 CMPA #$04 ; 4 updates
        cmp #$04
        ; C9F6 BCS loc_C9FA
        bcc loc_C9FA
        ; C9F8 CLR ,X ; item5_free_n is not reduced on this path
        cla
        sta (rX)
loc_C9FA:
        ; C9FA RTS
        rts

; Whip (kind 14, sprite type $12): one update of the record, X = item. It is swung, never thrown.
; It strikes only while the hand table gives it pose $13 (b0:7C05).
item14_update:
        ; C9FB PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; C9FD LBSR item14_state_init ; new state: set-up
        jsr item14_state_init
        ; CA00 LBSR item_move ; move and test the map (not when held or at rest)
        jsr item_move
        ; CA03 LBSR item14_animate ; pose for the state, may change the state
        jsr item14_animate
        ; CA06 LBSR item_next_state ; state change by floor, wall, belt, edge and water
        jsr item_next_state
        ; CA09 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Whip (kind 14): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item14_state_init:
        ; CA0B LDA <$1B,X ; state; b7 = already set up
        ldy #27
        lda (rX),y
        ; CA0E BMI loc_CA24 ; the state is not new
        bmi loc_CA24
        ; CA10 ORA #$80 ; mark it as set up
        ora #$80
        ; CA12 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CA15 ANDA #$7F
        and #$7F
        ; CA17 LSLA  ; two bytes per table entry
        asl a
        ; CA18 LDY #item14_init_tbl
        ldx #<(item14_init_tbl)
        stx z:rY
        ldx #>(item14_init_tbl)
        stx z:rY+1
        ; CA1C JSR [A,Y] ; motion mode, speed and sound of the new state
        tax
        jsr JT_CA1C
        ; CA1E CLR <$19,X ; updates spent on this pose
        ldy #25
        cla
        sta (rX),y
        ; CA21 CLR <$18,X ; index of the pose
        ldy #24
        cla
        sta (rX),y
loc_CA24:
        ; CA24 RTS
        rts

; States 2-4, 6, $0D-$11: nothing
item14_init_nop:
        ; CA4B RTS  ; never set for a whip
        rts

; States 0, 5, $0C: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item14_init_ground:
        ; CA4C LDA ,X
        lda (rX)
        ; CA4E ANDA #$F0 ; keep the flags, replace the motion mode
        and #$F0
        ; CA50 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; CA52 STA ,X
        sta (rX)
        ; CA54 CLR <<$0E,X ; speed 0: stands still
        ldy #14
        cla
        sta (rX),y
        ; CA56 RTS
        rts

; State 1: knocked or dropped out of the hand, launch entry $0F
item14_init_eject:
        ; CA57 LDA #$0F ; 2.00 forward, 6.00 up
        lda #$0F
        ; CA59 LBSR item_launch
        jsr item_launch
        ; CA5C RTS
        rts

; State 7: turned around after a wall contact, launch entry $0F
item14_init_rebound:
        ; CA5D LDA <<3,X
        ldy #3
        lda (rX),y
        ; CA5F EORA #$80 ; turn around
        eor #$80
        ; CA61 STA <<3,X
        ldy #3
        sta (rX),y
        ; CA63 LDA #$0F ; entry of item_launch_tbl: 2.00 back, 6.00 up
        lda #$0F
        ; CA65 LBSR item_launch
        jsr item_launch
        ; CA68 RTS
        rts

; State 8: stop and rest at once
item14_init_land:
        ; CA69 LBSR item14_init_ground ; no motion
        jsr item14_init_ground
        ; CA6C LDA #$05 ; rest
        lda #$05
        ; CA6E STA <$1B,X
        ldy #27
        sta (rX),y
        ; CA71 RTS
        rts

; State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item14_init_belt:
        ; CA72 LDA ,X
        lda (rX)
        ; CA74 ANDA #$F0
        and #$F0
        ; CA76 ORA #$01 ; mode 1: angle and speed on the floor
        ora #$01
        ; CA78 STA ,X
        sta (rX)
        ; CA7A LDA #$04 ; speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        lda #$04
        ; CA7C STA <<$0E,X
        ldy #14
        sta (rX),y
        ; CA7E LDA #$40 ; angle $40 = +X, the direction of the belt
        lda #$40
        ; CA80 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; CA82 RTS
        rts

; State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
; so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item14_init_belt_end:
        ; CA83 LDA #$11 ; dropped at the end of the bridge in mission 3
        lda #$11
        ; CA85 LBSR item_launch
        jsr item_launch
        ; CA88 RTS
        rts

; State $0B: straight fall, launch entry $10
item14_init_fall:
        ; CA89 LDA #$10 ; not reached: a whip at rest is never tested for a floor
        lda #$10
        ; CA8B LBSR item_launch
        jsr item_launch
        ; CA8E RTS
        rts

; State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item14_init_removed:
        ; CA8F LDA #$11 ; 4.00 forward, no Z speed, gravity 1.00
        lda #$11
        ; CA91 LBSR item_launch
        jsr item_launch
        ; CA94 RTS
        rts

; Whip (kind 14): run the per-update handler of the state, then apply the facing to the pose
item14_animate:
        ; CA95 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; CA98 ANDA #$7F ; without the set-up flag
        and #$7F
        ; CA9A LSLA
        asl a
        ; CA9B LDY #item14_state_tbl
        ldx #<(item14_state_tbl)
        stx z:rY
        ldx #>(item14_state_tbl)
        stx z:rY+1
        ; CA9F JSR [A,Y] ; stores the pose in +2
        tax
        jsr JT_CA9F
        ; CAA1 LDA <<3,X ; facing: b7 = to the left
        ldy #3
        lda (rX),y
        ; CAA3 BPL loc_CAAB
        bpl loc_CAAB
        ; CAA5 LDA <<2,X
        ldy #2
        lda (rX),y
        ; CAA7 EORA #$80 ; mirror the picture
        eor #$80
        ; CAA9 STA <<2,X
        ldy #2
        sta (rX),y
loc_CAAB:
        ; CAAB RTS
        rts

; States 2-4, 6, $0D-$11: nothing
item14_state_nop:
        ; CAD2 RTS  ; never set for a whip
        rts

; State 0: follow the hand of the holder
item14_held:
        ; CAD3 LBSR item_follow_holder
        jsr item_follow_holder
        ; CAD6 RTS
        rts

; State 1: flies out of the hand
; Pose from the first table by step +$18, held for the updates in the second table
item14_eject:
        ; CAD7 LDY #item14_eject_poses
        ldx #<(item14_eject_poses)
        stx z:rY
        ldx #>(item14_eject_poses)
        stx z:rY+1
        ; CADB LDB <$18,X ; index of the pose
        ldy #24
        lda (rX),y
        sta z:rB
        ; CADE LDA B,Y
        ldy z:rB
        lda (rY),y
        ; CAE0 STA <<2,X
        ldy #2
        sta (rX),y
        ; CAE2 INC <$19,X ; updates spent on this pose
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; CAE5 LDY #item14_eject_times
        ldx #<(item14_eject_times)
        stx z:rY
        ldx #>(item14_eject_times)
        stx z:rY+1
        ; CAE9 LDA <$18,X
        ldy #24
        lda (rX),y
        ; CAEC LDB <$19,X
        tax
        ldy #25
        lda (rX),y
        sta z:rB
        sax
        ; CAEF CMPB A,Y
        tay
        lda z:rB
        cmp (rY),y
        ; CAF1 BCS loc_CAF9 ; its time is not over
        bcc loc_CAF9
        ; CAF3 CLR <$19,X ; next pose
        ldy #25
        cla
        sta (rX),y
        ; CAF6 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
loc_CAF9:
        ; CAF9 RTS
        rts

; State 5: lies on the floor
item14_rest:
        ; CB00 LDA #$16 ; rolled up on the floor
        lda #$16
        ; CB02 STA <<2,X
        ldy #2
        sta (rX),y
        ; CB04 RTS
        rts

; State 7: same poses as state 1
item14_rebound:
        ; CB05 LBSR item14_eject
        jsr item14_eject
        ; CB08 RTS
        rts

; State 8: rests
item14_land:
        ; CB09 LDA #$05 ; not reached: the set-up of state 8 has chosen state 5 already
        lda #$05
        ; CB0B STA <$1B,X
        ldy #27
        sta (rX),y
        ; CB0E RTS
        rts

; States 9 and $0A: resting pose
item14_belt:
        ; CB0F LDA #$16 ; rolled up on the floor
        lda #$16
        ; CB11 STA <<2,X
        ldy #2
        sta (rX),y
        ; CB13 RTS
        rts

; State $0B: pose $0B, a picture of the whip in the hand. Not reached: a whip at rest is never tested for a floor
item14_fall:
        ; CB14 LDA #$0B ; pose of the older table: a swing picture, not the whip at rest
        lda #$0B
        ; CB16 STA <<2,X
        ldy #2
        sta (rX),y
        ; CB18 RTS
        rts

; State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item14_removed:
        ; CB19 LDA #$0B ; the same wrong pose
        lda #$0B
        ; CB1B STA <<2,X
        ldy #2
        sta (rX),y
        ; CB1D INC <$19,X ; updates in this state
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; CB20 LDA <$19,X
        ldy #25
        lda (rX),y
        ; CB23 CMPA #$04 ; 4 updates
        cmp #$04
        ; CB25 BCS loc_CB29
        bcc loc_CB29
        ; CB27 CLR ,X ; free the record
        cla
        sta (rX)
loc_CB29:
        ; CB29 RTS
        rts

; Move an item and correct the position against the map. In: X = item record. Out: position, col_surface, col_blocked, col_floor ($0B4D).
; Not done while the item is held (state 0) or at rest (state 5).
; Item record, size $21: +0 flags, low nibble = motion mode (0 X/Z speed, 1 angle and speed on the floor, 2 ballistic, see b0:4030)
; +1 sprite type  +2 pose, $7F = invisible  +3 facing b7  +4/+6/+8 X, Y, Z words  +$0A-$0C fractions of X, Y, Z
; +$0D gravity word (mode 2) or angle byte (mode 1: $40 = +X, $C0 = -X)  +$0E speed (mode 1)  +$0F X speed  +$11 Z speed, up is positive
; +$16 b7 held  +$17 item kind  +$18 index of the pose  +$19 updates in this pose  +$1B state, b7 = set-up done
; +$1E type of the thrower (b1:5C52)  +$1F pointer to the holder
; Item kinds seen on the screen: 0 oil drum, 3 rock, 4 cardboard box, 5 dynamite, 6 knife, 7 baseball bat, 14 whip
; States: 0 held, 1 knocked out of the hand, 2 thrown, 3 burning, 4 explodes, 5 rest, 6 rolls or slides, 7 back from a wall
; 8 landing, 9 on the conveyor, $0A pushed into a gap, $0B falls from an edge, $0C splash in the water, $0D-$0F bounces, $10 blinks in the hand
; $11 hit mark (knife), $12 removed, $13 kicked (drum, rock, box)
item_move:
        ; CB2A PSHS U,Y,X,DP,B,A
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rB
        phx
        ; CB2C LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CB2F ANDA #$7F
        and #$7F
        ; CB31 CMPA #$05 ; at rest: no motion, no map test
        cmp #$05
        ; CB33 BEQ loc_CBA4
        bne *+5
        jmp loc_CBA4
        ; CB35 CMPA #$00 ; held: item_follow_holder places it
        cmp #$00
        ; CB37 BEQ loc_CBA4
        bne *+5
        jmp loc_CBA4
        ; CB39 LDD <<4,X ; position before the motion
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CB3B STD col_old_x
        sta a:col_old_x
        ldx z:rB
        stx a:col_old_x+1
        ; CB3E LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CB40 STD col_old_y
        sta a:col_old_y
        ldx z:rB
        stx a:col_old_y+1
        ; CB43 LDD <<8,X ; heights are Z, up is positive
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CB45 STD col_old_z
        sta a:col_old_z
        ldx z:rB
        stx a:col_old_z+1
        ; CB48 LBSR far_object_move_fe80 ; motion step, mode from the low nibble of +0
        jsr far_s_object_move
        ; CB4B LDD <<4,X ; position after the motion
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CB4D STD col_new_x
        sta a:col_new_x
        ldx z:rB
        stx a:col_new_x+1
        ; CB50 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CB52 STD col_new_y
        sta a:col_new_y
        ldx z:rB
        stx a:col_new_y+1
        ; CB55 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; CB57 STD col_new_z
        sta a:col_new_z
        ldx z:rB
        stx a:col_new_z+1
        ; CB5A LDA <<3,X
        ldy #3
        lda (rX),y
        ; CB5C STA col_facing ; facing left mirrors the X offsets of the probes
        sta a:col_facing
        ; CB5F LDU #col_probes ; four probes of 3 bytes: X, Y, Z offset from the item
        ldx #<(col_probes)
        stx z:rU
        ldx #>(col_probes)
        stx z:rU+1
        ; CB62 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CB65 ANDA #$7F
        and #$7F
        ; CB67 CMPA #$09 ; on the conveyor the probe is moved to one side
        cmp #$09
        ; CB69 BNE loc_CB81
        bne loc_CB81
        ; CB6B LDY #item_belt_probe_dx
        ldx #<(item_belt_probe_dx)
        stx z:rY
        ldx #>(item_belt_probe_dx)
        stx z:rY+1
        ; CB6F LDA <$17,X ; item kind
        ldy #23
        lda (rX),y
        ; CB72 ANDA #$1F
        and #$1F
        ; CB74 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; CB76 STB ,U+ ; X offset of probe 1
        lda z:rB
        sta (rU)
        inc z:rU
        bne L831_
        inc z:rU+1
L831_:
        ; CB78 LDA #$0B ; other probe bytes = 0
        lda #$0B
loc_CB7A:
        ; CB7A CLR ,U+ ; probe 1 Y and Z, probes 2-4: unused
        tax
        cla
        sta (rU)
        inc z:rU
        bne L832_
        inc z:rU+1
L832_:
        sax
        ; CB7C DECA
        dec a
        ; CB7D BNE loc_CB7A
        bne loc_CB7A
        ; CB7F BRA loc_CB8E
        bra loc_CB8E
loc_CB81:
        ; CB81 LDY #item_probes_dflt
        ldx #<(item_probes_dflt)
        stx z:rY
        ldx #>(item_probes_dflt)
        stx z:rY+1
        ; CB85 LDB #$0C ; 12 bytes = 4 probes
        ldx #$0C
        stx z:rB
loc_CB87:
        ; CB87 LDA ,Y+ ; copy the standard probe
        lda (rY)
        inc z:rY
        bne L833_
        inc z:rY+1
L833_:
        ; CB89 STA ,U+
        sta (rU)
        inc z:rU
        bne L834_
        inc z:rU+1
L834_:
        ; CB8B DECB
        dec z:rB
        ; CB8C BNE loc_CB87
        bne loc_CB87
loc_CB8E:
        ; CB8E PSHS X
        ; CB90 LBSR far_col_map_check ; map collision b4:4000
        jsr far_col_map_check
        ; CB93 PULS X
        ; CB95 LDD col_out_x ; X after the collision (col_out_x)
        ldx a:col_out_x+1
        stx z:rB
        lda a:col_out_x
        ; CB98 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CB9A LDD col_out_y ; pushed out of walls, lifted on the floor
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; CB9D STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CB9F LDD col_out_z ; Z after the collision (col_out_z)
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; CBA2 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_CBA4:
        ; CBA4 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Choose the next state of a moving item from the collision results. In: X = item record, col_* of item_move. Out: +$1B with b7 clear = new state.
; Not done while the item is held (state 0) or at rest (state 5)
item_next_state:
        ; CBC1 PSHS U,Y,X,DP,B,A
        pha
        ; CBC3 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CBC6 ANDA #$7F
        and #$7F
        ; CBC8 CMPA #$00 ; held
        cmp #$00
        ; CBCA BEQ loc_CBE2
        beq loc_CBE2
        ; CBCC CMPA #$05 ; at rest: nothing can move it but a kick or a hand
        cmp #$05
        ; CBCE BEQ loc_CBE2
        beq loc_CBE2
        ; CBD0 LBSR item_check_floor ; the tests run in this order, a later one overrules an earlier one
        jsr item_check_floor
        ; CBD3 LBSR item_check_wall
        jsr item_check_wall
        ; CBD6 LBSR item_check_belt
        jsr item_check_belt
        ; CBD9 LBSR item_check_belt_end ; conveyor end and gaps
        jsr item_check_belt_end
        ; CBDC LBSR item_check_drop ; rolled over an edge
        jsr item_check_drop
        ; CBDF LBSR item_check_destroy ; fell into the water
        jsr item_check_destroy
loc_CBE2:
        ; CBE2 PULS A,B,DP,X,Y,U,PC
        pla
        rts

; Floor contact after a flight. In: X = item, col_floor ($0B4D).
; Drum, rock and box bounce three times ($0D, $0E, $0F) and then roll (6); knife, bat, dynamite and whip land (8).
; A straight fall ($0B) always ends in rest (5)
item_check_floor:
        ; CBE4 LDA <$17,X ; item kind
        ldy #23
        lda (rX),y
        ; CBE7 ANDA #$3F ; b5 of +$17 stays in the compare
        and #$3F
        ; CBE9 CMPA #$00 ; drum
        cmp #$00
        ; CBEB BEQ loc_CC30
        beq loc_CC30
        ; CBED CMPA #$04 ; box
        cmp #$04
        ; CBEF BEQ loc_CC30
        beq loc_CC30
        ; CBF1 CMPA #$03 ; rock
        cmp #$03
        ; CBF3 BEQ loc_CC30
        beq loc_CC30
        ; CBF5 LDA <$1B,X ; state of a small weapon: only 1, 2, 7 and $0B fly
        ldy #27
        lda (rX),y
        ; CBF8 ANDA #$7F
        and #$7F
        ; CBFA CMPA #$02
        cmp #$02
        ; CBFC BEQ loc_CC0A
        beq loc_CC0A
        ; CBFE CMPA #$07
        cmp #$07
        ; CC00 BEQ loc_CC0A ; back from a wall
        beq loc_CC0A
        ; CC02 CMPA #$0B ; falls from an edge
        cmp #$0B
        ; CC04 BEQ loc_CC0A
        beq loc_CC0A
        ; CC06 CMPA #$01 ; ejected
        cmp #$01
        ; CC08 BNE loc_CC2F ; lies, burns or explodes: no landing
        bne loc_CC2F
loc_CC0A:
        ; CC0A LDA col_floor ; col_floor: b7-b4 = probe 1-4 stands on something
        lda a:col_floor
        ; CC0D ANDA #$F0
        and #$F0
        ; CC0F BEQ loc_CC2F ; still in the air
        beq loc_CC2F
        ; CC11 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; CC14 ANDA #$7F
        and #$7F
        ; CC16 CMPA #$0B ; a straight fall ends in rest, a flight in the landing
        cmp #$0B
        ; CC18 BNE loc_CC21
        bne loc_CC21
        ; CC1A LDA #$05 ; not reached: only drum, rock and box fall from an edge
        lda #$05
        ; CC1C STA <$1B,X
        ldy #27
        sta (rX),y
        ; CC1F BRA loc_CC2F
        bra loc_CC2F
loc_CC21:
        ; CC21 LDA #$08 ; land
        lda #$08
        ; CC23 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CC26 LDA #$40 ; angle for a slide: $40 = +X, $C0 = -X
        lda #$40
        ; CC28 LDB <<$0F,X ; X speed of the flight
        tax
        ldy #15
        lda (rX),y
        sta z:rB
        sax
        ; CC2A BPL loc_CC2D ; to the right
        bpl loc_CC2D
        ; CC2C NEGA
        eor #$FF
        inc a
loc_CC2D:
        ; CC2D STA <<$0D,X ; becomes the angle for a slide, used by item_check_drop too
        ldy #13
        sta (rX),y
loc_CC2F:
        ; CC2F RTS
        rts
loc_CC30:
        ; CC30 LDA <$1B,X ; states of drum, rock and box that can touch the floor: 1, 2, 7, $0B, $0D-$0F
        ldy #27
        lda (rX),y
        ; CC33 ANDA #$7F
        and #$7F
        ; CC35 CMPA #$02 ; thrown
        cmp #$02
        ; CC37 BEQ loc_CC53
        beq loc_CC53
        ; CC39 CMPA #$01 ; ejected
        cmp #$01
        ; CC3B BEQ loc_CC53
        beq loc_CC53
        ; CC3D CMPA #$07 ; thrown back from a wall
        cmp #$07
        ; CC3F BEQ loc_CC53
        beq loc_CC53
        ; CC41 CMPA #$0D ; the three bounces
        cmp #$0D
        ; CC43 BEQ loc_CC53
        beq loc_CC53
        ; CC45 CMPA #$0E
        cmp #$0E
        ; CC47 BEQ loc_CC53
        beq loc_CC53
        ; CC49 CMPA #$0F
        cmp #$0F
        ; CC4B BEQ loc_CC53
        beq loc_CC53
        ; CC4D CMPA #$0B ; falls from an edge
        cmp #$0B
        ; CC4F BEQ loc_CC53
        beq loc_CC53
        ; CC51 BRA loc_CC2F ; held, slides or rests: no landing
        bra loc_CC2F
loc_CC53:
        ; CC53 LDA col_floor ; col_floor: b7-b4 = probe 1-4 stands on something
        lda a:col_floor
        ; CC56 ANDA #$F0
        and #$F0
        ; CC58 BEQ loc_CC2F ; still in the air
        beq loc_CC2F
        ; CC5A LDA <$1B,X ; the state tells which contact it is
        ldy #27
        lda (rX),y
        ; CC5D ANDA #$7F
        and #$7F
        ; CC5F CMPA #$0B
        cmp #$0B
        ; CC61 BNE loc_CC6A ; no fall from an edge
        bne loc_CC6A
        ; CC63 LDA #$05 ; rest: no bounce after a straight fall
        lda #$05
        ; CC65 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CC68 BRA loc_CC2F
        bra loc_CC2F
loc_CC6A:
        ; CC6A CMPA #$0D ; after the first bounce
        cmp #$0D
        ; CC6C BNE loc_CC75
        bne loc_CC75
        ; CC6E LDA #$0E ; second bounce
        lda #$0E
        ; CC70 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CC73 BRA loc_CC2F
        bra loc_CC2F
loc_CC75:
        ; CC75 CMPA #$0E ; after the second bounce
        cmp #$0E
        ; CC77 BNE loc_CC80
        bne loc_CC80
        ; CC79 LDA #$0F ; third bounce
        lda #$0F
        ; CC7B STA <$1B,X
        ldy #27
        sta (rX),y
        ; CC7E BRA loc_CC2F
        bra loc_CC2F
loc_CC80:
        ; CC80 CMPA #$0F ; after the third bounce
        cmp #$0F
        ; CC82 BNE loc_CC94 ; first contact of a throw, eject or rebound
        bne loc_CC94
        ; CC84 LDA #$06 ; roll
        lda #$06
        ; CC86 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CC89 LDA #$40 ; rolls on in the direction of the flight: $40 = +X, $C0 = -X
        lda #$40
        ; CC8B LDB <<$0F,X ; X speed of the flight
        tax
        ldy #15
        lda (rX),y
        sta z:rB
        sax
        ; CC8D BPL loc_CC90
        bpl loc_CC90
        ; CC8F NEGA
        eor #$FF
        inc a
loc_CC90:
        ; CC90 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; CC92 BRA loc_CC2F
        bra loc_CC2F
loc_CC94:
        ; CC94 LDA #$0D ; first contact: first bounce
        lda #$0D
        ; CC96 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CC99 RTS
        rts

; Contact with an X side of a map box: a rolling item turns around (stays in 6), all others are thrown back (7).
; Not limited to moving states: dynamite that burns, blinks in the hand ($10) or explodes, and the hit mark of a knife, get state 7 too
item_check_wall:
        ; CC9A LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CC9D ANDA #$7F
        and #$7F
        ; CC9F CMPA #$07 ; thrown back already
        cmp #$07
        ; CCA1 BEQ loc_CCDB
        beq loc_CCDB
        ; CCA3 CMPA #$0B ; falls from an edge
        cmp #$0B
        ; CCA5 BEQ loc_CCDB
        beq loc_CCDB
        ; CCA7 LDB col_blocked ; b0 high X side, b1 low Y, b2 low X, b3 high Y
        ldx a:col_blocked
        stx z:rB
        ; CCAA BITB #$05 ; X sides only
        tax
        lda z:rB
        and #$05
        sax
        ; CCAC BEQ loc_CCDB ; nothing hit on the left or right
        beq loc_CCDB
        ; CCAE LDB <$17,X ; item kind
        tax
        ldy #23
        lda (rX),y
        sta z:rB
        sax
        ; CCB1 ANDB #$3F
        tax
        lda z:rB
        and #$3F
        sta z:rB
        sax
        ; CCB3 CMPB #$06 ; the knife makes a sound
        ldx z:rB
        cpx #$06
        ; CCB5 BNE loc_CCC0
        bne loc_CCC0
        ; CCB7 PSHS A
        pha
        ; CCB9 LDA #$90 ; clang of the knife
        lda #$90
        ; CCBB LBSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
        ; CCBE PULS A
        pla
loc_CCC0:
        ; CCC0 LDB #$06 ; new state for a rolling item
        ldx #$06
        stx z:rB
        ; CCC2 CMPA #$06 ; rolls or slides
        cmp #$06
        ; CCC4 BEQ loc_CCCC
        beq loc_CCCC
        ; CCC6 CMPA #$13 ; the fast roll becomes a normal one
        cmp #$13
        ; CCC8 BEQ loc_CCCC
        beq loc_CCCC
        ; CCCA LDB #$07 ; rebound
        ldx #$07
        stx z:rB
loc_CCCC:
        ; CCCC STB <$1B,X
        lda z:rB
        ldy #27
        sta (rX),y
        ; CCCF CMPB #$06
        ldx z:rB
        cpx #$06
        ; CCD1 BNE loc_CCDB ; rebound: item_init_rebound turns it instead
        bne loc_CCDB
        ; CCD3 NEG <<$0D,X ; reverse the angle: $40 <-> $C0
        ldy #13
        lda #0
        sec
        sbc (rX),y
        sta (rX),y
        ; CCD5 LDA <<3,X ; turn the item around
        ldy #3
        lda (rX),y
        ; CCD7 EORA #$80
        eor #$80
        ; CCD9 STA <<3,X
        ldy #3
        sta (rX),y
loc_CCDB:
        ; CCDB RTS
        rts

; Surface code 9 is the blue conveyor belt in mission 2 (index 1, X $0830-$0887, Z $1D0): state 9, carried toward +X
; No item landed there in the long runs, so the routines of state 9 were run only by force
item_check_belt:
        ; CCDC LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CCDF ANDA #$7F
        and #$7F
        ; CCE1 CMPA #$09 ; already there
        cmp #$09
        ; CCE3 BEQ loc_CCF5
        beq loc_CCF5
        ; CCE5 CMPA #$12 ; being removed
        cmp #$12
        ; CCE7 BEQ loc_CCF5
        beq loc_CCF5
        ; CCE9 LDA col_surface ; kind of map box touched
        lda a:col_surface
        ; CCEC CMPA #$09 ; the blue conveyor belt of mission 2
        cmp #$09
        ; CCEE BNE loc_CCF5
        bne loc_CCF5
        ; CCF0 LDA #$09 ; lies on the belt
        lda #$09
        ; CCF2 STA <$1B,X
        ldy #27
        sta (rX),y
loc_CCF5:
        ; CCF5 RTS
        rts

; Surface code 4 is a gap: the shaft behind the conveyor in mission 2 (X $0888) and two strips at the bridge of mission 3 (X $0BCC, $0E1C).
; Out: state $0A; in mission 2 (index 1) the record is freed at once, without counting item5_free_n or item6_free_n down.
; Where a floor lies below (missions 3 and 4) the item does not fall: state $0A has no landing, it glides on along the floor.
; Surface 7 (trap door in mission 4, X - Y = $19A0-$19BF) does the same: seen open in play, because the pointer list of the lift enemies of mission 2
; leaves $B3 in $0AF8 (b0:5D3D, b4:426E)
item_check_belt_end:
        ; CCF6 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CCF9 ANDA #$7F
        and #$7F
        ; CCFB CMPA #$0A ; already there
        cmp #$0A
        ; CCFD BEQ loc_CD20
        beq loc_CD20
        ; CCFF CMPA #$12 ; being removed
        cmp #$12
        ; CD01 BEQ loc_CD20
        beq loc_CD20
        ; CD03 LDA col_surface ; kind of map box touched
        lda a:col_surface
        ; CD06 CMPA #$04 ; gap or end of the belt
        cmp #$04
        ; CD08 BEQ loc_CD0E
        beq loc_CD0E
        ; CD0A CMPA #$07 ; trap door in front of the throne, mission 4
        cmp #$07
        ; CD0C BNE loc_CD20
        bne loc_CD20
loc_CD0E:
        ; CD0E LDA #$0A ; pushed toward its facing
        lda #$0A
        ; CD10 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CD13 LDA <mission ; 0-3
        lda z:mission
        ; CD15 CMPA #$01
        cmp #$01
        ; CD17 BNE loc_CD20
        bne loc_CD20
        ; CD19 LDA #$12 ; only for the picture of this frame: the record is freed below
        lda #$12
        ; CD1B STA <$1B,X
        ldy #27
        sta (rX),y
        ; CD1E CLR ,X ; free the record; the counters of loose knives and dynamite keep their value
        cla
        sta (rX)
loc_CD20:
        ; CD20 RTS
        rts

; An item on the floor (states 5, 6, $13, 8) without floor contact starts to fall ($0B). In: X = item, col_floor ($0B4D).
; State 5 never gets here, item_next_state skips it; state 8 is set only on a floor
item_check_drop:
        ; CD21 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CD24 ANDA #$7F
        and #$7F
        ; CD26 CMPA #$05
        cmp #$05
        ; CD28 BEQ loc_CD48
        beq loc_CD48
        ; CD2A CMPA #$06 ; rolls or slides
        cmp #$06
        ; CD2C BEQ loc_CD48
        beq loc_CD48
        ; CD2E CMPA #$13 ; kicked
        cmp #$13
        ; CD30 BEQ loc_CD48
        beq loc_CD48
        ; CD32 CMPA #$08 ; lands
        cmp #$08
        ; CD34 BEQ loc_CD48
        beq loc_CD48
        ; CD36 CMPA #$00 ; these four compares have no effect, the default is the same exit
        cmp #$00
        ; CD38 BEQ loc_CD60
        beq loc_CD60
        ; CD3A CMPA #$0A
        cmp #$0A
        ; CD3C BEQ loc_CD60
        beq loc_CD60
        ; CD3E CMPA #$0B
        cmp #$0B
        ; CD40 BEQ loc_CD60
        beq loc_CD60
        ; CD42 CMPA #$12
        cmp #$12
        ; CD44 BEQ loc_CD60
        beq loc_CD60
        ; CD46 BRA loc_CD60
        bra loc_CD60
loc_CD48:
        ; CD48 LDA col_floor ; col_floor: b7-b4 = probe 1-4 stands on something
        lda a:col_floor
        ; CD4B ANDA #$F0
        and #$F0
        ; CD4D BNE loc_CD60 ; still on the floor
        bne loc_CD60
        ; CD4F LDA #$0B ; straight fall; seen only by force, with a rock kicked over the ledge of mission 3
        lda #$0B
        ; CD51 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CD54 LDB #$10 ; 16 pixels on, over the edge
        ldx #$10
        stx z:rB
        ; CD56 LDA <<$0D,X ; sign of the angle: b7 = toward -X
        ldy #13
        lda (rX),y
        ; CD58 BPL loc_CD5B
        bpl loc_CD5B
        ; CD5A NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_CD5B:
        ; CD5B SEX
        cla
        ldx z:rB
        bpl L835_
        lda #$FF
L835_:
        ; CD5C ADDD <<4,X ; moved without a map test
        tax
        clc
        lda z:rB
        ldy #5
        adc (rX),y
        sta z:rB
        txa
        dey
        adc (rX),y
        ; CD5E STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_CD60:
        ; CD60 RTS
        rts

; Surface code 5 is the water under the bridge of mission 3 (index 2, X $0C00-$0D7F, Z below $E8): state $0C with the splash, sound $8C.
; The same code puts players and enemies into state $18 (b1:5DDA)
; No item fell in during the long runs (forced: a thrown stick of dynamite); players do
item_check_destroy:
        ; CD61 LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CD64 ANDA #$7F
        and #$7F
        ; CD66 CMPA #$0C
        cmp #$0C
        ; CD68 BEQ loc_CD7B ; is vanishing already
        beq loc_CD7B
        ; CD6A LDA col_surface ; kind of map box touched
        lda a:col_surface
        ; CD6D CMPA #$05 ; water
        cmp #$05
        ; CD6F BNE loc_CD7B
        bne loc_CD7B
        ; CD71 LDA #$0C ; splash picture, then the record is freed
        lda #$0C
        ; CD73 STA <$1B,X
        ldy #27
        sta (rX),y
        ; CD76 LDA #$8C ; splash
        lda #$8C
        ; CD78 LBSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
loc_CD7B:
        ; CD7B RTS
        rts

; Start a ballistic flight. In: A = entry of item_launch_tbl, X = item record. Out: speeds, gravity and motion mode 2
item_launch:
        ; CD7C LEAS <<-$0F,S ; 15 bytes, only one is used
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; CD7E STA ,S
        tsx
        sta a:$2101+0,x
        ; CD80 TFR A,B ; B = entry * 6
        sta z:rB
        ; CD82 LSLB
        asl z:rB
        ; CD83 ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; CD85 LSLB
        asl z:rB
        ; CD86 CLRA
        cla
        ; CD87 LDY #item_launch_tbl ; X speed, Z speed, gravity
        ldx #<(item_launch_tbl)
        stx z:rY
        ldx #>(item_launch_tbl)
        stx z:rY+1
        ; CD8B LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; CD8D LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L836_
        inc z:rY+1
L836_:
        inc z:rY
        bne L837_
        inc z:rY+1
L837_:
        ; CD8F STD <<$0F,X ; X speed for facing right
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CD91 LDA <<3,X ; facing
        ldy #3
        lda (rX),y
        ; CD93 BPL loc_CD9C ; facing b7: fly toward -X
        bpl loc_CD9C
        ; CD95 LDD #$0000 ; mirror the speed
        stz z:rB
        lda #$00
        ; CD98 SUBD <<$0F,X
        tax
        sec
        lda z:rB
        ldy #16
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; CD9A STD <<$0F,X
        ldy #15
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_CD9C:
        ; CD9C LDD ,Y++ ; next word of the entry
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L838_
        inc z:rY+1
L838_:
        inc z:rY
        bne L839_
        inc z:rY+1
L839_:
        ; CD9E STD <$11,X ; Z speed, up is positive
        ldy #17
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CDA1 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L840_
        inc z:rY+1
L840_:
        inc z:rY
        bne L841_
        inc z:rY+1
L841_:
        ; CDA3 STD <<$0D,X ; gravity, subtracted from the Z speed in each update
        ldy #13
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CDA5 LDA ,X
        lda (rX)
        ; CDA7 ANDA #$F0 ; replace the motion mode
        and #$F0
        ; CDA9 ORA #$02 ; motion mode 2 = ballistic
        ora #$02
        ; CDAB STA ,X
        sta (rX)
        ; CDAD LEAS <<$0F,S
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ; CDAF RTS
        rts

; Dynamite: after 32 updates at rest (state 5) start to burn (state 3). In: X = item
item5_fuse:
        ; CE1C PSHS U,Y,X,DP,B,A
        ; CE1E LDA <$1B,X ; state
        ldy #27
        lda (rX),y
        ; CE21 ANDA #$7F
        and #$7F
        ; CE23 CMPA #$05
        cmp #$05
        ; CE25 BNE loc_CE36 ; not at rest: +$19 belongs to the pose
        bne loc_CE36
        ; CE27 INC <$19,X ; updates at rest
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; CE2A LDA <$19,X
        ldy #25
        lda (rX),y
        ; CE2D CMPA #$20 ; 32 updates = 64 frames
        cmp #$20
        ; CE2F BCS loc_CE36
        bcc loc_CE36
        ; CE31 LDA #$03 ; burn
        lda #$03
        ; CE33 STA <$1B,X
        ldy #27
        sta (rX),y
loc_CE36:
        ; CE36 PULS A,B,DP,X,Y,U,PC
        rts

; Place a held item at the hand of its holder. In: X = item, +$1F = holder. Out: pose +2, X, Y, Z of the item.
; Entry address = holder table [type] + pose * stride [type] + column [holder type][item kind]; entry = item pose, signed X offset, signed Z offset
item_follow_holder:
        ; CE38 PSHS U,Y,X,DP,B,A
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
        ; CE3A LEAS <<-$0F,S
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; CE3C LDU <$1F,X ; record of the holder
        ldy #31
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; CE3F LDY #hold_pose_tbls
        ldx #<(hold_pose_tbls)
        stx z:rY
        ldx #>(hold_pose_tbls)
        stx z:rY+1
        ; CE43 LDA <<1,U ; holder type
        ldy #1
        lda (rU),y
        ; CE45 ANDA #$3F
        and #$3F
        ; CE47 LSLA
        asl a
        ; CE48 LEAY [A,Y] ; table of this holder type
        tay
        tax
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        txa
        ; CE4A PSHS Y
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; CE4C LDY #hold_pose_stride ; bytes per pose
        ldx #<(hold_pose_stride)
        stx z:rY
        ldx #>(hold_pose_stride)
        stx z:rY+1
        ; CE50 LDB <<1,U
        ldy #1
        lda (rU),y
        sta z:rB
        ; CE52 ANDB #$3F
        lda z:rB
        and #$3F
        sta z:rB
        ; CE54 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; CE56 PSHS A
        pha
        ; CE58 LDB <<2,U ; holder pose without the mirror bit
        ldy #2
        lda (rU),y
        sta z:rB
        ; CE5A ANDB #$7F
        lda z:rB
        and #$7F
        sta z:rB
        ; CE5C LDA <<1,U
        ldy #1
        lda (rU),y
        ; CE5E ANDA #$3F
        and #$3F
        ; CE60 CMPA #$04 ; the big enemies 4-7
        cmp #$04
        ; CE62 BCS loc_CE6A
        bcc loc_CE6A
        ; CE64 CMPA #$08
        cmp #$08
        ; CE66 BCC loc_CE6A ; all others start at pose 0
        bcs loc_CE6A
        ; CE68 SUBB #$47 ; the tables of holder types 4-7 begin at pose $47
        lda z:rB
        sec
        sbc #$47
        sta z:rB
loc_CE6A:
        ; CE6A PULS A
        pla
        ; CE6C MUL  ; pose * bytes per pose
        jsr mul8
        ; CE6D PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; CE6F LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; CE71 LDA <<1,U
        ldy #1
        lda (rU),y
        ; CE73 ANDA #$3F
        and #$3F
        ; CE75 LSLA
        asl a
        ; CE76 LDU #hold_column_tbls ; column by item type
        ldx #<(hold_column_tbls)
        stx z:rU
        ldx #>(hold_column_tbls)
        stx z:rU+1
        ; CE79 LEAU [A,U]
        tay
        tax
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        txa
        ; CE7B LDA <$17,X
        ldy #23
        lda (rX),y
        ; CE7E ANDA #$1F ; item kind
        and #$1F
        ; CE80 LDB A,U ; $00, $03, $06 ...: byte offset of the column
        tay
        lda (rU),y
        sta z:rB
        ; CE82 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L842_
        dex
L842_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; CE84 LDU <$1F,X ; holder
        ldy #31
        lda (rX),y
        sta z:rU+1
        iny
        lda (rX),y
        sta z:rU
        ; CE87 LDB ,Y ; item pose, $7F = invisible
        lda (rY)
        sta z:rB
        ; CE89 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; CE8B LDB <<1,Y ; X offset for facing right
        ldy #1
        lda (rY),y
        sta z:rB
        ; CE8D LDA <<3,X ; mirror the X offset with the facing of the item
        ldy #3
        lda (rX),y
        ; CE8F BPL loc_CE92
        bpl loc_CE92
        ; CE91 NEGB
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
loc_CE92:
        ; CE92 SEX
        cla
        ldx z:rB
        bpl L843_
        lda #$FF
L843_:
        ; CE93 ADDD <<4,U ; X of the holder
        tax
        clc
        lda z:rB
        ldy #5
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; CE95 STD <<4,X ; X of the holder + offset
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CE97 LDB <<2,Y ; height of the hand
        ldy #2
        lda (rY),y
        sta z:rB
        ; CE99 SEX
        cla
        ldx z:rB
        bpl L844_
        lda #$FF
L844_:
        ; CE9A ADDD <<8,U
        tax
        clc
        lda z:rB
        ldy #9
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; CE9C STD <<8,X ; Z of the holder + offset
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CE9E LDD <<6,U ; same depth as the holder
        ldy #7
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; CEA0 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; CEA2 LDA <<1,U ; holder type
        ldy #1
        lda (rU),y
        ; CEA4 CMPA #$03 ; holder types 3, 8, 9, $0A, $22 and up:
        cmp #$03
        ; CEA6 BEQ loc_CEB4
        beq loc_CEB4
        ; CEA8 CMPA #$22 ; types $22 and $23 throw too
        cmp #$22
        ; CEAA BCC loc_CEB4
        bcs loc_CEB4
        ; CEAC CMPA #$0B ; types $0B-$21
        cmp #$0B
        ; CEAE BCC loc_CED1
        bcs loc_CED1
        ; CEB0 CMPA #$08 ; players and types 4-7: always visible
        cmp #$08
        ; CEB2 BCS loc_CED1
        bcc loc_CED1
loc_CEB4:
        ; CEB4 LDA <$17,X ; items 5 and 6 are hidden
        ldy #23
        lda (rX),y
        ; CEB7 ANDA #$1F
        and #$1F
        ; CEB9 CMPA #$06 ; knife
        cmp #$06
        ; CEBB BEQ loc_CEC1
        beq loc_CEC1
        ; CEBD CMPA #$05 ; dynamite
        cmp #$05
        ; CEBF BNE loc_CED1
        bne loc_CED1
loc_CEC1:
        ; CEC1 LDA <<2,U ; holder pose
        ldy #2
        lda (rU),y
        ; CEC3 ANDA #$7F
        and #$7F
        ; CEC5 CMPA #$30 ; except in holder poses $30 and $31
        cmp #$30
        ; CEC7 BEQ loc_CED1
        beq loc_CED1
        ; CEC9 CMPA #$31
        cmp #$31
        ; CECB BEQ loc_CED1
        beq loc_CED1
        ; CECD LDA #$7F ; the weapon stays unseen until the enemy throws it
        lda #$7F
        ; CECF STA <<2,X
        ldy #2
        sta (rX),y
loc_CED1:
        ; CED1 LEAS <<$0F,S
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ; CED3 PULS A,B,DP,X,Y,U,PC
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
