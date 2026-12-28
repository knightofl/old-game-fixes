* bank5_stage_item_code - starts at $5C9C

* Item kind 1, the lift of mission 1. In: X = item, called on every second frame, as all item handlers here ($BB91). +$1B = state, b7 = started.
item_lift
        LDY    #item_lift_tbl           ; 5C9C 108e5ca8  handler by state
        LDA    <$1B,X                   ; 5CA0 a6881b
        ANDA   #$7F                     ; 5CA3 847f
        LSLA                            ; 5CA5 48
        JMP    [A,Y]                    ; 5CA6 6eb6
item_lift_tbl
        FDB    lift_wait_call           ; 5CA8
        FDB    lift_go_up               ; 5CAA
        FDB    lift_wait_players        ; 5CAC
        FDB    lift_go_down             ; 5CAE
        FDB    lift_free                ; 5CB0

* State 0: down at z $100. Goes up when the waves of enemies from the other lift are over (gate_flags b2).
lift_wait_call
        LDA    gate_flags               ; 5CB2 b60aec
        ANDA   #$04                     ; 5CB5 8404
        BEQ    b5_loc_5CBE              ; 5CB7 2705
        LDA    #$01                     ; 5CB9 8601  state 1
        STA    <$1B,X                   ; 5CBB a7881b
b5_loc_5CBE
        RTS                             ; 5CBE 39

* State 1: up by 2 pixels per call to z $1C0. The boss (ninth enemy record) stands on it, in pose 3 turned to the left; at the top he comes into play.
lift_go_up
        PSHS   U                        ; 5CBF 3440
        LDU    #enemies                 ; 5CC1 ce045e  address of enemy record 8
        LDB    #$08                     ; 5CC4 c608
        LDA    #$55                     ; 5CC6 8655
        MUL                             ; 5CC8 3d
        LEAU   D,U                      ; 5CC9 33cb
        LDA    #$83                     ; 5CCB 8683  pose 3, mirrored
        STA    <<2,U                    ; 5CCD a742
        LDA    #$80                     ; 5CCF 8680  looks to the left
        STA    <<3,U                    ; 5CD1 a743
        LDA    <$1B,X                   ; 5CD3 a6881b  b7 clear = first call
        BMI    b5_loc_5CE2              ; 5CD6 2b0a
        ORA    #$80                     ; 5CD8 8a80
        STA    <$1B,X                   ; 5CDA a7881b
        LDA    #$10                     ; 5CDD 8610  sound $10: lift moves, sent past the attract mode test
        STA    IO_SOUNDLATCH            ; 5CDF b7380e
b5_loc_5CE2
        LDD    <<8,X                    ; 5CE2 ec08  2 pixels up
        ADDD   #$0002                   ; 5CE4 c30002
        STD    <<8,X                    ; 5CE7 ed08
        CMPD   #$01C0                   ; 5CE9 108301c0
        BCS    b5_loc_5CFF              ; 5CED 2510  not yet at the top
        LDD    #$01C0                   ; 5CEF cc01c0  height of the platform in the hall
        STD    <<8,X                    ; 5CF2 ed08
        LDA    #$02                     ; 5CF4 8602  state 2: wait for the players
        STA    <$1B,X                   ; 5CF6 a7881b
        LDA    ,U                       ; 5CF9 a6c4  b6 = in play: the boss may act and be hit
        ORA    #$40                     ; 5CFB 8a40
        STA    ,U                       ; 5CFD a7c4
b5_loc_5CFF
        LDA    ,U                       ; 5CFF a6c4  active, movement by direction and speed; b6 stays off on the way
        ORA    #$81                     ; 5D01 8a81
        STA    ,U                       ; 5D03 a7c4
        LDD    <<4,X                    ; 5D05 ec04  stands in the middle of the lift ...
        ADDD   #$0000                   ; 5D07 c30000
        STD    <<4,U                    ; 5D0A ed44  x of the boss
        LDD    <<6,X                    ; 5D0C ec06  ... 4 pixels nearer to the viewer
        ADDD   #$FFFC                   ; 5D0E c3fffc
        STD    <<6,U                    ; 5D11 ed46
        LDD    <<8,X                    ; 5D13 ec08  same height
        ADDD   #$0000                   ; 5D15 c30000
        STD    <<8,U                    ; 5D18 ed48
        LDA    <$1B,X                   ; 5D1A a6881b  state 2 = arrived in this call
        CMPA   #$02                     ; 5D1D 8102
        BNE    b5_loc_5D2B              ; 5D1F 260a
        LDB    #$FF                     ; 5D21 c6ff  short pause, so that the sound CPU has read the last command
