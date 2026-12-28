; CODE1: translated from the arcade code AEE4 - B288

; Once per frame while the stage end sequence runs ($860C): remove items the picture has left, then run the walk-out script of the
; mission. stage_end_phase = step (b7 = begun, $FF = script done); each mission has a table of step routines.
stage_end_update:
        ; AEE4 JSR bank5_or
        jsr far_s_bank5_or
        ; AEE7 JSR v_items_remove_behind ; items left behind by the scrolling
        jsr far_s_items_remove_behind
        ; AEEA JSR bank0_select
        jsr far_s_bank0_select
        ; AEED LDA <mission
        lda z:mission
        ; AEEF LDY #stage_end_missions ; by mission
        ldx #<(stage_end_missions)
        stx z:rY
        ldx #>(stage_end_missions)
        stx z:rY+1
        ; AEF3 LSLA
        asl a
        ; AEF4 JMP [A,Y]
        tax
        jmp (T_AEF4,x)

; Mission 1: walk, text and walk, leave
stage_end_mission1:
        ; AEFF LDA #$01
        lda #$01
        ; AF01 STA <pal_set_spr ; sprite palette set 1 (the row at $1080)
        sta z:pal_set_spr
        ; AF03 LDA stage_end_phase
        lda a:stage_end_phase
        ; AF06 ANDA #$0F ; step without the "begun" bit
        and #$0F
        ; AF08 LSLA
        asl a
        ; AF09 LDY #stage_end_m1_steps
        ldx #<(stage_end_m1_steps)
        stx z:rY
        ldx #>(stage_end_m1_steps)
        stx z:rY+1
        ; AF0D JMP [A,Y]
        tax
        jmp (T_AF0D,x)

; Exit step: both players walk to the target of the step (tables behind $B15D), then next step. Players without lives count as arrived.
stage_end_step_walk:
        ; AF16 JSR exit_step_begin ; first frame: walking speed for both
        jsr exit_step_begin
        ; AF19 JSR exit_players_walk ; C set = both have arrived
        jsr exit_players_walk
        ; AF1C BCC loc_AF21
        bcc loc_AF21
        ; AF1E JSR exit_step_next ; next step, arrival flags cleared
        jsr exit_step_next
loc_AF21:
        ; AF21 RTS
        rts

; Exit step: print the name of the next mission in every frame, then as $AF37
stage_end_step_text:
        ; AF22 LDY #stage_end_text_tbl
        ldx #<(stage_end_text_tbl)
        stx z:rY
        ldx #>(stage_end_text_tbl)
        stx z:rY+1
        ; AF26 LDA <mission
        lda z:mission
        ; AF28 CMPA #$02 ; mission 3 has two parts: after the first (area_no not 0) it prints INVADE THE ENEMYS BASE (entry 3)
        cmp #$02
        ; AF2A BNE loc_AF32 ; other missions: entry = mission
        bne loc_AF32
        ; AF2C LDA <area_no
        lda z:area_no
        ; AF2E BEQ loc_AF32 ; area_no 0: MISSION 4
        beq loc_AF32
        ; AF30 LDA #$03 ; entry 3
        lda #$03
loc_AF32:
        ; AF32 LDA A,Y
        tay
        lda (rY),y
        ; AF34 JSR far_text_print_feb0 ; message number of the bank 5 table (b7 set = erase)
        rol a
        eor #1
        ror a
        jsr far_s_far_text_print

; as $AF16; at the end $0A54 = 1 requests the next scroll segment
stage_end_step_walk_scroll:
        ; AF37 JSR exit_step_begin
        jsr exit_step_begin
        ; AF3A JSR exit_players_walk ; C set = both have arrived
        jsr exit_players_walk
        ; AF3D BCC loc_AF47
        bcc loc_AF47
        ; AF3F JSR exit_step_next
        jsr exit_step_next
        ; AF42 LDA #$01 ; area_done = 1: the scroll code goes on to the next scroll area
        lda #$01
        ; AF44 STA area_done
        sta a:area_done
loc_AF47:
        ; AF47 RTS
        rts

; Last exit step: walk, wait for the scroll, then the next mission (or section 1 of mission 3) begins.
; Out: stage_end_phase $FF, mission or section counted up, status of both players cleared.
stage_end_step_leave:
        ; AF4C JSR exit_step_begin
        jsr exit_step_begin
        ; AF4F JSR exit_players_walk ; C set = both have arrived
        jsr exit_players_walk
        ; AF52 BCC loc_AF91 ; still walking
        bcc loc_AF91
        ; AF54 LDA <mission
        lda z:mission
        ; AF56 CMPA #$02 ; mission 3
        cmp #$02
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AF58 BEQ loc_AF61
        beq loc_AF61
        ; AF5A LDA scroll_mode ; 0 = scrolling has stopped
        lda a:scroll_mode
        ; AF5D BNE loc_AF91 ; still scrolling
        bne loc_AF91
        ; AF5F BRA loc_AF6C
        bra loc_AF6C
