dsw_lives_tbl:
        .byte $02,$03,$05,$07
dsw_bonus_tbl:
        .byte $01,$00,$03,$00,$00,$07,$00
        .byte $01,$00,$04,$00,$00,$08,$00
        .byte $00,$00,$04,$00,$00,$00,$00
        .byte $00,$00,$05,$00,$00,$00,$00
coinage_a_tbl:
        .byte $01,$01
        .byte $01,$02
        .byte $01,$03
        .byte $01,$04
        .byte $01,$05
        .byte $01,$06
        .byte $01,$07
        .byte $02,$01
        .byte $02,$03
        .byte $02,$05
        .byte $03,$01
        .byte $03,$02
        .byte $03,$04
        .byte $04,$01
        .byte $04,$03
        .byte $01,$FF
coinage_b_tbl:
        .byte $01,$01
        .byte $01,$02
        .byte $01,$03
        .byte $01,$04
        .byte $01,$05
        .byte $01,$06
        .byte $01,$07
        .byte $02,$01
        .byte $02,$03
        .byte $02,$05
        .byte $03,$01
        .byte $03,$02
        .byte $03,$04
        .byte $04,$01
        .byte $04,$03
        .byte $FF,$00
dsw_rank_tbl:
        .byte $00,$04,$06,$0A
task_table:
        .dbyt task_clear_screen
        .dbyt task_print_string
        .dbyt task_set_text_attr
        .dbyt task_set_digit_attr
        .dbyt task_add_score
        .dbyt task_reset_score
        .dbyt task_draw_score
        .dbyt task7_stray_terminator
        .dbyt task_draw_stage
        .dbyt task_draw_lives
        .dbyt task_draw_credits
        .dbyt task_draw_lives
        .dbyt task_draw_step_number
        .dbyt task_draw_ranking
        .dbyt task_draw_bonus_info
default_hiscores:
        .byte $1D,$2C,$1F,$01,$00,$02,$58,$00
        .byte $23,$2C,$1F,$01,$00,$02,$22,$00
        .byte $1D,$2C,$1F,$00,$00,$01,$95,$00
        .byte $1D,$2C,$1E,$00,$00,$01,$38,$00
        .byte $23,$2C,$22,$00,$00,$01,$30,$00
        .byte $29,$2C,$18,$00,$00,$01,$20,$00
        .byte $1E,$2C,$1B,$00,$00,$01,$10,$00
        .byte $29,$2C,$1F,$00,$00,$01,$00,$00
main_state_tbl:
        .dbyt state_init
        .dbyt state_attract
        .dbyt state_game
attract_state_tbl:
        .dbyt attract_init
        .dbyt attract_title
        .dbyt attract_demo
        .dbyt attract_ranking
title_step_tbl:
        .dbyt title_clear_screen
        .dbyt title_draw_logo
        .dbyt title_prompt_coin
        .dbyt title_wait_check_secret
        .dbyt title_press_start
title_logo_tiles:
        .byte $10,$10,$32,$33,$34,$35,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$89,$8A,$8B,$8C,$10,$10,$10,$10,$10,$10,$10
        .byte $10,$10,$42,$43,$44,$45,$36,$37,$38,$39,$10,$3B,$3C,$3D,$3E,$CB,$CC,$99,$9A,$9B,$9C,$9D,$9E,$9F,$C9,$10,$10,$10
        .byte $10,$10,$62,$63,$64,$65,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$DB,$DC,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$D9,$10,$10,$10
        .byte $6A,$6A,$7A,$7B,$7C,$7D,$7E,$7F,$3A,$59,$5A,$5B,$5C,$5D,$5E,$EB,$EC,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$E9,$CA,$DA,$EA
        .byte $10,$10,$10,$10,$67,$78,$79,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$8D,$8E,$8F,$10,$10,$10,$10,$10,$10
title_logo_attrs:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$00,$00,$00,$00,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$00,$00,$00
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$40,$40,$40,$00,$00,$00,$00,$00,$00
title_task_list:
        .byte $03,$00
        .byte $0E,$00
        .byte $02,$00
        .byte $01,$07
        .byte $01,$0A
        .byte $03,$00
        .byte $0A,$00
        .byte $FF
demo_step_tbl:
        .dbyt demo_clear_screen
        .dbyt demo_setup
        .dbyt game_stage_intro
        .dbyt game_round_init
        .dbyt game_play
        .dbyt game_stage_clear
        .dbyt game_death
        .dbyt demo_end
demo_input_tbl:
        .byte $00,$1F
        .byte $01,$20
        .byte $00,$1C
        .byte $04,$10
        .byte $00,$03
        .byte $10,$13
        .byte $00,$07
        .byte $02,$05
        .byte $22,$10
        .byte $02,$0E
        .byte $22,$0A
        .byte $32,$15
        .byte $02,$13
        .byte $00,$02
        .byte $01,$04
        .byte $11,$0F
        .byte $01,$22
        .byte $00,$02
        .byte $08,$1F
        .byte $00,$01
        .byte $01,$07
        .byte $11,$0C
        .byte $10,$03
        .byte $00,$02
        .byte $02,$18
        .byte $22,$12
        .byte $02,$1C
        .byte $00,$03
        .byte $10,$11
        .byte $00,$0E
        .byte $04,$11
        .byte $00,$0B
        .byte $10,$14
        .byte $00,$18
        .byte $04,$0B
        .byte $00,$1E
        .byte $08,$05
        .byte $18,$11
        .byte $08,$07
        .byte $00,$1A
        .byte $02,$09
        .byte $00,$06
        .byte $01,$03
        .byte $00,$03
        .byte $02,$11
        .byte $00,$01
        .byte $08,$1B
        .byte $00,$03
        .byte $01,$27
        .byte $11,$0F
        .byte $01,$19
        .byte $00,$02
        .byte $04,$10
        .byte $00,$16
        .byte $01,$19
        .byte $00,$02
        .byte $04,$0B
        .byte $00,$1B
        .byte $08,$1B
        .byte $00,$01
        .byte $01,$34
        .byte $00,$18
        .byte $01,$18
        .byte $00,$0B
        .byte $02,$16
        .byte $00,$03
        .byte $01,$17
        .byte $00,$20
        .byte $01,$04
        .byte $11,$0B
        .byte $10,$03
        .byte $00,$06
        .byte $02,$04
        .byte $22,$16
        .byte $02,$24
        .byte $00,$0A
        .byte $01,$0D
        .byte $00,$0B
        .byte $02,$27
        .byte $00,$10
        .byte $08,$1E
        .byte $00,$05
        .byte $01,$0D
        .byte $00,$14
        .byte $02,$3E
        .byte $00,$0E
        .byte $01,$0F
        .byte $00,$04
        .byte $02,$22
        .byte $00,$02
        .byte $04,$37
        .byte $00,$0A
        .byte $01,$54
        .byte $00,$02
        .byte $08,$1C
        .byte $00,$02
        .byte $01,$35
        .byte $00,$10
        .byte $02,$1D
        .byte $12,$07
        .byte $10,$05
        .byte $11,$06
        .byte $01,$21
        .byte $00,$2A
        .byte $01,$0E
        .byte $11,$12
        .byte $00,$0C
        .byte $02,$12
        .byte $22,$11
        .byte $02,$1D
        .byte $12,$16
        .byte $02,$01
        .byte $00,$04
        .byte $01,$0B
        .byte $00,$03
        .byte $02,$16
        .byte $00,$02
        .byte $01,$0A
        .byte $00,$24
        .byte $08,$28
        .byte $00,$05
        .byte $01,$08
        .byte $21,$08
        .byte $01,$11
        .byte $11,$11
        .byte $01,$08
        .byte $00,$05
        .byte $02,$10
        .byte $22,$09
        .byte $02,$17
        .byte $12,$13
        .byte $02,$14
        .byte $00,$19
        .byte $01,$14
        .byte $21,$0D
        .byte $01,$2E
        .byte $00,$03
        .byte $04,$21
        .byte $00,$02
        .byte $02,$08
        .byte $00,$FF