b5_loc_5D23
        DECB                            ; 5D23 5a
        BNE    b5_loc_5D23              ; 5D24 26fd
        LDA    #$FE                     ; 5D26 86fe  sound $FE: effect off
        STA    IO_SOUNDLATCH            ; 5D28 b7380e
b5_loc_5D2B
        PULS   U,PC                     ; 5D2B 35c0

* State 2: the lift waits at the top until both players have walked onto it at the end of the mission ($AFC6; a missing player counts as ready).
lift_wait_players
        LDA    <$1B,X                   ; 5D2D a6881b  b7 clear = first call
        BMI    b5_loc_5D41              ; 5D30 2b0f
        ORA    #$80                     ; 5D32 8a80
        STA    <$1B,X                   ; 5D34 a7881b
        LDB    #$FF                     ; 5D37 c6ff  short pause for the sound CPU
b5_loc_5D39
        DECB                            ; 5D39 5a
        BNE    b5_loc_5D39              ; 5D3A 26fd
        LDA    #$03                     ; 5D3C 8603  sound $03
        JSR    sound_play_b5            ; 5D3E bd66e2
b5_loc_5D41
        LDA    lift_flags               ; 5D41 b60e1a  b0, b1 = players ready
        ANDA   #$03                     ; 5D44 8403
        CMPA   #$03                     ; 5D46 8103
        BNE    b5_loc_5D4F              ; 5D48 2605
        LDA    #$03                     ; 5D4A 8603  state 3
        STA    <$1B,X                   ; 5D4C a7881b
b5_loc_5D4F
        RTS                             ; 5D4F 39

* State 3: down by 2 pixels per call to z $100. The players are not updated meanwhile ($AFD0); their height is copied from the lift.
lift_go_down
        LDA    <$1B,X                   ; 5D50 a6881b  b7 clear = first call
        BMI    b5_loc_5D5F              ; 5D53 2b0a
        ORA    #$80                     ; 5D55 8a80
        STA    <$1B,X                   ; 5D57 a7881b
        LDA    #$10                     ; 5D5A 8610  sound $10: lift moves
        JSR    sound_play_b5            ; 5D5C bd66e2
b5_loc_5D5F
        LDD    <<8,X                    ; 5D5F ec08  2 pixels down
        SUBD   #$0002                   ; 5D61 830002
        STD    <<8,X                    ; 5D64 ed08
        CMPD   #$0100                   ; 5D66 10830100
        BCC    lift_carry_players       ; 5D6A 241b  not yet at the bottom
        LDD    #$0100                   ; 5D6C cc0100  ground
        STD    <<8,X                    ; 5D6F ed08
        LDA    #$04                     ; 5D71 8604  state 4
        STA    <$1B,X                   ; 5D73 a7881b
        LDA    lift_flags               ; 5D76 b60e1a
        ORA    #$04                     ; 5D79 8a04  b2 = arrived, the walk-out script goes on
        STA    lift_flags               ; 5D7B b70e1a
        LDA    #$FE                     ; 5D7E 86fe  sound $FE: effect off
        JSR    sound_play_b5            ; 5D80 bd66e2
        LDA    #$02                     ; 5D83 8602  sprite palette set 2, for the next mission
        STA    <pal_set_spr             ; 5D85 974b
lift_carry_players
        LDD    <<8,X                    ; 5D87 ec08  carry both players
        STD    p1_z                     ; 5D89 fd03aa  z of player 1
        STD    player2+$08              ; 5D8C fd0408  z of player 2, also when he does not play
        RTS                             ; 5D8F 39

* State 4: free the item when it is more than 64 pixels left of the camera.
lift_free
        LDD    <<4,X                    ; 5D90 ec04
        ADDD   #$0040                   ; 5D92 c30040
        CMPD   <cam_x                   ; 5D95 10933c
        BCC    b5_loc_5DA5              ; 5D98 240b
        LDD    #$0000                   ; 5D9A cc0000  record free, lift_flags and pointer cleared
        STA    ,X                       ; 5D9D a784
        STA    lift_flags               ; 5D9F b70e1a
        STD    lift_item                ; 5DA2 fd0e1b
b5_loc_5DA5
        RTS                             ; 5DA5 39

* Item kind 2: roller at the end of the conveyor belt, poses 0-2 for ever. The timer is never cleared, so after the first 8 calls the picture
* changes in every call (2 frames); each time the timer wraps the roller stands still for 8 calls. See analysis/bugs/b5a.md.
* The kinds 3-7 of the table BC27 also point here, but $BBEC handles them elsewhere.
item_loop_anim
        LDY    #loop_anim_pose          ; 5DA6 108e5dd9
        LDA    <$1B,X                   ; 5DAA a6881b  first call: timers to 0
        BMI    b5_loc_5DB2              ; 5DAD 2b03
        JSR    far_state_begin          ; 5DAF bdfe64
b5_loc_5DB2
        LDA    <$18,X                   ; 5DB2 a68818  step
        LDA    A,Y                      ; 5DB5 a6a6
        STA    <<2,X                    ; 5DB7 a702
        INC    <$19,X                   ; 5DB9 6c8819  free running, 0-255: no CLR when the picture changes
        LDA    <$19,X                   ; 5DBC a68819  meant as 8 calls per picture, but true for all values 8-255
        CMPA   #$08                     ; 5DBF 8108
        BCS    b5_loc_5DD0              ; 5DC1 250d
        INC    <$18,X                   ; 5DC3 6c8818
        LDA    <$18,X                   ; 5DC6 a68818
        CMPA   #$03                     ; 5DC9 8103  3 pictures
        BCS    b5_loc_5DD0              ; 5DCB 2503
        CLR    <$18,X                   ; 5DCD 6f8818
b5_loc_5DD0
        LDA    <mission                 ; 5DD0 9636  only in mission 1
        CMPA   #$01                     ; 5DD2 8101
        BEQ    b5_loc_5DD8              ; 5DD4 2702
        CLR    ,X                       ; 5DD6 6f84  not reached: the item leaves the keeping range (b5:6A1B) before the mission number changes
b5_loc_5DD8
        RTS                             ; 5DD8 39
loop_anim_pose
        FCB    $00,$01,$02              ; 5DD9

* Item kinds without code of their own: a plain RTS.
item_static
        RTS                             ; 5DDC 39

* Item kind $0A: a wall breaks open, 4 pictures of 8 frames; then the item goes and a bit is set in wall_broken.
* For a wall of slot 1 slot 0 is read by mistake: slot 1 keeps b6 for ever and the bit of the wall in slot 0 is set again. The two faults cancel out:
* b6 keeps bank 0 from starting the wall again and lets it redraw the hole. See analysis/bugs/b5a.md.
item_wall_break
        DEC    <$19,X                   ; 5DDD 6a8819  time of the picture
        BNE    b5_loc_5E1C              ; 5DE0 263a
        LDY    #wall_break_pose         ; 5DE2 108e5e23
        INC    <$18,X                   ; 5DE6 6c8818  next picture
        LDA    <$18,X                   ; 5DE9 a68818
        CMPA   #$04                     ; 5DEC 8104
        BCS    b5_loc_5E13              ; 5DEE 2523  more pictures
        LDY    #wall_break_req          ; 5DF0 108e0e13  free the request slot of this wall
        LDA    ,Y                       ; 5DF4 a6a4
        ANDA   #$0F                     ; 5DF6 840f  number without b7 and b6
        CMPA   <$1E,X                   ; 5DF8 a1881e
        BEQ    b5_loc_5E01              ; 5DFB 2704  slot 0: right
        LDA    ,Y                       ; 5DFD a6a4  slot 1 is meant (LDA 1,Y, compare b5:5E45), but this reads slot 0 again
        ANDA   #$0F                     ; 5DFF 840f
