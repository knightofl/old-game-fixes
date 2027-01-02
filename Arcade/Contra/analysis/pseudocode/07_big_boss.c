/* Bank 6, 6684-7FFF: the big object of stage 6 (record X = $1D50), what it throws and launches, the title picture, the demo input.
 * h = monitor horizontal, 0 = right edge, grows to the LEFT; v = vertical, grows down. The enemy enters at the right edge.
 * Seen in the running game: variant 1 (scroll $1A0, snow field) = hovering round launcher at the top of the picture; its two side doors let out jet pack soldiers (foes $16, $17), its bottom drops
 * glowing balls that roll and explode (enemy shot type 1). Variants 0 (scroll $800) and 2 (scroll $CA0), both on a metal platform = giant armoured soldier with a red helmet who throws spiked
 * steel balls that turn into spinning discs (type 9); variant 2 also throws three balls at once (type $0A) and, when damaged, one ball aimed from the top of a jump (type $0B). */
#include "contra.h"

/* ---- the record: 4 parts of $18 bytes, 32 x 32 pixels each: 1 = lower left, 2 = lower right, 3 = upper left, 4 = upper right */
extern obj boss_obj;                        /* $1D40-$1D97, X = $1D50 */
#define PART(o, k)   ((obj *)((u8 *)(o) + 0x18 * ((k) - 1)))    /* k = 1-4 */
#define STATE(o)     ((o)->type)            /* -0F: 0 set up, 1 walks in, 2 fights */
#define ACTION(o)    ((o)->step)            /* -0E: -2 explodes, -1 just destroyed, 0-5 */
#define STEP(o)      ((o)->sub)             /* -0D: step of the action */
#define OLD_H(o)     ((o)->kind)            /* +04 of each part: h in the frame before */
#define CROSSED(o)   ((o)->f2)              /* +02 of each part: passages of the edge of the picture */
#define TIMER(o)     ((o)->f5)
#define THROWS(o)    ((o)->f6)              /* throws left */
#define THROW_IN(o)  F(o, 0x1A)             /* frames until the next throw, 0 = 256 */
#define DODGES(o)    F(o, 0x1F)             /* jumper: counts the dodged shots; dropper: frames until the next ball */
#define HIGH_AIMS(o) F(o, 0x2A)             /* jumper */
#define WEAK_COUNT(o) F(o, 0x2B)            /* jumper */
#define SEED(o)      F(o, 0x2C)             /* jumper */
#define HITS(o)      F(o, 0x2F)             /* boss_hits $1D7F */
#define STRONG_COUNT(o) F(o, 0x35)          /* jumper */
#define LEVEL(o)     F(o, 0x37)             /* boss_level $1D87: rank when it appeared, used by eshotB_aimed_big */
#define VARIANT(o)   F(o, 0x39)             /* boss_variant $1D89, set by big_obj_trigger */
#define HOME_H(o)    F(o, 0x4E)             /* it walks around this h */
#define TIME(o)      F(o, 0x4F)             /* units of 256 frames */
#define BOX(o, i)    F(o, 0x54 + (i))       /* h offset, h size, v offset, v size: read by b0:7805 */
#define SPEED_H(o, s) ((o)->vh = (s16)(s))
#define SPEED_V(o, s) ((o)->vv = (s16)(s))
#define PH(o)        F(o, -0x0C)            /* pixels of h and v */
#define PV(o)        F(o, -0x0A)

extern u8 difficulty;                       /* DIP difficulty * 2: 0, 2, 4, 6 */
extern u8 p1_weapon, p2_weapon;             /* +05 of the players: low bits = weapon, b7 = barrier */
extern u8 p1_blink, p2_blink, target_toggle, scroll_y_next;
extern const u8 *rom6(u16 address);         /* pointer into bank 6 */
extern u16 rom6_word(const u8 *p);
extern u8 k2_work[0x400];                   /* $4800: kinds of the map tiles of chip 2, 32 rows of 32 */

static u8 better_weapon(void) { return (p1_weapon & 0xFE) | (p2_weapon & 0xFE); }  /* a barrier (b7) counts too; written out at 69F2, 6EAA, 6FCB */

/* ============================================================ helpers */
static void boss_set_status(obj *o, u8 s) { for (int k = 1; k <= 4; k++) PART(o, k)->status = s; }    /* @b6:6755 */
static void boss_set_color(obj *o, u8 c) { for (int k = 1; k <= 4; k++) PART(o, k)->attr = c; }       /* @b6:6789 */

static void boss_remove(obj *o)   /* @b6:66AA */
{
    STATE(o) = 0; ACTION(o) = 0;
    for (int k = 1; k <= 4; k++) CROSSED(PART(o, k)) = 0;
    boss_set_status(o, 0);
}
static void boss_save_y(obj *o) { for (int k = 1; k <= 4; k++) OLD_H(PART(o, k)) = PH(PART(o, k)); }  /* @b6:66C7 */

