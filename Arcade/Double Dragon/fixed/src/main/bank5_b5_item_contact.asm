* bank5_b5_item_contact - starts at $66F1

* Enemy X touches an item (+$34 b7, record in +$35, both set by b0:7AD3): a moving item that no enemy has thrown hits it.
enemy_item_contact
        PSHS   U                        ; 66F1 3440
        LDY    <$35,X                   ; 66F3 10ae8835  Y = item
        LDA    <$16,Y                   ; 66F7 a6a816
        BMI    b5_loc_672E              ; 66FA 2b32  item is being carried
        LDA    <$34,X                   ; 66FC a68834  +$34 of the enemy: b7 touches, b1 the item moves (states 1, 2, 6, 7; b0:7B21)
        BPL    b5_loc_672E              ; 66FF 2a2d
        LDB    <$17,Y                   ; 6701 e6a817
        CMPB   #$09                     ; 6704 c109  kind 9 = ambusher of the last mission: show a short flash (item kind 8)
        BNE    b5_loc_670B              ; 6706 2603
        JSR    spawn_item8              ; 6708 bd755d
b5_loc_670B
        BITA   #$02                     ; 670B 8502  b1 = the item is moving
        BEQ    b5_loc_672E              ; 670D 271f
        LEAS   <<-2,S                   ; 670F 327e  two bytes of locals, taken away again by item_hit
        CLR    ,S                       ; 6711 6fe4  local 0: side the item comes from
        LDA    <$17,Y                   ; 6713 a6a817
        CMPA   #$07                     ; 6716 8107  kinds 7, $0E and 5 are not handled here
        BEQ    b5_loc_672C              ; 6718 2712
        CMPA   #$0E                     ; 671A 810e
        BEQ    b5_loc_672C              ; 671C 270e
        CMPA   #$05                     ; 671E 8105
        BEQ    b5_loc_672C              ; 6720 270a
        LDA    <$34,Y                   ; 6722 a6a834  +$34 of the item: b3 thrown by an enemy, b6/b5 by player 1/2, b2 by a player, b0 flies (state 2)
        BITA   #$08                     ; 6725 8508  b3 = thrown by an enemy, does not hurt enemies
        BNE    b5_loc_672C              ; 6727 2603
        JMP    item_hit                 ; 6729 7e67f4
b5_loc_672C
        LEAS   <<2,S                    ; 672C 3262
b5_loc_672E
        PULS   U,PC                     ; 672E 35c0

* Player X touches an item (+$34 b7, record in +$35). Button 3 picks it up, button 1 kicks a heavy one away, a moving one hits the player.
* Runs on every second pass, before the state routine ($8ABA).
player_item_contact
        PSHS   U                        ; 6730 3440
        LDA    <$1B,X                   ; 6732 a6881b  state
        ANDA   #$3F                     ; 6735 843f
        CMPA   #$01                     ; 6737 8101  state 1 with reaction 8 is the death reaction
        BNE    b5_loc_6742              ; 6739 2607
        LDA    <$22,X                   ; 673B a68822  reaction 8 = dying: no contact
        CMPA   #$08                     ; 673E 8108
        BEQ    b5_loc_672E              ; 6740 27ec
b5_loc_6742
        LDA    <$34,X                   ; 6742 a68834  b7 of +$34 = touches an item
        BPL    b5_loc_672E              ; 6745 2ae7
        LDU    <$35,X                   ; 6747 ee8835  U = item
        LDB    <$16,U                   ; 674A e6c816
        BMI    b5_loc_672E              ; 674D 2bdf  item is being carried
        LDB    <$17,U                   ; 674F e6c817
        CMPB   #$09                     ; 6752 c109  ambusher: flash as above
        BNE    b5_loc_6759              ; 6754 2603
        JSR    spawn_item8              ; 6756 bd755d