loc_AF61:
        ; AF61 TST <section ; mission 3, first part: only waits while the scroll is scripted (mode 4)
        ldx z:section
        ; AF63 BNE loc_AF6C
        bne loc_AF6C
        ; AF65 LDA scroll_mode
        lda a:scroll_mode
        ; AF68 CMPA #$04 ; section 0
        cmp #$04
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; AF6A BEQ loc_AF91
        beq loc_AF91
loc_AF6C:
        ; AF6C CLR p1_status ; clear the player status: lives lost and "out" flags
        stz a:p1_status
        ; AF6F CLR p2_status
        stz a:p2_status
        ; AF72 LDA #$FF ; script done, the main loop leaves the mission
        lda #$FF
        ; AF74 STA stage_end_phase
        sta a:stage_end_phase
        ; AF77 CLR stage_end_ready ; no player has arrived yet
        stz a:stage_end_ready
        ; AF7A LDA <mission
        lda z:mission
        ; AF7C CMPA #$02 ; mission 3
        cmp #$02
        ; AF7E BNE loc_AF8A
        bne loc_AF8A
        ; AF80 TST <section ; section 0 done
        ldx z:section
        ; AF82 BNE loc_AF8A
        bne loc_AF8A
        ; AF84 INC <section ; it continues in section 1
        inc z:section
        ; AF86 LDA #$9A ; erase message $1A
        lda #$9A
        ; AF88 BRA loc_AF8E
        bra loc_AF8E
loc_AF8A:
        ; AF8A INC <mission ; next mission
        inc z:mission
        ; AF8C LDA #$91 ; message $11 has the same place and length as the others: erases any of the MISSION n texts
        lda #$91
loc_AF8E:
        ; AF8E JSR far_text_print_feb0
        rol a
        eor #1
        ror a
        jsr far_s_far_text_print
loc_AF91:
        ; AF91 RTS
        rts

; Mission 2: walk, text, onto the lift, ride, walk, leave
stage_end_mission2:
        ; AF92 LDA stage_end_phase
        lda a:stage_end_phase
        ; AF95 ANDA #$0F
        and #$0F
        ; AF97 LSLA
        asl a
        ; AF98 LDY #stage_end_m2_steps
        ldx #<(stage_end_m2_steps)
        stx z:rY
        ldx #>(stage_end_m2_steps)
        stx z:rY+1
        ; AF9C JMP [A,Y]
        tax
        jmp (T_AF9C,x)

; Exit step 1 of mission 2: print MISSION 3 and walk
stage_end_m2_text:
        ; AFAB LDA #$12 ; message $12 = MISSION 3
        lda #$12
        ; AFAD JSR far_text_print_feb0
        jsr far_s_far_text_print
        ; AFB0 JSR stage_end_step_walk_scroll
        jsr stage_end_step_walk_scroll
        ; AFB3 RTS
        rts

; Exit step 2 of mission 2: both players walk onto the lift, then it starts. Out: b0, b1 of lift_flags
stage_end_m2_lift_wait:
        ; AFB4 JSR exit_step_begin
        jsr exit_step_begin
        ; AFB7 JSR exit_players_walk
        jsr exit_players_walk
        ; AFBA BCC loc_AFCF ; still walking
        bcc loc_AFCF
        ; AFBC LDA scroll_script_flags ; b7 is set by the scroll code of this mission at X $0800
        lda a:scroll_script_flags
        ; AFBF BPL loc_AFCF ; the picture has not reached the lift yet
        bpl loc_AFCF
        ; AFC1 LDA stage_end_ready ; b0, b1 = player has arrived; the same bits of lift_flags = he stands on the lift
        lda a:stage_end_ready
        ; AFC4 ANDA #$03
        and #$03
        ; AFC6 ORA lift_flags
        ora a:lift_flags
        ; AFC9 STA lift_flags
        sta a:lift_flags
        ; AFCC JSR exit_step_next
        jsr exit_step_next
loc_AFCF:
        ; AFCF RTS
        rts

; Exit step 3 of mission 2: the players are not processed here, only queued for display; the lift carries them
stage_end_m2_lift_ride:
        ; AFD0 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; AFD3 LDA ,X ; player 1 active
        lda (rX)
        ; AFD5 BPL loc_AFDA
        bpl loc_AFDA
        ; AFD7 JSR far_draw_list_add ; add to the display list
        jsr far_s_far_draw_list_add
