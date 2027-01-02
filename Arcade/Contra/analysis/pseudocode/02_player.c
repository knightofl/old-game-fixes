/* Players of Contra: input, movement on the floor codes of the map, aim, shots, corridor stages, death, end of a stage. Fixed ROM 8B07-9FAF and bank 6 6000-6683.
 * A monitor turned by 90 degrees: h = chip y, grows to the LEFT; v = chip x, grows DOWN. vh > 0 = to the left, vv > 0 = down.
 * The code selects the bank before every call into a bank window; that is left out here. "tail" routines of the original (JMP) are written as plain calls at the end. */
#include "contra.h"

/* ---- fields of the player record (offset from the middle, as in src/) ---- */
#define WEAPON(x)      F(x, 0x05)       /* b0-4 kind, b5 R item (fast shots), b6 higher jump (no item sets it), b7 barrier */
enum { W_RIFLE = 0x01, W_LASER = 0x02, W_MACHINE = 0x04, W_SPREAD = 0x0A, W_FIRE = 0x14, W_KIND = 0x1F, W_RAPID = 0x20, W_HIGH_JUMP = 0x40, W_BARRIER = 0x80 };
#define OLD_H(x)       F(x, 0x06)       /* position of the frame before, whole pixels */
#define OLD_V(x)       F(x, 0x07)
#define RISING(x)      F(x, 0x09)       /* 1 = floors do not count (going up, or first frame of a fall) */
#define BARRIER_T(x)   W(x, 0x0A)       /* 2047 ... 0 frames; high byte $FF = start */
#define WANT_AIM(x)    F(x, 0x15)       /* direction 0-7 the gun shall get */
#define TURN_STEPS(x)  F(x, 0x17)
#define AIM(x)         F(x, 0x18)       /* gun angle 0-31: 0 left, 8 down, 16 right, 24 up */
#define TURN_DIR(x)    F(x, 0x19)       /* +1 / -1 */
#define OLD_DIR(x)     F(x, 0x1A)
#define FIRED(x)       F(x, 0x1D)
#define POSE_T(x)      F(x, 0x1E)       /* pose is kept until 0; also timer of other states */
#define ON_PLATFORM(x) F(x, 0x1F)       /* set by foe14_carry_player */
#define LOW(x)         F(x, 0x21)       /* floor cannot be dropped through */
#define ITEM(x)        F(x, 0x22)       /* value of the item just touched */
#define FALLING_IN(x)  F(x, 0x23)       /* new player: floors and walls do not count until the feet are over free cells */
#define HIT_H(x)       F(x, 0x2A)
#define HIT_V(x)       F(x, 0x2B)
#define AIR(x)         F(x, 0x2C)       /* frames left under water */
#define CORRIDOR(x)    F(x, 0x2D)       /* 1 = control of the base stages */
#define FEET_CODE(x)   F(x, 0x2F)
#define BEAM_H(x)      F(x, 0x30)       /* start, life and speed of the last laser beam */
#define BEAM_V(x)      F(x, 0x31)
#define BEAM_LIFE(x)   F(x, 0x32)
#define BEAM_VH(x)     W(x, 0x42)
#define BEAM_VV(x)     W(x, 0x44)
#define STEP_TRIED(x)  F(x, 0x34)
#define BLINK(x)       F(x, 0x35)
#define BLINK_T(x)     F(x, 0x36)
#define LEAVING(x)     F(x, 0x37)       /* walk out of the stage: 0 no, 1 first part, 2 on the lift, 3 finished */
#define PLATFORM(x)    W(x, 0x4E)
#define PLAYER_NO(x)   ((x)->sub)       /* 0 / 1 */
#define STATE(x)       ((x)->type)
enum { ST_STAND = 0, ST_AIR = 1, ST_LYING = 2, ST_WATER = 3, ST_UNDER_WATER = 4, ST_DYING = 0xFF, ST_SHOCK = 3 /* corridor */ };
/* direction x->dir: b0-2 0 left, 1 left-down, 2 down, 3 right-down, 4 right, 5 right-up, 6 up, 7 left-up; b7 body faces left */
enum { D_DOWN = 2, D_RIGHT = 4, D_UP = 6, D_LEFT = 0x80, D_NONE = 0xFF };
/* input bits */
enum { I_LEFT = 1, I_RIGHT = 2, I_UP = 4, I_DOWN = 8, I_MOVE = 0x0F, I_FIRE = 0x10, I_JUMP = 0x20 };
enum { ST_SCROLL_SIDE = 3, ST_CORRIDOR = 5, ST_STILL = 0, ST_SCROLL_UP = 1 };     /* stage_type */

/* ---- fields of a player shot ---- */
#define S_LIFE(s)      (*(u8 *)&(s)->step)    /* -0E time, corridor: height where it ends */
#define S_CLASS(s)     ((s)->sub)             /* -0D corridor: 0 fired lying, 1 standing, 2 in the air; impact: step -1 ... 4 */
#define S_PHASE(s)     ((s)->f2)              /* laser: segments still to come; fire: angle on the circle */
#define S_WEAPON(s)    ((s)->f7)              /* weapon bits 0-5; 8 = impact */
#define S_HIT(s)       W(s, 0x05)             /* hit centre h, v */

extern u8 cur_input, cur_input_prev, p1_input, p2_input, p1_input_prev, p2_input_prev, sys_input, sys_input_prev, sys_input_prev2, sys_input_prev3, shadow_coin, coin_edges, credits, credit_event, attract_step;
extern u8 boss_dead, fight_lock, stage_time, player_died, maze_walk, maze_dir, stage_clear, room_time_up, all_players_out, continue_request, join_request, p1_lives, p2_lives, exit_players;
extern u8 room_exit_dir, room_move_timer, room_exit_heading, walk_away_step, scroll_pushed /* 5B09 */, p1_state, p2_state;
extern s8 auto_scroll;
extern u16 scroll_x_want, scroll_y_want, bg_scroll_x_want, bg_scroll_y_want;    /* 8.8, chip 1 and chip 2, for the next frame */
extern u8 lift_left_go, lift_right_go; extern s16 lift_left_speed, lift_right_speed;
extern struct { u8 weapon, barrier; } weapon_store[2];
extern struct { u16 h, v; } fire_centre[18];     /* 5B10: centre of the circle of each fire shot */
extern u8 IO_SYSTEM, IO_P1, IO_P2, IO_COIN_COUNTER;

extern void obj_animate(obj *x), script_set(obj *x, const u8 *script), script_set_body(obj *x, const u16 *tbl), script_set_upper(obj *x, const u16 *tbl), script_set_by_dir(obj *x, const u16 *tbl);
extern void player_set_body(obj *x, const u16 *tbl);    /* @BDDD, used by the two *_anim_body here */
extern u8 map_type_at(u8 h, u8 v);              /* floor code of the map */
extern u8 platform_find(u8 h, u8 v, obj **found, u16 *speed_h, u16 *speed_v);      /* objects that can be stood on (platform type 19: code 4) */
static u8 platform_at(u8 h, u8 v);              /* the same, speeds in floor_vh, floor_vv */
extern s16 floor_vh, floor_vv;                  /* tmpa6, tmpa4 */
extern bool maze_dir_blocked(u8 heading);
extern void aim_velocity(u8 h, u8 v, u8 to_h, u8 to_v); extern s16 aim_speed_y /* sideways */, aim_speed_x /* height */;
extern void join_players(void), base_timer_start(void), lives_draw_one(u8 lives, u16 tile_address), player_get_input(obj *x);
extern void pl_anim_ground(obj *x), pl_anim_state2(obj *x), pl_anim_state3(obj *x);      /* firing poses, 9FB1- */
/* animation tables in bank A: [player] -> [weapon & 6] -> script, the first two [player] -> [state] -> [weapon & 6] */
extern const u16 player_body_by_state[], corridor_body_by_state[], player_body_stand[], player_legs_stand[], player_body_up[], player_legs_up[], player_legs_run[], 
    player_body_jump[], player_landing[], player_climb_out[], player_splash[], player_dive[], player_lying_back[], player_stand_back[], player_dying_side[], 
    player_dying_back[], player_dying_water[], player_shock[], corridor_body_walk_away[], corridor_legs_walk_away[], corridor_legs_run_fire[], corridor_stand_fire[], 
    corridor_lying_fire[], stage_end_body_walk_away[], stage_end_legs_walk_away[], pshot_rifle_pics[], pshot_machine_gun_pics[], pshot_laser_pics[], 
    pshot_laser_mid_pics[], pshot_laser_end_pics[];
extern const u16 cpshot_laser_pics[], cpshot_laser_mid_pics[], cpshot_laser_end_pics[];
extern const u8 pshot_flash_script[], pshot_spread_script[];

static void player_update(obj *x), shots_update(void), scroll_auto(void), player_run_state(obj *x), player_items(obj *x), player_dispatch(obj *x), player_normal(obj *x), player_st_dying(obj *x);
static void player_st_under_water(obj *x), player_st_water(obj *x), player_st_lying(obj *x), player_st_stand(obj *x), player_st_air(obj *x);
static void player_lie_down(obj *x), player_stop(obj *x), player_stand_fire(obj *x), player_no_shot(obj *x), player_locked(obj *x), player_floor_object(obj *x), player_follow_scroll(obj *x);
static void player_after_move(obj *x), player_floor_test(obj *x), player_in_air(obj *x), player_fall(obj *x), floor_solid(obj *x), player_landed(obj *x), player_fit_floor(obj *x);
static void player_jump(obj *x), player_start_fall(obj *x), player_move(obj *x), player_shoot(obj *x), player_redraw(obj *x), laser_extend(obj *x), player_play(obj *x), player_play_mode(obj *x);
static void player_corridor(obj *x), corridor_normal(obj *x), corridor_stop(obj *x), corridor_stop_fire(obj *x), corridor_st_stand(obj *x), corridor_side(obj *x, u8 d), corridor_up(obj *x), corridor_jump(obj *x);
static void corridor_move(obj *x), corridor_move_free(obj *x), corridor_landed(obj *x), corridor_exit(obj *x), corridor_gravity(obj *x), corridor_shoot(obj *x), corridor_no_shot(obj *x), corridor_shot_pose(obj *x), corridor_anim_body(obj *x), corridor_lie_down(obj *x);
static void stage_end_start(obj *x), stage_end_run(obj *x), weapon_save(obj *x), plr_leave_stage(obj *x), plr_wait_leave(void);
static void shot_move(obj *s), shot_impact(obj *s), shot_far_start(obj *x, obj *s), shot_side_init(obj *x, obj *s), shot_side_start(obj *x, obj *s), plr_aim_turn(obj *x), plr_aim_set(obj *x);
static void orbit_update(obj *x), orbit_start(obj *part), plr_blink(obj *x), plr_scroll(obj *x);

