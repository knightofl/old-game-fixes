/* Fixed ROM $A000-$AFFF: being held from behind, falling, knock-down, attacks of the enemies, walk-out at the end of a mission.
 * Not repeated here: the stubs $A2EA, $A524, $A8A4, $A8B1, $A8BC, $A8C6, $A8D1, $AAAF, $AAB9, $AAC3, $AB81, $AE13, $AE7B, $AEDA (bank select, one call,
 * bank restore); stray RTS or dead bytes at $AAA9, $AEF6, $AF0F, $AF9E. Every state routine runs once per pass of its object: enemies and players
 * take turns, so "frames" of a timer are calls of the routine. Facing (+3): b7 set = looks left. */
#include "dd.h"

enum { LEFT = 0x80, HIDDEN = 0x7F };                            /* mirror bit; pose that is not drawn */
enum { ST_WALK = 0, ST_KNOCKED = 1, ST_REELING = 2, ST_DAZED = 3, ST_GET_UP = 4, ST_LYING = 5, ST_HOLD_FRONT = 6, ST_ATTACK = 7, ST_HOLD_ATTACK = 8,
       ST_HOLD_BEHIND = 9, ST_HELD_BEHIND = 0x0A, ST_FALL_OUT = 0x0B, ST_PARTNER_HIDDEN = 0x0C, ST_LONG_FALL = 0x0F, ST_SHORT_FALL = 0x11 };
typedef struct { u8 pose, frames; } anim;
typedef void (*attack_fn)(obj *);
#define GRAPPLE(x) F(x, 0x2F)                                   /* phase of the struggle, b7 = begun; $FF = victim of a player */
#define P_STATUS(x) ((x)->status)

/* ---- from other ranges ---- */
extern obj *ptr(u16 address);                                   /* 16 bit address -> record */
extern u16 adr(const obj *o);
extern int  hold_pairing(const obj *held);                      /* $9F5B: 0 player held by player, 1 by type 3, 2 by another enemy, 3 = held type 3, 4 = other held enemy, 5 = held by type 2 */
extern obj *item_release(obj *o);                               /* $993F: empties the hands, returns the item (state 2) */
extern void item_take(obj *o), item_refill(obj *enemy, const obj *item);
extern bool energy_random_check(const obj *o);                  /* b1:60FB: 0, 2, 6, 12, 15 of 16 for energy $4x, $0x, $1x, $2x, $3x */
extern void damage_partner(obj *o, u8 points);                  /* b5:66CA */
extern void far_ballistic_start(obj *o, u8 preset);             /* b0:4804: vz, vx, gravity from b0:482E, movement mode 2 */
extern void far_speed_x_negate(obj *o), far_object_move(obj *o), far_obj_move_collide(obj *o), far_obj_move_commit(obj *o), move_with_map(obj *o);
extern void knockback_bounce(obj *o), react8_death(obj *o), react9_two_poses(obj *o);      /* b1:5EDE, b1:420B, b1:42D1 */
extern void far_attack_prepare(obj *e);                         /* b5:735C loads the wind-up time */
extern bool b5_attack_wait(obj *e);                               /* b5:7537 counts it down; true = attack now; may set state 0 when the target is gone */
extern void object_bullet_contact(obj *o);                      /* b5:68A2 */
extern void far_heading_to_target_x(obj *e), far_ai_walk(obj *e);
extern bool far_target_faces_enemy(const obj *e);
extern attack_fn attack_strike_1a, attack_strike_1c, attack_strike_1e, attack_strike_2c, attack_strike_36, attack_strike_turn, attack_kick_item, attack_hurl_item,
       attack_throw_item, attack_swing_weapon, attack_hold_throw, attack_hold_hit, attack_jump_turn;                    /* $9427-$9BE8, shared with the players */
extern attack_fn type2_attack_0, type2_attack_1, type2_attack_2, type2_attack_3, type2_attack_shoot, enemy_attack_2c, enemy_attack_43;    /* bank 5 */
extern void items_remove_behind(void), exit_step_begin(void), exit_step_next(void), exit_mission3(void), far_text_print(u8 message), far_draw_list_add(obj *o);
extern bool exit_players_walk(void);                            /* $B124: true = both have arrived (or have no lives) */
extern void exit_m2_s1_step0(void), exit_m2_s1_step1(void);
extern u8 col_surface, col_floor, col_floor2;                   /* 0B4A, 0B4D, 0B4C: kind of surface; floor bits b7-b4 for normal ground / for surfaces 8-$0C */
extern u8 enemy_flag45_n, climb_users, climb_users_2, pal_set_spr, stage_end_phase, stage_end_ready, area_done, scroll_mode, lift_flags, scroll_script_flags;
extern u16 climb_list_1, climb_list_2[2];                       /* 0E0D, 0E0F: always 0 */
extern const u8 weapon_plain_pose_tbl[8];                       /* $8BF0: 0 = heavy item (codes 3, 5, 6) */

