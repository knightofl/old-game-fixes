; CODE5: translated from the arcade code b3:6C22 - b3:761F

; Name entry of a player who is out of the game. Not in the coverage logs, whose players have endless lives; checked with a forced
; end. Called once per frame by player_out ($8723); in a one player game all_players_out ($8863) calls it a second time in the same
; frame, so all times below are halved there. In: X = player. Player status +$4C: b5 = score still to be
; checked (set when he loses his last life, $A35B), b4 = entry in progress; both cleared at the end.
; Player fields used here: +$13 letter code ($21 = A ... $3A = Z, $3B dot, $3C blank), +$14 letters entered, +$15 repeat counter,
; +$16 timeout, +$17 b7 = prompt shown, +$31 rank 0-4, +$47 last direction
name_entry_update:
        ; b3:6C22 LDA <$4C,X ; b5 = this player still has to enter a name
        ldy #76
        lda (rX),y
        ; b3:6C25 ANDA #$20 ; score of this player still to be checked
        and #$20
        ; b3:6C27 BEQ b3_loc_6C66 ; no
        beq b3_loc_6C66
        ; b3:6C29 LDA <$4C,X
        ldy #76
        lda (rX),y
        ; b3:6C2C ANDA #$10
        and #$10
        ; b3:6C2E BNE b3_loc_6C46 ; already on the way
        bne b3_loc_6C46
        ; b3:6C30 LBSR hiscore_insert ; first call: find the rank, make room in the table
        jsr hiscore_insert
        ; b3:6C33 LDA <$31,X ; rank
        ldy #49
        lda (rX),y
        ; b3:6C36 CMPA #$05 ; rank 5: not in the table
        cmp #$05
        rol a
        eor #1
        ror a
        ; b3:6C38 BCS b3_loc_6C46 ; 0-4: in the table
        bcs b3_loc_6C46
b3_loc_6C3A:
        ; b3:6C3A LDA <$4C,X ; finished: clear b5 and b4
        ldy #76
        lda (rX),y
        ; b3:6C3D ANDA #$EF
        and #$EF
        ; b3:6C3F ANDA #$DF ; and b5
        and #$DF
        ; b3:6C41 STA <$4C,X
        ldy #76
        sta (rX),y
        ; b3:6C44 BRA b3_loc_6C66
        bra b3_loc_6C66
b3_loc_6C46:
        ; b3:6C46 LBSR name_entry_prompt ; prompt on the first call only
        jsr name_entry_prompt
        ; b3:6C49 LBSR name_entry_input ; stick and buttons
        jsr name_entry_input
        ; b3:6C4C LBSR name_entry_draw ; letter under the cursor
        jsr name_entry_draw
        ; b3:6C4F LDA <$14,X
        ldy #20
        lda (rX),y
        ; b3:6C52 CMPA #$03 ; three letters
        cmp #$03
        rol a
        eor #1
        ror a
        ; b3:6C54 BCC b3_loc_6C3A ; done
        bcc b3_loc_6C3A
        ; b3:6C56 LDA <frame_count
        lda z:frame_count
        ; b3:6C58 CMPA #$FF ; every 256 frames
        cmp #$FF
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:6C5A BNE b3_loc_6C66 ; frame_count is not started at 0 for the entry, so the first period may be short
        bne b3_loc_6C66
        ; b3:6C5C INC <$16,X ; one period of 256 frames over
        ldy #22
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:6C5F LDA <$16,X
        ldy #22
        lda (rX),y
        ; b3:6C62 CMPA #$05 ; give up after 5 periods
        cmp #$05
        rol a
        eor #1
        ror a
        ; b3:6C64 BCC b3_loc_6C3A ; 5 periods: 1280 frames, about 21 seconds; 3 periods in a one player game
        bcc b3_loc_6C3A
b3_loc_6C66:
        ; b3:6C66 RTS
        rts

; Once per entry (b7 of +$17): first letter A, counters cleared, prompt text 1B (player 1) or 1C (player 2)
name_entry_prompt:
        ; b3:6C67 LDA <$17,X
        ldy #23
        lda (rX),y
        ; b3:6C6A BMI b3_loc_6C8A ; already done
        bmi b3_loc_6C8A
        ; b3:6C6C ORA #$80
        ora #$80
        ; b3:6C6E STA <$17,X ; prompt is shown now
        ldy #23
        sta (rX),y
        ; b3:6C71 LDA #$21 ; letter A
        lda #$21
        ; b3:6C73 STA <$13,X
        ldy #19
        sta (rX),y
        ; b3:6C76 CLR <$14,X ; no letter entered
        ldy #20
        cla
        sta (rX),y
        ; b3:6C79 CLR <$15,X ; repeat counter
        ldy #21
        cla
        sta (rX),y
        ; b3:6C7C CLR <$16,X ; timeout
        ldy #22
        cla
        sta (rX),y
        ; b3:6C7F LDA #$1B
        lda #$1B
        ; b3:6C81 CMPX #$03A2 ; player 1
        ldx z:rX+1
        cpx #$03
        bne L375_
        ldx z:rX
        cpx #$A2
L375_:
        ; b3:6C84 BEQ b3_loc_6C87
        beq b3_loc_6C87
        ; b3:6C86 INCA  ; player 2: text 1C
        inc a
b3_loc_6C87:
        ; b3:6C87 LBSR far_text_print_ffc9 ; prints text A (b5:5FFF)
        rol a
        eor #1
        ror a
        jsr far_text_print_ffc9
b3_loc_6C8A:
        ; b3:6C8A RTS
        rts

; Stick right/left: next/previous letter, one step per 8 calls while it is held; buttons enter or delete. In: X = player
name_entry_input:
        ; b3:6C8B PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b3:6C8D LDA <$14,X
        ldy #20
        lda (rX),y
        ; b3:6C90 CMPA #$03 ; complete
        cmp #$03
        ; b3:6C92 BCC b3_loc_6CDA
        bcs b3_loc_6CDA
        ; b3:6C94 LBSR name_entry_read ; +$40, +$43, +$45 of the player
        rol a
        eor #1
        ror a
        jsr name_entry_read
        ; b3:6C97 LDA <$45,X ; direction 0-8
        ldy #69
        lda (rX),y
        ; b3:6C9A CMPA <$47,X
        ldy #71
        cmp (rX),y
        ; b3:6C9D STA <$47,X
        ldy #71
        sta (rX),y
        tax
        ; b3:6CA0 BEQ b3_loc_6CAC ; the store has set the flags: this tests for stick centred, not for unchanged
        beq b3_loc_6CAC
        ; b3:6CA2 INC <$15,X ; held: count frames
        ldy #21
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:6CA5 LDA <$15,X
        ldy #21
        lda (rX),y
        ; b3:6CA8 CMPA #$08 ; one step per 8 frames
        cmp #$08
        ; b3:6CAA BCS b3_loc_6CCE
        bcc b3_loc_6CCE
b3_loc_6CAC:
        ; b3:6CAC LDA #$00 ; centred, or 8 frames held: do a step
        lda #$00
        ; b3:6CAE STA <$15,X ; counter back to 0
        ldy #21
        sta (rX),y
        ; b3:6CB1 LDB <$47,X
        ldy #71
        lda (rX),y
        sta z:rB
        ; b3:6CB4 LDY #name_entry_step ; +1, -1 or 0 by direction
        ldx #<(name_entry_step)
        stx z:rY
        ldx #>(name_entry_step)
        stx z:rY+1
        ; b3:6CB8 LDA <$13,X
        ldy #19
        lda (rX),y
        ; b3:6CBB ADDA B,Y ; new letter code
        ldy z:rB
        clc
        adc (rY),y
        ; b3:6CBD CMPA #$20 ; below A: wrap to 3C (blank)
        cmp #$20
        ; b3:6CBF BNE b3_loc_6CC5
        bne b3_loc_6CC5
        ; b3:6CC1 LDA #$3C ; blank
        lda #$3C
        ; b3:6CC3 BRA b3_loc_6CCB
        bra b3_loc_6CCB
b3_loc_6CC5:
        ; b3:6CC5 CMPA #$3D ; above the blank: wrap to A
        cmp #$3D
        ; b3:6CC7 BNE b3_loc_6CCB
        bne b3_loc_6CCB
        ; b3:6CC9 LDA #$21 ; A
        lda #$21
b3_loc_6CCB:
        ; b3:6CCB STA <$13,X
        ldy #19
        sta (rX),y
b3_loc_6CCE:
        ; b3:6CCE LDA <$40,X ; new button presses 0-7
        ldy #64
        lda (rX),y
        ; b3:6CD1 ANDA #$07 ; three buttons
        and #$07
        ; b3:6CD3 LSLA  ; jump table by button combination
        asl a
        ; b3:6CD4 LDY #name_entry_buttons
        ldx #<(name_entry_buttons)
        stx z:rY
        ldx #>(name_entry_buttons)
        stx z:rY+1
        ; b3:6CD8 JSR [A,Y]
        tax
        jsr JT_b3_6CD8
