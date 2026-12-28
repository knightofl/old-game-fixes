/* Items and weapons: fixed ROM C000-CFFF. The loop over the 16 records is items_update (@BB82); it calls the update routine of the item kind (+$17)
 * for each record in every second frame, so "update" below means 2 frames.
 *
 *   kind +$17   sprite type +1   what it is, seen on the screen          code in the hand (+$21 of the holder)
 *     0           $0C            oil drum        (code at BC63-BF7C)       3
 *     3           $0E            rock                                      6
 *     4           $0D            cardboard box                             5
 *     5           $11            stick of dynamite                         4
 *     6           $0F            throwing knife                            1
 *     7           $10            baseball bat                              2
 *    14           $12            whip                                      7
 * Kinds 1, 2, 8-13 and 15 are props (lifts, doors, wall, traps, bullet) handled in bank 5. */
#include "dd.h"

enum { DRUM = 0, ROCK = 3, BOX = 4, DYNAMITE = 5, KNIFE = 6, BAT = 7, WHIP = 14 };

/* +$1B of an item; b7 is set by the first update in the state, after the set-up has run */
enum {
    HELD = 0,           /* follows the hand of the holder */
    EJECTED = 1,        /* knocked out of the hand, or a knife kicked out of the air */
    THROWN = 2,
    BURNING = 3,        /* dynamite; for a knife "fade away", which nothing ever sets */
    EXPLODING = 4,
    REST = 5,
    ROLLING = 6,        /* drum and rock roll, the box slides */
    REBOUND = 7,        /* thrown back from a wall */
    LANDING = 8,
    ON_BELT = 9,        /* conveyor of mission 2 */
    IN_GAP = 0x0A,      /* touched a gap (surface 4 or 7); has no landing, glides on where a floor lies below */
    FALLING = 0x0B,     /* rolled over an edge */
    SPLASH = 0x0C,      /* in the water: item_vanish */
    BOUNCE1 = 0x0D, BOUNCE2 = 0x0E, BOUNCE3 = 0x0F,
    BLINKING = 0x10,    /* dynamite in the hand of a player, about to explode */
    HIT_MARK = 0x11,    /* knife that has hit somebody (set @b5:6860) */
    REMOVED = 0x12,     /* set together with freeing the record, its routines never run */
    KICKED = 0x13       /* set by attack_kick_item (@97A4): drum, rock and box only */
};
#define INVISIBLE 0x7F
#define MIRRORED 0x80
enum { SURF_GAP = 4, SURF_WATER = 5, SURF_TRAPDOOR = 7, SURF_BELT = 9 };

typedef struct { s16 vx, vz; u16 gravity; } launch;         /* pixels per update, 8.8 fixed point */

/* collision interface of bank 4 (@b4:4000), RAM 0B31-0B53 */
extern u16 col_old_x, col_old_y, col_old_z, col_new_x, col_new_y, col_new_z, col_out_x, col_out_y, col_out_z;
extern u8 col_facing, col_probe[12];                        /* 0B3D; 0B3E: 4 probes, signed offsets X, Y, Z; all zero = unused */
extern u8 col_surface, col_blocked, col_floor;              /* 0B4A kind of box; 0B4B b0/b2 = an X side; 0B4D b7-b4 = stands on something */
extern u8 item5_free_n, item6_free_n;                       /* loose dynamite sticks and knives, enemies throw only while it is 0 */

extern obj *record_at(u16 address);                         /* the 16 bit pointer in +$1F as a C pointer */
extern void far_object_move_fe80(obj *it);                  /* motion by the mode in the low nibble of +0 */
extern void far_col_map_check(obj *it);
extern void item_vanish(obj *it);                           /* @BEC0: three pictures of type $16, then frees the record */
extern void item4_begin_slide(obj *it);                     /* @BFEB: mode 1, speed $10 */

/* ------------------------------------------------------------------------------------------------ shared helpers (inline in the ROM) */

/* mode 1: moves on the floor by angle (+$0D: $40 = +X, $C0 = -X) and speed (+$0E: 8 = 1 pixel per update) */
static void floor_motion(obj *it, u8 speed) { it->on = (it->on & 0xF0) | 1; it->speed = speed; }

/* One update of a pose list; time $FF = stay (the item lands long before 255 updates are over) */
static void pose_list(obj *it, const u8 *pose, const u8 *time)
{
    it->pose = pose[it->step];
    if (++it->timer >= time[it->step]) { it->timer = 0; it->step++; }
}

static void apply_facing(obj *it) { if (it->facing & 0x80) it->pose ^= MIRRORED; }

