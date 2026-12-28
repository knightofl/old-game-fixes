/* Bank 1, $4000-$53FF: draw list for the sprite CPU, death, the thinking of the enemies (AI modes 0-$F), scripted enemy states ($10 ambush, $11 leap,
 * $12 climb, $13-$15 walk in, $17 step out), climbing for everybody, items the enemies fetch, one step with collision, look-ahead for walls.
 *
 * Time: an enemy runs in every second pass of the main loop ("call"). target_* and target_obj are set for the enemy before each call (b1:5BFD).
 * Directions: $00 = +y (away from the viewer), $40 = +x, $80 = -y, $C0 = -x. Speed $10 = 2 pixels per call. facing b7: looks left.
 * Not written out: the vectors b1:4000-40AD, the stale vector table b1:40AE, the single RTS bytes at b1:519B and b1:529E. */
#include "dd.h"

/* ---- other ranges ---- */
extern void far_state_begin(obj *o);                    /* step = timer = 0, state |= $80 */
extern void far_object_move(obj *o);                    /* add the speed to the position, by the motion mode */
extern void far_walk_animate(obj *o);                   /* walking or climbing pictures; step changes every few calls */
extern void far_enemy_face_target(obj *o);
extern u8   far_random(void);
extern void far_load_hitbox(obj *o);                    /* probe points of the pose */
extern void far_col_map_check(void);                    /* query -> col_* */
extern void far_ballistic_start(obj *o, u8 jump);       /* speeds and gravity from b0:482E */
extern void far_speed_x_negate(obj *o);
extern u8   far_object_direction8(const obj *o, const obj *other);                              /* $00, $20 .. $E0 */
extern struct delta { u8 sides; u16 dx, dy; } far_object_delta_xy(const obj *o, const obj *other);     /* sides: b0 other is left, b1 at lower y */
extern bool far_enemy_attack_execute(obj *o);           /* true = attack started, state changed */
extern void far_enemy_attack_plan(obj *o);
extern void far_enemy_mode_f_check(obj *o), far_enemy_try_ladder(obj *o);
extern void b1_sound_play(u8 command);
extern obj *drop_held_item(obj *o);
extern bool ai_check_player_hold(obj *o), ai_try_state4(obj *o), ai_evade_attack(obj *o), ai_hold_followup(obj *o), ai_rank2_attack(obj *o);
extern bool target_faces_enemy(const obj *o);           /* the target looks towards this enemy */
extern bool rank0_same_side(const obj *o);              /* the nearest enemy stands on the same side of the target */
extern void enemy_wall_react(obj *o);                   /* takes the corrected position, turns round or jumps at an edge */
extern void enemy_offscreen(obj *o), target_item_check(obj *o), clamp_y_mission_x0f(obj *o), clamp_y_final(obj *o);
extern void col_probe_ahead(const obj *o, u8 far_step); /* x, y one step ahead into the query */
extern const u8 probe_type_skip[11];                    /* b1:547B */

/* ---- RAM ---- */
typedef struct { u16 x, y, z; } pos;
extern struct { pos old, new; u8 facing; } col_query;   /* 0B31 */
extern u8 col_surface;                                  /* 0B4A kind of map box touched: 1 ladder, 2 fence, 3 rock face, 4-7 zones, 8-$C special floors */
extern u8 col_blocked;                                  /* 0B4B b0 +x, b1 +y, b2 -x, b3 -y */
extern u8 col_floor2, col_floor;                        /* 0B4C, 0B4D: b7-4 stands on a special / ordinary floor; col_floor b3-0 = at something to climb */
extern pos col_out;                                     /* 0B4E corrected position */
extern u8 col_copy[10];                                 /* 0DEB copy of 0B4A-0B53; its last 6 bytes are move_new */
extern pos move_new, move_old;                          /* 0DEF, 0DFB */
extern u8 target_dx, target_dy, target_side;            /* distances limited to $FF; side: b0 target is left, b1 at lower y */
extern obj *target_obj;
extern obj *draw_list[16]; extern u8 draw_list_n;       /* in the game: bytes, here: objects */
extern u8 com_ram[0x200];                               /* 2000 shared with the sprite CPU */
extern u8 com_sprite_n, bank_shadow, IO_BANKSWITCH, IO_EXTRA, IO_SUB_NMI, zp_2B;
extern u8 boss_wait_flag;                               /* 09F1 never written: 0 */
extern u8 gate_flags;                                   /* door of the boss: b7 request, b6 moving, b0 open */
extern u8 enemy_flag45_n, climb_users, climb_users_2;
extern u8 item6_free_n, item5_free_n, item0_n, item4_n, item3_n;
extern u16 clock_hi;                                    /* time left, BCD word */
extern u16 ram_0E0D; extern obj *ram_0E0F[2];           /* only cleared and shifted */

enum { UP = 0x00, RIGHT = 0x40, DOWN = 0x80, LEFT = 0xC0 };
enum { ST_THINK, ST_KNOCKED, ST_GET_UP = 4, ST_LYING, ST_HOLD, ST_ATTACK, ST_HOLD_ATTACK, ST_HOLD_BEHIND, ST_HELD_BEHIND, ST_FALL_OUT, ST_HELD_FRONT,
       ST_PICK_UP, ST_AMBUSH = 0x10, ST_LEAP, ST_CLIMB, ST_LIFT_ITEM = 0x16 };
enum { M_APPROACH, M_BEHIND, M_FRONT, M_FETCH, M_WAIT, M_ATTACK_ONLY, M_CIRCLE, M_DISTANCE, M_WITHDRAW, M_RESET, M_BACK_OFF = 0xB, M_LEAVE, M_DETOUR = 0xE, M_LADDER };
#define CLIMB(o)    F(o, 0x31)                          /* b4 climbs, b3 on a ladder: no steps sideways */
#define PHASE(o)    F(o, 0x37)                          /* walking pictures 0, 1; climbing phase 2-9 */
#define COUNTED(o)  F(o, 0x45)                          /* enemy: came from outside the picture, counted in enemy_flag45_n */
#define ENTRANCE(o) F(o, 0x4B)                          /* enemy: number of its entrance, 0 = none */
#define LEAP_KIND(o) F(o, 0x4E)                         /* 0 up, 1 down from an edge, 2 off a ladder, 3 scripted */
#define CIRCLE_N(o) F(o, 0x4F)
#define CIRCLE_STEP(o) F(o, 0x50)
#define DETOURS(o)  F(o, 0x52)
#define GRACE(o)    F(o, 0x53)                          /* calls without look-ahead */
#define DETOUR_T(o) F(o, 0x54)