b3_loc_6CDA:
        ; b3:6CDA PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Other button combinations: nothing
name_entry_nop:
        ; b3:6CEC RTS
        rts

; Buttons 1 or 3: letter into the table entry of the player, next position, letter back to A
name_entry_enter:
        ; b3:6CED LDA <$31,X ; rank * 6 = offset of the entry
        ldy #49
        lda (rX),y
        ; b3:6CF0 LSLA
        asl a
        ; b3:6CF1 ADDA <$31,X
        clc
        ldy #49
        adc (rX),y
        ; b3:6CF4 LSLA
        asl a
        ; b3:6CF5 LDY #hiscore_names
        ldx #<(hiscore_names)
        stx z:rY
        ldx #>(hiscore_names)
        stx z:rY+1
        ; b3:6CF9 LEAY A,Y ; Y = name in the entry
        clx
        tay
        bpl L376_
        dex
L376_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b3:6CFB LDB <$14,X ; position 0-2
        ldy #20
        lda (rX),y
        sta z:rB
        ; b3:6CFE LDA <$13,X
        ldy #19
        lda (rX),y
        ; b3:6D01 STA B,Y ; letter into the table
        ldy z:rB
        sta (rY),y
        ; b3:6D03 INC <$14,X ; next position
        ldy #20
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:6D06 LDA #$21 ; next one starts with A
        lda #$21
        ; b3:6D08 STA <$13,X
        ldy #19
        sta (rX),y
        ; b3:6D0B RTS
        rts

; Button 2: one position back; does nothing at the first position
name_entry_delete:
        ; b3:6D0C LDA <$14,X ; nothing entered yet
        ldy #20
        lda (rX),y
        ; b3:6D0F BEQ b3_loc_6D48
        beq b3_loc_6D48
        ; b3:6D11 DEC <$14,X ; back
        ldy #20
        lda (rX),y
        dec a
        sta (rX),y
        ; b3:6D14 LDA <$31,X ; rank * 6 = offset of the entry, as at $6CED
        ldy #49
        lda (rX),y
        ; b3:6D17 LSLA
        asl a
        ; b3:6D18 ADDA <$31,X ; rank * 6
        clc
        ldy #49
        adc (rX),y
        ; b3:6D1B LSLA
        asl a
        ; b3:6D1C LDY #hiscore_names
        ldx #<(hiscore_names)
        stx z:rY
        ldx #>(hiscore_names)
        stx z:rY+1
        ; b3:6D20 LEAY A,Y
        clx
        tay
        bpl L377_
        dex
L377_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b3:6D22 LDB <$14,X
        ldy #20
        lda (rX),y
        sta z:rB
        ; b3:6D25 LDA #$3C ; blank
        lda #$3C
        ; b3:6D27 STA ,Y ; writes to the first letter whatever the position is; B holds the position but is not used
        sta (rY)
        ; b3:6D29 LDA #$21 ; cursor letter A again
        lda #$21
        ; b3:6D2B STA <$13,X
        ldy #19
        sta (rX),y
        ; b3:6D2E LDY #fg_vram+$10E ; screen position of the name: player 1
        ldx #<(fg_vram+$10E)
        stx z:rY
        ldx #>(fg_vram+$10E)
        stx z:rY+1
        ; b3:6D32 CMPX #$03A2
        ldx z:rX+1
        cpx #$03
        bne L378_
        ldx z:rX
        cpx #$A2
L378_:
        ; b3:6D35 BEQ b3_loc_6D3B
        beq b3_loc_6D3B
        ; b3:6D37 LDY #fg_vram+$136 ; player 2
        ldx #<(fg_vram+$136)
        stx z:rY
        ldx #>(fg_vram+$136)
        stx z:rY+1
b3_loc_6D3B:
        ; b3:6D3B LDA <$14,X ; the position that was the cursor
        ldy #20
        lda (rX),y
        ; b3:6D3E INCA
        inc a
        ; b3:6D3F LSLA
        asl a
        ; b3:6D40 LEAY A,Y
        clx
        tay
        bpl L379_
        dex
L379_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b3:6D42 LDA #$00 ; erases the letter on the right
        lda #$00
        ; b3:6D44 STA ,Y ; empty tile
        sta (rY)
        ; b3:6D46 STA <<1,Y
        ldy #1
        sta (rY),y
b3_loc_6D48:
        ; b3:6D48 RTS
        rts

; Shows the current letter at the cursor, row 4 of the text layer: player 1 column 7, player 2 column 27
name_entry_draw:
        ; b3:6D59 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        ; b3:6D5B LDA <$14,X
        ldy #20
        lda (rX),y
        ; b3:6D5E CMPA #$03 ; complete: no cursor
        cmp #$03
        ; b3:6D60 BCC b3_loc_6D7E
        bcs b3_loc_6D7E
        ; b3:6D62 LDY #fg_vram+$10E
        ldx #<(fg_vram+$10E)
        stx z:rY
        ldx #>(fg_vram+$10E)
        stx z:rY+1
        ; b3:6D66 CMPX #$03A2 ; player 1
        ldx z:rX+1
        cpx #$03
        bne L380_
        ldx z:rX
        cpx #$A2
L380_:
        ; b3:6D69 BEQ b3_loc_6D6F
        beq b3_loc_6D6F
        ; b3:6D6B LDY #fg_vram+$136
        ldx #<(fg_vram+$136)
        stx z:rY
        ldx #>(fg_vram+$136)
        stx z:rY+1
b3_loc_6D6F:
        ; b3:6D6F LDB <$14,X ; 2 bytes per tile
        ldy #20
        lda (rX),y
        sta z:rB
        ; b3:6D72 LSLB
        asl z:rB
        ; b3:6D73 LEAY B,Y
        lda z:rB
        clx
        tay
        bpl L381_
        dex
L381_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b3:6D75 LDA #$80 ; colour 4
        lda #$80
        ; b3:6D77 STA ,Y+
        sta (rY)
        inc z:rY
        bne L382_
        inc z:rY+1
L382_:
        ; b3:6D79 LDA <$13,X ; the letter code is the tile number
        ldy #19
        lda (rX),y
        ; b3:6D7C STA ,Y
        sta (rY)
b3_loc_6D7E:
        ; b3:6D7E PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Finds the rank of the player (+$31) and moves the lower entries down; rank 5 = not good enough. In: X = player.
; A score equal to an entry comes behind it. The new entry has a blank name.
hiscore_insert:
        ; b3:6D80 PSHS U,Y,X,DP,B,A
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
        ; b3:6D82 LDA <$4C,X ; b4: entry in progress
        ldy #76
        lda (rX),y
        ; b3:6D85 ORA #$10
        ora #$10
        ; b3:6D87 STA <$4C,X
        ldy #76
        sta (rX),y
        ; b3:6D8A CLR <$17,X ; no prompt yet
        ldy #23
        cla
        sta (rX),y
        ; b3:6D8D CLR <$31,X ; start with the best entry
        ldy #49
        cla
        sta (rX),y
b3_loc_6D90:
        ; b3:6D90 LDA <$31,X ; rank * 6 bytes
        ldy #49
        lda (rX),y
        ; b3:6D93 LSLA
        asl a
        ; b3:6D94 ADDA <$31,X
        clc
        ldy #49
        adc (rX),y
        ; b3:6D97 LSLA
        asl a
        ; b3:6D98 LDY #hiscore_tbl
        ldx #<(hiscore_tbl)
        stx z:rY
        ldx #>(hiscore_tbl)
        stx z:rY+1
        ; b3:6D9C LEAY A,Y
        clx
        tay
        bpl L383_
        dex
L383_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b3:6D9E LDB <<2,Y ; entry less score, 3 bytes BCD, low byte first
        ldy #2
        lda (rY),y
        sta z:rB
        ; b3:6DA0 SUBB <$4B,X ; score of the player: +$49 high byte ... +$4B low byte
        lda z:rB
        sec
        ldy #75
        sbc (rX),y
        sta z:rB
        ; b3:6DA3 LDB <<1,Y
        ldy #1
        lda (rY),y
        sta z:rB
        ; b3:6DA5 SBCB <$4A,X
        lda z:rB
        ldy #74
        sbc (rX),y
        sta z:rB
        ; b3:6DA8 LDB ,Y ; high byte
        lda (rY)
        sta z:rB
        ; b3:6DAA SBCB <$49,X
        lda z:rB
        ldy #73
        sbc (rX),y
        sta z:rB
        ; b3:6DAD BCS b3_loc_6DBB ; score is higher than this entry
        bcc b3_loc_6DBB
        ; b3:6DAF INC <$31,X ; next entry
        ldy #49
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:6DB2 LDA <$31,X
        ldy #49
        lda (rX),y
        ; b3:6DB5 CMPA #$05
        cmp #$05
        ; b3:6DB7 BCS b3_loc_6D90
        bcc b3_loc_6D90
        ; b3:6DB9 BRA b3_loc_6E0B ; not in the table
        jmp b3_loc_6E0B
