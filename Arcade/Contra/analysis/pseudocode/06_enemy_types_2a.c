/* Enemy types, second part, 1 of 2.  Fixed ROM E021-E888, EF36-F102: end of types $27 / $28, types $15, $1A, $1B, $1F, $20, $22, $23, $25, $26, $2D, $2E, $40,
 * and the shooting of the enemies.  h = monitor horizontal, 0 = right edge, grows to the LEFT; v = vertical, grows down.
 * What the types are (seen in the running game): $15 = eye of the control room (stage 2), $25 = round lamps, $26 = fire rings, $22 / $23 = lifts,
 * $1A = hole in the cliff, $1F = boulder (stage 3), $28 = gun port of the fortress (stage 3), $20 = armoured car (stage 6; "car" in the names is wrong: it has wheels),
 * $2D = two helmet heads (stage 5), $2E = their fire balls, $40 = spiked spore (stage 6). $1B is never created.
 * Hits needed: types with their own hit code (15, 25, 26, 2D) die when the count goes BELOW 0, all others when it reaches 0. */
#include "contra.h"

/* ---- enemy record, see 05_enemy_common.c. With layout 0 the bytes +8 ... +$1F are variables */
#define F2_PLAYER2  0x02        /* +2: target / hit by player 2 */
#define F2_ARMOURED 0x10        /* other sound, no impact flash */
#define TOUCH(o)    F(o, 0x0D)  /* half size for contact with a player, 0 = harmless */
#define SHOOT(o)    F(o, 0x0F)  /* half size for player shots, 0 = shots pass */
#define ACC_H(o)    W(o, 0x06)  /* also position in a spawn or motion script */
#define ACC_V(o)    W(o, 0x12)
#define TIMER(o)    F(o, 0x15)
#define SHOT_KIND(o) F(o, 0x16) /* kind * 2 */
#define NEXT_SHOT(o) F(o, 0x17) /* frames to the next shot */
#define WANT_DIR(o) F(o, 0x18)  /* direction to the target, 0-15: 0 up, 4 right, 8 down, 12 left */
#define SHOTS(o)    F(o, 0x19)  /* shots fired (types 27, 28) or left (eshoot) in the burst */
#define HITS(o)     F(o, 0x1A)
#define WAIT(o)     F(o, 0x1D)  /* timer of the spawn and motion scripts */
#define TARGET(o)   (*target_of(o))         /* word +$1E: record of the target player */
#define CAN_BE_HIT(p) ((p)->status & 0x40)  /* player alive and not under water; enemy: b6 */
#define ANIM_T(o, part) F(o, -4 + 0x18 * (part))

extern u8 script_event;                     /* $10A1: result of the script just stepped: 0 nothing, b7 = end, other values = marker */
extern u8 kill_all_enemies, boss_dead, spawning_off, fight_lock, player_died, two_players, weapon_bits, stage_clear, ending_step;
extern s8 auto_scroll, turn_step;
extern u8 diff_level, dip_difficulty, dip_difficulty_x2;    /* rank 0-15; DIP setting 0-3; twice that */
extern u16 spawn_x, spawn_y;
extern obj **target_of(obj *e);
extern void bank_select(u8 bank);           /* $7000 */

/* 05_enemy_common.c. enemy_damage: true = dead or dying, the handler returns */
struct death;
extern const struct death death_normal, death_boss;
extern bool enemy_damage(obj *e), enemy_damage_type20(obj *e), enemy_damage_split(obj *e);
extern void enemy_die(obj *e, const struct death *d);        /* entry in enemy_damage_y: the enemy dies now: sound, score, status b2, explosion */
extern void enemy_die_run(obj *e, const struct death *d);        /* the same: one frame of the running death */
extern void enemy_anim_start(obj *e, const u16 *list), enemy_anim_step(obj *e), enemy_anim_start_one(obj *slot, const u8 *anim), enemy_anim_step_one(obj *slot);
extern void enemy_color_start(const u8 *script), enemy_color_step(void), color_anim_start(const u16 *list, u8 count), color_anim_stop_all(void);
extern void enemy_free(obj *e), enemy_free_if_outside(obj *e), enemy_move(obj *e), enemy_accel_y_move(obj *e), enemy_accel_xy_move(obj *e), enemy_score(obj *e);
extern void motion_script_start(obj *e, const u8 *script), motion_script_step(obj *e), spawn_script_start(obj *e, const u8 *script), spawn_script_step(obj *e);
extern bool in_window(obj *e, const u16 *window);           /* h min, max, v min, max, limits included: stage types 0-2 test v, 3-5 test h. Clears script_event */
extern obj *target_nearest_player(obj *e), *enemy_spawn(u8 type, u8 layout); extern void aim_at_target(obj *e), accel_to_target(obj *e); extern s8 turn_amount(obj *e);
extern void map_replace_blocks(obj *e), foes_kill_all(void), shots_clear(void);
extern u8 map_type_at(u8 h, u8 v);                          /* floor code of the map, 0 = air */
extern const s16 speeds_2_25px[16][2], speeds_2_5px[16][2], speeds_3_5px[16][2];        /* bank B: vh, vv by direction */
extern const u16 blast_4part_anims[];

