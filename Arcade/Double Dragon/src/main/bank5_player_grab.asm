* bank5_player_grab - starts at $55A9

* Two player game only: the walking player X takes hold of an enemy from behind, so that the other player can hit it.
* In: X = player, cur_player. Called in every frame of state 0 ($8C82). The second try, on the other player, can never succeed.
player_grab_from_behind
        PSHS   U                        ; 55A9 3440
        LDA    <player_mask             ; 55AB 9629  both players must be joined
        ANDA   #$03                     ; 55AD 8403
        CMPA   #$03                     ; 55AF 8103
        BNE    b5_loc_55D2              ; 55B1 261f
        LDU    <$3C,X                   ; 55B3 ee883c  +$3C of a player = pointer to the nearest enemy (rank 0)
        CMPU   #$045E                   ; 55B6 1183045e  enemies; below = none
        BCS    b5_loc_55C1              ; 55BA 2505
        JSR    grab_try                 ; 55BC bd55d4
        BCS    b5_loc_55D2              ; 55BF 2511  done
b5_loc_55C1
        LDU    #player1                 ; 55C1 ce03a2  now the other player: record = player1 + $5E * (1 - cur_player)
        LDA    <cur_player              ; 55C4 962a
        ANDA   #$01                     ; 55C6 8401
        EORA   #$01                     ; 55C8 8801
        LDB    #$5E                     ; 55CA c65e
        MUL                             ; 55CC 3d
        LEAU   D,U                      ; 55CD 33cb  record of the other player
        JSR    grab_try                 ; 55CF bd55d4  never succeeds: b5:55FD refuses the types 0 and 1
b5_loc_55D2
        PULS   U,PC                     ; 55D2 35c0

* X takes hold of U from behind if everything fits. In: X = holder, U = object to hold.
* Out: carry set = done: X in state 9, U in state $0A, +$2D of both = partner. Carry clear = no.
grab_try
        PSHS   U,Y                      ; 55D4 3460
        LEAS   <<-6,S                   ; 55D6 327a  ,S = scratch, ,S+2 = side of U
        LDA    <$1B,X                   ; 55D8 a6881b  own state
        ANDA   #$3F                     ; 55DB 843f
        CMPA   #$08                     ; 55DD 8108  states 0-7 have an entry
        LBCC   grab_try_no              ; 55DF 102400aa
        LDY    #grab_own_state          ; 55E3 108e5693  own state must be free for it
        LDA    A,Y                      ; 55E7 a6a6
        LBNE   grab_try_no              ; 55E9 102600a0
        LDA    ,U                       ; 55ED a6c4  victim must be active and in play
        ANDA   #$C0                     ; 55EF 84c0
        CMPA   #$C0                     ; 55F1 81c0  b7 active, b6 in play
        LBNE   grab_try_no              ; 55F3 10260096
        LDY    #grab_type_tbl           ; 55F7 108e56ef
        LDA    <<1,U                    ; 55FB a641  type to index
        CMPA   #$02                     ; 55FD 8102  players: refused
        LBCS   grab_try_no              ; 55FF 1025008a
        CMPA   #$22                     ; 5603 8122
        BCS    b5_loc_5609              ; 5605 2502
        SUBA   #$17                     ; 5607 8017  $22 -> $0B
b5_loc_5609
        SUBA   #$02                     ; 5609 8002
        LDA    A,Y                      ; 560B a6a6  0 = this type can be held
        BNE    grab_try_no              ; 560D 267e
        LDA    <$1B,U                   ; 560F a6c81b  state of U
        LDY    #grab_target_state       ; 5612 108e569b
        ANDA   #$3F                     ; 5616 843f
        CMPA   #$0A                     ; 5618 810a  only states 0-9 have an entry
        BCC    grab_try_no              ; 561A 2471
        LDA    A,Y                      ; 561C a6a6
        BNE    grab_try_no              ; 561E 266d
        LDD    <<8,U                    ; 5620 ec48  height
        CMPD   <<8,X                    ; 5622 10a308  same floor
        BNE    grab_try_no              ; 5625 2666
        LDD    <<6,U                    ; 5627 ec46  depth
        SUBD   <<6,X                    ; 5629 a306
        BPL    b5_loc_5634              ; 562B 2a07  absolute value
        STD    ,S                       ; 562D ede4
        LDD    #$0000                   ; 562F cc0000
        SUBD   ,S                       ; 5632 a3e4
b5_loc_5634
        CMPD   #$0006                   ; 5634 10830006  less than 6 pixels
        BCC    grab_try_no              ; 5638 2453
        CLR    <<2,S                    ; 563A 6f62  ,S+2 = $80 when U is on the left
        LDD    <<4,U                    ; 563C ec44  across
        SUBD   <<4,X                    ; 563E a304
        BPL    b5_loc_564D              ; 5640 2a0b  absolute value
        STD    ,S                       ; 5642 ede4
        LDA    #$80                     ; 5644 8680
        STA    <<2,S                    ; 5646 a762
        LDD    #$0000                   ; 5648 cc0000
        SUBD   ,S                       ; 564B a3e4
