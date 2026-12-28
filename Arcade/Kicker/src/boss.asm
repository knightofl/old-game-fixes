* boss - starts at $9B60

* ---- compact_enemy_slots: move live enemies into the first three slots
compact_enemy_slots
        LDX    #spr31A0_on              ; 9B60 8e31a0
        LEAU   <$40,X                   ; 9B63 338840
        LDA    #$02                     ; 9B66 8602
        STA    <tmp_50                  ; 9B68 9750
loc_9B6A
        LDA    ,X                       ; 9B6A a684
        BNE    loc_9B8E                 ; 9B6C 2620
loc_9B6E
        LDA    ,U                       ; 9B6E a6c4
        BNE    loc_9B7B                 ; 9B70 2609
        LEAU   <$40,U                   ; 9B72 33c840
        DEC    <tmp_50                  ; 9B75 0a50
        BNE    loc_9B6E                 ; 9B77 26f5
        BRA    loc_9B98                 ; 9B79 201d
loc_9B7B
        LDA    #$20                     ; 9B7B 8620
        STA    <tmp_51                  ; 9B7D 9751
loc_9B7F
        LDD    ,U++                     ; 9B7F ecc1
        STD    ,X++                     ; 9B81 ed81
        DEC    <tmp_51                  ; 9B83 0a51
        BNE    loc_9B7F                 ; 9B85 26f8
        CLR    <-$20,U                  ; 9B87 6fc8e0
        CLR    ,U                       ; 9B8A 6fc4
        BRA    loc_9B94                 ; 9B8C 2006
loc_9B8E
        LEAU   <$40,U                   ; 9B8E 33c840
        LEAX   <$40,X                   ; 9B91 308840
loc_9B94
        DEC    <tmp_50                  ; 9B94 0a50
        BNE    loc_9B6A                 ; 9B96 26d2
loc_9B98
        RTS                             ; 9B98 39

* ---- init_boss: boss_round = 1, type $0A+stage, top of the screen, 4 body sprites
init_boss
        LDA    #$01                     ; 9B99 8601
        STA    <boss_round              ; 9B9B 9798
        JSR    compact_enemy_slots      ; 9B9D bd9b60
        LDX    #boss_body_ix            ; 9BA0 8e3270
        LDU    #$0000                   ; 9BA3 ce0000
        LDB    #$60                     ; 9BA6 c660
loc_9BA8
        STU    ,X++                     ; 9BA8 ef81
        DECB                            ; 9BAA 5a
        BNE    loc_9BA8                 ; 9BAB 26fb
        LDX    #boss_body_ix            ; 9BAD 8e3270
        LDA    <stage_in_loop           ; 9BB0 9679
        ADDA   #$0A                     ; 9BB2 8b0a
        STA    <<4,X                    ; 9BB4 a704
        STA    <<3,X                    ; 9BB6 a703
        CLRA                            ; 9BB8 4f
        STA    <<-3,X                   ; 9BB9 a71d
        JSR    set_anim_from_state      ; 9BBB bd660f
        INC    <<-$10,X                 ; 9BBE 6c10
        INC    <$10,X                   ; 9BC0 6c8810
        INC    <$30,X                   ; 9BC3 6c8830
        INC    <$50,X                   ; 9BC6 6c8850
        LDA    #$00                     ; 9BC9 8600
        STA    <<2,X                    ; 9BCB a702
        CLRA                            ; 9BCD 4f
        STA    <<-$0F,X                 ; 9BCE a711
        STA    <<8,X                    ; 9BD0 a708
        STA    <<-2,X                   ; 9BD2 a71e
        STA    ,X                       ; 9BD4 a784
        LDA    #$01                     ; 9BD6 8601
        STA    <<$0F,X                  ; 9BD8 a70f
        LDD    #$80C0                   ; 9BDA cc80c0
        STA    <<-$0C,X                 ; 9BDD a714
        STB    <<-$0A,X                 ; 9BDF e716
        LDD    #$E0B0                   ; 9BE1 cce0b0
        STD    <<6,X                    ; 9BE4 ed06
        JSR    place_boss_sprites       ; 9BE6 bd9bea
        RTS                             ; 9BE9 39

* ---- place_boss_sprites: body as 2x2 sprites from (boss_x, boss_y), plus the limb
place_boss_sprites
        LDU    #boss_body_ix            ; 9BEA ce3270
        LDA    <<-$0C,U                 ; 9BED a654
        STA    <$14,U                   ; 9BEF a7c814
        ADDA   #$10                     ; 9BF2 8b10
        STA    <$34,U                   ; 9BF4 a7c834
        STA    <$54,U                   ; 9BF7 a7c854
        LDA    <<-$0A,U                 ; 9BFA a656
        STA    <$36,U                   ; 9BFC a7c836
        ADDA   #$10                     ; 9BFF 8b10
        STA    <$16,U                   ; 9C01 a7c816
        STA    <$56,U                   ; 9C04 a7c856
        LDB    <<-$0C,U                 ; 9C07 e654
        LDA    <$32,U                   ; 9C09 a6c832
        BEQ    loc_9C11                 ; 9C0C 2703
        LEAU   <$40,U                   ; 9C0E 33c840
loc_9C11
        LDA    <<-3,U                   ; 9C11 a65d
        BEQ    loc_9C19                 ; 9C13 2704
        SUBB   #$10                     ; 9C15 c010
        BRA    loc_9C1B                 ; 9C17 2002
loc_9C19
        ADDB   #$20                     ; 9C19 cb20
loc_9C1B
        STB    boss_limb_x              ; 9C1B f732e4
        LDA    <<-$0A,U                 ; 9C1E a656
        ADDA   #$08                     ; 9C20 8b08
        STA    boss_limb_y              ; 9C22 b732e6
        RTS                             ; 9C25 39

* ---- update_orbit_object: circle of radius $20 around the player (+$C angle, +$D quadrant,
* +$E step; offsets from X). Used by item type 3.
update_orbit_object
        LDA    pl_x                     ; 9C26 b63104
        LDB    pl_y                     ; 9C29 f63106
        ADDB   #$0A                     ; 9C2C cb0a
        STD    <tmp_50                  ; 9C2E dd50
        LDA    #$20                     ; 9C30 8620
        STA    <tmp_52                  ; 9C32 9752
        LDA    <<$0C,X                  ; 9C34 a60c
        ADDA   <<$0E,X                  ; 9C36 ab0e
        STA    <<$0C,X                  ; 9C38 a70c
        CMPA   #$40                     ; 9C3A 8140
        BCS    loc_9C53                 ; 9C3C 2515
        BMI    loc_9C44                 ; 9C3E 2b04
        LDA    #$3F                     ; 9C40 863f
        BRA    loc_9C45                 ; 9C42 2001
loc_9C44
        CLRA                            ; 9C44 4f
loc_9C45
        STA    <<$0C,X                  ; 9C45 a70c
        NEG    <<$0E,X                  ; 9C47 600e
        INC    <<$0D,X                  ; 9C49 6c0d
        LDA    <<$0D,X                  ; 9C4B a60d
        CMPA   #$04                     ; 9C4D 8104
        BNE    loc_9C53                 ; 9C4F 2602
        CLR    <<$0D,X                  ; 9C51 6f0d
loc_9C53
        LDA    <<$0D,X                  ; 9C53 a60d
        LDU    #orbit_quadrant_tbl      ; 9C55 cee079
        LSLA                            ; 9C58 48
        JSR    [A,U]                    ; 9C59 add6
        LDA    <frame_count_lo          ; 9C5B 9620  test and branch without effect
        BITA   #$01                     ; 9C5D 8501
        BNE    loc_9C61                 ; 9C5F 2600
loc_9C61
        RTS                             ; 9C61 39

