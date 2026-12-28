; game_flow - banks 1-5 at $4000-$DFFF, starts at $7483
        .segment "GAME"

; ---- sub_state 0: new game
game_setup:
        lda  sub_phase                       ; 7483 AD 0B 2A             6700 LDA <sub_phase
        asl  a                               ; 7486 0A                   6702 LSLA
        ldx  #<(game_init_tbl-80)            ; 7487 A2 4C                6703 LDY #game_init_tbl
        stx  rRY                             ; 7489 86 03
        ldx  #>(game_init_tbl-80)            ; 748B A2 CB
        stx  rRY+1                           ; 748D 86 04
        clc                                  ; 748F 18                   6707 JMP [A,Y]
        adc  #80                             ; 7490 69 50
        tay                                  ; 7492 A8
        lda  (rRY),y                         ; 7493 B1 03
        sta  rJ+1                            ; 7495 85 0C
        iny                                  ; 7497 C8
        lda  (rRY),y                         ; 7498 B1 03
        sta  rJ                              ; 749A 85 0B
        jmp  (rJ+$2000)                      ; 749C 6C 0B 20

; ---- Clear work RAM and both player blocks, load lives, difficulty, enemy count and extra-life score
setup_new_game_vars:
        jsr  clear_work_ram                  ; 749F 20 12 7D             6709 JSR clear_work_ram
        jsr  clear_player_data               ; 74A2 20 47 81             670C JSR clear_player_data
        stz  rB                              ; 74A5 64 00                670F LDD #$0400   ; zero both players' scores
        lda  #>($0400)                       ; 74A7 A9 04
        ldx  #<(score-80)                    ; 74A9 A2 31                6712 LDX #score
        stx  rRX                             ; 74AB 86 01
        ldx  #>(score-80)                    ; 74AD A2 2A
        stx  rRX+1                           ; 74AF 86 02
        ldx  #<(other_player_score-80)       ; 74B1 A2 79                6715 LDY #other_player_score
        stx  rRY                             ; 74B3 86 03
        ldx  #>(other_player_score-80)       ; 74B5 A2 2B
        stx  rRY+1                           ; 74B7 86 04
        jsr  fill_two_buffers                ; 74B9 20 70 81             6719 JSR fill_two_buffers
        lda  start_difficulty                ; 74BC AD 44 2A             671C LDA <start_difficulty   ; difficulty for player 1 and the waiting player
        sta  rB                              ; 74BF 85 00                671E TFR A,B
        sta  difficulty_level                ; 74C1 8D 7B 2A             6720 STD <difficulty_level
        ldx  rB                              ; 74C4 A6 00
        stx  difficulty_level+1              ; 74C6 8E 7C 2A
        sta  other_difficulty                ; 74C9 8D C3 2B             6722 STD other_difficulty
        ldx  rB                              ; 74CC A6 00
        stx  other_difficulty+1              ; 74CE 8E C4 2B
        lda  start_lives                     ; 74D1 AD 40 2A             6725 LDA <start_lives
        sta  lives                           ; 74D4 8D 78 2A             6727 STA <lives
        sta  other_player_data               ; 74D7 8D C0 2B             6729 STA other_player_data
        lda  #$0F                            ; 74DA A9 0F                672C LDA #$0F   ; 15 enemies for the first stage
        sta  enemies_left                    ; 74DC 8D 87 2A             672E STA <enemies_left
        sta  other_enemies_left              ; 74DF 8D CF 2B             6730 STA other_enemies_left
        ldx  #<(extend_first-80)             ; 74E2 A2 F9                6733 LDX #extend_first   ; first extra-life score (3 bytes)
        stx  rRX                             ; 74E4 86 01
        ldx  #>(extend_first-80)             ; 74E6 A2 29
        stx  rRX+1                           ; 74E8 86 02
        ldx  #<(next_extend_score-80)        ; 74EA A2 2E                6736 LDU #next_extend_score
        stx  rRU                             ; 74EC 86 05
        ldx  #>(next_extend_score-80)        ; 74EE A2 2A
        stx  rRU+1                           ; 74F0 86 06
        ldx  #<(other_next_extend-80)        ; 74F2 A2 76                6739 LDY #other_next_extend
        stx  rRY                             ; 74F4 86 03
        ldx  #>(other_next_extend-80)        ; 74F6 A2 2B
        stx  rRY+1                           ; 74F8 86 04
        ldy  #79                             ; 74FA A0 4F                673D CLR <<-1,U
        cla                                  ; 74FC 62
        sta  (rRU),y                         ; 74FD 91 05
        ldy  #79                             ; 74FF A0 4F                673F CLR <<-1,Y
        cla                                  ; 7501 62
        sta  (rRY),y                         ; 7502 91 03
        ldy  #81                             ; 7504 A0 51                6741 LDD ,X++
        lda  (rRX),y                         ; 7506 B1 01
        sta  rB                              ; 7508 85 00
        dey                                  ; 750A 88
        lda  (rRX),y                         ; 750B B1 01
        tax                                  ; 750D AA
        clc                                  ; 750E 18
        lda  rRX                             ; 750F A5 01
        adc  #2                              ; 7511 69 02
        sta  rRX                             ; 7513 85 01
        bcc  loc_7519                        ; 7515 90 02
        inc  rRX+1                           ; 7517 E6 02
loc_7519:
        txa                                  ; 7519 8A
        ldy  #80                             ; 751A A0 50                6743 STD ,U++
        sta  (rRU),y                         ; 751C 91 05
        iny                                  ; 751E C8
        tax                                  ; 751F AA
        lda  rB                              ; 7520 A5 00
        sta  (rRU),y                         ; 7522 91 05
        sax                                  ; 7524 22
        tax                                  ; 7525 AA
        clc                                  ; 7526 18
        lda  rRU                             ; 7527 A5 05
        adc  #2                              ; 7529 69 02
        sta  rRU                             ; 752B 85 05
        bcc  loc_7531                        ; 752D 90 02
        inc  rRU+1                           ; 752F E6 06
loc_7531:
        txa                                  ; 7531 8A
        ldy  #80                             ; 7532 A0 50                6745 STD ,Y++
        sta  (rRY),y                         ; 7534 91 03
        iny                                  ; 7536 C8
        lda  rB                              ; 7537 A5 00
        sta  (rRY),y                         ; 7539 91 03
        tax                                  ; 753B AA
        clc                                  ; 753C 18
        lda  rRY                             ; 753D A5 03
        adc  #2                              ; 753F 69 02
        sta  rRY                             ; 7541 85 03
        bcc  loc_7547                        ; 7543 90 02
        inc  rRY+1                           ; 7545 E6 04
loc_7547:
        txa                                  ; 7547 8A
        ldy  #80                             ; 7548 A0 50                6747 LDB ,X
        lda  (rRX),y                         ; 754A B1 01
        sta  rB                              ; 754C 85 00
        ldy  #80                             ; 754E A0 50                6749 STB ,U
        lda  rB                              ; 7550 A5 00
        sta  (rRU),y                         ; 7552 91 05
        ldy  #80                             ; 7554 A0 50                674B STB ,Y
        lda  rB                              ; 7556 A5 00
        sta  (rRY),y                         ; 7558 91 03
        stz  cur_player                      ; 755A 9C 1C 2A             674D CLR <cur_player
        stz  stage_phase                     ; 755D 9C 9A 2A             674F CLR <stage_phase
        stz  boss_round                      ; 7560 9C 98 2A             6751 CLR <boss_round
        inc  sub_phase                       ; 7563 EE 0B 2A             6753 INC <sub_phase
        rts                                  ; 7566 60                   6755 RTS
setup_clear_screen:
        inc  screen_busy                     ; 7567 EE 6A 2A             6756 INC <screen_busy
        inc  sub_phase                       ; 756A EE 0B 2A             6758 INC <sub_phase
        stz  rB                              ; 756D 64 00                675A LDD #$0000
        lda  #>($0000)                       ; 756F A9 00
        jmp  post_task                       ; 7571 4C 37 FA             675D JMP post_task
        rts                                  ; 7574 60                   6760 RTS   ; unreachable
setup_start_jingle:
        ldx  screen_busy                     ; 7575 AE 6A 2A             6761 TST <screen_busy
        bne  loc_7583                        ; 7578 D0 09                6763 BNE loc_676C
        jsr  snd_music_09                    ; 757A 20 92 F9             6765 JSR snd_music_09
        inc  sub_state                       ; 757D EE 08 2A             6768 INC <sub_state
        stz  sub_phase                       ; 7580 9C 0B 2A             676A CLR <sub_phase
loc_7583:
        rts                                  ; 7583 60                   676C RTS

; ---- sub_state 1: clear the screen and set screen orientation for the player in turn
game_player_change:
        lda  sub_phase                       ; 7584 AD 0B 2A             676D LDA <sub_phase
        asl  a                               ; 7587 0A                   676F LSLA
        ldx  #<(player_start_tbl-80)         ; 7588 A2 52                6770 LDY #player_start_tbl
        stx  rRY                             ; 758A 86 03
        ldx  #>(player_start_tbl-80)         ; 758C A2 CB
        stx  rRY+1                           ; 758E 86 04
        clc                                  ; 7590 18                   6774 JMP [A,Y]
        adc  #80                             ; 7591 69 50
        tay                                  ; 7593 A8
        lda  (rRY),y                         ; 7594 B1 03
        sta  rJ+1                            ; 7596 85 0C
        iny                                  ; 7598 C8
        lda  (rRY),y                         ; 7599 B1 03
        sta  rJ                              ; 759B 85 0B
        jmp  (rJ+$2000)                      ; 759D 6C 0B 20
change_clear_screen:
        lda  #$01                            ; 75A0 A9 01                6776 LDA #$01
        sta  screen_busy                     ; 75A2 8D 6A 2A             6778 STA <screen_busy
        stz  rB                              ; 75A5 64 00                677A LDD #$0000
        lda  #>($0000)                       ; 75A7 A9 00
        jsr  post_task                       ; 75A9 20 37 FA             677D JSR post_task
        inc  sub_phase                       ; 75AC EE 0B 2A             6780 INC <sub_phase
        rts                                  ; 75AF 60                   6782 RTS
change_set_orientation:
        ldx  screen_busy                     ; 75B0 AE 6A 2A             6783 TST <screen_busy
        bne  loc_75DE                        ; 75B3 D0 29                6785 BNE loc_679D
        ldx  ctrl_shadow                     ; 75B5 AE 1A 2A             6787 LDB <ctrl_shadow
        stx  rB                              ; 75B8 86 00
        lda  rB                              ; 75BA A5 00                6789 ANDB #$FE
        and  #$FE                            ; 75BC 29 FE
        sta  rB                              ; 75BE 85 00
        lda  cur_player                      ; 75C0 AD 1C 2A             678B LDA <cur_player   ; flip for player 2 on a cocktail cabinet
        and  cocktail_flag                   ; 75C3 2D 43 2A             678D ANDA <cocktail_flag
        beq  loc_75D5                        ; 75C6 F0 0D                678F BEQ loc_6795
        ldx  ctrl_shadow                     ; 75C8 AE 1A 2A             6791 LDB <ctrl_shadow
        stx  rB                              ; 75CB 86 00
        tax                                  ; 75CD AA                   6793 ORB #$01
        lda  rB                              ; 75CE A5 00
        ora  #$01                            ; 75D0 09 01
        sta  rB                              ; 75D2 85 00
        sax                                  ; 75D4 22
loc_75D5:
        jsr  apply_flip_dip                  ; 75D5 20 7C E6             6795 JSR apply_flip_dip
        inc  pl_walk_start                   ; 75D8 EE 16 31             6798 INC pl_walk_start
        inc  sub_phase                       ; 75DB EE 0B 2A             679B INC <sub_phase
loc_75DE:
        rts                                  ; 75DE 60                   679D RTS
change_done:
        inc  sub_state                       ; 75DF EE 08 2A             679E INC <sub_state
        stz  sub_phase                       ; 75E2 9C 0B 2A             67A0 CLR <sub_phase
        stz  sub_step                        ; 75E5 9C 0E 2A             67A2 CLR <sub_step
        rts                                  ; 75E8 60                   67A4 RTS

; ---- sub_state 2: "START" message, music, stage setup and drawing
game_stage_intro:
        lda  sub_phase                       ; 75E9 AD 0B 2A             67A5 LDA <sub_phase
        ldx  #<(stage_intro_tbl-80)          ; 75EC A2 58                67A7 LDY #stage_intro_tbl
        stx  rRY                             ; 75EE 86 03
        ldx  #>(stage_intro_tbl-80)          ; 75F0 A2 CB
        stx  rRY+1                           ; 75F2 86 04
        asl  a                               ; 75F4 0A                   67AB LSLA
        clc                                  ; 75F5 18                   67AC JMP [A,Y]
        adc  #80                             ; 75F6 69 50
        tay                                  ; 75F8 A8
        lda  (rRY),y                         ; 75F9 B1 03
        sta  rJ+1                            ; 75FB 85 0C
        iny                                  ; 75FD C8
        lda  (rRY),y                         ; 75FE B1 03
        sta  rJ                              ; 7600 85 0B
        jmp  (rJ+$2000)                      ; 7602 6C 0B 20
intro_show_start:
        lda  stage_in_loop                   ; 7605 AD 79 2A             67AE LDA <stage_in_loop
        asl  a                               ; 7608 0A                   67B0 LSLA
        sta  stage_x2                        ; 7609 8D B9 2A             67B1 STA <stage_x2
        inc  sub_phase                       ; 760C EE 0B 2A             67B3 INC <sub_phase
        ldx  #<($0038)                       ; 760F A2 38                67B5 LDD #$0038
        stx  rB                              ; 7611 86 00
        lda  #>($0038)                       ; 7613 A9 00
        sta  camera_x                        ; 7615 8D D0 2A             67B8 STD <camera_x   ; reset camera
        ldx  rB                              ; 7618 A6 00
        stx  camera_x+1                      ; 761A 8E D1 2A
        ldx  #<($80FF)                       ; 761D A2 FF                67BA LDD #$80FF
        stx  rB                              ; 761F 86 00
        lda  #>($80FF)                       ; 7621 A9 80
        sta  camera_target_x                 ; 7623 8D D2 2A             67BD STA <camera_target_x
        ; 67BF STB IO_SCROLL  (no code needed here)
        ldx  rB                              ; 7626 A6 00                67C2 STB <scroll_y
        stx  scroll_y                        ; 7628 8E D4 2A
        stz  rB                              ; 762B 64 00                67C4 LDD #$0200
        lda  #>($0200)                       ; 762D A9 02
        jsr  post_task                       ; 762F 20 37 FA             67C7 JSR post_task
        ldx  #<($010B)                       ; 7632 A2 0B                67CA LDD #$010B   ; string 11: "START"
        stx  rB                              ; 7634 86 00
        lda  #>($010B)                       ; 7636 A9 01
        jsr  post_task                       ; 7638 20 37 FA             67CD JSR post_task
        lda  #$C0                            ; 763B A9 C0                67D0 LDA #$C0
        ldx  intro_done                      ; 763D AE 99 2A             67D2 TST <intro_done   ; shorter wait after the first time
        beq  loc_7644                        ; 7640 F0 02                67D4 BEQ loc_67D8
        lda  #$60                            ; 7642 A9 60                67D6 LDA #$60