b3_loc_6DBB:
        ; b3:6DBB LEAU <$49,X ; score of the player
        clc
        lda z:rX
        adc #<(73)
        sta z:rU
        lda z:rX+1
        adc #>(73)
        sta z:rU+1
        ; b3:6DBE LDY #$0000 ; new entry built in tmp0-tmp5: score and a blank name
        stz z:rY
        stz z:rY+1
        ; b3:6DC2 LDA #$02 ; 3 bytes
        lda #$02
b3_loc_6DC4:
        ; b3:6DC4 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b3:6DC6 STB A,Y
        tay
        tax
        lda z:rB
        sta (rY),y
        sax
        ; b3:6DC8 DECA
        dec a
        ; b3:6DC9 BPL b3_loc_6DC4
        bpl b3_loc_6DC4
        ; b3:6DCB LDB #$02
        ldx #$02
        stx z:rB
        ; b3:6DCD LDY #$0003 ; behind it the name
        ldx #$03
        stx z:rY
        stz z:rY+1
        ; b3:6DD1 LDA #$3C ; blank
        lda #$3C
b3_loc_6DD3:
        ; b3:6DD3 STA B,Y ; three blanks
        ldy z:rB
        sta (rY),y
        ; b3:6DD5 DECB
        dec z:rB
        ; b3:6DD6 BPL b3_loc_6DD3
        bpl b3_loc_6DD3
        ; b3:6DD8 LDA <$31,X ; swap it with every entry from the rank down
        ldy #49
        lda (rX),y
        ; b3:6DDB STA <tmp15
        sta z:tmp15
b3_loc_6DDD:
        ; b3:6DDD LDA <tmp15 ; entry number * 6
        lda z:tmp15
        ; b3:6DDF LSLA
        asl a
        ; b3:6DE0 ADDA <tmp15
        clc
        adc z:tmp15
        ; b3:6DE2 LSLA
        asl a
        ; b3:6DE3 LDY #hiscore_tbl
        ldx #<(hiscore_tbl)
        stx z:rY
        ldx #>(hiscore_tbl)
        stx z:rY+1
        ; b3:6DE7 LEAY A,Y
        clx
        tay
        bpl L384_
        dex
L384_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b3:6DE9 LDU #$0000 ; tmp0
        stz z:rU
        stz z:rU+1
        ; b3:6DEC CLRA
        cla
b3_loc_6DED:
        ; b3:6DED LDB A,Y ; old entry to the stack, new one into the table
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; b3:6DEF PSHS B
        ldx z:rB
        phx
        ; b3:6DF1 LDB A,U
        tay
        tax
        lda (rU),y
        sta z:rB
        sax
        ; b3:6DF3 STB A,Y
        tay
        tax
        lda z:rB
        sta (rY),y
        sax
        ; b3:6DF5 INCA
        inc a
        ; b3:6DF6 CMPA #$06 ; 6 bytes
        cmp #$06
        ; b3:6DF8 BCS b3_loc_6DED
        bcc b3_loc_6DED
        ; b3:6DFA LDA #$05 ; the old entry becomes the one to insert at the next place
        lda #$05
b3_loc_6DFC:
        ; b3:6DFC PULS B
        plx
        stx z:rB
        ; b3:6DFE STB A,U
        tay
        tax
        lda z:rB
        sta (rU),y
        sax
        ; b3:6E00 DECA
        dec a
        ; b3:6E01 BPL b3_loc_6DFC
        bpl b3_loc_6DFC
        ; b3:6E03 INC <tmp15 ; next lower entry
        inc z:tmp15
        ; b3:6E05 LDA <tmp15
        lda z:tmp15
        ; b3:6E07 CMPA #$05 ; the fifth one drops out
        cmp #$05
        ; b3:6E09 BCS b3_loc_6DDD
        bcc b3_loc_6DDD
b3_loc_6E0B:
        ; b3:6E0B PULS A,B,DP,X,Y,U,PC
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

; Reads the stick and buttons of cur_player into the player record: +$43 buttons held, +$44 the same for the next call,
; +$40 newly pressed (b0-b2), +$45 direction 0-8 (1 = up, clockwise)
name_entry_read:
        ; b3:6E0D PSHS U,Y,X,DP,B,A
        pha
        ; b3:6E0F LBSR far_input_read_ffd3 ; b0:4000
        jsr far_input_read_ffd3
        ; b3:6E12 TFR A,B ; b6-b4 = buttons 3-1
        sta z:rB
        ; b3:6E14 ANDA #$70 ; $70: only the buttons
        and #$70
        ; b3:6E16 STA <$43,X
        ldy #67
        sta (rX),y
        ; b3:6E19 STA ,S ; 0,S = buttons
        tsx
        sta a:$2101+0,x
        ; b3:6E1B EORA <$44,X ; buttons pressed since the last call
        ldy #68
        eor (rX),y
        ; b3:6E1E ANDA ,S ; changed and down now
        tsx
        and a:$2101+0,x
        ; b3:6E20 LSRA  ; to b2-b0
        lsr a
        ; b3:6E21 LSRA
        lsr a
        ; b3:6E22 LSRA
        lsr a
        ; b3:6E23 LSRA
        lsr a
        ; b3:6E24 STA <$40,X
        ldy #64
        sta (rX),y
        ; b3:6E27 LDA ,S ; remember for the next call
        tsx
        lda a:$2101+0,x
        ; b3:6E29 STA <$44,X
        ldy #68
        sta (rX),y
        ; b3:6E2C ANDB #$0F ; b3-b0 = stick
        lda z:rB
        and #$0F
        sta z:rB
        ; b3:6E2E LDY #stick_dir_tbl
        ldx #<(stick_dir_tbl)
        stx z:rY
        ldx #>(stick_dir_tbl)
        stx z:rY+1
        ; b3:6E32 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; b3:6E34 STA <$45,X ; direction
        ldy #69
        sta (rX),y
        ; b3:6E37 PULS A,B,DP,X,Y,U,PC
        pla
        rts

; High score page of the attract mode: draws it and waits; the caller clears the screen
hiscore_show:
        ; b3:6E49 LBSR hiscore_draw
        jsr hiscore_draw
        ; b3:6E4C LBSR hiscore_scores ; scores as numbers
        jsr hiscore_scores
        ; b3:6E4F LDA #$FF
        lda #$FF
        ; b3:6E51 LBSR far_delay_frames ; shows the screen for $FF + $40 frames
        jsr delay_frames
        ; b3:6E54 LDA #$40
        lda #$40
        ; b3:6E56 LBSR far_delay_frames
        jsr delay_frames
        ; b3:6E59 RTS
        rts

; Names of the five entries, the title and the ranks 1-5 in letters of 2 x 2 tiles.
; Locals: 0,S = letter in the name, 1,S = entry; X = screen address, U = name
hiscore_draw:
        ; b3:6E5A PSHS U,Y,X,DP,B,A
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
        ; b3:6E5C LEAS <<-$0F,S ; 15 bytes, two are used
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b3:6E5E LDU #hiscore_names
        ldx #<(hiscore_names)
        stx z:rU
        ldx #>(hiscore_names)
        stx z:rU+1
        ; b3:6E61 CLR ,S ; letter 0
        tsx
        stz a:$2101+0,x
        ; b3:6E63 CLR <<1,S ; entry 0
        tsx
        stz a:$2101+1,x
        ; b3:6E65 LDX #fg_vram+$294 ; screen position of the first name
        ldx #<(fg_vram+$294)
        stx z:rX
        ldx #>(fg_vram+$294)
        stx z:rX+1
b3_loc_6E68:
        ; b3:6E68 LDA ,S ; letter number
        tsx
        lda a:$2101+0,x
        ; b3:6E6A LDB A,U
        tay
        lda (rU),y
        sta z:rB
        ; b3:6E6C SUBB #$21 ; code $21 = A becomes letter 0
        lda z:rB
        sec
        sbc #$21
        sta z:rB
        ; b3:6E6E LBSR big_letter_draw
        jsr big_letter_draw
        ; b3:6E71 LEAX <<4,X ; 2 tiles to the right
        tay
        clc
        lda z:rX
        adc #4
        sta z:rX
        bcc L385_
        inc z:rX+1
L385_:
        tya
        ; b3:6E73 INC ,S
        tsx
        inc a:$2101+0,x
        ; b3:6E75 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b3:6E77 CMPA #$03 ; 3 letters
        cmp #$03
        ; b3:6E79 BCS b3_loc_6E68
        bcc b3_loc_6E68
        ; b3:6E7B LEAX >$F4,X ; next entry 4 rows lower
        tay
        clc
        lda z:rX
        adc #244
        sta z:rX
        bcc L386_
        inc z:rX+1