/* ---- helpers ---- */
static bool is_player(const obj *o)     { return o->type < 2; }
static int  type_row(const obj *o)      { return o->type >= 0x22 ? o->type - 0x17 : o->type; }        /* types $22, $23 follow $0A */
static void show(obj *x, u8 pose)       { x->pose = pose | x->facing; }
static bool airborne(const obj *o)      { return o->cond & 0x40; }
static obj *partner_of(const obj *o)    { return ptr(o->partner); }
static void leave_hold(obj *o)          { o->hold &= 0xF9; }
static bool on_floor(void)              { return (col_floor & 0xF0) || (col_floor2 & 0xF0); }
static void drop_item(obj *o)           { if (o->weapon) item_release(o)->state = 1; }                /* item state 1 = flies off */
static u16  distance(u16 a, u16 b)      { s16 d = a - b; return d < 0 ? -d : d; }
static obj *target_of(const obj *e)     { return e->hitflags & 0x40 ? &player2 : &player1; }
static u8   target_dx_of(const obj *e)  { return e->hitflags & 0x40 ? e->dist2[0] : e->dist1[0]; }
static u8   target_dy_of(const obj *e)  { return e->hitflags & 0x40 ? e->dist2[1] : e->dist1[1]; }

static void state_begin(obj *x)   /* @A504 */
{
    x->timer = x->step = 0;
    x->state |= 0x80;
    if (is_player(x)) return;
    x->hitflags &= 0x7F;                                        /* my attack has not landed */
    x->f1d++;                                                   /* number of the blow: hits the same fighter only once */
}

/* ================= held from behind, state $0A; X = the held one, partner = the holder ================= */
static const u8 held_kick_facing_tbl[2]       = { LEFT, 0 };                                                   /* @A0FF */
static const u8 held_struggle_pose_tbl[5]     = { 0x5A, 0x5A, 0x5B, 0x6E, 0x59 };                              /* @A278 by pair, 5 has no row */
static const u8 held_break_free_pose_tbl[5][3] = { {0x60,0x61,0x62}, {0x60,0x61,0x62}, {0x5F,0x60,0x61}, {0x74,0x75,0x76}, {0x7F,0x7F,0x7F} };   /* @A287 */
static const u8 held_kick_pose_tbl[5][3]      = { {0x5B,0x5C,0x5A}, {0x5B,0x5C,0x5A}, {0x62,0x63,0x5B}, {0x6F,0x70,0x6E}, {0x7F,0x7F,0x59} };    /* @A296 */
static const u8 held_hit_pose_tbl[5][4]       = { {0x5E,0x5D,0x5F,0x5F}, {0x5E,0x5D,0x5F,0x5F}, {0x65,0x64,0x66,0x66}, {0x72,0x71,0x73,0x73}, {0x5D,0x5C,0x5E,0x5E} };  /* @A2A5 */
static const u8 held_release_pose_tbl[5][2]   = { {0x59,0x59}, {0x59,0x59}, {0x5A,0x5A}, {0x6D,0x6D}, {0x58,0x58} };                             /* @A2B9 */

static void held_phase(obj *x, u8 phase, u8 pose, u8 frames)
{
    GRAPPLE(x) = phase; x->step = 0; show(x, pose); x->timer = frames;
}

/* Phase 1. The head ($9FDB) belongs to the range before; the parts from $A016 on are here. */
static void grapple_control(obj *x)   /* @9FDB */
{
    if (is_player(x)) {
        if (x->held & 0x20)      { x->f1a = 5; held_phase(x, 2, held_break_free_pose_tbl[hold_pairing(x)][0], 8); }
        else if (x->held & 0x10) { x->f1a = 2; held_phase(x, 3, held_kick_pose_tbl[hold_pairing(x)][0], 8); }                    /* @A016 */
        return;
    }
    if (x->type != 3) return;                                                                                                  /* @A047 others hang on */
    if (energy_random_check(x)) { held_phase(x, 2, held_break_free_pose_tbl[hold_pairing(x)][0], 4); return; }                   /* @A052 */
    if ((player_mask & 3) != 3) return;                                                                                        /* @A077 */
    obj *other = partner_of(x) == &player1 ? &player2 : &player1;                                                              /* the player who is not the holder */
    if (x->z != other->z || distance(x->y, other->y) >= 7) return;
    s16 d = x->x - other->y;                                                                                                   /* @A0B4 BUG: other->x was meant */
    bool right = d < 0;
    if ((u16)(right ? -d : d) >= 0x1C) return;
    if (x->facing != held_kick_facing_tbl[right]) return;                                                                      /* only forwards */
    held_phase(x, 3, held_kick_pose_tbl[hold_pairing(x)][0], 4);                                                                 /* @A0DA */
}

static void held_break_free(obj *x)   /* @A101 */
{
    obj *holder = partner_of(x);
    if (--x->timer) return;
    if (++x->step < 3) { show(x, held_break_free_pose_tbl[hold_pairing(x)][x->step]); x->timer = 4; return; }
    holder->state = ST_KNOCKED; holder->react = 5;                                                                             /* @A132 thrown backwards */
    x->state = ST_WALK;
    holder->pose = x->pose = HIDDEN;                                                                                           /* until the new states draw them */
    leave_hold(x);
    F(x, 0x51) = 0;                                                                                                            /* collected buttons */
    GRAPPLE(x) = 0;
}

static void held_kick(obj *x)   /* @A157 */
{
    if (--x->timer) return;
    show(x, held_kick_pose_tbl[hold_pairing(x)][x->step]);                                                                       /* repeats picture 0 first */
    x->timer = 4;
    if (++x->step >= 3) GRAPPLE(x) = 1;
}