loc_7644:
        sta  state_timer                     ; 7644 8D 06 2A             67D8 STA <state_timer
        ldx  #<(stage_intro_task_list-80)    ; 7647 A2 62                67DA LDX #stage_intro_task_list   ; show lives
        stx  rRX                             ; 7649 86 01
        ldx  #>(stage_intro_task_list-80)    ; 764B A2 CB
        stx  rRX+1                           ; 764D 86 02
        jsr  post_task_list                  ; 764F 20 88 FA             67DD JSR post_task_list
        ldx  two_player_game                 ; 7652 AE 1D 2A             67E0 TST <two_player_game   ; two-player game: print "PLAYER ONE" / "PLAYER TWO"
        beq  loc_7669                        ; 7655 F0 12                67E2 BEQ loc_67F1
        stz  rB                              ; 7657 64 00                67E4 LDD #$0100
        lda  #>($0100)                       ; 7659 A9 01
        ldx  cur_player                      ; 765B AE 1C 2A             67E7 TST <cur_player
        beq  loc_7666                        ; 765E F0 06                67E9 BEQ loc_67EE
        ldx  #<($0101)                       ; 7660 A2 01                67EB LDD #$0101
        stx  rB                              ; 7662 86 00
        lda  #>($0101)                       ; 7664 A9 01
loc_7666:
        jmp  post_task                       ; 7666 4C 37 FA             67EE JMP post_task
loc_7669:
        rts                                  ; 7669 60                   67F1 RTS
intro_wait:
        dec  state_timer                     ; 766A CE 06 2A             67F2 DEC <state_timer
        bne  loc_7675                        ; 766D D0 06                67F4 BNE loc_67FA
        jsr  play_stage_music                ; 766F 20 76 76             67F6 BSR play_stage_music
        inc  sub_phase                       ; 7672 EE 0B 2A             67F8 INC <sub_phase
loc_7675:
        rts                                  ; 7675 60                   67FA RTS

; ---- Sound request selected by stage (table $BDC4), credited game only
play_stage_music:
        ldx  game_active                     ; 7676 AE 1E 2A             67FB LDB <game_active
        stx  rB                              ; 7679 86 00
        beq  loc_769C                        ; 767B F0 1F                67FD BEQ loc_6807
        ldx  stage_x2                        ; 767D AE B9 2A             67FF LDB <stage_x2
        stx  rB                              ; 7680 86 00
        ldx  #<(stage_start_sound_tbl-80)    ; 7682 A2 67                6801 LDY #stage_start_sound_tbl
        stx  rRY                             ; 7684 86 03
        ldx  #>(stage_start_sound_tbl-80)    ; 7686 A2 CB
        stx  rRY+1                           ; 7688 86 04
        lda  rB                              ; 768A A5 00                6805 JSR [B,Y]
        clc                                  ; 768C 18
        adc  #80                             ; 768D 69 50
        tay                                  ; 768F A8
        lda  (rRY),y                         ; 7690 B1 03
        sta  rJ+1                            ; 7692 85 0C
        iny                                  ; 7694 C8
        lda  (rRY),y                         ; 7695 B1 03
        sta  rJ                              ; 7697 85 0B
        jsr  rcall_J                         ; 7699 20 98 E2
loc_769C:
        rts                                  ; 769C 60                   6807 RTS
intro_setup_stage:
        stz  round_end_flag                  ; 769D 9C C2 2A             6808 CLR <round_end_flag
        lda  work_vars                       ; 76A0 AD 30 30             680A LDA work_vars
        and  #$FE                            ; 76A3 29 FE                680D ANDA #$FE
        sta  work_vars                       ; 76A5 8D 30 30             680F STA work_vars
        stz  contact_lock                    ; 76A8 9C 32 30             6812 CLR contact_lock
        stz  cleared_3034                    ; 76AB 9C 34 30             6815 CLR cleared_3034
        lda  stage_in_loop                   ; 76AE AD 79 2A             6818 LDA <stage_in_loop
        ldx  #<(stage_palette_tbl-80)        ; 76B1 A2 71                681A LDU #stage_palette_tbl   ; palette bank per stage
        stx  rRU                             ; 76B3 86 05
        ldx  #>(stage_palette_tbl-80)        ; 76B5 A2 CB
        stx  rRU+1                           ; 76B7 86 06
        tax                                  ; 76B9 AA                   681D LDA A,U
        clc                                  ; 76BA 18
        adc  #80                             ; 76BB 69 50
        tay                                  ; 76BD A8
        txa                                  ; 76BE 8A
        lda  (rRU),y                         ; 76BF B1 05
        sta  pal_bank                        ; 76C1 85 27                681F STA IO_PALBANK
        jsr  init_stage_objects              ; 76C3 20 ED BC             6822 JSR init_stage_objects   ; stage objects and timer
        inc  sub_phase                       ; 76C6 EE 0B 2A             6825 INC <sub_phase
        rts                                  ; 76C9 60                   6827 RTS
intro_queue_stage_draw:
        inc  sub_phase                       ; 76CA EE 0B 2A             6828 INC <sub_phase
        lda  #$01                            ; 76CD A9 01                682A LDA #$01
        sta  screen_busy                     ; 76CF 8D 6A 2A             682C STA <screen_busy
        ldx  #<(stage_draw_task_list-80)     ; 76D2 A2 76                682E LDX #stage_draw_task_list   ; tasks: draw stage, lives, step number
        stx  rRX                             ; 76D4 86 01
        ldx  #>(stage_draw_task_list-80)     ; 76D6 A2 CB
        stx  rRX+1                           ; 76D8 86 02
        jsr  post_task_list                  ; 76DA 20 88 FA             6831 JSR post_task_list
        rts                                  ; 76DD 60                   6834 RTS
intro_wait_draw:
        ldx  screen_busy                     ; 76DE AE 6A 2A             6835 TST <screen_busy
        bne  loc_76E9                        ; 76E1 D0 06                6837 BNE loc_683D
        inc  sub_state                       ; 76E3 EE 08 2A             6839 INC <sub_state
        stz  sub_phase                       ; 76E6 9C 0B 2A             683B CLR <sub_phase
loc_76E9:
        rts                                  ; 76E9 60                   683D RTS

; ---- sub_state 3: place the player, start the entrance countdown, reset frame_count
game_round_init:
        stz  blink_count                     ; 76EA 9C 07 2A             683E CLR <blink_count
        jsr  init_player_object              ; 76ED 20 A6 BC             6840 JSR init_player_object
        lda  #$30                            ; 76F0 A9 30                6843 LDA #$30
        sta  intro_timer                     ; 76F2 8D 09 2A             6845 STA <intro_timer
        inc  sub_state                       ; 76F5 EE 08 2A             6847 INC <sub_state
        stz  sub_phase                       ; 76F8 9C 0B 2A             6849 CLR <sub_phase
        stz  frame_count                     ; 76FB 9C 1F 2A             684B CLR <frame_count
        stz  frame_count_lo                  ; 76FE 9C 20 2A             684D CLR <frame_count_lo
        rts                                  ; 7701 60                   684F RTS

; ---- sub_state 4: entrance, then per frame: input, player, enemies, camera, sprites
game_play:
        lda  intro_done                      ; 7702 AD 99 2A             6850 LDA <intro_done
        beq  loc_772A                        ; 7705 F0 23                6852 BEQ loc_6872
        lda  midstage_timer                  ; 7707 AD C8 2A             6854 LDA <midstage_timer   ; boss entrance (run_boss_intro) replaces normal play while midstage_timer is non-zero (set at $9A2D when the first wave is gone)
        beq  loc_770F                        ; 770A F0 03                6856 BNE loc_68B1
        jmp  loc_7794                        ; 770C 4C 94 77
loc_770F:
        jsr  read_player_input               ; 770F 20 A8 81             6858 JSR read_player_input   ; read controls
        jsr  player_frame_extra              ; 7712 20 B6 85             685B JSR player_frame_extra   ; player update
        jsr  update_stage_hazards            ; 7715 20 48 BF             685E JSR update_stage_hazards   ; enemies, items and timer
        jsr  update_round_timers             ; 7718 20 3D BE             6861 JSR update_round_timers
        jsr  scroll_camera                   ; 771B 20 DE 77             6864 JSR scroll_camera
        jsr  redraw_edge_column              ; 771E 20 1F E8             6867 JSR redraw_edge_column
loc_7721:
        jsr  demo_overlay_sprites            ; 7721 20 3B 77             686A BSR demo_overlay_sprites
loc_7724:
        jsr  get_sprite_flip                 ; 7724 20 82 E6             686C JSR get_sprite_flip
        jmp  build_sprite_buffer             ; 7727 4C 3C BD             686F JMP build_sprite_buffer
loc_772A:
        dec  intro_timer                     ; 772A CE 09 2A             6872 DEC <intro_timer   ; entrance phase
        beq  loc_7734                        ; 772D F0 05                6874 BEQ loc_687A
        jsr  player_entrance_jump            ; 772F 20 99 77             6876 BSR player_entrance_jump
        bra  loc_7721                        ; 7732 80 ED                6878 BRA loc_686A
loc_7734:
        inc  intro_done                      ; 7734 EE 99 2A             687A INC <intro_done
        inc  pl_walk_start                   ; 7737 EE 16 31             687C INC pl_walk_start
        rts                                  ; 773A 60                   687F RTS

; ---- Demo only: build a blinking two-sprite overlay in objects 20 and 21
demo_overlay_sprites:
        lda  game_active                     ; 773B AD 1E 2A             6880 LDA <game_active
        bne  loc_7793                        ; 773E D0 53                6882 BNE loc_68B0
        ldx  #<(spr3380_ix-80)               ; 7740 A2 40                6884 LDX #spr3380_ix
        stx  rRX                             ; 7742 86 01
        ldx  #>(spr3380_ix-80)               ; 7744 A2 33
        stx  rRX+1                           ; 7746 86 02
        lda  frame_count_lo                  ; 7748 AD 20 2A             6887 LDA <frame_count_lo
        and  #$10                            ; 774B 29 10                6889 ANDA #$10
        ldy  #64                             ; 774D A0 40                688B STA <<-$10,X
        sta  (rRX),y                         ; 774F 91 01
        ldy  #96                             ; 7751 A0 60                688D STA <$10,X
        sta  (rRX),y                         ; 7753 91 01
        ldx  #<($7787)                       ; 7755 A2 87                6890 LDD #$7787
        stx  rB                              ; 7757 86 00
        lda  #>($7787)                       ; 7759 A9 77
        ldy  #68                             ; 775B A0 44                6893 STA <<-$0C,X
        sta  (rRX),y                         ; 775D 91 01
        ldy  #100                            ; 775F A0 64                6895 STB <$14,X
        lda  rB                              ; 7761 A5 00
        sta  (rRX),y                         ; 7763 91 01
        lda  #$90                            ; 7765 A9 90                6898 LDA #$90
        ldy  #70                             ; 7767 A0 46                689A STA <<-$0A,X
        sta  (rRX),y                         ; 7769 91 01
        ldy  #102                            ; 776B A0 66                689C STA <$16,X
        sta  (rRX),y                         ; 776D 91 01
        ldx  #<($5C80)                       ; 776F A2 80                689F LDD #$5C80
        stx  rB                              ; 7771 86 00
        lda  #>($5C80)                       ; 7773 A9 5C
        ldy  #72                             ; 7775 A0 48                68A2 STD <<-8,X
        sta  (rRX),y                         ; 7777 91 01
        iny                                  ; 7779 C8
        lda  rB                              ; 777A A5 00
        sta  (rRX),y                         ; 777C 91 01
        lda  #$5D                            ; 777E A9 5D                68A4 LDA #$5D
        ldy  #104                            ; 7780 A0 68                68A6 STD <$18,X
        sta  (rRX),y                         ; 7782 91 01
        iny                                  ; 7784 C8
        lda  rB                              ; 7785 A5 00
        sta  (rRX),y                         ; 7787 91 01
        lda  #$FF                            ; 7789 A9 FF                68A9 LDA #$FF
        ldy  #88                             ; 778B A0 58                68AB STA <<8,X
        sta  (rRX),y                         ; 778D 91 01
        ldy  #120                            ; 778F A0 78                68AD STA <$28,X
        sta  (rRX),y                         ; 7791 91 01
loc_7793:
        rts                                  ; 7793 60                   68B0 RTS
loc_7794:
        jsr  run_boss_intro                  ; 7794 20 1D 58             68B1 JSR run_boss_intro
        bra  loc_7724                        ; 7797 80 8B                68B4 BRA loc_686C

; ---- Start and continue the player's jump-in using the player jump handler at $83E7
player_entrance_jump:
        ldx  #<(pl_dead-80)                  ; 7799 A2 C0                68B6 LDX #pl_dead
        stx  rRX                             ; 779B 86 01
        ldx  #>(pl_dead-80)                  ; 779D A2 30
        stx  rRX+1                           ; 779F 86 02
        ldy  #90                             ; 77A1 A0 5A                68B9 LDA <<$0A,X
        lda  (rRX),y                         ; 77A3 B1 01
        bne  loc_77C2                        ; 77A5 D0 1B                68BB BNE loc_68CA
        stz  rB                              ; 77A7 64 00                68BD LDD #$0300
        lda  #>($0300)                       ; 77A9 A9 03
        ldy  #92                             ; 77AB A0 5C                68C0 STD <<$0C,X
        sta  (rRX),y                         ; 77AD 91 01
        iny                                  ; 77AF C8
        lda  rB                              ; 77B0 A5 00
        sta  (rRX),y                         ; 77B2 91 01
        ldy  #70                             ; 77B4 A0 46                68C2 LDA <<-$0A,X
        lda  (rRX),y                         ; 77B6 B1 01
        ldy  #91                             ; 77B8 A0 5B                68C4 STA <<$0B,X
        sta  (rRX),y                         ; 77BA 91 01
        lda  #$01                            ; 77BC A9 01                68C6 LDA #$01
        ldy  #85                             ; 77BE A0 55                68C8 STA <<5,X
        sta  (rRX),y                         ; 77C0 91 01
loc_77C2:
        jsr  act_kick                        ; 77C2 20 2A 9D             68CA JSR act_kick
        rts                                  ; 77C5 60                   68CD RTS

; ---- Switch to sub_state 6 (death), play its sound, set a $20-frame delay
start_player_death:
        lda  #$06                            ; 77C6 A9 06                68CE LDA #$06
        sta  sub_state                       ; 77C8 8D 08 2A             68D0 STA <sub_state
        stz  sub_phase                       ; 77CB 9C 0B 2A             68D2 CLR <sub_phase
        stz  sub_step                        ; 77CE 9C 0E 2A             68D4 CLR <sub_step
        jsr  snd_sfx_0a                      ; 77D1 20 E2 F8             68D6 JSR snd_sfx_0a
        ldx  #<($2030)                       ; 77D4 A2 30                68D9 LDD #$2030
        stx  rB                              ; 77D6 86 00
        lda  #>($2030)                       ; 77D8 A9 20
        sta  state_timer                     ; 77DA 8D 06 2A             68DC STA <state_timer
        rts                                  ; 77DD 60                   68DE RTS

; ---- Follow the player: compute the shift, move scroll register and all 24 objects
scroll_camera:
        stz  tmp_50                          ; 77DE 9C 50 2A             68DF CLR <tmp_50
        jsr  compute_scroll_delta            ; 77E1 20 B1 78             68E1 JSR compute_scroll_delta
        jsr  apply_scroll                    ; 77E4 20 59 78             68E4 BSR apply_scroll
        ldx  #<(pl_dead-80)                  ; 77E7 A2 C0                68E6 LDX #pl_dead
        stx  rRX                             ; 77E9 86 01
        ldx  #>(pl_dead-80)                  ; 77EB A2 30
        stx  rRX+1                           ; 77ED 86 02
        lda  #$18                            ; 77EF A9 18                68E9 LDA #$18
