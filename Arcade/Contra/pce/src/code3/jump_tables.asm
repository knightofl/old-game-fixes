; CODE3: jump_tables의 점프 표

; Jump tables: T_ + bank and address of the arcade instruction that jumps through the table (f = fixed ROM); the index is a multiple of 2
T_b0_7B76:
        .word name_rank_p2
        .word name_rank_p1
T_81E0:
        .word main_mode_init
        .word mode_attract
        .word mode_game
        .word mode_service
T_821D:
        .word attract_init
        .word attract_title
        .word attract_picture
        .word attract_demo
        .word attract_ranking
T_826C:
        .word title_init
        .word title_draw
        .word title_no_credit
        .word title_no_credit_wait
        .word title_credit
T_82F9:
        .word demo_init
        .word demo_setup
        .word stage_intro
        .word game_level_start
        .word demo_play
        .word demo_end
T_83D3:
        .word ranking_init
        .word ranking_draw
        .word ranking_wait
T_841C:
        .word picture_clear
        .word picture_draw
        .word far_s_picture_show
T_848C:
        .word game_new
        .word game_load_stage
        .word stage_intro
        .word game_level_start
        .word far_s_game_play
        .word game_stage_clear
        .word game_continue
        .word game_name_entry
T_84C5:
        .word game_new_reset
        .word game_init_clear
        .word game_init_end
T_84F6:
        .word stage_intro_text
        .word stage_intro_wait
        .word stage_intro_draw
        .word stage_intro_clear
        .word stage_intro_end
T_858C:
        .word stage_end_init
        .word stage_clear_next
        .word stage_clear_ending
T_85C8:
        .word continue_setup
        .word continue_wait_start
        .word the_end_init
        .word the_end_wait
        .word the_end_clear
T_8717:
        .word name_entry_begin
        .word name_entry_clear
        .word name_entry_init
        .word name_entry
        .word name_entry_end
        .word game_to_attract
T_888D:
        .word generators_init_type0
        .word generators_init_none
        .word generators_init_none
        .word generators_init_type3
        .word generators_init_none
        .word generators_init_type5
T_A849:
        .word far_s_foe_dying
        .word far_s_foe_die_start
        .word foe4_start
        .word foe4_move_in
        .word foe4_before_jump
        .word foe4_jump
        .word foe4_wait
        .word foe4_strike
T_C8CE:
        .word core_state_start
        .word core_anim_step
        .word core_state_stop
        .word core_state_end
T_CCB0:
        .word finale_off
        .word finale_redraw
        .word finale_scroll
        .word finale_wait
