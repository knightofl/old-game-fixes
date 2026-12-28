; CODE5: translated from the arcade code b5:53D6 - b5:559F

; Bring player X back into the picture after a lost life or when he joins. In: X = player, camera. He blinks for 64 frames and cannot be hit.
player_respawn_place:
        ; b5:53D6 JSR hud_draw_lives ; one life less was counted before: draw the numbers
        jsr hud_draw_lives
        ; b5:53D9 LDA ,X ; active, movement by direction and speed; b6 still clear = cannot be hit
        lda (rX)
        ; b5:53DB ORA #$81
        ora #$81
        ; b5:53DD STA ,X
        sta (rX)
        ; b5:53DF LDA #$04 ; state 4 = gets up
        lda #$04
        ; b5:53E1 STA <$1B,X
        ldy #27
        sta (rX),y
        ; b5:53E4 LDA #$40 ; +$2C counts down once per frame at $8B12, then b6 is set
        lda #$40
        ; b5:53E6 STA <$2C,X
        ldy #44
        sta (rX),y
        ; b5:53E9 LDA #$35 ; $35 = full energy
        lda #$35
        ; b5:53EB STA <$1F,X
        ldy #31
        sta (rX),y
        ; b5:53EE CLR <$13,X ; side bits, hit flags, airborne, hold bits: all off
        ldy #19
        cla
        sta (rX),y
        ; b5:53F1 CLR <$14,X
        ldy #20
        cla
        sta (rX),y
        ; b5:53F4 CLR <$15,X
        ldy #21
        cla
        sta (rX),y
        ; b5:53F7 CLR <$16,X
        ldy #22
        cla
        sta (rX),y
        ; b5:53FA LDA <$21,X ; 0 = empty hands, the normal case
        ldy #33
        lda (rX),y
        ; b5:53FD BEQ b5_loc_5414
        beq b5_loc_5414
        ; b5:53FF LDY <$41,X ; not reached in play: falls, hits and holds drop the item before the life is lost. Only b5:53CA or the clock could leave it in the hand
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:5403 LDD #$0000 ; free the item; its counter (item0_n, item3_n, item4_n) is not reduced as b1:60B2 does
        stz z:rB
        lda #$00
        ; b5:5406 STA ,Y
        sta (rY)
        ; b5:5408 STD <$1F,Y ; owner of the item
        ldy #31
        sta (rY),y
        tax
        lda z:rB
        iny
        sta (rY),y
        sax
        ; b5:540B STA <$16,X ; hold bits, item code and pointer of the player
        ldy #22
        sta (rX),y
        ; b5:540E STA <$21,X
        ldy #33
        sta (rX),y
        ; b5:5411 STD <$41,X
        ldy #65
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b5_loc_5414:
        ; b5:5414 LDA #$80 ; b7 = active
        lda #$80
        ; b5:5416 CMPX #$03A2 ; player1
        ldx z:rX+1
        cpx #$03
        bne L510_
        ldx z:rX
        cpx #$A2
L510_:
        ; b5:5419 BEQ b5_loc_5424
        beq b5_loc_5424
        ; b5:541B STA p2_marker ; marker "2P" above the head (b3:752B)
        sta a:p2_marker
        ; b5:541E LDA #$01 ; type = player number
        lda #$01
        ; b5:5420 STA <<1,X
        ldy #1
        sta (rX),y
        ; b5:5422 BRA b5_loc_542B
        bra b5_loc_542B
b5_loc_5424:
        ; b5:5424 STA p1_marker ; marker "1P"
        sta a:p1_marker
        ; b5:5427 LDA #$00
        lda #$00
        ; b5:5429 STA <<1,X
        ldy #1
        sta (rX),y
b5_loc_542B:
        ; b5:542B LDA <mission ; routine by mission
        lda z:mission
        ; b5:542D LSLA
        asl a
        ; b5:542E LDY #player_respawn_tbl
        ldx #<(player_respawn_tbl)
        stx z:rY
        ldx #>(player_respawn_tbl)
        stx z:rY+1
        ; b5:5432 JMP [A,Y]
        tax
        jmp (T_b5_5432,x)

