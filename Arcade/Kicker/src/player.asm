* player - starts at $74B4

* ---- round_init_layout1: stage_setup_tbl entry for stage_x2 = 2 only.
* Presets byte pairs ($80,$40) ($50,$40) ($20,$40) at $3048/$304B/$304E (never read back at runtime), then common init.
* Purpose unknown: no reader in the listing and none at runtime.
round_init_layout1
        LDU    #layout_pairs_m1         ; 74B4 ce3047
        LDD    #$8040                   ; 74B7 cc8040
        STA    <<1,U                    ; 74BA a741
        STB    <<2,U                    ; 74BC e742
        STB    <<5,U                    ; 74BE e745
        STB    <<8,U                    ; 74C0 e748
        LDD    #$5020                   ; 74C2 cc5020
        STA    <<4,U                    ; 74C5 a744
        STB    <<7,U                    ; 74C7 e747
        BRA    round_init_enemies       ; 74C9 2000

* ---- round_init_enemies: place the on-screen enemies at round start.
* Up to 5 enemies (3 in a boss round), limited by enemies_left. Each enemy is $40 bytes
* (two sprite records, X register = base+$10), starting at base $31A0.
round_init_enemies
        LDA    <boss_round              ; 74CB 9698
        CMPA   #$01                     ; 74CD 8101
        BNE    loc_74D8                 ; 74CF 2607
        JSR    init_boss                ; 74D1 bd9b99  boss round: set up the boss
        LDB    #$03                     ; 74D4 c603
        BRA    loc_74DA                 ; 74D6 2002
loc_74D8
        LDB    #$05                     ; 74D8 c605
loc_74DA
        CMPB   <enemies_left            ; 74DA d187
        BLS    loc_74E4                 ; 74DC 2306
        LDB    <enemies_left            ; 74DE d687
        LBEQ   loc_7576                 ; 74E0 10270092
loc_74E4
        STB    <tmp_51                  ; 74E4 d751
        LDX    #enemy_ix                ; 74E6 8e31b0
        LDY    #spawn_pos_tbl           ; 74E9 108ec142  (X, Y) start position per enemy
loc_74ED
        LDD    ,Y++                     ; 74ED eca1
        STA    <<-$0C,X                 ; 74EF a714
        STA    <$14,X                   ; 74F1 a78814
        STB    <<-$0A,X                 ; 74F4 e716
        STB    <<5,X                    ; 74F6 e705
        ADDB   #$10                     ; 74F8 cb10
        STB    <$16,X                   ; 74FA e78816
        INC    <<-$10,X                 ; 74FD 6c10  activate both sprite records
        INC    <$10,X                   ; 74FF 6c8810
        LDD    #$0000                   ; 7502 cc0000
        STD    <<-$0F,X                 ; 7505 ed11
        STA    <<-$0D,X                 ; 7507 a713
        STD    <<-2,X                   ; 7509 ed1e
        STD    ,X                       ; 750B ed84
        STA    <<8,X                    ; 750D a708
        STA    <$28,X                   ; 750F a78828
        INCA                            ; 7512 4c
        STA    <<-3,X                   ; 7513 a71d
        LDD    #$8080                   ; 7515 cc8080
        STD    <<6,X                    ; 7518 ed06
        LDA    #$02                     ; 751A 8602
        STA    <<$0F,X                  ; 751C a70f
        CMPX   #$31B0                   ; 751E 8c31b0  first enemy is marked (+$14 = 7): hitting it releases the item
        BNE    loc_7527                 ; 7521 2604
        LDA    #$07                     ; 7523 8607
        STA    <<4,X                    ; 7525 a704
loc_7527
        PSHS   Y                        ; 7527 3420
        JSR    set_anim_from_state      ; 7529 bd660f
        PULS   Y                        ; 752C 3520
        LEAX   <$40,X                   ; 752E 308840
        DEC    <tmp_51                  ; 7531 0a51
        BNE    loc_74ED                 ; 7533 26b8
        JSR    assign_enemy_attr2       ; 7535 bd7577  assign second per-type attribute, then fall into type assignment

* ---- assign_enemy_types: distribute enemy types over the active slots.
* Difficulty record (get_difficulty_record) byte 0 selects an 8-byte count list in formation_behaviour_tbl:
* entry n = how many enemies get type n (stored at slot +$12).
assign_enemy_types
        LDX    #enemy_ix                ; 7538 8e31b0
        JSR    get_difficulty_record    ; 753B bd9d4f
        LDA    ,U                       ; 753E a6c4
        LDB    #$08                     ; 7540 c608
        MUL                             ; 7542 3d
        LDU    #formation_behaviour_tbl ; 7543 cee185
        LEAU   D,U                      ; 7546 33cb
        LDB    #$03                     ; 7548 c603
        LDA    <boss_round              ; 754A 9698
        CMPA   #$01                     ; 754C 8101
        BEQ    loc_7552                 ; 754E 2702
        LDB    #$05                     ; 7550 c605
loc_7552
        STB    <tmp_50                  ; 7552 d750
        CLRB                            ; 7554 5f
loc_7555
        LDA    ,U+                      ; 7555 a6c0
        STA    <tmp_51                  ; 7557 9751
        BEQ    loc_7573                 ; 7559 2718
loc_755B
        LDA    assign_all_slots         ; 755B b6303f  include inactive slots when assign_all_slots is set
        BNE    loc_7564                 ; 755E 2604
        LDA    <<-$10,X                 ; 7560 a610
        BEQ    loc_7568                 ; 7562 2704
loc_7564
        STB    <<2,X                    ; 7564 e702
        DEC    <tmp_51                  ; 7566 0a51
loc_7568
        LEAX   <$40,X                   ; 7568 308840
        DEC    <tmp_50                  ; 756B 0a50
        BEQ    loc_7576                 ; 756D 2707
        TST    <tmp_51                  ; 756F 0d51
        BNE    loc_755B                 ; 7571 26e8
loc_7573
        INCB                            ; 7573 5c
        BRA    loc_7555                 ; 7574 20df
loc_7576
        RTS                             ; 7576 39

* ---- assign_enemy_attr2: same scheme with difficulty record byte 1 and 7-byte
* lists in formation_attack_tbl; stores at slot +$13. That byte is the attack style ($9325).
assign_enemy_attr2
        LDX    #enemy_ix                ; 7577 8e31b0
        JSR    get_difficulty_record    ; 757A bd9d4f
        LDA    <<1,U                    ; 757D a641
        LDB    #$07                     ; 757F c607
        MUL                             ; 7581 3d
        LDU    #formation_attack_tbl    ; 7582 cee1d5
        LEAU   D,U                      ; 7585 33cb
        LDB    #$03                     ; 7587 c603
        LDA    <boss_round              ; 7589 9698
        CMPA   #$01                     ; 758B 8101
        BEQ    loc_7591                 ; 758D 2702
        LDB    #$05                     ; 758F c605
loc_7591
        STB    <tmp_50                  ; 7591 d750
        CLRB                            ; 7593 5f
loc_7594
        LDA    ,U+                      ; 7594 a6c0
        STA    <tmp_51                  ; 7596 9751
        BEQ    loc_75B2                 ; 7598 2718
loc_759A
        LDA    assign_all_slots         ; 759A b6303f
        BNE    loc_75A3                 ; 759D 2604
        LDA    <<-$10,X                 ; 759F a610
        BEQ    loc_75A7                 ; 75A1 2704
loc_75A3
        STB    <<3,X                    ; 75A3 e703
        DEC    <tmp_51                  ; 75A5 0a51
loc_75A7
        LEAX   <$40,X                   ; 75A7 308840
        DEC    <tmp_50                  ; 75AA 0a50
        BEQ    loc_75B5                 ; 75AC 2707
        TST    <tmp_51                  ; 75AE 0d51
        BNE    loc_759A                 ; 75B0 26e8
loc_75B2
        INCB                            ; 75B2 5c
        BRA    loc_7594                 ; 75B3 20df
loc_75B5
        RTS                             ; 75B5 39

* ---- enemy_slot_reset: (re)initialise the enemy at X (both sprite records) at Y=$20.
* Called from the spawner code at $A4A4.
enemy_slot_reset
        LDB    #$20                     ; 75B6 c620
        STB    <<5,X                    ; 75B8 e705
        ADDB   #$10                     ; 75BA cb10
        STB    <$16,X                   ; 75BC e78816
        INC    <<-$10,X                 ; 75BF 6c10
        INC    <$10,X                   ; 75C1 6c8810
        LDD    #$0000                   ; 75C4 cc0000
        STD    <<-$0F,X                 ; 75C7 ed11
        STA    <<-$0D,X                 ; 75C9 a713
        STD    <<-2,X                   ; 75CB ed1e
        STD    ,X                       ; 75CD ed84
        STA    <<8,X                    ; 75CF a708
        STA    <$28,X                   ; 75D1 a78828
        CMPX   #$31B0                   ; 75D4 8c31b0  the first enemy slot keeps the item-carrier mark
        BNE    loc_75DB                 ; 75D7 2602
        LDA    #$07                     ; 75D9 8607
loc_75DB
        STA    <<4,X                    ; 75DB a704
        LDU    #respawn_bytes_tbl       ; 75DD cec14c
        INC    spawn_dir_cycle          ; 75E0 7c303b  cycle through four initial direction pairs (respawn_bytes_tbl)
        LDA    spawn_dir_cycle          ; 75E3 b6303b
        ANDA   #$03                     ; 75E6 8403
        LSLA                            ; 75E8 48
        LDD    A,U                      ; 75E9 ecc6
        STD    <<6,X                    ; 75EB ed06
        CLRA                            ; 75ED 4f
        INCA                            ; 75EE 4c
        STA    <<-3,X                   ; 75EF a71d
        JMP    set_anim_from_state      ; 75F1 7e660f

* ---- init_spawner_records: fill the two records at $3050 from the per-stage table stage_door_ptr_tbl
* (per record: VRAM address at +3, byte at +6, word at +7).
init_spawner_records
        LDY    #spawner_records         ; 75F4 108e3050
        LDA    <stage_x2                ; 75F8 96b9
        LDU    #stage_door_ptr_tbl      ; 75FA cec154
        LDU    A,U                      ; 75FD eec6
        LDA    #$02                     ; 75FF 8602
loc_7601
        LDX    ,U++                     ; 7601 aec1
        STX    <<3,Y                    ; 7603 af23
        LDB    ,U+                      ; 7605 e6c0
        STB    <<6,Y                    ; 7607 e726
        LDX    ,U++                     ; 7609 aec1
        STX    <<7,Y                    ; 760B af27
        LEAY   <<$0B,Y                  ; 760D 312b
        DECA                            ; 760F 4a
        BNE    loc_7601                 ; 7610 26ef
        RTS                             ; 7612 39

* ---- player_frame_extra: player_update plus the calls to update_enemies and update_spawning.
player_frame_extra
        JSR    player_update            ; 7613 bd761c
        JSR    update_enemies           ; 7616 bd90af
        JMP    update_spawning          ; 7619 7ea3f7

* ---- player_update: per-frame player entry. Handles energy bar, item object, action state
* machine and the fly-by bonus object.
player_update
        LDX    #pl_dead                 ; 761C 8e3110
        INCA                            ; 761F 4c
        STA    pl_upper_on              ; 7620 b73120
        LDD    #$0180                   ; 7623 cc0180  walk speed while holding the thrown-type item
        STD    pl_item_walk_speed       ; 7626 fd3178
        JSR    player_energy_and_item   ; 7629 bd76f0
        LDA    <<-$0F,X                 ; 762C a611  one damage unit left: flash the player's colour
        CMPA   #$03                     ; 762E 8103
        BNE    loc_7650                 ; 7630 261e
        LDA    <<-7,X                   ; 7632 a619
        ORA    #$02                     ; 7634 8a02
        STA    <<-7,X                   ; 7636 a719
        STA    pl_limb_attr             ; 7638 b73149
        STA    pl_upper_attr            ; 763B b73129
        LDB    <frame_count_lo          ; 763E d620
        ANDB   #$04                     ; 7640 c404
        BEQ    loc_7650                 ; 7642 270c
        LDA    <<-7,X                   ; 7644 a619
        ANDA   #$FC                     ; 7646 84fc
        STA    <<-7,X                   ; 7648 a719
        STA    pl_limb_attr             ; 764A b73149
        STA    pl_upper_attr            ; 764D b73129
loc_7650
        INCA                            ; 7650 4c
        STA    pl_body_on               ; 7651 b73100
        STA    pl_upper_on              ; 7654 b73120
        LDA    <stage_phase             ; 7657 969a  fly-by bonus: skipped when stage_phase set or already used
        BNE    loc_76D3                 ; 7659 2678
        LDA    <flyby_state             ; 765B 969b
        CMPA   #$02                     ; 765D 8102
        BEQ    loc_76D3                 ; 765F 2772
        LDA    flyby_active             ; 7661 b63134
        BNE    flyby_move               ; 7664 263c
        LDA    special_hit_count        ; 7666 b63133  needs two hits on the first enemy
        CMPA   #$02                     ; 7669 8102
        BNE    loc_76D3                 ; 766B 2666
        STA    flyby_sprite             ; 766D b732e0  spawn bonus object at the left edge, at player height + 8
        LDA    #$10                     ; 7670 8610
        STA    boss_limb_x              ; 7672 b732e4
        LDA    pl_y                     ; 7675 b63106
        ADDA   #$08                     ; 7678 8b08
        STA    boss_limb_y              ; 767A b732e6
        STA    spr3300_y                ; 767D b73306
        LDA    #$80                     ; 7680 8680
        STA    spr32E0_attr             ; 7682 b732e9
        STA    spr3300_attr             ; 7685 b73309
        LDA    <stage_in_loop           ; 7688 9679
        LDU    #stage_flyby_code_tbl    ; 768A cec190
        LDB    A,U                      ; 768D e6c6
        STB    spr32E0_code             ; 768F f732e8
        LDA    #$01                     ; 7692 8601
        STA    flyby_active             ; 7694 b73134
        STA    <flyby_state             ; 7697 979b
        LDD    #$0405                   ; 7699 cc0405  score task (4) index 5
        JSR    post_task                ; 769C bd65f2
        JSR    snd_sfx_15               ; 769F bdaf17
flyby_move
        LDD    boss_limb_x              ; 76A2 fc32e4
        CMPA   #$E8                     ; 76A5 81e8
        BHI    flyby_end                ; 76A7 220d
        ADDD   #$0140                   ; 76A9 c30140  move right until X > $E8
        STD    boss_limb_x              ; 76AC fd32e4
        ADDA   #$10                     ; 76AF 8b10
        STD    spr3300_x                ; 76B1 fd3304
        BRA    loc_76D3                 ; 76B4 201d
flyby_end
        LDA    #$02                     ; 76B6 8602
        STA    <flyby_state             ; 76B8 979b
        CLRA                            ; 76BA 4f
        STA    flyby_sprite             ; 76BB b732e0
        STA    flyby_sprite2            ; 76BE b73300
        STA    boss_limb_x              ; 76C1 b732e4
        STA    boss_limb_y              ; 76C4 b732e6
        STA    spr32E0_code             ; 76C7 b732e8
        STA    spr32E0_attr             ; 76CA b732e9
        STA    flyby_active             ; 76CD b73134
        STA    special_hit_count        ; 76D0 b73133
loc_76D3
        RTS                             ; 76D3 39

* ---- flyby_collect: player attack touched the bonus object; show score sprite, add points once.
flyby_collect
        LDA    spr3300_code             ; 76D4 b63308
        CMPA   #$50                     ; 76D7 8150
        BEQ    loc_76D3                 ; 76D9 27f8
        JSR    snd_sfx_0d               ; 76DB bdaf11
        LDD    #$4650                   ; 76DE cc4650
        STA    spr32E0_code             ; 76E1 b732e8
        STB    spr3300_code             ; 76E4 f73308
        STB    flyby_sprite2            ; 76E7 f73300
        LDD    #$0407                   ; 76EA cc0407  score task (4) index 7
        JMP    post_task                ; 76ED 7e65f2

* ---- player_energy_and_item: low-energy sound, energy bar, then item / action handling.
player_energy_and_item
        LDA    clear_timer              ; 76F0 b63031
        BNE    energy_bar_draw          ; 76F3 2616
        LDA    <<-$0D,X                 ; 76F5 a613
        BNE    energy_bar_draw          ; 76F7 2612
        LDA    <<-$0F,X                 ; 76F9 a611
        CMPA   #$03                     ; 76FB 8103  pl_damage = 3 (one unit left), only once
        BNE    energy_bar_draw          ; 76FD 260c
        STA    <<-$0D,X                 ; 76FF a713
        LDB    <stage_x2                ; 7701 d6b9
        LDY    #stage_event_sound_tbl   ; 7703 108ec195
        JSR    [B,Y]                    ; 7707 adb5  per-stage sound request (stage_event_sound_tbl)
        BRA    energy_bar_draw          ; 7709 2000

* ---- energy bar: one colour-RAM cell per damage unit from $3A23 upward (step -$20);
* the newest one blinks with play tick bit 3.
energy_bar_draw
        LDB    #$01                     ; 770B c601
        LDA    <frame_count_lo          ; 770D 9620
        ANDA   #$08                     ; 770F 8408
        BEQ    loc_7715                 ; 7711 2702
        LDB    #$00                     ; 7713 c600
loc_7715
        LDA    <<-$0F,X                 ; 7715 a611
        BEQ    player_item_check        ; 7717 2726
        LDA    <<-$0F,X                 ; 7719 a611
        CMPA   #$04                     ; 771B 8104
        BEQ    loc_773A                 ; 771D 271b
        STA    <tmp_51                  ; 771F 9751
        LDY    #vram_3E23               ; 7721 108e3e23
loc_7725
        LEAY   <-$20,Y                  ; 7725 31a8e0
        DEC    <tmp_51                  ; 7728 0a51
        BEQ    loc_7734                 ; 772A 2708
        LDA    #$01                     ; 772C 8601
        STA    >-$400,Y                 ; 772E a7a9fc00
        BRA    loc_7725                 ; 7732 20f1
loc_7734
        STB    >-$400,Y                 ; 7734 e7a9fc00
        BRA    player_item_check        ; 7738 2005
loc_773A
        LDA    #$01                     ; 773A 8601
        STA    cram_39C3                ; 773C b739c3  fourth cell
player_item_check
        LDA    <<-$0E,X                 ; 773F a612
        BEQ    loc_774C                 ; 7741 2709
        CMPA   #$6F                     ; 7743 816f  item about to run low: restart walk animation
        BNE    loc_7749                 ; 7745 2602
        INC    <<6,X                    ; 7747 6c06
loc_7749
        JMP    player_step_with_item    ; 7749 7e8737  holding an item
loc_774C
        LDA    <<-1,X                   ; 774C a61f  no item object in play
        BNE    item_object_update       ; 774E 260d
        CLRA                            ; 7750 4f
        STA    item_on                  ; 7751 b73160
        STA    item_x                   ; 7754 b73164
        STA    item_y                   ; 7757 b73166
        JMP    item_done                ; 775A 7e78f4
item_object_update
        PSHS   X                        ; 775D 3410
        LDX    #item_vel_y              ; 775F 8e3170  X = item object ($3160 record + velocity and type)
        LDA    item_phase               ; 7762 b6310f
        CMPA   #$01                     ; 7765 8101
        BEQ    item_launch              ; 7767 270f
        CMPA   #$03                     ; 7769 8103
        BEQ    item_launch              ; 776B 270b
        LDA    item_mode                ; 776D b63163
        CMPA   #$01                     ; 7770 8101
        LBEQ   item_thrown_move         ; 7772 102700c6
        BRA    item_fly                 ; 7776 206e

* ---- item_launch: (item_phase 1 or 3) toss the item upward from the enemy that was hit;
* types 2/3 and an expired item start from the player instead.
item_launch
        LDA    pl_floor_y               ; 7778 b6311b
        CMPA   #$A0                     ; 777B 81a0  weaker toss on the top floor
        BNE    loc_7784                 ; 777D 2605
        LDD    #$0500                   ; 777F cc0500
        BRA    loc_7787                 ; 7782 2003
loc_7784
        LDD    #$0600                   ; 7784 cc0600
loc_7787
        STD    ,X                       ; 7787 ed84
        STA    <<-$10,X                 ; 7789 a710
        LDA    item_phase               ; 778B b6310f
        CMPA   #$03                     ; 778E 8103
        BEQ    loc_779B                 ; 7790 2709
        LDD    last_hit_xy              ; 7792 fc3172
        STA    item_x                   ; 7795 b73164
        STB    item_y                   ; 7798 f73166
loc_779B
        LDA    item_type                ; 779B b63175
        CMPA   #$02                     ; 779E 8102
        BEQ    loc_77A6                 ; 77A0 2704
        CMPA   #$03                     ; 77A2 8103
        BNE    item_launch_type         ; 77A4 260c
loc_77A6
        LDA    pl_x                     ; 77A6 b63104
        LDB    pl_y                     ; 77A9 f63106
        STA    item_x                   ; 77AC b73164
        STB    item_y                   ; 77AF f73166
item_launch_type
        LDA    pl_facing                ; 77B2 b6310d
        STA    <<4,X                    ; 77B5 a704
        LDA    item_type                ; 77B7 b63175
        BEQ    loc_77C0                 ; 77BA 2704
        CMPA   #$04                     ; 77BC 8104
        BNE    loc_77C5                 ; 77BE 2605
loc_77C0
        LDA    #$01                     ; 77C0 8601
        STA    item_type                ; 77C2 b73175
loc_77C5
        LDA    item_type                ; 77C5 b63175
        LDU    #item_code_tbl           ; 77C8 cec19f  sprite code per item type
        LDB    A,U                      ; 77CB e6c6
        STB    item_code                ; 77CD f73168
        LDA    item_phase               ; 77D0 b6310f
        CMPA   #$01                     ; 77D3 8101
        BEQ    loc_77E3                 ; 77D5 270c
        JSR    snd_sfx_06               ; 77D7 bdaeed
        INC    pl_walk_start            ; 77DA 7c3116
        CLR    orbit_started            ; 77DD 7f316f
        CLR    item_mode                ; 77E0 7f3163
