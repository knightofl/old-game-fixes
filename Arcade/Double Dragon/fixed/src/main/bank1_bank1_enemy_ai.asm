* bank1_bank1_enemy_ai - starts at $4313

* State 0 of an enemy = thinking: choose an AI mode (+$38) and run it once. In: X enemy, target_* set for this enemy. Every second frame.
* +$38: b3-0 mode, b7 mode initialised, b6 attack roll failed, wait (b5:51B4), b5 retreat in progress / mode 6 to the left, b4 mode 3 started.
* +$39: rank by distance to the target, 0 = nearest; b7 = already used for a decision.
enemy_state0_ai
        LDA    <$4B,X                   ; 4313 a6884b  +$4B not 0: still waiting for a scripted entry
        BEQ    b1_loc_4319              ; 4316 2701  0 = free to act
b1_loc_4318
        RTS                             ; 4318 39
b1_loc_4319
        JSR    far_enemy_attack_execute ; 4319 bdfb8a  may start an attack; carry set = state changed
        BCS    b1_loc_4318              ; 431C 25fa  attack started: no walking in this call
        LDA    ,X                       ; 431E a684
        BITA   #$40                     ; 4320 8540  b6 = fully in play
        BEQ    b1_loc_4318              ; 4322 27f4
        LDA    <$1B,X                   ; 4324 a6881b  b7 set: goes on with the mode it has; clear: new decision (every 32 frames, $BAC2)
        BMI    b1_loc_4397              ; 4327 2b6e
        JSR    far_state_begin          ; 4329 bdfe64
        LDA    #$07                     ; 432C 8607  pose 7 = standing
        ORA    <<3,X                    ; 432E aa03
        STA    <<2,X                    ; 4330 a702
        LDA    <$15,X                   ; 4332 a68815
        ANDA   #$BF                     ; 4335 84bf  not in the air
        STA    <$15,X                   ; 4337 a78815
        LDA    ,X                       ; 433A a684
        ANDA   #$F0                     ; 433C 84f0
        ORA    #$01                     ; 433E 8a01  movement mode 1: direction +$0D and speed +$0E
        STA    ,X                       ; 4340 a784
        LDA    <difficulty              ; 4342 9655
        LSLA                            ; 4344 48
        ADDA   #$0E                     ; 4345 8b0e  speed $0E + 2 * difficulty
        STA    <<$0E,X                  ; 4347 a70e
        JSR    far_enemy_face_target    ; 4349 bdf93c
        JSR    far_walk_animate         ; 434C bdfc1e  first picture of the walk
        LDA    <$13,X                   ; 434F a68813  new decision: an attack may be planned again
        ANDA   #$DF                     ; 4352 84df  b5 of +$13 cleared
        STA    <$13,X                   ; 4354 a78813
        LDA    <$38,X                   ; 4357 a68838
        ANDA   #$0F                     ; 435A 840f
        CMPA   #$0E                     ; 435C 810e  mode $0E (detour) goes on up to its fourth time in a row
        BEQ    b1_loc_4366              ; 435E 2706
        CMPA   #$06                     ; 4360 8106  mode 6 (circling) is finished first
        BEQ    b1_loc_4397              ; 4362 2733
        BNE    b1_loc_436D              ; 4364 2607  any other mode: choose by rank
b1_loc_4366
        LDA    <$52,X                   ; 4366 a68852  +$52 = detours in a row
        CMPA   #$04                     ; 4369 8104
        BCS    b1_loc_4397              ; 436B 252a
b1_loc_436D
        JSR    ai_rank1_flank           ; 436D bd43d6  rank 1 goes round to the other side of the target
        BCS    b1_loc_4397              ; 4370 2525  mode 6 is set already
        LDA    <$39,X                   ; 4372 a68839
        ANDA   #$7F                     ; 4375 847f
        CMPA   #$06                     ; 4377 8106  ranks 5 and up use the last entry
        BCS    b1_loc_437D              ; 4379 2502
        LDA    #$05                     ; 437B 8605  rank 5 needs six enemies after the same player; no script creates so many: not seen in play
b1_loc_437D
        LDY    #ai_mode_by_rank         ; 437D 108e43d0  mode by rank: 0 comes closer, 1 circles, 2-4 keep a distance, 5 withdraws
        LDB    A,Y                      ; 4381 e6a6
        STB    <$38,X                   ; 4383 e78838
        LDA    <$17,X                   ; 4386 a68817
        BPL    b1_loc_4397              ; 4389 2a0c  b7 of +$17 = the boss: always the attacker, whatever its rank
        BITA   boss_wait_flag           ; 438B b509f1  boss_wait_flag is always 0, so the branch is never taken and the boss gets mode 9, which becomes mode 0
        BMI    b1_loc_4397              ; 438E 2b07
        LDA    #$09                     ; 4390 8609
        STA    <$38,X                   ; 4392 a78838
        BRA    b1_loc_43A3              ; 4395 200c
b1_loc_4397
        LDA    stage_flags              ; 4397 b609f2
        ANDA   #$C0                     ; 439A 84c0  b7 or b6: the boss is gone, the rest of the gang flees
        BEQ    b1_loc_43A3              ; 439C 2705
        LDA    #$0C                     ; 439E 860c  mode $0C: leave the place
        STA    <$38,X                   ; 43A0 a78838
b1_loc_43A3
        LDA    <$38,X                   ; 43A3 a68838  run the mode
        ANDA   #$0F                     ; 43A6 840f
        LSLA                            ; 43A8 48
        LDY    #ai_mode_tbl             ; 43A9 108e43b0
        JSR    [A,Y]                    ; 43AD adb6
        RTS                             ; 43AF 39

* AI modes. 0 approach, 1 get behind, 2 get in front, 3 fetch an item, 4 wait, 5 attack decision only, 6 circle round, 7 keep a distance by rank,
* 8 withdraw, 9 back to 0, $0A back to 0, $0B leave a lying target alone, $0C flee, $0D and $0E detour, $0F go to the ladder of mission 2.
* No code sets 5, $0A or $0D.
ai_mode_tbl
        FDB    ai_mode0_approach        ; 43B0
        FDB    ai_mode1_get_behind      ; 43B2
        FDB    ai_mode2_get_in_front    ; 43B4
        FDB    ai_mode3_fetch_item      ; 43B6
        FDB    ai_mode4_wait            ; 43B8
        FDB    ai_mode5_attack_only     ; 43BA
        FDB    ai_mode6_circle          ; 43BC
        FDB    ai_mode7_keep_distance   ; 43BE
        FDB    ai_mode8_retreat         ; 43C0
        FDB    ai_mode9_reset           ; 43C2
        FDB    ai_mode9_reset           ; 43C4
        FDB    ai_modeB_back_off        ; 43C6
        FDB    ai_modeC_leave           ; 43C8
        FDB    ai_modeE_detour          ; 43CA
        FDB    ai_modeE_detour          ; 43CC
        FDB    ai_modeF_go_to_ladder    ; 43CE

* AI mode by rank 0-5
ai_mode_by_rank
        FCB    $00,$06,$07,$07,$07,$08  ; 43D0  rank 0 approach, 1 circle, 2-4 distance, 5 withdraw

* The second nearest enemy goes round to the other side when the nearest one stands on the same side and the target looks at them.
* In: X enemy. Out: carry set = +$38 changed to mode 6.
ai_rank1_flank
        LDA    <$39,X                   ; 43D6 a68839
        ANDA   #$7F                     ; 43D9 847f
        CMPA   #$01                     ; 43DB 8101  only rank 1
        BNE    b1_loc_43F1              ; 43DD 2612
        JSR    rank0_same_side          ; 43DF bd5bb6
        BNE    b1_loc_43F1              ; 43E2 260d  already on the other side of the target
        JSR    target_faces_enemy       ; 43E4 bd5b90
        BNE    b1_loc_43F1              ; 43E7 2608  the target shows them the back: attack from here
        LDA    #$06                     ; 43E9 8606
        STA    <$38,X                   ; 43EB a78838
        ORCC   #$01                     ; 43EE 1a01
        RTS                             ; 43F0 39
b1_loc_43F1
        ANDCC  #$FE                     ; 43F1 1cfe  no change
        RTS                             ; 43F3 39

