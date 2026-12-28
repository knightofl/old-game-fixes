/* Main CPU, fixed ROM $B000-$BFFF: the walk out of a stage (second half, the first is at $AEE4), the opening scenes of missions 0 and 3,
 * the power-on test, the loops over enemies and items, the oil drum (item kind 0) and the first part of the box (item kind 4).
 *
 * Left out: stubs that only select a bank and call one routine (named in the comments where they matter), and code without a caller:
 * delay_frames_saved @B787, the five bytes @B7A3, wait_frame @B7A8, b1_nop_61d4 @BB5A. */
#include "dd.h"

typedef void (*routine)(void);
typedef void (*obj_routine)(obj *);
enum { ACTIVE = 0x80, IN_PLAY = 0x40, MOVE_POLAR = 1, STATE_BEGUN = 0x80, SEQUENCE_OVER = 0xFF, FULL_ENERGY = 0x40 };
enum { NORTH = 0x00, EAST = 0x40, SOUTH = 0x80, WEST = 0xC0 };          /* headings: +Y (away from the viewer), +X, -Y, -X */

/* ---- RAM of this range ---- */
extern u8 stage_end_phase;      /* 0E2D b3-0 step, b7 step has begun, FF = over */
extern u8 stage_end_ready;      /* 0E2E b0/b1 = player 1/2 has arrived */
extern u8 intro_ready;          /* 0E30 the same for the walk-in */
extern u8 intro_door_n;         /* 0E2F door panels opened, 5 = all */
extern u8 intro_door_hold;      /* 0E31 not 0: the door stays shut */
/* ---- and of others ---- */
extern u8 gate_flags;           /* 0AEC b0 open, b6 moving, b7 start request */
extern u8 area_done;            /* 0A54 1 = go to the next scroll area */
extern u8 stage_ending;         /* 0E52 b7 = the stage end sequence runs */
extern u8 pal_set_spr;          /* 4B sprite palette set wanted */
extern u8 item6_free_n;         /* 0E37 loose knives, at most 1 */
extern u8 col_floor, col_floor2;        /* 0B4D 0B4C high nibble: ground below the probe points */
extern u8 bank_shadow, sub_done, com_ram[0x200], ram[0x1000];
extern volatile u8 IO_EXTRA, IO_BANKSWITCH, IO_SUB_NMI;
extern obj end_npc;             /* 096B the woman of the last hall */

/* ---- routines of other ranges ---- */
extern void stage_end_step_walk(void), stage_end_step_text(void), stage_end_step_leave(void);           /* AF16 AF22 AF4C */
extern void far_text_print_feb0(u8 msg), far_clock_init(void), far_hud_draw_lives_fae4(void);
extern obj *item_release(obj *);                                /* 993F drop the carried item, returns it */
extern void player_respawn(obj *), player_read_input(obj *), state_begin(obj *);
extern const obj_routine player_state_tbl[25];                  /* 8B30 */
extern void far_player_leave_screen(obj *), far_walk_animate(obj *), far_object_move_fe80(obj *), move_with_map(obj *);
extern void far_draw_list_add(obj *);
extern bool far_object_on_screen_fefb(obj *);                 /* true = in the picture (carry clear) */
extern void autowalk_direction(obj *, const u8 *axis_and_target);       /* b1:5E55 */
extern void player_place_start(obj *);                          /* b1:61D5 */

static obj *const players[2] = { &player1, &player2 };
static obj *enemy(int n) { return (obj *)((u8 *)enemies + n * 0x55); }          /* the records are $55 bytes, not sizeof(obj) */
static obj *item(int n)  { return (obj *)((u8 *)items + n * 0x21); }
static void set_motion(obj *o, u8 mode) { o->on = (o->on & 0xF0) | mode; }
#define OBJ(address) ((obj *)(uintptr_t)(address))              /* a pointer kept in a record */


/* ==== 1. Leaving a stage ==== */

/* One record per exit step: which walking pictures, which axis, where to. A step ends when both players are there. */
typedef struct { u8 pictures, axis; u16 target; } exit_target;
static const exit_target exit_target_m0_p1[] = { { 0, 1, 0x010D }, { 0, 0, 0x04C0 }, { 0, 0, 0x0540 } };                /* @B2BF */
static const exit_target exit_target_m0_p2[] = { { 0, 1, 0x010D }, { 0, 0, 0x04D0 }, { 0, 0, 0x0560 } };                /* @B2CB */
static const exit_target exit_target_m1_p1[] = {                /* @B2D7: to the lift, onto it, ride, off it, on */
    { 0, 1, 0x010B }, { 0, 0, 0x0841 }, { 0, 1, 0x00EE }, { 0, 0, 0 }, { 0, 1, 0x00A0 }, { 0, 0, 0x0898 } };
static const exit_target exit_target_m1_p2[] = {                /* @B2EF */
    { 0, 1, 0x010B }, { 0, 0, 0x0853 }, { 0, 1, 0x00EE }, { 0, 0, 0 }, { 0, 1, 0x00A0 }, { 0, 0, 0x08B0 } };
static const exit_target exit_target_m2_s0_p1[] = { { 0, 0, 0x10BA }, { 0, 1, 0x00D9 }, { 0, 0, 0x1122 }, { 0, 0, 0x1146 } };   /* @B337 */
static const exit_target exit_target_m2_s0_p2[] = { { 0, 0, 0x10A6 }, { 0, 1, 0x00C7 }, { 0, 0, 0x1122 }, { 0, 0, 0x113A } };   /* @B347 */
static const exit_target exit_target_m2_s1_p1[] = { { 1, 0, 0x13B7 }, { 1, 1, 0x0130 } };       /* @B307: to the gate, through it */
static const exit_target exit_target_m2_s1_p2[] = { { 1, 0, 0x13D7 }, { 1, 1, 0x0130 } };       /* @B30F */
static const exit_target exit_target_m3_2p_p1[] = { { 0, 0, 0x1AB8 }, { 0, 1, 0x0065 } };       /* @B317 */
static const exit_target exit_target_m3_2p_p2[] = { { 0, 0, 0x1AFA }, { 0, 1, 0x0065 } };       /* @B31F */
static const exit_target exit_target_m3_1p_p1[] = { { 0, 0, 0x1AD4 }, { 0, 1, 0x0077 } };       /* @B327 */
static const exit_target exit_target_m3_1p_p2[] = { { 0, 0, 0x1AD4 }, { 0, 1, 0x0077 } };       /* @B32F */

