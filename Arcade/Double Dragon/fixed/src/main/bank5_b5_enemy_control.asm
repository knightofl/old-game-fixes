* bank5_b5_enemy_control - starts at $68D0

* Remove enemy X in play (+0 b7 and b6) when its picture position Y+Z is more than $40 below the lower edge of the view (cam_y).
* Nothing happens while the stage end sequence runs. Called for every active enemy in every pass ($BA77). In: X. Changes D, Y.
enemy_remove_far
        LEAS   <<-4,S                   ; 68D0 327c  word on the stack = Y+Z, height in the picture
        LDA    stage_end_phase          ; 68D2 b60e2d  stage end sequence runs: leave them alone
        BNE    b5_loc_6942              ; 68D5 266b
        LDA    ,X                       ; 68D7 a684  only enemies in play
        ANDA   #$C0                     ; 68D9 84c0
        CMPA   #$C0                     ; 68DB 81c0
        BNE    b5_loc_6942              ; 68DD 2663
        LDD    <<6,X                    ; 68DF ec06  depth + height = place in the picture, counted upwards
        ADDD   <<8,X                    ; 68E1 e308
        STD    ,S                       ; 68E3 ede4
        LDD    <cam_y                   ; 68E5 dc3f  $80 above the upper edge of the view (256 lines)
        ADDD   #$0180                   ; 68E7 c30180
        CMPD   ,S                       ; 68EA 10a3e4
        BCS    b5_loc_6905              ; 68ED 2516  higher than that: ends without any effect, see $6905
        LDD    ,S                       ; 68EF ece4  Y+Z + $40
        ADDD   #$0040                   ; 68F1 c30040
        CMPA   #$FF                     ; 68F4 81ff  slightly negative: below the edge as well
        BEQ    b5_loc_690E              ; 68F6 2716
        CMPD   <cam_y                   ; 68F8 10933f  below cam_y - $40: remove
        BCS    b5_loc_690E              ; 68FB 2511
        LDA    ,X                       ; 68FD a684  sets b6, which is set already
        ORA    #$40                     ; 68FF 8a40
        STA    ,X                       ; 6901 a784
        BRA    b5_loc_6942              ; 6903 203d
b5_loc_6905
        LDA    <$15,X                   ; 6905 a68815  rare: far above the picture. Both branches leave: the test of b6 (in the air) has no effect
        BITA   #$40                     ; 6908 8540
        BNE    b5_loc_6942              ; 690A 2636
        BRA    b5_loc_6942              ; 690C 2034
b5_loc_690E
        CLR    ,X                       ; 690E 6f84  free the record
        TST    <$17,X                   ; 6910 6d8817  b7 of +$17 = final enemy: report it in b7 of stage_flags
        BPL    b5_loc_691D              ; 6913 2a08

* Never run: the final enemies do not fall out of the picture this way
        LDA    stage_flags              ; 6915 b609f2
        ORA    #$80                     ; 6918 8a80
        STA    stage_flags              ; 691A b709f2
b5_loc_691D
        DEC    enemy_count              ; 691D 7a09ef  one enemy less
        LDA    <$45,X                   ; 6920 a68845  counted for the zone limit as well (b0:60AA)
        BEQ    b5_loc_6928              ; 6923 2703
        DEC    enemy_flag45_n           ; 6925 7a0ab5
b5_loc_6928
        LDA    <$21,X                   ; 6928 a68821  carries nothing
        BEQ    b5_loc_6942              ; 692B 2715
        LDY    <$41,X                   ; 692D 10ae8841  Y = carried item; it goes with the enemy
        CLR    ,Y                       ; 6931 6fa4  free the item record; its kind is not counted off here, unlike $6EAB
        CLR    <$16,Y                   ; 6933 6fa816
        CLR    <$1F,Y                   ; 6936 6fa81f  no holder
        CLR    <$20,Y                   ; 6939 6fa820
        CLR    <$21,X                   ; 693C 6f8821
        CLR    <$42,X                   ; 693F 6f8842  clears only the low byte of the pointer +$41; harmless, +$21 is 0
b5_loc_6942
        LEAS   <<4,S                    ; 6942 3264
        RTS                             ; 6944 39

* Enemy X that carries a knife or dynamite (item kind 6 or 5, +$21 = 1 or 4): start its throw attack when the target is in line,
* $30-$DF away and looks at the enemy. Not while another item of the kind lies around. After the state routine in every enemy update.
enemy_throw_item
        LDA    <$21,X                   ; 6945 a68821  code of the thing it carries
        CMPA   #$01                     ; 6948 8101  1 = knife
        BNE    b5_loc_6955              ; 694A 2609
        LDA    item6_free_n             ; 694C b60e37  only while no other item of this kind lies around
        CMPA   #$01                     ; 694F 8101
        BCC    b5_loc_69BF              ; 6951 246c
        BCS    b5_loc_6960              ; 6953 250b  always, the compare has set C
b5_loc_6955
        CMPA   #$04                     ; 6955 8104  4 = dynamite
        BNE    b5_loc_69BF              ; 6957 2666
        LDA    item5_free_n             ; 6959 b60e38  only while no other one lies around
        CMPA   #$01                     ; 695C 8101
        BCC    b5_loc_69BF              ; 695E 245f
b5_loc_6960
        LDA    <$1B,X                   ; 6960 a6881b  state
        ANDA   #$3F                     ; 6963 843f
        CMPA   #$00                     ; 6965 8100  free to act
        BEQ    b5_loc_6978              ; 6967 270f
        CMPA   #$10                     ; 6969 8110  $10 = waits at its entrance (b1:4B7B)
        BNE    b5_loc_69BF              ; 696B 2652
        LDA    <$4B,X                   ; 696D a6884b  entrances 4 and 6 only: it throws from up there
        CMPA   #$04                     ; 6970 8104
        BEQ    b5_loc_6978              ; 6972 2704
        CMPA   #$06                     ; 6974 8106
        BNE    b5_loc_69BF              ; 6976 2647