* AI mode 0, the attacker: walk up to the target into its row, stop to attack, step back from its attacks. In: X enemy, target_*.
ai_mode0_approach
        JSR    ai_check_player_hold     ; 43F4 bd5951  target holds, is held or lies: other mode
        BCS    b1_loc_440F              ; 43F7 2516
        JSR    ai_try_state4            ; 43F9 bd5b07  target attacks above: state 4 (ducks)
        BCS    b1_loc_440F              ; 43FC 2511
        JSR    far_enemy_attack_plan    ; 43FE bdfb94  only the plan; the attack itself starts at b1:4319
        JSR    ai_evade_attack          ; 4401 bd5a36  target attacks towards this enemy
        LBCS   ai_back_away             ; 4404 10250080  carry set: back away
        LDA    <$38,X                   ; 4408 a68838  the attack routine has not changed the mode
        ANDA   #$0F                     ; 440B 840f
        BEQ    b1_loc_4410              ; 440D 2701
b1_loc_440F
        RTS                             ; 440F 39
b1_loc_4410
        LDA    <$38,X                   ; 4410 a68838  b7 set by the attack plan: walk on with the direction chosen before
        LBMI   b1_loc_44A6              ; 4413 102b008f  already moving: only the wall check
        LDA    target_dx                ; 4417 b60e48  choose a direction by the distance in x and depth
        CMPA   #$14                     ; 441A 8114  20 pixels
        LBCS   ai_back_away             ; 441C 10250068  nearer than $14 in x: back away
        LDA    target_dy                ; 4420 b60e49
        BNE    b1_loc_4435              ; 4423 2610  same depth: straight at the target
        LDA    target_dx                ; 4425 b60e48  in the row of the target
        CMPA   #$16                     ; 4428 8116
        LBCS   ai_step                  ; 442A 1025003f  $14 or $15: keep direction and speed
b1_loc_442E
        LDA    target_side              ; 442E b60e4a  b0 = target on the left
        ANDA   #$01                     ; 4431 8401
        BRA    b1_loc_445E              ; 4433 2029
b1_loc_4435
        CMPA   #$02                     ; 4435 8102  1 off in depth counts as level
        BCC    b1_loc_443B              ; 4437 2402
        BRA    b1_loc_442E              ; 4439 20f3
b1_loc_443B
        LDA    target_dx                ; 443B b60e48  not in the row: the distance in x decides
        CMPA   #$34                     ; 443E 8134  $34 and further: diagonal towards the target
        BCC    b1_loc_4457              ; 4440 2415  far: diagonal, both distances shrink
        CMPA   #$24                     ; 4442 8124  $24-$33: only up or down
        BCC    b1_loc_444D              ; 4444 2407
        LDA    target_side              ; 4446 b60e4a  so near that it must gain room first
        EORA   #$01                     ; 4449 8801  $16-$23: diagonal, away from the target in x
        BRA    b1_loc_445A              ; 444B 200d
b1_loc_444D
        LDA    target_side              ; 444D b60e4a  b1 = target at lower depth
        ANDA   #$02                     ; 4450 8402
        LSRA                            ; 4452 44
        ADDA   #$06                     ; 4453 8b06  index 6/7: up or down
        BRA    b1_loc_445E              ; 4455 2007
b1_loc_4457
        LDA    target_side              ; 4457 b60e4a  b1-0 = side bits
b1_loc_445A
        ANDA   #$03                     ; 445A 8403  index 2-5: diagonals
        ADDA   #$02                     ; 445C 8b02
b1_loc_445E
        LDY    #approach_directions     ; 445E 108e44b0
        LDA    A,Y                      ; 4462 a6a6
        STA    <<$0D,X                  ; 4464 a70d  +$0D = direction for ai_walk

* Set the walking speed for the difficulty, then one step in the direction +$0D (falls into ai_step).
ai_walk LDA    <difficulty              ; 4466 9655
        LSLA                            ; 4468 48
        ADDA   #$0E                     ; 4469 8b0e  speed $0E, $10, $12, $14
        STA    <<$0E,X                  ; 446B a70e

* One step of an enemy with everything that belongs to it: look ahead, move, face the target, animate, walls, edges, ladders.
ai_step JSR    enemy_look_ahead         ; 446D bd532c  obstacle ahead: jump up or begin a detour
        BCS    b1_loc_4487              ; 4470 2515  has started a jump
        JSR    obj_move_collide         ; 4472 bd529f  new position, not yet corrected by the map
        JSR    far_enemy_face_target    ; 4475 bdf93c  face the target even when walking backwards
        JSR    far_walk_animate         ; 4478 bdfc1e
        JSR    ai_wall_detour           ; 447B bd44b8  side blocked: detour
        JSR    enemy_wall_react         ; 447E bd5486  accepts the new position or undoes it
        JSR    far_enemy_mode_f_check   ; 4481 bdfba8  ladder of mission 2
        JSR    far_enemy_try_ladder     ; 4484 bdfb9e  at a ladder with the target higher or lower: climb
b1_loc_4487
        RTS                             ; 4487 39

* One step away from the target in x, a little faster than the normal speed. In: X enemy.
ai_back_away
        JSR    heading_to_target_x      ; 4488 bd512b  direction to the target, turned round
        JSR    heading_reverse          ; 448B bd513e
        LDA    <difficulty              ; 448E 9655
        LSLA                            ; 4490 48
        ADDA   #$12                     ; 4491 8b12  speed $12 + 2 * difficulty
        STA    <<$0E,X                  ; 4493 a70e
        JSR    enemy_look_ahead         ; 4495 bd532c
        BCS    b1_loc_44AF              ; 4498 2515
        JSR    obj_move_collide         ; 449A bd529f
        JSR    far_enemy_face_target    ; 449D bdf93c
        JSR    far_walk_animate         ; 44A0 bdfc1e
        JSR    ai_wall_detour           ; 44A3 bd44b8
b1_loc_44A6
        JSR    enemy_wall_react         ; 44A6 bd5486  entry for +$38 negative: without a move
        JSR    far_enemy_mode_f_check   ; 44A9 bdfba8  the same end as in ai_step
        JSR    far_enemy_try_ladder     ; 44AC bdfb9e
b1_loc_44AF
        RTS                             ; 44AF 39

* Direction: $00 = +y, $40 = +x, $80 = -y, $C0 = -x. Index: b0 = target on the left, b1 = target at lower y, +2 diagonal, 6/7 vertical.
approach_directions
        FCB    $40,$C0                  ; 44B0
        FCB    $20,$E0                  ; 44B2
        FCB    $60,$A0                  ; 44B4
        FCB    $00,$80                  ; 44B6

* The last step met a wall: change to mode $0E and walk away from the wall. If the target climbs, walk towards it instead.
* In: X enemy, col_blocked of obj_move_collide.
ai_wall_detour
        LDA    col_blocked              ; 44B8 b60b4b
        ANDA   #$0F                     ; 44BB 840f  b3-0 = side that is blocked
        BEQ    b1_loc_44FD              ; 44BD 273e  no side blocked
        LDB    #$0E                     ; 44BF c60e  whatever the mode was, except that mode $0E starts its count again
        STB    <$38,X                   ; 44C1 e78838
        CLRB                            ; 44C4 5f  B = number of the lowest bit set: 0 +x, 1 +y, 2 -x, 3 -y
        LSRA                            ; 44C5 44  count to the lowest bit set
        BCS    b1_loc_44D1              ; 44C6 2509
        INCB                            ; 44C8 5c
        LSRA                            ; 44C9 44  +y
        BCS    b1_loc_44D1              ; 44CA 2505
        INCB                            ; 44CC 5c  count goes on
        LSRA                            ; 44CD 44  -x
        BCS    b1_loc_44D1              ; 44CE 2501
        INCB                            ; 44D0 5c
b1_loc_44D1
        LDY    #wall_detour_directions  ; 44D1 108e44fe
        LDA    B,Y                      ; 44D5 a6a5
        STA    <<$0D,X                  ; 44D7 a70d  away from the wall
        STB    <$54,X                   ; 44D9 e78854  replaced by mode $0E when it starts
        LDY    target_obj               ; 44DC 10be0e4b
        LDA    <$31,Y                   ; 44E0 a6a831
        ANDA   #$18                     ; 44E3 8418  target is climbing: go towards it in x instead
        BEQ    b1_loc_44FD              ; 44E5 2716
        LDA    target_side              ; 44E7 b60e4a  $3E = right and a little up, $C2 = left and a little up
        LDB    #$3E                     ; 44EA c63e
        ANDA   #$01                     ; 44EC 8401  b0 = target on the left
        BEQ    b1_loc_44F2              ; 44EE 2702
        LDB    #$C2                     ; 44F0 c6c2
