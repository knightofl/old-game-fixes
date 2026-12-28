* stage_hazards - starts at $AFA1

* ---- per-frame stage logic (called from the in-game loop at $685E)
update_stage_hazards
        JSR    flag_low_level_event     ; AFA1 bdb020
        BSR    check_round_clear        ; AFA4 8d1b
        JSR    ensure_one_enemy_flag_clear ; AFA6 bdb2ee
        JSR    enemies_try_throw        ; AFA9 bdb095
        JSR    special_enemy_try_throw  ; AFAC bdb373
        JSR    update_projectiles       ; AFAF bdb1a0
        JSR    spawn_periodic_hazard    ; AFB2 bdb27d
        JSR    check_player_hit_special ; AFB5 bdb20d
        JSR    check_player_hit_by_projectiles ; AFB8 bdb030
        JSR    check_all_enemies_gone   ; AFBB bdb31d
        JMP    update_time_limit        ; AFBE 7eb34a

* ---- round clear: stage_phase set, enemies_left = 0 and boss_round != 1 -> clear_timer = 0, sub_state = 5
check_round_clear
        LDA    <stage_phase             ; AFC1 969a
        BEQ    check_round_clear_end    ; AFC3 2711
        LDA    <enemies_left            ; AFC5 9687
        BNE    check_round_clear_end    ; AFC7 260d
        LDA    <boss_round              ; AFC9 9698
        CMPA   #$01                     ; AFCB 8101
        BEQ    check_round_clear_end    ; AFCD 2707
        CLR    clear_timer              ; AFCF 7f3031
        LDA    #$05                     ; AFD2 8605
        STA    <sub_state               ; AFD4 9708
check_round_clear_end
        RTS                             ; AFD6 39

* ---- floor / platform test for the object at X. Returns carry set and A = platform level
* when the object is at most 12 below a platform whose extent contains it (or on the ground).
find_floor_for_object
        LDA    <<-$0A,X                 ; AFD7 a616
        LDB    <<-$0C,X                 ; AFD9 e614
        DECA                            ; AFDB 4a  level coordinate - 1

* ---- same with A = level coordinate, B = other screen coordinate
find_floor_at
        STA    <tmp_50                  ; AFDC 9750
        STB    <tmp_51                  ; AFDE d751
        LDA    <<4,X                    ; AFE0 a604
        CMPA   #$0A                     ; AFE2 810a
        BCS    find_floor_adjust_done   ; AFE4 2504
        ADDB   #$08                     ; AFE6 cb08  types 10 and up are offset by 8
        STB    <tmp_51                  ; AFE8 d751
find_floor_adjust_done
        LDU    #floor_seg_ptr_tbl       ; AFEA cef823  platform list of the current layout: level, min(16 bit), max(16 bit); 0 ends
        LDA    <stage_x2                ; AFED 96b9
        LDU    A,U                      ; AFEF eec6
find_floor_next_platform
        LDA    <tmp_50                  ; AFF1 9650
        SUBA   ,U                       ; AFF3 a0c4
        BCC    find_floor_skip          ; AFF5 241b
        NEGA                            ; AFF7 40
        CMPA   #$0C                     ; AFF8 810c
        BHI    find_floor_skip          ; AFFA 2216
        CLRA                            ; AFFC 4f
        LDB    <tmp_51                  ; AFFD d651  screen x to stage position (camera_x)
        SUBD   #$0010                   ; AFFF 830010
        ADDD   <camera_x                ; B002 d3d0
        CMPD   <<1,U                    ; B004 10a341
        BCS    find_floor_skip          ; B007 2509
        CMPD   <<3,U                    ; B009 10a343
        BHI    find_floor_skip          ; B00C 2204
        LDA    ,U                       ; B00E a6c4
find_floor_hit
        COMB                            ; B010 53
        RTS                             ; B011 39
find_floor_skip
        LEAU   <<5,U                    ; B012 3345
        TST    ,U                       ; B014 6dc4
        BNE    find_floor_next_platform ; B016 26d9
        LDA    #$20                     ; B018 8620  no platform: levels up to $20 count as ground
        CMPA   <tmp_50                  ; B01A 9150
        BCC    find_floor_hit           ; B01C 24f2
        CLRA                            ; B01E 4f
        RTS                             ; B01F 39

