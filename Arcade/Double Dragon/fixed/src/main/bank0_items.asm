* bank0_items - starts at $78A2

* Once per section, after section_spawn: create the items that lie there. Record: kind, x, y, z; $FF ends the list.
* item_place_tbl has no entry for mission 3: its lists are read through words of the data behind, at $FFFF (section 0) and $0004 (section 1),
* that is from the zero page, until a byte $FF turns up. Up to 5 items at senseless places, see the bugs file.
items_place
        LDA    spawn_flags              ; 78A2 b60aae
        BITA   #$40                     ; 78A5 8540  b6 = done for this section
        LBNE   b0_loc_7931              ; 78A7 10260086  done for this section
        LDY    #item_place_tbl          ; 78AB 108e797b
        LDA    spawn_mission            ; 78AF b60b04
        LSLA                            ; 78B2 48  2 bytes per pointer
        LDY    A,Y                      ; 78B3 10aea6  missions 0-2; 3 gives $7999, the first list itself; 4 gives $799A
        LDB    spawn_section            ; 78B6 f60b05
        LSLB                            ; 78B9 58
        LDY    B,Y                      ; 78BA 10aea5  Y = list
        LDX    #items                   ; 78BD 8e075b  X = item record to try
b0_loc_78C0
        LDA    ,Y                       ; 78C0 a6a4
        CMPA   #$FF                     ; 78C2 81ff  end of the list
        BEQ    b0_loc_7929              ; 78C4 2763
b0_loc_78C6
        LDA    ,X                       ; 78C6 a684
        BITA   #$80                     ; 78C8 8580  b7 = record in use
        BNE    b0_loc_7921              ; 78CA 2655  try the next record
        LDA    ,Y                       ; 78CC a6a4
        STA    <tmp0                    ; 78CE 9700  tmp0 = kind
        JSR    item_limit               ; 78D0 bd7942  limit for this kind
        BCC    b0_loc_791B              ; 78D3 2446  enough of this kind exist: leave it out
        JSR    object_clear_bits        ; 78D5 bd6386
        LDA    #$80                     ; 78D8 8680  active
        STA    ,X                       ; 78DA a784
        LDD    #$FFFF                   ; 78DC ccffff  overwritten below
        STD    <<4,X                    ; 78DF ed04
        LDD    #$0000                   ; 78E1 cc0000
        STD    <<6,X                    ; 78E4 ed06
        LDA    <tmp0                    ; 78E6 9600
        STA    <$17,X                   ; 78E8 a78817  +$17 = kind
        PSHS   Y                        ; 78EB 3420
        LDY    #item_place_types        ; 78ED 108e7932
        ANDA   #$1F                     ; 78F1 841f
        LDA    A,Y                      ; 78F3 a6a6
        STA    <<1,X                    ; 78F5 a701  +1 = type, the sprite set
        PULS   Y                        ; 78F7 3520
        CLR    <<2,X                    ; 78F9 6f02  pose 0
        LDD    <<1,Y                    ; 78FB ec21  x
        STD    <<4,X                    ; 78FD ed04
        CLR    <<$0A,X                  ; 78FF 6f0a
        LDD    <<3,Y                    ; 7901 ec23  y
        STD    <<6,X                    ; 7903 ed06
        CLR    <<$0B,X                  ; 7905 6f0b
        LDD    <<5,Y                    ; 7907 ec25  z
        STD    <<8,X                    ; 7909 ed08
        CLR    <<$0C,X                  ; 790B 6f0c
        LDA    #$05                     ; 790D 8605  state 5 = lying
        STA    <$1B,X                   ; 790F a7881b
        CLR    <$16,X                   ; 7912 6f8816  not carried
        CLR    <$1F,X                   ; 7915 6f881f  no owner
        CLR    <$20,X                   ; 7918 6f8820
b0_loc_791B
        LEAY   >7,Y                     ; 791B 31a90007  7 bytes per entry; written with a 16 bit offset
        BRA    b0_loc_78C0              ; 791F 209f
b0_loc_7921
        LEAX   <$21,X                   ; 7921 308821
        CMPX   #$096B                   ; 7924 8c096b  16 item records; a full table ends the list
        BNE    b0_loc_78C6              ; 7927 269d
b0_loc_7929
        LDA    spawn_flags              ; 7929 b60aae
        ORA    #$40                     ; 792C 8a40  b6 = done
        STA    spawn_flags              ; 792E b70aae
b0_loc_7931
        RTS                             ; 7931 39

* Item type (+1) by kind 0-$0F; 0 = kind that no list contains.
item_place_types
        FCB    $0C,$00,$00,$0E,$0D,$11,$0F,$10,$00,$00,$00,$00,$00,$00,$12,$00 ; 7932

* In: A item kind. Out: carry set = another one may be created, and it is counted. Kinds 0 (oil drum), 3 (rock) and 4 (box) only, 2 of each.
* The counters go down when the item is freed (b5:6AA5, b5:732A). Changes A.
item_limit
        CMPA   #$00                     ; 7942 8100
        BEQ    b0_loc_7950              ; 7944 270a  0 = oil drum
        CMPA   #$04                     ; 7946 8104
        BEQ    b0_loc_795C              ; 7948 2712  4 = box
        CMPA   #$03                     ; 794A 8103
        BEQ    b0_loc_7968              ; 794C 271a  3 = rock
        BRA    b0_loc_7978              ; 794E 2028  all others are never placed
b0_loc_7950
        LDA    item0_n                  ; 7950 b60e39
        CMPA   #$02                     ; 7953 8102  two at most
        BCC    b0_loc_7978              ; 7955 2421  both exist already
        INC    item0_n                  ; 7957 7c0e39
        BRA    b0_loc_7974              ; 795A 2018
b0_loc_795C
        LDA    item4_n                  ; 795C b60e3a
        CMPA   #$02                     ; 795F 8102  two at most
        BCC    b0_loc_7978              ; 7961 2415
        INC    item4_n                  ; 7963 7c0e3a
        BRA    b0_loc_7974              ; 7966 200c
b0_loc_7968
        LDA    item3_n                  ; 7968 b60e3b
        CMPA   #$02                     ; 796B 8102  two at most; mission 2 section 4 lists three rocks, so at least one of them is missing
        BCC    b0_loc_7978              ; 796D 2409
        INC    item3_n                  ; 796F 7c0e3b
        BRA    b0_loc_7974              ; 7972 2000
b0_loc_7974
        ORCC   #$01                     ; 7974 1a01
        BRA    b0_loc_797A              ; 7976 2002
b0_loc_7978
        ANDCC  #$FE                     ; 7978 1cfe
b0_loc_797A
        RTS                             ; 797A 39

* By mission 0-2, then by section. No entry for mission 3.
item_place_tbl
        FDB    item_places_m0           ; 797B
        FDB    item_places_m1           ; 797D
        FDB    item_places_m2           ; 797F
item_places_m0
        FDB    items_m0_0               ; 7981
        FDB    items_m0_1               ; 7983
        FDB    items_m0_2               ; 7985