b1_loc_44F2
        STB    <<$0D,X                  ; 44F2 e70d
        ROLA                            ; 44F4 49  0 or 1 after shifting out the zero in A and the carry; replaced like B before
        ROLA                            ; 44F5 49
        ANDA   #$01                     ; 44F6 8401
        EORA   #$01                     ; 44F8 8801
        STA    <$54,X                   ; 44FA a78854
b1_loc_44FD
        RTS                             ; 44FD 39

* Direction away from the wall: blocked +x, +y, -x, -y
wall_detour_directions
        FCB    $C2,$80,$3E,$00          ; 44FE  left, down, right, up

* AI mode 1: the target holds somebody. Walk round it, outside its row, to the side it does not look at and stand there.
* Set by ai_hold_followup (b1:59CD) for a circling enemy when rank 2 is on the same side. Not seen in play: needs three enemies and a player who holds one.
ai_mode1_get_behind
        LDY    target_obj               ; 4502 10be0e4b  not seen in play
        LDA    <$1B,Y                   ; 4506 a6a81b  state of the target
        ANDA   #$7F                     ; 4509 847f
        CMPA   #$06                     ; 450B 8106  states 6, 8, 9 (holding) and $0C (held), otherwise back to mode 0
        BEQ    b1_loc_451F              ; 450D 2710  6 = holds from the front
        CMPA   #$08                     ; 450F 8108  8 = attacks out of the hold
        BEQ    b1_loc_451F              ; 4511 270c
        CMPA   #$09                     ; 4513 8109  9 = holds from behind
        BEQ    b1_loc_451F              ; 4515 2708
        CMPA   #$0C                     ; 4517 810c  $0C = held from the front
        BEQ    b1_loc_451F              ; 4519 2704
        CLR    <$38,X                   ; 451B 6f8838  hold is over: approach
        RTS                             ; 451E 39
b1_loc_451F
        LDA    <$38,X                   ; 451F a68838
        BMI    b1_loc_452F              ; 4522 2b0b  initialised: direction up or down is chosen
        JSR    heading_to_middle        ; 4524 bd5145  first leave its row, up or down
        LDA    <$38,X                   ; 4527 a68838
        ORA    #$80                     ; 452A 8a80
        STA    <$38,X                   ; 452C a78838
b1_loc_452F
        JSR    target_faces_enemy       ; 452F bd5b90
        BEQ    b1_loc_453B              ; 4532 2707  target looks this way
        LDA    target_dx                ; 4534 b60e48  enemy is behind the target
        CMPA   #$08                     ; 4537 8108
        BCC    b1_loc_4556              ; 4539 241b  on the right side and at least 8 away: line up
b1_loc_453B
        LDA    target_dy                ; 453B b60e49  in front of the target or too close
        CMPA   #$10                     ; 453E 8110
        BCS    b1_loc_4550              ; 4540 250e  not yet $10 off the row: keep the direction
        JSR    heading_to_target_x      ; 4542 bd512b  far enough out of the row: walk in x
        JSR    target_faces_enemy       ; 4545 bd5b90
        BEQ    b1_loc_4550              ; 4548 2706  pass the target
        LDA    <<$0D,X                  ; 454A a60d  the target has turned round
        EORA   #$80                     ; 454C 8880  looked away from but too close: move off
        STA    <<$0D,X                  ; 454E a70d
b1_loc_4550
        JSR    ai_walk                  ; 4550 bd4466
        JMP    b1_loc_4589              ; 4553 7e4589  speed for the difficulty, one step
b1_loc_4556
        LDA    target_dy                ; 4556 b60e49  depth distance left
        CMPA   #$02                     ; 4559 8102
        BCC    b1_loc_456C              ; 455B 240f  in line: done
        LDA    <$38,X                   ; 455D a68838  arrived
        ANDA   #$0F                     ; 4560 840f
        CMPA   #$06                     ; 4562 8106  mode 6 is not cleared (the mode is 1 here, so always cleared)
        BEQ    b1_loc_4569              ; 4564 2703
        CLR    <$38,X                   ; 4566 6f8838
b1_loc_4569
        CLR    <<$0E,X                  ; 4569 6f0e  stand still
        RTS                             ; 456B 39
b1_loc_456C
        LDB    #$40                     ; 456C c640  direction $40 - dy: away in x and towards its row, flatter the closer the row is
        SUBB   target_dy                ; 456E f00e49
        LDA    target_side              ; 4571 b60e4a  b1 = target at lower y
        BITA   #$02                     ; 4574 8502
        BEQ    b1_loc_457F              ; 4576 2707
        NEGB                            ; 4578 50  mirror up/down: $40 - dy becomes $40 + dy
        ANDB   #$7F                     ; 4579 c47f
        BNE    b1_loc_457F              ; 457B 2602
        LDB    #$80                     ; 457D c680  0 (= up) becomes $80 (= down); can only follow from dy = $40
b1_loc_457F
        BITA   #$01                     ; 457F 8501  b0 clear = target on the right: mirror left/right
        BNE    b1_loc_4584              ; 4581 2601
        NEGB                            ; 4583 50
b1_loc_4584
        STB    <<$0D,X                  ; 4584 e70d  direction for the step
        JSR    ai_walk                  ; 4586 bd4466
b1_loc_4589
        LDA    <$16,X                   ; 4589 a68816  b5 of +$16 set: mode 2. No code that sets this bit was found
        ANDA   #$20                     ; 458C 8420
        BEQ    b1_loc_4595              ; 458E 2705
        LDA    #$02                     ; 4590 8602
        STA    <$38,X                   ; 4592 a78838
b1_loc_4595
        RTS                             ; 4595 39

* AI mode 2: like mode 1 for a target who is held from behind ($0A): walk round to the side it looks at, to hit it from the front.
* Set by b1:59B3. Out of it: mode 4 while the target is a holder, else mode 0.
ai_mode2_get_in_front
        LDA    <$38,X                   ; 4596 a68838
        BMI    b1_loc_45A6              ; 4599 2b0b  initialised
        JSR    heading_to_middle        ; 459B bd5145  first leave the row, towards the middle of the picture
        LDA    <$38,X                   ; 459E a68838
        ORA    #$80                     ; 45A1 8a80
        STA    <$38,X                   ; 45A3 a78838
b1_loc_45A6
        JSR    target_faces_enemy       ; 45A6 bd5b90
        BNE    b1_loc_45B2              ; 45A9 2607  target looks away: go round
        LDA    target_dx                ; 45AB b60e48  enemy is in front of the target
        CMPA   #$08                     ; 45AE 8108
        BCC    b1_loc_45D3              ; 45B0 2421  far enough: line up
b1_loc_45B2
        LDA    target_dy                ; 45B2 b60e49  behind the target or too close
        CMPA   #$10                     ; 45B5 8110
        BCS    b1_loc_45C7              ; 45B7 250e  less than 16 off the row: go on up or down
        JSR    heading_to_target_x      ; 45B9 bd512b
        JSR    target_faces_enemy       ; 45BC bd5b90
        BNE    b1_loc_45C7              ; 45BF 2606  still on the wrong side: pass the target
        LDA    <<$0D,X                  ; 45C1 a60d  right side but too close: move off
        EORA   #$80                     ; 45C3 8880
        STA    <<$0D,X                  ; 45C5 a70d
b1_loc_45C7
        JSR    ai_walk                  ; 45C7 bd4466
        LDA    col_blocked              ; 45CA b60b4b
        ANDA   #$0F                     ; 45CD 840f  wall hit: mode 0
        BEQ    b1_loc_4620              ; 45CF 274f  free: go on next time
        BRA    b1_loc_461D              ; 45D1 204a  stuck
b1_loc_45D3
        LDA    target_dy                ; 45D3 b60e49
        CMPA   #$02                     ; 45D6 8102
        BCC    b1_loc_45F2              ; 45D8 2418  2 or more off the row: walk there first
        LDY    target_obj               ; 45DA 10be0e4b
        LDA    <$1B,Y                   ; 45DE a6a81b
        LDB    #$04                     ; 45E1 c604  mode 4 while the target holds somebody (6, 8), else mode 0
        ANDA   #$0F                     ; 45E3 840f  state without b7-4
        CMPA   #$06                     ; 45E5 8106
        BEQ    b1_loc_45EE              ; 45E7 2705
        CMPA   #$08                     ; 45E9 8108
        BEQ    b1_loc_45EE              ; 45EB 2701
        CLRB                            ; 45ED 5f
