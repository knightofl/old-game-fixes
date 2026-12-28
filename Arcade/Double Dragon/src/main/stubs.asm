* stubs - starts at $F900

* Call stubs. "_push/_pop": the bank of the caller is saved in one byte per target bank and restored; "_or": the current bank must be 0,
* because the bank bits are only added. A, B, X, Y, U and the carry reach the routine and come back unchanged, N and Z do not
* (bank1_pop and bank0_select_cc keep all flags).
* call b5:6ED3 through its vector b5:4096. From any bank, returns to it
far_rank_add_p1
        JSR    bank5_push               ; F900 bdfc28
        JSR    v_rank_add_p1            ; F903 bd4096
        JSR    bank5_pop                ; F906 bdfc3a
        RTS                             ; F909 39

* call b5:6F1A through its vector b5:4099. From any bank, returns to it
far_rank_add_p2
        JSR    bank5_push               ; F90A bdfc28  not seen in the runs: only when player 2 goes on alone (b1:5738)
        JSR    v_rank_add_p2            ; F90D bd4099
        JSR    bank5_pop                ; F910 bdfc3a
        RTS                             ; F913 39

* call b5:6F61 through its vector b5:409C. From any bank, returns to it
far_rank_add_nearer
        JSR    bank5_push               ; F914 bdfc28
        JSR    v_rank_add_nearer        ; F917 bd409c
        JSR    bank5_pop                ; F91A bdfc3a
        RTS                             ; F91D 39

* call b5:7011 through its vector b5:4084. From any bank, returns to it
far_rank_assign_p1
        JSR    bank5_push               ; F91E bdfc28
        JSR    v_rank_assign_p1         ; F921 bd4084
        JSR    bank5_pop                ; F924 bdfc3a
        RTS                             ; F927 39

* call b5:708A through its vector b5:4087. From any bank, returns to it
far_rank_assign_p2
        JSR    bank5_push               ; F928 bdfc28  not seen in the runs: only while player 1 is out (b1:584F)
        JSR    v_rank_assign_p2         ; F92B bd4087
        JSR    bank5_pop                ; F92E bdfc3a
        RTS                             ; F931 39

* call b5:7103 through its vector b5:407B. From any bank, returns to it
far_rank_assign_both
        JSR    bank5_push               ; F932 bdfc28
        JSR    v_rank_assign_both       ; F935 bd407b
        JSR    bank5_pop                ; F938 bdfc3a
        RTS                             ; F93B 39

* call b5:6BE1 through its vector b5:4090. From any bank, returns to it
far_enemy_face_target
        JSR    bank5_push               ; F93C bdfc28
        JSR    v_enemy_face_target      ; F93F bd4090
        JSR    bank5_pop                ; F942 bdfc3a
        RTS                             ; F945 39

* call b0:42D3 through its vector b0:401B. From any bank, returns to it
far_score_add
        JSR    bank0_push               ; F946 bdfb24
        JSR    v_score_add              ; F949 bd401b
        JSR    bank0_pop                ; F94C bdfb34
        RTS                             ; F94F 39

* call b5:7103 through its vector b5:407E. From any bank, returns to it; no caller
far_rank_assign_both_f950
        JSR    bank5_push               ; F950 bdfc28
        JSR    v_rank_assign_both_407e  ; F953 bd407e
        JSR    bank5_pop                ; F956 bdfc3a
        RTS                             ; F959 39
        FCB    $5A,$FF,$FF,$FF,$FF,$FF  ; F95A  low byte of its own address, see $E06C

* call b5:68D0 through its vector b5:4069. From bank 0, returns to bank 0
far_enemy_remove_far
        JSR    bank5_or                 ; F960 bdfc82
        JSR    v_enemy_remove_far       ; F963 bd4069
        JSR    bank0_select             ; F966 bdfc8f
        RTS                             ; F969 39

* call b5:6945 through its vector b5:406F. From bank 0, returns to bank 0
far_enemy_throw_item
        JSR    bank5_or                 ; F96A bdfc82
        JSR    v_enemy_throw_item       ; F96D bd406f
        JSR    bank0_select             ; F970 bdfc8f
        RTS                             ; F973 39

* call b5:6ABD through its vector b5:408A. From bank 0, returns to bank 0
far_type2_try_shot
        JSR    bank5_or                 ; F974 bdfc82
        JSR    v_type2_try_shot         ; F977 bd408a
        JSR    bank0_select             ; F97A bdfc8f
        RTS                             ; F97D 39

* call b5:6B2B through its vector b5:408D. From bank 0, returns to bank 0
far_enemies_leave
        JSR    bank5_or                 ; F97E bdfc82
        JSR    v_enemies_leave          ; F981 bd408d
        JSR    bank0_select             ; F984 bdfc8f
        RTS                             ; F987 39

* call b1:5E19 through its vector b1:4012. From bank 0, returns to bank 0
far_floor_probe
        JSR    bank1_or                 ; F988 bdbb40
        JSR    v_floor_probe            ; F98B bd4012
        JSR    bank0_select_cc          ; F98E bdbb4d
        RTS                             ; F991 39

* call b5:66F1 through its vector b5:4063. From bank 0, returns to bank 0
far_enemy_item_contact
        JSR    bank5_or                 ; F992 bdfc82
        JSR    v_enemy_item_contact     ; F995 bd4063
        JSR    bank0_select             ; F998 bdfc8f
        RTS                             ; F99B 39

* call b1:56F5 through its vector b1:4015. From bank 0, returns to bank 0
far_enemies_measure
        JSR    bank1_or                 ; F99C bdbb40
        JSR    v_enemies_measure        ; F99F bd4015
        JSR    bank0_select_cc          ; F9A2 bdbb4d
        RTS                             ; F9A5 39

* call b5:6F7F through its vector b5:409F. From bank 0, returns to bank 0
far_rank_sort_all
        JSR    bank5_or                 ; F9A6 bdfc82
        JSR    v_rank_sort_all          ; F9A9 bd409f
        JSR    bank0_select             ; F9AC bdfc8f
        RTS                             ; F9AF 39

* call b1:57F6 through its vector b1:4018. From bank 0, returns to bank 0
far_enemies_rank
        JSR    bank1_or                 ; F9B0 bdbb40
        JSR    v_enemies_rank           ; F9B3 bd4018
        JSR    bank0_select_cc          ; F9B6 bdbb4d
        RTS                             ; F9B9 39

* call b1:519C through its vector b1:401B. From bank 0, returns to bank 0
far_enemies_seek_items
        JSR    bank1_or                 ; F9BA bdbb40
        JSR    v_enemies_seek_items     ; F9BD bd401b
        JSR    bank0_select_cc          ; F9C0 bdbb4d
        RTS                             ; F9C3 39

* call b1:4313 through its vector b1:401E. From bank 0, returns to bank 0
far_enemy_state0_ai
        JSR    bank1_or                 ; F9C4 bdbb40
        JSR    v_enemy_state0_ai        ; F9C7 bd401e
        JSR    bank0_select_cc          ; F9CA bdbb4d
        RTS                             ; F9CD 39