static s16 half(s16 v) { return (s16)(v >> 1); }            /* arithmetic */
static void contact_on(obj *e)  { e->status |= 0x40; }      /* can be hit and hurts */
static void contact_off(obj *e) { e->status &= 0xBF; }

/* own hit code of types $15, $25, $26, $2D: true = the hit was the last one */
static bool take_hit(obj *e) { return HITS(e)-- == 0; }     /* 8 hit points = 9 hits */
static void ready_for_next_hit(obj *e) { e->status = (e->status & 0xDF) | 0x40; sound_request(0x15); }

/* ============================================================ types $27, $28: gun ports (rest in 05_enemy_types_1.c) */
#define REAL_HITS(o) F(o, 0x1D)                             /* kept here while closed */
extern u8 burst_count; extern const u8 *burst_shot_ptr, *burst_offset_ptr, *burst_dir_ptr;
extern void burst_step(obj *e), burst_open(obj *e), burst_init_sizes(obj *e, const u8 *three) /* DF26 */, burst_end_check(obj *e) /* DF7B */, stage5_skip_wait(obj *e);
extern const u16 burst_28_anims[];
static const u8 burst_shot_record[3] = { 0x00, 0xC1, 0x00 };
static const u8 burst_28_sizes[3] = { 0x00, 0x1E, 0x0E };
static const u16 burst_28_window[4] = { 0x20, 0xC0, 0x00, 0xC0 };
static const u8 burst_28_offsets[10] = { 4, 16, 16, 16, 28, 16, 40, 16, 52, 16 };
static const u8 burst_28_dirs[5] = { 6, 7, 8, 9, 10 };      /* fan downwards */
static const u8 burst_delay_table[16] = { 112, 110, 108, 106, 104, 96, 80, 64, 48, 44, 42, 40, 38, 36, 34, 32 };

static void burst_next_shot(obj *e, u8 number)   /* @E022 */
{
    SHOTS(e) = number;
    NEXT_SHOT(e) = 2;
}
static void burst_restart(obj *e)   /* @E021 */
{
    burst_next_shot(e, 0);
}
static void burst_after_fire(obj *e)   /* @E02B step 4 */
{
    enemy_anim_step(e);
    if (script_event) e->step++;
}
static void burst_wait_again(obj *e)   /* @E052 */
{
    TIMER(e) = (u8)((random() & 0x7F) + burst_delay_table[diff_level]);
    e->step = 2;                                            /* delay, then burst_open */
}
static void burst_close(obj *e)   /* @E035 step 5 */
{
    if (TIMER(e) && --TIMER(e)) return;                     /* stays open */
    enemy_anim_step(e);
    if (!script_event) return;
    REAL_HITS(e) = HITS(e);
    HITS(e) = 0xFF;                                         /* closed: cannot be destroyed */
    burst_wait_again(e);
}
static void burst_28_main(obj *e)   /* @E067 seen: wide shutter above the gate of the fortress, stage 3; opens and drops 5 black balls in a fan */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0:                                                 /* @E06F */
        enemy_anim_start(e, burst_28_anims);
        burst_init_sizes(e, burst_28_sizes);                /* 14 hit points + 2 * DIP difficulty */
        break;
    case 1:                                                 /* @E07B */
        if (!in_window(e, burst_28_window)) return;
        contact_on(e);
        burst_restart(e);
        burst_wait_again(e);
        break;
    case 2: burst_open(e); break;
    case 3:                                                 /* @E090 */
        burst_shot_ptr = burst_shot_record; burst_offset_ptr = burst_28_offsets; burst_dir_ptr = burst_28_dirs;
        burst_count = 5;
        burst_step(e);
        burst_end_check(e);                                 /* last shot: TIMER = burst_open_times[diff_level], next step */
        break;
    case 4: burst_after_fire(e); break;
    case 5: burst_close(e); break;
    }
}

/* ============================================================ type $25: lamps of the boss rooms, 4 in stage 2 and 4 in stage 5 */
extern u8 small_targets_dead;
extern const u16 target_25_anims[], target_25_hit_anims[], target_25_damaged_anims[], target_25_cycles_list[4];
static const u8 target_25_sizes[3] = { 0x00, 0x0C, 0x06 };

static void set_sizes_scaled_hp(obj *e, const u8 *three)   /* @E0BE */
{
    TOUCH(e) = three[0]; SHOOT(e) = three[1];
    HITS(e) = three[2] + dip_difficulty_x2;
    e->step++;
}
static void target_25_main(obj *e)   /* @E0AD */
{
    switch (e->step) {
    case 0:                                                 /* @E0B2 */
        enemy_anim_start(e, target_25_anims);
        stage5_skip_wait(e);                                /* stage 5: at once, else first picture 128 frames */
        set_sizes_scaled_hp(e, target_25_sizes);
        break;
    case 1:                                                 /* @E0CF */
        enemy_anim_step(e);
        if (script_event) { contact_on(e); e->step++; }
        break;
    case 2:                                                 /* @E0DF */
        if (!(e->status & 0x20)) { enemy_anim_step(e); return; }        /* not hit */
        if (e->status & 0x04) {                             /* @E0FC own copy of "dying" */
            enemy_anim_step(e);
            if (!script_event) return;
            if (!(script_event & 0x80)) { map_replace_blocks(e); return; }      /* marker: wreck in the background */
            color_anim_start(target_25_cycles_list + small_targets_dead, 1);    /* one more light of the room changes */
            small_targets_dead++;
            enemy_free(e);
            return;
        }
        if (take_hit(e)) { enemy_die(e, &death_normal); return; }                /* @E0F3 */
        ready_for_next_hit(e);
        enemy_anim_start(e, HITS(e) <= 4 ? target_25_damaged_anims : target_25_hit_anims);
        break;
    }
}

