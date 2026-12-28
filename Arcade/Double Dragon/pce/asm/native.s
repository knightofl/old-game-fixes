; Hand written parts outside of the kernel page: start, frame work, map, sprites, text, palettes.
; This file fills the two pages at NATIVEBANK ($A000-$DFFF). Graphics data and their formats: pce/tools/make_gfx.py.
; ---------------------------------------------------------------- start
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

; ---------------------------------------------------------------- frame hand-over
; End of one pass of the game (called by frame_sync): make the picture of this pass complete and let the next pass begin as early as possible
frame_end:
        io_on                   ; hardware registers at $0000
        jsr pal_flush           ; as the arcade NMI does; colour changes the game has queued
        jsr palette_sets_load   ; whole palette sets the game has chosen
        jsr wait_shown          ; the picture before must be on the screen first
        jsr trigger             ; from now on this one is waiting
        lda dl_n                ; 10 objects or more (start of a mission): the sprite CPU of the arcade needs a second frame; number of objects drawn
        cmp #10
        bcc :+
        jsr wait_shown          ; so the port takes two frames as well and keeps the speed
        jsr wait_vb
:       ldx #23                 ; colours only change in the vertical blank; any row changed
@pd:    lda paldirty,x
        bne @vb
        dex
        bpl @pd
        bra @run                ; else the next pass starts at once: it waits before it changes the video RAM
@vb:    jsr wait_vb
        jsr pal_upload
@run:   jsr pads_to_ports       ; buttons for the next pass
        lda padnew              ; RUN while player 1 is in the game: pause
        and #$08                ; b3 = RUN
        beq @go
        lda z:in_game           ; not in the attract mode
        beq @go
        lda player1+R           ; b7 = player 1 plays
        bpl @go
        lda #1
        sta paused
        stz padnew
@pau:   jsr wait_vb             ; wait for the next press; music goes on
        lda padnew
        and #$08
        beq @pau
        stz padnew
        stz paused
        lda #$FF                ; the game must not take this press for "start"
        sta io_p1
@go:    jsr attract_keys        ; carry: a key ends the demo
        php
        pha
        stz padnew              ; presses are used up
        stz padnew+1
        io_off
        pla
        plp                     ; carry and A for frame_sync
        rts
; Keys in the attract mode. Carry set = leave it: A = 0 to the start page (RUN), 1 to the title page (I, II, SELECT while the map is shown)
attract_keys:
        lda z:in_game
        bne @no
        lda padnew              ; pressed since the last frame
        and #$0F
        beq @no
        and #$08                ; b3 = RUN
        bne @run
        lda vmode               ; other keys: only from the demo, not on the title page itself
        cmp #1
        bne @no
        bra @yes                ; A = 1
@run:   cla
@yes:   ldx #$FF                ; no button for the game
        stx io_p1
        sec
        rts
@no:    clc
        rts

trigger:lda cr_want             ; the finished sprite table goes to the VDC at the next vertical blank
        ora #$C8                ; b7 map on, b6 sprites on, b3 vertical blank interrupt
        sta cr_want
        vreg 19                 ; register 19 = address of the sprite table; writing it starts the copy at the next vertical blank
        st1 #<VR_SATB
        lda sat_hi              ; the table just written
        sta a:VDC_HI
        lda #1                  ; the interrupt takes the new scroll values
        sta z:req
        rts
; The interrupt clears req when it has taken the picture over
wait_shown:                     ; until the last finished picture is on the screen
        lda z:req
        bne wait_shown
        rts
wait_vb:lda z:frames            ; frames is counted by the interrupt
@w:     cmp z:frames
        beq @w
        rts

; One frame while the game only waits: attract mode, texts, countdowns. The arcade needs nothing special here because its video RAM is shown directly
idle_frame:                     ; carry set = a key ends the attract mode, see attract_keys
        io_on
        ldx #23                 ; pages change colours directly
        lda #1
@d:     sta paldirty,x
        dex
        bpl @d
        lda vmode               ; 0 = text page
        beq @text
        cmp #1
        bne @page
        lda #14                 ; map: all text blocks
        jsr txt_scan            ; all 14 pairs of rows
        jsr txt_sat             ; text sprites into the table that is shown
        lda txt_max             ; the figures stay in the table: more text than before goes behind them
        cmp txt_tail
        bcc :+
        sta txt_tail
:       sec                     ; text sprites behind the figures
        lda txt_tail
        sbc txt_end
        beq @on
        clc
        adc sat_base            ; behind the objects of the last picture
        cmp #65                 ; the table has 64 entries
        bcs @on
        sta sat_old             ; so that the next draw_list_send hides them
        lda sat_base
        jsr sat_at
        ldx txt_end
        lda txt_tail
        jsr txt_put
        bra @on
@page:  jsr text_page           ; title: text lines below the picture
        bra @on
@text:  jsr text_page
@on:    jsr trigger
        jsr wait_vb
        jsr pal_upload_all      ; colours, inside the vertical blank
        jsr pads_to_ports       ; fresh values of both controllers
        jsr attract_keys        ; carry and A for wait_vblank
        php
        pha
        stz padnew
        stz padnew+1
        jsr io_restore
        pla
        plp
        rts
; RAM back at $0000, and the arcade bank of the game back at $4000
io_restore:
        io_off
        jmp curbank

; The start buttons are the only thing taken from port 1; stick and buttons come from joy
pads_to_ports:                  ; start buttons: b6 = start 1, b7 = start 2, for one frame of the game
        ldx #$FF
        lda padnew
        and #$08
        beq :+
        ldx #$BF                ; b6 low = start 1
:       lda padnew+1
        and #$08                ; RUN of the second controller
        beq :+
        txa
        and #$7F                ; b7 low = start 2
        tax
:       lda z:player_mask       ; start page: SELECT of the first pad = two players
        bne :+
        lda padnew
        and #$04                ; b2 = SELECT
        beq :+
        ldx #$7F
:       stx io_p1
        rts

; ---------------------------------------------------------------- palettes: RAM shadow 1000-11FF green red, 1200-13FF blue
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

; ---------------------------------------------------------------- clears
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

; ---------------------------------------------------------------- pages of text
; Text pages use the background; in play the same text is shown with sprites, since the map needs the background
text_mode:                      ; font into VRAM, empty map
        lda vmode
        bne @load               ; coming from the map or the title: patterns must be loaded
        lda font_ok
        beq @load               ; 0 after the map has used that part of the VRAM
        jmp text_page
@load:  jsr display_off         ; loading takes longer than a vertical blank
        stz vmode
        lda #1
        sta font_ok
        stz win_ok              ; the map must be drawn anew next time
        lda #<VR_FONT
        sta z:kq
        lda #>VR_FONT
        sta z:kq+1
        lda #<FONTBANK
        ldx #(FONT_N * 32 + 255) / 256; pages of 256 bytes
        jsr copy_blk
        jsr txt_reset           ; no text sprites
        jsr page_home
        ; falls into text_page
; Rows 2-29 of the arcade text layer, columns 1-30; every cell is written every time
text_page:                      ; text layer -> map cells
        lda #<FONTBANK+2        ; index tables behind the font (offset $800 of the third bank)
        tam #$08                ; $6000
        lda #2
        ldx vmode               ; title: only the lines below the picture
        beq :+
        lda #26                 ; the dragon keeps its cells
