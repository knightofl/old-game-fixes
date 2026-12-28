* bank5_b5_attacks - starts at $735C

* An attack begins (state 7 or 8 without b7, $A8E5): load its delay into +$3F and mark it as loaded (+$3E b7). Enemy types 3 and $0A turn
* their back to the target for the backward attacks 4 and $13. In: X enemy, +$1E attack number. All registers kept but CC.
attack_prepare
        PSHS   Y,X,B,A                  ; 735C 3436
        LDY    #attack_delay_types      ; 735E 108e73a9
        LDA    <<1,X                    ; 7362 a601  type
        CMPA   #$22                     ; 7364 8122  types $22 and up use entries 9 and up
        BCS    b5_loc_736A              ; 7366 2502
        SUBA   #$17                     ; 7368 8017
b5_loc_736A
        SUBA   #$02                     ; 736A 8002  first enemy type is 2
        LSLA                            ; 736C 48
        LDY    A,Y                      ; 736D 10aea6  table of the type
        LDA    <mission                 ; 7370 9636  mission
        LSLA                            ; 7372 48
        LDY    A,Y                      ; 7373 10aea6  table of the mission
        LDA    <$1E,X                   ; 7376 a6881e  attack number
        LDA    A,Y                      ; 7379 a6a6
        STA    <$3F,X                   ; 737B a7883f  +$3F = calls to wait, 1 = none
        LDA    <$3E,X                   ; 737E a6883e
        ORA    #$80                     ; 7381 8a80  b7 = loaded; attack_wait clears it
        STA    <$3E,X                   ; 7383 a7883e
        LDA    <<1,X                    ; 7386 a601  type
        CMPA   #$03                     ; 7388 8103  types 3 and $0A do attacks 4 and $13 with the back to the target
        BEQ    b5_loc_7390              ; 738A 2704
        CMPA   #$0A                     ; 738C 810a  type $0A
        BNE    b5_loc_73A7              ; 738E 2617
b5_loc_7390
        LDA    <$1E,X                   ; 7390 a6881e
        CMPA   #$04                     ; 7393 8104  attack 4: strike backwards
        BEQ    b5_loc_739B              ; 7395 2704
        CMPA   #$13                     ; 7397 8113  attack $13: jump and turn
        BNE    b5_loc_73A7              ; 7399 260c
b5_loc_739B
        LDA    <<3,X                    ; 739B a603
        EORA   #$80                     ; 739D 8880  turn round
        STA    <<3,X                    ; 739F a703
        LDA    <<2,X                    ; 73A1 a602
        EORA   #$80                     ; 73A3 8880  and the picture with it
        STA    <<2,X                    ; 73A5 a702
b5_loc_73A7
        PULS   A,B,X,Y,PC               ; 73A7 35b6

* Calls (one per 2 passes) to wait before an attack starts: enemy type (2-$0A, then $22 and $23) -> mission 0-3 -> attack number +$1E.
* 1 = no delay. Only two attacks wait: attack 1 of type 8 and attack 5 of type 9, both the jump kick.
attack_delay_types
        FDB    attack_delays_02         ; 73A9  enemy type $02
        FDB    attack_delays_03         ; 73AB  enemy type $03
        FDB    attack_delays_04         ; 73AD  enemy type $04
        FDB    attack_delays_05         ; 73AF  enemy type $05
        FDB    attack_delays_06         ; 73B1  enemy type $06
        FDB    attack_delays_07         ; 73B3  enemy type $07
        FDB    attack_delays_08         ; 73B5  enemy type $08
        FDB    attack_delays_09         ; 73B7  enemy type $09
        FDB    attack_delays_0a         ; 73B9  enemy type $0A
        FDB    attack_delays_22         ; 73BB  enemy type $22
        FDB    attack_delays_23         ; 73BD  enemy type $23
attack_delays_02
        FDB    attack_delays_02_m0      ; 73BF
        FDB    attack_delays_02_m1      ; 73C1
        FDB    attack_delays_02_m2      ; 73C3
        FDB    attack_delays_02_m3      ; 73C5
attack_delays_03
        FDB    attack_delays_03_m0      ; 73C7
        FDB    attack_delays_03_m1      ; 73C9
        FDB    attack_delays_03_m2      ; 73CB
        FDB    attack_delays_03_m3      ; 73CD