/* Phase 4. No code sets it. */
static void held_release(obj *x)   /* @A18D */
{
    const u8 *pose = held_release_pose_tbl[hold_pairing(x)];
    if (!(GRAPPLE(x) & 0x80)) { GRAPPLE(x) |= 0x80; state_begin(x); show(x, *pose++); x->timer = 4; }                            /* the pointer moves in the first call only */
    if (--x->timer) return;
    show(x, pose[x->step]);
    x->timer = 4;
    if (++x->step < 2) return;
    obj *holder = partner_of(x);
    x->state = ST_GET_UP; holder->state = ST_WALK;
    x->pose = holder->pose = HIDDEN;
    leave_hold(x);
    GRAPPLE(x) = GRAPPLE(holder) = 0;
}

/* Reached from obj_state_grapple while react >= 0: somebody has hit the held one. No energy is lost (b0:67A0). */
static void held_hit(obj *x)   /* starts at @A1EF, no label of its own */
{
    x->cond &= 0xFE;                                                                                                           /* hit accepted */
    if (!(x->step & 0x80)) { x->step |= 0x80; x->timer = 6; }
    if (--x->timer) {
        int variant = x->react * 2 | (x->cond >> 3 & 1);                                                                       /* @A251 b3 = hand of the attacker */
        show(x, held_hit_pose_tbl[hold_pairing(x)][variant]);
    } else if (x->hits >= 4) {                                                                                                 /* @A214 too much for the hold */
        x->state = ST_KNOCKED; x->react = 4;
        x->pose = HIDDEN;
        partner_of(x)->state = ST_WALK;
        leave_hold(x);
    } else {                                                                                                                   /* @A235 back to the struggle */
        x->react = 0xFF; GRAPPLE(x) = 1;
        show(x, held_struggle_pose_tbl[hold_pairing(x)]);
        x->step = 0;
    }
}

static void hold_step_back(obj *x)   /* @A2D0 */
{
    if ((x->state & 0x7F) == ST_PARTNER_HIDDEN) return;
    x->x += x->facing & LEFT ? 16 : -16;
}

static void hold_separate_pair(obj *x)   /* @A2C3 */
{
    hold_step_back(x);
    hold_step_back(partner_of(x));
}

/* ================= states of players and enemies ================= */
static const u8 obj_fall_out_pose_tbl[3]  = { 0x0C, HIDDEN, HIDDEN };                                                          /* @A38D */
static const u8 obj_fall_out_speed_tbl[4] = { 7, 0x0E, 7, 7 };                                                                 /* @A390 by mission: straight down / 1.5 to the right */
static const u8 obj_fall_out_sound_tbl[13] = { 0x97,0x97,0x88,0x88,0x88,0x88,0x88,0x88,0x88,0x88,0x91,0x88,0x88 };             /* @A394 by type */

static void scream(const obj *x) { sound(obj_fall_out_sound_tbl[type_row(x)]); }                                               /* @A378 */

/* The record is freed. true = the scream follows (never for an enemy with +$45 in state $18). */
static void free_record(obj *x) { x->on = x->f13 = x->cond = 0; }
static void boss_gone(const obj *x) { if (x->kind & 0x80) stage_flags |= 0xC0; }

static void obj_state_fall_out(obj *x)   /* @A2F7 state $0B: into a pit */
{
    if (!(x->state & 0x80)) {
        state_begin(x);
        show(x, obj_fall_out_pose_tbl[0]); x->timer = 8;
        far_ballistic_start(x, obj_fall_out_speed_tbl[mission]);
        x->cond |= 0x40;
        drop_item(x);
    }
    if (--x->timer == 0) {
        if (++x->step < 3) {
            x->pose = obj_fall_out_pose_tbl[x->step]; x->timer = 8;                                                             /* @A33D no mirror bit */
        } else {
            free_record(x);                                                                                                    /* @A348 */
            if (is_player(x)) P_STATUS(x) |= 0xA0;                                                                             /* b7 life lost, b5 name entry pending (cleared by the respawn) */
            else {
                boss_gone(x);
                enemy_count--;
                if (x->stick) enemy_flag45_n--;                                                                                /* +$45 of an enemy: counted separately */
            }
            scream(x);
        }
    }
    far_object_move(x);                                                                                                        /* also in the last call */
}

/* State $0C (and the unused numbers): the partner's picture shows both. */
static void obj_state_partner_hidden(obj *x)   /* @A3A1 */
{
    x->pose = HIDDEN;
    const obj *y = partner_of(x);
    u8 s = y->state & 0x7F;
    if (s == ST_HOLD_ATTACK || s == ST_HOLD_FRONT || s == ST_HELD_BEHIND) return;
    if (s == ST_ATTACK && y->type >= 4 && y->type < 8 && y->attack == 1) return;                                              /* being thrown by a big one */
    x->state = ST_WALK;
}

static void player_state_hold_behind(obj *x)   /* @A3D5 state 9 */
{
    obj *y = partner_of(x);
    if (x->held & 0x40) {                                                                                                      /* third button: let go */
        x->state = ST_WALK; y->state = ST_GET_UP;
        x->hold &= 0xF9;
        x->hold = y->hold & 0xF9;                                                                                              /* @A3F7 BUG: y->hold was meant */
        x->pose = y->pose = HIDDEN;
        return;
    }
    x->pose = HIDDEN;
    if ((y->state & 0x7F) != ST_HELD_BEHIND) x->state = ST_WALK;
}

