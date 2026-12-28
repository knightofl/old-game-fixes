; The sound driver writes to two SN76489 chips; this layer keeps their registers and plays them on the PSG.
; Register index = chip * 4 + channel (chip 0 = the 3.072 MHz one at $1000, chip 1 = the 1.536 MHz one at $0800).
        .segment "BSS"
sn_lo:  .res 8
sn_hi:  .res 8
sn_att: .res 8
sn_lat: .res 8                  ; +0 / +4: last tone register written on that chip
sn_noise:.res 1
sn_chip:.res 1
.export sn_lo, sn_hi, sn_att, sn_noise
        .segment "KERNEL"
sn1_write:                      ; A = byte for the chip, A survives
        ldy #4
        bra sn_write
sn2_write:
        ldy #0
sn_write:
        sty sn_chip
        tax
        bpl @data
        and #$60
        lsr a
        lsr a
        lsr a
        lsr a
        lsr a
        ora sn_chip
        tay
        txa
        bit #$10
        bne @vol
        cpx #$E0
        bcs @noise
        and #$0F
        sta sn_lo,y
        tya
        ldy sn_chip
        sta sn_lat,y
        txa
        rts
@vol:   and #$0F
        sta sn_att,y
        txa
        rts
@noise: and #$0F
        sta sn_noise
        txa
        rts
@data:  lda sn_lat,y
        tay
        txa
        and #$3F
        sta sn_hi,y
        txa
        rts

psg_init:
        lda #$FF
        sta a:PSG_MAIN
        stz a:PSG_LFO
        ldx #5
@ch:    stx a:PSG_SEL
        stz a:PSG_NOISE
        lda #$40                ; reset the wave pointer, then 32 samples of a square wave
        sta a:PSG_CTL
        stz a:PSG_CTL
        lda #$1F
        ldy #16
@w1:    sta a:PSG_WAVE
        dey
        bne @w1
        cla
        ldy #16
@w2:    sta a:PSG_WAVE
        dey
        bne @w2
        lda #$FF
        sta a:PSG_PAN
        dex
        bpl @ch
        lda #15
        ldx #7
@q:     sta sn_att,x
        dex
        bpl @q
psg_quiet:
        ldx #5
@c:     stx a:PSG_SEL
        lda #$80
        sta a:PSG_CTL
        dex
        bpl @c
        rts

; ---- sT = PSG period of the tone register Y at the slow clock
sn_period:
        lda sn_hi,y
        lsr a
        lsr a
        lsr a
        lsr a
        clc
        adc #>per_lo
        sta sP+1
        adc #4
        sta sJ+1
        lda sn_hi,y
        asl a
        asl a
        asl a
        asl a
        ora sn_lo,y
        sta sP
        sta sJ
        lda (sP)
        sta sT
        lda (sJ)
        sta sT+1
        rts
psg_update:
        ldx #5
@c:     stx a:PSG_SEL
        ldy psg_src,x
        cpx #5
        bne @tone
        lda sn_att+7
        cmp #15
        bcs @nonoise
        jsr sn_noise_rate       ; noise replaces the second oscillator of the effect voice
        ora #$80
        sta a:PSG_NOISE
        ldy #7
        bra @vol
@nonoise:
        stz a:PSG_NOISE
@tone:  jsr sn_period
        cpy #4
        bcs @slow
        lsr sT+1
        ror sT
        bcc @slow
        inc sT
        bne @slow
        inc sT+1
@slow:  lda sT
        sta a:PSG_FLO
        lda sT+1
        sta a:PSG_FHI
@vol:   lda sn_att,y
        tay
        lda psg_vol,y
        sta a:PSG_CTL
        dex
        bpl @c
        rts
; ---- A = PSG noise setting for the noise register: rate 3 follows tone 2 of the chip
sn_noise_rate:
        lda sn_noise
        and #3
        tay
        cmp #3
        beq @t
        lda noise_fix,y
        rts
@t:     ldy #6
        jsr sn_period
        lsr sT+1
        ror sT
        lda sT+1
        bne @low
        lda sT
        cmp #31
        bcs @low
        eor #31
        rts
@low:   cla
        rts
psg_src:.byte 1, 2, 4, 5, 0, 6
noise_fix:
        .byte 12, 0, 0
psg_vol:.repeat 15, I           ; 2 dB steps -> 1.5 dB steps
        .byte $80 | (31 - (I * 4 + 1) / 3)
        .endrepeat
        .byte $80
        .align 256
per_lo: .incbin "perlo.bin"
per_hi: .incbin "perhi.bin"
