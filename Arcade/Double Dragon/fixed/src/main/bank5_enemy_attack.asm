* bank5_enemy_attack - starts at $4100

* Column of the move tables for enemy X. In: X = enemy, RAM mission 0-3. Out: A = table set 0-2 for b5:4257; B kept, Y lost.
* The tables hold eight equal bytes per mission, so the result is simply the mission number, limited to 2: missions 2 and 3 share a set.
enemy_attack_set
        LDA    <<1,X                    ; 4100 a601  enemy type, 2-$0A and $22, $23
        CMPA   #$22                     ; 4102 8122  types $22 and $23 are variants of 8 and 9
        BCS    b5_loc_4108              ; 4104 2502  below $22: number as it is
        SUBA   #$17                     ; 4106 8017  $22 -> $0B, $23 -> $0C
b5_loc_4108
        SUBA   #$02                     ; 4108 8002  the first enemy type is 2
        LSLA                            ; 410A 48  pointers are 2 bytes
        LDY    #attack_set_tbl          ; 410B 108e4121
        LDY    A,Y                      ; 410F 10aea6  table of the type
        LDA    <mission                 ; 4112 9636  8 bytes per mission
        LSLA                            ; 4114 48
        LSLA                            ; 4115 48
        LSLA                            ; 4116 48
        LEAY   A,Y                      ; 4117 31a6  row of the mission
        JSR    random_b5                ; 4119 bd4db3  random number 0-7 ...
        ANDA   #$07                     ; 411C 8407  ... = column; without effect, all 8 are equal
        LDA    A,Y                      ; 411E a6a6  set 0-2
        RTS                             ; 4120 39

* By enemy type - 2 ($22 = 9, $23 = 10): 4 missions x 8 random columns -> table set. Types $22 and $23 use the tables of 8 and 9.
attack_set_tbl
        FDB    attack_set_type2         ; 4121  type 2
        FDB    attack_set_type3         ; 4123  type 3
        FDB    attack_set_type4         ; 4125  type 4
        FDB    attack_set_type5         ; 4127  type 5
        FDB    attack_set_type6         ; 4129  type 6
        FDB    attack_set_type7         ; 412B  type 7
        FDB    attack_set_type8         ; 412D  type 8
        FDB    attack_set_type9         ; 412F  type 9
        FDB    attack_set_type10        ; 4131  type $0A
        FDB    attack_set_type8         ; 4133  type $22
        FDB    attack_set_type9         ; 4135  type $23

* 4 missions x 8 random columns
attack_set_type2
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 4137
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 413F
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 4147
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 414F
attack_set_type3
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 4157
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 415F
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 4167
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 416F
attack_set_type4
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 4177
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 417F
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 4187
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 418F
attack_set_type5
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 4197
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 419F
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 41A7
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 41AF
attack_set_type6
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 41B7
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 41BF
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 41C7
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 41CF
attack_set_type7
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 41D7
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 41DF
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 41E7
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 41EF
attack_set_type8
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 41F7
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 41FF
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 4207
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 420F
attack_set_type9
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 4217
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 421F
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 4227
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 422F
attack_set_type10
        FCB    $00,$00,$00,$00,$00,$00,$00,$00 ; 4237
        FCB    $01,$01,$01,$01,$01,$01,$01,$01 ; 423F
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 4247
        FCB    $02,$02,$02,$02,$02,$02,$02,$02 ; 424F

* Choose the next move of an enemy; b5:4DD9 starts it once the target is in reach.
* In: X = enemy, A = table set (b5:4100), target_* loaded. Out: +$1C = planned move, b5 of +$13 = plan exists. U kept.
enemy_attack_choose
        PSHS   U                        ; 4257 3440
        LEAS   <<-3,S                   ; 4259 327d  ,S+1 = offset of the table row
        LDB    <<1,X                    ; 425B e601  type to index: 2-$0A, then $22 and $23
        CMPB   #$22                     ; 425D c122
        BCS    b5_loc_4263              ; 425F 2502
        SUBB   #$17                     ; 4261 c017
b5_loc_4263
        SUBB   #$02                     ; 4263 c002  first enemy type is 2
        LDY    #attack_move_tbl         ; 4265 108e44f7  tables by type
        LSLB                            ; 4269 58  pointers are 2 bytes
        LDY    B,Y                      ; 426A 10aea5
        LSLA                            ; 426D 48  one pointer per set
        LDY    A,Y                      ; 426E 10aea6  5 rows of 16 bytes
        STY    <tmp0                    ; 4271 109f00  kept in tmp0 over the calls below
        LDY    target_obj               ; 4274 10be0e4b  the player this enemy is after
        LDB    <$1B,Y                   ; 4278 e6a81b  what the target is doing picks the row
        ANDB   #$3F                     ; 427B c43f  state without b7 (started) and b6
        LDU    #attack_row_by_state     ; 427D ce44e2  row offset by state
        LDA    B,U                      ; 4280 a6c5  $20 holds, $30 held or holding from behind, $40 stunned
        BNE    b5_loc_428B              ; 4282 2607  one of these: row is fixed
        JSR    far_target_faces_enemy   ; 4284 bdfc00  any other state: Z set = the target looks at this enemy
        BEQ    b5_loc_428B              ; 4287 2702  yes: row 0
        LDA    #$10                     ; 4289 8610  no: row 1, moves against a turned back
b5_loc_428B
        STA    <<1,S                    ; 428B a761
        JSR    random_b5                ; 428D bd4db3  random number 0-7 ...
        ANDA   #$07                     ; 4290 8407  ... = column, only 8 of the 16 are used
        ORA    <<1,S                    ; 4292 aa61  row + column
        LDY    <tmp0                    ; 4294 109e00
        LDB    A,Y                      ; 4297 e6a6  the move
        STB    <$1C,X                   ; 4299 e7881c  planned move; $1C is not the running move, that is +$1E
        JSR    attack_drop_if_unreachable ; 429C bd438e  types 4-7: grabs only a target that can be grabbed
        JSR    attack_adapt_to_weapon   ; 429F bd42b1  a weapon in the hand changes the move
        JSR    enemy_type2_counter      ; 42A2 bd43c3  no effect on the plan: a type 2 enemy may strike back at once
        LDA    <$13,X                   ; 42A5 a68813
        ORA    #$20                     ; 42A8 8a20  b5 = a move is planned
        STA    <$13,X                   ; 42AA a78813
        LEAS   <<3,S                    ; 42AD 3263
        PULS   U,PC                     ; 42AF 35c0

* Replace the planned move +$1C by one that suits the item in the hand of enemy X.
* +$21 = item code: 0 nothing, 1 knife, 2 bat (kind 7), 3 barrel (kind 0), 4 dynamite, 5 crate, 6 boulder (kind 3), 7 whip (kind $0E).
attack_adapt_to_weapon
        LDA    <$21,X                   ; 42B1 a68821  item code
        BEQ    b5_loc_42BE              ; 42B4 2708  empty hands: keep the move
        LDY    #attack_weapon_tbl       ; 42B6 108e42bf  routine by code - 1
        DECA                            ; 42BA 4a
        LSLA                            ; 42BB 48
        JMP    [A,Y]                    ; 42BC 6eb6  the routine returns to the caller
b5_loc_42BE
        RTS                             ; 42BE 39

* by item code 1-7. Codes come from the item kind through the table at $9E78
attack_weapon_tbl
        FDB    attack_weapon_keep       ; 42BF  1 knife
        FDB    attack_weapon_light      ; 42C1  2 bat
        FDB    attack_weapon_heavy      ; 42C3  3 barrel
        FDB    attack_weapon_keep       ; 42C5  4 dynamite
        FDB    attack_weapon_heavy      ; 42C7  5 crate
        FDB    attack_weapon_heavy      ; 42C9  6 boulder
        FDB    attack_weapon_light      ; 42CB  7 whip

* Knife and dynamite: the move stays. Throwing them is decided by b5:6945.
attack_weapon_keep
        RTS                             ; 42CD 39

* Bat and whip: swing them. Two tables run one after the other: b5:4351 first turns the kick from behind or the grab into move 0,
* then b5:432D turns moves 0 and 4 into the swing of the type. So a planned grab ends up as a swing too.
attack_weapon_light
        LDY    #attack_replace_one      ; 42CE 108e4351  pairs move, replacement, two bytes for each type from 0 on
        LDA    <<1,X                    ; 42D2 a601  type to index, here without the - 2
        CMPA   #$22                     ; 42D4 8122
        BCS    b5_loc_42DA              ; 42D6 2502
        SUBA   #$17                     ; 42D8 8017  $22 -> $0B, $23 -> $0C
b5_loc_42DA
        LSLA                            ; 42DA 48
        LDB    A,Y                      ; 42DB e6a6  move to replace, $FF = none
        CMPB   <$1C,X                   ; 42DD e1881c  compare with the planned move
        BNE    b5_loc_42E8              ; 42E0 2606  no: keep
        INCA                            ; 42E2 4c  replacement behind it
        LDA    A,Y                      ; 42E3 a6a6
        STA    <$1C,X                   ; 42E5 a7881c  new planned move
b5_loc_42E8
        LDA    <<1,X                    ; 42E8 a601  one more rule for type 3 alone
        CMPA   #$03                     ; 42EA 8103
        BNE    b5_loc_42FA              ; 42EC 260c
        LDA    <$1C,X                   ; 42EE a6881c  never reached: type 3 cannot carry anything (its list at b1:5282 is empty and no spawn record gives it an item)
        CMPA   #$0A                     ; 42F1 810a  the grab from the front ...
        BNE    b5_loc_42FA              ; 42F3 2605
        LDA    #$03                     ; 42F5 8603  ... becomes the jump kick
        STA    <$1C,X                   ; 42F7 a7881c
