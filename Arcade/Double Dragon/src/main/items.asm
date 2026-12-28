* items - starts at $BB82

* One pass for the 16 item records ($21 bytes): a carried item without holder is freed, routine by kind, drawing, removal outside the picture
items_update
        LEAS   <<-1,S                   ; BB82 327f  loop index on the stack
        CLR    ,S                       ; BB84 6fe4
        LDX    #items                   ; BB86 8e075b
loc_BB89
        LDA    ,X                       ; BB89 a684
        LBPL   loc_BBD5                 ; BB8B 102a0046  record free
        LDA    ,S                       ; BB8F a6e4
        EORA   <frame_count             ; BB91 9851  records with an even number on odd passes, the others on even ones
        ANDA   #$01                     ; BB93 8401  each item is updated on every second frame
        BEQ    loc_BBCA                 ; BB95 2733  not its turn: only draw
        LDA    <$17,X                   ; BB97 a68817
        CMPA   #$0E                     ; BB9A 810e  kind $0E and kinds 3-7 can be carried; kind 0 too, but it is not checked here (kind < 3)
        BEQ    loc_BBA6                 ; BB9C 2708
        CMPA   #$03                     ; BB9E 8103
        BCS    loc_BBC1                 ; BBA0 251f  kinds 1 and 2, but also kind 0
        CMPA   #$08                     ; BBA2 8108
        BCC    loc_BBC1                 ; BBA4 241b  kinds 8 and up
loc_BBA6
        LDB    <$16,X                   ; BBA6 e68816  b7 of +$16 = carried
        BPL    loc_BBC1                 ; BBA9 2a16  +$16 b7: bound to an owner
        LDY    <$1F,X                   ; BBAB 10ae881f  +$1F = record of the owner
        LDB    <$21,Y                   ; BBAF e6a821  +$21 = item code in the hand of the holder
        BNE    loc_BBC1                 ; BBB2 260d  the owner has nothing in hand any more: remove the item
        LDD    #$0000                   ; BBB4 cc0000  safety net, never seen in play: the routines that empty a hand also release or free the item
        STA    ,X                       ; BBB7 a784
        STA    <$16,X                   ; BBB9 a78816  not carried
        STD    <$1F,X                   ; BBBC ed881f  no holder
        BRA    loc_BBD5                 ; BBBF 2014
loc_BBC1
        ANDA   #$1F                     ; BBC1 841f  A = kind
        LDY    #item_type_tbl           ; BBC3 108ebbec
        LSLA                            ; BBC7 48  2 bytes per pointer
        JSR    [A,Y]                    ; BBC8 adb6
loc_BBCA
        JSR    far_object_on_screen_fefb ; BBCA bdfefb
        BCS    loc_BBD2                 ; BBCD 2503  not on the screen
        JSR    far_draw_list_add        ; BBCF bdff10  queue for drawing
loc_BBD2
        JSR    item_range_check         ; BBD2 bdbc4f  free it when it is far outside the picture (b5:6A1B)
loc_BBD5
        LDB    #$21                     ; BBD5 c621  next record
        ABX                             ; BBD7 3a
        INC    ,S                       ; BBD8 6ce4
        LDA    ,S                       ; BBDA a6e4
        CMPA   #$10                     ; BBDC 8110  16 records
        BCS    loc_BB89                 ; BBDE 25a9
        LDA    <frame_count             ; BBE0 9651
        ANDA   #$01                     ; BBE2 8401  player 1 on even passes, 2 on odd ones
        STA    <cur_player              ; BBE4 972a  the player of this frame
        JSR    b5_trap_choose           ; BBE6 bdbc59  mission 3: start the spears of the hall
        LEAS   <<1,S                    ; BBE9 3261
        RTS                             ; BBEB 39

* Item kinds 0-$13: 0 oil drum, 1 lift, 2 animated part of mission 1, 3 rock, 4 box, 5 dynamite, 6 knife, 7 bat, 8 short flash,
* 9 ambusher, $0A wall that breaks, $0B trap, $0C and $0D doors, $0E whip, $0F bullet, $10-$13 only a picture
item_type_tbl
        FDB    item0_update             ; BBEC
        FDB    item_update_b5           ; BBEE
        FDB    item_update_b5           ; BBF0
        FDB    item3_update             ; BBF2
        FDB    item4_update             ; BBF4
        FDB    item5_update             ; BBF6
        FDB    item6_update             ; BBF8
        FDB    item7_update             ; BBFA
        FDB    item_update_b5           ; BBFC
        FDB    item_update_b5           ; BBFE
        FDB    item_update_b5           ; BC00
        FDB    item_update_b5           ; BC02
        FDB    item_update_b5           ; BC04
        FDB    item_update_b5           ; BC06
        FDB    item14_update            ; BC08
        FDB    item_update_b5           ; BC0A
        FDB    item_nop                 ; BC0C
        FDB    item_nop                 ; BC0E
        FDB    item_nop                 ; BC10
        FDB    item_nop                 ; BC12

* Item types that are handled in bank 5
item_update_b5
        JSR    bank5_or                 ; BC14 bdfc82
        LDA    <$17,X                   ; BC17 a68817
        ANDA   #$1F                     ; BC1A 841f  item kind
        LSLA                            ; BC1C 48
        LDY    #item_type_tbl_b5        ; BC1D 108ebc27
        JSR    [A,Y]                    ; BC21 adb6
        JSR    bank0_select             ; BC23 bdfc8f  back to bank 0
        RTS                             ; BC26 39

* bank 5 vectors by type; the table at $BBEC sends only types 1, 2, 8-$0D and $0F here, the other entries are unused
item_type_tbl_b5
        FDB    v_item_lift              ; BC27
        FDB    v_item_lift              ; BC29
        FDB    v_item_loop_anim         ; BC2B
        FDB    v_item_loop_anim         ; BC2D
        FDB    v_item_loop_anim         ; BC2F
        FDB    v_item_loop_anim         ; BC31
        FDB    v_item_loop_anim         ; BC33
        FDB    v_item_loop_anim         ; BC35
        FDB    v_item8_update           ; BC37
        FDB    v_item_ambusher          ; BC39
        FDB    v_item_wall_break        ; BC3B
        FDB    v_item_trap              ; BC3D
        FDB    v_item_door              ; BC3F
        FDB    v_item_lift_door         ; BC41
        FDB    v_item_lift_door         ; BC43
        FDB    v_item_static_4027       ; BC45
        FDB    v_item_static_403f       ; BC47
        FDB    v_item_static_4042       ; BC49
        FDB    v_item_static_4072       ; BC4B
        FDB    v_item_static_40ae       ; BC4D

* Bank 5 $6A1B: compares the item position with the camera and the limits of the mission
item_range_check
        JSR    bank5_or                 ; BC4F bdfc82
        JSR    v_item_remove_offscreen  ; BC52 bd4081
        JSR    bank0_select             ; BC55 bdfc8f  runs on into the RTS below

* Item types $10-$13: nothing to do
item_nop
        RTS                             ; BC58 39

* Bank 5 $5709: in mission 3 requests the trap that is nearest to cur_player, at most once in 32 passes
b5_trap_choose
        JSR    bank5_or                 ; BC59 bdfc82
        JSR    v_trap_choose            ; BC5C bd4066
        JSR    bank0_select             ; BC5F bdfc8f
        RTS                             ; BC62 39

* Item kind 0 (oil drum), one update every second pass: first frame of a state, movement, state routine, choice of the next state.
* States: 0 carried, 1 knocked loose, 2 thrown, 5 at rest, 6 rolls, 7 rebound from a wall, 8 rolls on, 9 on a conveyor belt,
* $0A into a pit, $0B over an edge, $0C sinks in water, $0D-$0F bounces 1-3, $12 removed, $13 kicked. The states are changed at $CBC1
item0_update
        PSHS   U,Y,X,DP,B,A             ; BC63 347e
        LBSR   item0_state_begin        ; BC65 17000b
        LBSR   item_move                ; BC68 170ebf  move, collision with the map
        LBSR   item0_state_run          ; BC6B 17010c
        LBSR   item_next_state          ; BC6E 170f50  next state from the collision result
        PULS   A,B,DP,X,Y,U,PC          ; BC71 35fe

* First frame of a state: b7 = initialised, run the set-up, clear the timers
item0_state_begin
        LDA    <$1B,X                   ; BC73 a6881b
        BMI    loc_BC8C                 ; BC76 2b14  already initialised
        ORA    #$80                     ; BC78 8a80
        STA    <$1B,X                   ; BC7A a7881b
        ANDA   #$7F                     ; BC7D 847f  state number
        LSLA                            ; BC7F 48
        LDY    #item0_begin_tbl         ; BC80 108ebc8d
        JSR    [A,Y]                    ; BC84 adb6  set-up routine
        CLR    <$19,X                   ; BC86 6f8819  step and timer start at 0
        CLR    <$18,X                   ; BC89 6f8818
loc_BC8C
        RTS                             ; BC8C 39

* state set-up routines, states 0-$13
item0_begin_tbl
        FDB    item0_begin_stop         ; BC8D
        FDB    item0_begin_eject        ; BC8F
        FDB    item0_begin_throw        ; BC91
        FDB    item0_begin_none         ; BC93
        FDB    item0_begin_none         ; BC95
        FDB    item0_begin_rest         ; BC97
        FDB    item0_begin_slide        ; BC99
        FDB    item0_begin_rebound      ; BC9B
        FDB    item0_begin_roll         ; BC9D
        FDB    item0_begin_carried      ; BC9F
        FDB    item0_begin_fall         ; BCA1
        FDB    item0_begin_edge         ; BCA3
        FDB    item0_begin_stop         ; BCA5
        FDB    item0_begin_bounce1      ; BCA7
        FDB    item0_begin_bounce2      ; BCA9
        FDB    item0_begin_bounce3      ; BCAB
        FDB    item0_begin_none         ; BCAD
        FDB    item0_begin_none         ; BCAF
        FDB    item0_begin_fall2        ; BCB1
        FDB    item0_begin_fast_slide   ; BCB3

* States 3, 4, $10, $11
item0_begin_none
        RTS                             ; BCB5 39  never run: these states belong to dynamite (3, 4, $10) and knife (3, $11)

* States 0 and $0C: motion mode 1, speed 0
item0_begin_stop
        LDA    ,X                       ; BCB6 a684
        ANDA   #$F0                     ; BCB8 84f0
        ORA    #$01                     ; BCBA 8a01  low nibble of +0 = motion mode for b0:401E: 1 = heading and speed, 2 = velocity with gravity
        STA    ,X                       ; BCBC a784
        CLR    <<$0E,X                  ; BCBE 6f0e
        RTS                             ; BCC0 39

* State 1: ballistic flight, parameter set 0
item0_begin_eject
        LDA    #$00                     ; BCC1 8600  launch entry 0: X 2.00, up 6.00, gravity 0.50
        LBSR   item_launch              ; BCC3 1710b6  sets motion mode 2 and the speeds, X speed by facing
        RTS                             ; BCC6 39

* State 2 (thrown by its owner): ballistic flight, parameter set 1
item0_begin_throw
        LDA    #$01                     ; BCC7 8601  launch entry 1: X 3.50, up 2.25, gravity 1.00
        LBSR   item_launch              ; BCC9 1710b0
        RTS                             ; BCCC 39

* State 5: stop
item0_begin_rest
        LBSR   item0_begin_stop         ; BCCD 17ffe6
        RTS                             ; BCD0 39

* State 6: move along the heading with speed $10
item0_begin_slide
        CLR    <$1E,X                   ; BCD1 6f881e  forget who threw it
        LDA    ,X                       ; BCD4 a684
        ANDA   #$F0                     ; BCD6 84f0  motion mode 1
        ORA    #$01                     ; BCD8 8a01
        STA    ,X                       ; BCDA a784
        LDA    #$10                     ; BCDC 8610  speed $10 = 2 pixels per update, 1 per frame
        STA    <<$0E,X                  ; BCDE a70e
        RTS                             ; BCE0 39

* State 7: turn round, X speed $200 less. Only a negative result becomes $100: a speed of $200-$2FF comes out as 0-$FF (same in the
* other kinds). In the air after a throw ($380) this gives 1.50 pixels per update. Not seen in play: no drum was thrown against a wall
item0_begin_rebound
        LEAS   <<-1,S                   ; BCE1 327f
        CLR    ,S                       ; BCE3 6fe4  ,S = 1 when it was moving to the left
        LDA    <<$0F,X                  ; BCE5 a60f
        BPL    loc_BCF2                 ; BCE7 2a09
        LDD    #$0000                   ; BCE9 cc0000
        SUBD   <<$0F,X                  ; BCEC a30f  the absolute X speed
        STD    <<$0F,X                  ; BCEE ed0f  keep it for the subtraction
        INC    ,S                       ; BCF0 6ce4
loc_BCF2
        LDD    <<$0F,X                  ; BCF2 ec0f
        SUBD   #$0200                   ; BCF4 830200  loses 2.00 pixels per update
        BPL    loc_BCFC                 ; BCF7 2a03
        LDD    #$0100                   ; BCF9 cc0100  slower than 2.00: 1.00
loc_BCFC
        STD    <<$0F,X                  ; BCFC ed0f  new speed, still positive
        LDA    ,S                       ; BCFE a6e4
        BNE    loc_BD09                 ; BD00 2607  it moved to the left: positive now
        LDD    #$0000                   ; BD02 cc0000  it was moving to the right: now to the left
        SUBD   <<$0F,X                  ; BD05 a30f  negate
        STD    <<$0F,X                  ; BD07 ed0f
loc_BD09
        LEAS   <<1,S                    ; BD09 3261
        LDA    <<3,X                    ; BD0B a603
        EORA   #$80                     ; BD0D 8880  turn the picture round too
        STA    <<3,X                    ; BD0F a703
        RTS                             ; BD11 39

* State 8: rolls on after landing; kind 0 bounces instead (states $0D-$0F), so it is never set for it
item0_begin_roll
        LBSR   item0_begin_slide        ; BD12 17ffbc
        RTS                             ; BD15 39

* State 9: a conveyor belt (floor kind 9) moves it to the right, 2 pixels per update
item0_begin_carried
        LDA    ,X                       ; BD16 a684
        ANDA   #$F0                     ; BD18 84f0
        ORA    #$01                     ; BD1A 8a01  motion mode 1
        STA    ,X                       ; BD1C a784
        LDA    #$10                     ; BD1E 8610
        STA    <<$0E,X                  ; BD20 a70e
        LDA    #$40                     ; BD22 8640  heading $40 = +X
        STA    <<$0D,X                  ; BD24 a70d
        RTS                             ; BD26 39

* State $0A: over a pit (floor kind 4 or 7): launch entry $11, to the right and down. Freed at once in mission 1 ($CD1E), so only
* the holes of the bridge in mission 2 can lead here
item0_begin_fall
        LDA    #$11                     ; BD27 8611
        LBSR   item_launch              ; BD29 171050
        RTS                             ; BD2C 39

* State $0B: rolled over an edge: straight fall, launch entry $10
item0_begin_edge
        LDA    #$10                     ; BD2D 8610
        LBSR   item_launch              ; BD2F 17104a
        RTS                             ; BD32 39

* State $0D: first floor contact: sound, vertical speed reversed and reduced by $600
item0_begin_bounce1
        LDA    #$84                     ; BD33 8684  sound $84, an oil drum hits the floor
        LBSR   far_sound_play           ; BD35 17417e  only here; the later bounces are silent
        LDD    #$0000                   ; BD38 cc0000
        SUBD   <$11,X                   ; BD3B a38811  +$11 = vertical speed, 1/256 pixel
        STD    <$11,X                   ; BD3E ed8811
        SUBD   #$0600                   ; BD41 830600  6.00 of the speed is lost
        STD    <$11,X                   ; BD44 ed8811  what is left of it now points upwards
        RTS                             ; BD47 39

* State $0E: second floor contact, 5.00 lost
item0_begin_bounce2
        LDD    #$0000                   ; BD48 cc0000
        SUBD   <$11,X                   ; BD4B a38811
        STD    <$11,X                   ; BD4E ed8811
        SUBD   #$0500                   ; BD51 830500
        STD    <$11,X                   ; BD54 ed8811  7.25 in, 2.25 out, for instance
        RTS                             ; BD57 39

* State $0F: third floor contact, 1.00 lost
item0_begin_bounce3
        LDD    #$0000                   ; BD58 cc0000
        SUBD   <$11,X                   ; BD5B a38811
        STD    <$11,X                   ; BD5E ed8811
        SUBD   #$0100                   ; BD61 830100
        STD    <$11,X                   ; BD64 ed8811  slower than 1.00 on arrival: the item goes on downwards and the next contact follows at once
        RTS                             ; BD67 39

* State $12: set at $CD1B, but the record is freed in the same moment, so this is never run
item0_begin_fall2
        LDA    #$11                     ; BD68 8611
        LBSR   item_launch              ; BD6A 17100f
        RTS                             ; BD6D 39

* State $13: kicked by a player ($97A2): rolls along the heading with speed $30 = 6 pixels per update.
* The RTS is missing: it runs on into item0_state_run and does one update more than it should (kinds 3 and 4 have the RTS)
item0_begin_fast_slide
        LDA    ,X                       ; BD6E a684
        ANDA   #$F0                     ; BD70 84f0
        ORA    #$01                     ; BD72 8a01  motion mode 1
        STA    ,X                       ; BD74 a784
        LDA    #$30                     ; BD76 8630
        STA    <<$0E,X                  ; BD78 a70e  no RTS: runs on into item0_state_run

* State routine sets the picture; b7 of the picture is turned when the item faces left. In: X item
item0_state_run
        LDA    <$1B,X                   ; BD7A a6881b
        ANDA   #$7F                     ; BD7D 847f  state number
        LSLA                            ; BD7F 48
        LDY    #item0_state_tbl         ; BD80 108ebd91
        JSR    [A,Y]                    ; BD84 adb6
        LDA    <<3,X                    ; BD86 a603
        BPL    loc_BD90                 ; BD88 2a06  faces right
        LDA    <<2,X                    ; BD8A a602  turn b7 of the picture
        EORA   #$80                     ; BD8C 8880  mirror
        STA    <<2,X                    ; BD8E a702
loc_BD90
        RTS                             ; BD90 39

* state routines, states 0-$13
item0_state_tbl
        FDB    item0_held               ; BD91
        FDB    item0_ejected            ; BD93
        FDB    item0_thrown             ; BD95
        FDB    item0_state_none         ; BD97
        FDB    item0_state_none         ; BD99
        FDB    item0_rest               ; BD9B
        FDB    item0_slide              ; BD9D
        FDB    item0_rebound            ; BD9F
        FDB    item0_roll               ; BDA1
        FDB    item0_carried            ; BDA3
        FDB    item0_carried            ; BDA5
        FDB    item0_edge               ; BDA7
        FDB    item_vanish              ; BDA9
        FDB    item0_bounce1            ; BDAB
        FDB    item0_bounce2            ; BDAD
        FDB    item0_bounce3            ; BDAF
        FDB    item0_state_none         ; BDB1
        FDB    item0_state_none         ; BDB3
        FDB    item0_fall_gone          ; BDB5
        FDB    item0_slide              ; BDB7

* States 3, 4, $10, $11
item0_state_none
        RTS                             ; BDB9 39

* State 0: placed at the hand of the owner, by the pose of the owner
item0_held
        LBSR   item_follow_holder       ; BDBA 17107b  position and picture by holder type and pose ($CE38)
        RTS                             ; BDBD 39

* State 1: spins, 4 updates per picture; the third picture stays until the floor is reached
item0_ejected
        LDY    #item0_ejected_pose      ; BDBE 108ebde1  picture by step
        LDB    <$18,X                   ; BDC2 e68818
        LDA    B,Y                      ; BDC5 a6a5
        STA    <<2,X                    ; BDC7 a702
        INC    <$19,X                   ; BDC9 6c8819  updates in this step
        LDY    #item0_ejected_time      ; BDCC 108ebde5  updates by step
        LDA    <$18,X                   ; BDD0 a68818
        LDB    <$19,X                   ; BDD3 e68819
        CMPB   A,Y                      ; BDD6 e1a6
        BCS    loc_BDE0                 ; BDD8 2506  not over yet
        CLR    <$19,X                   ; BDDA 6f8819  next step
        INC    <$18,X                   ; BDDD 6c8818
loc_BDE0
        RTS                             ; BDE0 39
item0_ejected_pose
        FCB    $01,$03,$0B,$0B          ; BDE1

* updates per pose
item0_ejected_time
        FCB    $04,$04,$FF,$FF          ; BDE5

* State 2: as state 1
item0_thrown
        LDY    #item0_thrown_pose       ; BDE9 108ebe0c  picture by step
        LDB    <$18,X                   ; BDED e68818
        LDA    B,Y                      ; BDF0 a6a5
        STA    <<2,X                    ; BDF2 a702
        INC    <$19,X                   ; BDF4 6c8819  updates in this step
        LDY    #item0_thrown_time       ; BDF7 108ebe10  updates by step
        LDA    <$18,X                   ; BDFB a68818
        LDB    <$19,X                   ; BDFE e68819
        CMPB   A,Y                      ; BE01 e1a6
        BCS    loc_BE0B                 ; BE03 2506  not over yet
        CLR    <$19,X                   ; BE05 6f8819  next step
        INC    <$18,X                   ; BE08 6c8818
loc_BE0B
        RTS                             ; BE0B 39
item0_thrown_pose
        FCB    $01,$03,$0B,$0B          ; BE0C
item0_thrown_time
        FCB    $04,$04,$FF,$FF          ; BE10

* State 5: lies on the floor, pose 5
item0_rest
        LDA    #$05                     ; BE14 8605  picture 5 = lying
        STA    <<2,X                    ; BE16 a702
        RTS                             ; BE18 39

* States 6 and $13: rolls and loses speed, then state 5. From speed $10 this takes about 32 passes, from $30 96
item0_slide
        LDA    <<$0E,X                  ; BE19 a60e
        BNE    loc_BE24                 ; BE1B 2607  still rolling
        LDA    #$05                     ; BE1D 8605  standing still: at rest. The picture is not stored again, so a drum facing left flips for this update (bug)
        STA    <$1B,X                   ; BE1F a7881b
        BRA    loc_BE55                 ; BE22 2031
loc_BE24
        LDA    <frame_count             ; BE24 9651
        ANDA   #$04                     ; BE26 8404  friction only in 4 of 8 passes, that is in 2 of 4 updates
        BEQ    loc_BE30                 ; BE28 2706
        LDA    <<$0E,X                  ; BE2A a60e
        SUBA   #$02                     ; BE2C 8002  friction: 2 less while bit 2 of the frame counter is set
        STA    <<$0E,X                  ; BE2E a70e  goes down to exactly 0