extern u8 bcd_add(u8 a, u8 b, u8 *carry);
static void plr_check_low(obj *x), plr_move(obj *x), player_kill(obj *x), shot_beam_copy(obj *x, obj *u), shot_run(obj *s), shot_spiral_move(obj *s), lift_move(obj *o, s16 speed);
static void corridor_arrive(obj *x), corridor_st_air(obj *x), corridor_st_lying(obj *x), corridor_st_shock(obj *x), corridor_shoot_laser(obj *x), corridor_shoot_spread(obj *x);
static u16 shot_far_target(obj *x, obj *s);

static u8 platform_at(u8 h, u8 v) { obj *found; return platform_find(h, v, &found, (u16 *)&floor_vh, (u16 *)&floor_vv); }
static inline u32 s32_from(s16 v) { return (u32)(int32_t)v; }
static inline void add_h(obj *o, s16 d) { o->h += d; }
static inline void add_v(obj *o, s16 d) { o->v += d; }
static inline void sub_px(u16 *w, u8 px) { *w -= px << 8; }           /* SUBA on the high byte */
static inline void set_px(u16 *w, u8 px) { *w = px << 8 | (*w & 0xFF); }
static inline u8 mid_h(obj *x) { return PX(x->h) + 0x10; }            /* test point: middle of the body, */
static inline u8 feet_v(obj *x) { return PX(x->v) + 0x20; }           /* 32 pixels below the upper edge */
static inline obj *other_player(obj *x) { return x == &player1 ? &player2 : &player1; }
static inline obj *player_shots(obj *x) { return shot(PLAYER_NO(x) ? 9 : 0); }     /* 9 records each */
static inline obj *part(obj *x, int n) { return (obj *)((u8 *)x + 0x18 * n); }

/* ===================================== the frame ===================================== */
static void players_update(void)   /* @8B07 */
{
    scroll_pushed = 0;                          /* nobody has moved the picture yet */
    player_update(&player1); player_update(&player2);
    shots_update();                             /* after the players: new shots move at once */
    scroll_auto();
}

static void player_update(obj *x)   /* @8B1F */
{
    if (!x->status) return;
    player_run_state(x);
    OLD_H(x) = PX(x->h); OLD_V(x) = PX(x->v);   /* @8B29: way back out of a wall */
    HIT_H(x) = PX(x->h) + 0x10; HIT_V(x) = PX(x->v) + 0x08;
    if (STATE(x) == ST_LYING) HIT_V(x) += 0x10;
}

static void player_run_state(obj *x)   /* @8B3E */ { plr_blink(x); player_items(x); player_dispatch(x); }

static void player_dispatch(obj *x)   /* @9B54 */
{
    if (STATE(x) == ST_DYING) { player_st_dying(x); return; }
    if (LEAVING(x)) { stage_end_run(x); return; }
    if (!boss_dead) { player_play(x); return; }
    x->status = 0x81;                           /* the stage is won: nothing hits any more */
    if (STATE(x) == ST_AIR) { player_play_mode(x); return; }     /* finish the jump with the last input */
    weapon_save(x);
    LEAVING(x)++; POSE_T(x)++;
    stage_end_start(x);                         /* table stage_end_start_table by stage */
}

static void player_play(obj *x)   /* @9D7F */
{
    player_get_input(x);                        /* joystick or demo script -> cur_input, cur_input_prev */
    if (!WEAPON(x)) {                           /* new record */
        u8 w = weapon_store[PLAYER_NO(x)].weapon, b = weapon_store[PLAYER_NO(x)].barrier;
        if (!w && !b) w = W_RIFLE;
        WEAPON(x) = w; F(x, 0x0A) = b;          /* high byte of the barrier time only */
        if (b) orbit_start(part(x, 4));         /* @9D9D, parts at +$60 */
    }
    player_play_mode(x);
}
static void player_play_mode(obj *x)   /* @9DA0 */
{
    if (!CORRIDOR(x) && stage_type != ST_CORRIDOR) { player_normal(x); return; }
    if (!CORRIDOR(x)) CORRIDOR(x)++;
    player_corridor(x);
}
static void weapon_save(obj *x)   /* @9DB5 */
{
    weapon_store[PLAYER_NO(x)].weapon = WEAPON(x) ? WEAPON(x) : W_RIFLE;
    weapon_store[PLAYER_NO(x)].barrier = F(x, 0x0A);
}

/* ===================================== normal stages ===================================== */
static const u8 input_dir_table[16] = { D_NONE, D_LEFT, D_RIGHT, D_NONE, D_UP, 0x87, 5, D_UP, D_DOWN, 0x81, 3, D_DOWN, D_NONE, D_LEFT, D_RIGHT, D_NONE };   /* @8E3B  left+right+up counts as up, left+right+down as down */
static const s16 run_speed_slow[8] = { 0x100, 0x100, 0, -0x100, -0x100, -0x100, 0, 0x100 };        /* @8E4B stage type 3 */
static const s16 run_speed_fast[8] = { 0x180, 0x180, 0, -0x180, -0x180, -0x180, 0, 0x180 };        /* @8E5B */
static s16 run_speed(u8 dir) { return (stage_type == ST_SCROLL_SIDE ? run_speed_slow : run_speed_fast)[dir & 7]; }
static u8 dir_now(void) { return input_dir_table[cur_input & I_MOVE]; }
static u8 keep_side(obj *x, u8 d) { return x->dir & 0x80 ? d | 0x80 : d; }

static void player_turn_gun(obj *x)   /* @8E6B */ { plr_aim_turn(x); }
static void player_set_gun(obj *x)   /* @8E73 */ { plr_aim_set(x); }
static void player_anim_body(obj *x)   /* @9173 */ { player_set_body(x, player_body_by_state); }

static void player_normal(obj *x)   /* @8B47 */
{
    plr_check_low(x);
    FIRED(x) = 0;
    OLD_DIR(x) = x->dir & 0x0F;
    if (TURN_STEPS(x) && !(frame_count & 7)) { TURN_STEPS(x)--; AIM(x) = (AIM(x) + TURN_DIR(x)) & 0x1F; }     /* one of 32 steps every 8 frames */
    switch ((s8)STATE(x)) {                     /* @8B6D */
    case -1: player_st_dying(x); break;         /* never taken: player_dispatch has caught it */
    case ST_STAND: player_st_stand(x); break;
    case ST_AIR: player_st_air(x); break;
    case ST_LYING: player_st_lying(x); break;
    case ST_WATER: player_st_water(x); break;
    case ST_UNDER_WATER: player_st_under_water(x); break;
    }
}

static void player_st_under_water(obj *x)   /* @8B81 */
{
    if (POSE_T(x)) {                            /* 12 frames of diving */
        if (--POSE_T(x)) { player_locked(x); return; }
        x->status &= 0xBF;                      /* nothing hits below the surface */
        AIR(x) = 0x5F;                          /* 95 frames */
        x->dir = keep_side(x, D_DOWN);
        player_anim_body(x); player_floor_object(x); return;
    }
    if (--AIR(x)) {
        if (!(cur_input & I_MOVE)) { player_floor_object(x); return; }
        u8 d = dir_now();
        if (d == D_NONE) { player_floor_object(x); return; }
        if (d != D_UP) {
            if (d != x->dir) { x->dir = d; player_anim_body(x); player_floor_object(x); return; }     /* first only turn */
            x->vh = run_speed(d); x->vv = 0;    /* then swim */
            player_move(x); return;
        }
    }
    sound_request(0x37);                        /* @8BC8: come up */
    STATE(x) = ST_WATER; x->status |= 0x40;
    player_anim_body(x);
    x->vh = x->vv = 0;                          /* shares @8C29 with player_st_water */
    if (cur_input & I_FIRE) player_shoot(x); else player_floor_object(x);
}

static void player_st_water(obj *x)   /* @8C01 */
{
    if (POSE_T(x) && --POSE_T(x)) { player_locked(x); return; }        /* splash */
    if (!(cur_input & I_MOVE)) {                /* @8C13 */
        u8 d = x->dir & 0x80 ? D_LEFT : D_RIGHT;
        if (d != x->dir) { x->dir = d; WANT_AIM(x) = d & 0x0F; player_turn_gun(x); player_anim_body(x); }
        x->vh = x->vv = 0;
        if (cur_input & I_FIRE) player_shoot(x); else player_floor_object(x);
        return;
    }
    u8 d = dir_now();
    if (d != D_NONE) {
        if (d != D_UP && cur_input & I_DOWN) {  /* down, also with left or right: dive */
            sound_request(0x37);
            STATE(x) = ST_UNDER_WATER; POSE_T(x) = 0x0C;
            script_set_body(x, player_dive); player_floor_object(x); return;
        }
        if (d == D_UP) d = keep_side(x, D_UP);
        if (d != x->dir) { x->dir = d; WANT_AIM(x) = d & 0x0F; player_anim_body(x); player_turn_gun(x); }      /* @8C96 */
        x->vh = run_speed(d); x->vv = 0;
    }
    if (cur_input & I_FIRE) player_shoot(x); else player_move(x);
}

static void player_st_lying(obj *x)   /* @8CBE */
{
    if (POSE_T(x)) {
        if (--POSE_T(x)) player_locked(x); else player_lie_down(x);
        return;
    }
    if (cur_input & (I_LEFT | I_RIGHT | I_UP)) { STATE(x) = ST_STAND; cur_input_prev = 0; player_st_stand(x); return; }     /* continues at @8DA6; POSE_T is 0 and a direction is held, so this is the same */
    if (!(cur_input & I_DOWN)) { player_stop(x); return; }
    if (cur_input & I_JUMP) { player_jump(x); return; }
    player_stand_fire(x);
}
static void player_lie_down(obj *x)   /* @8CCA */
{
    STATE(x) = ST_LYING;
    if (stage_type == ST_STILL && OLD_DIR(x) == D_UP) {        /* boss room, was looking up */
        script_set_body(x, player_lying_back); AIM(x) = 0x18;
    } else {
        OLD_DIR(x) = 2;                         /* @8CD2 */
        player_anim_body(x);
        AIM(x) = x->dir & 0x80 ? 0 : 0x10;
    }
    TURN_STEPS(x) = 0;
    player_floor_object(x);
}

static void player_stop(obj *x)   /* @8D19 */
{
    STATE(x) = ST_STAND;
    if (stage_type != ST_STILL) {
        x->dir = x->dir & 0x80 ? D_LEFT : D_RIGHT; WANT_AIM(x) = x->dir & 4;
        player_set_gun(x);
        script_set_body(x, player_body_stand); script_set_upper(x, player_legs_stand);
    } else {
        x->dir = WANT_AIM(x) = D_UP;            /* fixed pictures: always look up */
        player_set_gun(x);
        script_set_body(x, player_stand_back);
    }
    x->vh = x->vv = 0;
    player_stand_fire(x);
}
static void player_stand_fire(obj *x)   /* @8D55 */
{
    if (cur_input & I_FIRE) { player_shoot(x); return; }
    if (ON_PLATFORM(x)) { player_follow_scroll(x); return; }
    u8 h = PX(x->h) - scroll_dy + 0x10, v = PX(x->v) - scroll_dx + 0x20;       /* the map has scrolled already, the player not yet */
    if (map_type_at(h, v)) { player_follow_scroll(x); return; }
    if (!platform_at(h, v)) { player_start_fall(x); return; }
    player_floor_object(x);                     /* enters at @8ECC with the result */
}