orbit_quadrant_0
        LDA    <<$0C,X                  ; 9C62 a60c
        LDU    #sine_tbl                ; 9C64 cef8a5
        LDA    A,U                      ; 9C67 a6c6
        LDB    <tmp_52                  ; 9C69 d652
        MUL                             ; 9C6B 3d
        ADDA   <tmp_50                  ; 9C6C 9b50
        STA    <<-$0C,X                 ; 9C6E a714
        LDA    #$3F                     ; 9C70 863f
        SUBA   <<$0C,X                  ; 9C72 a00c
        LDA    A,U                      ; 9C74 a6c6
        LDB    <tmp_52                  ; 9C76 d652
        MUL                             ; 9C78 3d
        ADDA   <tmp_51                  ; 9C79 9b51
        STA    <<-$0A,X                 ; 9C7B a716
        RTS                             ; 9C7D 39

orbit_quadrant_1
        LDA    <<$0C,X                  ; 9C7E a60c
        LDU    #sine_tbl                ; 9C80 cef8a5
        LDA    A,U                      ; 9C83 a6c6
        LDB    <tmp_52                  ; 9C85 d652
        MUL                             ; 9C87 3d
        ADDA   <tmp_50                  ; 9C88 9b50
        STA    <<-$0C,X                 ; 9C8A a714
        LDA    #$3F                     ; 9C8C 863f
        SUBA   <<$0C,X                  ; 9C8E a00c
        LDA    A,U                      ; 9C90 a6c6
        LDB    <tmp_52                  ; 9C92 d652
        MUL                             ; 9C94 3d
        NEGA                            ; 9C95 40
        ADDA   <tmp_51                  ; 9C96 9b51
        STA    <<-$0A,X                 ; 9C98 a716
        RTS                             ; 9C9A 39

orbit_quadrant_2
        LDA    <<$0C,X                  ; 9C9B a60c
        LDU    #sine_tbl                ; 9C9D cef8a5
        LDA    A,U                      ; 9CA0 a6c6
        LDB    <tmp_52                  ; 9CA2 d652
        MUL                             ; 9CA4 3d
        NEGA                            ; 9CA5 40
        ADDA   <tmp_50                  ; 9CA6 9b50
        STA    <<-$0C,X                 ; 9CA8 a714
        LDA    #$3F                     ; 9CAA 863f
        SUBA   <<$0C,X                  ; 9CAC a00c
        LDA    A,U                      ; 9CAE a6c6
        LDB    <tmp_52                  ; 9CB0 d652
        MUL                             ; 9CB2 3d
        NEGA                            ; 9CB3 40
        ADDA   <tmp_51                  ; 9CB4 9b51
        STA    <<-$0A,X                 ; 9CB6 a716
        RTS                             ; 9CB8 39

orbit_quadrant_3
        LDA    <<$0C,X                  ; 9CB9 a60c
        LDU    #sine_tbl                ; 9CBB cef8a5
        LDA    A,U                      ; 9CBE a6c6
        LDB    <tmp_52                  ; 9CC0 d652
        MUL                             ; 9CC2 3d
        NEGA                            ; 9CC3 40
        ADDA   <tmp_50                  ; 9CC4 9b50
        STA    <<-$0C,X                 ; 9CC6 a714
        LDA    #$3F                     ; 9CC8 863f
        SUBA   <<$0C,X                  ; 9CCA a00c
        LDA    A,U                      ; 9CCC a6c6
        LDB    <tmp_52                  ; 9CCE d652
        MUL                             ; 9CD0 3d
        ADDA   <tmp_51                  ; 9CD1 9b51
        STA    <<-$0A,X                 ; 9CD3 a716
        RTS                             ; 9CD5 39

* ---- update_wave_flight: sine-wave path used by hazard type 8
update_wave_flight
        LDD    <<2,X                    ; 9CD6 ec02
        ADDD   <<5,X                    ; 9CD8 e305
        STD    <<2,X                    ; 9CDA ed02
        CMPA   #$40                     ; 9CDC 8140
        BCS    loc_9CFC                 ; 9CDE 251c
        BMI    loc_9CE7                 ; 9CE0 2b05
        LDD    #$3F00                   ; 9CE2 cc3f00
        BRA    loc_9CEA                 ; 9CE5 2003
loc_9CE7
        LDD    #$0000                   ; 9CE7 cc0000
loc_9CEA
        STD    <<2,X                    ; 9CEA ed02
        LDD    <<5,X                    ; 9CEC ec05
        COMA                            ; 9CEE 43
        COMB                            ; 9CEF 53
        ADDD   #$0001                   ; 9CF0 c30001
        STD    <<5,X                    ; 9CF3 ed05
        LDA    <<7,X                    ; 9CF5 a607
        INCA                            ; 9CF7 4c
        ANDA   #$03                     ; 9CF8 8403
        STA    <<7,X                    ; 9CFA a707
loc_9CFC
        LDA    <<7,X                    ; 9CFC a607
        LDU    #sine_quadrant_tbl       ; 9CFE cee081
        LSLA                            ; 9D01 48
        JSR    [A,U]                    ; 9D02 add6
        LDD    <<-$0C,X                 ; 9D04 ec14
        ADDD   <<-2,X                   ; 9D06 e31e
        STD    <<-$0C,X                 ; 9D08 ed14
        LDD    <<$0E,X                  ; 9D0A ec0e
        ADDD   ,X                       ; 9D0C e384
        STD    <<$0E,X                  ; 9D0E ed0e
        RTS                             ; 9D10 39

wave_quadrant_0
        LDA    <<2,X                    ; 9D11 a602
        LDU    #sine_tbl                ; 9D13 cef8a5
        LDA    A,U                      ; 9D16 a6c6
        LDB    <<$0D,X                  ; 9D18 e60d
        MUL                             ; 9D1A 3d
        ADDA   <<$0E,X                  ; 9D1B ab0e
        STA    <<-$0A,X                 ; 9D1D a716
        RTS                             ; 9D1F 39

wave_quadrant_1
        LDA    <<2,X                    ; 9D20 a602
        LDU    #sine_tbl                ; 9D22 cef8a5
        LDA    A,U                      ; 9D25 a6c6
        LDB    <<$0D,X                  ; 9D27 e60d
        MUL                             ; 9D29 3d
        ADDA   <<$0E,X                  ; 9D2A ab0e
        STA    <<-$0A,X                 ; 9D2C a716
        RTS                             ; 9D2E 39

wave_quadrant_2
        LDA    <<2,X                    ; 9D2F a602
        LDU    #sine_tbl                ; 9D31 cef8a5
        LDA    A,U                      ; 9D34 a6c6
        LDB    <<$0D,X                  ; 9D36 e60d
        MUL                             ; 9D38 3d
        NEGA                            ; 9D39 40
        ADDA   <<$0E,X                  ; 9D3A ab0e
        STA    <<-$0A,X                 ; 9D3C a716
        RTS                             ; 9D3E 39

wave_quadrant_3
        LDA    <<2,X                    ; 9D3F a602
        LDU    #sine_tbl                ; 9D41 cef8a5
        LDA    A,U                      ; 9D44 a6c6
        LDB    <<$0D,X                  ; 9D46 e60d
        MUL                             ; 9D48 3d
        NEGA                            ; 9D49 40
        ADDA   <<$0E,X                  ; 9D4A ab0e
        STA    <<-$0A,X                 ; 9D4C a716
        RTS                             ; 9D4E 39

* ---- get_difficulty_record: U = $E089 + difficulty*7 (byte0 route mix, byte1 attack
* style mix, byte3 attack period)
get_difficulty_record
        LDU    #difficulty_tbl          ; 9D4F cee089
        LDA    <difficulty              ; 9D52 967c
        CMPA   #$1F                     ; 9D54 811f
        BLS    loc_9D5A                 ; 9D56 2302
        LDA    #$1F                     ; 9D58 861f
loc_9D5A
        LDB    #$07                     ; 9D5A c607
        MUL                             ; 9D5C 3d
        LEAU   D,U                      ; 9D5D 33cb
        RTS                             ; 9D5F 39

