; PC Engine hardware addresses. MPR0 = $FF maps the I/O page to $0000, so every access must be absolute (a:)
VDC_REG  = $0000        ; write: register number, read: status
VDC_LO   = $0002
VDC_HI   = $0003
VCE_ADR  = $0402
VCE_DAT  = $0404
VCE_CTL  = $0400
PSG_SEL  = $0800
PSG_MAIN = $0801
PSG_FLO  = $0802
PSG_FHI  = $0803
PSG_CTL  = $0804
PSG_PAN  = $0805
PSG_WAVE = $0806
PSG_NOISE= $0807
PSG_LFO  = $0809
TIM_CNT  = $0C00
TIM_CTL  = $0C01
PAD      = $1000
IRQ_OFF  = $1402
IRQ_ACK  = $1403
; VRAM layout (word addresses): $0000 tile map, $0400 sprite table, $0800 sprite variants, $1000 tiles, $3000 mirrored tiles, $4000 sprites
VR_SATB  = $0400
VR_VARI  = $0800
VR_TILE  = $1000
VR_FLIP  = $3000
VR_SPR   = $4000
BIAS     = $50          ; translated pointer registers hold address - BIAS
.macro  vreg n          ; select a VDC register; interrupt handlers restore the selection from vdc_sel
        lda #n
        sta vdc_sel
        sta a:VDC_REG
.endmacro
.macro  vset n, v       ; only while interrupts are off
        st0 #n
        st1 #<(v)
        st2 #>(v)
.endmacro