loc_BE30
        LDY    #item0_slide_pose        ; BE30 108ebe56  three pictures of 4 updates in turn
        LDB    <$18,X                   ; BE34 e68818
        LDA    B,Y                      ; BE37 a6a5
        STA    <<2,X                    ; BE39 a702
        INC    <$19,X                   ; BE3B 6c8819  updates in this picture
        LDA    <$19,X                   ; BE3E a68819
        CMPA   #$04                     ; BE41 8104
        BCS    loc_BE55                 ; BE43 2510  not over yet
        CLR    <$19,X                   ; BE45 6f8819  next picture
        INC    <$18,X                   ; BE48 6c8818
        LDA    <$18,X                   ; BE4B a68818
        CMPA   #$03                     ; BE4E 8103  3 pictures
        BCS    loc_BE55                 ; BE50 2503
        CLR    <$18,X                   ; BE52 6f8818
loc_BE55
        RTS                             ; BE55 39

* only the first three are used
item0_slide_pose
        FCB    $05,$06,$08,$86          ; BE56

* State 7: tumbles back, 3 updates per picture. Not seen in play: a drum was never thrown against a wall
item0_rebound
        LDY    #item0_rebound_pose      ; BE5A 108ebe7d
        LDB    <$18,X                   ; BE5E e68818  picture by step
        LDA    B,Y                      ; BE61 a6a5
        STA    <<2,X                    ; BE63 a702
        INC    <$19,X                   ; BE65 6c8819  updates in this step
        LDY    #item0_rebound_time      ; BE68 108ebe83  updates by step
        LDB    <$18,X                   ; BE6C e68818
        LDA    <$19,X                   ; BE6F a68819
        CMPA   B,Y                      ; BE72 a1a5
        BCS    loc_BE7C                 ; BE74 2506  not over yet
        CLR    <$19,X                   ; BE76 6f8819  next step
        INC    <$18,X                   ; BE79 6c8818
loc_BE7C
        RTS                             ; BE7C 39
item0_rebound_pose
        FCB    $0B,$0F,$0C,$0D,$09,$09  ; BE7D
item0_rebound_time
        FCB    $03,$03,$03,$03,$FF,$FF  ; BE83

* State 8: five pictures, 2 updates each, then state 6. Never run for kind 0, see $BD12
item0_roll
        LDY    #item0_roll_pose         ; BE89 108ebeb1
        LDB    <$18,X                   ; BE8D e68818  picture by step
        LDA    B,Y                      ; BE90 a6a5
        STA    <<2,X                    ; BE92 a702
        INC    <$19,X                   ; BE94 6c8819  updates in this picture
        LDA    <$19,X                   ; BE97 a68819
        CMPA   #$02                     ; BE9A 8102
        BCS    loc_BEB0                 ; BE9C 2512  2 updates
        CLR    <$19,X                   ; BE9E 6f8819  next picture
        INC    <$18,X                   ; BEA1 6c8818
        LDA    <$18,X                   ; BEA4 a68818
        CMPA   #$05                     ; BEA7 8105  5 pictures
        BCS    loc_BEB0                 ; BEA9 2505
        LDA    #$06                     ; BEAB 8606  state 6 = rolls
        STA    <$1B,X                   ; BEAD a7881b
loc_BEB0
        RTS                             ; BEB0 39
item0_roll_pose
        FCB    $0A,$07,$0A,$07,$04      ; BEB1

* States 9 and $0A: pose 5
item0_carried
        LDA    #$05                     ; BEB6 8605  picture 5 = lying
        STA    <<2,X                    ; BEB8 a702
        RTS                             ; BEBA 39

* State $0B: pose 5
item0_edge
        LDA    #$05                     ; BEBB 8605  picture 5 = lying
        STA    <<2,X                    ; BEBD a702
        RTS                             ; BEBF 39

* State $0C of all item kinds that can be carried: sinks in the water of mission 2: type $16 (splash), pictures 0-2, 2 updates each, then
* the record is freed. Only the counter of loose knives is corrected; the counters of kinds 0, 3, 4 and 5 stay one too high (bug).
* No item fell into the water in play; seen forced only
item_vanish
        LDA    #$16                     ; BEC0 8616  type $16 = splash
        STA    <<1,X                    ; BEC2 a701
        LDA    #$00                     ; BEC4 8600
        ADDA   <$18,X                   ; BEC6 ab8818  picture 0 + step
        STA    <<2,X                    ; BEC9 a702
        INC    <$19,X                   ; BECB 6c8819  updates in this picture
        LDA    <$19,X                   ; BECE a68819
        CMPA   #$02                     ; BED1 8102  2 updates
        BCS    loc_BEEE                 ; BED3 2519
        CLR    <$19,X                   ; BED5 6f8819  next picture
        INC    <$18,X                   ; BED8 6c8818
        LDA    <$18,X                   ; BEDB a68818
        CMPA   #$03                     ; BEDE 8103  3 pictures
        BCS    loc_BEEE                 ; BEE0 250c
        CLR    ,X                       ; BEE2 6f84  free the record
        LDA    <$17,X                   ; BEE4 a68817
        CMPA   #$06                     ; BEE7 8106  kind 6, knife: one loose knife less
        BNE    loc_BEEE                 ; BEE9 2603
        DEC    item6_free_n             ; BEEB 7a0e37  kind 5 has the same counter at $0E38, kinds 0, 4, 3 at $0E39-$0E3B: not corrected here
loc_BEEE
        RTS                             ; BEEE 39

* State $0D: picture $0A for 4 updates, then 5 until the next floor contact
item0_bounce1
        LDY    #item0_bounce1_pose      ; BEEF 108ebf12  picture by step
        LDB    <$18,X                   ; BEF3 e68818
        LDA    B,Y                      ; BEF6 a6a5
        STA    <<2,X                    ; BEF8 a702
        INC    <$19,X                   ; BEFA 6c8819  updates in this step
        LDY    #item0_bounce1_time      ; BEFD 108ebf15  updates by step
        LDB    <$18,X                   ; BF01 e68818
        LDA    <$19,X                   ; BF04 a68819
        CMPA   B,Y                      ; BF07 a1a5
        BCS    loc_BF11                 ; BF09 2506  not over yet
        CLR    <$19,X                   ; BF0B 6f8819  next step
        INC    <$18,X                   ; BF0E 6c8818
loc_BF11
        RTS                             ; BF11 39
item0_bounce1_pose
        FCB    $0A,$05,$09              ; BF12
item0_bounce1_time
        FCB    $04,$FF,$FF              ; BF15

* State $0E: picture 7 for 4 updates, then 5 until the next floor contact
item0_bounce2
        LDY    #item0_bounce2_pose      ; BF18 108ebf3b  picture by step
        LDB    <$18,X                   ; BF1C e68818
        LDA    B,Y                      ; BF1F a6a5
        STA    <<2,X                    ; BF21 a702
        INC    <$19,X                   ; BF23 6c8819  updates in this step
        LDY    #item0_bounce2_time      ; BF26 108ebf3e  updates by step
        LDB    <$18,X                   ; BF2A e68818
        LDA    <$19,X                   ; BF2D a68819
        CMPA   B,Y                      ; BF30 a1a5
        BCS    loc_BF3A                 ; BF32 2506  not over yet
        CLR    <$19,X                   ; BF34 6f8819  next step
        INC    <$18,X                   ; BF37 6c8818
loc_BF3A
        RTS                             ; BF3A 39
item0_bounce2_pose
        FCB    $07,$05,$05              ; BF3B
item0_bounce2_time
        FCB    $04,$FF,$FF              ; BF3E

* State $0F: picture 7 until the floor contact, then state 6
item0_bounce3
        LDY    #item0_bounce3_pose      ; BF41 108ebf64  picture by step
        LDB    <$18,X                   ; BF45 e68818
        LDA    B,Y                      ; BF48 a6a5
        STA    <<2,X                    ; BF4A a702
        INC    <$19,X                   ; BF4C 6c8819  updates in this step
        LDY    #item0_bounce3_time      ; BF4F 108ebf68  updates by step
        LDB    <$18,X                   ; BF53 e68818
        LDA    <$19,X                   ; BF56 a68819
        CMPA   B,Y                      ; BF59 a1a5
        BCS    loc_BF63                 ; BF5B 2506  not over yet
        CLR    <$19,X                   ; BF5D 6f8819  next step
        INC    <$18,X                   ; BF60 6c8818
loc_BF63
        RTS                             ; BF63 39
item0_bounce3_pose
        FCB    $07,$07,$07,$07          ; BF64
item0_bounce3_time
        FCB    $04,$04,$FF,$FF          ; BF68

* State $12: picture 5 for 4 updates, then freed. Never run, see $BD68
item0_fall_gone
        LDA    #$05                     ; BF6C 8605
        STA    <<2,X                    ; BF6E a702
        INC    <$19,X                   ; BF70 6c8819
        LDA    <$19,X                   ; BF73 a68819
        CMPA   #$04                     ; BF76 8104  4 updates
        BCS    loc_BF7C                 ; BF78 2502
        CLR    ,X                       ; BF7A 6f84
loc_BF7C
        RTS                             ; BF7C 39

* Item kind 4 (box): same structure and state numbers as kind 0
item4_update
        PSHS   U,Y,X,DP,B,A             ; BF7D 347e
        LBSR   item4_state_begin        ; BF7F 17000b
        LBSR   item_move                ; BF82 170ba5  move, collision with the map
        LBSR   item4_animate            ; BF85 17010a  picture of the state
        LBSR   item_next_state          ; BF88 170c36  next state from the collision result
        PULS   A,B,DP,X,Y,U,PC          ; BF8B 35fe

* First frame of a state: b7 = initialised, run the set-up, clear the timers
item4_state_begin
        LDA    <$1B,X                   ; BF8D a6881b
        BMI    loc_BFA6                 ; BF90 2b14  already initialised
        ORA    #$80                     ; BF92 8a80
        STA    <$1B,X                   ; BF94 a7881b
        ANDA   #$7F                     ; BF97 847f  state number
        LSLA                            ; BF99 48
        LDY    #item4_begin_tbl         ; BF9A 108ebfa7
        JSR    [A,Y]                    ; BF9E adb6  set-up routine
        CLR    <$19,X                   ; BFA0 6f8819  step and timer start at 0
        CLR    <$18,X                   ; BFA3 6f8818
loc_BFA6
        RTS                             ; BFA6 39

* state set-up routines, states 0-$13
item4_begin_tbl
        FDB    item4_begin_stop         ; BFA7
        FDB    item4_begin_eject        ; BFA9
        FDB    item4_begin_throw        ; BFAB
        FDB    item4_begin_none         ; BFAD
        FDB    item4_begin_none         ; BFAF
        FDB    item4_begin_rest         ; BFB1
        FDB    item4_begin_slide        ; BFB3
        FDB    item4_begin_rebound      ; BFB5
        FDB    item4_init_land          ; BFB7
        FDB    item4_init_belt          ; BFB9
        FDB    item4_init_belt_end      ; BFBB
        FDB    item4_init_fall          ; BFBD
        FDB    item4_begin_stop         ; BFBF
        FDB    item4_init_bounce1       ; BFC1
        FDB    item4_init_bounce2       ; BFC3
        FDB    item4_init_bounce3       ; BFC5
        FDB    item4_begin_none         ; BFC7
        FDB    item4_begin_none         ; BFC9
        FDB    item4_init_removed       ; BFCB
        FDB    item4_init_fast_slide    ; BFCD

* States 3, 4, $10, $11
item4_begin_none
        RTS                             ; BFCF 39  never run: states of dynamite and knife

* States 0 and $0C: motion mode 1, speed 0
item4_begin_stop
        LDA    ,X                       ; BFD0 a684
        ANDA   #$F0                     ; BFD2 84f0
        ORA    #$01                     ; BFD4 8a01  motion mode 1
        STA    ,X                       ; BFD6 a784
        CLR    <<$0E,X                  ; BFD8 6f0e
        RTS                             ; BFDA 39

* State 1, knocked loose: ballistic flight, parameter set 3
item4_begin_eject
        LDA    #$03                     ; BFDB 8603  launch entry 3: X 2.00, up 6.00, gravity 0.50
        LBSR   item_launch              ; BFDD 170d9c
        RTS                             ; BFE0 39

* State 2, thrown by its owner: ballistic flight, parameter set 4
item4_begin_throw
        LDA    #$04                     ; BFE1 8604  launch entry 4: X 3.50, up 2.00, gravity 1.00
        LBSR   item_launch              ; BFE3 170d96
        RTS                             ; BFE6 39

* State 5: stop
item4_begin_rest
        LBSR   item4_begin_stop         ; BFE7 17ffe6
        RTS                             ; BFEA 39

* State 6: move along the heading with speed $10
item4_begin_slide
        LDA    ,X                       ; BFEB a684
        ANDA   #$F0                     ; BFED 84f0
        ORA    #$01                     ; BFEF 8a01  motion mode 1
        STA    ,X                       ; BFF1 a784
        LDA    #$10                     ; BFF3 8610  speed $10 = 2 pixels per update
        STA    <<$0E,X                  ; BFF5 a70e
        RTS                             ; BFF7 39

* State 7: turn round, X speed $200 less, as at $BCE1; continues at $C000
item4_begin_rebound
        LEAS   <<-1,S                   ; BFF8 327f
        CLR    ,S                       ; BFFA 6fe4  ,S = 1 when it moved to the left
        LDA    <<$0F,X                  ; BFFC a60f
        BPL    loc_C009                 ; BFFE 2a09  it moves to the right
        LDD    #$0000                   ; C000 cc0000  it flew to the left: absolute value of the speed
        SUBD   <<$0F,X                  ; C003 a30f  absolute value of the speed
        STD    <<$0F,X                  ; C005 ed0f
        INC    ,S                       ; C007 6ce4  remember that the speed was negative
loc_C009
        LDD    <<$0F,X                  ; C009 ec0f  speed without its sign, 1/256 pixel
        SUBD   #$0200                   ; C00B 830200  2.00 pixels per update slower
        BPL    loc_C013                 ; C00E 2a03  still positive: use it
        LDD    #$0100                   ; C010 cc0100  but keep at least 1.00: only when it hits a second wall
loc_C013
        STD    <<$0F,X                  ; C013 ed0f
        LDA    ,S                       ; C015 a6e4  was negative: leave it positive, was positive: negate, so the direction is reversed
        BNE    loc_C020                 ; C017 2607
        LDD    #$0000                   ; C019 cc0000
        SUBD   <<$0F,X                  ; C01C a30f
        STD    <<$0F,X                  ; C01E ed0f
loc_C020
        LEAS   <<1,S                    ; C020 3261
        LDA    <<3,X                    ; C022 a603  the picture turns too
        EORA   #$80                     ; C024 8880
        STA    <<3,X                    ; C026 a703
        RTS                             ; C028 39

* State 8: same start as state 6. Nothing leads here, see item4_land
item4_init_land
        LBSR   item4_begin_slide        ; C029 17ffbf
        RTS                             ; C02C 39

* State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item4_init_belt
        LDA    ,X                       ; C02D a684
        ANDA   #$F0                     ; C02F 84f0
        ORA    #$01                     ; C031 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C033 a784
        LDA    #$04                     ; C035 8604  speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        STA    <<$0E,X                  ; C037 a70e  0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        LDA    #$40                     ; C039 8640  angle $40 = +X, the direction of the belt
        STA    <<$0D,X                  ; C03B a70d
        RTS                             ; C03D 39

* State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
* so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item4_init_belt_end
        LDA    #$11                     ; C03E 8611  4.00 forward; not reached, boxes exist only in mission 2
        LBSR   item_launch              ; C040 170d39
        RTS                             ; C043 39

* State $0B: straight fall, launch entry $10
item4_init_fall
        LDA    #$10                     ; C044 8610  a box kicked over the edge of the upper floor: straight down, gravity 1.00
        LBSR   item_launch              ; C046 170d33
        RTS                             ; C049 39

* State $0D: bounce, Z speed = -Z speed - 6.00, with sound $8A
item4_init_bounce1
        LDA    #$8A                     ; C04A 868a  sound of the first contact
        LBSR   far_sound_play           ; C04C 173e67
        LDD    #$0000                   ; C04F cc0000
        SUBD   <$11,X                   ; C052 a38811  reverse the Z speed: up again
        STD    <$11,X                   ; C055 ed8811
        SUBD   #$0600                   ; C058 830600  loses 6.00 pixels per update
        STD    <$11,X                   ; C05B ed8811
        RTS                             ; C05E 39

* State $0E: bounce, Z speed = -Z speed - 2.00
item4_init_bounce2
        LDD    #$0000                   ; C05F cc0000
        SUBD   <$11,X                   ; C062 a38811  reverse the Z speed: up again
        STD    <$11,X                   ; C065 ed8811
        SUBD   #$0200                   ; C068 830200  loses 2.00 pixels per update
        STD    <$11,X                   ; C06B ed8811
        RTS                             ; C06E 39

* State $0F: bounce, Z speed = -Z speed - 2.00
item4_init_bounce3
        LDD    #$0000                   ; C06F cc0000
        SUBD   <$11,X                   ; C072 a38811  reverse the Z speed: up again
        STD    <$11,X                   ; C075 ed8811
        SUBD   #$0200                   ; C078 830200  loses 2.00 pixels per update
        STD    <$11,X                   ; C07B ed8811
        RTS                             ; C07E 39

* State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item4_init_removed
        LDA    #$11                     ; C07F 8611  4.00 forward, no Z speed, gravity 1.00
        LBSR   item_launch              ; C081 170cf8
        RTS                             ; C084 39

* State $13: like state 6 but speed $30
item4_init_fast_slide
        LDA    ,X                       ; C085 a684
        ANDA   #$F0                     ; C087 84f0
        ORA    #$01                     ; C089 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C08B a784
        LDA    #$30                     ; C08D 8630  speed $30 = 6 pixels per update
        STA    <<$0E,X                  ; C08F a70e  6 pixels per update
        RTS                             ; C091 39

* Box (kind 4): run the per-update handler of the state, then apply the facing to the pose
item4_animate
        LDA    <$1B,X                   ; C092 a6881b
        ANDA   #$7F                     ; C095 847f  without the set-up flag
        LSLA                            ; C097 48
        LDY    #item4_state_tbl         ; C098 108ec0a9
        JSR    [A,Y]                    ; C09C adb6  stores the pose in +2
        LDA    <<3,X                    ; C09E a603  facing: b7 = to the left
        BPL    loc_C0A8                 ; C0A0 2a06
        LDA    <<2,X                    ; C0A2 a602
        EORA   #$80                     ; C0A4 8880  mirror the picture
        STA    <<2,X                    ; C0A6 a702
loc_C0A8
        RTS                             ; C0A8 39

* Box (kind 4): per-update handlers, states 0-$13; the init handlers are at $BFA7
item4_state_tbl
        FDB    item4_held               ; C0A9
        FDB    item4_eject              ; C0AB
        FDB    item4_throw              ; C0AD
        FDB    item4_state_nop          ; C0AF
        FDB    item4_state_nop          ; C0B1
        FDB    item4_rest               ; C0B3
        FDB    item4_slide              ; C0B5
        FDB    item4_rebound            ; C0B7
        FDB    item4_land               ; C0B9
        FDB    item4_belt               ; C0BB
        FDB    item4_belt               ; C0BD
        FDB    item4_fall               ; C0BF
        FDB    item_vanish              ; C0C1
        FDB    item4_bounce1            ; C0C3
        FDB    item4_bounce2            ; C0C5
        FDB    item4_bounce3            ; C0C7
        FDB    item4_state_nop          ; C0C9
        FDB    item4_state_nop          ; C0CB
        FDB    item4_removed            ; C0CD
        FDB    item4_slide              ; C0CF

* States 3, 4, $10, $11: nothing
item4_state_nop
        RTS                             ; C0D1 39  never set for a box

* State 0: follow the hand of the holder
item4_held
        LBSR   item_follow_holder       ; C0D2 170d63
        RTS                             ; C0D5 39

* State 1: knocked or dropped out of the hand
* Pose from the first table by step +$18, held for the updates in the second table
item4_eject
        LDY    #item4_eject_poses       ; C0D6 108ec0f9
        LDB    <$18,X                   ; C0DA e68818  index of the pose
        LDA    B,Y                      ; C0DD a6a5
        STA    <<2,X                    ; C0DF a702
        INC    <$19,X                   ; C0E1 6c8819  updates spent on this pose
        LDY    #item4_eject_times       ; C0E4 108ec0fb
        LDA    <$18,X                   ; C0E8 a68818
        LDB    <$19,X                   ; C0EB e68819
        CMPB   A,Y                      ; C0EE e1a6
        BCS    loc_C0F8                 ; C0F0 2506  its time is not over
        CLR    <$19,X                   ; C0F2 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C0F5 6c8818
loc_C0F8
        RTS                             ; C0F8 39
item4_eject_poses
        FCB    $01,$01                  ; C0F9  pose per step, b7 = mirrored
item4_eject_times
        FCB    $FF,$FF                  ; C0FB  updates per step, $FF = stay on the last step

* State 2: thrown
* Pose from the first table by step +$18, held for the updates in the second table
item4_throw
        LDY    #item4_throw_poses       ; C0FD 108ec120
        LDB    <$18,X                   ; C101 e68818  index of the pose
        LDA    B,Y                      ; C104 a6a5
        STA    <<2,X                    ; C106 a702
        INC    <$19,X                   ; C108 6c8819  updates spent on this pose
        LDY    #item4_throw_times       ; C10B 108ec122
        LDA    <$18,X                   ; C10F a68818
        LDB    <$19,X                   ; C112 e68819
        CMPB   A,Y                      ; C115 e1a6
        BCS    loc_C11F                 ; C117 2506  its time is not over
        INC    <$18,X                   ; C119 6c8818  not reached: the time of the pose is $FF
        CLR    <$19,X                   ; C11C 6f8819
loc_C11F
        RTS                             ; C11F 39
item4_throw_poses
        FCB    $01,$01                  ; C120  pose per step, b7 = mirrored
item4_throw_times
        FCB    $FF,$FF                  ; C122  updates per step, $FF = stay on the last step

* State 5: lies on the floor, pose 0
item4_rest
        LDA    #$00                     ; C124 8600
        STA    <<2,X                    ; C126 a702
        RTS                             ; C128 39

