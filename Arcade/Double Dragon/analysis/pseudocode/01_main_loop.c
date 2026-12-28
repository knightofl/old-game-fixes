/* Fixed ROM 8000-8FFF: reset, interrupts, attract mode, main loop, stage end, continue, coins, player update.
 * "Pass" = one run of the main loop, at best one per frame. goto-like jumps of the original (all of them drop nothing from the stack
 * except where noted) are written as calls to functions that do not return. */
#include "dd.h"

/* ---- hardware */
extern volatile u8 IO_P1, IO_P2, IO_EXTRA, IO_DSW0, IO_DSW1;                                  /* all switches active low */
extern volatile u8 IO_BANKSWITCH, IO_NMI_ACK, IO_FIRQ_ACK, IO_IRQ_ACK, IO_SOUNDLATCH;
extern void irq_mask(void), irq_enable(void), firq_enable(void), stack_reset(void);           /* ORCC / ANDCC / LDS #$0FFF */

/* ---- variables of this range */
extern u8 nmi_state;                                /* b0 frame ready, b1 transferred, b5 FIRQ runs, b7 NMI runs */
extern u8 nmi_enable, nmi_enable_save;              /* b7: the NMI may transfer */
extern u8 nmi_busy;                                 /* written only */
extern volatile u8 sub_done;                        /* set by the IRQ: sprite list complete */
extern u8 bank_shadow, credits;                     /* credits is BCD */
extern u8 coin_bits, coin_count[2];
extern u8 hiscore[3];
extern u8 start_blink_timer, start_blink_phase;
extern u16 continue_timer, demo_timer;
extern u8 stage_ending, stage_end_phase, stage_end_ready, sign_active, wall_broken, intro_ready;
extern u16 clock_time;                              /* clock_hi:clock_lo, BCD */
extern u8 pal_set_spr, pal_set_fg, pal_set_bg, pal_queue_n;
extern u8 ending_flags;                             /* $0B03, b7: the ending has left the game picture */
extern u8 com_sprite_n;                             /* shared RAM, reads $FF while the sprite CPU runs */
extern u8 p1_marker, p2_marker;                     /* +0 of the item records 18 and 19 */
extern u8 col_surface, col_floor, col_floor2;       /* results of the map test; col_floor = $0B4D */
extern u16 col_out_x, col_out_y, col_out_z;
extern struct { u16 ox, oy, oz, nx, ny, nz; u8 facing; } col_in;                              /* $0B31 */
extern u8 cam_xf, cam_yf;                           /* 1/256 pixel */
extern u8 climb_dir;                                /* tmp15, argument of climb_move */

/* ---- other ranges */
extern void delay_frames(u8 n);
extern void clear_zp_tail(void), clear_fg_vram(void), clear_bg_vram(void), clear_sprites(void), mem_clear(void *p, u16 n);
extern void flip_screen_set(void), palette_sets_init(void), palette_sets_load(void), palette_queue_flush(void);
extern void scroll_regs_nmi(void), copy_sprites(void), hiscore_init(void), hiscore_show(void), selftest(void);
extern void title_sequence(void), title_draw(void), text_print(u8 message), print_number(u8 field);
extern void stage_scroll_init(void), hud_draw(void), hud_draw_lives(void), hud_draw_energy(void), clock_init(void), clock_update(void);
extern void draw_list_send(void), draw_list_add(obj *o), sprites_hide_rest(u8 old_n);
extern void hits_check(void), enemies_update(void), enemies_spawn(void), stage_items_update(void), items_update(void);
extern void mission_events_run(void), player_markers(void), msg_slots_run(void), sign_update(void), sign_draw(u8 on), scroll_update(void);
extern void b3_item0f_update(void), b3_ending_object_update(void);
extern u8 ending_update(void);                      /* 0 = the ending has the control */
extern void stage_end_update(void), score_add(obj *p, u8 index), name_entry_update(obj *p);
extern bool final_duel_check(obj *loser);
extern void intro_door_init(void), intro_door_update(void), intro_players_init(void), intro_players_walk(void), intro_kidnap_update(void);
extern void player_respawn_place(obj *p), player_time_over(obj *p), player_touch_item(obj *p), object_bullet_contact(obj *p), damage_apply(obj *p);
extern void floor_probe(obj *p), floor_conveyor(obj *p), floor_pit_4(obj *p), floor_hazard_5(obj *p), player_leave_screen(obj *p);
extern bool floor_pit_6(obj *p), player_double_tap(obj *p);
extern u8 input_read(obj *p);                       /* b6-b4 buttons 3-1, b3 right, b2 left, b1 up, b0 down */
extern void state_begin(obj *o), object_move(obj *o), load_hitbox(obj *o), col_map_check(void);
extern void clamp_y_mission_x0f(obj *o), clamp_y_final(obj *o), clamp_bottom_mission1(obj *o);
extern void climb_move(obj *p), climb_step_top(obj *p), climb_step_bottom(obj *p), player_grab_from_behind(obj *p);
extern void (*const player_state_rest[0x19])(obj *);   /* 1-$18 of player_state_tbl, other ranges; see the list at player_update */

