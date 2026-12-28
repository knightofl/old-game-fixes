/* Bank 5, $4000-$5FFE: choice and start of enemy attacks, walking pictures, placing players, grab from behind, scenery items (lift, doors, walls,
 * stone blocks, statues). The routines are called through the vectors at $4000-$40E6 and the stubs of the fixed ROM.
 * "frame" = one pass of the main loop. Enemies and items are updated on every second frame; such an update is a "call" here.
 * mission is the RAM value 0-3. */
#include "dd.h"
#pragma GCC diagnostic ignored "-Wparentheses"

/* ---- pointers and records ---- */
extern obj *ptr(u16 address);                               /* a 16 bit address of the 6809 */
extern u16 adr(const obj *o);
#define ENEMY(i) ((obj *)((u8 *)enemies + 0x55 * (i)))      /* enemy records have $55 bytes, item records $21 */
#define ITEM(i)  ((obj *)((u8 *)items + 0x21 * (i)))
#define STATE(o) ((o)->state & 0x3F)                        /* b7 = state is initialised */
#define STARTED 0x80
#define SIDE1(e) F(e, 0x13)                                 /* enemy: b0 player 1 is on the left, b1 at lower y, b5 = attack planned */
#define PLANNED 0x20
#define PLAN(o)  F(o, 0x1C)                                 /* planned move; the running one is ->attack */
#define COMBO(o) F(o, 0x1D)
#define CLIMB(o) F(o, 0x31)                                 /* b4, b3: on a ladder or fence */
#define ANIM(o)  F(o, 0x37)                                 /* 0 walk seen from the front, 1 from behind, 2-7 climb, 8, 9 step off */
#define PAUSE 0x40                                          /* ai_mode b6: refused by the dice, wait */
#define NEAREST(p) ptr(W(p, 0x3C))                          /* player: nearest enemy */
#define DIST_X(e, player) F(e, 0x3A + 2 * (player))         /* enemy: distance to player 0/1 across, +1 = in depth */
enum { IDLE = 0, HIT = 2, STUNNED = 3, GET_UP = 4, HOLD_FRONT = 6, ATTACK = 7, ATTACK2 = 8, HOLD_BEHIND = 9, HELD = 0x0A, HIDDEN = 0x0C };
enum { CODE_KNIFE = 1, CODE_BAT, CODE_BARREL, CODE_DYNAMITE, CODE_CRATE, CODE_BOULDER, CODE_WHIP };        /* ->weapon */
enum { FULL_ENERGY = 0x35, INVISIBLE = 0x7F };

extern u8 rng_0, rng_1, rng_2, rng_3, target_dx, target_dy, target_side, sound_latch, stage_flags, pal_set_spr;
extern obj *target_obj, *lift_item, *intro_prop;            /* target of the current enemy */
extern obj p1_marker, p2_marker, *enemy9;                   /* enemy9 = record 8, the boss */
extern u8 wall_break_req[2], wall_broken, wall_slot, trap_req[2], trap_slot, door_request, door_is_open, lift_door_ctl, lift_flags, gate_flags;
extern u8 loop_anim_spawned, ambusher_spawned, item_spawned, item12_spawned;
extern struct { u8 number; u8 distance; u8 unused; } trap_best[2];

extern bool far_target_faces_enemy(const obj *x);           /* the target looks towards enemy x */
extern void far_state_begin(obj *x);                        /* step = timer = 0, b7 of the state set */
extern void sound_play_b5(u8 command);
extern void hud_draw_lives(void);

typedef struct { u8 pose, time; } pic;
static u8 type_index(u8 type) { return type >= 0x22 ? type - 0x17 : type; }                 /* types $22, $23 are variants of 8, 9: $0B, $0C */
static u16 distance(u16 a, u16 b) { return (s16)(a - b) < 0 ? b - a : a - b; }
static bool in_play(const obj *o) { return (o->on & 0xC0) == 0xC0; }

/* ================================================== random numbers =================================================== */
u8 random_b5(void)   /* @b5:4DB3 */
{                                                           /* the same code as random at b0:45B1; the carry of the caller takes part */
    extern bool carry_in; bool c = carry_in; unsigned t;
    rng_0++; rng_2++;
    for (u8 i = 0; i < 4; i++) {                            /* @b5:4DBE  ROR rng_1, rng_2, rng_3 */
        bool o1 = rng_1 & 1; rng_1 = rng_1 >> 1 | c << 7;
        bool o2 = rng_2 & 1; rng_2 = rng_2 >> 1 | o1 << 7;
        bool o3 = rng_3 & 1; rng_3 = rng_3 >> 1 | o2 << 7; c = o3;
        if (!c) { t = rng_2 + rng_0; rng_2 = (u8)t; c = t >> 8; }
    }
    t = rng_1 + rng_3 + c; rng_3 = (u8)t;
    t = rng_3 + rng_2 + (t >> 8);
    return (u8)t;
}

/* Yes with a chance of (n + 1) / 8, n = min(level + difficulty, limit). In the ROM: level in tmp1, limit in tmp0, a table of 8 x 8 bytes (b5:5237). */
bool chance_roll(u8 level, u8 limit)   /* @b5:5217 */
{
    u8 n = (u8)(level + difficulty); if (n >= limit) n = limit;
    return (random_b5() & 7) >= 7 - n;
}

