/* Main flow of Contra, part a: fixed ROM 8000-8B06. Boot, command loop, interrupt, attract mode, game steps, demo input, generators, sound queue, collisions by stage type.
 * Two threads: the vblank interrupt runs the whole game (irq_handler); the main loop only executes queued drawing commands.
 * Bank selections are left out where the called routine has only one home. BCD values are marked. Part b: bank 0. */
#include "contra.h"

/* ---- hardware ---- */
extern volatile u8 K1_CTRL[8], K2_CTRL[8], IO_WATCHDOG, IO_COIN_COUNTER, IO_SOUNDLATCH, IO_SOUND_IRQ, IO_DSW2, IO_BANKSWITCH;
extern volatile u16 PALETTE[128];                               /* little endian in the RAM: low byte first */
extern u8 K1_TILE_A[0x400], K1_COLOR_A[0x400], K1_TILE_B[0x400], K1_COLOR_B[0x400], K2_TILE_A[0x400], K2_COLOR_A[0x400], k2_ram_4C00[0x400], K2_WORK[0x400];
extern u8 MEM[0x10000];                                          /* the address space, for sums and clear loops */
/* ---- variables ---- */
extern u8 dsw2_inv, dsw3_inv, shadow_ctrl3, shadow_ctrl7, shadow_coin, k1_scroll_x, k1_scroll_y, k2_scroll_x, k2_scroll_y;
extern u8 attract_step, step_timer, sub_step2, title_blink_count, join_request, continue_request, credits, credits_shown, free_play, credit_event, coin_edges;
extern u8 p1_joined, p2_joined, continue_count, all_players_out, stage_time, rank_at_start, difficulty, lives_per_credit, demo_sound_on, stage_palette, clear_busy;
extern u8 text_attr, cmd_tmp, boss_dead, ending_step, stage6_section;
extern u8 p1_input, p1_input_prev, p2_input, p2_input_prev, cur_input, cur_input_prev;
extern u8 demo_no_p2, demo_p1_input, demo_p1_input_prev, demo_p1_timer, demo_p2_input, demo_p2_input_prev, demo_p2_timer; extern u16 demo_p2_delay;
extern const u8 *demo_p1_script, *demo_p2_script, demo_input_p1[], demo_input_p2[];     /* bank 6: pairs input, frames */
extern u16 cmd_queue[32], *cmd_q_read, *cmd_q_write;             /* 1170-11AF; high byte command, low byte parameter; FFFF = free */
extern u8 snd_queue[64], *snd_q_read, *snd_q_write;              /* 11B0-11EF */
extern const u8 *spawn_list_ptr;
/* score record: +0 old score (4 bytes; its last 3 bytes overlap the next bonus score) */
#define SC_NEXT_BONUS 1                                          /* 3 BCD bytes, the upper three of a score */
#define SC_SCORE      4                                          /* 4 BCD bytes, high byte first */
#define SC_GIVEN      8                                          /* 1 = the first extra life was given */
#define SC_LIVES      9                                          /* BCD */
extern u8 p1_score_rec[12], p2_score_rec[12]; extern const u8 first_bonus[3];
#define p1_lives p1_score_rec[SC_LIVES]
#define p2_lives p2_score_rec[SC_LIVES]
extern obj spawn_points[4], spawn_points_right[4];               /* X = 33A0, 3430: enemy generators */
/* ---- other ranges ---- */
extern void reset_hw_ram_test(void), screen_test_init(void), video_ram_clear(void), sprite_list_build(void), input_players(void), input_system(void), svc_run(void);
extern void start_buttons(void), join_check(void), player_setup(void), continue_give_lives(void), status_text_update(void), lives_draw_active(void), extra_life_check(void), game_over_check(void);
extern void read_difficulty_switch(void), game_init_rank(void), stage_init_end(void), continue_init(void), continue_countdown_step(void);
extern void title_init(void), title_no_credit(void), title_no_credit_wait(void), title_credit(void), attract_init(void), demo_init(void), ranking_init(void), ranking_wait(void);
extern void main_mode_init(void), stage_intro_text(void), stage_intro_wait(void), stage_intro_clear(void), game_init_clear(void), game_init_end(void), stage_end_init(void), the_end_init(void), the_end_wait(void), the_end_clear(void);
extern u16 divide_word(u16 divisor); extern void name_entry_init(void), name_entry(void), name_entry_end(void), cmd_text(u8 n), text_draw_rom(const u8 *s, u16 at), player_record_init(obj *x);
extern void stage_start(void), difficulty_init(void), palette_banks_0_1(void), stage_frame(void), color_anim_stop_all(void), color_anim_start(const u16 *list, u8 n), color_anim_step(void), title_draw_tiles(void);
extern void scroll_distance_reset(void), finale_run(void), players_update(void), enemy_collisions(void), foes_update(void), objs_clear(obj *first, u8 n), item_drop_24(u8 variant, const obj *soldier);
extern void hit_shots_objects(void), hit_bullets_type5(void), hit_shots_soldiers(void), hit_bullets_players(void), hit_soldiers_players(void);
extern const u8 *const *const palette_sets_stage[], *const *const palette_set_title[], *const *const palette_set_picture[];
extern const u16 attract_picture_cycles_list[]; extern const u8 *const *const spawn_list_table[6];
extern void (*const cmd_table[17])(u8 parameter);                /* @812F: 0 clear screen, 1 text, 2 text colour, 3 number colour, 4 add score, 5 clear score, 6 draw score, 7 (text, not code), 8 9 B C F nothing,
                                                                    A credits, D ranking, E bonus life text, 10 top line. Seen or requested: all but 7 C F */