static obj *at(u16 a)          { return (obj *)(uintptr_t)a; }                 /* 16 bit pointer in a record */
static u16  adr(const obj *o)  { return (u16)(uintptr_t)o; }
static obj *enemy_at(u8 n)     { return (obj *)((u8 *)enemies + 0x55 * n); }
static obj *item_at(u8 n)      { return (obj *)((u8 *)items + 0x21 * n); }
static u8   state_of(const obj *o)     { return o->state & 0x3F; }
static u8   mode_of(const obj *o)      { return o->ai_mode & 0x0F; }
static u8   type_index(u8 type)        { return (type >= 0x22 ? type - 0x17 : type) - 2; }      /* types 2-$A, $22, $23 become 0-10 */
static void motion_mode(obj *o, u8 m)  { o->on = (o->on & 0xF0) | m; }
static u8   level_speed(u8 base)       { return base + 2 * difficulty; }

bool move_is_blocked(void); void ai_step(obj *x); void ai_walk(obj *x); void obj_move_collide(obj *x); void obj_move_undo(obj *x); void obj_move_commit(obj *x);
bool enemy_look_ahead(obj *x); void heading_to_target_x(obj *x); void heading_to_target_y(obj *x); void heading_to_middle(obj *x); void heading_reverse(obj *x);
obj *face_partner(obj *x); void climb_move(obj *x, u8 direction); void climb_end(obj *x); void climb_step_top(obj *x); void climb_step_bottom(obj *x);
bool final_duel_check(const obj *x);

/* ================ draw list ================ */

void draw_list_add(obj *x)   /* @b1:4100 */
{
    if (draw_list_n >= 16 || (x->pose & 0x7F) == 0x7F) return;          /* full, or invisible */
    draw_list[draw_list_n++] = x;
}

/* The player of a pair (holder and held person) that is drawn as one figure, or NULL. */
static const obj *player_of_pair(const obj *x)
{
    u8 s = state_of(x);
    bool hold = s == ST_HOLD || s == ST_HELD_BEHIND || s == ST_HOLD_ATTACK || (s == ST_ATTACK && x->type >= 4 && x->type < 8);
    if (!hold) return NULL;
    if (x->type >= 2) return at(x->partner);                            /* an enemy: its partner */
    return x->hold & 6 ? x : NULL;
}

void draw_list_send(void)   /* @b1:411E */
{
    IO_BANKSWITCH = bank_shadow |= 0x10;                                /* halt the sprite CPU */
    while (IO_EXTRA & 0x10) { }
    com_ram[0] = 0;                                                     /* length byte: nothing to draw */
    W(com_ram, 0x1F9) = cam_x; W(com_ram, 0x1FB) = cam_y; com_ram[0x1FE] = zp_2B;
    com_sprite_n = 0;
    if (draw_list_n) {
        u8 *u = com_ram + 1;
        for (u8 i = 0; i < draw_list_n; i++, u += 8) {   /* @b1:4154 */
            const obj *x = draw_list[i], *p = at(x->partner), *player;
            u[0] = x->type; u[1] = x->pose; W(u, 2) = x->x; W(u, 4) = x->y; W(u, 6) = x->z;
            if (x->hold & 6) {                                          /* drawn together with the partner: the pictures belong to his type */
                u[0] = p->type;
                if (x->hold & 2) u[1] = p->pose;                        /* b1 is set nowhere */
            }
            player = player_of_pair(x);
            if (player && player->type != 0) u[0] |= 0x80;              /* player 2 takes part */
            const obj *q = player ? player : x;
            if (q->type < 2 && at(q->partner)->type < 2) u[0] &= 0x7F;  /* @b1:41CE no enemy in the pair */
        }
        com_ram[0] = (u8)(8 * draw_list_n + 1);
    }
    IO_BANKSWITCH = bank_shadow &= 0xEF;                                /* run again */
    while (!(IO_EXTRA & 0x10)) { }
    IO_SUB_NMI = 0;                                                     /* any write: NMI */
    draw_list_n = 0;
}

/* ================ death ================ */

static const u8 react8_poses[4] = { 0x63, 0x64, 0x65, 0x65 };           /* @b1:42CD */

/* State 1 with reaction 8 (players only: time over, or no energy after getting up). */
void react8_death(obj *x)   /* @b1:420B */
{
    if (!(x->state & 0x80)) {
        if (x->cond & 0x40) return;                                     /* in the air: wait */
        far_state_begin(x);
        x->pose = react8_poses[0] | x->facing;
        x->timer = 8;
        if (x->weapon) drop_held_item(x)->state = 1;                    /* never: the item is dropped before */
        x->hold &= 0xF9;
        b1_sound_play(0x97);
    }
    if (--x->timer) return;
    if (++x->step < 4) { x->pose = react8_poses[x->step] | x->facing; x->timer = 8; return; }
    x->on = 0;                                                          /* @b1:4263 */
    x->status |= 0x80;                                                  /* life lost */
    if (!x->lives) x->status |= 0x20;                                   /* it was the last one */
    final_duel_check(x);
}

/* Player x is out. In the duel after the last boss the other one wins if he still stands. */
bool final_duel_check(const obj *x)   /* @b1:4279 */
{
    if (mission != 3 || section == 0) return false;
    cur_player = 0;
    if (clock_hi == 0) return false;                                    /* time over */
    obj *other = &player2;
    if (x != &player1) { cur_player = 1; other = &player1; }
    if (other->status & 0x80) return false;                             /* both out */
    u8 s = state_of(other);
    if (s == ST_FALL_OUT || (s == ST_KNOCKED && other->react == 8)) return false;
    other->status |= 0x60;                                              /* stage finished + name entry */
    player_mask &= ~(cur_player + 1);
    return true;
}

/* State 1 with reaction 9: a jump kick has met pose $26 of the last boss from the front. */
void react9_two_poses(obj *x)   /* @b1:42D1 */
{
    static const u8 poses[2][2] = { { 0x39, 3 }, { 0x38, 3 } };         /* @b1:430F pose, calls */
    if (!(x->state & 0x80)) { far_state_begin(x); x->pose = poses[0][0] | x->facing; x->timer = poses[0][1]; }
    if (--x->timer) return;
    if (++x->step >= 2) { x->state = ST_THINK; return; }
    x->pose = poses[x->step][0] | x->facing; x->timer = poses[x->step][1];
}

/* ================ state 0: choose and run an AI mode ================ */