/* the body of the states REMOVED: never runs, item_check_belt_end frees the record in the update that sets the state */
static void removed(obj *it, u8 pose) { it->pose = pose; if (++it->timer >= 4) it->on = 0; }

/* A thrown drum, box or rock comes back from a wall 2 pixels per update slower, but not slower than 1 */
static void turn_back_slower(obj *it)                       /* rock @C2AA, box @BFF8 with the tail @C000 */
{
    bool to_left = it->vx < 0;
    s16 v = to_left ? -it->vx : it->vx;
    v -= 0x0200;
    if (v < 0) v = 0x0100;
    it->vx = to_left ? v : -v;
    it->facing ^= MIRRORED;
}

/* The Z speed at the contact is negative: turned round, less a loss. A slow item gets a negative speed again and goes to the next bounce at once. */
static void bounce(obj *it, s16 loss) { it->vz = -it->vz; it->vz -= loss; }

/* ------------------------------------------------------------------------------------------------ flights */

static const launch item_launch_tbl[18] = {                 /* @CDB0 */
    { 0x0200, 0x0600, 0x0080 },                             /* 0  drum, dynamite: ejected */
    { 0x0380, 0x0240, 0x0100 },                             /* 1  drum thrown */
    { 0x0400, 0x0600, 0x0080 },                             /* 2  not used */
    { 0x0200, 0x0600, 0x0080 },                             /* 3  box ejected */
    { 0x0380, 0x0200, 0x0100 },                             /* 4  box thrown */
    { 0x0800, 0x0200, 0x0100 },                             /* 5  not used */
    { 0x0200, 0x0600, 0x0100 },                             /* 6  rock ejected */
    { 0x0400, 0x0200, 0x0100 },                             /* 7  rock thrown */
    { 0x0200, 0x0600, 0x0080 },                             /* 8  not used */
    { 0x0200, 0x0600, 0x0080 },                             /* 9  knife ejected */
    { 0x0200, 0x0600, 0x0100 },                             /* A  knife back from a wall */
    { 0x0200, 0x0400, 0x0080 },                             /* B  bat ejected or back from a wall */
    { 0x0200, 0x0600, 0x0080 },                             /* C  not used */
    { 0x0600, 0x0600, 0x0100 },                             /* D  dynamite thrown */
    { 0x0200, 0x0400, 0x0080 },                             /* E  dynamite back from a wall */
    { 0x0200, 0x0600, 0x0080 },                             /* F  whip ejected or back from a wall */
    { 0x0000, 0x0000, 0x0100 },                             /* 10 straight fall */
    { 0x0400, 0x0000, 0x0100 },                             /* 11 pushed into a gap */
};

static void item_launch(obj *it, u8 entry)                  /* @CD7C */
{
    const launch *l = &item_launch_tbl[entry];
    it->vx = it->facing & 0x80 ? -l->vx : l->vx;
    it->vz = l->vz;
    it->gravity = l->gravity;                               /* taken from vz after every update */
    it->on = (it->on & 0xF0) | 2;                           /* mode 2 = ballistic */
}

/* ------------------------------------------------------------------------------------------------ motion and map */

/* Behind the item when it faces right: it stays on the belt until its rear has left it. The collision mirrors the
 * offset of an item that faces left, so there the probe lies ahead and the item is gone too early (bug). */
static const s8 item_belt_probe_dx[15] = {                  /* @CBB2, by kind */
    -32, 0, 0, -32, -32, -24, -24, -24, 0, 0, 0, 0, 0, 0, -24
};
static const u8 item_probes_dflt[12] = { 1, 0, 0 };         /* @CBA6: a single probe, 1 pixel ahead */

static void item_move(obj *it)                              /* @CB2A */
{
    u8 state = it->state & 0x7F;
    if (state == REST || state == HELD) return;

    col_old_x = it->x; col_old_y = it->y; col_old_z = it->z;
    far_object_move_fe80(it);                               /* @CB48 */
    col_new_x = it->x; col_new_y = it->y; col_new_z = it->z;
    col_facing = it->facing;

    for (int i = 0; i < 12; i++) col_probe[i] = item_probes_dflt[i];
    if (state == ON_BELT) {                                 /* @CB69 */
        col_probe[0] = (u8)item_belt_probe_dx[it->kind & 0x1F];
        for (int i = 1; i < 12; i++) col_probe[i] = 0;
    }
    far_col_map_check(it);                                  /* @CB90: pushes it out of walls and up on floors */
    it->x = col_out_x; it->y = col_out_y; it->z = col_out_z;
}

