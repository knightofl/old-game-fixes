; game_flow - banks 1-5 at $4000-$DFFF, starts at $747B
        .segment "GAME"

; ---- sub_state 0: new game
game_setup:
        lda  sub_phase                       ; 747B AD 0B 2A             6700 LDA <sub_phase
        asl  a                               ; 747E 0A                   6702 LSLA
        ldx  #<(game_init_tbl-80)            ; 747F A2 43                6703 LDY #game_init_tbl
        stx  rRY                             ; 7481 86 03
        ldx  #>(game_init_tbl-80)            ; 7483 A2 CB
        stx  rRY+1                           ; 7485 86 04
        clc                                  ; 7487 18                   6707 JMP [A,Y]
        adc  #80                             ; 7488 69 50
        tay                                  ; 748A A8
        lda  (rRY),y                         ; 748B B1 03
        sta  rJ+1                            ; 748D 85 0C
        iny                                  ; 748F C8
        lda  (rRY),y                         ; 7490 B1 03
        sta  rJ                              ; 7492 85 0B
        jmp  (rJ+$2000)                      ; 7494 6C 0B 20

; ---- Clear work RAM and both player blocks, load lives, difficulty, enemy count and extra-life score
setup_new_game_vars:
        jsr  clear_work_ram                  ; 7497 20 0A 7D             6709 JSR clear_work_ram
        jsr  clear_player_data               ; 749A 20 3F 81             670C JSR clear_player_data
        stz  rB                              ; 749D 64 00                670F LDD #$0400   ; zero both players' scores
        lda  #>($0400)                       ; 749F A9 04
        ldx  #<(score-80)                    ; 74A1 A2 31                6712 LDX #score
        stx  rRX                             ; 74A3 86 01
        ldx  #>(score-80)                    ; 74A5 A2 2A
        stx  rRX+1                           ; 74A7 86 02
        ldx  #<(other_player_score-80)       ; 74A9 A2 79                6715 LDY #other_player_score
        stx  rRY                             ; 74AB 86 03
        ldx  #>(other_player_score-80)       ; 74AD A2 2B
        stx  rRY+1                           ; 74AF 86 04
        jsr  fill_two_buffers                ; 74B1 20 68 81             6719 JSR fill_two_buffers
        lda  start_difficulty                ; 74B4 AD 44 2A             671C LDA <start_difficulty   ; difficulty for player 1 and the waiting player
        sta  rB                              ; 74B7 85 00                671E TFR A,B
        sta  difficulty_level                ; 74B9 8D 7B 2A             6720 STD <difficulty_level
        ldx  rB                              ; 74BC A6 00
        stx  difficulty_level+1              ; 74BE 8E 7C 2A
        sta  other_difficulty                ; 74C1 8D C3 2B             6722 STD other_difficulty
        ldx  rB                              ; 74C4 A6 00
        stx  other_difficulty+1              ; 74C6 8E C4 2B
        lda  start_lives                     ; 74C9 AD 40 2A             6725 LDA <start_lives
        sta  lives                           ; 74CC 8D 78 2A             6727 STA <lives
        sta  other_player_data               ; 74CF 8D C0 2B             6729 STA other_player_data
        lda  #$0F                            ; 74D2 A9 0F                672C LDA #$0F   ; 15 enemies for the first stage
        sta  enemies_left                    ; 74D4 8D 87 2A             672E STA <enemies_left
        sta  other_enemies_left              ; 74D7 8D CF 2B             6730 STA other_enemies_left
        ldx  #<(extend_first-80)             ; 74DA A2 F9                6733 LDX #extend_first   ; first extra-life score (3 bytes)
        stx  rRX                             ; 74DC 86 01
        ldx  #>(extend_first-80)             ; 74DE A2 29
        stx  rRX+1                           ; 74E0 86 02
        ldx  #<(next_extend_score-80)        ; 74E2 A2 2E                6736 LDU #next_extend_score
        stx  rRU                             ; 74E4 86 05
        ldx  #>(next_extend_score-80)        ; 74E6 A2 2A
        stx  rRU+1                           ; 74E8 86 06
        ldx  #<(other_next_extend-80)        ; 74EA A2 76                6739 LDY #other_next_extend
        stx  rRY                             ; 74EC 86 03
        ldx  #>(other_next_extend-80)        ; 74EE A2 2B
        stx  rRY+1                           ; 74F0 86 04
        ldy  #79                             ; 74F2 A0 4F                673D CLR <<-1,U
        cla                                  ; 74F4 62
        sta  (rRU),y                         ; 74F5 91 05
        ldy  #79                             ; 74F7 A0 4F                673F CLR <<-1,Y
        cla                                  ; 74F9 62
        sta  (rRY),y                         ; 74FA 91 03
        ldy  #81                             ; 74FC A0 51                6741 LDD ,X++
        lda  (rRX),y                         ; 74FE B1 01
        sta  rB                              ; 7500 85 00
        dey                                  ; 7502 88
        lda  (rRX),y                         ; 7503 B1 01
        tax                                  ; 7505 AA
        clc                                  ; 7506 18
        lda  rRX                             ; 7507 A5 01
        adc  #2                              ; 7509 69 02
        sta  rRX                             ; 750B 85 01
        bcc  loc_7511                        ; 750D 90 02
        inc  rRX+1                           ; 750F E6 02
loc_7511:
        txa                                  ; 7511 8A
        ldy  #80                             ; 7512 A0 50                6743 STD ,U++
        sta  (rRU),y                         ; 7514 91 05
        iny                                  ; 7516 C8
        tax                                  ; 7517 AA
        lda  rB                              ; 7518 A5 00
        sta  (rRU),y                         ; 751A 91 05
        sax                                  ; 751C 22
        tax                                  ; 751D AA
        clc                                  ; 751E 18
        lda  rRU                             ; 751F A5 05
        adc  #2                              ; 7521 69 02
        sta  rRU                             ; 7523 85 05
        bcc  loc_7529                        ; 7525 90 02
        inc  rRU+1                           ; 7527 E6 06
loc_7529:
        txa                                  ; 7529 8A
        ldy  #80                             ; 752A A0 50                6745 STD ,Y++
        sta  (rRY),y                         ; 752C 91 03
        iny                                  ; 752E C8
        lda  rB                              ; 752F A5 00
        sta  (rRY),y                         ; 7531 91 03
        tax                                  ; 7533 AA
        clc                                  ; 7534 18
        lda  rRY                             ; 7535 A5 03
        adc  #2                              ; 7537 69 02
        sta  rRY                             ; 7539 85 03
        bcc  loc_753F                        ; 753B 90 02
        inc  rRY+1                           ; 753D E6 04
loc_753F:
        txa                                  ; 753F 8A
        ldy  #80                             ; 7540 A0 50                6747 LDB ,X
        lda  (rRX),y                         ; 7542 B1 01
        sta  rB                              ; 7544 85 00
        ldy  #80                             ; 7546 A0 50                6749 STB ,U
        lda  rB                              ; 7548 A5 00
        sta  (rRU),y                         ; 754A 91 05
        ldy  #80                             ; 754C A0 50                674B STB ,Y
        lda  rB                              ; 754E A5 00
        sta  (rRY),y                         ; 7550 91 03
        stz  cur_player                      ; 7552 9C 1C 2A             674D CLR <cur_player
        stz  stage_phase                     ; 7555 9C 9A 2A             674F CLR <stage_phase
        stz  boss_round                      ; 7558 9C 98 2A             6751 CLR <boss_round
        inc  sub_phase                       ; 755B EE 0B 2A             6753 INC <sub_phase
        rts                                  ; 755E 60                   6755 RTS
setup_clear_screen:
        inc  screen_busy                     ; 755F EE 6A 2A             6756 INC <screen_busy
        inc  sub_phase                       ; 7562 EE 0B 2A             6758 INC <sub_phase
        stz  rB                              ; 7565 64 00                675A LDD #$0000
        lda  #>($0000)                       ; 7567 A9 00
        jmp  post_task                       ; 7569 4C 37 FA             675D JMP post_task
        rts                                  ; 756C 60                   6760 RTS   ; unreachable
setup_start_jingle:
        ldx  screen_busy                     ; 756D AE 6A 2A             6761 TST <screen_busy
        bne  loc_757B                        ; 7570 D0 09                6763 BNE loc_676C
        jsr  snd_music_09                    ; 7572 20 92 F9             6765 JSR snd_music_09
        inc  sub_state                       ; 7575 EE 08 2A             6768 INC <sub_state
        stz  sub_phase                       ; 7578 9C 0B 2A             676A CLR <sub_phase
loc_757B:
        rts                                  ; 757B 60                   676C RTS

; ---- sub_state 1: clear the screen and set screen orientation for the player in turn
game_player_change:
        lda  sub_phase                       ; 757C AD 0B 2A             676D LDA <sub_phase
        asl  a                               ; 757F 0A                   676F LSLA
        ldx  #<(player_start_tbl-80)         ; 7580 A2 49                6770 LDY #player_start_tbl
        stx  rRY                             ; 7582 86 03
        ldx  #>(player_start_tbl-80)         ; 7584 A2 CB
        stx  rRY+1                           ; 7586 86 04
        clc                                  ; 7588 18                   6774 JMP [A,Y]
        adc  #80                             ; 7589 69 50
        tay                                  ; 758B A8
        lda  (rRY),y                         ; 758C B1 03
        sta  rJ+1                            ; 758E 85 0C
        iny                                  ; 7590 C8
        lda  (rRY),y                         ; 7591 B1 03
        sta  rJ                              ; 7593 85 0B
        jmp  (rJ+$2000)                      ; 7595 6C 0B 20
change_clear_screen:
        lda  #$01                            ; 7598 A9 01                6776 LDA #$01
        sta  screen_busy                     ; 759A 8D 6A 2A             6778 STA <screen_busy
        stz  rB                              ; 759D 64 00                677A LDD #$0000
        lda  #>($0000)                       ; 759F A9 00
        jsr  post_task                       ; 75A1 20 37 FA             677D JSR post_task
        inc  sub_phase                       ; 75A4 EE 0B 2A             6780 INC <sub_phase
        rts                                  ; 75A7 60                   6782 RTS
change_set_orientation:
        ldx  screen_busy                     ; 75A8 AE 6A 2A             6783 TST <screen_busy
        bne  loc_75D6                        ; 75AB D0 29                6785 BNE loc_679D
        ldx  ctrl_shadow                     ; 75AD AE 1A 2A             6787 LDB <ctrl_shadow
        stx  rB                              ; 75B0 86 00
        lda  rB                              ; 75B2 A5 00                6789 ANDB #$FE
        and  #$FE                            ; 75B4 29 FE
        sta  rB                              ; 75B6 85 00
        lda  cur_player                      ; 75B8 AD 1C 2A             678B LDA <cur_player   ; flip for player 2 on a cocktail cabinet
        and  cocktail_flag                   ; 75BB 2D 43 2A             678D ANDA <cocktail_flag
        beq  loc_75CD                        ; 75BE F0 0D                678F BEQ loc_6795
        ldx  ctrl_shadow                     ; 75C0 AE 1A 2A             6791 LDB <ctrl_shadow
        stx  rB                              ; 75C3 86 00
        tax                                  ; 75C5 AA                   6793 ORB #$01
        lda  rB                              ; 75C6 A5 00
        ora  #$01                            ; 75C8 09 01
        sta  rB                              ; 75CA 85 00
        sax                                  ; 75CC 22
loc_75CD:
        jsr  apply_flip_dip                  ; 75CD 20 7C E6             6795 JSR apply_flip_dip
        inc  pl_walk_start                   ; 75D0 EE 16 31             6798 INC pl_walk_start
        inc  sub_phase                       ; 75D3 EE 0B 2A             679B INC <sub_phase
loc_75D6:
        rts                                  ; 75D6 60                   679D RTS
change_done:
        inc  sub_state                       ; 75D7 EE 08 2A             679E INC <sub_state
        stz  sub_phase                       ; 75DA 9C 0B 2A             67A0 CLR <sub_phase
        stz  sub_step                        ; 75DD 9C 0E 2A             67A2 CLR <sub_step
        rts                                  ; 75E0 60                   67A4 RTS

; ---- sub_state 2: "START" message, music, stage setup and drawing
game_stage_intro:
        lda  sub_phase                       ; 75E1 AD 0B 2A             67A5 LDA <sub_phase
        ldx  #<(stage_intro_tbl-80)          ; 75E4 A2 4F                67A7 LDY #stage_intro_tbl
        stx  rRY                             ; 75E6 86 03
        ldx  #>(stage_intro_tbl-80)          ; 75E8 A2 CB
        stx  rRY+1                           ; 75EA 86 04
        asl  a                               ; 75EC 0A                   67AB LSLA
        clc                                  ; 75ED 18                   67AC JMP [A,Y]
        adc  #80                             ; 75EE 69 50
        tay                                  ; 75F0 A8
        lda  (rRY),y                         ; 75F1 B1 03
        sta  rJ+1                            ; 75F3 85 0C
        iny                                  ; 75F5 C8
        lda  (rRY),y                         ; 75F6 B1 03
        sta  rJ                              ; 75F8 85 0B
        jmp  (rJ+$2000)                      ; 75FA 6C 0B 20
intro_show_start:
        lda  stage_in_loop                   ; 75FD AD 79 2A             67AE LDA <stage_in_loop
        asl  a                               ; 7600 0A                   67B0 LSLA
        sta  stage_x2                        ; 7601 8D B9 2A             67B1 STA <stage_x2
        inc  sub_phase                       ; 7604 EE 0B 2A             67B3 INC <sub_phase
        ldx  #<($0038)                       ; 7607 A2 38                67B5 LDD #$0038
        stx  rB                              ; 7609 86 00
        lda  #>($0038)                       ; 760B A9 00
        sta  camera_x                        ; 760D 8D D0 2A             67B8 STD <camera_x   ; reset camera
        ldx  rB                              ; 7610 A6 00
        stx  camera_x+1                      ; 7612 8E D1 2A
        ldx  #<($80FF)                       ; 7615 A2 FF                67BA LDD #$80FF
        stx  rB                              ; 7617 86 00
        lda  #>($80FF)                       ; 7619 A9 80
        sta  camera_target_x                 ; 761B 8D D2 2A             67BD STA <camera_target_x
        ; 67BF STB IO_SCROLL  (no code needed here)
        ldx  rB                              ; 761E A6 00                67C2 STB <scroll_y
        stx  scroll_y                        ; 7620 8E D4 2A
        stz  rB                              ; 7623 64 00                67C4 LDD #$0200
        lda  #>($0200)                       ; 7625 A9 02
        jsr  post_task                       ; 7627 20 37 FA             67C7 JSR post_task
        ldx  #<($010B)                       ; 762A A2 0B                67CA LDD #$010B   ; string 11: "START"
        stx  rB                              ; 762C 86 00
        lda  #>($010B)                       ; 762E A9 01
        jsr  post_task                       ; 7630 20 37 FA             67CD JSR post_task
        lda  #$C0                            ; 7633 A9 C0                67D0 LDA #$C0
        ldx  intro_done                      ; 7635 AE 99 2A             67D2 TST <intro_done   ; shorter wait after the first time
        beq  loc_763C                        ; 7638 F0 02                67D4 BEQ loc_67D8
        lda  #$60                            ; 763A A9 60                67D6 LDA #$60