loc_77E3
        INC    item_phase               ; 77E3 7c310f

* ---- item_fly: move the airborne item (vertical velocity with gravity $30, sideways drift).
item_fly
        LDD    <<-$0A,X                 ; 77E6 ec16
        CMPA   #$F0                     ; 77E8 81f0
        BCS    loc_77EE                 ; 77EA 2502
        CLR    <<-$10,X                 ; 77EC 6f10
loc_77EE
        ADDA   ,X                       ; 77EE ab84
        STD    <<-$0A,X                 ; 77F0 ed16
        LDD    ,X                       ; 77F2 ec84
        SUBD   #$0030                   ; 77F4 830030
        STD    ,X                       ; 77F7 ed84
        LDA    item_phase               ; 77F9 b6310f
        CMPA   #$04                     ; 77FC 8104
        BEQ    loc_7810                 ; 77FE 2710
        LDA    <<-$0C,X                 ; 7800 a614  phases below 4 drift 1 pixel per frame
        LDB    <<4,X                    ; 7802 e604
        BEQ    loc_780A                 ; 7804 2704
        ADDA   #$01                     ; 7806 8b01
        BRA    loc_780C                 ; 7808 2002
loc_780A
        SUBA   #$01                     ; 780A 8001
loc_780C
        STA    <<-$0C,X                 ; 780C a714
        BRA    loc_782C                 ; 780E 201c
loc_7810
        LDB    <<4,X                    ; 7810 e604
        BEQ    loc_781B                 ; 7812 2707
        LDD    <<-$0C,X                 ; 7814 ec14  phase 4 (expired) leaves at 2 pixels per frame
        ADDD   #$0200                   ; 7816 c30200
        BRA    loc_7820                 ; 7819 2005
loc_781B
        LDD    <<-$0C,X                 ; 781B ec14
        SUBD   #$0200                   ; 781D 830200
loc_7820
        STD    <<-$0C,X                 ; 7820 ed14
        LDA    item_type                ; 7822 b63175
        CMPA   #$02                     ; 7825 8102
        BNE    loc_782C                 ; 7827 2603
        CLR    shot2_on                 ; 7829 7f3180
loc_782C
        LDA    #$80                     ; 782C 8680
        STA    <<-7,X                   ; 782E a719
        LDB    <frame_count_lo          ; 7830 d620
        ANDB   #$03                     ; 7832 c403
        BNE    item_offscreen_check     ; 7834 2637
        LDA    #$82                     ; 7836 8682
        STA    <<-7,X                   ; 7838 a719
        BRA    item_offscreen_check     ; 783A 2031
item_thrown_move
        LDB    item_throw_timer         ; 783C f63159  thrown item's lifetime
        BNE    loc_7849                 ; 783F 2608
        CLR    pl_item_timer            ; 7841 7f3102  ran out: drop it (item_phase 3)
        LDA    #$03                     ; 7844 8603
        STA    item_phase               ; 7846 b7310f
loc_7849
        LDB    pl_facing                ; 7849 f6310d
        BNE    loc_7855                 ; 784C 2607
        LDD    <<-$0C,X                 ; 784E ec14
        ADDD   #$0480                   ; 7850 c30480
        BRA    loc_785A                 ; 7853 2005
loc_7855
        LDD    <<-$0C,X                 ; 7855 ec14
        SUBD   #$0480                   ; 7857 830480
loc_785A
        STD    <<-$0C,X                 ; 785A ed14
        LDA    #$02                     ; 785C 8602
        STA    hit_test_mode            ; 785E b73161
        PSHS   X                        ; 7861 3410
        LDA    #$02                     ; 7863 8602
        STA    attack_source            ; 7865 b73155
        JSR    attack_test_enemies      ; 7868 bd7915  thrown item hits enemies
        PULS   X                        ; 786B 3510
item_offscreen_check
        LDA    <<-$0C,X                 ; 786D a614
        CMPA   #$F8                     ; 786F 81f8
        BHI    item_lost                ; 7871 220a
        CMPA   #$08                     ; 7873 8108
        BCS    item_lost                ; 7875 2506
        LDA    <<-$0A,X                 ; 7877 a616
        CMPA   #$10                     ; 7879 8110
        BHI    item_catch_test          ; 787B 2214
item_lost
        INC    item_type                ; 787D 7c3175  a missed item comes back as the next type
        CLRA                            ; 7880 4f
        CLRB                            ; 7881 5f
        STA    <<-$10,X                 ; 7882 a710
        STD    <<-$0C,X                 ; 7884 ed14
        STD    <<-$0A,X                 ; 7886 ed16
        STA    item_phase               ; 7888 b7310f
        STA    pl_item_timer            ; 788B b73102
        STA    item_mode                ; 788E b73163
item_catch_test
        PULS   X                        ; 7891 3510
        LDU    #item_vel_y              ; 7893 ce3170
        LDA    ,U                       ; 7896 a6c4  can only be caught while falling (negative velocity)
        BPL    item_done                ; 7898 2a5a
        LDA    <<-$0C,U                 ; 789A a654
        SUBA   <<-$0C,X                 ; 789C a014
        ADDA   #$0D                     ; 789E 8b0d
        CMPA   #$1A                     ; 78A0 811a
        BCS    loc_78A6                 ; 78A2 2502
        BRA    item_done                ; 78A4 204e
loc_78A6
        LDA    <<-$0A,U                 ; 78A6 a656
        SUBA   <<-$0A,X                 ; 78A8 a016
        ADDA   #$0D                     ; 78AA 8b0d
        CMPA   #$1A                     ; 78AC 811a
        BHI    item_done                ; 78AE 2244
        LDA    item_type                ; 78B0 b63175  type 2 catch while staggered cancels the stagger pose and unlocks contact
        CMPA   #$02                     ; 78B3 8102
        BNE    loc_78C9                 ; 78B5 2612
        LDA    <<$0A,X                  ; 78B7 a60a
        CMPA   #$0A                     ; 78B9 810a
        BNE    loc_78C9                 ; 78BB 260c
        CLR    contact_lock             ; 78BD 7f3032
        LDD    #$0F07                   ; 78C0 cc0f07
        STA    pl_body_code             ; 78C3 b73108
        STB    pl_upper_code            ; 78C6 f73128
loc_78C9
        LDA    item_type                ; 78C9 b63175
        CMPA   #$01                     ; 78CC 8101
        BNE    loc_78E0                 ; 78CE 2610
        LDA    #$90                     ; 78D0 8690  type 1: hold $90, throw lifetime $90
        STA    <<-$0E,X                 ; 78D2 a712
        LDA    item_throw_timer         ; 78D4 b63159
        BNE    loc_78E4                 ; 78D7 260b
        LDA    #$90                     ; 78D9 8690
        STA    item_throw_timer         ; 78DB b73159
        BRA    loc_78E4                 ; 78DE 2004
loc_78E0
        LDA    #$60                     ; 78E0 8660  other types: hold $60
        STA    <<-$0E,X                 ; 78E2 a712
loc_78E4
        CLRA                            ; 78E4 4f
        CLRB                            ; 78E5 5f
        STA    <<-1,X                   ; 78E6 a71f
        STA    shot_fire_req            ; 78E8 b73154
        STA    item_on                  ; 78EB b73160
        STA    item_mode                ; 78EE b73163
        JSR    snd_sfx_0b               ; 78F1 bdaeff  pick-up sound
item_done
        LDA    item_type                ; 78F4 b63175
        CMPA   #$02                     ; 78F7 8102
        BEQ    loc_790D                 ; 78F9 2712
        LDA    <<$0A,X                  ; 78FB a60a  idle: preset jump velocities and remember the floor height
        BNE    loc_790D                 ; 78FD 260e
        LDD    #$0300                   ; 78FF cc0300
        STD    <<$0C,X                  ; 7902 ed0c  jump velocity 3.0
        LDD    #$0580                   ; 7904 cc0580
        STD    <<$0E,X                  ; 7907 ed0e  floor-up velocity 5.5
        LDA    <<-$0A,X                 ; 7909 a616
        STA    <<$0B,X                  ; 790B a70b
loc_790D
        JMP    player_step              ; 790D 7e7e9e

attack_test_foot
        LDA    #$01                     ; 7910 8601
        STA    hit_test_mode            ; 7912 b73161

* ---- attack_test_enemies: test the player's foot (limb record) or item sprite against
* the enemy records (step $20; 17 records, or 6 in a boss round, then the boss test).
* A hit writes the reaction flags to record byte +$18 (from record base): bit7 kick,
* bit6 item, bit5 knock to the left.
attack_test_enemies
        LDA    <round_end_flag          ; 7915 96c2
        BEQ    loc_791A                 ; 7917 2701
        RTS                             ; 7919 39
loc_791A
        LDX    #pl_dead                 ; 791A 8e3110
        LDA    <boss_round              ; 791D 9698
        BNE    loc_7925                 ; 791F 2604
        LDA    #$11                     ; 7921 8611
        BRA    loc_7927                 ; 7923 2002
loc_7925
        LDA    #$06                     ; 7925 8606
loc_7927
        STA    <tmp_50                  ; 7927 9750
        CLR    <tmp_52                  ; 7929 0f52
        LDU    #enemy_ix                ; 792B ce31b0
        LDA    hit_test_mode            ; 792E b63161
        CMPA   #$02                     ; 7931 8102
        BEQ    loc_7939                 ; 7933 2704
        LDA    <<-$0E,X                 ; 7935 a612
        BEQ    loc_793F                 ; 7937 2706
loc_7939
        LDY    #item_vel_y              ; 7939 108e3170
        BRA    item_scan_loop           ; 793D 2045
loc_793F
        LDA    item_mode                ; 793F b63163
        CMPA   #$01                     ; 7942 8101
        BEQ    loc_7939                 ; 7944 27f3
        LDY    #spr3140_ix              ; 7946 108e3150
foot_scan_loop
        LDA    <<-$0C,U                 ; 794A a654
        SUBA   <<-$0C,Y                 ; 794C a034
        ADDA   #$0E                     ; 794E 8b0e
        CMPA   #$1C                     ; 7950 811c  |dx| < 14
        BCS    loc_7956                 ; 7952 2502
        BRA    loc_7962                 ; 7954 200c
loc_7956
        LDA    <<-$0A,Y                 ; 7956 a636
        SUBA   #$08                     ; 7958 8008
        SUBA   <<-$0A,U                 ; 795A a056
        ADDA   #$08                     ; 795C 8b08
        CMPA   #$10                     ; 795E 8110
        BCS    loc_7972                 ; 7960 2510
loc_7962
        LEAU   <$20,U                   ; 7962 33c820
        DEC    <tmp_50                  ; 7965 0a50
        BNE    foot_scan_loop           ; 7967 26e1
        CLR    <tmp_51                  ; 7969 0f51
        LDA    <boss_round              ; 796B 9698
        LBNE   boss_hit_test            ; 796D 1026041b
        RTS                             ; 7971 39
loc_7972
        LDA    <<-$10,U                 ; 7972 a650
        BEQ    loc_7962                 ; 7974 27ec
        LDA    <<-$0F,U                 ; 7976 a651
        CMPA   #$07                     ; 7978 8107
        BEQ    loc_7962                 ; 797A 27e6
        LDA    <<8,U                    ; 797C a648  already reacting
        BITA   #$C0                     ; 797E 85c0
        BNE    loc_7962                 ; 7980 26e0
        BRA    foot_hit                 ; 7982 2056  hit
item_scan_loop
        LDA    <<-$0C,U                 ; 7984 a654
        SUBA   <<-$0C,Y                 ; 7986 a034
        ADDA   #$0E                     ; 7988 8b0e
        CMPA   #$1C                     ; 798A 811c  |dx| < 14, then |dy| < 14
        BCS    loc_7990                 ; 798C 2502
        BRA    loc_799A                 ; 798E 200a
loc_7990
        LDA    <<-$0A,U                 ; 7990 a656
        SUBA   <<-$0A,Y                 ; 7992 a036
        ADDA   #$0E                     ; 7994 8b0e
        CMPA   #$1C                     ; 7996 811c
        BCS    loc_79AA                 ; 7998 2510
loc_799A
        LEAU   <$20,U                   ; 799A 33c820
        DEC    <tmp_50                  ; 799D 0a50
        BNE    item_scan_loop           ; 799F 26e3
        CLR    <tmp_51                  ; 79A1 0f51
        LDA    <boss_round              ; 79A3 9698
        LBNE   boss_hit_test            ; 79A5 102603e3
        RTS                             ; 79A9 39
loc_79AA
        LDA    <<-$10,U                 ; 79AA a650
        BEQ    loc_799A                 ; 79AC 27ec
        LDA    <<-$0F,U                 ; 79AE a651
        CMPA   #$07                     ; 79B0 8107
        BEQ    loc_799A                 ; 79B2 27e6
        LDA    <<8,U                    ; 79B4 a648
        BITA   #$C0                     ; 79B6 85c0
        BNE    loc_799A                 ; 79B8 26e0
item_hit
        LDB    <<3,X                    ; 79BA e603
        BEQ    hit_apply                ; 79BC 2739
        INC    <tmp_52                  ; 79BE 0c52
        LDB    flyby_active             ; 79C0 f63134
        BEQ    loc_79D7                 ; 79C3 2712
        LEAU   ,U                       ; 79C5 33c4
        CMPU   #$32F0                   ; 79C7 118332f0
        LBEQ   flyby_collect            ; 79CB 1027fd05
        CMPU   #$3310                   ; 79CF 11833310
        LBEQ   flyby_collect            ; 79D3 1027fcfd
loc_79D7
        JMP    hit_apply_item           ; 79D7 7e7a5b
foot_hit
        LDB    flyby_active             ; 79DA f63134
        BEQ    loc_79F1                 ; 79DD 2712
        LEAU   ,U                       ; 79DF 33c4
        CMPU   #$32F0                   ; 79E1 118332f0
        LBEQ   flyby_collect            ; 79E5 1027fceb
        CMPU   #$3310                   ; 79E9 11833310
        LBEQ   flyby_collect            ; 79ED 1027fce3
loc_79F1
        LDB    <<3,X                    ; 79F1 e603
        BEQ    hit_apply                ; 79F3 2702
        INC    <tmp_52                  ; 79F5 0c52
hit_apply
        LDB    <<-$0E,X                 ; 79F7 e612  holding an item: item-hit flags
        BNE    hit_apply_item           ; 79F9 2660
        LDB    <<-1,X                   ; 79FB e61f  item object already in play
        BNE    loc_7A20                 ; 79FD 2621
        LDB    <boss_round              ; 79FF d698
        BNE    loc_7A09                 ; 7A01 2606
        LDB    <tmp_50                  ; 7A03 d650
        CMPB   #$06                     ; 7A05 c106
        BLS    loc_7A20                 ; 7A07 2317
loc_7A09
        LEAU   ,U                       ; 7A09 33c4
        CMPU   #$31B0                   ; 7A0B 118331b0  the first enemy's two records
        BEQ    loc_7A17                 ; 7A0F 2706
        CMPU   #$31D0                   ; 7A11 118331d0
        BNE    loc_7A20                 ; 7A15 2609
loc_7A17
        LDB    #$01                     ; 7A17 c601
        STB    <<-1,X                   ; 7A19 e71f  release the item
        INC    special_hit_count        ; 7A1B 7c3133
        BRA    loc_7A2C                 ; 7A1E 200c
loc_7A20
        LDB    <<-$0E,X                 ; 7A20 e612
        BNE    loc_7A2C                 ; 7A22 2608
        LDB    item_throw_timer         ; 7A24 f63159
        BNE    loc_7A2C                 ; 7A27 2603
        CLR    special_hit_count        ; 7A29 7f3133
loc_7A2C
        LDB    <<-3,X                   ; 7A2C e61d
        BNE    loc_7A34                 ; 7A2E 2604
        ORA    #$90                     ; 7A30 8a90  kick, facing right
        BRA    loc_7A36                 ; 7A32 2002
loc_7A34
        ORA    #$B0                     ; 7A34 8ab0  kick, facing left
loc_7A36
        STA    <<8,U                    ; 7A36 a748
        LDB    <<3,X                    ; 7A38 e603
        BEQ    loc_7A3E                 ; 7A3A 2702
        INC    <tmp_52                  ; 7A3C 0c52
loc_7A3E
        LDA    combo_timer              ; 7A3E b63130  combo window
        BNE    loc_7A4D                 ; 7A41 260a
        LDA    #$10                     ; 7A43 8610
        STA    combo_timer              ; 7A45 b73130
        CLR    combo_hit                ; 7A48 7f3131
        BRA    loc_7A52                 ; 7A4B 2005
loc_7A4D
        LDA    #$01                     ; 7A4D 8601
        STA    combo_hit                ; 7A4F b73131
loc_7A52
        PSHS   U                        ; 7A52 3440
        JSR    snd_sfx_0d               ; 7A54 bdaf11
        PULS   U                        ; 7A57 3540
        BRA    hit_score_popup          ; 7A59 2025
hit_apply_item
        LDB    <<-3,X                   ; 7A5B e61d
        BNE    loc_7A6D                 ; 7A5D 260e
        LDB    <hit_dir_unused          ; 7A5F d688
        BMI    loc_7A67                 ; 7A61 2b04
        ORA    #$50                     ; 7A63 8a50
        BRA    loc_7A69                 ; 7A65 2002
loc_7A67
        ORA    #$40                     ; 7A67 8a40
loc_7A69
        STA    <<8,U                    ; 7A69 a748
        BRA    hit_score_popup          ; 7A6B 2013
loc_7A6D
        LDB    <hit_dir_unused          ; 7A6D d688
        BMI    loc_7A75                 ; 7A6F 2b04
        ORA    #$70                     ; 7A71 8a70
        BRA    loc_7A77                 ; 7A73 2002
loc_7A75
        ORA    #$60                     ; 7A75 8a60
loc_7A77
        STA    <<8,U                    ; 7A77 a748
        PSHS   U                        ; 7A79 3440
        JSR    snd_sfx_07_b             ; 7A7B bdaf05
        PULS   U                        ; 7A7E 3540

* ---- hit_score_popup: remember the hit position and choose the score index:
* 1 normal, 4 airborne hit, 6 second hit inside the combo window.
hit_score_popup
        LDA    <<-$0C,U                 ; 7A80 a654
        LDB    <<-$0A,U                 ; 7A82 e656
        STD    last_hit_xy              ; 7A84 fd3172
        ADDB   #$10                     ; 7A87 cb10
        TFR    D,U                      ; 7A89 1f03
        LDA    #$01                     ; 7A8B 8601
        LDB    <tmp_52                  ; 7A8D d652
        BEQ    loc_7A93                 ; 7A8F 2702
        LDA    #$04                     ; 7A91 8604
loc_7A93
        LDB    item_mode                ; 7A93 f63163
        CMPB   #$01                     ; 7A96 c101
        BEQ    award_points_at          ; 7A98 2707
        LDB    combo_hit                ; 7A9A f63131
        BEQ    award_points_at          ; 7A9D 2702
        LDA    #$06                     ; 7A9F 8606

* ---- award_points_at: A = score index, U = X:Y. Shows the point value and impact sprites,
* then posts score task (4) with index A+1. Also used by the boss code ($9FF7).
* Original bug, seen at runtime: while a popup is shown (or during the time warning) the new index is dropped and
* the previous award is posted again. The 3000 points for beating the boss were replaced in 6 of 6 cases.
award_points_at
        LDB    hurry_active             ; 7AA1 f63068
        BNE    loc_7B02                 ; 7AA4 265c
        PSHS   A                        ; 7AA6 3402
        LDY    #popup_score_sprite      ; 7AA8 108e33c0
        LDB    #$02                     ; 7AAC c602
        LDA    combo_hit                ; 7AAE b63131
        BNE    loc_7ABB                 ; 7AB1 2608
        LDA    ,Y                       ; 7AB3 a6a4
        BEQ    loc_7ABB                 ; 7AB5 2704
        PULS   B                        ; 7AB7 3504
        BRA    loc_7B02                 ; 7AB9 2047
loc_7ABB
        INC    ,Y                       ; 7ABB 6ca4
        TFR    U,D                      ; 7ABD 1f30
        STA    <<4,Y                    ; 7ABF a724
        STB    <<6,Y                    ; 7AC1 e726
        STD    <popup_xy                ; 7AC3 dd5c
        PULS   B                        ; 7AC5 3504
        TFR    B,A                      ; 7AC7 1f98
        LDU    #popup_code_tbl          ; 7AC9 cec1a3  sprite code of the point value
        LDA    A,U                      ; 7ACC a6c6
        STA    <<8,Y                    ; 7ACE a728
        LDA    #$80                     ; 7AD0 8680
        STA    <<9,Y                    ; 7AD2 a729
        LDA    #$20                     ; 7AD4 8620
        STA    <$12,Y                   ; 7AD6 a7a812
        STB    <popup_points_index      ; 7AD9 d75e
        LDA    hurry_active             ; 7ADB b63068
        BNE    loc_7B02                 ; 7ADE 2622
        LDY    #popup_fx_sprite         ; 7AE0 108e33e0  second sprite: impact flash beside the hit
        INC    ,Y                       ; 7AE4 6ca4
        LDA    #$20                     ; 7AE6 8620
        STA    <$12,Y                   ; 7AE8 a7a812
        LDD    <popup_xy                ; 7AEB dc5c
        SUBB   #$08                     ; 7AED c008
        STB    <<6,Y                    ; 7AEF e726
        LDB    <<-3,X                   ; 7AF1 e61d
        BNE    loc_7AF9                 ; 7AF3 2604
        ADDA   #$05                     ; 7AF5 8b05
        BRA    loc_7AFB                 ; 7AF7 2002
loc_7AF9
        SUBA   #$05                     ; 7AF9 8005
loc_7AFB
        STA    <<4,Y                    ; 7AFB a724
        LDD    #$2880                   ; 7AFD cc2880
        STD    <<8,Y                    ; 7B00 ed28
