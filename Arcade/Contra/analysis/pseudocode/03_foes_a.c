/* Contra, main CPU $9FB1-$AED8: player animation choice, enemy shots (stage types 0-4), foot enemies ("foes"). Part b: 03_foes_b.c ($AED9-$BE4F).
 * A foe is a record of $48 bytes = 3 sprite parts. h (monitor horizontal) grows to the LEFT, v grows down; the comments in src/ call them x and y and say "right" for larger h. dir b7 = faces and moves towards larger h.
 * Bank selects are left out: scripts live in bank A, aim_velocity / math_divide in bank 0, the types $16, $17 and the shots 7, 9, $A of the big enemies in bank 6 / elsewhere. */
#include "contra.h"

/* ---- views of the record ---- */
#define H8(o)      F(o, -0x0C)                          /* whole pixels of h, v: the 6809 code mostly works on these bytes */
#define V8(o)      F(o, -0x0A)
#define PLUS(o)    ((o)->dir & 0x80)                    /* faces / moves towards larger h */
#define NEXT(o, n) ((obj *)((u8 *)(o) + (n)))           /* record n bytes further on */
#define STATUS2(o) F(o, 0x08)                           /* status of sprite parts 2 and 3 */
#define STATUS3(o) F(o, 0x20)
#define FLAGS2(o)  F(o, 0x1B)
#define FLAGS3(o)  F(o, 0x33)
#define ATTR2(o)   F(o, 0x11)
#define ATTR3(o)   F(o, 0x29)
#define TARGET(o)  rec(W(o, 9))                         /* foe: record of the player it goes for */
#define TARGET6(o) rec(W(o, 6))                         /* shot: the same, copied from the shooter */
#define HITS(o)    F(o, 0x2E)
#define OLD_V1(o)  F(o, 0x0B)                           /* v of parts 1-3 in the last frame */
#define OLD_V2(o)  F(o, 0x1E)
#define OLD_V3(o)  F(o, 0x36)
#define GROUND(c)  ((c) == 1 || (c) == 6)               /* map codes one can stand on; 2 = water */
#define PSHOT_H(o) F(o, 5)                              /* hit point and kind of a player shot */
#define PSHOT_V(o) F(o, 6)
#define PSHOT_K(o) F(o, 7)
enum { DYING = -2, KILLED = -1 };

/* ---- from other ranges ---- */
extern obj *rec(u16 middle);
extern u8 cur_input, difficulty, auto_scroll, target_side_x, target_side_y, aim_angle; extern s16 aim_speed_y /* h part */, aim_speed_x /* v part */;
extern u8 map_type_at(u8 h, u8 v);                      /* C5AA: map code under a point */
extern void comp_place(obj *x), comp_start(obj *x, const u8 *script), boss_update(void), disc_update(obj *x), triple_begin(obj *x), lander_update(obj *x), diver_update(obj *x), eshot7_main(obj *x);
extern void aim_velocity(u8 h, u8 v, u8 target_h, u8 target_v);     /* b0: angle to aim_angle, speed 1 vector to aim_speed_y / aim_speed_x */
extern u16 math_divide(u16 dividend, u16 divisor);
extern void player_move(obj *x), player_floor_object(obj *x);
/* part b */
extern void script_set(obj *x, const u8 *script), obj_animate(obj *x), script_set_body(obj *x, const u16 *t), script_set_upper(obj *x, const u16 *t), script_set_upper_dir(obj *x, const u16 *t);
extern void spawn_update(void), penalty_shots(void), cfoes_update(void), cshots_update(void), eshot_aimed(obj *x), eshotB_aimed_big(obj *x), eshot_take_aim_speed(obj *y);
extern void foe10_edge_stopper(obj *x), foe12_passenger(obj *x), foe13_passenger(obj *x), foe14_carrier(obj *x), foe15_carrier(obj *x), foe20_diver(obj *x), foe21_three_shots(obj *x);
/* animation scripts, bank A */
extern const u16 pl_anim_body_water[], pl_anim_legs_water_by_dir[], pl_anim_legs_by_dir[], pl_anim_body_up[], pl_anim_legs_up[], pl_anim_body_idle[], pl_anim_legs_idle[], pl_anim_body_lying[], corridor_stand_fire[], corridor_lying_fire[];
extern const u8 eshot_script[], eshot_stage3_pic[], eshot1_script[], eshot_explosion_script[], eshot3_burst_script[], eshot3_piece_pic[], eshot4_explosion_script[], eshot5_script[], eshot8_script[], eshot_large_pic[];
extern const u8 foe_run_script[], foe_run_gunner_script[], foe_jump_script[], foe_sink_script[], foe1_wait_pic[], foe1_fire_pic[], foe_stand_pic[], foe3_fire_script_0[], *const foe3_fire_by_dir[8];
extern const u8 foe4_before_jump_script[], foe4_landing_pic[], foe4_strike_script[], foe4_die_script[], foe7_closed_script[], foe7_opening_script[], foe7_shot_script[], foe7_fired_script[], foe7_closing_script[];
extern const u8 foeB_stand_pic[], foeB_shot_script[], foeB_throw_script[], foe14_die_script[], foe_die_script[], foe_explosion_script[], foeC_wait_pic[], foeC_fire_script[];
extern const u8 foeA_open_script[], foeE_open_script[], foeA_fire_level_script[], foeA_fire_other_script[], foeE_fire_script[], foeA_open_pic[], foeE_open_pic[], foeA_close_script[], foeE_close_script[];

void foe_free(obj *x); void foe_set_status(obj *x, u8 s); bool obj_move(obj *x); bool obj_fall(obj *x, u8 gravity); bool foe_fall(obj *x); void obj_follow_scroll(obj *x);
void foe_die_start(obj *x); void foe_dying(obj *x); void foe0_runner(obj *x); void foe3_aimer(obj *x); void foeB_start(obj *x); void foeB_throw(obj *x);
void foe_start_run(obj *x); static void foe_run(obj *x), foe_sink(obj *x), foe_init_y_bit8(obj *x), foe_face_target(obj *x), foe8_init(obj *x), foeC_hit_test(obj *x), foe4_hit_player(obj *x, obj *u), foeA_restart(obj *x), foeA_fired(obj *x, const u8 *script);
u8 foe_on_ground(const obj *x); static u8 foe_target_side_x(const obj *x); static void eshot_land(obj *x), eshot_set_muzzle(obj *y, const obj *x), eshots_update(void), foe_run_all(void), foe_after_move(obj *x), foe_border_x(obj *x);
static void eshot4_fly(obj *x), eshot_scale_speed(obj *y), eshot_remove_at_border(obj *x), eshot_type_run(obj *x);