b5_loc_6978
        LDA    target_dy                ; 6978 b60e49  distance in depth
        CMPA   #$08                     ; 697B 8108  not in the same depth
        BCC    b5_loc_69BF              ; 697D 2440
        LDA    target_dx                ; 697F b60e48  distance across
        CMPA   #$E0                     ; 6982 81e0  too far
        BCC    b5_loc_69BF              ; 6984 2439
        CMPA   #$30                     ; 6986 8130  too close for a throw
        BCS    enemy_too_close_to_throw ; 6988 2536
        JSR    far_target_faces_enemy   ; 698A bdfc00  Z = 1: the target looks at this enemy; it does not throw at a back
        BNE    b5_loc_69BF              ; 698D 2630
        LDY    #enemy_throw_attacks     ; 698F 108e69d6
        LDA    <$1B,X                   ; 6993 a6881b  always false: state 0 or $10 at this point
        ANDA   #$3F                     ; 6996 843f
        CMPA   #$07                     ; 6998 8107
        BEQ    b5_loc_69A3              ; 699A 2707
        LDA    #$07                     ; 699C 8607  state 7 = attack
        STA    <$1B,X                   ; 699E a7881b
        BRA    b5_loc_69B2              ; 69A1 200f
b5_loc_69A3
        LDA    <$1E,X                   ; 69A3 a6881e  never run: the state is 0 or $10 here ($6960-$6976 left with all others). Running attack
        LDB    <<1,X                    ; 69A6 e601
        CMPB   #$22                     ; 69A8 c122  types $22 and up use entries 11 and up
        BCS    b5_loc_69AE              ; 69AA 2502  $22 -> $0B, $23 -> $0C
        SUBB   #$17                     ; 69AC c017
b5_loc_69AE
        CMPA   B,Y                      ; 69AE a1a5  the throw is under way
        BEQ    b5_loc_69BF              ; 69B0 270d  leave it alone
b5_loc_69B2
        LDA    <<1,X                    ; 69B2 a601  attack number of the throw for this type
        CMPA   #$22                     ; 69B4 8122
        BCS    b5_loc_69BA              ; 69B6 2502
        SUBA   #$17                     ; 69B8 8017  as above
b5_loc_69BA
        LDA    A,Y                      ; 69BA a6a6
        STA    <$1E,X                   ; 69BC a7881e  state 7 calls it with this number
b5_loc_69BF
        RTS                             ; 69BF 39

* Target nearer than $30: an enemy that waits at entrance 4 or 6 leaps down instead (state $11, kind 3)
enemy_too_close_to_throw
        LDA    <$4B,X                   ; 69C0 a6884b  entrance number; other enemies do nothing
        CMPA   #$04                     ; 69C3 8104
        BEQ    b5_loc_69CB              ; 69C5 2704
        CMPA   #$06                     ; 69C7 8106
        BNE    b5_loc_69D5              ; 69C9 260a
b5_loc_69CB
        LDA    #$11                     ; 69CB 8611  state $11 = jump
        STA    <$1B,X                   ; 69CD a7881b
        LDA    #$03                     ; 69D0 8603  +$4E = 3: scripted entrance
        STA    <$4E,X                   ; 69D2 a7884e
b5_loc_69D5
        RTS                             ; 69D5 39

* Attack number of the throw by type 0-$0A, $22, $23 (index as above); $FF = this type never carries one
enemy_throw_attacks
        FCB    $0C,$0C,$FF,$0D,$FF,$FF,$FF,$FF,$03,$02,$FF,$03,$02 ; 69D6  types 0, 1 (not used), 3: $0D; 8 and $22: 3; 9 and $23: 2

* X range of the world in which items off the screen are kept, by mission. Then by area_no: highest X, lowest X
item_keep_ranges
        FDB    item_keep_mission0       ; 69E3
        FDB    item_keep_mission1       ; 69E5
        FDB    item_keep_mission2       ; 69E7
        FDB    item_keep_mission3       ; 69E9
item_keep_mission0
        FDB    $01D4,$0020              ; 69EB  mission 0, areas 0-2
        FDB    $03C8,$01D8              ; 69EF
        FDB    $04F0,$0380              ; 69F3
item_keep_mission1
        FDB    $071E,$0510              ; 69F7  mission 1, areas 0-1
        FDB    $08A0,$071E              ; 69FB
item_keep_mission2
        FDB    $0A09,$0800              ; 69FF  mission 2, areas 0-4
        FDB    $0C10,$0A10              ; 6A03
        FDB    $0F29,$0C10              ; 6A07
        FDB    $1122,$0F30              ; 6A0B
        FDB    $1430,$1126              ; 6A0F
item_keep_mission3
        FDB    $1A00,$1510              ; 6A13  mission 3, areas 0-1
        FDB    $1BF0,$1510              ; 6A17

* Remove item X when it is off the screen and outside the X range of the current area, and lower the counter of its kind. Items in the hand of
* an active enemy or player stay. Every item in every pass ($BC52), not after the final enemy is gone. Changes D, Y.
item_remove_offscreen
        LDA    stage_flags              ; 6A1B b609f2
        LBMI   b5_loc_6ABC              ; 6A1E 102b009a  final enemy gone: items stay for the stage end sequence
        LDD    <<4,X                    ; 6A22 ec04  more than $40 left of the camera
        ADDD   #$0040                   ; 6A24 c30040
        CMPD   <cam_x                   ; 6A27 10933c
        BCS    b5_loc_6A61              ; 6A2A 2535  no range test, only the exceptions below
        LDA    <mission                 ; 6A2C 9636
        LDY    #item_keep_ranges        ; 6A2E 108e69e3  table of the mission
        LSLA                            ; 6A32 48
        LDY    A,Y                      ; 6A33 10aea6
        LDA    <area_no                 ; 6A36 9638
        LSLA                            ; 6A38 48  4 bytes per area
        LSLA                            ; 6A39 48
        LEAY   A,Y                      ; 6A3A 31a6
        LDA    <<4,X                    ; 6A3C a604  X just below 0: off the left edge of the world
        CMPA   #$FF                     ; 6A3E 81ff
        BEQ    b5_loc_6A61              ; 6A40 271f
        LDD    <cam_x                   ; 6A42 dc3c  left of the camera: only the lower limit counts
        CMPD   <<4,X                    ; 6A44 10a304
        BCC    b5_loc_6A5A              ; 6A47 2411
        LDD    ,Y                       ; 6A49 eca4  right of the upper limit: remove
        CMPD   <<4,X                    ; 6A4B 10a304
        BCS    b5_loc_6A61              ; 6A4E 2511
        LDD    <cam_x                   ; 6A50 dc3c
        ADDD   #$0120                   ; 6A52 c30120  inside the picture: keep
        CMPD   <<4,X                    ; 6A55 10a304
        BCC    b5_loc_6ABC              ; 6A58 2462
