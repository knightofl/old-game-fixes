* bank0_hit - starts at $675D

* Object X (player or enemy), once per update: carry out a pending hit (b0 of +$15): reaction state from +$23, damage +$20 off the energy +$1F.
* Without one: count down the memory for hits in a row. In: X. Changes A, B, Y, tmp0.
damage_apply
        LDA    <$15,X                   ; 675D a68815
        ANDA   #$01                     ; 6760 8401  b0 = hit pending
        BEQ    b0_loc_67C4              ; 6762 2760  no hit
        LDA    <$23,X                   ; 6764 a68823
        BMI    b0_loc_6797              ; 6767 2b2e  b7 of +$23 = forced, no test of the pose
        LDA    <<1,X                    ; 6769 a601  type, $22 and up folded to $0B and up
        CMPA   #$22                     ; 676B 8122
        BCS    b0_loc_6771              ; 676D 2502
        SUBA   #$17                     ; 676F 8017  $22 becomes $0B
b0_loc_6771
        LSLA                            ; 6771 48
        LDY    #immune_pose_tbl         ; 6772 108e6eba
        LDY    A,Y                      ; 6776 10aea6  Y = list of the poses in which this type cannot be hit
        LDA    <<2,X                    ; 6779 a602
        ANDA   #$7F                     ; 677B 847f  pose without the facing bit
        CMPA   #$7F                     ; 677D 817f
        BNE    b0_loc_6789              ; 677F 2608  pose $7F: not drawn itself, use the pose of the partner
        LDY    <$2D,X                   ; 6781 10ae882d  never executed: a hidden partner (state $0C) is not hit through its own record
        LDA    <<2,Y                    ; 6785 a622
        ANDA   #$7F                     ; 6787 847f
b0_loc_6789
        STA    <tmp0                    ; 6789 9700
        CLRA                            ; 678B 4f
b0_loc_678C
        LDB    A,Y                      ; 678C e6a6  next pose of the list
        BMI    b0_loc_6797              ; 678E 2b07  end of the list: the hit takes effect
        CMPB   <tmp0                    ; 6790 d100
        BEQ    b0_loc_67C3              ; 6792 272f  pose that cannot be hit: the hit stays pending until the pose is over
        INCA                            ; 6794 4c
        BRA    b0_loc_678C              ; 6795 20f5
b0_loc_6797
        LDA    <$1B,X                   ; 6797 a6881b
        STA    <tmp0                    ; 679A 9700  tmp0 = state before the hit
        ANDA   #$7F                     ; 679C 847f
        CMPA   #$0A                     ; 679E 810a
        BEQ    b0_loc_67E2              ; 67A0 2740  state $0A (held): no new state, no damage here; the hold code looks at +$22
        LDA    <$23,X                   ; 67A2 a68823
        ANDA   #$7F                     ; 67A5 847f
        STA    <$1B,X                   ; 67A7 a7881b  +$23 without b7 = new state, to be initialised
        JSR    hit_release_partner      ; 67AA bd67ec  a holder lets go instead
        LDA    <$15,X                   ; 67AD a68815
        ANDA   #$FE                     ; 67B0 84fe  hit is done
        STA    <$15,X                   ; 67B2 a78815
        LDA    <$1F,X                   ; 67B5 a6881f
        BEQ    b0_loc_67C3              ; 67B8 2709  no energy left: nothing to subtract
        SUBA   <$20,X                   ; 67BA a08820  damage of the hit
        BCC    b0_loc_67C0              ; 67BD 2401  not below 0
        CLRA                            ; 67BF 4f
b0_loc_67C0
        STA    <$1F,X                   ; 67C0 a7881f
b0_loc_67C3
        RTS                             ; 67C3 39
b0_loc_67C4
        LDA    <$24,X                   ; 67C4 a68824
        BEQ    b0_loc_67D1              ; 67C7 2708  +$24 = updates until the hits in +$25 are forgotten
        DEC    <$24,X                   ; 67C9 6a8824
        BNE    b0_loc_67D1              ; 67CC 2603
        CLR    <$25,X                   ; 67CE 6f8825  time over: no hits in a row
b0_loc_67D1
        LDA    <$1B,X                   ; 67D1 a6881b
        ANDA   #$7F                     ; 67D4 847f
        CMPA   #$02                     ; 67D6 8102  state 2 = reeling, 3 = dazed, $0A = held
        BEQ    b0_loc_67EB              ; 67D8 2711  reeling: he can be hit by the same attack only once
        CMPA   #$03                     ; 67DA 8103
        BEQ    b0_loc_67EB              ; 67DC 270d  dazed: the same
        CMPA   #$0A                     ; 67DE 810a
        BEQ    b0_loc_67EB              ; 67E0 2709  held: the same
b0_loc_67E2
        LDD    #$FFFF                   ; 67E2 ccffff  any other state: forget the last attacker, so that the same attack can hit again
        STD    <$29,X                   ; 67E5 ed8829
        STA    <$2B,X                   ; 67E8 a7882b
b0_loc_67EB
        RTS                             ; 67EB 39

* X was in state 6, 8, 9 or $0A (tmp0) and its partner is in state $0C (hidden): X goes to state 0 instead of the reaction and so
* lets go. The damage is still subtracted. In: X, tmp0 = old state. Changes A, Y.
hit_release_partner
        LDA    <$1B,X                   ; 67EC a6881b
        CMPA   #$0A                     ; 67EF 810a  now held itself: nothing to release
        BEQ    b0_loc_680B              ; 67F1 2718
        LDY    <$2D,X                   ; 67F3 10ae882d  Y = partner
        LDA    <tmp0                    ; 67F7 9600
        ANDA   #$7F                     ; 67F9 847f
        CMPA   #$09                     ; 67FB 8109  9 = holds from behind
        BEQ    b0_loc_680C              ; 67FD 270d
        CMPA   #$0A                     ; 67FF 810a  $0A = held
        BEQ    b0_loc_680C              ; 6801 2709
        CMPA   #$06                     ; 6803 8106  6 = holds from the front
        BEQ    b0_loc_680C              ; 6805 2705
        CMPA   #$08                     ; 6807 8108  8 = attack out of the hold
        BEQ    b0_loc_680C              ; 6809 2701
b0_loc_680B
        RTS                             ; 680B 39  X held nobody
b0_loc_680C
        LDA    <$1B,Y                   ; 680C a6a81b
        ANDA   #$7F                     ; 680F 847f
        CMPA   #$0C                     ; 6811 810c  $0C = hidden, drawn by X
        BNE    b0_loc_680B              ; 6813 26f6  partner is free already
        LDA    #$00                     ; 6815 8600  state 0
        STA    <$1B,X                   ; 6817 a7881b
        RTS                             ; 681A 39

* Once per pass, before anybody moves: players against enemies, player against player, items against everybody. U kept.
hits_check
        PSHS   U                        ; 681B 3440
        LDA    #$00                     ; 681D 8600
        STA    hit_idx_a                ; 681F b70a6b  object A = player 1, then player 2
        LDX    #player1                 ; 6822 8e03a2
        STX    hit_obj_a                ; 6825 bf0a71
b0_loc_6828
        JSR    hits_player_enemies      ; 6828 bd6846
        LDD    hit_obj_a                ; 682B fc0a71
        ADDD   #$005E                   ; 682E c3005e  next player record
        STD    hit_obj_a                ; 6831 fd0a71
        INC    hit_idx_a                ; 6834 7c0a6b
        LDA    hit_idx_a                ; 6837 b60a6b
        CMPA   #$02                     ; 683A 8102  two players
        BNE    b0_loc_6828              ; 683C 26ea
        JSR    hits_player_player       ; 683E bd690f
        JSR    items_check              ; 6841 bd79eb
        PULS   U,PC                     ; 6844 35c0

* Player hit_obj_a against all enemies.
hits_player_enemies
        LDX    hit_obj_a                ; 6846 be0a71
        LDA    ,X                       ; 6849 a684
        ANDA   #$C0                     ; 684B 84c0
        CMPA   #$C0                     ; 684D 81c0
        LBNE   b0_loc_690E              ; 684F 102600bb  not active or not in play (still blinking after a new life)
        LDA    <$1B,X                   ; 6853 a6881b
        LBPL   b0_loc_690E              ; 6856 102a00b4  state not initialised yet: wait for the next pass
        LDA    <<2,X                    ; 685A a602
        ANDA   #$7F                     ; 685C 847f
        CMPA   #$7F                     ; 685E 817f  pose $7F: the partner shows both, use its record
        BNE    hits_a_enemies           ; 6860 2603  not hidden
        LDX    <$2D,X                   ; 6862 ae882d  record of the holder instead

* Object X (hit_obj_a, number hit_idx_a) against all nine enemies, in both directions. Entry for a thrown enemy: b0:6D8C, never used.
hits_a_enemies
        JSR    hit_set_get              ; 6865 bd6a1f
        STY    hit_set_a                ; 6868 10bf0a6d  the set of A stays the same for the loop
        LDA    #$02                     ; 686C 8602  enemies are the numbers 2-10
        STA    hit_idx_b                ; 686E b70a6c
        LDX    #enemies                 ; 6871 8e045e
        STX    hit_obj_b                ; 6874 bf0a73
b0_loc_6877
        LDX    hit_obj_b                ; 6877 be0a73  X = enemy
        LDA    <$1B,X                   ; 687A a6881b
        BEQ    b0_loc_6891              ; 687D 2712  state 0: may be just set
        CMPA   #$07                     ; 687F 8107  state 7 = attack
        BEQ    b0_loc_6891              ; 6881 270e
        BITA   #$80                     ; 6883 8580  only states that have been initialised, and 0 or 7
        LBEQ   b0_loc_68F9              ; 6885 10270070  state just set: not hit in this pass
        ANDA   #$7F                     ; 6889 847f
        CMPA   #$05                     ; 688B 8105  state 5 = lying: cannot be hit and does not hit
        LBEQ   b0_loc_68F9              ; 688D 10270068
b0_loc_6891
        LDA    ,X                       ; 6891 a684
        LBPL   b0_loc_68F9              ; 6893 102a0062  record not in use
        BITA   #$40                     ; 6897 8540  not in play yet
        LBEQ   b0_loc_68F9              ; 6899 1027005c
        LDY    hit_obj_a                ; 689D 10be0a71  Y = player
        LDA    <$31,Y                   ; 68A1 a6a831  +$31 b3/b4: one of the two is on a ladder
        ORA    <$31,X                   ; 68A4 aa8831
        BITA   #$18                     ; 68A7 8518  on a ladder: both ways use the same limit of 8, so the test has no effect
        BEQ    b0_loc_68B9              ; 68A9 270e
        LDB    hit_idx_a                ; 68AB f60a6b
        LSLB                            ; 68AE 58  distance fields of player 1 or 2
        ADDB   #$3B                     ; 68AF cb3b
        LDA    B,X                      ; 68B1 a685  distance in depth
        CMPA   #$08                     ; 68B3 8108
        BCC    b0_loc_68F9              ; 68B5 2442  8 pixels or more: no contact
        BRA    b0_loc_68C5              ; 68B7 200c
b0_loc_68B9
        LDB    hit_idx_a                ; 68B9 f60a6b  the same without a ladder
        LSLB                            ; 68BC 58
        ADDB   #$3B                     ; 68BD cb3b  +$3B = distance to player 1, +$3D = to player 2, limited to $FF
        LDA    B,X                      ; 68BF a685
        CMPA   #$08                     ; 68C1 8108  +$3B/+$3D = distance in y to player 1/2
        BCC    b0_loc_68F9              ; 68C3 2434  more than 7 pixels apart in depth: no contact
b0_loc_68C5
        LDB    hit_idx_a                ; 68C5 f60a6b
        LSLB                            ; 68C8 58
        ADDB   #$3A                     ; 68C9 cb3a  +$3A and +$3C
        LDA    B,X                      ; 68CB a685
        CMPA   #$30                     ; 68CD 8130  +$3A/+$3C = distance in x to player 1/2
        BCC    b0_loc_68F9              ; 68CF 2428  48 pixels or more apart in x: no contact
        JSR    hit_set_get              ; 68D1 bd6a1f  Y = hit set of the enemy
        STY    hit_set_b                ; 68D4 10bf0a6f
        LDA    hit_idx_a                ; 68D8 b60a6b
        CMPA   #$02                     ; 68DB 8102  A is a player
        BCC    b0_loc_68EC              ; 68DD 240d  a thrown enemy is not hit by the others
        LDB    #$02                     ; 68DF c602  enemy attacks
        LDA    #$01                     ; 68E1 8601
        JSR    hit_roles                ; 68E3 bd69e2  the enemy attacks first
        JSR    hit_test                 ; 68E6 bd6a9a
        JSR    hit_effects              ; 68E9 bd6d91
b0_loc_68EC
        LDB    #$00                     ; 68EC c600  object A attacks
        LDA    #$00                     ; 68EE 8600
        JSR    hit_roles                ; 68F0 bd69e2  then the player, even if he has been hit just now
        JSR    hit_test                 ; 68F3 bd6a9a
        JSR    hit_effects              ; 68F6 bd6d91
b0_loc_68F9
        LDD    hit_obj_b                ; 68F9 fc0a73
        ADDD   #$0055                   ; 68FC c30055  next enemy
        STD    hit_obj_b                ; 68FF fd0a73
        INC    hit_idx_b                ; 6902 7c0a6c
        LDA    hit_idx_b                ; 6905 b60a6c
        CMPA   #$0B                     ; 6908 810b  9 enemies
        LBNE   b0_loc_6877              ; 690A 1026ff69
b0_loc_690E
        RTS                             ; 690E 39

* Player 1 against player 2, in both directions: friendly fire is on.
hits_player_player
        LDA    player1                  ; 690F b603a2
        ANDA   #$C0                     ; 6912 84c0
        CMPA   #$C0                     ; 6914 81c0
        LBNE   b0_loc_69E1              ; 6916 102600c7  player 1 not in play
        LDA    player2                  ; 691A b60400
        ANDA   #$C0                     ; 691D 84c0
        CMPA   #$C0                     ; 691F 81c0
        LBNE   b0_loc_69E1              ; 6921 102600bc  player 2 not in play
        LDA    #$00                     ; 6925 8600
        STA    hit_idx_a                ; 6927 b70a6b
        LDX    #player1                 ; 692A 8e03a2
        STX    hit_obj_a                ; 692D bf0a71
        LDA    <$1B,X                   ; 6930 a6881b
        LBPL   b0_loc_69E1              ; 6933 102a00aa  state not initialised yet
        ANDA   #$7F                     ; 6937 847f
        CMPA   #$06                     ; 6939 8106  state 6 = holds somebody
        BNE    b0_loc_6949              ; 693B 260c
        LDY    <$2D,X                   ; 693D 10ae882d
        CMPY   #$0400                   ; 6941 108c0400  not while player 1 holds player 2
        LBEQ   b0_loc_69E1              ; 6945 10270098  the held one cannot be hit by his holder here
b0_loc_6949
        LDA    <<2,X                    ; 6949 a602
        ANDA   #$7F                     ; 694B 847f
        CMPA   #$7F                     ; 694D 817f  pose $7F: hidden, drawn by the partner
        BNE    b0_loc_695B              ; 694F 260a
        LDX    <$2D,X                   ; 6951 ae882d  holder of player 1
        CMPX   #$0400                   ; 6954 8c0400  player 2 himself holds him: go on with his record
        LBNE   b0_loc_69E1              ; 6957 10260086  player 1 is shown by an enemy: no test at all
