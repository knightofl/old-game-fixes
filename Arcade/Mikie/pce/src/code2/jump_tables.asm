; CODE2: 점프 표

; 점프 표: T_ + 표로 뛰는 아케이드 명령의 주소. 색인은 2의 배수
T_61BA:
        .word task_clear_screen
        .word task_print_msg
        .word task_set_color
        .word task_set_num_color
        .word task_add_score
        .word task_clear_score
        .word task_show_score
        .word no_state
        .word task_draw_room
        .word task_show_lives
        .word task_show_credit
        .word task_show_lives
        .word task_show_step
        .word task_show_ranking
        .word task_nothing
        .word task_show_bonus
        .word task_calc_aim
T_6246:
        .word state_init
        .word state_attract
        .word far_s_state_game
        .word attract_init
        .word attract_title
        .word attract_story
        .word attract_demo
        .word attract_ranking
        .word title_clear
        .word title_draw
        .word title_ask_coin
        .word title_wait
        .word title_push_start
T_634C:
        .word attract_init
        .word attract_title
        .word attract_story
        .word attract_demo
        .word attract_ranking
T_63CC:
        .word title_clear
        .word title_draw
        .word title_ask_coin
        .word title_wait
        .word title_push_start
T_64D4:
        .word demo_clear
        .word demo_setup
        .word far_s_gs_load_room
        .word far_s_gs_place_player
        .word far_s_gs_play
        .word far_s_gs_change_room
        .word far_s_gs_caught
        .word demo_end
T_6548:
        .word ranking_clear
        .word ranking_draw
        .word ranking_wait
T_6647:
        .word open_clear
        .word open_setup
        .word open_walk_in
        .word far_s_open_push
        .word open_walk_to_chair
        .word open_heart_rise
        .word open_sit
        .word far_s_open_walk_right
        .word open_shout
        .word open_heart_rise
        .word open_finish
T_68F2:
        .word ending_play
        .word ending_wait
        .word ending_skip
        .word ending_next_lap
T_71F2:
        .word clear_all_scores
        .word clear_score_1p
        .word clear_score_2p
        .word clear_hiscore
T_8756:
        .word far_s_shot_fly
        .word far_s_shot_linger
        .word far_s_shot_remove
T_8811:
        .word throw_wait_button
        .word throw_aim
        .word throw_launch
T_AADB:
        .word choose_right
        .word choose_down
        .word choose_left
        .word choose_up
T_BF8C:
        .word end_step0
        .word end_step1
        .word end_step2
        .word end_step3
        .word end_wait
        .word end_step5
        .word end_step6
        .word end_step7