/* ============================================================ type $15: boss of stage 2, an eye that slides behind a window, and its fire rings (type $26) */
extern u8 boss_rate; extern u16 boss_rate_timer;
extern const u16 boss_15_anims[], boss_15_hit_anims[], boss_15_damaged_anims[], boss_fight_colors_list[2], thrown_26_anims[];
static const u8 boss_15_sizes[3] = { 0x00, 0x0A, 0x20 };
static const u8 boss_15_throw_times[16] = { 192, 184, 176, 160, 144, 128, 112, 96, 80, 64, 48, 32, 24, 20, 16, 13 };

static u8 throw_delay(const u8 *times)
{
    u8 r = random(), i = (diff_level >> 1) + boss_rate;
    return (r & 0x0F) + times[i < 0x0F ? i : 0x0F];
}
static void boss_15_move(obj *e)   /* @E1D7 */
{
    if (player_died && boss_rate > 12) boss_rate = 12;
    if (--boss_rate_timer == 0) {
        if (boss_rate < 15) boss_rate++;
        boss_rate_timer = 320;
        if (boss_rate < 15) e->vh += e->vh >= 0 ? 0x20 : -0x20;         /* @E1FD faster */
    }
    enemy_move(e);
    if (PX(e->h) < 0x50 || PX(e->h) >= 0x90) e->vh = -e->vh;            /* @E222 turn */
}
static void boss_15_throw(obj *e)   /* @E22C */
{
    u8 t = --NEXT_SHOT(e);
    if (t == 8) { if (CAN_BE_HIT(TARGET(e))) return; }                  /* 8 frames before: target dead -> new delay */
    else if (t) return;
    else if (CAN_BE_HIT(TARGET(e))) {                                   /* @E251 */
        spawn_x = PX(e->h); spawn_y = PX(e->v);
        enemy_spawn(0x26, 0);                                           /* no free record: this throw is lost */
    }
    NEXT_SHOT(e) = throw_delay(boss_15_throw_times);                    /* @E26C */
}
static void boss_15_main(obj *e)   /* @E13E */
{
    switch (e->step) {
    case 0:                                                 /* @E143 */
        set_sizes_scaled_hp(e, boss_15_sizes);              /* 32 + 2 * difficulty = 33 hits and more */
        e->vh = 0x100;                                      /* 1 pixel to the left */
        small_targets_dead = 0; boss_rate = 0;
        boss_rate_timer = 192;
        NEXT_SHOT(e) = 4;
        enemy_anim_start(e, boss_15_anims);
        break;
    case 1:                                                 /* @E165 hidden until the 4 lamps are gone */
        if (small_targets_dead != 4) return;
        enemy_anim_step(e);
        if (!script_event) return;
        contact_on(e);
        e->step++;
        color_anim_start(boss_fight_colors_list, 2);
        break;
    case 2:                                                 /* @E184 */
        if (e->status & 0x20) {
            if (e->status & 0x04) { enemy_die_run(e, &death_boss); return; }     /* its end sets boss_dead, D1B9 */
            if (take_hit(e)) { sound_request(0x80); enemy_die(e, &death_boss); return; }      /* @E198 $80 = fade the music out */
            ready_for_next_hit(e);
            enemy_anim_start(e, HITS(e) <= 6 ? boss_15_damaged_anims : boss_15_hit_anims);
            return;                                         /* stands still in the frame of a hit */
        }
        boss_15_move(e);
        target_nearest_player(e);
        boss_15_throw(e);
        enemy_anim_step(e);
        break;
    }
}
static void thrown_26_main(obj *e)   /* @E287 kill_all_enemies has no effect on it: rings in the air fly on after the death of the boss */
{
    static const u8 thrown_26_sizes[3] = { 0x0E, 0x0C, 0x02 };
    switch (e->step) {
    case 0:                                                 /* @E28C */
        enemy_anim_start(e, thrown_26_anims);
        set_sizes_scaled_hp(e, thrown_26_sizes);
        return;
    case 1:                                                 /* @E298 */
        target_nearest_player(e);
        aim_at_target(e);
        e->vh = speeds_2_25px[WANT_DIR(e)][0]; e->vv = speeds_2_25px[WANT_DIR(e)][1];
        contact_on(e);
        e->step++;
        break;
    case 2:                                                 /* @E2C3 */
        if (!(e->status & 0x20)) break;
        if (e->status & 0x04) { enemy_die_run(e, &death_normal); return; }
        if (take_hit(e)) { enemy_die(e, &death_normal); return; }
        ready_for_next_hit(e);
        break;
    }
    enemy_move(e);                                          /* @E2F4 */
    enemy_anim_step(e);
    enemy_free_if_outside(e);
}

