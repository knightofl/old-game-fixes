* game_flow - starts at $6700

* ---- sub_state 0: new game
game_setup
        LDA    <sub_phase               ; 6700 960b
        LSLA                            ; 6702 48
        LDY    #game_init_tbl           ; 6703 108ebda9
        JMP    [A,Y]                    ; 6707 6eb6

* ---- Clear work RAM and both player blocks, load lives, difficulty, enemy count and extra-life score
setup_new_game_vars
        JSR    clear_work_ram           ; 6709 bd6c0c
        JSR    clear_player_data        ; 670C bd6e19
        LDD    #$0400                   ; 670F cc0400  zero both players' scores
        LDX    #score                   ; 6712 8e2a81
        LDY    #other_player_score      ; 6715 108e2bc9
        JSR    fill_two_buffers         ; 6719 bd6e2e
        LDA    <start_difficulty        ; 671C 9644  difficulty for player 1 and the waiting player
        TFR    A,B                      ; 671E 1f89
        STD    <difficulty_level        ; 6720 dd7b
        STD    other_difficulty         ; 6722 fd2bc3
        LDA    <start_lives             ; 6725 9640
        STA    <lives                   ; 6727 9778
        STA    other_player_data        ; 6729 b72bc0
        LDA    #$0F                     ; 672C 860f  15 enemies for the first stage
        STA    <enemies_left            ; 672E 9787
        STA    other_enemies_left       ; 6730 b72bcf
        LDX    #extend_first            ; 6733 8e2a49  first extra-life score (3 bytes)
        LDU    #next_extend_score       ; 6736 ce2a7e
        LDY    #other_next_extend       ; 6739 108e2bc6
        CLR    <<-1,U                   ; 673D 6f5f
        CLR    <<-1,Y                   ; 673F 6f3f
        LDD    ,X++                     ; 6741 ec81
        STD    ,U++                     ; 6743 edc1
        STD    ,Y++                     ; 6745 eda1
        LDB    ,X                       ; 6747 e684
        STB    ,U                       ; 6749 e7c4
        STB    ,Y                       ; 674B e7a4
        CLR    <cur_player              ; 674D 0f1c
        CLR    <stage_phase             ; 674F 0f9a
        CLR    <boss_round              ; 6751 0f98
        INC    <sub_phase               ; 6753 0c0b
        RTS                             ; 6755 39

setup_clear_screen
        INC    <screen_busy             ; 6756 0c6a
        INC    <sub_phase               ; 6758 0c0b
        LDD    #$0000                   ; 675A cc0000
        JMP    post_task                ; 675D 7e65f2
        RTS                             ; 6760 39  unreachable

setup_start_jingle
        TST    <screen_busy             ; 6761 0d6a
        BNE    loc_676C                 ; 6763 2607
        JSR    snd_music_09             ; 6765 bdaf47
        INC    <sub_state               ; 6768 0c08
        CLR    <sub_phase               ; 676A 0f0b
loc_676C
        RTS                             ; 676C 39

* ---- sub_state 1: clear the screen and set screen orientation for the player in turn
game_player_change
        LDA    <sub_phase               ; 676D 960b
        LSLA                            ; 676F 48
        LDY    #player_start_tbl        ; 6770 108ebdaf
        JMP    [A,Y]                    ; 6774 6eb6

change_clear_screen
        LDA    #$01                     ; 6776 8601
        STA    <screen_busy             ; 6778 976a
        LDD    #$0000                   ; 677A cc0000
        JSR    post_task                ; 677D bd65f2
        INC    <sub_phase               ; 6780 0c0b
        RTS                             ; 6782 39

change_set_orientation
        TST    <screen_busy             ; 6783 0d6a
        BNE    loc_679D                 ; 6785 2616
        LDB    <ctrl_shadow             ; 6787 d61a
        ANDB   #$FE                     ; 6789 c4fe
        LDA    <cur_player              ; 678B 961c  flip for player 2 on a cocktail cabinet
        ANDA   <cocktail_flag           ; 678D 9443
        BEQ    loc_6795                 ; 678F 2704
        LDB    <ctrl_shadow             ; 6791 d61a
        ORB    #$01                     ; 6793 ca01
loc_6795
        JSR    apply_flip_dip           ; 6795 bd6350
        INC    pl_walk_start            ; 6798 7c3116
        INC    <sub_phase               ; 679B 0c0b
loc_679D
        RTS                             ; 679D 39

change_done
        INC    <sub_state               ; 679E 0c08
        CLR    <sub_phase               ; 67A0 0f0b
        CLR    <sub_step                ; 67A2 0f0e
        RTS                             ; 67A4 39

* ---- sub_state 2: "START" message, music, stage setup and drawing
game_stage_intro
        LDA    <sub_phase               ; 67A5 960b
        LDY    #stage_intro_tbl         ; 67A7 108ebdb5
        LSLA                            ; 67AB 48
        JMP    [A,Y]                    ; 67AC 6eb6

intro_show_start
        LDA    <stage_in_loop           ; 67AE 9679
        LSLA                            ; 67B0 48
        STA    <stage_x2                ; 67B1 97b9
        INC    <sub_phase               ; 67B3 0c0b
        LDD    #$0038                   ; 67B5 cc0038
        STD    <camera_x                ; 67B8 ddd0  reset camera
        LDD    #$80FF                   ; 67BA cc80ff
        STA    <camera_target_x         ; 67BD 97d2
        STB    IO_SCROLL                ; 67BF f72000
        STB    <scroll_y                ; 67C2 d7d4
        LDD    #$0200                   ; 67C4 cc0200
        JSR    post_task                ; 67C7 bd65f2
        LDD    #$010B                   ; 67CA cc010b  string 11: "START"
        JSR    post_task                ; 67CD bd65f2
        LDA    #$C0                     ; 67D0 86c0
        TST    <intro_done              ; 67D2 0d99  shorter wait after the first time
        BEQ    loc_67D8                 ; 67D4 2702
        LDA    #$60                     ; 67D6 8660
loc_67D8
        STA    <state_timer             ; 67D8 9706
        LDX    #stage_intro_task_list   ; 67DA 8ebdbf  show lives
        JSR    post_task_list           ; 67DD bd6605
        TST    <two_player_game         ; 67E0 0d1d  two-player game: print "PLAYER ONE" / "PLAYER TWO"
        BEQ    loc_67F1                 ; 67E2 270d
        LDD    #$0100                   ; 67E4 cc0100
        TST    <cur_player              ; 67E7 0d1c
        BEQ    loc_67EE                 ; 67E9 2703
        LDD    #$0101                   ; 67EB cc0101
loc_67EE
        JMP    post_task                ; 67EE 7e65f2
loc_67F1
        RTS                             ; 67F1 39

intro_wait
        DEC    <state_timer             ; 67F2 0a06
        BNE    loc_67FA                 ; 67F4 2604
        BSR    play_stage_music         ; 67F6 8d03
        INC    <sub_phase               ; 67F8 0c0b
loc_67FA
        RTS                             ; 67FA 39

