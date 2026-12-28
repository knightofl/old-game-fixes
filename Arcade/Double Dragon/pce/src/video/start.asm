; Video, hand written - start

; Cold start, called by reset with interrupts off. Ends in the translated program behind the hardware set-up of the arcade ($8048)
boot:   io_on
        stz a:TIM_CTL           ; no sample timer
        lda #1
        sta a:IRQ_OFF           ; IRQ2 (CD-ROM) stays off, VDC and timer are allowed
        sta a:IRQ_ACK
        stz R+0                 ; take a waiting timer interrupt back
        tii R, R+1, $1FFF       ; clear all RAM (the stack is empty)
        lda a:VDC_REG
        clx                     ; reading the status clears it
@vdc:   lda vdc_init,x          ; table: register, low byte, high byte
        bmi @vd                 ; register number, $FF ends
        sta a:VDC_REG
        lda vdc_init+1,x        ; value, low byte
        sta a:VDC_LO
        lda vdc_init+2,x        ; high byte: the register takes it
        sta a:VDC_HI
        inx                     ; next register
        inx
        inx
        bra @vdc
@vd:    lda #0
        sta a:VCE_CTL           ; dot clock register
        ldx #7
@tc:    lda tia_code,x          ; copy routine with changeable addresses
        sta ramcopy,x           ; dot clock 5.37 MHz: 256 dots per line
        dex
        bpl @tc
        jsr black               ; tia $4000 -> VDC, 32 bytes, rts: must be in RAM because the addresses are changed
        lda #$00                ; empty pattern
        sta z:kq
        lda #$09
        sta z:kq+1
        jsr vram_at             ; all colours black
        ldx #16                 ; VRAM $0900
@em:    st1 #0
        st2 #0
        dex
        bne @em
        jsr snd_init            ; 16 words
        jsr spr_reset
        jsr text_mode
        io_off
        lda #$FF
        sta io_dsw0
        sta io_dsw1
        sta io_p1               ; both sprite tables empty
        sta io_p2               ; font and empty map
        lda #$F7                ; the game sees RAM at $0000 from now on
        sta io_extra            ; dip switches: factory setting, active low
        lda #$0C
        sta z:bank_shadow       ; no button pressed
        jsr setbank
        ldx #<$0EFF             ; all but b3: nothing on the other inputs, "sprite CPU stopped"
        stx z:rU
        ldx #>$0EFF             ; arcade bank register: bank 0, picture not turned, sprite CPU running
        stx z:rU+1
        jsr palette_sets_init
        cli                     ; U of the 6809: a defined value, never used
        jmp far_s_cf_8048
tia_code:
        tia $4000, VDC_LO, 32
        rts                     ; arcade colours into the RAM copy
; register, value: 240 x 224 picture, map of 64 x 32 cells
vdc_init:                       ; $8048: start page
        .byte 5, $08, 0
        .byte 6, 0, 0
        .byte 7, 0, 0
; VDC registers. Lines: 224 from line 23 + 2 on
        .byte 8, 0, 0
        .byte 9, $10, 0         ; control: vertical blank interrupt only, sprites and map off
        .byte 10, $02, $03
        .byte 11, $1D, $04      ; scroll X
        .byte 12, $02, $17      ; scroll Y
        .byte 13, $DF, $00      ; map of 64 x 32 cells
        .byte 14, $0C, 0        ; horizontal: sync width 2, start 2
        .byte 15, 0, 0          ; 30 cells = 240 dots
        .byte 19, <VR_SATB, >VR_SATB; vertical: sync 2, start $17
        .byte $FF               ; 224 lines
black:  stz a:VCE_ADR           ; end of the picture
        stz a:VCE_ADR+1         ; DMA: words upwards, no interrupt
        ldy #2                  ; address of the sprite table
        clx
@l:     stz a:VCE_DAT           ; colour address 0
        stz a:VCE_DAT+1
        inx                     ; 512 colours
        bne @l
        dey
        bne @l
        rts
