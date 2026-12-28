* stage_intro - starts at $B357

* Place the players for the walk-in at the start of missions 0 and 3. Called once from mission_intro
intro_players_init
        LDX    #player1                 ; B357 8e03a2
        CLR    <cur_player              ; B35A 0f2a  player 1
        JSR    intro_player_init        ; B35C bdb36c
        LDA    <player_mask             ; B35F 9629
        BPL    loc_B36B                 ; B361 2a08  player 2 only in a two player game
        LEAX   <$5E,X                   ; B363 30885e  record of player 2
        INC    <cur_player              ; B366 0c2a
        JSR    intro_player_init        ; B368 bdb36c
loc_B36B
        RTS                             ; B36B 39

* Bank 1 $61D5: start position, full energy $40 and state 0 for player X; after mission 0 only if he is still active
intro_player_init
        JSR    bank1_push               ; B36C bdfda0
        JSR    v_player_place_start     ; B36F bd407b
        JSR    bank1_pop                ; B372 bdfdb2
        RTS                             ; B375 39

* One frame of the walk-in for both players
intro_players_walk
        LDX    #player1                 ; B376 8e03a2
        CLR    <cur_player              ; B379 0f2a
        JSR    intro_player_walk        ; B37B bdb387  player 1
        LEAX   <$5E,X                   ; B37E 30885e
        INC    <cur_player              ; B381 0c2a
        JSR    intro_player_walk        ; B383 bdb387  player 2
        RTS                             ; B386 39

* Walk player X into the scene: first along the depth, then to the right. Sets his bit in intro_ready at the end.
* Heading: $00 = +Y (away from the viewer), $40 = +X, $80 = -Y (towards the viewer), $C0 = -X
intro_player_walk
        LDA    ,X                       ; B387 a684
        BPL    loc_B3FA                 ; B389 2a6f  not in the game: counts as arrived
        LDA    <mission                 ; B38B 9636
        BNE    loc_B39A                 ; B38D 260b
        LDA    intro_door_n             ; B38F b60e2f  mission 0: wait until all five door panels are open
        CMPA   #$05                     ; B392 8105
        BCS    loc_B3F6                 ; B394 2560  door not open yet: stand still
        LDA    #$80                     ; B396 8680  mission 0: out of the garage, straight towards the viewer
        BRA    loc_B3A4                 ; B398 200a
loc_B39A
        LDA    #$90                     ; B39A 8690  mission 3: player 2 slightly to the left ...
        LDB    <cur_player              ; B39C d62a
        CMPB   #$01                     ; B39E c101
        BEQ    loc_B3A4                 ; B3A0 2702
        LDA    #$78                     ; B3A2 8678  ... player 1 slightly to the right
loc_B3A4
        STA    <<$0D,X                  ; B3A4 a70d
        LDA    #$08                     ; B3A6 8608  speed 8 = 1 pixel per frame
        STA    <<$0E,X                  ; B3A8 a70e  cleared when he has arrived
        LDA    <mission                 ; B3AA 9636
        ANDA   #$01                     ; B3AC 8401  0 = mission 0, 1 = mission 3
        LDY    #intro_message_tbl       ; B3AE 108eb404
        LDA    A,Y                      ; B3B2 a6a6
        JSR    far_text_print_feb0      ; B3B4 bdfeb0  MISSION 1 or MISSION 4; erased at $8544
        LDY    #intro_walk_limits       ; B3B7 108eb406
        LDA    <mission                 ; B3BB 9636
        ANDA   #$02                     ; B3BD 8402  0 or 2
        PSHS   A                        ; B3BF 3402
        LSLA                            ; B3C1 48  table offset = (mission & 2) * 3
        ADDA   ,S                       ; B3C2 abe4  table row = 6 bytes
        LEAY   A,Y                      ; B3C4 31a6
        PULS   A                        ; B3C6 3502
        LDD    <<6,X                    ; B3C8 ec06  still above the Y limit: keep walking
        CMPD   ,Y++                     ; B3CA 10a3a1
        BCC    loc_B3EA                 ; B3CD 241b  depth still at or above the limit: go on
        LDA    #$40                     ; B3CF 8640  then to the right
        STA    <<$0D,X                  ; B3D1 a70d
        LDA    <cur_player              ; B3D3 962a
        LSLA                            ; B3D5 48  second or third word of the row
        LEAY   A,Y                      ; B3D6 31a6
        LDD    ,Y                       ; B3D8 eca4
        CMPD   <<4,X                    ; B3DA 10a304
        BCC    loc_B3EA                 ; B3DD 240b  target not reached
        CLR    <<$0E,X                  ; B3DF 6f0e  speed 0; the bit is set again on every further frame
        LDA    <cur_player              ; B3E1 962a  bit of this player: 1 or 2
        INCA                            ; B3E3 4c
        ORA    intro_ready              ; B3E4 ba0e30
        STA    intro_ready              ; B3E7 b70e30
