/* Bank 1, $5400-$7FFF: wall and edge response, last boss entrance, target choice and ranks, AI helper decisions, floor effects,
 * bounce, leaving the picture, mission start, garage door, double tap, the guards of the last fight, depth limits, demo input.
 *
 * Time: a pass is one round of the main loop. Enemies and all player states except 0 run in every second pass ("call" below).
 * Object states: 0 walk, 1 knocked down, 2 hit, 3 dazed, 4 get up (crouched), 5 lying, 6 holds somebody from the front, 7 attack, 8 attack out of
 * a hold, 9 holds from behind, $A held from behind, $B falls into a pit, $C held from the front (not drawn), $11 leap or fall, $18 sinks.
 * Directions +dir: $00 = +y (away from the viewer), $40 = +x, $80 = -y, $C0 = -x. Speed $10 = 2 pixels per call. facing b7: looks left.
 *
 * Not written out: b1_stub_61d4 @b1:61D4 and b1_stub_64aa @b1:64AA are a bare RTS; $5BA6, $5BEB and $62BC are leftovers without a reference;
 * $6548-$6FFF is stale code of an older build, never executed. */
#include "dd.h"

/* ---- other ranges ---- */
extern void far_state_begin(obj *o);                    /* timer = step = 0, state |= $80; enemies: hitflags b7 off, f1d++ */
extern void far_object_move(obj *o);                    /* add the speed to the position, by the motion mode */
extern void far_walk_animate(obj *o);
extern u8   far_random(void);
extern u8   far_chance_roll(u8 limit, u8 level);        /* b5:5217: $FF with a chance of (min(level + difficulty, limit) + 1) / 8, else 0 */
extern void far_load_hitbox(obj *o);                    /* probe points of the pose -> col_probes */
extern void far_col_map_check(void);                    /* col_old_x.. -> col_out_x.., col_surface, col_blocked, col_floor, col_floor2 */
extern void far_speed_x_negate(obj *o);
extern void obj_move_commit(obj *o);                    /* take the position the map test has corrected */
extern void obj_move_undo(obj *o);                      /* back to the position before the step */
extern void draw_list_add(obj *o);
extern struct { u8 sides; u16 dx, dy; } far_object_delta_xy(const obj *o, const obj *other);    /* sides: b0 other is left, b1 at lower y; |dx|, |dy| */
/* bank 5: enter enemy_index into the near list (|dx| < $40, key = (dx*dx + dy*dy) >> 8) or the far list (key = |dx|) of a player */
extern void far_rank_add_p1(obj *e), far_rank_add_p2(obj *e), far_rank_add_nearer(obj *e);

/* ---- RAM ---- */
extern struct { u16 old_x, old_y, old_z, new_x, new_y, new_z; u8 facing; } col_old_x;   /* 0B31 query for the map test */
extern u16 col_out_y;                                   /* 0B50 */
extern u8 col_surface;                                  /* 0B4A kind of floor: 4 hole, 5 water, 6 pit, 8-C floors with a meaning (9 conveyor belt) */
extern u8 col_blocked;                                  /* 0B4B b0 blocked at the right, b2 at the left (b1, b3 in depth) */
extern u8 col_floor2, col_floor;                        /* 0B4C 0B4D b7-b4 = probe points 1-4 stand on a floor of kind 8-C / on normal floor */
extern u8 intro_step;                                   /* 0E55 b7 = step initialised */
extern obj *intro_prop;                                 /* 0E53 item that shows the boss before he moves */
extern u8 final_spawn_n, gate_flags, lift_door_ctl, sign_active, scroll_mode, clock_flags;
extern u8 target_dx, target_dy, target_side;            /* 0E48 distances to the target player, side: b0 he is left, b1 at lower y */
extern obj *target_obj;                                 /* 0E4B */
typedef struct { u8 dist, enemy; } pair;
extern u8 near_n[2], far_n[2];                          /* 0080 0093 (player 1), 00A6 00B9 (player 2) */
extern pair near_list[2][9], far_list[2][9];            /* 0081 0094, 00A7 00BA, sorted by b5:6F7F */
extern pair near_merged[18], far_merged[18];            /* 09F9 0A1D */
extern u8 item5_free_n, item6_free_n, enemy_flag45_n;
extern const u8 item_count_offsets[7];                  /* b1:49FD $FF = kind is not counted */
extern u8 *const item_count_ptrs[5];
extern u8 intro_door_n, intro_door_hold, intro_ready;
extern u8 IO_SOUNDLATCH, IO_DSW1;

enum { DIR_UP = 0x00, DIR_RIGHT = 0x40, DIR_DOWN = 0x80, DIR_LEFT = 0xC0, LEFT = 0x80 };        /* up / down in depth */
enum { ST_WALK, ST_KNOCKED, ST_GET_UP = 4, ST_LYING, ST_HOLD, ST_ATTACK, ST_HOLD_ATTACK, ST_HOLD_BEHIND, ST_HELD_BEHIND, ST_FALL_OUT, ST_HELD_FRONT,
       ST_LEAP = 0x11, ST_SINK = 0x18, ST_GUARD_WALK = 0x1A, ST_GUARD_JUMP };

static obj *at(u16 a)          { return (obj *)(uintptr_t)a; }                 /* 16 bit pointer in a record */
static u16  adr(const obj *o)  { return (u16)(uintptr_t)o; }
static obj *enemy_at(u8 n)     { return (obj *)((u8 *)enemies + 0x55 * n); }   /* records are shorter than obj */
static obj *item_at(u8 n)      { return (obj *)((u8 *)items + 0x21 * n); }
static u8   state_of(const obj *o)     { return o->state & 0x3F; }
static void motion_mode(obj *o, u8 m)  { o->on = (o->on & 0xF0) | m; }
static bool first_call(obj *o)         { if (o->state & 0x80) return false; o->state |= 0x80; return true; }
static bool step_begins(void)          { if (intro_step & 0x80) return false; intro_step |= 0x80; return true; }
/* types 2-$C and $22, $23 share tables of 11 entries: $22 -> 9 ... */
static u8   type_index(u8 type)        { return (type >= 0x22 ? type - 0x17 : type) - 2; }