/* a part becomes visible when its h enters $F0-$FF for the first time (right edge), and is hidden the second time (left edge) */
static void boss_edge_check(obj *o)   /* @b6:66DD */
{
    for (int k = 1; k <= 4; k++) {
        obj *p = PART(o, k);
        if (OLD_H(p) >= 0xF0 || PH(p) < 0xF0) continue;
        CROSSED(p)++;
        if (CROSSED(p) == 1) p->status |= 0x80;             /* @b6:66FE */
        else if (CROSSED(p) == 2) p->status = 1;            /* @b6:6706 */
    }
}

/* four part animation: head = attribute, colour; entries of 5 bytes: codes of parts 1-4, frames (b7 = last, a pointer to the next entry follows) */
static void anim4_show(obj *o, const u8 *e) { for (int k = 1; k <= 4; k++) PART(o, k)->code = e[k - 1]; o->anim_t = e[4] & 0x7F; }
extern void anim_store(obj *o, const u8 *entry);            /* -06 = entry */
extern const u8 *anim_entry(obj *o);
static void anim4_start(obj *o, const u8 *u)   /* @b6:6760 */
{
    anim_store(o, u + 2);
    for (int k = 1; k <= 4; k++) PART(o, k)->flags = u[0];
    boss_set_color(o, u[1]);
    anim4_show(o, u + 2);
}
static void anim4_update(obj *o)   /* @b6:6795 */
{
    if (--o->anim_t) return;
    const u8 *e = anim_entry(o) + 5;
    if (e[-1] & 0x80) e = rom6(rom6_word(e));
    anim_store(o, e);
    anim4_show(o, e);
}
/* one part animation: entries code, frames (b7 = last, pointer follows) */
static void anim1_set(obj *o, const u8 *e) { anim_store(o, e); o->code = e[0]; o->anim_t = e[1] & 0x7F; }    /* @b6:684E */
static void anim1_update(obj *o)   /* @b6:6859 */
{
    if (--o->anim_t) return;
    const u8 *e = anim_entry(o) + 2;
    if (e[-1] & 0x80) e = rom6(rom6_word(e));
    anim1_set(o, e);
}
static void anim1_start(obj *o, const u8 *u)   /* @b6:70F2 head = attribute, colour */
{
    anim1_set(o, u + 2);
    o->kind = 0x0B;
    o->flags = u[0];
    o->attr = u[1] & 0x0F;
}
extern const u8 boss_anim_walk[], boss_anim_throw[], boss_anim_air[], boss_anim_crouch[], boss_anim_explode[], boss_anim_air_throw[], dropper_anim[], launch_anim_explode[],
    disc_anim_up[], disc_anim_down[], disc_anim_level[], diver_anim_fly[], lander_anim_fall[], lander_anim_ground[];       /* @b6:67BB ... @b6:70E8 */

static void obj_add_speed(obj *o) { o->h += o->vh; o->v += o->vv; }    /* @b6:68CB 8.8, one byte of pixels: wraps at 256 */
static void obj_half_speed(obj *o) { o->vh >>= 1; o->vv >>= 1; }       /* @b6:706D */

/* move with the picture, then put parts 2-4 around part 1 */
static void boss_place_parts(obj *o)   /* @b6:68A2 */
{
    PH(o) -= (u8)scroll_dy;
    HOME_H(o) -= (u8)scroll_dy;
    u8 h = PH(o), v = PV(o);
    PH(PART(o, 3)) = h;        PV(PART(o, 3)) = v - 32;
    PH(PART(o, 2)) = h - 32;   PV(PART(o, 2)) = v;
    PH(PART(o, 4)) = h - 32;   PV(PART(o, 4)) = v - 32;
}

static const s16 speeds_dir16[16][2] = {                    /* @b6:6D24 vh, vv; direction 0 = left, 4 = down, 8 = right, 12 = up; 2.5 pixels per frame */
    {0x27D,0}, {0x250,0xF5}, {0x1C4,0x1C4}, {0xF5,0x250}, {0,0x27D}, {-0xF5,0x250}, {-0x1C4,0x1C4}, {-0x250,0xF5},
    {-0x27D,0}, {-0x250,-0xF5}, {-0x1C4,-0x1C4}, {-0xF5,-0x250}, {0,-0x27D}, {0xF5,-0x250}, {0x1C4,-0x1C4}, {0x250,-0xF5} };
static void obj_speed_dir16(obj *o)   /* @b6:6CF9 also used by foe $17 */
{
    o->vh = speeds_dir16[o->dir & 15][0]; o->vv = speeds_dir16[o->dir & 15][1];
    if (HITS(&boss_obj) <= 15) { o->vh += o->vh >> 1; o->vv += o->vv >> 1; }       /* damaged: 1.5 times as fast */
}