* States 6 and $13: slide along the floor, slowing down, then rest
* The item rests after 16 updates even if some speed is left
item4_slide
        LDA    <<$0E,X                  ; C129 a60e  polar speed, 8 = 1 pixel per update
        BEQ    loc_C139                 ; C12B 270c  stands already
        LDA    <frame_count             ; C12D 9651
        ANDA   #$04                     ; C12F 8404  slow down by 2 only while frame counter bit 2 is set
        BEQ    loc_C139                 ; C131 2706
        LDA    <<$0E,X                  ; C133 a60e
        SUBA   #$02                     ; C135 8002
        STA    <<$0E,X                  ; C137 a70e  6 -> 0 in 24 updates at most
loc_C139
        LDA    #$00                     ; C139 8600
        STA    <<2,X                    ; C13B a702
        INC    <$19,X                   ; C13D 6c8819  updates since the slide began
        LDA    <$19,X                   ; C140 a68819
        CMPA   #$10                     ; C143 8110  16 updates = 32 frames
        BCS    loc_C14C                 ; C145 2505
        LDA    #$05                     ; C147 8605  rest
        STA    <$1B,X                   ; C149 a7881b
loc_C14C
        RTS                             ; C14C 39

* State 7: thrown back from a wall
* Pose from the first table by step +$18, held for the updates in the second table
item4_rebound
        LDY    #item4_rebound_poses     ; C14D 108ec170
        LDB    <$18,X                   ; C151 e68818  index of the pose
        LDA    B,Y                      ; C154 a6a5
        STA    <<2,X                    ; C156 a702
        INC    <$19,X                   ; C158 6c8819  updates spent on this pose
        LDY    #item4_rebound_times     ; C15B 108ec174
        LDB    <$18,X                   ; C15F e68818
        LDA    <$19,X                   ; C162 a68819
        CMPA   B,Y                      ; C165 a1a5
        BCS    loc_C16F                 ; C167 2506  its time is not over
        CLR    <$19,X                   ; C169 6f8819  next pose
        INC    <$18,X                   ; C16C 6c8818
loc_C16F
        RTS                             ; C16F 39
item4_rebound_poses
        FCB    $02,$03,$04,$04          ; C170  pose per step, b7 = mirrored
item4_rebound_times
        FCB    $04,$04,$FF,$FF          ; C174  updates per step, $FF = stay on the last step

* State 8: 3 poses of 4 updates, then rest. Nothing leads here: a box bounces instead of landing (item_check_floor)
item4_land
        LDY    #item4_land_poses        ; C178 108ec1a0  three tilted pictures
        LDB    <$18,X                   ; C17C e68818  index of the pose
        LDA    B,Y                      ; C17F a6a5
        STA    <<2,X                    ; C181 a702
        INC    <$19,X                   ; C183 6c8819
        LDA    <$19,X                   ; C186 a68819
        CMPA   #$04                     ; C189 8104
        BCS    loc_C19F                 ; C18B 2512  4 updates for each
        CLR    <$19,X                   ; C18D 6f8819
        INC    <$18,X                   ; C190 6c8818  next picture
        LDA    <$18,X                   ; C193 a68818
        CMPA   #$03                     ; C196 8103
        BCS    loc_C19F                 ; C198 2505
        LDA    #$05                     ; C19A 8605  rest
        STA    <$1B,X                   ; C19C a7881b
loc_C19F
        RTS                             ; C19F 39
item4_land_poses
        FCB    $82,$83,$84              ; C1A0  pose per step, b7 = mirrored

* States 9 and $0A: pose 0
item4_belt
        LDA    #$00                     ; C1A3 8600  closed box on the conveyor
        STA    <<2,X                    ; C1A5 a702
        RTS                             ; C1A7 39

* State $0B: pose 0
item4_fall
        LDA    #$00                     ; C1A8 8600  closed box falling
        STA    <<2,X                    ; C1AA a702
        RTS                             ; C1AC 39

* State $0D: bounce 1
* Pose from the first table by step +$18, held for the updates in the second table
item4_bounce1
        LDY    #item4_bounce1_poses     ; C1AD 108ec1d0
        LDB    <$18,X                   ; C1B1 e68818  index of the pose
        LDA    B,Y                      ; C1B4 a6a5
        STA    <<2,X                    ; C1B6 a702
        INC    <$19,X                   ; C1B8 6c8819  updates spent on this pose
        LDY    #item4_bounce1_times     ; C1BB 108ec1d2
        LDB    <$18,X                   ; C1BF e68818
        LDA    <$19,X                   ; C1C2 a68819
        CMPA   B,Y                      ; C1C5 a1a5
        BCS    loc_C1CF                 ; C1C7 2506  its time is not over
        CLR    <$19,X                   ; C1C9 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C1CC 6c8818
loc_C1CF
        RTS                             ; C1CF 39
item4_bounce1_poses
        FCB    $03,$03                  ; C1D0  pose per step, b7 = mirrored
item4_bounce1_times
        FCB    $FF,$FF                  ; C1D2  updates per step, $FF = stay on the last step

* State $0E: bounce 2
* Pose from the first table by step +$18, held for the updates in the second table
item4_bounce2
        LDY    #item4_bounce2_poses     ; C1D4 108ec1f7
        LDB    <$18,X                   ; C1D8 e68818  index of the pose
        LDA    B,Y                      ; C1DB a6a5
        STA    <<2,X                    ; C1DD a702
        INC    <$19,X                   ; C1DF 6c8819  updates spent on this pose
        LDY    #item4_bounce2_times     ; C1E2 108ec1f9
        LDB    <$18,X                   ; C1E6 e68818
        LDA    <$19,X                   ; C1E9 a68819
        CMPA   B,Y                      ; C1EC a1a5
        BCS    loc_C1F6                 ; C1EE 2506  its time is not over
        CLR    <$19,X                   ; C1F0 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C1F3 6c8818
loc_C1F6
        RTS                             ; C1F6 39
item4_bounce2_poses
        FCB    $02,$02                  ; C1F7  pose per step, b7 = mirrored
item4_bounce2_times
        FCB    $FF,$FF                  ; C1F9  updates per step, $FF = stay on the last step

* State $0F: bounce 3
* Pose from the first table by step +$18, held for the updates in the second table
item4_bounce3
        LDY    #item4_bounce3_poses     ; C1FB 108ec21e
        LDB    <$18,X                   ; C1FF e68818  index of the pose
        LDA    B,Y                      ; C202 a6a5
        STA    <<2,X                    ; C204 a702
        INC    <$19,X                   ; C206 6c8819  updates spent on this pose
        LDY    #item4_bounce3_times     ; C209 108ec220
        LDB    <$18,X                   ; C20D e68818
        LDA    <$19,X                   ; C210 a68819
        CMPA   B,Y                      ; C213 a1a5
        BCS    loc_C21D                 ; C215 2506  its time is not over
        CLR    <$19,X                   ; C217 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C21A 6c8818
loc_C21D
        RTS                             ; C21D 39
item4_bounce3_poses
        FCB    $00,$00                  ; C21E  pose per step, b7 = mirrored
item4_bounce3_times
        FCB    $FF,$FF                  ; C220  updates per step, $FF = stay on the last step

* State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item4_removed
        LDA    #$00                     ; C222 8600  not reached, see the head
        STA    <<2,X                    ; C224 a702
        INC    <$19,X                   ; C226 6c8819  updates in this state
        LDA    <$19,X                   ; C229 a68819
        CMPA   #$04                     ; C22C 8104  4 updates
        BCS    loc_C232                 ; C22E 2502
        CLR    ,X                       ; C230 6f84  free the record
loc_C232
        RTS                             ; C232 39

* Rock (kind 3, sprite type $0E): one update of the record. Two rocks lie in section 3 and three in section 4 of mission 3 (index 2).
* In: X = item record. Called by items_update for every second frame, so "update" in this file means 2 frames.
item3_update
        PSHS   U,Y,X,DP,B,A             ; C233 347e
        LBSR   item3_state_init         ; C235 17000b  new state: set-up
        LBSR   item_move                ; C238 1708ef  move and test the map (not when held or at rest)
        LBSR   item3_animate            ; C23B 1700fc  pose for the state, may change the state
        LBSR   item_next_state          ; C23E 170980  state change by floor, wall, belt, edge and water
        PULS   A,B,DP,X,Y,U,PC          ; C241 35fe

* Rock (kind 3): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item3_state_init
        LDA    <$1B,X                   ; C243 a6881b  state; b7 = already set up
        BMI    loc_C25C                 ; C246 2b14  the state is not new
        ORA    #$80                     ; C248 8a80  mark it as set up
        STA    <$1B,X                   ; C24A a7881b
        ANDA   #$7F                     ; C24D 847f
        LSLA                            ; C24F 48  two bytes per table entry
        LDY    #item3_init_tbl          ; C250 108ec25d
        JSR    [A,Y]                    ; C254 adb6  motion mode, speed and sound of the new state
        CLR    <$19,X                   ; C256 6f8819  updates spent on this pose
        CLR    <$18,X                   ; C259 6f8818  index of the pose
loc_C25C
        RTS                             ; C25C 39

* Rock (kind 3): init handlers by state
item3_init_tbl
        FDB    item3_init_ground        ; C25D
        FDB    item3_init_eject         ; C25F
        FDB    item3_init_throw         ; C261
        FDB    item3_init_nop           ; C263
        FDB    item3_init_nop           ; C265
        FDB    item3_init_ground        ; C267
        FDB    item3_init_roll          ; C269
        FDB    item3_init_rebound       ; C26B
        FDB    item3_init_ground        ; C26D
        FDB    item3_init_belt          ; C26F
        FDB    item3_init_belt_end      ; C271
        FDB    item3_init_fall          ; C273
        FDB    item3_init_ground        ; C275
        FDB    item3_init_bounce1       ; C277
        FDB    item3_init_bounce2       ; C279
        FDB    item3_init_bounce3       ; C27B
        FDB    $0000,$0000,$0000        ; C27D  states $10-$12 have no handler for this kind
        FDB    item3_init_fast_roll     ; C283  state $13

* States 3 and 4: nothing
item3_init_nop
        RTS                             ; C285 39  states 3 and 4 are never set for a rock

* States 0, 5, 8, $0C: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item3_init_ground
        LDA    ,X                       ; C286 a684
        ANDA   #$F0                     ; C288 84f0  keep the flags, replace the motion mode
        ORA    #$01                     ; C28A 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C28C a784
        CLR    <<$0E,X                  ; C28E 6f0e  speed 0: stands still
        RTS                             ; C290 39

* State 1: knocked or dropped out of the hand, launch entry 6
item3_init_eject
        LDA    #$06                     ; C291 8606  2.00 forward, 6.00 up, heavier than the box
        LBSR   item_launch              ; C293 170ae6
        RTS                             ; C296 39

* State 2: thrown, launch entry 7
item3_init_throw
        LDA    #$07                     ; C297 8607  4.00 forward, 2.00 up
        LBSR   item_launch              ; C299 170ae0
        RTS                             ; C29C 39

* State 6: move along the floor, motion mode 1 at speed $18
item3_init_roll
        LDA    ,X                       ; C29D a684
        ANDA   #$F0                     ; C29F 84f0
        ORA    #$01                     ; C2A1 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C2A3 a784
        LDA    #$18                     ; C2A5 8618  speed $18 = 3 pixels per update
        STA    <<$0E,X                  ; C2A7 a70e
        RTS                             ; C2A9 39

* State 7: after a wall contact reduce the X speed and turn the item around
item3_init_rebound
        LEAS   <<-1,S                   ; C2AA 327f
        CLR    ,S                       ; C2AC 6fe4
        LDA    <<$0F,X                  ; C2AE a60f  X speed, 1/256 pixel
        BPL    loc_C2BB                 ; C2B0 2a09
        LDD    #$0000                   ; C2B2 cc0000  it flew to the left
        SUBD   <<$0F,X                  ; C2B5 a30f  absolute value of the speed
        STD    <<$0F,X                  ; C2B7 ed0f
        INC    ,S                       ; C2B9 6ce4  remember that the speed was negative
loc_C2BB
        LDD    <<$0F,X                  ; C2BB ec0f
        SUBD   #$0200                   ; C2BD 830200  2.00 pixels per update slower
        BPL    loc_C2C5                 ; C2C0 2a03  still positive: use it
        LDD    #$0100                   ; C2C2 cc0100  but keep at least 1.00
loc_C2C5
        STD    <<$0F,X                  ; C2C5 ed0f
        LDA    ,S                       ; C2C7 a6e4  was negative: leave it positive, was positive: negate, so the direction is reversed
        BNE    loc_C2D2                 ; C2C9 2607
        LDD    #$0000                   ; C2CB cc0000
        SUBD   <<$0F,X                  ; C2CE a30f
        STD    <<$0F,X                  ; C2D0 ed0f
loc_C2D2
        LEAS   <<1,S                    ; C2D2 3261
        LDA    <<3,X                    ; C2D4 a603  turn the item around
        EORA   #$80                     ; C2D6 8880
        STA    <<3,X                    ; C2D8 a703
        RTS                             ; C2DA 39

* State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item3_init_belt
        LDA    ,X                       ; C2DB a684  rocks lie only in mission 3, where there is no conveyor: not reached
        ANDA   #$F0                     ; C2DD 84f0
        ORA    #$01                     ; C2DF 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C2E1 a784
        LDA    #$04                     ; C2E3 8604  speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        STA    <<$0E,X                  ; C2E5 a70e
        LDA    #$40                     ; C2E7 8640  angle $40 = +X, the direction of the belt
        STA    <<$0D,X                  ; C2E9 a70d
        RTS                             ; C2EB 39

* State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
* so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item3_init_belt_end
        LDA    #$11                     ; C2EC 8611  rocks lie behind the bridge of mission 3: not reached unless carried back
        LBSR   item_launch              ; C2EE 170a8b
        RTS                             ; C2F1 39

* State $0B: straight fall, launch entry $10
item3_init_fall
        LDA    #$10                     ; C2F2 8610  kicked over the edge of the upper way
        LBSR   item_launch              ; C2F4 170a85
        RTS                             ; C2F7 39

* State $0D: bounce, Z speed = -Z speed - 8.00, with sound $85
item3_init_bounce1
        LDA    #$85                     ; C2F8 8685  sound of the first contact
        LBSR   far_sound_play           ; C2FA 173bb9
        LDD    #$0000                   ; C2FD cc0000
        SUBD   <$11,X                   ; C300 a38811  reverse the Z speed: up again
        STD    <$11,X                   ; C303 ed8811
        SUBD   #$0800                   ; C306 830800  loses 8.00 pixels per update, a rock hardly jumps
        STD    <$11,X                   ; C309 ed8811
        RTS                             ; C30C 39

* State $0E: bounce, Z speed = -Z speed - 2.00
item3_init_bounce2
        LDD    #$0000                   ; C30D cc0000
        SUBD   <$11,X                   ; C310 a38811  reverse the Z speed: up again
        STD    <$11,X                   ; C313 ed8811
        SUBD   #$0200                   ; C316 830200  loses 2.00 pixels per update
        STD    <$11,X                   ; C319 ed8811
        RTS                             ; C31C 39

* State $0F: bounce, Z speed = -Z speed - 2.00
item3_init_bounce3
        LDD    #$0000                   ; C31D cc0000
        SUBD   <$11,X                   ; C320 a38811  reverse the Z speed: up again
        STD    <$11,X                   ; C323 ed8811
        SUBD   #$0200                   ; C326 830200  loses 2.00 pixels per update
        STD    <$11,X                   ; C329 ed8811
        RTS                             ; C32C 39

* State $13: like state 6 but speed $30
item3_init_fast_roll
        LDA    ,X                       ; C32D a684
        ANDA   #$F0                     ; C32F 84f0
        ORA    #$01                     ; C331 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C333 a784
        LDA    #$30                     ; C335 8630  speed $30 = 6 pixels per update
        STA    <<$0E,X                  ; C337 a70e
        RTS                             ; C339 39

* Rock (kind 3): run the per-update handler of the state, then apply the facing to the pose
item3_animate
        LDA    <$1B,X                   ; C33A a6881b
        ANDA   #$7F                     ; C33D 847f  without the set-up flag
        LSLA                            ; C33F 48
        LDY    #item3_state_tbl         ; C340 108ec351
        JSR    [A,Y]                    ; C344 adb6  stores the pose in +2
        LDA    <<3,X                    ; C346 a603  facing: b7 = to the left
        BPL    loc_C350                 ; C348 2a06
        LDA    <<2,X                    ; C34A a602
        EORA   #$80                     ; C34C 8880  mirror the picture
        STA    <<2,X                    ; C34E a702
loc_C350
        RTS                             ; C350 39

* Rock (kind 3): per-update handlers by state
item3_state_tbl
        FDB    item3_held               ; C351
        FDB    item3_eject              ; C353
        FDB    item3_throw              ; C355
        FDB    item3_state_nop          ; C357
        FDB    item3_state_nop          ; C359
        FDB    item3_rest               ; C35B
        FDB    item3_roll               ; C35D
        FDB    item3_rebound            ; C35F
        FDB    item3_land               ; C361
        FDB    item3_belt               ; C363
        FDB    item3_belt               ; C365
        FDB    item3_fall               ; C367
        FDB    item_vanish              ; C369
        FDB    item3_bounce1            ; C36B
        FDB    item3_bounce2            ; C36D
        FDB    item3_bounce3            ; C36F
        FDB    $0000,$0000,$0000        ; C371  states $10-$12 have no handler for this kind
        FDB    item3_roll               ; C377  state $13

* States 3 and 4: nothing
item3_state_nop
        RTS                             ; C379 39  states 3 and 4 are never set for a rock

* State 0: follow the hand of the holder
item3_held
        LBSR   item_follow_holder       ; C37A 170abb
        RTS                             ; C37D 39

* State 1: knocked or dropped out of the hand
* Pose from the first table by step +$18, held for the updates in the second table
item3_eject
        LDY    #item3_eject_poses       ; C37E 108ec3a1
        LDB    <$18,X                   ; C382 e68818  index of the pose
        LDA    B,Y                      ; C385 a6a5
        STA    <<2,X                    ; C387 a702
        INC    <$19,X                   ; C389 6c8819  updates spent on this pose
        LDY    #item3_eject_times       ; C38C 108ec3a3
        LDA    <$18,X                   ; C390 a68818
        LDB    <$19,X                   ; C393 e68819
        CMPB   A,Y                      ; C396 e1a6
        BCS    loc_C3A0                 ; C398 2506  its time is not over
        CLR    <$19,X                   ; C39A 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C39D 6c8818
loc_C3A0
        RTS                             ; C3A0 39
item3_eject_poses
        FCB    $04,$04                  ; C3A1  pose per step, b7 = mirrored
item3_eject_times
        FCB    $FF,$FF                  ; C3A3  updates per step, $FF = stay on the last step

* State 2: thrown
* Pose from the first table by step +$18, held for the updates in the second table
item3_throw
        LDY    #item3_throw_poses       ; C3A5 108ec3c8
        LDB    <$18,X                   ; C3A9 e68818  index of the pose
        LDA    B,Y                      ; C3AC a6a5
        STA    <<2,X                    ; C3AE a702
        INC    <$19,X                   ; C3B0 6c8819  updates spent on this pose
        LDY    #item3_throw_times       ; C3B3 108ec3ca
        LDA    <$18,X                   ; C3B7 a68818
        LDB    <$19,X                   ; C3BA e68819
        CMPB   A,Y                      ; C3BD e1a6
        BCS    loc_C3C7                 ; C3BF 2506  its time is not over
        CLR    <$19,X                   ; C3C1 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C3C4 6c8818
loc_C3C7
        RTS                             ; C3C7 39
item3_throw_poses
        FCB    $04,$04                  ; C3C8  pose per step, b7 = mirrored
item3_throw_times
        FCB    $FF,$FF                  ; C3CA  updates per step, $FF = stay on the last step

* State 5: lies on the floor, pose 4
item3_rest
        LDA    #$04                     ; C3CC 8604  rock at rest
        STA    <<2,X                    ; C3CE a702
        RTS                             ; C3D0 39

* States 6 and $13: 3 poses of 4 updates while slowing down, then rest
item3_roll
        LDA    <<$0E,X                  ; C3D1 a60e  polar speed, 8 = 1 pixel per update
        BEQ    loc_C3E1                 ; C3D3 270c  stands already
        LDA    <frame_count             ; C3D5 9651
        ANDA   #$04                     ; C3D7 8404  slow down by 2 only while frame counter bit 2 is set
        BEQ    loc_C3E1                 ; C3D9 2706
        LDA    <<$0E,X                  ; C3DB a60e
        SUBA   #$02                     ; C3DD 8002
        STA    <<$0E,X                  ; C3DF a70e
loc_C3E1
        LDY    #item3_roll_poses        ; C3E1 108ec409
        LDB    <$18,X                   ; C3E5 e68818  index of the pose, 0-2
        LDA    B,Y                      ; C3E8 a6a5
        STA    <<2,X                    ; C3EA a702
        INC    <$19,X                   ; C3EC 6c8819  updates spent on this pose
        LDA    <$19,X                   ; C3EF a68819
        CMPA   #$04                     ; C3F2 8104
        BCS    loc_C408                 ; C3F4 2512  its time is not over
        CLR    <$19,X                   ; C3F6 6f8819
        INC    <$18,X                   ; C3F9 6c8818  next pose
        LDA    <$18,X                   ; C3FC a68818
        CMPA   #$03                     ; C3FF 8103
        BCS    loc_C408                 ; C401 2505  not all three shown
        LDA    #$05                     ; C403 8605  rest
        STA    <$1B,X                   ; C405 a7881b
loc_C408
        RTS                             ; C408 39
item3_roll_poses
        FCB    $00,$01,$02              ; C409

* State 7: thrown back from a wall
* Pose from the first table by step +$18, held for the updates in the second table
item3_rebound
        LDY    #item3_rebound_poses     ; C40C 108ec42f  not seen in the runs: no rock met a wall
        LDB    <$18,X                   ; C410 e68818  index of the pose
        LDA    B,Y                      ; C413 a6a5
        STA    <<2,X                    ; C415 a702
        INC    <$19,X                   ; C417 6c8819  updates spent on this pose
        LDY    #item3_rebound_times     ; C41A 108ec431
        LDB    <$18,X                   ; C41E e68818
        LDA    <$19,X                   ; C421 a68819
        CMPA   B,Y                      ; C424 a1a5
        BCS    loc_C42E                 ; C426 2506  its time is not over
        CLR    <$19,X                   ; C428 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C42B 6c8818
loc_C42E
        RTS                             ; C42E 39
item3_rebound_poses
        FCB    $04,$04                  ; C42F  pose per step, b7 = mirrored
item3_rebound_times
        FCB    $FF,$FF                  ; C431  updates per step, $FF = stay on the last step

* State 8: goes on to state 6 at once. Nothing leads here: a rock bounces instead of landing (item_check_floor)
item3_land
        LDA    #$06                     ; C433 8606  roll
        STA    <$1B,X                   ; C435 a7881b
        RTS                             ; C438 39