loc_AFDA:
        ; AFDA LEAX <$5E,X
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L802_
        inc z:rX+1
L802_:
        tya
        plp
        ; AFDD LDA ,X ; player 2 active
        lda (rX)
        ; AFDF BPL loc_AFE4
        bpl loc_AFE4
        ; AFE1 JSR far_draw_list_add
        jsr far_s_far_draw_list_add
loc_AFE4:
        ; AFE4 LDA lift_flags ; b2 = the lift has stopped (b5:5D76)
        lda a:lift_flags
        ; AFE7 ANDA #$04
        and #$04
        ; AFE9 BEQ loc_AFF3 ; still moving
        beq loc_AFF3
        ; AFEB LDA scroll_mode ; and the scroll has stopped
        lda a:scroll_mode
        ; AFEE BNE loc_AFF3 ; still scrolling
        bne loc_AFF3
        ; AFF0 INC stage_end_phase ; next step; the arrival flags are 0 since $AFCC
        inc a:stage_end_phase
loc_AFF3:
        ; AFF3 RTS
        rts

; Mission 3: step table by section (0 or 1); the end of the routine is at $B001
stage_end_mission3:
        ; AFF4 LDA <section
        lda z:section
        ; AFF6 LSLA  ; word index
        asl a
        ; AFF7 LDY #exit_m2_tbl ; tables at $B00B and $B013
        ; AFFB LDY A,Y ; pointer to the step table at $B00B or $B013 (tables, not code)
        tax
        lda a:exit_m2_ptrs,x
        sta z:rY
        lda a:exit_m2_ptrs+1,x
        sta z:rY+1
        ; AFFE LDA stage_end_phase
        lda a:stage_end_phase
        ; B001 ANDA #$0F ; step number, b7 (step initialised) taken off
        and #$0F
        ; B003 LSLA  ; 2 bytes per pointer
        asl a
        ; B004 JMP [A,Y] ; A * 2 + Y: step routine of this section
        tay
        lda (rY),y
        sta z:rJ
        iny
        lda (rY),y
        sta z:rJ+1
        jmp (rJ+$2000)

; Mission 2 section 1, exit step 0: walk to the gate at X $13B7/$13D7, then have it opened.
; gate_flags: b0 open, b6 moving, b7 start request (b0:5614 animates it and toggles b0 at the end)
exit_m2_s1_step0:
        ; B017 LDA #$03 ; sprite palette set 3 = mission 3, the boss's hall
        lda #$03
        ; B019 STA <pal_set_spr
        sta z:pal_set_spr
        ; B01B JSR exit_step_begin ; only on the first frame of the step
        jsr exit_step_begin
        ; B01E JSR exit_players_walk ; C set = both have arrived
        jsr exit_players_walk
        ; B021 BCC loc_B038 ; not all players there yet
        bcc loc_B038
        ; B023 LDA gate_flags
        lda a:gate_flags
        ; B026 BITA #$01 ; b0 = the gate is open
        bit #$01
        ; B028 BNE loc_B035 ; open: next step, walk through
        bne loc_B035
        ; B02A BITA #$40 ; b6 = it is moving
        bit #$40
        ; B02C BNE loc_B038 ; still opening: wait
        bne loc_B038
        ; B02E ORA #$80 ; closed and at rest: b7 asks for the movement
        ora #$80
        ; B030 STA gate_flags
        sta a:gate_flags
        ; B033 BRA loc_B038
        bra loc_B038
loc_B035:
        ; B035 JSR exit_step_next
        jsr exit_step_next
loc_B038:
        ; B038 RTS
        rts

; Mission 2 section 1, exit step 1: both walk up through the gate without collision ($B289), get invisible, the gate closes, next mission
exit_m2_s1_step1:
        ; B039 JSR exit_step_begin
        jsr exit_step_begin
        ; B03C JSR exit_players_walk
        jsr exit_players_walk
        ; B03F BCC loc_B073 ; still walking
        bcc loc_B073
        ; B041 LDA #$7F ; pose $7F is never drawn (test at b1:4111); both stay invisible until the next mission places them
        lda #$7F
        ; B043 STA player1+$02 ; player 1 pose
        sta a:player1+$02
        ; B046 STA player2+$02 ; player 2 pose
        sta a:player2+$02
        ; B049 CLR player1+$0E ; player 1 speed 0
        stz a:player1+$0E
        ; B04C CLR player2+$0E ; player 2 speed 0
        stz a:player2+$0E
        clc
        ; B04F LDA gate_flags
        lda a:gate_flags
        ; B052 BITA #$01
        bit #$01
        ; B054 BEQ loc_B061 ; b0 clear: the gate has closed behind them, done
        beq loc_B061
        ; B056 BITA #$40 ; b6 = it is closing
        bit #$40
        ; B058 BNE loc_B073
        bne loc_B073
        ; B05A ORA #$80 ; open and at rest: ask for the movement again, this time it closes
        ora #$80
        ; B05C STA gate_flags
        sta a:gate_flags
        ; B05F BRA loc_B073
        bra loc_B073