; mission 0: middle of the screen, not past x $440
player_respawn_m0:
        ; b5:543D LDD <cam_x ; Mission 0: middle of the picture, but not past x $440: the street ends there. In: X = player
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:543F ADDD #$0080 ; middle of the picture is cam_x + $80
        tax
        clc
        lda z:rB
        adc #$80
        sta z:rB
        txa
        adc #$00
        ; b5:5442 CMPD #$0400 ; limit: from $400 on ...
        cmp #$04
        bne L511_
        ldx z:rB
        cpx #$00
L511_:
        ; b5:5446 BCS b5_loc_544B
        bcc b5_loc_544B
        ; b5:5448 LDD #$0440 ; ... always $440
        ldx #$40
        stx z:rB
        lda #$04
b5_loc_544B:
        ; b5:544B STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:544D LDD #$0100 ; ground
        stz z:rB
        lda #$01
        ; b5:5450 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5452 LDD #$0120 ; middle of the street
        ldx #$20
        stx z:rB
        lda #$01
        ; b5:5455 STD <<6,X
        ldy #6
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:5457 RTS
        rol a
        eor #1
        ror a
        rts

; Mission 1: depth and height by the position of the camera (the way leads up over containers and stairs). Two places without safe floor are avoided.
player_respawn_m1:
        ; b5:5458 LEAS <<-1,S ; ,S = index
        phx
        ; b5:545A CLR ,S
        tsx
        stz a:$2101+0,x
        ; b5:545C LDD <cam_x ; sections of the way by cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:545E CMPD #$0540
        cmp #$05
        bne L512_
        ldx z:rB
        cpx #$40
L512_:
        ; b5:5462 BCS b5_loc_5490
        bcc b5_loc_5490
        ; b5:5464 INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:5466 CMPD #$05AC ; the containers rise in steps
        cmp #$05
        bne L513_
        ldx z:rB
        cpx #$AC
L513_:
        ; b5:546A BCS b5_loc_5490
        bcc b5_loc_5490
        ; b5:546C INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:546E CMPD #$0609
        cmp #$06
        bne L514_
        ldx z:rB
        cpx #$09
L514_:
        ; b5:5472 BCS b5_loc_5490
        bcc b5_loc_5490
        ; b5:5474 INC ,S ; stairs of the factory
        tsx
        inc a:$2101+0,x
        ; b5:5476 CMPD #$0658
        cmp #$06
        bne L515_
        ldx z:rB
        cpx #$58
L515_:
        ; b5:547A BCS b5_loc_5490
        bcc b5_loc_5490
        ; b5:547C INC ,S ; last step
        tsx
        inc a:$2101+0,x
        ; b5:547E CMPD #$0684
        cmp #$06
        bne L516_
        ldx z:rB
        cpx #$84
L516_:
        ; b5:5482 BCS b5_loc_5490
        bcc b5_loc_5490
        ; b5:5484 INC ,S
        tsx
        inc a:$2101+0,x
        ; b5:5486 LDD <cam_y ; above that the level goes upwards: decide by height
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b5:5488 CMPD #$02F0
        cmp #$02
        bne L517_
        ldx z:rB
        cpx #$F0
L517_:
        ; b5:548C BCS b5_loc_5490
        bcc b5_loc_5490
        ; b5:548E INC ,S ; not reached in play: deaths at the platform happen with cam_y about $25B-$267, below the limit of $2F0
        tsx
        inc a:$2101+0,x
b5_loc_5490:
        ; b5:5490 LDA ,S ; 4 bytes per entry
        tsx
        lda a:$2101+0,x
        ; b5:5492 LSLA
        asl a
        ; b5:5493 LSLA
        asl a
        ; b5:5494 LDY #respawn_m1_yz
        ldx #<(respawn_m1_yz)
        stx z:rY
        ldx #>(respawn_m1_yz)
        stx z:rY+1
        ; b5:5498 LEAY A,Y
        clx
        tay
        bpl L518_
        dex
L518_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:549A LDD <cam_x ; middle of the picture
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:549C ADDD #$0080
        tax
        clc
        lda z:rB
        adc #$80
        sta z:rB
        txa
        adc #$00
        ; b5:549F STD <<4,X ; x of the player
        ldy #4
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:54A1 CMPD #$0705 ; $705-$725: gap ...
        cmp #$07
        bne L519_
        ldx z:rB
        cpx #$05