item_places_m1
        FDB    items_m1_0               ; 7987
        FDB    items_m1_1               ; 7989
item_places_m2
        FDB    items_m2_0               ; 798B
        FDB    items_m2_1               ; 798D
        FDB    items_m2_2               ; 798F
        FDB    items_m2_3               ; 7991
        FDB    items_m2_4               ; 7993
        FDB    items_m2_5               ; 7995
        FDB    items_m2_6               ; 7997

* Lists: kind, then x, y, z; $FF ends. The bytes $7999-$799C are also what mission 3 reads as pointers.
items_m0_0
        FCB    $FF                      ; 7999
items_m0_1
        FCB    $FF                      ; 799A
items_m0_2
        FCB    $00                      ; 799B  oil drum at x $0455, y $0139, z $0100
        FDB    $0455,$0139,$0100        ; 799C
        FCB    $00                      ; 79A2  oil drum at x $04C1, y $011D, z $0100
        FDB    $04C1,$011D,$0100        ; 79A3
        FCB    $FF                      ; 79A9
items_m1_0
        FCB    $04                      ; 79AA  box at x $05A2, y $0135, z $0100
        FDB    $05A2,$0135,$0100        ; 79AB
        FCB    $FF                      ; 79B1
items_m1_1
        FCB    $04                      ; 79B2  box at x $07A4, y $0120, z $01C0
        FDB    $07A4,$0120,$01C0        ; 79B3
        FCB    $FF                      ; 79B9
items_m2_0
        FCB    $00                      ; 79BA  oil drum at x $0953, y $00A3, z $0100
        FDB    $0953,$00A3,$0100        ; 79BB
        FCB    $FF                      ; 79C1
items_m2_1
        FCB    $FF                      ; 79C2
items_m2_2
        FCB    $FF                      ; 79C3
items_m2_3
        FCB    $03                      ; 79C4  rock at x $1098, y $00B2, z $0100
        FDB    $1098,$00B2,$0100        ; 79C5
        FCB    $03                      ; 79CB  rock at x $10D0, y $00D0, z $0100
        FDB    $10D0,$00D0,$0100        ; 79CC
        FCB    $FF                      ; 79D2
items_m2_4
        FCB    $03                      ; 79D3  rock at x $129A, y $00E7, z $0130
        FDB    $129A,$00E7,$0130        ; 79D4
        FCB    $03                      ; 79DA  rock at x $1364, y $00FD, z $0130
        FDB    $1364,$00FD,$0130        ; 79DB
        FCB    $03                      ; 79E1  rock at x $13A6, y $0119, z $0130
        FDB    $13A6,$0119,$0130        ; 79E2
        FCB    $FF                      ; 79E8
items_m2_5
        FCB    $FF                      ; 79E9
items_m2_6
        FCB    $FF                      ; 79EA

* Once per pass: all items in the picture against both players and the nine enemies. All registers kept.
items_check
        PSHS   U,Y,X,B,A                ; 79EB 3476
        LDY    #items                   ; 79ED 108e075b
b0_loc_79F1
        LDA    ,Y                       ; 79F1 a6a4
        BPL    b0_loc_7A74              ; 79F3 2a7f  b7 clear: record not in use
        PSHS   X                        ; 79F5 3410
        LDX    #item_skip_tbl           ; 79F7 8e7b0d
        LDA    <$17,Y                   ; 79FA a6a817
        ANDA   #$1F                     ; 79FD 841f  kind without the flags
        LDA    A,X                      ; 79FF a686
        PULS   X                        ; 7A01 3510  kind that takes no part
        BNE    b0_loc_7A74              ; 7A03 266f  kind takes no part
        LDA    <<2,Y                    ; 7A05 a622
        ANDA   #$7F                     ; 7A07 847f
        CMPA   #$7F                     ; 7A09 817f  $7F = invisible
        BEQ    b0_loc_7A74              ; 7A0B 2767  not drawn
        LDA    <$1B,Y                   ; 7A0D a6a81b
        ANDA   #$7F                     ; 7A10 847f
        CMPA   #$03                     ; 7A12 8103
        BEQ    b0_loc_7A74              ; 7A14 275e  state 3 = burning dynamite on the ground
        LDD    <cam_x                   ; 7A16 dc3c
        CMPD   <<4,Y                    ; 7A18 10a324  left edge of the picture against x of the item
        BCC    b0_loc_7A74              ; 7A1B 2457  left of the picture
        ADDD   #$0100                   ; 7A1D c30100  right edge
        CMPD   <<4,Y                    ; 7A20 10a324
        BCS    b0_loc_7A74              ; 7A23 254f  right of the picture
        LDA    <$17,Y                   ; 7A25 a6a817
        ANDA   #$3F                     ; 7A28 843f  with b5: a kind $0E that has it is not cleared
        CMPA   #$0E                     ; 7A2A 810e  the whip
        BNE    b0_loc_7A3E              ; 7A2C 2610  kind $0E = whip: outside of pose $13 (the lash) the marks of the last lash are cleared
        LDA    <<2,Y                    ; 7A2E a622
        ANDA   #$7F                     ; 7A30 847f
        CMPA   #$13                     ; 7A32 8113  lash
        BEQ    b0_loc_7A3E              ; 7A34 2708
        LDA    <$1D,Y                   ; 7A36 a6a81d
        ANDA   #$3F                     ; 7A39 843f  b7 = owner got his score
        STA    <$1D,Y                   ; 7A3B a7a81d
b0_loc_7A3E
        LDA    #$01                     ; 7A3E 8601  1 = the object is a player
        STA    <tmp0                    ; 7A40 9700
        LDX    #player1                 ; 7A42 8e03a2
        LDA    ,X                       ; 7A45 a684
        ANDA   #$C0                     ; 7A47 84c0
        CMPA   #$C0                     ; 7A49 81c0
        BNE    b0_loc_7A50              ; 7A4B 2603  player 1 is not in play
        JSR    item_check               ; 7A4D bd7a81
b0_loc_7A50
        LDA    #$01                     ; 7A50 8601
        STA    <tmp0                    ; 7A52 9700
        LDX    #player2                 ; 7A54 8e0400
        LDA    ,X                       ; 7A57 a684
        ANDA   #$C0                     ; 7A59 84c0
        CMPA   #$C0                     ; 7A5B 81c0
        BNE    b0_loc_7A62              ; 7A5D 2603  player 2 is not in play
        JSR    item_check               ; 7A5F bd7a81
b0_loc_7A62
        LDA    #$02                     ; 7A62 8602  2 = the object is an enemy
        STA    <tmp0                    ; 7A64 9700
        LDX    #enemies                 ; 7A66 8e045e
b0_loc_7A69
        JSR    item_check               ; 7A69 bd7a81
        LEAX   <$55,X                   ; 7A6C 308855
        CMPX   #$075B                   ; 7A6F 8c075b  nine enemies
        BNE    b0_loc_7A69              ; 7A72 26f5
