; CODE0: translated from the arcade code 8144 - 9A69

; A coin is in: draw the start page and wait for a start button. Also entered at the end of a game when credits are left.
; Out: player_mask 1 = one player, $83 = two players; credits paid; goes on in game_start. The stack is not reset here.
credit_wait_start:
        ; 8144 LDA #$FF ; stop music and effects as at $80BA
        lda #$FF
        ; 8146 STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 8149 LDB #$FF
        ldx #$FF
        stx z:rB
loc_814B:
        ; 814B DECB
        dec z:rB
        ; 814C BNE loc_814B
        bne loc_814B
        ; 814E LDA #$FE
        lda #$FE
        ; 8150 STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 8153 CLR p1_status ; forget the players of the last game
        stz a:p1_status
        ; 8156 CLR p2_status ; both status bytes 0
        stz a:p2_status
        ; 8159 CLR <player_mask ; nobody has joined yet
        stz z:player_mask
        clc
        ; 815B JSR far_flip_screen_set
        jsr flip_screen_set
        ; 815E JSR far_clear_bg_vram ; empty the screen
        jsr far_n_clear_bg_vram
        ; 8161 JSR far_clear_sprites
        jsr far_n_clear_sprites
        ; 8164 CLR <mission
        stz z:mission
        clc
        ; 8166 JSR far_palette_sets_init ; the start page uses the palettes of mission 1 too
        jsr far_n_palette_sets_init
        ; 8169 JSR far_palette_sets_load
        jsr far_n_palette_sets_load
        ; 816C JSR far_clear_fg_vram
        jsr far_n_clear_fg_vram
        ; 816F JSR far_title_draw ; draw the start page
        jsr far_s_title_draw
credit_wait_loop:
        ; 8172 LDA #$FF ; stop command every frame, so the page is silent apart from the coin sound
        lda #$FF
        ; 8174 STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 8177 INC start_blink_timer
        inc a:start_blink_timer
        ; 817A LDA start_blink_timer
        lda a:start_blink_timer
        ; 817D LDY #blink_time_tbl ; display time of the two blink phases
        ldx #<(blink_time_tbl)
        stx z:rY
        ldx #>(blink_time_tbl)
        stx z:rY+1
        ; 8181 LDB start_blink_phase
        ldx a:start_blink_phase
        stx z:rB
        ; 8184 ANDB #$01 ; phase b0 = 0 text visible, 1 text erased
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 8186 CMPA B,Y ; phase still running
        ldy z:rB
        cmp (rY),y
        rol a
        eor #1
        ror a
        ; 8188 BCS loc_81C7
        bcs loc_81C7
        ; 818A CLR start_blink_timer
        stz a:start_blink_timer
        clc
        ; 818D LDA start_blink_phase ; next phase
        lda a:start_blink_phase
        ; 8190 EORA #$01
        eor #$01
        ; 8192 STA start_blink_phase
        sta a:start_blink_phase
        tax
        ; 8195 BMI loc_81AB ; b7 set: the other text
        bmi loc_81AB
        ; 8197 LDA #$02 ; message 2: PUSH START BUTTON
        lda #$02
        ; 8199 TSTB
        ldx z:rB
        ; 819A BNE loc_81A6
        bne loc_81A6
        ; 819C LDB start_blink_phase ; b7 selects which of the two texts is shown
        ldx a:start_blink_phase
        stx z:rB
        ; 819F EORB #$80
        lda z:rB
        eor #$80
        sta z:rB
        ; 81A1 STB start_blink_phase
        ldx z:rB
        stx a:start_blink_phase
        ; 81A4 LDA #$84 ; message 4 is the longest of the three: erasing it clears any of them
        lda #$84
loc_81A6:
        ; 81A6 JSR far_text_print_feb0
        jsr far_text_print
        ; 81A9 BRA loc_81C7
        bra loc_81C7
loc_81AB:
        ; 81AB LDA #$03 ; message 3: 1 PLAYER ONLY
        lda #$03
        ; 81AD PSHS B
        ldx z:rB
        phx
        ; 81AF LDB <credits ; BCD, 1 = a single credit
        ldx z:credits
        stx z:rB
        ; 81B1 DECB
        dec z:rB
        ; 81B2 BEQ loc_81B5 ; exactly one credit
        beq loc_81B5
        ; 81B4 INCA  ; message 4: ONE OR TWO PLAYERS
        inc a
loc_81B5:
        ; 81B5 PULS B
        plx
        stx z:rB
        ; 81B7 TSTB
        ldx z:rB
        ; 81B8 BNE loc_81C4
        bne loc_81C4
        ; 81BA LDA start_blink_phase
        lda a:start_blink_phase
        ; 81BD EORA #$80
        eor #$80
        ; 81BF STA start_blink_phase
        sta a:start_blink_phase
        ; 81C2 LDA #$84
        lda #$84
loc_81C4:
        ; 81C4 JSR far_text_print_feb0
        jsr far_text_print
loc_81C7:
        ; 81C7 JSR credit_draw ; CREDIT text and number
        jsr credit_draw
        ; 81CA LDA #$01
        lda #$01
        ; 81CC JSR delay_frames
        jsr far_s_delay_frames
        ; 81CF LDB IO_P1 ; start buttons, active low
        ldx a:io_p1
        stx z:rB
        ; 81D2 COMB
        lda z:rB
        eor #$FF
        sta z:rB
        ; 81D3 ANDB #$C0 ; b6 = start 1, b7 = start 2
        lda z:rB
        and #$C0
        sta z:rB
        ; 81D5 BEQ credit_wait_loop
        bne *+5
        jmp credit_wait_loop
        ; 81D7 CMPB #$40 ; start 1 alone
        ldx z:rB
        cpx #$40
        ; 81D9 BNE loc_81E3
        bne loc_81E3
        ; 81DB LDA <player_mask ; one player game
        lda z:player_mask
        ; 81DD ORA #$01 ; b0 = player 1, b7 clear = one player game
        ora #$01
        ; 81DF STA <player_mask
        sta z:player_mask
        ; 81E1 BRA credit_pay
        bra credit_pay
loc_81E3:
        ; 81E3 CMPB #$80 ; start 2 alone; both together are ignored
        ldx z:rB
        cpx #$80
        ; 81E5 BNE credit_wait_loop
        beq *+5
        jmp credit_wait_loop
        ; 81E7 LDB <credits
        ldx z:credits
        stx z:rB
        ; 81E9 CMPB #$02 ; a two player game needs two credits
        ldx z:rB
        cpx #$02
        ; 81EB BCS credit_wait_loop
        bcs *+5
        jmp credit_wait_loop
        ; 81ED LDA <player_mask ; both players and b7 = two player game
        lda z:player_mask
        ; 81EF ORA #$83
        ora #$83
        ; 81F1 STA <player_mask
        sta z:player_mask
        ; 81F3 LDA <credits ; first of the two credits
        lda z:credits
        ; 81F5 ADDA #$99 ; BCD - 1 (adding $99 and DAA)
        sed
        clc
        adc #$99
        cld
        ; 81F7 DAA
        ; 81F8 STA <credits
        sta z:credits

; Pay one credit (the second one of a two player game) and start.
credit_pay:
        ; 81FA LDA <credits ; second credit, or the only one
        lda z:credits
        ; 81FC ADDA #$99 ; BCD - 1
        sed
        clc
        adc #$99
        cld
        ; 81FE DAA
        ; 81FF STA <credits
        sta z:credits

; Start a game, or the demo when in_game is 0. In: in_game, player_mask. Sets lives, difficulty and score,
; then falls through game_ram_clear and mission_start into the main loop.
game_start:
        ; 8201 LDA <in_game ; 0 = the demo
        lda z:in_game
        ; 8203 BNE loc_8209
        bne loc_8209
        ; 8205 LDA #$83 ; the demo always runs with two players
        lda #$83
        ; 8207 STA <player_mask
        sta z:player_mask
loc_8209:
        ; 8209 LDA #$02 ; tmp0 b1: lives_from_dsw returns the value for both players
        lda #$02
        ; 820B STA <tmp0 ; lives for both players into tmp0 / tmp1
        sta z:tmp0
        ; 820D BSR lives_from_dsw
        jsr far_s_lives_from_dsw
        ; 820F LDD <tmp0
        ldx z:tmp0+1
        stx z:rB
        lda z:tmp0
        ; 8211 STA p1_lives
        sta a:p1_lives
        ; 8214 STB p2_lives ; same number for player 2
        ldx z:rB
        stx a:p2_lives
        ; 8217 TST <player_mask ; b7 = two player game
        ldx z:player_mask
        ; 8219 BMI loc_821E
        bmi loc_821E
        ; 821B CLR p2_lives ; one player game: player 2 has no lives
        stz a:p2_lives
loc_821E:
        ; 821E LDA IO_DSW1
        lda a:io_dsw1
        ; 8221 COMA  ; switches are active low
        eor #$FF
        ; 8222 ANDA #$03
        and #$03
        ; 8224 LDX #difficulty_tbl
        ldx #<(difficulty_tbl)
        stx z:rX
        ldx #>(difficulty_tbl)
        stx z:rX+1
        ; 8227 LDA A,X
        tay
        lda (rX),y
        ; 8229 STA <difficulty
        sta z:difficulty
        ; 822B LDA #$40 ; energy $40; has no effect, the clear at $8291 removes it and the players get it again when they are placed
        lda #$40
        ; 822D STA p1_energy
        sta a:p1_energy
        ; 8230 STA p2_energy
        sta a:p2_energy
        ; 8233 CLR player1+$4D ; +$4D = extra lives earned by score; cleared again below
        stz a:player1+$4D
        ; 8236 CLR player2+$4D
        stz a:player2+$4D
        ; 8239 TST <in_game
        ldx z:in_game
        ; 823B BEQ loc_8255
        beq game_ram_clear
        ; 823D LDD #$0000 ; score 000000 for both; the demo leaves the score alone, the clear below removes it anyway
        stz z:rB
        lda #$00
        ; 8240 STD p1_score
        sta a:p1_score
        ldx z:rB
        stx a:p1_score+1
        ; 8243 STA player1+$4B
        sta a:player1+$4B
        ; 8246 STD p2_score
        sta a:p2_score
        ldx z:rB
        stx a:p2_score+1
        ; 8249 STA player2+$4B
        sta a:player2+$4B
        ; 824C STA <area_no ; first section of mission 1
        sta z:area_no
        ; 824E STA <mission
        sta z:mission
        ; 8250 STA <section
        sta z:section
        ; 8252 STA stage_flags ; clear the section end flags
        sta a:stage_flags
loc_8255:
        ; 8255 BRA game_ram_clear
        bra game_ram_clear