/* ============================================================ common states */
static void jumper_walk_start(obj *o)   /* @b6:6746 */
{
    SPEED_H(o, 0xC0); SPEED_V(o, 0);                        /* 0.75 pixels per frame to the left */
    anim4_start(o, boss_anim_walk);
}
static void boss_setup(obj *o)   /* @b6:671A state 0, both kinds */
{
    LEVEL(o) = rank;
    boss_set_status(o, 1);                                  /* used, not visible */
    HITS(o) = 28 + difficulty;
    BOX(o, 0) = 0x0A; BOX(o, 1) = 0x15; BOX(o, 2) = 0x1C; BOX(o, 3) = 0x39;
    PH(o) = 0xE8; PV(o) = 0x70;                             /* outside, on the ground */
    o->f7 = 0x70;                                           /* @b6:673D never read */
    boss_place_parts(o);
    STATE(o)++;
    STEP(o) = 0;
    jumper_walk_start(o);
}
static void boss_walk_in(obj *o)   /* @b6:6869 state 1 */
{
    anim4_update(o);
    obj_add_speed(o);
    boss_place_parts(o);
    if (CROSSED(o) != 1 || (u8)(PH(o) + 0x12) < 0x40) return;       /* h >= $2E */
    ACTION(o) = 0; STEP(o) = 0; TIME(o) = 0;
    o->status = 0xC0;                                       /* may be hit */
    HOME_H(o) = 0x40;
    STATE(o)++;
}
static void boss_center_part2(obj *o) { PH(PART(o, 2)) = PH(o) - 16; PV(PART(o, 2)) = PV(o) - 16; }    /* @b6:6C8B no effect: boss_place_parts runs after the action */
static void boss_explode_start(obj *o)   /* @b6:6C75 action -1. b0:7850 has set the status to $80 and ACTION to -1 */
{
    anim4_start(o, boss_anim_explode);                      /* three blasts on parts 1-3; part 4 is off */
    boss_center_part2(o);
    TIMER(o) = 32;
    PART(o, 4)->status = 0;
    F(o, 0x50) = 0;                                         /* @b6:6C85 status of a part 5 that does not exist ($1DA0) */
    ACTION(o)--;
}
static void boss_explode(obj *o)   /* @b6:6C98 action -2 */
{
    boss_place_parts(o);
    boss_center_part2(o);
    anim4_update(o);
    if (--TIMER(o) == 0) boss_remove(o);
}

/* ============================================================ thrown objects: enemy shot records */
/* the first free one of 8 records. false: none is free; *u is then the 9th record */
static bool boss_throw(obj *o, obj **u)   /* @b6:693D */
{
    for (int i = 0; i < 8; i++) {
        obj *s = eshot(i);
        if (s->status) continue;
        s->type = 9; s->step = 0;
        if (ACTION(o) == 5) { s->sub = THROWS(o) - 1; s->type = 0x0A; }
        PH(s) = PH(o) + 24; PV(s) = PV(o) - 8;              /* the hand */
        s->status = 0xC0;
        s->flags = 0x40; s->attr = 2; s->kind = 4;
        anim1_set(s, disc_anim_down);
        *u = s;
        return true;
    }
    *u = eshot(8);
    return false;
}

/* type 9: spiked ball down to the left, then a disc along the ground, slightly up at the far left */
static void disc_dir_down(obj *s) { if (--s->dir & 0x80) s->dir = 15; }    /* @b6:6C6B */
static void disc_next(obj *s) { disc_dir_down(s); obj_speed_dir16(s); s->step++; }     /* @b6:6C4A */
static void disc_begin(obj *s) { s->step++; s->dir = 2; obj_speed_dir16(s); }          /* @b6:6C3B */
static void disc_flatter(obj *s) { if (PV(s) >= 0x6E) disc_next(s); }                  /* @b6:6C44 */
static void disc_level(obj *s) { if (PV(s) >= 0x76) { anim1_set(s, disc_anim_level); disc_next(s); } }     /* @b6:6C52 */
static void disc_rise(obj *s) { if (PH(s) >= 0xC0) { anim1_set(s, disc_anim_up); disc_next(s); } }         /* @b6:6C60 */
static void disc_update(obj *s)   /* @b6:6C1F called by A395 */
{
    if (s->step) obj_add_speed(s);
    switch (s->step) {
    case 0: disc_begin(s); break;
    case 1: disc_flatter(s); break;
    case 2: disc_level(s); break;
    case 3: disc_rise(s); break;
    case 4: break;                                          /* @b6:6C51 straight on; A179 frees it at the border */
    }
    anim1_update(s);
}

