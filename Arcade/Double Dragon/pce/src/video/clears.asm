; Video, hand written - clears

; The arcade clears $0020-$0E72 at power on. Here the stack ($0100-$01FF is $2100) and the kernel's zero page must stay
clear_zp_tail:                  ; $0020-$0E72 without the stack and the bytes of the kernel
        ldx #$20
@z:     stz z:0,x
        inx
        cpx #$D0                ; $D0-$FF belong to the kernel
        bne @z
        stz a:$0281
        tii $0281, $0282, $0E72-$0281; first byte copied upwards = fill
        rts
; Text layer, a RAM copy at the arcade address $1800
clear_fg_vram:
        pha                     ; the caller expects its registers back
        phx
        phy
        stz a:fg_vram           ; first byte 0
        tii fg_vram, fg_vram+1, $07FF; overlapping copy = fill 2 KB with 0
        ply
        plx
        pla
        rts
clear_bg_vram:                  ; from now on a page without a map
        pha
        io_on                   ; the caller is game code
        jsr text_mode
        jsr io_restore
        pla
        rts
; No objects: the list of the game and the sprite tables
clear_sprites:
        pha
        io_on
        stz draw_list_n+R
        stz player1+R
        jsr spr_reset           ; both tables, cache emptied
        io_off
        pla
        rts
display_off:                    ; at the next vertical blank
        lda #$08                ; control register: only the interrupt stays on
        sta cr_want
        jsr wait_vbi
        rts
; Before cli in boot nobody counts frames
wait_vbi:                       ; also works while interrupts are still off
        php
        pla
        and #4                  ; b2 of P = interrupts off
        bne :+
        jmp wait_vb
:       rts
; Two register writes: 0 = write address, 2 = data
vram_at:                        ; kq = VRAM address, then ready for data
        vreg 0
        lda z:kq
        sta a:VDC_LO
        lda z:kq+1
        sta a:VDC_HI
        vreg 2
        rts
; Used for the font and the title picture, with the picture off
copy_blk:                       ; bank A, X = pages of 256 bytes from $4000 -> VRAM kq
        tam #$04                ; $4000
        pha
        phx
        jsr vram_at
        plx
        stz ramcopy+1           ; source
        lda #$40
        sta ramcopy+2
        lda #32                 ; 32 bytes per step, so that interrupts are not held up
        sta ramcopy+5
        stz ramcopy+6           ; length, high byte
@p:     ldy #8                  ; 8 x 32 = 256
@c:     jsr ramcopy             ; the address in VRAM counts on by itself
        clc
        lda ramcopy+1
        adc #32
        sta ramcopy+1
        dey
        bne @c
        inc ramcopy+2           ; next page
        dex
        beq @done
        lda ramcopy+2
        cmp #$60                ; end of the 8 KB window
        bne @p
        lda #$40
        sta ramcopy+2
        pla                     ; next ROM bank
        inc a
        tam #$04
        pha
        bra @p
@done:  pla
        rts
; Map: 2048 cells with the empty pattern
clear_bat:
        stz z:kq
        stz z:kq+1
        jsr vram_at
        ldx #8                  ; 8 x 256
        cly
@l:     st1 #<BLANK             ; low byte of the map word
        st2 #>BLANK             ; high byte: written to the VRAM
        dey                     ; 256 words
        bne @l
        dex
        bne @l
        rts