b5_loc_42FA
        LDY    #attack_replace_rows     ; 42FA 108e432d  second table, rows of 6 bytes
        CLRB                            ; 42FE 5f  high byte of the product below comes from MUL, this CLRB has no effect
        LDA    <<1,X                    ; 42FF a601  type to index once more
        CMPA   #$22                     ; 4301 8122
        BCS    b5_loc_4307              ; 4303 2502
        SUBA   #$17                     ; 4305 8017
b5_loc_4307
        SUBA   #$02                     ; 4307 8002  types 2 and 4-7 have no row
        BEQ    b5_loc_432C              ; 4309 2721
        CMPA   #$01                     ; 430B 8101  type 3 = row 0
        BEQ    b5_loc_4317              ; 430D 2708
        CMPA   #$06                     ; 430F 8106  4-7: done
        BCS    b5_loc_432C              ; 4311 2519
        SUBA   #$05                     ; 4313 8005  types 8, 9, $0A, $22, $23 = rows 1-5
        TFR    A,B                      ; 4315 1f89
b5_loc_4317
        LDA    #$06                     ; 4317 8606  row length
        MUL                             ; 4319 3d
        LEAY   D,Y                      ; 431A 31ab
b5_loc_431C
        LDA    ,Y+                      ; 431C a6a0  look for the planned move among the first entries
        CMPA   #$FF                     ; 431E 81ff  end of the list: keep it
        BEQ    b5_loc_432C              ; 4320 270a
        CMPA   <$1C,X                   ; 4322 a1881c
        BNE    b5_loc_431C              ; 4325 26f5
        LDA    <<2,Y                    ; 4327 a622  Y is one past the key: the replacement stands 3 bytes behind the key
        STA    <$1C,X                   ; 4329 a7881c  new planned move
b5_loc_432C
        RTS                             ; 432C 39

* One row per type 3, 8, 9, $0A, $22, $23: up to two moves and $FF, then their replacements and $FF. The new move is the swing of the type (table $A908).
attack_replace_rows
        FCB    $00,$0F,$FF,$04,$04,$FF  ; 432D  type 3: moves 0, $0F -> 4
        FCB    $00,$04,$FF,$02,$02,$FF  ; 4333  type 8: 0, 4 -> 2 (swing)
        FCB    $00,$FF,$FF,$01,$FF,$FF  ; 4339  type 9: 0 -> 1 (swing)
        FCB    $00,$FF,$FF,$01,$FF,$FF  ; 433F  type $0A: 0 -> 1 (whip)
        FCB    $00,$FF,$FF,$02,$FF,$FF  ; 4345  type $22: 0 -> 2
        FCB    $00,$FF,$FF,$01,$FF,$FF  ; 434B  type $23: 0 -> 1

* By enemy type 0-$0C: move, replacement. $FF = no rule for this type.
attack_replace_one
        FCB    $FF,$00                  ; 4351
        FCB    $FF,$00                  ; 4353
        FCB    $FF,$00                  ; 4355
        FCB    $0B,$00                  ; 4357  type 3: $0B (grab from behind) -> 0
        FCB    $FF,$00                  ; 4359
        FCB    $FF,$00                  ; 435B
        FCB    $FF,$00                  ; 435D
        FCB    $FF,$00                  ; 435F
        FCB    $05,$00                  ; 4361  type 8: 5 (grab from behind) -> 0
        FCB    $04,$00                  ; 4363  type 9: 4 (grab from behind) -> 0
        FCB    $FF,$00                  ; 4365
        FCB    $05,$00                  ; 4367  type $22: as 8
        FCB    $04,$00                  ; 4369  type $23: as 9

* Barrel, crate and boulder: one fixed move per type, the throw of the heavy item.
attack_weapon_heavy
        LDA    <<1,X                    ; 436B a601  type to index 0-$0A
        CMPA   #$22                     ; 436D 8122
        BCS    b5_loc_4373              ; 436F 2502
        SUBA   #$17                     ; 4371 8017  $22 -> $0B
b5_loc_4373
        SUBA   #$02                     ; 4373 8002
        LDY    #attack_heavy_move       ; 4375 108e4383  one byte per type
        LDA    A,Y                      ; 4379 a6a6  move for this type
        CMPA   #$FF                     ; 437B 81ff  $FF: this type does not lift heavy things, keep
        BEQ    b5_loc_4382              ; 437D 2703
        STA    <$1C,X                   ; 437F a7881c
b5_loc_4382
        RTS                             ; 4382 39

* By enemy type - 2: move $0C of type 3, 3 of types 4, 5, 9 and $23, 4 of types 6 and 7 are all attack_hurl_item in the table $A908.
attack_heavy_move
        FCB    $FF,$0C,$03,$03,$04,$04,$FF,$03,$FF,$FF,$03 ; 4383

* Types 4-7 (the big men) with empty hands: only a target on the same floor that stands, reels or is stunned can be seized, else move 0 (punch).
* In: X = enemy. Changes +$1C.
attack_drop_if_unreachable
        LDA    <$21,X                   ; 438E a68821  carries something: keep the move
        BNE    b5_loc_43BE              ; 4391 262b
        LDA    <<1,X                    ; 4393 a601  types 4-7 only
        CMPA   #$04                     ; 4395 8104
        BCS    b5_loc_43BE              ; 4397 2525
        CMPA   #$08                     ; 4399 8108  8 and up: not these
        BCC    b5_loc_43BE              ; 439B 2421
        LDY    target_obj               ; 439D 10be0e4b  the player he is after
        LDD    <<8,X                    ; 43A1 ec08  height of both
        CMPD   <<8,Y                    ; 43A3 10a328
        BNE    b5_loc_43B9              ; 43A6 2611  not on the same floor: punch
        LDA    <$1B,Y                   ; 43A8 a6a81b  state of the target
        ANDA   #$3F                     ; 43AB 843f
        CMPA   #$04                     ; 43AD 8104  states from 4 on: punch
        BCC    b5_loc_43B9              ; 43AF 2408
        LDY    #attack_reach_state      ; 43B1 108e43bf  0 stands, 2 hit, 3 stunned = 0
        LDA    A,Y                      ; 43B5 a6a6  0 = can be seized
        BEQ    b5_loc_43BE              ; 43B7 2705
b5_loc_43B9
        LDA    #$00                     ; 43B9 8600  move 0
        STA    <$1C,X                   ; 43BB a7881c
b5_loc_43BE
        RTS                             ; 43BE 39

* by state of the target 0-3; $FF = fall back to move 0
attack_reach_state
        FCB    $00,$FF,$00,$00          ; 43BF  state 1 = falls: $FF, so move 0

* Counter-attack of the last boss (type 2): when his target uses attack 8 (blow with a half turn) near him he answers with attack 3 at once, chance 3 in 4.
* In: X = enemy, target_*. Called for every plan and once per update in mission 3. The attack state is set without the usual plan.
enemy_type2_counter
        LDA    <<1,X                    ; 43C3 a601  type 2 only
        CMPA   #$02                     ; 43C5 8102
        BNE    b5_loc_4420              ; 43C7 2657
        LDA    <$15,X                   ; 43C9 a68815  b6 = airborne
        BITA   #$40                     ; 43CC 8540
        BNE    b5_loc_4420              ; 43CE 2650  not while he jumps
        LDA    <$1B,X                   ; 43D0 a6881b  only from state 0
        ANDA   #$3F                     ; 43D3 843f
        CMPA   #$00                     ; 43D5 8100
        BNE    b5_loc_4420              ; 43D7 2647
        LDY    target_obj               ; 43D9 10be0e4b  from here on only with an idle boss near his target
        LDA    <$1B,Y                   ; 43DD a6a81b
        ANDA   #$3F                     ; 43E0 843f  the target attacks (7) ...
        CMPA   #$07                     ; 43E2 8107
        BNE    b5_loc_4420              ; 43E4 263a
        LDA    <$1E,Y                   ; 43E6 a6a81e  number of the attack
        CMPA   #$08                     ; 43E9 8108  ... with attack 8
        BNE    b5_loc_4420              ; 43EB 2633
        LDA    <$15,X                   ; 43ED a68815  tested before, still on the ground. From here to the end not reached in play: it needs attack 8 of the player in the few frames the boss is idle
        BITA   #$40                     ; 43F0 8540
        BNE    b5_loc_4420              ; 43F2 262c
        JSR    random_b5                ; 43F4 bd4db3  1 of 4: let it pass
        ANDA   #$03                     ; 43F7 8403
        BEQ    b5_loc_4420              ; 43F9 2725
        LDA    <$1B,X                   ; 43FB a6881b  his state is 0 here, so the next test never applies
        ANDA   #$3F                     ; 43FE 843f
        CMPA   #$07                     ; 4400 8107
        BNE    b5_loc_440B              ; 4402 2607
        LDA    <$1E,X                   ; 4404 a6881e  already running attack 3
        CMPA   #$03                     ; 4407 8103
        BEQ    b5_loc_4420              ; 4409 2715