void palette_load(const u8 *const *const *list, u8 a), sprites_build(void), sound_enqueue(u8 b), objects_clear(void), game_vars_clear(void), stage_vars_clear(void), game_load_stage(void), game_play(void);
void generators_init(void), join_players(void), game_poll_join(void), sound_send_next(void), game_to_attract(void), cmd_add_list(const u8 *x), demo_erase_game_over(void);
static void stage_intro(void), game_level_start(void), play_objects(void), play_collisions(void), play_bookkeeping(void);
#define FEED() (IO_WATCHDOG = 0)

/* ======== boot ======== */
/* RESET @8000: interrupts off, bank 0, then reset_hw_ram_test (part b), which comes back here */
static u16 sum_bytes_down(u16 end, u16 n)   /* @80C5 */
{ u16 d = 0; do { FEED(); d += MEM[--end]; } while (--n); return d; }

static u16 boot_sum_bank(u8 bank, u16 sum)   /* @80D3 */
{ IO_BANKSWITCH = bank; return sum + sum_bytes_down(0x8000, 0x2000); }

static void boot_print_result(const u8 tiles[3], u8 *at)   /* @80A4 one character to the right = -$20 */
{ for (int i = 0; i < 3; i++) { at[-0x20 * i] = tiles[i]; at[-0x20 * i - 0x400] = 0; } }

extern u8 mem_flags[6];     /* 1054-1059: b7 bad, b0-6 = 2 * line; work RAM, palette RAM, video RAM 1, video RAM 2, ROM 17A, ROM 18A */

_Noreturn extern void main_start(void); _Noreturn extern void boot_reset(void);
_Noreturn static void boot_check_roms(void)   /* @800C */
{
    static const u16 rom_checksums[3] = { 0xE686, 0x5106, 0x868A };      /* @80E6 third word not read. The sums include this table, so a changed ROM 18A needs a byte that makes up for it, e.g. here */
    static const u8 boot_tiles_ok[3] = { 0x1F, 0x10, 0x1B }, boot_tiles_bad[3] = { 0x12, 0x11, 0x14 };      /* "O K", "BAD" */
    u16 sum = 0; u8 errors = 0;
    for (u8 b = 0; b < 8; b++) sum = boot_sum_bank(b, sum);
    if (sum != rom_checksums[0]) mem_flags[4] |= 0x80;
    sum = sum_bytes_down(0x0000, 0x8000);                                /* 8000-FFFF */
    for (u8 b = 8; b < 12; b++) sum = boot_sum_bank(b, sum);
    if (sum != rom_checksums[1]) mem_flags[5] |= 0x80;
    video_ram_clear(); text_attr = 0; cmd_text(8);                       /* @8056 names of the memories */
    for (int i = 0; i < 6; i++) {
        bool bad = mem_flags[i] & 0x80; errors += bad;
        boot_print_result(bad ? boot_tiles_bad : boot_tiles_ok, K1_TILE_A + 0x1A9 + (mem_flags[i] & 0x7F));
    }
    for (u32 n = 5 * 0x8000u; n; n--) FEED();                            /* @8088 time to read */
    if (errors) boot_reset();                                            /* @8099 a fault: start again, for ever */
    screen_test_init();                                                  /* @80A1 part b: test picture, clears the RAM, DIP switches; ends in main_start */
    main_start();
}

void main_start(void)   /* @80EC */
{
    extern void palette_load_stage(void);
    sound_request(dsw3_inv & 0x08 ? 0x71 : 0x70);                        /* mono : stereo */
    palette_load_stage();
    shadow_ctrl7 |= 0x12; K1_CTRL[7] = shadow_ctrl7;                     /* b1 vblank interrupt; the CPU accepts it from here on */
    for (;;) {                                                           /* cmd_loop @8126 */
        u16 w = *cmd_q_read;
        if (w & 0x8000) continue;                                        /* FFxx = free */
        *cmd_q_read++ = 0xFFFF;                                          /* cmd_run @8108 */
        if (cmd_q_read > &cmd_queue[31]) cmd_q_read = cmd_queue;
        cmd_table[w >> 8](w & 0xFF);                                     /* @8124 bank 0; the number is not checked */
    }
}

