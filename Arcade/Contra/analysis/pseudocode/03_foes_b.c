/* Contra, main CPU $AED9-$BE4F: platform foes, corridor shots and foes (stages 1 and 4), penalty shots, spawning, script helpers. Part a: 03_foes_a.c ($9FB1-$AED8), which explains the record.
 * h grows to the left, v down. dir b7 set = moves towards larger h. Bank selects are left out. */
#include "contra.h"
#define H8(o)      F(o, -0x0C)
#define V8(o)      F(o, -0x0A)
#define PLUS(o)    ((o)->dir & 0x80)
#define NEXT(o, n) ((obj *)((u8 *)(o) + (n)))
#define STATUS2(o) F(o, 0x08)
#define STATUS3(o) F(o, 0x20)
#define TARGET(o)  rec(W(o, 9))
#define HITS(o)    F(o, 0x2E)
#define GROUND(c)  ((c) == 1 || (c) == 6)
enum { DYING = -2, KILLED = -1 };

/* ---- from other ranges ---- */
extern obj *rec(u16 middle); extern u16 rec_addr(const obj *o);
extern u8 difficulty, auto_scroll, stage_time, fight_lock, spawning_off, boss_dead, maze_view, p1_lives, p2_lives, aim_angle, boss_level, boss_variant, stage6_section, target_toggle, p1_shot1_pos_h;
extern s16 aim_speed_y /* h part */, aim_speed_x /* v part */;
extern obj *const boss_obj;                             /* large enemy; boss_obj->status = $1D40 */
extern u8 map_type_at(u8 h, u8 v); extern u16 math_divide(u16 dividend, u16 divisor);
extern void aim_velocity(u8 h, u8 v, u8 target_h, u8 target_v), generators_init(void), sprite_list_build(void), shot_set_picture(obj *x, const u16 *t);
extern void comp_start(obj *x, const u8 *script), comp_start_lower(obj *x, const u8 *script), comp_start_lower_by_dir(obj *x, const u16 *scripts), comp_animate(obj *x);
extern const u8 *bank_a(u16 address);                   /* pointer into bank A */
/* part a */
extern void foe_free(obj *x), foe_set_status(obj *x, u8 s), foe_die_start(obj *x), foe_dying(obj *x), foe_start_run(obj *x), foe0_runner(obj *x), foe3_aimer(obj *x), foeB_start(obj *x), foeB_throw(obj *x);
extern void foe_aim_at_point(obj *x, u8 h, u8 v), obj_follow_scroll(obj *x), eshot_explode(obj *x);
extern bool obj_move(obj *x), obj_fall(obj *x, u8 gravity), foe_fall(obj *x);       /* true = falling or level */
extern u8 foe_on_ground(const obj *x); extern obj *eshot_fire(const obj *x), *eshot_make(const obj *x, obj *first, u8 n);
/* animation scripts, bank A */
extern const u8 foe14_carrier_script[], eshot_explosion_script[], eshot8_script[], cfoe_walk_script[], cfoe_run_script[], cfoe_stand_script[], cfoe1_jump_script[], cfoe2_run_script[], cfoe_die_script[];
extern const u8 cshot_small_pic[], eshot_large_pic[], cshot_slow_script[], foe20_run_script[], foe20_jump_script[], foe21_run_script[], foe21_fire_script[], eshot_aimed_script[];

void script_set(obj *x, const u8 *script); void obj_animate(obj *x); void eshot_take_aim_speed(obj *y); void foe_choose_target(obj *x); void eshot_aimed(obj *x);
static bool cfoe_way_clear(const obj *x); static obj *cshot_new_if_clear(const obj *x), *cshot_new_shootable(const obj *x), *foe_new(const obj *x, u8 type);
static void cshot_aim(const obj *x, obj *y), cshot_make_lob(const obj *x, obj *y), cshot_explode(obj *x), penalty_shot_pair(obj *x, u8 h, u8 v), spawn_h_right(void), spawn_v_right(void);
static u8 side;                                         /* tmp59: 0 left group of spawn points, 1 right group */

void foes_kill_all(void)   /* @AED9 */                  /* end of a stage or of a boss */
{
    generators_init();
    for (int i = 0; i < 10; i++) { obj *u = foe(i); if (u->step >= 0) { u->step = KILLED; u->sub = 0; } }
}

static bool dead(obj *x)                                /* states -1, -2 of the types below that use the common death */
{ if (x->step == DYING) foe_dying(x); else if (x->step == KILLED) foe_die_start(x); else return false; return true; }

/* ---- type $10: runs like type 0, stops behind an edge and becomes type 3. Never made: in no spawn list, no code creates it ---- */
void foe10_edge_stopper(obj *x)   /* @AEF8 */
{
    foe0_runner(x);
    if (GROUND(foe_on_ground(x))) return;
    if ((u8)(H8(x) + 0x10 - 0x80 + 0x3A) > 0xB1) return;                /* middle of the picture only */
    u8 keep = H8(x);
    H8(x) = keep + (PLUS(x) ? -4 : 4);                  /* 4 pixels back */
    u8 c = foe_on_ground(x);
    H8(x) = keep;
    if (GROUND(c)) { x->type = 3; x->step = 0; x->sub = 0; }            /* @AF2A */
}

/* ---- types $14, $15: wagon with a passenger ($13 rifleman, $12 grenade thrower), stage 6. Players can ride on it ---- */
#define BOB_PHASE(o) F(o, 0x16)
#define BOB_TIME(o)  F(o, 0x17)
#define PARTNER(o)   W(o, 0x18)                         /* wagon <-> passenger */
#define CARRIED(p)   F(p, 0x1F)                         /* player: 1 = stands on a wagon */
#define CARRIER(p)   W(p, 0x4E)

