* enemies - starts at $90AF

* ---- update_enemies: contacts, hazards, boss attack, then each actor slot
* Slot = two $20-byte sprites; offsets from slot base (X = base+$10):
* +0 active, +1 state, +3 boss sub-state, +4/5 x, +6/7 height, +8 code, +9 colour,
* +D facing/direction (0 right, 1 down-hop, 2 left, 3 high jump), +E x speed, +10 y speed,
* +12 AI route, +13 attack style (boss: $0A+stage), +14 type, +15 floor height,
* +16/17 walk target (x, level), +18 hit flags, +19 spin frame / target x, +1A timer,
* +1C saved state. +$20.. is the second sprite; +$38 is a second hit-flag byte.
* States: 0 walk, 1 jump, 2 fall, 3 attack in air, 4/5 knocked out, 6 slide, 7 emerging,
* $10-$13 short timed poses.
update_enemies
        JSR    check_enemy_player_hits  ; 90AF bd992b
        JSR    update_hazards           ; 90B2 bd920f
        LDA    <boss_round              ; 90B5 9698
        CMPA   #$01                     ; 90B7 8101  boss fight only: test boss attack against the player
        BNE    loc_90BE                 ; 90B9 2603
        JSR    check_boss_attack_hit    ; 90BB bd9a42
loc_90BE
        LDX    #enemy_ix                ; 90BE 8e31b0
        LDB    #$04                     ; 90C1 c604
        LDA    <boss_round              ; 90C3 9698
        BNE    enemy_update_loop        ; 90C5 2602
        LDB    #$05                     ; 90C7 c605  5 slots normally, 4 in a boss fight (the 4th is the boss body)
enemy_update_loop
        LDA    <<-$10,X                 ; 90C9 a610
        BEQ    enemy_update_next        ; 90CB 2738
        LDA    <<-$0F,X                 ; 90CD a611
        CMPA   #$04                     ; 90CF 8104  state 4: knocked flying
        BNE    loc_90DC                 ; 90D1 2609
        STB    <slot_loop_count         ; 90D3 d75f
        JSR    actor_knocked_out        ; 90D5 bd95b1
        LDB    <slot_loop_count         ; 90D8 d65f
        BRA    enemy_update_next        ; 90DA 2029
loc_90DC
        CMPA   #$10                     ; 90DC 8110  states $10+ are timed poses
        BCC    enemy_timed_pose         ; 90DE 242e
        CMPA   #$07                     ; 90E0 8107  states 7-$0F are not updated here
        BCC    enemy_update_next        ; 90E2 2421
        CMPA   #$05                     ; 90E4 8105  state 5: knocked in an arc
        BNE    loc_90F1                 ; 90E6 2609
        STB    <slot_loop_count         ; 90E8 d75f
        JSR    actor_knocked_out        ; 90EA bd95b1
        LDB    <slot_loop_count         ; 90ED d65f
        BRA    enemy_update_next        ; 90EF 2014
loc_90F1
        CMPA   #$06                     ; 90F1 8106  state 6
        BNE    loc_90FE                 ; 90F3 2609
        STB    <slot_loop_count         ; 90F5 d75f
        JSR    actor_slide              ; 90F7 bd96b7
        LDB    <slot_loop_count         ; 90FA d65f
        BRA    enemy_update_next        ; 90FC 2007
loc_90FE
        STB    <slot_loop_count         ; 90FE d75f
        JSR    update_actor             ; 9100 bd9194
        LDB    <slot_loop_count         ; 9103 d65f
enemy_update_next
        LEAX   <$40,X                   ; 9105 308840
        DECB                            ; 9108 5a
        LBNE   enemy_update_loop        ; 9109 1026ffbc
loc_910D
        RTS                             ; 910D 39
enemy_timed_pose
        PSHS   B                        ; 910E 3404
        LDA    <<8,X                    ; 9110 a608
        ANDA   #$C0                     ; 9112 84c0
        BNE    loc_911A                 ; 9114 2604  a hit ends the pose immediately
        DEC    <<$0A,X                  ; 9116 6a0a
        BNE    loc_9128                 ; 9118 260e
loc_911A
        LDA    <<-$0F,X                 ; 911A a611
        SUBA   #$10                     ; 911C 8010
        LSLA                            ; 911E 48
        LDU    #enemy_attack_state_tbl  ; 911F cedf87  table of pose-end handlers for states $10-$13
        JSR    [A,U]                    ; 9122 add6
        LDA    <<$0C,X                  ; 9124 a60c  restore the saved state
        STA    <<-$0F,X                 ; 9126 a711
loc_9128
        LDA    <<-$0F,X                 ; 9128 a611
        CMPA   #$10                     ; 912A 8110  only state $10 animates while waiting
        BNE    loc_913C                 ; 912C 260e
        LDA    <<4,X                    ; 912E a604
        CMPA   #$0A                     ; 9130 810a  types $0A+ are bosses (4-sprite animation)
        BCC    loc_9139                 ; 9132 2405
        JSR    step_anim_2sprite        ; 9134 bd662a
        BRA    loc_913C                 ; 9137 2003
loc_9139
        JSR    step_anim_4sprite        ; 9139 bd6655
loc_913C
        PULS   B                        ; 913C 3504
        BRA    enemy_update_next        ; 913E 20c5

* ---- state $10 end: activate the linked object (pointer at +$36) if on screen
pose_end_launch_object
        LDU    <$26,X                   ; 9140 ee8826
        LDA    <<6,U                    ; 9143 a646
        BEQ    pose_end_turn            ; 9145 2712
        CLR    <<6,U                    ; 9147 6f46
        LDA    <<-$0C,U                 ; 9149 a654
        ADDA   #$10                     ; 914B 8b10
        CMPA   #$20                     ; 914D 8120
        BCS    pose_end_turn            ; 914F 2508
        INC    <<-$10,U                 ; 9151 6c50
        JSR    set_anim_from_state      ; 9153 bd660f
        JSR    snd_sfx_16               ; 9156 bdaf1d

* ---- state $11 end: turn pause before a jump, nothing to do
pose_end_turn
        RTS                             ; 9159 39

* ---- state $12 end: jump-kick wind-up done; set kick pose (type 7 has its own)
pose_end_jump_kick
        LDA    #$01                     ; 915A 8601
        LDB    <<4,X                    ; 915C e604
        CMPB   #$07                     ; 915E c107
        BNE    loc_9164                 ; 9160 2602
        LDA    #$03                     ; 9162 8603
loc_9164
        LDB    <<-3,X                   ; 9164 e61d
        JSR    set_anim                 ; 9166 bd6613
        JSR    move_attack_pose         ; 9169 bd98d7
        RTS                             ; 916C 39

* ---- state $13 end: flying-kick wind-up done; kick pose and lift off the floor
pose_end_flying_kick
        LDA    #$02                     ; 916D 8602
        LDB    <<4,X                    ; 916F e604
        CMPB   #$07                     ; 9171 c107
        BNE    loc_9177                 ; 9173 2602
        LDA    #$04                     ; 9175 8604
loc_9177
        LDB    <<-3,X                   ; 9177 e61d
        JSR    set_anim                 ; 9179 bd6613
        LDA    <<-$0A,X                 ; 917C a616
        LDB    <difficulty              ; 917E d67c
        CMPB   #$10                     ; 9180 c110  from difficulty $10 the kick starts higher on every other frame
        BCS    loc_918C                 ; 9182 2508
        LDB    <frame_count_lo          ; 9184 d620
        ANDB   #$01                     ; 9186 c401
        BNE    loc_918C                 ; 9188 2602
        ADDA   #$10                     ; 918A 8b10
loc_918C
        ADDA   #$08                     ; 918C 8b08
        STA    <<-$0A,X                 ; 918E a716
        JSR    move_attack_pose         ; 9190 bd98d7
        RTS                             ; 9193 39

* ---- update_actor: regular enemy, or boss body when +$13 >= $0A
update_actor
        LDA    <<3,X                    ; 9194 a603
        CMPA   #$0A                     ; 9196 810a
        BCS    update_enemy             ; 9198 2525
        LDA    <$31,X                   ; 919A a68831  X+$31 here is boss_state
        CMPA   #$07                     ; 919D 8107  state 7: boss hurt
        LBEQ   boss_st_hurt             ; 919F 10270d65
        CMPA   #$08                     ; 91A3 8108  state 8: boss defeated
        LBEQ   run_boss_state           ; 91A5 10270bc2
        JSR    update_boss_logic        ; 91A9 bd9d60
        LDX    #boss_body_ix            ; 91AC 8e3270
        LDA    <$32,X                   ; 91AF a68832  boss_in_range: stand and attack instead of walking
        LBNE   loc_910D                 ; 91B2 1026ff57
        JSR    move_actor               ; 91B6 bd91c2
        JSR    place_boss_sprites       ; 91B9 bd9bea
        JMP    step_anim_4sprite        ; 91BC 7e6655
update_enemy
        JSR    step_anim_2sprite        ; 91BF bd662a

* ---- move_actor: AI target, then walk (state 0) or airborne handling
move_actor
        JSR    check_target_reached     ; 91C2 bd96e4
        LDA    <<-$0F,X                 ; 91C5 a611
        LBNE   actor_airborne           ; 91C7 102600c3
        JSR    move_x_bounce            ; 91CB bd988c
        JSR    check_ledge              ; 91CE bd9907  walked off a ledge: hop off with x speed +-$100
        BCC    loc_91E6                 ; 91D1 2413
        LDU    #$0100                   ; 91D3 ce0100
        LDA    <<-3,X                   ; 91D6 a61d
        BEQ    loc_91DD                 ; 91D8 2703
        LDU    #$FF00                   ; 91DA ceff00  constant -$0100, not an address
