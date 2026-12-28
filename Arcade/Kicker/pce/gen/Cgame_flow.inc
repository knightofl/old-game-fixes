game_setup:
        ; 6700 LDA <sub_phase
        lda sub_phase
        ; 6702 LSLA 
        asl a
        ; 6703 LDY #game_init_tbl
        ldx #<(game_init_tbl-80)
        stx rRY
        ldx #>(game_init_tbl-80)
        stx rRY+1
        ; 6707 JMP [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jmp (rJ+$2000)
setup_new_game_vars:
        ; 6709 JSR clear_work_ram
        jsr clear_work_ram
        ; 670C JSR clear_player_data
        jsr clear_player_data
        ; 670F LDD #$0400
        stz rB
        lda #>($0400)
        ; 6712 LDX #score
        ldx #<(score-80)
        stx rRX
        ldx #>(score-80)
        stx rRX+1
        ; 6715 LDY #other_player_score
        ldx #<(other_player_score-80)
        stx rRY
        ldx #>(other_player_score-80)
        stx rRY+1
        ; 6719 JSR fill_two_buffers
        jsr fill_two_buffers
        ; 671C LDA <start_difficulty
        lda start_difficulty
        ; 671E TFR A,B
        sta rB
        ; 6720 STD <difficulty_level
        sta difficulty_level
        ldx rB
        stx difficulty_level+1
        ; 6722 STD other_difficulty
        sta other_difficulty
        ldx rB
        stx other_difficulty+1
        ; 6725 LDA <start_lives
        lda start_lives
        ; 6727 STA <lives
        sta lives
        ; 6729 STA other_player_data
        sta other_player_data
        ; 672C LDA #$0F
        lda #<($0F)
        ; 672E STA <enemies_left
        sta enemies_left
        ; 6730 STA other_enemies_left
        sta other_enemies_left
        ; 6733 LDX #extend_first
        ldx #<(extend_first-80)
        stx rRX
        ldx #>(extend_first-80)
        stx rRX+1
        ; 6736 LDU #next_extend_score
        ldx #<(next_extend_score-80)
        stx rRU
        ldx #>(next_extend_score-80)
        stx rRU+1
        ; 6739 LDY #other_next_extend
        ldx #<(other_next_extend-80)
        stx rRY
        ldx #>(other_next_extend-80)
        stx rRY+1
        ; 673D CLR <<-1,U
        ldy #79
        cla
        sta (rRU),y
        ; 673F CLR <<-1,Y
        ldy #79
        cla
        sta (rRY),y
        ; 6741 LDD ,X++
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L27_
        inc rRX+1
L27_:
        txa
        ; 6743 STD ,U++
        ldy #80
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L28_
        inc rRU+1
L28_:
        txa
        ; 6745 STD ,Y++
        ldy #80
        sta (rRY),y
        iny
        lda rB
        sta (rRY),y
        tax
        clc
        lda rRY
        adc #2
        sta rRY
        bcc L29_
        inc rRY+1
L29_:
        txa
        ; 6747 LDB ,X
        ldy #80
        lda (rRX),y
        sta rB
        ; 6749 STB ,U
        ldy #80
        lda rB
        sta (rRU),y
        ; 674B STB ,Y
        ldy #80
        lda rB
        sta (rRY),y
        ; 674D CLR <cur_player
        stz cur_player
        ; 674F CLR <stage_phase
        stz stage_phase
        ; 6751 CLR <boss_round
        stz boss_round
        ; 6753 INC <sub_phase
        inc sub_phase
        ; 6755 RTS 
        rts
setup_clear_screen:
        ; 6756 INC <screen_busy
        inc screen_busy
        ; 6758 INC <sub_phase
        inc sub_phase
        ; 675A LDD #$0000
        stz rB
        lda #>($0000)
        ; 675D JMP post_task
        jmp post_task
        ; 6760 RTS 
        rts
setup_start_jingle:
        ; 6761 TST <screen_busy
        ldx screen_busy
        ; 6763 BNE loc_676C
        bne loc_676C
        ; 6765 JSR snd_music_09
        jsr snd_music_09
        ; 6768 INC <sub_state
        inc sub_state
        ; 676A CLR <sub_phase
        stz sub_phase
loc_676C:
        ; 676C RTS 
        rts
game_player_change:
        ; 676D LDA <sub_phase
        lda sub_phase
        ; 676F LSLA 
        asl a
        ; 6770 LDY #player_start_tbl
        ldx #<(player_start_tbl-80)
        stx rRY
        ldx #>(player_start_tbl-80)
        stx rRY+1
        ; 6774 JMP [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jmp (rJ+$2000)
change_clear_screen:
        ; 6776 LDA #$01
        lda #<($01)
        ; 6778 STA <screen_busy
        sta screen_busy
        ; 677A LDD #$0000
        stz rB
        lda #>($0000)
        ; 677D JSR post_task
        jsr post_task
        ; 6780 INC <sub_phase
        inc sub_phase
        ; 6782 RTS 
        rts
change_set_orientation:
        ; 6783 TST <screen_busy
        ldx screen_busy
        ; 6785 BNE loc_679D
        bne loc_679D
        ; 6787 LDB <ctrl_shadow
        ldx ctrl_shadow
        stx rB
        ; 6789 ANDB #$FE
        lda rB
        and #<($FE)
        sta rB
        ; 678B LDA <cur_player
        lda cur_player
        ; 678D ANDA <cocktail_flag
        and cocktail_flag
        ; 678F BEQ loc_6795
        beq loc_6795
        ; 6791 LDB <ctrl_shadow
        ldx ctrl_shadow
        stx rB
        ; 6793 ORB #$01
        tax
        lda rB
        ora #<($01)
        sta rB
        sax
loc_6795:
        ; 6795 JSR apply_flip_dip
        jsr apply_flip_dip
        ; 6798 INC pl_walk_start
        inc pl_walk_start
        ; 679B INC <sub_phase
        inc sub_phase
loc_679D:
        ; 679D RTS 
        rts
change_done:
        ; 679E INC <sub_state
        inc sub_state
        ; 67A0 CLR <sub_phase
        stz sub_phase
        ; 67A2 CLR <sub_step
        stz sub_step
        ; 67A4 RTS 
        rts
game_stage_intro:
        ; 67A5 LDA <sub_phase
        lda sub_phase
        ; 67A7 LDY #stage_intro_tbl
        ldx #<(stage_intro_tbl-80)
        stx rRY
        ldx #>(stage_intro_tbl-80)
        stx rRY+1
        ; 67AB LSLA 
        asl a
        ; 67AC JMP [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jmp (rJ+$2000)
intro_show_start:
        ; 67AE LDA <stage_in_loop
        lda stage_in_loop
        ; 67B0 LSLA 
        asl a
        ; 67B1 STA <stage_x2
        sta stage_x2
        ; 67B3 INC <sub_phase
        inc sub_phase
        ; 67B5 LDD #$0038
        ldx #<($0038)
        stx rB
        lda #>($0038)
        ; 67B8 STD <camera_x
        sta camera_x
        ldx rB
        stx camera_x+1
        ; 67BA LDD #$80FF
        ldx #<($80FF)
        stx rB
        lda #>($80FF)
        ; 67BD STA <camera_target_x
        sta camera_target_x
        ; 67BF STB IO_SCROLL
        ; 67C2 STB <scroll_y
        ldx rB
        stx scroll_y
        ; 67C4 LDD #$0200
        stz rB
        lda #>($0200)
        ; 67C7 JSR post_task
        jsr post_task
        ; 67CA LDD #$010B
        ldx #<($010B)
        stx rB
        lda #>($010B)
        ; 67CD JSR post_task
        jsr post_task
        ; 67D0 LDA #$C0
        lda #<($C0)
        ; 67D2 TST <intro_done
        ldx intro_done
        ; 67D4 BEQ loc_67D8
        beq loc_67D8
        ; 67D6 LDA #$60
        lda #<($60)
loc_67D8:
        ; 67D8 STA <state_timer
        sta state_timer
        ; 67DA LDX #stage_intro_task_list
        ldx #<(stage_intro_task_list-80)
        stx rRX
        ldx #>(stage_intro_task_list-80)
        stx rRX+1
        ; 67DD JSR post_task_list
        jsr post_task_list
        ; 67E0 TST <two_player_game
        ldx two_player_game
        ; 67E2 BEQ loc_67F1
        beq loc_67F1
        ; 67E4 LDD #$0100
        stz rB
        lda #>($0100)
        ; 67E7 TST <cur_player
        ldx cur_player
        ; 67E9 BEQ loc_67EE
        beq loc_67EE
        ; 67EB LDD #$0101
        ldx #<($0101)
        stx rB
        lda #>($0101)
loc_67EE:
        ; 67EE JMP post_task
        jmp post_task
loc_67F1:
        ; 67F1 RTS 
        rts
intro_wait:
        ; 67F2 DEC <state_timer
        dec state_timer
        ; 67F4 BNE loc_67FA
        bne loc_67FA
        ; 67F6 BSR play_stage_music
        jsr play_stage_music
        ; 67F8 INC <sub_phase
        inc sub_phase
loc_67FA:
        ; 67FA RTS 
        rts
play_stage_music:
        ; 67FB LDB <game_active
        ldx game_active
        stx rB
        ; 67FD BEQ loc_6807
        beq loc_6807
        ; 67FF LDB <stage_x2
        ldx stage_x2
        stx rB
        ; 6801 LDY #stage_start_sound_tbl
        ldx #<(stage_start_sound_tbl-80)
        stx rRY
        ldx #>(stage_start_sound_tbl-80)
        stx rRY+1
        ; 6805 JSR [B,Y]
        lda rB
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jsr rcall_J
loc_6807:
        ; 6807 RTS 
        rts
intro_setup_stage:
        ; 6808 CLR <round_end_flag
        stz round_end_flag
        ; 680A LDA work_vars
        lda work_vars
        ; 680D ANDA #$FE
        and #<($FE)
        ; 680F STA work_vars
        sta work_vars
        ; 6812 CLR contact_lock
        stz contact_lock
        ; 6815 CLR cleared_3034
        stz cleared_3034
        ; 6818 LDA <stage_in_loop
        lda stage_in_loop
        ; 681A LDU #stage_palette_tbl
        ldx #<(stage_palette_tbl-80)
        stx rRU
        ldx #>(stage_palette_tbl-80)
        stx rRU+1
        ; 681D LDA A,U
        tax
        clc
        adc #80
        tay
        txa
        lda (rRU),y
        ; 681F STA IO_PALBANK
        sta pal_bank
        ; 6822 JSR init_stage_objects
        jsr init_stage_objects
        ; 6825 INC <sub_phase
        inc sub_phase
        ; 6827 RTS 
        rts
intro_queue_stage_draw:
        ; 6828 INC <sub_phase
        inc sub_phase
        ; 682A LDA #$01
        lda #<($01)
        ; 682C STA <screen_busy
        sta screen_busy
        ; 682E LDX #stage_draw_task_list
        ldx #<(stage_draw_task_list-80)
        stx rRX
        ldx #>(stage_draw_task_list-80)
        stx rRX+1
        ; 6831 JSR post_task_list
        jsr post_task_list
        ; 6834 RTS 
        rts
intro_wait_draw:
        ; 6835 TST <screen_busy
        ldx screen_busy
        ; 6837 BNE loc_683D
        bne loc_683D
        ; 6839 INC <sub_state
        inc sub_state
        ; 683B CLR <sub_phase
        stz sub_phase
loc_683D:
        ; 683D RTS 
        rts
game_round_init:
        ; 683E CLR <blink_count
        stz blink_count
        ; 6840 JSR init_player_object
        jsr init_player_object
        ; 6843 LDA #$30
        lda #<($30)
        ; 6845 STA <intro_timer
        sta intro_timer
        ; 6847 INC <sub_state
        inc sub_state
        ; 6849 CLR <sub_phase
        stz sub_phase
        ; 684B CLR <frame_count
        stz frame_count
        ; 684D CLR <frame_count_lo
        stz frame_count_lo
        ; 684F RTS 
        rts
game_play:
        ; 6850 LDA <intro_done
        lda intro_done
        ; 6852 BEQ loc_6872
        beq loc_6872
        ; 6854 LDA <midstage_timer
        lda midstage_timer
        ; 6856 BNE loc_68B1
        jne loc_68B1
        ; 6858 JSR read_player_input
        jsr read_player_input
        ; 685B JSR player_frame_extra
        jsr player_frame_extra
        ; 685E JSR update_stage_hazards
        jsr update_stage_hazards
        ; 6861 JSR update_round_timers
        jsr update_round_timers
        ; 6864 JSR scroll_camera
        jsr scroll_camera
        ; 6867 JSR redraw_edge_column
        jsr redraw_edge_column
loc_686A:
        ; 686A BSR demo_overlay_sprites
        jsr demo_overlay_sprites
loc_686C:
        ; 686C JSR get_sprite_flip
        jsr get_sprite_flip
        ; 686F JMP build_sprite_buffer
        jmp build_sprite_buffer
loc_6872:
        ; 6872 DEC <intro_timer
        dec intro_timer
        ; 6874 BEQ loc_687A
        beq loc_687A
        ; 6876 BSR player_entrance_jump
        jsr player_entrance_jump
        ; 6878 BRA loc_686A
        bra loc_686A
loc_687A:
        ; 687A INC <intro_done
        inc intro_done
        ; 687C INC pl_walk_start
        inc pl_walk_start
        ; 687F RTS 
        rts
demo_overlay_sprites:
        ; 6880 LDA <game_active
        lda game_active
        ; 6882 BNE loc_68B0
        bne loc_68B0
        ; 6884 LDX #spr3380_ix
        ldx #<(spr3380_ix-80)
        stx rRX
        ldx #>(spr3380_ix-80)
        stx rRX+1
        ; 6887 LDA <frame_count_lo
        lda frame_count_lo
        ; 6889 ANDA #$10
        and #<($10)
        ; 688B STA <<-$10,X
        ldy #64
        sta (rRX),y
        ; 688D STA <$10,X
        ldy #96
        sta (rRX),y
        ; 6890 LDD #$7787
        ldx #<($7787)
        stx rB
        lda #>($7787)
        ; 6893 STA <<-$0C,X
        ldy #68
        sta (rRX),y
        ; 6895 STB <$14,X
        ldy #100
        lda rB
        sta (rRX),y
        ; 6898 LDA #$90
        lda #<($90)
        ; 689A STA <<-$0A,X
        ldy #70
        sta (rRX),y
        ; 689C STA <$16,X
        ldy #102
        sta (rRX),y
        ; 689F LDD #$5C80
        ldx #<($5C80)
        stx rB
        lda #>($5C80)
        ; 68A2 STD <<-8,X
        ldy #72
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 68A4 LDA #$5D
        lda #<($5D)
        ; 68A6 STD <$18,X
        ldy #104
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 68A9 LDA #$FF
        lda #<($FF)
        ; 68AB STA <<8,X
        ldy #88
        sta (rRX),y
        ; 68AD STA <$28,X
        ldy #120
        sta (rRX),y
loc_68B0:
        ; 68B0 RTS 
        rts
loc_68B1:
        ; 68B1 JSR run_boss_intro
        jsr run_boss_intro
        ; 68B4 BRA loc_686C
        bra loc_686C
player_entrance_jump:
        ; 68B6 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 68B9 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 68BB BNE loc_68CA
        bne loc_68CA
        ; 68BD LDD #$0300
        stz rB
        lda #>($0300)
        ; 68C0 STD <<$0C,X
        ldy #92
        sta (rRX),y
        iny
        lda rB
        sta (rRX),y
        ; 68C2 LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 68C4 STA <<$0B,X
        ldy #91
        sta (rRX),y
        ; 68C6 LDA #$01
        lda #<($01)
        ; 68C8 STA <<5,X
        ldy #85
        sta (rRX),y
loc_68CA:
        ; 68CA JSR act_kick
        jsr act_kick
        ; 68CD RTS 
        rts
start_player_death:
        ; 68CE LDA #$06
        lda #<($06)
        ; 68D0 STA <sub_state
        sta sub_state
        ; 68D2 CLR <sub_phase
        stz sub_phase
        ; 68D4 CLR <sub_step
        stz sub_step
        ; 68D6 JSR snd_sfx_0a
        jsr snd_sfx_0a
        ; 68D9 LDD #$2030
        ldx #<($2030)
        stx rB
        lda #>($2030)
        ; 68DC STA <state_timer
        sta state_timer
        ; 68DE RTS 
        rts
scroll_camera:
        ; 68DF CLR <tmp_50
        stz tmp_50
        ; 68E1 JSR compute_scroll_delta
        jsr compute_scroll_delta
        ; 68E4 BSR apply_scroll
        jsr apply_scroll
        ; 68E6 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 68E9 LDA #$18
        lda #<($18)
loc_68EB:
        ; 68EB LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; 68ED ADDB <scroll_delta
        tax
        lda rB
        clc
        adc scroll_delta
        sta rB
        sax
        ; 68EF STB <<-$0C,X
        ldy #68
        tax
        lda rB
        sta (rRX),y
        sax
        ; 68F1 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L30_
        inc rRX+1
L30_:
        txa
        ; 68F4 DECA 
        dec a
        ; 68F5 BNE loc_68EB
        bne loc_68EB
        ; 68F7 LDA hurry_active
        lda hurry_active
        ; 68FA BEQ loc_690D
        beq loc_690D
        ; 68FC LDX #spr3380_ix
        ldx #<(spr3380_ix-80)
        stx rRX
        ldx #>(spr3380_ix-80)
        stx rRX+1
        ; 68FF LDA #$04
        lda #<($04)
loc_6901:
        ; 6901 LDB <<-$0C,X
        ldy #68
        tax
        lda (rRX),y
        sta rB
        sax
        ; 6903 SUBB <scroll_delta
        tax
        lda rB
        sec
        sbc scroll_delta
        sta rB
        sax
        ; 6905 STB <<-$0C,X
        ldy #68
        tax
        lda rB
        sta (rRX),y
        sax
        ; 6907 LEAX <$20,X
        tax
        clc
        lda rRX
        adc #32
        sta rRX
        bcc L31_
        inc rRX+1
L31_:
        txa
        ; 690A DECA 
        dec a
        ; 690B BNE loc_6901
        bne loc_6901
loc_690D:
        ; 690D RTS 
        rol a
        eor #1
        ror a
        rts
apply_scroll:
        ; 690E LDA <scroll_delta
        lda scroll_delta
        ; 6910 BEQ loc_6935
        beq loc_6935
        ; 6912 LDA <scroll_dir
        lda scroll_dir
        ; 6914 BNE loc_6926
        bne loc_6926
loc_6916:
        ; 6916 DEC <scroll_y
        dec scroll_y
        ; 6918 LDA <scroll_y
        lda scroll_y
        ; 691A LDD <camera_x
        ldx camera_x+1
        stx rB
        lda camera_x
        ; 691C ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
        ; 691F STD <camera_x
        sta camera_x
        ldx rB
        stx camera_x+1
        ; 6921 DEC <tmp_51
        dec tmp_51
        ; 6923 BNE loc_6916
        bne loc_6916
        ; 6925 RTS 
        rts
loc_6926:
        ; 6926 INC <scroll_y
        inc scroll_y
        ; 6928 LDA <scroll_y
        lda scroll_y
        ; 692A LDD <camera_x
        ldx camera_x+1
        stx rB
        lda camera_x
        ; 692C SUBD #$0001
        tax
        sec
        lda rB
        sbc #<($0001)
        sta rB
        txa
        sbc #>($0001)
        ; 692F STD <camera_x
        sta camera_x
        ldx rB
        stx camera_x+1
        ; 6931 DEC <tmp_51
        dec tmp_51
        ; 6933 BNE loc_6926
        bne loc_6926
loc_6935:
        ; 6935 RTS 
        rts
compute_scroll_delta:
        ; 6936 LDX #pl_dead
        ldx #<(pl_dead-80)
        stx rRX
        ldx #>(pl_dead-80)
        stx rRX+1
        ; 6939 LDA <camera_target_x
        lda camera_target_x
        ; 693B CMPA <<-$0C,X
        ldy #68
        cmp (rRX),y
        ; 693D BEQ loc_6968
        beq loc_6968
        ; 693F LDB #$01
        ldx #<($01)
        stx rB
        ; 6941 SUBA <<-$0C,X
        ldy #68
        sec
        sbc (rRX),y
        ; 6943 BCC loc_6947
        bcs loc_6947
        ; 6945 CLRB 
        stz rB
        ; 6946 NEGA 
        eor #$FF
        inc a
loc_6947:
        ; 6947 STA <tmp_51
        sta tmp_51
        ; 6949 STB <scroll_dir
        ldx rB
        stx scroll_dir
        ; 694B TSTB 
        ldx rB
        ; 694C BNE loc_6984
        jne loc_6984
        ; 694E LDD <camera_x
        ldx camera_x+1
        stx rB
        lda camera_x
        tax
        ora rB
        sax
        ; 6950 BEQ loc_696B
        beq loc_696B
        ; 6952 CMPD #$0070
        cmp #>($0070)
        bne L32_
        ldx rB
        cpx #<($0070)
L32_:
        ; 6956 BCC loc_6968
        bcs loc_6968
        ; 6958 LDD <camera_x
        ldx camera_x+1
        stx rB
        lda camera_x
        ; 695A ADDD <tmp_50
        tax
        clc
        lda rB
        adc tmp_50+1
        sta rB
        txa
        adc tmp_50
        ; 695C CMPD #$0070
        cmp #>($0070)
        bne L33_
        ldx rB
        cpx #<($0070)
L33_:
        ; 6960 BHI loc_6979
        beq L34_
        bcs loc_6979
L34_:
        ; 6962 LDA <tmp_51
        lda tmp_51
        ; 6964 NEGA 
        eor #$FF
        inc a
        ; 6965 STA <scroll_delta
        sta scroll_delta
        ; 6967 RTS 
        rts
loc_6968:
        ; 6968 CLR <scroll_delta
        stz scroll_delta
        ; 696A RTS 
        rts
loc_696B:
        ; 696B LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 696D CMPA #$80
        cmp #<($80)
        ; 696F BLS loc_6968
        bcc loc_6968
        beq loc_6968
        ; 6971 SUBA #$80
        sec
        sbc #<($80)
        ; 6973 STA <tmp_51
        sta tmp_51
        ; 6975 NEGA 
        eor #$FF
        inc a
        ; 6976 STA <scroll_delta
        sta scroll_delta
        ; 6978 RTS 
        rts
loc_6979:
        ; 6979 LDD #$0070
        ldx #<($0070)
        stx rB
        lda #>($0070)
        ; 697C SUBD <camera_x
        tax
        sec
        lda rB
        sbc camera_x+1
        sta rB
        txa
        sbc camera_x
        ; 697E STB <tmp_51
        ldx rB
        stx tmp_51
        ; 6980 NEGB 
        tax
        lda rB
        eor #$FF
        inc a
        sta rB
        sax
        ; 6981 STB <scroll_delta
        ldx rB
        stx scroll_delta
        ; 6983 RTS 
        rts
loc_6984:
        ; 6984 LDD <camera_x
        ldx camera_x+1
        stx rB
        lda camera_x
        tax
        ora rB
        sax
        ; 6986 BEQ loc_6968
        beq loc_6968
        ; 6988 CMPD #$0070
        cmp #>($0070)
        bne L35_
        ldx rB
        cpx #<($0070)
L35_:
        ; 698C BEQ loc_6999
        beq loc_6999
        ; 698E LDD <camera_x
        ldx camera_x+1
        stx rB
        lda camera_x
        ; 6990 SUBD <tmp_50
        tax
        sec
        lda rB
        sbc tmp_50+1
        txa
        sbc tmp_50
        ; 6992 BCS loc_69A7
        bcc loc_69A7
        ; 6994 LDA <tmp_51
        lda tmp_51
        ; 6996 STA <scroll_delta
        sta scroll_delta
        ; 6998 RTS 
        rts
loc_6999:
        ; 6999 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 699B CMPA #$80
        cmp #<($80)
        ; 699D BCC loc_6968
        bcs loc_6968
        ; 699F SUBA #$80
        sec
        sbc #<($80)
        ; 69A1 NEGA 
        eor #$FF
        inc a
        ; 69A2 STA <tmp_51
        sta tmp_51
        ; 69A4 STA <scroll_delta
        sta scroll_delta
        ; 69A6 RTS 
        rts
loc_69A7:
        ; 69A7 LDD <camera_x
        ldx camera_x+1
        stx rB
        lda camera_x
        ; 69A9 STB <tmp_51
        ldx rB
        stx tmp_51
        ; 69AB STB <scroll_delta
        ldx rB
        stx scroll_delta
        ; 69AD RTS 
        rts
game_stage_clear:
        ; 6A3C LDA <sub_phase
        lda sub_phase
        ; 6A3E LSLA 
        asl a
        ; 6A3F LDY #stage_clear_tbl
        ldx #<(stage_clear_tbl-80)
        stx rRY
        ldx #>(stage_clear_tbl-80)
        stx rRY+1
        ; 6A43 JSR [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jsr rcall_J
        ; 6A45 JSR get_sprite_flip
        jsr get_sprite_flip
        ; 6A48 JMP build_sprite_buffer
        jmp build_sprite_buffer
clear_raise_difficulty:
        ; 6A4B LDU #hit_dir_unused
        ldx #<(hit_dir_unused-80)
        stx rRU
        ldx #>(hit_dir_unused-80)
        stx rRU+1
        ; 6A4E LDD #$0009
        ldx #<($0009)
        stx rB
        lda #>($0009)
loc_6A51:
        ; 6A51 STA ,U+
        ldy #80
        sta (rRU),y
        inc rRU
        bne L36_
        inc rRU+1
L36_:
        ; 6A53 DECB 
        dec rB
        ; 6A54 BNE loc_6A51
        bne loc_6A51
        ; 6A56 LDB <difficulty_level
        ldx difficulty_level
        stx rB
        ; 6A58 INCB 
        inc rB
        ; 6A59 CMPB #$1F
        ldx rB
        cpx #<($1F)
        ; 6A5B BLS loc_6A5F
        bcc loc_6A5F
        beq loc_6A5F
        ; 6A5D LDB #$1F
        ldx #<($1F)
        stx rB
loc_6A5F:
        ; 6A5F STB <difficulty_level
        ldx rB
        stx difficulty_level
        ; 6A61 STB <difficulty
        ldx rB
        stx difficulty
        ; 6A63 INC <sub_phase
        inc sub_phase
        ; 6A65 RTS 
        rts
clear_wait_exit:
        ; 6A66 LDA pl_airborne
        lda pl_airborne
        ; 6A69 BEQ loc_6A77
        beq loc_6A77
        ; 6A6B JSR player_update
        jsr player_update
        ; 6A6E JSR update_enemies
        jsr update_enemies
        ; 6A71 JSR scroll_camera
        jsr scroll_camera
        ; 6A74 JMP redraw_edge_column
        jmp redraw_edge_column
loc_6A77:
        ; 6A77 LDA pl_body_attr
        lda pl_body_attr
        ; 6A7A ANDA #$FC
        and #<($FC)
        ; 6A7C STA pl_body_attr
        sta pl_body_attr
        ; 6A7F LDA clear_timer
        lda clear_timer
        ; 6A82 CMPA #$01
        cmp #<($01)
        ; 6A84 BEQ loc_6A89
        beq loc_6A89
        ; 6A86 JMP round_clear_sequence
        jmp round_clear_sequence
loc_6A89:
        ; 6A89 CLR clear_timer
        stz clear_timer
        ; 6A8C CLR contact_lock
        stz contact_lock
        ; 6A8F CLR <flyby_state
        stz flyby_state
        ; 6A91 INC <sub_phase
        inc sub_phase
        ; 6A93 RTS 
        rts
clear_pause:
        ; 6A94 INC <sub_phase
        inc sub_phase
        ; 6A96 RTS 
        rts
clear_next_stage:
        ; 6A97 INC <stage_in_loop
        inc stage_in_loop
        ; 6A99 LDA <stage_in_loop
        lda stage_in_loop
        ; 6A9B CMPA #$05
        cmp #<($05)
        ; 6A9D BCS loc_6AA3
        bcc loc_6AA3
        ; 6A9F INC <loop_count
        inc loop_count
        ; 6AA1 CLR <stage_in_loop
        stz stage_in_loop
loc_6AA3:
        ; 6AA3 JSR clear_work_ram
        jsr clear_work_ram
        ; 6AA6 INC <screen_busy
        inc screen_busy
        ; 6AA8 LDD #$0000
        stz rB
        lda #>($0000)
        ; 6AAB JSR post_task
        jsr post_task
        ; 6AAE INC <sub_phase
        inc sub_phase
        ; 6AB0 RTS 
        rts
clear_reset_wave:
        ; 6AB1 TST <screen_busy
        ldx screen_busy
        ; 6AB3 BNE loc_6ABF
        bne loc_6ABF
        ; 6AB5 CLR <boss_round
        stz boss_round
        ; 6AB7 LDA #$15
        lda #<($15)
        ; 6AB9 STA <enemies_left
        sta enemies_left
        ; 6ABB CLR <stage_phase
        stz stage_phase
        ; 6ABD INC <sub_phase
        inc sub_phase
loc_6ABF:
        ; 6ABF RTS 
        rts
clear_to_intro:
        ; 6AC0 LDA #$02
        lda #<($02)
        ; 6AC2 STA <sub_state
        sta sub_state
        ; 6AC4 CLR <sub_phase
        stz sub_phase
        ; 6AC6 CLR <sub_step
        stz sub_step
        ; 6AC8 RTS 
        rts
game_death:
        ; 6AC9 LDA <sub_phase
        lda sub_phase
        ; 6ACB LSLA 
        asl a
        ; 6ACC LDY #life_lost_tbl
        ldx #<(life_lost_tbl-80)
        stx rRY
        ldx #>(life_lost_tbl-80)
        stx rRY+1
        ; 6AD0 JSR [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jsr rcall_J
        ; 6AD2 JSR get_sprite_flip
        jsr get_sprite_flip
        ; 6AD5 JMP build_sprite_buffer
        jmp build_sprite_buffer
death_delay:
        ; 6AD8 LDB <difficulty_level
        ldx difficulty_level
        stx rB
        ; 6ADA STB <difficulty
        ldx rB
        stx difficulty
        ; 6ADC DEC <state_timer
        dec state_timer
        ; 6ADE BNE loc_6AE5
        bne loc_6AE5
        ; 6AE0 JSR snd_stop_music_08
        jsr snd_stop_music_08
        ; 6AE3 INC <sub_phase
        inc sub_phase
loc_6AE5:
        ; 6AE5 RTS 
        rts
death_wait_animation:
        ; 6AE6 BSR death_animate
        jsr death_animate
        ; 6AE8 TST <<9,X
        ldy #89
        tax
        lda (rRX),y
        sax
        ; 6AEA BNE loc_6AEE
        bne loc_6AEE
        ; 6AEC INC <sub_phase
        inc sub_phase
loc_6AEE:
        ; 6AEE RTS 
        rts
death_animate:
        ; 6AEF CLR pl_limb_on
        stz pl_limb_on
        ; 6AF2 LDA <round_end_flag
        lda round_end_flag
        ; 6AF4 CMPA #$02
        cmp #<($02)
        ; 6AF6 BNE loc_6B08
        bne loc_6B08
        ; 6AF8 LDX #vram_3F80
        ldx #<(vram_3F80-80)
        stx rRX
        ldx #>(vram_3F80-80)
        stx rRX+1
        ; 6AFB LDU #msg_time_over
        ldx #<(msg_time_over-80)
        stx rRU
        ldx #>(msg_time_over-80)
        stx rRU+1
        ; 6AFE JSR scrolled_text_addr
        jsr scrolled_text_addr
        ; 6B01 LDA #$00
        lda #<($00)
        ; 6B03 JSR print_string_body
        jsr print_string_body
        ; 6B06 CLR <round_end_flag
        stz round_end_flag
loc_6B08:
        ; 6B08 LDA death_anim_on
        lda death_anim_on
        ; 6B0B CMPA #$B0
        cmp #<($B0)
        ; 6B0D BEQ loc_6B42
        beq loc_6B42
        ; 6B0F LDX pl_body_code
        lda pl_body_code+1
        sec
        sbc #80
        sta rRX
        lda pl_body_code
        sbc #0
        sta rRX+1
        ; 6B12 LDA pl_x
        lda pl_x
        ; 6B15 LDB pl_y
        ldx pl_y
        stx rB
        ; 6B18 CLR pl_body_on
        stz pl_body_on
        ; 6B1B STA spr33C0_x
        sta spr33C0_x
        ; 6B1E STB spr33C0_y
        ldx rB
        stx spr33C0_y
        ; 6B21 STX spr33C0_code
        tax
        clc
        lda rRX
        adc #80
        sta spr33C0_code+1
        lda rRX+1
        adc #0
        sta spr33C0_code
        sax
        ; 6B24 STA popup_score_sprite
        sta popup_score_sprite
        ; 6B27 LDX pl_upper_code
        lda pl_upper_code+1
        sec
        sbc #80
        sta rRX
        lda pl_upper_code
        sbc #0
        sta rRX+1
        ; 6B2A LDA pl_upper_x
        lda pl_upper_x
        ; 6B2D LDB pl_upper_y
        ldx pl_upper_y
        stx rB
        ; 6B30 CLR pl_upper_on
        stz pl_upper_on
        ; 6B33 STA spr33E0_x
        sta spr33E0_x
        ; 6B36 STB spr33E0_y
        ldx rB
        stx spr33E0_y
        ; 6B39 STX spr33E0_code
        tax
        clc
        lda rRX
        adc #80
        sta spr33E0_code+1
        lda rRX+1
        adc #0
        sta spr33E0_code
        sax
        ; 6B3C STA popup_fx_sprite
        sta popup_fx_sprite
        ; 6B3F CLR death_anim_on
        stz death_anim_on
loc_6B42:
        ; 6B42 LDX #spr33C0_ix
        ldx #<(spr33C0_ix-80)
        stx rRX
        ldx #>(spr33C0_ix-80)
        stx rRX+1
        ; 6B45 LDA <<-$0C,X
        ldy #68
        lda (rRX),y
        ; 6B47 ADDA #$10
        clc
        adc #<($10)
        ; 6B49 STA spr33E0_x
        sta spr33E0_x
        ; 6B4C LDA <<-$0A,X
        ldy #70
        lda (rRX),y
        ; 6B4E STA spr33E0_y
        sta spr33E0_y
        ; 6B51 LDA <<$0A,X
        ldy #90
        lda (rRX),y
        ; 6B53 BNE loc_6B7D
        bne loc_6B7D
        ; 6B55 LDA #$01
        lda #<($01)
        ; 6B57 STA cram_39C3
        ldx #<(cram_39C3)
        stx rP
        ldx #>(cram_39C3)
        stx rP+1
        cly
        jsr vputP
        ; 6B5A LDA #$B0
        lda #<($B0)
        ; 6B5C STA <<9,X
        ldy #89
        sta (rRX),y
        ; 6B5E STA <<$0A,X
        ldy #90
        sta (rRX),y
        ; 6B60 LDA hurry_active
        lda hurry_active
        ; 6B63 BNE loc_6B65
        bne loc_6B65
loc_6B65:
        ; 6B65 LDU #player_anim_tbl
        ldx #<(player_anim_tbl-80)
        stx rRU
        ldx #>(player_anim_tbl-80)
        stx rRU+1
        ; 6B68 LDB #$07
        ldx #<($07)
        stx rB
        ; 6B6A LDA <<-7,X
        ldy #73
        lda (rRX),y
        ; 6B6C ANDA #$FC
        and #<($FC)
        ; 6B6E STA <<-7,X
        ldy #73
        sta (rRX),y
        ; 6B70 JSR start_anim_2sprite
        jsr start_anim_2sprite
        ; 6B73 LDA <flyby_state
        lda flyby_state
        ; 6B75 CMPA #$01
        cmp #<($01)
        ; 6B77 BNE loc_6B7D
        bne loc_6B7D
        ; 6B79 LDA #$02
        lda #<($02)
        ; 6B7B STA <flyby_state
        sta flyby_state
loc_6B7D:
        ; 6B7D LDA <stage_x2
        lda stage_x2
        ; 6B7F CMPA #$04
        cmp #<($04)
        ; 6B81 BNE loc_6B83
        bne loc_6B83
loc_6B83:
        ; 6B83 LDY #vram_3D83
        ldx #<(vram_3D83-80)
        stx rRY
        ldx #>(vram_3D83-80)
        stx rRY+1
        ; 6B87 LDB #$01
        ldx #<($01)
        stx rB
        ; 6B89 LDA <frame_count_lo
        lda frame_count_lo
        ; 6B8B ANDA #$08
        and #<($08)
        ; 6B8D BEQ loc_6B90
        beq loc_6B90
        ; 6B8F CLRB 
        stz rB
loc_6B90:
        ; 6B90 STB >-$400,Y
        ldy #80
        tax
        lda rB
        phx
        jsr vput4Y
        plx
        sax
        ; 6B94 STB >-$3E0,Y
        ldy #112
        tax
        lda rB
        phx
        jsr vput4Y
        plx
        sax
        ; 6B98 JSR step_anim_2sprite
        jsr step_anim_2sprite
        ; 6B9B DEC <<9,X
        ldy #89
        tax
        lda (rRX),y
        dec a
        sta (rRX),y
        sax
        ; 6B9D BNE loc_6BAD
        bne loc_6BAD
        ; 6B9F CLR <<$0A,X
        ldy #90
        tax
        cla
        sta (rRX),y
        sax
        ; 6BA1 CLR <<2,X
        ldy #82
        tax
        cla
        sta (rRX),y
        sax
        ; 6BA3 CLR <<3,X
        ldy #83
        tax
        cla
        sta (rRX),y
        sax
        ; 6BA5 CLR <<9,X
        ldy #89
        tax
        cla
        sta (rRX),y
        sax
        ; 6BA7 CLR <<4,X
        ldy #84
        tax
        cla
        sta (rRX),y
        sax
        ; 6BA9 CLR <<5,X
        ldy #85
        tax
        cla
        sta (rRX),y
        sax
        ; 6BAB CLR <<8,X
        ldy #88
        tax
        cla
        sta (rRX),y
        sax
loc_6BAD:
        ; 6BAD RTS 
        rts
death_lose_life:
        ; 6BAE LDA #$30
        lda #<($30)
        ; 6BB0 STA <state_timer
        sta state_timer
        ; 6BB2 DEC <lives
        dec lives
        ; 6BB4 BNE loc_6BDA
        bne loc_6BDA
        ; 6BB6 CLR <intro_done
        stz intro_done
        ; 6BB8 LDA #$FE
        lda #<($FE)
        ; 6BBA STA <state_timer
        sta state_timer
        ; 6BBC JSR snd_music_04
        jsr snd_music_04
        ; 6BBF LDU #msg_game_over_life
        ldx #<(msg_game_over_life-80)
        stx rRU
        ldx #>(msg_game_over_life-80)
        stx rRU+1
        ; 6BC2 BSR scrolled_addr_row60
        jsr scrolled_addr_row60
        ; 6BC4 LDA #$00
        lda #<($00)
        ; 6BC6 JSR print_string_body
        jsr print_string_body
        ; 6BC9 LDU #msg_player_one_life
        ldx #<(msg_player_one_life-80)
        stx rRU
        ldx #>(msg_player_one_life-80)
        stx rRU+1
        ; 6BCC TST <cur_player
        ldx cur_player
        ; 6BCE BEQ loc_6BD3
        beq loc_6BD3
        ; 6BD0 LDU #msg_player_two_life
        ldx #<(msg_player_two_life-80)
        stx rRU
        ldx #>(msg_player_two_life-80)
        stx rRU+1
loc_6BD3:
        ; 6BD3 BSR scrolled_addr_row60
        jsr scrolled_addr_row60
        ; 6BD5 LDA #$00
        lda #<($00)
        ; 6BD7 JSR print_string_body
        jsr print_string_body
loc_6BDA:
        ; 6BDA INC <sub_phase
        inc sub_phase
        ; 6BDC RTS 
        rts
scrolled_addr_row60:
        ; 6BDD LDX #vram_3F60
        ldx #<(vram_3F60-80)
        stx rRX
        ldx #>(vram_3F60-80)
        stx rRX+1
scrolled_text_addr:
        ; 6BE0 LDA <camera_x_lo
        lda camera_x_lo
        ; 6BE2 LSRA 
        lsr a
        ; 6BE3 LSRA 
        lsr a
        ; 6BE4 LSRA 
        lsr a
        ; 6BE5 LDB #$20
        ldx #<($20)
        stx rB
        ; 6BE7 MUL 
        jsr mul8
        ; 6BE8 COMA 
        eor #$FF
        ; 6BE9 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 6BEA ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
        ; 6BED LEAX D,X
        tax
        clc
        lda rB
        adc rRX
        sta rRX
        txa
        adc rRX+1
        sta rRX+1
        ; 6BEF CMPX #$3C00
        ldx rRX+1
        cpx #>($3C00-80)
        bne L37_
        ldx rRX
        cpx #<($3C00-80)
L37_:
        ; 6BF2 BCC loc_6BF8
        bcs loc_6BF8
        ; 6BF4 LEAX >$400,X
        tax
        clc
        lda rRX
        adc #<(1024)
        sta rRX
        lda rRX+1
        adc #>(1024)
        sta rRX+1
        txa
loc_6BF8:
        ; 6BF8 LDB ,U+
        ldy #80
        lda (rRU),y
        sta rB
        inc rRU
        bne L39_
        inc rRU+1
L39_:
        ; 6BFA ABX 
        tax
        clc
        lda rRX
        adc rB
        sta rRX
        bcc L40_
        inc rRX+1
L40_:
        txa
        ; 6BFB RTS 
        rts
death_wait_end:
        ; 6BFC DEC <state_timer
        dec state_timer
        ; 6BFE BNE loc_6C0B
        bne loc_6C0B
        ; 6C00 JSR snd_stop_all
        jsr snd_stop_all
        ; 6C03 BSR clear_work_ram
        jsr clear_work_ram
        ; 6C05 INC <sub_state
        inc sub_state
        ; 6C07 CLR <sub_phase
        stz sub_phase
        ; 6C09 CLR <sub_step
        stz sub_step
loc_6C0B:
        ; 6C0B RTS 
        rts
clear_work_ram:
        ; 6C0C LDX #work_vars
        ldx #<(work_vars-80)
        stx rRX
        ldx #>(work_vars-80)
        stx rRX+1
        ; 6C0F LDU #$0000
        ldx #<($0000-80)
        stx rRU
        ldx #>($0000-80)
        stx rRU+1
loc_6C12:
        ; 6C12 STU ,X++
        ldy #81
        tax
        clc
        lda rRU
        adc #80
        sta (rRX),y
        dey
        lda rRU+1
        adc #0
        sta (rRX),y
        sax
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L41_
        inc rRX+1
L41_:
        txa
        ; 6C14 CMPX #$3400
        ldx rRX+1
        cpx #>($3400-80)
        bne L42_
        ldx rRX
        cpx #<($3400-80)
L42_:
        ; 6C17 BCS loc_6C12
        bcc loc_6C12
        ; 6C19 RTS 
        rts
game_after_death:
        ; 6C1A LDA <sub_phase
        lda sub_phase
        ; 6C1C LSLA 
        asl a
        ; 6C1D LDY #game_over_tbl
        ldx #<(game_over_tbl-80)
        stx rRY
        ldx #>(game_over_tbl-80)
        stx rRY+1
        ; 6C21 JMP [A,Y]
        clc
        adc #80
        tay
        lda (rRY),y
        sta rJ+1
        iny
        lda (rRY),y
        sta rJ
        jmp (rJ+$2000)
gameover_check_lives:
        ; 6C23 TST <lives
        ldx lives
        ; 6C25 LBNE next_turn_or_end
        jne next_turn_or_end
        ; 6C29 TST <two_player_game
        ldx two_player_game
        ; 6C2B BEQ loc_6C3A
        beq loc_6C3A
        ; 6C2D LDD #$0100
        stz rB
        lda #>($0100)
        ; 6C30 TST <cur_player
        ldx cur_player
        ; 6C32 BEQ loc_6C37
        beq loc_6C37
        ; 6C34 LDD #$0101
        ldx #<($0101)
        stx rB
        lda #>($0101)
loc_6C37:
        ; 6C37 JSR post_task
        jsr post_task
loc_6C3A:
        ; 6C3A INC <sub_phase
        inc sub_phase
        ; 6C3C CLR <sub_step
        stz sub_step
        ; 6C3E RTS 
        rts
gameover_clear_screen:
        ; 6C3F LDU #enemy1_upper
        ldx #<(enemy1_upper-80)
        stx rRU
        ldx #>(enemy1_upper-80)
        stx rRU+1
        ; 6C42 LDD #$000B
        ldx #<($000B)
        stx rB
        lda #>($000B)
loc_6C45:
        ; 6C45 STA ,U+
        ldy #80
        sta (rRU),y
        inc rRU
        bne L43_
        inc rRU+1
L43_:
        ; 6C47 DECB 
        dec rB
        ; 6C48 BNE loc_6C45
        bne loc_6C45
        ; 6C4A INC <screen_busy
        inc screen_busy
        ; 6C4C INC <sub_phase
        inc sub_phase
        ; 6C4E LDD #$0000
        stz rB
        lda #>($0000)
        ; 6C51 JMP post_task
        jmp post_task
check_high_score:
        ; 6C54 TST <screen_busy
        ldx screen_busy
        ; 6C56 BNE loc_6CD3
        jne loc_6CD3
        ; 6C58 LDA #$05
        lda #<($05)
        ; 6C5A STA IO_PALBANK
        sta pal_bank
        ; 6C5D LDD #$07A0
        ldx #<($07A0)
        stx rB
        lda #>($07A0)
        ; 6C60 STD enemy1_upper_state
        sta enemy1_upper_state
        ldx rB
        stx enemy1_upper_state+1
        ; 6C63 CLR initial_index
        stz initial_index
        ; 6C66 LDA #$08
        lda #<($08)
        ; 6C68 STA enemy1_upper
        sta enemy1_upper
        ; 6C6B STA rank_slots_left
        sta rank_slots_left
        ; 6C6E LDU #ranking_first_score
        ldx #<(ranking_first_score-80)
        stx rRU
        ldx #>(ranking_first_score-80)
        stx rRU+1
        ; 6C71 LDX #score
        ldx #<(score-80)
        stx rRX
        ldx #>(score-80)
        stx rRX+1
loc_6C74:
        ; 6C74 LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 6C76 SUBD ,U
        ldy #81
        tax
        sec
        lda rB
        sbc (rRU),y
        sta rB
        txa
        dey
        sbc (rRU),y
        tax
        ora rB
        sax
        ; 6C78 BCS loc_6C82
        bcc loc_6C82
        ; 6C7A BHI loc_6C91
        beq L44_
        bcs loc_6C91
L44_:
        ; 6C7C LDD <<2,X
        ldy #83
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 6C7E SUBD <<2,U
        ldy #83
        tax
        sec
        lda rB
        sbc (rRU),y
        txa
        dey
        sbc (rRU),y
        ; 6C80 BCC loc_6C91
        bcs loc_6C91
loc_6C82:
        ; 6C82 LEAU <<8,U
        tax
        clc
        lda rRU
        adc #8
        sta rRU
        bcc L45_
        inc rRU+1
L45_:
        txa
        ; 6C84 DEC rank_slots_left
        dec rank_slots_left
        ; 6C87 BNE loc_6C74
        bne loc_6C74
        ; 6C89 INC <sub_phase
        inc sub_phase
        ; 6C8B INC <sub_phase
        inc sub_phase
        ; 6C8D INC <sub_phase
        inc sub_phase
        ; 6C8F BRA loc_6CD3
        jmp loc_6CD3
loc_6C91:
        ; 6C91 LEAU <<-4,U
        tax
        sec
        lda rRU
        sbc #4
        sta rRU
        bcs L46_
        dec rRU+1
L46_:
        txa
        ; 6C93 STU initials_ptr
        clc
        lda rRU
        adc #80
        sta initials_ptr+1
        lda rRU+1
        adc #0
        sta initials_ptr
        ; 6C96 CMPU #$2B38
        ldx rRU+1
        cpx #>($2B38-80)
        bne L47_
        ldx rRU
        cpx #<($2B38-80)
L47_:
        ; 6C9A BEQ loc_6CAA
        beq loc_6CAA
        ; 6C9C LDY #ranking_table_last
        ldx #<(ranking_table_last-80)
        stx rRY
        ldx #>(ranking_table_last-80)
        stx rRY+1
loc_6CA0:
        ; 6CA0 LDA ,-Y
        ldx rRY
        bne L48_
        dec rRY+1
L48_:
        dec rRY
        ldy #80
        lda (rRY),y
        ; 6CA2 STA <<8,Y
        ldy #88
        sta (rRY),y
        ; 6CA4 CMPY initials_ptr
        pha
        clc
        lda rRY
        adc #80
        sta rT
        lda rRY+1
        adc #0
        cmp initials_ptr
        bne L49_
        lda rT
        cmp initials_ptr+1
L49_:
        php
        plx
        pla
        phx
        plp
        ; 6CA8 BHI loc_6CA0
        beq L50_
        bcs loc_6CA0
L50_:
loc_6CAA:
        ; 6CAA LDD #$1111
        ldx #<($1111)
        stx rB
        lda #>($1111)
        ; 6CAD STD ,U++
        ldy #80
        sta (rRU),y
        iny
        tax
        lda rB
        sta (rRU),y
        sax
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L51_
        inc rRU+1
L51_:
        txa
        ; 6CAF STA ,U+
        ldy #80
        sta (rRU),y
        inc rRU
        bne L52_
        inc rRU+1
L52_:
        ; 6CB1 LDB <loop_count
        ldx loop_count
        stx rB
        ; 6CB3 LDA #$05
        lda #<($05)
        ; 6CB5 MUL 
        jsr mul8
        ; 6CB6 ADDB <stage_in_loop
        lda rB
        clc
        adc stage_in_loop
        sta rB
        ; 6CB8 STB ,U+
        ldy #80
        lda rB
        sta (rRU),y
        inc rRU
        bne L53_
        inc rRU+1
L53_:
        ; 6CBA LDD ,X++
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        tax
        clc
        lda rRX
        adc #2
        sta rRX
        bcc L54_
        inc rRX+1
L54_:
        txa
        ; 6CBC STD ,U++
        ldy #80
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L55_
        inc rRU+1
L55_:
        txa
        ; 6CBE LDD ,X
        ldy #81
        lda (rRX),y
        sta rB
        dey
        lda (rRX),y
        ; 6CC0 STD ,U
        ldy #80
        sta (rRU),y
        iny
        lda rB
        sta (rRU),y
        ; 6CC2 JSR snd_music_0d
        jsr snd_music_0d
        ; 6CC5 INC <sub_phase
        inc sub_phase
        ; 6CC7 CLR entry_frames
        stz entry_frames
        ; 6CCA CLR entry_seconds
        stz entry_seconds
        ; 6CCD LDD #$0D00
        stz rB
        lda #>($0D00)
        ; 6CD0 JMP post_task
        jmp post_task
loc_6CD3:
        ; 6CD3 RTS 
        rts
enter_initials:
        ; 6CD4 INC entry_frames
        inc entry_frames
        ; 6CD7 LDA entry_frames
        lda entry_frames
        ; 6CDA CMPA #$01
        cmp #<($01)
        ; 6CDC BNE loc_6CE2
        bne loc_6CE2
        ; 6CDE PSHS B,A
        ldx rB
        phx
        pha
        ; 6CE0 PULS A,B
        pla
        plx
        stx rB
loc_6CE2:
        ; 6CE2 CMPA #$3C
        cmp #<($3C)
        ; 6CE4 BCS loc_6CF8
        bcc loc_6CF8
        ; 6CE6 CLR entry_frames
        stz entry_frames
        ; 6CE9 INC entry_seconds
        inc entry_seconds
        ; 6CEC LDA entry_seconds
        lda entry_seconds
        ; 6CEF CMPA #$1E
        cmp #<($1E)
        ; 6CF1 BCS loc_6CF8
        bcc loc_6CF8
        ; 6CF3 LDA #$02
        lda #<($02)
        ; 6CF5 LBRA loc_6DA7
        jmp loc_6DA7
loc_6CF8:
        ; 6CF8 JSR read_player_input
        jsr read_player_input
        ; 6CFB LDA <in_system_old
        lda in_system_old
        ; 6CFD COMA 
        eor #$FF
        ; 6CFE ANDA <in_system
        and in_system
        ; 6D00 ANDA #$18
        and #<($18)
        ; 6D02 LBNE loc_6DB0
        jne loc_6DB0
        ; 6D06 LDA rank_slots_left
        lda rank_slots_left
        ; 6D09 DECA 
        dec a
        ; 6D0A LSLA 
        asl a
        ; 6D0B NEGA 
        eor #$FF
        inc a
        ; 6D0C LDU #vram_3E79
        ldx #<(vram_3E79-80)
        stx rRU
        ldx #>(vram_3E79-80)
        stx rRU+1
        ; 6D0F LEAU A,U
        clx
        ora #0
        bpl L56_
        dex
L56_:
        clc
        adc rRU
        sta rRU
        txa
        adc rRU+1
        sta rRU+1
        ; 6D11 LDA initial_index
        lda initial_index
        ; 6D14 LDB #$20
        ldx #<($20)
        stx rB
        ; 6D16 MUL 
        jsr mul8
        ; 6D17 COMA 
        eor #$FF
        ; 6D18 COMB 
        tax
        lda rB
        eor #$FF
        sta rB
        sax
        ; 6D19 ADDD #$0001
        tax
        clc
        lda rB
        adc #<($0001)
        sta rB
        txa
        adc #>($0001)
        ; 6D1C LEAU D,U
        tax
        clc
        lda rB
        adc rRU
        sta rRU
        txa
        adc rRU+1
        sta rRU+1
        ; 6D1E LDA initial_repeat_count
        lda initial_repeat_count
        ; 6D21 INC initial_repeat_count
        inc initial_repeat_count
        ; 6D24 ANDA #$0F
        and #<($0F)
        ; 6D26 CMPA #$0F
        cmp #<($0F)
        ; 6D28 BNE loc_6D67
        bne loc_6D67
        ; 6D2A LDA ,U
        ldy #80
        lda (rRU),y
        ; 6D2C LDB <ctrl_play
        ldx ctrl_play
        stx rB
        ; 6D2E BITB #$02
        tax
        lda rB
        and #<($02)
        sax
        ; 6D30 BNE loc_6D38
        bne loc_6D38
        ; 6D32 BITB #$01
        tax
        lda rB
        and #<($01)
        sax
        ; 6D34 BNE loc_6D41
        bne loc_6D41
        ; 6D36 BRA loc_6D4A
        bra loc_6D4A
loc_6D38:
        ; 6D38 INCA 
        inc a
        ; 6D39 CMPA #$2D
        cmp #<($2D)
        ; 6D3B BNE loc_6D48
        bne loc_6D48
        ; 6D3D LDA #$11
        lda #<($11)
        ; 6D3F BRA loc_6D48
        bra loc_6D48
loc_6D41:
        ; 6D41 DECA 
        dec a
        ; 6D42 CMPA #$10
        cmp #<($10)
        ; 6D44 BNE loc_6D48
        bne loc_6D48
        ; 6D46 LDA #$2C
        lda #<($2C)
loc_6D48:
        ; 6D48 STA ,U
        ldy #80
        jsr vputU
loc_6D4A:
        ; 6D4A LDB >-$400,U
        tax
        clc
        lda rRU
        adc #<(-1024+80)
        sta rP
        lda rRU+1
        adc #>(-1024+80)
        sta rP+1
        txa
        ldy #0
        lda (rP),y
        sta rB
        ; 6D4E EORB #$02
        lda rB
        eor #<($02)
        sta rB
        ; 6D50 LDA initial_index
        lda initial_index
        ; 6D53 CMPA #$01
        cmp #<($01)
        ; 6D55 BEQ loc_6D5F
        beq loc_6D5F
        ; 6D57 CMPA #$02
        cmp #<($02)
        ; 6D59 BEQ loc_6D63
        beq loc_6D63
        ; 6D5B STB >-$440,U
        ldy #16
        tax
        lda rB
        phx
        jsr vput4U
        plx
        sax
loc_6D5F:
        ; 6D5F STB >-$420,U
        ldy #48
        tax
        lda rB
        phx
        jsr vput4U
        plx
        sax
loc_6D63:
        ; 6D63 STB >-$400,U
        ldy #80
        tax
        lda rB
        phx
        jsr vput4U
        plx
        sax
loc_6D67:
        ; 6D67 LDA <ctrl_play_old
        lda ctrl_play_old
        ; 6D69 COMA 
        eor #$FF
        ; 6D6A ANDA <ctrl_play
        and ctrl_play
        ; 6D6C ANDA #$10
        and #<($10)
        ; 6D6E BEQ loc_6DAF
        beq loc_6DAF
        ; 6D70 PSHS U
        ldx rRU
        phx
        ldx rRU+1
        phx
        ; 6D72 JSR snd_sfx_04
        jsr snd_sfx_04
        ; 6D75 PULS U
        plx
        stx rRU+1
        plx
        stx rRU
        ; 6D77 CLR entry_seconds
        stz entry_seconds
        ; 6D7A LDA >-$5A0,U
        tax
        clc
        lda rRU
        adc #<(-1440+80)
        sta rP
        lda rRU+1
        adc #>(-1440+80)
        sta rP+1
        txa
        ldy #0
        lda (rP),y
        ; 6D7E STA >-$400,U
        ldy #80
        jsr vput4U
        ; 6D82 LDA ,U
        ldy #80
        lda (rRU),y
        ; 6D84 LDU initials_ptr
        tax
        lda initials_ptr+1
        sec
        sbc #80
        sta rRU
        lda initials_ptr
        sbc #0
        sta rRU+1
        sax
        ; 6D87 STA ,U
        ldy #80
        jsr vputU
        ; 6D89 LEAU <<1,U
        inc rRU
        bne L57_
        inc rRU+1
L57_:
        ; 6D8B STU initials_ptr
        clc
        lda rRU
        adc #80
        sta initials_ptr+1
        lda rRU+1
        adc #0
        sta initials_ptr
        ; 6D8E INC initial_index
        inc initial_index
        ; 6D91 LDA initial_index
        lda initial_index
        ; 6D94 CMPA #$03
        cmp #<($03)
        ; 6D96 BNE loc_6DAF
        bne loc_6DAF
        ; 6D98 LDA <two_player_game
        lda two_player_game
        ; 6D9A BEQ loc_6DA5
        beq loc_6DA5
        ; 6D9C LDA other_player_data
        lda other_player_data
        ; 6D9F BEQ loc_6DA5
        beq loc_6DA5
        ; 6DA1 LDA #$02
        lda #<($02)
        ; 6DA3 BRA loc_6DA7
        bra loc_6DA7
loc_6DA5:
        ; 6DA5 LDA #$02
        lda #<($02)
loc_6DA7:
        ; 6DA7 STA entry_seconds
        sta entry_seconds
        ; 6DAA CLR entry_frames
        stz entry_frames
        ; 6DAD INC <sub_phase
        inc sub_phase
loc_6DAF:
        ; 6DAF RTS 
        rts
loc_6DB0:
        ; 6DB0 INC <sub_phase
        inc sub_phase
        ; 6DB2 INC <sub_phase
        inc sub_phase
        ; 6DB4 JMP snd_stop_all
        jmp snd_stop_all
entry_hold:
        ; 6DB7 JSR read_player_input
        jsr read_player_input
        ; 6DBA LDA <in_system_old
        lda in_system_old
        ; 6DBC COMA 
        eor #$FF
        ; 6DBD ANDA <in_system
        and in_system
        ; 6DBF ANDA #$18
        and #<($18)
        ; 6DC1 LBNE loc_6DD7
        bne loc_6DD7
        ; 6DC5 INC entry_frames
        inc entry_frames
        ; 6DC8 LDA entry_frames
        lda entry_frames
        ; 6DCB CMPA #$3C
        cmp #<($3C)
        ; 6DCD BCS loc_6DE2
        bcc loc_6DE2
        ; 6DCF CLR entry_frames
        stz entry_frames
        ; 6DD2 DEC entry_seconds
        dec entry_seconds
        ; 6DD5 BNE loc_6DE2
        bne loc_6DE2
loc_6DD7:
        ; 6DD7 CLR entry_frames
        stz entry_frames
        ; 6DDA CLR entry_seconds
        stz entry_seconds
        ; 6DDD INC <sub_phase
        inc sub_phase
        ; 6DDF JSR snd_stop_all
        jsr snd_stop_all
loc_6DE2:
        ; 6DE2 RTS 
        rts
next_turn_or_end:
        ; 6DE3 JSR clear_work_ram
        jsr clear_work_ram
        ; 6DE6 JSR get_sprite_flip
        jsr get_sprite_flip
        ; 6DE9 JSR build_sprite_buffer
        jsr build_sprite_buffer
        ; 6DEC TST <two_player_game
        ldx two_player_game
        ; 6DEE BEQ loc_6DF9
        beq loc_6DF9
        ; 6DF0 TST <game_active
        ldx game_active
        ; 6DF2 BEQ loc_6DF9
        beq loc_6DF9
        ; 6DF4 TST other_player_data
        ldx other_player_data
        ; 6DF7 BNE switch_player
        bne switch_player
loc_6DF9:
        ; 6DF9 CLR <sub_phase
        stz sub_phase
        ; 6DFB CLR <sub_step
        stz sub_step
        ; 6DFD TST <lives
        ldx lives
        ; 6DFF BNE loc_6E14
        bne loc_6E14
        ; 6E01 CLR <game_active
        stz game_active
        ; 6E03 TST <cur_player
        ldx cur_player
        ; 6E05 BEQ loc_6E09
        beq loc_6E09
        ; 6E07 BSR swap_player_data
        jsr swap_player_data
loc_6E09:
        ; 6E09 BSR clear_player_data
        jsr clear_player_data
        ; 6E0B CLR <cur_player
        stz cur_player
        ; 6E0D LDA #$01
        lda #<($01)
        ; 6E0F STA <main_state
        sta main_state
        ; 6E11 CLR <sub_state
        stz sub_state
        ; 6E13 RTS 
        rts
loc_6E14:
        ; 6E14 LDA #$01
        lda #<($01)
        ; 6E16 STA <sub_state
        sta sub_state
        ; 6E18 RTS 
        rts
clear_player_data:
        ; 6E19 CLRB 
        stz rB
        ; 6E1A LDA #$09
        lda #<($09)
        ; 6E1C LDX #lives
        ldx #<(lives-80)
        stx rRX
        ldx #>(lives-80)
        stx rRX+1
        ; 6E1F LDY #other_player_data
        ldx #<(other_player_data-80)
        stx rRY
        ldx #>(other_player_data-80)
        stx rRY+1
        ; 6E23 BSR fill_two_buffers
        jsr fill_two_buffers
        ; 6E25 LDA #$33
        lda #<($33)
        ; 6E27 LDX #stage_timer
        ldx #<(stage_timer-80)
        stx rRX
        ldx #>(stage_timer-80)
        stx rRX+1
        ; 6E2A LDY #other_stage_timer
        ldx #<(other_stage_timer-80)
        stx rRY
        ldx #>(other_stage_timer-80)
        stx rRY+1
fill_two_buffers:
        ; 6E2E STB ,X+
        ldy #80
        tax
        lda rB
        sta (rRX),y
        sax
        inc rRX
        bne L58_
        inc rRX+1
L58_:
        ; 6E30 STB ,Y+
        ldy #80
        tax
        lda rB
        sta (rRY),y
        sax
        inc rRY
        bne L59_
        inc rRY+1
L59_:
        ; 6E32 DECA 
        dec a
        ; 6E33 BNE fill_two_buffers
        bne fill_two_buffers
        ; 6E35 RTS 
        rts
switch_player:
        ; 6E36 JSR swap_player_data
        jsr swap_player_data
        ; 6E39 LDA <cur_player
        lda cur_player
        ; 6E3B INCA 
        inc a
        ; 6E3C ANDA #$01
        and #<($01)
        ; 6E3E STA <cur_player
        sta cur_player
        ; 6E40 LDA #$01
        lda #<($01)
        ; 6E42 STA <sub_state
        sta sub_state
        ; 6E44 CLR <sub_phase
        stz sub_phase
        ; 6E46 CLR <sub_step
        stz sub_step
        ; 6E48 RTS 
        rts
read_player_input:
        ; 6E7B TST <game_active
        ldx game_active
        ; 6E7D BEQ demo_input_playback
        beq demo_input_playback
        ; 6E7F LDA <ctrl_play
        lda ctrl_play
        ; 6E81 STA <ctrl_play_old
        sta ctrl_play_old
        ; 6E83 LDA <dsw3
        lda dsw3
        ; 6E85 ANDA #$02
        and #<($02)
        ; 6E87 BNE loc_6E8D
        bne loc_6E8D
        ; 6E89 TST <cocktail_flag
        ldx cocktail_flag
        ; 6E8B BEQ loc_6E91
        beq loc_6E91
loc_6E8D:
        ; 6E8D TST <cur_player
        ldx cur_player
        ; 6E8F BNE loc_6E96
        bne loc_6E96
loc_6E91:
        ; 6E91 LDA <in_p1
        lda in_p1
        ; 6E93 STA <ctrl_play
        sta ctrl_play
        ; 6E95 RTS 
        rts
loc_6E96:
        ; 6E96 LDA <in_p2
        lda in_p2
        ; 6E98 STA <ctrl_play
        sta ctrl_play
        ; 6E9A RTS 
        rts
demo_input_playback:
        ; 6E9B LDA <ctrl_play
        lda ctrl_play
        ; 6E9D STA <ctrl_play_old
        sta ctrl_play_old
        ; 6E9F LDU <demo_input_ptr
        tax
        lda demo_input_ptr+1
        sec
        sbc #80
        sta rRU
        lda demo_input_ptr
        sbc #0
        sta rRU+1
        sax
        ; 6EA1 DEC <demo_input_timer
        dec demo_input_timer
        ; 6EA3 BNE loc_6EAD
        bne loc_6EAD
        ; 6EA5 LDD ,U++
        ldy #81
        lda (rRU),y
        sta rB
        dey
        lda (rRU),y
        tax
        clc
        lda rRU
        adc #2
        sta rRU
        bcc L60_
        inc rRU+1
L60_:
        txa
        ; 6EA7 STA <ctrl_play
        sta ctrl_play
        ; 6EA9 STB <demo_input_timer
        ldx rB
        stx demo_input_timer
        ; 6EAB STU <demo_input_ptr
        tax
        clc
        lda rRU
        adc #80
        sta demo_input_ptr+1
        lda rRU+1
        adc #0
        sta demo_input_ptr
        sax
loc_6EAD:
        ; 6EAD RTS 
        rts
