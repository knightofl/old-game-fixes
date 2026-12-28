* fA0_holds_reactions - starts at $A000

        PSHS   B                        ; A000 3404
        LSLB                            ; A002 58
        ADDB   ,S                       ; A003 ebe4
        LEAY   B,Y                      ; A005 31a5
        PULS   B                        ; A007 3504
        LDA    ,Y+                      ; A009 a6a0
        ORA    <<3,X                    ; A00B aa03  +3 b7 = facing (set = left) goes into the picture number as the mirror bit
        STA    <<2,X                    ; A00D a702
        LDA    #$08                     ; A00F 8608  frames of the first picture
        STA    <$19,X                   ; A011 a78819
        PULS   U,PC                     ; A014 35c0
loc_A016
        LDA    <$43,X                   ; A016 a68843  b4 of +$43 = punch button held: kick forward while held
        ANDA   #$10                     ; A019 8410
        BEQ    loc_A045                 ; A01B 2728  no button: go on struggling
        LDA    #$03                     ; A01D 8603  phase 3: the held player kicks forward
        STA    <$2F,X                   ; A01F a7882f
        LDA    #$02                     ; A022 8602  +$1A = kind of blow for the sound and score code: 2 here, 5 for the break-free of phase 2
        STA    <$1A,X                   ; A024 a7881a
        CLR    <$18,X                   ; A027 6f8818  +$18 = step inside the new phase
        JSR    hold_pairing             ; A02A bd9f5b
        LDY    #held_kick_pose_tbl      ; A02D 108ea296  3 pictures per pair of fighters
        PSHS   B                        ; A031 3404
        LSLB                            ; A033 58  B = pair * 3
        ADDB   ,S                       ; A034 ebe4
        LEAY   B,Y                      ; A036 31a5
        PULS   B                        ; A038 3504
        LDA    ,Y+                      ; A03A a6a0  first picture at once
        ORA    <<3,X                    ; A03C aa03
        STA    <<2,X                    ; A03E a702
        LDA    #$08                     ; A040 8608  8 frames (counted in +$19), later pictures 4
        STA    <$19,X                   ; A042 a78819
loc_A045
        PULS   U,PC                     ; A045 35c0
loc_A047
        CMPA   #$03                     ; A047 8103  the held object is an enemy, A = its type: only type 3 can do anything, the others hang on until the holder lets go
        LBNE   loc_A0FD                 ; A049 102600b0
        JSR    held_enemy_breaks_free   ; A04D bda2ea  not seen in the long runs: needs a type 3 enemy (boss of mission 2, three enemies of mission 3) held from behind in a two player game; forced types 3 come here
        BCC    loc_A077                 ; A050 2425  C clear = no luck this frame
        LDA    #$02                     ; A052 8602  phase 2: break free
        STA    <$2F,X                   ; A054 a7882f
        CLR    <$18,X                   ; A057 6f8818
        JSR    hold_pairing             ; A05A bd9f5b  B = 3 here (held type 3)
        LDY    #held_break_free_pose_tbl ; A05D 108ea287  same start as for a player: first picture, but 4 frames
        PSHS   B                        ; A061 3404
        LSLB                            ; A063 58
        ADDB   ,S                       ; A064 ebe4
        LEAY   B,Y                      ; A066 31a5
        PULS   B                        ; A068 3504
        LDA    ,Y+                      ; A06A a6a0  mirror bit from the facing
        ORA    <<3,X                    ; A06C aa03
        STA    <<2,X                    ; A06E a702
        LDA    #$04                     ; A070 8604  4 frames
        STA    <$19,X                   ; A072 a78819
        PULS   U,PC                     ; A075 35c0
loc_A077
        LDA    <player_mask             ; A077 9629  no luck: with two players the held enemy kicks the other player when he stands close in front
        ANDA   #$03                     ; A079 8403
        CMPA   #$03                     ; A07B 8103  two player game with both alive
        BNE    loc_A0FD                 ; A07D 267e
        LDY    <$2D,X                   ; A07F 10ae882d  +$2D = the holder
        CMPY   #player1                 ; A083 108c03a2  pick the player who is not the holder
        BEQ    loc_A08F                 ; A087 2706
        LDY    #player1                 ; A089 108e03a2
        BRA    loc_A093                 ; A08D 2004
loc_A08F
        LDY    #player2                 ; A08F 108e0400
loc_A093
        LDD    <<8,X                    ; A093 ec08  both must stand at the same height
        CMPD   <<8,Y                    ; A095 10a328
        BNE    loc_A0FD                 ; A098 2663
        LDD    <<6,X                    ; A09A ec06  and at nearly the same depth
        SUBD   <<6,Y                    ; A09C a326
        STD    <tmp0                    ; A09E dd00
        BPL    loc_A0A9                 ; A0A0 2a07
        LDD    #$0000                   ; A0A2 cc0000  absolute value of the depth difference
        SUBD   <tmp0                    ; A0A5 9300
        STD    <tmp0                    ; A0A7 dd00
loc_A0A9
        LDD    <tmp0                    ; A0A9 dc00
        TSTA                            ; A0AB 4d
        BNE    loc_A0FD                 ; A0AC 264f  256 or more apart
        CMPB   #$07                     ; A0AE c107  less than 7 pixels
        BCC    loc_A0FD                 ; A0B0 244b
        CLR    <tmp2                    ; A0B2 0f02  tmp2 = side of the other player: 0 = left of the enemy, 1 = right
        LDD    <<4,X                    ; A0B4 ec04  original bug: X of the enemy minus the DEPTH (+6) of the player; +4 = X was meant (fix: $A0B6 A3 26 -> A3 24)
        SUBD   <<6,Y                    ; A0B6 a326
        STD    <tmp0                    ; A0B8 dd00
        BPL    loc_A0C5                 ; A0BA 2a09
        LDD    #$0000                   ; A0BC cc0000  absolute value, remember the sign
        SUBD   <tmp0                    ; A0BF 9300
        STD    <tmp0                    ; A0C1 dd00
        INC    <tmp2                    ; A0C3 0c02  1 = he is to the right
loc_A0C5
        LDD    <tmp0                    ; A0C5 dc00
        TSTA                            ; A0C7 4d
        BNE    loc_A0FD                 ; A0C8 2633  256 or more
        CMPB   #$1C                     ; A0CA c11c  closer than 28 pixels
        BCC    loc_A0FD                 ; A0CC 242f
        LDY    #held_kick_facing_tbl    ; A0CE 108ea0ff  facing needed to look at him
        LDA    <tmp2                    ; A0D2 9602
        LDB    <<3,X                    ; A0D4 e603  +3 = facing, $80 = left
        CMPB   A,Y                      ; A0D6 e1a6
        BNE    loc_A0FD                 ; A0D8 2623  he is behind the enemy (that is where the holder is)
        LDA    #$03                     ; A0DA 8603  phase 3: kick
        STA    <$2F,X                   ; A0DC a7882f
        CLR    <$18,X                   ; A0DF 6f8818
        JSR    hold_pairing             ; A0E2 bd9f5b
        LDY    #held_kick_pose_tbl      ; A0E5 108ea296
        PSHS   B                        ; A0E9 3404  first picture, as at $A02D but 4 frames
        LSLB                            ; A0EB 58
        ADDB   ,S                       ; A0EC ebe4
        LEAY   B,Y                      ; A0EE 31a5
        PULS   B                        ; A0F0 3504
        LDA    ,Y+                      ; A0F2 a6a0
        ORA    <<3,X                    ; A0F4 aa03  mirror bit
        STA    <<2,X                    ; A0F6 a702
        LDA    #$04                     ; A0F8 8604
        STA    <$19,X                   ; A0FA a78819  4 frames
loc_A0FD
        PULS   U,PC                     ; A0FD 35c0

* facing that looks at the other player: he is to the left ($80) / to the right ($00)
held_kick_facing_tbl
        FCB    $80,$00                  ; A0FF

* Held phase 2: three pictures of 4 frames, then the holder is knocked down and the held object is free.
* In: X held object (state $0A), +$2D holder, +$18 step, +$19 timer. Out: holder state 1 with reaction 5, X state 0.
held_break_free
        PSHS   U                        ; A101 3440
        LDU    <$2D,X                   ; A103 ee882d  U = holder
        DEC    <$19,X                   ; A106 6a8819  picture still running
        BNE    loc_A155                 ; A109 264a  not over yet
        JSR    hold_pairing             ; A10B bd9f5b  B = 0-5, pair of fighters
        LDY    #held_break_free_pose_tbl ; A10E 108ea287
        PSHS   B                        ; A112 3404  row of this pair, 3 pictures
        LSLB                            ; A114 58
        ADDB   ,S                       ; A115 ebe4
        LEAY   B,Y                      ; A117 31a5
        PULS   B                        ; A119 3504
        INC    <$18,X                   ; A11B 6c8818  next picture
        LDA    <$18,X                   ; A11E a68818
        CMPA   #$03                     ; A121 8103
        BCC    loc_A132                 ; A123 240d  all three shown: end of the hold
        LDB    A,Y                      ; A125 e6a6
        ORB    <<3,X                    ; A127 ea03
        STB    <<2,X                    ; A129 e702
        LDB    #$04                     ; A12B c604  4 frames per picture
        STB    <$19,X                   ; A12D e78819
        BRA    loc_A155                 ; A130 2023