L386_:
        tya
        ; b3:6E7F LEAU <<6,U ; next entry of the table
        tay
        clc
        lda z:rU
        adc #6
        sta z:rU
        bcc L387_
        inc z:rU+1
L387_:
        tya
        ; b3:6E81 CLR ,S
        tsx
        stz a:$2101+0,x
        ; b3:6E83 INC <<1,S
        tsx
        inc a:$2101+1,x
        ; b3:6E85 LDA <<1,S
        tsx
        lda a:$2101+1,x
        ; b3:6E87 CMPA #$05 ; 5 entries
        cmp #$05
        ; b3:6E89 BCS b3_loc_6E68
        bcc b3_loc_6E68
        ; b3:6E8B CLR ,S
        tsx
        stz a:$2101+0,x
        ; b3:6E8D LDX #fg_vram+$10E ; row 4, column 7
        ldx #<(fg_vram+$10E)
        stx z:rX
        ldx #>(fg_vram+$10E)
        stx z:rX+1
        ; b3:6E90 LDY #hiscore_title
        ldx #<(hiscore_title)
        stx z:rY
        ldx #>(hiscore_title)
        stx z:rY+1
b3_loc_6E94:
        ; b3:6E94 LDA ,S ; "BEST SCORE"
        tsx
        lda a:$2101+0,x
        ; b3:6E96 LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; b3:6E98 SUBB #$21
        lda z:rB
        sec
        sbc #$21
        sta z:rB
        ; b3:6E9A LBSR big_letter_draw
        jsr big_letter_draw
        ; b3:6E9D LEAX <<4,X ; 2 tiles to the right
        tay
        clc
        lda z:rX
        adc #4
        sta z:rX
        bcc L388_
        inc z:rX+1
L388_:
        tya
        ; b3:6E9F INC ,S
        tsx
        inc a:$2101+0,x
        ; b3:6EA1 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b3:6EA3 CMPA #$0A ; 10 letters
        cmp #$0A
        ; b3:6EA5 BCS b3_loc_6E94
        bcc b3_loc_6E94
        ; b3:6EA7 CLR ,S
        tsx
        stz a:$2101+0,x
        ; b3:6EA9 LDX #fg_vram+$28C ; row 10, column 6: ranks
        ldx #<(fg_vram+$28C)
        stx z:rX
        ldx #>(fg_vram+$28C)
        stx z:rX+1
b3_loc_6EAC:
        ; b3:6EAC LDB #$3D ; 3D = digit 1
        ldx #$3D
        stx z:rB
        ; b3:6EAE ADDB ,S
        tsx
        lda z:rB
        clc
        adc a:$2101+0,x
        sta z:rB
        ; b3:6EB0 SUBB #$21
        lda z:rB
        sec
        sbc #$21
        sta z:rB
        ; b3:6EB2 LBSR big_letter_draw
        jsr big_letter_draw
        ; b3:6EB5 LEAX >$100,X ; 4 rows lower
        tay
        clc
        lda z:rX
        adc #<(256)
        sta z:rX
        lda z:rX+1
        adc #>(256)
        sta z:rX+1
        tya
        ; b3:6EB9 INC ,S
        tsx
        inc a:$2101+0,x
        ; b3:6EBB LDA ,S
        tsx
        lda a:$2101+0,x
        ; b3:6EBD CMPA #$05 ; 5 ranks
        cmp #$05
        ; b3:6EBF BCS b3_loc_6EAC
        bcc b3_loc_6EAC
        ; b3:6EC1 LEAS <<$0F,S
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
        ; b3:6EC3 PULS A,B,DP,X,Y,U,PC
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

; Letter B (0 = A, table order below) in 2 x 2 tiles at X, colour set 3, tile numbers $300 + table byte
big_letter_draw:
        ; b3:6ECF PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; b3:6ED1 LDY #big_letter_tiles
        ldx #<(big_letter_tiles)
        stx z:rY
        ldx #>(big_letter_tiles)
        stx z:rY+1
        ; b3:6ED5 LSLB  ; 4 tiles per letter
        asl z:rB
        ; b3:6ED6 LSLB
        asl z:rB
        ; b3:6ED7 CLRA
        cla
        ; b3:6ED8 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; b3:6EDA LDA #$63 ; attribute: colour 3, tile number bits 8-9 = 3
        lda #$63
        ; b3:6EDC STA ,X ; the same attribute for the 4 tiles
        sta (rX)
        ; b3:6EDE STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:6EE0 STA <$40,X ; row below
        ldy #64
        sta (rX),y
        ; b3:6EE3 STA <$42,X
        ldy #66
        sta (rX),y
        ; b3:6EE6 LDA ,Y+ ; top left
        lda (rY)
        inc z:rY
        bne L389_
        inc z:rY+1
L389_:
        ; b3:6EE8 STA <<1,X
        ldy #1
        sta (rX),y
        ; b3:6EEA LDA ,Y+ ; top right
        lda (rY)
        inc z:rY
        bne L390_
        inc z:rY+1
L390_:
        ; b3:6EEC STA <<3,X
        ldy #3
        sta (rX),y
        ; b3:6EEE LDA ,Y+ ; bottom left
        lda (rY)
        inc z:rY
        bne L391_
        inc z:rY+1
L391_:
        ; b3:6EF0 STA <$41,X
        ldy #65
        sta (rX),y
        ; b3:6EF3 LDA ,Y ; bottom right
        lda (rY)
        ; b3:6EF5 STA <$43,X
        ldy #67
        sta (rX),y
        ; b3:6EF8 PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Prints the number fields 09-0D (b5:6447), the five scores
hiscore_scores:
        ; b3:6F7E PSHS U,Y,X,DP,B,A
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
        ; b3:6F80 LDA #$09
        lda #$09
b3_loc_6F82:
        ; b3:6F82 LBSR far_print_number ; score of the entry A - 9
        jsr far_s_far_print_number
        ; b3:6F85 INCA
        inc a
        ; b3:6F86 CMPA #$0E
        cmp #$0E
        rol a
        eor #1
        ror a
        ; b3:6F88 BCS b3_loc_6F82
        bcs b3_loc_6F82
        ; b3:6F8A PULS A,B,DP,X,Y,U,PC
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

; Copies the default table to RAM and sets the best score shown at the top to 20000
hiscore_init:
        ; b3:6F8C LDB #$3C ; copies 61 bytes, twice the size of the table: the rest is code from $6FBF on and lands in $0E91-$0EAF
        ldx #$3C
        stx z:rB
        ; b3:6F8E LDX #hiscore_default ; from the ROM table to $0E73
        ldx #<(hiscore_default)
        stx z:rX
        ldx #>(hiscore_default)
        stx z:rX+1
        ; b3:6F91 LDY #hiscore_tbl
        ldx #<(hiscore_tbl)
        stx z:rY
        ldx #>(hiscore_tbl)
        stx z:rY+1
b3_loc_6F95:
        ; b3:6F95 LDA B,X
        ldy z:rB
        lda (rX),y
        ; b3:6F97 STA B,Y
        ldy z:rB
        sta (rY),y
        ; b3:6F99 DECB
        dec z:rB
        ; b3:6F9A BPL b3_loc_6F95
        bpl b3_loc_6F95
        ; b3:6F9C LDA #$02 ; high byte of the BCD score 020000
        lda #$02
        ; b3:6F9E STA <hiscore
        sta z:hiscore
        ; b3:6FA0 RTS
        rts

; New bullet (item of kind $0F) in the first free item record, with its muzzle flash. All 16 records in use: no bullet.
; In: tmp0 X, tmp2 Y, tmp4 Z, tmp6 movement angle ($40 = right, $C0 = left). Only caller: machine gun of enemy type 2, b5:77A5
bullet_spawn:
        ; b3:6FBF PSHS U,Y,X,DP,B,A
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; b3:6FC1 LDB #$0F ; 16 item records
        ldx #$0F
        stx z:rB
        ; b3:6FC3 LDX #items
        ldx #<(items)
        stx z:rX
        ldx #>(items)
        stx z:rX+1