/* ======== palette ======== */
void palette_load_stage(void)   /* @8155 */
{ palette_load(palette_sets_stage, stage_palette); }
/* palette_load_nr @8157: the same with a number from the caller */

void palette_load(const u8 *const *const *list, u8 a)   /* @815B bank 9; a set = 8 pointers to 16 colours; leaves bank 9 */
{
    const u8 *const *set = list[a]; int k = 0;
    for (int i = 0; i < 8; i++) for (int c = 0; c < 16; c++) PALETTE[k++] = set[i][2 * c] << 8 | set[i][2 * c + 1];
}
static void palette_load_attract(void)   /* @82AA palette_load_first @82AE: entry 0 of a list */
{ palette_load(palette_set_title, 0); }

/* ======== interrupt: one frame ======== */
static void mode_service(void) { svc_run(); }   /* @81F8 bank 2 */
static void mode_attract(void), mode_game(void);

void irq_handler(void)   /* @8186 vblank */
{
    static void (*const main_mode_table[4])(void) = { main_mode_init, mode_attract, mode_game, mode_service };   /* @81F0 */
    shadow_ctrl7 &= ~0x02; K1_CTRL[7] = K2_CTRL[7] = shadow_ctrl7;       /* interrupt off */
    FEED();                                                              /* @8192 the only regular watchdog reset */
    shadow_ctrl3 ^= 0x08; K1_CTRL[3] = K2_CTRL[3] = shadow_ctrl3;        /* show the sprite buffer filled in the last frame */
    K1_CTRL[0] = k1_scroll_x; K1_CTRL[2] = k1_scroll_y; K2_CTRL[0] = k2_scroll_x; K2_CTRL[2] = k2_scroll_y;
    sound_send_next();
    frame_count++;
    input_players(); input_system();                                     /* bank 6 */
    if (!game_running && coin_edges) { coin_edges = 0; sound_enqueue(0x3B); }        /* @81D1 coin sound, also with demo sounds off */
    main_mode_table[main_mode]();                                        /* @81E0 starts with bank 0 */
    shadow_ctrl7 |= 0x02; K1_CTRL[7] = shadow_ctrl7;                     /* and bank 0 for the main loop */
}

static void flip_screen_set(void)   /* @8205 DSW3 b0 -> b3 of control register 7 of chip 1 */
{ shadow_ctrl7 = (shadow_ctrl7 & ~0x08) | (dsw3_inv & 1 ? 0x08 : 0); K1_CTRL[7] = shadow_ctrl7; }

/* ======== attract mode ======== */
static void game_poll_start(void)   /* @8222 */
{
    u8 old = join_request; join_request = 0;
    start_buttons();                                                     /* takes credits, sets join_request, pN_joined, game_running, main_mode + 1 */
    if (!join_request) { join_request = old; return; }
    if (!(join_request & 1)) p1_lives = 0;
    if (!(join_request & 2)) p2_lives = 0;
}

static void attract_title(void), attract_picture(void), attract_demo(void), attract_ranking(void);
static void mode_attract(void)   /* @8217 */
{
    static void (*const attract_step_table[5])(void) = { attract_init, attract_title, attract_picture, attract_demo, attract_ranking };     /* @8241 */
    attract_step_table[attract_step]();
    sprites_build();
    game_poll_start();
}

static void attract_restart_title(void)   /* @82D9 */
{ title_blink_count = game_step = sub_step = sub_step2 = 0; attract_step = 1; step_timer = 0x40; /* not used */ }

static void credits_show_change(void)   /* @82C2 */
{ if (credits != credits_shown) { step_timer = 0x3C; cmd_add(3, 0); cmd_add(0x0A, 0); } }

static void title_draw(void)   /* @8278 */
{
    static const u8 title_cmd_list[] = { 3, 0, 0x0E, 0, 2, 0, 3, 0, 0x0A, 0, 0xFF };     /* bonus life text, credit line */
    if (clear_busy) return;
    palette_load_attract(); objects_clear();
    cmd_add_list(title_cmd_list);
    sound_request(0);                                                    /* silence */
    cmd_add(2, 0); cmd_add(1, 0x0A);                                     /* KONAMI logo and copyright line */
    if (credits | free_play) { step_timer = 0x60; sub_step = 4; } else sub_step++;
}