loc_B3EA
        JSR    far_object_move_fe80     ; B3EA bdfe80  move without collision
        LDA    <frame_count             ; B3ED 9651
        ANDA   #$01                     ; B3EF 8401  animation at half speed
        BEQ    loc_B3F6                 ; B3F1 2703
        JSR    far_walk_animate         ; B3F3 bdfc1e  walk animation on every second frame
loc_B3F6
        JSR    far_draw_list_add        ; B3F6 bdff10  queue for drawing
        RTS                             ; B3F9 39
loc_B3FA
        LDA    <cur_player              ; B3FA 962a  same bit for a player who is not there
        INCA                            ; B3FC 4c
        ORA    intro_ready              ; B3FD ba0e30
        STA    intro_ready              ; B400 b70e30
        RTS                             ; B403 39

* message number for mission 0 / 3 (index mission & 1)
intro_message_tbl
        FCB    $10,$13                  ; B404

* Y limit, X target of player 1, X target of player 2; rows for mission 0 and mission 3
intro_walk_limits
        FDB    $0120,$0060,$0080        ; B406  mission 0
        FDB    $001F,$1560,$1580        ; B40C  mission 3

* Bank 1 $6246: garage door from five item records (type $14 at X $3E); sets intro_door_hold. Mission 0 only
intro_door_init
        JSR    bank1_push               ; B412 bdfda0
        JSR    v_intro_door_make_panels ; B415 bd4087
        JSR    bank1_pop                ; B418 bdfdb2
        RTS                             ; B41B 39

* Bank 1 $6281: open the door panel by panel once intro_door_hold is 0, and draw it
intro_door_update
        JSR    bank1_push               ; B41C bdfda0
        JSR    v_intro_door_open_step   ; B41F bd408d
        JSR    bank1_pop                ; B422 bdfdb2
        RTS                             ; B425 39

* Opening scene of mission 0: a man punches the woman and carries her off, three others follow. Called on every pass of mission_intro.
* Runs while pal_set_spr is not 0 (the scene has its own palette set 5). Enemy record 0 = woman, 1 = the man, 2-4 = followers
intro_kidnap_update
        PSHS   U,Y,X,DP,B,A             ; B426 347e
        LDA    <mission                 ; B428 9636
        BNE    loc_B43C                 ; B42A 2610  only in mission 0
        LDA    <pal_set_spr             ; B42C 964b  scene over
        BEQ    loc_B43C                 ; B42E 270c
        LBSR   intro_victim             ; B430 17000b  the woman
        LBSR   intro_attacker           ; B433 17011d  the man who punches her
        LBSR   intro_followers          ; B436 170233
        LBSR   intro_kidnap_end         ; B439 170326  far enough to the right: end of the scene
loc_B43C
        PULS   A,B,DP,X,Y,U,PC          ; B43C 35fe

* The woman, enemy record 0. States: 0 stands, 1 is hit, 4 is lifted, 5 is carried off
intro_victim
        LDX    #enemies                 ; B43E 8e045e
        LBSR   intro_victim_init        ; B441 17000d
        LBSR   intro_victim_trigger     ; B444 17002d
        LBSR   intro_victim_state_begin ; B447 17004e
        LBSR   intro_victim_move        ; B44A 170070
        LBSR   intro_victim_state       ; B44D 170071
        RTS                             ; B450 39

