/* Main CPU, fixed ROM $9000-$9FFF: object states 2-8, $0A, $0D and the attacks of the players (enemies share many of them).
 * A state routine is called once in two passes of the main loop. +$1B = state, b7 is set by state_begin on the first call.
 * +$19 (timer) counts the calls left in a pose, +$18 (step) the pose. "hits" etc.: see dd.h. Compares are unsigned unless noted.
 * Directions of the stick: 0 none, 1 up, clockwise to 8 up left. Facing: 0 right, $80 left. Buttons in +$43 (held): $10, $20, $40 = 1, 2, 3.
 * Not listed: $9000-$9006 (tail of land_check), $9007-$9021 (unused tables), $92E7 and $9BE9 (left over code). */
#include "dd.h"

enum { BTN1 = 0x10, BTN2 = 0x20, BTN3 = 0x40 };
enum { ST_STAND = 0, ST_KNOCKED = 1, ST_HIT = 2, ST_DAZED = 3, ST_GET_UP = 4, ST_LYING = 5, ST_HOLD = 6, ST_ATTACK = 7, ST_HOLD_ATTACK = 8,
       ST_HOLD_BEHIND = 9, ST_GRAPPLE = 0x0A, ST_AMBUSH = 0x10 };
enum { INIT = 0x80, INVISIBLE = 0x7F, AIRBORNE = 0x40 };

/* --- other ranges --- */
extern void state_begin(obj *x);                    /* $A504: timer = step = 0, b7 of the state; enemies: hit flag off, attack count + 1 */
extern void hold_separate_pair(obj *x);             /* $A2C3: 16 pixels backwards for X and the partner, not for one in state $0C */
extern bool obj_hit_stays_up(obj *x);               /* $A531: on the ground, |vx| < 4.0 and fewer than 5 hits */
extern void obj_state_knocked(obj *x);              /* $A6CF */
extern void obj_damage_partner(obj *x, u8 points);  /* $A524 */
extern void held_was_hit(obj *x);                   /* $A1EF */
extern void held_enemy_decide(obj *x);              /* $A047, second half of grapple_control */
extern void held_break_free(obj *x), held_kick(obj *x), held_release(obj *x);
extern void obj_attack_item_7(obj *x);              /* $AE1D: swing item kind $0E */
extern void attack_item_7_first_pose(obj *x);       /* $AE32: its first call behind state_begin */
extern void move_with_map(obj *x);
extern void land_check(obj *x);                     /* $8FCB: state 0 when the ground was hit */
extern void far_ballistic_start_fed1(obj *x, u8 entry);
extern void far_score_add_faf8(obj *player, u8 entry);
extern void far_face_partner(obj *x);
extern void far_enemy_face_target_fc14(obj *x);     /* b5:6BE1 */
extern bool v_enemy_unarmed_attack(obj *x);         /* b1:5F90, true = state 7 was set */
extern void v_player_finish_stunned(obj *x);        /* b5:56A5 */
extern obj *v_drop_held_item(obj *x);               /* b1:5C32 */
extern obj *obj_ptr(u16 address);                   /* record at a 6809 address */
extern u16 obj_addr(const obj *o);
extern u8 col_probes[12];                           /* $0B3E */
extern u8 target_side, enemy_flag45_n, item5_free_n, item6_free_n;
extern obj *target_obj;
extern const u8 *const probe_ptr_tbl[128];          /* @903E pose -> 4 points of signed x, y, z */
extern const u8 weapon_plain_pose_tbl[8];           /* $8BF0: 0 for the heavy items, weapon codes 3, 5, 6 */
extern const u8 held_grabbed_pose_tbl[5][2], held_kick_pose_tbl[5][3];
extern const u8 held_break_free_pose_tbl[5][3];

/* --- helpers for repeated instruction sequences --- */
static bool is_player(const obj *x) { return x->type < 2; }
static bool running(const obj *x) { return x->state & INIT; }
static void show(obj *x, u8 pose) { x->pose = pose | x->facing; }
static u8 type_index(u8 type) { return type >= 0x22 ? type - 0x17 : type; }     /* types $22 and $23 follow type $0A */
static void clear_hold(obj *x) { x->hold &= 0xF9; }
static void mode_walk(obj *x) { x->on = (x->on & 0xF0) | 1; }
static bool stick_idle_or_boss(const obj *x) { return x->kind & 0x80; }         /* enemy: boss; player: stick free for 128 calls */