static const anim obj_lift_item_tbl[3] = { {0x47,4}, {0x48,4}, {0x49,4} };                                                     /* @A478 */
static void obj_state_lift_item(obj *x)   /* @A418 state $16: heavy items */
{
    if (!(x->state & 0x80)) {
        const obj *item = ptr(x->item);
        if (item->hold & 0x80 || item->z != x->z) { x->state = ST_WALK; return; }                                             /* taken already, or not at this height */
        state_begin(x);
        show(x, obj_lift_item_tbl[0].pose); x->timer = obj_lift_item_tbl[0].frames;
        leave_hold(x);
        item_take(x);
    }
    if (--x->timer) return;
    if (++x->step >= 3) { x->state = ST_WALK; return; }
    show(x, obj_lift_item_tbl[x->step].pose); x->timer = obj_lift_item_tbl[x->step].frames;
}

static const u8 obj_removed_pose_tbl[7] = { 0, 1, 2, 0, HIDDEN, HIDDEN, HIDDEN };                                              /* @A4FD pictures of type $16 */
static void obj_state_removed_by_terrain(obj *x)   /* @A47E state $18: surface 5 */
{
    if (!(x->state & 0x80)) {
        state_begin(x);
        x->pose = obj_removed_pose_tbl[0]; x->timer = 2;
        sound(0x8C);
        x->f1d = x->type; x->type = 0x16;                                                                                      /* drawn as another type */
        drop_item(x);
    }
    if (--x->timer) return;
    if (++x->step < 7) { x->pose = obj_removed_pose_tbl[x->step]; x->timer = 2; return; }
    free_record(x);
    x->type = x->f1d;
    if (is_player(x)) { P_STATUS(x) |= 0xA0; return; }                                                                         /* @A4F4 */
    boss_gone(x);
    enemy_count--;
    if (x->stick) enemy_flag45_n--;
    else scream(x);                                                                                                            /* only these cry; the join at $A378 ends like the fall: */
    if (!x->stick) far_object_move(x);                                                                                         /* one move of the freed record, no effect */
}

static bool obj_hit_stays_up(const obj *x)   /* @A531 */
{
    static const u8 obj_hits_to_fall_tbl[13] = { 5,5,5,5,5,5,5,5,5,5,5,5,5 };                                                  /* @A562 */
    u16 v = x->vx < 0 ? -x->vx : x->vx;
    if (airborne(x) || v >= 0x400) return false;                                                                               /* 4 pixels per frame */
    return x->hits < obj_hits_to_fall_tbl[type_row(x)];
}

/* ---- a player falls: state $11, from the third picture on state $0F ---- */
static void obj_airborne_begin(obj *x)   /* @A56F */
{
    static const u8  obj_airborne_dir_tbl[8]   = { 0, 0, 0, 2, 2, 2, 1, 1 };                                                   /* @A606 up counts as right */
    static const s16 obj_airborne_depth_tbl[8] = { 16, 16, 0, -16, -16, -16, 0, 16 };                                          /* @A60E */
    static const s16 obj_airborne_speed_tbl[3][3] = { { 0x180, 0, 0x80 }, { -0x180, 0, 0x80 }, { 0, 0x80, 0x80 } };           /* @A5F4 vx, vz, gravity */
    if (x->state & 0x80) return;
    state_begin(x);
    if (x->weapon < 7 && weapon_plain_pose_tbl[x->weapon] == 0) drop_item(x);                                                  /* heavy items at once */
    x->on = (x->on & 0xF0) | 2;
    x->cond |= 0x40;
    int heading = x->dir >> 5;                                                                                                 /* 0 up, 2 right, 4 down, 6 left */
    int d = obj_airborne_dir_tbl[heading];
    F(x, 0x32) = (F(x, 0x32) & 0xFC) | d;
    x->y += obj_airborne_depth_tbl[heading];                                                                                   /* clear the edge */
    x->vx = obj_airborne_speed_tbl[d][0]; x->vz = obj_airborne_speed_tbl[d][1]; x->gravity = obj_airborne_speed_tbl[d][2];
    if ((x->state & 0x7F) != ST_SHORT_FALL) x->step = 2;                                                                       /* never: nobody sets state $0F from outside */
}

static const anim obj_airborne_anim_tbl[5] = { {0x17,4}, {0x18,10}, {0x0C,4}, {0x0D,4}, {0x0D,4} };                            /* @A6C0 */
static void obj_state_airborne(obj *x)   /* @A61E */
{
    static const u8 obj_airborne_item_tbl[5] = { 0, 0xFF, 0xFF, 0, 0 };                                                        /* @A6CA item kinds 0, 3, 4 */
    obj_airborne_begin(x);
    x->timer++;
    u8 step = x->step;
    if (step == 2) { x->state = (x->state & 0x80) | ST_LONG_FALL; drop_item(x); }                                              /* @A631 */
    show(x, obj_airborne_anim_tbl[step].pose);
    if (obj_airborne_anim_tbl[step].frames < x->timer) { x->timer = 0; if (x->step < 4) x->step++; }
    move_with_map(x);
    if ((col_floor & 0xF0) || (col_floor2 & 0x0F)) {                                                                           /* @A675 BUG: $F0 was meant, b3-b0 of col_floor2 are always 0 */
        if ((x->state & 0x7F) == ST_LONG_FALL) { x->react = 1; x->state = ST_LYING; }
        else x->state = ST_GET_UP;
    }
    if ((F(x, 0x34) & 0x80)) {                                                                                            /* @A690 */
        obj *item = ptr(W(x, 0x35));
        if (item->kind < 5 && obj_airborne_item_tbl[item->kind] == 0) {
            x->state = ST_KNOCKED; x->react = 0;
            item->state = 6;
            item->dir = (0x40 | x->facing) ^ 0x80;                                                                             /* $40 right, $C0 left: against the facing */
        }
    }
}

