; CODE4: translated from the arcade code B357 - B77B

; Place the players for the walk-in at the start of missions 0 and 3. Called once from mission_intro
intro_players_init:
        ; B357 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; B35A CLR <cur_player ; player 1
        stz z:cur_player
        clc
        ; B35C JSR intro_player_init
        jsr intro_player_init
        ; B35F LDA <player_mask
        lda z:player_mask
        ; B361 BPL loc_B36B ; player 2 only in a two player game
        bpl loc_B36B
        ; B363 LEAX <$5E,X ; record of player 2
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L812_
        inc z:rX+1
L812_:
        tya
        plp
        ; B366 INC <cur_player
        inc z:cur_player
        ; B368 JSR intro_player_init
        jsr intro_player_init
loc_B36B:
        ; B36B RTS
        rts

; Bank 1 $61D5: start position, full energy $40 and state 0 for player X; after mission 0 only if he is still active
intro_player_init:
        ; B36C JSR bank1_push
        jsr far_s_bank1_push
        ; B36F JSR v_player_place_start
        jsr player_place_start
        ; B372 JSR bank1_pop
        jsr far_s_bank1_pop
        ; B375 RTS
        rts

; One frame of the walk-in for both players
intro_players_walk:
        ; B376 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; B379 CLR <cur_player
        stz z:cur_player
        clc
        ; B37B JSR intro_player_walk ; player 1
        jsr intro_player_walk
        ; B37E LEAX <$5E,X
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L813_
        inc z:rX+1
L813_:
        tya
        plp
        ; B381 INC <cur_player
        inc z:cur_player
        ; B383 JSR intro_player_walk ; player 2
        jsr intro_player_walk
        ; B386 RTS
        rts

; Walk player X into the scene: first along the depth, then to the right. Sets his bit in intro_ready at the end.
; Heading: $00 = +Y (away from the viewer), $40 = +X, $80 = -Y (towards the viewer), $C0 = -X
intro_player_walk:
        ; B387 LDA ,X
        lda (rX)
        ; B389 BPL loc_B3FA ; not in the game: counts as arrived
        bmi *+5
        jmp loc_B3FA
        ; B38B LDA <mission
        lda z:mission
        ; B38D BNE loc_B39A
        bne loc_B39A
        ; B38F LDA intro_door_n ; mission 0: wait until all five door panels are open
        lda a:intro_door_n
        ; B392 CMPA #$05
        cmp #$05
        rol a
        eor #1
        ror a
        ; B394 BCS loc_B3F6 ; door not open yet: stand still
        bcc *+5
        jmp loc_B3F6
        ; B396 LDA #$80 ; mission 0: out of the garage, straight towards the viewer
        lda #$80
        ; B398 BRA loc_B3A4
        bra loc_B3A4
loc_B39A:
        ; B39A LDA #$90 ; mission 3: player 2 slightly to the left ...
        lda #$90
        ; B39C LDB <cur_player
        ldx z:cur_player
        stx z:rB
        ; B39E CMPB #$01
        ldx z:rB
        cpx #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; B3A0 BEQ loc_B3A4
        beq loc_B3A4
        ; B3A2 LDA #$78 ; ... player 1 slightly to the right
        lda #$78
loc_B3A4:
        ; B3A4 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; B3A6 LDA #$08 ; speed 8 = 1 pixel per frame
        lda #$08
        ; B3A8 STA <<$0E,X ; cleared when he has arrived
        ldy #14
        sta (rX),y
        ; B3AA LDA <mission
        lda z:mission
        ; B3AC ANDA #$01 ; 0 = mission 0, 1 = mission 3
        and #$01
        ; B3AE LDY #intro_message_tbl
        ldx #<(intro_message_tbl)
        stx z:rY
        ldx #>(intro_message_tbl)
        stx z:rY+1
        ; B3B2 LDA A,Y
        tay
        lda (rY),y
        ; B3B4 JSR far_text_print_feb0 ; MISSION 1 or MISSION 4; erased at $8544
        jsr far_s_far_text_print
        ; B3B7 LDY #intro_walk_limits
        ldx #<(intro_walk_limits)
        stx z:rY
        ldx #>(intro_walk_limits)
        stx z:rY+1
        ; B3BB LDA <mission
        lda z:mission
        ; B3BD ANDA #$02 ; 0 or 2
        and #$02
        ; B3BF PSHS A
        pha
        ; B3C1 LSLA  ; table offset = (mission & 2) * 3
        asl a
        ; B3C2 ADDA ,S ; table row = 6 bytes
        tsx
        clc
        adc a:$2101+0,x
        ; B3C4 LEAY A,Y
        clx
        tay
        bpl L814_
        dex
