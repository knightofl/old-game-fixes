/* Enemy types 0, 7-$0E, $10-$14, $16-$19, $1C-$1E, $24, $27 (and the burst used by $28).  Fixed ROM D599-E020 (enemy_types_1.asm)
 * Called every frame through enemy_handler_table; the ROM jumps through a table by e->step. h = monitor horizontal (grows to the left), v = vertical (grows down).
 * "seen" = looked up in snapshots of the running game. */
#include "contra.h"

#define F2_PLAYER2 0x02
#define TOUCH(o)    F(o, 0x0D)  /* half size for contact with a player, 0 = harmless */
#define SHOOT(o)    F(o, 0x0F)  /* half size for player shots, 0 = they pass */
#define ACC_H(o)    W(o, 0x06)
#define ACC_V(o)    W(o, 0x12)
#define TIMER(o)    F(o, 0x15)
#define VARIANT(o)  F(o, 0x16)
#define GIVES(o)    F(o, 0x17)  /* items: code for the player; type $27: frames to the next shot */
#define WANT_DIR(o) F(o, 0x18)
#define SHOT_NO(o)  F(o, 0x19)
#define HITS(o)     F(o, 0x1A)
#define KEPT(o)     F(o, 0x1D)  /* status of this frame, or the hit points while closed */
#define LIMIT(o)    W(o, 0x1E)
#define END         0x80        /* script_event b7: end of the script */
#define PICKED(o)   F(o, 0x22)  /* player: item just taken */

/* ---- helpers, 05_enemy_common.c */
extern u8 script_event;
extern bool enemy_damage(obj *e), enemy_damage_drop_item(obj *e), enemy_damage_boss(obj *e), enemy_damage_snd1f(obj *e);    /* true = dead or dying: return */
extern void enemy_anim_start(obj *e, const u16 *list), enemy_anim_step(obj *e), enemy_color_start(const u8 *script), enemy_color_step(void);
extern void enemy_free(obj *e), enemy_free_if_outside(obj *e), enemy_move(obj *e), enemy_swing_x_move(obj *e), enemy_swing_y_move(obj *e), enemy_accel_y_move(obj *e);
extern void motion_script_start(obj *e, const u8 *script), motion_script_step(obj *e), spawn_script_start(obj *e, const u8 *script), enemy_score(obj *e);
extern bool in_window(obj *e, const u16 window[4]);             /* h min, max, v min, max: stage types 0-2 test v, 3-5 test h */
extern obj *target_nearest_player(obj *e), *spawn_last; extern void aim_at_target(obj *e); extern s8 turn_amount(obj *e), turn_step;
extern obj *enemy_spawn(u8 type, u8 layout); extern u16 spawn_x, spawn_y; extern u8 spawn_type, spawn_layout;
extern u8 platform_find(u8 h, u8 v, obj **found, u16 *speed_h, u16 *speed_v);
/* ---- other ranges */
extern void set_sizes_hp(obj *e, const u8 *three);              /* TOUCH, SHOOT, HITS; step + 1 */
extern void eshoot_init(obj *e, u8 kind), eshoot_step(obj *e), eshoot_sound_0c(void);       /* step: script_event 1 = a shot was made */
extern void item_touch_player(obj *e);                          /* status b5 and PICKED of the player */
extern u8 map_type_at(u8 h, u8 v);
extern void map_replace_blocks(obj *e), foes_kill_all(void), shots_clear(void), bank_select(u8 bank);
extern obj *eshot_find_free(void); extern void script_set(obj *o, const u8 *script), burst_restart(obj *e), burst_next_shot(obj *e, u8 number);
extern u8 weapon_bits, diff_level, dip_difficulty, dip_difficulty_x2, maze_room_new, boss_dead, kill_all_enemies, spawning_off, fight_lock, auto_scroll;

static void contact_on(obj *e)  { e->status |= 0x40; }          /* b6: can hit and be hit */
static void contact_off(obj *e) { e->status &= 0xBF; }

/* ============================================================ type 0: flying weapon capsule. Seen: grey with a red cross, stages 0, 3, 6 */
extern const u16 flyer_00_anims[];
static const u8 flyer_init_data[3] = { 0, 12, 1 };              /* then the words -$180, $26, $300 */
static const u16 flyer_window[4] = { 0, 0xF0, 0, 0xF0 };