/* ---- state 1: knocked down ---- */
typedef struct { u8 pose, height[3], fly_pose[3], raise, turn, delay, preset; } knock;
static const knock obj_knocked_def_tbl[8] = {                                                                                  /* @A84C */
    { 0x0A, {0x0A,0,0}, {0x0A,0x0B,0x0B}, 0x10, 0, 4, 0 },      /* 0 backwards */
    { 0x0C, {0x0C,0,0}, {0x0C,0x0D,0x0D}, 0x10, 0, 4, 1 },      /* 1 forwards */
    { 0x8A, {0x0A,0,0}, {0x8A,0x8B,0x8B}, 0x10, 0, 4, 2 },      /* 2 straight, mirrored: not used */
    { 0x8C, {0x0C,0,0}, {0x8C,0x8D,0x8D}, 0x10, 0, 4, 3 },      /* 3 high, mirrored: not used */
    { 0x0C, {0x0C,0,0}, {0x0C,0x0D,0x0D}, 0x10, 0, 4, 1 },      /* 4 = 1, beaten out of a hold */
    { 0x0A, {0x0A,0,0}, {0x0A,0x0B,0x0B}, 0x10, 0, 4, 0 },      /* 5 = 0, the holder when the victim breaks free */
    { 0x35, {0x06,0,0}, {0x35,0x8B,0x8B}, 0x20, 0, 4, 6 },      /* 6 thrown out of a hold */
    { 0x35, {0x06,0,0}, {0x35,0x8B,0x8B}, 0x28, 0, 4, 6 } };    /* 7 thrown by types 4-7, item kinds 9 and $0B */

static void leave_ladder(obj *x)                                                                                              /* from $A77E */
{
    if (F(x, 0x31) & 0x18) {
        if ((x->ai_mode & 0x0F) == 0) { climb_list_1 = 0; climb_users = 0; x->partner = 0; }
        else {
            climb_users_2--;                                                                                                   /* only ever counted down, not read by a test */
            if (adr(x) == climb_list_2[0]) climb_list_2[0] = climb_list_2[1];
            climb_list_2[1] = 0; x->partner = 0;
        }
    }
    F(x, 0x31) &= 0xC7;
}

static void obj_knocked_down(obj *x)   /* @A70D */
{
    const knock *k = &obj_knocked_def_tbl[x->react];
    if (!(x->state & 0x80)) {
        state_begin(x);
        leave_hold(x);
        x->cond &= 0xF7;
        if (x->weapon) {                                                                                                       /* @A733 */
            u8 old = ptr(x->item)->state;
            obj *item = item_release(x);
            item->state = (old & 0x7F) == 4 ? old : 1;                                                                         /* a kind 5 item that is going off keeps its state */
            if (x->kind & 0x20) item_refill(x, item);                                                                          /* created with a kind 5 or 6 item: gets the next one */
        }
        if (!is_player(x) && x->energy == 0) sound(x->type == 0x0A ? 0x91 : 0x88);                                             /* @A76C */
        leave_ladder(x);
        x->timer = k->delay;
        far_ballistic_start(x, k->preset);
        if (!(x->facing & LEFT)) far_speed_x_negate(x);                                                                        /* presets are for a victim that looks left */
        if (!airborne(x) && !(x->hitflags & 0x10)) {                                                                           /* @A7C9 */
            W(x, 0x26) = x->z;                                                                                                 /* height at the start */
            x->z += k->raise;
            x->hitflags |= 0x10;
        }
    }
    if (!airborne(x)) {                                                                                                        /* @A7EB waiting for lift-off */
        x->pose = x->facing ^ k->pose;
        if (--x->timer) return;
        x->cond |= 0x40;
        x->hitflags &= 0xEF;
        x->z += k->raise;                                                                                                      /* a second time */
        x->facing = ((x->facing & 0x80) ^ k->turn) | (x->facing & 0x0F);
    }
    far_obj_move_collide(x);
    knockback_bounce(x);                                                                                                       /* walls, bounce, state 5; its carry is ignored */
    s16 h = x->z - W(x, 0x26);
    u8 up = h < 0 ? 0 : (u8)h;
    int i = 0;
    while (up < k->height[i] && ++i < 2) ;                                                                                     /* threshold 1 is 0, so i is 0 or 1 */
    x->pose = x->facing ^ k->fly_pose[i];
}

static void obj_state_knocked(obj *x)   /* @A6CF state 1 */
{
    x->hits = 0;
    if (x->type >= 2 && x->type < 8 && x->energy >= 0x18 && x->react == 0) x->react = 1;                                       /* strong ones never go backwards */
    switch (x->react) {                                                                                                        /* table @A6F9 */
    case 8:  react8_death(x); break;
    case 9:  react9_two_poses(x); break;
    default: obj_knocked_down(x);
    }
}