loc_91DD
        STU    <<-2,X                   ; 91DD ef1e
        LDU    #$0280                   ; 91DF ce0280
        STU    ,X                       ; 91E2 ef84
        BRA    loc_920E                 ; 91E4 2028
loc_91E6
        JSR    check_attack             ; 91E6 bd9325  may start an attack (carry set)
        BCS    loc_920E                 ; 91E9 2523
        JSR    choose_direction         ; 91EB bd9714
        CMPB   <<-3,X                   ; 91EE e11d
        BEQ    loc_920E                 ; 91F0 271c
        STB    <<-3,X                   ; 91F2 e71d
        JSR    set_anim_from_state      ; 91F4 bd660f
        JSR    set_velocity_for_dir     ; 91F7 bd984f
        LDB    <<-3,X                   ; 91FA e61d
        BITB   #$01                     ; 91FC c501  new direction is vertical: state 1 after a $10-frame pause (state $11)
        BEQ    loc_920E                 ; 91FE 270e
        INC    <<-$0F,X                 ; 9200 6c11
        LDA    <<-$0F,X                 ; 9202 a611
        STA    <<$0C,X                  ; 9204 a70c
        LDA    #$10                     ; 9206 8610
        STA    <<$0A,X                  ; 9208 a70a
        LDA    #$11                     ; 920A 8611
        STA    <<-$0F,X                 ; 920C a711
loc_920E
        RTS                             ; 920E 39

* ---- update_hazards: records $3320 and $3340. Type 8 flies a wave and, when over the
* player, releases the next record; type 9 is carried until released, then falls.
update_hazards
        LDA    <boss_round              ; 920F 9698
        BNE    loc_9217                 ; 9211 2604
        LDA    <enemies_left            ; 9213 9687
        BEQ    loc_9265                 ; 9215 274e
loc_9217
        LDX    #hazard_ix               ; 9217 8e3330
        LDB    #$02                     ; 921A c602
hazard_loop
        LDA    <<-$10,X                 ; 921C a610
        BEQ    hazard_next              ; 921E 273f
        LDA    <<-$0C,X                 ; 9220 a614
        ADDA   #$08                     ; 9222 8b08
        CMPA   #$10                     ; 9224 8110  remove when it reaches the screen edge
        BCC    loc_922F                 ; 9226 2407
        CLRA                            ; 9228 4f
        STA    <<-$10,X                 ; 9229 a710
        STA    <<-$0F,X                 ; 922B a711
        BRA    hazard_next              ; 922D 2030
loc_922F
        LDA    <<4,X                    ; 922F a604
        CMPA   #$09                     ; 9231 8109
        BEQ    update_dropped_object    ; 9233 2731
        CMPA   #$08                     ; 9235 8108
        BNE    hazard_next              ; 9237 2626
        LDA    <<-$0F,X                 ; 9239 a611  state non-zero: still carrying
        BEQ    loc_9255                 ; 923B 2718
        LDA    <<-$0C,X                 ; 923D a614
        ADDA   #$18                     ; 923F 8b18
        CMPA   #$30                     ; 9241 8130
        BCS    loc_9255                 ; 9243 2510
        LDA    pl_x                     ; 9245 b63104  release when within 8 of the player's x
        SUBA   <<-$0C,X                 ; 9248 a014
        ADDA   #$08                     ; 924A 8b08
        CMPA   #$10                     ; 924C 8110
        BHI    loc_9255                 ; 924E 2205
        CLR    <<-$0F,X                 ; 9250 6f11
        INC    <$11,X                   ; 9252 6c8811  set the state of the other record: it starts falling
loc_9255
        STB    <slot_loop_count         ; 9255 d75f
        JSR    step_anim_1sprite        ; 9257 bd6694
        JSR    update_wave_flight       ; 925A bd9cd6
        LDB    <slot_loop_count         ; 925D d65f
hazard_next
        LEAX   <$20,X                   ; 925F 308820
        DECB                            ; 9262 5a
        BNE    hazard_loop              ; 9263 26b7
loc_9265
        RTS                             ; 9265 39
update_dropped_object
        LDA    <<9,X                    ; 9266 a609
        BNE    loc_928D                 ; 9268 2623
        LDA    <<-$0F,X                 ; 926A a611
        BNE    loc_927C                 ; 926C 260e
        LDA    <-$2C,X                  ; 926E a688d4  state 0: follow the carrier record, 12 below it
        STA    <<-$0C,X                 ; 9271 a714
        LDA    <-$2A,X                  ; 9273 a688d6
        SUBA   #$0C                     ; 9276 800c
        STA    <<-$0A,X                 ; 9278 a716
        BRA    loc_928D                 ; 927A 2011
loc_927C
        JSR    step_anim_1sprite        ; 927C bd6694
        LDD    <<-$0A,X                 ; 927F ec16
        ADDD   ,X                       ; 9281 e384
        STD    <<-$0A,X                 ; 9283 ed16
        CMPA   #$08                     ; 9285 8108  gone when it reaches the bottom
        BHI    loc_928D                 ; 9287 2204
        CLR    <<-$10,X                 ; 9289 6f10
        CLR    <<-$0F,X                 ; 928B 6f11
loc_928D
        RTS                             ; 928D 39
actor_airborne
        LDA    <<-$0F,X                 ; 928E a611
        CMPA   #$03                     ; 9290 8103  state 3: attack flight, by attack style
        LBEQ   actor_attack_air         ; 9292 102701ef
        JSR    move_x_bounce            ; 9296 bd988c
        LDD    <<-$0A,X                 ; 9299 ec16
        ADDD   ,X                       ; 929B e384
        STD    <<-$0A,X                 ; 929D ed16
        ADDA   #$10                     ; 929F 8b10
        STD    <$16,X                   ; 92A1 ed8816
        CMPA   #$F8                     ; 92A4 81f8  fell out of the bottom: relaunch upward from height 0
        BLS    loc_92D2                 ; 92A6 232a
        LDD    #$0400                   ; 92A8 cc0400
        STD    ,X                       ; 92AB ed84
        CLR    <<-$0A,X                 ; 92AD 6f16
        LDA    #$10                     ; 92AF 8610
        STA    <$16,X                   ; 92B1 a78816
        LDD    <<-2,X                   ; 92B4 ec1e
        BNE    loc_92C8                 ; 92B6 2610
        LDA    <<-$0C,X                 ; 92B8 a614
        CMPA   #$80                     ; 92BA 8180
        BHI    loc_92C3                 ; 92BC 2205
        LDD    #$0100                   ; 92BE cc0100
        BRA    loc_92C6                 ; 92C1 2003
loc_92C3
        LDD    #$FF00                   ; 92C3 ccff00
loc_92C6
        STD    <<-2,X                   ; 92C6 ed1e
loc_92C8
        LDA    #$20                     ; 92C8 8620
        STA    <<5,X                    ; 92CA a705
        LDA    #$02                     ; 92CC 8602
        STA    <<-$0F,X                 ; 92CE a711
        BRA    loc_9324                 ; 92D0 2052
loc_92D2
        LDD    ,X                       ; 92D2 ec84  gravity: -$30 rising, -$38 falling, terminal speed -$400
        BMI    loc_92DB                 ; 92D4 2b05
        SUBD   #$0030                   ; 92D6 830030
        BRA    loc_92E7                 ; 92D9 200c
loc_92DB
        SUBD   #$0038                   ; 92DB 830038
        CMPD   #$FC00                   ; 92DE 1083fc00
        BCC    loc_92E7                 ; 92E2 2403
        LDD    #$FC00                   ; 92E4 ccfc00
loc_92E7
        STD    ,X                       ; 92E7 ed84
        BEQ    loc_92ED                 ; 92E9 2702
        BPL    loc_9324                 ; 92EB 2a37
loc_92ED
        JSR    find_floor_for_object    ; 92ED bdafd7  landing test against the platform list
        BCC    loc_9324                 ; 92F0 2432
        LDB    <<-$0F,X                 ; 92F2 e611
        CMPB   #$01                     ; 92F4 c101  state 1 going down (direction 1) passes through its own floor
        BNE    actor_land               ; 92F6 260a
        CMPA   <<5,X                    ; 92F8 a105
        BNE    actor_land               ; 92FA 2606
        LDB    <<-3,X                   ; 92FC e61d
        CMPB   #$01                     ; 92FE c101
        BEQ    loc_9324                 ; 9300 2722
actor_land
        STA    <<-$0A,X                 ; 9302 a716
        STA    <<5,X                    ; 9304 a705
        ADDA   #$10                     ; 9306 8b10
        STA    <$16,X                   ; 9308 a78816
        LDD    #$0000                   ; 930B cc0000
        STD    ,X                       ; 930E ed84
        STA    <<-$0F,X                 ; 9310 a711
        LDB    <<-2,X                   ; 9312 e61e
        BPL    loc_9318                 ; 9314 2a02
        LDA    #$02                     ; 9316 8602
loc_9318
        CMPA   <<-3,X                   ; 9318 a11d
        BEQ    loc_9324                 ; 931A 2708
        STA    <<-3,X                   ; 931C a71d
        JSR    set_anim_from_state      ; 931E bd660f
        JMP    set_velocity_for_dir     ; 9321 7e984f
loc_9324
        RTS                             ; 9324 39

* ---- check_attack: none near screen edges or for bosses; dispatch on attack style +$13.
* tmp_50 = attack period from the difficulty record. Carry set = attack started.
check_attack
        LDA    <<-$0C,X                 ; 9325 a614
        ADDA   #$18                     ; 9327 8b18
        CMPA   #$30                     ; 9329 8130
        BCS    attack_none              ; 932B 2519
        JSR    get_difficulty_record    ; 932D bd9d4f
        LDA    <<3,U                    ; 9330 a643
        STA    <tmp_50                  ; 9332 9750
        LDA    <<4,X                    ; 9334 a604
        CMPA   #$0A                     ; 9336 810a
        BCC    attack_none              ; 9338 240c
        LDA    <<3,X                    ; 933A a603
        CMPA   #$06                     ; 933C 8106
        BHI    attack_none              ; 933E 2206
        LSLA                            ; 9340 48
        LDU    #enemy_attack_check_tbl  ; 9341 cedf8f  table of attack styles 0..6
        JMP    [A,U]                    ; 9344 6ed6