* States 9 and $0A: pose 4
item3_belt
        LDA    #$04                     ; C439 8604  rock at rest
        STA    <<2,X                    ; C43B a702
        RTS                             ; C43D 39

* State $0B: pose 4; the record is freed after 4 updates, so a rock that rolls over an edge vanishes in the air. Box and drum land instead
item3_fall
        LDA    #$04                     ; C43E 8604  rock at rest
        STA    <<2,X                    ; C440 a702
        INC    <$19,X                   ; C442 6c8819  updates in this state
        LDA    <$19,X                   ; C445 a68819
        CMPA   #$04                     ; C448 8104  4 updates
        BCS    loc_C44E                 ; C44A 2502  not yet
        CLR    ,X                       ; C44C 6f84  free the record: the rock never reaches the floor below
loc_C44E
        RTS                             ; C44E 39

* State $0D: bounce 1
* Pose from the first table by step +$18, held for the updates in the second table
item3_bounce1
        LDY    #item3_bounce1_poses     ; C44F 108ec472
        LDB    <$18,X                   ; C453 e68818  index of the pose
        LDA    B,Y                      ; C456 a6a5
        STA    <<2,X                    ; C458 a702
        INC    <$19,X                   ; C45A 6c8819  updates spent on this pose
        LDY    #item3_bounce1_times     ; C45D 108ec475
        LDB    <$18,X                   ; C461 e68818
        LDA    <$19,X                   ; C464 a68819
        CMPA   B,Y                      ; C467 a1a5
        BCS    loc_C471                 ; C469 2506  its time is not over
        CLR    <$19,X                   ; C46B 6f8819  next pose
        INC    <$18,X                   ; C46E 6c8818
loc_C471
        RTS                             ; C471 39
item3_bounce1_poses
        FCB    $04,$01,$01              ; C472  pose per step, b7 = mirrored
item3_bounce1_times
        FCB    $04,$FF,$FF              ; C475  updates per step, $FF = stay on the last step

* State $0E: bounce 2
* Pose from the first table by step +$18, held for the updates in the second table
item3_bounce2
        LDY    #item3_bounce2_poses     ; C478 108ec49b
        LDB    <$18,X                   ; C47C e68818  index of the pose
        LDA    B,Y                      ; C47F a6a5
        STA    <<2,X                    ; C481 a702
        INC    <$19,X                   ; C483 6c8819  updates spent on this pose
        LDY    #item3_bounce2_times     ; C486 108ec49d
        LDB    <$18,X                   ; C48A e68818
        LDA    <$19,X                   ; C48D a68819
        CMPA   B,Y                      ; C490 a1a5
        BCS    loc_C49A                 ; C492 2506  its time is not over
        CLR    <$19,X                   ; C494 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C497 6c8818
loc_C49A
        RTS                             ; C49A 39
item3_bounce2_poses
        FCB    $01,$01                  ; C49B  pose per step, b7 = mirrored
item3_bounce2_times
        FCB    $FF,$FF                  ; C49D  updates per step, $FF = stay on the last step

* State $0F: bounce 3
* Pose from the first table by step +$18, held for the updates in the second table
item3_bounce3
        LDY    #item3_bounce3_poses     ; C49F 108ec4c2
        LDB    <$18,X                   ; C4A3 e68818  index of the pose
        LDA    B,Y                      ; C4A6 a6a5
        STA    <<2,X                    ; C4A8 a702
        INC    <$19,X                   ; C4AA 6c8819  updates spent on this pose
        LDY    #item3_bounce3_times     ; C4AD 108ec4c4
        LDB    <$18,X                   ; C4B1 e68818
        LDA    <$19,X                   ; C4B4 a68819
        CMPA   B,Y                      ; C4B7 a1a5
        BCS    loc_C4C1                 ; C4B9 2506  its time is not over
        CLR    <$19,X                   ; C4BB 6f8819  not reached: the time of the pose is $FF
        INC    <$18,X                   ; C4BE 6c8818
loc_C4C1
        RTS                             ; C4C1 39
item3_bounce3_poses
        FCB    $01,$01                  ; C4C2  pose per step, b7 = mirrored
item3_bounce3_times
        FCB    $FF,$FF                  ; C4C4  updates per step, $FF = stay on the last step

* Throwing knife (kind 6, sprite type $0F): one update of the record, X = item.
* Thrown it flies in a straight line and spins. Enemies throw a knife only while item6_free_n is 0, that is while no other knife is loose.
item6_update
        PSHS   U,Y,X,DP,B,A             ; C4C6 347e
        LBSR   item6_state_init         ; C4C8 17000b  new state: set-up
        LBSR   item_move                ; C4CB 17065c  move and test the map (not when held or at rest)
        LBSR   item6_animate            ; C4CE 17009a  pose for the state, may change the state
        LBSR   item_next_state          ; C4D1 1706ed  state change by floor, wall, belt, edge and water
        PULS   A,B,DP,X,Y,U,PC          ; C4D4 35fe

* Knife (kind 6): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item6_state_init
        LDA    <$1B,X                   ; C4D6 a6881b  state; b7 = already set up
        BMI    loc_C4EF                 ; C4D9 2b14  the state is not new
        ORA    #$80                     ; C4DB 8a80  mark it as set up
        STA    <$1B,X                   ; C4DD a7881b
        ANDA   #$7F                     ; C4E0 847f
        LSLA                            ; C4E2 48  two bytes per table entry
        LDY    #item6_init_tbl          ; C4E3 108ec4f0
        JSR    [A,Y]                    ; C4E7 adb6  motion mode, speed and sound of the new state
        CLR    <$19,X                   ; C4E9 6f8819  updates spent on this pose
        CLR    <$18,X                   ; C4EC 6f8818  index of the pose
loc_C4EF
        RTS                             ; C4EF 39

* Knife (kind 6): init handlers by state
item6_init_tbl
        FDB    item6_init_ground        ; C4F0
        FDB    item6_init_eject         ; C4F2
        FDB    item6_init_throw         ; C4F4
        FDB    item6_init_ground        ; C4F6
        FDB    item6_init_nop           ; C4F8
        FDB    item6_init_ground        ; C4FA
        FDB    item6_init_nop           ; C4FC
        FDB    item6_init_rebound       ; C4FE
        FDB    item6_init_ground        ; C500
        FDB    item6_init_belt          ; C502
        FDB    item6_init_belt_end      ; C504
        FDB    item6_init_fall          ; C506
        FDB    item6_init_ground        ; C508
        FDB    item6_init_nop           ; C50A
        FDB    item6_init_nop           ; C50C
        FDB    item6_init_nop           ; C50E
        FDB    item6_init_nop           ; C510
        FDB    item6_init_ground        ; C512
        FDB    item6_init_removed       ; C514

* States 4, 6, $0D-$10: nothing
item6_init_nop
        RTS                             ; C516 39  never set for a knife

* States 0, 3, 5, 8, $0C, $11: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item6_init_ground
        LDA    ,X                       ; C517 a684
        ANDA   #$F0                     ; C519 84f0  keep the flags, replace the motion mode
        ORA    #$01                     ; C51B 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C51D a784
        CLR    <<$0E,X                  ; C51F 6f0e  speed 0: stands still
        RTS                             ; C521 39

* State 1: knocked out of the hand or deflected (b0:7D03), launch entry 9
item6_init_eject
        LDA    #$09                     ; C522 8609  2.00 forward, 6.00 up
        LBSR   item_launch              ; C524 170855
        RTS                             ; C527 39

* State 2: straight flight without gravity, speed $40, starting 16 lower
item6_init_throw
        LDA    ,X                       ; C528 a684  keep the flags, replace the motion mode
        ANDA   #$F0                     ; C52A 84f0
        ORA    #$01                     ; C52C 8a01  mode 1: a straight line at constant height
        STA    ,X                       ; C52E a784
        LDA    #$40                     ; C530 8640
        STA    <<$0E,X                  ; C532 a70e  speed $40 = 8 pixels per update
        LDD    <<8,X                    ; C534 ec08  Z of the hand
        SUBD   #$0010                   ; C536 830010  16 pixels lower: breast height
        STD    <<8,X                    ; C539 ed08
        RTS                             ; C53B 39

* State 7: turned around after a wall contact, launch entry $0A
item6_init_rebound
        LDA    <<3,X                    ; C53C a603
        EORA   #$80                     ; C53E 8880  turn around
        STA    <<3,X                    ; C540 a703
        LDA    #$0A                     ; C542 860a  entry of item_launch_tbl: 2.00 back, 6.00 up
        LBSR   item_launch              ; C544 170835
        RTS                             ; C547 39

* State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item6_init_belt
        LDA    ,X                       ; C548 a684
        ANDA   #$F0                     ; C54A 84f0
        ORA    #$01                     ; C54C 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C54E a784
        LDA    #$04                     ; C550 8604  speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        STA    <<$0E,X                  ; C552 a70e
        LDA    #$40                     ; C554 8640  angle $40 = +X, the direction of the belt
        STA    <<$0D,X                  ; C556 a70d
        RTS                             ; C558 39

* State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
* so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item6_init_belt_end
        LDA    #$11                     ; C559 8611  dropped at the end of the bridge in mission 3
        LBSR   item_launch              ; C55B 17081e
        RTS                             ; C55E 39

* State $0B: straight fall, launch entry $10
item6_init_fall
        LDA    #$10                     ; C55F 8610  not reached: a loose knife rests in state 5, which is never tested for a floor
        LBSR   item_launch              ; C561 170818
        RTS                             ; C564 39

* State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item6_init_removed
        LDA    #$11                     ; C565 8611  4.00 forward, no Z speed, gravity 1.00
        LBSR   item_launch              ; C567 170812
        RTS                             ; C56A 39

* Knife (kind 6): run the per-update handler of the state, then apply the facing to the pose
item6_animate
        LDA    <$1B,X                   ; C56B a6881b
        ANDA   #$7F                     ; C56E 847f  without the set-up flag
        LSLA                            ; C570 48
        LDY    #item6_state_tbl         ; C571 108ec582
        JSR    [A,Y]                    ; C575 adb6  stores the pose in +2
        LDA    <<3,X                    ; C577 a603  facing: b7 = to the left
        BPL    loc_C581                 ; C579 2a06
        LDA    <<2,X                    ; C57B a602
        EORA   #$80                     ; C57D 8880  mirror the picture
        STA    <<2,X                    ; C57F a702
loc_C581
        RTS                             ; C581 39

* Knife (kind 6): per-update handlers by state
item6_state_tbl
        FDB    item6_held               ; C582
        FDB    item6_eject              ; C584
        FDB    item6_throw              ; C586
        FDB    item6_expire             ; C588
        FDB    item6_state_nop          ; C58A
        FDB    item6_rest               ; C58C
        FDB    item6_state_nop          ; C58E
        FDB    item6_rebound            ; C590
        FDB    item6_land               ; C592
        FDB    item6_belt               ; C594
        FDB    item6_belt               ; C596
        FDB    item6_belt               ; C598
        FDB    item_vanish              ; C59A
        FDB    item6_state_nop          ; C59C
        FDB    item6_state_nop          ; C59E
        FDB    item6_state_nop          ; C5A0
        FDB    item6_state_nop          ; C5A2
        FDB    item6_hit_effect         ; C5A4
        FDB    item6_removed            ; C5A6

* States 4, 6, $0D-$10: nothing
item6_state_nop
        RTS                             ; C5A8 39  never set for a knife

* State 0: follow the hand of the holder
item6_held
        LBSR   item_follow_holder       ; C5A9 17088c
        RTS                             ; C5AC 39

* State 1: tumbles out of the hand
* Pose from the first table by step +$18, held for the updates in the second table
item6_eject
        LDY    #item6_eject_poses       ; C5AD 108ec5d0
        LDB    <$18,X                   ; C5B1 e68818  index of the pose
        LDA    B,Y                      ; C5B4 a6a5
        STA    <<2,X                    ; C5B6 a702
        INC    <$19,X                   ; C5B8 6c8819  updates spent on this pose
        LDY    #item6_eject_times       ; C5BB 108ec5d6
        LDA    <$18,X                   ; C5BF a68818
        LDB    <$19,X                   ; C5C2 e68819
        CMPB   A,Y                      ; C5C5 e1a6
        BCS    loc_C5CF                 ; C5C7 2506  its time is not over
        CLR    <$19,X                   ; C5C9 6f8819  next pose
        INC    <$18,X                   ; C5CC 6c8818
loc_C5CF
        RTS                             ; C5CF 39
item6_eject_poses
        FCB    $92,$93,$12,$15,$14,$14  ; C5D0  pose per step, b7 = mirrored
item6_eject_times
        FCB    $04,$04,$04,$04,$FF,$FF  ; C5D6  updates per step, $FF = stay on the last step

* State 2: spins, 8 poses, one update each
item6_throw
        LDY    #item6_throw_poses       ; C5DC 108ec602
        LDB    <$18,X                   ; C5E0 e68818  index of the pose
        LDA    B,Y                      ; C5E3 a6a5
        STA    <<2,X                    ; C5E5 a702
        INC    <$19,X                   ; C5E7 6c8819  updates spent on this pose
        LDA    <$19,X                   ; C5EA a68819
        CMPA   #$01                     ; C5ED 8101  1 update: a full turn takes 16 frames
        BCS    loc_C601                 ; C5EF 2510
        CLR    <$19,X                   ; C5F1 6f8819
        INC    <$18,X                   ; C5F4 6c8818  next pose
        LDA    <$18,X                   ; C5F7 a68818
        CMPA   #$08                     ; C5FA 8108
        BCS    loc_C601                 ; C5FC 2503  turn not complete
        CLR    <$18,X                   ; C5FE 6f8818  restart the spin
loc_C601
        RTS                             ; C601 39
item6_throw_poses
        FCB    $92,$91,$95,$94,$14,$11,$12,$93 ; C602  one full turn, b7 = mirrored

* State 3: blinks 16 steps of 2 updates, then the record is freed.
* No code sets state 3 for a knife (only item5_fuse sets it, for dynamite), so a loose knife stays until it is off the screen
item6_expire
        LDA    #$11                     ; C60A 8611  knife on the floor
        LDB    <$18,X                   ; C60C e68818
        ANDB   #$01                     ; C60F c401  odd steps: invisible
        BEQ    loc_C615                 ; C611 2702
        LDA    #$7F                     ; C613 867f  pose $7F = invisible
loc_C615
        STA    <<2,X                    ; C615 a702
        INC    <$19,X                   ; C617 6c8819
        LDA    <$19,X                   ; C61A a68819
        CMPA   #$02                     ; C61D 8102  2 updates
        BCS    loc_C633                 ; C61F 2512
        CLR    <$19,X                   ; C621 6f8819
        INC    <$18,X                   ; C624 6c8818  next step
        LDA    <$18,X                   ; C627 a68818
        CMPA   #$10                     ; C62A 8110  16 steps
        BNE    loc_C633                 ; C62C 2605
        CLR    ,X                       ; C62E 6f84  free the record
        DEC    item6_free_n             ; C630 7a0e37  one loose knife less
loc_C633
        RTS                             ; C633 39

* State 5: lies on the floor
item6_rest
        LDA    #$91                     ; C634 8691  flat on the floor
        STA    <<2,X                    ; C636 a702
        RTS                             ; C638 39

* State 7: tumbles back from a wall
* Pose from the first table by step +$18, held for the updates in the second table
item6_rebound
        LDY    #item6_rebound_poses     ; C639 108ec65c
        LDB    <$18,X                   ; C63D e68818  index of the pose
        LDA    B,Y                      ; C640 a6a5
        STA    <<2,X                    ; C642 a702
        INC    <$19,X                   ; C644 6c8819  updates spent on this pose
        LDY    #item6_rebound_times     ; C647 108ec662
        LDB    <$18,X                   ; C64B e68818
        LDA    <$19,X                   ; C64E a68819
        CMPA   B,Y                      ; C651 a1a5
        BCS    loc_C65B                 ; C653 2506  its time is not over
        CLR    <$19,X                   ; C655 6f8819  next pose
        INC    <$18,X                   ; C658 6c8818
loc_C65B
        RTS                             ; C65B 39
item6_rebound_poses
        FCB    $92,$93,$12,$15,$14,$14  ; C65C  pose per step, b7 = mirrored
item6_rebound_times
        FCB    $04,$04,$04,$04,$FF,$FF  ; C662  updates per step, $FF = stay on the last step

* State 8: rests at once
item6_land
        LDA    #$05                     ; C668 8605  rest
        STA    <$1B,X                   ; C66A a7881b
        RTS                             ; C66D 39

* States 9, $0A, $0B: resting pose
item6_belt
        LDA    #$91                     ; C66E 8691  on the conveyor
        STA    <<2,X                    ; C670 a702
        RTS                             ; C672 39

* State $11, set at b5:685E when the knife has hit somebody: shows the burst (sprite type $20 pose 2) for 4 updates, then frees the record
item6_hit_effect
        LDA    #$20                     ; C673 8620  sprite type +1
        STA    <<1,X                    ; C675 a701
        LDA    #$02                     ; C677 8602  the burst shown by a hit
        STA    <<2,X                    ; C679 a702
        INC    <$19,X                   ; C67B 6c8819
        LDA    <$19,X                   ; C67E a68819  4 updates
        CMPA   #$04                     ; C681 8104
        BCS    loc_C68A                 ; C683 2505
        CLR    ,X                       ; C685 6f84  free the record
        DEC    item6_free_n             ; C687 7a0e37  one loose knife less
loc_C68A
        RTS                             ; C68A 39

* State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item6_removed
        LDA    #$91                     ; C68B 8691  flat on the floor
        STA    <<2,X                    ; C68D a702
        INC    <$19,X                   ; C68F 6c8819  updates in this state
        LDA    <$19,X                   ; C692 a68819
        CMPA   #$04                     ; C695 8104  4 updates
        BCS    loc_C69B                 ; C697 2502
        CLR    ,X                       ; C699 6f84  item6_free_n is not reduced on this path
loc_C69B
        RTS                             ; C69B 39

* Baseball bat (kind 7, sprite type $10): one update of the record, X = item. It is swung, never thrown.
item7_update
        PSHS   U,Y,X,DP,B,A             ; C69C 347e
        LBSR   item7_state_init         ; C69E 17000b  new state: set-up
        LBSR   item_move                ; C6A1 170486  move and test the map (not when held or at rest)
        LBSR   item7_animate            ; C6A4 170086  pose for the state, may change the state
        LBSR   item_next_state          ; C6A7 170517  state change by floor, wall, belt, edge and water
        PULS   A,B,DP,X,Y,U,PC          ; C6AA 35fe

* Bat (kind 7): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item7_state_init
        LDA    <$1B,X                   ; C6AC a6881b  state; b7 = already set up
        BMI    loc_C6C5                 ; C6AF 2b14  the state is not new
        ORA    #$80                     ; C6B1 8a80  mark it as set up
        STA    <$1B,X                   ; C6B3 a7881b
        ANDA   #$7F                     ; C6B6 847f
        LSLA                            ; C6B8 48  two bytes per table entry
        LDY    #item7_init_tbl          ; C6B9 108ec6c6
        JSR    [A,Y]                    ; C6BD adb6  motion mode, speed and sound of the new state
        CLR    <$19,X                   ; C6BF 6f8819  updates spent on this pose
        CLR    <$18,X                   ; C6C2 6f8818  index of the pose
loc_C6C5
        RTS                             ; C6C5 39

* Bat (kind 7): init handlers by state
item7_init_tbl
        FDB    item7_init_ground        ; C6C6
        FDB    item7_init_eject         ; C6C8
        FDB    item7_init_nop           ; C6CA
        FDB    item7_init_nop           ; C6CC
        FDB    item7_init_nop           ; C6CE
        FDB    item7_init_ground        ; C6D0
        FDB    item7_init_nop           ; C6D2
        FDB    item7_init_rebound       ; C6D4
        FDB    item7_init_ground        ; C6D6
        FDB    item7_init_belt          ; C6D8
        FDB    item7_init_belt_end      ; C6DA
        FDB    item7_init_fall          ; C6DC
        FDB    item7_init_ground        ; C6DE
        FDB    item7_init_nop           ; C6E0
        FDB    item7_init_nop           ; C6E2
        FDB    item7_init_nop           ; C6E4
        FDB    item7_init_nop           ; C6E6
        FDB    item7_init_nop           ; C6E8
        FDB    item7_init_removed       ; C6EA

* States 2-4, 6, $0D-$11: nothing
item7_init_nop
        RTS                             ; C6EC 39  never set for a bat

* States 0, 5, 8, $0C: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item7_init_ground
        LDA    ,X                       ; C6ED a684
        ANDA   #$F0                     ; C6EF 84f0  keep the flags, replace the motion mode
        ORA    #$01                     ; C6F1 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C6F3 a784
        CLR    <<$0E,X                  ; C6F5 6f0e  speed 0: stands still
        RTS                             ; C6F7 39

* State 1: knocked or dropped out of the hand, launch entry $0B
item7_init_eject
        LDA    #$0B                     ; C6F8 860b  2.00 forward, 4.00 up
        LBSR   item_launch              ; C6FA 17067f
        RTS                             ; C6FD 39

* State 7: turned around after a wall contact, launch entry $0B
item7_init_rebound
        LDA    <<3,X                    ; C6FE a603
        EORA   #$80                     ; C700 8880  turn around
        STA    <<3,X                    ; C702 a703
        LDA    #$0B                     ; C704 860b  entry of item_launch_tbl: 2.00 back, 4.00 up
        LBSR   item_launch              ; C706 170673
        RTS                             ; C709 39

* State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item7_init_belt
        LDA    ,X                       ; C70A a684
        ANDA   #$F0                     ; C70C 84f0
        ORA    #$01                     ; C70E 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C710 a784
        LDA    #$04                     ; C712 8604  speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        STA    <<$0E,X                  ; C714 a70e
        LDA    #$40                     ; C716 8640  angle $40 = +X, the direction of the belt
        STA    <<$0D,X                  ; C718 a70d
        RTS                             ; C71A 39

* State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
* so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item7_init_belt_end
        LDA    #$11                     ; C71B 8611  dropped at the end of the bridge in mission 3
        LBSR   item_launch              ; C71D 17065c
        RTS                             ; C720 39

* State $0B: straight fall, launch entry $10
item7_init_fall
        LDA    #$10                     ; C721 8610  not reached: a loose bat rests in state 5, which is never tested for a floor
        LBSR   item_launch              ; C723 170656
        RTS                             ; C726 39

