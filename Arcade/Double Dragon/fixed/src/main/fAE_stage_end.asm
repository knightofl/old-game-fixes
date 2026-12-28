* fAE_stage_end - starts at $AEE4

* Once per frame while the stage end sequence runs ($860C): remove items the picture has left, then run the walk-out script of the
* mission. stage_end_phase = step (b7 = begun, $FF = script done); each mission has a table of step routines.
stage_end_update
        JSR    bank5_or                 ; AEE4 bdfc82
        JSR    v_items_remove_behind    ; AEE7 bd40b4  items left behind by the scrolling
        JSR    bank0_select             ; AEEA bdfc8f
        LDA    <mission                 ; AEED 9636
        LDY    #stage_end_missions      ; AEEF 108eaef7  by mission
        LSLA                            ; AEF3 48
        JMP    [A,Y]                    ; AEF4 6eb6
        FCB    $39                      ; AEF6  left over RTS, never reached
stage_end_missions
        FDB    stage_end_mission1       ; AEF7  mission 1 (mission = 0)
        FDB    stage_end_mission2       ; AEF9  mission 2
        FDB    stage_end_mission3       ; AEFB  mission 3
        FDB    exit_mission3            ; AEFD  mission 4: ending or duel

* Mission 1: walk, text and walk, leave
stage_end_mission1
        LDA    #$01                     ; AEFF 8601
        STA    <pal_set_spr             ; AF01 974b  sprite palette set 1 (the row at $1080)
        LDA    stage_end_phase          ; AF03 b60e2d
        ANDA   #$0F                     ; AF06 840f  step without the "begun" bit
        LSLA                            ; AF08 48
        LDY    #stage_end_m1_steps      ; AF09 108eaf10
        JMP    [A,Y]                    ; AF0D 6eb6
        FCB    $39                      ; AF0F  left over RTS, never reached
stage_end_m1_steps
        FDB    stage_end_step_walk      ; AF10  step 0
        FDB    stage_end_step_text      ; AF12  step 1
        FDB    stage_end_step_leave     ; AF14  step 2

* Exit step: both players walk to the target of the step (tables behind $B15D), then next step. Players without lives count as arrived.
stage_end_step_walk
        JSR    exit_step_begin          ; AF16 bdb0f6  first frame: walking speed for both
        JSR    exit_players_walk        ; AF19 bdb124  C set = both have arrived
        BCC    loc_AF21                 ; AF1C 2403
        JSR    exit_step_next           ; AF1E bdb117  next step, arrival flags cleared
loc_AF21
        RTS                             ; AF21 39

* Exit step: print the name of the next mission in every frame, then as $AF37
stage_end_step_text
        LDY    #stage_end_text_tbl      ; AF22 108eaf48
        LDA    <mission                 ; AF26 9636
        CMPA   #$02                     ; AF28 8102  mission 3 has two parts: after the first (area_no not 0) it prints INVADE THE ENEMYS BASE (entry 3)
        BNE    loc_AF32                 ; AF2A 2606  other missions: entry = mission
        LDA    <area_no                 ; AF2C 9638
        BEQ    loc_AF32                 ; AF2E 2702  area_no 0: MISSION 4
        LDA    #$03                     ; AF30 8603  entry 3
loc_AF32
        LDA    A,Y                      ; AF32 a6a6
        JSR    far_text_print_feb0      ; AF34 bdfeb0  message number of the bank 5 table (b7 set = erase)

* as $AF16; at the end $0A54 = 1 requests the next scroll segment
stage_end_step_walk_scroll
        JSR    exit_step_begin          ; AF37 bdb0f6
        JSR    exit_players_walk        ; AF3A bdb124  C set = both have arrived
        BCC    loc_AF47                 ; AF3D 2408
        JSR    exit_step_next           ; AF3F bdb117
        LDA    #$01                     ; AF42 8601  area_done = 1: the scroll code goes on to the next scroll area
        STA    area_done                ; AF44 b70a54
loc_AF47
        RTS                             ; AF47 39

* text by mission: MISSION 2, MISSION 3, MISSION 4, INVADE THE ENEMYS BASE
stage_end_text_tbl
        FCB    $11                      ; AF48  MISSION 2
        FCB    $12                      ; AF49  MISSION 3
        FCB    $13                      ; AF4A  MISSION 4
        FCB    $1A                      ; AF4B  INVADE THE ENEMYS BASE.

