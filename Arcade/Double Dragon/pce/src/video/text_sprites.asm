; Video, hand written - text over the map: sprites of 32 x 16 (4 x 2 characters)

txt_reset:
        ldx #NTXT-1
        lda #$FF                ; $FF = sprite is not in use
@l:     sta ts_pal,x
        dex
        bpl @l
        ldx #111
@h:     stz blk_h,x             ; unknown contents
        dex
        bpl @h
        stz txt_end
        stz txt_tail
        stz txt_max
        rts
txt_scan:                       ; look at A pairs of rows for changes
        sta z:kn
@r:     lda txt_row             ; goes round over all pairs
        inc a
        cmp #14
        bcc :+
        cla
:       sta txt_row
        asl a                   ; kp = text layer + (row pair + 1) * 128; 8 groups per pair
        asl a
        asl a
        sta z:ki                ; block number
        lda txt_row             ; first text row of the pair
        inc a                   ; pair + 1: the first two rows are not shown
        lsr a                   ; 64 bytes per row: / 4 with the rotation below
        ora #>(fg_vram+R)
        sta z:kp+1
        cla                     ; the bit that fell out
        ror a
        sta z:kp                ; low byte of the address
        lda #8                  ; 8 groups
        sta z:kn+1
@b:     ldx #4                  ; CREDIT (columns 11-19 of the last row) is left out: too many sprites on the line; characters looked at in the group
        lda z:ki
        cmp #106
        bcc :+
        cmp #107                ; completely left out
        beq @same
        cmp #108
        beq @same
        cmp #106
        bne :+
        dex                     ; half of the group
:       stx txt_w
        stz z:kk                ; colours in use
        stz z:kt                ; checksum
        ldy #0
        jsr txt_four            ; upper row
        ldy #64                 ; lower row
        jsr txt_four
        ldx z:ki
        lda z:kk                ; no character: checksum 0 is right
        beq :+
        lda z:kt
        bne :+
        inc a                   ; never 0 when there is something
:       cmp blk_h,x             ; as before
        beq @same
        sta blk_h,x
        jsr txt_block           ; draw it
@same:  clc
        lda z:kp                ; 4 characters further
        adc #8                  ; 4 x 2 bytes
        sta z:kp
        inc z:ki                ; next group
        dec z:kn+1              ; groups of this pair
        bne @b
        dec z:kn                ; pairs of this call
        bne @r
        rts
txt_four:
        ldx txt_w
@c:     lda (kp),y              ; attribute
        sta z:kt+1
        iny
        lda (kp),y              ; character
        iny
        cmp #0                  ; character 0
        bne @some
@z:     lda z:kt+1
        and #7                  ; of page 0: empty
        beq @n
        cla
        bra @u
@some:  cmp #$62                ; frame around the picture
        bne @u
        lda z:kt+1
        and #7
        beq @n
        lda #$62
@u:     eor z:kt                ; checksum = (checksum xor tile) + attribute, then turned left; mixing
        clc
        adc z:kt+1
        sta z:kt
        phx
        lda z:kt+1              ; colour 0-7
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        tax
        lda bitn,x
        tsb z:kk                ; mark it
        plx
@n:     asl z:kt                ; position counts too; empty: only turn
        bcc :+
        inc z:kt
:       dex                     ; next character
        bne @c
        rts
bitn:   .byte 1,2,4,8,16,32,64,128
; Every colour of a group needs a sprite of its own
txt_block:                      ; block ki with the colours kk
        ldx #NTXT-1
@l:     lda ts_pal,x            ; its sprites: draw again or give up
        bmi @n                  ; free
        lda ts_key,x
        cmp z:ki                ; sprite of this group
        bne @n
        lda ts_pal,x
        and #7                  ; b5, b6: see txt_draw
        tay
        lda bitn,y              ; its colour
        bit z:kk
        beq @drop               ; is not there any more
        trb z:kk                ; done
        phx
        jsr txt_draw            ; new contents
        plx
        bra @n
@drop:  lda #$FF
        sta ts_pal,x
@n:     dex
        bpl @l
@more:  lda z:kk                ; colours without a sprite; the rest needs new sprites
        beq @done
        clx
@fr:    lda ts_pal,x            ; look for a free one
        bmi @got
        inx
        cpx #NTXT
        bne @fr
        rts                     ; none: this text is not shown
@got:   cly
@bit:   lda bitn,y              ; lowest colour
        bit z:kk
        bne :+
        iny
        bra @bit
:       trb z:kk
        lda z:ki
        sta ts_key,x            ; the sprite belongs to the group
        tya
        sta ts_pal,x
        jsr txt_draw
        bra @more
@done:  ldx #NTXT               ; highest sprite in use + 1
@mx:    lda ts_pal-1,x
        bpl :+
        dex
        bne @mx
:       stx txt_max
        rts

txt_draw:                       ; compose the 8 characters of colour ts_pal,x of block kp into slot X
        phx
        lda ts_pal,x            ; colour
        asl a
        asl a
        asl a
        asl a
        asl a
        sta z:kj                ; colour bits of the characters
        stz z:kq                ; no half is used yet
        stz txbuf               ; empty pattern
        tii txbuf, txbuf+1, 255
        lda #<FONTBANK+2        ; character -> pattern tables
        tam #$08                ; $6000
        clx                     ; character 0-7