b5_loc_6A5A
        LDD    <<2,Y                    ; 6A5A ec22  compare with the lower limit
        CMPD   <<4,X                    ; 6A5C 10a304
        BCS    b5_loc_6ABC              ; 6A5F 255b  no: keep
b5_loc_6A61
        LDA    <$16,X                   ; 6A61 a68816  b7 = carried
        BPL    b5_loc_6A75              ; 6A64 2a0f
        LDY    <$1F,X                   ; 6A66 10ae881f  Y = holder
        LDA    ,Y                       ; 6A6A a6a4
        BPL    b5_loc_6A75              ; 6A6C 2a07  holder no longer active: remove the item too
        LDA    <$21,Y                   ; 6A6E a6a821  holder carries something: it is this item
        BEQ    b5_loc_6A75              ; 6A71 2702
        BRA    b5_loc_6ABC              ; 6A73 2047
b5_loc_6A75
        LDA    <$1B,X                   ; 6A75 a6881b  state of the item
        ANDA   #$3F                     ; 6A78 843f
        LDB    <$17,X                   ; 6A7A e68817
        CMPB   #$05                     ; 6A7D c105  kinds 5 and 6 are kept in the states that end by themselves
        BEQ    b5_loc_6A8B              ; 6A7F 270a
        CMPB   #$06                     ; 6A81 c106  knife
        BNE    b5_loc_6A93              ; 6A83 260e
        CMPA   #$03                     ; 6A85 8103  state 3: keep
        BEQ    b5_loc_6ABC              ; 6A87 2733
        BNE    b5_loc_6A93              ; 6A89 2608
b5_loc_6A8B
        CMPA   #$04                     ; 6A8B 8104  kind 5: state 4 = explosion
        BEQ    b5_loc_6ABC              ; 6A8D 272d
        CMPA   #$10                     ; 6A8F 8110  state $10
        BEQ    b5_loc_6ABC              ; 6A91 2729
b5_loc_6A93
        LDD    #$0000                   ; 6A93 cc0000  free the record
        STA    ,X                       ; 6A96 a784
        STD    <$1F,X                   ; 6A98 ed881f  no holder
        STA    <$16,X                   ; 6A9B a78816
        LDA    <$17,X                   ; 6A9E a68817  counted kinds are 0 and 3-6
        CMPA   #$07                     ; 6AA1 8107
        BCC    b5_loc_6ABC              ; 6AA3 2417
        LDY    #item_counter_index      ; 6AA5 108e734b
        LDA    A,Y                      ; 6AA9 a6a6
        CMPA   #$FF                     ; 6AAB 81ff  kinds 1 and 2 have no counter
        BEQ    b5_loc_6ABC              ; 6AAD 270d
        LDY    #item_counter_ptrs       ; 6AAF 108e7352
        LDY    A,Y                      ; 6AB3 10aea6  Y = counter
        TST    ,Y                       ; 6AB6 6da4  never below 0
        BEQ    b5_loc_6ABC              ; 6AB8 2702
        DEC    ,Y                       ; 6ABA 6aa4  one less, a new one may appear
b5_loc_6ABC
        RTS                             ; 6ABC 39

* Last mission with area_no set: when the last boss (enemy type 2) is free to act, its target is on its feet, within 8 in depth and at least
* $39 away across, start attack 4: the machine gun. Runs after the state routine ($BA67). In: X. X, Y, U kept except Y.
type2_try_shot
        PSHS   U                        ; 6ABD 3440
        LEAS   <<-3,S                   ; 6ABF 327d  the locals are not used
        LDA    <area_no                 ; 6AC1 9638  the first area has no boss
        BEQ    b5_loc_6B1F              ; 6AC3 275a
        LDA    <<1,X                    ; 6AC5 a601
        CMPA   #$02                     ; 6AC7 8102  last boss only
        BNE    b5_loc_6B1F              ; 6AC9 2654
        LDA    <$15,X                   ; 6ACB a68815
        BITA   #$40                     ; 6ACE 8540  b6 = in the air
        BNE    b5_loc_6B1F              ; 6AD0 264d
        LDA    <$1B,X                   ; 6AD2 a6881b  state 0 = free to act
        ANDA   #$3F                     ; 6AD5 843f
        CMPA   #$00                     ; 6AD7 8100
        BNE    b5_loc_6B1F              ; 6AD9 2644
        LDU    target_obj               ; 6ADB fe0e4b  U = target. The last boss was reached with K_MISSION=3
        LDA    <$1B,U                   ; 6ADE a6c81b
        ANDA   #$3F                     ; 6AE1 843f
        CMPA   #$05                     ; 6AE3 8105  lies on the floor
        BEQ    b5_loc_6B1F              ; 6AE5 2738
        CMPA   #$01                     ; 6AE7 8101  is knocked down
        BEQ    b5_loc_6B1F              ; 6AE9 2734
        CMPA   #$04                     ; 6AEB 8104  gets up
        BEQ    b5_loc_6B1F              ; 6AED 2730
        LDA    target_dy                ; 6AEF b60e49  depth distance
        CMPA   #$08                     ; 6AF2 8108
        BCC    b5_loc_6B1F              ; 6AF4 2429
        LDA    target_dx                ; 6AF6 b60e48
        CMPA   #$39                     ; 6AF9 8139  closer: he uses his fists instead
        BCS    b5_loc_6B1F              ; 6AFB 2522
        JSR    random_b5                ; 6AFD bd4db3  index 0-7 by chance
        TFR    A,B                      ; 6B00 1f89
        ANDA   #$07                     ; 6B02 8407
        LDY    #type2_shot_chance       ; 6B04 108e6b23
        LDA    A,Y                      ; 6B08 a6a6  0 = shoot; negative entries would mean not this time
        BMI    b5_loc_6B1F              ; 6B0A 2b13  all entries are 0, so the random choice never prevents the shot
        LDA    #$07                     ; 6B0C 8607  state 7 = attack
        STA    <$1B,X                   ; 6B0E a7881b
        LDA    #$04                     ; 6B11 8604  attack 4, b5:7755
        STA    <$1E,X                   ; 6B13 a7881e
        LDA    target_side              ; 6B16 b60e4a  b0 = target on the left -> facing $80
        RORA                            ; 6B19 46  turn to the target
        RORA                            ; 6B1A 46
        ANDA   #$80                     ; 6B1B 8480
        STA    <<3,X                    ; 6B1D a703