attack_delays_04
        FDB    attack_delays_04_m0      ; 73CF
        FDB    attack_delays_04_m1      ; 73D1
        FDB    attack_delays_04_m2      ; 73D3
        FDB    attack_delays_04_m3      ; 73D5
attack_delays_05
        FDB    attack_delays_05_m0      ; 73D7
        FDB    attack_delays_05_m1      ; 73D9
        FDB    attack_delays_05_m2      ; 73DB
        FDB    attack_delays_05_m3      ; 73DD
attack_delays_06
        FDB    attack_delays_06_m0      ; 73DF
        FDB    attack_delays_06_m1      ; 73E1
        FDB    attack_delays_06_m2      ; 73E3
        FDB    attack_delays_06_m3      ; 73E5
attack_delays_07
        FDB    attack_delays_07_m0      ; 73E7
        FDB    attack_delays_07_m1      ; 73E9
        FDB    attack_delays_07_m2      ; 73EB
        FDB    attack_delays_07_m3      ; 73ED
attack_delays_08
        FDB    attack_delays_08_m0      ; 73EF
        FDB    attack_delays_08_m1      ; 73F1
        FDB    attack_delays_08_m2      ; 73F3
        FDB    attack_delays_08_m3      ; 73F5
attack_delays_09
        FDB    attack_delays_09_m0      ; 73F7
        FDB    attack_delays_09_m1      ; 73F9
        FDB    attack_delays_09_m2      ; 73FB
        FDB    attack_delays_09_m3      ; 73FD
attack_delays_0a
        FDB    attack_delays_0a_m0      ; 73FF
        FDB    attack_delays_0a_m1      ; 7401
        FDB    attack_delays_0a_m2      ; 7403
        FDB    attack_delays_0a_m3      ; 7405
attack_delays_22
        FDB    attack_delays_22_m0      ; 7407
        FDB    attack_delays_22_m1      ; 7409
        FDB    attack_delays_22_m2      ; 740B
        FDB    attack_delays_22_m3      ; 740D
attack_delays_23
        FDB    attack_delays_23_m0      ; 740F
        FDB    attack_delays_23_m1      ; 7411
        FDB    attack_delays_23_m2      ; 7413
        FDB    attack_delays_23_m3      ; 7415
attack_delays_02_m0
        FCB    $01,$01,$01,$01,$01      ; 7417
attack_delays_02_m1
        FCB    $01,$01,$01,$01,$01      ; 741C
attack_delays_02_m2
        FCB    $01,$01,$01,$01,$01      ; 7421
attack_delays_02_m3
        FCB    $01,$01,$01,$01,$01      ; 7426
attack_delays_03_m0
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 742B
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7435
attack_delays_03_m1
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 743F
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7449
attack_delays_03_m2
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7453
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 745D
attack_delays_03_m3
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7467
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7471
attack_delays_04_m0
        FCB    $01,$01,$01,$01          ; 747B
attack_delays_04_m1
        FCB    $01,$01,$01,$01          ; 747F
attack_delays_04_m2
        FCB    $01,$01,$01,$01          ; 7483
attack_delays_04_m3
        FCB    $01,$01,$01,$01          ; 7487
attack_delays_05_m0
        FCB    $01,$01,$01,$01          ; 748B
attack_delays_05_m1
        FCB    $01,$01,$01,$01          ; 748F
attack_delays_05_m2
        FCB    $01,$01,$01,$01          ; 7493
attack_delays_05_m3
        FCB    $01,$01,$01,$01          ; 7497
attack_delays_06_m0
        FCB    $01,$01,$01,$01,$01      ; 749B
attack_delays_06_m1
        FCB    $01,$01,$01,$01,$01      ; 74A0
attack_delays_06_m2
        FCB    $01,$01,$01,$01,$01      ; 74A5
attack_delays_06_m3
        FCB    $01,$01,$01,$01,$01      ; 74AA
attack_delays_07_m0
        FCB    $01,$01,$01,$01,$01      ; 74AF
attack_delays_07_m1
        FCB    $01,$01,$01,$01,$01      ; 74B4