loc_A132
        LDA    #$01                     ; A132 8601  holder: state 1 (knocked down), reaction 5 = thrown backwards
        STA    <$1B,U                   ; A134 a7c81b
        LDA    #$05                     ; A137 8605
        STA    <$22,U                   ; A139 a7c822  +$22 = reaction
        LDA    #$00                     ; A13C 8600  this object: state 0
        STA    <$1B,X                   ; A13E a7881b
        LDA    #$7F                     ; A141 867f  $7F = invisible: hides both for one frame, the new states set their own picture
        STA    <<2,U                    ; A143 a742
        STA    <<2,X                    ; A145 a702
        LDA    <$16,X                   ; A147 a68816  +$16 b1, b2 = "in a hold", cleared
        ANDA   #$F9                     ; A14A 84f9
        STA    <$16,X                   ; A14C a78816
        CLR    <$51,X                   ; A14F 6f8851  forget buttons collected during the hold (+$51)
        CLR    <$2F,X                   ; A152 6f882f  grapple phase 0
loc_A155
        PULS   U,PC                     ; A155 35c0

* Held phase 3: kick while held, three pictures of 4 frames, then back to phase 1 (struggle).
* In: X held object, +$18 = pictures shown so far, +$19 timer. The kick hits through the normal pose tables of bank 0.
held_kick
        PSHS   U                        ; A157 3440
        DEC    <$19,X                   ; A159 6a8819  picture still running
        BNE    loc_A18B                 ; A15C 262d
        JSR    hold_pairing             ; A15E bd9f5b
        LDY    #held_kick_pose_tbl      ; A161 108ea296
        PSHS   B                        ; A165 3404  row of this pair, 3 pictures
        LSLB                            ; A167 58
        ADDB   ,S                       ; A168 ebe4
        LEAY   B,Y                      ; A16A 31a5
        PULS   B                        ; A16C 3504
        LDA    <$18,X                   ; A16E a68818  the first picture is set again here: step starts at 0
        LDB    A,Y                      ; A171 e6a6
        ORB    <<3,X                    ; A173 ea03
        STB    <<2,X                    ; A175 e702
        LDB    #$04                     ; A177 c604  4 frames
        STB    <$19,X                   ; A179 e78819
        INC    <$18,X                   ; A17C 6c8818  count it as shown
        LDA    <$18,X                   ; A17F a68818
        CMPA   #$03                     ; A182 8103  less than 3 shown
        BCS    loc_A18B                 ; A184 2505
        LDA    #$01                     ; A186 8601  phase 1: struggle again
        STA    <$2F,X                   ; A188 a7882f
loc_A18B
        PULS   U,PC                     ; A18B 35c0

* Held phase 4: two pictures, then this object goes to state 4 (get up) and the holder to state 0.
* Never executed: no code sets +$2F to 4; the values written are 0, 1, 2, 3, $80 and $FF.
held_release
        JSR    hold_pairing             ; A18D bd9f5b
        LDY    #held_release_pose_tbl   ; A190 108ea2b9
        LSLB                            ; A194 58  2 pictures per pair
        LEAY   B,Y                      ; A195 31a5
        LDA    <$2F,X                   ; A197 a6882f
        BMI    loc_A1AF                 ; A19A 2b13  b7 of +$2F = phase initialised
        ORA    #$80                     ; A19C 8a80
        STA    <$2F,X                   ; A19E a7882f
        JSR    state_begin              ; A1A1 bda504  clears step and timer
        LDA    ,Y+                      ; A1A4 a6a0
        ORA    <<3,X                    ; A1A6 aa03
        STA    <<2,X                    ; A1A8 a702
        LDA    #$04                     ; A1AA 8604  4 frames
        STA    <$19,X                   ; A1AC a78819
loc_A1AF
        DEC    <$19,X                   ; A1AF 6a8819  timer
        BNE    loc_A1EE                 ; A1B2 263a
        LDA    <$18,X                   ; A1B4 a68818
        LDB    A,Y                      ; A1B7 e6a6  next picture
        ORB    <<3,X                    ; A1B9 ea03
        STB    <<2,X                    ; A1BB e702
        LDB    #$04                     ; A1BD c604  4 frames
        STB    <$19,X                   ; A1BF e78819
        INC    <$18,X                   ; A1C2 6c8818
        LDA    <$18,X                   ; A1C5 a68818
        CMPA   #$02                     ; A1C8 8102  two shown
        BCS    loc_A1EE                 ; A1CA 2522
        LDA    #$04                     ; A1CC 8604  state 4 = get up
        STA    <$1B,X                   ; A1CE a7881b
        LDY    <$2D,X                   ; A1D1 10ae882d  Y = holder, back to state 0
        LDA    #$00                     ; A1D5 8600
        STA    <$1B,Y                   ; A1D7 a7a81b
        LDA    #$7F                     ; A1DA 867f  both invisible until the new states draw them
        STA    <<2,X                    ; A1DC a702
        STA    <<2,Y                    ; A1DE a722
        LDA    <$16,X                   ; A1E0 a68816  clear the hold bits
        ANDA   #$F9                     ; A1E3 84f9
        STA    <$16,X                   ; A1E5 a78816
        CLR    <$2F,X                   ; A1E8 6f882f  phase 0 for both
        CLR    <$2F,Y                   ; A1EB 6fa82f
loc_A1EE
        RTS                             ; A1EE 39
loc_A1EF
        PSHS   U                        ; A1EF 3440  comes from $9F40 while +$22 is positive: another fighter has just hit the held object
        LDA    <$15,X                   ; A1F1 a68815  b0 of +$15 = hit pending: accepted here, a held object loses no energy
        ANDA   #$FE                     ; A1F4 84fe
        STA    <$15,X                   ; A1F6 a78815
        LDA    <$18,X                   ; A1F9 a68818  b7 of the step = this reaction initialised
        BMI    loc_A208                 ; A1FC 2b0a
        ORA    #$80                     ; A1FE 8a80
        STA    <$18,X                   ; A200 a78818
        LDA    #$06                     ; A203 8606  6 frames
        STA    <$19,X                   ; A205 a78819
loc_A208
        DEC    <$19,X                   ; A208 6a8819  6 frames of the hit picture
        BNE    loc_A251                 ; A20B 2644  still in the hit picture
        LDA    <$25,X                   ; A20D a68825  +$25 = hits taken in a row
        CMPA   #$04                     ; A210 8104  4 are too many for the hold
        BCS    loc_A235                 ; A212 2521
        LDA    #$01                     ; A214 8601  knocked down with reaction 4 (forwards), holder goes to state 0
        STA    <$1B,X                   ; A216 a7881b
        LDA    #$04                     ; A219 8604  4 = knocked down forwards
        STA    <$22,X                   ; A21B a78822
        LDA    #$7F                     ; A21E 867f  invisible for one frame
        STA    <<2,X                    ; A220 a702
        LDY    <$2D,X                   ; A222 10ae882d  Y = holder
        LDA    #$00                     ; A226 8600  state 0
        STA    <$1B,Y                   ; A228 a7a81b
        LDA    <$16,X                   ; A22B a68816  clear the hold bits
        ANDA   #$F9                     ; A22E 84f9
        STA    <$16,X                   ; A230 a78816
        PULS   U,PC                     ; A233 35c0
loc_A235
        LDA    #$FF                     ; A235 86ff  $FF = no reaction pending, back to phase 1
        STA    <$22,X                   ; A237 a78822
        LDA    #$01                     ; A23A 8601  1 = struggle
        STA    <$2F,X                   ; A23C a7882f
        JSR    hold_pairing             ; A23F bd9f5b  picture of the struggle
        LDY    #held_struggle_pose_tbl  ; A242 108ea278
        LDA    B,Y                      ; A246 a6a5
        ORA    <<3,X                    ; A248 aa03
        STA    <<2,X                    ; A24A a702
        CLR    <$18,X                   ; A24C 6f8818  step 0 for phase 1
        PULS   U,PC                     ; A24F 35c0