b5_loc_564D
        CMPD   #$0010                   ; 564D 10830010  less than 16 pixels
        BCC    grab_try_no              ; 5651 243a
        LDA    <<3,X                    ; 5653 a603  both must look the same way ...
        EORA   <<3,U                    ; 5655 a843
        BNE    grab_try_no              ; 5657 2634
        LDA    <<3,X                    ; 5659 a603  ... and U must be on the side X looks to: X stands behind its back
        EORA   <<2,S                    ; 565B a862
        BNE    grab_try_no              ; 565D 262e
        LDA    <$1B,U                   ; 565F a6c81b  state of the victim
        ANDA   #$3F                     ; 5662 843f
        CMPA   #$09                     ; 5664 8109  U itself holds somebody (the other player) from behind:
        BNE    grab_try_link            ; 5666 2611
        LDY    <$2D,U                   ; 5668 10aec82d  not reached in play, needs a grab in the back of an enemy who holds the other player: free that one
        LDA    #$00                     ; 566C 8600  state 0
        STA    <$1B,Y                   ; 566E a7a81b
        LDA    <$16,Y                   ; 5671 a6a816  its hold bits b1, b2 off
        ANDA   #$F9                     ; 5674 84f9
        STA    <$16,Y                   ; 5676 a7a816
grab_try_link
        LDA    #$09                     ; 5679 8609  X: state 9 = holds from behind
        STA    <$1B,X                   ; 567B a7881b
        LDA    #$0A                     ; 567E 860a  U: state $0A = held
        STA    <$1B,U                   ; 5680 a7c81b
        STX    <$2D,U                   ; 5683 afc82d  partners point to each other
        STU    <$2D,X                   ; 5686 ef882d
        ORCC   #$01                     ; 5689 1a01  carry set = got it
        BRA    b5_loc_568F              ; 568B 2002
grab_try_no
        ANDCC  #$FE                     ; 568D 1cfe  carry clear
b5_loc_568F
        LEAS   <<6,S                    ; 568F 3266
        PULS   Y,U,PC                   ; 5691 35e0

* By own state 0-7: 0 = may grab. Standing (0) and attacking (7).
grab_own_state
        FCB    $00,$FF,$FF,$FF,$FF,$FF,$FF,$00 ; 5693

* By state of the victim 0-9: 0 = can be grabbed. Idle, hit, stunned, holding from behind (0, 2, 3, 9).
grab_target_state
        FCB    $00,$FF,$00,$00,$FF,$FF,$FF,$FF,$FF,$00 ; 569B

* Player X hits a stunned enemy right in front of him: attack 0 becomes attack 7, the finishing blow (poses $2C-$2E).
* In: X = player, cur_player. Called at the start of the attacks at $9427, $98DF and $99AE.
player_finish_stunned
        PSHS   U                        ; 56A5 3440
        LDA    ,X                       ; 56A7 a684  player must be active and in play
        ANDA   #$C0                     ; 56A9 84c0
        CMPA   #$C0                     ; 56AB 81c0
        BNE    b5_loc_56ED              ; 56AD 263e
        LDY    <$3C,X                   ; 56AF 10ae883c  +$3C = nearest enemy
        CMPY   #$045E                   ; 56B3 108c045e  enemies; below = none
        BCS    b5_loc_56ED              ; 56B7 2534
        LDA    <$1B,Y                   ; 56B9 a6a81b  state of the enemy
        ANDA   #$3F                     ; 56BC 843f
        CMPA   #$03                     ; 56BE 8103  state 3 = stunned
        BNE    b5_loc_56ED              ; 56C0 262b
        LDA    <cur_player              ; 56C2 962a  distance pair of this player: +$3A or +$3C of the enemy
        LSLA                            ; 56C4 48
        TFR    Y,U                      ; 56C5 1f23
        LEAU   <$3A,U                   ; 56C7 33c83a  x distance to this player
        LDA    A,U                      ; 56CA a6c6  distance across; depth is not tested
        CMPA   #$20                     ; 56CC 8120  32: made useless by the next test
        BCC    b5_loc_56ED              ; 56CE 241d
        CMPA   #$08                     ; 56D0 8108  less than 8 pixels
        BCC    b5_loc_56ED              ; 56D2 2419
        LDA    <$1E,X                   ; 56D4 a6881e  only from attack 0
        CMPA   #$00                     ; 56D7 8100
        BNE    b5_loc_56ED              ; 56D9 2612
        LDA    #$07                     ; 56DB 8607  state 7 without b7: starts anew
        STA    <$1B,X                   ; 56DD a7881b
        LDA    #$07                     ; 56E0 8607  attack 7, planned and running
        STA    <$1C,X                   ; 56E2 a7881c
        STA    <$1E,X                   ; 56E5 a7881e
        LDA    #$00                     ; 56E8 8600  attacks in a row start again
        STA    <$1D,X                   ; 56EA a7881d
b5_loc_56ED
        PULS   U,PC                     ; 56ED 35c0

* By enemy type - 2: 0 = can be held from behind (3, 8, 9, $22, $23), $FF = cannot (2, 4-7, $0A). The table stands here twice, the second copy is never read.
grab_type_tbl
        FCB    $FF,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 56EF
        FCB    $00,$00,$FF,$FF,$FF,$FF,$00,$00,$FF,$00,$00 ; 56FA