attack_delays_07_m2
        FCB    $01,$01,$01,$01,$01      ; 74B9
attack_delays_07_m3
        FCB    $01,$01,$01,$01,$01      ; 74BE
attack_delays_08_m0
        FCB    $01,$10,$01,$01,$01,$01  ; 74C3  attack 1 (jump kick) waits 16 calls
attack_delays_08_m1
        FCB    $01,$10,$01,$01,$01,$01  ; 74C9  16 calls
attack_delays_08_m2
        FCB    $01,$0C,$01,$01,$01,$01  ; 74CF  12 calls
attack_delays_08_m3
        FCB    $01,$01,$01,$01,$01,$01  ; 74D5  no delay in the last mission
attack_delays_09_m0
        FCB    $01,$01,$01,$01,$01,$10  ; 74DB  attack 5 (jump kick) waits 16 calls
attack_delays_09_m1
        FCB    $01,$01,$01,$01,$01,$10  ; 74E1  16 calls
attack_delays_09_m2
        FCB    $01,$01,$01,$01,$01,$0C  ; 74E7  12 calls
attack_delays_09_m3
        FCB    $01,$01,$01,$01,$01,$01  ; 74ED  no delay in the last mission
attack_delays_0a_m0
        FCB    $01,$01,$01,$01,$01      ; 74F3
attack_delays_0a_m1
        FCB    $01,$01,$01,$01,$01      ; 74F8
attack_delays_0a_m2
        FCB    $01,$01,$01,$01,$01      ; 74FD
attack_delays_0a_m3
        FCB    $01,$01,$01,$01,$01      ; 7502
attack_delays_22_m0
        FCB    $01,$01,$01,$01,$01,$01  ; 7507
attack_delays_22_m1
        FCB    $01,$01,$01,$01,$01,$01  ; 750D
attack_delays_22_m2
        FCB    $01,$01,$01,$01,$01,$01  ; 7513
attack_delays_22_m3
        FCB    $01,$01,$01,$01,$01,$01  ; 7519
attack_delays_23_m0
        FCB    $01,$01,$01,$01,$01,$01  ; 751F
attack_delays_23_m1
        FCB    $01,$01,$01,$01,$01,$01  ; 7525
attack_delays_23_m2
        FCB    $01,$01,$01,$01,$01,$01  ; 752B
attack_delays_23_m3
        FCB    $01,$01,$01,$01,$01,$01  ; 7531

* Count the delay of an attack (+$3F). Out: C = 1 attack now; C = 0 wait, or give up because the target has gone out of reach.
* Called through $B806 from $A8E8 on every call of state 7 or 8 until the attack begins; with a running attack it is skipped.
attack_wait
        DEC    <$3F,X                   ; 7537 6a883f  calls left
        BEQ    b5_loc_7557              ; 753A 271b
        CLR    <<$0E,X                  ; 753C 6f0e  stand still
        LDA    target_dy                ; 753E b60e49
        CMPA   #$06                     ; 7541 8106  6 or more off in depth: out of reach
        BCC    b5_loc_754C              ; 7543 2407
        LDA    target_dx                ; 7545 b60e48
        CMPA   #$2C                     ; 7548 812c  $2C or more away across: out of reach
        BCS    b5_loc_7554              ; 754A 2508
b5_loc_754C
        LDA    #$00                     ; 754C 8600  target lost: idle state, AI mode 0
        STA    <$1B,X                   ; 754E a7881b  state 0 = free to act
        CLR    <$38,X                   ; 7551 6f8838  AI mode 0 = approach; +$3E keeps b7 and +$3F its rest, so the next attack goes on with this delay
b5_loc_7554
        ANDCC  #$FE                     ; 7554 1cfe  C = 0: not yet
        RTS                             ; 7556 39
b5_loc_7557
        CLR    <$3E,X                   ; 7557 6f883e  delay is over: forget the mark
        ORCC   #$01                     ; 755A 1a01  C = 1: start the attack
        RTS                             ; 755C 39

* Show a short flash where object X was hit by an ambusher of the last mission: item kind 8 in the first free item record. All registers kept.
spawn_item8
        PSHS   U,Y,X,DP,B,A             ; 755D 347e  B counts the records
        CLRB                            ; 755F 5f
        LDY    #items                   ; 7560 108e075b
