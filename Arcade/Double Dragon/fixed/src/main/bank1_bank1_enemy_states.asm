* bank1_bank1_enemy_states - starts at $4AF7

* Enemy state 6: has grabbed the player at +$2D from the front (type 3, $ABF0). Poses, then the attack out of the hold (state 8).
* Not seen in play. +$18 = pose index, +$19 = calls in this pose.
enemy_state6_hold
        LDY    <$2D,X                   ; 4AF7 10ae882d
        LDA    <$1B,X                   ; 4AFB a6881b  b7 = started
        BMI    b1_loc_4B11              ; 4AFE 2b11
        LDA    <$15,X                   ; 4B00 a68815  not hit any more (b4 of +$15)
        ANDA   #$EF                     ; 4B03 84ef  b4 of +$15 cleared
        STA    <$15,X                   ; 4B05 a78815
        JSR    far_state_begin          ; 4B08 bdfe64
        JSR    face_partner             ; 4B0B bd5171
        CLR    <$25,Y                   ; 4B0E 6fa825  no hits yet: hits free the held player
b1_loc_4B11
        LDY    #enemy_hold_poses        ; 4B11 108e4b65  2 bytes per pose
        LDA    <$18,X                   ; 4B15 a68818
        LSLA                            ; 4B18 48
        INCA                            ; 4B19 4c
        LDB    <$19,X                   ; 4B1A e68819
        CMPB   A,Y                      ; 4B1D e1a6  time of this pose used up
        BCS    b1_loc_4B2E              ; 4B1F 250d
        LDA    <$18,X                   ; 4B21 a68818
        CMPA   #$02                     ; 4B24 8102
        BCC    b1_loc_4B2E              ; 4B26 2406  last pose stays
        INC    <$18,X                   ; 4B28 6c8818  next pose
        CLR    <$19,X                   ; 4B2B 6f8819
b1_loc_4B2E
        INC    <$19,X                   ; 4B2E 6c8819
        LDA    <$18,X                   ; 4B31 a68818  show it
        LSLA                            ; 4B34 48
        LDB    A,Y                      ; 4B35 e6a6
        ORB    <<3,X                    ; 4B37 ea03
        STB    <<2,X                    ; 4B39 e702
        TST    <$18,X                   ; 4B3B 6d8818
        BEQ    b1_loc_4B64              ; 4B3E 2724  still the first pose
        LDA    <$19,X                   ; 4B40 a68819
        CMPA   #$08                     ; 4B43 8108  the second pose has lasted 8 calls: attack. The third pose is therefore never shown
        BCS    b1_loc_4B64              ; 4B45 251d
        LDY    #hold_attacks            ; 4B47 108e4b6b  choose one of two attacks
        LDA    <frame_count             ; 4B4B 9651
        LSRA                            ; 4B4D 44
        ANDA   #$01                     ; 4B4E 8401
        LDB    #$07                     ; 4B50 c607  row and column from the frame counter = random choice
        MUL                             ; 4B52 3d  row * 7
        LEAY   D,Y                      ; 4B53 31ab
        LDA    <frame_count             ; 4B55 9651  uses the same bit as the row, so only 8 of the 16 bytes count; still half and half
        LSRA                            ; 4B57 44
        ANDA   #$07                     ; 4B58 8407
        LDA    A,Y                      ; 4B5A a6a6
        STA    <$1E,X                   ; 4B5C a7881e  attack number $11 or $12
        LDA    #$08                     ; 4B5F 8608  state 8 = attack during a hold
        STA    <$1B,X                   ; 4B61 a7881b  state 8 without b7: starts anew
b1_loc_4B64
        RTS                             ; 4B64 39

* Pairs pose, number of calls. The last pair is not reached (b1:4B43).
enemy_hold_poses
        FCB    $79,$08                  ; 4B65
        FCB    $7A,$08                  ; 4B67
        FCB    $68,$F0                  ; 4B69

* Attack numbers. Index = 7 * (b1 of frame_count) + (b3-1 of frame_count); $11 and $12 come up equally often.
hold_attacks
        FCB    $12,$12,$12,$12,$11,$11,$11,$11 ; 4B6B
        FCB    $11,$11,$11,$11,$12,$12,$12,$12 ; 4B73