* call b1:4AF7 through its vector b1:4021. From bank 0, returns to bank 0
far_enemy_state6_hold
        JSR    bank1_or                 ; F9CE bdbb40  not seen in the runs: enemy state 6, holding a player
        JSR    v_enemy_state6_hold      ; F9D1 bd4021
        JSR    bank0_select_cc          ; F9D4 bdbb4d
        RTS                             ; F9D7 39

* call b1:4B7B through its vector b1:4024. From bank 0, returns to bank 0
far_enemy_state10_ambush
        JSR    bank1_or                 ; F9D8 bdbb40
        JSR    v_enemy_state10_ambush   ; F9DB bd4024
        JSR    bank0_select_cc          ; F9DE bdbb4d
        RTS                             ; F9E1 39

* call b1:4C0E through its vector b1:4027. From bank 0, returns to bank 0
far_enemy_state11_leap
        JSR    bank1_or                 ; F9E2 bdbb40
        JSR    v_enemy_state11_leap     ; F9E5 bd4027
        JSR    bank0_select_cc          ; F9E8 bdbb4d
        RTS                             ; F9EB 39
        FCB    $EC,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; F9EC  low byte of its own address, see $E06C
        FCB    $FF,$FF,$FF,$FF          ; F9FC

* call b5:6447 through its vector b5:4057. From any bank, returns to it
far_print_number
        JSR    bank5_push               ; FA00 bdfc28
        JSR    v_print_number           ; FA03 bd4057
        JSR    bank5_pop                ; FA06 bdfc3a
        RTS                             ; FA09 39
        FCB    $FF,$FF,$FF,$FF,$FF,$FF  ; FA0A

* call b1:513E through its vector b1:403C. From any bank, returns to it; no caller
far_heading_reverse
        JSR    bank1_push               ; FA10 bdfda0
        JSR    v_heading_reverse        ; FA13 bd403c
        JSR    bank1_pop                ; FA16 bdfdb2
        RTS                             ; FA19 39

* call b1:5171 through its vector b1:4054. From any bank, returns to it
far_face_partner
        JSR    bank1_push               ; FA1A bdfda0
        JSR    v_face_partner           ; FA1D bd4054
        JSR    bank1_pop                ; FA20 bdfdb2
        RTS                             ; FA23 39

* call b1:529F through its vector b1:4051. From any bank, returns to it
far_obj_move_collide
        JSR    bank1_push               ; FA24 bdfda0
        JSR    v_obj_move_collide       ; FA27 bd4051
        JSR    bank1_pop                ; FA2A bdfdb2
        RTS                             ; FA2D 39

* call b1:530A through its vector b1:404E. From any bank, returns to it
far_obj_move_commit
        JSR    bank1_push               ; FA2E bdfda0
        JSR    v_obj_move_commit        ; FA31 bd404e
        JSR    bank1_pop                ; FA34 bdfdb2
        RTS                             ; FA37 39

* call b1:4E4B through its vector b1:404B. From any bank, returns to it
far_climb_move
        JSR    bank1_push               ; FA38 bdfda0
        JSR    v_climb_move             ; FA3B bd404b
        JSR    bank1_pop                ; FA3E bdfdb2
        RTS                             ; FA41 39

* call b1:4F7E through its vector b1:4045. From any bank, returns to it; no caller
far_climb_step_top
        JSR    bank1_push               ; FA42 bdfda0
        JSR    v_climb_step_top         ; FA45 bd4045
        JSR    bank1_pop                ; FA48 bdfdb2
        RTS                             ; FA4B 39

* call b1:4FFD through its vector b1:4048. From any bank, returns to it; no caller
far_climb_step_bottom
        JSR    bank1_push               ; FA4C bdfda0
        JSR    v_climb_step_bottom      ; FA4F bd4048
        JSR    bank1_pop                ; FA52 bdfdb2
        RTS                             ; FA55 39

* call b5:5829 through its vector b5:401B. From bank 0, returns to bank 0
far_stage_items_update
        JSR    bank5_or                 ; FA56 bdfc82
        JSR    v_stage_items_update     ; FA59 bd401b
        JSR    bank0_select             ; FA5C bdfc8f
        RTS                             ; FA5F 39

* call b1:512B through its vector b1:403F. From any bank, returns to it
far_heading_to_target_x
        JSR    bank1_push               ; FA60 bdfda0
        JSR    v_heading_to_target_x    ; FA63 bd403f
        JSR    bank1_pop                ; FA66 bdfdb2
        RTS                             ; FA69 39
        FCB    $FF,$FF,$FF,$FF,$FF,$FF  ; FA6A

* call b5:6608 through its vector b5:405A. From bank 0, returns to bank 0
far_hud_draw_lives
        JSR    bank5_or                 ; FA70 bdfc82  not seen in the runs: extra life by score (b0:438E)
        JSR    v_hud_draw_lives         ; FA73 bd405a
        JSR    bank0_select             ; FA76 bdfc8f
        RTS                             ; FA79 39
        FCB    $FF,$FF,$FF,$FF,$FF,$FF  ; FA7A

* call b4:780C through its vector b4:7800. From bank 3, returns to bank 3
far_fade_update
        JSR    bank4_set                ; FA80 bdfa8a
        JSR    b4_fade_update           ; FA83 bd7800
        JSR    bank3_set                ; FA86 bdff9c
        RTS                             ; FA89 39

* Select bank 4. A kept
bank4_set
        PSHS   A                        ; FA8A 3402
        LDA    <bank_shadow             ; FA8C 963a
        ANDA   #$1F                     ; FA8E 841f  out with the old bank
        ORA    #$80                     ; FA90 8a80  bank bits 100
        STA    <bank_shadow             ; FA92 973a
        STA    IO_BANKSWITCH            ; FA94 b73808
        PULS   A,PC                     ; FA97 3582
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF ; FA99

* call b1:6501 through its vector b1:409C. From bank 0, returns to bank 0; A is lost
far_demo_input_read
        LDA    <bank_shadow             ; FAA0 963a
        ANDA   #$1F                     ; FAA2 841f  bank 1 without a subroutine
        ORA    #$20                     ; FAA4 8a20
        STA    <bank_shadow             ; FAA6 973a  A of the caller is lost
        STA    IO_BANKSWITCH            ; FAA8 b73808
        LBSR   v_demo_input_read        ; FAAB 1745ee
        LDA    <bank_shadow             ; FAAE 963a
        ANDA   #$1F                     ; FAB0 841f  bank 0
        STA    <bank_shadow             ; FAB2 973a
        STA    IO_BANKSWITCH            ; FAB4 b73808
        RTS                             ; FAB7 39

* call b1:6526 through its vector b1:409F. From bank 0, returns to bank 0; A is lost
far_demo_input_write
        LDA    <bank_shadow             ; FAB8 963a  never reached: the recorder b0:4492 has no caller
        ANDA   #$1F                     ; FABA 841f  bank 1
        ORA    #$20                     ; FABC 8a20
        STA    <bank_shadow             ; FABE 973a
        STA    IO_BANKSWITCH            ; FAC0 b73808
        LBSR   v_demo_input_write       ; FAC3 1745d9
        LDA    <bank_shadow             ; FAC6 963a
        ANDA   #$1F                     ; FAC8 841f  bank 0
        STA    <bank_shadow             ; FACA 973a
        STA    IO_BANKSWITCH            ; FACC b73808
        RTS                             ; FACF 39