loc_B061:
        ; B061 CLR p1_status ; status 0: players may join again
        stz a:p1_status
        ; B064 CLR p2_status
        stz a:p2_status
        ; B067 LDA #$FF
        lda #$FF
        ; B069 STA stage_end_phase ; $FF: the main loop leaves the stage end sequence
        sta a:stage_end_phase
        ; B06C CLR stage_end_ready
        stz a:stage_end_ready
        ; B06F INC <mission ; on to mission 3
        inc z:mission
        ; B071 CLR <section
        stz z:section
        clc
loc_B073:
        ; B073 RTS
        rts

; Stage exit of mission 3: two players still in the game must fight each other, a single one gets the ending
exit_mission3:
        ; B074 LDA <player_mask ; b0/b1 = player 1/2 is in the game; the bit goes when a player is out (b1:42C1)
        lda z:player_mask
        ; B076 ANDA #$03
        and #$03
        ; B078 CMPA #$03
        cmp #$03
        ; B07A BNE exit_mission3_1p ; one player left: ending
        bne exit_mission3_1p
        ; B07C LDY #exit_m3_2p_steps
        ldx #<(exit_m3_2p_steps)
        stx z:rY
        ldx #>(exit_m3_2p_steps)
        stx z:rY+1
        ; B080 LDA stage_end_phase ; step, b7 = initialised
        lda a:stage_end_phase
        ; B083 ANDA #$0F
        and #$0F
        ; B085 LSLA
        asl a
        ; B086 JMP [A,Y]
        tax
        jmp (T_B086,x)

; One player: walk to the woman, then the ending
exit_mission3_1p:
        ; B0C7 LDY #exit_m3_1p_steps
        ldx #<(exit_m3_1p_steps)
        stx z:rY
        ldx #>(exit_m3_1p_steps)
        stx z:rY+1
        ; B0CB LDA stage_end_phase
        lda a:stage_end_phase
        ; B0CE BNE loc_B0D5 ; step 0 not begun yet: only on the very first frame
        bne loc_B0D5
        ; B0D0 LDB #$01
        ldx #$01
        stx z:rB
        ; B0D2 STB area_done ; requests the next scroll area, here the last one (b0:4E4B)
        ldx z:rB
        stx a:area_done
loc_B0D5:
        ; B0D5 ANDA #$0F
        and #$0F
        ; B0D7 LSLA
        asl a
        ; B0D8 JMP [A,Y]
        tax
        jmp (T_B0D8,x)

; Exit step 1 with two players: each walks to his side, then the duel begins in section 1 of the mission
exit_m3_2p_step1:
        ; B08D LDA #$0F
        lda #$0F
        ; B08F JSR far_text_print_feb0 ; message $0F: LET'S FIGHT 1PLAYER VS 2PLAYER, erased at $8689
        jsr far_s_far_text_print
        ; B092 JSR exit_step_begin
        jsr exit_step_begin
        ; B095 JSR exit_players_walk ; player 1 to X $1AB8, player 2 to $1AFA
        jsr exit_players_walk
        ; B098 BCC loc_B0C6 ; not all players there yet
        bcc loc_B0C6
        ; B09A CLR p1_status
        stz a:p1_status
        ; B09D CLR p2_status
        stz a:p2_status
        ; B0A0 LDA #$FF
        lda #$FF
        ; B0A2 STA stage_end_phase ; $FF: end of the sequence, back to the main loop
        sta a:stage_end_phase
        ; B0A5 CLR stage_end_ready
        stz a:stage_end_ready
        ; B0A8 INC <section ; section 1 = the duel
        inc z:section
        ; B0AA CLR p1_lives ; no spare lives in the duel
        stz a:p1_lives
        ; B0AD CLR p2_lives
        stz a:p2_lives
        clc
        ; B0B0 LDA #$40 ; $40 = full energy
        lda #$40
        ; B0B2 STA p1_energy
        sta a:p1_energy
        ; B0B5 STA p2_energy
        sta a:p2_energy
        ; B0B8 JSR far_clock_init ; restart the mission clock
        jsr far_s_far_clock_init
        ; B0BB JSR far_hud_draw_lives_fae4 ; redraw the lives digits
        jsr far_hud_draw_lives_fae4
        ; B0BE CLR player1+$03 ; player 1 faces right
        stz a:player1+$03
        clc
        ; B0C1 LDA #$80
        lda #$80
        ; B0C3 STA player2+$03 ; player 2 faces left, towards player 1
        sta a:player2+$03