loc_77F1:
        ldy  #68                             ; 77F1 A0 44                68EB LDB <<-$0C,X   ; shift every object's x by scroll_delta
        tax                                  ; 77F3 AA
        lda  (rRX),y                         ; 77F4 B1 01
        sta  rB                              ; 77F6 85 00
        sax                                  ; 77F8 22
        tax                                  ; 77F9 AA                   68ED ADDB <scroll_delta
        lda  rB                              ; 77FA A5 00
        clc                                  ; 77FC 18
        adc  scroll_delta                    ; 77FD 6D D3 2A
        sta  rB                              ; 7800 85 00
        sax                                  ; 7802 22
        ldy  #68                             ; 7803 A0 44                68EF STB <<-$0C,X
        tax                                  ; 7805 AA
        lda  rB                              ; 7806 A5 00
        sta  (rRX),y                         ; 7808 91 01
        sax                                  ; 780A 22
        tax                                  ; 780B AA                   68F1 LEAX <$20,X
        clc                                  ; 780C 18
        lda  rRX                             ; 780D A5 01
        adc  #32                             ; 780F 69 20
        sta  rRX                             ; 7811 85 01
        bcc  loc_7817                        ; 7813 90 02
        inc  rRX+1                           ; 7815 E6 02
loc_7817:
        txa                                  ; 7817 8A
        dec  a                               ; 7818 3A                   68F4 DECA
        bne  loc_77F1                        ; 7819 D0 D6                68F5 BNE loc_68EB
        lda  hurry_active                    ; 781B AD 68 30             68F7 LDA hurry_active   ; during the time warning objects 20..23 are moved back (stay fixed on screen)
        beq  loc_7854                        ; 781E F0 34                68FA BEQ loc_690D
        ldx  #<(spr3380_ix-80)               ; 7820 A2 40                68FC LDX #spr3380_ix
        stx  rRX                             ; 7822 86 01
        ldx  #>(spr3380_ix-80)               ; 7824 A2 33
        stx  rRX+1                           ; 7826 86 02
        lda  #$04                            ; 7828 A9 04                68FF LDA #$04
loc_782A:
        ldy  #68                             ; 782A A0 44                6901 LDB <<-$0C,X
        tax                                  ; 782C AA
        lda  (rRX),y                         ; 782D B1 01
        sta  rB                              ; 782F 85 00
        sax                                  ; 7831 22
        tax                                  ; 7832 AA                   6903 SUBB <scroll_delta
        lda  rB                              ; 7833 A5 00
        sec                                  ; 7835 38
        sbc  scroll_delta                    ; 7836 ED D3 2A
        sta  rB                              ; 7839 85 00
        sax                                  ; 783B 22
        ldy  #68                             ; 783C A0 44                6905 STB <<-$0C,X
        tax                                  ; 783E AA
        lda  rB                              ; 783F A5 00
        sta  (rRX),y                         ; 7841 91 01
        sax                                  ; 7843 22
        tax                                  ; 7844 AA                   6907 LEAX <$20,X
        clc                                  ; 7845 18
        lda  rRX                             ; 7846 A5 01
        adc  #32                             ; 7848 69 20
        sta  rRX                             ; 784A 85 01
        bcc  loc_7850                        ; 784C 90 02
        inc  rRX+1                           ; 784E E6 02
loc_7850:
        txa                                  ; 7850 8A
        dec  a                               ; 7851 3A                   690A DECA
        bne  loc_782A                        ; 7852 D0 D6                690B BNE loc_6901
loc_7854:
        rol  a                               ; 7854 2A                   690D RTS
        eor  #1                              ; 7855 49 01
        ror  a                               ; 7857 6A
        rts                                  ; 7858 60

; ---- Step the scroll register and view_pos one pixel per unit of tmp_51
apply_scroll:
        lda  scroll_delta                    ; 7859 AD D3 2A             690E LDA <scroll_delta
        beq  loc_78B0                        ; 785C F0 52                6910 BEQ loc_6935
        lda  scroll_dir                      ; 785E AD D5 2A             6912 LDA <scroll_dir
        bne  loc_788A                        ; 7861 D0 27                6914 BNE loc_6926
loc_7863:
        dec  scroll_y                        ; 7863 CE D4 2A             6916 DEC <scroll_y
        lda  scroll_y                        ; 7866 AD D4 2A             6918 LDA <scroll_y
        ldx  camera_x+1                      ; 7869 AE D1 2A             691A LDD <camera_x
        stx  rB                              ; 786C 86 00
        lda  camera_x                        ; 786E AD D0 2A
        tax                                  ; 7871 AA                   691C ADDD #$0001
        clc                                  ; 7872 18
        lda  rB                              ; 7873 A5 00
        adc  #<($0001)                       ; 7875 69 01
        sta  rB                              ; 7877 85 00
        txa                                  ; 7879 8A
        adc  #>($0001)                       ; 787A 69 00
        sta  camera_x                        ; 787C 8D D0 2A             691F STD <camera_x
        ldx  rB                              ; 787F A6 00
        stx  camera_x+1                      ; 7881 8E D1 2A
        dec  tmp_51                          ; 7884 CE 51 2A             6921 DEC <tmp_51
        bne  loc_7863                        ; 7887 D0 DA                6923 BNE loc_6916
        rts                                  ; 7889 60                   6925 RTS
loc_788A:
        inc  scroll_y                        ; 788A EE D4 2A             6926 INC <scroll_y
        lda  scroll_y                        ; 788D AD D4 2A             6928 LDA <scroll_y
        ldx  camera_x+1                      ; 7890 AE D1 2A             692A LDD <camera_x
        stx  rB                              ; 7893 86 00
        lda  camera_x                        ; 7895 AD D0 2A
        tax                                  ; 7898 AA                   692C SUBD #$0001
        sec                                  ; 7899 38
        lda  rB                              ; 789A A5 00
        sbc  #<($0001)                       ; 789C E9 01
        sta  rB                              ; 789E 85 00
        txa                                  ; 78A0 8A
        sbc  #>($0001)                       ; 78A1 E9 00
        sta  camera_x                        ; 78A3 8D D0 2A             692F STD <camera_x
        ldx  rB                              ; 78A6 A6 00
        stx  camera_x+1                      ; 78A8 8E D1 2A
        dec  tmp_51                          ; 78AB CE 51 2A             6931 DEC <tmp_51
        bne  loc_788A                        ; 78AE D0 DA                6933 BNE loc_6926
loc_78B0:
        rts                                  ; 78B0 60                   6935 RTS

; ---- Signed shift that brings player x to camera_target_x, limited so view_pos stays in 0..$70
compute_scroll_delta:
        ldx  #<(pl_dead-80)                  ; 78B1 A2 C0                6936 LDX #pl_dead
        stx  rRX                             ; 78B3 86 01
        ldx  #>(pl_dead-80)                  ; 78B5 A2 30
        stx  rRX+1                           ; 78B7 86 02
        lda  camera_target_x                 ; 78B9 AD D2 2A             6939 LDA <camera_target_x
        ldy  #68                             ; 78BC A0 44                693B CMPA <<-$0C,X
        cmp  (rRX),y                         ; 78BE D1 01
        beq  loc_7924                        ; 78C0 F0 62                693D BEQ loc_6968
        ldx  #$01                            ; 78C2 A2 01                693F LDB #$01
        stx  rB                              ; 78C4 86 00
        ldy  #68                             ; 78C6 A0 44                6941 SUBA <<-$0C,X
        sec                                  ; 78C8 38
        sbc  (rRX),y                         ; 78C9 F1 01
        bcs  loc_78D2                        ; 78CB B0 05                6943 BCC loc_6947
        stz  rB                              ; 78CD 64 00                6945 CLRB
        eor  #$FF                            ; 78CF 49 FF                6946 NEGA
        inc  a                               ; 78D1 1A
loc_78D2:
        sta  tmp_51                          ; 78D2 8D 51 2A             6947 STA <tmp_51
        ldx  rB                              ; 78D5 A6 00                6949 STB <scroll_dir
        stx  scroll_dir                      ; 78D7 8E D5 2A
        ldx  rB                              ; 78DA A6 00                694B TSTB
        beq  loc_78E1                        ; 78DC F0 03                694C BNE loc_6984
        jmp  loc_7966                        ; 78DE 4C 66 79
loc_78E1:
        ldx  camera_x+1                      ; 78E1 AE D1 2A             694E LDD <camera_x
        stx  rB                              ; 78E4 86 00
        lda  camera_x                        ; 78E6 AD D0 2A
        tax                                  ; 78E9 AA
        ora  rB                              ; 78EA 05 00
        sax                                  ; 78EC 22
        beq  loc_7928                        ; 78ED F0 39                6950 BEQ loc_696B
        cmp  #>($0070)                       ; 78EF C9 00                6952 CMPD #$0070   ; right limit of the stage view
        bne  loc_78F7                        ; 78F1 D0 04
        ldx  rB                              ; 78F3 A6 00
        cpx  #<($0070)                       ; 78F5 E0 70
loc_78F7:
        bcs  loc_7924                        ; 78F7 B0 2B                6956 BCC loc_6968
        ldx  camera_x+1                      ; 78F9 AE D1 2A             6958 LDD <camera_x
        stx  rB                              ; 78FC 86 00
        lda  camera_x                        ; 78FE AD D0 2A
        tax                                  ; 7901 AA                   695A ADDD <tmp_50
        clc                                  ; 7902 18
        lda  rB                              ; 7903 A5 00
        adc  tmp_50+1                        ; 7905 6D 51 2A
        sta  rB                              ; 7908 85 00
        txa                                  ; 790A 8A
        adc  tmp_50                          ; 790B 6D 50 2A
        cmp  #>($0070)                       ; 790E C9 00                695C CMPD #$0070
        bne  loc_7916                        ; 7910 D0 04
        ldx  rB                              ; 7912 A6 00
        cpx  #<($0070)                       ; 7914 E0 70
loc_7916:
        beq  loc_791A                        ; 7916 F0 02                6960 BHI loc_6979
        bcs  loc_793F                        ; 7918 B0 25
loc_791A:
        lda  tmp_51                          ; 791A AD 51 2A             6962 LDA <tmp_51
        eor  #$FF                            ; 791D 49 FF                6964 NEGA
        inc  a                               ; 791F 1A
        sta  scroll_delta                    ; 7920 8D D3 2A             6965 STA <scroll_delta
        rts                                  ; 7923 60                   6967 RTS
loc_7924:
        stz  scroll_delta                    ; 7924 9C D3 2A             6968 CLR <scroll_delta
        rts                                  ; 7927 60                   696A RTS
loc_7928:
        ldy  #68                             ; 7928 A0 44                696B LDA <<-$0C,X
        lda  (rRX),y                         ; 792A B1 01
        cmp  #$80                            ; 792C C9 80                696D CMPA #$80
        bcc  loc_7924                        ; 792E 90 F4                696F BLS loc_6968
        beq  loc_7924                        ; 7930 F0 F2
        sec                                  ; 7932 38                   6971 SUBA #$80
        sbc  #$80                            ; 7933 E9 80
        sta  tmp_51                          ; 7935 8D 51 2A             6973 STA <tmp_51
        eor  #$FF                            ; 7938 49 FF                6975 NEGA
        inc  a                               ; 793A 1A
        sta  scroll_delta                    ; 793B 8D D3 2A             6976 STA <scroll_delta
        rts                                  ; 793E 60                   6978 RTS
loc_793F:
        ldx  #<($0070)                       ; 793F A2 70                6979 LDD #$0070
        stx  rB                              ; 7941 86 00
        lda  #>($0070)                       ; 7943 A9 00
        tax                                  ; 7945 AA                   697C SUBD <camera_x
        sec                                  ; 7946 38
        lda  rB                              ; 7947 A5 00
        sbc  camera_x+1                      ; 7949 ED D1 2A
        sta  rB                              ; 794C 85 00
        txa                                  ; 794E 8A
        sbc  camera_x                        ; 794F ED D0 2A
        ldx  rB                              ; 7952 A6 00                697E STB <tmp_51
        stx  tmp_51                          ; 7954 8E 51 2A
        tax                                  ; 7957 AA                   6980 NEGB
        lda  rB                              ; 7958 A5 00
        eor  #$FF                            ; 795A 49 FF
        inc  a                               ; 795C 1A
        sta  rB                              ; 795D 85 00
        sax                                  ; 795F 22
        ldx  rB                              ; 7960 A6 00                6981 STB <scroll_delta
        stx  scroll_delta                    ; 7962 8E D3 2A
        rts                                  ; 7965 60                   6983 RTS
loc_7966:
        ldx  camera_x+1                      ; 7966 AE D1 2A             6984 LDD <camera_x
        stx  rB                              ; 7969 86 00
        lda  camera_x                        ; 796B AD D0 2A
        tax                                  ; 796E AA
        ora  rB                              ; 796F 05 00
        sax                                  ; 7971 22
        beq  loc_7924                        ; 7972 F0 B0                6986 BEQ loc_6968
        cmp  #>($0070)                       ; 7974 C9 00                6988 CMPD #$0070
        bne  loc_797C                        ; 7976 D0 04
        ldx  rB                              ; 7978 A6 00
        cpx  #<($0070)                       ; 797A E0 70
loc_797C:
        beq  loc_799A                        ; 797C F0 1C                698C BEQ loc_6999
        ldx  camera_x+1                      ; 797E AE D1 2A             698E LDD <camera_x
        stx  rB                              ; 7981 86 00
        lda  camera_x                        ; 7983 AD D0 2A
        tax                                  ; 7986 AA                   6990 SUBD <tmp_50
        sec                                  ; 7987 38
        lda  rB                              ; 7988 A5 00
        sbc  tmp_50+1                        ; 798A ED 51 2A
        txa                                  ; 798D 8A
        sbc  tmp_50                          ; 798E ED 50 2A
        bcc  loc_79AF                        ; 7991 90 1C                6992 BCS loc_69A7
        lda  tmp_51                          ; 7993 AD 51 2A             6994 LDA <tmp_51
        sta  scroll_delta                    ; 7996 8D D3 2A             6996 STA <scroll_delta
        rts                                  ; 7999 60                   6998 RTS
loc_799A:
        ldy  #68                             ; 799A A0 44                6999 LDA <<-$0C,X
        lda  (rRX),y                         ; 799C B1 01
        cmp  #$80                            ; 799E C9 80                699B CMPA #$80
        bcs  loc_7924                        ; 79A0 B0 82                699D BCC loc_6968
        sec                                  ; 79A2 38                   699F SUBA #$80
        sbc  #$80                            ; 79A3 E9 80
        eor  #$FF                            ; 79A5 49 FF                69A1 NEGA
        inc  a                               ; 79A7 1A
        sta  tmp_51                          ; 79A8 8D 51 2A             69A2 STA <tmp_51
        sta  scroll_delta                    ; 79AB 8D D3 2A             69A4 STA <scroll_delta
        rts                                  ; 79AE 60                   69A6 RTS
loc_79AF:
        ldx  camera_x+1                      ; 79AF AE D1 2A             69A7 LDD <camera_x
        stx  rB                              ; 79B2 86 00
        lda  camera_x                        ; 79B4 AD D0 2A
        ldx  rB                              ; 79B7 A6 00                69A9 STB <tmp_51
        stx  tmp_51                          ; 79B9 8E 51 2A
        ldx  rB                              ; 79BC A6 00                69AB STB <scroll_delta
        stx  scroll_delta                    ; 79BE 8E D3 2A
        rts                                  ; 79C1 60                   69AD RTS

