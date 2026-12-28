* bank1_bank1_reactions - starts at $420B

* State 1 (knocked down) with reaction +$22 = 8: death on the spot. In: X player or enemy. Called once per pass from $A8B4.
* Waits until the object is on the ground, shows 4 poses for 8 calls each, then takes it out of play and notes the lost life.
react8_death
        PSHS   U,Y,X,B,A                ; 420B 3476
        LDY    #react8_poses            ; 420D 108e42cd
        LDA    <$1B,X                   ; 4211 a6881b  b7 of the state set: poses are running
        BMI    b1_loc_4247              ; 4214 2b31
        LDA    <$15,X                   ; 4216 a68815
        BITA   #$40                     ; 4219 8540  b6 = in the air: wait
        LBNE   b1_loc_4277              ; 421B 10260058
        JSR    far_state_begin          ; 421F bdfe64  clears step +$18 and timer +$19, sets b7 of the state
        LDA    ,Y                       ; 4222 a6a4  first pose, facing in b7
        ORA    <<3,X                    ; 4224 aa03
        STA    <<2,X                    ; 4226 a702
        LDA    #$08                     ; 4228 8608  8 calls per pose
        STA    <$19,X                   ; 422A a78819
        LDA    <$21,X                   ; 422D a68821  item code: drop what is carried
        BEQ    b1_loc_423A              ; 4230 2708
        JSR    drop_held_item           ; 4232 bd5c32  not reached: whoever gets here has dropped the item when he was knocked down before
        LDA    #$01                     ; 4235 8601  Y = the item: state 1
        STA    <$1B,Y                   ; 4237 a7a81b
b1_loc_423A
        LDA    <$16,X                   ; 423A a68816
        ANDA   #$F9                     ; 423D 84f9  no longer drawn as part of a pair
        STA    <$16,X                   ; 423F a78816
        LDA    #$97                     ; 4242 8697  sound $97
        JSR    b1_sound_play            ; 4244 bd6477
b1_loc_4247
        DEC    <$19,X                   ; 4247 6a8819
        BNE    b1_loc_4261              ; 424A 2615  pose goes on
        INC    <$18,X                   ; 424C 6c8818
        LDA    <$18,X                   ; 424F a68818
        CMPA   #$04                     ; 4252 8104
        BCC    b1_loc_4263              ; 4254 240d  all four poses shown
        LDB    A,Y                      ; 4256 e6a6  next pose
        ORB    <<3,X                    ; 4258 ea03  facing in b7
        STB    <<2,X                    ; 425A e702
        LDB    #$08                     ; 425C c608
        STB    <$19,X                   ; 425E e78819  8 calls for this one too
b1_loc_4261
        BRA    b1_loc_4277              ; 4261 2014
b1_loc_4263
        CLR    ,X                       ; 4263 6f84  not active any more
        LDA    <$4C,X                   ; 4265 a6884c  +$4C is the status of a player; this reaction is only given to players (9D1C, b5:6E45), an enemy has no such byte
        ORA    #$80                     ; 4268 8a80  +$4C b7 = life lost, b5 = that was the last one
        TST    <$48,X                   ; 426A 6d8848  lives left
        BNE    b1_loc_4271              ; 426D 2602
        ORA    #$20                     ; 426F 8a20  b5: the player is out of the game, enters his name
b1_loc_4271
        STA    <$4C,X                   ; 4271 a7884c
        JSR    final_duel_check         ; 4274 bd4279
b1_loc_4277
        PULS   A,B,X,Y,U,PC             ; 4277 35f6

* The last fight, player against player. In: X = the player who has just died or left. Only in mission 3 behind section 0 with time left.
* If the other one is alive and not falling he wins the game. Out: carry set = decided; cur_player = index of X.
final_duel_check
        PSHS   Y,X                      ; 4279 3430
        LDA    <mission                 ; 427B 9636
        CMPA   #$03                     ; 427D 8103  mission 3 = the last one
        BNE    b1_loc_42C9              ; 427F 2648
        TST    <section                 ; 4281 0d37
        BEQ    b1_loc_42C9              ; 4283 2744  section 0: both players still fight the gang
        CLR    <cur_player              ; 4285 0f2a  reached only after both players have beaten the last boss together ($B0A8)
        LDD    clock_hi                 ; 4287 fc0e5d
        BEQ    b1_loc_42C9              ; 428A 273d  time is over: no duel
        CMPX   #$03A2                   ; 428C 8c03a2  time left
        BEQ    b1_loc_4298              ; 428F 2707  X was player 1: the other one is player 2
        INC    <cur_player              ; 4291 0c2a
        LDX    #player1                 ; 4293 8e03a2  X was player 2: the other one is player 1
        BRA    b1_loc_429B              ; 4296 2003
