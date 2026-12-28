#include "kicker.h"
extern void run_test_mode(void), read_inputs(void), service_coins(void), copy_sprites_to_hw(void), snd_queue_to_nmi(void);
extern void state_init(void), attract_scene(u8), read_player_input(void), build_sprite_buffer(void), draw_enemies_left(void);
extern void player_update(void), update_enemies(void), update_spawning(void), run_boss_intro(void), scroll_camera(void);
extern void redraw_edge_column(void), stage_hazards(void), round_clear_sequence(void), clear_work_ram(void), round_init_enemies(void);
extern void update_time_warning(void), player_entrance_jump(void), swap_player_data(void), death_animate(void);
extern u8 start_lives, start_difficulty, extend_repeat, first_extend_done, dsw1, dsw2, cocktail_flag;
extern uint32_t score_bcd, next_extend_bcd, extend_step_bcd;
typedef void (*fn)(void);
extern const fn task_table[15];                       /* @BA9F */
extern u8 task_queue[32][2];                          /* $2B40, first byte $FF = free */

/* The program has two halves. The vblank interrupt runs the whole game logic once per frame; the endless
 * loop below only draws things that are too slow for the interrupt (screen clear, texts, scores). */
void game_start(void)                                 /* @6000, entered from reset after the self-test */
{
    /* clears RAM, copies the default ranking, decodes the DIP switches */
    static const u8 lives_tbl[4] = { 2, 3, 5, 7 };    /* @BA3B */
    static const u8 rank_tbl[4]  = { 0, 4, 6, 10 };   /* @BA9B */
    start_lives      = lives_tbl[dsw2 & 3];
    start_difficulty = rank_tbl[(dsw2 >> 5) & 3];
    if (dsw2 == 0x27 && dsw1 == 0xFF)                 /* @618A hidden setting [RUN] */
        start_lives = 0xFF;
    for (u8 rd = 0;;) {                               /* main_loop @61BF */
        if (!(task_queue[rd][0] & 0x80)) {
            u8 t = task_queue[rd][0];
            task_queue[rd][0] = task_queue[rd][1] = 0xFF;
            rd = (rd + 1) & 31;
            task_table[t]();                          /* the argument is passed in B */
        } /* else blink "1P" / "2P" */
    }
}

void irq_handler(void)                                /* @620D, once per frame */
{
    copy_sprites_to_hw();                             /* the list built during the previous frame */
    snd_queue_to_nmi();                               /* the sound driver itself runs in the NMI */
    if (main_state == 3) { run_test_mode(); return; }
    frame_count++;
    read_inputs();                                    /* inverted: 1 = pressed */
    service_coins();
    extern void state_attract(void), state_game(void);
    switch (main_state) {                             /* @BAFD */
    case 0: state_init();    break;
    case 1: state_attract(); break;
    case 2: state_game();    break;
    }
}

void state_attract(void)                              /* @635E */
{
    extern u8 in_system;
    attract_scene(attract_state);                     /* init, title, demo, ranking */
    if (!credits && !free_play) return;
    if (in_system & 0x08) {                           /* start 1 */
        if (!free_play) credits--;
        two_player_game = 0;
    } else if (in_system & 0x10) {                    /* start 2 needs two credits */
        if (!free_play) { if (credits < 2) return; credits -= 2; }
        two_player_game = 1;
    } else return;
    cur_player = 0; game_active = 1;
    attract_state = sub_state = sub_phase = sub_step = 0;
    main_state = 2;
}

/* sub_state: 0 setup, 1 player change, 2 stage intro, 3 round init, 4 play, 5 stage clear, 6 death, 7 after death.
 * The demo (@650A) runs the same handlers with recorded input. */
void game_play(void)                                  /* @6850 sub_state 4 */
{
    if (!intro_done) {                                /* the player jumps in, $30 frames */
        if (--intro_timer == 0) { intro_done = 1; pl_walk_start++; return; }
        player_entrance_jump();
    } else if (midstage_timer) {                      /* first wave beaten: bonus count, then the boss enters */
        run_boss_intro();                             /* @A620 [RUN] */
    } else {
        extern void update_round_timers(void);
        read_player_input();
        player_update();  update_enemies();  update_spawning();       /* @7613 */
        stage_hazards();                                              /* @AFA1 */
        update_round_timers();
        scroll_camera();  redraw_edge_column();
    }
    build_sprite_buffer();
}