static bool both_playing(void) { return (player_mask & 3) == 3; }

/* The table at @B2A7 holds the lists as pairs player 1 / player 2: missions 0-3, mission 3 alone, mission 2 section 0. */
static const exit_target *exit_target_list(void)                /* inside exit_player_walk, @B1B1 */
{
    static const exit_target *const exit_target_tbl[6][2] = {
        { exit_target_m0_p1, exit_target_m0_p2 }, { exit_target_m1_p1, exit_target_m1_p2 }, { exit_target_m2_s1_p1, exit_target_m2_s1_p2 },
        { exit_target_m3_2p_p1, exit_target_m3_2p_p2 }, { exit_target_m3_1p_p1, exit_target_m3_1p_p2 }, { exit_target_m2_s0_p1, exit_target_m2_s0_p2 } };
    int row = mission;
    if (mission == 2 && section == 0) row = 5;
    if (mission == 3 && !both_playing()) row = 4;
    return exit_target_tbl[row][cur_player];
}

static void exit_step_begin(void)   /* @B0F6 first frame of a step: set the players walking */
{
    if (stage_end_phase & 0x80) return;
    stage_end_phase |= 0x80;
    for (int p = 0; p < 2; p++) if (!(players[p]->cond & 0x40)) players[p]->speed = 0x10;       /* not while in the air */
}

static void exit_step_next(void)   /* @B117 */
{
    stage_end_phase = (stage_end_phase & 0x0F) + 1;             /* b7 clear: the new step has not begun */
    stage_end_ready = 0;
}

static void exit_walk_move(obj *p)   /* @B268 */
{
    static const u8 exit_free_move_tbl[5][6] = { [2] = { 0x00, 0xFF } };        /* @B289: mission 2, step 1 passes the back wall and the gate */
    if (exit_free_move_tbl[mission][stage_end_phase & 0x0F]) { far_object_move_fe80(p); col_floor = 0x80; }     /* pretend there is ground */
    else move_with_map(p);
}

/* Player p walks to the target of the step; sets his bit in stage_end_ready there. Someone without lives counts as arrived. */
static void exit_player_walk(obj *p)   /* @B15D */
{
    if (!(p->on & ACTIVE)) {
        if (p->lives == 0) { stage_end_ready |= cur_player + 1; return; }       /* @B254 */
        player_respawn(p);                                      /* takes a life */
    }
    if (frame_count & 1) {                                      /* the walk runs on every second frame, the drawing on all */
        player_read_input(p);                                   /* only for the states below; the walk ignores the stick */
        u8 state = p->state & 0x3F;
        if (state == 5) p->state = 4;                           /* @B192 lies on the floor: get up at once */
        else if (state != 0) { player_state_tbl[state](p); far_player_leave_screen(p); }        /* finish what he is doing */
        else {
            if (!(p->state & STATE_BEGUN)) { state_begin(p); set_motion(p, MOVE_POLAR); p->timer = 1; p->speed = 0x10; }        /* @B19D */
            const exit_target *t = &exit_target_list()[stage_end_phase & 0x0F];
            F(p, 0x37) = t->pictures;
            autowalk_direction(p, &t->axis);                    /* exit_walk_steer @B25E */
            far_walk_animate(p);
            exit_walk_move(p);
            if (!(col_floor & 0xF0) && !(col_floor2 & 0xF0)) p->state = 0x11;   /* @B207 walked over an edge: fall */

            bool arrived;
            u16 pos = t->axis ? p->y : p->x;                    /* @B20C */
            if (mission == 2 && section == 0 && (stage_end_phase & 0x0F) == 0)
                arrived = (s16)(t->target - pos) < 0;           /* @B229 only has to be passed */
            else arrived = abs((s16)(t->target - pos)) < 4;     /* @B231 */
            if (arrived) { stage_end_ready |= cur_player + 1; p->speed = 0; }   /* @B244 */
        }
    }
    far_draw_list_add(p);                                       /* @B24F */
}

static bool exit_players_walk(void)   /* @B124 true (carry) = both have arrived */
{
    for (cur_player = 0; ; cur_player++) {                      /* left at 1 */
        obj *p = players[cur_player];
        if (p->weapon) item_release(p)->state = 1;              /* the carried item flies off */
        exit_player_walk(p);
        if (cur_player == 1) break;
    }
    return (stage_end_ready & 3) == 3;
}

/* Mission 2 section 1: walk to the gate and have it opened. The gate toggles b0 of gate_flags when its movement ends (b0:5614). */
static void exit_m2_s1_step0(void)   /* @B017 */
{
    pal_set_spr = 3;
    exit_step_begin();
    if (!exit_players_walk()) return;
    if (gate_flags & 0x01) exit_step_next();                    /* open */
    else if (!(gate_flags & 0x40)) gate_flags |= 0x80;          /* shut and at rest: start */
}