static bool on_floor(void) { return col_floor & 0xF0; }

static u8 angle_of_flight(const obj *it) { return it->vx >= 0 ? 0x40 : 0xC0; }

static void item_check_floor(obj *it)                       /* @CBE4 */
{
    u8 state = it->state & 0x7F, kind = it->kind & 0x3F;

    if (kind != DRUM && kind != BOX && kind != ROCK) {      /* small weapons land without a bounce */
        if (state != THROWN && state != REBOUND && state != FALLING && state != EJECTED) return;
        if (!on_floor()) return;                            /* @CC0A */
        if (state == FALLING) { it->state = REST; return; }
        it->state = LANDING;                                /* @CC21 */
        it->dir = angle_of_flight(it);
        return;
    }
    switch (state) {                                        /* @CC30 */
    case THROWN: case EJECTED: case REBOUND:
    case BOUNCE1: case BOUNCE2: case BOUNCE3: case FALLING: break;
    default: return;
    }
    if (!on_floor()) return;                                /* @CC53 */
    switch (state) {
    case FALLING: it->state = REST; break;                  /* @CC63 */
    case BOUNCE1: it->state = BOUNCE2; break;               /* @CC6E */
    case BOUNCE2: it->state = BOUNCE3; break;               /* @CC79 */
    case BOUNCE3: it->state = ROLLING; it->dir = angle_of_flight(it); break;    /* @CC84 */
    default:      it->state = BOUNCE1; break;               /* @CC94 */
    }
}

/* Not limited to moving states: a stick that burns, blinks in the hand or explodes and the hit mark of a knife are thrown back too (bug) */
static void item_check_wall(obj *it)                        /* @CC9A */
{
    u8 state = it->state & 0x7F;
    if (state == REBOUND || state == FALLING) return;
    if (!(col_blocked & 0x05)) return;                      /* only the two X sides */
    if ((it->kind & 0x3F) == KNIFE) sound(0x90);
    if (state == ROLLING || state == KICKED) {              /* @CCC0 */
        it->state = ROLLING;                                /* set up again: normal speed */
        it->dir = -it->dir;                                 /* $40 <-> $C0 */
        it->facing ^= MIRRORED;
    } else
        it->state = REBOUND;                                /* @CCCA: its set-up turns the item */
}

static void item_check_belt(obj *it)                        /* @CCDC */
{
    u8 state = it->state & 0x7F;
    if (state == ON_BELT || state == REMOVED) return;
    if (col_surface == SURF_BELT) it->state = ON_BELT;
}

/* Surface 4: the shaft behind the conveyor in mission 2, two strips at the bridge of mission 3. Surface 7: the trap door in front of the throne in mission 4,
 * open whenever lift enemies of mission 2 have left $B3 in RAM 0AF8. */
static void item_check_belt_end(obj *it)                    /* @CCF6 */
{
    u8 state = it->state & 0x7F;
    if (state == IN_GAP || state == REMOVED) return;
    if (col_surface != SURF_GAP && col_surface != SURF_TRAPDOOR) return;
    it->state = IN_GAP;                                     /* @CD0E */
    if (mission == 1) {
        it->state = REMOVED;
        it->on = 0;                                         /* @CD1E: gone at once; item5_free_n and item6_free_n are not corrected (bug) */
    }
}

/* REST stands in the list of the ROM too, but item_next_state never comes here with it */
static void item_check_drop(obj *it)                        /* @CD21 */
{
    u8 state = it->state & 0x7F;
    if (state != REST && state != ROLLING && state != KICKED && state != LANDING) return;
    if (on_floor()) return;                                 /* @CD48 */
    it->state = FALLING;
    it->x += it->dir & 0x80 ? -16 : 16;                     /* @CD54: clear of the edge */
}

static void item_check_destroy(obj *it)                     /* @CD61 */
{
    if ((it->state & 0x7F) == SPLASH || col_surface != SURF_WATER) return;
    it->state = SPLASH;                                     /* @CD71 */
    sound(0x8C);
}

/* The order matters: a later test overrules the state chosen by an earlier one */
static void item_next_state(obj *it)                        /* @CBC1 */
{
    u8 state = it->state & 0x7F;
    if (state == HELD || state == REST) return;
    item_check_floor(it);
    item_check_wall(it);
    item_check_belt(it);
    item_check_belt_end(it);
    item_check_drop(it);
    item_check_destroy(it);
}

/* ------------------------------------------------------------------------------------------------ an item in the hand */