* Last exit step: walk, wait for the scroll, then the next mission (or section 1 of mission 3) begins.
* Out: stage_end_phase $FF, mission or section counted up, status of both players cleared.
stage_end_step_leave
        JSR    exit_step_begin          ; AF4C bdb0f6
        JSR    exit_players_walk        ; AF4F bdb124  C set = both have arrived
        BCC    loc_AF91                 ; AF52 243d  still walking
        LDA    <mission                 ; AF54 9636
        CMPA   #$02                     ; AF56 8102  mission 3
        BEQ    loc_AF61                 ; AF58 2707
        LDA    scroll_mode              ; AF5A b60a56  0 = scrolling has stopped
        BNE    loc_AF91                 ; AF5D 2632  still scrolling
        BRA    loc_AF6C                 ; AF5F 200b
loc_AF61
        TST    <section                 ; AF61 0d37  mission 3, first part: only waits while the scroll is scripted (mode 4)
        BNE    loc_AF6C                 ; AF63 2607
        LDA    scroll_mode              ; AF65 b60a56
        CMPA   #$04                     ; AF68 8104  section 0
        BEQ    loc_AF91                 ; AF6A 2725
loc_AF6C
        CLR    p1_status                ; AF6C 7f03ee  clear the player status: lives lost and "out" flags
        CLR    p2_status                ; AF6F 7f044c
        LDA    #$FF                     ; AF72 86ff  script done, the main loop leaves the mission
        STA    stage_end_phase          ; AF74 b70e2d
        CLR    stage_end_ready          ; AF77 7f0e2e  no player has arrived yet
        LDA    <mission                 ; AF7A 9636
        CMPA   #$02                     ; AF7C 8102  mission 3
        BNE    loc_AF8A                 ; AF7E 260a
        TST    <section                 ; AF80 0d37  section 0 done
        BNE    loc_AF8A                 ; AF82 2606
        INC    <section                 ; AF84 0c37  it continues in section 1
        LDA    #$9A                     ; AF86 869a  erase message $1A
        BRA    loc_AF8E                 ; AF88 2004
loc_AF8A
        INC    <mission                 ; AF8A 0c36  next mission
        LDA    #$91                     ; AF8C 8691  message $11 has the same place and length as the others: erases any of the MISSION n texts
loc_AF8E
        JSR    far_text_print_feb0      ; AF8E bdfeb0
loc_AF91
        RTS                             ; AF91 39

* Mission 2: walk, text, onto the lift, ride, walk, leave
stage_end_mission2
        LDA    stage_end_phase          ; AF92 b60e2d
        ANDA   #$0F                     ; AF95 840f
        LSLA                            ; AF97 48
        LDY    #stage_end_m2_steps      ; AF98 108eaf9f
        JMP    [A,Y]                    ; AF9C 6eb6
        FCB    $39                      ; AF9E  left over RTS, never reached
stage_end_m2_steps
        FDB    stage_end_step_walk      ; AF9F  step 0
        FDB    stage_end_m2_text        ; AFA1  step 1
        FDB    stage_end_m2_lift_wait   ; AFA3  step 2
        FDB    stage_end_m2_lift_ride   ; AFA5  step 3
        FDB    stage_end_step_walk      ; AFA7  step 4
        FDB    stage_end_step_leave     ; AFA9  step 5

* Exit step 1 of mission 2: print MISSION 3 and walk
stage_end_m2_text
        LDA    #$12                     ; AFAB 8612  message $12 = MISSION 3
        JSR    far_text_print_feb0      ; AFAD bdfeb0
        JSR    stage_end_step_walk_scroll ; AFB0 bdaf37
        RTS                             ; AFB3 39

* Exit step 2 of mission 2: both players walk onto the lift, then it starts. Out: b0, b1 of lift_flags
stage_end_m2_lift_wait
        JSR    exit_step_begin          ; AFB4 bdb0f6
        JSR    exit_players_walk        ; AFB7 bdb124
        BCC    loc_AFCF                 ; AFBA 2413  still walking
        LDA    scroll_script_flags      ; AFBC b60b02  b7 is set by the scroll code of this mission at X $0800
        BPL    loc_AFCF                 ; AFBF 2a0e  the picture has not reached the lift yet
        LDA    stage_end_ready          ; AFC1 b60e2e  b0, b1 = player has arrived; the same bits of lift_flags = he stands on the lift
        ANDA   #$03                     ; AFC4 8403
        ORA    lift_flags               ; AFC6 ba0e1a
        STA    lift_flags               ; AFC9 b70e1a
        JSR    exit_step_next           ; AFCC bdb117
loc_AFCF
        RTS                             ; AFCF 39

* Exit step 3 of mission 2: the players are not processed here, only queued for display; the lift carries them
stage_end_m2_lift_ride
        LDX    #player1                 ; AFD0 8e03a2
        LDA    ,X                       ; AFD3 a684  player 1 active
        BPL    loc_AFDA                 ; AFD5 2a03
        JSR    far_draw_list_add        ; AFD7 bdff10  add to the display list