:       sta z:ki
@row:   lda z:ki                ; VRAM: row * 64 + 1; address of the row in the map
        lsr a
        lsr a
        sta z:kq+1
        lda z:ki                ; b1-0 of the row into b7-6
        lsr a
        ror a
        ror a
        and #$C0
        inc a                   ; column 1
        sta z:kq
        jsr vram_at
        lda z:ki                ; address in the text layer: 2 bytes per character, 64 per row
        lsr a
        lsr a                   ; row / 4 = page
        clc
        adc #>(fg_vram+R)       ; the copy lies at $1800 + R
        sta z:kp+1
        lda z:ki
        lsr a                   ; row * 64, low byte
        ror a
        ror a                   ; b1-0 of the row are in b7-6 now
        and #$C0
        ora #2                  ; column 1
        sta z:kp
        clc
        adc #60                 ; 30 columns
        sta z:kn
@c:     lda (kp)                ; attribute: b7-5 colour, b1-0 high part of the character
        sta z:kt
        inc z:kp
        lda (kp)
        tax
        lda z:kt                ; character 0-1023
        and #3
        clc
        adc #>fontidx_lo
        sta z:kr+1
        stz z:kr
        txa                     ; low part
        tay
        lda (kr),y              ; VR_FONT / 16 = $0100; character -> pattern number (equal patterns exist once), low byte
        sta a:VDC_LO
        lda z:kr+1              ; table of the high bytes
        clc
        adc #4
        sta z:kr+1
        lda z:kt                ; colour
        lsr a                   ; shift b7-5 down to b2-0
        lsr a
        lsr a
        lsr a
        lsr a
        tax                     ; colour 0-7
        lda (kr),y              ; high part of the pattern number
        clc
        adc txtpal,x            ; pattern + $100, palette 8-15
        sta a:VDC_HI
        inc z:kp
        lda z:kp
        cmp z:kn                ; end of the row
        bne @c
        inc z:ki
        lda z:ki
        cmp #30                 ; 30 rows
        bne @row
        rts
; High byte of a map cell for text colour 0-7
txtpal: .byte $81,$91,$A1,$B1,$C1,$D1,$E1,$F1
; The first column and the first two rows of the arcade are not shown
page_home:
        lda #8
        sta bxr
        stz bxr+1
        lda #16
        sta byr
        jsr spr_reset
        jmp clear_bat

; ---------------------------------------------------------------- title picture
; Title page (b0:4A97): loads everything, the picture appears with title_bg_draw
title_bg_blank:
        io_on
        jsr display_off
        lda #<VR_FONT
        sta z:kq
        lda #>VR_FONT
        sta z:kq+1
        lda #<FONTBANK          ; the texts below the picture; first bank of the font
        ldx #(FONT_N * 32 + 255) / 256; number of pages to copy
        jsr copy_blk
        lda #1
        sta font_ok             ; the font is in VRAM: text_page can work
        lda #<VR_TPAT           ; destination of the dragon patterns
        sta z:kq
        lda #>VR_TPAT
        sta z:kq+1
        lda #<TITLEBANK         ; first bank of the title data
        ldx #102                ; pages: patterns and letters
        jsr copy_blk            ; dragon patterns, then letters: one block in ROM and VRAM
        jsr txt_reset
        jsr page_home
        lda #2                  ; 2 = title
        sta vmode
        sta ttl_new             ; not read any more
        stz win_ok
        jmp io_restore
; Dragon: ready made map of 30 x 26 cells
title_bg_draw:
        io_on
        lda #<TITLEBANK+3       ; map of the dragon behind the patterns; $4000
        tam #$04
        lda #<TITLE_MAP         ; $4600
        sta z:kp
        lda #>TITLE_MAP
        sta z:kp+1
        cla
        sta z:ki
@row:   lda z:ki                ; address of the row
        lsr a                   ; row * 64 as in text_page
        lsr a
        sta z:kq+1
        lda z:ki
        lsr a                   ; b1-0 of the row
        ror a
        ror a
        and #$C0                ; low byte of the row address
        inc a                   ; column 1
        sta z:kq
        jsr vram_at
        ldx #30                 ; 30 cells
        cly
@c:     lda (kp),y              ; pattern number, counted from 0
        clc
        adc #<(VR_TPAT >> 4)
        sta a:VDC_LO
        iny
        lda (kp),y
        adc #>(VR_TPAT >> 4)    ; palette in b15-12
        sta a:VDC_HI
        iny
        dex
        bne @c
        clc
        lda z:kp                ; 60 bytes per row
        adc #60
        sta z:kp
        bcc :+
        inc z:kp+1
:       inc z:ki
        lda z:ki
        cmp #26                 ; 26 rows
        bne @row
        jmp io_restore
; The letters are sprites of 32 x 32 in front of the dragon, so that both keep 16 colours
title_letters_draw:
        io_on
        jsr sat_home            ; the table is written from its start
        clx
        ldy #TITLE_LET          ; number of sprites
@s:     lda title_sat,x         ; y
        sta a:VDC_LO
        lda title_sat+1,x
        sta a:VDC_HI
        lda title_sat+2,x       ; x
        sta a:VDC_LO
        lda title_sat+3,x
        sta a:VDC_HI
        cla                     ; pattern = VR_TSPR / 32 + block * 8
        sta z:kt
        lda title_sat+4,x       ; 32 x 32 = 8 units of the pattern number
        asl a                   ; * 2
        asl a                   ; * 4
        asl a                   ; * 8, the carry goes into kt
        rol z:kt
        clc
        adc #<(VR_TSPR >> 5)    ; plus the first pattern of the letters
        sta a:VDC_LO
        lda z:kt
        adc #>(VR_TSPR >> 5)    ; high byte with the carry
        sta a:VDC_HI
        lda title_sat+5,x       ; palette of this letter group
        ora #$88                ; in front, palette from the table
        sta a:VDC_LO
        lda #$11                ; 32 x 32
        sta a:VDC_HI
        txa
        clc
        adc #6                  ; 6 bytes per sprite
        tax
        dey
        bne @s
        jmp io_restore

; ---------------------------------------------------------------- sprites
; kq = start of the table that is being written
sat_home:
        lda #<VR_SATB
        sta z:kq
        lda sat_hi
        sta z:kq+1
        jmp vram_at
; Called before a new picture is written
sat_swap:                       ; two sprite tables: the other one may still be waiting for the vertical blank
        lda sat_hi
        eor #>VR_SATB ^ >VR_SATB2; $08 or $7F
        sta sat_hi
        lda sat_old             ; their lengths change places as well
        ldx sat_old2
        sta sat_old2
        stx sat_old
        rts
; When another page begins
spr_reset:                      ; no sprites, empty cache
        lda #>VR_SATB2
        jsr @zero               ; fill with 0: y = 0 is above the picture
        lda #>VR_SATB
        jsr @zero
        ldx #31
        lda #$FF                ; all entries free
@e:     sta ent_hi,x
        dex
        bpl @e
; all blocks into one chain
        ldx #0
@b:     txa                     ; block X points to X + 1
        inc a
        sta blk_nx,x            ; link
        tax
        cpx #NBLK               ; all blocks linked
        bne @b
        lda #$FF
        sta blk_nx+NBLK-1       ; end of the chain
        stz blk_fr
        lda #NBLK
        sta blk_nf
        stz sat_n               ; nothing drawn
        stz sat_old
        stz sat_old2
        stz sat_base
        rts
@zero:  sta sat_hi
        jsr sat_home
        ldx #0                  ; 256 words
