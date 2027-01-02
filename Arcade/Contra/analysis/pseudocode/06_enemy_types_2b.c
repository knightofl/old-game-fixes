/* Enemy types, second part, 2 of 2.  Fixed ROM E889-EF35 and F980-F9EA: types $21, $2C, $2F-$33, $34-$42 and enemy shot type 7; all but $2C (stage 3) occur in stage 6 only.
 * h = monitor horizontal, 0 = right edge, grows to the LEFT; v = vertical, grows down.
 * What they are (seen in the running game): $2C / $21 / $3B / $3C = explosions, $30-$33 = nozzles that blow a tongue of flame (6 pieces, shot type 7), $3D-$3F = spiked balls that
 * slide up and down on rods, $34 = giant horned head at the entrance of the lair, $35 = curled larva, $2F = fanged mouth in ceiling and floor, $40 = the spiked spore it spits,
 * $36 / $37 = eggs on the floor / at the ceiling, $38 / $39 = long legged creatures with a tail, $3A = the heart, last boss; $41 / $42 = invisible switches. */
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
extern void set_sizes_hp(obj *e, const u8 *three), set_sizes_scaled_hp(obj *e, const u8 *three);      /* TOUCH, SHOOT, HITS (+ 2 * DIP difficulty); step + 1 */

/* ============================================================ types $2C, $21, $3B, $3C: explosions of 4 parts */
static void blast_4part_init(obj *e)   /* @E88E */
{
    enemy_anim_start(e, blast_4part_anims);
    TOUCH(e) = SHOOT(e) = 0;
    e->step++;
    sound_request(0x2E);
}
static void boss_blast_main(obj *e)   /* @E889 type $2C, made at the end of the core of the fortress (type $18, DA39) */
{
    if (e->step == 0) { blast_4part_init(e); return; }
    enemy_anim_step(e);                                     /* @E89F */
    if (script_event & 0x80) { boss_dead++; enemy_free(e); return; }    /* @E8AE stage 3 is won */
    if (script_event) map_replace_blocks(e);
    enemy_free_if_outside(e);
}
static void blast_21_main(obj *e)   /* @E8B4 type $21, around the heart */
{
    if (e->step == 0) { blast_4part_init(e); return; }
    enemy_anim_step(e);                                     /* @E8B9 */
    if (script_event & 0x80) enemy_free(e); else enemy_free_if_outside(e);
}
static void blast_3b_main(obj *e)   /* @E8C6 types $3B, $3C, at the head $34 */
{
    if (e->step == 0) { blast_4part_init(e); return; }
    enemy_anim_step(e);                                     /* @E8CB */
    if (script_event & 0x80) { enemy_free(e); return; }
    if (script_event) map_replace_blocks(e);
    enemy_free_if_outside(e);
}

/* ============================================================ types $41, $42: switches in the enemy list of stage 6 */
extern u8 homing_off;

static void switch_41_main(obj *e)   /* @E8DD no soldiers from distance 1536 to 1920 (the armoured cars), and again from 5120 on (the lair) */
{
    if (spawning_off) spawning_off = 0; else spawning_off++;
    enemy_free(e);
}
static void switch_42_main(obj *e)   /* @E8ED spores fly straight on from distance 5856 to 6088 */
{
    if (homing_off) homing_off = 0; else homing_off++;
    enemy_free(e);
}

/* ============================================================ types $30-$33: flame nozzles; the type gives the direction 0 down, 1 up, 2 left, 3 right */
extern const u16 emitter_anims[4];                          /* four equal lists */
static const u16 emitter_30_window[2] = { 0x20, 0xD8 }, emitter_32_window[2] = { 0x20, 0x80 }, emitter_33_window[2] = { 0x80, 0xD8 };   /* h only */
static const u8 emitter_delays[8] = { 0x80, 0x90, 0xA0, 0xB0, 0xC0, 0xD0, 0xE0, 0xF0 };
extern obj *shot_group_spawn(u8 type, u8 count, obj *e);    /* bB:6F84 count neighbouring free shot records, +6 = number 5 ... 0, direction of the nozzle */

