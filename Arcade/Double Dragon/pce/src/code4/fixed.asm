; CODE4: translated from the arcade code 84E4 - 854D

; Opening scene of missions 1 and 4: own small main loop until both players have reached their start position.
; Mission 1: the garage door opens, the woman is hit and carried off, then the players walk out. Runs at one pass in two frames.
mission_intro:
        ; 84E4 LDA <mission
        lda z:mission
        ; 84E6 BNE loc_84EF
        bne loc_84EF
        ; 84E8 LDA #$05 ; sprite palette set 5 for the woman and the gang
        lda #$05
        ; 84EA STA <pal_set_spr
        sta z:pal_set_spr
        ; 84EC JSR intro_door_init ; garage door of five panels
        jsr intro_door_init
loc_84EF:
        ; 84EF JSR intro_players_init ; place the players at the start of the walk
        jsr intro_players_init
        ; 84F2 LDA nmi_enable
        lda a:nmi_enable
        ; 84F5 ORA #$80
        ora #$80
        ; 84F7 STA nmi_enable
        sta a:nmi_enable
mission_intro_loop:
        ; 84FA CLR sub_done
        stz a:sub_done
        ; 84FD CLR <nmi_state
        stz z:nmi_state
        clc
        ; 84FF LDB com_sprite_n
        ldx a:com_sprite_n
        stx z:rB
        ; 8502 PSHS B
        ldx z:rB
        phx
        ; 8504 JSR far_draw_list_send
        jsr far_s_far_draw_list_send
        ; 8507 JSR intro_door_update ; open the door panel by panel (nothing in mission 4)
        jsr intro_door_update
        ; 850A JSR intro_players_walk ; move the players
        jsr intro_players_walk
        ; 850D JSR intro_kidnap_update ; mission 1: the woman is hit and carried away; ends itself by palette set 0
        jsr intro_kidnap_update
        ; 8510 JSR far_sprites_hide_rest ; no effect: the sprite CPU owns the shared RAM now, com_sprite_n reads $FF and nothing is cleared; the real call is at $8523
        jsr sprites_hide_rest
        ; 8513 JSR far_scroll_update
        jsr scroll_update
        ; 8516 JSR credit_draw
        jsr far_s_credit_draw
loc_8519:
        ; 8519 LDA sub_done ; wait for the sprite list, as in main_loop
        lda a:sub_done
        ; 851C BEQ loc_8519
        beq loc_8519
        ; 851E JSR sub_cpu_halt_wait ; take the shared RAM
        jsr sub_cpu_halt_wait
        ; 8521 PULS B ; number of sprites in the last list
        plx
        stx z:rB
        ; 8523 JSR far_sprites_hide_rest ; blank those the new list does not use
        jsr sprites_hide_rest
        ; 8526 LDA <nmi_state
        lda z:nmi_state
        ; 8528 ORA #$01 ; frame ready
        ora #$01
        ; 852A STA <nmi_state
        sta z:nmi_state
        ; 852C CLR IO_NMI_ACK
        jsr frame_sync
loc_852F:
        ; 852F LDA <nmi_state ; wait for the NMI
        lda z:nmi_state
        ; 8531 ANDA #$02
        and #$02
        ; 8533 BEQ loc_852F
        beq loc_852F
        ; 8535 INC <frame_count
        inc z:frame_count
        ; 8537 LDA intro_ready ; one bit per player
        lda a:intro_ready
        ; 853A ANDA #$03
        and #$03
        ; 853C CMPA #$03
        cmp #$03
        ; 853E BNE mission_intro_loop ; not both there yet; a player who does not play counts as arrived
        bne mission_intro_loop
        ; 8540 LDA <mission ; erase the MISSION text
        lda z:mission
        ; 8542 ANDA #$01
        and #$01
        ; 8544 LDY #intro_erase_msg_tbl
        ldx #<(intro_erase_msg_tbl)
        stx z:rY
        ldx #>(intro_erase_msg_tbl)
        stx z:rY+1
        ; 8548 LDA A,Y
        tay
        lda (rY),y
        ; 854A JSR far_text_print_feb0
        rol a
        eor #1
        ror a
        jsr far_s_far_text_print
        ; 854D RTS
        rts