loc_763C:
        sta  state_timer                     ; 763C 8D 06 2A             67D8 STA <state_timer
        ldx  #<(stage_intro_task_list-80)    ; 763F A2 59                67DA LDX #stage_intro_task_list   ; show lives
        stx  rRX                             ; 7641 86 01
        ldx  #>(stage_intro_task_list-80)    ; 7643 A2 CB
        stx  rRX+1                           ; 7645 86 02
        jsr  post_task_list                  ; 7647 20 88 FA             67DD JSR post_task_list
        ldx  two_player_game                 ; 764A AE 1D 2A             67E0 TST <two_player_game   ; two-player game: print "PLAYER ONE" / "PLAYER TWO"
        beq  loc_7661                        ; 764D F0 12                67E2 BEQ loc_67F1
        stz  rB                              ; 764F 64 00                67E4 LDD #$0100
        lda  #>($0100)                       ; 7651 A9 01
        ldx  cur_player                      ; 7653 AE 1C 2A             67E7 TST <cur_player
        beq  loc_765E                        ; 7656 F0 06                67E9 BEQ loc_67EE
        ldx  #<($0101)                       ; 7658 A2 01                67EB LDD #$0101
        stx  rB                              ; 765A 86 00
        lda  #>($0101)                       ; 765C A9 01
loc_765E:
        jmp  post_task                       ; 765E 4C 37 FA             67EE JMP post_task
loc_7661:
        rts                                  ; 7661 60                   67F1 RTS
intro_wait:
        dec  state_timer                     ; 7662 CE 06 2A             67F2 DEC <state_timer
        bne  loc_766D                        ; 7665 D0 06                67F4 BNE loc_67FA
        jsr  play_stage_music                ; 7667 20 6E 76             67F6 BSR play_stage_music
        inc  sub_phase                       ; 766A EE 0B 2A             67F8 INC <sub_phase
loc_766D:
        rts                                  ; 766D 60                   67FA RTS

; ---- Sound request selected by stage (table $BDC4), credited game only
play_stage_music:
        ldx  game_active                     ; 766E AE 1E 2A             67FB LDB <game_active
        stx  rB                              ; 7671 86 00
        beq  loc_7694                        ; 7673 F0 1F                67FD BEQ loc_6807
        ldx  stage_x2                        ; 7675 AE B9 2A             67FF LDB <stage_x2
        stx  rB                              ; 7678 86 00
        ldx  #<(stage_start_sound_tbl-80)    ; 767A A2 5E                6801 LDY #stage_start_sound_tbl
        stx  rRY                             ; 767C 86 03
        ldx  #>(stage_start_sound_tbl-80)    ; 767E A2 CB
        stx  rRY+1                           ; 7680 86 04
        lda  rB                              ; 7682 A5 00                6805 JSR [B,Y]
        clc                                  ; 7684 18
        adc  #80                             ; 7685 69 50
        tay                                  ; 7687 A8
        lda  (rRY),y                         ; 7688 B1 03
        sta  rJ+1                            ; 768A 85 0C
        iny                                  ; 768C C8
        lda  (rRY),y                         ; 768D B1 03
        sta  rJ                              ; 768F 85 0B
        jsr  rcall_J                         ; 7691 20 98 E2
loc_7694:
        rts                                  ; 7694 60                   6807 RTS
intro_setup_stage:
        stz  round_end_flag                  ; 7695 9C C2 2A             6808 CLR <round_end_flag
        lda  work_vars                       ; 7698 AD 30 30             680A LDA work_vars
        and  #$FE                            ; 769B 29 FE                680D ANDA #$FE
        sta  work_vars                       ; 769D 8D 30 30             680F STA work_vars
        stz  contact_lock                    ; 76A0 9C 32 30             6812 CLR contact_lock
        stz  cleared_3034                    ; 76A3 9C 34 30             6815 CLR cleared_3034
        lda  stage_in_loop                   ; 76A6 AD 79 2A             6818 LDA <stage_in_loop
        ldx  #<(stage_palette_tbl-80)        ; 76A9 A2 68                681A LDU #stage_palette_tbl   ; palette bank per stage
        stx  rRU                             ; 76AB 86 05
        ldx  #>(stage_palette_tbl-80)        ; 76AD A2 CB
        stx  rRU+1                           ; 76AF 86 06
        tax                                  ; 76B1 AA                   681D LDA A,U
        clc                                  ; 76B2 18
        adc  #80                             ; 76B3 69 50
        tay                                  ; 76B5 A8
        txa                                  ; 76B6 8A
        lda  (rRU),y                         ; 76B7 B1 05
        sta  pal_bank                        ; 76B9 85 27                681F STA IO_PALBANK
        jsr  init_stage_objects              ; 76BB 20 E4 BC             6822 JSR init_stage_objects   ; stage objects and timer
        inc  sub_phase                       ; 76BE EE 0B 2A             6825 INC <sub_phase
        rts                                  ; 76C1 60                   6827 RTS
intro_queue_stage_draw:
        inc  sub_phase                       ; 76C2 EE 0B 2A             6828 INC <sub_phase
        lda  #$01                            ; 76C5 A9 01                682A LDA #$01
        sta  screen_busy                     ; 76C7 8D 6A 2A             682C STA <screen_busy
        ldx  #<(stage_draw_task_list-80)     ; 76CA A2 6D                682E LDX #stage_draw_task_list   ; tasks: draw stage, lives, step number
        stx  rRX                             ; 76CC 86 01
        ldx  #>(stage_draw_task_list-80)     ; 76CE A2 CB
        stx  rRX+1                           ; 76D0 86 02
        jsr  post_task_list                  ; 76D2 20 88 FA             6831 JSR post_task_list
        rts                                  ; 76D5 60                   6834 RTS
intro_wait_draw:
        ldx  screen_busy                     ; 76D6 AE 6A 2A             6835 TST <screen_busy
        bne  loc_76E1                        ; 76D9 D0 06                6837 BNE loc_683D
        inc  sub_state                       ; 76DB EE 08 2A             6839 INC <sub_state
        stz  sub_phase                       ; 76DE 9C 0B 2A             683B CLR <sub_phase
loc_76E1:
        rts                                  ; 76E1 60                   683D RTS

; ---- sub_state 3: place the player, start the entrance countdown, reset frame_count
game_round_init:
        stz  blink_count                     ; 76E2 9C 07 2A             683E CLR <blink_count
        jsr  init_player_object              ; 76E5 20 9D BC             6840 JSR init_player_object
        lda  #$30                            ; 76E8 A9 30                6843 LDA #$30
        sta  intro_timer                     ; 76EA 8D 09 2A             6845 STA <intro_timer
        inc  sub_state                       ; 76ED EE 08 2A             6847 INC <sub_state
        stz  sub_phase                       ; 76F0 9C 0B 2A             6849 CLR <sub_phase
        stz  frame_count                     ; 76F3 9C 1F 2A             684B CLR <frame_count
        stz  frame_count_lo                  ; 76F6 9C 20 2A             684D CLR <frame_count_lo
        rts                                  ; 76F9 60                   684F RTS

; ---- sub_state 4: entrance, then per frame: input, player, enemies, camera, sprites
game_play:
        lda  intro_done                      ; 76FA AD 99 2A             6850 LDA <intro_done
        beq  loc_7722                        ; 76FD F0 23                6852 BEQ loc_6872
        lda  midstage_timer                  ; 76FF AD C8 2A             6854 LDA <midstage_timer   ; boss entrance (run_boss_intro) replaces normal play while midstage_timer is non-zero (set at $9A2D when the first wave is gone)
        beq  loc_7707                        ; 7702 F0 03                6856 BNE loc_68B1
        jmp  loc_778C                        ; 7704 4C 8C 77
loc_7707:
        jsr  read_player_input               ; 7707 20 A0 81             6858 JSR read_player_input   ; read controls
        jsr  player_frame_extra              ; 770A 20 AE 85             685B JSR player_frame_extra   ; player update
        jsr  update_stage_hazards            ; 770D 20 3F BF             685E JSR update_stage_hazards   ; enemies, items and timer
        jsr  update_round_timers             ; 7710 20 34 BE             6861 JSR update_round_timers
        jsr  scroll_camera                   ; 7713 20 D6 77             6864 JSR scroll_camera
        jsr  redraw_edge_column              ; 7716 20 1F E8             6867 JSR redraw_edge_column
loc_7719:
        jsr  demo_overlay_sprites            ; 7719 20 33 77             686A BSR demo_overlay_sprites
loc_771C:
        jsr  get_sprite_flip                 ; 771C 20 82 E6             686C JSR get_sprite_flip
        jmp  build_sprite_buffer             ; 771F 4C 33 BD             686F JMP build_sprite_buffer
loc_7722:
        dec  intro_timer                     ; 7722 CE 09 2A             6872 DEC <intro_timer   ; entrance phase
        beq  loc_772C                        ; 7725 F0 05                6874 BEQ loc_687A
        jsr  player_entrance_jump            ; 7727 20 91 77             6876 BSR player_entrance_jump
        bra  loc_7719                        ; 772A 80 ED                6878 BRA loc_686A
loc_772C:
        inc  intro_done                      ; 772C EE 99 2A             687A INC <intro_done
        inc  pl_walk_start                   ; 772F EE 16 31             687C INC pl_walk_start
        rts                                  ; 7732 60                   687F RTS

; ---- Demo only: build a blinking two-sprite overlay in objects 20 and 21
demo_overlay_sprites:
        lda  game_active                     ; 7733 AD 1E 2A             6880 LDA <game_active
        bne  loc_778B                        ; 7736 D0 53                6882 BNE loc_68B0
        ldx  #<(spr3380_ix-80)               ; 7738 A2 40                6884 LDX #spr3380_ix
        stx  rRX                             ; 773A 86 01
        ldx  #>(spr3380_ix-80)               ; 773C A2 33
        stx  rRX+1                           ; 773E 86 02
        lda  frame_count_lo                  ; 7740 AD 20 2A             6887 LDA <frame_count_lo
        and  #$10                            ; 7743 29 10                6889 ANDA #$10
        ldy  #64                             ; 7745 A0 40                688B STA <<-$10,X
        sta  (rRX),y                         ; 7747 91 01
        ldy  #96                             ; 7749 A0 60                688D STA <$10,X
        sta  (rRX),y                         ; 774B 91 01
        ldx  #<($7787)                       ; 774D A2 87                6890 LDD #$7787
        stx  rB                              ; 774F 86 00
        lda  #>($7787)                       ; 7751 A9 77
        ldy  #68                             ; 7753 A0 44                6893 STA <<-$0C,X
        sta  (rRX),y                         ; 7755 91 01
        ldy  #100                            ; 7757 A0 64                6895 STB <$14,X
        lda  rB                              ; 7759 A5 00
        sta  (rRX),y                         ; 775B 91 01
        lda  #$90                            ; 775D A9 90                6898 LDA #$90
        ldy  #70                             ; 775F A0 46                689A STA <<-$0A,X
        sta  (rRX),y                         ; 7761 91 01
        ldy  #102                            ; 7763 A0 66                689C STA <$16,X
        sta  (rRX),y                         ; 7765 91 01
        ldx  #<($5C80)                       ; 7767 A2 80                689F LDD #$5C80
        stx  rB                              ; 7769 86 00
        lda  #>($5C80)                       ; 776B A9 5C
        ldy  #72                             ; 776D A0 48                68A2 STD <<-8,X
        sta  (rRX),y                         ; 776F 91 01
        iny                                  ; 7771 C8
        lda  rB                              ; 7772 A5 00
        sta  (rRX),y                         ; 7774 91 01
        lda  #$5D                            ; 7776 A9 5D                68A4 LDA #$5D
        ldy  #104                            ; 7778 A0 68                68A6 STD <$18,X
        sta  (rRX),y                         ; 777A 91 01
        iny                                  ; 777C C8
        lda  rB                              ; 777D A5 00
        sta  (rRX),y                         ; 777F 91 01
        lda  #$FF                            ; 7781 A9 FF                68A9 LDA #$FF
        ldy  #88                             ; 7783 A0 58                68AB STA <<8,X
        sta  (rRX),y                         ; 7785 91 01
        ldy  #120                            ; 7787 A0 78                68AD STA <$28,X
        sta  (rRX),y                         ; 7789 91 01
loc_778B:
        rts                                  ; 778B 60                   68B0 RTS
loc_778C:
        jsr  run_boss_intro                  ; 778C 20 15 58             68B1 JSR run_boss_intro
        bra  loc_771C                        ; 778F 80 8B                68B4 BRA loc_686C

; ---- Start and continue the player's jump-in using the player jump handler at $83E7
player_entrance_jump:
        ldx  #<(pl_dead-80)                  ; 7791 A2 C0                68B6 LDX #pl_dead
        stx  rRX                             ; 7793 86 01
        ldx  #>(pl_dead-80)                  ; 7795 A2 30
        stx  rRX+1                           ; 7797 86 02
        ldy  #90                             ; 7799 A0 5A                68B9 LDA <<$0A,X
        lda  (rRX),y                         ; 779B B1 01
        bne  loc_77BA                        ; 779D D0 1B                68BB BNE loc_68CA
        stz  rB                              ; 779F 64 00                68BD LDD #$0300
        lda  #>($0300)                       ; 77A1 A9 03
        ldy  #92                             ; 77A3 A0 5C                68C0 STD <<$0C,X
        sta  (rRX),y                         ; 77A5 91 01
        iny                                  ; 77A7 C8
        lda  rB                              ; 77A8 A5 00
        sta  (rRX),y                         ; 77AA 91 01
        ldy  #70                             ; 77AC A0 46                68C2 LDA <<-$0A,X
        lda  (rRX),y                         ; 77AE B1 01
        ldy  #91                             ; 77B0 A0 5B                68C4 STA <<$0B,X
        sta  (rRX),y                         ; 77B2 91 01
        lda  #$01                            ; 77B4 A9 01                68C6 LDA #$01
        ldy  #85                             ; 77B6 A0 55                68C8 STA <<5,X
        sta  (rRX),y                         ; 77B8 91 01
loc_77BA:
        jsr  act_kick                        ; 77BA 20 21 9D             68CA JSR act_kick
        rts                                  ; 77BD 60                   68CD RTS

; ---- Switch to sub_state 6 (death), play its sound, set a $20-frame delay
start_player_death:
        lda  #$06                            ; 77BE A9 06                68CE LDA #$06
        sta  sub_state                       ; 77C0 8D 08 2A             68D0 STA <sub_state
        stz  sub_phase                       ; 77C3 9C 0B 2A             68D2 CLR <sub_phase
        stz  sub_step                        ; 77C6 9C 0E 2A             68D4 CLR <sub_step
        jsr  snd_sfx_0a                      ; 77C9 20 E2 F8             68D6 JSR snd_sfx_0a
        ldx  #<($2030)                       ; 77CC A2 30                68D9 LDD #$2030
        stx  rB                              ; 77CE 86 00
        lda  #>($2030)                       ; 77D0 A9 20
        sta  state_timer                     ; 77D2 8D 06 2A             68DC STA <state_timer
        rts                                  ; 77D5 60                   68DE RTS

; ---- Follow the player: compute the shift, move scroll register and all 24 objects
scroll_camera:
        stz  tmp_50                          ; 77D6 9C 50 2A             68DF CLR <tmp_50
        jsr  compute_scroll_delta            ; 77D9 20 A9 78             68E1 JSR compute_scroll_delta
        jsr  apply_scroll                    ; 77DC 20 51 78             68E4 BSR apply_scroll
        ldx  #<(pl_dead-80)                  ; 77DF A2 C0                68E6 LDX #pl_dead
        stx  rRX                             ; 77E1 86 01
        ldx  #>(pl_dead-80)                  ; 77E3 A2 30
        stx  rRX+1                           ; 77E5 86 02
        lda  #$18                            ; 77E7 A9 18                68E9 LDA #$18
