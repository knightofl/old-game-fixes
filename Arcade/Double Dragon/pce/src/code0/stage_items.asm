; CODE0: translated from the arcade code b5:5705 - b5:5AFD

; Common end of b5:5709
trap_choose_exit:
        ; b5:5705 LEAS <<$0F,S ; exit of the routine below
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
        ; b5:5707 PULS A,B,DP,X,Y,U,PC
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
        rts

; Mission 3, corridor x $15DE-$1757: requests one of the stone blocks that shoot out of the wall. Called once per frame; each player has a throw
; of the dice every 32 frames, the nearest block on his left is taken. In: cur_player (= frame_count b0). Out: trap_req.
; The sense of the dice is reversed: a "yes" of chance_roll means no block. So the chance is 3, 2, 1, 0 in 8 for difficulty 0-3
; (measured: 62 of 175 throws at 0, none of 175 at 3); on the hardest setting no block ever comes. See analysis/bugs/b5a.md.
trap_choose:
        ; b5:5709 PSHS U,Y,X,DP,B,A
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
        ; b5:570B LEAS <<-$0F,S ; ,S number, ,S+2 distance, ,S+7 count, ,S+8 group, ,S+$A pointer to trap_best
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b5:570D LDA <mission ; mission 3 only
        lda z:mission
        ; b5:570F CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5711 BNE trap_choose_exit
        bne trap_choose_exit
        ; b5:5713 LDA <frame_count
        lda z:frame_count
        ; b5:5715 ANDA #$1E ; two frames in 32, one for each player
        and #$1E
        ; b5:5717 BNE trap_choose_exit
        bne trap_choose_exit
        ; b5:5719 LDA #$07 ; limit 7
        lda #$07
        ; b5:571B STA <tmp0
        sta z:tmp0
        ; b5:571D LDA #$04 ; level 4, the difficulty is added
        lda #$04
        ; b5:571F STA <tmp1
        sta z:tmp1
        ; b5:5721 JSR chance_roll
        jsr far_s_chance_roll
        ; b5:5724 TSTA
        tax
        ; b5:5725 BNE trap_choose_exit ; A = $FF: leave. b5:51AF reads the same answer the other way round
        bne trap_choose_exit
        ; b5:5727 LDU #trap_best ; 3 bytes per player
        ldx #<(trap_best)
        stx z:rU
        ldx #>(trap_best)
        stx z:rU+1
        ; b5:572A LDA <cur_player
        lda z:cur_player
        ; b5:572C STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b5:572E LSLA
        asl a
        ; b5:572F ADDA <<1,S
        tsx
        clc
        adc a:$2101+1,x
        ; b5:5731 LEAU A,U
        clx
        tay
        bpl L547_
        dex
L547_:
        clc
        adc z:rU
        sta z:rU
        txa
        adc z:rU+1
        sta z:rU+1
        ; b5:5733 STU <<$0A,S
        tsx
        lda z:rU
        sta a:$2101+11,x
        lda z:rU+1
        sta a:$2101+10,x
        ; b5:5735 LEAU <<3,U ; filled downwards by PSHU
        tay
        clc
        lda z:rU
        adc #3
        sta z:rU
        bcc L548_
        inc z:rU+1
L548_:
        tya
        ; b5:5737 LDA #$FF ; best number and distance = $FF, none
        lda #$FF
        ; b5:5739 LDX #$FFFF
        ldx #$FF
        stx z:rX
        ldx #$FF
        stx z:rX+1
        ; b5:573C PSHU X,A
        tay
        sec
        lda z:rU
        sbc #3
        sta z:rU
        bcs L549_
        dec z:rU+1
L549_:
        tya
        sta z:rT
        ldy #0
        lda z:rT
        sta (rU),y
        ldy #1
        lda z:rX+1
        sta (rU),y
        ldy #2
        lda z:rX
        sta (rU),y
        ; b5:573E LDX #player1 ; record of the player
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b5:5741 TST <cur_player
        ldx z:cur_player
        ; b5:5743 BEQ b5_loc_5748
        beq b5_loc_5748
        ; b5:5745 LEAX <$5E,X
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L550_
        inc z:rX+1
L550_:
        tya