loc_A251
        LDA    <$22,X                   ; A251 a68822  index = reaction (0, 1) * 2 + b3 of +$15 (which hand hit, alternates between two pictures)
        LSLA                            ; A254 48
        STA    <tmp0                    ; A255 9700
        LDA    <$15,X                   ; A257 a68815  b3 of +$15 to b0
        ANDA   #$08                     ; A25A 8408
        LSRA                            ; A25C 44
        LSRA                            ; A25D 44
        LSRA                            ; A25E 44
        ORA    <tmp0                    ; A25F 9a00
        STA    <tmp0                    ; A261 9700
        JSR    hold_pairing             ; A263 bd9f5b
        LDY    #held_hit_pose_tbl       ; A266 108ea2a5  4 pictures per pair
        LSLB                            ; A26A 58
        LSLB                            ; A26B 58
        LEAY   B,Y                      ; A26C 31a5
        LDA    <tmp0                    ; A26E 9600  row, then column
        LDA    A,Y                      ; A270 a6a6
        ORA    <<3,X                    ; A272 aa03
        STA    <<2,X                    ; A274 a702
        PULS   U,PC                     ; A276 35c0

* Pictures of the pair "holder + held object", first index = pair from $9F5B:
* 0 = player held by a player, 1 = player held by type 3, 2 = player held by another enemy, 3 = held type 3, 4 = another held enemy.
* Pair 5 (player held by type 2) has no row in these tables; type 2 has no hold attack.
held_struggle_pose_tbl
        FCB    $5A,$5A,$5B,$6E,$59      ; A278

* phase 0, 2 pictures per pair
held_grabbed_pose_tbl
        FCB    $59,$5A                  ; A27D
        FCB    $59,$5A                  ; A27F
        FCB    $5A,$5B                  ; A281
        FCB    $6D,$6E                  ; A283
        FCB    $58,$59                  ; A285

* phase 2, 3 pictures per pair; $7F = invisible (enemies other than type 3 never break free)
held_break_free_pose_tbl
        FCB    $60,$61,$62              ; A287
        FCB    $60,$61,$62              ; A28A
        FCB    $5F,$60,$61              ; A28D
        FCB    $74,$75,$76              ; A290
        FCB    $7F,$7F,$7F              ; A293

* phase 3, 3 pictures per pair; the third one is the struggle picture
held_kick_pose_tbl
        FCB    $5B,$5C,$5A              ; A296
        FCB    $5B,$5C,$5A              ; A299
        FCB    $62,$63,$5B              ; A29C
        FCB    $6F,$70,$6E              ; A29F
        FCB    $7F,$7F,$59              ; A2A2

* hit while held, 4 pictures per pair: reaction 0 with left / right hand, reaction 1 with left / right hand
held_hit_pose_tbl
        FCB    $5E,$5D,$5F,$5F          ; A2A5
        FCB    $5E,$5D,$5F,$5F          ; A2A9
        FCB    $65,$64,$66,$66          ; A2AD
        FCB    $72,$71,$73,$73          ; A2B1
        FCB    $5D,$5C,$5E,$5E          ; A2B5

* phase 4, 2 pictures per pair; not used, see $A18D
held_release_pose_tbl
        FCB    $59,$59                  ; A2B9
        FCB    $59,$59                  ; A2BB
        FCB    $5A,$5A                  ; A2BD
        FCB    $6D,$6D                  ; A2BF
        FCB    $58,$58                  ; A2C1

* Push this object X and its partner (+$2D) apart from the shared position when a hold ends, 16 pixels each. All registers kept.
hold_separate_pair
        PSHS   U,Y,X,B,A                ; A2C3 3476
        JSR    hold_step_back           ; A2C5 bda2d0
        LDX    <$2D,X                   ; A2C8 ae882d  now the partner
        JSR    hold_step_back           ; A2CB bda2d0
        PULS   A,B,X,Y,U,PC             ; A2CE 35f6

* X position 16 pixels backwards, against the facing (+3 b7 set = looks left -> step to the right).
* Not in state $0C: this one is the invisible half of a pair and keeps its place. Out: +4, changes A, B.
hold_step_back
        LDA    <$1B,X                   ; A2D0 a6881b
        ANDA   #$7F                     ; A2D3 847f
        CMPA   #$0C                     ; A2D5 810c
        BEQ    loc_A2E9                 ; A2D7 2710  hidden partner: stays
        LDB    #$10                     ; A2D9 c610  D = +16
        LDA    <<3,X                    ; A2DB a603  looks left: to the right
        BMI    loc_A2E4                 ; A2DD 2b05
        NEGB                            ; A2DF 50  D = -16
        LDA    #$FF                     ; A2E0 86ff  sign extension of the negative step
        BRA    loc_A2E5                 ; A2E2 2001
loc_A2E4
        CLRA                            ; A2E4 4f
loc_A2E5
        ADDD   <<4,X                    ; A2E5 e304  +4 = X in pixels
        STD    <<4,X                    ; A2E7 ed04
loc_A2E9
        RTS                             ; A2E9 39

* stub for b1:60FB: C set = the held enemy breaks free (random against its energy)
held_enemy_breaks_free
        JSR    bank1_push               ; A2EA bdfda0  enemies held by a player, only from $A04D
        JSR    v_energy_random_check    ; A2ED bd405d
        PSHS   CC                       ; A2F0 3401  keep the answer in the carry over the bank change
        JSR    bank1_pop                ; A2F2 bdfdb2
        PULS   CC,PC                    ; A2F5 3581

* State $0B: the object drops into a pit and is removed. Set by the floor tests in bank 1 for surface 4 and 6 (b1:5D66).
* In: X object. Out: record freed after 3 pictures of 8 frames; a player loses the life (+$4C), an enemy leaves enemy_count.
obj_state_fall_out
        LDY    #obj_fall_out_pose_tbl   ; A2F7 108ea38d  pictures by step
        LDA    <$1B,X                   ; A2FB a6881b
        BMI    loc_A32E                 ; A2FE 2b2e  already falling
        JSR    state_begin              ; A300 bda504  first frame: start the picture and the fall
        LDA    ,Y                       ; A303 a6a4  pose $0C, face down
        ORA    <<3,X                    ; A305 aa03
        STA    <<2,X                    ; A307 a702
        LDA    #$08                     ; A309 8608  8 frames per picture
        STA    <$19,X                   ; A30B a78819
        LDY    #obj_fall_out_speed_tbl  ; A30E 108ea390  start speed by mission
        LDA    <mission                 ; A312 9636
        LDA    A,Y                      ; A314 a6a6
        JSR    far_ballistic_start_fed1 ; A316 bdfed1  presets of b0:482E: 7 = straight down, $0E = also 1.5 pixels to the right per frame
        LDA    <$15,X                   ; A319 a68815  b6 of +$15 = in the air
        ORA    #$40                     ; A31C 8a40
        STA    <$15,X                   ; A31E a78815
        LDA    <$21,X                   ; A321 a68821  a carried item is dropped and starts to fall
        BEQ    loc_A32E                 ; A324 2708  empty hands
        JSR    item_release             ; A326 bd993f  Y = item, now in state 2
        LDA    #$01                     ; A329 8601  item state 1: flies off by itself
        STA    <$1B,Y                   ; A32B a7a81b
loc_A32E
        DEC    <$19,X                   ; A32E 6a8819  picture still running
        BNE    loc_A389                 ; A331 2656
        INC    <$18,X                   ; A333 6c8818  next step
        LDA    <$18,X                   ; A336 a68818  step 1 and 2: invisible ($7F), it only falls on
        CMPA   #$03                     ; A339 8103
        BCC    loc_A348                 ; A33B 240b  over
        LDA    A,Y                      ; A33D a6a6
        STA    <<2,X                    ; A33F a702
        LDA    #$08                     ; A341 8608  8 frames
        STA    <$19,X                   ; A343 a78819
        BRA    loc_A389                 ; A346 2041
loc_A348
        CLR    ,X                       ; A348 6f84  last step done: free the record
        CLR    <$13,X                   ; A34A 6f8813  side and plan bits
        CLR    <$15,X                   ; A34D 6f8815  no longer in the air
        LDA    <<1,X                    ; A350 a601  types 0 and 1 = players
        CMPA   #$02                     ; A352 8102
        BCC    loc_A360                 ; A354 240a  enemy
        LDA    <$4C,X                   ; A356 a6884c  +$4C b7 = life lost, b5 = name entry pending; b5 is set without looking at the lives, the respawn at $84D8 clears both
        ORA    #$A0                     ; A359 8aa0
        STA    <$4C,X                   ; A35B a7884c
        BRA    loc_A378                 ; A35E 2018
loc_A360
        TST    <$17,X                   ; A360 6d8817  b7 of +$17 = boss, his end is recorded in b7 and b6 of stage_flags
        BPL    loc_A36D                 ; A363 2a08  no boss
        LDA    stage_flags              ; A365 b609f2  not reached in play: the bosses never stood on a pit surface in the logged games
        ORA    #$C0                     ; A368 8ac0
        STA    stage_flags              ; A36A b709f2
