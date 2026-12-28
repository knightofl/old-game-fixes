* bank5_b5_enemy_ranking - starts at $6ED3

* Enter enemy X into one of the two distance lists of player 1. In: +$3A/+$3B = distance across and in depth ($FF at most), enemy_index.
* Pairs (distance, enemy number): nearer than $40 across -> at $0081 with the squared distance / 256, else at $0094 with the distance across.
* Every second pass, from b1:5734 or rank_add_nearer. Changes D, Y.
rank_add_p1
        LDA    <$3A,X                   ; 6ED3 a6883a
        CMPA   #$40                     ; 6ED6 8140  64 pixels across
        BCC    b5_loc_6F01              ; 6ED8 2427  nearer than $40: list of the squared distance (high byte), at $0081
        TFR    A,B                      ; 6EDA 1f89
        MUL                             ; 6EDC 3d  dx * dx
        PSHS   B,A                      ; 6EDD 3406
        LDA    <$3B,X                   ; 6EDF a6883b
        TFR    A,B                      ; 6EE2 1f89
        MUL                             ; 6EE4 3d  dy * dy
        ADDD   ,S                       ; 6EE5 e3e4  can exceed $FFFF when dy is above $F7: the carry is lost and the enemy counts as very near
        PSHS   A                        ; 6EE7 3402  high byte = squared distance / 256
        LDY    #$0081                   ; 6EE9 108e0081  near list of player 1
        LDA    <near_p1_n               ; 6EED 9680  entries so far
        LDB    #$02                     ; 6EEF c602  2 bytes per entry
        MUL                             ; 6EF1 3d
        LEAY   D,Y                      ; 6EF2 31ab
        PULS   A                        ; 6EF4 3502
        STA    ,Y+                      ; 6EF6 a7a0  distance code
        LDA    enemy_index              ; 6EF8 b609f0
        STA    ,Y                       ; 6EFB a7a4  number of the enemy
        INC    <near_p1_n               ; 6EFD 0c80
        PULS   A,B,PC                   ; 6EFF 3586  drops the saved dx * dx
b5_loc_6F01
        PSHS   A                        ; 6F01 3402  far list: plain distance across
        LDY    #$0094                   ; 6F03 108e0094
        LDA    <far_p1_n                ; 6F07 9693  entries so far
        LDB    #$02                     ; 6F09 c602
        MUL                             ; 6F0B 3d
        LEAY   D,Y                      ; 6F0C 31ab
        PULS   A                        ; 6F0E 3502
        STA    ,Y+                      ; 6F10 a7a0  distance
        LDA    enemy_index              ; 6F12 b609f0
        STA    ,Y                       ; 6F15 a7a4  number of the enemy
        INC    <far_p1_n                ; 6F17 0c93
        RTS                             ; 6F19 39

* The same for player 2 with +$3C/+$3D, near list at $00A7, far list at $00BA
rank_add_p2
        LDA    <$3C,X                   ; 6F1A a6883c
        CMPA   #$40                     ; 6F1D 8140  64 pixels across
        BCC    b5_loc_6F48              ; 6F1F 2427
        TFR    A,B                      ; 6F21 1f89
        MUL                             ; 6F23 3d  dx * dx
        PSHS   B,A                      ; 6F24 3406
        LDA    <$3D,X                   ; 6F26 a6883d
        TFR    A,B                      ; 6F29 1f89
        MUL                             ; 6F2B 3d  dy * dy
        ADDD   ,S                       ; 6F2C e3e4  the carry is lost here too
        PSHS   A                        ; 6F2E 3402  squared distance / 256
        LDY    #$00A7                   ; 6F30 108e00a7  near list of player 2
        LDA    <near_p2_n               ; 6F34 96a6  entries so far
        LDB    #$02                     ; 6F36 c602
        MUL                             ; 6F38 3d
        LEAY   D,Y                      ; 6F39 31ab
        PULS   A                        ; 6F3B 3502
        STA    ,Y+                      ; 6F3D a7a0  distance code
        LDA    enemy_index              ; 6F3F b609f0
        STA    ,Y                       ; 6F42 a7a4  number of the enemy
        INC    <near_p2_n               ; 6F44 0ca6
        PULS   A,B,PC                   ; 6F46 3586