; Clear the game variables twice, keep only the lives.
game_ram_clear:
        ; 827F LDA p1_lives ; the lives survive the clear
        lda a:p1_lives
        ; 8282 LDB p2_lives
        ldx a:p2_lives
        stx z:rB
        ; 8285 PSHS B,A
        ; 8287 CLR nmi_enable ; no transfer while the picture is cleared
        stz a:nmi_enable
        clc
        ; 828A LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 828D LDY #game_ram_size ; $03A2-$0E70: all object records and game variables
        ldx #<(game_ram_size)
        stx z:rY
        ldx #>(game_ram_size)
        stx z:rY+1
        ; 8291 JSR far_mem_clear
        jsr mem_clear
        ; 8294 LDX #$0060 ; $0060-$007F
        ldx #$60
        stx z:rX
        stz z:rX+1
        ; 8297 LDY #$0020
        ldx #$20
        stx z:rY
        stz z:rY+1
        ; 829B JSR far_mem_clear ; pending messages
        jsr mem_clear
        ; 829E JSR far_clear_sprites ; also takes player 1 out of play (clears +0)
        jsr far_n_clear_sprites
        ; 82A1 JSR far_clear_fg_vram
        jsr far_n_clear_fg_vram
        ; 82A4 JSR far_clear_bg_vram
        jsr far_n_clear_bg_vram
        ; 82A7 JSR far_flip_screen_set
        jsr flip_screen_set
        ; 82AA PULS A,B
        ; 82AC STA p1_lives
        sta a:p1_lives
        ; 82AF STB p2_lives
        ldx z:rB
        stx a:p2_lives
        ; 82B2 CLR pal_queue_n ; forget queued palette writes
        stz a:pal_queue_n
        clc
        ; 82B5 JSR far_palette_sets_init
        jsr far_n_palette_sets_init
        ; 82B8 LDA p1_status ; no effect: the status bytes were cleared at $8291
        lda a:p1_status
        ; 82BB ANDA #$83
        and #$83
        ; 82BD STA p1_status
        sta a:p1_status
        ; 82C0 LDA p2_status
        lda a:p2_status
        ; 82C3 ANDA #$83
        and #$83
        ; 82C5 STA p2_status
        sta a:p2_status
        ; 82C8 LDA p1_lives ; the same clear again; lives are saved around it. Changes nothing
        lda a:p1_lives
        ; 82CB LDB p2_lives
        ldx a:p2_lives
        stx z:rB
        ; 82CE PSHS B,A
        ; 82D0 JSR far_clear_bg_vram ; second time as well
        jsr far_n_clear_bg_vram
        ; 82D3 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 82D6 LDY #game_ram_size
        ldx #<(game_ram_size)
        stx z:rY
        ldx #>(game_ram_size)
        stx z:rY+1
        ; 82DA JSR far_mem_clear
        jsr mem_clear
        ; 82DD PULS A,B
        ; 82DF STA p1_lives
        sta a:p1_lives
        ; 82E2 STB p2_lives
        ldx z:rB
        stx a:p2_lives

; Set up the mission in mission / section: palettes, map, status display, clock, music. Also entered from stage_end for the next mission.
; Missions 1 and 4 (0 and 3 in RAM) open with a scene in which the players walk in.
mission_start:
        ; 82E5 LDX #mission_palette_tbl
        ldx #<(mission_palette_tbl)
        stx z:rX
        ldx #>(mission_palette_tbl)
        stx z:rX+1
        ; 82E8 LDB <mission ; sprite palette set = mission number
        ldx z:mission
        stx z:rB
        ; 82EA LDA B,X
        ldy z:rB
        lda (rX),y
        ; 82EC STA <pal_set_spr
        sta z:pal_set_spr
        ; 82EE TSTB  ; only mission 1 sets the background palette here, the others get it from the scroll code by position
        ldx z:rB
        ; 82EF BNE loc_82F7
        bne loc_82F7
        ; 82F1 ADDB #$04 ; only for mission 0: entry 4
        lda z:rB
        clc
        adc #$04
        sta z:rB
        ; 82F3 LDA B,X
        ldy z:rB
        lda (rX),y
        ; 82F5 STA <pal_set_bg
        sta z:pal_set_bg
loc_82F7:
        ; 82F7 CLR <pal_set_fg ; the only text palette set
        stz z:pal_set_fg
        clc
        ; 82F9 JSR far_palette_sets_load ; load the changed palette sets
        jsr far_n_palette_sets_load
        ; 82FC JSR far_stage_scroll_init ; map, camera and start position of the mission
        jsr far_s_stage_scroll_init
        ; 82FF JSR far_hud_draw ; frame, labels and scores of the status display
        jsr far_s_far_hud_draw
        ; 8302 JSR far_clock_init ; start the mission timer
        jsr far_s_far_clock_init
        ; 8305 JSR bank5_or
        jsr bank5_or
        ; 8308 JSR v_hud_draw_lives ; lives
        jsr far_s_hud_draw_lives
        ; 830B JSR bank0_select
        jsr bank0_select
        ; 830E LDA p1_status
        lda a:p1_status
        ; 8311 ANDA #$5F ; back in the game: b7 (out) and b5 (name entry) off, b6 (stage finished) is already 0
        and #$5F
        ; 8313 STA p1_status
        sta a:p1_status
        ; 8316 LDA p2_status
        lda a:p2_status
        ; 8319 ANDA #$5F
        and #$5F
        ; 831B STA p2_status
        sta a:p2_status
        ; 831E LDA <mission ; the scene exists in missions 1 and 4 only
        lda z:mission
        ; 8320 BEQ loc_8326
        beq loc_8326
        ; 8322 CMPA #$03
        cmp #$03
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8324 BNE loc_8329
        bne loc_8329
loc_8326:
        ; 8326 JSR mission_intro
        jsr far_s_mission_intro
loc_8329:
        ; 8329 LDA #$80 ; marker above every active player
        lda #$80
        ; 832B LDB #$35 ; energy $35 at the start of a mission, the same as after a lost life
        ldx #$35
        stx z:rB
        ; 832D TST player1 ; player 1 active
        ldx a:player1
        ; 8330 BPL loc_8338
        bpl loc_8338
        ; 8332 STA p1_marker
        sta a:p1_marker
        ; 8335 STB p1_energy ; the energy bar is drawn full from here
        ldx z:rB
        stx a:p1_energy
loc_8338:
        ; 8338 TST player2
        ldx a:player2
        ; 833B BPL loc_8343
        bpl loc_8343
        ; 833D STA p2_marker ; the same for player 2
        sta a:p2_marker
        ; 8340 STB p2_energy
        ldx z:rB
        stx a:p2_energy
loc_8343:
        ; 8343 LDA <in_game
        lda z:in_game
        ; 8345 BNE loc_8351
        bne loc_8351
        ; 8347 LDD #$0458 ; the demo lasts $458 = 1112 passes, about 20 seconds
        ldx #$58
        stx z:rB
        lda #$04
        ; 834A STD demo_timer
        sta a:demo_timer
        ldx z:rB
        stx a:demo_timer+1
        ; 834D LDA #$01 ; sound 1 for the demo
        lda #$01
        ; 834F BRA loc_8359
        bra loc_8359
loc_8351:
        ; 8351 LDY #mission_music_tbl ; music of the mission
        ldx #<(mission_music_tbl)
        stx z:rY
        ldx #>(mission_music_tbl)
        stx z:rY+1
        ; 8355 LDA <mission
        lda z:mission
        ; 8357 LDA A,Y
        tay
        lda (rY),y
loc_8359:
        ; 8359 JSR far_sound_play
        jsr sound_play
        ; 835C BRA play_start
        bra play_start

; Switch the frame transfer on and enter the main loop. Also the way back after a lost game was continued.
play_start:
        ; 836A LDA nmi_enable
        ldx #$FF
        txs
        lda a:nmi_enable
        ; 836D ORA #$80
        ora #$80
        ; 836F STA nmi_enable ; b7 = the NMI may copy frames
        sta a:nmi_enable
        ; 8372 CLR stage_ending ; not in the stage end sequence: a continue comes back here
        stz a:stage_ending

; One pass per frame at best. Order: hand the draw list of the last pass to the sprite CPU, run the game logic while it works,
; wait for its sprite list, let the NMI copy everything, then look at the status of the players.
; The picture is one pass behind the logic. Leaves through stage_end, all_players_out or demo_end; those are jumps, the stack is level.
main_loop:
        ; 8375 CLR sub_done ; the IRQ sets it when the sprite list is complete
        stz a:sub_done
        ; 8378 CLR <nmi_state
        stz z:nmi_state
        clc
        ; 837A LDB com_sprite_n ; sprites in the previous list, needed by sprites_blank_rest below
        ldx a:com_sprite_n
        stx z:rB
        ; 837D PSHS B ; kept on the stack over the whole pass
        ldx z:rB
        phx
        ; 837F JSR far_draw_list_send ; give the queued objects to the sprite CPU (it works in parallel to the code below)
        jsr far_draw_list_send
        ; 8382 JSR far_hits_check ; hit tests of players, enemies and items, with the positions of the last pass
        jsr far_s_hits_check
        ; 8385 JSR players_update ; player 1 and 2: input, state, movement, joining, name entry
        jsr players_update
        ; 8388 JSR far_enemies_update ; enemies
        jsr enemies_update
        ; 838B JSR far_enemies_spawn ; new enemies by the script of the section
        jsr far_s_enemies_spawn
        ; 838E JSR far_stage_items_update ; doors, lifts and other machinery of the mission
        jsr far_stage_items_update
        ; 8391 JSR far_items_update ; weapons and items
        jsr items_update
        ; 8394 JSR far_mission_events_run ; mission events
        jsr mission_events_run
        ; 8397 JSR far_clock_update ; game clock, stops when the last enemy of a section is gone
        jsr far_clock_update
        ; 839A JSR b3_player_markers ; markers above the players
        jsr b3_player_markers
        ; 839D JSR bank5_or
        jsr bank5_or
        ; 83A0 JSR v_hud_draw_energy ; energy bars
        jsr hud_draw_energy
        ; 83A3 JSR bank0_select
        jsr bank0_select
        ; 83A6 JSR far_msg_slots_run ; delayed messages
        jsr msg_slots_run
        ; 83A9 JSR far_sign_update ; blinking sign
        jsr far_sign_update
        ; 83AC JSR credit_number_draw ; credit number
        jsr credit_number_draw
        ; 83AF JSR far_scroll_update ; scrolling
        jsr far_s_scroll_update
        ; 83B2 JSR demo_energy_refill ; only in the demo
        jsr demo_energy_refill
        ; 83B5 LDA <mission
        lda z:mission
        ; 83B7 CMPA #$03 ; mission 4 only
        cmp #$03
        ; 83B9 BNE main_wait_sprites
        bne main_wait_sprites
        ; 83BB JSR b3_item0f_update ; bullets of the last boss
        rol a
        eor #1
        ror a
        jsr b3_item0f_update
        ; 83BE JSR b3_ending_object_update ; the woman at the end of the mission
        jsr b3_ending_object_update

; End of the logic: wait for the sprite CPU, let the NMI transfer the frame.
main_wait_sprites:
        ; 83C1 LDA sub_done ; wait for the IRQ of the sprite CPU
        lda a:sub_done
        ; 83C4 BEQ main_wait_sprites
        beq main_wait_sprites
        ; 83C6 JSR sub_cpu_halt_wait ; stop the sprite CPU: only then the main CPU and the NMI can read the shared RAM
        jsr sub_cpu_halt_wait
        ; 83C9 PULS B
        plx
        stx z:rB
        ; 83CB JSR far_sprites_hide_rest ; blank the sprites the previous list had and the new one does not have
        jsr sprites_hide_rest
        ; 83CE LDA <nmi_state
        lda z:nmi_state
        ; 83D0 ORA #$01 ; frame ready: let the NMI transfer it
        ora #$01
        ; 83D2 STA <nmi_state
        sta z:nmi_state
        ; 83D4 CLR IO_NMI_ACK ; acknowledge: drops an NMI request that is still pending
        jsr frame_sync
loc_83D7:
        ; 83D7 LDA <nmi_state ; the NMI handler sets b1 after the copy
        lda z:nmi_state
        ; 83D9 ANDA #$02 ; wait for the NMI
        and #$02
        ; 83DB BEQ loc_83D7
        beq loc_83D7
        ; 83DD INC <frame_count
        inc z:frame_count
        ; 83DF LDA stage_flags ; section end flags b7/b6 and no enemy left: the section is won
        lda a:stage_flags
        ; 83E2 ANDA #$C0 ; b7 = final enemy or boss gone, b6 = last wave of the section gone
        and #$C0
        ; 83E4 BEQ main_check_status
        beq main_check_status
        ; 83E6 LDA enemy_count
        lda a:enemy_count
        ; 83E9 BNE main_check_status ; enemies left: go on
        bne main_check_status
        ; 83EB LDA p1_status ; both get the bit, also a player who is out of the game (this matters in all_players_out)
        lda a:p1_status
        ; 83EE ORA #$40 ; status b6 = stage finished
        ora #$40
        ; 83F0 STA p1_status
        sta a:p1_status
        ; 83F3 LDA p2_status
        lda a:p2_status
        ; 83F6 ORA #$40
        ora #$40
        ; 83F8 STA p2_status
        sta a:p2_status

