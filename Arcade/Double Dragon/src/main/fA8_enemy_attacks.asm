* fA8_enemy_attacks - starts at $A8DB

* States 7 and 8 of the enemies: run attack +$1E after its wind-up time. In: X enemy. The attack routines get X only
* (Y = attack table, C clear) and end with state 0 by themselves.
enemy_state_attack
        LDA    <$1B,X                   ; A8DB a6881b  b7 = attack has begun
        BMI    loc_A8ED                 ; A8DE 2b0d
        LDA    <$3E,X                   ; A8E0 a6883e  b7 of +$3E = wind-up time already loaded
        BMI    loc_A8E8                 ; A8E3 2b03
        JSR    far_attack_prepare       ; A8E5 bdfaee  load the wind-up time +$3F by type, mission and attack
loc_A8E8
        JSR    b5_attack_wait           ; A8E8 bdb806  C set = wind-up over; C clear = wait, or the target walked away and the state is 0 now
        BCC    loc_A907                 ; A8EB 241a  not yet
loc_A8ED
        LDA    <<1,X                    ; A8ED a601
        CMPA   #$22                     ; A8EF 8122  types $22 and $23 use the rows of $0B and $0C
        BCS    loc_A8F5                 ; A8F1 2502
        SUBA   #$17                     ; A8F3 8017
loc_A8F5
        SUBA   #$02                     ; A8F5 8002  the first enemy type is 2
        LSLA                            ; A8F7 48
        LDY    #enemy_attack_types      ; A8F8 108ea908  table of the type, then entry by attack number
        LDY    A,Y                      ; A8FC 10aea6
        LDA    <$1E,X                   ; A8FF a6881e
        ANDA   #$7F                     ; A902 847f
        LSLA                            ; A904 48  word index; also leaves C clear, see $AC1D
        JMP    [A,Y]                    ; A905 6eb6
loc_A907
        RTS                             ; A907 39

* Attack tables by type 2-$0A, then $22 and $23. The numbers are chosen by b5:4257 (tables b5:4513-$4DB2) and a few direct writers
enemy_attack_types
        FDB    enemy_attacks_type2      ; A908  type 2, last boss (machine gun)
        FDB    enemy_attacks_type3      ; A90A  type 3, boss of mission 2
        FDB    enemy_attacks_type4      ; A90C  type 4, the big ones up to 7
        FDB    enemy_attacks_type5      ; A90E
        FDB    enemy_attacks_type6      ; A910
        FDB    enemy_attacks_type7      ; A912  type 7, boss of mission 1
        FDB    enemy_attacks_type8      ; A914
        FDB    enemy_attacks_type9      ; A916
        FDB    enemy_attacks_type10     ; A918  type $0A, only made by direct writers
        FDB    enemy_attacks_type8      ; A91A  type $22
        FDB    enemy_attacks_type9      ; A91C  type $23
enemy_attacks_type2
        FDB    enemy_t2_attack0         ; A91E  0 pictures $21-$24
        FDB    enemy_t2_attack1         ; A920  1 the same backwards
        FDB    enemy_t2_attack2         ; A922  2 with a turn
        FDB    enemy_t2_attack3         ; A924  3 answer to the player's attack 8 (b5:43C3)
        FDB    enemy_t2_attack4         ; A926  4 shot

* Type 3 has the attacks of the players ($93FB) without the last two; 0, 2, 3, $0A and $0B are routines for enemies, $11-$13 are shifted
enemy_attacks_type3
        FDB    enemy_attack_punch       ; A928  0 punch
        FDB    attack_strike_1e         ; A92A
        FDB    enemy_attack_jump        ; A92C  2 jump
        FDB    enemy_attack_jump_kick   ; A92E  3 jump kick
        FDB    attack_strike_1c         ; A930
        FDB    attack_strike_36         ; A932
        FDB    attack_strike_36         ; A934
        FDB    attack_strike_turn       ; A936
        FDB    attack_strike_1a         ; A938
        FDB    attack_kick_item         ; A93A
        FDB    enemy_attack_grab_front  ; A93C  $0A grab from the front, target must be dazed
        FDB    enemy_attack_grab_behind ; A93E  $0B grab from behind
        FDB    attack_hurl_item         ; A940
        FDB    attack_throw_item        ; A942
        FDB    attack_swing_weapon      ; A944
        FDB    attack_strike_2c         ; A946
        FDB    attack_strike_1a         ; A948
        FDB    attack_hold_throw        ; A94A  $11 throw out of the hold
        FDB    attack_hold_hit          ; A94C  $12 blow in the hold
        FDB    attack_jump_turn         ; A94E  $13 turning jump kick
enemy_attacks_type4
        FDB    enemy_attack_punch       ; A950  0 punch
        FDB    enemy_attack_throw       ; A952  1 grab and throw
        FDB    enemy_big_attack2        ; A954  2
        FDB    attack_hurl_item         ; A956  3 throw a heavy item
enemy_attacks_type5
        FDB    enemy_attack_punch       ; A958
        FDB    enemy_attack_throw       ; A95A
        FDB    enemy_big_attack2        ; A95C
        FDB    attack_hurl_item         ; A95E
enemy_attacks_type6
        FDB    enemy_attack_punch       ; A960
        FDB    enemy_attack_throw       ; A962
        FDB    enemy_big_attack2        ; A964  2
        FDB    enemy_big_attack3        ; A966  3
        FDB    attack_hurl_item         ; A968  4 throw a heavy item
enemy_attacks_type7
        FDB    enemy_attack_punch       ; A96A
        FDB    enemy_attack_throw       ; A96C
        FDB    enemy_big_attack2        ; A96E
        FDB    enemy_big_attack3        ; A970
        FDB    attack_hurl_item         ; A972
enemy_attacks_type8
        FDB    enemy_attack_punch       ; A974  0 punch
        FDB    enemy_attack_jump_kick   ; A976  1 jump kick
        FDB    attack_swing_weapon      ; A978  2 swing a weapon
        FDB    attack_throw_item        ; A97A  3 throw an item
        FDB    enemy_t8_attack4         ; A97C  4 on a dazed player
        FDB    enemy_attack_grab_behind ; A97E  5 grab from behind