b5_loc_5748:
        ; b5:5748 LDA ,X
        lda (rX)
        ; b5:574A ANDA #$C0 ; active and in play
        and #$C0
        ; b5:574C CMPA #$C0
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:574E BNE trap_choose_exit
        beq *+5
        jmp trap_choose_exit
        ; b5:5750 LDD <<4,X ; x of the player
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5752 CMPD #$1758 ; only for x $15DE-$1757
        cmp #$17
        bne L551_
        ldx z:rB
        cpx #$58
L551_:
        rol a
        eor #1
        ror a
        ; b5:5756 BCC trap_choose_exit
        bcs *+5
        jmp trap_choose_exit
        ; b5:5758 CMPD #$15DE
        cmp #$15
        bne L552_
        ldx z:rB
        cpx #$DE
L552_:
        rol a
        eor #1
        ror a
        ; b5:575C BCS trap_choose_exit
        bcc *+5
        jmp trap_choose_exit
        ; b5:575E CLR <<8,S ; group 0, 1 or 2 by the x of the player
        tsx
        stz a:$2101+8,x
        ; b5:5760 CMPD #$164C ; three groups of traps
        cmp #$16
        bne L553_
        ldx z:rB
        cpx #$4C
L553_:
        ; b5:5764 BCS b5_loc_5770
        bcc b5_loc_5770
        ; b5:5766 INC <<8,S
        tsx
        inc a:$2101+8,x
        ; b5:5768 CMPD #$16C8
        cmp #$16
        bne L554_
        ldx z:rB
        cpx #$C8
L554_:
        ; b5:576C BCS b5_loc_5770
        bcc b5_loc_5770
        ; b5:576E INC <<8,S
        tsx
        inc a:$2101+8,x
b5_loc_5770:
        ; b5:5770 LDA <<8,S ; number of the first block of the group = group * 6
        tsx
        lda a:$2101+8,x
        ; b5:5772 LSLA  ; number of the first trap in the group = group * 6
        asl a
        ; b5:5773 LSLA
        asl a
        ; b5:5774 ADDA <<8,S
        tsx
        clc
        adc a:$2101+8,x
        ; b5:5776 ADDA <<8,S
        tsx
        clc
        adc a:$2101+8,x
        ; b5:5778 STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:577A LDU #trap_group_tbl ; records of the group
        ldx #<(trap_group_tbl)
        stx z:rU
        ldx #>(trap_group_tbl)
        stx z:rU+1
        ; b5:577D LDA <<8,S
        tsx
        lda a:$2101+8,x
        ; b5:577F LSLA
        asl a
        ; b5:5780 LDU A,U
        tay
        lda (rU),y
        sta z:rT
        iny
        lda (rU),y
        sta z:rU
        lda z:rT
        sta z:rU+1
        ; b5:5782 LDA #$06 ; 6 blocks per group
        lda #$06
        ; b5:5784 STA <<7,S
        tsx
        sta a:$2101+7,x
trap_choose_loop:
        ; b5:5786 LDD ,U ; x of the block
        ldy #1
        lda (rU),y
        sta z:rB
        dey
        lda (rU),y
        ; b5:5788 SUBD <<4,X ; x block - x player
        tax
        sec
        lda z:rB
        ldy #5
        sbc (rX),y
        sta z:rB
        txa
        dey
        sbc (rX),y
        ; b5:578A BCC trap_choose_next ; block is right of the player: it moves to the right and would miss him
        bcs trap_choose_next
        ; b5:578C STD <<2,S ; distance = the negative of it
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b5:578E LDD #$0000
        stz z:rB
        lda #$00
        ; b5:5791 SUBD <<2,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+3,x
        sta z:rB
        tya
        sbc a:$2101+2,x
        ; b5:5793 STD <<2,S
        tsx
        sta a:$2101+2,x
        ldy z:rB
        say
        sta a:$2101+3,x
        say
        ; b5:5795 CMPD #$00E0 ; $E0 and more: too far
        cmp #$00
        bne L555_
        ldx z:rB
        cpx #$E0
