; Shao-lin's Road for the PC Engine: kernel and hand written parts. The game itself is translated from src/ (pce/gen).
        .setcpu "HuC6280"
        .macpack longbranch
        .include "hw.inc"
        .include "ram.inc"

        .import MAINBANK, TILEBANK, SPRBANK, MISCBANK, SOUNDBANK, MAPBANK
        .zeropage
; registers of the translated game code, saved by the vertical blank handler (main loop and handler share them)
rB:     .res 1                  ; 6809 B of the game (A stays in the CPU)
rRX:    .res 2                  ; 6809 X - $50
rRY:    .res 2                  ; 6809 Y - $50
rRU:    .res 2                  ; 6809 U - $50
rP:     .res 2                  ; pointer for indirect and far operands
rT:     .res 2                  ; scratch of the translated code
rJ:     .res 2                  ; jump target
rV:     .res 2                  ; scratch of the video writes
rW:     .res 2                  ; scratch of the video writes
rEnd:
; registers of the sound driver
sB:     .res 1                  ; the same set for the sound driver
sRX:    .res 2                  ; X - $50
sRY:    .res 2                  ; Y - $50
sRU:    .res 2                  ; U - $50
sP:     .res 2                  ; pointer
sT:     .res 2                  ; scratch, period for the PSG
sJ:     .res 2                  ; jump target
; kernel
vdc_sel:   .res 1               ; VDC register selected by the main program
vbl_busy:  .res 1               ; 1 = the work of a frame is running
snd_busy:  .res 1               ; 1 = a sound tick is running
snd_left:  .res 1               ; sound driver ticks still to run in this frame
ticks:     .res 1               ; counts vertical blanks and timer ticks
frames:    .res 1               ; counts every vertical blank
lost:      .res 2               ; frames skipped because the previous one was still being worked on
bxr_play:  .res 1               ; scroll value for the stage, set at line 32
pal_bank:  .res 1               ; arcade palette bank wanted
pal_cur:   .res 1               ; palette bank loaded
pad_now:   .res 1               ; I II SEL RUN U R D L (bits 0..7), 1 = pressed
pad_old:   .res 1               ; pad_now of the frame before
pad_new:   .res 1               ; pressed since the frame before
pad_p1:    .res 1               ; same bits as the arcade ports, 0 = pressed
pad_p2:    .res 1
pad_system:.res 1
paused:    .res 1               ; 1 = pause
col:       .res 1               ; column being copied
budget:    .res 1               ; columns still allowed in this frame
kt:        .res 2               ; kernel pointer: tile codes
ka:        .res 2               ; kernel pointer: tile attributes
.exportzp pad_p1, rB, sB, frames, lost, ticks, pal_bank, pad_system, paused, vbl_busy

        .segment "BSS"
dirty:  .res 32                 ; one flag per screen column of the tile map
digits: .res 6
.export dirty

        .segment "KERNEL"
; ---------------------------------------------------------------- reset
reset:  sei
        csh
        cld
        lda #$FF
        tam #$01
        lda #$F8
        tam #$02
        ldx #$FF
        txs
        stz a:TIM_CTL
        lda #7
        sta a:IRQ_OFF
        sta a:IRQ_ACK
        stz $2000               ; clear all RAM
        tii $2000, $2001, $1FFF
        stz a:VCE_ADR           ; everything black while the pictures are loaded
        stz a:VCE_ADR+1
        ldx #0
        ldy #2
@blk:   stz a:VCE_DAT
        stz a:VCE_DAT+1
        inx
        bne @blk
        dey
        bne @blk
        lda a:VDC_REG
        ldx #0
@vdc:   lda vdc_init,x
        bmi @vdone
        sta a:VDC_REG
        lda vdc_init+1,x
        sta a:VDC_LO
        lda vdc_init+2,x
        sta a:VDC_HI
        inx
        inx
        inx
        bra @vdc