enemy_attacks_type9
        FDB    enemy_attack_punch       ; A980  0 punch
        FDB    attack_swing_weapon      ; A982  1 swing a weapon
        FDB    attack_throw_item        ; A984  2 throw an item
        FDB    attack_hurl_item         ; A986  3 throw a heavy item
        FDB    enemy_attack_grab_behind ; A988  4 grab from behind
        FDB    enemy_attack_jump_kick   ; A98A  5 jump kick

* Attacks 1-3 are the one with the item of kind $0E; the plan tables of this type only contain 0
enemy_attacks_type10
        FDB    enemy_attack_punch       ; A98C
        FDB    obj_attack_item_7        ; A98E
        FDB    obj_attack_item_7        ; A990
        FDB    obj_attack_item_7        ; A992
        FDB    attack_strike_1c         ; A994

* Attack 0 of all types but 2: punch, left and right hand in turn; is repeated while the player is still reeling from it.
* In: X enemy, +$18 step, +$19 timer. +$2F counts the repeats of types 8 and $22.
enemy_attack_punch
        PSHS   U                        ; A996 3440
        LDU    #enemy_punch_time_ptrs   ; A998 ceaa75
        LDA    <mission                 ; A99B 9636  speed by mission
        LSLA                            ; A99D 48
        LDU    A,U                      ; A99E eec6  U = frames per picture by type
        LDA    <$1B,X                   ; A9A0 a6881b
        BMI    loc_A9CB                 ; A9A3 2b26  started already
        JSR    state_begin              ; A9A5 bda504
        LDB    <$15,X                   ; A9A8 e68815  b2 of +$15 = which hand
        EORB   #$04                     ; A9AB c804  b2 of +$15 = other hand
        STB    <$15,X                   ; A9AD e78815
        LDA    #$12                     ; A9B0 8612
        BITB   #$04                     ; A9B2 c504  first picture of this hand: $12 or $14
        BEQ    loc_A9B8                 ; A9B4 2702
        LDA    #$14                     ; A9B6 8614  $14 = first picture of the other hand
loc_A9B8
        ORA    <<3,X                    ; A9B8 aa03
        STA    <<2,X                    ; A9BA a702
        LDA    <<1,X                    ; A9BC a601  types $22 and $23 use the rows of $0B and $0C
        CMPA   #$22                     ; A9BE 8122
        BCS    loc_A9C4                 ; A9C0 2502
        SUBA   #$17                     ; A9C2 8017
loc_A9C4
        SUBA   #$02                     ; A9C4 8002  first enemy type is 2
        LDA    A,U                      ; A9C6 a6c6
        STA    <$19,X                   ; A9C8 a78819  frames of the first picture
loc_A9CB
        LDA    <$18,X                   ; A9CB a68818  steps 0 and 1 = pictures, step 2 = decide
        CMPA   #$02                     ; A9CE 8102  2 and more: the blow is done
        BCC    loc_AA09                 ; A9D0 2437
        DEC    <$19,X                   ; A9D2 6a8819  picture still running
        BNE    loc_AA07                 ; A9D5 2630
        INC    <$18,X                   ; A9D7 6c8818  next picture
        LDA    <$18,X                   ; A9DA a68818  next picture number
        LDY    #enemy_punch_pose_tbl    ; A9DD 108eaa6f
        LDB    <$15,X                   ; A9E1 e68815
        BITB   #$04                     ; A9E4 c504  other hand: second half of the table
        BEQ    loc_A9EA                 ; A9E6 2702
        ADDA   #$03                     ; A9E8 8b03
loc_A9EA
        LDB    A,Y                      ; A9EA e6a6  picture with mirror bit
        ORB    <<3,X                    ; A9EC ea03  +3 = mirror bit
        STB    <<2,X                    ; A9EE e702
        LDA    <<1,X                    ; A9F0 a601  row by type as above
        CMPA   #$22                     ; A9F2 8122
        BCS    loc_A9F8                 ; A9F4 2502
        SUBA   #$17                     ; A9F6 8017
loc_A9F8
        SUBA   #$02                     ; A9F8 8002
        LDA    A,U                      ; A9FA a6c6  frames of this picture
        STA    <$19,X                   ; A9FC a78819
        LDA    <$17,X                   ; A9FF a68817
        BMI    loc_AA07                 ; AA02 2b03  b7 of +$17 = boss, all others are one frame slower
        INC    <$19,X                   ; AA04 6c8819
loc_AA07
        PULS   U,PC                     ; AA07 35c0
loc_AA09
        CMPA   #$02                     ; AA09 8102  step 2: load 3 frames, then step 3 waits in them for the result
        BNE    loc_AA15                 ; AA0B 2608
        INC    <$18,X                   ; AA0D 6c8818
        LDA    #$03                     ; AA10 8603  3 frames
        STA    <$19,X                   ; AA12 a78819
loc_AA15
        DEC    <$19,X                   ; AA15 6a8819  time over: nothing hit, state 0
        BEQ    loc_AA65                 ; AA18 274b
        LDA    <$25,X                   ; AA1A a68825  +$25 = hits taken by the enemy himself: stays in this state until the timer ends when he has taken 4
        CMPA   #$04                     ; AA1D 8104
        BCC    loc_AA6D                 ; AA1F 244c
        LDY    #player1                 ; AA21 108e03a2  Y = target player
        LDB    <$14,X                   ; AA25 e68814  b6 of +$14 = the target is player 2
        BITB   #$40                     ; AA28 c540
        BEQ    loc_AA2F                 ; AA2A 2703
        LEAY   <$5E,Y                   ; AA2C 31a85e  size of a player record
loc_AA2F
        LDA    <$1B,Y                   ; AA2F a6a81b
        ANDA   #$3F                     ; AA32 843f  state of the target
        CMPA   #$02                     ; AA34 8102  must be reeling (2), dazed (3) or held ($0A)
        BEQ    loc_AA40                 ; AA36 2708
        CMPA   #$03                     ; AA38 8103
        BEQ    loc_AA40                 ; AA3A 2704
        CMPA   #$0A                     ; AA3C 810a
        BNE    loc_AA6D                 ; AA3E 262d  anything else: the blow had no lasting effect, wait