L814_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; B3C6 PULS A
        pla
        ; B3C8 LDD <<6,X ; still above the Y limit: keep walking
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; B3CA CMPD ,Y++
        cmp (rY)
        bne L815_
        tax
        lda z:rB
        ldy #1
        cmp (rY),y
        sax
L815_:
        php
        inc z:rY
        bne L816_
        inc z:rY+1
L816_:
        inc z:rY
        bne L817_
        inc z:rY+1
L817_:
        plp
        ; B3CD BCC loc_B3EA ; depth still at or above the limit: go on
        bcs loc_B3EA
        ; B3CF LDA #$40 ; then to the right
        lda #$40
        ; B3D1 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; B3D3 LDA <cur_player
        lda z:cur_player
        ; B3D5 LSLA  ; second or third word of the row
        asl a
        ; B3D6 LEAY A,Y
        clx
        tay
        bpl L818_
        dex
L818_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; B3D8 LDD ,Y
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B3DA CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L819_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L819_:
        ; B3DD BCC loc_B3EA ; target not reached
        bcs loc_B3EA
        ; B3DF CLR <<$0E,X ; speed 0; the bit is set again on every further frame
        ldy #14
        cla
        sta (rX),y
        ; B3E1 LDA <cur_player ; bit of this player: 1 or 2
        lda z:cur_player
        ; B3E3 INCA
        inc a
        ; B3E4 ORA intro_ready
        ora a:intro_ready
        ; B3E7 STA intro_ready
        sta a:intro_ready
loc_B3EA:
        ; B3EA JSR far_object_move_fe80 ; move without collision
        jsr far_s_object_move
        ; B3ED LDA <frame_count
        lda z:frame_count
        ; B3EF ANDA #$01 ; animation at half speed
        and #$01
        ; B3F1 BEQ loc_B3F6
        beq loc_B3F6
        ; B3F3 JSR far_walk_animate ; walk animation on every second frame
        jsr far_s_far_walk_animate
loc_B3F6:
        ; B3F6 JSR far_draw_list_add ; queue for drawing
        jsr far_s_far_draw_list_add
        ; B3F9 RTS
        rts
loc_B3FA:
        ; B3FA LDA <cur_player ; same bit for a player who is not there
        lda z:cur_player
        ; B3FC INCA
        inc a
        ; B3FD ORA intro_ready
        ora a:intro_ready
        ; B400 STA intro_ready
        sta a:intro_ready
        ; B403 RTS
        rts

; Bank 1 $6246: garage door from five item records (type $14 at X $3E); sets intro_door_hold. Mission 0 only
intro_door_init:
        ; B412 JSR bank1_push
        jsr far_s_bank1_push
        ; B415 JSR v_intro_door_make_panels
        jsr intro_door_make_panels
        ; B418 JSR bank1_pop
        jsr far_s_bank1_pop
        ; B41B RTS
        rts

; Bank 1 $6281: open the door panel by panel once intro_door_hold is 0, and draw it
intro_door_update:
        ; B41C JSR bank1_push
        jsr far_s_bank1_push
        ; B41F JSR v_intro_door_open_step
        jsr intro_door_open_step
        ; B422 JSR bank1_pop
        jsr far_s_bank1_pop
        ; B425 RTS
        rts

; Opening scene of mission 0: a man punches the woman and carries her off, three others follow. Called on every pass of mission_intro.
; Runs while pal_set_spr is not 0 (the scene has its own palette set 5). Enemy record 0 = woman, 1 = the man, 2-4 = followers
intro_kidnap_update:
        ; B426 PSHS U,Y,X,DP,B,A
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
        ; B428 LDA <mission
        lda z:mission
        ; B42A BNE loc_B43C ; only in mission 0
        bne loc_B43C
        ; B42C LDA <pal_set_spr ; scene over
        lda z:pal_set_spr
        ; B42E BEQ loc_B43C
        beq loc_B43C
        ; B430 LBSR intro_victim ; the woman
        jsr intro_victim
        ; B433 LBSR intro_attacker ; the man who punches her
        jsr intro_attacker
        ; B436 LBSR intro_followers
        jsr intro_followers
        ; B439 LBSR intro_kidnap_end ; far enough to the right: end of the scene
        jsr intro_kidnap_end
loc_B43C:
        ; B43C PULS A,B,DP,X,Y,U,PC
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
        rts