* ---- player down: round_end_flag = 1 once pl_y is $10 or less
flag_low_level_event
        TST    <round_end_flag          ; B020 0dc2
        BNE    flag_low_level_event_end ; B022 260b
        LDA    pl_y                     ; B024 b63106
        CMPA   #$10                     ; B027 8110
        BHI    flag_low_level_event_end ; B029 2204
        LDA    #$01                     ; B02B 8601
        STA    <round_end_flag          ; B02D 97c2
flag_low_level_event_end
        RTS                             ; B02F 39

* ---- test the player against the four projectile slots at $3350 (stride $20)
check_player_hit_by_projectiles
        LDX    #spr3340_ix              ; B030 8e3350
        LDB    #$04                     ; B033 c604
        STB    <tmp_50                  ; B035 d750
projectile_hit_loop
        LDA    <<-$10,X                 ; B037 a610
        BEQ    projectile_hit_next      ; B039 2752
        LDA    <<-$0C,X                 ; B03B a614
        SUBA   pl_x                     ; B03D b03104  horizontal window depends on the object type (9 is wider)
        LDB    <<4,X                    ; B040 e604
        CMPB   #$09                     ; B042 c109
        BNE    projectile_hit_narrow    ; B044 2608
        ADDA   #$0A                     ; B046 8b0a
        CMPA   #$14                     ; B048 8114
        BHI    projectile_hit_next      ; B04A 2241
        BRA    projectile_hit_check_level ; B04C 2006
projectile_hit_narrow
        ADDA   #$06                     ; B04E 8b06
        CMPA   #$0C                     ; B050 810c
        BHI    projectile_hit_next      ; B052 2239
projectile_hit_check_level
        LDA    <<-$0A,X                 ; B054 a616
        SUBA   pl_y                     ; B056 b03106
        ADDA   #$08                     ; B059 8b08
        CMPA   #$1B                     ; B05B 811b
        BHI    projectile_hit_next      ; B05D 222e
        CLR    pl_hit_by_shot           ; B05F 7f315d
        LDA    pl_airborne              ; B062 b63113  1 when airborne: player_take_hit ($8626) then knocks the player down
        BEQ    projectile_hit_side      ; B065 2703
        INC    pl_hit_by_shot           ; B067 7c315d
projectile_hit_side
        CLR    pl_knock_left            ; B06A 7f3111
        LDA    <<9,X                    ; B06D a609
        BNE    projectile_hit_next      ; B06F 261c
        LDA    pl_x                     ; B071 b63104
        CMPA   <<-$0C,X                 ; B074 a114
        BCC    projectile_hit_apply     ; B076 2403
        INC    pl_knock_left            ; B078 7c3111
projectile_hit_apply
        TST    contact_lock             ; B07B 7d3032  contact_lock: skip while the player is still protected
        BNE    projectile_hit_end       ; B07E 2614
        CLR    pl_action                ; B080 7f311a
        INC    contact_lock             ; B083 7c3032
        CLR    <<-$10,X                 ; B086 6f10
        JSR    player_take_hit          ; B088 bd8626  start the player hit reaction
        BRA    projectile_hit_end       ; B08B 2007
projectile_hit_next
        LEAX   <$20,X                   ; B08D 308820
        DEC    <tmp_50                  ; B090 0a50
        BNE    projectile_hit_loop      ; B092 26a3
projectile_hit_end
        RTS                             ; B094 39

* ---- an enemy on the player's level, facing the player and far enough away may throw
enemies_try_throw
        LDA    <difficulty              ; B095 967c
        CMPA   #$06                     ; B097 8106
        BCS    throw_scan_end           ; B099 256b  no throws below difficulty 6
        LDA    boss_state               ; B09B b632a1
        CMPA   #$09                     ; B09E 8109
        BEQ    throw_scan_end           ; B0A0 2764
        CMPA   #$0B                     ; B0A2 810b
        BEQ    throw_scan_end           ; B0A4 2760
        CMPA   #$20                     ; B0A6 8120
        BCS    throw_mask_index         ; B0A8 2502
        LDA    #$1F                     ; B0AA 861f