static void foe14_start(obj *x)   /* @AF40 */
{
    foe_start_run(x); script_set(x, foe14_carrier_script);
    x->vh = 0x00C0; HITS(x) = 7; BOB_PHASE(x) = 0; BOB_TIME(x) = 0x20;
    obj *u = foe_new(x, 0x20);                          /* the type is replaced at once */
    if (!u) return;                                     /* no record free: empty wagon */
    PARTNER(x) = rec_addr(u); PARTNER(u) = rec_addr(x);
    H8(x) += 8; V8(u) = V8(x);                          /* @AF64 */
    u->type = x->type == 0x14 ? 0x13 : 0x12; HITS(u) = 1;
}
static void foe14_bob(obj *x)   /* @AF8E */             /* one pixel up for 3 frames, down for 16 */
{
    if (BOB_PHASE(x) == 0) { if (--BOB_TIME(x) == 0) { V8(x)--; BOB_TIME(x) = 3; BOB_PHASE(x)++; } }
    else if (--BOB_TIME(x) == 0) { V8(x)++; BOB_TIME(x) = 0x10; BOB_PHASE(x)--; }
}
static void foe14_carry_player(obj *x, obj *u, u8 moved)   /* @AFC1 */
{
    if (!u->status || u->vv < 0) return;                /* rising = jumps off */
    if (CARRIED(u) && CARRIER(u) != rec_addr(x)) return;                /* @B00C: rides on the other one */
    if ((u8)(H8(u) + 0x10 - (u8)(H8(x) + 0x18) + 0x1C) > 0x39 || (u8)(V8(u) + 0x1F - (u8)(V8(x) + 3) + 3) > 7) { CARRIED(u) = 0; return; }
    CARRIER(u) = rec_addr(x); H8(u) += moved; V8(u) = V8(x) - 0x1D; CARRIED(u) = 1;
}
static void foe14_drive(obj *x)   /* @AF80 */
{
    obj_animate(x);
    u8 old = H8(x);
    obj_move(x);
    u8 moved = H8(x) - old;
    foe14_bob(x);
    foe14_carry_player(x, &player1, moved); foe14_carry_player(x, &player2, moved);
}
void foe14_carrier(obj *x)   /* @AF32 */ { if (dead(x)) return; if (x->step == 0) foe14_start(x); else foe14_drive(x); }
void foe15_carrier(obj *x)   /* @B013 */ { foe14_carrier(x); }

static void foe_follow_carrier(obj *x)   /* @B019 */
{
    if (x->step < 0) return;
    const obj *u = rec(PARTNER(x));
    H8(x) = H8(u) + 8; V8(x) = V8(u) - 0x18;
    if (u->step < 0) x->step = KILLED;                  /* the wagon is destroyed: he dies as well */
}
void foe13_passenger(obj *x)   /* @B016 */ { foe3_aimer(x); foe_follow_carrier(x); }
void foe12_passenger(obj *x)   /* @B035 */
{ if (!dead(x)) { if (x->step == 0) foeB_start(x); else foeB_throw(x); } foe_follow_carrier(x); }     /* table @B041; never stops throwing */

/* ================= corridors (stages 1 and 4): the 12 shot records; 0-7 shots, 8-11 barrels ================= */
#define AIM(o) ((o)->f2)        /* b0-6: 0, 1 at the player, 2 and more at the opposite point of the front edge; b0 target height $E0 / $C0; b7 barrel. In use: 0, 2, $82 */

static void cshot0_fly(obj *x)   /* @B083 */
{
    obj_animate(x); obj_move(x);
    u8 end = 0xDE, danger = 0xDA;
    if (AIM(x) & 1) { end = 0xC0; danger = 0xBA; }      /* @B091: never, b0 is always 0 */
    if (AIM(x) & 0x80) { end = 0xDE; danger = 0xD6; }
    if (V8(x) >= end) { x->f5 = 2; x->step++; }
    else if (V8(x) >= danger) x->status = 0xC1;         /* harmless on most of its way */
}
static void cshot0_straight(obj *x)   /* @B069 */       /* 0: shot of the soldiers; with b7 the barrel, which players can shoot (5 hits) */
{
    switch (x->step) {                                  /* table @B073 */
    case -2: cshot_explode(x); break;
    case -1: eshot_explode(x); break;
    case 0: obj_animate(x); if (--x->f5 == 0) x->step++; break;         /* @B079 */
    case 1: cshot0_fly(x); break;
    case 2: if (--x->f5 == 0) x->status = 0; break;     /* @B0B3 */
    }
}
static void cshot_explode(obj *x)   /* @B0BA */ { x->step++; script_set(x, eshot_explosion_script); }

static void cshot1_lob(obj *x)   /* @B0C2 */            /* 1: tumbling grenade, thrown over an armour plate and in the last leg before the boss */
{
    switch (x->step) {                                  /* table @B0C8 */
    case 0:                                             /* @B0D0 */
        x->status = 0x80; script_set(x, eshot8_script); x->vv = -0x01C0;
        x->vh = H8(x) & 0x80 ? 0x0010 : -0x0010; x->step++; break;
    case 1:                                             /* @B0F0 */
        obj_animate(x); if (obj_fall(x, 0x08)) { x->status = 0xC1; x->step++; } break;
    case 2:                                             /* @B101 */
        obj_animate(x); obj_fall(x, 0x28); x->f5 = 0x20; if (V8(x) > 0xC8) cshot_explode(x); break;
    case 3: eshot_explode(x); break;
    }
}
void cshots_update(void)   /* @B048 */
{
    for (int i = 0; i < 12; i++) {
        obj *x = eshot(i);
        if (!x->status) continue;
        if (x->type == 0) cshot0_straight(x); else if (x->type == 1) cshot1_lob(x);     /* table @B065; entry -1 is an RTS, never used */
    }
}