* ---- update_boss_logic: range check, run state, choose attack, flash
update_boss_logic
        JSR    boss_check_player_range  ; 9D60 bda2c2
        BSR    run_boss_state           ; 9D63 8d06
        JSR    boss_choose_attack       ; 9D65 bda304
        JMP    boss_flash_last_hit      ; 9D68 7ea3c7

* ---- run_boss_state: dispatch boss_state
run_boss_state
        LDX    #boss_ctl_ix             ; 9D6B 8e32b0
        LDA    <<-$0F,X                 ; 9D6E a611
        LSLA                            ; 9D70 48
        LDU    #boss_state_tbl          ; 9D71 cee2ad
        JMP    [A,U]                    ; 9D74 6ed6

boss_idle
        LDB    <<-5,X                   ; 9D76 e61b
        INCB                            ; 9D78 5c  cooldown saturates at $FF
        BNE    loc_9D7C                 ; 9D79 2601
        DECB                            ; 9D7B 5a
loc_9D7C
        STB    <<-5,X                   ; 9D7C e71b
        RTS                             ; 9D7E 39

* ---- state 1: walk to the player and strike
boss_st_approach
        LDA    <<-$0D,X                 ; 9D7F a613
        LSLA                            ; 9D81 48
        LDU    #boss_st1_step_tbl       ; 9D82 cee2c5
        JMP    [A,U]                    ; 9D85 6ed6

approach_init
        INC    <<-$0D,X                 ; 9D87 6c13
        JSR    boss_side_of_player      ; 9D89 bd9e57
        LDX    #boss_body_ix            ; 9D8C 8e3270
        STB    <<-3,X                   ; 9D8F e71d
        LDD    #$0200                   ; 9D91 cc0200
        TST    <<-3,X                   ; 9D94 6d1d
        BEQ    loc_9D9D                 ; 9D96 2705
        COMA                            ; 9D98 43
        COMB                            ; 9D99 53
        ADDD   #$0001                   ; 9D9A c30001
loc_9D9D
        STD    <<-2,X                   ; 9D9D ed1e
        LDA    <<-$0C,X                 ; 9D9F a614
        ADDA   #$08                     ; 9DA1 8b08
        SUBA   pl_x                     ; 9DA3 b03104
        ADDA   #$1E                     ; 9DA6 8b1e
        CMPA   #$3C                     ; 9DA8 813c
        LBHI   set_anim_from_state      ; 9DAA 1022c861
        RTS                             ; 9DAE 39

approach_walk
        LDX    #boss_body_ix            ; 9DAF 8e3270
        LDA    <<-$0C,X                 ; 9DB2 a614
        ADDA   #$08                     ; 9DB4 8b08
        SUBA   pl_x                     ; 9DB6 b03104
        ADDA   #$1E                     ; 9DB9 8b1e
        CMPA   #$3C                     ; 9DBB 813c
        BLS    loc_9DCB                 ; 9DBD 230c
        JSR    step_anim_4sprite        ; 9DBF bd6655
        LDD    <<-2,X                   ; 9DC2 ec1e
        ADDD   <<-$0C,X                 ; 9DC4 e314
        STD    <<-$0C,X                 ; 9DC6 ed14
        JMP    place_boss_sprites       ; 9DC8 7e9bea
loc_9DCB
        LDX    #boss_ctl_ix             ; 9DCB 8e32b0
        LDA    #$16                     ; 9DCE 8616
        STA    <<-6,X                   ; 9DD0 a71a
        LDA    boss_body_dir            ; 9DD2 b6326d
        STA    <<-3,X                   ; 9DD5 a71d
        INC    <<-$0D,X                 ; 9DD7 6c13
        LDA    #$01                     ; 9DD9 8601
        STA    <<3,X                    ; 9DDB a703
        JMP    set_boss_pose            ; 9DDD 7ea246

approach_recover
        DEC    <<-6,X                   ; 9DE0 6a1a
        BNE    loc_9DF1                 ; 9DE2 260d
        CLRA                            ; 9DE4 4f
        STA    <<-$0F,X                 ; 9DE5 a711
        STA    <<-$0D,X                 ; 9DE7 a713
        STA    <<-5,X                   ; 9DE9 a71b
        STA    flyby_sprite             ; 9DEB b732e0
        JMP    boss_pose_stand          ; 9DEE 7ea243
loc_9DF1
        RTS                             ; 9DF1 39

* ---- state 2: step back about $0A from the player's attack
boss_st_dodge
        LDA    <<-$0D,X                 ; 9DF2 a613
        LSLA                            ; 9DF4 48
        LDU    #boss_st2_step_tbl       ; 9DF5 cee2cb
        JMP    [A,U]                    ; 9DF8 6ed6

dodge_init
        LDA    <<-$0C,X                 ; 9DFA a614
        STA    <<5,X                    ; 9DFC a705
        INC    <<-$0D,X                 ; 9DFE 6c13
        LDD    #$0200                   ; 9E00 cc0200
        TST    pl_facing                ; 9E03 7d310d
        BEQ    loc_9E0D                 ; 9E06 2705
        COMA                            ; 9E08 43
        COMB                            ; 9E09 53
        ADDD   #$0001                   ; 9E0A c30001
loc_9E0D
        STD    <<-2,X                   ; 9E0D ed1e
        RTS                             ; 9E0F 39

dodge_move
        LDD    <<-2,X                   ; 9E10 ec1e
        ADDD   <<-$0C,X                 ; 9E12 e314
        STD    <<-$0C,X                 ; 9E14 ed14
        LDX    #boss_body_ix            ; 9E16 8e3270
        JSR    place_boss_sprites       ; 9E19 bd9bea
        LDX    #boss_ctl_ix             ; 9E1C 8e32b0
        LDA    <<-$0C,X                 ; 9E1F a614
        SUBA   <<5,X                    ; 9E21 a005
        ADDA   #$0A                     ; 9E23 8b0a
        CMPA   #$14                     ; 9E25 8114
        BCS    loc_9E2F                 ; 9E27 2506
        CLR    <<-$0F,X                 ; 9E29 6f11
        CLR    <<-$0D,X                 ; 9E2B 6f13
        CLR    <<-5,X                   ; 9E2D 6f1b
loc_9E2F
        RTS                             ; 9E2F 39

* ---- state 3: strike in place (pose 2)
boss_st_strike_a
        LDA    <<-$0D,X                 ; 9E30 a613
        LSLA                            ; 9E32 48
        LDU    #boss_st3_step_tbl       ; 9E33 cee2cf
        JMP    [A,U]                    ; 9E36 6ed6

strike_a_init
        BSR    boss_side_of_player      ; 9E38 8d1d
        STB    <<-3,X                   ; 9E3A e71d
        LDA    #$16                     ; 9E3C 8616
        STA    <<-6,X                   ; 9E3E a71a
        INC    <<-$0D,X                 ; 9E40 6c13
        LDA    #$02                     ; 9E42 8602
        STA    <<3,X                    ; 9E44 a703
        JMP    set_boss_pose            ; 9E46 7ea246

strike_a_wait
        DEC    <<-6,X                   ; 9E49 6a1a
        BNE    loc_9E56                 ; 9E4B 2609
        CLR    <<-$0D,X                 ; 9E4D 6f13
        CLR    <<-$0F,X                 ; 9E4F 6f11
        CLR    <<-5,X                   ; 9E51 6f1b
        JMP    boss_pose_stand          ; 9E53 7ea243
loc_9E56
        RTS                             ; 9E56 39

* ---- boss_side_of_player: B = 1 if pl_x <= boss_x + 8, else 0
boss_side_of_player
        CLRB                            ; 9E57 5f
        LDA    boss_x                   ; 9E58 b63264
        ADDA   #$08                     ; 9E5B 8b08
        SUBA   pl_x                     ; 9E5D b03104
        BCS    loc_9E63                 ; 9E60 2501
        INCB                            ; 9E62 5c
loc_9E63
        RTS                             ; 9E63 39

* ---- state 4: jump straight up attacking
boss_st_jump_up
        LDA    <<-$0D,X                 ; 9E64 a613
        LSLA                            ; 9E66 48
        LDU    #boss_st4_step_tbl       ; 9E67 cee2d3
        JMP    [A,U]                    ; 9E6A 6ed6