@vdone: stz a:VCE_CTL           ; 5.37 MHz dots, 262 lines
        jsr psg_init
        jsr load_vram
        lda #<MAINBANK           ; the game: $4000-$DFFF
        tam #$04
        inc a
        tam #$08
        inc a
        tam #$10
        inc a
        tam #$20
        inc a
        tam #$40
; ---- what game_start ($6000) does after its hardware part
        ldx #0
@tq:    lda #$FF
        sta task_queue,x
        inx
        cpx #$40
        bne @tq
        ldx #$3F
@hs:    lda default_hiscores,x
        sta ranking_table,x
        dex
        bpl @hs
        ldx #3
@sc:    lda default_hiscores+4,x
        sta hi_score,x
        sta score,x
        dex
        bpl @sc
        lda #>task_queue
        sta task_wr
        sta task_rd
        lda #<task_queue
        sta task_wr+1
        sta task_rd+1
        lda #>snd_queue
        sta sndq_wr
        sta sndq_rd
        lda #<snd_queue
        sta sndq_wr+1
        sta sndq_rd+1
        ldx #dip_end-dip_init-1
@dip:   lda dip_init,x
        sta start_lives,x
        dex
        bpl @dip
        lda #1
        sta coin1_rate
        sta coin1_rate+1
        sta coin2_rate
        sta coin2_rate+1
        lda #$A5
        sta dsw2
        lda #$F0
        sta dsw3
        lda #6
        sta ctrl_shadow
        lda #$10                ; blank tile map
        ldx #0
@bl:    sta $3C00,x
        sta $3D00,x
        sta $3E00,x
        sta $3F00,x
        inx
        bne @bl
        ldx #31
@di:    sta dirty,x
        dex
        bpl @di
        lda #$FF
        sta pal_cur
        sta scroll_y
        lda #13
        sta a:TIM_CNT
        lda #1
        sta a:IRQ_OFF
        sta a:TIM_CTL
        vset 5, $08CC           ; screen on, both VDC interrupts
        st0 #0
        stz vdc_sel
        cli
        jmp main_loop

dip_init:                       ; $2A40-$2A4B as the arcade game sets them from its default switches
        .byte $03,$00,$FF,$00,$04,$01,$00,$07,$00,$00,$03
dip_end:
; register, value. 224 x 240 picture, map of 32 x 32 cells
vdc_init:
        .byte 5, <(0), >(0)
        .byte 6, <(64+32), >(64+32)
        .byte 7, <(16), >(16)
        .byte 8, <(0), >(0)
        .byte 9, <(0), >(0)
        .byte 10, <($0402), >($0402)
        .byte 11, <($061B), >($061B)
        .byte 12, <($1002), >($1002)
        .byte 13, <($00EF), >($00EF)
        .byte 14, <(4), >(4)
        .byte 15, <(0), >(0)
        .byte 19, <(VR_SATB), >(VR_SATB)
        .byte $FF

; ---------------------------------------------------------------- pictures into VRAM
.macro  copyvram bank, vram, count      ; count banks of 8 KB
        vset 0, vram
        st0 #2
        ldy #<bank
        ldx #count
        jsr copy_banks
.endmacro
copy_banks:
        tya
        tam #$04
        tia $4000, VDC_LO, $2000
        iny
        dex
        bne copy_banks
        rts
load_vram:
        vset 0, 0
        st0 #2
        ldx #0
        ldy #$10
@clr:   st1 #0
        st2 #0
        dex
        bne @clr
        dey
        bne @clr
        copyvram TILEBANK, VR_TILE, 2
        copyvram SPRBANK, VR_SPR, 4
        lda #<MISCBANK
        tam #$04
        inc a
        tam #$08
        vset 0, VR_FLIP
        st0 #2
        tia gfx_flips, VDC_LO, gfx_flips_end-gfx_flips
        vset 0, VR_VARI
        st0 #2
        tia gfx_vari, VDC_LO, gfx_vari_end-gfx_vari
        rts

; ---------------------------------------------------------------- interrupts
irq_vdc:
        pha
        phx
        phy
        lda a:VDC_REG
        bit #$20
        bne vblank
        bit #$04
        beq @out
        st0 #7                  ; line 32: below the status lines the stage scrolls
        lda bxr_play
        sta a:VDC_LO
        st2 #0
        lda vdc_sel
        sta a:VDC_REG