/* ================= player animation (called at the end of the player routine, by player state) ================= */
static void pl_anim_type0(obj *x)   /* @A001 */         /* corridor stages, no key or up only: seen from behind */
{ script_set_body(x, corridor_stand_fire); player_floor_object(x); }

static void pl_anim_idle(obj *x)   /* @9FEE */
{
    if (stage_type == 0) { pl_anim_type0(x); return; }
    script_set_body(x, pl_anim_body_idle); script_set_upper(x, pl_anim_legs_idle); player_floor_object(x);
}

static void pl_anim_up(obj *x)   /* @9FDB */
{
    if (stage_type == 0) { pl_anim_type0(x); return; }
    script_set_body(x, pl_anim_body_up); script_set_upper(x, pl_anim_legs_up); player_floor_object(x);
}

static void pl_anim_ground(obj *x)   /* @9FC8 */        /* state 0; cur_input: b0 left, b1 right, b2 up, b3 down */
{
    if ((cur_input & 0x0F) == 0) pl_anim_idle(x);
    else if ((cur_input & 0x0B) == 0) pl_anim_up(x);                    /* up alone */
    else { script_set_upper_dir(x, pl_anim_legs_by_dir); player_move(x); }
}

static void pl_anim_state2(obj *x)   /* @A00A */        /* lying */
{
    F(x, 0x1E) = 3; F(x, -2) = 0;                                       /* only the high byte of the h speed is cleared */
    script_set_body(x, stage_type == 0 && F(x, 0x1A) == 6 ? corridor_lying_fire : pl_anim_body_lying);
    player_floor_object(x);
}

static void pl_anim_state3(obj *x)   /* @9FB9 */        /* in the water */
{ script_set_body(x, pl_anim_body_water); script_set_upper_dir(x, pl_anim_legs_water_by_dir); player_move(x); }

static void (*const pl_anim_state_table[4])(obj *) = { pl_anim_ground, player_move, pl_anim_state2, pl_anim_state3 };   /* @9FB1 */

/* ================= once per frame ================= */
static void foes_update_type5(void)   /* @A04A */ { cfoes_update(); cshots_update(); }       /* the corridors of stages 1 and 4 */
static void foes_update_normal(void)   /* @A050 */
{
    penalty_shots();                                    /* also called at the start of foe_run_all: the second call finds the four records in use */
    foe_run_all(); eshots_update();
}
void foes_update(void)   /* @A02E */
{ spawn_update(); if (stage_type == 5) foes_update_type5(); else foes_update_normal(); }     /* table @A03E */

/* ================= making a shot ================= */
/* Straight horizontal shot in one of n records from y on; also entered at $A073 by cshot_new_shootable (part b) with the last 4 records. */
obj *eshot_make(const obj *x, obj *y, u8 n)
{
    for (; n; n--, y = NEXT(y, 0x18)) {                 /* @A073 */
        if (y->status) continue;
        y->status = 0xC1; y->flags = 0x86;
        W(y, 6) = W(x, 9);                              /* target of the shooter */
        eshot_set_muzzle(y, x);
        script_set(y, stage_type == 1 ? eshot_stage3_pic : eshot_script);
        y->vh = PLUS(x) ? 0x0240 : -0x0240;             /* 2.25 pixels per frame */
        y->type = 0; y->step = 0; y->vv = 0; y->f2 = 0;
        y->f5 = 12;                                     /* stays at the muzzle for 12 frames */
        eshot_scale_speed(y);
        return y;
    }
    return NULL;
}

obj *eshot_fire(const obj *x)   /* @A059 */             /* NULL (carry clear) = nothing fired */
{
    u8 a = H8(x) + 0x10;
    if (PLUS(x) ? a >= 0xC0 : a <= 0x30) return NULL;   /* no shot from the edge towards the outside */
    return eshot_make(x, eshot(0), 8);                  /* only 8 of the 12 records */
}

static void eshot_scale_speed(obj *y)   /* @A0C8 */     /* h speed * 3/4, 1, 5/4, 3/2 by rank 0-3, 4-7, 8-11, 12-15 */
{
    switch (rank / 4) {                                 /* table @A0D2 */
    case 0: y->vh = y->vh - (y->vh >> 2); break;        /* @A0DA */
    case 1: break;                                      /* @A0E9 */
    case 2: y->vh += y->vh >> 2; break;                 /* @A0EA */
    case 3: y->vh += y->vh >> 1; break;                 /* @A0F5 */
    }
}

static void eshot_set_muzzle(obj *y, const obj *x)   /* @A0FE */
{
    static const s8 muzzle_offset_table[8][2] = {       /* @A111: by 45 degree sector */
        { 0x20, -4 }, { 0x14, -16 }, { 0x10, -24 }, { 3, -17 }, { -8, -4 }, { 2, 16 }, { 16, 16 }, { 22, 16 } };
    const s8 *o = muzzle_offset_table[x->dir & 7];
    H8(y) = H8(x) + o[0]; V8(y) = V8(x) + o[1];
}

/* ================= the 12 enemy shots ================= */
static void eshots_update(void)   /* @A121 */
{
    for (int i = 0; i < 12; i++) {
        obj *x = eshot(i);
        if (!x->status) continue;
        eshot_type_run(x); obj_follow_scroll(x); eshot_remove_at_border(x);
    }
}

void obj_follow_scroll(obj *x)   /* @A140 */ { H8(x) -= scroll_dy; V8(x) -= scroll_dx; }

static void eshot_remove_at_border(obj *x)   /* @A179 */
{ if ((u8)(H8(x) + 4) < 8 || (u8)(V8(x) - 0xF8 + 4) < 8) x->status = 0; }     /* h $FC-$03 or v $F4-$FB */

static void eshot0_straight(obj *x)   /* @A169 */       /* 0: white tracer of the riflemen (seen everywhere); in stage 6 also the fireball of the shield gunner */
{
    if (x->step) { obj_move(x); return; }
    obj_animate(x);
    if (--x->f5 == 0) x->step++;
}