[[noreturn]] static void attract_start(void), credit_wait_start(void), game_start(void), mission_start(void), play_start(void), main_loop(void);
[[noreturn]] static void demo_end(void), stage_end(void), stage_end_resume(void), all_players_out(void), game_over(void);
static void coin_poll(void), player_update(obj *p), player_step(obj *p), player_out(void), prompt_blink(void), player_try_join(obj *p);
static void h_state_walk(obj *p), attack_buttons(obj *p), walk_check_edge(obj *p);

static u8 bcd_dec(u8 v) { return (v & 15) ? v - 1 : v ? v - 7 : 0x99; }                       /* ADDA #$99, DAA */
static u8 bcd_add(u8 a, u8 b, bool *carry)
{
    unsigned lo = (a & 15) + (b & 15), s = a + b; if (lo > 9) s += 6;
    if (s > 0x9F) s += 0x60;
    *carry = s > 0xFF; return (u8)s;
}
static void bank(u8 n) { bank_shadow = (bank_shadow & 0x1F) | n << 5; IO_BANKSWITCH = bank_shadow; }

/* ============================================================ reset and interrupts */

[[noreturn]] void reset(void)                       /* @8000 */
{
    nmi_enable = 0; IO_BANKSWITCH = 0; irq_mask();
    IO_IRQ_ACK = IO_NMI_ACK = IO_FIRQ_ACK = 0;
    stack_reset();                                  /* @8018 */
    clear_zp_tail(); clear_fg_vram(); clear_bg_vram(); clear_sprites();
    flip_screen_set(); palette_sets_init();
    irq_enable();
    bank_shadow &= 0xE7; IO_BANKSWITCH = bank_shadow;   /* sprite CPU in reset, not halted */
    bank_shadow |= 0x08; IO_BANKSWITCH = bank_shadow;   /* and released */
    selftest();                                     /* @8040 a jump: the RAM test destroys the stack. It comes back at $8043 */
    delay_frames(0x20);
    bank(3); hiscore_init(); bank(0);
    irq_enable(); firq_enable();
    attract_start();
}

void nmi_vblank(void)                               /* @8056 */
{
    if (nmi_enable & 0x80 && !(nmi_state & 0x80)) {
        nmi_state |= 0x80; nmi_busy++;
        if (nmi_state & 1) {                        /* @806A a finished frame */
            u8 keep = bank_shadow;
            scroll_regs_nmi(); bank(0);             /* bank0_push_nmi: the interrupted code may be in any bank */
            copy_sprites(); palette_queue_flush(); palette_sets_load();
            bank_shadow = keep; IO_BANKSWITCH = keep;
            nmi_state |= 2; nmi_busy = 0;           /* without a frame nmi_busy is not cleared; nobody reads it */
        }
        nmi_state &= 0x7F;                          /* @8088 */
    }
    IO_NMI_ACK = 0;
}

void firq_timer(void)                               /* @8092 every 8 scanlines */
{
    if (!(nmi_state & 0x20)) { nmi_state |= 0x20; coin_poll(); nmi_state &= 0xDF; }
    IO_FIRQ_ACK = 0;
}

void irq_sprite_cpu(void) { sub_done = 1; IO_IRQ_ACK = 1; }   /* @80B0 */
void swi_unused(void) { }                                     /* @80B9 */

/* ============================================================ attract mode and start page */

static void sound_silence(void)                     /* inline at $80BA and $8144 */
{
    IO_SOUNDLATCH = 0xFF; for (u8 n = 0xFF; n; n--) { } IO_SOUNDLATCH = 0xFE;     /* music off, effects off */
}
static void credit_number_draw(void) { print_number(4); }                       /* @8436 */
static void credit_draw(void) { text_print(1); credit_number_draw(); }          /* @8431 CREDIT */

[[noreturn]] static void attract_start(void)        /* @80BA */
{
    sound_silence();
    u8 h0 = hiscore[0], h1 = hiscore[1], h2 = hiscore[2], bs = bank_shadow;
    clear_zp_tail();
    hiscore[0] = h0; hiscore[1] = h1; hiscore[2] = h2; bank_shadow = bs;
    sound(1);                                       /* @80DE silent when the demo sound switch is off */
    in_game = 0; player_mask = 0; player1.status = player2.status = 0;
    flip_screen_set(); clear_bg_vram(); clear_sprites(); clear_fg_vram();
    mission = area_no = section = 0;
    palette_sets_init(); palette_sets_load();
    title_sequence();
    text_print(6);                                  /* copyright */
    stage_end_phase = 10;                           /* used as a loop counter here */
    do { text_print(7); delay_frames(0x18); text_print(0x87); delay_frames(8); } while (--stage_end_phase);   /* @8110 INSERT COIN */
    delay_frames(0xFF); delay_frames(0x20);
    clear_bg_vram(); clear_fg_vram(); clear_sprites(); delay_frames(1);
    game_start();                                   /* the demo */
}

static const u8 blink_time_tbl[2] = { 0x40, 8 };    /* @882D text on, off */