/* Walk through it; it closes behind the players; next mission. */
static void exit_m2_s1_step1(void)   /* @B039 */
{
    exit_step_begin();
    if (!exit_players_walk()) return;
    player1.pose = player2.pose = 0x7F;                         /* invisible */
    player1.speed = player2.speed = 0;
    if (gate_flags & 0x01) {                                    /* still open */
        if (!(gate_flags & 0x40)) gate_flags |= 0x80;           /* at rest: start, this time it closes */
        return;
    }
    player1.status = player2.status = 0;                        /* @B061 */
    stage_end_phase = SEQUENCE_OVER;
    stage_end_ready = 0;
    mission++;
    section = 0;
}

/* Step tables, entered from stage_end_mission3 @AFF4 with the step in b3-0 of stage_end_phase. */
static const routine exit_m2_s0_steps[] = { stage_end_step_walk, stage_end_step_walk, stage_end_step_text, stage_end_step_leave };      /* @B00B */
static const routine exit_m2_s1_steps[] = { exit_m2_s1_step0, exit_m2_s1_step1 };                                                       /* @B013 */
static const routine *const exit_m2_tbl[] = { exit_m2_s0_steps, exit_m2_s1_steps };                                                     /* @B007 by section */

static void exit_m3_2p_step1(void)   /* @B08D two players left: they must fight each other */
{
    far_text_print_feb0(0x0F);                                  /* LET'S FIGHT 1PLAYER VS 2PLAYER */
    exit_step_begin();
    if (!exit_players_walk()) return;
    player1.status = player2.status = 0;
    stage_end_phase = SEQUENCE_OVER;
    stage_end_ready = 0;
    section++;                                                  /* section 1 = the duel */
    player1.lives = player2.lives = 0;
    player1.energy = player2.energy = FULL_ENERGY;
    far_clock_init();
    far_hud_draw_lives_fae4();
    player1.facing = 0x00;                                      /* face to face */
    player2.facing = 0x80;
}

static void exit_step_nop(void) { }   /* @B0F5 the scene itself runs in ending_update, bank 3 */

static void exit_m3_1p_step1(void)   /* @B0E1 one player: to the middle of the hall, then the ending */
{
    exit_step_begin();
    if (!exit_players_walk()) return;
    exit_step_next();                                           /* step 2 starts ending_update */
    end_npc.state = 1;                                          /* the woman falls from the wall */
}

static void exit_mission3(void)   /* @B074 */
{
    static const routine exit_m3_2p_steps[] = { stage_end_step_walk, exit_m3_2p_step1 };                /* @B089 */
    static const routine exit_m3_1p_steps[] = { stage_end_step_walk, exit_m3_1p_step1, exit_step_nop }; /* @B0DB */
    if (both_playing()) { exit_m3_2p_steps[stage_end_phase & 0x0F](); return; }
    if (stage_end_phase == 0) area_done = 1;                    /* @B0D2 very first frame: let the camera go on */
    exit_m3_1p_steps[stage_end_phase & 0x0F]();
}


/* ==== 2. Opening scenes, called from mission_intro @84E4 ==== */

static void intro_players_init(void)   /* @B357 */
{
    cur_player = 0; player_place_start(&player1);               /* intro_player_init @B36C */
    if (player_mask & 0x80) { cur_player++; player_place_start(&player2); }     /* two player game */
}

/* Down (mission 0: out of the garage) until the depth is below the limit, then right to the target. */
static void intro_player_walk(obj *p)   /* @B387 */
{
    static const u8 intro_message_tbl[2] = { 0x10, 0x13 };      /* @B404 MISSION 1, MISSION 4 */
    static const struct { u16 y_limit, x_target[2]; } intro_walk_limits[2] = {          /* @B406 missions 0 and 3 */
        { 0x0120, { 0x0060, 0x0080 } }, { 0x001F, { 0x1560, 0x1580 } } };

    if (!(p->on & ACTIVE)) { intro_ready |= cur_player + 1; return; }           /* not playing: counts as arrived */
    if (mission != 0 || intro_door_n >= 5) {                    /* mission 0: not before the door is open */
        if (mission == 0) p->dir = SOUTH;
        else p->dir = cur_player == 1 ? 0x90 : 0x78;            /* @B39A slightly apart */
        p->speed = 8;                                           /* 1 pixel per frame */
        far_text_print_feb0(intro_message_tbl[mission & 1]);
        int row = (mission & 2) >> 1;
        if (p->y < intro_walk_limits[row].y_limit) {            /* @B3CF */
            p->dir = EAST;
            if (intro_walk_limits[row].x_target[cur_player] < p->x) { p->speed = 0; intro_ready |= cur_player + 1; }
        }
        far_object_move_fe80(p);                                /* without collision */
        if (frame_count & 1) far_walk_animate(p);
    }
    far_draw_list_add(p);
}

static void intro_players_walk(void)   /* @B376 */
{
    cur_player = 0; intro_player_walk(&player1);
    cur_player = 1; intro_player_walk(&player2);
}

/* intro_door_init @B412 and intro_door_update @B41C call bank 1 $6246 and $6281: a door of five item records that opens once intro_door_hold is 0.
 *
 * The scene of mission 0. Enemy records serve as actors: 0 the woman, 1 the man who punches her, 2-4 three more men.
 * All share this start: +$31 b7 = placed. */
static bool place_actor(obj *o, u16 x, u16 y, u8 type, u8 state)
{
    if (F(o, 0x31) & 0x80) return false;
    F(o, 0x31) |= 0x80;
    o->x = x; o->y = y; o->z = 0x0100;                          /* $100 = the ground */
    o->type = type; o->state = state;
    return true;
}
/* First frame of a state: timers cleared, speed 8 in the one state that walks. */
static void actor_state_begin(obj *o, u8 walking_state)
{
    if (o->state & STATE_BEGUN) return;
    u8 state = o->state;
    o->state |= STATE_BEGUN;
    o->timer = o->step = 0;
    o->on = (o->on & 0xF0) | ACTIVE | MOVE_POLAR;
    o->speed = state == walking_state ? 8 : 0;
}
/* Count the time in the current picture; true = the limit is reached, the next picture begins. */
static bool next_picture(obj *o, u8 frames)
{
    if (++o->timer < frames) return false;
    o->timer = 0; o->step++;
    return true;
}
enum { SND_STEP = 0x92, SND_SCREAM = 0x99, SND_BLOW = 0x80 };