/* ============================================================ types $22, $23: lifts on the two poles of stage 2, they carry the winners up */
extern u8 lift_right_go, lift_left_go, lifts_done, lift_sound_on;       /* go: set by the player code at 9D03 */
extern s16 lift_right_speed, lift_left_speed;
extern u8 players_active;
extern const u16 lift_anims[];
static const u8 lift_sizes[3] = { 0x10, 0x04, 0x04 };       /* half length, half height, kind of ground */

static void lift_run(obj *e, u8 go)
{
    u16 v;
    switch (e->step) {
    case 0:                                                 /* @E330 end of lift_left_init (E313) and lift_right_init (E321) */
        TOUCH(e) = lift_sizes[0]; SHOOT(e) = lift_sizes[1]; HITS(e) = lift_sizes[2];
        e->vh = e->vv = 0;
        e->status |= 0x08;                                  /* can be stood on */
        e->step++;
        break;
    case 1:                                                 /* @E355 */
        if (!go) return;                                    /* nobody has stepped on */
        e->vv = -0x100;                                     /* 1 pixel up per frame */
        if (!lift_sound_on) { lift_sound_on++; sound_request(0x4B); }
        e->step++;
        break;
    case 2:                                                 /* @E36C lift_rise */
        v = (u16)((e->flags & 1) << 8 | PX(e->v));
        if (v < 0x1D8 || v > 0x1E0) { enemy_move(e); return; }
        e->vv = 0;                                          /* 32-40 pixels above the picture */
        lifts_done++;
        e->step++;
        break;
    case 3:                                                 /* @E38B lift_end_stage: with two players in the game both lifts must be up */
        if ((players_active & 3) == 3 && lifts_done != 2) return;
        stage_clear++;
        break;
    }
}
static void lift_right_main(obj *e)   /* @E2FD */
{
    if (e->step == 0) {                                     /* @E321 */
        lift_right_go = lift_left_go = lifts_done = 0;
        enemy_anim_start(e, lift_anims);
    }
    lift_run(e, lift_right_go);
    lift_right_speed = e->vv;                               /* the player on it moves with this speed */
}
static void lift_left_main(obj *e)   /* @E308 */
{
    if (e->step == 0) {                                     /* @E313 */
        enemy_anim_start(e, lift_anims);
        e->flags ^= 0x20;                                   /* mirrored */
    }
    lift_run(e, lift_left_go);
    lift_left_speed = e->vv;
}

/* ============================================================ type $1B: unused. Would sway down the picture, harmful, 1 hit point. In no list and in no spawn script */
extern const u16 sway_1b_anims[];
extern const u8 path_1b[];                                  /* F729: 16 frames h +0.25, 8: -0.5, 4: +1/16, 4: -1/16, 3: +1 (v +0.25), 12: -0.25; else v +1; for ever */
static const u16 sway_1b_window[4] = { 0, 0, 0, 0xC8 };

static void sway_1b_main(obj *e)   /* @E39E */
{
    if (enemy_damage(e)) return;
    if (e->step == 0) {                                     /* @E3A6 */
        motion_script_start(e, path_1b);
        TOUCH(e) = 0x10; SHOOT(e) = 0x10; HITS(e) = 1;
        e->step++;
        enemy_anim_start(e, sway_1b_anims);
        return;
    }
    contact_off(e);                                         /* @E3C2 */
    if (in_window(e, sway_1b_window)) contact_on(e);
    enemy_anim_step(e);
    motion_script_step(e);
    enemy_move(e);
    enemy_free_if_outside(e);
}

/* ============================================================ types $1A, $1F: hole in the cliff and the boulder that grows in it, falls and bounces (stage 3) */
extern const u16 dropper_1a_anims[], bouncer_1f_hang_anims[], bouncer_1f_roll_anims[];
static const u16 dropper_1a_window[4] = { 0, 0, 0, 0xD0 };
static const u8 dropper_1a_sizes[3] = { 0, 0, 0xFF };       /* neither touched nor shot */
static const u8 dropper_1a_script[5] = { 0x01, 0x1F, 0, 0, 0 };         /* type $1F at the same place, once */
static const u8 dropper_delay_table[16] = { 224, 222, 220, 218, 216, 212, 208, 204, 200, 196, 192, 188, 184, 180, 176, 112 };