b5_loc_440B
        LDA    #$07                     ; 440B 8607  state 7 = attack
        STA    <$1B,X                   ; 440D a7881b  starts anew, b7 clear
        LDA    #$03                     ; 4410 8603  attack 3: poses $25, $26
        STA    <$1E,X                   ; 4412 a7881e
        JSR    far_target_faces_enemy   ; 4415 bdfc00  Z set = the target looks at him
        BEQ    b5_loc_4420              ; 4418 2706
        LDA    <<3,X                    ; 441A a603  turned away: only sets the bit "looks left", so he may strike with his own back to a target on the right
        ORA    #$80                     ; 441C 8a80
        STA    <<3,X                    ; 441E a703
b5_loc_4420
        RTS                             ; 4420 39

* No caller: enemies of type 3 or $0A strike backwards (attack 4) when a player stands close behind them. Decided every 16 frames.
enemy_kick_behind_unused
        LDA    <$1B,X                   ; 4421 a6881b  state 0 only
        ANDA   #$3F                     ; 4424 843f
        CMPA   #$00                     ; 4426 8100
        BNE    b5_loc_4457              ; 4428 262d
        LDA    <$15,X                   ; 442A a68815  not while airborne
        BITA   #$40                     ; 442D 8540
        BNE    b5_loc_4457              ; 442F 2626
        LDA    <<1,X                    ; 4431 a601  type 3 ...
        CMPA   #$03                     ; 4433 8103
        BEQ    b5_loc_443B              ; 4435 2704
        CMPA   #$0A                     ; 4437 810a  ... or $0A
        BNE    b5_loc_4457              ; 4439 261c
b5_loc_443B
        LDA    #$00                     ; 443B 8600  0 = reach 32 pixels
        JSR    player_close_behind      ; 443D bd448b
        BCC    b5_loc_4457              ; 4440 2415
        LDA    <frame_count             ; 4442 9651  frame_count b1-b3 = 0: 2 frames of 16
        ANDA   #$0E                     ; 4444 840e
        BNE    b5_loc_4457              ; 4446 260f
        LDA    #$04                     ; 4448 8604  attack 4
        STA    <$1E,X                   ; 444A a7881e
        LDA    #$00                     ; 444D 8600  attacks in a row start again
        STA    <$1D,X                   ; 444F a7881d
        LDA    #$07                     ; 4452 8607  state 7 = attack
        STA    <$1B,X                   ; 4454 a7881b
b5_loc_4457
        RTS                             ; 4457 39

* No caller: the same for type 3 with attack $13 (jump that turns round) and a reach of 20 pixels.
        LDA    <$1B,X                   ; 4458 a6881b
        ANDA   #$3F                     ; 445B 843f  state 0 only
        CMPA   #$00                     ; 445D 8100
        BNE    b5_loc_448A              ; 445F 2629
        LDA    <$15,X                   ; 4461 a68815  not while airborne
        BITA   #$40                     ; 4464 8540
        BNE    b5_loc_448A              ; 4466 2622
        LDA    <<1,X                    ; 4468 a601  type 3
        CMPA   #$03                     ; 446A 8103
        BNE    b5_loc_448A              ; 446C 261c
        LDA    #$01                     ; 446E 8601  1 = reach 20 pixels
        JSR    player_close_behind      ; 4470 bd448b
        BCC    b5_loc_4457              ; 4473 24e2
        LDA    <frame_count             ; 4475 9651  every 16 frames
        ANDA   #$0E                     ; 4477 840e
        BNE    b5_loc_448A              ; 4479 260f
        LDA    #$13                     ; 447B 8613  attack $13
        STA    <$1E,X                   ; 447D a7881e
        LDA    #$00                     ; 4480 8600
        STA    <$1D,X                   ; 4482 a7881d
        LDA    #$07                     ; 4485 8607  state 7 = attack
        STA    <$1B,X                   ; 4487 a7881b
b5_loc_448A
        RTS                             ; 448A 39

* Carry set when a player stands close behind enemy X, at most 3 off in depth. In: A = 0 reach $20, A = 1 reach $14.
* Only used by the two routines above that have no caller.
player_close_behind
        LEAS   <<-2,S                   ; 448B 327e  ,S = player index, ,S+1 = reach selector
        STA    <<1,S                    ; 448D a761
        LDY    #behind_facing_tbl       ; 448F 108e44e0
        CLR    ,S                       ; 4493 6fe4  player 1 first
        LDA    player1                  ; 4495 b603a2  b7 = player 1 active
        BPL    b5_loc_44A5              ; 4498 2a0b
        LDA    <$13,X                   ; 449A a68813  +$13 b0 = player 1 is on the left
        ANDA   #$01                     ; 449D 8401
        LDB    <<3,X                    ; 449F e603
        CMPB   A,Y                      ; 44A1 e1a6  facing that turns the back on that side
        BEQ    b5_loc_44B7              ; 44A3 2712  yes: measure the distance
b5_loc_44A5
        INC    ,S                       ; 44A5 6ce4  now player 2
        LDA    player2                  ; 44A7 b60400  the same for player 2 with +$14
        BPL    b5_loc_44DB              ; 44AA 2a2f
        LDA    <$14,X                   ; 44AC a68814  +$14 b0 = player 2 is on the left
        ANDA   #$01                     ; 44AF 8401
        LDB    <<3,X                    ; 44B1 e603
        CMPB   A,Y                      ; 44B3 e1a6
        BNE    b5_loc_44DB              ; 44B5 2624  nobody behind
b5_loc_44B7
        LEAY   <$3A,X                   ; 44B7 31883a  +$3A, +$3B = distance in x and y to player 1, +$3C, +$3D = to player 2
        LDA    ,S                       ; 44BA a6e4  pair of the player found
        LSLA                            ; 44BC 48
        LEAY   A,Y                      ; 44BD 31a6
        LDA    <<1,Y                    ; 44BF a621  depth
        CMPA   #$04                     ; 44C1 8104  4 or more: not in line
        BCC    b5_loc_44DB              ; 44C3 2416
        TST    <<1,S                    ; 44C5 6d61  0 = reach $20, 1 = reach $14
        BNE    b5_loc_44D1              ; 44C7 2608
        LDA    ,Y                       ; 44C9 a6a4  32 pixels
        CMPA   #$20                     ; 44CB 8120
        BCC    b5_loc_44DB              ; 44CD 240c
        BCS    b5_loc_44D7              ; 44CF 2506
b5_loc_44D1
        LDA    ,Y                       ; 44D1 a6a4  20 pixels
        CMPA   #$14                     ; 44D3 8114
        BCC    b5_loc_44DB              ; 44D5 2404
b5_loc_44D7
        ORCC   #$01                     ; 44D7 1a01  carry set = yes
        BRA    b5_loc_44DD              ; 44D9 2002
b5_loc_44DB
        ANDCC  #$FE                     ; 44DB 1cfe  carry clear = no
b5_loc_44DD
        LEAS   <<2,S                    ; 44DD 3262
        RTS                             ; 44DF 39

* Facing that turns the back to a player: index 0 = player on the right, 1 = on the left
behind_facing_tbl
        FCB    $80,$00                  ; 44E0

* By state of the target (0-$14): offset of the row in the move tables. $00 = row 0 or 1 by the way it looks, $20 = holds somebody (6, 8),
* $30 = holds from behind (9) or is held ($0A), $40 = stunned (3).
attack_row_by_state
        FCB    $00,$00,$00,$40,$00,$00,$20,$00 ; 44E2
        FCB    $20,$30,$30,$00,$00,$00,$00,$00 ; 44EA
        FCB    $00,$00,$00,$00,$00      ; 44F2

* Move tables by enemy type - 2 -> three sets (mission 0, 1, 2 and 3) -> 5 rows of 16 bytes -> move number. The column is random, 0-7; the other 8 bytes
* of a row are never read. Rows: 0 target looks at the enemy, 1 looks away, 2 holds somebody, 3 holds from behind or is held, 4 stunned.
* The numbers are the attacks of the table at $A908.
attack_move_tbl
        FDB    attack_moves_type2       ; 44F7  type 2
        FDB    attack_moves_type3       ; 44F9  type 3
        FDB    attack_moves_type4       ; 44FB  type 4
        FDB    attack_moves_type5       ; 44FD  type 5
        FDB    attack_moves_type6       ; 44FF  type 6
        FDB    attack_moves_type7       ; 4501  type 7
        FDB    attack_moves_type8       ; 4503  type 8
        FDB    attack_moves_type9       ; 4505  type 9
        FDB    attack_moves_type10      ; 4507  type $0A
        FDB    attack_moves_type8       ; 4509  type $22
        FDB    attack_moves_type9       ; 450B  type $23

* Type 2: 0 pictures $21-$24, 1 the same backwards, 2 turns round and strikes. (3 is the counter b5:43C3, 4 the shot b5:6ABD.)
attack_moves_type2
        FDB    attack_moves_t2_s0       ; 450D
        FDB    attack_moves_t2_s1       ; 450F
        FDB    attack_moves_t2_s2       ; 4511

* rows: target idle, idle and turned away, state 6 or 8, state 9 or 10, state 3 (see b5:44E2)
attack_moves_t2_s0
        FCB    $00,$00,$00,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4513  target idle, looks at the enemy; mission 0
        FCB    $00,$00,$00,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4523  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4533  target holds somebody in front of it
        FCB    $01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4543  target holds from behind or is held
        FCB    $00,$00,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4553  target stunned
attack_moves_t2_s1
        FCB    $01,$00,$00,$01,$01,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4563  target idle, looks at the enemy; mission 1
        FCB    $01,$00,$00,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4573  target idle, looks away
        FCB    $00,$00,$00,$01,$01,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4583  target holds somebody in front of it
        FCB    $01,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4593  target holds from behind or is held
        FCB    $00,$00,$01,$01,$01,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 45A3  target stunned