static void flyer_init(obj *e)   /* @D5A1 */
{
    if (weapon_bits != 0 && weapon_bits != 0x20) { enemy_free(e); return; }     /* comes only when nobody has more than the first gun (and rapid fire) */
    enemy_anim_start(e, flyer_00_anims);
    set_sizes_hp(e, flyer_init_data);
    LIMIT(e) = 0x300;
    if (stage_type != 1) {                                      /* stages 0 and 6: from the left edge to the right, weaving up and down */
        e->vh = -0x180; e->vv = 0; ACC_V(e) = 0x26;
        VARIANT(e) = PX(e->v) & 7;                              /* the place in the list gives the item; the lists have only 0, 1, 2, 3 and 5 */
        e->sub = 0; e->h = (u16)(0xF0 << 8 | (e->h & 0xFF));
    } else {                                                    /* @D5DE stage 3: from the bottom to the top, weaving left and right */
        e->vv = -0x180; e->vh = 0; ACC_H(e) = 0x26;
        VARIANT(e) = PX(e->h) & 7;
        e->flags &= 0xFE; e->v = (u16)(0xE0 << 8 | (e->v & 0xFF));
    }
}
static void flyer_fly(obj *e)   /* @D601 */
{
    enemy_anim_step(e);
    contact_off(e);
    if (in_window(e, flyer_window)) contact_on(e);
    if (stage_type == 1) enemy_swing_x_move(e); else enemy_swing_y_move(e);
    enemy_free_if_outside(e);
}
static void flyer_main(obj *e)   /* @D599 */
{
    if (enemy_damage_drop_item(e)) return;
    if (e->step == 0) flyer_init(e); else flyer_fly(e);
}

/* ============================================================ type 7: item */
extern const u16 item_tumble_anims[6], item24_appear_anims[6];
static const u8 item_pickup_codes[6] = { 0x20, 0x02, 0x04, 0x0A, 0x14, 0x80 };     /* variants 6 and 7 would read F4ED; no source makes them */

static void item_show(obj *e)       /* D66E: on the ground it is called every frame, so the first picture stands still */
{
    enemy_anim_start(e, &item_tumble_anims[VARIANT(e)]);
    enemy_free_if_outside(e);
}
static void item_init(obj *e)   /* @D62F */
{
    TOUCH(e) = 0x1A; SHOOT(e) = 0;
    e->vh = stage_type == 1 ? -0x80 : -0x100;                   /* to the right */
    e->vv = -0x300; ACC_V(e) = 0x10;                            /* jumps up, falls */
    if (stage_type == 1 && !(PX(e->h) & 0x80)) e->vh = -e->vh;  /* right half of the picture: to the left */
    GIVES(e) = item_pickup_codes[VARIANT(e)];
    e->step++;
    item_show(e);
}
static void item_taken_check(obj *e)   /* @D6D1 */
{
    if (!(e->status & 0x20)) return;
    diff_level = diff_level + 1 < 0x0F ? diff_level + 1 : 0x0F;                    /* each item makes the game harder */
    enemy_free(e);
}
static void item_fall(obj *e)   /* @D67A */
{
    bank_select(0x0B);
    item_touch_player(e);
    item_taken_check(e);                                        /* returns also when the record has been freed */
    u16 h = (u16)((e->sub << 8 | PX(e->h)) + 0x10) & 0x1FF, v = (u16)((e->flags << 8 | PX(e->v)) + 0x1C) & 0x1FF;
    if (h > 0xFF) { enemy_free_if_outside(e); return; }         /* beyond the left edge: no movement */
    if (v <= 0xFF && e->vv >= 0) {                              /* on its way down */
        u8 t = map_type_at((u8)h, (u8)v);
        if (t != 0 && t != 3) { item_show(e); return; }         /* @D6AE lies on the ground */
        obj *p; u16 sh, sv;
        if (platform_find((u8)h, (u8)v, &p, &sh, &sv)) { e->h += sh; e->v += sv; item_show(e); return; }
    }
    enemy_anim_step(e);
    enemy_accel_y_move(e);
    enemy_free_if_outside(e);
}
static void item_main(obj *e)   /* @D62A seen: red falcon badge with R, S, F, B (variants 0, 3, 4, 5), or a gun: 1 laser, 2 machine gun */
{
    if (e->step == 0) item_init(e); else item_fall(e);
}

/* ============================================================ type $24: item of the base stages */
static void item_drop_24(u8 variant, const obj *soldier)   /* @D6E9 for a killed foe of type 5; variant = 1-4 from the frame counter */
{
    spawn_x = PX(soldier->h); spawn_y = PX(soldier->v);
    spawn_type = 0x24; spawn_layout = 0;
    obj *e = enemy_spawn(0x24, 0);
    if (e) VARIANT(e) = variant;
}
static bool room_change_remove(obj *e)   /* @D785 drops the return address in the ROM */
{
    if (!maze_room_new) return false;
    enemy_free(e);
    return true;
}
static void item24_wait(obj *e)   /* @D773 */
{
    bank_select(0x0B);
    item_touch_player(e); item_taken_check(e); enemy_free_if_outside(e);
}
static void item24_main(obj *e)   /* @D70B */
{
    if (room_change_remove(e)) return;
    switch (e->step) {
    case 0:                                                     /* @D713 */
        TOUCH(e) = 0x1A; SHOOT(e) = 0;
        e->status &= 0x03;
        e->vh = -0x20; e->vv = -0x1C0; ACC_V(e) = 0x10;
        if ((u8)(PX(e->h) + 0x10) & 0x80) e->vh = 0x20;         /* h below $70 goes right, above it left */
        GIVES(e) = item_pickup_codes[VARIANT(e)];
        enemy_anim_start(e, &item24_appear_anims[VARIANT(e)]);
        e->step++;
        enemy_free_if_outside(e);
        break;
    case 1:                                                     /* @D757 */
        if (PX(e->v) < 0xD0) { enemy_anim_step(e); enemy_accel_y_move(e); }
        else { enemy_anim_start(e, &item_tumble_anims[VARIANT(e)]); e->step++; }        /* on the floor */
        item24_wait(e);
        break;
    case 2: item24_wait(e); break;
    }
}