/* ==== walls and edges ==== */
static const s16 probe_step_short[8][2] = {{16,0},{16,0},{16,0},{16,0},{-16,0},{-16,0},{-16,0},{-16,0}};                /* @b1:543B */
static const s16 probe_step_long[8][2]  = {{64,8},{64,8},{64,0},{64,-8},{-64,-8},{-64,-8},{-64,0},{-64,8}};             /* @b1:545B never selected */

/* Query for the place one step ahead; the caller adds z and the facing. */
static void col_probe_ahead(const obj *o, bool long_step)       /* @b1:5409 */
{
    const s16 *d = (long_step ? probe_step_long : probe_step_short)[o->dir >> 5];
    u16 nx = o->x + d[0];
    if (nx >> 8 == 0xFF) nx = 0;                                /* left of the map */
    col_old_x.old_x = o->x;  col_old_x.new_x = nx;
    col_old_x.old_y = o->y;  col_old_x.new_y = o->y + d[1];
}

/* Used by enemy_look_ahead b1:5341: these types do not look ahead. */
static const u8 probe_type_skip[11]     = {0xFF,0,0xFF,0xFF,0xFF,0xFF,0,0,0xFF,0,0};                                    /* @b1:547B */
static const u8 wall_react_type_tbl[11] = {0xFF,0,0,0,0,0,0,0,0xFF,0,0};                                                /* @b1:54F4 never jump down */

/* After obj_move_collide: floor below -> accept the step; edge -> leap down if the target is lower, else back and turn round. */
static void enemy_wall_react(obj *e)                            /* @b1:5486 */
{
    if ((col_floor & 0xF0) || (col_floor2 & 0xF0)) { obj_move_commit(e); return; }
    bool heavy = e->weapon == 3 || e->weapon == 5 || e->weapon == 6;
    if (!heavy && !wall_react_type_tbl[type_index(e->type)] && target_obj->z < e->z && !(target_obj->cond & 0x40)) {
        e->state = ST_LEAP;
        F(e, 0x4E) = 1;                                         /* @b1:54CA kind of leap: down from a ledge */
        obj_move_commit(e);
        return;
    }
    if ((e->ai_mode & 0x0F) != 0x0E) {                          /* @b1:54D6 detour, the other way */
        e->ai_mode = 0x0E;
        e->dir += 0x80;
    }
    obj_move_undo(e);
}

/* ==== entrance of the last boss, state $19 ==== */
static void place(obj *e, u16 x, u16 y, u16 z) { e->x = x; e->y = y; e->z = z; }

/* Two poses in turn until the three guards are down. */
static void intro_wait(obj *e)                                  /* @b1:5525 */
{
    static const u8 intro_wait_poses[2] = {0x1D, 0x1E}, intro_wait_times[8] = {0x20,0x18,0x10,8,0x10,0x18,0x20,8};
    if (step_begins()) { e->step = 0; e->timer = 0x10; }
    if (--e->timer == 0) {
        if (++e->step >= 2) e->step = 0;
        e->pose = intro_wait_poses[e->step] | e->facing;
        e->timer = intro_wait_times[far_random() & 7];
    }
    if (final_spawn_n >= 3) intro_step = 1;                     /* @b1:5564 */
}

static void intro_get_up(obj *e)                                /* @b1:557B */
{
    if (step_begins()) { e->step = 0; e->pose = 0x19; e->timer = 8; intro_prop->on = 0; }
    if (--e->timer) return;
    if (++e->step >= 2) { intro_step = 2; return; }
    e->pose = 0x1A;
    e->timer = 8;
}

static void intro_walk_right(obj *e)                            /* @b1:55B6 */
{
    if (step_begins()) {
        e->step = 0; F(e, 0x37) = 0; e->facing = 0; e->pose = 0; e->timer = 1;
        e->dir = DIR_RIGHT; e->speed = 0x10;
        intro_prop->on = 0;
    }
    far_object_move(e);
    if (e->x >= 0x1BC0) intro_step = 3;
    far_walk_animate(e);
}

static void intro_hide(obj *e, u16 x, u16 y)
{
    place(e, x, y, 0x100);
    e->dir = DIR_LEFT; e->pose = 0x7F; e->timer = 0x30;         /* pose $7F is not drawn */
    F(e, 0x37) = 0; e->speed = 0;
}

static void intro_hidden_1(obj *e)                              /* @b1:55F7 */
{
    if (step_begins()) { intro_hide(e, 0x1B4E, 0xB0); intro_prop->on = 0; }
    if (--e->timer == 0) intro_step = 4;
}

static void intro_walk_left(obj *e)                             /* @b1:5635 direction from the step before */
{
    static const u8 intro_walk_poses[2] = {0x5A, 0x5B};
    if (step_begins()) { e->speed = 0x10; e->timer = 0x10; }
    if (--e->timer == 0) {
        if (++e->step >= 2) e->step = 0;
        e->pose = intro_walk_poses[e->step];
        e->timer = 0x10;
    }
    far_object_move(e);
    if (e->x < 0x1AFE) intro_step = 5;
}