loc_B0C6:
        ; B0C6 RTS
        rts

; Exit step 1 with one player: walk to the target, then step 2 (ending_update runs the scene) and let the woman (record $096B) come down from the wall
exit_m3_1p_step1:
        ; B0E1 JSR exit_step_begin
        jsr exit_step_begin
        ; B0E4 JSR exit_players_walk ; both to X $1AD4, depth $77
        jsr exit_players_walk
        ; B0E7 BCC exit_step_nop ; still walking
        bcc exit_step_nop
        ; B0E9 JSR exit_step_next ; step 2: ending_update at b3:715E takes over
        jsr exit_step_next
        ; B0EC LDY #end_npc
        ldx #<(end_npc)
        stx z:rY
        ldx #>(end_npc)
        stx z:rY+1
        ; B0F0 LDA #$01 ; woman, state 1: falls from the wall (b3:72A0)
        lda #$01
        ; B0F2 STA <$1B,Y ; state 1 of the ending object
        ldy #27
        sta (rY),y

; Exit step 2 of mission 3: nothing to do here, the scene runs in bank 3
exit_step_nop:
        ; B0F5 RTS
        rts

; First frame of an exit step: mark it initialised and give both players walking speed $10 (2 pixels per call). Changes A, B
exit_step_begin:
        ; B0F6 LDA stage_end_phase
        lda a:stage_end_phase
        ; B0F9 BMI loc_B116 ; already initialised
        bmi loc_B116
        ; B0FB ORA #$80
        ora #$80
        ; B0FD STA stage_end_phase
        sta a:stage_end_phase
        ; B100 LDB #$10 ; walking speed
        ldx #$10
        stx z:rB
        ; B102 LDA player1+$15
        lda a:player1+$15
        ; B105 BITA #$40 ; b6 of +$15 = in the air: do not touch the flight
        bit #$40
        ; B107 BNE loc_B10C
        bne loc_B10C
        ; B109 STB player1+$0E ; player 1 walks
        ldx z:rB
        stx a:player1+$0E
loc_B10C:
        ; B10C LDA player2+$15
        lda a:player2+$15
        ; B10F BITA #$40 ; the same for player 2
        bit #$40
        ; B111 BNE loc_B116
        bne loc_B116
        ; B113 STB player2+$0E ; player 2 walks
        ldx z:rB
        stx a:player2+$0E
loc_B116:
        ; B116 RTS
        rts

; Go to the next exit step: clears the initialised bit and the arrival flags
exit_step_next:
        ; B117 LDA stage_end_phase
        lda a:stage_end_phase
        ; B11A ANDA #$0F ; b7 off = the new step is not initialised
        and #$0F
        ; B11C INCA  ; next step
        inc a
        ; B11D STA stage_end_phase
        sta a:stage_end_phase
        ; B120 CLR stage_end_ready ; nobody has arrived yet
        stz a:stage_end_ready
        clc
        ; B123 RTS
        rts

; Move both players to the targets of the exit step. Out: carry set when both have arrived.
; A carried item is dropped first
exit_players_walk:
        ; B124 LDX #player1
        ldx #<(player1)
        stx z:rX
        ldx #>(player1)
        stx z:rX+1
        ; B127 LDA <$21,X
        ldy #33
        lda (rX),y
        ; B12A BEQ loc_B134 ; +$21 = type of the held item, 0 = empty hands
        beq loc_B134
        ; B12C JSR item_release ; let the item go, returns Y = item record
        jsr item_release
        ; B12F LDA #$01 ; item state 1 = knocked loose; it flies off
        lda #$01
        ; B131 STA <$1B,Y ; item state 1 = flying away
        ldy #27
        sta (rY),y
loc_B134:
        ; B134 CLR <cur_player ; player 1
        stz z:cur_player
        clc
        ; B136 JSR exit_player_walk ; player 1 walks
        jsr exit_player_walk
        ; B139 LEAX <$5E,X ; $5E = size of a player record: player 2
        php
        tay
        clc
        lda z:rX
        adc #94
        sta z:rX
        bcc L803_
        inc z:rX+1
L803_:
        tya
        plp
        ; B13C LDA <$21,X ; the same for player 2: hands empty
        ldy #33
        lda (rX),y
        ; B13F BEQ loc_B149
        beq loc_B149
        ; B141 JSR item_release
        jsr item_release
        ; B144 LDA #$01 ; item state 1
        lda #$01
        ; B146 STA <$1B,Y
        ldy #27
        sta (rY),y