@out:   ply
        plx
        pla
        rti

vblank: vset 7, 16
        lda vdc_sel
        sta a:VDC_REG
        inc ticks
        inc frames
        stz a:TIM_CTL           ; eight sound ticks per frame, in step with the picture
        lda #1
        sta a:TIM_CTL
        lda #8
        sta snd_left
        lda vbl_busy
        beq @work
        inc lost
        bne @out
        inc lost+1
@out:   ply
        plx
        pla
        rti
@work:  inc vbl_busy
        lda #15                 ; arcade: row = line + scroll + 1, turned 90 degrees
        sec
        sbc scroll_y
        sta bxr_play
        cli
        ldx #rEnd-rB-1
@sav:   lda rB,x
        pha
        dex
        bpl @sav
        tma #$40                ; the sound or map bank may be in place of the game
        pha
        lda #<MAINBANK+4
        tam #$40
        jsr frame
        pla
        tam #$40
        ldx #0
@res:   pla
        sta rB,x
        inx
        cpx #rEnd-rB
        bne @res
        sei
        stz vbl_busy
        ply
        plx
        pla
irq_none:
        rti

irq_timer:
        pha
        phx
        phy
        sta a:IRQ_ACK
        inc ticks
        lda snd_left
        beq @out
        lda snd_busy
        bne @out
        dec snd_left
        inc snd_busy
        cli
        lda paused
        bne @idle
        tma #$40
        pha
        lda #<SOUNDBANK
        tam #$40
        jsr nmi_body
        pla
        tam #$40
        jsr psg_update
@idle:  sei
        stz snd_busy
@out:   ply
        plx
        pla
        rti

; ---------------------------------------------------------------- one frame, like irq_handler ($620D)
frame:  lda pal_bank
        cmp pal_cur
        beq :+
        jsr set_palettes
:       lda #12
        sta budget
        jsr update_map
        jsr read_pad
        lda paused
        beq :+
        rts
:       jsr snd_queue_to_nmi
        inc frame_count+1
        bne :+
        inc frame_count
:       jsr read_inputs
        lda main_state
        asl a
        tax
        lda main_state_tbl,x
        sta rJ+1
        lda main_state_tbl+1,x
        sta rJ
        jsr rcall_J
        jmp put_sprites

rcall_J:jmp (rJ+$2000)       ; absolute operand: the zero page lies at $2000
scall_J:jmp (sJ+$2000)
nmi_exit:
        rts

; ---- palettes of one of the six arcade banks: 256 tile and 256 sprite colours
set_palettes:
        lda pal_bank
        sta pal_cur
        tma #$04
        pha
        lda #<MISCBANK
        tam #$04
        lda pal_cur
        and #7
        asl a
        tax
        lda paltab,x
        sta ka
        lda paltab+1,x
        sta ka+1
        stz a:VCE_ADR
        stz a:VCE_ADR+1
        ldx #4
        cly
@l:     lda (ka),y
        sta a:VCE_DAT
        iny
        lda (ka),y
        sta a:VCE_DAT+1
        iny
        bne @l
        inc ka+1
        dex
        bne @l
        pla
        tam #$04
        rts

; ---- changed columns of the tile map (one arcade row of 32 cells = one screen column)
update_map:
        vreg 5
        st1 #$CC
        st2 #$08                ; address step 32
        ldx #31
@next:  lda dirty,x
        beq @skip
        stz dirty,x
        stx col
        jsr put_column
        ldx col
        dec budget
        beq @done
@skip:  dex
        bpl @next
@done:  rts
put_column:
        vreg 0
        lda #31
        sec
        sbc col
        sta a:VDC_LO
        st2 #0
        vreg 2
        lda col                 ; $3C00 / $3800 + column * 32
        lsr a
        lsr a
        lsr a
        ora #$3C
        sta kt+1
        and #$FB
        sta ka+1
        lda col
        asl a
        asl a
        asl a
        asl a
        asl a
        sta kt
        sta ka
        cly