loc_7B02
        LDB    <popup_points_index      ; 7B02 d65e
        INCB                            ; 7B04 5c
        LDA    #$04                     ; 7B05 8604
        JSR    post_task                ; 7B07 bd65f2
        CLR    combo_hit                ; 7B0A 7f3131
        RTS                             ; 7B0D 39

* ---- damage_popup: sprite above the player chosen by pl_damage (damage_popup_code_tbl), $30 frames.
damage_popup
        LDA    <<-$0F,X                 ; 7B0E a611
        CMPA   #$04                     ; 7B10 8104
        BEQ    loc_7B37                 ; 7B12 2723
        LDB    hurry_active             ; 7B14 f63068
        BNE    loc_7B37                 ; 7B17 261e
        LDU    #damage_popup_code_tbl   ; 7B19 cec1ae
        LDA    A,U                      ; 7B1C a6c6
        LDB    #$80                     ; 7B1E c680
        STD    spr33E0_code             ; 7B20 fd33e8
        LDA    #$30                     ; 7B23 8630
        STA    popup_fx_sprite          ; 7B25 b733e0
        STA    popup_fx_timer           ; 7B28 b733f2
        LDA    <<-$0C,X                 ; 7B2B a614
        STA    spr33E0_x                ; 7B2D b733e4
        LDA    <<-$0A,X                 ; 7B30 a616
        ADDA   #$20                     ; 7B32 8b20
        STA    spr33E0_y                ; 7B34 b733e6
loc_7B37
        RTS                             ; 7B37 39

* ---- round_clear_sequence: (jumped to from $6A86 / $A64D) pose the player, turn each
* remaining energy unit into a bonus (one per 16 frames, score index 7), then show the
* victory sprites; clear_timer counts down from $D0.
round_clear_sequence
        JSR    update_enemies           ; 7B38 bd90af
        JSR    scroll_camera            ; 7B3B bd68df
        JSR    redraw_edge_column       ; 7B3E bd69ae
        LDX    #pl_dead                 ; 7B41 8e3110
        LDA    clear_timer              ; 7B44 b63031
        BNE    clear_bonus_tick         ; 7B47 2635  first frame: set up
        LDA    #$D0                     ; 7B49 86d0
        STA    clear_timer              ; 7B4B b73031
        STA    contact_lock             ; 7B4E b73032
        LDA    <<-$0F,X                 ; 7B51 a611
        STA    clear_damage_saved       ; 7B53 b7315c
        LDD    #$0F07                   ; 7B56 cc0f07
        STA    pl_body_code             ; 7B59 b73108
        STB    pl_upper_code            ; 7B5C f73128
        LDA    #$80                     ; 7B5F 8680
        STA    pl_body_attr             ; 7B61 b73109
        STA    pl_upper_attr            ; 7B64 b73129
        LDA    pl_x                     ; 7B67 b63104
        STA    pl_upper_x               ; 7B6A b73124
        LDA    pl_y                     ; 7B6D b63106
        ADDA   #$10                     ; 7B70 8b10
        STA    pl_upper_y               ; 7B72 b73126
        CLR    pl_limb_on               ; 7B75 7f3140
        CLR    item_on                  ; 7B78 7f3160
        CLR    shot2_on                 ; 7B7B 7f3180
clear_bonus_tick
        LDY    #vram_3E23               ; 7B7E 108e3e23
        LDB    #$01                     ; 7B82 c601
        LDA    <<-$0F,X                 ; 7B84 a611
        BEQ    loc_7BA6                 ; 7B86 271e
        CMPA   #$04                     ; 7B88 8104
        BEQ    loc_7B96                 ; 7B8A 270a
loc_7B8C
        LEAY   <-$20,Y                  ; 7B8C 31a8e0
        STB    >-$400,Y                 ; 7B8F e7a9fc00  recolour the used cells of the energy bar
        DECA                            ; 7B93 4a
        BNE    loc_7B8C                 ; 7B94 26f6
loc_7B96
        LDA    <<-$0F,X                 ; 7B96 a611
        CMPA   #$04                     ; 7B98 8104
        LBEQ   clear_victory            ; 7B9A 10270029
        LDA    <frame_count_lo          ; 7B9E 9620
        ANDA   #$0F                     ; 7BA0 840f
        LBNE   loc_7C93                 ; 7BA2 102600ed
loc_7BA6
        LDY    #vram_3E23               ; 7BA6 108e3e23
        INC    <<-$0F,X                 ; 7BAA 6c11  consume one energy unit
        LDA    <<-$0F,X                 ; 7BAC a611
        CMPA   #$04                     ; 7BAE 8104
        BEQ    clear_victory            ; 7BB0 2715
        LDB    #$01                     ; 7BB2 c601
loc_7BB4
        LEAY   <-$20,Y                  ; 7BB4 31a8e0
        DECA                            ; 7BB7 4a
        BNE    loc_7BB4                 ; 7BB8 26fa
        STB    >-$400,Y                 ; 7BBA e7a9fc00
        JSR    snd_stop_sfx_02          ; 7BBE bdaee1
        LDD    #$0407                   ; 7BC1 cc0407  score task (4) index 7
        JMP    post_task                ; 7BC4 7e65f2
clear_victory
        DEC    clear_timer              ; 7BC7 7a3031
        LDA    clear_timer              ; 7BCA b63031
        CMPA   #$C0                     ; 7BCD 81c0
        LBHI   loc_7C93                 ; 7BCF 102200c0
        LDA    clear_damage_saved       ; 7BD3 b6315c
        CMPA   #$03                     ; 7BD6 8103  no bonus sprites when only one unit was left
        BEQ    clear_victory_pose       ; 7BD8 272d
        LDD    #$70D0                   ; 7BDA cc70d0
        STA    spr3360_x                ; 7BDD b73364
        STB    spr3360_y                ; 7BE0 f73366
        STB    spr3380_y                ; 7BE3 f73386
        ADDA   #$10                     ; 7BE6 8b10
        STA    spr3380_x                ; 7BE8 b73384
        STA    spr3360_on               ; 7BEB b73360
        STA    spr3380_on               ; 7BEE b73380
        STA    upper_hit_3136           ; 7BF1 b73136
        LDA    clear_damage_saved       ; 7BF4 b6315c
        LDU    #clear_popup_code_tbl    ; 7BF7 cec1b4
        LDA    A,U                      ; 7BFA a6c6
        LDB    #$80                     ; 7BFC c680
        STD    spr3360_code             ; 7BFE fd3368
        LDD    #$5080                   ; 7C01 cc5080
        STD    spr3380_code             ; 7C04 fd3388
clear_victory_pose
        CLR    shot2_on                 ; 7C07 7f3180
        LDD    #$1D15                   ; 7C0A cc1d15
        STA    pl_body_code             ; 7C0D b73108
        STB    pl_upper_code            ; 7C10 f73128
        LDA    pl_limb_code             ; 7C13 b63148
        CMPA   #$1E                     ; 7C16 811e
        BEQ    loc_7C93                 ; 7C18 2779  pose already set
        JSR    snd_sfx_10               ; 7C1A bdaef9
        LDD    #$1E16                   ; 7C1D cc1e16
        STA    pl_limb_code             ; 7C20 b73148
        STB    item_code                ; 7C23 f73168
        LDD    #$3132                   ; 7C26 cc3132
        STA    spr33C0_code             ; 7C29 b733c8
        STB    spr33E0_code             ; 7C2C f733e8
        LDA    #$3B                     ; 7C2F 863b
        STA    spr33A0_code             ; 7C31 b733a8
        LDA    #$80                     ; 7C34 8680
        STA    pl_limb_on               ; 7C36 b73140
        STA    item_on                  ; 7C39 b73160
        STA    pl_limb_attr             ; 7C3C b73149
        STA    item_attr                ; 7C3F b73169
        STA    pl_body_attr             ; 7C42 b73109
        STA    pl_upper_attr            ; 7C45 b73129
        STA    spr33A0_attr             ; 7C48 b733a9
        STA    spr33C0_attr             ; 7C4B b733c9
        STA    spr33E0_attr             ; 7C4E b733e9
        STA    spr33A0_on               ; 7C51 b733a0
        STA    popup_score_sprite       ; 7C54 b733c0
        STA    popup_fx_sprite          ; 7C57 b733e0
        LDA    pl_x                     ; 7C5A b63104
        STA    pl_upper_x               ; 7C5D b73124
        ADDA   #$10                     ; 7C60 8b10
        STA    pl_limb_x                ; 7C62 b73144
        STA    item_x                   ; 7C65 b73164
        LDA    pl_x                     ; 7C68 b63104
        SUBA   #$08                     ; 7C6B 8008
        STA    spr33C0_x                ; 7C6D b733c4
        ADDA   #$10                     ; 7C70 8b10
        STA    spr33E0_x                ; 7C72 b733e4
        ADDA   #$10                     ; 7C75 8b10
        STA    spr33A0_x                ; 7C77 b733a4
        LDA    pl_y                     ; 7C7A b63106
        STA    pl_limb_y                ; 7C7D b73146
        ADDA   #$10                     ; 7C80 8b10
        STA    pl_upper_y               ; 7C82 b73126
        STA    item_y                   ; 7C85 b73166
        ADDA   #$10                     ; 7C88 8b10
        STA    spr33A0_y                ; 7C8A b733a6
        STA    spr33C0_y                ; 7C8D b733c6
        STA    spr33E0_y                ; 7C90 b733e6
loc_7C93
        LDA    clear_timer              ; 7C93 b63031
        CMPA   #$A0                     ; 7C96 81a0
        BNE    loc_7C9D                 ; 7C98 2603
        JSR    snd_stop_music_06        ; 7C9A bdaf53  jingle at clear_timer $A0
loc_7C9D
        RTS                             ; 7C9D 39

* ---- shot_test_enemies: hit test of the orbiting item / fired shot 1 ($3160), then fired
* shot 2 ($3180), against the enemy records (|dx| < 11, dy -8..+7).
shot_test_enemies
        LDA    <boss_round              ; 7C9E 9698
        BNE    loc_7CA6                 ; 7CA0 2604
        LDA    #$11                     ; 7CA2 8611
        BRA    loc_7CA8                 ; 7CA4 2002
loc_7CA6
        LDA    #$06                     ; 7CA6 8606
loc_7CA8
        STA    <tmp_50                  ; 7CA8 9750
        CLR    <tmp_52                  ; 7CAA 0f52
        LDU    #enemy_ix                ; 7CAC ce31b0
        LDY    #item_vel_y              ; 7CAF 108e3170
loc_7CB3
        LDA    <<-$0C,U                 ; 7CB3 a654
        SUBA   <<-$0C,Y                 ; 7CB5 a034
        ADDA   #$0B                     ; 7CB7 8b0b
        CMPA   #$16                     ; 7CB9 8116
        BCS    loc_7CBF                 ; 7CBB 2502
        BRA    loc_7CC9                 ; 7CBD 200a
loc_7CBF
        LDA    <<-$0A,U                 ; 7CBF a656
        SUBA   <<-$0A,Y                 ; 7CC1 a036
        ADDA   #$08                     ; 7CC3 8b08
        CMPA   #$10                     ; 7CC5 8110
        BCS    loc_7CD4                 ; 7CC7 250b
loc_7CC9
        LEAU   <$20,U                   ; 7CC9 33c820
        DEC    <tmp_50                  ; 7CCC 0a50
        BNE    loc_7CB3                 ; 7CCE 26e3
        CLR    <tmp_51                  ; 7CD0 0f51
        BRA    loc_7CFD                 ; 7CD2 2029
loc_7CD4
        LDA    <<-$10,U                 ; 7CD4 a650
        BEQ    loc_7CC9                 ; 7CD6 27f1
        LDA    <<-$0F,U                 ; 7CD8 a651
        CMPA   #$07                     ; 7CDA 8107
        BEQ    loc_7CC9                 ; 7CDC 27eb
        LDA    <<8,U                    ; 7CDE a648
        BITA   #$C0                     ; 7CE0 85c0
        BNE    loc_7CC9                 ; 7CE2 26e5
        LDB    flyby_active             ; 7CE4 f63134
        BEQ    loc_7CFB                 ; 7CE7 2712
        LEAU   ,U                       ; 7CE9 33c4
        CMPU   #$32F0                   ; 7CEB 118332f0
        LBEQ   flyby_collect            ; 7CEF 1027f9e1
        CMPU   #$3310                   ; 7CF3 11833310
        LBEQ   flyby_collect            ; 7CF7 1027f9d9
loc_7CFB
        BRA    loc_7D5E                 ; 7CFB 2061
loc_7CFD
        LDA    item_mode                ; 7CFD b63163  mode 3 has no second shot
        CMPA   #$03                     ; 7D00 8103
        BEQ    loc_7D38                 ; 7D02 2734
        LDA    <boss_round              ; 7D04 9698
        BNE    loc_7D0C                 ; 7D06 2604
        LDA    #$11                     ; 7D08 8611
        BRA    loc_7D0E                 ; 7D0A 2002
loc_7D0C
        LDA    #$06                     ; 7D0C 8606
loc_7D0E
        STA    <tmp_50                  ; 7D0E 9750
        CLR    <tmp_52                  ; 7D10 0f52
        LDU    #enemy_ix                ; 7D12 ce31b0
        LDY    #spr3180_ix              ; 7D15 108e3190
loc_7D19
        LDA    <<-$0C,U                 ; 7D19 a654
        SUBA   <<-$0C,Y                 ; 7D1B a034
        ADDA   #$0B                     ; 7D1D 8b0b
        CMPA   #$16                     ; 7D1F 8116
        BCS    loc_7D25                 ; 7D21 2502
        BRA    loc_7D2F                 ; 7D23 200a
loc_7D25
        LDA    <<-$0A,U                 ; 7D25 a656
        SUBA   <<-$0A,Y                 ; 7D27 a036
        ADDA   #$08                     ; 7D29 8b08
        CMPA   #$10                     ; 7D2B 8110
        BCS    loc_7D3D                 ; 7D2D 250e
loc_7D2F
        LEAU   <$20,U                   ; 7D2F 33c820
        DEC    <tmp_50                  ; 7D32 0a50
        BNE    loc_7D19                 ; 7D34 26e3
        CLR    <tmp_51                  ; 7D36 0f51
loc_7D38
        LDA    <boss_round              ; 7D38 9698
        BNE    boss_hit_test            ; 7D3A 2650
        RTS                             ; 7D3C 39
loc_7D3D
        LDA    <<-$10,U                 ; 7D3D a650
        BEQ    loc_7D2F                 ; 7D3F 27ee
        LDA    <<-$0F,U                 ; 7D41 a651
        CMPA   #$07                     ; 7D43 8107
        BEQ    loc_7D2F                 ; 7D45 27e8
        LDA    <<8,U                    ; 7D47 a648
        BITA   #$C0                     ; 7D49 85c0
        BNE    loc_7D2F                 ; 7D4B 26e2
        LDB    flyby_active             ; 7D4D f63134
        BEQ    loc_7D5C                 ; 7D50 270a
        LEAU   ,U                       ; 7D52 33c4
        CMPU   #$32F0                   ; 7D54 118332f0
        LBEQ   flyby_collect            ; 7D58 1027f978
loc_7D5C
        BRA    loc_7D68                 ; 7D5C 200a
loc_7D5E
        LDB    <<3,X                    ; 7D5E e603
        BEQ    loc_7D64                 ; 7D60 2702
        INC    <tmp_52                  ; 7D62 0c52
loc_7D64
        ORA    #$B0                     ; 7D64 8ab0
        BRA    loc_7D70                 ; 7D66 2008
loc_7D68
        LDB    <<3,X                    ; 7D68 e603
        BEQ    loc_7D6E                 ; 7D6A 2702
        INC    <tmp_52                  ; 7D6C 0c52
loc_7D6E
        ORA    #$90                     ; 7D6E 8a90
loc_7D70
        STA    <<8,U                    ; 7D70 a748
        LDB    <<3,X                    ; 7D72 e603
        BEQ    loc_7D78                 ; 7D74 2702
        INC    <tmp_52                  ; 7D76 0c52
loc_7D78
        LDA    item_mode                ; 7D78 b63163
        CMPA   #$02                     ; 7D7B 8102  shooting mode: the shot disappears on a hit (the orbiting item, mode 3, stays)
        BNE    loc_7D81                 ; 7D7D 2602
        CLR    <<-$10,Y                 ; 7D7F 6f30
loc_7D81
        PSHS   U                        ; 7D81 3440
        JSR    snd_sfx_0d               ; 7D83 bdaf11
        PULS   U                        ; 7D86 3540
        JSR    hit_score_popup          ; 7D88 bd7a80
        RTS                             ; 7D8B 39

* ---- boss_hit_test: test the current attack (attack_source) against the records from $3260
* (|dx| < 10, |dy| < 10).
boss_hit_test
        LDA    boss_state               ; 7D8C b632a1
        CMPA   #$06                     ; 7D8F 8106  boss already reacting / beaten
        BLS    loc_7D94                 ; 7D91 2301
loc_7D93
        RTS                             ; 7D93 39
loc_7D94
        LDA    attack_source            ; 7D94 b63155
        CMPA   #$01                     ; 7D97 8101
        BNE    loc_7DA4                 ; 7D99 2609
        STA    attack_source_count      ; 7D9B b73156
        LDY    #spr3140_ix              ; 7D9E 108e3150
        BRA    boss_test_source         ; 7DA2 2022
loc_7DA4
        CMPA   #$02                     ; 7DA4 8102
        BNE    loc_7DB3                 ; 7DA6 260b
        LDA    #$01                     ; 7DA8 8601
        STA    attack_source_count      ; 7DAA b73156
        LDY    #item_vel_y              ; 7DAD 108e3170
        BRA    boss_test_source         ; 7DB1 2013
loc_7DB3
        CMPA   #$03                     ; 7DB3 8103
        BNE    loc_7D93                 ; 7DB5 26dc
        LDA    #$02                     ; 7DB7 8602
        STA    attack_source_count      ; 7DB9 b73156
        LDY    #item_vel_y              ; 7DBC 108e3170
        BRA    boss_test_source         ; 7DC0 2004
loc_7DC2
        LDY    #spr3180_ix              ; 7DC2 108e3190
boss_test_source
        LDA    #$0B                     ; 7DC6 860b
        STA    <tmp_50                  ; 7DC8 9750
        CLR    <tmp_52                  ; 7DCA 0f52
        LDU    #boss_body_ix            ; 7DCC ce3270
loc_7DCF
        LDA    <<-$0C,U                 ; 7DCF a654
        SUBA   <<-$0C,Y                 ; 7DD1 a034
        ADDA   #$0A                     ; 7DD3 8b0a
        CMPA   #$14                     ; 7DD5 8114
        BCS    loc_7DDB                 ; 7DD7 2502
        BRA    loc_7DE5                 ; 7DD9 200a
loc_7DDB
        LDA    <<-$0A,U                 ; 7DDB a656
        SUBA   <<-$0A,Y                 ; 7DDD a036
        ADDA   #$0A                     ; 7DDF 8b0a
        CMPA   #$14                     ; 7DE1 8114
        BCS    loc_7DF4                 ; 7DE3 250f
loc_7DE5
        LEAU   <$20,U                   ; 7DE5 33c820
        DEC    <tmp_50                  ; 7DE8 0a50
        BNE    loc_7DCF                 ; 7DEA 26e3
        DEC    attack_source_count      ; 7DEC 7a3156
        BNE    loc_7DC2                 ; 7DEF 26d1
        CLR    <tmp_51                  ; 7DF1 0f51
        RTS                             ; 7DF3 39
loc_7DF4
        LDA    <<-$10,U                 ; 7DF4 a650
        BEQ    loc_7DE5                 ; 7DF6 27ed
        LDA    <tmp_50                  ; 7DF8 9650
        CMPA   #$06                     ; 7DFA 8106  first five records are the boss itself
        BLS    boss_part_hit            ; 7DFC 237b
        CLRA                            ; 7DFE 4f
        STA    boss_substate            ; 7DFF b732a3
        STA    boss_cooldown            ; 7E02 b732ab
        STA    boss_body_state          ; 7E05 b73261
        STA    boss_body_dir            ; 7E08 b7326d
        PSHS   U,X                      ; 7E0B 3450
        LDX    #boss_body_ix            ; 7E0D 8e3270
        JSR    set_anim_from_state      ; 7E10 bd660f
        JSR    set_velocity_for_dir     ; 7E13 bd984f
        CLR    <$70,X                   ; 7E16 6f8870
        CLR    >$90,X                   ; 7E19 6f890090
        CLR    >$D0,X                   ; 7E1D 6f8900d0
        PULS   X,U                      ; 7E21 3550
        PSHS   U                        ; 7E23 3440
        JSR    snd_sfx_12               ; 7E25 bdaec9
        PULS   U                        ; 7E28 3540
        INC    boss_hit_count           ; 7E2A 7c32b4  count boss hits
        LDA    boss_hit_count           ; 7E2D b632b4
        CMPA   #$05                     ; 7E30 8105  fifth hit defeats the boss
        BCS    loc_7E4D                 ; 7E32 2519
        PSHS   U                        ; 7E34 3440
        JSR    snd_sfx_07               ; 7E36 bdaecf
        PULS   U                        ; 7E39 3540
        LDA    #$02                     ; 7E3B 8602
        STA    <boss_round              ; 7E3D 9798  boss_round = defeated
        PSHS   X                        ; 7E3F 3410
        LDX    #boss_ctl_ix             ; 7E41 8e32b0
        JSR    boss_pose_stand          ; 7E44 bda243
        PULS   X                        ; 7E47 3510
        LDA    #$08                     ; 7E49 8608
        BRA    loc_7E4F                 ; 7E4B 2002
loc_7E4D
        LDA    #$07                     ; 7E4D 8607
loc_7E4F
        STA    boss_state               ; 7E4F b732a1
        LDA    #$01                     ; 7E52 8601
        STA    hit_test_mode            ; 7E54 b73161
        LDA    attack_source            ; 7E57 b63155
        CMPA   #$01                     ; 7E5A 8101
        BNE    loc_7E6A                 ; 7E5C 260c
        LDA    pl_limb_x                ; 7E5E b63144
        ADDA   #$08                     ; 7E61 8b08
        LDB    pl_limb_y                ; 7E63 f63146
        ADDB   #$10                     ; 7E66 cb10
        BRA    loc_7E72                 ; 7E68 2008