attack_moves_t2_s2
        FCB    $01,$00,$00,$01,$01,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 45B3  target idle, looks at the enemy; missions 2 and 3
        FCB    $00,$02,$02,$02,$02,$02,$02,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 45C3  target idle, looks away
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 45D3  target holds somebody in front of it
        FCB    $01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 45E3  target holds from behind or is held
        FCB    $00,$00,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 45F3  target stunned

* Type 3: 0 punch, 1 blow, 2 jump, 3 jump kick, 4 kick, 8 low kick, $A grab from the front, $B grab from behind, $F finishing blow, $13 jump that turns.
attack_moves_type3
        FDB    attack_moves_t3_s0       ; 4603
        FDB    attack_moves_t3_s1       ; 4605
        FDB    attack_moves_t3_s2       ; 4607
attack_moves_t3_s0
        FCB    $08,$13,$00,$02,$02,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4609  target idle, looks at the enemy; mission 0
        FCB    $0B,$0B,$00,$00,$01,$0B,$01,$0F,$00,$00,$00,$00,$00,$00,$00,$00 ; 4619  target idle, looks away
        FCB    $13,$04,$13,$04,$13,$04,$13,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4629  target holds somebody in front of it
        FCB    $13,$04,$13,$04,$13,$04,$13,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4639  target holds from behind or is held
        FCB    $0F,$13,$0A,$0A,$13,$0A,$13,$0F,$00,$00,$00,$00,$00,$00,$00,$00 ; 4649  target stunned
attack_moves_t3_s1
        FCB    $08,$13,$00,$00,$00,$04,$03,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4659  target idle, looks at the enemy; mission 1
        FCB    $0B,$0B,$0B,$0B,$08,$0B,$0B,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 4669  target idle, looks away
        FCB    $0F,$08,$0F,$08,$0F,$08,$0F,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 4679  target holds somebody in front of it
        FCB    $0F,$08,$0F,$08,$0F,$08,$0F,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 4689  target holds from behind or is held
        FCB    $0F,$0F,$0F,$0A,$0A,$13,$13,$13,$00,$00,$00,$00,$00,$00,$00,$00 ; 4699  target stunned
attack_moves_t3_s2
        FCB    $01,$01,$13,$03,$13,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 46A9  target idle, looks at the enemy; missions 2 and 3
        FCB    $0B,$0B,$0F,$0F,$08,$0B,$0B,$08,$00,$00,$00,$00,$00,$00,$00,$00 ; 46B9  target idle, looks away
        FCB    $00,$01,$00,$01,$00,$01,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 46C9  target holds somebody in front of it
        FCB    $00,$01,$00,$01,$00,$01,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 46D9  target holds from behind or is held
        FCB    $0F,$0F,$0F,$0F,$13,$13,$0A,$0A,$00,$00,$00,$00,$00,$00,$00,$00 ; 46E9  target stunned

* Type 4: 0 punch, 2 the blow of b5:76FC.
attack_moves_type4
        FDB    attack_moves_t4_s0       ; 46F9
        FDB    attack_moves_t4_s1       ; 46FB
        FDB    attack_moves_t4_s2       ; 46FD
attack_moves_t4_s0
        FCB    $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 46FF  target idle, looks at the enemy; mission 0
        FCB    $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 470F  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 471F  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 472F  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$02,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 473F  target stunned
attack_moves_t4_s1
        FCB    $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 474F  target idle, looks at the enemy; mission 1
        FCB    $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 475F  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 476F  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 477F  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$02,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 478F  target stunned
attack_moves_t4_s2
        FCB    $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 479F  target idle, looks at the enemy; missions 2 and 3
        FCB    $00,$00,$02,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 47AF  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 47BF  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 47CF  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$02,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 47DF  target stunned

* Type 5: 0 punch, 1 seize and throw, 2 the blow of b5:76FC.
attack_moves_type5
        FDB    attack_moves_t5_s0       ; 47EF
        FDB    attack_moves_t5_s1       ; 47F1
        FDB    attack_moves_t5_s2       ; 47F3
attack_moves_t5_s0
        FCB    $00,$01,$02,$00,$01,$02,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 47F5  target idle, looks at the enemy; mission 0
        FCB    $00,$01,$02,$00,$01,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4805  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4815  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4825  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4835  target stunned
attack_moves_t5_s1
        FCB    $00,$01,$02,$00,$01,$02,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 4845  target idle, looks at the enemy; mission 1
        FCB    $00,$01,$02,$00,$01,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4855  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4865  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4875  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4885  target stunned
attack_moves_t5_s2
        FCB    $00,$01,$02,$00,$01,$02,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00 ; 4895  target idle, looks at the enemy; missions 2 and 3
        FCB    $00,$01,$02,$00,$01,$02,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 48A5  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 48B5  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 48C5  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 48D5  target stunned

* Type 6: 0 punch, 1 seize and throw, 2 the blow of b5:76FC, 3 kick.
attack_moves_type6
        FDB    attack_moves_t6_s0       ; 48E5
        FDB    attack_moves_t6_s1       ; 48E7
        FDB    attack_moves_t6_s2       ; 48E9
attack_moves_t6_s0
        FCB    $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 48EB  target idle, looks at the enemy; mission 0
        FCB    $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 48FB  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 490B  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 491B  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 492B  target stunned
attack_moves_t6_s1
        FCB    $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 493B  target idle, looks at the enemy; mission 1
        FCB    $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 494B  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 495B  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 496B  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 497B  target stunned
attack_moves_t6_s2
        FCB    $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 498B  target idle, looks at the enemy; missions 2 and 3
        FCB    $00,$00,$02,$03,$00,$00,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 499B  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 49AB  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 49BB  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 49CB  target stunned

* Type 7: as type 6.
attack_moves_type7
        FDB    attack_moves_t7_s0       ; 49DB
        FDB    attack_moves_t7_s1       ; 49DD
        FDB    attack_moves_t7_s2       ; 49DF
attack_moves_t7_s0
        FCB    $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 49E1  target idle, looks at the enemy; mission 0
        FCB    $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 49F1  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A01  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A11  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A21  target stunned
attack_moves_t7_s1
        FCB    $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A31  target idle, looks at the enemy; mission 1
        FCB    $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A41  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A51  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A61  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A71  target stunned
attack_moves_t7_s2
        FCB    $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A81  target idle, looks at the enemy; missions 2 and 3
        FCB    $00,$01,$02,$03,$00,$01,$02,$03,$00,$00,$00,$00,$00,$00,$00,$00 ; 4A91  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AA1  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AB1  target holds from behind or is held
        FCB    $00,$00,$01,$01,$00,$00,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AC1  target stunned

* Types 8 and $22: 0 punch, 1 jump kick, 4 the kick of b5:76B0, 5 grab from behind.
attack_moves_type8
        FDB    attack_moves_t8_s0       ; 4AD1
        FDB    attack_moves_t8_s1       ; 4AD3
        FDB    attack_moves_t8_s2       ; 4AD5
attack_moves_t8_s0
        FCB    $01,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AD7  target idle, looks at the enemy; mission 0
        FCB    $05,$05,$05,$05,$05,$05,$05,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AE7  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4AF7  target holds somebody in front of it
        FCB    $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B07  target holds from behind or is held
        FCB    $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B17  target stunned
attack_moves_t8_s1
        FCB    $01,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B27  target idle, looks at the enemy; mission 1
        FCB    $05,$05,$05,$05,$05,$05,$05,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B37  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B47  target holds somebody in front of it
        FCB    $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B57  target holds from behind or is held
        FCB    $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B67  target stunned
attack_moves_t8_s2
        FCB    $01,$00,$00,$00,$01,$00,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B77  target idle, looks at the enemy; missions 2 and 3
        FCB    $05,$05,$05,$05,$05,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B87  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4B97  target holds somebody in front of it
        FCB    $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BA7  target holds from behind or is held
        FCB    $04,$04,$04,$04,$04,$04,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BB7  target stunned

* Types 9 and $23: 0 punch, 4 grab from behind, 5 jump kick.
attack_moves_type9
        FDB    attack_moves_t9_s0       ; 4BC7
        FDB    attack_moves_t9_s1       ; 4BC9
        FDB    attack_moves_t9_s2       ; 4BCB
attack_moves_t9_s0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BCD  target idle, looks at the enemy; mission 0
        FCB    $04,$04,$04,$04,$04,$04,$04,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BDD  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BED  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4BFD  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C0D  target stunned
attack_moves_t9_s1
        FCB    $00,$00,$00,$00,$00,$00,$00,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C1D  target idle, looks at the enemy; mission 1
        FCB    $04,$04,$04,$04,$04,$04,$04,$04,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C2D  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C3D  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C4D  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C5D  target stunned
attack_moves_t9_s2
        FCB    $05,$00,$00,$00,$00,$00,$00,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C6D  target idle, looks at the enemy; missions 2 and 3
        FCB    $04,$04,$04,$04,$04,$04,$00,$05,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C7D  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C8D  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4C9D  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CAD  target stunned

* Type $0A: always 0, which becomes the whip (b5:432D) while it has one.
attack_moves_type10
        FDB    attack_moves_t10_s0      ; 4CBD
        FDB    attack_moves_t10_s1      ; 4CBF
        FDB    attack_moves_t10_s2      ; 4CC1