typedef struct { u8 pose; s8 dx, dz; } hand;                /* one column of a hand position table */
typedef struct { const u8 *positions, *column; u8 stride; } holder_tables;
/* By holder type 0-$23, from three tables of the ROM: hold_pose_tbls (@CED5), hold_column_tbls (@CF41), hold_pose_stride (@CF1D):
 *   0, 1, 3   hold_pos_0          21 bytes per pose = drum, rock, box, knife, bat, dynamite, whip
 *   4-7       held_item_pos_type4  9 bytes          = drum, rock, box; the table begins with pose $47
 *   8, $22    held_item_pos_type8  9 bytes          = knife, bat, dynamite
 *   9, $23    held_item_pos_type9 18 bytes          = drum, rock, box, knife, bat, dynamite
 *   $0A       held_item_pos_type10 3 bytes          = whip
 * other types carry nothing (null pointer). column: byte offset of the column by item kind 0-14. */
extern const holder_tables holder_table(u8 type);

static void item_follow_holder(obj *it)                     /* @CE38 */
{
    const obj *h = record_at(it->holder);
    u8 type = h->type & 0x3F, pose = h->pose & 0x7F;
    holder_tables t = holder_table(type);

    if (type >= 4 && type < 8) pose -= 0x47;                /* @CE68 */
    const hand *p = (const hand *)(t.positions + pose * t.stride + t.column[it->kind & 0x1F]);

    it->pose = p->pose;
    it->x = h->x + (s16)(s8)(it->facing & 0x80 ? -p->dx : p->dx);
    it->z = h->z + p->dz;
    it->y = h->y;                                           /* drawn at the depth of the holder */

    /* Enemies that throw keep knife and dynamite out of sight until the throw, poses $30 and $31. The type is compared with its high bits here. */
    bool hides = h->type == 3 || (h->type >= 8 && h->type < 0x0B) || h->type >= 0x22;                   /* @CEA2 */
    u8 kind = it->kind & 0x1F;
    if (hides && (kind == KNIFE || kind == DYNAMITE)) {
        u8 hp = h->pose & 0x7F;
        if (hp != 0x30 && hp != 0x31) it->pose = INVISIBLE; /* @CECD */
    }
}

/* ------------------------------------------------------------------------------------------------ kind 4: cardboard box */

/* Set-ups of the box, called by item4_state_begin (@BF8D) through its table at BFA7; states 0-7 are at BFCF-C028 */
static void item4_init_land(obj *it)      { item4_begin_slide(it); }                    /* @C029 */
static void item4_init_belt(obj *it)      { floor_motion(it, 4); it->dir = 0x40; }      /* @C02D: 1/4 pixel per frame, the belt moves people 1 */
static void item4_init_belt_end(obj *it)  { item_launch(it, 0x11); }                    /* @C03E */
static void item4_init_fall(obj *it)      { item_launch(it, 0x10); }                    /* @C044 */
static void item4_init_bounce1(obj *it)   { sound(0x8A); bounce(it, 0x0600); }          /* @C04A */
static void item4_init_bounce2(obj *it)   { bounce(it, 0x0200); }                       /* @C05F */
static void item4_init_bounce3(obj *it)   { bounce(it, 0x0200); }                       /* @C06F */
static void item4_init_removed(obj *it)   { item_launch(it, 0x11); }                    /* @C07F: never runs */
static void item4_init_fast_slide(obj *it){ floor_motion(it, 0x30); }                   /* @C085: angle set by the kick */

static void item4_slide(obj *it)                            /* @C129 */
{
    if (it->speed && (frame_count & 4)) it->speed -= 2;
    it->pose = 0;
    if (++it->timer >= 16) it->state = REST;                /* stops after 32 frames even if it still moves */
}

static void item4_land(obj *it)                             /* @C178: nothing leads to state 8, boxes bounce */
{
    static const u8 pose[3] = { 0x82, 0x83, 0x84 };         /* @C1A0 */
    it->pose = pose[it->step];
    if (++it->timer < 4) return;
    it->timer = 0;
    if (++it->step >= 3) it->state = REST;
}