@z:     st1 #0
        st2 #0
        dex
        bne @z
        rts

; Replaces b1:411E and the whole sprite CPU. Input: draw_list, the addresses of the objects to show.
; Order in the table = priority: texts, then objects from the nearest to the farthest
draw_list_send:                 ; objects of the draw list -> sprite table
        io_on                   ; the game sees RAM here
        jsr sat_swap            ; the table shown now stays untouched
        lda #2                  ; two of the 14 pairs of rows per picture: a change shows after 7 pictures at most
        jsr txt_scan
        lda txt_max
        sta txt_end
        sta txt_tail
        jsr txt_sat
        inc sprtick             ; clock of the cache
        stz dl_n
        lda draw_list_n+R       ; 2 bytes per object
        jeq @end
        lsr a
        sta dl_n
        sta dl_i                ; number of objects
        clx                     ; the sprite CPU sorts by y, largest first, equal ones keep their order: insertion sort
@ins:   phx                     ; X = object; object to be put in
        txa
        asl a
        tay
        lda draw_list+R,y       ; its address, high byte first
        ora #>R
        sta z:kp+1
        lda draw_list+R+1,y
        sta z:kp
        ldy #7                  ; depth y, low byte
        lda (kp),y
        sta z:kt
        dey                     ; high byte
        lda (kp),y
        sta z:kt+1
@cmp:   dex                     ; compare with those before
        bmi @here
        lda sort_lo,x         ; earlier one smaller ?; earlier y - this y
        cmp z:kt
        lda sort_hi,x
        sbc z:kt+1
        bcs @here               ; the earlier one is as far away or farther: here
        lda sort_lo,x         ; move it up; else move it up by one
        sta sort_lo+1,x         ; depth, low byte
        lda sort_hi,x
        sta sort_hi+1,x         ; depth, high byte
        lda sort_pl,x
        sta sort_pl+1,x         ; address of the object, low byte
        lda sort_ph,x
        sta sort_ph+1,x         ; address, high byte
        bra @cmp                ; compare with the next one before
@here:  inx                     ; the free place
        lda z:kt                ; put in: depth
        sta sort_lo,x
        lda z:kt+1
        sta sort_hi,x
        lda z:kp                ; and address
        sta sort_pl,x
        lda z:kp+1
        sta sort_ph,x
        plx                     ; position in draw_list
        inx                     ; next object
        cpx dl_i
        bne @ins
@obj:   dec dl_i                ; the nearest one first: PC Engine sprites are drawn over the later ones; from the end of the list
        ldx dl_i
        lda sort_pl,x
        sta z:kp
        lda sort_ph,x
        sta z:kp+1
        jsr one_object          ; its sprites into the table
        lda dl_i
        bne @obj
@end:   lda sat_n               ; hide what is left of the last list; the table before in this place was longer
        cmp sat_old
        bcs @ok
        jsr sat_at
        ldx sat_n
@h:     st1 #0                  ; y = 0
        st2 #0
        st2 #0                  ; x and the rest
        st2 #0
        st2 #0
        inx
        cpx sat_old
        bne @h
@ok:    lda sat_n
        sta sat_old
        sta sat_base            ; where texts of a waiting page may follow
        lda #1
        sta sub_done+R          ; the game waits for this mark of the sprite CPU
        stz draw_list_n+R       ; list is used up
        jmp io_restore
sat_at: sta z:kq                ; VRAM address of sprite A; 4 words each
        cla
        asl z:kq
        asl z:kq
        clc
        adc sat_hi
        sta z:kq+1
        jmp vram_at

; The first half finds out which pictures and colours are used, step by step as in the arcade. kt = type (b7 = colours of player 2), kt+1 = pose
; one object of the game (kp): type, pose and place as in b1:411E
one_object:
        ldy #1
        lda (kp),y
        sta z:kt                ; type
        iny
        lda (kp),y
        sta z:kt+1              ; pose
        ldy #$2D                ; +$2D: partner in a hold
        lda (kp),y
        ora #>R
        sta z:kq+1
        iny
        lda (kp),y
        sta z:kq                ; partner
        ldy #$16                ; +$16: b2 = the pair is one picture
        lda (kp),y
        and #6
        sta z:kk
        beq @own
        ldy #1                  ; type of the partner: its pictures show both
        lda (kq),y
        sta z:kt
        lda z:kk
        and #2                  ; b1: pose of the partner as well, never set in the game
        beq @own
        iny
        lda (kq),y
        sta z:kt+1
@own:   ldy #$1B                ; state
        lda (kp),y
        and #$3F
        cmp #6                  ; holds somebody
        beq @hold
        cmp #$0A                ; is held
        beq @hold
        cmp #8                  ; attack during a hold
        beq @hold
        cmp #7                  ; attack: only types 4-7 appear with a partner
        bne @self
        ldy #1
        lda (kp),y
        cmp #4
        bcc @self
        cmp #8
        bcs @self
@hold:  ldy #1                  ; which of the two is a player
        lda (kp),y
        cmp #2
        bcs @part               ; the object is an enemy
        lda z:kk
        beq @self               ; a player without a hold
        lda (kp),y
        bra @t0
@part:  lda (kq),y              ; type of the partner
        beq :+                  ; player 1: normal colours
        smb7 kt                 ; player 2
:       ldy #1                  ; X = partner now
        lda (kq),y
        cmp #2
        bcs @place
        ldy #$2D                ; partner of the partner
        lda (kq),y
        ora #>R                 ; pointers of the game are arcade addresses: + $2000
        sta z:kr+1              ; kr = partner of the partner
        iny
        lda (kq),y
        sta z:kr
        ldy #1                  ; its type
        lda (kr),y
        cmp #2                  ; two players: plain colours
        bcs @place
        rmb7 kt
        bra @place
@t0:    beq @self               ; player 1
        smb7 kt
@self:  ldy #1                  ; two players, or a player alone
        lda (kp),y
        cmp #2
        bcs @place
        lda (kq),y
        cmp #2
        bcs @place
        rmb7 kt                 ; plain colours
@place: ldy #5                  ; xb = x - cam_x + 16; now the place on the screen
        sec                     ; 16 bit subtraction: position - camera
        lda (kp),y
        sbc cam_x+R+1           ; low byte
        sta xb                  ; keep it, the offset comes next
        dey
        lda (kp),y
        sbc cam_x+R             ; high byte with the borrow
        sta xb+1
        clc                     ; now the fixed offset
        lda xb
        adc #16                 ; 32 = left edge for the VDC, less the 16 dots that are not shown and the centre of the object
        sta xb
        bcc :+
        inc xb+1
:       ldy #7                  ; yb = 287 - (y + z - cam_y); on the arcade y and z count upwards
        clc                     ; y + z
        lda (kp),y              ; y, low byte
        ldy #9
        adc (kp),y              ; z, low byte
        sta yb
        ldy #6
        lda (kp),y              ; y, high byte
        ldy #8
        adc (kp),y              ; z, high byte with the carry
        sta yb+1
        sec                     ; now less the camera
        lda yb                  ; less the camera
        sbc cam_y+R+1
        sta yb
        lda yb+1
        sbc cam_y+R
        sta yb+1
        sec
        lda #<287               ; line = 287 - height
        sbc yb
        sta yb
        lda #>287
        sbc yb+1
        sta yb+1
        lda z:kt+1
        and #$80
        sta mirror              ; b7 of the pose = looks to the left
        lda z:kt
        and #$7F
        cmp #36                 ; 36 sets exist
        bcc :+
        rts