throw_mask_index
        LDU    #attack_rate_mask_tbl    ; B0AC cee28d
        LDA    A,U                      ; B0AF a6c6  random-like rate limit: mask table $E28D (indexed by boss_state) ANDed with frame counter
        STA    <tmp_50                  ; B0B1 9750
        LDA    <frame_count_lo          ; B0B3 9620
        ANDA   <tmp_50                  ; B0B5 9450
        BNE    throw_scan_end           ; B0B7 264d
        LDX    #enemy_ix                ; B0B9 8e31b0
        LDB    #$03                     ; B0BC c603
        LDA    <boss_round              ; B0BE 9698  3 thrower slots while boss_round != 0, else 5
        BNE    throw_scan_start         ; B0C0 2602
        LDB    #$05                     ; B0C2 c605
throw_scan_start
        STB    <tmp_50                  ; B0C4 d750
throw_scan_loop
        LDA    <<-$10,X                 ; B0C6 a610
        BEQ    throw_scan_next          ; B0C8 2735
        LDA    <<8,X                    ; B0CA a608
        BITA   #$12                     ; B0CC 8512
        BNE    throw_scan_next          ; B0CE 262f
        LDA    <<$0B,X                  ; B0D0 a60b
        CMPA   #$02                     ; B0D2 8102
        BCC    throw_scan_next          ; B0D4 2429
        LDA    <<-$0A,X                 ; B0D6 a616
        CMPA   pl_floor_y               ; B0D8 b1311b
        BNE    throw_scan_next          ; B0DB 2622
        LDB    <<-3,X                   ; B0DD e61d
        LDA    <<-$0C,X                 ; B0DF a614  the enemy must face the player
        SUBA   pl_x                     ; B0E1 b03104
        BCC    throw_check_right        ; B0E4 2406
        CMPB   #$00                     ; B0E6 c100
        BNE    throw_scan_next          ; B0E8 2615
        BRA    throw_check_distance     ; B0EA 2004
throw_check_right
        CMPB   #$02                     ; B0EC c102
        BNE    throw_scan_next          ; B0EE 260f
throw_check_distance
        ADDA   #$50                     ; B0F0 8b50  horizontal distance more than $50
        CMPA   #$A0                     ; B0F2 81a0
        BLS    throw_scan_next          ; B0F4 2309
        JSR    spawn_projectile         ; B0F6 bdb107
        BCC    throw_scan_end           ; B0F9 240b
        INC    <<$0B,X                  ; B0FB 6c0b  count throws of this enemy (fewer than 2 allowed)
        BRA    throw_scan_end           ; B0FD 2007
throw_scan_next
        LEAX   <$40,X                   ; B0FF 308840
        DEC    <tmp_50                  ; B102 0a50
        BNE    throw_scan_loop          ; B104 26c0
throw_scan_end
        RTS                             ; B106 39

* ---- start a projectile for the enemy at X in a free slot at $3350; carry set on success
spawn_projectile
        LDA    boss_state               ; B107 b632a1
        CMPA   #$09                     ; B10A 8109
        BEQ    throw_scan_end           ; B10C 27f8
        CMPA   #$0B                     ; B10E 810b
        BEQ    throw_scan_end           ; B110 27f4
        LDA    <<-$0F,X                 ; B112 a611
        CMPA   #$10                     ; B114 8110
        BCC    throw_scan_end           ; B116 24ee
        LDA    <<-$0C,X                 ; B118 a614
        ADDA   #$18                     ; B11A 8b18
        CMPA   #$30                     ; B11C 8130
        BCS    throw_scan_end           ; B11E 25e6
        LDU    #spr3340_ix              ; B120 ce3350
        LDB    #$04                     ; B123 c604
projectile_find_slot
        LDA    <<6,U                    ; B125 a646
        BNE    projectile_slot_next     ; B127 2604
        LDA    <<-$10,U                 ; B129 a650
        BEQ    projectile_slot_found    ; B12B 2708
projectile_slot_next
        LEAU   <$20,U                   ; B12D 33c820
        DECB                            ; B130 5a
        BNE    projectile_find_slot     ; B131 26f2
        CLRA                            ; B133 4f
        RTS                             ; B134 39
projectile_slot_found
        CLR    <<-$0F,U                 ; B135 6f51
        CLR    <<4,U                    ; B137 6f44
        CLR    <<-$0D,X                 ; B139 6f13
        INC    <<6,U                    ; B13B 6c46
        LDA    <<-$0C,X                 ; B13D a614
        STA    <<-$0C,U                 ; B13F a754
        LDA    <<-$0A,X                 ; B141 a616
        ADDA   #$04                     ; B143 8b04
        STA    <<-$0A,U                 ; B145 a756  release height
        LDA    #$10                     ; B147 8610
        STA    <<3,U                    ; B149 a743
        LDY    #projectile_anim_dir0    ; B14B 108ec2ab
        LDA    <<-3,X                   ; B14F a61d
        BEQ    projectile_anim_set      ; B151 2704
        LDY    #projectile_anim_dir1    ; B153 108ec2b9