static void item4_animate(obj *it)                          /* @C092, table at C0A9 */
{
    static const u8 stay[2] = { 0xFF, 0xFF }, up[2] = { 1, 1 };
    static const u8 back_pose[4] = { 2, 3, 4, 4 }, back_time[4] = { 4, 4, 0xFF, 0xFF };     /* @C170 @C174 */
    static const u8 b1[2] = { 3, 3 }, b2[2] = { 2, 2 }, b3[2] = { 0, 0 };                   /* @C1D0 @C1F7 @C21E */
    switch (it->state & 0x7F) {
    case HELD:     item_follow_holder(it); break;
    case EJECTED:                                           /* @C0D6 */
    case THROWN:   pose_list(it, up, stay); break;          /* @C0FD */
    case REST:     it->pose = 0; break;                     /* @C124 */
    case ROLLING:
    case KICKED:   item4_slide(it); break;
    case REBOUND:  pose_list(it, back_pose, back_time); break;                              /* @C14D */
    case LANDING:  item4_land(it); break;
    case ON_BELT:
    case IN_GAP:   it->pose = 0; break;                     /* @C1A3 */
    case FALLING:  it->pose = 0; break;                     /* @C1A8 */
    case SPLASH:   item_vanish(it); break;
    case BOUNCE1:  pose_list(it, b1, stay); break;          /* @C1AD */
    case BOUNCE2:  pose_list(it, b2, stay); break;          /* @C1D4 */
    case BOUNCE3:  pose_list(it, b3, stay); break;          /* @C1FB */
    case REMOVED:  removed(it, 0); break;                   /* @C222: never runs */
    default:       break;                                   /* @C0D1: 3, 4, $10, $11 */
    }
    apply_facing(it);
}

/* ------------------------------------------------------------------------------------------------ kind 3: rock */

static void item3_state_init(obj *it)                       /* @C243, table at C25D */
{
    if (it->state & 0x80) return;                           /* the same in all kinds: only once per state */
    u8 state = it->state;
    it->state |= 0x80;
    switch (state) {
    case HELD: case REST: case LANDING: case SPLASH:
                   floor_motion(it, 0); break;              /* @C286 */
    case EJECTED:  item_launch(it, 6); break;               /* @C291 */
    case THROWN:   item_launch(it, 7); break;               /* @C297 */
    case ROLLING:  floor_motion(it, 0x18); break;           /* @C29D: 3 pixels per update */
    case REBOUND:  turn_back_slower(it); break;             /* @C2AA */
    case ON_BELT:  floor_motion(it, 4); it->dir = 0x40; break;      /* @C2DB */
    case IN_GAP:   item_launch(it, 0x11); break;            /* @C2EC */
    case FALLING:  item_launch(it, 0x10); break;            /* @C2F2 */
    case BOUNCE1:  sound(0x85); bounce(it, 0x0800); break;  /* @C2F8 */
    case BOUNCE2:  bounce(it, 0x0200); break;               /* @C30D */
    case BOUNCE3:  bounce(it, 0x0200); break;               /* @C31D */
    case KICKED:   floor_motion(it, 0x30); break;           /* @C32D */
    default:       break;                                   /* 3, 4: @C285; $10-$12 have a null pointer in the table, never set for a rock */
    }
    it->timer = it->step = 0;
}

static void item3_roll(obj *it)                             /* @C3D1 */
{
    static const u8 pose[3] = { 0, 1, 2 };                  /* @C409 */
    if (it->speed && (frame_count & 4)) it->speed -= 2;
    it->pose = pose[it->step];
    if (++it->timer < 4) return;
    it->timer = 0;
    if (++it->step >= 3) it->state = REST;                  /* 24 frames in all */
}

static void item3_animate(obj *it)                          /* @C33A, table at C351 */
{
    static const u8 stay[2] = { 0xFF, 0xFF }, still[2] = { 4, 4 }, spin[2] = { 1, 1 };
    static const u8 b1_pose[3] = { 4, 1, 1 }, b1_time[3] = { 4, 0xFF, 0xFF };               /* @C472 @C475 */
    switch (it->state & 0x7F) {
    case HELD:     item_follow_holder(it); break;           /* @C37A */
    case EJECTED:  pose_list(it, still, stay); break;       /* @C37E */
    case THROWN:   pose_list(it, still, stay); break;       /* @C3A5 */
    case REST:     it->pose = 4; break;                     /* @C3CC */
    case ROLLING:
    case KICKED:   item3_roll(it); break;
    case REBOUND:  pose_list(it, still, stay); break;       /* @C40C */
    case LANDING:  it->state = ROLLING; break;              /* @C433: nothing leads to state 8 */
    case ON_BELT:
    case IN_GAP:   it->pose = 4; break;                     /* @C439 */
    case FALLING:                                           /* @C43E: a rock that rolls over an edge is gone after 8 frames (bug) */
        it->pose = 4;
        if (++it->timer >= 4) it->on = 0;
        break;
    case SPLASH:   item_vanish(it); break;
    case BOUNCE1:  pose_list(it, b1_pose, b1_time); break;  /* @C44F */
    case BOUNCE2:  pose_list(it, spin, stay); break;        /* @C478 */
    case BOUNCE3:  pose_list(it, spin, stay); break;        /* @C49F */
    default:       break;                                   /* 3, 4: @C379 */
    }
    apply_facing(it);
}