attack_moves_t10_s0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CC3  target idle, looks at the enemy; mission 0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CD3  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CE3  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4CF3  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D03  target stunned
attack_moves_t10_s1
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D13  target idle, looks at the enemy; mission 1
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D23  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D33  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D43  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D53  target stunned
attack_moves_t10_s2
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D63  target idle, looks at the enemy; missions 2 and 3
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D73  target idle, looks away
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D83  target holds somebody in front of it
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4D93  target holds from behind or is held
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 4DA3  target stunned

* Random byte. Out: A, flags of the last addition; B kept. The same code as b0:45B1 with the same seed bytes rng_0-rng_3.
random_b5
        PSHS   DP,B                     ; 4DB3 340c
        CLRA                            ; 4DB5 4f
        TFR    A,DP                     ; 4DB6 1f8b  direct page 0
        LDB    #$04                     ; 4DB8 c604  4 rounds
        INC    <rng_0                   ; 4DBA 0c43  two bytes count up with each call
        INC    <rng_2                   ; 4DBC 0c45
b5_loc_4DBE
        ROR    <rng_1                   ; 4DBE 0644  shift register over rng_1, rng_2, rng_3; the carry enters at the top
        ROR    <rng_2                   ; 4DC0 0645
        ROR    <rng_3                   ; 4DC2 0646
        BCS    b5_loc_4DCC              ; 4DC4 2506  a 1 came out: only shift
        LDA    <rng_2                   ; 4DC6 9645  a 0: mix rng_0 into rng_2
        ADCA   <rng_0                   ; 4DC8 9943
        STA    <rng_2                   ; 4DCA 9745
b5_loc_4DCC
        DECB                            ; 4DCC 5a
        BNE    b5_loc_4DBE              ; 4DCD 26ef
        LDA    <rng_1                   ; 4DCF 9644  sum of the three as result
        ADCA   <rng_3                   ; 4DD1 9946  with the carries of both additions
        STA    <rng_3                   ; 4DD3 9746
        ADCA   <rng_2                   ; 4DD5 9945  result, rng_3 keeps the sum so far
        PULS   B,DP,PC                  ; 4DD7 358c

* Start the planned move of enemy X when the target is in reach.
* In: X = enemy, target_*, +$1C and b5 of +$13. Out: carry set = started (state 7, +$1E = move), carry clear = not. U kept.
* The plan stays when the target is only too far, too near or at another depth; it is dropped when its state or a ladder makes the move impossible.
enemy_attack_execute
        PSHS   U                        ; 4DD9 3440  locals: ,S row, ,S+2 height difference, ,S+4 1 = target much higher
        LEAS   <<-6,S                   ; 4DDB 327a
        LDA    <$13,X                   ; 4DDD a68813  b5 = a move is planned
        ANDA   #$20                     ; 4DE0 8420
        LBEQ   attack_exec_no           ; 4DE2 1027010c  none
        LDD    <<6,X                    ; 4DE6 ec06  one forbidden place, without a test of the mission:
        CMPD   #$0060                   ; 4DE8 10830060  y $60 and deeper ...
        BCS    attack_exec_check_depth  ; 4DEC 2510
        LDD    <<4,X                    ; 4DEE ec04  ... and x $1760-$18EF, beside the statue walk of mission 3: the enemy is still outside the walk
        CMPD   #$1760                   ; 4DF0 10831760
        BCS    attack_exec_check_depth  ; 4DF4 2508
        CMPD   #$18F0                   ; 4DF6 108318f0
        LBCS   attack_exec_no           ; 4DFA 102500f4
attack_exec_check_depth
        LDU    target_obj               ; 4DFE fe0e4b  U = target player from here on
        LDA    target_dy                ; 4E01 b60e49  distance in depth
        CMPA   #$04                     ; 4E04 8104  3 or less: in line
        BCS    b5_loc_4E17              ; 4E06 250f
        LDB    <$31,U                   ; 4E08 e6c831  +$31 b3, b4 = on a ladder
        BITB   #$18                     ; 4E0B c518  a climbing target may be 7 off, the ladder is not quite in line
        LBEQ   attack_exec_no           ; 4E0D 102700e1
        CMPA   #$08                     ; 4E11 8108
        LBCC   attack_exec_no           ; 4E13 102400db
b5_loc_4E17
        LDA    target_dx                ; 4E17 b60e48  distance across
        CMPA   #$10                     ; 4E1A 8110  nearer than 16 pixels: the blow would go past it
        LBCS   attack_exec_no           ; 4E1C 102500d2
        LDA    <$1B,U                   ; 4E20 a6c81b  state of the target
        ANDA   #$3F                     ; 4E23 843f
        LDY    #attack_state_row        ; 4E25 108e4ef8  row of the reach table, or $FF
        LDA    A,Y                      ; 4E29 a6a6
        LBMI   attack_exec_drop_plan    ; 4E2B 102b00bb  cannot be hit in this state (falls, lies, gets up ...): drop the plan
        STA    ,S                       ; 4E2F a7e4
        LDD    <<8,U                    ; 4E31 ec48  height of the target above the enemy
        SUBD   <<8,X                    ; 4E33 a308
        LBMI   attack_exec_no           ; 4E35 102b00b9  target is lower: wait
        STD    <<2,S                    ; 4E39 ed62
        LDA    <$31,X                   ; 4E3B a68831  enemy on a ladder itself: drop the plan
        ANDA   #$18                     ; 4E3E 8418
        LBNE   attack_exec_drop_plan    ; 4E40 102600a6
        LDA    <$31,U                   ; 4E44 a6c831  b3, b4 = target on a ladder
        ANDA   #$18                     ; 4E47 8418
        BEQ    b5_loc_4E81              ; 4E49 2736  no: the planned move is good
        CLR    <<4,S                    ; 4E4B 6f64  yes: choose another move by the height of the target
        LDD    <<2,S                    ; 4E4D ec62
        CMPD   #$0070                   ; 4E4F 10830070  $70 and higher: out of reach
        LBCC   attack_exec_no           ; 4E53 1024009b
        CMPD   #$0010                   ; 4E57 10830010  below $10: feet of the target at hand
        BCS    b5_loc_4E5F              ; 4E5B 2502
        INC    <<4,S                    ; 4E5D 6c64  1 = target $10 or more higher
b5_loc_4E5F
        LDY    #attack_climber_move     ; 4E5F 108e4f0d  12 bytes per type, 6 per height
        LDA    <<1,X                    ; 4E63 a601  type to index
        CMPA   #$22                     ; 4E65 8122
        BCS    b5_loc_4E6B              ; 4E67 2502  below $22: number as it is
        SUBA   #$17                     ; 4E69 8017  $22 -> $0B
b5_loc_4E6B
        SUBA   #$02                     ; 4E6B 8002
        LDB    #$0C                     ; 4E6D c60c
        MUL                             ; 4E6F 3d
        LEAY   D,Y                      ; 4E70 31ab
        LDA    <<4,S                    ; 4E72 a664  half of the row by height
        LDB    #$06                     ; 4E74 c606
        MUL                             ; 4E76 3d
        LEAY   D,Y                      ; 4E77 31ab
        LDA    <$21,X                   ; 4E79 a68821  column = item code. Only columns 0-5 exist: codes 6 and 7 read the next half row or the next type, see analysis/bugs/b5a.md
        LDA    A,Y                      ; 4E7C a6a6
        STA    <$1C,X                   ; 4E7E a7881c  new planned move
b5_loc_4E81
        LDB    <$1C,X                   ; 4E81 e6881c  now the reach of the move
        LDY    #enemy_attack_reach_tbl  ; 4E84 108e4f91  type to index
        LDA    <<1,X                    ; 4E88 a601
        CMPA   #$22                     ; 4E8A 8122
        BCS    b5_loc_4E90              ; 4E8C 2502
        SUBA   #$17                     ; 4E8E 8017
b5_loc_4E90
        SUBA   #$02                     ; 4E90 8002
        LSLA                            ; 4E92 48
        LDY    A,Y                      ; 4E93 10aea6  6 row pointers
        TST    ,S                       ; 4E96 6de4  row 0 = target is free
        BNE    b5_loc_4EA1              ; 4E98 2607
        JSR    far_target_faces_enemy   ; 4E9A bdfc00  Z set = it looks at the enemy
        BEQ    b5_loc_4EA1              ; 4E9D 2702
        INC    ,S                       ; 4E9F 6ce4  turned away: row 1
b5_loc_4EA1
        LDB    ,S                       ; 4EA1 e6e4  row pointer
        LSLB                            ; 4EA3 58
        LDY    B,Y                      ; 4EA4 10aea5
        LDB    <$3A,X                   ; 4EA7 e6883a  distance across to player 1 ...
        LDA    <$14,X                   ; 4EAA a68814  b6 of +$14 = the target is player 2
        ANDA   #$40                     ; 4EAD 8440  target is player 1
        BEQ    b5_loc_4EB4              ; 4EAF 2703
        LDB    <$3C,X                   ; 4EB1 e6883c  ... or player 2