* call b1:4466 through its vector b1:4042. From any bank, returns to it
far_ai_walk
        JSR    bank1_push               ; FAD0 bdfda0
        JSR    v_ai_walk                ; FAD3 bd4042
        JSR    bank1_pop                ; FAD6 bdfdb2
        RTS                             ; FAD9 39

* call b5:725A through its vector b5:4093. From bank 0, returns to bank 0
far_sign_draw
        JSR    bank5_or                 ; FADA bdfc82
        JSR    v_sign_draw              ; FADD bd4093
        JSR    bank0_select             ; FAE0 bdfc8f
        RTS                             ; FAE3 39

* call b5:6608 through its vector b5:405A. From bank 0, returns to bank 0
far_hud_draw_lives_fae4
        JSR    bank5_or                 ; FAE4 bdfc82  not seen in the runs: start of the duel of the two players at the end of mission 3 ($B0BB)
        JSR    v_hud_draw_lives         ; FAE7 bd405a
        JSR    bank0_select             ; FAEA bdfc8f
        RTS                             ; FAED 39

* call b5:735C through its vector b5:40C3. From bank 0, returns to bank 0
far_attack_prepare
        JSR    bank5_or                 ; FAEE bdfc82
        JSR    v_attack_prepare         ; FAF1 bd40c3
        JSR    bank0_select             ; FAF4 bdfc8f
        RTS                             ; FAF7 39

* jump to b0:42D3 through its vector b0:401B; bank 0 must be selected
far_score_add_faf8
        JMP    v_score_add              ; FAF8 7e401b
        FCB    $FB,$FF,$FF,$FF,$FF      ; FAFB  low byte of its own address, see $E06C

* call b4:4000. From any bank, returns to it; A is lost
far_col_map_check
        LDA    <bank_shadow             ; FB00 963a
        STA    bank_save_4              ; FB02 b70e45  bank of the caller
        ANDA   #$1F                     ; FB05 841f  bank 4
        ORA    #$80                     ; FB07 8a80
        STA    <bank_shadow             ; FB09 973a
        STA    IO_BANKSWITCH            ; FB0B b73808
        JSR    col_map_check            ; FB0E bd4000  the routine is the start of the bank, no vector
        LDA    <bank_shadow             ; FB11 963a
        ANDA   #$1F                     ; FB13 841f
        STA    <bank_shadow             ; FB15 973a
        LDA    bank_save_4              ; FB17 b60e45  back to the bank of the caller, other bits as they are now
        ANDA   #$E0                     ; FB1A 84e0
        ORA    <bank_shadow             ; FB1C 9a3a
        STA    <bank_shadow             ; FB1E 973a
        STA    IO_BANKSWITCH            ; FB20 b73808
        RTS                             ; FB23 39

* Save the bank in bank_save_0 and select bank 0. A kept. Not nestable: one save byte for all calls
bank0_push
        PSHS   A                        ; FB24 3402
        LDA    <bank_shadow             ; FB26 963a
        STA    bank_save_0              ; FB28 b70e44  one level only
        ANDA   #$1F                     ; FB2B 841f
        STA    <bank_shadow             ; FB2D 973a  bank 0
        STA    IO_BANKSWITCH            ; FB2F b73808
        PULS   A,PC                     ; FB32 3582

* Back to the bank in bank_save_0. A and the carry kept. The old bank bits need no clearing, bank 0 has none
bank0_pop
        PSHS   A                        ; FB34 3402
        LDA    bank_save_0              ; FB36 b60e44
        ANDA   #$E0                     ; FB39 84e0  only the bank bits of the saved value
        ORA    <bank_shadow             ; FB3B 9a3a
        STA    <bank_shadow             ; FB3D 973a
        STA    IO_BANKSWITCH            ; FB3F b73808
        PULS   A,PC                     ; FB42 3582

* call b0:46E0 through its vector b0:4003. From any bank, returns to it
far_object_direction8
        JSR    bank0_push               ; FB44 bdfb24
        JSR    v_object_direction8      ; FB47 bd4003
        JSR    bank0_pop                ; FB4A bdfb34
        RTS                             ; FB4D 39

* call b0:45D7 through its vector b0:4006. From any bank, returns to it
far_object_delta_xy
        JSR    bank0_push               ; FB4E bdfb24
        JSR    v_object_delta_xy        ; FB51 bd4006
        JSR    bank0_pop                ; FB54 bdfb34
        RTS                             ; FB57 39

* call b0:401E through its vector b0:4009. From any bank, returns to it
far_object_move
        JSR    bank0_push               ; FB58 bdfb24
        JSR    v_object_move            ; FB5B bd4009
        JSR    bank0_pop                ; FB5E bdfb34
        RTS                             ; FB61 39

* call b0:4804 through its vector b0:400C. From any bank, returns to it
far_ballistic_start
        JSR    bank0_push               ; FB62 bdfb24
        JSR    v_ballistic_start        ; FB65 bd400c
        JSR    bank0_pop                ; FB68 bdfb34
        RTS                             ; FB6B 39

* call b0:47DB through its vector b0:400F. From any bank, returns to it
far_speed_x_negate
        JSR    bank0_push               ; FB6C bdfb24
        JSR    v_speed_x_negate         ; FB6F bd400f
        JSR    bank0_pop                ; FB72 bdfb34
        RTS                             ; FB75 39

* call b0:45B1 through its vector b0:4012. From any bank, returns to it
far_random
        JSR    bank0_push               ; FB76 bdfb24
        JSR    v_random                 ; FB79 bd4012
        JSR    bank0_pop                ; FB7C bdfb34
        RTS                             ; FB7F 39

* call b0:46A3 through its vector b0:4015. From any bank, returns to it; no caller
far_object_on_screen
        JSR    bank0_push               ; FB80 bdfb24
        JSR    v_object_on_screen       ; FB83 bd4015
        JSR    bank0_pop                ; FB86 bdfb34
        RTS                             ; FB89 39

* call b5:4DD9 through its vector b5:4006. From any bank, returns to it
far_enemy_attack_execute
        JSR    bank5_push               ; FB8A bdfc28
        JSR    v_enemy_attack_execute   ; FB8D bd4006
        JSR    bank5_pop                ; FB90 bdfc3a
        RTS                             ; FB93 39

* call b5:510F through its vector b5:4009. From any bank, returns to it
far_enemy_attack_plan
        JSR    bank5_push               ; FB94 bdfc28
        JSR    v_enemy_attack_plan      ; FB97 bd4009
        JSR    bank5_pop                ; FB9A bdfc3a
        RTS                             ; FB9D 39

* call b5:6C1A through its vector b5:406C. From any bank, returns to it
far_enemy_try_ladder
        JSR    bank5_push               ; FB9E bdfc28
        JSR    v_enemy_try_ladder       ; FBA1 bd406c
        JSR    bank5_pop                ; FBA4 bdfc3a
        RTS                             ; FBA7 39

