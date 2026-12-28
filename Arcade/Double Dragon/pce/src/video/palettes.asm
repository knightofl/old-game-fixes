; Video, hand written - palettes: RAM shadow 1000-11FF green red, 1200-13FF blue

; The game writes the palette RAM of the arcade in RAM; rows that have changed are converted to the 9 bit colours of the PC Engine
pal_upload:
        ldx #23
@l:     lda paldirty,x          ; changed
        beq @n
        jsr pal_row
@n:     dex
        bpl @l
        rts
pal_upload_all = pal_upload
pal_row:stz paldirty,x          ; X = row, kept
        phx
        txa
        asl a                   ; row * 16 = offset
        asl a
        asl a
        asl a
        sta z:kp
        sta z:kq
        lda #>(palette_lo+R)    ; page of rows 0-15
        cpx #16                 ; second page: background rows
        bcc :+
        inc a
:       sta z:kp+1
        clc
        adc #2                  ; blue parts lie $200 behind
        sta z:kq+1
        cpx #8                  ; rows 0-7: text
        bcc @text
        cpx #16                 ; rows 8-15: objects
        bcs @bg
        lda #1                  ; sprites 0-7; $100: sprite palettes
        jsr @put
        lda vmode
        cmp #2                  ; only for the title
        bne @x
        plx
        phx
        cpx #8
        bne @x
        lda #$F0                ; title: the sprite part of the dragon is drawn with background palette 15; $F0: background palette 15
        ldx #0
        jsr @go
        bra @x
@bg:    cla                     ; background 0-7; $000: background palettes
        jsr @put
        lda vmode
        cmp #2
        bne @x
        plx
        phx
        cpx #16                 ; row 0 of the background flashes on the title page
        bne @x
        stz a:VCE_ADR           ; title: colour TITLE_BACK is the backdrop
        stz a:VCE_ADR+1
        ldy #TITLE_BACK         ; its colour TITLE_BACK becomes colour 0, the backdrop
        jsr @one
        lda #TITLE_BACK         ; and colour 0 takes the other place, because the patterns have the two exchanged
        sta a:VCE_ADR
        stz a:VCE_ADR+1
        cly
        jsr @one
@x:     plx
        rts
; Colour Y of the row to the colour address set before
@one:   lda (kp),y
        tax
        lda (kq),y              ; blue, 4 bits
        lsr a                   ; the lowest bit is lost
        and #7
        ora grlo,x              ; green and red from tables
        sta a:VCE_DAT
        lda grhi,x              ; b8 = highest bit of green
        sta a:VCE_DAT+1
        rts
@text:  lda #1                  ; text colours: sprites 8-15 and background 8-15
        jsr @puth
        plx
        phx
        cpx #7                  ; row 7 is not used by the texts of the title page
        bne :+
        lda vmode
        cmp #2
        beq @x                  ; its background palette belongs to the dragon
:       cla
        jsr @puth
        bra @x
@puth:  tax
        lda z:kp                ; palettes 8-15 of the group
        ora #$80
        bra @go
@put:   tax
        lda z:kp                ; palettes 0-7 of the group
        and #$7F
@go:    sta a:VCE_ADR           ; colour address = palette * 16
        stx a:VCE_ADR+1
        ldy #0
@c:     lda (kp),y              ; GGGGRRRR
        tax
        lda (kq),y              ; ----BBBB
        lsr a
        and #7
        ora grlo,x
        sta a:VCE_DAT
        lda grhi,x
        sta a:VCE_DAT+1
        iny
        cpy #16                 ; 16 colours
        bne @c
        rts
; GGGGRRRR -> G G G R R R B B B: low byte with b7-6 green, b5-3 red
grlo:   .repeat 256, i
        .byte <((((i >> 5) & 7) << 6) | (((i >> 1) & 7) << 3))
        .endrepeat
; b8 = highest bit of green
grhi:   .repeat 256, i
        .byte (i >> 7) & 1
        .endrepeat

; As $EE30: choose set 0 of each group and load all of it
palette_sets_init:
        stz z:pal_set_spr
        stz z:pal_set_fg
        stz z:pal_set_bg
        lda #$FF                ; "none loaded"
        sta z:pal_set_spr_old
        sta z:pal_set_fg_old
        sta z:pal_set_bg_old
; As $EE56: load the sets whose number has changed
palette_sets_load:
        lda z:pal_set_spr       ; objects
        cmp z:pal_set_spr_old
        beq :+
        sta z:pal_set_spr_old
        ldx #8                  ; rows 8-15
        ldy #0                  ; set numbers in palsets: 6 sets for objects
        jsr pal_set
:       lda z:pal_set_fg        ; text
        cmp z:pal_set_fg_old
        beq :+
        sta z:pal_set_fg_old
        ldx #0
        ldy #48                 ; 1 set for text, behind 6 x 8 numbers
        jsr pal_set
:       lda z:pal_set_bg        ; background
        cmp z:pal_set_bg_old
        beq :+
        sta z:pal_set_bg_old
        ldx #16
        ldy #56                 ; 13 sets for the background
        jsr pal_set
:       rts
pal_set:sty z:ki                ; set A of the group at Y -> 8 rows from row X; set number
        asl a                   ; 8 rows per set
        asl a
        asl a
        clc
        adc z:ki                ; plus the first row of the group in the table
        sta z:ki
        stx z:kj                ; X = row in the RAM copy of the palettes
        lda #8                  ; 8 rows
        sta z:kk