[[noreturn]] static void credit_wait_start(void)    /* @8144 */
{
    sound_silence();                                /* the stack is not reset */
    player1.status = player2.status = 0; player_mask = 0;
    flip_screen_set(); clear_bg_vram(); clear_sprites(); mission = 0;
    palette_sets_init(); palette_sets_load(); clear_fg_vram(); title_draw();
    for (;;) {                                      /* @8172 once per frame */
        IO_SOUNDLATCH = 0xFF;
        start_blink_timer++;
        u8 off = start_blink_phase & 1;
        if (start_blink_timer >= blink_time_tbl[off]) {
            start_blink_timer = 0;
            start_blink_phase ^= 1;
            u8 msg = start_blink_phase & 0x80 ? (credits == 1 ? 3 : 4) : 2;     /* 1 PLAYER ONLY / ONE OR TWO PLAYERS / PUSH START BUTTON */
            if (!off) { start_blink_phase ^= 0x80; msg = 0x84; }                /* erase; the longest text covers all; then the other one */
            text_print(msg);
        }
        credit_draw(); delay_frames(1);             /* @81C7 */
        u8 start = ~IO_P1 & 0xC0;
        if (start == 0x40) { player_mask |= 1; break; }
        if (start == 0x80 && credits >= 2) { player_mask |= 0x83; credits = bcd_dec(credits); break; }   /* @81E7 */
    }
    credits = bcd_dec(credits);
    game_start();
}

/* ============================================================ game and mission start */

static u8 lives_from_dsw(void)                      /* @825B the original writes it to tmp0 / tmp1 for player 1 / 2 / both */
{
    static const u8 lives_tbl[4] = { 1, 2, 3, 0x99 };                           /* @827B spare lives; $99 = endless */
    return lives_tbl[(u8)~IO_DSW1 >> 6];
}

[[noreturn]] static void game_start(void)           /* @8201 */
{
    static const u8 difficulty_tbl[4] = { 1, 2, 0, 3 };                         /* @8257 0 easy ... 3 hardest */
    if (!in_game) player_mask = 0x83;
    player1.lives = player2.lives = lives_from_dsw();
    if (!(player_mask & 0x80)) player2.lives = 0;
    difficulty = difficulty_tbl[~IO_DSW1 & 3];
    /* @822B energy = $40 and score = 0 are set here too, without effect: the clear below removes them */
    if (in_game) { area_no = mission = section = 0; stage_flags = 0; }

    u8 l1 = player1.lives, l2 = player2.lives;      /* @827F */
    nmi_enable = 0;
    mem_clear(&player1, 0xACF);                     /* $03A2-$0E70 */
    mem_clear((void *)0x60, 0x20);                  /* msg_slots */
    clear_sprites(); clear_fg_vram(); clear_bg_vram(); flip_screen_set();
    player1.lives = l1; player2.lives = l2;
    pal_queue_n = 0; palette_sets_init();
    /* @82B8 status & $83 (is 0 already) and the same clear once more: no further effect */
    mission_start();
}

static void mission_intro(void);

[[noreturn]] static void mission_start(void)        /* @82E5 */
{
    static const u8 mission_palette_tbl[8] = { 0, 1, 2, 3, 0, 1, 2, 3 };        /* @8362 */
    static const u8 mission_music_tbl[4] = { 9, 7, 0xA, 0xD };                  /* @835E */
    pal_set_spr = mission_palette_tbl[mission];
    if (mission == 0) pal_set_bg = mission_palette_tbl[4];                      /* the scroll code sets the others */
    pal_set_fg = 0; palette_sets_load();
    stage_scroll_init(); hud_draw(); clock_init(); hud_draw_lives();
    player1.status &= 0x5F; player2.status &= 0x5F;
    if (mission == 0 || mission == 3) mission_intro();
    if (player1.on & 0x80) { p1_marker = 0x80; player1.energy = 0x35; }         /* @8329 */
    if (player2.on & 0x80) { p2_marker = 0x80; player2.energy = 0x35; }
    if (!in_game) { demo_timer = 0x458; sound(1); } else sound(mission_music_tbl[mission]);
    play_start();
}

static void sub_cpu_halt_wait(void)                 /* @8A8C */
{
    bank_shadow |= 0x10; IO_BANKSWITCH = bank_shadow;
    while (IO_EXTRA & 0x10) { }
}

/* second half of a pass, the same code at $83C1, $8519 and $8624 */
static void frame_finish(u8 old_sprites)
{
    while (!sub_done) { }
    sub_cpu_halt_wait();
    sprites_hide_rest(old_sprites);                 /* blank what the last list had more */
    nmi_state |= 1; IO_NMI_ACK = 0;
    while (!(nmi_state & 2)) { }
}

static void mission_intro(void)                     /* @84E4 missions 1 and 4 */
{
    static const u8 intro_erase_msg_tbl[2] = { 0x90, 0x93 };                    /* @854E MISSION 1, MISSION 4 */
    if (mission == 0) { pal_set_spr = 5; intro_door_init(); }
    intro_players_init();
    nmi_enable |= 0x80;
    do {                                            /* @84FA */
        sub_done = 0; nmi_state = 0;
        u8 old = com_sprite_n;
        draw_list_send();
        intro_door_update(); intro_players_walk(); intro_kidnap_update();
        sprites_hide_rest(0);                       /* @8510 B is whatever is left; no effect, the shared RAM is not readable now */
        scroll_update(); credit_draw();
        frame_finish(old);
        frame_count++;
    } while ((intro_ready & 3) != 3);
    text_print(intro_erase_msg_tbl[mission & 1]);
}