/* Attacks that only show poses: true when the last one is over (the state is then 0). */
typedef struct { u8 pose, calls; } frame;
static bool play(obj *x, const frame *seq, u8 n)
{
    if (!running(x)) { state_begin(x); show(x, seq[0].pose); x->timer = seq[0].calls; }
    if (--x->timer) return false;
    if (++x->step >= n) { x->state = ST_STAND; return true; }
    show(x, seq[x->step].pose); x->timer = seq[x->step].calls;
    return false;
}

static void load_hitbox(obj *x)                     /* @9022 */
{
    const u8 *p = probe_ptr_tbl[x->pose & 0x7F];
    for (int i = 0; i < 12; i++) col_probes[i] = p[i];
}

static obj *item_release(obj *x) { return v_drop_held_item(x); }     /* @993F item in state 2, weapon code 0 */
static void drop_weapon(obj *x) { item_release(x)->state = 1; }      /* falls out of the hand */

/* ---------------------------------------------------------------- state 5 */
static const u8 lying_facing_flip[8] = { 0x80, 0, 0x80, 0x80, 0, 0x80, 0, 0 };          /* @925A by reaction */
static const u8 lying_time_tbl[8] = { 0x18, 0x10, 8, 3, 3, 3, 3, 3 };                   /* @9262 by energy / 16 */

static void obj_state_lying(obj *x)                 /* @9186 */
{
    if (!running(x)) {
        state_begin(x);
        x->facing ^= lying_facing_flip[x->react];
        x->cond &= ~AIRBORNE; mode_walk(x); x->speed = 0;
        show(x, 0x0E);
        x->cond &= 0x57;
        u8 t = 0;
        if (is_player(x)) t = stick_idle_or_boss(x) ? 0x10 : 8;     /* @91D1 a branch that would skip the $10 is never taken */
        x->timer = t + lying_time_tbl[(x->energy >> 4) & 7];
        sound(0x82);
        if (x->energy == 0 && !is_player(x)) x->cond |= 2;          /* dead enemy */
    }
    if (!(x->cond & 2)) {
        if (--x->timer == 0) x->state = ST_GET_UP;
        return;
    }
    if (++x->timer < 4) return;                     /* @9211 blink; the timer goes on from the lying time */
    x->timer = 0;
    x->step++;
    if (x->step & 1) x->pose = INVISIBLE; else show(x, 0x0E);
    if (x->step < 16) return;
    x->on = 0; x->f13 = 0;                          /* @9234 free the record */
    if (x->kind & 0x80) stage_flags |= 0x80;        /* the boss is gone */
    x->cond = 0;
    enemy_count--;
    if (x->stick) enemy_flag45_n--;                 /* +$45 of an enemy */
}

/* ---------------------------------------------------------------- states 6 and $0A: pairs */
static u8 hold_pairing(const obj *x)                /* @9F5B x shows both; also returns the partner in Y */
{
    u8 partner = obj_ptr(x->partner)->type;
    if (!is_player(x)) return x->type == 3 ? 3 : 4;
    if (partner < 2) return 0;
    if (partner == 3) return 1;
    return partner == 2 ? 5 : 2;
}

static const u8 hold_poses[6][3] = {                /* @93D4 */
    { 0x66, 0x67, 0x54 }, { 0x77, 0x78, 0x54 }, { 0x68, 0x69, 0x53 }, { 0x79, 0x7A, 0x68 }, { 0x7F, 0x7F, 0x7F }, { 0x5D, 0x5E, 0x53 } };
static const u8 break_free_poses[2][4] = { { 0x58, 0x59, 0x59, 0x59 }, { 0x63, 0x64, 0x64, 0x64 } };  /* @93CC victim type 2, 3 */
static const u8 stick_facing_tbl[9] = { 0xFF, 0xFF, 0xFF, 0, 0xFF, 0xFF, 0xFF, 0x80, 0xFF };          /* @93E6 */

static bool hold_check_break_free(obj *x)           /* @939A */
{
    const obj *v = obj_ptr(x->partner);
    if (v->type != 2 && v->type != 3 && v->type != 6) return false;     /* type 6 cannot be grabbed at all */
    if (v->energy < 8) return false;
    x->cond |= 0x10; x->timer = 0; x->step = 0; x->f1a = 3;
    return true;
}