; Evaluate the status bytes: both out, stage finished, or the next pass.
main_check_status:
        ; 83FB LDA p2_status ; collect both status bits: b7/b6 = player 1 out / finished, b5/b4 = player 2
        lda a:p2_status
        ; 83FE ANDA #$C0 ; the two bits of player 2 move to b5-b4
        and #$C0
        ; 8400 LSRA
        lsr a
        ; 8401 LSRA
        lsr a
        ; 8402 STA <tmp0 ; b5/b4 = player 2
        sta z:tmp0
        ; 8404 LDA p1_status ; player 1 stays at b7-b6
        lda a:p1_status
        ; 8407 ANDA #$C0
        and #$C0
        ; 8409 ORA <tmp0
        ora z:tmp0
        ; 840B ANDA #$F0
        and #$F0
        ; 840D TFR A,B
        sta z:rB
        ; 840F ANDA #$A0 ; b7 and b5 = out of the game
        and #$A0
        ; 8411 CMPA #$A0 ; b7 and b5 both set
        cmp #$A0
        ; 8413 LBEQ all_players_out ; both players are out
        bne *+5
        jmp all_players_out
        ; 8417 ANDB #$50
        lda z:rB
        and #$50
        sta z:rB
        ; 8419 LBNE stage_end ; at least one player has finished the stage
        bne stage_end
        ; 841D LDA <in_game ; a real game: next pass
        lda z:in_game
        ; 841F LBNE main_loop
        beq *+5
        jmp main_loop
        ; 8423 LDD demo_timer ; demo: count down
        ldx a:demo_timer+1
        stx z:rB
        lda a:demo_timer
        ; 8426 SUBD #$0001
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
        ; 8429 STD demo_timer
        sta a:demo_timer
        ldx z:rB
        stx a:demo_timer+1
        tax
        ora z:rB
        sax
        ; 842C BEQ demo_end ; time over: high score page
        beq demo_end
        ; 842E JMP main_loop
        jmp main_loop

; The demo is over: high score page, then the attract mode from the start.
demo_end:
        ; 843C CLR nmi_enable
        stz a:nmi_enable
        clc
        ; 843F LDA #$FF ; stop music and effects
        lda #$FF
        ; 8441 STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 8444 JSR far_clear_fg_vram ; empty the screen
        jsr far_n_clear_fg_vram
        ; 8447 JSR far_clear_bg_vram
        jsr far_n_clear_bg_vram
        ; 844A JSR far_clear_sprites
        jsr far_n_clear_sprites
        ; 844D LDA #$FE
        lda #$FE
        ; 844F STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 8452 LDA <bank_shadow ; bank 3 = high score code
        lda z:bank_shadow
        ; 8454 ORA #$60
        ora #$60
        ; 8456 STA IO_BANKSWITCH
        jsr setbank
        ; 8459 STA <bank_shadow
        sta z:bank_shadow
        ; 845B JSR b3_hiscore_show ; shows the page for $FF + $40 = 319 frames
        jsr far_s_hiscore_show
        ; 845E LDA <bank_shadow ; back to bank 0
        lda z:bank_shadow
        ; 8460 ANDA #$1F
        and #$1F
        ; 8462 STA IO_BANKSWITCH
        jsr setbank
        ; 8465 STA <bank_shadow
        sta z:bank_shadow
        ; 8467 JMP attract_start
        jmp far_s_attract_start

; A stage is finished: bonus, then a loop that walks the players out (steps in stage_end_phase, AEE4), then the next mission,
; the ending or the final duel. In: mission, section. Does not return, all exits are jumps.
stage_end:
        ; 8550 LDA #$80 ; tells the continue code to come back here
        lda #$80
        ; 8552 STA stage_ending
        sta a:stage_ending
        ; 8555 LDA #$FE ; stop the effects (moving floor)
        lda #$FE
        ; 8557 STA IO_SOUNDLATCH
        jsr snd_cmd
        ; 855A LDB #$FF ; let the sound CPU take the command
        ldx #$FF
        stx z:rB
loc_855C:
        ; 855C DECB
        dec z:rB
        ; 855D BNE loc_855C
        bne loc_855C
        ; 855F CLRA
        cla
        clc
        ; 8560 JSR far_sign_draw ; A = 0: erase the blinking sign
        jsr far_s_far_sign_draw
        ; 8563 CLR sign_active ; no sign pending
        stz a:sign_active
        ; 8566 CLR wall_broken ; all walls of mission 3 are whole again
        stz a:wall_broken
        clc
        ; 8569 LDA #$0C ; sound $0C
        lda #$0C
        ; 856B JSR far_sound_play ; music of a cleared stage
        jsr sound_play
        ; 856E LDA <mission
        lda z:mission
        ; 8570 CMPA #$03 ; no bonus after mission 4 ...
        cmp #$03
        ; 8572 BEQ loc_85D1
        bne *+5
        jmp loc_85D1
        ; 8574 CMPA #$02 ; ... and after the first part of mission 3
        cmp #$02
        ; 8576 BNE loc_857C
        bne loc_857C
        ; 8578 TST <section ; 0 = first part of mission 3
        ldx z:section
        ; 857A BEQ loc_85D1 ; first part of mission 3: only a walk into the base, no bonus, area_no stays
        bne *+5
        jmp loc_85D1
loc_857C:
        ; 857C CLR <area_no
        stz z:area_no
        ; 857E LDA nmi_enable ; freeze the picture during the bonus text
        lda a:nmi_enable
        ; 8581 ANDA #$7F
        and #$7F
        ; 8583 STA nmi_enable
        sta a:nmi_enable
        ; 8586 LDY #bonus_msg_tbl
        ldx #<(bonus_msg_tbl)
        stx z:rY
        ldx #>(bonus_msg_tbl)
        stx z:rY+1
        ; 858A LDA <mission
        lda z:mission
        ; 858C LDA A,Y
        tay
        lda (rY),y
        ; 858E CMPA #$FF
        cmp #$FF
        ; 8590 BEQ loc_85D1
        beq loc_85D1
        ; 8592 TFR A,B ; B keeps the message; delay_frames and the text routine do not change it
        sta z:rB
        ; 8594 JSR far_text_print_feb0 ; bonus value, $15-$17: 3000, 5000, 8000
        rol a
        eor #1
        ror a
        jsr far_text_print
        ; 8597 LDA #$14 ; message $14: BONUS POINT
        lda #$14
        ; 8599 JSR far_text_print_feb0
        jsr far_text_print
        ; 859C LDA #$40
        lda #$40
        ; 859E JSR delay_frames ; show it for 64 frames
        jsr far_s_delay_frames
        ; 85A1 TFR B,A ; message with the bonus again
        lda z:rB
        ; 85A3 ORA #$80 ; erase both texts
        ora #$80
        ; 85A5 JSR far_text_print_feb0
        jsr far_text_print
        ; 85A8 LDA #$94
        lda #$94
        ; 85AA JSR far_text_print_feb0
        jsr far_text_print
        ; 85AD LDA <mission
        lda z:mission
        ; 85AF LDY #bonus_score_tbl
        ldx #<(bonus_score_tbl)
        stx z:rY
        ldx #>(bonus_score_tbl)
        stx z:rY+1
        ; 85B3 LDA A,Y ; score table index of the bonus
        tay
        lda (rY),y
        ; 85B5 PSHS A
        pha
        ; 85B7 LDX #player1 ; only active players
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 85BA LDB player1
        ldx a:player1
        stx z:rB
        ; 85BD BPL loc_85C2 ; not active (just died): no bonus
        bpl loc_85C2
        ; 85BF JSR far_score_add_faf8 ; add to the score of player 1
        jsr far_s_score_add
loc_85C2:
        ; 85C2 LEAX <$5E,X
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L718_
        inc z:rX+1
L718_:
        tya
        plp
        ; 85C5 LDB player2
        ldx a:player2
        stx z:rB
        ; 85C8 BPL loc_85CF
        bpl loc_85CF
        ; 85CA LDA ,S ; the score index again
        tsx
        lda a:$2101+0,x
        ; 85CC JSR far_score_add_faf8 ; the same for player 2
        jsr far_s_score_add
loc_85CF:
        ; 85CF PULS A
        pla
loc_85D1:
        ; 85D1 LDA <mission
        lda z:mission
        ; 85D3 CMPA #$02 ; first part of mission 3 has no sound of its own
        cmp #$02
        ; 85D5 BNE loc_85DB
        bne loc_85DB
        ; 85D7 TST <section ; first part of mission 3
        ldx z:section
        ; 85D9 BEQ stage_end_resume
        beq stage_end_resume
loc_85DB:
        ; 85DB LDY #stage_end_sound_tbl
        ldx #<(stage_end_sound_tbl)
        stx z:rY
        ldx #>(stage_end_sound_tbl)
        stx z:rY+1
        ; 85DF LDA A,Y
        tay
        lda (rY),y
        ; 85E1 CMPA #$FF ; no sound
        cmp #$FF
        ; 85E3 BEQ stage_end_resume
        beq stage_end_resume
        ; 85E5 JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play

; Loop of the stage end. A continue during it comes back here (continue_accepted).
stage_end_resume:
        ; 85E8 LDA nmi_enable
        lda a:nmi_enable
        ; 85EB ORA #$80 ; b7 = frame transfer on again
        ora #$80
        ; 85ED STA nmi_enable
        sta a:nmi_enable
stage_end_loop:
        ; 85F0 CLR sub_done
        stz a:sub_done
        ; 85F3 CLR <nmi_state
        stz z:nmi_state
        clc
        ; 85F5 LDB com_sprite_n
        ldx a:com_sprite_n
        stx z:rB
        ; 85F8 PSHS B
        ldx z:rB
        phx
        ; 85FA JSR far_draw_list_send ; the same frame as main_loop from here on
        jsr far_draw_list_send
        ; 85FD JSR far_mission_events_run ; doors, lift and gate used by the walk
        jsr mission_events_run
        ; 8600 JSR b3_ending_update ; ending of mission 4 for a single survivor; B = 0 while it has the control
        jsr far_s_b3_ending_update
        ; 8603 LDA <mission
        lda z:mission
        ; 8605 CMPA #$04
        cmp #$04
        ; 8607 BEQ loc_8621 ; mission = 4: the ending is over
        beq loc_8621
        ; 8609 TSTB
        ldx z:rB
        ; 860A BEQ stage_end_wait_sprites ; ending: only name entry and display
        beq stage_end_wait_sprites
        ; 860C JSR stage_end_update ; move the players to the next step of the sequence
        rol a
        eor #1
        ror a
        jsr far_s_stage_end_update
        ; 860F JSR far_enemies_update
        jsr enemies_update
        ; 8612 JSR far_items_update ; items still fly and fall
        jsr items_update
        ; 8615 JSR far_enemies_spawn ; already creates the enemies of the next section
        jsr far_s_enemies_spawn
        ; 8618 JSR credit_draw
        jsr credit_draw
        ; 861B JSR far_scroll_update
        jsr far_s_scroll_update
        ; 861E JSR b3_ending_object_update ; the woman at the end of mission 4
        jsr b3_ending_object_update
loc_8621:
        ; 8621 JSR ending_name_entry ; letters of the high score name
        jsr far_s_ending_name_entry
stage_end_wait_sprites:
        ; 8624 LDA sub_done ; wait for the sprite list, transfer, wait for the NMI: as in main_loop
        lda a:sub_done
        ; 8627 BEQ stage_end_wait_sprites
        beq stage_end_wait_sprites
        ; 8629 JSR sub_cpu_halt_wait
        jsr sub_cpu_halt_wait
        ; 862C PULS B
        plx
        stx z:rB
        ; 862E JSR far_sprites_hide_rest ; blank the sprites that are no longer used
        jsr sprites_hide_rest
        ; 8631 LDA <nmi_state ; frame ready for the NMI
        lda z:nmi_state
        ; 8633 ORA #$01
        ora #$01
        ; 8635 STA <nmi_state
        sta z:nmi_state
        ; 8637 CLR IO_NMI_ACK
        jsr frame_sync