static void eshot_land(obj *x)   /* @A1D5 */            /* on ground: start the 32 frame explosion */
{
    u8 c = map_type_at(H8(x), V8(x) + 4);
    if (!GROUND(c)) return;
    x->f2 = c;
    script_set(x, eshot_explosion_script);
    H8(x) -= 12; V8(x) -= 12;                           /* 32 x 32 picture */
    x->f5 = 32; x->step++;
}
static void eshot_fall_and_land(obj *x, u8 gravity)   /* @A1D0 */ { if (obj_fall(x, gravity)) eshot_land(x); }

void eshot_explode(obj *x)   /* @A201 */
{
    obj_animate(x);
    if (--x->f5 == 0) x->status = 0;
    else if (x->f5 == 22) x->status = 0xC0;             /* can hit the player from here on */
}

static void eshot1_roller(obj *x)   /* @A18E */         /* 1: bomb of the flying boss of stage 6 (made with state 4 at b6:6E2C), and with state 2 two of the three things of a triple throw */
{
    switch (x->step) {                                  /* table @A196 */
    case 0: eshot_fall_and_land(x, 0x18); break;        /* @A1CE; no creator uses this state */
    case 1: eshot_explode(x); break;
    case 2: x->step = 3; script_set(x, eshot1_script); break;           /* @A1A0: from triple_begin */
    case 3:                                             /* @A1A8 */
        obj_animate(x); eshot_fall_and_land(x, 0x30);
        if (x->step == 4) x->step = 1;                  /* eshot_land counted on: explosion */
        break;
    case 4: x->step = 3; x->vh = 0; x->vv = 0x0040; script_set(x, eshot1_script); break;    /* @A1BA */
    }
}

static void eshot2_lob(obj *x)   /* @A216 */            /* 2: stick grenade of the types $B and $12 */
{
    if (x->step == 1) { eshot_explode(x); return; }     /* table @A21C */
    x->status = 0x80;                                   /* @A220: harmless while it flies */
    obj_animate(x);
    if (!obj_fall(x, 0x18)) return;                     /* rising */
    if ((u8)(V8(TARGET6(x)) + 0x20 - V8(x) + 0x10) <= 0x20) eshot_land(x);      /* only near the height of the feet of the target; else it falls through platforms */
}

static void eshot3_shell(obj *x)   /* @A23D */          /* 3: rocket of the types 7 and $11: bursts in the air into three pieces */
{
    static const s16 eshot3_piece_speeds[3] = { 0x00C0, -0x0040, -0x0180 };     /* @A2C4 */
    if (x->step == 0) {                                 /* @A247 */
        x->status = 0x80;
        if (!obj_fall(x, 0x18)) return;
        script_set(x, eshot3_burst_script);             /* top of the path */
        x->f5 = 0x3E; x->f2 = 0x3E; x->step++;
        sound_request(0x2D);
        return;
    }
    obj_animate(x);                                     /* @A266 */
    if (--x->f5 == 0) { x->status = 0; return; }
    if (x->f5 != 0x18) return;
    int left = 3;
    for (int i = 0; i < 8; i++) {                       /* first 8 records */
        obj *u = eshot(i);
        if (u->status && (u->type == 4 || u->type == 3)) continue;              /* pieces and shells stay, any other shot is overwritten */
        u->status = 0x81; u->type = 4; u->step = 0;
        H8(u) = H8(x) + 15; V8(u) = V8(x) + 15;
        u->vh = eshot3_piece_speeds[3 - left]; u->vv = -0x0200;
        script_set(u, eshot3_piece_pic);
        /* @A2B5: +6 (target) is NOT set, see eshot4_fly */
        if (--left == 0) break;
    }
}

static void eshot4_piece(obj *x)   /* @A2CA */          /* 4: piece of a burst rocket */
{ if (x->step == 0) eshot4_fly(x); else eshot_explode(x); }

static void eshot4_fly(obj *x)   /* @A2D4 */            /* also state 2 of type 5 */
{
    x->status = 0xC1;
    obj_animate(x);
    if (!obj_fall(x, 0x18)) return;
    if (x->type != 5 && (u8)(V8(TARGET6(x)) + 0x1C - V8(x) + 0x14) > 0x29) return;         /* @A2E8: BUG, +6 is what the last user of the record left */
    eshot_land(x);
    if (x->step != 1) return;                           /* type 5 comes here with step 2 -> 3 */
    script_set(x, eshot4_explosion_script); x->f5 = 0x2C;
}

static void eshot5_delayed(obj *x)   /* @A30A */        /* 5: cannon ball of the gate at the end of stage 0 */
{
    switch (x->step) {                                  /* table @A310 */
    case 0: x->step++; script_set(x, eshot5_script); break;             /* @A318 */
    case 1:                                             /* @A320 */
        obj_animate(x);
        if (--x->f5) break;
        x->vv = 0; x->vh = F(x, -2) ? 0x0180 : 0x0130;  /* two ranges, by the high byte of the old speed */
        x->step++;
        break;
    case 2:                                             /* @A33B */
        eshot4_fly(x);
        if (x->step == 3) script_set(x, eshot_explosion_script);
        break;
    case 3: eshot_explode(x); break;
    }
}

static void eshot8_dropped(obj *x)   /* @A34A */        /* 8: tumbling shell of type 8 (start of stage 6) */
{
    switch (x->step) {                                  /* table @A350 */
    case 0:                                             /* @A356 */
        x->status = 0x80; script_set(x, eshot8_script); x->vv = -0x0220; x->vh = -0x0080; x->step++; break;
    case 1:                                             /* @A36D */
        obj_animate(x);
        if (!obj_fall(x, x->vv < 0 ? 0x08 : 0x18)) break;
        x->status = 0xC1;                               /* dangerous when it falls */
        eshot_land(x);
        if (x->step == 2) { script_set(x, eshot_explosion_script); x->f5 = 0x2C; }
        break;
    case 2: eshot_explode(x); break;
    }
}
static void eshot9_far(obj *x)   /* @A395 */ { disc_update(x); }         /* 9: disc of the giant (bank 6) */
static void eshotA_far(obj *x)   /* @A39D */ { triple_begin(x); }        /* $A: one step, then type 1 or 9; every 4th throw of the giant of variant 2, seen with the hits held at 14 */
static void eshotB_far(obj *x)   /* @A3A5 */ { eshotB_aimed_big(x); }