b1_loc_45EE
        STB    <$38,X                   ; 45EE e78838  mode 4 = wait for the end of the hold
        RTS                             ; 45F1 39
b1_loc_45F2
        LDB    target_dx                ; 45F2 f60e48  not in the row yet: approach diagonally
        CMPB   #$40                     ; 45F5 c140
        BCS    b1_loc_45FB              ; 45F7 2502
        LDB    #$40                     ; 45F9 c640  not seen in play: the mode ends its walk well inside $40
b1_loc_45FB
        STB    <tmp0                    ; 45FB d700
        LDA    #$40                     ; 45FD 8640  angle from dx: $40 - min(dx,$40)
        SUBA   <tmp0                    ; 45FF 9000  flat when far, steep when near
        STA    <tmp0                    ; 4601 9700
        LDA    target_side              ; 4603 b60e4a
        LDB    <tmp0                    ; 4606 d600
        BITA   #$02                     ; 4608 8502  target at lower y: mirror up/down
        BEQ    b1_loc_4611              ; 460A 2705
        EORB   #$FF                     ; 460C c8ff
        INCB                            ; 460E 5c
        ANDB   #$7F                     ; 460F c47f
b1_loc_4611
        BITA   #$01                     ; 4611 8501  target on the right: mirror left/right
        BNE    b1_loc_4618              ; 4613 2603
        EORB   #$FF                     ; 4615 c8ff
        INCB                            ; 4617 5c
b1_loc_4618
        STB    <<$0D,X                  ; 4618 e70d
        JSR    ai_walk                  ; 461A bd4466
b1_loc_461D
        CLR    <$38,X                   ; 461D 6f8838  one step only, then mode 0
b1_loc_4620
        RTS                             ; 4620 39

* AI mode 3: run to the item at +$41 and pick it up. Set by enemies_seek_items. Ends in state $0D or $16 (picking up), or in mode 0 when the item is gone.
ai_mode3_fetch_item
        LDA    <$38,X                   ; 4621 a68838
        BITA   #$10                     ; 4624 8510  b4 of +$38: started
        BNE    b1_loc_463B              ; 4626 2613
        ORA    #$10                     ; 4628 8a10  first call: choose the direction
        STA    <$38,X                   ; 462A a78838
        LDD    <$41,X                   ; 462D ec8841  tmp0 = pointer to the item
        STD    <tmp0                    ; 4630 dd00
        JSR    far_object_direction8    ; 4632 bdfb44  one of 8 directions towards the item
        STA    <<$0D,X                  ; 4635 a70d
        ANDA   #$80                     ; 4637 8480  $80-$FF = to the left: also the facing
        STA    <<3,X                    ; 4639 a703
b1_loc_463B
        LDA    <difficulty              ; 463B 9655
        LSLA                            ; 463D 48
        ADDA   #$18                     ; 463E 8b18  speed $18 + 2 * difficulty
        STA    <<$0E,X                  ; 4640 a70e
        JSR    ai_step                  ; 4642 bd446d
        LDD    <$41,X                   ; 4645 ec8841  where is it now
        STD    <tmp0                    ; 4648 dd00
        JSR    far_object_delta_xy      ; 464A bdfb4e  tmp0 side bits, tmp1 |dx|, tmp3 |dy|
        TST    <tmp1                    ; 464D 0d01
        BNE    b1_loc_4697              ; 464F 2646  more than 255 pixels away in x or y: keep the direction
        TST    <tmp3                    ; 4651 0d03
        BNE    b1_loc_4697              ; 4653 2642
        LDA    <tmp2                    ; 4655 9602  low bytes = distance in pixels
        LDB    <tmp4                    ; 4657 d604
        CMPA   #$14                     ; 4659 8114  reach: 20 in x, 4 in y
        BCC    b1_loc_467A              ; 465B 241d
        CMPB   #$04                     ; 465D c104
        BCC    b1_loc_4684              ; 465F 2423
        LDY    <$41,X                   ; 4661 10ae8841
        LDA    <$17,Y                   ; 4665 a6a817  item kind
        ANDA   #$0F                     ; 4668 840f
        BEQ    b1_loc_4674              ; 466A 2708  item kinds 0 and 4: state $16, all others: state $0D
        CMPA   #$04                     ; 466C 8104
        BEQ    b1_loc_4674              ; 466E 2704
        LDA    #$0D                     ; 4670 860d  state $0D = bends down and takes a small item
        BRA    b1_loc_4676              ; 4672 2002
b1_loc_4674
        LDA    #$16                     ; 4674 8616  state $16 = lifts a heavy item over the head
b1_loc_4676
        STA    <$1B,X                   ; 4676 a7881b  the state routine takes the item
        RTS                             ; 4679 39
b1_loc_467A
        CMPB   #$04                     ; 467A c104  close in y: straight in x
        BCC    b1_loc_4697              ; 467C 2419  neither row nor column reached: keep the direction
        LDA    <tmp0                    ; 467E 9600  b0 = item on the left
        ANDA   #$01                     ; 4680 8401
        BRA    b1_loc_468B              ; 4682 2007
b1_loc_4684
        LDA    <tmp0                    ; 4684 9600  close in x: straight in y
        LSRA                            ; 4686 44
        ANDA   #$01                     ; 4687 8401  b1 = item at lower y: entries 2 and 3
        ADDA   #$02                     ; 4689 8b02
b1_loc_468B
        LDY    #fetch_directions        ; 468B 108e469b
        LDB    A,Y                      ; 468F e6a6
        STB    <<$0D,X                  ; 4691 e70d
        ANDB   #$80                     ; 4693 c480  facing; $00 and $80 (up, down) turn it as well
        STB    <<3,X                    ; 4695 e703
b1_loc_4697
        JSR    target_item_check        ; 4697 bd5dfc  forget the item if somebody else took it
        RTS                             ; 469A 39

* Direction when level in one axis: right, left, up, down
fetch_directions
        FCB    $40,$C0,$00,$80          ; 469B

* AI mode 4: stand still while the target is busy (hit, on the ground, holding ...), then approach. With two players in the game turn to the other one at once.
ai_mode4_wait
        LDY    target_obj               ; 469F 10be0e4b
        LDA    <$1B,Y                   ; 46A3 a6a81b  state of the target
        ANDA   #$3F                     ; 46A6 843f
        CMPA   #$00                     ; 46A8 8100
        BEQ    b1_loc_46C0              ; 46AA 2714  0 = walks or stands: go
        CMPA   #$0A                     ; 46AC 810a
        BEQ    b1_loc_46C0              ; 46AE 2710  $0A = held from behind: go, an easy victim
        LDA    <player_mask             ; 46B0 9629
        ANDA   #$03                     ; 46B2 8403
        CMPA   #$03                     ; 46B4 8103
        BNE    b1_loc_46C8              ; 46B6 2610  one player: wait
        LDA    <$14,X                   ; 46B8 a68814
        EORA   #$40                     ; 46BB 8840  b6 of +$14 = target is player 2
        STA    <$14,X                   ; 46BD a78814
b1_loc_46C0
        LDA    #$00                     ; 46C0 8600  mode 0 and one step in the old direction
        STA    <$38,X                   ; 46C2 a78838
        JSR    ai_step                  ; 46C5 bd446d
b1_loc_46C8
        RTS                             ; 46C8 39

* AI mode 5: do not move, only the attack decisions. No code sets this mode.
ai_mode5_attack_only
        JSR    far_enemy_attack_execute ; 46C9 bdfb8a  the mode is never set, so this code never runs
        BCS    b1_loc_46D1              ; 46CC 2503  attack started
        JSR    ai_try_state4            ; 46CE bd5b07
b1_loc_46D1
        RTS                             ; 46D1 39

* AI mode 6: walk round the target to its other side: out of the row, along x, past the target, back into the row. In: X enemy.
* +$50 = step (b7 = step initialised), +$4F = calls in step 0. Set for rank 1.
ai_mode6_circle
        LDY    target_obj               ; 46D2 10be0e4b
        LDA    <$1B,Y                   ; 46D6 a6a81b  state of the target
        ANDA   #$3F                     ; 46D9 843f
        CMPA   #$0A                     ; 46DB 810a
        BNE    b1_loc_46E5              ; 46DD 2606  target held ($0A): may end the mode at once
        JSR    ai_hold_followup         ; 46DF bd599a
        BCC    b1_loc_46E5              ; 46E2 2401
        RTS                             ; 46E4 39  the helper has chosen mode 0, 1 or 2