/* ============================================================ type $19: moving platform, stage 3. Seen: floating rock with a yellow top */
extern const u16 platform_19_anims[];
extern const u8 platform_path[];                                /* 64 frames +0.5, then for ever 128 frames -0.5, 128 frames +0.5 in h */
static const u16 platform_window[4] = { 0, 0, 0, 0xF8 };
static void platform_main(obj *e)   /* @D790 */
{
    if (e->step == 0) {                                         /* @D795 */
        TOUCH(e) = 0x20; SHOOT(e) = 4; HITS(e) = 4;             /* half length, half height, kind of ground */
        e->step++;
        enemy_anim_start(e, platform_19_anims);
        motion_script_start(e, platform_path);
        return;
    }
    e->status &= 0xF7;                                          /* @D7B1 */
    if (in_window(e, platform_window)) {
        e->status |= 0x08;                                      /* b3: carries players and items */
        motion_script_step(e); enemy_move(e);
    }
    enemy_free_if_outside(e);
}

/* ============================================================ types $16, $2A, $2B: looping pictures; type $17: the same with contact and movement. All at the start of stage 3. Seen: the burning bridge; $17 = the higher flame that wanders */
extern const u16 loop16_anims[], loop2a_anims[], loop2b_anims[], mover17_anims[];
extern const u8 mover17_path[];                                 /* as platform_path */
static const u16 loop_window[4] = { 0x10, 0xD0, 0x00, 0xD0 };

static void loop_run_states(obj *e, const u16 *anims)
{
    switch (e->step) {
    case 0: enemy_anim_start(e, anims); TOUCH(e) = 0; SHOOT(e) = 0; HITS(e) = 0xFF; e->step++; return;              /* D7EA */
    case 1: if (in_window(e, loop_window)) { e->step++; TIMER(e) = 127; } break;                                    /* @D7FE */
    case 2: if (--TIMER(e) == 0) e->step++; break;                                                                  /* @D80F */
    case 3: enemy_anim_step(e); break;                                                                              /* @D818 */
    }
    enemy_free_if_outside(e);
}
static void loop16_main(obj *e)   /* @D7CE */
{
    loop_run_states(e, loop16_anims);
}
static void loop2a_main(obj *e)   /* @D7D3 */
{
    loop_run_states(e, loop2a_anims);
}
static void loop2b_main(obj *e)   /* @D7D8 */
{
    loop_run_states(e, loop2b_anims);
}
static void mover17_main(obj *e)   /* @D81E */
{
    switch (e->step) {
    case 0: TOUCH(e) = 0x10; SHOOT(e) = 0; HITS(e) = 0xFF; e->step++; enemy_anim_start(e, mover17_anims); return;   /* @D823 */
    case 1: if (in_window(e, loop_window)) { e->step++; TIMER(e) = 127; } break;                                    /* @D839 */
    case 2: if (--TIMER(e) == 0) { motion_script_start(e, mover17_path); e->step++; } break;                        /* @D84A */
    case 3:                                                     /* @D859 */
        enemy_anim_step(e);
        if (script_event) contact_on(e);                        /* marker after the appearing pictures */
        motion_script_step(e); enemy_move(e);
        break;
    }
    enemy_free_if_outside(e);
}

/* ============================================================ types 8-$0B: the bridge of stage 0 blows up from left to right */
/* Four pieces of 64 pixels: first, second and fourth step by this object (8, turning into 9 and $0A), one by type $0B in between. blast_step counts them */
extern u8 blast_step;
extern const u8 blast_colors[];
extern const u16 blast_wait_anims[], blast_anims[];
static const u16 blast_window[4] = { 0x50, 0xA0, 0x50, 0xA0 };