static void attract_title(void)   /* @824B */
{
    static void (*const title_step_table[5])(void) = { title_init, title_draw, title_no_credit, title_no_credit_wait, title_credit };       /* @826E */
    credits_show_change();
    if (credits == 1 && !free_play && credit_event) {                    /* the first credit. With 2 or more credit_event stays set: then the picture step goes back to the title once */
        credit_event = 0; step_timer = 0;
        if (sub_step != 4) { attract_restart_title(); return; }
    }
    title_step_table[sub_step]();
}
#define CREDIT_ENDS_THIS() if (credit_event) { credit_event = 0; attract_restart_title(); return; }

static void picture_clear(void)   /* @8424 */
{ clear_busy = 1; cmd_add(0, 0); game_step++; }

static void picture_draw(void)   /* @8431 CONTRA logo with LANCE and BILL */
{
    if (clear_busy) return;
    sound_request(0x4D);
    palette_load(palette_set_picture, 0);
    color_anim_stop_all(); color_anim_start(attract_picture_cycles_list, 5);
    cmd_add(2, 0); cmd_add(1, 0x0A);
    title_draw_tiles();                                                  /* bank 6 */
    step_timer = 0xC0; game_step++;
}
static void picture_show(void)   /* @8473 $180 frames */
{
    if ((frame_count & 1) && --step_timer == 0) { game_step = sub_step = 0; attract_step++; return; }
    color_anim_step();
}
static void attract_picture(void)   /* @840C */
{
    static void (*const picture_step_table[3])(void) = { picture_clear, picture_draw, picture_show };       /* @841E */
    CREDIT_ENDS_THIS();
    picture_step_table[game_step]();
}

static void demo_setup(void)   /* @8308 */
{
    if (!clear_busy) {
        demo_p1_script = demo_input_p1; demo_p2_script = demo_input_p2;
        game_vars_clear(); flip_screen_set();
        players_active = 1; join_request = 1;
        difficulty = rank_at_start = rank = 2; lives_per_credit = 1; p1_lives = 0;
        demo_p1_timer = demo_p2_timer = 1;
        game_load_stage(); difficulty_init();                            /* stage 0: cleared at the end of the last demo or game */
        sub_step = 0; step_timer = 1;
    }
    frame_count = 0;
}
static void demo_blink_game_over(void)   /* @836A */
{
    static const u8 str_demo_game_over[] = "\0GAME@OVER?";
    if (frame_count & 0x10) demo_erase_game_over(); else text_draw_rom(str_demo_game_over, 0x2C00 + 0x284);
}
void demo_erase_game_over(void)   /* @8373 */
{ static const u8 str_demo_blank[] = "\0@@@@@@@@@?"; text_draw_rom(str_demo_blank, 0x2C00 + 0x284); }

static void demo_play(void)   /* @8349 */
{
    demo_blink_game_over();
    game_play();
    if (!all_players_out) return;
    demo_erase_game_over(); objects_clear(); game_vars_clear(); stage_vars_clear();
    clear_busy++; cmd_add(0, 0); game_step = 5;
}
static void scroll_reset(void)   /* @83B1 */
{ K1_CTRL[0] = K2_CTRL[0] = K1_CTRL[2] = K2_CTRL[2] = 0; k1_scroll_x = k1_scroll_y = 0; }

static void demo_end(void)   /* @8396 */
{
    if (clear_busy) return;
    palette_load_attract(); scroll_reset();
    dsw2_inv = ~IO_DSW2;                                                 /* read again */
    all_players_out = 0; attract_step++; game_step = sub_step = sub_step2 = 0;
}
static void attract_demo(void)   /* @82EA */
{
    static void (*const demo_step_table[6])(void) = { demo_init, demo_setup, stage_intro, game_level_start, demo_play, demo_end };          /* @82FC */
    CREDIT_ENDS_THIS();                                                  /* the stage variables are not cleared here; the next stage_start does it */
    demo_step_table[game_step]();
}

static void ranking_draw(void)   /* @83DB */
{
    static const u8 ranking_cmd_list[] = { 3, 0, 0x0A, 0, 2, 0, 1, 7, 0x0D, 0, 0xFF };
    if (clear_busy) return;
    palette_load_attract(); cmd_add_list(ranking_cmd_list);
    cmd_add(0x10, 3); cmd_add(2, 0); cmd_add(1, 0x0A);
    step_timer = 0x60; game_step++;
}
static void attract_ranking(void)   /* @83C3 */
{
    static void (*const ranking_step_table[3])(void) = { ranking_init, ranking_draw, ranking_wait };        /* @83D5 */
    CREDIT_ENDS_THIS();
    ranking_step_table[game_step]();
}

/* ======== game ======== */
static void game_new(void), game_stage_clear(void), game_continue(void), game_name_entry(void);
static void mode_game(void)   /* @8486 */
{
    static void (*const game_step_table[8])(void) = { game_new, game_load_stage, stage_intro, game_level_start, game_play, game_stage_clear, game_continue, game_name_entry };      /* @8491 */
    game_step_table[game_step]();
    sprites_build();
}