b5_loc_7564
        LDA    ,Y                       ; 7564 a6a4  record in use
        BMI    b5_loc_7590              ; 7566 2b28
        LDA    #$80                     ; 7568 8680  no free record: nothing happens
        STA    ,Y                       ; 756A a7a4  active, motion mode 0
        LDA    #$08                     ; 756C 8608  kind 8
        STA    <$17,Y                   ; 756E a7a817
        LDA    #$20                     ; 7571 8620  type $20 = picture set
        STA    <<1,Y                    ; 7573 a721
        LDA    #$02                     ; 7575 8602  picture 2
        STA    <<2,Y                    ; 7577 a722
        LDD    <<4,X                    ; 7579 ec04  16 pixels to the left
        SUBD   #$0010                   ; 757B 830010  X - $10, +8 plus $20
        STD    <<4,Y                    ; 757E ed24
        LDD    <<6,X                    ; 7580 ec06  same depth
        STD    <<6,Y                    ; 7582 ed26
        LDD    <<8,X                    ; 7584 ec08  32 pixels up
        ADDD   #$0020                   ; 7586 c30020
        STD    <<8,Y                    ; 7589 ed28
        CLR    <$19,Y                   ; 758B 6fa819  +$19 = age
        BRA    b5_loc_7598              ; 758E 2008
b5_loc_7590
        LEAY   <$21,Y                   ; 7590 31a821  next record
        INCB                            ; 7593 5c
        CMPB   #$10                     ; 7594 c110  all 16 in use: no flash
        BCS    b5_loc_7564              ; 7596 25cc
b5_loc_7598
        PULS   A,B,DP,X,Y,U,PC          ; 7598 35fe

* Item kind 8 (flash): gone after 4 calls = 8 passes. Item routine, X = item ($BC37)
item8_update
        INC    <$19,X                   ; 759A 6c8819  age
        LDA    <$19,X                   ; 759D a68819
        CMPA   #$04                     ; 75A0 8104  4 calls
        BCS    b5_loc_75A6              ; 75A2 2502
        CLR    ,X                       ; 75A4 6f84  free the record
b5_loc_75A6
        RTS                             ; 75A6 39

* Attack 0 of the last boss (enemy type 2): poses $21-$24, 3 calls each, then state 0. Each call = 2 passes. In: X. Changes D, Y.
type2_attack_0
        LDY    #type2_attack_0_steps    ; 75A7 108e75e2
        LDA    <$1B,X                   ; 75AB a6881b  b7 clear: the attack begins. Attacks 0, 1 and 3 were only seen with the boss kept alive: he dies too soon in the recorded play
        BMI    b5_loc_75BE              ; 75AE 2b0e
        JSR    far_state_begin          ; 75B0 bdfe64  clear timer and step, set b7 of the state
        LDA    ,Y+                      ; 75B3 a6a0  first pose, with the facing in b7
        ORA    <<3,X                    ; 75B5 aa03
        STA    <<2,X                    ; 75B7 a702
        LDA    ,Y                       ; 75B9 a6a4  its time
        STA    <$19,X                   ; 75BB a78819
b5_loc_75BE
        DEC    <$19,X                   ; 75BE 6a8819  pose not over yet: leave
        BNE    b5_loc_75E1              ; 75C1 261e
        INC    <$18,X                   ; 75C3 6c8818  next step
        LDA    <$18,X                   ; 75C6 a68818
        CMPA   #$04                     ; 75C9 8104  all poses shown
        BCC    b5_loc_75DC              ; 75CB 240f
        LSLA                            ; 75CD 48  2 bytes per step
        LDB    A,Y                      ; 75CE e6a6
        ORB    <<3,X                    ; 75D0 ea03  facing
        STB    <<2,X                    ; 75D2 e702
        INCA                            ; 75D4 4c
        LDB    A,Y                      ; 75D5 e6a6  time of the pose
        STB    <$19,X                   ; 75D7 e78819
        BRA    b5_loc_75E1              ; 75DA 2005
b5_loc_75DC
        LDA    #$00                     ; 75DC 8600  finished: state 0
        STA    <$1B,X                   ; 75DE a7881b
