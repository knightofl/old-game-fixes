; Double Dragon for the PC Engine: kernel. The game itself is translated from src/main (pce/tools/translate.py).
        .setcpu "HuC6280"
        .macpack longbranch
        .include "hw.inc"
        .include "ram.inc"
        .include "gfx.inc"
        .import CODEBANK, NATIVEBANK, TABBANK, ARCBANK, BGBANK, BGTAB, BGIDX, CELLBANK, CELLIX, POSEBANK, FONTBANK, TITLEBANK, SNDBANK

; Zero page $D0-$FF. The arcade program uses $00-$CF, so its direct page keeps its addresses.
        .zeropage
; registers of the translated code
rB:     .res 1                  ; B; A is the A of the HuC6280, X and Y of the HuC6280 are free for the translated code
rX:     .res 2                  ; X
rY:     .res 2                  ; Y
rU:     .res 2                  ; U
rP:     .res 2                  ; pointer of indirect operands, scratch of merge_carry
rT:     .res 2                  ; scratch: mul8, 16 bit operations
rJ:     .res 2                  ; target of computed jumps
; kernel
vdc_sel:.res 1                  ; VDC register selected by the main program
frames: .res 1                  ; counts vertical blanks
req:    .res 1                  ; 1 = scroll values are ready for the next vertical blank
kp:     .res 2                  ; kp, kq, kr: pointers of the kernel
kq:     .res 2
kr:     .res 2
kx:     .res 2                  ; kx, ky, kn: 16 bit values, mostly positions
ky:     .res 2
kn:     .res 2
ki:     .res 1                  ; ki, kj, kk: counters
kj:     .res 1
kk:     .res 1
kt:     .res 2                  ; kt, ku: 16 bit scratch
ku:     .res 2
smp:    .res 2                  ; sample player (timer interrupt); next byte of the sample, $6000-$7FFF
smp_on: .res 1                  ; 0 = silent, 1 = low digit is next, $81 = high digit is next
smp_hi: .res 1                  ; byte whose high digit is still to come
smp_bk: .res 1                  ; ROM bank of the sample

; Variables in RAM behind the copy of the arcade RAM
        .segment "BSS"          ; $3380-$37FF
vmode:  .res 1                  ; 0 text page, 1 map with sprites, 2 title
bxr:    .res 2                  ; scroll X of the next picture
byr:    .res 2                  ; scroll Y of the next picture
bxr_now:.res 2                  ; the same, shown now: taken over in the vertical blank
byr_now:.res 2
cr_want:.res 1                  ; low byte of the VDC control register
pad:    .res 2                  ; I II SEL RUN U R D L, 1 = pressed
padold: .res 2                  ; the state one frame before
padnew: .res 2                  ; presses since the last frame of the game
btn:    .res 2                  ; filtered buttons
joy:    .res 2                  ; buttons in the format of the game
io_p1:  .res 1                  ; stand for the hardware registers $3800-$3804 of the arcade, active low
io_p2:  .res 1
io_extra: .res 1
io_dsw0:.res 1                  ; dip switches: all off
io_dsw1:.res 1
lost:   .res 2                  ; vertical blanks without a new frame of the game
paused: .res 1                  ; RUN has stopped the game
paldirty:.res 24                ; palette rows as in the arcade RAM: 8 text, 8 sprites, 8 background
; sprites
sprtick:.res 1                  ; counts pictures, tells how long a cache entry is unused
sat_n:  .res 1                  ; sprites written
sat_old:.res 1                  ; length of the table before, for each of the two tables
sat_old2:.res 1
sat_hi: .res 1                  ; high byte of the sprite table that is written
; Sprite cache: 32 entries, each one pose, made of chained blocks of 256 words. Colour and mirroring do not matter
ent_lo: .res 32                 ; number of the pose, low byte
ent_hi: .res 32                 ; number of the pose, high byte; $FF = entry is free
ent_use:.res 32                 ; sprtick when it was used last
ent_blk:.res 32                 ; its first block
blk_nx: .res NBLK               ; next block of a chain
blk_fr: .res 1                  ; first free block
blk_nf: .res 1                  ; number of free blocks
eb:     .res 8                  ; blocks of the current pose
xb:     .res 2                  ; object on the screen, X
yb:     .res 2                  ; object on the screen, Y
pal3:   .res 3                  ; the three palettes a pose can use
mirror: .res 1
dl_i:   .res 1                  ; position in the draw list
; map
; Map. Each of the 215 slots holds one tile pattern; the slot of a tile is fixed (graph colouring), only its content changes
slot_k: .res BG_SLOTS           ; tile that is in the slot now
win_x:  .res 2                  ; drawn window: tile column, row
win_y:  .res 1
win_ok: .res 1                  ; 0 = draw the whole window again
tx:     .res 2                  ; tile being drawn: column
ty:     .res 1                  ; tile being drawn: row
tcnt:   .res 1                  ; tiles left in a line
novr:   .res 1                  ; tiles changed by events
crow:   .res 2                  ; next line of the staff roll
wdat:   .res 8                  ; four cells of a tile
; text
; Text in play: groups of characters composed into sprites
ts_key: .res NTXT               ; checksum of the text a sprite shows
ts_pal: .res NTXT               ; palette of the text sprite
txt_row:.res 1                  ; row being looked through
txt_max:.res 1                  ; end of the search
snd_q:  .res 1                  ; read position of snd_buf (interrupt)
snd_w:  .res 1                  ; write position of snd_buf (game)
snd_buf:.res 8                  ; ring buffer of sound commands
        .segment "BSS2"         ; $2F00-$2FFF