loc_77E9:
        ldy  #68                             ; 77E9 A0 44                68EB LDB <<-$0C,X   ; shift every object's x by scroll_delta
        tax                                  ; 77EB AA
        lda  (rRX),y                         ; 77EC B1 01
        sta  rB                              ; 77EE 85 00
        sax                                  ; 77F0 22
        tax                                  ; 77F1 AA                   68ED ADDB <scroll_delta
        lda  rB                              ; 77F2 A5 00
        clc                                  ; 77F4 18
        adc  scroll_delta                    ; 77F5 6D D3 2A
        sta  rB                              ; 77F8 85 00
        sax                                  ; 77FA 22
        ldy  #68                             ; 77FB A0 44                68EF STB <<-$0C,X
        tax                                  ; 77FD AA
        lda  rB                              ; 77FE A5 00
        sta  (rRX),y                         ; 7800 91 01
        sax                                  ; 7802 22
        tax                                  ; 7803 AA                   68F1 LEAX <$20,X
        clc                                  ; 7804 18
        lda  rRX                             ; 7805 A5 01
        adc  #32                             ; 7807 69 20
        sta  rRX                             ; 7809 85 01
        bcc  loc_780F                        ; 780B 90 02
        inc  rRX+1                           ; 780D E6 02
loc_780F:
        txa                                  ; 780F 8A
        dec  a                               ; 7810 3A                   68F4 DECA
        bne  loc_77E9                        ; 7811 D0 D6                68F5 BNE loc_68EB
        lda  hurry_active                    ; 7813 AD 68 30             68F7 LDA hurry_active   ; during the time warning objects 20..23 are moved back (stay fixed on screen)
        beq  loc_784C                        ; 7816 F0 34                68FA BEQ loc_690D
        ldx  #<(spr3380_ix-80)               ; 7818 A2 40                68FC LDX #spr3380_ix
        stx  rRX                             ; 781A 86 01
        ldx  #>(spr3380_ix-80)               ; 781C A2 33
        stx  rRX+1                           ; 781E 86 02
        lda  #$04                            ; 7820 A9 04                68FF LDA #$04
loc_7822:
        ldy  #68                             ; 7822 A0 44                6901 LDB <<-$0C,X
        tax                                  ; 7824 AA
        lda  (rRX),y                         ; 7825 B1 01
        sta  rB                              ; 7827 85 00
        sax                                  ; 7829 22
        tax                                  ; 782A AA                   6903 SUBB <scroll_delta
        lda  rB                              ; 782B A5 00
        sec                                  ; 782D 38
        sbc  scroll_delta                    ; 782E ED D3 2A
        sta  rB                              ; 7831 85 00
        sax                                  ; 7833 22
        ldy  #68                             ; 7834 A0 44                6905 STB <<-$0C,X
        tax                                  ; 7836 AA
        lda  rB                              ; 7837 A5 00
        sta  (rRX),y                         ; 7839 91 01
        sax                                  ; 783B 22
        tax                                  ; 783C AA                   6907 LEAX <$20,X
        clc                                  ; 783D 18
        lda  rRX                             ; 783E A5 01
        adc  #32                             ; 7840 69 20
        sta  rRX                             ; 7842 85 01
        bcc  loc_7848                        ; 7844 90 02
        inc  rRX+1                           ; 7846 E6 02
loc_7848:
        txa                                  ; 7848 8A
        dec  a                               ; 7849 3A                   690A DECA
        bne  loc_7822                        ; 784A D0 D6                690B BNE loc_6901
loc_784C:
        rol  a                               ; 784C 2A                   690D RTS
        eor  #1                              ; 784D 49 01
        ror  a                               ; 784F 6A
        rts                                  ; 7850 60

; ---- Step the scroll register and view_pos one pixel per unit of tmp_51
apply_scroll:
        lda  scroll_delta                    ; 7851 AD D3 2A             690E LDA <scroll_delta
        beq  loc_78A8                        ; 7854 F0 52                6910 BEQ loc_6935
        lda  scroll_dir                      ; 7856 AD D5 2A             6912 LDA <scroll_dir
        bne  loc_7882                        ; 7859 D0 27                6914 BNE loc_6926
loc_785B:
        dec  scroll_y                        ; 785B CE D4 2A             6916 DEC <scroll_y
        lda  scroll_y                        ; 785E AD D4 2A             6918 LDA <scroll_y
        ldx  camera_x+1                      ; 7861 AE D1 2A             691A LDD <camera_x
        stx  rB                              ; 7864 86 00
        lda  camera_x                        ; 7866 AD D0 2A
        tax                                  ; 7869 AA                   691C ADDD #$0001
        clc                                  ; 786A 18
        lda  rB                              ; 786B A5 00
        adc  #<($0001)                       ; 786D 69 01
        sta  rB                              ; 786F 85 00
        txa                                  ; 7871 8A
        adc  #>($0001)                       ; 7872 69 00
        sta  camera_x                        ; 7874 8D D0 2A             691F STD <camera_x
        ldx  rB                              ; 7877 A6 00
        stx  camera_x+1                      ; 7879 8E D1 2A
        dec  tmp_51                          ; 787C CE 51 2A             6921 DEC <tmp_51
        bne  loc_785B                        ; 787F D0 DA                6923 BNE loc_6916
        rts                                  ; 7881 60                   6925 RTS
loc_7882:
        inc  scroll_y                        ; 7882 EE D4 2A             6926 INC <scroll_y
        lda  scroll_y                        ; 7885 AD D4 2A             6928 LDA <scroll_y
        ldx  camera_x+1                      ; 7888 AE D1 2A             692A LDD <camera_x
        stx  rB                              ; 788B 86 00
        lda  camera_x                        ; 788D AD D0 2A
        tax                                  ; 7890 AA                   692C SUBD #$0001
        sec                                  ; 7891 38
        lda  rB                              ; 7892 A5 00
        sbc  #<($0001)                       ; 7894 E9 01
        sta  rB                              ; 7896 85 00
        txa                                  ; 7898 8A
        sbc  #>($0001)                       ; 7899 E9 00
        sta  camera_x                        ; 789B 8D D0 2A             692F STD <camera_x
        ldx  rB                              ; 789E A6 00
        stx  camera_x+1                      ; 78A0 8E D1 2A
        dec  tmp_51                          ; 78A3 CE 51 2A             6931 DEC <tmp_51
        bne  loc_7882                        ; 78A6 D0 DA                6933 BNE loc_6926
loc_78A8:
        rts                                  ; 78A8 60                   6935 RTS

; ---- Signed shift that brings player x to camera_target_x, limited so view_pos stays in 0..$70
compute_scroll_delta:
        ldx  #<(pl_dead-80)                  ; 78A9 A2 C0                6936 LDX #pl_dead
        stx  rRX                             ; 78AB 86 01
        ldx  #>(pl_dead-80)                  ; 78AD A2 30
        stx  rRX+1                           ; 78AF 86 02
        lda  camera_target_x                 ; 78B1 AD D2 2A             6939 LDA <camera_target_x
        ldy  #68                             ; 78B4 A0 44                693B CMPA <<-$0C,X
        cmp  (rRX),y                         ; 78B6 D1 01
        beq  loc_791C                        ; 78B8 F0 62                693D BEQ loc_6968
        ldx  #$01                            ; 78BA A2 01                693F LDB #$01
        stx  rB                              ; 78BC 86 00
        ldy  #68                             ; 78BE A0 44                6941 SUBA <<-$0C,X
        sec                                  ; 78C0 38
        sbc  (rRX),y                         ; 78C1 F1 01
        bcs  loc_78CA                        ; 78C3 B0 05                6943 BCC loc_6947
        stz  rB                              ; 78C5 64 00                6945 CLRB
        eor  #$FF                            ; 78C7 49 FF                6946 NEGA
        inc  a                               ; 78C9 1A
loc_78CA:
        sta  tmp_51                          ; 78CA 8D 51 2A             6947 STA <tmp_51
        ldx  rB                              ; 78CD A6 00                6949 STB <scroll_dir
        stx  scroll_dir                      ; 78CF 8E D5 2A
        ldx  rB                              ; 78D2 A6 00                694B TSTB
        beq  loc_78D9                        ; 78D4 F0 03                694C BNE loc_6984
        jmp  loc_795E                        ; 78D6 4C 5E 79
loc_78D9:
        ldx  camera_x+1                      ; 78D9 AE D1 2A             694E LDD <camera_x
        stx  rB                              ; 78DC 86 00
        lda  camera_x                        ; 78DE AD D0 2A
        tax                                  ; 78E1 AA
        ora  rB                              ; 78E2 05 00
        sax                                  ; 78E4 22
        beq  loc_7920                        ; 78E5 F0 39                6950 BEQ loc_696B
        cmp  #>($0070)                       ; 78E7 C9 00                6952 CMPD #$0070   ; right limit of the stage view
        bne  loc_78EF                        ; 78E9 D0 04
        ldx  rB                              ; 78EB A6 00
        cpx  #<($0070)                       ; 78ED E0 70
loc_78EF:
        bcs  loc_791C                        ; 78EF B0 2B                6956 BCC loc_6968
        ldx  camera_x+1                      ; 78F1 AE D1 2A             6958 LDD <camera_x
        stx  rB                              ; 78F4 86 00
        lda  camera_x                        ; 78F6 AD D0 2A
        tax                                  ; 78F9 AA                   695A ADDD <tmp_50
        clc                                  ; 78FA 18
        lda  rB                              ; 78FB A5 00
        adc  tmp_50+1                        ; 78FD 6D 51 2A
        sta  rB                              ; 7900 85 00
        txa                                  ; 7902 8A
        adc  tmp_50                          ; 7903 6D 50 2A
        cmp  #>($0070)                       ; 7906 C9 00                695C CMPD #$0070
        bne  loc_790E                        ; 7908 D0 04
        ldx  rB                              ; 790A A6 00
        cpx  #<($0070)                       ; 790C E0 70
loc_790E:
        beq  loc_7912                        ; 790E F0 02                6960 BHI loc_6979
        bcs  loc_7937                        ; 7910 B0 25
loc_7912:
        lda  tmp_51                          ; 7912 AD 51 2A             6962 LDA <tmp_51
        eor  #$FF                            ; 7915 49 FF                6964 NEGA
        inc  a                               ; 7917 1A
        sta  scroll_delta                    ; 7918 8D D3 2A             6965 STA <scroll_delta
        rts                                  ; 791B 60                   6967 RTS
loc_791C:
        stz  scroll_delta                    ; 791C 9C D3 2A             6968 CLR <scroll_delta
        rts                                  ; 791F 60                   696A RTS
loc_7920:
        ldy  #68                             ; 7920 A0 44                696B LDA <<-$0C,X
        lda  (rRX),y                         ; 7922 B1 01
        cmp  #$80                            ; 7924 C9 80                696D CMPA #$80
        bcc  loc_791C                        ; 7926 90 F4                696F BLS loc_6968
        beq  loc_791C                        ; 7928 F0 F2
        sec                                  ; 792A 38                   6971 SUBA #$80
        sbc  #$80                            ; 792B E9 80
        sta  tmp_51                          ; 792D 8D 51 2A             6973 STA <tmp_51
        eor  #$FF                            ; 7930 49 FF                6975 NEGA
        inc  a                               ; 7932 1A
        sta  scroll_delta                    ; 7933 8D D3 2A             6976 STA <scroll_delta
        rts                                  ; 7936 60                   6978 RTS
loc_7937:
        ldx  #<($0070)                       ; 7937 A2 70                6979 LDD #$0070
        stx  rB                              ; 7939 86 00
        lda  #>($0070)                       ; 793B A9 00
        tax                                  ; 793D AA                   697C SUBD <camera_x
        sec                                  ; 793E 38
        lda  rB                              ; 793F A5 00
        sbc  camera_x+1                      ; 7941 ED D1 2A
        sta  rB                              ; 7944 85 00
        txa                                  ; 7946 8A
        sbc  camera_x                        ; 7947 ED D0 2A
        ldx  rB                              ; 794A A6 00                697E STB <tmp_51
        stx  tmp_51                          ; 794C 8E 51 2A
        tax                                  ; 794F AA                   6980 NEGB
        lda  rB                              ; 7950 A5 00
        eor  #$FF                            ; 7952 49 FF
        inc  a                               ; 7954 1A
        sta  rB                              ; 7955 85 00
        sax                                  ; 7957 22
        ldx  rB                              ; 7958 A6 00                6981 STB <scroll_delta
        stx  scroll_delta                    ; 795A 8E D3 2A
        rts                                  ; 795D 60                   6983 RTS
loc_795E:
        ldx  camera_x+1                      ; 795E AE D1 2A             6984 LDD <camera_x
        stx  rB                              ; 7961 86 00
        lda  camera_x                        ; 7963 AD D0 2A
        tax                                  ; 7966 AA
        ora  rB                              ; 7967 05 00
        sax                                  ; 7969 22
        beq  loc_791C                        ; 796A F0 B0                6986 BEQ loc_6968
        cmp  #>($0070)                       ; 796C C9 00                6988 CMPD #$0070
        bne  loc_7974                        ; 796E D0 04
        ldx  rB                              ; 7970 A6 00
        cpx  #<($0070)                       ; 7972 E0 70
loc_7974:
        beq  loc_7992                        ; 7974 F0 1C                698C BEQ loc_6999
        ldx  camera_x+1                      ; 7976 AE D1 2A             698E LDD <camera_x
        stx  rB                              ; 7979 86 00
        lda  camera_x                        ; 797B AD D0 2A
        tax                                  ; 797E AA                   6990 SUBD <tmp_50
        sec                                  ; 797F 38
        lda  rB                              ; 7980 A5 00
        sbc  tmp_50+1                        ; 7982 ED 51 2A
        txa                                  ; 7985 8A
        sbc  tmp_50                          ; 7986 ED 50 2A
        bcc  loc_79A7                        ; 7989 90 1C                6992 BCS loc_69A7
        lda  tmp_51                          ; 798B AD 51 2A             6994 LDA <tmp_51
        sta  scroll_delta                    ; 798E 8D D3 2A             6996 STA <scroll_delta
        rts                                  ; 7991 60                   6998 RTS
loc_7992:
        ldy  #68                             ; 7992 A0 44                6999 LDA <<-$0C,X
        lda  (rRX),y                         ; 7994 B1 01
        cmp  #$80                            ; 7996 C9 80                699B CMPA #$80
        bcs  loc_791C                        ; 7998 B0 82                699D BCC loc_6968
        sec                                  ; 799A 38                   699F SUBA #$80
        sbc  #$80                            ; 799B E9 80
        eor  #$FF                            ; 799D 49 FF                69A1 NEGA
        inc  a                               ; 799F 1A
        sta  tmp_51                          ; 79A0 8D 51 2A             69A2 STA <tmp_51
        sta  scroll_delta                    ; 79A3 8D D3 2A             69A4 STA <scroll_delta
        rts                                  ; 79A6 60                   69A6 RTS
loc_79A7:
        ldx  camera_x+1                      ; 79A7 AE D1 2A             69A7 LDD <camera_x
        stx  rB                              ; 79AA 86 00
        lda  camera_x                        ; 79AC AD D0 2A
        ldx  rB                              ; 79AF A6 00                69A9 STB <tmp_51
        stx  tmp_51                          ; 79B1 8E 51 2A
        ldx  rB                              ; 79B4 A6 00                69AB STB <scroll_delta
        stx  scroll_delta                    ; 79B6 8E D3 2A
        rts                                  ; 79B9 60                   69AD RTS