static void ai_mode0_approach(obj *), ai_mode1_get_behind(obj *), ai_mode2_get_in_front(obj *), ai_mode3_fetch_item(obj *), ai_mode4_wait(obj *),
    ai_mode5_attack_only(obj *), ai_mode6_circle(obj *), ai_mode7_keep_distance(obj *), ai_mode8_retreat(obj *), ai_mode9_reset(obj *), ai_modeB_back_off(obj *),
    ai_modeC_leave(obj *), ai_modeE_detour(obj *), ai_modeF_go_to_ladder(obj *);
static void (*const ai_mode_tbl[16])(obj *) = {   /* @b1:43B0 */
    ai_mode0_approach, ai_mode1_get_behind, ai_mode2_get_in_front, ai_mode3_fetch_item, ai_mode4_wait, ai_mode5_attack_only, ai_mode6_circle, ai_mode7_keep_distance,
    ai_mode8_retreat, ai_mode9_reset, ai_mode9_reset, ai_modeB_back_off, ai_modeC_leave, ai_modeE_detour, ai_modeE_detour, ai_modeF_go_to_ladder };
static const u8 ai_mode_by_rank[6] = { M_APPROACH, M_CIRCLE, M_DISTANCE, M_DISTANCE, M_DISTANCE, M_WITHDRAW };         /* @b1:43D0 */

/* The second nearest enemy goes round when the nearest one stands on its side and the target looks at them. */
static bool ai_rank1_flank(obj *x)   /* @b1:43D6 */
{
    if ((x->rank & 0x7F) != 1 || !rank0_same_side(x) || !target_faces_enemy(x)) return false;
    x->ai_mode = M_CIRCLE;
    return true;
}

void enemy_state0_ai(obj *x)   /* @b1:4313 */
{
    if (ENTRANCE(x)) return;                                            /* still to make its entrance */
    if (far_enemy_attack_execute(x)) return;
    if (!(x->on & 0x40)) return;                                        /* not in play yet */
    bool boss_reset = false;
    if (!(x->state & 0x80)) {                                           /* new decision, every 32 passes */
        far_state_begin(x);
        x->pose = 7 | x->facing;
        x->cond &= 0xBF;
        motion_mode(x, 1);
        x->speed = level_speed(0x0E);
        far_enemy_face_target(x);
        far_walk_animate(x);
        x->f13 &= 0xDF;                                                 /* no attack planned */
        u8 old = mode_of(x);
        bool keep = old == M_CIRCLE || (old == M_DETOUR && DETOURS(x) < 4);
        if (!keep && !ai_rank1_flank(x)) {
            u8 rank = x->rank & 0x7F;
            x->ai_mode = ai_mode_by_rank[rank < 6 ? rank : 5];
            if ((x->kind & 0x80) && !(boss_wait_flag & 0x80)) { x->ai_mode = M_RESET; boss_reset = true; }     /* @b1:438B the boss always approaches */
        }
    }
    if (!boss_reset && (stage_flags & 0xC0)) x->ai_mode = M_LEAVE;      /* @b1:4397 the boss is gone */
    ai_mode_tbl[mode_of(x)](x);
}

/* ---- mode 0: the attacker ---- */

static const u8 approach_directions[8] = { 0x40, 0xC0, 0x20, 0xE0, 0x60, 0xA0, 0x00, 0x80 };                          /* @b1:44B0 */

static void ai_wall_detour(obj *x)   /* @b1:44B8 */
{
    static const u8 away[4] = { 0xC2, 0x80, 0x3E, 0x00 };               /* @b1:44FE blocked +x, +y, -x, -y */
    u8 sides = col_blocked & 0x0F, n = 0;
    if (!sides) return;
    x->ai_mode = M_DETOUR;
    while (n < 3 && !(sides >> n & 1)) n++;
    x->dir = away[n];
    DETOUR_T(x) = n;                                                    /* replaced when the mode starts */
    if (CLIMB(target_obj) & 0x18) {                                     /* target climbs: to the ladder, not away */
        x->dir = target_side & 1 ? 0xC2 : 0x3E;
        DETOUR_T(x) = 1;                                                /* 0 or 1, replaced as well */
    }
}

static void after_step(obj *x)
{   /* @b1:44A6 */
    enemy_wall_react(x);
    far_enemy_mode_f_check(x);
    far_enemy_try_ladder(x);
}

void ai_walk(obj *x)   /* @b1:4466 */
{
    x->speed = level_speed(0x0E);
    ai_step(x);
}

void ai_step(obj *x)   /* @b1:446D */
{
    if (enemy_look_ahead(x)) return;                                    /* jumps */
    obj_move_collide(x);
    far_enemy_face_target(x);
    far_walk_animate(x);
    ai_wall_detour(x);
    after_step(x);
}

static void ai_back_away(obj *x)   /* @b1:4488 */
{
    heading_to_target_x(x);
    heading_reverse(x);
    x->speed = level_speed(0x12);
    ai_step(x);                                                         /* the same calls again in the ROM */
}

static void ai_mode0_approach(obj *x)   /* @b1:43F4 */
{
    if (ai_check_player_hold(x)) return;
    if (ai_try_state4(x)) return;
    far_enemy_attack_plan(x);
    if (ai_evade_attack(x)) { ai_back_away(x); return; }
    if (mode_of(x) != M_APPROACH) return;
    if (x->ai_mode & 0x80) { after_step(x); return; }                   /* @b1:4413 */
    u8 i;
    if (target_dx < 0x14) { ai_back_away(x); return; }
    if (target_dy == 0 && target_dx < 0x16) { ai_step(x); return; }     /* right distance, right row: keep direction and speed */
    if (target_dy < 2)          i = target_side & 1;                    /* in its row: straight */
    else if (target_dx >= 0x34) i = 2 + (target_side & 3);              /* diagonal */
    else if (target_dx >= 0x24) i = 6 + (target_side >> 1 & 1);         /* only up or down */
    else                        i = 2 + ((target_side ^ 1) & 3);        /* too near: diagonal, away in x */
    x->dir = approach_directions[i];
    ai_walk(x);
}

/* ---- modes 1 and 2: the target holds somebody, or is held from behind ---- */

/* Direction $40 - angle (up and right) mirrored by the side bits. */
static u8 mirror(u8 a, bool zero_is_down)
{
    if (target_side & 2) { a = -a & 0x7F; if (!a && zero_is_down) a = 0x80; }
    if (!(target_side & 1)) a = -a;
    return a;
}

static void start_off_row(obj *x) { if (!(x->ai_mode & 0x80)) { heading_to_middle(x); x->ai_mode |= 0x80; } }