b0_loc_695B
        JSR    hit_set_get              ; 695B bd6a1f
        STY    hit_set_a                ; 695E 10bf0a6d  set of player 1
        LDA    #$01                     ; 6962 8601
        STA    hit_idx_b                ; 6964 b70a6c
        LDX    #player2                 ; 6967 8e0400
        STX    hit_obj_b                ; 696A bf0a73
        LDA    <$1B,X                   ; 696D a6881b
        BPL    b0_loc_69E1              ; 6970 2a6f  state not initialised yet
        ANDA   #$7F                     ; 6972 847f
        CMPA   #$06                     ; 6974 8106  state 6 = holds somebody
        BNE    b0_loc_6984              ; 6976 260c
        LDY    <$2D,X                   ; 6978 10ae882d
        CMPY   #$03A2                   ; 697C 108c03a2  not while player 2 holds player 1
        LBEQ   b0_loc_69E1              ; 6980 1027005d  the same the other way round
b0_loc_6984
        LDA    <<2,X                    ; 6984 a602
        ANDA   #$7F                     ; 6986 847f
        CMPA   #$7F                     ; 6988 817f
        BNE    b0_loc_698F              ; 698A 2603  player 2 is hidden
        LDX    <$2D,X                   ; 698C ae882d  unlike for player 1 the record of the holding enemy is used: player 1 can hit player 2 through the box of that enemy
b0_loc_698F
        JSR    hit_set_get              ; 698F bd6a1f
        STY    hit_set_b                ; 6992 10bf0a6f  set of player 2 or of his holder
        LDX    hit_obj_a                ; 6996 be0a71
        LDY    hit_obj_b                ; 6999 10be0a73
        LDD    <<6,X                    ; 699D ec06
        SUBD   <<6,Y                    ; 699F a326  distance in depth
        BPL    b0_loc_69A6              ; 69A1 2a03
        JSR    hit_negate_d             ; 69A3 bd6e9d  absolute value
b0_loc_69A6
        LDA    <$31,X                   ; 69A6 a68831
        ORA    <$31,Y                   ; 69A9 aaa831
        BITA   #$18                     ; 69AC 8518  on a ladder: the same limit both ways
        BEQ    b0_loc_69B6              ; 69AE 2706
        CMPB   #$08                     ; 69B0 c108  only the low byte is compared: 256 pixels count as 0. The picture is too small for that
        BCC    b0_loc_69E1              ; 69B2 242d  too far in depth
        BRA    b0_loc_69BA              ; 69B4 2004
b0_loc_69B6
        CMPB   #$08                     ; 69B6 c108
        BCC    b0_loc_69E1              ; 69B8 2427  8 pixels or more apart in depth
b0_loc_69BA
        LDD    <<4,X                    ; 69BA ec04
        SUBD   <<4,Y                    ; 69BC a324  distance in x
        BPL    b0_loc_69C3              ; 69BE 2a03
        JSR    hit_negate_d             ; 69C0 bd6e9d
b0_loc_69C3
        CMPB   #$30                     ; 69C3 c130  48 pixels
        BCC    b0_loc_69E1              ; 69C5 241a  too far in x
        LDB    #$02                     ; 69C7 c602
        LDA    #$01                     ; 69C9 8601
        JSR    hit_roles                ; 69CB bd69e2  player 2 attacks
        JSR    hit_test                 ; 69CE bd6a9a
        JSR    hit_effects              ; 69D1 bd6d91
        LDB    #$00                     ; 69D4 c600
        LDA    #$00                     ; 69D6 8600
        JSR    hit_roles                ; 69D8 bd69e2  player 1 attacks
        JSR    hit_test                 ; 69DB bd6a9a
        JSR    hit_effects              ; 69DE bd6d91
b0_loc_69E1
        RTS                             ; 69E1 39

* Choose attacker and defender for hit_test. In: A = 0, B = 0: object A attacks; A = 1, B = 2: object B attacks. Out: atk_ and def_ variables.
hit_roles
        LDX    #hit_set_a               ; 69E2 8e0a6d
        LDX    B,X                      ; 69E5 ae85  A is a byte index, B a word index into the pairs _a, _b
        STX    atk_set                  ; 69E7 bf0a78
        LDX    #hit_obj_a               ; 69EA 8e0a71  the record
        LDX    B,X                      ; 69ED ae85
        STX    atk_obj                  ; 69EF bf0a76
        PSHS   A                        ; 69F2 3402
        LDX    #hit_idx_a               ; 69F4 8e0a6b  the number
        LDA    A,X                      ; 69F7 a686
        STA    atk_idx                  ; 69F9 b70a75
        PULS   A                        ; 69FC 3502
        EORB   #$02                     ; 69FE c802  the other one is the defender
        EORA   #$01                     ; 6A00 8801
        LDX    #hit_set_a               ; 6A02 8e0a6d  its set
        LDX    B,X                      ; 6A05 ae85
        STX    def_set                  ; 6A07 bf0a85
        LDX    #hit_obj_a               ; 6A0A 8e0a71  its record
        LDX    B,X                      ; 6A0D ae85
        STX    def_obj                  ; 6A0F bf0a83
        PSHS   A                        ; 6A12 3402
        LDX    #hit_idx_a               ; 6A14 8e0a6b  its number
        LDA    A,X                      ; 6A17 a686
        STA    def_idx                  ; 6A19 b70a82
        PULS   A                        ; 6A1C 3502
        RTS                             ; 6A1E 39

* In: X = object. Out: Y = hit set for its pose and type class. X kept.
* Pose $7F has no entry in hit_pose_tbl: the list is then taken from b0:6FEA, and types 8 and up get the address $FFFF.
hit_set_get
        LEAS   <<-2,S                   ; 6A1F 327e  locals: 0 type, 1 pose
        LDA    <$16,X                   ; 6A21 a68816
        ANDA   #$06                     ; 6A24 8406  +$16 b1 = type and pose of the partner count, b2 = own pose with the type of the partner (holder)
        CMPA   #$02                     ; 6A26 8102
        BEQ    b0_loc_6A38              ; 6A28 270e  b1: partner as a whole
        CMPA   #$04                     ; 6A2A 8104
        BEQ    b0_loc_6A46              ; 6A2C 2718  b2: type of the partner
        LDA    <<1,X                    ; 6A2E a601  no hold: own type and own pose
        STA    ,S                       ; 6A30 a7e4
        LDA    <<2,X                    ; 6A32 a602
        STA    <<1,S                    ; 6A34 a761
        BRA    b0_loc_6A52              ; 6A36 201a
b0_loc_6A38
        LDY    <$2D,X                   ; 6A38 10ae882d  type and pose of the partner. Never executed: no code sets b1 of +$16
        LDA    <<1,Y                    ; 6A3C a621
        STA    ,S                       ; 6A3E a7e4
        LDA    <<2,Y                    ; 6A40 a622
        STA    <<1,S                    ; 6A42 a761
        BRA    b0_loc_6A52              ; 6A44 200c
b0_loc_6A46
        LDA    <<2,X                    ; 6A46 a602  holder: own pose
        STA    <<1,S                    ; 6A48 a761
        LDY    <$2D,X                   ; 6A4A 10ae882d  the held one
        LDA    <<1,Y                    ; 6A4E a621  type of the held one
        STA    ,S                       ; 6A50 a7e4
b0_loc_6A52
        LDA    <<1,S                    ; 6A52 a661
        ANDA   #$7F                     ; 6A54 847f  without the facing bit
        LSLA                            ; 6A56 48
        TFR    A,B                      ; 6A57 1f89  D = pose * 2
        CLRA                            ; 6A59 4f
        LDY    #hit_pose_tbl            ; 6A5A 108e6ee0
        LDY    D,Y                      ; 6A5E 10aeab  list of the pose; $7F reads the word behind the table and takes b0:6FEA as list, see the header
        PSHU   Y                        ; 6A61 3620
        LDY    #hit_class_tbl           ; 6A63 108e6a76
        LDA    ,S                       ; 6A67 a6e4
        ANDA   #$3F                     ; 6A69 843f  types up to $3F, the table ends at $23
        LDA    A,Y                      ; 6A6B a6a6  class 0-4
        LSLA                            ; 6A6D 48
        PULU   Y                        ; 6A6E 3720
        LDY    A,Y                      ; 6A70 10aea6  hit set of this class
        LEAS   <<2,S                    ; 6A73 3262
        RTS                             ; 6A75 39

* Class by type 0-$23: 0 = players, 1 = type 2 (last boss), 2 = type 3, 3 = types 4-7, 4 = types 8-$0B, $22, $23.
hit_class_tbl
        FCB    $00,$00,$01,$02,$03,$03,$03,$03,$04,$04,$04,$04,$00,$00,$00,$00 ; 6A76
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 6A86
        FCB    $00,$00,$04,$04          ; 6A96

* Hit test between the attacker and the defender. In: the variables of hit_roles. Out: carry set = hit; new state +$23, reaction +$22, damage
* +$20 and attacker +$2A are stored in the defender, the hit is carried out later by damage_apply. Changes all registers but U.
hit_test
        LDA    atk_idx                  ; 6A9A b60a75
        CMPA   def_idx                  ; 6A9D b10a82  nobody hits himself
        LBEQ   b0_loc_6D61              ; 6AA0 102702bd  only possible with a thrown enemy
        LDX    atk_obj                  ; 6AA4 be0a76
        LDY    def_obj                  ; 6AA7 10be0a83
        LDA    <$1B,X                   ; 6AAB a6881b
        ANDA   <$1B,Y                   ; 6AAE a4a81b  both states initialised
        BMI    b0_loc_6AC8              ; 6AB1 2b15  b7 set in both
        LDA    <$1B,X                   ; 6AB3 a6881b
        BEQ    b0_loc_6AC8              ; 6AB6 2710  or one of the two is in state 0
        CMPA   #$07                     ; 6AB8 8107  or 7, just set and not initialised yet
        BEQ    b0_loc_6AC8              ; 6ABA 270c
        LDA    <$1B,Y                   ; 6ABC a6a81b
        BEQ    b0_loc_6AC8              ; 6ABF 2707
        CMPA   #$07                     ; 6AC1 8107  defender attacks as well
        BEQ    b0_loc_6AC8              ; 6AC3 2703
        JMP    b0_loc_6D61              ; 6AC5 7e6d61  otherwise no hit in this pass
b0_loc_6AC8
        LDA    def_idx                  ; 6AC8 b60a82
        CMPA   #$01                     ; 6ACB 8101
        BHI    b0_loc_6AD6              ; 6ACD 2207  the defender is an enemy
        LDA    <$14,X                   ; 6ACF a68814
        LBMI   b0_loc_6D61              ; 6AD2 102b028b  b7 of +$14: this attack of the enemy has hit already; cleared by the next state_begin
b0_loc_6AD6
        LDX    atk_set                  ; 6AD6 be0a78
        LDY    def_set                  ; 6AD9 10be0a85
        LDA    ,X                       ; 6ADD a684  priority of the attack, 0 or 1 in the ROM. X or Y can be $FFFF here (pose $7F): reads the low byte of the reset vector, 0
        CMPA   ,Y                       ; 6ADF a1a4  compared with the priority of the defender: the higher one wins, equal ones both hit
        LBMI   b0_loc_6D61              ; 6AE1 102b027c  defender is stronger; with 0 and 1 only this means: no attack
        BNE    b0_loc_6AED              ; 6AE5 2606  attacker is stronger
        CMPA   #$00                     ; 6AE7 8100  both 0: no attack
        LBEQ   b0_loc_6D61              ; 6AE9 10270274
b0_loc_6AED
        LDX    atk_obj                  ; 6AED be0a76
        LDY    def_obj                  ; 6AF0 10be0a83
        LDD    <$2A,Y                   ; 6AF4 eca82a
        CMPD   atk_obj                  ; 6AF7 10b30a76  same attacker as the last time
        BNE    b0_loc_6B29              ; 6AFB 262c  somebody else: no further question
        LDX    <$2A,Y                   ; 6AFD aea82a  X = the attacker again
        LDA    <$1B,X                   ; 6B00 a6881b
        ANDA   #$7F                     ; 6B03 847f
        CMPA   #$00                     ; 6B05 8100  attacker is in state 0 (grabs by walking into him): allowed
        BEQ    b0_loc_6B29              ; 6B07 2720
        CMPA   #$07                     ; 6B09 8107  not in the attack state
        BNE    b0_loc_6B18              ; 6B0B 260b
        LDA    <$1E,X                   ; 6B0D a6881e
        CMPA   #$07                     ; 6B10 8107  attacks 7 and 8 of a player (on a dazed opponent) may hit repeatedly
        BEQ    b0_loc_6B29              ; 6B12 2715  attack 7
        CMPA   #$08                     ; 6B14 8108
        BEQ    b0_loc_6B29              ; 6B16 2711  attack 8
b0_loc_6B18
        LDX    atk_obj                  ; 6B18 be0a76
        LDY    def_obj                  ; 6B1B 10be0a83
        LDA    <$29,Y                   ; 6B1F a6a829  number of the attack that hit him last
        CMPA   <$1D,X                   ; 6B22 a1881d  the same swing: each one hits only once
        LBEQ   b0_loc_6D61              ; 6B25 10270238  no second hit by the same swing
b0_loc_6B29
        LDX    atk_set                  ; 6B29 be0a78
        LDD    <<4,X                    ; 6B2C ec04  pointer to the attack box
        STD    atk_box                  ; 6B2E fd0a7e
        LDX    def_set                  ; 6B31 be0a85
        LDD    <<2,X                    ; 6B34 ec02  pointer to the body box
        STD    def_box                  ; 6B36 fd0a8d
        CMPD   #body_box_none           ; 6B39 10837796  empty body box: cannot be hit
        LBEQ   b0_loc_6D61              ; 6B3D 10270220  no body, no hit
        LDX    atk_box                  ; 6B41 be0a7e
        LDA    ,X                       ; 6B44 a684  x offset
        LDB    <<2,X                    ; 6B46 e602  width
        LDX    atk_obj                  ; 6B48 be0a76
        JSR    box_left_edge            ; 6B4B bd6e6f  left edge of the attack box
        STD    box1_x                   ; 6B4E fd0a7a
        LDX    def_box                  ; 6B51 be0a8d
        LDA    ,X                       ; 6B54 a684
        LDB    <<2,X                    ; 6B56 e602
        LDX    def_obj                  ; 6B58 be0a83
        JSR    box_left_edge            ; 6B5B bd6e6f  left edge of the body box
        STD    box2_x                   ; 6B5E fd0a87
        LDD    box1_x                   ; 6B61 fc0a7a  find the box that is further left
        CMPD   box2_x                   ; 6B64 10b30a87
        BCS    b0_loc_6B75              ; 6B68 250b
        LDX    def_box                  ; 6B6A be0a8d  body box is on the left: its width counts
        LDD    box1_x                   ; 6B6D fc0a7a
        SUBD   box2_x                   ; 6B70 b30a87  how far the attack box is to the right
        BRA    b0_loc_6B7E              ; 6B73 2009