/* ============================================================ main loop */

static void players_update(void)                    /* @846A */
{
    cur_player = 0; player_step(&player1);
    if (player_mask & 0x80) { cur_player = 1; player_step(&player2); return; }
    player2.status = 0x80; player2.lives = 0;       /* @8476 one player game: he may join */
    cur_player = 1; player_try_join(&player2); prompt_blink();
}

static void demo_energy_refill(void) { if (!in_game) player1.energy = player2.energy = 0x99; }      /* @8A7F */

[[noreturn]] static void play_start(void)           /* @836A */
{
    nmi_enable |= 0x80; stage_ending = 0;
    main_loop();
}

[[noreturn]] static void main_loop(void)            /* @8375 */
{
    for (;;) {
        sub_done = 0; nmi_state = 0;
        u8 old = com_sprite_n;
        draw_list_send();                           /* the picture is one pass behind the logic */
        hits_check(); players_update(); enemies_update(); enemies_spawn();
        stage_items_update(); items_update(); mission_events_run(); clock_update();
        player_markers(); hud_draw_energy(); msg_slots_run(); sign_update();
        credit_number_draw(); scroll_update(); demo_energy_refill();
        if (mission == 3) { b3_item0f_update(); b3_ending_object_update(); }
        frame_finish(old);                          /* @83C1 */
        frame_count++;
        if (stage_flags & 0xC0 && !enemy_count) { player1.status |= 0x40; player2.status |= 0x40; }    /* @83DF section won */
        u8 s1 = player1.status, s2 = player2.status;                            /* @83FB b7 out, b6 stage finished */
        if (s1 & s2 & 0x80) all_players_out();
        if ((s1 | s2) & 0x40) stage_end();
        if (!in_game && --demo_timer == 0) demo_end();
    }
}

[[noreturn]] static void demo_end(void)             /* @843C */
{
    nmi_enable = 0;
    IO_SOUNDLATCH = 0xFF; clear_fg_vram(); clear_bg_vram(); clear_sprites(); IO_SOUNDLATCH = 0xFE;
    bank(3); hiscore_show(); bank(0);               /* 319 frames */
    attract_start();
}

/* ============================================================ status of a player */

static void player_respawn(obj *p)                  /* @84C2 */
{
    if ((~IO_DSW1 & 0xC0) != 0xC0) p->lives = bcd_dec(p->lives);                /* both switches on = endless */
    player_respawn_place(p); p->status = 0;
    if (clock_time == 0) clock_init();
}

static void player_step(obj *p)                     /* @849C */
{
    if (!(p->on & 0x80)) p->status |= 0x80;
    if (!(p->status & 0xC0)) { player_update(p); return; }
    if (!(p->status & 0x80)) stage_end();           /* @84B1 duel lost by player 1; 7 bytes stay on the stack */
    if (p->lives == 0) player_out(); else player_respawn(p);
}

static void player_out(void)                        /* @8705 */
{
    static const u8 and_mask[2] = { 0xFE, 0xFD };   /* @87BD */
    obj *p = cur_player ? &player2 : &player1;
    if (p->status & 0x20 && p->lives == 0) { name_entry_update(p); return; }
    player_mask &= and_mask[cur_player];
    if (final_duel_check(p)) return;                /* the partner has won the game */
    prompt_blink(); player_try_join(p);
}

static void player_try_join(obj *p)                 /* @874B */
{
    static const u8 or_mask[2] = { 0x01, 0x82 }, prompt_erase_tbl[2] = { 0x8B, 0x8C };   /* @87BF @87BB */
    u8 start = ~IO_P1 & 0xC0;
    if (!credits || !start) return;
    if (cur_player ? start == 0x40 : start != 0x40) return;                     /* both buttons count for player 2 only */
    credits = bcd_dec(credits);                     /* @8767 */
    p->lives = lives_from_dsw();
    F(p, 0x4D) = 0; p->status = 0; p->score[0] = p->score[1] = p->score[2] = 0;
    print_number(cur_player ? 5 : 0);
    player_mask |= or_mask[cur_player];
    text_print(prompt_erase_tbl[cur_player]);
    player_respawn_place(p); clock_init();
}

static void prompt_blink(void)                      /* @87C1 GAME OVER in turn with INSERT COIN / PUSH nP; the timer is shared */
{
    static const u8 msg[2][3] = { { 0x09, 0x0B, 0x18 }, { 0x0A, 0x0C, 0x19 } }, msg_one[2] = { 0x19, 0x0C };    /* @882F @8835 */
    u8 off = start_blink_phase >> 7, m;
    if (++start_blink_timer < blink_time_tbl[off]) return;
    start_blink_timer = 0;
    if (!(player_mask & 0x80)) m = msg_one[credits ? 0 : 1];
    else m = msg[cur_player][start_blink_phase & 1 ? (credits ? 2 : 1) : 0];
    if (off) start_blink_phase ^= 0x80;             /* @881F print it */
    else { m = cur_player ? 0x8C : 0x8B; start_blink_phase ^= 0x81; }           /* @880D erase, other text next */
    text_print(m);
}