ramcopy:.res 8                  ; tia src, dst, len / rts
; Tiles changed by events, 48 at most: position and new tile. They live here until they scroll out
ov_x:   .res 48                 ; column
ov_y:   .res 48                 ; row and bit 8 of the column
ov_h:   .res 48                 ; tile, high byte with the attributes
ov_l:   .res 48                 ; tile, low byte
dseq:   .res 2                  ; frames left of the two taps SELECT makes on a 6 button pad
        .segment "BSS3"         ; $3180-$31FF
pnow:   .res 2                  ; keys of this frame
pext:   .res 2                  ; keys VI V IV III of a 6 button pad; b7 = it is one
pthere: .res 2                  ; 1 = a pad has answered
bold:   .res 2                  ; fight_keys: keys of the frame before
bwait:  .res 2                  ; frames left to wait for a second key
bacc:   .res 2                  ; keys collected meanwhile
bmask:  .res 2                  ; keys that belong to btn
bhold:  .res 2                  ; frames for which btn stays at least
blk_h:  .res 112                ; text blocks: checksum of what is shown; 0 = must be drawn again

        .segment "KERNEL"
; Reset: the CPU starts here with page 0 of the ROM at $E000; nothing else is mapped
; ---------------------------------------------------------------- reset
reset:  sei                     ; no interrupts while the memory is set up
        csh                     ; 7.16 MHz
        cld                     ; binary mode; decimal corrections are translated separately
        lda #$F8                ; page $F8 = 8 KB work RAM
        tam #$03                ; RAM at 0000 and 2000; pages 0 and 1: zero page and stack are at $2000 and $2100
        ldx #$FF                ; stack $21FF downwards
        txs
        lda #<NATIVEBANK        ; hand written part, 16 KB
        tam #$20                ; $A000
        inc a                   ; second half
        tam #$40                ; $C000
        lda #<TABBANK           ; tables of the fixed arcade ROM
        tam #$10                ; $8000
        jmp boot                ; in video/start.asm

; The game code fills 6 segments of 16 KB at $A000-$DFFF. A call into another one goes through a stub (far_s_..., far_n_..., macro farcall):
; old bank on the stack, new banks in, jsr, then far_ret. A and the flags pass in both directions, X and Y do not.
; ---------------------------------------------------------------- far calls
        .include "far_calls.asm"
; The same for rarely used targets, with tables instead of a stub of its own. In: Y = number, A = argument
far_small:                      ; Y = number
        tax                     ; keep A
        lda fs_lo,y             ; address of the target
        sta z:rJ
        lda fs_hi,y
        sta z:rJ+1
        tma #$20                ; bank in use now
        pha                     ; far_ret takes it back
        lda fs_bank,y           ; bank of the target
        tam #$20                ; $A000
        inc a
        tam #$40                ; $C000
        txa                     ; A as it was
        jsr call_rJ             ; call: far_ret follows