static void eshot_type_run(obj *x)                      /* table @A151; the word in front of it serves type -1 */
{
    switch ((s8)x->type) {
    case -1: eshot_aimed(x); break;                     /* penalty shot */
    case 0: eshot0_straight(x); break;   case 1: eshot1_roller(x); break;   case 2: eshot2_lob(x); break;   case 3: eshot3_shell(x); break;
    case 4: eshot4_piece(x); break;      case 5: eshot5_delayed(x); break;
    case 6: /* @A15D points to the table car_states ($F786) instead of code; nobody makes type 6 */ break;
    case 7: eshot7_main(x); break;       /* flame of the pipes in stage 6 */
    case 8: eshot8_dropped(x); break;    case 9: eshot9_far(x); break;      case 10: eshotA_far(x); break;  case 11: eshotB_far(x); break;
    }
}

/* ================= the 10 foot enemies (stage types 0-4) ================= */
static void foe7_lobber(obj *x), foe8_dropper(obj *x), foeA_popup(obj *x), foeB_thrower(obj *x), foeC_shielded(obj *x), foe11_lobber_once(obj *x), foe1_low_shooter(obj *x), foe2_shooter(obj *x), foe4_leaper(obj *x);
static void foe5_none(obj *x)   /* @A936 */ {}
static void foe6_none(obj *x)   /* @AD89 */ {}
static void foe9_none(obj *x)   /* @AA81 */ {}
static void foe_none(obj *x)   /* @AD99 */ {}
static void foe16_far(obj *x)   /* @A4D8 */ { lander_update(x); }        /* sent out by the flying boss of stage 6 */
static void foe17_far(obj *x)   /* @A4E0 */ { diver_update(x); }
static void (*const foe_type_table[0x22])(obj *) = {    /* @A494 */
    foe0_runner, foe1_low_shooter, foe2_shooter, foe3_aimer, foe4_leaper, foe5_none, foe6_none, foe7_lobber, foe8_dropper, foe9_none, foeA_popup, foeB_thrower, foeC_shielded, foe_none, foeA_popup, foe_none,
    foe10_edge_stopper, foe11_lobber_once, foe12_passenger, foe13_passenger, foe14_carrier, foe15_carrier, foe16_far, foe17_far, foe_none, foe_none, foe_none, foe_none, foe_none, foe_none, foe_none, foe_none,
    foe20_diver, foe21_three_shots };

static void foe_run_all(void)   /* @A3A8 */
{
    penalty_shots();
    boss_update();                                      /* the large enemy at $1D50 */
    for (int i = 0; i < 10; i++) {
        obj *x = foe(i);
        if (!x->status) continue;
        OLD_V1(x) = V8(x); OLD_V2(x) = F(x, 0x0E); OLD_V3(x) = F(x, 0x26);
        foe_type_table[x->type](x);                     /* the handlers switch on x->step; -1 and -2 are the words in front of their tables */
        foe_after_move(x);
    }
}

static void foe_part_y_bit8(obj *p, u8 old, u8 limit)   /* @A46A */      /* bit 8 of v = b0 of the attribute */
{
    if (old < 8 && V8(p) & 0x80) p->flags |= 1;                         /* went over the top */
    else if (old >= limit && !(V8(p) & 0x80)) p->flags &= ~1;           /* came in from above */
}
static void foe_update_y_bit8(obj *x)   /* @A44E */
{
    foe_part_y_bit8(x, OLD_V1(x), 0xD0);
    foe_part_y_bit8(NEXT(x, 0x18), OLD_V2(x), 0xE0);
    foe_part_y_bit8(NEXT(x, 0x30), OLD_V3(x), 0xE0);
}

static void foe_border_x_y(obj *x)   /* @A3F8 */ { if (V8(x) > 0xE0) foe_free(x); else foe_border_x(x); }
static void foe_border_x(obj *x)   /* @A3FE */
{
    u8 h = H8(x);
    if (!x->status) return;
    if (!(x->status & 0x80)) {                          /* @A41B: b7 clear = not inside yet */
        if (h >= 0xF3) x->status |= 0x80;
    } else if (x->type & 0x80) {                        /* @A426: no such type exists */
        if ((u8)(h - 0xF0 + 6) < 0x0D) foe_free(x);
    } else if (h >= 0xEE && h <= 0xF2) foe_free(x);     /* gap outside of the picture: $EE-$F2 */
}
static void foe_border_scroll_y(obj *x)   /* @A431 */   /* stages 2 and 3: v has 9 bits */
{
    foe_border_x(x); foe_update_y_bit8(x);
    if (x->flags & 1 ? V8(x) < 0xE0 : V8(x) >= 0xE0) foe_free(x);       /* more than 32 pixels above, or below the picture */
}
static void foe_after_move(obj *x)   /* @A3DF */
{
    obj_follow_scroll(x);
    if (x->type != 0x0D) comp_place(x);                 /* place parts 2 and 3 */
    if (stage_type == 1 || stage_type == 2) foe_border_scroll_y(x); else foe_border_x_y(x);        /* table @A488 */
}
void foe_free(obj *x)   /* @A412 */ { foe_set_status(x, 0); }
void foe_set_status(obj *x, u8 s)   /* @A413 */ { x->status = s; STATUS2(x) = s; STATUS3(x) = s; }

/* ---- movement ---- */
bool foe_fall(obj *x)   /* @A74F */ { return obj_fall(x, 0x28); }
bool obj_fall(obj *x, u8 gravity)   /* @A751 */ { x->vv += gravity; return obj_move(x); }
bool obj_move(obj *x)   /* @A75B */ { x->h += x->vh; x->v += x->vv; return x->vv >= 0; }       /* carry set = falling or level */
u8 foe_on_ground(const obj *x)   /* @A94B */ { return map_type_at(H8(x) + 0x10, V8(x) + 0x20); }      /* carry = GROUND(result), written at the callers */

static void foe_init_y_bit8(obj *x)   /* @A519 */
{ for (int i = 0; i < 3; i++) { obj *p = NEXT(x, i * 0x18); p->flags = (p->flags & ~1) | (V8(p) >= 0xE0); } }      /* @A52A, @A539: the same code twice */

/* ---- type 0: running soldier with a pack, never shoots. All stages except 1, 4 (own types there), 5 ---- */
void foe_start_run(obj *x)   /* @A4F6 */
{
    x->vh = PLUS(x) ? 0x00E0 : -0x0140;                 /* 0.875 with, 1.25 against the scroll of the stage */
    x->vv = 0;
    foe_set_status(x, 0xC1);
    script_set(x, foe_run_script);
    foe_init_y_bit8(x);
    x->step++; x->sub = 0;
}