[[noreturn]] static void all_players_out(void)      /* @8837 */
{
    nmi_enable = 0;
    /* b6 = name entry of player 1, b5 = of player 2; but b6 of player 2 (section won) gets in as well: soft lock, see bugs */
    u8 a = ((u8)(player1.status << 1) | player2.status) & 0x60;
    if (!a && !(player1.lives | player2.lives)) game_over();
    cur_player = 0;
    if (player1.lives) player_respawn(&player1);
    else if (player1.status & 0x20) name_entry_update(&player1);
    cur_player = 1;                                 /* @8866 */
    if (player2.lives) { player_respawn(&player2); a = 0; }                     /* A = clock_hi, always 0 */
    else { a = player2.status & 0x20; if (a) { name_entry_update(&player2); a = frame_count; } }
    /* name_entry_update leaves frame_count in A except on its last call (then status & $CF) */
    cur_player = 0;                                 /* @887F the saved status bits were meant to be tested here */
    if (a & 0x40 && !player1.lives) player_out();
    cur_player = 1;
    if (a & 0x20 && !player2.lives) player_out();
    play_start();
}

/* ============================================================ stage end */

static void ending_name_entry(void)                 /* @86D8 */
{
    if (mission != 3 || (player_mask & 3) == 3) return;
    cur_player = 0; if (player1.status & 0x20) name_entry_update(&player1);
    cur_player = 1; if (player2.status & 0x20) name_entry_update(&player2);
}

[[noreturn]] static void stage_end(void)            /* @8550 */
{
    static const u8 bonus_msg_tbl[4] = { 0x15, 0x16, 0x17, 0xFF };              /* @86CC 3000, 5000, 8000 */
    static const u8 bonus_score_tbl[4] = { 0x15, 0x17, 0x1A, 0 };               /* @86D4 */
    static const u8 stage_end_sound_tbl[4] = { 0xE, 0xE, 0xE, 0xFF };           /* @86D0 */
    stage_ending = 0x80;
    IO_SOUNDLATCH = 0xFE; for (u8 n = 0xFF; n; n--) { }
    sign_draw(0); sign_active = 0; wall_broken = 0;
    sound(0xC);
    bool quiet = mission == 2 && section == 0;      /* first part of mission 3 */
    if (mission != 3 && !quiet) {
        area_no = 0; nmi_enable &= 0x7F;            /* @857C */
        u8 m = bonus_msg_tbl[mission];
        if (m != 0xFF) {
            text_print(m); text_print(0x14); delay_frames(0x40);                /* BONUS POINT */
            text_print(m | 0x80); text_print(0x94);
            if (player1.on & 0x80) score_add(&player1, bonus_score_tbl[mission]);
            if (player2.on & 0x80) score_add(&player2, bonus_score_tbl[mission]);
        }
    }
    if (!quiet && stage_end_sound_tbl[mission] != 0xFF) sound(stage_end_sound_tbl[mission]);   /* @85D1 */
    stage_end_resume();
}

[[noreturn]] static void stage_end_resume(void)     /* @85E8 also after a continue */
{
    nmi_enable |= 0x80;
    do {                                            /* @85F0 */
        sub_done = 0; nmi_state = 0;
        u8 old = com_sprite_n;
        draw_list_send(); mission_events_run();
        u8 normal = ending_update();
        if (mission == 4) ending_name_entry();      /* returns at once */
        else if (normal) {
            stage_end_update();                     /* next step, moves the players; writes stage_end_phase = $FF at the end */
            enemies_update(); items_update(); enemies_spawn(); credit_draw(); scroll_update(); b3_ending_object_update();
            ending_name_entry();
        }
        frame_finish(old);                          /* @8624 */
        if (!(stage_end_phase & 0x3F) && !((player1.on | player2.on) & 0x80) && !(player1.lives | player2.lives)) game_over();
        frame_count++;                              /* @8659 */
    } while (stage_end_phase != 0xFF);

    bool duel = mission == 3 && area_no && (player_mask & 3) == 3;              /* @8662 */
    if (duel) { stage_flags &= 0x3F; nmi_enable &= 0x7F; delay_frames(0x80); text_print(0x8F); }   /* LET'S FIGHT */
    else stage_flags = 0;
    stage_end_phase = stage_end_ready = 0;
    if (mission == 4) {                             /* @8699 game complete */
        stage_flags = 0; nmi_enable = 0;
        if (credits) credit_wait_start();
        attract_start();
    }
    if (!duel) mission_start();
    sound(9); play_start();                         /* @86C4 no new set-up */
}

/* ============================================================ game over, continue */

static void continue_blink(void)                    /* @8933 */
{
    u8 off = start_blink_phase & 1;
    if (++start_blink_timer >= blink_time_tbl[off]) {
        u8 erase = off ? 0 : 0x80;
        start_blink_timer = 0; start_blink_phase ^= 1;
        text_print(0x21 | erase);
        if (player_mask & 0x80) text_print(0x22 | erase);
    }
    print_number(4);
}