/* The woman: 0 stands, 1 is hit, 4 is lifted, 5 is carried off. States 2 and 3 have no routine and are never set. */
static void intro_victim_stand(obj *o)   /* @B4DD */ { o->pose = 8; }

static void intro_victim_hit(obj *o)   /* @B4E2 */
{
    o->pose = 1 + o->step;
    if (next_picture(o, (o->step == 0 ? 8 : 0x14) + 1) && o->step >= 2) o->state = 4;           /* this limit is inclusive: 9 and 21 frames */
}
static void intro_victim_lift(obj *o)   /* @B50D */
{
    o->pose = 3;
    if (++o->timer >= 0x10) { o->state = 5; o->dir = EAST; }
}
static void intro_victim_carried(obj *o)   /* @B525 the man is part of these pictures */
{
    o->pose = 4 + o->step;
    if (!next_picture(o, 8)) return;
    if (o->step & 1) sound(SND_STEP);
    if (o->step >= 4) o->step = 0;
}

static void intro_victim_init(obj *o)   /* @B451 */ { place_actor(o, 0x0078, 0x0120, 0x1F, 0); }

static void intro_victim_trigger(obj *o)   /* @B474 the fist is out: scream */
{
    if ((o->state & 0x7F) == 0 && (enemy(1)->state & 0x7F) == 3 && enemy(1)->step == 2) { o->state = 1; sound(SND_SCREAM); }
}
static void intro_victim(void)   /* @B43E */
{
    static const obj_routine intro_victim_state_tbl[6] = { intro_victim_stand, intro_victim_hit, NULL, NULL, intro_victim_lift, intro_victim_carried };  /* @B4D1 */
    obj *o = enemy(0);
    intro_victim_init(o);
    intro_victim_trigger(o);
    actor_state_begin(o, 5);                                    /* @B498 */
    far_object_move_fe80(o);                                    /* @B4BD */
    intro_victim_state_tbl[o->state & 0x7F](o);                 /* @B4C1 */
    far_draw_list_add(o);
}

/* The man: 2 walks in, 0 stands, 3 punches. b7 of a pose = looks to the left. */
static void intro_attacker_wait(obj *o)   /* @B5DC */
{
    o->pose = 0x84;
    if (++o->timer >= 0x10) o->state = 3;
}
static void intro_attacker_walk(obj *o)   /* @B5F0 */
{
    o->pose = 0x84 + o->step;
    if (++o->timer >= 8) {
        if (!(o->step & 1)) sound(SND_STEP);
        o->timer = 0;
        if (++o->step >= 4) o->step = 0;                        /* @B61A never needed, the way is only 16 pixels */
    }
    if ((u16)(cam_x + 0x90) >= o->x) o->state = 0;
}
static void intro_attacker_punch(obj *o)   /* @B62D */
{
    static const u8 intro_attacker_punch_pose[8] = { 0xAC, 0xAD, 0xAE, 0x84, 0x84, 0x84, 0x84, 0x84 };          /* @B65C */
    static const u8 intro_attacker_punch_time[8] = { 8, 8, 8, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF };                   /* @B664 */
    o->pose = intro_attacker_punch_pose[o->step];
    if (next_picture(o, intro_attacker_punch_time[o->step]) && o->step == 2) sound(SND_BLOW);
}
static void intro_attacker(void)   /* @B553 */
{
    static const obj_routine intro_attacker_state_tbl[6] = { intro_attacker_wait, NULL, intro_attacker_walk, intro_attacker_punch };            /* @B5D0 */
    u8 victim = enemy(0)->state & 0x7F;
    if (victim == 4 || victim == 5) return;                     /* drawn as part of the woman's pictures */
    obj *o = enemy(1);
    if (place_actor(o, 0x00A0, 0x0120, 8, 2)) o->dir = WEST;    /* @B570 */
    actor_state_begin(o, 2);                                    /* @B597 */
    far_object_move_fe80(o);                                    /* @B5BC */
    intro_attacker_state_tbl[o->state & 0x7F](o);               /* @B5C0 */
    far_draw_list_add(o);
}

static void intro_followers(void)   /* @B66C */
{
    static const struct { u16 x, y; u8 type; } intro_follower_tbl[3] = { { 0xB8, 0x124, 3 }, { 0xC8, 0x118, 9 }, { 0xE0, 0x130, 2 } };          /* @B6BB */
    for (int n = 0; n < 3; n++) {
        obj *o = enemy(2 + n);
        place_actor(o, intro_follower_tbl[n].x, intro_follower_tbl[n].y, intro_follower_tbl[n].type, 0);        /* @B68B */
        /* @B6CA walk after the woman when she has passed; let the door go up when she is nearly out */
        u16 woman_x = enemy(0)->x;
        bool walking = (o->state & 0x7F) == 2;
        if (!walking && woman_x > (u16)(cam_x + 0xA0)) { o->dir = EAST; o->state = 2; walking = true; }
        if (walking && intro_door_hold && woman_x > (u16)(cam_x + 0xE0)) intro_door_hold = 0;
        actor_state_begin(o, 2);                                /* @B6FE */
        far_object_move_fe80(o);                                /* @B726 */
        o->pose = 0x84;                                         /* @B72D stands, looks to the left */
        if ((o->state & 0x7F) == 2) {
            o->pose = 4 + o->step;
            if (next_picture(o, 8) && o->step >= 4) o->step = 0;
        }
        far_draw_list_add(o);
    }
}