ranking_step_tbl:
        .dbyt ranking_clear_screen
        .dbyt ranking_draw
        .dbyt ranking_wait
ranking_task_list:
        .byte $02,$00
        .byte $01,$07
        .byte $01,$0A
        .byte $0D,$00
        .byte $03,$00
        .byte $0A,$00
        .byte $FF
game_step_tbl:
        .dbyt game_setup
        .dbyt game_player_change
        .dbyt game_stage_intro
        .dbyt game_round_init
        .dbyt game_play
        .dbyt game_stage_clear
        .dbyt game_death
        .dbyt game_after_death
anim_set_tbl:
        .dbyt anim_type0_tbl
        .dbyt anim_type1_tbl
        .dbyt anim_type2_tbl
        .dbyt anim_type3_tbl
        .dbyt anim_type4_tbl
        .dbyt anim_type0_tbl
        .dbyt anim_type0_tbl
        .dbyt anim_type7_tbl
        .dbyt anim_type8_tbl
        .dbyt anim_type9_tbl
        .dbyt anim_type10_tbl
        .dbyt anim_type11_tbl
        .dbyt anim_type12_tbl
        .dbyt anim_type13_tbl
        .dbyt anim_type14_tbl
        .dbyt anim_type15_tbl
game_init_tbl:
        .dbyt setup_new_game_vars
        .dbyt setup_clear_screen
        .dbyt setup_start_jingle
player_start_tbl:
        .dbyt change_clear_screen
        .dbyt change_set_orientation
        .dbyt change_done
stage_intro_tbl:
        .dbyt intro_show_start
        .dbyt intro_wait
        .dbyt intro_setup_stage
        .dbyt intro_queue_stage_draw
        .dbyt intro_wait_draw
stage_intro_task_list:
        .byte $0B,$00
        .byte $02,$00
        .byte $FF
stage_start_sound_tbl:
        .dbyt snd_music_0a
        .dbyt snd_music_0f
        .dbyt snd_music_0e
        .dbyt snd_music_0c
        .dbyt snd_music_01
stage_palette_tbl:
        .byte $04,$03,$02,$01,$00
stage_draw_task_list:
        .byte $08,$10
        .byte $0B,$00
        .byte $0C,$00
        .byte $FF
scroll_row_vram_tbl:
        .dbyt $3CE5
scroll_row_vram_next:
        .dbyt $3CC5
        .dbyt $3CA5
        .dbyt $3C85
        .dbyt $3C65
        .dbyt $3C45
        .dbyt $3C25
        .dbyt $3C05
        .dbyt $3FE5
        .dbyt $3FC5
        .dbyt $3FA5
        .dbyt $3F85
        .dbyt $3F65
        .dbyt $3F45
        .dbyt $3F25
        .dbyt $3F05
stage_clear_tbl:
        .dbyt clear_raise_difficulty
        .dbyt clear_wait_exit
        .dbyt clear_pause
        .dbyt clear_next_stage
        .dbyt clear_reset_wave
        .dbyt clear_to_intro
life_lost_tbl:
        .dbyt death_delay
        .dbyt death_wait_animation
        .dbyt death_lose_life
        .dbyt death_wait_end
msg_player_one_life:
        .byte $0E
        .byte $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$3F
msg_player_two_life:
        .byte $0E
        .byte $50,$4C,$41,$59,$45,$52,$40,$54,$57,$4F,$3F
msg_game_over_life:
        .byte $0C
        .byte $47,$41,$4D,$45,$40,$40,$4F,$56,$45,$52,$3F
msg_unused_bonus:
        .byte $0C
        .byte $42,$4F,$4E,$55,$53,$40,$31,$30,$30,$40,$3D,$40,$30,$30,$3C,$33,$32,$40,$3E,$40,$30,$30,$30,$30,$3F
msg_time_over:
        .byte $0A
        .byte $54,$49,$4D,$45,$40,$4F,$56,$45,$52,$3F
game_over_tbl:
        .dbyt gameover_check_lives
        .dbyt gameover_clear_screen
        .dbyt check_high_score
        .dbyt enter_initials
        .dbyt entry_hold
        .dbyt next_turn_or_end
msg_score_headers:
        .byte $31,$50,$3F
        .byte $48,$49,$3F
        .byte $32,$50,$3F
msg_ptr_tbl:
        .dbyt msg_player_one
        .dbyt msg_player_two
        .dbyt msg_game_over
        .dbyt msg_press_start
        .dbyt msg_one_player_only
        .dbyt msg_one_or_two_players
        .dbyt msg_deposit_coin
        .dbyt msg_logo_konami
        .dbyt msg_ram_check
        .dbyt msg_rom_check
        .dbyt msg_copyright
        .dbyt msg_start
msg_player_one:
        .dbyt vram_3E8F
        .byte $50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$45,$3F
msg_player_two:
        .dbyt vram_3E8F
        .byte $50,$4C,$41,$59,$45,$52,$40,$54,$57,$4F,$3F
msg_game_over:
        .dbyt vram_3E8D
        .byte $47,$41,$4D,$45,$40,$40,$4F,$56,$45,$52,$3F
msg_press_start:
        .dbyt vram_3E8E
        .byte $50,$52,$45,$53,$53,$40,$53,$54,$41,$52,$54,$3F
msg_one_player_only:
        .dbyt vram_3ED0
        .byte $4F,$4E,$45,$40,$50,$4C,$41,$59,$45,$52,$40,$4F,$4E,$4C,$59,$3F
msg_one_or_two_players:
        .dbyt vram_3EF0
        .byte $4F,$4E,$45,$40,$4F,$52,$40,$54,$57,$4F,$40,$50,$4C,$41,$59,$45,$52,$53,$3F
msg_deposit_coin:
        .dbyt vram_3EF1-$40
        .byte $50,$55,$53,$48,$40,$52,$55,$4E,$40,$42,$55,$54,$54,$4F,$4E,$3F
msg_logo_konami:
        .dbyt vram_3E7A
        .byte $90,$91,$40,$40,$40,$40,$96,$2F
        .dbyt vram_3E7B
        .byte $A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$3F
msg_ram_check:
        .dbyt vram_3E89
        .byte $52,$41,$4D,$40,$43,$48,$45,$43,$4B,$2F
        .dbyt vram_3EEB
        .byte $40,$40,$40,$40,$46,$31,$30,$40,$40,$4F,$4B,$2F
        .dbyt vram_3EED
        .byte $40,$40,$40,$40,$46,$31,$31,$40,$40,$4F,$4B,$2F
        .dbyt vram_3EEF
        .byte $40,$40,$40,$40,$48,$31,$32,$40,$40,$4F,$4B,$3F
msg_rom_check:
        .dbyt vram_3E89
        .byte $52,$4F,$4D,$40,$43,$48,$45,$43,$4B,$2F
        .dbyt vram_3E6B
        .byte $44,$39,$40,$40,$40,$4F,$4B,$2F
        .dbyt vram_3E6D
        .byte $44,$31,$30,$40,$40,$4F,$4B,$2F
        .dbyt vram_3E6F
        .byte $44,$31,$31,$40,$40,$4F,$4B,$3F
msg_copyright:
        .dbyt vram_3EDD-1
        .byte $3A,$40,$4B,$4F,$4E,$41,$4D,$49,$40,$31,$39,$38,$35,$3F
msg_start:
        .dbyt vram_3E4D
        .byte $53,$54,$41,$52,$54,$3F
score_value_ptr_tbl:
        .dbyt variable_points_end
        .dbyt score_end_1
        .dbyt score_end_2
        .dbyt score_end_3
        .dbyt score_end_4
        .dbyt score_end_5
        .dbyt score_end_6
        .dbyt score_end_7
        .dbyt score_end_8
        .dbyt score_end_9
        .dbyt score_end_10
        .dbyt score_clear_tbl
score_values:
        .byte $00,$00,$01,$00
score_end_1:
        .byte $00,$00,$02,$00
score_end_2:
        .byte $00,$00,$03,$00
score_end_3:
        .byte $00,$00,$04,$00
score_end_4:
        .byte $00,$00,$05,$00