b0_loc_6B75
        LDX    atk_box                  ; 6B75 be0a7e  attack box is on the left
        LDD    box2_x                   ; 6B78 fc0a87
        SUBD   box1_x                   ; 6B7B b30a7a  how far the body box is to the right
b0_loc_6B7E
        CMPB   <<2,X                    ; 6B7E e102  distance of the edges against the width of the left box; low byte only
        LBHI   b0_loc_6D61              ; 6B80 102201dd  no overlap in x
        LDX    atk_obj                  ; 6B84 be0a76
        LDY    atk_box                  ; 6B87 10be0a7e
        CLRA                            ; 6B8B 4f
        LDB    <<1,Y                    ; 6B8C e621  height of the box above the feet
        ADDD   <<8,X                    ; 6B8E e308  bottom of the attack box
        STD    box1_pos                 ; 6B90 fd0a7c
        LDX    def_obj                  ; 6B93 be0a83
        LDY    def_box                  ; 6B96 10be0a8d
        CLRA                            ; 6B9A 4f
        LDB    <<1,Y                    ; 6B9B e621
        ADDD   <<8,X                    ; 6B9D e308  bottom of the body box
        STD    box2_pos                 ; 6B9F fd0a89
        LDD    box1_pos                 ; 6BA2 fc0a7c
        CMPD   box2_pos                 ; 6BA5 10b30a89  find the lower box
        BCS    b0_loc_6BB6              ; 6BA9 250b
        LDX    def_box                  ; 6BAB be0a8d  body box is lower: its height counts
        LDD    box1_pos                 ; 6BAE fc0a7c
        SUBD   box2_pos                 ; 6BB1 b30a89  how far the attack box is higher
        BRA    b0_loc_6BBF              ; 6BB4 2009
b0_loc_6BB6
        LDX    atk_box                  ; 6BB6 be0a7e  attack box is lower
        LDD    box2_pos                 ; 6BB9 fc0a89
        SUBD   box1_pos                 ; 6BBC b30a7c  how far the body box is higher
b0_loc_6BBF
        CMPB   <<3,X                    ; 6BBF e103  low byte only
        LBHI   b0_loc_6D61              ; 6BC1 1022019c  no overlap in height
        LDY    atk_set                  ; 6BC5 10be0a78  the boxes touch
        LDY    <<6,Y                    ; 6BC9 10ae26  now find the reaction for type and pose of the defender
        STY    atk_react                ; 6BCC 10bf0a8f
        LDX    def_obj                  ; 6BD0 be0a83
b0_loc_6BD3
        LDA    ,Y                       ; 6BD3 a6a4  next entry; the first one that fits decides
        CMPA   #$FD                     ; 6BD5 81fd  end of the list: no hit
        LBEQ   b0_loc_6D61              ; 6BD7 10270186  nothing fits
        CMPA   #$FC                     ; 6BDB 81fc  $FC: every type but this one; such entries are 7 bytes, but one is skipped as 6. Not used in the ROM
        BEQ    b0_loc_6BFB              ; 6BDD 271c
        CMPA   #$FE                     ; 6BDF 81fe  $FE: every type, the pose decides
        BEQ    b0_loc_6C11              ; 6BE1 272e
        CMPA   #$FF                     ; 6BE3 81ff  $FF: always
        BEQ    b0_loc_6C23              ; 6BE5 273c
        LDA    ,Y                       ; 6BE7 a6a4  type of the entry
        JSR    type_same_player         ; 6BE9 bd6ea3  type 1 counts as 0
        PSHS   A                        ; 6BEC 3402
        LDA    <<1,X                    ; 6BEE a601
        JSR    type_same_player         ; 6BF0 bd6ea3
        CMPA   ,S+                      ; 6BF3 a1e0  same type: now the pose
        BEQ    b0_loc_6C11              ; 6BF5 271a  right type
        LEAY   <<2,Y                    ; 6BF7 3122  skip type and pose
        BRA    b0_loc_6C1F              ; 6BF9 2024
b0_loc_6BFB
        LEAY   <<1,Y                    ; 6BFB 3121  never executed: no list contains $FC in the first byte
        LDA    ,Y                       ; 6BFD a6a4
        JSR    type_same_player         ; 6BFF bd6ea3
        PSHS   A                        ; 6C02 3402
        LDA    <<1,X                    ; 6C04 a601
        JSR    type_same_player         ; 6C06 bd6ea3
        CMPA   ,S+                      ; 6C09 a1e0
        BNE    b0_loc_6C11              ; 6C0B 2604
        LEAY   <<1,Y                    ; 6C0D 3121  wrong by one if used: the pose byte is not skipped
        BRA    b0_loc_6C1F              ; 6C0F 200e
b0_loc_6C11
        LEAY   <<1,Y                    ; 6C11 3121
        LDA    <<2,X                    ; 6C13 a602
        ANDA   #$7F                     ; 6C15 847f  pose of the defender
        CMPA   ,Y                       ; 6C17 a1a4
        BEQ    b0_loc_6C23              ; 6C19 2708  entry fits
        LEAY   <<1,Y                    ; 6C1B 3121
        BRA    b0_loc_6C1F              ; 6C1D 2000
b0_loc_6C1F
        LEAY   <<4,Y                    ; 6C1F 3124  skip the two pairs state, reaction
        BRA    b0_loc_6BD3              ; 6C21 20b0
b0_loc_6C23
        LEAY   <<1,Y                    ; 6C23 3121  found; Y = first pair
        LDX    atk_obj                  ; 6C25 be0a76
        LDA    <$15,X                   ; 6C28 a68815  tmp4 = b3 for +$15 of the defender: inverted b2 of the attacker
        EORA   #$04                     ; 6C2B 8804  b2 of the attacker = left or right hand
        ANDA   #$04                     ; 6C2D 8404
        LSLA                            ; 6C2F 48  b2 to b3
        STA    <tmp4                    ; 6C30 9704
        LDA    <<3,X                    ; 6C32 a603
        LDX    def_obj                  ; 6C34 be0a83
        EORA   <<3,X                    ; 6C37 a803  different facing = the defender looks at the attacker
        ANDA   #$80                     ; 6C39 8480
        BNE    b0_loc_6C3F              ; 6C3B 2602  looking in opposite directions = hit from the front, else second pair (from behind)
        LEAY   <<2,Y                    ; 6C3D 3122  same facing: second pair, hit from behind
b0_loc_6C3F
        LDA    ,Y+                      ; 6C3F a6a0  new state
        CMPA   #$FF                     ; 6C41 81ff  $FF: no hit
        LBEQ   b0_loc_6D61              ; 6C43 1027011a  not from this side
        CMPA   #$FC                     ; 6C47 81fc  $FC: hold is broken, both partners are hit
        BEQ    b0_loc_6C5B              ; 6C49 2710
        CMPA   #$10                     ; 6C4B 8110  never true, the states of the lists are below $10
        LBCC   b0_loc_6D61              ; 6C4D 10240110
        STA    <$23,X                   ; 6C51 a78823  +$23 = new state, +$22 = kind of reaction
        LDA    ,Y                       ; 6C54 a6a4
        STA    <$22,X                   ; 6C56 a78822
        BRA    b0_loc_6C99              ; 6C59 203e
b0_loc_6C5B
        LDA    ,Y                       ; 6C5B a6a4  the holder of the other player is hit by a jump kick or by the attack in pose $45: both fall
        STA    <$22,X                   ; 6C5D a78822
        LDA    #$01                     ; 6C60 8601
        STA    <$23,X                   ; 6C62 a78823  holder: knocked down
        LDA    <$16,X                   ; 6C65 a68816
        ANDA   #$F9                     ; 6C68 84f9  no hold any more
        STA    <$16,X                   ; 6C6A a78816
        LDA    #$10                     ; 6C6D 8610  16 hits in a row: he cannot stay on his feet
        STA    <$25,X                   ; 6C6F a78825
        PSHS   Y                        ; 6C72 3420
        LDY    <$2D,X                   ; 6C74 10ae882d  Y = the player he holds
        LDA    <$22,X                   ; 6C78 a68822
        ANDA   #$01                     ; 6C7B 8401  partner falls with the other one of the reactions 0 and 1
        EORA   #$01                     ; 6C7D 8801
        STA    <$22,Y                   ; 6C7F a7a822
        LDA    #$01                     ; 6C82 8601  at once, without damage
        STA    <$1B,Y                   ; 6C84 a7a81b
        LDA    <$16,Y                   ; 6C87 a6a816
        ANDA   #$F9                     ; 6C8A 84f9
        STA    <$16,Y                   ; 6C8C a7a816
        LDA    #$10                     ; 6C8F 8610
        STA    <$25,Y                   ; 6C91 a7a825
        PULS   Y                        ; 6C94 3520
        JMP    b0_loc_6D2B              ; 6C96 7e6d2b
b0_loc_6C99
        LDA    <$23,X                   ; 6C99 a68823  the two grab states need more
        CMPA   #$0C                     ; 6C9C 810c  $0C = grabbed (holder gets state 6)
        BEQ    b0_loc_6CAC              ; 6C9E 270c
        CMPA   #$09                     ; 6CA0 8109  9 = held in the second way (holder gets state 9, defender $0A)
        BEQ    b0_loc_6CEA              ; 6CA2 2746
        CMPA   #$FF                     ; 6CA4 81ff  never true, tested at b0:6C41 already
        LBEQ   b0_loc_6D61              ; 6CA6 102700b7
        BRA    b0_loc_6D2B              ; 6CAA 207f
b0_loc_6CAC
        LDY    atk_obj                  ; 6CAC 10be0a76
        LDB    <$21,X                   ; 6CB0 e68821
        ORB    <$21,Y                   ; 6CB3 eaa821  neither may carry an item
        BEQ    b0_loc_6CBE              ; 6CB6 2706  both have empty hands
        CLR    <$23,X                   ; 6CB8 6f8823  no grab, and no other hit either
        JMP    b0_loc_6D61              ; 6CBB 7e6d61
b0_loc_6CBE
        LDB    <<1,X                    ; 6CBE e601
        CMPB   #$0A                     ; 6CC0 c10a  type $0A cannot be grabbed
        LBEQ   b0_loc_6D61              ; 6CC2 1027009b  the woman with the whip
        STA    <$1B,X                   ; 6CC6 a7881b  victim: state $0C, hidden
        ORA    #$80                     ; 6CC9 8a80  +$23 for damage_apply
        STA    <$23,X                   ; 6CCB a78823  b7: no test of the pose in damage_apply
        LDA    #$00                     ; 6CCE 8600
        STA    <$25,X                   ; 6CD0 a78825  hits in a row start anew
        LDD    atk_obj                  ; 6CD3 fc0a76
        STD    <$2D,X                   ; 6CD6 ed882d  +$2D links holder and victim
        LDY    atk_obj                  ; 6CD9 10be0a76  the holder
        LDA    #$06                     ; 6CDD 8606  attacker: state 6, holds
        STA    <$1B,Y                   ; 6CDF a7a81b
        LDD    def_obj                  ; 6CE2 fc0a83
        STD    <$2D,Y                   ; 6CE5 eda82d
        BRA    b0_loc_6D2B              ; 6CE8 2041
b0_loc_6CEA
        LDY    atk_obj                  ; 6CEA 10be0a76  hold from behind. Never executed: no reaction list contains state 9, this hold is started by b5:55D4
        LDD    <<4,Y                    ; 6CEE ec24
        SUBD   <<4,X                    ; 6CF0 a304  side of the attacker
        BCC    b0_loc_6CF8              ; 6CF2 2404
        LDA    #$80                     ; 6CF4 8680
        BRA    b0_loc_6CF9              ; 6CF6 2001
b0_loc_6CF8
        CLRA                            ; 6CF8 4f
b0_loc_6CF9
        EORA   <<3,Y                    ; 6CF9 a823
        ANDA   #$80                     ; 6CFB 8480  the attacker must look at the defender
        LBEQ   b0_loc_6D61              ; 6CFD 10270060  looks away
        LDA    <<1,X                    ; 6D01 a601
        CMPA   #$0A                     ; 6D03 810a  type $0A cannot be held
        BEQ    b0_loc_6D61              ; 6D05 275a
        LDA    #$0A                     ; 6D07 860a  victim: state $0A
        STA    <$1B,X                   ; 6D09 a7881b
        ORA    #$80                     ; 6D0C 8a80
        STA    <$23,X                   ; 6D0E a78823
        LDA    #$00                     ; 6D11 8600
        STA    <$25,X                   ; 6D13 a78825
        LDD    atk_obj                  ; 6D16 fc0a76
        STD    <$2D,X                   ; 6D19 ed882d
        LDY    atk_obj                  ; 6D1C 10be0a76
        LDA    #$09                     ; 6D20 8609  attacker: state 9
        STA    <$1B,Y                   ; 6D22 a7a81b
        LDD    def_obj                  ; 6D25 fc0a83
        STD    <$2D,Y                   ; 6D28 eda82d
b0_loc_6D2B
        LDY    atk_set                  ; 6D2B 10be0a78  common end of all hits
        LDA    <<1,Y                    ; 6D2F a621
        STA    <$20,X                   ; 6D31 a78820  +$20 = damage, byte 1 of the hit set
        LDA    <$15,X                   ; 6D34 a68815
        ANDA   #$F7                     ; 6D37 84f7  b3 = which picture of the reaction
        ORA    <tmp4                    ; 6D39 9a04  picture of the reaction
        ORA    #$01                     ; 6D3B 8a01  b0 = hit pending, see damage_apply
        STA    <$15,X                   ; 6D3D a78815
        LDY    atk_obj                  ; 6D40 10be0a76
        LDA    <$1D,Y                   ; 6D44 a6a81d  number of this attack
        STA    <$29,X                   ; 6D47 a78829  +$29 = number of the attack, +$2A = attacker
        STY    <$2A,X                   ; 6D4A 10af882a  attacker, see b0:6AF4
        LDA    atk_idx                  ; 6D4E b60a75
        CMPA   #$01                     ; 6D51 8101  players
        BLS    b0_loc_6D5D              ; 6D53 2308  only for enemies
        LDA    #$80                     ; 6D55 8680  this attack of the enemy hits only once
        ORA    <$14,Y                   ; 6D57 aaa814  b7 of +$14 = has hit
        STA    <$14,Y                   ; 6D5A a7a814
b0_loc_6D5D
        ORCC   #$01                     ; 6D5D 1a01  hit
        BRA    b0_loc_6D63              ; 6D5F 2002
b0_loc_6D61
        ANDCC  #$FE                     ; 6D61 1cfe  no hit
b0_loc_6D63
        RTS                             ; 6D63 39

* Enemy X flying after a throw (state 1, reaction 6, moving in x) knocks over other enemies. Never executed: nobody calls the entry
* far_hits_thrown_enemy at $FEC8, so thrown enemies fly through the others.
hits_thrown_enemy
        PSHS   X                        ; 6D64 3410
        LDA    <$1B,X                   ; 6D66 a6881b
        ANDA   #$7F                     ; 6D69 847f
        CMPA   #$01                     ; 6D6B 8101  state 1 = knocked down
        BNE    b0_loc_6D8F              ; 6D6D 2620
        LDA    <$22,X                   ; 6D6F a68822
        ANDA   #$0F                     ; 6D72 840f
        CMPA   #$06                     ; 6D74 8106  reaction 6 = thrown
        BNE    b0_loc_6D8F              ; 6D76 2617
        LDA    <$11,X                   ; 6D78 a68811  Z speed
        BPL    b0_loc_6D7D              ; 6D7B 2a00  no effect