static void intro_hidden_2(obj *e)                              /* @b1:567B */
{
    if (step_begins()) intro_hide(e, 0x1AD4, 0xA5);
    if (--e->timer == 0) { intro_step = 6; gate_flags = 0x80; } /* @b1:56B2 please open the gate */
}

static void intro_finish(obj *e)                                /* @b1:56B8 */
{
    if (!(gate_flags & 1)) return;                              /* not open yet */
    if (step_begins()) { e->speed = 8; e->timer = 1; e->step = 0; e->facing = 0; F(e, 0x37) = 0; }
    far_walk_animate(e);
    far_object_move(e);
    e->pose = 7;
    gate_flags |= 0x80;                                         /* and close it */
    e->state = ST_WALK;
    intro_step = 0;
}

static void state19_boss_entry(obj *e)                          /* @b1:54FF */
{
    static void (*const intro_step_tbl[7])(obj *) = {intro_wait, intro_get_up, intro_walk_right, intro_hidden_1, intro_walk_left, intro_hidden_2, intro_finish};
    if (!(e->state & 0x80)) { far_state_begin(e); intro_step = 0; }
    intro_step_tbl[intro_step & 0x0F](e);
}

/* ==== distances and ranks ==== */
static u16 lying_shift(const obj *o) { return o->facing & 0x80 ? -16 : 16; }

/* |dx|, |dy| (at most 255) and side of player p for enemy e. Somebody lying is measured 16 pixels further on, where the body is. */
static void enemy_measure_player(obj *e, obj *p)                /* @b1:5755 */
{
    u16 px = p->x, ex = e->x;
    if ((p->state & 0x7F) == ST_LYING) p->x += lying_shift(p);
    if ((e->state & 0x0F) == ST_LYING) e->x += lying_shift(e);  /* @b1:5779 mask too short: takes state $15 as well */
    typeof(far_object_delta_xy(e, p)) d = far_object_delta_xy(e, p);
    u8 dx = d.dx > 0xFF ? 0xFF : d.dx, dy = d.dy > 0xFF ? 0xFF : d.dy;
    if (p == &player1) {
        e->f13 = (e->f13 & 0xFC) | d.sides;           e->dist1[0] = dx; e->dist1[1] = dy;
    } else {
        e->hitflags = (e->hitflags & 0xFC) | d.sides; e->dist2[0] = dx; e->dist2[1] = dy;
    }
    p->x = px; e->x = ex;
}

static void measure_none(obj *e) { }                                                                            /* @b1:572C */
static void measure_p1(obj *e)   { enemy_measure_player(e, &player1); far_rank_add_p1(e); }                     /* @b1:572D */
static void measure_p2(obj *e)   { enemy_measure_player(e, &player2); far_rank_add_p2(e); }                     /* @b1:5738 */
static void measure_both(obj *e)                                                                                /* @b1:5743 */
{
    enemy_measure_player(e, &player1);
    enemy_measure_player(e, &player2);
    far_rank_add_nearer(e);                                     /* only into the lists of the nearer player */
}

/* Every second pass. */
static void enemies_measure(void)                               /* @b1:56F5 */
{
    static void (*const measure_mask_tbl[4])(obj *) = {measure_none, measure_p1, measure_p2, measure_both};
    near_n[0] = far_n[0] = near_n[1] = far_n[1] = 0;
    for (enemy_index = 0; enemy_index < 9; enemy_index++) {
        obj *e = enemy_at(enemy_index);
        if ((e->on & 0xC0) == 0xC0) measure_mask_tbl[player_mask & 3](e);
    }
}

/* b5:7011, b5:708A, b5:7103: the enemy of the entry goes for that player (hitflags b6) and gets rank *next in +$39; *next goes on by 1, except for
 * the boss (always 0), an enemy on another level ($80), one that circles (AI mode 6) or lies. Ranks 0-2 are noted in +$54 of the player, rank 0 also in +$3C. */
extern void rank_assign(int player, u8 *next, u8 enemy);

static void rank_one_player(int p)
{
    u8 next = 0;
    if (near_n[p]) F(p ? &player2 : &player1, 0x3F) = near_n[p];        /* never read */
    for (u8 i = 0; i < near_n[p]; i++) rank_assign(p, &next, near_list[p][i].enemy);
    for (u8 i = 0; i < far_n[p];  i++) rank_assign(p, &next, far_list[p][i].enemy);
}
static void rank_none(void) { }                                 /* @b1:5822 */
static void rank_p1(void)   { rank_one_player(0); }             /* @b1:5823 */
static void rank_p2(void)   { rank_one_player(1); }             /* @b1:584F */

/* a[0], b[0], a[1], b[1], ...; the rest of the longer list follows in one piece */
static u8 merge(pair *out, const pair *a, u8 an, const pair *b, u8 bn)
{
    u8 n = 0;
    while (an || bn) {
        if (an) { out[n++] = *a++; an--; }
        if (bn) { out[n++] = *b++; bn--; }
    }
    return n;
}

/* Two players: each entry of the merged lists goes to the other player than the one before, so both get the same number of enemies.
 * With lists of different length an enemy may get the player who is further away. */
static void rank_both(void)                                     /* @b1:587B */
{
    if (!(player1.on & 0x80)) { rank_p2(); return; }
    if (!(player2.on & 0x80)) { rank_p1(); return; }
    u8 near_total = 0, far_total, next[2], turn = 0;
    if (near_n[0] || near_n[1]) {
        turn = near_n[0] == 0;                                  /* @b1:5899 player 2 first */
        near_total = merge(near_merged, near_list[turn], near_n[turn], near_list[!turn], near_n[!turn]);
    }
    /* @b1:58DB always player 1 first, although the turn after the near list may be player 2's: then all far enemies are exchanged (bug) */
    far_total = merge(far_merged, far_list[0], far_n[0], far_list[1], far_n[1]);
    next[0] = next[1] = 0;
    for (u8 i = 0; i < near_total; i++, turn ^= 1) rank_assign(turn, &next[turn], near_merged[i].enemy);
    for (u8 i = 0; i < far_total;  i++, turn ^= 1) rank_assign(turn, &next[turn], far_merged[i].enemy);
}