loc_AA40
        CMPX   <$2A,Y                   ; AA40 aca82a  and this enemy must be his last attacker (+$2A)
        BNE    loc_AA6D                 ; AA43 2628  somebody else hit him
        LDA    <<1,X                    ; AA45 a601  types 8 and $22 count the repeats, the third becomes attack 4
        CMPA   #$08                     ; AA47 8108
        BEQ    loc_AA4F                 ; AA49 2704
        CMPA   #$22                     ; AA4B 8122
        BNE    loc_AA61                 ; AA4D 2612
loc_AA4F
        INC    <$2F,X                   ; AA4F 6c882f  repeats so far
        LDA    <$2F,X                   ; AA52 a6882f
        CMPA   #$03                     ; AA55 8103
        BCS    loc_AA61                 ; AA57 2508
        LDA    #$04                     ; AA59 8604  rare: a series normally ends before, one repeat adds two hits to +$25 of the player and he falls at 5
        STA    <$1E,X                   ; AA5B a7881e
        CLR    <$2F,X                   ; AA5E 6f882f
loc_AA61
        LDA    #$07                     ; AA61 8607  state 7 without b7: the attack starts again with the other hand
        BRA    loc_AA6A                 ; AA63 2005
loc_AA65
        CLR    <$2F,X                   ; AA65 6f882f  end: no repeat, state 0
        LDA    #$00                     ; AA68 8600
loc_AA6A
        STA    <$1B,X                   ; AA6A a7881b
loc_AA6D
        PULS   U,PC                     ; AA6D 35c0

* picture by step, one row per hand; the last one of the second row is $11
enemy_punch_pose_tbl
        FCB    $12,$13,$14              ; AA6F
        FCB    $15,$16,$11              ; AA72

* pointers to frames per picture, by mission
enemy_punch_time_ptrs
        FDB    enemy_punch_time_m1      ; AA75
        FDB    enemy_punch_time_m2      ; AA77
        FDB    enemy_punch_time_m3      ; AA79
        FDB    enemy_punch_time_m4      ; AA7B

* frames per picture by type 2-$0A, $22, $23, mission 1
enemy_punch_time_m1
        FCB    $02,$02,$02,$02,$02,$02,$04,$03,$04,$04,$03 ; AA7D
enemy_punch_time_m2
        FCB    $02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; AA88  mission 2
enemy_punch_time_m3
        FCB    $02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; AA93  mission 3
enemy_punch_time_m4
        FCB    $02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; AA9E  mission 4, all equal but for types 8, $0A and $22 in mission 1

* dead code: LDA #$00 / STA $1B,X / RTS
        FCB    $86,$00,$A7,$88,$1B,$39  ; AAA9

* Type 2 attack 0: pictures $21-$24, 3 frames each, stub for b5:75A7. Types 2 attacks are only seen at the end of mission 4
enemy_t2_attack0
        JSR    bank5_or                 ; AAAF bdfc82
        JSR    v_type2_attack_0         ; AAB2 bd40db  vector to b5:75A7
        JSR    bank0_select             ; AAB5 bdfc8f
        RTS                             ; AAB8 39

* Type 2 attack 1: the same pictures backwards, stub for b5:75EA
enemy_t2_attack1
        JSR    bank5_or                 ; AAB9 bdfc82
        JSR    v_type2_attack_1         ; AABC bd40de  vector to b5:75EA
        JSR    bank0_select             ; AABF bdfc8f
        RTS                             ; AAC2 39

* Type 2 attack 2: turns round first, pictures $27, $28, stub for b5:762D
enemy_t2_attack2
        JSR    bank5_or                 ; AAC3 bdfc82
        JSR    v_type2_attack_2         ; AAC6 bd40d8  vector to b5:762D
        JSR    bank0_select             ; AAC9 bdfc8f
        RTS                             ; AACC 39

* Grab the player from behind: attack $0B of type 3, 5 of types 8 and $22, 4 of types 9 and $23. Walks closer until 20 pixels away.
* In: X enemy, distances +$3A to +$3D. Out: enemy to state 9, player to state $0A, linked through +$2D; or state 0 = given up.
enemy_attack_grab_behind
        PSHS   U                        ; AACD 3440
        LDU    #player1                 ; AACF ce03a2  U = target
        LDA    <$14,X                   ; AAD2 a68814  b6 of +$14 = the target is player 2
        BITA   #$40                     ; AAD5 8540
        BEQ    loc_AADC                 ; AAD7 2703
        LEAU   <$5E,U                   ; AAD9 33c85e
loc_AADC
        LDA    <$1B,X                   ; AADC a6881b  first frame
        BMI    loc_AAE4                 ; AADF 2b03  not the first frame
        JSR    state_begin              ; AAE1 bda504
loc_AAE4
        LDA    <$3B,X                   ; AAE4 a6883b  +$3B = depth distance to player 1, +$3D to player 2
        LDB    <$14,X                   ; AAE7 e68814
        BITB   #$40                     ; AAEA c540
        BEQ    loc_AAF1                 ; AAEC 2703
        LDA    <$3D,X                   ; AAEE a6883d
loc_AAF1
        CMPA   #$04                     ; AAF1 8104  4 pixels and more: give up
        BCC    loc_AB6F                 ; AAF3 247a
        LDA    <$15,U                   ; AAF5 a6c815  b6 = player in the air: give up
        BITA   #$40                     ; AAF8 8540
        BNE    loc_AB6F                 ; AAFA 2673  in the air
        LDY    #enemy_grab_behind_ok_tbl ; AAFC 108eab76
        LDA    <$1B,U                   ; AB00 a6c81b  states of the player that allow it
        ANDA   #$7F                     ; AB03 847f
        CMPA   #$0B                     ; AB05 810b  only the states 0-$0A are in the table
        BCC    loc_AB6F                 ; AB07 2466
        LDA    A,Y                      ; AB09 a6a6
        BNE    loc_AB6F                 ; AB0B 2662  wrong state
        LDD    <<8,X                    ; AB0D ec08  +8 = height, must be equal
        CMPD   <<8,U                    ; AB0F 10a348
        BNE    loc_AB6F                 ; AB12 265b
        JSR    far_heading_to_target_x  ; AB14 bdfa60  heading towards the player
        JSR    far_target_faces_enemy   ; AB17 bdfc00  Z set = the player looks at this enemy: no grab from behind
        BEQ    loc_AB6F                 ; AB1A 2753  he looks at the enemy
        JSR    far_ai_walk              ; AB1C bdfad0  walk closer
        LDA    <$3A,X                   ; AB1F a6883a  +$3A = X distance to player 1, +$3C to player 2
        LDB    <$14,X                   ; AB22 e68814
        BITB   #$40                     ; AB25 c540
        BEQ    loc_AB2C                 ; AB27 2703
        LDA    <$3C,X                   ; AB29 a6883c