static void blast_init_common(obj *e)   /* @D87A */
{
    TOUCH(e) = 12; SHOOT(e) = 0;
    e->vh = (s16)0xC000; e->vv = 0;                             /* -64 pixels: one enemy_move per piece */
    e->step++;
    enemy_anim_start(e, blast_wait_anims);
}
static void blast_next(obj *e) { TIMER(e) = 0x1C; e->step++; enemy_free_if_outside(e); }      /* D8AB */
static void blast_delay(obj *e)   /* @D8B5 */
{
    enemy_color_step(); enemy_anim_step(e);
    if ((frame_count & 1) && --TIMER(e) == 0) {                 /* every second frame */
        enemy_anim_start(e, blast_anims);
        sound_request(0x2E);
        e->step++;
    }
    enemy_free_if_outside(e);
}
static void blast_replace(obj *e)   /* @D8D5 */
{
    enemy_anim_step(e);
    if (script_event) { map_replace_blocks(e); blast_step++; e->step++; }       /* the piece of the bridge disappears, by type */
    enemy_free_if_outside(e);
}
static void blast_last(obj *e)   /* @D928 */
{
    contact_on(e);
    enemy_anim_step(e);
    if (script_event & END) enemy_free(e);
    enemy_free_if_outside(e);
}
static void blast_main(obj *e)   /* @D86F */
{
    switch (e->step) {
    case 0: enemy_color_start(blast_colors); blast_init_common(e); return;              /* @D874 */
    case 1:                                                     /* @D893 */
        if (in_window(e, blast_window)) { TIMER(e) = 1; e->step++; }
        enemy_color_step(); enemy_anim_step(e);
        break;
    case 2: case 6: blast_delay(e); return;
    case 3: case 7: blast_replace(e); return;
    case 4:                                                     /* @D8E7 the fire kills */
        contact_on(e);
        enemy_anim_step(e);
        if (script_event & END) {
            contact_off(e);
            enemy_move(e);                                      /* 64 pixels to the right */
            e->type++;                                          /* 9 */
            blast_next(e);
            return;
        }
        break;
    case 5: if (blast_step == 2) e->step++; break;              /* @D905 type $0B has done the second piece */
    case 8:                                                     /* @D911 */
        contact_on(e);
        enemy_anim_step(e);
        if (script_event) { e->type++; map_replace_blocks(e); e->step++; }              /* $0A */
        break;
    case 9: blast_last(e); return;
    }
    enemy_free_if_outside(e);
}
static void blast_b_main(obj *e)   /* @D93B */
{
    switch (e->step) {
    case 0: blast_init_common(e); return;
    case 1: if (blast_step == 1) blast_next(e); else enemy_free_if_outside(e); return;  /* @D940 */
    case 2: blast_delay(e); return;
    case 3: blast_replace(e); return;
    case 4: blast_last(e); return;
    }
}

/* ============================================================ types $0C and $18: cores that end the stages 0 and 3. Seen: round core in the fortress wall, heart shaped emblem in the alien gate */
extern const u8 core_pulse_colors[], core_hit_colors[], core_weak_colors[], core_dead_color[], core18_blast_script[];
extern const u16 core18_anims[], core18_blast_anims[], core0c_anims[];
static const u16 core18_window[4] = { 0x20, 0xA0, 0x00, 0xB0 }, core0c_window[4] = { 0x10, 0xA0 };

/* own hit handling, both types have a copy: more than 8 hit points (@D988, @DA95) */
static void core_full(obj *e)
{
    if (e->status & 0x20) {
        e->status = (e->status & 0xDF) | 0x40;
        if (--HITS(e) <= 8) { enemy_color_start(core_weak_colors); e->step++; enemy_free_if_outside(e); return; }
        sound_request(0x15);
        VARIANT(e) = 1;                                         /* flash */
    }
    enemy_color_step();
    if (script_event) sound_request(0x30);                      /* pulse */
    if (VARIANT(e)) { VARIANT(e) = 0; enemy_color_start(core_hit_colors); }
    enemy_free_if_outside(e);
}
/* the last 8 (@D9D1, @DADE). true = destroyed */
static bool core_weak(obj *e)
{
    if (e->status & 0x20) {
        e->status &= 0xDF;
        u8 before = HITS(e)--;
        if (before <= 1) { e->status |= 0x04; enemy_score(e); return true; }
        contact_on(e);
        sound_request(0x15);
    }
    enemy_color_step();
    if (script_event) sound_request(0x31);
    return false;
}

static void core18_main(obj *e)   /* @D94C */
{
    switch (e->step) {
    case 0:                                                     /* @D951 */
        TOUCH(e) = 0; SHOOT(e) = 12; HITS(e) = 22;
        enemy_anim_start(e, core18_anims);
        e->step++;
        enemy_color_start(core_pulse_colors);
        return;
    case 1:                                                     /* @D96D */
        if (in_window(e, core18_window)) { contact_on(e); e->step++; }
        if (!auto_scroll) auto_scroll = 0xFF;                   /* the picture goes on by itself, no new soldiers */
        break;
    case 2: core_full(e); return;
    case 3:
        if (core_weak(e)) { enemy_color_start(core_dead_color); enemy_anim_start(e, core18_blast_anims); e->step++; }
        break;
    case 4:                                                     /* @DA17 */
        enemy_anim_step(e);
        if (script_event) {                                     /* after 18 frames */
            sound_request(0x2E); sound_request(0x80);           /* explosion; music fades */
            kill_all_enemies++; spawning_off++;
            foes_kill_all(); shots_clear();
            e->step++;
        }
        break;
    case 5:                                                     /* @DA39 */
        enemy_anim_step(e);
        if (script_event & END) { spawn_script_start(e, core18_blast_script); enemy_free(e); return; }     /* type $2C goes on with the end of the stage */
        break;
    }
    enemy_free_if_outside(e);
}

