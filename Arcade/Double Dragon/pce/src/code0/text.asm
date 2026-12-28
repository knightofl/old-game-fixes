; CODE0: translated from the arcade code b5:5FFF - b5:6083

; Prints text A (b0-b5) of the table at b5:6104 to the text layer; b7 of A prints spaces instead, which erases it
; Text: colour, address word, characters. Codes: 0 end, 1 new address, 2 + word move, 3 new colour (address goes on), 4 + n delay per character, 5 delay off, 6 + word tile offset
text_print:
        ; b5:5FFF PSHS U,Y,X,DP,B,A,CC
        php
        ply
        sty z:rT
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
        phx
        ldx z:rB
        phx
        pha
        ldy z:rT
        phy
        ; b5:6001 LEAS <<-$0F,S ; 15 bytes of work area, U points at it
        tay
        tsx
        txa
        sec
        sbc #15
        tax
        txs
        tya
        ; b5:6003 TFR S,U
        tsx
        inx
        stx z:rU
        ldx #$21
        stx z:rU+1
        ; b5:6005 STA <<7,U ; +7 = message with the erase flag in b7
        ldy #7
        sta (rU),y
        ; b5:6007 ANDA #$3F ; b6 is not used here (msg_slots marks other calls with it)
        and #$3F
        ; b5:6009 LSLA
        asl a
        ; b5:600A LDX #text_table ; b7 of A = erase: spaces are printed instead of the characters
        ldx #<(text_table)
        stx z:rX
        ldx #>(text_table)
        stx z:rX+1
        ; b5:600D LDY A,X ; Y = text
        tay
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; b5:6010 CLR <<2,U ; no delay, tile offset 0
        ldy #2
        cla
        sta (rU),y
        ; b5:6012 CLR <<$0C,U
        ldy #12
        cla
        sta (rU),y
        ; b5:6014 CLR <<$0D,U
        ldy #13
        cla
        sta (rU),y
        ; b5:6016 CLRB  ; B = 0: an address follows the colour
        stz z:rB
        clc
b5_loc_6017:
        ; b5:6017 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L594_
        inc z:rY+1
L594_:
        ; b5:6019 RORA  ; colour 0-7 to b7-5
        ror a
        ; b5:601A RORA
        ror a
        ; b5:601B RORA
        ror a
        ; b5:601C RORA
        ror a
        ; b5:601D ANDA #$E0
        and #$E0
        ; b5:601F STA <<8,U ; +8 = colour byte for text_put_char
        ldy #8
        sta (rU),y
        ; b5:6021 TSTB  ; B is not 0 after control 3: keep the address, take only a new attribute
        ldx z:rB
        ; b5:6022 BNE b5_loc_6026
        bne b5_loc_6026
b5_loc_6024:
        ; b5:6024 LDX ,Y++ ; X = VRAM address
        lda (rY)
        sta z:rX+1
        ldy #1
        lda (rY),y
        sta z:rX
        inc z:rY
        bne L595_
        inc z:rY+1
L595_:
        inc z:rY
        bne L596_
        inc z:rY+1
L596_:
b5_loc_6026:
        ; b5:6026 LDB ,Y+
        lda (rY)
        sta z:rB
        inc z:rY
        bne L597_
        inc z:rY+1
L597_:
        ; b5:6028 CMPB #$00 ; control 0: end
        ldx z:rB
        cpx #$00
        ; b5:602A BEQ b5_loc_6067
        bne *+5
        jmp b5_loc_6067
        ; b5:602C CMPB #$01 ; control 1: new VRAM address
        ldx z:rB
        cpx #$01
        ; b5:602E BEQ b5_loc_6024
        beq b5_loc_6024
        ; b5:6030 CMPB #$03 ; control 3: new attribute
        ldx z:rB
        cpx #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6032 BNE b5_loc_6038
        bne b5_loc_6038
        ; b5:6034 LDB #$01 ; control 3 occurs in no message: B = 1 skips the address
        ldx #$01
        stx z:rB
        ; b5:6036 BRA b5_loc_6017
        bra b5_loc_6017
b5_loc_6038:
        ; b5:6038 CMPB #$02 ; control 2: move the VRAM address
        ldx z:rB
        cpx #$02
        ; b5:603A BNE b5_loc_6044
        bne b5_loc_6044
        ; b5:603C TFR X,D ; control 2 occurs in no message
        ldx z:rX
        stx z:rB
        lda z:rX+1
        ; b5:603E ADDD ,Y++
        tax
        clc
        lda z:rB
        ldy #1
        adc (rY),y
        sta z:rB
        txa
        dey
        adc (rY),y
        inc z:rY
        bne L598_
        inc z:rY+1