boss_jump_init
        BSR    boss_side_of_player      ; 9E6C 8de9
        STB    <<-3,X                   ; 9E6E e71d
        INC    <<-$0D,X                 ; 9E70 6c13
        LDD    #$0360                   ; 9E72 cc0360
        STD    ,X                       ; 9E75 ed84
        LDA    #$04                     ; 9E77 8604
        STA    <<3,X                    ; 9E79 a703
        JMP    set_boss_pose            ; 9E7B 7ea246

boss_jump_fall
        LDD    <<-$0A,X                 ; 9E7E ec16
        ADDD   ,X                       ; 9E80 e384
        STD    <<-$0A,X                 ; 9E82 ed16
        JSR    find_floor_for_object    ; 9E84 bdafd7
        BCC    loc_9E9E                 ; 9E87 2415
        STA    boss_y                   ; 9E89 b73266
        STA    boss_floor_y             ; 9E8C b73275
        CLR    <<-$0D,X                 ; 9E8F 6f13
        CLR    <<-$0F,X                 ; 9E91 6f11
        CLR    <<-5,X                   ; 9E93 6f1b
        JSR    boss_pose_stand          ; 9E95 bda243
        LDX    #boss_body_ix            ; 9E98 8e3270
        JMP    place_boss_sprites       ; 9E9B 7e9bea
loc_9E9E
        LDD    ,X                       ; 9E9E ec84
        SUBD   #$0030                   ; 9EA0 830030
        STD    ,X                       ; 9EA3 ed84
        LDA    <<-$0A,X                 ; 9EA5 a616
        LDB    <<-$0C,X                 ; 9EA7 e614
        SUBB   #$10                     ; 9EA9 c010
        LDX    #boss_body_ix            ; 9EAB 8e3270
        STA    <<-$0A,X                 ; 9EAE a716
        STB    <<-$0C,X                 ; 9EB0 e714
        JMP    place_boss_sprites       ; 9EB2 7e9bea

* ---- state 5: jump toward the player, kick on the way down
boss_st_jump_kick
        LDA    <<-$0D,X                 ; 9EB5 a613
        LSLA                            ; 9EB7 48
        LDU    #boss_st5_step_tbl       ; 9EB8 cee2d7
        JMP    [A,U]                    ; 9EBB 6ed6

jump_kick_init
        BRA    boss_jump_init           ; 9EBD 20ad

jump_kick_fly
        LDD    #$01C0                   ; 9EBF cc01c0
        TST    <<-3,X                   ; 9EC2 6d1d
        BEQ    loc_9ECB                 ; 9EC4 2705
        COMA                            ; 9EC6 43
        COMB                            ; 9EC7 53
        ADDD   #$0001                   ; 9EC8 c30001
loc_9ECB
        ADDD   <<-$0C,X                 ; 9ECB e314
        STD    <<-$0C,X                 ; 9ECD ed14
        LDA    ,X                       ; 9ECF a684
        BPL    boss_jump_fall           ; 9ED1 2aab
        LDA    #$01                     ; 9ED3 8601
        STA    <<3,X                    ; 9ED5 a703
        PSHS   X                        ; 9ED7 3410
        JSR    set_boss_pose            ; 9ED9 bda246
        PULS   X                        ; 9EDC 3510
        BRA    boss_jump_fall           ; 9EDE 209e

* ---- state 6: strike in place (pose 3)
boss_st_strike_b
        LDA    <<-$0D,X                 ; 9EE0 a613
        LSLA                            ; 9EE2 48
        LDU    #boss_st6_step_tbl       ; 9EE3 cee2db
        JMP    [A,U]                    ; 9EE6 6ed6

strike_b_init
        JSR    boss_side_of_player      ; 9EE8 bd9e57
        STB    <<-3,X                   ; 9EEB e71d
        LDA    #$16                     ; 9EED 8616
        STA    <<-6,X                   ; 9EEF a71a
        INC    <<-$0D,X                 ; 9EF1 6c13
        LDA    #$03                     ; 9EF3 8603
        STA    <<3,X                    ; 9EF5 a703
        JMP    set_boss_pose            ; 9EF7 7ea246

strike_b_wait
        DEC    <<-6,X                   ; 9EFA 6a1a
        BNE    loc_9F07                 ; 9EFC 2609
        CLR    <<-$0D,X                 ; 9EFE 6f13
        CLR    <<-$0F,X                 ; 9F00 6f11
        CLR    <<-5,X                   ; 9F02 6f1b
        JMP    boss_pose_stand          ; 9F04 7ea243
loc_9F07
        RTS                             ; 9F07 39

* ---- state 7: boss hit; thrown back, slides, shakes
boss_st_hurt
        LDX    #boss_ctl_ix             ; 9F08 8e32b0
        LDA    <<-$0D,X                 ; 9F0B a613
        LSLA                            ; 9F0D 48
        LDU    #boss_st7_step_tbl       ; 9F0E cee2df
        JMP    [A,U]                    ; 9F11 6ed6

hurt_init
        LDA    <<-$0C,X                 ; 9F13 a614
        STA    <<5,X                    ; 9F15 a705
        LDD    #$0000                   ; 9F17 cc0000
        STD    ,X                       ; 9F1A ed84
        LDD    #$0400                   ; 9F1C cc0400
        PSHS   B,A                      ; 9F1F 3406
        JSR    boss_side_of_player      ; 9F21 bd9e57
        TSTB                            ; 9F24 5d
        PULS   A,B                      ; 9F25 3506
        BNE    loc_9F2E                 ; 9F27 2605
        COMA                            ; 9F29 43  away from the player
        COMB                            ; 9F2A 53
        ADDD   #$0001                   ; 9F2B c30001
loc_9F2E
        STD    <<-2,X                   ; 9F2E ed1e
        INC    <<-$0D,X                 ; 9F30 6c13
        LDX    #boss_body_ix            ; 9F32 8e3270
        LDA    #$05                     ; 9F35 8605
        CLRB                            ; 9F37 5f
loc_9F38
        STB    <<-$0B,X                 ; 9F38 e715
        STB    <<-9,X                   ; 9F3A e717
        LEAX   <$20,X                   ; 9F3C 308820
        DECA                            ; 9F3F 4a
        BNE    loc_9F38                 ; 9F40 26f6
        RTS                             ; 9F42 39

hurt_slide
        LDX    #boss_body_ix            ; 9F43 8e3270
        LDA    #$05                     ; 9F46 8605
        STA    <tmp_50                  ; 9F48 9750
loc_9F4A
        LDD    <<-$0C,X                 ; 9F4A ec14
        ADDD   boss_vx                  ; 9F4C f332ae  boss_vx
        STD    <<-$0C,X                 ; 9F4F ed14
        LDD    <<-$0A,X                 ; 9F51 ec16
        ADDD   boss_ctl_ix              ; 9F53 f332b0  boss y velocity (same address as boss_ctl_ix)
        STD    <<-$0A,X                 ; 9F56 ed16
        LEAX   <$20,X                   ; 9F58 308820
        DEC    <tmp_50                  ; 9F5B 0a50
        BNE    loc_9F4A                 ; 9F5D 26eb
        LDX    #boss_ctl_ix             ; 9F5F 8e32b0
        LDD    ,X                       ; 9F62 ec84
        SUBD   #$0050                   ; 9F64 830050
        STD    ,X                       ; 9F67 ed84
        JSR    find_floor_for_object    ; 9F69 bdafd7
        BCC    loc_9F97                 ; 9F6C 2429
        CLR    ,X                       ; 9F6E 6f84
        CLR    <<1,X                    ; 9F70 6f01
        STA    <<-$0A,X                 ; 9F72 a716
        STA    <-$4A,X                  ; 9F74 a788b6
        STA    boss_floor_y             ; 9F77 b73275
        ADDA   #$10                     ; 9F7A 8b10
        STA    <$16,X                   ; 9F7C a78816
        STA    <-$2A,X                  ; 9F7F a788d6
        SUBA   #$08                     ; 9F82 8008
        STA    <$56,X                   ; 9F84 a78856
        LDA    <<-$0C,X                 ; 9F87 a614
        SUBA   <<5,X                    ; 9F89 a005
        ADDA   #$30                     ; 9F8B 8b30
        CMPA   #$60                     ; 9F8D 8160  keep sliding until at least $30 from where it started
        BCS    loc_9F97                 ; 9F8F 2506
        LDA    #$0A                     ; 9F91 860a
        STA    <<-6,X                   ; 9F93 a71a
        INC    <<-$0D,X                 ; 9F95 6c13