/* ================= corridors: the first 8 foe records ================= */
static void cfoe0_walker(obj *x), cfoe1_jumper(obj *x), cfoe2_group(obj *x), cfoe3_thrower(obj *x), cfoe4_runner(obj *x), cfoe5_special(obj *x);

static void cfoe_remove_at_side(obj *x)   /* @B135 */ { if (H8(x) & 0x80 ? H8(x) >= 0xA5 : H8(x) <= 0x3B) x->status = 0; }
void cfoes_update(void)   /* @B114 */
{
    static void (*const cfoe_types[8])(obj *) = { cfoe0_walker, cfoe1_jumper, cfoe2_group, cfoe3_thrower, cfoe4_runner, cfoe5_special, cfoe3_thrower, cfoe4_runner };    /* @B147 */
    for (int i = 0; i < 8; i++) {
        obj *x = foe(i);
        if (!x->status) continue;
        F(x, 0x0B) = V8(x); cfoe_types[x->type](x); cfoe_remove_at_side(x);
    }
}

static void cfoe_die_start(obj *x)   /* @B465 */
{ script_set(x, cfoe_die_script); x->vv = -0x0240; x->vh = -0x0040; x->f5 = 0x30; x->f6 = 0x1A; x->step--; }
static void cfoe_dying(obj *x)   /* @B47D */
{
    if (H8(x) & 0x80 ? H8(x) >= 0x9D : H8(x) <= 0x43) { foe_free(x); return; }
    obj_animate(x);
    if (--x->f5 == 0) { foe_free(x); return; }
    if ((s8)--x->f6 >= 0) foe_fall(x);
}
static bool cdead(obj *x) { if (x->step == DYING) cfoe_dying(x); else if (x->step == KILLED) cfoe_die_start(x); else return false; return true; }

static void cfoe_start_speed(obj *x, s16 left)   /* @B168 */
{ x->vh = PLUS(x) ? -left : left; x->vv = 0; script_set(x, cfoe_walk_script); x->f5 = 0x10; x->step++; }
static void cfoe_start_walk(obj *x)   /* @B165 */ { cfoe_start_speed(x, -0x0180); }

static bool cfoe_in_front(const obj *x)   /* @B26B */ { return H8(x) >= 0x4B && H8(x) <= 0x95; }
enum { WAIT, AT_SIDE, MAY_SHOOT };                      /* carry clear; carry with A = 0; carry with A = 1 */
static int cfoe_walk_and_time(obj *x)   /* @B261 */
{ obj_move(x); obj_animate(x); if (--x->f5) return WAIT; return cfoe_in_front(x) ? MAY_SHOOT : AT_SIDE; }

static void cfoe_fire_start(obj *x, obj *y, u8 pause, u8 status)   /* @B19F */ { x->f5 = pause; y->status = status; eshot_take_aim_speed(y); }
static void cfoe_fire_16(obj *x, obj *y)   /* @B19A */ { cshot_aim(x, y); cfoe_fire_start(x, y, 0x10, 0x81); }

/* type 0: walks through and shoots at the player every 16 frames */
static void cfoe0_walker(obj *x)   /* @B157 */
{
    if (cdead(x)) return;
    if (x->step == 0) { cfoe_start_walk(x); return; }   /* table @B161 */
    int r = cfoe_walk_and_time(x);                      /* @B185 */
    if (r == WAIT) return;
    if (r == AT_SIDE) { x->f5 = 0x10; return; }         /* @B201 */
    obj *y = eshot_fire(x);
    if (!y) return;                                     /* @B190: f5 stays 0 = 256 frames */
    if (cfoe_way_clear(x)) { AIM(y) = 0; cfoe_fire_16(x, y); }
    else { cshot_make_lob(x, y); V8(y) = V8(x); }       /* @B1B4: here, too, f5 stays 0 */
}

/* speeds of the last aim_velocity to shot y, * 1, 5/4, 3/2, 2 by rank / 4; unchanged in the corridors */
static void aimshot_scale_speed(obj *y)   /* @B1BC */
{
    if (stage_type == 5) return;
    switch (rank / 4) {                                 /* table @B1CC */
    case 0: break;                                      /* @B1B3 */
    case 1: y->vh += y->vh >> 2; y->vv += y->vv >> 2; break;            /* @B1D4 */
    case 2: y->vh += y->vh >> 1; y->vv += y->vv >> 1; break;            /* @B1E9 */
    case 3: y->vh *= 2; y->vv *= 2; break;              /* @B1F5 */
    }
}
void eshot_take_aim_speed(obj *y)   /* @B1A3 */ { y->vh = aim_speed_y; y->vv = aim_speed_x; aimshot_scale_speed(y); }

static void cshot_aim(const obj *x, obj *y)   /* @B206 */
{
    H8(y) = H8(x) + 8; V8(y) = V8(x) + 0x10;
    u8 h;
    if ((AIM(y) & 0x7F) <= 1) h = H8(rec(W(y, 6))) + 0x10;
    else h = (u8)math_divide((u8)(H8(x) - 0x47) * 0xA0, 0x52) + 0x30;   /* far wall from $47, 82 wide -> front edge from $30, 160 wide */
    foe_aim_at_point((obj *)x, h, AIM(y) & 1 ? 0xC0 : 0xE0);            /* also turns x */
    const u8 *s = AIM(y) & 1 ? eshot_large_pic : cshot_small_pic;
    if (AIM(y) & 0x80) { y->sub = 0; s = cshot_slow_script; }           /* barrel; sub counts the hits */
    script_set(y, s);
}