static void jump(obj *x, s16 vv) { x->vv = vv; script_set(x, foe_jump_script); x->sub++; }     /* the same lines in four types */

static void foe_run_ground(obj *x)   /* @A556 */
{
    obj_animate(x); obj_move(x);
    if (!GROUND(foe_on_ground(x))) jump(x, rank > 3 ? -0x0300 : -0x0140);       /* the ground ends: low hop at rank 0-3, else a high jump */
}
static void foe_run_air(obj *x)   /* @A578 */
{
    obj_animate(x);
    if (!foe_fall(x)) return;
    u8 c = foe_on_ground(x);
    if (GROUND(c)) { script_set(x, foe_run_script); x->vv = 0; x->sub = 0; }    /* @A596 */
    else if (c == 2) foe_sink(x);
}
static void foe_sink(obj *x)   /* @A589 */ { script_set(x, foe_sink_script); x->f5 = 0x22; x->sub++; }         /* splash */
static void foe_sinking(obj *x)   /* @A5A4 */ { obj_animate(x); if (--x->f5 == 0) foe_free(x); }
static void foe_run(obj *x)   /* @A548 */
{ switch (x->sub) { case 0: foe_run_ground(x); break; case 1: foe_run_air(x); break; case 2: foe_sinking(x); break; } }       /* table @A550 */

static bool dead(obj *x)                                /* states -1, -2 of most types */
{ if (x->step == DYING) foe_dying(x); else if (x->step == KILLED) foe_die_start(x); else return false; return true; }

void foe0_runner(obj *x)   /* @A4E8 */
{ if (dead(x)) return; if (x->step == 0) foe_start_run(x); else foe_run(x); }

/* ---- type 1: runs, lies down within 64 pixels of player 1, three low shots. Stage 6 ---- */
static void foe1_run_ground(obj *x)   /* @A5D3 */
{
    obj_animate(x);
    if ((u8)(H8(&player1) - H8(x) + 0x40) <= 0x80) {                    /* @A5D6: BUG, always player 1 */
        script_set(x, foe1_wait_pic);
        x->f5 = 15; x->f6 = 0; x->step++; x->sub = 0;
        return;
    }
    obj_move(x);
    if (!GROUND(foe_on_ground(x))) jump(x, -0x0300);
}
static void foe1_run_air(obj *x)   /* @A607 */
{
    obj_animate(x);
    if (foe_fall(x) && GROUND(foe_on_ground(x))) { script_set(x, foe_run_gunner_script); x->vv = 0; x->sub--; }
}
static void foe1_fire(obj *x)   /* @A62E */
{
    if (--x->f5) return;
    x->f5 = 5; x->sub++;
    obj *y = eshot_fire(x);
    if (!y) return;
    H8(y) += PLUS(x) ? 0x0F : 0xC8; V8(y) += 0x17;      /* muzzle of the lying man */
    script_set(x, foe1_fire_pic);
}
static void foe1_recoil(obj *x)   /* @A656 */
{
    if (--x->f5) return;
    x->f5 = 0x40; script_set(x, foe1_wait_pic);
    if (++x->f6 < 3) { x->sub--; return; }
    x->step++; x->sub = 0; script_set(x, foe_run_gunner_script);        /* runs on */
}
static void foe1_low_shooter(obj *x)   /* @A5AE */
{
    if (dead(x)) return;
    switch (x->step) {                                  /* table @A5B8 */
    case 0: x->f5 = 0x40; foe_start_run(x); break;      /* @A5C0 */
    case 1: if (x->sub == 0) foe1_run_ground(x); else foe1_run_air(x); break;   /* @A5C7 */
    case 2: if (x->sub == 0) foe1_fire(x); else foe1_recoil(x); break;          /* @A622 */
    case 3: foe_run(x); break;
    }
}

/* ---- type 2: runs, stands near its target, four straight shots. Stage 6 ---- */
static void foe2_run_ground(obj *x)   /* @A69E */
{
    obj_animate(x);
    u8 range = PLUS(x) ? 0x60 : 0x40;
    if ((u8)(H8(TARGET(x)) - H8(x) + range) <= 2 * range) {
        script_set(x, foe_stand_pic); x->f5 = 5; x->f6 = 0; x->step++; x->sub = 0;
        return;
    }
    obj_move(x);
    if (!GROUND(foe_on_ground(x))) jump(x, -0x0300);
}
static void foe2_run_air(obj *x)   /* @A6E0 */
{
    obj_animate(x);
    if (!foe_fall(x)) return;
    u8 c = foe_on_ground(x);
    if (c == 2) { x->type = 0; foe_sink(x); }           /* water: sub state 2 of type 0 frees it */
    else if (GROUND(c)) { script_set(x, foe_run_gunner_script); x->vv = 0; x->sub--; }
}
static void foe2_fire(obj *x)   /* @A716 */
{
    if (--x->f5) return;
    x->f5 = 0x1C; x->sub++; eshot_fire(x); script_set(x, foe3_fire_script_0);
}
static void foe2_recoil(obj *x)   /* @A729 */
{
    obj_animate(x);
    if (--x->f5) return;
    x->f5 = 0x20; script_set(x, foe_stand_pic);
    if (++x->f6 < 4) { x->sub--; return; }
    x->step++; x->sub = 0; script_set(x, foe_run_gunner_script);
}
static void foe2_shooter(obj *x)   /* @A679 */
{
    if (dead(x)) return;
    switch (x->step) {                                  /* table @A683 */
    case 0: x->f5 = 0x40; foe_start_run(x); break;      /* @A68B */
    case 1: if (x->sub == 0) foe2_run_ground(x); else foe2_run_air(x); break;   /* @A692 */
    case 2: if (x->sub == 0) foe2_fire(x); else foe2_recoil(x); break;          /* @A70A */
    case 3: foe_run(x); break;
    }
}

/* ---- type 3: standing rifleman, aims in 8 directions. Stages 0, 3, 6; also the man on the wagon (type $13) ---- */
void foe_aim_at_point(obj *x, u8 h, u8 v)   /* @A7FE */ /* sector to dir b0-2, facing kept; speeds are left in aim_speed_y / aim_speed_x */
{
    aim_velocity(H8(x) + 0x10, V8(x) + 0x10, h, v);
    x->dir = (x->dir & 0x80) | (u8)(aim_angle + 0x10) >> 5;
}
static void foe_aim_at_target(obj *x)   /* @A7F4 */ { const obj *t = TARGET(x); foe_aim_at_point(x, H8(t) + 0x10, V8(t) + 0x10); }
static void foe_face_target(obj *x)   /* @A7E2 */ { x->dir = foe_target_side_x(x) == 0 ? x->dir | 0x80 : x->dir & 0x7F; }

