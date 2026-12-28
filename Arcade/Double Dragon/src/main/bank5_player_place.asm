* bank5_player_place - starts at $5321

* No caller (the stub at $FCA0 is not used): puts the joined players on fixed start positions in missions 0 and 3.
* The program uses b1:407B and the intro walks instead.
players_place_start
        PSHS   U,Y,X,DP,B,A             ; 5321 347e
        LDB    <mission                 ; 5323 d636  missions 0 and 3 only
        BEQ    b5_loc_532B              ; 5325 2704
        CMPB   #$03                     ; 5327 c103
        BNE    b5_loc_5343              ; 5329 2618
b5_loc_532B
        LDA    <player_mask             ; 532B 9629  b0, b1 = joined
        BITA   #$01                     ; 532D 8501  b0 = player 1 joined
        BEQ    b5_loc_5337              ; 532F 2706
        LDX    #player1                 ; 5331 8e03a2
        JSR    player_place_start_pos   ; 5334 bd5345
b5_loc_5337
        LDA    <player_mask             ; 5337 9629  b1 = player 2 joined
        BITA   #$02                     ; 5339 8502
        BEQ    b5_loc_5343              ; 533B 2706
        LEAX   <$5E,X                   ; 533D 30885e  wrong when player 1 is not in: X was not set then
        JSR    player_place_start_pos   ; 5340 bd5345
b5_loc_5343
        PULS   A,B,DP,X,Y,U,PC          ; 5343 35fe

* X = player, B = mission
player_place_start_pos
        LDY    #player_start_pos        ; 5345 108e5379  In: X = player, B = mission 0 or 3
        ANDB   #$01                     ; 5349 c401  mission 3 -> second half of the table
        LDA    #$0C                     ; 534B 860c  12 bytes per mission
        MUL                             ; 534D 3d
        LEAY   D,Y                      ; 534E 31ab  6 words per mission: two players
        CMPX   #$03A2                   ; 5350 8c03a2  player1
        BEQ    b5_loc_5357              ; 5353 2702
        LEAY   <<6,Y                    ; 5355 3126  second three words for player 2
b5_loc_5357
        LDD    ,Y++                     ; 5357 eca1  x
        STD    <<4,X                    ; 5359 ed04
        LDD    ,Y++                     ; 535B eca1  y = depth
        STD    <<6,X                    ; 535D ed06
        LDD    ,Y++                     ; 535F eca1  z = height
        STD    <<8,X                    ; 5361 ed08
        LDA    ,X                       ; 5363 a684  b7 active, b6 in play
        ORA    #$C0                     ; 5365 8ac0  active, in play
        STA    ,X                       ; 5367 a784
        LDA    #$35                     ; 5369 8635  $35 = full energy
        STA    <$1F,X                   ; 536B a7881f
        LDA    #$00                     ; 536E 8600  state 0
        STA    <$1B,X                   ; 5370 a7881b
        LDA    #$01                     ; 5373 8601  walking pictures seen from behind
        STA    <$37,X                   ; 5375 a78837
        RTS                             ; 5378 39

* (mission 0, mission 3) x (player 1, player 2) x (x, y, z)
player_start_pos
        FDB    $0070,$0120,$0100        ; 5379
        FDB    $0090,$0120,$0100        ; 537F
        FDB    $0110,$0120,$0100        ; 5385
        FDB    $0108,$0120,$0100        ; 538B