b5_loc_6B1F
        LEAS   <<3,S                    ; 6B1F 3263
        PULS   U,PC                     ; 6B21 35c0
type2_shot_chance
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 6B23  chance table of 8 entries: always shoot

* Every pass, after the enemies ($BA99): when the final enemy is gone (stage_flags b7), remove all enemies that have not come into play and make
* the others drop what they carry. Not during the stage end sequence. Changes X, Y, D.
enemies_leave
        LEAS   <<-1,S                   ; 6B2B 327f  loop counter
        LDA    stage_flags              ; 6B2D b609f2
        BPL    b5_loc_6B69              ; 6B30 2a37
        LDA    stage_end_phase          ; 6B32 b60e2d  stage end sequence runs
        BNE    b5_loc_6B69              ; 6B35 2632
        LDX    #enemies                 ; 6B37 8e045e  X = enemy record
        CLR    ,S                       ; 6B3A 6fe4
b5_loc_6B3C
        LDA    ,X                       ; 6B3C a684  active, but b6 (in play) clear: still waits for its entrance
        ANDA   #$C0                     ; 6B3E 84c0
        CMPA   #$80                     ; 6B40 8180  active, b6 clear
        BNE    b5_loc_6B51              ; 6B42 260d
        CLR    ,X                       ; 6B44 6f84  enemies still waiting when the final enemy goes (seen when forced). Free the record; an item in its hand is dropped below
        DEC    enemy_count              ; 6B46 7a09ef  one enemy less
        LDA    <$45,X                   ; 6B49 a68845  counted for the zone limit as well
        BEQ    b5_loc_6B51              ; 6B4C 2703
        DEC    enemy_flag45_n           ; 6B4E 7a0ab5  rare: an enemy that was still waiting was camera relative
b5_loc_6B51
        LDA    <$21,X                   ; 6B51 a68821  empty hands: next
        BEQ    b5_loc_6B5E              ; 6B54 2708
        JSR    drop_item                ; 6B56 bd6b6c  rare: an enemy still has something in its hand when the final enemy goes. Y = item afterwards
        LDA    #$01                     ; 6B59 8601  item state 1: knocked loose, falls down
        STA    <$1B,Y                   ; 6B5B a7a81b
b5_loc_6B5E
        LDB    #$55                     ; 6B5E c655  enemy records are $55 bytes long
        ABX                             ; 6B60 3a
        INC    ,S                       ; 6B61 6ce4
        LDA    ,S                       ; 6B63 a6e4
        CMPA   #$09                     ; 6B65 8109  nine enemies
        BCS    b5_loc_6B3C              ; 6B67 25d3
b5_loc_6B69
        LEAS   <<1,S                    ; 6B69 3261
        RTS                             ; 6B6B 39

* Object X lets go of the item in +$41. The item gets state 2 (flying), the facing of X, no holder and the thrower bits in +$34. Out: Y = item.
* X, A, B kept. Same job as b1:5C32, which is used for all other cases. Only called at $6B56.
drop_item
        PSHS   X,B,A                    ; 6B6C 3416  not executed: needs an enemy that carries something when the final enemy goes
        LDY    <$41,X                   ; 6B6E 10ae8841  Y = item
        LDD    #$0000                   ; 6B72 cc0000
        STD    <$41,X                   ; 6B75 ed8841  hand empty; the next line clears +$40, not +$21
        STA    <$40,X                   ; 6B78 a78840
        STD    <$1F,Y                   ; 6B7B eda81f  no holder
        STA    <$16,Y                   ; 6B7E a7a816  not carried
        CLR    <$21,X                   ; 6B81 6f8821  item code 0 = empty hands
        LDA    #$02                     ; 6B84 8602  state 2 = flies
        STA    <$1B,Y                   ; 6B86 a7a81b
        LDA    <<3,X                    ; 6B89 a603  looks the same way
        STA    <<3,Y                    ; 6B8B a723
        LDA    <$34,Y                   ; 6B8D a6a834  forget b6, b5, b3 and b2: who threw it last
        ANDA   #$93                     ; 6B90 8493
        STA    <$34,Y                   ; 6B92 a7a834
        LDA    <<1,X                    ; 6B95 a601  0/1 = player; the only caller has enemies, so $6B9B is never reached
        CMPA   #$02                     ; 6B97 8102
        BCC    b5_loc_6BAA              ; 6B99 240f
        LDB    #$44                     ; 6B9B c644  player 1: b6, and b2 = thrown by a player
        TSTA                            ; 6B9D 4d
        BEQ    b5_loc_6BA2              ; 6B9E 2702
        LDB    #$24                     ; 6BA0 c624  player 2: b5 and b2
b5_loc_6BA2
        ORA    <$34,Y                   ; 6BA2 aaa834
        STA    <$34,Y                   ; 6BA5 a7a834
        BRA    b5_loc_6BDF              ; 6BA8 2035
b5_loc_6BAA
        LDA    <$34,Y                   ; 6BAA a6a834
        ORA    #$08                     ; 6BAD 8a08  b3 = thrown by an enemy: does not hurt enemies
        STA    <$34,Y                   ; 6BAF a7a834
        LDA    <$17,Y                   ; 6BB2 a6a817  kind
        ANDA   #$1F                     ; 6BB5 841f
        CMPA   #$05                     ; 6BB7 8105  dynamite
        BEQ    b5_loc_6BD0              ; 6BB9 2715
        CMPA   #$06                     ; 6BBB 8106  knife
        BNE    b5_loc_6BDF              ; 6BBD 2620
        INC    item6_free_n             ; 6BBF 7c0e37  at most one free item of kind 6 and of kind 5; a second one disappears
        LDA    item6_free_n             ; 6BC2 b60e37
        CMPA   #$02                     ; 6BC5 8102
        BCS    b5_loc_6BDF              ; 6BC7 2516
        DEC    item6_free_n             ; 6BC9 7a0e37
        CLR    ,Y                       ; 6BCC 6fa4  a second knife disappears
        BRA    b5_loc_6BDF              ; 6BCE 200f