static void foe3_fire(obj *x)   /* @A794 */
{
    foe_face_target(x);
    if (--x->f5) return;
    if ((u8)(V8(x) - 0xF0 + 0x14) < 0x29) { x->f5++; return; }          /* v $DC-$04: at the border of the picture; again in the next frame */
    obj *y = eshot_fire(x);
    if (!y) return;                                     /* f5 = 0 now: next try after 256 frames, as in cfoe0_walk */
    foe_aim_at_target(x);
    eshot_set_muzzle(y, x);
    const obj *t = TARGET(x);
    aim_velocity(H8(y), V8(y), H8(t), V8(t));           /* again, from the muzzle */
    script_set(x, foe3_fire_by_dir[x->dir & 0x7F]);
    x->f5 = 0x38;
    eshot_take_aim_speed(y);
    x->step++;
}
static void foe3_recoil(obj *x)   /* @A824 */
{
    obj_animate(x);
    if (--x->f5) return;
    script_set(x, foe_stand_pic); x->f5 = 0x10;
    if (++x->f6 >= 6) { x->f5 = 0x40; x->f6 = 0; }      /* pause after 6 shots */
    x->step--;
}
void foe3_aimer(obj *x)   /* @A76F */
{
    if (dead(x)) return;
    switch (x->step) {                                  /* table @A779 */
    case 0: x->f5 = 0x20; x->f6 = 0; foe_set_status(x, 0xC1); x->step++; script_set(x, foe_stand_pic); foe_init_y_bit8(x); break;   /* @A77F */
    case 1: foe3_fire(x); break;
    case 2: foe3_recoil(x); break;
    }
}

/* ---- type 4: frogman; swims in, jumps out of the water and strikes. Stage 0, difficulty 4 and 6 only ---- */
static void foe4_hit_player(obj *x, obj *u)   /* @A859 */
{
    if (u->status < 0xC0) return;
    if ((u8)(H8(x) + 10 - F(u, 0x2A) + 12) > 0x18 || (u8)(V8(x) - 12 - F(u, 0x2B) + 12) > 0x18) return;      /* hit point of the player +$2A, +$2B */
    u->status &= ~0x40; u->type = 0xFF; u->step = 0;    /* the player dies; b7 of +5 (protected) is not looked at */
}
static void foe4_leaper(obj *x)   /* @A845 */
{
    if (!dead(x)) switch (x->step) {                    /* table @A88B */
    case 0: x->f5 = 0x30; x->vh = 0x0100; x->vv = 0; script_set(x, foe7_closed_script); x->step++; break;          /* @A897 */
    case 1:                                             /* @A8AE: only the head is above the water */
        obj_animate(x); obj_move(x);
        if (--x->f5) break;
        foe_set_status(x, 0xC1); x->step++; script_set(x, foe4_before_jump_script); sound_request(6);
        break;
    case 2:                                             /* @A8CA */
        obj_animate(x);
        if (x->code != 0x9C) break;                     /* last picture of the script */
        x->vv = -0x0540; x->vh = 0; x->sub = 0; x->step++;
        break;
    case 3:                                             /* @A8E2 */
        if (!foe_fall(x) || !GROUND(map_type_at(H8(x), V8(x)))) break;
        x->step++; x->f5 = 0x10; script_set(x, foe4_landing_pic);
        break;
    case 4: if (--x->f5 == 0) { x->f5 = 0x10; x->step++; x->sub = 0; script_set(x, foe4_strike_script); } break;   /* @A902 */
    case 5:                                             /* @A914: strike 16 frames, rest 48, for ever */
        if (x->sub == 0) { obj_animate(x); if (--x->f5 == 0) { x->f5 = 0x30; x->sub++; } }
        else if (--x->f5 == 0) { x->f5 = 0x10; x->sub = 0; script_set(x, foe4_strike_script); }
        break;
    }
    if (x->code == 0xAC) { foe4_hit_player(x, &player1); foe4_hit_player(x, &player2); }     /* @A84B: picture of the strike */
}

/* ---- types 7 and $11: man in a hole who fires a rocket straight up. Type 7: stage 6, type $11: stage 3 ---- */
static void foe7_start(obj *x)   /* @A97C */ { script_set(x, foe7_closed_script); x->f5 = 8; foe_set_status(x, 0xC1); x->step++; }
static void foe7_open(obj *x)   /* @A994 */ { x->f5 = 0x20; script_set(x, foe7_opening_script); x->step++; sound_request(6); }
static void foe7_fire(obj *x)   /* @A9A5 */
{
    obj_animate(x);
    if (--x->f5) return;
    obj *y = eshot_fire(x);
    if (y) {
        y->type = 3; y->vh = 0x0020; y->vv = x->type == 0x11 ? -0x0500 : -0x0580;
        H8(y) = H8(x) + 12; V8(y) = V8(x) - 16;
        script_set(y, foe7_shot_script);                /* @A9DA: script with a wrong end mark; the shot in state 0 is never animated, so only the first picture shows */
        sound_request(0x11);
    }
    script_set(x, foe7_fired_script); x->f5 = 0x18; x->step++;
}
static void foe7_after_shot(obj *x)   /* @A9F4 */ { obj_animate(x); if (--x->f5 == 0) { x->f5 = 0x30; x->step++; script_set(x, foe7_closing_script); } }
static void foe7_close(obj *x)   /* @AA07 */ { obj_animate(x); if (--x->f5 == 0) { x->f5 = 0xC0; x->step = 1; script_set(x, foe7_closed_script); } }