static void core0c_main(obj *e)   /* @DA4C */
{
    switch (e->step) {
    case 0:                                                     /* @DA51 */
        TOUCH(e) = 0; SHOOT(e) = 10; HITS(e) = 20;
        enemy_anim_start(e, core0c_anims);
        e->step++;
        enemy_color_start(core_pulse_colors);
        return;
    case 1: if (in_window(e, core0c_window)) { auto_scroll = 0xFF; e->step++; } break;  /* @DA6D */
    case 2:                                                     /* @DA7E */
        if (scroll_y_dist >= 0x5FE) { contact_on(e); auto_scroll = 0; fight_lock++; e->step++; }        /* end of the stage: the fight */
        break;
    case 3: core_full(e); return;
    case 4:
        if (core_weak(e)) { enemy_anim_step(e); enemy_color_start(core_dead_color); e->step++; }        /* the same script goes on with the explosion */
        break;
    case 5:                                                     /* @DB21 */
        enemy_anim_step(e);
        if (script_event == 0) break;
        if (script_event == 1) { map_replace_blocks(e); e->step++; break; }             /* @DB49 the hole in the wall */
        sound_request(0x2E); sound_request(0x80);
        fight_lock = 0; auto_scroll = 0xFF;
        boss_dead++; kill_all_enemies++;
        foes_kill_all(); shots_clear();
        break;
    case 6:                                                     /* @DB51 */
        enemy_anim_step(e);
        if (script_event & END) { enemy_free(e); return; }
        break;
    }
    enemy_free_if_outside(e);
}

/* ============================================================ type $12: explosions in the wall after the core of stage 0 */
extern const u16 after_blast_12_anims[];
static void after_blast_main(obj *e)   /* @DB5E */
{
    switch (e->step) {
    case 0: TOUCH(e) = 0; SHOOT(e) = 0; HITS(e) = 0; e->step++; enemy_anim_start(e, after_blast_12_anims); return;  /* @DB63 */
    case 1: if (boss_dead) { TIMER(e) = random() & 0x3F; e->step++; } break;            /* @DB79 0 lasts 256 frames */
    case 2: if (--TIMER(e) == 0) e->step++; break;                                      /* @DB8A */
    case 3: enemy_anim_step(e); break;                                                  /* @DB93 */
    }
    enemy_free_if_outside(e);
}

/* ============================================================ guns. dir 0-15: 0 up, 4 right, 8 down, 12 left. TIMER = frames to the next turn step */
extern const u16 gun_d_opening_anims[], gun_d_raise_anims[], gun_d_closing_anims[], gun_d_aim_anims[16];
extern const u16 gun_e_opening_anims[], gun_e_closing_anims[], gun_e_aim_anims[3], gun_13_anims[], gun_14_anims[], gun_1d_appear_anims[], gun_1d_recoil_anims[];
extern const u8 gun_e_color[];
static const u16 gun_d_window[4] = { 0x10, 0xD0, 0x08, 0xC0 }, gun_e_window[4] = { 0x20, 0xA0, 0x40, 0xC0 }, gun_fixed_window[4] = { 0x09, 0xD0, 0x00, 0xD0 };
static const u8 gun_d_turn_times[16] = { 32, 30, 26, 24, 22, 20, 18, 16, 14, 12, 10, 9, 8, 7, 6, 4 };
static const u8 gun_e_turn_times[16] = { 16, 16, 15, 14, 13, 12, 11, 10, 8, 6, 6, 4, 4, 4, 4, 4 };