static void ai_mode1_get_behind(obj *x)   /* @b1:4502 */
{
    u8 s = target_obj->state & 0x7F;
    if (s != ST_HOLD && s != ST_HOLD_ATTACK && s != ST_HOLD_BEHIND && s != ST_HELD_FRONT) { x->ai_mode = 0; return; }
    start_off_row(x);
    if (target_faces_enemy(x) || target_dx < 8) {                       /* wrong side or too close */
        if (target_dy >= 0x10) {                                        /* far enough out of its row: walk in x */
            heading_to_target_x(x);
            if (!target_faces_enemy(x)) x->dir ^= 0x80;                 /* right side already: move off */
        }
    } else {
        if (target_dy < 2) {                                            /* in line: done, stand */
            if (mode_of(x) != M_CIRCLE) x->ai_mode = 0;                 /* always: the mode is 1 here */
            x->speed = 0;
            return;
        }
        x->dir = mirror(0x40 - target_dy, true);                        /* @b1:456C the closer the row, the flatter */
    }
    ai_walk(x);
    if (x->hold & 0x20) x->ai_mode = M_FRONT;                           /* @b1:4589 no code sets this bit */
}

static void ai_mode2_get_in_front(obj *x)   /* @b1:4596 */
{
    start_off_row(x);
    if (!target_faces_enemy(x) || target_dx < 8) {
        if (target_dy >= 0x10) {
            heading_to_target_x(x);
            if (target_faces_enemy(x)) x->dir ^= 0x80;
        }
        ai_walk(x);
        if (col_blocked & 0x0F) x->ai_mode = 0;
        return;
    }
    if (target_dy < 2) {
        u8 s = target_obj->state & 0x0F;
        x->ai_mode = s == ST_HOLD || s == ST_HOLD_ATTACK ? M_WAIT : M_APPROACH;
        return;
    }
    x->dir = mirror(0x40 - (target_dx < 0x40 ? target_dx : 0x40), false);
    ai_walk(x);
    x->ai_mode = 0;                                                     /* one step only */
}

/* ---- mode 3: fetch an item ---- */

static void ai_mode3_fetch_item(obj *x)   /* @b1:4621 */
{
    static const u8 fetch_directions[4] = { RIGHT, LEFT, UP, DOWN };    /* @b1:469B */
    if (!(x->ai_mode & 0x10)) {
        x->ai_mode |= 0x10;
        x->dir = far_object_direction8(x, at(x->item));
        x->facing = x->dir & 0x80;
    }
    x->speed = level_speed(0x18);
    ai_step(x);
    struct delta d = far_object_delta_xy(x, at(x->item));
    if (d.dx < 0x100 && d.dy < 0x100) {
        u8 i;
        if (d.dx < 0x14 && d.dy < 4) {                                  /* reached. Does not run target_item_check */
            u8 kind = at(x->item)->kind & 0x0F;
            x->state = kind == 0 || kind == 4 ? ST_LIFT_ITEM : ST_PICK_UP;
            return;
        }
        if (d.dx < 0x14)   i = 2 + (d.sides >> 1 & 1);
        else if (d.dy < 4) i = d.sides & 1;
        else { target_item_check(x); return; }
        x->dir = fetch_directions[i];
        x->facing = x->dir & 0x80;
    }
    target_item_check(x);                                               /* mode 0 when somebody else took it */
}

/* ---- modes 4 and 5 ---- */

static void ai_mode4_wait(obj *x)   /* @b1:469F */
{
    u8 s = state_of(target_obj);
    if (s != ST_THINK && s != ST_HELD_BEHIND) {
        if ((player_mask & 3) != 3) return;                             /* one player: wait for him */
        x->hitflags ^= 0x40;                                            /* the other player becomes the target */
    }
    x->ai_mode = 0;
    ai_step(x);
}

static void ai_mode5_attack_only(obj *x)   /* @b1:46C9 */               /* the mode is never set */
{
    if (!far_enemy_attack_execute(x)) ai_try_state4(x);
}

/* ---- mode 6: circle round the target ---- */

/* Zone, special floor, wall or no ordinary floor below. */
bool move_is_blocked(void)   /* @b1:475E */
{
    return col_surface || (col_blocked & 0x0F) || !(col_floor & 0xF0);
}

static void circle_move(obj *x)
{
    x->speed = 0x10;
    obj_move_collide(x);
    far_enemy_face_target(x);
    far_walk_animate(x);
}

static void circle_0_leave_row(obj *x)   /* @b1:4710 */
{
    if (!(CIRCLE_STEP(x) & 0x80)) {
        CIRCLE_STEP(x) |= 0x80;
        heading_to_target_y(x);
        x->dir ^= 0x80;                                                 /* away from its row */
    }
    if (++CIRCLE_N(x) >= 8) CIRCLE_STEP(x) = 1;
    circle_move(x);
    if (!move_is_blocked()) return;
    obj_move_undo(x);
    if (CIRCLE_STEP(x) & 0x80) CIRCLE_STEP(x) = 1;                      /* obstacle: step 1 at once */
    else { CIRCLE_STEP(x) |= 0x80; x->dir ^= 0x80; }                    /* @b1:474C obstacle in the 8th call: step 1 without its start, walks in y */
}

static void circle_1_to_target(obj *x)   /* @b1:4777 */
{
    if (!(CIRCLE_STEP(x) & 0x80)) {
        CIRCLE_STEP(x) |= 0x80;
        heading_to_target_x(x);
        if (x->ai_mode & 0x30) x->dir = (u8)(x->ai_mode << 2 & 0x80) | 0x40;    /* never: nothing sets b5, b4 in this mode */
    }
    circle_move(x);
    if (move_is_blocked()) { x->ai_mode = 0; obj_move_undo(x); }
    if (!target_faces_enemy(x) && !rank0_same_side(x)) x->ai_mode = 0;  /* its back is free here */
    if (target_dx < 5) CIRCLE_STEP(x) = 2;
    if (x->x >> 8 == 0xFF) x->dir = RIGHT;
}

static void circle_2_past_target(obj *x)   /* @b1:47CF */
{
    circle_move(x);
    if (move_is_blocked()) x->ai_mode = 0;                              /* the step is not undone here */
    if (target_dx >= 8) {
        if (target_faces_enemy(x) && rank0_same_side(x)) x->ai_mode = 0;
        if (target_dx >= 0x20) CIRCLE_STEP(x) = 3;
    }
    if (x->x >> 8 == 0xFF) x->dir = RIGHT;
}

static void circle_3_back_to_row(obj *x)   /* @b1:4813 */
{
    if (ai_hold_followup(x)) return;
    if (!(CIRCLE_STEP(x) & 0x80)) { CIRCLE_STEP(x) |= 0x80; heading_to_target_y(x); }
    circle_move(x);
    if (move_is_blocked()) { x->ai_mode = 0; obj_move_undo(x); }
    if (target_dy >= 4) return;
    if (target_faces_enemy(x)) x->ai_mode = 0;                          /* else keep walking */
    /* @b1:484E a second test, target_dy >= $20, can not be true here */
}