* First frame of the scene: position ($78,$120,$100), state 0, type $1F
intro_victim_init
        LDA    <$31,X                   ; B451 a68831
        BMI    loc_B473                 ; B454 2b1d
        ORA    #$80                     ; B456 8a80  b7 of +$31 = placed
        STA    <$31,X                   ; B458 a78831
        LDD    #$0078                   ; B45B cc0078  X
        STD    <<4,X                    ; B45E ed04
        LDD    #$0120                   ; B460 cc0120  depth
        STD    <<6,X                    ; B463 ed06
        LDD    #$0100                   ; B465 cc0100  height $100 = the ground
        STD    <<8,X                    ; B468 ed08
        LDA    #$00                     ; B46A 8600
        STA    <$1B,X                   ; B46C a7881b
        LDA    #$1F                     ; B46F 861f  type $1F: picture set of the woman, also used by the ending
        STA    <<1,X                    ; B471 a701
loc_B473
        RTS                             ; B473 39

* She stands until the man's fist is out (his state 3, step 2), then she is hit
intro_victim_trigger
        LDA    <$1B,X                   ; B474 a6881b
        ANDA   #$7F                     ; B477 847f
        CMPA   #$00                     ; B479 8100  only while she stands
        BNE    loc_B497                 ; B47B 261a
        LDA    enemies+$70              ; B47D b604ce  state of the man (+$1B of record 1), b7 off
        ANDA   #$7F                     ; B480 847f
        CMPA   #$03                     ; B482 8103  3 = punching
        BNE    loc_B497                 ; B484 2611
        LDA    enemies+$6D              ; B486 b604cb  his step (+$18 of record 1)
        CMPA   #$02                     ; B489 8102  step 2 = the third picture of the punch
        BNE    loc_B497                 ; B48B 260a
        LDA    #$01                     ; B48D 8601  state 1 = hit
        STA    <$1B,X                   ; B48F a7881b
        LDA    #$99                     ; B492 8699  sound $99, her scream
        LBSR   far_sound_play           ; B494 174a1f
loc_B497
        RTS                             ; B497 39

* First frame of a state: clear the timers; speed 8 while carried (state 5), else 0
intro_victim_state_begin
        LDA    <$1B,X                   ; B498 a6881b
        BMI    loc_B4BC                 ; B49B 2b1f  b7 = already initialised
        ORA    #$80                     ; B49D 8a80
        STA    <$1B,X                   ; B49F a7881b
        CLR    <$19,X                   ; B4A2 6f8819  timer and step
        CLR    <$18,X                   ; B4A5 6f8818
        CLR    <<$0E,X                  ; B4A8 6f0e
        LDB    ,X                       ; B4AA e684  active, motion mode 1
        ANDB   #$F0                     ; B4AC c4f0
        ORB    #$81                     ; B4AE ca81
        STB    ,X                       ; B4B0 e784
        ANDA   #$7F                     ; B4B2 847f  state number
        CMPA   #$05                     ; B4B4 8105
        BNE    loc_B4BC                 ; B4B6 2604
        LDA    #$08                     ; B4B8 8608  8 = 1 pixel per frame, the walking speed of the men
        STA    <<$0E,X                  ; B4BA a70e
loc_B4BC
        RTS                             ; B4BC 39

* Apply direction and speed (b0:4023)
intro_victim_move
        LBSR   far_object_move_fe80     ; B4BD 1749c0
        RTS                             ; B4C0 39

* State dispatch, then queue the record for drawing
intro_victim_state
        LDA    <$1B,X                   ; B4C1 a6881b
        ANDA   #$7F                     ; B4C4 847f  state number without b7
        LSLA                            ; B4C6 48
        LDY    #intro_victim_state_tbl  ; B4C7 108eb4d1
        JSR    [A,Y]                    ; B4CB adb6
        JSR    far_draw_list_add        ; B4CD bdff10  draw her
        RTS                             ; B4D0 39