L598_:
        inc z:rY
        bne L599_
        inc z:rY+1
L599_:
        ; b5:6040 TFR D,X
        ldx z:rB
        stx z:rX
        sta z:rX+1
        ; b5:6042 BRA b5_loc_6026
        bra b5_loc_6026
b5_loc_6044:
        ; b5:6044 CMPB #$05 ; control 5: delay off
        ldx z:rB
        cpx #$05
        ; b5:6046 BNE b5_loc_604C
        bne b5_loc_604C
        ; b5:6048 CLR <<2,U ; control 5 occurs in no message
        ldy #2
        cla
        sta (rU),y
        ; b5:604A BRA b5_loc_6026
        bra b5_loc_6026
b5_loc_604C:
        ; b5:604C CMPB #$04 ; control 4: delay of n frames after every character
        ldx z:rB
        cpx #$04
        ; b5:604E BNE b5_loc_6058
        bne b5_loc_6058
        ; b5:6050 COM <<2,U ; b7 of +2 = delay on; a second code 04 would switch it off. Only message $1E uses it
        ldy #2
        lda (rU),y
        eor #$FF
        sta (rU),y
        ; b5:6052 LDB ,Y+
        lda (rY)
        sta z:rB
        inc z:rY
        bne L600_
        inc z:rY+1
L600_:
        ; b5:6054 STB <<5,U ; +5 = frames per character
        lda z:rB
        ldy #5
        sta (rU),y
        ; b5:6056 BRA b5_loc_6026
        jmp b5_loc_6026
b5_loc_6058:
        ; b5:6058 CMPB #$06 ; control 6: offset added to every tile code
        ldx z:rB
        cpx #$06
        ; b5:605A BNE b5_loc_6062
        bne b5_loc_6062
        ; b5:605C LDD ,Y++ ; control 6 occurs in no message
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L601_
        inc z:rY+1
L601_:
        inc z:rY
        bne L602_
        inc z:rY+1
L602_:
        ; b5:605E STD <<$0C,U
        ldy #12
        sta (rU),y
        lda z:rB
        iny
        sta (rU),y
        ; b5:6060 BRA b5_loc_6026
        jmp b5_loc_6026
b5_loc_6062:
        ; b5:6062 JSR text_put_char ; every other code is a character
        jsr text_put_char
        ; b5:6065 BRA b5_loc_6026
        jmp b5_loc_6026
b5_loc_6067:
        ; b5:6067 LEAS <<$0F,S
        tay
        tsx
        txa
        clc
        adc #15
        tax
        txs
        tya
        ; b5:6069 PULS CC,A,B,DP,X,Y,U,PC
        ply
        sty z:rT
        pla
        plx
        stx z:rB
        plx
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
        rts

; Write character B to VRAM at X and advance X by one cell. U = work area of text_print or print_number: +2 b7 delay on, +5 frames of delay,
; +7 b7 erase, +8 colour in b7-5, +$0C word added to the tile code
text_put_char:
        ; b5:606B LDA <<7,U ; b7 = erase
        ldy #7
        lda (rU),y
        ; b5:606D BPL b5_loc_6071
        bpl b5_loc_6071
        ; b5:606F LDB #$20 ; print a space instead
        ldx #$20
        stx z:rB
b5_loc_6071:
        ; b5:6071 SUBB #$20 ; the font starts at tile 0 with the space
        lda z:rB
        sec
        sbc #$20
        sta z:rB
        ; b5:6073 CLRA
        cla
        ; b5:6074 ADDD <<$0C,U ; tile number + offset
        tax
        clc
        lda z:rB
        ldy #13
        adc (rU),y
        sta z:rB
        txa
        dey
        adc (rU),y
        ; b5:6076 ORA <<8,U ; colour in b7-5, b2-0 = b10-8 of the tile number
        ldy #8
        ora (rU),y
        ; b5:6078 STD ,X++ ; next cell to the right
        sta (rX)
        lda z:rB
        ldy #1
        sta (rX),y
        inc z:rX
        bne L603_
        inc z:rX+1
L603_:
        inc z:rX
        bne L604_
        inc z:rX+1
L604_:
        ; b5:607A TST <<2,U
        ldy #2
        lda (rU),y
        ; b5:607C BPL b5_loc_6083
        bpl b5_loc_6083
        ; b5:607E LDA <<5,U ; letter by letter: the ending text only
        ldy #5
        lda (rU),y
        ; b5:6080 JSR far_delay_frames
        jsr far_s_delay_frames
b5_loc_6083:
        ; b5:6083 RTS
        rts