static void ai_mode6_circle(obj *x)   /* @b1:46D2 */
{
    static void (*const steps[4])(obj *) = { circle_0_leave_row, circle_1_to_target, circle_2_past_target, circle_3_back_to_row };     /* @b1:4708 */
    if (state_of(target_obj) == ST_HELD_BEHIND && ai_hold_followup(x)) return;
    if (!(x->ai_mode & 0x80)) { CIRCLE_N(x) = 0; CIRCLE_STEP(x) = 0; x->ai_mode |= 0x80; x->speed = 0x10; }
    steps[CIRCLE_STEP(x) & 0x0F](x);
}

/* ---- modes 7 to $B ---- */

static const u8 keep_distance_tbl[6][4] = {   /* @b1:4883 by rank: not read, approach from here on, stand down to here, not read */
    { 0x60, 0x38, 0x28, 0x2C }, { 0x68, 0x40, 0x30, 0x30 }, { 0x60, 0x38, 0x28, 0x2C }, { 0x68, 0x40, 0x30, 0x30 }, { 0x70, 0x48, 0x38, 0x34 }, { 0x78, 0x50, 0x40, 0x3C } };

static void ai_mode7_keep_distance(obj *x)   /* @b1:485B */
{
    if (ai_rank2_attack(x)) return;                                     /* never true, see 10_movement.c */
    const u8 *t = keep_distance_tbl[x->rank & 0x7F];
    heading_to_target_x(x);
    if (target_dx < t[1]) {
        if (target_dx >= t[2]) return;                                  /* stand */
        heading_reverse(x);
    }
    ai_walk(x);
}

static void ai_mode8_retreat(obj *x)   /* @b1:489B */
{
    if (target_dx >= 0x90) return;
    heading_to_target_x(x);
    heading_reverse(x);
    x->speed = level_speed(0x1A);
    ai_step(x);
    ai_wall_detour(x);
}

static void ai_mode9_reset(obj *x)   /* @b1:48B6 */
{
    x->ai_mode = 0;
}

static void ai_modeB_back_off(obj *x)   /* @b1:48BA */
{
    if (state_of(target_obj) == ST_LYING) {
        heading_to_target_x(x);
        heading_reverse(x);
        ai_walk(x);
        if (target_dx < 0x28 + enemy_index) return;                     /* every enemy stops at another distance */
    }
    x->ai_mode = M_WAIT;
}

/* ---- mode $C: the boss is gone, the gang flees ---- */

static const u16 leave_y_tbl[3] = { 0x120, 0x103, 0xF0 };               /* @b1:49C3 */
/* @b1:49FD offset into the counters; right for the codes 0-3 and 6 (as index +$21); 4 and 5 are exchanged */
static const u8 item_count_offsets[7] = { 0xFF, 0, 0xFF, 4, 6, 2, 8 };
static u8 *const item_count_ptrs[5] = { &item6_free_n, &item5_free_n, &item0_n, &item4_n, &item3_n };                 /* @b1:4A04 */

static void held_item_remove(obj *x)   /* @b1:49C9 */
{
    if (!x->weapon) return;
    obj *u = at(x->item);
    if (x->weapon < 7) {
        u8 n = item_count_offsets[x->weapon];
        if (n != 0xFF) --*item_count_ptrs[n / 2];                       /* no test for 0 */
    } else u = at(0x0EFF);                                              /* @b1:49D2 U is not loaded: whatever the caller had in it ($0EFF when watched) */
    u->on = 0; u->holder = 0; u->hold = 0;
    x->item = 0; x->weapon = 0;
}

static void enemy_gone(obj *x)
{
    held_item_remove(x);
    x->on = 0;
    enemy_count--;
    if (COUNTED(x)) enemy_flag45_n--;
}

static void ai_modeC_leave(obj *x)   /* @b1:48E8 */
{
    if (mission != 3) {
        x->hold |= 8;                                                   /* nobody asks for this bit */
        x->speed = level_speed(0x0E);
        x->dir = leave_y_tbl[mission] < x->y ? DOWN : LEFT;
        if (!enemy_look_ahead(x)) { obj_move_collide(x); far_enemy_face_target(x); far_walk_animate(x); }
        if (x->x <= (u16)(cam_x - 0x10)) enemy_gone(x);                 /* unsigned: with cam_x < $10 at once */
        return;
    }
    if (!(gate_flags & 0x41)) gate_flags |= 0x80;                       /* @b1:493C shut and not moving: open the door */
    x->speed = 0x10;
    x->dir = x->x < 0x1AD0 ? RIGHT : LEFT;
    if (abs((s16)(x->x - 0x1AD0)) < 8) {                                /* in front of it: wait until it is open, then through */
        x->speed = (gate_flags & 0x41) == 1 ? 0x10 : 0;
        x->dir = UP;
        if (x->y >= 0xA8) enemy_gone(x);
    }
    if (!enemy_count && (gate_flags & 1)) gate_flags |= 0x80;           /* the last one is through: shut it */
    far_object_move(x);                                                 /* also after its removal */
    far_enemy_face_target(x);
    far_walk_animate(x);
}

/* ---- modes $D, $E: detour; mode $F: ladder of mission 2 ---- */

static const u8 detour_times[4] = { 0x18, 0x10, 0x08, 0x02 };           /* @b1:4A76 without effect */

static void ai_modeE_detour(obj *x)   /* @b1:4A0E */
{
    if (!(x->ai_mode & 0x80)) {
        x->ai_mode |= 0x80;
        u8 a = ++DETOURS(x);
        if (a >= 4) {                                                   /* every fourth detour in a row bends the direction by up to 15 */
            DETOURS(x) = 0;
            a = far_random() & 0x8F;
            x->dir += a & 0x80 ? -(a & 0x0F) : a & 0x0F;
        }
        DETOUR_T(x) = a;                                                /* @b1:4A3C detour_times[a] was meant; a = 1-3, or 0-15 / 128-143 after the turn */
        x->speed = level_speed(0x0E);
    }
    if (--DETOUR_T(x) == 0 || target_dx < 0x14 || target_dy >= 0x14) x->ai_mode = 0;
    if (enemy_look_ahead(x)) return;                                    /* still one step */
    obj_move_collide(x);
    far_enemy_face_target(x);
    far_walk_animate(x);
    after_step(x);
}