loc_863A:
        ; 863A LDA <nmi_state
        lda z:nmi_state
        ; 863C ANDA #$02 ; transferred
        and #$02
        ; 863E BEQ loc_863A
        beq loc_863A
        ; 8640 LDA stage_end_phase
        lda a:stage_end_phase
        ; 8643 ANDA #$3F ; only in step 0; b7 (step started) does not count
        and #$3F
        ; 8645 BNE loc_8659
        bne loc_8659
        ; 8647 LDA player1 ; somebody is still active
        lda a:player1
        ; 864A ORA player2
        ora a:player2
        ; 864D BMI loc_8659
        bmi loc_8659
        ; 864F LDA p1_lives ; somebody has a life left and will be put back
        lda a:p1_lives
        ; 8652 ORA p2_lives
        ora a:p2_lives
        ; 8655 LBEQ game_over ; nobody active and no life left: the last life was lost in step 0. Forced only; a continue comes back to $85E8
        bne *+5
        jmp game_over
loc_8659:
        ; 8659 INC <frame_count
        inc z:frame_count
        ; 865B LDA stage_end_phase
        lda a:stage_end_phase
        ; 865E CMPA #$FF ; $FF = sequence finished, written by the last step
        cmp #$FF
        ; 8660 BNE stage_end_loop
        beq *+5
        jmp stage_end_loop
        ; 8662 LDA <mission ; where does the game go on
        lda z:mission
        ; 8664 CMPA #$03 ; mission 4, both players alive: prepare the final duel
        cmp #$03
        ; 8666 BNE stage_end_leave
        bne stage_end_leave
        ; 8668 LDA <area_no ; area 0: the duel is not reached yet
        lda z:area_no
        ; 866A BEQ stage_end_leave ; area 0: mission 4 has only just begun, the walk ended mission 3
        beq stage_end_leave
        ; 866C LDA <player_mask
        lda z:player_mask
        ; 866E ANDA #$03
        and #$03
        ; 8670 CMPA #$03 ; only one player left: no duel
        cmp #$03
        ; 8672 BNE stage_end_leave
        bne stage_end_leave
        ; 8674 LDA stage_flags ; let stage_flags be raised again in the same section
        lda a:stage_flags
        ; 8677 ANDA #$3F
        and #$3F
        ; 8679 STA stage_flags
        sta a:stage_flags
        ; 867C LDA nmi_enable
        lda a:nmi_enable
        ; 867F ANDA #$7F
        and #$7F
        ; 8681 STA nmi_enable
        sta a:nmi_enable
        ; 8684 LDA #$80
        lda #$80
        ; 8686 JSR delay_frames ; 128 frames to read the text
        jsr far_s_delay_frames
        ; 8689 LDA #$8F ; erase message $0F: LET'S FIGHT 1PLAYER VS 2PLAYER
        lda #$8F
        ; 868B JSR far_text_print_feb0 ; erase it
        jsr far_text_print
        ; 868E BRA loc_8693
        bra loc_8693

; No duel: clear the flags of the section and go on.
stage_end_leave:
        ; 8690 CLR stage_flags
        stz a:stage_flags
loc_8693:
        ; 8693 CLR stage_end_phase ; step 0 for the next stage end
        stz a:stage_end_phase
        ; 8696 CLR stage_end_ready ; nobody has arrived
        stz a:stage_end_ready
        ; 8699 LDA <mission
        lda z:mission
        ; 869B CMPA #$04 ; the game is complete
        cmp #$04
        ; 869D BNE loc_86AE ; the ending has counted mission up to 4
        bne loc_86AE
        ; 869F CLR stage_flags ; reached after the ending (executed in forced runs): a new game starts clean
        stz a:stage_flags
        ; 86A2 CLR nmi_enable
        stz a:nmi_enable
        clc
        ; 86A5 TST <credits ; BCD, 0 = none
        ldx z:credits
        ; 86A7 LBNE credit_wait_start ; credits left: back to the start page
        beq *+5
        jmp credit_wait_start
        ; 86AB JMP attract_start ; in_game is cleared there
        jmp far_s_attract_start
loc_86AE:
        ; 86AE CMPA #$03 ; mission 4 needs a closer look, all others start normally
        cmp #$03
        ; 86B0 LBNE mission_start ; next mission
        beq *+5
        jmp mission_start
        ; 86B4 TST <area_no ; area 0 = it has just been reached
        ldx z:area_no
        ; 86B6 LBEQ mission_start
        bne *+5
        jmp mission_start
        ; 86BA LDA <player_mask ; both players still in: duel
        lda z:player_mask
        ; 86BC ANDA #$03
        and #$03
        ; 86BE CMPA #$03
        cmp #$03
        ; 86C0 LBNE mission_start
        beq *+5
        jmp mission_start
        ; 86C4 LDA #$09 ; sound 9 for the duel
        lda #$09
        ; 86C6 JSR far_sound_play
        rol a
        eor #1
        ror a
        jsr sound_play
        ; 86C9 JMP play_start ; the duel: no new set-up, the players keep their places
        jmp play_start

; Both players are out in this pass: use up a life, run the name entry, or end the game. In: p1_status, p2_status. Goes to
; play_start or game_over. In a one player game player 2 always counts as out, so every lost life of player 1 comes here.
all_players_out:
        ; 8837 CLR nmi_enable ; no transfer while the players are put back
        stz a:nmi_enable
        ; 883A LDA p1_status ; executed in normal games; the coverage runs reached only the path with lives left
        lda a:p1_status
        ; 883D LSLA  ; b5 (name entry) of player 1 to b6, b6 (finished) to b7, which is dropped
        asl a
        ; 883E ORA p2_status ; player 2 is not shifted: his b6 gets in too. When the section was won in this same pass GAME OVER is skipped (see bugs/f80.md)
        ora a:p2_status
        ; 8841 ANDA #$60
        and #$60
        ; 8843 BNE loc_884D ; not over yet: name entry pending
        bne loc_884D
        ; 8845 LDA p1_lives ; any lives left
        lda a:p1_lives
        ; 8848 ORA p2_lives
        ora a:p2_lives
        ; 884B BEQ game_over ; nobody: end of the game
        beq game_over
loc_884D:
        ; 884D LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 8850 CLR <cur_player
        stz z:cur_player
        clc
        ; 8852 LDA p1_lives
        lda a:p1_lives
        ; 8855 BEQ loc_885C
        beq loc_885C
        ; 8857 JSR player_respawn ; player 1 plays on
        jsr player_respawn
        ; 885A BRA loc_8866
        bra loc_8866
loc_885C:
        ; 885C LDA <$4C,X
        ldy #76
        lda (rX),y
        ; 885F ANDA #$20 ; name entry pending
        and #$20
        ; 8861 BEQ loc_8866
        beq loc_8866
        ; 8863 JSR far_name_entry_update ; one step of the entry; player_step has made one in this pass already, so letters and time limit run at double speed
        jsr far_name_entry_update
loc_8866:
        ; 8866 LEAX <$5E,X
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L722_
        inc z:rX+1
L722_:
        tya
        plp
        ; 8869 INC <cur_player
        inc z:cur_player
        ; 886B LDA p2_lives ; the same for player 2
        lda a:p2_lives
        ; 886E BEQ loc_8875
        beq loc_8875
        ; 8870 JSR player_respawn ; only in a two player game when both die in the same pass
        jsr player_respawn
        ; 8873 BRA loc_887F
        bra loc_887F
loc_8875:
        ; 8875 LDA <$4C,X
        ldy #76
        lda (rX),y
        ; 8878 ANDA #$20
        and #$20
        ; 887A BEQ loc_887F
        beq loc_887F
        ; 887C JSR far_name_entry_update
        jsr far_name_entry_update
loc_887F:
        ; 887F CLR <cur_player
        stz z:cur_player
        clc
        ; 8881 BITA #$40 ; meant are the bits saved at $8841, but A is overwritten: 0, or frame_count when the entry of player 2 has just run. b6 of the counter then gives player 1 a third step per pass
        bit #$40
        ; 8883 BEQ loc_888D
        beq loc_888D
        ; 8885 TST p1_lives ; forced: runs when the entry of player 2 is pending
        ldx a:p1_lives
        ; 8888 BNE loc_888D
        bne loc_888D
        ; 888A JSR player_out
        jsr player_out
loc_888D:
        ; 888D INC <cur_player
        inc z:cur_player
        ; 888F BITA #$20 ; as above: b5 of the counter gives player 2 a third step
        bit #$20
        ; 8891 BEQ loc_889B
        bne *+5
        jmp play_start
        ; 8893 TST p2_lives
        ldx a:p2_lives
        ; 8896 BNE loc_889B
        beq *+5
        jmp play_start
        ; 8898 JSR player_out
        jsr player_out
loc_889B:
        ; 889B JMP play_start
        jmp play_start

; GAME OVER page, then the continue countdown. Out: play_start or stage_end_resume when a player continues, else the start page or attract mode.
game_over:
        ; 889E CLR nmi_enable ; not in the coverage logs (endless lives); normal code, runs in every lost game
        stz a:nmi_enable
        clc
        ; 88A1 LDA #$8B ; erase the prompts of both players
        lda #$8B
        ; 88A3 JSR far_text_print_feb0
        jsr far_text_print
        ; 88A6 LDA #$8C
        lda #$8C
        ; 88A8 JSR far_text_print_feb0
        jsr far_text_print
        ; 88AB LDA #$09 ; message 9: GAME OVER (player 1)
        lda #$09
        ; 88AD JSR far_text_print_feb0
        jsr far_text_print
        ; 88B0 LDA <player_mask
        lda z:player_mask
        ; 88B2 BPL loc_88B9 ; one player game: no text for player 2
        bpl loc_88B9
        ; 88B4 LDA #$0A ; message $0A: GAME OVER (player 2)
        lda #$0A
        ; 88B6 JSR far_text_print_feb0
        jsr far_text_print
loc_88B9:
        ; 88B9 LDA #$80 ; for 128 frames
        lda #$80
        ; 88BB JSR delay_frames
        jsr far_s_delay_frames
        ; 88BE LDA #$8B ; the texts have the same places as INSERT COIN: this erases GAME OVER
        lda #$8B
        ; 88C0 JSR far_text_print_feb0
        jsr far_text_print
        ; 88C3 LDA #$8C
        lda #$8C
        ; 88C5 JSR far_text_print_feb0
        jsr far_text_print
        ; 88C8 LDD #$0280 ; 640 frames, about 11 seconds, to continue; the time is not shown
        ldx #$80
        stx z:rB
        lda #$02
        ; 88CB STD continue_timer
        sta a:continue_timer
        ldx z:rB
        stx a:continue_timer+1
        ; 88CE LDA <mission
        lda z:mission
        ; 88D0 CMPA #$03
        cmp #$03
        ; 88D2 BNE continue_loop
        bne continue_loop
        ; 88D4 TST <section ; section 1 of mission 4 = the duel: nobody can continue
        ldx z:section
        ; 88D6 BNE continue_expired
        bne continue_expired

; Once per frame: blink CONTINUE and look at the start buttons.
continue_loop:
        ; 88D8 JSR continue_blink
        jsr far_s_continue_blink
        ; 88DB CLR <cur_player
        stz z:cur_player
        clc
        ; 88DD LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 88E0 JSR player_try_join ; with start button and credit
        jsr player_try_join
        ; 88E3 LDA player1 ; active again: a player has continued
        lda a:player1
        ; 88E6 BMI continue_accepted
        bmi continue_accepted
        ; 88E8 LDA <player_mask
        lda z:player_mask
        ; 88EA BPL loc_88F9 ; b7 clear: only player 1 is asked
        bpl loc_88F9
        ; 88EC INC <cur_player ; player 2
        inc z:cur_player
        ; 88EE LEAX <$5E,X
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L723_
        inc z:rX+1
L723_:
        tya
        plp
        ; 88F1 JSR player_try_join
        jsr player_try_join
        ; 88F4 LDA player2
        lda a:player2
        ; 88F7 BMI continue_accepted
        bmi continue_accepted