b0_loc_6D7D
        LDA    <<$0F,X                  ; 6D7D a60f  X speed, high byte only
        BEQ    b0_loc_6D8F              ; 6D7F 270e  falls straight down
        LDA    enemy_index              ; 6D81 b609f0
        ADDA   #$02                     ; 6D84 8b02  its number among the hit objects
        STA    hit_idx_a                ; 6D86 b70a6b
        STX    hit_obj_a                ; 6D89 bf0a71
        JSR    hits_a_enemies           ; 6D8C bd6865  runs with hit_idx_a of 2 and more: the others do not hit back
b0_loc_6D8F
        PULS   X,PC                     ; 6D8F 3590

* After hit_test: with carry set play the sound, give the player his score and count the hits in +$25 of the defender.
hit_effects
        BCC    b0_loc_6DF0              ; 6D91 245d  no hit
        LDX    atk_obj                  ; 6D93 be0a76
        LDA    <$1B,X                   ; 6D96 a6881b
        ANDA   #$7F                     ; 6D99 847f
        CMPA   #$07                     ; 6D9B 8107  only state 7 (attack) has a number for sound and score
        BNE    b0_loc_6DF1              ; 6D9D 2652  grab: only a sound
        JSR    hit_sound                ; 6D9F bd6df7
        JSR    hit_score                ; 6DA2 bd6e0f
        LDY    def_obj                  ; 6DA5 10be0a83  now count the hits
        LDA    <$1B,Y                   ; 6DA9 a6a81b
        ANDA   #$7F                     ; 6DAC 847f
        CMPA   #$0A                     ; 6DAE 810a  held defender: reaction instead of the attack number
        BNE    b0_loc_6DB7              ; 6DB0 2605  not held
        LDA    <$22,Y                   ; 6DB2 a6a822  0 or 1
        BRA    b0_loc_6DCB              ; 6DB5 2014  held defender: reaction instead of the attack number
b0_loc_6DB7
        LDA    <$1E,X                   ; 6DB7 a6881e
        ANDA   #$0F                     ; 6DBA 840f
        CMPA   #$02                     ; 6DBC 8102  attacks 0 and 1 always count
        BCS    b0_loc_6DCB              ; 6DBE 250b  players count attacks 0 and 1 only
        LDB    atk_idx                  ; 6DC0 f60a75
        CMPB   #$02                     ; 6DC3 c102  of an enemy every attack counts
        BCC    b0_loc_6DCB              ; 6DC5 2404
        BRA    b0_loc_6DF0              ; 6DC7 2027

* Not reached: LDA #1.
        FCB    $86,$01                  ; 6DC9
b0_loc_6DCB
        STA    <tmp15                   ; 6DCB 970f  second index of the table
        LDX    def_obj                  ; 6DCD be0a83
        LDA    <<1,X                    ; 6DD0 a601
        ANDA   #$3F                     ; 6DD2 843f
        CMPA   #$22                     ; 6DD4 8122  types $22 and up follow after $0A
        BCS    b0_loc_6DDA              ; 6DD6 2502
        SUBA   #$17                     ; 6DD8 8017  $22 becomes $0B
b0_loc_6DDA
        LSLA                            ; 6DDA 48
        ORA    <tmp15                   ; 6DDB 9a0f  two entries per type; an attack above 1 runs into the entries of the next types, which are all 2 as well
        LDY    #hit_count_tbl           ; 6DDD 108e6e3d
        LDA    A,Y                      ; 6DE1 a6a6
        BEQ    b0_loc_6DF0              ; 6DE3 270b  0 = does not count, not in the ROM
        ADDA   <$25,X                   ; 6DE5 ab8825  +$25 = hits in a row, forgotten after $40 frames
        STA    <$25,X                   ; 6DE8 a78825
        LDA    #$40                     ; 6DEB 8640  forgotten after $40 updates without a hit
        STA    <$24,X                   ; 6DED a78824
b0_loc_6DF0
        RTS                             ; 6DF0 39
b0_loc_6DF1
        LDA    #$80                     ; 6DF1 8680  grab or attack out of a hold: sound $80
        JSR    sound_play               ; 6DF3 bd44cd
        RTS                             ; 6DF6 39

* Sound of attack +$1E of the attacker. Changes A, X, Y.
hit_sound
        LDY    #hit_sounds              ; 6DF7 108e6e57
        LDX    atk_obj                  ; 6DFB be0a76
        LDA    <$1E,X                   ; 6DFE a6881e
        BMI    b0_loc_6E0E              ; 6E01 2b0b  b7: no sound
        ANDA   #$1F                     ; 6E03 841f
        LDA    A,Y                      ; 6E05 a6a6
        CMPA   #$00                     ; 6E07 8100  0 = silent
        BEQ    b0_loc_6E0E              ; 6E09 2703  silent attack
        JSR    sound_play               ; 6E0B bd44cd
b0_loc_6E0E
        RTS                             ; 6E0E 39

* Score of attack +$1E, if the attacker is a player.
hit_score
        LDA    atk_idx                  ; 6E0F b60a75
        CMPA   #$01                     ; 6E12 8101  number 0 or 1 = player
        BHI    b0_loc_6E24              ; 6E14 220e  enemies get no score
        LDA    <$1E,X                   ; 6E16 a6881e
        ANDA   #$1F                     ; 6E19 841f
        LDY    #hit_score_codes         ; 6E1B 108e6e25
        LDA    A,Y                      ; 6E1F a6a6  index into the score table
        JSR    score_add                ; 6E21 bd42d3  X = the player
b0_loc_6E24
        RTS                             ; 6E24 39

* By attack 0-$17: index into the score table of b0:42D3.
hit_score_codes
        FCB    $05,$0A,$0A,$00,$00,$2D,$0B,$0C,$0C,$00,$00,$0B,$00,$00,$0B,$0B ; 6E25
        FCB    $00,$00,$00,$0C,$00,$00,$00,$00 ; 6E35

* Hits to add to +$25, by type and attack (0/1). All are 2, and 5 hits or more in a row knock down (obj_hit_stays_up).
hit_count_tbl
        FCB    $02,$02                  ; 6E3D
        FCB    $02,$02                  ; 6E3F
        FCB    $02,$02                  ; 6E41
        FCB    $02,$02                  ; 6E43
        FCB    $02,$02                  ; 6E45
        FCB    $02,$02                  ; 6E47
        FCB    $02,$02                  ; 6E49
        FCB    $02,$02                  ; 6E4B
        FCB    $02,$02                  ; 6E4D
        FCB    $02,$02                  ; 6E4F
        FCB    $02,$02                  ; 6E51
        FCB    $02,$02                  ; 6E53
        FCB    $02,$02                  ; 6E55

* By attack 0-$17: sound, 0 = none.
hit_sounds
        FCB    $80,$81,$81,$81,$80,$80,$81,$80,$81,$00,$00,$80,$00,$00,$00,$00 ; 6E57
        FCB    $00,$00,$81,$81,$00,$81,$00,$00 ; 6E67

* Out: D = left edge of a box of object X in the world. In: A signed offset from x, B width. Mirrored if X looks to the left. X, Y kept.
box_left_edge
        LEAS   <<-6,S                   ; 6E6F 327a  locals: 0-1 offset, 2-3 width, 4-5 result
        PSHU   B                        ; 6E71 3604
        TFR    A,B                      ; 6E73 1f89
        SEX                             ; 6E75 1d  offset as 16 bit value
        STD    ,S                       ; 6E76 ede4
        PULU   B                        ; 6E78 3704
        CLR    <<2,S                    ; 6E7A 6f62  width as 16 bit value
        STB    <<3,S                    ; 6E7C e763
        LDD    <<4,X                    ; 6E7E ec04
        STD    <<4,S                    ; 6E80 ed64
        LDA    <<3,X                    ; 6E82 a603
        BPL    b0_loc_6E96              ; 6E84 2a10  looks to the right
        LDD    <<2,S                    ; 6E86 ec62
        JSR    hit_negate_d             ; 6E88 bd6e9d  mirrored: x - offset - width
        ADDD   <<4,S                    ; 6E8B e364
        STD    <<4,S                    ; 6E8D ed64
        LDD    ,S                       ; 6E8F ece4
        JSR    hit_negate_d             ; 6E91 bd6e9d
        STD    ,S                       ; 6E94 ede4
b0_loc_6E96
        LDD    <<4,S                    ; 6E96 ec64  x + offset
        ADDD   ,S                       ; 6E98 e3e4
        LEAS   <<6,S                    ; 6E9A 3266
        RTS                             ; 6E9C 39

* D = -D. Changes only D.
hit_negate_d
        COMA                            ; 6E9D 43
        COMB                            ; 6E9E 53
        ADDD   #$0001                   ; 6E9F c30001
        RTS                             ; 6EA2 39

* In and out: A = type. Player 2 counts as player 1, b7 and b6 are removed.
type_same_player
        ANDA   #$3F                     ; 6EA3 843f
        CMPA   #$01                     ; 6EA5 8101
        BNE    b0_loc_6EAA              ; 6EA7 2601
        CLRA                            ; 6EA9 4f
b0_loc_6EAA
        RTS                             ; 6EAA 39

* Not referenced: D = word B of the hit pose list A. Never executed.
        PSHS   Y,X                      ; 6EAB 3430
        ANDA   #$7F                     ; 6EAD 847f
        LSLA                            ; 6EAF 48
        LSLB                            ; 6EB0 58
        LDX    #hit_pose_tbl            ; 6EB1 8e6ee0  A is a signed index here: wrong for poses of $40 and more
        LDX    A,X                      ; 6EB4 ae86
        LDD    B,X                      ; 6EB6 ec85
        PULS   X,Y,PC                   ; 6EB8 35b0

* By type 0-$0C (types $22, $23 folded): poses that cannot be hit. All types share one list.
immune_pose_tbl
        FDB    immune_poses             ; 6EBA
        FDB    immune_poses             ; 6EBC
        FDB    immune_poses             ; 6EBE
        FDB    immune_poses             ; 6EC0
        FDB    immune_poses             ; 6EC2
        FDB    immune_poses             ; 6EC4
        FDB    immune_poses             ; 6EC6
        FDB    immune_poses             ; 6EC8
        FDB    immune_poses             ; 6ECA
        FDB    immune_poses             ; 6ECC
        FDB    immune_poses             ; 6ECE
        FDB    immune_poses             ; 6ED0
        FDB    immune_poses             ; 6ED2

* Poses in which a hit has to wait: end poses of attacks, a pose of getting up and of the holds. Ends with $FF.
immune_poses
        FCB    $15,$12,$1C,$20,$44,$1E,$66,$2D,$36,$39,$57,$FF ; 6ED4

* By pose: list of 6 hit sets, one per type class (hit_class_tbl); class 5 is never selected.
* Hit set: priority of the attack (0 = no attack), damage, body box, attack box, reaction list.
* Box: signed x offset, z offset, width, height.
hit_pose_tbl
        FDB    hit_pose_00              ; 6EE0  pose $00: standing and walking
        FDB    hit_pose_00              ; 6EE2
        FDB    hit_pose_00              ; 6EE4
        FDB    hit_pose_00              ; 6EE6
        FDB    hit_pose_00              ; 6EE8
        FDB    hit_pose_00              ; 6EEA
        FDB    hit_pose_00              ; 6EEC
        FDB    hit_pose_00              ; 6EEE
        FDB    hit_pose_none            ; 6EF0
        FDB    hit_pose_none            ; 6EF2
        FDB    hit_pose_none            ; 6EF4
        FDB    hit_pose_none            ; 6EF6
        FDB    hit_pose_none            ; 6EF8
        FDB    hit_pose_none            ; 6EFA
        FDB    hit_pose_none            ; 6EFC
        FDB    hit_pose_0F              ; 6EFE  pose $0F: dazed
        FDB    hit_pose_none            ; 6F00
        FDB    hit_pose_11              ; 6F02  pose $11: attack 0, last pose
        FDB    hit_pose_12              ; 6F04  pose $12: attack 0, draws back
        FDB    hit_pose_13              ; 6F06  pose $13: attack 0, hits
        FDB    hit_pose_14              ; 6F08  pose $14: attack 0, end of the first blow
        FDB    hit_pose_15              ; 6F0A  pose $15: attack 0, other hand draws back
        FDB    hit_pose_16              ; 6F0C  pose $16: attack 0, other hand hits
        FDB    hit_pose_17              ; 6F0E
        FDB    hit_pose_18              ; 6F10
        FDB    hit_pose_19              ; 6F12  pose $19: jump kick
        FDB    hit_pose_1A              ; 6F14  pose $1A: attack $0A/$0B
        FDB    hit_pose_1B              ; 6F16  pose $1B: attack $0A/$0B: hits
        FDB    hit_pose_1C              ; 6F18  pose $1C: attack 5
        FDB    hit_pose_1D              ; 6F1A  pose $1D: attack 5: hits
        FDB    hit_pose_1E              ; 6F1C  pose $1E: attack 1
        FDB    hit_pose_1F              ; 6F1E  pose $1F: attack 1: hits
        FDB    hit_pose_20              ; 6F20
        FDB    hit_pose_21              ; 6F22
        FDB    hit_pose_22              ; 6F24
        FDB    hit_pose_23              ; 6F26
        FDB    hit_pose_24              ; 6F28
        FDB    hit_pose_25              ; 6F2A
        FDB    hit_pose_26              ; 6F2C
        FDB    hit_pose_27              ; 6F2E
        FDB    hit_pose_28              ; 6F30
        FDB    hit_pose_29              ; 6F32
        FDB    hit_pose_none            ; 6F34
        FDB    hit_pose_none            ; 6F36
        FDB    hit_pose_2C              ; 6F38  pose $2C: attack 7
        FDB    hit_pose_2D              ; 6F3A  pose $2D: attack 7: hits
        FDB    hit_pose_2E              ; 6F3C  pose $2E: attack 7: last pose
        FDB    hit_pose_2F              ; 6F3E
        FDB    hit_pose_30              ; 6F40
        FDB    hit_pose_31              ; 6F42
        FDB    hit_pose_32              ; 6F44
        FDB    hit_pose_33              ; 6F46
        FDB    hit_pose_34              ; 6F48
        FDB    hit_pose_35              ; 6F4A
        FDB    hit_pose_36              ; 6F4C  pose $36: attacks 3 and 6
        FDB    hit_pose_37              ; 6F4E  pose $37: attacks 3 and 6, hits
        FDB    hit_pose_38              ; 6F50
        FDB    hit_pose_39              ; 6F52
        FDB    hit_pose_3A              ; 6F54  pose $3A: attack 8, turning blow, hits
        FDB    hit_pose_3B              ; 6F56
        FDB    hit_pose_none            ; 6F58
        FDB    hit_pose_none            ; 6F5A
        FDB    hit_pose_none            ; 6F5C
        FDB    hit_pose_none            ; 6F5E
        FDB    hit_pose_none            ; 6F60
        FDB    hit_pose_41              ; 6F62
        FDB    hit_pose_none            ; 6F64
        FDB    hit_pose_43              ; 6F66
        FDB    hit_pose_44              ; 6F68  pose $44: a weapon is swung, or attack 2 of types 4-7
        FDB    hit_pose_45              ; 6F6A  pose $45: the same, the weapon hits
        FDB    hit_pose_46              ; 6F6C  pose $46: the same, the fist of types 4-7 hits
        FDB    hit_pose_47              ; 6F6E
        FDB    hit_pose_48              ; 6F70
        FDB    hit_pose_49              ; 6F72
        FDB    hit_pose_4A              ; 6F74
        FDB    hit_pose_4B              ; 6F76
        FDB    hit_pose_4C              ; 6F78
        FDB    hit_pose_4D              ; 6F7A
        FDB    hit_pose_4E              ; 6F7C
        FDB    hit_pose_4F              ; 6F7E
        FDB    hit_pose_50              ; 6F80
        FDB    hit_pose_51              ; 6F82
        FDB    hit_pose_52              ; 6F84
        FDB    hit_pose_53              ; 6F86
        FDB    hit_pose_53              ; 6F88
        FDB    hit_pose_53              ; 6F8A
        FDB    hit_pose_53              ; 6F8C
        FDB    hit_pose_none            ; 6F8E
        FDB    hit_pose_none            ; 6F90
        FDB    hit_pose_59              ; 6F92  pose $59: pair of holder and victim
        FDB    hit_pose_5A              ; 6F94
        FDB    hit_pose_5B              ; 6F96
        FDB    hit_pose_5C              ; 6F98
        FDB    hit_pose_none            ; 6F9A
        FDB    hit_pose_none            ; 6F9C
        FDB    hit_pose_59              ; 6F9E
        FDB    hit_pose_59              ; 6FA0
        FDB    hit_pose_59              ; 6FA2
        FDB    hit_pose_59              ; 6FA4
        FDB    hit_pose_63              ; 6FA6
        FDB    hit_pose_none            ; 6FA8
        FDB    hit_pose_none            ; 6FAA
        FDB    hit_pose_none            ; 6FAC
        FDB    hit_pose_none            ; 6FAE
        FDB    hit_pose_none            ; 6FB0
        FDB    hit_pose_none            ; 6FB2
        FDB    hit_pose_none            ; 6FB4
        FDB    hit_pose_none            ; 6FB6
        FDB    hit_pose_none            ; 6FB8
        FDB    hit_pose_none            ; 6FBA
        FDB    hit_pose_none            ; 6FBC
        FDB    hit_pose_none            ; 6FBE
        FDB    hit_pose_none            ; 6FC0
        FDB    hit_pose_none            ; 6FC2
        FDB    hit_pose_none            ; 6FC4
        FDB    hit_pose_none            ; 6FC6
        FDB    hit_pose_none            ; 6FC8
        FDB    hit_pose_none            ; 6FCA
        FDB    hit_pose_none            ; 6FCC
        FDB    hit_pose_none            ; 6FCE
        FDB    hit_pose_none            ; 6FD0
        FDB    hit_pose_none            ; 6FD2
        FDB    hit_pose_none            ; 6FD4
        FDB    hit_pose_none            ; 6FD6
        FDB    hit_pose_none            ; 6FD8
        FDB    hit_pose_none            ; 6FDA
        FDB    hit_pose_none            ; 6FDC