far_ret:                        ; back to the old segment, A and flags stay
        php                     ; flags of the callee
        tay                     ; its A
        pla                     ; flags
        tax                     ; are kept in X
        pla                     ; bank of the caller
        tam #$20                ; $A000
        inc a
        tam #$40                ; $C000
        phx                     ; put A and the flags back
        tya
        plp
        rts                     ; to the caller
call_rJ:jmp (rJ+$2000)          ; the zero page lies at $2000: absolute address of rJ

; The arcade ROM banks are in the HuCard as they are, for their tables and data; code in them is not run
; ---------------------------------------------------------------- small services of the game code
setbank:tax                     ; A = value for $3808: arcade ROM bank into 4000-7FFF
        lda banktab,x           ; two 8 KB pages per arcade bank
        tam #$04                ; $4000
        inc a
        tam #$08                ; $6000
        txa                     ; A unchanged, as STA leaves it
        rts
curbank:ldx z:bank_shadow       ; the bank the game has selected
        lda banktab,x
        tam #$04                ; $4000
        inc a
        tam #$08                ; $6000
        rts

; Multiply 8 x 8 bits by shift and add (the 6809 has MUL)
mul8:   sta z:rT                ; A * rB -> A (high), rB (low); Z and C like the 6809 are not needed by the game; one factor
        cla                     ; high byte of the product
        ldx #8                  ; eight bits
        lsr z:rB                ; lowest bit of the other factor
@l:     bcc :+                  ; bit 0: nothing to add
        clc
        adc z:rT                ; add the factor
:       ror a                   ; the product moves right
        ror z:rB                ; its low byte pushes the next bit out
        dex
        bne @l
        rts                     ; A:B as after MUL

; The 6809 leaves the carry alone in LD, ST, TST ...; where a later branch needs the old one the translator pushes P, does the operation and calls this
merge_carry:                    ; on the stack: P before (carry wanted), return address above; N Z from now
        php                     ; flags of the operation just done
        sta z:rT                ; save A
        plx                     ; P now
        pla                     ; return address, low byte
        sta z:rT+1              ; return address
        ply                     ; return address, high byte
        pla                     ; P before
        phy                     ; return address back, now without the saved P under it
        ldy z:rT+1
        phy
        and #1                  ; its carry
        sta z:rP
        txa
        and #$FE                ; N, Z, V of now
        ora z:rP                ; with the carry of before
        pha
        lda z:rT                ; A back
        plp                     ; the combined flags
        rts

; The arcade routine $41BF, faster: whole pages first
mem_clear:                      ; X = address, Y = bytes
        pha                     ; A is kept
        ldx z:rX+1              ; the direct page registers are not changed
        stx z:kp+1
        ldx z:rX
        stx z:kp
        ldy #0
        ldx z:rY+1              ; number of whole pages
        beq @low                ; less than one page
        cla                     ; fill with 0
@page:  sta (kp),y
        iny
        bne @page
        inc z:kp+1              ; next page
        dex
        bne @page
@low:   cpy z:rY                ; the rest
        beq @done               ; nothing left
        cla
@l:     sta (kp),y
        iny
        cpy z:rY
        bne @l
@done:  pla
        rts

; The arcade asks for the address of a map cell; here it becomes the position of the tile, which bg_put understands
bg_vram_address:                ; X, Y = world position -> A = row * 2 + bit 8 of the column, B = column
        lda z:rY+1              ; Y / 16 = tile row
        sta z:rT
        lda z:rY
        lsr z:rT                ; 16 bit shift right, four times
        ror a
        lsr z:rT                ; 2
        ror a
        lsr z:rT                ; 3
        ror a
        lsr z:rT                ; 4: A = tile row
        ror a
        asl a                   ; * 2: b0 is free for the column
        sta z:rT                ; row * 2 stays here for the end
        lda z:rX+1              ; X / 16 = tile column, 9 bits
        sta z:rB
        lda z:rX
        lsr z:rB                ; 16 bit shift right, four times
        ror a
        lsr z:rB                ; 2
        ror a
        lsr z:rB                ; 3
        ror a
        lsr z:rB                ; 4: rB:A = tile column
        ror a
        tax                     ; low byte of the column waits in X
        lda z:rB                ; bit 8 of the column
        and #1
        ora z:rT
        stx z:rB                ; low 8 bits
        rts