/* type 1: jumps through; shoots when it lands */
static void cfoe_jump_speed(obj *x)   /* @B2A8 */ { x->vv = -0x0200; }
static void cfoe1_start(obj *x)   /* @B28F */ { x->vh = PLUS(x) ? 0x0100 : -0x0100; cfoe_jump_speed(x); script_set(x, cfoe1_jump_script); x->step++; }
static bool landed(const obj *x) { return (u8)(V8(x) - 0x86 + 4) <= 9; }                 /* floor, v = $82-$8B */
static void jump_again(obj *x) { cfoe_jump_speed(x); script_set(x, cfoe1_jump_script); }    /* @B2EA */
static void cfoe1_jump(obj *x)   /* @B2AE */
{
    obj_animate(x);
    if (!foe_fall(x) || !landed(x)) return;
    script_set(x, cfoe_stand_script); V8(x) = 0x84; x->f5 = 4;
    obj *y = cfoe_in_front(x) ? cshot_new_if_clear(x) : NULL;
    if (!y) { jump_again(x); return; }
    AIM(y) = 0; cshot_aim(x, y); x->step++; cfoe_fire_start(x, y, 0x18, 0x81);
}
static void cfoe1_stand(obj *x)   /* @B2E4 */ { if (--x->f5 == 0) { x->step--; jump_again(x); } }
static void cfoe1_jumper(obj *x)   /* @B27F */          /* its state -2 is foe_dying, not cfoe_dying */
{
    switch (x->step) {                                  /* table @B289 */
    case DYING: foe_dying(x); break;   case KILLED: cfoe_die_start(x); break;
    case 0: cfoe1_start(x); break;     case 1: cfoe1_jump(x); break;     case 2: cfoe1_stand(x); break;
    }
}

/* type 2: one spawn becomes five men who run in as a row, stop, shoot, change places, shoot and leave */
#define PLACE1(o) F(o, 0x12)
#define PLACE2(o) F(o, 0x13)
extern obj spawn_points[], spawn_points_right[];        /* records of $18 bytes: use NEXT */
static void cfoe2_make_five(obj *x)   /* @B30F */
{
    static const u8 cfoe2_places_from_left[5][3] = { { 0x48, 0x76, 0x8C }, { 0x45, 0x73, 0x7E }, { 0x42, 0x70, 0x70 }, { 0x3F, 0x6D, 0x62 }, { 0x3C, 0x6A, 0x54 } };       /* @B369: start, first, second place */
    static const u8 cfoe2_places_from_right[5][3] = { { 0x98, 0x6A, 0x54 }, { 0x9B, 0x6D, 0x66 }, { 0x9E, 0x70, 0x70 }, { 0xA1, 0x73, 0x7E }, { 0xA4, 0x76, 0x8C } };      /* @B378 */
    spawn_points[0].f5 = NEXT(spawn_points, 0x18)->f5 = 0x80;           /* the two doors stay quiet for 256 frames */
    const u8 (*p)[3] = PLUS(x) ? cfoe2_places_from_left : cfoe2_places_from_right;
    s16 vh = PLUS(x) ? 0x0120 : -0x0120;
    x->status = 0;                                      /* the spawned record itself is given up */
    for (int i = 0; i < 5; i++) {                       /* records 3-7, whatever is in them */
        obj *m = foe(3 + i);
        m->status = 0xC1; m->type = 2; m->step = 1; m->sub = 0; m->vv = 0;
        foe_choose_target(m);
        m->vh = vh; H8(m) = p[i][0]; V8(m) = 0x84; PLACE1(m) = p[i][1]; PLACE2(m) = p[i][2];
        script_set(m, cfoe2_run_script);                /* hit points and direction are not set here */
    }
}
static void cfoe2_start(obj *x)   /* @B309 */ { cfoe2_make_five(x); }
static bool reached(obj *x, u8 place) { obj_move(x); obj_animate(x); if ((u8)(H8(x) - place + 2) > 5) return false; H8(x) = place; return true; }
static void cfoe2_shoot(obj *x) { obj *y = cshot_new_if_clear(x); if (y) { AIM(y) = 2; cfoe_fire_16(x, y); } }     /* the same lines in states 2 and 4 */
static void cfoe2_turn_to_place2(obj *x)   /* @B3B9 */
{
    if (H8(x) < PLACE2(x)) { x->vh = 0x0140; x->dir = 0x80; }
    else if (H8(x) > PLACE2(x)) { x->vh = -0x0140; x->dir = 4; }
    else { x->vh = -0x0140; x->dir = 0x80; }            /* @B3D5: the middle man; direction does not fit, without effect */
}
static void cfoe2_group(obj *x)   /* @B2F3 */
{
    if (cdead(x)) return;
    switch (x->step) {                                  /* table @B2FD */
    case 0: cfoe2_start(x); break;
    case 1: if (reached(x, PLACE1(x))) { x->f5 = 0x12; x->step++; } break;                         /* @B387 */
    case 2: if (--x->f5 == 0) { cfoe2_shoot(x); x->step++; cfoe2_turn_to_place2(x); } break;       /* @B3A4 */
    case 3: if (reached(x, PLACE2(x))) { x->f5 = 0x28; x->f6 = 0; x->step++; } break;              /* @B3DA */
    case 4: if (--x->f5 == 0) { cfoe2_shoot(x); x->step++; } break;                                /* @B3F8 */
    case 5: obj_animate(x); obj_move(x); break;         /* @B40B: out through a door */
    }
}

/* types 3 and 6: walk and shoot straight ahead every 12 frames */
static void cfoe3_walk(obj *x)   /* @B423 */
{
    int r = cfoe_walk_and_time(x);
    if (r == WAIT) return;
    obj *y = r == MAY_SHOOT ? cshot_new_if_clear(x) : NULL;
    if (!y) { x->f5 = 12; return; }                     /* @B460 */
    if (maze_view == 0x0B && (u8)(p1_lives + p2_lives) >= 2) { cshot_make_lob(x, y); return; }     /* last leg before the boss: lobbed, f5 stays 0 */
    AIM(y) = 2; cshot_aim(x, y); cfoe_fire_start(x, y, 12, 0x81);       /* @B452 */
}
static void cshot_make_lob(const obj *x, obj *y)   /* @B441 */ { y->type = 1; H8(y) = H8(x) + 8; V8(y) = V8(x) + 0x10; }
static void cfoe3_thrower(obj *x)   /* @B412 */ { if (cdead(x)) return; if (x->step == 0) cfoe_start_walk(x); else cfoe3_walk(x); }