projectile_anim_set
        STY    <<-6,U                   ; B157 10af5a
        CLRA                            ; B15A 4f
        STA    <<-4,U                   ; B15B a75c
        LDY    #$0280                   ; B15D 108e0280  velocity, sign by facing
        LDB    <<-$0C,X                 ; B161 e614  end point: half a screen away from the start
        ADDB   #$80                     ; B163 cb80
        LDA    <<-3,X                   ; B165 a61d
        STA    <<-3,U                   ; B167 a75d
        BEQ    projectile_velocity_set  ; B169 2706
        SUBB   #$FF                     ; B16B c0ff
        LDY    #$FD80                   ; B16D 108efd80
projectile_velocity_set
        STB    <<2,U                    ; B171 e742
        TFR    Y,D                      ; B173 1f20
        STD    <<-2,U                   ; B175 ed5e
        LDD    #$0000                   ; B177 cc0000
        STD    ,U                       ; B17A edc4
        STU    <$26,X                   ; B17C ef8826
        LDA    <<-$0F,X                 ; B17F a611
        STA    <<$0C,X                  ; B181 a70c
        LDA    #$10                     ; B183 8610
        STA    <<-$0F,X                 ; B185 a711
        LDA    #$10                     ; B187 8610
        STA    <<$0A,X                  ; B189 a70a
        LDU    #enemy_throw_anim_tbl    ; B18B cec3c5
        LDB    <<-3,X                   ; B18E e61d
        BEQ    projectile_sprite_select ; B190 2702
        LDB    #$01                     ; B192 c601
projectile_sprite_select
        CMPX   #$31B0                   ; B194 8c31b0
        BNE    projectile_start_anim    ; B197 2602
        ADDB   #$02                     ; B199 cb02
projectile_start_anim
        JSR    start_anim_2sprite       ; B19B bd6623
        COMA                            ; B19E 43
        RTS                             ; B19F 39

* ---- move the four projectiles; remove them off screen or shortly after their end point
update_projectiles
        LDA    <boss_round              ; B1A0 9698
        CMPA   #$01                     ; B1A2 8101
        BEQ    update_projectiles_start ; B1A4 2707
        LDA    <enemies_left            ; B1A6 9687
        BNE    update_projectiles_start ; B1A8 2603
        CLR    spr3340_on               ; B1AA 7f3340
update_projectiles_start
        LDX    #spr3340_ix              ; B1AD 8e3350
        LDB    #$04                     ; B1B0 c604
        STB    <tmp_50                  ; B1B2 d750
update_projectile_loop
        LDA    <<-$10,X                 ; B1B4 a610
        BEQ    projectile_next          ; B1B6 274d
        LDA    <<9,X                    ; B1B8 a609
        BNE    projectile_next          ; B1BA 2649
        LDA    <<-$0D,X                 ; B1BC a613
        BNE    projectile_check_remove  ; B1BE 263b
        LDA    <<4,X                    ; B1C0 a604
        CMPA   #$09                     ; B1C2 8109
        BEQ    projectile_check_remove  ; B1C4 2735
        LDA    <<-$0F,X                 ; B1C6 a611
        BEQ    projectile_fly           ; B1C8 270c
        LDA    <<3,X                    ; B1CA a603
        CMPA   #$10                     ; B1CC 8110
        BHI    projectile_remove        ; B1CE 2231
        DEC    <<3,X                    ; B1D0 6a03
        BNE    projectile_next          ; B1D2 2631
        BRA    projectile_check_remove  ; B1D4 2025