b3_loc_6FC6:
        ; b3:6FC6 LDA ,X
        lda (rX)
        ; b3:6FC8 LBMI b3_loc_7004 ; b7 = slot in use
        bmi b3_loc_7004
        ; b3:6FCC LDA #$81 ; active, movement mode 1: angle and speed
        lda #$81
        ; b3:6FCE STA ,X
        sta (rX)
        ; b3:6FD0 LDA #$0F ; item kind
        lda #$0F
        ; b3:6FD2 STA <$17,X
        ldy #23
        sta (rX),y
        ; b3:6FD5 LDD <tmp0 ; position of the muzzle
        ldx z:tmp0+1
        stx z:rB
        lda z:tmp0
        ; b3:6FD7 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:6FD9 LDD <tmp2
        ldx z:tmp2+1
        stx z:rB
        lda z:tmp2
        ; b3:6FDB STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:6FDD LDD <tmp4
        ldx z:tmp4+1
        stx z:rB
        lda z:tmp4
        ; b3:6FDF STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:6FE1 LDA <tmp6 ; angle
        lda z:tmp6
        ; b3:6FE3 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b3:6FE5 SUBA #$40 ; facing 00 right, 80 left
        sec
        sbc #$40
        ; b3:6FE7 STA <<3,X
        ldy #3
        sta (rX),y
        ; b3:6FE9 LDA #$30 ; speed $30, 3 times that of a walking enemy ($10, b1:4AA9)
        lda #$30
        ; b3:6FEB STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b3:6FED CLR <$31,X ; state: 0 = flies
        ldy #49
        cla
        sta (rX),y
        ; b3:6FF0 CLR <$19,X ; frame counter and picture step
        ldy #25
        cla
        sta (rX),y
        ; b3:6FF3 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        clc
        ; b3:6FF6 LDA #$20 ; object type 20
        lda #$20
        ; b3:6FF8 STA <<1,X
        ldy #1
        sta (rX),y
        ; b3:6FFA LDA #$02
        lda #$02
        ; b3:6FFC STA <$1B,X ; state 2, not used by the bullet code
        ldy #27
        sta (rX),y
        ; b3:6FFF LBSR muzzle_flash_start
        jsr muzzle_flash_start
        ; b3:7002 BRA b3_loc_700A
        bra b3_loc_700A
b3_loc_7004:
        ; b3:7004 LEAX <$21,X ; next record
        php
        tay
        clc
        lda z:rX
        adc #33
        sta z:rX
        bcc L392_
        inc z:rX+1
L392_:
        tya
        plp
        ; b3:7007 DECB
        dec z:rB
        ; b3:7008 BPL b3_loc_6FC6
        bmi *+5
        jmp b3_loc_6FC6
b3_loc_700A:
        ; b3:700A PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        rts

; Muzzle flash in record 17 at the position in tmp0-tmp5; while an older one is still shown nothing happens
muzzle_flash_start:
        ; b3:70F6 LDX #aux_effect
        ldx #<(aux_effect)
        stx z:rX
        ldx #>(aux_effect)
        stx z:rX+1
        ; b3:70F9 LDA ,X
        lda (rX)
        ; b3:70FB BMI b3_loc_7129 ; in use
        bmi b3_loc_7129
        ; b3:70FD ORA #$80
        ora #$80
        ; b3:70FF STA ,X
        sta (rX)
        ; b3:7101 LDB #$00 ; X distance 0, sign from the angle
        stz z:rB
        ; b3:7103 LDA <tmp6 ; direction of the shot
        lda z:tmp6
        ; b3:7105 BPL b3_loc_7108
        bpl b3_loc_7108
        ; b3:7107 NEGB  ; left: distance reversed (it is 0 anyway)
        lda z:rB
        eor #$FF
        inc a
        sta z:rB
b3_loc_7108:
        ; b3:7108 SEX
        cla
        ldx z:rB
        bpl L396_
        lda #$FF
L396_:
        ; b3:7109 ADDD <tmp0 ; X
        tax
        clc
        lda z:rB
        adc z:tmp0+1
        sta z:rB
        txa
        adc z:tmp0
        ; b3:710B STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:710D LDD <tmp2 ; Y
        ldx z:tmp2+1
        stx z:rB
        lda z:tmp2
        ; b3:710F STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7111 LDD <tmp4 ; Z
        ldx z:tmp4+1
        stx z:rB
        lda z:tmp4
        ; b3:7113 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7115 LDA #$00 ; facing 0 = right
        lda #$00
        ; b3:7117 LDB <tmp6
        ldx z:tmp6
        stx z:rB
        ; b3:7119 BPL b3_loc_711D
        bpl b3_loc_711D
        ; b3:711B LDA #$80 ; left
        lda #$80
b3_loc_711D:
        ; b3:711D STA <<3,X
        ldy #3
        sta (rX),y
        ; b3:711F LDA #$20 ; object type $20 for the picture set of the items
        lda #$20
        ; b3:7121 STA <<1,X
        ldy #1
        sta (rX),y
        ; b3:7123 CLR <$19,X ; frame counter, picture step
        ldy #25
        cla
        sta (rX),y
        ; b3:7126 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
        clc
b3_loc_7129:
        ; b3:7129 RTS
        rts

; Ending for one surviving player, once per frame of the stage end loop. Runs in mission 4 when only one player is left and the exit
; sequence is at step 2 (the player has walked to his place). Out: B = 0 the scene is running, 1 it does not apply.
; Order: the woman falls, lands, walks to the player, both embrace, a heart rises, closing message, fade to black, staff roll.
ending_update:
        ; b3:715E PSHS U,Y,X,DP,A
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
        pha
        ; b3:7160 LDA <mission
        lda z:mission
        ; b3:7162 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:7164 BNE b3_loc_718A ; only in mission 4
        bne b3_loc_718A
        ; b3:7166 LDA <player_mask
        lda z:player_mask
        ; b3:7168 ANDA #$03 ; joined players
        and #$03
        ; b3:716A CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:716C BEQ b3_loc_718A ; both players left: they fight each other first
        beq b3_loc_718A
        ; b3:716E LDA stage_end_phase ; step without its b7
        lda a:stage_end_phase
        ; b3:7171 ANDA #$0F
        and #$0F
        ; b3:7173 CMPA #$02
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:7175 BNE b3_loc_718A ; still walking
        bne b3_loc_718A
        ; b3:7177 LBSR end_player_place ; player at his place
        jsr end_player_place
        ; b3:717A LBSR end_npc_update ; the woman
        jsr far_s_end_npc_update
        ; b3:717D LBSR end_effect_update ; the heart
        jsr end_effect_update
        ; b3:7180 LBSR far_fade_update ; b4:7800
        jsr far_fade_update
        ; b3:7183 LBSR credits_update
        jsr credits_update
        ; b3:7186 LDB #$00 ; the caller leaves the players and enemies alone
        stz z:rB
        ; b3:7188 BRA b3_loc_718C
        bra b3_loc_718C
b3_loc_718A:
        ; b3:718A LDB #$01 ; not the ending
        ldx #$01
        stx z:rB
b3_loc_718C:
        ; b3:718C PULS A,DP,X,Y,U,PC
        pla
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

; Puts the surviving player at his place in the scene, once per frame, until the fade is over (ending_flags b6).
; Object type $1F has the pictures of the ending; +$13 = 0 or 1 selects the clothes of player 1 or 2 where a picture shows both.
end_player_place:
        ; b3:718E LDA ending_flags
        lda a:ending_flags
        ; b3:7191 ANDA #$40 ; b6
        and #$40
        ; b3:7193 BNE b3_loc_71EC ; screen is black
        beq *+5
        jmp b3_loc_71EC
        ; b3:7195 LDY #end_npc
        ; b3:7199 LDA <$31,X ; value not used
        ldy #49
        lda (rX),y
        ; b3:719C CLRB
        stz z:rB
        ; b3:719D LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; b3:71A0 LDA ,X
        lda (rX)
        ; b3:71A2 BMI b3_loc_71A8 ; player 1 alive
        bmi b3_loc_71A8
        ; b3:71A4 LDX #player2 ; player 2 is the survivor: not in the logs, player 1 won every time
        ldx #<(player2)
        stx z:rX
        ldx #>(player2)
        stx z:rX+1
        ; b3:71A7 INCB  ; player 2
        inc z:rB
b3_loc_71A8:
        ; b3:71A8 STB <$13,X ; number of the player, selects the picture set
        lda z:rB
        ldy #19
        sta (rX),y
        ; b3:71AB LDY #end_npc
        ldx #<(end_npc)
        stx z:rY
        ldx #>(end_npc)
        stx z:rY+1
        ; b3:71AF STB <$13,Y ; the same for the embrace pictures
        lda z:rB
        ldy #19
        sta (rY),y
        ; b3:71B2 LDA #$1F ; object type
        lda #$1F
        ; b3:71B4 STA <<1,X
        ldy #1
        sta (rX),y
        ; b3:71B6 LDA ,X
        lda (rX)
        ; b3:71B8 ANDA #$F0 ; movement mode 1 with speed 0
        and #$F0
        ; b3:71BA ORA #$01
        ora #$01
        ; b3:71BC STA ,X
        sta (rX)
        ; b3:71BE LDD #$1AD2 ; X $1AD2
        ldx #$D2
        stx z:rB
        lda #$1A
        ; b3:71C1 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:71C3 LDD #$0075 ; depth
        ldx #$75
        stx z:rB
        lda #$00
        ; b3:71C6 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:71C8 LDD #$0100 ; on the ground
        stz z:rB
        lda #$01
        ; b3:71CB STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:71CD CLR <<$0E,X ; speed 0
        ldy #14
        cla
        sta (rX),y
        ; b3:71CF LDA #$14 ; picture $14 = player 1 waiting, $15 = player 2
        lda #$14
        ; b3:71D1 LDB <$13,X
        tax
        ldy #19
        lda (rX),y
        sta z:rB
        sax
        ; b3:71D4 BEQ b3_loc_71D7
        beq b3_loc_71D7
        ; b3:71D6 INCA  ; the other picture for player 2, not in the logs (see b3:71A4)
        inc a