* call b5:6D17 through its vector b5:40A2. From any bank, returns to it
far_enemy_mode_f_check
        JSR    bank5_push               ; FBA8 bdfc28
        JSR    v_enemy_mode_f_check     ; FBAB bd40a2
        JSR    bank5_pop                ; FBAE bdfc3a
        RTS                             ; FBB1 39
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FBB2

* call b1:5C88 through its vector b1:4006. From bank 0, returns to bank 0
far_floor_conveyor
        JSR    bank1_or                 ; FBC0 bdbb40
        JSR    v_floor_conveyor         ; FBC3 bd4006
        JSR    bank0_select_cc          ; FBC6 bdbb4d
        RTS                             ; FBC9 39

* call b1:5CEE through its vector b1:4009. From bank 0, returns to bank 0
far_floor_pit_4
        JSR    bank1_or                 ; FBCA bdbb40
        JSR    v_floor_pit_4            ; FBCD bd4009
        JSR    bank0_select_cc          ; FBD0 bdbb4d
        RTS                             ; FBD3 39

* call b1:5DD0 through its vector b1:400C. From bank 0, returns to bank 0
far_floor_pit_6
        JSR    bank1_or                 ; FBD4 bdbb40
        JSR    v_floor_pit_6            ; FBD7 bd400c
        JSR    bank0_select_cc          ; FBDA bdbb4d
        RTS                             ; FBDD 39

* call b1:5DDA through its vector b1:400F. From bank 0, returns to bank 0
far_floor_hazard_5
        JSR    bank1_or                 ; FBDE bdbb40
        JSR    v_floor_hazard_5         ; FBE1 bd400f
        JSR    bank0_select_cc          ; FBE4 bdbb4d
        RTS                             ; FBE7 39

* call b1:61BA through its vector b1:406F. From bank 0, returns to bank 0
far_enemy_drop_behind
        JSR    bank1_or                 ; FBE8 bdbb40
        JSR    v_enemy_drop_behind      ; FBEB bd406f
        JSR    bank0_select_cc          ; FBEE bdbb4d
        RTS                             ; FBF1 39

* call b5:43C3 through its vector b5:40C0. From bank 0, returns to bank 0
far_enemy_type2_counter
        JSR    bank5_or                 ; FBF2 bdfc82
        JSR    v_enemy_type2_counter    ; FBF5 bd40c0
        JSR    bank0_select             ; FBF8 bdfc8f
        RTS                             ; FBFB 39
        FCB    $FC,$FF,$FF,$FF          ; FBFC  low byte of its own address, see $E06C

* call b1:5B90 through its vector b1:4039. From any bank, returns to it
far_target_faces_enemy
        JSR    bank1_push               ; FC00 bdfda0
        JSR    v_target_faces_enemy     ; FC03 bd4039
        JSR    bank1_pop                ; FC06 bdfdb2
        RTS                             ; FC09 39

* call b5:5217 through its vector b5:400C. From any bank, returns to it
far_chance_roll
        JSR    bank5_push               ; FC0A bdfc28
        JSR    v_chance_roll            ; FC0D bd400c
        JSR    bank5_pop                ; FC10 bdfc3a
        RTS                             ; FC13 39

* call b5:6BE1 through its vector b5:4090. From any bank, returns to it
far_enemy_face_target_fc14
        JSR    bank5_push               ; FC14 bdfc28
        JSR    v_enemy_face_target      ; FC17 bd4090
        JSR    bank5_pop                ; FC1A bdfc3a
        RTS                             ; FC1D 39

* call b5:5277 through its vector b5:400F. From any bank, returns to it
far_walk_animate
        JSR    bank5_push               ; FC1E bdfc28
        JSR    v_walk_animate           ; FC21 bd400f
        JSR    bank5_pop                ; FC24 bdfc3a
        RTS                             ; FC27 39

* Save the bank in bank_save_5 and select bank 5. A kept
bank5_push
        PSHS   A                        ; FC28 3402
        LDA    <bank_shadow             ; FC2A 963a
        STA    bank_save_5              ; FC2C b70e43  one level only
        ANDA   #$1F                     ; FC2F 841f
        ORA    #$A0                     ; FC31 8aa0  bank bits 101
        STA    <bank_shadow             ; FC33 973a
        STA    IO_BANKSWITCH            ; FC35 b73808
        PULS   A,PC                     ; FC38 3582

* Back to the bank in bank_save_5. A and the carry kept
bank5_pop
        PSHS   A                        ; FC3A 3402
        LDA    <bank_shadow             ; FC3C 963a
        ANDA   #$1F                     ; FC3E 841f
        STA    <bank_shadow             ; FC40 973a  bank 0 in the shadow while the bits are put together
        LDA    bank_save_5              ; FC42 b60e43
        ANDA   #$E0                     ; FC45 84e0  only the bank bits of the saved value
        ORA    <bank_shadow             ; FC47 9a3a
        STA    <bank_shadow             ; FC49 973a
        STA    IO_BANKSWITCH            ; FC4B b73808
        PULS   A,PC                     ; FC4E 3582

* call b5:5FFF through its vector b5:4045. From bank 0, returns to bank 0
far_text_print
        JSR    bank5_or                 ; FC50 bdfc82
        JSR    v_text_print             ; FC53 bd4045
        JSR    bank0_select             ; FC56 bdfc8f
        RTS                             ; FC59 39

* call b5:6084 through its vector b5:4048. From bank 0, returns to bank 0
far_hud_draw
        JSR    bank5_or                 ; FC5A bdfc82
        JSR    v_hud_draw               ; FC5D bd4048
        JSR    bank0_select             ; FC60 bdfc8f
        RTS                             ; FC63 39

* call b5:606B through its vector b5:404B. From bank 0, returns to bank 0; no caller
far_text_put_char
        JSR    bank5_or                 ; FC64 bdfc82
        JSR    v_text_put_char          ; FC67 bd404b
        JSR    bank0_select             ; FC6A bdfc8f
        RTS                             ; FC6D 39

* call b5:6094 through its vector b5:404E. From bank 0, returns to bank 0; no caller
far_hud_draw_marks
        JSR    bank5_or                 ; FC6E bdfc82
        JSR    v_hud_draw_marks         ; FC71 bd404e
        JSR    bank0_select             ; FC74 bdfc8f
        RTS                             ; FC77 39

* call b5:6447 through its vector b5:4057. From bank 0, returns to bank 0
far_print_number_fc78
        JSR    bank5_or                 ; FC78 bdfc82
        JSR    v_print_number           ; FC7B bd4057
        JSR    bank0_select             ; FC7E bdfc8f
        RTS                             ; FC81 39

* Select bank 5, from bank 0 only: the bits are added. A kept
bank5_or
        PSHS   A                        ; FC82 3402
        LDA    <bank_shadow             ; FC84 963a
        ORA    #$A0                     ; FC86 8aa0  bank bits 101
        STA    <bank_shadow             ; FC88 973a
        STA    IO_BANKSWITCH            ; FC8A b73808
        PULS   A,PC                     ; FC8D 3582