; ---- sub_state 5
game_stage_clear:
        lda  sub_phase                       ; 79BA AD 0B 2A             6A3C LDA <sub_phase
        asl  a                               ; 79BD 0A                   6A3E LSLA
        ldx  #<(stage_clear_tbl-80)          ; 79BE A2 94                6A3F LDY #stage_clear_tbl
        stx  rRY                             ; 79C0 86 03
        ldx  #>(stage_clear_tbl-80)          ; 79C2 A2 CB
        stx  rRY+1                           ; 79C4 86 04
        clc                                  ; 79C6 18                   6A43 JSR [A,Y]
        adc  #80                             ; 79C7 69 50
        tay                                  ; 79C9 A8
        lda  (rRY),y                         ; 79CA B1 03
        sta  rJ+1                            ; 79CC 85 0C
        iny                                  ; 79CE C8
        lda  (rRY),y                         ; 79CF B1 03
        sta  rJ                              ; 79D1 85 0B
        jsr  rcall_J                         ; 79D3 20 98 E2
        jsr  get_sprite_flip                 ; 79D6 20 82 E6             6A45 JSR get_sprite_flip
        jmp  build_sprite_buffer             ; 79D9 4C 33 BD             6A48 JMP build_sprite_buffer
clear_raise_difficulty:
        ldx  #<(hit_dir_unused-80)           ; 79DC A2 38                6A4B LDU #hit_dir_unused
        stx  rRU                             ; 79DE 86 05
        ldx  #>(hit_dir_unused-80)           ; 79E0 A2 2A
        stx  rRU+1                           ; 79E2 86 06
        ldx  #<($0009)                       ; 79E4 A2 09                6A4E LDD #$0009
        stx  rB                              ; 79E6 86 00
        lda  #>($0009)                       ; 79E8 A9 00
loc_79EA:
        ldy  #80                             ; 79EA A0 50                6A51 STA ,U+
        sta  (rRU),y                         ; 79EC 91 05
        inc  rRU                             ; 79EE E6 05
        bne  loc_79F4                        ; 79F0 D0 02
        inc  rRU+1                           ; 79F2 E6 06
loc_79F4:
        dec  rB                              ; 79F4 C6 00                6A53 DECB
        bne  loc_79EA                        ; 79F6 D0 F2                6A54 BNE loc_6A51
        ldx  difficulty_level                ; 79F8 AE 7B 2A             6A56 LDB <difficulty_level
        stx  rB                              ; 79FB 86 00
        inc  rB                              ; 79FD E6 00                6A58 INCB
        ldx  rB                              ; 79FF A6 00                6A59 CMPB #$1F
        cpx  #$1F                            ; 7A01 E0 1F
        bcc  loc_7A0B                        ; 7A03 90 06                6A5B BLS loc_6A5F
        beq  loc_7A0B                        ; 7A05 F0 04
        ldx  #$1F                            ; 7A07 A2 1F                6A5D LDB #$1F
        stx  rB                              ; 7A09 86 00
loc_7A0B:
        ldx  rB                              ; 7A0B A6 00                6A5F STB <difficulty_level
        stx  difficulty_level                ; 7A0D 8E 7B 2A
        ldx  rB                              ; 7A10 A6 00                6A61 STB <difficulty
        stx  difficulty                      ; 7A12 8E 7C 2A
        inc  sub_phase                       ; 7A15 EE 0B 2A             6A63 INC <sub_phase
        rts                                  ; 7A18 60                   6A65 RTS
clear_wait_exit:
        lda  pl_airborne                     ; 7A19 AD 13 31             6A66 LDA pl_airborne   ; let the player finish the current movement first
        beq  loc_7A2A                        ; 7A1C F0 0C                6A69 BEQ loc_6A77
        jsr  player_update                   ; 7A1E 20 B7 85             6A6B JSR player_update
        jsr  update_enemies                  ; 7A21 20 C9 5E             6A6E JSR update_enemies
        jsr  scroll_camera                   ; 7A24 20 D6 77             6A71 JSR scroll_camera
        jmp  redraw_edge_column              ; 7A27 4C 1F E8             6A74 JMP redraw_edge_column
loc_7A2A:
        lda  pl_body_attr                    ; 7A2A AD 09 31             6A77 LDA pl_body_attr
        and  #$FC                            ; 7A2D 29 FC                6A7A ANDA #$FC
        sta  pl_body_attr                    ; 7A2F 8D 09 31             6A7C STA pl_body_attr
        lda  clear_timer                     ; 7A32 AD 31 30             6A7F LDA clear_timer
        cmp  #$01                            ; 7A35 C9 01                6A82 CMPA #$01
        beq  loc_7A3C                        ; 7A37 F0 03                6A84 BEQ loc_6A89
        jmp  round_clear_sequence            ; 7A39 4C 4C 8E             6A86 JMP round_clear_sequence   ; run the exit sequence until clear_timer ($3031) reaches 1
loc_7A3C:
        stz  clear_timer                     ; 7A3C 9C 31 30             6A89 CLR clear_timer
        stz  contact_lock                    ; 7A3F 9C 32 30             6A8C CLR contact_lock
        stz  flyby_state                     ; 7A42 9C 9B 2A             6A8F CLR <flyby_state
        inc  sub_phase                       ; 7A45 EE 0B 2A             6A91 INC <sub_phase
        rts                                  ; 7A48 60                   6A93 RTS
clear_pause:
        inc  sub_phase                       ; 7A49 EE 0B 2A             6A94 INC <sub_phase
        rts                                  ; 7A4C 60                   6A96 RTS
clear_next_stage:
        inc  stage_in_loop                   ; 7A4D EE 79 2A             6A97 INC <stage_in_loop
        lda  stage_in_loop                   ; 7A50 AD 79 2A             6A99 LDA <stage_in_loop
        cmp  #$05                            ; 7A53 C9 05                6A9B CMPA #$05   ; five stages, then the loop counter advances
        bcc  loc_7A5D                        ; 7A55 90 06                6A9D BCS loc_6AA3
        inc  loop_count                      ; 7A57 EE 7A 2A             6A9F INC <loop_count
        stz  stage_in_loop                   ; 7A5A 9C 79 2A             6AA1 CLR <stage_in_loop
loc_7A5D:
        jsr  clear_work_ram                  ; 7A5D 20 0A 7D             6AA3 JSR clear_work_ram
        inc  screen_busy                     ; 7A60 EE 6A 2A             6AA6 INC <screen_busy
        stz  rB                              ; 7A63 64 00                6AA8 LDD #$0000
        lda  #>($0000)                       ; 7A65 A9 00
        jsr  post_task                       ; 7A67 20 37 FA             6AAB JSR post_task
        inc  sub_phase                       ; 7A6A EE 0B 2A             6AAE INC <sub_phase
        rts                                  ; 7A6D 60                   6AB0 RTS
clear_reset_wave:
        ldx  screen_busy                     ; 7A6E AE 6A 2A             6AB1 TST <screen_busy
        bne  loc_7A81                        ; 7A71 D0 0E                6AB3 BNE loc_6ABF
        stz  boss_round                      ; 7A73 9C 98 2A             6AB5 CLR <boss_round
        lda  #$15                            ; 7A76 A9 15                6AB7 LDA #$15   ; 21 enemies for later stages
        sta  enemies_left                    ; 7A78 8D 87 2A             6AB9 STA <enemies_left
        stz  stage_phase                     ; 7A7B 9C 9A 2A             6ABB CLR <stage_phase
        inc  sub_phase                       ; 7A7E EE 0B 2A             6ABD INC <sub_phase
loc_7A81:
        rts                                  ; 7A81 60                   6ABF RTS
clear_to_intro:
        lda  #$02                            ; 7A82 A9 02                6AC0 LDA #$02
        sta  sub_state                       ; 7A84 8D 08 2A             6AC2 STA <sub_state
        stz  sub_phase                       ; 7A87 9C 0B 2A             6AC4 CLR <sub_phase
        stz  sub_step                        ; 7A8A 9C 0E 2A             6AC6 CLR <sub_step
        rts                                  ; 7A8D 60                   6AC8 RTS

; ---- sub_state 6
game_death:
        lda  sub_phase                       ; 7A8E AD 0B 2A             6AC9 LDA <sub_phase
        asl  a                               ; 7A91 0A                   6ACB LSLA
        ldx  #<(life_lost_tbl-80)            ; 7A92 A2 A0                6ACC LDY #life_lost_tbl
        stx  rRY                             ; 7A94 86 03
        ldx  #>(life_lost_tbl-80)            ; 7A96 A2 CB
        stx  rRY+1                           ; 7A98 86 04
        clc                                  ; 7A9A 18                   6AD0 JSR [A,Y]
        adc  #80                             ; 7A9B 69 50
        tay                                  ; 7A9D A8
        lda  (rRY),y                         ; 7A9E B1 03
        sta  rJ+1                            ; 7AA0 85 0C
        iny                                  ; 7AA2 C8
        lda  (rRY),y                         ; 7AA3 B1 03
        sta  rJ                              ; 7AA5 85 0B
        jsr  rcall_J                         ; 7AA7 20 98 E2
        jsr  get_sprite_flip                 ; 7AAA 20 82 E6             6AD2 JSR get_sprite_flip
        jmp  build_sprite_buffer             ; 7AAD 4C 33 BD             6AD5 JMP build_sprite_buffer
death_delay:
        ldx  difficulty_level                ; 7AB0 AE 7B 2A             6AD8 LDB <difficulty_level
        stx  rB                              ; 7AB3 86 00
        ldx  rB                              ; 7AB5 A6 00                6ADA STB <difficulty
        stx  difficulty                      ; 7AB7 8E 7C 2A
        dec  state_timer                     ; 7ABA CE 06 2A             6ADC DEC <state_timer
        bne  loc_7AC5                        ; 7ABD D0 06                6ADE BNE loc_6AE5
        jsr  snd_stop_music_08               ; 7ABF 20 9D F9             6AE0 JSR snd_stop_music_08
        inc  sub_phase                       ; 7AC2 EE 0B 2A             6AE3 INC <sub_phase
loc_7AC5:
        rts                                  ; 7AC5 60                   6AE5 RTS
death_wait_animation:
        jsr  death_animate                   ; 7AC6 20 D5 7A             6AE6 BSR death_animate
        ldy  #89                             ; 7AC9 A0 59                6AE8 TST <<9,X
        tax                                  ; 7ACB AA
        lda  (rRX),y                         ; 7ACC B1 01
        sax                                  ; 7ACE 22
        bne  loc_7AD4                        ; 7ACF D0 03                6AEA BNE loc_6AEE
        inc  sub_phase                       ; 7AD1 EE 0B 2A             6AEC INC <sub_phase
loc_7AD4:
        rts                                  ; 7AD4 60                   6AEE RTS

; ---- Move the player's image into objects 22-23 and animate the fall for $B0 frames; returns X = $33D0
death_animate:
        stz  pl_limb_on                      ; 7AD5 9C 40 31             6AEF CLR pl_limb_on
        lda  round_end_flag                  ; 7AD8 AD C2 2A             6AF2 LDA <round_end_flag
        cmp  #$02                            ; 7ADB C9 02                6AF4 CMPA #$02   ; 2 = died by time out: print "TIME OVER"
        bne  loc_7AFA                        ; 7ADD D0 1B                6AF6 BNE loc_6B08
        ldx  #<(vram_3F80-80)                ; 7ADF A2 30                6AF8 LDX #vram_3F80
        stx  rRX                             ; 7AE1 86 01
        ldx  #>(vram_3F80-80)                ; 7AE3 A2 3F
        stx  rRX+1                           ; 7AE5 86 02
        ldx  #<(msg_time_over-80)            ; 7AE7 A2 E6                6AFB LDU #msg_time_over
        stx  rRU                             ; 7AE9 86 05
        ldx  #>(msg_time_over-80)            ; 7AEB A2 CB
        stx  rRU+1                           ; 7AED 86 06
        jsr  scrolled_text_addr              ; 7AEF 20 91 7C             6AFE JSR scrolled_text_addr
        lda  #$00                            ; 7AF2 A9 00                6B01 LDA #$00
        jsr  print_string_body               ; 7AF4 20 58 B3             6B03 JSR print_string_body
        stz  round_end_flag                  ; 7AF7 9C C2 2A             6B06 CLR <round_end_flag
loc_7AFA:
        lda  death_anim_on                   ; 7AFA AD DA 33             6B08 LDA death_anim_on
        cmp  #$B0                            ; 7AFD C9 B0                6B0B CMPA #$B0
        beq  loc_7B70                        ; 7AFF F0 6F                6B0D BEQ loc_6B42
        lda  pl_body_code+1                  ; 7B01 AD 09 31             6B0F LDX pl_body_code
        sec                                  ; 7B04 38
        sbc  #80                             ; 7B05 E9 50
        sta  rRX                             ; 7B07 85 01
        lda  pl_body_code                    ; 7B09 AD 08 31
        sbc  #0                              ; 7B0C E9 00
        sta  rRX+1                           ; 7B0E 85 02
        lda  pl_x                            ; 7B10 AD 04 31             6B12 LDA pl_x
        ldx  pl_y                            ; 7B13 AE 06 31             6B15 LDB pl_y
        stx  rB                              ; 7B16 86 00
        stz  pl_body_on                      ; 7B18 9C 00 31             6B18 CLR pl_body_on
        sta  spr33C0_x                       ; 7B1B 8D C4 33             6B1B STA spr33C0_x
        ldx  rB                              ; 7B1E A6 00                6B1E STB spr33C0_y
        stx  spr33C0_y                       ; 7B20 8E C6 33
        tax                                  ; 7B23 AA                   6B21 STX spr33C0_code
        clc                                  ; 7B24 18
        lda  rRX                             ; 7B25 A5 01
        adc  #80                             ; 7B27 69 50
        sta  spr33C0_code+1                  ; 7B29 8D C9 33
        lda  rRX+1                           ; 7B2C A5 02
        adc  #0                              ; 7B2E 69 00
        sta  spr33C0_code                    ; 7B30 8D C8 33
        sax                                  ; 7B33 22
        sta  popup_score_sprite              ; 7B34 8D C0 33             6B24 STA popup_score_sprite
        lda  pl_upper_code+1                 ; 7B37 AD 29 31             6B27 LDX pl_upper_code
        sec                                  ; 7B3A 38
        sbc  #80                             ; 7B3B E9 50
        sta  rRX                             ; 7B3D 85 01
        lda  pl_upper_code                   ; 7B3F AD 28 31
        sbc  #0                              ; 7B42 E9 00
        sta  rRX+1                           ; 7B44 85 02
        lda  pl_upper_x                      ; 7B46 AD 24 31             6B2A LDA pl_upper_x
        ldx  pl_upper_y                      ; 7B49 AE 26 31             6B2D LDB pl_upper_y
        stx  rB                              ; 7B4C 86 00
        stz  pl_upper_on                     ; 7B4E 9C 20 31             6B30 CLR pl_upper_on
        sta  spr33E0_x                       ; 7B51 8D E4 33             6B33 STA spr33E0_x
        ldx  rB                              ; 7B54 A6 00                6B36 STB spr33E0_y
        stx  spr33E0_y                       ; 7B56 8E E6 33
        tax                                  ; 7B59 AA                   6B39 STX spr33E0_code
        clc                                  ; 7B5A 18
        lda  rRX                             ; 7B5B A5 01
        adc  #80                             ; 7B5D 69 50
        sta  spr33E0_code+1                  ; 7B5F 8D E9 33
        lda  rRX+1                           ; 7B62 A5 02
        adc  #0                              ; 7B64 69 00
        sta  spr33E0_code                    ; 7B66 8D E8 33
        sax                                  ; 7B69 22
        sta  popup_fx_sprite                 ; 7B6A 8D E0 33             6B3C STA popup_fx_sprite
        stz  death_anim_on                   ; 7B6D 9C DA 33             6B3F CLR death_anim_on