static void hold_breaks_free(obj *x)                /* the code at @933B */
{
    obj *v = obj_ptr(x->partner);
    const u8 *poses = break_free_poses[(u8)(v->type - 2)];              /* type 6 would read behind the table */
    if (++x->timer >= 3) {
        if (++x->step >= 2) {                       /* @9363 */
            hold_separate_pair(x);                  /* moves the holder only, the victim is in state $0C */
            v->state = x->state = ST_STAND;
            v->pose = x->pose = INVISIBLE;
            clear_hold(x); clear_hold(v);
            return;
        }
        x->timer = 0;
    }
    show(x, poses[x->step]);
}

static void player_state_hold(obj *x)               /* @926A */
{
    if (!running(x)) {
        x->cond &= ~0x10;
        state_begin(x);
        far_face_partner(x);
        obj *v = obj_ptr(x->partner);
        if (v->weapon) drop_weapon(v);              /* @9286 never: nobody who carries something can be grabbed */
    }
    if ((obj_ptr(x->partner)->type & 0x1F) >= 2) x->hold |= 4;
    if (x->cond & 0x10) { hold_breaks_free(x); return; }

    const u8 *poses = hold_poses[hold_pairing(x)];
    if (x->timer >= 8 && x->step < 2) { x->step++; x->timer = 0; }
    x->timer++;
    show(x, poses[x->step]);
    hold_check_break_free(x);

    u8 want = stick_facing_tbl[x->stick];           /* @92E8 */
    if (want != 0xFF && want != x->facing) {        /* stick away from the victim: let go */
        obj *v = obj_ptr(x->partner);
        hold_separate_pair(x);
        x->state = v->state = ST_STAND;
        x->pose = v->pose = INVISIBLE;
        clear_hold(x);
        return;
    }
    if (x->held & (BTN2 | BTN3)) x->attack = 0x14;  /* throw */
    else if (x->held & BTN1) x->attack = 0x15;      /* knee */
    else return;
    x->f1d = 0;
    x->state = ST_HOLD_ATTACK;
}

/* ---------------------------------------------------------------- states 7 and 8: attacks */
static void player_check_dazed_target(obj *x)       /* @94C1 */
{
    v_player_finish_stunned(x);     /* attack 0 with a dazed nearest enemy closer than 8 pixels: state = 7 (not initialised), attack = 7 */
}

static const frame attack_alternating_seq[2][3] = { { {0x12,3}, {0x13,3}, {0x14,3} }, { {0x15,3}, {0x16,3}, {0x11,3} } };   /* @94B5 */

static void attack_alternating(obj *x)              /* @9427 button 3 */
{
    player_check_dazed_target(x);
    const frame *seq = attack_alternating_seq[(x->cond & 4) != 0];
    if (!running(x)) { state_begin(x); show(x, seq[0].pose); x->timer = seq[0].calls; }
    if (--x->timer == 0 && ++x->step < 3) { show(x, seq[x->step].pose); x->timer = seq[x->step].calls; }
    if (x->step < 2) return;
    if (x->step == 2) {                             /* @9476 */
        if (x->pressed & 4) F(x, 0x51) = 1;         /* pressed again: queue the next attack */
        return;
    }
    if (F(x, 0x51)) {
        const obj *t = obj_ptr(W(x, 0x3C));         /* nearest enemy; address 0 when there is none, zero page is read then */
        if ((t->state & 0x3F) == ST_DAZED) { x->attack = 7; x->f1d = 0; }
        x->state = ST_ATTACK;                       /* starts again on the next call */
    } else x->state = ST_STAND;
    F(x, 0x51) = 0;
    x->cond ^= 4;                                   /* other hand */
}

static const frame attack_strike_1e_seq[2] = { {0x1E,5}, {0x1F,5} };                    /* @9506 */
static const frame attack_strike_36_seq[2] = { {0x36,4}, {0x37,8} };                    /* @9606 */
static const frame attack_strike_1c_seq[2] = { {0x1C,5}, {0x1D,9} };                    /* @9651 */
static const frame attack_strike_2c_seq[3] = { {0x2C,2}, {0x2D,2}, {0x2E,4} };          /* @9701 */
static const frame attack_strike_1a_seq[2] = { {0x1A,5}, {0x1B,8} };                    /* @9808 */