loc_A36D
        DEC    enemy_count              ; A36D 7a09ef  one enemy less
        LDA    <$45,X                   ; A370 a68845  +$45 of an enemy: counted in enemy_flag45_n as well
        BEQ    loc_A378                 ; A373 2703
        DEC    enemy_flag45_n           ; A375 7a0ab5  not reached in play: such an enemy never fell into a pit
loc_A378
        LDA    <<1,X                    ; A378 a601  types $22 and $23 use the rows of $0B and $0C
        CMPA   #$22                     ; A37A 8122
        BCS    loc_A380                 ; A37C 2502
        SUBA   #$17                     ; A37E 8017  not reached in play: types $22 and $23 never fell into a pit
loc_A380
        LDY    #obj_fall_out_sound_tbl  ; A380 108ea394  scream by type: $97 player, $91 type $0A, $88 other enemies
        LDA    A,Y                      ; A384 a6a6
        JSR    far_sound_play           ; A386 bdfeb6
loc_A389
        JSR    far_object_move_fe80     ; A389 bdfe80  the fall itself: move by X speed, height speed and gravity, without the map
        RTS                             ; A38C 39

* step 0 = pose $0C (face down), then invisible
obj_fall_out_pose_tbl
        FCB    $0C,$7F,$7F              ; A38D

* number of the start speed in b0:482E by mission: 7 = no X speed, $0E = X speed +1.5; both gravity $0050
obj_fall_out_speed_tbl
        FCB    $07,$0E,$07,$07          ; A390

* sound number by type 0-$0C (0 and 1 = player), after folding $22 and $23 down to $0B and $0C
obj_fall_out_sound_tbl
        FCB    $97,$97,$88,$88,$88,$88,$88,$88,$88,$88,$91,$88,$88 ; A394

* State $0C and others: this object is invisible, the picture of the partner (+$2D) shows both. Held by an enemy of type 3 (front)
* or by the types 4-7. In: X object. Ends with state 0 when the partner no longer holds. Also entered for the unused states
* $0E, $10, $12-$15 and $17 of a player and 9, $0E, $0F of an enemy (they fall back to 0 if the partner does not hold).
obj_state_partner_hidden
        LDA    #$7F                     ; A3A1 867f  $7F = invisible
        STA    <<2,X                    ; A3A3 a702
        LDY    <$2D,X                   ; A3A5 10ae882d  Y = partner
        LDA    <$1B,Y                   ; A3A9 a6a81b
        ANDA   #$7F                     ; A3AC 847f
        CMPA   #$08                     ; A3AE 8108  partner state 8 = attack out of the hold: stay
        BEQ    loc_A3D4                 ; A3B0 2722
        CMPA   #$06                     ; A3B2 8106  state 6 = holds from the front: stay
        BEQ    loc_A3D4                 ; A3B4 271e
        CMPA   #$0A                     ; A3B6 810a  state $0A = partner is held himself (this object holds him from behind): stay
        BEQ    loc_A3D4                 ; A3B8 271a
        CMPA   #$07                     ; A3BA 8107  state 7 (attack) counts only for types 4-7 with attack 1 (the throw at $AD85)
        BNE    loc_A3CF                 ; A3BC 2611
        LDA    <<1,Y                    ; A3BE a621  types 4-7
        CMPA   #$04                     ; A3C0 8104
        BCS    loc_A3CF                 ; A3C2 250b
        CMPA   #$08                     ; A3C4 8108
        BCC    loc_A3CF                 ; A3C6 2407
        LDA    <$1E,Y                   ; A3C8 a6a81e  +$1E = attack number, 1 = grab and throw
        CMPA   #$01                     ; A3CB 8101
        BEQ    loc_A3D4                 ; A3CD 2705
loc_A3CF
        LDA    #$00                     ; A3CF 8600  state 0
        STA    <$1B,X                   ; A3D1 a7881b
loc_A3D4
        RTS                             ; A3D4 39

* State 9 of a player: holds an enemy from behind (two player game, b5:55A9); the enemy's picture shows both.
* In: X player, +$2D the enemy in state $0A. The player can only let go; hitting the victim is left to the other player.
player_state_hold_behind
        LDA    <$43,X                   ; A3D5 a68843  +$43 = buttons held
        ANDA   #$40                     ; A3D8 8440  b6 = third button: let go
        BEQ    loc_A401                 ; A3DA 2725  not pressed
        LDY    <$2D,X                   ; A3DC 10ae882d  Y = the enemy
        LDA    #$00                     ; A3E0 8600  player back to state 0
        STA    <$1B,X                   ; A3E2 a7881b
        LDA    #$04                     ; A3E5 8604  the released enemy goes to state 4 (get up)
        STA    <$1B,Y                   ; A3E7 a7a81b
        LDA    <$16,X                   ; A3EA a68816  +$16 b1, b2 = "in a hold", cleared for the player
        ANDA   #$F9                     ; A3ED 84f9
        STA    <$16,X                   ; A3EF a78816
        LDA    <$16,Y                   ; A3F2 a6a816
        ANDA   #$F9                     ; A3F5 84f9
        STA    <$16,X                   ; A3F7 a78816  original bug: stores the flags of the enemy into the player, ,Y was meant (fix: A7 88 16 -> A7 A8 16); see analysis/bugs/fA0.md
        LDA    #$7F                     ; A3FA 867f  both invisible for one frame
        STA    <<2,X                    ; A3FC a702
        STA    <<2,Y                    ; A3FE a722
        RTS                             ; A400 39
loc_A401
        LDA    #$7F                     ; A401 867f  no button: stay invisible
        STA    <<2,X                    ; A403 a702
        LDY    <$2D,X                   ; A405 10ae882d
        LDA    <$1B,Y                   ; A409 a6a81b  state of the enemy
        ANDA   #$7F                     ; A40C 847f
        CMPA   #$0A                     ; A40E 810a  still $0A = held
        BEQ    loc_A417                 ; A410 2705
        LDA    #$00                     ; A412 8600  hold is over; not seen in the long runs, a held enemy normally ends the hold itself and writes the player's state
        STA    <$1B,X                   ; A414 a7881b
loc_A417
        RTS                             ; A417 39

* State $16: pick up an item of the kinds 0, 3 and 4 (heavy, table b5:6881) in 3 pictures of 4 frames.
* In: X object, +$41 = the item. Out: item carried (+$21 = code), state 0. Uses 4 bytes of the stack.
obj_state_lift_item
        LEAS   <<-4,S                   ; A418 327c
        LDY    #obj_lift_item_tbl       ; A41A 108ea478  pairs pose, frames
        LDA    <$1B,X                   ; A41E a6881b
        BMI    loc_A452                 ; A421 2b2f  already begun
        STY    ,S                       ; A423 10afe4  keep the table pointer
        LDY    <$41,X                   ; A426 10ae8841  Y = the item
        LDA    <$16,Y                   ; A42A a6a816  b7 of +$16: carried by someone else already
        BMI    loc_A471                 ; A42D 2b42
        LDD    <<8,Y                    ; A42F ec28  +8 = height, must be equal, else give up
        CMPD   <<8,X                    ; A431 10a308  height of the item against the own
        BNE    loc_A471                 ; A434 263b
        LDY    ,S                       ; A436 10aee4
        JSR    state_begin              ; A439 bda504  first frame of the state
        LDA    ,Y+                      ; A43C a6a0  first picture, bending down
        ORA    <<3,X                    ; A43E aa03
        STA    <<2,X                    ; A440 a702
        LDA    ,Y                       ; A442 a6a4  4 frames
        STA    <$19,X                   ; A444 a78819
        LDA    <$16,X                   ; A447 a68816  a hold ends with it
        ANDA   #$F9                     ; A44A 84f9
        STA    <$16,X                   ; A44C a78816
        JSR    item_take                ; A44F bd9e53  attach the item: +$21 = item code, item +$1F = owner
loc_A452
        DEC    <$19,X                   ; A452 6a8819  frames of this picture
        BNE    loc_A46E                 ; A455 2617  picture still running
        INC    <$18,X                   ; A457 6c8818  next step
        LDA    <$18,X                   ; A45A a68818
        CMPA   #$03                     ; A45D 8103  3 steps done
        BCC    loc_A471                 ; A45F 2410
        LSLA                            ; A461 48  pairs: pose
        LDB    A,Y                      ; A462 e6a6
        ORB    <<3,X                    ; A464 ea03
        STB    <<2,X                    ; A466 e702
        INCA                            ; A468 4c  and frames
        LDB    A,Y                      ; A469 e6a6
        STB    <$19,X                   ; A46B e78819