; The woman, enemy record 0. States: 0 stands, 1 is hit, 4 is lifted, 5 is carried off
intro_victim:
        ; B43E LDX #enemies
        ldx #<(enemies)
        stx z:rX
        ldx #>(enemies)
        stx z:rX+1
        ; B441 LBSR intro_victim_init
        jsr intro_victim_init
        ; B444 LBSR intro_victim_trigger
        jsr intro_victim_trigger
        ; B447 LBSR intro_victim_state_begin
        jsr intro_victim_state_begin
        ; B44A LBSR intro_victim_move
        jsr intro_victim_move
        ; B44D LBSR intro_victim_state
        jsr intro_victim_state
        ; B450 RTS
        rts

; First frame of the scene: position ($78,$120,$100), state 0, type $1F
intro_victim_init:
        ; B451 LDA <$31,X
        ldy #49
        lda (rX),y
        ; B454 BMI loc_B473
        bmi loc_B473
        ; B456 ORA #$80 ; b7 of +$31 = placed
        ora #$80
        ; B458 STA <$31,X
        ldy #49
        sta (rX),y
        ; B45B LDD #$0078 ; X
        ldx #$78
        stx z:rB
        lda #$00
        ; B45E STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B460 LDD #$0120 ; depth
        ldx #$20
        stx z:rB
        lda #$01
        ; B463 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B465 LDD #$0100 ; height $100 = the ground
        stz z:rB
        lda #$01
        ; B468 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B46A LDA #$00
        lda #$00
        ; B46C STA <$1B,X
        ldy #27
        sta (rX),y
        ; B46F LDA #$1F ; type $1F: picture set of the woman, also used by the ending
        lda #$1F
        ; B471 STA <<1,X
        ldy #1
        sta (rX),y
loc_B473:
        ; B473 RTS
        rts

; She stands until the man's fist is out (his state 3, step 2), then she is hit
intro_victim_trigger:
        ; B474 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B477 ANDA #$7F
        and #$7F
        ; B479 CMPA #$00 ; only while she stands
        cmp #$00
        ; B47B BNE loc_B497
        bne loc_B497
        ; B47D LDA enemies+$70 ; state of the man (+$1B of record 1), b7 off
        lda a:enemies+$70
        ; B480 ANDA #$7F
        and #$7F
        ; B482 CMPA #$03 ; 3 = punching
        cmp #$03
        ; B484 BNE loc_B497
        bne loc_B497
        ; B486 LDA enemies+$6D ; his step (+$18 of record 1)
        lda a:enemies+$6D
        ; B489 CMPA #$02 ; step 2 = the third picture of the punch
        cmp #$02
        ; B48B BNE loc_B497
        bne loc_B497
        ; B48D LDA #$01 ; state 1 = hit
        lda #$01
        ; B48F STA <$1B,X
        ldy #27
        sta (rX),y
        ; B492 LDA #$99 ; sound $99, her scream
        lda #$99
        ; B494 LBSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
loc_B497:
        ; B497 RTS
        rts

; First frame of a state: clear the timers; speed 8 while carried (state 5), else 0
intro_victim_state_begin:
        ; B498 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B49B BMI loc_B4BC ; b7 = already initialised
        bmi loc_B4BC
        ; B49D ORA #$80
        ora #$80
        ; B49F STA <$1B,X
        ldy #27
        sta (rX),y
        ; B4A2 CLR <$19,X ; timer and step
        ldy #25
        tax
        cla
        sta (rX),y
        sax
        ; B4A5 CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        sax
        ; B4A8 CLR <<$0E,X
        ldy #14
        tax
        cla
        sta (rX),y
        sax
        ; B4AA LDB ,X ; active, motion mode 1
        tax
        lda (rX)
        sta z:rB
        sax
        ; B4AC ANDB #$F0
        tax
        lda z:rB
        and #$F0
        sta z:rB
        sax
        ; B4AE ORB #$81
        tax
        lda z:rB
        ora #$81
        sta z:rB
        sax
        ; B4B0 STB ,X
        tax
        lda z:rB
        sta (rX)
        sax
        ; B4B2 ANDA #$7F ; state number
        and #$7F
        ; B4B4 CMPA #$05
        cmp #$05
        ; B4B6 BNE loc_B4BC
        bne loc_B4BC
        ; B4B8 LDA #$08 ; 8 = 1 pixel per frame, the walking speed of the men
        lda #$08
        ; B4BA STA <<$0E,X
        ldy #14
        sta (rX),y
loc_B4BC:
        ; B4BC RTS
        rts

; Apply direction and speed (b0:4023)
intro_victim_move:
        ; B4BD LBSR far_object_move_fe80
        jsr far_s_object_move
        ; B4C0 RTS
        rts