static void attack_strike_1e(obj *x) { play(x, attack_strike_1e_seq, 2); }   /* @94CB button 1, kick */
static void attack_strike_36(obj *x) { play(x, attack_strike_36_seq, 2); }   /* @95CB never chosen */
static void attack_4_none(obj *x) { }                                        /* @960A never chosen */
static void attack_strike_1c(obj *x)                /* @960B buttons 2 + 3 */
{
    bool first = !running(x);
    if (first && is_player(x)) sound(0x86);
    play(x, attack_strike_1c_seq, 2);
}
static void attack_strike_2c(obj *x) { play(x, attack_strike_2c_seq, 3); }   /* @96C6 button 3 at a dazed opponent */
static void attack_strike_1a(obj *x) { play(x, attack_strike_1a_seq, 2); }   /* @97CD double tap */

static const u8 attack_jump_poses[5] = { 0x17, 0x18, 0x18, 0x19, 0x18 };     /* @95C6 */

static void attack_jump(obj *x)                     /* @950A button 2; step: b7 crouching, b6 kick, b3-0 pose */
{
    if (!running(x)) { state_begin(x); x->timer = 4; x->step = 0x80; }
    if (x->step & 0x80) {
        if (--x->timer) goto pose;
        x->step &= 0x7F;                            /* take off */
        far_ballistic_start_fed1(x, 0x0B);          /* vz 9.94, vx 2.0, gravity 1.0 */
        if (x->facing & 0x80) x->vx = -x->vx;
        if (x->stick < 1 || x->stick == 5) x->vx = 0;   /* @953F bug: up (1) is missing */
        x->cond |= AIRBORNE;
    }
    move_with_map(x);
    if (x->held & (BTN1 | BTN3)) {
        bool allowed = x->vx == 0 || (x->held & (x->vx < 0 ? BTN1 : BTN3));
        if (allowed) { x->facing = x->held & BTN1 ? 0x80 : 0; x->step |= 0x40; }
    }
    x->step |= 3;                                   /* @9588 */
    s8 v = x->vz >> 8;                              /* signed */
    u8 a = v < 0 ? -v : v;
    if (!(x->step & 0x40) || a >= 8) {
        x->step--;                                  /* 2 */
        if (v >= 0 && (u8)-v >= 8) x->step--;       /* 1: every positive v; the same pose */
    }
pose:
    show(x, attack_jump_poses[x->step & 0x0F]);     /* @95B3 */
    land_check(x);
}

static const frame attack_jump_turn_seq[] = { {0x17,2}, {0x18,2}, {0x36,6}, {0x37,6}, {0x2A,6}, {0x10,0x8E} /* not a part of the table: the code at $96C6 */ };  /* @96BC */

static void attack_jump_turn(obj *x)                /* @9655 buttons 1 + 2 */
{
    if (!running(x)) {
        state_begin(x); show(x, 0x17); x->timer = 2;
        x->cond |= AIRBORNE;
        far_ballistic_start_fed1(x, 0x0C);          /* mode 2, vz 7.0, vx 0, gravity 0.875 */
        if (is_player(x)) sound(0x86);
    }
    if (--x->timer == 0) {
        if (x->step < 5 && ++x->step == 4) x->facing ^= 0x80;       /* @9694 bug: the last step is 4 */
        show(x, attack_jump_turn_seq[x->step].pose);
        x->timer = attack_jump_turn_seq[x->step].calls;
    }
    move_with_map(x);
    land_check(x);
}

static const frame attack_strike_turn_seq[6] = { {0x38,3}, {0x39,3}, {0x3A,3}, {0x3B,3}, {0x3C,3}, {0x80,3} };             /* @9748 */

static void attack_strike_turn(obj *x)              /* @9707 button 1 at a dazed opponent; as play(), but the pose is EORed with the facing */
{
    if (!running(x)) { state_begin(x); x->pose = attack_strike_turn_seq[0].pose ^ x->facing; x->timer = 3; }
    if (--x->timer) return;
    if (++x->step >= 6) { x->state = ST_STAND; x->facing ^= 0x80; return; }
    x->pose = attack_strike_turn_seq[x->step].pose ^ x->facing;
    x->timer = attack_strike_turn_seq[x->step].calls;
}

static const u8 item_kickable_tbl[15] = { 0, 0xFF, 0xFF, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF }; /* @97BE 0 = yes */