b5_loc_6BD0
        INC    item5_free_n             ; 6BD0 7c0e38  the same for dynamite
        LDA    item5_free_n             ; 6BD3 b60e38
        CMPA   #$02                     ; 6BD6 8102
        BCS    b5_loc_6BDF              ; 6BD8 2505
        DEC    item5_free_n             ; 6BDA 7a0e38
        CLR    ,Y                       ; 6BDD 6fa4  a second one disappears
b5_loc_6BDF
        PULS   A,B,X,PC                 ; 6BDF 3596

* Choose the walking pictures (+$37: 0 = seen from the front, 1 = from the back, walks upwards) and turn enemy X to its target.
* After every step of the AI and when an object gets up ($9DB5). Changes D, Y.
enemy_face_target
        LEAS   <<-3,S                   ; 6BE1 327d  the locals are not used
        CLR    <$37,X                   ; 6BE3 6f8837  front view
        LDA    target_side              ; 6BE6 b60e4a
        BITA   #$02                     ; 6BE9 8502  b1 of target_side: target is nearer to the viewer (lower depth)
        BNE    b5_loc_6C02              ; 6BEB 2615
        LDY    target_obj               ; 6BED 10be0e4b
        LDA    <$31,Y                   ; 6BF1 a6a831  b4 climbs, b3 on a ladder
        ANDA   #$18                     ; 6BF4 8418  the target is on a ladder or fence: look up
        BNE    b5_loc_6BFF              ; 6BF6 2607  target climbs: look up
        LDA    target_dy                ; 6BF8 b60e49
        CMPA   #$08                     ; 6BFB 8108  less than 8 further back: stay in front view
        BCS    b5_loc_6C02              ; 6BFD 2503
b5_loc_6BFF
        INC    <$37,X                   ; 6BFF 6c8837  1 = back view
b5_loc_6C02
        LDA    <$38,X                   ; 6C02 a68838
        ANDA   #$0F                     ; 6C05 840f
        CMPA   #$03                     ; 6C07 8103  mode 3 fetches an item: keep the facing of the walk
        BEQ    b5_loc_6C17              ; 6C09 270c
        CLRB                            ; 6C0B 5f
        LDA    target_side              ; 6C0C b60e4a
        BITA   #$01                     ; 6C0F 8501  b0 of target_side: target is on the left
        BEQ    b5_loc_6C15              ; 6C11 2702
        ORB    #$80                     ; 6C13 ca80  $80 = looks left
b5_loc_6C15
        STB    <<3,X                    ; 6C15 e703
b5_loc_6C17
        LEAS   <<3,S                    ; 6C17 3263
        RTS                             ; 6C19 39

* Enemy types that can climb: if a ladder or fence is here and the target is on another level, start to climb. All registers kept but CC.
enemy_try_ladder
        PSHS   U,Y,X,DP,B,A             ; 6C1A 347e
        LDY    #ladder_types            ; 6C1C 108e6c3e
        LDA    <<1,X                    ; 6C20 a601  type
        CMPA   #$22                     ; 6C22 8122
        BCS    b5_loc_6C28              ; 6C24 2502
        SUBA   #$17                     ; 6C26 8017  $22 -> $0B, $23 -> $0C
b5_loc_6C28
        LDA    A,Y                      ; 6C28 a6a6
        BNE    b5_loc_6C3C              ; 6C2A 2610  not 0: this type cannot climb
        LDY    target_obj               ; 6C2C 10be0e4b
        LDA    <$1B,X                   ; 6C30 a6881b  state
        ANDA   #$3F                     ; 6C33 843f
        CMPA   #$12                     ; 6C35 8112  already climbing
        BEQ    b5_loc_6C3C              ; 6C37 2703
        JSR    enemy_ladder_start       ; 6C39 bd6c4b
b5_loc_6C3C
        PULS   A,B,DP,X,Y,U,PC          ; 6C3C 35fe

* 0 = the type can climb: 0 and 1 (not used), 3, 8, 9, $22, $23. $FF for types 2, 4-7 and $0A. Also used at $6D3B
ladder_types
        FCB    $00,$00,$FF,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 6C3E  index: type 0-$0A, $22, $23

* Start climbing (state $12) when the target is $38 or more higher or more than $60 lower and the last step of the enemy touched a ladder or fence.
* Only one enemy at a time climbs (climb_users). In: X enemy, Y target, col_surface and $0B4D of the last step. Changes D, Y.
enemy_ladder_start
        PSHS   Y                        ; 6C4B 3420  0,S to 3,S locals, 4,S saved Y
        LEAS   <<-4,S                   ; 6C4D 327c
        LDA    #$02                     ; 6C4F 8602  local 0 = climbing phase, 2 = up
        STA    ,S                       ; 6C51 a7e4
        LDD    <<8,Y                    ; 6C53 ec28  height of the target minus own height
        SUBD   <<8,X                    ; 6C55 a308
        LBEQ   b5_loc_6D13              ; 6C57 102700b8  same level
        BPL    b5_loc_6C72              ; 6C5B 2a15  target is higher
        STD    <<1,S                    ; 6C5D ed61
        LDD    #$0000                   ; 6C5F cc0000  make it positive
        SUBD   <<1,S                    ; 6C62 a361
        CMPD   #$0060                   ; 6C64 10830060  lower by less than $60: nothing
        LBCS   b5_loc_6D13              ; 6C68 102500a7  less than $60 lower: stay up here
        LDA    #$03                     ; 6C6C 8603  3 = climb down
        STA    ,S                       ; 6C6E a7e4
        BRA    b5_loc_6C7A              ; 6C70 2008
b5_loc_6C72
        CMPD   #$0038                   ; 6C72 10830038  higher by less than $38: nothing
        LBCS   b5_loc_6D13              ; 6C76 10250099  less than $38 higher: no need
b5_loc_6C7A
        LDA    col_floor                ; 6C7A b60b4d  low nibble = probes that touch something climbable
        ANDA   #$0F                     ; 6C7D 840f
        LBEQ   b5_loc_6D13              ; 6C7F 10270090
        LDA    <$21,X                   ; 6C83 a68821  code of the thing it carries
        BEQ    b5_loc_6C9F              ; 6C86 2717  nothing
        LDA    <<1,X                    ; 6C88 a601
        CMPA   #$02                     ; 6C8A 8102  a player type: never here
        LBCS   b5_loc_6D13              ; 6C8C 10250083
        LDA    <$21,X                   ; 6C90 a68821
        CMPA   #$03                     ; 6C93 8103  1 = knife, 2 = kind 7
        BCS    b5_loc_6C9F              ; 6C95 2508
        CMPA   #$04                     ; 6C97 8104  4 = dynamite
        BEQ    b5_loc_6C9F              ; 6C99 2704
        CMPA   #$07                     ; 6C9B 8107  7 = kind $0E; types that climb never carry it, so the branch is not reached
        BNE    b5_loc_6D13              ; 6C9D 2674