b5_loc_6F48
        PSHS   A                        ; 6F48 3402  far list
        LDY    #$00BA                   ; 6F4A 108e00ba
        LDA    <far_p2_n                ; 6F4E 96b9  entries so far
        LDB    #$02                     ; 6F50 c602
        MUL                             ; 6F52 3d
        LEAY   D,Y                      ; 6F53 31ab
        PULS   A                        ; 6F55 3502
        STA    ,Y+                      ; 6F57 a7a0  distance across
        LDA    enemy_index              ; 6F59 b609f0
        STA    ,Y                       ; 6F5C a7a4  number of the enemy
        INC    <far_p2_n                ; 6F5E 0cb9
        RTS                             ; 6F60 39

* Two players: enter enemy X into the lists of the player who is nearer across; if equal the one nearer in depth, if that is equal too player 2.
rank_add_nearer
        LDA    <$3A,X                   ; 6F61 a6883a
        CMPA   <$3C,X                   ; 6F64 a1883c  distance across to player 1 and 2
        BEQ    b5_loc_6F71              ; 6F67 2708
        LBCS   rank_add_p1              ; 6F69 1025ff66
        LBCC   rank_add_p2              ; 6F6D 1024ffa9  always when it is not less
b5_loc_6F71
        LDA    <$3B,X                   ; 6F71 a6883b
        CMPA   <$3D,X                   ; 6F74 a1883d  equal: distance in depth
        LBCS   rank_add_p1              ; 6F77 1025ff58
        LBCC   rank_add_p2              ; 6F7B 1024ff9b  always: the two branches cover all cases, nothing runs into rank_sort_all

* Sort the four distance lists, nearest first. Every 32 passes ($B9BF), just before the ranks are given out.
rank_sort_all
        LDY    #$0081                   ; 6F7F 108e0081  near list of player 1
        LDA    <near_p1_n               ; 6F83 9680
        CLRB                            ; 6F85 5f  B = 0: player 1 decides equal distances
        JSR    rank_sort                ; 6F86 bd6faa
        LDY    #$0094                   ; 6F89 108e0094  far list of player 1
        LDA    <far_p1_n                ; 6F8D 9693
        CLRB                            ; 6F8F 5f
        JSR    rank_sort                ; 6F90 bd6faa
        LDY    #$00A7                   ; 6F93 108e00a7  near list of player 2
        LDA    <near_p2_n               ; 6F97 96a6
        LDB    #$01                     ; 6F99 c601  B = 1: player 2 decides
        JSR    rank_sort                ; 6F9B bd6faa
        LDY    #$00BA                   ; 6F9E 108e00ba  far list of player 2
        LDA    <far_p2_n                ; 6FA2 96b9
        LDB    #$01                     ; 6FA4 c601
        JSR    rank_sort                ; 6FA6 bd6faa
        RTS                             ; 6FA9 39

* Bubble sort of A pairs (distance, enemy number) at Y, smallest distance first. Equal distances: the smaller distance in depth goes first,
* +$3B (B = 0) or +$3D (B = 1). X, Y, U kept. Uses tmp0 = entries, tmp1/2 = list, tmp3 = pairs compared, tmp4 = swaps, tmp5 = player.
rank_sort
        PSHS   U,Y,X                    ; 6FAA 3470
        TSTA                            ; 6FAC 4d
        BEQ    b5_loc_700F              ; 6FAD 2760  empty list
        STA    <tmp0                    ; 6FAF 9700  entries
        STB    <tmp5                    ; 6FB1 d705  player
        STY    <tmp1                    ; 6FB3 109f01