loc_88F9:
        ; 88F9 LDA #$01 ; one frame
        lda #$01
        ; 88FB JSR delay_frames
        jsr far_s_delay_frames
        ; 88FE LDD continue_timer
        ldx a:continue_timer+1
        stx z:rB
        lda a:continue_timer
        ; 8901 SUBD #$0001
        tax
        sec
        lda z:rB
        sbc #$01
        sta z:rB
        txa
        sbc #$00
        ; 8904 STD continue_timer ; one frame less
        sta a:continue_timer
        ldx z:rB
        stx a:continue_timer+1
        tax
        ora z:rB
        sax
        ; 8907 BNE continue_loop
        bne continue_loop

; Nobody continued: empty the screen, then start page or attract mode.
continue_expired:
        ; 8909 JSR far_clear_bg_vram
        rol a
        eor #1
        ror a
        jsr far_n_clear_bg_vram
        ; 890C JSR far_clear_fg_vram
        jsr far_n_clear_fg_vram
        ; 890F JSR far_clear_sprites
        jsr far_n_clear_sprites
        ; 8912 TST <credits ; credits left: start page, else attract mode
        ldx z:credits
        ; 8914 LBNE credit_wait_start
        beq *+5
        jmp credit_wait_start
        ; 8918 CLR <in_game
        stz z:in_game
        clc
        ; 891A JMP attract_start
        jmp far_s_attract_start

; A player has continued: the game goes on in the same place. The partner can join later by his own prompt.
continue_accepted:
        ; 891D LDA #$8B
        lda #$8B
        ; 891F JSR far_text_print_feb0
        jsr far_text_print
        ; 8922 LDA #$8C
        lda #$8C
        ; 8924 JSR far_text_print_feb0
        jsr far_text_print
        ; 8927 LDA #$40 ; no effect, A is loaded again
        lda #$40
        ; 8929 LDA stage_ending
        lda a:stage_ending
        ; 892C LBNE stage_end_resume ; b7: the game was lost during the stage end, return to it
        beq *+5
        jmp stage_end_resume
        ; 8930 JMP play_start
        jmp play_start

; Print CREDIT and its number.
credit_draw:
        ; 8431 LDA #$01 ; message 1: CREDIT
        lda #$01
        ; 8433 JSR far_text_print_feb0
        jsr far_text_print

; Print the number of credits: field 4 of the table at b5:64C7, two BCD digits from $0021.
credit_number_draw:
        ; 8436 LDA #$04
        lda #$04
        ; 8438 JSR far_print_number_feb3
        jsr far_print_number_fc78
        ; 843B RTS
        rts

; Process both players, called once per pass. In a one player game the second one only shows the prompt and waits for his start button.
players_update:
        ; 846A LDA <player_mask
        lda z:player_mask
        ; 846C BMI loc_848B ; b7 = two player game
        bmi loc_848B
        ; 846E CLR <cur_player
        stz z:cur_player
        clc
        ; 8470 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 8473 JSR player_step
        jsr player_step
        ; 8476 LDA #$80 ; not in the game: b7 set in every pass (the main loop may add b6)
        lda #$80
        ; 8478 STA p2_status ; player 2 is not in the game
        sta a:p2_status
        ; 847B CLR p2_lives
        stz a:p2_lives
        clc
        ; 847E LEAX <$5E,X
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L716_
        inc z:rX+1
L716_:
        tya
        plp
        ; 8481 INC <cur_player
        inc z:cur_player
        ; 8483 JSR player_try_join ; join when start 2 is pressed and a credit is there
        jsr player_try_join
        ; 8486 JSR prompt_blink ; INSERT COIN or PUSH 2P at the score of player 2
        jsr prompt_blink
        ; 8489 BRA loc_849B
        bra loc_849B
loc_848B:
        ; 848B CLR <cur_player ; two player game: both the same way
        stz z:cur_player
        clc
        ; 848D LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 8490 JSR player_step
        jsr player_step
        ; 8493 INC <cur_player
        inc z:cur_player
        ; 8495 LEAX <$5E,X ; next object record
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L717_
        inc z:rX+1
L717_:
        tya
        plp
        ; 8498 JSR player_step
        jsr player_step
loc_849B:
        ; 849B RTS
        rts

; One player by his status byte +$4C: b7 = out of the game (life lost), b6 = stage finished, both clear = playing.
; In: X object, cur_player.
player_step:
        ; 849C LDA ,X
        lda (rX)
        ; 849E BMI loc_84A8 ; b7 of +0 = object active
        bmi loc_84A8
        ; 84A0 LDA <$4C,X ; the object was switched off: status b7 = out
        ldy #76
        lda (rX),y
        ; 84A3 ORA #$80
        ora #$80
        ; 84A5 STA <$4C,X
        ldy #76
        sta (rX),y
loc_84A8:
        ; 84A8 LDA <$4C,X
        ldy #76
        lda (rX),y
        ; 84AB ANDA #$C0
        and #$C0
        ; 84AD BEQ loc_84B6
        beq loc_84B6
        ; 84AF BMI loc_84BB ; b7 set: the life is gone
        bmi loc_84BB
        ; 84B1 JSR stage_end ; only in the final duel when player 1 loses: his death has just given player 2 b6 in this same pass. stage_end leaves by jumps, so 7 bytes stay on the stack
        jsr stage_end
        ; 84B4 BRA loc_84E3
        bra loc_84E3
loc_84B6:
        ; 84B6 JSR player_update
        jsr player_update
        ; 84B9 BRA loc_84E3
        bra loc_84E3
loc_84BB:
        ; 84BB LDA <$48,X ; lives left are used up at once, without a pause
        ldy #72
        lda (rX),y
        ; 84BE LBEQ player_out ; no life left
        beq player_out

; Take one life and put the player back into the game. In: X object. Out: A = 0, status 0. Falls into the RTS of player_step.
player_respawn:
        ; 84C2 LDA IO_DSW1
        lda a:io_dsw1
        ; 84C5 COMA
        eor #$FF
        ; 84C6 ANDA #$C0 ; both switches on = endless lives
        and #$C0
        ; 84C8 CMPA #$C0 ; endless lives selected
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 84CA BEQ loc_84D5
        beq loc_84D5
        ; 84CC LDA <$48,X
        ldy #72
        lda (rX),y
        ; 84CF ADDA #$99 ; BCD - 1
        sed
        clc
        adc #$99
        cld
        ; 84D1 DAA
        ; 84D2 STA <$48,X ; one life less
        ldy #72
        sta (rX),y
loc_84D5:
        ; 84D5 JSR far_player_respawn_place ; set up the player object
        jsr far_s_far_player_respawn_place
        ; 84D8 CLR <$4C,X
        ldy #76
        cla
        sta (rX),y
        clc
        ; 84DB LDD clock_hi ; BCD time left; not 0: keep the clock
        ldx a:clock_hi+1
        stx z:rB
        lda a:clock_hi
        tax
        ora z:rB
        sax
        ; 84DE BNE loc_84E3
        bne loc_84E3
        ; 84E0 JSR far_clock_init
        jsr far_s_far_clock_init
loc_84E3:
        ; 84E3 RTS
        rts

; The player in cur_player is out and has no life left: name entry while status b5 is set, else take him off player_mask,
; decide the final duel, blink the prompt and let him join again. In: cur_player (X is found from it). All registers kept.
player_out:
        ; 8705 PSHS U,Y,X,B,A ; executed only when a player has no lives left (coverage runs had endless lives)
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        pha
        ; 8707 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; 870A LDU #player2 ; U = the other player, not used by anything called here
        ldx #<(player2)
        stx z:rU
        ldx #>(player2)
        stx z:rU+1
        ; 870D TST <cur_player
        ldx z:cur_player
        ; 870F BEQ loc_8717
        beq loc_8717
        ; 8711 LEAX <$5E,X
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L720_
        inc z:rX+1
L720_:
        tya
        plp
        ; 8714 LDU #player1
        ldx #<(player1)
        stx z:rU
        ldx #>(player1)
        stx z:rU+1
loc_8717:
        ; 8717 LDA <$4C,X
        ldy #76
        lda (rX),y
        ; 871A ANDA #$20 ; b5 = name entry pending
        and #$20
        ; 871C BEQ loc_8728
        beq loc_8728
        ; 871E TST <$48,X ; b5 with lives left: not a name entry
        ldy #72
        lda (rX),y
        ; 8721 BNE loc_8728
        bne loc_8728
        ; 8723 JSR far_name_entry_update ; one step of the entry per call; clears b5 when it is finished
        jsr far_name_entry_update
        ; 8726 BRA loc_8749
        bra loc_8749
loc_8728:
        ; 8728 LDA <player_mask ; clear the joined bit
        lda z:player_mask
        ; 872A LDB <cur_player
        ldx z:cur_player
        stx z:rB
        ; 872C LDY #player_mask_tbl
        ldx #<(player_mask_tbl)
        stx z:rY
        ldx #>(player_mask_tbl)
        stx z:rY+1
        ; 8730 ANDA B,Y
        ldy z:rB
        and (rY),y
        ; 8732 STA <player_mask ; b7 (two player game) stays set
        sta z:player_mask
        ; 8734 JSR bank1_push
        jsr bank1_push
        ; 8737 JSR v_final_duel_check ; final duel: C = 1 when the partner wins by this death; his status gets b6 (stage finished) and b5 (name entry)
        jsr far_s_final_duel_check
        ; 873A PSHS CC
        php
        ; 873C JSR bank1_pop
        jsr bank1_pop
        ; 873F PULS CC
        plp
        ; 8741 BCS loc_8749 ; the game is won, no prompt
        bcs loc_8749
        ; 8743 JSR prompt_blink ; text at his score
        jsr prompt_blink
        ; 8746 JSR player_try_join ; join again by start button and credit
        jsr player_try_join
loc_8749:
        ; 8749 PULS A,B,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; Let the player in when his start button is pressed and a credit is there. In: X object, cur_player. Registers kept.
; Out: when he joins: credits - 1, new lives, score 0, status 0, bit in player_mask, object active, clock restarted.
player_try_join:
        ; 874B PSHS Y,X,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rX
        phx
        ldx z:rX+1
        phx
        ldx z:rB
        phx
        ; 874D TST <credits
        ldx z:credits
        ; 874F BEQ loc_87B9
        bne *+5
        jmp loc_87B9
        ; 8751 LDB IO_P1 ; active low
        ldx a:io_p1
        stx z:rB
        ; 8754 COMB
        lda z:rB
        eor #$FF
        sta z:rB
        sec
        ; 8755 ANDB #$C0 ; b6 = start 1, b7 = start 2
        lda z:rB
        and #$C0
        sta z:rB
        ; 8757 BEQ loc_87B9
        bne *+5
        jmp loc_87B9
        ; 8759 TST <cur_player
        ldx z:cur_player
        ; 875B BNE loc_8763
        bne loc_8763
        ; 875D CMPB #$40 ; player 1: only start 1 alone
        ldx z:rB
        cpx #$40
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 875F BNE loc_87B9
        beq *+5
        jmp loc_87B9
        ; 8761 BEQ loc_8767
        beq loc_8767
loc_8763:
        ; 8763 CMPB #$40 ; player 2: start 2, also together with start 1
        ldx z:rB
        cpx #$40
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8765 BEQ loc_87B9
        bne *+5
        jmp loc_87B9