static void ai_modeF_go_to_ladder(obj *x)   /* @b1:4A7A */
{
    bool at_ladder = x->x >= 0x1000 && x->x < 0x1020;
    x->dir = at_ladder ? DOWN : x->x < 0x1000 ? RIGHT : LEFT;
    x->speed = 0x10;
    obj_move_collide(x);
    far_enemy_face_target(x);
    far_walk_animate(x);
    if (at_ladder && (col_surface == 3 || (col_floor & 0xF0))) {
        PHASE(x) = 3;                                                   /* climb down */
        x->state = ST_CLIMB;
        CLIMB(x) |= 0x10;
        obj *y = &player1;
        if (!(x->on & 0xC0)) y = &player2;                              /* @b1:4ADA y->on was meant: always player 1 */
        x->partner = adr(y);
    }
    if ((CLIMB(&player1) | CLIMB(&player2)) & 8) x->ai_mode = 0;
}

/* ================ scripted states ================ */

/* State 6: an enemy (type 3) has grabbed the player from the front. */
void enemy_state6_hold(obj *x)   /* @b1:4AF7 */
{
    static const u8 poses[3][2] = { { 0x79, 8 }, { 0x7A, 8 }, { 0x68, 0xF0 } };                         /* @b1:4B65 pose, calls; the third is never shown */
    static const u8 attacks[16] = { 0x12, 0x12, 0x12, 0x12, 0x11, 0x11, 0x11, 0x11, 0x11, 0x11, 0x11, 0x11, 0x12, 0x12, 0x12, 0x12 };   /* @b1:4B6B */
    if (!(x->state & 0x80)) {
        x->cond &= 0xEF;
        far_state_begin(x);
        face_partner(x)->hits = 0;
    }
    if (x->timer >= poses[x->step][1] && x->step < 2) { x->step++; x->timer = 0; }
    x->timer++;
    x->pose = poses[x->step][0] | x->facing;
    if (x->step == 0 || x->timer < 8) return;
    u8 r = frame_count >> 1;
    x->attack = attacks[7 * (r & 1) + (r & 7)];                         /* half and half */
    x->state = ST_HOLD_ATTACK;
}

typedef struct { u8 pose; u16 trigger_x; u8 leap_kind; } ambush;
static const ambush ambush_mission0[] = { { 0x67, 0x188, 3 }, { 0x67, 0x380, 3 } };                                     /* @b1:4BD2 */
static const ambush ambush_mission1[] = { { 0x67, 0x570, 3 }, { 0x67, 0x578, 3 }, { 0x67, 0x700, 3 }, { 0x67, 0x780, 3 } };     /* @b1:4BDA */
static const ambush ambush_mission2[] = { { 0x67, 0xB00, 3 }, { 0x67, 0xB60, 3 }, { 0x67, 0xB68, 3 }, { 7, 0xBB0, 3 }, { 0x67, 0xDF0, 3 }, { 7, 0xDF8, 3 }, { 7, 0x1340, 3 } };     /* @b1:4BEA */
static const ambush ambush_mission3[] = { { 7, 0x1B40, 3 }, { 7, 0x1B48, 3 } };                                         /* @b1:4C06 */
static const ambush *const ambush_mission_tbl[4] = { ambush_mission0, ambush_mission1, ambush_mission2, ambush_mission3 };      /* @b1:4BCA */

/* State $10: wait at an entrance until a player has passed. */
void enemy_state10_ambush(obj *x)   /* @b1:4B7B */
{
    const ambush *y = &ambush_mission_tbl[mission][ENTRANCE(x) - 1];
    if (!(x->state & 0x80)) { far_state_begin(x); x->pose = y->pose | x->facing; }
    if (y->trigger_x >= player1.x && y->trigger_x >= player2.x) return;
    if (x->z == player1.z) { x->state = ST_GET_UP; return; }            /* @b1:4BC2 also when it is player 2 who has passed */
    LEAP_KIND(x) = y->leap_kind;
    x->state = ST_LEAP;
}

static const u8 leap_poses[4][2] = { { 0x17, 8 }, { 0x18, 8 }, { 0x18, 8 }, { 0x18, 8 } };              /* @b1:4D25 the same for all kinds */
static const u8 leap_jump_ledge[2] = { 3, 2 };                                                          /* @b1:4D35 kinds 0 and 1 */
static const u8 leap_jump_sector[8] = { 6, 6, 2, 2, 2, 2, 6, 6 };                                       /* @b1:4D37 kind 2 */
static const u8 leap_jump_mission[4][7] = { { 4, 4 }, { 4, 4, 4, 4 }, { 4, 4, 4, 3, 4, 3, 4 }, { 4, 4 } };     /* @b1:4D3F kind 3, by entrance */

/* The object stands on something: floor, or a special floor. $A-$C is remembered for the next leap. */
static bool landed(obj *x)
{
    if (col_floor & 0xF0) return true;
    if (!(col_floor2 & 0xF0)) return false;
    if (col_surface >= 0x0A && col_surface < 0x0D) x->f13 |= 0x40;
    return true;
}

/* State $11: jump or fall until there is floor. */
void enemy_state11_leap(obj *x)   /* @b1:4C0E */
{
    if (!(x->state & 0x80)) {
        u8 kind = LEAP_KIND(x), jump;
        far_state_begin(x);
        if (kind < 2)       { x->y -= 3; jump = leap_jump_ledge[kind]; }
        else if (kind == 2) { x->y -= 0x10; jump = leap_jump_sector[x->dir >> 5]; }                     /* kind 2 is never set; offsets @b1:4D56 */
        else                { x->y -= 0x10; jump = leap_jump_mission[mission][ENTRANCE(x) - 1]; }       /* offsets @b1:4D6A, all -16. Entrance 0 reads before the tables */
        if (x->f13 & 0x40) jump = 5;
        far_ballistic_start(x, jump);
        motion_mode(x, 2);
        x->pose = leap_poses[0][0] | x->facing; x->timer = leap_poses[0][1];
        x->cond |= 0x40;
        x->f13 &= 0xBF;
        if (x->facing & 0x80) far_speed_x_negate(x);
    }
    if (--x->timer == 0) {   /* @b1:4CBA */
        if (x->step < 2) x->step++;
        x->pose = leap_poses[x->step][0] | x->facing; x->timer = leap_poses[x->step][1];
    }
    obj_move_collide(x);
    obj_move_commit(x);
    if (x->vz >= 0 || !landed(x)) return;
    x->state = ST_GET_UP;
    motion_mode(x, 1);
    x->cond &= 0xBF;
    ENTRANCE(x) = 0;                                                    /* from now on it thinks */
}

/* ================ climbing ================ */