* Takes player X out of the game when he is more than 32 pixels beside the picture or more than 40 below it (in play: falls from the containers
* and from the platform of mission 1). Also keeps his feet below the upper edge. Out: b7 of +$4C = lost, record switched off.
player_leave_screen
        LEAS   <<-4,S                   ; 5391 327c  ,S = height on the screen
        LDD    <<8,X                    ; 5393 ec08  height on the screen = y + z
        ADDD   <<6,X                    ; 5395 e306
        STD    ,S                       ; 5397 ede4
        LDD    <cam_y                   ; 5399 dc3f  upper edge: cam_y counts upwards from the lower edge
        ADDD   #$00FF                   ; 539B c300ff
        CMPD   ,S                       ; 539E 10a3e4
        BCC    b5_loc_53A7              ; 53A1 2404  below the upper edge: fine
        SUBD   <<6,X                    ; 53A3 a306  z = upper edge - y
        STD    <<8,X                    ; 53A5 ed08  feet lowered to the upper edge
b5_loc_53A7
        LDD    <cam_x                   ; 53A7 dc3c  32 pixels left of the picture
        ADDD   #$FFE0                   ; 53A9 c3ffe0  32 pixels left of the screen
        BMI    leave_screen_exit        ; 53AC 2b19  camera still at the very left (x below 32): no further tests at all
        CMPD   <<4,X                    ; 53AE 10a304
        BCC    leave_screen_lost        ; 53B1 2417  player is left of it: lost
        ADDD   #$0140                   ; 53B3 c30140  $120 = 32 pixels right of the picture
        CMPD   <<4,X                    ; 53B6 10a304
        BCS    leave_screen_lost        ; 53B9 250f  player is right of it: lost
        LDD    <<8,X                    ; 53BB ec08
        ADDD   <<6,X                    ; 53BD e306
        ADDD   #$0028                   ; 53BF c30028  40 pixels of tolerance
        CMPD   <cam_y                   ; 53C2 10933f  carry set = below the lower edge
        BCS    leave_screen_lost        ; 53C5 2503
leave_screen_exit
        LEAS   <<4,S                    ; 53C7 3264
        RTS                             ; 53C9 39
leave_screen_lost
        CLR    ,X                       ; 53CA 6f84  record free
        LDA    <$4C,X                   ; 53CC a6884c  status of the player
        ORA    #$80                     ; 53CF 8a80  b7 = life lost, $849C takes one life and calls b5:53D6
        STA    <$4C,X                   ; 53D1 a7884c
        BRA    leave_screen_exit        ; 53D4 20f1

* Bring player X back into the picture after a lost life or when he joins. In: X = player, camera. He blinks for 64 frames and cannot be hit.
player_respawn_place
        JSR    hud_draw_lives           ; 53D6 bd6608  one life less was counted before: draw the numbers
        LDA    ,X                       ; 53D9 a684  active, movement by direction and speed; b6 still clear = cannot be hit
        ORA    #$81                     ; 53DB 8a81
        STA    ,X                       ; 53DD a784
        LDA    #$04                     ; 53DF 8604  state 4 = gets up
        STA    <$1B,X                   ; 53E1 a7881b
        LDA    #$40                     ; 53E4 8640  +$2C counts down once per frame at $8B12, then b6 is set
        STA    <$2C,X                   ; 53E6 a7882c
        LDA    #$35                     ; 53E9 8635  $35 = full energy
        STA    <$1F,X                   ; 53EB a7881f
        CLR    <$13,X                   ; 53EE 6f8813  side bits, hit flags, airborne, hold bits: all off
        CLR    <$14,X                   ; 53F1 6f8814
        CLR    <$15,X                   ; 53F4 6f8815
        CLR    <$16,X                   ; 53F7 6f8816
        LDA    <$21,X                   ; 53FA a68821  0 = empty hands, the normal case
        BEQ    b5_loc_5414              ; 53FD 2715
        LDY    <$41,X                   ; 53FF 10ae8841  not reached in play: falls, hits and holds drop the item before the life is lost. Only b5:53CA or the clock could leave it in the hand
        LDD    #$0000                   ; 5403 cc0000  free the item; its counter (item0_n, item3_n, item4_n) is not reduced as b1:60B2 does
        STA    ,Y                       ; 5406 a7a4
        STD    <$1F,Y                   ; 5408 eda81f  owner of the item
        STA    <$16,X                   ; 540B a78816  hold bits, item code and pointer of the player
        STA    <$21,X                   ; 540E a78821
        STD    <$41,X                   ; 5411 ed8841