[[noreturn]] static void game_over(void)            /* @889E */
{
    nmi_enable = 0;
    text_print(0x8B); text_print(0x8C);
    text_print(9); if (player_mask & 0x80) text_print(10);                      /* GAME OVER */
    delay_frames(0x80);
    text_print(0x8B); text_print(0x8C);
    continue_timer = 0x280;
    if (!(mission == 3 && section)) do {            /* @88D8 no continue in the duel */
        bool in;
        continue_blink();
        cur_player = 0; player_try_join(&player1); in = player1.on & 0x80;
        if (!in && player_mask & 0x80) { cur_player = 1; player_try_join(&player2); in = player2.on & 0x80; }
        if (in) {                                   /* @891D */
            text_print(0x8B); text_print(0x8C);
            if (stage_ending) stage_end_resume();
            play_start();
        }
        delay_frames(1);
    } while (--continue_timer);
    clear_bg_vram(); clear_fg_vram(); clear_sprites();                          /* @8909 */
    if (credits) credit_wait_start();
    in_game = 0; attract_start();
}

/* ============================================================ coins (inside the FIRQ) */

static u8 coin_read(void) { return ((~IO_P2 >> 1) & 0x60) | ((u8)~IO_EXTRA & 1) << 7; }    /* b7 service, b6 coin 2, b5 coin 1 */

static u8 coin_sample(void)                         /* @8A58 */
{
    for (u16 n = 0x1F9; n; n--) { }                 /* 2 ms */
    return coin_read() & coin_bits;
}

static void coin_poll(void)                         /* @897C */
{
    static const u8 coins_needed_tbl[8] = { 1, 1, 1, 1, 1, 2, 3, 4 };           /* @8A6F by the inverted switches */
    static const u8 credits_given_tbl[8] = { 1, 2, 3, 4, 5, 1, 1, 1 };          /* @8A77 */
    bool carry;
    nmi_enable_save = nmi_enable;
    u8 bits = coin_read();
    if (!bits) goto out;
    coin_bits = bits; nmi_enable = 0;
    for (u8 i = 0; i < 4; i++) if (!coin_sample()) goto out;
    while (coin_read()) { }                         /* @89B5 the game stands still until the switch opens */
    IO_SOUNDLATCH = 2;
    u8 chute = 0, price = 0;                        /* service coin: price 0, counted in chute 0 */
    if (!(coin_bits & 0x80)) {
        price = ~IO_DSW0 & 0x3F;
        if (coin_bits & 0x40) { chute = 1; price >>= 3; }
    }
    price &= 7;
    if (++coin_count[chute] < coins_needed_tbl[price]) goto out;
    coin_count[chute] = 0;
    credits = bcd_add(credits, credits_given_tbl[price], &carry);
    if (carry) credits = 0x99;
    if (!(ending_flags & 0x80)) { u8 keep = bank_shadow; bank(0); credit_number_draw(); bank_shadow = keep; IO_BANKSWITCH = keep; }
    if (!in_game) {                                 /* @8A29 leave the attract mode; the interrupt never returns */
        stack_reset(); nmi_enable = 0; IO_IRQ_ACK = 0;
        nmi_state = 0x44;                           /* b5 off; b6 and b2 have no meaning */
        in_game++; irq_enable(); firq_enable();
        delay_frames(1); bank(0);
        credit_wait_start();
    }
out:
    nmi_enable = nmi_enable_save;                   /* @8A4F */
}

/* ============================================================ player update */

static void player_read_input(obj *p)               /* @8B62 */
{
    static const u8 stick_direction_tbl[16] = { 0, 5, 1, 0, 7, 6, 8, 0, 3, 4, 2, 0, 0, 0, 0, 0 };     /* @8B94 1 = up, clockwise */
    u8 in = input_read(p), b = in & 0x70;
    p->held = b; p->pressed = (b & ~p->f44) >> 4; p->f44 = b;
    p->stick = F(p, 0x50) = stick_direction_tbl[in & 15];
    random8();                                      /* stirs the generator */
}

/* player_state_tbl @8B30: 0 and $0E h_state_walk, 1 knocked, 2 hit, 3 dazed, 4 get up, 5 lying, 6 hold, 7 and 8 attack, 9 hold from behind,
 * $0A held, $0B falls out of the map, $0C, $10, $12-$15 and $17 hidden partner, $0D pick up, $0F and $11 airborne, $16 lift item, $18 sinks */
static void run_state(obj *p, u8 s) { if (s == 0 || s == 0xE) h_state_walk(p); else player_state_rest[s](p); }

/* Keeps X in the picture. Also writes the screen position to +$38 / +$3A (8.8, $10-$C1): recomputed by scroll_update before any use. */
static void player_screen_clamp(obj *p)             /* @8CE9 */
{
    u16 sx = (u16)((p->x & 0xFF) << 8 | p->xf) - (u16)((cam_x & 0xFF) << 8 | cam_xf);
    u16 sy = (u16)((p->y & 0xFF) << 8 | p->yf) + (u16)((p->z & 0xFF) << 8 | p->zf) - (u16)((cam_y & 0xFF) << 8 | cam_yf);
    if (sx >= 0xC100) sx = 0xC100;
    if (sx < 0x1000) sx = 0x1000;
    if (sy >= 0xC100) sy = 0xC100;
    if (sy < 0x1000) sy = 0x1000;
    W(p, 0x38) = sx; W(p, 0x3A) = sy;
    if (p->x > (u16)(cam_x + 0xC1)) p->x = cam_x + 0xC1;                        /* @8D5D */
    if (p->x <= (u16)(cam_x + 0x30)) p->x = cam_x + 0x30;
}