* State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item7_init_removed
        LDA    #$11                     ; C727 8611  4.00 forward, no Z speed, gravity 1.00
        LBSR   item_launch              ; C729 170650
        RTS                             ; C72C 39

* Bat (kind 7): run the per-update handler of the state, then apply the facing to the pose
item7_animate
        LDA    <$1B,X                   ; C72D a6881b
        ANDA   #$7F                     ; C730 847f  without the set-up flag
        LSLA                            ; C732 48
        LDY    #item7_state_tbl         ; C733 108ec744
        JSR    [A,Y]                    ; C737 adb6  stores the pose in +2
        LDA    <<3,X                    ; C739 a603  facing: b7 = to the left
        BPL    loc_C743                 ; C73B 2a06
        LDA    <<2,X                    ; C73D a602
        EORA   #$80                     ; C73F 8880  mirror the picture
        STA    <<2,X                    ; C741 a702
loc_C743
        RTS                             ; C743 39

* Bat (kind 7): per-update handlers by state
item7_state_tbl
        FDB    item7_held               ; C744
        FDB    item7_eject              ; C746
        FDB    item7_state_nop          ; C748
        FDB    item7_state_nop          ; C74A
        FDB    item7_state_nop          ; C74C
        FDB    item7_rest               ; C74E
        FDB    item7_state_nop          ; C750
        FDB    item7_rebound            ; C752
        FDB    item7_land               ; C754
        FDB    item7_belt               ; C756
        FDB    item7_belt               ; C758
        FDB    item7_belt               ; C75A
        FDB    item_vanish              ; C75C
        FDB    item7_state_nop          ; C75E
        FDB    item7_state_nop          ; C760
        FDB    item7_state_nop          ; C762
        FDB    item7_state_nop          ; C764
        FDB    item7_state_nop          ; C766
        FDB    item7_removed            ; C768

* States 2-4, 6, $0D-$11: nothing
item7_state_nop
        RTS                             ; C76A 39  never set for a bat

* State 0: follow the hand of the holder
item7_held
        LBSR   item_follow_holder       ; C76B 1706ca
        RTS                             ; C76E 39

* State 1: flies out of the hand
* Pose from the first table by step +$18, held for the updates in the second table
item7_eject
        LDY    #item7_eject_poses       ; C76F 108ec792
        LDB    <$18,X                   ; C773 e68818  index of the pose
        LDA    B,Y                      ; C776 a6a5
        STA    <<2,X                    ; C778 a702
        INC    <$19,X                   ; C77A 6c8819  updates spent on this pose
        LDY    #item7_eject_times       ; C77D 108ec796
        LDA    <$18,X                   ; C781 a68818
        LDB    <$19,X                   ; C784 e68819
        CMPB   A,Y                      ; C787 e1a6
        BCS    loc_C791                 ; C789 2506  its time is not over
        CLR    <$19,X                   ; C78B 6f8819  next pose
        INC    <$18,X                   ; C78E 6c8818
loc_C791
        RTS                             ; C791 39
item7_eject_poses
        FCB    $0D,$0E,$0F,$0F          ; C792  pose per step, b7 = mirrored
item7_eject_times
        FCB    $02,$02,$FF,$FF          ; C796  updates per step, $FF = stay on the last step

* State 5: lies on the floor
item7_rest
        LDA    #$8A                     ; C79A 868a  flat on the floor
        STA    <<2,X                    ; C79C a702
        RTS                             ; C79E 39

* State 7: same poses as state 1
item7_rebound
        LBSR   item7_eject              ; C79F 17ffcd
        RTS                             ; C7A2 39

* State 8: rests at once
item7_land
        LDA    #$05                     ; C7A3 8605  rest
        STA    <$1B,X                   ; C7A5 a7881b
        RTS                             ; C7A8 39

* States 9, $0A, $0B: resting pose
item7_belt
        LDA    #$8A                     ; C7A9 868a  flat on the floor
        STA    <<2,X                    ; C7AB a702
        RTS                             ; C7AD 39

* State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item7_removed
        LDA    #$8A                     ; C7AE 868a  flat on the floor
        STA    <<2,X                    ; C7B0 a702
        INC    <$19,X                   ; C7B2 6c8819  updates in this state
        LDA    <$19,X                   ; C7B5 a68819
        CMPA   #$04                     ; C7B8 8104  4 updates
        BCS    loc_C7BE                 ; C7BA 2502
        CLR    ,X                       ; C7BC 6f84  free the record
loc_C7BE
        RTS                             ; C7BE 39

* Stick of dynamite (kind 5, sprite type $11): one update of the record, X = item.
* It explodes 104 frames after it came to rest, or 112 frames after a player took it. Enemies can hold it for ever.
item5_update
        PSHS   U,Y,X,DP,B,A             ; C7BF 347e
        LBSR   item5_state_init         ; C7C1 17000e  new state: set-up
        LBSR   item_move                ; C7C4 170363  move and test the map (not when held or at rest)
        LBSR   item5_animate            ; C7C7 170098  pose for the state, may change the state
        LBSR   item_next_state          ; C7CA 1703f4  state change by floor, wall, belt, edge and water
        LBSR   item5_fuse               ; C7CD 17064c  at rest: burn after 32 updates
        PULS   A,B,DP,X,Y,U,PC          ; C7D0 35fe

* Dynamite (kind 5): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item5_state_init
        LDA    <$1B,X                   ; C7D2 a6881b  state; b7 = already set up
        BMI    loc_C7EB                 ; C7D5 2b14  the state is not new
        ORA    #$80                     ; C7D7 8a80  mark it as set up
        STA    <$1B,X                   ; C7D9 a7881b
        ANDA   #$7F                     ; C7DC 847f
        LSLA                            ; C7DE 48  two bytes per table entry
        LDY    #item5_init_tbl          ; C7DF 108ec7ec
        JSR    [A,Y]                    ; C7E3 adb6  motion mode, speed and sound of the new state
        CLR    <$19,X                   ; C7E5 6f8819  updates spent on this pose
        CLR    <$18,X                   ; C7E8 6f8818  index of the pose
loc_C7EB
        RTS                             ; C7EB 39

* Dynamite (kind 5): init handlers by state
item5_init_tbl
        FDB    item5_init_ground        ; C7EC
        FDB    item5_init_eject         ; C7EE
        FDB    item5_init_throw         ; C7F0
        FDB    item5_init_ground        ; C7F2
        FDB    item5_init_explode       ; C7F4
        FDB    item5_init_ground        ; C7F6
        FDB    item5_init_nop           ; C7F8
        FDB    item5_init_rebound       ; C7FA
        FDB    item5_init_ground        ; C7FC
        FDB    item5_init_belt          ; C7FE
        FDB    item5_init_belt_end      ; C800
        FDB    item5_init_fall          ; C802
        FDB    item5_init_ground        ; C804
        FDB    $0000,$0000,$0000        ; C806  states $0D-$0F have no handler for this kind
        FDB    item5_init_ground        ; C80C  state $10
        FDB    item5_init_nop           ; C80E
        FDB    item5_init_removed       ; C810

* States 6 and $11: nothing
item5_init_nop
        RTS                             ; C812 39  never set for dynamite

* States 0, 3, 5, 8, $0C, $10: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item5_init_ground
        LDA    ,X                       ; C813 a684
        ANDA   #$F0                     ; C815 84f0  keep the flags, replace the motion mode
        ORA    #$01                     ; C817 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C819 a784
        CLR    <<$0E,X                  ; C81B 6f0e  speed 0: stands still
        RTS                             ; C81D 39

* State 1: knocked or dropped out of the hand, launch entry 0
item5_init_eject
        LDA    #$00                     ; C81E 8600  2.00 forward, 6.00 up
        LBSR   item_launch              ; C820 170559
        RTS                             ; C823 39

* State 2: thrown, launch entry $0D
item5_init_throw
        LDA    #$0D                     ; C824 860d  6.00 forward, 6.00 up
        LBSR   item_launch              ; C826 170553
        RTS                             ; C829 39

* State 4: explosion sound $93, no motion
item5_init_explode
        LDA    #$93                     ; C82A 8693
        LBSR   far_sound_play           ; C82C 173687
        LBSR   item5_init_ground        ; C82F 17ffe1  stay where it is
        RTS                             ; C832 39

* State 7: turned around after a wall contact, launch entry $0E
item5_init_rebound
        LDA    <<3,X                    ; C833 a603
        EORA   #$80                     ; C835 8880  turn around
        STA    <<3,X                    ; C837 a703
        LDA    #$0E                     ; C839 860e  entry of item_launch_tbl: 2.00 back, 4.00 up
        LBSR   item_launch              ; C83B 17053e
        RTS                             ; C83E 39

* State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item5_init_belt
        LDA    ,X                       ; C83F a684
        ANDA   #$F0                     ; C841 84f0
        ORA    #$01                     ; C843 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; C845 a784
        LDA    #$04                     ; C847 8604  speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        STA    <<$0E,X                  ; C849 a70e
        LDA    #$40                     ; C84B 8640  angle $40 = +X, the direction of the belt
        STA    <<$0D,X                  ; C84D a70d
        RTS                             ; C84F 39

* State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
* so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item5_init_belt_end
        LDA    #$11                     ; C850 8611  dropped at the end of the bridge in mission 3
        LBSR   item_launch              ; C852 170527
        RTS                             ; C855 39

* State $0B: straight fall, launch entry $10
item5_init_fall
        LDA    #$10                     ; C856 8610  not reached: dynamite at rest is never tested for a floor
        LBSR   item_launch              ; C858 170521
        RTS                             ; C85B 39

* State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item5_init_removed
        LDA    #$11                     ; C85C 8611  4.00 forward, no Z speed, gravity 1.00
        LBSR   item_launch              ; C85E 17051b
        RTS                             ; C861 39

* Dynamite (kind 5): run the per-update handler of the state, then apply the facing to the pose
item5_animate
        LDA    <$1B,X                   ; C862 a6881b
        ANDA   #$7F                     ; C865 847f  without the set-up flag
        LSLA                            ; C867 48
        LDY    #item5_state_tbl         ; C868 108ec879
        JSR    [A,Y]                    ; C86C adb6  stores the pose in +2
        LDA    <<3,X                    ; C86E a603  facing: b7 = to the left
        BPL    loc_C878                 ; C870 2a06
        LDA    <<2,X                    ; C872 a602
        EORA   #$80                     ; C874 8880  mirror the picture
        STA    <<2,X                    ; C876 a702
loc_C878
        RTS                             ; C878 39

* Dynamite (kind 5): per-update handlers by state
item5_state_tbl
        FDB    item5_held               ; C879
        FDB    item5_eject              ; C87B
        FDB    item5_throw              ; C87D
        FDB    item5_burn               ; C87F
        FDB    item5_explode            ; C881
        FDB    item5_rest               ; C883
        FDB    item5_state_nop          ; C885
        FDB    item5_rebound            ; C887
        FDB    item5_land               ; C889
        FDB    item5_belt               ; C88B
        FDB    item5_belt               ; C88D
        FDB    item5_belt               ; C88F
        FDB    item_vanish              ; C891
        FDB    $0000,$0000,$0000        ; C893  states $0D-$0F have no handler for this kind
        FDB    item5_held               ; C899  state $10
        FDB    item5_state_nop          ; C89B
        FDB    item5_removed            ; C89D

* States 6 and $11: nothing
item5_state_nop
        RTS                             ; C89F 39  never set for dynamite

* States 0 and $10: follow the hand; in the hand of a player it burns down.
* State 0 lasts 32 updates, then state $10 blinks for 24 updates and the item explodes. Out: +$1B = 4 at the end
item5_held
        LBSR   item_follow_holder       ; C8A0 170595
        LDY    <$1F,X                   ; C8A3 10ae881f  item +$1F = pointer to the holder
        LDA    <<1,Y                    ; C8A7 a621
        CMPA   #$02                     ; C8A9 8102  holder type 2 and up = enemy: no countdown
        BCC    loc_C8EC                 ; C8AB 243f
        LDA    <$1B,X                   ; C8AD a6881b  state 0 = burning unnoticed, $10 = blinking
        ANDA   #$7F                     ; C8B0 847f
        CMPA   #$10                     ; C8B2 8110
        BEQ    loc_C8C5                 ; C8B4 270f  blinks already
        INC    <$19,X                   ; C8B6 6c8819  updates in the hand
        LDA    <$19,X                   ; C8B9 a68819
        CMPA   #$20                     ; C8BC 8120  32 updates in the hand
        BCS    loc_C8EC                 ; C8BE 252c
        LDA    #$10                     ; C8C0 8610  start blinking; not seen in the long runs, players threw it earlier (forced)
        STA    <$1B,X                   ; C8C2 a7881b  the set-up of the next update clears step and timer
loc_C8C5
        LDA    <$18,X                   ; C8C5 a68818  step of the blinking
        ANDA   #$01                     ; C8C8 8401  even step: the pose of the hand table stays
        BEQ    loc_C8D0                 ; C8CA 2704
        LDA    #$7F                     ; C8CC 867f  every other step invisible
        STA    <<2,X                    ; C8CE a702
loc_C8D0
        INC    <$19,X                   ; C8D0 6c8819  updates spent on this step
        LDA    <$19,X                   ; C8D3 a68819
        CMPA   #$01                     ; C8D6 8101
        BCS    loc_C8EC                 ; C8D8 2512
        CLR    <$19,X                   ; C8DA 6f8819
        INC    <$18,X                   ; C8DD 6c8818  next step
        LDA    <$18,X                   ; C8E0 a68818
        CMPA   #$18                     ; C8E3 8118  24 steps, one update each
        BCS    loc_C8EC                 ; C8E5 2505
        LDA    #$04                     ; C8E7 8604  explode
        STA    <$1B,X                   ; C8E9 a7881b
loc_C8EC
        RTS                             ; C8EC 39

* State 1: tumbles out of the hand
* Pose from the first table by step +$18, held for the updates in the second table
item5_eject
        LDY    #item5_eject_poses       ; C8ED 108ec910
        LDB    <$18,X                   ; C8F1 e68818  index of the pose
        LDA    B,Y                      ; C8F4 a6a5
        STA    <<2,X                    ; C8F6 a702
        INC    <$19,X                   ; C8F8 6c8819  updates spent on this pose
        LDY    #item5_eject_times       ; C8FB 108ec919
        LDA    <$18,X                   ; C8FF a68818
        LDB    <$19,X                   ; C902 e68819
        CMPB   A,Y                      ; C905 e1a6
        BCS    loc_C90F                 ; C907 2506  its time is not over
        CLR    <$19,X                   ; C909 6f8819  next pose
        INC    <$18,X                   ; C90C 6c8818
loc_C90F
        RTS                             ; C90F 39
item5_eject_poses
        FCB    $11,$92,$13,$12,$91,$15,$14,$95 ; C910  pose per step, b7 = mirrored
        FCB    $95                      ; C918
item5_eject_times
        FCB    $02,$02,$02,$02,$02,$02,$02,$FF ; C919  updates per step, $FF = stay on the last step
        FCB    $FF                      ; C921

* State 2: thrown, tumbling
* Pose from the first table by step +$18, held for the updates in the second table
item5_throw
        LDY    #item5_throw_poses       ; C922 108ec945
        LDB    <$18,X                   ; C926 e68818  index of the pose
        LDA    B,Y                      ; C929 a6a5
        STA    <<2,X                    ; C92B a702
        INC    <$19,X                   ; C92D 6c8819  updates spent on this pose
        LDY    #item5_throw_times       ; C930 108ec94e
        LDA    <$18,X                   ; C934 a68818
        LDB    <$19,X                   ; C937 e68819
        CMPB   A,Y                      ; C93A e1a6
        BCS    loc_C944                 ; C93C 2506  its time is not over
        CLR    <$19,X                   ; C93E 6f8819  next pose
        INC    <$18,X                   ; C941 6c8818
loc_C944
        RTS                             ; C944 39
item5_throw_poses
        FCB    $91,$12,$93,$92,$11,$95,$94,$15 ; C945  pose per step, b7 = mirrored
        FCB    $15                      ; C94D
item5_throw_times
        FCB    $02,$02,$02,$02,$02,$02,$02,$FF ; C94E  updates per step, $FF = stay on the last step
        FCB    $FF                      ; C956

* State 3: the fuse sparks, 10 steps of 2 updates, then the explosion
item5_burn
        LDA    #$16                     ; C957 8616  fuse burning, spark small
        LDB    <$18,X                   ; C959 e68818
        ANDB   #$01                     ; C95C c401  odd steps: the other spark
        BEQ    loc_C962                 ; C95E 2702  even step
        LDA    #$17                     ; C960 8617
loc_C962
        STA    <<2,X                    ; C962 a702
        INC    <$19,X                   ; C964 6c8819  updates spent on this step
        LDA    <$19,X                   ; C967 a68819
        CMPA   #$02                     ; C96A 8102  2 updates
        BCS    loc_C980                 ; C96C 2512
        CLR    <$19,X                   ; C96E 6f8819
        INC    <$18,X                   ; C971 6c8818  next step
        LDA    <$18,X                   ; C974 a68818
        CMPA   #$0A                     ; C977 810a  10 steps: 40 frames from the first spark
        BNE    loc_C980                 ; C979 2605
        LDA    #$04                     ; C97B 8604  explode
        STA    <$1B,X                   ; C97D a7881b
loc_C980
        RTS                             ; C980 39

* State 4: poses $1A-$1E, 2 updates each, then the record is freed.
* While it runs b0:7B89 knocks down everybody it touches with damage $20
item5_explode
        LDA    #$1A                     ; C981 861a  first cloud, five in a row
        ADDA   <$18,X                   ; C983 ab8818
        STA    <<2,X                    ; C986 a702
        INC    <$19,X                   ; C988 6c8819
        LDA    <$19,X                   ; C98B a68819
        CMPA   #$02                     ; C98E 8102  2 updates
        BCS    loc_C9A4                 ; C990 2512
        CLR    <$19,X                   ; C992 6f8819
        INC    <$18,X                   ; C995 6c8818  next cloud
        LDA    <$18,X                   ; C998 a68818
        CMPA   #$05                     ; C99B 8105  after the fifth
        BCS    loc_C9A4                 ; C99D 2505
        CLR    ,X                       ; C99F 6f84  free the record
        DEC    item5_free_n             ; C9A1 7a0e38  one loose dynamite stick less
loc_C9A4
        RTS                             ; C9A4 39

* State 5: lies on the floor; item5_fuse counts the time
item5_rest
        LDA    #$16                     ; C9A5 8616  flat on the floor
        STA    <<2,X                    ; C9A7 a702
        RTS                             ; C9A9 39

* State 7: tumbles back from a wall
* Pose from the first table by step +$18, held for the updates in the second table
item5_rebound
        LDY    #item5_rebound_poses     ; C9AA 108ec9cd
        LDB    <$18,X                   ; C9AE e68818  index of the pose
        LDA    B,Y                      ; C9B1 a6a5
        STA    <<2,X                    ; C9B3 a702
        INC    <$19,X                   ; C9B5 6c8819  updates spent on this pose
        LDY    #item5_rebound_times     ; C9B8 108ec9d6
        LDB    <$18,X                   ; C9BC e68818
        LDA    <$19,X                   ; C9BF a68819
        CMPA   B,Y                      ; C9C2 a1a5
        BCS    loc_C9CC                 ; C9C4 2506  its time is not over
        CLR    <$19,X                   ; C9C6 6f8819  next pose
        INC    <$18,X                   ; C9C9 6c8818
loc_C9CC
        RTS                             ; C9CC 39
item5_rebound_poses
        FCB    $11,$92,$13,$12,$91,$15,$14,$95 ; C9CD  pose per step, b7 = mirrored
        FCB    $95                      ; C9D5
item5_rebound_times
        FCB    $02,$02,$02,$02,$02,$02,$02,$FF ; C9D6  updates per step, $FF = stay on the last step
        FCB    $FF                      ; C9DE

* State 8: rests at once
item5_land
        LDA    #$05                     ; C9DF 8605  rest
        STA    <$1B,X                   ; C9E1 a7881b
        RTS                             ; C9E4 39

* States 9, $0A, $0B: resting pose
item5_belt
        LDA    #$16                     ; C9E5 8616  on the conveyor or in the gap
        STA    <<2,X                    ; C9E7 a702
        RTS                             ; C9E9 39

* State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item5_removed
        LDA    #$16                     ; C9EA 8616  flat on the floor
        STA    <<2,X                    ; C9EC a702
        INC    <$19,X                   ; C9EE 6c8819  updates in this state
        LDA    <$19,X                   ; C9F1 a68819
        CMPA   #$04                     ; C9F4 8104  4 updates
        BCS    loc_C9FA                 ; C9F6 2502
        CLR    ,X                       ; C9F8 6f84  item5_free_n is not reduced on this path
loc_C9FA
        RTS                             ; C9FA 39

* Whip (kind 14, sprite type $12): one update of the record, X = item. It is swung, never thrown.
* It strikes only while the hand table gives it pose $13 (b0:7C05).
item14_update
        PSHS   U,Y,X,DP,B,A             ; C9FB 347e
        LBSR   item14_state_init        ; C9FD 17000b  new state: set-up
        LBSR   item_move                ; CA00 170127  move and test the map (not when held or at rest)
        LBSR   item14_animate           ; CA03 17008f  pose for the state, may change the state
        LBSR   item_next_state          ; CA06 1701b8  state change by floor, wall, belt, edge and water
        PULS   A,B,DP,X,Y,U,PC          ; CA09 35fe

* Whip (kind 14): on entry to a new state (b7 of +$1B clear) run its init handler once and reset the step counters
item14_state_init
        LDA    <$1B,X                   ; CA0B a6881b  state; b7 = already set up
        BMI    loc_CA24                 ; CA0E 2b14  the state is not new
        ORA    #$80                     ; CA10 8a80  mark it as set up
        STA    <$1B,X                   ; CA12 a7881b
        ANDA   #$7F                     ; CA15 847f
        LSLA                            ; CA17 48  two bytes per table entry
        LDY    #item14_init_tbl         ; CA18 108eca25
        JSR    [A,Y]                    ; CA1C adb6  motion mode, speed and sound of the new state
        CLR    <$19,X                   ; CA1E 6f8819  updates spent on this pose
        CLR    <$18,X                   ; CA21 6f8818  index of the pose
loc_CA24
        RTS                             ; CA24 39