* Pose without any boxes; code also tests for this address.
hit_pose_none
        FDB    hit_set_none             ; 6FDE
        FDB    hit_set_none             ; 6FE0
        FDB    hit_set_none             ; 6FE2
        FDB    hit_set_none             ; 6FE4
        FDB    hit_set_none             ; 6FE6
        FDB    hit_set_none             ; 6FE8

* Reaction list: entry = type, pose, then state +$23 and reaction +$22 for a hit from the front and from behind.
* $FE, pose = every type; $FF without pose = always; $FD = end, no hit. State $FF = no hit, $FC = hold is broken.
hit_set_none
        FCB    $00,$00                  ; 6FEA
        FDB    body_box_none            ; 6FEC
        FDB    attack_box_none          ; 6FEE
        FDB    react_none               ; 6FF0
react_none
        FCB    $FF,$FF,$FF,$FF,$FF      ; 6FF2  anybody: no hit
        FCB    $FD                      ; 6FF7  end of the list

* Poses $00-$07.
hit_pose_00
        FDB    hit_set_7004             ; 6FF8
        FDB    hit_set_700C             ; 6FFA
        FDB    hit_set_7014             ; 6FFC
        FDB    hit_set_701C             ; 6FFE
        FDB    hit_set_7014             ; 7000
        FDB    hit_set_none             ; 7002
hit_set_7004
        FCB    $01,$00                  ; 7004  attack, damage 0; pose 0-7 (walking into somebody) of players
        FDB    body_box_17              ; 7006  body box, attack box, reactions
        FDB    attack_box_01            ; 7008
        FDB    react_7024               ; 700A
hit_set_700C
        FCB    $00,$00                  ; 700C
        FDB    body_box_38              ; 700E
        FDB    attack_box_none          ; 7010
        FDB    react_none               ; 7012
hit_set_7014
        FCB    $00,$00                  ; 7014
        FDB    body_box_17              ; 7016
        FDB    attack_box_none          ; 7018
        FDB    react_none               ; 701A
hit_set_701C
        FCB    $00,$00                  ; 701C
        FDB    body_box_31              ; 701E
        FDB    attack_box_none          ; 7020
        FDB    react_none               ; 7022
react_7024
        FCB    $00,$0F,$0C,$00,$FF,$FF  ; 7024  player in pose $0F: from the front grabbed (state $0C); from behind no hit
        FCB    $02,$0F,$0C,$00,$FF,$FF  ; 702A  type $02 in pose $0F: from the front grabbed (state $0C); from behind no hit
        FCB    $03,$0F,$0C,$00,$FF,$FF  ; 7030  type $03 in pose $0F: from the front grabbed (state $0C); from behind no hit
        FCB    $08,$0F,$0C,$00,$FF,$FF  ; 7036  type $08 in pose $0F: from the front grabbed (state $0C); from behind no hit
        FCB    $09,$0F,$0C,$00,$FF,$FF  ; 703C  type $09 in pose $0F: from the front grabbed (state $0C); from behind no hit
        FCB    $22,$0F,$0C,$00,$FF,$FF  ; 7042  type $22 in pose $0F: from the front grabbed (state $0C); from behind no hit
        FCB    $23,$0F,$0C,$00,$FF,$FF  ; 7048  type $23 in pose $0F: from the front grabbed (state $0C); from behind no hit
        FCB    $FD                      ; 704E  end of the list
hit_pose_0F
        FDB    hit_set_705B             ; 704F
        FDB    hit_set_7063             ; 7051
        FDB    hit_set_7063             ; 7053
        FDB    hit_set_706B             ; 7055
        FDB    hit_set_7063             ; 7057
        FDB    hit_set_none             ; 7059
hit_set_705B
        FCB    $00,$00                  ; 705B
        FDB    body_box_39              ; 705D
        FDB    attack_box_none          ; 705F
        FDB    react_none               ; 7061
hit_set_7063
        FCB    $00,$00                  ; 7063
        FDB    body_box_16              ; 7065
        FDB    attack_box_none          ; 7067
        FDB    react_none               ; 7069
hit_set_706B
        FCB    $00,$00                  ; 706B
        FDB    body_box_33              ; 706D
        FDB    attack_box_none          ; 706F
        FDB    react_none               ; 7071
react_7073
        FCB    $FF,$0C,$FF,$FF,$FF      ; 7073  anybody: from the front grabbed (state $0C); from behind no hit
        FCB    $FD                      ; 7078  end of the list
hit_pose_11
        FDB    hit_set_7085             ; 7079
        FDB    hit_set_none             ; 707B
        FDB    hit_set_7085             ; 707D
        FDB    hit_set_708D             ; 707F
        FDB    hit_set_7085             ; 7081
        FDB    hit_set_none             ; 7083
hit_set_7085
        FCB    $00,$00                  ; 7085
        FDB    body_box_13              ; 7087
        FDB    attack_box_none          ; 7089
        FDB    react_7073               ; 708B
hit_set_708D
        FCB    $00,$00                  ; 708D
        FDB    body_box_28              ; 708F
        FDB    attack_box_none          ; 7091
        FDB    react_7073               ; 7093
hit_pose_12
        FDB    hit_set_7085             ; 7095
        FDB    hit_set_none             ; 7097
        FDB    hit_set_7085             ; 7099
        FDB    hit_set_708D             ; 709B
        FDB    hit_set_7085             ; 709D
        FDB    hit_set_none             ; 709F
hit_pose_13
        FDB    hit_set_70AD             ; 70A1
        FDB    hit_set_none             ; 70A3
        FDB    hit_set_70AD             ; 70A5
        FDB    hit_set_70B5             ; 70A7
        FDB    hit_set_70AD             ; 70A9
        FDB    hit_set_none             ; 70AB
hit_set_70AD
        FCB    $01,$02                  ; 70AD  attack, damage 2; pose $13, $16 of players, type 3, types 8 and up
        FDB    body_box_13              ; 70AF  body box, attack box, reactions
        FDB    attack_box_02            ; 70B1
        FDB    react_70BD               ; 70B3
hit_set_70B5
        FCB    $01,$02                  ; 70B5  attack, damage 2; pose $13, $16 of types 4-7
        FDB    body_box_28              ; 70B7  body box, attack box, reactions
        FDB    attack_box_16            ; 70B9
        FDB    react_70BD               ; 70BB
react_70BD
        FCB    $FE,$22,$01,$00,$01,$00  ; 70BD  anybody in pose $22: state 1 (knocked down), reaction 0
        FCB    $FE,$23,$01,$00,$01,$00  ; 70C3  anybody in pose $23: state 1 (knocked down), reaction 0
        FCB    $FE,$24,$01,$00,$01,$00  ; 70C9  anybody in pose $24: state 1 (knocked down), reaction 0
        FCB    $FE,$25,$01,$00,$01,$00  ; 70CF  anybody in pose $25: state 1 (knocked down), reaction 0
        FCB    $FE,$26,$01,$00,$01,$00  ; 70D5  anybody in pose $26: state 1 (knocked down), reaction 0
        FCB    $00,$5B,$01,$00,$01,$00  ; 70DB  player in pose $5B: state 1 (knocked down), reaction 0
        FCB    $03,$5B,$01,$00,$01,$00  ; 70E1  type $03 in pose $5B: state 1 (knocked down), reaction 0
        FCB    $08,$5B,$01,$00,$01,$00  ; 70E7  type $08 in pose $5B: state 1 (knocked down), reaction 0
        FCB    $09,$5B,$01,$00,$01,$00  ; 70ED  type $09 in pose $5B: state 1 (knocked down), reaction 0
        FCB    $22,$5B,$01,$00,$01,$00  ; 70F3  type $22 in pose $5B: state 1 (knocked down), reaction 0
        FCB    $23,$5B,$01,$00,$01,$00  ; 70F9  type $23 in pose $5B: state 1 (knocked down), reaction 0
        FCB    $03,$59,$01,$00,$01,$00  ; 70FF  type $03 in pose $59: state 1 (knocked down), reaction 0
        FCB    $08,$59,$01,$00,$01,$00  ; 7105  type $08 in pose $59: state 1 (knocked down), reaction 0
        FCB    $09,$59,$01,$00,$01,$00  ; 710B  type $09 in pose $59: state 1 (knocked down), reaction 0
        FCB    $22,$59,$01,$00,$01,$00  ; 7111  type $22 in pose $59: state 1 (knocked down), reaction 0
        FCB    $23,$59,$01,$00,$01,$00  ; 7117  type $23 in pose $59: state 1 (knocked down), reaction 0
        FCB    $FF,$02,$00,$03,$01      ; 711D  anybody else: from the front state 2 (reels), reaction 0; from behind state 3 (dazed), reaction 1
        FCB    $FD                      ; 7122  end of the list
hit_pose_14
        FDB    hit_set_7085             ; 7123
        FDB    hit_set_none             ; 7125
        FDB    hit_set_7085             ; 7127
        FDB    hit_set_708D             ; 7129
        FDB    hit_set_7085             ; 712B
        FDB    hit_set_none             ; 712D
hit_pose_15
        FDB    hit_set_7085             ; 712F
        FDB    hit_set_none             ; 7131
        FDB    hit_set_7085             ; 7133
        FDB    hit_set_708D             ; 7135
        FDB    hit_set_7085             ; 7137
        FDB    hit_set_none             ; 7139
hit_pose_16
        FDB    hit_set_70AD             ; 713B
        FDB    hit_set_none             ; 713D
        FDB    hit_set_70AD             ; 713F
        FDB    hit_set_70B5             ; 7141
        FDB    hit_set_70AD             ; 7143
        FDB    hit_set_none             ; 7145
hit_pose_17
        FDB    hit_set_7153             ; 7147
        FDB    hit_set_715B             ; 7149
        FDB    hit_set_7153             ; 714B
        FDB    hit_set_none             ; 714D
        FDB    hit_set_7153             ; 714F
        FDB    hit_set_none             ; 7151
hit_set_7153
        FCB    $00,$00                  ; 7153
        FDB    body_box_02              ; 7155
        FDB    attack_box_none          ; 7157
        FDB    react_none               ; 7159
hit_set_715B
        FCB    $00,$00                  ; 715B
        FDB    body_box_38              ; 715D
        FDB    attack_box_none          ; 715F
        FDB    react_none               ; 7161
hit_pose_18
        FDB    hit_set_716F             ; 7163
        FDB    hit_set_7177             ; 7165
        FDB    hit_set_716F             ; 7167
        FDB    hit_set_none             ; 7169
        FDB    hit_set_716F             ; 716B
        FDB    hit_set_none             ; 716D
hit_set_716F
        FCB    $00,$00                  ; 716F
        FDB    body_box_14              ; 7171
        FDB    attack_box_none          ; 7173
        FDB    react_none               ; 7175
hit_set_7177
        FCB    $00,$00                  ; 7177
        FDB    body_box_41              ; 7179
        FDB    attack_box_none          ; 717B
        FDB    react_none               ; 717D
hit_pose_19
        FDB    hit_set_718B             ; 717F
        FDB    hit_set_none             ; 7181
        FDB    hit_set_7193             ; 7183
        FDB    hit_set_none             ; 7185
        FDB    hit_set_7193             ; 7187
        FDB    hit_set_none             ; 7189
hit_set_718B
        FCB    $01,$03                  ; 718B  attack, damage 3; pose $19 of players
        FDB    body_box_22              ; 718D  body box, attack box, reactions
        FDB    attack_box_03            ; 718F
        FDB    react_71A1               ; 7191
hit_set_7193
        FCB    $01,$03                  ; 7193  attack, damage 3; pose $19 of type 3, types 8 and up
        FDB    body_box_22              ; 7195  body box, attack box, reactions
        FDB    attack_box_03            ; 7197
        FDB    react_719B               ; 7199
react_719B
        FCB    $FF,$01,$00,$01,$01      ; 719B  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 71A0  end of the list