void cmd_add(u8 command, u8 parameter)   /* @84A1 no test for a full queue */
{ *cmd_q_write++ = command << 8 | parameter; if (cmd_q_write > &cmd_queue[31]) cmd_q_write = cmd_queue; }

void cmd_add_list(const u8 *x)   /* @84B4 */
{ for (; x[0] != 0xFF; x += 2) cmd_add(x[0], x[1]); }

static void game_new_reset(void)   /* @84CD */
{
    objects_clear(); read_difficulty_switch(); stage_vars_clear(); difficulty_init(); stage_time = 0;
    game_init_rank();                                                    /* sub_step + 1 */
}
static void game_new(void)   /* @84BE */
{ static void (*const game_new_table[3])(void) = { game_new_reset, game_init_clear, game_init_end }; game_new_table[sub_step](); }

void game_load_stage(void)   /* @84E2 */
{ palette_banks_0_1(); palette_load_stage(); stage_init_end(); /* game_step + 1 */ }

static void stage_music(void)   /* @851A */
{
    static const u8 stage_music_table[6] = { 0x47, 0x42, 0x47, 0x40, 0x40, 0x44 }, stage_music_type3_second[4] = { 0x46, 0x43, 0x43, 0x48 };
    if (!game_running) return;
    sound_request(stage_type == 3 && stage_variant ? stage_music_type3_second[stage6_section] : stage_music_table[stage_type]);
}
static void stage_enemy_list_init(void)   /* @8874 */
{ spawn_list_ptr = spawn_list_table[stage_type][stage_variant]; generators_init(); }

static void stage_intro_draw(void)   /* @8502 */
{ if (!clear_busy) { stage_start(); rank = rank_at_start; sub_step++; } }

static void stage_intro_end(void)   /* @8510 */
{ stage_enemy_list_init(); stage_music(); game_step++; sub_step = 0; }

static void stage_intro(void)   /* @84EF */
{
    static void (*const stage_intro_table[5])(void) = { stage_intro_text, stage_intro_wait, stage_intro_draw, stage_intro_clear, stage_intro_end };         /* @84F8 */
    stage_intro_table[sub_step]();
}

static void game_level_start(void)   /* @8542 */
{
    join_players(); lives_draw_active();
    cmd_add(0x10, game_running ? players_active : 3);                    /* top line with the scores */
    for (int i = 2; i < 0x3F2; i++) k2_ram_4C00[i] = 0;     /* @855A nobody reads this area */
    demo_p2_delay = 0x12E; frame_count = 0; game_step++; sub_step = 0;
}

void game_play(void)   /* @8574 one frame of play */
{ stage_frame(); play_objects(); play_collisions(); play_bookkeeping(); }

static void stage_clear_next(void)   /* @8594 */
{
    if (clear_busy) return;
    stage_palette++; color_anim_stop_all(); scroll_distance_reset(); stage++;       /* unread_109d = 0 as well */
    if (ending_step) { sub_step++; return; }
    game_step = 1; sub_step = sub_step2 = 0;
}
static void stage_clear_ending(void) { finale_run(); }   /* @85B5 ends with game_step 6, continue_count 3 */
static void game_stage_clear(void)   /* @8581 */
{ static void (*const stage_clear_table[3])(void) = { stage_end_init, stage_clear_next, stage_clear_ending }; stage_clear_table[sub_step](); }

/* ---- continue screen ---- */
static void shots_clear(void)   /* @85F0 the 18 player shots and 8 of the 12 records behind them */
{ objs_clear(shot(0), 0x1A); }

static void continue_setup(void)   /* @85D7 */
{ sound_request(0); sound_request(0x4A); stage_time = 0; objs_clear(foe(0), 0x1E); shots_clear(); continue_init(); }

static void score_to_old(u8 *rec)   /* @8678 */
{ for (int i = 0; i < 4; i++) { rec[i] = rec[SC_SCORE + i]; rec[SC_SCORE + i] = 0; } }

static void score_print(u8 player_bit)   /* @8687 */
{ cmd_add(4, player_bit); }                                              /* adds 0 points, that draws it */

static void bonus_score_reset(u8 *next_bonus)   /* @866A */
{
    for (int i = 0; i < 3; i++) next_bonus[i] = first_bonus[i];
    next_bonus[2 + 7] = 0;          /* @8675 BUG: rec[10] (1082 / 108E, unused). Meant: rec[SC_GIVEN] = next_bonus[7]. With "one extra life only" none can be won after a continue */
}