loc_9F97
        RTS                             ; 9F97 39

hurt_shake
        DEC    <<-6,X                   ; 9F98 6a1a
        BEQ    loc_9FB8                 ; 9F9A 271c
        LDX    #boss_body_ix            ; 9F9C 8e3270
        LDA    #$05                     ; 9F9F 8605
        STA    <tmp_50                  ; 9FA1 9750
loc_9FA3
        LDB    #$01                     ; 9FA3 c601
        LDA    <frame_count_lo          ; 9FA5 9620
        ANDA   #$02                     ; 9FA7 8402
        BNE    loc_9FAC                 ; 9FA9 2601
        NEGB                            ; 9FAB 50
loc_9FAC
        ADDB   <<-$0C,X                 ; 9FAC eb14
        STB    <<-$0C,X                 ; 9FAE e714
        LEAX   <$20,X                   ; 9FB0 308820
        DEC    <tmp_50                  ; 9FB3 0a50
        BNE    loc_9FA3                 ; 9FB5 26ec
        RTS                             ; 9FB7 39
loc_9FB8
        CLR    <<-$0F,X                 ; 9FB8 6f11
        CLR    <<-$0D,X                 ; 9FBA 6f13
        LDA    <difficulty              ; 9FBC 967c  preset exactly 7 frames below the limit tested at $A39E, whatever the difficulty
        COMA                            ; 9FBE 43
        ANDA   #$1F                     ; 9FBF 841f
        STA    <<-5,X                   ; 9FC1 a71b
        JMP    boss_pose_stand          ; 9FC3 7ea243

* ---- state 8: boss defeated; flies off the screen
boss_st_defeated
        LDA    <<-$0D,X                 ; 9FC6 a613
        LSLA                            ; 9FC8 48
        LDU    #boss_st8_step_tbl       ; 9FC9 cee2e5
        JMP    [A,U]                    ; 9FCC 6ed6

defeated_init
        LDD    #$0180                   ; 9FCE cc0180
        TST    pl_facing                ; 9FD1 7d310d
        BEQ    loc_9FDB                 ; 9FD4 2705
        COMA                            ; 9FD6 43
        COMB                            ; 9FD7 53
        ADDD   #$0001                   ; 9FD8 c30001
loc_9FDB
        STD    <<-2,X                   ; 9FDB ed1e
        INC    <<-$0D,X                 ; 9FDD 6c13
        LDD    #$02C0                   ; 9FDF cc02c0
        STD    ,X                       ; 9FE2 ed84
        PSHS   X                        ; 9FE4 3410
        JSR    boss_pose_stand          ; 9FE6 bda243
        PULS   X                        ; 9FE9 3510
        LDA    <<-$0C,X                 ; 9FEB a614
        SUBA   #$07                     ; 9FED 8007
        LDB    <<-$0A,X                 ; 9FEF e616
        ADDB   #$26                     ; 9FF1 cb26
        TFR    D,U                      ; 9FF3 1f03
        LDA    #$08                     ; 9FF5 8608
        JMP    award_points_at          ; 9FF7 7e7aa1  score popup above the boss

defeated_fly
        LDD    <<-$0C,X                 ; 9FFA ec14
        ADDD   <<-2,X                   ; 9FFC e31e
        STD    <<-$0C,X                 ; 9FFE ed14
        LDA    <<-$0C,X                 ; A000 a614
        SUBA   #$07                     ; A002 8007
        CMPA   #$02                     ; A004 8102
        BLS    remove_boss              ; A006 230e
        CMPA   #$FE                     ; A008 81fe
        BCC    remove_boss              ; A00A 240a
        LDD    <<-$0A,X                 ; A00C ec16
        ADDD   ,X                       ; A00E e384
        STD    <<-$0A,X                 ; A010 ed16
        CMPA   #$08                     ; A012 8108
        BHI    loc_A034                 ; A014 221e
remove_boss
        LDX    #spr3260_on              ; A016 8e3260
        LDD    #$00A0                   ; A019 cc00a0
loc_A01C
        STA    ,X+                      ; A01C a780
        DECB                            ; A01E 5a
        BNE    loc_A01C                 ; A01F 26fb
        CLR    <boss_round              ; A021 0f98
        LDA    <enemies_left            ; A023 9687  return 0..2 enemies to the spawn queue
        CMPA   #$03                     ; A025 8103
        BLS    loc_A033                 ; A027 230a
        CMPA   #$04                     ; A029 8104
        BEQ    loc_A030                 ; A02B 2703
        INC    spawn_pending            ; A02D 7c3066
loc_A030
        INC    spawn_pending            ; A030 7c3066
loc_A033
        RTS                             ; A033 39
loc_A034
        LDD    ,X                       ; A034 ec84
        SUBD   #$0030                   ; A036 830030
        STD    ,X                       ; A039 ed84
        LDA    <<-$0A,X                 ; A03B a616
        LDB    <<-$0C,X                 ; A03D e614
        SUBB   #$10                     ; A03F c010
        LDX    #boss_body_ix            ; A041 8e3270
        STA    <<-$0A,X                 ; A044 a716
        STB    <<-$0C,X                 ; A046 e714
        JMP    place_boss_sprites       ; A048 7e9bea

* ---- state 9: weapon attack A, sprites extending in front of the boss
* Seen at runtime: the stage 3 and stage 5 bosses breathing fire (3 flame parts, growing per frame).
boss_st_weapon_a
        LDA    <<-$0D,X                 ; A04B a613
        LSLA                            ; A04D 48
        LDU    #boss_st9_step_tbl       ; A04E cee2e9
        JMP    [A,U]                    ; A051 6ed6

weapon_a_frame0
        JSR    boss_side_of_player      ; A053 bd9e57
        STB    <<-3,X                   ; A056 e71d
        LDA    #$04                     ; A058 8604
        STA    <<-6,X                   ; A05A a71a
        STA    shot0_borrowed           ; A05C b73359  colour of hazard record $3350
        INC    <<-$0D,X                 ; A05F 6c13
        JSR    boss_pose_stand          ; A061 bda243
        CLRB                            ; A064 5f

* ---- draw_weapon_a: B = frame, Y = 3 sprite codes per frame; records $32E0, $3300, $3340
* Note: the entry from $A053 does not load Y (still $3270 from set_boss_pose), unlike the
* other two frames (original bug, seen at runtime: codes 0,0,0 instead of 65,00,00, first flame frame missing)
draw_weapon_a
        STB    <tmp_51                  ; A065 d751
        LDU    #spr32E0_ix              ; A067 ce32f0
        LDX    #boss_ctl_ix             ; A06A 8e32b0
        LDA    #$10                     ; A06D 8610
        LDB    #$80                     ; A06F c680
        TST    boss_dir                 ; A071 7d32ad
        BEQ    loc_A078                 ; A074 2702
        CLRB                            ; A076 5f
        NEGA                            ; A077 40
loc_A078
        STA    <tmp_50                  ; A078 9750
        LDA    #$0C                     ; A07A 860c
        TST    boss_dir                 ; A07C 7d32ad
        BEQ    loc_A082                 ; A07F 2701
        NEGA                            ; A081 40