b5_loc_6C9F
        LDA    <$32,X                   ; 6C9F a68832  b6 of +$32 = surface $0F, set again below
        ANDA   #$BF                     ; 6CA2 84bf
        STA    <$32,X                   ; 6CA4 a78832
        CLRB                            ; 6CA7 5f  B = value for the AI mode, 0 = ladder
        LDA    col_surface              ; 6CA8 b60b4a
        CMPA   #$01                     ; 6CAB 8101  1 = ladder
        BEQ    b5_loc_6CDD              ; 6CAD 272e
        CMPA   #$02                     ; 6CAF 8102  2 = fence
        BNE    b5_loc_6CCF              ; 6CB1 261c
        LDD    <<8,X                    ; 6CB3 ec08  this load destroys B: the low byte of the height becomes the AI mode at $6CF4 (0 in play, see analysis/bugs/b5b.md)
        CMPD   #$0110                   ; 6CB5 10830110
        BCS    b5_loc_6CDD              ; 6CB9 2522  below $110: may climb
        CMPD   #$0160                   ; 6CBB 10830160
        BCC    b5_loc_6CDD              ; 6CBF 241c  from $160 on: may climb
        LDY    #move_old                ; 6CC1 108e0dfb  not reached in play, enemies start to climb from below $110 or from $160 on: back to the position before the step
        LDD    ,Y++                     ; 6CC5 eca1
        STD    <<4,X                    ; 6CC7 ed04  X
        LDD    ,Y++                     ; 6CC9 eca1
        STD    <<6,X                    ; 6CCB ed06  depth
        BCS    b5_loc_6D13              ; 6CCD 2544  always taken: LDD and STD leave the C of the compare
b5_loc_6CCF
        CMPA   #$03                     ; 6CCF 8103  3 = fence as well
        BEQ    b5_loc_6CDD              ; 6CD1 270a
        LDB    <$32,X                   ; 6CD3 e68832  all others, in practice $0F = ladder of mission 2
        ORB    #$40                     ; 6CD6 ca40
        STB    <$32,X                   ; 6CD8 e78832
        LDB    #$80                     ; 6CDB c680  AI mode 0 with b7
b5_loc_6CDD
        STB    <<1,S                    ; 6CDD e761  local 1 = AI mode
        ANDB   #$0F                     ; 6CDF c40f  index of the list of climbers: always 0
        TFR    B,A                      ; 6CE1 1f98
        INCA                            ; 6CE3 4c  limit = index + 1 = 1 climber
        STA    <<2,S                    ; 6CE4 a762
        LDY    #climb_users             ; 6CE6 108e0e0b  enemies already on this ladder
        LDA    B,Y                      ; 6CEA a6a5  number of climbers
        CMPA   <<2,S                    ; 6CEC a162
        BCC    b5_loc_6D13              ; 6CEE 2423  ladder is occupied
        INC    B,Y                      ; 6CF0 6ca5  take the place; climb_end (b1:4FB7) gives it back
        LDA    <<1,S                    ; 6CF2 a661
        STA    <$38,X                   ; 6CF4 a78838  AI mode: 0 or $80 in play, not a ladder number
        LDA    ,S                       ; 6CF7 a6e4  phase 2 = up, 3 = down
        STA    <$37,X                   ; 6CF9 a78837
        LDA    #$12                     ; 6CFC 8612  state $12 = climbing
        STA    <$1B,X                   ; 6CFE a7881b
        LDA    <$31,X                   ; 6D01 a68831  b4 of +$31 = climbs
        ORA    #$10                     ; 6D04 8a10
        TSTB                            ; 6D06 5d  B is 0 since $6CDF, so b3 (no steps sideways) is always set, for fences too; harmless
        BNE    b5_loc_6D0B              ; 6D07 2602
        ORA    #$08                     ; 6D09 8a08
b5_loc_6D0B
        STA    <$31,X                   ; 6D0B a78831
        LDD    <<4,S                    ; 6D0E ec64  saved Y = the target
        STD    <$2D,X                   ; 6D10 ed882d  +$2D = the player it climbs after
b5_loc_6D13
        LEAS   <<4,S                    ; 6D13 3264
        PULS   Y,PC                     ; 6D15 35a0

* Ladder of mission 2: section 1, cam_x from $1100 and cam_y below $120. Send enemies that have +$31 b3 set to the ladder (AI mode $0F), unless
* a player is on a ladder. +$31 b3 is only set while an enemy climbs (state $12), and this runs in state 0: the mode is never given.
enemy_mode_f_check
        LDA    <mission                 ; 6D17 9636
        LDB    <section                 ; 6D19 d637  compares mission and section together
        CMPD   #$0201                   ; 6D1B 10830201
        BNE    b5_loc_6D60              ; 6D1F 263f
        LDD    <cam_x                   ; 6D21 dc3c  rarely reached: section 1 of mission 2. Last part of the section only
        CMPD   #$1100                   ; 6D23 10831100
        BCS    b5_loc_6D60              ; 6D27 2537
        LDD    <cam_y                   ; 6D29 dc3f
        CMPD   #$0120                   ; 6D2B 10830120
        BCC    b5_loc_6D60              ; 6D2F 242f  already above the ladder
        LDA    p1_climb_flags           ; 6D31 b603d3  b3 = a player is on a ladder
        ORA    p2_climb_flags           ; 6D34 ba0431
        ANDA   #$08                     ; 6D37 8408
        BNE    b5_loc_6D60              ; 6D39 2625
        LDY    #ladder_types            ; 6D3B 108e6c3e
        LDA    <<1,X                    ; 6D3F a601
        CMPA   #$22                     ; 6D41 8122
        BCS    b5_loc_6D47              ; 6D43 2502
        SUBA   #$17                     ; 6D45 8017  $22 -> $0B, $23 -> $0C; no such enemy came here in play