/* type $0A: one of three balls thrown one after the other; type 1 from then on (state 2: rolls, explodes on the ground) */
static const s16 triple_speeds[3][2] = { {0x220,-0x400}, {0x180,-0x300}, {0x100,-0x1E0} };     /* @b6:6CD6 vh, vv */
static bool triple_middle_disc(obj *s, u8 number)   /* @b6:6CC2 the middle one is a disc when the thrower is damaged */
{
    if (number != 1 || HITS(&boss_obj) > 15) return false;
    s->type = 9; s->step = 0;
    return true;
}
static void triple_begin(obj *s)   /* @b6:6CA7 called by A39D */
{
    u8 n = s->sub;                                          /* 2, 1, 0 */
    if (triple_middle_disc(s, n)) return;
    s->vh = triple_speeds[n][0]; s->vv = triple_speeds[n][1];
    s->type = 1; s->step = 2;
}

/* ============================================================ variants 0 and 2: the giant soldier */
static void jumper_set_action(obj *o, s8 a) { ACTION(o) = a; STEP(o) = 0; }            /* @b6:6A84 */
static u8 jumper_random_time(obj *o)   /* @b6:69C1 0-127, 128 different values in a row */
{
    SEED(o) = 3 * SEED(o) + 0x5D;
    return THROW_IN(o) = SEED(o) >> 1;
}
static void jumper_walk_begin(obj *o)   /* @b6:6999 */
{
    STEP(o)++;
    jumper_walk_start(o);
    if (PH(o) >= 0x48) o->vh = -o->vh;                      /* already far left: to the right */
    u8 t = jumper_random_time(o);
    if (HITS(o) & 0xF0) return;
    if (t >> 1 <= 12) THROW_IN(o) = 12;                     /* @b6:69B9 BUG: longer times should be halved, but the half is never stored */
}
static void jumper_pace(obj *o, u8 *b)   /* @b6:6ACA. *b = register B at the end, see jumper_choose_weak */
{
    anim4_update(o);
    if (TIME(o) > 9) { SPEED_H(o, 0x120); obj_add_speed(o); return; }       /* @b6:6AFA after about 2560 frames it leaves to the left */
    obj_add_speed(o);
    bool turn = false;
    s8 reach = 22;
    if (o->vh < 0) { if (PH(o) < 0x23) turn = true; reach = -22; }
    if (!turn) {
        *b = HOME_H(o) + reach - PH(o) + 4;
        if (*b > 8) return;                                 /* not within 4 pixels of the turning point */
    }
    o->vh = -o->vh;                                         /* @b6:6AF0 */
    *b = (u8)o->vh;
}
static bool jumper_player_near(obj *o)   /* @b6:6AA3 jumps over a player on the ground within 72 pixels */
{
    obj *p = &player1;
    for (int i = 0; i < 2; i++, p = &player2) {
        if (p->status == 0 || (u8)(PH(p) - PH(o) + 0x48) > 0x90 || p->type == 1) continue;
        jumper_set_action(o, 3);
        return true;
    }
    return false;
}
static bool jumper_dodge(obj *o)   /* @b6:6A25 */
{
    if ((frame_count & 3) == 0 && jumper_player_near(o)) return true;
    for (int i = 0; i < 3; i++) {                           /* only the first three records of the player shots */
        obj *s = shot(i);
        if (s->status == 0 || (u8)(PH(s) - PH(o) + 0x40) > 0x80 || (u8)(PV(s) - PV(o) + 0x28) > 0x50) continue;
        DODGES(o)++;
        if (DODGES(o) & 3) jumper_set_action(o, 1);         /* straight up */
        else jumper_set_action(o, VARIANT(o) ? 5 : 4);      /* every 4th time it throws */
        return true;
    }
    return false;
}
static void jumper_choose_weak(obj *o, u8 b)   /* @b6:6A73 */
{
    s8 a = 4;
    if (VARIANT(o)) {
        WEAK_COUNT(o)++;
        if ((b & WEAK_COUNT(o)) == 0) a = 5;                /* @b6:6A7D BUG: B is not loaded; it is what jumper_pace left */
    }
    jumper_set_action(o, a);
}
static void jumper_choose_strong(obj *o)   /* @b6:6A88 */
{
    if (jumper_player_near(o)) return;
    if (VARIANT(o) && (++STRONG_COUNT(o) & 3) == 0) jumper_set_action(o, 5);   /* every 4th throw: three balls */
    else jumper_set_action(o, 4);
}
static void jumper_walk_step(obj *o)   /* @b6:69D2 */
{
    u8 b = 0;
    jumper_pace(o, &b);
    if (TIME(o) > 9) return;
    if ((player1.type | player2.type) & 0x80) return;       /* a player is dying */
    if (p1_blink | p2_blink) return;                        /* or has just come back */
    bool weak = players_active != 3 && !better_weapon() && (HITS(o) & 0x10);   /* 16-31 hits left; 32-34 exist on the harder settings and count as strong */
    if (!weak && jumper_dodge(o)) return;
    if (--THROW_IN(o)) return;
    if (weak) jumper_choose_weak(o, b); else jumper_choose_strong(o);
}
static void jumper_walk(obj *o) { if (STEP(o) == 0) jumper_walk_begin(o); else jumper_walk_step(o); }     /* @b6:698D action 0 */