static void emitter_main(obj *e)   /* @E8FD */
{
    if (e->step == 0) {                                     /* @E902 */
        e->dir = e->type - 0x30;
        NEXT_SHOT(e) = random() & 0x1F;                     /* 0 = 256 frames */
        e->step++;
        enemy_anim_start(e, emitter_anims + e->dir);
        return;
    }
    enemy_anim_step(e);                                     /* @E91B */
    if (in_window(e, e->dir <= 1 ? emitter_30_window : e->dir == 2 ? emitter_32_window : emitter_33_window) && --NEXT_SHOT(e) == 0) {
        spawn_x = PX(e->h); spawn_y = PX(e->v);
        if (shot_group_spawn(7, 6, e)) {
            sound_request(0x0D);
            NEXT_SHOT(e) = emitter_delays[random() & 7];
        } else NEXT_SHOT(e) = 8;                            /* @E96C no 6 free records in a row */
    }
    enemy_free_if_outside(e);
}

/* ---- enemy shot type 7: one of the 6 pieces of a flame (records of eshot(), handler table A151) */
#define PIECE(o)   ((o)->f6)                                /* number 0-5 */
#define PIECE_T(o) ((o)->f7)
extern const u16 *const eshot7_by_piece[6];                 /* animation lists by direction */
static const u8 eshot7_times[6][3] = { {1,20,25}, {4,16,24}, {8,12,23}, {12,8,22}, {16,4,21}, {20,1,20} };     /* eshot7_time_ptrs: frames of steps 1, 2, 3 */
static const s16 eshot7_speeds[4][2] = { {0, 0x400}, {0, -0x400}, {0x400, 0}, {-0x400, 0} };                   /* vh, vv: 4 pixels per frame */

static void eshot7_next_state(obj *s)   /* @E994 */
{
    PIECE_T(s) = eshot7_times[PIECE(s)][s->step];
    s->step++;
}
static void eshot7_main(obj *s)   /* @E973 all pieces wait, move out and stand so that they form a row and vanish together */
{
    switch (s->step) {
    case 0:                                                 /* @E97B */
        enemy_anim_start(s, eshot7_by_piece[PIECE(s)] + s->dir);
        eshot7_next_state(s);
        break;
    case 1:                                                 /* @E9A5 */
        if (--PIECE_T(s)) return;
        s->vh = eshot7_speeds[s->dir][0]; s->vv = eshot7_speeds[s->dir][1];
        eshot7_next_state(s);
        break;
    case 2:                                                 /* @E9BD */
        enemy_move(s);
        if (--PIECE_T(s) == 0) eshot7_next_state(s);
        break;
    case 3:                                                 /* @E9C5 */
        enemy_anim_step(s);
        if (--PIECE_T(s) == 0) s->status = 0;
        break;
    }
}

/* ============================================================ types $3D-$3F: spiked balls on rods; they differ only in the path */
extern const u16 press_3d_anims[];
extern const u8 path_3d[];                                  /* F862: 96 frames down, 96 up, 0.25 pixel per frame */
extern const u8 path_3e[];                                  /* F870: 24 frames down 1 pixel per frame, wait 96, up, wait 96 */
extern const u8 path_3f[];                                  /* F888: 12 frames down 2 pixels per frame, wait 128, up, wait 128 */
static const u8 press_sizes[3] = { 0x07, 0x00, 0x04 };      /* shots pass through */
static const u16 press_window[2] = { 0x00, 0xE0 };

static void press_run(obj *e, const u8 *path)
{
    if (e->step == 0) {                                     /* @E9EB */
        motion_script_start(e, path);
        enemy_anim_start(e, press_3d_anims);
        set_sizes_hp(e, press_sizes);
        return;
    }
    if (in_window(e, press_window)) {                       /* @E9FA press_move; outside it stands still */
        contact_on(e);
        motion_script_step(e);
        enemy_move(e);
    }
    enemy_free_if_outside(e);
}
static void press_3d_main(obj *e)   /* @E9CF */ { press_run(e, path_3d); }
static void press_3e_main(obj *e)   /* @E9D4 */ { press_run(e, path_3e); }
static void press_3f_main(obj *e)   /* @E9D9 */ { press_run(e, path_3f); }