/* ================= attacks of the enemies, states 7 and 8 ================= */
static void enemy_attack_punch(obj *x);
static void enemy_attack_grab_behind(obj *x), enemy_attack_grab_front(obj *x), enemy_attack_jump(obj *x), enemy_attack_jump_kick(obj *x);
static void enemy_attack_throw(obj *x), obj_attack_item_7(obj *x), enemy_big_attack3(obj *x);
/* Attack numbers by type (tables @A91E to @A98C). Type 2 has type2_attack_0, _1, _2, _3 and _shoot (stubs @AAAF @AAB9 @AAC3 @AB81 @AEDA). The others:
 *   #    3               4, 5        6, 7        8, $22        9, $23        $0A
 *   0    punch           punch       punch       punch         punch         punch
 *   1    strike_1e       throw       throw       jump_kick     swing_weapon  item_7
 *   2    jump            big_2       big_2       swing_weapon  throw_item    item_7
 *   3    jump_kick       hurl_item   big_3       throw_item    hurl_item     item_7
 *   4    strike_1c       -           hurl_item   t8_attack4    grab_behind   strike_1c
 *   5    strike_36       -           -           grab_behind   jump_kick     -
 *   type 3 goes on: 6 strike_36, 7 strike_turn, 8 strike_1a, 9 kick_item, $0A grab_front, $0B grab_behind, $0C hurl_item, $0D throw_item, $0E swing_weapon,
 *   $0F strike_2c, $10 strike_1a, $11 hold_throw, $12 hold_hit, $13 jump_turn. big_2 = b5:76FC, t8_attack4 = b5:76B0. */
extern const attack_fn *const enemy_attack_types[11];                                                                          /* $A908, types 2-$0A, $22, $23 */

static void enemy_state_attack(obj *x)   /* @A8DB */
{
    if (!(x->state & 0x80)) {                                                                                                  /* wind-up */
        if (!(F(x, 0x3E) & 0x80)) far_attack_prepare(x);
        if (!b5_attack_wait(x)) return;
    }
    enemy_attack_types[type_row(x) - 2][x->attack & 0x7F](x);
}

static const u8 enemy_punch_pose_tbl[2][3] = { {0x12,0x13,0x14}, {0x15,0x16,0x11} };                                           /* @AA6F by hand */
static const u8 enemy_punch_time[4][11] = {                                                                                    /* @AA7D by mission, type - 2 */
    { 2,2,2,2,2,2,4,3,4,4,3 }, { 2,2,2,2,2,2,3,3,3,3,3 }, { 2,2,2,2,2,2,3,3,3,3,3 }, { 2,2,2,2,2,2,3,3,3,3,3 } };
static void enemy_attack_punch(obj *x)   /* @A996 */
{
    u8 frames = enemy_punch_time[mission][type_row(x) - 2];
    if (!(x->state & 0x80)) {
        state_begin(x);
        x->cond ^= 0x04;                                                                                                       /* other hand */
        show(x, x->cond & 0x04 ? 0x14 : 0x12);                                                                                 /* $14, not the $15 of the table */
        x->timer = frames;
    }
    if (x->step < 2) {
        if (--x->timer) return;
        x->step++;
        show(x, enemy_punch_pose_tbl[x->cond >> 2 & 1][x->step]);
        x->timer = frames + !(x->kind & 0x80);                                                                                 /* everybody but a boss is a frame slower */
        return;
    }
    if (x->step == 2) { x->step = 3; x->timer = 3; }                                                                           /* @AA09 look at the result for 3 frames */
    if (--x->timer == 0) { GRAPPLE(x) = 0; x->state = ST_WALK; return; }                                                       /* @AA65 */
    if (x->hits >= 4) return;
    const obj *p = target_of(x);
    u8 s = p->state & 0x3F;
    if (s != ST_REELING && s != ST_DAZED && s != ST_HELD_BEHIND) return;
    if (W(p, 0x2A) != adr(x)) return;                                                                                          /* hit by somebody else */
    if ((x->type == 8 || x->type == 0x22) && ++GRAPPLE(x) >= 3) { x->attack = 4; GRAPPLE(x) = 0; }                             /* @AA4F third repeat */
    x->state = ST_ATTACK;                                                                                                      /* start again; the wind-up is loaded anew */
}

static void grab_behind_link(obj *x, obj *p)
{
    if ((p->state & 0x7F) == 6 || (p->state & 0x7F) == 8 || (p->state & 0x7F) == ST_HOLD_BEHIND) {                             /* @AB30 6 and 8 cannot occur here */
        obj *victim = partner_of(p);
        u8 v = victim->state & 0x7F;
        if (v == ST_PARTNER_HIDDEN || v == ST_HELD_BEHIND) victim->state = ST_WALK;
    }
    p->state = ST_HELD_BEHIND; x->state = ST_HOLD_BEHIND;
    p->partner = adr(x); x->partner = adr(p);
    GRAPPLE(x) = 0; x->hits = 0;
}

static void enemy_attack_grab_behind(obj *x)   /* @AACD */
{
    static const u8 enemy_grab_behind_ok_tbl[11] = { 0,0xFF,0,0,0xFF,0xFF,0xFF,0xFF,0xFF,0,0xFF };                             /* @AB76 states 0, 2, 3, 9 */
    obj *p = target_of(x);
    if (!(x->state & 0x80)) state_begin(x);
    u8 s = p->state & 0x7F;
    if (target_dy_of(x) >= 4 || airborne(p) || s >= 0x0B || enemy_grab_behind_ok_tbl[s] || x->z != p->z) { x->state = ST_WALK; return; }
    far_heading_to_target_x(x);
    if (far_target_faces_enemy(x)) { x->state = ST_WALK; return; }
    far_ai_walk(x);                                                                                                            /* walks even when near enough */
    if (target_dx_of(x) < 0x14) grab_behind_link(x, p);                                                                        /* else again in the next call */
}