b5_loc_5414
        LDA    #$80                     ; 5414 8680  b7 = active
        CMPX   #$03A2                   ; 5416 8c03a2  player1
        BEQ    b5_loc_5424              ; 5419 2709
        STA    p2_marker                ; 541B b709ce  marker "2P" above the head (b3:752B)
        LDA    #$01                     ; 541E 8601  type = player number
        STA    <<1,X                    ; 5420 a701
        BRA    b5_loc_542B              ; 5422 2007
b5_loc_5424
        STA    p1_marker                ; 5424 b709ad  marker "1P"
        LDA    #$00                     ; 5427 8600
        STA    <<1,X                    ; 5429 a701
b5_loc_542B
        LDA    <mission                 ; 542B 9636  routine by mission
        LSLA                            ; 542D 48
        LDY    #player_respawn_tbl      ; 542E 108e5435
        JMP    [A,Y]                    ; 5432 6eb6
        FCB    $39                      ; 5434  unreached RTS
player_respawn_tbl
        FDB    player_respawn_m0        ; 5435
        FDB    player_respawn_m1        ; 5437
        FDB    player_respawn_m2        ; 5439
        FDB    player_respawn_m3        ; 543B

* mission 0: middle of the screen, not past x $440
player_respawn_m0
        LDD    <cam_x                   ; 543D dc3c  Mission 0: middle of the picture, but not past x $440: the street ends there. In: X = player
        ADDD   #$0080                   ; 543F c30080  middle of the picture is cam_x + $80
        CMPD   #$0400                   ; 5442 10830400  limit: from $400 on ...
        BCS    b5_loc_544B              ; 5446 2503
        LDD    #$0440                   ; 5448 cc0440  ... always $440
b5_loc_544B
        STD    <<4,X                    ; 544B ed04
        LDD    #$0100                   ; 544D cc0100  ground
        STD    <<8,X                    ; 5450 ed08
        LDD    #$0120                   ; 5452 cc0120  middle of the street
        STD    <<6,X                    ; 5455 ed06
        RTS                             ; 5457 39

* Mission 1: depth and height by the position of the camera (the way leads up over containers and stairs). Two places without safe floor are avoided.
player_respawn_m1
        LEAS   <<-1,S                   ; 5458 327f  ,S = index
        CLR    ,S                       ; 545A 6fe4
        LDD    <cam_x                   ; 545C dc3c  sections of the way by cam_x
        CMPD   #$0540                   ; 545E 10830540
        BCS    b5_loc_5490              ; 5462 252c
        INC    ,S                       ; 5464 6ce4
        CMPD   #$05AC                   ; 5466 108305ac  the containers rise in steps
        BCS    b5_loc_5490              ; 546A 2524
        INC    ,S                       ; 546C 6ce4
        CMPD   #$0609                   ; 546E 10830609
        BCS    b5_loc_5490              ; 5472 251c
        INC    ,S                       ; 5474 6ce4  stairs of the factory
        CMPD   #$0658                   ; 5476 10830658
        BCS    b5_loc_5490              ; 547A 2514
        INC    ,S                       ; 547C 6ce4  last step
        CMPD   #$0684                   ; 547E 10830684
        BCS    b5_loc_5490              ; 5482 250c
        INC    ,S                       ; 5484 6ce4
        LDD    <cam_y                   ; 5486 dc3f  above that the level goes upwards: decide by height
        CMPD   #$02F0                   ; 5488 108302f0
        BCS    b5_loc_5490              ; 548C 2502
        INC    ,S                       ; 548E 6ce4  not reached in play: deaths at the platform happen with cam_y about $25B-$267, below the limit of $2F0