@cell:  lda (ka),y
        tax
        and #$20
        bne @flip
        lda (kt),y
        sta a:VDC_LO
        lda bat_hi,x
        sta a:VDC_HI
@n:     iny
        cpy #32
        bne @cell
        rts
@flip:  lda (kt),y              ; mirrored cell: has its own picture at tile $300
        sax
        bit #$40
        bne @f1
        lda flip_tab,x
        beq @none
        bra @f2
@f1:    lda flip_tab+256,x
        beq @none
@f2:    sta a:VDC_LO
        lda (ka),y
        tax
        lda bat_hi,x
        and #$F0
        ora #3
        sta a:VDC_HI
        bra @n
@none:  stx a:VDC_LO
        lda (ka),y
        tax
        lda bat_hi,x
        sta a:VDC_HI
        bra @n

; ---- sprite list -> sprite table; the VDC fetches it at the next vertical blank
put_sprites:
        vreg 5
        st1 #$CC
        st2 #$00                ; address step 1
        vreg 0
        st1 #<VR_SATB
        st2 #>VR_SATB
        vreg 2
        clx
@spr:   lda sprite_buffer+1,x
        bne @on
        sta a:VDC_LO
        sta a:VDC_HI
        sta a:VDC_LO
        sta a:VDC_HI
        sta a:VDC_LO
        sta a:VDC_HI
        sta a:VDC_LO
        sta a:VDC_HI
        bra @nx
@on:    lda sprite_buffer+2,x   ; vertical position + 64
        clc
        adc #64
        sta a:VDC_LO
        cla
        rol a
        sta a:VDC_HI
        lda sprite_buffer+1,x   ; horizontal position - 17 + 32
        clc
        adc #15
        sta a:VDC_LO
        cla
        rol a
        sta a:VDC_HI
        lda sprite_buffer,x
        and #$0F
        cmp #5
        beq @c5
        cmp #6
        beq @c6
@norm:  lda sprite_buffer+3,x   ; pattern
        asl a
        sta a:VDC_LO
        cla
        rol a
        ora #>(VR_SPR >> 5)
        sta a:VDC_HI
@attr:  lda sprite_buffer,x
        tay
        and #$0F
        ora #$80
        sta a:VDC_LO
        tya
        eor #$40                ; bit 6 clear = turned upside down, bit 7 = mirrored
        and #$C0
        asl a                   ; mirrored -> carry, upside down -> bit 7
        bcc :+
        ora #$08
:       sta a:VDC_HI
@nx:    inx
        inx
        inx
        inx
        cpx #96
        bne @spr
        vreg 19                 ; (re)starts the transfer
        st1 #<VR_SATB
        st2 #>VR_SATB
        rts
@c5:    lda sprite_buffer+3,x   ; colours 5 and 6 make some pens transparent
        ldy #<(VR_VARI >> 5)
        cmp #$20
        beq @var
        ldy #<(VR_VARI >> 5)+2
        cmp #$23
        beq @var
        bra @norm
@c6:    lda sprite_buffer+3,x
        ldy #<(VR_VARI >> 5)+4
        cmp #$23
        bne @norm
@var:   tya
        sta a:VDC_LO
        lda #>(VR_VARI >> 5)
        sta a:VDC_HI
        bra @attr

; ---- joypad -> arcade ports. II = kick, I = jump, RUN = start / pause, SELECT = two player start
read_pad:
        lda pad_now
        sta pad_old
        lda #1
        sta a:PAD
        lda #3
        sta a:PAD
        jsr padwait
        lda #1
        sta a:PAD
        jsr padwait
        lda a:PAD
        asl a
        asl a
        asl a
        asl a
        sta pad_now
        stz a:PAD
        jsr padwait
        lda a:PAD
        and #$0F
        ora pad_now
        eor #$FF
        sta pad_now
        lda pad_old
        eor #$FF
        and pad_now
        sta pad_new
        lda pad_now             ; RUN + SELECT: reset
        and #$0F
        cmp #$0C
        bne :+
        sei
        jmp reset