static void enemy_attack_grab_front(obj *x)   /* @AB8B type 3 only */
{
    static const u8 enemy_grab_front_ok_tbl[4] = { 0, 0, 0xFF, 0 };                                                            /* @AC0E */
    obj *p = target_of(x);
    if (!(x->state & 0x80)) state_begin(x);
    u8 s = p->state & 0x7F;
    if (target_dy_of(x) >= 4 || airborne(p) || s >= 4 || enemy_grab_front_ok_tbl[s]) { x->state = ST_WALK; return; }
    far_heading_to_target_x(x);
    if (!far_target_faces_enemy(x)) { x->state = ST_WALK; return; }
    u16 d = distance(x->x, p->x);
    if (d >= 0x20) { far_ai_walk(x); return; }                                                                                 /* @AC02 */
    if (d < 0x10) { x->state = ST_WALK; return; }
    x->state = ST_HOLD_FRONT; x->partner = adr(p);
    p->state = ST_PARTNER_HIDDEN; p->partner = adr(x);
}

/* The common course of both jumps. */
static void jump_start(obj *x, const anim *a, u8 preset)
{
    state_begin(x);
    far_ballistic_start(x, preset);
    show(x, a->pose); x->timer = a->frames;
    x->cond |= 0x40;
    x->f13 &= 0xBF;
}

static void jump_run(obj *x, const anim *a)
{
    if (--x->timer == 0) {
        if (x->step < 2) x->step++;                                                                                            /* entry 3 is never used */
        show(x, a[x->step].pose); x->timer = a[x->step].frames;
    }
    far_obj_move_collide(x);
    far_obj_move_commit(x);
    if (!on_floor()) return;
    if (!(col_floor & 0xF0) && col_surface >= 0x0A && col_surface < 0x0D) x->f13 |= 0x40;                                      /* stands on surface $0A-$0C */
    x->state = ST_GET_UP;
    x->on = (x->on & 0xF0) | 1;
    x->cond &= 0xBF;
}

static void enemy_attack_jump(obj *x)   /* @AC12 type 3 attack 2 */
{
    static const anim enemy_jump_anim_tbl[4] = { {0x17,8}, {0x18,8}, {0x18,8}, {0x18,8} };                                     /* @ACB7 */
    if (!(x->state & 0x80)) {
        bool touches = (F(x, 0x34) & 0x80);
        u8 kind = touches ? ptr(W(x, 0x35))->kind & 0x7F : 0;
        object_bullet_contact(x);                                                                                              /* a bullet sets state 1 ... */
        if (!touches || kind >= 0x0F) { x->state = ST_WALK; return; }                                                          /* @AC22 ... which is lost here. Carry of the CMPA in bank 5 */
        jump_start(x, enemy_jump_anim_tbl, 8);
        if (x->facing & LEFT) far_speed_x_negate(x);
    }
    jump_run(x, enemy_jump_anim_tbl);
}

static void enemy_jump_limit_speed(obj *x)   /* @AD62 */
{
    u8 d = target_dx_of(x);
    if (d >= 16) return;
    x->vx = d >= 8 ? x->vx >> 1 : 0;                                                                                           /* vx is still positive */
}

static void enemy_attack_jump_kick(obj *x)   /* @ACBF */
{
    static const anim enemy_jump_kick_anim_tbl[4] = { {0x17,2}, {0x18,2}, {0x19,8}, {0x19,8} };                                /* @AD5A */
    if (!(x->state & 0x80)) {
        jump_start(x, enemy_jump_kick_anim_tbl, 9);
        enemy_jump_limit_speed(x);
        if (x->facing & LEFT) far_speed_x_negate(x);
    }
    jump_run(x, enemy_jump_kick_anim_tbl);
}

static void enemy_attack_throw(obj *x)   /* @AD85 types 4-7 attack 1 */
{
    static const anim enemy_throw_anim_tbl[4] = { {0x34,4}, {0x35,4}, {0x36,4}, {0x37,4} };                                    /* @AE0B */
    obj *p = partner_of(x);
    if (!(x->state & 0x80)) {
        state_begin(x);
        show(x, enemy_throw_anim_tbl[0].pose); x->timer = enemy_throw_anim_tbl[0].frames;
        sound(0x98);
        drop_item(p);
    }
    if (--x->timer) return;
    if (++x->step >= 4) { x->state = ST_WALK; return; }
    show(x, enemy_throw_anim_tbl[x->step].pose); x->timer = enemy_throw_anim_tbl[x->step].frames;
    if (x->step != 3) return;
    x->step++;                                                                                                                 /* @ADEC the next timer end closes the attack */
    p->x = x->x + (x->facing & LEFT ? 16 : -16);                                                                               /* behind the thrower */
    p->state = ST_KNOCKED; p->react = 7;
    damage_partner(x, 4);
    p->facing = x->facing;
}