b3_loc_71D7:
        ; b3:71D7 STA <<2,X ; picture without the woman
        ldy #2
        sta (rX),y
        ; b3:71D9 LDA <$1B,Y ; state of the woman
        ldy #27
        lda (rY),y
        ; b3:71DC ANDA #$7F
        and #$7F
        ; b3:71DE CMPA #$05 ; figure in state 5: the player is part of its picture, 7F = no picture
        cmp #$05
        ; b3:71E0 BNE b3_loc_71E6
        bne b3_loc_71E6
        ; b3:71E2 LDA #$7F ; not drawn
        lda #$7F
        ; b3:71E4 STA <<2,X
        ldy #2
        sta (rX),y
b3_loc_71E6:
        ; b3:71E6 CLR <$16,X ; not held by anybody
        ldy #22
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b3:71E9 LBSR far_draw_list_add
        jsr far_s_far_draw_list_add
b3_loc_71EC:
        ; b3:71EC RTS
        rts

; State 0: picture 0, waits, hanging at the wall; state 1 is set by the exit sequence ($B0F0)
end_npc_wait:
        ; b3:72A0 LDA #$00
        lda #$00
        ; b3:72A2 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:72A4 RTS
        rts

; State 1: picture 1 until the height is below $0100
end_npc_fall:
        ; b3:72A5 LDA #$01
        lda #$01
        ; b3:72A7 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:72A9 LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:72AB CMPD #$0100 ; floor level
        cmp #$01
        bne L397_
        ldx z:rB
        cpx #$00
L397_:
        ; b3:72AF BCC b3_loc_72B6
        bcs b3_loc_72B6
        ; b3:72B1 LDA #$02 ; landed
        lda #$02
        ; b3:72B3 STA <$1B,X
        ldy #27
        sta (rX),y
b3_loc_72B6:
        ; b3:72B6 RTS
        rts

; State 2: picture 2 (on the floor) for 17 frames, picture 9 (standing) for 9 frames, then she walks
end_npc_land:
        ; b3:72B7 LDA #$02
        lda #$02
        ; b3:72B9 LDB <$18,X
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; b3:72BC BEQ b3_loc_72C0 ; first picture
        beq b3_loc_72C0
        ; b3:72BE LDA #$09
        lda #$09
b3_loc_72C0:
        ; b3:72C0 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:72C2 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:72C5 LDA #$10 ; time of the first picture
        lda #$10
        ; b3:72C7 LDB <$18,X
        tax
        ldy #24
        lda (rX),y
        sta z:rB
        sax
        ; b3:72CA BEQ b3_loc_72CE
        beq b3_loc_72CE
        ; b3:72CC LDA #$08 ; time of the second one
        lda #$08
b3_loc_72CE:
        ; b3:72CE CMPA <$19,X
        ldy #25
        cmp (rX),y
        ; b3:72D1 BCC b3_loc_72E5
        bcs b3_loc_72E5
        ; b3:72D3 CLR <$19,X ; time over
        ldy #25
        cla
        sta (rX),y
        ; b3:72D6 LDA <$18,X
        ldy #24
        lda (rX),y
        ; b3:72D9 EORA #$01 ; 0 -> 1 -> 0
        eor #$01
        ; b3:72DB STA <$18,X
        ldy #24
        sta (rX),y
        tax
        ; b3:72DE BNE b3_loc_72E5 ; second picture now
        bne b3_loc_72E5
        ; b3:72E0 LDA #$03 ; both shown: walk
        lda #$03
        ; b3:72E2 STA <$1B,X
        ldy #27
        sta (rX),y
b3_loc_72E5:
        ; b3:72E5 RTS
        rts

; State 3: pictures 8-$B, 16 frames each, until X = $1AC0 next to the player
end_npc_walk:
        ; b3:72E6 LDA #$08
        lda #$08
        ; b3:72E8 ADDA <$18,X ; picture step 0-3
        clc
        ldy #24
        adc (rX),y
        ; b3:72EB STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:72ED INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:72F0 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:72F3 CMPA #$10 ; 16 frames per picture
        cmp #$10
        ; b3:72F5 BCS b3_loc_7307
        bcc b3_loc_7307
        ; b3:72F7 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; b3:72FA INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:72FD LDA <$18,X ; next picture
        ldy #24
        lda (rX),y
        ; b3:7300 CMPA #$04 ; 4 pictures
        cmp #$04
        ; b3:7302 BCS b3_loc_7307
        bcc b3_loc_7307
        ; b3:7304 CLR <$18,X
        ldy #24
        cla
        sta (rX),y
b3_loc_7307:
        ; b3:7307 LDD <<4,X ; X of the figure
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:7309 CMPD #$1AC0
        cmp #$1A
        bne L398_
        ldx z:rB
        cpx #$C0
L398_:
        ; b3:730D BCS b3_loc_7314
        bcc b3_loc_7314
        ; b3:730F LDA #$04 ; arrived
        lda #$04
        ; b3:7311 STA <$1B,X
        ldy #27
        sta (rX),y
b3_loc_7314:
        ; b3:7314 RTS
        rts

; State 4: stands still for 32 frames
end_npc_stand:
        ; b3:7315 LDA #$09
        lda #$09
        ; b3:7317 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:7319 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:731C LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:731F CMPA #$20
        cmp #$20
        ; b3:7321 BCS b3_loc_7328
        bcc b3_loc_7328
        ; b3:7323 LDA #$05 ; embrace
        lda #$05
        ; b3:7325 STA <$1B,X
        ldy #27
        sta (rX),y
b3_loc_7328:
        ; b3:7328 RTS
        rts

; State 6: falls until the height is below $0100, then the record is freed. Never executed: nothing sets state 6. Together with
; the trap door (map box type 7) it is the rest of another ending in which the woman drops through the floor.
end_npc_fall_away:
        ; b3:7393 LDA #$01
        lda #$01
        ; b3:7395 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:7397 LDD <<8,X ; height
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; b3:7399 CMPD #$0100
        cmp #$01
        bne L399_
        ldx z:rB
        cpx #$00
L399_:
        ; b3:739D BCC b3_loc_73A5 ; still above the floor
        bcs b3_loc_73A5
        ; b3:739F LDA ,X
        lda (rX)
        ; b3:73A1 ANDA #$7F ; record free
        and #$7F
        ; b3:73A3 STA ,X
        sta (rX)
b3_loc_73A5:
        ; b3:73A5 RTS
        rts

; State 7: after 128 frames, once: ending_flags b7 and b0 (scene over), frame of tile $62 around the text layer, text $1E, items cleared
end_npc_finish:
        ; b3:73A6 LDA #$09
        lda #$09
        ; b3:73A8 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:73AA LDA ending_flags
        lda a:ending_flags
        ; b3:73AD ANDA #$01 ; already done
        and #$01
        ; b3:73AF BNE b3_loc_741F
        beq *+5
        jmp b3_loc_741F
        ; b3:73B1 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:73B4 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:73B7 CMPA #$80
        cmp #$80
        ; b3:73B9 BCS b3_loc_741F ; 128 frames
        bcs *+5
        jmp b3_loc_741F
        ; b3:73BB LDA ending_flags
        lda a:ending_flags
        ; b3:73BE ORA #$81 ; starts the fade (b4:7811)
        ora #$81
        ; b3:73C0 STA ending_flags
        sta a:ending_flags
        ; b3:73C3 LDX #fg_vram ; text layer
        ldx #<(fg_vram)
        stx z:rX
        ldx #>(fg_vram)
        stx z:rX+1
b3_loc_73C6:
        ; b3:73C6 CLR ,X+
        cla
        sta (rX)
        inc z:rX
        bne L400_
        inc z:rX+1
L400_:
        ; b3:73C8 CMPX #$2000 ; up to the end of the video RAM
        ldx z:rX+1
        cpx #$20
        bne L401_
        ldx z:rX
        cpx #$00