loc_AB2C
        CMPA   #$14                     ; AB2C 8114  20 pixels and more: walk on, try again in the next frame
        BCC    loc_AB6D                 ; AB2E 243d  still too far
        LDA    <$1B,U                   ; AB30 a6c81b  the player may be holding somebody; states 6 and 8 cannot get here (refused by the table)
        ANDA   #$7F                     ; AB33 847f
        CMPA   #$06                     ; AB35 8106
        BEQ    loc_AB41                 ; AB37 2708
        CMPA   #$08                     ; AB39 8108
        BEQ    loc_AB41                 ; AB3B 2704
        CMPA   #$09                     ; AB3D 8109  9 = he holds an enemy from behind
        BNE    loc_AB57                 ; AB3F 2616
loc_AB41
        LDY    <$2D,U                   ; AB41 10aec82d  not seen in play: Y = the held one, he is set free
        LDA    <$1B,Y                   ; AB45 a6a81b
        ANDA   #$7F                     ; AB48 847f
        CMPA   #$0C                     ; AB4A 810c  only if he is really held (state $0C or $0A)
        BEQ    loc_AB52                 ; AB4C 2704
        CMPA   #$0A                     ; AB4E 810a
        BNE    loc_AB57                 ; AB50 2605
loc_AB52
        LDA    #$00                     ; AB52 8600  back to state 0
        STA    <$1B,Y                   ; AB54 a7a81b
loc_AB57
        LDA    #$0A                     ; AB57 860a  player: held from behind
        STA    <$1B,U                   ; AB59 a7c81b
        LDA    #$09                     ; AB5C 8609  enemy: holder
        STA    <$1B,X                   ; AB5E a7881b
        STX    <$2D,U                   ; AB61 afc82d  the two objects point to each other
        STU    <$2D,X                   ; AB64 ef882d  +$2D = partner
        CLR    <$2F,X                   ; AB67 6f882f  grapple phase 0
        CLR    <$25,X                   ; AB6A 6f8825  forget the hits taken
loc_AB6D
        PULS   U,PC                     ; AB6D 35c0
loc_AB6F
        LDA    #$00                     ; AB6F 8600  give up
        STA    <$1B,X                   ; AB71 a7881b
        PULS   U,PC                     ; AB74 35c0

* by state of the player: 0 = can be grabbed: 0, 2 reeling, 3 dazed, 9 holding somebody
enemy_grab_behind_ok_tbl
        FCB    $00,$FF,$00,$00,$FF,$FF,$FF,$FF,$FF,$00,$FF ; AB76

* Type 2 attack 3: pictures $25, $26 (guard against a kick, see $A8C6), stub for b5:7672. Seen with enemies forced to type 2 only
enemy_t2_attack3
        JSR    bank5_or                 ; AB81 bdfc82
        JSR    v_type2_attack_3         ; AB84 bd40d5  vector to b5:7672
        JSR    bank0_select             ; AB87 bdfc8f
        RTS                             ; AB8A 39

* Grab the player from the front: attack $0A of type 3, planned only against a dazed player (row 5 of b5:4609). In: X enemy.
* Out: enemy to state 6, player to state $0C (hidden, drawn with the enemy); or state 0 = given up.
enemy_attack_grab_front
        PSHS   U                        ; AB8B 3440  in the long runs it always gave up at $ABD1 or before: the player is dazed for 13 frames only; the grab itself was seen when forced
        LDU    #player1                 ; AB8D ce03a2  U = target
        LDA    <$14,X                   ; AB90 a68814
        BITA   #$40                     ; AB93 8540
        BEQ    loc_AB9A                 ; AB95 2703
        LEAU   <$5E,U                   ; AB97 33c85e
loc_AB9A
        LDA    <$1B,X                   ; AB9A a6881b  first frame
        BMI    loc_ABA2                 ; AB9D 2b03
        JSR    state_begin              ; AB9F bda504
loc_ABA2
        LDA    <$3B,X                   ; ABA2 a6883b  depth distance to the target, +$3B or +$3D
        LDB    <$14,X                   ; ABA5 e68814
        BITB   #$40                     ; ABA8 c540
        BEQ    loc_ABAF                 ; ABAA 2703
        LDA    <$3D,X                   ; ABAC a6883d
loc_ABAF
        CMPA   #$04                     ; ABAF 8104  4 pixels and more: give up
        BCC    loc_AC07                 ; ABB1 2454
        LDA    <$15,U                   ; ABB3 a6c815  b6 = player in the air: give up
        BITA   #$40                     ; ABB6 8540
        BNE    loc_AC07                 ; ABB8 264d
        LDY    #enemy_grab_front_ok_tbl ; ABBA 108eac0e
        LDA    <$1B,U                   ; ABBE a6c81b  states 0, 1 and 3 only
        ANDA   #$7F                     ; ABC1 847f
        CMPA   #$04                     ; ABC3 8104
        BCC    loc_AC07                 ; ABC5 2440
        LDA    A,Y                      ; ABC7 a6a6
        BNE    loc_AC07                 ; ABC9 263c  reeling: not now
        JSR    far_heading_to_target_x  ; ABCB bdfa60  turn the walking direction to the player
        JSR    far_target_faces_enemy   ; ABCE bdfc00  Z clear = the player looks away: give up
        BNE    loc_AC07                 ; ABD1 2634
        LDD    <<4,X                    ; ABD3 ec04  X distance
        SUBD   <<4,U                    ; ABD5 a344
        BPL    loc_ABE4                 ; ABD7 2a0b
        PSHS   B,A                      ; ABD9 3406  absolute value
        LDD    #$0000                   ; ABDB cc0000
        SUBD   ,S                       ; ABDE a3e4
        STD    ,S                       ; ABE0 ede4
        PULS   A,B                      ; ABE2 3506