static void intro_kidnap_end(void)   /* @B762 */
{
    if (enemy(0)->x < 0x0110) return;                           /* 16 pixels beyond the right edge */
    for (u8 *p = (u8 *)enemies; p < (u8 *)enemies + 6 * 0x55; p++) *p = 0;      /* one record more than the scene uses */
    pal_set_spr = 0;                                            /* the normal set of mission 0; also the mark that the scene is over */
}

static void intro_kidnap_update(void)   /* @B426 */
{
    if (mission != 0 || pal_set_spr == 0) return;               /* mission_intro has set 5 */
    intro_victim();
    intro_attacker();
    intro_followers();
    intro_kidnap_end();
}


/* ==== 3. Power-on test ==== */

extern const u8 rom_checksums[4];                               /* @FFE0 8 bit sums: ROMs of banks 0/1, 2/3, 4/5, and $8000-$DFFF */
extern u8 rom_window[0x4000], rom_fixed[0x6000];                /* $4000-$7FFF, $8000-$DFFF */
extern void put_text(int line, int column, const char *);       /* cell = 4, ASCII - $20; 64 cells per line */
extern void far_flip_screen_set(void), sub_cpu_halt_wait(void), reset_continue(void);

static void wait_vblank_end(void)   /* @B793 */ { while (IO_EXTRA & 0x08) ; }
static void wait_vblank(void)       /* @B79B */ { while (!(IO_EXTRA & 0x08)) ; }

static void delay_frames(u8 n)   /* @B77C 0 = 256 frames */
{
    do { wait_vblank(); wait_vblank_end(); } while (--n);
}

static void selftest_print(int line, bool error)   /* @B910 */
{
    static const char *const selftest_text_tbl[6] = { "WORK RAM", "ROM 1", "ROM 2", "ROM 3", "ROM 4", "63701" };        /* @B950 */
    put_text(8 + line, 8, selftest_text_tbl[line]);             /* $1A10 + $80 * line */
    put_text(8 + line, 24, error ? "ERROR" : "OK");             /* $1A30 + $80 * line */
}

static void set_bank_register(u8 v) { bank_shadow = v; IO_BANKSWITCH = v; }

/* Jumped to from reset. A bad RAM or ROM is only reported, the game starts all the same. */
static void selftest(void)   /* @B813 */
{
    static const u8 selftest_ram_patterns[5] = { 0x00, 0x44, 0x99, 0xAA, 0xBB };        /* @B90B the fifth is not used */
    u8 saved_bank = bank_shadow;                                /* in U together with $3B: the test runs over them */
    bool error = false;
    for (int a = 0; a < 0x1000 && !error; a++)                  /* interrupts stay on, no subroutine is called */
        for (int i = 3; i >= 0; i--) {                          /* $00 comes last: the RAM is clear afterwards */
            ((volatile u8 *)ram)[a] = selftest_ram_patterns[i];
            if (((volatile u8 *)ram)[a] != selftest_ram_patterns[i]) { error = true; break; }
        }
    bank_shadow = saved_bank;
    far_flip_screen_set();
    selftest_print(0, error);

    bank_shadow &= 0x1F;                                        /* @B842 */
    for (int rom = 0; rom < 3; rom++) {
        u8 sum = 0;
        for (int half = 0; half < 2; half++) {
            IO_BANKSWITCH = bank_shadow;
            for (int a = 0; a < 0x4000; a++) sum += rom_window[a];
            bank_shadow += 0x20;
        }
        selftest_print(rom + 1, sum != rom_checksums[rom]);
    }
    u8 sum = 0;                                                 /* @B88E */
    for (int a = 0; a < 0x6000; a++) sum += rom_fixed[a];       /* $E000-$FFFF is not tested */
    selftest_print(4, sum != rom_checksums[3]);

    sub_done = 0;                                               /* @B8B1 the sprite CPU has tested itself after its reset */
    set_bank_register(bank_shadow | 0x10);                      /* halt it */
    while (IO_EXTRA & 0x10) ;
    set_bank_register(bank_shadow & ~0x10);                     /* run */
    while (!(IO_EXTRA & 0x10)) ;
    IO_SUB_NMI = bank_shadow;                                   /* the value does not matter: NMI to it */
    while (!((volatile u8 *)&sub_done)[0]) ;                    /* its answer; without one the program stays here, no message */
    sub_cpu_halt_wait();
    if (com_ram[0] != 0x84) { selftest_print(5, true); for (;;) ; }             /* @B8E6 */
    selftest_print(5, false);
    delay_frames(0x80);
    set_bank_register(bank_shadow & 0x1F);
    reset_continue();
}


/* ==== 4. Enemies ==== */

extern void far_enemies_measure(void), far_rank_sort_all(void), far_enemies_rank(void), far_enemies_seek_items(void), far_enemies_leave(void);
extern void enemy_load_target(obj *);                           /* b1:5BFD through enemy_target_load @BA9D */
extern bool enemy_frame_check(obj *);                           /* b1:5E91 through enemy_frame_gate @BB15; carry = the turn of this enemy */
extern void far_enemy_item_contact(obj *), far_enemy_throw_item(obj *), far_damage_apply(obj *), far_floor_probe(obj *);
extern void far_enemy_remove_mission1(obj *), far_enemy_remove_mission2(obj *), far_enemy_remove_far(obj *), far_enemy_drop_behind(obj *);
extern void far_floor_conveyor(obj *), far_floor_pit_4(obj *), far_floor_pit_6(obj *), far_floor_hazard_5(obj *);
extern void far_type2_try_shot(obj *), far_enemy_type2_counter(obj *);
extern void final_spawn(void);                                  /* b1:6376 through enemy_reinforce_m3 @BB64 */