loc_AFDA
        LEAX   <$5E,X                   ; AFDA 30885e
        LDA    ,X                       ; AFDD a684  player 2 active
        BPL    loc_AFE4                 ; AFDF 2a03
        JSR    far_draw_list_add        ; AFE1 bdff10
loc_AFE4
        LDA    lift_flags               ; AFE4 b60e1a  b2 = the lift has stopped (b5:5D76)
        ANDA   #$04                     ; AFE7 8404
        BEQ    loc_AFF3                 ; AFE9 2708  still moving
        LDA    scroll_mode              ; AFEB b60a56  and the scroll has stopped
        BNE    loc_AFF3                 ; AFEE 2603  still scrolling
        INC    stage_end_phase          ; AFF0 7c0e2d  next step; the arrival flags are 0 since $AFCC
loc_AFF3
        RTS                             ; AFF3 39

* Mission 3: step table by section (0 or 1); the end of the routine is at $B001
stage_end_mission3
        LDA    <section                 ; AFF4 9637
        LSLA                            ; AFF6 48  word index
        LDY    #exit_m2_tbl             ; AFF7 108eb007  tables at $B00B and $B013
        LDY    A,Y                      ; AFFB 10aea6  pointer to the step table at $B00B or $B013 (tables, not code)
        LDA    stage_end_phase          ; AFFE b60e2d
        ANDA   #$0F                     ; B001 840f  step number, b7 (step initialised) taken off
        LSLA                            ; B003 48  2 bytes per pointer
        JMP    [A,Y]                    ; B004 6eb6  A * 2 + Y: step routine of this section

* Unused RTS behind the jump
exit_m2_rts
        FCB    $39                      ; B006  RTS, never reached

* mission 2: step table per section (0, 1), used by the indirect jump at $B004
exit_m2_tbl
        FDB    exit_m2_s0_steps         ; B007  section 0: steps $AF16, $AF16, $AF22, $AF4C
        FDB    exit_m2_s1_steps         ; B009  section 1: steps $B017, $B039

* mission 2 section 0 (the bridge): walk to X $10BA, walk to the back, text, leave
exit_m2_s0_steps
        FDB    stage_end_step_walk      ; B00B
        FDB    stage_end_step_walk      ; B00D
        FDB    stage_end_step_text      ; B00F
        FDB    stage_end_step_leave     ; B011

* mission 2 section 1 (the gate): walk to the gate, then through it
exit_m2_s1_steps
        FDB    exit_m2_s1_step0         ; B013
        FDB    exit_m2_s1_step1         ; B015

* Mission 2 section 1, exit step 0: walk to the gate at X $13B7/$13D7, then have it opened.
* gate_flags: b0 open, b6 moving, b7 start request (b0:5614 animates it and toggles b0 at the end)
exit_m2_s1_step0
        LDA    #$03                     ; B017 8603  sprite palette set 3 = mission 3, the boss's hall
        STA    <pal_set_spr             ; B019 974b
        JSR    exit_step_begin          ; B01B bdb0f6  only on the first frame of the step
        JSR    exit_players_walk        ; B01E bdb124  C set = both have arrived
        BCC    loc_B038                 ; B021 2415  not all players there yet
        LDA    gate_flags               ; B023 b60aec
        BITA   #$01                     ; B026 8501  b0 = the gate is open
        BNE    loc_B035                 ; B028 260b  open: next step, walk through
        BITA   #$40                     ; B02A 8540  b6 = it is moving
        BNE    loc_B038                 ; B02C 260a  still opening: wait
        ORA    #$80                     ; B02E 8a80  closed and at rest: b7 asks for the movement
        STA    gate_flags               ; B030 b70aec
        BRA    loc_B038                 ; B033 2003
loc_B035
        JSR    exit_step_next           ; B035 bdb117
loc_B038
        RTS                             ; B038 39

* Mission 2 section 1, exit step 1: both walk up through the gate without collision ($B289), get invisible, the gate closes, next mission
exit_m2_s1_step1
        JSR    exit_step_begin          ; B039 bdb0f6
        JSR    exit_players_walk        ; B03C bdb124
        BCC    loc_B073                 ; B03F 2432  still walking
        LDA    #$7F                     ; B041 867f  pose $7F is never drawn (test at b1:4111); both stay invisible until the next mission places them
        STA    player1+$02              ; B043 b703a4  player 1 pose
        STA    player2+$02              ; B046 b70402  player 2 pose
        CLR    player1+$0E              ; B049 7f03b0  player 1 speed 0
        CLR    player2+$0E              ; B04C 7f040e  player 2 speed 0
        LDA    gate_flags               ; B04F b60aec
        BITA   #$01                     ; B052 8501
        BEQ    loc_B061                 ; B054 270b  b0 clear: the gate has closed behind them, done
        BITA   #$40                     ; B056 8540  b6 = it is closing
        BNE    loc_B073                 ; B058 2619
        ORA    #$80                     ; B05A 8a80  open and at rest: ask for the movement again, this time it closes
        STA    gate_flags               ; B05C b70aec
        BRA    loc_B073                 ; B05F 2012