; State dispatch, then queue the record for drawing
intro_victim_state:
        ; B4C1 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B4C4 ANDA #$7F ; state number without b7
        and #$7F
        ; B4C6 LSLA
        asl a
        ; B4C7 LDY #intro_victim_state_tbl
        ldx #<(intro_victim_state_tbl)
        stx z:rY
        ldx #>(intro_victim_state_tbl)
        stx z:rY+1
        ; B4CB JSR [A,Y]
        tax
        jsr JT_B4CB
        ; B4CD JSR far_draw_list_add ; draw her
        jsr far_s_far_draw_list_add
        ; B4D0 RTS
        rts

; State 0: standing
intro_victim_stand:
        ; B4DD LDA #$08 ; picture 8 = standing
        lda #$08
        ; B4DF STA <<2,X
        ldy #2
        sta (rX),y
        ; B4E1 RTS
        rts

; State 1: pictures 1 (9 frames) and 2 ($15 frames), then state 4
intro_victim_hit:
        ; B4E2 LDA #$01 ; pictures 1 and 2
        lda #$01
        ; B4E4 ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; B4E7 STA <<2,X
        ldy #2
        sta (rX),y
        ; B4E9 INC <$19,X ; time in this picture
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; B4EC LDA #$08 ; limit of the first picture
        lda #$08
        ; B4EE LDB <$18,X ; step 0 or 1
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; B4F1 BEQ loc_B4F5
        beq loc_B4F5
        ; B4F3 LDA #$14 ; limit of the second one
        lda #$14
loc_B4F5:
        ; B4F5 CMPA <$19,X
        ldy #25
        cmp (rX),y
        ; B4F8 BCC loc_B50C ; not above the limit yet: one frame more than the number
        bcs loc_B50C
        ; B4FA CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; B4FD INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; B500 LDA <$18,X ; step
        ldy #24
        lda (rX),y
        ; B503 CMPA #$02 ; both shown
        cmp #$02
        ; B505 BCS loc_B50C
        bcc loc_B50C
        ; B507 LDA #$04 ; state 4: he takes her over the shoulder
        lda #$04
        ; B509 STA <$1B,X
        ldy #27
        sta (rX),y
loc_B50C:
        ; B50C RTS
        rol a
        eor #1
        ror a
        rts

; State 4: picture 3 for $10 frames, then state 5
intro_victim_lift:
        ; B50D LDA #$03 ; picture 3: both figures in one
        lda #$03
        ; B50F STA <<2,X
        ldy #2
        sta (rX),y
        ; B511 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; B514 LDA <$19,X ; frames in this state
        ldy #25
        lda (rX),y
        ; B517 CMPA #$10 ; 16 frames
        cmp #$10
        ; B519 BCS loc_B524
        bcc loc_B524
        ; B51B LDA #$05 ; state 5 = carried off
        lda #$05
        ; B51D STA <$1B,X
        ldy #27
        sta (rX),y
        ; B520 LDA #$40 ; heading $40 = to the right
        lda #$40
        ; B522 STA <<$0D,X
        ldy #13
        sta (rX),y
loc_B524:
        ; B524 RTS
        rol a
        eor #1
        ror a
        rts

; State 5: pictures 4-7, 8 frames each, with a footstep on every second one. The man is part of these pictures and not drawn himself
intro_victim_carried:
        ; B525 LDA #$04 ; picture 4 + step
        lda #$04
        ; B527 ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; B52A STA <<2,X
        ldy #2
        sta (rX),y
        ; B52C INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; B52F LDA <$19,X ; frames in this picture
        ldy #25
        lda (rX),y
        ; B532 CMPA #$08 ; 8 frames per picture
        cmp #$08
        rol a
        eor #1
        ror a
        ; B534 BCS loc_B552
        bcs loc_B552
        ; B536 CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        clc
        ; B539 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; B53C LDA <$18,X ; step
        ldy #24
        lda (rX),y
        ; B53F ANDA #$01 ; steps 1 and 3: a foot touches the ground
        and #$01
        ; B541 BEQ loc_B548
        beq loc_B548
        ; B543 LDA #$92 ; sound $92 = footstep
        lda #$92
        ; B545 LBSR far_sound_play
        jsr sound_play
loc_B548:
        ; B548 LDA <$18,X
        ldy #24
        lda (rX),y
        ; B54B CMPA #$04 ; 4 pictures
        cmp #$04
        rol a
        eor #1
        ror a
        ; B54D BCS loc_B552
        bcs loc_B552
        ; B54F CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        clc
        sax
loc_B552:
        ; B552 RTS
        rts