/* ============================================= choosing an enemy attack ============================================== */
extern const u8 *const attack_set_tbl[11];                  /* @b5:4121 by type: 4 missions x 8 random columns; always min(mission, 2) */
extern const u8 *const *const attack_move_tbl[11];          /* @b5:44F7 by type, set -> 5 rows of 16 bytes, columns 0-7 used -> move */

static u8 enemy_attack_set(const obj *x)   /* @b5:4100 */
{
    return attack_set_tbl[type_index(x->type) - 2][8 * mission + (random_b5() & 7)];
}

/* Row by the state of the target; row 1 is for an otherwise free target that looks away. */
static const u8 attack_row_by_state[0x15] = {               /* @b5:44E2 */
    [STUNNED] = 0x40, [HOLD_FRONT] = 0x20, [ATTACK2] = 0x20, [HOLD_BEHIND] = 0x30, [HELD] = 0x30 };

/* Types 4-7 with empty hands: only a target on the same floor that stands, was hit or is stunned can be seized, else they punch. */
static void attack_drop_if_unreachable(obj *x)   /* @b5:438E */
{
    if (x->weapon || x->type < 4 || x->type >= 8) return;
    u8 s = STATE(target_obj);
    if (x->z != target_obj->z || s >= 4 || s == 1) PLAN(x) = 0;
}

static void attack_weapon_light(obj *x)   /* @b5:42CE  bat and whip: moves become the swing of the type */
{
    static const u8 one[13][2] = {                          /* @b5:4351 by type: move -> replacement */
        {0xFF}, {0xFF}, {0xFF}, {0x0B, 0}, {0xFF}, {0xFF}, {0xFF}, {0xFF}, {5, 0}, {4, 0}, {0xFF}, {5, 0}, {4, 0} };
    static const u8 rows[6][6] = {                          /* @b5:432D up to two moves, $FF, their replacements, $FF */
        {0x00, 0x0F, 0xFF, 4, 4, 0xFF}, {0, 4, 0xFF, 2, 2, 0xFF}, {0, 0xFF, 0xFF, 1, 0xFF, 0xFF},
        {0, 0xFF, 0xFF, 1, 0xFF, 0xFF}, {0, 0xFF, 0xFF, 2, 0xFF, 0xFF}, {0, 0xFF, 0xFF, 1, 0xFF, 0xFF} };
    u8 t = type_index(x->type);
    if (one[t][0] == PLAN(x)) PLAN(x) = one[t][1];
    if (x->type == 3 && PLAN(x) == 0x0A) PLAN(x) = 3;       /* @b5:42E8 never needed: type 3 never carries anything */
    if (t == 2 || t >= 4 && t <= 7) return;                 /* @b5:4307 */
    const u8 *row = rows[t == 3 ? 0 : t - 7];
    for (u8 i = 0; row[i] != 0xFF; i++)                     /* @b5:431C sees the result of the first table: 5 -> 0 -> 2 for type 8 */
        if (row[i] == PLAN(x)) { PLAN(x) = row[i + 3]; return; }
}

static void attack_weapon_heavy(obj *x)   /* @b5:436B  barrel, crate, boulder: throw it */
{
    static const u8 move[11] = { 0xFF, 0x0C, 3, 3, 4, 4, 0xFF, 3, 0xFF, 0xFF, 3 };          /* @b5:4383 by type - 2, $FF = keep */
    u8 m = move[type_index(x->type) - 2];
    if (m != 0xFF) PLAN(x) = m;
}

static void attack_adapt_to_weapon(obj *x)   /* @b5:42B1 */
{
    switch (x->weapon) {
    case CODE_BAT: case CODE_WHIP: attack_weapon_light(x); break;
    case CODE_BARREL: case CODE_CRATE: case CODE_BOULDER: attack_weapon_heavy(x); break;
    default: break;                                         /* nothing, knife, dynamite: keep the move */
    }
}

/* The last boss answers attack 8 of his target with attack 3, chance 3 in 4. Also called on its own in every update in mission 3. */
void enemy_type2_counter(obj *x)   /* @b5:43C3 */
{
    if (x->type != 2 || x->cond & 0x40 || STATE(x) != IDLE) return;
    if (STATE(target_obj) != ATTACK || target_obj->attack != 8) return;
    if ((random_b5() & 3) == 0) return;                     /* a second test for "in the air" and "already attack 3" never applies */
    x->state = ATTACK; x->attack = 3;
    if (!far_target_faces_enemy(x)) x->facing |= 0x80;      /* @b5:4415 always left, wherever the target is */
}

static void enemy_attack_choose(obj *x, u8 set)   /* @b5:4257 */
{
    const u8 *moves = attack_move_tbl[type_index(x->type) - 2][set];
    u8 row = attack_row_by_state[STATE(target_obj)];
    if (row == 0 && !far_target_faces_enemy(x)) row = 0x10;
    PLAN(x) = moves[row | random_b5() & 7];
    attack_drop_if_unreachable(x);
    attack_adapt_to_weapon(x);
    enemy_type2_counter(x);
    SIDE1(x) |= PLANNED;                                    /* started by enemy_attack_execute */
}