/* types 4 and 7: run and roll barrels */
static void cfoe4_run(obj *x)   /* @B4B3 */
{
    int r = cfoe_walk_and_time(x);
    if (r == WAIT) return;
    if (r == AT_SIDE) { x->f5 = 10; return; }           /* @B4E2 */
    obj *y = cshot_new_shootable(x);
    if (!y) return;                                     /* f5 stays 0 */
    AIM(y) = 0x82; cshot_aim(x, y); x->f5 = 10; y->status = 0x81;
    y->vh = aim_speed_y >> 2; y->vv = aim_speed_x >> 2;
}
static void cfoe4_runner(obj *x)   /* @B49F */          /* state -2 is foe_dying */
{ if (x->step == DYING) foe_dying(x); else if (x->step == KILLED) cfoe_die_start(x); else if (x->step == 0) cfoe_start_speed(x, -0x0200); else cfoe4_run(x); }
static obj *cshot_new_shootable(const obj *x)   /* @B4E7 */ { return cfoe_way_clear(x) ? eshot_make(x, eshot(8), 4) : NULL; }

/* type 5: orange soldier, jumps without shooting, once per room with a core */
static void cfoe5_jump(obj *x)   /* @B517 */
{
    obj_animate(x);
    if (!foe_fall(x) || !landed(x)) return;
    script_set(x, cfoe_stand_script); V8(x) = 0x84; x->f5 = 0x10; x->step++;
}
static void cfoe5_special(obj *x)   /* @B4F5 */
{
    if (!cdead(x)) switch (x->step) { case 0: cfoe1_start(x); break; case 1: cfoe5_jump(x); break; case 2: cfoe1_stand(x); break; }        /* table @B511 */
    x->attr = (x->attr & 0x0F) | (x->step < 0 ? 0 : 0x10);              /* palette 1 while alive */
}

void cshots_blow_up(void)   /* @B539 */                 /* boss of the base destroyed: all barrels explode */
{
    for (int i = 8; i < 12; i++) {
        obj *u = eshot(i);
        if (u->status & 0x80) { u->step = -2; u->sub = 0; u->f5 = 0x20; sound_request(0x15); }
    }
}
static obj *cshot_new_if_clear(const obj *x)   /* @B55E */ { return cfoe_way_clear(x) ? eshot_fire(x) : NULL; }
static bool cfoe_way_clear(const obj *x)   /* @B565 */  /* false: an armour plate (enemy type $1E) stands within 13 pixels in front of him */
{
    for (int i = 0; i < 6; i++) {                       /* @B56B: every second enemy record */
        const obj *u = enemy(2 * i);
        if (u->status && u->type == 0x1E && (u8)(H8(x) + 0x10 - F(u, 9) + 0x0D) <= 0x1B) return false;
    }
    return true;
}

/* ================= stage 5: foes from the sides ================= */
static void foe20_start(obj *x)   /* @B59E */
{
    x->vh = PLUS(x) ? 0x0140 : -0x0140; x->vv = 0; F(x, 0x32) = 0;
    script_set(x, foe20_run_script); STATUS2(x) = STATUS3(x) = 0; x->step++; x->sub = 0;
}
/* type $20: light soldier who jumps down at his target; type $21: red one who kneels and fires three shots across it */
void foe20_diver(obj *x)   /* @B590 */
{
    if (dead(x)) return;
    if (x->step == 0) { foe20_start(x); return; }
    obj_animate(x);
    if (x->sub) { obj_fall(x, 0x20); return; }          /* @B602: until the border test frees him */
    obj_move(x);                                        /* @B5CF */
    if ((u8)(H8(x) - H8(TARGET(x)) + 0x10) > 0x21) return;
    x->vh = PLUS(x) ? 0x0080 : -0x0080; x->vv = -0x0200; script_set(x, foe20_jump_script);
    STATUS2(x) = STATUS3(x) = 0x80; x->sub++;
}
#define POINT_H(o) ((o)->f7)                            /* where the next shot goes */
static void foe21_run(obj *x)   /* @B636 */
{
    obj_animate(x); obj_move(x);
    u8 range = V8(x) < 0x60 ? 0x38 : 0x20;
    if ((u8)(H8(TARGET(x)) - H8(x) + range) > 2 * range + 1) return;
    POINT_H(x) = H8(TARGET(x)) + (PLUS(x) ? -0x20 : 0x20) + 0x10;       /* starts behind the player */
    x->f5 = 8; x->sub++;
}
static void foe21_fire(obj *x)   /* @B66A */
{
    if (--x->f5) return;
    obj *y = eshot_fire(x);
    if (y) {
        H8(y) = H8(x) + 0x10; V8(y) = V8(x) + 0x0F;
        aim_velocity(H8(y), V8(y), POINT_H(x), 0xD8);
        eshot_take_aim_speed(y);
        y->vh = (y->vh >> 1) + (y->vh >> 2); y->vv = (y->vv >> 1) + (y->vv >> 2);      /* * 3/4 */
    }
    script_set(x, foe21_fire_script); x->f5 = 0x16; x->sub++;           /* @B6A7 */
}
static void foe21_after_shot(obj *x)   /* @B6B4 */
{
    obj_animate(x);
    if (--x->f5) return;
    if (--x->f6 == 0) { script_set(x, foe21_run_script); x->sub++; return; }
    POINT_H(x) += PLUS(x) ? 0x20 : -0x20; x->f5 = 0x14; x->sub--;
}
void foe21_three_shots(obj *x)   /* @B60B */
{
    if (dead(x)) return;
    if (x->step == 0) { x->f6 = 3; foe20_start(x); script_set(x, foe21_run_script); return; }      /* @B619 */
    switch (x->sub) { case 0: foe21_run(x); break; case 1: foe21_fire(x); break; case 2: foe21_after_shot(x); break; case 3: obj_animate(x); obj_move(x); break; }        /* table @B62E */
}