L555_:
        ; b5:5799 BCC trap_choose_next
        bcs trap_choose_next
        ; b5:579B CLRB  ; no effect
        stz z:rB
        ; b5:579C LDY <<$0A,S ; best so far
        tsx
        ldy a:$2101+11,x
        sty z:rY
        ldy a:$2101+10,x
        sty z:rY+1
        ; b5:579F LDA <<3,S
        tsx
        lda a:$2101+3,x
        ; b5:57A1 CMPA <<1,Y
        ldy #1
        cmp (rY),y
        ; b5:57A3 BEQ b5_loc_57A7
        beq b5_loc_57A7
        ; b5:57A5 BCC trap_choose_next ; not nearer
        bcs trap_choose_next
b5_loc_57A7:
        ; b5:57A7 LDA ,S ; remember number and distance
        tsx
        lda a:$2101+0,x
        ; b5:57A9 STA ,Y
        sta (rY)
        ; b5:57AB LDA <<3,S
        tsx
        lda a:$2101+3,x
        ; b5:57AD STA <<1,Y
        ldy #1
        sta (rY),y
trap_choose_next:
        ; b5:57AF LEAU <<8,U ; next record
        tay
        clc
        lda z:rU
        adc #8
        sta z:rU
        bcc L556_
        inc z:rU+1
L556_:
        tya
        ; b5:57B1 INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:57B3 DEC <<7,S
        tsx
        dec a:$2101+7,x
        ; b5:57B5 BNE trap_choose_loop
        beq *+5
        jmp trap_choose_loop
        ; b5:57B7 LDY #trap_req ; requests of both players
        ldx #<(trap_req)
        stx z:rY
        ldx #>(trap_req)
        stx z:rY+1
        ; b5:57BB LDU <<$0A,S ; what this player found
        tsx
        ldy a:$2101+11,x
        sty z:rU
        ldy a:$2101+10,x
        sty z:rU+1
        ; b5:57BD LDA ,Y
        lda (rY)
        ; b5:57BF STA ,S
        tsx
        sta a:$2101+0,x
        ; b5:57C1 LDA <<1,Y
        ldy #1
        lda (rY),y
        ; b5:57C3 STA <<1,S
        tsx
        sta a:$2101+1,x
        ; b5:57C5 LDA ,U ; the block found
        lda (rU)
        ; b5:57C7 CMPA #$FF ; none
        cmp #$FF
        ; b5:57C9 BEQ trap_choose_exit_2
        beq trap_choose_exit_2
        ; b5:57CB TFR A,B
        sta z:rB
        ; b5:57CD LDA ,S ; player 1 has one requested or running ...
        tsx
        lda a:$2101+0,x
        ; b5:57CF ANDA #$C0
        and #$C0
        ; b5:57D1 BEQ b5_loc_57DD
        beq b5_loc_57DD
        ; b5:57D3 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b5:57D5 ANDA #$1F
        and #$1F
        ; b5:57D7 STA <<3,S
        tsx
        sta a:$2101+3,x
        ; b5:57D9 CMPB <<3,S ; ... and it is this one: not twice
        tsx
        lda z:rB
        cmp a:$2101+3,x
        ; b5:57DB BEQ trap_choose_exit_2
        beq trap_choose_exit_2
b5_loc_57DD:
        ; b5:57DD LDA <<1,S ; the same for player 2
        tsx
        lda a:$2101+1,x
        ; b5:57DF ANDA #$C0
        and #$C0
        ; b5:57E1 BEQ b5_loc_57ED ; player 2 has none
        beq b5_loc_57ED
        ; b5:57E3 LDA <<1,S
        tsx
        lda a:$2101+1,x
        ; b5:57E5 ANDA #$1F
        and #$1F
        ; b5:57E7 STA <<3,S
        tsx
        sta a:$2101+3,x
        ; b5:57E9 CMPB <<3,S
        tsx
        lda z:rB
        cmp a:$2101+3,x
        ; b5:57EB BEQ trap_choose_exit_2
        beq trap_choose_exit_2