b1_loc_46E5
        LDA    <$38,X                   ; 46E5 a68838
        BMI    b1_loc_46FC              ; 46E8 2b12  initialised
        CLR    <$4F,X                   ; 46EA 6f884f  start with step 0
        CLR    <$50,X                   ; 46ED 6f8850
        LDA    <$38,X                   ; 46F0 a68838
        ORA    #$80                     ; 46F3 8a80
        STA    <$38,X                   ; 46F5 a78838
        LDA    #$10                     ; 46F8 8610  speed $10
        STA    <<$0E,X                  ; 46FA a70e
b1_loc_46FC
        LDA    <$50,X                   ; 46FC a68850  run the step
        LDY    #circle_step_tbl         ; 46FF 108e4708
        ANDA   #$0F                     ; 4703 840f
        LSLA                            ; 4705 48
        JMP    [A,Y]                    ; 4706 6eb6

* Steps of mode 6
circle_step_tbl
        FDB    circle_0_leave_row       ; 4708
        FDB    circle_1_to_target       ; 470A
        FDB    circle_2_past_target     ; 470C
        FDB    circle_3_back_to_row     ; 470E

* Step 0: 8 calls away from the row of the target, less when something is in the way. An obstacle exactly in the eighth call makes step 1 walk
* in depth instead of x (b1:474C).
circle_0_leave_row
        LDA    <$50,X                   ; 4710 a68850  b7 set: direction is chosen
        BMI    b1_loc_4723              ; 4713 2b0e
        ORA    #$80                     ; 4715 8a80
        STA    <$50,X                   ; 4717 a78850
        JSR    heading_to_target_y      ; 471A bd5160  up or down towards the target
        LDA    <<$0D,X                  ; 471D a60d  away from the target
        EORA   #$80                     ; 471F 8880
        STA    <<$0D,X                  ; 4721 a70d
b1_loc_4723
        LDA    #$10                     ; 4723 8610
        STA    <<$0E,X                  ; 4725 a70e
        INC    <$4F,X                   ; 4727 6c884f  calls so far
        LDA    <$4F,X                   ; 472A a6884f
        CMPA   #$08                     ; 472D 8108
        BCS    b1_loc_4736              ; 472F 2505  fewer than 8
        LDA    #$01                     ; 4731 8601  step 1
        STA    <$50,X                   ; 4733 a78850
b1_loc_4736
        JSR    obj_move_collide         ; 4736 bd529f  step without look-ahead
        JSR    far_enemy_face_target    ; 4739 bdf93c
        JSR    far_walk_animate         ; 473C bdfc1e
        JSR    move_is_blocked          ; 473F bd475e
        BCC    b1_loc_4757              ; 4742 2413  way is clear: the uncorrected position is right
        JSR    obj_move_undo            ; 4744 bd531e  back to the old position
        LDA    <$50,X                   ; 4747 a68850  b7 clear = step 1 was set in this very call (eighth call)
        BMI    b1_loc_4758              ; 474A 2b0c
        ORA    #$80                     ; 474C 8a80  step 1 counts as initialised, so it keeps the y direction set below
        STA    <$50,X                   ; 474E a78850
        LDA    <<$0D,X                  ; 4751 a60d  round: back towards the row
        EORA   #$80                     ; 4753 8880
        STA    <<$0D,X                  ; 4755 a70d
b1_loc_4757
        RTS                             ; 4757 39
b1_loc_4758
        LDA    #$01                     ; 4758 8601  obstacle during step 0: at once to step 1
        STA    <$50,X                   ; 475A a78850
        RTS                             ; 475D 39

* Result of the last step. In: collision results. Out: carry set = zone or special floor, a side blocked, or no floor (edge). A changed.
move_is_blocked
        LDA    col_surface              ; 475E b60b4a
        BNE    b1_loc_4774              ; 4761 2611  any code: hole, belt, trap, ladder ...
        LDA    col_blocked              ; 4763 b60b4b
        ANDA   #$0F                     ; 4766 840f
        BNE    b1_loc_4774              ; 4768 260a  wall
        LDA    col_floor                ; 476A b60b4d  ordinary floor under the feet
        ANDA   #$F0                     ; 476D 84f0
        BEQ    b1_loc_4774              ; 476F 2703  no floor
        ANDCC  #$FE                     ; 4771 1cfe
        RTS                             ; 4773 39
b1_loc_4774
        ORCC   #$01                     ; 4774 1a01
        RTS                             ; 4776 39

* Step 1: walk in x until less than 5 pixels from the target's x. Blocked: mode 0.
circle_1_to_target
        LDA    <$50,X                   ; 4777 a68850
        BMI    b1_loc_4793              ; 477A 2b17  initialised
        ORA    #$80                     ; 477C 8a80
        STA    <$50,X                   ; 477E a78850
        JSR    heading_to_target_x      ; 4781 bd512b
        LDA    <$38,X                   ; 4784 a68838
        ANDA   #$30                     ; 4787 8430  b5/b4 of +$38 could prescribe the direction; nothing sets them while mode 6 runs
        BEQ    b1_loc_4793              ; 4789 2708
        LSLA                            ; 478B 48  not reached. b5 set gives $C0 (left), b4 alone $40 (right)
        LSLA                            ; 478C 48
        ANDA   #$80                     ; 478D 8480
        ORA    #$40                     ; 478F 8a40  $40 or $C0
        STA    <<$0D,X                  ; 4791 a70d
b1_loc_4793
        LDA    #$10                     ; 4793 8610
        STA    <<$0E,X                  ; 4795 a70e
        JSR    obj_move_collide         ; 4797 bd529f  one step without look-ahead
        JSR    far_enemy_face_target    ; 479A bdf93c
        JSR    far_walk_animate         ; 479D bdfc1e
        JSR    move_is_blocked          ; 47A0 bd475e  carry set = obstacle
        BCC    b1_loc_47AB              ; 47A3 2406  free
        CLR    <$38,X                   ; 47A5 6f8838  obstacle: give up, approach directly
        JSR    obj_move_undo            ; 47A8 bd531e
b1_loc_47AB
        JSR    target_faces_enemy       ; 47AB bd5b90
        BEQ    b1_loc_47B8              ; 47AE 2708  target looks at this enemy: go on past it
        JSR    rank0_same_side          ; 47B0 bd5bb6  target looks away and rank 0 stands on the other side: finished, mode 0
        BEQ    b1_loc_47B8              ; 47B3 2703
        CLR    <$38,X                   ; 47B5 6f8838
b1_loc_47B8
        LDA    target_dx                ; 47B8 b60e48  distance in x
        CMPA   #$05                     ; 47BB 8105  level with it
        BCC    b1_loc_47C4              ; 47BD 2405
        LDA    #$02                     ; 47BF 8602  step 2
        STA    <$50,X                   ; 47C1 a78850
b1_loc_47C4
        LDA    <<4,X                    ; 47C4 a604  x below 0: turn right
        CMPA   #$FF                     ; 47C6 81ff
        BNE    b1_loc_47CE              ; 47C8 2604  no
        LDA    #$40                     ; 47CA 8640  not seen in play: x stays at $20 and above (b1:52CB)
        STA    <<$0D,X                  ; 47CC a70d
b1_loc_47CE
        RTS                             ; 47CE 39

* Step 2: go on in the same direction until 32 pixels past the target. Blocked: mode 0, but the step is not undone.
circle_2_past_target
        LEAS   <<-1,S                   ; 47CF 327f
        LDA    #$10                     ; 47D1 8610
        STA    <<$0E,X                  ; 47D3 a70e
        JSR    obj_move_collide         ; 47D5 bd529f
        JSR    far_enemy_face_target    ; 47D8 bdf93c
        JSR    far_walk_animate         ; 47DB bdfc1e
        JSR    move_is_blocked          ; 47DE bd475e
        BCC    b1_loc_47E6              ; 47E1 2403
        CLR    <$38,X                   ; 47E3 6f8838  obstacle: mode 0