loc_7B70:
        ldx  #<(spr33C0_ix-80)               ; 7B70 A2 80                6B42 LDX #spr33C0_ix   ; copy position to the second half (16 pixels on)
        stx  rRX                             ; 7B72 86 01
        ldx  #>(spr33C0_ix-80)               ; 7B74 A2 33
        stx  rRX+1                           ; 7B76 86 02
        ldy  #68                             ; 7B78 A0 44                6B45 LDA <<-$0C,X
        lda  (rRX),y                         ; 7B7A B1 01
        clc                                  ; 7B7C 18                   6B47 ADDA #$10
        adc  #$10                            ; 7B7D 69 10
        sta  spr33E0_x                       ; 7B7F 8D E4 33             6B49 STA spr33E0_x
        ldy  #70                             ; 7B82 A0 46                6B4C LDA <<-$0A,X
        lda  (rRX),y                         ; 7B84 B1 01
        sta  spr33E0_y                       ; 7B86 8D E6 33             6B4E STA spr33E0_y
        ldy  #90                             ; 7B89 A0 5A                6B51 LDA <<$0A,X
        lda  (rRX),y                         ; 7B8B B1 01
        bne  loc_7BD1                        ; 7B8D D0 42                6B53 BNE loc_6B7D
        lda  #$01                            ; 7B8F A9 01                6B55 LDA #$01
        ldx  #<(cram_39C3)                   ; 7B91 A2 C3                6B57 STA cram_39C3   ; first frame only from here
        stx  rP                              ; 7B93 86 07
        ldx  #>(cram_39C3)                   ; 7B95 A2 39
        stx  rP+1                            ; 7B97 86 08
        cly                                  ; 7B99 C2
        jsr  vputP                           ; 7B9A 20 8F E5
        lda  #$B0                            ; 7B9D A9 B0                6B5A LDA #$B0
        ldy  #89                             ; 7B9F A0 59                6B5C STA <<9,X
        sta  (rRX),y                         ; 7BA1 91 01
        ldy  #90                             ; 7BA3 A0 5A                6B5E STA <<$0A,X
        sta  (rRX),y                         ; 7BA5 91 01
        lda  hurry_active                    ; 7BA7 AD 68 30             6B60 LDA hurry_active
        bne  loc_7BAC                        ; 7BAA D0 00                6B63 BNE loc_6B65
loc_7BAC:
        ldx  #<(player_anim_tbl-80)          ; 7BAC A2 79                6B65 LDU #player_anim_tbl
        stx  rRU                             ; 7BAE 86 05
        ldx  #>(player_anim_tbl-80)          ; 7BB0 A2 CF
        stx  rRU+1                           ; 7BB2 86 06
        ldx  #$07                            ; 7BB4 A2 07                6B68 LDB #$07
        stx  rB                              ; 7BB6 86 00
        ldy  #73                             ; 7BB8 A0 49                6B6A LDA <<-7,X
        lda  (rRX),y                         ; 7BBA B1 01
        and  #$FC                            ; 7BBC 29 FC                6B6C ANDA #$FC
        ldy  #73                             ; 7BBE A0 49                6B6E STA <<-7,X
        sta  (rRX),y                         ; 7BC0 91 01
        jsr  start_anim_2sprite              ; 7BC2 20 E9 FA             6B70 JSR start_anim_2sprite
        lda  flyby_state                     ; 7BC5 AD 9B 2A             6B73 LDA <flyby_state
        cmp  #$01                            ; 7BC8 C9 01                6B75 CMPA #$01
        bne  loc_7BD1                        ; 7BCA D0 05                6B77 BNE loc_6B7D
        lda  #$02                            ; 7BCC A9 02                6B79 LDA #$02
        sta  flyby_state                     ; 7BCE 8D 9B 2A             6B7B STA <flyby_state
loc_7BD1:
        lda  stage_x2                        ; 7BD1 AD B9 2A             6B7D LDA <stage_x2
        cmp  #$04                            ; 7BD4 C9 04                6B7F CMPA #$04
        bne  loc_7BD8                        ; 7BD6 D0 00                6B81 BNE loc_6B83
loc_7BD8:
        ldx  #<(vram_3D83-80)                ; 7BD8 A2 33                6B83 LDY #vram_3D83
        stx  rRY                             ; 7BDA 86 03
        ldx  #>(vram_3D83-80)                ; 7BDC A2 3D
        stx  rRY+1                           ; 7BDE 86 04
        ldx  #$01                            ; 7BE0 A2 01                6B87 LDB #$01
        stx  rB                              ; 7BE2 86 00
        lda  frame_count_lo                  ; 7BE4 AD 20 2A             6B89 LDA <frame_count_lo
        and  #$08                            ; 7BE7 29 08                6B8B ANDA #$08
        beq  loc_7BED                        ; 7BE9 F0 02                6B8D BEQ loc_6B90
        stz  rB                              ; 7BEB 64 00                6B8F CLRB
loc_7BED:
        ldy  #80                             ; 7BED A0 50                6B90 STB >-$400,Y   ; blink two colour cells of the HUD column
        tax                                  ; 7BEF AA
        lda  rB                              ; 7BF0 A5 00
        phx                                  ; 7BF2 DA
        jsr  vput4Y                          ; 7BF3 20 3A E5
        plx                                  ; 7BF6 FA
        sax                                  ; 7BF7 22
        ldy  #112                            ; 7BF8 A0 70                6B94 STB >-$3E0,Y
        tax                                  ; 7BFA AA
        lda  rB                              ; 7BFB A5 00
        phx                                  ; 7BFD DA
        jsr  vput4Y                          ; 7BFE 20 3A E5
        plx                                  ; 7C01 FA
        sax                                  ; 7C02 22
        jsr  step_anim_2sprite               ; 7C03 20 0C FB             6B98 JSR step_anim_2sprite
        ldy  #89                             ; 7C06 A0 59                6B9B DEC <<9,X
        tax                                  ; 7C08 AA
        lda  (rRX),y                         ; 7C09 B1 01
        dec  a                               ; 7C0B 3A
        sta  (rRX),y                         ; 7C0C 91 01
        sax                                  ; 7C0E 22
        bne  loc_7C42                        ; 7C0F D0 31                6B9D BNE loc_6BAD
        ldy  #90                             ; 7C11 A0 5A                6B9F CLR <<$0A,X
        tax                                  ; 7C13 AA
        cla                                  ; 7C14 62
        sta  (rRX),y                         ; 7C15 91 01
        sax                                  ; 7C17 22
        ldy  #82                             ; 7C18 A0 52                6BA1 CLR <<2,X
        tax                                  ; 7C1A AA
        cla                                  ; 7C1B 62
        sta  (rRX),y                         ; 7C1C 91 01
        sax                                  ; 7C1E 22
        ldy  #83                             ; 7C1F A0 53                6BA3 CLR <<3,X
        tax                                  ; 7C21 AA
        cla                                  ; 7C22 62
        sta  (rRX),y                         ; 7C23 91 01
        sax                                  ; 7C25 22
        ldy  #89                             ; 7C26 A0 59                6BA5 CLR <<9,X
        tax                                  ; 7C28 AA
        cla                                  ; 7C29 62
        sta  (rRX),y                         ; 7C2A 91 01
        sax                                  ; 7C2C 22
        ldy  #84                             ; 7C2D A0 54                6BA7 CLR <<4,X
        tax                                  ; 7C2F AA
        cla                                  ; 7C30 62
        sta  (rRX),y                         ; 7C31 91 01
        sax                                  ; 7C33 22
        ldy  #85                             ; 7C34 A0 55                6BA9 CLR <<5,X
        tax                                  ; 7C36 AA
        cla                                  ; 7C37 62
        sta  (rRX),y                         ; 7C38 91 01
        sax                                  ; 7C3A 22
        ldy  #88                             ; 7C3B A0 58                6BAB CLR <<8,X
        tax                                  ; 7C3D AA
        cla                                  ; 7C3E 62
        sta  (rRX),y                         ; 7C3F 91 01
        sax                                  ; 7C41 22
loc_7C42:
        rts                                  ; 7C42 60                   6BAD RTS
death_lose_life:
        lda  #$30                            ; 7C43 A9 30                6BAE LDA #$30
        sta  state_timer                     ; 7C45 8D 06 2A             6BB0 STA <state_timer
        dec  lives                           ; 7C48 CE 78 2A             6BB2 DEC <lives   ; lose one life
        bne  loc_7C85                        ; 7C4B D0 38                6BB4 BNE loc_6BDA
        stz  intro_done                      ; 7C4D 9C 99 2A             6BB6 CLR <intro_done
        lda  #$FE                            ; 7C50 A9 FE                6BB8 LDA #$FE
        sta  state_timer                     ; 7C52 8D 06 2A             6BBA STA <state_timer
        jsr  snd_music_04                    ; 7C55 20 BE F9             6BBC JSR snd_music_04
        ldx  #<(msg_game_over_life-80)       ; 7C58 A2 C0                6BBF LDU #msg_game_over_life   ; none left: "GAME OVER"
        stx  rRU                             ; 7C5A 86 05
        ldx  #>(msg_game_over_life-80)       ; 7C5C A2 CB
        stx  rRU+1                           ; 7C5E 86 06
        jsr  scrolled_addr_row60             ; 7C60 20 89 7C             6BC2 BSR scrolled_addr_row60
        lda  #$00                            ; 7C63 A9 00                6BC4 LDA #$00
        jsr  print_string_body               ; 7C65 20 58 B3             6BC6 JSR print_string_body
        ldx  #<(msg_player_one_life-80)      ; 7C68 A2 A8                6BC9 LDU #msg_player_one_life   ; followed by "PLAYER ONE" or "PLAYER TWO"
        stx  rRU                             ; 7C6A 86 05
        ldx  #>(msg_player_one_life-80)      ; 7C6C A2 CB
        stx  rRU+1                           ; 7C6E 86 06
        ldx  cur_player                      ; 7C70 AE 1C 2A             6BCC TST <cur_player
        beq  loc_7C7D                        ; 7C73 F0 08                6BCE BEQ loc_6BD3
        ldx  #<(msg_player_two_life-80)      ; 7C75 A2 B4                6BD0 LDU #msg_player_two_life
        stx  rRU                             ; 7C77 86 05
        ldx  #>(msg_player_two_life-80)      ; 7C79 A2 CB
        stx  rRU+1                           ; 7C7B 86 06
loc_7C7D:
        jsr  scrolled_addr_row60             ; 7C7D 20 89 7C             6BD3 BSR scrolled_addr_row60
        lda  #$00                            ; 7C80 A9 00                6BD5 LDA #$00
        jsr  print_string_body               ; 7C82 20 58 B3             6BD7 JSR print_string_body
loc_7C85:
        inc  sub_phase                       ; 7C85 EE 0B 2A             6BDA INC <sub_phase
        rts                                  ; 7C88 60                   6BDC RTS

; ---- scrolled_text_addr with base $3F60
scrolled_addr_row60:
        ldx  #<(vram_3F60-80)                ; 7C89 A2 10                6BDD LDX #vram_3F60
        stx  rRX                             ; 7C8B 86 01
        ldx  #>(vram_3F60-80)                ; 7C8D A2 3F
        stx  rRX+1                           ; 7C8F 86 02

; ---- X = video address: compensate for view_pos, add the offset byte at U (first byte of the record)
scrolled_text_addr:
        lda  camera_x_lo                     ; 7C91 AD D1 2A             6BE0 LDA <camera_x_lo
        lsr  a                               ; 7C94 4A                   6BE2 LSRA
        lsr  a                               ; 7C95 4A                   6BE3 LSRA
        lsr  a                               ; 7C96 4A                   6BE4 LSRA
        ldx  #$20                            ; 7C97 A2 20                6BE5 LDB #$20
        stx  rB                              ; 7C99 86 00
        jsr  mul8                            ; 7C9B 20 D4 E5             6BE7 MUL
        eor  #$FF                            ; 7C9E 49 FF                6BE8 COMA
        tax                                  ; 7CA0 AA                   6BE9 COMB
        lda  rB                              ; 7CA1 A5 00
        eor  #$FF                            ; 7CA3 49 FF
        sta  rB                              ; 7CA5 85 00
        sax                                  ; 7CA7 22
        tax                                  ; 7CA8 AA                   6BEA ADDD #$0001
        clc                                  ; 7CA9 18
        lda  rB                              ; 7CAA A5 00
        adc  #<($0001)                       ; 7CAC 69 01
        sta  rB                              ; 7CAE 85 00
        txa                                  ; 7CB0 8A
        adc  #>($0001)                       ; 7CB1 69 00
        tax                                  ; 7CB3 AA                   6BED LEAX D,X
        clc                                  ; 7CB4 18
        lda  rB                              ; 7CB5 A5 00
        adc  rRX                             ; 7CB7 65 01
        sta  rRX                             ; 7CB9 85 01
        txa                                  ; 7CBB 8A
        adc  rRX+1                           ; 7CBC 65 02
        sta  rRX+1                           ; 7CBE 85 02
        ldx  rRX+1                           ; 7CC0 A6 02                6BEF CMPX #$3C00
        cpx  #>($3C00-80)                    ; 7CC2 E0 3B
        bne  loc_7CCA                        ; 7CC4 D0 04
        ldx  rRX                             ; 7CC6 A6 01
        cpx  #<($3C00-80)                    ; 7CC8 E0 B0
loc_7CCA:
        bcs  loc_7CDB                        ; 7CCA B0 0F                6BF2 BCC loc_6BF8
        tax                                  ; 7CCC AA                   6BF4 LEAX >$400,X
        clc                                  ; 7CCD 18
        lda  rRX                             ; 7CCE A5 01
        adc  #<(1024)                        ; 7CD0 69 00
        sta  rRX                             ; 7CD2 85 01
        lda  rRX+1                           ; 7CD4 A5 02
        adc  #>(1024)                        ; 7CD6 69 04
        sta  rRX+1                           ; 7CD8 85 02
        txa                                  ; 7CDA 8A
loc_7CDB:
        ldy  #80                             ; 7CDB A0 50                6BF8 LDB ,U+
        lda  (rRU),y                         ; 7CDD B1 05
        sta  rB                              ; 7CDF 85 00
        inc  rRU                             ; 7CE1 E6 05
        bne  loc_7CE7                        ; 7CE3 D0 02
        inc  rRU+1                           ; 7CE5 E6 06
loc_7CE7:
        tax                                  ; 7CE7 AA                   6BFA ABX
        clc                                  ; 7CE8 18
        lda  rRX                             ; 7CE9 A5 01
        adc  rB                              ; 7CEB 65 00
        sta  rRX                             ; 7CED 85 01
        bcc  loc_7CF3                        ; 7CEF 90 02
        inc  rRX+1                           ; 7CF1 E6 02
loc_7CF3:
        txa                                  ; 7CF3 8A
        rts                                  ; 7CF4 60                   6BFB RTS
death_wait_end:
        dec  state_timer                     ; 7CF5 CE 06 2A             6BFC DEC <state_timer
        bne  loc_7D09                        ; 7CF8 D0 0F                6BFE BNE loc_6C0B
        jsr  snd_stop_all                    ; 7CFA 20 95 F8             6C00 JSR snd_stop_all
        jsr  clear_work_ram                  ; 7CFD 20 0A 7D             6C03 BSR clear_work_ram
        inc  sub_state                       ; 7D00 EE 08 2A             6C05 INC <sub_state
        stz  sub_phase                       ; 7D03 9C 0B 2A             6C07 CLR <sub_phase
        stz  sub_step                        ; 7D06 9C 0E 2A             6C09 CLR <sub_step