:       cla                     ; arcade: left right up down kick jump
        bbr7 pad_now, :+
        ora #$01
:       bbr5 pad_now, :+
        ora #$02
:       bbr4 pad_now, :+
        ora #$04
:       bbr6 pad_now, :+
        ora #$08
:       bbr1 pad_now, :+
        ora #$10
:       bbr0 pad_now, :+
        ora #$20
:       eor #$FF
        sta pad_p1
        sta pad_p2
        lda #$FF
        sta pad_system
        lda main_state
        cmp #2
        beq @game
        cmp #1
        bne @r
        lda pad_new
        bbs3 pad_new, @one
        bit #$04
        beq @r
        lda #2                  ; no coins at home: starting brings its own credits
        sta credits
        lda #$EF
        sta pad_system
@r:     rts
@one:   lda #1
        sta credits
        lda #$F7
        sta pad_system
        rts
@game:  bbr3 pad_new, @r
        lda sub_state
        cmp #4
        beq @pau
        lda #$F7                ; other screens (name entry) keep the start button
        sta pad_system
        rts
@pau:   lda paused
        eor #1
        sta paused
        beq @r
        jmp psg_quiet
padwait:nop
        nop
        nop
        nop
        rts

; ---------------------------------------------------------------- stores into the tile map ($3800-$3FFF)
; Address = pointer register + BIAS form with Y; vput4/5/6 reach $400/$500/$600 lower. A and CPU X survive.
.macro  vputs name, reg, page
name:   phx
        pha
        tya
        clc
        adc reg
        sta rV
        lda reg+1
        adc #page
        sta rV+1
        jmp vput_go
.endmacro
        vputs vputX, rRX, $00
        vputs vputY, rRY, $00
        vputs vputU, rRU, $00
        vputs vput4X, rRX, $FC
        vputs vput4Y, rRY, $FC
        vputs vput4U, rRU, $FC
        vputs vput5X, rRX, $FB
        vputs vput5U, rRU, $FB
        vputs vput6X, rRX, $FA
vputP:  phx
        pha
        lda rP
        sta rV
        lda rP+1
        sta rV+1
vput_go:pla
        cmp (rV)                ; nothing to do if the cell already holds the value
        beq vput_same
        sta (rV)
        pha
        lda rV+1                ; column = address bits 5..9
        and #3
        asl a
        asl a
        asl a
        sta rW
        lda rV
        rol a
        rol a
        rol a
        rol a
        and #7
        ora rW
        tax
        lda #1
        sta dirty,x
        pla
vput_same:
        plx
        rts
vputYX: pha                     ; STY ,X
        clc
        lda rRY
        adc #BIAS
        pha
        lda rRY+1
        adc #0
        ldy #BIAS
        jsr vputX
        pla
        iny
        jsr vputX
        pla
        rts

; ---------------------------------------------------------------- hand written versions of game routines
mul8:   phx                     ; A * rB -> A (high), rB (low)
        sta rT
        cla
        ldx #8
        lsr rB
@l:     bcc :+
        clc
        adc rT
:       ror a
        ror rB
        dex
        bne @l
        plx
        rts

; ---- main loop: the entry's first byte is there, so its argument is too; read it again
task_arg_again:
        ldy #BIAS+1
        tax
        lda (rRX),y
        sta rB
        txa
        rts
; ---- null script pointers: an endless empty record instead of address 0
anim_null1:
        ldx #<(null1-BIAS)
        ldy #>(null1-BIAS)
        bra null_go
anim_null2:
        ldx #<(null2-BIAS)
        ldy #>(null2-BIAS)
        bra null_go
anim_null4:
        ldx #<(null4-BIAS)
        ldy #>(null4-BIAS)
null_go:lda rRY+1               ; pointer - BIAS: high byte $FF or 0 = address below $0150
        beq :+
        cmp #$FF
        bne :++
:       stx rRY
        sty rRY+1