b5_loc_75E1
        RTS                             ; 75E1 39

* pose, calls
type2_attack_0_steps
        FCB    $21,$03                  ; 75E2  pose, frames
        FCB    $22,$03                  ; 75E4
        FCB    $23,$03                  ; 75E6
        FCB    $24,$03                  ; 75E8

* Attack 1 of the last boss: the poses of attack 0 in reverse order, otherwise the same code
type2_attack_1
        LDY    #type2_attack_1_steps    ; 75EA 108e7625
        LDA    <$1B,X                   ; 75EE a6881b  b7 clear: the attack begins; seen only with the boss kept alive
        BMI    b5_loc_7601              ; 75F1 2b0e
        JSR    far_state_begin          ; 75F3 bdfe64  clear timer and step, set b7 of the state
        LDA    ,Y+                      ; 75F6 a6a0  first pose, with the facing in b7
        ORA    <<3,X                    ; 75F8 aa03
        STA    <<2,X                    ; 75FA a702
        LDA    ,Y                       ; 75FC a6a4  its time
        STA    <$19,X                   ; 75FE a78819
b5_loc_7601
        DEC    <$19,X                   ; 7601 6a8819  pose not over yet: leave
        BNE    b5_loc_7624              ; 7604 261e
        INC    <$18,X                   ; 7606 6c8818  next step
        LDA    <$18,X                   ; 7609 a68818
        CMPA   #$04                     ; 760C 8104  all poses shown
        BCC    b5_loc_761F              ; 760E 240f
        LSLA                            ; 7610 48  2 bytes per step
        LDB    A,Y                      ; 7611 e6a6
        ORB    <<3,X                    ; 7613 ea03  facing
        STB    <<2,X                    ; 7615 e702
        INCA                            ; 7617 4c
        LDB    A,Y                      ; 7618 e6a6  time of the pose
        STB    <$19,X                   ; 761A e78819
        BRA    b5_loc_7624              ; 761D 2005
b5_loc_761F
        LDA    #$00                     ; 761F 8600  finished: state 0
        STA    <$1B,X                   ; 7621 a7881b
b5_loc_7624
        RTS                             ; 7624 39

* pose, calls
type2_attack_1_steps
        FCB    $24,$03                  ; 7625  pose, frames
        FCB    $23,$03                  ; 7627
        FCB    $22,$03                  ; 7629
        FCB    $21,$03                  ; 762B

* Attack 2 of the last boss: turns round, then poses $27 and $28, 3 calls each
type2_attack_2
        LDY    #type2_attack_2_steps    ; 762D 108e766e
        LDA    <$1B,X                   ; 7631 a6881b  b7 clear: the attack begins
        BMI    b5_loc_764A              ; 7634 2b14
        JSR    far_state_begin          ; 7636 bdfe64  clear timer and step, set b7 of the state
        LDA    <<3,X                    ; 7639 a603  turn round
        EORA   #$80                     ; 763B 8880
        STA    <<3,X                    ; 763D a703
        LDA    ,Y+                      ; 763F a6a0  first pose, with the facing in b7
        ORA    <<3,X                    ; 7641 aa03
        STA    <<2,X                    ; 7643 a702
        LDA    ,Y                       ; 7645 a6a4  its time
        STA    <$19,X                   ; 7647 a78819
b5_loc_764A
        DEC    <$19,X                   ; 764A 6a8819  pose not over yet: leave
        BNE    b5_loc_766D              ; 764D 261e
        INC    <$18,X                   ; 764F 6c8818  next step
        LDA    <$18,X                   ; 7652 a68818
        CMPA   #$02                     ; 7655 8102  all poses shown
        BCC    b5_loc_7668              ; 7657 240f
        LSLA                            ; 7659 48  2 bytes per step
        LDB    A,Y                      ; 765A e6a6
        ORB    <<3,X                    ; 765C ea03  facing
        STB    <<2,X                    ; 765E e702
        INCA                            ; 7660 4c
        LDB    A,Y                      ; 7661 e6a6  time of the pose
        STB    <$19,X                   ; 7663 e78819
        BRA    b5_loc_766D              ; 7666 2005