static void item3_update(obj *it)                           /* @C233 */
{
    item3_state_init(it);
    item_move(it);
    item3_animate(it);
    item_next_state(it);
}

/* ------------------------------------------------------------------------------------------------ kind 6: knife */

static void item6_state_init(obj *it)                       /* @C4D6, table at C4F0 */
{
    if (it->state & 0x80) return;
    u8 state = it->state;
    it->state |= 0x80;
    switch (state) {
    case HELD: case BURNING: case REST: case LANDING: case SPLASH: case HIT_MARK:
                   floor_motion(it, 0); break;              /* @C517 */
    case EJECTED:  item_launch(it, 9); break;               /* @C522 */
    case THROWN:                                            /* @C528: a straight line, 8 pixels per update, no gravity */
        floor_motion(it, 0x40);                             /* the angle was set by the thrower */
        it->z -= 16;
        break;
    case REBOUND:  it->facing ^= MIRRORED; item_launch(it, 0x0A); break;    /* @C53C */
    case ON_BELT:  floor_motion(it, 4); it->dir = 0x40; break;              /* @C548 */
    case IN_GAP:   item_launch(it, 0x11); break;            /* @C559 */
    case FALLING:  item_launch(it, 0x10); break;            /* @C55F */
    case REMOVED:  item_launch(it, 0x11); break;            /* @C565: never runs */
    default:       break;                                   /* @C516 */
    }
    it->timer = it->step = 0;
}

static void item6_throw(obj *it)                            /* @C5DC: spins, a full turn in 8 updates */
{
    static const u8 pose[8] = { 0x92, 0x91, 0x95, 0x94, 0x14, 0x11, 0x12, 0x93 };           /* @C602 */
    it->pose = pose[it->step];
    if (++it->timer < 1) return;
    it->timer = 0;
    if (++it->step >= 8) it->step = 0;
}

static void item6_expire(obj *it)                           /* @C60A: blinks and goes; no code sets state 3 for a knife */
{
    it->pose = it->step & 1 ? INVISIBLE : 0x11;
    if (++it->timer < 2) return;
    it->timer = 0;
    if (++it->step == 16) { it->on = 0; item6_free_n--; }
}

static void item6_hit_effect(obj *it)                       /* @C673 */
{
    it->type = 0x20;                                        /* the burst of a hit instead of the knife */
    it->pose = 2;
    if (++it->timer >= 4) { it->on = 0; item6_free_n--; }
}

static void item6_animate(obj *it)                          /* @C56B, table at C582 */
{
    static const u8 tumble[6] = { 0x92, 0x93, 0x12, 0x15, 0x14, 0x14 }, time[6] = { 4, 4, 4, 4, 0xFF, 0xFF };      /* @C5D0 @C5D6 @C65C @C662 */
    switch (it->state & 0x7F) {
    case HELD:     item_follow_holder(it); break;           /* @C5A9 */
    case EJECTED:  pose_list(it, tumble, time); break;      /* @C5AD */
    case THROWN:   item6_throw(it); break;
    case BURNING:  item6_expire(it); break;
    case REST:     it->pose = 0x91; break;                  /* @C634 */
    case REBOUND:  pose_list(it, tumble, time); break;      /* @C639 */
    case LANDING:  it->state = REST; break;                 /* @C668 */
    case ON_BELT: case IN_GAP:
    case FALLING:  it->pose = 0x91; break;                  /* @C66E */
    case SPLASH:   item_vanish(it); break;
    case HIT_MARK: item6_hit_effect(it); break;
    case REMOVED:  removed(it, 0x91); break;                /* @C68B: never runs */
    default:       break;                                   /* @C5A8 */
    }
    apply_facing(it);
}

static void item6_update(obj *it)                           /* @C4C6 */
{
    item6_state_init(it);
    item_move(it);
    item6_animate(it);
    item_next_state(it);
}

/* ------------------------------------------------------------------------------------------------ kind 7: baseball bat */