loc_7E6A
        LDA    <<-$0C,U                 ; 7E6A a654
        ADDA   #$08                     ; 7E6C 8b08
        LDB    <<-$0A,U                 ; 7E6E e656
        ADDB   #$10                     ; 7E70 cb10
loc_7E72
        TFR    D,U                      ; 7E72 1f03
        LDA    #$06                     ; 7E74 8606  boss hit score index 6
        JMP    award_points_at          ; 7E76 7e7aa1

* Hit on one of the other records in the boss scan: flag it ($C0) and score index 4.
boss_part_hit
        LDA    <<8,U                    ; 7E79 a648
        BITA   #$C0                     ; 7E7B 85c0
        LBNE   loc_7DE5                 ; 7E7D 1026ff64
        ORA    #$C0                     ; 7E81 8ac0
        STA    <<8,U                    ; 7E83 a748
        LDA    #$01                     ; 7E85 8601
        STA    hit_test_mode            ; 7E87 b73161
        PSHS   U,Y                      ; 7E8A 3460
        JSR    snd_sfx_0d               ; 7E8C bdaf11
        PULS   Y,U                      ; 7E8F 3560
        LDA    <<-$0C,U                 ; 7E91 a654
        LDB    <<-$0A,U                 ; 7E93 e656
        ADDB   #$10                     ; 7E95 cb10
        TFR    D,U                      ; 7E97 1f03
        LDA    #$04                     ; 7E99 8604
        JMP    award_points_at          ; 7E9B 7e7aa1
player_step
        JSR    player_control           ; 7E9E bd7ea4
        JMP    item_blink               ; 7EA1 7e879b

* ---- player_control: orbit item (mode 3), fired shots (mode 2), then read the newly pressed
* controls and dispatch the action state (pl_action via player_state_tbl).
player_control
        LDA    item_type                ; 7EA4 b63175
        CMPA   #$03                     ; 7EA7 8103
        LBNE   shots_update             ; 7EA9 10260037
        LDA    item_phase               ; 7EAD b6310f
        BNE    shots_update             ; 7EB0 2632
        LDA    item_mode                ; 7EB2 b63163
        CMPA   #$03                     ; 7EB5 8103
        BNE    shots_update             ; 7EB7 262b
        LDA    orbit_started            ; 7EB9 b6316f  start the orbit once
        BNE    loc_7ED6                 ; 7EBC 2618
        CLRA                            ; 7EBE 4f
        STA    orbit_angle              ; 7EBF b7317c
        STA    orbit_quadrant           ; 7EC2 b7317d
        LDA    #$14                     ; 7EC5 8614
        STA    orbit_radius             ; 7EC7 b7317e
        STA    orbit_started            ; 7ECA b7316f
        STA    item_on                  ; 7ECD b73160
        LDD    #$0580                   ; 7ED0 cc0580
        STD    item_code                ; 7ED3 fd3168
loc_7ED6
        LDX    #item_vel_y              ; 7ED6 8e3170
        JSR    update_orbit_object      ; 7ED9 bd9c26  orbit motion around the player
        LDA    #$02                     ; 7EDC 8602
        STA    attack_source            ; 7EDE b73155
        JSR    shot_test_enemies        ; 7EE1 bd7c9e
shots_update
        LDA    shot_fire_req            ; 7EE4 b63154
        LBEQ   player_input             ; 7EE7 10270088
        LDA    item_phase               ; 7EEB b6310f
        LBNE   player_input             ; 7EEE 10260081
        LDA    item_mode                ; 7EF2 b63163
        CMPA   #$02                     ; 7EF5 8102
        LBNE   player_input             ; 7EF7 10260078
        LDB    #$02                     ; 7EFB c602  two shots: record $3160 goes left, $3180 goes right
        STB    shot_loop_count          ; 7EFD f73152
        LDU    #item_on                 ; 7F00 ce3160
loc_7F03
        LDA    ,U                       ; 7F03 a6c4
        BNE    loc_7F21                 ; 7F05 261a
        LDA    pl_kick_req              ; 7F07 b63115
        BEQ    loc_7F68                 ; 7F0A 275c
        LDA    pl_x                     ; 7F0C b63104
        LDB    pl_y                     ; 7F0F f63106
        STA    <<4,U                    ; 7F12 a744
        ADDB   #$0A                     ; 7F14 cb0a
        STB    <<6,U                    ; 7F16 e746
        STB    ,U                       ; 7F18 e7c4
        PSHS   U                        ; 7F1A 3440
        JSR    snd_sfx_0f               ; 7F1C bdaf3b  shot sound
        PULS   U                        ; 7F1F 3540
loc_7F21
        LDA    shot_loop_count          ; 7F21 b63152
        CMPA   #$01                     ; 7F24 8101
        BNE    loc_7F49                 ; 7F26 2621
        LDD    #$2680                   ; 7F28 cc2680
        STD    <<8,U                    ; 7F2B ed48
        LDA    <<4,U                    ; 7F2D a644
        ADDA   #$04                     ; 7F2F 8b04
        STA    <<4,U                    ; 7F31 a744
        PSHS   U                        ; 7F33 3440
        LDA    #$03                     ; 7F35 8603
        STA    attack_source            ; 7F37 b73155
        JSR    shot_test_enemies        ; 7F3A bd7c9e
        PULS   U                        ; 7F3D 3540
        LDA    <<4,U                    ; 7F3F a644
        CMPA   #$E8                     ; 7F41 81e8
        BCS    loc_7F68                 ; 7F43 2523
        CLR    ,U                       ; 7F45 6fc4
        BRA    loc_7F68                 ; 7F47 201f
loc_7F49
        LDD    #$2600                   ; 7F49 cc2600
        STD    <<8,U                    ; 7F4C ed48
        LDA    <<4,U                    ; 7F4E a644
        SUBA   #$04                     ; 7F50 8004
        STA    <<4,U                    ; 7F52 a744
        PSHS   U                        ; 7F54 3440
        LDA    #$03                     ; 7F56 8603
        STA    attack_source            ; 7F58 b73155
        JSR    shot_test_enemies        ; 7F5B bd7c9e
        PULS   U                        ; 7F5E 3540
        LDA    <<4,U                    ; 7F60 a644
        CMPA   #$10                     ; 7F62 8110  left edge
        BHI    loc_7F68                 ; 7F64 2202
        CLR    ,U                       ; 7F66 6fc4
loc_7F68
        LEAU   <$20,U                   ; 7F68 33c820
        DEC    shot_loop_count          ; 7F6B 7a3152
        BNE    loc_7F03                 ; 7F6E 2693
        CLR    pl_kick_req              ; 7F70 7f3115
player_input
        LDX    #pl_dead                 ; 7F73 8e3110
        LDD    <<-$0A,X                 ; 7F76 ec16
        ADDA   #$10                     ; 7F78 8b10
        STD    pl_upper_y               ; 7F7A fd3126
        STA    pl_upper_on              ; 7F7D b73120
        LDA    <<$0A,X                  ; 7F80 a60a
        BNE    loc_7F96                 ; 7F82 2612
        LDA    <<3,X                    ; 7F84 a603
        BNE    loc_7F96                 ; 7F86 260e
        LDD    #$0300                   ; 7F88 cc0300
        STD    <<$0C,X                  ; 7F8B ed0c
        LDD    #$0580                   ; 7F8D cc0580
        STD    <<$0E,X                  ; 7F90 ed0e
        LDA    <<-$0A,X                 ; 7F92 a616
        STA    <<$0B,X                  ; 7F94 a70b
loc_7F96
        LDB    #$01                     ; 7F96 c601
        LDA    <ctrl_play_old           ; 7F98 9639
        COMA                            ; 7F9A 43  newly pressed = current AND NOT previous
        ANDA   <ctrl_play               ; 7F9B 9438
        BITA   #$01                     ; 7F9D 8501
        BEQ    loc_7FA3                 ; 7F9F 2702
        STB    <<6,X                    ; 7FA1 e706
loc_7FA3
        BITA   #$02                     ; 7FA3 8502
        BEQ    loc_7FA9                 ; 7FA5 2702
        STB    <<6,X                    ; 7FA7 e706
loc_7FA9
        BITA   #$04                     ; 7FA9 8504
        BEQ    loc_7FB1                 ; 7FAB 2704
        LDB    #$0A                     ; 7FAD c60a
        STB    <<6,X                    ; 7FAF e706
loc_7FB1
        BITA   #$08                     ; 7FB1 8508
        BEQ    loc_7FB9                 ; 7FB3 2704
        LDB    #$14                     ; 7FB5 c614
        STB    <<6,X                    ; 7FB7 e706
loc_7FB9
        BITA   #$20                     ; 7FB9 8520
        BEQ    loc_7FC1                 ; 7FBB 2704  button 2 = jump
        LDB    #$01                     ; 7FBD c601
        STB    <<4,X                    ; 7FBF e704
loc_7FC1
        BITA   #$10                     ; 7FC1 8510
        BEQ    loc_7FC7                 ; 7FC3 2702  button 1 = kick
        STB    <<5,X                    ; 7FC5 e705
loc_7FC7
        LDU    #player_state_tbl        ; 7FC7 cec1b7
        LDA    <<$0A,X                  ; 7FCA a60a
        LSLA                            ; 7FCC 48
        JMP    [A,U]                    ; 7FCD 6ed6

* ---- action 0: standing / walking on a floor.
act_idle_walk
        LDA    <ctrl_play               ; 7FCF 9638
        BITA   #$04                     ; 7FD1 8504  up
        BNE    try_floor_up             ; 7FD3 262b
        BITA   #$08                     ; 7FD5 8508  down
        BNE    try_floor_down           ; 7FD7 262f
        LDA    <ctrl_play               ; 7FD9 9638
        BITA   #$01                     ; 7FDB 8501
        LBNE   act_walk_left            ; 7FDD 10260207
        BITA   #$02                     ; 7FE1 8502  right
        LBNE   act_walk_right           ; 7FE3 102601dd
        LDA    <<4,X                    ; 7FE7 a604
        LBNE   act_jump                 ; 7FE9 1026026e
        LDA    <<5,X                    ; 7FED a605
        LBNE   act_kick                 ; 7FEF 102603f4
        LDA    <<-$0C,X                 ; 7FF3 a614
        STA    pl_upper_x               ; 7FF5 b73124
        LDA    <<-$0A,X                 ; 7FF8 a616
        ADDA   #$10                     ; 7FFA 8b10
        STA    pl_upper_y               ; 7FFC b73126
        RTS                             ; 7FFF 39
try_floor_up
        LDB    <<$0B,X                  ; 8000 e60b
        CMPB   #$A0                     ; 8002 c1a0  no floor above the top one
        BNE    act_floor_up             ; 8004 261e
        BRA    loc_801F                 ; 8006 2017
try_floor_down
        LDB    <<$0B,X                  ; 8008 e60b
        CMPB   #$20                     ; 800A c120  no floor below the bottom one
        LBNE   act_floor_down           ; 800C 102600be
        CLR    <<$0A,X                  ; 8010 6f0a
        LDA    <<4,X                    ; 8012 a604
        LBNE   act_jump                 ; 8014 10260243
        LDA    <<5,X                    ; 8018 a605
        LBNE   act_kick                 ; 801A 102603c9
        RTS                             ; 801E 39
loc_801F
        CLR    <<$0A,X                  ; 801F 6f0a
        JMP    act_jump                 ; 8021 7e825b

* ---- action 1: jump up to the floor above (velocity 5.5, gravity $38).
act_floor_up
        LDA    <<$0A,X                  ; 8024 a60a
        BNE    floor_up_move            ; 8026 261c
        LDD    #$0B03                   ; 8028 cc0b03
        STA    <<-8,X                   ; 802B a718
        STB    pl_upper_code            ; 802D f73128
        STB    pl_upper_on              ; 8030 f73120
        LDA    #$0C                     ; 8033 860c
        STA    pl_limb_on               ; 8035 b73140
        STA    pl_limb_code             ; 8038 b73148
        LDA    <<-$0C,X                 ; 803B a614
        STA    pl_upper_x               ; 803D b73124
        LDA    #$01                     ; 8040 8601
        STA    <<$0A,X                  ; 8042 a70a
floor_up_move
        LDA    #$01                     ; 8044 8601
        STA    <<3,X                    ; 8046 a703
        LDD    <<-$0A,X                 ; 8048 ec16
        ADDD   <<$0E,X                  ; 804A e30e
        CMPA   #$F0                     ; 804C 81f0
        BHI    loc_805A                 ; 804E 220a
        STD    <<-$0A,X                 ; 8050 ed16
        STD    pl_limb_y                ; 8052 fd3146
        ADDA   #$10                     ; 8055 8b10
        STD    pl_upper_y               ; 8057 fd3126
loc_805A
        LDD    <<$0E,X                  ; 805A ec0e
        SUBD   #$0038                   ; 805C 830038
        STD    <<$0E,X                  ; 805F ed0e
        LDA    <<-$0C,X                 ; 8061 a614
        LDB    <<-3,X                   ; 8063 e61d
        BNE    loc_8078                 ; 8065 2611
        ADDA   #$10                     ; 8067 8b10
        STA    pl_limb_x                ; 8069 b73144
        LDA    #$80                     ; 806C 8680
        STA    <<-7,X                   ; 806E a719
        STA    pl_upper_attr            ; 8070 b73129
        STA    pl_limb_attr             ; 8073 b73149
        BRA    loc_8087                 ; 8076 200f
loc_8078
        SUBA   #$10                     ; 8078 8010
        STA    pl_limb_x                ; 807A b73144
        LDA    #$00                     ; 807D 8600
        STA    <<-7,X                   ; 807F a719
        STA    pl_upper_attr            ; 8081 b73129
        STA    pl_limb_attr             ; 8084 b73149
loc_8087
        LDA    <<$0E,X                  ; 8087 a60e
        LBPL   loc_80C7                 ; 8089 102a003a
        JSR    find_floor_for_object    ; 808D bdafd7  look for a floor under the player while descending
        LBCC   loc_80C7                 ; 8090 10240033
        CLRB                            ; 8094 5f
        STB    <<4,X                    ; 8095 e704
        STB    <<3,X                    ; 8097 e703
        LDB    <<2,X                    ; 8099 e602  kick pressed and not yet used: continue it on the ground
        BNE    loc_80A7                 ; 809B 260a
        LDB    <<5,X                    ; 809D e605
        BEQ    loc_80A7                 ; 809F 2706
        LDB    #$02                     ; 80A1 c602
        STB    <<5,X                    ; 80A3 e705
        BRA    loc_80AE                 ; 80A5 2007
loc_80A7
        CLRB                            ; 80A7 5f
        STB    <<$0A,X                  ; 80A8 e70a
        STB    <<2,X                    ; 80AA e702
        STB    <<5,X                    ; 80AC e705
loc_80AE
        STA    <<-$0A,X                 ; 80AE a716
        ADDA   #$10                     ; 80B0 8b10
        STA    pl_upper_y               ; 80B2 b73126
        LDD    #$0F07                   ; 80B5 cc0f07
        STA    <<-8,X                   ; 80B8 a718
        STB    pl_upper_code            ; 80BA f73128
        CLRA                            ; 80BD 4f
        STA    pl_limb_on               ; 80BE b73140
        STA    pl_limb_x                ; 80C1 b73144
        STA    pl_limb_y                ; 80C4 b73146
loc_80C7
        LDA    <<5,X                    ; 80C7 a605
        LBNE   jump_kick                ; 80C9 10260255
        RTS                             ; 80CD 39

* ---- action 2: hop and drop to the floor below (velocity 1.0, gravity $30).
act_floor_down
        LDA    <<3,X                    ; 80CE a603
        BNE    floor_down_move          ; 80D0 261e
        LDA    #$02                     ; 80D2 8602
        STA    <<$0A,X                  ; 80D4 a70a
        LDD    #$0100                   ; 80D6 cc0100
        STD    <<$0C,X                  ; 80D9 ed0c
        LDD    #$0B03                   ; 80DB cc0b03
        STA    <<-8,X                   ; 80DE a718
        STB    pl_upper_code            ; 80E0 f73128
        LDA    #$0C                     ; 80E3 860c
        STA    pl_limb_on               ; 80E5 b73140
        STA    pl_limb_code             ; 80E8 b73148
        LDA    <<-$0C,X                 ; 80EB a614
        STA    pl_upper_x               ; 80ED b73124
floor_down_move
        LDA    #$01                     ; 80F0 8601
        STA    <<3,X                    ; 80F2 a703
        LDD    <<-$0A,X                 ; 80F4 ec16
        ADDD   <<$0C,X                  ; 80F6 e30c
        STD    <<-$0A,X                 ; 80F8 ed16
        STD    pl_limb_y                ; 80FA fd3146
        ADDA   #$10                     ; 80FD 8b10
        STD    pl_upper_y               ; 80FF fd3126
        STA    pl_upper_on              ; 8102 b73120
        LDD    <<$0C,X                  ; 8105 ec0c
        SUBD   #$0030                   ; 8107 830030
        STD    <<$0C,X                  ; 810A ed0c
        LDA    <<-$0C,X                 ; 810C a614
        LDB    <<-3,X                   ; 810E e61d
        BNE    loc_8124                 ; 8110 2612
        ADDA   #$10                     ; 8112 8b10
        STA    pl_limb_x                ; 8114 b73144
        LDA    #$80                     ; 8117 8680
        STA    <<-7,X                   ; 8119 a719
        STA    pl_upper_attr            ; 811B b73129
        STA    pl_limb_attr             ; 811E b73149
        LBRA   loc_8133                 ; 8121 16000f
loc_8124
        SUBA   #$10                     ; 8124 8010
        STA    pl_limb_x                ; 8126 b73144
        LDA    #$00                     ; 8129 8600
        STA    <<-7,X                   ; 812B a719
        STA    pl_upper_attr            ; 812D b73129
        STA    pl_limb_attr             ; 8130 b73149
loc_8133
        LDA    <<$0C,X                  ; 8133 a60c
        BMI    loc_8171                 ; 8135 2b3a
        LDA    <<$0B,X                  ; 8137 a60b  still near the starting floor
        SUBA   #$08                     ; 8139 8008
        CMPA   <<-$0A,X                 ; 813B a116
        LBHI   loc_8171                 ; 813D 10220030
        LDA    <ctrl_play               ; 8141 9638
        BITA   #$08                     ; 8143 8508  releasing down early cancels the drop
        LBNE   loc_81C3                 ; 8145 1026007a
        LDA    <<$0B,X                  ; 8149 a60b
        STA    <<-$0A,X                 ; 814B a716
        ADDA   #$10                     ; 814D 8b10
        STA    pl_upper_y               ; 814F b73126
        LDD    #$0F07                   ; 8152 cc0f07
        STA    <<-8,X                   ; 8155 a718
        STB    pl_upper_code            ; 8157 f73128
        CLRA                            ; 815A 4f
        STA    pl_limb_on               ; 815B b73140
        STA    pl_limb_x                ; 815E b73144
        STA    pl_limb_y                ; 8161 b73146
        CLRB                            ; 8164 5f
        STB    <<4,X                    ; 8165 e704
        STB    <<3,X                    ; 8167 e703
        CLRB                            ; 8169 5f
        STB    <<$0A,X                  ; 816A e70a
        STB    <<2,X                    ; 816C e702
        STB    <<5,X                    ; 816E e705
        RTS                             ; 8170 39
loc_8171
        LDA    <<8,X                    ; 8171 a608
        BNE    loc_8175                 ; 8173 2600  branch to the next instruction (no effect)
loc_8175
        LDA    <<$0B,X                  ; 8175 a60b
        STA    <<8,X                    ; 8177 a708
        SUBA   #$0D                     ; 8179 800d
        CMPA   <<-$0A,X                 ; 817B a116
        LBCS   loc_81BD                 ; 817D 1025003c
        JSR    find_floor_for_object    ; 8181 bdafd7
        LBCC   loc_81BD                 ; 8184 10240035
        CLRB                            ; 8188 5f
        STB    <<4,X                    ; 8189 e704
        STB    <<3,X                    ; 818B e703
        LDB    <<2,X                    ; 818D e602
        BNE    loc_819B                 ; 818F 260a
        LDB    <<5,X                    ; 8191 e605
        BEQ    loc_819B                 ; 8193 2706
        LDB    #$02                     ; 8195 c602
        STB    <<5,X                    ; 8197 e705
        BRA    loc_81A4                 ; 8199 2009
loc_819B
        CLRB                            ; 819B 5f
        STB    <<$0A,X                  ; 819C e70a
        STB    <<2,X                    ; 819E e702
        STB    <<5,X                    ; 81A0 e705
        STB    <<8,X                    ; 81A2 e708
loc_81A4
        STA    <<-$0A,X                 ; 81A4 a716
        ADDA   #$10                     ; 81A6 8b10
        STA    pl_upper_y               ; 81A8 b73126
        LDD    #$0F07                   ; 81AB cc0f07
        STA    <<-8,X                   ; 81AE a718
        STB    pl_upper_code            ; 81B0 f73128
        CLRB                            ; 81B3 5f
        STB    pl_limb_on               ; 81B4 f73140
        STB    pl_limb_x                ; 81B7 f73144
        STB    pl_limb_y                ; 81BA f73146
loc_81BD
        LDA    <<5,X                    ; 81BD a605
        LBNE   jump_kick                ; 81BF 1026015f
loc_81C3
        RTS                             ; 81C3 39

* ---- action 4: move right 1.5 pixels per frame (also steers a jump).
act_walk_right
        LDA    <<$0A,X                  ; 81C4 a60a
        BNE    walk_right_move          ; 81C6 2607
        LDA    #$04                     ; 81C8 8604
        STA    <<$0A,X                  ; 81CA a70a
        STA    pl_upper_on              ; 81CC b73120