b5_loc_4EB4
        LDA    <$1C,X                   ; 4EB4 a6881c  the move is the column
        CMPB   A,Y                      ; 4EB7 e1a6  all reaches are $20: start at a distance of $10-$1F
        BCC    attack_exec_no           ; 4EB9 2437  too far: wait
        STA    <$1E,X                   ; 4EBB a7881e  +$1E = move that runs
        CMPA   #$01                     ; 4EBE 8101  types 4-7: move 1 seizes the target
        BNE    b5_loc_4ED7              ; 4EC0 2615
        LDA    <<1,X                    ; 4EC2 a601  move 1 of types 4-7 grabs the target
        CMPA   #$04                     ; 4EC4 8104
        BCS    b5_loc_4ED7              ; 4EC6 250f
        CMPA   #$08                     ; 4EC8 8108  other types: 1 is a normal attack
        BCC    b5_loc_4ED7              ; 4ECA 240b
        LDA    #$0C                     ; 4ECC 860c  target: state $0C = held, invisible, drawn together with the holder
        STA    <$1B,U                   ; 4ECE a7c81b
        STX    <$2D,U                   ; 4ED1 afc82d  +$2D = partner, both ways
        STU    <$2D,X                   ; 4ED4 ef882d
b5_loc_4ED7
        LDA    #$07                     ; 4ED7 8607  state 7 = attack
        STA    <$1B,X                   ; 4ED9 a7881b
        LDA    <$13,X                   ; 4EDC a68813
        ANDA   #$DF                     ; 4EDF 84df  plan carried out
        STA    <$13,X                   ; 4EE1 a78813
        LEAS   <<6,S                    ; 4EE4 3266
        ORCC   #$01                     ; 4EE6 1a01  carry set = started
        PULS   U,PC                     ; 4EE8 35c0
attack_exec_drop_plan
        LDA    <$13,X                   ; 4EEA a68813  drop the plan
        ANDA   #$DF                     ; 4EED 84df
        STA    <$13,X                   ; 4EEF a78813
attack_exec_no
        LEAS   <<6,S                    ; 4EF2 3266
        ANDCC  #$FE                     ; 4EF4 1cfe  carry clear = nothing started
        PULS   U,PC                     ; 4EF6 35c0

* By state of the target 0-$14: row of the reach tables, $FF = leave it alone.
* 0 = free (0, 2, 7, $0D), 2 = stunned, 3 = holds somebody (6, 8, 9), 4 = held ($0A), 5 = states $13, $14, which only enemies have.
attack_state_row
        FCB    $00,$FF,$00,$02,$FF,$FF,$03,$00 ; 4EF8
        FCB    $03,$03,$04,$FF,$FF,$00,$FF,$FF ; 4F00
        FCB    $FF,$FF,$FF,$05,$05      ; 4F08

* Move against a target on a ladder. 11 enemy types x (height difference below $10, $10 and more) x item code 0-5 -> move.
attack_climber_move
        FCB    $01,$01,$01,$01,$01,$01  ; 4F0D  type 2: less than $10 higher
        FCB    $01,$01,$01,$01,$01,$01  ; 4F13  $10 and more higher
        FCB    $00,$00,$0E,$0C,$00,$0C  ; 4F19  type 3: less than $10 higher
        FCB    $03,$03,$03,$0C,$03,$0C  ; 4F1F  $10 and more higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F25  type 4: less than $10 higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F2B  $10 and more higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F31  type 5: less than $10 higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F37  $10 and more higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F3D  type 6: less than $10 higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F43  $10 and more higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F49  type 7: less than $10 higher
        FCB    $00,$00,$00,$00,$00,$00  ; 4F4F  $10 and more higher
        FCB    $00,$00,$02,$00,$00,$00  ; 4F55  type 8: less than $10 higher
        FCB    $01,$01,$01,$01,$01,$01  ; 4F5B  $10 and more higher
        FCB    $00,$00,$01,$03,$00,$03  ; 4F61  type 9: less than $10 higher
        FCB    $05,$05,$01,$03,$05,$03  ; 4F67  $10 and more higher
        FCB    $00,$00,$01,$02,$00,$02  ; 4F6D  type $0A: less than $10 higher
        FCB    $00,$00,$01,$02,$00,$02  ; 4F73  $10 and more higher
        FCB    $00,$00,$02,$00,$00,$00  ; 4F79  type $22: less than $10 higher
        FCB    $01,$01,$01,$01,$01,$01  ; 4F7F  $10 and more higher
        FCB    $00,$00,$01,$03,$00,$03  ; 4F85  type $23: less than $10 higher
        FCB    $05,$05,$01,$03,$05,$03  ; 4F8B  $10 and more higher

* By enemy type - 2 -> 6 rows (b5:4EF8, row 1 = target turned away) -> reach across by move number. Every reach is $20.
* Some moves lie behind the end of their row and read the next row, which is $20 as well. In the last two rows of some types they would read pointer
* bytes ($4F-$FD), but row 5 never occurs and row 4 only with a heavy item (types 6 and 7, move 4: reach $50 instead of $20).
enemy_attack_reach_tbl
        FDB    attack_reach_type2       ; 4F91  type 2
        FDB    attack_reach_type3       ; 4F93  type 3
        FDB    attack_reach_type4       ; 4F95  type 4
        FDB    attack_reach_type5       ; 4F97  type 5
        FDB    attack_reach_type6       ; 4F99  type 6
        FDB    attack_reach_type7       ; 4F9B  type 7
        FDB    attack_reach_type8       ; 4F9D  type 8
        FDB    attack_reach_type9       ; 4F9F  type 9
        FDB    attack_reach_type10      ; 4FA1  type $0A
        FDB    attack_reach_type8       ; 4FA3  type $22
        FDB    attack_reach_type9       ; 4FA5  type $23
attack_reach_type2
        FDB    attack_reach_t2_r0       ; 4FA7
        FDB    attack_reach_t2_r1       ; 4FA9
        FDB    attack_reach_t2_r2       ; 4FAB
        FDB    attack_reach_t2_r3       ; 4FAD
        FDB    attack_reach_t2_r4       ; 4FAF
        FDB    attack_reach_t2_r5       ; 4FB1
attack_reach_t2_r0
        FCB    $20,$20,$20,$20          ; 4FB3
attack_reach_t2_r1
        FCB    $20,$20,$20,$20          ; 4FB7
attack_reach_t2_r2
        FCB    $20,$20,$20,$20          ; 4FBB
attack_reach_t2_r3
        FCB    $20,$20,$20,$20          ; 4FBF
attack_reach_t2_r4
        FCB    $20,$20,$20,$20          ; 4FC3
attack_reach_t2_r5
        FCB    $20,$20,$20,$20          ; 4FC7
attack_reach_type3
        FDB    attack_reach_t3_r0       ; 4FCB
        FDB    attack_reach_t3_r1       ; 4FCD
        FDB    attack_reach_t3_r2       ; 4FCF
        FDB    attack_reach_t3_r3       ; 4FD1
        FDB    attack_reach_t3_r4       ; 4FD3
        FDB    attack_reach_t3_r5       ; 4FD5
attack_reach_t3_r0
        FCB    $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 4FD7
attack_reach_t3_r1
        FCB    $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 4FE9
attack_reach_t3_r2
        FCB    $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 4FFB
attack_reach_t3_r3
        FCB    $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 500D
attack_reach_t3_r4
        FCB    $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 501F
attack_reach_t3_r5
        FCB    $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$20 ; 5031
attack_reach_type4
        FDB    attack_reach_t4_r0       ; 5043
        FDB    attack_reach_t4_r1       ; 5045
        FDB    attack_reach_t4_r2       ; 5047
        FDB    attack_reach_t4_r3       ; 5049
        FDB    attack_reach_t4_r4       ; 504B
        FDB    attack_reach_t4_r5       ; 504D
attack_reach_t4_r0
        FCB    $20,$20                  ; 504F
attack_reach_t4_r1
        FCB    $20,$20                  ; 5051
attack_reach_t4_r2
        FCB    $20,$20                  ; 5053
attack_reach_t4_r3
        FCB    $20,$20                  ; 5055
attack_reach_t4_r4
        FCB    $20,$20                  ; 5057
attack_reach_t4_r5
        FCB    $20,$20                  ; 5059
attack_reach_type5
        FDB    attack_reach_t5_r0       ; 505B
        FDB    attack_reach_t5_r1       ; 505D
        FDB    attack_reach_t5_r2       ; 505F
        FDB    attack_reach_t5_r3       ; 5061
        FDB    attack_reach_t5_r4       ; 5063
        FDB    attack_reach_t5_r5       ; 5065
attack_reach_t5_r0
        FCB    $20,$20                  ; 5067
attack_reach_t5_r1
        FCB    $20,$20                  ; 5069
attack_reach_t5_r2
        FCB    $20,$20                  ; 506B
attack_reach_t5_r3
        FCB    $20,$20                  ; 506D
attack_reach_t5_r4
        FCB    $20,$20                  ; 506F
attack_reach_t5_r5
        FCB    $20,$20                  ; 5071
attack_reach_type6
        FDB    attack_reach_t6_r0       ; 5073
        FDB    attack_reach_t6_r1       ; 5075
        FDB    attack_reach_t6_r2       ; 5077
        FDB    attack_reach_t6_r3       ; 5079
        FDB    attack_reach_t6_r4       ; 507B
        FDB    attack_reach_t6_r5       ; 507D
attack_reach_t6_r0
        FCB    $20,$20                  ; 507F
attack_reach_t6_r1
        FCB    $20,$20                  ; 5081
attack_reach_t6_r2
        FCB    $20,$20                  ; 5083
attack_reach_t6_r3
        FCB    $20,$20                  ; 5085
attack_reach_t6_r4
        FCB    $20,$20                  ; 5087
attack_reach_t6_r5
        FCB    $20,$20                  ; 5089