* ---- attack style 0: never attacks
attack_none
        CLRA                            ; 9346 4f
        RTS                             ; 9347 39

* ---- style 1: jump kick when the period elapses, or player level and about $50 ahead
attack_jump_kick_level
        INC    <<$0D,X                  ; 9348 6c0d  attack counter
        LDB    <<$0D,X                  ; 934A e60d
        CMPB   <tmp_50                  ; 934C d150
        BEQ    start_jump_kick          ; 934E 271a
        LDA    pl_y                     ; 9350 b63106
        CMPA   <<-$0A,X                 ; 9353 a116
        BNE    loc_9399                 ; 9355 2642
        LDA    <<-3,X                   ; 9357 a61d
        BEQ    loc_935F                 ; 9359 2704
        LDA    #$50                     ; 935B 8650
        BRA    loc_9361                 ; 935D 2002
loc_935F
        LDA    #$B0                     ; 935F 86b0
loc_9361
        ADDA   pl_x                     ; 9361 bb3104
        SUBA   <<-$0C,X                 ; 9364 a014
        CMPA   #$10                     ; 9366 8110
        BCC    loc_9399                 ; 9368 242f
start_jump_kick
        CLR    <<$0D,X                  ; 936A 6f0d
        LDB    #$03                     ; 936C c603
        STB    <<-$0F,X                 ; 936E e711
        LDD    #$0380                   ; 9370 cc0380
        STD    ,X                       ; 9373 ed84
        LDA    <<-3,X                   ; 9375 a61d
        BEQ    loc_937E                 ; 9377 2705
        LDD    #$FE00                   ; 9379 ccfe00
        BRA    loc_9381                 ; 937C 2003
loc_937E
        LDD    #$0200                   ; 937E cc0200
loc_9381
        STD    <<-2,X                   ; 9381 ed1e
        LDA    <<-$0F,X                 ; 9383 a611
        STA    <<$0C,X                  ; 9385 a70c
        LDA    #$12                     ; 9387 8612
        STA    <<-$0F,X                 ; 9389 a711
        LDA    #$10                     ; 938B 8610
        STA    <<$0A,X                  ; 938D a70a
        LDD    #$554E                   ; 938F cc554e  wind-up sprite codes for both halves
        STA    <<-8,X                   ; 9392 a718
        STB    <$18,X                   ; 9394 e78818
        COMA                            ; 9397 43
        RTS                             ; 9398 39
loc_9399
        CLRA                            ; 9399 4f
        RTS                             ; 939A 39

* ---- styles 2 and 4: flying kick when period elapses, or player level and about $40 ahead
attack_flying_kick
        INC    <<$0D,X                  ; 939B 6c0d
        LDB    <<$0D,X                  ; 939D e60d
        CMPB   <tmp_50                  ; 939F d150
        BEQ    start_flying_kick        ; 93A1 271a
        LDA    pl_y                     ; 93A3 b63106
        CMPA   <<-$0A,X                 ; 93A6 a116
        BNE    loc_93EF                 ; 93A8 2645
        LDA    <<-3,X                   ; 93AA a61d
        BEQ    loc_93B2                 ; 93AC 2704
        LDA    #$40                     ; 93AE 8640
        BRA    loc_93B4                 ; 93B0 2002
loc_93B2
        LDA    #$C0                     ; 93B2 86c0
loc_93B4
        ADDA   pl_x                     ; 93B4 bb3104
        SUBA   <<-$0C,X                 ; 93B7 a014
        CMPA   #$10                     ; 93B9 8110
        BCC    loc_93EF                 ; 93BB 2432
start_flying_kick
        CLR    <<$0D,X                  ; 93BD 6f0d
        LDB    #$03                     ; 93BF c603
        STB    <<-$0F,X                 ; 93C1 e711
        LDB    <<-$0C,X                 ; 93C3 e614
        LDA    <<-3,X                   ; 93C5 a61d
        BEQ    loc_93D0                 ; 93C7 2707
        LDU    #$FE00                   ; 93C9 cefe00  constant -$0200, not an address
        SUBB   #$40                     ; 93CC c040
        BRA    loc_93D5                 ; 93CE 2005
loc_93D0
        LDU    #$0200                   ; 93D0 ce0200
        ADDB   #$40                     ; 93D3 cb40
loc_93D5
        STU    <<-2,X                   ; 93D5 ef1e
        STB    <<9,X                    ; 93D7 e709  x where the flight ends
        LDA    <<-$0F,X                 ; 93D9 a611
        STA    <<$0C,X                  ; 93DB a70c
        LDA    #$13                     ; 93DD 8613
        STA    <<-$0F,X                 ; 93DF a711
        LDA    #$10                     ; 93E1 8610
        STA    <<$0A,X                  ; 93E3 a70a
        LDD    #$554E                   ; 93E5 cc554e
        STA    <<-8,X                   ; 93E8 a718
        STB    <$18,X                   ; 93EA e78818
        COMA                            ; 93ED 43
        RTS                             ; 93EE 39
loc_93EF
        CLRA                            ; 93EF 4f
        RTS                             ; 93F0 39

* ---- style 3: jump kick like style 1 but without the same-level condition
attack_jump_kick_any
        INC    <<$0D,X                  ; 93F1 6c0d
        LDB    <<$0D,X                  ; 93F3 e60d
        CMPB   <tmp_50                  ; 93F5 d150
        BEQ    start_jump_kick_any      ; 93F7 2713
        LDA    <<-3,X                   ; 93F9 a61d
        BEQ    loc_9401                 ; 93FB 2704
        LDA    #$50                     ; 93FD 8650
        BRA    loc_9403                 ; 93FF 2002
loc_9401
        LDA    #$B0                     ; 9401 86b0
loc_9403
        ADDA   pl_x                     ; 9403 bb3104
        SUBA   <<-$0C,X                 ; 9406 a014
        CMPA   #$10                     ; 9408 8110
        BCC    loc_943B                 ; 940A 242f
start_jump_kick_any
        CLR    <<$0D,X                  ; 940C 6f0d
        LDB    #$03                     ; 940E c603
        STB    <<-$0F,X                 ; 9410 e711
        LDD    #$0380                   ; 9412 cc0380
        STD    ,X                       ; 9415 ed84
        LDA    <<-3,X                   ; 9417 a61d
        BEQ    loc_9420                 ; 9419 2705
        LDD    #$FE00                   ; 941B ccfe00
        BRA    loc_9423                 ; 941E 2003
loc_9420
        LDD    #$0200                   ; 9420 cc0200
loc_9423
        STD    <<-2,X                   ; 9423 ed1e
        LDA    <<-$0F,X                 ; 9425 a611
        STA    <<$0C,X                  ; 9427 a70c
        LDA    #$12                     ; 9429 8612
        STA    <<-$0F,X                 ; 942B a711
        LDA    #$10                     ; 942D 8610
        STA    <<$0A,X                  ; 942F a70a
        LDD    #$554E                   ; 9431 cc554e
        STA    <<-8,X                   ; 9434 a718
        STB    <$18,X                   ; 9436 e78818
        COMA                            ; 9439 43
        RTS                             ; 943A 39
loc_943B
        CLRA                            ; 943B 4f
        RTS                             ; 943C 39

* ---- style 5: running charge (state 3 at once, faster x speed)
attack_charge
        INC    <<$0D,X                  ; 943D 6c0d
        LDB    <<$0D,X                  ; 943F e60d
        CMPB   <tmp_50                  ; 9441 d150
        BEQ    start_charge             ; 9443 271a
        LDA    pl_y                     ; 9445 b63106
        CMPA   <<-$0A,X                 ; 9448 a116
        BNE    loc_9481                 ; 944A 2635
        LDA    <<-3,X                   ; 944C a61d
        BEQ    loc_9454                 ; 944E 2704
        LDA    #$40                     ; 9450 8640
        BRA    loc_9456                 ; 9452 2002
loc_9454
        LDA    #$C0                     ; 9454 86c0
loc_9456
        ADDA   pl_x                     ; 9456 bb3104
        SUBA   <<-$0C,X                 ; 9459 a014
        CMPA   #$10                     ; 945B 8110
        BCC    loc_9481                 ; 945D 2422
start_charge
        CLR    <<$0D,X                  ; 945F 6f0d
        LDB    #$03                     ; 9461 c603
        STB    <<-$0F,X                 ; 9463 e711
        LDB    <<-$0C,X                 ; 9465 e614
        LDA    <<-3,X                   ; 9467 a61d
        BEQ    loc_9472                 ; 9469 2707
        LDU    #$FF00                   ; 946B ceff00  constant -$0100, not an address
        SUBB   #$40                     ; 946E c040
        BRA    loc_9477                 ; 9470 2005
loc_9472
        LDU    #$0100                   ; 9472 ce0100
        ADDB   #$40                     ; 9475 cb40
loc_9477
        STB    <<9,X                    ; 9477 e709
        TFR    U,D                      ; 9479 1f30
        ADDD   <<-2,X                   ; 947B e31e
        STD    <<-2,X                   ; 947D ed1e
        COMA                            ; 947F 43
        RTS                             ; 9480 39
loc_9481
        CLRA                            ; 9481 4f
        RTS                             ; 9482 39