walk_right_move
        CLR    <<-3,X                   ; 81CF 6f1d
        LDD    <<-$0C,X                 ; 81D1 ec14
        STA    <camera_target_x         ; 81D3 97d2
        CMPA   #$E7                     ; 81D5 81e7  right limit
        BHI    walk_floor_check         ; 81D7 224b
        ADDD   #$0180                   ; 81D9 c30180
        STD    <<-$0C,X                 ; 81DC ed14
        STD    pl_upper_x               ; 81DE fd3124
        ADDA   #$10                     ; 81E1 8b10
        STD    pl_limb_x                ; 81E3 fd3144
        BRA    walk_anim                ; 81E6 2024

* ---- action 5: move left 1.5 pixels per frame (also steers a jump).
act_walk_left
        LDA    <<$0A,X                  ; 81E8 a60a
        BNE    walk_left_move           ; 81EA 2607
        LDA    #$05                     ; 81EC 8605
        STA    <<$0A,X                  ; 81EE a70a
        STA    pl_upper_on              ; 81F0 b73120
walk_left_move
        LDA    #$02                     ; 81F3 8602
        STA    <<-3,X                   ; 81F5 a71d
        LDD    <<-$0C,X                 ; 81F7 ec14
        STA    <camera_target_x         ; 81F9 97d2
        CMPA   #$18                     ; 81FB 8118  left limit
        BCS    walk_floor_check         ; 81FD 2525
        SUBD   #$0180                   ; 81FF 830180
        STD    <<-$0C,X                 ; 8202 ed14
        STD    pl_upper_x               ; 8204 fd3124
        SUBA   #$10                     ; 8207 8010
        STD    pl_limb_x                ; 8209 fd3144
walk_anim
        LDA    <<3,X                    ; 820C a603
        BNE    walk_floor_check         ; 820E 2614
        LDA    <<6,X                    ; 8210 a606
        BEQ    walk_floor_check         ; 8212 2710
        LDU    #player_anim_tbl         ; 8214 cec1e3
        LDB    <<-3,X                   ; 8217 e61d
        BNE    loc_821F                 ; 8219 2604
        LDB    #$0B                     ; 821B c60b
        BRA    loc_8221                 ; 821D 2002
loc_821F
        LDB    #$0C                     ; 821F c60c
loc_8221
        JSR    start_anim_2sprite       ; 8221 bd6623
walk_floor_check
        LDA    <<3,X                    ; 8224 a603
        BNE    loc_8235                 ; 8226 260d
        JSR    find_floor_for_object    ; 8228 bdafd7  walked off a floor edge: tumble
        BCS    loc_8235                 ; 822B 2508
        CLRB                            ; 822D 5f
        STB    <<$0A,X                  ; 822E e70a
        STB    <<6,X                    ; 8230 e706
        JMP    act_tumble               ; 8232 7e84d4
loc_8235
        LDA    <<4,X                    ; 8235 a604
        BNE    walk_end                 ; 8237 260a
        LDA    <<5,X                    ; 8239 a605
        BNE    walk_end                 ; 823B 2606
        JSR    step_anim_2sprite        ; 823D bd662a
        CLR    pl_limb_on               ; 8240 7f3140
walk_end
        LDA    <<4,X                    ; 8243 a604
        BNE    jump_move                ; 8245 2639
        LDA    <<5,X                    ; 8247 a605
        CMPA   #$02                     ; 8249 8102
        BEQ    jump_move                ; 824B 2733
        CLRB                            ; 824D 5f
        STB    <<$0A,X                  ; 824E e70a
        STB    <<3,X                    ; 8250 e703
        STB    <<6,X                    ; 8252 e706
        LDA    <<5,X                    ; 8254 a605
        LBNE   act_kick                 ; 8256 1026018d
        RTS                             ; 825A 39

* ---- action 3/7: jump (velocity 3.0, gravity $28), steerable with left/right.
act_jump
        LDA    <<$0A,X                  ; 825B a60a
        BNE    loc_8264                 ; 825D 2605
        LDA    <<-$0C,X                 ; 825F a614
        STA    pl_upper_x               ; 8261 b73124
loc_8264
        LDA    <<$0A,X                  ; 8264 a60a
        CMPA   #$03                     ; 8266 8103
        BEQ    jump_move                ; 8268 2716
        LDA    <<$0A,X                  ; 826A a60a
        CMPA   #$04                     ; 826C 8104
        LBEQ   walk_right_move          ; 826E 1027ff5d
        CMPA   #$05                     ; 8272 8105
        LBEQ   walk_left_move           ; 8274 1027ff7b
        CMPA   #$07                     ; 8278 8107
        BEQ    jump_move                ; 827A 2704
        LDA    #$03                     ; 827C 8603
        STA    <<$0A,X                  ; 827E a70a
jump_move
        LDA    <<3,X                    ; 8280 a603
        BNE    jump_integrate           ; 8282 263d
        LDD    #$0B03                   ; 8284 cc0b03
        STA    <<-8,X                   ; 8287 a718
        STB    pl_upper_code            ; 8289 f73128
        STB    pl_upper_on              ; 828C f73120
        LDA    #$0C                     ; 828F 860c
        STA    pl_limb_code             ; 8291 b73148
        STA    pl_limb_on               ; 8294 b73140
        LDA    <<-3,X                   ; 8297 a61d
        BNE    loc_82AF                 ; 8299 2614
        LDA    #$80                     ; 829B 8680
        STA    pl_limb_attr             ; 829D b73149
        STA    pl_body_attr             ; 82A0 b73109
        STA    pl_upper_attr            ; 82A3 b73129
        LDA    <<-$0C,X                 ; 82A6 a614
        ADDA   #$10                     ; 82A8 8b10
        STA    pl_limb_x                ; 82AA b73144
        BRA    jump_integrate           ; 82AD 2012
loc_82AF
        LDA    #$00                     ; 82AF 8600
        STA    pl_limb_attr             ; 82B1 b73149
        STA    pl_body_attr             ; 82B4 b73109
        STA    pl_upper_attr            ; 82B7 b73129
        LDA    <<-$0C,X                 ; 82BA a614
        SUBA   #$10                     ; 82BC 8010
        STA    pl_limb_x                ; 82BE b73144
jump_integrate
        LDA    #$01                     ; 82C1 8601
        STA    <<3,X                    ; 82C3 a703
        LDD    <<-$0A,X                 ; 82C5 ec16
        ADDD   <<$0C,X                  ; 82C7 e30c
        CMPA   #$F0                     ; 82C9 81f0
        BHI    loc_82D7                 ; 82CB 220a
        STD    <<-$0A,X                 ; 82CD ed16
        STD    pl_limb_y                ; 82CF fd3146
        ADDA   #$10                     ; 82D2 8b10
        STD    pl_upper_y               ; 82D4 fd3126
loc_82D7
        LDD    <<$0C,X                  ; 82D7 ec0c
        SUBD   #$0028                   ; 82D9 830028
        STD    <<$0C,X                  ; 82DC ed0c
        LDA    <<$0C,X                  ; 82DE a60c
        BPL    jump_kick_check          ; 82E0 2a3b
        JSR    find_floor_for_object    ; 82E2 bdafd7  landing test
        BCC    jump_kick_check          ; 82E5 2436
        CLRB                            ; 82E7 5f
        STB    <<3,X                    ; 82E8 e703
        STB    <<4,X                    ; 82EA e704
        LDB    <<2,X                    ; 82EC e602
        BNE    loc_82FA                 ; 82EE 260a
        LDB    <<5,X                    ; 82F0 e605
        BEQ    loc_82FA                 ; 82F2 2706
        LDB    #$02                     ; 82F4 c602
        STB    <<5,X                    ; 82F6 e705
        BRA    loc_8309                 ; 82F8 200f
loc_82FA
        CLRB                            ; 82FA 5f
        STB    <<$0A,X                  ; 82FB e70a
        STB    <<2,X                    ; 82FD e702
        STB    <<5,X                    ; 82FF e705
        STB    <<8,X                    ; 8301 e708
        STB    pl_limb_on               ; 8303 f73140
        STB    pl_limb_y                ; 8306 f73146
loc_8309
        STA    <<-$0A,X                 ; 8309 a716
        ADDA   #$08                     ; 830B 8b08
        STA    pl_limb_y                ; 830D b73146
        ADDA   #$08                     ; 8310 8b08
        STA    pl_upper_y               ; 8312 b73126
        LDD    #$0F07                   ; 8315 cc0f07
        STA    <<-8,X                   ; 8318 a718
        STB    pl_upper_code            ; 831A f73128
jump_kick_check
        LDA    <<5,X                    ; 831D a605
        BNE    jump_kick                ; 831F 2601
        RTS                             ; 8321 39

* ---- kick while airborne: timer $13; foot extends at $10..4 and is hit-tested; one per jump.
jump_kick
        LDA    <<9,X                    ; 8322 a609
        BNE    loc_832F                 ; 8324 2609
        LDA    item_mode                ; 8326 b63163
        CMPA   #$02                     ; 8329 8102
        LBEQ   act_kick                 ; 832B 102700b8  shooting item: use the normal kick (fires)
loc_832F
        LDA    <<-$0C,X                 ; 832F a614
        STA    pl_upper_x               ; 8331 b73124
        LDA    <<2,X                    ; 8334 a602
        LBNE   loc_83E6                 ; 8336 102600ac
        LDA    <<9,X                    ; 833A a609
        BNE    loc_8352                 ; 833C 2614
        LDA    #$13                     ; 833E 8613
        STA    <<9,X                    ; 8340 a709
        LDD    #$0B03                   ; 8342 cc0b03
        STA    <<-8,X                   ; 8345 a718
        STB    pl_upper_code            ; 8347 f73128
        LDA    #$0C                     ; 834A 860c
        STA    pl_limb_code             ; 834C b73148
        JSR    snd_sfx_08               ; 834F bdaf23
loc_8352
        DEC    <<9,X                    ; 8352 6a09
        LDA    <<9,X                    ; 8354 a609
        CMPA   #$10                     ; 8356 8110
        BLS    loc_835D                 ; 8358 2303
        JMP    loc_83E6                 ; 835A 7e83e6
loc_835D
        LDA    <<9,X                    ; 835D a609
        CMPA   #$03                     ; 835F 8103
        BLS    jump_kick_retract        ; 8361 233d
        LDD    #$1A11                   ; 8363 cc1a11  extended pose
        STA    <<-8,X                   ; 8366 a718
        STB    pl_upper_code            ; 8368 f73128
        LDA    #$12                     ; 836B 8612
        STA    pl_limb_on               ; 836D b73140
        STA    pl_limb_code             ; 8370 b73148
        LDA    <<-$0A,X                 ; 8373 a616
        ADDA   #$08                     ; 8375 8b08
        STA    pl_limb_y                ; 8377 b73146
        LDA    <<-$0C,X                 ; 837A a614
        LDB    <<-3,X                   ; 837C e61d
        BNE    loc_838C                 ; 837E 260c
        ADDA   #$10                     ; 8380 8b10
        STA    pl_limb_x                ; 8382 b73144
        LDA    #$80                     ; 8385 8680
        STA    pl_limb_attr             ; 8387 b73149
        BRA    loc_8396                 ; 838A 200a
loc_838C
        SUBA   #$10                     ; 838C 8010
        STA    pl_limb_x                ; 838E b73144
        LDA    #$00                     ; 8391 8600
        STA    pl_limb_attr             ; 8393 b73149
loc_8396
        LDA    #$01                     ; 8396 8601
        STA    attack_source            ; 8398 b73155
        JSR    attack_test_foot         ; 839B bd7910
        BRA    loc_83E6                 ; 839E 2046
jump_kick_retract
        LDA    <<-8,X                   ; 83A0 a618
        CMPA   #$0B                     ; 83A2 810b
        BEQ    loc_83B3                 ; 83A4 270d
        LDD    #$0B03                   ; 83A6 cc0b03
        STA    <<-8,X                   ; 83A9 a718
        STB    pl_upper_code            ; 83AB f73128
        LDA    #$0C                     ; 83AE 860c
        STA    pl_limb_code             ; 83B0 b73148
loc_83B3
        LDA    <<9,X                    ; 83B3 a609
        BNE    loc_83E6                 ; 83B5 262f
        CLR    <<5,X                    ; 83B7 6f05
        LDA    #$01                     ; 83B9 8601
        STA    <<2,X                    ; 83BB a702
        LDA    <<3,X                    ; 83BD a603
        BNE    loc_83D9                 ; 83BF 2618
        LDD    #$0F07                   ; 83C1 cc0f07
        STA    <<-8,X                   ; 83C4 a718
        STB    pl_upper_code            ; 83C6 f73128
        CLRA                            ; 83C9 4f
        CLRB                            ; 83CA 5f
        STA    pl_limb_on               ; 83CB b73140
        STD    pl_limb_x                ; 83CE fd3144
        STD    pl_limb_y                ; 83D1 fd3146
        STB    <<$0A,X                  ; 83D4 e70a
        STB    <<2,X                    ; 83D6 e702
        RTS                             ; 83D8 39
loc_83D9
        LDD    #$0B03                   ; 83D9 cc0b03
        STA    <<-8,X                   ; 83DC a718
        STB    pl_upper_code            ; 83DE f73128
        LDA    #$0C                     ; 83E1 860c
        STA    pl_limb_code             ; 83E3 b73148
loc_83E6
        RTS                             ; 83E6 39

* ---- action 6: kick: timer $0C; foot extends at $0A..4 and is hit-tested. In item_mode 2
* the kick button instead requests a pair of shots.
act_kick
        LDA    <<-$0C,X                 ; 83E7 a614
        STA    pl_upper_x               ; 83E9 b73124
        LDA    item_mode                ; 83EC b63163
        CMPA   #$02                     ; 83EF 8102
        LBNE   kick_ground              ; 83F1 10260025
        LDA    <<9,X                    ; 83F5 a609
        LBNE   kick_ground              ; 83F7 1026001f
        LDA    #$01                     ; 83FB 8601  request shots
        STA    shot_fire_req            ; 83FD b73154
        CLR    <<9,X                    ; 8400 6f09
        LDA    <<-3,X                   ; 8402 a61d
        LDB    item_on                  ; 8404 f63160
        BNE    loc_840E                 ; 8407 2605
        STA    shot1_dir                ; 8409 b7317f  remember facing per shot
        BRA    loc_8416                 ; 840C 2008
loc_840E
        LDB    shot2_on                 ; 840E f63180
        BNE    loc_8417                 ; 8411 2604
        STA    shot2_dir                ; 8413 b7319f
loc_8416
        RTS                             ; 8416 39
loc_8417
        CLR    <<5,X                    ; 8417 6f05
        RTS                             ; 8419 39
kick_ground
        LDA    <<$0A,X                  ; 841A a60a
        BNE    loc_8431                 ; 841C 2613
        LDD    #$1810                   ; 841E cc1810
        STA    <<-8,X                   ; 8421 a718
        STB    pl_upper_code            ; 8423 f73128
        LDA    #$0C                     ; 8426 860c
        STA    <<9,X                    ; 8428 a709
        LDA    #$06                     ; 842A 8606
        STA    <<$0A,X                  ; 842C a70a
        JSR    snd_sfx_08               ; 842E bdaf23  kick sound
loc_8431
        DEC    <<9,X                    ; 8431 6a09
        LDA    <<9,X                    ; 8433 a609
        CMPA   #$0A                     ; 8435 810a
        BLS    loc_843C                 ; 8437 2303
        LBRA   loc_84D3                 ; 8439 160097
loc_843C
        LDA    <<9,X                    ; 843C a609
        CMPA   #$03                     ; 843E 8103
        BLS    kick_retract             ; 8440 234f
        LDA    <<-8,X                   ; 8442 a618
        CMPA   #$19                     ; 8444 8119
        BEQ    loc_8487                 ; 8446 273f
        LDD    #$1911                   ; 8448 cc1911  extended pose
        STA    <<-8,X                   ; 844B a718
        STB    pl_upper_code            ; 844D f73128
        LDA    #$12                     ; 8450 8612
        STA    pl_limb_on               ; 8452 b73140
        STA    pl_limb_code             ; 8455 b73148
        LDA    <<-$0A,X                 ; 8458 a616
        ADDA   #$08                     ; 845A 8b08
        STA    pl_limb_y                ; 845C b73146
        LDA    <<-$0C,X                 ; 845F a614
        LDB    <<-3,X                   ; 8461 e61d
        BNE    loc_8477                 ; 8463 2612
        ADDA   #$10                     ; 8465 8b10
        STA    pl_limb_x                ; 8467 b73144
        LDA    #$80                     ; 846A 8680
        STA    pl_limb_attr             ; 846C b73149
        STA    pl_upper_attr            ; 846F b73129
        STA    pl_body_attr             ; 8472 b73109
        BRA    loc_8487                 ; 8475 2010
loc_8477
        SUBA   #$10                     ; 8477 8010
        STA    pl_limb_x                ; 8479 b73144
        LDA    #$00                     ; 847C 8600
        STA    pl_limb_attr             ; 847E b73149
        STA    pl_upper_attr            ; 8481 b73129
        STA    pl_body_attr             ; 8484 b73109
loc_8487
        LDA    #$01                     ; 8487 8601
        STA    attack_source            ; 8489 b73155  hit test with the foot
        JSR    attack_test_foot         ; 848C bd7910
        BRA    loc_84D3                 ; 848F 2042
kick_retract
        LDA    <<-8,X                   ; 8491 a618
        CMPA   #$18                     ; 8493 8118
        BEQ    loc_84AA                 ; 8495 2713
        LDD    #$1810                   ; 8497 cc1810
        STA    <<-8,X                   ; 849A a718
        STB    pl_upper_code            ; 849C f73128
        CLRA                            ; 849F 4f
        CLRB                            ; 84A0 5f
        STA    pl_limb_on               ; 84A1 b73140
        STD    pl_limb_x                ; 84A4 fd3144
        STD    pl_limb_y                ; 84A7 fd3146
loc_84AA
        CLR    <tmp_51                  ; 84AA 0f51
        LDA    <<9,X                    ; 84AC a609
        BNE    loc_84D3                 ; 84AE 2623
        CLRB                            ; 84B0 5f
        STB    <<5,X                    ; 84B1 e705
        STB    <<$0A,X                  ; 84B3 e70a
        STB    <<9,X                    ; 84B5 e709
        LDB    <<-3,X                   ; 84B7 e61d
        BNE    loc_84C4                 ; 84B9 2609
        LDA    #$80                     ; 84BB 8680
        STA    <<-7,X                   ; 84BD a719
        STA    pl_upper_attr            ; 84BF b73129
        BRA    loc_84CB                 ; 84C2 2007
loc_84C4
        LDA    #$00                     ; 84C4 8600
        STA    <<-7,X                   ; 84C6 a719
        STA    pl_upper_attr            ; 84C8 b73129
loc_84CB
        LDD    #$0901                   ; 84CB cc0901  back to standing pose
        STA    <<-8,X                   ; 84CE a718
        STB    pl_upper_code            ; 84D0 f73128
loc_84D3
        RTS                             ; 84D3 39

* ---- action 8: tumble after leaving a floor (walk-off or knocked off): hang $30 frames
* with an effect animation, fall (action 9), then recover; landing costs one damage unit.
act_tumble
        LDA    <<$0A,X                  ; 84D4 a60a
        LBNE   tumble_wait              ; 84D6 102600b2
        LDD    #$2D25                   ; 84DA cc2d25
        STA    pl_body_code             ; 84DD b73108
        STB    pl_upper_code            ; 84E0 f73128
        STA    pl_limb_on               ; 84E3 b73140
        LDA    #$01                     ; 84E6 8601
        STA    <<3,X                    ; 84E8 a703
        STA    contact_lock             ; 84EA b73032  no enemy contact while tumbling
        LDA    #$30                     ; 84ED 8630
        STA    <<9,X                    ; 84EF a709
        LDX    #spr3140_ix              ; 84F1 8e3150
        LDA    pl_x                     ; 84F4 b63104
        ADDA   #$05                     ; 84F7 8b05
        STA    pl_upper_x               ; 84F9 b73124
        LDA    pl_x                     ; 84FC b63104
        SUBA   #$05                     ; 84FF 8005
        STA    pl_limb_x                ; 8501 b73144
        LDA    pl_upper_y               ; 8504 b63126
        SUBA   #$04                     ; 8507 8004
        STA    pl_limb_y                ; 8509 b73146
        LDA    #$80                     ; 850C 8680
        STA    pl_body_attr             ; 850E b73109
        STA    pl_upper_attr            ; 8511 b73129
        STA    pl_limb_attr             ; 8514 b73149
        LDU    #player_anim_tbl         ; 8517 cec1e3
        LDB    #$05                     ; 851A c605
        LDA    pl_facing                ; 851C b6310d
        BEQ    loc_853E                 ; 851F 271d
        LDA    pl_x                     ; 8521 b63104
        SUBA   #$05                     ; 8524 8005
        STA    pl_upper_x               ; 8526 b73124
        LDA    pl_x                     ; 8529 b63104
        ADDA   #$05                     ; 852C 8b05
        STA    pl_limb_x                ; 852E b73144
        LDA    #$00                     ; 8531 8600
        STA    pl_body_attr             ; 8533 b73109
        STA    pl_upper_attr            ; 8536 b73129
        STA    pl_limb_attr             ; 8539 b73149
        LDB    #$06                     ; 853C c606
loc_853E
        JSR    start_anim_1sprite       ; 853E bd668d
        LDX    #pl_dead                 ; 8541 8e3110
        JSR    snd_sfx_03               ; 8544 bdaedb
        INC    <<2,X                    ; 8547 6c02
        LDA    #$08                     ; 8549 8608
        STA    <<$0A,X                  ; 854B a70a
        BRA    tumble_anim              ; 854D 204c

* ---- action 9: fall until a floor at or below the starting one is found.
act_fall
        LDA    <<$0A,X                  ; 854F a60a
        BNE    fall_move                ; 8551 265f
        LDD    #$0100                   ; 8553 cc0100
        STD    <<$0C,X                  ; 8556 ed0c