projectile_fly
        JSR    step_anim_1sprite        ; B1D6 bd6694
        LDD    <<-2,X                   ; B1D9 ec1e  position += velocity
        ADDD   <<-$0C,X                 ; B1DB e314
        STD    <<-$0C,X                 ; B1DD ed14
        ADDA   #$0A                     ; B1DF 8b0a
        CMPA   #$14                     ; B1E1 8114
        BCS    projectile_remove        ; B1E3 251c  left the screen
        LDA    <<-$0C,X                 ; B1E5 a614
        SUBA   <<2,X                    ; B1E7 a002
        ADDA   #$10                     ; B1E9 8b10
        CMPA   #$20                     ; B1EB 8120
        BCC    projectile_check_remove  ; B1ED 240c
        LDA    #$C0                     ; B1EF 86c0  reached the end point: state 1, vanishes after the timer at +3
        STA    <<8,X                    ; B1F1 a708
        INC    <<-$0F,X                 ; B1F3 6c11
        LDA    #$20                     ; B1F5 8620
        STA    <<-8,X                   ; B1F7 a718
        BRA    projectile_next          ; B1F9 200a
projectile_check_remove
        LDA    <<8,X                    ; B1FB a608
        BITA   #$C0                     ; B1FD 85c0
        BEQ    projectile_next          ; B1FF 2704
projectile_remove
        CLR    <<8,X                    ; B201 6f08
        CLR    <<-$10,X                 ; B203 6f10
projectile_next
        LEAX   <$20,X                   ; B205 308820
        DEC    <tmp_50                  ; B208 0a50
        BNE    update_projectile_loop   ; B20A 26a8
update_projectiles_end
        RTS                             ; B20C 39

* ---- while the boss (slot $32A0) is in state 9 or $B with boss_substate = 3, test three
* boss flame parts (stage 3 and 5 bosses, chain and ball of the stage 4 boss) ($32E0, $3300, $3340) against the player
check_player_hit_special
        LDX    #spr32E0_ix              ; B20D 8e32f0
        LDA    <-$4F,X                  ; B210 a688b1
        CMPA   #$09                     ; B213 8109
        BEQ    hit_special_check_phase  ; B215 2704
        CMPA   #$0B                     ; B217 810b
        BNE    hit_special_end          ; B219 2661
hit_special_check_phase
        LDA    <-$4D,X                  ; B21B a688b3
        CMPA   #$03                     ; B21E 8103
        BNE    hit_special_end          ; B220 265a
        LDB    #$04                     ; B222 c604
        STB    <tmp_50                  ; B224 d750
hit_special_loop
        LDA    <<-$10,X                 ; B226 a610
        BEQ    hit_special_next         ; B228 2740
        LDA    <<-$0C,X                 ; B22A a614
        SUBA   pl_x                     ; B22C b03104
        ADDA   #$0C                     ; B22F 8b0c
        CMPA   #$18                     ; B231 8118
        BHI    hit_special_next         ; B233 2235
        LDA    <<-$0A,X                 ; B235 a616
        SUBA   pl_y                     ; B237 b03106
        ADDA   #$05                     ; B23A 8b05
        CMPA   #$19                     ; B23C 8119
        BHI    hit_special_next         ; B23E 222a
        CLR    pl_hit_by_shot           ; B240 7f315d
        CLR    pl_hit_event             ; B243 7f3132
        CLR    pl_knock_left            ; B246 7f3111
        LDA    pl_x                     ; B249 b63104
        CMPA   boss_x                   ; B24C b13264
        BCC    hit_special_apply        ; B24F 2403
        INC    pl_knock_left            ; B251 7c3111
hit_special_apply
        TST    contact_lock             ; B254 7d3032
        BNE    hit_special_end          ; B257 2623
        CLR    pl_action                ; B259 7f311a
        INC    contact_lock             ; B25C 7c3032
        INC    pl_hit_event             ; B25F 7c3132
        INC    pl_hit_by_shot           ; B262 7c315d
        JSR    player_take_hit          ; B265 bd8626
        BRA    hit_special_end          ; B268 2012
hit_special_next
        LDA    <tmp_50                  ; B26A 9650
        CMPA   #$03                     ; B26C 8103
        BNE    hit_special_step         ; B26E 2605
        DEC    <tmp_50                  ; B270 0a50
        LEAX   <$20,X                   ; B272 308820
hit_special_step
        LEAX   <$20,X                   ; B275 308820
        DEC    <tmp_50                  ; B278 0a50
        BNE    hit_special_loop         ; B27A 26aa
hit_special_end
        RTS                             ; B27C 39