static void obj_attack_item_7(obj *x)   /* @AE1D also for a player with item code 7 */
{
    static const u8 obj_attack_item_7_pose_tbl[4] = { 0x30, 0x31, 0x32, 0x33 };                                                /* @AE73 */
    static const u8 obj_attack_item_7_time_tbl[4] = { 2, 2, 2, 3 };                                                            /* @AE77 by mission */
    u8 frames = obj_attack_item_7_time_tbl[mission] + is_player(x);
    if (!(x->state & 0x80)) {
        state_begin(x);
        show(x, obj_attack_item_7_pose_tbl[0]); x->timer = frames;
        sound(0x8D);
    }
    if (--x->timer) return;                                                                                                    /* @AE49 also entered from $99D9 */
    if (++x->step >= 4) { x->state = ST_WALK; return; }
    show(x, obj_attack_item_7_pose_tbl[x->step]); x->timer = frames;
}

static void enemy_big_attack3(obj *x)   /* @AE85 types 6 and 7 */
{
    static const u8 enemy_big_attack3_pose_tbl[3] = { 0x2C, 0x2D, 0x2E };                                                      /* @AECB */
    static const u8 enemy_big_attack3_time_tbl[4][3] = { {4,4,6}, {3,3,5}, {2,2,4}, {2,2,4} };                                 /* @AECE by mission */
    const u8 *frames = enemy_big_attack3_time_tbl[mission];
    if (!(x->state & 0x80)) { state_begin(x); show(x, enemy_big_attack3_pose_tbl[0]); x->timer = frames[0]; }
    if (--x->timer) return;
    if (++x->step >= 3) { x->state = ST_WALK; return; }
    show(x, enemy_big_attack3_pose_tbl[x->step]); x->timer = frames[x->step];
}

/* ================= walk-out at the end of a mission ================= */
typedef void (*exit_fn)(void);

static void stage_end_step_walk(void)   /* @AF16 */
{
    exit_step_begin();
    if (exit_players_walk()) exit_step_next();
}

static void stage_end_step_walk_scroll(void)   /* @AF37 */
{
    exit_step_begin();
    if (exit_players_walk()) { exit_step_next(); area_done = 1; }                                                              /* go to the next scroll area */
}

static void stage_end_step_text(void)   /* @AF22 */
{
    static const u8 stage_end_text_tbl[4] = { 0x11, 0x12, 0x13, 0x1A };                                                        /* @AF48 MISSION 2, 3, 4, INVADE THE ENEMYS BASE. */
    far_text_print(stage_end_text_tbl[mission == 2 && area_no ? 3 : mission]);
    stage_end_step_walk_scroll();
}

static void stage_end_step_leave(void)   /* @AF4C */
{
    exit_step_begin();
    if (!exit_players_walk()) return;
    if (mission != 2) { if (scroll_mode) return; }                                                                             /* wait until the scroll stops */
    else if (section == 0 && scroll_mode == 4) return;                                                                         /* scripted scroll still runs */
    player1.status = player2.status = 0;
    stage_end_phase = 0xFF;                                                                                                    /* script done */
    stage_end_ready = 0;
    if (mission == 2 && section == 0) { section++; far_text_print(0x9A); }                                                     /* b7 = erase */
    else { mission++; far_text_print(0x91); }                                                                                  /* all MISSION n texts have the same place */
}

static void stage_end_mission1(void)   /* @AEFF */
{
    static const exit_fn stage_end_m1_steps[3] = { stage_end_step_walk, stage_end_step_text, stage_end_step_leave };           /* @AF10 */
    pal_set_spr = 1;
    stage_end_m1_steps[stage_end_phase & 0x0F]();
}

static void stage_end_m2_text(void)   /* @AFAB */
{
    far_text_print(0x12);
    stage_end_step_walk_scroll();
}

static void stage_end_m2_lift_wait(void)   /* @AFB4 */
{
    exit_step_begin();
    if (!exit_players_walk() || !(scroll_script_flags & 0x80)) return;                                                         /* the view stands at the lift */
    lift_flags |= stage_end_ready & 3;                                                                                         /* who stands on it; both: it starts */
    exit_step_next();
}

static void stage_end_m2_lift_ride(void)   /* @AFD0 */
{
    if (player1.on & 0x80) far_draw_list_add(&player1);                                                                        /* drawn, not processed */
    if (player2.on & 0x80) far_draw_list_add(&player2);
    if (lift_flags & 0x04 && scroll_mode == 0) stage_end_phase++;                                                              /* arrived; the arrival flags are 0 since the last step */
}

static void stage_end_mission2(void)   /* @AF92 */
{
    static const exit_fn stage_end_m2_steps[6] = { stage_end_step_walk, stage_end_m2_text, stage_end_m2_lift_wait,             /* @AF9F */
                                                   stage_end_m2_lift_ride, stage_end_step_walk, stage_end_step_leave };
    stage_end_m2_steps[stage_end_phase & 0x0F]();
}

static void stage_end_mission3(void)   /* @AFF4 */
{
    static const exit_fn s0[4] = { stage_end_step_walk, stage_end_step_walk, stage_end_step_text, stage_end_step_leave };      /* @B00B */
    static const exit_fn s1[2] = { exit_m2_s1_step0, exit_m2_s1_step1 };                                                       /* @B013 */
    (section == 0 ? s0 : s1)[stage_end_phase & 0x0F]();
}

static void stage_end_update(void)   /* @AEE4 */
{
    static const exit_fn stage_end_missions[4] = { stage_end_mission1, stage_end_mission2, stage_end_mission3, exit_mission3 };/* @AEF7 */
    items_remove_behind();
    stage_end_missions[mission]();
}