; Store of a map word, translated STD ,X and STD ,Y: a tile changed by an event (doors, walls, lift)
bg_putX:ldx z:rX
        ldy z:rX+1
        bra bg_put
bg_putY:ldx z:rY
        ldy z:rY+1
bg_put: stx tx                  ; the far call changes X and Y; so they go through memory
        sty z:kj
        jmp far_n_bg_putn       ; A, rB = map word, X = column, Y = row * 2 + column bit 8; video/map.asm: into the list and, when visible, into the picture

; Store into the palette RAM of the arcade: the row must be sent again. The value itself has been written to the RAM copy
pal_touchY:
        ldx z:rY
        ldy z:rY+1
        bra pal_t
pal_touchX:
        ldx z:rX
        ldy z:rX+1
pal_t:  pha                     ; palette address 1000-117F -> row; A is kept
        txa                     ; 16 bytes per row
        lsr a
        lsr a
        lsr a
        lsr a
        cpy #$11                ; second page: background colours
        bcc :+
        adc #15                 ; carry is set: + 16
:       tax
        cpx #24                 ; only 24 rows exist
        bcs :+
        lda #1
        sta paldirty,x          ; frame_end converts and sends it
:       pla
        rts

; Routines of the arcade without work here: no sprite CPU to stop, map and lists are drawn by frame_end
sub_cpu_halt_wait:
sprites_hide_rest:
draw_columns:
draw_rows:
scroll_home:
title_sprites_draw:
credits_draw_row:
wait_vblank_end:
no_state:
        rts
flip_screen_set:                ; the cabinet version turns the picture for player 2; never here
        pha
        lda z:bank_shadow
        ora #$04                ; b2 set = not turned
        sta z:bank_shadow
        jsr setbank
        pla
        rts

sound_play:                     ; A = sound code; the demo is silent only with the switch; same as snd_cmd
snd_cmd:pha
        phx
        ldx snd_w               ; write position
        sta snd_buf,x
        inx
        cpx #8
        bcc :+                  ; ring of 8
        clx
:       stx snd_w
        plx
        pla
        rts

; The arcade main loop ends with a wait for the interrupt that copies the finished frame; this is the same place
; ---------------------------------------------------------------- frames
frame_sync:                     ; end of a pass of a main loop: show it, wait for the next vertical blank
        jsr far_n_frame_end     ; sprites, map, text, scroll values; carry = a key ends the demo
        bcs leave
        lda z:nmi_state
        ora #2                  ; b1 = the frame has been taken over
        sta z:nmi_state
        rts
; A key in the attract mode leaves the caller for good. A = 0: start page, else title page
leave:  ldx #$FF                ; drop everything on the stack
        txs
        pha
        ldx #<$0EFF             ; U as after a reset of the arcade
        stx z:rU
        ldx #>$0EFF
        stx z:rU+1
        stz nmi_enable          ; no game interrupt work
        lda z:bank_shadow
        and #$1F                ; bank 0 of the arcade ROM
        sta z:bank_shadow
        jsr setbank
        pla
        beq @page
        jsr far_s_attract_start ; title page; never comes back
@page:  lda #$44                ; state "credit page"
        sta z:nmi_state
        lda #1
        sta z:in_game
        lda #$09                ; 9 credits; the HuCard has no coins
        sta z:credits
        jsr far_s_credit_wait_start; choice of one or two players; starts the game and never comes back
; One frame without the game (delays, text pages)
wait_vblank:                    ; loops that only wait
        pha
        jsr far_n_idle_frame    ; carry = start wanted
        bcs leave
        pla
        rts