loc_7D09:
        rts                                  ; 7D09 60                   6C0B RTS

; ---- Zero $3030-$33FF (game work variables and objects)
clear_work_ram:
        ldx  #<(work_vars-80)                ; 7D0A A2 E0                6C0C LDX #work_vars
        stx  rRX                             ; 7D0C 86 01
        ldx  #>(work_vars-80)                ; 7D0E A2 2F
        stx  rRX+1                           ; 7D10 86 02
        ldx  #<($0000-80)                    ; 7D12 A2 B0                6C0F LDU #$0000
        stx  rRU                             ; 7D14 86 05
        ldx  #>($0000-80)                    ; 7D16 A2 FF
        stx  rRU+1                           ; 7D18 86 06
loc_7D1A:
        ldy  #81                             ; 7D1A A0 51                6C12 STU ,X++
        tax                                  ; 7D1C AA
        clc                                  ; 7D1D 18
        lda  rRU                             ; 7D1E A5 05
        adc  #80                             ; 7D20 69 50
        sta  (rRX),y                         ; 7D22 91 01
        dey                                  ; 7D24 88
        lda  rRU+1                           ; 7D25 A5 06
        adc  #0                              ; 7D27 69 00
        sta  (rRX),y                         ; 7D29 91 01
        sax                                  ; 7D2B 22
        tax                                  ; 7D2C AA
        clc                                  ; 7D2D 18
        lda  rRX                             ; 7D2E A5 01
        adc  #2                              ; 7D30 69 02
        sta  rRX                             ; 7D32 85 01
        bcc  loc_7D38                        ; 7D34 90 02
        inc  rRX+1                           ; 7D36 E6 02
loc_7D38:
        txa                                  ; 7D38 8A
        ldx  rRX+1                           ; 7D39 A6 02                6C14 CMPX #$3400
        cpx  #>($3400-80)                    ; 7D3B E0 33
        bne  loc_7D43                        ; 7D3D D0 04
        ldx  rRX                             ; 7D3F A6 01
        cpx  #<($3400-80)                    ; 7D41 E0 B0
loc_7D43:
        bcc  loc_7D1A                        ; 7D43 90 D5                6C17 BCS loc_6C12
        rts                                  ; 7D45 60                   6C19 RTS

; ---- sub_state 7: high-score entry and hand-over, stepped by sub_phase
game_after_death:
        lda  sub_phase                       ; 7D46 AD 0B 2A             6C1A LDA <sub_phase
        asl  a                               ; 7D49 0A                   6C1C LSLA
        ldx  #<(game_over_tbl-80)            ; 7D4A A2 F1                6C1D LDY #game_over_tbl
        stx  rRY                             ; 7D4C 86 03
        ldx  #>(game_over_tbl-80)            ; 7D4E A2 CB
        stx  rRY+1                           ; 7D50 86 04
        clc                                  ; 7D52 18                   6C21 JMP [A,Y]
        adc  #80                             ; 7D53 69 50
        tay                                  ; 7D55 A8
        lda  (rRY),y                         ; 7D56 B1 03
        sta  rJ+1                            ; 7D58 85 0C
        iny                                  ; 7D5A C8
        lda  (rRY),y                         ; 7D5B B1 03
        sta  rJ                              ; 7D5D 85 0B
        jmp  (rJ+$2000)                      ; 7D5F 6C 0B 20
gameover_check_lives:
        ldx  lives                           ; 7D62 AE 78 2A             6C23 TST <lives
        beq  loc_7D6A                        ; 7D65 F0 03                6C25 LBNE next_turn_or_end   ; lives left: go straight to the next turn
        jmp  next_turn_or_end                ; 7D67 4C FC 80
loc_7D6A:
        ldx  two_player_game                 ; 7D6A AE 1D 2A             6C29 TST <two_player_game
        beq  loc_7D81                        ; 7D6D F0 12                6C2B BEQ loc_6C3A
        stz  rB                              ; 7D6F 64 00                6C2D LDD #$0100
        lda  #>($0100)                       ; 7D71 A9 01
        ldx  cur_player                      ; 7D73 AE 1C 2A             6C30 TST <cur_player
        beq  loc_7D7E                        ; 7D76 F0 06                6C32 BEQ loc_6C37
        ldx  #<($0101)                       ; 7D78 A2 01                6C34 LDD #$0101
        stx  rB                              ; 7D7A 86 00
        lda  #>($0101)                       ; 7D7C A9 01
loc_7D7E:
        jsr  post_task                       ; 7D7E 20 37 FA             6C37 JSR post_task
loc_7D81:
        inc  sub_phase                       ; 7D81 EE 0B 2A             6C3A INC <sub_phase
        stz  sub_step                        ; 7D84 9C 0E 2A             6C3C CLR <sub_step
        rts                                  ; 7D87 60                   6C3E RTS
gameover_clear_screen:
        ldx  #<(enemy1_upper-80)             ; 7D88 A2 B0                6C3F LDU #enemy1_upper
        stx  rRU                             ; 7D8A 86 05
        ldx  #>(enemy1_upper-80)             ; 7D8C A2 31
        stx  rRU+1                           ; 7D8E 86 06
        ldx  #<($000B)                       ; 7D90 A2 0B                6C42 LDD #$000B
        stx  rB                              ; 7D92 86 00
        lda  #>($000B)                       ; 7D94 A9 00
loc_7D96:
        ldy  #80                             ; 7D96 A0 50                6C45 STA ,U+
        sta  (rRU),y                         ; 7D98 91 05
        inc  rRU                             ; 7D9A E6 05
        bne  loc_7DA0                        ; 7D9C D0 02
        inc  rRU+1                           ; 7D9E E6 06
loc_7DA0:
        dec  rB                              ; 7DA0 C6 00                6C47 DECB
        bne  loc_7D96                        ; 7DA2 D0 F2                6C48 BNE loc_6C45
        inc  screen_busy                     ; 7DA4 EE 6A 2A             6C4A INC <screen_busy
        inc  sub_phase                       ; 7DA7 EE 0B 2A             6C4C INC <sub_phase
        stz  rB                              ; 7DAA 64 00                6C4E LDD #$0000
        lda  #>($0000)                       ; 7DAC A9 00
        jmp  post_task                       ; 7DAE 4C 37 FA             6C51 JMP post_task

; ---- Insert the score in the 8-entry ranking if it qualifies, else skip name entry
check_high_score:
        ldx  screen_busy                     ; 7DB1 AE 6A 2A             6C54 TST <screen_busy
        beq  loc_7DB9                        ; 7DB4 F0 03                6C56 BNE loc_6CD3
        jmp  loc_7F32                        ; 7DB6 4C 32 7F
loc_7DB9:
        lda  #$05                            ; 7DB9 A9 05                6C58 LDA #$05
        sta  pal_bank                        ; 7DBB 85 27                6C5A STA IO_PALBANK
        ldx  #<($07A0)                       ; 7DBD A2 A0                6C5D LDD #$07A0
        stx  rB                              ; 7DBF 86 00
        lda  #>($07A0)                       ; 7DC1 A9 07
        sta  enemy1_upper_state              ; 7DC3 8D 01 32             6C60 STD enemy1_upper_state
        ldx  rB                              ; 7DC6 A6 00
        stx  enemy1_upper_state+1            ; 7DC8 8E 02 32
        stz  initial_index                   ; 7DCB 9C 07 32             6C63 CLR initial_index
        lda  #$08                            ; 7DCE A9 08                6C66 LDA #$08
        sta  enemy1_upper                    ; 7DD0 8D 00 32             6C68 STA enemy1_upper
        sta  rank_slots_left                 ; 7DD3 8D 05 32             6C6B STA rank_slots_left
        ldx  #<(ranking_first_score-80)      ; 7DD6 A2 B4                6C6E LDU #ranking_first_score
        stx  rRU                             ; 7DD8 86 05
        ldx  #>(ranking_first_score-80)      ; 7DDA A2 2A
        stx  rRU+1                           ; 7DDC 86 06
        ldx  #<(score-80)                    ; 7DDE A2 31                6C71 LDX #score
        stx  rRX                             ; 7DE0 86 01
        ldx  #>(score-80)                    ; 7DE2 A2 2A
        stx  rRX+1                           ; 7DE4 86 02
loc_7DE6:
        ldy  #81                             ; 7DE6 A0 51                6C74 LDD ,X   ; compare with the score field of each entry, best first
        lda  (rRX),y                         ; 7DE8 B1 01
        sta  rB                              ; 7DEA 85 00
        dey                                  ; 7DEC 88
        lda  (rRX),y                         ; 7DED B1 01
        ldy  #81                             ; 7DEF A0 51                6C76 SUBD ,U
        tax                                  ; 7DF1 AA
        sec                                  ; 7DF2 38
        lda  rB                              ; 7DF3 A5 00
        sbc  (rRU),y                         ; 7DF5 F1 05
        sta  rB                              ; 7DF7 85 00
        txa                                  ; 7DF9 8A
        dey                                  ; 7DFA 88
        sbc  (rRU),y                         ; 7DFB F1 05
        tax                                  ; 7DFD AA
        ora  rB                              ; 7DFE 05 00
        sax                                  ; 7E00 22
        bcc  loc_7E1E                        ; 7E01 90 1B                6C78 BCS loc_6C82
        beq  loc_7E07                        ; 7E03 F0 02                6C7A BHI loc_6C91
        bcs  loc_7E3C                        ; 7E05 B0 35
loc_7E07:
        ldy  #83                             ; 7E07 A0 53                6C7C LDD <<2,X
        lda  (rRX),y                         ; 7E09 B1 01
        sta  rB                              ; 7E0B 85 00
        dey                                  ; 7E0D 88
        lda  (rRX),y                         ; 7E0E B1 01
        ldy  #83                             ; 7E10 A0 53                6C7E SUBD <<2,U
        tax                                  ; 7E12 AA
        sec                                  ; 7E13 38
        lda  rB                              ; 7E14 A5 00
        sbc  (rRU),y                         ; 7E16 F1 05
        txa                                  ; 7E18 8A
        dey                                  ; 7E19 88
        sbc  (rRU),y                         ; 7E1A F1 05
        bcs  loc_7E3C                        ; 7E1C B0 1E                6C80 BCC loc_6C91
loc_7E1E:
        tax                                  ; 7E1E AA                   6C82 LEAU <<8,U
        clc                                  ; 7E1F 18
        lda  rRU                             ; 7E20 A5 05
        adc  #8                              ; 7E22 69 08
        sta  rRU                             ; 7E24 85 05
        bcc  loc_7E2A                        ; 7E26 90 02
        inc  rRU+1                           ; 7E28 E6 06
loc_7E2A:
        txa                                  ; 7E2A 8A
        dec  rank_slots_left                 ; 7E2B CE 05 32             6C84 DEC rank_slots_left
        bne  loc_7DE6                        ; 7E2E D0 B6                6C87 BNE loc_6C74
        inc  sub_phase                       ; 7E30 EE 0B 2A             6C89 INC <sub_phase   ; not ranked: skip to the next-turn phase
        inc  sub_phase                       ; 7E33 EE 0B 2A             6C8B INC <sub_phase
        inc  sub_phase                       ; 7E36 EE 0B 2A             6C8D INC <sub_phase
        jmp  loc_7F32                        ; 7E39 4C 32 7F             6C8F BRA loc_6CD3
loc_7E3C:
        tax                                  ; 7E3C AA                   6C91 LEAU <<-4,U
        sec                                  ; 7E3D 38
        lda  rRU                             ; 7E3E A5 05
        sbc  #4                              ; 7E40 E9 04
        sta  rRU                             ; 7E42 85 05
        bcs  loc_7E48                        ; 7E44 B0 02
        dec  rRU+1                           ; 7E46 C6 06
loc_7E48:
        txa                                  ; 7E48 8A
        clc                                  ; 7E49 18                   6C93 STU initials_ptr
        lda  rRU                             ; 7E4A A5 05
        adc  #80                             ; 7E4C 69 50
        sta  initials_ptr+1                  ; 7E4E 8D 04 32
        lda  rRU+1                           ; 7E51 A5 06
        adc  #0                              ; 7E53 69 00
        sta  initials_ptr                    ; 7E55 8D 03 32
        ldx  rRU+1                           ; 7E58 A6 06                6C96 CMPU #$2B38
        cpx  #>($2B38-80)                    ; 7E5A E0 2A
        bne  loc_7E62                        ; 7E5C D0 04
        ldx  rRU                             ; 7E5E A6 05
        cpx  #<($2B38-80)                    ; 7E60 E0 E8
loc_7E62:
        beq  loc_7E9B                        ; 7E62 F0 37                6C9A BEQ loc_6CAA
        ldx  #<(ranking_table_last-80)       ; 7E64 A2 E8                6C9C LDY #ranking_table_last
        stx  rRY                             ; 7E66 86 03
        ldx  #>(ranking_table_last-80)       ; 7E68 A2 2A
        stx  rRY+1                           ; 7E6A 86 04
loc_7E6C:
        ldx  rRY                             ; 7E6C A6 03                6CA0 LDA ,-Y   ; move lower entries down by one
        bne  loc_7E72                        ; 7E6E D0 02
        dec  rRY+1                           ; 7E70 C6 04
loc_7E72:
        dec  rRY                             ; 7E72 C6 03
        ldy  #80                             ; 7E74 A0 50
        lda  (rRY),y                         ; 7E76 B1 03
        ldy  #88                             ; 7E78 A0 58                6CA2 STA <<8,Y
        sta  (rRY),y                         ; 7E7A 91 03
        pha                                  ; 7E7C 48                   6CA4 CMPY initials_ptr
        clc                                  ; 7E7D 18
        lda  rRY                             ; 7E7E A5 03
        adc  #80                             ; 7E80 69 50
        sta  rT                              ; 7E82 85 09
        lda  rRY+1                           ; 7E84 A5 04
        adc  #0                              ; 7E86 69 00
        cmp  initials_ptr                    ; 7E88 CD 03 32
        bne  loc_7E92                        ; 7E8B D0 05
        lda  rT                              ; 7E8D A5 09
        cmp  initials_ptr+1                  ; 7E8F CD 04 32
loc_7E92:
        php                                  ; 7E92 08
        plx                                  ; 7E93 FA
        pla                                  ; 7E94 68
        phx                                  ; 7E95 DA
        plp                                  ; 7E96 28
        beq  loc_7E9B                        ; 7E97 F0 02                6CA8 BHI loc_6CA0
        bcs  loc_7E6C                        ; 7E99 B0 D1
loc_7E9B:
        ldx  #<($1111)                       ; 7E9B A2 11                6CAA LDD #$1111   ; default initials "AAA" ($11 = 'A'), then stage number and score
        stx  rB                              ; 7E9D 86 00
        lda  #>($1111)                       ; 7E9F A9 11
        ldy  #80                             ; 7EA1 A0 50                6CAD STD ,U++
        sta  (rRU),y                         ; 7EA3 91 05
        iny                                  ; 7EA5 C8
        tax                                  ; 7EA6 AA
        lda  rB                              ; 7EA7 A5 00
        sta  (rRU),y                         ; 7EA9 91 05
        sax                                  ; 7EAB 22
        tax                                  ; 7EAC AA
        clc                                  ; 7EAD 18
        lda  rRU                             ; 7EAE A5 05
        adc  #2                              ; 7EB0 69 02
        sta  rRU                             ; 7EB2 85 05
        bcc  loc_7EB8                        ; 7EB4 90 02
        inc  rRU+1                           ; 7EB6 E6 06