* ---- Sound request selected by stage (table $BDC4), credited game only
play_stage_music
        LDB    <game_active             ; 67FB d61e
        BEQ    loc_6807                 ; 67FD 2708
        LDB    <stage_x2                ; 67FF d6b9
        LDY    #stage_start_sound_tbl   ; 6801 108ebdc4
        JSR    [B,Y]                    ; 6805 adb5
loc_6807
        RTS                             ; 6807 39

intro_setup_stage
        CLR    <round_end_flag          ; 6808 0fc2
        LDA    work_vars                ; 680A b63030
        ANDA   #$FE                     ; 680D 84fe
        STA    work_vars                ; 680F b73030
        CLR    contact_lock             ; 6812 7f3032
        CLR    cleared_3034             ; 6815 7f3034
        LDA    <stage_in_loop           ; 6818 9679
        LDU    #stage_palette_tbl       ; 681A cebdce  palette bank per stage
        LDA    A,U                      ; 681D a6c6
        STA    IO_PALBANK               ; 681F b71800
        JSR    init_stage_objects       ; 6822 bd7495  stage objects and timer
        INC    <sub_phase               ; 6825 0c0b
        RTS                             ; 6827 39

intro_queue_stage_draw
        INC    <sub_phase               ; 6828 0c0b
        LDA    #$01                     ; 682A 8601
        STA    <screen_busy             ; 682C 976a
        LDX    #stage_draw_task_list    ; 682E 8ebdd3  tasks: draw stage, lives, step number
        JSR    post_task_list           ; 6831 bd6605
        RTS                             ; 6834 39

intro_wait_draw
        TST    <screen_busy             ; 6835 0d6a
        BNE    loc_683D                 ; 6837 2604
        INC    <sub_state               ; 6839 0c08
        CLR    <sub_phase               ; 683B 0f0b
loc_683D
        RTS                             ; 683D 39

* ---- sub_state 3: place the player, start the entrance countdown, reset frame_count
game_round_init
        CLR    <blink_count             ; 683E 0f07
        JSR    init_player_object       ; 6840 bd746b
        LDA    #$30                     ; 6843 8630
        STA    <intro_timer             ; 6845 9709
        INC    <sub_state               ; 6847 0c08
        CLR    <sub_phase               ; 6849 0f0b
        CLR    <frame_count             ; 684B 0f1f
        CLR    <frame_count_lo          ; 684D 0f20
        RTS                             ; 684F 39

* ---- sub_state 4: entrance, then per frame: input, player, enemies, camera, sprites
game_play
        LDA    <intro_done              ; 6850 9699
        BEQ    loc_6872                 ; 6852 271e
        LDA    <midstage_timer          ; 6854 96c8  boss entrance (run_boss_intro) replaces normal play while midstage_timer is non-zero (set at $9A2D when the first wave is gone)
        BNE    loc_68B1                 ; 6856 2659
        JSR    read_player_input        ; 6858 bd6e7b  read controls
        JSR    player_frame_extra       ; 685B bd7613  player update
        JSR    update_stage_hazards     ; 685E bdafa1  enemies, items and timer
        JSR    update_round_timers      ; 6861 bd8ff6
        JSR    scroll_camera            ; 6864 bd68df
        JSR    redraw_edge_column       ; 6867 bd69ae
loc_686A
        BSR    demo_overlay_sprites     ; 686A 8d14
loc_686C
        JSR    get_sprite_flip          ; 686C bd8f92
        JMP    build_sprite_buffer      ; 686F 7e8fa1
loc_6872
        DEC    <intro_timer             ; 6872 0a09  entrance phase
        BEQ    loc_687A                 ; 6874 2704
        BSR    player_entrance_jump     ; 6876 8d3e
        BRA    loc_686A                 ; 6878 20f0
loc_687A
        INC    <intro_done              ; 687A 0c99
        INC    pl_walk_start            ; 687C 7c3116
        RTS                             ; 687F 39

* ---- Demo only: build a blinking two-sprite overlay in objects 20 and 21
demo_overlay_sprites
        LDA    <game_active             ; 6880 961e
        BNE    loc_68B0                 ; 6882 262c
        LDX    #spr3380_ix              ; 6884 8e3390
        LDA    <frame_count_lo          ; 6887 9620
        ANDA   #$10                     ; 6889 8410
        STA    <<-$10,X                 ; 688B a710
        STA    <$10,X                   ; 688D a78810
        LDD    #$7787                   ; 6890 cc7787
        STA    <<-$0C,X                 ; 6893 a714
        STB    <$14,X                   ; 6895 e78814
        LDA    #$90                     ; 6898 8690
        STA    <<-$0A,X                 ; 689A a716
        STA    <$16,X                   ; 689C a78816
        LDD    #$5C80                   ; 689F cc5c80
        STD    <<-8,X                   ; 68A2 ed18
        LDA    #$5D                     ; 68A4 865d
        STD    <$18,X                   ; 68A6 ed8818
        LDA    #$FF                     ; 68A9 86ff
        STA    <<8,X                    ; 68AB a708
        STA    <$28,X                   ; 68AD a78828
loc_68B0
        RTS                             ; 68B0 39
loc_68B1
        JSR    run_boss_intro           ; 68B1 bda620
        BRA    loc_686C                 ; 68B4 20b6

* ---- Start and continue the player's jump-in using the player jump handler at $83E7
player_entrance_jump
        LDX    #pl_dead                 ; 68B6 8e3110
        LDA    <<$0A,X                  ; 68B9 a60a
        BNE    loc_68CA                 ; 68BB 260d
        LDD    #$0300                   ; 68BD cc0300
        STD    <<$0C,X                  ; 68C0 ed0c
        LDA    <<-$0A,X                 ; 68C2 a616
        STA    <<$0B,X                  ; 68C4 a70b
        LDA    #$01                     ; 68C6 8601
        STA    <<5,X                    ; 68C8 a705
loc_68CA
        JSR    act_kick                 ; 68CA bd83e7
        RTS                             ; 68CD 39

* ---- Switch to sub_state 6 (death), play its sound, set a $20-frame delay
start_player_death
        LDA    #$06                     ; 68CE 8606
        STA    <sub_state               ; 68D0 9708
        CLR    <sub_phase               ; 68D2 0f0b
        CLR    <sub_step                ; 68D4 0f0e
        JSR    snd_sfx_0a               ; 68D6 bdaee7
        LDD    #$2030                   ; 68D9 cc2030
        STA    <state_timer             ; 68DC 9706
        RTS                             ; 68DE 39

* ---- Follow the player: compute the shift, move scroll register and all 24 objects
scroll_camera
        CLR    <tmp_50                  ; 68DF 0f50
        JSR    compute_scroll_delta     ; 68E1 bd6936
        BSR    apply_scroll             ; 68E4 8d28
        LDX    #pl_dead                 ; 68E6 8e3110
        LDA    #$18                     ; 68E9 8618