static void jumper_throw_begin(obj *o)   /* @b6:68F6 */
{
    TIMER(o) = 16;
    THROWS(o) = ACTION(o) == 5 || HITS(o) <= 20 ? 3 : 2;
    STEP(o)++;
}
static void jumper_throw_wait(obj *o)   /* @b6:6912 */
{
    if (--TIMER(o)) return;
    STEP(o)++;
    TIMER(o) = 32;                                          /* until the ball leaves the hand */
    anim4_start(o, boss_anim_throw);
}
static void jumper_throw_release(obj *o)   /* @b6:6923 */
{
    obj *u;
    anim4_update(o);
    if (--TIMER(o)) return;
    boss_throw(o, &u);
    if (--THROWS(o) == 0) { ACTION(o) = 0; STEP(o) = 0; return; }
    STEP(o)--;
    TIMER(o) = 1;
}
static void jumper_throw(obj *o)   /* @b6:68E8 actions 4, 5 */
{
    switch (STEP(o)) { case 0: jumper_throw_begin(o); break; case 1: jumper_throw_wait(o); break; case 2: jumper_throw_release(o); break; }
}

static const s16 jumper_jump_speeds[3][2] = { {0,-0x4A0}, {-0x180,-0x560}, {0x180,-0x400} };   /* @b6:6B33 actions 1-3; action 2 (back) is never chosen */
static void jumper_land(obj *o)   /* @b6:6B74 */
{
    anim4_start(o, boss_anim_crouch);
    TIMER(o) = 6;
    STEP(o)++;
}
static void jumper_jump_begin(obj *o)   /* @b6:6B14 */
{
    anim4_start(o, boss_anim_crouch);
    o->vh = jumper_jump_speeds[ACTION(o) - 1][0]; o->vv = jumper_jump_speeds[ACTION(o) - 1][1];
    TIMER(o) = 6;
    STEP(o)++;
}
static void jumper_jump_takeoff(obj *o)   /* @b6:6B3F */
{
    if (--TIMER(o)) return;
    STEP(o)++;
    anim4_start(o, boss_anim_air);
}
/* one ball (type $0B) aimed at the nearer player on the left side of the thrower */
static void jumper_air_throw(obj *o)   /* @b6:6B81 */
{
    obj *u, *p = NULL;
    anim4_start(o, boss_anim_air_throw);
    STEP(o) = 4;
    boss_throw(o, &u);                                      /* @b6:6B8B BUG: the result is ignored; without a free record u is the 9th record */
    u->type = 0x0B; u->step = 0;
    bool p1 = player1.status >= 0xC0 && PH(&player1) >= PH(o), p2 = player2.status >= 0xC0 && PH(&player2) >= PH(o);
    if (p1) p = p2 && (u8)(PH(&player2) - PH(o)) < (u8)(PH(&player1) - PH(o)) ? &player2 : &player1;
    else if (p2) p = &player2;
    if (!p) { F(u, -2) = 0xB0; F(u, -1) = 0x80; return; }   /* @b6:6BCF fixed point */
    F(u, -2) = PH(p) + 15;                                  /* the target point stands in the speed word, B6FD reads it */
    F(u, -1) = 0x78;
    if (p->type == 1 && ++HIGH_AIMS(o) >> 1) F(u, -1) = 0x60;       /* player in the air: higher, but not the first time (nor at 256, when the count wraps) */
}
static void jumper_jump_air(obj *o)   /* @b6:6B4B */
{
    o->vv += 0x2C;
    obj_add_speed(o);
    anim4_update(o);
    if (o->vv < 0) return;
    if (VARIANT(o) && ACTION(o) == 1 && (HITS(o) & 0xF0) == 0) { jumper_air_throw(o); return; }
    if (PV(o) >= 0x70) jumper_land(o);
}
static void jumper_jump_end(obj *o)   /* @b6:6BF1 */
{
    if (--TIMER(o)) return;
    ACTION(o) = 0; STEP(o) = 0;
    anim4_start(o, boss_anim_walk);
}
static void jumper_jump_fall(obj *o)   /* @b6:6C01 */
{
    o->vv += 0x2C;
    obj_add_speed(o);
    anim4_update(o);
    if (o->vv < 0 || PV(o) < 0x70) return;
    STEP(o) = 2;
    jumper_land(o);                                         /* step 3 */
}
static void jumper_jump(obj *o)   /* @b6:6B02 actions 1-3 */
{
    switch (STEP(o)) {
    case 0: jumper_jump_begin(o); break;
    case 1: jumper_jump_takeoff(o); break;
    case 2: jumper_jump_air(o); break;
    case 3: jumper_jump_end(o); break;
    case 4: jumper_jump_fall(o); break;
    }
}
static void jumper_fight(obj *o)   /* @b6:6891 state 2 */
{
    if (frame_count == 0) TIME(o)++;
    switch (ACTION(o)) {
    case -2: boss_explode(o); break;
    case -1: boss_explode_start(o); break;
    case 0: jumper_walk(o); break;
    case 1: case 2: case 3: jumper_jump(o); break;
    case 4: case 5: jumper_throw(o); break;
    }
    boss_place_parts(o);
}
static void jumper_update(obj *o)   /* @b6:670C */
{
    switch (STATE(o)) { case 0: boss_setup(o); break; case 1: boss_walk_in(o); break; case 2: jumper_fight(o); break; }
}