static void set_sizes_hp(obj *e, const u8 *three)   /* @E3F3 used by many types */
{
    TOUCH(e) = three[0]; SHOOT(e) = three[1]; HITS(e) = three[2];
    e->step++;
}
static void dropper_1a_restart(obj *e)   /* @E415 */
{
    spawn_script_start(e, dropper_1a_script);
    WAIT(e) = (random() & 0x1F) + dropper_delay_table[diff_level];
}
static void dropper_1a_step(obj *e)   /* @E40E */
{
    spawn_script_step(e);
    if (script_event) dropper_1a_restart(e);
}
static void dropper_1a_main(obj *e)   /* @E3E2 */
{
    if (e->step == 0) {                                     /* @E3E7 */
        enemy_anim_start(e, dropper_1a_anims);
        dropper_1a_restart(e);
        set_sizes_hp(e, dropper_1a_sizes);
        return;
    }
    if (in_window(e, dropper_1a_window)) dropper_1a_step(e);        /* @E401 */
    enemy_free_if_outside(e);
}
static void bouncer_1f_main(obj *e)   /* @E42C */
{
    static const u8 sizes[3] = { 0x0E, 0x0E, 0x08 };        /* bouncer_1f_init_data */
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0:                                                 /* @E434 */
        enemy_anim_start(e, bouncer_1f_hang_anims);
        TIMER(e) = 128;
        set_sizes_hp(e, sizes);
        e->vh = 0x20; e->vv = 0;                            /* slowly to the left */
        ACC_V(e) = 0x10;
        return;
    case 1:                                                 /* @E453 in the hole, harmless */
        enemy_anim_step(e);
        if (--TIMER(e) == 0) {
            e->step++;
            contact_on(e);
            enemy_anim_start(e, bouncer_1f_roll_anims);
        }
        enemy_free_if_outside(e);
        return;
    case 2:                                                 /* @E46C */
        if (map_type_at(PX(e->h) + 0x10, PX(e->v) + 0x20)) {            /* any code but air, also water */
            e->step++;
            TIMER(e) = 32;                                  /* no ground test: it falls through this ledge after a small hop */
            e->vv = -(s16)(e->vv >> 2);
        }
        break;
    case 3:                                                 /* @E496 */
        if (--TIMER(e) == 0) e->step--;
        break;
    }
    enemy_accel_y_move(e);                                  /* @E48D */
    enemy_anim_step(e);
    enemy_free_if_outside(e);
}

/* ============================================================ type $20: armoured car of stage 6 (two of them), 6 parts, gun turret with 3 directions */
#define PAUSE(o)     F(o, 0x2D)                             /* units of 4 frames */
#define OLD_STATUS(o) F(o, 0x2E)
#define BASE_V(o)    F(o, 0x35)
#define GUN(o)       ((obj *)((u8 *)(o) + 0x30))            /* part 3 */
extern const u16 car_20_anims[]; extern const u8 *const car_gun_anims[3], *const car_gun_recoil_anims[3], car_colors[];
extern const struct bob { u8 frames; s8 dv; } *bob_ptr(obj *e);         /* the word +6 */
extern void set_bob_ptr(obj *e, const struct bob *p);
static const struct bob car_bobbing[9] = { {12,-2}, {16,0}, {4,-1}, {24,0}, {8,-1}, {2,-2}, {4,-1}, {4,0}, {0,0} };
static const u16 car_window[4] = { 0, 0xBF, 0, 0 };
static void eshoot_init(obj *e, u8 kind), eshoot_step(obj *e);

static void car_damage_color(obj *e)   /* @E5D6 */
{
    if ((OLD_STATUS(e) & 0x20) && (HITS(e) & 7) == 0) enemy_color_step();       /* every 8th hit: next colour, redder */
}
static void car_move(obj *e)   /* @E58A */
{
    if (PAUSE(e)) {
        if ((frame_count & 3) == 0) PAUSE(e)--;
        enemy_anim_step_one(GUN(e));
        enemy_free_if_outside(e);
        return;
    }
    if (--WAIT(e) == 0) {                                   /* @E5A9 */
        const struct bob *b = bob_ptr(e);
        if (b->frames == 0) b = car_bobbing;
        WAIT(e) = b->frames;
        e->v = (u16)((u8)(BASE_V(e) + b->dv) << 8 | (e->v & 0xFF));
        set_bob_ptr(e, b + 1);
    }
    if ((frame_count & 7) == 0) sound_request(0x19);        /* @E5C8 engine */
    enemy_anim_step(e);
    enemy_move(e);
    enemy_free_if_outside(e);
}
static void car_main(obj *e)   /* @E49F */
{
    static const u8 sizes[3] = { 0x20, 0x1A, 0x39 };        /* car_init_data: 57 hits */
    OLD_STATUS(e) = e->status;                              /* enemy_damage clears the hit bit */
    if (enemy_damage_type20(e)) return;
    car_damage_color(e);
    switch (e->step) {
    case 0:                                                 /* @E4AF */
        set_sizes_hp(e, sizes);
        e->vh = 0xC0; e->vv = 0;
        eshoot_init(e, 5);
        TIMER(e) = 1;
        BASE_V(e) = PX(e->v);
        WAIT(e) = 1; set_bob_ptr(e, car_bobbing);
        PAUSE(e) = 0;
        enemy_anim_start(e, car_20_anims);
        enemy_color_start(car_colors);
        return;
    case 1:                                                 /* @E4E5 */
        if (in_window(e, car_window)) {
            contact_on(e);
            e->dir = 12;                                    /* left */
            target_nearest_player(e);
            e->step++;
        }
        break;
    case 2:                                                 /* @E4FF */
        if (!in_window(e, car_window)) contact_off(e);   /* @E507 cannot happen: h is 0-$10 here */
        if (PX(e->h) < 0x10) break;
        PAUSE(e) = 0x60;                                    /* stops 384 frames at the right edge */
        NEXT_SHOT(e) = 64;
        e->step++;
        break;
    case 3:                                                 /* @E51F */
        if (!in_window(e, car_window)) { contact_off(e); break; }
        if (--TIMER(e) == 0) {
            target_nearest_player(e);
            aim_at_target(e);
            turn_amount(e);
            if (turn_step) {                                /* one of 16 directions per 16 frames */
                u8 d = (e->dir + (turn_step >= 0 ? 1 : -1)) & 0x0F;
                if (d <= 12 && d >= 10) e->dir = d;
            }
            TIMER(e) = 16;
            enemy_anim_start_one(GUN(e), car_gun_anims[e->dir - 10]);
        }
        eshoot_step(e);
        if (script_event) enemy_anim_start_one(GUN(e), car_gun_recoil_anims[e->dir - 10]);
        break;
    }
    car_move(e);
}