loc_68EB
        LDB    <<-$0C,X                 ; 68EB e614  shift every object's x by scroll_delta
        ADDB   <scroll_delta            ; 68ED dbd3
        STB    <<-$0C,X                 ; 68EF e714
        LEAX   <$20,X                   ; 68F1 308820
        DECA                            ; 68F4 4a
        BNE    loc_68EB                 ; 68F5 26f4
        LDA    hurry_active             ; 68F7 b63068  during the time warning objects 20..23 are moved back (stay fixed on screen)
        BEQ    loc_690D                 ; 68FA 2711
        LDX    #spr3380_ix              ; 68FC 8e3390
        LDA    #$04                     ; 68FF 8604
loc_6901
        LDB    <<-$0C,X                 ; 6901 e614
        SUBB   <scroll_delta            ; 6903 d0d3
        STB    <<-$0C,X                 ; 6905 e714
        LEAX   <$20,X                   ; 6907 308820
        DECA                            ; 690A 4a
        BNE    loc_6901                 ; 690B 26f4
loc_690D
        RTS                             ; 690D 39

* ---- Step the scroll register and view_pos one pixel per unit of tmp_51
apply_scroll
        LDA    <scroll_delta            ; 690E 96d3
        BEQ    loc_6935                 ; 6910 2723
        LDA    <scroll_dir              ; 6912 96d5
        BNE    loc_6926                 ; 6914 2610
loc_6916
        DEC    <scroll_y                ; 6916 0ad4
        LDA    <scroll_y                ; 6918 96d4
        LDD    <camera_x                ; 691A dcd0
        ADDD   #$0001                   ; 691C c30001
        STD    <camera_x                ; 691F ddd0
        DEC    <tmp_51                  ; 6921 0a51
        BNE    loc_6916                 ; 6923 26f1
        RTS                             ; 6925 39
loc_6926
        INC    <scroll_y                ; 6926 0cd4
        LDA    <scroll_y                ; 6928 96d4
        LDD    <camera_x                ; 692A dcd0
        SUBD   #$0001                   ; 692C 830001
        STD    <camera_x                ; 692F ddd0
        DEC    <tmp_51                  ; 6931 0a51
        BNE    loc_6926                 ; 6933 26f1
loc_6935
        RTS                             ; 6935 39

* ---- Signed shift that brings player x to camera_target_x, limited so view_pos stays in 0..$70
compute_scroll_delta
        LDX    #pl_dead                 ; 6936 8e3110
        LDA    <camera_target_x         ; 6939 96d2
        CMPA   <<-$0C,X                 ; 693B a114
        BEQ    loc_6968                 ; 693D 2729
        LDB    #$01                     ; 693F c601
        SUBA   <<-$0C,X                 ; 6941 a014
        BCC    loc_6947                 ; 6943 2402
        CLRB                            ; 6945 5f
        NEGA                            ; 6946 40
loc_6947
        STA    <tmp_51                  ; 6947 9751
        STB    <scroll_dir              ; 6949 d7d5
        TSTB                            ; 694B 5d
        BNE    loc_6984                 ; 694C 2636
        LDD    <camera_x                ; 694E dcd0
        BEQ    loc_696B                 ; 6950 2719
        CMPD   #$0070                   ; 6952 10830070  right limit of the stage view
        BCC    loc_6968                 ; 6956 2410
        LDD    <camera_x                ; 6958 dcd0
        ADDD   <tmp_50                  ; 695A d350
        CMPD   #$0070                   ; 695C 10830070
        BHI    loc_6979                 ; 6960 2217
        LDA    <tmp_51                  ; 6962 9651
        NEGA                            ; 6964 40
        STA    <scroll_delta            ; 6965 97d3
        RTS                             ; 6967 39
loc_6968
        CLR    <scroll_delta            ; 6968 0fd3
        RTS                             ; 696A 39
loc_696B
        LDA    <<-$0C,X                 ; 696B a614
        CMPA   #$80                     ; 696D 8180
        BLS    loc_6968                 ; 696F 23f7
        SUBA   #$80                     ; 6971 8080
        STA    <tmp_51                  ; 6973 9751
        NEGA                            ; 6975 40
        STA    <scroll_delta            ; 6976 97d3
        RTS                             ; 6978 39
loc_6979
        LDD    #$0070                   ; 6979 cc0070
        SUBD   <camera_x                ; 697C 93d0
        STB    <tmp_51                  ; 697E d751
        NEGB                            ; 6980 50
        STB    <scroll_delta            ; 6981 d7d3
        RTS                             ; 6983 39
loc_6984
        LDD    <camera_x                ; 6984 dcd0
        BEQ    loc_6968                 ; 6986 27e0
        CMPD   #$0070                   ; 6988 10830070
        BEQ    loc_6999                 ; 698C 270b
        LDD    <camera_x                ; 698E dcd0
        SUBD   <tmp_50                  ; 6990 9350
        BCS    loc_69A7                 ; 6992 2513
        LDA    <tmp_51                  ; 6994 9651
        STA    <scroll_delta            ; 6996 97d3
        RTS                             ; 6998 39
loc_6999
        LDA    <<-$0C,X                 ; 6999 a614
        CMPA   #$80                     ; 699B 8180
        BCC    loc_6968                 ; 699D 24c9
        SUBA   #$80                     ; 699F 8080
        NEGA                            ; 69A1 40
        STA    <tmp_51                  ; 69A2 9751
        STA    <scroll_delta            ; 69A4 97d3
        RTS                             ; 69A6 39
loc_69A7
        LDD    <camera_x                ; 69A7 dcd0
        STB    <tmp_51                  ; 69A9 d751
        STB    <scroll_delta            ; 69AB d7d3
        RTS                             ; 69AD 39

* ---- Redraw the tile column at the screen edge; side chosen by the player facing byte $310D (0 = right, 2 = left)
redraw_edge_column
        LDA    pl_facing                ; 69AE b6310d
        BEQ    loc_69B8                 ; 69B1 2705
        CMPA   #$02                     ; 69B3 8102
        BEQ    redraw_other_edge_column ; 69B5 276a
        RTS                             ; 69B7 39
loc_69B8
        LDX    #scroll_row_vram_tbl     ; 69B8 8ebdda  one edge: column at view_pos + $E8 pixels
        LDB    <camera_x_lo             ; 69BB d6d1  video address of the column from view_pos / 8
        LSRB                            ; 69BD 54
        LSRB                            ; 69BE 54
        ANDB   #$FE                     ; 69BF c4fe
        LDX    B,X                      ; 69C1 ae85
        CLRA                            ; 69C3 4f
        LDB    <camera_x_lo             ; 69C4 d6d1
        ADDD   #$00E8                   ; 69C6 c300e8
        LSRA                            ; 69C9 44
        RORB                            ; 69CA 56
        LSRA                            ; 69CB 44
        RORB                            ; 69CC 56
        LSRA                            ; 69CD 44
        RORB                            ; 69CE 56
        STB    <tmp_52                  ; 69CF d752
        CMPB   #$29                     ; 69D1 c129
        BHI    loc_6A20                 ; 69D3 224b
        SUBB   #$29                     ; 69D5 c029
        NEGB                            ; 69D7 50