* Select bank 0. A and the carry kept, N and Z not
bank0_select
        PSHS   A                        ; FC8F 3402
        LDA    <bank_shadow             ; FC91 963a
        ANDA   #$1F                     ; FC93 841f  bank bits 0
        STA    <bank_shadow             ; FC95 973a
        STA    IO_BANKSWITCH            ; FC97 b73808
        PULS   A,PC                     ; FC9A 3582
        FCB    $FF,$FF,$FF,$FF          ; FC9C

* call b5:5321 through its vector b5:4012. From bank 0, returns to bank 0
far_players_place_start
        JSR    bank5_or                 ; FCA0 bdfc82
        JSR    v_players_place_start    ; FCA3 bd4012
        JSR    bank0_select             ; FCA6 bdfc8f
        RTS                             ; FCA9 39

* call b5:53D6 through its vector b5:4018. From bank 0, returns to bank 0
far_player_respawn_place
        JSR    bank5_or                 ; FCAA bdfc82
        JSR    v_player_respawn_place   ; FCAD bd4018
        JSR    bank0_select             ; FCB0 bdfc8f
        RTS                             ; FCB3 39

* call b5:5391 through its vector b5:4015. From bank 0, returns to bank 0
far_player_leave_screen
        JSR    bank5_or                 ; FCB4 bdfc82
        JSR    v_player_leave_screen    ; FCB7 bd4015
        JSR    bank0_select             ; FCBA bdfc8f
        RTS                             ; FCBD 39

* call b5:651B through its vector b5:4051. From bank 0, returns to bank 0
far_clock_init
        JSR    bank5_or                 ; FCBE bdfc82
        JSR    v_clock_init             ; FCC1 bd4051
        JSR    bank0_select             ; FCC4 bdfc8f
        RTS                             ; FCC7 39

* call b5:6568 through its vector b5:4054. From bank 0, returns to bank 0
far_clock_update
        JSR    bank5_or                 ; FCC8 bdfc82
        JSR    v_clock_update           ; FCCB bd4054
        JSR    bank0_select             ; FCCE bdfc8f
        RTS                             ; FCD1 39

* Two more restrictions of the scroll speed: stop at the maximum player distance; mission 1 when the boss is gone (stage_flags b7): no
* scrolling up, and down as long as cam_y >= $2B4, so that the picture comes back to the lift level for the exit walk
scroll_restrict
        JSR    scroll_stop_if_apart     ; FCD2 bde1a1
        LDA    >mission                 ; FCD5 b60036  extended addressing, the only place for these variables
        CMPA   #$01                     ; FCD8 8101
        BNE    loc_FCFB                 ; FCDA 261f  other missions: done
        LDA    stage_flags              ; FCDC b609f2
        BPL    loc_FCFB                 ; FCDF 2a1a  boss still there
        LDD    view_vy                  ; FCE1 fc0a44
        BMI    loc_FCFB                 ; FCE4 2b15  downwards is allowed
        LDD    #$0000                   ; FCE6 cc0000
        STD    view_vy                  ; FCE9 fd0a44
        LDD    >cam_y                   ; FCEC fc003f
        CMPD   #$02B4                   ; FCEF 108302b4  692; the view stood at $0265 in the test runs, so $FCF5 was not reached. It needs a player high up on the crates or a ladder
        BCS    loc_FCFB                 ; FCF3 2506
        LDD    #$FF00                   ; FCF5 ccff00  one pixel down. Not seen in the runs: the view was never higher than $265 in mission 1
        STD    view_vy                  ; FCF8 fd0a44
loc_FCFB
        RTS                             ; FCFB 39
        FCB    $FF,$FF,$FF,$FF          ; FCFC

* jump to the stub for b1:5C88 through its vector b1:4006
far_floor_conveyor_fd00
        JMP    far_floor_conveyor       ; FD00 7efbc0

* jump to the stub for b1:5CEE through its vector b1:4009
far_floor_pit_4_fd03
        JMP    far_floor_pit_4          ; FD03 7efbca

* jump to the stub for b1:5DD0 through its vector b1:400C
far_floor_pit_6_fd06
        JMP    far_floor_pit_6          ; FD06 7efbd4

* jump to the stub for b1:5DDA through its vector b1:400F
far_floor_hazard_5_fd09
        JMP    far_floor_hazard_5       ; FD09 7efbde

* jump to B9B0 in the fixed ROM
far_enemies_update
        JMP    enemies_update           ; FD0C 7eb9b0

* jump to the stub for b1:4313 through its vector b1:401E; no caller
far_enemy_state0_ai_fd0f
        JMP    far_enemy_state0_ai      ; FD0F 7ef9c4

* jump to the stub for b1:5E19 through its vector b1:4012
far_floor_probe_fd12
        JMP    far_floor_probe          ; FD12 7ef988

* jump to BB82 in the fixed ROM
far_items_update
        JMP    items_update             ; FD15 7ebb82

* mission 3 only: call b5:68A2 through its vector b5:40AB. From bank 0, returns to bank 0; A is lost
far_object_bullet_contact
        LDA    <mission                 ; FD18 9636
        CMPA   #$03                     ; FD1A 8103  only the last boss shoots
        BNE    loc_FD27                 ; FD1C 2609
        JSR    bank5_or                 ; FD1E bdfc82
        JSR    v_object_bullet_contact  ; FD21 bd40ab
        JSR    bank0_select             ; FD24 bdfc8f
loc_FD27
        RTS                             ; FD27 39  bank 0 in both cases
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FD28

* call b5:7103 through its vector b5:407E. From bank 0, returns to bank 0; no caller
far_rank_assign_both_fd30
        JSR    bank5_or                 ; FD30 bdfc82
        JSR    v_rank_assign_both_407e  ; FD33 bd407e
        JSR    bank0_select             ; FD36 bdfc8f
        RTS                             ; FD39 39

* call b5:6D61 through its vector b5:40B7. From bank 0, returns to bank 0
far_enemy_remove_mission1
        JSR    bank5_or                 ; FD3A bdfc82
        JSR    v_enemy_remove_mission1  ; FD3D bd40b7
        JSR    bank0_select             ; FD40 bdfc8f
        RTS                             ; FD43 39

* call b5:6E57 through its vector b5:40BD. From bank 0, returns to bank 0
far_enemy_remove_mission2
        JSR    bank5_or                 ; FD44 bdfc82
        JSR    v_enemy_remove_mission2  ; FD47 bd40bd
        JSR    bank0_select             ; FD4A bdfc8f
        RTS                             ; FD4D 39

* call b1:50A7 through its vector b1:4063. From bank 0, returns to bank 0
far_enemy_state13_walk_in
        JSR    bank1_or                 ; FD4E bdbb40
        JSR    v_enemy_state13_walk_in  ; FD51 bd4063
        JSR    bank0_select_cc          ; FD54 bdbb4d
        RTS                             ; FD57 39

* call b1:50A7 through its vector b1:4066. From bank 0, returns to bank 0
far_enemy_state13_walk_in_fd58
        JSR    bank1_or                 ; FD58 bdbb40
        JSR    v_enemy_state14_walk_in  ; FD5B bd4066
        JSR    bank0_select_cc          ; FD5E bdbb4d
        RTS                             ; FD61 39