; The man who punches her, enemy record 1. Skipped in the woman's states 4 and 5, whose pictures show him too.
; States: 2 walks in from the right, 0 stands, 3 punches
intro_attacker:
        ; B553 LDA enemies+$1B ; victim state (+$1B of record 0)
        lda a:enemies+$1B
        ; B556 ANDA #$7F
        and #$7F
        ; B558 CMPA #$04 ; 4 = lifts her
        cmp #$04
        ; B55A BEQ loc_B56F
        beq loc_B56F
        ; B55C CMPA #$05 ; 5 = carries her
        cmp #$05
        ; B55E BEQ loc_B56F
        beq loc_B56F
        ; B560 LDX #enemies+$55 ; record 1
        ldx #<(enemies+$55)
        stx z:rX
        ldx #>(enemies+$55)
        stx z:rX+1
        ; B563 LBSR intro_attacker_init
        jsr intro_attacker_init
        ; B566 LBSR intro_attacker_state_begin
        jsr intro_attacker_state_begin
        ; B569 LBSR intro_attacker_move
        jsr intro_attacker_move
        ; B56C LBSR intro_attacker_state
        jsr intro_attacker_state
loc_B56F:
        ; B56F RTS
        rts

; First frame: position ($A0,$120,$100), type 8, state 2, heading $C0 (to the left)
intro_attacker_init:
        ; B570 LDA <$31,X
        ldy #49
        lda (rX),y
        ; B573 BMI loc_B596
        bmi loc_B596
        ; B575 ORA #$80 ; b7 of +$31 = placed
        ora #$80
        ; B577 STA <$31,X
        ldy #49
        sta (rX),y
        ; B57A LDD #$00A0 ; X
        ldx #$A0
        stx z:rB
        lda #$00
        ; B57D STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B57F LDD #$0120 ; same depth as the woman
        ldx #$20
        stx z:rB
        lda #$01
        ; B582 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B584 LDD #$0100
        stz z:rB
        lda #$01
        ; B587 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B589 LDA #$02 ; state 2 = walks
        lda #$02
        ; B58B STA <$1B,X
        ldy #27
        sta (rX),y
        ; B58E LDA #$08 ; type 8
        lda #$08
        ; B590 STA <<1,X
        ldy #1
        sta (rX),y
        ; B592 LDA #$C0 ; heading $C0 = -X
        lda #$C0
        ; B594 STA <<$0D,X
        ldy #13
        sta (rX),y
loc_B596:
        ; B596 RTS
        rts

; First frame of a state: clear the timers; speed 8 in state 2 (walking), else 0
intro_attacker_state_begin:
        ; B597 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B59A BMI loc_B5BB
        bmi loc_B5BB
        ; B59C ORA #$80 ; mark the state initialised
        ora #$80
        ; B59E STA <$1B,X
        ldy #27
        sta (rX),y
        ; B5A1 CLR <<$0E,X ; stands
        ldy #14
        tax
        cla
        sta (rX),y
        sax
        ; B5A3 CLR <$19,X
        ldy #25
        tax
        cla
        sta (rX),y
        sax
        ; B5A6 CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        sax
        ; B5A9 LDB ,X ; active, motion mode 1
        tax
        lda (rX)
        sta z:rB
        sax
        ; B5AB ANDB #$F0
        tax
        lda z:rB
        and #$F0
        sta z:rB
        sax
        ; B5AD ORB #$81
        tax
        lda z:rB
        ora #$81
        sta z:rB
        sax
        ; B5AF STB ,X
        tax
        lda z:rB
        sta (rX)
        sax
        ; B5B1 ANDA #$7F ; state number
        and #$7F
        ; B5B3 CMPA #$02
        cmp #$02
        ; B5B5 BNE loc_B5BB
        bne loc_B5BB
        ; B5B7 LDA #$08 ; walks: 1 pixel per frame
        lda #$08
        ; B5B9 STA <<$0E,X
        ldy #14
        sta (rX),y
loc_B5BB:
        ; B5BB RTS
        rts

; Apply direction and speed
intro_attacker_move:
        ; B5BC LBSR far_object_move_fe80
        jsr far_s_object_move
        ; B5BF RTS
        rts

; State dispatch, then queue the record for drawing
intro_attacker_state:
        ; B5C0 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B5C3 ANDA #$7F ; state number without b7
        and #$7F
        ; B5C5 LSLA
        asl a
        ; B5C6 LDY #intro_attacker_state_tbl
        ldx #<(intro_attacker_state_tbl)
        stx z:rY
        ldx #>(intro_attacker_state_tbl)
        stx z:rY+1
        ; B5CA JSR [A,Y]
        tax
        jsr JT_B5CA
        ; B5CC JSR far_draw_list_add
        jsr far_s_far_draw_list_add
        ; B5CF RTS
        rts

