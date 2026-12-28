; PC Engine hardware. The I/O page is mapped at $0000 between io_on and io_off only; arcade RAM is always visible at $2000 + address.
VDC_REG  = $0000                ; VDC (HuC6270): write = register number, read = status (b5 vertical blank)
VDC_LO   = $0002                ; VDC data, low byte
VDC_HI   = $0003                ; VDC data, high byte: starts the transfer to VRAM
VCE_CTL  = $0400                ; VCE (HuC6260): dot clock
VCE_ADR  = $0402                ; colour number 0-511, 16 bits
VCE_DAT  = $0404                ; colour G R B, 3 bits each, 16 bits
PSG_SEL  = $0800                ; PSG (HuC6280): channel 0-5 for the registers below
PSG_MAIN = $0801                ; main volume, left and right
PSG_FLO  = $0802                ; period, low 8 bits
PSG_FHI  = $0803                ; period, high 4 bits
PSG_CTL  = $0804                ; b7 on, b6 direct output, b4-0 volume
PSG_PAN  = $0805                ; volume left and right of the channel
PSG_WAVE = $0806                ; wave data, 5 bits; 32 values per wave
PSG_NOISE= $0807                ; b7 noise on (channels 4 and 5 only), b4-0 noise frequency
PSG_LFO  = $0809                ; low frequency oscillator, not used
TIM_CNT  = $0C00                ; timer: reload value, 1024 CPU cycles per step
TIM_CTL  = $0C01                ; timer: b0 = runs
PAD      = $1000                ; controller port: write b0 SEL, b1 CLR; read b3-0 = keys, 0 = pressed
IRQ_OFF  = $1402                ; interrupts switched off: b0 IRQ2, b1 VDC, b2 timer
IRQ_ACK  = $1403                ; any write takes back the timer interrupt
R        = $2000                ; R+x = RAM byte x, whatever is mapped at 0
; VRAM (word addresses)
VR_SATB  = $0800                ; sprite table, 256 words; $0000-$07FF = map of 64 x 32 cells
VR_TILE  = $0A00                ; 215 tiles of 64 words
VR_TXT   = $4000                ; 24 text sprites of 128 words
VR_SPR   = $4C00                ; sprite cache, blocks of 256 words
NBLK     = 51                   ; number of blocks in the sprite cache
VR_SATB2 = $7F00                ; second sprite table: the two take turns
NTXT     = 24                   ; number of text sprites
VR_FONT  = $1000                ; pages without a map
VR_TPAT  = $3C00                ; title: dragon
VR_TSPR  = $5000                ; title: letters
.macro  io_on
        lda #$FF                ; page $FF = hardware registers
        tam #$01                ; into $0000-$1FFF
.endmacro
.macro  io_off
        lda #$F8                ; page $F8 = work RAM
        tam #$01
.endmacro
.macro  vreg n                  ; select a VDC register; interrupts restore the selection from vdc_sel
        lda #n
        sta z:vdc_sel           ; remember it for the interrupt
        sta a:VDC_REG
.endmacro
.macro  farcall target, bank    ; call into another code segment; A, carry and the zero page registers pass, also on return
        tax
        tma #$20
        pha
        lda #<(bank)
        tam #$20
        inc a
        tam #$40
        txa
        jsr target
        jmp far_ret
.endmacro
BLANK    = $0090                ; empty background pattern (VRAM $0900)
TITLE_MAP = $4600