/* Every 32 passes, after the lists have been sorted. */
static void enemies_rank(void)                                  /* @b1:57F6 */
{
    static void (*const rank_mask_tbl[4])(void) = {rank_none, rank_p1, rank_p2, rank_both};
    F(&player1, 0x3F) = F(&player2, 0x3F) = F(&player1, 0x3E) = F(&player2, 0x3E) = 0;
    W(&player1, 0x3C) = W(&player2, 0x3C) = 0;                  /* no nearest enemy */
    rank_mask_tbl[player_mask & 3]();
}

static obj *enemy_record_ptr(u8 index)                          /* @b1:5941 result in ptr_0e */
{
    return enemy_at(index);
}

/* ==== decisions of the AI modes ==== */
/* The target looks towards this enemy. */
static bool target_faces_enemy(void)                            /* @b1:5B90 */
{
    static const u8 facing_to_enemy_tbl[2] = {LEFT, 0};         /* he is right / left of the enemy */
    return target_obj->facing == facing_to_enemy_tbl[target_side & 1];
}

/* X and the enemy of that rank (same target) are on the same side of the target. */
static bool rank_n_same_side(const obj *e, u8 rank)             /* @b1:5BB9 */
{
    bool p2 = e->hitflags & 0x40;
    const obj *r = enemy_record_ptr(F(p2 ? &player2 : &player1, 0x54 + rank));
    return !(((p2 ? e->hitflags : e->f13) ^ (p2 ? r->hitflags : r->f13)) & 1);
}
static bool rank0_same_side(const obj *e) { return rank_n_same_side(e, 0); }    /* @b1:5BB6 */
static bool rank1_same_side(const obj *e) { return rank_n_same_side(e, 1); }    /* @b1:5BF1 */
static bool rank2_same_side(const obj *e) { return rank_n_same_side(e, 2); }    /* @b1:5BF7 */

static void enemy_load_target(const obj *e)                     /* @b1:5BFD */
{
    bool p2 = e->hitflags & 0x40;
    target_obj  = p2 ? &player2 : &player1;
    target_dx   = p2 ? e->dist2[0] : e->dist1[0];
    target_dy   = p2 ? e->dist2[1] : e->dist1[1];
    target_side = p2 ? e->hitflags : e->f13;                    /* only b1-b0 count */
}

static bool holds_somebody(u8 s) { return s == ST_HOLD_BEHIND || s == ST_HOLD || s == ST_HOLD_ATTACK; }

/* Mode 0. True: mode changed. */
static bool ai_check_player_hold(obj *e)                        /* @b1:5951 */
{
    u8 s = target_obj->state & 0x7F, mode;
    if (s == ST_HELD_BEHIND)        { if (target_faces_enemy())  return false; mode = 6; }      /* his front is open: get there */
    else if (holds_somebody(s))     { if (!target_faces_enemy()) return false; mode = 6; }      /* his back is open */
    else if (s == ST_HELD_FRONT)    mode = 6;
    else if (s == ST_LYING && target_dx < 0x2C) mode = 0x0B;    /* back off */
    else return false;
    e->ai_mode = mode;
    return true;
}

/* Mode 6 (circle round). True: mode ends, 0 = attack, 1 = get behind, 2 = get in front. */
static bool ai_hold_followup(obj *e)                            /* @b1:599A */
{
    u8 s = state_of(target_obj), mode = 0;
    if (s == ST_HELD_BEHIND) {
        if (!target_faces_enemy()) { if (!rank2_same_side(e)) return false; mode = 2; }
    } else if (holds_somebody(s)) {
        if (target_faces_enemy())  { if (!rank2_same_side(e)) return false; mode = 1; }
    } else if (target_dy >= 4 || target_dx >= 0x24) return false;
    e->ai_mode = mode;
    return true;
}

/* Mode 7. Meant: the third enemy joins in while the target holds the first one and the second stands on the other side.
 * rank has b7 set whenever a state routine runs ($BAC8), so the first test always fails (bug). */
static bool ai_rank2_attack(obj *e)                             /* @b1:59EB */
{
    if (e->rank != 2) return false;                             /* @b1:59F0 should be (rank & $7F) */
    if (state_of(enemy_record_ptr(F(target_obj, 0x54))) != ST_HELD_FRONT) return false;
    if (rank1_same_side(e)) return false;
    bool must_look_here = state_of(target_obj) == ST_HELD_BEHIND;
    if (target_faces_enemy() != must_look_here) return false;
    e->ai_mode = 0;
    return true;
}

static const u8 evade_chance_tbl[11] = {2,3,3,3,3,3,3,3,3,3,3};                                                 /* @b1:5ACC */
/* By attack number of the target, in pixels. $FF: attacks out of a hold ($14, $15) and two that do not exist. */
static const u8 attack_reach_tbl[24][2] = {                                                                     /* @b1:5AD7 */
    {0x24,0x2C},{0x24,0x2C},{0x24,0x2E},{0x24,0x2C},{0x24,0x2C},{0x24,0x2C},{0x24,0x2E},{0x24,0x2C},
    {0x24,0x2E},{0x24,0x2C},{0x24,0x2C},{0x24,0x2C},{0x24,0x2C},{0x24,0x2C},{0x24,0x2E},{0x24,0x2E},
    {0x24,0x2C},{0x24,0x2C},{0x24,0x2C},{0x24,0x2C},{0xFF,0xFF},{0xFF,0xFF},{0xFF,0xFF},{0xFF,0xFF}};