; VDC interrupt, once per picture at the vertical blank. Scroll values first, then controllers and sound
; ---------------------------------------------------------------- interrupts
irq_vdc:pha
        phx
        phy
        tma #$01                ; page 0 may be RAM or hardware
        pha
        io_on
        lda a:VDC_REG           ; reading the status takes the interrupt back
        and #$20                ; b5 = vertical blank
        beq @out
        inc z:frames
        lda z:req               ; has the game finished a picture
        bne @new
        inc lost                ; no: the old one stays, count it
        bne @scr
        inc lost+1
        bra @scr
@new:   stz z:req               ; yes: its scroll values count from now on
        lda bxr
        sta bxr_now
        lda bxr+1
        sta bxr_now+1
        lda byr
        sta byr_now
@scr:   st0 #7                  ; register 7 = scroll X
        lda bxr_now
        sta a:VDC_LO
        lda bxr_now+1
        sta a:VDC_HI
        st0 #8                  ; register 8 = scroll Y
        lda byr_now
        sta a:VDC_LO
        st2 #0                  ; high byte 0
        st0 #5                  ; register 5 = control: sprites and map on, interrupts
        lda cr_want
        sta a:VDC_LO
        st2 #0
        lda z:vdc_sel           ; the main program may be between selecting and writing a register
        sta a:VDC_REG
        jsr read_pads
        lda #4                  ; the sample timer may interrupt the sound driver; take a waiting timer interrupt back
        sta a:IRQ_ACK
        cli                     ; so interrupts are allowed again here
        jsr snd_frame           ; one step of all tracks
        sei
@out:   pla
        tam #$01                ; page 0 as before
        ply
        plx
        pla
irq_none:
        rti

; Result: pad = keys held, padnew = keys pressed since the game looked, btn and joy = in the form of the arcade
; Two scans per frame: a 6 button pad sends its normal keys and the keys III-VI in turn, changing with every CLR pulse. The scan with III-VI
; shows all four directions pressed at once, which no real cross can do (references/pce-hardware.md)
read_pads:                      ; two pads (a multitap answers with the second one after the first)
        stz pnow                ; nothing pressed as long as no normal scan has been seen
        stz pnow+1
        stz pext
        stz pext+1
        stz pthere
        stz pthere+1
        lda #2                  ; two scans
        sta pscan
@scan:  lda #1
        sta a:PAD               ; SEL up
        lda #3
        sta a:PAD               ; CLR: a multitap starts with controller 1, a 6 button pad changes to its other keys
        jsr padwait
        clx
@pad:   lda #1                  ; SEL up: the four directions
        sta a:PAD
        jsr padwait
        lda a:PAD               ; L D R U in b3-0, 0 = pressed
        and #$0F
        tay
        stz a:PAD               ; SEL down: RUN SEL II I, or VI V IV III
        jsr padwait
        lda a:PAD
        and #$0F
        sta ptmp
        tya
        beq @six                ; all four directions: 6 button pad, or no pad at all
        asl a                   ; directions into the high half
        asl a
        asl a
        asl a
        ora ptmp
        eor #$FF                ; 1 = pressed
        sta pnow,x
        lda #1                  ; there is a pad
        sta pthere,x
        bra @nextp
@six:   lda ptmp
        eor #$8F                ; VI V IV III, 1 = pressed; b7 = this scan was there
        sta pext,x
@nextp: inx                     ; second controller
        cpx #2
        bne @pad
        dec pscan
        bne @scan
        tma #$40                ; what the keys mean is worked out in the hand written bank: page $C000 for a moment
        pha
        lda #<NATIVEBANK+1
        tam #$40
        jsr pad_keys
        pla
        tam #$40
        rts
padwait:nop                     ; the port needs a little time
        nop
        nop
        nop
        nop
        rts