static void continue_poll(void)   /* @861F */
{
    game_poll_join();
    if (!continue_request) return;
    players_active = continue_request;
    continue_give_lives(); join_players();
    score_to_old(p2_score_rec); score_to_old(p1_score_rec);
    if (players_active & 1) { score_to_old(p1_score_rec); score_print(0x00); }      /* a second time: the kept score is 0 too */
    if (players_active & 2) { score_to_old(p2_score_rec); score_print(0x80); }
    bonus_score_reset(p1_score_rec + SC_NEXT_BONUS); bonus_score_reset(p2_score_rec + SC_NEXT_BONUS);
    game_step = 4; sub_step = 0;
}
static void continue_wait_start(void)   /* @8607 */
{
    if (continue_count >= 3) { sub_step++; return; }                     /* three continues used, or the ending was shown */
    continue_poll();
    if (game_step == 4) stage_music();
    continue_countdown_step();
}
static void game_continue(void)   /* @85BD */
{
    static void (*const continue_table[5])(void) = { continue_setup, continue_wait_start, the_end_init, the_end_wait, the_end_clear };      /* @85CD */
    continue_table[sub_step]();
    sprites_build();                                                     /* @85CA a second time in the same frame by mode_game: same result */
}

/* ---- clearing ---- */
static void clear_range(u16 from, u16 to) { while (from < to) MEM[from++] = 0; }
void objects_clear(void)   /* @8692 */
{ clear_range(0x1200, 0x1F80); clear_range(0x3300, 0x3800); clear_range(0x3B00, 0x3FC0); clear_range(0x5300, 0x5800); }       /* not 3FC0-3FFF (difficulty counters), 5B00-5FFF */
void game_vars_clear(void)   /* @86BC */
{ clear_range(0x1090, 0x10A0); clear_range(0x5B00, 0x6000); }
void stage_vars_clear(void)   /* @86D0 */
{ clear_range(0x10A0, 0x10F0); }

/* ---- name entry ---- */
static void name_entry_begin(void)   /* @8725 */
{ if (MEM[0x3399]) return; /* always 0 */ palette_load_attract(); objects_clear(); sub_step++; sub_step2 = 0; }
static void name_entry_clear(void)   /* @8735 */
{ clear_range(0x3300, 0x331F); clear_busy++; sub_step++; scroll_distance_reset(); cmd_add(0, 0); }

static void game_name_entry(void)   /* @86DC */
{
    static void (*const name_entry_table[6])(void) = { name_entry_begin, name_entry_clear, name_entry_init, name_entry, name_entry_end, game_to_attract };  /* @8719 */
    join_request = 0; p1_joined = p2_joined = 0;
    game_poll_start();
    if (game_step == 0) {                                                /* @86EA somebody bought a new game: reset everything but that */
        u8 j1 = p1_joined, j2 = p2_joined, r = join_request;
        game_to_attract();
        join_request = r; p1_joined = j1; p2_joined = j2; game_running = 1; main_mode = 2;
        attract_step = game_step = sub_step = sub_step2 = 0;             /* STD on main_mode clears 1002 too */
        return;
    }
    name_entry_table[sub_step]();
}
void game_to_attract(void)   /* @874E */
{
    sound_request(0); objects_clear(); stage_vars_clear(); game_vars_clear();
    game_running = players_active = join_request = 0;
    shadow_coin |= 0x40; IO_COIN_COUNTER = shadow_coin;                  /* no effect on this board, b6 is not wired to the latch; attract_init clears it one attract round later */
    main_mode = attract_step = 1; game_step = sub_step = sub_step2 = 0;
}

/* ======== input of a player, demo scripts ======== */
static bool demo_script(const u8 **script, u8 *timer, u8 *input, u8 *prev)
{   /* true = end mark just read. The new pair counts from the same call */
    *prev = *input;
    if (--*timer) return false;
    *input = (*script)[0]; *timer = (*script)[1]; *script += 2; return *timer == 0;
}
static void demo_p1_step(obj *x)   /* @87CF */
{ if (demo_script(&demo_p1_script, &demo_p1_timer, &demo_p1_input, &demo_p1_input_prev)) { x->type = 0xFF; x->step = 0; } }  /* end: the player dies. Seen: he is dead before */
static void demo_p2_step(void)   /* @87F2 no test of the end mark: 0 = 256 frames */
{ demo_script(&demo_p2_script, &demo_p2_timer, &demo_p2_input, &demo_p2_input_prev); }