* state routines 0-5; states 2 and 3 are never set
intro_victim_state_tbl
        FDB    intro_victim_stand       ; B4D1
        FDB    intro_victim_hit         ; B4D3
        FDB    $0000,$0000              ; B4D5
        FDB    intro_victim_lift        ; B4D9  states 4 and 5
        FDB    intro_victim_carried     ; B4DB

* State 0: standing
intro_victim_stand
        LDA    #$08                     ; B4DD 8608  picture 8 = standing
        STA    <<2,X                    ; B4DF a702
        RTS                             ; B4E1 39

* State 1: pictures 1 (9 frames) and 2 ($15 frames), then state 4
intro_victim_hit
        LDA    #$01                     ; B4E2 8601  pictures 1 and 2
        ADDA   <$18,X                   ; B4E4 ab8818
        STA    <<2,X                    ; B4E7 a702
        INC    <$19,X                   ; B4E9 6c8819  time in this picture
        LDA    #$08                     ; B4EC 8608  limit of the first picture
        LDB    <$18,X                   ; B4EE e68818  step 0 or 1
        BEQ    loc_B4F5                 ; B4F1 2702
        LDA    #$14                     ; B4F3 8614  limit of the second one
loc_B4F5
        CMPA   <$19,X                   ; B4F5 a18819
        BCC    loc_B50C                 ; B4F8 2412  not above the limit yet: one frame more than the number
        CLR    <$19,X                   ; B4FA 6f8819  next picture
        INC    <$18,X                   ; B4FD 6c8818
        LDA    <$18,X                   ; B500 a68818  step
        CMPA   #$02                     ; B503 8102  both shown
        BCS    loc_B50C                 ; B505 2505
        LDA    #$04                     ; B507 8604  state 4: he takes her over the shoulder
        STA    <$1B,X                   ; B509 a7881b
loc_B50C
        RTS                             ; B50C 39

* State 4: picture 3 for $10 frames, then state 5
intro_victim_lift
        LDA    #$03                     ; B50D 8603  picture 3: both figures in one
        STA    <<2,X                    ; B50F a702
        INC    <$19,X                   ; B511 6c8819
        LDA    <$19,X                   ; B514 a68819  frames in this state
        CMPA   #$10                     ; B517 8110  16 frames
        BCS    loc_B524                 ; B519 2509
        LDA    #$05                     ; B51B 8605  state 5 = carried off
        STA    <$1B,X                   ; B51D a7881b
        LDA    #$40                     ; B520 8640  heading $40 = to the right
        STA    <<$0D,X                  ; B522 a70d
loc_B524
        RTS                             ; B524 39

* State 5: pictures 4-7, 8 frames each, with a footstep on every second one. The man is part of these pictures and not drawn himself
intro_victim_carried
        LDA    #$04                     ; B525 8604  picture 4 + step
        ADDA   <$18,X                   ; B527 ab8818
        STA    <<2,X                    ; B52A a702
        INC    <$19,X                   ; B52C 6c8819
        LDA    <$19,X                   ; B52F a68819  frames in this picture
        CMPA   #$08                     ; B532 8108  8 frames per picture
        BCS    loc_B552                 ; B534 251c
        CLR    <$19,X                   ; B536 6f8819  next picture
        INC    <$18,X                   ; B539 6c8818
        LDA    <$18,X                   ; B53C a68818  step
        ANDA   #$01                     ; B53F 8401  steps 1 and 3: a foot touches the ground
        BEQ    loc_B548                 ; B541 2705
        LDA    #$92                     ; B543 8692  sound $92 = footstep
        LBSR   far_sound_play           ; B545 17496e
loc_B548
        LDA    <$18,X                   ; B548 a68818
        CMPA   #$04                     ; B54B 8104  4 pictures
        BCS    loc_B552                 ; B54D 2503
        CLR    <$18,X                   ; B54F 6f8818
loc_B552
        RTS                             ; B552 39