loc_ABE4
        CMPD   #$0020                   ; ABE4 10830020  32 pixels and more: walk closer
        BCC    loc_AC02                 ; ABE8 2418
        CMPD   #$0010                   ; ABEA 10830010  below 16: too close, give up
        BCS    loc_AC07                 ; ABEE 2517
        LDA    #$06                     ; ABF0 8606  enemy: state 6 = holds
        STA    <$1B,X                   ; ABF2 a7881b
        STU    <$2D,X                   ; ABF5 ef882d  link both
        LDA    #$0C                     ; ABF8 860c  $0C = invisible half of the pair
        STA    <$1B,U                   ; ABFA a7c81b
        STX    <$2D,U                   ; ABFD afc82d
        BRA    loc_AC05                 ; AC00 2003
loc_AC02
        JSR    far_ai_walk              ; AC02 bdfad0  one step towards the player, state stays 7
loc_AC05
        PULS   U,PC                     ; AC05 35c0
loc_AC07
        LDA    #$00                     ; AC07 8600  give up: state 0
        STA    <$1B,X                   ; AC09 a7881b
        PULS   U,PC                     ; AC0C 35c0

* by state of the player 0-3: 0 = can be grabbed; reeling (2) cannot
enemy_grab_front_ok_tbl
        FCB    $00,$00,$FF,$00          ; AC0E

* Type 3 attack 2: jump forwards. Not chosen in play: attack 2 is only in the plan table of mission 1 (b5:4609), where no type 3 appears.
* When forced, the test at the start ends it at once (state 0) unless an item of kind 0-$0E is touched. In: X enemy. All registers kept.
enemy_attack_jump
        PSHS   U,Y,X,DP,B,A             ; AC12 347e
        LDY    #enemy_jump_anim_tbl     ; AC14 108eacb7  pairs pose, frames
        LDA    <$1B,X                   ; AC18 a6881b  jump has started
        BMI    loc_AC5C                 ; AC1B 2b3f
        JSR    b5_item0f_hit            ; AC1D bdb7e3  b5:68A2 leaves C as the CMPA #$0F at b5:68AE had it when an item is touched, else C is still 0 from the LSLA at $A904
        BCS    loc_AC2A                 ; AC20 2508  touched
        LDA    #$00                     ; AC22 8600  no jump: state 0. A bullet (kind $0F) comes here too, its hit reaction is lost
        STA    <$1B,X                   ; AC24 a7881b
        JMP    loc_ACB5                 ; AC27 7eacb5
loc_AC2A
        JSR    state_begin              ; AC2A bda504
        LDA    #$08                     ; AC2D 8608  speed preset 8: 2 pixels forwards, 10 up, gravity 0.8
        JSR    far_ballistic_start_fed1 ; AC2F bdfed1
        LDA    ,X                       ; AC32 a684  +0, low nibble = movement mode
        ANDA   #$F0                     ; AC34 84f0  movement mode 2: X and height speed with gravity
        ORA    #$02                     ; AC36 8a02
        STA    ,X                       ; AC38 a784
        LDA    ,Y+                      ; AC3A a6a0  first picture with mirror bit
        ORA    <<3,X                    ; AC3C aa03
        STA    <<2,X                    ; AC3E a702
        LDA    ,Y                       ; AC40 a6a4  8 frames
        STA    <$19,X                   ; AC42 a78819
        LDA    <$15,X                   ; AC45 a68815  b6 of +$15 = in the air
        ORA    #$40                     ; AC48 8a40
        STA    <$15,X                   ; AC4A a78815
        LDA    <$13,X                   ; AC4D a68813  b6 of +$13 = stands on something of surface $0A-$0C, off during the jump
        ANDA   #$BF                     ; AC50 84bf
        STA    <$13,X                   ; AC52 a78813
        TST    <<3,X                    ; AC55 6d03
        BPL    loc_AC5C                 ; AC57 2a03
        JSR    far_speed_x_negate_fec2  ; AC59 bdfec2  presets are for facing right, negate the X speed for the left
loc_AC5C
        DEC    <$19,X                   ; AC5C 6a8819  picture still running
        BNE    loc_AC79                 ; AC5F 2618
        LDA    <$18,X                   ; AC61 a68818
        CMPA   #$02                     ; AC64 8102  the third and later pictures are the same, step stays at 2
        BCC    loc_AC6C                 ; AC66 2404
        INCA                            ; AC68 4c  next picture
        STA    <$18,X                   ; AC69 a78818
loc_AC6C
        LSLA                            ; AC6C 48  pairs: pose
        LDB    A,Y                      ; AC6D e6a6
        ORB    <<3,X                    ; AC6F ea03
        STB    <<2,X                    ; AC71 e702
        INCA                            ; AC73 4c  and frames
        LDB    A,Y                      ; AC74 e6a6
        STB    <$19,X                   ; AC76 e78819
loc_AC79
        JSR    far_obj_move_collide     ; AC79 bdfa24  move, correct by the map, store the corrected position
        JSR    far_obj_move_commit      ; AC7C bdfa2e
        LDA    col_floor                ; AC7F b60b4d  b7-b4 = stands on normal floor
        ANDA   #$F0                     ; AC82 84f0
        BNE    loc_ACA0                 ; AC84 261a
        LDA    col_floor2               ; AC86 b60b4c  b7-b4 = stands on surface 8-$0C
        ANDA   #$F0                     ; AC89 84f0
        BEQ    loc_ACB5                 ; AC8B 2728
        LDA    col_surface              ; AC8D b60b4a  surfaces $0A-$0C (map boxes that stand on the ground): note it in b6 of +$13
        CMPA   #$0A                     ; AC90 810a
        BCS    loc_ACA0                 ; AC92 250c
        CMPA   #$0D                     ; AC94 810d
        BCC    loc_ACA0                 ; AC96 2408
        LDA    <$13,X                   ; AC98 a68813
        ORA    #$40                     ; AC9B 8a40
        STA    <$13,X                   ; AC9D a78813