b5_loc_6FB6
        LDX    <tmp1                    ; 6FB6 9e01  one pass: X = entry, Y = next entry
        LEAY   <<2,X                    ; 6FB8 3102
        CLR    <tmp3                    ; 6FBA 0f03  no entry done, no swap
        CLR    <tmp4                    ; 6FBC 0f04
b5_loc_6FBE
        LDA    <tmp3                    ; 6FBE 9603
        INCA                            ; 6FC0 4c
        CMPA   <tmp0                    ; 6FC1 9100
        BCC    b5_loc_700B              ; 6FC3 2446  last pair done
        INC    <tmp3                    ; 6FC5 0c03
        LDA    ,Y++                     ; 6FC7 a6a1  distance of the next entry
        CMPA   ,X++                     ; 6FC9 a181
        BCS    b5_loc_6FFB              ; 6FCB 252e  smaller: swap
        BNE    b5_loc_7009              ; 6FCD 263a  larger: right order
        LDA    <<-1,Y                   ; 6FCF a63f  equal: number of the next enemy
        STA    <tmp15                   ; 6FD1 970f
        JSR    enemy_ptr_from_index     ; 6FD3 bd71f3
        LDU    <ptr_0e                  ; 6FD6 de0e  U = its record
        LDB    <$3B,U                   ; 6FD8 e6c83b  its depth distance to player 1
        TST    <tmp5                    ; 6FDB 0d05
        BEQ    b5_loc_6FE2              ; 6FDD 2703
        LDB    <$3D,U                   ; 6FDF e6c83d  or to player 2
b5_loc_6FE2
        LDA    <<-1,X                   ; 6FE2 a61f  number of the first enemy
        STA    <tmp15                   ; 6FE4 970f
        JSR    enemy_ptr_from_index     ; 6FE6 bd71f3
        LDU    <ptr_0e                  ; 6FE9 de0e  U = its record
        TST    <tmp5                    ; 6FEB 0d05
        BEQ    b5_loc_6FF6              ; 6FED 2707
        CMPB   <$3D,U                   ; 6FEF e1c83d  next one not nearer in depth: right order
        BCC    b5_loc_7009              ; 6FF2 2415
        BCS    b5_loc_6FFB              ; 6FF4 2505
b5_loc_6FF6
        CMPB   <$3B,U                   ; 6FF6 e1c83b  the same for player 1
        BCC    b5_loc_7009              ; 6FF9 240e
b5_loc_6FFB
        LDD    <<-2,X                   ; 6FFB ec1e  swap
        PSHS   B,A                      ; 6FFD 3406
        LDD    <<-2,Y                   ; 6FFF ec3e
        STD    <<-2,X                   ; 7001 ed1e
        PULS   A,B                      ; 7003 3506
        STD    <<-2,Y                   ; 7005 ed3e
        INC    <tmp4                    ; 7007 0c04  count the swap
b5_loc_7009
        BRA    b5_loc_6FBE              ; 7009 20b3
b5_loc_700B
        LDA    <tmp4                    ; 700B 9604  until a pass has no swap
        BNE    b5_loc_6FB6              ; 700D 26a7  until a pass has no swap
b5_loc_700F
        PULS   X,Y,U,PC                 ; 700F 35f0