L401_:
        ; b3:73CB BCS b3_loc_73C6
        bcc b3_loc_73C6
        ; b3:73CD LEAS <<-1,S ; loop counter on the stack
        phx
        ; b3:73CF LDB #$20 ; top and bottom row
        ldx #$20
        stx z:rB
        ; b3:73D1 STB ,S
        tsx
        lda z:rB
        sta a:$2101+0,x
        ; b3:73D3 LDX #fg_vram+$42 ; row 1 from column 1; the last tile lands in column 0 of row 2, part of the left side
        ldx #<(fg_vram+$42)
        stx z:rX
        ldx #>(fg_vram+$42)
        stx z:rX+1
        ; b3:73D6 LDY #fg_vram+$782 ; row 30
        ldx #<(fg_vram+$782)
        stx z:rY
        ldx #>(fg_vram+$782)
        stx z:rY+1
b3_loc_73DA:
        ; b3:73DA LDD #$0062 ; attribute 0, tile $62
        ldx #$62
        stx z:rB
        lda #$00
        ; b3:73DD STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L402_
        inc z:rX+1
L402_:
        inc z:rX
        bne L403_
        inc z:rX+1
L403_:
        ; b3:73DF STD ,Y++
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        inc z:rY
        bne L404_
        inc z:rY+1
L404_:
        inc z:rY
        bne L405_
        inc z:rY+1
L405_:
        ; b3:73E1 DEC ,S ; 32 tiles
        tsx
        dec a:$2101+0,x
        ; b3:73E3 BNE b3_loc_73DA
        bne b3_loc_73DA
        ; b3:73E5 LDX #fg_vram ; column 0. X is not restored afterwards
        ldx #<(fg_vram)
        stx z:rX
        ldx #>(fg_vram)
        stx z:rX+1
        ; b3:73E8 LDY #fg_vram+$3E ; column 31
        ldx #<(fg_vram+$3E)
        stx z:rY
        ldx #>(fg_vram+$3E)
        stx z:rY+1
        ; b3:73EC LDB #$20
        ldx #$20
        stx z:rB
        ; b3:73EE STB ,S
        tsx
        lda z:rB
        sta a:$2101+0,x
b3_loc_73F0:
        ; b3:73F0 LDD #$0062 ; same tile
        ldx #$62
        stx z:rB
        lda #$00
        ; b3:73F3 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; b3:73F5 STD ,Y
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; b3:73F7 LEAX <$40,X ; next row
        php
        tay
        clc
        lda z:rX
        adc #64
        sta z:rX
        bcc L406_
        inc z:rX+1
L406_:
        tya
        plp
        ; b3:73FA LEAY <$40,Y
        php
        tay
        clc
        lda z:rY
        adc #64
        sta z:rY
        bcc L407_
        inc z:rY+1
L407_:
        tya
        plp
        ; b3:73FD DEC ,S ; 32 rows
        tsx
        dec a:$2101+0,x
        ; b3:73FF BNE b3_loc_73F0
        bne b3_loc_73F0
        ; b3:7401 LEAS <<1,S
        plx
        ; b3:7403 LDA #$1E ; the closing message
        lda #$1E
        ; b3:7405 LBSR far_text_print_ffc9 ; prints text A (b5:5FFF)
        rol a
        eor #1
        ror a
        jsr far_text_print_ffc9
        ; b3:7408 LEAS <<-1,S
        phx
        ; b3:740A CLR ,S
        tsx
        stz a:$2101+0,x
        ; b3:740C LDY #items
        ldx #<(items)
        stx z:rY
        ldx #>(items)
        stx z:rY+1
b3_loc_7410:
        ; b3:7410 CLR ,Y ; free all 16 item records
        cla
        sta (rY)
        ; b3:7412 LEAY <$21,Y
        tay
        clc
        lda z:rY
        adc #33
        sta z:rY
        bcc L408_
        inc z:rY+1
L408_:
        tya
        ; b3:7415 INC ,S
        tsx
        inc a:$2101+0,x
        ; b3:7417 LDA ,S
        tsx
        lda a:$2101+0,x
        ; b3:7419 CMPA #$10
        cmp #$10
        ; b3:741B BCS b3_loc_7410
        bcc b3_loc_7410
        ; b3:741D LEAS <<1,S
        plx
b3_loc_741F:
        ; b3:741F RTS  ; X = $2000 here in the frame that draws the frame of tiles, not the record: b3:7285-728C then write into the shared RAM
        rts

; The heart that rises above the pair while the third picture of the embrace is shown
end_effect_update:
        ; b3:7420 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        pha
        ; b3:7422 LDY #end_npc
        ldx #<(end_npc)
        stx z:rY
        ldx #>(end_npc)
        stx z:rY+1
        ; b3:7426 LDX #aux_effect
        ldx #<(aux_effect)
        stx z:rX
        ldx #>(aux_effect)
        stx z:rX+1
        ; b3:7429 LDA <$1B,Y ; state 5 (embrace) uses other pictures
        ldy #27
        lda (rY),y
        ; b3:742C ANDA #$7F
        and #$7F
        ; b3:742E CMPA #$05
        cmp #$05
        ; b3:7430 BNE b3_loc_7442
        bne b3_loc_7442
        ; b3:7432 LDA <$18,Y ; picture 3 of the walk
        ldy #24
        lda (rY),y
        ; b3:7435 CMPA #$02 ; the heart comes with this picture only
        cmp #$02
        ; b3:7437 BNE b3_loc_7442
        bne b3_loc_7442
        ; b3:7439 LBSR end_effect_start ; sets it up on the first call
        rol a
        eor #1
        ror a
        jsr end_effect_start
        ; b3:743C LBSR end_effect_move ; moves it
        jsr end_effect_move
        ; b3:743F LBSR end_effect_draw
        jsr end_effect_draw
b3_loc_7442:
        ; b3:7442 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; First call: X + $10, Z + $40 from the figure. In: X = record 17, Y = woman. +$31 b7 = set up, b0 = swing direction
end_effect_start:
        ; b3:7444 PSHS U,Y,X,DP,B,A
        ldx z:rB
        phx
        pha
        ; b3:7446 LDA <$31,X
        ldy #49
        lda (rX),y
        ; b3:7449 BMI b3_loc_746D ; already set up
        bmi b3_loc_746D
        ; b3:744B LDA #$80
        lda #$80
        ; b3:744D STA <$31,X
        ldy #49
        sta (rX),y
        ; b3:7450 LDD <<4,Y ; X
        ldy #5
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b3:7452 ADDD #$0010
        tax
        clc
        lda z:rB
        adc #$10
        sta z:rB
        txa
        adc #$00
        ; b3:7455 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7457 LDD <<6,Y ; same depth
        ldy #7
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b3:7459 ADDD #$0000
        tax
        clc
        lda z:rB
        adc #$00
        sta z:rB
        txa
        adc #$00
        ; b3:745C STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:745E LDD <<8,Y ; above the heads
        ldy #9
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        ; b3:7460 ADDD #$0040
        tax
        clc
        lda z:rB
        adc #$40
        sta z:rB
        txa
        adc #$00
        ; b3:7463 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; b3:7465 LDA ,X ; active, movement mode 1
        lda (rX)
        ; b3:7467 ORA #$81
        ora #$81
        ; b3:7469 STA ,X
        sta (rX)
        ; b3:746B CLR <<$0D,X ; angle 0 = straight up
        ldy #13
        cla
        sta (rX),y
        clc
b3_loc_746D:
        ; b3:746D PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        rts

; Speed 4, angle swings between $E0 (up left) and $20 (up right), 2 per frame: the heart rises and sways
end_effect_move:
        ; b3:746F PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; b3:7471 LDA #$04 ; speed 4 = 1/2 pixel per pass (measured)
        lda #$04
        ; b3:7473 STA <<$0E,X
        ldy #14
        sta (rX),y
        ; b3:7475 LBSR far_object_move ; object_move
        jsr far_s_far_object_move
        ; b3:7478 LDA #$02 ; 2 per frame
        lda #$02
        ; b3:747A LDB <$31,X
        tax
        ldy #49
        lda (rX),y
        sta z:rB
        sax
        ; b3:747D ANDB #$01 ; direction of the swing
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; b3:747F BEQ b3_loc_7482
        beq b3_loc_7482
        ; b3:7481 NEGA  ; back
        eor #$FF
        inc a
b3_loc_7482:
        ; b3:7482 ADDA <<$0D,X ; new angle
        clc
        ldy #13
        adc (rX),y
        ; b3:7484 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b3:7486 LDY #end_effect_swing_tbl
        ldx #<(end_effect_swing_tbl)
        stx z:rY
        ldx #>(end_effect_swing_tbl)
        stx z:rY+1
        ; b3:748A LSLB  ; limit of this direction
        asl z:rB
        ; b3:748B JSR [B,Y]
        ldx z:rB
        jsr JT_b3_748B
        ; b3:748D PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Angle grows to 20, then the direction changes