static void attack_kick_item(obj *x)                /* @9754 button 1 at a lying item */
{
    if (!running(x)) { state_begin(x); show(x, 0x20); x->timer = 2; }
    if (--x->timer) return;
    if (++x->step >= 2) { x->state = ST_STAND; return; }
    if (F(x, 0x34) & 0x80) {                        /* touches the item at +$35 */
        obj *it = obj_ptr(W(x, 0x35));
        if ((it->state & 0x3F) == 5 && item_kickable_tbl[it->kind] == 0) {
            it->dir = 0x40 | x->facing;
            it->state = 0x13;                       /* rolls away */
        }
    }
    show(x, 0x21); x->timer = 2;
}

/* ---------------------------------------------------------------- weapons */
static const u8 item_carry_code_tbl[15] = { 3, 0, 0, 6, 5, 4, 1, 2, 0, 0, 0, 0, 0, 0, 7 };    /* @9E78 item kind -> weapon code */

static void item_take(obj *x)                       /* @9E53 */
{
    obj *it = obj_ptr(x->item);
    if (!(it->on & 0x80)) return;
    it->holder = obj_addr(x);
    it->hold |= 0x80;
    it->state = 0;
    x->weapon = item_carry_code_tbl[it->kind];
}

static void item_refill(obj *x, const obj *old)     /* @990A */
{
    if (x->energy == 0 || x->type < 8) return;
    u8 *rec = (u8 *)items;
    for (int i = 0; i < 16; i++, rec += 0x21) {     /* item records are $21 bytes */
        obj *it = (obj *)rec;
        if (it->on & 0x80) continue;
        it->on = 0x80;
        x->item = obj_addr(it);
        it->type = old->type; it->kind = old->kind;
        item_take(x);
        return;
    }
}

static void mark_thrower(obj *it, const obj *x)     /* repeated at $9881 and $9A19 */
{
    u8 who = !is_player(x) ? 0x08 : x->type == 0 ? 0x44 : 0x24;
    F(it, 0x34) = (F(it, 0x34) & 0x93) | who;
}

static const u8 attack_throw_item_poses[6] = { 0x2F, 0x30, 0x31, 0x32, 0x33, 0x33 };    /* @9904 */

static void throw_end(obj *x)                       /* $98BD */
{
    u8 entrance = F(x, 0x4B);                       /* player: last score byte, never 4 or 6 */
    x->state = entrance == 4 || entrance == 6 ? ST_AMBUSH : ST_STAND;
    F(x, 0x34) &= 0xEF;
}
static void throw_begin(obj *x)                     /* @9838 */
{
    show(x, attack_throw_item_poses[0]);
    x->timer = !is_player(x) && x->weapon == 1 ? 6 : 2;             /* enemies show the knife longer */
}
static void throw_run(obj *x)                       /* @9855 */
{
    if (--x->timer == 0) {
        if (++x->step >= 5) throw_end(x);
        else {
            if (x->step == 3) {
                if (x->weapon == 1) sound(0x8F);
                obj *it = item_release(x);
                mark_thrower(it, x);
                it->dir = 0x40 | x->facing;
                if (x->kind & 0x20) item_refill(x, it);             /* endless supply */
            }
            show(x, attack_throw_item_poses[x->step]); x->timer = 2;
        }
    }
    if (is_player(x)) player_check_dazed_target(x);                 /* no effect, the attack is not 0 */
}
static void attack_throw_item(obj *x)               /* @980C */
{
    if (!running(x)) {
        state_begin(x);
        if (x->weapon == 0) { throw_end(x); if (is_player(x)) player_check_dazed_target(x); return; }
        F(x, 0x34) |= 0x10;                         /* "throwing", never read */
        if (!is_player(x)) x->facing = target_side & 1 ? 0x80 : 0;
        throw_begin(x);
    }
    throw_run(x);
}
static void attack_throw_item_back(obj *x)          /* @98E6 */
{
    if (!running(x)) {
        if (x->weapon == 0) { throw_end(x); if (is_player(x)) player_check_dazed_target(x); return; }
        state_begin(x);
        x->facing ^= 0x80;
        throw_begin(x);
    }
    throw_run(x);
}

static const frame attack_swing_seq[4] = { {0x43,2}, {0x44,2}, {0x45,2}, {0x46,4} };    /* @99B6 */