loc_7EB8:
        txa                                  ; 7EB8 8A
        ldy  #80                             ; 7EB9 A0 50                6CAF STA ,U+
        sta  (rRU),y                         ; 7EBB 91 05
        inc  rRU                             ; 7EBD E6 05
        bne  loc_7EC3                        ; 7EBF D0 02
        inc  rRU+1                           ; 7EC1 E6 06
loc_7EC3:
        ldx  loop_count                      ; 7EC3 AE 7A 2A             6CB1 LDB <loop_count
        stx  rB                              ; 7EC6 86 00
        lda  #$05                            ; 7EC8 A9 05                6CB3 LDA #$05
        jsr  mul8                            ; 7ECA 20 D4 E5             6CB5 MUL
        lda  rB                              ; 7ECD A5 00                6CB6 ADDB <stage_in_loop
        clc                                  ; 7ECF 18
        adc  stage_in_loop                   ; 7ED0 6D 79 2A
        sta  rB                              ; 7ED3 85 00
        ldy  #80                             ; 7ED5 A0 50                6CB8 STB ,U+
        lda  rB                              ; 7ED7 A5 00
        sta  (rRU),y                         ; 7ED9 91 05
        inc  rRU                             ; 7EDB E6 05
        bne  loc_7EE1                        ; 7EDD D0 02
        inc  rRU+1                           ; 7EDF E6 06
loc_7EE1:
        ldy  #81                             ; 7EE1 A0 51                6CBA LDD ,X++
        lda  (rRX),y                         ; 7EE3 B1 01
        sta  rB                              ; 7EE5 85 00
        dey                                  ; 7EE7 88
        lda  (rRX),y                         ; 7EE8 B1 01
        tax                                  ; 7EEA AA
        clc                                  ; 7EEB 18
        lda  rRX                             ; 7EEC A5 01
        adc  #2                              ; 7EEE 69 02
        sta  rRX                             ; 7EF0 85 01
        bcc  loc_7EF6                        ; 7EF2 90 02
        inc  rRX+1                           ; 7EF4 E6 02
loc_7EF6:
        txa                                  ; 7EF6 8A
        ldy  #80                             ; 7EF7 A0 50                6CBC STD ,U++
        sta  (rRU),y                         ; 7EF9 91 05
        iny                                  ; 7EFB C8
        lda  rB                              ; 7EFC A5 00
        sta  (rRU),y                         ; 7EFE 91 05
        tax                                  ; 7F00 AA
        clc                                  ; 7F01 18
        lda  rRU                             ; 7F02 A5 05
        adc  #2                              ; 7F04 69 02
        sta  rRU                             ; 7F06 85 05
        bcc  loc_7F0C                        ; 7F08 90 02
        inc  rRU+1                           ; 7F0A E6 06
loc_7F0C:
        txa                                  ; 7F0C 8A
        ldy  #81                             ; 7F0D A0 51                6CBE LDD ,X
        lda  (rRX),y                         ; 7F0F B1 01
        sta  rB                              ; 7F11 85 00
        dey                                  ; 7F13 88
        lda  (rRX),y                         ; 7F14 B1 01
        ldy  #80                             ; 7F16 A0 50                6CC0 STD ,U
        sta  (rRU),y                         ; 7F18 91 05
        iny                                  ; 7F1A C8
        lda  rB                              ; 7F1B A5 00
        sta  (rRU),y                         ; 7F1D 91 05
        jsr  snd_music_0d                    ; 7F1F 20 B3 F9             6CC2 JSR snd_music_0d
        inc  sub_phase                       ; 7F22 EE 0B 2A             6CC5 INC <sub_phase
        stz  entry_frames                    ; 7F25 9C 09 32             6CC7 CLR entry_frames
        stz  entry_seconds                   ; 7F28 9C 0A 32             6CCA CLR entry_seconds
        stz  rB                              ; 7F2B 64 00                6CCD LDD #$0D00   ; task 13: show ranking
        lda  #>($0D00)                       ; 7F2D A9 0D
        jmp  post_task                       ; 7F2F 4C 37 FA             6CD0 JMP post_task
loc_7F32:
        rts                                  ; 7F32 60                   6CD3 RTS

; ---- Name entry: left / right change the letter, button 1 confirms; 30 second limit, start skips
enter_initials:
        inc  entry_frames                    ; 7F33 EE 09 32             6CD4 INC entry_frames
        lda  entry_frames                    ; 7F36 AD 09 32             6CD7 LDA entry_frames
        cmp  #$01                            ; 7F39 C9 01                6CDA CMPA #$01
        bne  loc_7F45                        ; 7F3B D0 08                6CDC BNE loc_6CE2
        ldx  rB                              ; 7F3D A6 00                6CDE PSHS B,A   ; push and pull with no net effect on flow
        phx                                  ; 7F3F DA
        pha                                  ; 7F40 48
        pla                                  ; 7F41 68                   6CE0 PULS A,B
        plx                                  ; 7F42 FA
        stx  rB                              ; 7F43 86 00
loc_7F45:
        cmp  #$3C                            ; 7F45 C9 3C                6CE2 CMPA #$3C
        bcc  loc_7F5B                        ; 7F47 90 12                6CE4 BCS loc_6CF8
        stz  entry_frames                    ; 7F49 9C 09 32             6CE6 CLR entry_frames
        inc  entry_seconds                   ; 7F4C EE 0A 32             6CE9 INC entry_seconds
        lda  entry_seconds                   ; 7F4F AD 0A 32             6CEC LDA entry_seconds
        cmp  #$1E                            ; 7F52 C9 1E                6CEF CMPA #$1E   ; 30 seconds
        bcc  loc_7F5B                        ; 7F54 90 05                6CF1 BCS loc_6CF8
        lda  #$02                            ; 7F56 A9 02                6CF3 LDA #$02
        jmp  loc_80BB                        ; 7F58 4C BB 80             6CF5 LBRA loc_6DA7
loc_7F5B:
        jsr  read_player_input               ; 7F5B 20 A0 81             6CF8 JSR read_player_input
        lda  in_system_old                   ; 7F5E AD 33 2A             6CFB LDA <in_system_old
        eor  #$FF                            ; 7F61 49 FF                6CFD COMA
        and  in_system                       ; 7F63 2D 30 2A             6CFE ANDA <in_system
        and  #$18                            ; 7F66 29 18                6D00 ANDA #$18
        beq  loc_7F6D                        ; 7F68 F0 03                6D02 LBNE loc_6DB0
        jmp  loc_80C5                        ; 7F6A 4C C5 80
loc_7F6D:
        lda  rank_slots_left                 ; 7F6D AD 05 32             6D06 LDA rank_slots_left
        dec  a                               ; 7F70 3A                   6D09 DECA
        asl  a                               ; 7F71 0A                   6D0A LSLA
        eor  #$FF                            ; 7F72 49 FF                6D0B NEGA
        inc  a                               ; 7F74 1A
        ldx  #<(vram_3E79-80)                ; 7F75 A2 29                6D0C LDU #vram_3E79   ; cursor cell from rank and letter index
        stx  rRU                             ; 7F77 86 05
        ldx  #>(vram_3E79-80)                ; 7F79 A2 3E
        stx  rRU+1                           ; 7F7B 86 06
        clx                                  ; 7F7D 82                   6D0F LEAU A,U
        ora  #0                              ; 7F7E 09 00
        bpl  loc_7F83                        ; 7F80 10 01
        dex                                  ; 7F82 CA
loc_7F83:
        clc                                  ; 7F83 18
        adc  rRU                             ; 7F84 65 05
        sta  rRU                             ; 7F86 85 05
        txa                                  ; 7F88 8A
        adc  rRU+1                           ; 7F89 65 06
        sta  rRU+1                           ; 7F8B 85 06
        lda  initial_index                   ; 7F8D AD 07 32             6D11 LDA initial_index
        ldx  #$20                            ; 7F90 A2 20                6D14 LDB #$20
        stx  rB                              ; 7F92 86 00
        jsr  mul8                            ; 7F94 20 D4 E5             6D16 MUL
        eor  #$FF                            ; 7F97 49 FF                6D17 COMA
        tax                                  ; 7F99 AA                   6D18 COMB
        lda  rB                              ; 7F9A A5 00
        eor  #$FF                            ; 7F9C 49 FF
        sta  rB                              ; 7F9E 85 00
        sax                                  ; 7FA0 22
        tax                                  ; 7FA1 AA                   6D19 ADDD #$0001
        clc                                  ; 7FA2 18
        lda  rB                              ; 7FA3 A5 00
        adc  #<($0001)                       ; 7FA5 69 01
        sta  rB                              ; 7FA7 85 00
        txa                                  ; 7FA9 8A
        adc  #>($0001)                       ; 7FAA 69 00
        tax                                  ; 7FAC AA                   6D1C LEAU D,U
        clc                                  ; 7FAD 18
        lda  rB                              ; 7FAE A5 00
        adc  rRU                             ; 7FB0 65 05
        sta  rRU                             ; 7FB2 85 05
        txa                                  ; 7FB4 8A
        adc  rRU+1                           ; 7FB5 65 06
        sta  rRU+1                           ; 7FB7 85 06
        lda  initial_repeat_count            ; 7FB9 AD 08 32             6D1E LDA initial_repeat_count
        inc  initial_repeat_count            ; 7FBC EE 08 32             6D21 INC initial_repeat_count
        and  #$0F                            ; 7FBF 29 0F                6D24 ANDA #$0F
        cmp  #$0F                            ; 7FC1 C9 0F                6D26 CMPA #$0F   ; letter repeat every 16 frames
        bne  loc_803C                        ; 7FC3 D0 77                6D28 BNE loc_6D67
        ldy  #80                             ; 7FC5 A0 50                6D2A LDA ,U
        lda  (rRU),y                         ; 7FC7 B1 05
        ldx  ctrl_play                       ; 7FC9 AE 38 2A             6D2C LDB <ctrl_play   ; right: next letter, $2D wraps to $11
        stx  rB                              ; 7FCC 86 00
        tax                                  ; 7FCE AA                   6D2E BITB #$02
        lda  rB                              ; 7FCF A5 00
        and  #$02                            ; 7FD1 29 02
        sax                                  ; 7FD3 22
        bne  loc_7FE0                        ; 7FD4 D0 0A                6D30 BNE loc_6D38
        tax                                  ; 7FD6 AA                   6D32 BITB #$01   ; left: previous letter, $10 wraps to $2C
        lda  rB                              ; 7FD7 A5 00
        and  #$01                            ; 7FD9 29 01
        sax                                  ; 7FDB 22
        bne  loc_7FE9                        ; 7FDC D0 0B                6D34 BNE loc_6D41
        bra  loc_7FF5                        ; 7FDE 80 15                6D36 BRA loc_6D4A
loc_7FE0:
        inc  a                               ; 7FE0 1A                   6D38 INCA
        cmp  #$2D                            ; 7FE1 C9 2D                6D39 CMPA #$2D
        bne  loc_7FF0                        ; 7FE3 D0 0B                6D3B BNE loc_6D48
        lda  #$11                            ; 7FE5 A9 11                6D3D LDA #$11
        bra  loc_7FF0                        ; 7FE7 80 07                6D3F BRA loc_6D48
loc_7FE9:
        dec  a                               ; 7FE9 3A                   6D41 DECA
        cmp  #$10                            ; 7FEA C9 10                6D42 CMPA #$10
        bne  loc_7FF0                        ; 7FEC D0 02                6D44 BNE loc_6D48
        lda  #$2C                            ; 7FEE A9 2C                6D46 LDA #$2C
loc_7FF0:
        ldy  #80                             ; 7FF0 A0 50                6D48 STA ,U
        jsr  vputU                           ; 7FF2 20 18 E5
loc_7FF5:
        tax                                  ; 7FF5 AA                   6D4A LDB >-$400,U   ; blink by toggling a colour bit of the letters not yet entered
        clc                                  ; 7FF6 18
        lda  rRU                             ; 7FF7 A5 05
        adc  #<(-1024+80)                    ; 7FF9 69 50
        sta  rP                              ; 7FFB 85 07
        lda  rRU+1                           ; 7FFD A5 06
        adc  #>(-1024+80)                    ; 7FFF 69 FC
        sta  rP+1                            ; 8001 85 08
        txa                                  ; 8003 8A
        ldy  #0                              ; 8004 A0 00
        lda  (rP),y                          ; 8006 B1 07
        sta  rB                              ; 8008 85 00
        lda  rB                              ; 800A A5 00                6D4E EORB #$02
        eor  #$02                            ; 800C 49 02
        sta  rB                              ; 800E 85 00
        lda  initial_index                   ; 8010 AD 07 32             6D50 LDA initial_index
        cmp  #$01                            ; 8013 C9 01                6D53 CMPA #$01
        beq  loc_8026                        ; 8015 F0 0F                6D55 BEQ loc_6D5F
        cmp  #$02                            ; 8017 C9 02                6D57 CMPA #$02
        beq  loc_8031                        ; 8019 F0 16                6D59 BEQ loc_6D63
        ldy  #16                             ; 801B A0 10                6D5B STB >-$440,U
        tax                                  ; 801D AA
        lda  rB                              ; 801E A5 00
        phx                                  ; 8020 DA
        jsr  vput4U                          ; 8021 20 4B E5
        plx                                  ; 8024 FA
        sax                                  ; 8025 22
loc_8026:
        ldy  #48                             ; 8026 A0 30                6D5F STB >-$420,U
        tax                                  ; 8028 AA
        lda  rB                              ; 8029 A5 00
        phx                                  ; 802B DA
        jsr  vput4U                          ; 802C 20 4B E5
        plx                                  ; 802F FA
        sax                                  ; 8030 22
loc_8031:
        ldy  #80                             ; 8031 A0 50                6D63 STB >-$400,U
        tax                                  ; 8033 AA
        lda  rB                              ; 8034 A5 00
        phx                                  ; 8036 DA
        jsr  vput4U                          ; 8037 20 4B E5
        plx                                  ; 803A FA
        sax                                  ; 803B 22