react_71A1
        FCB    $03,$59,$FC,$00,$FC,$01  ; 71A1  type $03 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $08,$59,$FC,$00,$FC,$01  ; 71A7  type $08 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $09,$59,$FC,$00,$FC,$01  ; 71AD  type $09 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $22,$59,$FC,$00,$FC,$01  ; 71B3  type $22 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $23,$59,$FC,$00,$FC,$01  ; 71B9  type $23 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $03,$5B,$FC,$00,$FC,$01  ; 71BF  type $03 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $08,$5B,$FC,$00,$FC,$01  ; 71C5  type $08 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $09,$5B,$FC,$00,$FC,$01  ; 71CB  type $09 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $22,$5B,$FC,$00,$FC,$01  ; 71D1  type $22 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $23,$5B,$FC,$00,$FC,$01  ; 71D7  type $23 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        FCB    $FF,$01,$00,$01,$01      ; 71DD  anybody else: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 71E2  end of the list
hit_pose_1A
        FDB    hit_set_71EF             ; 71E3
        FDB    hit_set_none             ; 71E5
        FDB    hit_set_71EF             ; 71E7
        FDB    hit_set_none             ; 71E9
        FDB    hit_set_none             ; 71EB
        FDB    hit_set_none             ; 71ED
hit_set_71EF
        FCB    $01,$00                  ; 71EF  attack, damage 0; pose $1A of players, type 3
        FDB    body_box_15              ; 71F1  body box, attack box, reactions
        FDB    attack_box_none          ; 71F3
        FDB    react_none               ; 71F5
hit_pose_1B
        FDB    hit_set_7203             ; 71F7
        FDB    hit_set_none             ; 71F9
        FDB    hit_set_7203             ; 71FB
        FDB    hit_set_none             ; 71FD
        FDB    hit_set_none             ; 71FF
        FDB    hit_set_none             ; 7201
hit_set_7203
        FCB    $01,$03                  ; 7203  attack, damage 3; pose $1B of players, type 3
        FDB    body_box_03              ; 7205  body box, attack box, reactions
        FDB    attack_box_04            ; 7207
        FDB    react_719B               ; 7209
hit_pose_1C
        FDB    hit_set_7217             ; 720B
        FDB    hit_set_none             ; 720D
        FDB    hit_set_7217             ; 720F
        FDB    hit_set_none             ; 7211
        FDB    hit_set_none             ; 7213
        FDB    hit_set_none             ; 7215
hit_set_7217
        FCB    $00,$00                  ; 7217
        FDB    body_box_16              ; 7219
        FDB    attack_box_none          ; 721B
        FDB    react_none               ; 721D
hit_pose_1D
        FDB    hit_set_722B             ; 721F
        FDB    hit_set_7233             ; 7221
        FDB    hit_set_722B             ; 7223
        FDB    hit_set_none             ; 7225
        FDB    hit_set_none             ; 7227
        FDB    hit_set_none             ; 7229
hit_set_722B
        FCB    $01,$05                  ; 722B  attack, damage 5; pose $1D of players, type 3
        FDB    body_box_17              ; 722D  body box, attack box, reactions
        FDB    attack_box_05            ; 722F
        FDB    react_723B               ; 7231
hit_set_7233
        FCB    $00,$00                  ; 7233
        FDB    body_box_38              ; 7235
        FDB    attack_box_none          ; 7237
        FDB    react_none               ; 7239
react_723B
        FCB    $FF,$01,$01,$01,$01      ; 723B  anybody: state 1 (knocked down), reaction 1
        FCB    $FD                      ; 7240  end of the list
hit_pose_1E
        FDB    hit_set_724D             ; 7241
        FDB    hit_set_7233             ; 7243
        FDB    hit_set_724D             ; 7245
        FDB    hit_set_none             ; 7247
        FDB    hit_set_none             ; 7249
        FDB    hit_set_none             ; 724B
hit_set_724D
        FCB    $00,$00                  ; 724D
        FDB    body_box_18              ; 724F
        FDB    attack_box_none          ; 7251
        FDB    react_none               ; 7253
hit_pose_1F
        FDB    hit_set_7261             ; 7255
        FDB    hit_set_7233             ; 7257
        FDB    hit_set_7261             ; 7259
        FDB    hit_set_none             ; 725B
        FDB    hit_set_none             ; 725D
        FDB    hit_set_none             ; 725F
hit_set_7261
        FCB    $01,$03                  ; 7261  attack, damage 3; pose $1F of players, type 3
        FDB    body_box_18              ; 7263  body box, attack box, reactions
        FDB    attack_box_06            ; 7265
        FDB    react_7269               ; 7267
react_7269
        FCB    $FE,$59,$01,$01,$FF,$00  ; 7269  anybody in pose $59: from the front state 1 (knocked down), reaction 1; from behind no hit
        FCB    $FE,$5B,$01,$01,$FF,$00  ; 726F  anybody in pose $5B: from the front state 1 (knocked down), reaction 1; from behind no hit
        FCB    $FF,$03,$00,$03,$01      ; 7275  anybody else: from the front state 3 (dazed), reaction 0; from behind state 3 (dazed), reaction 1
        FCB    $FD                      ; 727A  end of the list
hit_pose_20
        FDB    hit_set_7287             ; 727B
        FDB    hit_set_728F             ; 727D
        FDB    hit_set_7287             ; 727F
        FDB    hit_set_none             ; 7281
        FDB    hit_set_none             ; 7283
        FDB    hit_set_none             ; 7285
hit_set_7287
        FCB    $00,$00                  ; 7287
        FDB    body_box_11              ; 7289
        FDB    attack_box_none          ; 728B
        FDB    react_none               ; 728D
hit_set_728F
        FCB    $00,$00                  ; 728F
        FDB    body_box_42              ; 7291
        FDB    attack_box_none          ; 7293
        FDB    react_none               ; 7295
hit_pose_21
        FDB    hit_set_72A3             ; 7297
        FDB    hit_set_7233             ; 7299
        FDB    hit_set_72A3             ; 729B
        FDB    hit_set_none             ; 729D
        FDB    hit_set_none             ; 729F
        FDB    hit_set_none             ; 72A1
hit_set_72A3
        FCB    $01,$01                  ; 72A3  attack, damage 1; pose $21 of players, type 3
        FDB    body_box_16              ; 72A5  body box, attack box, reactions
        FDB    attack_box_07            ; 72A7
        FDB    react_72AB               ; 72A9
react_72AB
        FCB    $FF,$03,$00,$03,$01      ; 72AB  anybody: from the front state 3 (dazed), reaction 0; from behind state 3 (dazed), reaction 1
        FCB    $FD                      ; 72B0  end of the list
hit_pose_22
        FDB    hit_set_72BD             ; 72B1
        FDB    hit_set_7233             ; 72B3
        FDB    hit_set_72BD             ; 72B5
        FDB    hit_set_none             ; 72B7
        FDB    hit_set_72BD             ; 72B9
        FDB    hit_set_none             ; 72BB
hit_set_72BD
        FCB    $00,$00                  ; 72BD
        FDB    body_box_17              ; 72BF
        FDB    attack_box_none          ; 72C1
        FDB    react_none               ; 72C3
hit_pose_23
        FDB    hit_set_72BD             ; 72C5
        FDB    hit_set_72D1             ; 72C7
        FDB    hit_set_72BD             ; 72C9
        FDB    hit_set_none             ; 72CB
        FDB    hit_set_72BD             ; 72CD
        FDB    hit_set_none             ; 72CF
hit_set_72D1
        FCB    $01,$01                  ; 72D1  attack, damage 1; pose $23 of type 2
        FDB    body_box_38              ; 72D3  body box, attack box, reactions
        FDB    attack_box_19            ; 72D5
        FDB    react_72D9               ; 72D7
react_72D9
        FCB    $FF,$01,$00,$01,$01      ; 72D9  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 72DE  end of the list
hit_pose_24
        FDB    hit_set_72BD             ; 72DF
        FDB    hit_set_7233             ; 72E1
        FDB    hit_set_72BD             ; 72E3
        FDB    hit_set_none             ; 72E5
        FDB    hit_set_72BD             ; 72E7
        FDB    hit_set_none             ; 72E9
hit_pose_25
        FDB    hit_set_72F7             ; 72EB
        FDB    hit_set_7233             ; 72ED
        FDB    hit_set_72F7             ; 72EF
        FDB    hit_set_none             ; 72F1
        FDB    hit_set_72F7             ; 72F3
        FDB    hit_set_none             ; 72F5
hit_set_72F7
        FCB    $00,$00                  ; 72F7
        FDB    body_box_04              ; 72F9
        FDB    attack_box_none          ; 72FB
        FDB    react_none               ; 72FD
hit_pose_26
        FDB    hit_set_730B             ; 72FF
        FDB    hit_set_7313             ; 7301
        FDB    hit_set_730B             ; 7303
        FDB    hit_set_none             ; 7305
        FDB    hit_set_730B             ; 7307
        FDB    hit_set_none             ; 7309
hit_set_730B
        FCB    $00,$00                  ; 730B
        FDB    body_box_05              ; 730D
        FDB    attack_box_none          ; 730F
        FDB    react_none               ; 7311
hit_set_7313
        FCB    $01,$00                  ; 7313  attack, damage 0; pose $26 of type 2
        FDB    body_box_38              ; 7315  body box, attack box, reactions
        FDB    attack_box_20            ; 7317
        FDB    react_731B               ; 7319
react_731B
        FCB    $00,$1F,$01,$09,$FF,$FF  ; 731B  player in pose $1F: from the front state 1 (knocked down), reaction 9; from behind no hit
        FCB    $00,$3A,$01,$09,$FF,$FF  ; 7321  player in pose $3A: from the front state 1 (knocked down), reaction 9; from behind no hit
        FCB    $FD                      ; 7327  end of the list
hit_pose_27
        FDB    hit_set_7334             ; 7328
        FDB    hit_set_733C             ; 732A
        FDB    hit_set_7334             ; 732C
        FDB    hit_set_none             ; 732E
        FDB    hit_set_7334             ; 7330
        FDB    hit_set_none             ; 7332
hit_set_7334
        FCB    $00,$00                  ; 7334
        FDB    body_box_16              ; 7336
        FDB    attack_box_none          ; 7338
        FDB    react_none               ; 733A
hit_set_733C
        FCB    $00,$00                  ; 733C
        FDB    body_box_43              ; 733E
        FDB    attack_box_none          ; 7340
        FDB    react_none               ; 7342
hit_pose_28
        FDB    hit_set_7350             ; 7344
        FDB    hit_set_7358             ; 7346
        FDB    hit_set_7350             ; 7348
        FDB    hit_set_none             ; 734A
        FDB    hit_set_7350             ; 734C
        FDB    hit_set_none             ; 734E
hit_set_7350
        FCB    $00,$00                  ; 7350
        FDB    body_box_16              ; 7352
        FDB    attack_box_none          ; 7354
        FDB    react_none               ; 7356
hit_set_7358
        FCB    $01,$04                  ; 7358  attack, damage 4; pose $28 of type 2
        FDB    body_box_44              ; 735A  body box, attack box, reactions
        FDB    attack_box_21            ; 735C
        FDB    react_7360               ; 735E
react_7360
        FCB    $FF,$01,$00,$01,$01      ; 7360  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 7365  end of the list
hit_pose_29
        FDB    hit_set_7372             ; 7366
        FDB    hit_set_none             ; 7368
        FDB    hit_set_7372             ; 736A
        FDB    hit_set_none             ; 736C
        FDB    hit_set_7372             ; 736E
        FDB    hit_set_none             ; 7370
hit_set_7372
        FCB    $00,$00                  ; 7372
        FDB    body_box_16              ; 7374
        FDB    attack_box_none          ; 7376
        FDB    react_none               ; 7378
hit_pose_2C
        FDB    hit_set_7386             ; 737A
        FDB    hit_set_none             ; 737C
        FDB    hit_set_7386             ; 737E
        FDB    hit_set_738E             ; 7380
        FDB    hit_set_7396             ; 7382
        FDB    hit_set_none             ; 7384
hit_set_7386
        FCB    $00,$00                  ; 7386
        FDB    body_box_16              ; 7388
        FDB    attack_box_none          ; 738A
        FDB    react_none               ; 738C
hit_set_738E
        FCB    $00,$00                  ; 738E
        FDB    body_box_35              ; 7390
        FDB    attack_box_none          ; 7392
        FDB    react_none               ; 7394
hit_set_7396
        FCB    $00,$00                  ; 7396
        FDB    body_box_37              ; 7398
        FDB    attack_box_none          ; 739A
        FDB    react_none               ; 739C
hit_pose_2D
        FDB    hit_set_73AA             ; 739E
        FDB    hit_set_none             ; 73A0
        FDB    hit_set_73AA             ; 73A2
        FDB    hit_set_738E             ; 73A4
        FDB    hit_set_7396             ; 73A6
        FDB    hit_set_none             ; 73A8
hit_set_73AA
        FCB    $01,$06                  ; 73AA  attack, damage 6; pose $2D of players, type 3
        FDB    body_box_07              ; 73AC  body box, attack box, reactions
        FDB    attack_box_09            ; 73AE
        FDB    react_73B2               ; 73B0
react_73B2
        FCB    $FF,$01,$00,$01,$01      ; 73B2  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 73B7  end of the list
hit_pose_2E
        FDB    hit_set_73C4             ; 73B8
        FDB    hit_set_none             ; 73BA
        FDB    hit_set_73C4             ; 73BC
        FDB    hit_set_73CC             ; 73BE
        FDB    hit_set_73D4             ; 73C0
        FDB    hit_set_none             ; 73C2
hit_set_73C4
        FCB    $00,$00                  ; 73C4
        FDB    body_box_17              ; 73C6
        FDB    attack_box_none          ; 73C8
        FDB    react_none               ; 73CA
hit_set_73CC
        FCB    $01,$01                  ; 73CC  attack, damage 1; pose $2E of types 4-7
        FDB    body_box_35              ; 73CE  body box, attack box, reactions
        FDB    attack_box_15            ; 73D0
        FDB    react_73DC               ; 73D2
hit_set_73D4
        FCB    $01,$01                  ; 73D4  attack, damage 1; pose $2E of types 8 and up
        FDB    body_box_37              ; 73D6  body box, attack box, reactions
        FDB    attack_box_18            ; 73D8
        FDB    react_73E2               ; 73DA
react_73DC
        FCB    $FF,$01,$00,$01,$01      ; 73DC  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 73E1  end of the list
react_73E2
        FCB    $FF,$03,$00,$01,$01      ; 73E2  anybody: from the front state 3 (dazed), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 73E7  end of the list
hit_pose_2F
        FDB    hit_set_73F4             ; 73E8
        FDB    hit_set_none             ; 73EA
        FDB    hit_set_73F4             ; 73EC
        FDB    hit_set_none             ; 73EE
        FDB    hit_set_73FC             ; 73F0
        FDB    hit_set_none             ; 73F2
hit_set_73F4
        FCB    $01,$01                  ; 73F4  attack, damage 1; pose $2F of players, type 3
        FDB    body_box_16              ; 73F6  body box, attack box, reactions
        FDB    attack_box_14            ; 73F8
        FDB    react_7404               ; 73FA
hit_set_73FC
        FCB    $00,$00                  ; 73FC
        FDB    body_box_16              ; 73FE
        FDB    attack_box_none          ; 7400
        FDB    react_none               ; 7402
react_7404
        FCB    $FF,$03,$00,$01,$01      ; 7404  anybody: from the front state 3 (dazed), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 7409  end of the list