b5_loc_57ED:
        ; b5:57ED STB ,S ; B = number of the block
        tsx
        lda z:rB
        sta a:$2101+0,x
        ; b5:57EF LDA <cur_player
        lda z:cur_player
        ; b5:57F1 LDB A,Y ; state of this player's slot
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:57F3 ANDB #$C0 ; this player's slot still busy
        tax
        lda z:rB
        and #$C0
        sta z:rB
        sax
        ; b5:57F5 BNE trap_choose_exit_2
        bne trap_choose_exit_2
        ; b5:57F7 ORB #$80 ; b7 = request, served by b5:5900
        tax
        lda z:rB
        ora #$80
        sta z:rB
        sax
        ; b5:57F9 ORB ,S
        tsx
        tay
        lda z:rB
        ora a:$2101+0,x
        sta z:rB
        say
        ; b5:57FB STB A,Y
        tay
        lda z:rB
        sta (rY),y
trap_choose_exit_2:
        ; b5:57FD LEAS <<$0F,S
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
        ; b5:57FF PULS A,B,DP,X,Y,U,PC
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
        rol a
        eor #1
        ror a
        rts

; Create the scenery items of the mission when they are asked for or the camera comes near. Called once per frame from $838E.
stage_items_update:
        ; b5:5829 LDA <mission
        lda z:mission
        ; b5:582B LSLA
        asl a
        ; b5:582C LDY #stage_items_tbl
        ldx #<(stage_items_tbl)
        stx z:rY
        ldx #>(stage_items_tbl)
        stx z:rY+1
        ; b5:5830 JMP [A,Y]
        tax
        jmp (T_b5_5830,x)

; Mission 1: lift door for enemies, the lift with the boss, animated figure
stage_items_m1:
        ; b5:584A JSR lift_door_spawn
        jsr lift_door_spawn
        ; b5:584D JSR lift_spawn
        jsr lift_spawn
        ; b5:5850 JSR loop_anim_spawn
        jsr loop_anim_spawn
        ; b5:5853 RTS
        rts

; Mission 1, second part (area_no not 0), camera x $680 and up: create the door of the enemy lift once (kind $0D).
lift_door_spawn:
        ; b5:5A44 LDA <mission
        lda z:mission
        ; b5:5A46 CMPA #$01
        cmp #$01
        ; b5:5A48 BNE b5_loc_5A84
        bne b5_loc_5A84
        ; b5:5A4A LDA <area_no ; 0 = first part of the way: not yet
        lda z:area_no
        ; b5:5A4C BEQ b5_loc_5A84
        beq b5_loc_5A84
        ; b5:5A4E LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5A50 CMPD #$0680
        cmp #$06
        bne L560_
        ldx z:rB
        cpx #$80
L560_:
        ; b5:5A54 BCS b5_loc_5A84
        bcc b5_loc_5A84
        ; b5:5A56 LDA item_spawned ; b3 = exists
        lda a:item_spawned
        ; b5:5A59 BITA #$08
        bit #$08
        ; b5:5A5B BNE b5_loc_5A84
        bne b5_loc_5A84
        ; b5:5A5D JSR item_find_free
        jsr far_s_item_find_free
        ; b5:5A60 BCC b5_loc_5A84
        bcc b5_loc_5A84
        ; b5:5A62 CLR <$18,X ; step 0 = closed
        ldy #24
        cla
        sta (rX),y
        ; b5:5A65 LDY #lift_door_item
        ldx #<(lift_door_item)
        stx z:rY
        ldx #>(lift_door_item)
        stx z:rY+1
        ; b5:5A69 JSR item_init
        jsr far_s_item_init
        ; b5:5A6C LDY #lift_door_pose ; this pointer is not used, pose 0 is set directly
        ldx #<(lift_door_pose)
        stx z:rY
        ldx #>(lift_door_pose)
        stx z:rY+1
        ; b5:5A70 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5A73 LDB #$00 ; pose 0
        stz z:rB
        ; b5:5A75 STB <<2,X
        lda z:rB
        ldy #2
        sta (rX),y
        ; b5:5A77 LDB #$04 ; 4 updates
        ldx #$04
        stx z:rB
        ; b5:5A79 STB <$19,X
        lda z:rB
        ldy #25
        sta (rX),y
        ; b5:5A7C LDA item_spawned ; b3 = exists
        lda a:item_spawned
        ; b5:5A7F ORA #$08
        ora #$08
        ; b5:5A81 STA item_spawned
        sta a:item_spawned
b5_loc_5A84:
        ; b5:5A84 RTS
        rts