b0_loc_7A74
        LEAY   <$21,Y                   ; 7A74 31a821
        CMPY   #$096B                   ; 7A77 108c096b  16 items
        LBNE   b0_loc_79F1              ; 7A7B 1026ff72
        PULS   A,B,X,Y,U,PC             ; 7A7F 35f6

* Item Y against object X. In: tmp0 = 1 player, 2 enemy. X and Y kept.
item_check
        LDA    ,X                       ; 7A81 a684
        LBPL   b0_loc_7B0C              ; 7A83 102a0085  object not active
        ANDA   #$C0                     ; 7A87 84c0
        CMPA   #$C0                     ; 7A89 81c0
        LBNE   b0_loc_7B0C              ; 7A8B 1026007d  not in play
        LDA    <$17,Y                   ; 7A8F a6a817
        ANDA   #$1F                     ; 7A92 841f
        PSHS   Y                        ; 7A94 3420
        LDY    #item_skip_tbl           ; 7A96 108e7b0d
        LDA    A,Y                      ; 7A9A a6a6
        PULS   Y                        ; 7A9C 3520
        BNE    b0_loc_7B0C              ; 7A9E 266c  kind takes no part; tested by the caller already
        LDD    <cam_x                   ; 7AA0 dc3c
        CMPD   <<4,X                    ; 7AA2 10a304
        BCC    b0_loc_7B0C              ; 7AA5 2465  object is left of the picture
        ADDD   #$0130                   ; 7AA7 c30130  up to 48 pixels outside of the right edge
        CMPD   <<4,X                    ; 7AAA 10a304
        BCS    b0_loc_7B0C              ; 7AAD 255d  object is too far right
        LDA    <tmp0                    ; 7AAF 9600
        BEQ    b0_loc_7ABB              ; 7AB1 2708  0 would mean: test the state. Never taken, both callers give 1 or 2
        CMPY   <$1F,X                   ; 7AB3 10ac881f  compares energy and damage of X with the address of the item; the owner +$1F of the item was meant (CMPX $1F,Y), so the owner is not left out
        BEQ    b0_loc_7B0C              ; 7AB7 2753  practically never equal, see above
        BRA    b0_loc_7AC4              ; 7AB9 2009
b0_loc_7ABB
        LDA    <$1B,X                   ; 7ABB a6881b  never executed: state 3 (dazed) would be left out
        ANDA   #$7F                     ; 7ABE 847f
        CMPA   #$03                     ; 7AC0 8103
        BEQ    b0_loc_7B0C              ; 7AC2 2748
b0_loc_7AC4
        JSR    item_boxes               ; 7AC4 bd7d14
        BCC    b0_loc_7B0C              ; 7AC7 2443  one of the two has no box in this pose
        JSR    item_overlap             ; 7AC9 bd7d92
        BCS    b0_loc_7AD3              ; 7ACC 2505  they touch
        JSR    item_hit_in_flight       ; 7ACE bd7caa  no contact: the player may have hit the item in flight
        BRA    b0_loc_7B0C              ; 7AD1 2039
b0_loc_7AD3
        JSR    item_contact             ; 7AD3 bd7b2d  effect by kind
        LDA    <$34,X                   ; 7AD6 a68834
        BPL    b0_loc_7B0C              ; 7AD9 2a31  nothing noted: only the kinds that can be picked up or knock down go on
        LDA    <$34,X                   ; 7ADB a68834
        ANDA   #$FD                     ; 7ADE 84fd  +$34 b1 = the item moves
        STA    <$34,X                   ; 7AE0 a78834
        LDA    <$34,Y                   ; 7AE3 a6a834  +$34 of an item lies in the record behind it (its +$13), items are $21 long
        ANDA   #$FE                     ; 7AE6 84fe
        STA    <$34,Y                   ; 7AE8 a7a834
        LDB    <$1B,Y                   ; 7AEB e6a81b
        ANDB   #$7F                     ; 7AEE c47f
        CMPB   #$02                     ; 7AF0 c102  state 2 = thrown, flies
        BNE    b0_loc_7AFC              ; 7AF2 2608  not thrown
        LDA    <$34,Y                   ; 7AF4 a6a834
        ORA    #$01                     ; 7AF7 8a01  b0 = the item flies, bank 5 lets it hit players then
        STA    <$34,Y                   ; 7AF9 a7a834
b0_loc_7AFC
        PSHS   Y                        ; 7AFC 3420
        LDY    #item_moving_tbl         ; 7AFE 108e7b21
        LDA    <$34,X                   ; 7B02 a68834  b1 = the item moves, see b5:66F1 and b5:6730
        ORA    B,Y                      ; 7B05 aaa5  the table has 12 entries: the states $11 (knife that has hit) and $13 (kicked drum) read code, $A6 and $1B, with b1 set by chance
        STA    <$34,X                   ; 7B07 a78834
        PULS   Y                        ; 7B0A 3520
b0_loc_7B0C
        RTS                             ; 7B0C 39

* By item kind 0-$13: not 0 = takes no part (lift 1, roller 2, effect 8, wall $0A, door panels $0C and $0D, pictures $10 up).
item_skip_tbl
        FCB    $00,$FF,$FF,$00,$00,$00,$00,$00,$FF,$00,$FF,$00,$FF,$FF,$00,$00 ; 7B0D
        FCB    $FF,$FF,$FF,$FF          ; 7B1D

* By item state 0-$0B: b1 for +$34 of the object = the item moves (1 ejected, 2 thrown, 6 rolling, 7 rebound).
item_moving_tbl
        FCB    $00,$02,$02,$00,$00,$00,$02,$02,$00,$00,$00,$00 ; 7B21

* Item Y touches X: effect by kind. An item at rest (state 5) is only noted. X, Y kept.
item_contact
        PSHS   Y,X                      ; 7B2D 3430
        STY    <ptr_0e                  ; 7B2F 109f0e  for the routines, Y is needed for the table
        LDA    <$1B,Y                   ; 7B32 a6a81b
        ANDA   #$7F                     ; 7B35 847f
        CMPA   #$05                     ; 7B37 8105  state 5 = at rest
        BNE    b0_loc_7B40              ; 7B39 2605  not at rest
        JSR    set_item_touched         ; 7B3B bd7c9a  can be picked up
        BRA    b0_loc_7B4C              ; 7B3E 200c
b0_loc_7B40
        LDA    <$17,Y                   ; 7B40 a6a817
        ANDA   #$1F                     ; 7B43 841f
        LSLA                            ; 7B45 48  2 bytes per entry
        LDY    #item_contact_tbl        ; 7B46 108e7b4e
        JSR    [A,Y]                    ; 7B4A adb6
b0_loc_7B4C
        PULS   X,Y,PC                   ; 7B4C 35b0