loc_ACA0
        LDA    #$04                     ; ACA0 8604  landed: state 4 (crouch, then up)
        STA    <$1B,X                   ; ACA2 a7881b
        LDA    ,X                       ; ACA5 a684  movement mode 1 = direction and speed
        ANDA   #$F0                     ; ACA7 84f0
        ORA    #$01                     ; ACA9 8a01  mode 1
        STA    ,X                       ; ACAB a784
        LDA    <$15,X                   ; ACAD a68815  b6 of +$15 off: on the ground
        ANDA   #$BF                     ; ACB0 84bf
        STA    <$15,X                   ; ACB2 a78815
loc_ACB5
        PULS   A,B,DP,X,Y,U,PC          ; ACB5 35fe

* picture, frames
enemy_jump_anim_tbl
        FCB    $17,$08                  ; ACB7
        FCB    $18,$08                  ; ACB9
        FCB    $18,$08                  ; ACBB
        FCB    $18,$08                  ; ACBD

* Jump kick: attack 3 of type 3, 1 of types 8 and $22, 5 of types 9 and $23. Same course as $AC12 without the item test, the X speed is
* limited to the distance of the target. In: X enemy. All registers kept.
enemy_attack_jump_kick
        PSHS   U,Y,X,DP,B,A             ; ACBF 347e
        LDY    #enemy_jump_kick_anim_tbl ; ACC1 108ead5a  pairs pose, frames
        LDA    <$1B,X                   ; ACC5 a6881b
        BMI    loc_ACFF                 ; ACC8 2b35
        JSR    state_begin              ; ACCA bda504
        LDA    #$09                     ; ACCD 8609  speed preset 9: 2 pixels forwards, 9 up, gravity 1.0
        JSR    far_ballistic_start_fed1 ; ACCF bdfed1  X speed $0200, height speed $0900, gravity $0100
        LDA    ,X                       ; ACD2 a684
        ANDA   #$F0                     ; ACD4 84f0  movement mode 2: X and height speed with gravity
        ORA    #$02                     ; ACD6 8a02
        STA    ,X                       ; ACD8 a784
        LDA    ,Y+                      ; ACDA a6a0  first picture with mirror bit
        ORA    <<3,X                    ; ACDC aa03
        STA    <<2,X                    ; ACDE a702
        LDA    ,Y                       ; ACE0 a6a4
        STA    <$19,X                   ; ACE2 a78819
        LDA    <$15,X                   ; ACE5 a68815  b6 of +$15 = in the air
        ORA    #$40                     ; ACE8 8a40
        STA    <$15,X                   ; ACEA a78815
        LDA    <$13,X                   ; ACED a68813  b6 of +$13 off: leaves the surface $0A-$0C
        ANDA   #$BF                     ; ACF0 84bf
        STA    <$13,X                   ; ACF2 a78813
        JSR    enemy_jump_limit_speed   ; ACF5 bdad62  shorten the jump when the target is near
        TST    <<3,X                    ; ACF8 6d03  facing left: negate the X speed
        BPL    loc_ACFF                 ; ACFA 2a03
        JSR    far_speed_x_negate_fec2  ; ACFC bdfec2
loc_ACFF
        DEC    <$19,X                   ; ACFF 6a8819  picture still running
        BNE    loc_AD1C                 ; AD02 2618
        LDA    <$18,X                   ; AD04 a68818
        CMPA   #$02                     ; AD07 8102  the last picture (kick) stays
        BCC    loc_AD0F                 ; AD09 2404
        INCA                            ; AD0B 4c
        STA    <$18,X                   ; AD0C a78818
loc_AD0F
        LSLA                            ; AD0F 48  pairs: pose
        LDB    A,Y                      ; AD10 e6a6
        ORB    <<3,X                    ; AD12 ea03
        STB    <<2,X                    ; AD14 e702
        INCA                            ; AD16 4c  and frames
        LDB    A,Y                      ; AD17 e6a6
        STB    <$19,X                   ; AD19 e78819
loc_AD1C
        JSR    far_obj_move_collide     ; AD1C bdfa24  move, correct by the map
        JSR    far_obj_move_commit      ; AD1F bdfa2e  take the corrected position
        LDA    col_floor                ; AD22 b60b4d  normal floor
        ANDA   #$F0                     ; AD25 84f0
        BNE    loc_AD43                 ; AD27 261a
        LDA    col_floor2               ; AD29 b60b4c  surface 8-$0C
        ANDA   #$F0                     ; AD2C 84f0
        BEQ    loc_AD58                 ; AD2E 2728
        LDA    col_surface              ; AD30 b60b4a  surface $0A-$0C as at $AC8D; not seen in play
        CMPA   #$0A                     ; AD33 810a
        BCS    loc_AD43                 ; AD35 250c
        CMPA   #$0D                     ; AD37 810d
        BCC    loc_AD43                 ; AD39 2408
        LDA    <$13,X                   ; AD3B a68813
        ORA    #$40                     ; AD3E 8a40
        STA    <$13,X                   ; AD40 a78813
loc_AD43
        LDA    #$04                     ; AD43 8604  landed: state 4
        STA    <$1B,X                   ; AD45 a7881b
        LDA    ,X                       ; AD48 a684  movement mode 1 = direction and speed
        ANDA   #$F0                     ; AD4A 84f0
        ORA    #$01                     ; AD4C 8a01
        STA    ,X                       ; AD4E a784
        LDA    <$15,X                   ; AD50 a68815  b6 of +$15 off: on the ground
        ANDA   #$BF                     ; AD53 84bf
        STA    <$15,X                   ; AD55 a78815
loc_AD58
        PULS   A,B,DP,X,Y,U,PC          ; AD58 35fe