loc_A46E
        LEAS   <<4,S                    ; A46E 3264  give the 4 bytes back
        RTS                             ; A470 39
loc_A471
        LDA    #$00                     ; A471 8600  back to state 0
        STA    <$1B,X                   ; A473 a7881b  back to state 0
        BRA    loc_A46E                 ; A476 20f6

* pose, frames: bend down, grip, lift
obj_lift_item_tbl
        FCB    $47,$04                  ; A478
        FCB    $48,$04                  ; A47A
        FCB    $49,$04                  ; A47C

* State $18, set when the object stands on surface 5 (b1:5DDA; map boxes b4:6A17 and b4:6A6F, mission 3 at X $0C00-$0D7F, depth $58 and more):
* sinks in 7 pictures of 2 frames drawn as type $16, then the record is freed as after a fall into a pit. In: X object.
obj_state_removed_by_terrain
        LDY    #obj_removed_pose_tbl    ; A47E 108ea4fd  pictures of type $16
        LDA    <$1B,X                   ; A482 a6881b
        BMI    loc_A4AE                 ; A485 2b27  started already
        JSR    state_begin              ; A487 bda504
        LDA    ,Y                       ; A48A a6a4
        STA    <<2,X                    ; A48C a702  no mirror bit
        LDA    #$02                     ; A48E 8602  2 frames
        STA    <$19,X                   ; A490 a78819
        LDA    #$8C                     ; A493 868c  sound $8C
        JSR    far_sound_play           ; A495 bdfeb6  far_sound_play plays it
        LDA    <<1,X                    ; A498 a601  the type is kept in +$1D while the object is drawn as type $16; player_update leaves this type alone ($8AAF)
        STA    <$1D,X                   ; A49A a7881d
        LDA    #$16                     ; A49D 8616  type $16 = pictures of the sinking
        STA    <<1,X                    ; A49F a701
        LDA    <$21,X                   ; A4A1 a68821  drop what is carried
        BEQ    loc_A4AE                 ; A4A4 2708
        JSR    item_release             ; A4A6 bd993f  drop what is carried; not seen in play, nobody carried an item there
        LDA    #$01                     ; A4A9 8601  item state 1: flies off
        STA    <$1B,Y                   ; A4AB a7a81b
loc_A4AE
        DEC    <$19,X                   ; A4AE 6a8819  picture still running
        BNE    loc_A4C6                 ; A4B1 2613
        INC    <$18,X                   ; A4B3 6c8818  next picture
        LDA    <$18,X                   ; A4B6 a68818
        CMPA   #$07                     ; A4B9 8107  7 pictures
        BCC    loc_A4C7                 ; A4BB 240a
        LDB    A,Y                      ; A4BD e6a6
        STB    <<2,X                    ; A4BF e702
        LDB    #$02                     ; A4C1 c602  2 frames
        STB    <$19,X                   ; A4C3 e78819
loc_A4C6
        RTS                             ; A4C6 39
loc_A4C7
        CLR    ,X                       ; A4C7 6f84  done: free the record
        CLR    <$13,X                   ; A4C9 6f8813  as in state $0B
        CLR    <$15,X                   ; A4CC 6f8815
        LDA    <$1D,X                   ; A4CF a6881d  restore the type
        STA    <<1,X                    ; A4D2 a701
        CMPA   #$02                     ; A4D4 8102  types 0 and 1 = players
        BCS    loc_A4F4                 ; A4D6 251c
        TST    <$17,X                   ; A4D8 6d8817  b7 of +$17 = boss, as at $A360. The enemy half down to $A4F2 was not reached in play, only players came to surface 5
        BPL    loc_A4E5                 ; A4DB 2a08
        LDA    stage_flags              ; A4DD b609f2
        ORA    #$C0                     ; A4E0 8ac0
        STA    stage_flags              ; A4E2 b709f2
loc_A4E5
        DEC    enemy_count              ; A4E5 7a09ef  one enemy less
        LDA    <$45,X                   ; A4E8 a68845
        LBEQ   loc_A378                 ; A4EB 1027fe89  +$45 = 0: joins state $0B for the sound at the end
        DEC    enemy_flag45_n           ; A4EF 7a0ab5  enemies with +$45 end without the scream
        BRA    loc_A4FC                 ; A4F2 2008
loc_A4F4
        LDA    <$4C,X                   ; A4F4 a6884c  player: +$4C b7 = life lost, b5 = name entry pending
        ORA    #$A0                     ; A4F7 8aa0
        STA    <$4C,X                   ; A4F9 a7884c
loc_A4FC
        RTS                             ; A4FC 39

* pictures of type $16, $7F = invisible
obj_removed_pose_tbl
        FCB    $00,$01,$02,$00,$7F,$7F,$7F ; A4FD

* First frame of any state: clears timer +$19 and step +$18, sets b7 of the state +$1B (= initialised). For enemies also
* b7 of +$14 (attack landed) is cleared and +$1D counted up. In: X object. Changes A only.
state_begin
        CLR    <$19,X                   ; A504 6f8819
        CLR    <$18,X                   ; A507 6f8818
        LDA    <$1B,X                   ; A50A a6881b  b7 of +$1B = initialised
        ORA    #$80                     ; A50D 8a80
        STA    <$1B,X                   ; A50F a7881b
        LDA    <<1,X                    ; A512 a601  players: done
        CMPA   #$02                     ; A514 8102
        BCS    loc_A523                 ; A516 250b
        LDA    <$14,X                   ; A518 a68814  b7 = my attack landed
        ANDA   #$7F                     ; A51B 847f
        STA    <$14,X                   ; A51D a78814
        INC    <$1D,X                   ; A520 6c881d  +$1D = number of the blow, a fighter is hit only once by the same number (b0:6B1F)
loc_A523
        RTS                             ; A523 39

* Take A energy points from the partner (+$2D), not below 0. Stub for b5:66CA. In: X object, A points.
obj_damage_partner
        PSHS   A                        ; A524 3402
        JSR    bank5_or                 ; A526 bdfc82
        JSR    v_damage_partner         ; A529 bd40cf  b5:66CA, also redraws the energy bars
        JSR    bank0_select             ; A52C bdfc8f
        PULS   A,PC                     ; A52F 3582

* Decides whether a hit object stays on its feet. In: X object. Out: C set = stays up, C clear = is knocked down. Changes A, B, Y.
obj_hit_stays_up
        LDA    <$15,X                   ; A531 a68815
        BITA   #$40                     ; A534 8540  b6 = in the air
        BNE    loc_A55F                 ; A536 2627
        LDD    <<$0F,X                  ; A538 ec0f  X speed in 1/256 pixel per frame
        BPL    loc_A547                 ; A53A 2a0b  moving to the right
        LEAS   <<-2,S                   ; A53C 327e  absolute value of the X speed
        STD    ,S                       ; A53E ede4
        LDD    #$0000                   ; A540 cc0000  D = -speed
        SUBD   ,S                       ; A543 a3e4
        LEAS   <<2,S                    ; A545 3262
loc_A547
        CMPD   #$0400                   ; A547 10830400  $0400 = 4 pixels per frame
        BCC    loc_A55F                 ; A54B 2412  too fast to stay up
        LDY    #obj_hits_to_fall_tbl    ; A54D 108ea562
        LDA    <<1,X                    ; A551 a601  types $22 and $23 follow $0A
        CMPA   #$22                     ; A553 8122
        BCS    loc_A559                 ; A555 2502
        SUBA   #$17                     ; A557 8017
loc_A559
        LDB    <$25,X                   ; A559 e68825  +$25 = hits taken in a row; forgotten when the timer +$24 runs out (b0:67C4)
        CMPB   A,Y                      ; A55C e1a6  C set = fewer than the limit
        RTS                             ; A55E 39
loc_A55F
        ANDCC  #$FE                     ; A55F 1cfe  C clear: falls
        RTS                             ; A561 39

* hits needed by type, the same for all
obj_hits_to_fall_tbl
        FCB    $05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05,$05 ; A562

* First frame of states $0F and $11: drop a heavy item, take off, turn the heading into a start speed.
* In: X player, +$0D heading (0 up, $40 right, $80 down, $C0 left). Out: movement mode 2 with speeds and gravity, b6 of +$15, step +$18.
obj_airborne_begin
        LEAS   <<-1,S                   ; A56F 327f
        LDA    <$1B,X                   ; A571 a6881b  b7 = done before
        BMI    loc_A5F1                 ; A574 2b7b  done before
        JSR    state_begin              ; A576 bda504  clears step and timer
        LDY    #weapon_plain_pose_tbl   ; A579 108e8bf0  only the heavy item codes 3, 5 and 6 (0 in the table at $8BF0) are dropped here, the others in the third picture
        LDA    <$21,X                   ; A57D a68821  +$21 = code of the carried item
        CMPA   #$07                     ; A580 8107  code 7 and up: beyond the table
        BCC    loc_A595                 ; A582 2411
        LDA    A,Y                      ; A584 a6a6
        BNE    loc_A595                 ; A586 260d  light item: keep it for now
        LDA    <$21,X                   ; A588 a68821  heavy item: seen seldom, a player with one must walk over an edge (climbing is not possible with it)
        BEQ    loc_A595                 ; A58B 2708
        JSR    item_release             ; A58D bd993f
        LDA    #$01                     ; A590 8601  item state 1: flies off
        STA    <$1B,Y                   ; A592 a7a81b