* ---- style 6: never attacks on the ground
attack_never
        CLRA                            ; 9483 4f
        RTS                             ; 9484 39
actor_attack_air
        LDA    <<3,X                    ; 9485 a603
        CMPA   #$06                     ; 9487 8106
        BHI    air_rts                  ; 9489 2206
        LSLA                            ; 948B 48
        LDU    #enemy_air_update_tbl    ; 948C cedf9d  table of attack flight handlers by style
        JMP    [A,U]                    ; 948F 6ed6

air_rts RTS                             ; 9491 39

* ---- jump kick arc: land on the first platform under it, or at once near the screen edge
air_jump_kick
        JSR    move_attack_pose         ; 9492 bd98d7
        LDA    <<-$0A,X                 ; 9495 a616
        LDB    <<-$0C,X                 ; 9497 e614
        ADDB   #$10                     ; 9499 cb10
        CMPB   #$20                     ; 949B c120
        BCS    loc_94BF                 ; 949D 2520
        LDD    ,X                       ; 949F ec84
        BMI    loc_94A8                 ; 94A1 2b05
        SUBD   #$0030                   ; 94A3 830030
        BRA    loc_94B4                 ; 94A6 200c
loc_94A8
        SUBD   #$0038                   ; 94A8 830038
        CMPD   #$FC00                   ; 94AB 1083fc00
        BCC    loc_94B4                 ; 94AF 2403
        LDD    #$FC00                   ; 94B1 ccfc00
loc_94B4
        STD    ,X                       ; 94B4 ed84
        BPL    loc_94E0                 ; 94B6 2a28
        JSR    find_floor_for_object    ; 94B8 bdafd7
        BCC    loc_94E0                 ; 94BB 2423
        STA    <<5,X                    ; 94BD a705
loc_94BF
        STA    <<-$0A,X                 ; 94BF a716
        ADDA   #$10                     ; 94C1 8b10
        STA    <$16,X                   ; 94C3 a78816
        LDA    <<-$0C,X                 ; 94C6 a614
        STA    <$14,X                   ; 94C8 a78814
        LDD    #$0000                   ; 94CB cc0000
        STD    ,X                       ; 94CE ed84
        STA    <<-$0F,X                 ; 94D0 a711
        LDB    <<-2,X                   ; 94D2 e61e
        BPL    loc_94D8                 ; 94D4 2a02
        LDA    #$02                     ; 94D6 8602
loc_94D8
        STA    <<-3,X                   ; 94D8 a71d
        JSR    set_anim_from_state      ; 94DA bd660f
        JMP    set_velocity_for_dir     ; 94DD 7e984f
loc_94E0
        RTS                             ; 94E0 39

* ---- flying kick: level flight until the target x, then drop to the stored floor
air_flying_kick
        JSR    move_attack_pose         ; 94E1 bd98d7
        LDA    <<-$0C,X                 ; 94E4 a614
        ADDA   #$10                     ; 94E6 8b10
        CMPA   #$20                     ; 94E8 8120
        BCS    loc_94FA                 ; 94EA 250e
        LDA    <<9,X                    ; 94EC a609
        SUBA   <<-$0C,X                 ; 94EE a014
        ADDA   #$08                     ; 94F0 8b08
        CMPA   #$10                     ; 94F2 8110
        BCC    loc_951B                 ; 94F4 2425
        LDA    <<5,X                    ; 94F6 a605
        STA    <<-$0A,X                 ; 94F8 a716
loc_94FA
        LDA    <<-$0A,X                 ; 94FA a616
        ADDA   #$10                     ; 94FC 8b10
        STA    <$16,X                   ; 94FE a78816
        LDA    <<-$0C,X                 ; 9501 a614
        STA    <$14,X                   ; 9503 a78814
        LDD    #$0000                   ; 9506 cc0000
        STD    ,X                       ; 9509 ed84
        STA    <<-$0F,X                 ; 950B a711
        LDB    <<-2,X                   ; 950D e61e
        BPL    loc_9513                 ; 950F 2a02
        LDA    #$02                     ; 9511 8602
loc_9513
        STA    <<-3,X                   ; 9513 a71d
        JSR    set_anim_from_state      ; 9515 bd660f
        JMP    set_velocity_for_dir     ; 9518 7e984f
loc_951B
        RTS                             ; 951B 39

* ---- jump kick that only lands on the ground floor, except every 16th frame
air_jump_kick_deep
        JSR    move_attack_pose         ; 951C bd98d7
        LDA    <<-$0A,X                 ; 951F a616
        LDB    <<-$0C,X                 ; 9521 e614
        ADDB   #$10                     ; 9523 cb10
        CMPB   #$20                     ; 9525 c120
        BCS    loc_9553                 ; 9527 252a
        LDD    ,X                       ; 9529 ec84
        BMI    loc_9532                 ; 952B 2b05
        SUBD   #$0030                   ; 952D 830030
        BRA    loc_953E                 ; 9530 200c
loc_9532
        SUBD   #$0038                   ; 9532 830038
        CMPD   #$FC00                   ; 9535 1083fc00
        BCC    loc_953E                 ; 9539 2403
        LDD    #$FC00                   ; 953B ccfc00
loc_953E
        STD    ,X                       ; 953E ed84
        BPL    loc_9574                 ; 9540 2a32
        JSR    find_floor_for_object    ; 9542 bdafd7
        BCC    loc_9574                 ; 9545 242d
        LDB    <frame_count_lo          ; 9547 d620
        ANDB   #$0F                     ; 9549 c40f
        BEQ    loc_9551                 ; 954B 2704
        CMPA   #$20                     ; 954D 8120
        BNE    loc_9574                 ; 954F 2623
loc_9551
        STA    <<5,X                    ; 9551 a705
loc_9553
        STA    <<-$0A,X                 ; 9553 a716
        ADDA   #$10                     ; 9555 8b10
        STA    <$16,X                   ; 9557 a78816
        LDA    <<-$0C,X                 ; 955A a614
        STA    <$14,X                   ; 955C a78814
        LDD    #$0000                   ; 955F cc0000
        STD    ,X                       ; 9562 ed84
        STA    <<-$0F,X                 ; 9564 a711
        LDB    <<-2,X                   ; 9566 e61e
        BPL    loc_956C                 ; 9568 2a02
        LDA    #$02                     ; 956A 8602
loc_956C
        STA    <<-3,X                   ; 956C a71d
        JSR    set_anim_from_state      ; 956E bd660f
        JMP    set_velocity_for_dir     ; 9571 7e984f
loc_9574
        RTS                             ; 9574 39

* ---- charge: run to the target x, hop off if it meets a ledge
air_charge
        JSR    move_x_bounce            ; 9575 bd988c
        JSR    check_ledge              ; 9578 bd9907
        BCC    loc_9590                 ; 957B 2413
        LDU    #$0100                   ; 957D ce0100
        LDA    <<-3,X                   ; 9580 a61d
        BEQ    loc_9587                 ; 9582 2703
        LDU    #$FF00                   ; 9584 ceff00
loc_9587
        STU    <<-2,X                   ; 9587 ef1e
        LDU    #$0280                   ; 9589 ce0280
        STU    ,X                       ; 958C ef84
        BRA    loc_959D                 ; 958E 200d
loc_9590
        LDA    <<9,X                    ; 9590 a609
        SUBA   <<-$0C,X                 ; 9592 a014
        ADDA   #$08                     ; 9594 8b08
        CMPA   #$10                     ; 9596 8110
        BCC    loc_95AD                 ; 9598 2413
        LDD    #$0000                   ; 959A cc0000
loc_959D
        STA    <<-$0F,X                 ; 959D a711  A becomes the new state: 0, or the facing value after a ledge hop
        LDB    <<-2,X                   ; 959F e61e
        BPL    loc_95A5                 ; 95A1 2a02
        LDA    #$02                     ; 95A3 8602
loc_95A5
        STA    <<-3,X                   ; 95A5 a71d
        JSR    set_anim_from_state      ; 95A7 bd660f
        JMP    set_velocity_for_dir     ; 95AA 7e984f
loc_95AD
        RTS                             ; 95AD 39

air_jump_kick_alias
        JMP    air_jump_kick            ; 95AE 7e9492

* ---- actor_knocked_out: spin every 4th frame, fly, remove at the screen edge
actor_knocked_out
        LDA    <<8,X                    ; 95B1 a608
        CMPA   #$FF                     ; 95B3 81ff  $FF in the hit flags: no spin
        BEQ    loc_960F                 ; 95B5 2758
        LDA    <frame_count_lo          ; 95B7 9620
        ANDA   #$03                     ; 95B9 8403
        BNE    loc_95CD                 ; 95BB 2610
        INC    <<9,X                    ; 95BD 6c09
        LDB    <<9,X                    ; 95BF e609
        ANDB   #$03                     ; 95C1 c403
        STB    <<9,X                    ; 95C3 e709
        LDA    <<9,X                    ; 95C5 a609
        LDU    #enemy_spin_frame_tbl    ; 95C7 cedfab  4 spin frames
        LSLA                            ; 95CA 48
        JSR    [A,U]                    ; 95CB add6
loc_95CD
        LDD    <<-$0A,X                 ; 95CD ec16
        ADDD   ,X                       ; 95CF e384
        STD    <<-$0A,X                 ; 95D1 ed16
        LDD    <$16,X                   ; 95D3 ec8816
        ADDD   ,X                       ; 95D6 e384
        STD    <$16,X                   ; 95D8 ed8816
        LDD    <<-$0C,X                 ; 95DB ec14
        ADDD   <<-2,X                   ; 95DD e31e
        STD    <<-$0C,X                 ; 95DF ed14
        LDD    <$14,X                   ; 95E1 ec8814
        ADDD   <<-2,X                   ; 95E4 e31e
        STD    <$14,X                   ; 95E6 ed8814
        LDA    <<-$0A,X                 ; 95E9 a616
        ADDA   #$08                     ; 95EB 8b08
        CMPA   #$10                     ; 95ED 8110
        BCS    loc_95F9                 ; 95EF 2508
        LDA    <<-$0C,X                 ; 95F1 a614
        ADDA   #$08                     ; 95F3 8b08
        CMPA   #$10                     ; 95F5 8110
        BHI    loc_960F                 ; 95F7 2216