loc_803C:
        lda  ctrl_play_old                   ; 803C AD 39 2A             6D67 LDA <ctrl_play_old   ; button 1 newly pressed
        eor  #$FF                            ; 803F 49 FF                6D69 COMA
        and  ctrl_play                       ; 8041 2D 38 2A             6D6A ANDA <ctrl_play
        and  #$10                            ; 8044 29 10                6D6C ANDA #$10
        beq  loc_80C4                        ; 8046 F0 7C                6D6E BEQ loc_6DAF
        ldx  rRU                             ; 8048 A6 05                6D70 PSHS U
        phx                                  ; 804A DA
        ldx  rRU+1                           ; 804B A6 06
        phx                                  ; 804D DA
        jsr  snd_sfx_04                      ; 804E 20 5B F9             6D72 JSR snd_sfx_04
        plx                                  ; 8051 FA                   6D75 PULS U
        stx  rRU+1                           ; 8052 86 06
        plx                                  ; 8054 FA
        stx  rRU                             ; 8055 86 05
        stz  entry_seconds                   ; 8057 9C 0A 32             6D77 CLR entry_seconds
        tax                                  ; 805A AA                   6D7A LDA >-$5A0,U
        clc                                  ; 805B 18
        lda  rRU                             ; 805C A5 05
        adc  #<(-1440+80)                    ; 805E 69 B0
        sta  rP                              ; 8060 85 07
        lda  rRU+1                           ; 8062 A5 06
        adc  #>(-1440+80)                    ; 8064 69 FA
        sta  rP+1                            ; 8066 85 08
        txa                                  ; 8068 8A
        ldy  #0                              ; 8069 A0 00
        lda  (rP),y                          ; 806B B1 07
        ldy  #80                             ; 806D A0 50                6D7E STA >-$400,U
        jsr  vput4U                          ; 806F 20 4B E5
        ldy  #80                             ; 8072 A0 50                6D82 LDA ,U
        lda  (rRU),y                         ; 8074 B1 05
        tax                                  ; 8076 AA                   6D84 LDU initials_ptr
        lda  initials_ptr+1                  ; 8077 AD 04 32
        sec                                  ; 807A 38
        sbc  #80                             ; 807B E9 50
        sta  rRU                             ; 807D 85 05
        lda  initials_ptr                    ; 807F AD 03 32
        sbc  #0                              ; 8082 E9 00
        sta  rRU+1                           ; 8084 85 06
        sax                                  ; 8086 22
        ldy  #80                             ; 8087 A0 50                6D87 STA ,U
        jsr  vputU                           ; 8089 20 18 E5
        inc  rRU                             ; 808C E6 05                6D89 LEAU <<1,U
        bne  loc_8092                        ; 808E D0 02
        inc  rRU+1                           ; 8090 E6 06
loc_8092:
        clc                                  ; 8092 18                   6D8B STU initials_ptr
        lda  rRU                             ; 8093 A5 05
        adc  #80                             ; 8095 69 50
        sta  initials_ptr+1                  ; 8097 8D 04 32
        lda  rRU+1                           ; 809A A5 06
        adc  #0                              ; 809C 69 00
        sta  initials_ptr                    ; 809E 8D 03 32
        inc  initial_index                   ; 80A1 EE 07 32             6D8E INC initial_index
        lda  initial_index                   ; 80A4 AD 07 32             6D91 LDA initial_index
        cmp  #$03                            ; 80A7 C9 03                6D94 CMPA #$03
        bne  loc_80C4                        ; 80A9 D0 19                6D96 BNE loc_6DAF
        lda  two_player_game                 ; 80AB AD 1D 2A             6D98 LDA <two_player_game   ; both branches load the same value
        beq  loc_80B9                        ; 80AE F0 09                6D9A BEQ loc_6DA5
        lda  other_player_data               ; 80B0 AD C0 2B             6D9C LDA other_player_data
        beq  loc_80B9                        ; 80B3 F0 04                6D9F BEQ loc_6DA5
        lda  #$02                            ; 80B5 A9 02                6DA1 LDA #$02
        bra  loc_80BB                        ; 80B7 80 02                6DA3 BRA loc_6DA7
loc_80B9:
        lda  #$02                            ; 80B9 A9 02                6DA5 LDA #$02   ; hold the finished table for 2 seconds
loc_80BB:
        sta  entry_seconds                   ; 80BB 8D 0A 32             6DA7 STA entry_seconds
        stz  entry_frames                    ; 80BE 9C 09 32             6DAA CLR entry_frames
        inc  sub_phase                       ; 80C1 EE 0B 2A             6DAD INC <sub_phase
loc_80C4:
        rts                                  ; 80C4 60                   6DAF RTS
loc_80C5:
        inc  sub_phase                       ; 80C5 EE 0B 2A             6DB0 INC <sub_phase
        inc  sub_phase                       ; 80C8 EE 0B 2A             6DB2 INC <sub_phase
        jmp  snd_stop_all                    ; 80CB 4C 95 F8             6DB4 JMP snd_stop_all
entry_hold:
        jsr  read_player_input               ; 80CE 20 A0 81             6DB7 JSR read_player_input
        lda  in_system_old                   ; 80D1 AD 33 2A             6DBA LDA <in_system_old
        eor  #$FF                            ; 80D4 49 FF                6DBC COMA
        and  in_system                       ; 80D6 2D 30 2A             6DBD ANDA <in_system
        and  #$18                            ; 80D9 29 18                6DBF ANDA #$18
        bne  loc_80EF                        ; 80DB D0 12                6DC1 LBNE loc_6DD7
        inc  entry_frames                    ; 80DD EE 09 32             6DC5 INC entry_frames
        lda  entry_frames                    ; 80E0 AD 09 32             6DC8 LDA entry_frames
        cmp  #$3C                            ; 80E3 C9 3C                6DCB CMPA #$3C
        bcc  loc_80FB                        ; 80E5 90 14                6DCD BCS loc_6DE2
        stz  entry_frames                    ; 80E7 9C 09 32             6DCF CLR entry_frames
        dec  entry_seconds                   ; 80EA CE 0A 32             6DD2 DEC entry_seconds
        bne  loc_80FB                        ; 80ED D0 0C                6DD5 BNE loc_6DE2
loc_80EF:
        stz  entry_frames                    ; 80EF 9C 09 32             6DD7 CLR entry_frames
        stz  entry_seconds                   ; 80F2 9C 0A 32             6DDA CLR entry_seconds
        inc  sub_phase                       ; 80F5 EE 0B 2A             6DDD INC <sub_phase
        jsr  snd_stop_all                    ; 80F8 20 95 F8             6DDF JSR snd_stop_all
loc_80FB:
        rts                                  ; 80FB 60                   6DE2 RTS

; ---- Switch to the other player if they have lives, else replay or end the game
next_turn_or_end:
        jsr  clear_work_ram                  ; 80FC 20 0A 7D             6DE3 JSR clear_work_ram
        jsr  get_sprite_flip                 ; 80FF 20 82 E6             6DE6 JSR get_sprite_flip
        jsr  build_sprite_buffer             ; 8102 20 33 BD             6DE9 JSR build_sprite_buffer
        ldx  two_player_game                 ; 8105 AE 1D 2A             6DEC TST <two_player_game
        beq  loc_8114                        ; 8108 F0 0A                6DEE BEQ loc_6DF9
        ldx  game_active                     ; 810A AE 1E 2A             6DF0 TST <game_active
        beq  loc_8114                        ; 810D F0 05                6DF2 BEQ loc_6DF9
        ldx  other_player_data               ; 810F AE C0 2B             6DF4 TST other_player_data   ; lives of the waiting player
        bne  switch_player                   ; 8112 D0 74                6DF7 BNE switch_player
loc_8114:
        stz  sub_phase                       ; 8114 9C 0B 2A             6DF9 CLR <sub_phase
        stz  sub_step                        ; 8117 9C 0E 2A             6DFB CLR <sub_step
        ldx  lives                           ; 811A AE 78 2A             6DFD TST <lives
        bne  loc_8139                        ; 811D D0 1A                6DFF BNE loc_6E14
        stz  game_active                     ; 811F 9C 1E 2A             6E01 CLR <game_active   ; game over: restore player 1 data, return to attract
        ldx  cur_player                      ; 8122 AE 1C 2A             6E03 TST <cur_player
        beq  loc_812A                        ; 8125 F0 03                6E05 BEQ loc_6E09
        jsr  swap_player_data                ; 8127 20 86 E6             6E07 BSR swap_player_data
loc_812A:
        jsr  clear_player_data               ; 812A 20 3F 81             6E09 BSR clear_player_data
        stz  cur_player                      ; 812D 9C 1C 2A             6E0B CLR <cur_player
        lda  #$01                            ; 8130 A9 01                6E0D LDA #$01
        sta  main_state                      ; 8132 8D 02 2A             6E0F STA <main_state
        stz  sub_state                       ; 8135 9C 08 2A             6E11 CLR <sub_state
        rts                                  ; 8138 60                   6E13 RTS
loc_8139:
        lda  #$01                            ; 8139 A9 01                6E14 LDA #$01
        sta  sub_state                       ; 813B 8D 08 2A             6E16 STA <sub_state
        rts                                  ; 813E 60                   6E18 RTS

; ---- Clear both per-player blocks except the 4 score bytes
clear_player_data:
        stz  rB                              ; 813F 64 00                6E19 CLRB
        lda  #$09                            ; 8141 A9 09                6E1A LDA #$09
        ldx  #<(lives-80)                    ; 8143 A2 28                6E1C LDX #lives
        stx  rRX                             ; 8145 86 01
        ldx  #>(lives-80)                    ; 8147 A2 2A
        stx  rRX+1                           ; 8149 86 02
        ldx  #<(other_player_data-80)        ; 814B A2 70                6E1F LDY #other_player_data
        stx  rRY                             ; 814D 86 03
        ldx  #>(other_player_data-80)        ; 814F A2 2B
        stx  rRY+1                           ; 8151 86 04
        jsr  fill_two_buffers                ; 8153 20 68 81             6E23 BSR fill_two_buffers
        lda  #$33                            ; 8156 A9 33                6E25 LDA #$33
        ldx  #<(stage_timer-80)              ; 8158 A2 35                6E27 LDX #stage_timer
        stx  rRX                             ; 815A 86 01
        ldx  #>(stage_timer-80)              ; 815C A2 2A
        stx  rRX+1                           ; 815E 86 02
        ldx  #<(other_stage_timer-80)        ; 8160 A2 7D                6E2A LDY #other_stage_timer
        stx  rRY                             ; 8162 86 03
        ldx  #>(other_stage_timer-80)        ; 8164 A2 2B
        stx  rRY+1                           ; 8166 86 04

; ---- Store B to A bytes at X and at Y
fill_two_buffers:
        ldy  #80                             ; 8168 A0 50                6E2E STB ,X+
        tax                                  ; 816A AA
        lda  rB                              ; 816B A5 00
        sta  (rRX),y                         ; 816D 91 01
        sax                                  ; 816F 22
        inc  rRX                             ; 8170 E6 01
        bne  loc_8176                        ; 8172 D0 02
        inc  rRX+1                           ; 8174 E6 02
loc_8176:
        ldy  #80                             ; 8176 A0 50                6E30 STB ,Y+
        tax                                  ; 8178 AA
        lda  rB                              ; 8179 A5 00
        sta  (rRY),y                         ; 817B 91 03
        sax                                  ; 817D 22
        inc  rRY                             ; 817E E6 03
        bne  loc_8184                        ; 8180 D0 02
        inc  rRY+1                           ; 8182 E6 04
loc_8184:
        dec  a                               ; 8184 3A                   6E32 DECA
        bne  fill_two_buffers                ; 8185 D0 E1                6E33 BNE fill_two_buffers
        rts                                  ; 8187 60                   6E35 RTS
switch_player:
        jsr  swap_player_data                ; 8188 20 86 E6             6E36 JSR swap_player_data
        lda  cur_player                      ; 818B AD 1C 2A             6E39 LDA <cur_player
        inc  a                               ; 818E 1A                   6E3B INCA
        and  #$01                            ; 818F 29 01                6E3C ANDA #$01
        sta  cur_player                      ; 8191 8D 1C 2A             6E3E STA <cur_player
        lda  #$01                            ; 8194 A9 01                6E40 LDA #$01
        sta  sub_state                       ; 8196 8D 08 2A             6E42 STA <sub_state
        stz  sub_phase                       ; 8199 9C 0B 2A             6E44 CLR <sub_phase
        stz  sub_step                        ; 819C 9C 0E 2A             6E46 CLR <sub_step
        rts                                  ; 819F 60                   6E48 RTS

; ---- player_input: controls of the player in turn; in the demo, the recorded script
read_player_input:
        ldx  game_active                     ; 81A0 AE 1E 2A             6E7B TST <game_active
        beq  demo_input_playback             ; 81A3 F0 25                6E7D BEQ demo_input_playback
        lda  ctrl_play                       ; 81A5 AD 38 2A             6E7F LDA <ctrl_play
        sta  ctrl_play_old                   ; 81A8 8D 39 2A             6E81 STA <ctrl_play_old
        lda  dsw3                            ; 81AB AD 2F 2A             6E83 LDA <dsw3   ; player 2 uses P2 controls if DSW3 bit 1 is set or the cabinet is cocktail
        and  #$02                            ; 81AE 29 02                6E85 ANDA #$02
        bne  loc_81B7                        ; 81B0 D0 05                6E87 BNE loc_6E8D
        ldx  cocktail_flag                   ; 81B2 AE 43 2A             6E89 TST <cocktail_flag
        beq  loc_81BC                        ; 81B5 F0 05                6E8B BEQ loc_6E91
loc_81B7:
        ldx  cur_player                      ; 81B7 AE 1C 2A             6E8D TST <cur_player
        bne  loc_81C3                        ; 81BA D0 07                6E8F BNE loc_6E96
loc_81BC:
        lda  in_p1                           ; 81BC AD 31 2A             6E91 LDA <in_p1
        sta  ctrl_play                       ; 81BF 8D 38 2A             6E93 STA <ctrl_play
        rts                                  ; 81C2 60                   6E95 RTS
loc_81C3:
        lda  in_p2                           ; 81C3 AD 32 2A             6E96 LDA <in_p2
        sta  ctrl_play                       ; 81C6 8D 38 2A             6E98 STA <ctrl_play
        rts                                  ; 81C9 60                   6E9A RTS
demo_input_playback:
        lda  ctrl_play                       ; 81CA AD 38 2A             6E9B LDA <ctrl_play
        sta  ctrl_play_old                   ; 81CD 8D 39 2A             6E9D STA <ctrl_play_old
        tax                                  ; 81D0 AA                   6E9F LDU <demo_input_ptr
        lda  demo_input_ptr+1                ; 81D1 AD 3C 2A
        sec                                  ; 81D4 38
        sbc  #80                             ; 81D5 E9 50
        sta  rRU                             ; 81D7 85 05
        lda  demo_input_ptr                  ; 81D9 AD 3B 2A
        sbc  #0                              ; 81DC E9 00
        sta  rRU+1                           ; 81DE 85 06
        sax                                  ; 81E0 22
        dec  demo_input_timer                ; 81E1 CE 3A 2A             6EA1 DEC <demo_input_timer
        bne  loc_8215                        ; 81E4 D0 2F                6EA3 BNE loc_6EAD
        ldy  #81                             ; 81E6 A0 51                6EA5 LDD ,U++   ; script entry: input byte, duration
        lda  (rRU),y                         ; 81E8 B1 05
        sta  rB                              ; 81EA 85 00
        dey                                  ; 81EC 88
        lda  (rRU),y                         ; 81ED B1 05
        tax                                  ; 81EF AA
        clc                                  ; 81F0 18
        lda  rRU                             ; 81F1 A5 05
        adc  #2                              ; 81F3 69 02
        sta  rRU                             ; 81F5 85 05
        bcc  loc_81FB                        ; 81F7 90 02
        inc  rRU+1                           ; 81F9 E6 06
loc_81FB:
        txa                                  ; 81FB 8A
        sta  ctrl_play                       ; 81FC 8D 38 2A             6EA7 STA <ctrl_play
        ldx  rB                              ; 81FF A6 00                6EA9 STB <demo_input_timer
        stx  demo_input_timer                ; 8201 8E 3A 2A
        tax                                  ; 8204 AA                   6EAB STU <demo_input_ptr
        clc                                  ; 8205 18
        lda  rRU                             ; 8206 A5 05
        adc  #80                             ; 8208 69 50
        sta  demo_input_ptr+1                ; 820A 8D 3C 2A
        lda  rRU+1                           ; 820D A5 06
        adc  #0                              ; 820F 69 00
        sta  demo_input_ptr                  ; 8211 8D 3B 2A
        sax                                  ; 8214 22
loc_8215:
        rts                                  ; 8215 60                   6EAD RTS