* picture, frames: take-off, then the kick
enemy_jump_kick_anim_tbl
        FCB    $17,$02                  ; AD5A
        FCB    $18,$02                  ; AD5C
        FCB    $19,$08                  ; AD5E
        FCB    $19,$08                  ; AD60

* Limit the X speed +$0F of a jump so that it does not fly over the target. In: X enemy. Changes A, B.
* Distance below 8 pixels: straight up, below 16: half the speed
enemy_jump_limit_speed
        LDA    <$3A,X                   ; AD62 a6883a  X distance to player 1 at +$3A, to player 2 at +$3C
        LDB    <$14,X                   ; AD65 e68814
        BITB   #$40                     ; AD68 c540  b6 of +$14 = the target is player 2
        BEQ    loc_AD6F                 ; AD6A 2703
        LDA    <$3C,X                   ; AD6C a6883c
loc_AD6F
        CMPA   #$10                     ; AD6F 8110  far enough: full speed
        BCC    loc_AD84                 ; AD71 2411
        CMPA   #$08                     ; AD73 8108
        BCS    loc_AD7F                 ; AD75 2508
        LDD    <<$0F,X                  ; AD77 ec0f  half of it; the speed is still positive here
        LSRA                            ; AD79 44
        RORB                            ; AD7A 56
        STD    <<$0F,X                  ; AD7B ed0f
        BRA    loc_AD84                 ; AD7D 2005
loc_AD7F
        LDD    #$0000                   ; AD7F cc0000  straight up
        STD    <<$0F,X                  ; AD82 ed0f
loc_AD84
        RTS                             ; AD84 39

* Types 4-7 attack 1: lift the player (+$2D, already in state $0C since the start of the wind-up) and throw him behind, 4 pictures of
* 4 frames. In: X enemy. Out: player state 1 with reaction 7 and 4 energy points less, enemy state 0.
enemy_attack_throw
        LDY    #enemy_throw_anim_tbl    ; AD85 108eae0b
        LDA    <$1B,X                   ; AD89 a6881b
        BMI    loc_ADB8                 ; AD8C 2b2a
        JSR    state_begin              ; AD8E bda504
        LDA    ,Y+                      ; AD91 a6a0  first picture
        ORA    <<3,X                    ; AD93 aa03
        STA    <<2,X                    ; AD95 a702
        LDA    ,Y                       ; AD97 a6a4
        STA    <$19,X                   ; AD99 a78819
        LDA    #$98                     ; AD9C 8698  sound $98
        JSR    far_sound_play           ; AD9E bdfeb6
        LDY    <$2D,X                   ; ADA1 10ae882d  Y = player
        LDA    <$21,Y                   ; ADA5 a6a821  the player drops his item
        BEQ    loc_ADB8                 ; ADA8 270e
        PSHS   X                        ; ADAA 3410
        TFR    Y,X                      ; ADAC 1f21
        JSR    item_release             ; ADAE bd993f  item in Y
        LDA    #$01                     ; ADB1 8601  item state 1: flies off
        STA    <$1B,Y                   ; ADB3 a7a81b
        PULS   X                        ; ADB6 3510
loc_ADB8
        DEC    <$19,X                   ; ADB8 6a8819  picture still running
        BNE    loc_AE0A                 ; ADBB 264d
        INC    <$18,X                   ; ADBD 6c8818  next picture
        LDA    <$18,X                   ; ADC0 a68818
        CMPA   #$04                     ; ADC3 8104
        BCS    loc_ADCE                 ; ADC5 2507
        LDA    #$00                     ; ADC7 8600  after the fourth picture: state 0 (reached one step early, see $ADEC)
        STA    <$1B,X                   ; ADC9 a7881b
        BRA    loc_AE0A                 ; ADCC 203c
loc_ADCE
        LSLA                            ; ADCE 48  pairs: pose
        LDB    A,Y                      ; ADCF e6a6
        ORB    <<3,X                    ; ADD1 ea03
        STB    <<2,X                    ; ADD3 e702
        INCA                            ; ADD5 4c  and frames
        LDB    A,Y                      ; ADD6 e6a6
        STB    <$19,X                   ; ADD8 e78819
        LDA    <$18,X                   ; ADDB a68818
        CMPA   #$03                     ; ADDE 8103  fourth picture: let go
        BNE    loc_AE0A                 ; ADE0 2628
        LDD    #$0010                   ; ADE2 cc0010  player is put 16 pixels behind the enemy: +16 when he looks left (b7 of +3 set)
        TST    <<3,X                    ; ADE5 6d03
        BMI    loc_ADEC                 ; ADE7 2b03
        LDD    #$FFF0                   ; ADE9 ccfff0
loc_ADEC
        INC    <$18,X                   ; ADEC 6c8818  step 4, so the next timer end closes the attack
        LDY    <$2D,X                   ; ADEF 10ae882d
        ADDD   <<4,X                    ; ADF3 e304  X of the player
        STD    <<4,Y                    ; ADF5 ed24  +4 = X of the player
        LDA    #$01                     ; ADF7 8601  state 1 = knocked down
        STA    <$1B,Y                   ; ADF9 a7a81b
        LDA    #$07                     ; ADFC 8607  reaction 7 = thrown, 40 pixels up in two steps
        STA    <$22,Y                   ; ADFE a7a822
        LDA    #$04                     ; AE01 8604  4 energy points
        JSR    obj_damage_partner       ; AE03 bda524
        LDA    <<3,X                    ; AE06 a603  the player looks the same way as the enemy, so reaction 7 carries him on backwards
        STA    <<3,Y                    ; AE08 a723
loc_AE0A
        RTS                             ; AE0A 39

* picture, frames
enemy_throw_anim_tbl
        FCB    $34,$04                  ; AE0B
        FCB    $35,$04                  ; AE0D
        FCB    $36,$04                  ; AE0F
        FCB    $37,$04                  ; AE11

* Attack 4 of types 8 and $22, used on a dazed or held player: pictures $2C-$2E (3, 3, 8 frames), stub for b5:76B0. Not while carrying weapon 2
enemy_t8_attack4
        JSR    bank5_or                 ; AE13 bdfc82
        JSR    v_enemy_attack_2c        ; AE16 bd40e1  vector to b5:76B0
        JSR    bank0_select             ; AE19 bdfc8f
        RTS                             ; AE1C 39

