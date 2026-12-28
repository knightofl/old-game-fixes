; CODE2: translated from the arcade code b5:5F3B - b5:5FF6

; Item kind 9: stone statue that strikes with its spear when a player comes near. Damage $20, knocked down (b0:7BD9).
item_ambusher:
        ; b5:5F3B LDY #item_ambusher_tbl ; state 0 waits, state 1 strikes
        ldx #<(item_ambusher_tbl)
        stx z:rY
        ldx #>(item_ambusher_tbl)
        stx z:rY+1
        ; b5:5F3F LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b5:5F42 ANDA #$01
        and #$01
        ; b5:5F44 LSLA
        asl a
        ; b5:5F45 JMP [A,Y]
        tax
        jmp (T_b5_5F45,x)

; State 0: wait for a player closer than 128 pixels on the side the statue looks to, then strike with a chance of 1 in 16 per call. Depth is not tested.
ambusher_wait:
        ; b5:5F4C LEAS <<-$0F,S ; ,S distance, ,S+2 side of player 1; ,S+3, ,S+5 the same for player 2
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b5:5F4E CLR <<2,S ; side $00 = player is to the left, $80 = to the right
        tsx
        stz a:$2101+2,x
        ; b5:5F50 CLR <<5,S
        tsx
        stz a:$2101+5,x
        ; b5:5F52 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; b5:5F54 CMPD #$163E ; only while the camera is at $163E-$1871
        cmp #$16
        bne L589_
        ldx z:rB
        cpx #$3E
L589_:
        rol a
        eor #1
        ror a
        ; b5:5F58 BCS ambusher_wait_exit
        bcc *+5
        jmp ambusher_wait_exit
        ; b5:5F5A CMPD #$1872
        cmp #$18
        bne L590_
        ldx z:rB
        cpx #$72
L590_:
        rol a
        eor #1
        ror a
        ; b5:5F5E BCC ambusher_wait_exit
        bcs *+5
        jmp ambusher_wait_exit
        ; b5:5F60 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5F62 SUBD p1_x ; x of player 1
        tax
        sec
        lda z:rB
        sbc a:p1_x+1
        sta z:rB
        txa
        sbc a:p1_x
        ; b5:5F65 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        tax
        ; b5:5F67 BPL b5_loc_5F74
        bpl b5_loc_5F74
        ; b5:5F69 LDD #$0000 ; absolute value
        stz z:rB
        lda #$00
        ; b5:5F6C SUBD ,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+1,x
        sta z:rB
        tya
        sbc a:$2101+0,x
        ; b5:5F6E STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b5:5F70 LDA #$80 ; player 1 is to the right
        lda #$80
        ; b5:5F72 STA <<2,S
        tsx
        sta a:$2101+2,x
b5_loc_5F74:
        ; b5:5F74 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b5:5F76 SUBD p2_x ; x of player 2
        tax
        sec
        lda z:rB
        sbc a:p2_x+1
        sta z:rB
        txa
        sbc a:p2_x
        rol a
        eor #1
        ror a
        ; b5:5F79 STD <<3,S
        tsx
        sta a:$2101+3,x
        ldy z:rB
        say
        sta a:$2101+4,x
        say
        tax
        ; b5:5F7B BPL b5_loc_5F88
        bpl b5_loc_5F88
        ; b5:5F7D LDD #$0000
        stz z:rB
        lda #$00
        ; b5:5F80 SUBD <<3,S
        tsx
        tay
        sec
        lda z:rB
        sbc a:$2101+4,x
        sta z:rB
        tya
        sbc a:$2101+3,x
        rol a
        eor #1
        ror a
        ; b5:5F82 STD <<3,S
        tsx
        sta a:$2101+3,x
        ldy z:rB
        say
        sta a:$2101+4,x
        say
        ; b5:5F84 LDA #$80 ; player 2 is to the right
        lda #$80
        ; b5:5F86 STA <<5,S
        tsx
        sta a:$2101+5,x