loc_B061
        CLR    p1_status                ; B061 7f03ee  status 0: players may join again
        CLR    p2_status                ; B064 7f044c
        LDA    #$FF                     ; B067 86ff
        STA    stage_end_phase          ; B069 b70e2d  $FF: the main loop leaves the stage end sequence
        CLR    stage_end_ready          ; B06C 7f0e2e
        INC    <mission                 ; B06F 0c36  on to mission 3
        CLR    <section                 ; B071 0f37
loc_B073
        RTS                             ; B073 39

* Stage exit of mission 3: two players still in the game must fight each other, a single one gets the ending
exit_mission3
        LDA    <player_mask             ; B074 9629  b0/b1 = player 1/2 is in the game; the bit goes when a player is out (b1:42C1)
        ANDA   #$03                     ; B076 8403
        CMPA   #$03                     ; B078 8103
        BNE    exit_mission3_1p         ; B07A 264b  one player left: ending
        LDY    #exit_m3_2p_steps        ; B07C 108eb089
        LDA    stage_end_phase          ; B080 b60e2d  step, b7 = initialised
        ANDA   #$0F                     ; B083 840f
        LSLA                            ; B085 48
        JMP    [A,Y]                    ; B086 6eb6
        FCB    $39                      ; B088  RTS, never reached

* exit steps, mission 3 with both players
exit_m3_2p_steps
        FDB    stage_end_step_walk      ; B089
        FDB    exit_m3_2p_step1         ; B08B

* Exit step 1 with two players: each walks to his side, then the duel begins in section 1 of the mission
exit_m3_2p_step1
        LDA    #$0F                     ; B08D 860f
        JSR    far_text_print_feb0      ; B08F bdfeb0  message $0F: LET'S FIGHT 1PLAYER VS 2PLAYER, erased at $8689
        JSR    exit_step_begin          ; B092 bdb0f6
        JSR    exit_players_walk        ; B095 bdb124  player 1 to X $1AB8, player 2 to $1AFA
        BCC    loc_B0C6                 ; B098 242c  not all players there yet
        CLR    p1_status                ; B09A 7f03ee
        CLR    p2_status                ; B09D 7f044c
        LDA    #$FF                     ; B0A0 86ff
        STA    stage_end_phase          ; B0A2 b70e2d  $FF: end of the sequence, back to the main loop
        CLR    stage_end_ready          ; B0A5 7f0e2e
        INC    <section                 ; B0A8 0c37  section 1 = the duel
        CLR    p1_lives                 ; B0AA 7f03ea  no spare lives in the duel
        CLR    p2_lives                 ; B0AD 7f0448
        LDA    #$40                     ; B0B0 8640  $40 = full energy
        STA    p1_energy                ; B0B2 b703c1
        STA    p2_energy                ; B0B5 b7041f
        JSR    far_clock_init           ; B0B8 bdfcbe  restart the mission clock
        JSR    far_hud_draw_lives_fae4  ; B0BB bdfae4  redraw the lives digits
        CLR    player1+$03              ; B0BE 7f03a5  player 1 faces right
        LDA    #$80                     ; B0C1 8680
        STA    player2+$03              ; B0C3 b70403  player 2 faces left, towards player 1
loc_B0C6
        RTS                             ; B0C6 39

* One player: walk to the woman, then the ending
exit_mission3_1p
        LDY    #exit_m3_1p_steps        ; B0C7 108eb0db
        LDA    stage_end_phase          ; B0CB b60e2d
        BNE    loc_B0D5                 ; B0CE 2605  step 0 not begun yet: only on the very first frame
        LDB    #$01                     ; B0D0 c601
        STB    area_done                ; B0D2 f70a54  requests the next scroll area, here the last one (b0:4E4B)
loc_B0D5
        ANDA   #$0F                     ; B0D5 840f
        LSLA                            ; B0D7 48
        JMP    [A,Y]                    ; B0D8 6eb6
        FCB    $39                      ; B0DA  RTS, never reached

* exit steps, mission 3 with one player; in step 2 bank 3 $715E runs the ending scene
exit_m3_1p_steps
        FDB    stage_end_step_walk      ; B0DB
        FDB    exit_m3_1p_step1         ; B0DD
        FDB    exit_step_nop            ; B0DF