/* ============================================================ variant 1: the hovering launcher */
#define A_STEP(o)  F(o, 0x2A)               /* door A: right on the monitor, lets out foe $16 */
#define A_TIMER(o) F(o, 0x35)
#define A_PIC(o)   F(o, 0x19)
#define B_STEP(o)  F(o, 0x2B)               /* door B: left, foe $17 */
#define B_TIMER(o) F(o, 0x2D)
#define B_PIC(o)   F(o, 0x18)
static const u8 launch_b_codes[5] = { 0xB8, 0xBC, 0xC0, 0xC4, 0xC8 };      /* @b6:6DF4 closed ... open, part 3 */
static const u8 launch_a_codes[5] = { 0xCC, 0xD0, 0xD4, 0xD8, 0xDC };      /* @b6:6DF9 part 4 */
static const u8 launch_a_pauses[4] = { 0x1C, 0x16, 0x10, 0x0C };           /* @b6:6EA1 by DIP difficulty */
static const u8 launch_b_pauses[4] = { 0x24, 0x20, 0x1C, 0x16 };           /* @b6:6F7B */

static u8 launch_pause(const u8 *t) { return t[difficulty >> 1] - (better_weapon() ? 4 : 0); }     /* @b6:6EA5 */
static void launch_choose_target(obj *f)   /* @b6:6EEE */
{
    obj *t = players_active == 1 ? &player1 : &player2;
    if (players_active != 1 && players_active != 2) { target_toggle ^= 1; t = target_toggle ? &player2 : &player1; }
    *(obj **)&F(f, 9) = t;                                  /* the 16 bit word +9 */
}
static obj *launch_new_enemy(obj *o)   /* @b6:6EBD NULL: none of the 10 records is free */
{
    for (int i = 0; i < 10; i++) {
        obj *f = foe(i);
        if (f->status) continue;
        f->status = 1; f->step = 0;
        PH(f) = PH(o) - 36; PV(f) = PV(o) - 30;
        F(f, 0x2E) = 1;                                     /* one hit */
        launch_choose_target(f);
        return f;
    }
    return NULL;
}
static void launch_a_update(obj *o)   /* @b6:6E37 */
{
    obj *f;
    if (--A_TIMER(o)) return;
    switch (A_STEP(o)) {
    case 0:                                                 /* @b6:6E46 closed */
        A_PIC(o) = 0; A_STEP(o)++; A_TIMER(o) = 3;
        break;
    case 1:                                                 /* @b6:6E57 opens */
        PART(o, 4)->code = launch_a_codes[++A_PIC(o)];
        if (A_PIC(o) != 4) { A_TIMER(o) = 3; break; }
        if ((f = launch_new_enemy(o))) f->type = 0x16;
        A_TIMER(o) = 8; A_STEP(o)++;
        break;
    case 2:                                                 /* @b6:6E7F closes */
        PART(o, 4)->code = launch_a_codes[--A_PIC(o)];
        if (A_PIC(o)) { A_TIMER(o) = 3; break; }
        A_TIMER(o) = launch_pause(launch_a_pauses); A_STEP(o) = 0;
        break;
    }
}
static void launch_b_update(obj *o)   /* @b6:6F0F the same with part 3, foe $17 and its own pauses */
{
    obj *f;
    if (--B_TIMER(o)) return;
    switch (B_STEP(o)) {
    case 0:                                                 /* @b6:6F1E */
        B_PIC(o) = 0; B_STEP(o)++; B_TIMER(o) = 3;
        break;
    case 1:                                                 /* @b6:6F2F */
        PART(o, 3)->code = launch_b_codes[++B_PIC(o)];
        if (B_PIC(o) != 4) { B_TIMER(o) = 3; break; }
        if ((f = launch_new_enemy(o))) f->type = 0x17;
        B_TIMER(o) = 8; B_STEP(o)++;
        break;
    case 2:                                                 /* @b6:6F58 */
        PART(o, 3)->code = launch_b_codes[--B_PIC(o)];
        if (B_PIC(o)) { B_TIMER(o) = 3; break; }
        B_TIMER(o) = launch_pause(launch_b_pauses); B_STEP(o) = 0;
        break;
    }
}
static void dropper_drop(obj *o)   /* @b6:6E14 a ball every 16 frames */
{
    obj *u;
    if (--DODGES(o)) return;
    if (boss_throw(o, &u)) {
        PH(u) = PH(o) - 16; PV(u) = PV(o) + 32;
        u->type = 1; u->step = 4;                           /* A1BA: falls, then explodes on the ground */
    }
    DODGES(o) = 16;
}
static void dropper_action(obj *o)   /* @b6:6DFE */
{
    dropper_drop(o);
    launch_a_update(o);
    launch_b_update(o);
    if (TIME(o) >= 4) { SPEED_H(o, 0x30); obj_add_speed(o); }       /* after about 1024 frames it leaves slowly to the left (seen: 830 frames for the way) */
}
static void dropper_flutter(obj *o)   /* @b6:6DDC lower half */
{
    if (ACTION(o) < 0) return;
    bool a = frame_count & 4;
    o->code = a ? 0xE0 : 0xE8; PART(o, 2)->code = a ? 0xE4 : 0xEC;
}
static void dropper_setup(obj *o)   /* @b6:6D82 */
{
    boss_setup(o);
    BOX(o, 0) = 0x14; BOX(o, 1) = 0x29; BOX(o, 2) = 0x16; BOX(o, 3) = 0x2D;
    HITS(o) = 14 + difficulty;
    PV(o) = 0x20;
    anim4_start(o, dropper_anim);
}
static void dropper_move_in(obj *o)   /* @b6:6DA2 */
{
    boss_walk_in(o);
    if (STATE(o) != 2) return;
    A_STEP(o) = B_STEP(o) = 0;
    DODGES(o) = 1;
    A_TIMER(o) = 16; B_TIMER(o) = 48;
}
static void dropper_fight(obj *o)   /* @b6:6DC0 */
{
    dropper_flutter(o);
    if (frame_count == 0) TIME(o)++;
    switch (ACTION(o)) {
    case -2: boss_explode(o); break;
    case -1: boss_explode_start(o); break;
    case 0: dropper_action(o); break;
    }
    boss_place_parts(o);
}
static void dropper_update(obj *o)   /* @b6:6D64 */
{
    switch (STATE(o)) { case 0: dropper_setup(o); break; case 1: dropper_move_in(o); break; case 2: dropper_fight(o); break; }
    if (o->code == 0xC0) boss_set_color(o, o->attr | 0x20);         /* @b6:6D77 never: no animation gives part 1 this code */
    else boss_set_color(o, o->attr & 0x0F);                 /* undoes boss_flash */
}