static void player_st_stand(obj *x)   /* @8D85 */
{
    if (POSE_T(x)) {
        if (--POSE_T(x)) { player_locked(x); return; }
        cur_input_prev = 0;                     /* held directions count as new */
    } else if (!(cur_input & (I_JUMP | I_MOVE))) {
        if (cur_input_prev & (I_JUMP | I_MOVE)) player_stop(x); else player_stand_fire(x);
        return;
    }
    /* @8DA6 */
    if (cur_input & I_JUMP) { player_jump(x); return; }
    u8 d = dir_now();
    if (!(cur_input & I_MOVE) || d == D_NONE) { player_stop(x); return; }
    if (d == D_DOWN) { player_lie_down(x); return; }
    bool turned = true;
    if (d == D_UP && stage_type == ST_STILL) {
        x->dir = WANT_AIM(x) = d; script_set_body(x, player_stand_back);
    } else {
        if (d == D_UP) d = keep_side(x, D_UP);
        if (cur_input_prev & I_MOVE && d == x->dir) turned = false;
        else {
            x->dir = d; WANT_AIM(x) = d & 7;
            if (WANT_AIM(x) == D_UP) { script_set_body(x, player_body_up); script_set_upper(x, player_legs_up); }
            else { player_anim_body(x); script_set_upper(x, player_legs_run); }
        }
    }
    if (turned) player_turn_gun(x);
    x->vh = run_speed(x->dir); x->vv = 0;       /* up: speed 0 */
    if (cur_input & I_FIRE) player_shoot(x); else player_move(x);
}

static void player_no_shot(obj *x)   /* @8E7B */
{
    if (STATE(x) == ST_AIR) player_move(x);
    else if (STATE(x) == ST_LYING) player_floor_object(x);
    else if (cur_input & I_MOVE) player_move(x);
    else player_floor_object(x);
}
static void player_locked(obj *x)   /* @8E91 */
{
    if (!PX(x->vh)) { player_floor_object(x); return; }        /* high byte only */
    x->vv = 0;
    if (!(cur_input & I_FIRE)) { player_move(x); return; }
    if (cur_input & I_MOVE && dir_now() != D_NONE) { WANT_AIM(x) = dir_now() & 7; player_turn_gun(x); }
    player_shoot(x);
}

/* No movement of his own: carried by a moving floor, then by the scroll. */
static void player_floor_object(obj *x)   /* @8EBD */
{
    if (platform_at(PX(x->h) - scroll_dy + 0x10, PX(x->v) - scroll_dx + 0x20) == 4) {
        add_h(x, floor_vh); add_v(x, floor_vv);
        floor_solid(x);                         /* called as a subroutine: @8ED0 */
    }
    player_follow_scroll(x);
}
static void player_follow_scroll(obj *x)   /* @8ED3 */
{
    sub_px(&x->v, scroll_dx); sub_px(&x->h, scroll_dy);
    if (PX(x->h) > 0xD8) set_px(&x->h, 0xD8);   /* left border */
    obj_animate(x);
}

/* ---- the ground. Codes of the cells of the type map ($4800) and of objects:
 * 0 free                    1 ledge: open from below, can be dropped through         2 water surface (stage 0)
 * 3 wall, blocks sideways   4 moving platform (only from objects, type 19)           5 like 3 with a counter, not while rising; in no map of the game
 * 6 floor without a way down   7 block, also from below: outer wall of the hangar in stage 6, distance $D18-$D27
 * Stages: 0: 1 2 3   2, 5: 1   3: 1 3 6   6: 1 3 6 7   1, 4: not asked. ---- */
static void player_after_move(obj *x)   /* @8EE8 */
{
    if (x->flags & 1) { obj_animate(x); return; }              /* above the picture */
    if (PX(x->v) > 0xE0) {
        if (boss_dead) obj_animate(x); else player_kill(x);
        return;
    }
    if (!ON_PLATFORM(x)) { player_floor_test(x); return; }
    if (STATE(x)) { STATE(x) = ST_STAND; player_landed(x); return; }           /* player_on_platform @9073 */
    if (PX(x->h) > 0xD8) set_px(&x->h, 0xD8);
    obj_animate(x);
}

static void player_floor_test(obj *x)   /* @8F06 */
{
    for (;;) {                                  /* codes 3, 5, 7 change the position and test again */
        u8 c = map_type_at(mid_h(x), feet_v(x));
        if (!c) c = platform_at(mid_h(x), feet_v(x));        /* the map has priority */
        FEET_CODE(x) = c;
        switch (c) {                            /* floor_code_table @8F23 */
        case 0: FALLING_IN(x) = 0; player_in_air(x); return;                   /* floor_air @8F33 */
        case 4: add_h(x, floor_vh); add_v(x, floor_vv); floor_solid(x); return;                /* floor_moving @9023 */
        case 6: LOW(x) = 1; floor_solid(x); return;                            /* floor_bottom @904F */
        case 1: floor_solid(x); return;
        case 2: {                               /* floor_water @8FC8 */
            if (boss_dead) {
                if (STATE(x) == ST_AIR) goto step;
                x->vh = -0x100; x->vv = -0x200; STATE(x) = ST_AIR;             /* no swimming at the end: hop to the right */
                script_set_body(x, player_body_jump); return;
            }
            if (STATE(x) == ST_LYING) return;   /* player_water_nop @8FF9 */
            if (STATE(x) >= ST_WATER) { obj_animate(x); return; }
            if (STATE(x) == ST_AIR) { player_fit_floor(x); FALLING_IN(x) = 0; }
            sound_request(0x37);                /* player_enter_water @8FE5 */
            STATE(x) = ST_WATER; POSE_T(x) = 0x0C; script_set_body(x, player_splash);
            return; }
        case 3:                                 /* floor_wall @9013 */
            if (FALLING_IN(x)) { player_in_air(x); return; }
            x->h = (OLD_H(x) << 8 | OLD_V(x)) - (scroll_dy << 8);              /* the old v lands in the fraction */
            continue;                           /* BUG: no limit. Who sinks into a wall from above stays in this loop until the watchdog bites */
        case 5: step:                           /* floor_step @9032 */
            if (RISING(x)) { obj_animate(x); return; }
            x->h = (OLD_H(x) << 8 | OLD_V(x)) - (scroll_dy << 8);
            if (!STEP_TRIED(x)) { STEP_TRIED(x)++; continue; }
            STEP_TRIED(x) = 0; obj_animate(x); return;
        case 7:                                 /* floor_block @9057 */
            if (FALLING_IN(x)) { player_in_air(x); return; }
            x->h = (OLD_H(x) << 8 | OLD_V(x)) - (scroll_dy << 8);
            if (x->vv < 0) x->v = (OLD_V(x) << 8 | F(x, 8)) - (scroll_dx << 8);        /* fraction = status byte of the second part */
            continue;
        }
    }
}

static void player_in_air(obj *x)   /* @8F36 */
{
    if (x->vv >= 0) RISING(x) = 0;              /* from now on floors count */
    obj_animate(x);
    if (STATE(x) == ST_AIR) return;
    x->vh = x->dir & 0x80 ? 0x100 : -0x100;     /* ran over an edge */
    x->vv = 0;
    player_fall(x);
}
static void player_fall(obj *x)   /* @8F54 */
{
    RISING(x) = 1;                              /* BUG: also for a plain fall; who steps back at once sinks through the ledge */
    STATE(x) = ST_AIR;
    script_set_body(x, player_body_jump);       /* the turning jump picture */
}
static void floor_solid(obj *x)   /* @8F60 */
{
    switch (STATE(x)) {
    case ST_AIR:                                /* player_land @8F72 */
        if (RISING(x)) { obj_animate(x); return; }             /* pass through from below */
        player_fit_floor(x); player_landed(x); return;
    case ST_WATER: case ST_UNDER_WATER:         /* player_leave_water @8FB6 */
        sound_request(0x37); STATE(x) = ST_STAND; POSE_T(x) = 0x1D;
        script_set_body(x, player_climb_out); return;          /* from under water: b6 of the status comes back with the next movement, @b6:6414 */
    default: obj_animate(x);
    }
}
static void player_landed(obj *x)   /* @8F7B */
{
    FALLING_IN(x) = 0; STATE(x) = ST_STAND;
    sound_request(0x05); POSE_T(x) = 3; script_set_body(x, player_landing);
}
/* Down from the old height, pixel by pixel, to the first cell or object that is not free. */
static void player_fit_floor(obj *x)   /* @8F90 */
{
    while (!ON_PLATFORM(x)) {
        u8 v = ++OLD_V(x) + 0x1F;
        if (!map_type_at(mid_h(x), v) && !platform_at(mid_h(x), v)) continue;
        x->v = (OLD_V(x) << 8) - (u16)((u8)scroll_dx << 8 | (u8)scroll_dy);    /* @8FB1: word subtraction, scroll_dy gets into the fraction: one pixel higher while the picture moves sideways */
        return;
    }
}

static const s8 jump_speed_table[4] = { 0, 1, -1, 0 };   /* @90DD left / right */
static void player_jump(obj *x)   /* @9089 */
{
    if (!(cur_input & (I_LEFT | I_RIGHT | I_UP)) && cur_input & I_DOWN) {      /* player_drop @90E1 */
        if (LOW(x) || ON_PLATFORM(x)) { player_lie_down(x); return; }
        x->v += 0x1000;                         /* 16 pixels: out of the ledge */
        player_start_fall(x); return;
    }
    x->vh = jump_speed_table[cur_input & 3] << 8;
    x->vv = -0x400;                             /* 66 pixels high; next frames give the sideways speed of running */
    if (WEAPON(x) & W_HIGH_JUMP) x->vv -= 0x100;               /* 102 pixels; never set in the game */
    u8 d = dir_now();
    if (cur_input & I_MOVE && d != D_NONE) x->dir = d == D_UP ? keep_side(x, d) : d;
    ON_PLATFORM(x) = 0; PLATFORM(x) = 0;
    RISING(x) = 1; STATE(x) = ST_AIR;
    player_anim_body(x);
    player_move(x);
}
static void player_start_fall(obj *x)   /* @90F5 */ { x->vh = x->vv = 0; player_fall(x); player_floor_object(x); }

static void player_st_air(obj *x)   /* @9101 */
{
    u8 d = dir_now();
    if (cur_input & I_MOVE && d != D_NONE) {
        if (d == D_DOWN || d == D_UP) d |= x->dir & 0x80;
        if (!(cur_input_prev & I_MOVE) || d != x->dir) { x->dir = d; WANT_AIM(x) = d & 7; player_turn_gun(x); }
        x->vh = run_speed(d);                   /* full control in the air; up or down: stop */
    }
    s16 v = x->vv + 0x20;                       /* gravity 1/8 pixel per frame */
    if (PX(v) != 8) x->vv = v;
    if (!(cur_input & I_FIRE) || (AIM(x) > 0x11 && PX(x->v) <= 0x15) || x->flags & 1) { player_move(x); return; }      /* no shots upwards at the upper border */
    player_shoot(x);
}