:       rts
null1:  .byte 0,0,$80
        .dbyt null1
null2:  .byte 0,0,0,$80
        .dbyt null2
null4:  .byte 0,0,0,0,0,$80
        .dbyt null4
pitch_null:                     ; sound track without a pitch table: period 0
        lda sRU+1
        beq :+
        cmp #$FF
        bne :++
:       ldx #<(zero_byte-BIAS)
        stx sRU
        ldx #>(zero_byte-BIAS)
        stx sRU+1
:       rts
zero_byte:
        .res 64, 0

update_flip_screen:             ; $634C
        lda ctrl_shadow
        and #$FE
        sta ctrl_shadow
        rts
apply_flip_dip:                 ; $6350, no upside down screen at home
        lda rB
        sta ctrl_shadow
        rts
get_sprite_flip:                ; $8F92
        stz sprite_flip
        rts

swap_player_data:               ; $6E49
        ldx #$3F
@l:     lda lives,x
        ldy other_player_data,x
        sta other_player_data,x
        tya
        sta lives,x
        dex
        bpl @l
        rts

; ---- $7168: A:rB -> digits[6]
bin16_to_digits:
        sta rT+1
        ldx rB
        stx rT
        stz digits
        ldx #0
@d:     ldy #0
@s:     sec
        lda rT
        sbc pow10lo,x
        sta rP
        lda rT+1
        sbc pow10hi,x
        bcc @e
        sta rT+1
        lda rP
        sta rT
        iny
        bra @s
@e:     tya
        sta digits+1,x
        inx
        cpx #5
        bne @d
        rts
pow10lo:.byte <10000, <1000, <100, <10, <1
pow10hi:.byte >10000, >1000, >100, >10, >1

; ---- one cell to the right on the screen = arcade address - $20
x_right:pha
        sec
        lda rRX
        sbc #$20
        sta rRX
        bcs :+
        dec rRX+1
:       pla
        rts

draw_number:                    ; $71BD
        jsr bin16_to_digits
        clx                     ; first digit that is not a leading zero
@z:     lda digits,x
        bne @f
        inx
        cpx #5
        bne @z
@f:     stx rJ
        ldx #6
@c:     lda digit_attr
        ldy #BIAS
        jsr vput4X
        ldy rJ
        lda #$10
        cpy #6
        bcs :+
        lda digits,y
:       inc rJ
        ldy #BIAS
        jsr vputX
        jsr x_right
        dex
        bne @c
        rts

draw_ranking_step:              ; $73CF: byte at U + 1 in four cells, colour B; U advances
        lda rB
        pha
        ldy #BIAS
        lda (rRU),y
        inc a
        sta rB
        cla
        ldx rB
        bne :+
        inc a
:       jsr bin16_to_digits
        pla
        sta rB
        ldx #2
        stz rJ                  ; set after the first digit that counts
@c:     ldy #BIAS
        lda digits,x
        bne @on
        bit rJ
        bvs @on
        lda #$10
        jsr vputX
        bra @n
@on:    jsr vputX
        lda #$40
        sta rJ
        lda rB
        jsr vput4X
@n:     jsr x_right
        inx
        cpx #6
        bne @c
        inc rRU
        bne :+
        inc rRU+1
:       rts

; ---- draw one map column. col_no = map column 0..41, rRX = video address (true address, no BIAS)
draw_col:
        sta rT                  ; column number
        lda stage_x2            ; attribute
        lsr a
        tax
        lda stage_tile_attr_tbl,x
        sta rP
        tma #$40
        pha
        lda #<MAPBANK
        tam #$40
        jsr draw_col1
        pla
        tam #$40
        rts
draw_col1:
        ldx stage_x2
        lda stage_map_end_tbl+3,x
        sta rRU
        lda stage_map_end_tbl+2,x
        sta rRU+1
        lda #42                 ; rRU = end - 27 * (42 - column)
        sec
        sbc rT
        ldx #27
        stx rB
        jsr mul8x
        sta rP+1
        sec
        lda rRU
        sbc rB
        sta rRU
        lda rRU+1
        sbc rP+1
        sta rRU+1
        sec                     ; colour cells
        lda rRX
        sta rRY
        lda rRX+1
        sbc #4
        sta rRY+1
        clx
        ldy #26