static void player_update(obj *p)                   /* @8A9D */
{
    bool my_turn = (frame_count & 1) != cur_player;
    player_read_input(p);
    if (my_turn) {
        if (p->type != 0x16) p->type = cur_player;  /* $16 = pictures of the sinking */
        player_time_over(p); player_touch_item(p); object_bullet_contact(p);
    }
    damage_apply(p);                                /* @8AC0 */
    if (p->weapon) ((obj *)(uintptr_t)p->item)->facing = p->facing;
    u8 s = p->state & 0x3F;
    if (s >= 0x19) { p->state = 0; s = 0; }         /* never */
    if (s == 0 || my_turn) {                        /* @8AEC */
        run_state(p, s);
        floor_probe(p); floor_conveyor(p); floor_pit_4(p); player_leave_screen(p); player_screen_clamp(p);
        if (!floor_pit_6(p)) floor_hazard_5(p);
    }
    bool draw = true;                               /* @8B0A */
    if ((p->on & 0xC0) != 0xC0) {                   /* protected after a respawn, +$2C passes */
        if (--F(p, 0x2C) == 0) p->on |= 0x40;
        draw = frame_count & 4;
    }
    if (draw) draw_list_add(p);
    F(p, 0x34) &= 0x0C;
}

static const u8 weapon_plain_pose_tbl[8] = { 0xFF, 0xFF, 0xFF, 0, 0xFF, 0, 0, 0xFF };     /* @8BF0 0 = heavy (drum, box, rock) */
static bool heavy(const obj *p) { return p->weapon < 8 && weapon_plain_pose_tbl[p->weapon] == 0; }

void move_with_map(obj *o)                          /* @8CA1 */
{
    col_in.ox = o->x; col_in.oy = o->y; col_in.oz = o->z; col_in.facing = o->facing;
    object_move(o);
    clamp_y_mission_x0f(o); clamp_y_final(o); clamp_bottom_mission1(o);
    col_in.nx = o->x; col_in.ny = o->y; col_in.nz = o->z;
    load_hitbox(o); col_map_check();
    o->x = col_out_x; o->y = col_out_y; o->z = col_out_z;
}

static bool dash_check(obj *p) { return player_double_tap(p); }                 /* @8E53 bank 1; starts attack $0B */

static void h_walk_move(obj *p)                     /* @8C0C */
{
    static const u8 walk_speed_tbl[9][2] = { { 0, 0 }, { 0, 0x10 }, { 0x20, 0xC }, { 0x40, 0x10 }, { 0x60, 0xC }, { 0x80, 0x10 }, { 0xA0, 0xC }, { 0xC0, 0x10 }, { 0xE0, 0xC } };   /* @8C86 */
    static const u8 walk_facing_tbl[9] = { 0xFF, 0xFF, 0, 0, 0, 0xFF, 0x80, 0x80, 0x80 };   /* @8C98 */
    static const u8 walk_substate_dir_tbl[9] = { 0, 1, 1, 0, 0, 0, 0, 0, 1 };   /* @8E32 */
    static const u8 walk_pose_tbl[9] = { 0, 0, 0, 4, 4, 4, 4, 4, 0 };           /* @8E4A */
    u8 d = p->stick & 15;
    if (d) {
        if (walk_facing_tbl[d] != 0xFF) p->facing = walk_facing_tbl[d];
        F(p, 0x37) = walk_substate_dir_tbl[d];
        p->pose = (u8)(walk_pose_tbl[d] + p->step + (heavy(p) ? 0x4A : 0)) | p->facing;
        if (++p->timer >= 8) { p->timer = 0; if (++p->step >= 4) p->step = 0; }  /* @8C48 */
    }
    d = F(p, 0x50); p->dir = walk_speed_tbl[d][0]; p->speed = walk_speed_tbl[d][1];
    if (dash_check(p)) return;
    attack_buttons(p); move_with_map(p); walk_check_edge(p); player_grab_from_behind(p);     /* @8C79 */
}

static void walk_check_edge(obj *p)                 /* @8D79 */
{
    if (!(col_floor & 0x0F)) {                      /* nothing to climb */
        if (!(col_floor & 0xF0) && !(col_floor2 & 0xF0)) p->state = 0x11;       /* no ground: fall */
        return;
    }
    if ((u16)(cam_x + 0xC0) < col_out_x) return;    /* at the right border */
    if (!(p->weapon < 3 || p->weapon == 4 || p->weapon == 7)) return;           /* hands full */
    F(p, 0x32) &= 0xBF;                             /* @8DAC */
    u8 f = (F(p, 0x31) & 0xFB) | 0x10;              /* b4 climbing; b2 is cleared, b3 was probably meant (see bugs) */
    if (col_surface == 0x0F) F(p, 0x32) |= 0x40;
    if (col_surface == 1 || col_surface == 0x0F) f |= 8;                        /* ladder: up and down only */
    F(p, 0x31) = f;
    F(p, 0x37) = 2;
    if (F(p, 0x50) >= 4 && F(p, 0x50) < 7) { p->z -= 0x18; p->step = 4; F(p, 0x37) = 3; }    /* @8DE3 from the top down */
}