:       sta z:ki                ; set
        asl a                   ; three colours of the set
        adc z:ki                ; set * 3
        tax
        cly
@col:   lda setcol,x            ; colour group in the high digit
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #2                  ; groups 0 and 1 are the players
        bcs :+
        bbr7 kt, :+             ; colours of player 2 wanted
        eor #1                  ; exchange them
:       ora #$80                ; b7 = in front of the map
        sta pal3,y
        inx
        iny
        cpy #3
        bne @col
        ldx z:ki                ; number of the pose; first pose of the set + pose
        lda z:kt+1
        and #$7F
        clc
        adc setlo,x             ; low byte
        sta z:ku
        lda sethi,x             ; high byte
        adc #0
        sta z:ku+1
        clc                     ; pose record -> kr, bank in the 6000 window
        adc #>posebk            ; three tables of 1024 bytes: bank, high, low part of the address
        sta z:kr+1
        stz z:kr
        ldy z:ku
        lda (kr),y
        clc
        adc #<POSEBANK          ; bank of the record
        tam #$08                ; $6000
        sec
        lda z:kr+1
        sbc #4                  ; table of the high bytes
        sta z:kr+1
        lda (kr),y
        ora #$60
        tax
        sec
        lda z:kr+1
        sbc #4                  ; table of the low bytes
        sta z:kr+1
        lda (kr),y
        sta z:kr
        stx z:kr+1
; Record: number of blocks, number of sprites, 4 cell numbers per block, then 6 bytes per sprite
        ldy #1
        lda (kr),y
        bne :+
        rts                     ; no picture
:       sta z:kn                ; sprites
        lda (kr)
        sta z:kn+1              ; blocks
        jsr pose_vram           ; patterns into VRAM
        bcc :+
        rts                     ; no room: the object is missing in this picture
:       clc                     ; first sprite record
        lda z:kn+1
        asl a                   ; 8 bytes per block
        asl a
        asl a
        adc #2                  ; behind the two numbers
        adc z:kr
        sta z:kr
        bcc :+
        inc z:kr+1
:       lda sat_n
        jsr sat_at
@spr:   lda sat_n
        cmp #64                 ; the table is full
        jcs @out
        ldy #3                  ; line; signed offset
        lda (kr),y
        clx                     ; extend the sign
        bit #$80
        beq :+
        dex
:       clc
        adc yb                  ; + line of the object
        sta z:kx
        txa
        adc yb+1
        sta z:kx+1
        beq :+
        cmp #1                  ; lines 256 and up
        jne @next
        lda z:kx
        cmp #<(64+224)          ; below the picture
        jcs @next
        bra @vis
:       lda z:kx
        cmp #33                 ; 32 lines high at most: above the picture
        bcc @next
@vis:   ldy #4                  ; offset to the right
        lda mirror
        beq :+
        iny                     ; the one for the mirrored picture
:       lda (kr),y
        clx
        bit #$80
        beq :+
        dex
:       clc
        adc xb                  ; + column of the object
        sta z:ky
        txa                     ; sign of the offset
        adc xb+1
        sta z:ky+1
        beq :+                  ; 0-255: on the screen or left of it
        cmp #1                  ; 256-511
        bne @next               ; 512 and more or negative: not visible
        lda z:ky
        cmp #<(32+240)          ; right of the picture
        bcs @next
        bra @put
:       lda z:ky
        beq @next               ; column 0
@put:   lda z:kx                ; y
        sta a:VDC_LO
        lda z:kx+1
        sta a:VDC_HI
        lda z:ky                ; x
        sta a:VDC_LO
        lda z:ky+1
        sta a:VDC_HI
        lda (kr)                ; block * 8 + cell * 2; place of the pattern in the pose: block, cell
        tay
        lsr a                   ; / 8 = block
        lsr a
        lsr a
        tax
        lda eb,x                ; block in VRAM
        tax
        tya
        and #6                  ; cell * 2
        clc
        adc blklo,x             ; pattern number of the block
        sta a:VDC_LO
        lda blkhi,x
        sta a:VDC_HI
        ldy #2                  ; which of the three palettes
        lda (kr),y
        tax
        lda pal3,x
        sta a:VDC_LO
        dey                     ; size and mirroring
        lda (kr),y
        ldx mirror
        beq :+
        eor #$08                ; b3 = mirrored
:       sta a:VDC_HI
        inc sat_n
@next:  clc                     ; next record
        lda z:kr
        adc #6
        sta z:kr
        bcc :+
        inc z:kr+1
:       dec z:kn                ; number of sprites
        jne @spr
@out:   rts

; pose ku with kn+1 blocks: find it in the cache or load it. eb = blocks. Carry set = no room
; The cache makes it possible to load only new poses: a walk needs a few poses again and again
pose_vram:
        ldx #31                 ; 32 entries
        ldy z:ku+1
        lda z:ku
@f:     cmp ent_lo,x            ; the same number
        beq @m
@fn:    dex
        bpl @f
        bra @load
@m:     tya
        cmp ent_hi,x            ; high byte
        beq @hit
        lda z:ku
        bra @fn
@hit:   lda sprtick             ; in use in this picture
        sta ent_use,x
        ldy ent_blk,x
        clx                     ; list its blocks
@h:     tya                     ; block Y belongs to the pose
        sta eb,x
        lda blk_nx,y            ; next one of the chain
        tay
        inx
        cpx z:kn+1              ; kn + 1 blocks
        bcc @h
        clc                     ; carry clear = pattern is in VRAM
        rts
@load:  ldx #31                 ; free entry, else the one not used for the longest time
@e:     lda ent_hi,x            ; free entry
        bmi @have
        dex
        bpl @e
        jsr evict               ; none: free one
        bcs @fail
@have:  stx z:kk                ; entry
@room:  lda blk_nf              ; enough blocks
        cmp z:kn+1
        bcs @take
        jsr evict
        bcc @room               ; free more
@fail:  sec
        rts
@take:  ldx z:kk                ; fill in the entry
        lda z:ku
        sta ent_lo,x
        lda z:ku+1
        sta ent_hi,x
        lda sprtick
        sta ent_use,x
        lda blk_fr              ; first block of the free chain
        sta ent_blk,x
        clx
        ldy blk_fr
@t:     tya                     ; take kn+1 blocks from the chain
        sta eb,x
        sty z:kj
        lda blk_nx,y
        tay
        inx
        cpx z:kn+1
        bne @t
        sty blk_fr              ; the rest stays free
        ldx z:kj
        lda #$FF                ; end of the own chain
        sta blk_nx,x
        sec                     ; count them
        lda blk_nf
        sbc z:kn+1
        sta blk_nf
        ldy #2                  ; cells; cell numbers begin behind the two numbers
        stz z:ki
@b:     ldx z:ki                ; VRAM address = block * 256 words
        lda eb,x
        tax
        stz z:kq
        txa
        clc
        adc #>VR_SPR
        sta z:kq+1
        lda #4                  ; 4 cells
        sta z:kj
@c:     lda (kr),y              ; number of the cell
        sta z:kt
        iny
        lda (kr),y
        iny
        sta z:kt+1
        cmp #$FF                ; not used
        beq @skip
        phy
        jsr put_cell            ; 64 words
        ply