b5_loc_6759
        BITA   #$02                     ; 6759 8502  b1 = the item is moving: it hits
        BNE    b5_loc_67B1              ; 675B 2654
        LDA    <$43,X                   ; 675D a68843  buttons held
        BITA   #$40                     ; 6760 8540  button b6: pick up
        BNE    b5_loc_6781              ; 6762 261d
        BITA   #$10                     ; 6764 8510  button 1: kick
        BEQ    b5_loc_672E              ; 6766 27c6
        LDY    #item_pickup_states      ; 6768 108e6881
        LDA    <$17,U                   ; 676C a6c817
        LDA    A,Y                      ; 676F a6a6  only the heavy ones, kinds 0, 3 and 4 (pick-up state $16)
        CMPA   #$16                     ; 6771 8116
        BNE    b5_loc_672E              ; 6773 26b9
        LDA    #$07                     ; 6775 8607  state 7 = attack
        STA    <$1B,X                   ; 6777 a7881b
        LDA    #$09                     ; 677A 8609  attack 9 = kick the item, $9754
        STA    <$1E,X                   ; 677C a7881e
        BRA    b5_loc_672E              ; 677F 20ad
b5_loc_6781
        LDA    <$21,X                   ; 6781 a68821  hands are not free
        BNE    b5_loc_672E              ; 6784 26a8
        LDA    <$1B,X                   ; 6786 a6881b  not while a pick-up runs
        ANDA   #$3F                     ; 6789 843f
        CMPA   #$0D                     ; 678B 810d  already picking up
        BEQ    b5_loc_672E              ; 678D 279f
        CMPA   #$16                     ; 678F 8116  already lifting
        BEQ    b5_loc_672E              ; 6791 279b
        LDY    <$35,X                   ; 6793 10ae8835  Y = item
        LDA    <$17,Y                   ; 6797 a6a817
        LDU    #item_pickup_states      ; 679A ce6881
        LDA    A,U                      ; 679D a6c6
        CMPA   #$FF                     ; 679F 81ff  kind that cannot be taken
        BEQ    b5_loc_672E              ; 67A1 278b
        STA    <$1B,X                   ; 67A3 a7881b  state $0D bends down for it, $16 lifts it; the state routine takes the item
        STY    <$41,X                   ; 67A6 10af8841  +$41 = item to take
        JMP    b5_loc_687F              ; 67AA 7e687f
b5_loc_67AD
        LEAS   <<2,S                    ; 67AD 3262
        PULS   U,PC                     ; 67AF 35c0
b5_loc_67B1
        LEAS   <<-2,S                   ; 67B1 327e  moving item
        LDA    <$1B,X                   ; 67B3 a6881b  state 7: test for the pose in which the player hurls something himself
        ANDA   #$3F                     ; 67B6 843f
        CMPA   #$07                     ; 67B8 8107
        BNE    b5_loc_67C4              ; 67BA 2608
        LDA    <<2,X                    ; 67BC a602  pose without the facing bit
        ANDA   #$7F                     ; 67BE 847f
        CMPA   #$52                     ; 67C0 8152  pose $52 of the attack state is immune
        BEQ    b5_loc_67AD              ; 67C2 27e9
b5_loc_67C4
        CLR    ,S                       ; 67C4 6fe4  local 0: side the item comes from
        LDY    <$35,X                   ; 67C6 10ae8835
        LDA    <$17,Y                   ; 67CA a6a817  kinds 7, $0E and 5 do not hurt by contact here
        CMPA   #$07                     ; 67CD 8107
        BEQ    b5_loc_67AD              ; 67CF 27dc
        CMPA   #$0E                     ; 67D1 810e
        BEQ    b5_loc_67AD              ; 67D3 27d8
        CMPA   #$05                     ; 67D5 8105  kind 5 hurts by its explosion instead (b0:7B89)
        BEQ    b5_loc_67AD              ; 67D7 27d4
        LDB    <$34,Y                   ; 67D9 e6a834  thrower bits of the item
        BITB   #$01                     ; 67DC c501  b0 = item is in its flying state 2
        BEQ    b5_loc_67AD              ; 67DE 27cd
        BITB   #$04                     ; 67E0 c504  b2 = thrown by a player
        BEQ    item_hit                 ; 67E2 2710
        LDA    <<1,X                    ; 67E4 a601  own thrower bit: type 0 gives b5, type 1 gives b6. No hit unless the other player threw it (see $6B9B)
        INCA                            ; 67E6 4c  type 0: 1 -> b5 after the rotation; type 1: 2 -> b6
        RORA                            ; 67E7 46
        RORA                            ; 67E8 46
        RORA                            ; 67E9 46
        RORA                            ; 67EA 46
        EORA   <$34,Y                   ; 67EB a8a834  result is 0 when only the bit of the other player is set: then it hits
        ANDA   #$60                     ; 67EE 8460
        LBNE   b5_loc_687D              ; 67F0 10260089