/* ============================================================ type $3A: the heart, last boss */
#define HIT_FLASH(o) F(o, 0x16)
extern u8 *fade_ptr; extern u8 PALETTE[];
extern void fade_step(void);                                /* bB:6FE1 8 colours per call, 16 calls = 1 level darker; script_event 1 = all 128 colours black */
extern const u8 boss_3a_pulse_frames[33];                   /* bB:7402 frames of a picture by hit points: 0: 2 ... 32: 42 */
extern const u8 boss_3a_colors[], boss_3a_hit_colors[], boss_3a_weak_colors[], boss_3a_chain_script[] /* 14 explosions of type $21, 8-24 frames apart */;
extern const u16 boss_3a_anims[], boss_3a_blank_list[];
static const u8 boss_3a_sizes[3] = { 0x00, 0x18, 0x20 };
static const u16 boss_3a_window[4] = { 0x00, 0xA0, 0x00, 0xB0 };

static void boss_3a_pulse_speed(obj *e)   /* @EB6D */
{
    for (int part = 0; part < 4; part++) ANIM_T(e, part) = boss_3a_pulse_frames[HITS(e)];
}
static void boss_3a_pulse(obj *e)   /* @EB66 */
{
    enemy_anim_step(e);
    if (script_event) boss_3a_pulse_speed(e);
}
static void boss_3a_main(obj *e)   /* @EA11 */
{
    switch (e->step) {
    case 0:                                                 /* @EA16 */
        enemy_color_start(boss_3a_colors);
        auto_scroll = -1;                                   /* the picture moves on by itself until the heart is in place */
        e->f2 |= F2_ARMOURED;
        set_sizes_hp(e, boss_3a_sizes);                     /* 32 hits at every difficulty */
        enemy_anim_start(e, boss_3a_anims);
        boss_3a_pulse_speed(e);
        break;
    case 1:                                                 /* @EA35 */
        boss_3a_pulse(e);
        if (in_window(e, boss_3a_window)) { contact_on(e); e->step++; }
        enemy_free_if_outside(e);
        break;
    case 2:                                                 /* @EA4B */
        if (!fight_lock && !auto_scroll) fight_lock++;      /* C102 has stopped the scroll at the end of the map */
        boss_3a_pulse(e);
        if (script_event) sound_request(0x1B);              /* heart beat */
        if (e->status & 0x20) {                             /* @EA67 */
            e->status = (e->status & 0xDF) | 0x40;
            if (--HITS(e) <= 8) {                           /* @EA9B no sound for this hit */
                enemy_color_start(boss_3a_weak_colors);
                e->step++;
                enemy_free_if_outside(e);
                return;
            }
            sound_request(0x04);
            HIT_FLASH(e) = 1;
        }
        enemy_color_step();                                 /* @EA83 */
        if (HIT_FLASH(e)) { HIT_FLASH(e) = 0; enemy_color_start(boss_3a_hit_colors); }
        enemy_free_if_outside(e);
        break;
    case 3:                                                 /* @EAA5 */
        boss_3a_pulse(e);
        if (script_event) sound_request(0x1B);
        if (e->status & 0x20) {                             /* @EAB7 */
            e->status &= 0xDF;
            u8 before = HITS(e)--;
            if (before <= 1) {                              /* @EAD0 destroyed */
                e->status |= 0x04;
                enemy_score(e);
                enemy_anim_start(e, blast_4part_anims);
                sound_request(0x2E);
                sound_request(0x80);                        /* fade the music out */
                foes_kill_all();
                shots_clear();
                kill_all_enemies++;                         /* eggs, creatures and spores explode without score */
                spawning_off++;
                e->step++;
                enemy_free_if_outside(e);
                return;
            }
            contact_on(e);
            sound_request(0x04);
        }
        enemy_color_step();                                 /* @EAF8 */
        enemy_free_if_outside(e);
        break;
    case 4:                                                 /* @EB02 */
        enemy_anim_step(e);
        if (!script_event) return;
        map_replace_blocks(e);                              /* burnt background */
        spawn_script_start(e, boss_3a_chain_script);
        color_anim_stop_all();
        e->step++;
        break;
    case 5:                                                 /* @EB1C */
        enemy_anim_step(e);
        if (script_event) enemy_anim_start(e, boss_3a_blank_list);      /* own explosion over: invisible */
        spawn_script_step(e);
        if (script_event & 0x80) { TIMER(e) = 128; e->step++; }
        break;
    case 6:                                                 /* @EB38 */
        if (--TIMER(e)) return;
        e->step++;
        sound_request(0x4C);
        fade_ptr = PALETTE;
        break;
    case 7:                                                 /* @EB4B 16 frames per level, 31 levels: 496 frames */
        fade_step();
        if (!script_event) return;
        ending_step = 1;                                    /* @EB5D finale_run (CCA9): next picture, slow scroll, then the ending */
        stage_clear++;
        enemy_free(e);
        break;
    }
}

