; CODE4: translated from the arcade code b1:61D5 - b1:6485

; Set up a player for the start scene of the mission. After mission 0 only a player still active.
player_place_start:
        ; b1:61D5 LEAS <<-4,S ; S+0 = x, first used as scratch byte
        phx
        phx
        phx
        phx
        ; b1:61D7 TST <mission ; mission 0: both players start new
        ldx z:mission
        ; b1:61D9 BEQ b1_loc_61DF
        beq b1_loc_61DF
        ; b1:61DB TST ,X ; not in the game any more
        tax
        lda (rX)
        sax
        ; b1:61DD BPL b1_loc_6237
        bmi *+5
        jmp b1_loc_6237
b1_loc_61DF:
        ; b1:61DF LDA #$C1 ; active, in play, movement mode 1
        lda #$C1
        ; b1:61E1 STA ,X
        sta (rX)
        ; b1:61E3 LDA <cur_player ; type 0 or 1 = player number
        lda z:cur_player
        ; b1:61E5 STA <<1,X
        ldy #1
        sta (rX),y
        ; b1:61E7 LDA #$40 ; full energy
        lda #$40
        ; b1:61E9 STA <$1F,X
        ldy #31
        sta (rX),y
        ; b1:61EC CLR <$1B,X ; state 0
        ldy #27
        cla
        sta (rX),y
        ; b1:61EF CLR <$37,X ; normal walking pictures
        ldy #55
        cla
        sta (rX),y
        ; b1:61F2 CLR <<$0E,X ; speed 0
        ldy #14
        cla
        sta (rX),y
        ; b1:61F4 CLR <<3,X ; facing right
        ldy #3
        cla
        sta (rX),y
        ; b1:61F6 CLR <$13,X ; all condition flags off
        ldy #19
        cla
        sta (rX),y
        ; b1:61F9 CLR <$14,X
        ldy #20
        cla
        sta (rX),y
        ; b1:61FC CLR <$15,X
        ldy #21
        cla
        sta (rX),y
        ; b1:61FF CLR <$16,X
        ldy #22
        cla
        sta (rX),y
        ; b1:6202 LDA #$07 ; pose 7 = standing
        lda #$07
        ; b1:6204 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:6206 LDY #start_pos_tbl ; where to start
        ldx #<(start_pos_tbl)
        stx z:rY
        ldx #>(start_pos_tbl)
        stx z:rY+1
        ; b1:620A LDA <mission
        lda z:mission
        ; b1:620C ANDA #$02 ; row 0 for missions 0 and 1, row 1 for 2 and 3
        and #$02
        ; b1:620E STA ,S
        tsx
        sta a:$2101+0,x
        ; b1:6210 LSLA  ; 6 bytes per row
        asl a
        ; b1:6211 ADDA ,S
        tsx
        clc
        adc a:$2101+0,x
        ; b1:6213 LEAY A,Y
        clx
        tay
        bpl L350_
        dex
L350_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b1:6215 LDD ,Y++ ; x
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L351_
        inc z:rY+1
L351_:
        inc z:rY
        bne L352_
        inc z:rY+1
L352_:
        ; b1:6217 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
        ; b1:6219 LDA <mission
        lda z:mission
        ; b1:621B BNE b1_loc_6228 ; only the start of mission 0 is spread; in mission 3 both start at the same place
        bne b1_loc_6228
        ; b1:621D TST <cur_player
        ldx z:cur_player
        ; b1:621F BEQ b1_loc_6228
        beq b1_loc_6228
        ; b1:6221 LDD ,S
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b1:6223 ADDD #$0030 ; mission 0: player 2 stands $30 further right
        tax
        clc
        lda z:rB
        adc #$30
        sta z:rB
        txa
        adc #$00
        ; b1:6226 STD ,S
        tsx
        sta a:$2101+0,x
        ldy z:rB
        say
        sta a:$2101+1,x
        say
b1_loc_6228:
        ; b1:6228 LDD ,S ; x
        tsx
        ldy a:$2101+1,x
        sty z:rB
        lda a:$2101+0,x
        ; b1:622A STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:622C LDD ,Y++ ; y
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L353_
        inc z:rY+1
L353_:
        inc z:rY
        bne L354_
        inc z:rY+1
L354_:
        ; b1:622E STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:6230 LDD ,Y++ ; z
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L355_
        inc z:rY+1
L355_:
        inc z:rY
        bne L356_
        inc z:rY+1