/* ============================================================ type $2D: the two heads of stage 5. They split into two shaking images; both share boss_rate */
#define PHASE(o)     ((o)->dir)
#define SHAKE(o)     F(o, 0x12)                             /* offset of this frame, sign changes every frame */
#define SHAKE_MAX(o) F(o, 0x13)
extern u8 pair_dead;
extern void en_shake_grow(obj *e), en_shake_shrink(obj *e);             /* bank B: one pixel more / less, h += offset, other side; script_event 1 = at the limit / at 0 */
extern const u16 boss_2d_anims[], boss_2d_hit_anims[], boss_2d_damaged_anims[];
static const u8 boss_2d_sizes[3] = { 0x00, 0x08, 0x0E };
static const u8 boss_2d_phase_times[16] = { 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17 };
static const u8 boss_2d_throw_times[16] = { 160, 156, 152, 144, 136, 132, 128, 120, 112, 104, 96, 88, 80, 48, 32, 8 };

static void boss_2d_rate(obj *e)   /* @E728 called by both heads: with two alive the rate grows every 384 frames, with one every 768 */
{
    if (player_died && boss_rate >= 8) boss_rate = 8;
    if (--boss_rate_timer == 0) {
        if (boss_rate < 15) boss_rate++;
        boss_rate_timer = 768;
    }
}
static void boss_2d_throw(obj *e)   /* @E759 as boss_15_throw */
{
    u8 t = --NEXT_SHOT(e);
    if (t == 8) { if (CAN_BE_HIT(TARGET(e))) return; }
    else if (t) return;
    else if (CAN_BE_HIT(TARGET(e))) {
        spawn_x = PX(e->h); spawn_y = PX(e->v);             /* the image shown in this frame */
        enemy_spawn(0x2E, 0);
    }
    NEXT_SHOT(e) = throw_delay(boss_2d_throw_times);        /* @E799 */
}
static void boss_2d_phase(obj *e)
{
    bank_select(0x0B);
    switch (PHASE(e)) {
    case 0:                                                 /* @E6B4 boss_2d_rest_start */
        SHAKE(e) = 0; SHAKE_MAX(e) = 0x50;
        TIMER(e) = boss_2d_phase_times[boss_rate];
        PHASE(e)++;
        break;
    case 1:                                                 /* @E6CC boss_2d_rest: one picture, the only time it can be hit */
        if (--TIMER(e) == 0) { contact_off(e); PHASE(e)++; }
        break;
    case 2:                                                 /* @E6DA boss_2d_split: 80 frames */
        en_shake_grow(e);
        if (script_event) { TIMER(e) = boss_2d_phase_times[~boss_rate & 0x0F]; PHASE(e)++; }
        break;
    case 3:                                                 /* @E6FB boss_2d_apart */
        en_shake_grow(e);
        if (--TIMER(e) == 0) PHASE(e)++;
        break;
    case 4:                                                 /* @E70F boss_2d_join */
        en_shake_shrink(e);
        if (script_event) { contact_on(e); PHASE(e) = 0; }
        break;
    }
}
static void boss_2d_main(obj *e)   /* @E5EB */
{
    switch (e->step) {
    case 0:                                                 /* @E5F0 */
        set_sizes_scaled_hp(e, boss_2d_sizes);
        e->vh = 0x40;                                       /* never used */
        small_targets_dead = 0; pair_dead = 0;
        PHASE(e) = 0;
        boss_rate = dip_difficulty_x2;
        boss_rate_timer = 768;
        enemy_anim_start(e, boss_2d_anims);                 /* NEXT_SHOT is not set: record cleared at the start of the stage, so 256 frames */
        break;
    case 1:                                                 /* @E615 */
        if (small_targets_dead != 4) return;
        enemy_anim_step(e);
        if (!script_event) return;
        contact_on(e);
        spawning_off++;                                     /* no new soldiers */
        e->step++;
        color_anim_start(boss_fight_colors_list, 2);
        break;
    case 2:                                                 /* @E637 */
        if (e->status & 0x20) {
            if (e->status & 0x04) {                         /* @E669 explosion */
                const struct death *d = &death_normal;
                if (pair_dead == 2) { sound_request(0x80); d = &death_boss; }   /* @E674 in EVERY frame: analysis/bugs/enemies_b.md */
                enemy_die_run(e, d);
                return;
            }
            if (take_hit(e)) {
                pair_dead++;
                if (boss_rate < 13) boss_rate = boss_rate + 3 < 14 ? boss_rate + 3 : 13;        /* the other one hurries */
                enemy_die(e, &death_boss);                   /* @E660 */
                return;
            }
            ready_for_next_hit(e);
            enemy_anim_start(e, HITS(e) <= 6 ? boss_2d_damaged_anims : boss_2d_hit_anims);
            return;
        }
        boss_2d_phase(e);                                   /* @E6A0 */
        boss_2d_rate(e);
        target_nearest_player(e);
        boss_2d_throw(e);
        enemy_anim_step(e);
        break;
    }
}