/* @BADD by +$1B b5-0: 0 idle and AI, 1 knocked down, 2 hit, 3 dazed, 4 gets up, 5 lies, 6 holds a player, 7 and 8 attack, 9 held, $A grapple, $B falls out
 * of the picture, $C-$F hidden in a pair ($D: picks up), $10 ambush, $11 leap, $12 ladder, $13-$15 walk in, $16 lifts an item, $17 shakes,
 * $18 sinks in water, $19 entry of the last boss, $1A/$1B reinforcement of the last fight. */
extern const obj_routine enemy_state_tbl[28];

static void enemy_state_run(obj *e)   /* @BAA7 */
{
    if (!(e->on & ACTIVE)) return;
    if (e->on & IN_PLAY) {
        far_damage_apply(e);                                    /* may set a reaction state */
        if (!(e->rank & 0x80)) {                                /* the ranks were dealt anew */
            if ((e->state & 0x3F) == 0) e->state = 0;           /* idle: b7 off, so state 0 begins again and decides */
            e->rank |= 0x80;
        }
    }
    enemy_state_tbl[e->state & 0x3F](e);
    far_floor_probe(e);                                         /* for the floor checks below */
}

static void enemy_update_m0(obj *e)   /* @BA25 */
{
    far_enemy_item_contact(e);
    enemy_state_run(e);
    far_enemy_throw_item(e);
}
static void enemy_update_m1(obj *e)   /* @BA31 */
{
    far_enemy_remove_mission1(e);
    enemy_state_run(e);
    far_floor_conveyor(e);
    far_enemy_item_contact(e);
    far_floor_pit_4(e);
    far_enemy_throw_item(e);
}
static void enemy_update_m2(obj *e)   /* @BA46 */
{
    far_enemy_remove_mission2(e);
    far_enemy_item_contact(e);
    enemy_state_run(e);
    far_floor_pit_4(e);
    far_enemy_throw_item(e);
    far_floor_hazard_5(e);
}
static void enemy_update_m3(obj *e)   /* @BA5B */
{
    far_enemy_item_contact(e);
    final_spawn();
    enemy_state_run(e);
    far_enemy_throw_item(e);
    far_type2_try_shot(e);
    far_enemy_drop_behind(e);
    far_enemy_type2_counter(e);
    far_floor_pit_6(e);
}

/* Is this enemy to be updated in this pass? @B9D7-$BA03 */
static bool enemy_has_turn(obj *e)
{
    if ((e->state & 0x3F) == 0x0B) return true;                 /* falls out of the picture: on every pass */
    bool anywhere = mission == 3 && area_no != 0;
    if (!anywhere && (u16)(cam_x + 0x130) < e->x)               /* far to the right */
        if (!(stage_flags & 0x80) || stage_ending) return false;        /* only once the boss is gone and before the exit sequence */
    return enemy_frame_check(e);
}

static void enemies_update(void)   /* @B9B0 */
{
    static const obj_routine enemy_mission_tbl[4] = { enemy_update_m0, enemy_update_m1, enemy_update_m2, enemy_update_m3 };     /* @BA1D */
    if (!(frame_count & 1)) {
        far_enemies_measure();
        if (!(frame_count & 0x1E)) { far_rank_sort_all(); far_enemies_rank(); far_enemies_seek_items(); }       /* every 32 passes */
    }
    for (enemy_index = 0; enemy_index < 9; enemy_index++) {
        obj *e = enemy(enemy_index);
        if (e->on & ACTIVE) {
            enemy_load_target(e);
            if (enemy_has_turn(e)) {
                if (e->weapon) OBJ(e->item)->facing = e->facing;
                enemy_mission_tbl[mission](e);
            }
            if (e->on & ACTIVE) {                               /* @BA73 */
                far_enemy_remove_far(e);                        /* its own tests need b7 and b6 only; the drawing follows even if it frees the record */
                if (far_object_on_screen_fefb(e)) far_draw_list_add(e);         /* carry clear = on the screen */
            }
        }
        F(e, 0x34) &= 0x0C;                                     /* @BA82 the item contact of this pass is over */
    }
    far_enemies_leave();
}


/* ==== 5. Items ==== */

extern void item_move(obj *), item_next_state(obj *), item_launch(obj *, u8 entry), item_follow_holder(obj *);          /* CB2A CBC1 CD7C CE38 */
extern void item3_update(obj *), item5_update(obj *), item6_update(obj *), item7_update(obj *), item14_update(obj *);
extern const obj_routine item_type_tbl_b5[20];                  /* @BC27 bank 5 */
extern void item_remove_offscreen(obj *), trap_choose(void);    /* b5:6A1B b5:5709 */
static void item0_update(obj *), item4_update(obj *);

static void item_update_b5(obj *i)   /* @BC14 */ { item_type_tbl_b5[i->kind & 0x1F](i); }
static void item_nop(obj *i)         /* @BC58 */ { }

static void items_update(void)   /* @BB82 */
{
    static const obj_routine item_type_tbl[20] = {              /* @BBEC by kind */
        item0_update,                                           /* oil drum */
        item_update_b5, item_update_b5,                         /* lift, animated part of mission 1 */
        item3_update, item4_update, item5_update, item6_update, item7_update,   /* rock, box, dynamite, knife, bat */
        item_update_b5, item_update_b5, item_update_b5, item_update_b5, item_update_b5, item_update_b5,         /* flash, ambusher, wall, trap, doors */
        item14_update, item_update_b5,                          /* whip, bullet (moved in bank 3) */
        item_nop, item_nop, item_nop, item_nop };               /* pictures only */
    for (int n = 0; n < 16; n++) {
        obj *i = item(n);
        if (!(i->on & ACTIVE)) continue;
        if ((n ^ frame_count) & 1) {                            /* every second pass */
            bool carriable = i->kind == 0x0E || (i->kind >= 3 && i->kind < 8);          /* kind 0 can be carried too but is missing here */
            if (carriable && (i->hold & 0x80) && OBJ(i->holder)->weapon == 0) {         /* carried by somebody with empty hands */
                i->on = 0; i->hold = 0; i->holder = 0;          /* @BBB4 */
                continue;
            }
            item_type_tbl[i->kind & 0x1F](i);
        }
        if (far_object_on_screen_fefb(i)) far_draw_list_add(i);
        item_remove_offscreen(i);                               /* item_range_check @BC4F */
    }
    cur_player = frame_count & 1;                               /* @BBE0 */
    trap_choose();                                              /* b5_trap_choose @BC59 */
}