/* ============================================================ the object as a whole */
static void boss_flash(obj *o)   /* @b6:6CE2 1-5 hits left: two palettes further in every frame */
{
    boss_set_color(o, HITS(o) != 0 && HITS(o) <= 5 ? o->attr + 0x20 : o->attr & 0x0F);
}
static void boss_update(void)   /* @b6:6684 called by foe_run_all (A3B0) in every frame */
{
    obj *o = &boss_obj;
    if (o->status == 0) return;
    boss_flash(o);
    boss_save_y(o);
    if (VARIANT(o) == 1) dropper_update(o); else jumper_update(o);
    boss_edge_check(o);
    if (CROSSED(o) >= 2 && PH(o) >= 8) boss_remove(o);      /* has left at the left edge */
}

/* ============================================================ foes $16 and $17: jet pack soldiers out of the launcher (table A4AC, records foe()) */
static const s16 lander_speeds[5] = { 0x100, 0x140, 0x180, 0x1C0, 0x200 };             /* @b6:6FF6 index difficulty / 2, 4 with a better weapon */

static void launch_explode_start(obj *f)   /* @b6:70B1 step -1 */
{
    anim1_start(f, launch_anim_explode);
    TIMER(f) = 32;
    f->step--;
}
static void launch_explode(obj *f) { anim1_update(f); if (--TIMER(f) == 0) f->status = 0; }        /* @b6:70BE step -2 */
static void lander_land(obj *f)   /* @b6:6FE9 */
{
    anim1_start(f, lander_anim_ground);
    TIMER(f) = 8;
    f->step++;
}
static void lander_begin(obj *f)   /* @b6:6F9E */
{
    anim1_start(f, lander_anim_fall);
    f->status = 0xC0;
    SPEED_V(f, -0x80); SPEED_H(f, 0);
    f->step++;
}
static void lander_fall(obj *f)   /* @b6:6FB5 */
{
    anim1_update(f);
    f->vv += 0x28;
    obj_add_speed(f);
    if (PV(f) < 0x70) return;
    f->vh = lander_speeds[better_weapon() ? 4 : difficulty >> 1];
    f->dir = 0x80;
    lander_land(f);
}
static void lander_settle(obj *f)   /* @b6:7000 vv keeps the speed of the fall for these 8 frames, but nobody adds it */
{
    if (--TIMER(f)) return;
    TIMER(f) = 0xC0;
    SPEED_V(f, 0);
    f->step++;
}
static void lander_run(obj *f) { anim1_update(f); obj_add_speed(f); }     /* @b6:7010 runs; foe_run_all frees it at the border */
static void lander_update(obj *f)   /* @b6:6F8A type $16, door A: drops to the ground and runs to the left */
{
    switch (f->step) {
    case -2: launch_explode(f); break;
    case -1: launch_explode_start(f); break;
    case 0: lander_begin(f); break;
    case 1: lander_fall(f); break;
    case 2: lander_settle(f); break;
    case 3: lander_run(f); break;
    }
}
static void diver_dir_next(obj *f) { if (++f->dir >= 0x85) f->dir--; }     /* @b6:7062 at most 4 = straight down */
static void diver_turn(obj *f)   /* @b6:7056 */
{
    diver_dir_next(f);
    obj_speed_dir16(f);
    obj_half_speed(f);
    TIMER(f) = 8;
}
static void diver_begin(obj *f)   /* @b6:702E */
{
    f->step++;
    f->dir = 0x80; f->status = 0xC0;                        /* direction 0 = left */
    PH(f) += 40;
    anim1_start(f, diver_anim_fly);
    obj_speed_dir16(f);
    obj_half_speed(f);
}
static void diver_fly(obj *f)   /* @b6:7048 */
{
    lander_run(f);
    if (PH(f) < 0xA0) return;
    f->step++;
    diver_turn(f);
}
static u8 diver_tile_at_player(obj *f)   /* @b6:710D kind of the tile at the feet, when the target is at the same height; else 0 */
{
    obj *t = *(obj **)&F(f, 9);
    if ((u8)(PV(f) - PV(t) + 16) > 0x20) return 0;
    u8 h = PH(f) + 16, v = PV(f) + 32;
    u16 row = (scroll_y_next + h) & 0x1F8;                  /* 9 bit sum: 64 rows of 8 pixels, the mask below keeps 32 */
    return k2_work[((row << 2) & 0x3FF) + (v >> 3)];
}
static void diver_dive(obj *f)   /* @b6:707A */
{
    lander_run(f);
    diver_tile_at_player(f);                                /* @b6:7080 the result is not used: rest of a removed feature */
    if (PV(f) > 0x71) {                                     /* @b6:7090 lands */
        SPEED_H(f, -0x100);                                 /* to the right */
        f->dir = 0;
        lander_land(f);
    } else if (--TIMER(f) == 0) diver_turn(f);
}
static void diver_roll(obj *f)   /* @b6:709A */
{
    lander_run(f);
    if ((frame_count & 1) || --TIMER(f)) return;            /* 192 * 2 frames */
    f->code = 0xB8;
    SPEED_V(f, -0x80);
}
static void diver_update(obj *f)   /* @b6:7016 type $17, door B: flies left, turns down, runs to the right */
{
    switch (f->step) {
    case -2: launch_explode(f); break;
    case -1: launch_explode_start(f); break;
    case 0: diver_begin(f); break;
    case 1: diver_fly(f); break;
    case 2: diver_dive(f); break;
    case 3: lander_settle(f); break;
    case 4: diver_roll(f); break;
    case 5: obj_add_speed(f); break;                        /* never set */
    }
}