@skip:  clc
        lda z:kq
        adc #64                 ; next cell
        sta z:kq
        dec z:kj
        bne @c
        inc z:ki
        lda z:ki
        cmp z:kn+1
        bne @b                  ; next block
        clc
        rts
put_cell:                       ; cell kt -> VRAM kq; the ROM has only the rows from the first to the last used one
; A cell is 16 x 16 dots: 4 planes of 16 words. Empty rows above and below are not stored
        jsr vram_at
        lda #<CELLIX            ; table of addresses
        tam #$04
        lda z:kt
        sta z:kp
        lda z:kt+1
        ora #$40
        sta z:kp+1              ; $4000
        lda (kp)                ; address / 8; low byte
        sta ramcopy+1
        lda z:kp+1
        clc
        adc #$0E                ; high bytes $E00 behind
        sta z:kp+1
        lda (kp)
        tax
        lsr a                   ; / 1024 = bank
        lsr a
        clc
        adc #<CELLBANK
        tam #$04
        txa
        and #3
        ora #$08                ; b3 becomes $40
        asl ramcopy+1           ; * 8
        rol a
        asl ramcopy+1
        rol a
        asl ramcopy+1
        rol a
        sta ramcopy+2
        clc                     ; first used row and number of rows
        lda z:kt                ; number of the cell + start of cellhdr
        adc #<cellhdr
        sta z:kp
        lda z:kt+1
        adc #>cellhdr
        sta z:kp+1
        lda (kp)                ; high digit = first used row, low digit = number of rows - 1
        tax
        and #$0F                ; number - 1
        inc a
        sta z:kt                ; rows
        asl a                   ; 2 bytes per row
        sta ramcopy+5
        stz ramcopy+6
        txa
        lsr a
        lsr a
        lsr a
        lsr a
        sta z:kp                ; empty rows above, below; rows above
        eor #$0F                ; 15 - first
        inc a                   ; + 1
        sec
        sbc z:kt                ; - rows = rows below
        sta z:kp+1
        ldy #4                  ; 4 planes
@l:     ldx z:kp
        beq @d
@a:     st1 #0                  ; empty words
        st2 #0
        dex
        bne @a
@d:     jsr ramcopy             ; the stored rows
        ldx z:kp+1
        beq @n
@b:     st1 #0
        st2 #0
        dex
        bne @b
@n:     clc                     ; next plane
        lda ramcopy+1           ; the source goes on by the bytes of one plane
        adc ramcopy+5
        sta ramcopy+1
        bcc :+                  ; no carry
        inc ramcopy+2
:       dey                     ; four planes
        bne @l
        rts
; Pictures whose sprites are shown now or wait to be shown must keep their patterns
evict:                          ; X = freed entry (the oldest that is not on the screen); carry set = none
        ldy #1                  ; age that must be exceeded
        lda z:req               ; the last picture still waits: the one before it is on the screen
        beq :+
        iny                     ; 2 pictures old at least
:       sty z:kj
        ldy #$FF                ; none found yet
        ldx #31
@l:     lda ent_hi,x            ; free already
        bmi @n
        sec                     ; age
        lda sprtick
        sbc ent_use,x
        cmp z:kj
        bcc @n                  ; younger than the best
        beq @n
        sta z:kj                ; the oldest so far
        phx
        ply
@n:     dex
        bpl @l
        cpy #$FF                ; found one
        bne :+
        lda z:kj                ; nothing: try again when the last picture is shown
        cmp #2
        bne @no
        jsr wait_shown
        bra evict
@no:    sec                     ; give up
        rts
:       phy
        lda #$FF
        sta ent_hi,y            ; entry is free
        lda blk_fr              ; the free chain goes behind its blocks
        pha
        lda ent_blk,y
        sta blk_fr
        tax
@c:     inc blk_nf              ; follow the chain and count
        lda blk_nx,x
        bmi @e                  ; last block
        tax
        bra @c
@e:     pla
        sta blk_nx,x            ; append the old free chain
        plx
        clc
        rts
; Pattern number (VRAM address / 32) of each block
blklo:  .repeat NBLK, i
        .byte <((VR_SPR >> 5) + i * 8)
        .endrepeat
blkhi:  .repeat NBLK, i
        .byte >((VR_SPR >> 5) + i * 8)
        .endrepeat

; The arcade shows its text layer over everything. Here a group of 4 x 2 characters becomes one sprite of 32 x 16 per colour.
; 14 pairs of rows x 8 groups = 112 groups; for each a checksum tells whether something has changed
; ---------------------------------------------------------------- text over the map: sprites of 32 x 16 (4 x 2 characters)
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

; ---------------------------------------------------------------- map
; The two uses of the VRAM (font or tile slots) exclude each other
map_mode:                       ; map patterns replace the font
        jsr display_off
        jsr spr_reset
        jsr txt_reset           ; texts are sprites now
        ldx #BG_SLOTS
@s:     stz slot_k-1,x
        dex                     ; all slots empty
        bne @s
        stz font_ok             ; font is gone
        lda #1
        sta vmode               ; 1 = map
        rts
; Called by the game when a section begins
scroll_regs_write:              ; a new place: draw all of it
        io_on
        lda vmode
        cmp #1
        beq :+
        jsr map_mode
        bra @go
:       jsr display_off
@go:    stz novr                ; no changed tiles
        stz win_ok              ; draw all
        jsr clear_bat
        jsr map_scroll
        lda #14                 ; all texts at once
        jsr txt_scan
        jmp io_restore
; Called by the game in every pass. The map may only change when the picture before is on the screen
scroll_regs_request:            ; once per frame: follow the view
        io_on
        jsr wait_shown
        jsr map_scroll
        jmp io_restore

; The VRAM holds 32 x 16 tiles; the window of 18 x 16 tiles moves over it and rows and columns are drawn just before they are seen
map_scroll:
        clc                     ; scroll registers: x = view_x + 8, y = 16 - view_y
        lda view_x+R+1          ; low bytes lie at + 1
        adc #8
        sta bxr
        lda view_x+R
        adc #0
        and #1                  ; 512 dots
        sta bxr+1
        sec
        lda #16
        sbc view_y+R+1
        sta byr                 ; y counts upwards on the arcade
        lda view_x+R            ; window: 18 columns from view_x / 16, 16 rows from view_y / 16
        sta z:kx+1
        lda view_x+R+1
        ldx #4
@d:     lsr z:kx+1              ; / 16
        ror a
        dex
        bne @d
        sta z:kx
        lda view_y+R            ; the same with y
        sta z:ky+1
        lda view_y+R+1
        ldx #4
@e:     lsr z:ky+1
        ror a
        dex
        bne @e                  ; four times
        sta z:ky                ; lowest visible tile row
        lda win_ok              ; nothing drawn yet
        beq @all
        sec                     ; how far has the window moved
        lda z:kx
        sbc win_x
        sta z:kt
        lda z:kx+1
        sbc win_x+1
        beq @right              ; 0 or more to the right
        inc a                   ; less than one to the left
        bne @all
        lda z:kt
        cmp #$FF
        bne @all
        jsr new_x               ; one tile to the left: draw column kx; new position
        jsr drop_left           ; forget changes in the column that comes in
        cla                     ; leftmost column
        jsr map_col
        bra @vert
@right: lda z:kt
        beq @vert               ; not moved
        cmp #1
        bne @all                ; more than one tile: draw all
        jsr new_x
        jsr drop_right
        lda #17                 ; rightmost column
        jsr map_col
