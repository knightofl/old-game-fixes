; CODE5: translated from the arcade code b5:725A - b5:7288

; Draw (A not 0) or erase (A = 0) the GO sign, 4 x 4 tiles, rows 10-13, columns 22-25 of the text layer. Changes D, X kept, Y destroyed.
sign_draw:
        ; b5:725A PSHS U
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ; b5:725C LEAS <<-4,S
        phx
        phx
        phx
        phx
        ; b5:725E STA ,S ; draw or erase
        tsx
        sta a:$2101+0,x
        ; b5:7260 LDA #$04
        lda #$04
        ; b5:7262 STA <<1,S ; 4 rows
        tsx
        sta a:$2101+1,x
        ; b5:7264 LDY #sign_tiles
        ldx #<(sign_tiles)
        stx z:rY
        ldx #>(sign_tiles)
        stx z:rY+1
        ; b5:7268 LDU #fg_vram+$2AC ; row 10, column 22
        ldx #<(fg_vram+$2AC)
        stx z:rU
        ldx #>(fg_vram+$2AC)
        stx z:rU+1
b5_loc_726B:
        ; b5:726B LDA #$04 ; 4 tiles per row
        lda #$04
        ; b5:726D STA <<2,S
        tsx
        sta a:$2101+2,x
        ; b5:726F LDA #$63 ; colour 3, tiles $37A-$38C
        lda #$63
b5_loc_7271:
        ; b5:7271 LDB ,Y+
        tax
        lda (rY)
        sta z:rB
        sax
        inc z:rY
        bne L698_
        inc z:rY+1
L698_:
        ; b5:7273 TST ,S
        tsx
        tay
        lda a:$2101+0,x
        say
        ; b5:7275 BNE b5_loc_7279
        bne b5_loc_7279
        ; b5:7277 CLRB  ; erase: word 0, tile 0 of colour 0 is blank
        stz z:rB
        ; b5:7278 CLRA
        cla
        clc
b5_loc_7279:
        ; b5:7279 STD ,U++
        sta (rU)
        tax
        lda z:rB
        ldy #1
        sta (rU),y
        sax
        inc z:rU
        bne L699_
        inc z:rU+1
L699_:
        inc z:rU
        bne L700_
        inc z:rU+1
L700_:
        ; b5:727B DEC <<2,S
        tsx
        dec a:$2101+2,x
        ; b5:727D BNE b5_loc_7271
        bne b5_loc_7271
        ; b5:727F LEAU <$38,U ; next text row (64 bytes minus the 8 done)
        php
        tay
        clc
        lda z:rU
        adc #56
        sta z:rU
        bcc L701_
        inc z:rU+1
L701_:
        tya
        plp
        ; b5:7282 DEC <<1,S
        tsx
        dec a:$2101+1,x
        ; b5:7284 BNE b5_loc_726B
        bne b5_loc_726B
        ; b5:7286 LEAS <<4,S
        plx
        plx
        plx
        plx
        ; b5:7288 PULS U,PC
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts
