* bank5_stage_items - starts at $5705

* Common end of b5:5709
trap_choose_exit
        LEAS   <<$0F,S                  ; 5705 326f  exit of the routine below
        PULS   A,B,DP,X,Y,U,PC          ; 5707 35fe

* Mission 3, corridor x $15DE-$1757: requests one of the stone blocks that shoot out of the wall. Called once per frame; each player has a throw
* of the dice every 32 frames, the nearest block on his left is taken. In: cur_player (= frame_count b0). Out: trap_req.
* The sense of the dice is reversed: a "yes" of chance_roll means no block. So the chance is 3, 2, 1, 0 in 8 for difficulty 0-3
* (measured: 62 of 175 throws at 0, none of 175 at 3); on the hardest setting no block ever comes. See analysis/bugs/b5a.md.
trap_choose
        PSHS   U,Y,X,DP,B,A             ; 5709 347e
        LEAS   <<-$0F,S                 ; 570B 3271  ,S number, ,S+2 distance, ,S+7 count, ,S+8 group, ,S+$A pointer to trap_best
        LDA    <mission                 ; 570D 9636  mission 3 only
        CMPA   #$03                     ; 570F 8103
        BNE    trap_choose_exit         ; 5711 26f2
        LDA    <frame_count             ; 5713 9651
        ANDA   #$1E                     ; 5715 841e  two frames in 32, one for each player
        BNE    trap_choose_exit         ; 5717 26ec
        LDA    #$07                     ; 5719 8607  limit 7
        STA    <tmp0                    ; 571B 9700
        LDA    #$04                     ; 571D 8604  level 4, the difficulty is added
        STA    <tmp1                    ; 571F 9701
        JSR    chance_roll              ; 5721 bd5217
        TSTA                            ; 5724 4d
        BNE    trap_choose_exit         ; 5725 26de  A = $FF: leave. b5:51AF reads the same answer the other way round
        LDU    #trap_best               ; 5727 ce0e21  3 bytes per player
        LDA    <cur_player              ; 572A 962a
        STA    <<1,S                    ; 572C a761
        LSLA                            ; 572E 48
        ADDA   <<1,S                    ; 572F ab61
        LEAU   A,U                      ; 5731 33c6
        STU    <<$0A,S                  ; 5733 ef6a
        LEAU   <<3,U                    ; 5735 3343  filled downwards by PSHU
        LDA    #$FF                     ; 5737 86ff  best number and distance = $FF, none
        LDX    #$FFFF                   ; 5739 8effff
        PSHU   X,A                      ; 573C 3612
        LDX    #player1                 ; 573E 8e03a2  record of the player
        TST    <cur_player              ; 5741 0d2a
        BEQ    b5_loc_5748              ; 5743 2703
        LEAX   <$5E,X                   ; 5745 30885e
b5_loc_5748
        LDA    ,X                       ; 5748 a684
        ANDA   #$C0                     ; 574A 84c0  active and in play
        CMPA   #$C0                     ; 574C 81c0
        BNE    trap_choose_exit         ; 574E 26b5
        LDD    <<4,X                    ; 5750 ec04  x of the player
        CMPD   #$1758                   ; 5752 10831758  only for x $15DE-$1757
        BCC    trap_choose_exit         ; 5756 24ad
        CMPD   #$15DE                   ; 5758 108315de
        BCS    trap_choose_exit         ; 575C 25a7
        CLR    <<8,S                    ; 575E 6f68  group 0, 1 or 2 by the x of the player
        CMPD   #$164C                   ; 5760 1083164c  three groups of traps
        BCS    b5_loc_5770              ; 5764 250a
        INC    <<8,S                    ; 5766 6c68
        CMPD   #$16C8                   ; 5768 108316c8
        BCS    b5_loc_5770              ; 576C 2502
        INC    <<8,S                    ; 576E 6c68
b5_loc_5770
        LDA    <<8,S                    ; 5770 a668  number of the first block of the group = group * 6
        LSLA                            ; 5772 48  number of the first trap in the group = group * 6
        LSLA                            ; 5773 48
        ADDA   <<8,S                    ; 5774 ab68
        ADDA   <<8,S                    ; 5776 ab68
        STA    ,S                       ; 5778 a7e4
        LDU    #trap_group_tbl          ; 577A ce5801  records of the group
        LDA    <<8,S                    ; 577D a668
        LSLA                            ; 577F 48
        LDU    A,U                      ; 5780 eec6
        LDA    #$06                     ; 5782 8606  6 blocks per group
        STA    <<7,S                    ; 5784 a767
trap_choose_loop
        LDD    ,U                       ; 5786 ecc4  x of the block
        SUBD   <<4,X                    ; 5788 a304  x block - x player
        BCC    trap_choose_next         ; 578A 2423  block is right of the player: it moves to the right and would miss him
        STD    <<2,S                    ; 578C ed62  distance = the negative of it
        LDD    #$0000                   ; 578E cc0000
        SUBD   <<2,S                    ; 5791 a362
        STD    <<2,S                    ; 5793 ed62
        CMPD   #$00E0                   ; 5795 108300e0  $E0 and more: too far
        BCC    trap_choose_next         ; 5799 2414
        CLRB                            ; 579B 5f  no effect
        LDY    <<$0A,S                  ; 579C 10ae6a  best so far
        LDA    <<3,S                    ; 579F a663
        CMPA   <<1,Y                    ; 57A1 a121
        BEQ    b5_loc_57A7              ; 57A3 2702
        BCC    trap_choose_next         ; 57A5 2408  not nearer
b5_loc_57A7
        LDA    ,S                       ; 57A7 a6e4  remember number and distance
        STA    ,Y                       ; 57A9 a7a4
        LDA    <<3,S                    ; 57AB a663
        STA    <<1,Y                    ; 57AD a721
trap_choose_next
        LEAU   <<8,U                    ; 57AF 3348  next record
        INC    ,S                       ; 57B1 6ce4
        DEC    <<7,S                    ; 57B3 6a67
        BNE    trap_choose_loop         ; 57B5 26cf
        LDY    #trap_req                ; 57B7 108e0e1f  requests of both players
        LDU    <<$0A,S                  ; 57BB ee6a  what this player found
        LDA    ,Y                       ; 57BD a6a4
        STA    ,S                       ; 57BF a7e4
        LDA    <<1,Y                    ; 57C1 a621
        STA    <<1,S                    ; 57C3 a761
        LDA    ,U                       ; 57C5 a6c4  the block found
        CMPA   #$FF                     ; 57C7 81ff  none
        BEQ    trap_choose_exit_2       ; 57C9 2732
        TFR    A,B                      ; 57CB 1f89
        LDA    ,S                       ; 57CD a6e4  player 1 has one requested or running ...
        ANDA   #$C0                     ; 57CF 84c0
        BEQ    b5_loc_57DD              ; 57D1 270a
        LDA    ,S                       ; 57D3 a6e4
        ANDA   #$1F                     ; 57D5 841f
        STA    <<3,S                    ; 57D7 a763
        CMPB   <<3,S                    ; 57D9 e163  ... and it is this one: not twice
        BEQ    trap_choose_exit_2       ; 57DB 2720
b5_loc_57DD
        LDA    <<1,S                    ; 57DD a661  the same for player 2
        ANDA   #$C0                     ; 57DF 84c0
        BEQ    b5_loc_57ED              ; 57E1 270a  player 2 has none
        LDA    <<1,S                    ; 57E3 a661
        ANDA   #$1F                     ; 57E5 841f
        STA    <<3,S                    ; 57E7 a763
        CMPB   <<3,S                    ; 57E9 e163
        BEQ    trap_choose_exit_2       ; 57EB 2710
b5_loc_57ED
        STB    ,S                       ; 57ED e7e4  B = number of the block
        LDA    <cur_player              ; 57EF 962a
        LDB    A,Y                      ; 57F1 e6a6  state of this player's slot
        ANDB   #$C0                     ; 57F3 c4c0  this player's slot still busy
        BNE    trap_choose_exit_2       ; 57F5 2606
        ORB    #$80                     ; 57F7 ca80  b7 = request, served by b5:5900
        ORB    ,S                       ; 57F9 eae4
        STB    A,Y                      ; 57FB e7a6
trap_choose_exit_2
        LEAS   <<$0F,S                  ; 57FD 326f
        PULS   A,B,DP,X,Y,U,PC          ; 57FF 35fe
trap_group_tbl
        FDB    trap_items               ; 5801
        FDB    trap_items_g1            ; 5803
        FDB    trap_items_g2            ; 5805

* Look for a free item record. Out: carry set: X = record; carry clear: all 16 in use. A, B, Y, U kept.
item_find_free
        PSHS   U,Y,DP,B,A               ; 5807 346e
        LEAS   <<-1,S                   ; 5809 327f
        LDX    #items                   ; 580B 8e075b
        CLR    ,S                       ; 580E 6fe4
b5_loc_5810
        LDA    ,X                       ; 5810 a684
        BMI    b5_loc_5818              ; 5812 2b04  b7 = in use
        ORCC   #$01                     ; 5814 1a01  carry set = found
        BRA    b5_loc_5825              ; 5816 200d
b5_loc_5818
        LDB    #$21                     ; 5818 c621  next record, $21 bytes
        ABX                             ; 581A 3a
        INC    ,S                       ; 581B 6ce4
        LDA    ,S                       ; 581D a6e4
        CMPA   #$10                     ; 581F 8110
        BCS    b5_loc_5810              ; 5821 25ed
        ANDCC  #$FE                     ; 5823 1cfe  not reached in play: 16 items at the same time do not occur
b5_loc_5825
        LEAS   <<1,S                    ; 5825 3261
        PULS   A,B,DP,Y,U,PC            ; 5827 35ee

* Create the scenery items of the mission when they are asked for or the camera comes near. Called once per frame from $838E.
stage_items_update
        LDA    <mission                 ; 5829 9636
        LSLA                            ; 582B 48
        LDY    #stage_items_tbl         ; 582C 108e5832
        JMP    [A,Y]                    ; 5830 6eb6
stage_items_tbl
        FDB    stage_items_m0           ; 5832
        FDB    stage_items_m1           ; 5834
        FDB    stage_items_m2           ; 5836
        FDB    stage_items_m3           ; 5838

* Mission 0: two breaking walls, the garage door
stage_items_m0
        CLR    wall_slot                ; 583A 7f0e19  slot 0 is never requested in mission 0
        JSR    wall_break_spawn         ; 583D bd5880
        INC    wall_slot                ; 5840 7c0e19  slot 1: wall 1
        JSR    wall_break_spawn         ; 5843 bd5880
        JSR    door_spawn               ; 5846 bd59db
        RTS                             ; 5849 39

* Mission 1: lift door for enemies, the lift with the boss, animated figure
stage_items_m1
        JSR    lift_door_spawn          ; 584A bd5a44
        JSR    lift_spawn               ; 584D bd5a8d
        JSR    loop_anim_spawn          ; 5850 bd5ac4
        RTS                             ; 5853 39

* Mission 2: door, two planks at the bridge
stage_items_m2
        JSR    door_spawn               ; 5854 bd59db
        JSR    item11_spawn             ; 5857 bd5b8b
        RTS                             ; 585A 39

* Mission 3: walls, door, stone blocks, statues, two pillars, the boss on his seat
stage_items_m3
        CLR    wall_slot                ; 585B 7f0e19
        JSR    wall_break_spawn         ; 585E bd5880
        INC    wall_slot                ; 5861 7c0e19
        JSR    wall_break_spawn         ; 5864 bd5880
        JSR    door_spawn               ; 5867 bd59db
        CLR    trap_slot                ; 586A 7f0e1e  block of player 1
        JSR    trap_spawn               ; 586D bd5900
        INC    trap_slot                ; 5870 7c0e1e  block of player 2
        JSR    trap_spawn               ; 5873 bd5900
        JSR    ambusher_spawn           ; 5876 bd5b06
        JSR    item12_spawn             ; 5879 bd5c01
        JSR    boss_stand_in_spawn      ; 587C bd5c69
        RTS                             ; 587F 39

* Serve wall_break_req[wall_slot]: b7 set (by b0:5935 or b0:59DD) = create item kind $0A, the breaking wall. The enemy behind it is created by bank 0.
wall_break_spawn
        LEAS   <<-4,S                   ; 5880 327c
        LDA    <mission                 ; 5882 9636  missions 0 and 3 only
        BEQ    b5_loc_588A              ; 5884 2704
        CMPA   #$03                     ; 5886 8103
        BNE    b5_loc_58CD              ; 5888 2643
b5_loc_588A
        JSR    item_find_free           ; 588A bd5807
        BCC    b5_loc_58CD              ; 588D 243e  no free record: try again in the next frame
        LDY    #wall_break_req          ; 588F 108e0e13
        LDA    wall_slot                ; 5893 b60e19
        LDA    A,Y                      ; 5896 a6a6  request of this slot
        BITA   #$80                     ; 5898 8580  b7 = request
        BEQ    b5_loc_58CD              ; 589A 2731
        LDB    wall_slot                ; 589C f60e19
        ANDA   #$7F                     ; 589F 847f
        ORA    #$40                     ; 58A1 8a40  b7 off, b6 on: running. The low bits are the wall number
        STA    B,Y                      ; 58A3 a7a5
        STA    <<2,S                    ; 58A5 a762
        LDY    #wall_break_items        ; 58A7 108e58d0  record by wall number
        ANDA   #$0F                     ; 58AB 840f  wall number ...
        STA    <$1E,X                   ; 58AD a7881e  ... +$1E of the item, for the end of the animation
        LSLA                            ; 58B0 48  8 bytes per record
        LSLA                            ; 58B1 48
        LSLA                            ; 58B2 48
        LEAY   A,Y                      ; 58B3 31a6
        JSR    item_init                ; 58B5 bd5bdf  position, type, kind
        CLR    <$18,X                   ; 58B8 6f8818  step 0
        LDY    #wall_break_pose         ; 58BB 108e5e23  first picture
        LDA    ,Y                       ; 58BF a6a4
        STA    <<2,X                    ; 58C1 a702
        LDA    #$04                     ; 58C3 8604  4 updates per picture = 8 frames
        STA    <$19,X                   ; 58C5 a78819
        LDA    #$87                     ; 58C8 8687  sound $87: wall breaks
        JSR    sound_play_b5            ; 58CA bd66e2
b5_loc_58CD
        LEAS   <<4,S                    ; 58CD 3264
        RTS                             ; 58CF 39

* Item records: x, y, z, type (+1, picture set), kind (+$17). Walls 0 and 1 belong to mission 0, 2-5 to mission 3.
wall_break_items
        FDB    $0255,$0146,$0178        ; 58D0  wall 0, never requested
        FCB    $1E,$0A                  ; 58D6
        FDB    $02E5,$0140,$0100        ; 58D8  wall 1
        FCB    $1E,$0A                  ; 58DE
        FDB    $1938,$0054,$010B        ; 58E0  walls 2-5: the row of brick walls in mission 3
        FCB    $1E,$0A                  ; 58E6
        FDB    $1968,$0054,$010B        ; 58E8
        FCB    $1E,$0A                  ; 58EE
        FDB    $1998,$0054,$010B        ; 58F0
        FCB    $1E,$0A                  ; 58F6
        FDB    $19C8,$0054,$010B        ; 58F8
        FCB    $1E,$0A                  ; 58FE

* Mission 3: serve trap_req[trap_slot]: b7 set = create item kind $0B, a stone block that shoots out of the wall.
trap_spawn
        LDA    <mission                 ; 5900 9636
        CMPA   #$03                     ; 5902 8103
        BNE    b5_loc_5911              ; 5904 260b
        LDA    trap_slot                ; 5906 b60e1e  slot = player
        LDY    #trap_req                ; 5909 108e0e1f  request of this slot
        LDB    A,Y                      ; 590D e6a6
        BMI    b5_loc_5912              ; 590F 2b01  b7 = request
b5_loc_5911
        RTS                             ; 5911 39
b5_loc_5912
        LEAS   <<-1,S                   ; 5912 327f
        STB    ,S                       ; 5914 e7e4
        JSR    item_find_free           ; 5916 bd5807
        BCC    b5_loc_5948              ; 5919 242d  no free record: next frame
        LDB    ,S                       ; 591B e6e4
        ANDB   #$1F                     ; 591D c41f  number of the block
        ORB    #$40                     ; 591F ca40  b6 = running
        STB    A,Y                      ; 5921 e7a6
        ANDB   #$5F                     ; 5923 c45f  FIX block_slot: b6 = slot of player 2, kept as well
        STB    <$1E,X                   ; 5925 e7881e  +$1E of the item: number, needed to free the slot
        LDY    #trap_items              ; 5928 108e594b  record by number
        LSLB                            ; 592C 58  8 bytes per record
        LSLB                            ; 592D 58
        LSLB                            ; 592E 58
        CLRA                            ; 592F 4f
        LEAY   D,Y                      ; 5930 31ab
        JSR    item_init                ; 5932 bd5bdf
        LDA    #$02                     ; 5935 8602  pose 2 = just showing
        STA    <<2,X                    ; 5937 a702
        LDA    #$02                     ; 5939 8602  2 updates
        STA    <$19,X                   ; 593B a78819
        CLR    <$18,X                   ; 593E 6f8818  step 0, not mirrored
        CLR    <<3,X                    ; 5941 6f03
        LDA    #$8B                     ; 5943 868b  sound $8B
        JSR    sound_play_b5            ; 5945 bd66e2
b5_loc_5948
        LEAS   <<1,S                    ; 5948 3261
        RTS                             ; 594A 39

* 18 stone blocks in three groups of 6: x, y, z, type, kind. High and low ones in turn (z about $140 and $128).
trap_items
        FDB    $15E7,$0033,$0144        ; 594B  group 0, player x $15DE-$164B
        FCB    $1B,$0B                  ; 5951
        FDB    $15F7,$0035,$012A        ; 5953
        FCB    $1B,$0B                  ; 5959
        FDB    $15FF,$0034,$0143        ; 595B
        FCB    $1B,$0B                  ; 5961
        FDB    $160F,$0036,$0129        ; 5963
        FCB    $1B,$0B                  ; 5969
        FDB    $1617,$0035,$0142        ; 596B
        FCB    $1B,$0B                  ; 5971
        FDB    $1627,$0037,$0128        ; 5973
        FCB    $1B,$0B                  ; 5979
trap_items_g1
        FDB    $1657,$0036,$0141        ; 597B  group 1, player x $164C-$16C7
        FCB    $1B,$0B                  ; 5981
        FDB    $1667,$0038,$0127        ; 5983
        FCB    $1B,$0B                  ; 5989
        FDB    $166F,$0037,$0140        ; 598B
        FCB    $1B,$0B                  ; 5991
        FDB    $167F,$0039,$0126        ; 5993
        FCB    $1B,$0B                  ; 5999
        FDB    $1687,$0038,$013F        ; 599B
        FCB    $1B,$0B                  ; 59A1
        FDB    $1697,$003A,$0125        ; 59A3
        FCB    $1B,$0B                  ; 59A9
trap_items_g2
        FDB    $16C7,$0039,$013E        ; 59AB  group 2, player x $16C8-$1757
        FCB    $1B,$0B                  ; 59B1
        FDB    $16D7,$003B,$0124        ; 59B3
        FCB    $1B,$0B                  ; 59B9
        FDB    $16DF,$003A,$013D        ; 59BB
        FCB    $1B,$0B                  ; 59C1
        FDB    $16EF,$003C,$0123        ; 59C3
        FCB    $1B,$0B                  ; 59C9
        FDB    $16F7,$003B,$013C        ; 59CB
        FCB    $1B,$0B                  ; 59D1
        FDB    $1707,$003D,$0122        ; 59D3
        FCB    $1B,$0B                  ; 59D9

* Serve door_request, set at b0:5249 (b7 = open) and b0:5388 (b6 = close), low bits 0 = garage of mission 0, 1 = door of mission 2.
* Creates item kind $0C for the movement. b5 = accepted.
door_spawn
        LDA    door_request             ; 59DB b60e17
        BMI    b5_loc_59E5              ; 59DE 2b05
        BITA   #$40                     ; 59E0 8540
        BNE    b5_loc_59F7              ; 59E2 2613
b5_loc_59E4
        RTS                             ; 59E4 39
b5_loc_59E5
        JSR    item_find_free           ; 59E5 bd5807  open: steps count up from 0
        BCC    b5_loc_59E4              ; 59E8 24fa  no free record: next frame
        LDA    <$16,X                   ; 59EA a68816  +$16 b7 clear = opening
        ANDA   #$7F                     ; 59ED 847f
        STA    <$16,X                   ; 59EF a78816
        CLR    <$18,X                   ; 59F2 6f8818  steps count up from 0
        BRA    door_spawn_create        ; 59F5 2012
b5_loc_59F7
        JSR    item_find_free           ; 59F7 bd5807  close: +$16 b7, steps count down from 1
        BCC    b5_loc_59E4              ; 59FA 24e8
        LDA    <$16,X                   ; 59FC a68816  +$16 b7 set = closing; for this kind the bit does not mean "carried"
        ORA    #$80                     ; 59FF 8a80
        STA    <$16,X                   ; 5A01 a78816
        LDA    #$01                     ; 5A04 8601  steps count down from 1
        STA    <$18,X                   ; 5A06 a78818
door_spawn_create
        LDA    <$18,X                   ; 5A09 a68818  first picture and time
        LSLA                            ; 5A0C 48
        LDY    #door_steps              ; 5A0D 108e5eb0
        LDB    A,Y                      ; 5A11 e6a6
        STB    <<2,X                    ; 5A13 e702
        INCA                            ; 5A15 4c
        LDB    A,Y                      ; 5A16 e6a6
        STB    <$19,X                   ; 5A18 e78819
        LDA    door_request             ; 5A1B b60e17
        ANDA   #$0F                     ; 5A1E 840f  number of the door
        TFR    A,B                      ; 5A20 1f89
        ORA    #$20                     ; 5A22 8a20  b5 = accepted, the request bits are gone
        STA    door_request             ; 5A24 b70e17
        LDY    #door_items              ; 5A27 108e5a34
        LSLB                            ; 5A2B 58  8 bytes per record
        LSLB                            ; 5A2C 58
        LSLB                            ; 5A2D 58
        LEAY   B,Y                      ; 5A2E 31a5  record of this door
        JSR    item_init                ; 5A30 bd5bdf
        RTS                             ; 5A33 39
door_items
        FDB    $0236,$0140,$00FF        ; 5A34  garage door of mission 0
        FCB    $19,$0C                  ; 5A3A
        FDB    $09B7,$00DF,$0100        ; 5A3C  door of the hut in mission 2
        FCB    $19,$0C                  ; 5A42

* Mission 1, second part (area_no not 0), camera x $680 and up: create the door of the enemy lift once (kind $0D).
lift_door_spawn
        LDA    <mission                 ; 5A44 9636
        CMPA   #$01                     ; 5A46 8101
        BNE    b5_loc_5A84              ; 5A48 263a
        LDA    <area_no                 ; 5A4A 9638  0 = first part of the way: not yet
        BEQ    b5_loc_5A84              ; 5A4C 2736
        LDD    <cam_x                   ; 5A4E dc3c
        CMPD   #$0680                   ; 5A50 10830680
        BCS    b5_loc_5A84              ; 5A54 252e
        LDA    item_spawned             ; 5A56 b60e33  b3 = exists
        BITA   #$08                     ; 5A59 8508
        BNE    b5_loc_5A84              ; 5A5B 2627
        JSR    item_find_free           ; 5A5D bd5807
        BCC    b5_loc_5A84              ; 5A60 2422
        CLR    <$18,X                   ; 5A62 6f8818  step 0 = closed
        LDY    #lift_door_item          ; 5A65 108e5a85
        JSR    item_init                ; 5A69 bd5bdf
        LDY    #lift_door_pose          ; 5A6C 108e5f36  this pointer is not used, pose 0 is set directly
        LDA    <$18,X                   ; 5A70 a68818
        LDB    #$00                     ; 5A73 c600  pose 0
        STB    <<2,X                    ; 5A75 e702
        LDB    #$04                     ; 5A77 c604  4 updates
        STB    <$19,X                   ; 5A79 e78819
        LDA    item_spawned             ; 5A7C b60e33  b3 = exists
        ORA    #$08                     ; 5A7F 8a08
        STA    item_spawned             ; 5A81 b70e33
b5_loc_5A84
        RTS                             ; 5A84 39
lift_door_item
        FDB    $07E7,$013E,$01C3        ; 5A85
        FCB    $1C,$0D                  ; 5A8B