fall_start
        LDA    <<-$0C,X                 ; 8558 a614
        STA    pl_upper_x               ; 855A b73124
        LDU    #player_anim_tbl         ; 855D cec1e3
        LDA    boss_state               ; 8560 b632a1
        CMPA   #$09                     ; 8563 8109
        BEQ    loc_856B                 ; 8565 2704
        LDB    #$04                     ; 8567 c604
        BRA    loc_856D                 ; 8569 2002
loc_856B
        LDB    #$0D                     ; 856B c60d
loc_856D
        JSR    start_anim_2sprite       ; 856D bd6623
        LDA    #$09                     ; 8570 8609
        STA    <<$0A,X                  ; 8572 a70a
        BRA    fall_move                ; 8574 203c
fall_landed
        LDA    <<$0A,X                  ; 8576 a60a
        BNE    tumble_wait              ; 8578 2612
        LDA    #$20                     ; 857A 8620
        STA    <<9,X                    ; 857C a709
        JSR    snd_sfx_05               ; 857E bdaec3  landing sound
        INC    <<2,X                    ; 8581 6c02  phase 2 = recovering
        LDA    #$08                     ; 8583 8608
        STA    <<$0A,X                  ; 8585 a70a
        INC    <<-$0F,X                 ; 8587 6c11  landing damage
        JSR    damage_popup             ; 8589 bd7b0e
tumble_wait
        LDA    <<-$0F,X                 ; 858C a611  out of energy: die
        CMPA   #$04                     ; 858E 8104
        BNE    tumble_anim              ; 8590 2609
        LDA    #$01                     ; 8592 8601
        STA    ,X                       ; 8594 a784
        CLR    <<$0A,X                  ; 8596 6f0a
        JMP    player_die               ; 8598 7e8723
tumble_anim
        LDX    #spr3140_ix              ; 859B 8e3150
        JSR    step_anim_1sprite        ; 859E bd6694
        LDX    #pl_dead                 ; 85A1 8e3110
        DEC    <<9,X                    ; 85A4 6a09
        BNE    loc_8625                 ; 85A6 267d
        LDA    <<2,X                    ; 85A8 a602
        CMPA   #$02                     ; 85AA 8102
        BEQ    tumble_recovered         ; 85AC 273d
        CLR    <<$0A,X                  ; 85AE 6f0a
        BRA    act_fall                 ; 85B0 209d
fall_move
        CLR    pl_limb_on               ; 85B2 7f3140
        LDA    #$01                     ; 85B5 8601
        STA    <<3,X                    ; 85B7 a703
        LDD    <<-$0A,X                 ; 85B9 ec16
        ADDD   <<$0C,X                  ; 85BB e30c
        STD    <<-$0A,X                 ; 85BD ed16
        ADDA   #$10                     ; 85BF 8b10
        STD    pl_upper_y               ; 85C1 fd3126
        LDD    <<$0C,X                  ; 85C4 ec0c
        SUBD   #$0030                   ; 85C6 830030
        STD    <<$0C,X                  ; 85C9 ed0c
        CLR    <<4,X                    ; 85CB 6f04
        CLR    <<5,X                    ; 85CD 6f05
        JSR    find_floor_for_object    ; 85CF bdafd7
        BCC    loc_85E7                 ; 85D2 2413
        LDB    <<$0B,X                  ; 85D4 e60b
        STB    ,-S                      ; 85D6 e7e2
        CMPA   ,S+                      ; 85D8 a1e0
        BHI    loc_85E7                 ; 85DA 220b
        STA    <<-$0A,X                 ; 85DC a716
        ADDA   #$10                     ; 85DE 8b10
        STA    pl_upper_y               ; 85E0 b73126
        CLR    <<$0A,X                  ; 85E3 6f0a
        BRA    fall_landed              ; 85E5 208f
loc_85E7
        JSR    step_anim_2sprite        ; 85E7 bd662a
        RTS                             ; 85EA 39
tumble_recovered
        LDA    <<-$0C,X                 ; 85EB a614
        LDD    #$0880                   ; 85ED cc0880
        STD    <<-8,X                   ; 85F0 ed18
        LDA    #$00                     ; 85F2 8600
        STD    pl_upper_code            ; 85F4 fd3128
        LDB    <<-3,X                   ; 85F7 e61d
        BEQ    loc_8607                 ; 85F9 270c
        ADDA   #$10                     ; 85FB 8b10
        LDD    #$0800                   ; 85FD cc0800
        STD    <<-8,X                   ; 8600 ed18
        LDA    #$00                     ; 8602 8600
        STD    pl_upper_code            ; 8604 fd3128
loc_8607
        INCA                            ; 8607 4c
        STA    <<6,X                    ; 8608 a706
        CLRB                            ; 860A 5f
        STB    <<$0A,X                  ; 860B e70a
        STB    <<2,X                    ; 860D e702
        STB    <<3,X                    ; 860F e703
        STB    <<9,X                    ; 8611 e709
        STB    <<4,X                    ; 8613 e704
        STB    <<5,X                    ; 8615 e705
        STB    pl_hit_by_shot           ; 8617 f7315d
        STB    pl_hit_event             ; 861A f73132
        STB    cleared_3034             ; 861D f73034
        LDA    #$20                     ; 8620 8620  short grace period
        STA    pl_hit_grace             ; 8622 b73158
loc_8625
        RTS                             ; 8625 39

* ---- player_take_hit: enemy or projectile touched the player (called from $99C6, $9A82,
* $B088, $B265; callers clear pl_action first).
player_take_hit
        LDX    #pl_dead                 ; 8626 8e3110
        LDA    pl_hit_by_shot           ; 8629 b6315d
        BEQ    player_take_hit_check    ; 862C 270f  forced knock-down: fall instead of stagger
        JSR    snd_sfx_14               ; 862E bdaf35
        LDD    #$0280                   ; 8631 cc0280
        STD    <<$0C,X                  ; 8634 ed0c
        LDA    #$01                     ; 8636 8601
        STA    <<2,X                    ; 8638 a702
        JMP    fall_start               ; 863A 7e8558
player_take_hit_check
        LDA    <<-$0E,X                 ; 863D a612
        BEQ    loc_8644                 ; 863F 2703  holding an item
        JMP    player_take_hit_item     ; 8641 7e8e61
loc_8644
        LDA    <<-$0F,X                 ; 8644 a611  last unit: die
        CMPA   #$03                     ; 8646 8103
        LBEQ   player_die               ; 8648 102700d7
        LDA    <<$0A,X                  ; 864C a60a
        BNE    act_hit_stagger          ; 864E 261d
        LDA    #$10                     ; 8650 8610
        STA    <<9,X                    ; 8652 a709
        CLR    pl_limb_on               ; 8654 7f3140
        LDD    #$1F17                   ; 8657 cc1f17
        STA    <<-8,X                   ; 865A a718
        STB    pl_upper_code            ; 865C f73128
        JSR    snd_sfx_0a               ; 865F bdaee7  hit sound
        INC    <<-$0F,X                 ; 8662 6c11  one damage unit
        LDA    #$0A                     ; 8664 860a
        STA    <<$0A,X                  ; 8666 a70a
        STA    <<3,X                    ; 8668 a703
        JSR    damage_popup             ; 866A bd7b0e

* ---- action 10: stagger: knocked sideways 3 pixels per frame for 8 frames, then blink
* for 8 frames and recover.
act_hit_stagger
        LDA    <<9,X                    ; 866D a609
        CMPA   #$08                     ; 866F 8108
        BCS    stagger_tick             ; 8671 2563
        LDB    hurry_active             ; 8673 f63068
        BNE    loc_867D                 ; 8676 2605
        LDA    <<-$0C,X                 ; 8678 a614
        STA    spr33E0_x                ; 867A b733e4
loc_867D
        LDA    <<1,X                    ; 867D a601
        BNE    knock_left               ; 867F 2623
knock_right
        CLRB                            ; 8681 5f
        STB    <<-3,X                   ; 8682 e71d
        STB    <<1,X                    ; 8684 e701
        LDD    <<-$0C,X                 ; 8686 ec14
        STA    <camera_target_x         ; 8688 97d2
        CMPA   #$E7                     ; 868A 81e7
        BHI    knock_left               ; 868C 2216
        ADDD   #$0300                   ; 868E c30300
        STD    <<-$0C,X                 ; 8691 ed14
        ADDA   #$08                     ; 8693 8b08
        STD    pl_upper_x               ; 8695 fd3124
        LDA    #$80                     ; 8698 8680
        STA    <<-7,X                   ; 869A a719
        STA    pl_upper_attr            ; 869C b73129
        STA    pl_limb_attr             ; 869F b73149
        BRA    loc_86C5                 ; 86A2 2021
knock_left
        LDA    #$02                     ; 86A4 8602
        STA    <<-3,X                   ; 86A6 a71d
        STA    <<1,X                    ; 86A8 a701
        LDD    <<-$0C,X                 ; 86AA ec14
        STA    <camera_target_x         ; 86AC 97d2
        CMPA   #$18                     ; 86AE 8118
        BCS    knock_right              ; 86B0 25cf
        SUBD   #$0300                   ; 86B2 830300
        STD    <<-$0C,X                 ; 86B5 ed14
        SUBA   #$08                     ; 86B7 8008
        STD    pl_upper_x               ; 86B9 fd3124
        CLRA                            ; 86BC 4f
        STA    <<-7,X                   ; 86BD a719
        STA    pl_upper_attr            ; 86BF b73129
        STA    pl_limb_attr             ; 86C2 b73149
loc_86C5
        JSR    find_floor_for_object    ; 86C5 bdafd7  knocked off the floor: tumble
        BCS    stagger_tick             ; 86C8 250c
        CLRB                            ; 86CA 5f
        STB    <<$0A,X                  ; 86CB e70a
        STB    <<6,X                    ; 86CD e706
        STB    <<9,X                    ; 86CF e709
        STB    <<1,X                    ; 86D1 e701
        JMP    act_tumble               ; 86D3 7e84d4
stagger_tick
        DEC    <<9,X                    ; 86D6 6a09
        LDA    <<9,X                    ; 86D8 a609
        CMPA   #$08                     ; 86DA 8108
        BHI    loc_8722                 ; 86DC 2244
        LDA    <frame_count_lo          ; 86DE 9620
        ANDA   #$04                     ; 86E0 8404
        BEQ    loc_86EF                 ; 86E2 270b
        LDB    #$80                     ; 86E4 c680
        LDA    <<-$0C,X                 ; 86E6 a614
        ADDA   #$08                     ; 86E8 8b08
        STA    pl_upper_x               ; 86EA b73124
        BRA    loc_86F8                 ; 86ED 2009
loc_86EF
        LDB    #$00                     ; 86EF c600
        LDA    <<-$0C,X                 ; 86F1 a614
        SUBA   #$08                     ; 86F3 8008
        STA    pl_upper_x               ; 86F5 b73124
loc_86F8
        STB    <<-7,X                   ; 86F8 e719
        STB    pl_upper_attr            ; 86FA f73129
        LDA    <<9,X                    ; 86FD a609
        BNE    loc_8722                 ; 86FF 2621
        LDD    #$0F07                   ; 8701 cc0f07
        STA    <<-8,X                   ; 8704 a718
        STB    pl_upper_code            ; 8706 f73128
        LDA    <<-$0C,X                 ; 8709 a614
        STA    pl_upper_x               ; 870B b73124
        STA    <<6,X                    ; 870E a706
        CLRA                            ; 8710 4f
        STA    <<$0A,X                  ; 8711 a70a
        STA    <<9,X                    ; 8713 a709
        STA    <<3,X                    ; 8715 a703
        STA    <<1,X                    ; 8717 a701
        STA    <<4,X                    ; 8719 a704
        STA    <<5,X                    ; 871B a705
        LDA    #$20                     ; 871D 8620
        STA    pl_hit_grace             ; 871F b73158
loc_8722
        RTS                             ; 8722 39

* ---- player_die: set round_end_flag = 1 and clear item and contact lock.
player_die
        LDD    #$0100                   ; 8723 cc0100
        STA    <round_end_flag          ; 8726 97c2
        LDA    <boss_round              ; 8728 9698
        CMPA   #$02                     ; 872A 8102
        BNE    loc_8730                 ; 872C 2602
        STB    <boss_round              ; 872E d798  defeated-boss state reset
loc_8730
        STB    item_on                  ; 8730 f73160
        STB    contact_lock             ; 8733 f73032
        RTS                             ; 8736 39

* ---- item held: types 2 and 3 use the normal action table; type 1 is carried as a weapon
* with its own action table player_state_alt_tbl.
player_step_with_item
        LDA    item_type                ; 8737 b63175
        CMPA   #$02                     ; 873A 8102
        BEQ    item_mode_shoot          ; 873C 2706
        CMPA   #$03                     ; 873E 8103
        BEQ    item_mode_orbit          ; 8740 270a
        BRA    item_mode_carry          ; 8742 2010
item_mode_shoot
        LDA    #$02                     ; 8744 8602
        STA    item_mode                ; 8746 b73163
        JMP    player_step              ; 8749 7e7e9e
item_mode_orbit
        LDA    #$03                     ; 874C 8603
        STA    item_mode                ; 874E b73163
        JMP    player_step              ; 8751 7e7e9e
item_mode_carry
        CLR    pl_limb_on               ; 8754 7f3140
        LDX    #pl_dead                 ; 8757 8e3110
        LDA    #$01                     ; 875A 8601
        STA    item_on                  ; 875C b73160
        LDA    <<-$0A,X                 ; 875F a616
        CMPA   item_y                   ; 8761 b13166
        BNE    loc_876E                 ; 8764 2608
        LDA    <<3,X                    ; 8766 a603
        BNE    loc_876E                 ; 8768 2604
        LDA    <<-2,X                   ; 876A a61e  lagging item position still valid
        BNE    loc_8798                 ; 876C 262a
loc_876E
        LDA    <<-3,X                   ; 876E a61d
        BNE    item_follow_left         ; 8770 2614
item_follow_right
        LDA    <<-$0C,X                 ; 8772 a614
        SUBA   #$10                     ; 8774 8010
        STA    item_x                   ; 8776 b73164
        LDA    <<-$0A,X                 ; 8779 a616
        STA    item_y                   ; 877B b73166
        LDD    #$0480                   ; 877E cc0480
        STD    item_code                ; 8781 fd3168
        BRA    loc_8798                 ; 8784 2012
item_follow_left
        LDA    <<-$0C,X                 ; 8786 a614
        ADDA   #$10                     ; 8788 8b10
        STA    item_x                   ; 878A b73164
        LDA    <<-$0A,X                 ; 878D a616
        STA    item_y                   ; 878F b73166
        LDD    #$0400                   ; 8792 cc0400
        STD    item_code                ; 8795 fd3168
loc_8798
        JSR    item_action_dispatch     ; 8798 bd87c8

* ---- item_blink: in the last $20 units of pl_item_timer flash the item every 4th frame.
item_blink
        LDA    item_type                ; 879B b63175
        LDB    item_attr                ; 879E f63169
        LDB    item_attr                ; 87A1 f63169  same load twice
        ANDB   #$80                     ; 87A4 c480
        ORB    #$00                     ; 87A6 ca00  ORB #0 has no effect
        STB    item_attr                ; 87A8 f73169
        LDA    <<-$0E,X                 ; 87AB a612
        CMPA   #$20                     ; 87AD 8120
        BHI    loc_87C7                 ; 87AF 2216
        LDB    <frame_count_lo          ; 87B1 d620
        ANDB   #$03                     ; 87B3 c403
        BNE    loc_87C7                 ; 87B5 2610
        LDA    item_type                ; 87B7 b63175
        LDB    item_attr                ; 87BA f63169
        LDB    item_attr                ; 87BD f63169
        ANDB   #$80                     ; 87C0 c480
        ORB    #$02                     ; 87C2 ca02
        STB    item_attr                ; 87C4 f73169
loc_87C7
        RTS                             ; 87C7 39

* ---- item_action_dispatch: latch newly pressed controls and dispatch pl_action via player_state_alt_tbl.
* The states mirror player_state_tbl.
item_action_dispatch
        LDA    <<$0A,X                  ; 87C8 a60a
        BNE    loc_87DA                 ; 87CA 260e
        LDD    #$0300                   ; 87CC cc0300
        STD    <<$0C,X                  ; 87CF ed0c
        LDD    #$0580                   ; 87D1 cc0580
        STD    <<$0E,X                  ; 87D4 ed0e
        LDA    <<-$0A,X                 ; 87D6 a616
        STA    <<$0B,X                  ; 87D8 a70b
loc_87DA
        LDB    #$01                     ; 87DA c601
        LDA    <ctrl_play_old           ; 87DC 9639
        COMA                            ; 87DE 43
        ANDA   <ctrl_play               ; 87DF 9438
        BITA   #$01                     ; 87E1 8501
        BEQ    loc_87E7                 ; 87E3 2702
        STB    <<6,X                    ; 87E5 e706
loc_87E7
        BITA   #$02                     ; 87E7 8502
        BEQ    loc_87ED                 ; 87E9 2702
        STB    <<6,X                    ; 87EB e706
loc_87ED
        BITA   #$20                     ; 87ED 8520
        BEQ    loc_87F5                 ; 87EF 2704
        LDB    #$01                     ; 87F1 c601
        STB    <<4,X                    ; 87F3 e704
loc_87F5
        BITA   #$10                     ; 87F5 8510
        BEQ    loc_87FB                 ; 87F7 2702
        STB    <<5,X                    ; 87F9 e705
loc_87FB
        LDU    #player_state_alt_tbl    ; 87FB cec1cd
        LDA    <<$0A,X                  ; 87FE a60a
        LSLA                            ; 8800 48
        JMP    [A,U]                    ; 8801 6ed6

itm_idle_walk
        LDA    <ctrl_play               ; 8803 9638
        BITA   #$04                     ; 8805 8504
        BNE    itm_try_floor_up         ; 8807 262b
        BITA   #$08                     ; 8809 8508
        BNE    itm_try_floor_down       ; 880B 262f
        LDA    <ctrl_play               ; 880D 9638
        BITA   #$01                     ; 880F 8501
        LBNE   itm_walk_left            ; 8811 102601d7
        BITA   #$02                     ; 8815 8502
        LBNE   itm_walk_right           ; 8817 10260187
        LDA    <<4,X                    ; 881B a604
        LBNE   itm_jump                 ; 881D 1026025f
        LDA    <<5,X                    ; 8821 a605
        LBNE   itm_swing                ; 8823 1026040d
        LDA    <<-$0C,X                 ; 8827 a614
        STA    pl_upper_x               ; 8829 b73124
        LDA    <<-$0A,X                 ; 882C a616
        ADDA   #$10                     ; 882E 8b10
        STA    pl_upper_y               ; 8830 b73126
        RTS                             ; 8833 39
itm_try_floor_up
        LDB    <<$0B,X                  ; 8834 e60b
        CMPB   #$A0                     ; 8836 c1a0
        BNE    itm_floor_up             ; 8838 261e
        BRA    loc_8853                 ; 883A 2017
itm_try_floor_down
        LDB    <<$0B,X                  ; 883C e60b
        CMPB   #$20                     ; 883E c120
        LBNE   itm_floor_down           ; 8840 102600a0
        CLR    <<$0A,X                  ; 8844 6f0a
        LDA    <<4,X                    ; 8846 a604
        LBNE   itm_jump                 ; 8848 10260234
        LDA    <<5,X                    ; 884C a605
        LBNE   itm_swing                ; 884E 102603e2
        RTS                             ; 8852 39
loc_8853
        CLR    <<$0A,X                  ; 8853 6f0a
        JMP    itm_jump                 ; 8855 7e8a80

itm_floor_up
        LDA    <<$0A,X                  ; 8858 a60a
        BNE    loc_8873                 ; 885A 2617
        CLR    pl_limb_on               ; 885C 7f3140
        LDD    #$0A02                   ; 885F cc0a02
        STA    <<-8,X                   ; 8862 a718
        STB    pl_upper_code            ; 8864 f73128
        STB    pl_upper_on              ; 8867 f73120
        LDA    #$04                     ; 886A 8604
        STA    item_code                ; 886C b73168
        LDA    #$01                     ; 886F 8601
        STA    <<$0A,X                  ; 8871 a70a
loc_8873
        LDA    #$01                     ; 8873 8601
        STA    <<3,X                    ; 8875 a703
        LDA    <<-$0A,X                 ; 8877 a616
        CMPA   #$F0                     ; 8879 81f0
        BCS    itm_floor_up_move        ; 887B 250d
        LDD    <<$0E,X                  ; 887D ec0e
        SUBD   #$0038                   ; 887F 830038
        STD    <<$0E,X                  ; 8882 ed0e
        LDA    <<$0E,X                  ; 8884 a60e
        LBPL   loc_88DD                 ; 8886 102a0053
itm_floor_up_move
        LDD    <<-$0A,X                 ; 888A ec16
        ADDD   <<$0E,X                  ; 888C e30e
        STD    <<-$0A,X                 ; 888E ed16
        STD    item_y                   ; 8890 fd3166
        ADDA   #$10                     ; 8893 8b10
        STD    pl_upper_y               ; 8895 fd3126
        LDD    <<$0E,X                  ; 8898 ec0e
        SUBD   #$0038                   ; 889A 830038
        STD    <<$0E,X                  ; 889D ed0e
        LDA    <<$0E,X                  ; 889F a60e
        LBPL   loc_88DD                 ; 88A1 102a0038
        JSR    find_floor_for_object    ; 88A5 bdafd7
        LBCC   loc_88DD                 ; 88A8 10240031
        CLRB                            ; 88AC 5f
        STB    <<4,X                    ; 88AD e704
        STB    <<3,X                    ; 88AF e703
        LDB    <<2,X                    ; 88B1 e602
        BNE    loc_88BF                 ; 88B3 260a
        LDB    <<5,X                    ; 88B5 e605
        BEQ    loc_88BF                 ; 88B7 2706
        LDB    #$02                     ; 88B9 c602
        STB    <<5,X                    ; 88BB e705
        BRA    loc_88C6                 ; 88BD 2007