b5_loc_7668
        LDA    #$00                     ; 7668 8600  finished: state 0
        STA    <$1B,X                   ; 766A a7881b
b5_loc_766D
        RTS                             ; 766D 39

* pose, calls
type2_attack_2_steps
        FCB    $27,$03                  ; 766E  pose, frames
        FCB    $28,$03                  ; 7670

* Attack 3 of the last boss: poses $25 (2 calls) and $26 (15 calls)
type2_attack_3
        LDY    #type2_attack_3_steps    ; 7672 108e76ac
        LDA    <$1B,X                   ; 7676 a6881b  b7 clear: the attack begins; seen only with the boss kept alive
        BMI    b5_loc_7689              ; 7679 2b0e
        JSR    far_state_begin          ; 767B bdfe64  clear timer and step, set b7 of the state
        LDA    ,Y+                      ; 767E a6a0  first pose, with the facing in b7
        ORA    <<3,X                    ; 7680 aa03
        STA    <<2,X                    ; 7682 a702
        LDA    ,Y                       ; 7684 a6a4  its time
        STA    <$19,X                   ; 7686 a78819
b5_loc_7689
        DEC    <$19,X                   ; 7689 6a8819  pose not over yet: leave
        BNE    b5_loc_76A5              ; 768C 2617
        INC    <$18,X                   ; 768E 6c8818  next step
        LDA    <$18,X                   ; 7691 a68818
        CMPA   #$02                     ; 7694 8102  all poses shown
        BCC    b5_loc_76A6              ; 7696 240e
        LSLA                            ; 7698 48  2 bytes per step
        LDB    A,Y                      ; 7699 e6a6
        ORB    <<3,X                    ; 769B ea03  facing
        STB    <<2,X                    ; 769D e702
        INCA                            ; 769F 4c
        LDB    A,Y                      ; 76A0 e6a6  time of the pose
        STB    <$19,X                   ; 76A2 e78819
b5_loc_76A5
        RTS                             ; 76A5 39
b5_loc_76A6
        LDA    #$00                     ; 76A6 8600  finished: state 0
        STA    <$1B,X                   ; 76A8 a7881b
        RTS                             ; 76AB 39

* pose, calls
type2_attack_3_steps
        FCB    $25,$02                  ; 76AC  pose, frames
        FCB    $26,$0F                  ; 76AE

* Attack 4 of enemy types 8 and $22, every third punch that hits ($AA59): poses $2C-$2E. Ends at once with item code 2 (kind 7) in the hand.
* In: X. Changes D, Y; U kept.
enemy_attack_2c
        PSHS   U                        ; 76B0 3440
        LDU    #enemy_attack_2c_times   ; 76B2 ce76f9
        LDY    #enemy_attack_2c_poses   ; 76B5 108e76f6
        LDA    <$1B,X                   ; 76B9 a6881b
        BMI    b5_loc_76D3              ; 76BC 2b15  b7 clear: the attack begins
        JSR    far_state_begin          ; 76BE bdfe64  clear timer and step, set b7 of the state
        LDA    <$21,X                   ; 76C1 a68821
        CMPA   #$02                     ; 76C4 8102  carries kind 7: no attack
        BEQ    b5_loc_76EF              ; 76C6 2727
        LDA    ,Y                       ; 76C8 a6a4  first pose, with the facing in b7
        ORA    <<3,X                    ; 76CA aa03
        STA    <<2,X                    ; 76CC a702
        LDA    ,U                       ; 76CE a6c4  its time
        STA    <$19,X                   ; 76D0 a78819
b5_loc_76D3
        DEC    <$19,X                   ; 76D3 6a8819  pose not over yet: leave
        BNE    b5_loc_76F4              ; 76D6 261c
        INC    <$18,X                   ; 76D8 6c8818  next step
        LDA    <$18,X                   ; 76DB a68818
        CMPA   #$03                     ; 76DE 8103  all poses shown
        BCC    b5_loc_76EF              ; 76E0 240d
        LDB    A,Y                      ; 76E2 e6a6  next pose
        ORB    <<3,X                    ; 76E4 ea03
        STB    <<2,X                    ; 76E6 e702
        LDB    A,U                      ; 76E8 e6c6  and its time
        STB    <$19,X                   ; 76EA e78819
        BRA    b5_loc_76F4              ; 76ED 2005