@vert:  sec                     ; the same for rows
        lda z:ky
        sbc win_y
        beq @done
        cmp #1                  ; one up
        beq @up
        cmp #$FF                ; one down
        bne @all
        lda z:ky                ; down: the lowest row is new
        sta win_y
        jsr drop_bottom
        cla                     ; lowest row
        jmp map_row
@up:    lda z:ky
        sta win_y
        jsr drop_top
        lda #15                 ; highest row
        jmp map_row
@done:  rts
@all:   jsr new_x               ; whole window
        lda z:ky                ; remember the place that is drawn now
        sta win_y
        lda #1
        sta win_ok              ; the window is valid from here on
        cla                     ; column 0 of the window
@c:     pha
        jsr map_col             ; one column of 16 tiles
        pla
        inc a                   ; next column
        cmp #18                 ; 18 columns
        bne @c
        rts
new_x:  lda z:kx
        sta win_x
        lda z:kx+1
        sta win_x+1
        rts
; 16 tiles from bottom to top
map_col:                        ; column A of the window
        clc
        adc win_x               ; world column
        sta tx
        lda win_x+1             ; high byte
        adc #0
        sta tx+1
        lda win_y               ; lowest row of the window
        sta ty
        lda #16                 ; 16 rows
        sta tcnt
@l:     jsr map_tile            ; tile at tx, ty
        inc ty                  ; one row higher
        dec tcnt
        bne @l
        rts
; 18 tiles from left to right
map_row:                        ; row A of the window
        clc
        adc win_y               ; world row
        sta ty
        lda win_x               ; leftmost column of the window
        sta tx
        lda win_x+1
        sta tx+1
        lda #18                 ; 18 columns
        sta tcnt
@l:     jsr map_tile
        inc tx                  ; one column to the right
        bne :+
        inc tx+1
:       dec tcnt                ; count
        bne @l
        rts

; Tiles come from the maps in the arcade ROM, except those changed by events
map_tile:                       ; world tile tx, ty -> VRAM
        ldx novr                ; changed by an event ?
        beq @map
        lda ty                  ; the list keeps row * 2 + bit 8 of the column
        asl a
        ora tx+1
        tay
@o:     tya                     ; look through the list
        cmp ov_y-1,x
        bne @on
        lda tx
        cmp ov_x-1,x
        bne @on
        lda ov_h-1,x            ; the changed tile
        sta z:kt+1
        lda ov_l-1,x
        sta z:kt
        jmp ram_word
@on:    dex
        bne @o
@map:   lda ty                  ; screen = (ty / 16) * 28 + tx / 16; 28 x 6 screens of 16 x 16 tiles
        lsr a
        lsr a
        lsr a
        lsr a
        cmp #6                  ; above the world
        bcs @void
        tax
        lda tx+1
        sta z:kt
        lda tx                  ; column / 16
        lsr z:kt
        ror a
        lsr a
        lsr a
        lsr a
        cmp #28                 ; right of the world
        bcs @void
        adc mul28,x             ; carry is clear
        tax
        lda screens+168,x       ; bank; 0 = no screen
        beq @void
        asl a                   ; two pages per arcade bank
        clc
        adc #<ARCBANK
        ldy screens,x           ; high byte of the address
        sty z:kp+1
        cpy #$60                ; second half of the bank
        bcc :+
        inc a
        pha
        tya
        sec
        sbc #$20                ; seen at $4000
        sta z:kp+1
        pla
:       tam #$04                ; $4000
        lda ty                  ; word (15 - ty) * 16 + tx; rows are stored from top to bottom
        eor #$0F
        asl a
        asl a
        asl a
        asl a
        sta z:kt
        lda tx                  ; column in the screen
        and #$0F
        ora z:kt
        asl a                   ; 2 bytes per tile
        sta z:kp
        bcc :+
        inc z:kp+1
:       lda (kp)                ; high byte first
        sta z:kt+1
        ldy #1
        lda (kp),y
        sta z:kt
        lda z:kt+1              ; map format: b7 mirrored, b6-4 colour
        and #$70                ; colour
        sta z:kk
        lda z:kt+1
        and #$80                ; mirrored
        bra tile_go
; Nothing there: empty tile
@void:  jsr bat_addr
        ldx #2                  ; two rows
@v:     st1 #<BLANK
        st2 #>BLANK             ; left cell
        st2 #>BLANK             ; right cell (low byte as before)
        phx
        jsr bat_next
        plx
        dex
        bne @v
        rts
ram_word:                       ; video RAM format: b6 mirrored, b5-3 colour
        lda z:kt+1
        asl a                   ; one place to the left
        and #$70
        sta z:kk
        lda z:kt+1
        asl a
        and #$80
; Each tile has a fixed VRAM slot, chosen so that tiles that can be seen together never share one (make_gfx.py)
; tile kt (number), kk = colour << 4, A b7 = mirrored
tile_go:sta z:kj
        lda #<BGTAB             ; tables of the tiles
        tam #$04
        lda z:kt+1
        and #7
        ora #$48                ; $4800: high part of the first id
        sta z:kp+1
        stz z:kp
        ldy z:kt
        lda (kp),y              ; b7 first is mirrored, b6 both exist
        tax
        eor z:kj                ; is it mirrored as wanted
        and #$80
        beq @first
        txa
        and #$40                ; no other form in the ROM of the port
        beq @first
        ldy #1                  ; the second id
        bra :+
@first: cly
:       sty z:kj
        txa
        and #$0F                ; high part
        sta z:kn+1
        lda z:kp+1
        and #$47                ; $4000: low part
        sta z:kp+1
        ldy z:kt
        lda (kp),y
        clc
        adc z:kj
        sta z:kn                ; kn = id; the tile with its mirroring
        bcc :+
        inc z:kn+1
:       lda z:kn+1
        ora #$50                ; $5000: slot of the id
        sta z:kp+1
        ldy z:kn
        lda (kp),y
        sta z:ki                ; slot
        lda #<BGIDX+2           ; last page of the index
        tam #$04
        lda z:kn+1
        clc
        adc #$50                ; $5000
        sta z:kp+1
        lda (kp),y              ; which tile of the slot
        ldx z:ki
        cmp slot_k,x            ; already in VRAM
        beq @there
        sta slot_k,x
        jsr tile_load           ; no: load its four patterns
@there: jsr bat_addr            ; the four cells
        lda z:ki                ; pattern = VR_TILE / 16 + slot * 4; 4 patterns per slot
        stz z:kt+1              ; 16 bit shift left, twice
        asl a
        rol z:kt+1
        asl a
        rol z:kt+1
        clc                     ; plus the first pattern
        adc #<(VR_TILE >> 4)
        sta z:kt
        lda z:kt+1
        adc #>(VR_TILE >> 4)    ; high byte
        ora z:kk                ; palette
        sta z:kt+1
        jsr two                 ; upper two cells
        jsr bat_next            ; lower two cells
two:    ldx #2
@l:     lda z:kt                ; cell: pattern + palette
        sta a:VDC_LO            ; low byte of the map word
        lda z:kt+1
        sta a:VDC_HI            ; high byte: written
        inc z:kt                ; the next cell is the next pattern
        bne :+
        inc z:kt+1
:       dex
        bne @l
        rts