static void player_move(obj *x)   /* @9415 */ { plr_move(x); player_after_move(x); }

/* ===================================== items, barrier ===================================== */
/* item value by variant (item_pickup_codes F4E7): 0 "R" $20, 1 laser $02, 2 machine gun $04, 3 "S" $0A, 4 "F" $14, 5 "B" $80 */
static void player_items(obj *x)   /* @9181 */
{
    u8 i = ITEM(x);
    if (i) {
        sound_request(0x35);
        if (!(i & W_KIND)) {
            if (i & W_BARRIER) F(x, 0x0A) = 0xFF;              /* start, see orbit_update */
            WEAPON(x) |= i;
        } else {
            WEAPON(x) = (WEAPON(x) & 0xE0) | i; /* R and barrier stay */
            if (!boss_dead && !(STATE(x) & 5)) player_redraw(x);               /* states 0 and 2 */
        }
        ITEM(x) = 0;
    }
    laser_extend(x);
    orbit_update(x);                            /* by way of player_barrier @9405 */
}
static void player_redraw(obj *x)   /* @91C1 */
{
    if (CORRIDOR(x)) {
        if (!(cur_input & (I_LEFT | I_RIGHT | I_DOWN))) { script_set_body(x, player_stand_back); return; }
        corridor_anim_body(x);
    } else {
        if (!(cur_input & I_MOVE)) { script_set_body(x, player_body_stand); script_set_upper(x, player_legs_stand); return; }
        if (!(cur_input & (I_LEFT | I_RIGHT | I_DOWN))) { script_set_body(x, player_body_up); script_set_upper(x, player_legs_up); return; }
        player_anim_body(x);
    }
    if (STATE(x) == ST_STAND) script_set_upper(x, player_legs_run);
}

/* The first shot record counts the beam: 8 further pieces, one every second frame. */
static void laser_extend(obj *x)   /* @9213 */
{
    if ((WEAPON(x) & W_KIND) != W_LASER) return;
    obj *y = player_shots(x);
    if (!S_PHASE(y) || --S_PHASE(y) & 1) return;
    for (int i = 1; i <= 8; i++) {
        obj *u = part(y, i);
        if (u->status & 0x80) continue;
        shot_beam_copy(x, u);                   /* laser_add_segment @9248 */
        if (!CORRIDOR(x)) script_set_by_dir(u, S_PHASE(y) ? pshot_laser_mid_pics : pshot_laser_end_pics);
        else script_set_by_dir(u, S_PHASE(y) ? cpshot_laser_mid_pics : cpshot_laser_end_pics);
        return;
    }
}

/* ===================================== player shots ===================================== */
static void shots_update(void)   /* @9277 */
{
    extern u8 shot_no;                          /* tmp54, for the circle centres */
    for (shot_no = 0; shot_no < 18; shot_no++) {
        obj *s = shot(shot_no);
        if (!(s->status & 0x80)) continue;
        shot_run(s);
        if (S_WEAPON(s) != 8 && S_WEAPON(s) & (W_RAPID | 8 | 2)) shot_move(s);         /* second step: with "R"; laser and spread always, so "R" changes nothing for them */
    }
}
static void shot_run(obj *s)   /* @929E */
{
    static const u8 laser_colours[4] = { 0x00, 0x10, 0x00, 0x20 };             /* @929A */
    u8 w = S_WEAPON(s);
    if (w == 8) { shot_impact(s); return; }
    if (w & 0x1A) {                             /* not rifle and machine gun: flicker, colour in the high nibble */
        s->attr &= 0x0F;
        if (w & 0x10) s->attr |= frame_count & 1 ? 0x10 : 0x00;                /* fire */
        else if (w & 8) { obj_animate(s); s->attr |= frame_count & 1 ? 0x40 : 0x00; }          /* spread shot grows. The rotates at @92D6 also bring in the carry obj_animate left: + $20 */
        else s->attr |= laser_colours[(frame_count & 0x0C) >> 2];
    }
    shot_move(s);
}
static void shot_hit_centre(obj *s), shot_limits(obj *s), shot_remove(obj *s), shot_flash_corridor(obj *s);
static void shot_move(obj *s)   /* @92DE */
{
    if (S_WEAPON(s) == 8) { shot_impact(s); return; }
    if ((S_WEAPON(s) & W_KIND) == W_FIRE) shot_spiral_move(s);                 /* by way of shot_fire_circle @9361 */
    else {
        s->h += s->vh;
        u32 v = ((s->flags & 1) << 16 | s->v) + (s32_from(s->vv));
        s->v = v; s->flags = (s->flags & 0xFE) | (v >> 16 & 1);
    }
    shot_hit_centre(s);
}
static void shot_hit_centre(obj *s)   /* @9309 */
{
    u8 dh = 4, dv = 4;
    if (stage_type == ST_CORRIDOR) dh = 8; else if (S_WEAPON(s) & 2) dv = 8;    /* laser and spread */
    S_HIT(s) = (u8)(PX(s->h) + dh) << 8 | (u8)(PX(s->v) + dv);
    shot_limits(s);
}
static void shot_limits(obj *s)   /* @9328 */
{
    if (S_WEAPON(s) == 8) return;
    if (stage_type == ST_CORRIDOR) {            /* shot_corridor_end @9348: flies up the picture to the far wall */
        if (PX(s->v) > S_LIFE(s)) return;
        s->status = 0xC0;                       /* only now it can hit */
        S_LIFE(s) = 3; S_CLASS(s) = 0xFF;       /* 3 frames, impact step -1 */
        S_WEAPON(s) = 8;
        sound_request(0x14);
    } else if ((u8)(PX(s->h) + 5) <= 0x0A || s->flags & 1) shot_remove(s);     /* within 5 pixels of h 0, or v beyond 255 */
}
static void shot_remove(obj *s)   /* @9341 */ { s->status = 0; S_HIT(s) = 0; }

static void shot_scroll(obj *s)   /* @93DE */ { sub_px(&s->h, scroll_dy); sub_px(&s->v, scroll_dx); shot_limits(s); }

static void shot_impact(obj *s)   /* @936C */
{
    switch ((s8)S_CLASS(s)) {                   /* shot_impact_table @9376 */
    case -1:                                    /* shot_impact_wall @9380 */
        if (--S_LIFE(s)) return;
        s->status = 0x80; S_CLASS(s) = 4;
        s->h += 0x400; s->v -= 0x200;
        shot_flash_corridor(s); return;
    case 0:                                     /* shot_ricochet_start @939B */
        S_CLASS(s)++; S_LIFE(s) = 3;
        if (frame_count & 1) { s->vh = 0x300; s->vv = -0x200; } else { s->vh = 0x100; s->vv = -0x300; }
        return;
    case 1:                                     /* shot_ricochet @93BD */
        add_h(s, s->vh); add_v(s, s->vv);
        shot_scroll(s);
        if (!--S_LIFE(s)) S_CLASS(s)++;
        return;
    case 2:                                     /* shot_flash_start @93D2 */
        S_CLASS(s)++; S_LIFE(s) = 0x20;
        script_set(s, pshot_flash_script); shot_scroll(s); return;
    case 3:                                     /* shot_flash @93ED */
        if (!--S_LIFE(s)) { shot_remove(s); return; }
        obj_animate(s); shot_scroll(s); return;
    case 4: shot_flash_corridor(s); return;
    }
}
static void shot_flash_corridor(obj *s)   /* @93F8 */ { script_set(s, pshot_flash_script); S_LIFE(s) = 0x20; S_CLASS(s)--; }

/* ---- button 1 in the normal stages ---- */
static const u8 shot_flip_8[8] = { 0x22, 0x21, 0x00, 0x01, 0x02, 0x11, 0x10, 0x31 };           /* @9E50 angle / 4 -> b0-3 picture, b4-5 flips */
static const u8 shot_flip_16[16] = { 0x20, 0x11, 0x12, 0x13, 0x14, 0x33, 0x32, 0x31, 0x00, 0x21, 0x22, 0x23, 0x24, 0x03, 0x02, 0x01 };        /* @9E58 */
static const u8 fire_phase_table[8] = { 0x0C, 0x0A, 0x08, 0x06, 0x04, 0x02, 0x00, 0x0E };      /* @9EB8 */
static const s8 spread_angles[5] = { 0, 2, -2, 1, -1 };        /* @9F92 offset of the next shot, index = shots still to make - 1 */

/* A new press, or every 4th frame with the machine gun. */
static bool shot_due(obj *x) { return !(cur_input_prev & I_FIRE) || ((WEAPON(x) & W_KIND) == W_MACHINE && !(frame_count & 3)); }
static int free_shot(obj *x)                    /* 0-8, -1 = none */
{
    for (int i = 0; i < 9; i++) if (!(part(player_shots(x), i)->status & 0x80)) return i;
    return -1;
}
static void player_shot_pose(obj *x)   /* @9FA2 */
{
    if (POSE_T(x)) { player_move(x); return; }
    switch (STATE(x)) {                         /* pl_anim_state_table 9FB1 */
    case ST_STAND: pl_anim_ground(x); break; case ST_AIR: player_move(x); break; case ST_LYING: pl_anim_state2(x); break; case ST_WATER: pl_anim_state3(x); break;
    }
}
static void shoot_laser(obj *x), shoot_spread(obj *x);
static void player_shoot(obj *x)   /* @9DC8 */
{
    if (!shot_due(x)) { player_no_shot(x); return; }
    if (WEAPON(x) & 2) { if (WEAPON(x) & 8) shoot_spread(x); else shoot_laser(x); return; }
    int n = free_shot(x);
    if (n < 0) { player_no_shot(x); return; }
    obj *s = part(player_shots(x), n);
    s->dir = shot_flip_8[AIM(x) >> 2];
    if (WEAPON(x) & 0x10) {                     /* shoot_fire @9E68 */
        S_PHASE(s) = fire_phase_table[x->dir & 7];
        sound_request(0x12);
        s->code = 0x3F; s->attr = 0x01; s->flags = 0x80; s->kind = 0x0C;
        shot_side_init(x, s); shot_side_start(x, s);
        fire_centre[PLAYER_NO(x) * 9 + n].h = s->h + s->vh * 4;                /* the centre is 4 steps further on */
        fire_centre[PLAYER_NO(x) * 9 + n].v = s->v + s->vv * 4;
    } else {
        bool m = WEAPON(x) & 4;
        sound_request(m ? 0x11 : 0x0F);
        script_set_by_dir(s, m ? pshot_machine_gun_pics : pshot_rifle_pics);
        shot_side_init(x, s); shot_side_start(x, s);           /* shoot_start @9F97 */
    }
    player_shot_pose(x);
}
static void shoot_laser(obj *x)   /* @9EC0 */
{
    obj *s = player_shots(x);
    for (int i = 0; i < 9; i++) part(s, i)->status = 0;        /* the new beam replaces the old one */
    S_PHASE(s) = 0x10;
    sound_request(0x10);
    s->dir = shot_flip_16[AIM(x) >> 1];
    script_set_by_dir(s, pshot_laser_pics);
    shot_side_init(x, s); shot_side_start(x, s);
    BEAM_H(x) = PX(s->h); BEAM_V(x) = PX(s->v); BEAM_VH(x) = s->vh; BEAM_VV(x) = s->vv;        /* for the following pieces */
    player_shot_pose(x);
}
static void shoot_spread(obj *x)   /* @9F16 */
{
    u8 todo = 5, aim = AIM(x);
    sound_request(0x13);                        /* also when no shot is free */
    for (int i = 0; i < 9 && todo; i++) {
        obj *s = part(player_shots(x), i);
        if (s->status & 0x80) continue;
        s->dir = shot_flip_8[AIM(x) >> 2];
        script_set(s, pshot_spread_script);
        shot_side_init(x, s);                   /* speed from AIM, which is changed for each shot: 0, -1, +1, -2, +2 */
        if (todo == 5) { shot_side_start(x, s); BEAM_H(x) = PX(s->h); BEAM_V(x) = PX(s->v); }
        else { set_px(&s->h, BEAM_H(x)); set_px(&s->v, BEAM_V(x)); }           /* all start at the same muzzle; b0 of the flags (v bit 8) is not touched */
        AIM(x) = (aim + spread_angles[todo - 1]) & 0x1F;
        todo--;
    }
    AIM(x) = aim;
    if (todo != 5) player_shot_pose(x); else player_no_shot(x);
}