loc_A082
        STA    <tmp_52                  ; A082 9752
        LDA    <<-$0C,X                 ; A084 a614
        SUBA   #$07                     ; A086 8007
        ADDA   <tmp_52                  ; A088 9b52
        STA    <<-$0C,U                 ; A08A a754
        STA    <<-$10,U                 ; A08C a750
        ADDA   <tmp_50                  ; A08E 9b50
        STA    <$14,U                   ; A090 a7c814
        STA    <$10,U                   ; A093 a7c810
        ADDA   <tmp_50                  ; A096 9b50
        STA    <$54,U                   ; A098 a7c854
        STA    <$50,U                   ; A09B a7c850
        LDA    <<-$0A,X                 ; A09E a616
        ADDA   #$0E                     ; A0A0 8b0e
        STA    <<-$0A,U                 ; A0A2 a756
        STA    <$16,U                   ; A0A4 a7c816
        STA    <$56,U                   ; A0A7 a7c856
        PSHS   U                        ; A0AA 3440
        LDU    #boss_part_attr_tbl      ; A0AC cee2f1
        LDA    <stage_in_loop           ; A0AF 9679
        ORB    A,U                      ; A0B1 eac6
        PULS   U                        ; A0B3 3540
        PSHS   B                        ; A0B5 3404
        LDB    <tmp_51                  ; A0B7 d651
        LDA    #$03                     ; A0B9 8603
        MUL                             ; A0BB 3d
        LEAY   B,Y                      ; A0BC 31a5
        PULS   B                        ; A0BE 3504
        LDA    ,Y+                      ; A0C0 a6a0
        STD    <<-8,U                   ; A0C2 ed58
        TSTA                            ; A0C4 4d
        BNE    loc_A0C9                 ; A0C5 2602
        CLR    <<-$10,U                 ; A0C7 6f50  code 0: sprite off
loc_A0C9
        LDA    ,Y+                      ; A0C9 a6a0
        STD    <$18,U                   ; A0CB edc818
        TSTA                            ; A0CE 4d
        BNE    loc_A0D4                 ; A0CF 2603
        CLR    <$10,U                   ; A0D1 6fc810
loc_A0D4
        LDA    ,Y                       ; A0D4 a6a4
        STD    <$58,U                   ; A0D6 edc858
        TSTA                            ; A0D9 4d
        BNE    loc_A0DF                 ; A0DA 2603
        CLR    <$50,U                   ; A0DC 6fc850
loc_A0DF
        JMP    snd_sfx_09               ; A0DF 7eaef3

weapon_a_frame1
        DEC    <<-6,X                   ; A0E2 6a1a
        BNE    loc_A0F5                 ; A0E4 260f
        LDA    #$04                     ; A0E6 8604
        STA    <<-6,X                   ; A0E8 a71a
        INC    <<-$0D,X                 ; A0EA 6c13
        LDY    #boss_st9_parts          ; A0EC 108ee2f6
        LDB    #$01                     ; A0F0 c601
        JMP    draw_weapon_a            ; A0F2 7ea065
loc_A0F5
        RTS                             ; A0F5 39

weapon_a_frame2
        DEC    <<-6,X                   ; A0F6 6a1a
        BNE    loc_A109                 ; A0F8 260f
        LDA    #$18                     ; A0FA 8618
        STA    <<-6,X                   ; A0FC a71a
        INC    <<-$0D,X                 ; A0FE 6c13
        LDY    #boss_st9_parts          ; A100 108ee2f6
        LDB    #$02                     ; A104 c602
        JMP    draw_weapon_a            ; A106 7ea065
loc_A109
        RTS                             ; A109 39

weapon_a_end
        DEC    <<-6,X                   ; A10A 6a1a
        BNE    loc_A121                 ; A10C 2613
        CLRA                            ; A10E 4f
        STA    <<-$0F,X                 ; A10F a711
        STA    <<-5,X                   ; A111 a71b
        STA    <<-$0D,X                 ; A113 a713
        STA    flyby_sprite             ; A115 b732e0
        STA    flyby_sprite2            ; A118 b73300
        STA    spr3340_on               ; A11B b73340
        STA    shot0_borrowed           ; A11E b73359
loc_A121
        RTS                             ; A121 39

* ---- state $0A: longer and faster jump kick
boss_st_long_jump
        LDA    <<-$0D,X                 ; A122 a613
        LSLA                            ; A124 48
        LDU    #boss_st10_step_tbl      ; A125 cee2ff
        JMP    [A,U]                    ; A128 6ed6

long_jump_init
        JSR    boss_side_of_player      ; A12A bd9e57
        STB    <<-3,X                   ; A12D e71d
        INC    <<-$0D,X                 ; A12F 6c13
        LDD    #$0220                   ; A131 cc0220
        STD    ,X                       ; A134 ed84
        LDA    #$04                     ; A136 8604
        STA    <<3,X                    ; A138 a703
        JMP    set_boss_pose            ; A13A 7ea246

long_jump_fly
        LDD    #$0280                   ; A13D cc0280
        TST    <<-3,X                   ; A140 6d1d
        BEQ    loc_A149                 ; A142 2705
        COMA                            ; A144 43
        COMB                            ; A145 53
        ADDD   #$0001                   ; A146 c30001
loc_A149
        ADDD   <<-$0C,X                 ; A149 e314
        STD    <<-$0C,X                 ; A14B ed14
        LDA    ,X                       ; A14D a684
        LBPL   boss_jump_fall           ; A14F 102afd2b
        LDA    #$01                     ; A153 8601
        STA    <<3,X                    ; A155 a703
        PSHS   X                        ; A157 3410
        JSR    set_boss_pose            ; A159 bda246
        PULS   X                        ; A15C 3510
        JMP    boss_jump_fall           ; A15E 7e9e7e

* ---- state $0B: stage 4 boss throws an iron ball on a chain (up to 3 links)
boss_st_weapon_b
        LDA    <<-$0D,X                 ; A161 a613
        LSLA                            ; A163 48
        LDU    #boss_st11_step_tbl      ; A164 cee303
        JMP    [A,U]                    ; A167 6ed6

weapon_b_frame0
        JSR    boss_side_of_player      ; A169 bd9e57
        STB    <<-3,X                   ; A16C e71d
        LDA    #$04                     ; A16E 8604
        STA    <<-6,X                   ; A170 a71a
        STA    shot0_borrowed           ; A172 b73359
        INC    <<-$0D,X                 ; A175 6c13
        LDA    #$03                     ; A177 8603
        STA    <<3,X                    ; A179 a703
        JSR    set_boss_pose            ; A17B bda246
        CLRB                            ; A17E 5f
draw_weapon_b
        STB    <tmp_51                  ; A17F d751
        LDU    #spr32E0_ix              ; A181 ce32f0
        LDX    #boss_ctl_ix             ; A184 8e32b0
        LDY    #boss_st11_parts         ; A187 108ee30b
        LDA    #$10                     ; A18B 8610
        LDB    #$80                     ; A18D c680
        TST    boss_dir                 ; A18F 7d32ad
        BEQ    loc_A196                 ; A192 2702
        CLRB                            ; A194 5f
        NEGA                            ; A195 40
loc_A196
        STA    <tmp_50                  ; A196 9750
        LDA    #$17                     ; A198 8617
        TST    boss_dir                 ; A19A 7d32ad
        BEQ    loc_A1A0                 ; A19D 2701
        NEGA                            ; A19F 40