/* ================= aimed shots ================= */
void eshotB_aimed_big(obj *x)   /* @B6E0 */             /* shot type $B, fired by the giant: rank for this call = max(rank when he came, 10) + gain since then */
{
    u8 keep = rank, base = boss_level < 10 ? 10 : boss_level;
    rank = rank - boss_level + base; eshot_aimed(x); rank = keep;
}
void eshot_aimed(obj *x)   /* @B6FD */
{
    if (x->step) { obj_animate(x); obj_move(x); return; }               /* @B739 */
    script_set(x, eshot_aimed_script); x->step++;
    aim_velocity(H8(x) + 8, V8(x), F(x, -2), F(x, -1));                 /* the creator left the target point in the speed word */
    eshot_take_aim_speed(x);
    bool penalty = x->type & 0x80;                      /* type -1: * 2, else * 1.5 */
    x->vh += penalty ? x->vh : x->vh >> 1; x->vv += penalty ? x->vv : x->vv >> 1;
}
void penalty_shots(void)   /* @B73F */                  /* who stays too long in a stage: 4 aimed shots from the borders every 128 frames */
{
    if (stage_type == 5 || stage_time < 0x39 || frame_count & 0x7F) return;
    penalty_shot_pair(eshot(0), 0xE8, 0x40); penalty_shot_pair(eshot(2), 0x08, 0x50);
}
static void penalty_shot_pair(obj *x, u8 h, u8 v)   /* @B75F */
{
    for (int i = 0; i < 2; i++, x = NEXT(x, 0x18)) {
        if (x->status) continue;                        /* v is not advanced then */
        x->status = 0xC0; x->type = 0xFF; x->step = 0; x->flags = 0x40; x->kind = 4; x->attr = 2;
        H8(x) = h; V8(x) = v; v += 0x80;
        const obj *p = player1.status ? &player1 : &player2;
        F(x, -2) = H8(p) + 0x10; F(x, -1) = V8(p) + 0x0C;
    }
}

/* ================= spawn lists (stages 0, 6: horizontal; stage 3: vertical) =================
 * Entry: position b3-7 + b0 other side / v (or h) / type << 2 + least difficulty / 2. One page per 256 pixels, a 0 byte ends a page. */
extern const u8 *spawn_list_ptr; extern u8 spawn_list_page; extern u16 spawn_entry_pos;
static void list_run(obj *x, u8 n, u16 now, void (*make)(obj *x, const u8 *e, u16 late))     /* the loop is there twice: @B7C5 and @BCC2 */
{
    const u8 *u = spawn_list_ptr;
    spawn_entry_pos = spawn_list_page << 8 | (u[0] & 0xF8);
    if (spawn_entry_pos > now) return;
    for (bool lost = false; ; ) {
        if (!lost && u[0] && (u[2] & 3) * 2 <= difficulty) {
            if (x->status) { x = NEXT(x, 0x48); lost = --n == 0; continue; }           /* the same entry with the next record */
            make(x, u, now - spawn_entry_pos);
        }
        u += 3;
        if (u[0] == 0) { spawn_list_page++; spawn_list_ptr = u + 1; return; }
        spawn_list_ptr = u;
        if (u[0] != u[-3]) return;
        x = NEXT(x, 0x48); lost = --n == 0;             /* one more foe at the same position */
    }
}
static void make_common(obj *x, const u8 *e) { HITS(x) = 1; foe_set_status(x, 1); x->step = x->sub = 0; x->dir = e[0] & 1 ? 4 : 0x80; x->type = e[2] >> 2; }
static void make_h(obj *x, const u8 *e, u16 late)
{ foe_choose_target(x); make_common(x, e); V8(x) = e[1] & 0xF8; H8(x) = late - 0x0B - (e[0] & 1 ? 8 : 0); }
static void make_v(obj *x, const u8 *e, u16 late)
{
    foe_choose_target(x);
    u8 v = late - 0x18;                                 /* above the picture */
    x->flags = F(x, 0x1B) = F(x, 0x33) = v > 0xD0;      /* bit 8 of v */
    make_common(x, e); H8(x) = e[1] & 0xF8; V8(x) = e[0] & 1 ? v - 8 : v;               /* no entry of the list has b0 set */
}
static void spawn_from_list_h(obj *x, u8 n)   /* @B7AA */ { list_run(x, n, scroll_y_dist + 0x0F, make_h); }
static void spawn_from_list_v(void)   /* @BCA5 */ { list_run(foe(0), 5, scroll_x_dist, make_v); }

void foe_choose_target(obj *x)   /* @B82D */            /* two players: in turn */
{
    const obj *p = &player1;
    if (players_active == 2) p = &player2;
    else if (players_active != 1) { target_toggle ^= 1; if (target_toggle) p = &player2; }
    W(x, 9) = rec_addr(p);
}
/* spawn_list_table @B84E: stage type, then variant. spawn_list_h0 @B864 stage 0: types 0, 3, 4 (difficulty 4, 6), $A, $E. spawn_list_h1 @B8BB stage 6: 0, 1, 2, 3, 7, 8, $B, $C, $14, $15.
 * spawn_list_v @BDB6 stage 3: 3, $11. */