* call b1:50A7 through its vector b1:4069. From bank 0, returns to bank 0
far_enemy_state13_walk_in_fd62
        JSR    bank1_or                 ; FD62 bdbb40  not seen in the runs: enemy state $15, the third variant of walking in
        JSR    v_enemy_state15_walk_in  ; FD65 bd4069
        JSR    bank0_select_cc          ; FD68 bdbb4d
        RTS                             ; FD6B 39
        FCB    $6C,$FF,$FF,$FF          ; FD6C  low byte of its own address, see $E06C

* call b5:55A8 through its vector b5:4039. From bank 0, returns to bank 0
far_b5_nop_55a8
        JSR    bank5_or                 ; FD70 bdfc82
        JSR    v_b5_nop_55a8            ; FD73 bd4039
        JSR    bank0_select             ; FD76 bdfc8f
        RTS                             ; FD79 39

* call b5:55A9 through its vector b5:403C. From bank 0, returns to bank 0
far_player_grab_from_behind
        JSR    bank5_or                 ; FD7A bdfc82
        JSR    v_player_grab_from_behind ; FD7D bd403c
        JSR    bank0_select             ; FD80 bdfc8f
        RTS                             ; FD83 39

* call b4:4000. From bank 0, returns to bank 0; A is lost on the way in
far_col_map_check_fd84
        LDA    <bank_shadow             ; FD84 963a
        ORA    #$80                     ; FD86 8a80  bank 4 added to bank 0
        STA    <bank_shadow             ; FD88 973a
        STA    IO_BANKSWITCH            ; FD8A b73808
        JSR    col_map_check            ; FD8D bd4000
        JSR    bank0_select             ; FD90 bdfc8f
        RTS                             ; FD93 39
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FD94

* Save the bank in bank_save_1 and select bank 1. A kept
bank1_push
        PSHS   A                        ; FDA0 3402
        LDA    <bank_shadow             ; FDA2 963a
        STA    bank_save_1              ; FDA4 b70e46  one level only
        ANDA   #$1F                     ; FDA7 841f
        ORA    #$20                     ; FDA9 8a20  bank bits 001
        STA    <bank_shadow             ; FDAB 973a
        STA    IO_BANKSWITCH            ; FDAD b73808
        PULS   A,PC                     ; FDB0 3582

* Back to the bank in bank_save_1. A and all flags kept
bank1_pop
        PSHS   A,CC                     ; FDB2 3403
        LDA    <bank_shadow             ; FDB4 963a
        ANDA   #$1F                     ; FDB6 841f
        STA    <bank_shadow             ; FDB8 973a
        LDA    bank_save_1              ; FDBA b60e46  bank of the caller
        ANDA   #$E0                     ; FDBD 84e0
        ORA    <bank_shadow             ; FDBF 9a3a  its bits into the shadow
        STA    <bank_shadow             ; FDC1 973a
        STA    IO_BANKSWITCH            ; FDC3 b73808
        PULS   CC,A,PC                  ; FDC6 3583

* call b3:6FBF through its vector b3:6C12. From bank 5, returns to bank 5; A is lost
far_bullet_spawn
        LDA    <bank_shadow             ; FDC8 963a  in the coverage runs the last boss did not fire (b5:77A5)
        ANDA   #$1F                     ; FDCA 841f
        ORA    #$60                     ; FDCC 8a60  bank bits 011
        STA    <bank_shadow             ; FDCE 973a
        STA    IO_BANKSWITCH            ; FDD0 b73808
        JSR    b3_bullet_spawn          ; FDD3 bd6c12
        LDA    <bank_shadow             ; FDD6 963a
        ANDA   #$1F                     ; FDD8 841f
        ORA    #$A0                     ; FDDA 8aa0  back to bank 5, the only caller is there
        STA    IO_BANKSWITCH            ; FDDC b73808
        STA    <bank_shadow             ; FDDF 973a
        RTS                             ; FDE1 39
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FDE2

* jump to EE30 in the fixed ROM
far_palette_sets_init
        JMP    palette_sets_init        ; FDF0 7eee30

* jump to EE3E in the fixed ROM
far_palette_sets_load
        JMP    palette_sets_load        ; FDF3 7eee3e

* jump to E080 in the fixed ROM
far_stage_scroll_init
        JMP    stage_scroll_init        ; FDF6 7ee080

* jump to E107 in the fixed ROM
far_scroll_update
        JMP    scroll_update            ; FDF9 7ee107

* jump to E90B in the fixed ROM
far_scroll_regs_nmi
        JMP    scroll_regs_nmi          ; FDFC 7ee90b

* jump to E965 in the fixed ROM; no caller
far_dummy_e965
        JMP    dummy_e965               ; FDFF 7ee965
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FE02

* Jump to $4000 of whatever bank is selected; no caller
        JMP    $4000                    ; FE10 7e4000
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FE13

* jump to 9022 in the fixed ROM
far_load_hitbox
        JMP    load_hitbox              ; FE20 7e9022

* jump to B77C in the fixed ROM
far_delay_frames
        JMP    delay_frames             ; FE23 7eb77c
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FE26

* jump to E828 in the fixed ROM
far_bg_vram_address
        JMP    bg_vram_address          ; FE30 7ee828

* jump to ECE6 in the fixed ROM
far_col_cycle_update
        JMP    col_cycle_update         ; FE33 7eece6

* jump to EE3E in the fixed ROM
far_palette_sets_load_fe36
        JMP    palette_sets_load        ; FE36 7eee3e
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF ; FE39

* jump to A6CF in the fixed ROM
far_obj_state_knocked
        JMP    obj_state_knocked        ; FE40 7ea6cf

* jump to 9BEF in the fixed ROM
far_obj_state_hit
        JMP    obj_state_hit            ; FE43 7e9bef

* jump to 9C66 in the fixed ROM
far_obj_state_dazed
        JMP    obj_state_dazed          ; FE46 7e9c66

* jump to 9CB8 in the fixed ROM
far_obj_state_get_up
        JMP    obj_state_get_up         ; FE49 7e9cb8

* jump to 9186 in the fixed ROM
far_obj_state_lying
        JMP    obj_state_lying          ; FE4C 7e9186

* jump to 9E87 in the fixed ROM
far_obj_state_grapple
        JMP    obj_state_grapple        ; FE4F 7e9e87

* jump to A2F7 in the fixed ROM
far_obj_state_fall_out
        JMP    obj_state_fall_out       ; FE52 7ea2f7

* jump to A3A1 in the fixed ROM
far_obj_state_partner_hidden
        JMP    obj_state_partner_hidden ; FE55 7ea3a1

* jump to 9DEC in the fixed ROM
far_obj_state_pick_up
        JMP    obj_state_pick_up        ; FE58 7e9dec

* jump to A8DB in the fixed ROM
* jump to A8DB in the fixed ROM
far_enemy_state8_attack
        JMP    enemy_state_attack       ; FE5B 7ea8db  not seen in the runs: enemy state 8