static const s16 climb_steps[9][2] = {   /* @b1:503D look-ahead dx, dz by direction: 0 none, 1 up, clockwise */
    { 0, 0 }, { 0, 0x20 }, { 4, 0x20 }, { 4, 0 }, { 4, -0x10 }, { 0, -0x10 }, { -4, -0x10 }, { -4, 0 }, { -4, 0x20 } };
static const u8 climb_phase_by_dir[9] = { 4, 4, 4, 6, 5, 5, 5, 7, 4 };                                  /* @b1:5034 */

static void climb_enemy_follow(obj *x)   /* @b1:4DBE */
{
    const obj *y = at(x->partner);
    u8 dir;
    x->speed = 0;
    if (PHASE(y) >= 4 && PHASE(y) < 8) {                                /* target moves on a fence */
        x->dir = far_object_direction8(x, y);
        dir = (x->dir >> 5) + 1;
    } else if (x->z >= y->z) { PHASE(x) = 3; dir = 5; }                 /* down */
    else                     { PHASE(x) = 2; dir = 1; }                 /* up */
    if (!(CLIMB(x) & 8)) PHASE(x) = climb_phase_by_dir[dir];            /* never: an enemy always has b3 */
    if ((y->state & 0x7F) == ST_THINK && PHASE(y) >= 2) {               /* target on the ladder too: do not run into it */
        if (mode_of(x) != 0 && target_dx < 0x30) return;                /* the mode is 0 in practice */
        if (abs((s16)(x->z - y->z)) < 0x30) return;
    }
    climb_move(x, dir);
}

/* State $12 */
void enemy_state12_climb(obj *x)   /* @b1:4D90 */
{
    x->facing = mission == 1 ? 0x80 : 0;
    switch (PHASE(x)) {   /* @b1:4DAE */
    case 8:  climb_step_top(x); break;
    case 9:  climb_step_bottom(x); break;
    default: climb_enemy_follow(x);                                     /* 2-7 */
    }
}

static void climb_fall_off(obj *x)   /* @b1:4F5C */
{
    x->state = ST_LEAP;                                                 /* LEAP_KIND should become 2 for an enemy */
    x->dir    = PHASE(x) & 1 ? LEFT : RIGHT;                            /* @b1:4F7A */
    x->facing = PHASE(x) & 1 ? 0x80 : 0;
}

/* One step for players and enemies, only when the animation shows its next picture. direction 1-8. */
void climb_move(obj *x, u8 direction)   /* @b1:4E4B */
{
    u8 step = x->step, pose = x->pose;
    pos old = { x->x, x->y, x->z };
    far_walk_animate(x);
    if (x->step == step) return;
    col_query.old = old;
    col_query.new = (pos){ old.x + climb_steps[direction][0], old.y, old.z + climb_steps[direction][1] };
    x->x = col_query.new.x;
    col_query.facing = x->facing;
    far_load_hitbox(x);
    far_col_map_check();
    switch (PHASE(x)) {   /* @b1:4EAB */
    case 2: case 4:   /* @b1:4EB7 up */
        if (col_blocked & 0x0F) { climb_fall_off(x); break; }
        if (col_floor & 0x0F) { x->z = old.z + 10; break; }
        x->z = old.z + 0x19;                                            /* top reached */
        PHASE(x) = 8; x->pose = 0x26; x->timer = 8;
        break;
    case 3: case 5:   /* @b1:4EE8 down */
        if (col_blocked & 0x0F) { climb_fall_off(x); break; }
        if (!landed(x)) { x->z = old.z - 10; x->y = old.y; break; }
        x->z = old.z - 8;
        PHASE(x) = 9; x->timer = 8;
        break;
    default:          /* @b1:4F33 6, 7 sideways on a fence */
        x->x = col_out.x; x->y = col_out.y; x->z = col_out.z;
        if (col_surface != 2 && col_surface != 3) climb_fall_off(x);
        else if (col_blocked & 5) { x->step = step; x->pose = pose; }
    }
}

static void step_off(obj *x, s16 dy, s16 dz, u8 extra_y)
{
    if (--x->timer) return;
    col_query.old = (pos){ x->x, x->y, x->z };
    col_query.new = (pos){ x->x, x->y + dy, x->z + dz };
    col_query.facing = x->facing;
    far_load_hitbox(x);
    far_col_map_check();
    x->y = col_out.y + extra_y;
    x->z = col_out.z;
    climb_end(x);
}

void climb_step_top(obj *x)    { step_off(x, 8, 7, 1); }   /* @b1:4F7E */
void climb_step_bottom(obj *x) { step_off(x, -2, -8, 0); }   /* @b1:4FFD */

void climb_end(obj *x)   /* @b1:4FB7 */
{
    if (x->type >= 2) {                                                 /* the ladder is free for the next enemy */
        if (mode_of(x) == 0) { ram_0E0D = 0; climb_users = 0; }
        else {                                                          /* not reached: a second list for two enemies */
            climb_users_2--;
            if (ram_0E0F[0] == x) ram_0E0F[0] = ram_0E0F[1];
            ram_0E0F[1] = NULL;
        }
        x->partner = 0;
    }
    x->state = ST_THINK;
    CLIMB(x) &= 0xE7;
    x->ai_mode = 0;
    PHASE(x) = 0;
}

/* ================ states $17 and $13-$15 ================ */

/* State $17: out of a hole in the wall. Set as $57 (b6) for enemies behind a door and the boss of mission 2: no poses. */
void enemy_state17_shake(obj *x)   /* @b1:5061 */
{
    if (!(x->state & 0x40)) {
        if (!(x->state & 0x80)) { far_state_begin(x); x->pose = 0x20 | x->facing; x->timer = 8; }
        if (--x->timer) return;
        if (++x->step < 4) { x->pose = (0x20 + (x->step & 1)) | x->facing; x->timer = 8; return; }
    }
    x->state = ST_THINK;
    GRACE(x) = 0x10;
}

/* States $13, $14, $15: wait in a side door of mission 3, then 8 steps towards the viewer. attack is the step here, f1d the timer. */
void enemy_state13_walk_in(obj *x)   /* @b1:50A7 */
{
    static const u16 walk_in_x_tbl[5] = { 0x1784, 0x17D0, 0x1784, 0x18CE, 0x18CE };                     /* @b1:50F3 */
    if (!(x->state & 0x80)) { far_state_begin(x); x->attack = 0; x->f1d = 0; }
    if ((x->attack & 0x7F) == 0) {   /* @b1:50C3 */
        u8 n = ENTRANCE(x);
        if (n >= 4) { n -= 4; if (n >= 5) n = 4; }
        if (walk_in_x_tbl[n] >= player1.x && walk_in_x_tbl[n] >= player2.x) return;
        x->attack = 1;
        x->on = (x->on & 0xF0) | 0xC1;                                  /* in play, motion mode 1 */
        return;
    }
    if (!(x->attack & 0x80)) { x->attack |= 0x80; x->dir = DOWN; x->f1d = 8; x->speed = 0x10; }         /* @b1:50FD */
    if (--x->f1d == 0) { x->state = ST_THINK; ENTRANCE(x) = 0; }
    far_object_move(x);
    far_enemy_face_target(x);
    far_walk_animate(x);
}