* The man who punches her, enemy record 1. Skipped in the woman's states 4 and 5, whose pictures show him too.
* States: 2 walks in from the right, 0 stands, 3 punches
intro_attacker
        LDA    enemies+$1B              ; B553 b60479  victim state (+$1B of record 0)
        ANDA   #$7F                     ; B556 847f
        CMPA   #$04                     ; B558 8104  4 = lifts her
        BEQ    loc_B56F                 ; B55A 2713
        CMPA   #$05                     ; B55C 8105  5 = carries her
        BEQ    loc_B56F                 ; B55E 270f
        LDX    #enemies+$55             ; B560 8e04b3  record 1
        LBSR   intro_attacker_init      ; B563 17000a
        LBSR   intro_attacker_state_begin ; B566 17002e
        LBSR   intro_attacker_move      ; B569 170050
        LBSR   intro_attacker_state     ; B56C 170051
loc_B56F
        RTS                             ; B56F 39

* First frame: position ($A0,$120,$100), type 8, state 2, heading $C0 (to the left)
intro_attacker_init
        LDA    <$31,X                   ; B570 a68831
        BMI    loc_B596                 ; B573 2b21
        ORA    #$80                     ; B575 8a80  b7 of +$31 = placed
        STA    <$31,X                   ; B577 a78831
        LDD    #$00A0                   ; B57A cc00a0  X
        STD    <<4,X                    ; B57D ed04
        LDD    #$0120                   ; B57F cc0120  same depth as the woman
        STD    <<6,X                    ; B582 ed06
        LDD    #$0100                   ; B584 cc0100
        STD    <<8,X                    ; B587 ed08
        LDA    #$02                     ; B589 8602  state 2 = walks
        STA    <$1B,X                   ; B58B a7881b
        LDA    #$08                     ; B58E 8608  type 8
        STA    <<1,X                    ; B590 a701
        LDA    #$C0                     ; B592 86c0  heading $C0 = -X
        STA    <<$0D,X                  ; B594 a70d
loc_B596
        RTS                             ; B596 39

* First frame of a state: clear the timers; speed 8 in state 2 (walking), else 0
intro_attacker_state_begin
        LDA    <$1B,X                   ; B597 a6881b
        BMI    loc_B5BB                 ; B59A 2b1f
        ORA    #$80                     ; B59C 8a80  mark the state initialised
        STA    <$1B,X                   ; B59E a7881b
        CLR    <<$0E,X                  ; B5A1 6f0e  stands
        CLR    <$19,X                   ; B5A3 6f8819
        CLR    <$18,X                   ; B5A6 6f8818
        LDB    ,X                       ; B5A9 e684  active, motion mode 1
        ANDB   #$F0                     ; B5AB c4f0
        ORB    #$81                     ; B5AD ca81
        STB    ,X                       ; B5AF e784
        ANDA   #$7F                     ; B5B1 847f  state number
        CMPA   #$02                     ; B5B3 8102
        BNE    loc_B5BB                 ; B5B5 2604
        LDA    #$08                     ; B5B7 8608  walks: 1 pixel per frame
        STA    <<$0E,X                  ; B5B9 a70e
loc_B5BB
        RTS                             ; B5BB 39

* Apply direction and speed
intro_attacker_move
        LBSR   far_object_move_fe80     ; B5BC 1748c1
        RTS                             ; B5BF 39

* State dispatch, then queue the record for drawing
intro_attacker_state
        LDA    <$1B,X                   ; B5C0 a6881b
        ANDA   #$7F                     ; B5C3 847f  state number without b7
        LSLA                            ; B5C5 48
        LDY    #intro_attacker_state_tbl ; B5C6 108eb5d0
        JSR    [A,Y]                    ; B5CA adb6
        JSR    far_draw_list_add        ; B5CC bdff10
        RTS                             ; B5CF 39

* states 0, 2 and 3 exist
intro_attacker_state_tbl
        FDB    intro_attacker_wait      ; B5D0
        FDB    $0000                    ; B5D2
        FDB    intro_attacker_walk      ; B5D4  states 2 and 3
        FDB    intro_attacker_punch     ; B5D6
        FDB    $0000,$0000              ; B5D8