* By item kind 0-$0F. no_event = kinds that never come here.
item_contact_tbl
        FDB    item_contact_0           ; 7B4E  0 oil drum
        FDB    no_event                 ; 7B50  1 lift
        FDB    no_event                 ; 7B52  2 roller
        FDB    item_contact_3           ; 7B54  3 rock
        FDB    item_contact_4           ; 7B56  4 box
        FDB    item_contact_5           ; 7B58  5 dynamite
        FDB    item_contact_6           ; 7B5A  6 knife
        FDB    item_contact_7           ; 7B5C  7 bat, hits through the pose of its owner
        FDB    no_event                 ; 7B5E  8 short effect
        FDB    item_contact_9           ; 7B60  9 statue with spear
        FDB    no_event                 ; 7B62  $0A breaking wall
        FDB    item_contact_B           ; 7B64  $0B stone block out of the wall
        FDB    no_event                 ; 7B66  $0C door panel
        FDB    no_event                 ; 7B68  $0D lift door
        FDB    item_contact_E           ; 7B6A  $0E whip
        FDB    item_contact_F           ; 7B6C  $0F bullet

* Oil drum (kind 0): damage 6; whether it hits is decided in bank 5 by b1 of +$34 (item_hit).
item_contact_0
        LDA    #$06                     ; 7B6E 8606
        STA    <$20,X                   ; 7B70 a78820
        JSR    set_item_touched         ; 7B73 bd7c9a
        RTS                             ; 7B76 39

* Rock (kind 3): damage 6. A rock that moves; at rest it does not come here.
item_contact_3
        LDA    #$06                     ; 7B77 8606
        STA    <$20,X                   ; 7B79 a78820
        JSR    set_item_touched         ; 7B7C bd7c9a
        RTS                             ; 7B7F 39

* Box (kind 4): damage 5.
item_contact_4
        LDA    #$05                     ; 7B80 8605
        STA    <$20,X                   ; 7B82 a78820
        JSR    set_item_touched         ; 7B85 bd7c9a
        RTS                             ; 7B88 39

* Dynamite (kind 5): in state 4 (explosion) damage $20 and knocked down, friend and foe; no contact in state 1 (ejected).
item_contact_5
        LDY    <ptr_0e                  ; 7B89 109e0e
        LDA    <$1B,Y                   ; 7B8C a6a81b
        ANDA   #$7F                     ; 7B8F 847f
        CMPA   #$01                     ; 7B91 8101  state 1 = just knocked out of the hand
        BEQ    b0_loc_7BB3              ; 7B93 271e
        CMPA   #$04                     ; 7B95 8104  state 4 = explosion
        BNE    b0_loc_7BB0              ; 7B97 2617  not exploding: only noted
        LDA    #$20                     ; 7B99 8620  half of the full energy of a player ($40)
        STA    <$20,X                   ; 7B9B a78820
        LDA    #$01                     ; 7B9E 8601  state 1 = knocked down
        STA    <$23,X                   ; 7BA0 a78823
        LDA    #$01                     ; 7BA3 8601  reaction 1
        STA    <$22,X                   ; 7BA5 a78822
        LDA    #$10                     ; 7BA8 8610  16 hits in a row: nobody stays on his feet
        STA    <$25,X                   ; 7BAA a78825
        JSR    set_hit_pending          ; 7BAD bd7c90  carried out by damage_apply
b0_loc_7BB0
        JSR    set_item_touched         ; 7BB0 bd7c9a
b0_loc_7BB3
        RTS                             ; 7BB3 39

* Knife (kind 6): damage $10, except in state 1 (ejected).
item_contact_6
        LDY    <ptr_0e                  ; 7BB4 109e0e
        LDA    <$1B,Y                   ; 7BB7 a6a81b
        ANDA   #$7F                     ; 7BBA 847f
        CMPA   #$01                     ; 7BBC 8101  just knocked out of the hand
        BEQ    b0_loc_7BC8              ; 7BBE 2708
        LDA    #$10                     ; 7BC0 8610  bank 5 decides whether it hits
        STA    <$20,X                   ; 7BC2 a78820
        JSR    set_item_touched         ; 7BC5 bd7c9a
b0_loc_7BC8
        RTS                             ; 7BC8 39

* Bat (kind 7): only noted when it is lying (state 5); item_contact handles that state itself.
item_contact_7
        LDY    <ptr_0e                  ; 7BC9 109e0e
        LDA    <$1B,Y                   ; 7BCC a6a81b
        ANDA   #$7F                     ; 7BCF 847f
        CMPA   #$05                     ; 7BD1 8105
        BNE    b0_loc_7BD8              ; 7BD3 2603
        JSR    set_item_touched         ; 7BD5 bd7c9a  never executed, see the header
b0_loc_7BD8
        RTS                             ; 7BD8 39

* Statue with spear (kind 9, mission 3): damage $20, reaction 7, at once.
item_contact_9
        LDA    #$20                     ; 7BD9 8620
        STA    <$20,X                   ; 7BDB a78820
        LDA    #$07                     ; 7BDE 8607  reaction 7
        STA    <$22,X                   ; 7BE0 a78822
        LDA    #$01                     ; 7BE3 8601  state 1 = knocked down
        STA    <$23,X                   ; 7BE5 a78823
        JSR    set_hit_pending          ; 7BE8 bd7c90  without asking bank 5
        JSR    set_item_touched         ; 7BEB bd7c9a
        RTS                             ; 7BEE 39

* Stone block out of the wall (kind $0B, mission 3): damage $14, reaction 7, at once.
item_contact_B
        LDA    #$14                     ; 7BEF 8614
        STA    <$20,X                   ; 7BF1 a78820
        LDA    #$07                     ; 7BF4 8607  reaction 7
        STA    <$22,X                   ; 7BF6 a78822
        LDA    #$01                     ; 7BF9 8601  state 1 = knocked down
        STA    <$23,X                   ; 7BFB a78823
        JSR    set_hit_pending          ; 7BFE bd7c90
        JSR    set_item_touched         ; 7C01 bd7c9a
        RTS                             ; 7C04 39

* Whip (kind $0E): held by its owner (state 0) it hits in pose $13 with damage 3. A player who swings it gets the score once per lash.
item_contact_E
        LDY    <ptr_0e                  ; 7C05 109e0e
        LDA    <$1B,Y                   ; 7C08 a6a81b
        ANDA   #$7F                     ; 7C0B 847f
        CMPA   #$05                     ; 7C0D 8105  lying: only noted; item_contact has done that already
        BEQ    b0_loc_7C62              ; 7C0F 2751  lies on the floor
        CMPA   #$00                     ; 7C11 8100  only while it is held
        BNE    b0_loc_7C65              ; 7C13 2650
        LDA    <<2,Y                    ; 7C15 a622
        ANDA   #$7F                     ; 7C17 847f
        CMPA   #$13                     ; 7C19 8113  $13 = the lash is stretched out
        BNE    b0_loc_7C65              ; 7C1B 2648  not the lash
        LDA    <<1,X                    ; 7C1D a601
        ANDA   #$3F                     ; 7C1F 843f
        CMPA   #$08                     ; 7C21 8108  players and types below 8 become dazed (state 3), the others are hit (state 1)
        BCC    b0_loc_7C2F              ; 7C23 240a  type 8 and up
        LDB    #$03                     ; 7C25 c603
        STB    <$23,X                   ; 7C27 e78823
        INC    <$25,X                   ; 7C2A 6c8825  one more hit in a row
        BRA    b0_loc_7C34              ; 7C2D 2005