b1_loc_4298
        LEAX   <$5E,X                   ; 4298 30885e  X = the other player from here on
b1_loc_429B
        TST    <$4C,X                   ; 429B 6d884c
        BMI    b1_loc_42C9              ; 429E 2b29  he has lost a life as well
        LDA    <$1B,X                   ; 42A0 a6881b  the winner must not be in one of the states that end in death
        ANDA   #$3F                     ; 42A3 843f
        CMPA   #$0B                     ; 42A5 810b  state $0B (fall) or a death in progress (state 1, reaction 8): not a winner
        BEQ    b1_loc_42C9              ; 42A7 2720
        CMPA   #$01                     ; 42A9 8101
        BNE    b1_loc_42B4              ; 42AB 2607
        LDA    <$22,X                   ; 42AD a68822  reaction
        CMPA   #$08                     ; 42B0 8108
        BEQ    b1_loc_42C9              ; 42B2 2715
b1_loc_42B4
        LDA    <$4C,X                   ; 42B4 a6884c  won (seen only with the death forced): b6 = stage finished, b5 = asks for the name entry
        ORA    #$60                     ; 42B7 8a60  +$4C b6 and b5 of the other player set
        STA    <$4C,X                   ; 42B9 a7884c
        LDA    <cur_player              ; 42BC 962a  index 0 / 1 becomes the mask 1 / 2
        INCA                            ; 42BE 4c
        EORA   #$FF                     ; 42BF 88ff
        ANDA   <player_mask             ; 42C1 9429  joined bit of the player who is out is cleared
        STA    <player_mask             ; 42C3 9729
        ORCC   #$01                     ; 42C5 1a01  decided
        BRA    b1_loc_42CB              ; 42C7 2002
b1_loc_42C9
        ANDCC  #$FE                     ; 42C9 1cfe  not decided
b1_loc_42CB
        PULS   X,Y,PC                   ; 42CB 35b0

* Death poses: falls on the knees, down, lies ($65 twice)
react8_poses
        FCB    $63,$64,$65,$65          ; 42CD

* State 1 with reaction +$22 = 9: a player in a jump kick (poses $1F, $3A) runs from the front into pose $26 of the last boss (list b0:731B).
* Poses $39 and $38 for 3 calls each, then state 0. Not seen in play.
react9_two_poses
        PSHS   U,Y,X,B,A                ; 42D1 3476
        LDY    #react9_poses            ; 42D3 108e430f
        LDA    <$1B,X                   ; 42D7 a6881b
        BMI    b1_loc_42EA              ; 42DA 2b0e  poses are running
        JSR    far_state_begin          ; 42DC bdfe64  start: step and timer 0
        LDA    ,Y+                      ; 42DF a6a0
        ORA    <<3,X                    ; 42E1 aa03
        STA    <<2,X                    ; 42E3 a702
        LDA    ,Y                       ; 42E5 a6a4  pose table entries are pose, time
        STA    <$19,X                   ; 42E7 a78819
b1_loc_42EA
        DEC    <$19,X                   ; 42EA 6a8819  calls left in this pose
        BNE    b1_loc_430D              ; 42ED 261e
        INC    <$18,X                   ; 42EF 6c8818
        LDA    <$18,X                   ; 42F2 a68818
        CMPA   #$02                     ; 42F5 8102  two poses
        BCC    b1_loc_4308              ; 42F7 240f
        LSLA                            ; 42F9 48  2 bytes per pose
        LDB    A,Y                      ; 42FA e6a6
        ORB    <<3,X                    ; 42FC ea03  pose with facing
        STB    <<2,X                    ; 42FE e702
        INCA                            ; 4300 4c
        LDB    A,Y                      ; 4301 e6a6
        STB    <$19,X                   ; 4303 e78819  number of calls
        BRA    b1_loc_430D              ; 4306 2005
b1_loc_4308
        LDA    #$00                     ; 4308 8600  state 0
        STA    <$1B,X                   ; 430A a7881b
b1_loc_430D
        PULS   A,B,X,Y,U,PC             ; 430D 35f6

* Pairs pose, number of calls
react9_poses
        FCB    $39,$03                  ; 430F
        FCB    $38,$03                  ; 4311