b5_loc_5E01
        STA    ,Y                       ; 5E01 a7a4  b7, b6 of slot 0 off; A = number of the wall in slot 0, also when this is the wall of slot 1
        LDY    #wall_broken_bit         ; 5E03 108e5e1d
        LDB    wall_broken              ; 5E07 f60e15  b0-b3 = wall 2-5 broken (mission 3), b0, b1 = wall 0, 1 (mission 0)
        ORB    A,Y                      ; 5E0A eaa6
        STB    wall_broken              ; 5E0C f70e15  hole stays open (b0:5B1F)
        CLR    ,X                       ; 5E0F 6f84  item free
        BRA    b5_loc_5E1C              ; 5E11 2009
b5_loc_5E13
        LDA    A,Y                      ; 5E13 a6a6
        STA    <<2,X                    ; 5E15 a702
        LDA    #$04                     ; 5E17 8604  4 updates
        STA    <$19,X                   ; 5E19 a78819
b5_loc_5E1C
        RTS                             ; 5E1C 39

* by wall number
wall_broken_bit
        FCB    $01,$02,$01,$02,$04,$08  ; 5E1D  walls 0, 1 of mission 0 and 2-5 of mission 3

* Pictures of the breaking wall
wall_break_pose
        FCB    $00,$01,$02,$03          ; 5E23

* Item kind $0B: stone block that shoots out of the wall and goes back, 11 steps in 56 frames; hits with damage $14 (b0:7BEF). Then its slot in trap_req is freed.
item_trap
        DEC    <$19,X                   ; 5E27 6a8819  time of the picture
        BNE    b5_loc_5E5A              ; 5E2A 262e
        INC    <$18,X                   ; 5E2C 6c8818  next step
        LDA    <$18,X                   ; 5E2F a68818
        CMPA   #$0B                     ; 5E32 810b
        BCS    b5_loc_5E4B              ; 5E34 2515
        CLR    ,X                       ; 5E36 6f84  item free
        LDY    #trap_req                ; 5E38 108e0e1f
        LDA    ,Y                       ; 5E3C a6a4  find the slot that holds this block
        ANDA   #$1F                     ; 5E3E 841f
        CMPA   <$1E,X                   ; 5E40 a1881e  number only: an empty slot 0 looks like block 0, then slot 0 is cleared instead of slot 1. See analysis/bugs/b5a.md
        BEQ    b5_loc_5E47              ; 5E43 2702
        LEAY   <<1,Y                    ; 5E45 3121  slot 1. Never executed in the test runs: the first block of player 2 was block 0 there, its slot stayed busy after that
b5_loc_5E47
        CLR    ,Y                       ; 5E47 6fa4  slot free
        BRA    b5_loc_5E5A              ; 5E49 200f
b5_loc_5E4B
        LDY    #trap_steps              ; 5E4B 108e5e5b
        LSLA                            ; 5E4F 48  pair of pose and time
        LDB    A,Y                      ; 5E50 e6a6
        STB    <<2,X                    ; 5E52 e702
        INCA                            ; 5E54 4c
        LDB    A,Y                      ; 5E55 e6a6
        STB    <$19,X                   ; 5E57 e78819
b5_loc_5E5A
        RTS                             ; 5E5A 39

* Pose, time in updates (2 frames). Pose 6 = fully out, $7F = invisible
trap_steps
        FCB    $02,$04                  ; 5E5B
        FCB    $03,$04                  ; 5E5D
        FCB    $04,$04                  ; 5E5F
        FCB    $05,$04                  ; 5E61
        FCB    $06,$02                  ; 5E63
        FCB    $05,$02                  ; 5E65
        FCB    $04,$02                  ; 5E67
        FCB    $03,$02                  ; 5E69
        FCB    $02,$02                  ; 5E6B
        FCB    $7F,$02                  ; 5E6D
        FCB    $7F,$02                  ; 5E6F