loc_69D8
        LDU    #stage_map_end_tbl       ; 69D8 cec62b
        BSR    draw_map_column          ; 69DB 8d18
        LEAX   >-$41B,X                 ; 69DD 3089fbe5
        LDU    #stage_overlay_tbl       ; 69E1 cedc5d
        LDA    <stage_x2                ; 69E4 96b9
        LDU    A,U                      ; 69E6 eec6
        LDB    <tmp_52                  ; 69E8 d652
        LSLB                            ; 69EA 58
        LDY    B,U                      ; 69EB 10aec5
        LDB    <tmp_50                  ; 69EE d650
        EORB   #$20                     ; 69F0 c820
        JMP    patch_cell_attrs         ; 69F2 7e72cc

* ---- Copy one 27-tile column of the current stage map (table $C62B) to video RAM at X
draw_map_column
        LDA    <stage_x2                ; 69F5 96b9
        ADDA   #$02                     ; 69F7 8b02
        LDU    A,U                      ; 69F9 eec6
        LDA    #$1B                     ; 69FB 861b
        MUL                             ; 69FD 3d
        COMA                            ; 69FE 43
        COMB                            ; 69FF 53
        ADDD   #$0001                   ; 6A00 c30001
        LEAU   D,U                      ; 6A03 33cb
        LDY    #stage_tile_attr_tbl     ; 6A05 108ec0c9
        LDA    <stage_x2                ; 6A09 96b9
        LSRA                            ; 6A0B 44
        LDA    A,Y                      ; 6A0C a6a6
        STA    <tmp_50                  ; 6A0E 9750
        LDB    #$1B                     ; 6A10 c61b
        STB    <tmp_55                  ; 6A12 d755
loc_6A14
        STA    >-$400,X                 ; 6A14 a789fc00
        LDB    ,-U                      ; 6A18 e6c2
        STB    ,X+                      ; 6A1A e780
        DEC    <tmp_55                  ; 6A1C 0a55
        BNE    loc_6A14                 ; 6A1E 26f4
loc_6A20
        RTS                             ; 6A20 39
redraw_other_edge_column
        LDX    #scroll_row_vram_next    ; 6A21 8ebddc
        LDB    <camera_x_lo             ; 6A24 d6d1
        LSRB                            ; 6A26 54
        LSRB                            ; 6A27 54
        ANDB   #$FE                     ; 6A28 c4fe
        LDX    B,X                      ; 6A2A ae85
        LDB    <camera_x_lo             ; 6A2C d6d1
        LSRB                            ; 6A2E 54
        LSRB                            ; 6A2F 54
        LSRB                            ; 6A30 54
        SUBB   #$02                     ; 6A31 c002
        STB    <tmp_52                  ; 6A33 d752
        BCS    loc_6A20                 ; 6A35 25e9
        SUBB   #$29                     ; 6A37 c029
        NEGB                            ; 6A39 50
        BRA    loc_69D8                 ; 6A3A 209c

* ---- sub_state 5
game_stage_clear
        LDA    <sub_phase               ; 6A3C 960b
        LSLA                            ; 6A3E 48
        LDY    #stage_clear_tbl         ; 6A3F 108ebdfa
        JSR    [A,Y]                    ; 6A43 adb6
        JSR    get_sprite_flip          ; 6A45 bd8f92
        JMP    build_sprite_buffer      ; 6A48 7e8fa1

clear_raise_difficulty
        LDU    #hit_dir_unused          ; 6A4B ce2a88
        LDD    #$0009                   ; 6A4E cc0009
loc_6A51
        STA    ,U+                      ; 6A51 a7c0
        DECB                            ; 6A53 5a
        BNE    loc_6A51                 ; 6A54 26fb
        LDB    <difficulty_level        ; 6A56 d67b
        INCB                            ; 6A58 5c
        CMPB   #$1F                     ; 6A59 c11f
        BLS    loc_6A5F                 ; 6A5B 2302
        LDB    #$1F                     ; 6A5D c61f
loc_6A5F
        STB    <difficulty_level        ; 6A5F d77b
        STB    <difficulty              ; 6A61 d77c
        INC    <sub_phase               ; 6A63 0c0b
        RTS                             ; 6A65 39

clear_wait_exit
        LDA    pl_airborne              ; 6A66 b63113  let the player finish the current movement first
        BEQ    loc_6A77                 ; 6A69 270c
        JSR    player_update            ; 6A6B bd761c
        JSR    update_enemies           ; 6A6E bd90af
        JSR    scroll_camera            ; 6A71 bd68df
        JMP    redraw_edge_column       ; 6A74 7e69ae
loc_6A77
        LDA    pl_body_attr             ; 6A77 b63109
        ANDA   #$FC                     ; 6A7A 84fc
        STA    pl_body_attr             ; 6A7C b73109
        LDA    clear_timer              ; 6A7F b63031
        CMPA   #$01                     ; 6A82 8101
        BEQ    loc_6A89                 ; 6A84 2703
        JMP    round_clear_sequence     ; 6A86 7e7b38  run the exit sequence until clear_timer ($3031) reaches 1
loc_6A89
        CLR    clear_timer              ; 6A89 7f3031
        CLR    contact_lock             ; 6A8C 7f3032
        CLR    <flyby_state             ; 6A8F 0f9b
        INC    <sub_phase               ; 6A91 0c0b
        RTS                             ; 6A93 39

clear_pause
        INC    <sub_phase               ; 6A94 0c0b
        RTS                             ; 6A96 39

clear_next_stage
        INC    <stage_in_loop           ; 6A97 0c79
        LDA    <stage_in_loop           ; 6A99 9679
        CMPA   #$05                     ; 6A9B 8105  five stages, then the loop counter advances
        BCS    loc_6AA3                 ; 6A9D 2504
        INC    <loop_count              ; 6A9F 0c7a
        CLR    <stage_in_loop           ; 6AA1 0f79
loc_6AA3
        JSR    clear_work_ram           ; 6AA3 bd6c0c
        INC    <screen_busy             ; 6AA6 0c6a
        LDD    #$0000                   ; 6AA8 cc0000
        JSR    post_task                ; 6AAB bd65f2
        INC    <sub_phase               ; 6AAE 0c0b
        RTS                             ; 6AB0 39

clear_reset_wave
        TST    <screen_busy             ; 6AB1 0d6a
        BNE    loc_6ABF                 ; 6AB3 260a
        CLR    <boss_round              ; 6AB5 0f98
        LDA    #$15                     ; 6AB7 8615  21 enemies for later stages
        STA    <enemies_left            ; 6AB9 9787
        CLR    <stage_phase             ; 6ABB 0f9a
        INC    <sub_phase               ; 6ABD 0c0b
loc_6ABF
        RTS                             ; 6ABF 39

clear_to_intro
        LDA    #$02                     ; 6AC0 8602
        STA    <sub_state               ; 6AC2 9708
        CLR    <sub_phase               ; 6AC4 0f0b
        CLR    <sub_step                ; 6AC6 0f0e
        RTS                             ; 6AC8 39