/* ============================================================ type $2F: fanged mouth in ceiling or floor that spits spores (type $40, see part 1) */
extern const u16 hatch_2f_anim_list[];
static const u8 hatch_2f_sizes[3] = { 0x00, 0x0D, 0x04 };
static const u16 hatch_2f_window[2] = { 0x10, 0xD8 };
static const u8 hatch_2f_delays[4] = { 0x60, 0xB2, 0x80, 0xC4 };
static const u8 hatch_2f_script[5] = { 1, 0x40, 8, 8, 0 };

static void wait_window_then_hittable(obj *e, const u16 *window)   /* @EBF3 */
{
    if (in_window(e, window)) { contact_on(e); e->step++; }
    enemy_free_if_outside(e);
}
static void hatch_2f_restart(obj *e)   /* @EBB3 */
{
    spawn_script_start(e, hatch_2f_script);
    WAIT(e) = hatch_2f_delays[random() & 3];
    enemy_anim_step(e);
    enemy_free_if_outside(e);
}
static void hatch_2f_main(obj *e)   /* @EB8A */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0:                                                 /* @EB92 */
        enemy_anim_start(e, hatch_2f_anim_list);
        set_sizes_hp(e, hatch_2f_sizes);
        hatch_2f_restart(e);
        WAIT(e) = 1;                                        /* first spore at once */
        break;
    case 1: wait_window_then_hittable(e, hatch_2f_window); break;       /* @EBA6 */
    case 2:                                                 /* @EBAC */
        spawn_script_step(e);
        if (script_event) { hatch_2f_restart(e); return; }
        enemy_anim_step(e);
        enemy_free_if_outside(e);
        break;
    }
}

/* ============================================================ types $36, $37: eggs */
extern u8 players_active;
extern const u16 egg_36_anims[], egg_37_anims[];
static const u8 egg_sizes[3] = { 0x00, 0x0C, 0x10 };
static const u16 egg_window[2] = { 0x00, 0xD8 };
static const u8 egg_36_closed_times[8] = { 0x22, 0x10, 0x14, 0x80, 0x22, 0x10, 0x14, 0x80 };    /* second half: no player in the game (demo); same values */
static const u8 egg_37_closed_times[8] = { 0xE2, 0xC0, 0xEC, 0xF8, 0xE2, 0xC0, 0xEC, 0xF8 };
static const u8 egg_pulse_times[4] = { 4, 8, 10, 2 };
static const u8 egg_36_script[5] = { 1, 0x38, 0, 0, 0 }, egg_37_script[5] = { 1, 0x39, 0, 0, 0 };