@t:     lda (rRU),y
        sta (rRX)
        inc rRX                 ; a column never crosses a page
        lda rP
        sxy
        sta (rRY),y
        sxy
        inx
        dey
        bpl @t
        ldx stage_x2            ; mirrored cells
        lda stage_overlay_tbl+1,x
        sta rRU
        lda stage_overlay_tbl,x
        sta rRU+1
        lda rT
        asl a
        tay
        iny
        lda (rRU),y
        sta rJ
        dey
        lda (rRU),y
        sta rJ+1
        lda rP
        eor #$20
        sta rP
        cly
@o:     lda (rJ),y
        cmp #$FF
        beq @end
        iny
        sta rB
        and #$7F
        phy
        tay
        lda rP
        sta (rRY),y
        ply
        lda rB
        bpl @o
@end:   lda rRY+1
        and #3
        asl a
        asl a
        asl a
        sta rW
        lda rRY
        rol a
        rol a
        rol a
        rol a
        and #7
        ora rW
        tax
        lda #1
        sta dirty,x
        rts
mul8x:  sta rJ                  ; like mul8, without rT
        cla
        ldx #8
        lsr rB
@l:     bcc :+
        clc
        adc rJ
:       ror a
        ror rB
        dex
        bne @l
        rts

redraw_edge_column:             ; $69AE
        lda pl_facing
        beq @right
        cmp #2
        beq @left
        rts
@right: lda camera_x_lo
        lsr a
        lsr a
        and #$FE
        tay
        lda scroll_row_vram_tbl,y
        sta rRX+1
        lda scroll_row_vram_tbl+1,y
        sta rRX
        lda camera_x_lo         ; (view + $E8) / 8
        clc
        adc #$E8
        ror a
        lsr a
        lsr a
        bra @draw
@left:  lda camera_x_lo
        lsr a
        lsr a
        and #$FE
        tay
        lda scroll_row_vram_next,y
        sta rRX+1
        lda scroll_row_vram_next+1,y
        sta rRX
        lda camera_x_lo
        lsr a
        lsr a
        lsr a
        sec
        sbc #2
        bcc @no
@draw:  cmp #42
        bcs @no
        jmp draw_col
@no:    rts

task_draw_stage:                ; $7268: 31 columns, one per interrupt
        jsr draw_hud_column
        lda #35
        sta task_tmp_70
        lda #<vram_3C25
        sta task_tmp_6D
        lda #>vram_3C25
        sta task_tmp_6E
        lda #31
        sta task_tmp_6C
@c:     lda task_tmp_6D
        sta rRX
        lda task_tmp_6E
        sta rRX+1
        lda task_tmp_70
        jsr draw_col
        dec task_tmp_70
        clc
        lda task_tmp_6D
        adc #$20
        sta task_tmp_6D
        bcc :+
        inc task_tmp_6E
:       lda ticks
@w:     cmp ticks
        beq @w
        dec task_tmp_6C
        bne @c
        stz screen_busy
        rts

        .include "psg.s"

bat_hi: .incbin "bathi.bin"
flip_tab:
        .incbin "fliptab.bin"

        .segment "VECTORS"
        .word irq_none, irq_vdc, irq_timer, irq_none, reset

; ---------------------------------------------------------------- translated game
        .segment "GAME"
        .include "game.inc"

        .segment "TILES"
        .incbin "tiles.bin"
        .segment "SPRITES"
        .incbin "sprites.bin"
        .segment "MISC"
palettes:
        .incbin "palettes.bin"
gfx_flips:
        .incbin "flips.bin"
gfx_flips_end:
gfx_vari:
        .incbin "variants.bin"
gfx_vari_end:
        .segment "KERNEL"
paltab: .word palettes, palettes+$400, palettes+$800, palettes+$C00, palettes+$1000, palettes+$1400