L519_:
        ; b5:54A5 BCS b5_loc_54BF
        bcc b5_loc_54BF
        ; b5:54A7 CMPD #$0726
        cmp #$07
        bne L520_
        ldx z:rB
        cpx #$26
L520_:
        ; b5:54AB BCC b5_loc_54B4
        bcs b5_loc_54B4
        ; b5:54AD LDD #$0726 ; ... stand right of it
        ldx #$26
        stx z:rB
        lda #$07
        ; b5:54B0 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:54B2 BRA b5_loc_54BF
        bra b5_loc_54BF
b5_loc_54B4:
        ; b5:54B4 CMPD #$0795 ; $795 and up: ...
        cmp #$07
        bne L521_
        ldx z:rB
        cpx #$95
L521_:
        ; b5:54B8 BCS b5_loc_54BF
        bcc b5_loc_54BF
        ; b5:54BA LDD #$0815 ; ... stand on the platform at the lift
        ldx #$15
        stx z:rB
        lda #$08
        ; b5:54BD STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b5_loc_54BF:
        ; b5:54BF LDD ,Y++ ; depth
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L522_
        inc z:rY+1
L522_:
        inc z:rY
        bne L523_
        inc z:rY+1
L523_:
        ; b5:54C1 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:54C3 LDD ,Y ; height
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b5:54C5 STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:54C7 LEAS <<1,S
        plx
        ; b5:54C9 RTS
        rol a
        eor #1
        ror a
        rts

; Mission 2: as mission 1. Two gaps (broken bridges) are avoided and x is limited to $1430, the end of the way.
player_respawn_m2:
        ; b5:54E6 LEAS <<-1,S ; ,S = index
        phx
        ; b5:54E8 CLR ,S
        tsx
        stz a:$2101+0,x
        ; b5:54EA LDD <cam_x ; sections of the way by cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:54EC CMPD #$0DB6
        cmp #$0D
        bne L524_
        ldx z:rB
        cpx #$B6
L524_:
        ; b5:54F0 BCS b5_loc_551A
        bcc b5_loc_551A
        ; b5:54F2 INC ,S ; index 1: forest, second part
        tsx
        inc a:$2101+0,x
        ; b5:54F4 CMPD #$1010
        cmp #$10
        bne L525_
        ldx z:rB
        cpx #$10
L525_:
        ; b5:54F8 BCS b5_loc_551A
        bcc b5_loc_551A
        ; b5:54FA INC ,S ; index 2: path between the rocks
        tsx
        inc a:$2101+0,x
        ; b5:54FC CMPD #$10C5
        cmp #$10
        bne L526_
        ldx z:rB
        cpx #$C5
L526_:
        ; b5:5500 BCS b5_loc_551A
        bcc b5_loc_551A
        ; b5:5502 INC ,S ; index 3: foot of the rock face
        tsx
        inc a:$2101+0,x
        ; b5:5504 CMPD #$1202
        cmp #$12
        bne L527_
        ldx z:rB
        cpx #$02
L527_:
        ; b5:5508 BCS b5_loc_551A
        bcc b5_loc_551A
        ; b5:550A CMPD #$12D2 ; $1202-$12D1: below and on the rock face
        cmp #$12
        bne L528_
        ldx z:rB
        cpx #$D2
L528_:
        ; b5:550E BCC b5_loc_5518
        bcs b5_loc_5518
        ; b5:5510 LDD <cam_y ; camera still low: same entry
        ldx z:cam_y+1
        stx z:rB
        lda z:cam_y
        ; b5:5512 CMPD #$0160
        cmp #$01
        bne L529_
        ldx z:rB
        cpx #$60
L529_:
        ; b5:5516 BCS b5_loc_551A
        bcc b5_loc_551A
b5_loc_5518:
        ; b5:5518 INC ,S ; not reached: needs a lost life on top of the rock face
        tsx
        inc a:$2101+0,x
b5_loc_551A:
        ; b5:551A LDA ,S
        tsx
        lda a:$2101+0,x
        ; b5:551C LSLA
        asl a
        ; b5:551D LSLA
        asl a
        ; b5:551E LDY #respawn_m2_yz
        ldx #<(respawn_m2_yz)
        stx z:rY
        ldx #>(respawn_m2_yz)
        stx z:rY+1
        ; b5:5522 LEAY A,Y
        clx
        tay
        bpl L530_
        dex