* Enemy state $10: sits in a window or behind a wall until a player has passed the trigger x, then leaps in. +$4B = entrance number, from 1.
enemy_state10_ambush
        LDY    #ambush_mission_tbl      ; 4B7B 108e4bca
        LDA    <mission                 ; 4B7F 9636  table of the mission
        LSLA                            ; 4B81 48
        LDY    A,Y                      ; 4B82 10aea6
        LDA    <$4B,X                   ; 4B85 a6884b  entrance
        DECA                            ; 4B88 4a
        LSLA                            ; 4B89 48  4 bytes per entrance
        LSLA                            ; 4B8A 48
        LEAY   A,Y                      ; 4B8B 31a6
        LDA    <$1B,X                   ; 4B8D a6881b
        BMI    b1_loc_4B9B              ; 4B90 2b09  started: only watch
        JSR    far_state_begin          ; 4B92 bdfe64
        LDA    ,Y                       ; 4B95 a6a4  waiting pose: $67 in most entrances, 7 = standing
        ORA    <<3,X                    ; 4B97 aa03
        STA    <<2,X                    ; 4B99 a702
b1_loc_4B9B
        LDD    <<1,Y                    ; 4B9B ec21  trigger
        CMPD   p1_x                     ; 4B9D 10b303a6  player 1 further right than the trigger
        BCC    b1_loc_4BBA              ; 4BA1 2417  not passed yet: look at player 2
        LDD    <<8,X                    ; 4BA3 ec08  height of the enemy
        CMPD   p1_z                     ; 4BA5 10b303aa  player at the same height: no leap, state 4
        BNE    b1_loc_4BAF              ; 4BA9 2604
b1_loc_4BAB
        LDA    #$04                     ; 4BAB 8604  rare: only when player 1 is exactly as high as the entrance. State 4 = gets up, no leap
        BRA    b1_loc_4BB6              ; 4BAD 2007
b1_loc_4BAF
        LDA    <<3,Y                    ; 4BAF a623  kind of leap from the entrance
        STA    <$4E,X                   ; 4BB1 a7884e  kind of leap, always 3
        LDA    #$11                     ; 4BB4 8611  state $11
b1_loc_4BB6
        STA    <$1B,X                   ; 4BB6 a7881b
b1_loc_4BB9
        RTS                             ; 4BB9 39  keep waiting
b1_loc_4BBA
        CMPD   p2_x                     ; 4BBA 10b30404
        BCC    b1_loc_4BB9              ; 4BBE 24f9  player 2 has not passed either
        LDD    <<8,X                    ; 4BC0 ec08
        CMPD   player2+$08              ; 4BC2 10b30408  FIX ambush_p2: height of player 2
        BNE    b1_loc_4BAF              ; 4BC6 26e7
        BRA    b1_loc_4BAB              ; 4BC8 20e1  as at b1:4BAB

* List of entrances by mission
ambush_mission_tbl
        FDB    ambush_mission0          ; 4BCA
        FDB    ambush_mission1          ; 4BCC
        FDB    ambush_mission2          ; 4BCE
        FDB    ambush_mission3          ; 4BD0

* 4 bytes per entrance: waiting pose, trigger x (word), kind of leap
ambush_mission0
        FCB    $67,$01,$88,$03          ; 4BD2  trigger x $0188
        FCB    $67,$03,$80,$03          ; 4BD6  $0380
ambush_mission1
        FCB    $67,$05,$70,$03          ; 4BDA  $0570
        FCB    $67,$05,$78,$03          ; 4BDE  $0578
        FCB    $67,$07,$00,$03          ; 4BE2  the spawn records use only entrance 2: 1, 3 and 4 are spare
        FCB    $67,$07,$80,$03          ; 4BE6
ambush_mission2
        FCB    $67,$0B,$00,$03          ; 4BEA  $0B00
        FCB    $67,$0B,$60,$03          ; 4BEE
        FCB    $67,$0B,$68,$03          ; 4BF2  entrance 3 is used by no record
        FCB    $07,$0B,$B0,$03          ; 4BF6  the entrances 4 and 6 may throw from here (b5:696D)
        FCB    $67,$0D,$F0,$03          ; 4BFA
        FCB    $07,$0D,$F8,$03          ; 4BFE
        FCB    $07,$13,$40,$03          ; 4C02