attack_reach_type7
        FDB    attack_reach_t7_r0       ; 508B
        FDB    attack_reach_t7_r1       ; 508D
        FDB    attack_reach_t7_r2       ; 508F
        FDB    attack_reach_t7_r3       ; 5091
        FDB    attack_reach_t7_r4       ; 5093
        FDB    attack_reach_t7_r5       ; 5095
attack_reach_t7_r0
        FCB    $20,$20                  ; 5097
attack_reach_t7_r1
        FCB    $20,$20                  ; 5099
attack_reach_t7_r2
        FCB    $20,$20                  ; 509B
attack_reach_t7_r3
        FCB    $20,$20                  ; 509D
attack_reach_t7_r4
        FCB    $20,$20                  ; 509F
attack_reach_t7_r5
        FCB    $20,$20                  ; 50A1
attack_reach_type8
        FDB    attack_reach_t8_r0       ; 50A3
        FDB    attack_reach_t8_r1       ; 50A5
        FDB    attack_reach_t8_r2       ; 50A7
        FDB    attack_reach_t8_r3       ; 50A9
        FDB    attack_reach_t8_r4       ; 50AB
        FDB    attack_reach_t8_r5       ; 50AD
attack_reach_t8_r0
        FCB    $20,$20,$20,$20,$20      ; 50AF
attack_reach_t8_r1
        FCB    $20,$20,$20,$20,$20      ; 50B4
attack_reach_t8_r2
        FCB    $20,$20,$20,$20,$20      ; 50B9
attack_reach_t8_r3
        FCB    $20,$20,$20,$20,$20      ; 50BE
attack_reach_t8_r4
        FCB    $20,$20,$20,$20,$20      ; 50C3
attack_reach_t8_r5
        FCB    $20,$20,$20,$20,$20      ; 50C8
attack_reach_type9
        FDB    attack_reach_t9_r0       ; 50CD
        FDB    attack_reach_t9_r1       ; 50CF
        FDB    attack_reach_t9_r2       ; 50D1
        FDB    attack_reach_t9_r3       ; 50D3
        FDB    attack_reach_t9_r4       ; 50D5
        FDB    attack_reach_t9_r5       ; 50D7
attack_reach_t9_r0
        FCB    $20,$20,$20,$20          ; 50D9
attack_reach_t9_r1
        FCB    $20,$20,$20,$20          ; 50DD
attack_reach_t9_r2
        FCB    $20,$20,$20,$20          ; 50E1
attack_reach_t9_r3
        FCB    $20,$20,$20,$20          ; 50E5
attack_reach_t9_r4
        FCB    $20,$20,$20,$20          ; 50E9
attack_reach_t9_r5
        FCB    $20,$20,$20,$20          ; 50ED
attack_reach_type10
        FDB    attack_reach_t10_r0      ; 50F1
        FDB    attack_reach_t10_r1      ; 50F3
        FDB    attack_reach_t10_r2      ; 50F5
        FDB    attack_reach_t10_r3      ; 50F7
        FDB    attack_reach_t10_r4      ; 50F9
        FDB    attack_reach_t10_r5      ; 50FB
attack_reach_t10_r0
        FCB    $20,$20,$20              ; 50FD
attack_reach_t10_r1
        FCB    $20,$20,$20              ; 5100
attack_reach_t10_r2
        FCB    $20,$20,$20              ; 5103
attack_reach_t10_r3
        FCB    $20,$20,$20              ; 5106
attack_reach_t10_r4
        FCB    $20,$20,$20              ; 5109
attack_reach_t10_r5
        FCB    $20,$20,$20              ; 510C

* Decide by chance whether enemy X plans an attack now. Called in every update of AI mode 0. All registers kept.
* In: target_*, +$13, +$38. Out: plan in +$1C and b5 of +$13, or b6 of +$38 = refused, no new throw of the dice before frame_count passes a multiple of 16.
enemy_attack_plan
        PSHS   U,Y,X,B,A                ; 510F 3476
        LEAS   <<-1,S                   ; 5111 327f  ,S = column of the chance table
        LDY    target_obj               ; 5113 10be0e4b
        LDA    <$13,X                   ; 5117 a68813  b5 = move already planned
        ANDA   #$20                     ; 511A 8420
        LBNE   attack_plan_exit         ; 511C 102600b1
        LDA    <$38,X                   ; 5120 a68838  b6 = refused a moment ago
        ANDA   #$40                     ; 5123 8440
        LBNE   attack_plan_pause        ; 5125 1026009a
        LDA    target_dy                ; 5129 b60e49  depth
        CMPA   #$1C                     ; 512C 811c  $1C and more: too far to think of it
        LBCC   attack_plan_exit         ; 512E 1024009f
        LDA    target_dx                ; 5132 b60e48  across
        CMPA   #$3C                     ; 5135 813c  $3C and more: too far
        LBCC   attack_plan_exit         ; 5137 10240096
        LDA    <<1,X                    ; 513B a601  type to index
        CMPA   #$22                     ; 513D 8122
        BCS    b5_loc_5143              ; 513F 2502
        SUBA   #$17                     ; 5141 8017  $22 -> $0B
b5_loc_5143
        SUBA   #$02                     ; 5143 8002
        STA    ,S                       ; 5145 a7e4
        LSLA                            ; 5147 48  6 columns per type: * 4 + * 2
        LSLA                            ; 5148 48
        ADDA   ,S                       ; 5149 abe4
        ADDA   ,S                       ; 514B abe4
        STA    ,S                       ; 514D a7e4
        LDA    <$1B,Y                   ; 514F a6a81b  state of the target
        ANDA   #$3F                     ; 5152 843f
        CMPA   #$09                     ; 5154 8109  9 = it holds somebody from behind
        BNE    b5_loc_5165              ; 5156 260d
        JSR    far_target_faces_enemy   ; 5158 bdfc00  Z set = it looks here
        BEQ    attack_plan_exit         ; 515B 2774  yes: do not attack
        LDA    ,S                       ; 515D a6e4  column 2
        ADDA   #$02                     ; 515F 8b02  column 2: $04 or $05
        STA    ,S                       ; 5161 a7e4
        BRA    attack_plan_roll         ; 5163 2039
b5_loc_5165
        CMPA   #$0A                     ; 5165 810a  $0A = it is held from behind
        BNE    b5_loc_5176              ; 5167 260d
        JSR    far_target_faces_enemy   ; 5169 bdfc00  only a target that looks here, its front is open
        BNE    attack_plan_exit         ; 516C 2663
        LDA    ,S                       ; 516E a6e4  column 3
        ADDA   #$03                     ; 5170 8b03
        STA    ,S                       ; 5172 a7e4
        BRA    attack_plan_roll         ; 5174 2028
b5_loc_5176
        CMPA   #$06                     ; 5176 8106  6 and 8 = it holds somebody in front of it
        BEQ    b5_loc_517E              ; 5178 2704
        CMPA   #$08                     ; 517A 8108
        BNE    b5_loc_518B              ; 517C 260d
b5_loc_517E
        JSR    far_target_faces_enemy   ; 517E bdfc00  only from behind
        BEQ    attack_plan_exit         ; 5181 274e
        LDA    ,S                       ; 5183 a6e4  column 4
        ADDA   #$04                     ; 5185 8b04
        STA    ,S                       ; 5187 a7e4
        BRA    attack_plan_roll         ; 5189 2013
b5_loc_518B
        CMPA   #$03                     ; 518B 8103  3 = stunned
        BNE    b5_loc_5197              ; 518D 2608
        LDA    ,S                       ; 518F a6e4  column 5, the greatest chance
        ADDA   #$05                     ; 5191 8b05
        STA    ,S                       ; 5193 a7e4
        BRA    attack_plan_roll         ; 5195 2007
b5_loc_5197
        JSR    far_target_faces_enemy   ; 5197 bdfc00  all other states: Z set = it looks here
        BEQ    attack_plan_roll         ; 519A 2702  yes: column 0
        INC    ,S                       ; 519C 6ce4  no: column 1
attack_plan_roll
        LDA    ,S                       ; 519E a6e4  upper limit of the level: 7 = always
        LDB    #$07                     ; 51A0 c607
        STB    <tmp0                    ; 51A2 d700
        LDY    #attack_chance_tbl       ; 51A4 108e51d5  row by type, column by situation
        LDB    A,Y                      ; 51A8 e6a6  level of this situation
        STB    <tmp1                    ; 51AA d701
        JSR    chance_roll              ; 51AC bd5217  $FF with a chance of (level + difficulty + 1) / 8
        BNE    b5_loc_51BB              ; 51AF 260a  yes
        LDA    <$38,X                   ; 51B1 a68838  +$38 = AI mode, b6 = pause
        ORA    #$40                     ; 51B4 8a40  refused: b6 = wait
        STA    <$38,X                   ; 51B6 a78838
        BRA    attack_plan_exit         ; 51B9 2016
b5_loc_51BB
        JSR    enemy_attack_set         ; 51BB bd4100  table set by mission
        JSR    enemy_attack_choose      ; 51BE bd4257  choose the move
        BRA    attack_plan_exit         ; 51C1 200e
attack_plan_pause
        LDA    <frame_count             ; 51C3 9651  wait until frame_count b1-b3 are 0, at most 14 frames
        ANDA   #$0E                     ; 51C5 840e
        BNE    attack_plan_exit         ; 51C7 2608
        LDA    <$38,X                   ; 51C9 a68838  the next call throws again
        ANDA   #$BF                     ; 51CC 84bf
        STA    <$38,X                   ; 51CE a78838