bat_addr:                       ; kq = VRAM cell of tx, ty
        lda ty
        eor #$0F                ; rows run downwards in the VRAM
        and #$0F
        lsr a                   ; row * 2 * 64; two rows of cells
        sta z:kq+1
        cla
        ror a
        sta z:kq
        lda tx
        and #$1F                ; 32 tiles wide
        asl a
        ora z:kq
        sta z:kq
        jmp vram_at
bat_next:                       ; the cell below
        phx
        clc
        lda z:kq
        adc #64                 ; 64 cells per row
        sta z:kq
        jsr vram_at
        plx
        rts
; A tile is made of 4 patterns of 8 x 8 dots; equal patterns are stored once
tile_load:                      ; id kn -> slot ki
        lda z:ki
        stz z:kq                ; slot * 64 words
        lsr a                   ; 16 bit shift right, twice: * 64 = / 4 of * 256
        ror z:kq
        lsr a
        ror z:kq
        clc                     ; plus the start of the slots
        adc #>VR_TILE
        sta z:kq+1
        jsr vram_at             ; write address
        lda z:kn+1              ; record of 8 bytes: bank id / 1024
        lsr a                   ; / 1024
        lsr a
        clc
        adc #<BGIDX
        tam #$04
        lda z:kn+1              ; rest * 8; b9-8 of the id
        and #3
        sta z:kp+1
        lda z:kn
        asl a
        rol z:kp+1              ; carry into the high byte
        asl a
        rol z:kp+1
        asl a
        rol z:kp+1              ; three shifts done
        sta z:kp
        lda z:kp+1
        ora #$40                ; the window is at $4000
        sta z:kp+1
        ldy #7                  ; record of 8 bytes, copied backwards
@c:     lda (kp),y              ; four numbers of patterns
        sta wdat,y
        dey
        bpl @c
        lda #32                 ; 32 bytes per pattern
        sta ramcopy+5
        stz ramcopy+6
        clx
@p:     lda wdat+1,x
        clc                     ; pattern / 256 = bank
        adc #<BGBANK
        tam #$04
        lda wdat,x
        stz z:kt+1
        ldy #5
@s:     asl a                   ; rest * 32
        rol z:kt+1
        dey
        bne @s
        sta ramcopy+1
        lda z:kt+1
        ora #$40
        sta ramcopy+2
        jsr ramcopy             ; into VRAM
        inx
        inx
        cpx #8                  ; 4 patterns
        bne @p
        rts
; Number of the first screen of each row
mul28:  .byte 0,28,56,84,112,140

; the arcade draws a column or row again when it scrolls in: forget its changed tiles
; In the arcade a changed tile lives in the video RAM until the column is written again. The list does the same, or doors would look wrong
drop_right:
        sec                     ; the column that has left the picture
        lda win_x
        sbc #1
        tay
        lda win_x+1
        sbc #0
        jsr drop_col            ; forget it
        lda drawn_right+R       ; column drawn_right / 16 - 1; and the column the arcade draws now
        sta z:kt
        lda drawn_right+R+1
        ldx #4
@d:     lsr z:kt
        ror a                   ; / 16
        dex                     ; four times
        bne @d
        sec                     ; one column further left
        sbc #1
        tay
        lda z:kt
        sbc #0                  ; borrow
        bra drop_col
drop_left:
        ldy win_x               ; column that has just come in on the left
        lda win_x+1
drop_col:                       ; column A, Y; column 0-511
        and #1
        sta z:kt
        sty z:kt+1
        ldx novr
        beq @r
@l:     lda ov_x-1,x            ; low byte
        cmp z:kt+1
        bne @n
        lda ov_y-1,x
        and #1                  ; b8
        cmp z:kt
        bne @n                  ; other column: keep the entry
        jsr drop                ; take it out
@n:     dex
        bne @l                  ; next entry
@r:     rts
drop_top:
        lda drawn_top+R         ; row the arcade draws now, at the top
        sta z:kt
        lda drawn_top+R+1
        ldx #4
@d:     lsr z:kt
        ror a                   ; / 16
        dex
        bne @d
        dec a                   ; the row above
        bra drop_row
drop_bottom:
        lda win_y
drop_row:
        and #$7F                ; row
        sta z:kt
        ldx novr
        beq @r
@l:     lda ov_y-1,x
        lsr a                   ; entry / 2 = row
        cmp z:kt
        bne @n
        jsr drop
@n:     dex
        bne @l
@r:     rts
drop:   ldy novr                ; entry X: the last one takes its place
        lda ov_x-1,y            ; column
        sta ov_x-1,x
        lda ov_y-1,y            ; row
        sta ov_y-1,x
        lda ov_h-1,y            ; tile, high byte
        sta ov_h-1,x
        lda ov_l-1,y            ; tile, low byte
        sta ov_l-1,x
        dec novr                ; one entry less
        rts

; Called through bg_put for every tile an event changes
bg_putn:                        ; tile changed by the game: A, rB = word, X = column, Y = row * 2 + bit 8
        sta z:kt+1              ; word in the format of the arcade video RAM
        lda z:rB
        sta z:kt
        io_on
        lda z:kj                ; only tiles in the part of the map the arcade has in its video RAM: 20 x 17
        lsr a                   ; row
        sta ty
        cla
        rol a                   ; bit 8 of the column
        sta tx+1
        sec                     ; column in the window; difference of the columns
        lda tx
        sbc win_x
        sta wincol
        lda tx+1
        sbc win_x+1             ; high byte
        and #1                  ; 9 bit columns
        bne @out0               ; far away
        lda wincol
        cmp #20                 ; the arcade keeps 20 columns
        bcs @out0
        sec
        lda ty
        sbc win_y
        sta winrow
        cmp #17                 ; and 17 rows
        bcc @in
@out0:  jmp io_restore
@in:    ldx novr                ; is there an entry already
        beq @new
@f:     lda ov_y-1,x
        cmp z:kj                ; same row
        bne @n
        lda ov_x-1,x
        cmp tx                  ; same column (its b8 is part of the row byte)
        beq @old
@n:     dex                     ; next entry
        bne @f
@new:   ldx novr                ; new entry
        cpx #48                 ; the list is full: draw it only
        bcs @draw
        inx
        stx novr
@old:   lda ov_h-1,x            ; nothing to do when it is there already
        cmp z:kt+1
        bne @set
        lda ov_l-1,x            ; low byte
        cmp z:kt
        bne @set
        lda ov_x-1,x            ; a new entry has old contents in its place
        cmp tx
        bne @set
        lda ov_y-1,x            ; row as well
        cmp z:kj
        beq @out                ; all the same
@set:   lda z:kt+1              ; fill in
        sta ov_h-1,x
        lda z:kt
        sta ov_l-1,x
        lda tx
        sta ov_x-1,x
        lda z:kj
        sta ov_y-1,x
@draw:  lda wincol              ; in the picture ?
        cmp #18                 ; 18 x 16 tiles are in the VRAM
        bcs @out
        lda winrow
        cmp #16
        bcs @out
        jsr ram_word            ; draw it
@out:   jmp io_restore

; ---------------------------------------------------------------- staff roll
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
; The rows have been put in order by make_gfx.py: attribute, 16 tiles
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

; ---------------------------------------------------------------- data
; High byte of the address and bank for each of the 168 screens
screens:.incbin "screens.bin"
; Palette sets: 6 for objects, 1 for text, 13 for the background, 8 row numbers each
palsets:.incbin "palsets.bin"
; Rows of 16 colours as in the arcade ROM
palrows:.incbin "palrows.bin"
; Staff roll
staffrows: .incbin "credits.bin"
; Letters of the title: y, x (words), block, palette
title_sat: .incbin "title_sat.bin"
        .align 256