* ---- sub_state 6
game_death
        LDA    <sub_phase               ; 6AC9 960b
        LSLA                            ; 6ACB 48
        LDY    #life_lost_tbl           ; 6ACC 108ebe06
        JSR    [A,Y]                    ; 6AD0 adb6
        JSR    get_sprite_flip          ; 6AD2 bd8f92
        JMP    build_sprite_buffer      ; 6AD5 7e8fa1

death_delay
        LDB    <difficulty_level        ; 6AD8 d67b
        STB    <difficulty              ; 6ADA d77c
        DEC    <state_timer             ; 6ADC 0a06
        BNE    loc_6AE5                 ; 6ADE 2605
        JSR    snd_stop_music_08        ; 6AE0 bdaf4d
        INC    <sub_phase               ; 6AE3 0c0b
loc_6AE5
        RTS                             ; 6AE5 39

death_wait_animation
        BSR    death_animate            ; 6AE6 8d07
        TST    <<9,X                    ; 6AE8 6d09
        BNE    loc_6AEE                 ; 6AEA 2602
        INC    <sub_phase               ; 6AEC 0c0b
loc_6AEE
        RTS                             ; 6AEE 39

* ---- Move the player's image into objects 22-23 and animate the fall for $B0 frames; returns X = $33D0
death_animate
        CLR    pl_limb_on               ; 6AEF 7f3140
        LDA    <round_end_flag          ; 6AF2 96c2
        CMPA   #$02                     ; 6AF4 8102  2 = died by time out: print "TIME OVER"
        BNE    loc_6B08                 ; 6AF6 2610
        LDX    #vram_3F80               ; 6AF8 8e3f80
        LDU    #msg_time_over           ; 6AFB cebe4c
        JSR    scrolled_text_addr       ; 6AFE bd6be0
        LDA    #$00                     ; 6B01 8600
        JSR    print_string_body        ; 6B03 bd6f6f
        CLR    <round_end_flag          ; 6B06 0fc2
loc_6B08
        LDA    death_anim_on            ; 6B08 b633da
        CMPA   #$B0                     ; 6B0B 81b0
        BEQ    loc_6B42                 ; 6B0D 2733
        LDX    pl_body_code             ; 6B0F be3108
        LDA    pl_x                     ; 6B12 b63104
        LDB    pl_y                     ; 6B15 f63106
        CLR    pl_body_on               ; 6B18 7f3100
        STA    spr33C0_x                ; 6B1B b733c4
        STB    spr33C0_y                ; 6B1E f733c6
        STX    spr33C0_code             ; 6B21 bf33c8
        STA    popup_score_sprite       ; 6B24 b733c0
        LDX    pl_upper_code            ; 6B27 be3128
        LDA    pl_upper_x               ; 6B2A b63124
        LDB    pl_upper_y               ; 6B2D f63126
        CLR    pl_upper_on              ; 6B30 7f3120
        STA    spr33E0_x                ; 6B33 b733e4
        STB    spr33E0_y                ; 6B36 f733e6
        STX    spr33E0_code             ; 6B39 bf33e8
        STA    popup_fx_sprite          ; 6B3C b733e0
        CLR    death_anim_on            ; 6B3F 7f33da
loc_6B42
        LDX    #spr33C0_ix              ; 6B42 8e33d0  copy position to the second half (16 pixels on)
        LDA    <<-$0C,X                 ; 6B45 a614
        ADDA   #$10                     ; 6B47 8b10
        STA    spr33E0_x                ; 6B49 b733e4
        LDA    <<-$0A,X                 ; 6B4C a616
        STA    spr33E0_y                ; 6B4E b733e6
        LDA    <<$0A,X                  ; 6B51 a60a
        BNE    loc_6B7D                 ; 6B53 2628
        LDA    #$01                     ; 6B55 8601
        STA    cram_39C3                ; 6B57 b739c3  first frame only from here
        LDA    #$B0                     ; 6B5A 86b0
        STA    <<9,X                    ; 6B5C a709
        STA    <<$0A,X                  ; 6B5E a70a
        LDA    hurry_active             ; 6B60 b63068
        BNE    loc_6B65                 ; 6B63 2600
loc_6B65
        LDU    #player_anim_tbl         ; 6B65 cec1e3
        LDB    #$07                     ; 6B68 c607
        LDA    <<-7,X                   ; 6B6A a619
        ANDA   #$FC                     ; 6B6C 84fc
        STA    <<-7,X                   ; 6B6E a719
        JSR    start_anim_2sprite       ; 6B70 bd6623
        LDA    <flyby_state             ; 6B73 969b
        CMPA   #$01                     ; 6B75 8101
        BNE    loc_6B7D                 ; 6B77 2604
        LDA    #$02                     ; 6B79 8602
        STA    <flyby_state             ; 6B7B 979b
loc_6B7D
        LDA    <stage_x2                ; 6B7D 96b9
        CMPA   #$04                     ; 6B7F 8104
        BNE    loc_6B83                 ; 6B81 2600
loc_6B83
        LDY    #vram_3D83               ; 6B83 108e3d83
        LDB    #$01                     ; 6B87 c601
        LDA    <frame_count_lo          ; 6B89 9620
        ANDA   #$08                     ; 6B8B 8408
        BEQ    loc_6B90                 ; 6B8D 2701
        CLRB                            ; 6B8F 5f
loc_6B90
        STB    >-$400,Y                 ; 6B90 e7a9fc00  blink two colour cells of the HUD column
        STB    >-$3E0,Y                 ; 6B94 e7a9fc20
        JSR    step_anim_2sprite        ; 6B98 bd662a
        DEC    <<9,X                    ; 6B9B 6a09
        BNE    loc_6BAD                 ; 6B9D 260e
        CLR    <<$0A,X                  ; 6B9F 6f0a
        CLR    <<2,X                    ; 6BA1 6f02
        CLR    <<3,X                    ; 6BA3 6f03
        CLR    <<9,X                    ; 6BA5 6f09
        CLR    <<4,X                    ; 6BA7 6f04
        CLR    <<5,X                    ; 6BA9 6f05
        CLR    <<8,X                    ; 6BAB 6f08
loc_6BAD
        RTS                             ; 6BAD 39

death_lose_life
        LDA    #$30                     ; 6BAE 8630
        STA    <state_timer             ; 6BB0 9706
        DEC    <lives                   ; 6BB2 0a78  lose one life
        BNE    loc_6BDA                 ; 6BB4 2624
        CLR    <intro_done              ; 6BB6 0f99
        LDA    #$FE                     ; 6BB8 86fe
        STA    <state_timer             ; 6BBA 9706
        JSR    snd_music_04             ; 6BBC bdaf5f
        LDU    #msg_game_over_life      ; 6BBF cebe26  none left: "GAME OVER"
        BSR    scrolled_addr_row60      ; 6BC2 8d19
        LDA    #$00                     ; 6BC4 8600
        JSR    print_string_body        ; 6BC6 bd6f6f
        LDU    #msg_player_one_life     ; 6BC9 cebe0e  followed by "PLAYER ONE" or "PLAYER TWO"
        TST    <cur_player              ; 6BCC 0d1c
        BEQ    loc_6BD3                 ; 6BCE 2703
        LDU    #msg_player_two_life     ; 6BD0 cebe1a