b1_loc_47E6
        LDA    target_dx                ; 47E6 b60e48
        CMPA   #$08                     ; 47E9 8108  less than 8 pixels away
        BCS    b1_loc_4806              ; 47EB 2519  still passing it
        JSR    target_faces_enemy       ; 47ED bd5b90
        BNE    b1_loc_47FA              ; 47F0 2608  it looks away: go on
        JSR    rank0_same_side          ; 47F2 bd5bb6  target looks this way and rank 0 is on this side: mode 0
        BNE    b1_loc_47FA              ; 47F5 2603
        CLR    <$38,X                   ; 47F7 6f8838  the side is free of the nearest enemy: attack from here
b1_loc_47FA
        LDA    target_dx                ; 47FA b60e48  distance beyond the target
        CMPA   #$20                     ; 47FD 8120
        BCS    b1_loc_4806              ; 47FF 2505  not far enough yet
        LDA    #$03                     ; 4801 8603  step 3
        STA    <$50,X                   ; 4803 a78850
b1_loc_4806
        LDA    <<4,X                    ; 4806 a604  x below 0, as in step 1
        CMPA   #$FF                     ; 4808 81ff
        BNE    b1_loc_4810              ; 480A 2604
        LDA    #$40                     ; 480C 8640
        STA    <<$0D,X                  ; 480E a70d
b1_loc_4810
        LEAS   <<1,S                    ; 4810 3261
        RTS                             ; 4812 39

* Step 3: return to the row of the target. Ends in mode 0 when it looks this way; otherwise the enemy keeps walking into the row until mode 6 is chosen anew.
circle_3_back_to_row
        LEAS   <<-1,S                   ; 4813 327f
        JSR    ai_hold_followup         ; 4815 bd599a  the target may hold or be held now
        BCS    b1_loc_4858              ; 4818 253e  mode changed
        LDA    <$50,X                   ; 481A a68850
        BMI    b1_loc_4827              ; 481D 2b08  initialised
        ORA    #$80                     ; 481F 8a80
        STA    <$50,X                   ; 4821 a78850
        JSR    heading_to_target_y      ; 4824 bd5160  up or down, towards the target
b1_loc_4827
        LDA    #$10                     ; 4827 8610
        STA    <<$0E,X                  ; 4829 a70e
        JSR    obj_move_collide         ; 482B bd529f
        JSR    far_enemy_face_target    ; 482E bdf93c
        JSR    far_walk_animate         ; 4831 bdfc1e
        JSR    move_is_blocked          ; 4834 bd475e
        BCC    b1_loc_483F              ; 4837 2406
        CLR    <$38,X                   ; 4839 6f8838  obstacle: mode 0
        JSR    obj_move_undo            ; 483C bd531e
b1_loc_483F
        LDA    target_dy                ; 483F b60e49
        CMPA   #$04                     ; 4842 8104
        BCC    b1_loc_4858              ; 4844 2412  not within 4 of the row yet
        JSR    target_faces_enemy       ; 4846 bd5b90
        BNE    b1_loc_484E              ; 4849 2603  it still shows its back: stay in this mode
        CLR    <$38,X                   ; 484B 6f8838  in the row and in front of it: attack from here
b1_loc_484E
        LDA    target_dy                ; 484E b60e49
        CMPA   #$20                     ; 4851 8120
        BCS    b1_loc_4858              ; 4853 2503  never true, dy is below 4 here
        CLR    <$38,X                   ; 4855 6f8838  not reached, see b1:4853
b1_loc_4858
        LEAS   <<1,S                    ; 4858 3261
        RTS                             ; 485A 39

* AI mode 7 (ranks 2-4): hold a distance that depends on the rank: come closer, stand, or move away.
ai_mode7_keep_distance
        JSR    ai_rank2_attack          ; 485B bd59eb
        BCC    b1_loc_4861              ; 485E 2401  no reason to join in
        RTS                             ; 4860 39  not reached: the helper never sets carry, because it compares +$39 with its b7 set (b1:59F0)
b1_loc_4861
        JSR    heading_to_target_x      ; 4861 bd512b
        LDA    <$39,X                   ; 4864 a68839
        ANDA   #$7F                     ; 4867 847f
        LDB    target_dx                ; 4869 f60e48  distance in x only, depth does not count
        LDY    #keep_distance_tbl       ; 486C 108e4883
        LSLA                            ; 4870 48  4 bytes per rank
        LSLA                            ; 4871 48
        INCA                            ; 4872 4c
        CMPB   A,Y                      ; 4873 e1a6
        BCC    b1_loc_487F              ; 4875 2408  not nearer than byte 1: approach
        INCA                            ; 4877 4c
        CMPB   A,Y                      ; 4878 e1a6
        BCC    b1_loc_4882              ; 487A 2406  not nearer than byte 2: stay
        JSR    heading_reverse          ; 487C bd513e  too near: away
b1_loc_487F
        JMP    ai_walk                  ; 487F 7e4466
b1_loc_4882
        RTS                             ; 4882 39

* By rank 0-5, distances in pixels: not read, approach from this |dx| on, stand down to this |dx|, not read. Mode 7 uses the rows of ranks 2, 3 and 4.
keep_distance_tbl
        FCB    $60,$38,$28,$2C          ; 4883
        FCB    $68,$40,$30,$30          ; 4887
        FCB    $60,$38,$28,$2C          ; 488B  rank 2: 40 to 55 pixels
        FCB    $68,$40,$30,$30          ; 488F  rank 3: 48 to 63
        FCB    $70,$48,$38,$34          ; 4893  rank 4: 56 to 71
        FCB    $78,$50,$40,$3C          ; 4897

* AI mode 8 (rank 5): walk away until 144 pixels from the target. Not seen in play: needs six enemies with the same target.
ai_mode8_retreat
        LDA    target_dx                ; 489B b60e48
        CMPA   #$90                     ; 489E 8190
        BCC    b1_loc_48B5              ; 48A0 2413  far enough: stand
        JSR    heading_to_target_x      ; 48A2 bd512b
        JSR    heading_reverse          ; 48A5 bd513e
        LDA    <difficulty              ; 48A8 9655
        LSLA                            ; 48AA 48
        ADDA   #$1A                     ; 48AB 8b1a  speed $1A + 2 * difficulty
        STA    <<$0E,X                  ; 48AD a70e
        JSR    ai_step                  ; 48AF bd446d  step with everything that belongs to it
        JSR    ai_wall_detour           ; 48B2 bd44b8  ai_step has asked this already; does no harm
b1_loc_48B5
        RTS                             ; 48B5 39

* AI modes 9 and $0A: change to mode 0, which runs from the next call on. The boss gets mode 9 at each decision.
ai_mode9_reset
        CLR    <$38,X                   ; 48B6 6f8838
        RTS                             ; 48B9 39

* AI mode $0B: the target lies on the ground (state 5): step back to 40 pixels + enemy index, then wait in mode 4.
ai_modeB_back_off
        LEAS   <<-1,S                   ; 48BA 327f
        LDY    target_obj               ; 48BC 10be0e4b
        LDA    <$1B,Y                   ; 48C0 a6a81b
        ANDA   #$3F                     ; 48C3 843f  state of the target
        CMPA   #$05                     ; 48C5 8105
        BNE    b1_loc_48E0              ; 48C7 2617  it gets up
        JSR    heading_to_target_x      ; 48C9 bd512b  away from it
        JSR    heading_reverse          ; 48CC bd513e
        JSR    ai_walk                  ; 48CF bd4466
        LDA    enemy_index              ; 48D2 b609f0  every enemy stops at a distance of its own
        ADDA   #$28                     ; 48D5 8b28
        STA    <tmp0                    ; 48D7 9700
        LDA    target_dx                ; 48D9 b60e48
        CMPA   <tmp0                    ; 48DC 9100
        BCS    b1_loc_48E5              ; 48DE 2505  not there yet
b1_loc_48E0
        LDA    #$04                     ; 48E0 8604  mode 4 = wait
        STA    <$38,X                   ; 48E2 a78838
b1_loc_48E5
        LEAS   <<1,S                    ; 48E5 3261
        RTS                             ; 48E7 39