ambush_mission3
        FCB    $07,$1B,$40,$03          ; 4C06  no spawn record of mission 3 uses state $10
        FCB    $07,$1B,$48,$03          ; 4C0A

* Enemy state $11: jump or fall until there is floor below, then state 4. In: X enemy, kind +$4E: 0 up over an obstacle (b1:53DD),
* 1 down from an edge (b1:54D1), 2 off a ladder (never set), 3 scripted entrance (b1:4BB1, b5:69D2). +$18 = pose index, +$19 = calls left.
enemy_state11_leap
        PSHS   U,Y,X,DP,B,A             ; 4C0E 347e
        LDY    #leap_pose_ptrs          ; 4C10 108e4d1d  four pointers to the same pose list
        LDA    <$4E,X                   ; 4C14 a6884e  kind of leap
        TFR    A,B                      ; 4C17 1f89
        LSLA                            ; 4C19 48
        LDY    A,Y                      ; 4C1A 10aea6
        LDA    <$1B,X                   ; 4C1D a6881b
        LBMI   b1_loc_4CBA              ; 4C20 102b0096  already flying
        PSHS   Y                        ; 4C24 3420  pose list is needed again below
        JSR    far_state_begin          ; 4C26 bdfe64
        LDU    #leap_jump_ptrs          ; 4C29 ce4d2d  list of jump numbers for the kind
        TFR    B,A                      ; 4C2C 1f98
        LSLA                            ; 4C2E 48
        LDU    A,U                      ; 4C2F eec6
        CMPB   #$02                     ; 4C31 c102  kinds 0 and 1: y - 3
        BCC    b1_loc_4C42              ; 4C33 240d  2 or 3
        PSHS   B                        ; 4C35 3404  jump off a little nearer to the viewer
        LDD    <<6,X                    ; 4C37 ec06  y - 3
        ADDD   #$FFFD                   ; 4C39 c3fffd
        STD    <<6,X                    ; 4C3C ed06
        PULS   B                        ; 4C3E 3504
        BRA    b1_loc_4C7A              ; 4C40 2038
b1_loc_4C42
        CMPB   #$02                     ; 4C42 c102  kind 2: y offset by direction sector
        BNE    b1_loc_4C5F              ; 4C44 2619
        LDB    <<$0D,X                  ; 4C46 e60d  not reached: no code sets kind 2, although climb_fall_off sets the direction for it (bug, see b1:4F5C)
        LSRB                            ; 4C48 54
        LSRB                            ; 4C49 54
        LSRB                            ; 4C4A 54
        LSRB                            ; 4C4B 54
        LSRB                            ; 4C4C 54
        ANDB   #$07                     ; 4C4D c407  direction / 32 = sector 0-7
        PSHS   U,B                      ; 4C4F 3444
        LDU    #leap_dy_sector          ; 4C51 ce4d56
        LSLB                            ; 4C54 58  words
        LDD    B,U                      ; 4C55 ecc5
        ADDD   <<6,X                    ; 4C57 e306  16 nearer to the viewer
        STD    <<6,X                    ; 4C59 ed06
        PULS   B,U                      ; 4C5B 3544
        BRA    b1_loc_4C7A              ; 4C5D 201b
b1_loc_4C5F
        LDA    <mission                 ; 4C5F 9636  kind 3: y offset by mission and entrance
        LSLA                            ; 4C61 48
        LDU    A,U                      ; 4C62 eec6  U = jump numbers of the mission
        LDB    <$4B,X                   ; 4C64 e6884b  entrance, from 1. 0 here (kind 3 without an entrance) would read the bytes before the tables
        DECB                            ; 4C67 5a
        LDY    #leap_dy_mission         ; 4C68 108e4d6a
        LDY    A,Y                      ; 4C6C 10aea6  Y = y offsets of the mission
        PSHS   B                        ; 4C6F 3404
        LSLB                            ; 4C71 58
        LDD    B,Y                      ; 4C72 eca5
        ADDD   <<6,X                    ; 4C74 e306  y at once 16 nearer: out of the window or door frame
        STD    <<6,X                    ; 4C76 ed06
        PULS   B                        ; 4C78 3504