b0_loc_7C2F
        LDA    #$01                     ; 7C2F 8601
        STA    <$23,X                   ; 7C31 a78823
b0_loc_7C34
        LDA    #$03                     ; 7C34 8603
        STA    <$20,X                   ; 7C36 a78820
        LDA    #$00                     ; 7C39 8600
        STA    <$22,X                   ; 7C3B a78822  reaction 0
        PSHS   Y,X                      ; 7C3E 3430
        LDX    <$1F,Y                   ; 7C40 aea81f  X = owner
        LDA    <<1,X                    ; 7C43 a601
        CMPA   #$01                     ; 7C45 8101  only players
        BHI    b0_loc_7C5B              ; 7C47 2212  enemy as owner: no score
        LDA    <$1D,Y                   ; 7C49 a6a81d
        BMI    b0_loc_7C5B              ; 7C4C 2b0d  b7 of +$1D of the item = score given
        LDA    #$0B                     ; 7C4E 860b  score entry $0B
        JSR    score_add                ; 7C50 bd42d3
        LDA    <$1D,Y                   ; 7C53 a6a81d
        ORA    #$80                     ; 7C56 8a80
        STA    <$1D,Y                   ; 7C58 a7a81d
b0_loc_7C5B
        PULS   X,Y                      ; 7C5B 3530
        JSR    set_hit_pending          ; 7C5D bd7c90  also repeated in the following passes of the same lash
        BNE    b0_loc_7C65              ; 7C60 2603  always
b0_loc_7C62
        JSR    set_item_touched         ; 7C62 bd7c9a  never executed, see above
b0_loc_7C65
        RTS                             ; 7C65 39

* Bullet (kind $0F) of the last boss, players only: the damage is the whole energy, so one bullet kills.
item_contact_F
        LDY    <ptr_0e                  ; 7C66 109e0e
        LDA    <<1,X                    ; 7C69 a601
        ANDA   #$3F                     ; 7C6B 843f
        CMPA   #$01                     ; 7C6D 8101
        BHI    b0_loc_7C8F              ; 7C6F 221e  enemies are not hit
        LDA    <<2,Y                    ; 7C71 a622
        ANDA   #$7F                     ; 7C73 847f
        CMPA   #$00                     ; 7C75 8100  pose 0 = flying bullet
        BNE    b0_loc_7C8F              ; 7C77 2616
        LDA    <$1F,X                   ; 7C79 a6881f  damage = energy
        STA    <$20,X                   ; 7C7C a78820
        LDA    #$01                     ; 7C7F 8601  state 1, reaction 1
        STA    <$23,X                   ; 7C81 a78823
        LDA    #$01                     ; 7C84 8601
        STA    <$22,X                   ; 7C86 a78822
        JSR    set_hit_pending          ; 7C89 bd7c90
        JSR    set_item_touched         ; 7C8C bd7c9a  bank 5 takes the bullet away (b5:68A2)
b0_loc_7C8F
        RTS                             ; 7C8F 39

* b0 of +$15 of X = hit pending, see damage_apply. Changes A.
set_hit_pending
        LDA    <$15,X                   ; 7C90 a68815
        ORA    #$01                     ; 7C93 8a01
        STA    <$15,X                   ; 7C95 a78815
        RTS                             ; 7C98 39

* Empty entry, also in the tables at $508A-$50CC.
no_event
        RTS                             ; 7C99 39

* +$34 b7 = touches an item, +$35 = the item. In: X, ptr_0e = item. Used by bank 5 for picking up and being hit. Changes A, Y.
set_item_touched
        LDY    <ptr_0e                  ; 7C9A 109e0e
        LDA    <$34,X                   ; 7C9D a68834
        ORA    #$80                     ; 7CA0 8a80
        STA    <$34,X                   ; 7CA2 a78834
        STY    <$35,X                   ; 7CA5 10af8835
        RTS                             ; 7CA9 39

* No contact with the body: a player can knock a flying knife (kind 6, state 2) out of the air with the attack box of his kick or blow.
* In: X, Y, the item box in tmp1-tmp6. Out: carry set = done. The poses are the hitting ones of a jump kick ($19) and the attacks 1, 3, 6 and 8.
item_hit_in_flight
        LDA    <tmp0                    ; 7CAA 9600
        CMPA   #$01                     ; 7CAC 8101  players only
        BNE    b0_loc_7D11              ; 7CAE 2661  enemies cannot do that
        LDA    <$17,Y                   ; 7CB0 a6a817
        ANDA   #$1F                     ; 7CB3 841f
        CMPA   #$06                     ; 7CB5 8106  knives only
        BNE    b0_loc_7D11              ; 7CB7 2658
        LDA    <$1B,Y                   ; 7CB9 a6a81b
        ANDA   #$7F                     ; 7CBC 847f
        CMPA   #$02                     ; 7CBE 8102  state 2 = thrown
        BNE    b0_loc_7D11              ; 7CC0 264f
        LDB    <<2,X                    ; 7CC2 e602
        ANDB   #$7F                     ; 7CC4 c47f
        CMPB   #$19                     ; 7CC6 c119  jump kick
        BEQ    b0_loc_7CD8              ; 7CC8 270e
        CMPB   #$1F                     ; 7CCA c11f  attack 1
        BEQ    b0_loc_7CD8              ; 7CCC 270a
        CMPB   #$37                     ; 7CCE c137  attacks 3 and 6
        BEQ    b0_loc_7CD8              ; 7CD0 2706
        CMPB   #$3A                     ; 7CD2 c13a  attack 8, turning blow on a dazed opponent
        BEQ    b0_loc_7CD8              ; 7CD4 2702
        BRA    b0_loc_7D11              ; 7CD6 2039
b0_loc_7CD8
        PSHS   Y                        ; 7CD8 3420
        LSLB                            ; 7CDA 58  pose * 2
        CLRA                            ; 7CDB 4f
        LDY    #hit_pose_tbl            ; 7CDC 108e6ee0
        LDY    D,Y                      ; 7CE0 10aeab  hit sets of the pose
        LDY    ,Y                       ; 7CE3 10aea4  set of class 0 = player
        LDY    <<4,Y                    ; 7CE6 10ae24  attack box: x and z offset, width, height
        LDD    ,Y++                     ; 7CE9 eca1
        STA    <tmp7                    ; 7CEB 9707  replaces the body box in $07-$0C
        STB    <tmp9                    ; 7CED d709
        LDD    #$0006                   ; 7CEF cc0006  offset 0 and size 6 in depth
        STA    <tmp8                    ; 7CF2 9708
        STB    <tmp11                   ; 7CF4 d70b
        LDD    ,Y++                     ; 7CF6 eca1
        STA    <tmp10                   ; 7CF8 970a
        STB    <tmp12                   ; 7CFA d70c
        PULS   Y                        ; 7CFC 3520
        JSR    item_overlap             ; 7CFE bd7d92  attack box against the item box
        BCC    b0_loc_7D11              ; 7D01 240e  missed
        LDA    #$01                     ; 7D03 8601  state 1 = ejected: it falls down harmless
        STA    <$1B,Y                   ; 7D05 a7a81b  state 1
        LDA    #$90                     ; 7D08 8690  clash
        JSR    sound_play               ; 7D0A bd44cd
        ORCC   #$01                     ; 7D0D 1a01
        BRA    b0_loc_7D13              ; 7D0F 2002