* AI mode $0C: the boss is gone, the rest of the gang flees and is removed. The stage ends when enemy_count is 0 ($83E6).
* Missions 0-2: down to a fixed y, then to the left edge. Mission 3: through the door the boss came out of.
ai_modeC_leave
        LDA    <mission                 ; 48E8 9636
        CMPA   #$03                     ; 48EA 8103
        BEQ    b1_loc_493C              ; 48EC 274e
        LDA    #$80                     ; 48EE 8680  missions 0-2: walk down to a fixed y, then left
        STA    <<$0D,X                  ; 48F0 a70d
        LDA    <$16,X                   ; 48F2 a68816  marks the enemy as fleeing
        ORA    #$08                     ; 48F5 8a08  b3 of +$16: only cleared again when it is hit (A72E), no code tests it
        STA    <$16,X                   ; 48F7 a78816
        LDA    <difficulty              ; 48FA 9655  normal walking speed
        LSLA                            ; 48FC 48
        ADDA   #$0E                     ; 48FD 8b0e
        STA    <<$0E,X                  ; 48FF a70e
        LDA    <mission                 ; 4901 9636  y limit of the mission
        LDY    #leave_y_tbl             ; 4903 108e49c3
        LSLA                            ; 4907 48
        LDD    A,Y                      ; 4908 eca6
        CMPD   <<6,X                    ; 490A 10a306
        BCS    b1_loc_4913              ; 490D 2504  y above the limit: keep on down
        LDA    #$C0                     ; 490F 86c0  direction $C0 = left
        STA    <<$0D,X                  ; 4911 a70d
b1_loc_4913
        JSR    enemy_look_ahead         ; 4913 bd532c
        BCS    b1_loc_4921              ; 4916 2509  jumps over an obstacle: no step in this call
        JSR    obj_move_collide         ; 4918 bd529f
        JSR    far_enemy_face_target    ; 491B bdf93c
        JSR    far_walk_animate         ; 491E bdfc1e
b1_loc_4921
        LDD    <cam_x                   ; 4921 dc3c  wraps for cam_x below $10 (then all go at once), but no boss stands there
        ADDD   #$FFF0                   ; 4923 c3fff0  more than $10 left of the picture
        CMPD   <<4,X                    ; 4926 10a304
        BCS    b1_loc_493B              ; 4929 2510  still visible
        JSR    held_item_remove         ; 492B bd49c9  the item goes with him
        CLR    ,X                       ; 492E 6f84  record free
        DEC    enemy_count              ; 4930 7a09ef
        LDA    <$45,X                   ; 4933 a68845
        BEQ    b1_loc_493B              ; 4936 2703  +$45 not 0: counted separately
        DEC    enemy_flag45_n           ; 4938 7a0ab5  only for enemies that came from outside the picture; not seen in play
b1_loc_493B
        RTS                             ; 493B 39
b1_loc_493C
        LEAS   <<-3,S                   ; 493C 327d  the last boss dies after his gang in normal play: this part was seen only with stage_flags forced to $C0
        LDA    gate_flags               ; 493E b60aec
        BITA   #$40                     ; 4941 8540  b6 = the door moves: wait
        BNE    b1_loc_494E              ; 4943 2609
        BITA   #$01                     ; 4945 8501
        BNE    b1_loc_494E              ; 4947 2605  b0 = open already
        ORA    #$80                     ; 4949 8a80  b7 of gate_flags = start request: open the door
        STA    gate_flags               ; 494B b70aec
b1_loc_494E
        LDA    #$10                     ; 494E 8610  speed $10
        STA    <<$0E,X                  ; 4950 a70e
        LDA    #$40                     ; 4952 8640  $40 = right
        STA    ,S                       ; 4954 a7e4
        LDD    <<4,X                    ; 4956 ec04
        CMPD   #$1AD0                   ; 4958 10831ad0  towards x = $1AD0
        BCS    b1_loc_4962              ; 495C 2504
        LDA    #$C0                     ; 495E 86c0  $C0 = left
        STA    ,S                       ; 4960 a7e4
b1_loc_4962
        LDA    ,S                       ; 4962 a6e4
        STA    <<$0D,X                  ; 4964 a70d
        LDD    <<4,X                    ; 4966 ec04  distance to the door
        SUBD   #$1AD0                   ; 4968 831ad0
        BPL    b1_loc_4974              ; 496B 2a07  positive
        STD    ,S                       ; 496D ede4  negate by 0 - value; the direction byte at S+0 is not needed any more
        LDD    #$0000                   ; 496F cc0000
        SUBD   ,S                       ; 4972 a3e4
b1_loc_4974
        CMPD   #$0008                   ; 4974 10830008
        BCC    b1_loc_49A6              ; 4978 242c  less than 8 from the door in x
        CLRB                            ; 497A 5f
        LDA    gate_flags               ; 497B b60aec
        BITA   #$40                     ; 497E 8540
        BNE    b1_loc_4988              ; 4980 2606  door moves: stand still
        BITA   #$01                     ; 4982 8501  wait in front of it until b0 is set
        BEQ    b1_loc_4988              ; 4984 2702
        LDB    #$10                     ; 4986 c610
b1_loc_4988
        STB    <<$0E,X                  ; 4988 e70e  speed 0 or $10
        LDA    #$00                     ; 498A 8600  up through the door
        STA    <<$0D,X                  ; 498C a70d
        LDD    <<6,X                    ; 498E ec06  depth
        CMPD   #$00A8                   ; 4990 108300a8  y = $A8: gone
        BCS    b1_loc_49A6              ; 4994 2510  not through yet
        JSR    held_item_remove         ; 4996 bd49c9
        CLR    ,X                       ; 4999 6f84
        DEC    enemy_count              ; 499B 7a09ef
        LDA    <$45,X                   ; 499E a68845
        BEQ    b1_loc_49A6              ; 49A1 2703
        DEC    enemy_flag45_n           ; 49A3 7a0ab5
b1_loc_49A6
        TST    enemy_count              ; 49A6 7d09ef  the last one is through:
        BNE    b1_loc_49B7              ; 49A9 260c
        LDA    gate_flags               ; 49AB b60aec  b0 = open
        BITA   #$01                     ; 49AE 8501
        BEQ    b1_loc_49B7              ; 49B0 2705
        ORA    #$80                     ; 49B2 8a80  the next request closes it (b0:5670 toggles b0)
        STA    gate_flags               ; 49B4 b70aec
b1_loc_49B7
        JSR    far_object_move          ; 49B7 bdfb58  step without collision
        JSR    far_enemy_face_target    ; 49BA bdf93c
        JSR    far_walk_animate         ; 49BD bdfc1e
        LEAS   <<3,S                    ; 49C0 3263
        RTS                             ; 49C2 39

* y at which the enemies of missions 0-2 turn left
leave_y_tbl
        FDB    $0120                    ; 49C3
        FDB    $0103                    ; 49C5
        FDB    $00F0                    ; 49C7

* Delete the item in the hand of enemy X and count it off. Called for enemies that flee (mode $0C). All registers kept.
held_item_remove
        PSHS   U,Y,B,A                  ; 49C9 3466
        LDA    <$21,X                   ; 49CB a68821  item code
        BEQ    b1_loc_49FB              ; 49CE 272b  empty hands

* FIX whip_flee: the pointer to the item is loaded before the test, so the whip is freed as well.
        LDU    <$41,X                   ; 49D0 ee8841  U = the item
        CMPA   #$07                     ; 49D3 8107  code 7 = whip
        BCC    b1_loc_49EA              ; 49D5 2413
        LDY    #item_count_offsets      ; 49D7 108e49fd
        LDA    A,Y                      ; 49DB a6a6  by item code; codes 4 and 5 are exchanged (bug): 4 = dynamite lowers item4_n, 5 = kind 4 lowers item5_free_n
        CMPA   #$FF                     ; 49DD 81ff
        BEQ    b1_loc_49EA              ; 49DF 2709  $FF = no counter
        LDY    #item_count_ptrs         ; 49E1 108e4a04  pointer list
        LDY    A,Y                      ; 49E5 10aea6
        DEC    ,Y                       ; 49E8 6aa4  no test for 0: a carried knife is not counted as free, so item6_free_n can become $FF (bug)
b1_loc_49EA
        LDD    #$0000                   ; 49EA cc0000
        STA    ,U                       ; 49ED a7c4  item: flags, holder and energy, +$16 cleared
        STD    <$1F,U                   ; 49EF edc81f
        STA    <$16,U                   ; 49F2 a7c816
        STD    <$41,X                   ; 49F5 ed8841  enemy: no item
        STA    <$21,X                   ; 49F8 a78821
b1_loc_49FB
        PULS   A,B,Y,U,PC               ; 49FB 35e6