loc_B149:
        ; B149 INC <cur_player
        inc z:cur_player
        ; B14B JSR exit_player_walk ; player 2 walks
        jsr exit_player_walk
        ; B14E LDA stage_end_ready
        lda a:stage_end_ready
        ; B151 ANDA #$03 ; both flags needed
        and #$03
        ; B153 CMPA #$03 ; both bits set
        cmp #$03
        ; B155 BEQ loc_B15A
        beq loc_B15A
        ; B157 ANDCC #$FE ; carry clear: not yet
        clc
        ; B159 RTS
        rts
loc_B15A:
        ; B15A ORCC #$01 ; carry set: both arrived
        sec
        ; B15C RTS
        rts

; One player of the exit walk. In: X player, cur_player. Sets his bit in stage_end_ready when he is within 4 pixels of the target.
; The walk runs on every second frame; the player is queued for drawing on every frame
exit_player_walk:
        ; B15D LDA ,X
        lda (rX)
        ; B15F BMI loc_B16B ; record active
        bmi loc_B16B
        ; B161 LDA <$48,X ; lives; record not in use
        ldy #72
        lda (rX),y
        ; B164 LBEQ loc_B254 ; no lives left: counts as arrived
        bne *+5
        jmp loc_B254
        ; B168 JSR player_respawn ; has lives left: take one and bring him back into the game
        jsr far_s_player_respawn
loc_B16B:
        ; B16B LDA <frame_count
        lda z:frame_count
        ; B16D ANDA #$01 ; odd frames only
        and #$01
        ; B16F LBEQ loc_B24F
        bne *+5
        jmp loc_B24F
        ; B173 JSR player_read_input ; the controls are read, but the walk does not use them
        jsr far_s_player_read_input
        ; B176 LDA <$1B,X ; state, b7 = initialised
        ldy #27
        lda (rX),y
        ; B179 TFR A,B ; B keeps b7
        sta z:rB
        ; B17B ANDA #$3F
        and #$3F
        ; B17D CMPA #$00
        cmp #$00
        ; B17F BEQ loc_B19A ; state 0 = stand and walk: do the scripted walk
        beq loc_B19A
        ; B181 CMPA #$05 ; state 5 = lying on the floor
        cmp #$05
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; B183 BEQ loc_B192 ; get up at once instead of waiting
        beq loc_B192
        ; B185 LSLA
        asl a
        ; B186 LDY #player_state_tbl
        ldx #<(player_state_tbl)
        stx z:rY
        ldx #>(player_state_tbl)
        stx z:rY+1
        ; B18A JSR [A,Y] ; any other state is played to its end first
        tax
        jsr JT_B18A
        ; B18C JSR far_player_leave_screen ; an airborne player may leave the picture
        jsr far_s_far_player_leave_screen
        ; B18F JMP loc_B24F
        jmp loc_B24F
loc_B192:
        ; B192 LDA #$04 ; state 4 = getting up
        lda #$04
        ; B194 STA <$1B,X
        ldy #27
        sta (rX),y
        ; B197 JMP loc_B24F
        jmp loc_B24F
loc_B19A:
        ; B19A TSTB
        ldx z:rB
        ; B19B BMI loc_B1B1 ; b7 set: walk already begun
        bmi loc_B1B1
        ; B19D JSR state_begin ; mark the state initialised, clear step and timer
        jsr state_begin
        ; B1A0 LDA ,X
        lda (rX)
        ; B1A2 ANDA #$F0 ; motion mode 1 = direction and speed
        and #$F0
        ; B1A4 ORA #$01
        ora #$01
        ; B1A6 STA ,X
        sta (rX)
        ; B1A8 LDA #$01 ; animation timer: next picture at once
        lda #$01
        ; B1AA STA <$19,X
        ldy #25
        sta (rX),y
        ; B1AD LDA #$10 ; speed $10 = 2 pixels per call, 1 pixel per frame
        lda #$10
        ; B1AF STA <<$0E,X ; set once per step; cleared on arrival
        ldy #14
        sta (rX),y
loc_B1B1:
        ; B1B1 LDY #exit_target_tbl ; table index = mission * 4 + player * 2
        ldx #<(exit_target_tbl)
        stx z:rY
        ldx #>(exit_target_tbl)
        stx z:rY+1
        ; B1B5 LDA <mission
        lda z:mission
        ; B1B7 TFR A,B
        sta z:rB
        ; B1B9 LSLA  ; mission * 4
        asl a
        ; B1BA LSLA
        asl a
        ; B1BB TST <cur_player ; player 2 uses the second pointer
        ldx z:cur_player
        ; B1BD BEQ loc_B1C1
        beq loc_B1C1
        ; B1BF ADDA #$02
        clc
        adc #$02