b0_loc_7D11
        ANDCC  #$FE                     ; 7D11 1cfe
b0_loc_7D13
        RTS                             ; 7D13 39

* Item box of Y to tmp1-tmp6, body box of X to tmp7-tmp12: offsets x, y, z, then sizes x, y, z. Out: carry clear = one of them has none.
* X, Y, U kept.
item_boxes
        PSHS   U,Y,X                    ; 7D14 3470
        LDU    #item_box_tbl            ; 7D16 ce7e30
        LDA    <$17,Y                   ; 7D19 a6a817  list of the kind
        ANDA   #$1F                     ; 7D1C 841f
        LSLA                            ; 7D1E 48
        LDU    A,U                      ; 7D1F eec6
        CLRA                            ; 7D21 4f
        LDB    <<2,Y                    ; 7D22 e622
        ANDB   #$7F                     ; 7D24 c47f
        CMPB   #$7F                     ; 7D26 c17f
        BEQ    b0_loc_7D8E              ; 7D28 2764  pose $7F: not drawn
        LSLB                            ; 7D2A 58
        ROLA                            ; 7D2B 49
        LDU    D,U                      ; 7D2C eecb  box of the pose
        LDA    ,U+                      ; 7D2E a6c0  offset x
        STA    <tmp1                    ; 7D30 9701
        LDA    ,U+                      ; 7D32 a6c0  offset y (depth)
        STA    <tmp2                    ; 7D34 9702
        LDA    ,U+                      ; 7D36 a6c0  offset z (height)
        STA    <tmp3                    ; 7D38 9703
        LDA    ,U+                      ; 7D3A a6c0  size x
        STA    <tmp4                    ; 7D3C 9704
        LDA    ,U+                      ; 7D3E a6c0  size y
        STA    <tmp5                    ; 7D40 9705
        LDA    ,U+                      ; 7D42 a6c0  size z
        STA    <tmp6                    ; 7D44 9706
        LDB    <<2,X                    ; 7D46 e602
        ANDB   #$7F                     ; 7D48 c47f
        CMPB   #$7F                     ; 7D4A c17f  the object is not drawn: the partner shows both
        BEQ    b0_loc_7D8E              ; 7D4C 2740  no box
        LSLB                            ; 7D4E 58
        CLRA                            ; 7D4F 4f
        LDU    #hit_pose_tbl            ; 7D50 ce6ee0
        LDU    D,U                      ; 7D53 eecb
        CMPU   #hit_pose_none           ; 7D55 11836fde  pose without a body
        BEQ    b0_loc_7D8E              ; 7D59 2733
        PSHS   Y                        ; 7D5B 3420
        LDY    #hit_class_tbl           ; 7D5D 108e6a76
        LDA    <<1,X                    ; 7D61 a601
        LDA    A,Y                      ; 7D63 a6a6  class of the type; b1/b2 of +$16 are not looked at here
        LSLA                            ; 7D65 48
        PULS   Y                        ; 7D66 3520
        LDU    A,U                      ; 7D68 eec6
        CMPU   #hit_set_none            ; 7D6A 11836fea  no body for this class
        BEQ    b0_loc_7D8E              ; 7D6E 271e
        LDU    <<2,U                    ; 7D70 ee42  body box
        LDA    ,U+                      ; 7D72 a6c0
        STA    <tmp7                    ; 7D74 9707  offset x
        LDA    #$00                     ; 7D76 8600  offset 0 in depth
        STA    <tmp8                    ; 7D78 9708
        LDA    ,U+                      ; 7D7A a6c0
        STA    <tmp9                    ; 7D7C 9709  offset z
        LDA    ,U+                      ; 7D7E a6c0
        STA    <tmp10                   ; 7D80 970a  size x
        LDA    #$04                     ; 7D82 8604  a body is 4 deep
        STA    <tmp11                   ; 7D84 970b
        LDA    ,U+                      ; 7D86 a6c0
        STA    <tmp12                   ; 7D88 970c  size z
        ORCC   #$01                     ; 7D8A 1a01
        BRA    b0_loc_7D90              ; 7D8C 2002
b0_loc_7D8E
        ANDCC  #$FE                     ; 7D8E 1cfe  no test possible
b0_loc_7D90
        PULS   X,Y,U,PC                 ; 7D90 35f0

* Overlap test of the box of item Y (tmp1-tmp6) and the box of object X (tmp7-tmp12) in x, y and z. Out: carry set = overlap. X, Y kept.
* On each axis the distance of the lower edges must not exceed the size of the lower box. Only the low byte is compared: 256 pixels apart count as 0.
item_overlap
        LDA    <tmp1                    ; 7D92 9601
        LDB    <tmp4                    ; 7D94 d604
        PSHS   X                        ; 7D96 3410
        TFR    Y,X                      ; 7D98 1f21  X = item for the subroutine
        JSR    box_left_edge            ; 7D9A bd6e6f  left edge of the item, mirrored with its facing
        PULS   X                        ; 7D9D 3510
        STD    box1_x                   ; 7D9F fd0a7a
        LDA    <tmp7                    ; 7DA2 9607
        LDB    <tmp10                   ; 7DA4 d60a
        JSR    box_left_edge            ; 7DA6 bd6e6f  left edge of the body
        STD    box2_x                   ; 7DA9 fd0a87
        LDD    box1_x                   ; 7DAC fc0a7a
        CMPD   box2_x                   ; 7DAF 10b30a87  find the box that is further left
        BCS    b0_loc_7DC1              ; 7DB3 250c
        LDD    box1_x                   ; 7DB5 fc0a7a
        SUBD   box2_x                   ; 7DB8 b30a87  how far the item is to the right
        CMPB   <tmp10                   ; 7DBB d10a  the body: against its width
        BHI    b0_loc_7E2D              ; 7DBD 226e  apart in x
        BRA    b0_loc_7DCB              ; 7DBF 200a
b0_loc_7DC1
        LDD    box2_x                   ; 7DC1 fc0a87
        SUBD   box1_x                   ; 7DC4 b30a7a  how far the body is to the right
        CMPB   <tmp4                    ; 7DC7 d104  the item: against its width
        BHI    b0_loc_7E2D              ; 7DC9 2262