* Mission 1, second part: create the lift that brings the boss and later takes the players down (kind 1). Once, until b5:5D90 clears lift_flags.
lift_spawn
        LDA    <mission                 ; 5A8D 9636
        CMPA   #$01                     ; 5A8F 8101
        BNE    b5_loc_5A9C              ; 5A91 2609
        LDA    <area_no                 ; 5A93 9638
        BEQ    b5_loc_5A9C              ; 5A95 2705
        LDA    lift_flags               ; 5A97 b60e1a  b7 = exists
        BPL    b5_loc_5A9D              ; 5A9A 2a01
b5_loc_5A9C
        RTS                             ; 5A9C 39
b5_loc_5A9D
        JSR    item_find_free           ; 5A9D bd5807
        BCC    b5_loc_5A9C              ; 5AA0 24fa
        LDA    lift_flags               ; 5AA2 b60e1a
        ORA    #$80                     ; 5AA5 8a80
        STA    lift_flags               ; 5AA7 b70e1a
        STX    lift_item                ; 5AAA bf0e1b  pointer for the walk-out script
        LDY    #lift_item_init          ; 5AAD 108e5abc  position, type, kind
        JSR    item_init                ; 5AB1 bd5bdf
        LDA    #$00                     ; 5AB4 8600  pose 0
        STA    <<2,X                    ; 5AB6 a702
        CLR    <$1B,X                   ; 5AB8 6f881b  state 0: waits below
        RTS                             ; 5ABB 39
lift_item_init
        FDB    $084D,$0102,$0100        ; 5ABC
        FCB    $14,$01                  ; 5AC2

* Mission 1, second part, camera x $580 and up: create the moving picture at the belts once (kind 2).
loop_anim_spawn
        LDA    <mission                 ; 5AC4 9636
        CMPA   #$01                     ; 5AC6 8101
        BNE    b5_loc_5ADB              ; 5AC8 2611
        LDA    <area_no                 ; 5ACA 9638
        BEQ    b5_loc_5ADB              ; 5ACC 270d
        LDA    loop_anim_spawned        ; 5ACE b60e1d  b7 = exists
        BMI    b5_loc_5ADB              ; 5AD1 2b08
        LDD    <cam_x                   ; 5AD3 dc3c
        CMPD   #$0580                   ; 5AD5 10830580  belts not yet near
        BCC    b5_loc_5ADC              ; 5AD9 2401
b5_loc_5ADB
        RTS                             ; 5ADB 39
b5_loc_5ADC
        JSR    item_find_free           ; 5ADC bd5807
        BCC    b5_loc_5ADB              ; 5ADF 24fa
        LDA    loop_anim_spawned        ; 5AE1 b60e1d
        ORA    #$80                     ; 5AE4 8a80  b7 = exists
        STA    loop_anim_spawned        ; 5AE6 b70e1d
        LDY    #loop_anim_item          ; 5AE9 108e5afe
        JSR    item_init                ; 5AED bd5bdf  position, type and kind
        LDA    #$00                     ; 5AF0 8600  pose 0
        STA    <<2,X                    ; 5AF2 a702
        CLR    <$18,X                   ; 5AF4 6f8818  step, counter, state
        CLR    <$19,X                   ; 5AF7 6f8819
        CLR    <$1B,X                   ; 5AFA 6f881b
        RTS                             ; 5AFD 39

* Roller of the conveyor belt: x, y, z, type, kind
loop_anim_item
        FDB    $083F,$0124,$01C3        ; 5AFE
        FCB    $15,$02                  ; 5B04

* Mission 3, camera past $1610: three stone statues with spears (kind 9) are created one after the other when the camera passes their first word.
ambusher_spawn
        LEAS   <<-1,S                   ; 5B06 327f  ,S = number of the statue
        LDA    <mission                 ; 5B08 9636
        CMPA   #$03                     ; 5B0A 8103
        BNE    ambusher_spawn_exit      ; 5B0C 2608
        LDD    <cam_x                   ; 5B0E dc3c
        CMPD   #$1610                   ; 5B10 10831610
        BCC    b5_loc_5B19              ; 5B14 2403
ambusher_spawn_exit
        LEAS   <<1,S                    ; 5B16 3261
        RTS                             ; 5B18 39
b5_loc_5B19
        LDA    ambusher_spawned         ; 5B19 b60e32  b0-b2 = statues created
        ANDA   #$07                     ; 5B1C 8407  all three done
        CMPA   #$07                     ; 5B1E 8107
        BEQ    ambusher_spawn_exit      ; 5B20 27f4  all three done
        CLRB                            ; 5B22 5f  count the 1 bits from b0 up
        LSRA                            ; 5B23 44
        BCC    b5_loc_5B2B              ; 5B24 2405
        INCB                            ; 5B26 5c
        LSRA                            ; 5B27 44
        BCC    b5_loc_5B2B              ; 5B28 2401
        INCB                            ; 5B2A 5c