b5_loc_5490
        LDA    ,S                       ; 5490 a6e4  4 bytes per entry
        LSLA                            ; 5492 48
        LSLA                            ; 5493 48
        LDY    #respawn_m1_yz           ; 5494 108e54ca
        LEAY   A,Y                      ; 5498 31a6
        LDD    <cam_x                   ; 549A dc3c  middle of the picture
        ADDD   #$0080                   ; 549C c30080
        STD    <<4,X                    ; 549F ed04  x of the player
        CMPD   #$0705                   ; 54A1 10830705  $705-$725: gap ...
        BCS    b5_loc_54BF              ; 54A5 2518
        CMPD   #$0726                   ; 54A7 10830726
        BCC    b5_loc_54B4              ; 54AB 2407
        LDD    #$0726                   ; 54AD cc0726  ... stand right of it
        STD    <<4,X                    ; 54B0 ed04
        BRA    b5_loc_54BF              ; 54B2 200b
b5_loc_54B4
        CMPD   #$0795                   ; 54B4 10830795  $795 and up: ...
        BCS    b5_loc_54BF              ; 54B8 2505
        LDD    #$0815                   ; 54BA cc0815  ... stand on the platform at the lift
        STD    <<4,X                    ; 54BD ed04
b5_loc_54BF
        LDD    ,Y++                     ; 54BF eca1  depth
        STD    <<6,X                    ; 54C1 ed06
        LDD    ,Y                       ; 54C3 eca4  height
        STD    <<8,X                    ; 54C5 ed08
        LEAS   <<1,S                    ; 54C7 3261
        RTS                             ; 54C9 39

* Depth y, height z by index: cam_x below $540, $5AC, $609, $658, $684; then cam_y below $2F0; the rest
respawn_m1_yz
        FDB    $013C,$0100              ; 54CA
        FDB    $0147,$0130              ; 54CE
        FDB    $0144,$0160              ; 54D2
        FDB    $0144,$0174              ; 54D6
        FDB    $0144,$01A4              ; 54DA
        FDB    $0130,$01C0              ; 54DE
        FDB    $013F,$0240              ; 54E2

* Mission 2: as mission 1. Two gaps (broken bridges) are avoided and x is limited to $1430, the end of the way.
player_respawn_m2
        LEAS   <<-1,S                   ; 54E6 327f  ,S = index
        CLR    ,S                       ; 54E8 6fe4
        LDD    <cam_x                   ; 54EA dc3c  sections of the way by cam_x
        CMPD   #$0DB6                   ; 54EC 10830db6
        BCS    b5_loc_551A              ; 54F0 2528
        INC    ,S                       ; 54F2 6ce4  index 1: forest, second part
        CMPD   #$1010                   ; 54F4 10831010
        BCS    b5_loc_551A              ; 54F8 2520
        INC    ,S                       ; 54FA 6ce4  index 2: path between the rocks
        CMPD   #$10C5                   ; 54FC 108310c5
        BCS    b5_loc_551A              ; 5500 2518
        INC    ,S                       ; 5502 6ce4  index 3: foot of the rock face
        CMPD   #$1202                   ; 5504 10831202
        BCS    b5_loc_551A              ; 5508 2510
        CMPD   #$12D2                   ; 550A 108312d2  $1202-$12D1: below and on the rock face
        BCC    b5_loc_5518              ; 550E 2408
        LDD    <cam_y                   ; 5510 dc3f  camera still low: same entry
        CMPD   #$0160                   ; 5512 10830160
        BCS    b5_loc_551A              ; 5516 2502
b5_loc_5518
        INC    ,S                       ; 5518 6ce4  not reached: needs a lost life on top of the rock face