static void egg_restart(obj *e, const u8 *script)   /* @EC3B */
{
    const u8 *times = e->type == 0x36 ? egg_36_closed_times : egg_37_closed_times;
    if (!(players_active & 3)) times += 4;
    ANIM_T(e, 0) = times[random() & 3];
    spawn_script_start(e, script);                          /* delay 1: the creature comes at the next end event */
    enemy_free_if_outside(e);
}
static void egg_init_common(obj *e, const u16 *anims)   /* @EBD7 */
{
    enemy_anim_start(e, anims);
    e->f2 |= F2_ARMOURED;
    TIMER(e) = (random() & 0x1F) + 1;
    set_sizes_scaled_hp(e, egg_sizes);
}
static void egg_open_common(obj *e, const u8 *script)   /* @EC10 */
{
    enemy_anim_step(e);
    if (script_event) { e->step++; egg_restart(e, script); return; }
    enemy_free_if_outside(e);
}
static void egg_run_common(obj *e, const u8 *script)   /* @EC24 */
{
    if (in_window(e, egg_window)) {
        enemy_anim_step(e);
        if (script_event & 0x80) {                          /* @EC38 end of the pictures */
            spawn_script_step(e);                           /* no free record: no creature this time */
            egg_restart(e, script);
            return;
        }
        if (script_event) ANIM_T(e, 0) = egg_pulse_times[random() & 3];         /* @EC61 */
    }
    enemy_free_if_outside(e);
}
static void egg_run(obj *e, const u16 *anims, const u8 *script)
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0: egg_init_common(e, anims); break;
    case 1: wait_window_then_hittable(e, egg_window); break;            /* @EBF0 egg_wait */
    case 2: if (--TIMER(e) == 0) e->step++; enemy_free_if_outside(e); break;    /* @EC03 egg_delay */
    case 3: egg_open_common(e, script); break;
    case 4: egg_run_common(e, script); break;
    }
}
static void egg_36_main(obj *e)   /* @EBCC on the floor */      { egg_run(e, egg_36_anims, egg_36_script); }
static void egg_37_main(obj *e)   /* @EC70 at the ceiling */    { egg_run(e, egg_37_anims, egg_37_script); }

/* ============================================================ types $38, $39: creatures. $38 runs on the floor and leaps to the ceiling, $39 the other way round */
#define LEAP_RANGE(o) F(o, 0x15)
extern const u16 creature_38_run_anims[], creature_38_leap_anims[], creature_38_ceiling_anims[], creature_39_ceiling_anims[], creature_39_leap_anims[], creature_39_floor_anims[];

static void creature_init_common(obj *e, const u16 *anims)   /* @EC95 */
{
    static const u8 sizes[3] = { 0x0E, 0x0A, 0x02 };        /* creature_init_data */
    enemy_anim_start(e, anims);
    contact_on(e);
    set_sizes_hp(e, sizes);
    e->vh = 0xC0; e->vv = -0x300; ACC_V(e) = 0x20;
    e->f2 |= F2_ARMOURED;
    e->dir = 12;
    LEAP_RANGE(e) = 72;
}
static void creature_move(obj *e)   /* @ED2D */
{
    enemy_anim_step(e);
    enemy_move(e);
    enemy_free_if_outside(e);
}
static void creature_fly(obj *e)   /* @ECE5 */
{
    enemy_anim_step(e);
    enemy_accel_y_move(e);
    enemy_free_if_outside(e);
}
static bool creature_air(u8 h, u8 v) { u8 code = map_type_at(h, v); return code == 0 || code == 3; }