loc_95F9
        CLR    <<-$10,X                 ; 95F9 6f10  remove both sprites
        CLR    <$10,X                   ; 95FB 6f8810
        CLR    <<-$0F,X                 ; 95FE 6f11
        CLR    <$11,X                   ; 9600 6f8811
        CLR    <<8,X                    ; 9603 6f08
        CLR    <$28,X                   ; 9605 6f8828
        PSHS   X                        ; 9608 3410
        JSR    assign_enemy_types       ; 960A bd7538  redistribute AI routes among remaining enemies
        PULS   X                        ; 960D 3510
loc_960F
        LDA    <<-$0F,X                 ; 960F a611
        CMPA   #$04                     ; 9611 8104  state 4 flies straight; state 5 also gets gravity
        BEQ    loc_962A                 ; 9613 2715
        LDD    ,X                       ; 9615 ec84
        CMPD   #$0400                   ; 9617 10830400
        BCS    loc_9625                 ; 961B 2508
        CMPD   #$F900                   ; 961D 1083f900
        BHI    loc_9625                 ; 9621 2202
        BRA    loc_962A                 ; 9623 2005
loc_9625
        ADDD   #$FFD0                   ; 9625 c3ffd0
        STD    ,X                       ; 9628 ed84
loc_962A
        RTS                             ; 962A 39

spin_frame_0
        LDD    <<-$0A,X                 ; 962B ec16
        ADDA   #$08                     ; 962D 8b08
        STD    <<-$0A,X                 ; 962F ed16
        STD    <$16,X                   ; 9631 ed8816
        LDD    <<-$0C,X                 ; 9634 ec14
        ADDA   #$08                     ; 9636 8b08
        STD    <<-$0C,X                 ; 9638 ed14
        SUBA   #$10                     ; 963A 8010
        STD    <$14,X                   ; 963C ed8814
        LDA    #$90                     ; 963F 8690
        LDB    <<-7,X                   ; 9641 e619
        ANDB   #$0F                     ; 9643 c40f
        STD    <<-8,X                   ; 9645 ed18
        LDA    #$98                     ; 9647 8698
        STD    <$18,X                   ; 9649 ed8818
        RTS                             ; 964C 39

spin_frame_1
        LDD    <<-$0A,X                 ; 964D ec16
        SUBA   #$08                     ; 964F 8008
        STD    <<-$0A,X                 ; 9651 ed16
        ADDA   #$10                     ; 9653 8b10
        STD    <$16,X                   ; 9655 ed8816
        LDD    <<-$0C,X                 ; 9658 ec14
        SUBA   #$08                     ; 965A 8008
        STD    <<-$0C,X                 ; 965C ed14
        STD    <$14,X                   ; 965E ed8814
        LDA    #$85                     ; 9661 8685
        LDB    <<-7,X                   ; 9663 e619
        ANDB   #$0F                     ; 9665 c40f
        ORB    #$40                     ; 9667 ca40
        STD    <<-8,X                   ; 9669 ed18
        LDA    #$8D                     ; 966B 868d
        STD    <$18,X                   ; 966D ed8818
        RTS                             ; 9670 39

spin_frame_2
        LDD    <<-$0A,X                 ; 9671 ec16
        ADDA   #$08                     ; 9673 8b08
        STD    <<-$0A,X                 ; 9675 ed16
        STD    <$16,X                   ; 9677 ed8816
        LDD    <<-$0C,X                 ; 967A ec14
        ADDA   #$08                     ; 967C 8b08
        STD    <<-$0C,X                 ; 967E ed14
        SUBA   #$10                     ; 9680 8010
        STD    <$14,X                   ; 9682 ed8814
        LDA    #$98                     ; 9685 8698
        LDB    <<-7,X                   ; 9687 e619
        ANDB   #$0F                     ; 9689 c40f
        ORB    #$80                     ; 968B ca80
        STD    <<-8,X                   ; 968D ed18
        LDA    #$90                     ; 968F 8690
        STD    <$18,X                   ; 9691 ed8818
        RTS                             ; 9694 39

spin_frame_3
        LDD    <<-$0A,X                 ; 9695 ec16
        SUBA   #$08                     ; 9697 8008
        STD    <<-$0A,X                 ; 9699 ed16
        ADDA   #$10                     ; 969B 8b10
        STD    <$16,X                   ; 969D ed8816
        LDD    <<-$0C,X                 ; 96A0 ec14
        SUBA   #$08                     ; 96A2 8008
        STD    <<-$0C,X                 ; 96A4 ed14
        STD    <$14,X                   ; 96A6 ed8814
        LDA    #$8D                     ; 96A9 868d
        LDB    <<-7,X                   ; 96AB e619
        ANDB   #$0F                     ; 96AD c40f
        STD    <<-8,X                   ; 96AF ed18
        LDA    #$85                     ; 96B1 8685
        STD    <$18,X                   ; 96B3 ed8818
        RTS                             ; 96B6 39

* ---- state 6: slide horizontally until near the target x
actor_slide
        LDD    <<-$0C,X                 ; 96B7 ec14
        ADDD   <<-2,X                   ; 96B9 e31e
        STD    <<-$0C,X                 ; 96BB ed14
        STD    <$14,X                   ; 96BD ed8814
        ADDA   #$10                     ; 96C0 8b10
        CMPA   #$20                     ; 96C2 8120
        BCS    loc_96D0                 ; 96C4 250a
        LDA    <<-$0C,X                 ; 96C6 a614
        SUBA   <<6,X                    ; 96C8 a006
        ADDA   #$08                     ; 96CA 8b08
        CMPA   #$10                     ; 96CC 8110
        BHI    loc_96E2                 ; 96CE 2212
loc_96D0
        INC    <<$0E,X                  ; 96D0 6c0e
        LDA    <<$0E,X                  ; 96D2 a60e
        CMPA   #$02                     ; 96D4 8102  after more than 2 arrivals it stays in state 6
        BHI    loc_96E3                 ; 96D6 220b
        CLR    <<-$0F,X                 ; 96D8 6f11
        CLR    <$11,X                   ; 96DA 6f8811
        CLR    <<8,X                    ; 96DD 6f08
        CLR    <$28,X                   ; 96DF 6f8828
loc_96E2
        RTS                             ; 96E2 39
loc_96E3
        RTS                             ; 96E3 39

* ---- check_target_reached: if near +$16/17, choose the next target for route +$12
check_target_reached
        LDD    <<6,X                    ; 96E4 ec06
        SUBA   <<-$0C,X                 ; 96E6 a014
        ADDA   #$08                     ; 96E8 8b08
        CMPA   #$10                     ; 96EA 8110
        BHI    loc_9713                 ; 96EC 2225
        SUBB   <<5,X                    ; 96EE e005
        BCS    loc_96F8                 ; 96F0 2506
        CMPB   #$28                     ; 96F2 c128
        BLS    loc_96F8                 ; 96F4 2302
        BRA    loc_9713                 ; 96F6 201b
loc_96F8
        LDU    #enemy_behaviour_remap   ; 96F8 cedfb3  remap swaps routes 6 and 7 after every arrival
        LDA    <<2,X                    ; 96FB a602
        ANDA   #$0F                     ; 96FD 840f
        CMPA   #$07                     ; 96FF 8107
        BLS    loc_9704                 ; 9701 2301
        CLRA                            ; 9703 4f
loc_9704
        LDA    A,U                      ; 9704 a6c6
        STA    <tmp_50                  ; 9706 9750
        LDA    <<2,X                    ; 9708 a602
        ANDA   #$F0                     ; 970A 84f0
        ORA    <tmp_50                  ; 970C 9a50
        STA    <<2,X                    ; 970E a702
        JSR    pick_new_target          ; 9710 bd977f
loc_9713
        RTS                             ; 9713 39

* ---- choose_direction: B = 0 right, 2 left, 1 hop down, 3 high jump
choose_direction
        LDB    <<-3,X                   ; 9714 e61d
        LDD    #$0000                   ; 9716 cc0000
        STD    <tmp_50                  ; 9719 dd50
        STA    <tmp_52                  ; 971B 9752
        LDA    <<6,X                    ; 971D a606
        SUBA   <<-$0C,X                 ; 971F a014
        BCC    loc_9728                 ; 9721 2405
        INC    <tmp_51                  ; 9723 0c51
        INC    <tmp_51                  ; 9725 0c51
        NEGA                            ; 9727 40
loc_9728
        STA    <tmp_50                  ; 9728 9750  |dx| to target
        LDA    <<7,X                    ; 972A a607
        SUBA   <<5,X                    ; 972C a005
        BCS    loc_973A                 ; 972E 250a
        CMPA   #$28                     ; 9730 8128  target within $28 of own level: walk
        BCS    loc_975B                 ; 9732 2527
        INC    <tmp_52                  ; 9734 0c52
        INC    <tmp_52                  ; 9736 0c52
        BRA    loc_973B                 ; 9738 2001
loc_973A
        NEGA                            ; 973A 40
loc_973B
        CMPA   #$28                     ; 973B 8128
        BCS    loc_9752                 ; 973D 2513
        LDB    <tmp_50                  ; 973F d650
        CMPB   #$28                     ; 9741 c128
        BCS    loc_9752                 ; 9743 250d
        LDB    >$000F                   ; 9745 f6000f  extended address $000F, not direct page: unmapped, always read as 0 in MAME, so the =1 and =2 branches never run
        ANDB   #$0F                     ; 9748 c40f
        CMPB   #$01                     ; 974A c101
        BEQ    loc_975B                 ; 974C 270d
        CMPB   #$02                     ; 974E c102
        BEQ    loc_9756                 ; 9750 2704