/* ================ directions ================ */

void heading_to_target_x(obj *x) { x->dir = target_side & 1 ? LEFT : RIGHT; }   /* @b1:512B */
void heading_reverse(obj *x)     { x->dir ^= 0x80; }   /* @b1:513E */
void heading_to_middle(obj *x)   { x->dir = (u16)(x->y + x->z - cam_y) >= 0x80 ? DOWN : UP; }   /* @b1:5145 */
void heading_to_target_y(obj *x) { x->dir = target_side & 2 ? DOWN : UP; }   /* @b1:5160 */

/* x looks at its partner. The ROM first takes a facing from a table by the side (@b1:5197) and overwrites it. */
obj *face_partner(obj *x)   /* @b1:5171 */
{
    obj *y = at(x->partner);
    x->facing = y->facing ^ 0x80;
    return y;
}

/* ================ items the enemies fetch ================ */

/* Usable kinds by enemy type @b1:526C, $FF ends. 0, 3, 4 heavy things, 5 dynamite, 6 knife, $E whip. */
static const u8 kinds_none[] = { 0xFF }, kinds_heavy[] = { 0, 3, 4, 0xFF }, kinds_all[] = { 0, 3, 4, 6, 7, 0xFF }, kinds_small[] = { 6, 7, 0xFF }, kinds_whip[] = { 0xE, 0xFF };
static const u8 *const item_kinds_tbl[11] = {
    kinds_none, kinds_none, kinds_heavy, kinds_heavy, kinds_heavy, kinds_heavy, kinds_small, kinds_all, kinds_whip, kinds_small, kinds_all };   /* types 2-$A, $22, $23 */

static bool can_use(const obj *enemy, u8 kind)
{
    for (const u8 *u = item_kinds_tbl[type_index(enemy->type)]; *u != 0xFF; u++) if (*u == (kind & 0x1F)) return true;
    return false;
}

/* Every 32 passes ($B9C5). */
void enemies_seek_items(void)   /* @b1:519C */
{
    for (u8 i = 0; i < 16; i++) {
        obj *x = item_at(i);
        if (!(x->on & 0x80)) continue;
        if (x->kind != 0 && x->kind != 0x0E && (x->kind < 3 || x->kind >= 8)) continue;
        if (state_of(x) != 5 || (x->hold & 0x80)) continue;             /* must lie still and be free */
        if (x->x <= cam_x || x->x > (u16)(cam_x + 0x100)) continue;
        for (u8 n = 0; n < 9; n++) {                                    /* the first in the list, not the nearest */
            obj *y = enemy_at(n);
            if (y->kind & 0xA0) continue;                               /* boss, or created with a knife or dynamite */
            if (state_of(y) != ST_THINK || mode_of(y) == M_FETCH) continue;
            if (PHASE(y) >= 2 || y->weapon) continue;                   /* climbs, or has something in the hand */
            if ((y->on & 0xC0) != 0xC0) continue;
            if (!can_use(y, x->kind) || y->z != x->z) continue;
            y->item = adr(x);
            y->ai_mode = M_FETCH;
            break;
        }
    }
}

/* ================ one step ================ */

/* Move by the speed and test the map. The object keeps the uncorrected position until commit or undo. Also used for players in flight. */
void obj_move_collide(obj *x)   /* @b1:529F */
{
    if (!(stage_flags & 0x80)) enemy_offscreen(x);                      /* after the end of the boss the gang may leave the picture */
    col_query.old = move_old = (pos){ x->x, x->y, x->z };
    far_object_move(x);
    clamp_y_mission_x0f(x);
    clamp_y_final(x);
    if (x->x <= 0x20) {
        x->x = 0x20;
        if (x->cond & 0x40) x->vx = 0;
    }
    col_query.new = (pos){ x->x, x->y, x->z };
    col_query.facing = x->facing & 0x80;
    far_load_hitbox(x);
    far_col_map_check();
    for (u8 i = 0; i < 10; i++) col_copy[i] = (&col_surface)[i];        /* col_surface .. col_out; sets move_new */
}

static void set_position(obj *x, const pos *p) { x->x = p->x; x->y = p->y; x->z = p->z; }
void obj_move_commit(obj *x) { set_position(x, &move_new); }   /* @b1:530A */
void obj_move_undo(obj *x)   { set_position(x, &move_old); }   /* @b1:531E */

/* A wall one step ahead? Low: jump on it (true). High: AI mode $E, turn round (false). */
bool enemy_look_ahead(obj *x)   /* @b1:532C */
{
    if (x->weapon >= 3) return false;                                   /* codes 3-7: heavy things, dynamite, whip */
    if (probe_type_skip[type_index(x->type)]) return false;             /* types 2, 4-7 and $A */
    if (GRACE(x)) { GRACE(x)--; return false; }
    col_probe_ahead(x, 0);
    if (x->z == target_obj->z) {
        u8 step = (u8)abs((s16)(col_query.new.x - col_query.old.x));
        if (step >= target_dx) return false;                            /* the target is nearer */
    }
    if (x->cond & 0x40) return false;
    col_query.old.y = col_query.new.y = x->y;
    col_query.old.z = col_query.new.z = x->z;
    col_query.facing = x->dir & 0x80;
    far_load_hitbox(x);
    far_col_map_check();
    if (!(col_blocked & 5)) return false;                               /* way is free */
    col_probe_ahead(x, 0);   /* @b1:53AF once more, 48 pixels higher; new y one step ahead this time */
    col_query.old.z = x->z;
    col_query.new.z = x->z + 0x30;
    col_query.facing = x->facing & 0x80;
    far_load_hitbox(x);
    far_col_map_check();
    if (!(col_blocked & 5)) {
        if (x->y < target_obj->y) return false;                         /* target further back: walk round it */
        x->state = ST_LEAP;
        LEAP_KIND(x) = 0;
        return true;
    }
    bool walks_left = x->dir & 0x80, target_left = target_side & 1;     /* @b1:53E4 */
    if (walks_left == target_left && state_of(x) != ST_CLIMB) x->ai_mode = M_DETOUR;       /* the direction is changed by the caller's wall check */
    return false;
}