static void creature_land_test(obj *e, u8 h, u8 v)   /* @ECCD */
{
    if (creature_air(h, v)) { creature_fly(e); return; }
    e->step++;
    e->vh = 0x180; e->vv = 0;
    creature_move(e);
}
static void creature_leap(obj *e, const u16 *anims)   /* @ED0E */
{
    enemy_anim_start(e, anims);
    e->vh = speeds_2_5px[e->dir][0]; e->vv = speeds_2_5px[e->dir][1];
    e->step++;
    creature_move(e);
}
static void creature_land(obj *e, const u16 *anims)   /* @ED52 */
{
    enemy_anim_start(e, anims);
    e->step++;
    e->vh = 0x180; e->vv = 0;
    creature_move(e);                                       /* creature_leap_on: the same three calls */
}
static void creature_38_run(obj *e)   /* @ECEE */
{
    obj *p = target_nearest_player(e);
    u8 mine = PX(e->h), his = PX(p->h);
    if (his >= mine && (u8)(his - mine) <= LEAP_RANGE(e)) {
        aim_at_target(e);
        if (WANT_DIR(e) >= 12) {                            /* left or higher */
            e->dir = WANT_DIR(e) == 12 ? 13 : WANT_DIR(e);
            creature_leap(e, creature_38_leap_anims);
            return;
        }
    }
    creature_move(e);
}
static void creature_38_main(obj *e)   /* @EC8A */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0: creature_init_common(e, creature_38_run_anims); break;      /* @EC92 */
    case 1:                                                 /* @ECC1 */
        if (e->vv < 0) creature_fly(e);
        else creature_land_test(e, PX(e->h) + 0x10, PX(e->v) + 0x20);
        break;
    case 2: creature_38_run(e); break;
    case 3:                                                 /* @ED36 */
        if (creature_air(PX(e->h) + 0x10, PX(e->v))) creature_move(e);
        else creature_land(e, creature_38_ceiling_anims);
        break;
    case 4: creature_move(e); break;                        /* @ED62 */
    }
}
static void creature_39_run(obj *e)   /* @F9AA */
{
    obj *p = target_nearest_player(e);
    if ((u8)(PX(p->h) - PX(e->h)) <= LEAP_RANGE(e)) {       /* also true for a player far behind (184 pixels and more): the direction then forbids the leap */
        aim_at_target(e);
        if (WANT_DIR(e) > 8 && WANT_DIR(e) < 12) {          /* down to the left */
            e->dir = WANT_DIR(e);
            creature_leap(e, creature_39_leap_anims);
            return;
        }
    }
    creature_move(e);
}
static void creature_39_main(obj *e)   /* @ED65 */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0:                                                 /* @F980 */
        creature_init_common(e, creature_39_ceiling_anims);
        e->vv = -e->vv; ACC_V(e) = -ACC_V(e);
        break;
    case 1:                                                 /* @F99B */
        if (e->vv >= 0) creature_fly(e);
        else creature_land_test(e, PX(e->h) + 0x10, PX(e->v));
        break;
    case 2: creature_39_run(e); break;
    case 3:                                                 /* @F9CF */
        if (creature_air(PX(e->h) + 0x10, PX(e->v) + 0x20)) creature_move(e);
        else creature_land(e, creature_39_floor_anims);
        break;
    case 4: creature_move(e); break;                        /* @F9CC */
    }
}

/* ============================================================ type $34: giant head at the entrance of the lair; its mouth releases larvae (type $35) */
#define PICTURES(o) F(o, 0x2D)
extern u8 type34_dying;                                     /* all larvae die with it, enemy_damage_y */
extern const u16 boss_34_anims[], boss_34_cycle_list[], boss_34_hit_cycle_list[];
extern const u8 boss_34_group_easy[], boss_34_group_hard[]; /* FA0A 6 larvae, 30-64 frames apart; FA23 8 larvae, 11-48 frames apart */
static const u8 boss_34_sizes[3] = { 0x20, 0x18, 0x28 };
static const u16 boss_34_window[2] = { 0x00, 0xD8 };
static const u8 boss_34_picture_times[4] = { 20, 30, 16, 36 };
static const u8 boss_34_pauses_easy[4] = { 128, 96, 64, 16 }, boss_34_pauses_hard[4] = { 48, 32, 16, 8 };      /* by DIP difficulty */

static bool strong_players(void) { return (weapon_bits | two_players) != 0; }      /* two players, or any weapon but the first */

static void boss_34_main(obj *e)   /* @ED6D */
{
    if (e->status & 0x04) type34_dying = 1;
    if (e->status & 0x20) color_anim_start(boss_34_hit_cycle_list, 1);
    if (enemy_damage_split(e)) return;                      /* its end makes the explosions $3B, $3C and releases fight_lock: the stage goes on */
    switch (e->step) {
    case 0:                                                 /* @ED92 */
        enemy_anim_start(e, boss_34_anims);
        color_anim_start(boss_34_cycle_list, 1);
        TIMER(e) = 0;
        auto_scroll = -1;
        set_sizes_scaled_hp(e, boss_34_sizes);              /* 40 + 2 * DIP difficulty */
        return;
    case 1:                                                 /* @EDAD */
        if (in_window(e, boss_34_window)) {
            contact_on(e);
            if (PX(e->h) >= 0x30) { fight_lock++; auto_scroll = 0; PICTURES(e) = 0; e->step++; }
        }
        break;
    case 2:                                                 /* @EDCD */
        if (TIMER(e) && --TIMER(e)) break;                  /* pause */
        enemy_anim_step(e);
        if (!script_event) break;
        if (++PICTURES(e) == 4) e->step++;                  /* mouth opens */
        { u8 t = boss_34_picture_times[random() & 3]; for (int part = 0; part < 4; part++) ANIM_T(e, part) = t; }
        sound_request(0x1A);
        break;
    case 3:                                                 /* @EE07 */
        enemy_anim_step(e);
        if (!script_event) break;
        e->step++;
        spawn_script_start(e, strong_players() ? boss_34_group_hard : boss_34_group_easy);
        break;
    case 4:                                                 /* @EE24 */
        spawn_script_step(e);
        if (script_event & 0x80) e->step++;
        break;
    case 5:                                                 /* @EE30 */
        enemy_anim_step(e);
        if (!script_event) break;
        e->step = 2;
        TIMER(e) = (strong_players() ? boss_34_pauses_hard : boss_34_pauses_easy)[dip_difficulty];
        PICTURES(e) = 0;
        break;
    }
    enemy_free_if_outside(e);
}