* Give the enemy at list entry Y its rank (tmp0) and make player 1 its target. +$39: b3-0 rank, 0 = nearest; b7 = rank already used: only
* a rank written without b7 makes the enemy choose its AI mode again ($BAB2). The enemies of rank 0-2 are noted in the player record.
* In: Y -> enemy number of the pair, tmp0 = next rank, tmp1 = entries done. Out: Y -> next pair, tmp0 + 1 (not for enemies that sit out),
* tmp1 + 1. Every 32 passes from rank_p1. Changes X, D.
rank_assign_p1
        LDA    ,Y++                     ; 7011 a6a1  number of the enemy; Y goes on by one pair
        STA    <tmp15                   ; 7013 970f
        JSR    enemy_ptr_from_index     ; 7015 bd71f3
        LDX    <ptr_0e                  ; 7018 9e0e  X = record of the enemy
        LDA    <$14,X                   ; 701A a68814
        ANDA   #$BF                     ; 701D 84bf  target = player 1
        STA    <$14,X                   ; 701F a78814
        LDA    <$39,X                   ; 7022 a68839  old rank without b7
        ANDA   #$7F                     ; 7025 847f
        CMPA   <tmp0                    ; 7027 9100
        BEQ    b5_loc_704F              ; 7029 2724  unchanged: b7 stays set, no new decision
        LDB    <$17,X                   ; 702B e68817  b7 of +$17 = boss: always rank 0
        BPL    b5_loc_7038              ; 702E 2a08
        TSTA                            ; 7030 4d  boss with rank 0
        BEQ    b5_loc_7087              ; 7031 2754  has it already
        CLR    <$39,X                   ; 7033 6f8839  back to rank 0 with b7 clear: decide again; not seen, a boss starts with rank 0 and is never given another
        BRA    b5_loc_7087              ; 7036 204f
b5_loc_7038
        LDA    <$38,X                   ; 7038 a68838  AI mode
        ANDA   #$7F                     ; 703B 847f
        CMPA   #$06                     ; 703D 8106  AI mode 6 and state 5 keep their old rank
        BEQ    b5_loc_704F              ; 703F 270e
        LDA    <$1B,X                   ; 7041 a6881b  state 5 = lies on the floor
        ANDA   #$3F                     ; 7044 843f
        CMPA   #$05                     ; 7046 8105
        BEQ    b5_loc_704F              ; 7048 2705
        LDA    <tmp0                    ; 704A 9600  new rank
        STA    <$39,X                   ; 704C a78839  b7 clear: decide again
b5_loc_704F
        LDD    <<8,X                    ; 704F ec08  height of the enemy
        CMPD   p1_z                     ; 7051 10b303aa  height of player 1
        BEQ    b5_loc_705E              ; 7055 2707  same level
        LDA    #$80                     ; 7057 8680  on another level: rank 0 with b7 set, that is no new decision; it does not use up a rank
        STA    <$39,X                   ; 7059 a78839
        BRA    b5_loc_7087              ; 705C 2029
b5_loc_705E
        LDA    <$39,X                   ; 705E a68839  rank without b7
        ANDA   #$7F                     ; 7061 847f
        BNE    b5_loc_7068              ; 7063 2603
        STX    p1_nearest_enemy         ; 7065 bf03de  +$3C of the player = nearest enemy, used for the grab from behind (b5:55B3)
b5_loc_7068
        CMPA   #$03                     ; 7068 8103  the first three ranks are kept in the player record
        BCC    b5_loc_7073              ; 706A 2407
        LDX    #p1_near_enemies         ; 706C 8e03f6  list of the ranks 0-2 at +$54
        LDB    <<-2,Y                   ; 706F e63e  Y stands behind the pair: number of the enemy
        STB    A,X                      ; 7071 e786
b5_loc_7073
        LDA    <$38,X                   ; 7073 a68838  circling enemies (AI mode 6) do not use up a rank
        ANDA   #$7F                     ; 7076 847f
        CMPA   #$06                     ; 7078 8106
        BEQ    b5_loc_7087              ; 707A 270b
        LDA    <$1B,X                   ; 707C a6881b  neither do those on the floor
        ANDA   #$3F                     ; 707F 843f
        CMPA   #$05                     ; 7081 8105
        BEQ    b5_loc_7087              ; 7083 2702
        INC    <tmp0                    ; 7085 0c00  next rank
b5_loc_7087
        INC    <tmp1                    ; 7087 0c01  next entry
        RTS                             ; 7089 39

