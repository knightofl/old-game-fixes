; Video, hand written - title picture

; Title page (b0:4A97): loads everything, the picture appears with title_bg_draw
title_bg_blank:
        io_on
        jsr display_off
        lda #<VR_FONT
        sta z:kq
        lda #>VR_FONT
        sta z:kq+1
        lda #<FONTBANK          ; the texts below the picture; first bank of the font
        ldx #(FONT_N * 32 + 255) / 256; number of pages to copy
        jsr copy_blk
        lda #1
        sta font_ok             ; the font is in VRAM: text_page can work
        lda #<VR_TPAT           ; destination of the dragon patterns
        sta z:kq
        lda #>VR_TPAT
        sta z:kq+1
        lda #<TITLEBANK         ; first bank of the title data
        ldx #102                ; pages: patterns and letters
        jsr copy_blk            ; dragon patterns, then letters: one block in ROM and VRAM
        jsr txt_reset
        jsr page_home
        lda #2                  ; 2 = title
        sta vmode
        sta ttl_new             ; not read any more
        stz win_ok
        jmp io_restore
; Dragon: ready made map of 30 x 26 cells
title_bg_draw:
        io_on
        lda #<TITLEBANK+3       ; map of the dragon behind the patterns; $4000
        tam #$04
        lda #<TITLE_MAP         ; $4600
        sta z:kp
        lda #>TITLE_MAP
        sta z:kp+1
        cla
        sta z:ki
@row:   lda z:ki                ; address of the row
        lsr a                   ; row * 64 as in text_page
        lsr a
        sta z:kq+1
        lda z:ki
        lsr a                   ; b1-0 of the row
        ror a
        ror a
        and #$C0                ; low byte of the row address
        inc a                   ; column 1
        sta z:kq
        jsr vram_at
        ldx #30                 ; 30 cells
        cly
@c:     lda (kp),y              ; pattern number, counted from 0
        clc
        adc #<(VR_TPAT >> 4)
        sta a:VDC_LO
        iny
        lda (kp),y
        adc #>(VR_TPAT >> 4)    ; palette in b15-12
        sta a:VDC_HI
        iny
        dex
        bne @c
        clc
        lda z:kp                ; 60 bytes per row
        adc #60
        sta z:kp
        bcc :+
        inc z:kp+1
:       inc z:ki
        lda z:ki
        cmp #26                 ; 26 rows
        bne @row
        jmp io_restore
; The letters are sprites of 32 x 32 in front of the dragon, so that both keep 16 colours
title_letters_draw:
        io_on
        jsr sat_home            ; the table is written from its start
        clx
        ldy #TITLE_LET          ; number of sprites
@s:     lda title_sat,x         ; y
        sta a:VDC_LO
        lda title_sat+1,x
        sta a:VDC_HI
        lda title_sat+2,x       ; x
        sta a:VDC_LO
        lda title_sat+3,x
        sta a:VDC_HI
        cla                     ; pattern = VR_TSPR / 32 + block * 8
        sta z:kt
        lda title_sat+4,x       ; 32 x 32 = 8 units of the pattern number
        asl a                   ; * 2
        asl a                   ; * 4
        asl a                   ; * 8, the carry goes into kt
        rol z:kt
        clc
        adc #<(VR_TSPR >> 5)    ; plus the first pattern of the letters
        sta a:VDC_LO
        lda z:kt
        adc #>(VR_TSPR >> 5)    ; high byte with the carry
        sta a:VDC_HI
        lda title_sat+5,x       ; palette of this letter group
        ora #$88                ; in front, palette from the table
        sta a:VDC_LO
        lda #$11                ; 32 x 32
        sta a:VDC_HI
        txa
        clc
        adc #6                  ; 6 bytes per sprite
        tax
        dey
        bne @s
        jmp io_restore