* ---- every 256 frames from the second loop on: start a flying bird (type 8) at a fixed position in
* the slot at $3320 and, if possible, the rock it carries (type 9) just below it in the first projectile slot
spawn_periodic_hazard
        LDA    <loop_count              ; B27D 967a
        BEQ    update_projectiles_end   ; B27F 278b
        LDA    <frame_count_lo          ; B281 9620
        ANDA   #$FF                     ; B283 84ff
        BNE    update_projectiles_end   ; B285 2685
        LDX    #hazard_ix               ; B287 8e3330
        LDA    <<-$10,X                 ; B28A a610
        LBNE   update_projectiles_end   ; B28C 1026ff7c
        INC    <<-$10,X                 ; B290 6c10
        CLR    <<-$0F,X                 ; B292 6f11
        LDA    #$08                     ; B294 8608
        STA    <<4,X                    ; B296 a704
        LDD    #$0000                   ; B298 cc0000
        STD    <<2,X                    ; B29B ed02
        STA    <<7,X                    ; B29D a707
        LDD    #$E000                   ; B29F cce000
        STD    <<$0E,X                  ; B2A2 ed0e
        STD    <<-$0A,X                 ; B2A4 ed16
        LDD    #$1000                   ; B2A6 cc1000
        STD    <<-$0C,X                 ; B2A9 ed14
        LDA    #$10                     ; B2AB 8610
        STA    <<$0D,X                  ; B2AD a70d
        LDD    #$0180                   ; B2AF cc0180
        STD    <<5,X                    ; B2B2 ed05
        LDD    #$0100                   ; B2B4 cc0100
        STD    <<-2,X                   ; B2B7 ed1e
        JSR    set_anim_from_state      ; B2B9 bd660f
        LDA    boss_state               ; B2BC b632a1
        CMPA   #$09                     ; B2BF 8109
        BEQ    hit_special_end          ; B2C1 27b9
        LDA    <$10,X                   ; B2C3 a68810
        BNE    hit_special_end          ; B2C6 26b4
        LDA    <$26,X                   ; B2C8 a68826
        BNE    hit_special_end          ; B2CB 26af
        INC    <<-$0F,X                 ; B2CD 6c11
        LEAX   <$20,X                   ; B2CF 308820
        CLR    <<-$0F,X                 ; B2D2 6f11
        INC    <<-$10,X                 ; B2D4 6c10
        LDA    #$09                     ; B2D6 8609
        STA    <<4,X                    ; B2D8 a704
        LDA    <-$2C,X                  ; B2DA a688d4
        STA    <<-$0C,X                 ; B2DD a714
        LDA    <-$2A,X                  ; B2DF a688d6
        SUBA   #$0C                     ; B2E2 800c
        STA    <<-$0A,X                 ; B2E4 a716
        LDD    #$FD00                   ; B2E6 ccfd00
        STD    ,X                       ; B2E9 ed84
        JMP    set_anim_from_state      ; B2EB 7e660f

* ---- if every active enemy slot has +2 set, clear it on the first active one
ensure_one_enemy_flag_clear
        LDX    #enemy_ix                ; B2EE 8e31b0
        LDB    #$03                     ; B2F1 c603
        LDA    <boss_round              ; B2F3 9698
        CMPA   #$01                     ; B2F5 8101
        BEQ    enemy_flag_scan          ; B2F7 2702
enemy_flag_scan_start
        LDB    #$05                     ; B2F9 c605
enemy_flag_scan
        LDA    <<-$10,X                 ; B2FB a610
        BEQ    enemy_flag_scan_next     ; B2FD 2704
        LDA    <<2,X                    ; B2FF a602
        BEQ    enemy_flag_end           ; B301 2719
enemy_flag_scan_next
        LEAX   <$40,X                   ; B303 308840
        DECB                            ; B306 5a
        BNE    enemy_flag_scan          ; B307 26f2
enemy_flag_clear_one
        LDX    #enemy_ix                ; B309 8e31b0
        LDB    #$05                     ; B30C c605
enemy_flag_find_active
        LDA    <<-$10,X                 ; B30E a610
        BEQ    enemy_flag_find_next     ; B310 2704
        CLR    <<2,X                    ; B312 6f02
        BRA    enemy_flag_end           ; B314 2006
enemy_flag_find_next
        LEAX   <$40,X                   ; B316 308840
        DECB                            ; B319 5a
        BNE    enemy_flag_find_active   ; B31A 26f2
enemy_flag_end
        RTS                             ; B31C 39