* The same for player 2: target bit set, height and lists of player 2. Not reached in the recorded play: only when player 2 is alone in the game
* (rank_p2 at b1:584F); with both players rank_assign_both does the work.
rank_assign_p2
        LDA    ,Y++                     ; 708A a6a1  number of the enemy
        STA    <tmp15                   ; 708C 970f
        JSR    enemy_ptr_from_index     ; 708E bd71f3
        LDX    <ptr_0e                  ; 7091 9e0e  X = record of the enemy
        LDA    <$14,X                   ; 7093 a68814
        ORA    #$40                     ; 7096 8a40  target = player 2
        STA    <$14,X                   ; 7098 a78814
        LDA    <$39,X                   ; 709B a68839  old rank
        ANDA   #$7F                     ; 709E 847f
        CMPA   <tmp0                    ; 70A0 9100
        BEQ    b5_loc_70C8              ; 70A2 2724  unchanged: no new decision
        LDB    <$17,X                   ; 70A4 e68817  b7 of +$17 = boss
        BPL    b5_loc_70B1              ; 70A7 2a08
        TSTA                            ; 70A9 4d
        BEQ    b5_loc_7100              ; 70AA 2754  has rank 0 already
        CLR    <$39,X                   ; 70AC 6f8839  boss: back to rank 0, decide again
        BRA    b5_loc_7100              ; 70AF 204f
b5_loc_70B1
        LDA    <$38,X                   ; 70B1 a68838  AI mode 6 keeps the old rank
        ANDA   #$7F                     ; 70B4 847f
        CMPA   #$06                     ; 70B6 8106
        BEQ    b5_loc_70C8              ; 70B8 270e
        LDA    <$1B,X                   ; 70BA a6881b  state 5 = lies on the floor, keeps it too
        ANDA   #$3F                     ; 70BD 843f
        CMPA   #$05                     ; 70BF 8105
        BEQ    b5_loc_70C8              ; 70C1 2705
        LDA    <tmp0                    ; 70C3 9600  new rank
        STA    <$39,X                   ; 70C5 a78839  decide again
b5_loc_70C8
        LDD    <<8,X                    ; 70C8 ec08
        CMPD   player2+$08              ; 70CA 10b30408  height of player 2
        BEQ    b5_loc_70D7              ; 70CE 2707
        LDA    #$80                     ; 70D0 8680  other level: rank 0, no new decision
        STA    <$39,X                   ; 70D2 a78839
        BRA    b5_loc_7100              ; 70D5 2029
b5_loc_70D7
        LDA    <$39,X                   ; 70D7 a68839  rank without b7
        ANDA   #$7F                     ; 70DA 847f
        BNE    b5_loc_70E1              ; 70DC 2603
        STX    p2_nearest_enemy         ; 70DE bf043c  nearest enemy of player 2
b5_loc_70E1
        CMPA   #$03                     ; 70E1 8103  ranks 0-2 are kept in the player record
        BCC    b5_loc_70EC              ; 70E3 2407
        LDX    #p2_near_enemies         ; 70E5 8e0454
        LDB    <<-2,Y                   ; 70E8 e63e  number of the enemy
        STB    A,X                      ; 70EA e786
b5_loc_70EC
        LDA    <$38,X                   ; 70EC a68838  circling: no rank used up
        ANDA   #$7F                     ; 70EF 847f
        CMPA   #$06                     ; 70F1 8106
        BEQ    b5_loc_7100              ; 70F3 270b
        LDA    <$1B,X                   ; 70F5 a6881b  on the floor: no rank used up
        ANDA   #$3F                     ; 70F8 843f
        CMPA   #$05                     ; 70FA 8105
        BEQ    b5_loc_7100              ; 70FC 2702
        INC    <tmp0                    ; 70FE 0c00  next rank
b5_loc_7100
        INC    <tmp1                    ; 7100 0c01  next entry
        RTS                             ; 7102 39