/* Step back from a target that attacks. True: the caller moves away now. ai_mode b5 = retreat in progress. */
static bool ai_evade_attack(obj *e)                             /* @b1:5A36 */
{
    if (!(e->ai_mode & 0x20)) {
        if (state_of(target_obj) != ST_ATTACK) return false;
        if (frame_count & 0x0E) return false;                   /* 2 of 16 passes */
        if (!target_faces_enemy()) return false;                /* the code asks the same for attack 9 and for all others, @b1:5A5B */
        far_chance_roll(7, evade_chance_tbl[type_index(e->type)]);
        /* @b1:5A84 meant: if the result is 0, return false. The branch tests the flags of a bank register write, never 0: always goes on (bug) */
    }
    const u8 *reach = attack_reach_tbl[target_obj->attack & 0x7F];
    if (!(reach[0] & 0x80)) {
        if (target_dx <= reach[0] || target_dx <= reach[1]) {
            e->ai_mode |= 0x20;
            return target_dy < 0x0C;
        }
        e->ai_mode = 4;                                         /* @b1:5AA6 out of reach: wait */
    }
    e->ai_mode &= ~0x20;
    return false;
}

static const u8 state4_level_tbl[11] = {2,2,2,2,2,2,5,2,4,5,2};                                                 /* @b1:5B85 */

/* Duck (state 4) under attack 1 or the jump kick (2) of a target close by. True: state changed. */
static bool ai_try_state4(obj *e)                               /* @b1:5B07 */
{
    if (e->weapon >= 3 && e->weapon != 4 && e->weapon != 6) return false;
    if (frame_count & 6) return false;                          /* 2 of 8 passes */
    s16 above = target_obj->z - e->z;
    if (above < 0 || above >= 0x50 || target_dy >= 4 || target_dx >= 0x24) return false;
    if (state_of(target_obj) != ST_ATTACK) return false;
    u8 attack = target_obj->attack & 0x7F;
    if (attack != 1 && attack != 2) return false;
    /* @b1:5B5B the last boss (kind b7) gets index -2 and reads the $FE of an instruction as level (bug): with difficulty 0 or 1 he never ducks,
     * with 2 or 3 the sum wraps to 0 or 1 and he nearly always does */
    u8 level = e->kind & 0x80 ? 0xFE : state4_level_tbl[type_index(e->type)];
    if (far_chance_roll(7, level)) return false;                /* the higher the level, the rarer */
    e->state = ST_GET_UP;
    return true;
}

/* ==== items ==== */
static obj *drop_held_item(obj *o)                              /* @b1:5C32 */
{
    obj *it = at(o->item);
    o->item = 0; o->weapon = 0;
    it->holder = 0; it->hold = 0;
    it->state = 2; it->facing = o->facing;
    it->attack = o->type;                                       /* who dropped it */
    if (o->type >= 2) {                                         /* enemies: one free knife (6) and one free dynamite (5), a second one disappears */
        u8 kind = it->kind & 0x1F;
        u8 *n = kind == 5 ? &item5_free_n : kind == 6 ? &item6_free_n : NULL;
        if (n && ++*n >= 2) { --*n; it->on = 0; }
    }
    return it;
}

/* The item this enemy walks to is taken or lies on another level: forget it. */
static void target_item_check(obj *e)                           /* @b1:5DFC */
{
    obj *it = at(e->item);
    if (!(it->hold & 0x80) && it->z == e->z) return;
    e->item = 0; e->weapon = 0; e->ai_mode = 0;
}

/* ==== floor ==== */
static void b1_sound_play(u8 code)                              /* @b1:6477 */
{
    if (in_game || (IO_DSW1 & 4)) IO_SOUNDLATCH = code;         /* DIP switch: sound in attract mode */
}

/* What is below the feet: map test from the position to 2 pixels lower. */
static void floor_probe(obj *o)                                 /* @b1:5E19 */
{
    col_old_x.old_x = col_old_x.new_x = o->x;
    col_old_x.old_y = col_old_x.new_y = o->y;
    col_old_x.old_z = o->z; col_old_x.new_z = o->z - 2;
    col_old_x.facing = o->facing;
    far_load_hitbox(o);
    far_col_map_check();
    if (col_surface == 9 && col_out_y >= 0x125) col_out_y = 0x125;
}

/* Mission 1, conveyor belts: 1 pixel to the right per call, and the noise of the belt. */
static void floor_conveyor(obj *o)                              /* @b1:5C88 */
{
    if (mission != 1 || scroll_mode != 3) return;
    bool on_belt = (col_floor2 & 0xF0) && col_surface == 9;
    if (on_belt) {
        if (o->y >= 0x125) o->y = 0x125;
        o->x++;
    }
    if ((lift_door_ctl & 0x20) || (gate_flags & 4) || (stage_flags & 0x80)) return;     /* door moves, lift event over, last enemy gone */
    if (on_belt) b1_sound_play(0x0F);
    else if (!sign_active) IO_SOUNDLATCH = 0xFE;                /* @b1:5CE8 stops the effect channel, for every object off the belt in every update (bug) */
}

/* Knocked down, and the first probe point has solid floor. */
static bool floor_effect_blocked(const obj *o)                  /* @b1:5D74 */
{
    return state_of(o) == ST_KNOCKED && (col_floor & 0x80);
}