loc_9752
        SUBA   <tmp_50                  ; 9752 9050
        BCS    loc_975B                 ; 9754 2505
loc_9756
        LDB    <tmp_52                  ; 9756 d652
        INCB                            ; 9758 5c
        BRA    loc_975D                 ; 9759 2002
loc_975B
        LDB    <tmp_51                  ; 975B d651
loc_975D
        CMPB   #$03                     ; 975D c103
        BNE    loc_977E                 ; 975F 261d
        PSHS   B                        ; 9761 3404
        LDA    <<5,X                    ; 9763 a605
        ADDA   #$3F                     ; 9765 8b3f
        LDB    <<-$0C,X                 ; 9767 e614
        JSR    find_floor_at            ; 9769 bdafdc  is there a platform above to jump to
        BCS    loc_977C                 ; 976C 250e
        LDA    #$F0                     ; 976E 86f0
        LDB    <frame_count             ; 9770 d61f
        BITB   #$01                     ; 9772 c501
        BNE    loc_9778                 ; 9774 2602
        LDA    #$10                     ; 9776 8610  none: walk to one side of the screen instead
loc_9778
        LDB    <<-$0A,X                 ; 9778 e616
        STD    <<6,X                    ; 977A ed06
loc_977C
        PULS   B                        ; 977C 3504
loc_977E
        RTS                             ; 977E 39

* ---- pick_new_target: dispatch on route (low nibble of +$12); high nibble = waypoint
pick_new_target
        LDA    <<2,X                    ; 977F a602
        ANDA   #$0F                     ; 9781 840f
        CMPA   #$07                     ; 9783 8107
        BLS    loc_9788                 ; 9785 2301
        CLRA                            ; 9787 4f
loc_9788
        LSLA                            ; 9788 48
        LDU    #enemy_target_tbl        ; 9789 cedfbb
        JMP    [A,U]                    ; 978C 6ed6

* ---- route 0: go to the player (or a level above or below if already there)
target_player
        LDA    pl_x                     ; 978E b63104
        LDB    pl_floor_y               ; 9791 f6311b
        TFR    D,U                      ; 9794 1f03
        CMPB   <<7,X                    ; 9796 e107
        BNE    loc_97B2                 ; 9798 2618
        SUBA   <<6,X                    ; 979A a006
        ADDA   #$10                     ; 979C 8b10
        CMPA   #$20                     ; 979E 8120
        BHI    loc_97B2                 ; 97A0 2210
        LDA    <<6,X                    ; 97A2 a606
        LDB    <<7,X                    ; 97A4 e607
        CMPB   #$20                     ; 97A6 c120
        BEQ    loc_97AE                 ; 97A8 2704
        SUBB   #$40                     ; 97AA c040
        BRA    loc_97B0                 ; 97AC 2002
loc_97AE
        ADDB   #$40                     ; 97AE cb40
loc_97B0
        TFR    D,U                      ; 97B0 1f03
loc_97B2
        STU    <<6,X                    ; 97B2 ef06
        RTS                             ; 97B4 39

* ---- routes 1-5: cycle through a fixed list of (x, level) waypoints
target_route_1
        LDU    #enemy_path_1            ; 97B5 cedfcb
        LDA    #$C0                     ; 97B8 86c0
        JMP    target_next_waypoint     ; 97BA 7e97da

target_route_2
        LDU    #enemy_path_2            ; 97BD cedfe5
        LDA    #$90                     ; 97C0 8690
        JMP    target_next_waypoint     ; 97C2 7e97da

target_route_3
        LDU    #enemy_path_3            ; 97C5 cedff9
        LDA    #$D0                     ; 97C8 86d0
        JMP    target_next_waypoint     ; 97CA 7e97da

target_route_4
        LDU    #enemy_path_4            ; 97CD cee015
        LDA    #$D0                     ; 97D0 86d0
        JMP    target_next_waypoint     ; 97D2 7e97da

target_route_5
        LDU    #enemy_path_5            ; 97D5 cee031
        LDA    #$C0                     ; 97D8 86c0
target_next_waypoint
        STA    <tmp_50                  ; 97DA 9750
        LDA    <<2,X                    ; 97DC a602
        ADDA   #$10                     ; 97DE 8b10
        CMPA   <tmp_50                  ; 97E0 9150  tmp_50 = list length * $10
        BCS    loc_97E6                 ; 97E2 2502
        ANDA   #$0F                     ; 97E4 840f
loc_97E6
        STA    <<2,X                    ; 97E6 a702
        ANDA   #$F0                     ; 97E8 84f0
        LSRA                            ; 97EA 44
        LSRA                            ; 97EB 44
        LSRA                            ; 97EC 44
        LDD    A,U                      ; 97ED ecc6
        STD    <<6,X                    ; 97EF ed06
        RTS                             ; 97F1 39

* ---- route 6: a point $30 beside the player, side by pl_facing
target_beside_player_a
        LDA    pl_x                     ; 97F2 b63104
        LDB    pl_facing                ; 97F5 f6310d
        BEQ    loc_9804                 ; 97F8 270a
        CMPA   #$40                     ; 97FA 8140
        BHI    loc_9800                 ; 97FC 2202
        LDA    #$40                     ; 97FE 8640
loc_9800
        SUBA   #$30                     ; 9800 8030
        BRA    loc_980C                 ; 9802 2008
loc_9804
        CMPA   #$C0                     ; 9804 81c0
        BCS    loc_980A                 ; 9806 2502
        LDA    #$C0                     ; 9808 86c0
loc_980A
        ADDA   #$30                     ; 980A 8b30
loc_980C
        LDB    pl_floor_y               ; 980C f6311b
        STD    <<6,X                    ; 980F ed06
        RTS                             ; 9811 39

* ---- route 7: a point $20 beside the player, opposite side
target_beside_player_b
        LDA    pl_x                     ; 9812 b63104
        LDB    pl_facing                ; 9815 f6310d
        BEQ    loc_9824                 ; 9818 270a
        CMPA   #$D0                     ; 981A 81d0
        BCS    loc_9820                 ; 981C 2502
        LDA    #$D0                     ; 981E 86d0
loc_9820
        ADDA   #$20                     ; 9820 8b20
        BRA    loc_982C                 ; 9822 2008
loc_9824
        CMPA   #$30                     ; 9824 8130
        BHI    loc_982A                 ; 9826 2202
        LDA    #$30                     ; 9828 8630
loc_982A
        SUBA   #$20                     ; 982A 8020
loc_982C
        LDB    pl_floor_y               ; 982C f6311b
        STD    <<6,X                    ; 982F ed06
        RTS                             ; 9831 39

* ---- unreferenced variant of route 0 (adds 6 to the route on arrival); dead code
unused_target_player
        CMPB   <<7,X                    ; 9832 e107
        BNE    loc_9849                 ; 9834 2613
        LDA    pl_x                     ; 9836 b63104
        SUBA   <<6,X                    ; 9839 a006
        ADDA   #$10                     ; 983B 8b10
        CMPA   #$20                     ; 983D 8120
        BHI    loc_9849                 ; 983F 2208
        LDA    <<2,X                    ; 9841 a602
        ADDA   #$06                     ; 9843 8b06
        STA    <<2,X                    ; 9845 a702
        BRA    loc_984E                 ; 9847 2005
loc_9849
        LDA    pl_x                     ; 9849 b63104
        STD    <<6,X                    ; 984C ed06
loc_984E
        RTS                             ; 984E 39

* ---- set_velocity_for_dir: y speed by direction, x speed by difficulty (+5 for bosses)
set_velocity_for_dir
        LDU    #enemy_vert_speed_tbl    ; 984F cee04b
        LDA    <<-3,X                   ; 9852 a61d
        LSLA                            ; 9854 48
        LEAU   A,U                      ; 9855 33c6
        LDU    ,U                       ; 9857 eec4
        STU    ,X                       ; 9859 ef84
        LDU    #enemy_walk_speed_tbl    ; 985B cee245
        LDA    <difficulty              ; 985E 967c
        LDB    <<4,X                    ; 9860 e604
        CMPB   #$0A                     ; 9862 c10a
        BCS    loc_9868                 ; 9864 2502
        ADDA   #$05                     ; 9866 8b05
loc_9868
        CMPA   #$20                     ; 9868 8120
        BCS    loc_986E                 ; 986A 2502
        LDA    #$1F                     ; 986C 861f
loc_986E
        LSLA                            ; 986E 48
        LDU    A,U                      ; 986F eec6
        LDA    <<-3,X                   ; 9871 a61d
        BEQ    loc_9882                 ; 9873 270d
        BITA   #$01                     ; 9875 8501
        BNE    loc_9886                 ; 9877 260d
        TFR    U,D                      ; 9879 1f30  direction 2: negate speed
        COMA                            ; 987B 43
        COMB                            ; 987C 53
        ADDD   #$0001                   ; 987D c30001
        TFR    D,U                      ; 9880 1f03
loc_9882
        STU    <<-2,X                   ; 9882 ef1e
        BRA    loc_988B                 ; 9884 2005
loc_9886
        LDD    #$0000                   ; 9886 cc0000
        STD    <<-2,X                   ; 9889 ed1e
loc_988B
        RTS                             ; 988B 39