; ---- sub_state 5
game_stage_clear:
        lda  sub_phase                       ; 79C2 AD 0B 2A             6A3C LDA <sub_phase
        asl  a                               ; 79C5 0A                   6A3E LSLA
        ldx  #<(stage_clear_tbl-80)          ; 79C6 A2 9D                6A3F LDY #stage_clear_tbl
        stx  rRY                             ; 79C8 86 03
        ldx  #>(stage_clear_tbl-80)          ; 79CA A2 CB
        stx  rRY+1                           ; 79CC 86 04
        clc                                  ; 79CE 18                   6A43 JSR [A,Y]
        adc  #80                             ; 79CF 69 50
        tay                                  ; 79D1 A8
        lda  (rRY),y                         ; 79D2 B1 03
        sta  rJ+1                            ; 79D4 85 0C
        iny                                  ; 79D6 C8
        lda  (rRY),y                         ; 79D7 B1 03
        sta  rJ                              ; 79D9 85 0B
        jsr  rcall_J                         ; 79DB 20 98 E2
        jsr  get_sprite_flip                 ; 79DE 20 82 E6             6A45 JSR get_sprite_flip
        jmp  build_sprite_buffer             ; 79E1 4C 3C BD             6A48 JMP build_sprite_buffer
clear_raise_difficulty:
        ldx  #<(hit_dir_unused-80)           ; 79E4 A2 38                6A4B LDU #hit_dir_unused
        stx  rRU                             ; 79E6 86 05
        ldx  #>(hit_dir_unused-80)           ; 79E8 A2 2A
        stx  rRU+1                           ; 79EA 86 06
        ldx  #<($0009)                       ; 79EC A2 09                6A4E LDD #$0009
        stx  rB                              ; 79EE 86 00
        lda  #>($0009)                       ; 79F0 A9 00
loc_79F2:
        ldy  #80                             ; 79F2 A0 50                6A51 STA ,U+
        sta  (rRU),y                         ; 79F4 91 05
        inc  rRU                             ; 79F6 E6 05
        bne  loc_79FC                        ; 79F8 D0 02
        inc  rRU+1                           ; 79FA E6 06
loc_79FC:
        dec  rB                              ; 79FC C6 00                6A53 DECB
        bne  loc_79F2                        ; 79FE D0 F2                6A54 BNE loc_6A51
        ldx  difficulty_level                ; 7A00 AE 7B 2A             6A56 LDB <difficulty_level
        stx  rB                              ; 7A03 86 00
        inc  rB                              ; 7A05 E6 00                6A58 INCB
        ldx  rB                              ; 7A07 A6 00                6A59 CMPB #$1F
        cpx  #$1F                            ; 7A09 E0 1F
        bcc  loc_7A13                        ; 7A0B 90 06                6A5B BLS loc_6A5F
        beq  loc_7A13                        ; 7A0D F0 04
        ldx  #$1F                            ; 7A0F A2 1F                6A5D LDB #$1F
        stx  rB                              ; 7A11 86 00
loc_7A13:
        ldx  rB                              ; 7A13 A6 00                6A5F STB <difficulty_level
        stx  difficulty_level                ; 7A15 8E 7B 2A
        ldx  rB                              ; 7A18 A6 00                6A61 STB <difficulty
        stx  difficulty                      ; 7A1A 8E 7C 2A
        inc  sub_phase                       ; 7A1D EE 0B 2A             6A63 INC <sub_phase
        rts                                  ; 7A20 60                   6A65 RTS
clear_wait_exit:
        lda  pl_airborne                     ; 7A21 AD 13 31             6A66 LDA pl_airborne   ; let the player finish the current movement first
        beq  loc_7A32                        ; 7A24 F0 0C                6A69 BEQ loc_6A77
        jsr  player_update                   ; 7A26 20 BF 85             6A6B JSR player_update
        jsr  update_enemies                  ; 7A29 20 D1 5E             6A6E JSR update_enemies
        jsr  scroll_camera                   ; 7A2C 20 DE 77             6A71 JSR scroll_camera
        jmp  redraw_edge_column              ; 7A2F 4C 1F E8             6A74 JMP redraw_edge_column
loc_7A32:
        lda  pl_body_attr                    ; 7A32 AD 09 31             6A77 LDA pl_body_attr
        and  #$FC                            ; 7A35 29 FC                6A7A ANDA #$FC
        sta  pl_body_attr                    ; 7A37 8D 09 31             6A7C STA pl_body_attr
        lda  clear_timer                     ; 7A3A AD 31 30             6A7F LDA clear_timer
        cmp  #$01                            ; 7A3D C9 01                6A82 CMPA #$01
        beq  loc_7A44                        ; 7A3F F0 03                6A84 BEQ loc_6A89
        jmp  round_clear_sequence            ; 7A41 4C 55 8E             6A86 JMP round_clear_sequence   ; run the exit sequence until clear_timer ($3031) reaches 1
loc_7A44:
        stz  clear_timer                     ; 7A44 9C 31 30             6A89 CLR clear_timer
        stz  contact_lock                    ; 7A47 9C 32 30             6A8C CLR contact_lock
        stz  flyby_state                     ; 7A4A 9C 9B 2A             6A8F CLR <flyby_state
        inc  sub_phase                       ; 7A4D EE 0B 2A             6A91 INC <sub_phase
        rts                                  ; 7A50 60                   6A93 RTS
clear_pause:
        inc  sub_phase                       ; 7A51 EE 0B 2A             6A94 INC <sub_phase
        rts                                  ; 7A54 60                   6A96 RTS
clear_next_stage:
        inc  stage_in_loop                   ; 7A55 EE 79 2A             6A97 INC <stage_in_loop
        lda  stage_in_loop                   ; 7A58 AD 79 2A             6A99 LDA <stage_in_loop
        cmp  #$05                            ; 7A5B C9 05                6A9B CMPA #$05   ; five stages, then the loop counter advances
        bcc  loc_7A65                        ; 7A5D 90 06                6A9D BCS loc_6AA3
        inc  loop_count                      ; 7A5F EE 7A 2A             6A9F INC <loop_count
        stz  stage_in_loop                   ; 7A62 9C 79 2A             6AA1 CLR <stage_in_loop
loc_7A65:
        jsr  clear_work_ram                  ; 7A65 20 12 7D             6AA3 JSR clear_work_ram
        inc  screen_busy                     ; 7A68 EE 6A 2A             6AA6 INC <screen_busy
        stz  rB                              ; 7A6B 64 00                6AA8 LDD #$0000
        lda  #>($0000)                       ; 7A6D A9 00
        jsr  post_task                       ; 7A6F 20 37 FA             6AAB JSR post_task
        inc  sub_phase                       ; 7A72 EE 0B 2A             6AAE INC <sub_phase
        rts                                  ; 7A75 60                   6AB0 RTS
clear_reset_wave:
        ldx  screen_busy                     ; 7A76 AE 6A 2A             6AB1 TST <screen_busy
        bne  loc_7A89                        ; 7A79 D0 0E                6AB3 BNE loc_6ABF
        stz  boss_round                      ; 7A7B 9C 98 2A             6AB5 CLR <boss_round
        lda  #$15                            ; 7A7E A9 15                6AB7 LDA #$15   ; 21 enemies for later stages
        sta  enemies_left                    ; 7A80 8D 87 2A             6AB9 STA <enemies_left
        stz  stage_phase                     ; 7A83 9C 9A 2A             6ABB CLR <stage_phase
        inc  sub_phase                       ; 7A86 EE 0B 2A             6ABD INC <sub_phase
loc_7A89:
        rts                                  ; 7A89 60                   6ABF RTS
clear_to_intro:
        lda  #$02                            ; 7A8A A9 02                6AC0 LDA #$02
        sta  sub_state                       ; 7A8C 8D 08 2A             6AC2 STA <sub_state
        stz  sub_phase                       ; 7A8F 9C 0B 2A             6AC4 CLR <sub_phase
        stz  sub_step                        ; 7A92 9C 0E 2A             6AC6 CLR <sub_step
        rts                                  ; 7A95 60                   6AC8 RTS

; ---- sub_state 6
game_death:
        lda  sub_phase                       ; 7A96 AD 0B 2A             6AC9 LDA <sub_phase
        asl  a                               ; 7A99 0A                   6ACB LSLA
        ldx  #<(life_lost_tbl-80)            ; 7A9A A2 A9                6ACC LDY #life_lost_tbl
        stx  rRY                             ; 7A9C 86 03
        ldx  #>(life_lost_tbl-80)            ; 7A9E A2 CB
        stx  rRY+1                           ; 7AA0 86 04
        clc                                  ; 7AA2 18                   6AD0 JSR [A,Y]
        adc  #80                             ; 7AA3 69 50
        tay                                  ; 7AA5 A8
        lda  (rRY),y                         ; 7AA6 B1 03
        sta  rJ+1                            ; 7AA8 85 0C
        iny                                  ; 7AAA C8
        lda  (rRY),y                         ; 7AAB B1 03
        sta  rJ                              ; 7AAD 85 0B
        jsr  rcall_J                         ; 7AAF 20 98 E2
        jsr  get_sprite_flip                 ; 7AB2 20 82 E6             6AD2 JSR get_sprite_flip
        jmp  build_sprite_buffer             ; 7AB5 4C 3C BD             6AD5 JMP build_sprite_buffer
death_delay:
        ldx  difficulty_level                ; 7AB8 AE 7B 2A             6AD8 LDB <difficulty_level
        stx  rB                              ; 7ABB 86 00
        ldx  rB                              ; 7ABD A6 00                6ADA STB <difficulty
        stx  difficulty                      ; 7ABF 8E 7C 2A
        dec  state_timer                     ; 7AC2 CE 06 2A             6ADC DEC <state_timer
        bne  loc_7ACD                        ; 7AC5 D0 06                6ADE BNE loc_6AE5
        jsr  snd_stop_music_08               ; 7AC7 20 9D F9             6AE0 JSR snd_stop_music_08
        inc  sub_phase                       ; 7ACA EE 0B 2A             6AE3 INC <sub_phase
loc_7ACD:
        rts                                  ; 7ACD 60                   6AE5 RTS
death_wait_animation:
        jsr  death_animate                   ; 7ACE 20 DD 7A             6AE6 BSR death_animate
        ldy  #89                             ; 7AD1 A0 59                6AE8 TST <<9,X
        tax                                  ; 7AD3 AA
        lda  (rRX),y                         ; 7AD4 B1 01
        sax                                  ; 7AD6 22
        bne  loc_7ADC                        ; 7AD7 D0 03                6AEA BNE loc_6AEE
        inc  sub_phase                       ; 7AD9 EE 0B 2A             6AEC INC <sub_phase
loc_7ADC:
        rts                                  ; 7ADC 60                   6AEE RTS

; ---- Move the player's image into objects 22-23 and animate the fall for $B0 frames; returns X = $33D0
death_animate:
        stz  pl_limb_on                      ; 7ADD 9C 40 31             6AEF CLR pl_limb_on
        lda  round_end_flag                  ; 7AE0 AD C2 2A             6AF2 LDA <round_end_flag
        cmp  #$02                            ; 7AE3 C9 02                6AF4 CMPA #$02   ; 2 = died by time out: print "TIME OVER"
        bne  loc_7B02                        ; 7AE5 D0 1B                6AF6 BNE loc_6B08
        ldx  #<(vram_3F80-80)                ; 7AE7 A2 30                6AF8 LDX #vram_3F80
        stx  rRX                             ; 7AE9 86 01
        ldx  #>(vram_3F80-80)                ; 7AEB A2 3F
        stx  rRX+1                           ; 7AED 86 02
        ldx  #<(msg_time_over-80)            ; 7AEF A2 EF                6AFB LDU #msg_time_over
        stx  rRU                             ; 7AF1 86 05
        ldx  #>(msg_time_over-80)            ; 7AF3 A2 CB
        stx  rRU+1                           ; 7AF5 86 06
        jsr  scrolled_text_addr              ; 7AF7 20 99 7C             6AFE JSR scrolled_text_addr
        lda  #$00                            ; 7AFA A9 00                6B01 LDA #$00
        jsr  print_string_body               ; 7AFC 20 61 B3             6B03 JSR print_string_body
        stz  round_end_flag                  ; 7AFF 9C C2 2A             6B06 CLR <round_end_flag
loc_7B02:
        lda  death_anim_on                   ; 7B02 AD DA 33             6B08 LDA death_anim_on
        cmp  #$B0                            ; 7B05 C9 B0                6B0B CMPA #$B0
        beq  loc_7B78                        ; 7B07 F0 6F                6B0D BEQ loc_6B42
        lda  pl_body_code+1                  ; 7B09 AD 09 31             6B0F LDX pl_body_code
        sec                                  ; 7B0C 38
        sbc  #80                             ; 7B0D E9 50
        sta  rRX                             ; 7B0F 85 01
        lda  pl_body_code                    ; 7B11 AD 08 31
        sbc  #0                              ; 7B14 E9 00
        sta  rRX+1                           ; 7B16 85 02
        lda  pl_x                            ; 7B18 AD 04 31             6B12 LDA pl_x
        ldx  pl_y                            ; 7B1B AE 06 31             6B15 LDB pl_y
        stx  rB                              ; 7B1E 86 00
        stz  pl_body_on                      ; 7B20 9C 00 31             6B18 CLR pl_body_on
        sta  spr33C0_x                       ; 7B23 8D C4 33             6B1B STA spr33C0_x
        ldx  rB                              ; 7B26 A6 00                6B1E STB spr33C0_y
        stx  spr33C0_y                       ; 7B28 8E C6 33
        tax                                  ; 7B2B AA                   6B21 STX spr33C0_code
        clc                                  ; 7B2C 18
        lda  rRX                             ; 7B2D A5 01
        adc  #80                             ; 7B2F 69 50
        sta  spr33C0_code+1                  ; 7B31 8D C9 33
        lda  rRX+1                           ; 7B34 A5 02
        adc  #0                              ; 7B36 69 00
        sta  spr33C0_code                    ; 7B38 8D C8 33
        sax                                  ; 7B3B 22
        sta  popup_score_sprite              ; 7B3C 8D C0 33             6B24 STA popup_score_sprite
        lda  pl_upper_code+1                 ; 7B3F AD 29 31             6B27 LDX pl_upper_code
        sec                                  ; 7B42 38
        sbc  #80                             ; 7B43 E9 50
        sta  rRX                             ; 7B45 85 01
        lda  pl_upper_code                   ; 7B47 AD 28 31
        sbc  #0                              ; 7B4A E9 00
        sta  rRX+1                           ; 7B4C 85 02
        lda  pl_upper_x                      ; 7B4E AD 24 31             6B2A LDA pl_upper_x
        ldx  pl_upper_y                      ; 7B51 AE 26 31             6B2D LDB pl_upper_y
        stx  rB                              ; 7B54 86 00
        stz  pl_upper_on                     ; 7B56 9C 20 31             6B30 CLR pl_upper_on
        sta  spr33E0_x                       ; 7B59 8D E4 33             6B33 STA spr33E0_x
        ldx  rB                              ; 7B5C A6 00                6B36 STB spr33E0_y
        stx  spr33E0_y                       ; 7B5E 8E E6 33
        tax                                  ; 7B61 AA                   6B39 STX spr33E0_code
        clc                                  ; 7B62 18
        lda  rRX                             ; 7B63 A5 01
        adc  #80                             ; 7B65 69 50
        sta  spr33E0_code+1                  ; 7B67 8D E9 33
        lda  rRX+1                           ; 7B6A A5 02
        adc  #0                              ; 7B6C 69 00
        sta  spr33E0_code                    ; 7B6E 8D E8 33
        sax                                  ; 7B71 22
        sta  popup_fx_sprite                 ; 7B72 8D E0 33             6B3C STA popup_fx_sprite
        stz  death_anim_on                   ; 7B75 9C DA 33             6B3F CLR death_anim_on