/* sizes: TOUCH, SHOOT, hit points (+ difficulty 0-3 of DSW2), shot kind */
static void gun_sizes(obj *e, u8 shoot, u8 hits, u8 kind, u8 dir)
{
    TOUCH(e) = 0; SHOOT(e) = shoot; HITS(e) = hits + dip_difficulty;
    eshoot_init(e, kind);                                       /* VARIANT = kind * 2, first shot delay */
    e->dir = dir; e->step++;
}
static void gun_picture(obj *e, const u16 *pic)     /* DC49: only the second part (the barrel) changes */
{
    e->status &= 0xFD; enemy_anim_start(e, pic); e->status |= 0x02;
    enemy_free_if_outside(e);
}
static void gun_d_show(obj *e)                      /* DC36 */
{
    TIMER(e) = gun_d_turn_times[diff_level];
    gun_picture(e, &gun_d_aim_anims[e->dir]);
}
static void gun_d_turn(obj *e)                      /* DC21 one step of 22.5 degrees */
{
    if (--TIMER(e)) { enemy_free_if_outside(e); return; }
    if (turn_step) e->dir = (e->dir + (turn_step > 0 ? 1 : -1)) & 0x0F;
    gun_d_show(e);
}
static void gun_e_show(obj *e)                      /* DD42 */
{
    TIMER(e) = gun_e_turn_times[diff_level];
    gun_picture(e, &gun_e_aim_anims[e->dir - 0x0C]);
}
static void gun_e_turn(obj *e)                      /* DD25 the same, only 12 (left), 13, 14 */
{
    if (--TIMER(e)) { enemy_free_if_outside(e); return; }
    if (turn_step) {
        u8 d = (e->dir + (turn_step > 0 ? 1 : -1)) & 0x0F;
        if (d != 0x0B && d != 0x0F) e->dir = d;
    }
    gun_e_show(e);
}
static void gun_leave(obj *e) { WANT_DIR(e) = 0x0C; e->step += 2; enemy_free_if_outside(e); }   /* outside the window: turn back to the left, close */

static void gun_recoil(obj *e)   /* @DC5B */
{
    enemy_anim_step(e);
    if (script_event) e->step--;                                /* aim again */
    enemy_free_if_outside(e);
}
static void gun_close(obj *e)   /* @DC77 */
{
    enemy_anim_step(e);
    if (script_event & END) e->step++;                          /* closed for good */
    else if (script_event) contact_off(e);
    enemy_free_if_outside(e);
}

/* types $0D and $1C differ in hit points and in the condition for a shot */
static void gun_round(obj *e, u8 hits, bool fire_only_in_line)
{
    switch (e->step) {
    case 0: gun_sizes(e, 12, hits, 0, 0x0C); enemy_anim_start(e, gun_d_opening_anims); return;                      /* @DBA1 */
    case 1: if (in_window(e, gun_d_window)) e->step++; break;                           /* @DBC1 */
    case 2:                                                     /* @DBCE the disc slides away */
        enemy_anim_step(e);
        if (script_event & END) { enemy_anim_start(e, gun_d_raise_anims); e->step++; }
        else if (script_event) contact_on(e);                   /* half open: can be hit */
        break;
    case 3: enemy_anim_step(e); if (script_event) { e->step++; gun_d_show(e); return; } break;                      /* @DBEA 17 frames */
    case 4: {                                                   /* @DBF8, @DC9B */
        if (!in_window(e, gun_d_window)) { gun_leave(e); return; }
        target_nearest_player(e); aim_at_target(e);
        s8 turn = turn_amount(e);
        if (turn == 0 || !fire_only_in_line) {
            eshoot_step(e);
            if (script_event) { e->step++; break; }             /* recoil */
        }
        gun_d_turn(e);
        return; }
    case 5: gun_recoil(e); return;
    case 6: if (turn_amount(e)) { gun_d_turn(e); return; } enemy_anim_start(e, gun_d_closing_anims); e->step++; break;       /* @DC67 */
    case 7: gun_close(e); return;
    }                                                           /* @DC8A step 8: nothing */
    enemy_free_if_outside(e);
}
static void gun_d_main(obj *e)   /* @DB99 seen: round gun behind a disc of rock */
{
    if (!enemy_damage(e)) gun_round(e, 5, true);
}
static void gun_1c_main(obj *e)   /* @DC8D seen: the same gun in the alien gate */
{
    if (!enemy_damage(e)) gun_round(e, 9, false);
}

static void gun_e_main(obj *e)   /* @DCB1 seen: gun that rises out of the ground, barrel to the left */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0: enemy_anim_start(e, gun_e_opening_anims); enemy_color_start(gun_e_color); gun_sizes(e, 15, 7, 1, 0x0C); return;    /* @DCB9 */
    case 1: if (in_window(e, gun_e_window)) e->step++; break;                           /* @DCE0 */
    case 2:                                                     /* @DCE6 */
        enemy_anim_step(e);
        if (script_event & END) { e->step++; gun_e_show(e); return; }
        if (script_event) contact_on(e);
        break;
    case 3:                                                     /* @DCFC */
        if (!in_window(e, gun_e_window)) { gun_leave(e); return; }
        target_nearest_player(e); aim_at_target(e);
        if (turn_amount(e) == 0) { eshoot_step(e); if (script_event) { e->step++; break; } }
        gun_e_turn(e);
        return;
    case 4: gun_recoil(e); return;
    case 5: if (turn_amount(e)) { gun_e_turn(e); return; } enemy_anim_start(e, gun_e_closing_anims); e->step++; break;        /* @DD5D */
    case 6: gun_close(e); return;
    }
    enemy_free_if_outside(e);
}