hit_pose_30
        FDB    hit_set_7416             ; 740A
        FDB    hit_set_none             ; 740C
        FDB    hit_set_7416             ; 740E
        FDB    hit_set_none             ; 7410
        FDB    hit_set_7416             ; 7412
        FDB    hit_set_none             ; 7414
hit_set_7416
        FCB    $00,$00                  ; 7416
        FDB    body_box_03              ; 7418
        FDB    attack_box_none          ; 741A
        FDB    react_none               ; 741C
hit_pose_31
        FDB    hit_set_742A             ; 741E
        FDB    hit_set_none             ; 7420
        FDB    hit_set_742A             ; 7422
        FDB    hit_set_none             ; 7424
        FDB    hit_set_742A             ; 7426
        FDB    hit_set_none             ; 7428
hit_set_742A
        FCB    $00,$00                  ; 742A
        FDB    body_box_15              ; 742C
        FDB    attack_box_none          ; 742E
        FDB    react_none               ; 7430
hit_pose_32
        FDB    hit_set_743E             ; 7432
        FDB    hit_set_none             ; 7434
        FDB    hit_set_743E             ; 7436
        FDB    hit_set_none             ; 7438
        FDB    hit_set_743E             ; 743A
        FDB    hit_set_none             ; 743C
hit_set_743E
        FCB    $00,$00                  ; 743E
        FDB    body_box_04              ; 7440
        FDB    attack_box_none          ; 7442
        FDB    react_none               ; 7444
hit_pose_33
        FDB    hit_set_7452             ; 7446
        FDB    hit_set_none             ; 7448
        FDB    hit_set_7452             ; 744A
        FDB    hit_set_none             ; 744C
        FDB    hit_set_7452             ; 744E
        FDB    hit_set_none             ; 7450
hit_set_7452
        FCB    $00,$00                  ; 7452
        FDB    body_box_17              ; 7454
        FDB    attack_box_none          ; 7456
        FDB    react_none               ; 7458
hit_pose_34
        FDB    hit_set_none             ; 745A
        FDB    hit_set_none             ; 745C
        FDB    hit_set_7466             ; 745E
        FDB    hit_set_none             ; 7460
        FDB    hit_set_none             ; 7462
        FDB    hit_set_none             ; 7464
hit_set_7466
        FCB    $00,$00                  ; 7466
        FDB    body_box_26              ; 7468
        FDB    attack_box_none          ; 746A
        FDB    react_none               ; 746C
hit_pose_35
        FDB    hit_set_none             ; 746E
        FDB    hit_set_none             ; 7470
        FDB    hit_set_none             ; 7472
        FDB    hit_set_747A             ; 7474
        FDB    hit_set_none             ; 7476
        FDB    hit_set_none             ; 7478
hit_set_747A
        FCB    $00,$00                  ; 747A
        FDB    body_box_31              ; 747C
        FDB    attack_box_none          ; 747E
        FDB    react_none               ; 7480
hit_pose_36
        FDB    hit_set_748E             ; 7482
        FDB    hit_set_none             ; 7484
        FDB    hit_set_748E             ; 7486
        FDB    hit_set_7496             ; 7488
        FDB    hit_set_none             ; 748A
        FDB    hit_set_none             ; 748C
hit_set_748E
        FCB    $00,$00                  ; 748E
        FDB    body_box_08              ; 7490
        FDB    attack_box_none          ; 7492
        FDB    react_none               ; 7494
hit_set_7496
        FCB    $00,$00                  ; 7496
        FDB    body_box_31              ; 7498
        FDB    attack_box_none          ; 749A
        FDB    react_none               ; 749C
hit_pose_37
        FDB    hit_set_74AA             ; 749E
        FDB    hit_set_none             ; 74A0
        FDB    hit_set_74AA             ; 74A2
        FDB    hit_set_74B2             ; 74A4
        FDB    hit_set_none             ; 74A6
        FDB    hit_set_none             ; 74A8
hit_set_74AA
        FCB    $01,$03                  ; 74AA  attack, damage 3; pose $37 of players, type 3
        FDB    body_box_08              ; 74AC  body box, attack box, reactions
        FDB    attack_box_10            ; 74AE
        FDB    react_74BA               ; 74B0
hit_set_74B2
        FCB    $00,$00                  ; 74B2
        FDB    body_box_31              ; 74B4
        FDB    attack_box_none          ; 74B6
        FDB    react_none               ; 74B8
react_74BA
        FCB    $FF,$01,$00,$01,$01      ; 74BA  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 74BF  end of the list
hit_pose_38
        FDB    hit_set_74CC             ; 74C0
        FDB    hit_set_none             ; 74C2
        FDB    hit_set_74CC             ; 74C4
        FDB    hit_set_none             ; 74C6
        FDB    hit_set_none             ; 74C8
        FDB    hit_set_none             ; 74CA
hit_set_74CC
        FCB    $00,$00                  ; 74CC
        FDB    body_box_15              ; 74CE
        FDB    attack_box_none          ; 74D0
        FDB    react_none               ; 74D2
hit_pose_39
        FDB    hit_set_74E0             ; 74D4
        FDB    hit_set_none             ; 74D6
        FDB    hit_set_74E0             ; 74D8
        FDB    hit_set_none             ; 74DA
        FDB    hit_set_none             ; 74DC
        FDB    hit_set_none             ; 74DE
hit_set_74E0
        FCB    $00,$00                  ; 74E0
        FDB    body_box_23              ; 74E2
        FDB    attack_box_none          ; 74E4
        FDB    react_none               ; 74E6
hit_pose_3A
        FDB    hit_set_74F4             ; 74E8
        FDB    hit_set_none             ; 74EA
        FDB    hit_set_74FC             ; 74EC
        FDB    hit_set_none             ; 74EE
        FDB    hit_set_none             ; 74F0
        FDB    hit_set_none             ; 74F2
hit_set_74F4
        FCB    $01,$04                  ; 74F4  attack, damage 4; pose $3A of players
        FDB    body_box_24              ; 74F6  body box, attack box, reactions
        FDB    attack_box_11            ; 74F8
        FDB    react_750A               ; 74FA
hit_set_74FC
        FCB    $01,$04                  ; 74FC  attack, damage 4; pose $3A of type 3
        FDB    body_box_24              ; 74FE  body box, attack box, reactions
        FDB    attack_box_11            ; 7500
        FDB    react_7504               ; 7502
react_7504
        FCB    $FF,$01,$00,$01,$01      ; 7504  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 7509  end of the list
react_750A
        FCB    $FF,$01,$00,$01,$01      ; 750A  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 750F  end of the list
hit_pose_3B
        FDB    hit_set_751C             ; 7510
        FDB    hit_set_none             ; 7512
        FDB    hit_set_751C             ; 7514
        FDB    hit_set_none             ; 7516
        FDB    hit_set_none             ; 7518
        FDB    hit_set_none             ; 751A
hit_set_751C
        FCB    $00,$00                  ; 751C
        FDB    body_box_16              ; 751E
        FDB    attack_box_none          ; 7520
        FDB    react_none               ; 7522
hit_pose_41
        FDB    hit_set_7530             ; 7524
        FDB    hit_set_none             ; 7526
        FDB    hit_set_7530             ; 7528
        FDB    hit_set_none             ; 752A
        FDB    hit_set_7530             ; 752C
        FDB    hit_set_none             ; 752E
hit_set_7530
        FCB    $00,$00                  ; 7530
        FDB    body_box_21              ; 7532
        FDB    attack_box_none          ; 7534
        FDB    react_none               ; 7536
hit_pose_43
        FDB    hit_set_7544             ; 7538
        FDB    hit_set_none             ; 753A
        FDB    hit_set_7544             ; 753C
        FDB    hit_set_754C             ; 753E
        FDB    hit_set_7544             ; 7540
        FDB    hit_set_none             ; 7542
hit_set_7544
        FCB    $00,$00                  ; 7544
        FDB    body_box_03              ; 7546
        FDB    attack_box_none          ; 7548
        FDB    react_none               ; 754A
hit_set_754C
        FCB    $00,$00                  ; 754C
        FDB    body_box_29              ; 754E
        FDB    attack_box_none          ; 7550
        FDB    react_none               ; 7552
hit_pose_44
        FDB    hit_set_7560             ; 7554
        FDB    hit_set_none             ; 7556
        FDB    hit_set_7560             ; 7558
        FDB    hit_set_7568             ; 755A
        FDB    hit_set_7560             ; 755C
        FDB    hit_set_none             ; 755E
hit_set_7560
        FCB    $00,$00                  ; 7560
        FDB    body_box_03              ; 7562
        FDB    attack_box_none          ; 7564
        FDB    react_none               ; 7566
hit_set_7568
        FCB    $00,$00                  ; 7568
        FDB    body_box_25              ; 756A
        FDB    attack_box_none          ; 756C
        FDB    react_none               ; 756E
hit_pose_45
        FDB    hit_set_757C             ; 7570
        FDB    hit_set_none             ; 7572
        FDB    hit_set_757C             ; 7574
        FDB    hit_set_none             ; 7576
        FDB    hit_set_757C             ; 7578
        FDB    hit_set_none             ; 757A
hit_set_757C
        FCB    $01,$05                  ; 757C  attack, damage 5; pose $45 of players, type 3, types 8 and up
        FDB    body_box_12              ; 757E  body box, attack box, reactions
        FDB    attack_box_12            ; 7580
        FDB    react_7584               ; 7582
react_7584
        FCB    $03,$59,$01,$01,$FC,$00  ; 7584  type $03 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $08,$59,$01,$01,$FC,$00  ; 758A  type $08 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $09,$59,$01,$01,$FC,$00  ; 7590  type $09 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $22,$59,$01,$01,$FC,$00  ; 7596  type $22 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $23,$59,$01,$01,$FC,$00  ; 759C  type $23 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $03,$5B,$01,$01,$FC,$00  ; 75A2  type $03 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $08,$5B,$01,$01,$FC,$00  ; 75A8  type $08 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $09,$5B,$01,$01,$FC,$00  ; 75AE  type $09 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $22,$5B,$01,$01,$FC,$00  ; 75B4  type $22 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $23,$5B,$01,$01,$FC,$00  ; 75BA  type $23 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        FCB    $FF,$01,$00,$01,$01      ; 75C0  anybody else: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 75C5  end of the list
hit_pose_46
        FDB    hit_set_75D2             ; 75C6
        FDB    hit_set_none             ; 75C8
        FDB    hit_set_75D2             ; 75CA
        FDB    hit_set_75DA             ; 75CC
        FDB    hit_set_75D2             ; 75CE
        FDB    hit_set_none             ; 75D0
hit_set_75D2
        FCB    $00,$00                  ; 75D2
        FDB    body_box_03              ; 75D4
        FDB    attack_box_none          ; 75D6
        FDB    react_none               ; 75D8
hit_set_75DA
        FCB    $01,$01                  ; 75DA  attack, damage 1; pose $46 of types 4-7
        FDB    body_box_27              ; 75DC  body box, attack box, reactions
        FDB    attack_box_17            ; 75DE
        FDB    react_75E2               ; 75E0
react_75E2
        FCB    $FF,$01,$00,$01,$01      ; 75E2  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        FCB    $FD                      ; 75E7  end of the list
hit_pose_47
        FDB    hit_set_75F4             ; 75E8
        FDB    hit_set_none             ; 75EA
        FDB    hit_set_75F4             ; 75EC
        FDB    hit_set_75FC             ; 75EE
        FDB    hit_set_75F4             ; 75F0
        FDB    hit_set_none             ; 75F2
hit_set_75F4
        FCB    $00,$00                  ; 75F4
        FDB    body_box_19              ; 75F6
        FDB    attack_box_none          ; 75F8
        FDB    react_none               ; 75FA
hit_set_75FC
        FCB    $00,$00                  ; 75FC
        FDB    body_box_32              ; 75FE
        FDB    attack_box_none          ; 7600
        FDB    react_none               ; 7602
hit_pose_48
        FDB    hit_set_7610             ; 7604
        FDB    hit_set_none             ; 7606
        FDB    hit_set_7610             ; 7608
        FDB    hit_set_7618             ; 760A
        FDB    hit_set_7610             ; 760C
        FDB    hit_set_none             ; 760E
hit_set_7610
        FCB    $00,$00                  ; 7610
        FDB    body_box_20              ; 7612
        FDB    attack_box_none          ; 7614
        FDB    react_none               ; 7616
hit_set_7618
        FCB    $00,$00                  ; 7618
        FDB    body_box_33              ; 761A
        FDB    attack_box_none          ; 761C
        FDB    react_none               ; 761E
hit_pose_49
        FDB    hit_set_762C             ; 7620
        FDB    hit_set_none             ; 7622
        FDB    hit_set_762C             ; 7624
        FDB    hit_set_7634             ; 7626
        FDB    hit_set_762C             ; 7628
        FDB    hit_set_none             ; 762A
hit_set_762C
        FCB    $00,$00                  ; 762C
        FDB    body_box_12              ; 762E
        FDB    attack_box_none          ; 7630
        FDB    react_none               ; 7632
hit_set_7634
        FCB    $00,$00                  ; 7634
        FDB    body_box_36              ; 7636
        FDB    attack_box_none          ; 7638
        FDB    react_none               ; 763A
hit_pose_4A
        FDB    hit_set_7648             ; 763C
        FDB    hit_set_none             ; 763E
        FDB    hit_set_7648             ; 7640
        FDB    hit_set_7650             ; 7642
        FDB    hit_set_7648             ; 7644
        FDB    hit_set_none             ; 7646
hit_set_7648
        FCB    $00,$00                  ; 7648
        FDB    body_box_16              ; 764A
        FDB    attack_box_none          ; 764C
        FDB    react_none               ; 764E
hit_set_7650
        FCB    $00,$00                  ; 7650
        FDB    body_box_34              ; 7652
        FDB    attack_box_none          ; 7654
        FDB    react_none               ; 7656
hit_pose_4B
        FDB    hit_set_7664             ; 7658
        FDB    hit_set_none             ; 765A
        FDB    hit_set_7664             ; 765C
        FDB    hit_set_7650             ; 765E
        FDB    hit_set_7664             ; 7660
        FDB    hit_set_none             ; 7662
hit_set_7664
        FCB    $00,$00                  ; 7664
        FDB    body_box_16              ; 7666
        FDB    attack_box_none          ; 7668
        FDB    react_none               ; 766A
hit_pose_4C
        FDB    hit_set_7678             ; 766C
        FDB    hit_set_none             ; 766E
        FDB    hit_set_7678             ; 7670
        FDB    hit_set_7650             ; 7672
        FDB    hit_set_7678             ; 7674
        FDB    hit_set_none             ; 7676
hit_set_7678
        FCB    $00,$00                  ; 7678
        FDB    body_box_16              ; 767A
        FDB    attack_box_none          ; 767C
        FDB    react_none               ; 767E
hit_pose_4D
        FDB    hit_set_768C             ; 7680
        FDB    hit_set_none             ; 7682
        FDB    hit_set_768C             ; 7684
        FDB    hit_set_7650             ; 7686
        FDB    hit_set_768C             ; 7688
        FDB    hit_set_none             ; 768A