b5_loc_6D47
        LDA    A,Y                      ; 6D47 a6a6  type cannot climb
        BNE    b5_loc_6D60              ; 6D49 2615
        LDA    <$38,X                   ; 6D4B a68838  already on its way
        ANDA   #$0F                     ; 6D4E 840f
        CMPA   #$0F                     ; 6D50 810f
        BEQ    b5_loc_6D60              ; 6D52 270c
        LDA    <$31,X                   ; 6D54 a68831
        BITA   #$08                     ; 6D57 8508  b3 of the enemy, cleared at the end of every climb (b1:4FEE)
        BEQ    b5_loc_6D60              ; 6D59 2705
        LDA    #$0F                     ; 6D5B 860f  never reached, see the header: AI mode $0F = go to the ladder, b1:4A7A
        STA    <$38,X                   ; 6D5D a78838
b5_loc_6D60
        RTS                             ; 6D60 39

* Mission 1: once cam_x has reached $618, remove enemy X when it stands left of $600 (X at most $600), with its item. After the lift the way back
* is closed. Before the state routine ($BA31). Changes D, Y.
enemy_remove_mission1
        PSHS   U                        ; 6D61 3440
        LDA    <mission                 ; 6D63 9636
        CMPA   #$01                     ; 6D65 8101
        BNE    b5_loc_6DCE              ; 6D67 2665
        LDD    <cam_x                   ; 6D69 dc3c
        CMPD   #$0618                   ; 6D6B 10830618
        BCS    b5_loc_6DCE              ; 6D6F 255d  camera not far enough
        LDD    #$0600                   ; 6D71 cc0600
        CMPD   <<4,X                    ; 6D74 10a304
        BCS    b5_loc_6DCE              ; 6D77 2555  enemy is further right: keep
        CLR    ,X                       ; 6D79 6f84  free the record, forget side and hit flags
        CLR    <$13,X                   ; 6D7B 6f8813
        CLR    <$15,X                   ; 6D7E 6f8815
        DEC    enemy_count              ; 6D81 7a09ef  one enemy less
        LDA    <$45,X                   ; 6D84 a68845  counted for the zone limit as well
        BEQ    b5_loc_6D8C              ; 6D87 2703
        DEC    enemy_flag45_n           ; 6D89 7a0ab5  no enemy left behind the lift was camera relative in the recorded play
b5_loc_6D8C
        LDA    <$17,X                   ; 6D8C a68817
        BPL    b5_loc_6D99              ; 6D8F 2a08  b7 of +$17 = boss of the mission: report his end

* Never run: the boss does not come back this far
        LDA    stage_flags              ; 6D91 b609f2
        ORA    #$80                     ; 6D94 8a80
        STA    stage_flags              ; 6D96 b709f2
b5_loc_6D99
        LDA    <$21,X                   ; 6D99 a68821  carries nothing
        BEQ    b5_loc_6DCE              ; 6D9C 2730
        LDY    <$41,X                   ; 6D9E 10ae8841  Y = item
        LDD    #$0000                   ; 6DA2 cc0000
        STA    ,Y                       ; 6DA5 a7a4  the item disappears too
        STA    <$21,X                   ; 6DA7 a78821
        STD    <$41,X                   ; 6DAA ed8841  hand empty
        STD    <$1F,Y                   ; 6DAD eda81f  no holder
        STA    <$16,Y                   ; 6DB0 a7a816
        LDA    <$17,Y                   ; 6DB3 a6a817  counted kinds are 0 and 3-6
        CMPA   #$07                     ; 6DB6 8107
        BCC    b5_loc_6DCE              ; 6DB8 2414
        LDU    #item_counter_index      ; 6DBA ce734b
        LDA    A,U                      ; 6DBD a6c6
        CMPA   #$FF                     ; 6DBF 81ff  kind without a counter
        BEQ    b5_loc_6DCE              ; 6DC1 270b
        LDU    #item_counter_ptrs       ; 6DC3 ce7352
        LDU    A,U                      ; 6DC6 eec6
        TST    ,U                       ; 6DC8 6dc4  never below 0
        BEQ    b5_loc_6DCE              ; 6DCA 2702
        DEC    ,U                       ; 6DCC 6ac4
b5_loc_6DCE
        PULS   U,PC                     ; 6DCE 35c0

* When the clock is at 0: player X dies (state 1, reaction 8, energy 0) as soon as he is not in the air and not knocked down already. On a ladder
* he falls off first. A held or holding partner is freed or dies too. Every second pass for each player ($8AB7), before the state routine.
player_time_over
        PSHS   Y                        ; 6DD0 3420
        LDD    clock_hi                 ; 6DD2 fc0e5d
        LBNE   b5_loc_6E55              ; 6DD5 1026007c  time left: nothing
        LDA    <$1B,X                   ; 6DD9 a6881b  state without b7
        ANDA   #$7F                     ; 6DDC 847f
        CMPA   #$01                     ; 6DDE 8101  already hit
        BEQ    b5_loc_6E55              ; 6DE0 2773
        CMPA   #$00                     ; 6DE2 8100  state 0 = walks, stands or climbs
        BNE    b5_loc_6DF9              ; 6DE4 2613
        LDA    <$37,X                   ; 6DE6 a68837  +$37 = walking pictures 0/1, climbing phases from 2 on
        CMPA   #$02                     ; 6DE9 8102  pose group 2 and up (on a ladder): fall off first
        BCS    b5_loc_6E40              ; 6DEB 2553
        LDA    #$01                     ; 6DED 8601  climbs: knocked down with reaction 1; dies after that
        STA    <$1B,X                   ; 6DEF a7881b
        LDA    #$01                     ; 6DF2 8601
        STA    <$22,X                   ; 6DF4 a78822
        BRA    b5_loc_6E55              ; 6DF7 205c
b5_loc_6DF9
        LDB    <$15,X                   ; 6DF9 e68815  b6 = in the air
        BITB   #$40                     ; 6DFC c540
        BNE    b5_loc_6E55              ; 6DFE 2655  in the air: wait for the landing
        ANDA   #$F7                     ; 6E00 84f7  A is still the state, so the status +$4C is overwritten by the state number; no effect, see analysis/bugs/b5b.md
        STA    <$4C,X                   ; 6E02 a7884c
        LDA    <$1B,X                   ; 6E05 a6881b  state
        ANDA   #$3F                     ; 6E08 843f
        CMPA   #$06                     ; 6E0A 8106  holds somebody from the front
        BEQ    b5_loc_6E1A              ; 6E0C 270c
        CMPA   #$08                     ; 6E0E 8108  state 8: second attack state of a holder
        BEQ    b5_loc_6E1A              ; 6E10 2708
        CMPA   #$09                     ; 6E12 8109  holds somebody from behind
        BEQ    b5_loc_6E1A              ; 6E14 2704
        LDA    #$0A                     ; 6E16 860a  the value is not used
        BNE    b5_loc_6E40              ; 6E18 2626  always branches