b5_loc_76EF
        LDA    #$00                     ; 76EF 8600  finished: state 0
        STA    <$1B,X                   ; 76F1 a7881b
b5_loc_76F4
        PULS   U,PC                     ; 76F4 35c0
enemy_attack_2c_poses
        FCB    $2C,$2D,$2E              ; 76F6

* calls per pose
enemy_attack_2c_times
        FCB    $03,$03,$08              ; 76F9

* Attack 2 of enemy types 4-7: poses $43-$46, faster in later missions. In: X. Changes D, Y; U kept.
enemy_attack_43
        PSHS   U                        ; 76FC 3440
        LDU    #enemy_attack_43_times   ; 76FE ce7745
        LDA    <mission                 ; 7701 9636  row of the mission, 4 bytes
        LSLA                            ; 7703 48
        LSLA                            ; 7704 48
        LEAU   A,U                      ; 7705 33c6
        LDY    #enemy_attack_43_poses   ; 7707 108e7741
        LDA    <$1B,X                   ; 770B a6881b
        BMI    b5_loc_771E              ; 770E 2b0e  b7 clear: the attack begins
        JSR    far_state_begin          ; 7710 bdfe64  clear timer and step, set b7 of the state
        LDA    ,Y+                      ; 7713 a6a0  first pose, with the facing in b7
        ORA    <<3,X                    ; 7715 aa03
        STA    <<2,X                    ; 7717 a702
        LDA    ,U                       ; 7719 a6c4  its time
        STA    <$19,X                   ; 771B a78819
b5_loc_771E
        DEC    <$19,X                   ; 771E 6a8819  pose not over yet: leave
        BNE    b5_loc_773F              ; 7721 261c
        INC    <$18,X                   ; 7723 6c8818  next step
        LDA    <$18,X                   ; 7726 a68818
        CMPA   #$04                     ; 7729 8104  all poses shown
        BCC    b5_loc_773A              ; 772B 240d
        LDB    A,Y                      ; 772D e6a6  next pose
        ORB    <<3,X                    ; 772F ea03
        STB    <<2,X                    ; 7731 e702
        LDB    A,U                      ; 7733 e6c6  and its time
        STB    <$19,X                   ; 7735 e78819
        BRA    b5_loc_773F              ; 7738 2005
b5_loc_773A
        LDA    #$00                     ; 773A 8600  finished: state 0
        STA    <$1B,X                   ; 773C a7881b
b5_loc_773F
        PULS   U,PC                     ; 773F 35c0
enemy_attack_43_poses
        FCB    $43,$44,$45,$46          ; 7741

* calls per pose, one row per mission
enemy_attack_43_times
        FCB    $04,$04,$04,$05          ; 7745  mission 0
        FCB    $03,$03,$03,$04          ; 7749  mission 1
        FCB    $02,$02,$02,$03          ; 774D  mission 2
        FCB    $02,$02,$02,$02          ; 7751  mission 3

* Attack 4 of the last boss: turn to the target and fire the machine gun. One bullet per 8 passes; goes on while the target is within $0C in depth
* and the boss is in the picture; ends when the target lies on the floor. +$31 = 1 while a burst runs. In: X. Changes D, Y.
type2_attack_shoot
        LDY    target_obj               ; 7755 10be0e4b  Y = target
        LDA    <$1B,Y                   ; 7759 a6a81b  its state
        ANDA   #$3F                     ; 775C 843f
        CMPA   #$05                     ; 775E 8105  target is on the ground: stop
        LBEQ   b5_loc_77F0              ; 7760 1027008c
        LDA    target_side              ; 7764 b60e4a  turn to the target
        RORA                            ; 7767 46  b0 of target_side = target on the left -> b7
        RORA                            ; 7768 46
        ANDA   #$80                     ; 7769 8480
        STA    <<3,X                    ; 776B a703  faces the target on every call, also in the middle of a shot
        LDY    #type2_attack_shoot_poses ; 776D 108e77f9
        LDA    <$1B,X                   ; 7771 a6881b
        BMI    b5_loc_77B7              ; 7774 2b41  b7 clear: a new shot
        JSR    far_state_begin          ; 7776 bdfe64  clear timer and step, set b7 of the state
        LDA    ,Y+                      ; 7779 a6a0  pose $1F with the facing in b7
        ORA    <<3,X                    ; 777B aa03
        STA    <<2,X                    ; 777D a702
        LDA    #$02                     ; 777F 8602  2 calls
        STA    <$19,X                   ; 7781 a78819
        CLR    <<$0E,X                  ; 7784 6f0e  stand still
        LDD    #$0020                   ; 7786 cc0020  muzzle is $20 in front and $29 up
        TST    <<3,X                    ; 7789 6d03
        BEQ    b5_loc_7790              ; 778B 2703
        LDD    #$FFE0                   ; 778D ccffe0  looks to the left: $20 to the left