* Item kind $0C: movement of the door in missions 0 and 2, two pictures; afterwards the item goes and door_is_open holds the result, bank 0 draws the tiles.
item_door
        DEC    <$19,X                   ; 5E71 6a8819  time of the picture
        BNE    b5_loc_5E9C              ; 5E74 2626
        LDA    <$16,X                   ; 5E76 a68816  +$16 b7 = closing
        BMI    b5_loc_5E87              ; 5E79 2b0c
        INC    <$18,X                   ; 5E7B 6c8818  opening: step 0, 1
        LDA    <$18,X                   ; 5E7E a68818
        CMPA   #$02                     ; 5E81 8102
        BCS    door_show_step           ; 5E83 2518
        BCC    b5_loc_5E8C              ; 5E85 2405  always
b5_loc_5E87
        DEC    <$18,X                   ; 5E87 6a8818  closing: step 1, 0
        BPL    door_show_step           ; 5E8A 2a11
b5_loc_5E8C
        CLR    ,X                       ; 5E8C 6f84  item free
        LDA    <$16,X                   ; 5E8E a68816
        BPL    b5_loc_5E97              ; 5E91 2a04
        CLR    door_is_open             ; 5E93 7f0e18  bank 0 waits for 0 = closed
        RTS                             ; 5E96 39
b5_loc_5E97
        LDA    #$01                     ; 5E97 8601  1 = open: the enemies behind it come out (b0:5340)
        STA    door_is_open             ; 5E99 b70e18
b5_loc_5E9C
        RTS                             ; 5E9C 39
door_show_step
        LDY    #door_steps              ; 5E9D 108e5eb0  show the step
        LDA    <$18,X                   ; 5EA1 a68818
        LSLA                            ; 5EA4 48
        LDB    A,Y                      ; 5EA5 e6a6
        STB    <<2,X                    ; 5EA7 e702
        INCA                            ; 5EA9 4c
        LDB    A,Y                      ; 5EAA e6a6
        STB    <$19,X                   ; 5EAC e78819
        RTS                             ; 5EAF 39

* Pose, time in updates
door_steps
        FCB    $00,$04                  ; 5EB0
        FCB    $01,$04                  ; 5EB2

* Item kind $0D: door of the lift that brings enemies in mission 1. Steps 0-4 (closed - open), 8 frames each.
* In: lift_door_ctl from b0:5E05 (b4 = open) and b0:5E98 (b3 = close). Out: b7 = fully open, b5 = moving; b2-b0 are the floor lamps and stay.
item_lift_door
        LDA    lift_door_ctl            ; 5EB4 b60e16
        TFR    A,B                      ; 5EB7 1f89
        ANDA   #$20                     ; 5EB9 8420  b5 = already moving
        BNE    lift_door_step           ; 5EBB 262f
        BITB   #$18                     ; 5EBD c518  b4, b3 = a request
        BEQ    b5_loc_5EEB              ; 5EBF 272a  nothing to do
        LDA    lift_door_ctl            ; 5EC1 b60e16  b4 = open, else close
        BITA   #$10                     ; 5EC4 8510  b4: open
        BEQ    b5_loc_5ED2              ; 5EC6 270a
        LDA    <$16,X                   ; 5EC8 a68816  +$16 b7 clear = opening
        ANDA   #$7F                     ; 5ECB 847f
        STA    <$16,X                   ; 5ECD a78816
        BRA    b5_loc_5EDA              ; 5ED0 2008
b5_loc_5ED2
        LDA    <$16,X                   ; 5ED2 a68816  +$16 b7 set = closing
        ORA    #$80                     ; 5ED5 8a80
        STA    <$16,X                   ; 5ED7 a78816  closing
b5_loc_5EDA
        LDA    lift_door_ctl            ; 5EDA b60e16
        ANDA   #$C7                     ; 5EDD 84c7  b5-b3 off, lamps and b7 kept
        ORA    #$20                     ; 5EDF 8a20  moving
        STA    lift_door_ctl            ; 5EE1 b70e16
        LDA    #$11                     ; 5EE4 8611  sound $11: door
        JSR    sound_play_b5            ; 5EE6 bd66e2
        BRA    lift_door_step           ; 5EE9 2001
b5_loc_5EEB
        RTS                             ; 5EEB 39