static void item7_state_init(obj *it)                       /* @C6AC, table at C6C6 */
{
    if (it->state & 0x80) return;
    u8 state = it->state;
    it->state |= 0x80;
    switch (state) {
    case HELD: case REST: case LANDING: case SPLASH:
                   floor_motion(it, 0); break;              /* @C6ED */
    case EJECTED:  item_launch(it, 0x0B); break;            /* @C6F8 */
    case REBOUND:  it->facing ^= MIRRORED; item_launch(it, 0x0B); break;    /* @C6FE */
    case ON_BELT:  floor_motion(it, 4); it->dir = 0x40; break;              /* @C70A */
    case IN_GAP:   item_launch(it, 0x11); break;            /* @C71B */
    case FALLING:  item_launch(it, 0x10); break;            /* @C721 */
    case REMOVED:  item_launch(it, 0x11); break;            /* @C727: never runs */
    default:       break;                                   /* @C6EC: a bat is not thrown */
    }
    it->timer = it->step = 0;
}

static void item7_animate(obj *it)                          /* @C72D, table at C744 */
{
    static const u8 pose[4] = { 0x0D, 0x0E, 0x0F, 0x0F }, time[4] = { 2, 2, 0xFF, 0xFF };   /* @C792 @C796 */
    switch (it->state & 0x7F) {
    case HELD:     item_follow_holder(it); break;           /* @C76B */
    case EJECTED:                                           /* @C76F */
    case REBOUND:  pose_list(it, pose, time); break;        /* @C79F */
    case REST:     it->pose = 0x8A; break;                  /* @C79A */
    case LANDING:  it->state = REST; break;                 /* @C7A3 */
    case ON_BELT: case IN_GAP:
    case FALLING:  it->pose = 0x8A; break;                  /* @C7A9 */
    case SPLASH:   item_vanish(it); break;
    case REMOVED:  removed(it, 0x8A); break;                /* @C7AE: never runs */
    default:       break;                                   /* @C76A */
    }
    apply_facing(it);
}

static void item7_update(obj *it)                           /* @C69C */
{
    item7_state_init(it);
    item_move(it);
    item7_animate(it);
    item_next_state(it);
}

/* ------------------------------------------------------------------------------------------------ kind 5: dynamite */

static void item5_state_init(obj *it)                       /* @C7D2, table at C7EC */
{
    if (it->state & 0x80) return;
    u8 state = it->state;
    it->state |= 0x80;
    switch (state) {
    case HELD: case BURNING: case REST: case LANDING: case SPLASH: case BLINKING:
                    floor_motion(it, 0); break;             /* @C813 */
    case EJECTED:   item_launch(it, 0); break;              /* @C81E */
    case THROWN:    item_launch(it, 0x0D); break;           /* @C824 */
    case EXPLODING: sound(0x93); floor_motion(it, 0); break;                /* @C82A */
    case REBOUND:   it->facing ^= MIRRORED; item_launch(it, 0x0E); break;   /* @C833 */
    case ON_BELT:   floor_motion(it, 4); it->dir = 0x40; break;             /* @C83F */
    case IN_GAP:    item_launch(it, 0x11); break;           /* @C850 */
    case FALLING:   item_launch(it, 0x10); break;           /* @C856 */
    case REMOVED:   item_launch(it, 0x11); break;           /* @C85C: never runs */
    default:        break;                                  /* 6, $11: @C812; $0D-$0F have a null pointer, never set for dynamite */
    }
    it->timer = it->step = 0;
}

/* In the hand of a player it is quiet for 32 updates, blinks for 24 more and explodes: 112 frames. An enemy can carry it for ever. */
static void item5_held(obj *it)                             /* @C8A0 */
{
    item_follow_holder(it);
    if (record_at(it->holder)->type >= 2) return;
    if ((it->state & 0x7F) != BLINKING) {
        if (++it->timer < 32) return;
        it->state = BLINKING;                               /* @C8C0: b7 clear, the set-up of the next update clears step and timer */
    }
    if (it->step & 1) it->pose = INVISIBLE;                 /* @C8CC */
    if (++it->timer < 1) return;
    it->timer = 0;
    if (++it->step >= 24) it->state = EXPLODING;            /* @C8E7 */
}

static void item5_burn(obj *it)                             /* @C957 */
{
    it->pose = it->step & 1 ? 0x17 : 0x16;
    if (++it->timer < 2) return;
    it->timer = 0;
    if (++it->step == 10) it->state = EXPLODING;            /* 40 frames */
}

static void item5_explode(obj *it)                          /* @C981: while it runs b0:7B89 hits everybody near with damage $20 */
{
    it->pose = 0x1A + it->step;
    if (++it->timer < 2) return;
    it->timer = 0;
    if (++it->step >= 5) { it->on = 0; item5_free_n--; }    /* 20 frames */
}