/* Item states: 0 carried, 1 knocked loose, 2 thrown, 3/4/$10 dynamite, 5 at rest, 6 rolls, 7 rebound from a wall, 8 landing, 9 on a conveyor belt,
 * $A into a pit, $B over an edge, $C sinks in water, $D-$F bounces, $11 knife has hit, $12 removed, $13 kicked. item_next_state changes them. */

static void stop(obj *i)             { set_motion(i, MOVE_POLAR); i->speed = 0; }
static void slide(obj *i, u8 speed)  { set_motion(i, MOVE_POLAR); i->speed = speed; }           /* along the heading +$0D; $10 = 2 pixels per update */

/* Turn round after a wall. The X speed loses 2.00; only a negative result becomes 1.00, so $200-$2FF give 0-$FF. */
static void rebound(obj *i)
{
    bool to_left = i->vx < 0;
    s16 v = to_left ? -i->vx : i->vx;
    v -= 0x0200;
    if (v < 0) v = 0x0100;
    i->vx = to_left ? v : -v;
    i->facing ^= 0x80;
}
static void bounce(obj *i, s16 loss) { i->vz = -i->vz - loss; }

/* ---- kind 0: oil drum ---- */

static void item0_begin_none(obj *i)    /* @BCB5 */ { }
static void item0_begin_stop(obj *i)    /* @BCB6 */ { stop(i); }
static void item0_begin_eject(obj *i)   /* @BCC1 */ { item_launch(i, 0); }
static void item0_begin_throw(obj *i)   /* @BCC7 */ { item_launch(i, 1); }
static void item0_begin_rest(obj *i)    /* @BCCD */ { item0_begin_stop(i); }
static void item0_begin_slide(obj *i)   /* @BCD1 */ { i->attack = 0; slide(i, 0x10); }          /* +$1E of an item = type of the thrower: forgotten */
static void item0_begin_rebound(obj *i) /* @BCE1 */ { rebound(i); }
static void item0_begin_roll(obj *i)    /* @BD12 */ { item0_begin_slide(i); }                   /* never set: a drum bounces instead */
static void item0_begin_carried(obj *i) /* @BD16 */ { slide(i, 0x10); i->dir = EAST; }          /* conveyor belt */
static void item0_begin_fall(obj *i)    /* @BD27 */ { item_launch(i, 0x11); }
static void item0_begin_edge(obj *i)    /* @BD2D */ { item_launch(i, 0x10); }
static void item0_begin_bounce1(obj *i) /* @BD33 */ { sound(0x84); bounce(i, 0x0600); }
static void item0_begin_bounce2(obj *i) /* @BD48 */ { bounce(i, 0x0500); }
static void item0_begin_bounce3(obj *i) /* @BD58 */ { bounce(i, 0x0100); }
static void item0_begin_fall2(obj *i)   /* @BD68 */ { item_launch(i, 0x11); }                   /* never run: $CD1B frees the record at once */
static void item0_state_run(obj *);
static void item0_begin_fast_slide(obj *i)   /* @BD6E */
{
    slide(i, 0x30);
    item0_state_run(i);                                         /* the RTS is missing: one update too many */
}

static void item0_state_begin(obj *i)   /* @BC73 */
{
    static const obj_routine item0_begin_tbl[20] = {            /* @BC8D */
        item0_begin_stop, item0_begin_eject, item0_begin_throw, item0_begin_none, item0_begin_none, item0_begin_rest, item0_begin_slide,
        item0_begin_rebound, item0_begin_roll, item0_begin_carried, item0_begin_fall, item0_begin_edge, item0_begin_stop, item0_begin_bounce1,
        item0_begin_bounce2, item0_begin_bounce3, item0_begin_none, item0_begin_none, item0_begin_fall2, item0_begin_fast_slide };
    if (i->state & STATE_BEGUN) return;
    u8 state = i->state;
    i->state |= STATE_BEGUN;
    item0_begin_tbl[state](i);
    i->timer = i->step = 0;                                     /* after the set-up */
}

/* Most states only show pictures: one per step, each for a number of updates; $FF = until the state changes. */
static void pictures(obj *i, const u8 *pose, const u8 *time)
{
    i->pose = pose[i->step];
    next_picture(i, time[i->step]);
}

static void item0_state_none(obj *i)   /* @BDB9 */ { }
static void item0_held(obj *i)         /* @BDBA */ { item_follow_holder(i); }
static void item0_ejected(obj *i)      /* @BDBE */
{
    static const u8 item0_ejected_pose[4] = { 0x01, 0x03, 0x0B, 0x0B }, item0_ejected_time[4] = { 4, 4, 0xFF, 0xFF };
    pictures(i, item0_ejected_pose, item0_ejected_time);
}
static void item0_thrown(obj *i)       /* @BDE9 */
{
    static const u8 item0_thrown_pose[4] = { 0x01, 0x03, 0x0B, 0x0B }, item0_thrown_time[4] = { 4, 4, 0xFF, 0xFF };
    pictures(i, item0_thrown_pose, item0_thrown_time);
}
static void item0_rest(obj *i)         /* @BE14 */ { i->pose = 5; }