/* ===================================== dying ===================================== */
static void player_kill(obj *x)   /* @961C */ { x->status = 0x81; STATE(x) = ST_DYING; x->step = 0; }

static void dying_colours(obj *x) { x->attr = (x->attr & 0x0F) | 0x50; for (int i = 1; i <= 3; i++) part(x, i)->attr = x->attr; }
static void hide_parts(obj *x) { for (int i = 3; i <= 6; i++) part(x, i)->status = 0; }          /* +$38 ... +$80 */
static void dying_down(obj *x) { POSE_T(x) = boss_dead ? 0x20 : 0x40; x->step++; }              /* @953C */
static void dying_fly(obj *x), dying_lie(obj *x), dying_next_life(obj *x);

static void player_st_dying(obj *x)   /* @9428 */
{
    switch (x->step) {                          /* player_dying_table @9430 */
    case 0:                                     /* dying_start @943A */
        x->step++;
        sound_request(0x39);
        x->vv = -0x2C0;
        if (stage_type != ST_STILL && stage_type != ST_CORRIDOR) { x->vh = x->dir & 0x80 ? -0x80 : 0x80; script_set_body(x, player_dying_side); }        /* backwards */
        else { x->vh = 0; script_set_body(x, player_dying_back); }
        dying_colours(x);
        weapon_store[PLAYER_NO(x)].weapon = weapon_store[PLAYER_NO(x)].barrier = 0;
        player_died = PLAYER_NO(x) + 1;
        if (stage_time >= 0x2D) stage_time = 0x29;             /* the next life gets time again */
        break;
    case 1: dying_fly(x); break;
    case 2: dying_lie(x); break;
    case 3: dying_next_life(x); break;
    case 4: if (!--POSE_T(x)) x->step--; break;                /* dying_wait @9614, below the picture */
    }
}
static void dying_fly(obj *x)   /* @9496 */
{
    obj_animate(x);
    s16 g = x->vv + 0x20;
    if (PX(g) != 8) x->vv = g;
    if (stage_type == ST_STILL || stage_type == ST_CORRIDOR) {                 /* @954C */
        u16 v = x->v + x->vv;
        if (PX(v) > 0xC8) { sound_request(0x36); dying_down(x); } else x->v = v;
        return;
    }
    u16 v = x->v - (scroll_dx << 8);
    if (PX(v) > 0xEF) { hide_parts(x); x->step += 2; dying_down(x); return; }                 /* @94FC step 4 */
    x->v = v + x->vv;
    u16 h = x->h + x->vh - (scroll_dy << 8);
    if (PX(h) > 0xE0) set_px(&h, 0xE0); else if (PX(h) <= 0x08) set_px(&h, 0x08);
    x->h = h;
    u8 c = map_type_at(mid_h(x), feet_v(x));
    if (!c) c = platform_at(mid_h(x), feet_v(x));
    switch (c) {                                /* dying_floor_table @94EC */
    case 1: case 4: case 6: if (x->vv >= 0) { sound_request(0x36); dying_down(x); } break;     /* dying_floor @9515 */
    case 2:                                     /* dying_water @9520 */
        sound_request(0x37); script_set_body(x, player_dying_water); dying_colours(x); dying_down(x); break;
    case 3: x->vh = 0; break;                   /* dying_wall @9510 */
    }                                           /* 0, 5, 7: fly on */
}
static void dying_lie(obj *x)   /* @9557 */
{
    if (!--POSE_T(x)) { hide_parts(x); x->step++; return; }
    obj_animate(x);
    if (platform_at(mid_h(x), feet_v(x)) == 4) {             /* carried by the platform */
        add_h(x, floor_vh); add_v(x, floor_vv); sub_px(&x->h, scroll_dy); sub_px(&x->v, scroll_dx); return;
    }
    sub_px(&x->h, scroll_dy); if (PX(x->h) > 0xE0) set_px(&x->h, 0xE0);
    sub_px(&x->v, scroll_dx);
}
static void player_lives_draw(obj *x)   /* @95F8 */ { if (PLAYER_NO(x)) lives_draw_one(p2_lives, 0x2CA4); else lives_draw_one(p1_lives, 0x2F04); }
static void dying_next_life(obj *x)   /* @95A3 */
{
    if (room_time_up) base_timer_start();
    u8 *mine = PLAYER_NO(x) ? &p2_lives : &p1_lives, *other = PLAYER_NO(x) ? &p1_lives : &p2_lives;
    u8 carry = 0;
    if ((*mine = bcd_add(*mine, 0x99, &carry))) {       /* BCD - 1 */
        player_lives_draw(x);
        join_request = PLAYER_NO(x) + 1;        /* a new record at the start position */
        join_players();
        return;
    }
    if (!*other) { all_players_out = 1; players_active = 0; continue_request = 0; }            /* game over, b0:7023 */
    else players_active &= ~(PLAYER_NO(x) + 1);
    for (int i = 0; i < 0x5F; i++) ((u8 *)x)[i] = 0;           /* also the status: the record is free */
}

/* ===================================== corridor stages (stage type 5) ===================================== */
static const u8 corridor_dir_table[16] = { D_NONE, D_LEFT, D_RIGHT, D_NONE, D_UP, D_LEFT, D_RIGHT, D_UP, D_DOWN, D_LEFT, D_RIGHT, D_DOWN, D_NONE, D_LEFT, D_RIGHT, D_NONE };         /* @9800 */
static u8 corridor_dir_now(void) { return corridor_dir_table[cur_input & I_MOVE]; }
static s16 corridor_run_speed(u8 dir) { return dir & 0x80 ? 0x180 : -0x180; }  /* @9810 */