; Mission 1, second part: create the lift that brings the boss and later takes the players down (kind 1). Once, until b5:5D90 clears lift_flags.
lift_spawn:
        ; b5:5A8D LDA <mission
        lda z:mission
        ; b5:5A8F CMPA #$01
        cmp #$01
        ; b5:5A91 BNE b5_loc_5A9C
        bne b5_loc_5A9C
        ; b5:5A93 LDA <area_no
        lda z:area_no
        ; b5:5A95 BEQ b5_loc_5A9C
        beq b5_loc_5A9C
        ; b5:5A97 LDA lift_flags ; b7 = exists
        lda a:lift_flags
        ; b5:5A9A BPL b5_loc_5A9D
        bpl b5_loc_5A9D
b5_loc_5A9C:
        ; b5:5A9C RTS
        rts
b5_loc_5A9D:
        ; b5:5A9D JSR item_find_free
        jsr far_s_item_find_free
        ; b5:5AA0 BCC b5_loc_5A9C
        bcc b5_loc_5A9C
        ; b5:5AA2 LDA lift_flags
        lda a:lift_flags
        ; b5:5AA5 ORA #$80
        ora #$80
        ; b5:5AA7 STA lift_flags
        sta a:lift_flags
        ; b5:5AAA STX lift_item ; pointer for the walk-out script
        ldx z:rX
        stx a:lift_item+1
        ldx z:rX+1
        stx a:lift_item
        ; b5:5AAD LDY #lift_item_init ; position, type, kind
        ldx #<(lift_item_init)
        stx z:rY
        ldx #>(lift_item_init)
        stx z:rY+1
        ; b5:5AB1 JSR item_init
        jsr far_s_item_init
        ; b5:5AB4 LDA #$00 ; pose 0
        lda #$00
        ; b5:5AB6 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5AB8 CLR <$1B,X ; state 0: waits below
        ldy #27
        cla
        sta (rX),y
        ; b5:5ABB RTS
        rts

; Mission 1, second part, camera x $580 and up: create the moving picture at the belts once (kind 2).
loop_anim_spawn:
        ; b5:5AC4 LDA <mission
        lda z:mission
        ; b5:5AC6 CMPA #$01
        cmp #$01
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:5AC8 BNE b5_loc_5ADB
        bne b5_loc_5ADB
        ; b5:5ACA LDA <area_no
        lda z:area_no
        ; b5:5ACC BEQ b5_loc_5ADB
        beq b5_loc_5ADB
        ; b5:5ACE LDA loop_anim_spawned ; b7 = exists
        lda a:loop_anim_spawned
        ; b5:5AD1 BMI b5_loc_5ADB
        bmi b5_loc_5ADB
        ; b5:5AD3 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5AD5 CMPD #$0580 ; belts not yet near
        cmp #$05
        bne L561_
        ldx z:rB
        cpx #$80
L561_:
        rol a
        eor #1
        ror a
        ; b5:5AD9 BCC b5_loc_5ADC
        bcc b5_loc_5ADC
b5_loc_5ADB:
        ; b5:5ADB RTS
        rts
b5_loc_5ADC:
        ; b5:5ADC JSR item_find_free
        jsr far_s_item_find_free
        ; b5:5ADF BCC b5_loc_5ADB
        bcc b5_loc_5ADB
        ; b5:5AE1 LDA loop_anim_spawned
        lda a:loop_anim_spawned
        ; b5:5AE4 ORA #$80 ; b7 = exists
        ora #$80
        ; b5:5AE6 STA loop_anim_spawned
        sta a:loop_anim_spawned
        ; b5:5AE9 LDY #loop_anim_item
        ldx #<(loop_anim_item)
        stx z:rY
        ldx #>(loop_anim_item)
        stx z:rY+1
        ; b5:5AED JSR item_init ; position, type and kind
        jsr far_s_item_init
        ; b5:5AF0 LDA #$00 ; pose 0
        lda #$00
        ; b5:5AF2 STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5AF4 CLR <$18,X ; step, counter, state
        ldy #24
        tax
        cla
        sta (rX),y
        sax
        ; b5:5AF7 CLR <$19,X
        ldy #25
        tax
        cla
        sta (rX),y
        sax
        ; b5:5AFA CLR <$1B,X
        ldy #27
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b5:5AFD RTS
        rts