/* ============================================================ types $2E (fire ball of $2D) and $40 (spore of $2F): brake, then follow the player */
#define FIRST_VH(o)  F(o, 0x15)                             /* high byte of the first speed */
extern u8 homing_off;                                       /* switched by type $42 */
extern const u16 homing_2e_anims[], homing_2e_fast_anims[], homing_40_anims[], homing_40_fast_anims[];
static const u8 homing_sizes[3] = { 0x09, 0x06, 0x01 };

static void homing_brake(obj *e)   /* @E83C */
{
    u16 v = e->vv >= 0 ? e->vv : -e->vv;
    if (!(((u16)e->vh >> 8 ^ FIRST_VH(e)) & 0x80) && v > 0x18) return;  /* until vh turns or vv is nearly 0 */
    accel_to_target(e);
    PHASE(e)++;
    enemy_anim_start(e, e->type == 0x40 ? homing_40_fast_anims : homing_2e_fast_anims);
}
static void homing_follow(obj *e)   /* @E867 */
{
    target_nearest_player(e);
    if (homing_off) return;                                 /* keeps the last acceleration */
    if (CAN_BE_HIT(TARGET(e))) accel_to_target(e);
}
static void homing_fly(obj *e)   /* @E82B */
{
    if (PHASE(e) == 0) homing_brake(e); else homing_follow(e);
    enemy_accel_xy_move(e);                                 /* @E833 */
    enemy_anim_step(e);
    enemy_free_if_outside(e);
}
static void homing_start(obj *e, const s16 speeds[16][2])   /* @E7E9 */
{
    e->vh = half(speeds[WANT_DIR(e)][0]);
    FIRST_VH(e) = (u8)((u16)e->vh >> 8);
    e->vv = half(speeds[WANT_DIR(e)][1]);
    accel_to_target(e);
    ACC_H(e) = -ACC_H(e);                                   /* against the flight: brakes */
    ACC_V(e) = -ACC_V(e);
    PHASE(e) = 0;
    contact_on(e);
    e->step++;
    enemy_accel_xy_move(e);                                 /* E833 */
    enemy_anim_step(e);
    enemy_free_if_outside(e);
}
static void homing_40_main(obj *e)   /* @E7B4 */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0: enemy_anim_start(e, homing_40_anims); set_sizes_hp(e, homing_sizes); break;                             /* @E7BC */
    case 1: target_nearest_player(e); aim_at_target(e); homing_start(e, speeds_2_5px); break;                       /* @E7C1 1.25 pixels */
    case 2: homing_fly(e); break;
    }
}
static void homing_2e_main(obj *e)   /* @E7CC */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0: enemy_anim_start(e, homing_2e_anims); set_sizes_hp(e, homing_sizes); break;                             /* @E7D4 */
    case 1: target_nearest_player(e); aim_at_target(e); homing_start(e, speeds_2_25px); break;                      /* @E7E0 1.125 pixels */
    case 2: homing_fly(e); break;
    }
}

/* ============================================================ shooting of the stage enemies.  Users: types $0D, $1C (kind 0), $0E (1), $13 (2), $14 (3), $1D (4), $20 (5) */
struct shot_record { u8 type, status, speed_high; };
extern const struct shot_record *const eshoot_record_table[6];          /* bank B: {0,C1,0} {0,C1,0} {5,C1,0} {5,C1,1} {0,81,0} {0,C1,0} */
extern const s8 (*const eshoot_muzzle_table[6])[2];                     /* dh, dv: 16 pairs by direction for kinds 0, 1, 5, else one pair */
static const u8 eshoot_muzzle_by_dir[6] = { 1, 1, 0, 0, 0, 1 };
static const u8 eshoot_min_distance[6] = { 0x10, 0x10, 1, 1, 1, 1 };
extern const s16 (*const eshoot_slow_speed_table[6])[2];                /* rank 0-5: 2 pixels per frame for all kinds */
extern const u8 *const eshoot_pause_table[6];               /* 16 bytes by rank: frames between bursts, 160-34; kind 5: 64-6 */
extern const u8 *const eshoot_delay_table[6];               /* the same inside a burst: kinds 0, 1, 5: 12-6; else 160-34 */
extern const u8 *const eshoot_burst_table[6];               /* shots per burst: 0: 1-3, 1: 2-6, 2 and 3: 1, 4: 1-3, 5: 3-5 */
extern u8 eshoot_by_dir, eshoot_total /* only written */;
extern const u8 eshot_script[], eshot_stage3_pic[];         /* bank A */
extern void script_set(obj *o, const u8 *script), cshot_aim(obj *e, obj *s), eshot_take_aim_speed(obj *s);
static obj *const no_shot = NULL;