* A thrown or kicked item hits. In: Y item, X object, +$20 of X = damage (set by the contact routine b0:7B2D), 2 bytes of locals and the
* saved U on the stack: entered by a jump, returns for the caller. Out: X in state 1 (knocked) with reaction 0 or 1, energy reduced
item_hit
        LDA    <$34,Y                   ; 67F4 a6a834
        ANDA   #$B3                     ; 67F7 84b3  FIX item_score: b5 = thrown by player 2, needed at $684E
        STA    <$34,Y                   ; 67F9 a7a834
        LDD    <<4,Y                    ; 67FC ec24  side the item comes from
        SUBD   <<4,X                    ; 67FE a304
        BPL    b5_loc_6806              ; 6800 2a04
        LDA    #$80                     ; 6802 8680  local 0 = $80: from the left
        STA    ,S                       ; 6804 a7e4
b5_loc_6806
        CLR    <<1,S                    ; 6806 6f61  local 1 = reaction
        LDA    <<3,X                    ; 6808 a603  facing $80 = looks left
        EORA   ,S                       ; 680A a8e4
        BEQ    b5_loc_6810              ; 680C 2702  the object does not look at the item: 0, else 1
        INC    <<1,S                    ; 680E 6c61
b5_loc_6810
        LDA    <<$0F,X                  ; 6810 a60f  the reaction depends on item side, facing and own X speed
        EORA   ,S                       ; 6812 a8e4
        BNE    b5_loc_681C              ; 6814 2606
        LDA    <<1,S                    ; 6816 a661  own speed points away from the side of the item: change the reaction
        EORA   #$01                     ; 6818 8801
        STA    <<1,S                    ; 681A a761
b5_loc_681C
        LDA    #$01                     ; 681C 8601
        STA    <$1B,X                   ; 681E a7881b  state 1 = hit reaction
        LDA    <<1,S                    ; 6821 a661
        STA    <$22,X                   ; 6823 a78822  reaction 0 or 1
        LDA    <$1F,X                   ; 6826 a6881f  energy
        SUBA   <$20,X                   ; 6829 a08820  +$20 = damage of the hit
        BCC    b5_loc_682F              ; 682C 2401
        CLRA                            ; 682E 4f  not below 0
b5_loc_682F
        STA    <$1F,X                   ; 682F a7881f
        LDU    #item_hit_scores         ; 6832 ce6890  score code per item kind, $FF = none
        LDB    <$17,Y                   ; 6835 e6a817
        ANDB   #$3F                     ; 6838 c43f
        LDA    <<1,X                    ; 683A a601  only enemies give points
        CMPA   #$02                     ; 683C 8102  players give no score
        BCS    b5_loc_685A              ; 683E 251a
        LDA    B,U                      ; 6840 a6c5
        CMPA   #$FF                     ; 6842 81ff  kind without points
        BEQ    b5_loc_685A              ; 6844 2714
        PSHS   Y,X,B                    ; 6846 3434  meant to be the player who threw it
        LDB    <$34,Y                   ; 6848 e6a834
        LDX    #player1                 ; 684B 8e03a2  player 1
        BITB   #$20                     ; 684E c520  b5 = thrown by player 2, but $67F7 has just cleared it: always 0
        BEQ    b5_loc_6855              ; 6850 2703
        LEAX   <$5E,X                   ; 6852 30885e  never run: player 1 gets the points of player 2 as well, see analysis/bugs/b5b.md