loc_7B78:
        ldx  #<(spr33C0_ix-80)               ; 7B78 A2 80                6B42 LDX #spr33C0_ix   ; copy position to the second half (16 pixels on)
        stx  rRX                             ; 7B7A 86 01
        ldx  #>(spr33C0_ix-80)               ; 7B7C A2 33
        stx  rRX+1                           ; 7B7E 86 02
        ldy  #68                             ; 7B80 A0 44                6B45 LDA <<-$0C,X
        lda  (rRX),y                         ; 7B82 B1 01
        clc                                  ; 7B84 18                   6B47 ADDA #$10
        adc  #$10                            ; 7B85 69 10
        sta  spr33E0_x                       ; 7B87 8D E4 33             6B49 STA spr33E0_x
        ldy  #70                             ; 7B8A A0 46                6B4C LDA <<-$0A,X
        lda  (rRX),y                         ; 7B8C B1 01
        sta  spr33E0_y                       ; 7B8E 8D E6 33             6B4E STA spr33E0_y
        ldy  #90                             ; 7B91 A0 5A                6B51 LDA <<$0A,X
        lda  (rRX),y                         ; 7B93 B1 01
        bne  loc_7BD9                        ; 7B95 D0 42                6B53 BNE loc_6B7D
        lda  #$01                            ; 7B97 A9 01                6B55 LDA #$01
        ldx  #<(cram_39C3)                   ; 7B99 A2 C3                6B57 STA cram_39C3   ; first frame only from here
        stx  rP                              ; 7B9B 86 07
        ldx  #>(cram_39C3)                   ; 7B9D A2 39
        stx  rP+1                            ; 7B9F 86 08
        cly                                  ; 7BA1 C2
        jsr  vputP                           ; 7BA2 20 8F E5
        lda  #$B0                            ; 7BA5 A9 B0                6B5A LDA #$B0
        ldy  #89                             ; 7BA7 A0 59                6B5C STA <<9,X
        sta  (rRX),y                         ; 7BA9 91 01
        ldy  #90                             ; 7BAB A0 5A                6B5E STA <<$0A,X
        sta  (rRX),y                         ; 7BAD 91 01
        lda  hurry_active                    ; 7BAF AD 68 30             6B60 LDA hurry_active
        bne  loc_7BB4                        ; 7BB2 D0 00                6B63 BNE loc_6B65
loc_7BB4:
        ldx  #<(player_anim_tbl-80)          ; 7BB4 A2 82                6B65 LDU #player_anim_tbl
        stx  rRU                             ; 7BB6 86 05
        ldx  #>(player_anim_tbl-80)          ; 7BB8 A2 CF
        stx  rRU+1                           ; 7BBA 86 06
        ldx  #$07                            ; 7BBC A2 07                6B68 LDB #$07
        stx  rB                              ; 7BBE 86 00
        ldy  #73                             ; 7BC0 A0 49                6B6A LDA <<-7,X
        lda  (rRX),y                         ; 7BC2 B1 01
        and  #$FC                            ; 7BC4 29 FC                6B6C ANDA #$FC
        ldy  #73                             ; 7BC6 A0 49                6B6E STA <<-7,X
        sta  (rRX),y                         ; 7BC8 91 01
        jsr  start_anim_2sprite              ; 7BCA 20 E9 FA             6B70 JSR start_anim_2sprite
        lda  flyby_state                     ; 7BCD AD 9B 2A             6B73 LDA <flyby_state
        cmp  #$01                            ; 7BD0 C9 01                6B75 CMPA #$01
        bne  loc_7BD9                        ; 7BD2 D0 05                6B77 BNE loc_6B7D
        lda  #$02                            ; 7BD4 A9 02                6B79 LDA #$02
        sta  flyby_state                     ; 7BD6 8D 9B 2A             6B7B STA <flyby_state
loc_7BD9:
        lda  stage_x2                        ; 7BD9 AD B9 2A             6B7D LDA <stage_x2
        cmp  #$04                            ; 7BDC C9 04                6B7F CMPA #$04
        bne  loc_7BE0                        ; 7BDE D0 00                6B81 BNE loc_6B83
loc_7BE0:
        ldx  #<(vram_3D83-80)                ; 7BE0 A2 33                6B83 LDY #vram_3D83
        stx  rRY                             ; 7BE2 86 03
        ldx  #>(vram_3D83-80)                ; 7BE4 A2 3D
        stx  rRY+1                           ; 7BE6 86 04
        ldx  #$01                            ; 7BE8 A2 01                6B87 LDB #$01
        stx  rB                              ; 7BEA 86 00
        lda  frame_count_lo                  ; 7BEC AD 20 2A             6B89 LDA <frame_count_lo
        and  #$08                            ; 7BEF 29 08                6B8B ANDA #$08
        beq  loc_7BF5                        ; 7BF1 F0 02                6B8D BEQ loc_6B90
        stz  rB                              ; 7BF3 64 00                6B8F CLRB
loc_7BF5:
        ldy  #80                             ; 7BF5 A0 50                6B90 STB >-$400,Y   ; blink two colour cells of the HUD column
        tax                                  ; 7BF7 AA
        lda  rB                              ; 7BF8 A5 00
        phx                                  ; 7BFA DA
        jsr  vput4Y                          ; 7BFB 20 3A E5
        plx                                  ; 7BFE FA
        sax                                  ; 7BFF 22
        ldy  #112                            ; 7C00 A0 70                6B94 STB >-$3E0,Y
        tax                                  ; 7C02 AA
        lda  rB                              ; 7C03 A5 00
        phx                                  ; 7C05 DA
        jsr  vput4Y                          ; 7C06 20 3A E5
        plx                                  ; 7C09 FA
        sax                                  ; 7C0A 22
        jsr  step_anim_2sprite               ; 7C0B 20 0C FB             6B98 JSR step_anim_2sprite
        ldy  #89                             ; 7C0E A0 59                6B9B DEC <<9,X
        tax                                  ; 7C10 AA
        lda  (rRX),y                         ; 7C11 B1 01
        dec  a                               ; 7C13 3A
        sta  (rRX),y                         ; 7C14 91 01
        sax                                  ; 7C16 22
        bne  loc_7C4A                        ; 7C17 D0 31                6B9D BNE loc_6BAD
        ldy  #90                             ; 7C19 A0 5A                6B9F CLR <<$0A,X
        tax                                  ; 7C1B AA
        cla                                  ; 7C1C 62
        sta  (rRX),y                         ; 7C1D 91 01
        sax                                  ; 7C1F 22
        ldy  #82                             ; 7C20 A0 52                6BA1 CLR <<2,X
        tax                                  ; 7C22 AA
        cla                                  ; 7C23 62
        sta  (rRX),y                         ; 7C24 91 01
        sax                                  ; 7C26 22
        ldy  #83                             ; 7C27 A0 53                6BA3 CLR <<3,X
        tax                                  ; 7C29 AA
        cla                                  ; 7C2A 62
        sta  (rRX),y                         ; 7C2B 91 01
        sax                                  ; 7C2D 22
        ldy  #89                             ; 7C2E A0 59                6BA5 CLR <<9,X
        tax                                  ; 7C30 AA
        cla                                  ; 7C31 62
        sta  (rRX),y                         ; 7C32 91 01
        sax                                  ; 7C34 22
        ldy  #84                             ; 7C35 A0 54                6BA7 CLR <<4,X
        tax                                  ; 7C37 AA
        cla                                  ; 7C38 62
        sta  (rRX),y                         ; 7C39 91 01
        sax                                  ; 7C3B 22
        ldy  #85                             ; 7C3C A0 55                6BA9 CLR <<5,X
        tax                                  ; 7C3E AA
        cla                                  ; 7C3F 62
        sta  (rRX),y                         ; 7C40 91 01
        sax                                  ; 7C42 22
        ldy  #88                             ; 7C43 A0 58                6BAB CLR <<8,X
        tax                                  ; 7C45 AA
        cla                                  ; 7C46 62
        sta  (rRX),y                         ; 7C47 91 01
        sax                                  ; 7C49 22
loc_7C4A:
        rts                                  ; 7C4A 60                   6BAD RTS
death_lose_life:
        lda  #$30                            ; 7C4B A9 30                6BAE LDA #$30
        sta  state_timer                     ; 7C4D 8D 06 2A             6BB0 STA <state_timer
        dec  lives                           ; 7C50 CE 78 2A             6BB2 DEC <lives   ; lose one life
        bne  loc_7C8D                        ; 7C53 D0 38                6BB4 BNE loc_6BDA
        stz  intro_done                      ; 7C55 9C 99 2A             6BB6 CLR <intro_done
        lda  #$FE                            ; 7C58 A9 FE                6BB8 LDA #$FE
        sta  state_timer                     ; 7C5A 8D 06 2A             6BBA STA <state_timer
        jsr  snd_music_04                    ; 7C5D 20 BE F9             6BBC JSR snd_music_04
        ldx  #<(msg_game_over_life-80)       ; 7C60 A2 C9                6BBF LDU #msg_game_over_life   ; none left: "GAME OVER"
        stx  rRU                             ; 7C62 86 05
        ldx  #>(msg_game_over_life-80)       ; 7C64 A2 CB
        stx  rRU+1                           ; 7C66 86 06
        jsr  scrolled_addr_row60             ; 7C68 20 91 7C             6BC2 BSR scrolled_addr_row60
        lda  #$00                            ; 7C6B A9 00                6BC4 LDA #$00
        jsr  print_string_body               ; 7C6D 20 61 B3             6BC6 JSR print_string_body
        ldx  #<(msg_player_one_life-80)      ; 7C70 A2 B1                6BC9 LDU #msg_player_one_life   ; followed by "PLAYER ONE" or "PLAYER TWO"
        stx  rRU                             ; 7C72 86 05
        ldx  #>(msg_player_one_life-80)      ; 7C74 A2 CB
        stx  rRU+1                           ; 7C76 86 06
        ldx  cur_player                      ; 7C78 AE 1C 2A             6BCC TST <cur_player
        beq  loc_7C85                        ; 7C7B F0 08                6BCE BEQ loc_6BD3
        ldx  #<(msg_player_two_life-80)      ; 7C7D A2 BD                6BD0 LDU #msg_player_two_life
        stx  rRU                             ; 7C7F 86 05
        ldx  #>(msg_player_two_life-80)      ; 7C81 A2 CB
        stx  rRU+1                           ; 7C83 86 06
loc_7C85:
        jsr  scrolled_addr_row60             ; 7C85 20 91 7C             6BD3 BSR scrolled_addr_row60
        lda  #$00                            ; 7C88 A9 00                6BD5 LDA #$00
        jsr  print_string_body               ; 7C8A 20 61 B3             6BD7 JSR print_string_body
loc_7C8D:
        inc  sub_phase                       ; 7C8D EE 0B 2A             6BDA INC <sub_phase
        rts                                  ; 7C90 60                   6BDC RTS

; ---- scrolled_text_addr with base $3F60
scrolled_addr_row60:
        ldx  #<(vram_3F60-80)                ; 7C91 A2 10                6BDD LDX #vram_3F60
        stx  rRX                             ; 7C93 86 01
        ldx  #>(vram_3F60-80)                ; 7C95 A2 3F
        stx  rRX+1                           ; 7C97 86 02

; ---- X = video address: compensate for view_pos, add the offset byte at U (first byte of the record)
scrolled_text_addr:
        lda  camera_x_lo                     ; 7C99 AD D1 2A             6BE0 LDA <camera_x_lo
        lsr  a                               ; 7C9C 4A                   6BE2 LSRA
        lsr  a                               ; 7C9D 4A                   6BE3 LSRA
        lsr  a                               ; 7C9E 4A                   6BE4 LSRA
        ldx  #$20                            ; 7C9F A2 20                6BE5 LDB #$20
        stx  rB                              ; 7CA1 86 00
        jsr  mul8                            ; 7CA3 20 D4 E5             6BE7 MUL
        eor  #$FF                            ; 7CA6 49 FF                6BE8 COMA
        tax                                  ; 7CA8 AA                   6BE9 COMB
        lda  rB                              ; 7CA9 A5 00
        eor  #$FF                            ; 7CAB 49 FF
        sta  rB                              ; 7CAD 85 00
        sax                                  ; 7CAF 22
        tax                                  ; 7CB0 AA                   6BEA ADDD #$0001
        clc                                  ; 7CB1 18
        lda  rB                              ; 7CB2 A5 00
        adc  #<($0001)                       ; 7CB4 69 01
        sta  rB                              ; 7CB6 85 00
        txa                                  ; 7CB8 8A
        adc  #>($0001)                       ; 7CB9 69 00
        tax                                  ; 7CBB AA                   6BED LEAX D,X
        clc                                  ; 7CBC 18
        lda  rB                              ; 7CBD A5 00
        adc  rRX                             ; 7CBF 65 01
        sta  rRX                             ; 7CC1 85 01
        txa                                  ; 7CC3 8A
        adc  rRX+1                           ; 7CC4 65 02
        sta  rRX+1                           ; 7CC6 85 02
        ldx  rRX+1                           ; 7CC8 A6 02                6BEF CMPX #$3C00
        cpx  #>($3C00-80)                    ; 7CCA E0 3B
        bne  loc_7CD2                        ; 7CCC D0 04
        ldx  rRX                             ; 7CCE A6 01
        cpx  #<($3C00-80)                    ; 7CD0 E0 B0
loc_7CD2:
        bcs  loc_7CE3                        ; 7CD2 B0 0F                6BF2 BCC loc_6BF8
        tax                                  ; 7CD4 AA                   6BF4 LEAX >$400,X
        clc                                  ; 7CD5 18
        lda  rRX                             ; 7CD6 A5 01
        adc  #<(1024)                        ; 7CD8 69 00
        sta  rRX                             ; 7CDA 85 01
        lda  rRX+1                           ; 7CDC A5 02
        adc  #>(1024)                        ; 7CDE 69 04
        sta  rRX+1                           ; 7CE0 85 02
        txa                                  ; 7CE2 8A
loc_7CE3:
        ldy  #80                             ; 7CE3 A0 50                6BF8 LDB ,U+
        lda  (rRU),y                         ; 7CE5 B1 05
        sta  rB                              ; 7CE7 85 00
        inc  rRU                             ; 7CE9 E6 05
        bne  loc_7CEF                        ; 7CEB D0 02
        inc  rRU+1                           ; 7CED E6 06
loc_7CEF:
        tax                                  ; 7CEF AA                   6BFA ABX
        clc                                  ; 7CF0 18
        lda  rRX                             ; 7CF1 A5 01
        adc  rB                              ; 7CF3 65 00
        sta  rRX                             ; 7CF5 85 01
        bcc  loc_7CFB                        ; 7CF7 90 02
        inc  rRX+1                           ; 7CF9 E6 02
loc_7CFB:
        txa                                  ; 7CFB 8A
        rts                                  ; 7CFC 60                   6BFB RTS