loc_6BD3
        BSR    scrolled_addr_row60      ; 6BD3 8d08
        LDA    #$00                     ; 6BD5 8600
        JSR    print_string_body        ; 6BD7 bd6f6f
loc_6BDA
        INC    <sub_phase               ; 6BDA 0c0b
        RTS                             ; 6BDC 39

* ---- scrolled_text_addr with base $3F60
scrolled_addr_row60
        LDX    #vram_3F60               ; 6BDD 8e3f60

* ---- X = video address: compensate for view_pos, add the offset byte at U (first byte of the record)
scrolled_text_addr
        LDA    <camera_x_lo             ; 6BE0 96d1
        LSRA                            ; 6BE2 44
        LSRA                            ; 6BE3 44
        LSRA                            ; 6BE4 44
        LDB    #$20                     ; 6BE5 c620
        MUL                             ; 6BE7 3d
        COMA                            ; 6BE8 43
        COMB                            ; 6BE9 53
        ADDD   #$0001                   ; 6BEA c30001
        LEAX   D,X                      ; 6BED 308b
        CMPX   #$3C00                   ; 6BEF 8c3c00
        BCC    loc_6BF8                 ; 6BF2 2404
        LEAX   >$400,X                  ; 6BF4 30890400
loc_6BF8
        LDB    ,U+                      ; 6BF8 e6c0
        ABX                             ; 6BFA 3a
        RTS                             ; 6BFB 39

death_wait_end
        DEC    <state_timer             ; 6BFC 0a06
        BNE    loc_6C0B                 ; 6BFE 260b
        JSR    snd_stop_all             ; 6C00 bdaebd
        BSR    clear_work_ram           ; 6C03 8d07
        INC    <sub_state               ; 6C05 0c08
        CLR    <sub_phase               ; 6C07 0f0b
        CLR    <sub_step                ; 6C09 0f0e
loc_6C0B
        RTS                             ; 6C0B 39

* ---- Zero $3030-$33FF (game work variables and objects)
clear_work_ram
        LDX    #work_vars               ; 6C0C 8e3030
        LDU    #$0000                   ; 6C0F ce0000
loc_6C12
        STU    ,X++                     ; 6C12 ef81
        CMPX   #$3400                   ; 6C14 8c3400
        BCS    loc_6C12                 ; 6C17 25f9
        RTS                             ; 6C19 39

* ---- sub_state 7: high-score entry and hand-over, stepped by sub_phase
game_after_death
        LDA    <sub_phase               ; 6C1A 960b
        LSLA                            ; 6C1C 48
        LDY    #game_over_tbl           ; 6C1D 108ebe57
        JMP    [A,Y]                    ; 6C21 6eb6

gameover_check_lives
        TST    <lives                   ; 6C23 0d78
        LBNE   next_turn_or_end         ; 6C25 102601ba  lives left: go straight to the next turn
        TST    <two_player_game         ; 6C29 0d1d
        BEQ    loc_6C3A                 ; 6C2B 270d
        LDD    #$0100                   ; 6C2D cc0100
        TST    <cur_player              ; 6C30 0d1c
        BEQ    loc_6C37                 ; 6C32 2703
        LDD    #$0101                   ; 6C34 cc0101
loc_6C37
        JSR    post_task                ; 6C37 bd65f2
loc_6C3A
        INC    <sub_phase               ; 6C3A 0c0b
        CLR    <sub_step                ; 6C3C 0f0e
        RTS                             ; 6C3E 39

gameover_clear_screen
        LDU    #enemy1_upper            ; 6C3F ce3200
        LDD    #$000B                   ; 6C42 cc000b
loc_6C45
        STA    ,U+                      ; 6C45 a7c0
        DECB                            ; 6C47 5a
        BNE    loc_6C45                 ; 6C48 26fb
        INC    <screen_busy             ; 6C4A 0c6a
        INC    <sub_phase               ; 6C4C 0c0b
        LDD    #$0000                   ; 6C4E cc0000
        JMP    post_task                ; 6C51 7e65f2

* ---- Insert the score in the 8-entry ranking if it qualifies, else skip name entry
check_high_score
        TST    <screen_busy             ; 6C54 0d6a
        BNE    loc_6CD3                 ; 6C56 267b
        LDA    #$05                     ; 6C58 8605
        STA    IO_PALBANK               ; 6C5A b71800
        LDD    #$07A0                   ; 6C5D cc07a0
        STD    enemy1_upper_state       ; 6C60 fd3201
        CLR    initial_index            ; 6C63 7f3207
        LDA    #$08                     ; 6C66 8608
        STA    enemy1_upper             ; 6C68 b73200
        STA    rank_slots_left          ; 6C6B b73205
        LDU    #ranking_first_score     ; 6C6E ce2b04
        LDX    #score                   ; 6C71 8e2a81
loc_6C74
        LDD    ,X                       ; 6C74 ec84  compare with the score field of each entry, best first
        SUBD   ,U                       ; 6C76 a3c4
        BCS    loc_6C82                 ; 6C78 2508
        BHI    loc_6C91                 ; 6C7A 2215
        LDD    <<2,X                    ; 6C7C ec02
        SUBD   <<2,U                    ; 6C7E a342
        BCC    loc_6C91                 ; 6C80 240f
loc_6C82
        LEAU   <<8,U                    ; 6C82 3348
        DEC    rank_slots_left          ; 6C84 7a3205
        BNE    loc_6C74                 ; 6C87 26eb
        INC    <sub_phase               ; 6C89 0c0b  not ranked: skip to the next-turn phase
        INC    <sub_phase               ; 6C8B 0c0b
        INC    <sub_phase               ; 6C8D 0c0b
        BRA    loc_6CD3                 ; 6C8F 2042
loc_6C91
        LEAU   <<-4,U                   ; 6C91 335c
        STU    initials_ptr             ; 6C93 ff3203
        CMPU   #$2B38                   ; 6C96 11832b38
        BEQ    loc_6CAA                 ; 6C9A 270e
        LDY    #ranking_table_last      ; 6C9C 108e2b38
loc_6CA0
        LDA    ,-Y                      ; 6CA0 a6a2  move lower entries down by one
        STA    <<8,Y                    ; 6CA2 a728
        CMPY   initials_ptr             ; 6CA4 10bc3203
        BHI    loc_6CA0                 ; 6CA8 22f6
loc_6CAA
        LDD    #$1111                   ; 6CAA cc1111  default initials "AAA" ($11 = 'A'), then stage number and score
        STD    ,U++                     ; 6CAD edc1
        STA    ,U+                      ; 6CAF a7c0
        LDB    <loop_count              ; 6CB1 d67a
        LDA    #$05                     ; 6CB3 8605
        MUL                             ; 6CB5 3d
        ADDB   <stage_in_loop           ; 6CB6 db79
        STB    ,U+                      ; 6CB8 e7c0
        LDD    ,X++                     ; 6CBA ec81
        STD    ,U++                     ; 6CBC edc1
        LDD    ,X                       ; 6CBE ec84
        STD    ,U                       ; 6CC0 edc4
        JSR    snd_music_0d             ; 6CC2 bdaf59
        INC    <sub_phase               ; 6CC5 0c0b
        CLR    entry_frames             ; 6CC7 7f3209
        CLR    entry_seconds            ; 6CCA 7f320a
        LDD    #$0D00                   ; 6CCD cc0d00  task 13: show ranking
        JMP    post_task                ; 6CD0 7e65f2