score_end_5:
        .byte $00,$00,$08,$00
score_end_6:
        .byte $00,$00,$10,$00
score_end_7:
        .byte $00,$00,$20,$00
score_end_8:
        .byte $00,$00,$30,$00
score_end_9:
        .byte $00,$00,$50,$00
score_end_10:
        .byte $00,$01,$00,$00
score_clear_tbl:
        .dbyt reset_all_scores
        .dbyt reset_current_score
        .dbyt reset_other_score
        .dbyt reset_hi_score
bcd_pow2_tbl:
        .byte $00,$00,$01
        .byte $00,$00,$02
        .byte $00,$00,$04
        .byte $00,$00,$08
        .byte $00,$00,$16
        .byte $00,$00,$32
        .byte $00,$00,$64
        .byte $00,$01,$28
        .byte $00,$02,$56
        .byte $00,$05,$12
        .byte $00,$10,$24
        .byte $00,$20,$48
        .byte $00,$40,$96
        .byte $00,$81,$92
        .byte $01,$63,$84
        .byte $03,$27,$68
cmsg_ptr_tbl:
        .dbyt cmsg_credit
        .dbyt cmsg_rank_list
        .dbyt cmsg_step
        .dbyt cmsg_rank_list_3rd
        .dbyt cmsg_free_play
        .dbyt cmsg_score_ranking
        .dbyt cmsg_bonus_first
        .dbyt cmsg_bonus_every
        .dbyt cmsg_perfect
        .dbyt cmsg_bonus
cmsg_credit:
        .dbyt vram_3D9F
        .byte $00
        .byte $43,$52,$45,$44,$49,$54,$3F
cmsg_rank_list:
        .dbyt vram_3F0B
        .byte $06
        .byte $31,$53,$54,$2F
        .dbyt vram_3F0D
        .byte $0C
        .byte $32,$4E,$44,$2F
cmsg_rank_list_3rd:
        .dbyt vram_3F0F
        .byte $0E
        .byte $33,$52,$44,$2F
        .dbyt vram_3F11
        .byte $04
        .byte $34,$54,$48,$2F
        .dbyt vram_3F13
        .byte $08
        .byte $35,$54,$48,$2F
        .dbyt vram_3F15
        .byte $09
        .byte $36,$54,$48,$2F
        .dbyt vram_3F17
        .byte $02
        .byte $37,$54,$48,$2F
        .dbyt vram_3F19
        .byte $0A
        .byte $38,$54,$48,$2F
        .dbyt vram_3F29
        .byte $00
        .byte $52,$41,$4E,$4B,$40,$4E,$41,$4D,$45,$40,$40,$53,$54,$45,$50,$40,$40,$53,$43,$4F,$52,$45,$40,$3F
cmsg_step:
        .dbyt vram_3D21
        .byte $00
        .byte $53,$54,$45,$50,$3F
task7_stray_terminator:
        .byte $3F
cmsg_free_play:
        .dbyt vram_3D7F
        .byte $00
        .byte $46,$52,$45,$45,$40,$50,$4C,$41,$59,$3F
cmsg_score_ranking:
        .dbyt vram_3EA6
        .byte $0E
        .byte $53,$43,$4F,$52,$45,$40,$40,$52,$41,$4E,$4B,$49,$4E,$47,$3F
cmsg_perfect:
        .dbyt vram_3E8A
        .byte $00
        .byte $50,$45,$52,$46,$45,$43,$54,$2F
        .dbyt vram_3ECC
        .byte $0E
        .byte $42,$4F,$4E,$55,$53,$40,$40,$40,$40,$40,$40,$40,$40,$50,$54,$53,$3F
cmsg_bonus:
        .dbyt vram_3E8C
        .byte $00
        .byte $42,$4F,$4E,$55,$53,$3F
status_column_tiles:
        .byte $69,$68,$52,$51,$50,$58,$57,$56,$55
stage_tile_attr_tbl:
        .byte $40,$40,$40,$00,$00
ranking_row_tbl:
        .byte $2B,$00,$3E,$6B,$06
        .byte $2B,$08,$3E,$6D,$0C
        .byte $2B,$10,$3E,$6F,$0E
        .byte $2B,$18,$3E,$71,$04
        .byte $2B,$20,$3E,$73,$08
        .byte $2B,$28,$3E,$75,$09
        .byte $2B,$30,$3E,$77,$02
        .byte $2B,$38,$3E,$79,$0A
cmsg_bonus_every:
        .dbyt vram_3F97
        .byte $0E
        .byte $41,$4E,$44,$40,$45,$56,$45,$52,$59,$40,$42,$4F,$4E,$55,$53
        .byte $00,$00,$00,$00,$00,$00,$00,$00
        .byte $50,$54,$53,$2F
cmsg_bonus_first:
        .dbyt vram_3F94
        .byte $0E
        .byte $31,$53,$54,$40,$42,$4F,$4E,$55,$53,$40,$41,$46,$54,$45,$52
        .byte $00,$00,$00,$00,$00,$00,$00,$00
        .byte $50,$54,$53,$3F
stage_time_tbl:
        .byte $19,$1C,$1F,$22,$25,$28
stage_setup_tbl:
        .dbyt round_init_enemies
        .dbyt round_init_layout1
        .dbyt round_init_enemies
        .dbyt round_init_enemies
        .dbyt round_init_enemies
spawn_pos_tbl:
        .byte $20,$20
        .byte $20,$A0
        .byte $A0,$60
        .byte $E0,$60
        .byte $E0,$A0
respawn_bytes_tbl:
        .byte $10,$20
        .byte $F0,$A0
        .byte $10,$A0
        .byte $F0,$20
stage_door_ptr_tbl:
        .dbyt stage0_doors
        .dbyt stage1_doors
        .dbyt stage2_doors
        .dbyt stage3_doors
        .dbyt stage4_doors
stage4_doors:
        .dbyt vram_3EB8
        .byte $84,$21,$04
        .dbyt vram_3D90
        .byte $CC,$61,$04
stage3_doors:
        .dbyt vram_3EB8
        .byte $84,$21,$04
        .dbyt vram_3D78
        .byte $D4,$21,$04
stage2_doors:
        .dbyt vram_3D6D
        .byte $D4,$79,$04
        .dbyt vram_3EED
        .byte $74,$79,$04
stage1_doors:
        .dbyt vram_3E8C
        .byte $8C,$81,$04
        .dbyt vram_3DCC
        .byte $BC,$81,$04
stage0_doors:
        .dbyt vram_3ED8
        .byte $7C,$21,$04
        .dbyt vram_3D70
        .byte $D4,$61,$04
stage_flyby_code_tbl:
        .byte $7E,$5E,$53,$7F,$54
stage_event_sound_tbl:
        .dbyt snd_music_0a_tempo7
        .dbyt snd_music_0f_tempo7
        .dbyt snd_music_0e_tempo4
        .dbyt snd_music_0c_tempo7
        .dbyt snd_music_01_tempo6
item_code_tbl:
        .byte $38,$38,$39,$3A
popup_code_tbl:
        .byte $5F,$5F,$5F,$5F,$0D,$5F,$51,$5F,$5F,$5F,$5F
damage_popup_code_tbl:
        .byte $57,$57,$58,$59,$5A,$5B
clear_popup_code_tbl:
        .byte $47,$56,$46
player_state_tbl:
        .dbyt act_idle_walk
        .dbyt act_floor_up
        .dbyt act_floor_down
        .dbyt act_jump
        .dbyt act_walk_right
        .dbyt act_walk_left
        .dbyt act_kick
        .dbyt act_jump
        .dbyt act_tumble
        .dbyt act_fall
        .dbyt act_hit_stagger
player_state_alt_tbl:
        .dbyt itm_idle_walk
        .dbyt itm_floor_up
        .dbyt itm_floor_down
        .dbyt itm_jump
        .dbyt itm_walk_right
        .dbyt itm_walk_left
        .dbyt itm_swing
        .dbyt itm_jump
        .dbyt itm_tumble
        .dbyt itm_fall
        .dbyt itm_hit_stagger