lift_door_step
        DEC    <$19,X                   ; 5EEC 6a8819  time of the picture
        BNE    b5_loc_5EEB              ; 5EEF 26fa
        LDA    <$16,X                   ; 5EF1 a68816
        BMI    b5_loc_5F13              ; 5EF4 2b1d
        LDA    <$18,X                   ; 5EF6 a68818  opening
        CMPA   #$04                     ; 5EF9 8104  fully open already
        BEQ    lift_door_show_step      ; 5EFB 2728
        INC    <$18,X                   ; 5EFD 6c8818
        LDA    <$18,X                   ; 5F00 a68818
        CMPA   #$04                     ; 5F03 8104  not yet fully open
        BCS    lift_door_show_step      ; 5F05 251e
        LDA    lift_door_ctl            ; 5F07 b60e16
        ANDA   #$07                     ; 5F0A 8407
        ORA    #$80                     ; 5F0C 8a80  b7 = open, no longer moving: the enemies come out (b0:5E47)
        STA    lift_door_ctl            ; 5F0E b70e16
        BRA    lift_door_show_step      ; 5F11 2012
b5_loc_5F13
        LDA    <$18,X                   ; 5F13 a68818  closing
        BEQ    lift_door_show_step      ; 5F16 270d  closed already
        DEC    <$18,X                   ; 5F18 6a8818
        BNE    lift_door_show_step      ; 5F1B 2608
        LDA    lift_door_ctl            ; 5F1D b60e16
        ANDA   #$07                     ; 5F20 8407  b7 and b5 off = closed
        STA    lift_door_ctl            ; 5F22 b70e16  report: closed
lift_door_show_step
        LDY    #lift_door_pose          ; 5F25 108e5f36  show the step
        LDA    <$18,X                   ; 5F29 a68818
        LDB    A,Y                      ; 5F2C e6a6
        STB    <<2,X                    ; 5F2E e702
        LDB    #$04                     ; 5F30 c604  4 updates = 8 frames
        STB    <$19,X                   ; 5F32 e78819
        RTS                             ; 5F35 39

* Pose by step 0-4; $7F = invisible, the open door shows the background
lift_door_pose
        FCB    $00,$01,$02,$03,$7F      ; 5F36

* Item kind 9: stone statue that strikes with its spear when a player comes near. Damage $20, knocked down (b0:7BD9).
item_ambusher
        LDY    #item_ambusher_tbl       ; 5F3B 108e5f48  state 0 waits, state 1 strikes
        LDA    <$1B,X                   ; 5F3F a6881b
        ANDA   #$01                     ; 5F42 8401
        LSLA                            ; 5F44 48
        JMP    [A,Y]                    ; 5F45 6eb6
        FCB    $39                      ; 5F47  unreached RTS
item_ambusher_tbl
        FDB    ambusher_wait            ; 5F48
        FDB    ambusher_strike          ; 5F4A

* State 0: wait for a player closer than 128 pixels on the side the statue looks to, then strike with a chance of 1 in 16 per call. Depth is not tested.
ambusher_wait
        LEAS   <<-$0F,S                 ; 5F4C 3271  ,S distance, ,S+2 side of player 1; ,S+3, ,S+5 the same for player 2
        CLR    <<2,S                    ; 5F4E 6f62  side $00 = player is to the left, $80 = to the right
        CLR    <<5,S                    ; 5F50 6f65
        LDD    <cam_x                   ; 5F52 dc3c
        CMPD   #$163E                   ; 5F54 1083163e  only while the camera is at $163E-$1871
        BCS    ambusher_wait_exit       ; 5F58 2562
        CMPD   #$1872                   ; 5F5A 10831872
        BCC    ambusher_wait_exit       ; 5F5E 245c
        LDD    <<4,X                    ; 5F60 ec04
        SUBD   p1_x                     ; 5F62 b303a6  x of player 1
        STD    ,S                       ; 5F65 ede4
        BPL    b5_loc_5F74              ; 5F67 2a0b
        LDD    #$0000                   ; 5F69 cc0000  absolute value
        SUBD   ,S                       ; 5F6C a3e4
        STD    ,S                       ; 5F6E ede4
        LDA    #$80                     ; 5F70 8680  player 1 is to the right
        STA    <<2,S                    ; 5F72 a762
