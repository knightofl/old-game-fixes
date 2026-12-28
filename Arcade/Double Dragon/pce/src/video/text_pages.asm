; Video, hand written - pages of text

; Text pages use the background; in play the same text is shown with sprites, since the map needs the background
text_mode:                      ; font into VRAM, empty map
        lda vmode
        bne @load               ; coming from the map or the title: patterns must be loaded
        lda font_ok
        beq @load               ; 0 after the map has used that part of the VRAM
        jmp text_page
@load:  jsr display_off         ; loading takes longer than a vertical blank
        stz vmode
        lda #1
        sta font_ok
        stz win_ok              ; the map must be drawn anew next time
        lda #<VR_FONT
        sta z:kq
        lda #>VR_FONT
        sta z:kq+1
        lda #<FONTBANK
        ldx #(FONT_N * 32 + 255) / 256; pages of 256 bytes
        jsr copy_blk
        jsr txt_reset           ; no text sprites
        jsr page_home
        ; falls into text_page
; Rows 2-29 of the arcade text layer, columns 1-30; every cell is written every time
text_page:                      ; text layer -> map cells
        lda #<FONTBANK+2        ; index tables behind the font (offset $800 of the third bank)
        tam #$08                ; $6000
        lda #2
        ldx vmode               ; title: only the lines below the picture
        beq :+
        lda #26                 ; the dragon keeps its cells
:       sta z:ki
@row:   lda z:ki                ; VRAM: row * 64 + 1; address of the row in the map
        lsr a
        lsr a
        sta z:kq+1
        lda z:ki                ; b1-0 of the row into b7-6
        lsr a
        ror a
        ror a
        and #$C0
        inc a                   ; column 1
        sta z:kq
        jsr vram_at
        lda z:ki                ; address in the text layer: 2 bytes per character, 64 per row
        lsr a
        lsr a                   ; row / 4 = page
        clc
        adc #>(fg_vram+R)       ; the copy lies at $1800 + R
        sta z:kp+1
        lda z:ki
        lsr a                   ; row * 64, low byte
        ror a
        ror a                   ; b1-0 of the row are in b7-6 now
        and #$C0
        ora #2                  ; column 1
        sta z:kp
        clc
        adc #60                 ; 30 columns
        sta z:kn
@c:     lda (kp)                ; attribute: b7-5 colour, b1-0 high part of the character
        sta z:kt
        inc z:kp
        lda (kp)
        tax
        lda z:kt                ; character 0-1023
        and #3
        clc
        adc #>fontidx_lo
        sta z:kr+1
        stz z:kr
        txa                     ; low part
        tay
        lda (kr),y              ; VR_FONT / 16 = $0100; character -> pattern number (equal patterns exist once), low byte
        sta a:VDC_LO
        lda z:kr+1              ; table of the high bytes
        clc
        adc #4
        sta z:kr+1
        lda z:kt                ; colour
        lsr a                   ; shift b7-5 down to b2-0
        lsr a
        lsr a
        lsr a
        lsr a
        tax                     ; colour 0-7
        lda (kr),y              ; high part of the pattern number
        clc
        adc txtpal,x            ; pattern + $100, palette 8-15
        sta a:VDC_HI
        inc z:kp
        lda z:kp
        cmp z:kn                ; end of the row
        bne @c
        inc z:ki
        lda z:ki
        cmp #30                 ; 30 rows
        bne @row
        rts
; High byte of a map cell for text colour 0-7
txtpal: .byte $81,$91,$A1,$B1,$C1,$D1,$E1,$F1
; The first column and the first two rows of the arcade are not shown
page_home:
        lda #8
        sta bxr
        stz bxr+1
        lda #16
        sta byr
        jsr spr_reset
        jmp clear_bat