@r:     ldx z:ki
        ldy palsets,x           ; number of the row in palrows
        ldx z:kj
        jsr pal_copy
        inc z:ki
        inc z:kj                ; next row
        dec z:kk
        bne @r
        rts
pal_copy:                       ; row Y of the ROM -> palette row X of the shadow
        lda #1
        sta paldirty,x          ; to be converted by frame_end
        tya                     ; source = palrows + 32 * Y
        stz z:kp+1
        ldy #5                  ; shift left five times over 16 bits
@s:     asl a                   ; 32 bytes per row
        rol z:kp+1
        dey
        bne @s
        clc                     ; plus the start of the rows
        adc #<palrows
        sta z:kp
        lda z:kp+1              ; high byte
        adc #>palrows
        sta z:kp+1
        txa
        asl a                   ; destination: row * 16
        asl a
        asl a
        asl a
        sta z:kq
        sta z:kr
        lda #>(palette_lo+R)    ; page as in pal_row
        cpx #16
        bcc :+
        inc a
:       sta z:kq+1
        clc
        adc #2                  ; blue
        sta z:kr+1
        ldx #16
@c:     lda (kp)                ; 0000GGGG RRRRBBBB; the ROM has 0GRB words
        sta z:kt
        ldy #1
        lda (kp),y
        sta z:kt+1              ; green, blue
        and #$0F
        sta (kr)                ; blue
        lda z:kt+1              ; green in b3-0 of the high byte moves down
        lsr z:kt                ; shift 16 bits right, four times
        ror a
        lsr z:kt                ; 2
        ror a
        lsr z:kt                ; 3
        ror a
        lsr z:kt                ; 4: green next to red
        ror a
        sta (kq)                ; GGGGRRRR
        inc z:kq                ; next colour
        inc z:kr                ; the page never changes: a row does not cross it
        lda z:kp                ; next word
        clc
        adc #2
        sta z:kp
        bcc :+                  ; no carry
        inc z:kp+1
:       dex                     ; 16 colours
        bne @c
        rts
; As $E9CE: colours of the next area while the view moves on. Rows both sets have in common stay as they are, so running effects are not disturbed
bg_palette_change:              ; rows that differ between the sets bg_pal_cur and bg_pal_new
        lda bg_pal_new          ; new set
        asl a
        asl a
        asl a
        clc
        adc #56                 ; the background sets begin at 56
        sta z:ki
        lda bg_pal_cur          ; old set
        asl a
        asl a
        asl a
        clc
        adc #56
        sta z:kn
        lda #16                 ; first background row
        sta z:kj
@r:     ldx z:kn
        lda palsets,x
        ldx z:ki
        cmp palsets,x
        beq @n                  ; the same row
        ldy palsets,x
        ldx z:kj
        jsr pal_copy
@n:     inc z:ki
        inc z:kn
        inc z:kj
        lda z:kj
        cmp #24                 ; all eight
        bne @r
        rts

; The arcade empties these queues in its NMI: single colours of 4 bytes, rows of 34 bytes (address, 16 x 2 bytes)
pal_flush:                      ; queued colours and rows, last entry first (b0:4566)
@one:   lda pal_queue_n+R       ; single colours waiting
        beq @row
        dec a
        sta pal_queue_n+R
        asl a                   ; 4 bytes each
        asl a
        tax
        lda pal_queue+R,x       ; address, high byte first
        ora #>R
        sta z:kp+1
        lda pal_queue+R+1,x
        sta z:kp
        lda pal_queue+R+2,x     ; green and red
        sta (kp)
        lda pal_queue+R+3,x     ; blue
        jsr @mark               ; its row must be sent
        inc z:kp+1              ; blue lies $200 behind
        inc z:kp+1
        sta (kp)
        bra @one
@row:   lda pal_queue16_n+R     ; whole rows waiting
        beq @done
        dec a
        sta pal_queue16_n+R
        asl a                   ; 34 bytes each
        sta z:kr                ; 2 x number
        stz z:kr+1              ; kr = number * 34 + start of the queue
        asl a                   ; 16, 32 x number: 34 x number
        asl a
        asl a
        rol z:kr+1              ; the bits that fall out go into the high byte
        asl a
        rol z:kr+1
        clc
        adc z:kr                ; + 2 x number
        bcc :+
        inc z:kr+1
        clc                     ; carry must be clear for the next addition
:       adc #<pal_queue16
        sta z:kr                ; low byte of the entry
        lda z:kr+1
        adc #>(pal_queue16+R)   ; high byte, in the RAM of the port
        sta z:kr+1
        lda (kr)                ; address of the row
        ora #>R
        sta z:kp+1
        clc
        adc #2                  ; blue
        sta z:kq+1
        ldy #1                  ; second byte of the entry = low byte of the address
        lda (kr),y
        sta z:kp                ; pointer to green / red
        sta z:kq                ; pointer to blue
        iny
        jsr @mark               ; this row must be sent
        ldx #16                 ; 16 colours
@c:     lda (kr),y              ; green and red
        iny
        sta (kp)                ; store green / red
        lda (kr),y              ; blue
        iny
        sta (kq)                ; store blue
        inc z:kp                ; both pointers to the next colour
        inc z:kq
        dex
        bne @c
        bra @row                ; next entry of the queue
@done:  rts
@mark:  pha                     ; row of the address kp
        lda z:kp                ; row = address / 16
        lsr a
        lsr a
        lsr a
        lsr a
        ldx z:kp+1
        cpx #>(palette_lo+R)+1  ; second page
        bcc :+
        adc #15                 ; + 16
:       tax
        lda #1
        sta paldirty,x
        pla
        rts