static void swing(obj *x, bool turn)                /* $995B and $99E9 */
{
    u8 more = is_player(x);                         /* players are one call slower per pose */
    if (!running(x)) {
        state_begin(x);
        if (turn) x->facing ^= 0x80;
        show(x, attack_swing_seq[0].pose); x->timer = attack_swing_seq[0].calls + more;     /* @9967 */
        sound(0x8E);
    }
    if (--x->timer == 0) {
        if (++x->step >= 4) x->state = ST_STAND;
        else { show(x, attack_swing_seq[x->step].pose); x->timer = attack_swing_seq[x->step].calls + more; }
    }
    if (is_player(x)) player_check_dazed_target(x); /* no effect */
}
static void swing_nothing(obj *x)                   /* $99A3 */
{
    x->state = ST_STAND;
    if (is_player(x)) player_check_dazed_target(x);
}
static void attack_swing_weapon(obj *x)             /* @9949 */
{
    if (x->weapon == 0) swing_nothing(x);
    else if (x->weapon == 7) obj_attack_item_7(x);
    else swing(x, false);
}
static void attack_swing_weapon_back(obj *x)        /* @99BE */
{
    if (x->weapon == 0) swing_nothing(x);
    else if (x->weapon != 7) swing(x, true);
    else if (running(x)) obj_attack_item_7(x);
    else { state_begin(x); x->facing ^= 0x80; attack_item_7_first_pose(x); }
}

static const u8 hurl_sound_tbl[8] = { 0x86, 0x86, 0xFF, 0xFF, 0x98, 0x98, 0x98, 0x98 }; /* @9A54 by type */

static void hurl(obj *x, bool turn)
{
    if (!running(x)) {
        if (turn) x->facing ^= 0x80;
        state_begin(x);                             /* @9A03 */
        if (x->weapon == 0) { x->state = ST_STAND; return; }
        show(x, 0x52); x->timer = 8;
        mark_thrower(item_release(x), x);
        if (x->type < 8 && hurl_sound_tbl[x->type] != 0xFF) sound(hurl_sound_tbl[x->type]);
    }
    if (--x->timer == 0) x->state = ST_STAND;
}
static void attack_hurl_item(obj *x) { hurl(x, false); }        /* @99FE */
static void attack_hurl_item_back(obj *x) { hurl(x, true); }    /* @9A5C */
static void attack_12_none(obj *x) { }                          /* @9A69 never chosen */

/* ---------------------------------------------------------------- attacks out of a hold */
static const u8 hold_throw_poses[6][3] = {          /* @9B06 */
    { 0x57, 0x58, 0x34 }, { 0x57, 0x58, 0x34 }, { 0x56, 0x57, 0x34 }, { 0x6B, 0x6C, 0x34 }, { 0x7F, 0x7F, 0x7F }, { 0x56, 0x57, 0x34 } };

static void attack_hold_throw(obj *x)               /* @9A6A */
{
    const u8 *poses = hold_throw_poses[hold_pairing(x)];
    if (!running(x)) { state_begin(x); show(x, poses[0]); x->timer = 4; }
    if (--x->timer == 0) {
        if (++x->step >= 3) x->state = ST_STAND;    /* step 4: step 3 is set below */
        else { show(x, poses[x->step]); x->timer = 4; }
    }
    if (x->step == 2) {                             /* @9AB5 once */
        x->step = 3;
        obj *v = obj_ptr(x->partner);
        v->x = x->x + (x->facing & 0x80 ? 16 : -16);        /* behind the thrower */
        v->state = ST_KNOCKED; v->pose = INVISIBLE; v->react = 6;
        obj_damage_partner(x, 4);
        v->facing = x->facing;
        x->facing ^= 0x80; x->pose ^= 0x80;
        if (is_player(x)) far_score_add_faf8(x, 5);         /* 50 points */
    }
    if (x->step >= 2) clear_hold(x);
}

static const u8 hold_hit_poses[6][2] = { { 0x55, 0x56 }, { 0x55, 0x56 }, { 0x54, 0x55 }, { 0x69, 0x6A }, { 0x7F, 0x7F }, { 0x54, 0x55 } };    /* @9BDD */

static void attack_hold_hit(obj *x)                 /* @9B18 */
{
    obj *v = obj_ptr(x->partner);
    const u8 *poses = hold_hit_poses[hold_pairing(x)];
    if (!running(x)) { state_begin(x); show(x, poses[0]); x->timer = 4; v->hits++; }
    if (--x->timer) return;
    if (++x->step < 2) { show(x, poses[x->step]); x->timer = 4; return; }
    /* @9B5D both poses shown: the blow lands. (The code can also repeat the damage here, $9BA1-$9BAA, but no path uses it.) */
    sound(0x81);
    if (is_player(x)) far_score_add_faf8(x, 5);     /* 50 points */
    obj_damage_partner(x, 2);
    if (!is_player(x) || v->hits >= 3) {            /* @9B87 drop the victim */
        v->state = ST_KNOCKED; v->react = 0;
        clear_hold(x);
        v->pose = INVISIBLE;
        x->state = ST_STAND;
        return;
    }
    x->state = ST_HOLD;                             /* @9BAE keep holding */
    state_begin(x);
    x->step = 2; show(x, hold_poses[hold_pairing(x)][2]); x->timer = 4;
}