b0_loc_7DCB
        LDB    <tmp2                    ; 7DCB d602  depth
        SEX                             ; 7DCD 1d
        ADDD   <<6,Y                    ; 7DCE e326
        STD    box1_pos                 ; 7DD0 fd0a7c  front edge of the item
        LDB    <tmp8                    ; 7DD3 d608
        SEX                             ; 7DD5 1d
        ADDD   <<6,X                    ; 7DD6 e306
        STD    box2_pos                 ; 7DD8 fd0a89  front edge of the body
        LDD    box1_pos                 ; 7DDB fc0a7c
        CMPD   box2_pos                 ; 7DDE 10b30a89
        BCS    b0_loc_7DF0              ; 7DE2 250c
        LDD    box1_pos                 ; 7DE4 fc0a7c
        SUBD   box2_pos                 ; 7DE7 b30a89  how far the item is behind
        CMPB   <tmp11                   ; 7DEA d10b  against the depth of the body
        BHI    b0_loc_7E2D              ; 7DEC 223f  apart in depth
        BRA    b0_loc_7DFA              ; 7DEE 200a
b0_loc_7DF0
        LDD    box2_pos                 ; 7DF0 fc0a89
        SUBD   box1_pos                 ; 7DF3 b30a7c  how far the body is behind
        CMPB   <tmp5                    ; 7DF6 d105  against the depth of the item
        BHI    b0_loc_7E2D              ; 7DF8 2233
b0_loc_7DFA
        LDB    <tmp3                    ; 7DFA d603  height
        SEX                             ; 7DFC 1d
        ADDD   <<8,Y                    ; 7DFD e328
        STD    box1_pos                 ; 7DFF fd0a7c  bottom of the item
        LDB    <tmp9                    ; 7E02 d609
        SEX                             ; 7E04 1d
        ADDD   <<8,X                    ; 7E05 e308
        STD    box2_pos                 ; 7E07 fd0a89  bottom of the body
        LDD    box1_pos                 ; 7E0A fc0a7c
        CMPD   box2_pos                 ; 7E0D 10b30a89
        BCS    b0_loc_7E1F              ; 7E11 250c
        LDD    box1_pos                 ; 7E13 fc0a7c
        SUBD   box2_pos                 ; 7E16 b30a89  how far the item is higher
        CMPB   <tmp12                   ; 7E19 d10c  against the height of the body
        BHI    b0_loc_7E2D              ; 7E1B 2210  apart in height
        BRA    b0_loc_7E29              ; 7E1D 200a
b0_loc_7E1F
        LDD    box2_pos                 ; 7E1F fc0a89
        SUBD   box1_pos                 ; 7E22 b30a7c  how far the body is higher
        CMPB   <tmp6                    ; 7E25 d106  against the height of the item
        BHI    b0_loc_7E2D              ; 7E27 2204
b0_loc_7E29
        ORCC   #$01                     ; 7E29 1a01  contact
        BRA    b0_loc_7E2F              ; 7E2B 2002
b0_loc_7E2D
        ANDCC  #$FE                     ; 7E2D 1cfe  no contact
b0_loc_7E2F
        RTS                             ; 7E2F 39

* Item boxes by kind and pose. Box: signed offsets x, y, z, sizes x, y, z. All sizes 0 = no contact in this pose.
item_box_tbl
        FDB    item_box_kind0           ; 7E30
        FDB    item_box_kind1           ; 7E32
        FDB    item_box_kind1           ; 7E34
        FDB    item_box_kind1           ; 7E36
        FDB    item_box_kind4           ; 7E38
        FDB    item_box_kind5           ; 7E3A
        FDB    item_box_kind6           ; 7E3C
        FDB    item_box_kind7           ; 7E3E
        FDB    item_box_kind8           ; 7E40
        FDB    item_box_kind8           ; 7E42
        FDB    item_box_kindA           ; 7E44
        FDB    item_box_kindA           ; 7E46
        FDB    item_box_kindC           ; 7E48
        FDB    item_box_kindC           ; 7E4A
        FDB    item_box_kindC           ; 7E4C
        FDB    item_box_kindF           ; 7E4E

* Oil drum (kind 0): box by pose, poses 0-$F.
item_box_kind0
        FDB    item_box_none            ; 7E50
        FDB    item_box_none            ; 7E52
        FDB    item_box_none            ; 7E54
        FDB    item_box_none            ; 7E56
        FDB    item_box_7E76            ; 7E58
        FDB    item_box_7E76            ; 7E5A
        FDB    item_box_7E76            ; 7E5C
        FDB    item_box_7E76            ; 7E5E
        FDB    item_box_7E76            ; 7E60
        FDB    item_box_7E76            ; 7E62
        FDB    item_box_7E76            ; 7E64
        FDB    item_box_7E76            ; 7E66
        FDB    item_box_7E76            ; 7E68
        FDB    item_box_7E76            ; 7E6A
        FDB    item_box_7E7C            ; 7E6C
        FDB    item_box_7E82            ; 7E6E
item_box_none
        FCB    $00,$00,$00,$00,$00,$00  ; 7E70  no box
item_box_7E76
        FCB    $FE,$F0,$FE,$18,$30,$18  ; 7E76
item_box_7E7C
        FCB    $E0,$00,$00,$20,$14,$14  ; 7E7C
item_box_7E82
        FCB    $F0,$00,$08,$18,$14,$20  ; 7E82

* Lift, roller and rock (kinds 1-3): box by pose, poses 0-4; used for the rock only.
item_box_kind1
        FDB    item_box_7E92            ; 7E88
        FDB    item_box_7E92            ; 7E8A
        FDB    item_box_7E92            ; 7E8C
        FDB    item_box_none            ; 7E8E
        FDB    item_box_7E92            ; 7E90
item_box_7E92
        FCB    $FE,$FA,$FE,$16,$1C,$16  ; 7E92

* Box (kind 4): box by pose, poses 0-5.
item_box_kind4
        FDB    item_box_7EA4            ; 7E98
        FDB    item_box_none            ; 7E9A
        FDB    item_box_7EA4            ; 7E9C
        FDB    item_box_7EA4            ; 7E9E
        FDB    item_box_7EA4            ; 7EA0
        FDB    item_box_none            ; 7EA2
item_box_7EA4
        FCB    $FE,$EE,$FE,$16,$34,$16  ; 7EA4

* Dynamite (kind 5): box by pose, poses 0-$1E; $1A-$1E = explosion.
item_box_kind5
        FDB    item_box_none            ; 7EAA
        FDB    item_box_none            ; 7EAC
        FDB    item_box_none            ; 7EAE
        FDB    item_box_none            ; 7EB0
        FDB    item_box_none            ; 7EB2
        FDB    item_box_none            ; 7EB4
        FDB    item_box_none            ; 7EB6
        FDB    item_box_none            ; 7EB8
        FDB    item_box_none            ; 7EBA
        FDB    item_box_none            ; 7EBC
        FDB    item_box_none            ; 7EBE
        FDB    item_box_none            ; 7EC0
        FDB    item_box_none            ; 7EC2
        FDB    item_box_none            ; 7EC4
        FDB    item_box_none            ; 7EC6
        FDB    item_box_none            ; 7EC8
        FDB    item_box_none            ; 7ECA
        FDB    item_box_none            ; 7ECC
        FDB    item_box_none            ; 7ECE
        FDB    item_box_none            ; 7ED0
        FDB    item_box_none            ; 7ED2
        FDB    item_box_none            ; 7ED4
        FDB    item_box_7EE8            ; 7ED6
        FDB    item_box_none            ; 7ED8
        FDB    item_box_none            ; 7EDA
        FDB    item_box_none            ; 7EDC
        FDB    item_box_7EEE            ; 7EDE
        FDB    item_box_7EEE            ; 7EE0
        FDB    item_box_7EEE            ; 7EE2
        FDB    item_box_7EEE            ; 7EE4
        FDB    item_box_7EEE            ; 7EE6