; State 0: stand for $10 frames, then punch
intro_attacker_wait:
        ; B5DC LDA #$84 ; $84 = pose 4 mirrored, looks to the left
        lda #$84
        ; B5DE STA <<2,X
        ldy #2
        sta (rX),y
        ; B5E0 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; B5E3 LDA <$19,X ; frames in this state
        ldy #25
        lda (rX),y
        ; B5E6 CMPA #$10 ; 16 frames
        cmp #$10
        ; B5E8 BCS loc_B5EF
        bcc loc_B5EF
        ; B5EA LDA #$03 ; state 3 = punch
        lda #$03
        ; B5EC STA <$1B,X
        ldy #27
        sta (rX),y
loc_B5EF:
        ; B5EF RTS
        rol a
        eor #1
        ror a
        rts

; State 2: poses 4-7 mirrored, 8 frames each, until X is $90 pixels or less from the left edge; then state 0
intro_attacker_walk:
        ; B5F0 LDA #$84 ; mirrored pose 4 + step
        lda #$84
        ; B5F2 ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; B5F5 STA <<2,X
        ldy #2
        sta (rX),y
        ; B5F7 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; B5FA LDA <$19,X ; frames in this picture
        ldy #25
        lda (rX),y
        ; B5FD CMPA #$08 ; 8 frames per picture
        cmp #$08
        ; B5FF BCS loc_B61D
        bcc loc_B61D
        ; B601 LDA <$18,X
        ldy #24
        lda (rX),y
        ; B604 ANDA #$01 ; end of steps 0 and 2
        and #$01
        ; B606 BNE loc_B60D
        bne loc_B60D
        ; B608 LDA #$92 ; sound $92 = footstep
        lda #$92
        ; B60A LBSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
loc_B60D:
        ; B60D CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; B610 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; B613 LDA <$18,X ; step
        ldy #24
        lda (rX),y
        ; B616 CMPA #$04 ; 4 pictures
        cmp #$04
        ; B618 BCS loc_B61D
        bcc loc_B61D
        ; B61A CLR <$18,X ; never reached: he has only 16 pixels = 16 frames to walk
        ldy #24
        cla
        sta (rX),y
loc_B61D:
        ; B61D LDD <cam_x ; X of the place where he stops
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; B61F ADDD #$0090
        tax
        clc
        lda z:rB
        adc #$90
        sta z:rB
        txa
        adc #$00
        ; B622 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L820_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L820_:
        ; B625 BCS loc_B62C
        bcc loc_B62C
        ; B627 LDA #$00 ; state 0 = stands
        lda #$00
        ; B629 STA <$1B,X
        ldy #27
        sta (rX),y
loc_B62C:
        ; B62C RTS
        rol a
        eor #1
        ror a
        rts

; State 3: the punch, 3 pictures of 8 frames, then he stands. The woman reacts to step 2
intro_attacker_punch:
        ; B62D LDY #intro_attacker_punch_pose ; pose by step
        ldx #<(intro_attacker_punch_pose)
        stx z:rY
        ldx #>(intro_attacker_punch_pose)
        stx z:rY+1
        ; B631 LDA <$18,X
        ldy #24
        lda (rX),y
        ; B634 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; B636 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; B638 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; B63B LDB <$18,X ; frames by step
        ldy #24
        lda (rX),y
        sta z:rB
        ; B63E LDY #intro_attacker_punch_time
        ldx #<(intro_attacker_punch_time)
        stx z:rY
        ldx #>(intro_attacker_punch_time)
        stx z:rY+1
        ; B642 LDA <$19,X ; frames in this picture
        ldy #25
        lda (rX),y
        ; B645 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        rol a
        eor #1
        ror a
        ; B647 BCS loc_B65B
        bcs loc_B65B
        ; B649 CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; B64C INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; B64F LDA <$18,X ; step
        ldy #24
        lda (rX),y
        ; B652 CMPA #$02 ; the third one: contact
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; B654 BNE loc_B65B
        bne loc_B65B
        ; B656 LDA #$80 ; sound $80 = blow
        lda #$80
        ; B658 LBSR far_sound_play
        jsr sound_play
loc_B65B:
        ; B65B RTS
        rts

; Three followers, enemy records 2-4; B = index 0-2. All registers kept
intro_followers:
        ; B66C PSHS U,Y,X,DP,B,A
        ; B66E CLRB
        stz z:rB
        ; B66F LDX #enemies+$AA ; record 2
        ldx #<(enemies+$AA)
        stx z:rX
        ldx #>(enemies+$AA)
        stx z:rX+1