/* types $13 and $14: the two cannons above the gate of stage 0 */
static void gun_fixed(obj *e)
{
    switch (e->step) {
    case 1: if (in_window(e, gun_fixed_window)) { contact_on(e); e->step++; } break;    /* @DD82 */
    case 2: target_nearest_player(e); eshoot_step(e); if (script_event) e->step++; break;                           /* @DD95 */
    case 3: enemy_anim_step(e); if (script_event) e->step--; break;                     /* @DDA4 recoil pictures */
    }
    enemy_free_if_outside(e);
}
static void gun_13_main(obj *e)   /* @DD6D seen: right cannon */
{
    if (enemy_damage(e)) return;
    if (e->step == 0) { enemy_anim_start(e, gun_13_anims); gun_sizes(e, 8, 15, 2, 0); }
    else gun_fixed(e);
}
static void gun_14_main(obj *e)   /* @DDB0 seen: left cannon, only its muzzle looks out */
{
    if (enemy_damage(e)) return;
    if (e->step == 0) { enemy_anim_start(e, gun_14_anims); gun_sizes(e, 6, 15, 3, 0); }
    else gun_fixed(e);
}

/* ============================================================ base rooms: types $1E (seen: standing armour plate that cracks), $1D (falcon plate that opens into a gun), $10 (small round core), $11 (large octagonal core) */
extern const u16 target_1e_anims[], target_10_appear_anims[], target_10_level1_anims[], target_10_level2_anims[], target_11_appear_anims[], target_11_hit_anims[], target_11_weak_anims[];

static void target_init_common(obj *e, u8 shoot)   /* @DEC6 */
{
    TOUCH(e) = 0; SHOOT(e) = shoot; HITS(e) = 0xFF;             /* safe while it appears */
    contact_on(e);
    e->step++;
}
static void target_1e_main(obj *e)   /* @DDC5 */
{
    KEPT(e) = e->status;                                        /* enemy_damage clears the hit bit */
    if (enemy_damage_snd1f(e)) return;
    switch (e->step) {
    case 0: enemy_anim_start(e, target_1e_anims); target_init_common(e, 12); break;     /* @DDD2 TIMER is forgotten */
    case 1: if (--TIMER(e) == 0) { HITS(e) = 12; e->step++; } break;                    /* @DDDE the slot holds 0 there: 256 frames; the rest of an unfinished count can be left over (20 at most) */
    case 2: if ((KEPT(e) & 0x20) && (HITS(e) == 11 || HITS(e) == 6)) enemy_anim_step(e); break;                     /* @DDEB next picture of damage */
    }                                                           /* never freed by its place */
}
static void gun_1d_main(obj *e)   /* @DE01 */
{
    if (enemy_damage_snd1f(e)) return;
    switch (e->step) {
    case 0:                                                     /* @DE09 */
        TOUCH(e) = 0; SHOOT(e) = 7; HITS(e) = 6;                /* no difficulty added */
        eshoot_init(e, 4);
        e->dir = 0; e->step++;
        enemy_anim_start(e, gun_1d_appear_anims);               /* 168 frames nothing, then 3 pictures of 8 */
        return;
    case 1: enemy_anim_step(e); if (script_event) { contact_on(e); e->step++; } break;  /* @DE24 */
    case 2:                                                     /* @DE36 */
        enemy_anim_step(e);
        target_nearest_player(e); eshoot_step(e);
        if (script_event) { enemy_anim_start(e, gun_1d_recoil_anims); e->step++; }
        break;
    case 3: enemy_anim_step(e); if (script_event) e->step--; break;                     /* @DE4E */
    }
    enemy_free_if_outside(e);
}
static void target_10_main(obj *e)   /* @DE5A core of the rooms on the way: its death opens the wall */
{
    if (enemy_damage_boss(e)) return;
    u8 hits = HITS(e);
    switch (e->step) {
    case 0: enemy_anim_start(e, target_10_appear_anims); target_init_common(e, 7); return;                          /* @DE65 192 frames */
    case 1: enemy_anim_step(e); if (script_event) { HITS(e) = 8; e->step++; } return;   /* @DE72 */
    case 2: if (hits <= 7) { e->step++; enemy_anim_start(e, target_10_level1_anims); return; } break;               /* @DE81 */
    case 3: if (hits <= 3) { e->step++; enemy_anim_start(e, target_10_level2_anims); return; } break;               /* @DE88 */
    }
    enemy_anim_step(e);
    if ((frame_count & (e->step == 4 ? 0x3F : 0x7F)) == 0) sound_request(0x32);         /* @DE8F, @DEAA hum */
}
static void target_11_main(obj *e)   /* @DEB0 last core of a base */
{
    KEPT(e) = e->status;
    if (enemy_damage_boss(e)) return;
    switch (e->step) {
    case 0: enemy_anim_start(e, target_11_appear_anims); target_init_common(e, 8); return;                          /* @DEBD */
    case 1: enemy_anim_step(e); if (script_event) { HITS(e) = 16; e->step++; } return;  /* @DEDA */
    }
    if ((KEPT(e) & 0x20) && HITS(e) >= 4) {                     /* @DEE9 */
        enemy_anim_start(e, HITS(e) == 4 ? target_11_weak_anims : target_11_hit_anims);
        return;
    }
    if ((frame_count & 0x3F) == 0) sound_request(0x33);
    enemy_anim_step(e);
}