death_wait_end:
        dec  state_timer                     ; 7CFD CE 06 2A             6BFC DEC <state_timer
        bne  loc_7D11                        ; 7D00 D0 0F                6BFE BNE loc_6C0B
        jsr  snd_stop_all                    ; 7D02 20 95 F8             6C00 JSR snd_stop_all
        jsr  clear_work_ram                  ; 7D05 20 12 7D             6C03 BSR clear_work_ram
        inc  sub_state                       ; 7D08 EE 08 2A             6C05 INC <sub_state
        stz  sub_phase                       ; 7D0B 9C 0B 2A             6C07 CLR <sub_phase
        stz  sub_step                        ; 7D0E 9C 0E 2A             6C09 CLR <sub_step
loc_7D11:
        rts                                  ; 7D11 60                   6C0B RTS

; ---- Zero $3030-$33FF (game work variables and objects)
clear_work_ram:
        ldx  #<(work_vars-80)                ; 7D12 A2 E0                6C0C LDX #work_vars
        stx  rRX                             ; 7D14 86 01
        ldx  #>(work_vars-80)                ; 7D16 A2 2F
        stx  rRX+1                           ; 7D18 86 02
        ldx  #<($0000-80)                    ; 7D1A A2 B0                6C0F LDU #$0000
        stx  rRU                             ; 7D1C 86 05
        ldx  #>($0000-80)                    ; 7D1E A2 FF
        stx  rRU+1                           ; 7D20 86 06
loc_7D22:
        ldy  #81                             ; 7D22 A0 51                6C12 STU ,X++
        tax                                  ; 7D24 AA
        clc                                  ; 7D25 18
        lda  rRU                             ; 7D26 A5 05
        adc  #80                             ; 7D28 69 50
        sta  (rRX),y                         ; 7D2A 91 01
        dey                                  ; 7D2C 88
        lda  rRU+1                           ; 7D2D A5 06
        adc  #0                              ; 7D2F 69 00
        sta  (rRX),y                         ; 7D31 91 01
        sax                                  ; 7D33 22
        tax                                  ; 7D34 AA
        clc                                  ; 7D35 18
        lda  rRX                             ; 7D36 A5 01
        adc  #2                              ; 7D38 69 02
        sta  rRX                             ; 7D3A 85 01
        bcc  loc_7D40                        ; 7D3C 90 02
        inc  rRX+1                           ; 7D3E E6 02
loc_7D40:
        txa                                  ; 7D40 8A
        ldx  rRX+1                           ; 7D41 A6 02                6C14 CMPX #$3400
        cpx  #>($3400-80)                    ; 7D43 E0 33
        bne  loc_7D4B                        ; 7D45 D0 04
        ldx  rRX                             ; 7D47 A6 01
        cpx  #<($3400-80)                    ; 7D49 E0 B0
loc_7D4B:
        bcc  loc_7D22                        ; 7D4B 90 D5                6C17 BCS loc_6C12
        rts                                  ; 7D4D 60                   6C19 RTS

; ---- sub_state 7: high-score entry and hand-over, stepped by sub_phase
game_after_death:
        lda  sub_phase                       ; 7D4E AD 0B 2A             6C1A LDA <sub_phase
        asl  a                               ; 7D51 0A                   6C1C LSLA
        ldx  #<(game_over_tbl-80)            ; 7D52 A2 FA                6C1D LDY #game_over_tbl
        stx  rRY                             ; 7D54 86 03
        ldx  #>(game_over_tbl-80)            ; 7D56 A2 CB
        stx  rRY+1                           ; 7D58 86 04
        clc                                  ; 7D5A 18                   6C21 JMP [A,Y]
        adc  #80                             ; 7D5B 69 50
        tay                                  ; 7D5D A8
        lda  (rRY),y                         ; 7D5E B1 03
        sta  rJ+1                            ; 7D60 85 0C
        iny                                  ; 7D62 C8
        lda  (rRY),y                         ; 7D63 B1 03
        sta  rJ                              ; 7D65 85 0B
        jmp  (rJ+$2000)                      ; 7D67 6C 0B 20
gameover_check_lives:
        ldx  lives                           ; 7D6A AE 78 2A             6C23 TST <lives
        beq  loc_7D72                        ; 7D6D F0 03                6C25 LBNE next_turn_or_end   ; lives left: go straight to the next turn
        jmp  next_turn_or_end                ; 7D6F 4C 04 81
loc_7D72:
        ldx  two_player_game                 ; 7D72 AE 1D 2A             6C29 TST <two_player_game
        beq  loc_7D89                        ; 7D75 F0 12                6C2B BEQ loc_6C3A
        stz  rB                              ; 7D77 64 00                6C2D LDD #$0100
        lda  #>($0100)                       ; 7D79 A9 01
        ldx  cur_player                      ; 7D7B AE 1C 2A             6C30 TST <cur_player
        beq  loc_7D86                        ; 7D7E F0 06                6C32 BEQ loc_6C37
        ldx  #<($0101)                       ; 7D80 A2 01                6C34 LDD #$0101
        stx  rB                              ; 7D82 86 00
        lda  #>($0101)                       ; 7D84 A9 01
loc_7D86:
        jsr  post_task                       ; 7D86 20 37 FA             6C37 JSR post_task
loc_7D89:
        inc  sub_phase                       ; 7D89 EE 0B 2A             6C3A INC <sub_phase
        stz  sub_step                        ; 7D8C 9C 0E 2A             6C3C CLR <sub_step
        rts                                  ; 7D8F 60                   6C3E RTS
gameover_clear_screen:
        ldx  #<(enemy1_upper-80)             ; 7D90 A2 B0                6C3F LDU #enemy1_upper
        stx  rRU                             ; 7D92 86 05
        ldx  #>(enemy1_upper-80)             ; 7D94 A2 31
        stx  rRU+1                           ; 7D96 86 06
        ldx  #<($000B)                       ; 7D98 A2 0B                6C42 LDD #$000B
        stx  rB                              ; 7D9A 86 00
        lda  #>($000B)                       ; 7D9C A9 00
loc_7D9E:
        ldy  #80                             ; 7D9E A0 50                6C45 STA ,U+
        sta  (rRU),y                         ; 7DA0 91 05
        inc  rRU                             ; 7DA2 E6 05
        bne  loc_7DA8                        ; 7DA4 D0 02
        inc  rRU+1                           ; 7DA6 E6 06
loc_7DA8:
        dec  rB                              ; 7DA8 C6 00                6C47 DECB
        bne  loc_7D9E                        ; 7DAA D0 F2                6C48 BNE loc_6C45
        inc  screen_busy                     ; 7DAC EE 6A 2A             6C4A INC <screen_busy
        inc  sub_phase                       ; 7DAF EE 0B 2A             6C4C INC <sub_phase
        stz  rB                              ; 7DB2 64 00                6C4E LDD #$0000
        lda  #>($0000)                       ; 7DB4 A9 00
        jmp  post_task                       ; 7DB6 4C 37 FA             6C51 JMP post_task

; ---- Insert the score in the 8-entry ranking if it qualifies, else skip name entry
check_high_score:
        ldx  screen_busy                     ; 7DB9 AE 6A 2A             6C54 TST <screen_busy
        beq  loc_7DC1                        ; 7DBC F0 03                6C56 BNE loc_6CD3
        jmp  loc_7F3A                        ; 7DBE 4C 3A 7F
loc_7DC1:
        lda  #$05                            ; 7DC1 A9 05                6C58 LDA #$05
        sta  pal_bank                        ; 7DC3 85 27                6C5A STA IO_PALBANK
        ldx  #<($07A0)                       ; 7DC5 A2 A0                6C5D LDD #$07A0
        stx  rB                              ; 7DC7 86 00
        lda  #>($07A0)                       ; 7DC9 A9 07
        sta  enemy1_upper_state              ; 7DCB 8D 01 32             6C60 STD enemy1_upper_state
        ldx  rB                              ; 7DCE A6 00
        stx  enemy1_upper_state+1            ; 7DD0 8E 02 32
        stz  initial_index                   ; 7DD3 9C 07 32             6C63 CLR initial_index
        lda  #$08                            ; 7DD6 A9 08                6C66 LDA #$08
        sta  enemy1_upper                    ; 7DD8 8D 00 32             6C68 STA enemy1_upper
        sta  rank_slots_left                 ; 7DDB 8D 05 32             6C6B STA rank_slots_left
        ldx  #<(ranking_first_score-80)      ; 7DDE A2 B4                6C6E LDU #ranking_first_score
        stx  rRU                             ; 7DE0 86 05
        ldx  #>(ranking_first_score-80)      ; 7DE2 A2 2A
        stx  rRU+1                           ; 7DE4 86 06
        ldx  #<(score-80)                    ; 7DE6 A2 31                6C71 LDX #score
        stx  rRX                             ; 7DE8 86 01
        ldx  #>(score-80)                    ; 7DEA A2 2A
        stx  rRX+1                           ; 7DEC 86 02
loc_7DEE:
        ldy  #81                             ; 7DEE A0 51                6C74 LDD ,X   ; compare with the score field of each entry, best first
        lda  (rRX),y                         ; 7DF0 B1 01
        sta  rB                              ; 7DF2 85 00
        dey                                  ; 7DF4 88
        lda  (rRX),y                         ; 7DF5 B1 01
        ldy  #81                             ; 7DF7 A0 51                6C76 SUBD ,U
        tax                                  ; 7DF9 AA
        sec                                  ; 7DFA 38
        lda  rB                              ; 7DFB A5 00
        sbc  (rRU),y                         ; 7DFD F1 05
        sta  rB                              ; 7DFF 85 00
        txa                                  ; 7E01 8A
        dey                                  ; 7E02 88
        sbc  (rRU),y                         ; 7E03 F1 05
        tax                                  ; 7E05 AA
        ora  rB                              ; 7E06 05 00
        sax                                  ; 7E08 22
        bcc  loc_7E26                        ; 7E09 90 1B                6C78 BCS loc_6C82
        beq  loc_7E0F                        ; 7E0B F0 02                6C7A BHI loc_6C91
        bcs  loc_7E44                        ; 7E0D B0 35
loc_7E0F:
        ldy  #83                             ; 7E0F A0 53                6C7C LDD <<2,X
        lda  (rRX),y                         ; 7E11 B1 01
        sta  rB                              ; 7E13 85 00
        dey                                  ; 7E15 88
        lda  (rRX),y                         ; 7E16 B1 01
        ldy  #83                             ; 7E18 A0 53                6C7E SUBD <<2,U
        tax                                  ; 7E1A AA
        sec                                  ; 7E1B 38
        lda  rB                              ; 7E1C A5 00
        sbc  (rRU),y                         ; 7E1E F1 05
        txa                                  ; 7E20 8A
        dey                                  ; 7E21 88
        sbc  (rRU),y                         ; 7E22 F1 05
        bcs  loc_7E44                        ; 7E24 B0 1E                6C80 BCC loc_6C91
loc_7E26:
        tax                                  ; 7E26 AA                   6C82 LEAU <<8,U
        clc                                  ; 7E27 18
        lda  rRU                             ; 7E28 A5 05
        adc  #8                              ; 7E2A 69 08
        sta  rRU                             ; 7E2C 85 05
        bcc  loc_7E32                        ; 7E2E 90 02
        inc  rRU+1                           ; 7E30 E6 06
loc_7E32:
        txa                                  ; 7E32 8A
        dec  rank_slots_left                 ; 7E33 CE 05 32             6C84 DEC rank_slots_left
        bne  loc_7DEE                        ; 7E36 D0 B6                6C87 BNE loc_6C74
        inc  sub_phase                       ; 7E38 EE 0B 2A             6C89 INC <sub_phase   ; not ranked: skip to the next-turn phase
        inc  sub_phase                       ; 7E3B EE 0B 2A             6C8B INC <sub_phase
        inc  sub_phase                       ; 7E3E EE 0B 2A             6C8D INC <sub_phase
        jmp  loc_7F3A                        ; 7E41 4C 3A 7F             6C8F BRA loc_6CD3
loc_7E44:
        tax                                  ; 7E44 AA                   6C91 LEAU <<-4,U
        sec                                  ; 7E45 38
        lda  rRU                             ; 7E46 A5 05
        sbc  #4                              ; 7E48 E9 04
        sta  rRU                             ; 7E4A 85 05
        bcs  loc_7E50                        ; 7E4C B0 02
        dec  rRU+1                           ; 7E4E C6 06
loc_7E50:
        txa                                  ; 7E50 8A
        clc                                  ; 7E51 18                   6C93 STU initials_ptr
        lda  rRU                             ; 7E52 A5 05
        adc  #80                             ; 7E54 69 50
        sta  initials_ptr+1                  ; 7E56 8D 04 32
        lda  rRU+1                           ; 7E59 A5 06
        adc  #0                              ; 7E5B 69 00
        sta  initials_ptr                    ; 7E5D 8D 03 32
        ldx  rRU+1                           ; 7E60 A6 06                6C96 CMPU #$2B38
        cpx  #>($2B38-80)                    ; 7E62 E0 2A
        bne  loc_7E6A                        ; 7E64 D0 04
        ldx  rRU                             ; 7E66 A6 05
        cpx  #<($2B38-80)                    ; 7E68 E0 E8
loc_7E6A:
        beq  loc_7EA3                        ; 7E6A F0 37                6C9A BEQ loc_6CAA
        ldx  #<(ranking_table_last-80)       ; 7E6C A2 E8                6C9C LDY #ranking_table_last
        stx  rRY                             ; 7E6E 86 03
        ldx  #>(ranking_table_last-80)       ; 7E70 A2 2A
        stx  rRY+1                           ; 7E72 86 04
loc_7E74:
        ldx  rRY                             ; 7E74 A6 03                6CA0 LDA ,-Y   ; move lower entries down by one
        bne  loc_7E7A                        ; 7E76 D0 02
        dec  rRY+1                           ; 7E78 C6 04
loc_7E7A:
        dec  rRY                             ; 7E7A C6 03
        ldy  #80                             ; 7E7C A0 50
        lda  (rRY),y                         ; 7E7E B1 03
        ldy  #88                             ; 7E80 A0 58                6CA2 STA <<8,Y
        sta  (rRY),y                         ; 7E82 91 03
        pha                                  ; 7E84 48                   6CA4 CMPY initials_ptr
        clc                                  ; 7E85 18
        lda  rRY                             ; 7E86 A5 03
        adc  #80                             ; 7E88 69 50
        sta  rT                              ; 7E8A 85 09
        lda  rRY+1                           ; 7E8C A5 04
        adc  #0                              ; 7E8E 69 00
        cmp  initials_ptr                    ; 7E90 CD 03 32
        bne  loc_7E9A                        ; 7E93 D0 05
        lda  rT                              ; 7E95 A5 09
        cmp  initials_ptr+1                  ; 7E97 CD 04 32
loc_7E9A:
        php                                  ; 7E9A 08
        plx                                  ; 7E9B FA
        pla                                  ; 7E9C 68
        phx                                  ; 7E9D DA
        plp                                  ; 7E9E 28
        beq  loc_7EA3                        ; 7E9F F0 02                6CA8 BHI loc_6CA0
        bcs  loc_7E74                        ; 7EA1 B0 D1
loc_7EA3:
        ldx  #<($1111)                       ; 7EA3 A2 11                6CAA LDD #$1111   ; default initials "AAA" ($11 = 'A'), then stage number and score
        stx  rB                              ; 7EA5 86 00
        lda  #>($1111)                       ; 7EA7 A9 11
        ldy  #80                             ; 7EA9 A0 50                6CAD STD ,U++
        sta  (rRU),y                         ; 7EAB 91 05
        iny                                  ; 7EAD C8
        tax                                  ; 7EAE AA
        lda  rB                              ; 7EAF A5 00
        sta  (rRU),y                         ; 7EB1 91 05
        sax                                  ; 7EB3 22
        tax                                  ; 7EB4 AA
        clc                                  ; 7EB5 18
        lda  rRU                             ; 7EB6 A5 05
        adc  #2                              ; 7EB8 69 02
        sta  rRU                             ; 7EBA 85 05
        bcc  loc_7EC0                        ; 7EBC 90 02
        inc  rRU+1                           ; 7EBE E6 06