* Exit step 1 with one player: walk to the target, then step 2 (ending_update runs the scene) and let the woman (record $096B) come down from the wall
exit_m3_1p_step1
        JSR    exit_step_begin          ; B0E1 bdb0f6
        JSR    exit_players_walk        ; B0E4 bdb124  both to X $1AD4, depth $77
        BCC    exit_step_nop            ; B0E7 240c  still walking
        JSR    exit_step_next           ; B0E9 bdb117  step 2: ending_update at b3:715E takes over
        LDY    #end_npc                 ; B0EC 108e096b
        LDA    #$01                     ; B0F0 8601  woman, state 1: falls from the wall (b3:72A0)
        STA    <$1B,Y                   ; B0F2 a7a81b  state 1 of the ending object

* Exit step 2 of mission 3: nothing to do here, the scene runs in bank 3
exit_step_nop
        RTS                             ; B0F5 39

* First frame of an exit step: mark it initialised and give both players walking speed $10 (2 pixels per call). Changes A, B
exit_step_begin
        LDA    stage_end_phase          ; B0F6 b60e2d
        BMI    loc_B116                 ; B0F9 2b1b  already initialised
        ORA    #$80                     ; B0FB 8a80
        STA    stage_end_phase          ; B0FD b70e2d
        LDB    #$10                     ; B100 c610  walking speed
        LDA    player1+$15              ; B102 b603b7
        BITA   #$40                     ; B105 8540  b6 of +$15 = in the air: do not touch the flight
        BNE    loc_B10C                 ; B107 2603
        STB    player1+$0E              ; B109 f703b0  player 1 walks
loc_B10C
        LDA    player2+$15              ; B10C b60415
        BITA   #$40                     ; B10F 8540  the same for player 2
        BNE    loc_B116                 ; B111 2603
        STB    player2+$0E              ; B113 f7040e  player 2 walks
loc_B116
        RTS                             ; B116 39

* Go to the next exit step: clears the initialised bit and the arrival flags
exit_step_next
        LDA    stage_end_phase          ; B117 b60e2d
        ANDA   #$0F                     ; B11A 840f  b7 off = the new step is not initialised
        INCA                            ; B11C 4c  next step
        STA    stage_end_phase          ; B11D b70e2d
        CLR    stage_end_ready          ; B120 7f0e2e  nobody has arrived yet
        RTS                             ; B123 39

* Move both players to the targets of the exit step. Out: carry set when both have arrived.
* A carried item is dropped first
exit_players_walk
        LDX    #player1                 ; B124 8e03a2
        LDA    <$21,X                   ; B127 a68821
        BEQ    loc_B134                 ; B12A 2708  +$21 = type of the held item, 0 = empty hands
        JSR    item_release             ; B12C bd993f  let the item go, returns Y = item record
        LDA    #$01                     ; B12F 8601  item state 1 = knocked loose; it flies off
        STA    <$1B,Y                   ; B131 a7a81b  item state 1 = flying away
loc_B134
        CLR    <cur_player              ; B134 0f2a  player 1
        JSR    exit_player_walk         ; B136 bdb15d  player 1 walks
        LEAX   <$5E,X                   ; B139 30885e  $5E = size of a player record: player 2
        LDA    <$21,X                   ; B13C a68821  the same for player 2: hands empty
        BEQ    loc_B149                 ; B13F 2708
        JSR    item_release             ; B141 bd993f
        LDA    #$01                     ; B144 8601  item state 1
        STA    <$1B,Y                   ; B146 a7a81b
loc_B149
        INC    <cur_player              ; B149 0c2a
        JSR    exit_player_walk         ; B14B bdb15d  player 2 walks
        LDA    stage_end_ready          ; B14E b60e2e
        ANDA   #$03                     ; B151 8403  both flags needed
        CMPA   #$03                     ; B153 8103  both bits set
        BEQ    loc_B15A                 ; B155 2703
        ANDCC  #$FE                     ; B157 1cfe  carry clear: not yet
        RTS                             ; B159 39
loc_B15A
        ORCC   #$01                     ; B15A 1a01  carry set: both arrived
        RTS                             ; B15C 39

* One player of the exit walk. In: X player, cur_player. Sets his bit in stage_end_ready when he is within 4 pixels of the target.
* The walk runs on every second frame; the player is queued for drawing on every frame
exit_player_walk
        LDA    ,X                       ; B15D a684
        BMI    loc_B16B                 ; B15F 2b0a  record active
        LDA    <$48,X                   ; B161 a68848  lives; record not in use
        LBEQ   loc_B254                 ; B164 102700ec  no lives left: counts as arrived
        JSR    player_respawn           ; B168 bd84c2  has lives left: take one and bring him back into the game