static void (*const player_attack_tbl[0x16])(obj *) = {         /* @93FB */
    attack_alternating, attack_strike_1e, attack_jump, attack_strike_36, attack_4_none, attack_strike_1c, attack_jump_turn, attack_strike_2c,
    attack_strike_turn, attack_kick_item, attack_strike_1a, attack_strike_1a, attack_throw_item, attack_throw_item_back,
    attack_swing_weapon, attack_swing_weapon_back, attack_hurl_item, attack_hurl_item_back, attack_12_none, attack_12_none,
    attack_hold_throw, attack_hold_hit };

static void player_state_attack(obj *x)             /* @93EF states 7 and 8 */
{
    player_attack_tbl[x->attack & 0x7F](x);
}

/* ---------------------------------------------------------------- states 2, 3, 4 */
static const u8 hits_to_dazed_tbl[13] = { 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3 };       /* @9C59 a normal blow counts 2 */

static void obj_state_hit(obj *x)                   /* @9BEF */
{
    if (!running(x)) {
        if (!obj_hit_stays_up(x)) { x->state = ST_KNOCKED; obj_state_knocked(x); return; }
        state_begin(x);
        x->timer = 6;
        if (x->weapon < 7 && weapon_plain_pose_tbl[x->weapon] == 0) drop_weapon(x);     /* heavy items */
    }
    if (--x->timer == 0) x->state = x->hits >= hits_to_dazed_tbl[type_index(x->type)] ? ST_DAZED : ST_STAND;
    x->pose = (x->facing & 0x80) | (x->cond & 8 ? 9 : 8);
}

static void obj_state_dazed(obj *x)                 /* @9C66 */
{
    if (!running(x)) {
        if (x->weapon) drop_weapon(x);
        if (x->type == 0x0A || !obj_hit_stays_up(x)) { x->state = ST_KNOCKED; obj_state_knocked(x); return; }
        state_begin(x);
        x->timer = (stick_idle_or_boss(x) ? 5 : 10) + 3;
    }
    if (!(x->hold & 0x10) && --x->timer == 0) x->state = ST_STAND;  /* b4 of +$16 is never set */
    show(x, 0x0F);
}

static const u8 get_up_attack_tbl[13] = { 0xFF, 0xFF, 0xFF, 3, 0xFF, 0xFF, 0xFF, 0xFF, 1, 5, 0xFF, 1, 5 };  /* @9DBF by type */
static const u8 get_up_attack_chance[4][8] = {      /* @9DCC by mission, 0 = attack */
    { 0, 0, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF }, { 0, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF },
    { 0, 0, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF }, { 0, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF } };

static bool get_up_wants_attack(obj *x)             /* the code at @9D26 */
{
    const u8 *d = x->hitflags & 0x40 ? x->dist2 : x->dist1;         /* player 2 or 1: x distance, depth distance */
    if (d[1] >= 4 || d[0] >= 0x20 || d[0] < 4) return false;
    u8 ts = target_obj->state & 0x3F;
    if (ts >= 4 || ts == ST_KNOCKED) return false;
    if (x->energy < 4) return false;
    if (x->type != 3 && get_up_attack_chance[mission][random8() & 7] != 0) return false;
    u8 attack = get_up_attack_tbl[type_index(x->type)];
    if (attack == 0xFF) return false;
    x->attack = attack; x->f1d = 0;
    return true;
}