L356_:
        ; b1:6232 STD <<8,X
        ldy #8
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b1:6234 CLR intro_ready ; cleared when a player is placed; b0/b1 = player has reached the end of the walk (set at $B3E7)
        stz a:intro_ready
        ldx #0
        clc
b1_loc_6237:
        ; b1:6237 LEAS <<4,S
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
        ; b1:6239 RTS
        rts

; Mission 0 intro: five objects of type $14 above each other at x $3E, y $140 (garage door).
intro_door_make_panels:
        ; b1:6246 LEAS <<-1,S ; S+0 = panel number, 5 to 1
        phx
        ; b1:6248 LDX #items
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
        ; b1:624B LDA #$05 ; top one first
        lda #$05
        ; b1:624D STA ,S
        tsx
        sta a:$2101+0,x
b1_loc_624F:
        ; b1:624F LDA #$80 ; active, not to be hit
        lda #$80
        ; b1:6251 STA ,X
        sta (rX)
        ; b1:6253 LDA #$14 ; type $14 = door panel
        lda #$14
        ; b1:6255 STA <<1,X
        ldy #1
        sta (rX),y
        ; b1:6257 LDA #$01 ; pose 1 = closed
        lda #$01
        ; b1:6259 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:625B CLR <$1B,X ; state 0
        ldy #27
        cla
        sta (rX),y
        ; b1:625E LDD #$003E ; x of the door
        ldx #$3E
        stx z:rB
        lda #$00
        ; b1:6261 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:6263 LDD #$0140 ; y = back wall
        ldx #$40
        stx z:rB
        lda #$01
        ; b1:6266 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:6268 LDA ,S ; 16 pixels per panel
        tsx
        lda a:$2101+0,x
        ; b1:626A LDB #$10
        ldx #$10
        stx z:rB
        ; b1:626C MUL
        jsr mul8
        ; b1:626D ADDD #$00F0 ; z = $F0 + $10 * number, 5 to 1
        tax
        clc
        lda z:rB
        adc #$F0
        sta z:rB
        txa
        adc #$00
        ; b1:6270 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b1:6272 LDB #$21 ; next item record
        ldx #$21
        stx z:rB
        ; b1:6274 ABX
        php
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L357_
        inc z:rX+1
L357_:
        txa
        plp
        ; b1:6275 DEC ,S
        tsx
        dec a:$2101+0,x
        ; b1:6277 BNE b1_loc_624F
        bne b1_loc_624F
        ; b1:6279 LEAS <<1,S
        plx
        ; b1:627B LDA #$10 ; hold until $B6F9 clears it
        lda #$10
        ; b1:627D STA intro_door_hold
        sta a:intro_door_hold
        tax
        ; b1:6280 RTS
        rts

; Open the pieces one after the other, starting with the last record (lowest z), and update all five.
intro_door_open_step:
        ; b1:6281 LDA intro_door_n
        lda a:intro_door_n
        ; b1:6284 CMPA #$05 ; all gone
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b1:6286 BCC b1_loc_62B7
        bcc b1_loc_62B7
        ; b1:6288 LDA intro_door_hold
        lda a:intro_door_hold
        ; b1:628B LEAS <<-1,S ; S+0 = 4 to 0, number of the panel from the end
        phx
        ; b1:628D LDA #$04
        lda #$04
        ; b1:628F STA ,S
        tsx
        sta a:$2101+0,x
        ; b1:6291 LDY #intro_door_poses ; Y is used by the animation routine
        ldx #<(intro_door_poses)
        stx z:rY
        ldx #>(intro_door_poses)
        stx z:rY+1
        ; b1:6295 LDX #items
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
b1_loc_6298:
        ; b1:6298 LDA ,X ; free record: nothing to draw
        lda (rX)
        ; b1:629A BPL b1_loc_62AE
        bpl b1_loc_62AE
        ; b1:629C LDA intro_door_hold ; still shut: only draw
        lda a:intro_door_hold
        ; b1:629F BNE b1_loc_62AB
        bne b1_loc_62AB
        ; b1:62A1 LDA intro_door_n
        lda a:intro_door_n
        ; b1:62A4 CMPA ,S ; only the panel whose turn it is; record 4 opens first
        tsx
        cmp a:$2101+0,x
        ; b1:62A6 BNE b1_loc_62AB
        bne b1_loc_62AB
        ; b1:62A8 JSR intro_door_piece_anim
        jsr intro_door_piece_anim