static void item0_slide(obj *i)        /* @BE19 states 6 and $13 */
{
    static const u8 item0_slide_pose[4] = { 0x05, 0x06, 0x08, 0x86 };           /* the fourth is not used */
    if (i->speed == 0) { i->state = 5; return; }                /* the picture is not set again: item0_state_run turns the old one once more (bug) */
    if (frame_count & 4) i->speed -= 2;                         /* 4 less per 8 passes */
    i->pose = item0_slide_pose[i->step];
    if (next_picture(i, 4) && i->step >= 3) i->step = 0;
}
static void item0_rebound(obj *i)      /* @BE5A */
{
    static const u8 item0_rebound_pose[6] = { 0x0B, 0x0F, 0x0C, 0x0D, 0x09, 0x09 }, item0_rebound_time[6] = { 3, 3, 3, 3, 0xFF, 0xFF };
    pictures(i, item0_rebound_pose, item0_rebound_time);
}
static void item0_roll(obj *i)         /* @BE89 */
{
    static const u8 item0_roll_pose[5] = { 0x0A, 0x07, 0x0A, 0x07, 0x04 };
    i->pose = item0_roll_pose[i->step];
    if (next_picture(i, 2) && i->step >= 5) i->state = 6;
}
static void item0_carried(obj *i)      /* @BEB6 */ { i->pose = 5; }
static void item0_edge(obj *i)         /* @BEBB */ { i->pose = 5; }

/* State $C of all carriable kinds: a splash, then the record is free. */
static void item_vanish(obj *i)        /* @BEC0 */
{
    i->type = 0x16;
    i->pose = i->step;
    if (!next_picture(i, 2) || i->step < 3) return;
    i->on = 0;
    if (i->kind == 6) item6_free_n--;                           /* the counters of kinds 0, 3, 4 and 5 are forgotten (bug) */
}
static void item0_bounce1(obj *i)      /* @BEEF */
{
    static const u8 item0_bounce1_pose[3] = { 0x0A, 0x05, 0x09 }, item0_bounce1_time[3] = { 4, 0xFF, 0xFF };
    pictures(i, item0_bounce1_pose, item0_bounce1_time);
}
static void item0_bounce2(obj *i)      /* @BF18 */
{
    static const u8 item0_bounce2_pose[3] = { 0x07, 0x05, 0x05 }, item0_bounce2_time[3] = { 4, 0xFF, 0xFF };
    pictures(i, item0_bounce2_pose, item0_bounce2_time);
}
static void item0_bounce3(obj *i)      /* @BF41 */
{
    static const u8 item0_bounce3_pose[4] = { 0x07, 0x07, 0x07, 0x07 }, item0_bounce3_time[4] = { 4, 4, 0xFF, 0xFF };
    pictures(i, item0_bounce3_pose, item0_bounce3_time);
}
static void item0_fall_gone(obj *i)    /* @BF6C never run, see item0_begin_fall2 */
{
    i->pose = 5;
    if (++i->timer >= 4) i->on = 0;
}

static void item0_state_run(obj *i)   /* @BD7A */
{
    static const obj_routine item0_state_tbl[20] = {            /* @BD91 */
        item0_held, item0_ejected, item0_thrown, item0_state_none, item0_state_none, item0_rest, item0_slide, item0_rebound, item0_roll, item0_carried,
        item0_carried, item0_edge, item_vanish, item0_bounce1, item0_bounce2, item0_bounce3, item0_state_none, item0_state_none, item0_fall_gone, item0_slide };
    item0_state_tbl[i->state & 0x7F](i);
    if (i->facing & 0x80) i->pose ^= 0x80;                      /* looks to the left */
}

static void item0_update(obj *i)   /* @BC63 */
{
    item0_state_begin(i);
    item_move(i);
    item0_state_run(i);
    item_next_state(i);
}

/* ---- kind 4: box. The rest of its routines is at $C000 and above ---- */

extern void item4_animate(obj *);                               /* C092 as item0_state_run */
extern void item4_init_land(obj *), item4_init_belt(obj *), item4_init_belt_end(obj *), item4_init_fall(obj *), item4_init_bounce1(obj *);
extern void item4_init_bounce2(obj *), item4_init_bounce3(obj *), item4_init_removed(obj *), item4_init_fast_slide(obj *);

static void item4_begin_none(obj *i)    /* @BFCF */ { }
static void item4_begin_stop(obj *i)    /* @BFD0 */ { stop(i); }
static void item4_begin_eject(obj *i)   /* @BFDB */ { item_launch(i, 3); }
static void item4_begin_throw(obj *i)   /* @BFE1 */ { item_launch(i, 4); }
static void item4_begin_rest(obj *i)    /* @BFE7 */ { item4_begin_stop(i); }
static void item4_begin_slide(obj *i)   /* @BFEB */ { slide(i, 0x10); }                         /* unlike the drum it remembers its thrower */
static void item4_begin_rebound(obj *i) /* @BFF8 */ { rebound(i); }

static void item4_state_begin(obj *i)   /* @BF8D as item0_state_begin */
{
    static const obj_routine item4_begin_tbl[20] = {            /* @BFA7 */
        item4_begin_stop, item4_begin_eject, item4_begin_throw, item4_begin_none, item4_begin_none, item4_begin_rest, item4_begin_slide,
        item4_begin_rebound, item4_init_land, item4_init_belt, item4_init_belt_end, item4_init_fall, item4_begin_stop, item4_init_bounce1,
        item4_init_bounce2, item4_init_bounce3, item4_begin_none, item4_begin_none, item4_init_removed, item4_init_fast_slide };
    if (i->state & STATE_BEGUN) return;
    u8 state = i->state;
    i->state |= STATE_BEGUN;
    item4_begin_tbl[state](i);
    i->timer = i->step = 0;
}

static void item4_update(obj *i)   /* @BF7D */
{
    item4_state_begin(i);
    item_move(i);
    item4_animate(i);
    item_next_state(i);
}