loc_B672:
        ; B672 LBSR intro_follower_init
        jsr intro_follower_init
        ; B675 LBSR intro_follower_trigger
        jsr intro_follower_trigger
        ; B678 LBSR intro_follower_state_begin
        jsr intro_follower_state_begin
        ; B67B LBSR intro_follower_move
        jsr intro_follower_move
        ; B67E LBSR intro_follower_animate
        jsr intro_follower_animate
        ; B681 LEAX <$55,X ; next record, $55 bytes
        tay
        clc
        lda z:rX
        adc #85
        sta z:rX
        bcc L821_
        inc z:rX+1
L821_:
        tya
        ; B684 INCB
        inc z:rB
        ; B685 CMPB #$03
        ldx z:rB
        cpx #$03
        ; B687 BCS loc_B672
        bcc loc_B672
        ; B689 PULS A,B,DP,X,Y,U,PC
        rts

; First frame: position and type from the table, state 0 (stands)
intro_follower_init:
        ; B68B PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; B68D LDA <$31,X
        ldy #49
        lda (rX),y
        ; B690 BMI loc_B6B9
        bmi loc_B6B9
        ; B692 ORA #$80 ; b7 of +$31 = placed
        ora #$80
        ; B694 STA <$31,X
        ldy #49
        sta (rX),y
        ; B697 LDA <<1,S ; 1,S = saved B = follower index
        tsx
        lda a:$2101+1,x
        ; B699 LSLA  ; * 5 = one table row
        asl a
        ; B69A LSLA
        asl a
        ; B69B ADDA <<1,S
        tsx
        clc
        adc a:$2101+1,x
        ; B69D LDY #intro_follower_tbl
        ldx #<(intro_follower_tbl)
        stx z:rY
        ldx #>(intro_follower_tbl)
        stx z:rY+1
        ; B6A1 LEAY A,Y
        clx
        tay
        bpl L822_
        dex
L822_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; B6A3 LDD ,Y ; X
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B6A5 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B6A7 LDD <<2,Y ; depth
        ldy #3
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; B6A9 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B6AB LDA <<4,Y ; type
        ldy #4
        lda (rY),y
        ; B6AD STA <<1,X
        ldy #1
        sta (rX),y
        ; B6AF LDD #$0100 ; height $100 = the ground
        stz z:rB
        lda #$01
        ; B6B2 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; B6B4 LDA #$00
        lda #$00
        ; B6B6 STA <$1B,X
        ldy #27
        sta (rX),y
loc_B6B9:
        ; B6B9 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; When the carried woman is past the middle of the picture (cam_x + $A0) the followers walk after her; past cam_x + $E0 the garage door may open
intro_follower_trigger:
        ; B6CA PSHS U,Y,X,DP,B,A
        ldx z:rB
        phx
        pha
        ; B6CC LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B6CF ANDA #$7F
        and #$7F
        ; B6D1 CMPA #$02 ; walks already
        cmp #$02
        ; B6D3 BEQ loc_B6E9
        beq loc_B6E9
        ; B6D5 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; B6D7 ADDD #$00A0 ; $A0 = 160 pixels from the left edge
        tax
        clc
        lda z:rB
        adc #$A0
        sta z:rB
        txa
        adc #$00
        ; B6DA CMPD enemies+$04
        cmp a:enemies+$04
        bne L823_
        ldx z:rB
        cpx a:enemies+$04+1
L823_:
        ; B6DE BCC loc_B6FC ; she is not there yet
        bcs loc_B6FC
        ; B6E0 LDA #$40 ; heading $40 = to the right
        lda #$40
        ; B6E2 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; B6E4 LDA #$02 ; state 2 = walks
        lda #$02
        ; B6E6 STA <$1B,X
        ldy #27
        sta (rX),y
loc_B6E9:
        ; B6E9 LDA intro_door_hold ; door released already
        lda a:intro_door_hold
        ; B6EC BEQ loc_B6FC
        beq loc_B6FC
        ; B6EE LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; B6F0 ADDD #$00E0 ; $E0 = 224 pixels
        tax
        clc
        lda z:rB
        adc #$E0
        sta z:rB
        txa
        adc #$00
        ; B6F3 CMPD enemies+$04
        cmp a:enemies+$04
        bne L824_
        ldx z:rB
        cpx a:enemies+$04+1
L824_:
        ; B6F7 BCC loc_B6FC
        bcs loc_B6FC
        ; B6F9 CLR intro_door_hold ; the garage door may open, the players come out
        stz a:intro_door_hold
loc_B6FC:
        ; B6FC PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        rts