* Attack with item code 7 (kind $0E), 4 pictures; for type $0A and for anybody who carries it ($9956). In: X object. Ends with state 0
obj_attack_item_7
        PSHS   U                        ; AE1D 3440
        LDU    #obj_attack_item_7_time_tbl ; AE1F ceae77  row of the mission, one byte
        LDA    <mission                 ; AE22 9636  frames per picture by mission
        LEAU   A,U                      ; AE24 33c6
        LDY    #obj_attack_item_7_pose_tbl ; AE26 108eae73  pose by step
        LDA    <$1B,X                   ; AE2A a6881b  b7 = running; the player's version with a turn enters here ($99D9)
        BMI    loc_AE49                 ; AE2D 2b1a
        JSR    state_begin              ; AE2F bda504
loc_AE32
        LDA    ,Y+                      ; AE32 a6a0
        ORA    <<3,X                    ; AE34 aa03  mirror bit
        STA    <<2,X                    ; AE36 a702
        LDA    ,U                       ; AE38 a6c4
        LDB    <<1,X                    ; AE3A e601
        CMPB   #$02                     ; AE3C c102  a player is one frame slower
        BCC    loc_AE41                 ; AE3E 2401
        INCA                            ; AE40 4c
loc_AE41
        STA    <$19,X                   ; AE41 a78819
        LDA    #$8D                     ; AE44 868d  sound $8D
        JSR    far_sound_play           ; AE46 bdfeb6
loc_AE49
        DEC    <$19,X                   ; AE49 6a8819  picture still running
        BNE    loc_AE71                 ; AE4C 2623
        INC    <$18,X                   ; AE4E 6c8818  next picture
        LDA    <$18,X                   ; AE51 a68818
        CMPA   #$04                     ; AE54 8104  4 pictures
        BCC    loc_AE6C                 ; AE56 2414
        LDB    A,Y                      ; AE58 e6a6  pose of this step
        ORB    <<3,X                    ; AE5A ea03
        STB    <<2,X                    ; AE5C e702
        LDB    ,U                       ; AE5E e6c4  frames as at the start
        LDA    <<1,X                    ; AE60 a601
        CMPA   #$02                     ; AE62 8102
        BCC    loc_AE67                 ; AE64 2401
        INCB                            ; AE66 5c  player: one more
loc_AE67
        STB    <$19,X                   ; AE67 e78819
        BRA    loc_AE71                 ; AE6A 2005
loc_AE6C
        LDA    #$00                     ; AE6C 8600  state 0
        STA    <$1B,X                   ; AE6E a7881b
loc_AE71
        PULS   U,PC                     ; AE71 35c0

* pose by step
obj_attack_item_7_pose_tbl
        FCB    $30,$31,$32,$33          ; AE73

* frames per picture by mission
obj_attack_item_7_time_tbl
        FCB    $02,$02,$02,$03          ; AE77

* Types 4-7 attack 2: pictures $43-$46, faster in later missions, stub for b5:76FC
enemy_big_attack2
        JSR    bank5_or                 ; AE7B bdfc82
        JSR    v_enemy_attack_43        ; AE7E bd40e4  vector to b5:76FC
        JSR    bank0_select             ; AE81 bdfc8f
        RTS                             ; AE84 39

* Types 6 and 7 attack 3: pictures $2C-$2E, times by mission. In: X enemy. Ends with state 0
enemy_big_attack3
        PSHS   U                        ; AE85 3440
        LDU    #enemy_big_attack3_time_tbl ; AE87 ceaece
        LDA    <mission                 ; AE8A 9636
        LSLA                            ; AE8C 48
        ADDA   <mission                 ; AE8D 9b36  3 bytes per mission
        LEAU   A,U                      ; AE8F 33c6
        LDY    #enemy_big_attack3_pose_tbl ; AE91 108eaecb  pose by step
        LDA    <$1B,X                   ; AE95 a6881b
        BMI    loc_AEA8                 ; AE98 2b0e
        JSR    state_begin              ; AE9A bda504
        LDA    ,Y+                      ; AE9D a6a0  first picture with mirror bit
        ORA    <<3,X                    ; AE9F aa03
        STA    <<2,X                    ; AEA1 a702
        LDA    ,U                       ; AEA3 a6c4  its frames
        STA    <$19,X                   ; AEA5 a78819
loc_AEA8
        DEC    <$19,X                   ; AEA8 6a8819  picture still running
        BNE    loc_AEC9                 ; AEAB 261c
        INC    <$18,X                   ; AEAD 6c8818  next picture
        LDA    <$18,X                   ; AEB0 a68818
        CMPA   #$03                     ; AEB3 8103  3 pictures
        BCC    loc_AEC4                 ; AEB5 240d
        LDB    A,Y                      ; AEB7 e6a6  pose of this step
        ORB    <<3,X                    ; AEB9 ea03
        STB    <<2,X                    ; AEBB e702
        LDB    A,U                      ; AEBD e6c6  frames of this step
        STB    <$19,X                   ; AEBF e78819
        BRA    loc_AEC9                 ; AEC2 2005
loc_AEC4
        LDA    #$00                     ; AEC4 8600  state 0
        STA    <$1B,X                   ; AEC6 a7881b
loc_AEC9
        PULS   U,PC                     ; AEC9 35c0

* pose by step
enemy_big_attack3_pose_tbl
        FCB    $2C,$2D,$2E              ; AECB

* frames per picture, one row per mission
enemy_big_attack3_time_tbl
        FCB    $04,$04,$06              ; AECE
        FCB    $03,$03,$05              ; AED1
        FCB    $02,$02,$04              ; AED4
        FCB    $02,$02,$04              ; AED7

* Type 2 attack 4: turns to the player and shoots, repeats while he is in line (chosen at b5:6ABD), stub for b5:7755
enemy_t2_attack4
        JSR    bank5_or                 ; AEDA bdfc82
        JSR    v_type2_attack_shoot     ; AEDD bd40d2  vector to b5:7755
        JSR    bank0_select             ; AEE0 bdfc8f
        RTS                             ; AEE3 39