b1_loc_4C7A
        LDA    B,U                      ; 4C7A a6c5  jump number
        PSHS   A                        ; 4C7C 3402  kept on the stack while +$13 is tested
        LDA    <$13,X                   ; 4C7E a68813  b6 of +$13 = fell off surface $0A-$0C: jump number 5
        BITA   #$40                     ; 4C81 8540
        BEQ    b1_loc_4C89              ; 4C83 2704
        LDA    #$05                     ; 4C85 8605  5 = z speed 6, x speed 2: a real jump off the special floor
        STA    ,S                       ; 4C87 a7e4
b1_loc_4C89
        PULS   A                        ; 4C89 3502
        JSR    far_ballistic_start      ; 4C8B bdfb62  load speeds from the list at b0:482E, movement mode 2 (ballistic)
        PULS   Y                        ; 4C8E 3520  pose list
        LDA    ,X                       ; 4C90 a684
        ANDA   #$F0                     ; 4C92 84f0  motion mode 2: speeds +$0F, +$11 and gravity +$0D
        ORA    #$02                     ; 4C94 8a02
        STA    ,X                       ; 4C96 a784
        LDA    ,Y+                      ; 4C98 a6a0  first pose $17, 8 calls
        ORA    <<3,X                    ; 4C9A aa03
        STA    <<2,X                    ; 4C9C a702
        LDA    ,Y                       ; 4C9E a6a4
        STA    <$19,X                   ; 4CA0 a78819
        LDA    <$15,X                   ; 4CA3 a68815
        ORA    #$40                     ; 4CA6 8a40  in the air
        STA    <$15,X                   ; 4CA8 a78815
        LDA    <$13,X                   ; 4CAB a68813  b6 is used up
        ANDA   #$BF                     ; 4CAE 84bf
        STA    <$13,X                   ; 4CB0 a78813
        TST    <<3,X                    ; 4CB3 6d03
        BPL    b1_loc_4CBA              ; 4CB5 2a03  facing left: x speed negated
        JSR    far_speed_x_negate       ; 4CB7 bdfb6c  presets are made for facing right
b1_loc_4CBA
        DEC    <$19,X                   ; 4CBA 6a8819  pose timer
        BNE    b1_loc_4CD7              ; 4CBD 2618
        LDA    <$18,X                   ; 4CBF a68818  index stops at 2
        CMPA   #$02                     ; 4CC2 8102
        BCC    b1_loc_4CCA              ; 4CC4 2404
        INCA                            ; 4CC6 4c
        STA    <$18,X                   ; 4CC7 a78818
b1_loc_4CCA
        LSLA                            ; 4CCA 48
        LDB    A,Y                      ; 4CCB e6a6  pose
        ORB    <<3,X                    ; 4CCD ea03
        STB    <<2,X                    ; 4CCF e702
        INCA                            ; 4CD1 4c
        LDB    A,Y                      ; 4CD2 e6a6  calls
        STB    <$19,X                   ; 4CD4 e78819
b1_loc_4CD7
        JSR    obj_move_collide         ; 4CD7 bd529f  one step of the flight
        JSR    obj_move_commit          ; 4CDA bd530a  take the position after collision
        LDA    <$11,X                   ; 4CDD a68811  z speed; positive = up
        BPL    b1_loc_4D1B              ; 4CE0 2a39  still going up
        LDA    col_floor                ; 4CE2 b60b4d
        ANDA   #$F0                     ; 4CE5 84f0  normal floor
        BNE    b1_loc_4D03              ; 4CE7 261a
        LDA    col_floor2               ; 4CE9 b60b4c
        ANDA   #$F0                     ; 4CEC 84f0  surface of kind 8-$0C counts as floor too
        BEQ    b1_loc_4D1B              ; 4CEE 272b
        LDA    col_surface              ; 4CF0 b60b4a  which special floor
        CMPA   #$0A                     ; 4CF3 810a
        BCS    b1_loc_4D03              ; 4CF5 250c  8, 9: ordinary landing
        CMPA   #$0D                     ; 4CF7 810d
        BCC    b1_loc_4D03              ; 4CF9 2408
        LDA    <$13,X                   ; 4CFB a68813  $0A-$0C: from there the next leap needs jump number 5
        ORA    #$40                     ; 4CFE 8a40  remembered for the next leap
        STA    <$13,X                   ; 4D00 a78813