* ---- move_x_bounce: apply x speed, turn around at x $08 and $F8
move_x_bounce
        LDD    <<-$0C,X                 ; 988C ec14
        ADDD   <<-2,X                   ; 988E e31e
        CMPD   #$0800                   ; 9890 10830800
        BCC    loc_98B0                 ; 9894 241a
        LDA    #$00                     ; 9896 8600
        STA    <<-3,X                   ; 9898 a71d
        JSR    set_anim_from_state      ; 989A bd660f
        LDD    #$0000                   ; 989D cc0000
        SUBD   <<-2,X                   ; 98A0 a31e
        STD    <<-2,X                   ; 98A2 ed1e
        CLRA                            ; 98A4 4f
        STA    <<-3,X                   ; 98A5 a71d
        JSR    set_anim_from_state      ; 98A7 bd660f
        JSR    set_velocity_for_dir     ; 98AA bd984f
        LDD    #$0800                   ; 98AD cc0800
loc_98B0
        CMPD   #$F800                   ; 98B0 1083f800
        BLS    loc_98D1                 ; 98B4 231b
        LDA    #$02                     ; 98B6 8602
        STA    <<-3,X                   ; 98B8 a71d
        JSR    set_anim_from_state      ; 98BA bd660f
        LDD    #$0000                   ; 98BD cc0000
        SUBD   <<-2,X                   ; 98C0 a31e
        STD    <<-2,X                   ; 98C2 ed1e
        LDA    #$02                     ; 98C4 8602
        STA    <<-3,X                   ; 98C6 a71d
        JSR    set_anim_from_state      ; 98C8 bd660f
        JSR    set_velocity_for_dir     ; 98CB bd984f
        LDD    #$F800                   ; 98CE ccf800
loc_98D1
        STD    <<-$0C,X                 ; 98D1 ed14
        STD    <$14,X                   ; 98D3 ed8814
        RTS                             ; 98D6 39

* ---- move_attack_pose: move both sprites, placed side by side (kick pose is horizontal)
move_attack_pose
        LDD    <$14,X                   ; 98D7 ec8814
        ADDD   <<-2,X                   ; 98DA e31e
        STD    <$14,X                   ; 98DC ed8814
        LDA    <<-3,X                   ; 98DF a61d
        BEQ    loc_98E7                 ; 98E1 2704
        LDA    #$F0                     ; 98E3 86f0
        BRA    loc_98E9                 ; 98E5 2002
loc_98E7
        LDA    #$10                     ; 98E7 8610
loc_98E9
        ADDA   <$14,X                   ; 98E9 ab8814
        STD    <<-$0C,X                 ; 98EC ed14
        LDD    <<-$0A,X                 ; 98EE ec16
        ADDD   ,X                       ; 98F0 e384
        STD    <<-$0A,X                 ; 98F2 ed16
        LDA    <<4,X                    ; 98F4 a604
        CMPA   #$01                     ; 98F6 8101  type 1: second half sits 3 lower
        BNE    loc_9901                 ; 98F8 2607
        LDD    <<-$0A,X                 ; 98FA ec16
        SUBD   #$0300                   ; 98FC 830300
        BRA    loc_9903                 ; 98FF 2002
loc_9901
        LDD    <<-$0A,X                 ; 9901 ec16
loc_9903
        STD    <$16,X                   ; 9903 ed8816
        RTS                             ; 9906 39

* ---- check_ledge: floor 5 ahead? if not, state = 2 (fall) and carry set
check_ledge
        LDA    <<-$0A,X                 ; 9907 a616
        DECA                            ; 9909 4a
        LDB    <<-3,X                   ; 990A e61d
        BEQ    loc_9912                 ; 990C 2704
        LDB    #$FB                     ; 990E c6fb
        BRA    loc_9914                 ; 9910 2002
loc_9912
        LDB    #$05                     ; 9912 c605
loc_9914
        ADDB   <<-$0C,X                 ; 9914 eb14
        JSR    find_floor_at            ; 9916 bdafdc
        BCS    loc_9921                 ; 9919 2506
        LDA    #$02                     ; 991B 8602
        STA    <<-$0F,X                 ; 991D a711
        COMA                            ; 991F 43
        RTS                             ; 9920 39
loc_9921
        CLRA                            ; 9921 4f
        RTS                             ; 9922 39

* ---- unreferenced: dispatch on stage_index to the sound calls listed at $E053
unused_stage_sound
        LDU    #stage_tune_stub_tbl     ; 9923 cee053
        LDA    <stage_in_loop           ; 9926 9679
        LSLA                            ; 9928 48
        JMP    [A,U]                    ; 9929 6ed6

* ---- check_enemy_player_hits: apply hit flags to enemies; else test contact with player
check_enemy_player_hits
        LDX    #enemy_ix                ; 992B 8e31b0
        LDB    #$03                     ; 992E c603
        LDA    <boss_round              ; 9930 9698
        BNE    loc_9936                 ; 9932 2602
        LDB    #$05                     ; 9934 c605  bosses are excluded from this loop
loc_9936
        STB    <tmp_50                  ; 9936 d750
contact_loop
        LDA    <<-$0F,X                 ; 9938 a611
        CMPA   #$07                     ; 993A 8107
        LBCC   contact_next             ; 993C 102400f4
        LDA    <<-$10,X                 ; 9940 a610
        LBEQ   contact_next             ; 9942 102700ee
        LDA    <<8,X                    ; 9946 a608
        CMPA   #$FF                     ; 9948 81ff  $FF: cannot be hit
        LBEQ   contact_next             ; 994A 102700e6
        BITA   #$C0                     ; 994E 85c0  bits 6-7: enemy has been hit
        BNE    enemy_take_hit           ; 9950 2679
        LDA    <$28,X                   ; 9952 a68828
        STA    <<8,X                    ; 9955 a708
        CMPA   #$FF                     ; 9957 81ff
        LBEQ   contact_next             ; 9959 102700d7
        BITA   #$C0                     ; 995D 85c0
        BNE    enemy_take_hit           ; 995F 266a
        BITA   #$02                     ; 9961 8502
        LBNE   contact_next             ; 9963 102600cd
        LDA    pl_airborne              ; 9967 b63113  no contact damage while pl_airborne is set
        LBNE   contact_next             ; 996A 102600c6
        LDA    <<-$0C,X                 ; 996E a614
        SUBA   pl_x                     ; 9970 b03104
        ADDA   #$08                     ; 9973 8b08
        CMPA   #$10                     ; 9975 8110
        LBHI   loc_9A3E                 ; 9977 102200c3
        LDA    <<-$0A,X                 ; 997B a616
        SUBA   pl_y                     ; 997D b03106
        ADDA   #$08                     ; 9980 8b08
        CMPA   #$1C                     ; 9982 811c
        LBHI   contact_next             ; 9984 102200ac
        CLR    pl_knock_left            ; 9988 7f3111
        LDA    pl_x                     ; 998B b63104
        CMPA   <<-$0C,X                 ; 998E a114
        BCC    loc_9995                 ; 9990 2403
        INC    pl_knock_left            ; 9992 7c3111
loc_9995
        TST    contact_lock             ; 9995 7d3032
        LBNE   loc_9A3D                 ; 9998 102600a1  one hit at a time
        CLR    pl_action                ; 999C 7f311a
        INC    contact_lock             ; 999F 7c3032
        LDA    #$F0                     ; 99A2 86f0
        LDB    pl_x                     ; 99A4 f63104
        CMPB   <<-$0C,X                 ; 99A7 e114
        BMI    loc_99AD                 ; 99A9 2b02
        LDA    #$10                     ; 99AB 8610
loc_99AD
        STA    <<6,X                    ; 99AD a706  retreat target just beside the player
        LDB    <<5,X                    ; 99AF e605
        LDA    pl_x                     ; 99B1 b63104
        CMPA   #$28                     ; 99B4 8128
        BCS    loc_99BC                 ; 99B6 2504
        CMPA   #$D8                     ; 99B8 81d8
        BCS    loc_99C4                 ; 99BA 2508
loc_99BC
        LDB    #$60                     ; 99BC c660
        CMPB   <<7,X                    ; 99BE e107
        BNE    loc_99C4                 ; 99C0 2602
        ADDB   #$40                     ; 99C2 cb40
loc_99C4
        STB    <<7,X                    ; 99C4 e707
        JSR    player_take_hit          ; 99C6 bd8626  player hit
        BRA    loc_9A3D                 ; 99C9 2072
enemy_take_hit
        LDA    <<8,X                    ; 99CB a608
        STA    <$28,X                   ; 99CD a78828
        LDA    <<-$0F,X                 ; 99D0 a611
        CMPA   #$04                     ; 99D2 8104
        BEQ    contact_next             ; 99D4 275e
        CMPA   #$05                     ; 99D6 8105
        BEQ    contact_next             ; 99D8 275a
        CMPA   #$06                     ; 99DA 8106
        BEQ    contact_next             ; 99DC 2756
        LDA    <<8,X                    ; 99DE a608
        LDU    #$0500                   ; 99E0 ce0500
        BITA   #$20                     ; 99E3 8520  bit5: knocked to the left
        BEQ    loc_99EA                 ; 99E5 2703
        LDU    #$FB00                   ; 99E7 cefb00
loc_99EA
        STU    <<-2,X                   ; 99EA ef1e
        LDU    #$0300                   ; 99EC ce0300
        STU    ,X                       ; 99EF ef84
        LDB    #$04                     ; 99F1 c604
        BITA   #$80                     ; 99F3 8580  bit7: arc knock-back (state 5) instead of straight (state 4)
        BEQ    loc_9A0A                 ; 99F5 2713
        LDD    #$0300                   ; 99F7 cc0300
        STD    ,X                       ; 99FA ed84
        LDA    <<-2,X                   ; 99FC a61e
        BMI    loc_9A04                 ; 99FE 2b04
        SUBA   #$03                     ; 9A00 8003
        BRA    loc_9A06                 ; 9A02 2002