* State 0: stand for $10 frames, then punch
intro_attacker_wait
        LDA    #$84                     ; B5DC 8684  $84 = pose 4 mirrored, looks to the left
        STA    <<2,X                    ; B5DE a702
        INC    <$19,X                   ; B5E0 6c8819
        LDA    <$19,X                   ; B5E3 a68819  frames in this state
        CMPA   #$10                     ; B5E6 8110  16 frames
        BCS    loc_B5EF                 ; B5E8 2505
        LDA    #$03                     ; B5EA 8603  state 3 = punch
        STA    <$1B,X                   ; B5EC a7881b
loc_B5EF
        RTS                             ; B5EF 39

* State 2: poses 4-7 mirrored, 8 frames each, until X is $90 pixels or less from the left edge; then state 0
intro_attacker_walk
        LDA    #$84                     ; B5F0 8684  mirrored pose 4 + step
        ADDA   <$18,X                   ; B5F2 ab8818
        STA    <<2,X                    ; B5F5 a702
        INC    <$19,X                   ; B5F7 6c8819
        LDA    <$19,X                   ; B5FA a68819  frames in this picture
        CMPA   #$08                     ; B5FD 8108  8 frames per picture
        BCS    loc_B61D                 ; B5FF 251c
        LDA    <$18,X                   ; B601 a68818
        ANDA   #$01                     ; B604 8401  end of steps 0 and 2
        BNE    loc_B60D                 ; B606 2605
        LDA    #$92                     ; B608 8692  sound $92 = footstep
        LBSR   far_sound_play           ; B60A 1748a9
loc_B60D
        CLR    <$19,X                   ; B60D 6f8819  next picture
        INC    <$18,X                   ; B610 6c8818
        LDA    <$18,X                   ; B613 a68818  step
        CMPA   #$04                     ; B616 8104  4 pictures
        BCS    loc_B61D                 ; B618 2503
        CLR    <$18,X                   ; B61A 6f8818  never reached: he has only 16 pixels = 16 frames to walk
loc_B61D
        LDD    <cam_x                   ; B61D dc3c  X of the place where he stops
        ADDD   #$0090                   ; B61F c30090
        CMPD   <<4,X                    ; B622 10a304
        BCS    loc_B62C                 ; B625 2505
        LDA    #$00                     ; B627 8600  state 0 = stands
        STA    <$1B,X                   ; B629 a7881b
loc_B62C
        RTS                             ; B62C 39

* State 3: the punch, 3 pictures of 8 frames, then he stands. The woman reacts to step 2
intro_attacker_punch
        LDY    #intro_attacker_punch_pose ; B62D 108eb65c  pose by step
        LDA    <$18,X                   ; B631 a68818
        LDB    A,Y                      ; B634 e6a6
        STB    <<2,X                    ; B636 e702
        INC    <$19,X                   ; B638 6c8819
        LDB    <$18,X                   ; B63B e68818  frames by step
        LDY    #intro_attacker_punch_time ; B63E 108eb664
        LDA    <$19,X                   ; B642 a68819  frames in this picture
        CMPA   B,Y                      ; B645 a1a5
        BCS    loc_B65B                 ; B647 2512
        CLR    <$19,X                   ; B649 6f8819  next picture
        INC    <$18,X                   ; B64C 6c8818
        LDA    <$18,X                   ; B64F a68818  step
        CMPA   #$02                     ; B652 8102  the third one: contact
        BNE    loc_B65B                 ; B654 2605
        LDA    #$80                     ; B656 8680  sound $80 = blow
        LBSR   far_sound_play           ; B658 17485b
loc_B65B
        RTS                             ; B65B 39

* Poses of the punch: $AC, $AD, $AE, then standing; b7 = mirrored
intro_attacker_punch_pose
        FCB    $AC,$AD,$AE,$84,$84,$84,$84,$84 ; B65C

* frames per pose
intro_attacker_punch_time
        FCB    $08,$08,$08,$FF,$FF,$FF,$FF,$FF ; B664