static void player_corridor(obj *x)   /* @9626 */
{
    if (room_time_up) { player_kill(x); return; }
    if (!room_move_timer) { corridor_normal(x); return; }
    if (room_move_timer == 1) { corridor_arrive(x); return; }
    if (STATE(x) == ST_AIR) {                   /* the change of rooms goes on during a jump */
        if (room_exit_dir != D_UP) {            /* @9B15 */
            x->dir = room_exit_dir; x->vh = corridor_run_speed(x->dir);
        }
        corridor_gravity(x); return;
    }
    if (room_move_timer == 0x18 || FALLING_IN(x)) {            /* first frame */
        STATE(x) = ST_STAND; POSE_T(x) = 0;
        if (!(room_exit_dir & 2)) { corridor_side(x, room_exit_dir); return; }                 /* left / right, enters at @97DA */
        x->dir = room_exit_dir;
        script_set_body(x, corridor_body_walk_away); script_set_upper(x, corridor_legs_walk_away);
        x->vv = -0xA0; x->vh = 0;               /* 5/8 pixel per frame up the picture */
        return;
    }
    add_h(x, x->vh); add_v(x, x->vv);           /* @9685 */
    if ((room_exit_dir & 0x0F) == D_UP && cur_input & I_FIRE) corridor_shoot(x); else obj_animate(x);
}
static void corridor_arrive(obj *x)   /* @96A7 */
{
    POSE_T(x)++;
    if (PX(x->h) >= 0xB0) set_px(&x->h, 0xB0); else if (PX(x->h) < 0x30) set_px(&x->h, 0x30);
    x->v = 0xC800;                              /* the floor */
    obj_animate(x);
}
static void corridor_normal(obj *x)   /* @96C2 */
{
    switch (STATE(x)) {                         /* corridor_state_table @96CA */
    case ST_STAND: corridor_st_stand(x); break; case ST_AIR: corridor_st_air(x); break; case ST_LYING: corridor_st_lying(x); break; case ST_SHOCK: corridor_st_shock(x); break;
    }
}
static void corridor_st_shock(obj *x)   /* @96D2 */
{
    if (!POSE_T(x)) { corridor_stop(x); return; }
    if (!fight_lock) { STATE(x) = ST_STAND; POSE_T(x) = 0; corridor_st_stand(x); return; }     /* the wall is open now */
    POSE_T(x)--;
    sound_request(0x10);
    add_h(x, frame_count & 1 ? 0x100 : -0x100); /* @96EF: shakes */
    obj_animate(x);
}
static void corridor_st_lying(obj *x)   /* @96FB */
{
    if (POSE_T(x)) { if (--POSE_T(x)) obj_animate(x); else corridor_lie_down(x); return; }
    if (cur_input & (I_LEFT | I_RIGHT | I_UP)) { STATE(x) = ST_STAND; corridor_st_stand(x); return; }          /* @976D */
    if (!(cur_input & I_DOWN)) corridor_stop_fire(x);
    else if (cur_input & I_JUMP) corridor_jump(x);
    else if (cur_input & I_FIRE) corridor_shoot(x);
    else obj_animate(x);
}
static void corridor_lie_down(obj *x)   /* @9707 */ { STATE(x) = ST_LYING; x->dir = D_DOWN; corridor_anim_body(x); obj_animate(x); }
static void corridor_stop(obj *x)   /* @9735 */ { x->dir = D_UP; STATE(x) = ST_STAND; script_set_body(x, player_stand_back); x->vh = x->vv = 0; }
static void corridor_stop_fire(obj *x)   /* @9748 */ { corridor_stop(x); if (cur_input & I_FIRE) corridor_shoot(x); }
static void corridor_st_stand(obj *x)   /* @9753 */
{
    if (POSE_T(x)) { if (--POSE_T(x)) { obj_animate(x); return; } }
    else if (!(cur_input & (I_JUMP | I_MOVE))) {
        if (cur_input_prev & (I_JUMP | I_MOVE)) corridor_stop_fire(x); else if (cur_input & I_FIRE) corridor_shoot(x);
        return;
    }
    if (cur_input & I_JUMP) { corridor_jump(x); return; }      /* @976D */
    u8 d = corridor_dir_now();
    if (d == D_NONE) corridor_stop_fire(x);
    else if (d == D_DOWN) corridor_lie_down(x);
    else if (d == D_UP) corridor_up(x);
    else corridor_side(x, d);
}
static void corridor_up(obj *x)   /* @9790 */
{
    if (cur_input_prev & I_MOVE && room_move_timer) {          /* never true here: with a running timer player_corridor does not come this way */
        if (cur_input & I_FIRE) corridor_shoot(x); else obj_animate(x);
        return;
    }
    x->dir = D_UP;
    if (fight_lock) {                           /* the wall still stands: electric shock, 96 frames */
        STATE(x) = ST_SHOCK; POSE_T(x) = 0x60;
        sound_request(0x10); script_set_body(x, player_shock);
    } else if (!((p1_state | p2_state) & 0x80)) corridor_exit(x);              /* wait for a dying player */
}
static void corridor_side(obj *x, u8 d)   /* @97D0 */
{
    if (!(cur_input_prev & I_MOVE) || d != x->dir || room_move_timer) {        /* the room change enters behind the test */
        x->dir = d; corridor_anim_body(x); script_set_upper(x, player_legs_run);
    }
    x->vh = corridor_run_speed(x->dir); x->vv = 0;
    if (cur_input & I_FIRE) corridor_shoot(x); else corridor_move(x);
}
static void corridor_no_shot(obj *x)   /* @9814 */
{
    if (STATE(x) == ST_AIR || (STATE(x) != ST_LYING && cur_input & I_MOVE)) corridor_move(x); else obj_animate(x);
}
static void corridor_move(obj *x)   /* @982B */ { if (room_move_timer) obj_animate(x); else corridor_move_free(x); }
static void corridor_move_free(obj *x)          /* 9830 */
{
    if (x->vh) {                                /* corridor_move_side @9843 */
        u16 h = x->h + x->vh;
        if (PX(h) > 0x2F && PX(h) <= 0xB1) x->h = h; else corridor_exit(x);    /* at a side wall: is there a room? */
    }
    if (x->vv) {                                /* corridor_move_height @9850 */
        u16 v = x->v + x->vv;
        if (PX(v) <= 0xC8) x->v = v; else corridor_landed(x);
    }
    obj_animate(x);
}
static void corridor_landed(obj *x)             /* 9857 */
{
    sound_request(0x05); STATE(x) = ST_STAND; FALLING_IN(x) = 0; POSE_T(x) = 1; x->v = 0xC800;
    corridor_stop_fire(x);
}
/* heading of the room (0-3) and direction of the player (left, down, right, up) -> direction on the map */
static const u8 heading_turn[4][4] = { { 3, 1, 2, 0 }, { 2, 0, 3, 1 }, { 0, 3, 1, 2 }, { 1, 2, 0, 3 } };          /* @989D */
static void corridor_exit(obj *x)   /* @986F */
{
    u8 to = heading_turn[maze_dir][(x->dir & 6) >> 1];
    if (maze_dir_blocked(to)) { if (x->dir == D_UP) corridor_stop_fire(x); return; }
    room_exit_heading = to;                     /* corridor_exit_ok @988C */
    room_exit_dir = x->dir;                     /* not 0 starts the change of rooms, room_change_timer */
}
static void corridor_jump(obj *x)   /* @98AD */
{
    static const s16 corridor_jump_speed[4] = { 0, 0x180, -0x180, 0 };         /* @98E9 */
    x->vh = corridor_jump_speed[cur_input & 3]; x->vv = -0x300;                /* 37 pixels high */
    u8 d = corridor_dir_now();
    if (d != D_NONE) x->dir = d == D_UP ? keep_side(x, d) : d;
    STATE(x) = ST_AIR; corridor_anim_body(x); corridor_move(x);
}
static void corridor_anim_body(obj *x)   /* @98E3 */ { player_set_body(x, corridor_body_by_state); }

static void corridor_st_air(obj *x)   /* @9AF8 */
{
    u8 d = corridor_dir_now();
    if (d != D_NONE && d != D_DOWN && d != D_UP) { x->dir = d; x->vh = corridor_run_speed(d); }
    corridor_gravity(x);
}
static void corridor_gravity(obj *x)   /* @9B28 */
{
    x->vv += 0x20;                              /* no limit here */
    if (!room_move_timer) { if (cur_input & I_FIRE) corridor_shoot(x); else corridor_move_free(x); return; }
    add_h(x, x->vh);
    if (PX(x->v) > 0xC8) { corridor_landed(x); return; }
    add_v(x, x->vv); obj_animate(x);
}

/* ---- shots into the picture: the player stands at the front, all shots fly to a point of the far wall ---- */
static void corridor_shot_init(obj *x, obj *s)   /* @9A55 */
{
    static const u8 corridor_shot_class[3] = { 1, 2, 0 };      /* @9ACD by state */
    s->status = 0x80;                           /* cannot hit before the end of the flight */
    s->type = PLAYER_NO(x); S_CLASS(s) = corridor_shot_class[STATE(x)];        /* 0 = from the floor: may hit rolling objects, b0:7A2C */
    S_WEAPON(s) = WEAPON(x) & 0x3F;
    u16 to = shot_far_target(x, s);
    aim_velocity(PX(x->h) + 8, PX(x->v) - 0x10 + (STATE(x) == ST_LYING ? 0x0C : 0), to >> 8, (u8)to);
    s->vh = (aim_speed_y >> 1) + aim_speed_y; s->vv = (aim_speed_x >> 1) + aim_speed_x;        /* x 1.5 */
}
static void corridor_shoot(obj *x)   /* @98F1 */
{
    static const u8 rifle_pictures[3][2] = { { 0xE9, 0x0A }, { 0x72, 0x03 }, { 0xF1, 0x0A } }, machine_gun_pictures[3][2] = { { 0xEC, 0x0A }, { 0x73, 0x03 }, { 0xF4, 0x0A } };        /* @9966 @996C by state */
    if (!shot_due(x)) { corridor_no_shot(x); return; }
    if (WEAPON(x) & 2) { if (WEAPON(x) & 8) corridor_shoot_spread(x); else corridor_shoot_laser(x); return; }
    int n = free_shot(x);                       /* corridor_find_shot @991D */
    if (n < 0) { corridor_no_shot(x); return; }
    obj *s = part(player_shots(x), n);
    s->flags = 0x80; s->kind = 0x0C;            /* one picture, no animation */
    if (WEAPON(x) & 0x10) {                     /* corridor_shoot_fire @9972 */
        S_PHASE(s) = STATE(x) == ST_LYING ? 0 : 3;
        sound_request(0x12); s->code = 0x3F; s->attr = 0x01;
        corridor_shot_init(x, s); shot_far_start(x, s);
        fire_centre[PLAYER_NO(x) * 9 + n].h = s->h; fire_centre[PLAYER_NO(x) * 9 + n].v = s->v;
    } else {
        bool m = WEAPON(x) & 4;
        const u8 *p = (m ? machine_gun_pictures : rifle_pictures)[STATE(x)];
        sound_request(m ? 0x11 : 0x0E); s->code = p[0]; s->attr = p[1];
        corridor_shot_init(x, s); shot_far_start(x, s);        /* corridor_shot_done @9AA0 */
    }
    corridor_shot_pose(x);
}
static void corridor_shoot_laser(obj *x)   /* @99B6 */
{
    static const u8 laser_slant_table[9] = { 0, 1, 2, 3, 4, 0x23, 0x22, 0x21, 0x20 };          /* @9A13 picture by the place in the room */
    obj *s = player_shots(x);
    for (int i = 0; i < 9; i++) part(s, i)->status = 0;
    S_PHASE(s) = 0x10; sound_request(0x10);
    s->dir = laser_slant_table[(u8)(PX(x->h) - 0x28) >> 4];
    script_set_by_dir(s, cpshot_laser_pics);
    corridor_shot_init(x, s); shot_far_start(x, s);
    BEAM_H(x) = PX(s->h); BEAM_V(x) = PX(s->v); BEAM_VH(x) = s->vh; BEAM_VV(x) = s->vv;
    corridor_shot_pose(x);
}
static void corridor_shoot_spread(obj *x)   /* @9A1C */
{
    extern u8 spread_todo;                      /* tmp55: shot_far_target takes the aim point from it */
    spread_todo = 5; sound_request(0x13);
    for (int i = 0; i < 9; i++) {
        obj *s = part(player_shots(x), i);
        if (s->status & 0x80) continue;
        script_set(s, pshot_spread_script); corridor_shot_init(x, s); shot_far_start(x, s);
        if (!--spread_todo) break;
    }
    corridor_shot_pose(x);                      /* pose also without a shot */
}
static void corridor_shot_pose(obj *x)   /* @9AAB */
{
    if (room_move_timer) { corridor_move(x); return; }
    POSE_T(x) = WEAPON(x) & 4 ? 3 : 6;          /* 3 also for fire ($14) */
    if (STATE(x) == ST_AIR) corridor_move(x);
    else if (STATE(x) == ST_LYING) { script_set_body(x, corridor_lying_fire); obj_animate(x); }                /* corridor_pose_lying @9AEF */
    else if (cur_input & (I_LEFT | I_RIGHT | I_DOWN)) { POSE_T(x) = 0; script_set_upper(x, corridor_legs_run_fire); corridor_move(x); }        /* corridor_pose_stand @9AD0 */
    else { script_set_body(x, corridor_stand_fire); obj_animate(x); }
}

/* ===================================== end of a stage ===================================== */
static void fake_input(obj *x, u8 i) { cur_input = cur_input_prev = i; player_normal(x); }
static void stage_end_done(obj *x)   /* @9D6F */ { plr_leave_stage(x); }
static void stage_end_stand(obj *x)   /* @9B95 */ { script_set_body(x, player_body_stand); script_set_upper(x, player_legs_stand); }