loc_A595
        LDA    ,X                       ; A595 a684
        ANDA   #$F0                     ; A597 84f0  movement mode 2 = X and height speed with gravity
        ORA    #$02                     ; A599 8a02
        STA    ,X                       ; A59B a784
        LDA    <$15,X                   ; A59D a68815  b6 of +$15 = in the air
        ORA    #$40                     ; A5A0 8a40
        STA    <$15,X                   ; A5A2 a78815
        LDB    <<$0D,X                  ; A5A5 e60d  heading / 32 = one of 8 directions
        LSRB                            ; A5A7 54
        LSRB                            ; A5A8 54
        LSRB                            ; A5A9 54
        LSRB                            ; A5AA 54
        LSRB                            ; A5AB 54  B = 0-7, 0 = up, 2 = right, 4 = down, 6 = left
        LDY    #obj_airborne_dir_tbl    ; A5AC 108ea606
        LDA    <$32,X                   ; A5B0 a68832  b0, b1 of +$32 = 0 right, 1 left, 2 without X speed
        ANDA   #$FC                     ; A5B3 84fc
        ORA    B,Y                      ; A5B5 aaa5
        STA    <$32,X                   ; A5B7 a78832  +$32 keeps its other bits
        LDY    #obj_airborne_depth_tbl  ; A5BA 108ea60e  jump of 16 pixels in depth for headings with an up or down part: clears the edge
        LSLB                            ; A5BE 58  word index
        LDD    B,Y                      ; A5BF eca5
        ADDD   <<6,X                    ; A5C1 e306  +6 = depth
        STD    <<6,X                    ; A5C3 ed06
        LDY    #obj_airborne_speed_tbl  ; A5C5 108ea5f4
        LDA    <$32,X                   ; A5C9 a68832  A = direction 0-2
        ANDA   #$03                     ; A5CC 8403
        STA    ,S                       ; A5CE a7e4
        LSLA                            ; A5D0 48  3 words = 6 bytes per direction
        ADDA   ,S                       ; A5D1 abe4
        LSLA                            ; A5D3 48
        LEAY   A,Y                      ; A5D4 31a6
        LDD    ,Y++                     ; A5D6 eca1  X speed, +$0F
        STD    <<$0F,X                  ; A5D8 ed0f
        LDD    ,Y++                     ; A5DA eca1  height speed, +$11
        STD    <$11,X                   ; A5DC ed8811
        LDD    ,Y                       ; A5DF eca4  gravity, +$0D (the heading is overwritten)
        STD    <<$0D,X                  ; A5E1 ed0d
        LDA    <$1B,X                   ; A5E3 a6881b
        ANDA   #$7F                     ; A5E6 847f
        CMPA   #$11                     ; A5E8 8111  state $11 = start of a fall
        BEQ    loc_A5F1                 ; A5EA 2705
        LDA    #$02                     ; A5EC 8602  never executed: only for a fall that begins in state $0F, but every caller sets $11 (b1:4F5C, $8D8B, $B207)
        STA    <$18,X                   ; A5EE a78818
loc_A5F1
        LEAS   <<1,S                    ; A5F1 3261
        RTS                             ; A5F3 39

* X speed, height speed, gravity (1/256 pixel per frame); rows: right, left, straight down
obj_airborne_speed_tbl
        FDB    $0180,$0000,$0080        ; A5F4  right: 1.5 pixels per frame
        FDB    $FE80,$0000,$0080        ; A5FA  left
        FDB    $0000,$0080,$0080        ; A600  down: starts 0.5 pixel upwards

* direction code by heading / 32, from up clockwise: 0 right, 1 left, 2 straight. Up counts as right
obj_airborne_dir_tbl
        FCB    $00,$00,$00,$02,$02,$02,$01,$01 ; A606

* jump in depth (pixels) by heading / 32: up +16, down -16
obj_airborne_depth_tbl
        FDB    $0010,$0010,$0000,$FFF0  ; A60E
        FDB    $FFF0,$FFF0,$0000,$0010  ; A616

* States $0F and $11 of a player: falling without floor. In: X player. $11 becomes $0F when the third picture starts.
* Short fall (still $11): lands on the feet, state 4. Long fall ($0F): lands lying down, state 5. Items of kind 0, 3, 4 in the way knock him down.
obj_state_airborne
        PSHS   U                        ; A61E 3440
        JSR    obj_airborne_begin       ; A620 bda56f  start values on the first frame
        LDY    #obj_airborne_anim_tbl   ; A623 108ea6c0  pairs pose, frames
        INC    <$19,X                   ; A627 6c8819  the timer counts up here
        LDA    <$18,X                   ; A62A a68818  step 2 is reached 16 calls after the start
        CMPA   #$02                     ; A62D 8102  every frame of step 2
        BNE    loc_A64C                 ; A62F 261b
        LDB    <$1B,X                   ; A631 e6881b  b7 = initialised, kept
        ANDB   #$80                     ; A634 c480
        ORB    #$0F                     ; A636 ca0f  state $0F: now a long fall, b7 kept so it does not start again
        STB    <$1B,X                   ; A638 e7881b
        PSHS   Y,A                      ; A63B 3422  A = step
        LDA    <$21,X                   ; A63D a68821
        BEQ    loc_A64A                 ; A640 2708  empty hands
        JSR    item_release             ; A642 bd993f
        LDA    #$01                     ; A645 8601  item state 1: flies off
        STA    <$1B,Y                   ; A647 a7a81b
loc_A64A
        PULS   A,Y                      ; A64A 3522
loc_A64C
        LSLA                            ; A64C 48  picture and time of this step
        LDB    A,Y                      ; A64D e6a6
        ORB    <<3,X                    ; A64F ea03
        STB    <<2,X                    ; A651 e702  +2 = picture
        INCA                            ; A653 4c
        LDA    A,Y                      ; A654 a6a6
        CMPA   <$19,X                   ; A656 a18819  frames of this step not over yet
        BCC    loc_A668                 ; A659 240d
        CLR    <$19,X                   ; A65B 6f8819  next step
        LDA    <$18,X                   ; A65E a68818
        CMPA   #$04                     ; A661 8104  the last picture stays
        BCC    loc_A668                 ; A663 2403
        INC    <$18,X                   ; A665 6c8818  next step
loc_A668
        JSR    move_with_map            ; A668 bd8ca1  move by the speeds and correct by the map
        LDA    col_floor                ; A66B b60b4d  b7-b4 of $0B4D = stands on normal floor
        ANDA   #$F0                     ; A66E 84f0
        BNE    loc_A679                 ; A670 2607  stands on normal floor
        LDA    col_floor2               ; A672 b60b4c  floor of surface 8-$0C. Original bug: its bits are b7-b4 too (b4:44F7), $F0 was meant as at $8FDC; $0F is never set
        ANDA   #$0F                     ; A675 840f  always 0
        BEQ    loc_A690                 ; A677 2717
loc_A679
        LDA    <$1B,X                   ; A679 a6881b  how long was the fall
        ANDA   #$7F                     ; A67C 847f
        CMPA   #$0F                     ; A67E 810f  $0F = more than two pictures
        BEQ    loc_A686                 ; A680 2704
        LDA    #$04                     ; A682 8604  short fall: state 4 (crouches and gets up)
        BRA    loc_A68D                 ; A684 2007
loc_A686
        LDA    #$01                     ; A686 8601  long fall: state 5 (lying), reaction 1 = no change of the facing
        STA    <$22,X                   ; A688 a78822
        LDA    #$05                     ; A68B 8605  5 = lying
loc_A68D
        STA    <$1B,X                   ; A68D a7881b