/* ================= spawn points: 12 records of $18 bytes; f5 = timer, kind = kind of the point ================= */
static obj *spawn_foe(const obj *p, u8 records, u8 type)   /* @BA7D */
{
    for (int i = 0; i < records; i++) {
        obj *u = foe(i);
        if (u->status) continue;
        u->type = type; foe_choose_target(u); H8(u) = H8(p); V8(u) = V8(p);
        u->status = 0xC1; u->step = u->sub = 0; HITS(u) = 1; u->dir = PLUS(p) ? 0x80 : 4;
        return u;
    }
    return NULL;
}
static obj *spawn_foe_of_8(const obj *p, u8 type)   /* @BA7B */ { return spawn_foe(p, 8, type); }

/* stage 5: types $20 and $21 from four points on each side until the boss is dead */
static u8 spawn_type0_pick(const obj *p)   /* @BA2D */ { return p->kind == 0 ? 0x21 : 0x20; }
static void spawn_type0_point(obj *p)   /* @B9EF */
{
    static const u8 spawn_type0_intervals[3][8] = {     /* @BA0F: by kind and rank / 2, units of 2 frames */
        { 0xA0, 0x90, 0x88, 0x80, 0x78, 0x70, 0x68, 0x60 }, { 0xF0, 0xE0, 0xD0, 0xC0, 0xB0, 0xA0, 0x98, 0x80 }, { 0xD0, 0xC8, 0xC0, 0xB8, 0xB0, 0xA8, 0xA0, 0x98 } };
    if (!(frame_count & 1) || --p->f5) return;
    p->f5 = spawn_type0_intervals[p->kind][rank >> 1];
    spawn_foe(p, 10, spawn_type0_pick(p));
}
static void spawn_type0_side(obj *p)   /* @B9E1 */ { for (int i = 0; i < 4; i++) spawn_type0_point(NEXT(p, i * 0x18)); }
static void spawn_type0(void)   /* @B9CB */
{ if (stage_variant == 0 || boss_dead || spawning_off) return; spawn_type0_side(spawn_points); spawn_type0_side(spawn_points_right); }     /* variant 0 = stage 2: nobody */

/* corridors: two doors, one foe every 160 frames each while the wall is closed */
extern u8 corridor_type5_done, spawn_type_count;
static u8 spawn_corridor_pick(void)   /* @BA64 */       /* types 0-7 in turn; the orange one only once per room (cleared @C972) */
{
    u8 b = ++F(spawn_points, 0) & 7;
    if (b != 5) return b;
    if (corridor_type5_done) return 6;
    corridor_type5_done++; return 5;
}
static void spawn_corridor_door(obj *p)   /* @BA51 */ { if (!(frame_count & 1) || --p->f5) return; p->f5 = 0x50; spawn_foe_of_8(p, spawn_corridor_pick()); }
static void spawn_corridor(void)   /* @BA37 */
{ if (!fight_lock || spawning_off) return; spawn_corridor_door(spawn_points); spawn_corridor_door(NEXT(spawn_points, 0x18)); }

/* stages 0 and 6 */
static bool spawn_point_ready(obj *p)   /* @BAF6 */     /* timer run out and ground 8 pixels further inside */
{
    if (frame_count & 3 || --p->f5) return false;
    if (GROUND(map_type_at(H8(p) + (side ? -8 : 8), V8(p)))) return true;
    p->f5++; return false;                              /* again 4 frames later */
}
static void spawn_h_set_timer(obj *p)   /* @BB1C */
{
    static const u8 spawn_h_interval_left[8] = { 0x58, 0x50, 0x4C, 0x48, 0x43, 0x3C, 0x36, 0x30 };                /* @BB37: by rank / 2, units of 4 frames */
    static const u8 spawn_h_interval_right[8] = { 0xA8, 0xA0, 0x98, 0x90, 0x88, 0x80, 0x68, 0x60 };               /* @BB3F */
    p->f5 = !side ? spawn_h_interval_left[rank >> 1] : fight_lock ? 0x60 : spawn_h_interval_right[rank >> 1];
}
static u8 spawn_h_pick(void)   /* @BB47 */
{ if (side || stage_variant == 0) return 0; u8 b = ++spawn_type_count & 3; return b == 3 ? 0 : b; }       /* 1, 2, 0, 0 in stage 6 */

static obj *foe_new(const obj *x, u8 type)   /* @BB5E */
{
    int n = stage_type != 1 ? 10 : rank == 15 ? 4 : 3;  /* stage 3: 3 or 4 at a time */
    for (int i = 0; i < n; i++) {
        obj *u = foe(i);
        if (u->status) continue;
        u->type = type; foe_choose_target(u);
        H8(u) = H8(x) - 8; V8(u) = V8(x) - 0x20; u->dir = 0;
        if (!side) { u->dir = 0x80; if ((u8)(0x80 - V8(TARGET(u)) + 0x10) >= 0x21) u->type = 0; }      /* BUG @BB9A: meant V8(u), "shooters only at the height of their target", but B is overwritten with $80 */
        HITS(u) = 1; foe_set_status(u, 1); u->step = u->sub = 0;        /* foe_set_status_u @BBC3 */
        return u;
    }
    return NULL;
}
static void spawn_h_side(obj *p)   /* @BAE0 */
{ for (int i = 0; i < 4; i++, p = NEXT(p, 0x18)) if (spawn_point_ready(p)) { spawn_h_set_timer(p); foe_new(p, spawn_h_pick()); } }
static void spawn_h_left(void)   /* @BADB */ { side = 0; spawn_h_side(spawn_points); }
static void spawn_h_right(void)   /* @BBCB */
{
    if (stage_variant == 0) { if (stage_time < 0x2D && difficulty <= 4) return; }       /* stage 0: at difficulty 6 or after 3 minutes */
    else if ((u8)(stage6_section - 1) <= 1 || boss_obj->status) return;                 /* stage 6: not in the sections 1 and 2 */
    side = 1; spawn_h_side(spawn_points_right);
}
static void spawn_h_points(void)   /* @BACC */ { if (spawning_off || boss_obj->status) return; spawn_h_left(); spawn_h_right(); }