loc_88BF
        CLRB                            ; 88BF 5f
        STB    <<$0A,X                  ; 88C0 e70a
        STB    <<2,X                    ; 88C2 e702
        STB    <<5,X                    ; 88C4 e705
loc_88C6
        STA    <<-$0A,X                 ; 88C6 a716
        STA    item_y                   ; 88C8 b73166
        ADDA   #$10                     ; 88CB 8b10
        STA    pl_upper_y               ; 88CD b73126
        LDD    #$0901                   ; 88D0 cc0901
        STA    <<-8,X                   ; 88D3 a718
        STB    pl_upper_code            ; 88D5 f73128
        LDA    #$04                     ; 88D8 8604
        STA    item_code                ; 88DA b73168
loc_88DD
        LDA    <<5,X                    ; 88DD a605
        LBNE   itm_jump_attack          ; 88DF 10260237
        RTS                             ; 88E3 39

itm_floor_down
        LDA    <<3,X                    ; 88E4 a603
        BNE    itm_floor_down_move      ; 88E6 261c
        CLR    pl_limb_on               ; 88E8 7f3140
        LDA    #$02                     ; 88EB 8602
        STA    <<$0A,X                  ; 88ED a70a
        LDD    #$0100                   ; 88EF cc0100
        STD    <<$0C,X                  ; 88F2 ed0c
        LDD    #$0A02                   ; 88F4 cc0a02
        STA    <<-8,X                   ; 88F7 a718
        STB    pl_upper_code            ; 88F9 f73128
        STB    pl_upper_on              ; 88FC f73120
        LDA    #$04                     ; 88FF 8604
        STA    item_code                ; 8901 b73168
itm_floor_down_move
        LDA    #$01                     ; 8904 8601
        STA    <<3,X                    ; 8906 a703
        LDD    <<-$0A,X                 ; 8908 ec16
        ADDD   <<$0C,X                  ; 890A e30c
        STD    <<-$0A,X                 ; 890C ed16
        STD    item_y                   ; 890E fd3166
        ADDA   #$10                     ; 8911 8b10
        STD    pl_upper_y               ; 8913 fd3126
        LDD    <<$0C,X                  ; 8916 ec0c
        SUBD   #$0030                   ; 8918 830030
        STD    <<$0C,X                  ; 891B ed0c
        LDA    <<$0C,X                  ; 891D a60c
        BMI    loc_8957                 ; 891F 2b36
        LDA    <<$0B,X                  ; 8921 a60b
        SUBA   #$08                     ; 8923 8008
        CMPA   <<-$0A,X                 ; 8925 a116
        LBHI   loc_8957                 ; 8927 1022002c
        LDA    <ctrl_play               ; 892B 9638
        BITA   #$08                     ; 892D 8508
        BNE    loc_89A1                 ; 892F 2670
        LDA    <<$0B,X                  ; 8931 a60b
        STA    <<-$0A,X                 ; 8933 a716
        STA    item_y                   ; 8935 b73166
        ADDA   #$10                     ; 8938 8b10
        STA    pl_upper_y               ; 893A b73126
        LDD    #$0901                   ; 893D cc0901
        STA    <<-8,X                   ; 8940 a718
        STB    pl_upper_code            ; 8942 f73128
        LDA    #$04                     ; 8945 8604
        STA    item_code                ; 8947 b73168
        CLRB                            ; 894A 5f
        STB    <<4,X                    ; 894B e704
        STB    <<3,X                    ; 894D e703
        CLRB                            ; 894F 5f
        STB    <<$0A,X                  ; 8950 e70a
        STB    <<2,X                    ; 8952 e702
        STB    <<5,X                    ; 8954 e705
        RTS                             ; 8956 39
loc_8957
        LDA    <<$0B,X                  ; 8957 a60b
        SUBA   #$0D                     ; 8959 800d
        CMPA   <<-$0A,X                 ; 895B a116
        LBCS   loc_899B                 ; 895D 1025003a
        JSR    find_floor_for_object    ; 8961 bdafd7
        LBCC   loc_899B                 ; 8964 10240033
        CLRB                            ; 8968 5f
        STB    <<4,X                    ; 8969 e704
        STB    <<3,X                    ; 896B e703
        LDB    <<2,X                    ; 896D e602
        BNE    loc_897B                 ; 896F 260a
        LDB    <<5,X                    ; 8971 e605
        BEQ    loc_897B                 ; 8973 2706
        LDB    #$02                     ; 8975 c602
        STB    <<5,X                    ; 8977 e705
        BRA    loc_8984                 ; 8979 2009
loc_897B
        CLRB                            ; 897B 5f
        STB    <<$0A,X                  ; 897C e70a
        STB    <<2,X                    ; 897E e702
        STB    <<5,X                    ; 8980 e705
        STB    <<8,X                    ; 8982 e708
loc_8984
        STA    <<-$0A,X                 ; 8984 a716
        STA    item_y                   ; 8986 b73166
        ADDA   #$10                     ; 8989 8b10
        STA    pl_upper_y               ; 898B b73126
        LDD    #$0901                   ; 898E cc0901
        STA    <<-8,X                   ; 8991 a718
        STB    pl_upper_code            ; 8993 f73128
        LDA    #$04                     ; 8996 8604
        STA    item_code                ; 8998 b73168
loc_899B
        LDA    <<5,X                    ; 899B a605
        LBNE   itm_jump_attack          ; 899D 10260179
loc_89A1
        RTS                             ; 89A1 39

* ---- carried item trails behind the player; pl_walk_start freezes it for up to $10 pixels.
itm_walk_right
        LDA    <<$0A,X                  ; 89A2 a60a
        BNE    itm_walk_right_move      ; 89A4 2610
        LDA    #$80                     ; 89A6 8680
        STA    item_attr                ; 89A8 b73169
        LDA    <<-$0A,X                 ; 89AB a616
        ADDA   #$10                     ; 89AD 8b10
        STA    pl_upper_y               ; 89AF b73126
        LDA    #$04                     ; 89B2 8604
        STA    <<$0A,X                  ; 89B4 a70a
itm_walk_right_move
        CLR    <<-3,X                   ; 89B6 6f1d
        LDD    <<-$0C,X                 ; 89B8 ec14
        STA    <camera_target_x         ; 89BA 97d2
        CMPA   #$E7                     ; 89BC 81e7
        LBHI   itm_walk_floor_check     ; 89BE 10220080
        ADDD   pl_item_walk_speed       ; 89C2 f33178
        STD    <<-$0C,X                 ; 89C5 ed14
        STD    pl_upper_x               ; 89C7 fd3124
        LDA    <<6,X                    ; 89CA a606
        BEQ    loc_89D2                 ; 89CC 2704
        INC    <<-2,X                   ; 89CE 6c1e
        BRA    loc_8A36                 ; 89D0 2064
loc_89D2
        LDA    <<-2,X                   ; 89D2 a61e
        BEQ    loc_89E3                 ; 89D4 270d
        LDA    <<-$0C,X                 ; 89D6 a614
        SUBA   item_x                   ; 89D8 b03164
        ADDA   #$10                     ; 89DB 8b10
        CMPA   #$20                     ; 89DD 8120
        BCS    loc_8A36                 ; 89DF 2555
        CLR    <<-2,X                   ; 89E1 6f1e
loc_89E3
        LDA    <<-$0C,X                 ; 89E3 a614
        SUBA   #$10                     ; 89E5 8010
        STD    item_x                   ; 89E7 fd3164
        BRA    loc_8A36                 ; 89EA 204a

itm_walk_left
        LDA    <<$0A,X                  ; 89EC a60a
        BNE    itm_walk_left_move       ; 89EE 2610
        LDA    #$00                     ; 89F0 8600
        STA    item_attr                ; 89F2 b73169
        LDA    <<-$0A,X                 ; 89F5 a616
        ADDA   #$10                     ; 89F7 8b10
        STA    pl_upper_y               ; 89F9 b73126
        LDA    #$05                     ; 89FC 8605
        STA    <<$0A,X                  ; 89FE a70a
itm_walk_left_move
        LDA    #$02                     ; 8A00 8602
        STA    <<-3,X                   ; 8A02 a71d
        LDD    <<-$0C,X                 ; 8A04 ec14
        STA    <camera_target_x         ; 8A06 97d2
        CMPA   #$18                     ; 8A08 8118
        BCS    itm_walk_floor_check     ; 8A0A 2536
        LDD    <<-$0C,X                 ; 8A0C ec14
        SUBD   pl_item_walk_speed       ; 8A0E b33178
        STD    <<-$0C,X                 ; 8A11 ed14
        STD    pl_upper_x               ; 8A13 fd3124
        LDA    <<6,X                    ; 8A16 a606
        BEQ    loc_8A1E                 ; 8A18 2704
        INC    <<-2,X                   ; 8A1A 6c1e
        BRA    loc_8A36                 ; 8A1C 2018
loc_8A1E
        LDA    <<-2,X                   ; 8A1E a61e
        BEQ    loc_8A2F                 ; 8A20 270d
        LDA    item_x                   ; 8A22 b63164
        SUBA   <<-$0C,X                 ; 8A25 a014
        ADDA   #$10                     ; 8A27 8b10
        CMPA   #$20                     ; 8A29 8120
        BCS    loc_8A36                 ; 8A2B 2509
        CLR    <<-2,X                   ; 8A2D 6f1e
loc_8A2F
        LDA    <<-$0C,X                 ; 8A2F a614
        ADDA   #$10                     ; 8A31 8b10
        STA    item_x                   ; 8A33 b73164
loc_8A36
        LDA    <<6,X                    ; 8A36 a606
        BEQ    itm_walk_floor_check     ; 8A38 2708
        LDU    #player_anim_tbl         ; 8A3A cec1e3
        LDB    <<-3,X                   ; 8A3D e61d
        JSR    start_anim_2sprite       ; 8A3F bd6623
itm_walk_floor_check
        LDA    <<3,X                    ; 8A42 a603
        BNE    loc_8A58                 ; 8A44 2612
        LDA    #$04                     ; 8A46 8604
        STA    item_code                ; 8A48 b73168
        JSR    find_floor_for_object    ; 8A4B bdafd7
        BCS    loc_8A5D                 ; 8A4E 250d
        CLRB                            ; 8A50 5f
        STB    <<$0A,X                  ; 8A51 e70a
        STB    <<6,X                    ; 8A53 e706
        JMP    itm_tumble               ; 8A55 7e8cd6
loc_8A58
        LDA    #$04                     ; 8A58 8604
        STA    item_code                ; 8A5A b73168
loc_8A5D
        LDA    <<4,X                    ; 8A5D a604
        BNE    loc_8A68                 ; 8A5F 2607
        LDA    <<5,X                    ; 8A61 a605
        BNE    loc_8A68                 ; 8A63 2603
        JSR    step_anim_2sprite        ; 8A65 bd662a
loc_8A68
        LDA    <<4,X                    ; 8A68 a604
        BNE    loc_8A9C                 ; 8A6A 2630
        LDA    <<5,X                    ; 8A6C a605
        CMPA   #$02                     ; 8A6E 8102
        BEQ    loc_8A9C                 ; 8A70 272a
        CLRB                            ; 8A72 5f
        STB    <<$0A,X                  ; 8A73 e70a
        STB    <<3,X                    ; 8A75 e703
        STB    <<6,X                    ; 8A77 e706
        LDA    <<5,X                    ; 8A79 a605
        LBNE   itm_swing                ; 8A7B 102601b5
        RTS                             ; 8A7F 39

itm_jump
        LDA    <<$0A,X                  ; 8A80 a60a
        CMPA   #$03                     ; 8A82 8103
        BEQ    loc_8A9C                 ; 8A84 2716
        LDA    <<$0A,X                  ; 8A86 a60a
        CMPA   #$04                     ; 8A88 8104
        LBEQ   itm_walk_right_move      ; 8A8A 1027ff28
        CMPA   #$05                     ; 8A8E 8105
        LBEQ   itm_walk_left_move       ; 8A90 1027ff6c
        CMPA   #$07                     ; 8A94 8107
        BEQ    loc_8A9C                 ; 8A96 2704
        LDA    #$03                     ; 8A98 8603
        STA    <<$0A,X                  ; 8A9A a70a
loc_8A9C
        LDA    <<3,X                    ; 8A9C a603
        BNE    loc_8AAD                 ; 8A9E 260d
        LDD    #$0A02                   ; 8AA0 cc0a02
        STA    <<-8,X                   ; 8AA3 a718
        STB    pl_upper_code            ; 8AA5 f73128
        LDA    #$04                     ; 8AA8 8604
        STA    item_code                ; 8AAA b73168
loc_8AAD
        LDA    #$01                     ; 8AAD 8601
        STA    <<3,X                    ; 8AAF a703
        LDA    <<-$0A,X                 ; 8AB1 a616
        CMPA   #$F0                     ; 8AB3 81f0
        BCS    loc_8AC4                 ; 8AB5 250d
        LDD    <<$0C,X                  ; 8AB7 ec0c
        SUBD   #$0038                   ; 8AB9 830038
        STD    <<$0C,X                  ; 8ABC ed0c
        LDA    <<$0C,X                  ; 8ABE a60c
        LBPL   loc_88DD                 ; 8AC0 102afe19
loc_8AC4
        LDD    <<-$0A,X                 ; 8AC4 ec16
        ADDD   <<$0C,X                  ; 8AC6 e30c
        STD    <<-$0A,X                 ; 8AC8 ed16
        STD    item_y                   ; 8ACA fd3166
        ADDA   #$10                     ; 8ACD 8b10
        STD    pl_upper_y               ; 8ACF fd3126
        LDD    <<$0C,X                  ; 8AD2 ec0c
        SUBD   #$0028                   ; 8AD4 830028
        STD    <<$0C,X                  ; 8AD7 ed0c
        LDA    <<$0C,X                  ; 8AD9 a60c
        BPL    loc_8B15                 ; 8ADB 2a38
        JSR    find_floor_for_object    ; 8ADD bdafd7
        BCC    loc_8B15                 ; 8AE0 2433
        CLRB                            ; 8AE2 5f
        STB    <<3,X                    ; 8AE3 e703
        STB    <<4,X                    ; 8AE5 e704
        LDB    <<2,X                    ; 8AE7 e602
        BNE    loc_8AF5                 ; 8AE9 260a
        LDB    <<5,X                    ; 8AEB e605
        BEQ    loc_8AF5                 ; 8AED 2706
        LDB    #$02                     ; 8AEF c602
        STB    <<5,X                    ; 8AF1 e705
        BRA    loc_8AFE                 ; 8AF3 2009
loc_8AF5
        CLRB                            ; 8AF5 5f
        STB    <<$0A,X                  ; 8AF6 e70a
        STB    <<2,X                    ; 8AF8 e702
        STB    <<5,X                    ; 8AFA e705
        STB    <<8,X                    ; 8AFC e708
loc_8AFE
        STA    <<-$0A,X                 ; 8AFE a716
        STA    item_y                   ; 8B00 b73166
        ADDA   #$10                     ; 8B03 8b10
        STA    pl_upper_y               ; 8B05 b73126
        LDD    #$0901                   ; 8B08 cc0901
        STA    <<-8,X                   ; 8B0B a718
        STB    pl_upper_code            ; 8B0D f73128
        LDA    #$04                     ; 8B10 8604
        STA    item_code                ; 8B12 b73168
loc_8B15
        LDA    <<5,X                    ; 8B15 a605
        BNE    itm_jump_attack          ; 8B17 2601
        RTS                             ; 8B19 39

* ---- weapon swing while airborne (timer $19), one per jump.
itm_jump_attack
        LDA    <<2,X                    ; 8B1A a602
        LBNE   loc_8C33                 ; 8B1C 10260113
        LDA    <<9,X                    ; 8B20 a609
        BNE    loc_8B2B                 ; 8B22 2607
        LDA    #$19                     ; 8B24 8619
        STA    <<9,X                    ; 8B26 a709
        JSR    snd_sfx_0e               ; 8B28 bdaf0b  swing sound
loc_8B2B
        DEC    <<9,X                    ; 8B2B 6a09
        LDA    <<9,X                    ; 8B2D a609
        CMPA   #$16                     ; 8B2F 8116
        BLS    loc_8B66                 ; 8B31 2333
        LDA    <<-$0A,X                 ; 8B33 a616
        ADDA   #$10                     ; 8B35 8b10
        STA    pl_upper_y               ; 8B37 b73126
        STA    item_y                   ; 8B3A b73166
        LDD    #$0A02                   ; 8B3D cc0a02
        STA    <<-8,X                   ; 8B40 a718
        STB    pl_upper_code            ; 8B42 f73128
        LDA    #$04                     ; 8B45 8604
        STA    item_code                ; 8B47 b73168
        LDA    #$02                     ; 8B4A 8602
        STA    attack_source            ; 8B4C b73155
        JSR    attack_test_foot         ; 8B4F bd7910  hit test with the item sprite
        LDA    <<-$0C,X                 ; 8B52 a614
        LDB    <<-3,X                   ; 8B54 e61d
        BNE    loc_8B5F                 ; 8B56 2607
        ADDA   #$10                     ; 8B58 8b10
        STA    item_x                   ; 8B5A b73164
        BRA    loc_8BD7                 ; 8B5D 2078
loc_8B5F
        SUBA   #$10                     ; 8B5F 8010
        STA    item_x                   ; 8B61 b73164
        BRA    loc_8BD7                 ; 8B64 2071
loc_8B66
        LDA    <<9,X                    ; 8B66 a609
        CMPA   #$13                     ; 8B68 8113
        BLS    loc_8B8B                 ; 8B6A 231f
        LDA    <<-$0C,X                 ; 8B6C a614
        STA    item_x                   ; 8B6E b73164
        LDA    <<-$0A,X                 ; 8B71 a616
        ADDA   #$20                     ; 8B73 8b20
        STA    item_y                   ; 8B75 b73166
        LDD    #$0A02                   ; 8B78 cc0a02
        STA    <<-8,X                   ; 8B7B a718
        STB    pl_upper_code            ; 8B7D f73128
        LDA    #$02                     ; 8B80 8602
        STA    attack_source            ; 8B82 b73155
        JSR    attack_test_foot         ; 8B85 bd7910
        JMP    loc_8C33                 ; 8B88 7e8c33
loc_8B8B
        LDA    <<9,X                    ; 8B8B a609
        CMPA   #$10                     ; 8B8D 8110
        BLS    loc_8BA9                 ; 8B8F 2318
        LDD    #$3435                   ; 8B91 cc3435
        STA    <<-8,X                   ; 8B94 a718
        STB    pl_upper_code            ; 8B96 f73128
        LDA    <<-$0A,X                 ; 8B99 a616
        STA    pl_upper_y               ; 8B9B b73126
        ADDA   #$10                     ; 8B9E 8b10
        STA    item_y                   ; 8BA0 b73166
        LDA    <<-3,X                   ; 8BA3 a61d
        BNE    loc_8BCB                 ; 8BA5 2624
        BRA    loc_8BBD                 ; 8BA7 2014
loc_8BA9
        LDD    #$3C3D                   ; 8BA9 cc3c3d
        STA    <<-8,X                   ; 8BAC a718
        STB    pl_upper_code            ; 8BAE f73128
        LDA    <<-$0A,X                 ; 8BB1 a616
        STA    pl_upper_y               ; 8BB3 b73126
        STA    item_y                   ; 8BB6 b73166
        LDA    <<-3,X                   ; 8BB9 a61d
        BNE    loc_8BCB                 ; 8BBB 260e
loc_8BBD
        LDA    <<-$0C,X                 ; 8BBD a614
        ADDA   #$10                     ; 8BBF 8b10
        STA    pl_upper_x               ; 8BC1 b73124
        ADDA   #$10                     ; 8BC4 8b10
        STA    item_x                   ; 8BC6 b73164
        BRA    loc_8BD7                 ; 8BC9 200c
loc_8BCB
        LDA    <<-$0C,X                 ; 8BCB a614
        SUBA   #$10                     ; 8BCD 8010
        STA    pl_upper_x               ; 8BCF b73124
        SUBA   #$10                     ; 8BD2 8010
        STA    item_x                   ; 8BD4 b73164
loc_8BD7
        LDA    #$02                     ; 8BD7 8602
        STA    attack_source            ; 8BD9 b73155
        JSR    attack_test_foot         ; 8BDC bd7910
        LDA    <<9,X                    ; 8BDF a609
        BNE    loc_8C33                 ; 8BE1 2650
        CLR    <<5,X                    ; 8BE3 6f05
        LDA    <<-$0A,X                 ; 8BE5 a616
        STA    item_y                   ; 8BE7 b73166
        ADDA   #$10                     ; 8BEA 8b10
        STA    pl_upper_y               ; 8BEC b73126
        LDA    <<-$0C,X                 ; 8BEF a614
        STA    pl_upper_x               ; 8BF1 b73124
        LDB    <<-3,X                   ; 8BF4 e61d
        BNE    loc_8C04                 ; 8BF6 260c
        SUBA   #$10                     ; 8BF8 8010
        STA    item_x                   ; 8BFA b73164
        LDA    #$80                     ; 8BFD 8680
        STA    item_attr                ; 8BFF b73169
        BRA    loc_8C0E                 ; 8C02 200a
loc_8C04
        ADDA   #$10                     ; 8C04 8b10
        STA    item_x                   ; 8C06 b73164
        LDA    #$00                     ; 8C09 8600
        STA    item_attr                ; 8C0B b73169
loc_8C0E
        LDA    #$01                     ; 8C0E 8601
        STA    <<2,X                    ; 8C10 a702
        LDA    <<3,X                    ; 8C12 a603
        BNE    loc_8C26                 ; 8C14 2610
        LDD    #$0901                   ; 8C16 cc0901
        STA    <<-8,X                   ; 8C19 a718
        STB    pl_upper_code            ; 8C1B f73128
        CLRB                            ; 8C1E 5f
        STB    <<$0A,X                  ; 8C1F e70a
        STB    <<2,X                    ; 8C21 e702
        STB    <<8,X                    ; 8C23 e708
        RTS                             ; 8C25 39