loc_7EC0:
        txa                                  ; 7EC0 8A
        ldy  #80                             ; 7EC1 A0 50                6CAF STA ,U+
        sta  (rRU),y                         ; 7EC3 91 05
        inc  rRU                             ; 7EC5 E6 05
        bne  loc_7ECB                        ; 7EC7 D0 02
        inc  rRU+1                           ; 7EC9 E6 06
loc_7ECB:
        ldx  loop_count                      ; 7ECB AE 7A 2A             6CB1 LDB <loop_count
        stx  rB                              ; 7ECE 86 00
        lda  #$05                            ; 7ED0 A9 05                6CB3 LDA #$05
        jsr  mul8                            ; 7ED2 20 D4 E5             6CB5 MUL
        lda  rB                              ; 7ED5 A5 00                6CB6 ADDB <stage_in_loop
        clc                                  ; 7ED7 18
        adc  stage_in_loop                   ; 7ED8 6D 79 2A
        sta  rB                              ; 7EDB 85 00
        ldy  #80                             ; 7EDD A0 50                6CB8 STB ,U+
        lda  rB                              ; 7EDF A5 00
        sta  (rRU),y                         ; 7EE1 91 05
        inc  rRU                             ; 7EE3 E6 05
        bne  loc_7EE9                        ; 7EE5 D0 02
        inc  rRU+1                           ; 7EE7 E6 06
loc_7EE9:
        ldy  #81                             ; 7EE9 A0 51                6CBA LDD ,X++
        lda  (rRX),y                         ; 7EEB B1 01
        sta  rB                              ; 7EED 85 00
        dey                                  ; 7EEF 88
        lda  (rRX),y                         ; 7EF0 B1 01
        tax                                  ; 7EF2 AA
        clc                                  ; 7EF3 18
        lda  rRX                             ; 7EF4 A5 01
        adc  #2                              ; 7EF6 69 02
        sta  rRX                             ; 7EF8 85 01
        bcc  loc_7EFE                        ; 7EFA 90 02
        inc  rRX+1                           ; 7EFC E6 02
loc_7EFE:
        txa                                  ; 7EFE 8A
        ldy  #80                             ; 7EFF A0 50                6CBC STD ,U++
        sta  (rRU),y                         ; 7F01 91 05
        iny                                  ; 7F03 C8
        lda  rB                              ; 7F04 A5 00
        sta  (rRU),y                         ; 7F06 91 05
        tax                                  ; 7F08 AA
        clc                                  ; 7F09 18
        lda  rRU                             ; 7F0A A5 05
        adc  #2                              ; 7F0C 69 02
        sta  rRU                             ; 7F0E 85 05
        bcc  loc_7F14                        ; 7F10 90 02
        inc  rRU+1                           ; 7F12 E6 06
loc_7F14:
        txa                                  ; 7F14 8A
        ldy  #81                             ; 7F15 A0 51                6CBE LDD ,X
        lda  (rRX),y                         ; 7F17 B1 01
        sta  rB                              ; 7F19 85 00
        dey                                  ; 7F1B 88
        lda  (rRX),y                         ; 7F1C B1 01
        ldy  #80                             ; 7F1E A0 50                6CC0 STD ,U
        sta  (rRU),y                         ; 7F20 91 05
        iny                                  ; 7F22 C8
        lda  rB                              ; 7F23 A5 00
        sta  (rRU),y                         ; 7F25 91 05
        jsr  snd_music_0d                    ; 7F27 20 B3 F9             6CC2 JSR snd_music_0d
        inc  sub_phase                       ; 7F2A EE 0B 2A             6CC5 INC <sub_phase
        stz  entry_frames                    ; 7F2D 9C 09 32             6CC7 CLR entry_frames
        stz  entry_seconds                   ; 7F30 9C 0A 32             6CCA CLR entry_seconds
        stz  rB                              ; 7F33 64 00                6CCD LDD #$0D00   ; task 13: show ranking
        lda  #>($0D00)                       ; 7F35 A9 0D
        jmp  post_task                       ; 7F37 4C 37 FA             6CD0 JMP post_task
loc_7F3A:
        rts                                  ; 7F3A 60                   6CD3 RTS

; ---- Name entry: left / right change the letter, button 1 confirms; 30 second limit, start skips
enter_initials:
        inc  entry_frames                    ; 7F3B EE 09 32             6CD4 INC entry_frames
        lda  entry_frames                    ; 7F3E AD 09 32             6CD7 LDA entry_frames
        cmp  #$01                            ; 7F41 C9 01                6CDA CMPA #$01
        bne  loc_7F4D                        ; 7F43 D0 08                6CDC BNE loc_6CE2
        ldx  rB                              ; 7F45 A6 00                6CDE PSHS B,A   ; push and pull with no net effect on flow
        phx                                  ; 7F47 DA
        pha                                  ; 7F48 48
        pla                                  ; 7F49 68                   6CE0 PULS A,B
        plx                                  ; 7F4A FA
        stx  rB                              ; 7F4B 86 00
loc_7F4D:
        cmp  #$3C                            ; 7F4D C9 3C                6CE2 CMPA #$3C
        bcc  loc_7F63                        ; 7F4F 90 12                6CE4 BCS loc_6CF8
        stz  entry_frames                    ; 7F51 9C 09 32             6CE6 CLR entry_frames
        inc  entry_seconds                   ; 7F54 EE 0A 32             6CE9 INC entry_seconds
        lda  entry_seconds                   ; 7F57 AD 0A 32             6CEC LDA entry_seconds
        cmp  #$1E                            ; 7F5A C9 1E                6CEF CMPA #$1E   ; 30 seconds
        bcc  loc_7F63                        ; 7F5C 90 05                6CF1 BCS loc_6CF8
        lda  #$02                            ; 7F5E A9 02                6CF3 LDA #$02
        jmp  loc_80C3                        ; 7F60 4C C3 80             6CF5 LBRA loc_6DA7
loc_7F63:
        jsr  read_player_input               ; 7F63 20 A8 81             6CF8 JSR read_player_input
        lda  in_system_old                   ; 7F66 AD 33 2A             6CFB LDA <in_system_old
        eor  #$FF                            ; 7F69 49 FF                6CFD COMA
        and  in_system                       ; 7F6B 2D 30 2A             6CFE ANDA <in_system
        and  #$18                            ; 7F6E 29 18                6D00 ANDA #$18
        beq  loc_7F75                        ; 7F70 F0 03                6D02 LBNE loc_6DB0
        jmp  loc_80CD                        ; 7F72 4C CD 80
loc_7F75:
        lda  rank_slots_left                 ; 7F75 AD 05 32             6D06 LDA rank_slots_left
        dec  a                               ; 7F78 3A                   6D09 DECA
        asl  a                               ; 7F79 0A                   6D0A LSLA
        eor  #$FF                            ; 7F7A 49 FF                6D0B NEGA
        inc  a                               ; 7F7C 1A
        ldx  #<(vram_3E79-80)                ; 7F7D A2 29                6D0C LDU #vram_3E79   ; cursor cell from rank and letter index
        stx  rRU                             ; 7F7F 86 05
        ldx  #>(vram_3E79-80)                ; 7F81 A2 3E
        stx  rRU+1                           ; 7F83 86 06
        clx                                  ; 7F85 82                   6D0F LEAU A,U
        ora  #0                              ; 7F86 09 00
        bpl  loc_7F8B                        ; 7F88 10 01
        dex                                  ; 7F8A CA
loc_7F8B:
        clc                                  ; 7F8B 18
        adc  rRU                             ; 7F8C 65 05
        sta  rRU                             ; 7F8E 85 05
        txa                                  ; 7F90 8A
        adc  rRU+1                           ; 7F91 65 06
        sta  rRU+1                           ; 7F93 85 06
        lda  initial_index                   ; 7F95 AD 07 32             6D11 LDA initial_index
        ldx  #$20                            ; 7F98 A2 20                6D14 LDB #$20
        stx  rB                              ; 7F9A 86 00
        jsr  mul8                            ; 7F9C 20 D4 E5             6D16 MUL
        eor  #$FF                            ; 7F9F 49 FF                6D17 COMA
        tax                                  ; 7FA1 AA                   6D18 COMB
        lda  rB                              ; 7FA2 A5 00
        eor  #$FF                            ; 7FA4 49 FF
        sta  rB                              ; 7FA6 85 00
        sax                                  ; 7FA8 22
        tax                                  ; 7FA9 AA                   6D19 ADDD #$0001
        clc                                  ; 7FAA 18
        lda  rB                              ; 7FAB A5 00
        adc  #<($0001)                       ; 7FAD 69 01
        sta  rB                              ; 7FAF 85 00
        txa                                  ; 7FB1 8A
        adc  #>($0001)                       ; 7FB2 69 00
        tax                                  ; 7FB4 AA                   6D1C LEAU D,U
        clc                                  ; 7FB5 18
        lda  rB                              ; 7FB6 A5 00
        adc  rRU                             ; 7FB8 65 05
        sta  rRU                             ; 7FBA 85 05
        txa                                  ; 7FBC 8A
        adc  rRU+1                           ; 7FBD 65 06
        sta  rRU+1                           ; 7FBF 85 06
        lda  initial_repeat_count            ; 7FC1 AD 08 32             6D1E LDA initial_repeat_count
        inc  initial_repeat_count            ; 7FC4 EE 08 32             6D21 INC initial_repeat_count
        and  #$0F                            ; 7FC7 29 0F                6D24 ANDA #$0F
        cmp  #$0F                            ; 7FC9 C9 0F                6D26 CMPA #$0F   ; letter repeat every 16 frames
        bne  loc_8044                        ; 7FCB D0 77                6D28 BNE loc_6D67
        ldy  #80                             ; 7FCD A0 50                6D2A LDA ,U
        lda  (rRU),y                         ; 7FCF B1 05
        ldx  ctrl_play                       ; 7FD1 AE 38 2A             6D2C LDB <ctrl_play   ; right: next letter, $2D wraps to $11
        stx  rB                              ; 7FD4 86 00
        tax                                  ; 7FD6 AA                   6D2E BITB #$02
        lda  rB                              ; 7FD7 A5 00
        and  #$02                            ; 7FD9 29 02
        sax                                  ; 7FDB 22
        bne  loc_7FE8                        ; 7FDC D0 0A                6D30 BNE loc_6D38
        tax                                  ; 7FDE AA                   6D32 BITB #$01   ; left: previous letter, $10 wraps to $2C
        lda  rB                              ; 7FDF A5 00
        and  #$01                            ; 7FE1 29 01
        sax                                  ; 7FE3 22
        bne  loc_7FF1                        ; 7FE4 D0 0B                6D34 BNE loc_6D41
        bra  loc_7FFD                        ; 7FE6 80 15                6D36 BRA loc_6D4A
loc_7FE8:
        inc  a                               ; 7FE8 1A                   6D38 INCA
        cmp  #$2D                            ; 7FE9 C9 2D                6D39 CMPA #$2D
        bne  loc_7FF8                        ; 7FEB D0 0B                6D3B BNE loc_6D48
        lda  #$11                            ; 7FED A9 11                6D3D LDA #$11
        bra  loc_7FF8                        ; 7FEF 80 07                6D3F BRA loc_6D48
loc_7FF1:
        dec  a                               ; 7FF1 3A                   6D41 DECA
        cmp  #$10                            ; 7FF2 C9 10                6D42 CMPA #$10
        bne  loc_7FF8                        ; 7FF4 D0 02                6D44 BNE loc_6D48
        lda  #$2C                            ; 7FF6 A9 2C                6D46 LDA #$2C
loc_7FF8:
        ldy  #80                             ; 7FF8 A0 50                6D48 STA ,U
        jsr  vputU                           ; 7FFA 20 18 E5
loc_7FFD:
        tax                                  ; 7FFD AA                   6D4A LDB >-$400,U   ; blink by toggling a colour bit of the letters not yet entered
        clc                                  ; 7FFE 18
        lda  rRU                             ; 7FFF A5 05
        adc  #<(-1024+80)                    ; 8001 69 50
        sta  rP                              ; 8003 85 07
        lda  rRU+1                           ; 8005 A5 06
        adc  #>(-1024+80)                    ; 8007 69 FC
        sta  rP+1                            ; 8009 85 08
        txa                                  ; 800B 8A
        ldy  #0                              ; 800C A0 00
        lda  (rP),y                          ; 800E B1 07
        sta  rB                              ; 8010 85 00
        lda  rB                              ; 8012 A5 00                6D4E EORB #$02
        eor  #$02                            ; 8014 49 02
        sta  rB                              ; 8016 85 00
        lda  initial_index                   ; 8018 AD 07 32             6D50 LDA initial_index
        cmp  #$01                            ; 801B C9 01                6D53 CMPA #$01
        beq  loc_802E                        ; 801D F0 0F                6D55 BEQ loc_6D5F
        cmp  #$02                            ; 801F C9 02                6D57 CMPA #$02
        beq  loc_8039                        ; 8021 F0 16                6D59 BEQ loc_6D63
        ldy  #16                             ; 8023 A0 10                6D5B STB >-$440,U
        tax                                  ; 8025 AA
        lda  rB                              ; 8026 A5 00
        phx                                  ; 8028 DA
        jsr  vput4U                          ; 8029 20 4B E5
        plx                                  ; 802C FA
        sax                                  ; 802D 22
loc_802E:
        ldy  #48                             ; 802E A0 30                6D5F STB >-$420,U
        tax                                  ; 8030 AA
        lda  rB                              ; 8031 A5 00
        phx                                  ; 8033 DA
        jsr  vput4U                          ; 8034 20 4B E5
        plx                                  ; 8037 FA
        sax                                  ; 8038 22
loc_8039:
        ldy  #80                             ; 8039 A0 50                6D63 STB >-$400,U
        tax                                  ; 803B AA
        lda  rB                              ; 803C A5 00
        phx                                  ; 803E DA
        jsr  vput4U                          ; 803F 20 4B E5
        plx                                  ; 8042 FA
        sax                                  ; 8043 22