loc_8767:
        ; 8767 LDA <credits ; not in the coverage logs, they never press start in a game; runs in forced tests
        lda z:credits
        ; 8769 ADDA #$99 ; BCD - 1
        sed
        clc
        adc #$99
        cld
        ; 876B DAA
        ; 876C STA <credits ; credit paid
        sta z:credits
        ; 876E LDA <cur_player
        lda z:cur_player
        ; 8770 STA <tmp0
        sta z:tmp0
        ; 8772 JSR lives_from_dsw ; tmp0 = player number selects the result byte
        jsr far_s_lives_from_dsw
        ; 8775 LDY #$0000 ; result of lives_from_dsw
        stz z:rY
        stz z:rY+1
        ; 8779 LDA <cur_player ; tmp0 or tmp1
        lda z:cur_player
        ; 877B LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; 877D STB <$48,X ; new lives
        lda z:rB
        ldy #72
        sta (rX),y
        ; 8780 LDD #$0000 ; +$4D = extra lives earned by score
        stz z:rB
        lda #$00
        ; 8783 STA <$4D,X
        ldy #77
        sta (rX),y
        ; 8786 STA <$4C,X ; back in the game
        ldy #76
        sta (rX),y
        ; 8789 STD <$49,X ; score = 0
        ldy #73
        sta (rX),y
        tax
        lda z:rB
        iny
        sta (rX),y
        sax
        ; 878C STA <$4B,X ; lowest byte of the score
        ldy #75
        sta (rX),y
        ; 878F LDA #$00 ; number 0 / 5 = score of player 1 / 2
        lda #$00
        ; 8791 TST <cur_player
        ldx z:cur_player
        ; 8793 BEQ loc_8797
        beq loc_8797
        ; 8795 LDA #$05
        lda #$05
loc_8797:
        ; 8797 JSR far_print_number_feb3 ; print the score 000000
        jsr far_print_number_fc78
        ; 879A LDA <player_mask ; joined bit; for player 2 also b7 = two player game
        lda z:player_mask
        ; 879C LDB <cur_player
        ldx z:cur_player
        stx z:rB
        ; 879E LDY #player_mask_tbl
        ldx #<(player_mask_tbl)
        stx z:rY
        ldx #>(player_mask_tbl)
        stx z:rY+1
        ; 87A2 ADDB #$02 ; second half of the mask table: join
        tax
        lda z:rB
        clc
        adc #$02
        sta z:rB
        sax
        ; 87A4 ORA B,Y
        ldy z:rB
        ora (rY),y
        ; 87A6 STA <player_mask
        sta z:player_mask
        ; 87A8 LDY #prompt_erase_tbl
        ldx #<(prompt_erase_tbl)
        stx z:rY
        ldx #>(prompt_erase_tbl)
        stx z:rY+1
        ; 87AC LDB <cur_player
        ldx z:cur_player
        stx z:rB
        ; 87AE LDA B,Y
        ldy z:rB
        lda (rY),y
        ; 87B0 JSR far_text_print_feb0 ; erase the prompt over the score
        jsr far_text_print
        ; 87B3 JSR far_player_respawn_place ; set up the player object
        jsr far_s_far_player_respawn_place
        ; 87B6 JSR far_clock_init ; restart the mission timer for everybody, also when the partner is still playing
        jsr far_s_far_clock_init
loc_87B9:
        ; 87B9 PULS A,B,X,Y,PC
        plx
        stx z:rB
        plx
        stx z:rX+1
        plx
        stx z:rX
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Blinking prompt at the score of a player who is out: GAME OVER in turn with INSERT COIN or PUSH 1P / 2P.
; In: cur_player, player_mask, credits. State: start_blink_timer, start_blink_phase (b7 0 = text on, b0 which text); shared by both players.
prompt_blink:
        ; 87C1 LEAS <<-3,S ; S+0 = 1 while the text is off, S+1 = 3 * player
        phx
        phx
        phx
        ; 87C3 INC start_blink_timer
        inc a:start_blink_timer
        ; 87C6 LDA start_blink_timer
        lda a:start_blink_timer
        ; 87C9 LDY #blink_time_tbl
        ldx #<(blink_time_tbl)
        stx z:rY
        ldx #>(blink_time_tbl)
        stx z:rY+1
        ; 87CD LDB start_blink_phase ; b7 of the phase: 0 = text is on, 1 = text is off
        ldx a:start_blink_phase
        stx z:rB
        ; 87D0 ROLB  ; b7 to b0 through the carry
        rol z:rB
        ; 87D1 ROLB
        rol z:rB
        ; 87D2 ANDB #$01
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 87D4 CMPA B,Y
        ldy z:rB
        cmp (rY),y
        rol a
        eor #1
        ror a
        ; 87D6 BCS loc_882A ; phase not over
        bcc *+5
        jmp loc_882A
        ; 87D8 CLR start_blink_timer
        stz a:start_blink_timer
        ; 87DB STB ,S ; phase of the text for the test at $8809
        tsx
        lda z:rB
        sta a:$2101+0,x
        ; 87DD LDY #prompt_msg_tbl
        ldx #<(prompt_msg_tbl)
        stx z:rY
        ldx #>(prompt_msg_tbl)
        stx z:rY+1
        ; 87E1 TST <player_mask
        ldx z:player_mask
        ; 87E3 BMI loc_87EF ; two player game
        bmi loc_87EF
        ; 87E5 LEAY <<6,Y ; one player game: only the prompts for player 2
        tay
        clc
        lda z:rY
        adc #6
        sta z:rY
        bcc L721_
        inc z:rY+1
L721_:
        tya
        ; 87E7 CLRB  ; PUSH 2P START
        stz z:rB
        clc
        ; 87E8 TST <credits
        ldx z:credits
        ; 87EA BNE loc_87ED
        bne loc_8807
        ; 87EC INCB  ; no credit: INSERT COIN
        inc z:rB
loc_87ED:
        ; 87ED BRA loc_8807
        bra loc_8807
loc_87EF:
        ; 87EF LDB start_blink_phase ; b0 of the phase: GAME OVER or the other text
        ldx a:start_blink_phase
        stx z:rB
        ; 87F2 ANDB #$01 ; 0 = GAME OVER, 1 = the other text
        lda z:rB
        and #$01
        sta z:rB
        ; 87F4 LDA <cur_player
        lda z:cur_player
        ; 87F6 LSLA  ; 3 entries per player
        asl a
        ; 87F7 ADDA <cur_player
        clc
        adc z:cur_player
        ; 87F9 STA <<1,S ; first entry of this player
        tsx
        sta a:$2101+1,x
        ; 87FB TFR B,A
        lda z:rB
        ; 87FD ADDB <<1,S
        tsx
        tay
        lda z:rB
        clc
        adc a:$2101+1,x
        sta z:rB
        say
        ; 87FF TSTA  ; GAME OVER does not depend on the credits
        tax
        ; 8800 BEQ loc_8807
        beq loc_8807
        ; 8802 TST <credits
        ldx z:credits
        ; 8804 BEQ loc_8807
        beq loc_8807
        ; 8806 INCB  ; credit there: PUSH instead of INSERT COIN
        inc z:rB
loc_8807:
        ; 8807 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; 8809 TST ,S ; text was off: print it, else erase it
        tsx
        tay
        lda a:$2101+0,x
        say
        ; 880B BNE loc_881F
        bne loc_881F
        ; 880D LDA #$8B ; text off: erase it
        lda #$8B
        ; 880F TST <cur_player
        ldx z:cur_player
        ; 8811 BEQ loc_8815
        beq loc_8815
        ; 8813 LDA #$8C
        lda #$8C
loc_8815:
        ; 8815 LDB start_blink_phase
        ldx a:start_blink_phase
        stx z:rB
        ; 8818 EORB #$81 ; next text, switch on
        tax
        lda z:rB
        eor #$81
        sta z:rB
        sax
        ; 881A STB start_blink_phase
        ldx z:rB
        stx a:start_blink_phase
        ; 881D BRA loc_8827
        bra loc_8827
loc_881F:
        ; 881F LDB start_blink_phase
        ldx a:start_blink_phase
        stx z:rB
        ; 8822 EORB #$80 ; keep the text, switch off
        tax
        lda z:rB
        eor #$80
        sta z:rB
        sax
        ; 8824 STB start_blink_phase ; b7 = 0 text on, 1 text off
        ldx z:rB
        stx a:start_blink_phase
loc_8827:
        ; 8827 JSR far_text_print_feb0
        jsr far_text_print
loc_882A:
        ; 882A LEAS <<3,S
        plx
        plx
        plx
        ; 882C RTS
        rts

; Demo only: full energy ($99) for both players in every pass, so they cannot lose it.
demo_energy_refill:
        ; 8A7F LDA <in_game
        lda z:in_game
        ; 8A81 BNE loc_8A8B
        bne loc_8A8B
        ; 8A83 LDA #$99
        lda #$99
        ; 8A85 STA p1_energy
        sta a:p1_energy
        ; 8A88 STA p2_energy
        sta a:p2_energy
loc_8A8B:
        ; 8A8B RTS
        rts

; Update one active player: input, contacts, damage, state routine, floor effects, picture border, draw. In: X object, cur_player. All registers kept.
; Input and drawing run in every pass; the contacts and all states except 0 only in every second pass (the players take turns).
player_update:
        ; 8A9D PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        pha
        ; 8A9F CLRB  ; direct page 0
        stz z:rB
        ; 8AA0 TFR B,DP
        ; 8AA2 LBSR player_read_input
        jsr player_read_input
        ; 8AA5 LDB <frame_count
        ldx z:frame_count
        stx z:rB
        ; 8AA7 ANDB #$01 ; player 1 has the odd passes, player 2 the even ones
        lda z:rB
        and #$01
        sta z:rB
        ; 8AA9 CMPB <cur_player
        ldx z:rB
        cpx z:cur_player
        ; 8AAB BEQ loc_8AC0 ; this part and all states except 0 run every second frame, the players take turns
        beq loc_8AC0
        ; 8AAD LDA <<1,X
        ldy #1
        lda (rX),y
        ; 8AAF CMPA #$16 ; type $16 is set by state $18 only for its duration
        cmp #$16
        ; 8AB1 BEQ loc_8AB7 ; $16 = pictures of the sinking in state $18: keep them
        beq loc_8AB7
        ; 8AB3 LDA <cur_player ; type = player number, repaired in case a scene has changed it
        lda z:cur_player
        ; 8AB5 STA <<1,X
        ldy #1
        sta (rX),y
loc_8AB7:
        ; 8AB7 JSR player_time_over_stub ; clock at 0: the player dies
        rol a
        eor #1
        ror a
        jsr player_time_over_stub
        ; 8ABA JSR player_touch_item ; pick up, kick or be hit by the item he touches (+$34 b7)
        jsr player_touch_item
        ; 8ABD JSR far_object_bullet_contact ; mission 4: bullets of the last boss
        jsr far_object_bullet_contact
loc_8AC0:
        ; 8AC0 JSR far_damage_apply ; carry out a pending hit: energy, new state
        jsr damage_apply
        ; 8AC3 LDA <$21,X ; 0 = nothing in the hands
        ldy #33
        lda (rX),y
        ; 8AC6 BEQ loc_8AD0
        beq loc_8AD0
        ; 8AC8 LDY <$41,X ; Y = the carried item
        ldy #65
        lda (rX),y
        sta z:rY+1
        iny
        lda (rX),y
        sta z:rY
        ; 8ACC LDA <<3,X ; the weapon turns with the player
        ldy #3
        lda (rX),y
        ; 8ACE STA <<3,Y
        ldy #3
        sta (rY),y
loc_8AD0:
        ; 8AD0 LDA <$1B,X ; state number without b7
        ldy #27
        lda (rX),y
        ; 8AD3 ANDA #$3F
        and #$3F
        ; 8AD5 CMPA #$00
        cmp #$00
        ; 8AD7 BEQ loc_8AEC
        beq loc_8AEC
        ; 8AD9 CMPA #$19 ; invalid state: back to 0
        cmp #$19
        ; 8ADB BCS loc_8AE4
        bcc loc_8AE4
        ; 8ADD LDA #$00 ; never: no code gives a player a state above $18
        lda #$00
        ; 8ADF STA <$1B,X
        ldy #27
        sta (rX),y
        ; 8AE2 BRA loc_8AEC
        bra loc_8AEC
loc_8AE4:
        ; 8AE4 LDB <frame_count ; every second frame
        ldx z:frame_count
        stx z:rB
        ; 8AE6 ANDB #$01
        tax
        lda z:rB
        and #$01
        sta z:rB
        sax
        ; 8AE8 CMPB <cur_player ; not his turn: draw only
        ldx z:rB
        cpx z:cur_player
        ; 8AEA BEQ player_draw
        beq player_draw