/* Shall enemy x plan an attack? Called in every update of AI mode 0. */
void enemy_attack_plan(obj *x)   /* @b5:510F */
{
    static const u8 chance[2][6] = {                        /* @b5:51D5 11 rows in the ROM, only two different ones */
        { 6, 4, 5, 6, 5, 7 },                               /* types 2-7. Columns: target looks here, looks away, holds from behind, */
        { 4, 4, 4, 4, 4, 5 } };                             /* types 8 and up.     is held, holds in front, stunned */
    if (SIDE1(x) & PLANNED) return;
    if (x->ai_mode & PAUSE) {                               /* @b5:51C3 refused before */
        if ((frame_count & 0x0E) == 0) x->ai_mode &= ~PAUSE;
        return;
    }
    if (target_dy >= 0x1C || target_dx >= 0x3C) return;
    u8 column; bool faces = far_target_faces_enemy(x);
    switch (STATE(target_obj)) {
    case HOLD_BEHIND:            if (faces) return; column = 2; break;
    case HELD:                   if (!faces) return; column = 3; break;    /* only at its open front */
    case HOLD_FRONT: case ATTACK2: if (faces) return; column = 4; break;
    case STUNNED:                column = 5; break;
    default:                     column = faces ? 0 : 1; break;
    }
    if (chance_roll(chance[type_index(x->type) >= 8][column], 7)) enemy_attack_choose(x, enemy_attack_set(x));   /* @b5:51AC */
    else x->ai_mode |= PAUSE;
}

/* ============================================ starting the planned attack ============================================ */
static const u8 attack_state_row[0x15] = {                  /* @b5:4EF8 by state of the target, $FF = leave it alone */
    0, 0xFF, 0, 2, 0xFF, 0xFF, 3, 0, 3, 3, 4, 0xFF, 0xFF, 0, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 5, 5 };
extern const u8 attack_climber_move[11][2][6];              /* @b5:4F0D type - 2, target less than $10 / $10 and more higher, item code 0-5 -> move.
                                                             * Codes 6 and 7 read the next row; type $23 with code 6 gets $4F, see bugs/b5a.md */
extern const u8 *const *const enemy_attack_reach_tbl[11];   /* @b5:4F91 type - 2, row -> reach by move; $20 for every move that is used in play */

/* true = attack started */
bool enemy_attack_execute(obj *x)   /* @b5:4DD9 */
{
    obj *t = target_obj;
    if (!(SIDE1(x) & PLANNED)) return false;
    if (x->y >= 0x60 && x->x >= 0x1760 && x->x < 0x18F0) return false;     /* beside the statue walk of mission 3; the mission is not tested */
    if (target_dy >= 4 && (!(CLIMB(t) & 0x18) || target_dy >= 8)) return false;
    if (target_dx < 0x10) return false;                     /* too close */
    u8 row = attack_state_row[STATE(t)];
    if (row & 0x80) goto drop;
    s16 higher = (s16)(t->z - x->z);
    if (higher < 0) return false;                           /* @b5:4E35 */
    if (CLIMB(x) & 0x18) goto drop;
    u8 index = type_index(x->type) - 2;
    if (CLIMB(t) & 0x18) {                                  /* @b5:4E4B target on a ladder: another move by its height */
        if (higher >= 0x70) return false;
        PLAN(x) = (&attack_climber_move[index][higher >= 0x10][0])[x->weapon];
    }
    if (row == 0 && !far_target_faces_enemy(x)) row = 1;    /* @b5:4E96 */
    u8 dx = DIST_X(x, x->hitflags & 0x40 ? 1 : 0), move = PLAN(x);
    if (dx >= enemy_attack_reach_tbl[index][row][(s8)move]) return false;

    x->attack = move;                                       /* @b5:4EBB */
    if (move == 1 && x->type >= 4 && x->type < 8) {         /* seizes the target to throw it */
        t->state = HIDDEN;                                  /* drawn together with the holder */
        t->partner = adr(x); x->partner = adr(t);
    }
    x->state = ATTACK;
    SIDE1(x) &= ~PLANNED;
    return true;
drop:
    SIDE1(x) &= ~PLANNED;                                   /* @b5:4EEA */
    return false;
}

/* Left-over code without a caller: types 3 and $0A strike backwards. @b5:4421 (attack 4, reach $20) and @b5:4458 (type 3, attack $13, reach $14) */
static bool player_close_behind(const obj *x, bool short_reach)   /* @b5:448B */
{
    u8 player;
    if (player1.on & 0x80 && x->facing == (SIDE1(x) & 1 ? 0x00 : 0x80)) player = 0;         /* turned away from player 1 */
    else if (player2.on & 0x80 && x->facing == (x->hitflags & 1 ? 0x00 : 0x80)) player = 1;
    else return false;
    return F(x, 0x3B + 2 * player) < 4 && DIST_X(x, player) < (short_reach ? 0x14 : 0x20);
}

