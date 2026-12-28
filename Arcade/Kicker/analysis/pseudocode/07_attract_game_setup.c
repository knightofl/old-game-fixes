#include "kicker.h"
/* Screens outside the actual play: attract mode, start of a game, stage intro, death animation, initials entry. */
extern void clear_work_ram(void), update_flip_screen(void), update_sprites(void), draw_title_logo(void), print_hidden_message(const char *);
extern void clear_player_data(void), init_player_object(void), init_stage_objects(void), read_player_input(void);
extern void print_scrolled(u16 vram, const char *text);     /* @6BE0: position corrected for the camera */
extern void post_task_list(const u8 *list);           /* pairs up to $FF */
extern void set_palette_bank(u8), set_flip(bool), set_scroll(u8);
extern u8 credits_prev, secret_combo_count, blink_count, in_system, in_system_old, in_p1, in_p2, start_lives, start_difficulty;
extern u8 demo_input_timer, difficulty_level, other_player_lives, cocktail_flag, stage_x2, death_anim_on, contact_lock;
extern const u8 *demo_input_ptr;
enum { T_CLEAR, T_TEXT, T_TEXT_COLOUR, T_DIGIT_COLOUR, T_SCORE, T_RESET_SCORE, T_DRAW_SCORE, T_NONE, T_STAGE, T_LIVES, T_CREDITS,
       T_LIVES2, T_STEP, T_RANKING, T_BONUS_INFO };   /* task_table @BA9F */
/* T_TEXT strings @BE6C: 0 PLAYER ONE, 1 PLAYER TWO, 2 GAME OVER, 3 PRESS START, 4 ONE PLAYER ONLY, 5 ONE OR TWO PLAYERS,
 * 6 PLEASE DEPOSIT COIN, 7 Konami logo, 8 RAM CHECK, 9 ROM CHECK, 10 (C) KONAMI 1985, 11 START; +$80 = erase */

/* ---- attract mode */
static void restart_title(void)                       /* @64F9 */
{
    blink_count = sub_state = sub_phase = sub_step = 0; attract_state = 1; state_timer = 0xFF;
}

void attract_title(void)                              /* @63BD attract_state 1 */
{
    if (credits != credits_prev) { state_timer = 0xF0; post_task(T_DIGIT_COLOUR, 0); post_task(T_CREDITS, 0); }  /* @64E2 */
    if (credits == 1 && !free_play && credits_prev < credits) {
        state_timer = 0;                              /* first coin: back to the logo, unless the prompt is already shown */
        if (sub_state != 4) { restart_title(); return; }
    }
    switch (sub_state) {                              /* title_step_tbl @BB0B */
    case 0:                                           /* @63E5 */
        if (screen_busy) break;                       /* the main loop is still clearing */
        update_flip_screen(); clear_work_ram(); screen_busy = 1; post_task(T_CLEAR, 0); sub_state++; break;
    case 1: {                                         /* @63FC */
        static const u8 list[] = { T_DIGIT_COLOUR, 0, T_BONUS_INFO, 0, T_TEXT_COLOUR, 0, T_TEXT, 7, T_TEXT, 10,
                                   T_DIGIT_COLOUR, 0, T_CREDITS, 0, 0xFF };          /* @BC2D */
        if (screen_busy) break;
        set_palette_bank(5); post_task_list(list); draw_title_logo();
        if (credits || free_play) sub_state = 4; else sub_state++;
        break; }
    case 2: post_task(T_TEXT, 6); state_timer = 0x80; sub_state++; break;               /* @6454 */
    case 3:                                           /* @6461 */
        if ((~in_system_old & in_system) == 0x08 && in_p1 == C_UP && in_p2 == C_DOWN && ++secret_combo_count == 2) {
            print_hidden_message("THIS SOFTWARE IS");                       /* [RUN] stays until the demo starts */
            print_hidden_message("AN ORIGINAL PRODUCT"); print_hidden_message("OF KONAMI");
        }
        if (--state_timer == 0) { attract_state++; sub_state = 0; }
        break;
    case 4:                                           /* @64A1 PRESS START */
        if (--state_timer == 0) { attract_state++; sub_state = state_timer = blink_count = 0; break; }
        post_task(T_TEXT_COLOUR, 0); post_task(T_TEXT, 3);
        { u8 b = blink_count++ & 0x3F;                /* second line: 40 frames on, 24 off */
          if (b == 0) post_task(T_TEXT, credits == 1 && !free_play ? 4 : 5);
          else if (b == 0x28) post_task(T_TEXT, 0x85); }
        break;
    }
    update_sprites();
}