void update_round_timers(void)                        /* @8FF6 */
{
    update_time_warning();
    if (round_end_flag) { sub_state = 6; sub_phase = sub_step = 0; state_timer = 0x20; }   /* @68CE */
    if (game_active && score_bcd >= next_extend_bcd && (extend_repeat || !first_extend_done)) {   /* @900A */
        first_extend_done = 1;
        lives++;
        if (extend_repeat) next_extend_bcd += extend_step_bcd;        /* BCD addition */
    }
    draw_enemies_left();
    if (!(FRAME & 1)) {                               /* @9042 effect timers */
        if (pl_item_timer && --pl_item_timer == 1) item_phase = 3;    /* held item expires */
        if (item_throw_timer) item_throw_timer--;
    }
    if (pl_hit_grace && --pl_hit_grace == 0) contact_lock = 0;        /* player can be hit again */
    if (combo_timer) { if (--combo_timer == 0) combo_hit = 0; } else combo_hit = 0;
    /* also counts down the two popup records */
}

/* First wave: 15 enemies on the first stage of a game, 21 afterwards. Boss phase: 21 enemies and the boss.
 * A stage therefore ends when stage_phase = 1, no enemies are left and the boss is gone. */
void check_round_clear(void)                          /* @AFC1 */
{
    if (stage_phase && enemies_left == 0 && boss_round != 1) { clear_timer = 0; sub_state = 5; }
}

void game_stage_clear(void)                           /* @6A3C sub_state 5 */
{
    switch (sub_phase) {
    case 0:                                           /* @6A4B */
        if (difficulty_level < 0x1F) difficulty_level++;
        difficulty = difficulty_level;
        sub_phase++; break;
    case 1:                                           /* @6A66 land first, then count the bonus */
        if (pl_airborne) { player_update(); update_enemies(); scroll_camera(); redraw_edge_column(); }
        else if (clear_timer != 1) round_clear_sequence();
        else { clear_timer = contact_lock = flyby_state = 0; sub_phase++; }
        break;
    case 2: sub_phase++; break;
    case 3:                                           /* @6A97 */
        if (++stage_in_loop >= 5) { loop_count++; stage_in_loop = 0; }
        clear_work_ram(); screen_busy = 1; post_task(0, 0); sub_phase++; break;
    case 4:                                           /* @6AB1 */
        if (!screen_busy) { boss_round = 0; enemies_left = 21; stage_phase = 0; sub_phase++; }
        break;
    case 5: sub_state = 2; sub_phase = sub_step = 0; break;
    }
}

void game_death(void)                                 /* @6AC9 sub_state 6 */
{
    switch (sub_phase) {
    case 0: if (--state_timer == 0) sub_phase++; break;
    case 1: death_animate(); break;                   /* $B0 frames; prints TIME OVER if round_end_flag was 2 */
    case 2: state_timer = 0x30;
            if (--lives == 0) { intro_done = 0; state_timer = 0xFE; /* GAME OVER, PLAYER n */ }
            sub_phase++; break;
    case 3: if (--state_timer == 0) { clear_work_ram(); sub_state = 7; sub_phase = sub_step = 0; } break;
    }
}

void next_turn_or_end(void)                           /* @6DE3 last phase of sub_state 7 */
{
    extern u8 other_player_lives;
    clear_work_ram();
    if (two_player_game && game_active && other_player_lives) {
        swap_player_data(); cur_player ^= 1; sub_state = 1; sub_phase = sub_step = 0;
    } else if (lives) sub_state = 1;                  /* enemies_left is kept: the wave continues where it was */
    else { game_active = 0; cur_player = 0; main_state = 1; sub_state = 0; }
}

void set_stage_timer(void)                            /* @749F, again when the boss enters (@A6CC) */
{
    static const u8 t[6] = { 0x19, 0x1C, 0x1F, 0x22, 0x25, 0x28 };    /* @C132 */
    u8 i = enemies_left / 4;
    stage_timer = stage_time_initial = t[i > 5 ? 5 : i] << 8;         /* frames */
}

void update_time_limit(void)                          /* @B34A */
{
    if (--stage_timer == 0x0280) { hurry_active = 1; return; }        /* banner crosses the screen */
    if (stage_timer == 0 && !round_end_flag) { round_end_flag = 2; pl_action = 0; item.on = shot2.on = 0; }
}

/* @68DF. The camera moves by shifting every sprite so that the player returns to camera_target_x (the x it had
 * before its last step); camera_x stays within 0..$70 and at both ends the player walks across the screen. */