irq_timer:                      ; sample player, about 3496 samples per second
        pha
        tma #$01
        pha
        io_on
        sta a:IRQ_ACK           ; take the interrupt back
        lda z:smp_on            ; nothing to play
        beq @out
        phy
        lda #5                  ; samples are always on channel 5
        sta a:PSG_SEL
        lda z:smp_on            ; b7: the high digit is next
        bmi @second             ; half of the byte is still to come
        tma #$08                ; bank at $6000 of the interrupted program
        pha
        lda z:smp_bk            ; bank of the sample
        tam #$08
        lda (smp)               ; next two values
        tay
        pla                     ; bank back
        tam #$08
        cpy #$00                ; 0 ends the sample
        beq @end
        sty z:smp_hi            ; the high digit is for the next time
        lda #$81                ; b7 = high digit is next
        sta z:smp_on
        inc z:smp               ; next byte
        bne :+
        inc z:smp+1
        bpl :+                  ; still below $8000
        lda #$60                ; next ROM bank
        sta z:smp+1
        inc z:smp_bk
:       tya                     ; low digit
        and #$0F
        asl a                   ; 5 bit value
        bra @put
@second:lda #1
        sta z:smp_on
        lda z:smp_hi            ; high digit
        lsr a                   ; / 8 instead of / 16: 5 bit value
        lsr a
        lsr a
        and #$1E
@put:   sta a:PSG_WAVE
        lda psg_cur             ; the sound driver may be using another channel
        sta a:PSG_SEL
        ply
@out:   pla
        tam #$01
        pla
        rti
@end:   stz z:smp_on            ; end of the sample
        stz z:smp_hi
        stz a:TIM_CTL           ; stop the timer
        stz a:PSG_CTL           ; channel off
        lda psg_cur
        sta a:PSG_SEL
        ply
        bra @out

        .include "sound.asm"

cellhdr:.incbin "gfx/cellhdr.bin"      ; rows of each sprite cell: first (high digit), number - 1
; Interrupt vectors: IRQ2, VDC, timer, NMI, reset
        .segment "VECTORS"
        .word irq_none, irq_vdc, irq_timer, irq_none, reset

        .segment "TABLES"
        .include "tables.asm"
; HuCard bank for a value of the arcade bank register $3808: b7-5 = ROM bank; 6 and 7 do not exist and give 0 and 1
banktab:.repeat 256, i
        .byte <(ARCBANK + 2 * ((i >> 5) & 7) - 12 * ((i >> 5) / 6))
        .endrepeat

        .segment "NATIVE"
        .include "video/start.asm"
        .include "video/frame.asm"
        .include "video/palettes.asm"
        .include "video/clears.asm"
        .include "video/text_pages.asm"
        .include "video/title.asm"
        .include "video/sprites.asm"
        .include "video/text_sprites.asm"
        .include "video/map.asm"
        .include "video/staff_roll.asm"
        .include "video/data.asm"
        .include "video/keys.asm"
        .segment "BSS"
ptmp:   .res 1                  ; low half while a controller is read
pscan:  .res 1                  ; scans left
p2seen: .res 1                  ; 1 = a second controller has been seen