@ch:    txa
        and #3                  ; column
        cmp txt_w
        bcs @nx                 ; not wanted
        txa
        asl a                   ; 2 bytes per character
        cpx #4
        bcc :+                  ; second row: 64 bytes further
        adc #55                 ; + 56 (carry is set)
:       tay
        lda (kp),y
        sta z:kt+1
        eor z:kj                ; other colour
        and #$E0                ; b7-5
        bne @nx
        iny
        lda (kp),y
        tay
        lda z:kt+1              ; character as in text_page
        and #3
        clc
        adc #>fontidx_lo
        sta z:kr+1
        stz z:kr
        lda (kr),y              ; pattern number
        sta z:kt
        lda z:kr+1
        clc
        adc #4
        sta z:kr+1
        lda (kr),y
        ora z:kt                ; pattern 0 = empty
        beq @nx                 ; empty character
        lda (kr),y              ; pattern address: number * 32 in the font
        sta z:kt+1
        jsr txt_char            ; copy its dots
        lda #$20                ; b5: left half is used
        pha
        txa
        and #2                  ; columns 2 and 3
        cmp #2
        pla
        bcc @hf
        asl a                   ; b6: right half
@hf:    tsb z:kq
@nx:    inx                     ; next character
        cpx #8
        bne @ch
        plx
        phx
        lda ts_pal,x            ; keep in the entry which halves are used
        and #7
        ora z:kq
        sta ts_pal,x
        stz z:kq                ; slot * 128 words; VRAM address of the slot
        txa
        lsr a
        ror z:kq
        clc
        adc #>VR_TXT
        sta z:kq+1
        jsr vram_at
        tia txbuf, VDC_LO, 256  ; 4 planes of 32 x 16 dots: 128 words
        plx
        rts
; The font has background patterns (planes 0/1 and 2/3 in pairs); sprites need plane after plane, 16 dots per word
txt_char:                       ; number kt, position X
        phx
        lda z:kt+1              ; bank = number / 256 (32 bytes each)
        clc
        adc #<FONTBANK
        tam #$04                ; $4000
        lda z:kt
        stz z:kt+1
        ldy #5
@s:     asl a                   ; * 32
        rol z:kt+1
        dey
        bne @s
        sta z:kr
        lda z:kt+1
        ora #$40
        sta z:kr+1
        lda chdst,x             ; destination of plane 0; column and row inside the sprite
        tax
        cly
@row:   lda (kr),y              ; plane 0
        sta txbuf,x
        iny
        lda (kr),y              ; plane 1
        sta txbuf+32,x
        tya
        clc
        adc #15                 ; planes 2 and 3 are 16 bytes behind
        tay
        lda (kr),y
        sta txbuf+64,x
        iny
        lda (kr),y
        sta txbuf+96,x
        inx                     ; next row: words
        inx
        tya
        sec
        sbc #15                 ; back
        tay
        cpy #16                 ; 8 rows
        bne @row
        plx
        rts
; Offset in txbuf of character 0-7: the left one of a pair is the high byte, the right pair lies 128 bytes behind
chdst:  .byte 1,0,129,128,17,16,145,144

txt_sat:                        ; text sprites come first in the table: in front of everything
        stz sat_n               ; the table starts anew
        jsr sat_home
        lda txt_end
        clx
; Also used to put further texts behind the figures
txt_put:                        ; text sprites X to A - 1
        sta z:kn
@l:     cpx z:kn
        bcs @done
        lda ts_pal,x
        bmi @hid
        and #$60                ; empty halves would count for the 16 cells of a line: b5 left, b6 right half is used
        beq @hid
        sta z:kt
        lda ts_key,x            ; number of the group
        and #$78                ; pair of rows * 8
        asl a                   ; * 16 lines
        clc
        adc #64                 ; 64 = first line
        sta a:VDC_LO
        cla                     ; the carry
        adc #0
        sta a:VDC_HI
        lda ts_key,x
        and #7                  ; column of the group
        asl a
        asl a
        asl a
        asl a
        asl a                   ; * 32 dots
        clc
        adc #24                 ; 32 = left edge, less 8; at most 248
        ldy #0                  ; pattern of the left half
        bbr6 kt, @lh            ; left half only
        bbs5 kt, @lh            ; both
        ldy #2                  ; right half only: next cell, 16 dots further
        clc
        adc #16
@lh:    sta a:VDC_LO
        cla                     ; the carry
        adc #0
        sta a:VDC_HI
        sty z:kt+1
        txa
        asl a
        asl a
        clc                     ; slot * 4
        adc #<(VR_TXT >> 5)
        ora z:kt+1              ; slots start at multiples of 4
        sta a:VDC_LO
        lda #>(VR_TXT >> 5)
        sta a:VDC_HI
        lda ts_pal,x            ; in front, palettes 8-15: text colours
        and #7
        ora #$88
        sta a:VDC_LO
        lda z:kt
        cmp #$60                ; both halves: 32 dots wide, else 16
        cla
        adc #0
        sta a:VDC_HI
        bra @n
@hid:   st1 #0                  ; empty place
        st2 #0
        st2 #0
        st2 #0
        st2 #0
@n:     inx                     ; next one
        inc sat_n
        bra @l
@done:  rts