L530_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:5524 LDD <cam_x ; middle of the picture
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5526 ADDD #$0080
        tax
        clc
        lda z:rB
        adc #$80
        sta z:rB
        txa
        adc #$00
        ; b5:5529 STD <<4,X ; x of the player
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:552B LDD <cam_x ; first gap is only reached from cam_x $C30 on
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:552D CMPD #$0C30
        cmp #$0C
        bne L531_
        ldx z:rB
        cpx #$30
L531_:
        ; b5:5531 BCS b5_loc_5557
        bcc b5_loc_5557
        ; b5:5533 CMPD #$0C80 ; camera $C30-$C7F ...
        cmp #$0C
        bne L532_
        ldx z:rB
        cpx #$80
L532_:
        ; b5:5537 BCC b5_loc_5540
        bcs b5_loc_5540
        ; b5:5539 LDD #$0CB0 ; ... x $CB0, left of the gap
        ldx #$B0
        stx z:rB
        lda #$0C
        ; b5:553C STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:553E BRA b5_loc_5557
        bra b5_loc_5557
b5_loc_5540:
        ; b5:5540 CMPD #$0CB4 ; camera $C80-$CB3 ...
        cmp #$0C
        bne L533_
        ldx z:rB
        cpx #$B4
L533_:
        ; b5:5544 BCC b5_loc_554D
        bcs b5_loc_554D
        ; b5:5546 LDD #$0D34 ; ... x $D34, right of it
        ldx #$34
        stx z:rB
        lda #$0D
        ; b5:5549 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:554B BRA b5_loc_5557
        bra b5_loc_5557
b5_loc_554D:
        ; b5:554D LDD #$1430 ; not past $1430
        ldx #$30
        stx z:rB
        lda #$14
        ; b5:5550 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L534_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L534_:
        ; b5:5553 BCC b5_loc_5557
        bcs b5_loc_5557
        ; b5:5555 STD <<4,X ; not reached: needs a lost life at the very end of the way, cam_x above $13B0
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
b5_loc_5557:
        ; b5:5557 LDD ,Y++ ; depth
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L535_
        inc z:rY+1
L535_:
        inc z:rY
        bne L536_
        inc z:rY+1
L536_:
        ; b5:5559 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:555B LDD ,Y ; height
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b5:555D STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:555F LEAS <<1,S
        plx
        ; b5:5561 RTS
        rol a
        eor #1
        ror a
        rts

; Mission 3: the walk of statues, then the hall from cam_x $1870 on.
player_respawn_m3:
        ; b5:5576 LEAS <<-1,S ; ,S = index
        phx
        ; b5:5578 CLR ,S
        tsx
        stz a:$2101+0,x
        ; b5:557A LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:557C CMPD #$1870
        cmp #$18
        bne L537_
        ldx z:rB
        cpx #$70
L537_:
        ; b5:5580 BCS b5_loc_5584 ; camera still at the statues
        bcc b5_loc_5584
        ; b5:5582 INC ,S ; 1 = hall with the walls
        tsx
        inc a:$2101+0,x
b5_loc_5584:
        ; b5:5584 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b5:5586 LSLA
        asl a
        ; b5:5587 LSLA
        asl a
        ; b5:5588 LDY #respawn_m3_yz
        ldx #<(respawn_m3_yz)
        stx z:rY
        ldx #>(respawn_m3_yz)
        stx z:rY+1
        ; b5:558C LEAY A,Y
        clx
        tay
        bpl L538_
        dex
L538_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b5:558E LDD <cam_x ; middle of the picture
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5590 ADDD #$0080
        tax
        clc
        lda z:rB
        adc #$80
        sta z:rB
        txa
        adc #$00
        ; b5:5593 STD <<4,X ; x of the player
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5595 LDD ,Y++
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L539_
        inc z:rY+1
L539_:
        inc z:rY
        bne L540_
        inc z:rY+1
L540_:
        ; b5:5597 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b5:5599 LDD ,Y
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b5:559B STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:559D LEAS <<1,S
        plx
        ; b5:559F RTS
        rts