/* A lying body: put x to its first probe point, that is what hangs over the hole. */
static void fall_adjust_x(obj *o)                               /* @b1:5D8A */
{
    static const u8  fall_poses[7]     = {0x0A,0x0B,0x0C,0x0D,0x35,0x0E,0xFF};
    static const s16 fall_shift_tbl[6] = {-28,-28,16,16,16,16};         /* first offsets of probe_records $914A-$9162 */
    extern u8 tmp1;
    u8 pose = o->pose & 0x7F;
    for (int i = 0; fall_poses[i] != 0xFF; i++) {
        if (fall_poses[i] != pose) continue;
        if (o->pose & 0x80) o->x -= fall_shift_tbl[i];
        else o->x += pose << 8 | tmp1;                          /* @b1:5DB6 the shift was not stored: $0A00 or more to the right (bug, meant: += shift) */
        return;
    }
}

static bool floor_pit_common(obj *o)                            /* @b1:5D02 */
{
    col_surface = 0;
    if (floor_effect_blocked(o)) return false;
    u8 s = state_of(o);
    if (mission == 2 && o->type >= 2 && s == ST_WALK) {         /* @b1:5D1F a walking enemy steps back from the hole */
        o->ai_mode = 0; o->dir = DIR_UP;
        obj_move_undo(o);
        return false;
    }
    if (s == ST_FALL_OUT) return true;
    if (holds_somebody(s) || s == ST_HELD_BEHIND || s == ST_HELD_FRONT) {
        obj *partner = at(o->partner);
        o->hold &= 0xF9; partner->hold &= 0xF9;                 /* not drawn as a pair any more */
        partner->state = ST_FALL_OUT;
        fall_adjust_x(o);                                       /* @b1:5D63 meant for the partner; o is shifted twice (bug) */
    }
    o->state = ST_FALL_OUT;
    fall_adjust_x(o);
    return true;
}

static bool floor_pit_4(obj *o)                                 /* @b1:5CEE holes of missions 1 and 2 */
{
    if (col_surface != 4) return false;
    if (F(o, 0x4B) == 4 || F(o, 0x4B) == 6) return false;       /* enemies of entrances 4 and 6 leap in over the hole (players: score digits, never 4 or 6) */
    return floor_pit_common(o);
}

static bool floor_pit_6(obj *o)                                 /* @b1:5DD0 front edge in mission 3 */
{
    return col_surface == 6 && floor_pit_common(o);
}

static bool floor_hazard_5(obj *o)                              /* @b1:5DDA water of mission 2 */
{
    if (col_surface != 5) return false;
    col_surface = 0;
    if (floor_effect_blocked(o) || state_of(o) == ST_SINK) return false;
    o->state = ST_SINK;
    return true;
}

/* ==== exit walk, update gate, bounce ==== */
/* Towards the target of the exit walk; the caller has read the walk set, target points to: axis (0 = x), coordinate (word). */
static void autowalk_direction(obj *p, const u8 *target)        /* @b1:5E55 */
{
    u16 goal = W(target, 1);
    p->facing = 0;
    if (target[0] == 0) {
        p->dir = goal >= p->x ? DIR_RIGHT : DIR_LEFT;
        if (goal < p->x) p->facing = LEFT;
    } else p->dir = goal < p->y ? DIR_DOWN : DIR_UP;
    if (mission == 3 && area_no == 0) player1.dir = 0x90;       /* @b1:5E8B never the case; always player 1 */
}

/* Every enemy in every second pass. */
static bool enemy_frame_check(obj *e)                           /* @b1:5E91 */
{
    if (!((frame_count ^ enemy_index) & 1)) return false;
    if ((e->on & 0xC0) == 0xC0) {
        if ((player1.on | player2.on) & 0xC0) return true;
        if (!(clock_flags & 0x80)) return true;
        u8 s = state_of(e);                                     /* time over and nobody in play: idle ones stand still */
        if (s != ST_WALK && (s < 0x19 || s >= 0x1B)) return true;
    }
    if (!(e->on & 0x80) || mission != 3 || area_no == 0) return false;
    e->on |= 0xC0;                                              /* @b1:5ED3 last area: in play at once */
    return true;
}

/* State 1 in the air, after a step. */
static void knockback_bounce(obj *o)                            /* @b1:5EDE */
{
    static const u16 bounce_z_speed[10] = {0x400,0x200,0x400,0x400,0x400,0x400,0x400,0x400,0x400,0x400};        /* by kind of fall */
    obj_move_commit(o);
    u8 sides = col_blocked & 0x0F;
    if (sides) {
        u8 behind = o->vx < 0 ? 1 : 4, ahead = o->vx < 0 ? 4 : 1;
        if (sides & behind) ;                                   /* does not matter */
        else if (sides & ahead) o->vx = -o->vx;
        else o->vx = o->vx < 0 ? -1 : 0;                        /* blocked in depth only: straight down */
    }
    if (col_floor & 0xF0) {
        if (col_floor & 0x80) { o->state = ST_LYING; return; }
    } else {
        if (!(col_floor2 & 0xF0)) return;                       /* flies on */
        if (col_surface < 0x0A || col_surface >= 0x0D) { o->state = ST_LYING; return; }
    }
    u16 left = cam_x + 0x31;                                    /* @b1:5F34 stairs, crate or edge: once more into the air */
    if (left >= o->x || (u16)(left + 0x8E) < o->x) { o->state = ST_LYING; return; }
    o->cond |= 0x40;
    motion_mode(o, 2);
    o->vz = bounce_z_speed[o->react];
    bool to_left = o->vx < 0;
    o->vx = 0x200;
    if (to_left) far_speed_x_negate(o);
}

