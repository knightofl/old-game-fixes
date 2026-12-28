; Video, hand written - frame hand-over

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