b5_loc_5B2B
        STB    ,S                       ; 5B2B e7e4  number of the next one, 0-2
        LDY    #ambusher_items          ; 5B2D 108e5b6d
        LSLB                            ; 5B31 58  10 bytes per record: * 8 + * 2
        LSLB                            ; 5B32 58
        LSLB                            ; 5B33 58
        ADDB   ,S                       ; 5B34 ebe4
        ADDB   ,S                       ; 5B36 ebe4
        LEAY   B,Y                      ; 5B38 31a5
        LDD    ,Y++                     ; 5B3A eca1
        CMPD   <cam_x                   ; 5B3C 10933c  camera x must be past the first word
        BCC    b5_loc_5B64              ; 5B3F 2423
        JSR    item_find_free           ; 5B41 bd5807
        BCC    b5_loc_5B64              ; 5B44 241e  no free record: next frame
        JSR    item_init                ; 5B46 bd5bdf
        CLR    <$1B,X                   ; 5B49 6f881b  state 0
        LDY    #ambusher_facing         ; 5B4C 108e5b67
        LDB    ,S                       ; 5B50 e6e4
        LDA    B,Y                      ; 5B52 a6a5  looks right or left
        STA    <<3,X                    ; 5B54 a703
        ORA    #$00                     ; 5B56 8a00
        STA    <<2,X                    ; 5B58 a702  pose 0; the ORA #0 before it has no effect
        LDA    ambusher_spawned         ; 5B5A b60e32
        LEAY   B,Y                      ; 5B5D 31a5
        ORA    <<3,Y                    ; 5B5F aa23  its bit, second row of the table
        STA    ambusher_spawned         ; 5B61 b70e32
b5_loc_5B64
        LEAS   <<1,S                    ; 5B64 3261
        RTS                             ; 5B66 39

* facing of the three items, then their bits in ambusher_spawned
ambusher_facing
        FCB    $00,$80,$00              ; 5B67
        FCB    $01,$02,$04              ; 5B6A

* camera x, then the item init record
ambusher_items
        FDB    $1660,$1768,$0035,$017A  ; 5B6D  camera x $1661: statue at $1768, looks right
        FCB    $17,$09                  ; 5B75
        FDB    $1700,$1808,$0035,$017A  ; 5B77  camera x $1701: statue at $1808, looks left
        FCB    $17,$09                  ; 5B7F
        FDB    $1780,$18A8,$0035,$017A  ; 5B81  camera x $1781: statue at $18A8, looks right
        FCB    $17,$09                  ; 5B89

* Mission 2: two wooden planks at the bridge (x $C51 and $D67), created at the camera positions $B31 and $C47. Items of kind $11 without code of their own.
item11_spawn
        LEAS   <<-1,S                   ; 5B8B 327f
        LDA    #$80                     ; 5B8D 8680  bit of the first item
        STA    ,S                       ; 5B8F a7e4
        LDA    <mission                 ; 5B91 9636
        CMPA   #$02                     ; 5B93 8102
        BNE    b5_loc_5BC8              ; 5B95 2631
        LDA    item_spawned             ; 5B97 b60e33  b7, b6 = items created
        ANDA   #$C0                     ; 5B9A 84c0
        CMPA   #$C0                     ; 5B9C 81c0
        BEQ    b5_loc_5BC8              ; 5B9E 2728  both done
        LDY    #item11_items            ; 5BA0 108e5bcb
        LSLA                            ; 5BA4 48  b7 into the carry: first one done, take the second record
        BCC    b5_loc_5BAD              ; 5BA5 2406
        LEAY   <<$0A,Y                  ; 5BA7 312a
        LDA    #$40                     ; 5BA9 8640
        STA    ,S                       ; 5BAB a7e4
b5_loc_5BAD
        LDD    <cam_x                   ; 5BAD dc3c
        CMPD   ,Y++                     ; 5BAF 10a3a1  camera not there yet
        BCS    b5_loc_5BC8              ; 5BB2 2514
        JSR    item_find_free           ; 5BB4 bd5807
        BCC    b5_loc_5BC8              ; 5BB7 240f  no free record: next frame
        JSR    item_init                ; 5BB9 bd5bdf
        LDA    #$03                     ; 5BBC 8603  pose 3
        STA    <<2,X                    ; 5BBE a702
        LDA    item_spawned             ; 5BC0 b60e33  remember it
        ORA    ,S                       ; 5BC3 aae4
        STA    item_spawned             ; 5BC5 b70e33
b5_loc_5BC8
        LEAS   <<1,S                    ; 5BC8 3261
        RTS                             ; 5BCA 39

* camera x, then the item init record
item11_items
        FDB    $0B31,$0C51,$00B0,$0108  ; 5BCB
        FCB    $16,$11                  ; 5BD3
        FDB    $0C47,$0D67,$00B0,$0108  ; 5BD5
        FCB    $16,$11                  ; 5BDD

* Fill item X from the 8 byte record at Y: x, y, z, type (+1, picture set), kind (+$17); active, state 0. b6 (can be hit) stays clear.
item_init
        LDD    ,Y++                     ; 5BDF eca1
        STD    <<4,X                    ; 5BE1 ed04
        LDD    ,Y++                     ; 5BE3 eca1
        STD    <<6,X                    ; 5BE5 ed06
        LDD    ,Y++                     ; 5BE7 eca1
        STD    <<8,X                    ; 5BE9 ed08
        LDA    ,Y+                      ; 5BEB a6a0
        STA    <<1,X                    ; 5BED a701
        LDA    ,Y                       ; 5BEF a6a4  kind selects the handler at $BBEC and BC27
        STA    <$17,X                   ; 5BF1 a78817
        LDA    ,X                       ; 5BF4 a684  b7 = active
        ORA    #$80                     ; 5BF6 8a80
        STA    ,X                       ; 5BF8 a784
        CLR    <$1B,X                   ; 5BFA 6f881b
        RTS                             ; 5BFD 39