static void foe7_lobber(obj *x)   /* @A962 */
{
    if (!dead(x)) switch (x->step) {                    /* table @A972 */
    case 0: foe7_start(x); break;
    case 1: obj_animate(x); if (--x->f5 == 0) foe7_open(x); break;      /* @A98D */
    case 2: foe7_fire(x); break;   case 3: foe7_after_shot(x); break;   case 4: foe7_close(x); break;
    }
    STATUS2(x) = STATUS3(x) = 0;                        /* one sprite only */
}
static void foe11_lobber_once(obj *x)   /* @AA1C */
{
    if (!dead(x)) switch (x->step) {                    /* table @AA2C */
    case 0: foe7_start(x); foe_set_status(x, 0x81); foe_init_y_bit8(x); break;     /* @AA36: cannot be hit */
    case 1: obj_animate(x); if ((u8)(V8(x) - 0xC0 + 4) < 9) foe7_open(x); break;  /* @AA42: while v = $BC-$C4; a still picture there means again and again */
    case 2: foe7_fire(x); break;   case 3: foe7_after_shot(x); break;   case 4: foe7_close(x); break;
    }
    STATUS2(x) = STATUS3(x) = 0;
}

/* ---- type 8: launcher without a picture of its own, start of stage 6 ---- */
static void foe8_init(obj *x)   /* @A937 */ { x->status = 0x80; x->f5 = 0x40; x->code = 0x1F; x->attr = 0xD0; x->flags = 0x86; x->kind = 0x0D; x->step++; }
static void foe8_dropper(obj *x)   /* @AA52 */          /* no entries -1, -2: status $80 cannot be hit */
{
    static const u8 foe8_interval_table[4] = { 0xA0, 0x90, 0x80, 0x70 };        /* @AA7D */
    if (x->step == 0) { foe8_init(x); return; }         /* table @AA58 */
    if (--x->f5) return;                                /* @AA5F */
    x->f5 = foe8_interval_table[difficulty >> 1];
    obj *y = eshot_fire(x);
    if (y) { y->type = 8; y->step = 0; sound_request(0x17); }
}

/* ---- type $B: runs 40 frames, four stick grenades, runs on. Stage 6; states also used by type $12 ---- */
void foeB_start(obj *x)   /* @AA94 */ { x->f5 = 0x28; foe_start_run(x); }
static void foeB_run(obj *x)   /* @AA9C */
{
    obj_animate(x);
    if (x->sub == 0) {                                  /* @AAA8 */
        if (--x->f5 == 0) { script_set(x, foeB_stand_pic); x->f5 = 5; x->f6 = 0; x->step++; x->sub = 0; return; }
        obj_move(x);
        if (!GROUND(foe_on_ground(x))) jump(x, -0x0300);
    } else if (foe_fall(x) && GROUND(foe_on_ground(x))) { script_set(x, foe_run_script); x->vv = 0; x->sub--; }     /* @AAD7 */
}
static void foe_calc_lob_speed(const obj *x, obj *y, const obj *u)   /* @AB3E */    /* distance / 64: vv -3 and gravity $18 bring it back to its height after 64 frames */
{
    bool minus = H8(u) < H8(x);
    u8 d = minus ? H8(x) - H8(u) : H8(u) - H8(x);
    s16 q = math_divide(d << 8, 64);
    target_side_x = minus ? 2 : 0;
    y->vh = minus ? -q : q;
}
void foeB_throw(obj *x)   /* @AAF2 */
{
    if (x->sub == 0) {                                  /* @AAFE */
        if (--x->f5) return;
        x->f5 = 0x1C; x->sub++;
        obj *y = eshot_fire(x);
        if (y) {
            const obj *t = x->type == 0x12 ? rec(0xAAFA) : TARGET(x);   /* BUG @AB11: type $12 skips the load of the target, U is still the table AAFA: h = byte AAEE = $84 */
            if (x->type == 0x12 || (u8)(V8(t) - V8(x) + 0x10) <= 0x20) { foe_calc_lob_speed(x, y, t); y->vv = -0x0300; }
            else { y->vv = -0x0100; y->vh = 0x0040; }   /* @AB66: short throw, always towards larger h */
            y->type = 2; y->step = 0; script_set(y, foeB_shot_script);
        }
        script_set(x, foeB_throw_script);
        return;
    }
    obj_animate(x);                                     /* @AB72 */
    if (--x->f5) return;
    x->f5 = 0x20; script_set(x, foeB_stand_pic);
    if (x->type != 0x12 && ++x->f6 >= 4) { x->step++; x->sub = 0; script_set(x, foe_run_script); return; }
    x->sub--;
}
static void foeB_thrower(obj *x)   /* @AA82 */
{
    if (dead(x)) return;
    switch (x->step) { case 0: foeB_start(x); break; case 1: foeB_run(x); break; case 2: foeB_throw(x); break; case 3: foe_run(x); break; }      /* table @AA8C */
}

/* @AB9E foe_target_side_y, @ABCC foe_target_same_x, @ABDB foe_target_y_40_80, @ABF4 foe_is_facing_target: no caller */
static u8 foe_target_side_x(const obj *x)   /* @ABB5 */ /* 0 target at larger h, 1 same h, 2 at smaller h */
{ u8 a = H8(x), b = H8(TARGET(x)); return target_side_x = a == b ? 1 : a > b ? 2 : 0; }

/* ---- death of most types ---- */
void foe_die_start(obj *x)   /* @AC05 */
{
    const u8 *s = foe_die_script;                       /* thrown back, then a ball of fire */
    if (x->type == 4) s = foe4_die_script;
    else if (x->type == 0x14 || x->type == 0x15) s = foe14_die_script;
    else if (x->type >= 0x20) { STATUS2(x) = STATUS3(x) = 0; s = foe_explosion_script; }     /* @AC39 */
    script_set(x, s);                                   /* @AC24 */
    x->vv = -0x0240; x->vh = -0x0040; x->f5 = 0x30; x->f6 = 0x20;
    x->step--;                                          /* DYING */
}
void foe_dying(obj *x)   /* @AC43 */
{
    obj_animate(x);
    if (x->type == 4 && x->code == 0x24) {              /* the frogman uses the graphics of the explosion from here on */
        x->flags = (x->flags & 0x31) | 0x88;
        x->attr = ATTR2(x) = ATTR3(x) = 1;
        FLAGS2(x) = (FLAGS2(x) & 0x21) | 0x80; FLAGS3(x) = FLAGS2(x);
    }
    if (--x->f5 == 0) { foe_free(x); return; }
    if ((s8)--x->f6 >= 0) foe_fall(x);
}