loc_B16B
        LDA    <frame_count             ; B16B 9651
        ANDA   #$01                     ; B16D 8401  odd frames only
        LBEQ   loc_B24F                 ; B16F 102700dc
        JSR    player_read_input        ; B173 bd8b62  the controls are read, but the walk does not use them
        LDA    <$1B,X                   ; B176 a6881b  state, b7 = initialised
        TFR    A,B                      ; B179 1f89  B keeps b7
        ANDA   #$3F                     ; B17B 843f
        CMPA   #$00                     ; B17D 8100
        BEQ    loc_B19A                 ; B17F 2719  state 0 = stand and walk: do the scripted walk
        CMPA   #$05                     ; B181 8105  state 5 = lying on the floor
        BEQ    loc_B192                 ; B183 270d  get up at once instead of waiting
        LSLA                            ; B185 48
        LDY    #player_state_tbl        ; B186 108e8b30
        JSR    [A,Y]                    ; B18A adb6  any other state is played to its end first
        JSR    far_player_leave_screen  ; B18C bdfcb4  an airborne player may leave the picture
        JMP    loc_B24F                 ; B18F 7eb24f
loc_B192
        LDA    #$04                     ; B192 8604  state 4 = getting up
        STA    <$1B,X                   ; B194 a7881b
        JMP    loc_B24F                 ; B197 7eb24f
loc_B19A
        TSTB                            ; B19A 5d
        BMI    loc_B1B1                 ; B19B 2b14  b7 set: walk already begun
        JSR    state_begin              ; B19D bda504  mark the state initialised, clear step and timer
        LDA    ,X                       ; B1A0 a684
        ANDA   #$F0                     ; B1A2 84f0  motion mode 1 = direction and speed
        ORA    #$01                     ; B1A4 8a01
        STA    ,X                       ; B1A6 a784
        LDA    #$01                     ; B1A8 8601  animation timer: next picture at once
        STA    <$19,X                   ; B1AA a78819
        LDA    #$10                     ; B1AD 8610  speed $10 = 2 pixels per call, 1 pixel per frame
        STA    <<$0E,X                  ; B1AF a70e  set once per step; cleared on arrival
loc_B1B1
        LDY    #exit_target_tbl         ; B1B1 108eb2a7  table index = mission * 4 + player * 2
        LDA    <mission                 ; B1B5 9636
        TFR    A,B                      ; B1B7 1f89
        LSLA                            ; B1B9 48  mission * 4
        LSLA                            ; B1BA 48
        TST    <cur_player              ; B1BB 0d2a  player 2 uses the second pointer
        BEQ    loc_B1C1                 ; B1BD 2702
        ADDA   #$02                     ; B1BF 8b02
loc_B1C1
        CMPB   #$02                     ; B1C1 c102
        BCS    loc_B1DB                 ; B1C3 2516  missions 0 and 1: done
        CMPB   #$03                     ; B1C5 c103  mission 3
        BEQ    loc_B1D1                 ; B1C7 2708
        TST    <section                 ; B1C9 0d37  mission 2 section 0 uses entries 10/11
        BNE    loc_B1DB                 ; B1CB 260e  section 1 keeps entries 4 and 5
        ADDA   #$0C                     ; B1CD 8b0c  +12 bytes: entries 10/11
        BRA    loc_B1DB                 ; B1CF 200a
loc_B1D1
        LDB    <player_mask             ; B1D1 d629
        ANDB   #$03                     ; B1D3 c403
        CMPB   #$03                     ; B1D5 c103  both players in the game: entries 6/7
        BEQ    loc_B1DB                 ; B1D7 2702
        ADDA   #$04                     ; B1D9 8b04  +4 bytes: entries 8/9, one player
loc_B1DB
        LDY    A,Y                      ; B1DB 10aea6  target list of this mission and player
        LDA    stage_end_phase          ; B1DE b60e2d  exit step selects a 4 byte target record
        ANDA   #$0F                     ; B1E1 840f  step number
        LSLA                            ; B1E3 48  * 4 = one record
        LSLA                            ; B1E4 48
        LEAY   A,Y                      ; B1E5 31a6
        LDA    ,Y+                      ; B1E7 a6a0
        STA    <$37,X                   ; B1E9 a78837  +$37: picture sequence of b5:5277, 0 = front view, 1 = back view
        PSHS   Y                        ; B1EC 3420  Y = axis byte
        JSR    exit_walk_steer          ; B1EE bdb25e  turn towards the target
        JSR    far_walk_animate         ; B1F1 bdfc1e  walk animation
        JSR    exit_walk_move           ; B1F4 bdb268  move
        PULS   Y                        ; B1F7 3520
        LDA    col_floor                ; B1F9 b60b4d  high nibble: ground below the first probe point
        ANDA   #$F0                     ; B1FC 84f0
        BNE    loc_B20C                 ; B1FE 260c  there is ground
        LDA    col_floor2               ; B200 b60b4c  or a surface of kind 8-$0C
        ANDA   #$F0                     ; B203 84f0
        BNE    loc_B20C                 ; B205 2605
        LDA    #$11                     ; B207 8611  walked off an edge: state $11 = fall, no jump kick. Not seen in play: the exit paths have ground everywhere
        STA    <$1B,X                   ; B209 a7881b