hit_set_768C
        FCB    $00,$00                  ; 768C
        FDB    body_box_16              ; 768E
        FDB    attack_box_none          ; 7690
        FDB    react_none               ; 7692
hit_pose_4E
        FDB    hit_set_76A0             ; 7694
        FDB    hit_set_none             ; 7696
        FDB    hit_set_76A0             ; 7698
        FDB    hit_set_7650             ; 769A
        FDB    hit_set_76A0             ; 769C
        FDB    hit_set_none             ; 769E
hit_set_76A0
        FCB    $00,$00                  ; 76A0
        FDB    body_box_16              ; 76A2
        FDB    attack_box_none          ; 76A4
        FDB    react_none               ; 76A6
hit_pose_4F
        FDB    hit_set_76B4             ; 76A8
        FDB    hit_set_none             ; 76AA
        FDB    hit_set_76B4             ; 76AC
        FDB    hit_set_7650             ; 76AE
        FDB    hit_set_76B4             ; 76B0
        FDB    hit_set_none             ; 76B2
hit_set_76B4
        FCB    $00,$00                  ; 76B4
        FDB    body_box_16              ; 76B6
        FDB    attack_box_none          ; 76B8
        FDB    react_none               ; 76BA
hit_pose_50
        FDB    hit_set_76C8             ; 76BC
        FDB    hit_set_none             ; 76BE
        FDB    hit_set_76C8             ; 76C0
        FDB    hit_set_7650             ; 76C2
        FDB    hit_set_76C8             ; 76C4
        FDB    hit_set_none             ; 76C6
hit_set_76C8
        FCB    $00,$00                  ; 76C8
        FDB    body_box_16              ; 76CA
        FDB    attack_box_none          ; 76CC
        FDB    react_none               ; 76CE
hit_pose_51
        FDB    hit_set_76DC             ; 76D0
        FDB    hit_set_none             ; 76D2
        FDB    hit_set_76DC             ; 76D4
        FDB    hit_set_7650             ; 76D6
        FDB    hit_set_76DC             ; 76D8
        FDB    hit_set_none             ; 76DA
hit_set_76DC
        FCB    $00,$00                  ; 76DC
        FDB    body_box_16              ; 76DE
        FDB    attack_box_none          ; 76E0
        FDB    react_none               ; 76E2
hit_pose_52
        FDB    hit_set_76F0             ; 76E4
        FDB    hit_set_none             ; 76E6
        FDB    hit_set_76F0             ; 76E8
        FDB    hit_set_7650             ; 76EA
        FDB    hit_set_76F0             ; 76EC
        FDB    hit_set_none             ; 76EE
hit_set_76F0
        FCB    $00,$00                  ; 76F0
        FDB    body_box_09              ; 76F2
        FDB    attack_box_none          ; 76F4
        FDB    react_none               ; 76F6

* Poses $53-$56.
hit_pose_53
        FDB    hit_set_773C             ; 76F8
        FDB    hit_set_none             ; 76FA
        FDB    hit_set_773C             ; 76FC
        FDB    hit_set_none             ; 76FE
        FDB    hit_set_773C             ; 7700
        FDB    hit_set_none             ; 7702

* Not referenced.
        FCB    $00,$00                  ; 7704
        FDB    body_box_none            ; 7706
        FDB    attack_box_none          ; 7708
        FDB    react_none               ; 770A

* Pose list that hit_pose_tbl does not refer to.
hit_pose_x770C
        FDB    hit_set_none             ; 770C
        FDB    hit_set_none             ; 770E
        FDB    hit_set_none             ; 7710
        FDB    hit_set_none             ; 7712
        FDB    hit_set_none             ; 7714
        FDB    hit_set_none             ; 7716

* Pose list that hit_pose_tbl does not refer to.
hit_pose_x7718
        FDB    hit_set_none             ; 7718
        FDB    hit_set_none             ; 771A
        FDB    hit_set_none             ; 771C
        FDB    hit_set_none             ; 771E
        FDB    hit_set_none             ; 7720
        FDB    hit_set_none             ; 7722

* Pose list that hit_pose_tbl does not refer to.
hit_pose_x7724
        FDB    hit_set_none             ; 7724
        FDB    hit_set_none             ; 7726
        FDB    hit_set_none             ; 7728
        FDB    hit_set_none             ; 772A
        FDB    hit_set_none             ; 772C
        FDB    hit_set_none             ; 772E

* Poses $59, $5F-$62.
hit_pose_59
        FDB    hit_set_773C             ; 7730
        FDB    hit_set_none             ; 7732
        FDB    hit_set_773C             ; 7734
        FDB    hit_set_none             ; 7736
        FDB    hit_set_773C             ; 7738
        FDB    hit_set_none             ; 773A
hit_set_773C
        FCB    $00,$00                  ; 773C
        FDB    body_box_10              ; 773E
        FDB    attack_box_none          ; 7740
        FDB    react_none               ; 7742
hit_pose_5A
        FDB    hit_set_773C             ; 7744
        FDB    hit_set_none             ; 7746
        FDB    hit_set_773C             ; 7748
        FDB    hit_set_none             ; 774A
        FDB    hit_set_773C             ; 774C
        FDB    hit_set_none             ; 774E
hit_pose_5B
        FDB    hit_set_773C             ; 7750
        FDB    hit_set_none             ; 7752
        FDB    hit_set_773C             ; 7754
        FDB    hit_set_none             ; 7756
        FDB    hit_set_773C             ; 7758
        FDB    hit_set_none             ; 775A
hit_pose_5C
        FDB    hit_set_773C             ; 775C
        FDB    hit_set_none             ; 775E
        FDB    hit_set_773C             ; 7760
        FDB    hit_set_none             ; 7762
        FDB    hit_set_773C             ; 7764
        FDB    hit_set_none             ; 7766

* Pose list that hit_pose_tbl does not refer to.
hit_pose_x7768
        FDB    hit_set_none             ; 7768
        FDB    hit_set_none             ; 776A
        FDB    hit_set_7774             ; 776C
        FDB    hit_set_none             ; 776E
        FDB    hit_set_7774             ; 7770
        FDB    hit_set_none             ; 7772
hit_set_7774
        FCB    $01,$04                  ; 7774  priority 1, damage 4
        FDB    body_box_10              ; 7776
        FDB    attack_box_none          ; 7778
        FDB    react_none               ; 777A
hit_pose_63
        FDB    hit_set_none             ; 777C
        FDB    hit_set_none             ; 777E
        FDB    hit_set_7788             ; 7780
        FDB    hit_set_none             ; 7782
        FDB    hit_set_7788             ; 7784
        FDB    hit_set_none             ; 7786
hit_set_7788
        FCB    $01,$04                  ; 7788  attack, damage 4; pose $63 of type 3, types 8 and up
        FDB    body_box_10              ; 778A  body box, attack box, reactions
        FDB    attack_box_13            ; 778C
        FDB    react_7790               ; 778E
react_7790
        FCB    $FF,$03,$00,$03,$01      ; 7790  anybody: from the front state 3 (dazed), reaction 0; from behind state 3 (dazed), reaction 1
        FCB    $FD                      ; 7795  end of the list

* Body boxes: signed x offset (mirrored with the facing), z offset, width, height in pixels.
body_box_none
        FCB    $00,$00,$00,$00          ; 7796  no body: cannot be hit
body_box_01
        FCB    $08,$00,$20,$0C          ; 779A  x +8, z 0, 32 wide, 12 high; not used by any set
body_box_02
        FCB    $00,$10,$0C,$38          ; 779E  x +0, z 16, 12 wide, 56 high
body_box_03
        FCB    $00,$00,$0C,$38          ; 77A2  x +0, z 0, 12 wide, 56 high
body_box_04
        FCB    $00,$00,$08,$38          ; 77A6  x +0, z 0, 8 wide, 56 high
body_box_05
        FCB    $00,$10,$0C,$28          ; 77AA  x +0, z 16, 12 wide, 40 high
body_box_06
        FCB    $00,$10,$10,$28          ; 77AE  x +0, z 16, 16 wide, 40 high; not used by any set
body_box_07
        FCB    $00,$00,$08,$38          ; 77B2  x +0, z 0, 8 wide, 56 high
body_box_08
        FCB    $00,$20,$10,$10          ; 77B6  x +0, z 32, 16 wide, 16 high
body_box_09
        FCB    $00,$10,$10,$20          ; 77BA  x +0, z 16, 16 wide, 32 high
body_box_10
        FCB    $00,$00,$08,$38          ; 77BE  x +0, z 0, 8 wide, 56 high
body_box_11
        FCB    $FC,$00,$0C,$38          ; 77C2  x -4, z 0, 12 wide, 56 high
body_box_12
        FCB    $FC,$00,$08,$38          ; 77C6  x -4, z 0, 8 wide, 56 high
body_box_13
        FCB    $F8,$00,$28,$38          ; 77CA  x -8, z 0, 40 wide, 56 high
body_box_14
        FCB    $F8,$10,$10,$18          ; 77CE  x -8, z 16, 16 wide, 24 high
body_box_15
        FCB    $F8,$00,$08,$38          ; 77D2  x -8, z 0, 8 wide, 56 high
body_box_16
        FCB    $F8,$00,$10,$38          ; 77D6  x -8, z 0, 16 wide, 56 high
body_box_17
        FCB    $FA,$08,$0A,$2A          ; 77DA  x -6, z 8, 10 wide, 42 high
body_box_18
        FCB    $F8,$18,$0C,$20          ; 77DE  x -8, z 24, 12 wide, 32 high
body_box_19
        FCB    $F8,$00,$10,$20          ; 77E2  x -8, z 0, 16 wide, 32 high
body_box_20
        FCB    $F8,$00,$10,$30          ; 77E6  x -8, z 0, 16 wide, 48 high
body_box_21
        FCB    $F8,$08,$10,$18          ; 77EA  x -8, z 8, 16 wide, 24 high
body_box_22
        FCB    $F0,$10,$10,$18          ; 77EE  x -16, z 16, 16 wide, 24 high
body_box_23
        FCB    $F0,$00,$10,$38          ; 77F2  x -16, z 0, 16 wide, 56 high
body_box_24
        FCB    $F0,$18,$10,$20          ; 77F6  x -16, z 24, 16 wide, 32 high
body_box_25
        FCB    $04,$10,$10,$30          ; 77FA  x +4, z 16, 16 wide, 48 high
body_box_26
        FCB    $00,$00,$10,$40          ; 77FE  x +0, z 0, 16 wide, 64 high
body_box_27
        FCB    $00,$10,$10,$38          ; 7802  x +0, z 16, 16 wide, 56 high
body_box_28
        FCB    $FC,$18,$0C,$30          ; 7806  x -4, z 24, 12 wide, 48 high
body_box_29
        FCB    $FC,$10,$10,$30          ; 780A  x -4, z 16, 16 wide, 48 high
body_box_30
        FCB    $FC,$10,$10,$38          ; 780E  x -4, z 16, 16 wide, 56 high; not used by any set
body_box_31
        FCB    $F8,$00,$10,$48          ; 7812  x -8, z 0, 16 wide, 72 high
body_box_32
        FCB    $F8,$00,$18,$28          ; 7816  x -8, z 0, 24 wide, 40 high
body_box_33
        FCB    $F8,$00,$10,$38          ; 781A  x -8, z 0, 16 wide, 56 high
body_box_34
        FCB    $F8,$18,$10,$30          ; 781E  x -8, z 24, 16 wide, 48 high
body_box_35
        FCB    $F4,$00,$0C,$48          ; 7822  x -12, z 0, 12 wide, 72 high
body_box_36
        FCB    $F8,$18,$10,$30          ; 7826  x -8, z 24, 16 wide, 48 high
body_box_37
        FCB    $F8,$00,$10,$18          ; 782A  x -8, z 0, 16 wide, 24 high
body_box_38
        FCB    $F8,$00,$10,$38          ; 782E  x -8, z 0, 16 wide, 56 high
body_box_39
        FCB    $F4,$00,$10,$30          ; 7832  x -12, z 0, 16 wide, 48 high
body_box_40
        FCB    $00,$00,$10,$28          ; 7836  x +0, z 0, 16 wide, 40 high; not used by any set
body_box_41
        FCB    $F8,$04,$10,$20          ; 783A  x -8, z 4, 16 wide, 32 high
body_box_42
        FCB    $00,$00,$10,$38          ; 783E  x +0, z 0, 16 wide, 56 high
body_box_43
        FCB    $F4,$10,$10,$28          ; 7842  x -12, z 16, 16 wide, 40 high
body_box_44
        FCB    $00,$18,$10,$20          ; 7846  x +0, z 24, 16 wide, 32 high

* Attack boxes, same format; x is in front of the object, negative = behind it.
attack_box_none
        FCB    $00,$00,$00,$00          ; 784A  no attack
attack_box_01
        FCB    $FC,$00,$14,$38          ; 784E  x -4, z 0, 20 wide, 56 high
attack_box_02
        FCB    $0C,$30,$10,$08          ; 7852  x +12, z 48, 16 wide, 8 high
attack_box_03
        FCB    $08,$10,$0C,$0C          ; 7856  x +8, z 16, 12 wide, 12 high
attack_box_04
        FCB    $08,$28,$0E,$0E          ; 785A  x +8, z 40, 14 wide, 14 high
attack_box_05
        FCB    $DC,$20,$10,$10          ; 785E  x -36, z 32, 16 wide, 16 high
attack_box_06
        FCB    $0C,$30,$0C,$0C          ; 7862  x +12, z 48, 12 wide, 12 high
attack_box_07
        FCB    $04,$00,$08,$08          ; 7866  x +4, z 0, 8 wide, 8 high
attack_box_08
        FCB    $00,$00,$08,$10          ; 786A  x +0, z 0, 8 wide, 16 high; not used by any set
attack_box_09
        FCB    $0C,$24,$0C,$10          ; 786E  x +12, z 36, 12 wide, 16 high
attack_box_10
        FCB    $EC,$20,$0C,$08          ; 7872  x -20, z 32, 12 wide, 8 high
attack_box_11
        FCB    $10,$2C,$0C,$0C          ; 7876  x +16, z 44, 12 wide, 12 high
attack_box_12
        FCB    $08,$20,$1D,$08          ; 787A  x +8, z 32, 29 wide, 8 high
attack_box_13
        FCB    $10,$18,$14,$10          ; 787E  x +16, z 24, 20 wide, 16 high
attack_box_14
        FCB    $08,$20,$04,$08          ; 7882  x +8, z 32, 4 wide, 8 high
attack_box_15
        FCB    $08,$30,$0C,$0C          ; 7886  x +8, z 48, 12 wide, 12 high
attack_box_16
        FCB    $18,$10,$0C,$10          ; 788A  x +24, z 16, 12 wide, 16 high
attack_box_17
        FCB    $0C,$20,$1C,$0C          ; 788E  x +12, z 32, 28 wide, 12 high
attack_box_18
        FCB    $14,$1C,$0C,$08          ; 7892  x +20, z 28, 12 wide, 8 high
attack_box_19
        FCB    $0C,$28,$18,$18          ; 7896  x +12, z 40, 24 wide, 24 high
attack_box_20
        FCB    $08,$20,$30,$20          ; 789A  x +8, z 32, 48 wide, 32 high
attack_box_21
        FCB    $E0,$20,$20,$10          ; 789E  x -32, z 32, 32 wide, 16 high