static void stage_end_run_right(obj *x)   /* @9BA1 */
{
    if (PX(x->v) > 0xF8) { stage_end_done(x); return; }        /* jumped into the depth: finished */
    fake_input(x, PX(x->v) > 0xC0 ? I_RIGHT | I_JUMP : I_RIGHT);
}
static void stage_end_run_middle(obj *x)   /* @9BB8 */
{
    u8 h = PX(x->h);
    if (h != 0x74 && h != 0x75) { fake_input(x, h > 0x75 ? I_RIGHT : I_LEFT); return; }
    if (PX(x->vv) && x->vv >= 0 && PX(x->v) > 0x90) {          /* @9BD5 falling (1 pixel per frame or more) and low enough */
        cur_input = cur_input_prev = I_JUMP; stage_end_done(x); return;
    }
    fake_input(x, I_JUMP);
}
static void stage_end_walk_away(obj *x)   /* @9BEA */
{
    walk_away_step = 0;
    aim_velocity(PX(x->h) + 0x10, PX(x->v) + 0x10, 0x80, 0x88);                /* the hole in the far wall */
    x->vh = aim_speed_y >> 1; x->vv = aim_speed_x >> 1;
    script_set_body(x, stage_end_body_walk_away); script_set_upper(x, stage_end_legs_walk_away);
}
static void stage_end_walking_away(obj *x)   /* @9C82 */
{
    static const u8 walk_away_lines[4] = { 0xB1, 0xA1, 0x91, 0x81 };           /* @9CB2 */
    weapon_save(x);
    add_h(x, x->vh);
    u16 v = x->v + x->vv;
    if (PX(v) <= 0x80) { stage_end_done(x); return; }
    x->v = v;
    if (PX(v) <= walk_away_lines[walk_away_step]) { walk_away_step++; maze_walk++; maze_dir = room_exit_heading; }              /* next picture of the way out */
    obj_animate(x);
}
static void stage_end_run_side(obj *x)   /* @9C19 */
{
    bool left;
    if (players_active != 3) left = mid_h(x) & 0x80;           /* the nearer side */
    else {
        obj *y = other_player(x);               /* two players: different sides */
        if (PX(y->vh)) left = y->vh < 0; else left = PX(x->h) > PX(y->h);
    }
    x->dir = left ? D_LEFT : D_RIGHT; x->vh = left ? 0x180 : -0x180;           /* run_side_table @9C5D */
    STATE(x) = ST_STAND; corridor_anim_body(x); script_set_upper(x, player_legs_run);
}
static void stage_end_on_lift(obj *x)   /* @9D1A */
{
    s16 v = PX(x->h) & 0x80 ? lift_left_speed : lift_right_speed;
    lift_move(x, v);
    for (int i = 4; i <= 6; i++) part(x, i)->flags = F(x, 0x63) | (x->flags & 1);              /* v bit 8 for the parts at +$60, +$78, +$90 (all get the bits of the first) */
    obj *y = part(x, 1);
    lift_move(y, v);
    for (int i = 1; i <= 3; i++) part(y, i)->flags = F(y, 0x1B) | (y->flags & 1);
    obj_animate(x);
}
static void lift_move(obj *o, s16 speed)   /* @9D57 */
{
    u32 v = ((o->flags & 1) << 16 | o->v) + s32_from(speed);
    o->v = v; o->flags = (o->flags & 0xFE) | (v >> 16 & 1);
}
static void stage_end_to_lift(obj *x)   /* @9CB6 */
{
    if (LEAVING(x) == 2) { stage_end_on_lift(x); return; }
    u8 right = stage == 2 ? 0x10 : 0x08, left = stage == 2 ? 0xCE : 0xE8;
    u16 h = x->h + x->vh;
    if (x->vh < 0 ? PX(h) > right : PX(h) <= left) { x->h = h; obj_animate(x); return; }
    if (stage == 5) { stage_end_done(x); return; }
    LEAVING(x)++;                               /* stage 2: tell the lift that somebody stands on it */
    if (PX(x->h) & 0x80) lift_left_go++; else lift_right_go++;
    x->dir = x->dir & 0x80 ? 0x00 : 0x84;       /* turn round */
    script_set_body(x, player_body_stand); script_set_upper(x, player_legs_stand);
}
static void stage_end_start(obj *x)             /* stage_end_start_table @9B87 */
{
    static void (*const start[7])(obj *) = { stage_end_run_right, stage_end_walk_away, stage_end_run_side, stage_end_run_middle, stage_end_walk_away, stage_end_run_side, stage_end_stand };
    start[stage](x);
}
static void stage_end_nop(obj *x)   /* @9C81 */ { }
static void stage_end_run(obj *x)   /* @9C65 */
{
    static void (*const run[7])(obj *) = { stage_end_run_right, stage_end_walking_away, stage_end_to_lift, stage_end_run_middle, stage_end_walking_away, stage_end_to_lift, stage_end_nop };      /* @9C73 */
    if (LEAVING(x) == 3) plr_wait_leave(); else run[stage](x); /* stage 6: the ending takes over */
}

/* ===================================== bank 6: inputs and coins ===================================== */
struct coin_slot { u8 pulses, count, timer, rate_coins, rate_credits; };       /* 101C, 1021 */
extern struct coin_slot coin1_pulses, coin2_pulses; extern u8 coin1_lamp, coin2_lamp;

static void coin_counter_pulse(struct coin_slot *c, u8 *lamp)   /* @b6:604D */
{
    if (c->timer) { if (--c->timer == 0x1E) *lamp = 0; return; }               /* 30 frames on, 30 off */
    if (c->pulses) { c->pulses--; *lamp = 1; c->timer = 0x3C; }
}
static u8 coin_detect(void)   /* @b6:606A */
{                                               /* closed for two samples, then open for two: counts when the coin has left the switch */
    return ~(sys_input | sys_input_prev) & sys_input_prev2 & sys_input_prev3 & 7;
}
static void coin_accept(struct coin_slot *c)   /* @b6:60B6 */
{
    c->pulses++;
    if (++c->count != c->rate_coins) return;
    credit_event = 1;
    if (c->rate_credits + credits <= 0xFF) credits += c->rate_credits;
    c->count = 0;
}
static void coin_to_credit(void)   /* @b6:607F */
{
    if (coin_edges & 1) coin_accept(&coin1_pulses);
    if (coin_edges & 2) coin_accept(&coin2_pulses);
    if (coin_edges & 4) {                       /* service switch */
        credit_event = 1;
        if (main_mode != 2 && attract_step != 1) { attract_step = 1; sub_step = 0; }           /* title with the credits */
        if (!++credits) credits--;
    }
}
static void coin_update(void)   /* @b6:6015 */
{
    coin_counter_pulse(&coin1_pulses, &coin1_lamp); shadow_coin = coin1_lamp ? shadow_coin | 1 : shadow_coin & 0xFE; IO_COIN_COUNTER = shadow_coin;
    coin_counter_pulse(&coin2_pulses, &coin2_lamp); shadow_coin = coin2_lamp ? shadow_coin | 2 : shadow_coin & 0xFD; IO_COIN_COUNTER = shadow_coin;
    coin_edges = coin_detect();
    coin_to_credit();
}
static void input_system(void)   /* @b6:6000 */
{
    sys_input_prev3 = sys_input_prev2; sys_input_prev2 = sys_input_prev; sys_input_prev = sys_input; sys_input = ~IO_SYSTEM;
    coin_update();
}
static void input_players(void)   /* @b6:60CF */
{
    p1_input_prev = p1_input; p2_input_prev = p2_input;
    p1_input = ~IO_P1 & 0x3F; p2_input = ~IO_P2 & 0x3F;
}

/* ===================================== bank 6: scroll and rooms ===================================== */
static void room_change_timer(void)   /* @b6:6114 */
{
    if (!room_move_timer) { if (room_exit_dir) room_move_timer = 0x18; return; }
    if (--room_move_timer) return;
    maze_walk++; maze_dir = room_exit_heading; room_exit_dir = 0;              /* the map code draws the next room */
}
static void scroll_auto(void)   /* @b6:60E6 */
{
    if (stage == 3) bg_scroll_x_want -= 0x100;  /* the waterfall moves by itself */
    if (auto_scroll) {                          /* a boss is brought in */
        if (stage_type == ST_SCROLL_UP) scroll_x_want += auto_scroll << 8;
        else { scroll_y_want += auto_scroll << 8; bg_scroll_y_want += auto_scroll * 0x80; }    /* background at half speed */
    }
    room_change_timer();
}

/* ===================================== bank 6: gun ===================================== */
static void plr_aim_turn(obj *x)   /* @b6:6134 */
{
    if (((WANT_AIM(x) - 1) & 7) == OLD_DIR(x)) TURN_DIR(x) = 1;
    else if (((WANT_AIM(x) + 1) & 7) == OLD_DIR(x)) TURN_DIR(x) = 0xFF;
    else { plr_aim_set(x); return; }            /* more than 45 degrees: at once */
    TURN_STEPS(x) = 3;
    AIM(x) = (OLD_DIR(x) * 4 + TURN_DIR(x)) & 0x1F;            /* first of 4 steps */
}
static void plr_aim_set(obj *x)   /* @b6:6164 */ { TURN_STEPS(x) = 0; AIM(x) = WANT_AIM(x) * 4 & 0x1F; }
static void plr_check_low(obj *x)   /* @b6:6172 */
{
    if (PX(x->v) > 0xAF) LOW(x) = 1; else if (FEET_CODE(x) != 6) LOW(x) = 0;
}

/* ===================================== bank 6: special shots, barrier ===================================== */
static const u8 sine16_table[5] = { 0x00, 0x07, 0x0D, 0x10, 0x13 };            /* @b6:62F4 */
static u8 sine16_half(u8 a)   /* @b6:62DD */ { if (a & 4) a = ~a; a &= 3; return (sine16_table[a] + sine16_table[a + 1]) >> 1; }
static s8 sine16(u8 a)   /* @b6:62D5 */ { return a & 8 ? -sine16_half(a) : sine16_half(a); }                 /* 3 10 14 17 17 14 10 3, then negative */

static void shot_beam_copy(obj *x, obj *u)   /* @b6:6189 */
{                                               /* next piece of the beam: starts where the first one started */
    obj *before = (obj *)((u8 *)u - 0x18);
    u->status = stage_type == ST_CORRIDOR ? 0x80 : 0xC0;
    u->type = before->type; S_LIFE(u) = BEAM_LIFE(x); S_CLASS(u) = S_CLASS(before); S_WEAPON(u) = 2; u->dir = before->dir;
    set_px(&u->h, BEAM_H(x)); set_px(&u->v, BEAM_V(x)); u->vh = BEAM_VH(x); u->vv = BEAM_VV(x);
}
static void shot_spiral_move(obj *s)   /* @b6:61C2 */
{
    static const u8 shot_spiral_codes[16] = { 0xBB, 0xBB, 0xBB, 0xBF, 0xBF, 0xBF, 0xF7, 0xF7, 0xF7, 0xB8, 0xB8, 0xB8, 0xB9, 0xB9, 0xBA, 0xBA };     /* @b6:6210 */
    extern u8 shot_no; u16 *ch = &fire_centre[shot_no].h, *cv = &fire_centre[shot_no].v;
    *ch += s->vh >> 1; *cv += s->vv >> 1; sub_px(cv, scroll_dx);               /* half speed; only the scroll of v is followed */
    set_px(&s->h, PX(*ch) + sine16(S_PHASE(s)));
    s16 v = PX(*cv) + sine16(S_PHASE(s) + 4);
    s->flags = (s->flags & 0xFE) | (((s->flags & 1) + (v >> 8)) & 1); set_px(&s->v, v);        /* bit 8 changes with the overflow */
    s->code = shot_spiral_codes[S_PHASE(s) & 0x0F];
    S_PHASE(s)++;
}