/* ================================================= walking pictures ================================================== */
typedef struct { u8 count; pic p[4]; } sequence;
static const sequence walk_front = { 4, {{4, 4}, {5, 4}, {6, 4}, {7, 4}} },              /* @b5:52E5 */
    walk_back = { 4, {{0, 4}, {1, 4}, {2, 4}, {3, 4}} },                                 /* @b5:52EE */
    ladder_up = { 4, {{0x22, 4}, {0x23, 4}, {0x24, 4}, {0x25, 4}} },                     /* @b5:52F7 */
    ladder_down = { 4, {{0x25, 10}, {0x24, 10}, {0x23, 10}, {0x22, 10}} },               /* @b5:5300 */
    fence_right = { 3, {{0x27, 4}, {0x28, 4}, {0x29, 4}} }, fence_left = { 3, {{0x29, 4}, {0x28, 4}, {0x27, 4}} },
    step_off = { 2, {{0x26, 8}, {0x26, 8}} };
static const sequence *const walk_seq_tbl[10] = {           /* @b5:52D1 by ANIM */
    &walk_front, &walk_back, &ladder_up, &ladder_down, &ladder_up, &ladder_down, &fence_right, &fence_left, &step_off, &step_off };

/* One call per update of the object. A picture stays for time + 1 calls. */
void walk_animate(obj *x)   /* @b5:5277 */
{
    if ((x->pose & 0x7F) == INVISIBLE) return;
    const sequence *q = walk_seq_tbl[ANIM(x)];
    if ((s8)--x->timer >= 0) return;
    if (CLIMB(x) & 0x18 || x->speed) x->step++;             /* a standing object shows the same picture again */
    if (x->step >= q->count) x->step = 0;
    x->pose = q->p[x->step].pose | x->facing;
    if (ANIM(x) < 2 && (x->weapon == CODE_BARREL || x->weapon == CODE_CRATE || x->weapon == CODE_BOULDER))
        x->pose += 0x4A;                                    /* arms up */
    x->timer = q->p[x->step].time;
}

/* ================================================== placing players ================================================== */
/* No caller. When only player 2 has joined, x is not set in the original. */
static void player_place_start_pos(obj *x, u8 m)   /* @b5:5345 */
{
    static const u16 pos[2][2][3] = {                       /* @b5:5379 mission 0 / 3, player, x y z */
        {{0x0070, 0x0120, 0x0100}, {0x0090, 0x0120, 0x0100}}, {{0x0110, 0x0120, 0x0100}, {0x0108, 0x0120, 0x0100}} };
    const u16 *p = pos[m & 1][x != &player1];
    x->x = p[0]; x->y = p[1]; x->z = p[2];
    x->on |= 0xC0; x->energy = FULL_ENERGY; x->state = IDLE; ANIM(x) = 1;
}

void players_place_start(void)   /* @b5:5321 */
{
    if (mission != 0 && mission != 3) return;
    if (player_mask & 1) player_place_start_pos(&player1, mission);
    if (player_mask & 2) player_place_start_pos(&player2, mission);
}

/* Upper limit for z, and end of a life outside the picture. Heights count upwards, cam_y is the lower edge. */
void player_leave_screen(obj *x)   /* @b5:5391 */
{
    u16 top = cam_y + 0xFF, left = cam_x - 0x20;
    if ((u16)(x->y + x->z) > top) x->z = top - x->y;
    if (left & 0x8000) return;                              /* the first 32 pixels of the world: no tests at all */
    if (x->x <= left || x->x > (u16)(left + 0x140) || (u16)(x->y + x->z + 0x28) < cam_y) {
        x->on = 0; x->status |= 0x80;                       /* @b5:53CA life lost */
    }
}

static void at_middle(obj *x) { x->x = cam_x + 0x80; }
static void set_yz(obj *x, const u16 yz[2]) { x->y = yz[0]; x->z = yz[1]; }

static void player_respawn_m0(obj *x)   /* @b5:543D */
{
    at_middle(x); if (x->x >= 0x400) x->x = 0x440;
    x->z = 0x100; x->y = 0x120;
}

static void player_respawn_m1(obj *x)   /* @b5:5458 */
{
    static const u16 yz[7][2] = { {0x13C, 0x100}, {0x147, 0x130}, {0x144, 0x160}, {0x144, 0x174}, {0x144, 0x1A4}, {0x130, 0x1C0}, {0x13F, 0x240} };
    u8 i = cam_x < 0x540 ? 0 : cam_x < 0x5AC ? 1 : cam_x < 0x609 ? 2 : cam_x < 0x658 ? 3 : cam_x < 0x684 ? 4 : cam_y < 0x2F0 ? 5 : 6;
    at_middle(x);
    if (x->x >= 0x705 && x->x < 0x726) x->x = 0x726;        /* @b5:54A1 two places without floor */
    else if (x->x >= 0x795) x->x = 0x815;
    set_yz(x, yz[i]);
}

static void player_respawn_m2(obj *x)   /* @b5:54E6 */
{
    static const u16 yz[5][2] = { {0x0BC, 0x100}, {0x0A5, 0x100}, {0x0C9, 0x100}, {0x0D5, 0x090}, {0x0F5, 0x130} };
    u8 i = cam_x < 0xDB6 ? 0 : cam_x < 0x1010 ? 1 : cam_x < 0x10C5 ? 2 : cam_x < 0x1202 || cam_x < 0x12D2 && cam_y < 0x160 ? 3 : 4;
    at_middle(x);
    if (cam_x >= 0xC30) {                                   /* @b5:552B */
        if (cam_x < 0xC80) x->x = 0xCB0;                    /* left of the gap */
        else if (cam_x < 0xCB4) x->x = 0xD34;               /* right of it */
        else if (x->x > 0x1430) x->x = 0x1430;              /* end of the way */
    }
    set_yz(x, yz[i]);
}