* Whip (kind 14): init handlers by state
item14_init_tbl
        FDB    item14_init_ground       ; CA25
        FDB    item14_init_eject        ; CA27
        FDB    item14_init_nop          ; CA29
        FDB    item14_init_nop          ; CA2B
        FDB    item14_init_nop          ; CA2D
        FDB    item14_init_ground       ; CA2F
        FDB    item14_init_nop          ; CA31
        FDB    item14_init_rebound      ; CA33
        FDB    item14_init_land         ; CA35
        FDB    item14_init_belt         ; CA37
        FDB    item14_init_belt_end     ; CA39
        FDB    item14_init_fall         ; CA3B
        FDB    item14_init_ground       ; CA3D
        FDB    item14_init_nop          ; CA3F
        FDB    item14_init_nop          ; CA41
        FDB    item14_init_nop          ; CA43
        FDB    item14_init_nop          ; CA45
        FDB    item14_init_nop          ; CA47
        FDB    item14_init_removed      ; CA49

* States 2-4, 6, $0D-$11: nothing
item14_init_nop
        RTS                             ; CA4B 39  never set for a whip

* States 0, 5, $0C: low nibble of +0 = 1: motion mode 1, angle +$0D, speed +$0E (8 = 1 pixel per update), speed 0
item14_init_ground
        LDA    ,X                       ; CA4C a684
        ANDA   #$F0                     ; CA4E 84f0  keep the flags, replace the motion mode
        ORA    #$01                     ; CA50 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; CA52 a784
        CLR    <<$0E,X                  ; CA54 6f0e  speed 0: stands still
        RTS                             ; CA56 39

* State 1: knocked or dropped out of the hand, launch entry $0F
item14_init_eject
        LDA    #$0F                     ; CA57 860f  2.00 forward, 6.00 up
        LBSR   item_launch              ; CA59 170320
        RTS                             ; CA5C 39

* State 7: turned around after a wall contact, launch entry $0F
item14_init_rebound
        LDA    <<3,X                    ; CA5D a603
        EORA   #$80                     ; CA5F 8880  turn around
        STA    <<3,X                    ; CA61 a703
        LDA    #$0F                     ; CA63 860f  entry of item_launch_tbl: 2.00 back, 6.00 up
        LBSR   item_launch              ; CA65 170314
        RTS                             ; CA68 39

* State 8: stop and rest at once
item14_init_land
        LBSR   item14_init_ground       ; CA69 17ffe0  no motion
        LDA    #$05                     ; CA6C 8605  rest
        STA    <$1B,X                   ; CA6E a7881b
        RTS                             ; CA71 39

* State 9: lies on the conveyor of mission 2 (surface 9) and is carried toward +X at speed 4
item14_init_belt
        LDA    ,X                       ; CA72 a684
        ANDA   #$F0                     ; CA74 84f0
        ORA    #$01                     ; CA76 8a01  mode 1: angle and speed on the floor
        STA    ,X                       ; CA78 a784
        LDA    #$04                     ; CA7A 8604  speed 4 = 0.5 pixel per update, 1 pixel in 4 frames; the belt itself moves 1 per frame
        STA    <<$0E,X                  ; CA7C a70e
        LDA    #$40                     ; CA7E 8640  angle $40 = +X, the direction of the belt
        STA    <<$0D,X                  ; CA80 a70d
        RTS                             ; CA82 39

* State $0A: pushed into a gap (surface 4), launch entry $11. In mission 2 the record is freed in the update that sets the state,
* so this runs only in missions 3 and 4, where the item glides along the floor (see there)
item14_init_belt_end
        LDA    #$11                     ; CA83 8611  dropped at the end of the bridge in mission 3
        LBSR   item_launch              ; CA85 1702f4
        RTS                             ; CA88 39

* State $0B: straight fall, launch entry $10
item14_init_fall
        LDA    #$10                     ; CA89 8610  not reached: a whip at rest is never tested for a floor
        LBSR   item_launch              ; CA8B 1702ee
        RTS                             ; CA8E 39

* State $12: launch entry $11. Never runs: item_check_belt_end sets the state and frees the record at once
item14_init_removed
        LDA    #$11                     ; CA8F 8611  4.00 forward, no Z speed, gravity 1.00
        LBSR   item_launch              ; CA91 1702e8
        RTS                             ; CA94 39

* Whip (kind 14): run the per-update handler of the state, then apply the facing to the pose
item14_animate
        LDA    <$1B,X                   ; CA95 a6881b
        ANDA   #$7F                     ; CA98 847f  without the set-up flag
        LSLA                            ; CA9A 48
        LDY    #item14_state_tbl        ; CA9B 108ecaac
        JSR    [A,Y]                    ; CA9F adb6  stores the pose in +2
        LDA    <<3,X                    ; CAA1 a603  facing: b7 = to the left
        BPL    loc_CAAB                 ; CAA3 2a06
        LDA    <<2,X                    ; CAA5 a602
        EORA   #$80                     ; CAA7 8880  mirror the picture
        STA    <<2,X                    ; CAA9 a702
loc_CAAB
        RTS                             ; CAAB 39

* Whip (kind 14): per-update handlers by state
item14_state_tbl
        FDB    item14_held              ; CAAC
        FDB    item14_eject             ; CAAE
        FDB    item14_state_nop         ; CAB0
        FDB    item14_state_nop         ; CAB2
        FDB    item14_state_nop         ; CAB4
        FDB    item14_rest              ; CAB6
        FDB    item14_state_nop         ; CAB8
        FDB    item14_rebound           ; CABA
        FDB    item14_land              ; CABC
        FDB    item14_belt              ; CABE
        FDB    item14_belt              ; CAC0
        FDB    item14_fall              ; CAC2
        FDB    item_vanish              ; CAC4
        FDB    item14_state_nop         ; CAC6
        FDB    item14_state_nop         ; CAC8
        FDB    item14_state_nop         ; CACA
        FDB    item14_state_nop         ; CACC
        FDB    item14_state_nop         ; CACE
        FDB    item14_removed           ; CAD0

* States 2-4, 6, $0D-$11: nothing
item14_state_nop
        RTS                             ; CAD2 39  never set for a whip

* State 0: follow the hand of the holder
item14_held
        LBSR   item_follow_holder       ; CAD3 170362
        RTS                             ; CAD6 39

* State 1: flies out of the hand
* Pose from the first table by step +$18, held for the updates in the second table
item14_eject
        LDY    #item14_eject_poses      ; CAD7 108ecafa
        LDB    <$18,X                   ; CADB e68818  index of the pose
        LDA    B,Y                      ; CADE a6a5
        STA    <<2,X                    ; CAE0 a702
        INC    <$19,X                   ; CAE2 6c8819  updates spent on this pose
        LDY    #item14_eject_times      ; CAE5 108ecafd
        LDA    <$18,X                   ; CAE9 a68818
        LDB    <$19,X                   ; CAEC e68819
        CMPB   A,Y                      ; CAEF e1a6
        BCS    loc_CAF9                 ; CAF1 2506  its time is not over
        CLR    <$19,X                   ; CAF3 6f8819  next pose
        INC    <$18,X                   ; CAF6 6c8818
loc_CAF9
        RTS                             ; CAF9 39
item14_eject_poses
        FCB    $16,$16,$16              ; CAFA  pose per step, b7 = mirrored
item14_eject_times
        FCB    $04,$FF,$FF              ; CAFD  updates per step, $FF = stay on the last step

* State 5: lies on the floor
item14_rest
        LDA    #$16                     ; CB00 8616  rolled up on the floor
        STA    <<2,X                    ; CB02 a702
        RTS                             ; CB04 39

* State 7: same poses as state 1
item14_rebound
        LBSR   item14_eject             ; CB05 17ffcf
        RTS                             ; CB08 39

* State 8: rests
item14_land
        LDA    #$05                     ; CB09 8605  not reached: the set-up of state 8 has chosen state 5 already
        STA    <$1B,X                   ; CB0B a7881b
        RTS                             ; CB0E 39

* States 9 and $0A: resting pose
item14_belt
        LDA    #$16                     ; CB0F 8616  rolled up on the floor
        STA    <<2,X                    ; CB11 a702
        RTS                             ; CB13 39

* State $0B: pose $0B, a picture of the whip in the hand. Not reached: a whip at rest is never tested for a floor
item14_fall
        LDA    #$0B                     ; CB14 860b  pose of the older table: a swing picture, not the whip at rest
        STA    <<2,X                    ; CB16 a702
        RTS                             ; CB18 39

* State $12: visible for 4 more updates, then the record is freed. Never runs, see item_check_belt_end
item14_removed
        LDA    #$0B                     ; CB19 860b  the same wrong pose
        STA    <<2,X                    ; CB1B a702
        INC    <$19,X                   ; CB1D 6c8819  updates in this state
        LDA    <$19,X                   ; CB20 a68819
        CMPA   #$04                     ; CB23 8104  4 updates
        BCS    loc_CB29                 ; CB25 2502
        CLR    ,X                       ; CB27 6f84  free the record
loc_CB29
        RTS                             ; CB29 39

* Move an item and correct the position against the map. In: X = item record. Out: position, col_surface, col_blocked, col_floor ($0B4D).
* Not done while the item is held (state 0) or at rest (state 5).
* Item record, size $21: +0 flags, low nibble = motion mode (0 X/Z speed, 1 angle and speed on the floor, 2 ballistic, see b0:4030)
* +1 sprite type  +2 pose, $7F = invisible  +3 facing b7  +4/+6/+8 X, Y, Z words  +$0A-$0C fractions of X, Y, Z
* +$0D gravity word (mode 2) or angle byte (mode 1: $40 = +X, $C0 = -X)  +$0E speed (mode 1)  +$0F X speed  +$11 Z speed, up is positive
* +$16 b7 held  +$17 item kind  +$18 index of the pose  +$19 updates in this pose  +$1B state, b7 = set-up done
* +$1E type of the thrower (b1:5C52)  +$1F pointer to the holder
* Item kinds seen on the screen: 0 oil drum, 3 rock, 4 cardboard box, 5 dynamite, 6 knife, 7 baseball bat, 14 whip
* States: 0 held, 1 knocked out of the hand, 2 thrown, 3 burning, 4 explodes, 5 rest, 6 rolls or slides, 7 back from a wall
* 8 landing, 9 on the conveyor, $0A pushed into a gap, $0B falls from an edge, $0C splash in the water, $0D-$0F bounces, $10 blinks in the hand
* $11 hit mark (knife), $12 removed, $13 kicked (drum, rock, box)
item_move
        PSHS   U,Y,X,DP,B,A             ; CB2A 347e
        LDA    <$1B,X                   ; CB2C a6881b  state
        ANDA   #$7F                     ; CB2F 847f
        CMPA   #$05                     ; CB31 8105  at rest: no motion, no map test
        BEQ    loc_CBA4                 ; CB33 276f
        CMPA   #$00                     ; CB35 8100  held: item_follow_holder places it
        BEQ    loc_CBA4                 ; CB37 276b
        LDD    <<4,X                    ; CB39 ec04  position before the motion
        STD    col_old_x                ; CB3B fd0b31
        LDD    <<6,X                    ; CB3E ec06
        STD    col_old_y                ; CB40 fd0b33
        LDD    <<8,X                    ; CB43 ec08  heights are Z, up is positive
        STD    col_old_z                ; CB45 fd0b35
        LBSR   far_object_move_fe80     ; CB48 173335  motion step, mode from the low nibble of +0
        LDD    <<4,X                    ; CB4B ec04  position after the motion
        STD    col_new_x                ; CB4D fd0b37
        LDD    <<6,X                    ; CB50 ec06
        STD    col_new_y                ; CB52 fd0b39
        LDD    <<8,X                    ; CB55 ec08
        STD    col_new_z                ; CB57 fd0b3b
        LDA    <<3,X                    ; CB5A a603
        STA    col_facing               ; CB5C b70b3d  facing left mirrors the X offsets of the probes
        LDU    #col_probes              ; CB5F ce0b3e  four probes of 3 bytes: X, Y, Z offset from the item
        LDA    <$1B,X                   ; CB62 a6881b  state
        ANDA   #$7F                     ; CB65 847f
        CMPA   #$09                     ; CB67 8109  on the conveyor the probe is moved to one side
        BNE    loc_CB81                 ; CB69 2616
        LDY    #item_belt_probe_dx      ; CB6B 108ecbb2
        LDA    <$17,X                   ; CB6F a68817  item kind
        ANDA   #$1F                     ; CB72 841f
        LDB    A,Y                      ; CB74 e6a6
        STB    ,U+                      ; CB76 e7c0  X offset of probe 1
        LDA    #$0B                     ; CB78 860b  other probe bytes = 0
loc_CB7A
        CLR    ,U+                      ; CB7A 6fc0  probe 1 Y and Z, probes 2-4: unused
        DECA                            ; CB7C 4a
        BNE    loc_CB7A                 ; CB7D 26fb
        BRA    loc_CB8E                 ; CB7F 200d
loc_CB81
        LDY    #item_probes_dflt        ; CB81 108ecba6
        LDB    #$0C                     ; CB85 c60c  12 bytes = 4 probes
loc_CB87
        LDA    ,Y+                      ; CB87 a6a0  copy the standard probe
        STA    ,U+                      ; CB89 a7c0
        DECB                            ; CB8B 5a
        BNE    loc_CB87                 ; CB8C 26f9
loc_CB8E
        PSHS   X                        ; CB8E 3410
        LBSR   far_col_map_check        ; CB90 172f6d  map collision b4:4000
        PULS   X                        ; CB93 3510
        LDD    col_out_x                ; CB95 fc0b4e  X after the collision (col_out_x)
        STD    <<4,X                    ; CB98 ed04
        LDD    col_out_y                ; CB9A fc0b50  pushed out of walls, lifted on the floor
        STD    <<6,X                    ; CB9D ed06
        LDD    col_out_z                ; CB9F fc0b52  Z after the collision (col_out_z)
        STD    <<8,X                    ; CBA2 ed08
loc_CBA4
        PULS   A,B,DP,X,Y,U,PC          ; CBA4 35fe
item_probes_dflt
        FCB    $01,$00,$00              ; CBA6  one probe, 1 pixel beside the origin
        FCB    $00,$00,$00              ; CBA9  probes 2-4 unused
        FCB    $00,$00,$00              ; CBAC
        FCB    $00,$00,$00              ; CBAF

* Signed X offset of the only probe in state 9, by item kind 0-14.
* Behind an item that faces right, so it stays on the belt until its rear has left it. The collision mirrors the offset of an item that faces left:
* then the probe is ahead and the item is gone 32 or 24 pixels before the shaft (seen, forced)
item_belt_probe_dx
        FCB    $E0,$00,$00,$E0,$E0,$E8,$E8,$E8 ; CBB2
        FCB    $00,$00,$00,$00,$00,$00,$E8 ; CBBA

* Choose the next state of a moving item from the collision results. In: X = item record, col_* of item_move. Out: +$1B with b7 clear = new state.
* Not done while the item is held (state 0) or at rest (state 5)
item_next_state
        PSHS   U,Y,X,DP,B,A             ; CBC1 347e
        LDA    <$1B,X                   ; CBC3 a6881b  state
        ANDA   #$7F                     ; CBC6 847f
        CMPA   #$00                     ; CBC8 8100  held
        BEQ    loc_CBE2                 ; CBCA 2716
        CMPA   #$05                     ; CBCC 8105  at rest: nothing can move it but a kick or a hand
        BEQ    loc_CBE2                 ; CBCE 2712
        LBSR   item_check_floor         ; CBD0 170011  the tests run in this order, a later one overrules an earlier one
        LBSR   item_check_wall          ; CBD3 1700c4
        LBSR   item_check_belt          ; CBD6 170103
        LBSR   item_check_belt_end      ; CBD9 17011a  conveyor end and gaps
        LBSR   item_check_drop          ; CBDC 170142  rolled over an edge
        LBSR   item_check_destroy       ; CBDF 17017f  fell into the water
loc_CBE2
        PULS   A,B,DP,X,Y,U,PC          ; CBE2 35fe

* Floor contact after a flight. In: X = item, col_floor ($0B4D).
* Drum, rock and box bounce three times ($0D, $0E, $0F) and then roll (6); knife, bat, dynamite and whip land (8).
* A straight fall ($0B) always ends in rest (5)
item_check_floor
        LDA    <$17,X                   ; CBE4 a68817  item kind
        ANDA   #$3F                     ; CBE7 843f  b5 of +$17 stays in the compare
        CMPA   #$00                     ; CBE9 8100  drum
        BEQ    loc_CC30                 ; CBEB 2743
        CMPA   #$04                     ; CBED 8104  box
        BEQ    loc_CC30                 ; CBEF 273f
        CMPA   #$03                     ; CBF1 8103  rock
        BEQ    loc_CC30                 ; CBF3 273b
        LDA    <$1B,X                   ; CBF5 a6881b  state of a small weapon: only 1, 2, 7 and $0B fly
        ANDA   #$7F                     ; CBF8 847f
        CMPA   #$02                     ; CBFA 8102
        BEQ    loc_CC0A                 ; CBFC 270c
        CMPA   #$07                     ; CBFE 8107
        BEQ    loc_CC0A                 ; CC00 2708  back from a wall
        CMPA   #$0B                     ; CC02 810b  falls from an edge
        BEQ    loc_CC0A                 ; CC04 2704
        CMPA   #$01                     ; CC06 8101  ejected
        BNE    loc_CC2F                 ; CC08 2625  lies, burns or explodes: no landing
loc_CC0A
        LDA    col_floor                ; CC0A b60b4d  col_floor: b7-b4 = probe 1-4 stands on something
        ANDA   #$F0                     ; CC0D 84f0
        BEQ    loc_CC2F                 ; CC0F 271e  still in the air
        LDA    <$1B,X                   ; CC11 a6881b
        ANDA   #$7F                     ; CC14 847f
        CMPA   #$0B                     ; CC16 810b  a straight fall ends in rest, a flight in the landing
        BNE    loc_CC21                 ; CC18 2607
        LDA    #$05                     ; CC1A 8605  not reached: only drum, rock and box fall from an edge
        STA    <$1B,X                   ; CC1C a7881b
        BRA    loc_CC2F                 ; CC1F 200e
loc_CC21
        LDA    #$08                     ; CC21 8608  land
        STA    <$1B,X                   ; CC23 a7881b
        LDA    #$40                     ; CC26 8640  angle for a slide: $40 = +X, $C0 = -X
        LDB    <<$0F,X                  ; CC28 e60f  X speed of the flight
        BPL    loc_CC2D                 ; CC2A 2a01  to the right
        NEGA                            ; CC2C 40
loc_CC2D
        STA    <<$0D,X                  ; CC2D a70d  becomes the angle for a slide, used by item_check_drop too
loc_CC2F
        RTS                             ; CC2F 39
loc_CC30
        LDA    <$1B,X                   ; CC30 a6881b  states of drum, rock and box that can touch the floor: 1, 2, 7, $0B, $0D-$0F
        ANDA   #$7F                     ; CC33 847f
        CMPA   #$02                     ; CC35 8102  thrown
        BEQ    loc_CC53                 ; CC37 271a
        CMPA   #$01                     ; CC39 8101  ejected
        BEQ    loc_CC53                 ; CC3B 2716
        CMPA   #$07                     ; CC3D 8107  thrown back from a wall
        BEQ    loc_CC53                 ; CC3F 2712
        CMPA   #$0D                     ; CC41 810d  the three bounces
        BEQ    loc_CC53                 ; CC43 270e
        CMPA   #$0E                     ; CC45 810e
        BEQ    loc_CC53                 ; CC47 270a
        CMPA   #$0F                     ; CC49 810f
        BEQ    loc_CC53                 ; CC4B 2706
        CMPA   #$0B                     ; CC4D 810b  falls from an edge
        BEQ    loc_CC53                 ; CC4F 2702
        BRA    loc_CC2F                 ; CC51 20dc  held, slides or rests: no landing
loc_CC53
        LDA    col_floor                ; CC53 b60b4d  col_floor: b7-b4 = probe 1-4 stands on something
        ANDA   #$F0                     ; CC56 84f0
        BEQ    loc_CC2F                 ; CC58 27d5  still in the air
        LDA    <$1B,X                   ; CC5A a6881b  the state tells which contact it is
        ANDA   #$7F                     ; CC5D 847f
        CMPA   #$0B                     ; CC5F 810b
        BNE    loc_CC6A                 ; CC61 2607  no fall from an edge
        LDA    #$05                     ; CC63 8605  rest: no bounce after a straight fall
        STA    <$1B,X                   ; CC65 a7881b
        BRA    loc_CC2F                 ; CC68 20c5
loc_CC6A
        CMPA   #$0D                     ; CC6A 810d  after the first bounce
        BNE    loc_CC75                 ; CC6C 2607
        LDA    #$0E                     ; CC6E 860e  second bounce
        STA    <$1B,X                   ; CC70 a7881b
        BRA    loc_CC2F                 ; CC73 20ba
loc_CC75
        CMPA   #$0E                     ; CC75 810e  after the second bounce
        BNE    loc_CC80                 ; CC77 2607
        LDA    #$0F                     ; CC79 860f  third bounce
        STA    <$1B,X                   ; CC7B a7881b
        BRA    loc_CC2F                 ; CC7E 20af
loc_CC80
        CMPA   #$0F                     ; CC80 810f  after the third bounce
        BNE    loc_CC94                 ; CC82 2610  first contact of a throw, eject or rebound
        LDA    #$06                     ; CC84 8606  roll
        STA    <$1B,X                   ; CC86 a7881b
        LDA    #$40                     ; CC89 8640  rolls on in the direction of the flight: $40 = +X, $C0 = -X
        LDB    <<$0F,X                  ; CC8B e60f  X speed of the flight
        BPL    loc_CC90                 ; CC8D 2a01
        NEGA                            ; CC8F 40
loc_CC90
        STA    <<$0D,X                  ; CC90 a70d
        BRA    loc_CC2F                 ; CC92 209b
loc_CC94
        LDA    #$0D                     ; CC94 860d  first contact: first bounce
        STA    <$1B,X                   ; CC96 a7881b
        RTS                             ; CC99 39

* Contact with an X side of a map box: a rolling item turns around (stays in 6), all others are thrown back (7).
* Not limited to moving states: dynamite that burns, blinks in the hand ($10) or explodes, and the hit mark of a knife, get state 7 too
item_check_wall
        LDA    <$1B,X                   ; CC9A a6881b  state
        ANDA   #$7F                     ; CC9D 847f
        CMPA   #$07                     ; CC9F 8107  thrown back already
        BEQ    loc_CCDB                 ; CCA1 2738
        CMPA   #$0B                     ; CCA3 810b  falls from an edge
        BEQ    loc_CCDB                 ; CCA5 2734
        LDB    col_blocked              ; CCA7 f60b4b  b0 high X side, b1 low Y, b2 low X, b3 high Y
        BITB   #$05                     ; CCAA c505  X sides only
        BEQ    loc_CCDB                 ; CCAC 272d  nothing hit on the left or right
        LDB    <$17,X                   ; CCAE e68817  item kind
        ANDB   #$3F                     ; CCB1 c43f
        CMPB   #$06                     ; CCB3 c106  the knife makes a sound
        BNE    loc_CCC0                 ; CCB5 2609
        PSHS   A                        ; CCB7 3402
        LDA    #$90                     ; CCB9 8690  clang of the knife
        LBSR   far_sound_play           ; CCBB 1731f8
        PULS   A                        ; CCBE 3502