b5_loc_7790
        ADDD   <<4,X                    ; 7790 e304
        STD    <tmp0                    ; 7792 dd00  tmp0 = X of the bullet
        LDD    <<6,X                    ; 7794 ec06
        STD    <tmp2                    ; 7796 dd02  tmp2 = depth, the same as the boss
        LDD    <<8,X                    ; 7798 ec08
        ADDD   #$0029                   ; 779A c30029  $29 up
        STD    <tmp4                    ; 779D dd04  tmp4 = height
        LDA    #$40                     ; 779F 8640  tmp6 = direction: $40 right, $C0 left
        ORA    <<3,X                    ; 77A1 aa03
        STA    <tmp6                    ; 77A3 9706
        JSR    far_bullet_spawn         ; 77A5 bdfdc8  create the bullet, item kind $0F (bank 3 $6FBF)
        LDA    <$31,X                   ; 77A8 a68831  0 = first shot of the burst
        BNE    b5_loc_77B7              ; 77AB 260a
        LDA    #$96                     ; 77AD 8696  the sound lasts for the whole burst
        JSR    sound_play_b5            ; 77AF bd66e2
        LDA    #$01                     ; 77B2 8601  burst runs
        STA    <$31,X                   ; 77B4 a78831
b5_loc_77B7
        DEC    <$19,X                   ; 77B7 6a8819  pose not over yet: leave
        BNE    b5_loc_77F8              ; 77BA 263c
        INC    <$18,X                   ; 77BC 6c8818  next step
        LDA    <$18,X                   ; 77BF a68818
        CMPA   #$02                     ; 77C2 8102  both poses shown
        BCC    b5_loc_77D3              ; 77C4 240d
        LDB    A,Y                      ; 77C6 e6a6  pose $20
        ORB    <<3,X                    ; 77C8 ea03
        STB    <<2,X                    ; 77CA e702
        LDB    #$02                     ; 77CC c602  2 calls
        STB    <$19,X                   ; 77CE e78819
        BRA    b5_loc_77F8              ; 77D1 2025
b5_loc_77D3
        LDA    target_dy                ; 77D3 b60e49  the shot is over: is the target still in line
        CMPA   #$0C                     ; 77D6 810c  $0C or more off in depth: stop
        BCC    b5_loc_77F0              ; 77D8 2416
        LDD    <cam_x                   ; 77DA dc3c  boss between cam_x + $10 ...
        ADDD   #$0010                   ; 77DC c30010
        CMPD   <<4,X                    ; 77DF 10a304
        BCC    b5_loc_77F0              ; 77E2 240c  no: stop
        ADDD   #$00E0                   ; 77E4 c300e0  ... and cam_x + $F0
        CMPD   <<4,X                    ; 77E7 10a304
        BCS    b5_loc_77F0              ; 77EA 2504  no: stop
        LDA    #$07                     ; 77EC 8607  state 7 without b7, +$1E is still 4: next shot
        BRA    b5_loc_77F5              ; 77EE 2005
b5_loc_77F0
        CLR    <$31,X                   ; 77F0 6f8831  end of the burst
        LDA    #$00                     ; 77F3 8600  state 0 = free to act
b5_loc_77F5
        STA    <$1B,X                   ; 77F5 a7881b  7 or 0
b5_loc_77F8
        RTS                             ; 77F8 39

* poses of a shot: gun fires, recoil
type2_attack_shoot_poses
        FCB    $1F,$20                  ; 77F9