b5_loc_6855
        JSR    far_score_add            ; 6855 bdf946  add score A to player X
        PULS   B,X,Y                    ; 6858 3534
b5_loc_685A
        CMPB   #$06                     ; 685A c106  kind 6 goes to state $11 when it hits something
        BNE    b5_loc_687D              ; 685C 261f
        LDA    #$11                     ; 685E 8611  knife: state $11 = has hit, it disappears
        STA    <$1B,Y                   ; 6860 a7a81b
        LDA    <$16,Y                   ; 6863 a6a816  never b7 here: a carried item has been sorted out at $66FA and $674D, so the rest is never run
        BPL    b5_loc_687D              ; 6866 2a15
        LDU    <$1F,Y                   ; 6868 eea81f  U = holder
        LDD    #$0000                   ; 686B cc0000
        STA    <$16,X                   ; 686E a78816  writes to the object that was hit, not to the item; the sister code $5C41 and $6B7E clears +$16 of the item
        STD    <$1F,Y                   ; 6871 eda81f  the holder forgets the item
        STD    <$41,U                   ; 6874 edc841
        STA    <$21,U                   ; 6877 a7c821
        DEC    item6_free_n             ; 687A 7a0e37  not counted as free any more
b5_loc_687D
        LEAS   <<2,S                    ; 687D 3262  drop the locals
b5_loc_687F
        PULS   U,PC                     ; 687F 35c0

* Player state that picks up item kind 0-$0E: $16 = lift with both hands (kinds 0, 3, 4), $0D = bend down (5, 6, 7, $0E), $FF = cannot be taken
item_pickup_states
        FCB    $16,$FF,$FF,$16,$16,$0D,$0D,$0D,$FF,$FF,$FF,$FF,$FF,$FF,$0D ; 6881

* Index into score_tbl for hitting an enemy with item kind 0-$11, $FF = none: $0B = 200, $0E = 500, $11 = 800 points
item_hit_scores
        FCB    $0B,$FF,$FF,$0B,$0B,$11,$0E,$FF,$FF ; 6890
        FCB    $FF,$FF,$FF,$FF,$FF,$0B,$FF,$FF,$FF ; 6899

* Object X touches an item: if it is kind $0F (bullet of the last boss) the object is knocked down (state 1, reaction 1), its energy
* falls by +$20 and the bullet is marked as used. Called for the players ($8ABD) and for the jump of enemy type 3 ($AC1D).
object_bullet_contact
        LDA    <$34,X                   ; 68A2 a68834  touches an item
        BPL    b5_loc_68CF              ; 68A5 2a28
        LDY    <$35,X                   ; 68A7 10ae8835  Y = item
        LDA    <$17,Y                   ; 68AB a6a817
        ANDA   #$7F                     ; 68AE 847f  kind
        CMPA   #$0F                     ; 68B0 810f
        BNE    b5_loc_68CF              ; 68B2 261b
        LDA    #$01                     ; 68B4 8601  a bullet of the last boss has hit: state 1 = knocked down
        STA    <$1B,X                   ; 68B6 a7881b
        LDA    #$01                     ; 68B9 8601  reaction 1
        STA    <$22,X                   ; 68BB a78822
        LDA    <$1F,X                   ; 68BE a6881f  energy minus damage; the contact routine sets the damage to the whole energy (b0:7C66)
        SUBA   <$20,X                   ; 68C1 a08820
        BCC    b5_loc_68C7              ; 68C4 2401
        CLRA                            ; 68C6 4f  not below 0
b5_loc_68C7
        STA    <$1F,X                   ; 68C7 a7881f
        LDA    #$02                     ; 68CA 8602
        STA    <$31,Y                   ; 68CC a7a831  bullet +$31 = 2: hit something
b5_loc_68CF
        RTS                             ; 68CF 39