loc_A1A0
        STA    <tmp_52                  ; A1A0 9752
        LDA    <<-$0C,X                 ; A1A2 a614
        SUBA   #$07                     ; A1A4 8007
        ADDA   <tmp_52                  ; A1A6 9b52
        STA    <<-$0C,U                 ; A1A8 a754
        STA    <<-$10,U                 ; A1AA a750
        ADDA   <tmp_50                  ; A1AC 9b50
        STA    <$14,U                   ; A1AE a7c814
        STA    <$10,U                   ; A1B1 a7c810
        ADDA   <tmp_50                  ; A1B4 9b50
        STA    <$54,U                   ; A1B6 a7c854
        STA    <$50,U                   ; A1B9 a7c850
        LDA    <<-$0A,X                 ; A1BC a616
        ADDA   #$08                     ; A1BE 8b08
        STA    <<-$0A,U                 ; A1C0 a756
        STA    <$16,U                   ; A1C2 a7c816
        STA    <$56,U                   ; A1C5 a7c856
        PSHS   U                        ; A1C8 3440
        LDU    #boss_part_attr_tbl      ; A1CA cee2f1
        LDA    <stage_in_loop           ; A1CD 9679
        ORB    A,U                      ; A1CF eac6
        PULS   U                        ; A1D1 3540
        PSHS   B                        ; A1D3 3404
        LDB    <tmp_51                  ; A1D5 d651
        LDA    #$03                     ; A1D7 8603
        MUL                             ; A1D9 3d
        LEAY   B,Y                      ; A1DA 31a5
        PULS   B                        ; A1DC 3504
        LDA    ,Y+                      ; A1DE a6a0
        STD    <<-8,U                   ; A1E0 ed58
        TSTA                            ; A1E2 4d
        BNE    loc_A1E7                 ; A1E3 2602
        CLR    <<-$10,U                 ; A1E5 6f50
loc_A1E7
        LDA    ,Y+                      ; A1E7 a6a0
        STD    <$18,U                   ; A1E9 edc818
        TSTA                            ; A1EC 4d
        BNE    loc_A1F2                 ; A1ED 2603
        CLR    <$10,U                   ; A1EF 6fc810
loc_A1F2
        LDA    ,Y                       ; A1F2 a6a4
        STD    <$58,U                   ; A1F4 edc858
        TSTA                            ; A1F7 4d
        BNE    loc_A1FD                 ; A1F8 2603
        CLR    <$50,U                   ; A1FA 6fc850
loc_A1FD
        JMP    snd_sfx_17               ; A1FD 7eaf41

weapon_b_frame1
        DEC    <<-6,X                   ; A200 6a1a
        BNE    loc_A213                 ; A202 260f
        LDA    #$04                     ; A204 8604
        STA    <<-6,X                   ; A206 a71a
        INC    <<-$0D,X                 ; A208 6c13
        LDY    #boss_st11_parts         ; A20A 108ee30b
        LDB    #$01                     ; A20E c601
        JMP    draw_weapon_b            ; A210 7ea17f
loc_A213
        RTS                             ; A213 39

weapon_b_frame2
        DEC    <<-6,X                   ; A214 6a1a
        BNE    loc_A227                 ; A216 260f
        LDA    #$10                     ; A218 8610
        STA    <<-6,X                   ; A21A a71a
        INC    <<-$0D,X                 ; A21C 6c13
        LDY    #boss_st11_parts         ; A21E 108ee30b
        LDB    #$02                     ; A222 c602
        JMP    draw_weapon_b            ; A224 7ea17f
loc_A227
        RTS                             ; A227 39

weapon_b_end
        DEC    <<-6,X                   ; A228 6a1a
        BNE    loc_A242                 ; A22A 2616
        CLRA                            ; A22C 4f
        STA    <<-$0F,X                 ; A22D a711
        STA    <<-5,X                   ; A22F a71b
        STA    <<-$0D,X                 ; A231 a713
        STA    flyby_sprite             ; A233 b732e0
        STA    flyby_sprite2            ; A236 b73300
        STA    spr3340_on               ; A239 b73340
        STA    shot0_borrowed           ; A23C b73359
        JSR    boss_pose_stand          ; A23F bda243
loc_A242
        RTS                             ; A242 39

* ---- boss_pose_stand: pose 0
boss_pose_stand
        CLRA                            ; A243 4f
        STA    <<3,X                    ; A244 a703

* ---- set_boss_pose: pose +$13 (boss_ctl_ix+3) of the stage's pose list at $E314,
* 6 bytes per facing: 4 body codes, limb code, limb x offset. Code $33 = empty.
set_boss_pose
        LDX    #boss_ctl_ix             ; A246 8e32b0
        LDY    #boss_body_ix            ; A249 108e3270
        LDU    #boss_pose_ptr_tbl       ; A24D cee314
        LDA    <<4,Y                    ; A250 a624
        ANDA   #$7F                     ; A252 847f
        SUBA   #$0A                     ; A254 800a
        LSLA                            ; A256 48
        LDU    A,U                      ; A257 eec6
        LDA    #$0C                     ; A259 860c
        LDB    <<3,X                    ; A25B e603
        MUL                             ; A25D 3d
        LEAU   B,U                      ; A25E 33c5
        LDA    <<-3,X                   ; A260 a61d
        BEQ    loc_A266                 ; A262 2702
        LEAU   <<6,U                    ; A264 3346
loc_A266
        LDD    ,U++                     ; A266 ecc1
        STA    <<-8,X                   ; A268 a718
        STB    <$18,X                   ; A26A e78818
        LDA    <<-$0C,X                 ; A26D a614
        STA    <$14,X                   ; A26F a78814
        SUBA   #$10                     ; A272 8010
        STA    <$14,Y                   ; A274 a7a814
        STA    <$10,X                   ; A277 a78810
        STA    <$10,Y                   ; A27A a7a810
        LDA    <<-$0A,X                 ; A27D a616
        ADDA   #$10                     ; A27F 8b10
        STA    <$16,X                   ; A281 a78816
        STA    <$16,Y                   ; A284 a7a816
        LDD    ,U++                     ; A287 ecc1
        STA    <<-8,Y                   ; A289 a738
        STB    <$18,Y                   ; A28B e7a818
        LDD    ,U++                     ; A28E ecc1
        STA    <$38,X                   ; A290 a78838
        ADDB   <<-$0C,X                 ; A293 eb14
        STB    <$30,X                   ; A295 e78830
        STB    <$34,X                   ; A298 e78834
        LDA    <<-$0A,X                 ; A29B a616
        ADDA   #$08                     ; A29D 8b08
        STA    <$36,X                   ; A29F a78836
        LDA    #$05                     ; A2A2 8605
        STA    <tmp_52                  ; A2A4 9752
        CLRB                            ; A2A6 5f
        LDA    <<-3,X                   ; A2A7 a61d
        BNE    loc_A2AD                 ; A2A9 2602
        LDB    #$80                     ; A2AB c680  sprite x-flip attribute by facing
loc_A2AD
        LDX    #boss_body_ix            ; A2AD 8e3270
loc_A2B0
        STB    <<-7,X                   ; A2B0 e719
        LDA    <<-8,X                   ; A2B2 a618
        CMPA   #$33                     ; A2B4 8133
        BNE    loc_A2BA                 ; A2B6 2602
        CLR    <<-$10,X                 ; A2B8 6f10
loc_A2BA
        LEAX   <$20,X                   ; A2BA 308820
        DEC    <tmp_52                  ; A2BD 0a52
        BNE    loc_A2B0                 ; A2BF 26ef
        RTS                             ; A2C1 39

* ---- boss_check_player_range: idle boss on the player's level within $3F sets boss_in_range
boss_check_player_range
        LDX    #boss_ctl_ix             ; A2C2 8e32b0
        CLRB                            ; A2C5 5f
        LDA    <<-$0F,X                 ; A2C6 a611
        BNE    loc_A2E9                 ; A2C8 261f
        LDA    pl_floor_y               ; A2CA b6311b
        CMPA   boss_floor_y             ; A2CD b13275
        BNE    boss_out_of_range        ; A2D0 2626
        LDA    boss_body_state          ; A2D2 b63261
        BNE    boss_out_of_range        ; A2D5 2621
        LDA    <<-$0C,X                 ; A2D7 a614
        SUBA   #$07                     ; A2D9 8007
        SUBA   pl_x                     ; A2DB b03104
        BCC    loc_A2E1                 ; A2DE 2401
        NEGA                            ; A2E0 40
loc_A2E1
        CMPA   #$3F                     ; A2E1 813f
        BHI    boss_out_of_range        ; A2E3 2213
        LDB    #$01                     ; A2E5 c601
        STB    <<-$0E,X                 ; A2E7 e712