loc_8C26
        LDD    #$0A02                   ; 8C26 cc0a02
        STA    <<-8,X                   ; 8C29 a718
        STB    pl_upper_code            ; 8C2B f73128
        LDA    #$04                     ; 8C2E 8604
        STB    item_code                ; 8C30 f73168
loc_8C33
        RTS                             ; 8C33 39

* ---- action 6 with item: swing (timer $0A); item type 1 is then thrown.
itm_swing
        LDA    <<$0A,X                  ; 8C34 a60a
        BNE    loc_8C5C                 ; 8C36 2624
        LDD    #$3F37                   ; 8C38 cc3f37
        STA    <<-8,X                   ; 8C3B a718
        STB    pl_upper_code            ; 8C3D f73128
        LDA    #$04                     ; 8C40 8604
        STA    item_code                ; 8C42 b73168
        LDA    #$0A                     ; 8C45 860a
        STA    <<9,X                    ; 8C47 a709
        LDA    #$06                     ; 8C49 8606
        STA    <<$0A,X                  ; 8C4B a70a
        LDA    <<-$0A,X                 ; 8C4D a616
        ADDA   #$10                     ; 8C4F 8b10
        STA    pl_upper_y               ; 8C51 b73126
        LDA    <<-$0C,X                 ; 8C54 a614
        STA    pl_upper_x               ; 8C56 b73124
        JSR    snd_sfx_0e               ; 8C59 bdaf0b
loc_8C5C
        DEC    <<9,X                    ; 8C5C 6a09
        LDA    <<9,X                    ; 8C5E a609
        CMPA   #$08                     ; 8C60 8108
        BLS    loc_8C6F                 ; 8C62 230b
        LDA    #$02                     ; 8C64 8602
        STA    attack_source            ; 8C66 b73155
        JSR    attack_test_foot         ; 8C69 bd7910
        JMP    loc_8CD5                 ; 8C6C 7e8cd5
loc_8C6F
        LDA    <<9,X                    ; 8C6F a609
        CMPA   #$05                     ; 8C71 8105
        BLS    loc_8C93                 ; 8C73 231e
        LDA    #$02                     ; 8C75 8602
        STA    attack_source            ; 8C77 b73155
        JSR    attack_test_foot         ; 8C7A bd7910
        LDD    #$3E36                   ; 8C7D cc3e36
        STA    <<-8,X                   ; 8C80 a718
        STB    pl_upper_code            ; 8C82 f73128
        LDA    <<-$0C,X                 ; 8C85 a614
        STA    item_x                   ; 8C87 b73164
        LDA    <<-$0A,X                 ; 8C8A a616
        ADDA   #$04                     ; 8C8C 8b04
        STA    item_y                   ; 8C8E b73166
        BRA    loc_8CD5                 ; 8C91 2042
loc_8C93
        LDD    #$3E36                   ; 8C93 cc3e36
        STA    <<-8,X                   ; 8C96 a718
        STB    pl_upper_code            ; 8C98 f73128
        LDA    <<-$0A,X                 ; 8C9B a616
        ADDA   #$08                     ; 8C9D 8b08
        STA    item_y                   ; 8C9F b73166
        LDA    <<-$0C,X                 ; 8CA2 a614
        LDB    <<-3,X                   ; 8CA4 e61d
        BNE    loc_8CAF                 ; 8CA6 2607
        ADDA   #$10                     ; 8CA8 8b10
        STA    item_x                   ; 8CAA b73164
        BRA    loc_8CB4                 ; 8CAD 2005
loc_8CAF
        SUBA   #$10                     ; 8CAF 8010
        STA    item_x                   ; 8CB1 b73164
loc_8CB4
        CLR    <tmp_51                  ; 8CB4 0f51
        LDA    #$02                     ; 8CB6 8602
        STA    attack_source            ; 8CB8 b73155
        JSR    attack_test_foot         ; 8CBB bd7910
        LDA    item_type                ; 8CBE b63175
        CMPA   #$01                     ; 8CC1 8101
        BNE    loc_8CD5                 ; 8CC3 2610
        CLR    <<-$0E,X                 ; 8CC5 6f12  throw: item leaves the player's hand
        CLR    <<9,X                    ; 8CC7 6f09
        CLR    <<$0A,X                  ; 8CC9 6f0a
        LDA    #$01                     ; 8CCB 8601
        STA    item_mode                ; 8CCD b73163  thrown
        LDA    #$05                     ; 8CD0 8605
        STA    item_phase               ; 8CD2 b7310f  item_phase 5
loc_8CD5
        RTS                             ; 8CD5 39

* ---- tumbling loses the carried item (item_phase 3), then continues as act_tumble.
itm_tumble
        CLR    <<-$0E,X                 ; 8CD6 6f12
        LDA    #$03                     ; 8CD8 8603
        STA    <<-1,X                   ; 8CDA a71f
        JMP    act_tumble               ; 8CDC 7e84d4

* ---- unreferenced item-carrying variant of act_tumble (preceded by a JMP, no reference found).
itm_tumble_unused
        LDA    <<-$0C,X                 ; 8CDF a614
        STA    pl_upper_x               ; 8CE1 b73124
        LDA    <<$0A,X                  ; 8CE4 a60a
        LBNE   itm_tumble_wait          ; 8CE6 102600d0
        LDA    #$01                     ; 8CEA 8601
        STA    <<3,X                    ; 8CEC a703
        STA    contact_lock             ; 8CEE b73032
        LDA    #$30                     ; 8CF1 8630
        STA    <<9,X                    ; 8CF3 a709
        LDA    <<-$0C,X                 ; 8CF5 a614
        SUBA   #$10                     ; 8CF7 8010
        STA    item_x                   ; 8CF9 b73164
        LDA    #$80                     ; 8CFC 8680
        STA    item_attr                ; 8CFE b73169
        LDA    pl_x                     ; 8D01 b63104
        ADDA   #$05                     ; 8D04 8b05
        STA    pl_upper_x               ; 8D06 b73124
        LDA    pl_x                     ; 8D09 b63104
        SUBA   #$05                     ; 8D0C 8005
        STA    pl_limb_x                ; 8D0E b73144
        LDA    pl_upper_y               ; 8D11 b63126
        SUBA   #$04                     ; 8D14 8004
        STA    pl_limb_y                ; 8D16 b73146
        LDA    #$80                     ; 8D19 8680
        STA    pl_body_attr             ; 8D1B b73109
        STA    pl_upper_attr            ; 8D1E b73129
        STA    pl_limb_attr             ; 8D21 b73149
        LDU    #player_anim_tbl         ; 8D24 cec1e3
        LDB    #$05                     ; 8D27 c605
        LDA    <<-3,X                   ; 8D29 a61d
        BEQ    loc_8D56                 ; 8D2B 2729
        LDA    <<-$0C,X                 ; 8D2D a614
        ADDA   #$10                     ; 8D2F 8b10
        STA    item_x                   ; 8D31 b73164
        LDA    #$00                     ; 8D34 8600
        STA    item_attr                ; 8D36 b73169
        LDA    pl_x                     ; 8D39 b63104
        SUBA   #$05                     ; 8D3C 8005
        STA    pl_upper_x               ; 8D3E b73124
        LDA    pl_x                     ; 8D41 b63104
        ADDA   #$05                     ; 8D44 8b05
        STA    pl_limb_x                ; 8D46 b73144
        LDA    #$00                     ; 8D49 8600
        STA    pl_body_attr             ; 8D4B b73109
        STA    pl_upper_attr            ; 8D4E b73129
        STA    pl_limb_attr             ; 8D51 b73149
        LDB    #$06                     ; 8D54 c606
loc_8D56
        LDX    #spr3140_ix              ; 8D56 8e3150
        JSR    start_anim_1sprite       ; 8D59 bd668d
        LDX    #pl_dead                 ; 8D5C 8e3110
        JSR    snd_sfx_03               ; 8D5F bdaedb
        INC    <<2,X                    ; 8D62 6c02
        LDA    #$08                     ; 8D64 8608
        STA    <<$0A,X                  ; 8D66 a70a
        BRA    itm_tumble_anim          ; 8D68 205f

itm_fall
        LDA    <<$0A,X                  ; 8D6A a60a
        BNE    itm_fall_move            ; 8D6C 2674
        LDD    #$0100                   ; 8D6E cc0100
        STD    <<$0C,X                  ; 8D71 ed0c
itm_fall_start
        CLR    pl_limb_on               ; 8D73 7f3140
        LDA    <<-$0C,X                 ; 8D76 a614
        STA    item_x                   ; 8D78 b73164
        STA    pl_upper_x               ; 8D7B b73124
        LDA    <<-$0A,X                 ; 8D7E a616
        ADDA   #$10                     ; 8D80 8b10
        STA    item_y                   ; 8D82 b73166
        LDD    #$0480                   ; 8D85 cc0480
        STD    item_code                ; 8D88 fd3168
        LDU    #player_anim_tbl         ; 8D8B cec1e3
        LDA    boss_state               ; 8D8E b632a1
        CMPA   #$09                     ; 8D91 8109
        BEQ    loc_8D99                 ; 8D93 2704
        LDB    #$04                     ; 8D95 c604
        BRA    loc_8D9B                 ; 8D97 2002
loc_8D99
        LDB    #$0D                     ; 8D99 c60d
loc_8D9B
        JSR    start_anim_2sprite       ; 8D9B bd6623
        LDA    #$09                     ; 8D9E 8609
        STA    <<$0A,X                  ; 8DA0 a70a
        BRA    itm_fall_move            ; 8DA2 203e
itm_fall_landed
        LDA    <<$0A,X                  ; 8DA4 a60a
        BNE    itm_tumble_wait          ; 8DA6 2612
        LDA    #$20                     ; 8DA8 8620
        STA    <<9,X                    ; 8DAA a709
        JSR    snd_sfx_05               ; 8DAC bdaec3
        INC    <<2,X                    ; 8DAF 6c02
        LDA    #$08                     ; 8DB1 8608
        STA    <<$0A,X                  ; 8DB3 a70a
        INC    <<-$0F,X                 ; 8DB5 6c11  landing damage
        JSR    damage_popup             ; 8DB7 bd7b0e
itm_tumble_wait
        LDA    <<-$0F,X                 ; 8DBA a611
        CMPA   #$04                     ; 8DBC 8104
        BNE    itm_tumble_anim          ; 8DBE 2609
        LDA    #$01                     ; 8DC0 8601
        STA    ,X                       ; 8DC2 a784
        CLR    <<$0A,X                  ; 8DC4 6f0a
        JMP    player_die_item          ; 8DC6 7e8f78
itm_tumble_anim
        LDX    #spr3140_ix              ; 8DC9 8e3150
        JSR    step_anim_1sprite        ; 8DCC bd6694
        LDX    #pl_dead                 ; 8DCF 8e3110
        DEC    <<9,X                    ; 8DD2 6a09
        LBNE   loc_8E60                 ; 8DD4 10260088
        LDA    <<2,X                    ; 8DD8 a602
        CMPA   #$02                     ; 8DDA 8102
        BEQ    itm_tumble_recovered     ; 8DDC 273d
        CLR    <<$0A,X                  ; 8DDE 6f0a
        BRA    itm_fall                 ; 8DE0 2088
itm_fall_move
        LDA    #$01                     ; 8DE2 8601
        STA    <<3,X                    ; 8DE4 a703
        LDD    <<-$0A,X                 ; 8DE6 ec16
        ADDD   <<$0C,X                  ; 8DE8 e30c
        STD    <<-$0A,X                 ; 8DEA ed16
        ADDD   #$1000                   ; 8DEC c31000
        STD    pl_upper_y               ; 8DEF fd3126
        STD    item_y                   ; 8DF2 fd3166
        LDD    <<$0C,X                  ; 8DF5 ec0c
        SUBD   #$0030                   ; 8DF7 830030
        STD    <<$0C,X                  ; 8DFA ed0c
        JSR    find_floor_for_object    ; 8DFC bdafd7
        BCC    loc_8E17                 ; 8DFF 2416
        LDB    <<$0B,X                  ; 8E01 e60b
        STB    ,-S                      ; 8E03 e7e2
        CMPA   ,S+                      ; 8E05 a1e0
        BHI    loc_8E17                 ; 8E07 220e
        STA    <<-$0A,X                 ; 8E09 a716
        ADDA   #$10                     ; 8E0B 8b10
        STA    pl_upper_y               ; 8E0D b73126
        STA    item_y                   ; 8E10 b73166
        CLR    <<$0A,X                  ; 8E13 6f0a
        BRA    itm_fall_landed          ; 8E15 208d
loc_8E17
        JSR    step_anim_2sprite        ; 8E17 bd662a
        RTS                             ; 8E1A 39
itm_tumble_recovered
        LDA    <<-$0C,X                 ; 8E1B a614
        LDY    #$0980                   ; 8E1D 108e0980
        LDU    #$0180                   ; 8E21 ce0180
        LDB    <<-3,X                   ; 8E24 e61d
        BEQ    loc_8E33                 ; 8E26 270b
        ADDA   #$10                     ; 8E28 8b10
        LDY    #$0900                   ; 8E2A 108e0900
        LDU    #$0100                   ; 8E2E ce0100
        BRA    loc_8E35                 ; 8E31 2002
loc_8E33
        SUBA   #$10                     ; 8E33 8010
loc_8E35
        STA    item_x                   ; 8E35 b73164
        STA    <<6,X                    ; 8E38 a706
        STY    <<-8,X                   ; 8E3A 10af18
        STU    pl_upper_code            ; 8E3D ff3128
        LDA    <<-$0A,X                 ; 8E40 a616
        STA    item_y                   ; 8E42 b73166
        CLRB                            ; 8E45 5f
        STB    <<$0A,X                  ; 8E46 e70a
        STB    <<2,X                    ; 8E48 e702
        STB    <<3,X                    ; 8E4A e703
        STB    <<9,X                    ; 8E4C e709
        STB    <<4,X                    ; 8E4E e704
        STB    <<5,X                    ; 8E50 e705
        STB    pl_hit_by_shot           ; 8E52 f7315d
        STB    pl_hit_event             ; 8E55 f73132
        STB    cleared_3034             ; 8E58 f73034
        LDA    #$20                     ; 8E5B 8620
        STA    pl_hit_grace             ; 8E5D b73158
loc_8E60
        RTS                             ; 8E60 39

* ---- player_take_hit for a held item (item_mode 2 uses the normal path).
player_take_hit_item
        LDA    item_mode                ; 8E61 b63163
        CMPA   #$02                     ; 8E64 8102
        BNE    loc_8E6B                 ; 8E66 2603
        JMP    loc_8644                 ; 8E68 7e8644
loc_8E6B
        LDX    #pl_dead                 ; 8E6B 8e3110
        LDA    pl_hit_by_shot           ; 8E6E b6315d
        BEQ    itm_take_hit_check       ; 8E71 270f
        JSR    snd_sfx_14               ; 8E73 bdaf35
        LDD    #$0280                   ; 8E76 cc0280
        STD    <<$0C,X                  ; 8E79 ed0c
        LDA    #$01                     ; 8E7B 8601
        STA    <<2,X                    ; 8E7D a702
        JMP    itm_fall_start           ; 8E7F 7e8d73
itm_take_hit_check
        LDA    <<-$0F,X                 ; 8E82 a611
        CMPA   #$03                     ; 8E84 8103
        LBEQ   player_die_item          ; 8E86 102700ee
        LDA    <<$0A,X                  ; 8E8A a60a
        BNE    itm_hit_stagger          ; 8E8C 2620
        LDA    #$10                     ; 8E8E 8610
        STA    <<9,X                    ; 8E90 a709
        STA    item_on                  ; 8E92 b73160
        CLR    pl_limb_on               ; 8E95 7f3140
        LDD    #$1F17                   ; 8E98 cc1f17
        STA    <<-8,X                   ; 8E9B a718
        STB    pl_upper_code            ; 8E9D f73128
        JSR    snd_sfx_0a               ; 8EA0 bdaee7
        INC    <<-$0F,X                 ; 8EA3 6c11
        LDA    #$0A                     ; 8EA5 860a
        STA    <<$0A,X                  ; 8EA7 a70a
        STA    <<3,X                    ; 8EA9 a703
        JSR    damage_popup             ; 8EAB bd7b0e

itm_hit_stagger
        LDA    <<9,X                    ; 8EAE a609
        CMPA   #$08                     ; 8EB0 8108
        BCS    itm_stagger_tick         ; 8EB2 2577
        LDA    hurry_active             ; 8EB4 b63068
        BNE    loc_8EBE                 ; 8EB7 2605
        LDA    <<-$0C,X                 ; 8EB9 a614
        STA    spr33E0_x                ; 8EBB b733e4
loc_8EBE
        LDA    <<1,X                    ; 8EBE a601
        BNE    itm_knock_left           ; 8EC0 262d
itm_knock_right
        CLRA                            ; 8EC2 4f
        STA    <<-3,X                   ; 8EC3 a71d
        STA    <<1,X                    ; 8EC5 a701
        LDD    <<-$0C,X                 ; 8EC7 ec14
        STA    <camera_target_x         ; 8EC9 97d2
        CMPA   #$E7                     ; 8ECB 81e7
        BHI    itm_knock_left           ; 8ECD 2220
        ADDD   #$0300                   ; 8ECF c30300
        STD    <<-$0C,X                 ; 8ED2 ed14
        ADDA   #$08                     ; 8ED4 8b08
        STD    pl_upper_x               ; 8ED6 fd3124
        SUBA   #$10                     ; 8ED9 8010
        STD    item_x                   ; 8EDB fd3164
        LDA    <<-$0A,X                 ; 8EDE a616
        STA    item_y                   ; 8EE0 b73166
        LDA    #$80                     ; 8EE3 8680
        STA    <<-7,X                   ; 8EE5 a719
        STA    pl_upper_attr            ; 8EE7 b73129
        STA    pl_limb_attr             ; 8EEA b73149
        BRA    loc_8F1A                 ; 8EED 202b
itm_knock_left
        LDA    #$02                     ; 8EEF 8602
        STA    <<-3,X                   ; 8EF1 a71d
        STA    <<1,X                    ; 8EF3 a701
        LDD    <<-$0C,X                 ; 8EF5 ec14
        STA    <camera_target_x         ; 8EF7 97d2
        CMPA   #$18                     ; 8EF9 8118
        BCS    itm_knock_right          ; 8EFB 25c5
        SUBD   #$0300                   ; 8EFD 830300
        STD    <<-$0C,X                 ; 8F00 ed14
        SUBA   #$08                     ; 8F02 8008
        STD    pl_upper_x               ; 8F04 fd3124
        SUBA   #$10                     ; 8F07 8010
        STD    item_x                   ; 8F09 fd3164
        LDA    <<-$0A,X                 ; 8F0C a616
        STA    item_y                   ; 8F0E b73166
        CLRA                            ; 8F11 4f
        STA    <<-7,X                   ; 8F12 a719
        STA    pl_upper_attr            ; 8F14 b73129
        STA    pl_limb_attr             ; 8F17 b73149
loc_8F1A
        JSR    find_floor_for_object    ; 8F1A bdafd7
        BCS    itm_stagger_tick         ; 8F1D 250c
        CLRB                            ; 8F1F 5f
        STB    <<$0A,X                  ; 8F20 e70a
        STB    <<6,X                    ; 8F22 e706
        STB    <<9,X                    ; 8F24 e709
        STB    <<1,X                    ; 8F26 e701
        JMP    itm_tumble               ; 8F28 7e8cd6
itm_stagger_tick
        DEC    <<9,X                    ; 8F2B 6a09
        LDA    <<9,X                    ; 8F2D a609
        CMPA   #$08                     ; 8F2F 8108
        BHI    loc_8F77                 ; 8F31 2244
        LDA    <frame_count_lo          ; 8F33 9620
        ANDA   #$04                     ; 8F35 8404
        BEQ    loc_8F44                 ; 8F37 270b
        LDB    #$80                     ; 8F39 c680
        LDA    <<-$0C,X                 ; 8F3B a614
        ADDA   #$08                     ; 8F3D 8b08
        STA    pl_upper_x               ; 8F3F b73124
        BRA    loc_8F4D                 ; 8F42 2009
loc_8F44
        LDB    #$00                     ; 8F44 c600
        LDA    <<-$0C,X                 ; 8F46 a614
        SUBA   #$08                     ; 8F48 8008
        STA    pl_upper_x               ; 8F4A b73124
loc_8F4D
        STB    <<-7,X                   ; 8F4D e719
        STB    pl_upper_attr            ; 8F4F f73129
        LDA    <<9,X                    ; 8F52 a609
        BNE    loc_8F77                 ; 8F54 2621
        LDD    #$0F07                   ; 8F56 cc0f07
        STA    <<-8,X                   ; 8F59 a718
        STB    pl_upper_code            ; 8F5B f73128
        LDA    <<-$0C,X                 ; 8F5E a614
        STA    pl_upper_x               ; 8F60 b73124
        STA    <<6,X                    ; 8F63 a706
        CLRA                            ; 8F65 4f
        STA    <<$0A,X                  ; 8F66 a70a
        STA    <<9,X                    ; 8F68 a709
        STA    <<3,X                    ; 8F6A a703
        STA    <<1,X                    ; 8F6C a701
        STA    <<4,X                    ; 8F6E a704
        STA    <<5,X                    ; 8F70 a705
        LDA    #$20                     ; 8F72 8620
        STA    pl_hit_grace             ; 8F74 b73158
loc_8F77
        RTS                             ; 8F77 39
player_die_item
        LDD    #$0100                   ; 8F78 cc0100
        STA    <round_end_flag          ; 8F7B 97c2
        LDA    <boss_round              ; 8F7D 9698
        CMPA   #$02                     ; 8F7F 8102
        BNE    loc_8F85                 ; 8F81 2602
        STB    <boss_round              ; 8F83 d798
loc_8F85
        CLRA                            ; 8F85 4f
        STA    item_on                  ; 8F86 b73160
        STA    contact_lock             ; 8F89 b73032
        RTS                             ; 8F8C 39
        JMP    player_take_hit_item     ; 8F8D 7e8e61  unreachable (no reference found)
        BRA    player_die_item          ; 8F90 20e6  unreachable (no reference found)