b5_loc_551A
        LDA    ,S                       ; 551A a6e4
        LSLA                            ; 551C 48
        LSLA                            ; 551D 48
        LDY    #respawn_m2_yz           ; 551E 108e5562
        LEAY   A,Y                      ; 5522 31a6
        LDD    <cam_x                   ; 5524 dc3c  middle of the picture
        ADDD   #$0080                   ; 5526 c30080
        STD    <<4,X                    ; 5529 ed04  x of the player
        LDD    <cam_x                   ; 552B dc3c  first gap is only reached from cam_x $C30 on
        CMPD   #$0C30                   ; 552D 10830c30
        BCS    b5_loc_5557              ; 5531 2524
        CMPD   #$0C80                   ; 5533 10830c80  camera $C30-$C7F ...
        BCC    b5_loc_5540              ; 5537 2407
        LDD    #$0CB0                   ; 5539 cc0cb0  ... x $CB0, left of the gap
        STD    <<4,X                    ; 553C ed04
        BRA    b5_loc_5557              ; 553E 2017
b5_loc_5540
        CMPD   #$0CB4                   ; 5540 10830cb4  camera $C80-$CB3 ...
        BCC    b5_loc_554D              ; 5544 2407
        LDD    #$0D34                   ; 5546 cc0d34  ... x $D34, right of it
        STD    <<4,X                    ; 5549 ed04
        BRA    b5_loc_5557              ; 554B 200a
b5_loc_554D
        LDD    #$1430                   ; 554D cc1430  not past $1430
        CMPD   <<4,X                    ; 5550 10a304
        BCC    b5_loc_5557              ; 5553 2402
        STD    <<4,X                    ; 5555 ed04  not reached: needs a lost life at the very end of the way, cam_x above $13B0
b5_loc_5557
        LDD    ,Y++                     ; 5557 eca1  depth
        STD    <<6,X                    ; 5559 ed06
        LDD    ,Y                       ; 555B eca4  height
        STD    <<8,X                    ; 555D ed08
        LEAS   <<1,S                    ; 555F 3261
        RTS                             ; 5561 39

* Depth y, height z by index: cam_x below $DB6, $1010, $10C5, $1202 (up to $12D1 while cam_y is below $160); the rest
respawn_m2_yz
        FDB    $00BC,$0100              ; 5562
        FDB    $00A5,$0100              ; 5566
        FDB    $00C9,$0100              ; 556A
        FDB    $00D5,$0090              ; 556E
        FDB    $00F5,$0130              ; 5572

* Mission 3: the walk of statues, then the hall from cam_x $1870 on.
player_respawn_m3
        LEAS   <<-1,S                   ; 5576 327f  ,S = index
        CLR    ,S                       ; 5578 6fe4
        LDD    <cam_x                   ; 557A dc3c
        CMPD   #$1870                   ; 557C 10831870
        BCS    b5_loc_5584              ; 5580 2502  camera still at the statues
        INC    ,S                       ; 5582 6ce4  1 = hall with the walls
b5_loc_5584
        LDA    ,S                       ; 5584 a6e4
        LSLA                            ; 5586 48
        LSLA                            ; 5587 48
        LDY    #respawn_m3_yz           ; 5588 108e55a0
        LEAY   A,Y                      ; 558C 31a6
        LDD    <cam_x                   ; 558E dc3c  middle of the picture
        ADDD   #$0080                   ; 5590 c30080
        STD    <<4,X                    ; 5593 ed04  x of the player
        LDD    ,Y++                     ; 5595 eca1
        STD    <<6,X                    ; 5597 ed06
        LDD    ,Y                       ; 5599 eca4
        STD    <<8,X                    ; 559B ed08
        LEAS   <<1,S                    ; 559D 3261
        RTS                             ; 559F 39

* Depth y, height z: camera left of $1870, the rest
respawn_m3_yz
        FDB    $0038,$0100              ; 55A0
        FDB    $0055,$0100              ; 55A4

* Empty; called through $FD70 at the start of the player attacks ($942A, $98E2, $99B1).
b5_nop_55a8
        RTS                             ; 55A8 39