loc_CCC0
        LDB    #$06                     ; CCC0 c606  new state for a rolling item
        CMPA   #$06                     ; CCC2 8106  rolls or slides
        BEQ    loc_CCCC                 ; CCC4 2706
        CMPA   #$13                     ; CCC6 8113  the fast roll becomes a normal one
        BEQ    loc_CCCC                 ; CCC8 2702
        LDB    #$07                     ; CCCA c607  rebound
loc_CCCC
        STB    <$1B,X                   ; CCCC e7881b
        CMPB   #$06                     ; CCCF c106
        BNE    loc_CCDB                 ; CCD1 2608  rebound: item_init_rebound turns it instead
        NEG    <<$0D,X                  ; CCD3 600d  reverse the angle: $40 <-> $C0
        LDA    <<3,X                    ; CCD5 a603  turn the item around
        EORA   #$80                     ; CCD7 8880
        STA    <<3,X                    ; CCD9 a703
loc_CCDB
        RTS                             ; CCDB 39

* Surface code 9 is the blue conveyor belt in mission 2 (index 1, X $0830-$0887, Z $1D0): state 9, carried toward +X
* No item landed there in the long runs, so the routines of state 9 were run only by force
item_check_belt
        LDA    <$1B,X                   ; CCDC a6881b  state
        ANDA   #$7F                     ; CCDF 847f
        CMPA   #$09                     ; CCE1 8109  already there
        BEQ    loc_CCF5                 ; CCE3 2710
        CMPA   #$12                     ; CCE5 8112  being removed
        BEQ    loc_CCF5                 ; CCE7 270c
        LDA    col_surface              ; CCE9 b60b4a  kind of map box touched
        CMPA   #$09                     ; CCEC 8109  the blue conveyor belt of mission 2
        BNE    loc_CCF5                 ; CCEE 2605
        LDA    #$09                     ; CCF0 8609  lies on the belt
        STA    <$1B,X                   ; CCF2 a7881b
loc_CCF5
        RTS                             ; CCF5 39

* Surface code 4 is a gap: the shaft behind the conveyor in mission 2 (X $0888) and two strips at the bridge of mission 3 (X $0BCC, $0E1C).
* Out: state $0A; in mission 2 (index 1) the record is freed at once, without counting item5_free_n or item6_free_n down.
* Where a floor lies below (missions 3 and 4) the item does not fall: state $0A has no landing, it glides on along the floor.
* Surface 7 (trap door in mission 4, X - Y = $19A0-$19BF) does the same: seen open in play, because the pointer list of the lift enemies of mission 2
* leaves $B3 in $0AF8 (b0:5D3D, b4:426E)
item_check_belt_end
        LDA    <$1B,X                   ; CCF6 a6881b  state
        ANDA   #$7F                     ; CCF9 847f
        CMPA   #$0A                     ; CCFB 810a  already there
        BEQ    loc_CD20                 ; CCFD 2721
        CMPA   #$12                     ; CCFF 8112  being removed
        BEQ    loc_CD20                 ; CD01 271d
        LDA    col_surface              ; CD03 b60b4a  kind of map box touched
        CMPA   #$04                     ; CD06 8104  gap or end of the belt
        BEQ    loc_CD0E                 ; CD08 2704
        CMPA   #$07                     ; CD0A 8107  trap door in front of the throne, mission 4
        BNE    loc_CD20                 ; CD0C 2612
loc_CD0E
        LDA    #$0A                     ; CD0E 860a  pushed toward its facing
        STA    <$1B,X                   ; CD10 a7881b
        LDA    <mission                 ; CD13 9636  0-3
        CMPA   #$01                     ; CD15 8101
        BNE    loc_CD20                 ; CD17 2607
        LDA    #$12                     ; CD19 8612  only for the picture of this frame: the record is freed below
        STA    <$1B,X                   ; CD1B a7881b
        CLR    ,X                       ; CD1E 6f84  free the record; the counters of loose knives and dynamite keep their value
loc_CD20
        RTS                             ; CD20 39

* An item on the floor (states 5, 6, $13, 8) without floor contact starts to fall ($0B). In: X = item, col_floor ($0B4D).
* State 5 never gets here, item_next_state skips it; state 8 is set only on a floor
item_check_drop
        LDA    <$1B,X                   ; CD21 a6881b  state
        ANDA   #$7F                     ; CD24 847f
        CMPA   #$05                     ; CD26 8105
        BEQ    loc_CD48                 ; CD28 271e
        CMPA   #$06                     ; CD2A 8106  rolls or slides
        BEQ    loc_CD48                 ; CD2C 271a
        CMPA   #$13                     ; CD2E 8113  kicked
        BEQ    loc_CD48                 ; CD30 2716
        CMPA   #$08                     ; CD32 8108  lands
        BEQ    loc_CD48                 ; CD34 2712
        CMPA   #$00                     ; CD36 8100  these four compares have no effect, the default is the same exit
        BEQ    loc_CD60                 ; CD38 2726
        CMPA   #$0A                     ; CD3A 810a
        BEQ    loc_CD60                 ; CD3C 2722
        CMPA   #$0B                     ; CD3E 810b
        BEQ    loc_CD60                 ; CD40 271e
        CMPA   #$12                     ; CD42 8112
        BEQ    loc_CD60                 ; CD44 271a
        BRA    loc_CD60                 ; CD46 2018
loc_CD48
        LDA    col_floor                ; CD48 b60b4d  col_floor: b7-b4 = probe 1-4 stands on something
        ANDA   #$F0                     ; CD4B 84f0
        BNE    loc_CD60                 ; CD4D 2611  still on the floor
        LDA    #$0B                     ; CD4F 860b  straight fall; seen only by force, with a rock kicked over the ledge of mission 3
        STA    <$1B,X                   ; CD51 a7881b
        LDB    #$10                     ; CD54 c610  16 pixels on, over the edge
        LDA    <<$0D,X                  ; CD56 a60d  sign of the angle: b7 = toward -X
        BPL    loc_CD5B                 ; CD58 2a01
        NEGB                            ; CD5A 50
loc_CD5B
        SEX                             ; CD5B 1d
        ADDD   <<4,X                    ; CD5C e304  moved without a map test
        STD    <<4,X                    ; CD5E ed04
loc_CD60
        RTS                             ; CD60 39

* Surface code 5 is the water under the bridge of mission 3 (index 2, X $0C00-$0D7F, Z below $E8): state $0C with the splash, sound $8C.
* The same code puts players and enemies into state $18 (b1:5DDA)
* No item fell in during the long runs (forced: a thrown stick of dynamite); players do
item_check_destroy
        LDA    <$1B,X                   ; CD61 a6881b  state
        ANDA   #$7F                     ; CD64 847f
        CMPA   #$0C                     ; CD66 810c
        BEQ    loc_CD7B                 ; CD68 2711  is vanishing already
        LDA    col_surface              ; CD6A b60b4a  kind of map box touched
        CMPA   #$05                     ; CD6D 8105  water
        BNE    loc_CD7B                 ; CD6F 260a
        LDA    #$0C                     ; CD71 860c  splash picture, then the record is freed
        STA    <$1B,X                   ; CD73 a7881b
        LDA    #$8C                     ; CD76 868c  splash
        LBSR   far_sound_play           ; CD78 17313b
loc_CD7B
        RTS                             ; CD7B 39

* Start a ballistic flight. In: A = entry of item_launch_tbl, X = item record. Out: speeds, gravity and motion mode 2
item_launch
        LEAS   <<-$0F,S                 ; CD7C 3271  15 bytes, only one is used
        STA    ,S                       ; CD7E a7e4
        TFR    A,B                      ; CD80 1f89  B = entry * 6
        LSLB                            ; CD82 58
        ADDB   ,S                       ; CD83 ebe4
        LSLB                            ; CD85 58
        CLRA                            ; CD86 4f
        LDY    #item_launch_tbl         ; CD87 108ecdb0  X speed, Z speed, gravity
        LEAY   D,Y                      ; CD8B 31ab
        LDD    ,Y++                     ; CD8D eca1
        STD    <<$0F,X                  ; CD8F ed0f  X speed for facing right
        LDA    <<3,X                    ; CD91 a603  facing
        BPL    loc_CD9C                 ; CD93 2a07  facing b7: fly toward -X
        LDD    #$0000                   ; CD95 cc0000  mirror the speed
        SUBD   <<$0F,X                  ; CD98 a30f
        STD    <<$0F,X                  ; CD9A ed0f
loc_CD9C
        LDD    ,Y++                     ; CD9C eca1  next word of the entry
        STD    <$11,X                   ; CD9E ed8811  Z speed, up is positive
        LDD    ,Y++                     ; CDA1 eca1
        STD    <<$0D,X                  ; CDA3 ed0d  gravity, subtracted from the Z speed in each update
        LDA    ,X                       ; CDA5 a684
        ANDA   #$F0                     ; CDA7 84f0  replace the motion mode
        ORA    #$02                     ; CDA9 8a02  motion mode 2 = ballistic
        STA    ,X                       ; CDAB a784
        LEAS   <<$0F,S                  ; CDAD 326f
        RTS                             ; CDAF 39

* 18 entries: X speed, Z speed, gravity, all 8.8 fixed point, pixels per update.
* Entries 2, 5, 8 and $0C are not used
item_launch_tbl
        FDB    $0200,$0600,$0080        ; CDB0  0: drum and dynamite ejected
        FDB    $0380,$0240,$0100        ; CDB6  1: drum thrown
        FDB    $0400,$0600,$0080        ; CDBC  2
        FDB    $0200,$0600,$0080        ; CDC2  3: box ejected
        FDB    $0380,$0200,$0100        ; CDC8  4: box thrown
        FDB    $0800,$0200,$0100        ; CDCE  5
        FDB    $0200,$0600,$0100        ; CDD4  6: rock ejected
        FDB    $0400,$0200,$0100        ; CDDA  7: rock thrown
        FDB    $0200,$0600,$0080        ; CDE0  8
        FDB    $0200,$0600,$0080        ; CDE6  9: knife ejected
        FDB    $0200,$0600,$0100        ; CDEC  $0A: knife back from a wall
        FDB    $0200,$0400,$0080        ; CDF2  $0B: bat ejected or back from a wall
        FDB    $0200,$0600,$0080        ; CDF8  $0C
        FDB    $0600,$0600,$0100        ; CDFE  $0D: dynamite thrown
        FDB    $0200,$0400,$0080        ; CE04  $0E: dynamite back from a wall
        FDB    $0200,$0600,$0080        ; CE0A  $0F: whip ejected or back from a wall
        FDB    $0000,$0000,$0100        ; CE10  $10: straight fall
        FDB    $0400,$0000,$0100        ; CE16  $11: pushed into a gap

* Dynamite: after 32 updates at rest (state 5) start to burn (state 3). In: X = item
item5_fuse
        PSHS   U,Y,X,DP,B,A             ; CE1C 347e
        LDA    <$1B,X                   ; CE1E a6881b  state
        ANDA   #$7F                     ; CE21 847f
        CMPA   #$05                     ; CE23 8105
        BNE    loc_CE36                 ; CE25 260f  not at rest: +$19 belongs to the pose
        INC    <$19,X                   ; CE27 6c8819  updates at rest
        LDA    <$19,X                   ; CE2A a68819
        CMPA   #$20                     ; CE2D 8120  32 updates = 64 frames
        BCS    loc_CE36                 ; CE2F 2505
        LDA    #$03                     ; CE31 8603  burn
        STA    <$1B,X                   ; CE33 a7881b
loc_CE36
        PULS   A,B,DP,X,Y,U,PC          ; CE36 35fe

* Place a held item at the hand of its holder. In: X = item, +$1F = holder. Out: pose +2, X, Y, Z of the item.
* Entry address = holder table [type] + pose * stride [type] + column [holder type][item kind]; entry = item pose, signed X offset, signed Z offset
item_follow_holder
        PSHS   U,Y,X,DP,B,A             ; CE38 347e
        LEAS   <<-$0F,S                 ; CE3A 3271
        LDU    <$1F,X                   ; CE3C ee881f  record of the holder
        LDY    #hold_pose_tbls          ; CE3F 108eced5
        LDA    <<1,U                    ; CE43 a641  holder type
        ANDA   #$3F                     ; CE45 843f
        LSLA                            ; CE47 48
        LEAY   [A,Y]                    ; CE48 31b6  table of this holder type
        PSHS   Y                        ; CE4A 3420
        LDY    #hold_pose_stride        ; CE4C 108ecf1d  bytes per pose
        LDB    <<1,U                    ; CE50 e641
        ANDB   #$3F                     ; CE52 c43f
        LDA    B,Y                      ; CE54 a6a5
        PSHS   A                        ; CE56 3402
        LDB    <<2,U                    ; CE58 e642  holder pose without the mirror bit
        ANDB   #$7F                     ; CE5A c47f
        LDA    <<1,U                    ; CE5C a641
        ANDA   #$3F                     ; CE5E 843f
        CMPA   #$04                     ; CE60 8104  the big enemies 4-7
        BCS    loc_CE6A                 ; CE62 2506
        CMPA   #$08                     ; CE64 8108
        BCC    loc_CE6A                 ; CE66 2402  all others start at pose 0
        SUBB   #$47                     ; CE68 c047  the tables of holder types 4-7 begin at pose $47
loc_CE6A
        PULS   A                        ; CE6A 3502
        MUL                             ; CE6C 3d  pose * bytes per pose
        PULS   Y                        ; CE6D 3520
        LEAY   D,Y                      ; CE6F 31ab
        LDA    <<1,U                    ; CE71 a641
        ANDA   #$3F                     ; CE73 843f
        LSLA                            ; CE75 48
        LDU    #hold_column_tbls        ; CE76 cecf41  column by item type
        LEAU   [A,U]                    ; CE79 33d6
        LDA    <$17,X                   ; CE7B a68817
        ANDA   #$1F                     ; CE7E 841f  item kind
        LDB    A,U                      ; CE80 e6c6  $00, $03, $06 ...: byte offset of the column
        LEAY   B,Y                      ; CE82 31a5
        LDU    <$1F,X                   ; CE84 ee881f  holder
        LDB    ,Y                       ; CE87 e6a4  item pose, $7F = invisible
        STB    <<2,X                    ; CE89 e702
        LDB    <<1,Y                    ; CE8B e621  X offset for facing right
        LDA    <<3,X                    ; CE8D a603  mirror the X offset with the facing of the item
        BPL    loc_CE92                 ; CE8F 2a01
        NEGB                            ; CE91 50
loc_CE92
        SEX                             ; CE92 1d
        ADDD   <<4,U                    ; CE93 e344  X of the holder
        STD    <<4,X                    ; CE95 ed04  X of the holder + offset
        LDB    <<2,Y                    ; CE97 e622  height of the hand
        SEX                             ; CE99 1d
        ADDD   <<8,U                    ; CE9A e348
        STD    <<8,X                    ; CE9C ed08  Z of the holder + offset
        LDD    <<6,U                    ; CE9E ec46  same depth as the holder
        STD    <<6,X                    ; CEA0 ed06
        LDA    <<1,U                    ; CEA2 a641  holder type
        CMPA   #$03                     ; CEA4 8103  holder types 3, 8, 9, $0A, $22 and up:
        BEQ    loc_CEB4                 ; CEA6 270c
        CMPA   #$22                     ; CEA8 8122  types $22 and $23 throw too
        BCC    loc_CEB4                 ; CEAA 2408
        CMPA   #$0B                     ; CEAC 810b  types $0B-$21
        BCC    loc_CED1                 ; CEAE 2421
        CMPA   #$08                     ; CEB0 8108  players and types 4-7: always visible
        BCS    loc_CED1                 ; CEB2 251d
loc_CEB4
        LDA    <$17,X                   ; CEB4 a68817  items 5 and 6 are hidden
        ANDA   #$1F                     ; CEB7 841f
        CMPA   #$06                     ; CEB9 8106  knife
        BEQ    loc_CEC1                 ; CEBB 2704
        CMPA   #$05                     ; CEBD 8105  dynamite
        BNE    loc_CED1                 ; CEBF 2610
loc_CEC1
        LDA    <<2,U                    ; CEC1 a642  holder pose
        ANDA   #$7F                     ; CEC3 847f
        CMPA   #$30                     ; CEC5 8130  except in holder poses $30 and $31
        BEQ    loc_CED1                 ; CEC7 2708
        CMPA   #$31                     ; CEC9 8131
        BEQ    loc_CED1                 ; CECB 2704
        LDA    #$7F                     ; CECD 867f  the weapon stays unseen until the enemy throws it
        STA    <<2,X                    ; CECF a702
loc_CED1
        LEAS   <<$0F,S                  ; CED1 326f
        PULS   A,B,DP,X,Y,U,PC          ; CED3 35fe

* Hand position tables by holder type 0-$23, 0 = holder cannot carry
hold_pose_tbls
        FDB    hold_pos_0               ; CED5  players
        FDB    hold_pos_0               ; CED7
        FDB    $0000                    ; CED9
        FDB    hold_pos_0               ; CEDB  type 3
        FDB    held_item_pos_type4      ; CEDD  types 4-7
        FDB    held_item_pos_type4      ; CEDF
        FDB    held_item_pos_type4      ; CEE1
        FDB    held_item_pos_type4      ; CEE3
        FDB    held_item_pos_type8      ; CEE5  type 8
        FDB    held_item_pos_type9      ; CEE7  type 9
        FDB    held_item_pos_type10     ; CEE9  type $0A
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; CEEB
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; CEFB
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000 ; CF0B
        FDB    held_item_pos_type8      ; CF19  type $22
        FDB    held_item_pos_type9      ; CF1B  type $23

* Bytes per holder pose in the hand position tables, 3 per item column, by holder type 0-$23
hold_pose_stride
        FCB    $15,$15,$00,$15,$09,$09,$09,$09 ; CF1D
        FCB    $09,$12,$03,$00,$00,$00,$00,$00 ; CF25
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; CF2D
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; CF35
        FCB    $00,$00,$09,$12          ; CF3D

* Column offset tables by holder type 0-$23, 0 = holder cannot carry
hold_column_tbls
        FDB    hold_cols_0              ; CF41  players
        FDB    hold_cols_0              ; CF43
        FDB    $0000                    ; CF45
        FDB    hold_cols_0              ; CF47  type 3
        FDB    hold_cols_4              ; CF49  types 4-7
        FDB    hold_cols_4              ; CF4B
        FDB    hold_cols_4              ; CF4D
        FDB    hold_cols_4              ; CF4F
        FDB    hold_cols_8              ; CF51  type 8
        FDB    hold_cols_9              ; CF53  type 9
        FDB    hold_cols_a              ; CF55  type $0A
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; CF57
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; CF67
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000 ; CF77
        FDB    hold_cols_8              ; CF85  type $22
        FDB    hold_cols_9              ; CF87  type $23

* Holder types 0, 1, 3: column offset by item type 0-14, stride 21
hold_cols_0
        FCB    $00,$00,$00,$03,$06,$0F,$09,$0C,$00,$00,$00,$00,$00,$00,$12 ; CF89

* Holder types 4-7: item types 0, 3, 4, stride 9
hold_cols_4
        FCB    $00,$00,$00,$03,$06,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CF98

* Holder types 8 and $22: item types 6, 7, 5, stride 9
hold_cols_8
        FCB    $00,$00,$00,$00,$00,$06,$00,$03,$00,$00,$00,$00,$00,$00,$00 ; CFA7

* Holder types 9 and $23: item types 0, 3, 4, 6, 7, 5, stride 18
hold_cols_9
        FCB    $00,$00,$00,$03,$06,$0F,$09,$0C,$00,$00,$00,$00,$00,$00,$00 ; CFB6

* Holder type $0A: a single column, stride 3
hold_cols_a
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; CFC5

* Hand positions of holder types 0, 1, 3: 21 bytes per pose = 7 columns of item pose, dx, dz
* Columns: item types 0, 3, 4, 6, 7, 5, 14; 83 poses, continues to $D6A2
hold_pos_0
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$08,$38,$05,$08,$29,$05,$08,$29 ; CFD4  pose 0
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$08,$38,$06,$08,$2E,$05,$08,$2E ; CFE9  pose 1
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$08,$38,$06 ; CFFE
        FCB    $08,$2E,$05,$08,$2E      ; D00E