* ---- no enemy active for $F0 frames while enemies_left != 0: spawn_pending = enemies_left, boss_round = 0
* (with enemies_left = 0: boss_round is cleared at once)
check_all_enemies_gone
        LDX    #enemy_ix                ; B31D 8e31b0
        LDB    #$05                     ; B320 c605
enemies_gone_scan
        LDA    <<-$10,X                 ; B322 a610
        BNE    enemies_gone_reset_timer ; B324 2620
        LEAX   <$40,X                   ; B326 308840
        DECB                            ; B329 5a
        BNE    enemies_gone_scan        ; B32A 26f6
        LDA    <enemies_left            ; B32C 9687
        BEQ    enemies_gone_no_event    ; B32E 2714
        LDA    spawn_pending            ; B330 b63066
        BNE    enemies_gone_reset_timer ; B333 2611
        INC    idle_spawn_timer         ; B335 7c3198
        LDA    idle_spawn_timer         ; B338 b63198
        CMPA   #$F0                     ; B33B 81f0
        BCS    enemies_gone_end         ; B33D 250a
        LDA    <enemies_left            ; B33F 9687
        STA    spawn_pending            ; B341 b73066
enemies_gone_no_event
        CLR    <boss_round              ; B344 0f98
enemies_gone_reset_timer
        CLR    idle_spawn_timer         ; B346 7f3198
enemies_gone_end
        RTS                             ; B349 39

* ---- round time limit: count stage_timer down once per frame
update_time_limit
        LDD    <stage_timer             ; B34A dc85
        SUBD   #$0001                   ; B34C 830001
        STD    <stage_timer             ; B34F dd85
        CMPD   #$0280                   ; B351 10830280  near the end: hurry_active
        BNE    time_limit_check_zero    ; B355 2606
        LDA    #$01                     ; B357 8601
        STA    hurry_active             ; B359 b73068
        RTS                             ; B35C 39
time_limit_check_zero
        LDD    <stage_timer             ; B35D dc85
        BNE    time_limit_end           ; B35F 2611
        LDA    <round_end_flag          ; B361 96c2
        BNE    time_limit_end           ; B363 260d
        LDA    #$02                     ; B365 8602  reached zero: round_end_flag = 2 (time over)
        STA    <round_end_flag          ; B367 97c2
        CLR    pl_action                ; B369 7f311a
        CLR    item_on                  ; B36C 7f3160
        CLR    shot2_on                 ; B36F 7f3180
time_limit_end
        RTS                             ; B372 39

* ---- only while boss_round = 1: the enemy in slot $3260 throws into projectile slot $33B0
special_enemy_try_throw
        LDA    <boss_round              ; B373 9698
        CMPA   #$01                     ; B375 8101
        BNE    special_throw_end        ; B377 264d
        LDA    <stage_in_loop           ; B379 9679
        CMPA   #$02                     ; B37B 8102
        BEQ    special_throw_end        ; B37D 2747
        CMPA   #$03                     ; B37F 8103
        BEQ    special_throw_end        ; B381 2743
        LDA    <difficulty              ; B383 967c
        CMPA   #$04                     ; B385 8104
        BLS    special_throw_end        ; B387 233d
        CMPA   #$20                     ; B389 8120
        BCS    special_throw_rate_limit ; B38B 2502
        LDA    #$1F                     ; B38D 861f
special_throw_rate_limit
        LDU    #attack_rate_mask_tbl    ; B38F cee28d
        LDA    A,U                      ; B392 a6c6
        STA    <tmp_50                  ; B394 9750
        LDA    <frame_count_lo          ; B396 9620
        ANDA   <tmp_50                  ; B398 9450
        BNE    special_throw_end        ; B39A 262a
        LDX    #boss_body_ix            ; B39C 8e3270
        LDA    <<-$10,X                 ; B39F a610
        BEQ    special_throw_end        ; B3A1 2723
        LDA    <<-$0A,X                 ; B3A3 a616
        CMPA   pl_floor_y               ; B3A5 b1311b
        BNE    special_throw_end        ; B3A8 261c
        LDB    <<-3,X                   ; B3AA e61d
        LDA    <<-$0C,X                 ; B3AC a614
        SUBA   pl_x                     ; B3AE b03104
        BCC    special_throw_check_right ; B3B1 2406
        CMPB   #$00                     ; B3B3 c100
        BNE    special_throw_end        ; B3B5 260f
        BRA    special_throw_check_distance ; B3B7 2004
