/* Kicker / Shao-lin's Road - C-like pseudocode, common declarations.
 *
 * Reading aid derived from the disassembly in src/. It is NOT original source and it is not a port:
 * it passes a C syntax check (tools/pseudo_check.py) but is not meant to be linked or run.
 * "@XXXX" = address of the routine or branch in the program ROM; names are the labels used in src/.
 * Comments: no tag = read directly from the code; [RUN] = also seen running in MAME;
 *           [INFERRED] = interpretation; [UNKNOWN] = not established; [BUG] = slip in the original.
 */
#include <stdint.h>
#include <stdbool.h>
#include <stdlib.h>
typedef uint8_t  u8;
typedef int8_t   s8;
typedef uint16_t u16;
typedef int16_t  s16;
typedef u16 pos;                 /* 8.8 fixed point position: high byte = pixel */
typedef s16 vel;                 /* 8.8 fixed point speed per frame */
#define PIX(p)  ((u8)((p) >> 8)) /* pixel part */
#define SET(p)  ((pos)((u8)(p) << 8))
#define FX(v)   ((vel)((v) * 256))
/* |a-b| style windows are done in 8 bits with wrap-around: (a - b + lo) < size, unsigned */
#define NEAR(a, b, lo, size) ((u8)((u8)(a) - (u8)(b) + (lo)) < (size))

/* One sprite record, $20 bytes; 24 of them at $3100-$33FF, drawn from the last to the first (@8FA1). */
typedef struct {
    u8  on;                      /* +00 */
    u8  state;                   /* +01 */
    u8  in_range, step;          /* +02 +03 */
    pos x, y;                    /* +04 +06  y grows upward: $20 / $60 / $A0 are the three floors */
    u8  code, attr;              /* +08 +09  attr bit 7 / 6 = flip */
    u16 anim;  u8 anim_delay;    /* +0A +0C */
    u8  dir;                     /* +0D  enemies: 0 right, 1 down, 2 left, 3 up; player and boss: 0 / non-zero */
    vel vx;                      /* +0E */
    vel vy;                      /* +10 */
    u8  route, style, type;      /* +12 +13 +14 */
    u8  floor_y;                 /* +15 */
    u8  target_x, target_y;      /* +16 +17 */
    u8  hit;                     /* +18  $80 kicked, $40 hit by item, $20 thrown to the left, $FF untouchable */
    u8  aux;                     /* +19  spin phase or x where a flying kick ends */
    u8  timer;                   /* +1A */
    u8  throws, saved_state, attack_count, slide_count, b1F;   /* +1B .. +1F */
} obj;

/* An enemy is two records (lower half first); slots are $40 apart from $31A0. In a boss round the
 * fourth slot ($3260) is the boss body and the fifth ($32A0) the boss control record. */
typedef struct { obj a, b; } enemy;
extern enemy en[5];
extern obj  *linked_shot(enemy *e);         /* pointer kept at +36 of the slot */

enum { ST_WALK = 0, ST_JUMP = 1, ST_FALL = 2, ST_ATTACK = 3, ST_KO_LINE = 4, ST_KO_ARC = 5, ST_SLIDE = 6,
       ST_IN_DOOR = 7, ST_POSE_THROW = 0x10, ST_POSE_TURN, ST_POSE_KICK, ST_POSE_FLYKICK };

/* ---- game state (direct page $2A00) */
extern u8  main_state, attract_state, sub_state, sub_phase, sub_step, state_timer, intro_timer, screen_busy;
extern u16 frame_count;                     /* $2A1F, low byte used almost everywhere */
#define FRAME ((u8)frame_count)
extern u8  credits, free_play, game_active, cur_player, two_player_game, ctrl_shadow;
extern u8  ctrl_play, ctrl_play_old;        /* bit 0 left, 1 right, 2 up, 3 down, 4 kick, 5 jump */
enum { C_LEFT = 1, C_RIGHT = 2, C_UP = 4, C_DOWN = 8, C_KICK = 16, C_JUMP = 32 };
/* per player block, exchanged with the waiting player's copy at $2BC0 */
extern u8  lives, stage_in_loop, loop_count, difficulty_level, difficulty, enemies_left;
extern u8  boss_round;                      /* 0 none, 1 boss present, 2 boss beaten */
extern u8  intro_done, stage_phase, flyby_state;
extern u16 stage_timer, stage_time_initial;
extern u8  round_end_flag;                  /* 1 player down, 2 time over */
extern u8  midstage_timer, boss_intro_step;
extern u16 camera_x;  extern u8 camera_target_x, scroll_y; extern s8 scroll_delta;

/* ---- player ($3100, $3120, $3140 sprites and the variables between them) */
extern obj pl_body, pl_upper, pl_limb;      /* legs, upper body, kicking foot */
extern u8  pl_damage, pl_item_timer, pl_facing, pl_action, pl_airborne, pl_act_phase, pl_act_timer;
extern u8  pl_jump_req, pl_kick_req, pl_walk_start, pl_floor_y, pl_dead, pl_knock_left, pl_hit_grace, pl_hit_by_shot;
extern vel pl_vel_y, pl_vel_y_up;
extern u8  contact_lock, combo_timer, combo_hit, special_hit_count, flyby_active, attack_source, hit_test_mode;
extern u8  item_phase, item_type, item_mode, item_throw_timer, shot_fire_req, orbit_started;
extern vel item_vel_y; extern pos last_hit_x, last_hit_y;
extern obj item, shot2, flyby[2], popup_score, popup_fx;     /* $3160 $3180 $32E0 $3300 $33C0 $33E0 */
extern u8  popup_points_index, clear_timer, clear_damage_saved;

/* ---- others */
extern obj bird, shot[4], sprites[24];      /* $3320; $3340 $3360 $3380 $33A0 */
extern u8  spawn_pending, idle_spawn_timer, hurry_active, time_warning_step, spawn_dir_cycle, assign_all_slots;
typedef struct { u8 state, unused, timer; u16 vram; u16 world_x; u8 y, width; enemy *e; } door;
extern door doors[2];                       /* $3050, $0B bytes each */

/* ---- helpers defined in src/ and only named here */
void post_task(u8 task, u8 arg);            /* @65F2 queue work for the main loop */
void set_anim_from_state(obj *o);           /* @660F animation set o->type, number o->dir */
void set_anim(obj *o, u8 set, u8 n);        /* @6613 */
void step_anim(obj *o);                     /* @662A @6655 @6694 */
void sound(u8 id);                          /* request stubs $AEBD-$AF9B */
void pose(u8 body, u8 upper);               /* write pl_body.code / pl_upper.code */
int  floor_under(u8 level, u8 x, bool boss);/* 03_enemies.c, -1 = none */
#define TASK_SCORE 4
/* score index -> points, table @BF83: 1:100 2:200 3:300 4:400 5:500 6:800 7:1000 8:2000 9:3000 10:5000 11:10000 */