* Offset into item_count_ptrs, $FF = not counted. Index at b1:49DB: item code +$21 (1 knife, 3 kind 0, 4 dynamite, 5 kind 4, 6 kind 3).
* b1:60BC uses the same table with the item kind +$17 as index, which fits only kinds 4 and 5. The correct table by kind is b5:734B.
item_count_offsets
        FCB    $FF,$00,$FF,$04,$06,$02,$08 ; 49FD  code 0 none, 1, 2 not counted, 3, 4, 5, 6

* Counters: item6_free_n, item5_free_n, item0_n, item4_n, item3_n
item_count_ptrs
        FDB    $0E37,$0E38,$0E39,$0E3A,$0E3B ; 4A04

* AI modes $0D and $0E: walk on in the direction set by the wall or edge check for a few calls, then mode 0. No code sets $0D.
* +$52 = detours in a row, +$54 = calls left.
ai_modeE_detour
        LDA    <$38,X                   ; 4A0E a68838
        BMI    b1_loc_4A46              ; 4A11 2b33  initialised
        ORA    #$80                     ; 4A13 8a80
        STA    <$38,X                   ; 4A15 a78838
        INC    <$52,X                   ; 4A18 6c8852  number of detours, every fourth one bends the direction at random
        LDA    <$52,X                   ; 4A1B a68852
        CMPA   #$04                     ; 4A1E 8104
        BCS    b1_loc_4A36              ; 4A20 2514  first to third: keep the direction, A = 1-3
        CLR    <$52,X                   ; 4A22 6f8852
        JSR    far_random               ; 4A25 bdfb76

* FIX detour: the random number is spread as before, but the counter below gets the value of the table.
        TFR    A,B                      ; 4A28 1f89
        ANDB   #$0F                     ; 4A2A c40f  0-15
        TSTA                            ; 4A2C 4d  b7 = sign
        BPL    b1_loc_4A30              ; 4A2D 2a01
        NEGB                            ; 4A2F 50
b1_loc_4A30
        ADDB   <<$0D,X                  ; 4A30 eb0d
        STB    <<$0D,X                  ; 4A32 e70d  direction bent
        CLRA                            ; 4A34 4f  A = 0: first entry of the table
        NOP                             ; 4A35 12
b1_loc_4A36
        LDY    #detour_times            ; 4A36 108e4a76  24, 16, 8, 2 calls were meant
        LDA    A,Y                      ; 4A3A a6a6  FIX detour: value to A, which is stored: 24, 16, 8 or 2 steps
        STA    <$54,X                   ; 4A3C a78854
        LDB    <difficulty              ; 4A3F d655  normal speed
        LSLB                            ; 4A41 58
        ADDB   #$0E                     ; 4A42 cb0e
        STB    <<$0E,X                  ; 4A44 e70e
b1_loc_4A46
        DEC    <$54,X                   ; 4A46 6a8854  calls left
        BEQ    b1_loc_4A59              ; 4A49 270e
        LDA    target_dx                ; 4A4B b60e48  the target decides: near in x or 20 and more off in depth ends the detour
        CMPA   #$14                     ; 4A4E 8114
        BCS    b1_loc_4A59              ; 4A50 2507  near in x or far in y: ends early
        LDA    target_dy                ; 4A52 b60e49  distance in depth
        CMPA   #$14                     ; 4A55 8114
        BCS    b1_loc_4A5E              ; 4A57 2505
b1_loc_4A59
        LDA    #$00                     ; 4A59 8600  mode 0
        STA    <$38,X                   ; 4A5B a78838
b1_loc_4A5E
        JSR    enemy_look_ahead         ; 4A5E bd532c
        BCS    b1_loc_4A75              ; 4A61 2512  has jumped
        JSR    obj_move_collide         ; 4A63 bd529f
        JSR    far_enemy_face_target    ; 4A66 bdf93c
        JSR    far_walk_animate         ; 4A69 bdfc1e
        JSR    enemy_wall_react         ; 4A6C bd5486  edge check
        JSR    far_enemy_mode_f_check   ; 4A6F bdfba8  ladder of mission 2
        JSR    far_enemy_try_ladder     ; 4A72 bdfb9e
b1_loc_4A75
        RTS                             ; 4A75 39

* Never used, see b1:4A3A
detour_times
        FCB    $18,$10,$08,$02          ; 4A76

* AI mode $0F, mission 2 section 1: follow the players down to the ladder at x = $1000-$101F, then climb down. Set by b5:6D5B.
* Not seen in play. Needs cam_x from $1100 on, nobody on a ladder, and an enemy in state 0 with b3 of +$31 still set: only after it fell off a ladder.
ai_modeF_go_to_ladder
        LEAS   <<-2,S                   ; 4A7A 327e
        LDA    #$40                     ; 4A7C 8640  $40 = right
        STA    <tmp0                    ; 4A7E 9700
        LDD    <<4,X                    ; 4A80 ec04
        CMPD   #$1000                   ; 4A82 10831000  not at the x of the ladder yet
        BCS    b1_loc_4A92              ; 4A86 250a
        CMPD   #$1020                   ; 4A88 10831020
        BCS    b1_loc_4AA5              ; 4A8C 2517  at the ladder
        LDA    #$C0                     ; 4A8E 86c0  $C0 = left
        STA    <tmp0                    ; 4A90 9700
b1_loc_4A92
        LDA    <tmp0                    ; 4A92 9600  walk in x, speed $10, no wall or edge check
        STA    <<$0D,X                  ; 4A94 a70d
        LDA    #$10                     ; 4A96 8610
        STA    <<$0E,X                  ; 4A98 a70e
        JSR    obj_move_collide         ; 4A9A bd529f
        JSR    far_enemy_face_target    ; 4A9D bdf93c
        JSR    far_walk_animate         ; 4AA0 bdfc1e
        BRA    b1_loc_4AE7              ; 4AA3 2042
b1_loc_4AA5
        LDA    #$80                     ; 4AA5 8680  direction down (-y)
        STA    <<$0D,X                  ; 4AA7 a70d
        LDA    #$10                     ; 4AA9 8610
        STA    <<$0E,X                  ; 4AAB a70e
        JSR    obj_move_collide         ; 4AAD bd529f
        JSR    far_enemy_face_target    ; 4AB0 bdf93c  as in the other branch
        JSR    far_walk_animate         ; 4AB3 bdfc1e
        LDA    col_surface              ; 4AB6 b60b4a  what the feet touch now
        CMPA   #$03                     ; 4AB9 8103  surface 3, or no floor of the special kind below
        BEQ    b1_loc_4AC4              ; 4ABB 2707  surface 3 = rock face: climb
        LDA    col_floor                ; 4ABD b60b4d
        ANDA   #$F0                     ; 4AC0 84f0
        BEQ    b1_loc_4AE7              ; 4AC2 2723  still on the floor: walk on
b1_loc_4AC4
        LDA    #$03                     ; 4AC4 8603  over the edge, or at the rock face
        STA    <$37,X                   ; 4AC6 a78837  climb phase 3 = down
        LDA    #$12                     ; 4AC9 8612  state $12
        STA    <$1B,X                   ; 4ACB a7881b
        LDA    <$31,X                   ; 4ACE a68831
        ORA    #$10                     ; 4AD1 8a10  b4 of +$31 = climbing
        STA    <$31,X                   ; 4AD3 a78831
        LDY    #player1                 ; 4AD6 108e03a2  whom to follow: player 1, or player 2 if player 1 is out
        LDA    ,Y                       ; 4ADA a6a4  FIX ladder_p2: is player 1 in the game, else player 2
        ANDA   #$C0                     ; 4ADC 84c0
        BNE    b1_loc_4AE3              ; 4ADE 2603
        LEAY   <$5E,Y                   ; 4AE0 31a85e  player 1 is out: player 2
b1_loc_4AE3
        STY    <$2D,X                   ; 4AE3 10af882d  whom to follow
b1_loc_4AE7
        LDA    p1_climb_flags           ; 4AE7 b603d3  b3 = on a ladder
        ORA    p2_climb_flags           ; 4AEA ba0431
        ANDA   #$08                     ; 4AED 8408  a player is on a ladder: mode 0
        BEQ    b1_loc_4AF4              ; 4AEF 2703
        CLR    <$38,X                   ; 4AF1 6f8838
b1_loc_4AF4
        LEAS   <<2,S                    ; 4AF4 3262
        RTS                             ; 4AF6 39