; The translated game: every 6809 instruction stands as a comment above the HuC6280 code that replaces it
        .segment "CODE0"             ; bank 4-5 at $A000-$DFFF
        .include "code0/bank0.asm"
        .include "code0/hit.asm"
        .include "code0/items.asm"
        .include "code0/bank1_draw_list.asm"
        .include "code0/bank1_climb.asm"
        .include "code0/bank1_move.asm"
        .include "code0/bank3.asm"
        .include "code0/bank4.asm"
        .include "code0/player_place.asm"
        .include "code0/player_grab.asm"
        .include "code0/stage_items.asm"
        .include "code0/stage_item_code.asm"
        .include "code0/text.asm"
        .include "code0/b5_hud.asm"
        .include "code0/b5_item_contact.asm"
        .include "code0/b5_enemy_control.asm"
        .include "code0/b5_scroll_sign_items.asm"
        .include "code0/fixed.asm"
        .include "code0/fA0_holds_reactions.asm"
        .include "code0/selftest.asm"
        .include "code0/enemies.asm"
        .include "code0/items_2.asm"
        .include "code0/palette.asm"
        .include "code0/stubs.asm"
        .include "code0/jump_tables.asm"

        .segment "CODE1"             ; bank 6-7 at $A000-$DFFF
        .include "code1/bank0.asm"
        .include "code1/bank1_reactions.asm"
        .include "code1/bank1_enemy_states.asm"
        .include "code1/bank1_climb.asm"
        .include "code1/bank1_move.asm"
        .include "code1/bank3.asm"
        .include "code1/stage_item_code.asm"
        .include "code1/b5_hud.asm"
        .include "code1/b5_attacks.asm"
        .include "code1/fixed.asm"
        .include "code1/fA0_holds_reactions.asm"
        .include "code1/fixed_2.asm"
        .include "code1/fA0_holds_reactions_2.asm"
        .include "code1/fA8_enemy_attacks.asm"
        .include "code1/fixed_3.asm"
        .include "code1/fA8_enemy_attacks_2.asm"
        .include "code1/fAE_stage_end.asm"
        .include "code1/selftest.asm"
        .include "code1/enemies.asm"
        .include "code1/stubs.asm"
        .include "code1/jump_tables.asm"

        .segment "CODE2"             ; bank 8-9 at $A000-$DFFF
        .include "code2/bank0.asm"
        .include "code2/bank1_enemy_ai.asm"
        .include "code2/bank1_enemy_states.asm"
        .include "code2/bank1_climb.asm"
        .include "code2/bank1_move.asm"
        .include "code2/bank3.asm"
        .include "code2/enemy_attack.asm"
        .include "code2/stage_item_code.asm"
        .include "code2/text.asm"
        .include "code2/b5_enemy_control.asm"
        .include "code2/b5_enemy_ranking.asm"
        .include "code2/fixed.asm"
        .include "code2/fA8_enemy_attacks.asm"
        .include "code2/enemies.asm"
        .include "code2/stubs.asm"
        .include "code2/jump_tables.asm"

        .segment "CODE3"             ; bank 10-11 at $A000-$DFFF
        .include "code3/bank0.asm"
        .include "code3/hit.asm"
        .include "code3/bank1_climb.asm"
        .include "code3/bank1_move.asm"
        .include "code3/bank3.asm"
        .include "code3/bank4.asm"
        .include "code3/stage_items.asm"
        .include "code3/stage_item_code.asm"
        .include "code3/b5_hud.asm"
        .include "code3/enemies.asm"
        .include "code3/items.asm"
        .include "code3/stubs.asm"
        .include "code3/jump_tables.asm"

        .segment "CODE4"             ; bank 12-13 at $A000-$DFFF
        .include "code4/bank0.asm"
        .include "code4/spawn.asm"
        .include "code4/items.asm"
        .include "code4/bank1_move.asm"
        .include "code4/bank3.asm"
        .include "code4/bank4.asm"
        .include "code4/player_grab.asm"
        .include "code4/b5_scroll_sign_items.asm"
        .include "code4/b5_attacks.asm"
        .include "code4/fixed.asm"
        .include "code4/stage_intro.asm"
        .include "code4/scroll.asm"
        .include "code4/palette.asm"
        .include "code4/stubs.asm"
        .include "code4/jump_tables.asm"

        .segment "CODE5"             ; bank 14-15 at $A000-$DFFF
        .include "code5/bank0.asm"
        .include "code5/hit.asm"
        .include "code5/items.asm"
        .include "code5/bank1_climb.asm"
        .include "code5/bank1_move.asm"
        .include "code5/bank3.asm"
        .include "code5/bank4.asm"
        .include "code5/player_place.asm"
        .include "code5/player_grab.asm"
        .include "code5/stage_item_code.asm"
        .include "code5/b5_hud.asm"
        .include "code5/b5_enemy_control.asm"
        .include "code5/b5_scroll_sign_items.asm"
        .include "code5/b5_attacks.asm"
        .include "code5/fixed.asm"
        .include "code5/selftest.asm"
        .include "code5/palette.asm"
        .include "code5/stubs.asm"
        .include "code5/jump_tables.asm"

; Data of the arcade ROM, pictures and sound
        .include "arcade_rom/bank0.asm"
        .include "arcade_rom/bank1.asm"
        .include "arcade_rom/bank2.asm"
        .include "arcade_rom/bank3.asm"
        .include "arcade_rom/bank4.asm"
        .include "arcade_rom/bank5.asm"
        .include "rom_gfx.asm"
        .include "rom_sound.asm"