loc_B1C1:
        ; B1C1 CMPB #$02
        ldx z:rB
        cpx #$02
        ; B1C3 BCS loc_B1DB ; missions 0 and 1: done
        bcc loc_B1DB
        ; B1C5 CMPB #$03 ; mission 3
        ldx z:rB
        cpx #$03
        ; B1C7 BEQ loc_B1D1
        beq loc_B1D1
        ; B1C9 TST <section ; mission 2 section 0 uses entries 10/11
        ldx z:section
        ; B1CB BNE loc_B1DB ; section 1 keeps entries 4 and 5
        bne loc_B1DB
        ; B1CD ADDA #$0C ; +12 bytes: entries 10/11
        clc
        adc #$0C
        ; B1CF BRA loc_B1DB
        bra loc_B1DB
loc_B1D1:
        ; B1D1 LDB <player_mask
        ldx z:player_mask
        stx z:rB
        ; B1D3 ANDB #$03
        tax
        lda z:rB
        and #$03
        sta z:rB
        sax
        ; B1D5 CMPB #$03 ; both players in the game: entries 6/7
        ldx z:rB
        cpx #$03
        ; B1D7 BEQ loc_B1DB
        beq loc_B1DB
        ; B1D9 ADDA #$04 ; +4 bytes: entries 8/9, one player
        clc
        adc #$04
loc_B1DB:
        ; B1DB LDY A,Y ; target list of this mission and player
        tay
        lda (rY),y
        sta z:rT
        iny
        lda (rY),y
        sta z:rY
        lda z:rT
        sta z:rY+1
        ; B1DE LDA stage_end_phase ; exit step selects a 4 byte target record
        lda a:stage_end_phase
        ; B1E1 ANDA #$0F ; step number
        and #$0F
        ; B1E3 LSLA  ; * 4 = one record
        asl a
        ; B1E4 LSLA
        asl a
        ; B1E5 LEAY A,Y
        php
        clx
        tay
        bpl L804_
        dex
L804_:
        clc
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        plp
        ; B1E7 LDA ,Y+
        lda (rY)
        inc z:rY
        bne L805_
        inc z:rY+1
L805_:
        ; B1E9 STA <$37,X ; +$37: picture sequence of b5:5277, 0 = front view, 1 = back view
        ldy #55
        sta (rX),y
        ; B1EC PSHS Y ; Y = axis byte
        ldx z:rY
        phx
        ldx z:rY+1
        phx
        ; B1EE JSR exit_walk_steer ; turn towards the target
        jsr exit_walk_steer
        ; B1F1 JSR far_walk_animate ; walk animation
        jsr far_s_far_walk_animate
        ; B1F4 JSR exit_walk_move ; move
        jsr exit_walk_move
        ; B1F7 PULS Y
        plx
        stx z:rY+1
        plx
        stx z:rY
        ; B1F9 LDA col_floor ; high nibble: ground below the first probe point
        lda a:col_floor
        ; B1FC ANDA #$F0
        and #$F0
        ; B1FE BNE loc_B20C ; there is ground
        bne loc_B20C
        ; B200 LDA col_floor2 ; or a surface of kind 8-$0C
        lda a:col_floor2
        ; B203 ANDA #$F0
        and #$F0
        ; B205 BNE loc_B20C
        bne loc_B20C
        ; B207 LDA #$11 ; walked off an edge: state $11 = fall, no jump kick. Not seen in play: the exit paths have ground everywhere
        lda #$11
        ; B209 STA <$1B,X
        ldy #27
        sta (rX),y
loc_B20C:
        ; B20C LDD <<4,X ; X position
        ldy #5
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; B20E STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; B210 LDA ,Y+ ; axis: 0 = X, 1 = Y
        lda (rY)
        inc z:rY
        bne L806_
        inc z:rY+1
L806_:
        tax
        ; B212 BEQ loc_B218 ; axis 0 = X
        beq loc_B218
        ; B214 LDD <<6,X ; axis 1: Y, the depth
        ldy #7
        lda (rX),y
        sta z:rB
        dey
        lda (rX),y
        ; B216 STD <tmp0
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
loc_B218:
        ; B218 LDA <mission ; mission 2 section 0 step 0 only needs the target to be passed
        lda z:mission
        ; B21A CMPA #$02 ; only mission 2 section 0 ...
        cmp #$02
        ; B21C BNE loc_B231
        bne loc_B231
        ; B21E TST <section
        ldx z:section
        ; B220 BNE loc_B231
        bne loc_B231
        ; B222 LDA stage_end_phase
        lda a:stage_end_phase
        ; B225 ANDA #$0F
        and #$0F
        ; B227 BNE loc_B231 ; ... step 0
        bne loc_B231
        ; B229 LDD ,Y++ ; target X
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L807_
        inc z:rY+1