static void eshoot_sound_09(void)   /* @F0F9 */ { sound_request(0x09); }
static void eshoot_sound_0c(void)   /* @F0FE */ { sound_request(0x0C); }
static void (*const eshoot_sound_ptrs[6])(void) = { eshoot_sound_09, eshoot_sound_09, eshoot_sound_0c, eshoot_sound_0c, eshoot_sound_09, eshoot_sound_09 };

static obj *eshot_find_free(void)   /* @F0CA */
{
    int n = stage_type == 5 ? 8 : 12;                       /* bases: the last 4 records are the rolling barrels */
    for (int i = 0; i < n; i++) if (eshot(i)->status == 0) return eshot(i);
    return no_shot;
}
static void eshoot_set_delay(obj *e, const u8 *by_rank)   /* @F0B6 */
{
    NEXT_SHOT(e) = (random() & 0x0F) + by_rank[diff_level];
}
static void eshoot_new_burst(obj *e)   /* @F095 */
{
    SHOTS(e) = eshoot_burst_table[SHOT_KIND(e) >> 1][diff_level];
    eshoot_set_delay(e, eshoot_pause_table[SHOT_KIND(e) >> 1]);
}
static void eshoot_init(obj *e, u8 kind)   /* @F0C4 */
{
    SHOT_KIND(e) = kind * 2;
    eshoot_new_burst(e);
}
static void eshoot_place(obj *e, obj *s, const s8 *muzzle)   /* @EFF4 */
{
    u8 kind = SHOT_KIND(e) >> 1;
    u16 h = (u16)((e->sub << 8 | PX(e->h)) + muzzle[0]);
    u16 v = (u16)(((e->flags & 1) << 8 | PX(e->v)) + muzzle[1]);
    s->sub = h >> 8 & 1; s->h = (u16)(h << 8);
    s->flags |= v >> 8 & 1; s->v = (u16)(v << 8);
    if (kind != 2 && kind != 3 && kind != 4) {              /* @F047 speed by rank */
        const s16 (*t)[2] = diff_level < 6 ? eshoot_slow_speed_table[kind] : diff_level < 12 ? speeds_2_25px : speeds_2_5px;
        s->vh = t[e->dir][0]; s->vv = t[e->dir][1];
    }
    script_event++;                                         /* @F070 1 = one shot */
    eshoot_total++;
    eshoot_sound_ptrs[kind]();
    if (--SHOTS(e)) { eshoot_set_delay(e, eshoot_delay_table[kind]); return; }
    script_event++;                                         /* 2 = the burst is over */
    eshoot_new_burst(e);
}
static void eshoot_lob(obj *e, obj *s, const s8 *muzzle)   /* @F0E6 kind 4: the grey balls of the base walls */
{
    W(s, 0x06) = W(e, 0x1E);                                /* target record */
    s->f2 = 0;                                              /* aim at the player */
    cshot_aim(e, s);                                        /* speed by distance */
    eshot_take_aim_speed(s);                                /* scaled by rank */
    eshoot_place(e, s, muzzle);
}
static void eshoot_try(obj *e)   /* @EF51 */
{
    u8 kind = SHOT_KIND(e) >> 1; obj *p = TARGET(e), *s;
    eshoot_by_dir = eshoot_muzzle_by_dir[kind];
    const s8 *muzzle = eshoot_muzzle_table[kind][eshoot_by_dir ? e->dir : 0];
    if ((u16)((e->sub << 8 | PX(e->h)) + muzzle[0]) >> 8) goto skip;                    /* @EF72 muzzle outside the picture */
    if ((u16)(((e->flags & 1) << 8 | PX(e->v)) + muzzle[1]) >> 8) goto skip;            /* @EF82 */
    u8 dh = F(e, 0x09) >= F(p, 0x2A) ? F(e, 0x09) - F(p, 0x2A) : F(p, 0x2A) - F(e, 0x09);
    u8 dv = F(e, 0x0A) >= F(p, 0x2B) ? F(e, 0x0A) - F(p, 0x2B) : F(p, 0x2B) - F(e, 0x0A);
    if ((u8)(dv + dh) < eshoot_min_distance[kind]) goto skip;                           /* @EF9E 8 bit sum: 256-271 counts as near, analysis/bugs/enemies_b.md */
    s = eshot_find_free();                                  /* @EFAA */
    if (!s) goto skip;
    const struct shot_record *r = eshoot_record_table[kind];
    s->type = r->type; s->step = 0; s->status = r->status;
    s->vh = (s16)(r->speed_high << 8 | (s->vh & 0xFF));     /* @EFCC for shot type 5 (kinds 2, 3): 0 / 1 = falls with 1.19 / 1.5 pixels sideways (A32F); the others get a speed below */
    s->f5 = 12;                                             /* frames at the muzzle */
    if (kind == 4) { eshoot_lob(e, s, muzzle); return; }
    script_set(s, stage == 3 ? eshot_stage3_pic : eshot_script);
    eshoot_place(e, s, muzzle);
    return;
skip:
    eshoot_new_burst(e);                                    /* @EFA4 no shot: wait a whole pause */
}
static void eshoot_step(obj *e)   /* @EF36 script_event: 0 no shot, 1 shot, 2 last shot of the burst */
{
    script_event = 0;
    if (!CAN_BE_HIT(TARGET(e))) return;                     /* the delay stands still */
    if (--NEXT_SHOT(e) == 0) eshoot_try(e);
}