loc_A690
        LDA    <$34,X                   ; A690 a68834  b7 of +$34 = touches an item, +$35 = that item
        BPL    loc_A6BE                 ; A693 2a29  no contact
        LDU    <$35,X                   ; A695 ee8835
        LDA    <$17,U                   ; A698 a6c817  item kinds 0, 3 and 4 only (heavy ones)
        CMPA   #$05                     ; A69B 8105
        BCC    loc_A6BE                 ; A69D 241f
        LDY    #obj_airborne_item_tbl   ; A69F 108ea6ca
        LDA    A,Y                      ; A6A3 a6a6
        BNE    loc_A6BE                 ; A6A5 2617  light item: no effect
        LDA    #$01                     ; A6A7 8601  knocked down: state 1, reaction 0
        STA    <$1B,X                   ; A6A9 a7881b
        LDA    #$00                     ; A6AC 8600  0 = thrown backwards
        STA    <$22,X                   ; A6AE a78822
        LDA    #$06                     ; A6B1 8606  the item goes to state 6 = pushed away
        STA    <$1B,U                   ; A6B3 a7c81b
        LDA    #$40                     ; A6B6 8640  heading $40 or $C0: right when he looks left, so away from behind him
        ORA    <<3,X                    ; A6B8 aa03
        EORA   #$80                     ; A6BA 8880
        STA    <<$0D,U                  ; A6BC a74d  store as heading +$0D of the item
loc_A6BE
        PULS   U,PC                     ; A6BE 35c0

* pose, frames: two pictures of the short fall, then the long fall; the last one stays
obj_airborne_anim_tbl
        FCB    $17,$04                  ; A6C0  short fall, legs down
        FCB    $18,$0A                  ; A6C2
        FCB    $0C,$04                  ; A6C4  long fall, face down
        FCB    $0D,$04                  ; A6C6
        FCB    $0D,$04                  ; A6C8

* 0 = item kind (0-4) that knocks the falling player down
obj_airborne_item_tbl
        FCB    $00,$FF,$FF,$00,$00      ; A6CA

* State 1: reaction to a heavy hit, dispatched by the reaction number +$22 (0-9). In: X object. Also called directly by states 2 and 3
* when the hit is too much to stay up. All registers kept; the handlers end with the PULS that belongs to the PSHS here.
obj_state_knocked
        PSHS   U,Y,X,B,A                ; A6CF 3476
        CLR    <$25,X                   ; A6D1 6f8825  the hits in a row start again
        LDA    <<1,X                    ; A6D4 a601  +1 = type
        CMPA   #$02                     ; A6D6 8102
        BCS    loc_A6EF                 ; A6D8 2515
        CMPA   #$08                     ; A6DA 8108  only types 2-7 (the big ones and the bosses)
        BCC    loc_A6EF                 ; A6DC 2411
        LDA    <$1F,X                   ; A6DE a6881f  with $18 energy or more they are not thrown backwards: reaction 1 instead of 0
        CMPA   #$18                     ; A6E1 8118
        BCS    loc_A6EF                 ; A6E3 250a
        TST    <$22,X                   ; A6E5 6d8822  only reaction 0 is replaced
        BNE    loc_A6EF                 ; A6E8 2605
        LDA    #$01                     ; A6EA 8601  1 = forwards
        STA    <$22,X                   ; A6EC a78822
loc_A6EF
        LDA    <$22,X                   ; A6EF a68822  +$22 = reaction
        LSLA                            ; A6F2 48  word index
        LDY    #obj_knocked_tbl         ; A6F3 108ea6f9
        JMP    [A,Y]                    ; A6F7 6eb6  X is still the object

* 0-7 = knocked down (record in $A84C), 8 = death on the ground, 9 = short stagger
obj_knocked_tbl
        FDB    obj_knocked_down         ; A6F9  0 thrown backwards: hit from the front
        FDB    obj_knocked_down         ; A6FB  1 thrown forwards: hit from behind
        FDB    obj_knocked_down         ; A6FD  2 straight up and down; not produced by any code
        FDB    obj_knocked_down         ; A6FF  3 high and far, mirrored; not produced by any code
        FDB    obj_knocked_down         ; A701  4 as 1: a held object hit 4 times ($A219)
        FDB    obj_knocked_down         ; A703  5 as 0: the holder when his victim breaks free ($A137)
        FDB    obj_knocked_down         ; A705  6 thrown out of a hold by attack $14 ($9AD3)
        FDB    obj_knocked_down         ; A707  7 thrown by types 4-7 ($ADFC), also hit by item kinds 9 and $0B
        FDB    obj_knocked_death        ; A709  8 no energy left
        FDB    obj_knocked_stagger      ; A70B  9 a kick stopped by type 2 (list b0:731B)

* Reactions 0-7. First frame: let go of holds, items and ladders, cry of a dying enemy. Then +9 frames in the first picture, lift-off,
* flight with a picture by height; walls, landing and death are done by the code at b1:5EDE.
* In: X object, +$22 reaction. Y = record of the reaction while it runs. Changes +$26 (height at the start).
obj_knocked_down
        LDA    <$22,X                   ; A70D a68822
        LDY    #obj_knocked_def_tbl     ; A710 108ea84c  11 bytes per reaction
        LDB    #$0B                     ; A714 c60b  A * 11 = record
        MUL                             ; A716 3d
        LEAY   D,Y                      ; A717 31ab
        LDA    <$1B,X                   ; A719 a6881b  b7 = first frame done
        LBMI   loc_A7EB                 ; A71C 102b00cb  the first frame is over
        JSR    state_begin              ; A720 bda504
        LDA    <$16,X                   ; A723 a68816  clear the hold bits b1, b2
        ANDA   #$F9                     ; A726 84f9
        STA    <$16,X                   ; A728 a78816
        LDA    <$15,X                   ; A72B a68815  b3 of +$15 = hand of the last hit
        ANDA   #$F7                     ; A72E 84f7
        STA    <$15,X                   ; A730 a78815
        LDA    <$21,X                   ; A733 a68821  drop the carried item
        BEQ    loc_A766                 ; A736 272e  empty hands
        PSHS   Y                        ; A738 3420
        LDY    <$41,X                   ; A73A 10ae8841  Y = the item
        LDA    <$1B,Y                   ; A73E a6a81b
        PSHS   A                        ; A741 3402  its state before the drop
        JSR    item_release             ; A743 bd993f  empties the hands, item in state 2
        PULS   A                        ; A746 3502
        TFR    A,B                      ; A748 1f89  B = with b7
        ANDA   #$7F                     ; A74A 847f
        CMPA   #$04                     ; A74C 8104  a burning item (state 4) keeps its state, others go to state 1 = fly off
        BNE    loc_A755                 ; A74E 2605
        STB    <$1B,Y                   ; A750 e7a81b  not seen in play: needs a kind 5 item that goes off while it is carried by somebody just knocked down
        BRA    loc_A75A                 ; A753 2005
loc_A755
        LDA    #$01                     ; A755 8601  1 = flies off
        STA    <$1B,Y                   ; A757 a7a81b
loc_A75A
        LDA    <$17,X                   ; A75A a68817
        BITA   #$20                     ; A75D 8520  b5 of +$17: the enemy was created with a kind 5 or 6 item (b0:6400): he gets the next one at once ($990A)
        BEQ    loc_A764                 ; A75F 2703
        JSR    item_refill              ; A761 bd990a  only types from 8 on with energy left
loc_A764
        PULS   Y                        ; A764 3520
loc_A766
        LDA    <<1,X                    ; A766 a601  Y = record again
        CMPA   #$02                     ; A768 8102  players: no cry here
        BCS    loc_A77E                 ; A76A 2512
        LDA    <$1F,X                   ; A76C a6881f  death cry of an enemy without energy
        BNE    loc_A77E                 ; A76F 260d  still alive: no cry
        LDA    #$88                     ; A771 8688  $88, type $0A has its own cry $91
        LDB    <<1,X                    ; A773 e601
        CMPB   #$0A                     ; A775 c10a  type 10 has its own cry
        BNE    loc_A77B                 ; A777 2602
        LDA    #$91                     ; A779 8691
loc_A77B
        JSR    far_sound_play           ; A77B bdfeb6
loc_A77E
        LDA    <$31,X                   ; A77E a68831  b3, b4 of +$31 = the enemy was on a ladder or fence: give the place free
        ANDA   #$18                     ; A781 8418
        BEQ    loc_A7B0                 ; A783 272b  was not climbing
        LDA    <$38,X                   ; A785 a68838  +$38 = number of the list, 0 except in AI mode $0F
        ANDA   #$0F                     ; A788 840f
        BNE    loc_A79A                 ; A78A 260e
        LDD    #$0000                   ; A78C cc0000  list 0: one place only
        STD    climb_list_0             ; A78F fd0e0d
        STA    climb_users              ; A792 b70e0b  climb_users = 0: the ladder is free
        STD    <$2D,X                   ; A795 ed882d  +$2D = partner / target of the climb
        BRA    loc_A7B0                 ; A798 2016
loc_A79A
        DEC    climb_users_2            ; A79A 7a0e0c  second list: at most two entries; only counted down, see climb_users_2
        LDU    #climb_list_2            ; A79D ce0e0f
        CMPX   ,U                       ; A7A0 acc4  is it the first entry
        BNE    loc_A7A8                 ; A7A2 2604
        LDD    <<2,U                    ; A7A4 ec42  never executed: nothing ever writes a pointer to $0E0F, it stays 0
        STD    ,U                       ; A7A6 edc4