loc_8044:
        lda  ctrl_play_old                   ; 8044 AD 39 2A             6D67 LDA <ctrl_play_old   ; button 1 newly pressed
        eor  #$FF                            ; 8047 49 FF                6D69 COMA
        and  ctrl_play                       ; 8049 2D 38 2A             6D6A ANDA <ctrl_play
        and  #$10                            ; 804C 29 10                6D6C ANDA #$10
        beq  loc_80CC                        ; 804E F0 7C                6D6E BEQ loc_6DAF
        ldx  rRU                             ; 8050 A6 05                6D70 PSHS U
        phx                                  ; 8052 DA
        ldx  rRU+1                           ; 8053 A6 06
        phx                                  ; 8055 DA
        jsr  snd_sfx_04                      ; 8056 20 5B F9             6D72 JSR snd_sfx_04
        plx                                  ; 8059 FA                   6D75 PULS U
        stx  rRU+1                           ; 805A 86 06
        plx                                  ; 805C FA
        stx  rRU                             ; 805D 86 05
        stz  entry_seconds                   ; 805F 9C 0A 32             6D77 CLR entry_seconds
        tax                                  ; 8062 AA                   6D7A LDA >-$5A0,U
        clc                                  ; 8063 18
        lda  rRU                             ; 8064 A5 05
        adc  #<(-1440+80)                    ; 8066 69 B0
        sta  rP                              ; 8068 85 07
        lda  rRU+1                           ; 806A A5 06
        adc  #>(-1440+80)                    ; 806C 69 FA
        sta  rP+1                            ; 806E 85 08
        txa                                  ; 8070 8A
        ldy  #0                              ; 8071 A0 00
        lda  (rP),y                          ; 8073 B1 07
        ldy  #80                             ; 8075 A0 50                6D7E STA >-$400,U
        jsr  vput4U                          ; 8077 20 4B E5
        ldy  #80                             ; 807A A0 50                6D82 LDA ,U
        lda  (rRU),y                         ; 807C B1 05
        tax                                  ; 807E AA                   6D84 LDU initials_ptr
        lda  initials_ptr+1                  ; 807F AD 04 32
        sec                                  ; 8082 38
        sbc  #80                             ; 8083 E9 50
        sta  rRU                             ; 8085 85 05
        lda  initials_ptr                    ; 8087 AD 03 32
        sbc  #0                              ; 808A E9 00
        sta  rRU+1                           ; 808C 85 06
        sax                                  ; 808E 22
        ldy  #80                             ; 808F A0 50                6D87 STA ,U
        jsr  vputU                           ; 8091 20 18 E5
        inc  rRU                             ; 8094 E6 05                6D89 LEAU <<1,U
        bne  loc_809A                        ; 8096 D0 02
        inc  rRU+1                           ; 8098 E6 06
loc_809A:
        clc                                  ; 809A 18                   6D8B STU initials_ptr
        lda  rRU                             ; 809B A5 05
        adc  #80                             ; 809D 69 50
        sta  initials_ptr+1                  ; 809F 8D 04 32
        lda  rRU+1                           ; 80A2 A5 06
        adc  #0                              ; 80A4 69 00
        sta  initials_ptr                    ; 80A6 8D 03 32
        inc  initial_index                   ; 80A9 EE 07 32             6D8E INC initial_index
        lda  initial_index                   ; 80AC AD 07 32             6D91 LDA initial_index
        cmp  #$03                            ; 80AF C9 03                6D94 CMPA #$03
        bne  loc_80CC                        ; 80B1 D0 19                6D96 BNE loc_6DAF
        lda  two_player_game                 ; 80B3 AD 1D 2A             6D98 LDA <two_player_game   ; both branches load the same value
        beq  loc_80C1                        ; 80B6 F0 09                6D9A BEQ loc_6DA5
        lda  other_player_data               ; 80B8 AD C0 2B             6D9C LDA other_player_data
        beq  loc_80C1                        ; 80BB F0 04                6D9F BEQ loc_6DA5
        lda  #$02                            ; 80BD A9 02                6DA1 LDA #$02
        bra  loc_80C3                        ; 80BF 80 02                6DA3 BRA loc_6DA7
loc_80C1:
        lda  #$02                            ; 80C1 A9 02                6DA5 LDA #$02   ; hold the finished table for 2 seconds
loc_80C3:
        sta  entry_seconds                   ; 80C3 8D 0A 32             6DA7 STA entry_seconds
        stz  entry_frames                    ; 80C6 9C 09 32             6DAA CLR entry_frames
        inc  sub_phase                       ; 80C9 EE 0B 2A             6DAD INC <sub_phase
loc_80CC:
        rts                                  ; 80CC 60                   6DAF RTS
loc_80CD:
        inc  sub_phase                       ; 80CD EE 0B 2A             6DB0 INC <sub_phase
        inc  sub_phase                       ; 80D0 EE 0B 2A             6DB2 INC <sub_phase
        jmp  snd_stop_all                    ; 80D3 4C 95 F8             6DB4 JMP snd_stop_all
entry_hold:
        jsr  read_player_input               ; 80D6 20 A8 81             6DB7 JSR read_player_input
        lda  in_system_old                   ; 80D9 AD 33 2A             6DBA LDA <in_system_old
        eor  #$FF                            ; 80DC 49 FF                6DBC COMA
        and  in_system                       ; 80DE 2D 30 2A             6DBD ANDA <in_system
        and  #$18                            ; 80E1 29 18                6DBF ANDA #$18
        bne  loc_80F7                        ; 80E3 D0 12                6DC1 LBNE loc_6DD7
        inc  entry_frames                    ; 80E5 EE 09 32             6DC5 INC entry_frames
        lda  entry_frames                    ; 80E8 AD 09 32             6DC8 LDA entry_frames
        cmp  #$3C                            ; 80EB C9 3C                6DCB CMPA #$3C
        bcc  loc_8103                        ; 80ED 90 14                6DCD BCS loc_6DE2
        stz  entry_frames                    ; 80EF 9C 09 32             6DCF CLR entry_frames
        dec  entry_seconds                   ; 80F2 CE 0A 32             6DD2 DEC entry_seconds
        bne  loc_8103                        ; 80F5 D0 0C                6DD5 BNE loc_6DE2
loc_80F7:
        stz  entry_frames                    ; 80F7 9C 09 32             6DD7 CLR entry_frames
        stz  entry_seconds                   ; 80FA 9C 0A 32             6DDA CLR entry_seconds
        inc  sub_phase                       ; 80FD EE 0B 2A             6DDD INC <sub_phase
        jsr  snd_stop_all                    ; 8100 20 95 F8             6DDF JSR snd_stop_all
loc_8103:
        rts                                  ; 8103 60                   6DE2 RTS

; ---- Switch to the other player if they have lives, else replay or end the game
next_turn_or_end:
        jsr  clear_work_ram                  ; 8104 20 12 7D             6DE3 JSR clear_work_ram
        jsr  get_sprite_flip                 ; 8107 20 82 E6             6DE6 JSR get_sprite_flip
        jsr  build_sprite_buffer             ; 810A 20 3C BD             6DE9 JSR build_sprite_buffer
        ldx  two_player_game                 ; 810D AE 1D 2A             6DEC TST <two_player_game
        beq  loc_811C                        ; 8110 F0 0A                6DEE BEQ loc_6DF9
        ldx  game_active                     ; 8112 AE 1E 2A             6DF0 TST <game_active
        beq  loc_811C                        ; 8115 F0 05                6DF2 BEQ loc_6DF9
        ldx  other_player_data               ; 8117 AE C0 2B             6DF4 TST other_player_data   ; lives of the waiting player
        bne  switch_player                   ; 811A D0 74                6DF7 BNE switch_player
loc_811C:
        stz  sub_phase                       ; 811C 9C 0B 2A             6DF9 CLR <sub_phase
        stz  sub_step                        ; 811F 9C 0E 2A             6DFB CLR <sub_step
        ldx  lives                           ; 8122 AE 78 2A             6DFD TST <lives
        bne  loc_8141                        ; 8125 D0 1A                6DFF BNE loc_6E14
        stz  game_active                     ; 8127 9C 1E 2A             6E01 CLR <game_active   ; game over: restore player 1 data, return to attract
        ldx  cur_player                      ; 812A AE 1C 2A             6E03 TST <cur_player
        beq  loc_8132                        ; 812D F0 03                6E05 BEQ loc_6E09
        jsr  swap_player_data                ; 812F 20 86 E6             6E07 BSR swap_player_data
loc_8132:
        jsr  clear_player_data               ; 8132 20 47 81             6E09 BSR clear_player_data
        stz  cur_player                      ; 8135 9C 1C 2A             6E0B CLR <cur_player
        lda  #$01                            ; 8138 A9 01                6E0D LDA #$01
        sta  main_state                      ; 813A 8D 02 2A             6E0F STA <main_state
        stz  sub_state                       ; 813D 9C 08 2A             6E11 CLR <sub_state
        rts                                  ; 8140 60                   6E13 RTS
loc_8141:
        lda  #$01                            ; 8141 A9 01                6E14 LDA #$01
        sta  sub_state                       ; 8143 8D 08 2A             6E16 STA <sub_state
        rts                                  ; 8146 60                   6E18 RTS

; ---- Clear both per-player blocks except the 4 score bytes
clear_player_data:
        stz  rB                              ; 8147 64 00                6E19 CLRB
        lda  #$09                            ; 8149 A9 09                6E1A LDA #$09
        ldx  #<(lives-80)                    ; 814B A2 28                6E1C LDX #lives
        stx  rRX                             ; 814D 86 01
        ldx  #>(lives-80)                    ; 814F A2 2A
        stx  rRX+1                           ; 8151 86 02
        ldx  #<(other_player_data-80)        ; 8153 A2 70                6E1F LDY #other_player_data
        stx  rRY                             ; 8155 86 03
        ldx  #>(other_player_data-80)        ; 8157 A2 2B
        stx  rRY+1                           ; 8159 86 04
        jsr  fill_two_buffers                ; 815B 20 70 81             6E23 BSR fill_two_buffers
        lda  #$33                            ; 815E A9 33                6E25 LDA #$33
        ldx  #<(stage_timer-80)              ; 8160 A2 35                6E27 LDX #stage_timer
        stx  rRX                             ; 8162 86 01
        ldx  #>(stage_timer-80)              ; 8164 A2 2A
        stx  rRX+1                           ; 8166 86 02
        ldx  #<(other_stage_timer-80)        ; 8168 A2 7D                6E2A LDY #other_stage_timer
        stx  rRY                             ; 816A 86 03
        ldx  #>(other_stage_timer-80)        ; 816C A2 2B
        stx  rRY+1                           ; 816E 86 04

; ---- Store B to A bytes at X and at Y
fill_two_buffers:
        ldy  #80                             ; 8170 A0 50                6E2E STB ,X+
        tax                                  ; 8172 AA
        lda  rB                              ; 8173 A5 00
        sta  (rRX),y                         ; 8175 91 01
        sax                                  ; 8177 22
        inc  rRX                             ; 8178 E6 01
        bne  loc_817E                        ; 817A D0 02
        inc  rRX+1                           ; 817C E6 02
loc_817E:
        ldy  #80                             ; 817E A0 50                6E30 STB ,Y+
        tax                                  ; 8180 AA
        lda  rB                              ; 8181 A5 00
        sta  (rRY),y                         ; 8183 91 03
        sax                                  ; 8185 22
        inc  rRY                             ; 8186 E6 03
        bne  loc_818C                        ; 8188 D0 02
        inc  rRY+1                           ; 818A E6 04
loc_818C:
        dec  a                               ; 818C 3A                   6E32 DECA
        bne  fill_two_buffers                ; 818D D0 E1                6E33 BNE fill_two_buffers
        rts                                  ; 818F 60                   6E35 RTS
switch_player:
        jsr  swap_player_data                ; 8190 20 86 E6             6E36 JSR swap_player_data
        lda  cur_player                      ; 8193 AD 1C 2A             6E39 LDA <cur_player
        inc  a                               ; 8196 1A                   6E3B INCA
        and  #$01                            ; 8197 29 01                6E3C ANDA #$01
        sta  cur_player                      ; 8199 8D 1C 2A             6E3E STA <cur_player
        lda  #$01                            ; 819C A9 01                6E40 LDA #$01
        sta  sub_state                       ; 819E 8D 08 2A             6E42 STA <sub_state
        stz  sub_phase                       ; 81A1 9C 0B 2A             6E44 CLR <sub_phase
        stz  sub_step                        ; 81A4 9C 0E 2A             6E46 CLR <sub_step
        rts                                  ; 81A7 60                   6E48 RTS

; ---- player_input: controls of the player in turn; in the demo, the recorded script
read_player_input:
        ldx  game_active                     ; 81A8 AE 1E 2A             6E7B TST <game_active
        beq  demo_input_playback             ; 81AB F0 25                6E7D BEQ demo_input_playback
        lda  ctrl_play                       ; 81AD AD 38 2A             6E7F LDA <ctrl_play
        sta  ctrl_play_old                   ; 81B0 8D 39 2A             6E81 STA <ctrl_play_old
        lda  dsw3                            ; 81B3 AD 2F 2A             6E83 LDA <dsw3   ; player 2 uses P2 controls if DSW3 bit 1 is set or the cabinet is cocktail
        and  #$02                            ; 81B6 29 02                6E85 ANDA #$02
        bne  loc_81BF                        ; 81B8 D0 05                6E87 BNE loc_6E8D
        ldx  cocktail_flag                   ; 81BA AE 43 2A             6E89 TST <cocktail_flag
        beq  loc_81C4                        ; 81BD F0 05                6E8B BEQ loc_6E91
loc_81BF:
        ldx  cur_player                      ; 81BF AE 1C 2A             6E8D TST <cur_player
        bne  loc_81CB                        ; 81C2 D0 07                6E8F BNE loc_6E96
loc_81C4:
        lda  in_p1                           ; 81C4 AD 31 2A             6E91 LDA <in_p1
        sta  ctrl_play                       ; 81C7 8D 38 2A             6E93 STA <ctrl_play
        rts                                  ; 81CA 60                   6E95 RTS
loc_81CB:
        lda  in_p2                           ; 81CB AD 32 2A             6E96 LDA <in_p2
        sta  ctrl_play                       ; 81CE 8D 38 2A             6E98 STA <ctrl_play
        rts                                  ; 81D1 60                   6E9A RTS
demo_input_playback:
        lda  ctrl_play                       ; 81D2 AD 38 2A             6E9B LDA <ctrl_play
        sta  ctrl_play_old                   ; 81D5 8D 39 2A             6E9D STA <ctrl_play_old
        tax                                  ; 81D8 AA                   6E9F LDU <demo_input_ptr
        lda  demo_input_ptr+1                ; 81D9 AD 3C 2A
        sec                                  ; 81DC 38
        sbc  #80                             ; 81DD E9 50
        sta  rRU                             ; 81DF 85 05
        lda  demo_input_ptr                  ; 81E1 AD 3B 2A
        sbc  #0                              ; 81E4 E9 00
        sta  rRU+1                           ; 81E6 85 06
        sax                                  ; 81E8 22
        dec  demo_input_timer                ; 81E9 CE 3A 2A             6EA1 DEC <demo_input_timer
        bne  loc_821D                        ; 81EC D0 2F                6EA3 BNE loc_6EAD
        ldy  #81                             ; 81EE A0 51                6EA5 LDD ,U++   ; script entry: input byte, duration
        lda  (rRU),y                         ; 81F0 B1 05
        sta  rB                              ; 81F2 85 00
        dey                                  ; 81F4 88
        lda  (rRU),y                         ; 81F5 B1 05
        tax                                  ; 81F7 AA
        clc                                  ; 81F8 18
        lda  rRU                             ; 81F9 A5 05
        adc  #2                              ; 81FB 69 02
        sta  rRU                             ; 81FD 85 05
        bcc  loc_8203                        ; 81FF 90 02
        inc  rRU+1                           ; 8201 E6 06
loc_8203:
        txa                                  ; 8203 8A
        sta  ctrl_play                       ; 8204 8D 38 2A             6EA7 STA <ctrl_play
        ldx  rB                              ; 8207 A6 00                6EA9 STB <demo_input_timer
        stx  demo_input_timer                ; 8209 8E 3A 2A
        tax                                  ; 820C AA                   6EAB STU <demo_input_ptr
        clc                                  ; 820D 18
        lda  rRU                             ; 820E A5 05
        adc  #80                             ; 8210 69 50
        sta  demo_input_ptr+1                ; 8212 8D 3C 2A
        lda  rRU+1                           ; 8215 A5 06
        adc  #0                              ; 8217 69 00
        sta  demo_input_ptr                  ; 8219 8D 3B 2A
        sax                                  ; 821C 22
loc_821D:
        rts                                  ; 821D 60                   6EAD RTS