player_anim_tbl:
        .dbyt player_anim_0
        .dbyt player_anim_1
        .dbyt player_anim_2
        .dbyt player_anim_3
        .dbyt player_anim_4
        .dbyt player_anim_5
        .dbyt player_anim_6
        .dbyt player_anim_7
        .dbyt player_anim_8
        .dbyt player_anim_9
        .dbyt player_anim_10
        .dbyt player_anim_11
        .dbyt player_anim_12
        .dbyt player_anim_13
player_anim_0:
        .byte $08,$80,$00,$05
        .byte $09,$80,$01,$85
        .dbyt player_anim_0
player_anim_2:
        .byte $08,$00,$00,$05
        .byte $09,$00,$01,$85
        .dbyt player_anim_2
player_anim_11:
        .byte $08,$80,$00,$05
        .byte $09,$80,$01,$85
        .dbyt player_anim_11
player_anim_12:
        .byte $08,$00,$00,$05
        .byte $09,$00,$01,$85
        .dbyt player_anim_12
player_anim_3:
        .byte $0E,$80,$06,$05
        .byte $0F,$80,$07,$85
        .dbyt player_anim_3
player_anim_1:
        .byte $0E,$80,$06,$05
        .byte $0F,$80,$07,$85
        .dbyt player_anim_1
player_anim_4:
        .byte $06,$40,$0E,$05
        .byte $2F,$80,$27,$85
        .dbyt player_anim_4
player_anim_5:
        .byte $24,$80,$05
        .byte $2C,$80,$85
        .dbyt player_anim_5
player_anim_6:
        .byte $24,$00,$04
        .byte $2C,$00,$84
        .dbyt player_anim_6
player_anim_7:
        .byte $13,$80,$14,$05
        .byte $1B,$80,$1C,$85
        .dbyt player_anim_7
player_anim_8:
        .byte $0E,$80,$0E,$05
        .byte $0C,$80,$0C,$05
        .byte $0E,$40,$0E,$05
        .byte $0C,$00,$0C,$85
        .dbyt player_anim_8
player_anim_9:
        .byte $50,$40,$50,$12
        .byte $48,$80,$48,$12
        .byte $49,$80,$49,$12
player_anim_9_loop:
        .byte $4A,$80,$4A,$08
        .byte $4B,$80,$4B,$88
        .dbyt player_anim_9_loop
player_anim_10:
        .byte $00,$80,$03
        .byte $08,$80,$03
        .byte $06,$80,$03
        .byte $08,$00,$03
        .byte $00,$00,$03
        .byte $08,$40,$03
        .byte $06,$40,$03
        .byte $08,$C0,$83
        .dbyt player_anim_10
player_anim_13:
        .byte $06,$44,$0E,$05
        .byte $2F,$84,$27,$85
        .dbyt player_anim_13
projectile_anim_dir0:
        .byte $30,$00,$06
        .byte $30,$80,$06
        .byte $30,$C0,$06
        .byte $30,$40,$86
        .dbyt projectile_anim_dir0
projectile_anim_dir1:
        .byte $30,$80,$06
        .byte $30,$00,$06
        .byte $30,$40,$06
        .byte $30,$C0,$86
        .dbyt projectile_anim_dir1
special_projectile_anim_dir0:
        .byte $23,$05,$05
        .byte $23,$86,$05
        .byte $23,$C5,$05
        .byte $23,$46,$85
        .dbyt special_projectile_anim_dir0
special_projectile_anim_dir1:
        .byte $23,$85,$05
        .byte $23,$06,$05
        .byte $23,$45,$05
        .byte $23,$C6,$85
        .dbyt special_projectile_anim_dir1
unused_anim_a:
        .byte $BB,$80,$0A
        .byte $BE,$80,$0A
        .byte $BC,$80,$9A
        .dbyt unused_anim_a
unused_anim_b:
        .byte $BB,$00,$0A
        .byte $BE,$00,$0A
        .byte $BC,$00,$9A
        .dbyt unused_anim_b
anim_type0_tbl:
        .dbyt anim_type0_0
        .dbyt anim_type0_1
        .dbyt anim_type0_2
        .dbyt anim_type0_1
        .dbyt anim_type0_4
anim_type0_0:
        .byte $89,$80,$81,$06
        .byte $8A,$80,$82,$06
        .byte $8B,$80,$83,$06
        .byte $8A,$80,$82,$86
        .dbyt anim_type0_0
anim_type0_1:
        .byte $5B,$00,$5A,$0D
        .byte $8D,$00,$85,$FF
        .dbyt anim_type0_1
anim_type0_2:
        .byte $89,$00,$81,$06
        .byte $8A,$00,$82,$06
        .byte $8B,$00,$83,$06
        .byte $8A,$00,$82,$86
        .dbyt anim_type0_2
anim_type0_4:
        .byte $8D,$00,$85,$86
        .dbyt anim_type0_4
anim_type7_tbl:
        .dbyt anim_type7_0
        .dbyt anim_type7_1
        .dbyt anim_type7_2
        .dbyt anim_type7_1
        .dbyt anim_type7_4
anim_type7_0:
        .byte $89,$81,$81,$06
        .byte $8A,$81,$82,$06
        .byte $8B,$81,$83,$06
        .byte $8A,$81,$82,$86
        .dbyt anim_type7_0
anim_type7_1:
        .byte $5B,$01,$5A,$0D
        .byte $8D,$01,$85,$FF
        .dbyt anim_type7_1
anim_type7_2:
        .byte $89,$01,$81,$06
        .byte $8A,$01,$82,$06
        .byte $8B,$01,$83,$06
        .byte $8A,$01,$82,$86
        .dbyt anim_type7_2
anim_type7_4:
        .byte $8D,$00,$85,$86
        .dbyt anim_type7_4
anim_type1_tbl:
        .dbyt anim_type1_0
        .dbyt anim_type1_0
        .dbyt anim_type1_2
        .dbyt anim_type1_2
anim_type1_0:
        .byte $8C,$80,$84,$86
        .dbyt anim_type1_0
anim_type1_2:
        .byte $8C,$00,$84,$86
        .dbyt anim_type1_2
anim_type2_tbl:
        .dbyt anim_type2_0
        .dbyt anim_type2_0
        .dbyt anim_type2_2
        .dbyt anim_type2_2
anim_type2_0:
        .byte $87,$80,$8F,$86
        .dbyt anim_type2_0
anim_type2_2:
        .byte $87,$00,$8F,$86
        .dbyt anim_type2_2
anim_type3_tbl:
        .dbyt anim_type3_0
        .dbyt anim_type3_0
        .dbyt anim_type3_2
        .dbyt anim_type3_2
anim_type3_0:
        .byte $8C,$81,$84,$86
        .dbyt anim_type3_0
anim_type3_2:
        .byte $8C,$01,$84,$86
        .dbyt anim_type3_2
anim_type4_tbl:
        .dbyt anim_type4_0
        .dbyt anim_type4_0
        .dbyt anim_type4_2
        .dbyt anim_type4_2
anim_type4_0:
        .byte $87,$81,$8F,$86
        .dbyt anim_type4_0
anim_type4_2:
        .byte $87,$01,$8F,$86
        .dbyt anim_type4_2
enemy_throw_anim_tbl:
        .dbyt enemy_throw_anim_0
        .dbyt enemy_throw_anim_1
        .dbyt enemy_throw_anim_2
        .dbyt enemy_throw_anim_3
        .dbyt enemy_throw_anim_2
enemy_throw_anim_0:
        .byte $8E,$80,$86,$0A
        .byte $99,$80,$91,$8F
        .dbyt enemy_throw_anim_0
enemy_throw_anim_1:
        .byte $8E,$00,$86,$0A
        .byte $99,$00,$91,$8F
        .dbyt enemy_throw_anim_1
enemy_throw_anim_2:
        .byte $8E,$81,$86,$0A
        .byte $99,$81,$91,$8F
        .dbyt enemy_throw_anim_2
enemy_throw_anim_3:
        .byte $8E,$01,$86,$0A
        .byte $99,$01,$91,$8F
        .dbyt enemy_throw_anim_2