* jump to A8DB in the fixed ROM
* jump to A8DB in the fixed ROM
far_enemy_state7_attack
        JMP    enemy_state_attack       ; FE5E 7ea8db

* jump to A418 in the fixed ROM
far_obj_state_lift_item
        JMP    obj_state_lift_item      ; FE61 7ea418

* jump to A504 in the fixed ROM
far_state_begin
        JMP    state_begin              ; FE64 7ea504

* jump to A47E in the fixed ROM
far_obj_state_removed_by_terrain
        JMP    obj_state_removed_by_terrain ; FE67 7ea47e  not seen in the runs: enemy state $18, sinks in the water
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FE6A
        FCB    $FF,$FF,$FF,$FF,$FF,$FF  ; FE7A

* jump to b0:401E; bank 0 must be selected
far_object_move_fe80
        JMP    object_move              ; FE80 7e401e

* jump to b0:4652; bank 0 must be selected; no caller
far_object_angle_old
        JMP    object_angle_old         ; FE83 7e4652

* jump to b0:45B1; bank 0 must be selected
far_random_fe86
        JMP    random                   ; FE86 7e45b1

* jump to b0:44DC; bank 0 must be selected
far_palette_queue_add
        JMP    palette_queue_add        ; FE89 7e44dc

* jump to b0:48B1; bank 0 must be selected; no caller
far_div16
        JMP    div16                    ; FE8C 7e48b1

* jump to b0:46E0; bank 0 must be selected; no caller
far_object_direction8_fe8f
        JMP    object_direction8        ; FE8F 7e46e0

* jump to b0:48EB; bank 0 must be selected; no caller
far_div16_8
        JMP    div16_8                  ; FE92 7e48eb

* jump to b0:41C9; bank 0 must be selected
far_clear_zp_tail
        JMP    clear_zp_tail            ; FE95 7e41c9

* jump to b0:41E3; bank 0 must be selected
far_clear_fg_vram
        JMP    clear_fg_vram            ; FE98 7e41e3

* jump to b0:41D6; bank 0 must be selected
far_clear_bg_vram
        JMP    clear_bg_vram            ; FE9B 7e41d6

* jump to b0:4213; bank 0 must be selected
far_clear_sprites
        JMP    clear_sprites            ; FE9E 7e4213

* jump to b0:42B4; bank 0 must be selected
far_flip_screen_set
        JMP    flip_screen_set          ; FEA1 7e42b4

* jump to b0:4231; bank 0 must be selected
far_copy_sprites
        JMP    copy_sprites             ; FEA4 7e4231

* jump to b0:4566; bank 0 must be selected
far_palette_queue_flush
        JMP    palette_queue_flush      ; FEA7 7e4566

* jump to b0:41BF; bank 0 must be selected
far_mem_clear
        JMP    mem_clear                ; FEAA 7e41bf

* jump to b0:41F0; bank 0 must be selected
far_sprites_hide_rest
        JMP    sprites_hide_rest        ; FEAD 7e41f0

* jump to the stub for b5:5FFF through its vector b5:4045
far_text_print_feb0
        JMP    far_text_print           ; FEB0 7efc50

* jump to the stub for b5:6447 through its vector b5:4057
far_print_number_feb3
        JMP    far_print_number_fc78    ; FEB3 7efc78

* jump to b0:44CD; bank 0 must be selected
far_sound_play
        JMP    sound_play               ; FEB6 7e44cd

* jump to b0:4449; bank 0 must be selected
far_input_read
        JMP    input_read               ; FEB9 7e4449

* jump to b0:4736; bank 0 must be selected; no caller
far_draw_list_add_old
        JMP    draw_list_add_old        ; FEBC 7e4736

* jump to b0:45D7; bank 0 must be selected; no caller
far_object_delta_xy_febf
        JMP    object_delta_xy          ; FEBF 7e45d7

* jump to b0:47DB; bank 0 must be selected
far_speed_x_negate_fec2
        JMP    speed_x_negate           ; FEC2 7e47db

* jump to b0:681B; bank 0 must be selected
far_hits_check
        JMP    hits_check               ; FEC5 7e681b

* jump to b0:6D64; bank 0 must be selected; no caller
far_hits_thrown_enemy
        JMP    hits_thrown_enemy        ; FEC8 7e6d64

* jump to b0:47E3; bank 0 must be selected; no caller
far_speed_x_halve
        JMP    speed_x_halve            ; FECB 7e47e3

* jump to b0:47E9; bank 0 must be selected; no caller
far_speed_x_min_one
        JMP    speed_x_min_one          ; FECE 7e47e9

* jump to b0:4804; bank 0 must be selected
far_ballistic_start_fed1
        JMP    ballistic_start          ; FED1 7e4804

* jump to b0:675D; bank 0 must be selected
far_damage_apply
        JMP    damage_apply             ; FED4 7e675d

* jump to b0:5F85; bank 0 must be selected
far_enemies_spawn
        JMP    enemies_spawn            ; FED7 7e5f85

* jump to b0:5B1F; bank 0 must be selected; no caller
far_wall_holes_draw
        JMP    wall_holes_draw          ; FEDA 7e5b1f

* jump to b0:588F; bank 0 must be selected; no caller
far_wall_event
        JMP    wall_event               ; FEDD 7e588f

* jump to b0:5C93; bank 0 must be selected; no caller
far_lift_event
        JMP    lift_event               ; FEE0 7e5c93

* jump to b0:4A6B; bank 0 must be selected
far_title_draw
        JMP    title_draw               ; FEE3 7e4a6b

* jump to b0:51E5; bank 0 must be selected; no caller
far_door_spawn_run
        JMP    door_spawn_run           ; FEE6 7e51e5

* jump to b0:4D9D; bank 0 must be selected
far_areas_init
        JMP    areas_init               ; FEE9 7e4d9d

* jump to b0:4E4B; bank 0 must be selected
far_area_advance
        JMP    area_advance             ; FEEC 7e4e4b

* jump to b0:4E76; bank 0 must be selected
far_scroll_mode_apply
        JMP    scroll_mode_apply        ; FEEF 7e4e76

* jump to b0:4F80; bank 0 must be selected
far_scroll_limit
        JMP    scroll_limit             ; FEF2 7e4f80

* jump to b0:4DDD; bank 0 must be selected
far_mission_events_run
        JMP    mission_events_run       ; FEF5 7e4ddd

* jump to b0:49A0; bank 0 must be selected
far_title_sequence
        JMP    title_sequence           ; FEF8 7e49a0

* jump to b0:46A3; bank 0 must be selected
far_object_on_screen_fefb
        JMP    object_on_screen         ; FEFB 7e46a3

* jump to the stub for b5:5FFF through its vector b5:4045; no caller
far_text_print_fefe
        JMP    far_text_print_ffc9      ; FEFE 7effc9

* jump to b0:4242; bank 0 must be selected
far_msg_slots_run
        JMP    msg_slots_run            ; FF01 7e4242

* jump to b0:488C; bank 0 must be selected; no caller
far_msg_slot_add_old
        JMP    msg_slot_add_old         ; FF04 7e488c
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FF07