b1_loc_62AB:
        ; b1:62AB JSR draw_list_add ; item update
        jsr far_s_draw_list_add
b1_loc_62AE:
        ; b1:62AE LDB #$21 ; next record
        ldx #$21
        stx z:rB
        ; b1:62B0 ABX
        php
        tax
        clc
        lda z:rX
        adc z:rB
        sta z:rX
        bcc L358_
        inc z:rX+1
L358_:
        txa
        plp
        ; b1:62B1 DEC ,S
        tsx
        dec a:$2101+0,x
        ; b1:62B3 BPL b1_loc_6298
        bpl b1_loc_6298
        ; b1:62B5 LEAS <<1,S
        php
        ply
        sty z:rT
        plx
        ldy z:rT
        phy
        plp
b1_loc_62B7:
        ; b1:62B7 RTS
        rts

; Animate one piece: four poses, 4 calls each, then remove it.
intro_door_piece_anim:
        ; b1:62C8 LDA <$1B,X ; b7 = running
        ldy #27
        lda (rX),y
        ; b1:62CB BMI b1_loc_62EE
        bmi b1_loc_62EE
        ; b1:62CD JSR far_state_begin
        jsr far_s_state_begin
        ; b1:62D0 LDA ,Y ; first pose
        lda (rY)
        ; b1:62D2 STA <<2,X
        ldy #2
        sta (rX),y
        ; b1:62D4 LDA #$04 ; 4 calls per pose
        lda #$04
        ; b1:62D6 STA <$19,X
        ldy #25
        sta (rX),y
        ; b1:62D9 LDA intro_door_n
        lda a:intro_door_n
        ; b1:62DC BNE b1_loc_62E5
        bne b1_loc_62E5
        ; b1:62DE LDA #$95 ; sound $95 with the first piece, $94 with the fourth
        lda #$95
        ; b1:62E0 JSR b1_sound_play
        jsr b1_sound_play
        ; b1:62E3 BRA b1_loc_62EE
        bra b1_loc_62EE
b1_loc_62E5:
        ; b1:62E5 CMPA #$03 ; fourth panel
        cmp #$03
        ; b1:62E7 BNE b1_loc_62EE
        bne b1_loc_62EE
        ; b1:62E9 LDA #$94
        lda #$94
        ; b1:62EB JSR b1_sound_play
        rol a
        eor #1
        ror a
        jsr b1_sound_play
b1_loc_62EE:
        ; b1:62EE DEC <$19,X ; this pose goes on
        ldy #25
        tax
        lda (rX),y
        dec a
        sta (rX),y
        sax
        ; b1:62F1 BNE b1_loc_6306
        bne b1_loc_6306
        ; b1:62F3 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b1:62F6 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b1:62F9 CMPA #$04 ; all four shown
        cmp #$04
        ; b1:62FB BCC b1_loc_6307
        bcs b1_loc_6307
        ; b1:62FD LDB A,Y ; next pose
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b1:62FF STB <<2,X
        tax
        lda z:rB
        ldy #2
        sta (rX),y
        sax
        ; b1:6301 LDB #$04
        ldx #$04
        stx z:rB
        ; b1:6303 STB <$19,X
        tax
        lda z:rB
        ldy #25
        sta (rX),y
        sax
b1_loc_6306:
        ; b1:6306 RTS
        rts
b1_loc_6307:
        ; b1:6307 CLR ,X ; panel gone
        tax
        cla
        sta (rX)
        sax
        ; b1:6309 INC intro_door_n ; next one starts
        inc a:intro_door_n
        ; b1:630C RTS
        rts

; In: A = sound code. Send it to the sound CPU; in attract mode only when DIP switch 1 allows sound there (b2).
b1_sound_play:
        ; b1:6477 LDB <in_game
        ldx z:in_game
        stx z:rB
        ; b1:6479 BNE b1_loc_6482 ; a game is running
        bne b1_loc_6482
        ; b1:647B LDB IO_DSW1
        ldx a:io_dsw1
        stx z:rB
        ; b1:647E ANDB #$04
        tax
        lda z:rB
        and #$04
        sta z:rB
        sax
        ; b1:6480 BEQ b1_loc_6485 ; sound off in attract mode
        beq b1_loc_6485
b1_loc_6482:
        ; b1:6482 STA IO_SOUNDLATCH
        jsr snd_cmd
b1_loc_6485:
        ; b1:6485 RTS
        rts