; First frame of a state: clear the timers; speed 8 in state 2 (walking), else 0
intro_follower_state_begin:
        ; B6FE PSHS U,Y,X,DP,B,A
        ldx z:rB
        phx
        pha
        ; B700 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B703 BMI loc_B724
        bmi loc_B724
        ; B705 ORA #$80 ; mark the state initialised
        ora #$80
        ; B707 STA <$1B,X
        ldy #27
        sta (rX),y
        ; B70A CLR <<$0E,X ; stands
        ldy #14
        tax
        cla
        sta (rX),y
        sax
        ; B70C CLR <$19,X
        ldy #25
        tax
        cla
        sta (rX),y
        sax
        ; B70F CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        sax
        ; B712 LDB ,X ; active, motion mode 1
        tax
        lda (rX)
        sta z:rB
        sax
        ; B714 ANDB #$F0
        tax
        lda z:rB
        and #$F0
        sta z:rB
        sax
        ; B716 ORB #$81
        tax
        lda z:rB
        ora #$81
        sta z:rB
        sax
        ; B718 STB ,X
        tax
        lda z:rB
        sta (rX)
        sax
        ; B71A ANDA #$7F ; state number
        and #$7F
        ; B71C CMPA #$02
        cmp #$02
        ; B71E BNE loc_B724
        bne loc_B724
        ; B720 LDA #$08 ; walks: 1 pixel per frame
        lda #$08
        ; B722 STA <<$0E,X
        ldy #14
        sta (rX),y
loc_B724:
        ; B724 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        rts

; Apply direction and speed
intro_follower_move:
        ; B726 PSHS U,Y,X,DP,B,A
        ; B728 LBSR far_object_move_fe80
        jsr far_s_object_move
        ; B72B PULS A,B,DP,X,Y,U,PC
        rts

; Pose $84 while standing, poses 4-7 of 8 frames each while walking (state 2); draw
intro_follower_animate:
        ; B72D PSHS U,Y,X,DP,B,A
        pha
        ; B72F LDA #$84 ; $84 = pose 4 mirrored, looks to the left
        lda #$84
        ; B731 STA <<2,X
        ldy #2
        sta (rX),y
        ; B733 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; B736 ANDA #$7F
        and #$7F
        ; B738 CMPA #$02 ; 2 = walks
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; B73A BNE loc_B75D
        bne loc_B75D
        ; B73C LDA #$04 ; pose 4 + step, looks to the right
        lda #$04
        ; B73E ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; B741 STA <<2,X
        ldy #2
        sta (rX),y
        ; B743 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; B746 LDA <$19,X ; frames in this picture
        ldy #25
        lda (rX),y
        ; B749 CMPA #$08 ; 8 frames per picture
        cmp #$08
        rol a
        eor #1
        ror a
        ; B74B BCS loc_B75D
        bcs loc_B75D
        ; B74D CLR <$19,X ; next picture
        ldy #25
        cla
        sta (rX),y
        ; B750 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; B753 LDA <$18,X ; step
        ldy #24
        lda (rX),y
        ; B756 CMPA #$04 ; 4 pictures
        cmp #$04
        rol a
        eor #1
        ror a
        ; B758 BCS loc_B75D
        bcs loc_B75D
        ; B75A CLR <$18,X
        ldy #24
        tax
        cla
        sta (rX),y
        clc
        sax
loc_B75D:
        ; B75D JSR far_draw_list_add ; draw
        jsr far_s_far_draw_list_add
        ; B760 PULS A,B,DP,X,Y,U,PC
        pla
        rts

; When the woman reaches X $110, beyond the right edge: clear enemy records 0-5 and end the scene.
intro_kidnap_end:
        ; B762 LDD enemies+$04
        ldx a:enemies+$04+1
        stx z:rB
        lda a:enemies+$04
        ; B765 CMPD #$0110 ; $110 = 272 pixels, 16 beyond the edge
        cmp #$01
        bne L825_
        ldx z:rB
        cpx #$10
L825_:
        ; B769 BCS loc_B77B
        bcc loc_B77B
        ; B76B LDY #enemies ; 6 records, only 5 are used
        ldx #<(enemies)
        stx z:rY
        ldx #>(enemies)
        stx z:rY+1
loc_B76F:
        ; B76F CLR ,Y+
        cla
        sta (rY)
        inc z:rY
        bne L826_
        inc z:rY+1
L826_:
        ; B771 CMPY #$065C ; enemies + 6 * $55
        ldx z:rY+1
        cpx #$06
        bne L827_
        ldx z:rY
        cpx #$5C
L827_:
        ; B775 BCS loc_B76F
        bcc loc_B76F
        ; B777 LDA #$00 ; palette set 0 = the normal one of mission 0; also the mark that the scene is over
        lda #$00
        ; B779 STA <pal_set_spr
        sta z:pal_set_spr
loc_B77B:
        ; B77B RTS
        rol a
        eor #1
        ror a
        rts