static void item5_animate(obj *it)                          /* @C862, table at C879 */
{
    static const u8 back[9]  = { 0x11, 0x92, 0x13, 0x12, 0x91, 0x15, 0x14, 0x95, 0x95 };    /* @C910 @C9CD: tumbles against the direction of view */
    static const u8 ahead[9] = { 0x91, 0x12, 0x93, 0x92, 0x11, 0x95, 0x94, 0x15, 0x15 };    /* @C945: the same, mirrored */
    static const u8 time[9]  = { 2, 2, 2, 2, 2, 2, 2, 0xFF, 0xFF };                         /* @C919 @C94E @C9D6 */
    switch (it->state & 0x7F) {
    case HELD:
    case BLINKING:  item5_held(it); break;
    case EJECTED:   pose_list(it, back, time); break;       /* @C8ED */
    case THROWN:    pose_list(it, ahead, time); break;      /* @C922 */
    case BURNING:   item5_burn(it); break;
    case EXPLODING: item5_explode(it); break;
    case REST:      it->pose = 0x16; break;                 /* @C9A5 */
    case REBOUND:   pose_list(it, back, time); break;       /* @C9AA */
    case LANDING:   it->state = REST; break;                /* @C9DF */
    case ON_BELT: case IN_GAP:
    case FALLING:   it->pose = 0x16; break;                 /* @C9E5 */
    case SPLASH:    item_vanish(it); break;                 /* does not count item5_free_n down (bug) */
    case REMOVED:   removed(it, 0x16); break;               /* @C9EA: never runs */
    default:        break;                                  /* @C89F */
    }
    apply_facing(it);
}

static void item5_fuse(obj *it)                             /* @CE1C: nobody touches it for 32 updates: it burns */
{
    if ((it->state & 0x7F) != REST) return;
    if (++it->timer >= 32) it->state = BURNING;
}

static void item5_update(obj *it)                           /* @C7BF */
{
    item5_state_init(it);
    item_move(it);
    item5_animate(it);
    item_next_state(it);
    item5_fuse(it);
}

/* ------------------------------------------------------------------------------------------------ kind 14: whip */

static void item14_state_init(obj *it)                      /* @CA0B, table at CA25 */
{
    if (it->state & 0x80) return;
    u8 state = it->state;
    it->state |= 0x80;
    switch (state) {
    case HELD: case REST: case SPLASH:
                   floor_motion(it, 0); break;              /* @CA4C */
    case EJECTED:  item_launch(it, 0x0F); break;            /* @CA57 */
    case REBOUND:  it->facing ^= MIRRORED; item_launch(it, 0x0F); break;    /* @CA5D */
    case LANDING:  floor_motion(it, 0); it->state = REST; break;            /* @CA69: b7 clear, so REST is set up once more */
    case ON_BELT:  floor_motion(it, 4); it->dir = 0x40; break;              /* @CA72 */
    case IN_GAP:   item_launch(it, 0x11); break;            /* @CA83 */
    case FALLING:  item_launch(it, 0x10); break;            /* @CA89 */
    case REMOVED:  item_launch(it, 0x11); break;            /* @CA8F: never runs */
    default:       break;                                   /* @CA4B */
    }
    it->timer = it->step = 0;
}

static void item14_animate(obj *it)                         /* @CA95, table at CAAC */
{
    static const u8 pose[3] = { 0x16, 0x16, 0x16 }, time[3] = { 4, 0xFF, 0xFF };            /* @CAFA @CAFD */
    switch (it->state & 0x7F) {
    case HELD:     item_follow_holder(it); break;           /* @CAD3; pose $13 is the one that strikes (b0:7C19) */
    case EJECTED:                                           /* @CAD7 */
    case REBOUND:  pose_list(it, pose, time); break;        /* @CB05 */
    case REST:     it->pose = 0x16; break;                  /* @CB00 */
    case LANDING:  it->state = REST; break;                 /* @CB09: not reached, the set-up has left the state already */
    case ON_BELT:
    case IN_GAP:   it->pose = 0x16; break;                  /* @CB0F */
    case FALLING:  it->pose = 0x0B; break;                  /* @CB14 */
    case SPLASH:   item_vanish(it); break;
    case REMOVED:  removed(it, 0x0B); break;                /* @CB19: never runs */
    default:       break;                                   /* @CAD2 */
    }
    apply_facing(it);
}

static void item14_update(obj *it)                          /* @C9FB */
{
    item14_state_init(it);
    item_move(it);
    item14_animate(it);
    item_next_state(it);
}