b1_loc_4D03
        LDA    #$04                     ; 4D03 8604  landed: state 4, movement mode 1
        STA    <$1B,X                   ; 4D05 a7881b
        LDA    ,X                       ; 4D08 a684  +$0D is a direction again
        ANDA   #$F0                     ; 4D0A 84f0
        ORA    #$01                     ; 4D0C 8a01
        STA    ,X                       ; 4D0E a784  motion mode 1
        LDA    <$15,X                   ; 4D10 a68815  not in the air any more
        ANDA   #$BF                     ; 4D13 84bf
        STA    <$15,X                   ; 4D15 a78815
        CLR    <$4B,X                   ; 4D18 6f884b  entry finished
b1_loc_4D1B
        PULS   A,B,DP,X,Y,U,PC          ; 4D1B 35fe

* Pose list by kind of leap: all the same
leap_pose_ptrs
        FDB    leap_poses               ; 4D1D
        FDB    leap_poses               ; 4D1F
        FDB    leap_poses               ; 4D21
        FDB    leap_poses               ; 4D23

* Pairs pose, number of calls. The step index stops at 2, the last pair is not reached.
leap_poses
        FCB    $17,$08                  ; 4D25  $17 = crouch, $18 = in the air
        FCB    $18,$08                  ; 4D27
        FCB    $18,$08                  ; 4D29
        FCB    $18,$08                  ; 4D2B

* Jump numbers by kind of leap
leap_jump_ptrs
        FDB    leap_jump_ledge          ; 4D2D
        FDB    leap_jump_ledge          ; 4D2F
        FDB    leap_jump_sector         ; 4D31
        FDB    leap_jump_mission        ; 4D33

* Jump numbers (index of b0:482E): kind 0 = 3 (z speed 8, x speed 3), kind 1 = 2 (z speed 1, straight down)
leap_jump_ledge
        FCB    $03,$02                  ; 4D35

* Kind 2: jump number by direction sector: 6 = x speed 3, 2 = no x speed. Not used, see b1:4C46
leap_jump_sector
        FCB    $06,$06,$02,$02,$02,$02,$06,$06 ; 4D37

* Kind 3: list per mission, jump number by entrance
leap_jump_mission
        FDB    leap_jump_m0             ; 4D3F
        FDB    leap_jump_m1             ; 4D41
        FDB    leap_jump_m2             ; 4D43
        FDB    leap_jump_m3             ; 4D45

* Jump 4 = z speed 1, no x speed: drops down. Jump 3 = the high leap, for entrances 4 and 6 of mission 2.
leap_jump_m0
        FCB    $04,$04                  ; 4D47
leap_jump_m1
        FCB    $04,$04,$04,$04          ; 4D49
leap_jump_m2
        FCB    $04,$04,$04,$03,$04,$03,$04 ; 4D4D
leap_jump_m3
        FCB    $04,$04                  ; 4D54

* Added to y at the start, all -16. Only 8 of the 10 words can be reached.
leap_dy_sector
        FDB    $FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0 ; 4D56
        FDB    $FFF0,$FFF0              ; 4D66

* Kind 3: y offsets by mission and entrance, all -16
leap_dy_mission
        FDB    leap_dy_m0               ; 4D6A
        FDB    leap_dy_m1               ; 4D6C
        FDB    leap_dy_m2               ; 4D6E
        FDB    leap_dy_m3               ; 4D70
leap_dy_m0
        FDB    $FFF0,$FFF0              ; 4D72
leap_dy_m1
        FDB    $FFF0,$FFF0,$FFF0,$FFF0  ; 4D76
leap_dy_m2
        FDB    $FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0,$FFF0 ; 4D7E
leap_dy_m3
        FDB    $FFF0,$FFF0              ; 4D8C