special_throw_check_right
        CMPB   #$02                     ; B3B9 c102
        BNE    special_throw_end        ; B3BB 2609
special_throw_check_distance
        ADDA   #$50                     ; B3BD 8b50
        CMPA   #$A0                     ; B3BF 81a0
        BLS    special_throw_end        ; B3C1 2303
        JSR    spawn_special_projectile ; B3C3 bdb3c7
special_throw_end
        RTS                             ; B3C6 39

* ---- like spawn_projectile, fixed slot; types 10 and up also change the thrower's animation
spawn_special_projectile
        LDX    #boss_body_ix            ; B3C7 8e3270
        LDA    <<-$0F,X                 ; B3CA a611
        CMPA   #$10                     ; B3CC 8110
        BCC    special_throw_end        ; B3CE 24f6
        LDA    <<-$0C,X                 ; B3D0 a614
        ADDA   #$08                     ; B3D2 8b08
        ADDA   #$18                     ; B3D4 8b18
        CMPA   #$30                     ; B3D6 8130
        BCS    special_throw_end        ; B3D8 25ec
        LDU    #spr33A0_ix              ; B3DA ce33b0
        LDA    <<6,U                    ; B3DD a646
        BNE    special_throw_end        ; B3DF 26e5
        LDA    <<-$10,U                 ; B3E1 a650
        BNE    special_throw_end        ; B3E3 26e1
        CLR    <<-$0F,U                 ; B3E5 6f51
        CLR    <<4,U                    ; B3E7 6f44
        CLR    <<-$0D,X                 ; B3E9 6f13
        INC    <<6,U                    ; B3EB 6c46
        LDA    <<-$0C,X                 ; B3ED a614
        ADDA   #$08                     ; B3EF 8b08
        STA    <<-$0C,U                 ; B3F1 a754
        LDA    <<-$0A,X                 ; B3F3 a616
        ADDA   #$04                     ; B3F5 8b04
        STA    <<-$0A,U                 ; B3F7 a756
        LDA    #$10                     ; B3F9 8610
        STA    <<3,U                    ; B3FB a743
        LDY    #special_projectile_anim_dir0 ; B3FD 108ec2c7
        LDA    <<-3,X                   ; B401 a61d
        BEQ    special_anim_set         ; B403 2704
        LDY    #special_projectile_anim_dir1 ; B405 108ec2d5
special_anim_set
        STY    <<-6,U                   ; B409 10af5a
        CLRA                            ; B40C 4f
        STA    <<-4,U                   ; B40D a75c
        LDY    #$0280                   ; B40F 108e0280
        LDB    <<-$0C,X                 ; B413 e614
        ADDB   #$80                     ; B415 cb80
        LDA    <<-3,X                   ; B417 a61d
        STA    <<-3,U                   ; B419 a75d
        BEQ    special_velocity_set     ; B41B 2704
        LDY    #$FD80                   ; B41D 108efd80
special_velocity_set
        STB    <<2,U                    ; B421 e742
        TFR    Y,D                      ; B423 1f20
        STD    <<-2,U                   ; B425 ed5e
        LDD    #$0000                   ; B427 cc0000
        STD    ,U                       ; B42A edc4
        STU    <$26,X                   ; B42C ef8826
        LDA    <<-$0F,X                 ; B42F a611
        STA    <<$0C,X                  ; B431 a70c
        LDA    #$10                     ; B433 8610
        STA    <<-$0F,X                 ; B435 a711
        LDA    #$20                     ; B437 8620
        STA    <<$0A,X                  ; B439 a70a
        LDU    #boss_throw_anim_ptr_tbl ; B43B cef89b
        LDA    <<4,X                    ; B43E a604
        CMPA   #$0A                     ; B440 810a
        BCS    special_spawn_end        ; B442 250e
        SUBA   #$0A                     ; B444 800a
        LSLA                            ; B446 48
        LDU    A,U                      ; B447 eec6
        LDB    <<-3,X                   ; B449 e61d
        BEQ    special_anim_select      ; B44B 2702
        LDB    #$01                     ; B44D c601
special_anim_select
        JMP    start_anim_4sprite       ; B44F 7e664e
special_spawn_end
        RTS                             ; B452 39