boss_throw_anim_type10_tbl:
        .dbyt boss_throw_anim_type10_0
        .dbyt boss_throw_anim_type10_1
boss_throw_anim_type10_0:
        .byte $B8,$80,$B0,$B9,$B1,$0B
        .byte $A8,$80,$A0,$A9,$A1,$90
        .dbyt boss_throw_anim_type10_0
boss_throw_anim_type10_1:
        .byte $B9,$00,$B1,$B8,$B0,$0B
        .byte $A9,$00,$A1,$A8,$A0,$90
        .dbyt boss_throw_anim_type10_1
boss_throw_anim_type11_tbl:
        .dbyt boss_throw_anim_type11_0
        .dbyt boss_throw_anim_type11_1
boss_throw_anim_type11_0:
        .byte $9A,$80,$92,$9B,$93,$0B
        .byte $9E,$80,$96,$9F,$97,$90
        .dbyt boss_throw_anim_type11_0
boss_throw_anim_type11_1:
        .byte $9B,$00,$93,$9A,$92,$0B
        .byte $9F,$00,$97,$9E,$96,$90
        .dbyt boss_throw_anim_type11_1
boss_throw_anim_type12_tbl:
        .dbyt boss_throw_anim_type12_0
        .dbyt boss_throw_anim_type12_1
boss_throw_anim_type12_0:
        .byte $DA,$80,$D2,$DB,$D3,$0B
        .byte $DE,$80,$D6,$DF,$D7,$90
        .dbyt boss_throw_anim_type12_0
boss_throw_anim_type12_1:
        .byte $DB,$00,$D3,$DA,$D2,$0B
        .byte $DF,$00,$D7,$DE,$D6,$90
        .dbyt boss_throw_anim_type12_1
boss_throw_anim_type13_tbl:
        .dbyt boss_throw_anim_type13_0
        .dbyt boss_throw_anim_type13_1
boss_throw_anim_type13_0:
        .byte $FA,$80,$F2,$FB,$F3,$0B
        .byte $FE,$80,$F6,$FF,$F7,$90
        .dbyt boss_throw_anim_type13_0
boss_throw_anim_type13_1:
        .byte $FB,$00,$F3,$FA,$F2,$0B
        .byte $FF,$00,$F7,$FE,$F6,$90
        .dbyt boss_throw_anim_type13_1
boss_throw_anim_type14_tbl:
        .dbyt boss_throw_anim_type14_0
        .dbyt boss_throw_anim_type14_1
boss_throw_anim_type14_0:
        .byte $68,$80,$60,$69,$61,$0B
        .byte $7C,$80,$74,$7D,$75,$90
        .dbyt boss_throw_anim_type14_0
boss_throw_anim_type14_1:
        .byte $69,$00,$61,$68,$60,$0B
        .byte $7D,$00,$75,$7C,$74,$90
        .dbyt boss_throw_anim_type14_1
anim_type10_tbl:
        .dbyt anim_type10_0
        .dbyt anim_type10_1
        .dbyt anim_type10_2
        .dbyt anim_type10_1
anim_type10_0:
        .byte $AA,$80,$A2,$AB,$A3,$06
        .byte $AC,$80,$A4,$AD,$A5,$06
        .byte $AE,$80,$A6,$AF,$A7,$06
        .byte $AC,$80,$A4,$AD,$A5,$86
        .dbyt anim_type10_0
anim_type10_1:
        .byte $BA,$80,$B2,$BB,$B3,$86
        .dbyt anim_type10_1
anim_type10_2:
        .byte $AB,$00,$A3,$AA,$A2,$06
        .byte $AD,$00,$A5,$AC,$A4,$06
        .byte $AF,$00,$A7,$AE,$A6,$06
        .byte $AD,$00,$A5,$AC,$A4,$86
        .dbyt anim_type10_2
anim_type11_tbl:
        .dbyt anim_type11_0
        .dbyt anim_type11_1
        .dbyt anim_type11_2
        .dbyt anim_type11_1
anim_type11_0:
        .byte $CC,$80,$C4,$CD,$C5,$06
        .byte $CE,$80,$C6,$CF,$C7,$06
        .byte $D8,$80,$D0,$D9,$D1,$06
        .byte $CE,$80,$C6,$CF,$C7,$86
        .dbyt anim_type11_0
anim_type11_1:
        .byte $9C,$80,$94,$9D,$95,$86
        .dbyt anim_type11_1
anim_type11_2:
        .byte $CD,$00,$C5,$CC,$C4,$06
        .byte $CF,$00,$C7,$CE,$C6,$06
        .byte $D9,$00,$D1,$D8,$D0,$06
        .byte $CF,$00,$C7,$CE,$C6,$86
        .dbyt anim_type11_2
anim_type12_tbl:
        .dbyt anim_type12_0
        .dbyt anim_type12_1
        .dbyt anim_type12_2
        .dbyt anim_type12_1
anim_type12_0:
        .byte $EA,$80,$E2,$EB,$E3,$06
        .byte $EC,$80,$E4,$ED,$E5,$06
        .byte $EE,$80,$E6,$EF,$E7,$06
        .byte $EC,$80,$E4,$ED,$E5,$86
        .dbyt anim_type12_0
anim_type12_1:
        .byte $DC,$80,$D4,$DD,$D5,$86
        .dbyt anim_type12_1
anim_type12_2:
        .byte $EB,$00,$E3,$EA,$E2,$06
        .byte $ED,$00,$E5,$EC,$E4,$06
        .byte $EF,$00,$E7,$EE,$E6,$06
        .byte $ED,$00,$E5,$EC,$E4,$86
        .dbyt anim_type12_2
anim_type13_tbl:
        .dbyt anim_type13_0
        .dbyt anim_type13_1
        .dbyt anim_type13_2
        .dbyt anim_type13_1
anim_type13_0:
        .byte $4A,$80,$42,$4B,$43,$06
        .byte $4C,$80,$44,$4D,$45,$86
        .dbyt anim_type13_0
anim_type13_1:
        .byte $FC,$80,$F4,$FD,$F5,$86
        .dbyt anim_type13_1
anim_type13_2:
        .byte $4B,$00,$43,$4A,$42,$06
        .byte $4D,$00,$45,$4C,$44,$86
        .dbyt anim_type13_2
anim_type14_tbl:
        .dbyt anim_type14_0
        .dbyt anim_type14_1
        .dbyt anim_type14_2
        .dbyt anim_type14_1
anim_type14_0:
        .byte $78,$80,$70,$79,$71,$06
        .byte $7A,$80,$72,$7B,$73,$86
        .dbyt anim_type14_0
anim_type14_1:
        .byte $6E,$80,$66,$6F,$67,$86
        .dbyt anim_type14_1
anim_type14_2:
        .byte $79,$00,$71,$78,$70,$06
        .byte $7B,$00,$73,$7A,$72,$86
        .dbyt anim_type14_2
anim_type15_tbl:
        .dbyt anim_type15_0
        .dbyt anim_type15_1
        .dbyt anim_type15_2
        .dbyt anim_type15_1
anim_type15_0:
        .byte $CC,$80,$C4,$CD,$C5,$06
        .byte $CE,$80,$C6,$CF,$C7,$06
        .byte $D8,$80,$D0,$D9,$D1,$06
        .byte $CE,$80,$C6,$CF,$C7,$86
        .dbyt anim_type15_0
anim_type15_1:
        .byte $9C,$80,$94,$9D,$95,$86
        .dbyt anim_type15_1
anim_type15_2:
        .byte $CD,$00,$C5,$CC,$C4,$06
        .byte $CF,$00,$C7,$CE,$C6,$06
        .byte $D9,$00,$D1,$D8,$D0,$06
        .byte $CF,$00,$C7,$CE,$C6,$86
        .dbyt anim_type15_2
anim_type8_tbl:
        .dbyt anim_type8_0
        .dbyt anim_type8_0
        .dbyt anim_type8_2
        .dbyt anim_type8_0
        .dbyt anim_type8_0
anim_type8_0:
        .byte $21,$80,$06
        .byte $29,$80,$86
        .dbyt anim_type8_0