static void player_respawn_m3(obj *x)   /* @b5:5576 */
{
    static const u16 yz[2][2] = { {0x038, 0x100}, {0x055, 0x100} };                      /* statue walk, hall */
    at_middle(x); set_yz(x, yz[cam_x >= 0x1870]);
}

void player_respawn_place(obj *x)   /* @b5:53D6 */
{
    hud_draw_lives();
    x->on |= 0x81;                                          /* b6 comes back after 64 frames ($8B12); he blinks until then */
    x->state = GET_UP; F(x, 0x2C) = 0x40; x->energy = FULL_ENERGY;
    x->f13 = x->hitflags = x->cond = x->hold = 0;
    if (x->weapon) {                                        /* @b5:53FF normally dropped before; the counter of the kind is not reduced */
        obj *it = ptr(x->item);
        it->on = 0; it->holder = 0; x->hold = 0; x->weapon = 0; x->item = 0;
    }
    if (x == &player1) { p1_marker.on = 0x80; x->type = 0; }                             /* "1P" / "2P" above the head */
    else               { p2_marker.on = 0x80; x->type = 1; }
    static void (*const by_mission[4])(obj *) = { player_respawn_m0, player_respawn_m1, player_respawn_m2, player_respawn_m3 };   /* @b5:5435 */
    by_mission[mission](x);
}

/* ============================================= player: grab, finishing blow ========================================== */
static bool grab_try(obj *x, obj *u)   /* @b5:55D4 */
{
    static const bool can_be_held[13] = { [3] = true, [8] = true, [9] = true, [0x0B] = true, [0x0C] = true };               /* @b5:56EF */
    u8 mine = STATE(x), its = STATE(u);
    if (mine != IDLE && mine != ATTACK || !in_play(u)) return false;
    if (u->type < 2 || !can_be_held[type_index(u->type)]) return false;                  /* players never: the second call below always fails */
    if (its != IDLE && its != HIT && its != STUNNED && its != HOLD_BEHIND) return false;
    if (u->z != x->z || distance(u->y, x->y) >= 6 || distance(u->x, x->x) >= 0x10) return false;
    u8 side = (s16)(u->x - x->x) < 0 ? 0x80 : 0;
    if (x->facing != u->facing || x->facing != side) return false;                       /* x stands behind the back of u */
    if (its == HOLD_BEHIND) {                               /* @b5:5668 u lets go of the other player */
        obj *p = ptr(u->partner); p->state = IDLE; p->hold &= 0xF9;
    }
    x->state = HOLD_BEHIND; u->state = HELD;                /* @b5:5679 */
    u->partner = adr(x); x->partner = adr(u);
    return true;
}

void player_grab_from_behind(obj *x)   /* @b5:55A9 */
{
    if ((player_mask & 3) != 3) return;                     /* two player game only */
    if (adr(NEAREST(x)) >= 0x045E && grab_try(x, NEAREST(x))) return;
    grab_try(x, cur_player & 1 ? &player1 : &player2);      /* @b5:55CF never succeeds */
}

/* Attack 0 at a stunned enemy closer than 8 pixels becomes attack 7. */
void player_finish_stunned(obj *x)   /* @b5:56A5 */
{
    obj *e = NEAREST(x);
    if (!in_play(x) || adr(e) < 0x045E || STATE(e) != STUNNED) return;
    if (DIST_X(e, cur_player) >= 8 || x->attack != 0) return;                            /* a test against $20 before it is useless */
    x->state = ATTACK; PLAN(x) = 7; x->attack = 7; COMBO(x) = 0;
}

/* =========================================== creating scenery items ================================================== */
typedef struct { u16 x, y, z; u8 type, kind; } item_def;    /* type = picture set (+1), kind = +$17 */
typedef struct { u16 cam; item_def item; } item_at;         /* created when cam_x is past cam */

static obj *item_find_free(void)   /* @b5:5807 */
{
    for (u8 i = 0; i < 16; i++) if (!(ITEM(i)->on & 0x80)) return ITEM(i);
    return NULL;                                            /* all callers try again in the next frame */
}

static void item_init(obj *x, const item_def *d)   /* @b5:5BDF */
{
    x->x = d->x; x->y = d->y; x->z = d->z; x->type = d->type; x->kind = d->kind;
    x->on |= 0x80; x->state = 0;
}

/* Kind $0A. The request comes from bank 0 together with the enemy who steps through the hole. */
static void wall_break_spawn(void)   /* @b5:5880 */
{
    static const item_def walls[6] = {                      /* @b5:58D0 0, 1 mission 0 (0 is never requested), 2-5 mission 3 */
        {0x0255, 0x146, 0x178, 0x1E, 0x0A}, {0x02E5, 0x140, 0x100, 0x1E, 0x0A}, {0x1938, 0x054, 0x10B, 0x1E, 0x0A},
        {0x1968, 0x054, 0x10B, 0x1E, 0x0A}, {0x1998, 0x054, 0x10B, 0x1E, 0x0A}, {0x19C8, 0x054, 0x10B, 0x1E, 0x0A} };
    obj *x; u8 *req = &wall_break_req[wall_slot];
    if (mission != 0 && mission != 3 || !(x = item_find_free()) || !(*req & 0x80)) return;
    *req = *req & 0x7F | 0x40;                              /* requested -> running */
    x->attack = *req & 0x0F;                                /* wall number */
    item_init(x, &walls[x->attack]);
    x->step = 0; x->pose = 0; x->timer = 4;
    sound_play_b5(0x87);
}