/* Types 4-7 with empty hands, just up from the floor: hit or grab. True: state 7. */
static bool enemy_unarmed_attack(obj *e)                        /* @b1:5F90 */
{
    static const u8 unarmed_attack_tbl[4][8] = {{0,0,0,0,1,1,1,1},{0,0,0,1,1,1,1,1},{0,0,1,1,1,1,1,1},{0,0,1,1,1,1,1,1}};      /* 1 = grab */
    if (e->weapon) return false;
    s16 above = target_obj->z - e->z;
    if (above < 0 || above >= 0x10 || e->type < 4 || e->type >= 8 || target_dy >= 5 || target_dx >= 0x24) return false;
    e->attack = unarmed_attack_tbl[e->type - 4][far_random() & 7];
    e->state = ST_ATTACK;
    e->f1d = 0;
    if (e->attack == 1) {
        if (state_of(target_obj) == ST_HELD_FRONT) e->attack = 0;       /* somebody else was faster */
        else {
            target_obj->state = ST_HELD_FRONT;
            e->partner = adr(target_obj);
            target_obj->partner = adr(e);
        }
    }
    return true;
}

/* ==== leaving the picture ==== */
static void enemy_send_back(obj *e, u8 side)                    /* @b1:60CF */
{
    static const u8 return_direction_tbl[2] = {DIR_RIGHT, DIR_LEFT};    /* left of the picture, right of it */
    if ((e->cond & 0x40) || (e->on & 0x0F) != 1) return;
    e->dir = return_direction_tbl[side];
    e->ai_mode = 0;
    if (e->speed == 0) e->speed = 0x0E;
}

static void enemy_remove_offscreen(obj *e, u8 side)             /* @b1:606E */
{
    if (mission == 3 && area_no) { enemy_send_back(e, side); return; }
    e->on = 0; e->f13 = 0; e->cond = 0;
    enemy_count--;
    if (F(e, 0x45)) enemy_flag45_n--;
    if (e->kind & 0x80) stage_flags |= 0x80;
    if (!e->weapon) return;
    obj *it = at(e->item);
    it->on = 0; e->weapon = 0; it->hold = 0; it->holder = 0; e->item = 0;
    if (it->kind >= 7 || item_count_offsets[it->kind] == 0xFF) return;
    u8 *n = item_count_ptrs[item_count_offsets[it->kind] / 2];
    if (*n) --*n;
}

/* Before each step, as long as the last enemy of the mission lives. */
static void enemy_offscreen(obj *e)                             /* @b1:6033 */
{
    u8 side = 0;
    if (e->x >> 8 != 0xFF) {
        if (cam_x < e->x) {
            side = 1;
            if ((u16)(cam_x + 0x100) >= e->x) return;           /* inside */
        }
        s16 d = cam_x + (side ? 0x100 : 0) - e->x;
        if ((u16)(d < 0 ? -d : d) >= 0x40) { enemy_remove_offscreen(e, side); return; }
    }
    enemy_send_back(e, side);
}

/* Mission 3. cam_x reaches $1906 only in the last area, where the routine above does not remove: sent back instead, by an uninitialised side byte (bug). */
static void enemy_drop_behind(obj *e)                           /* @b1:61BA */
{
    u8 side_not_set;                                            /* stack byte, whatever was there */
    if (cam_x >= 0x1906 && e->x < 0x1906) enemy_remove_offscreen(e, side_not_set = 0);
}

/* A held enemy (type 3) breaks free: 2, 6, 12, 15 of 16 for energy $0x-$3x, never at $4x. */
static bool energy_random_check(const obj *e)                   /* @b1:60FB */
{
    static const u8 yes_from[5] = {14, 10, 4, 1, 16};           /* energy_chance_tbl, 5 rows of 16: $20 = yes from this column on */
    u8 column = far_random() & 0x0F;
    return column >= yes_from[e->energy >> 4];
}

/* No caller. */
static bool enemy_range_attack(obj *e)                          /* @b1:6169 */
{
    static const u8 range_attack_state_tbl[25] = {[5] = 0xFF, [0x0F] = 0xFF, [0x13] = 0xFF, [0x14] = 0xFF, [0x15] = 0xFF, [0x18] = 0xFF};
    if (target_dy >= 4 || target_dx < 4 || target_dx >= 0x34) return false;
    if (range_attack_state_tbl[state_of(target_obj)] || e->timer == 0) return false;
    e->state = ST_ATTACK;
    return true;
}

/* ==== mission start ==== */
static void player_place_start(obj *p)                          /* @b1:61D5 */
{
    static const u16 start_pos_tbl[2][3] = {{0x28, 0x141, 0x100}, {0x155E, 0x50, 0x100}};       /* garage; base of mission 3 */
    if (mission != 0 && !(p->on & 0x80)) return;                /* out of the game */
    p->on = 0xC1; p->type = cur_player;
    p->energy = 0x40;
    p->state = 0; F(p, 0x37) = 0; p->speed = 0; p->facing = 0;
    p->f13 = p->hitflags = p->cond = p->hold = 0;
    p->pose = 7;
    const u16 *s = start_pos_tbl[(mission & 2) / 2];
    place(p, s[0] + (mission == 0 && cur_player ? 0x30 : 0), s[1], s[2]);
    intro_ready = 0;
}

static void intro_door_make_panels(void)                        /* @b1:6246 garage door of mission 0, top panel first */
{
    for (int n = 5; n > 0; n--) {
        obj *d = item_at(5 - n);
        d->on = 0x80; d->type = 0x14; d->pose = 1; d->state = 0;
        place(d, 0x3E, 0x140, 0xF0 + 0x10 * n);
    }
    intro_door_hold = 0x10;                                     /* shut until $B6F9 */
}