L807_:
        inc z:rY
        bne L808_
        inc z:rY+1
L808_:
        ; B22B SUBD <tmp0 ; target minus position
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
        tax
        php
        say
        pla
        eor #1
        pha
        say
        plp
        ; B22D BPL loc_B24F ; not passed yet
        bpl loc_B24F
        ; B22F BRA loc_B244 ; passed: arrived, however far beyond
        bra loc_B244
loc_B231:
        ; B231 LDD ,Y++ ; target coordinate
        ldy #1
        lda (rY),y
        sta z:rB
        dey
        lda (rY),y
        inc z:rY
        bne L809_
        inc z:rY+1
L809_:
        inc z:rY
        bne L810_
        inc z:rY+1
L810_:
        ; B233 SUBD <tmp0
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
        tax
        ; B235 BPL loc_B23E ; distance to the target; negative: make it positive
        bpl loc_B23E
        ; B237 STD <tmp0 ; negative
        sta z:tmp0
        ldx z:rB
        stx z:tmp0+1
        ; B239 LDD #$0000 ; 0 - difference
        stz z:rB
        lda #$00
        ; B23C SUBD <tmp0
        tax
        sec
        lda z:rB
        sbc z:tmp0+1
        sta z:rB
        txa
        sbc z:tmp0
loc_B23E:
        ; B23E CMPD #$0004 ; distance below 4 pixels = arrived
        cmp #$00
        bne L811_
        ldx z:rB
        cpx #$04
L811_:
        rol a
        eor #1
        ror a
        ; B242 BCC loc_B24F ; still too far
        bcc loc_B24F
loc_B244:
        ; B244 LDA <cur_player ; set the arrival bit of this player
        lda z:cur_player
        ; B246 INCA  ; 1 = player 1, 2 = player 2
        inc a
        ; B247 ORA stage_end_ready
        ora a:stage_end_ready
        ; B24A STA stage_end_ready ; his arrival bit
        sta a:stage_end_ready
        ; B24D CLR <<$0E,X ; stop
        ldy #14
        tax
        cla
        sta (rX),y
        clc
        sax
loc_B24F:
        ; B24F JSR far_draw_list_add ; queue the record for drawing
        jsr far_s_far_draw_list_add
        ; B252 BRA loc_B25D
        bra loc_B25D
loc_B254:
        ; B254 LDA <cur_player ; no lives: this player counts as arrived
        lda z:cur_player
        ; B256 INCA
        inc a
        ; B257 ORA stage_end_ready
        ora a:stage_end_ready
        ; B25A STA stage_end_ready ; his arrival bit
        sta a:stage_end_ready
loc_B25D:
        ; B25D RTS
        rts

; Turn player X to the target record at Y (axis byte, coordinate): facing and direction, bank 1 $5E55
exit_walk_steer:
        ; B25E JSR bank1_push
        jsr far_s_bank1_push
        ; B261 JSR v_autowalk_direction
        jsr autowalk_direction
        ; B264 JSR bank1_pop
        jsr far_s_bank1_pop
        ; B267 RTS
        rts

; Move player X one step: with collision, or freely where the table says so. Changes A, B, Y
exit_walk_move:
        ; B268 LDY #exit_free_move_tbl
        ldx #<(exit_free_move_tbl)
        stx z:rY
        ldx #>(exit_free_move_tbl)
        stx z:rY+1
        ; B26C LDA <mission
        lda z:mission
        ; B26E LDB #$06 ; 6 bytes per mission
        ldx #$06
        stx z:rB
        ; B270 MUL
        jsr mul8
        ; B271 LEAY D,Y
        tax
        clc
        lda z:rB
        adc z:rY
        sta z:rY
        txa
        adc z:rY+1
        sta z:rY+1
        ; B273 LDA stage_end_phase
        lda a:stage_end_phase
        ; B276 ANDA #$0F ; step number
        and #$0F
        ; B278 LDA A,Y
        tay
        lda (rY),y
        ; B27A BEQ loc_B285 ; 0 = with collision
        beq loc_B285
        ; B27C JSR far_object_move_fe80 ; free movement
        jsr far_s_object_move
        ; B27F LDA #$80 ; pretend that there is ground
        lda #$80
        ; B281 STA col_floor
        sta a:col_floor
        ; B284 RTS
        rts
loc_B285:
        ; B285 JSR move_with_map ; normal player movement with collision
        jsr far_s_move_with_map
        ; B288 RTS
        rts