* The same for two players and a merged list (near_merged, far_merged), in which the entries of the players alternate. The caller (b1:5917)
* toggles tmp4 = player after each entry, also where one list was longer: then an enemy may get the farther player as target.
* In: Y -> enemy number of the pair, tmp0 / tmp1 = next rank for player 1 / 2, tmp5 = entries done. Out: these advanced. Changes X, D.
rank_assign_both
        LDA    ,Y++                     ; 7103 a6a1  number of the enemy
        STA    <tmp15                   ; 7105 970f
        JSR    enemy_ptr_from_index     ; 7107 bd71f3
        LDX    <ptr_0e                  ; 710A 9e0e  X = record of the enemy
        LDA    <tmp4                    ; 710C 9604
        BNE    b5_loc_7183              ; 710E 2673  1 = give it to player 2
        LDA    <$14,X                   ; 7110 a68814  b6 of +$14 clear: target = player 1
        ANDA   #$BF                     ; 7113 84bf
        STA    <$14,X                   ; 7115 a78814
        LDA    <$39,X                   ; 7118 a68839  old rank
        ANDA   #$7F                     ; 711B 847f
        CMPA   <tmp0                    ; 711D 9100
        BEQ    b5_loc_7148              ; 711F 2727  unchanged: no new decision
        LDB    <$17,X                   ; 7121 e68817  b7 of +$17 = boss
        BPL    b5_loc_7131              ; 7124 2a0b
        TSTA                            ; 7126 4d
        LBEQ   b5_loc_71F0              ; 7127 102700c5  has rank 0 already
        CLR    <$39,X                   ; 712B 6f8839  boss: back to rank 0, decide again (not seen)
        JMP    b5_loc_71F0              ; 712E 7e71f0
b5_loc_7131
        LDA    <$38,X                   ; 7131 a68838  AI mode 6 keeps the old rank
        ANDA   #$7F                     ; 7134 847f
        CMPA   #$06                     ; 7136 8106
        BEQ    b5_loc_7148              ; 7138 270e
        LDA    <$1B,X                   ; 713A a6881b  state 5 = lies on the floor, keeps it too
        ANDA   #$3F                     ; 713D 843f
        CMPA   #$05                     ; 713F 8105
        BEQ    b5_loc_7148              ; 7141 2705
        LDA    <tmp0                    ; 7143 9600  new rank for player 1
        STA    <$39,X                   ; 7145 a78839  decide again
b5_loc_7148
        LDD    <<8,X                    ; 7148 ec08
        CMPD   p1_z                     ; 714A 10b303aa  height of player 1
        BEQ    b5_loc_7158              ; 714E 2708
        LDA    #$80                     ; 7150 8680  other level: rank 0, no new decision
        STA    <$39,X                   ; 7152 a78839
        JMP    b5_loc_71F0              ; 7155 7e71f0
b5_loc_7158
        LDA    <$39,X                   ; 7158 a68839  rank without b7
        ANDA   #$7F                     ; 715B 847f
        BNE    b5_loc_7162              ; 715D 2603
        STX    p1_nearest_enemy         ; 715F bf03de  nearest enemy of player 1
b5_loc_7162
        CMPA   #$03                     ; 7162 8103  ranks 0-2 are kept in the player record
        BCC    b5_loc_716D              ; 7164 2407
        LDX    #p1_near_enemies         ; 7166 8e03f6
        LDB    <<-2,Y                   ; 7169 e63e  number of the enemy
        STB    A,X                      ; 716B e786
b5_loc_716D
        LDA    <$38,X                   ; 716D a68838  circling: no rank used up
        ANDA   #$7F                     ; 7170 847f
        CMPA   #$06                     ; 7172 8106
        BEQ    b5_loc_71F0              ; 7174 277a
        LDA    <$1B,X                   ; 7176 a6881b  on the floor: no rank used up
        ANDA   #$3F                     ; 7179 843f
        CMPA   #$05                     ; 717B 8105
        BEQ    b5_loc_71F0              ; 717D 2771
        INC    <tmp0                    ; 717F 0c00  next rank of player 1
        BRA    b5_loc_71F0              ; 7181 206d