/* Mission 3: 18 stone blocks in the wall of the first corridor, three groups of 6: x, y, z, type $1B, kind $0B. x $15E7-$1707. */
extern const item_def trap_items[18];                       /* @b5:594B */

/* Once per frame: ask for the nearest block on the left of cur_player. */
void trap_choose(void)   /* @b5:5709 */
{
    obj *p = cur_player ? &player2 : &player1;
    if (mission != 3 || frame_count & 0x1E) return;         /* every 32 frames for each player */
    if (chance_roll(4, 7)) return;                          /* @b5:5725 sense reversed: a block with 3, 2, 1, 0 in 8 for difficulty 0-3 */
    u8 best = 0xFF, best_distance = 0xFF;                   /* kept in trap_best */
    if (!in_play(p) || p->x >= 0x1758 || p->x < 0x15DE) return;
    u8 number = 6 * (p->x < 0x164C ? 0 : p->x < 0x16C8 ? 1 : 2);
    for (u8 i = 0; i < 6; i++, number++) {                  /* @b5:5786 */
        if (trap_items[number].x >= p->x) continue;
        u16 d = p->x - trap_items[number].x;
        if (d < 0xE0 && d <= best_distance) { best = number; best_distance = (u8)d; }
    }
    if (best == 0xFF) return;                               /* @b5:57C5 */
    for (u8 i = 0; i < 2; i++) if (trap_req[i] & 0xC0 && (trap_req[i] & 0x1F) == best) return;       /* already out */
    if (!(trap_req[cur_player] & 0xC0)) trap_req[cur_player] |= 0x80 | best;                       /* @b5:57F7 */
}

static void trap_spawn(void)   /* @b5:5900 */
{
    obj *x; u8 *req = &trap_req[trap_slot];
    if (mission != 3 || !(*req & 0x80) || !(x = item_find_free())) return;
    *req = *req & 0x1F | 0x40;
    x->attack = *req & 0x1F;
    item_init(x, &trap_items[x->attack]);
    x->pose = 2; x->timer = 2; x->step = 0; x->facing = 0;
    sound_play_b5(0x8B);
}

static const pic door_steps[2] = { {0, 4}, {1, 4} };        /* @b5:5EB0 closed, half open */

/* door_request: b7 open, b6 close, b5 accepted, b3-0 door */
static void door_spawn(void)   /* @b5:59DB */
{
    static const item_def doors[2] = { {0x0236, 0x140, 0x0FF, 0x19, 0x0C}, {0x09B7, 0x0DF, 0x100, 0x19, 0x0C} };           /* @b5:5A34 missions 0, 2 */
    obj *x; bool open = door_request & 0x80;
    if (!(door_request & 0xC0) || !(x = item_find_free())) return;
    if (open) x->hold &= 0x7F; else x->hold |= 0x80;        /* b7 = closing */
    x->step = open ? 0 : 1;
    x->pose = door_steps[x->step].pose; x->timer = door_steps[x->step].time;
    door_request = door_request & 0x0F;
    item_init(x, &doors[door_request]);
    door_request |= 0x20;
}

static void lift_door_spawn(void)   /* @b5:5A44  mission 1 */
{
    static const item_def door = { 0x07E7, 0x13E, 0x1C3, 0x1C, 0x0D };                   /* @b5:5A85 */
    obj *x;
    if (mission != 1 || !area_no || cam_x < 0x680 || item_spawned & 0x08 || !(x = item_find_free())) return;
    x->step = 0; item_init(x, &door); x->pose = 0; x->timer = 4;
    item_spawned |= 0x08;
}

static void lift_spawn(void)   /* @b5:5A8D  mission 1 */
{
    static const item_def lift = { 0x084D, 0x102, 0x100, 0x14, 0x01 };                   /* @b5:5ABC */
    obj *x;
    if (mission != 1 || !area_no || lift_flags & 0x80 || !(x = item_find_free())) return;
    lift_flags |= 0x80; lift_item = x;
    item_init(x, &lift); x->pose = 0; x->state = 0;
}

static void loop_anim_spawn(void)   /* @b5:5AC4  mission 1: roller of the conveyor belt */
{
    static const item_def roller = { 0x083F, 0x124, 0x1C3, 0x15, 0x02 };                 /* @b5:5AFE */
    obj *x;
    if (mission != 1 || !area_no || loop_anim_spawned & 0x80 || cam_x < 0x580 || !(x = item_find_free())) return;
    loop_anim_spawned |= 0x80;
    item_init(x, &roller); x->pose = 0; x->step = x->timer = x->state = 0;
}