/* The demo is a real game of stage 1 at difficulty 0, started with the boss present, 21 enemies and recorded input. */
void attract_demo(void)                               /* @650A attract_state 2 */
{
    extern void game_stage_intro(void), game_round_init(void), game_play(void), game_stage_clear(void), game_death(void);
    extern const u8 demo_input_tbl[];                 /* @BC4C pairs: input bits, frames */
    if (credits_prev < credits) { restart_title(); return; }
    switch (sub_state) {                              /* demo_step_tbl @BC3C */
    case 0: if (screen_busy) break;
            sub_state++; clear_work_ram(); stage_phase = boss_round = 0; screen_busy = 1; post_task(T_CLEAR, 0); break;
    case 1: if (screen_busy) break;                   /* @652F */
            demo_input_ptr = demo_input_tbl; demo_input_timer = 1; update_flip_screen();
            two_player_game = cur_player = stage_in_loop = loop_count = stage_x2 = difficulty_level = difficulty = 0;
            camera_x = 0x38; camera_target_x = 0x80; set_scroll(0xFF);
            lives = start_lives; post_task(T_LIVES2, 0);
            /* clear 32 bytes from stage_timer on */
            stage_phase = boss_round = 1; enemies_left = 21;
            sub_phase = 1; state_timer = 1; sub_state++; break;             /* skips the START text of the intro */
    case 2: game_stage_intro(); break;
    case 3: game_round_init();  break;
    case 4: game_play();        break;
    case 5: game_stage_clear(); break;
    case 6: game_death();       break;
    case 7: round_end_flag = stage_phase = boss_round = 0; attract_state++; sub_state = sub_phase = sub_step = 0; break;    /* @658F */
    }
}

void attract_ranking(void)                            /* @659E attract_state 3 */
{
    static const u8 list[] = { T_TEXT_COLOUR, 0, T_TEXT, 7, T_TEXT, 10, T_RANKING, 0, T_DIGIT_COLOUR, 0, T_CREDITS, 0, 0xFF };  /* @BD6C */
    if (credits_prev < credits) { restart_title(); return; }
    if (sub_state == 0) { if (!screen_busy) { screen_busy = 1; post_task(T_CLEAR, 0); sub_state++; } }
    else if (sub_state == 1) { if (!screen_busy) { set_palette_bank(5); post_task_list(list); state_timer = 0xC0; sub_state++; } }
    else if (--state_timer == 0) { clear_work_ram(); sub_state = sub_phase = attract_state = 0; }
    update_sprites();
}

/* ---- input of the player in turn, or of the demo */
void read_player_input(void)                          /* @6E7B */
{
    extern u8 dsw3;
    ctrl_play_old = ctrl_play;
    if (game_active) {
        bool second = cur_player && ((dsw3 & 2) || cocktail_flag);          /* upright cabinet: both use the same controls */
        ctrl_play = second ? in_p2 : in_p1;
    } else if (--demo_input_timer == 0) { ctrl_play = *demo_input_ptr++; demo_input_timer = *demo_input_ptr++; }
}

/* ---- start of a game */
void game_setup(void)                                 /* @6700 sub_state 0 */
{
    switch (sub_phase) {
    case 0:                                           /* @6709 both players get the same start values */
        clear_work_ram(); clear_player_data();
        /* scores 0, difficulty_level = start_difficulty, lives = start_lives, enemies_left = 15, first extra life */
        cur_player = stage_phase = boss_round = 0; sub_phase++; break;
    case 1: screen_busy++; sub_phase++; post_task(T_CLEAR, 0); break;
    case 2: if (!screen_busy) { sound(0x49); sub_state++; sub_phase = 0; } break;       /* song 9 */
    }
}

void game_player_change(void)                         /* @676D sub_state 1 */
{
    switch (sub_phase) {
    case 0: screen_busy = 1; post_task(T_CLEAR, 0); sub_phase++; break;
    case 1: if (screen_busy) break;
            set_flip(cur_player && cocktail_flag); pl_walk_start++; sub_phase++; break;
    case 2: sub_state++; sub_phase = sub_step = 0; break;
    }
}

void game_stage_intro(void)                           /* @67A5 sub_state 2 */
{
    static const u8 palette[5] = { 4, 3, 2, 1, 0 };   /* @BDCE */
    switch (sub_phase) {
    case 0:                                           /* @67AE */
        stage_x2 = stage_in_loop * 2; sub_phase++;
        camera_x = 0x38; camera_target_x = 0x80; set_scroll(0xFF);
        post_task(T_TEXT_COLOUR, 0); post_task(T_TEXT, 11);
        state_timer = intro_done ? 0x60 : 0xC0;       /* longer before the first life */
        post_task(T_LIVES2, 0); post_task(T_TEXT_COLOUR, 0);
        if (two_player_game) post_task(T_TEXT, cur_player ? 1 : 0);
        break;
    case 1: if (--state_timer) break;
            if (game_active) { static const u8 song[5] = { 10, 15, 14, 12, 1 }; sound(0x40 + song[stage_in_loop]); }   /* @67FB */
            sub_phase++; break;
    case 2: round_end_flag = contact_lock = 0; set_palette_bank(palette[stage_in_loop]);                    /* @6808 */
            init_stage_objects(); sub_phase++; break;
    case 3: sub_phase++; screen_busy = 1; post_task(T_STAGE, 0x10); post_task(T_LIVES2, 0); post_task(T_STEP, 0); break;
    case 4: if (!screen_busy) { sub_state++; sub_phase = 0; } break;
    }
}

