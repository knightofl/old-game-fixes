; Video, hand written - staff roll

; Start of the ending text (b3:7620)
credits_clear:
        stz a:fg_vram
        tii fg_vram, fg_vram+1, $07FF; text layer empty
        io_on
        lda vmode
        cmp #1                  ; is the map mode on
        beq :+
        jsr map_mode
        bra @go
:       jsr display_off
@go:    jsr spr_reset
        jsr clear_bat           ; black page
        jsr txt_reset
        stz win_ok
        stz novr
        lda #$10                ; first line of the text
        sta crow                ; rows are numbered from $0100
        sta view_x+R            ; the arcade counts the 16 tiles of a row in this variable; this is the value its loop leaves
        stz crow+1
        jmp io_restore
; The staff roll moves upwards; one row of tiles is drawn when it comes in at the bottom
credits_scroll_write:
        io_on
        lda #8
        sta bxr
        stz bxr+1
        clc
        lda view_y+R+1          ; scroll register
        adc #16
        sta byr
        lda view_y+R            ; row that comes in at the bottom: (view_y + 240) / 16
        sta z:kx+1
        clc
        lda view_y+R+1
        adc #240
        bcc :+                  ; carry
        inc z:kx+1
:       ldx #4
@d:     lsr z:kx+1              ; / 16
        ror a
        dex
        bne @d
        cmp crow                ; not yet
        bcc @out
        lda crow
        jsr credit_row
        inc crow                ; next row
@out:   jmp io_restore
; The rows have been put in order when the data was made: attribute, 16 tiles
credit_row:                     ; A = row (from 16)
        sta ty                  ; the table begins with row 0, the roll with row 16
        cmp #144                ; 9 pages of 16 rows
        bcc :+
        rts
:       sta z:kx                ; 17 bytes per row
        stz z:kx+1
        ldx #4
@m:     asl a                   ; row * 16
        rol z:kx+1
        dex
        bne @m
        clc
        adc z:kx                ; + row; low byte of row * 17
        bcc :+
        inc z:kx+1              ; carry
        clc
:       adc #<staffrows         ; plus the start of the table
        sta crp
        lda z:kx+1              ; high byte
        adc #>staffrows
        sta crp+1
        lda ty                  ; rows run downwards here
        eor #$0F
        sta ty
        lda #1                  ; tiles 1-16
        sta tcnt
@t:     lda crp
        sta z:kp
        lda crp+1
        sta z:kp+1
        lda (kp)                ; attribute = high byte
        sta z:kt+1
        ldy tcnt
        lda (kp),y              ; tile
        sta z:kt
        dey
        cpy #11                 ; b3:7654 corrects the tile behind STAFF
        bne :+
        lda ty
        cmp #16 ^ 15            ; row 16
        bne :+
        lda #$55                ; other colour and page
        sta z:kt+1
:       sty tx
        stz tx+1
        jsr ram_word            ; draw it
        inc tcnt
        lda tcnt
        cmp #17
        bne @t
        rts