static void ambusher_spawn(void)   /* @b5:5B06  mission 3: statues with spears */
{
    static const item_at statues[3] = {                     /* @b5:5B6D */
        {0x1660, {0x1768, 0x035, 0x17A, 0x17, 0x09}}, {0x1700, {0x1808, 0x035, 0x17A, 0x17, 0x09}}, {0x1780, {0x18A8, 0x035, 0x17A, 0x17, 0x09}} };
    static const u8 facing[3] = { 0x00, 0x80, 0x00 };       /* @b5:5B67 */
    obj *x; u8 done = ambusher_spawned & 7;
    if (mission != 3 || cam_x < 0x1610 || done == 7) return;
    u8 n = !(done & 1) ? 0 : !(done & 2) ? 1 : 2;
    if (statues[n].cam >= cam_x || !(x = item_find_free())) return;
    item_init(x, &statues[n].item);
    x->state = 0; x->facing = x->pose = facing[n];
    ambusher_spawned |= 1 << n;
}

static void item11_spawn(void)   /* @b5:5B8B  mission 2: two planks at the bridge */
{
    static const item_at things[2] = { {0x0B31, {0x0C51, 0x0B0, 0x108, 0x16, 0x11}}, {0x0C47, {0x0D67, 0x0B0, 0x108, 0x16, 0x11}} };   /* @b5:5BCB */
    obj *x;
    if (mission != 2 || (item_spawned & 0xC0) == 0xC0) return;
    u8 n = item_spawned >> 7;
    if (cam_x < things[n].cam || !(x = item_find_free())) return;
    item_init(x, &things[n].item); x->pose = 3;
    item_spawned |= n ? 0x40 : 0x80;
}

static void item12_spawn(void)   /* @b5:5C01  mission 3: stone pillars at the niche of the boss */
{
    static const item_at things[2] = { {0x1A00, {0x1B00, 0x0B0, 0x120, 0x1A, 0x12}}, {0x1A00, {0x1B50, 0x0B0, 0x120, 0x1A, 0x12}} };   /* @b5:5C55 */
    obj *x;
    if (mission != 3 || (item12_spawned & 3) == 3) return;
    u8 n = item12_spawned & 1;
    if (things[n].cam >= cam_x || !(x = item_find_free())) return;
    item_init(x, &things[n].item); x->pose = n ? 0 : 1;     /* @b5:5C4C */
    item12_spawned |= 1 << n;
}

/* The last boss on his seat. The entry walk (b1:5591) frees the picture and shows the real enemy. */
static void boss_stand_in_spawn(void)   /* @b5:5C69 */
{
    static const item_def seat = { 0x1B8A, 0x0E0, 0x150, 0x02, 0x13 };                   /* @b5:5C94 */
    obj *x;
    if (item_spawned & 0x10 || cam_x < 0x1A70 || !(x = item_find_free())) return;
    item_spawned |= 0x10;
    item_init(x, &seat); x->pose = 0x5C; intro_prop = x;
}

/* Once per frame from $838E */
void stage_items_update(void)   /* @b5:5829 */
{
    switch (mission) {
    case 0: case 3:
        wall_slot = 0; wall_break_spawn(); wall_slot++; wall_break_spawn();
        door_spawn();                                       /* no door is ever requested in mission 3 */
        if (mission == 0) break;
        trap_slot = 0; trap_spawn(); trap_slot++; trap_spawn();
        ambusher_spawn(); item12_spawn(); boss_stand_in_spawn();
        break;
    case 1: lift_door_spawn(); lift_spawn(); loop_anim_spawn(); break;
    case 2: door_spawn(); item11_spawn(); break;
    }
}

/* ================================= handlers of the scenery items, one call every second frame ======================== */
/* Kind 1, lift of mission 1: brings the boss up, takes the players down. */
static bool state_first(obj *x) { bool first = !(x->state & STARTED); x->state |= STARTED; return first; }

static void lift_wait_call(obj *x)   /* @b5:5CB2 */ { if (gate_flags & 4) x->state = 1; }       /* the waves of enemies are over */

static void lift_go_up(obj *x)   /* @b5:5CBF */
{
    obj *boss = ENEMY(8);
    boss->pose = 0x83; boss->facing = 0x80;
    if (state_first(x)) sound_latch = 0x10;                 /* sent also in attract mode */
    x->z += 2;
    if (x->z >= 0x1C0) { x->z = 0x1C0; x->state = 2; boss->on |= 0x40; }                 /* the boss may act now */
    boss->on |= 0x81;
    boss->x = x->x; boss->y = x->y - 4; boss->z = x->z;
    if (x->state == 2) sound_latch = 0xFE;                  /* after a short wait loop: effect off */
}

static void lift_wait_players(obj *x)   /* @b5:5D2D */
{
    if (state_first(x)) sound_play_b5(0x03);                /* after a short wait loop */
    if ((lift_flags & 3) == 3) x->state = 3;                /* both players on the lift, set at $AFC6 */
}

static void lift_go_down(obj *x)   /* @b5:5D50 */
{
    if (state_first(x)) sound_play_b5(0x10);
    x->z -= 2;
    if (x->z < 0x100) {
        x->z = 0x100; x->state = 4; lift_flags |= 4;        /* the walk-out goes on */
        sound_play_b5(0xFE); pal_set_spr = 2;
    }
    player1.z = player2.z = x->z;
}