loc_A2E9
        LDA    <frame_count_lo          ; A2E9 9620  rewrites byte +$12; no reader found in this range
        ANDA   #$03                     ; A2EB 8403
        BNE    loc_A2F1                 ; A2ED 2602
        LDA    <<2,X                    ; A2EF a602
loc_A2F1
        INCA                            ; A2F1 4c
        BNE    loc_A2F5                 ; A2F2 2601
        DECA                            ; A2F4 4a
loc_A2F5
        STA    <<2,X                    ; A2F5 a702
        RTS                             ; A2F7 39
boss_out_of_range
        STB    <<-$0E,X                 ; A2F8 e712
        STB    <<2,X                    ; A2FA e702
        INCB                            ; A2FC 5c
        STB    spr3280_on               ; A2FD f73280
        STB    spr32C0_on               ; A300 f732c0
loc_A303
        RTS                             ; A303 39

* ---- boss_choose_attack: when idle and in range, react to the player
boss_choose_attack
        LDX    #boss_ctl_ix             ; A304 8e32b0
        LDD    <<-$0F,X                 ; A307 ec11
        TSTB                            ; A309 5d
        BEQ    loc_A303                 ; A30A 27f7
        TSTA                            ; A30C 4d
        BNE    loc_A303                 ; A30D 26f4
        LDA    pl_action                ; A30F b6311a
        CMPA   #$06                     ; A312 8106  player action 6 (kick) while facing the boss: dodge
        BNE    loc_A325                 ; A314 260f
        JSR    boss_side_of_player      ; A316 bd9e57
        EORB   #$01                     ; A319 c801
        LSLB                            ; A31B 58
        CMPB   pl_facing                ; A31C f1310d
        BNE    loc_A325                 ; A31F 2604
        LDA    #$02                     ; A321 8602
        BRA    loc_A34B                 ; A323 2026
loc_A325
        LDA    pl_airborne              ; A325 b63113  airborne player: answer by pl_action with state 3 or 4
        BEQ    loc_A373                 ; A328 2749
        JSR    boss_side_of_player      ; A32A bd9e57
        LDA    pl_action                ; A32D b6311a
        TSTB                            ; A330 5d
        BEQ    loc_A33B                 ; A331 2708
        CMPA   #$04                     ; A333 8104
        BNE    loc_A343                 ; A335 260c
        BRA    loc_A33F                 ; A337 2006
        BRA    loc_A34B                 ; A339 2010  unreachable
loc_A33B
        CMPA   #$05                     ; A33B 8105
        BNE    loc_A343                 ; A33D 2604
loc_A33F
        LDA    #$03                     ; A33F 8603
        BRA    loc_A34B                 ; A341 2008
loc_A343
        CMPA   #$03                     ; A343 8103
        BNE    loc_A373                 ; A345 262c
        LDA    #$04                     ; A347 8604
        BRA    loc_A34B                 ; A349 2000
loc_A34B
        LDU    #boss_counter_range_tbl  ; A34B cee45c  table $E45C: (min dx, max dx, action)
loc_A34E
        CMPA   <<2,U                    ; A34E a142
        BNE    loc_A36F                 ; A350 261d
        LDB    <<-$0C,X                 ; A352 e614
        SUBB   #$07                     ; A354 c007
        SUBB   pl_x                     ; A356 f03104
        BCC    loc_A35C                 ; A359 2401
        NEGB                            ; A35B 50
loc_A35C
        CMPB   ,U                       ; A35C e1c4
        BCS    loc_A373                 ; A35E 2513
        CMPB   <<1,U                    ; A360 e141
        BHI    loc_A373                 ; A362 220f
        LDB    <frame_count_lo          ; A364 d620
        ANDB   #$01                     ; A366 c401
        BNE    loc_A373                 ; A368 2609
        STA    <<-$0F,X                 ; A36A a711
        CLR    <<2,X                    ; A36C 6f02
        RTS                             ; A36E 39
loc_A36F
        LEAU   <<3,U                    ; A36F 3343
        BRA    loc_A34E                 ; A371 20db
loc_A373
        LDA    #$06                     ; A373 8606  else pick by distance from table $E44A: (min, max, state)
        STA    <tmp_50                  ; A375 9750
        LDA    <<-$0C,X                 ; A377 a614
        SUBA   #$08                     ; A379 8008
        SUBA   pl_x                     ; A37B b03104
        BCC    loc_A381                 ; A37E 2401
        NEGA                            ; A380 40
loc_A381
        LDU    #boss_action_range_tbl   ; A381 cee44a
loc_A384
        CMPA   ,U                       ; A384 a1c4
        BCS    loc_A390                 ; A386 2508
        CMPA   <<1,U                    ; A388 a141
        BHI    loc_A390                 ; A38A 2204
        LDA    <<2,U                    ; A38C a642
        BRA    loc_A397                 ; A38E 2007
loc_A390
        LEAU   <<3,U                    ; A390 3343
        DEC    <tmp_50                  ; A392 0a50
        BNE    loc_A384                 ; A394 26ee
        RTS                             ; A396 39
loc_A397
        LDB    <difficulty              ; A397 d67c  wait until the cooldown allows: longer at low difficulty
        COMB                            ; A399 53
        ANDB   #$1F                     ; A39A c41f
        ADDB   #$07                     ; A39C cb07
        CMPB   <<-5,X                   ; A39E e11b
        BHI    loc_A3BF                 ; A3A0 221d
        CMPA   #$09                     ; A3A2 8109  distance entry 9 = special attack, depends on stage
        BNE    loc_A3BB                 ; A3A4 2615
        LDB    <stage_in_loop           ; A3A6 d679
        CMPB   #$02                     ; A3A8 c102
        BEQ    loc_A3B8                 ; A3AA 270c
        CMPB   #$04                     ; A3AC c104
        BEQ    loc_A3B8                 ; A3AE 2708
        CMPB   #$03                     ; A3B0 c103
        BEQ    loc_A3C0                 ; A3B2 270c
        LDA    #$0A                     ; A3B4 860a
        BRA    loc_A3BB                 ; A3B6 2003
loc_A3B8
        CLR    shot0_pending            ; A3B8 7f3356
loc_A3BB
        STA    <<-$0F,X                 ; A3BB a711
        CLR    <<2,X                    ; A3BD 6f02
loc_A3BF
        RTS                             ; A3BF 39
loc_A3C0
        LDA    #$0B                     ; A3C0 860b
        CLR    shot0_pending            ; A3C2 7f3356
        BRA    loc_A3B8                 ; A3C5 20f1

* ---- boss_flash_last_hit: after 4 hits the boss colour alternates
boss_flash_last_hit
        LDX    #boss_ctl_ix             ; A3C7 8e32b0
        LDA    <<4,X                    ; A3CA a604
        CMPA   #$04                     ; A3CC 8104
        BNE    loc_A3F6                 ; A3CE 2626
        LDB    <<-7,X                   ; A3D0 e619
        ANDB   #$F0                     ; A3D2 c4f0
        LDA    <frame_count_lo          ; A3D4 9620
        ANDA   #$02                     ; A3D6 8402
        BNE    loc_A3DC                 ; A3D8 2602
        ORB    #$02                     ; A3DA ca02
loc_A3DC
        STB    <<-7,X                   ; A3DC e719
        STB    <$19,X                   ; A3DE e78819
        STB    <$39,X                   ; A3E1 e78839
        STB    <-$27,X                  ; A3E4 e788d9
        STB    <-$47,X                  ; A3E7 e788b9
        LDA    <<-$0F,X                 ; A3EA a611
        CMPA   #$0B                     ; A3EC 810b
        BNE    loc_A3F6                 ; A3EE 2606
        STB    spr3300_attr             ; A3F0 f73309  state $0B also colours the weapon sprites
        STB    spr3340_attr             ; A3F3 f73349
loc_A3F6
        RTS                             ; A3F6 39