static void obj_state_get_up(obj *x)                /* @9CB8 */
{
    if (!running(x)) {
        state_begin(x);
        if (!is_player(x)) F(x, 0x4B) = 0;          /* no longer bound to an entrance */
        mode_walk(x); x->cond &= ~AIRBORNE;
        x->timer = 8;
    }
    bool wait = x->timer != 0 && --x->timer != 0;
    if (!wait && !is_player(x)) {                   /* @9CF0 stay down while the target jumps */
        const obj *t = x->hitflags & 0x40 ? &player2 : &player1;
        wait = (t->state & 0x7F) == ST_ATTACK && (t->cond & AIRBORNE);
    }
    if (!wait) {
        if (is_player(x) && x->energy == 0 && !(stage_flags & 0x80)) { x->react = 8; x->state = ST_KNOCKED; }   /* death */
        else if (get_up_wants_attack(x)) x->state = ST_ATTACK;      /* for a player +$3A-$3D are something else, but his table entry is $FF */
        else if (!v_enemy_unarmed_attack(x)) x->state = ST_STAND;   /* only types 4-7 */
        far_enemy_face_target_fc14(x);              /* @9DB5 bug: also for players, turns them by the target of the last enemy */
    }
    show(x, 0x10);
}

/* ---------------------------------------------------------------- state $0D */
static void obj_state_pick_up(obj *x)               /* @9DEC */
{
    if (!running(x)) { state_begin(x); x->timer = 8; show(x, 0x10); clear_hold(x); }
    obj *it = obj_ptr(x->item);
    if ((it->hold & 0x80) || it->z != x->z) {       /* taken by somebody else, or on another level */
        x->item = 0; x->weapon = 0; x->state = ST_STAND;
        return;
    }
    if (--x->timer) return;
    item_take(x);
    if ((it->on & 0x80) && !is_player(x)) {         /* items in the hands of players stay in these counts */
        u8 kind = it->kind & 0x1F;
        if (kind == 5) item5_free_n--;              /* @9E3F never: no enemy picks up kind 5 */
        else if (kind == 6) item6_free_n--;
    }
    x->state = ST_STAND;
}

/* ---------------------------------------------------------------- state $0A: x is held from behind by its partner */
static void grapple_start(obj *x)                   /* @9F82 step 0 */
{
    const u8 *poses = held_grabbed_pose_tbl[hold_pairing(x)];
    if (!(x->f2f[0] & INIT)) { x->f2f[0] |= INIT; show(x, poses[0]); x->timer = 8; }
    if (--x->timer) return;
    if (++x->step < 2) { show(x, poses[x->step]); x->timer = 8; return; }
    x->f2f[0] = 1; x->timer = 0; x->step = 0;
    obj *holder = obj_ptr(x->partner);
    if (is_player(holder)) { holder->f2f[0] = 0xFF; holder->partner = obj_addr(x); }
}

static void grapple_control(obj *x)                 /* @9FDB step 1, the code goes on to $A0FD */
{
    if (!is_player(x)) { held_enemy_decide(x); return; }
    if (x->held & BTN2) {                           /* break free */
        x->f2f[0] = 2; x->step = 0; x->f1a = 5;
        show(x, held_break_free_pose_tbl[hold_pairing(x)][0]); x->timer = 8;
    } else if (x->held & BTN1) {                    /* kick */
        x->f2f[0] = 3; x->step = 0; x->f1a = 2;
        show(x, held_kick_pose_tbl[hold_pairing(x)][0]); x->timer = 8;
    }
}

static void (*const grapple_step_tbl[5])(obj *) = { grapple_start, grapple_control, held_break_free, held_kick, held_release };   /* @9F51 */

static void obj_state_grapple(obj *x)               /* @9E87 */
{
    obj *holder = obj_ptr(x->partner);
    if ((holder->state & 0x7F) != ST_HOLD_BEHIND) { x->state = ST_STAND; return; }
    if (!running(x)) {
        state_begin(x);
        if (x->weapon) drop_weapon(x);
        if (holder->weapon) drop_weapon(holder);
        x->f2f[0] = 0;
        if (is_player(x)) x->hold |= 4;
        x->react = 0xFF;                            /* no hit pending */
        x->hits = 0; F(x, 0x30) = 0;
        if (is_player(x)) F(x, 0x47) = x->stick;
    }
    F(x, 0x30)++;
    if (is_player(x)) {
        if (F(x, 0x30) >= 8) { F(x, 0x30) = 0; if (x->energy) x->energy--; }    /* @9F01 */
        if (x->energy == 0) {                       /* @9F1B */
            x->state = ST_GET_UP; holder->state = ST_STAND;
            clear_hold(x); clear_hold(holder);
            x->pose = holder->pose = INVISIBLE;
            return;
        }
    }
    if (!(x->react & 0x80)) { held_was_hit(x); return; }
    grapple_step_tbl[x->f2f[0] & 0x7F](x);
}