loc_B20C
        LDD    <<4,X                    ; B20C ec04  X position
        STD    <tmp0                    ; B20E dd00
        LDA    ,Y+                      ; B210 a6a0  axis: 0 = X, 1 = Y
        BEQ    loc_B218                 ; B212 2704  axis 0 = X
        LDD    <<6,X                    ; B214 ec06  axis 1: Y, the depth
        STD    <tmp0                    ; B216 dd00
loc_B218
        LDA    <mission                 ; B218 9636  mission 2 section 0 step 0 only needs the target to be passed
        CMPA   #$02                     ; B21A 8102  only mission 2 section 0 ...
        BNE    loc_B231                 ; B21C 2613
        TST    <section                 ; B21E 0d37
        BNE    loc_B231                 ; B220 260f
        LDA    stage_end_phase          ; B222 b60e2d
        ANDA   #$0F                     ; B225 840f
        BNE    loc_B231                 ; B227 2608  ... step 0
        LDD    ,Y++                     ; B229 eca1  target X
        SUBD   <tmp0                    ; B22B 9300  target minus position
        BPL    loc_B24F                 ; B22D 2a20  not passed yet
        BRA    loc_B244                 ; B22F 2013  passed: arrived, however far beyond
loc_B231
        LDD    ,Y++                     ; B231 eca1  target coordinate
        SUBD   <tmp0                    ; B233 9300
        BPL    loc_B23E                 ; B235 2a07  distance to the target; negative: make it positive
        STD    <tmp0                    ; B237 dd00  negative
        LDD    #$0000                   ; B239 cc0000  0 - difference
        SUBD   <tmp0                    ; B23C 9300
loc_B23E
        CMPD   #$0004                   ; B23E 10830004  distance below 4 pixels = arrived
        BCC    loc_B24F                 ; B242 240b  still too far
loc_B244
        LDA    <cur_player              ; B244 962a  set the arrival bit of this player
        INCA                            ; B246 4c  1 = player 1, 2 = player 2
        ORA    stage_end_ready          ; B247 ba0e2e
        STA    stage_end_ready          ; B24A b70e2e  his arrival bit
        CLR    <<$0E,X                  ; B24D 6f0e  stop
loc_B24F
        JSR    far_draw_list_add        ; B24F bdff10  queue the record for drawing
        BRA    loc_B25D                 ; B252 2009
loc_B254
        LDA    <cur_player              ; B254 962a  no lives: this player counts as arrived
        INCA                            ; B256 4c
        ORA    stage_end_ready          ; B257 ba0e2e
        STA    stage_end_ready          ; B25A b70e2e  his arrival bit
loc_B25D
        RTS                             ; B25D 39

* Turn player X to the target record at Y (axis byte, coordinate): facing and direction, bank 1 $5E55
exit_walk_steer
        JSR    bank1_push               ; B25E bdfda0
        JSR    v_autowalk_direction     ; B261 bd4057
        JSR    bank1_pop                ; B264 bdfdb2
        RTS                             ; B267 39

* Move player X one step: with collision, or freely where the table says so. Changes A, B, Y
exit_walk_move
        LDY    #exit_free_move_tbl      ; B268 108eb289
        LDA    <mission                 ; B26C 9636
        LDB    #$06                     ; B26E c606  6 bytes per mission
        MUL                             ; B270 3d
        LEAY   D,Y                      ; B271 31ab
        LDA    stage_end_phase          ; B273 b60e2d
        ANDA   #$0F                     ; B276 840f  step number
        LDA    A,Y                      ; B278 a6a6
        BEQ    loc_B285                 ; B27A 2709  0 = with collision
        JSR    far_object_move_fe80     ; B27C bdfe80  free movement
        LDA    #$80                     ; B27F 8680  pretend that there is ground
        STA    col_floor                ; B281 b70b4d
        RTS                             ; B284 39
loc_B285
        JSR    move_with_map            ; B285 bd8ca1  normal player movement with collision
        RTS                             ; B288 39