void player_get_input(obj *x)   /* @8778 called with bank 6 selected */
{
    if (game_running) {
        if (x->sub == 0) { cur_input = p1_input; cur_input_prev = p1_input_prev; } else { cur_input = p2_input; cur_input_prev = p2_input_prev; }
    } else if (x->sub == 0) {
        if (!demo_no_p2 && demo_p2_delay) {
            if (demo_p2_delay == 1) {                                    /* player 2 joins the demo */
                extern const u8 player_body_by_state_p2_air_w0_loop[];
                IO_BANKSWITCH = 0;                                       /* @87A0 stays for the script below, whose bank is 6; no pair ends in this call (280, 355), so nothing is read */
                players_active |= 2; player2.sub = 1; player_record_init(&player2);
                player2.anim = (u16)(uintptr_t)player_body_by_state_p2_air_w0_loop;
            }
            demo_p2_delay--;
        }
        demo_p1_step(x); cur_input = demo_p1_input; cur_input_prev = demo_p1_input_prev;
    } else { demo_p2_step(); cur_input = demo_p2_input; cur_input_prev = demo_p2_input_prev; }
}

/* ======== command 0 ======== */
void cmd_clear_screen(u8 colour)   /* @8805 runs in the main loop */
{
    for (int i = 0; i < 0x400; i++) { K1_TILE_A[i] = K2_TILE_A[i] = 0x10; K1_COLOR_A[i] = K2_COLOR_A[i] = colour; }
    for (int r = 0; r < 32; r++) for (int c = 0; c < 5; c++) {           /* the 5 visible lines of the text column; chip 2: RAM */
        int i = r * 32 + c; K1_TILE_B[i] = k2_ram_4C00[i] = 0x10; K1_COLOR_B[i] = K2_WORK[i] = colour; }
    clear_busy = 0;
}

/* ======== players join ======== */
void join_players(void)   /* @8856 */
{
    extern const u8 player_body_by_state_p1_air_w0_loop[], player_body_by_state_p2_air_w0_loop[];
    player_setup();                                                      /* everybody in join_request */
    if (F(&player1, 5) == 0) player1.anim = (u16)(uintptr_t)player_body_by_state_p1_air_w0_loop;        /* new record (no weapon yet): first body picture */
    if (F(&player2, 5) == 0) player2.anim = (u16)(uintptr_t)player_body_by_state_p2_air_w0_loop;
}

/* ======== enemy generators: h, v, timer f5, direction (b7), kind ======== */
typedef struct { u8 h, v, timer, dir, kind; } gen_rec;
static void generators_load(obj *x, const gen_rec *u, u8 n)   /* @8937 generator_load_one @8943 */
{ for (; n; n--, x++, u++) { x->h = u->h << 8 | (x->h & 0xFF); x->v = u->v << 8 | (x->v & 0xFF); x->f5 = u->timer; x->dir = u->dir; x->kind = u->kind; } }
#define SET_HV(x, a, b) ((x)->h = (a) << 8 | ((x)->h & 0xFF), (x)->v = (b) << 8 | ((x)->v & 0xFF))

static void generators_init_none(void) {}   /* @889B */
static void generators_init_type0(void)   /* @889C the table at 88BB has the same pair for every stage_variant */
{
    static const gen_rec generators_type0_a[4] = { { 0xF8, 0x48, 0x00, 0x80, 0 }, { 0xF8, 0x48, 0x40, 0x80, 1 }, { 0xF8, 0x78, 0x80, 0x80, 0 }, { 0xF8, 0x78, 0x60, 0x80, 2 } };
    static const gen_rec generators_type0_b[4] = { { 0xE8, 0x48, 0x00, 0x00, 0 }, { 0xE8, 0x48, 0xC0, 0x00, 1 }, { 0xE8, 0x78, 0x80, 0x00, 0 }, { 0xE8, 0x78, 0xD0, 0x00, 2 } };
    generators_load(spawn_points, generators_type0_a, 4); generators_load(spawn_points_right, generators_type0_b, 4);
}
static void generators_init_type5(void)   /* @88EF two, one per side; h is also the first delay */
{
    obj *x = spawn_points;
    SET_HV(x, 0xA4, 0x84); x->f5 = 0xA4; x->dir = 0x00; x++;
    SET_HV(x, 0x3C, 0x84); x->f5 = 0x3C; x->dir = 0x80;
}
static void generators_type3_set_y(obj *x)   /* @8919 */
{ static const u8 v[4] = { 0x50, 0x68, 0x90, 0xD0 }; for (int i = 0; i < 4; i++) SET_HV(x + i, x[i].h >> 8, v[i]); }
static void generators_init_type3(void)   /* @890B */
{
    static const gen_rec generators_type3_a[4] = { { 0x0A, 0x40, 0x40, 0x80, 0 }, { 0x0A, 0x80, 0x60, 0x80, 0 }, { 0x0A, 0xA8, 0x80, 0x80, 0 }, { 0x0A, 0xE8, 0xA0, 0x80, 0 } };
    static const gen_rec generators_type3_b[4] = { { 0xF4, 0x40, 0xC0, 0x00, 0 }, { 0xF4, 0x80, 0xD0, 0x00, 0 }, { 0xF4, 0xA8, 0xE0, 0x00, 0 }, { 0xF4, 0xE8, 0xF0, 0x00, 0 } };
    generators_load(spawn_points, generators_type3_a, 4); generators_load(spawn_points_right, generators_type3_b, 4);
    if (stage_variant) { generators_type3_set_y(spawn_points); generators_type3_set_y(spawn_points_right); }
}
void generators_init(void)   /* @8884 */
{
    static void (*const generators_init_table[6])(void) = { generators_init_type0, generators_init_none, generators_init_none, generators_init_type3, generators_init_none, generators_init_type5 };
    generators_init_table[stage_type]();
}