loc_6CD3
        RTS                             ; 6CD3 39

* ---- Name entry: left / right change the letter, button 1 confirms; 30 second limit, start skips
enter_initials
        INC    entry_frames             ; 6CD4 7c3209
        LDA    entry_frames             ; 6CD7 b63209
        CMPA   #$01                     ; 6CDA 8101
        BNE    loc_6CE2                 ; 6CDC 2604
        PSHS   B,A                      ; 6CDE 3406  push and pull with no net effect on flow
        PULS   A,B                      ; 6CE0 3506
loc_6CE2
        CMPA   #$3C                     ; 6CE2 813c
        BCS    loc_6CF8                 ; 6CE4 2512
        CLR    entry_frames             ; 6CE6 7f3209
        INC    entry_seconds            ; 6CE9 7c320a
        LDA    entry_seconds            ; 6CEC b6320a
        CMPA   #$1E                     ; 6CEF 811e  30 seconds
        BCS    loc_6CF8                 ; 6CF1 2505
        LDA    #$02                     ; 6CF3 8602
        LBRA   loc_6DA7                 ; 6CF5 1600af
loc_6CF8
        JSR    read_player_input        ; 6CF8 bd6e7b
        LDA    <in_system_old           ; 6CFB 9633
        COMA                            ; 6CFD 43
        ANDA   <in_system               ; 6CFE 9430
        ANDA   #$18                     ; 6D00 8418
        LBNE   loc_6DB0                 ; 6D02 102600aa
        LDA    rank_slots_left          ; 6D06 b63205
        DECA                            ; 6D09 4a
        LSLA                            ; 6D0A 48
        NEGA                            ; 6D0B 40
        LDU    #vram_3E79               ; 6D0C ce3e79  cursor cell from rank and letter index
        LEAU   A,U                      ; 6D0F 33c6
        LDA    initial_index            ; 6D11 b63207
        LDB    #$20                     ; 6D14 c620
        MUL                             ; 6D16 3d
        COMA                            ; 6D17 43
        COMB                            ; 6D18 53
        ADDD   #$0001                   ; 6D19 c30001
        LEAU   D,U                      ; 6D1C 33cb
        LDA    initial_repeat_count     ; 6D1E b63208
        INC    initial_repeat_count     ; 6D21 7c3208
        ANDA   #$0F                     ; 6D24 840f
        CMPA   #$0F                     ; 6D26 810f  letter repeat every 16 frames
        BNE    loc_6D67                 ; 6D28 263d
        LDA    ,U                       ; 6D2A a6c4
        LDB    <ctrl_play               ; 6D2C d638  right: next letter, $2D wraps to $11
        BITB   #$02                     ; 6D2E c502
        BNE    loc_6D38                 ; 6D30 2606
        BITB   #$01                     ; 6D32 c501  left: previous letter, $10 wraps to $2C
        BNE    loc_6D41                 ; 6D34 260b
        BRA    loc_6D4A                 ; 6D36 2012
loc_6D38
        INCA                            ; 6D38 4c
        CMPA   #$2D                     ; 6D39 812d
        BNE    loc_6D48                 ; 6D3B 260b
        LDA    #$11                     ; 6D3D 8611
        BRA    loc_6D48                 ; 6D3F 2007
loc_6D41
        DECA                            ; 6D41 4a
        CMPA   #$10                     ; 6D42 8110
        BNE    loc_6D48                 ; 6D44 2602
        LDA    #$2C                     ; 6D46 862c
loc_6D48
        STA    ,U                       ; 6D48 a7c4
loc_6D4A
        LDB    >-$400,U                 ; 6D4A e6c9fc00  blink by toggling a colour bit of the letters not yet entered
        EORB   #$02                     ; 6D4E c802
        LDA    initial_index            ; 6D50 b63207
        CMPA   #$01                     ; 6D53 8101
        BEQ    loc_6D5F                 ; 6D55 2708
        CMPA   #$02                     ; 6D57 8102
        BEQ    loc_6D63                 ; 6D59 2708
        STB    >-$440,U                 ; 6D5B e7c9fbc0
loc_6D5F
        STB    >-$420,U                 ; 6D5F e7c9fbe0
loc_6D63
        STB    >-$400,U                 ; 6D63 e7c9fc00
loc_6D67
        LDA    <ctrl_play_old           ; 6D67 9639  button 1 newly pressed
        COMA                            ; 6D69 43
        ANDA   <ctrl_play               ; 6D6A 9438
        ANDA   #$10                     ; 6D6C 8410
        BEQ    loc_6DAF                 ; 6D6E 273f
        PSHS   U                        ; 6D70 3440
        JSR    snd_sfx_04               ; 6D72 bdaf29
        PULS   U                        ; 6D75 3540
        CLR    entry_seconds            ; 6D77 7f320a
        LDA    >-$5A0,U                 ; 6D7A a6c9fa60
        STA    >-$400,U                 ; 6D7E a7c9fc00
        LDA    ,U                       ; 6D82 a6c4
        LDU    initials_ptr             ; 6D84 fe3203
        STA    ,U                       ; 6D87 a7c4
        LEAU   <<1,U                    ; 6D89 3341
        STU    initials_ptr             ; 6D8B ff3203
        INC    initial_index            ; 6D8E 7c3207
        LDA    initial_index            ; 6D91 b63207
        CMPA   #$03                     ; 6D94 8103
        BNE    loc_6DAF                 ; 6D96 2617
        LDA    <two_player_game         ; 6D98 961d  both branches load the same value
        BEQ    loc_6DA5                 ; 6D9A 2709
        LDA    other_player_data        ; 6D9C b62bc0
        BEQ    loc_6DA5                 ; 6D9F 2704
        LDA    #$02                     ; 6DA1 8602
        BRA    loc_6DA7                 ; 6DA3 2002
loc_6DA5
        LDA    #$02                     ; 6DA5 8602  hold the finished table for 2 seconds
loc_6DA7
        STA    entry_seconds            ; 6DA7 b7320a
        CLR    entry_frames             ; 6DAA 7f3209
        INC    <sub_phase               ; 6DAD 0c0b
loc_6DAF
        RTS                             ; 6DAF 39
loc_6DB0
        INC    <sub_phase               ; 6DB0 0c0b
        INC    <sub_phase               ; 6DB2 0c0b
        JMP    snd_stop_all             ; 6DB4 7eaebd