anim_type8_2:
        .byte $21,$00,$06
        .byte $29,$00,$86
        .dbyt anim_type8_2
anim_type9_tbl:
        .dbyt anim_type9_0
        .dbyt anim_type9_0
        .dbyt anim_type9_0
        .dbyt anim_type9_0
        .dbyt anim_type9_0
anim_type9_0:
        .byte $2E,$80,$03
        .byte $2E,$00,$83
        .dbyt anim_type9_0
enemy_attack_state_tbl:
        .dbyt pose_end_launch_object
        .dbyt pose_end_turn
        .dbyt pose_end_jump_kick
        .dbyt pose_end_flying_kick
enemy_attack_check_tbl:
        .dbyt attack_none
        .dbyt attack_jump_kick_level
        .dbyt attack_flying_kick
        .dbyt attack_jump_kick_any
        .dbyt attack_flying_kick
        .dbyt attack_charge
        .dbyt attack_never
enemy_air_update_tbl:
        .dbyt air_rts
        .dbyt air_jump_kick
        .dbyt air_flying_kick
        .dbyt air_jump_kick_deep
        .dbyt air_flying_kick
        .dbyt air_charge
        .dbyt air_jump_kick_alias
enemy_spin_frame_tbl:
        .dbyt spin_frame_0
        .dbyt spin_frame_1
        .dbyt spin_frame_2
        .dbyt spin_frame_3
enemy_behaviour_remap:
        .byte $00,$01,$02,$03,$04,$05,$07,$06
enemy_target_tbl:
        .dbyt target_player
        .dbyt target_route_1
        .dbyt target_route_2
        .dbyt target_route_3
        .dbyt target_route_4
        .dbyt target_route_5
        .dbyt target_beside_player_a
        .dbyt target_beside_player_b
enemy_path_1:
        .byte $50,$60
        .byte $10,$60
        .byte $10,$20
        .byte $50,$20
        .byte $A0,$60
        .byte $F0,$60
        .byte $A0,$A0
        .byte $50,$A0
        .byte $10,$A0
        .byte $50,$60
        .byte $A0,$60
        .byte $F0,$20
        .byte $A0,$20
enemy_path_2:
        .byte $A0,$60
        .byte $F0,$60
        .byte $F0,$20
        .byte $10,$20
        .byte $10,$60
        .byte $50,$60
        .byte $10,$A0
        .byte $50,$A0
        .byte $A0,$A0
        .byte $F0,$A0
enemy_path_3:
        .byte $50,$20
        .byte $A0,$20
        .byte $A0,$60
        .byte $A0,$A0
        .byte $F0,$A0
        .byte $F0,$60
        .byte $F0,$20
        .byte $A0,$60
        .byte $50,$60
        .byte $10,$20
        .byte $10,$60
        .byte $10,$A0
        .byte $50,$A0
        .byte $50,$60
enemy_path_4:
        .byte $10,$A0
        .byte $50,$A0
        .byte $A0,$A0
        .byte $F0,$A0
        .byte $10,$60
        .byte $50,$60
        .byte $A0,$60
        .byte $F0,$60
        .byte $10,$20
        .byte $F0,$20
        .byte $F0,$60
        .byte $A0,$60
        .byte $50,$60
        .byte $10,$60
enemy_path_5:
        .byte $A0,$60
        .byte $A0,$20
        .byte $F0,$20
        .byte $F0,$60
        .byte $A0,$A0
        .byte $A0,$60
        .byte $50,$A0
        .byte $50,$60
        .byte $10,$A0
        .byte $10,$60
        .byte $10,$20
        .byte $50,$60
        .byte $50,$20
enemy_vert_speed_tbl:
        .dbyt $0000,$0280,$0000,$0580
stage_tune_stub_tbl:
        .dbyt snd_music_0a
        .dbyt snd_music_0f
        .dbyt snd_music_0e
        .dbyt snd_music_0c
        .dbyt snd_music_01
boss_hit_check_tbl:
        .dbyt hitbox_body
        .dbyt hitbox_body_or_limb
        .dbyt hitbox_body
        .dbyt hitbox_wide
        .dbyt hitbox_body
        .dbyt hitbox_body_or_limb
        .dbyt hitbox_medium_wide
        .dbyt hitbox_one_side
        .dbyt hitbox_body_or_limb
        .dbyt hitbox_one_side
        .dbyt hitbox_wide
        .dbyt hitbox_one_side
        .dbyt hitbox_body_or_limb
        .dbyt hitbox_long_side
orbit_quadrant_tbl:
        .dbyt orbit_quadrant_0
        .dbyt orbit_quadrant_1
        .dbyt orbit_quadrant_2
        .dbyt orbit_quadrant_3
sine_quadrant_tbl:
        .dbyt wave_quadrant_0
        .dbyt wave_quadrant_1
        .dbyt wave_quadrant_2
        .dbyt wave_quadrant_3
difficulty_tbl:
        .byte $00,$00,$00,$FF,$00,$00,$00
        .byte $00,$06,$00,$FF,$00,$00,$00
        .byte $00,$05,$00,$FF,$00,$00,$00
        .byte $00,$07,$00,$FF,$00,$00,$00
        .byte $00,$06,$00,$FF,$00,$00,$00
        .byte $00,$07,$00,$7F,$00,$00,$00
        .byte $00,$08,$00,$3F,$00,$00,$00
        .byte $01,$09,$00,$1F,$00,$00,$00
        .byte $01,$0A,$00,$3F,$00,$00,$00
        .byte $01,$05,$00,$3F,$00,$00,$00
        .byte $02,$01,$00,$1F,$00,$00,$00
        .byte $02,$02,$00,$1F,$00,$00,$00
        .byte $02,$03,$00,$0F,$00,$00,$00
        .byte $03,$0A,$00,$0F,$00,$00,$00
        .byte $03,$06,$00,$0F,$00,$00,$00
        .byte $03,$07,$00,$0F,$00,$00,$00
        .byte $04,$08,$00,$0F,$00,$00,$00
        .byte $04,$09,$00,$0F,$00,$00,$00
        .byte $04,$0A,$00,$0F,$00,$00,$00
        .byte $05,$00,$00,$0F,$00,$00,$00
        .byte $05,$07,$00,$0F,$00,$00,$00
        .byte $05,$08,$00,$07,$00,$00,$00
        .byte $06,$09,$00,$07,$00,$00,$00
        .byte $06,$0A,$00,$07,$00,$00,$00
        .byte $06,$00,$00,$07,$00,$00,$00
        .byte $07,$07,$00,$07,$00,$00,$00
        .byte $07,$08,$00,$0F,$00,$00,$00
        .byte $07,$09,$00,$0F,$00,$00,$00
        .byte $08,$0A,$00,$07,$00,$00,$00
        .byte $08,$07,$00,$07,$00,$00,$00
        .byte $08,$08,$00,$07,$00,$00,$00
        .byte $09,$09,$00,$03,$00,$00,$00
difficulty_tbl_unused:
        .byte $09,$0A,$00,$03,$00,$00,$00
        .byte $09,$01,$00,$03,$00,$00,$00
        .byte $09,$0A,$00,$03,$00,$00,$00
        .byte $09,$0A,$00,$03,$00,$00,$00
formation_behaviour_tbl:
        .byte $01,$01,$00,$01,$00,$01,$01,$0F
        .byte $01,$01,$00,$00,$01,$01,$01,$0F
        .byte $01,$01,$00,$01,$00,$01,$01,$0F
        .byte $01,$01,$00,$01,$00,$01,$01,$0F
        .byte $01,$01,$00,$01,$00,$01,$01,$0F
        .byte $02,$01,$00,$01,$00,$01,$00,$0F
        .byte $02,$01,$00,$01,$00,$01,$00,$0F
        .byte $02,$01,$00,$01,$00,$01,$00,$0F
        .byte $02,$01,$00,$00,$01,$01,$01,$0F
        .byte $02,$01,$00,$00,$01,$01,$01,$0F