loc_8AEC:
        ; 8AEC LSLA  ; state 0 comes here in every pass
        asl a
        ; 8AED LDY #player_state_tbl
        ldx #<(player_state_tbl)
        stx z:rY
        ldx #>(player_state_tbl)
        stx z:rY+1
        ; 8AF1 JSR [A,Y] ; state routine: moves the object, may change the state
        tax
        jsr JT_8AF1
        ; 8AF3 JSR far_floor_probe_fd12 ; col_surface = kind of the map cell below him
        jsr far_floor_probe
        ; 8AF6 JSR far_floor_conveyor_fd00 ; surface 9 in mission 2: a conveyor moves the player
        jsr far_floor_conveyor
        ; 8AF9 JSR far_floor_pit_4_fd03 ; surface 4: a gap, he falls out of the map (state $0B)
        jsr far_floor_pit_4
        ; 8AFC JSR far_player_leave_screen ; out of the picture: +0 = 0 and status b7
        jsr far_player_leave_screen
        ; 8AFF JSR player_screen_clamp ; limits X to the picture
        jsr player_screen_clamp
        ; 8B02 JSR far_floor_pit_6_fd06 ; surface 6: a gap like 4; C = 1: he falls
        jsr far_floor_pit_6
        ; 8B05 BCS player_draw
        bcs player_draw
        ; 8B07 JSR far_floor_hazard_5_fd09 ; surface 5: sinks (state $18)
        jsr far_floor_hazard_5

; Draw the player, blinking while he is protected after a respawn.
player_draw:
        ; 8B0A LDA ,X
        lda (rX)
        ; 8B0C ANDA #$C0 ; b7 active, b6 can be hit
        and #$C0
        ; 8B0E CMPA #$C0 ; b6 clear = just respawned, cannot be hit
        cmp #$C0
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; 8B10 BEQ loc_8B23
        beq loc_8B23
        ; 8B12 DEC <$2C,X ; $2C = passes of protection left, starts with 64
        ldy #44
        lda (rX),y
        dec a
        sta (rX),y
        ; 8B15 BNE loc_8B1D
        bne loc_8B1D
        ; 8B17 LDA ,X
        lda (rX)
        ; 8B19 ORA #$40 ; protection over
        ora #$40
        ; 8B1B STA ,X
        sta (rX)
loc_8B1D:
        ; 8B1D LDA <frame_count
        lda z:frame_count
        ; 8B1F ANDA #$04 ; protected players blink
        and #$04
        ; 8B21 BEQ loc_8B26
        beq loc_8B26
loc_8B23:
        ; 8B23 JSR far_draw_list_add ; queue the object for the sprite CPU
        jsr far_draw_list_add
loc_8B26:
        ; 8B26 LDA <$34,X
        ldy #52
        lda (rX),y
        ; 8B29 ANDA #$0C ; b7 touch, b1 and b0 of the item contact are set anew in every pass (b0:7AD3); b3 and b2 stay
        and #$0C
        ; 8B2B STA <$34,X
        ldy #52
        sta (rX),y
        ; 8B2E PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Read the controls of cur_player into the object. In: X. Registers kept.
; Out: +$43 held buttons (b4-b6 = 1-3), +$40 newly pressed (b0-b2 = 1-3), +$45 and +$50 direction 0-8, +$44 for the next call.
player_read_input:
        ; 8B62 PSHS U,Y,X,DP,B,A
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        pha
        ; 8B64 LBSR far_input_read ; A: b6-b4 buttons 3-1, b3-b0 right, left, up, down; from the recording in the demo
        jsr input_read
        ; 8B67 TFR A,B
        sta z:rB
        ; 8B69 ANDA #$70 ; buttons
        and #$70
        ; 8B6B STA <$43,X ; S+0 = buttons
        ldy #67
        sta (rX),y
        ; 8B6E STA ,S
        tsx
        sta a:$2101+0,x
        ; 8B70 EORA <$44,X
        ldy #68
        eor (rX),y
        ; 8B73 ANDA ,S ; pressed now and not at the last call
        tsx
        and a:$2101+0,x
        ; 8B75 LSRA  ; newly pressed: b2-b0 = buttons 3-1
        lsr a
        ; 8B76 LSRA
        lsr a
        ; 8B77 LSRA
        lsr a
        ; 8B78 LSRA
        lsr a
        ; 8B79 STA <$40,X
        ldy #64
        sta (rX),y
        ; 8B7C LDA ,S
        tsx
        lda a:$2101+0,x
        ; 8B7E STA <$44,X ; for the next call
        ldy #68
        sta (rX),y
        ; 8B81 ANDB #$0F ; b3 right, b2 left, b1 up, b0 down
        lda z:rB
        and #$0F
        sta z:rB
        ; 8B83 LDY #stick_direction_tbl
        ldx #<(stick_direction_tbl)
        stx z:rY
        ldx #>(stick_direction_tbl)
        stx z:rY+1
        ; 8B87 LDA B,Y
        ldy z:rB
        lda (rY),y
        ; 8B89 STA <$45,X ; direction 0-8
        ldy #69
        sta (rX),y
        ; 8B8C STA <$50,X ; a copy, used by walking and attacks
        ldy #80
        sta (rX),y
        ; 8B8F JSR far_random_fe86 ; stir the random number generator with every read
        jsr random
        ; 8B92 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rY+1
        plx
        stx z:rY
        rts

; Walk by the joystick: facing, animation, movement, attack buttons, map collision. In: X.
h_walk_move:
        ; 8C0C LDA <$45,X ; direction 0-8, 0 = centre
        ldy #69
        lda (rX),y
        ; 8C0F ANDA #$0F
        and #$0F
        ; 8C11 CMPA #$00 ; joystick released
        cmp #$00
        ; 8C13 BEQ loc_8C62
        bne *+5
        jmp loc_8C62
        ; 8C15 LDY #walk_facing_tbl
        ldx #<(walk_facing_tbl)
        stx z:rY
        ldx #>(walk_facing_tbl)
        stx z:rY+1
        ; 8C19 LDB A,Y
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 8C1B CMPB #$FF ; up and down keep the facing
        ldx z:rB
        cpx #$FF
        ; 8C1D BEQ loc_8C21
        beq loc_8C21
        ; 8C1F STB <<3,X ; right = 0, left = $80
        tax
        lda z:rB
        ldy #3
        sta (rX),y
        sax
loc_8C21:
        ; 8C21 LDY #walk_substate_dir_tbl
        ldx #<(walk_substate_dir_tbl)
        stx z:rY
        ldx #>(walk_substate_dir_tbl)
        stx z:rY+1
        ; 8C25 LDB A,Y ; 1 when he walks away from the viewer
        tay
        tax
        lda (rY),y
        sta z:rB
        sax
        ; 8C27 STB <$37,X
        tax
        lda z:rB
        ldy #55
        sta (rX),y
        sax
        ; 8C2A LDY #walk_pose_tbl ; first pose for the direction
        ldx #<(walk_pose_tbl)
        stx z:rY
        ldx #>(walk_pose_tbl)
        stx z:rY+1
        ; 8C2E LDB A,Y
        tay
        lda (rY),y
        sta z:rB
        ; 8C30 ADDB <$18,X ; animation step 0-3
        lda z:rB
        clc
        ldy #24
        adc (rX),y
        sta z:rB
        ; 8C33 LDY #weapon_plain_pose_tbl
        ldx #<(weapon_plain_pose_tbl)
        stx z:rY
        ldx #>(weapon_plain_pose_tbl)
        stx z:rY+1
        ; 8C37 LDA <$21,X
        ldy #33
        lda (rX),y
        ; 8C3A CMPA #$08
        cmp #$08
        ; 8C3C BCC loc_8C44
        bcs loc_8C44
        ; 8C3E LDA A,Y
        tay
        lda (rY),y
        ; 8C40 BNE loc_8C44 ; not heavy
        bne loc_8C44
        ; 8C42 ADDB #$4A ; pose with a weapon
        lda z:rB
        clc
        adc #$4A
        sta z:rB
loc_8C44:
        ; 8C44 ORB <<3,X
        lda z:rB
        ldy #3
        ora (rX),y
        sta z:rB
        ; 8C46 STB <<2,X ; pose with facing
        lda z:rB
        ldy #2
        sta (rX),y
        ; 8C48 INC <$19,X
        ldy #25
        lda (rX),y
        inc a
        sta (rX),y
        ; 8C4B LDA <$19,X
        ldy #25
        lda (rX),y
        ; 8C4E CMPA #$08 ; next step after 8 calls
        cmp #$08
        ; 8C50 BCS loc_8C62
        bcc loc_8C62
        ; 8C52 CLR <$19,X
        ldy #25
        cla
        sta (rX),y
        ; 8C55 INC <$18,X
        ldy #24
        lda (rX),y
        inc a
        sta (rX),y
        ; 8C58 LDA <$18,X
        ldy #24
        lda (rX),y
        ; 8C5B CMPA #$04 ; four steps, then again from 0
        cmp #$04
        ; 8C5D BCS loc_8C62
        bcc loc_8C62
        ; 8C5F CLR <$18,X
        ldy #24
        cla
        sta (rX),y
loc_8C62:
        ; 8C62 LDY #walk_speed_tbl ; also with the joystick released: speed 0
        ldx #<(walk_speed_tbl)
        stx z:rY
        ldx #>(walk_speed_tbl)
        stx z:rY+1
        ; 8C66 LDA <$50,X ; $50 = direction 0-8
        ldy #80
        lda (rX),y
        ; 8C69 LSLA
        asl a
        ; 8C6A LEAY A,Y
        php
        clx
        tay
        bpl L724_
        dex
L724_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; 8C6C LDA ,Y+
        lda (rY)
        inc z:rY
        bne L725_
        inc z:rY+1
L725_:
        ; 8C6E STA <<$0D,X ; angle
        ldy #13
        sta (rX),y
        ; 8C70 LDA ,Y
        lda (rY)
        ; 8C72 STA <<$0E,X ; speed
        ldy #14
        sta (rX),y
        ; 8C74 JSR dash_check ; double tap to the side: C = 1, an attack was started
        jsr dash_check
        ; 8C77 BCS loc_8C85
        bcs loc_8C85
        ; 8C79 JSR attack_buttons ; attack buttons
        jsr far_s_attack_buttons
        ; 8C7C JSR move_with_map ; move with the map
        jsr move_with_map
        ; 8C7F JSR walk_check_edge ; fall from an edge or take a ladder
        jsr far_s_walk_check_edge
        ; 8C82 JSR far_player_grab_from_behind ; contact with the other player: can start the two player grab from behind (state 9)
        jsr far_player_grab_from_behind
loc_8C85:
        ; 8C85 RTS
        rts