/* ============================================================ title picture, drawn by 8465 */
extern u8 vram[0x8000];                                     /* CPU addresses $0000-$7FFF */
extern const u8 title_tiles_chip1[12 * 20], title_tiles_chip2[13 * 28];                /* @b6:75CF @b6:718B */
static void title_draw_block(u16 x, const u8 *u, u8 rows, u8 cols, u8 color)   /* @b6:7163 */
{
    for (; rows; rows--, x += cols * 0x20 + 1)              /* back over the row, one row further */
        for (u8 i = 0; i < cols; i++, x -= 0x20) { vram[x] = *u++; vram[x - 0x400] = color; }
}
static void title_draw_chip1(void) { title_draw_block(0x2400 + 0x2ED, title_tiles_chip1, 12, 20, 0xB8); }      /* @b6:7153 */
static void title_draw_tiles(void)   /* @b6:713F */
{
    title_draw_chip1();
    title_draw_block(0x4400 + 0x3A0, title_tiles_chip2, 13, 28, 0x58);
}
/* Data without code: title_tiles_gryzor (b6:72F7, no reader known), title_tiles_japan (b6:7463, title of the Japanese sets).
 * Demo input, pairs of input and frames, played by 87CF / 87F2: demo_input_p1 (b6:76BF), demo_input_p2 (b6:78BD); demo_input_unused1 (b6:7A9B) and demo_input_unused2 (b6:7CE1)
 * are the demos of stages 1 and 6 of the Japanese sets. Not reached: unused_make_type1 (b6:6F7F). */