formation_attack_tbl:
        .byte $05,$00,$00,$00,$00,$00,$0F
        .byte $00,$05,$00,$00,$00,$00,$0F
        .byte $00,$00,$05,$00,$00,$00,$0F
        .byte $00,$00,$00,$05,$00,$00,$0F
        .byte $00,$00,$00,$00,$05,$00,$0F
        .byte $00,$00,$00,$00,$00,$05,$0F
        .byte $03,$00,$00,$00,$00,$02,$0F
        .byte $01,$02,$00,$00,$00,$02,$0F
        .byte $00,$03,$00,$00,$00,$02,$0F
        .byte $00,$01,$02,$00,$01,$01,$0F
        .byte $00,$02,$03,$00,$01,$00,$0F
        .byte $00,$00,$00,$00,$00,$00,$0F
        .byte $00,$00,$00,$00,$00,$00,$0F
        .byte $00,$00,$00,$00,$00,$00,$0F
        .byte $00,$00,$00,$00,$00,$00,$0F
        .byte $00,$00,$00,$00,$00,$00,$0F
enemy_walk_speed_tbl:
        .dbyt $0090,$00A0,$00B0,$00C0,$00B0,$00B0,$00C0,$00D0
        .dbyt $00F0,$00C0,$00D0,$00E0,$00F0,$0100,$00B0,$00C0
        .dbyt $00D0,$00E0,$0100,$0100,$0110,$0120,$0130,$0140
        .dbyt $0140,$0140,$0140,$0140,$0140,$0150,$0160,$0170
enemy_walk_speed_unused:
        .dbyt $0180,$0190,$01A0,$01B0
attack_rate_mask_tbl:
        .byte $FF,$FF,$7F,$7F,$3F,$7F,$3F,$3F,$1F,$1F,$3F,$3F,$3F,$1F,$1F,$3F
        .byte $1F,$1F,$1F,$0F,$3F,$1F,$0F,$1F,$0F,$0F,$0F,$07,$07,$07,$07,$03
boss_state_tbl:
        .dbyt boss_idle
        .dbyt boss_st_approach
        .dbyt boss_st_dodge
        .dbyt boss_st_strike_a
        .dbyt boss_st_jump_up
        .dbyt boss_st_jump_kick
        .dbyt boss_st_strike_b
        .dbyt boss_idle
        .dbyt boss_st_defeated
        .dbyt boss_st_weapon_a
        .dbyt boss_st_long_jump
        .dbyt boss_st_weapon_b
boss_st1_step_tbl:
        .dbyt approach_init
        .dbyt approach_walk
        .dbyt approach_recover
boss_st2_step_tbl:
        .dbyt dodge_init
        .dbyt dodge_move
boss_st3_step_tbl:
        .dbyt strike_a_init
        .dbyt strike_a_wait
boss_st4_step_tbl:
        .dbyt boss_jump_init
        .dbyt boss_jump_fall
boss_st5_step_tbl:
        .dbyt jump_kick_init
        .dbyt jump_kick_fly
boss_st6_step_tbl:
        .dbyt strike_b_init
        .dbyt strike_b_wait
boss_st7_step_tbl:
        .dbyt hurt_init
        .dbyt hurt_slide
        .dbyt hurt_shake
boss_st8_step_tbl:
        .dbyt defeated_init
        .dbyt defeated_fly
boss_st9_step_tbl:
        .dbyt weapon_a_frame0
        .dbyt weapon_a_frame1
        .dbyt weapon_a_frame2
        .dbyt weapon_a_end
boss_part_attr_tbl:
        .byte $00,$00,$00,$00,$00
boss_st9_parts:
        .byte $65,$00,$00
        .byte $76,$77,$00
        .byte $76,$2B,$77
boss_st10_step_tbl:
        .dbyt long_jump_init
        .dbyt long_jump_fly
boss_st11_step_tbl:
        .dbyt weapon_b_frame0
        .dbyt weapon_b_frame1
        .dbyt weapon_b_frame2
        .dbyt weapon_b_end
boss_st11_parts:
        .byte $4F,$00,$00
        .byte $52,$4F,$00
        .byte $52,$52,$4F
boss_pose_ptr_tbl:
        .dbyt boss_pose_set_0
        .dbyt boss_pose_set_1
        .dbyt boss_pose_set_2
        .dbyt boss_pose_set_3
        .dbyt boss_pose_set_4
boss_pose_set_0:
        .byte $B9,$B1,$B8,$B0,$33,$10
        .byte $B8,$B0,$B9,$B1,$33,$E0
        .byte $BD,$B5,$BC,$B4,$B6,$10
        .byte $BC,$B4,$BD,$B5,$B6,$E0
        .byte $BF,$33,$BE,$33,$33,$10
        .byte $BE,$33,$BF,$33,$33,$10
        .byte $A9,$A1,$A8,$A0,$33,$10
        .byte $A8,$A0,$A9,$A1,$33,$E0
        .byte $BB,$B3,$BA,$B2,$33,$10
        .byte $BA,$B2,$BB,$B3,$33,$E0
boss_pose_set_1:
        .byte $9B,$93,$9A,$92,$33,$10
        .byte $9A,$92,$9B,$93,$33,$E0
        .byte $C9,$C1,$C8,$C0,$C2,$10
        .byte $C8,$C0,$C9,$C1,$C2,$E0
        .byte $CB,$33,$CA,$33,$33,$10
        .byte $CA,$33,$CB,$33,$33,$10
        .byte $9F,$97,$9E,$96,$33,$10
        .byte $9E,$96,$9F,$97,$33,$E0
        .byte $9D,$95,$9C,$94,$33,$10
        .byte $9C,$94,$9D,$95,$33,$E0
boss_pose_set_2:
        .byte $DB,$D3,$DA,$D2,$33,$10
        .byte $DA,$D2,$DB,$D3,$33,$E0
        .byte $DF,$D7,$DE,$D6,$C3,$10
        .byte $DE,$D6,$DF,$D7,$C3,$E0
        .byte $F1,$33,$F0,$33,$33,$10
        .byte $F0,$33,$F1,$33,$33,$10
        .byte $E9,$E1,$E8,$E0,$33,$10
        .byte $E8,$E0,$E9,$E1,$33,$E0
        .byte $DD,$D5,$DC,$D4,$33,$10
        .byte $DC,$D4,$DD,$D5,$33,$E0
boss_pose_set_4:
        .byte $69,$61,$68,$60,$33,$10
        .byte $68,$60,$69,$61,$33,$E0
        .byte $6B,$63,$6A,$62,$64,$10
        .byte $6A,$62,$6B,$63,$64,$E0
        .byte $6D,$33,$6C,$33,$33,$10
        .byte $6C,$33,$6D,$33,$33,$10
        .byte $7D,$75,$7C,$74,$33,$10
        .byte $7C,$74,$7D,$75,$33,$E0
        .byte $6F,$67,$6E,$66,$33,$10
        .byte $6E,$66,$6F,$67,$33,$E0
boss_pose_set_3:
        .byte $FB,$F3,$FA,$F2,$33,$10
        .byte $FA,$F2,$FB,$F3,$33,$E0
        .byte $49,$41,$48,$40,$B7,$10
        .byte $48,$40,$49,$41,$B7,$E0
        .byte $F9,$33,$F8,$33,$33,$10
        .byte $F8,$33,$F9,$33,$33,$10
        .byte $FF,$F7,$FE,$F6,$33,$10
        .byte $FE,$F6,$FF,$F7,$33,$E0
        .byte $FD,$F5,$FC,$F4,$33,$10
        .byte $FC,$F4,$FD,$F5,$33,$E0
boss_action_range_tbl:
        .byte $01,$14,$06
        .byte $15,$24,$01
        .byte $25,$29,$09
        .byte $2A,$31,$05
        .byte $32,$36,$09
        .byte $37,$40,$05
boss_counter_range_tbl:
        .byte $27,$2C,$02
        .byte $2D,$34,$03
        .byte $35,$3F,$04
door_state_tbl:
        .dbyt door_idle
        .dbyt door_open
        .dbyt door_wait_slot
        .dbyt door_blink
        .dbyt door_close
        .dbyt door_cooldown