/* "B": three sparks, parts at +$60, +$78, +$90. While b7 of WEAPON is set enemies die when they touch the player, bullets vanish. */
static void orbit_part_picture(obj *y)   /* @b6:6264 */
{
    static const u8 orbit_codes[16] = { 0x3E, 0x3E, 0x3D, 0x3D, 0x3D, 0x3D, 0x3C, 0x3F, 0x3F, 0x3C, 0x3D, 0x3D, 0x3D, 0x3D, 0x3E, 0x3E };           /* @b6:627A */
    y->code = orbit_codes[y->f2 & 0x0F]; y->attr = 1; y->flags = 0x80; y->kind = 0x0C;
}
static void orbit_part_init(obj *y, u8 n)   /* @b6:6256 */
{
    static const u8 orbit_start_angles[3] = { 0x15, 0x0A, 0x00 };              /* @b6:6277 */
    y->status = 0x80; y->f2 = orbit_start_angles[n - 1]; orbit_part_picture(y);
}
static void orbit_start(obj *y)   /* @b6:6248 */ { for (int n = 3; n; n--, y = part(y, 1)) orbit_part_init(y, n); }
static void orbit_part_move(obj *x, obj *y)   /* @b6:62A3 */
{
    orbit_part_picture(y);
    set_px(&y->h, PX(x->h) + 9 + sine16(y->f2));
    u8 v = sine16(y->f2 + 4) >> 2;              /* flat circle that slides down the body: 32 pixels in 64 frames, low states 16 in 32 */
    v += STATE(x) <= ST_AIR ? 0xF0 + ((y->f2 & 0x3F) >> 1) : (y->f2 & 0x1F) >> 1;
    set_px(&y->v, PX(x->v) + v);
    y->f2++;
}
static void orbit_move_all(obj *x)   /* @b6:628A */
{
    for (int i = 4; i <= 6; i++) if (part(x, i)->status & 0x80) orbit_part_move(x, part(x, i));
    BARRIER_T(x)--;
}
static void orbit_end(obj *x)   /* @b6:62F9 */ { part(x, 4)->status = 0; WEAPON(x) &= 0x7F; }
static void orbit_update(obj *x)   /* @b6:6220 */
{
    if (!(WEAPON(x) & W_BARRIER)) return;
    u8 t = PX(BARRIER_T(x));
    if (!t) { orbit_end(x); return; }           /* 1792 frames after the start */
    if (t == 0xFF) { BARRIER_T(x) = 0x7FF; orbit_start(part(x, 4)); return; }
    if (t == 1) part(x, 5)->status = 0;         /* the last 512 frames: one spark after the other goes */
    if (t <= 2) part(x, 6)->status = 0;
    orbit_move_all(x);
}

/* ===================================== bank 6: movement ===================================== */
struct plr_limits { u8 right, left, top, none; };
static const struct plr_limits plr_limits_one[5] = { { 0x14, 0xCF, 0, 0 }, { 0x0C, 0xD8, 0x40, 0 }, { 0, 0, 0, 0 }, { 0x80, 0xC0, 4, 0 }, { 0, 0, 0, 0 } };         /* @b6:6302 by stage type */
static const struct plr_limits plr_limits_two[5] = { { 0x14, 0xCF, 0, 0 }, { 0x0C, 0xD8, 0x30, 0 }, { 0, 0, 0, 0 }, { 0x48, 0xC8, 4, 0 }, { 0, 0, 0, 0 } };         /* @b6:6316 */
static const struct plr_limits plr_limits_locked = { 0x0C, 0xD8, 0, 0 };       /* @b6:632A */
static void plr_move_fixed(obj *x, struct plr_limits l), plr_move_up(obj *x, struct plr_limits l), plr_move_right(obj *x, struct plr_limits l);

static void plr_move(obj *x)   /* @b6:632E */
{
    struct plr_limits l = fight_lock || boss_dead ? plr_limits_locked : (players_active == 3 ? plr_limits_two : plr_limits_one)[stage_type];
    switch (stage_type) {                       /* plr_move_table @b6:6369; 2 and 4 are not played */
    case ST_STILL: plr_move_fixed(x, l); break; case ST_SCROLL_UP: plr_move_up(x, l); break; case ST_SCROLL_SIDE: plr_move_right(x, l); break;
    }
}
static void plr_move_fixed(obj *x, struct plr_limits l)   /* @b6:6374 */
{
    u16 h = x->h + x->vh;
    if (PX(h) > l.right && PX(h) <= l.left) x->h = h;
    add_v(x, x->vv);
}
static void plr_move_up(obj *x, struct plr_limits l)   /* @b6:6389 */
{
    u16 v = x->v + x->vv;
    if (x->vv >= 0 || PX(v) > l.top) { sub_px(&v, scroll_dx); x->v = v; }
    else if (!(players_active == 3 && PX(other_player(x)->v) > 0xD0)) plr_scroll(x);           /* the picture moves instead, unless it would push the other one out at the bottom */
    u16 h = x->h + x->vh;
    if (PX(h) > l.right && PX(h) <= l.left) { sub_px(&h, scroll_dy); x->h = h; }
}
static void plr_move_right(obj *x, struct plr_limits l)   /* @b6:63C5 */
{
    u16 h = x->h + x->vh;
    if (x->vh >= 0) { if (PX(h) <= l.left) { sub_px(&h, scroll_dy); x->h = h; } }
    else if (PX(h) > l.right) { sub_px(&h, scroll_dy); x->h = h; }
    else if (!(players_active == 3 && PX(other_player(x)->h) >= l.left)) plr_scroll(x);        /* not while the other one is at the left edge */
    u32 v = ((x->flags & 1) << 16 | x->v) + s32_from(x->vv);
    x->v = v; x->flags = (x->flags & 0xFE) | (v >> 16 & 1);
    if (!(x->flags & 1)) { if (!BLINK_T(x)) x->status |= 0x40; return; }       /* BUG: also for a swimmer under water (state 4) */
    x->status &= 0xBF;                          /* plr_above_screen @b6:641B: cannot be hit */
    for (int i = 1; i <= 6; i++) part(x, i)->flags = part(x, 1)->flags | 1;
}
static void plr_scroll_up(obj *x)   /* @b6:645D */
{
    s8 a = x->vv >> 8; if (a < -3) a = -3;      /* whole pixels, at most 3: a jump (4) is a little lower here */
    scroll_x_want += a << 8; bg_scroll_x_want += a << 8;
}
static void plr_scroll_right(obj *x)   /* @b6:6475 */ { scroll_y_want += x->vh; bg_scroll_y_want += x->vh >> 1; }
static void plr_scroll(obj *x)   /* @b6:643A */
{
    if (auto_scroll || fight_lock || scroll_pushed) return;    /* once per frame: the first player wins */
    scroll_pushed++;
    if (stage_type == ST_SCROLL_UP) plr_scroll_up(x); else if (stage_type == ST_SCROLL_SIDE) plr_scroll_right(x);              /* plr_scroll_table @b6:6452 */
}

static void plr_blink(obj *x)   /* @b6:6486 */
{
    static const u8 plr_blink_colors[4] = { 0x00, 0x30, 0x00, 0x40 };          /* @b6:64D9 */
    if (!BLINK(x)) return;
    u8 c = 0;
    if (--BLINK_T(x)) c = plr_blink_colors[(frame_count & 6) >> 1];
    else { x->status |= 0x40; BLINK(x) = 0; }   /* from now on he can be hit */
    x->attr = (x->attr & 0x0F) | c;
    part(x, 1)->attr = (part(x, 1)->attr & 0x0F) | c; part(x, 2)->attr = part(x, 3)->attr = part(x, 1)->attr;
}

/* ===================================== bank 6: start and speed of a shot ===================================== */
/* Corridor. Out: high byte h, low byte v of the aim point. */
static u16 shot_far_target(obj *x, obj *s)   /* @b6:64DD */
{
    static const u8 shot_far_table[3][4] = { { 0x90, 0, 0x78, 0x70 }, { 0x90, 0, 0x78, 0x70 }, { 0x98, 0, 0x78, 0x70 } };      /* @b6:6521 by state: height where it ends, -, aim h, v */
    static const s8 shot_far_spread[6] = { 0, 0x18, -0x18, 0x0C, -0x0C, 0 };   /* @b6:652D */
    extern u8 spread_todo;
    const u8 *t = shot_far_table[STATE(x)];
    u8 h = t[2], v = t[3];
    S_LIFE(s) = BEAM_LIFE(x) = t[0];
    if (WEAPON(x) & 8) h += shot_far_spread[spread_todo];
    if (STATE(x) == ST_AIR) {                   /* fired d pixels above the floor: ends d/2 higher, aims d/4 higher */
        s8 d = (s8)(PX(x->v) - 0xC8) >> 1;
        S_LIFE(s) += d; BEAM_LIFE(x) = S_LIFE(s); v += d >> 1;
    }
    return h << 8 | v;
}
static void shot_far_start(obj *x, obj *s)   /* @b6:6533 */
{
    set_px(&s->h, PX(x->h) + 8); set_px(&s->v, PX(x->v) - 0x10 + (STATE(x) == ST_LYING ? 0x0C : 0));
}
/* 3 pixels per frame in 32 directions, h and v: 300,0  2F0,A0  2C0,130  280,1B0  220,220 ... clockwise from left over down */
extern const s16 shot_speeds[32][2];            /* b6:6604 */
static void shot_side_init(obj *x, obj *s)   /* @b6:6584 */
{
    s->status = 0xC0; s->type = PLAYER_NO(x); FIRED(x) = 1; S_WEAPON(s) = WEAPON(x) & 0x3F;
    u8 a = AIM(x) & 0x1F; if ((WEAPON(x) & W_KIND) == W_LASER) a &= 0x1E;
    s->vh = shot_speeds[a][0]; s->vv = shot_speeds[a][1];
}
static void shot_side_start(obj *x, obj *s)   /* @b6:65B6 */
{
    u8 h = PX(s->vh * 8) + PX(x->h) + 0x0C;     /* 24 pixels from the middle */
    if (stage_type != ST_STILL && WANT_AIM(x) == D_UP) {
        if (!(x->dir & 0x80)) h -= 6; else h += WEAPON(x) & 2 ? -1 : 4;        /* laser and spread: 1 to the right */
    }
    set_px(&s->h, h);
    set_px(&s->v, PX(s->vv * 8) + PX(x->v) + (STATE(x) == ST_LYING || STATE(x) == ST_WATER ? 0x12 : 0) - (WEAPON(x) & 2 ? 4 : 0));
}

/* ===================================== bank 6: leaving the stage ===================================== */
static void plr_wait_leave(void)   /* @b6:6575 */
{
    if (exit_players != players_active) return;
    exit_players = 0; stage_clear = 1;          /* the map code goes to game step 5 */
}
static void plr_leave_stage(obj *x)   /* @b6:6548 */
{
    x->flags |= 1;                              /* out of the picture */
    for (int i = 1; i <= 6; i++) part(x, i)->status = 0;
    STATE(x) = ST_STAND; x->vv = 0;
    LEAVING(x) = 3;
    exit_players |= PLAYER_NO(x) + 1;
    plr_wait_leave();
}