static void lift_free(obj *x)   /* @b5:5D90 */
{
    if ((u16)(x->x + 0x40) < cam_x) { x->on = 0; lift_flags = 0; lift_item = NULL; }
}

void item_lift(obj *x)   /* @b5:5C9C */
{
    static void (*const by_state[5])(obj *) = { lift_wait_call, lift_go_up, lift_wait_players, lift_go_down, lift_free };
    by_state[x->state & 0x7F](x);
}

void item_loop_anim(obj *x)   /* @b5:5DA6  kind 2, roller of the belt */
{
    if (!(x->state & STARTED)) far_state_begin(x);
    x->pose = x->step;                                      /* pictures 0-2 */
    if (++x->timer >= 8 && ++x->step >= 3) x->step = 0;     /* @b5:5DB9 timer never cleared, see bugs/b5a.md */
    if (mission != 1) x->on = 0;
}

void item_wall_break(obj *x)   /* @b5:5DDD  kind $0A */
{
    static const u8 bit[6] = { 1, 2, 1, 2, 4, 8 };          /* @b5:5E1D by wall number */
    if (--x->timer) return;
    if (++x->step < 4) { x->pose = x->step; x->timer = 4; return; }
    u8 n = wall_break_req[0] & 0x0F;                        /* @b5:5DFD slot 0 also when the wall belongs to slot 1, see bugs/b5a.md */
    wall_break_req[0] = n;
    wall_broken |= bit[n];
    x->on = 0;
}

void item_trap(obj *x)   /* @b5:5E27  kind $0B, stone block */
{
    static const pic steps[11] = {                          /* @b5:5E5B */
        {2, 4}, {3, 4}, {4, 4}, {5, 4}, {6, 2}, {5, 2}, {4, 2}, {3, 2}, {2, 2}, {INVISIBLE, 2}, {INVISIBLE, 2} };
    if (--x->timer) return;
    if (++x->step >= 11) {
        x->on = 0;
        trap_req[(trap_req[0] & 0x1F) != x->attack] = 0;    /* @b5:5E40 an empty slot 0 passes for block 0: slot 1 then stays busy */
        return;
    }
    x->pose = steps[x->step].pose; x->timer = steps[x->step].time;
}

void item_door(obj *x)   /* @b5:5E71  kind $0C */
{
    if (--x->timer) return;
    bool closing = x->hold & 0x80;
    if (closing ? (s8)--x->step < 0 : ++x->step >= 2) { x->on = 0; door_is_open = !closing; return; }
    x->pose = door_steps[x->step].pose; x->timer = door_steps[x->step].time;             /* @b5:5E9D */
}

/* Kind $0D. lift_door_ctl: b7 open, b5 moving, b4 open it, b3 close it, b2-0 floor lamps */
void item_lift_door(obj *x)   /* @b5:5EB4 */
{
    static const u8 pose[5] = { 0, 1, 2, 3, INVISIBLE };    /* @b5:5F36 */
    if (!(lift_door_ctl & 0x20)) {
        if (!(lift_door_ctl & 0x18)) return;
        if (lift_door_ctl & 0x10) x->hold &= 0x7F; else x->hold |= 0x80;                 /* b7 = closing */
        lift_door_ctl = lift_door_ctl & 0xC7 | 0x20;
        sound_play_b5(0x11);
    }
    if (--x->timer) return;                                 /* @b5:5EEC */
    if (!(x->hold & 0x80)) {
        if (x->step != 4 && ++x->step >= 4) lift_door_ctl = lift_door_ctl & 7 | 0x80;    /* open */
    } else if (x->step != 0 && --x->step == 0) lift_door_ctl &= 7;                       /* closed */
    x->pose = pose[x->step]; x->timer = 4;
}

/* Kind 9: statue with a spear */
static bool statue_sees(const obj *x, const obj *p)
{
    u8 side = (s16)(x->x - p->x) < 0 ? 0x80 : 0;            /* $80 = player on the right */
    return p->on & 0x80 && x->facing == side && distance(x->x, p->x) < 0x80;
}

static void ambusher_wait(obj *x)   /* @b5:5F4C */
{
    if (cam_x < 0x163E || cam_x >= 0x1872) return;
    if (!statue_sees(x, &player1) && !statue_sees(x, &player2)) return;
    if ((random_b5() & 0x1B) == 0) x->state = 1;            /* 1 in 16 */
}

static void ambusher_strike(obj *x)   /* @b5:5FBF */
{
    static const pic steps[4] = { {0, 4}, {1, 4}, {2, 4}, {0, 4} };                      /* @b5:5FF7 */
    if (!(x->state & STARTED)) { far_state_begin(x); x->pose = steps[0].pose | x->facing; x->timer = steps[0].time; }
    if (--x->timer) return;
    if (++x->step >= 4) { x->state = 0; return; }
    x->pose = steps[x->step].pose | x->facing; x->timer = steps[x->step].time;
}

void item_ambusher(obj *x)   /* @b5:5F3B */ { if (x->state & 1) ambusher_strike(x); else ambusher_wait(x); }

/* Empty: item_static @b5:5DDC, b5_nop_55a8 @b5:55A8 */