/* ======== parts of a frame of play ======== */
void game_poll_join(void)   /* @8A86 */
{ join_check(); if (game_running) join_players(); }

static void play_objects(void)   /* @897C */
{
    status_text_update();
    if (!boss_dead) { game_poll_join(); continue_give_lives(); }         /* nobody joins after the boss is dead */
    players_update(); enemy_collisions(); foes_update();
}
/* math_divide @899C: bank 0, divide_word */

/* ---- sound queue ---- */
void sound_request(u8 number)   /* @89A3 */
{ if ((dsw3_inv & 0x04) || demo_sound_on || game_running) sound_enqueue(number); }
void sound_enqueue(u8 b)   /* @89B1 no test for a full queue */
{ *snd_q_write++ = b; if (snd_q_write > &snd_queue[63]) snd_q_write = snd_queue; }
void sound_send_next(void)   /* @89C1 one per frame; sound_dequeue @89CC */
{
    if (snd_q_read == snd_q_write) return;
    u8 b = *snd_q_read++; if (snd_q_read > &snd_queue[63]) snd_q_read = snd_queue;
    IO_SOUNDLATCH = b; IO_SOUND_IRQ = 0;
}

/* ---- end of the frame ---- */
static void play_count_time(void)   /* @8A22 */
{ if (frame_count == 0 && stage_time != 0xFF) stage_time++; }
static void play_time_limit(void)   /* @8A2F 15872 frames; a death sets stage_time back to $29 */
{
    if (stage_type == 5 || stage_time < 0x3E) return;
    if (player1.status >= 0xC0) player1.type = 0xFF;                     /* dying */
    if (player2.status >= 0xC0) player2.type = 0xFF;
}
static void play_time_and_rank(void)   /* @89FE */
{
    play_count_time(); play_time_limit();
    if (stage_time & (stage_time > 0x2D ? 1 : 7) || frame_count) return;
    if (++rank > 0x0F) rank = 0x0F;                                      /* every 2048, later every 512 frames */
}
extern u8 tmp54;
static void play_check_bonus(void)   /* @89F0 */
{ tmp54 = 0; extra_life_check(); if (tmp54) sound_request(3); }
static void play_bookkeeping(void)   /* @89E3 */
{ play_time_and_rank(); play_check_bonus(); game_over_check(); }

/* ---- collisions by stage type ---- */
static void collide_normal(void)   /* @8A7C */
{ hit_shots_soldiers(); hit_bullets_players(); hit_soldiers_players(); }

static void collide_shots_type5(void)   /* @8A94 player shots against the first 8 foes of a corridor */
{
    for (int i = 0; i < 18; i++) {
        obj *s = shot(i); if (s->status < 0xC0) continue;
        for (int k = 0; k < 8; k++) {
            obj *u = foe(k); if (u->status < 0xC0) continue;
            if ((u8)(PX(u->h) + 0x0F - s->f5 + 4) > 9) continue;         /* dh -4 ... 5 */
            if ((u8)(PX(u->v) + 0x14 - s->f6 + 8) > 0x11) continue;      /* dv -8 ... 9 */
            s->status = 0; u->step = -1; u->sub = 0; u->status &= ~0x40;
            if (u->type == 5) item_drop_24((frame_count & 3) + 1, u);
            sound_request(0x1E); cmd_add(4, s->type ? 0x82 : 0x02);      /* 500 points for the player who fired */
            break;
        }
    }
}
static void collide_type5(void)   /* @8A6E */
{
    while ((MEM[0x6232] << 8 | MEM[0x6233]) == 0) ;                      /* bank 0, inside the palette RAM test (F220): ROM cut out -> hangs in the interrupt, watchdog reset */
    collide_shots_type5(); hit_shots_objects(); hit_bullets_type5();
}
static void play_collisions(void)   /* @8A54 also clears unread_1098 */
{ if (stage_type == 5) collide_type5(); else collide_normal(); }         /* table collision_table @8A62 */

/* Not called: 8151 (LDY without use), 85F9 (clear 1200-1F7F). */