loc_9A04
        ADDA   #$03                     ; 9A04 8b03
loc_9A06
        STA    <<-2,X                   ; 9A06 a71e
        LDB    #$05                     ; 9A08 c605
loc_9A0A
        STB    <<-$0F,X                 ; 9A0A e711
        CLR    <<9,X                    ; 9A0C 6f09
        LDB    #$03                     ; 9A0E c603
        LDA    <boss_round              ; 9A10 9698
        CMPA   #$01                     ; 9A12 8101
        BEQ    loc_9A18                 ; 9A14 2702
        LDB    #$05                     ; 9A16 c605
loc_9A18
        CMPB   <enemies_left            ; 9A18 d187
        BCC    loc_9A1F                 ; 9A1A 2403
        INC    spawn_pending            ; 9A1C 7c3066  queue a replacement if enough enemies remain
loc_9A1F
        LDA    <enemies_left            ; 9A1F 9687
        BEQ    loc_9A2F                 ; 9A21 270c
        DEC    <enemies_left            ; 9A23 0a87  one fewer enemy to defeat
        BNE    loc_9A2F                 ; 9A25 2608
        LDA    <stage_phase             ; 9A27 969a
        BNE    loc_9A2F                 ; 9A29 2604
        LDA    #$80                     ; 9A2B 8680  first wave gone: start run_boss_intro
        STA    <midstage_timer          ; 9A2D 97c8
loc_9A2F
        LDB    #$03                     ; 9A2F c603
        JSR    set_anim_from_type       ; 9A31 bd6611  type animation 3 (knocked)
contact_next
        LEAX   <$40,X                   ; 9A34 308840
        DEC    <tmp_50                  ; 9A37 0a50
        LBNE   contact_loop             ; 9A39 1026fefb
loc_9A3D
        RTS                             ; 9A3D 39
loc_9A3E
        CLR    <<$0B,X                  ; 9A3E 6f0b
        BRA    contact_next             ; 9A40 20f2

* ---- check_boss_attack_hit: hit box chosen by boss_state and facing
check_boss_attack_hit
        LDA    <boss_round              ; 9A42 9698
        CMPA   #$01                     ; 9A44 8101
        BNE    loc_9A3D                 ; 9A46 26f5
        LDA    pl_airborne              ; 9A48 b63113
        LBNE   loc_9A3D                 ; 9A4B 1026ffee
        LDA    boss_state               ; 9A4F b632a1
        CMPA   #$06                     ; 9A52 8106  states above 6 have no hit box
        BHI    loc_9A3D                 ; 9A54 22e7
        LDB    boss_dir                 ; 9A56 f632ad
        BEQ    loc_9A5D                 ; 9A59 2702
        ADDA   #$07                     ; 9A5B 8b07  second half of the table is for the other facing
loc_9A5D
        LDX    #boss_ctl_ix             ; 9A5D 8e32b0
        LDU    #boss_hit_check_tbl      ; 9A60 cee05d
        LSLA                            ; 9A63 48
        JSR    [A,U]                    ; 9A64 add6
        BCC    loc_9A3D                 ; 9A66 24d5
        CLR    pl_knock_left            ; 9A68 7f3111
        LDA    pl_x                     ; 9A6B b63104
        CMPA   <<-$0C,X                 ; 9A6E a114
        BCC    loc_9A75                 ; 9A70 2403
        INC    pl_knock_left            ; 9A72 7c3111
loc_9A75
        TST    contact_lock             ; 9A75 7d3032
        LBNE   loc_9A3D                 ; 9A78 1026ffc1
        CLR    pl_action                ; 9A7C 7f311a
        INC    contact_lock             ; 9A7F 7c3032
        JMP    player_take_hit          ; 9A82 7e8626  player hit

* ---- hit box tests (X = boss control record): carry set = player touched
hitbox_body
        LDA    <<-$0C,X                 ; 9A85 a614
        SUBA   #$08                     ; 9A87 8008
        SUBA   pl_x                     ; 9A89 b03104
        ADDA   #$12                     ; 9A8C 8b12
        CMPA   #$1F                     ; 9A8E 811f
        BHI    loc_9A9F                 ; 9A90 220d
        LDA    <<-$0A,X                 ; 9A92 a616
        SUBA   pl_y                     ; 9A94 b03106
        ADDA   #$08                     ; 9A97 8b08
        CMPA   #$18                     ; 9A99 8118
        BHI    loc_9A9F                 ; 9A9B 2202
        COMA                            ; 9A9D 43
        RTS                             ; 9A9E 39
loc_9A9F
        CLRA                            ; 9A9F 4f
        RTS                             ; 9AA0 39

hitbox_body_or_limb
        LDA    <<-$0C,X                 ; 9AA1 a614
        SUBA   #$08                     ; 9AA3 8008
        SUBA   pl_x                     ; 9AA5 b03104
        ADDA   #$14                     ; 9AA8 8b14
        CMPA   #$28                     ; 9AAA 8128
        BHI    loc_9AB9                 ; 9AAC 220b
        LDA    <<-$0A,X                 ; 9AAE a616
        SUBA   pl_y                     ; 9AB0 b03106
        ADDA   #$08                     ; 9AB3 8b08
        CMPA   #$18                     ; 9AB5 8118
        BLS    loc_9ADC                 ; 9AB7 2323
loc_9AB9
        LDA    <$30,X                   ; 9AB9 a68830
        BEQ    loc_9ADE                 ; 9ABC 2720
        LDA    <$34,X                   ; 9ABE a68834
        SUBA   #$08                     ; 9AC1 8008
        LDB    <<-3,X                   ; 9AC3 e61d
        BEQ    loc_9AC9                 ; 9AC5 2702
        ADDA   #$10                     ; 9AC7 8b10
loc_9AC9
        SUBA   pl_x                     ; 9AC9 b03104
        ADDA   #$10                     ; 9ACC 8b10
        CMPA   #$20                     ; 9ACE 8120
        BHI    loc_9ADE                 ; 9AD0 220c
        LDA    <$36,X                   ; 9AD2 a68836
        SUBA   pl_y                     ; 9AD5 b03106
        CMPA   #$18                     ; 9AD8 8118
        BHI    loc_9ADE                 ; 9ADA 2202
loc_9ADC
        COMA                            ; 9ADC 43
        RTS                             ; 9ADD 39
loc_9ADE
        CLRA                            ; 9ADE 4f
        RTS                             ; 9ADF 39

hitbox_wide
        LDA    <<-$0C,X                 ; 9AE0 a614
        SUBA   #$08                     ; 9AE2 8008
        SUBA   pl_x                     ; 9AE4 b03104
        ADDA   #$18                     ; 9AE7 8b18
        CMPA   #$30                     ; 9AE9 8130
        LBHI   loc_9AFE                 ; 9AEB 1022000f
        LDA    <<-$0A,X                 ; 9AEF a616
        SUBA   pl_y                     ; 9AF1 b03106
        ADDA   #$08                     ; 9AF4 8b08
        CMPA   #$10                     ; 9AF6 8110
        LBHI   loc_9AFE                 ; 9AF8 10220002
        COMA                            ; 9AFC 43
        RTS                             ; 9AFD 39
loc_9AFE
        CLRA                            ; 9AFE 4f
        RTS                             ; 9AFF 39

hitbox_medium_wide
        LDA    <<-$0C,X                 ; 9B00 a614
        SUBA   #$08                     ; 9B02 8008
        SUBA   pl_x                     ; 9B04 b03104
        ADDA   #$17                     ; 9B07 8b17
        CMPA   #$2E                     ; 9B09 812e
        LBHI   loc_9B1E                 ; 9B0B 1022000f
        LDA    <<-$0A,X                 ; 9B0F a616
        SUBA   pl_y                     ; 9B11 b03106
        ADDA   #$08                     ; 9B14 8b08
        CMPA   #$18                     ; 9B16 8118
        LBHI   loc_9B1E                 ; 9B18 10220002
        COMA                            ; 9B1C 43
        RTS                             ; 9B1D 39
loc_9B1E
        CLRA                            ; 9B1E 4f
        RTS                             ; 9B1F 39

hitbox_one_side
        LDA    <<-$0C,X                 ; 9B20 a614
        SUBA   #$08                     ; 9B22 8008
        SUBA   pl_x                     ; 9B24 b03104
        ADDA   #$0D                     ; 9B27 8b0d
        CMPA   #$1E                     ; 9B29 811e
        LBHI   loc_9B3E                 ; 9B2B 1022000f
        LDA    <<-$0A,X                 ; 9B2F a616
        SUBA   pl_y                     ; 9B31 b03106
        ADDA   #$08                     ; 9B34 8b08
        CMPA   #$18                     ; 9B36 8118
        LBHI   loc_9B3E                 ; 9B38 10220002
        COMA                            ; 9B3C 43
        RTS                             ; 9B3D 39
loc_9B3E
        CLRA                            ; 9B3E 4f
        RTS                             ; 9B3F 39

hitbox_long_side
        LDA    <<-$0C,X                 ; 9B40 a614
        SUBA   #$08                     ; 9B42 8008
        SUBA   pl_x                     ; 9B44 b03104
        ADDA   #$18                     ; 9B47 8b18
        CMPA   #$2B                     ; 9B49 812b
        LBHI   loc_9B5E                 ; 9B4B 1022000f
        LDA    <<-$0A,X                 ; 9B4F a616
        SUBA   pl_y                     ; 9B51 b03106
        ADDA   #$08                     ; 9B54 8b08
        CMPA   #$18                     ; 9B56 8118
        LBHI   loc_9B5E                 ; 9B58 10220002
        COMA                            ; 9B5C 43
        RTS                             ; 9B5D 39
loc_9B5E
        CLRA                            ; 9B5E 4f
        RTS                             ; 9B5F 39