* Three followers, enemy records 2-4; B = index 0-2. All registers kept
intro_followers
        PSHS   U,Y,X,DP,B,A             ; B66C 347e
        CLRB                            ; B66E 5f
        LDX    #enemies+$AA             ; B66F 8e0508  record 2
loc_B672
        LBSR   intro_follower_init      ; B672 170016
        LBSR   intro_follower_trigger   ; B675 170052
        LBSR   intro_follower_state_begin ; B678 170083
        LBSR   intro_follower_move      ; B67B 1700a8
        LBSR   intro_follower_animate   ; B67E 1700ac
        LEAX   <$55,X                   ; B681 308855  next record, $55 bytes
        INCB                            ; B684 5c
        CMPB   #$03                     ; B685 c103
        BCS    loc_B672                 ; B687 25e9
        PULS   A,B,DP,X,Y,U,PC          ; B689 35fe

* First frame: position and type from the table, state 0 (stands)
intro_follower_init
        PSHS   U,Y,X,DP,B,A             ; B68B 347e
        LDA    <$31,X                   ; B68D a68831
        BMI    loc_B6B9                 ; B690 2b27
        ORA    #$80                     ; B692 8a80  b7 of +$31 = placed
        STA    <$31,X                   ; B694 a78831
        LDA    <<1,S                    ; B697 a661  1,S = saved B = follower index
        LSLA                            ; B699 48  * 5 = one table row
        LSLA                            ; B69A 48
        ADDA   <<1,S                    ; B69B ab61
        LDY    #intro_follower_tbl      ; B69D 108eb6bb
        LEAY   A,Y                      ; B6A1 31a6
        LDD    ,Y                       ; B6A3 eca4  X
        STD    <<4,X                    ; B6A5 ed04
        LDD    <<2,Y                    ; B6A7 ec22  depth
        STD    <<6,X                    ; B6A9 ed06
        LDA    <<4,Y                    ; B6AB a624  type
        STA    <<1,X                    ; B6AD a701
        LDD    #$0100                   ; B6AF cc0100  height $100 = the ground
        STD    <<8,X                    ; B6B2 ed08
        LDA    #$00                     ; B6B4 8600
        STA    <$1B,X                   ; B6B6 a7881b
loc_B6B9
        PULS   A,B,DP,X,Y,U,PC          ; B6B9 35fe

* One row per follower: X word, depth word, type
intro_follower_tbl
        FCB    $00,$B8,$01,$24,$03      ; B6BB
        FCB    $00,$C8,$01,$18,$09      ; B6C0
        FCB    $00,$E0,$01,$30,$02      ; B6C5

* When the carried woman is past the middle of the picture (cam_x + $A0) the followers walk after her; past cam_x + $E0 the garage door may open
intro_follower_trigger
        PSHS   U,Y,X,DP,B,A             ; B6CA 347e
        LDA    <$1B,X                   ; B6CC a6881b
        ANDA   #$7F                     ; B6CF 847f
        CMPA   #$02                     ; B6D1 8102  walks already
        BEQ    loc_B6E9                 ; B6D3 2714
        LDD    <cam_x                   ; B6D5 dc3c
        ADDD   #$00A0                   ; B6D7 c300a0  $A0 = 160 pixels from the left edge
        CMPD   enemies+$04              ; B6DA 10b30462
        BCC    loc_B6FC                 ; B6DE 241c  she is not there yet
        LDA    #$40                     ; B6E0 8640  heading $40 = to the right
        STA    <<$0D,X                  ; B6E2 a70d
        LDA    #$02                     ; B6E4 8602  state 2 = walks
        STA    <$1B,X                   ; B6E6 a7881b
loc_B6E9
        LDA    intro_door_hold          ; B6E9 b60e31  door released already
        BEQ    loc_B6FC                 ; B6EC 270e
        LDD    <cam_x                   ; B6EE dc3c
        ADDD   #$00E0                   ; B6F0 c300e0  $E0 = 224 pixels
        CMPD   enemies+$04              ; B6F3 10b30462
        BCC    loc_B6FC                 ; B6F7 2403
        CLR    intro_door_hold          ; B6F9 7f0e31  the garage door may open, the players come out