item12_spawn_exit
        LEAS   <<1,S                    ; 5BFE 3261  exit of b5:5C01
        RTS                             ; 5C00 39

* Mission 3: the two stone pillars beside the niche of the boss (x $1B00 and $1B50), drawn as sprites over the same picture in the background, both
* created from camera x $1A01 on. Items of kind $12 without code of their own.
item12_spawn
        LEAS   <<-1,S                   ; 5C01 327f  ,S = number of the item
        LDA    <mission                 ; 5C03 9636
        CMPA   #$03                     ; 5C05 8103
        BNE    item12_spawn_exit        ; 5C07 26f5
        LDA    item12_spawned           ; 5C09 b60e36  b0, b1 = items created
        ANDA   #$03                     ; 5C0C 8403
        CMPA   #$03                     ; 5C0E 8103
        BEQ    item12_spawn_exit        ; 5C10 27ec  both done
        CLRB                            ; 5C12 5f
        LSRA                            ; 5C13 44  first one done: number 1
        BCC    b5_loc_5C17              ; 5C14 2401
        INCB                            ; 5C16 5c
b5_loc_5C17
        STB    ,S                       ; 5C17 e7e4
        LDY    #item12_items            ; 5C19 108e5c55
        LSLB                            ; 5C1D 58  10 bytes per record
        LSLB                            ; 5C1E 58
        LSLB                            ; 5C1F 58
        ADDB   ,S                       ; 5C20 ebe4
        ADDB   ,S                       ; 5C22 ebe4
        LEAY   B,Y                      ; 5C24 31a5
        LDD    ,Y++                     ; 5C26 eca1
        CMPD   <cam_x                   ; 5C28 10933c  camera must be past the first word
        BCC    item12_spawn_exit        ; 5C2B 24d1
        JSR    item_find_free           ; 5C2D bd5807
        BCC    item12_spawn_exit        ; 5C30 24cc  no free record: next frame
        JSR    item_init                ; 5C32 bd5bdf
        LDY    #item12_pose             ; 5C35 108e5c4c  pose table, then the bits
        LDB    ,S                       ; 5C39 e6e4
        LDA    B,Y                      ; 5C3B a6a5  left pillar 1, right pillar 0
        STA    <<2,X                    ; 5C3D a702
        LDA    item12_spawned           ; 5C3F b60e36
        LEAY   B,Y                      ; 5C42 31a5
        ORA    <<2,Y                    ; 5C44 aa22  its bit, 2 bytes behind the pose
        STA    item12_spawned           ; 5C46 b70e36
        LEAS   <<1,S                    ; 5C49 3261
        RTS                             ; 5C4B 39

* poses of the two items, then bit masks for item12_spawned (only the first two are used)
item12_pose
        FCB    $01,$00                  ; 5C4C
        FCB    $01,$02,$04,$08,$10,$20,$40 ; 5C4E

* camera x, then the item init record
item12_items
        FDB    $1A00,$1B00,$00B0,$0120  ; 5C55
        FCB    $1A,$12                  ; 5C5D
        FDB    $1A00,$1B50,$00B0,$0120  ; 5C5F
        FCB    $1A,$12                  ; 5C67

* Camera x $1A70 and up, once: the last boss on his seat, a picture only (kind $13). The entry walk of the boss (b1:5591) removes it and the real enemy gets up.
boss_stand_in_spawn
        LDA    item_spawned             ; 5C69 b60e33  b4 = done
        BITA   #$10                     ; 5C6C 8510
        BNE    b5_loc_5C93              ; 5C6E 2623
        LDD    <cam_x                   ; 5C70 dc3c
        CMPD   #$1A70                   ; 5C72 10831a70
        BCS    b5_loc_5C93              ; 5C76 251b
        JSR    item_find_free           ; 5C78 bd5807
        BCC    b5_loc_5C93              ; 5C7B 2416  no free record: next frame
        LDA    item_spawned             ; 5C7D b60e33  b4 = done
        ORA    #$10                     ; 5C80 8a10
        STA    item_spawned             ; 5C82 b70e33
        LDY    #boss_stand_in_item      ; 5C85 108e5c94
        JSR    item_init                ; 5C89 bd5bdf
        LDA    #$5C                     ; 5C8C 865c  pose $5C of picture set 2 = the boss sitting
        STA    <<2,X                    ; 5C8E a702
        STX    intro_prop               ; 5C90 bf0e53  pointer for b1:5591
b5_loc_5C93
        RTS                             ; 5C93 39
boss_stand_in_item
        FDB    $1B8A,$00E0,$0150        ; 5C94
        FCB    $02,$13                  ; 5C9A