b5_loc_7183
        LDA    <$14,X                   ; 7183 a68814  b6 of +$14 set: target = player 2
        ORA    #$40                     ; 7186 8a40
        STA    <$14,X                   ; 7188 a78814
        LDA    <$39,X                   ; 718B a68839  old rank
        ANDA   #$7F                     ; 718E 847f
        CMPA   <tmp1                    ; 7190 9101
        BEQ    b5_loc_71B8              ; 7192 2724  unchanged: no new decision
        LDB    <$17,X                   ; 7194 e68817  b7 of +$17 = boss
        BPL    b5_loc_71A1              ; 7197 2a08
        TSTA                            ; 7199 4d
        BEQ    b5_loc_71F0              ; 719A 2754  has rank 0 already
        CLR    <$39,X                   ; 719C 6f8839  boss: back to rank 0, decide again (not seen)
        BRA    b5_loc_71F0              ; 719F 204f
b5_loc_71A1
        LDA    <$38,X                   ; 71A1 a68838  AI mode 6 keeps the old rank
        ANDA   #$7F                     ; 71A4 847f
        CMPA   #$06                     ; 71A6 8106
        BEQ    b5_loc_71B8              ; 71A8 270e
        LDA    <$1B,X                   ; 71AA a6881b  state 5 keeps it too
        ANDA   #$3F                     ; 71AD 843f
        CMPA   #$05                     ; 71AF 8105
        BEQ    b5_loc_71B8              ; 71B1 2705
        LDA    <tmp1                    ; 71B3 9601  new rank for player 2
        STA    <$39,X                   ; 71B5 a78839  decide again
b5_loc_71B8
        LDD    <<8,X                    ; 71B8 ec08
        CMPD   player2+$08              ; 71BA 10b30408  height of player 2
        BEQ    b5_loc_71C7              ; 71BE 2707
        LDA    #$80                     ; 71C0 8680  other level: rank 0, no new decision
        STA    <$39,X                   ; 71C2 a78839
        BRA    b5_loc_71F0              ; 71C5 2029
b5_loc_71C7
        LDA    <$39,X                   ; 71C7 a68839  rank without b7
        ANDA   #$7F                     ; 71CA 847f
        BNE    b5_loc_71D1              ; 71CC 2603
        STX    p2_nearest_enemy         ; 71CE bf043c  nearest enemy of player 2
b5_loc_71D1
        CMPA   #$03                     ; 71D1 8103  ranks 0-2 are kept in the player record
        BCC    b5_loc_71DC              ; 71D3 2407
        LDX    #p2_near_enemies         ; 71D5 8e0454
        LDB    <<-2,Y                   ; 71D8 e63e  number of the enemy
        STB    A,X                      ; 71DA e786
b5_loc_71DC
        LDA    <$38,X                   ; 71DC a68838  circling: no rank used up
        ANDA   #$7F                     ; 71DF 847f
        CMPA   #$06                     ; 71E1 8106
        BEQ    b5_loc_71F0              ; 71E3 270b
        LDA    <$1B,X                   ; 71E5 a6881b  on the floor: no rank used up
        ANDA   #$3F                     ; 71E8 843f
        CMPA   #$05                     ; 71EA 8105
        BEQ    b5_loc_71F0              ; 71EC 2702
        INC    <tmp1                    ; 71EE 0c01  next rank of player 2
b5_loc_71F0
        INC    <tmp5                    ; 71F0 0c05  next entry
        RTS                             ; 71F2 39

* ptr_0e = enemies + $55 * tmp15. ptr_0e is $0E/$0F, so the number in tmp15 is overwritten. All registers kept but CC. Twin of b1:5941.
enemy_ptr_from_index
        PSHS   Y,X,B,A                  ; 71F3 3436
        LDX    #enemies                 ; 71F5 8e045e
        LDA    <tmp15                   ; 71F8 960f  number of the enemy, 0-8
        LDB    #$55                     ; 71FA c655  size of an enemy record
        MUL                             ; 71FC 3d
        LEAX   D,X                      ; 71FD 308b
        STX    <ptr_0e                  ; 71FF 9f0e  result
        PULS   A,B,X,Y,PC               ; 7201 35b6