* call b1:4100 through its vector b1:4000. From any bank, returns to it
far_draw_list_add
        JSR    bank1_push               ; FF10 bdfda0
        JSR    v_draw_list_add          ; FF13 bd4000
        JSR    bank1_pop                ; FF16 bdfdb2
        RTS                             ; FF19 39

* call b1:411E through its vector b1:4003. From any bank, returns to it
far_draw_list_send
        JSR    bank1_push               ; FF1A bdfda0
        JSR    v_draw_list_send         ; FF1D bd4003
        JSR    bank1_pop                ; FF20 bdfdb2
        RTS                             ; FF23 39

* bank0_push for the NMI: own save byte, because the NMI can interrupt a call through bank0_push
bank0_push_nmi
        PSHS   A                        ; FF24 3402
        LDA    <bank_shadow             ; FF26 963a
        STA    bank_save_nmi            ; FF28 b70e3d
        ANDA   #$1F                     ; FF2B 841f  bank 0
        STA    <bank_shadow             ; FF2D 973a
        STA    IO_BANKSWITCH            ; FF2F b73808
        PULS   A,PC                     ; FF32 3582

* Back to the bank the NMI has interrupted
bank0_pop_nmi
        PSHS   A                        ; FF34 3402
        LDA    <bank_shadow             ; FF36 963a
        ANDA   #$1F                     ; FF38 841f  other bits as they are now: the NMI may have changed the scroll bits
        STA    <bank_shadow             ; FF3A 973a
        LDA    bank_save_nmi            ; FF3C b60e3d
        ANDA   #$E0                     ; FF3F 84e0  only the bank bits of the saved value
        ORA    <bank_shadow             ; FF41 9a3a
        STA    <bank_shadow             ; FF43 973a
        STA    IO_BANKSWITCH            ; FF45 b73808
        PULS   A,PC                     ; FF48 3582

* Select bank 3, from bank 0 only: the bits are added. A is lost
bank3_or
        LDA    <bank_shadow             ; FF4A 963a
        ORA    #$60                     ; FF4C 8a60
        STA    <bank_shadow             ; FF4E 973a
        STA    IO_BANKSWITCH            ; FF50 b73808
        RTS                             ; FF53 39

* call b3:6C22 through its vector b3:6C03. From bank 0, returns to bank 0
far_name_entry_update
        JSR    bank3_or                 ; FF54 bdff4a  name entry: not seen in the runs, they keep the energy full and never end with a high score
        JSR    b3_name_entry            ; FF57 bd6c03
loc_FF5A
        JSR    bank0_select             ; FF5A bdfc8f  shared end of two stubs
        RTS                             ; FF5D 39

* call b5:7203 through its vector b5:40A5. From bank 3, returns to bank 3
far_sign_update
        JSR    bank5_or                 ; FF5E bdfc82
        JSR    v_sign_update            ; FF61 bd40a5
        BRA    loc_FF5A                 ; FF64 20f4  saves two bytes
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FF66
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FF76

* Select bank 4, from bank 0 only: the bits are added. A kept
bank4_or
        PSHS   A                        ; FF80 3402
        LDA    <bank_shadow             ; FF82 963a
        ORA    #$80                     ; FF84 8a80  bank bits 100
        STA    <bank_shadow             ; FF86 973a
        STA    IO_BANKSWITCH            ; FF88 b73808
        PULS   A,PC                     ; FF8B 3582

* Select bank 5 from any bank. A kept
bank5_set
        PSHS   A                        ; FF8D 3402
        LDA    <bank_shadow             ; FF8F 963a
        ANDA   #$1F                     ; FF91 841f  out with the old bank
        ORA    #$A0                     ; FF93 8aa0  bank bits 101
        STA    <bank_shadow             ; FF95 973a
        STA    IO_BANKSWITCH            ; FF97 b73808
        PULS   A,PC                     ; FF9A 3582

* Select bank 3 from any bank. A kept
bank3_set
        PSHS   A                        ; FF9C 3402
        LDA    <bank_shadow             ; FF9E 963a
        ANDA   #$1F                     ; FFA0 841f  out with the old bank
        ORA    #$60                     ; FFA2 8a60  bank bits 011
        STA    <bank_shadow             ; FFA4 973a
        STA    IO_BANKSWITCH            ; FFA6 b73808
        PULS   A,PC                     ; FFA9 3582

* call b4:7D9D through its vector b4:7809. From bank 0, returns to bank 0
far_bg_anim_update
        JSR    bank4_or                 ; FFAB bdff80
        JSR    b4_bg_anim_update        ; FFAE bd7809
        JSR    bank0_select             ; FFB1 bdfc8f
        RTS                             ; FFB4 39

* call b4:7BBE through its vector b4:7803. From bank 0, returns to bank 0
far_intro_palette_load
        JSR    bank4_or                 ; FFB5 bdff80
        JSR    b4_intro_palette         ; FFB8 bd7803
        JSR    bank0_select             ; FFBB bdfc8f
        RTS                             ; FFBE 39

* call b4:7BBE through its vector b4:7806. From bank 0, returns to bank 0; no caller
far_intro_palette_load_ffbf
        JSR    bank4_or                 ; FFBF bdff80
        JSR    b4_intro_palette_2       ; FFC2 bd7806
        JSR    bank0_select             ; FFC5 bdfc8f
        RTS                             ; FFC8 39

* call b5:5FFF through its vector b5:4045. From bank 3, returns to bank 3
far_text_print_ffc9
        JSR    bank5_set                ; FFC9 bdff8d  not seen in the runs: name entry (b3:6C87) and closing message of the ending (b3:7405)
        JSR    v_text_print             ; FFCC bd4045
        JSR    bank3_set                ; FFCF bdff9c
        RTS                             ; FFD2 39

* call b0:4449 through its vector b0:4000. From bank 3, returns to bank 3
far_input_read_ffd3
        JSR    bank0_select             ; FFD3 bdfc8f  not seen in the runs: name entry (b3:6E0F)
        JSR    v_input_read             ; FFD6 bd4000
        JSR    bank3_set                ; FFD9 bdff9c
        RTS                             ; FFDC 39

* a single RTS, not referenced
        FCB    $39                      ; FFDD
        FCB    $FF,$FF                  ; FFDE

* ROM check sums, 8 bit: banks 0+1, banks 2+3, banks 4+5, $8000-$DFFF (compared at $B86F)
rom_checksums
        FCB    $01,$26,$D5,$6B          ; FFE0  sums of the four parts; the self test ($B86F, $B8A0) reports a wrong one
        FCB    $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF ; FFE4

* CPU vectors: SWI3, SWI2, FIRQ, IRQ, SWI, NMI, RESET
cpu_vectors
        FDB    swi_unused               ; FFF2  SWI3
        FDB    swi_unused               ; FFF4  SWI2
        FDB    firq_timer               ; FFF6  FIRQ: every 8 lines, coins
        FDB    irq_sprite_cpu           ; FFF8  IRQ: sprite CPU has finished
        FDB    swi_unused               ; FFFA  SWI
        FDB    nmi_vblank               ; FFFC  NMI: vertical blank
        FDB    reset                    ; FFFE  RESET