/* ============================================================ type $27: hatch in the wall of the stages 2 and 5, bursts of 3 shots. Seen: box with three muzzles behind shutters */
extern const u16 burst_27_anims[];
extern const u8 eshot5_script[];
extern const s16 speeds_2_5px[16][2];                           /* bank B: vh, vv by direction */
extern u8 burst_count; extern const u8 *burst_shot_ptr, *burst_offset_ptr, *burst_dir_ptr;      /* parameters of burst_step, set again in every frame */
static const u8 burst_27_sizes[3] = { 0, 12, 6 };
static const u8 burst_shot_record[3] = { 0, 0xC1, 0 };          /* shot type, status, flags */
static const s8 burst_27_offsets[6] = { 20, 12, 8, 12, -4, 12 };
static const u8 burst_27_dirs[3] = { 9, 8, 7 };                 /* fan downwards */
static const u8 burst_open_times[16] = { 192, 184, 176, 168, 160, 152, 144, 136, 128, 120, 112, 104, 80, 64, 48, 32 };
extern void burst_after_fire(obj *e), burst_close(obj *e);

static void stage5_skip_wait(obj *e)   /* @DF3C */
{
    if (stage == 5) e->anim_t = 1;                              /* the first picture (128 frames in stage 2) lasts one frame */
}
static void burst_step(obj *e)   /* @DFA5 script_event 1 = burst is over */
{
    script_event = 0;
    if (--GIVES(e)) return;
    bank_select(0x0B);
    obj *s = eshot_find_free();
    if (s) {
        s->type = burst_shot_ptr[0]; s->step = 0; s->status = burst_shot_ptr[1];
        s->vh = (s16)(burst_shot_ptr[2] << 8 | (s->vh & 0xFF)); /* @DFCA overwritten below: -2 is the speed, not the flags at +2 */
        s->f5 = 1;
        script_set(s, eshot5_script);
        s->h = (u16)((u8)(PX(e->h) + burst_offset_ptr[SHOT_NO(e) * 2]) << 8 | (s->h & 0xFF));
        s->v = (u16)((u8)(PX(e->v) + burst_offset_ptr[SHOT_NO(e) * 2 + 1]) << 8 | (s->v & 0xFF));
        u8 dir = burst_dir_ptr[SHOT_NO(e)];
        s->vh = speeds_2_5px[dir][0]; s->vv = speeds_2_5px[dir][1];
        SHOT_NO(e)++;
        if (SHOT_NO(e) < burst_count) { burst_next_shot(e, SHOT_NO(e)); return; }       /* 2 frames later */
    }                                                           /* no free shot: the burst ends here */
    script_event++;                                             /* @E01C */
    eshoot_sound_0c();
    burst_restart(e);                                           /* number 0, 2 frames */
}
static void burst_3_step(obj *e)   /* @DF8E */
{
    burst_shot_ptr = burst_shot_record; burst_offset_ptr = (const u8 *)burst_27_offsets; burst_dir_ptr = burst_27_dirs;
    burst_count = 3;
    burst_step(e);
}
static void burst_open(obj *e)   /* @DF5E also type $28 */
{
    if (TIMER(e) && --TIMER(e)) return;
    enemy_anim_step(e);
    if (script_event) { HITS(e) = KEPT(e); e->step++; }         /* open: now it can be destroyed */
}
void burst_init_sizes(obj *e, const u8 *three)   /* @DF26 contact size, shot size, hit points; next step */
{
    TOUCH(e) = three[0]; SHOOT(e) = three[1];
    KEPT(e) = three[2] + dip_difficulty_x2; HITS(e) = 0xFF;     /* the real hit points count only while it is open */
    e->step++;
}
void burst_end_check(obj *e)   /* @DF7B */
{
    if (script_event) { TIMER(e) = burst_open_times[diff_level]; e->step++; }
}
static void burst_27_main(obj *e)   /* @DF13 */
{
    if (enemy_damage_snd1f(e)) return;
    switch (e->step) {
    case 0:                                                     /* @DF1B */
        enemy_anim_start(e, burst_27_anims);                    /* one script for all steps, a marker ends each part */
        stage5_skip_wait(e);
        burst_init_sizes(e, burst_27_sizes);
        break;
    case 1:                                                     /* @DF48 */
        enemy_anim_step(e);
        if (script_event) { contact_on(e); burst_restart(e); TIMER(e) = 0; e->step++; }
        break;
    case 2: burst_open(e); break;
    case 3:                                                     /* @DF79 */
        burst_3_step(e);
        burst_end_check(e);
        break;
    case 4: burst_after_fire(e); break;
    case 5: burst_close(e); break;                              /* then step 2 again */
    }
}