end_effect_swing_right:
        ; b3:7493 LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; b3:7495 BMI b3_loc_74A7 ; still on the left half
        bmi b3_loc_74A7
        ; b3:7497 CMPA #$20 ; limit up right
        cmp #$20
        ; b3:7499 BCS b3_loc_74A7
        bcc b3_loc_74A7
        ; b3:749B LDA #$20 ; stay at the limit for this frame
        lda #$20
        ; b3:749D STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b3:749F LDA <$31,X ; swing to the left from now on
        ldy #49
        lda (rX),y
        ; b3:74A2 ORA #$01
        ora #$01
        ; b3:74A4 STA <$31,X
        ldy #49
        sta (rX),y
b3_loc_74A7:
        ; b3:74A7 RTS
        rts

; Angle falls to E0, then the direction changes
end_effect_swing_left:
        ; b3:74A8 LDA <<$0D,X
        ldy #13
        lda (rX),y
        ; b3:74AA BPL b3_loc_74BC ; still on the right half
        bpl b3_loc_74BC
        ; b3:74AC CMPA #$E0 ; limit up left
        cmp #$E0
        ; b3:74AE BCC b3_loc_74BC
        bcs b3_loc_74BC
        ; b3:74B0 LDA #$E0 ; stay at the limit for this frame
        lda #$E0
        ; b3:74B2 STA <<$0D,X
        ldy #13
        sta (rX),y
        ; b3:74B4 LDA <$31,X ; swing to the right from now on
        ldy #49
        lda (rX),y
        ; b3:74B7 ANDA #$FE
        and #$FE
        ; b3:74B9 STA <$31,X
        ldy #49
        sta (rX),y
b3_loc_74BC:
        ; b3:74BC RTS
        rts

; Heart: pictures $16 and $17, 8 frames each, object type $1F
end_effect_draw:
        ; b3:74BD PSHS U,Y,X,DP,B,A
        ; b3:74BF LDA #$1F
        lda #$1F
        ; b3:74C1 STA <<1,X
        ldy #1
        sta (rX),y
        ; b3:74C3 LDA #$16 ; picture $16 + step
        lda #$16
        ; b3:74C5 ADDA <$18,X
        clc
        ldy #24
        adc (rX),y
        ; b3:74C8 STA <<2,X
        ldy #2
        sta (rX),y
        ; b3:74CA CLR <$16,X ; not held by anybody
        ldy #22
        tax
        cla
        sta (rX),y
        clc
        sax
        ; b3:74CD LBSR far_draw_list_add
        jsr far_s_far_draw_list_add
        ; b3:74D0 INC <$19,X ; frame counter
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; b3:74D3 LDA <$19,X
        ldy #25
        lda (rX),y
        ; b3:74D6 CMPA #$08 ; 8 frames
        cmp #$08
        ; b3:74D8 BCS b3_loc_74E5
        bcc b3_loc_74E5
        ; b3:74DA CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; b3:74DD LDA <$18,X ; 0 -> 1 -> 0
        ldy #24
        lda (rX),y
        ; b3:74E0 EORA #$01 ; the other picture
        eor #$01
        ; b3:74E2 STA <$18,X
        ldy #24
        sta (rX),y
b3_loc_74E5:
        ; b3:74E5 PULS A,B,DP,X,Y,U,PC
        rts

; Staff roll, once per frame after the fade is finished (ending_flags b7 and b6, fade_state b7 and b0)
credits_update:
        ; b3:7590 LDA ending_flags
        lda a:ending_flags
        ; b3:7593 ANDA #$C0
        and #$C0
        ; b3:7595 CMPA #$C0 ; b7 = scene over and screen black
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b3:7597 BNE b3_loc_75CC
        bne b3_loc_75CC
        ; b3:7599 LDA fade_state
        lda a:fade_state
        ; b3:759C ANDA #$81 ; fade_state: wait until the fade has started and finished
        and #$81
        ; b3:759E EORA #$81 ; fade_state b7 and b0
        eor #$81
        ; b3:75A0 BNE b3_loc_75CC
        bne b3_loc_75CC
        ; b3:75A2 LDA credits_state
        lda a:credits_state
        ; b3:75A5 BMI b3_loc_75B2 ; already started
        bmi b3_loc_75B2
        ; b3:75A7 JSR credits_start ; once: prepare the screen
        jsr credits_start
        ; b3:75AA LDA credits_state
        lda a:credits_state
        ; b3:75AD ORA #$80
        ora #$80
        ; b3:75AF STA credits_state
        sta a:credits_state
b3_loc_75B2:
        ; b3:75B2 JSR credits_scroll ; 0.75 pixel per frame
        jsr credits_scroll
        ; b3:75B5 LDD view_y
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; b3:75B8 CMPD #$0700 ; end of the text: 1792 pixels, about 2400 frames
        cmp #$07
        bne L412_
        ldx z:rB
        cpx #$00
L412_:
        rol a
        eor #1
        ror a
        ; b3:75BC BCS b3_loc_75CC
        bcs b3_loc_75CC
        ; b3:75BE LDA #$FF ; hold the last picture (THE END) for 255 frames
        lda #$FF
        ; b3:75C0 JSR far_delay_frames
        jsr delay_frames
        ; b3:75C3 LDA #$FF ; exit sequence over
        lda #$FF
        ; b3:75C5 STA stage_end_phase
        sta a:stage_end_phase
        ; b3:75C8 LDA #$04 ; no further mission: ends the exit sequence
        lda #$04
        ; b3:75CA STA <mission
        sta z:mission
b3_loc_75CC:
        ; b3:75CC RTS
        rts

; Start: clears the layers, background colours of the staff roll, scroll position 0
credits_start:
        ; b3:75CD JSR credits_clear
        jsr far_n_credits_clear
        ; b3:75D0 LDA #$0C
        lda #$0C
        ; b3:75D2 STA <pal_set_bg ; background palette set 0C
        sta z:pal_set_bg
        ; b3:75D4 LDD #$0000 ; scroll position
        stz z:rB
        lda #$00
        ; b3:75D7 STD view_y ; word: high and low byte
        sta a:view_y
        ldx z:rB
        stx a:view_y+1
        ; b3:75DA STB view_y_frac
        ldx z:rB
        stx a:view_y_frac
        ; b3:75DD LDA #$00 ; hardware scroll registers
        lda #$00
        ; b3:75DF STA IO_SCROLLX_LO
        ; b3:75E2 STA IO_SCROLLY_LO
        ; b3:75E5 LDA <bank_shadow
        lda z:bank_shadow
        ; b3:75E7 ANDA #$FC ; bit 8 of both scroll positions
        and #$FC
        ; b3:75E9 STA <bank_shadow
        sta z:bank_shadow
        ; b3:75EB STA IO_BANKSWITCH
        jsr setbank
        ; b3:75EE LDD #$0110 ; rows up to here are drawn by credits_clear
        ldx #$10
        stx z:rB
        lda #$01
        ; b3:75F1 STD credits_row
        sta a:credits_row
        ldx z:rB
        stx a:credits_row+1
        ; b3:75F4 RTS
        rts

; 0.75 pixel per frame; draws the next tile row when it comes into range below the picture
credits_scroll:
        ; b3:75F5 LDD view_y_lo ; low byte and fraction
        ldx a:view_y_lo+1
        stx z:rB
        lda a:view_y_lo
        ; b3:75F8 ADDD #$00C0 ; + $C0/256 pixel
        tax
        clc
        lda z:rB
        adc #$C0
        sta z:rB
        txa
        adc #$00
        ; b3:75FB STD view_y_lo
        sta a:view_y_lo
        ldx z:rB
        stx a:view_y_lo+1
        ; b3:75FE LDA view_y ; carry into the high byte
        lda a:view_y
        ; b3:7601 ADCA #$00
        adc #$00
        ; b3:7603 STA view_y
        sta a:view_y
        ; b3:7606 JSR credits_scroll_write ; hardware scroll
        jsr far_n_credits_scroll_write
        ; b3:7609 LDD view_y ; 288 pixels ahead of the scroll position, one row at a time
        ldx a:view_y+1
        stx z:rB
        lda a:view_y
        ; b3:760C ADDD #$0120
        tax
        clc
        lda z:rB
        adc #$20
        sta z:rB
        txa
        adc #$01
        ; b3:760F ANDB #$F0 ; row = 16 pixels
        tax
        lda z:rB
        and #$F0
        sta z:rB
        sax
        ; b3:7611 CMPD credits_row ; the same row as before
        cmp a:credits_row
        bne L413_
        ldx z:rB
        cpx a:credits_row+1
L413_:
        ; b3:7615 BEQ b3_loc_761F
        beq b3_loc_761F
        ; b3:7617 STD <tmp0 ; argument of credits_draw_row
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; b3:7619 STD credits_row ; remember it as drawn
        sta a:credits_row
        ldx z:rB
        stx a:credits_row+1
        ; b3:761C JSR credits_draw_row
        jsr credits_draw_row
b3_loc_761F:
        ; b3:761F RTS
        rts