/* ---- type $C: kneeling gunner behind a steel shield. Stage 6 ---- */
#define NOT_YET(o)     F(o, 0x0D)                       /* 1 until his first shot: cannot be hit */
#define SHIELD_HITS(o) F(o, 0x0F)
static void foeC_start(obj *x)   /* @AC92 */
{ x->f5 = 1; foe_start_run(x); x->status &= ~0x40; NOT_YET(x) = 1; SHIELD_HITS(x) = 0; script_set(x, foeC_wait_pic); }     /* b6 off: the common hit test skips him */
static void foeC_fire(obj *x)   /* @ACAC */
{
    if (--x->f5) return;
    script_set(x, foeC_fire_script); NOT_YET(x) = 0; x->f5 = 0x1C; x->step++;
    obj *y = eshot_fire(x);
    if (!y) return;
    H8(y) += 12; V8(y) += 4; y->dir = 0x80; script_set(y, eshot_large_pic); sound_request(0x0C);
}
static void foeC_after_shot(obj *x)   /* @ACE5 */ { obj_animate(x); if (--x->f5 == 0) { x->f5 = 0x20; script_set(x, foeC_wait_pic); x->step--; } }
static void foeC_shielded(obj *x)   /* @AC7E */
{
    if (!dead(x)) switch (x->step) { case 0: foeC_start(x); break; case 1: foeC_fire(x); break; case 2: foeC_after_shot(x); break; case 3: foe_run(x); break; /* nobody sets 3 */ }     /* table @AC8A */
    foeC_hit_test(x);                                   /* BUG: also while he dies */
}
static void foeC_hit_test(obj *x)   /* @ACF9 */         /* no points are given for him: this test has no cmd_add */
{
    if (NOT_YET(x)) return;
    u8 h = H8(x) + 15, v = V8(x) + 15, shield = h + 16;
    for (int i = 0; i < 18; i++) {
        obj *u = shot(i);
        if (u->status < 0xC0) continue;
        if (h >= 0x10 && (u8)(PSHOT_H(u) - h + 11) <= 0x17 && (u8)(PSHOT_V(u) - v + 11) <= 0x17) {        /* the man */
            u->status = 0; x->step = KILLED; x->sub = 0; return;
        }
        if ((u8)(PSHOT_H(u) - shield + 8) > 0x11 || (u8)(PSHOT_V(u) - v + 14) > 0x1D) continue;           /* @AD3A: the shield */
        sound_request(7);
        u->status &= ~0x40;
        if (PSHOT_K(u) == 2) { u->step = 3; u->sub = 0xFF; PSHOT_K(u) = 8; }
        else { u->sub = 0; PSHOT_K(u) = 8; }
        if (++SHIELD_HITS(x) == 15) { x->step = KILLED; x->sub = 0; return; }   /* @AD75 */
    }
}

/* @AD8A foes_clear_8: no caller */
void objs_clear(obj *u, u8 n)   /* @AD8F */ { do { u->status = 0; u = NEXT(u, 0x18); } while (--n); }

/* ---- types $A and $E: sniper who comes up behind a wall ($A, aims in 8 directions) or lies in the grass ($E, level shots). Stage 0 ---- */
#define HOME_H(o)  F(o, 0x30)
#define HOME_V(o)  F(o, 0x31)
static bool is_A(const obj *x) { return x->type == 0x0A; }
static void foeA_start(obj *x)   /* @ADBB */ { x->f7 = 0; foeA_restart(x); }
static void foeA_restart(obj *x)   /* @ADBD */
{
    x->f5 = 0x40; HOME_H(x) = H8(x); HOME_V(x) = V8(x);
    if (is_A(x)) { foe_set_status(x, 0x80); script_set(x, foeA_open_script); } else script_set(x, foeE_open_script);
    x->step++; x->sub = 0;
}
static void foeA_fire(obj *x)   /* @ADFD */
{
    obj_animate(x);
    if (--x->f5) return;
    x->status = 0xC1;                                   /* can be hit from now on */
    obj *y;
    if (is_A(x)) {
        foe_aim_at_target(x);
        if ((y = eshot_fire(x))) eshot_take_aim_speed(y);
        foeA_fired(x, (x->dir & 0x7F) == 0 ? foeA_fire_level_script : foeA_fire_other_script);
    } else {                                            /* @AE27: fires in the old direction, turns afterwards */
        if ((y = eshot_fire(x))) V8(y) += 6;
        foe_face_target(x);
        x->dir = PLUS(x) ? 0x80 : 4;
        foeA_fired(x, foeE_fire_script);
    }
}
static void foeA_fired(obj *x, const u8 *script)   /* @AE42 */
{ script_set(x, script); x->f5 = difficulty <= 2 ? 0x60 : 0x30; x->f6++; x->sub++; }
static void foeA_after_shot(obj *x)   /* @AE56 */
{
    obj_animate(x);
    if (--x->f5) return;
    x->f5 = 0x30; script_set(x, is_A(x) ? foeA_open_pic : foeE_open_pic); x->sub--;
    if (x->f6 < difficulty / 4 + 1) return;             /* 1 or 2 shots in a row */
    x->status = 0x81; script_set(x, is_A(x) ? foeA_close_script : foeE_close_script); x->f5 = 0x16; x->sub += 2;
}
static void foeA_work(obj *x)   /* @ADE1 */
{
    switch (x->sub) {                                   /* table @ADE9 */
    case 0: if (--x->f5 == 0) { x->f5 = 0x20; x->f6 = 0; x->sub++; } break;     /* @ADF1: hidden */
    case 1: foeA_fire(x); break;
    case 2: foeA_after_shot(x); break;
    case 3: obj_animate(x); if (--x->f5 == 0) { x->f5 = 0x40; x->sub = 0; } break;      /* @AE9B: down again; the opening script is not started again */
    }
}
static void foeA_dying(obj *x)   /* @AEA9 */            /* comes back at the home position: once at difficulty 4 and 6, never at 0 and 2 */
{
    foe_dying(x);
    if (x->status) return;
    HITS(x) = 1; H8(x) = HOME_H(x); V8(x) = HOME_V(x);
    if (++x->f7 >= difficulty / 4 + 1 || auto_scroll) return;
    x->status = 0x81; x->step = 0; foeA_restart(x);
}
static void foeA_popup(obj *x)   /* @AD9A */
{
    switch (x->step) { case DYING: foeA_dying(x); break; case KILLED: foe_die_start(x); break; case 0: foeA_start(x); break; case 1: foeA_work(x); break; }      /* table @ADB7 */
    HOME_H(x) -= scroll_dy; HOME_V(x) -= scroll_dx;     /* the home position follows the scroll */
}