loc_B6FC
        PULS   A,B,DP,X,Y,U,PC          ; B6FC 35fe

* First frame of a state: clear the timers; speed 8 in state 2 (walking), else 0
intro_follower_state_begin
        PSHS   U,Y,X,DP,B,A             ; B6FE 347e
        LDA    <$1B,X                   ; B700 a6881b
        BMI    loc_B724                 ; B703 2b1f
        ORA    #$80                     ; B705 8a80  mark the state initialised
        STA    <$1B,X                   ; B707 a7881b
        CLR    <<$0E,X                  ; B70A 6f0e  stands
        CLR    <$19,X                   ; B70C 6f8819
        CLR    <$18,X                   ; B70F 6f8818
        LDB    ,X                       ; B712 e684  active, motion mode 1
        ANDB   #$F0                     ; B714 c4f0
        ORB    #$81                     ; B716 ca81
        STB    ,X                       ; B718 e784
        ANDA   #$7F                     ; B71A 847f  state number
        CMPA   #$02                     ; B71C 8102
        BNE    loc_B724                 ; B71E 2604
        LDA    #$08                     ; B720 8608  walks: 1 pixel per frame
        STA    <<$0E,X                  ; B722 a70e
loc_B724
        PULS   A,B,DP,X,Y,U,PC          ; B724 35fe

* Apply direction and speed
intro_follower_move
        PSHS   U,Y,X,DP,B,A             ; B726 347e
        LBSR   far_object_move_fe80     ; B728 174755
        PULS   A,B,DP,X,Y,U,PC          ; B72B 35fe

* Pose $84 while standing, poses 4-7 of 8 frames each while walking (state 2); draw
intro_follower_animate
        PSHS   U,Y,X,DP,B,A             ; B72D 347e
        LDA    #$84                     ; B72F 8684  $84 = pose 4 mirrored, looks to the left
        STA    <<2,X                    ; B731 a702
        LDA    <$1B,X                   ; B733 a6881b
        ANDA   #$7F                     ; B736 847f
        CMPA   #$02                     ; B738 8102  2 = walks
        BNE    loc_B75D                 ; B73A 2621
        LDA    #$04                     ; B73C 8604  pose 4 + step, looks to the right
        ADDA   <$18,X                   ; B73E ab8818
        STA    <<2,X                    ; B741 a702
        INC    <$19,X                   ; B743 6c8819
        LDA    <$19,X                   ; B746 a68819  frames in this picture
        CMPA   #$08                     ; B749 8108  8 frames per picture
        BCS    loc_B75D                 ; B74B 2510
        CLR    <$19,X                   ; B74D 6f8819  next picture
        INC    <$18,X                   ; B750 6c8818
        LDA    <$18,X                   ; B753 a68818  step
        CMPA   #$04                     ; B756 8104  4 pictures
        BCS    loc_B75D                 ; B758 2503
        CLR    <$18,X                   ; B75A 6f8818
loc_B75D
        JSR    far_draw_list_add        ; B75D bdff10  draw
        PULS   A,B,DP,X,Y,U,PC          ; B760 35fe

* When the woman reaches X $110, beyond the right edge: clear enemy records 0-5 and end the scene.
intro_kidnap_end
        LDD    enemies+$04              ; B762 fc0462
        CMPD   #$0110                   ; B765 10830110  $110 = 272 pixels, 16 beyond the edge
        BCS    loc_B77B                 ; B769 2510
        LDY    #enemies                 ; B76B 108e045e  6 records, only 5 are used
loc_B76F
        CLR    ,Y+                      ; B76F 6fa0
        CMPY   #$065C                   ; B771 108c065c  enemies + 6 * $55
        BCS    loc_B76F                 ; B775 25f8
        LDA    #$00                     ; B777 8600  palette set 0 = the normal one of mission 0; also the mark that the scene is over
        STA    <pal_set_spr             ; B779 974b
loc_B77B
        RTS                             ; B77B 39