; Move an object one step and correct the position by the map and by special limits. In: X object (also enemies and flying players).
; Out: +4 to +9 corrected; col_surface, col_blocked, col_floor2 and $0B4D = contacts (b4:4000).
move_with_map:
        ; 8CA1 LDY #col_old_x ; Y = argument block of the map test: old position, new position, facing
        ldx #<(col_old_x)
        stx z:rY
        ldx #>(col_old_x)
        stx z:rY+1
        ; 8CA5 LDD <<4,X
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8CA7 STD ,Y ; old position
        sta (rY)
        lda z:rB
        ldy #1
        sta (rY),y
        ; 8CA9 LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8CAB STD <<2,Y
        ldy #2
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 8CAD LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8CAF STD <<4,Y
        ldy #4
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 8CB1 LDA <<3,X ; mirrors the probe points
        ldy #3
        lda (rX),y
        ; 8CB3 STA <<$0C,Y
        ldy #12
        sta (rY),y
        ; 8CB5 JSR far_object_move_fe80 ; add the speed, by the movement mode in the low nibble of +0
        jsr object_move
        ; 8CB8 JSR bank1_push
        jsr bank1_push
        ; 8CBB JSR v_clamp_y_mission_x0f ; mission 3, camera X $0F00-$0FFF: depth not below $88
        jsr clamp_y_mission_x0f
        ; 8CBE JSR v_clamp_y_final ; mission 4 area 1: depth not above $55 left of X $1A10
        jsr clamp_y_final
        ; 8CC1 JSR v_clamp_bottom_mission1 ; mission 2, last part: stay above the lower picture border
        jsr clamp_bottom_mission1
        ; 8CC4 JSR bank1_pop
        jsr bank1_pop
        ; 8CC7 LDD <<4,X ; new position
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8CC9 STD <<6,Y
        ldy #6
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 8CCB LDD <<6,X
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8CCD STD <<8,Y
        ldy #8
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 8CCF LDD <<8,X
        ldy #9
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8CD1 STD <<$0A,Y
        ldy #10
        sta (rY),y
        lda z:rB
        iny
        sta (rY),y
        ; 8CD3 JSR load_hitbox ; probe points of the pose
        jsr load_hitbox
        ; 8CD6 JSR far_col_map_check_fd84 ; collision with the map at b4:4000
        jsr far_col_map_check_fd84
        ; 8CD9 LDD col_out_x ; take the corrected position
        ldx a:col_out_x+1
        stx z:rB
        lda a:col_out_x
        ; 8CDC STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8CDE LDD col_out_y
        ldx a:col_out_y+1
        stx z:rB
        lda a:col_out_y
        ; 8CE1 STD <<6,X
        ldy #6
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8CE3 LDD col_out_z
        ldx a:col_out_z+1
        stx z:rB
        lda a:col_out_z
        ; 8CE6 STD <<8,X
        ldy #8
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8CE8 RTS
        rts

; Keep a player inside the picture: camera + $30 <= X <= camera + $C1. In: X object. Registers kept.
; The first part also stores the screen position in +$38 (X) and +$3A (depth + height), 8.8 fixed point, limited to $10-$C1. That is
; stale work: the scroll code computes both fields again without the limits (E174) before anybody reads them.
player_screen_clamp:
        ; 8CE9 PSHS U,Y,X,DP,B,A
        ldx z:rB
        phx
        pha
        ; 8CEB LEAS <<-6,S
        phx
        phx
        phx
        phx
        phx
        phx
        ; 8CED LDA <<5,X ; X low byte and fraction, minus the camera
        ldy #5
        lda (rX),y
        ; 8CEF LDB <<$0A,X
        tax
        ldy #10
        lda (rX),y
        sta z:rB
        sax
        ; 8CF1 SUBD <cam_x_lo ; low bytes only: position modulo 256
        tax
        sec
        lda z:rB
        sbc z:cam_x_lo+1
        sta z:rB
        txa
        sbc z:cam_x_lo
        ; 8CF3 STD <$38,X
        ldy #56
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8CF6 CLR ,S
        tsx
        stz a:$2101+0,x
        ; 8CF8 LDA <<7,X ; depth with fraction
        ldy #7
        lda (rX),y
        ; 8CFA LDB <<$0B,X
        tax
        ldy #11
        lda (rX),y
        sta z:rB
        sax
        ; 8CFC STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; 8CFE LDA <<9,X ; height with fraction
        ldy #9
        lda (rX),y
        ; 8D00 LDB <<$0C,X
        tax
        ldy #12
        lda (rX),y
        sta z:rB
        sax
        ; 8D02 ADDD <<1,S
        tsx
        tay
        clc
        lda z:rB
        adc a:$2101+2,x
        sta z:rB
        tya
        adc a:$2101+1,x
        ; 8D04 STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; 8D06 LDA <<6,X
        ldy #6
        lda (rX),y
        ; 8D08 ADCA #$00
        adc #$00
        ; 8D0A ADDA <<8,X ; 24 bit sum
        clc
        ldy #8
        adc (rX),y
        ; 8D0C STA ,S
        tsx
        sta a:$2101+0,x
        ; 8D0E LDD <<1,S
        tsx
        ldy a:$2101+2,x
        sty z:rB
        lda a:$2101+1,x
        ; 8D10 SUBD <cam_y_lo ; minus the camera, 24 bit
        tax
        sec
        lda z:rB
        sbc z:cam_y_lo+1
        sta z:rB
        txa
        sbc z:cam_y_lo
        ; 8D12 STD <<1,S
        tsx
        sta a:$2101+1,x
        ldy z:rB
        say
        sta a:$2101+2,x
        say
        ; 8D14 LDA ,S
        tsx
        lda a:$2101+0,x
        ; 8D16 SBCA #$00
        sbc #$00
        ; 8D18 SUBA <cam_y
        sec
        sbc z:cam_y
        ; 8D1A STA ,S ; high byte, not used any more
        tsx
        sta a:$2101+0,x
        ; 8D1C LDD <<1,S
        tsx
        ldy a:$2101+2,x
        sty z:rB
        lda a:$2101+1,x
        ; 8D1E STD <$3A,X
        ldy #58
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
        ; 8D21 LDD <$38,X
        ldy #57
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8D24 CMPD #$C100
        cmp #$C1
        bne L726_
        ldx z:rB
        cpx #$00
L726_:
        ; 8D28 BCS loc_8D30
        bcc loc_8D30
        ; 8D2A LDD #$C100 ; right limit
        stz z:rB
        lda #$C1
        ; 8D2D STD <$38,X
        ldy #56
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_8D30:
        ; 8D30 LDD <$38,X
        ldy #57
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8D33 CMPD #$1000
        cmp #$10
        bne L727_
        ldx z:rB
        cpx #$00
L727_:
        ; 8D37 BCC loc_8D3F
        bcs loc_8D3F
        ; 8D39 LDD #$1000 ; left limit
        stz z:rB
        lda #$10
        ; 8D3C STD <$38,X
        ldy #56
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_8D3F:
        ; 8D3F LDD <$3A,X
        ldy #59
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8D42 CMPD #$C100
        cmp #$C1
        bne L728_
        ldx z:rB
        cpx #$00
L728_:
        ; 8D46 BCS loc_8D4E
        bcc loc_8D4E
        ; 8D48 LDD #$C100 ; upper limit
        stz z:rB
        lda #$C1
        ; 8D4B STD <$3A,X
        ldy #58
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_8D4E:
        ; 8D4E LDD <$3A,X
        ldy #59
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; 8D51 CMPD #$1000
        cmp #$10
        bne L729_
        ldx z:rB
        cpx #$00
L729_:
        ; 8D55 BCC loc_8D5D
        bcs loc_8D5D
        ; 8D57 LDD #$1000 ; lower limit
        stz z:rB
        lda #$10
        ; 8D5A STD <$3A,X
        ldy #58
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_8D5D:
        ; 8D5D LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; 8D5F ADDD #$00C1 ; right limit: camera + $C1
        tax
        clc
        lda z:rB
        adc #$C1
        sta z:rB
        txa
        adc #$00
        ; 8D62 CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L730_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L730_:
        ; 8D65 BCC loc_8D69 ; not beyond it
        bcs loc_8D69
        ; 8D67 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_8D69:
        ; 8D69 LDD <cam_x
        ldx z:cam_x+1
        stx z:rB
        lda z:cam_x
        ; 8D6B ADDD #$0030 ; left limit: camera + $30
        tax
        clc
        lda z:rB
        adc #$30
        sta z:rB
        txa
        adc #$00
        ; 8D6E CMPD <<4,X
        ldy #4
        cmp (rX),y
        bne L731_
        tax
        lda z:rB
        iny
        cmp (rX),y
        sax
L731_:
        ; 8D71 BCS loc_8D75 ; not beyond it
        bcc loc_8D75
        ; 8D73 STD <<4,X
        ldy #4
        sta (rX),y
        lda z:rB
        iny
        sta (rX),y
loc_8D75:
        ; 8D75 LEAS <<6,S
        php
        ply
        sty z:rT
        tay
        tsx
        txa
        clc
        adc #6
        tax
        txs
        tya
        ldy z:rT
        phy
        plp
        ; 8D77 PULS A,B,DP,X,Y,U,PC
        pla
        plx
        stx z:rB
        rol a
        eor #1
        ror a
        rts

; Double tap left or right within 8 passes starts attack $0B. In: X. Out: C = 1 started. The tap timer is +$17, the last direction +$47.
dash_check:
        ; 8E53 JSR bank1_push
        jsr bank1_push
        ; 8E56 JSR v_player_double_tap
        jsr player_double_tap
        ; 8E59 PSHS CC
        php
        ; 8E5B JSR bank1_pop
        jsr bank1_pop
        ; 8E5E PULS CC,PC
        plp
        rts

; Copy the 12 byte map probe record of the pose to $0B3E for the map collision code (b4:4000). In: X object. All registers kept.
load_hitbox:
        ; 9022 PSHS U,Y,X,DP,B,A ; called by move_with_map after every move
        ldx z:rU
        phx
        ldx z:rU+1
        phx
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ldx z:rB
        phx
        ; 9024 LDB <<2,X
        ldy #2
        lda (rX),y
        sta z:rB
        ; 9026 ANDB #$7F ; pose without the facing bit
        lda z:rB
        and #$7F
        sta z:rB
        ; 9028 LSLB
        asl z:rB
        ; 9029 CLRA
        cla
        ; 902A LDY #probe_ptr_tbl ; pointer table: 2 bytes per pose
        ldx #<(probe_ptr_tbl)
        stx z:rY
        ldx #>(probe_ptr_tbl)
        stx z:rY+1
        ; 902E LEAY [D,Y]
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rP
        txa
        adc z:rY+1
        sta z:rP+1
        cly
        lda (rP),y
        sta z:rT
        iny
        lda (rP),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        txa
        ; 9030 LDU #col_probes
        ldx #<(col_probes)
        stx z:rU
        ldx #>(col_probes)
        stx z:rU+1
        ; 9033 LDB #$0C ; 12 bytes = 4 probe points of x, y, z
        ldx #$0C
        stx z:rB
load_hitbox_copy:
        ; 9035 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L736_
        inc z:rY+1
L736_:
        ; 9037 STA ,U+
        sta (rU)
        inc z:rU
        bne L737_
        inc z:rU+1
L737_:
        ; 9039 DECB
        dec z:rB
        ; 903A BNE load_hitbox_copy
        bne load_hitbox_copy
        ; 903C PULS A,B,DP,X,Y,U,PC
        plx
        stx z:rB
        plx
        stx z:rY+1
        plx
        stx z:rY
        plx
        stx z:rU+1
        plx
        stx z:rU
        rts

; States 7 and 8 of a player: run the attack in +$1E. In: X player. State 7 = free attack, 8 = attack out of a hold.
; Every handler starts itself while b7 of the state is clear, counts +$19 (calls left in the pose) and +$18 (step), and sets state 0 at the end
player_state_attack:
        ; 93EF LDA <$1E,X
        ldy #30
        lda (rX),y
        ; 93F2 ANDA #$7F ; b7 is only used by the enemies
        and #$7F
        ; 93F4 LSLA
        asl a
        ; 93F5 LDY #player_attack_tbl
        ldx #<(player_attack_tbl)
        stx z:rY
        ldx #>(player_attack_tbl)
        stx z:rY+1
        ; 93F9 JMP [A,Y] ; the handler returns to the caller of the state
        tax
        jmp (T_93F9,x)

; Bank 5 $56A5: attack 0 becomes attack 7 when a dazed enemy (state 3) is closer than 8 pixels. In: X player.
player_check_dazed_target:
        ; 94C1 JSR bank5_or ; select bank 5
        jsr bank5_or
        ; 94C4 JSR v_player_finish_stunned
        jsr far_s_player_finish_stunned
        ; 94C7 JSR bank0_select ; back to bank 0
        jsr bank0_select
        ; 94CA RTS
        rts

; Attack 4: does nothing, the state would never end. Never executed, no attack table holds 4 for a player
attack_4_none:
        ; 960A RTS  ; no caller but the table
        rts

; Attacks $12 and $13: do nothing. Never executed, no attack table gives them to a player
attack_12_none:
        ; 9A69 RTS  ; no caller but the table
        rts