b5_loc_5F88:
        ; b5:5F88 LDA player1 ; b7 = player 1 active
        lda a:player1
        ; b5:5F8B BPL b5_loc_5F9D
        bpl b5_loc_5F9D
        ; b5:5F8D LDA <<3,X ; facing equal to the side: he is in front of it
        ldy #3
        lda (rX),y
        ; b5:5F8F EORA <<2,S
        tsx
        eor a:$2101+2,x
        ; b5:5F91 BNE b5_loc_5F9D
        bne b5_loc_5F9D
        ; b5:5F93 LDD ,S ; distance across
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b5:5F95 CMPD #$0080
        cmp #$00
        bne L591_
        ldx z:rB
        cpx #$80
L591_:
        rol a
        eor #1
        ror a
        ; b5:5F99 BCC b5_loc_5F9D ; 128 pixels and more: now player 2
        bcc b5_loc_5F9D
        ; b5:5F9B BCS ambusher_roll
        bcs ambusher_roll
b5_loc_5F9D:
        ; b5:5F9D LDA player2 ; b7 = player 2 active
        lda a:player2
        ; b5:5FA0 BPL ambusher_wait_exit
        bpl ambusher_wait_exit
        ; b5:5FA2 LDA <<3,X
        ldy #3
        lda (rX),y
        ; b5:5FA4 EORA <<5,S
        tsx
        eor a:$2101+5,x
        ; b5:5FA6 BNE ambusher_wait_exit
        bne ambusher_wait_exit
        ; b5:5FA8 LDD <<3,S
        tsx
        ldy a:$2101+4,x
        sty z:rB
        lda a:$2101+3,x
        ; b5:5FAA CMPD #$0080
        cmp #$00
        bne L592_
        ldx z:rB
        cpx #$80
L592_:
        rol a
        eor #1
        ror a
        ; b5:5FAE BCC ambusher_wait_exit ; too far
        bcc ambusher_wait_exit
ambusher_roll:
        ; b5:5FB0 JSR random_b5
        jsr random_b5
        ; b5:5FB3 ANDA #$1B ; four bits must be 0
        and #$1B
        ; b5:5FB5 BNE ambusher_wait_exit
        bne ambusher_wait_exit
        ; b5:5FB7 LDA #$01 ; state 1
        lda #$01
        ; b5:5FB9 STA <$1B,X
        ldy #27
        sta (rX),y
ambusher_wait_exit:
        ; b5:5FBC LEAS <<$0F,S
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
        ; b5:5FBE RTS
        rts

; State 1: four pictures of 8 frames, then back to state 0.
ambusher_strike:
        ; b5:5FBF LDY #ambusher_steps
        ldx #<(ambusher_steps)
        stx z:rY
        ldx #>(ambusher_steps)
        stx z:rY+1
        ; b5:5FC3 LDA <$1B,X
        ldy #27
        lda (rX),y
        ; b5:5FC6 BMI b5_loc_5FD6
        bmi b5_loc_5FD6
        ; b5:5FC8 JSR far_state_begin ; first call: timers to 0
        jsr far_s_state_begin
        ; b5:5FCB LDA ,Y+ ; first picture with the facing
        lda (rY)
        inc z:rY
        bne L593_
        inc z:rY+1
L593_:
        ; b5:5FCD ORA <<3,X
        ldy #3
        ora (rX),y
        ; b5:5FCF STA <<2,X
        ldy #2
        sta (rX),y
        ; b5:5FD1 LDA ,Y
        lda (rY)
        ; b5:5FD3 STA <$19,X
        ldy #25
        sta (rX),y
b5_loc_5FD6:
        ; b5:5FD6 DEC <$19,X ; time of the picture
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b5:5FD9 BNE b5_loc_5FF2
        bne b5_loc_5FF2
        ; b5:5FDB INC <$18,X ; next step
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b5:5FDE LDA <$18,X
        ldy #24
        lda (rX),y
        ; b5:5FE1 CMPA #$04
        cmp #$04
        ; b5:5FE3 BCC b5_loc_5FF3 ; all four pictures shown
        bcs b5_loc_5FF3
        ; b5:5FE5 LSLA
        asl a
        ; b5:5FE6 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5FE8 ORB <<3,X ; with the facing
        tax
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        sax
        ; b5:5FEA STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b5:5FEC INCA
        inc a
        ; b5:5FED LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b5:5FEF STB <$19,X ; time in updates
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
b5_loc_5FF2:
        ; b5:5FF2 RTS
        rts
b5_loc_5FF3:
        ; b5:5FF3 CLR <$1B,X ; waits again
        ldy #27
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b5:5FF6 RTS
        rts