* 6 bytes per mission, index exit step: $FF = move without collision (only mission 2 step 1)
exit_free_move_tbl
        FCB    $00,$00,$00,$00,$00,$00  ; B289
        FCB    $00,$00,$00,$00,$00,$00  ; B28F
        FCB    $00,$FF,$00,$00,$00,$00  ; B295  mission 2, step 1: through the back of the bridge and through the gate
        FCB    $00,$00,$00,$00,$00,$00  ; B29B
        FCB    $00,$00,$00,$00,$00,$00  ; B2A1

* Target lists by mission and player; the index is computed at $B1B1
exit_target_tbl
        FDB    exit_target_m0_p1        ; B2A7  mission 0, player 1
        FDB    exit_target_m0_p2        ; B2A9  mission 0, player 2
        FDB    exit_target_m1_p1        ; B2AB  mission 1
        FDB    exit_target_m1_p2        ; B2AD
        FDB    exit_target_m2_s1_p1     ; B2AF  mission 2, section 1
        FDB    exit_target_m2_s1_p2     ; B2B1
        FDB    exit_target_m3_2p_p1     ; B2B3  mission 3, both players
        FDB    exit_target_m3_2p_p2     ; B2B5
        FDB    exit_target_m3_1p_p1     ; B2B7  mission 3, one player
        FDB    exit_target_m3_1p_p2     ; B2B9
        FDB    exit_target_m2_s0_p1     ; B2BB  mission 2, section 0
        FDB    exit_target_m2_s0_p2     ; B2BD

* Target record: picture sequence, axis (0 = X, 1 = Y), target word; one record per exit step
exit_target_m0_p1
        FCB    $00,$01,$01,$0D          ; B2BF  step 0: to the depth $10D
        FCB    $00,$00,$04,$C0          ; B2C3  step 1: X $4C0
        FCB    $00,$00,$05,$40          ; B2C7  step 2: X $540
exit_target_m0_p2
        FCB    $00,$01,$01,$0D          ; B2CB
        FCB    $00,$00,$04,$D0          ; B2CF
        FCB    $00,$00,$05,$60          ; B2D3
exit_target_m1_p1
        FCB    $00,$01,$01,$0B          ; B2D7  step 0: depth $10B
        FCB    $00,$00,$08,$41          ; B2DB  step 1: X $841, the lift
        FCB    $00,$01,$00,$EE          ; B2DF  step 2: depth $EE, onto the lift
        FCB    $00,$00,$00,$00          ; B2E3  step 3: riding, no walk
        FCB    $00,$01,$00,$A0          ; B2E7  step 4: depth $A0, off the lift
        FCB    $00,$00,$08,$98          ; B2EB  step 5: X $898
exit_target_m1_p2
        FCB    $00,$01,$01,$0B          ; B2EF
        FCB    $00,$00,$08,$53          ; B2F3
        FCB    $00,$01,$00,$EE          ; B2F7
        FCB    $00,$00,$00,$00          ; B2FB
        FCB    $00,$01,$00,$A0          ; B2FF
        FCB    $00,$00,$08,$B0          ; B303
exit_target_m2_s1_p1
        FCB    $01,$00,$13,$B7          ; B307  step 0: X $13B7, in front of the gate
        FCB    $01,$01,$01,$30          ; B30B  step 1: depth $130, through the gate
exit_target_m2_s1_p2
        FCB    $01,$00,$13,$D7          ; B30F
        FCB    $01,$01,$01,$30          ; B313
exit_target_m3_2p_p1
        FCB    $00,$00,$1A,$B8          ; B317  step 0: X $1AB8
        FCB    $00,$01,$00,$65          ; B31B  step 1: depth $65
exit_target_m3_2p_p2
        FCB    $00,$00,$1A,$FA          ; B31F
        FCB    $00,$01,$00,$65          ; B323
exit_target_m3_1p_p1
        FCB    $00,$00,$1A,$D4          ; B327  step 0: X $1AD4, the middle
        FCB    $00,$01,$00,$77          ; B32B  step 1: depth $77
exit_target_m3_1p_p2
        FCB    $00,$00,$1A,$D4          ; B32F
        FCB    $00,$01,$00,$77          ; B333
exit_target_m2_s0_p1
        FCB    $00,$00,$10,$BA          ; B337  step 0: past X $10BA
        FCB    $00,$01,$00,$D9          ; B33B  step 1: depth $D9, without collision
        FCB    $00,$00,$11,$22          ; B33F  step 2: X $1122
        FCB    $00,$00,$11,$46          ; B343  step 3: X $1146
exit_target_m2_s0_p2
        FCB    $00,$00,$10,$A6          ; B347
        FCB    $00,$01,$00,$C7          ; B34B
        FCB    $00,$00,$11,$22          ; B34F
        FCB    $00,$00,$11,$3A          ; B353