item_box_7EE8
        FCB    $FA,$FC,$00,$0C,$08,$06  ; 7EE8  lying stick
item_box_7EEE
        FCB    $F1,$F1,$F1,$1E,$1E,$1E  ; 7EEE  explosion: 30 pixels each way

* Knife (kind 6): box by pose, poses 0-$18; $11-$15 = flying and lying.
item_box_kind6
        FDB    item_box_none            ; 7EF4
        FDB    item_box_none            ; 7EF6
        FDB    item_box_none            ; 7EF8
        FDB    item_box_none            ; 7EFA
        FDB    item_box_none            ; 7EFC
        FDB    item_box_none            ; 7EFE
        FDB    item_box_none            ; 7F00
        FDB    item_box_none            ; 7F02
        FDB    item_box_none            ; 7F04
        FDB    item_box_none            ; 7F06
        FDB    item_box_none            ; 7F08
        FDB    item_box_none            ; 7F0A
        FDB    item_box_none            ; 7F0C
        FDB    item_box_none            ; 7F0E
        FDB    item_box_none            ; 7F10
        FDB    item_box_none            ; 7F12
        FDB    item_box_none            ; 7F14
        FDB    item_box_7F26            ; 7F16
        FDB    item_box_7F26            ; 7F18
        FDB    item_box_7F26            ; 7F1A
        FDB    item_box_7F26            ; 7F1C
        FDB    item_box_7F26            ; 7F1E
        FDB    item_box_none            ; 7F20
        FDB    item_box_none            ; 7F22
        FDB    item_box_none            ; 7F24
item_box_7F26
        FCB    $FA,$FA,$FE,$0C,$0C,$08  ; 7F26

* Bat (kind 7): box by pose, poses 0-$F; $0A = lying.
item_box_kind7
        FDB    item_box_none            ; 7F2C
        FDB    item_box_none            ; 7F2E
        FDB    item_box_none            ; 7F30
        FDB    item_box_none            ; 7F32
        FDB    item_box_none            ; 7F34
        FDB    item_box_none            ; 7F36
        FDB    item_box_none            ; 7F38
        FDB    item_box_none            ; 7F3A
        FDB    item_box_none            ; 7F3C
        FDB    item_box_none            ; 7F3E
        FDB    item_box_7F4C            ; 7F40
        FDB    item_box_none            ; 7F42
        FDB    item_box_none            ; 7F44
        FDB    item_box_none            ; 7F46
        FDB    item_box_none            ; 7F48
        FDB    item_box_none            ; 7F4A
item_box_7F4C
        FCB    $F4,$FC,$00,$18,$08,$08  ; 7F4C

* Kinds 8 and 9: box by pose, poses 0-2; statue with the spear out = pose 1.
item_box_kind8
        FDB    item_box_none            ; 7F52
        FDB    item_box_7F58            ; 7F54
        FDB    item_box_none            ; 7F56
item_box_7F58
        FCB    $90,$F0,$B0,$18,$18,$10  ; 7F58  spear: x -112 to -88, mirrored with the facing

* Kinds $0A and $0B: box by pose, poses 0-6; the stone block grows out of the wall.
item_box_kindA
        FDB    item_box_none            ; 7F5E
        FDB    item_box_none            ; 7F60
        FDB    item_box_7F6C            ; 7F62
        FDB    item_box_7F72            ; 7F64
        FDB    item_box_7F78            ; 7F66
        FDB    item_box_7F7E            ; 7F68
        FDB    item_box_7F84            ; 7F6A
item_box_7F6C
        FCB    $10,$F8,$DB,$14,$0C,$25  ; 7F6C
item_box_7F72
        FCB    $14,$F0,$DB,$14,$14,$25  ; 7F72
item_box_7F78
        FCB    $18,$E8,$DB,$14,$1C,$25  ; 7F78
item_box_7F7E
        FCB    $1C,$E0,$DB,$14,$24,$25  ; 7F7E
item_box_7F84
        FCB    $20,$D8,$DB,$14,$2C,$25  ; 7F84

* Kinds $0C-$0E: box by pose, poses 0-$16; whip stretched out = $13, lying = $16.
item_box_kindC
        FDB    item_box_none            ; 7F8A
        FDB    item_box_none            ; 7F8C
        FDB    item_box_none            ; 7F8E
        FDB    item_box_none            ; 7F90
        FDB    item_box_none            ; 7F92
        FDB    item_box_none            ; 7F94
        FDB    item_box_none            ; 7F96
        FDB    item_box_none            ; 7F98
        FDB    item_box_none            ; 7F9A
        FDB    item_box_none            ; 7F9C
        FDB    item_box_none            ; 7F9E
        FDB    item_box_none            ; 7FA0
        FDB    item_box_none            ; 7FA2
        FDB    item_box_none            ; 7FA4
        FDB    item_box_none            ; 7FA6
        FDB    item_box_none            ; 7FA8
        FDB    item_box_none            ; 7FAA
        FDB    item_box_none            ; 7FAC
        FDB    item_box_none            ; 7FAE
        FDB    item_box_7FBE            ; 7FB0
        FDB    item_box_none            ; 7FB2
        FDB    item_box_none            ; 7FB4
        FDB    item_box_7FB8            ; 7FB6
item_box_7FB8
        FCB    $F4,$FC,$00,$18,$08,$08  ; 7FB8
item_box_7FBE
        FCB    $F6,$FD,$00,$0F,$05,$16  ; 7FBE  lash

* Bullet (kind $0F): box by pose, poses 0-8; only the flying bullet has one.
item_box_kindF
        FDB    item_box_7FD6            ; 7FC4
        FDB    item_box_none            ; 7FC6
        FDB    item_box_none            ; 7FC8
        FDB    item_box_none            ; 7FCA
        FDB    item_box_none            ; 7FCC
        FDB    item_box_none            ; 7FCE
        FDB    item_box_none            ; 7FD0
        FDB    item_box_none            ; 7FD2
        FDB    item_box_none            ; 7FD4
item_box_7FD6
        FCB    $FC,$FC,$FC,$08,$08,$08  ; 7FD6

* End of the data of the bank; no code reads this byte.
        FCB    $DC                      ; 7FDC
        FILL   $00,35                   ; 7FDD