* Held item placement, continued: poses 3-$52 of the holder types 0, 1 (players) and 3. Reader: item_follow_holder $CE38; start: $CFD4.
* Record = holder pose (+2); entry of 3 bytes = item pose (b7 mirrored, $7F invisible), dx from the holder (negated when the item is
* mirrored), dz added to the holder's Z. Columns, picked through the offsets at $CF89: item types 0 barrel, 3 rock, 4 crate, 6 knife,
* 7 bat, 5 dynamite, 14 whip. The hold poses $30/$31 are the two that show items 5 and 6 in the hand of the types 3, 8-$0A, $22, $23.
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$08,$38,$05,$08,$29,$05,$08,$29 ; D013  pose 03
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28,$00,$08,$28 ; D028  pose 04
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28,$00,$08,$28 ; D03D  pose 05
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28,$01,$08,$28 ; D052  pose 06
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28,$01,$08,$28 ; D067  pose 07
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$31,$01,$FD,$36,$05,$09,$31,$05,$09,$31 ; D07C  pose 08
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$2C,$01,$00,$38,$05,$09,$2C,$05,$09,$2C ; D091  pose 09
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0A6  pose 0A: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0BB  pose 0B: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0D0  pose 0C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0E5  pose 0D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D0FA  pose 0E: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$86,$10,$15,$0C,$0E,$1A,$86,$10,$15,$85,$10,$15 ; D10F  pose 0F
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$02,$08,$08,$86,$13,$00,$02,$08,$08,$02,$08,$08 ; D124  pose 10
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D139  pose 11: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D14E  pose 12: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D163  pose 13: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D178  pose 14: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D18D  pose 15: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D1A2  pose 16: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$04,$FE,$38,$7F,$00,$00,$7F,$00,$00 ; D1B7  pose 17
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$07,$18,$28,$05,$1E,$28,$07,$18,$28,$07,$1A,$28 ; D1CC  pose 18
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$08,$F0,$18,$06,$F0,$18,$08,$F0,$18,$08,$F0,$18 ; D1E1  pose 19
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F4,$30,$8C,$EE,$24,$89,$F4,$30,$89,$F4,$30 ; D1F6  pose 1A
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$1A,$22,$01,$FC,$3C,$09,$1A,$22,$09,$1A,$22 ; D20B  pose 1B
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D220  pose 1C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D235  pose 1D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F8,$32,$8C,$EF,$27,$89,$F8,$32,$89,$F8,$32 ; D24A  pose 1E
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$01,$F4,$40,$7F,$00,$00,$7F,$00,$00 ; D25F  pose 1F
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0E,$10,$38,$8C,$0A,$3A,$0E,$10,$38,$0E,$10,$38 ; D274  pose 20
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$08,$27,$0C,$08,$28,$0D,$08,$27,$0D,$08,$27 ; D289  pose 21
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0B,$FC,$3C,$7F,$00,$00,$7F,$00,$00 ; D29E  pose 22
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$3E,$11,$FC,$36,$09,$FE,$3E,$09,$FE,$3E ; D2B3  pose 23
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$12,$F6,$31,$7F,$00,$00,$7F,$00,$00 ; D2C8  pose 24
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$13,$FC,$38,$7F,$00,$00,$7F,$00,$00 ; D2DD  pose 25
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0C,$10,$22,$7F,$00,$00,$7F,$00,$00 ; D2F2  pose 26
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$32,$8C,$14,$38,$09,$FE,$32,$09,$FE,$32 ; D307  pose 27
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$F4,$30,$14,$0C,$35,$09,$F4,$30,$09,$F4,$30 ; D31C  pose 28
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FC,$32,$14,$0A,$37,$09,$FC,$32,$09,$FC,$32 ; D331  pose 29
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$F9,$1A,$0C,$FA,$1B,$0D,$F9,$1A,$0D,$F9,$1A ; D346  pose 2A
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$0D,$21,$0C,$0E,$22,$0D,$0D,$21,$0D,$0D,$21 ; D35B  pose 2B
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$8F,$08,$1E,$0C,$0A,$21,$8F,$08,$1E,$8F,$08,$1E ; D370  pose 2C
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$0E,$26,$7F,$00,$00,$7F,$00,$00 ; D385  pose 2D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$90,$F6,$38,$01,$EF,$44,$90,$F6,$38,$8F,$F6,$38 ; D39A  pose 2E
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$05,$30,$01,$02,$3F,$00,$05,$30,$00,$05,$30 ; D3AF  pose 2F
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$E4,$33,$10,$00,$00,$87,$E4,$33,$91,$E8,$14 ; D3C4  pose 30
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$F6,$40,$10,$00,$00,$87,$F6,$40,$92,$EE,$30 ; D3D9  pose 31
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$93,$1E,$FE ; D3EE  pose 32
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$94,$F8,$04 ; D403  pose 33
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D418  pose 34: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D42D  pose 35: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$10,$30,$01,$0A,$3D,$01,$10,$30,$01,$10,$30 ; D442  pose 36
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$05,$2E,$08,$08,$28,$0B,$05,$2E,$0B,$05,$2E ; D457  pose 37
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$05,$28,$01,$02,$34,$00,$05,$28,$00,$04,$26 ; D46C  pose 38
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$10,$2C,$05,$16,$32,$0B,$10,$2C,$86,$15,$28 ; D481  pose 39
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$8B,$EA,$27,$85,$E4,$2A,$8B,$EA,$27,$06,$EA,$27 ; D496  pose 3A
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$EE,$30,$01,$EC,$3E,$00,$EE,$30,$00,$EC,$34 ; D4AB  pose 3B
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$01,$E6,$3C,$7F,$00,$00,$7F,$00,$00 ; D4C0  pose 3C
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D4D5  pose 3D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D4EA  pose 3E: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D4FF  pose 3F: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D514  pose 40: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D529  pose 41: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D53E  pose 42: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D553  pose 43: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D568  pose 44: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D57D  pose 45: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D592  pose 46: no item visible
        FCB    $05,$0E,$00,$04,$18,$FD,$00,$1E,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5A7  pose 47: both hands, lifting or carrying
        FCB    $00,$0D,$18,$03,$10,$20,$05,$10,$18,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5BC  pose 48: both hands, lifting or carrying
        FCB    $0E,$10,$38,$04,$00,$38,$01,$00,$38,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5D1  pose 49: both hands, lifting or carrying
        FCB    $01,$F0,$3D,$04,$00,$38,$01,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5E6  pose 4A: both hands, lifting or carrying
        FCB    $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D5FB  pose 4B: both hands, lifting or carrying
        FCB    $01,$F0,$3D,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D610  pose 4C: both hands, lifting or carrying
        FCB    $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D625  pose 4D: both hands, lifting or carrying
        FCB    $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D63A  pose 4E: both hands, lifting or carrying
        FCB    $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D64F  pose 4F: both hands, lifting or carrying
        FCB    $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D664  pose 50: both hands, lifting or carrying
        FCB    $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D679  pose 51: both hands, lifting or carrying
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D68E  pose 52: no item visible

* same for holder types 4-7, the big enemies: columns barrel, rock, crate; 12 records, record = pose - $47
held_item_pos_type4
        FCB    $05,$0E,$02,$04,$1C,$00,$00,$1E,$02 ; D6A3  pose 47
        FCB    $00,$0D,$1C,$03,$0A,$2A,$05,$0C,$26 ; D6AC  pose 48
        FCB    $0E,$04,$44,$04,$F8,$44,$01,$F8,$46 ; D6B5  pose 49
        FCB    $01,$F0,$4E,$04,$00,$45,$01,$00,$4C ; D6BE  pose 4A
        FCB    $01,$F0,$4C,$04,$00,$43,$01,$00,$4A ; D6C7  pose 4B
        FCB    $01,$F0,$4C,$04,$00,$43,$01,$00,$4A ; D6D0  pose 4C
        FCB    $01,$F0,$4E,$04,$00,$45,$01,$00,$4C ; D6D9  pose 4D
        FCB    $02,$F0,$4D,$04,$00,$47,$81,$00,$4C ; D6E2  pose 4E
        FCB    $02,$F0,$4D,$04,$00,$47,$81,$00,$4C ; D6EB  pose 4F
        FCB    $02,$F0,$4B,$04,$00,$45,$81,$00,$4A ; D6F4  pose 50
        FCB    $02,$F0,$4B,$04,$00,$45,$81,$00,$4A ; D6FD  pose 51
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0 ; D706  pose 52: no item visible

* same for holder types 8 and $22: columns knife, bat, dynamite; 83 poses
held_item_pos_type8
        FCB    $05,$08,$29,$02,$08,$3C,$05,$08,$29 ; D70F  pose 00
        FCB    $06,$08,$2E,$02,$08,$3C,$06,$08,$2E ; D718  pose 01
        FCB    $06,$08,$2E,$03,$06,$36,$06,$08,$2E ; D721  pose 02
        FCB    $05,$08,$29,$03,$06,$36,$05,$08,$29 ; D72A  pose 03
        FCB    $00,$08,$28,$01,$F8,$36,$00,$08,$28 ; D733  pose 04
        FCB    $00,$08,$28,$01,$F8,$36,$00,$08,$28 ; D73C  pose 05
        FCB    $01,$08,$28,$01,$FE,$36,$01,$08,$28 ; D745  pose 06
        FCB    $01,$08,$28,$01,$FE,$36,$01,$08,$28 ; D74E  pose 07
        FCB    $05,$09,$31,$01,$FD,$36,$05,$09,$31 ; D757  pose 08
        FCB    $05,$09,$2C,$01,$00,$38,$05,$09,$2C ; D760  pose 09
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D769  pose 0A: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D772  pose 0B: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D77B  pose 0C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D784  pose 0D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D78D  pose 0E: no item visible
        FCB    $86,$10,$15,$0C,$0A,$14,$86,$10,$15 ; D796  pose 0F
        FCB    $86,$13,$F8,$86,$13,$FE,$02,$08,$08 ; D79F  pose 10
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7A8  pose 11: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7B1  pose 12: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7BA  pose 13: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7C3  pose 14: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7CC  pose 15: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D7D5  pose 16: no item visible
        FCB    $04,$FE,$30,$7F,$00,$00,$7F,$00,$F8 ; D7DE  pose 17
        FCB    $07,$18,$28,$05,$1E,$28,$07,$18,$28 ; D7E7  pose 18
        FCB    $08,$F0,$18,$06,$FE,$18,$08,$F0,$18 ; D7F0  pose 19
        FCB    $89,$F4,$30,$8C,$EE,$24,$89,$F4,$30 ; D7F9  pose 1A
        FCB    $09,$1A,$22,$01,$FC,$3C,$09,$1A,$22 ; D802  pose 1B
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D80B  pose 1C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D814  pose 1D: no item visible
        FCB    $89,$F8,$32,$8C,$EF,$27,$89,$F8,$32 ; D81D  pose 1E
        FCB    $7F,$00,$00,$01,$F4,$40,$7F,$00,$00 ; D826  pose 1F
        FCB    $0E,$10,$38,$8C,$0A,$3A,$0E,$10,$38 ; D82F  pose 20
        FCB    $0D,$08,$27,$0C,$08,$28,$0D,$08,$27 ; D838  pose 21
        FCB    $7F,$00,$00,$0B,$FC,$3C,$7F,$00,$00 ; D841  pose 22
        FCB    $09,$FE,$3E,$11,$FC,$36,$09,$FE,$3E ; D84A  pose 23
        FCB    $7F,$00,$00,$12,$F6,$31,$7F,$00,$00 ; D853  pose 24
        FCB    $7F,$00,$00,$13,$FC,$38,$7F,$00,$00 ; D85C  pose 25
        FCB    $7F,$00,$00,$0C,$10,$22,$7F,$00,$00 ; D865  pose 26
        FCB    $09,$FE,$32,$8C,$14,$38,$09,$FE,$32 ; D86E  pose 27
        FCB    $09,$F4,$30,$14,$0C,$35,$09,$F4,$30 ; D877  pose 28
        FCB    $09,$FC,$32,$14,$0A,$37,$09,$FC,$32 ; D880  pose 29
        FCB    $0D,$F9,$1A,$0C,$FA,$1B,$0D,$F9,$1A ; D889  pose 2A
        FCB    $0D,$0D,$21,$0C,$0E,$22,$0D,$0D,$21 ; D892  pose 2B
        FCB    $8F,$08,$1E,$0C,$0A,$21,$8F,$08,$1E ; D89B  pose 2C
        FCB    $7F,$00,$00,$7F,$0E,$26,$7F,$00,$00 ; D8A4  pose 2D: no item visible
        FCB    $90,$F6,$38,$01,$EF,$44,$90,$F6,$38 ; D8AD  pose 2E
        FCB    $00,$05,$30,$01,$02,$3F,$00,$05,$30 ; D8B6  pose 2F
        FCB    $87,$E8,$36,$10,$00,$00,$87,$E8,$36 ; D8BF  pose 30
        FCB    $87,$FE,$3E,$10,$00,$00,$87,$FE,$3E ; D8C8  pose 31
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8D1  pose 32: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8DA  pose 33: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8E3  pose 34: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D8EC  pose 35: no item visible
        FCB    $01,$10,$30,$01,$0A,$3D,$01,$10,$30 ; D8F5  pose 36
        FCB    $0B,$05,$2E,$08,$08,$28,$0B,$05,$2E ; D8FE  pose 37
        FCB    $0B,$F9,$1E,$08,$FC,$18,$0B,$F9,$1E ; D907  pose 38
        FCB    $06,$E5,$20,$8C,$E6,$23,$06,$E5,$20 ; D910  pose 39
        FCB    $01,$F6,$2F,$01,$F2,$3E,$01,$F6,$2F ; D919  pose 3A
        FCB    $06,$EE,$24,$8C,$F0,$26,$06,$F6,$26 ; D922  pose 3B
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D92B  pose 3C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D934  pose 3D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D93D  pose 3E: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D946  pose 3F: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D94F  pose 40: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D958  pose 41: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D961  pose 42: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D96A  pose 43: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D973  pose 44: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D97C  pose 45: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D985  pose 46: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D98E  pose 47: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D997  pose 48: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9A0  pose 49: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9A9  pose 4A: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9B2  pose 4B: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9BB  pose 4C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9C4  pose 4D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9CD  pose 4E: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9D6  pose 4F: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9DF  pose 50: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9E8  pose 51: no item visible
        FCB    $7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; D9F1  pose 52: no item visible

* same for holder types 9 and $23: columns barrel, rock, crate, knife, bat, dynamite; 83 poses
held_item_pos_type9
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$07,$3A,$05,$08,$29 ; D9FA  pose 00
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$05,$3B,$06,$08,$2E ; DA0C  pose 01
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$08,$2E,$03,$05,$3B,$06,$08,$2E ; DA1E  pose 02
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$08,$29,$02,$07,$3A,$05,$08,$29 ; DA30  pose 03
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28 ; DA42  pose 04
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$08,$28,$01,$F8,$36,$00,$08,$28 ; DA54  pose 05
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28 ; DA66  pose 06
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$08,$28,$01,$FE,$36,$01,$08,$28 ; DA78  pose 07
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$31,$01,$FD,$36,$05,$09,$31 ; DA8A  pose 08
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$05,$09,$2C,$01,$00,$38,$05,$09,$2C ; DA9C  pose 09
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAAE  pose 0A: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAC0  pose 0B: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAD2  pose 0C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAE4  pose 0D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DAF6  pose 0E: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$86,$10,$15,$0C,$0E,$1A,$86,$10,$15 ; DB08  pose 0F
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$02,$08,$08,$86,$13,$00,$02,$08,$08 ; DB1A  pose 10
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB2C  pose 11: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB3E  pose 12: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB50  pose 13: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB62  pose 14: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB74  pose 15: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DB86  pose 16: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$04,$FE,$38,$7F,$00,$00 ; DB98  pose 17
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$07,$18,$28,$05,$1E,$28,$07,$18,$28 ; DBAA  pose 18
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$08,$F0,$18,$06,$FA,$18,$08,$F0,$18 ; DBBC  pose 19
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F4,$30,$8C,$EE,$24,$89,$F4,$30 ; DBCE  pose 1A
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$1A,$22,$01,$FC,$3C,$09,$1A,$22 ; DBE0  pose 1B
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DBF2  pose 1C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DC04  pose 1D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$89,$F8,$32,$8C,$EF,$27,$89,$F8,$32 ; DC16  pose 1E
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$01,$F4,$40,$7F,$00,$00 ; DC28  pose 1F
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0E,$10,$38,$8C,$0A,$3A,$0E,$10,$38 ; DC3A  pose 20
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$08,$27,$0C,$08,$28,$0D,$08,$27 ; DC4C  pose 21
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0B,$FC,$3C,$7F,$00,$00 ; DC5E  pose 22
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$3E,$11,$FC,$36,$09,$FE,$3E ; DC70  pose 23
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$12,$F6,$31,$7F,$00,$00 ; DC82  pose 24
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$13,$FC,$38,$7F,$00,$00 ; DC94  pose 25
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$0C,$10,$22,$7F,$00,$00 ; DCA6  pose 26
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FE,$32,$8C,$14,$38,$09,$FE,$32 ; DCB8  pose 27
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$F4,$30,$14,$0C,$35,$09,$F4,$30 ; DCCA  pose 28
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$09,$FC,$32,$14,$0A,$37,$09,$FC,$32 ; DCDC  pose 29
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$F9,$1A,$0C,$FA,$1B,$0D,$F9,$1A ; DCEE  pose 2A
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0D,$0D,$21,$0C,$0E,$22,$0D,$0D,$21 ; DD00  pose 2B
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$8F,$08,$1E,$0C,$0A,$21,$8F,$08,$1E ; DD12  pose 2C
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$0E,$26,$7F,$00,$00 ; DD24  pose 2D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$90,$F6,$38,$01,$EF,$44,$90,$F6,$38 ; DD36  pose 2E
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$00,$05,$30,$01,$02,$3F,$00,$05,$30 ; DD48  pose 2F
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$E2,$36,$10,$00,$00,$87,$E2,$36 ; DD5A  pose 30
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$87,$F6,$40,$10,$00,$00,$87,$F6,$40 ; DD6C  pose 31
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DD7E  pose 32: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DD90  pose 33: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DDA2  pose 34: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DDB4  pose 35: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$10,$30,$01,$0A,$3D,$01,$10,$30 ; DDC6  pose 36
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$05,$2E,$08,$08,$28,$0B,$05,$2E ; DDD8  pose 37
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$0B,$F9,$1E,$08,$FC,$18,$0B,$F9,$1E ; DDEA  pose 38
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$E5,$20,$8C,$E6,$23,$06,$E5,$20 ; DDFC  pose 39
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$01,$F6,$2F,$01,$F2,$3E,$01,$F6,$2F ; DE0E  pose 3A
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$06,$EE,$24,$8C,$F0,$26,$06,$F6,$26 ; DE20  pose 3B
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE32  pose 3C: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE44  pose 3D: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE56  pose 3E: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE68  pose 3F: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE7A  pose 40: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE8C  pose 41: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DE9E  pose 42: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEB0  pose 43: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEC2  pose 44: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DED4  pose 45: no item visible
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEE6  pose 46: no item visible
        FCB    $05,$0E,$00,$04,$18,$FD,$00,$1E,$00,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DEF8  pose 47: both hands, lifting or carrying
        FCB    $00,$0D,$18,$03,$10,$20,$05,$10,$18,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF0A  pose 48: both hands, lifting or carrying
        FCB    $0E,$10,$38,$04,$00,$38,$01,$00,$38,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF1C  pose 49: both hands, lifting or carrying
        FCB    $01,$F0,$3D,$04,$00,$38,$01,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF2E  pose 4A: both hands, lifting or carrying
        FCB    $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF40  pose 4B: both hands, lifting or carrying
        FCB    $01,$F0,$3D,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF52  pose 4C: both hands, lifting or carrying
        FCB    $01,$F0,$3C,$04,$00,$37,$01,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF64  pose 4D: both hands, lifting or carrying
        FCB    $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF76  pose 4E: both hands, lifting or carrying
        FCB    $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF88  pose 4F: both hands, lifting or carrying
        FCB    $02,$F0,$3C,$04,$00,$39,$81,$00,$3C,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DF9A  pose 50: both hands, lifting or carrying
        FCB    $02,$F0,$3B,$04,$00,$38,$81,$00,$3B,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DFAC  pose 51: both hands, lifting or carrying
        FCB    $7F,$00,$00,$7F,$00,$F0,$7F,$00,$F0,$7F,$00,$00,$7F,$00,$00,$7F,$00,$00 ; DFBE  pose 52: no item visible

* same for holder type $0A: whip only; 52 poses, continues at $E000
held_item_pos_type10
        FCB    $05,$08,$2E              ; DFD0  pose 00
        FCB    $05,$08,$2E              ; DFD3  pose 01
        FCB    $05,$08,$2A              ; DFD6  pose 02
        FCB    $05,$08,$2A              ; DFD9  pose 03
        FCB    $00,$08,$28              ; DFDC  pose 04
        FCB    $00,$08,$28              ; DFDF  pose 05
        FCB    $01,$08,$28              ; DFE2  pose 06
        FCB    $01,$08,$28              ; DFE5  pose 07
        FCB    $05,$05,$31              ; DFE8  pose 08
        FCB    $05,$07,$2C              ; DFEB  pose 09
        FCB    $7F,$00,$00              ; DFEE  pose 0A: no item visible
        FCB    $7F,$00,$00              ; DFF1  pose 0B: no item visible
        FCB    $7F,$00,$00              ; DFF4  pose 0C: no item visible
        FCB    $7F,$00,$00              ; DFF7  pose 0D: no item visible
        FCB    $7F,$00,$00              ; DFFA  pose 0E: no item visible
        FCB    $85,$10,$15              ; DFFD  pose 0F

* Rest of the table for holder type $0A, poses $10-$33. The ROM self test at $B893 sums $8000-$DFFF and uses this address as its end
selftest_sum_end
        FCB    $02,$08,$08              ; E000  pose 10
        FCB    $7F,$00,$00              ; E003  pose 11: no item visible
        FCB    $7F,$00,$00              ; E006  pose 12: no item visible
        FCB    $7F,$00,$00              ; E009  pose 13: no item visible
        FCB    $7F,$00,$00              ; E00C  pose 14: no item visible
        FCB    $7F,$00,$00              ; E00F  pose 15: no item visible
        FCB    $7F,$00,$00              ; E012  pose 16: no item visible
        FCB    $7F,$00,$00              ; E015  pose 17: no item visible
        FCB    $07,$1A,$28              ; E018  pose 18
        FCB    $08,$F0,$18              ; E01B  pose 19
        FCB    $89,$F4,$30              ; E01E  pose 1A
        FCB    $09,$1A,$22              ; E021  pose 1B
        FCB    $7F,$00,$00              ; E024  pose 1C: no item visible
        FCB    $7F,$00,$00              ; E027  pose 1D: no item visible
        FCB    $89,$F8,$32              ; E02A  pose 1E
        FCB    $7F,$00,$00              ; E02D  pose 1F: no item visible
        FCB    $0E,$10,$38              ; E030  pose 20
        FCB    $0D,$08,$27              ; E033  pose 21
        FCB    $7F,$00,$00              ; E036  pose 22: no item visible
        FCB    $09,$FE,$3E              ; E039  pose 23
        FCB    $7F,$00,$00              ; E03C  pose 24: no item visible
        FCB    $7F,$00,$00              ; E03F  pose 25: no item visible
        FCB    $7F,$00,$00              ; E042  pose 26: no item visible
        FCB    $09,$FE,$32              ; E045  pose 27
        FCB    $09,$F4,$30              ; E048  pose 28
        FCB    $09,$FC,$32              ; E04B  pose 29
        FCB    $0D,$F9,$1A              ; E04E  pose 2A
        FCB    $0D,$0D,$21              ; E051  pose 2B
        FCB    $8F,$08,$1E              ; E054  pose 2C
        FCB    $7F,$00,$00              ; E057  pose 2D: no item visible
        FCB    $8F,$F6,$38              ; E05A  pose 2E
        FCB    $7F,$05,$38              ; E05D  pose 2F: no item visible
        FCB    $91,$F0,$14              ; E060  pose 30
        FCB    $92,$F8,$30              ; E063  pose 31
        FCB    $93,$22,$00              ; E066  pose 32
        FCB    $94,$04,$04              ; E069  pose 33
        FCB    $6C                      ; E06C  equal to the low byte of its own address, like the bytes behind the other blocks ($F8F5, $F95A, $F9EC, $FAFB, $FBFC, $FD6C)
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; E06D
        FCB    $FF,$FF,$FF              ; E07D