void game_round_init(void)                            /* @683E sub_state 3 */
{
    blink_count = 0; init_player_object(); intro_timer = 0x30; sub_state++; sub_phase = 0; frame_count = 0;
}

/* ---- death: the player's picture moves to the two popup records and plays animation 7 for $B0 frames */
void death_animate(void)                              /* @6AEF */
{
    pl_limb.on = 0;
    if (round_end_flag == 2) { print_scrolled(0x3F80, "TIME OVER"); round_end_flag = 0; }
    if (death_anim_on != 0xB0) {
        popup_score.x = pl_body.x; popup_score.y = pl_body.y; popup_score.code = pl_body.code; popup_score.on = 1;
        pl_body.on = pl_upper.on = 0;                 /* the upper half goes to popup_fx in the same way */
        death_anim_on = popup_score.aux = 0xB0;       /* aux (+19) counts down; at 0 the phase ends */
        set_anim(&popup_score, 0, 7);                 /* entry 7 of player_anim_tbl */
        if (flyby_state == 1) flyby_state = 2;
    }
    popup_fx.x = popup_score.x + SET(0x10); popup_fx.y = popup_score.y;                 /* lying: halves side by side */
    /* "OUT" of the damage gauge blinks every 8 frames */
    step_anim(&popup_score);
    if (--popup_score.aux == 0) death_anim_on = 0;
}

/* ---- ranking and initials (sub_state 7) */
typedef struct { u8 name[3], step; uint32_t score_bcd; } rank_entry;
extern rank_entry ranking[8];                         /* $2B00 */
extern uint32_t cur_score_bcd;
extern u8 *initials_ptr, initial_index, rank_slots_left, entry_frames, entry_seconds, initial_repeat_count, tile_at_cursor;
extern void next_turn_or_end(void);

void game_after_death(void)                           /* @6C1A */
{
    bool start = (~in_system_old & in_system) & 0x18;
    switch (sub_phase) {
    case 0:                                           /* @6C23 */
        if (lives) { next_turn_or_end(); break; }
        if (two_player_game) post_task(T_TEXT, cur_player ? 1 : 0);
        sub_phase++; sub_step = 0; break;
    case 1: screen_busy++; sub_phase++; post_task(T_CLEAR, 0); break;
    case 2: {                                         /* @6C54 */
        if (screen_busy) break;
        set_palette_bank(5);
        int i = 0; while (i < 8 && cur_score_bcd < ranking[i].score_bcd) i++;           /* equal scores: the new one goes first */
        rank_slots_left = 8 - i;
        if (i == 8) { sub_phase = 5; break; }
        for (int k = 7; k > i; k--) ranking[k] = ranking[k - 1];
        ranking[i] = (rank_entry){ { 0x11, 0x11, 0x11 }, loop_count * 5 + stage_in_loop, cur_score_bcd };   /* "AAA" */
        initials_ptr = ranking[i].name; initial_index = 0;
        sound(0x4D); entry_frames = entry_seconds = 0; post_task(T_RANKING, 0); sub_phase++;
        break; }
    case 3:                                           /* @6CD4 */
        if (++entry_frames >= 60) { entry_frames = 0; if (++entry_seconds >= 30) { entry_seconds = 2; sub_phase++; break; } }
        read_player_input();
        if (start) { sub_phase += 2; sound(0); break; }
        if ((initial_repeat_count++ & 15) == 15) {    /* letters: $11 A .. $2A Z, $2B -, $2C . */
            if (ctrl_play & C_RIGHT)     { if (++tile_at_cursor == 0x2D) tile_at_cursor = 0x11; }
            else if (ctrl_play & C_LEFT) { if (--tile_at_cursor == 0x10) tile_at_cursor = 0x2C; }
            /* the letters not entered yet blink */
        }
        if (~ctrl_play_old & ctrl_play & C_KICK) {
            sound(0x04); entry_seconds = 0;           /* 30 seconds per letter */
            *initials_ptr++ = tile_at_cursor;
            if (++initial_index == 3) { entry_seconds = 2; entry_frames = 0; sub_phase++; }
        }
        break;
    case 4:                                           /* @6DB7 shows the table for 2 seconds */
        read_player_input();
        if (!start) { if (++entry_frames < 60) break; entry_frames = 0; if (--entry_seconds) break; }
        entry_frames = entry_seconds = 0; sub_phase++; sound(0); break;
    case 5: next_turn_or_end(); break;                /* @6DE3 in 01_main_loop.c */
    }
}