b5_loc_5F74
        LDD    <<4,X                    ; 5F74 ec04
        SUBD   p2_x                     ; 5F76 b30404  x of player 2
        STD    <<3,S                    ; 5F79 ed63
        BPL    b5_loc_5F88              ; 5F7B 2a0b
        LDD    #$0000                   ; 5F7D cc0000
        SUBD   <<3,S                    ; 5F80 a363
        STD    <<3,S                    ; 5F82 ed63
        LDA    #$80                     ; 5F84 8680  player 2 is to the right
        STA    <<5,S                    ; 5F86 a765
b5_loc_5F88
        LDA    player1                  ; 5F88 b603a2  b7 = player 1 active
        BPL    b5_loc_5F9D              ; 5F8B 2a10
        LDA    <<3,X                    ; 5F8D a603  facing equal to the side: he is in front of it
        EORA   <<2,S                    ; 5F8F a862
        BNE    b5_loc_5F9D              ; 5F91 260a
        LDD    ,S                       ; 5F93 ece4  distance across
        CMPD   #$0080                   ; 5F95 10830080
        BCC    b5_loc_5F9D              ; 5F99 2402  128 pixels and more: now player 2
        BCS    ambusher_roll            ; 5F9B 2513
b5_loc_5F9D
        LDA    player2                  ; 5F9D b60400  b7 = player 2 active
        BPL    ambusher_wait_exit       ; 5FA0 2a1a
        LDA    <<3,X                    ; 5FA2 a603
        EORA   <<5,S                    ; 5FA4 a865
        BNE    ambusher_wait_exit       ; 5FA6 2614
        LDD    <<3,S                    ; 5FA8 ec63
        CMPD   #$0080                   ; 5FAA 10830080
        BCC    ambusher_wait_exit       ; 5FAE 240c  too far
ambusher_roll
        JSR    random_b5                ; 5FB0 bd4db3
        ANDA   #$1B                     ; 5FB3 841b  four bits must be 0
        BNE    ambusher_wait_exit       ; 5FB5 2605
        LDA    #$01                     ; 5FB7 8601  state 1
        STA    <$1B,X                   ; 5FB9 a7881b
ambusher_wait_exit
        LEAS   <<$0F,S                  ; 5FBC 326f
        RTS                             ; 5FBE 39

* State 1: four pictures of 8 frames, then back to state 0.
ambusher_strike
        LDY    #ambusher_steps          ; 5FBF 108e5ff7
        LDA    <$1B,X                   ; 5FC3 a6881b
        BMI    b5_loc_5FD6              ; 5FC6 2b0e
        JSR    far_state_begin          ; 5FC8 bdfe64  first call: timers to 0
        LDA    ,Y+                      ; 5FCB a6a0  first picture with the facing
        ORA    <<3,X                    ; 5FCD aa03
        STA    <<2,X                    ; 5FCF a702
        LDA    ,Y                       ; 5FD1 a6a4
        STA    <$19,X                   ; 5FD3 a78819
b5_loc_5FD6
        DEC    <$19,X                   ; 5FD6 6a8819  time of the picture
        BNE    b5_loc_5FF2              ; 5FD9 2617
        INC    <$18,X                   ; 5FDB 6c8818  next step
        LDA    <$18,X                   ; 5FDE a68818
        CMPA   #$04                     ; 5FE1 8104
        BCC    b5_loc_5FF3              ; 5FE3 240e  all four pictures shown
        LSLA                            ; 5FE5 48
        LDB    A,Y                      ; 5FE6 e6a6
        ORB    <<3,X                    ; 5FE8 ea03  with the facing
        STB    <<2,X                    ; 5FEA e702
        INCA                            ; 5FEC 4c
        LDB    A,Y                      ; 5FED e6a6
        STB    <$19,X                   ; 5FEF e78819  time in updates
b5_loc_5FF2
        RTS                             ; 5FF2 39
b5_loc_5FF3
        CLR    <$1B,X                   ; 5FF3 6f881b  waits again
        RTS                             ; 5FF6 39

* Pose, time in updates. Pose 1 and 2 = spear out
ambusher_steps
        FCB    $00,$04                  ; 5FF7
        FCB    $01,$04                  ; 5FF9
        FCB    $02,$04                  ; 5FFB
        FCB    $00,$04                  ; 5FFD