door_gfx_b_ptr_tbl:
        .dbyt door_gfx_b_0
        .dbyt door_gfx_b_1
        .dbyt door_gfx_b_2
        .dbyt door_gfx_b_3
        .dbyt door_gfx_b_4
door_gfx_b_4:
        .byte $96,$A6,$B6,$C6
        .byte $86,$F9,$F9,$F9
        .byte $96,$A6,$B6,$C6
        .byte $00
door_gfx_b_3:
        .byte $8D,$9D,$9D,$9D
        .byte $8E,$9E,$AE,$9E
        .byte $8D,$9D,$9D,$9D
        .byte $00
door_gfx_b_2:
        .byte $88,$88,$88,$98
        .byte $A8,$A8,$A8,$A8
        .byte $88,$88,$88,$98
        .byte $00
door_gfx_b_1:
        .byte $32,$0E,$1E,$2F
        .byte $32,$0F,$1F,$3F
        .byte $32,$0E,$1E,$2F
        .byte $00
door_gfx_b_0:
        .byte $83,$93,$93,$B3
        .byte $84,$94,$A4,$B4
        .byte $83,$93,$93,$B3
        .byte $00
door_gfx_a_ptr_tbl:
        .dbyt door_gfx_a_0
        .dbyt door_gfx_a_1
        .dbyt door_gfx_a_2
        .dbyt door_gfx_a_3
        .dbyt door_gfx_a_4
door_gfx_a_4:
        .byte $C8,$D8,$E8,$F8
        .byte $B8,$10,$10,$10
        .byte $C8,$D8,$E8,$F8
        .byte $00
door_gfx_a_3:
        .byte $EC,$FC,$FC,$FC
        .byte $DD,$10,$10,$10
        .byte $EC,$FC,$FC,$FC
        .byte $00
door_gfx_a_2:
        .byte $B8,$B8,$B8,$C8
        .byte $FF,$FF,$FF,$FF
        .byte $B8,$B8,$B8,$C8
        .byte $00
door_gfx_a_1:
        .byte $32,$0D,$1D,$2F
        .byte $32,$FF,$FF,$FF
        .byte $32,$0D,$1D,$2F
        .byte $00
door_gfx_a_0:
        .byte $86,$96,$96,$97
        .byte $87,$FF,$FF,$FF
        .byte $86,$96,$96,$97
        .byte $00
time_warning_state_tbl:
        .dbyt warning_init
        .dbyt warning_enter
        .dbyt warning_leave
time_warning_init_tbl:
        .byte $F7,$22
        .byte $07,$2A
time_warning_tune_tbl:
        .dbyt snd_music_0a_tempo7
        .dbyt snd_music_0f_tempo7
        .dbyt snd_music_0e_tempo4
        .dbyt snd_music_0c_tempo7
        .dbyt snd_music_01_tempo6
enemy_count_tile_tbl:
        .byte $10,$6F,$5F
sreq_stop:
        .byte $80
sreq_sfx_05:
        .byte $85
sreq_sfx_12:
        .byte $92
sreq_sfx_07:
        .byte $87
sreq_stop_sfx_01:
        .byte $00,$81
sreq_sfx_03:
        .byte $83
sreq_stop_sfx_02:
        .byte $00,$82
sreq_sfx_0a:
        .byte $8A
sreq_sfx_06:
        .byte $86
sreq_sfx_09:
        .byte $89
sreq_sfx_10:
        .byte $90
sreq_sfx_0b:
        .byte $8B
sreq_sfx_07_b:
        .byte $87
sreq_sfx_0e:
        .byte $8E
sreq_sfx_15:
        .byte $95
sreq_sfx_16:
        .byte $96
sreq_sfx_08:
        .byte $88
sreq_sfx_0d:
        .byte $8D
sreq_sfx_04:
        .byte $84
sreq_sfx_0c:
        .byte $8C
sreq_sfx_14:
        .byte $94
sreq_sfx_0f:
        .byte $8F
sreq_sfx_17:
        .byte $97
sreq_stop_song_6:
        .byte $00,$C6
sreq_stop_song_8:
        .byte $00,$C8
sreq_song_4:
        .byte $C4
sreq_song_d:
        .byte $CD
sreq_song_9:
        .byte $C9
sreq_song_a:
        .byte $CA
sreq_song_f:
        .byte $CF
sreq_song_e:
        .byte $CE
sreq_song_c:
        .byte $CC
sreq_song_1:
        .byte $C1
sreq_song_a_tick7:
        .byte $4A,$A7
sreq_song_f_tick7:
        .byte $4F,$A7
sreq_song_e_tick4:
        .byte $4E,$A4
sreq_song_c_tick7:
        .byte $4C,$A7
sreq_song_1_tick6:
        .byte $41,$A6
floor_seg_ptr_tbl:
        .dbyt floor_segs_stage0
        .dbyt floor_segs_stage1
        .dbyt floor_segs_stage2
        .dbyt floor_segs_stage3
        .dbyt floor_segs_stage4
floor_segs_stage4:
        .byte $A0,$00,$00,$00,$8B
        .byte $A0,$00,$AD,$01,$5F
        .byte $60,$00,$00,$00,$23
        .byte $60,$00,$3D,$01,$5F
        .byte $20,$00,$01,$01,$5F
        .byte $00
floor_segs_stage3:
        .byte $A0,$00,$01,$00,$7A
        .byte $A0,$00,$A2,$01,$5F
        .byte $60,$00,$01,$01,$5F
        .byte $20,$00,$01,$01,$5F
        .byte $00
floor_segs_stage2:
        .byte $A0,$00,$42,$01,$06
        .byte $60,$00,$01,$00,$8B
        .byte $60,$00,$BD,$01,$5F
        .byte $20,$00,$01,$01,$5F
        .byte $00
floor_segs_stage1:
        .byte $A0,$00,$1A,$00,$E4
        .byte $60,$00,$0A,$00,$F7
        .byte $60,$01,$0C,$01,$5F
        .byte $20,$00,$01,$01,$5F
        .byte $00
floor_segs_stage0:
        .byte $A0,$00,$01,$00,$3A
        .byte $A0,$00,$56,$01,$5F
        .byte $60,$00,$01,$01,$5F
        .byte $20,$00,$01,$01,$5F
        .byte $00
boss_throw_anim_ptr_tbl:
        .dbyt boss_throw_anim_type10_tbl
        .dbyt boss_throw_anim_type11_tbl
        .dbyt boss_throw_anim_type12_tbl
        .dbyt boss_throw_anim_type13_tbl
        .dbyt boss_throw_anim_type14_tbl
sine_tbl:
        .byte $00,$01,$06,$0D,$13,$19,$1F,$26,$2C,$32,$38,$3E,$44,$4A,$50,$56
        .byte $5C,$62,$68,$6D,$73,$79,$7E,$84,$89,$8E,$93,$99,$9E,$A2,$A7,$AC
        .byte $B1,$B5,$B9,$BE,$C2,$C6,$CA,$CE,$D1,$D5,$D8,$DC,$DF,$E2,$E5,$E7
        .byte $EA,$ED,$EF,$F1,$F3,$F5,$F7,$F8,$FA,$FB,$FC,$FD,$FE,$FF,$FF,$FF
msg_this_software:
        .dbyt $3F0A
        .byte $54,$48,$49,$53,$40,$53,$4F,$46,$54,$57,$41,$52,$45,$40,$49,$53,$3F
msg_original_product:
        .dbyt $3F2C
        .byte $41,$4E,$40,$4F,$52,$49,$47,$49,$4E,$41,$4C,$40,$50,$52,$4F,$44,$55,$43,$54,$3F
msg_of_konami:
        .dbyt $3E8E
        .byte $4F,$46,$40,$4B,$4F,$4E,$41,$4D,$49,$3F
        .byte $FF,$FF,$FF,$FF
boss_intro_table:
        .dbyt boss_intro_start
        .dbyt boss_intro_bonus
        .dbyt boss_intro_clear_effects
        .dbyt boss_intro_set_delay
        .dbyt boss_intro_setup