static void h_walk_climb(obj *p)                    /* @8DF5 */
{
    static const u8 climb_substate_dir_tbl[9] = { 2, 2, 2, 6, 3, 3, 3, 7, 2 };  /* @8E3B */
    u8 d = F(p, 0x50);
    p->speed = 0; p->facing = mission == 1 ? 0x80 : 0;
    if (d) {
        F(p, 0x37) = climb_substate_dir_tbl[d];     /* also when the step is refused */
        if ((!(F(p, 0x31) & 8) || d == 1 || d == 5) && d & 1) { climb_dir = d; climb_move(p); }     /* no diagonal steps */
    }
    floor_probe(p);
}

static void h_state_walk(obj *p)                    /* @8BA4 */
{
    if (!(p->state & 0x80)) {
        state_begin(p);
        p->on = (p->on & 0xF0) | 1; p->cond &= 0xBF; p->hold &= 0xF9;
        p->pose = 7 | p->facing; F(p, 0x37) = 0;
        if (heavy(p)) p->pose += 0x4A;
    }
    switch (F(p, 0x37)) {                           /* @8BF8 walk_substate_tbl */
    case 0: case 1: h_walk_move(p); break;
    case 8: climb_step_top(p); break;               /* @8E44 */
    case 9: climb_step_bottom(p); break;            /* @8E47 */
    default: h_walk_climb(p);                       /* 2-7 */
    }
}

/* Attack tables, a line per button combination 1, 2, 1+2, 3, 1+3, 2+3, first normal, then for a dazed target. Attack number without / with a
 * sideways direction (always equal), then the variant for both. $FF = none. */
#define ROWS(b1, v1, j, jv, k, s, b1d, b3d) { \
    { b1, b1, v1, v1 }, { 2, 2, 0, 0 }, { 6, 6, jv, jv }, { j, j, 0, 0 }, { 0xFF, 0xFF, 0, 0 }, { s, s, 0, 0 }, \
    { b1d, b1d, 0, 0 }, { 2, 2, 0, 0 }, { 6, 6, 0, 0 }, { b3d, b3d, 0, 0 }, { 0xFF, 0xFF, 0, 0 }, { s, s, 0, 0 } }
static const u8 attack_tbl_unarmed[12][4]    = ROWS(1, 6, 0x0, 5, 0, 0x05, 8, 0x7);   /* @8F0B */
static const u8 attack_tbl_weapon_1_4[12][4] = ROWS(1, 0, 0xC, 0, 0, 0x0D, 8, 0xC);   /* @8F3B knife, dynamite: throw */
static const u8 attack_tbl_weapon_2_7[12][4] = ROWS(1, 0, 0xE, 0, 0, 0x0F, 8, 0xE);   /* @8F6B bat, whip: swing */
static const u8 attack_tbl_weapon_3_5_6[12][4] = {                                    /* @8F9B drum, box, rock: hurl */
    { 0x10, 0x10 }, { 0xFF, 0xFF }, { 0xFF, 0xFF }, { 0x10, 0x10 }, { 0xFF, 0xFF }, { 0x11, 0x11 },
    { 0x10, 0x10 }, { 0xFF, 0xFF }, { 0xFF, 0xFF }, { 0x10, 0x10 }, { 0xFF, 0xFF }, { 0x11, 0x11 } };
static const u8 (*const attack_tbls[8])[4] = { attack_tbl_unarmed, attack_tbl_weapon_1_4, attack_tbl_weapon_2_7, attack_tbl_weapon_3_5_6,
    attack_tbl_weapon_1_4, attack_tbl_weapon_3_5_6, attack_tbl_weapon_3_5_6, attack_tbl_weapon_2_7 };      /* @8EFB by weapon code */

static u8 attack_target_offset(obj *p)              /* @8EDD in lines here, $18 bytes in the original */
{
    u16 t = W(p, 0x3C);                             /* nearest enemy, at any distance */
    return t && (((obj *)(uintptr_t)t)->state & 0x3F) == 3 ? 6 : 0;
}

static void attack_buttons(obj *p)                  /* @8E60 */
{
    F(p, 0x51) |= p->pressed;
    if (++F(p, 0x53) < 3) return;                   /* collect for 3 passes */
    u8 b = F(p, 0x51);
    if (b && b != 7 && (u8)(b << 4) == p->held) {   /* all of them still held and no other */
        const u8 *l = attack_tbls[p->weapon][b - 1 + attack_target_offset(p)];
        u8 d = F(p, 0x50);
        if (d != 0 && d != 1 && d != 5) l++;
        p->attack = l[0]; p->f1d = l[2];            /* @8EBA written even when there is no attack */
        if (l[0] != 0xFF) { p->state = 7; p->timer = 0; p->step = 0; }
    }
    F(p, 0x51) = 0; F(p, 0x53) = 0;
}

void land_check(obj *o)                             /* @8FCB after move_with_map in a jump */
{
    if (!(o->cond & 0x40)) return;
    if (!(col_floor & 0xF0) && !(col_floor2 & 0xF0)) return;
    o->cond &= 0xBF;
    if ((o->state & 0x7F) != 1) { o->state = 0; return; }
    o->state = 5;                                   /* @8FF8 never executed: the callers are in state 7 */
    F(o, 0x22) = o->facing >> 7;
}
