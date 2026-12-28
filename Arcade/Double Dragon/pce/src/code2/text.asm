; CODE2: translated from the arcade code b5:6084 - b5:6103

; Draw the fixed parts of the display at the start of a mission ($82FF): score labels (message 0), frame, scores and player pictures.
; Prints number fields 0 (player 1) and 1 (high score), but not 5 (player 2): his score stays on the screen from the mission before.
hud_draw:
        ; b5:6084 LDA #$00 ; message $00
        lda #$00
        ; b5:6086 LBSR text_print
        jsr far_s_text_print
        ; b5:6089 LBSR fg_fill_border
        jsr fg_fill_border
b5_loc_608C:
        ; b5:608C JSR print_number ; number fields 0 and 1
        jsr far_s_print_number
        ; b5:608F INCA
        inc a
        ; b5:6090 CMPA #$02 ; two fields: 0 and 1
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; b5:6092 BCS b5_loc_608C
        bcs b5_loc_608C

; Draw the pictures in front of the lives at the bottom, 2 x 2 tiles: player 1 in row 28, column 2 ($1F04), player 2 in column 22 ($1F2C)
hud_draw_marks:
        ; b5:6094 LDX #fg_vram+$704
        ldx #<(fg_vram+$704)
        stx z:rX
        ldx #>(fg_vram+$704)
        stx z:rX+1
        ; b5:6097 LDY #hud_mark_tiles ; per row: right player, left player, twice
        ldx #<(hud_mark_tiles)
        stx z:rY
        ldx #>(hud_mark_tiles)
        stx z:rY+1
        ; b5:609B LDA #$42 ; colour 2, tiles $2D7-$2DE
        lda #$42
        ; b5:609D LDB ,Y+ ; upper row: player 2, left tile
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L605_
        inc z:rY+1
L605_:
        ; b5:609F STD <$28,X
        ldy #40
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:60A2 LDB ,Y+ ; player 1, left tile
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L606_
        inc z:rY+1
L606_:
        ; b5:60A4 STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L607_
        inc z:rX+1
L607_:
        inc z:rX
        bne L608_
        inc z:rX+1
L608_:
        ; b5:60A6 LDB ,Y+ ; player 2, right tile
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L609_
        inc z:rY+1
L609_:
        ; b5:60A8 STD <$28,X
        ldy #40
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:60AB LDB ,Y+ ; player 1, right tile
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L610_
        inc z:rY+1
L610_:
        ; b5:60AD STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L611_
        inc z:rX+1
L611_:
        inc z:rX
        bne L612_
        inc z:rX+1
L612_:
        ; b5:60AF LEAX <$3C,X ; next text row (64 bytes minus the 4 done)
        php
        tay
        clc
        lda z:rX
        adc #60
        sta z:rX
        bcc L613_
        inc z:rX+1
L613_:
        tya
        plp
        ; b5:60B2 LDB ,Y+ ; lower row, same order
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L614_
        inc z:rY+1
L614_:
        ; b5:60B4 STD <$28,X
        ldy #40
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:60B7 LDB ,Y+
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L615_
        inc z:rY+1
L615_:
        ; b5:60B9 STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L616_
        inc z:rX+1
L616_:
        inc z:rX
        bne L617_
        inc z:rX+1
L617_:
        ; b5:60BB LDB ,Y+ ; player 2, right tile
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L618_
        inc z:rY+1
L618_:
        ; b5:60BD STD <$28,X
        ldy #40
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; b5:60C0 LDB ,Y+ ; player 1, right tile
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L619_
        inc z:rY+1
L619_:
        ; b5:60C2 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; b5:60C4 RTS
        rts

; Black frame: fill rows 1 and 30 and columns 0 and 31 of the text layer with tile $062, which hides the edges of the scrolling picture
fg_fill_border:
        ; b5:60CD LEAS <<-1,S
        phx
        ; b5:60CF LDB #$20 ; 32 columns
        ldx #$20
        stx z:rB
        ; b5:60D1 STB ,S
        tsx
        lda z:rB
        sta a:$2101+0,x
        ; b5:60D3 LDX #fg_vram+$42 ; row 1, column 1
        ldx #<(fg_vram+$42)
        stx z:rX
        ldx #>(fg_vram+$42)
        stx z:rX+1
        ; b5:60D6 LDY #fg_vram+$782 ; row 30, column 1
        ldx #<(fg_vram+$782)
        stx z:rY
        ldx #>(fg_vram+$782)
        stx z:rY+1
b5_loc_60DA:
        ; b5:60DA LDD #$0062 ; colour 0, tile $062; 32 cells from column 1 on: the last one is column 0 of the next row
        ldx #$62
        stx z:rB
        lda #$00
        ; b5:60DD STD ,X++
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        inc z:rX
        bne L620_
        inc z:rX+1
L620_:
        inc z:rX
        bne L621_
        inc z:rX+1
L621_:
        ; b5:60DF STD ,Y++
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        inc z:rY
        bne L622_
        inc z:rY+1
L622_:
        inc z:rY
        bne L623_
        inc z:rY+1
L623_:
        ; b5:60E1 DEC ,S
        tsx
        dec a:$2101+0,x
        ; b5:60E3 BNE b5_loc_60DA
        bne b5_loc_60DA
        ; b5:60E5 LDX #fg_vram ; column 0
        ldx #<(fg_vram)
        stx z:rX
        ldx #>(fg_vram)
        stx z:rX+1
        ; b5:60E8 LDY #fg_vram+$3E ; column 31
        ldx #<(fg_vram+$3E)
        stx z:rY
        ldx #>(fg_vram+$3E)
        stx z:rY+1
        ; b5:60EC LDB #$20 ; 32 rows
        ldx #$20
        stx z:rB
        ; b5:60EE STB ,S
        tsx
        lda z:rB
        sta a:$2101+0,x
b5_loc_60F0:
        ; b5:60F0 LDD #$0062
        ldx #$62
        stx z:rB
        lda #$00
        ; b5:60F3 STD ,X
        sta (rX)
        tax
        lda z:rB
        ldy #1
        sta (rX),y
        sax
        ; b5:60F5 STD ,Y
        sta (rY)
        tax
        lda z:rB
        ldy #1
        sta (rY),y
        sax
        ; b5:60F7 LEAX <$40,X ; next row
        php
        tay
        clc
        lda z:rX
        adc #64
        sta z:rX
        bcc L624_
        inc z:rX+1
L624_:
        tya
        plp
        ; b5:60FA LEAY <$40,Y
        php
        tay
        clc
        lda z:rY
        adc #64
        sta z:rY
        bcc L625_
        inc z:rY+1
L625_:
        tya
        plp
        ; b5:60FD DEC ,S
        tsx
        dec a:$2101+0,x
        ; b5:60FF BNE b5_loc_60F0
        bne b5_loc_60F0
        ; b5:6101 LEAS <<1,S
        php
        ply
        sty z:rT
        plx
        ldy z:rT
        phy
        plp
        ; b5:6103 RTS
        rts