/* ============================================================ type $35: larva, turns every few frames towards the player in steps of 45 degrees */
extern const u16 flyer_35_anims[16];
static const u8 flyer_35_picture_times[4] = { 3, 6, 2, 10 };
static const u8 flyer_35_turns_easy[4] = { 16, 22, 24, 30 }, flyer_35_turns_hard[4] = { 11, 16, 18, 20 };       /* DIP difficulty 0-1, 2-3 */
static const s16 (*const flyer_35_speed_ptrs[4])[2] = { speeds_2_5px, speeds_2_5px, speeds_2_25px, speeds_3_5px };

static void flyer_35_set_hittable(obj *e)   /* @EF25 */
{
    if ((e->sub | e->flags) & 1) contact_off(e); else contact_on(e);    /* bit 8 of h or v: outside */
}
static void flyer_35_move(obj *e)   /* EF0C */
{
    enemy_anim_step(e);
    if (script_event) ANIM_T(e, 0) = flyer_35_picture_times[random() & 3];
    enemy_move(e);
    enemy_free_if_outside(e);
}
static void flyer_35_new_delay(obj *e)   /* @EEF5 */
{
    TIMER(e) = (dip_difficulty <= 1 ? flyer_35_turns_easy : flyer_35_turns_hard)[random() & 3];
    flyer_35_move(e);
}
static void flyer_35_set_speed(obj *e)   /* @EEBA */
{
    const s16 (*t)[2] = e->dir == WANT_DIR(e) ? speeds_3_5px : flyer_35_speed_ptrs[random() & 3];     /* 1.75 pixels towards the player, else 1.125-1.75 */
    e->vh = half(t[e->dir][0]); e->vv = half(t[e->dir][1]);
    enemy_anim_start(e, flyer_35_anims + (e->dir & 0x0E));
    flyer_35_new_delay(e);
}
static void flyer_35_start(obj *e)   /* @EE75 */
{
    flyer_35_set_hittable(e);
    e->dir = (random() & 6) + 8;                            /* 8, 10, 12, 14: down, left, up to the left */
    e->step++;
    flyer_35_set_speed(e);
    TIMER(e) = (random() & 0x1F) + 0x20;
}
static void flyer_35_fly(obj *e)   /* @EE92 */
{
    flyer_35_set_hittable(e);
    if (--TIMER(e)) { flyer_35_move(e); return; }
    target_nearest_player(e);
    aim_at_target(e);
    WANT_DIR(e) &= 0x0E;
    s8 turn = turn_amount(e);
    if (turn == 0) { flyer_35_new_delay(e); return; }       /* keeps the speed */
    e->dir = (e->dir + (turn >= 0 ? 2 : -2)) & 0x0E;
    flyer_35_set_speed(e);
}
static void flyer_35_main(obj *e)   /* @EE57 */
{
    if (enemy_damage(e)) return;
    switch (e->step) {
    case 0:                                                 /* @EE5F */
        contact_on(e);
        TOUCH(e) = 0x0D; SHOOT(e) = 0x0C; HITS(e) = 2;      /* flyer_35_sizes */
        e->step++;                                          /* goes on at EE75 */
        /* fall through */
    case 1: flyer_35_start(e); break;
    case 2: flyer_35_fly(e); break;
    }
}