extern u8 big_obj_index;
static void big_obj_trigger(void)   /* @BBF3 */         /* stage 6: the giant at three positions */
{
    static const struct { u16 pos; u8 kind, unused; } big_obj_list[3] = { { 0x01A0, 1, 0 }, { 0x0800, 0, 0 }, { 0x0CA0, 2, 0 } };       /* @BC2B: 1 = flying machine that drops bombs, 0 and 2 = giant */
    if (stage_variant == 0 || boss_obj->status) return;
    int i = big_obj_index;
    if ((u16)(scroll_y_dist - big_obj_list[i].pos + 3) > 7) return;
    if (++big_obj_index >= 3) big_obj_index = 0;
    boss_variant = big_obj_list[i].kind; boss_obj->status = 1;
}
static void spawn_horizontal(void)   /* @BAB9 */ { if (auto_scroll) return; spawn_from_list_h(foe(0), 10); spawn_h_points(); big_obj_trigger(); }

/* stage 3: points are found in the map while the picture scrolls */
extern u8 spawn_row_new;
static void spawn_v_add_point(obj *p, u8 h, u8 v)   /* @BC72 */
{ for (int i = 0; i < 4; i++, p = NEXT(p, 0x18)) if (!p->status) { H8(p) = h; V8(p) = v; p->status = 1; return; } }
static void spawn_v_find_points(void)   /* @BC40 */
{
    if (!spawn_row_new) return;
    spawn_row_new = 0;
    if (map_type_at(0x13, 0x32) == 1) spawn_v_add_point(spawn_points, 0x0A, 0x32);
    if (map_type_at(0xEA, 0x32) == 1) spawn_v_add_point(spawn_points_right, 0xF4, 0x12);           /* @BC6F: BUG, $32 needed; almost nobody comes from this side */
}
static void spawn_v_move_points(void)   /* @BC87 */
{
    for (int i = 0; i < 12; i++) { obj *p = NEXT(spawn_points, i * 0x18); if (!p->status) continue; obj_follow_scroll(p); if (V8(p) >= 0xE6) p->status = 0; }
}
static void spawn_v_set_timer(obj *p)   /* @BD6D */
{
    static const u8 spawn_v_intervals[8] = { 0x60, 0x58, 0x50, 0x48, 0x40, 0x38, 0x30, 0x28 };     /* @BD96 */
    if (fight_lock) {
        if (!(H8(p) & 0x80)) { if (p1_shot1_pos_h & 1) { p->f5 = 0x10; return; } }
        else if ((frame_count & 3) == 0) { p->f5 = 0x18; return; }      /* always true: spawn_point_ready runs only in such frames */
    }
    p->f5 = spawn_v_intervals[rank >> 1];               /* @BD71 */
}
static void spawn_v_side(obj *p)   /* @BD48 */
{
    for (int i = 0; i < 5; i++, p = NEXT(p, 0x18)) {
        if (!p->status || !spawn_point_ready(p)) continue;
        spawn_v_set_timer(p);
        obj *u = foe_new(p, H8(&player1));              /* @BD5B: a position as type; replaced at once */
        if (u) u->type = 0;
    }
}
static void spawn_v_left(void)   /* @BD43 */ { side = 0; spawn_v_side(spawn_points); }
static void spawn_v_right(void)   /* @BDA2 */ { side = 1; spawn_v_side(spawn_points_right); }
static void spawn_v_points(void)   /* @BD39 */ { if (spawning_off) return; spawn_v_left(); spawn_v_right(); }
static void spawn_vertical(void)   /* @BC37 */ { spawn_v_find_points(); spawn_v_move_points(); spawn_from_list_v(); spawn_v_points(); }
static void spawn_none(void)   /* @BA36 */ {}

void spawn_update(void)   /* @B9B7 */
{
    static void (*const spawn_update_table[6])(void) = { spawn_type0, spawn_vertical, spawn_none, spawn_horizontal, spawn_none, spawn_corridor };       /* @B9BF: by stage_type */
    spawn_update_table[stage_type]();
}

/* ================= script helpers ================= */
/* t: table by sub (player number), then +5 bits 1-2 (weapon), then a script. player_set_body: callers 9176, 98E6 (jumps). */
static u16 word(u16 a) { const u8 *p = bank_a(a); return p[0] << 8 | p[1]; }
static u16 pick(const obj *x, u16 t) { return word(word(t + 2 * x->sub) + (x->f5 & 6)); }
extern u16 table_addr(const u16 *t);
void player_set_body(obj *x, const u16 *t)   /* @BDDD one table more: by player number, then state, then weapon */
{
    F(x, 0x38) = 0;                                     /* no fourth part */
    script_set(x, bank_a(word(word(word(table_addr(t) + 2 * x->sub) + (s8)(x->type << 1)) + (x->f5 & 6))));
}
void script_set_upper_dir(obj *x, const u16 *t)   /* @BDF8 */ { comp_start_lower_by_dir(x, (const u16 *)bank_a(pick(x, table_addr(t)))); }
void script_set_upper(obj *x, const u16 *t)   /* @BE0B */ { comp_start_lower(x, bank_a(pick(x, table_addr(t)))); }
void script_set_body(obj *x, const u16 *t)   /* @BE1E */ { F(x, 0x38) = 0; script_set(x, bank_a(pick(x, table_addr(t)))); }
void script_set(obj *x, const u8 *script)   /* @BE31 */ { comp_start(x, script); }
void obj_animate(obj *x)   /* @BE39 */ { comp_animate(x); }
void script_set_by_dir(obj *x, const u16 *t)   /* @BE41 */ { shot_set_picture(x, t); }
void sprites_build(void)   /* @BE49 */ { sprite_list_build(); }