static void intro_door_piece_anim(obj *d)                       /* @b1:62C8 */
{
    static const u8 intro_door_poses[4] = {2, 3, 4, 5};
    if (!(d->state & 0x80)) {
        far_state_begin(d);
        d->pose = intro_door_poses[0]; d->timer = 4;
        if (intro_door_n == 0) b1_sound_play(0x95);
        else if (intro_door_n == 3) b1_sound_play(0x94);
    }
    if (--d->timer) return;
    if (++d->step >= 4) { d->on = 0; intro_door_n++; return; }
    d->pose = intro_door_poses[d->step];
    d->timer = 4;
}

static void intro_door_open_step(void)                          /* @b1:6281 lowest panel first, one after the other */
{
    if (intro_door_n >= 5) return;
    for (int i = 0; i < 5; i++) {
        obj *d = item_at(i);
        if (!(d->on & 0x80)) continue;
        if (!intro_door_hold && intro_door_n == 4 - i) intro_door_piece_anim(d);
        draw_list_add(d);
    }
}

/* ==== double tap ==== */
/* Same horizontal direction twice, the second time within 1-7 passes after letting go: attack $0B.
 * kind = passes since the stick went back to the middle, +$47 = last direction held. Directions: 3 right, 7 left. */
static bool player_double_tap(obj *p)                           /* @b1:630D */
{
    static const u8 double_tap_item_tbl[8] = {1, 1, 1, 0, 1, 0, 0, 1};  /* not with the heavy items (value $FF = allowed) */
    if (p->weapon < 7 && !double_tap_item_tbl[p->weapon]) return false;
    if (p->stick == 0) { if (!(p->kind & 0x80)) p->kind++; return false; }
    bool same = p->stick == F(p, 0x47);
    F(p, 0x47) = p->stick;
    if (same && (p->stick == 3 || p->stick == 7)) {
        if (p->kind == 0) return false;                         /* still the first tap */
        if (p->kind < 8) {
            p->facing = p->stick == 3 ? 0 : LEFT;
            p->state = ST_ATTACK; p->attack = 0x0B; p->f1d = 0; p->kind = 0;
            return true;
        }
    }
    p->kind = 0;
    return false;
}

/* ==== last fight: three guards ==== */
static void final_spawn(void)                                   /* @b1:6376 */
{
    if (final_spawn_n >= 3 || mission != 3 || area_no != 1 || enemy_count >= 4) return;
    for (u8 n = 0; n < 9; n++) {
        obj *e = enemy_at(n);
        if (e->on & 0x80) continue;
        e->on = 0xC1; e->state = ST_GUARD_WALK; e->type = 3;
        place(e, 0x1BB0, 0x88, 0x160);                          /* $60 above the floor, at the right */
        e->facing = LEFT; e->energy = 0x40; e->item = 0;
        e->f13 = e->hitflags = e->cond = e->hold = 0;
        final_spawn_n++; enemy_count++;
        return;
    }
}

static void state1a_walk_to_edge(obj *e)                        /* @b1:63DD */
{
    if (first_call(e)) { motion_mode(e, 1); e->speed = 0x10; e->dir = DIR_LEFT; e->timer = e->step = 0; }
    far_object_move(e);
    far_walk_animate(e);
    if (e->x < 0x1B80) e->state = ST_GUARD_JUMP;
}

static void state1b_jump_down(obj *e)                           /* @b1:6411 */
{
    if (first_call(e)) {
        motion_mode(e, 2);
        e->vx = -0x200; e->vz = 0x400; e->gravity = 0x80;       /* 1/256 pixel per step */
        e->timer = e->step = 0;
    }
    far_object_move(e);
    e->pose = 0x97 + e->step;
    if (++e->timer >= 0x10) { e->timer = 0; if (e->step == 0) e->step++; }
    if (e->z >= 0x100) return;
    e->z = 0x100;
    e->state = ST_GET_UP;
    if (e->x > (u16)(cam_x + 0x110)) e->x = cam_x + 0x110;
}

/* ==== depth limits at special places ==== */
static void clamp_y_mission_x0f(obj *o)                         /* @b1:6486 mission 2, upper way */
{
    if (cam_x >= 0x0F00 && cam_x < 0x1000 && cam_y >= 0x016C && o->y < 0x88) o->y = 0x88;
}

static void clamp_y_final(obj *o)                               /* @b1:64AB mission 3, wall of the last area */
{
    if (mission == 3 && area_no == 1 && o->x < 0x1A10 && o->y >= 0x55) o->y = 0x55;
}

static void clamp_bottom_mission1(obj *p)                       /* @b1:64CD */
{
    if (mission != 1 || cam_x < 0x06E0 || cam_y < 0x02B5) return;
    u16 lowest = cam_y + 4;
    if (lowest >= (u16)(p->y + p->z)) p->y = lowest - p->z;
}

/* ==== attract mode ==== */
extern u8 demo_input_p1[0x140][2], demo_input_p2[0x158][2];     /* @b1:7000 @b1:7800 pairs: buttons (as from input_read), extra passes; ROM */
#define DEMO_ENTRY(p) (((p) == &player1 ? demo_input_p1 : demo_input_p2)[(u16)(F(p, 0x33) << 8 | F(p, 0x5D)) & 0x7FFF])

static void demo_input_read(obj *p)                             /* @b1:6501 */
{
    const u8 *d = DEMO_ENTRY(p);
    F(p, 0x5A) = d[0];
    F(p, 0x5C) = d[1];
    F(p, 0x5D)++;                                               /* 8 bits; the demo ends long before 256 pairs are used */
}

static void demo_input_write(obj *p)                            /* @b1:6526 recorder, no effect in ROM, not reached */
{
    u8 *d = DEMO_ENTRY(p);
    d[0] = F(p, 0x5B);
    d[1] = F(p, 0x5C);
}