entry_hold
        JSR    read_player_input        ; 6DB7 bd6e7b
        LDA    <in_system_old           ; 6DBA 9633
        COMA                            ; 6DBC 43
        ANDA   <in_system               ; 6DBD 9430
        ANDA   #$18                     ; 6DBF 8418
        LBNE   loc_6DD7                 ; 6DC1 10260012
        INC    entry_frames             ; 6DC5 7c3209
        LDA    entry_frames             ; 6DC8 b63209
        CMPA   #$3C                     ; 6DCB 813c
        BCS    loc_6DE2                 ; 6DCD 2513
        CLR    entry_frames             ; 6DCF 7f3209
        DEC    entry_seconds            ; 6DD2 7a320a
        BNE    loc_6DE2                 ; 6DD5 260b
loc_6DD7
        CLR    entry_frames             ; 6DD7 7f3209
        CLR    entry_seconds            ; 6DDA 7f320a
        INC    <sub_phase               ; 6DDD 0c0b
        JSR    snd_stop_all             ; 6DDF bdaebd
loc_6DE2
        RTS                             ; 6DE2 39

* ---- Switch to the other player if they have lives, else replay or end the game
next_turn_or_end
        JSR    clear_work_ram           ; 6DE3 bd6c0c
        JSR    get_sprite_flip          ; 6DE6 bd8f92
        JSR    build_sprite_buffer      ; 6DE9 bd8fa1
        TST    <two_player_game         ; 6DEC 0d1d
        BEQ    loc_6DF9                 ; 6DEE 2709
        TST    <game_active             ; 6DF0 0d1e
        BEQ    loc_6DF9                 ; 6DF2 2705
        TST    other_player_data        ; 6DF4 7d2bc0  lives of the waiting player
        BNE    switch_player            ; 6DF7 263d
loc_6DF9
        CLR    <sub_phase               ; 6DF9 0f0b
        CLR    <sub_step                ; 6DFB 0f0e
        TST    <lives                   ; 6DFD 0d78
        BNE    loc_6E14                 ; 6DFF 2613
        CLR    <game_active             ; 6E01 0f1e  game over: restore player 1 data, return to attract
        TST    <cur_player              ; 6E03 0d1c
        BEQ    loc_6E09                 ; 6E05 2702
        BSR    swap_player_data         ; 6E07 8d40
loc_6E09
        BSR    clear_player_data        ; 6E09 8d0e
        CLR    <cur_player              ; 6E0B 0f1c
        LDA    #$01                     ; 6E0D 8601
        STA    <main_state              ; 6E0F 9702
        CLR    <sub_state               ; 6E11 0f08
        RTS                             ; 6E13 39
loc_6E14
        LDA    #$01                     ; 6E14 8601
        STA    <sub_state               ; 6E16 9708
        RTS                             ; 6E18 39

* ---- Clear both per-player blocks except the 4 score bytes
clear_player_data
        CLRB                            ; 6E19 5f
        LDA    #$09                     ; 6E1A 8609
        LDX    #lives                   ; 6E1C 8e2a78
        LDY    #other_player_data       ; 6E1F 108e2bc0
        BSR    fill_two_buffers         ; 6E23 8d09
        LDA    #$33                     ; 6E25 8633
        LDX    #stage_timer             ; 6E27 8e2a85
        LDY    #other_stage_timer       ; 6E2A 108e2bcd

* ---- Store B to A bytes at X and at Y
fill_two_buffers
        STB    ,X+                      ; 6E2E e780
        STB    ,Y+                      ; 6E30 e7a0
        DECA                            ; 6E32 4a
        BNE    fill_two_buffers         ; 6E33 26f9
        RTS                             ; 6E35 39
switch_player
        JSR    swap_player_data         ; 6E36 bd6e49
        LDA    <cur_player              ; 6E39 961c
        INCA                            ; 6E3B 4c
        ANDA   #$01                     ; 6E3C 8401
        STA    <cur_player              ; 6E3E 971c
        LDA    #$01                     ; 6E40 8601
        STA    <sub_state               ; 6E42 9708
        CLR    <sub_phase               ; 6E44 0f0b
        CLR    <sub_step                ; 6E46 0f0e
        RTS                             ; 6E48 39

* ---- Exchange $2A78-$2AB7 with $2BC0-$2BFF through the stack
swap_player_data
        LDB    #$08                     ; 6E49 c608
        LDU    #lives                   ; 6E4B ce2a78
loc_6E4E
        PULU   X,Y                      ; 6E4E 3730
        PSHS   Y,X                      ; 6E50 3430
        PULU   X,Y                      ; 6E52 3730
        PSHS   Y,X                      ; 6E54 3430
        DECB                            ; 6E56 5a
        BNE    loc_6E4E                 ; 6E57 26f5
        LDX    #other_player_data       ; 6E59 8e2bc0
        LDY    #lives                   ; 6E5C 108e2a78
loc_6E60
        LDD    ,X++                     ; 6E60 ec81
        STD    ,Y++                     ; 6E62 eda1
        CMPY   #$2AB8                   ; 6E64 108c2ab8
        BNE    loc_6E60                 ; 6E68 26f6
        LDU    #other_player_end        ; 6E6A ce2c00
        LDB    #$08                     ; 6E6D c608
loc_6E6F
        PULS   X,Y                      ; 6E6F 3530
        PSHU   Y,X                      ; 6E71 3630
        PULS   X,Y                      ; 6E73 3530
        PSHU   Y,X                      ; 6E75 3630
        DECB                            ; 6E77 5a
        BNE    loc_6E6F                 ; 6E78 26f5
        RTS                             ; 6E7A 39

* ---- player_input: controls of the player in turn; in the demo, the recorded script
read_player_input
        TST    <game_active             ; 6E7B 0d1e
        BEQ    demo_input_playback      ; 6E7D 271c
        LDA    <ctrl_play               ; 6E7F 9638
        STA    <ctrl_play_old           ; 6E81 9739
        LDA    <dsw3                    ; 6E83 962f  player 2 uses P2 controls if DSW3 bit 1 is set or the cabinet is cocktail
        ANDA   #$02                     ; 6E85 8402
        BNE    loc_6E8D                 ; 6E87 2604
        TST    <cocktail_flag           ; 6E89 0d43
        BEQ    loc_6E91                 ; 6E8B 2704
loc_6E8D
        TST    <cur_player              ; 6E8D 0d1c
        BNE    loc_6E96                 ; 6E8F 2605
loc_6E91
        LDA    <in_p1                   ; 6E91 9631
        STA    <ctrl_play               ; 6E93 9738
        RTS                             ; 6E95 39
loc_6E96
        LDA    <in_p2                   ; 6E96 9632
        STA    <ctrl_play               ; 6E98 9738
        RTS                             ; 6E9A 39
demo_input_playback
        LDA    <ctrl_play               ; 6E9B 9638
        STA    <ctrl_play_old           ; 6E9D 9739
        LDU    <demo_input_ptr          ; 6E9F de3b
        DEC    <demo_input_timer        ; 6EA1 0a3a
        BNE    loc_6EAD                 ; 6EA3 2608
        LDD    ,U++                     ; 6EA5 ecc1  script entry: input byte, duration
        STA    <ctrl_play               ; 6EA7 9738
        STB    <demo_input_timer        ; 6EA9 d73a
        STU    <demo_input_ptr          ; 6EAB df3b
loc_6EAD
        RTS                             ; 6EAD 39