loc_A7A8
        LDD    #$0000                   ; A7A8 cc0000  second entry empty
        STD    <<2,U                    ; A7AB ed42
        STD    <$2D,X                   ; A7AD ed882d
loc_A7B0
        LDA    <$31,X                   ; A7B0 a68831
        ANDA   #$C7                     ; A7B3 84c7  b3-b5 = climbing, cleared
        STA    <$31,X                   ; A7B5 a78831
        LDA    <<9,Y                    ; A7B8 a629  frames before lift-off (always 4)
        STA    <$19,X                   ; A7BA a78819
        LDA    <<$0A,Y                  ; A7BD a62a  start speed preset
        JSR    far_ballistic_start_fed1 ; A7BF bdfed1  sets +$0D to +$12 and movement mode 2
        LDA    <<3,X                    ; A7C2 a603  facing
        BMI    loc_A7C9                 ; A7C4 2b03
        JSR    far_speed_x_negate_fec2  ; A7C6 bdfec2  the presets are for one who looks left, so for the other side negate the X speed
loc_A7C9
        LDA    <$15,X                   ; A7C9 a68815
        BITA   #$40                     ; A7CC 8540  already in the air: no lift-off
        BNE    loc_A7EB                 ; A7CE 261b
        LDA    <$14,X                   ; A7D0 a68814
        BITA   #$10                     ; A7D3 8510  b4 of +$14 = height already raised
        BNE    loc_A7EB                 ; A7D5 2614
        LDD    <<8,X                    ; A7D7 ec08  remember the height at the start (+$26)
        STD    <$26,X                   ; A7D9 ed8826
        CLRA                            ; A7DC 4f  the raise as a word
        LDB    <<7,Y                    ; A7DD e627  raise by 16-40 pixels
        ADDD   <<8,X                    ; A7DF e308
        STD    <<8,X                    ; A7E1 ed08
        LDA    <$14,X                   ; A7E3 a68814  b4 of +$14 = raised
        ORA    #$10                     ; A7E6 8a10
        STA    <$14,X                   ; A7E8 a78814
loc_A7EB
        LDA    <$15,X                   ; A7EB a68815  waiting for lift-off
        BITA   #$40                     ; A7EE 8540
        BNE    loc_A826                 ; A7F0 2634  yes: flying
        LDA    <<3,X                    ; A7F2 a603  standing picture of this reaction, mirrored by the facing
        EORA   ,Y                       ; A7F4 a8a4
        STA    <<2,X                    ; A7F6 a702
        DEC    <$19,X                   ; A7F8 6a8819  waiting time
        LBNE   loc_A84A                 ; A7FB 1026004b  not yet
        LDA    <$15,X                   ; A7FF a68815  lift-off: b6 of +$15 = in the air
        ORA    #$40                     ; A802 8a40
        STA    <$15,X                   ; A804 a78815
        LDA    <$14,X                   ; A807 a68814  b4 of +$14 off, the raise is used up
        ANDA   #$EF                     ; A80A 84ef
        STA    <$14,X                   ; A80C a78814
        CLRA                            ; A80F 4f  raise again by the same height
        LDB    <<7,Y                    ; A810 e627
        ADDD   <<8,X                    ; A812 e308
        STD    <<8,X                    ; A814 ed08
        LDA    <<3,X                    ; A816 a603  +3 = facing
        TFR    A,B                      ; A818 1f89
        ANDA   #$80                     ; A81A 8480
        EORA   <<8,Y                    ; A81C a828  facing change of the record, 0 in all of them
        STA    <<3,X                    ; A81E a703
        ANDB   #$0F                     ; A820 c40f  put the low bits back
        ORB    <<3,X                    ; A822 ea03
        STB    <<3,X                    ; A824 e703
loc_A826
        JSR    far_obj_move_collide     ; A826 bdfa24  move with collision
        JSR    obj_knocked_land         ; A829 bda8a4  bounce, landing and death
        LDD    <<8,X                    ; A82C ec08  height above the start selects the picture
        SUBD   <$26,X                   ; A82E a38826  height above the start
        BPL    loc_A834                 ; A831 2a01
        CLRB                            ; A833 5f  below the start: 0
loc_A834
        CLRA                            ; A834 4f
        TFR    Y,U                      ; A835 1f23  U = the three thresholds
        LEAU   <<1,Y                    ; A837 3321
loc_A839
        CMPB   A,U                      ; A839 e1c6  B = height, the second threshold is 0 and always fits, so the third is never used
        BCC    loc_A842                 ; A83B 2405
        INCA                            ; A83D 4c
        CMPA   #$02                     ; A83E 8102
        BCS    loc_A839                 ; A840 25f7
loc_A842
        LEAU   <<4,Y                    ; A842 3324  the pictures that belong to them
        LDB    <<3,X                    ; A844 e603
        EORB   A,U                      ; A846 e8c6  mirrored by the facing
        STB    <<2,X                    ; A848 e702
loc_A84A
        PULS   A,B,X,Y,U,PC             ; A84A 35f6

* One record of 11 bytes per reaction 0-7:
* +0 picture before lift-off, +1 to +3 height thresholds, +4 to +6 pictures for these, +7 raise in pixels (used twice), +8 facing change,
* +9 frames before lift-off, +10 start speed (b0:482E). Pictures $0A/$0B = on the back, $0C/$0D = on the face, $80 = mirrored
obj_knocked_def_tbl
        FCB    $0A,$0A,$00,$00,$0A,$0B,$0B,$10,$00,$04,$00 ; A84C  0 thrown backwards
        FCB    $0C,$0C,$00,$00,$0C,$0D,$0D,$10,$00,$04,$01 ; A857  1 thrown forwards
        FCB    $8A,$0A,$00,$00,$8A,$8B,$8B,$10,$00,$04,$02 ; A862  2 straight, mirrored; not used
        FCB    $8C,$0C,$00,$00,$8C,$8D,$8D,$10,$00,$04,$03 ; A86D  3 high, mirrored; not used
        FCB    $0C,$0C,$00,$00,$0C,$0D,$0D,$10,$00,$04,$01 ; A878  4 as 1
        FCB    $0A,$0A,$00,$00,$0A,$0B,$0B,$10,$00,$04,$00 ; A883  5 as 0
        FCB    $35,$06,$00,$00,$35,$8B,$8B,$20,$00,$04,$06 ; A88E  6 out of a hold: X speed 3.0 against the facing
        FCB    $35,$06,$00,$00,$35,$8B,$8B,$28,$00,$04,$06 ; A899  7 the same, 8 pixels higher

* Stub for b1:5EDE: bounce at walls, on the floor bounce or go to state 5 (lying). In: X object. The carry is not used by the caller.
obj_knocked_land
        JSR    bank1_push               ; A8A4 bdfda0
        JSR    v_knockback_bounce       ; A8A7 bd4030
        PSHS   CC                       ; A8AA 3401
        JSR    bank1_pop                ; A8AC bdfdb2
        PULS   CC,PC                    ; A8AF 3581

* Reaction 8: death on the ground, stub for b1:420B; pops the registers saved at $A6CF
obj_knocked_death
        JSR    bank1_push               ; A8B1 bdfda0
        JSR    v_react8_death           ; A8B4 bd406c
        JSR    bank1_pop                ; A8B7 bdfdb2
        PULS   A,B,X,Y,U,PC             ; A8BA 35f6

* Stub for b5:6730: player X picks up, kicks or is hit by the item he touches
player_touch_item
        JSR    bank5_or                 ; A8BC bdfc82
        JSR    v_player_item_contact    ; A8BF bd4060
        JSR    bank0_select             ; A8C2 bdfc8f
        RTS                             ; A8C5 39

* Reaction 9: two pictures of 3 frames and back to state 0, stub for b1:42D1; pops the registers saved at $A6CF. Not seen in play:
* needs a player's kick (pose $1F or $3A) into the guard picture $26 of type 2 (attack 3).
obj_knocked_stagger
        JSR    bank1_push               ; A8C6 bdfda0
        JSR    v_react9_two_poses       ; A8C9 bd40a2
        JSR    bank1_pop                ; A8CC bdfdb2
        PULS   A,B,X,Y,U,PC             ; A8CF 35f6

* Stub for b5:6DD0: kills player X when the BCD timer at $0E5D is 0
player_time_over_stub
        JSR    bank5_or                 ; A8D1 bdfc82
        JSR    v_player_time_over       ; A8D4 bd40ba
        JSR    bank0_select             ; A8D7 bdfc8f
        RTS                             ; A8DA 39