attack_plan_exit
        LEAS   <<1,S                    ; 51D1 3261
        PULS   A,B,X,Y,U,PC             ; 51D3 35f6

* 11 enemy types x 6 situations: level 0-7 for chance_roll, the difficulty 0-3 is added.
* Columns: target looks here, looks away, holds from behind (9), is held ($0A), holds in front (6, 8), stunned (3). With 5 and more it is certain on the highest difficulty.
attack_chance_tbl
        FCB    $06,$04,$05,$06,$05,$07  ; 51D5  type 2
        FCB    $06,$04,$05,$06,$05,$07  ; 51DB  type 3
        FCB    $06,$04,$05,$06,$05,$07  ; 51E1  type 4
        FCB    $06,$04,$05,$06,$05,$07  ; 51E7  type 5
        FCB    $06,$04,$05,$06,$05,$07  ; 51ED  type 6
        FCB    $06,$04,$05,$06,$05,$07  ; 51F3  type 7
        FCB    $04,$04,$04,$04,$04,$05  ; 51F9  type 8
        FCB    $04,$04,$04,$04,$04,$05  ; 51FF  type 9
        FCB    $04,$04,$04,$04,$04,$05  ; 5205  type $0A
        FCB    $04,$04,$04,$04,$04,$05  ; 520B  type $22
        FCB    $04,$04,$04,$04,$04,$05  ; 5211  type $23

* Random decision that gets more likely with the difficulty. In: tmp1 = level, tmp0 = upper limit of the level (0-7).
* Out: A = $FF and Z clear with a chance of (n + 1) / 8, else A = 0 and Z set; n = min(level + difficulty, limit). tmp0 is changed.
chance_roll
        PSHS   Y,X,DP,B                 ; 5217 343c
        LDA    <tmp1                    ; 5219 9601  level ...
        ADDA   <difficulty              ; 521B 9b55  ... + 0 easy to 3 hardest
        CMPA   <tmp0                    ; 521D 9100  not above the limit
        BCS    b5_loc_5223              ; 521F 2502
        LDA    <tmp0                    ; 5221 9600
b5_loc_5223
        LSLA                            ; 5223 48  8 columns per level
        LSLA                            ; 5224 48
        LSLA                            ; 5225 48
        STA    <tmp0                    ; 5226 9700
        JSR    random_b5                ; 5228 bd4db3  random number 0-7 ...
        ANDA   #$07                     ; 522B 8407  ... = column
        ORA    <tmp0                    ; 522D 9a00
        LDY    #chance_tbl              ; 522F 108e5237
        LDA    A,Y                      ; 5233 a6a6  sets Z for the caller; PULS leaves the flags alone
        PULS   B,DP,X,Y,PC              ; 5235 35bc

* Level 0-7 x random column: $FF = yes. Level n has n + 1 of them.
chance_tbl
        FCB    $00,$00,$00,$00,$00,$00,$00,$FF ; 5237  level 0: 1 of 8
        FCB    $00,$00,$00,$00,$00,$00,$FF,$FF ; 523F  level 1: 2 of 8
        FCB    $00,$00,$00,$00,$00,$FF,$FF,$FF ; 5247  level 2: 3 of 8
        FCB    $00,$00,$00,$00,$FF,$FF,$FF,$FF ; 524F  level 3: 4 of 8
        FCB    $00,$00,$00,$FF,$FF,$FF,$FF,$FF ; 5257  level 4: 5 of 8
        FCB    $00,$00,$FF,$FF,$FF,$FF,$FF,$FF ; 525F  level 5: 6 of 8
        FCB    $00,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 5267  level 6: 7 of 8
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; 526F  level 7: 8 of 8

* Walking and climbing pictures of object X (players and enemies), one call per update of the object.
* +$37 = sequence: 0 and 1 walk, 2-7 climb (2, 4 up; 3, 5 down; 6 right, 7 left), 8 step off at the top, 9 at the bottom. +$18 = step, +$19 = calls left. Sets pose +$2 with the facing in b7.
walk_animate
        LDA    <<2,X                    ; 5277 a602  pose without the facing
        ANDA   #$7F                     ; 5279 847f
        CMPA   #$7F                     ; 527B 817f  $7F = invisible: leave it
        BEQ    b5_loc_52D0              ; 527D 2751
        LDA    <$37,X                   ; 527F a68837
        LDY    #walk_seq_tbl            ; 5282 108e52d1  list of the sequences
        LSLA                            ; 5286 48
        LDY    A,Y                      ; 5287 10aea6  Y = sequence: count, then pairs of pose and time
        DEC    <$19,X                   ; 528A 6a8819  picture is still on
        BPL    b5_loc_52D0              ; 528D 2a41  not used up
        LDA    <$18,X                   ; 528F a68818
        LDB    <$31,X                   ; 5292 e68831  b3, b4 = climbing: always goes on
        ANDB   #$18                     ; 5295 c418
        BNE    b5_loc_529D              ; 5297 2604
        LDB    <<$0E,X                  ; 5299 e60e  on the floor only while it has a speed
        BEQ    b5_loc_529E              ; 529B 2701  stands: same picture again
b5_loc_529D
        INCA                            ; 529D 4c  next step
b5_loc_529E
        CMPA   ,Y                       ; 529E a1a4  past the last step: start again
        BCS    b5_loc_52A3              ; 52A0 2501
        CLRA                            ; 52A2 4f  start again
b5_loc_52A3
        STA    <$18,X                   ; 52A3 a78818  +$18 = step
        LSLA                            ; 52A6 48  pair = 1 + 2 * step
        INCA                            ; 52A7 4c
        LDB    A,Y                      ; 52A8 e6a6  pose
        ORB    <<3,X                    ; 52AA ea03  with the facing
        STB    <<2,X                    ; 52AC e702
        LDB    <$37,X                   ; 52AE e68837  sequences 0 and 1 have a second set of poses
        CMPB   #$02                     ; 52B1 c102  sequences 0 and 1 have a second set of poses
        BCC    b5_loc_52CA              ; 52B3 2415
        LDB    <$21,X                   ; 52B5 e68821  item code in the hand
        CMPB   #$03                     ; 52B8 c103  3 barrel
        BEQ    b5_loc_52C4              ; 52BA 2708
        CMPB   #$05                     ; 52BC c105  5 crate
        BEQ    b5_loc_52C4              ; 52BE 2704
        CMPB   #$06                     ; 52C0 c106  6 boulder
        BNE    b5_loc_52CA              ; 52C2 2606
b5_loc_52C4
        LDB    <<2,X                    ; 52C4 e602  arms up with a heavy item: 4-7 become $4E-$51, 0-3 become $4A-$4D
        ADDB   #$4A                     ; 52C6 cb4a  poses with a carried item
        STB    <<2,X                    ; 52C8 e702
b5_loc_52CA
        INCA                            ; 52CA 4c  time of the picture
        LDB    A,Y                      ; 52CB e6a6
        STB    <$19,X                   ; 52CD e78819  in updates of the object
b5_loc_52D0
        RTS                             ; 52D0 39

* By +$37: count of pictures, then pairs pose, time - 1
walk_seq_tbl
        FDB    walk_seq_0               ; 52D1
        FDB    walk_seq_1               ; 52D3
        FDB    walk_seq_2               ; 52D5
        FDB    walk_seq_3               ; 52D7
        FDB    walk_seq_2               ; 52D9
        FDB    walk_seq_3               ; 52DB
        FDB    walk_seq_6               ; 52DD
        FDB    walk_seq_7               ; 52DF
        FDB    walk_seq_8               ; 52E1
        FDB    walk_seq_9               ; 52E3
walk_seq_0
        FCB    $04                      ; 52E5  0: walks towards the viewer or level with its target
        FCB    $04,$04                  ; 52E6
        FCB    $05,$04                  ; 52E8
        FCB    $06,$04                  ; 52EA
        FCB    $07,$04                  ; 52EC
walk_seq_1
        FCB    $04                      ; 52EE  1: walks away from the viewer
        FCB    $00,$04                  ; 52EF
        FCB    $01,$04                  ; 52F1
        FCB    $02,$04                  ; 52F3
        FCB    $03,$04                  ; 52F5
walk_seq_2
        FCB    $04                      ; 52F7  2, 4: up a ladder
        FCB    $22,$04                  ; 52F8
        FCB    $23,$04                  ; 52FA
        FCB    $24,$04                  ; 52FC
        FCB    $25,$04                  ; 52FE
walk_seq_3
        FCB    $04                      ; 5300  3, 5: down a ladder, slower
        FCB    $25,$0A                  ; 5301
        FCB    $24,$0A                  ; 5303
        FCB    $23,$0A                  ; 5305
        FCB    $22,$0A                  ; 5307
walk_seq_6
        FCB    $03                      ; 5309  6: along a fence to the right
        FCB    $27,$04                  ; 530A
        FCB    $28,$04                  ; 530C
        FCB    $29,$04                  ; 530E
walk_seq_7
        FCB    $03                      ; 5310  7: along a fence to the left
        FCB    $29,$04                  ; 5311
        FCB    $28,$04                  ; 5313
        FCB    $27,$04                  ; 5315
walk_seq_8
        FCB    $02                      ; 5317  8, 9: steps off, one picture
        FCB    $26,$08                  ; 5318
        FCB    $26,$08                  ; 531A
walk_seq_9
        FCB    $02                      ; 531C
        FCB    $26,$08                  ; 531D
        FCB    $26,$08                  ; 531F