b5_loc_6E1A
        LDY    <$2D,X                   ; 6E1A 10ae882d  needs a hold at the moment the time runs out; forced with clock = 0: works as described. Y = partner
        LDA    <$16,Y                   ; 6E1E a6a816
        ANDA   #$F9                     ; 6E21 84f9  b2 and b1 of +$16 = drawn as a pair
        STA    <$16,Y                   ; 6E23 a7a816
        LDA    <<1,Y                    ; 6E26 a621  type of the partner
        CMPA   #$02                     ; 6E28 8102
        BCC    b5_loc_6E3B              ; 6E2A 240f
        LDA    #$01                     ; 6E2C 8601  the partner is a player: dies as well
        STA    <$1B,Y                   ; 6E2E a7a81b
        LDA    #$08                     ; 6E31 8608  reaction 8 = death
        STA    <$22,Y                   ; 6E33 a7a822
        CLR    <$1F,Y                   ; 6E36 6fa81f  no energy left
        BRA    b5_loc_6E40              ; 6E39 2005
b5_loc_6E3B
        LDA    #$00                     ; 6E3B 8600  the partner is an enemy: free to act again
        STA    <$1B,Y                   ; 6E3D a7a81b
b5_loc_6E40
        LDA    #$01                     ; 6E40 8601  state 1 with reaction 8 = death (b1:420B)
        STA    <$1B,X                   ; 6E42 a7881b
        LDA    #$08                     ; 6E45 8608
        STA    <$22,X                   ; 6E47 a78822  8 = death reaction
        CLR    <$1F,X                   ; 6E4A 6f881f  the bar is empty
        LDA    <$16,X                   ; 6E4D a68816
        ANDA   #$F9                     ; 6E50 84f9  not part of a pair any more
        STA    <$16,X                   ; 6E52 a78816
b5_loc_6E55
        PULS   Y,PC                     ; 6E55 35a0

* Mission 2: remove enemy X when it is left behind. Section 0: X above $1120, that is beyond the end of the section. Section 1, once cam_y
* has reached $170: more than $10 below the picture. Runs into enemy_remove. Before the state routine ($BA46). Changes D, Y.
enemy_remove_mission2
        PSHS   U                        ; 6E57 3440
        TST    <section                 ; 6E59 0d37
        BEQ    b5_loc_6EC8              ; 6E5B 276b  section 0
        LDD    <cam_y                   ; 6E5D dc3f  rarely reached: section 1 of mission 2. Only from cam_y $0170 on
        CMPD   #$0170                   ; 6E5F 10830170
        BCS    b5_loc_6EC6              ; 6E63 2561
        LDD    <<8,X                    ; 6E65 ec08  height + depth = place in the picture
        ADDD   <<6,X                    ; 6E67 e306
        ADDD   #$0010                   ; 6E69 c30010
        CMPD   <cam_y                   ; 6E6C 10933f
        BCC    b5_loc_6EC6              ; 6E6F 2455  still in sight

* Remove enemy X and the item it carries, and correct all counters. Expects U on the stack (entered by a jump), returns for the caller.
enemy_remove
        CLR    ,X                       ; 6E71 6f84  rare, not executed: an enemy left behind in mission 2. Free the record, forget side and hit flags
        CLR    <$13,X                   ; 6E73 6f8813
        CLR    <$15,X                   ; 6E76 6f8815
        DEC    enemy_count              ; 6E79 7a09ef  one enemy less
        LDA    <$45,X                   ; 6E7C a68845  counted for the zone limit as well
        BEQ    b5_loc_6E84              ; 6E7F 2703
        DEC    enemy_flag45_n           ; 6E81 7a0ab5
b5_loc_6E84
        LDA    <$17,X                   ; 6E84 a68817
        BPL    b5_loc_6E91              ; 6E87 2a08  b7 of +$17 = boss of the mission: report his end
        LDA    stage_flags              ; 6E89 b609f2
        ORA    #$80                     ; 6E8C 8a80
        STA    stage_flags              ; 6E8E b709f2
b5_loc_6E91
        LDA    <$21,X                   ; 6E91 a68821  carries nothing
        BEQ    b5_loc_6EC6              ; 6E94 2730
        LDY    <$41,X                   ; 6E96 10ae8841  Y = item, it disappears
        LDD    #$0000                   ; 6E9A cc0000
        STA    ,Y                       ; 6E9D a7a4
        STA    <$21,X                   ; 6E9F a78821
        STA    <$16,Y                   ; 6EA2 a7a816  not carried
        STD    <$41,X                   ; 6EA5 ed8841  hand empty
        STD    <$1F,Y                   ; 6EA8 eda81f  no holder
        LDA    <$17,Y                   ; 6EAB a6a817
        CMPA   #$07                     ; 6EAE 8107  counted kinds are 0 and 3-6
        BCC    b5_loc_6EC6              ; 6EB0 2414
        LDU    #item_counter_index      ; 6EB2 ce734b
        LDA    A,U                      ; 6EB5 a6c6
        CMPA   #$FF                     ; 6EB7 81ff  kind without a counter
        BEQ    b5_loc_6EC6              ; 6EB9 270b
        LDU    #item_counter_ptrs       ; 6EBB ce7352
        LDU    A,U                      ; 6EBE eec6
        TST    ,U                       ; 6EC0 6dc4  never below 0
        BEQ    b5_loc_6EC6              ; 6EC2 2702
        DEC    ,U                       ; 6EC4 6ac4
b5_loc_6EC6
        PULS   U,PC                     ; 6EC6 35c0
b5_loc_6EC8
        LDD    #$1120                   ; 6EC8 cc1120  section 0: beyond X $1120
        CMPD   <<4,X                    ; 6ECB 10a304
        BCC    b5_loc_6EC6              ; 6ECE 24f6
        JMP    enemy_remove             ; 6ED0 7e6e71  rare, not executed: yes, remove