; Address of each pose record, bank; for each of 36 sets: first pose and three colours
poselo: .incbin "posetab.bin"
posehi = poselo+$400
posebk = poselo+$800
setlo  = poselo+$C00
sethi  = poselo+$C24
setcol = poselo+$C48            ; also from the ROM of the sprite CPU
fontidx_lo = $6C00             ; third bank of the font, see build.py
fontidx_hi = fontidx_lo+$400
        .segment "BSS"
txbuf:  .res 256                ; pattern of a text sprite
font_ok:.res 1                  ; 1 = the font is in VRAM
ttl_new:.res 1                  ; written only
sort_lo:.res 17                 ; sorted objects: depth
sort_hi:.res 17
sort_pl:.res 17                 ; and address
sort_ph:.res 17
txt_end:.res 1                  ; sprites used for text, some of them empty
txt_tail:.res 1
sat_base:.res 1                 ; first sprite behind the figures
dl_n:   .res 1                  ; objects of this picture
wincol: .res 1                  ; column in the window
winrow: .res 1                  ; row in the window
txt_w:  .res 1                  ; columns of the block that are used
crp:    .res 2                  ; row of the staff roll
        .segment "NATIVE"

; ---------------------------------------------------------------- keys -> buttons of the arcade
; Called by read_pads (vertical blank interrupt) with only page $C000 of this bank in place: must stay in the second half
pad_keys:
        clx
@keys:  lda pad,x               ; state of the frame before
        sta padold,x
        lda pnow,x
        sta pad,x
        lda padold,x
        eor #$FF                ; new presses
        and pad,x
        ora padnew,x            ; collected until the game reads them
        sta padnew,x
        jsr fight_keys          ; btn = buttons of the arcade
        lda pad,x               ; directions
        lsr a                   ; the directions are in the high half of pad
        lsr a
        lsr a
        lsr a
        tay                     ; 0-15 = combination of the four directions
        lda dirtab,y            ; the same in the bit order of the arcade
        jsr pad_taps            ; or the stick movement SELECT makes
        ora btn,x               ; together with the buttons
        sta joy,x               ; what the game will read as its controller port
        inx                     ; second controller
        cpx #2
        bne @keys
        lda pad+1               ; without a multitap the second pad reads like the first one: not there until it differs
        cmp pad
        beq :+                  ; same: it may be a copy
        lda #1
        sta p2seen
:       lda p2seen
        bne :+
        stz pad+1
        stz padnew+1
        stz joy+1
:        lda pad                 ; RUN + SELECT + I + II: reset
        and #$0F                ; all four keys
        cmp #$0F
        bne :+
        jmp reset
:       rts
; SELECT of a 6 button pad = head butt: the arcade starts it when the stick is tapped twice to the same side within 8 passes. A = direction
pad_taps:
        pha
        lda dseq,x
        beq @off                ; nothing to do
        pla                     ; the real stick does not count meanwhile
        dec dseq,x
        lda dseq,x              ; 13-0: middle 2 frames, side 4, middle 4, side 4
        and #4
        bne @mid
        jsr pad_face
        bmi @left
        lda #8                  ; right
        rts
@left:  lda #4
        rts
@mid:   cla
        rts
@off:   pla
        rts
pad_face:                       ; N = player X looks to the left
        cpx #1                  ; Y = 0 or $55, the length of an object
        cly
        bcc :+
        ldy #$55
:       lda player1+R+3,y
        rts

; Buttons of pad X: I = punch (button 3 of the arcade), II = kick (button 1), jump (button 2) = SELECT, or I and II together.
; 6 button pad: III = jump, IV = elbow strike (2 + 3), V = turning jump kick (1 + 2), VI = jump kick (2, in the air 1 or 3), SELECT = head butt.
; The first press waits two frames for a second one, so that I + II need not be exact. A short press is made 7 frames long:
; the game collects presses for three passes and drops those that are over by then (8E60).
fight_keys:
        lda pad,x
        and #7                  ; I, II, SELECT
        sta ptmp                ; keys held: b0 punch, b1 kick, b2 jump; b3 IV or V, b4 VI
        lda pthere,x
        beq @old                ; no pad
        lda pext,x
        bpl @old                ; two buttons
        lda padold,x            ; SELECT: only a new press
        eor #$FF
        and ptmp
        and #4
        beq :+
        lda #14                 ; length of the two taps
        sta dseq,x
:       lda #4                  ; it is not the jump key here
        trb ptmp
        lda pext,x
        and #$0F
        tay
        lda sixtab,y
        cmp #5
        bcs @one
        tsb ptmp                ; III or nothing: goes together with I and II as SELECT does on the other pads
        bra @old
@one:   sta ptmp                ; one key for a whole attack: I and II do not count
        lda bold,x
        and #$18
        bne @old
        stz bold,x              ; all of it is new, also if I or II was down before
@old:   lda bold,x              ; keys of the frame before
        eor #$FF
        and ptmp
        beq @same               ; no new one
        ldy bwait,x
        bne @add                ; waiting for a partner: here it is
        ldy bold,x
        bne @emit               ; another key is still held: the new one alone, at once
        sta bacc,x              ; first key: wait
        lda #2
        sta bwait,x
        stz btn,x               ; a gap, so that the game sees a new press
        stz bhold,x
        bra @done
@add:   ora bacc,x
        sta bacc,x
@same:  lda bwait,x
        beq @rel
        dec bwait,x
        bne @done
        lda bacc,x              ; the wait is over: all keys that came
@emit:  sta bmask,x
        and #7
        tay
        lda btntab,y
        sta btn,x
        lda #7                  ; shortest length of a press
        sta bhold,x
        bra @done
@rel:   lda bhold,x
        beq @up
        dec bhold,x
        bra @done
@up:    lda bmask,x
        and #$10                ; VI: the jump has been given, now the kick
        beq :+
        lda #$20                ; belongs to no key: ends by itself
        sta bmask,x
        lda #20                 ; long enough for the take-off
        sta bhold,x
        jsr pad_face            ; button 1 kicks to the left, 3 to the right (950A)
        bmi @kl
        lda #$40
        bra @kick
@kl:    lda #$10
@kick:  sta btn,x
        bra @done
:       lda bmask,x             ; released as soon as one of its keys is up
        and ptmp
        cmp bmask,x
        beq @done
        stz btn,x
@done:  lda ptmp
        sta bold,x
        rts
; index b0 punch, b1 kick, b2 jump; value as in the game: b4 button 1 = kick, b5 button 2 = jump, b6 button 3 = punch
; kick + jump = turning jump kick, punch + jump = elbow strike; punch + kick means nothing on the arcade and is used as jump
btntab: .byte $00,$40,$10,$20,$20,$60,$30,$20
; index L D R U, value b0 down b1 up b2 left b3 right
dirtab: .byte 0,2,8,10, 1,1,9,9, 4,6,4,6, 5,5,5,5

; Every second interrupt gives a new value of 4 bits, low digit first; the channel works as a converter (direct output)
; keys VI V IV III of a 6 button pad -> keys held as above; the higher one wins
sixtab: .byte 0,4,$0D,$0D, $0E,$0E,$0E,$0E, $14,$14,$14,$14, $14,$14,$14,$14
        .assert pad_keys >= $C000, error, "pad_keys must lie in the second half of the bank"
