/* Bank 0, $5835-$7FFF: enemies behind walls, the enemy lift, enemy scripts, item placing, energy, hit tests.
 *
 * Order in one pass of the main loop: hits_check -> players -> enemies (each: damage_apply, then its state) -> enemies_spawn -> ... -> mission events
 * (wall_holes_draw, wall_event, lift_event). hits_check only stores what happened in the victim, damage_apply carries it out later.
 *
 * mission is 0-3. All missions share one x axis: mission 0 begins at x $0000, mission 1 near $0500, mission 2 near $0900, mission 3 near $1700.
 * Coordinates: x across, y depth, z height. "wild read" = the original reads outside of its tables, see analysis/bugs/b0b.md. */
#include "dd.h"
#define random rom_random                                           /* the C library has a function of this name */

enum { WALK = 0, KNOCKED = 1, REELING = 2, DAZED = 3, LYING = 5, HOLDING = 6, ATTACK = 7, HOLD_ATTACK = 8, HOLD_BEHIND = 9, HELD = 0x0A, HIDDEN = 0x0C };
enum { ACTIVE = 0x80, IN_PLAY = 0x40, WAITING = 0x10 };
enum { DRUM = 0, ROCK = 3, BOX = 4, DYNAMITE = 5, KNIFE = 6, BAT = 7, STATUE = 9, BLOCK = 11, WHIP = 14, BULLET = 15 };
enum { INVISIBLE = 0x7F };

typedef struct { u16 x, y, z; } point;

extern u8 random(void);
extern obj *enemy_record(int i), *item_record(int i);               /* $045E + i * $55, $075B + i * $21 */
extern obj *rec(u16 address);                                       /* record at a CPU address */
extern u16 addr(const void *p);                                     /* and back */
extern u8 peek(u16 address);
extern u16 peekw(u16 address);                                      /* high byte first */
extern void sound_play(u8 command), score_add(u8 entry, obj *player);
extern void palette_queue_add(const u16 *colours, u8 count, u8 row, u8 colour);
extern u16 *far_bg_vram_address(u16 x, u16 y);

static u16 distance(u16 a, u16 b) { s16 d = (s16)(a - b); return d < 0 ? -d : d; }
static u8 pose_of(const obj *o)   { return o->pose & 0x7F; }        /* without the facing bit */
static bool in_play(const obj *o) { return (o->on & 0xC0) == (ACTIVE | IN_PLAY); }

/* ------------------------------------------------------------------ data of the background gate b, used by gate_draw (b0:5684) */
/* @b0:5835 @b0:5853 @b0:5871 gate_b_frame0-2: 3 x 5 background tiles each, closed, half open, open */

/* ------------------------------------------------------------------ walls */
extern u8 wall_break_req[2];        /* $0E13 b7 request, b6 breaking (bank 5 sets it), b2-0 wall number */
extern u8 wall_broken;              /* $0E15 mission 0: b1 = wall 1; mission 3: b0-b3 = walls 2-5 */
extern u8 wall_enemies_counted, wall_pick_done, wall_delay1, wall_delay2;
extern u8 hole_index, hole_mask;
extern struct { u8 done, f1, zero, count; const point *pos; } wall_rec[2];   /* $0A98 $0A9E; only b7 of done is ever read */
obj *enemy_find_free(void);
u8 enemy_energy(u8 type);
void object_reset(obj *x);

static const point wall0_enemy_pos = { 0x0258, 0x014C, 0x0170 };    /* @b0:598C never used, wall 0 is not started by anybody */
static const point wall1_enemy_pos = { 0x02E8, 0x0140, 0x0100 };    /* @b0:5995 */
static const point wall_enemy_pos_tbl[6] = {                        /* @b0:5AFB by wall; 0 and 1 share the entry of wall 2 */
    { 0x1938, 0x58, 0x100 }, { 0x1938, 0x58, 0x100 }, { 0x1938, 0x58, 0x100 }, { 0x1968, 0x58, 0x100 }, { 0x1998, 0x58, 0x100 }, { 0x19C8, 0x58, 0x100 } };

/* the enemy who comes out of the hole; enemy_count is not touched, wall_event has done that */
static void wall_enemy_create(const point *pos, obj *x)   /* @b0:599E */
{
    x->on = ACTIVE | IN_PLAY | 1;
    x->type = mission == 0 ? 4 : 7;
    x->kind = x->type - 2;
    x->state = 0x17;                                                /* poses $20/$21 for 32 calls, then idle */
    x->facing = 0;
    x->x = pos->x; x->y = pos->y; x->z = pos->z;
    x->xf = x->yf = x->zf = 0;
    x->energy = enemy_energy(x->type);
    object_reset(x);
    F(x, 0x45) = 0;                                                 /* not camera relative */
}

/* player closer than 40 pixels in x, and a free record; depth and state of the player do not matter */
static obj *wall_player_near(const obj *player, const point *pos)   /* @b0:5907 */
{
    if (distance(player->x, pos->x) >= 0x28) return NULL;
    return enemy_find_free();
}

static void wall_break_start(u8 wall, obj *enemy)   /* @b0:5935 */
{
    const point *pos = wall ? &wall1_enemy_pos : &wall0_enemy_pos;
    wall_break_req[wall] = (wall & 1) | 0x80;                       /* served by b5:5880 */
    if (!(wall_rec[wall].done & 0x80)) wall_enemy_create(pos, enemy);
    wall_rec[wall].done = 0x80; wall_rec[wall].f1 = 0;
    wall_rec[wall].zero = 0; wall_rec[wall].count = 1;              /* count from the ROM; above 1 would set b5 of done @b0:5976 */
    wall_rec[wall].pos = pos;
}

static void wall_event_m0(u8 wall)   /* @b0:58EA */
{
    obj *free_record;
    if ((free_record = wall_player_near(&player1, &wall1_enemy_pos)) || (free_record = wall_player_near(&player2, &wall1_enemy_pos)))
        wall_break_start(wall, free_record);
}

/* mission 3: two different walls of 2-5, as soon as the camera comes near */
static void walls_pick_m3(void)   /* @b0:59DD */
{
    static const u8 wall_pairs[8][2] = { { 3, 2 }, { 4, 2 }, { 5, 2 }, { 3, 4 }, { 4, 3 }, { 3, 5 }, { 2, 4 }, { 5, 3 } };       /* @b0:5A17 */
    static const u8 wall_pair_weights[32] = { 0,0,0,0,0, 1,1,1,1,1,1,1, 2,2,2,2,2, 3, 4,4,4,4, 5,5,5, 6,6, 7,7,7,7,7 };          /* @b0:5A27 */
    if ((wall_pick_done & 0x80) || cam_x < 0x18C0) return;
    const u8 *pair = wall_pairs[wall_pair_weights[random() & 31]];
    wall_break_req[0] = pair[0]; wall_delay1 = 0;                   /* no b7 yet: chosen, not requested */
    wall_break_req[1] = pair[1]; wall_delay2 = 0x80;
    wall_pick_done |= 0x80;
}

/* wall_start_1 @b0:5A91 and wall_start_2 @b0:5ABB are the same code for slot 0 and 1 */
static void wall_start(int slot, u8 *delay)
{
    if (*delay) { --*delay; return; }
    obj *x = enemy_find_free();
    if (!x) return;                                                 /* next pass again */
    wall_enemy_create(&wall_enemy_pos_tbl[wall_break_req[slot] & 7], x);
    wall_break_req[slot] |= 0x80;
}

static void walls_run_m3(void)   /* @b0:5A47 */
{
    static const u8 wall_bits[6] = { 0, 0, 1, 2, 4, 8 };            /* @b0:5A8B */
    if (!(wall_pick_done & 0x80)) return;
    if (!(wall_broken & wall_bits[wall_break_req[0] & 7]) && !(wall_break_req[0] & 0xC0)) wall_start(0, &wall_delay1);
    if (!(wall_broken & wall_bits[wall_break_req[1] & 7]) && !(wall_break_req[1] & 0xC0)) wall_start(1, &wall_delay2);
}

/* every pass in missions 0 and 3 */
void wall_event(void)   /* @b0:588F */
{
    if (!(wall_enemies_counted & 0x80)) {                           /* count them before they exist, or the area would be over too early */
        if (mission == 0 && area_no == 1) enemy_count += 1;
        else if (mission == 3 && area_no == 0) enemy_count += 2;
        else return;
        wall_enemies_counted |= 0x80;
    }
    if (mission == 0) {                                             /* @b0:58C0 */
        if (!(wall_broken & 2) && (wall_break_req[1] & 0x41) != 0x41) wall_event_m0(1);
    } else if (mission == 3) {
        walls_pick_m3();
        walls_run_m3();
    }
}

/* first unused record of the enemies 0-7; the ninth is for the boss */
obj *enemy_find_free(void)   /* @b0:5AE5 */
{
    for (int i = 0; i < 8; i++) if (!(enemy_record(i)->on & ACTIVE)) return enemy_record(i);
    return NULL;
}

typedef struct { u16 left, right, y; u8 last; const u8 (*offset)[2]; const u16 *tile; } hole;
extern const hole *const wall_hole_tbl[6];          /* @b0:5BEB walls 0/1: x $0240/$02D0, y $02C0/$0240; walls 2-5: x $1920, $1950, $1980, $19B0, y $0160 */
                                                    /* each 48 wide, last = 14; hole_offsets @b0:5C39: x 0/16/32, y 64 down to 0 */

static void wall_hole_draw(void)   /* @b0:5B73 */
{
    if (frame_count & 7) return;                                    /* every 8th pass, so scrolling cannot cover it for long */
    const hole *h = wall_hole_tbl[hole_index];                      /* wild read for hole_index above 5 */
    if ((u16)(cam_x + 0x100) < h->left || h->right < cam_x) return;
    for (s8 i = h->last; i >= 0; i--)
        *far_bg_vram_address(h->left + h->offset[i][0], h->y + h->offset[i][1]) = h->tile[i];
}

void wall_holes_draw(void)   /* @b0:5B1F */
{
    static const u8 wall_count_tbl[4] = { 2, 0, 0, 4 };             /* @b0:5B6F */
    hole_index = 0; hole_mask = 1;
    do {
        if ((wall_broken & hole_mask) && mission != 0) {
            hole_index += 2;                                        /* BUG: bit 0 is wall 2, but the 2 is never taken off again; right picture, as only one bit is ever set (b5:5DFD) */
            wall_hole_draw();
        }
        hole_mask <<= 1;
        hole_index++;                                               /* 8 bit; jumps over the end value and runs around */
    } while (hole_index != wall_count_tbl[mission]);
    for (int slot = 0; slot < 2; slot++)                            /* @b0:5B50 the walls that are breaking now */
        if (wall_break_req[slot] & 0x40) { hole_index = wall_break_req[slot] & 0x0F; wall_hole_draw(); }
}

/* ------------------------------------------------------------------ mission 1: enemies come up with the lift */
extern u8 gate_flags;               /* b7 initialised, b6 no enemies left, b4 step set up, b2 all done, b1-0 wave */
extern u8 gate_frame;               /* step 0-6 */
extern u8 gate_boss_flags;          /* lamp that is lit, 0-2 */
extern u8 gate_timer, lift_enemy_n, lift_released_n, lift_door_ctl;
extern obj *lift_enemies[3];
extern u16 gate_rec_word;           /* $0AEF */
extern const u8 door_type_tbl[8][3];
void give_item(obj *x, u8 code);
u8 type_to_index(u8 type);

static bool both_players(void) { return (~player_mask & 3) == 0; }

static u8 lift_wave_size(void)   /* @b0:5D6F */
{
    static const u8 one[3] = { 3, 2, 0 }, two[3] = { 3, 2, 2 };     /* @b0:5D8A @b0:5D8D */
    return (both_players() ? two : one)[gate_flags & 3];
}

static u8 lift_wave_count(void) { return both_players() ? 3 : 2; }   /* @b0:5F19 */

static void lift_lamp_colors(void)   /* @b0:5F2B */
{
    static const u16 colour[3][3] = { { 0x0FF0, 0x0777, 0x0777 }, { 0x0777, 0x0FF0, 0x0777 }, { 0x0777, 0x0777, 0x0FF0 } };       /* @b0:5F65 */
    for (int lamp = 2; lamp >= 0; lamp--) palette_queue_add(&colour[gate_boss_flags][lamp], 1, 1, 0x0D + lamp);
}

static void lift_lamps(void)   /* @b0:5CD5 */
{
    static const u8 bit[3] = { 4, 2, 1 };                           /* @b0:5CE9 */
    lift_door_ctl = (lift_door_ctl & 0xF8) | bit[gate_boss_flags];  /* no reader of these bits was found */
    lift_lamp_colors();
}

static void lift_enemy_create(u8 type, u16 xpos)   /* @b0:5D90 */
{
    obj *x = lift_enemies[lift_enemy_n];
    x->on = ACTIVE | 1;                                             /* not in play until step 3 */
    enemy_count++;
    x->type = type;
    x->kind = type_to_index(type) - 2;
    x->state = 0x57;                                                /* state $17 that ends at once */
    x->x = xpos; x->y = 0x0140; x->z = 0x01C0;                      /* fractions stay as they are */
    x->energy = enemy_energy(type);
    object_reset(x);
    F(x, 0x45) = 0;
    if (x == lift_enemies[0] && (gate_flags & 3) < 2 && x->kind == 8) give_item(x, 7);      /* type $0A gets the whip */
}

static void lift_step0_create(void)   /* @b0:5CFB */
{
    static const u16 lift_enemy_x[3] = { 0x07E6, 0x07EC, 0x07E0 };  /* @b0:5DFF */
    if (enemy_count > 2) return;
    u8 size = lift_wave_size();
    if (size == 0) {                                                /* @b0:5D5F only if a player drops out between two waves */
        gate_flags |= 0x40; gate_frame = 0; lift_released_n = 0;    /* b2 stays clear: comes back here for ever */
        return;
    }
    const u8 *type = door_type_tbl[random() & 7];
    lift_enemies[0] = lift_enemies[1] = lift_enemies[2] = NULL;
    lift_enemy_n = 0;
    for (int i = 0; i < 8; i++) {
        if (enemy_record(i)->on & ACTIVE) continue;
        lift_enemies[lift_enemy_n] = enemy_record(i);
        lift_enemy_create(type[lift_enemy_n], lift_enemy_x[lift_enemy_n]);
        if (++lift_enemy_n == size) break;
    }
    if (lift_enemy_n) gate_frame++;
}

static void lift_step1_up(void)   /* @b0:5E12 */
{
    if (!(gate_flags & 0x10)) { gate_timer = 0; gate_flags |= 0x10; }
    if (++gate_timer < 0x18) return;
    gate_timer = 0;
    if (++gate_boss_flags < 2) return;
    gate_frame++;
    gate_flags &= ~0x10;
}

static void lift_step2_open(void)   /* @b0:5E05 */
{
    lift_door_ctl = (lift_door_ctl & 0xC7) | 0x10;
    gate_frame++;
    lift_step1_up();                                                /* BUG: no RTS. Sets b4 and gate_timer = 1, so step 3 believes it is set up */
}

static void lift_step3_release(void)   /* @b0:5E47 */
{
    if (lift_enemy_n == 0 || !(lift_door_ctl & 0x80)) return;       /* door must be fully open */
    if (!(gate_flags & 0x10)) { lift_released_n = 0; gate_timer = 0; gate_flags |= 0x10; }        /* never true, see step 2 */
    if (gate_timer == 0) {
        lift_enemies[lift_released_n]->on |= IN_PLAY;
        if (++lift_released_n == lift_enemy_n) { gate_frame++; return; }
    }
    if (++gate_timer == 0x30) gate_timer = 0;                       /* 48 passes from one to the next */
}

static void lift_step4_close(void)   /* @b0:5E98 */
{
    lift_door_ctl = (lift_door_ctl & 0xC7) | 0x08;
    gate_frame++;
    gate_flags &= ~0x10;
}

static void lift_step5_down(void)   /* @b0:5EAE */
{
    if (lift_door_ctl & 0x80) return;                               /* still open */
    if (!(gate_flags & 0x10)) { gate_timer = 0; gate_rec_word = 0x5F7D; gate_flags |= 0x10; }     /* the record is not read in mission 1 */
    if (++gate_timer < 0x18) return;
    gate_timer = 0;
    if ((s8)--gate_boss_flags >= 0) return;
    gate_frame++;
    gate_boss_flags = 0;
    gate_flags &= ~0x10;
}

static void lift_step6_next(void)   /* @b0:5EEC */
{
    gate_flags++;
    if ((gate_flags & 3) == 3 || (gate_flags & 3) >= lift_wave_count()) gate_flags |= 4;
    gate_frame = 0;
    lift_released_n = 0;
}

static void lift_event_init(void)   /* @b0:5CA6 */
{
    gate_frame = 0; gate_boss_flags = 0;
    lift_lamps();
    gate_flags = 0x80;
}

static void lift_event_run(void)   /* @b0:5CB5 */
{
    static void (*const lift_steps[7])(void) = { lift_step0_create, lift_step1_up, lift_step2_open, lift_step3_release, lift_step4_close, lift_step5_down, lift_step6_next };   /* @b0:5CC7 */
    lift_lamps();
    if (cam_x >= 0x0750) lift_steps[gate_frame]();                  /* lift_in_view @b0:5CEC */
}

void lift_event(void)   /* @b0:5C93 */
{
    if (gate_flags & 4) return;
    if (!(gate_flags & 0x80)) lift_event_init();
    lift_event_run();
}

/* ------------------------------------------------------------------ enemy scripts */
/* Spawn record. Lists of them end with $FF; other commands in the first byte: $FE n = group of n, $FC n = limit n (zones only), $FB pointer = go on there.
 * The section lists use only $FF, the zone lists $FC and $FF. */
typedef struct {
    u8 x_lo, y_lo;
    u8 delay_y;                     /* b7-4 delay in units of 16 passes, b3-0 y high */
    u8 trigger;                     /* distance / 8 */
    u8 type;                        /* b4-0 type index, b5 trigger or entry on the left side, b6 copied to +$48 */
    u8 state;                       /* b7 = random from a list (unused, reads the wrong table) */
    u8 misc_z;                      /* b7-6 to +$3E, b5-3 entrance number to +$4B, b1-0 z high */
    u8 z_lo;
    u8 flags_item;                  /* b7 boss, b6 to +$17, b5 first pose $67, b3-0 item code */
    u8 x_hi;
} spawn_rec;

extern u8 stage_end_phase, stage_ending, spawn_mission, spawn_section, spawn_flags, enemy_flag45_n;
extern u8 spawn_x_base, spawn_limit, spawn_group_pos;               /* the first two are never written: 0 */
extern u16 spawn_resume;                                            /* never read */
extern u8 zone_flags, zone_limit;
extern u16 zone_resume, zone_entry;                                 /* addresses in bank 0 */
#define REC(a) ((const spawn_rec *)spawn_data(a))
extern const u8 *spawn_data(u16 address);

static const u8 enemy_type_tbl[11] = { 2, 3, 4, 5, 6, 7, 8, 9, 0x0A, 0x22, 0x23 };           /* @b0:6345 */

/* write the common start values of a waiting enemy */
static void enemy_wait(obj *x, u16 record)
{
    W(x, 0x43) = record;
    x->on |= ACTIVE | WAITING | 1;
    enemy_count++;
    F(x, 0x47) = 0; F(x, 0x46) = 0; F(x, 0x4A) = 0; F(x, 0x45) = 0;
}

/* scripts @b0:6552: mission 0: 2, 1, 3 enemies per section; mission 1: 4, 0; mission 2: 3, 4, 4, 3, 5; mission 3: 2, 3 */
static void section_spawn(void)   /* @b0:60EE */
{
    if (spawn_flags & 0x80) return;                                 /* once per section */
    u16 y = peekw(peekw(0x6552 + 2 * spawn_mission) + 2 * spawn_section);        /* wild read for spawn_mission 4: y = $2030 */
    int i = 0;                                                      /* enemy record to try */
    for (;;) {
        u8 c = peek(y);                                             /* @b0:610C */
        if (c == 0xFF) { spawn_flags &= ~0x60; break; }
        if (c == 0xFE) { spawn_flags = (spawn_flags & 0xF0) | peek(y + 1) | 0x10; y += 2; continue; }       /* group; unused */
        if (c == 0xFD || c == 0xFC) { y += 1; continue; }           /* unused */
        if (c == 0xFB) { y = peekw(y + 1); continue; }              /* unused */
        bool full = (spawn_flags & 0x40) && enemy_flag45_n >= spawn_limit;       /* b6 is never set here: items_place runs later */
        while (!full && (enemy_record(i)->on & ACTIVE)) full = ++i == 8;
        if (full) { spawn_resume = y; spawn_flags |= 0x20; break; }             /* @b0:61CC the rest of the script is lost */
        obj *x = enemy_record(i);
        const spawn_rec *r = REC(y);
        enemy_wait(x, y);
        x->pose = 7;
        if (spawn_flags & 0x40) { F(x, 0x45)--; enemy_flag45_n++; }
        F(x, 0x48) = ((r->type >> 6) & 1) + spawn_x_base; F(x, 0x49) = 0;       /* no reader for enemies */
        if (spawn_flags & 0x10) {                                   /* member of a group; unused */
            F(x, 0x49) = 0xFF;
            F(x, 0x47) = spawn_group_pos++;
            if ((--spawn_flags & 0x0F) == 0) { spawn_flags &= ~0x10; spawn_group_pos = 0; }
        }
        y += sizeof(spawn_rec);
    }
    spawn_flags |= 0x80;
}

/* Zones @b0:66D2: { first cam_x, list }. $0000 -, $0080 2 enemies, $0200 1, $0520 1, $0820 1, $0CE0 1, $0FA0 1, $17A0 1, $FFFF end.
 * No list is longer than its limit, so none is ever interrupted. */
static void zone_spawn(void)   /* @b0:5FF7 */
{
    if (!(zone_flags & 0x80)) zone_entry = 0x66D2;
    u16 y = zone_entry;
    for (;;) {
        if (cam_x < peekw(y)) y -= 4;
        else if (cam_x >= peekw(y + 4)) y += 4;
        else break;
    }
    if (y > zone_entry) {                                           /* a new zone; going back starts nothing */
        zone_entry = y;
        y = peekw(y + 2);
        zone_flags &= 0x80;
    } else {
        y = peekw(y + 2);
        if (zone_flags & 0x80) {
            if (!(zone_flags & 0x40)) return;                       /* list is finished (b7 is set already) */
            y = zone_resume;                                        /* @b0:6046 */
        }
    }
    for (int i = 0;;) {                                             /* @b0:604D */
        u8 c = peek(y);
        if (c == 0xFF) { zone_flags &= 0x9F; break; }
        if (c == 0xFC) { zone_flags |= 0x40; zone_limit = peek(y + 1); y += 2; continue; }
        if (c == 0xFB) { y = peekw(y + 1); continue; }              /* unused */
        if (!(zone_flags & 0x40)) break;                            /* a list has to begin with $FC */
        bool full = false;
        for (;; ) {                                                 /* @b0:6075 the limit is tested before each record */
            if (enemy_flag45_n >= zone_limit) { full = true; break; }
            if (!(enemy_record(i)->on & ACTIVE)) break;
            if (++i == 8) { full = true; break; }
        }
        if (full) { zone_resume = y; zone_flags |= 0x20; break; }
        obj *x = enemy_record(i);
        enemy_wait(x, y);
        F(x, 0x45)--;                                               /* camera relative */
        enemy_flag45_n++;
        W(x, 0x48) = cam_x + 0x30 + ((REC(y)->type & 0x40) ? 0x100 : 0);        /* no reader */
        y += sizeof(spawn_rec);
    }
    zone_flags |= 0x80;
}

/* a waiting enemy; called every pass while b4 of on is set, that is also later, but then b7 of +$4A ends it at once */
static void spawn_trigger(obj *x)   /* @b0:61EC */
{
    const spawn_rec *r = REC(W(x, 0x43));
    u8 *const unpacked = &F(x, 0x4A);
    if (*unpacked & 0x80) return;                                   /* started */

    if (!(*unpacked & 0x10)) {
        if (F(x, 0x45) == 0) {                                      /* camera relative ones skip this: their old fields and pose stay */
            object_reset(x);
            x->x = r->x_hi << 8 | r->x_lo; x->xf = 0;
            x->y = (r->delay_y & 0x0F) << 8 | r->y_lo; x->yf = 0;
        }
        x->z = (r->misc_z & 3) << 8 | r->z_lo; x->zf = 0;           /* @b0:6219 */
        F(x, 0x46) = r->delay_y & 0xF0;                             /* 0 in the whole ROM */
        x->type = enemy_type_tbl[r->type & 0x1F];
        x->kind = (r->type & 0x1F) | (r->flags_item & 0xC0);
        x->facing = 0x80;
        F(x, 0x3E) = r->misc_z >> 6;                                /* 0 in the whole ROM */
        F(x, 0x4B) = r->misc_z >> 3 & 7;                            /* entrance for the states $10, $13-$15 */
        give_item(x, r->flags_item & 0x0F);
        x->state = r->state;
        if (r->state & 0x80) {                                      /* unused; takes zone_spawn_tbl for a table of state lists */
            u16 list = peekw(0x66D2 + (s8)(u8)(r->state << 1));
            x->state = peek(list + 1 + (random() & peek(list)));
        }
        *unpacked |= 0x10;
    }

    if (F(x, 0x45) == 0) {                                          /* @b0:6283 distance from the left edge of the picture */
        u8 side = x->x < cam_x && (s16)(x->x - cam_x) < 0 ? 0x20 : 0;
        u16 d = distance(x->x, cam_x);
        if ((r->type ^ side) & 0x20) return;                        /* waits on the other side */
        if (r->type & 0x20 ? d <= r->trigger * 8 : d > r->trigger * 8) return;   /* right: start when nearer, left: when further away. Always $24 * 8 = 288 */
        /* @b0:62C0 not reached (branch around it): |y - (cam_y + $60)| must be below $A0 */
    }
    if (F(x, 0x46)) { F(x, 0x46)--; return; }                       /* @b0:62D8 */
    if (stage_end_phase) return;
    if (F(x, 0x47)) { F(x, 0x47)--; F(x, 0x46) = 8; return; }       /* place in the group */

    if (F(x, 0x45)) {                                               /* @b0:62FB just outside of the picture: byte 0 is +8 right, -8 left */
        x->x = cam_x + (r->type & 0x20 ? 0 : 0x100) + (s8)r->x_lo;
        x->y = (r->delay_y & 0x0F) << 8 | r->y_lo;
    }
    x->energy = enemy_energy(x->type);
    if (mission != 1 || !(x->kind & 0x80)) x->on |= IN_PLAY;        /* the boss of mission 1 comes up with the lift first */
    *unpacked = (*unpacked & ~0x10) | 0x80;
}

/* b0:633E, not reached: enemy_count--, x->on = 0 */

static void object_clear_bits(obj *x)   /* @b0:6386 */
{
    x->f13 = x->hitflags = x->cond = x->hold = 0;
}

void object_reset(obj *x)   /* @b0:6350 */
{
    F(x, 0x4B) = 0;
    x->weapon = 0; x->item = 0;
    F(x, 0x29) = 0; W(x, 0x2A) = 0xFF00;                            /* no last hit, no last attacker */
    x->f24 = x->hits = 0;
    F(x, 0x2F) = F(x, 0x31) = 0;
    x->pose = (x->on & WAITING) && (REC(W(x, 0x43))->flags_item & 0x20) ? 0x67 : 7;          /* the original has the record in Y */
    object_clear_bits(x);                                           /* falls through */
}

/* codes 1 knife, 2 bat, 3 drum, 4 dynamite, 5 box, 6 rock, 7 whip; 0 = nothing */
void give_item(obj *x, u8 code)   /* @b0:6394 */
{
    static const u8 item_code_tbl[8][2] = { { 0, 0 }, { 6, 0x0F }, { 7, 0x10 }, { 0, 0x0C }, { 5, 0x11 }, { 4, 0x0D }, { 3, 0x0E }, { 14, 0x12 } };   /* @b0:6409 kind, type */
    if (code == 0) return;
    for (int i = 0; i < 16; i++) {
        obj *y = item_record(i);
        if (y->on & ACTIVE) continue;
        x->item = addr(y);
        x->weapon = code;
        y->hold = 0x80; y->on = ACTIVE;
        y->holder = addr(x);
        y->x = 0xFFFF; y->y = 0; y->pose = 0;                       /* z is set by the first update in the hand */
        y->facing = x->facing & 0x80;
        y->kind = item_code_tbl[code][0]; y->type = item_code_tbl[code][1];
        y->state = 0;
        if (y->kind == DYNAMITE || y->kind == KNIFE) x->kind |= 0x20;            /* he takes out another one after a throw */
        return;
    }
}

u8 type_to_index(u8 type) { return type >= 0x22 ? type - 0x17 : type; }   /* @b0:6480 */

u8 enemy_energy(u8 type)   /* @b0:6419 */
{
    static const u8 energy[11][4] = {                               /* @b0:6450 by type 2-$0A, $22, $23 and mission */
        { 0x3C, 0x3C, 0x3C, 0x3C }, { 0x34, 0x34, 0x38, 0x3C }, { 0x22, 0x26, 0x2C, 0x2E }, { 0x28, 0x2C, 0x30, 0x34 }, { 0x2C, 0x30, 0x32, 0x38 },
        { 0x30, 0x34, 0x38, 0x3C }, { 0x0C, 0x12, 0x18, 0x1E }, { 0x0C, 0x14, 0x18, 0x1E }, { 0x08, 0x0C, 0x10, 0x14 }, { 0x10, 0x16, 0x1E, 0x26 }, { 0x10, 0x16, 0x1E, 0x26 } };
    static const u8 energy_bonus[4] = { 0, 4, 8, 12 };              /* @b0:647C */
    s8 i = type_to_index(type) - 2;
    if (i < 0) return 0x0A;                                         /* players; no caller */
    return energy[i][spawn_mission] + energy_bonus[difficulty];
}

static void boss_spawn_m0(void)   /* @b0:6487 */
{
    if ((stage_flags & 1) || spawn_mission != 0 || spawn_section != 2 || enemy_count > 2) return;
    obj *x = enemy_record(8);
    x->on = ACTIVE | IN_PLAY | 1;
    object_reset(x);
    x->kind = 0x85; x->type = 7;
    x->energy = enemy_energy(7);
    x->state = 0;
    x->x = cam_x + 0x108; x->y = 0x0140; x->z = 0x0100;
    stage_flags |= 1;
    enemy_count++;
    sound_play(3);
}

/* bosses with a spawn record: mission 1 type 3 at (084C, 00F5, 0100), mission 3 type 2 at (1B8C, 0095, 0160) in state $19 */
static void boss_spawn(void)   /* @b0:64E0 */
{
    static const u8 boss_section_tbl[4] = { 2, 1, 4, 1 };           /* @b0:6530; spawn_mission 4 reads $65: no boss */
    static const u16 boss_script_tbl[4] = { 0x653C, 0x653D, 0x6547, 0x6548 };    /* @b0:6534 */
    if ((stage_flags & 1) || peek(0x6530 + spawn_mission) != spawn_section) return;
    u16 y = boss_script_tbl[mission];
    if (peek(y) == 0xFF) return;                                    /* missions 0 and 2: made elsewhere */
    obj *x = enemy_record(8);
    enemy_wait(x, y);
    F(x, 0x48) = REC(y)->x_hi;
    stage_flags |= 1;
}

static void items_place(void);

/* called once per pass by the main loop */
void enemies_spawn(void)   /* @b0:5F85 */
{
    u16 here = mission << 8 | area_no, loaded = spawn_mission << 8 | spawn_section, want = loaded;
    if (stage_end_phase != 0 && stage_end_phase != 0xFF && here != 0x0204) want = (mission + 1) << 8;       /* the walk to the next mission */
    else if (stage_end_phase != 0xFF && here > loaded) want = here;                                       /* only forward */
    if (want != loaded) { spawn_mission = want >> 8; spawn_section = want; spawn_flags = 0; }
    if (stage_ending == 0 && (stage_flags & 0x80)) return;          /* boss gone: nobody comes any more */
    section_spawn();
    zone_spawn();
    items_place();
    boss_spawn();
    boss_spawn_m0();
    for (int i = 0; i < 9; i++) {
        obj *x = enemy_record(i);
        if ((x->on & ACTIVE) && (x->on & WAITING)) spawn_trigger(x);
    }
}

/* ------------------------------------------------------------------ energy */
/* poses in which a hit has to wait (@b0:6ED4, the same list for all types) */
static const u8 immune_poses[] = { 0x15, 0x12, 0x1C, 0x20, 0x44, 0x1E, 0x66, 0x2D, 0x36, 0x39, 0x57, 0xFF };

/* a holder who is hit lets go instead of reacting */
static void hit_release_partner(obj *x, u8 old)   /* @b0:67EC */
{
    if (x->state == HELD) return;
    old &= 0x7F;
    if (old != HOLD_BEHIND && old != HELD && old != HOLDING && old != HOLD_ATTACK) return;
    if ((rec(x->partner)->state & 0x7F) == HIDDEN) x->state = WALK;
}

static void forget_attacker(obj *x) { F(x, 0x29) = 0xFF; W(x, 0x2A) = 0xFFFF; }

/* before the state routine of every player and enemy */
void damage_apply(obj *x)   /* @b0:675D */
{
    if (!(x->cond & 1)) {                                           /* @b0:67C4 no hit pending */
        if (x->f24 && --x->f24 == 0) x->hits = 0;
        u8 s = x->state & 0x7F;
        if (s != REELING && s != DAZED && s != HELD) forget_attacker(x);
        return;
    }
    if (!(x->f23 & 0x80)) {                                         /* b7 of the new state = at once */
        u8 pose = pose_of(x);
        if (pose == INVISIBLE) pose = pose_of(rec(x->partner));
        for (const u8 *p = immune_poses; !(*p & 0x80); p++) if (*p == pose) return;           /* the hit stays pending */
    }
    u8 old = x->state;                                              /* @b0:6797 */
    if ((old & 0x7F) == HELD) { forget_attacker(x); return; }       /* the hold code looks at react; the hit bit stays set */
    x->state = x->f23 & 0x7F;
    hit_release_partner(x, old);
    x->cond &= ~1;
    if (x->energy) x->energy = x->energy < x->damage ? 0 : x->energy - x->damage;
}

/* ------------------------------------------------------------------ hit tests */
typedef struct { s8 x; u8 z, w, h; } box;           /* x is mirrored with the facing; body boxes @b0:7796, attack boxes @b0:784A */
typedef struct {
    u8 priority;                    /* 0 = no attack, 1 = attack */
    u8 damage;
    const box *body, *attack;
    const u8 *reactions;            /* entries: type, pose, state + reaction from the front, the same from behind */
} hit_set;                          /* type $FE = any type, $FF = always (no pose byte), $FC = any but the next byte (unused), $FD = end */
                                    /* state $FF = no hit, $FC = the hold breaks */
extern const hit_set *const *const hit_pose_tbl[0x7F];              /* @b0:6EE0 pose -> list by class. Pose $7F is behind the table: classes 0-4 get */
                                                                    /* the addresses $0000, $7796, $784A, $6FF2, $FFFF as "sets" */
extern const hit_set hit_set_none;                                  /* @b0:6FEA */
extern const hit_set *const hit_pose_none[6];                       /* @b0:6FDE */
extern const box body_box_none;                                     /* @b0:7796 */
static const u8 hit_class_tbl[0x24] = {                             /* @b0:6A76 0 players, 1 type 2, 2 type 3, 3 types 4-7, 4 all others */
    0, 0, 1, 2, 3, 3, 3, 3, 4, 4, 4, 4, [0x22] = 4, [0x23] = 4 };

extern u8 hit_idx_a, hit_idx_b, atk_idx, def_idx;                   /* 0/1 player, 2 + i enemy */
extern obj *hit_obj_a, *hit_obj_b, *atk_obj, *def_obj;
extern const hit_set *hit_set_a, *hit_set_b, *atk_set, *def_set;

static u8 type_same_player(u8 type) { type &= 0x3F; return type == 1 ? 0 : type; }   /* @b0:6EA3 */

static u16 box_left_edge(const obj *x, s8 offset, u8 width)   /* @b0:6E6F */
{
    return x->facing & 0x80 ? x->x - offset - width : x->x + offset;
}

/* one axis; compares only the low byte of the distance, 256 apart counts as 0 */
static bool overlap(u16 pos1, u8 size1, u16 pos2, u8 size2)
{
    return pos1 >= pos2 ? (u8)(pos1 - pos2) <= size2 : (u8)(pos2 - pos1) <= size1;
}

static const hit_set *hit_set_get(const obj *x)   /* @b0:6A1F */
{
    u8 type = x->type, pose = x->pose;
    if ((x->hold & 6) == 2) { type = rec(x->partner)->type; pose = rec(x->partner)->pose; }      /* nothing sets b1 */
    else if ((x->hold & 6) == 4) type = rec(x->partner)->type;      /* holder: his picture shows both */
    return hit_pose_tbl[pose & 0x7F][hit_class_tbl[type & 0x3F]];
}

static void hit_roles(bool b_attacks)   /* @b0:69E2 */
{
    atk_set = b_attacks ? hit_set_b : hit_set_a; def_set = b_attacks ? hit_set_a : hit_set_b;
    atk_obj = b_attacks ? hit_obj_b : hit_obj_a; def_obj = b_attacks ? hit_obj_a : hit_obj_b;
    atk_idx = b_attacks ? hit_idx_b : hit_idx_a; def_idx = b_attacks ? hit_idx_a : hit_idx_b;
}

/* the first entry of the list that fits type and pose of the victim; NULL = no hit */
static const u8 *find_reaction(const u8 *y, const obj *victim)   /* inside hit_test, from @b0:6BD3 */
{
    for (;;) {
        if (*y == 0xFD) return NULL;
        if (*y == 0xFF) return y + 1;
        bool fits;
        if (*y == 0xFC) {                                           /* unused; a miss goes on one byte too early */
            y++;
            fits = type_same_player(*y) != type_same_player(victim->type);
            if (!fits) { y += 1 + 4; continue; }
        } else {
            fits = *y == 0xFE || type_same_player(*y) == type_same_player(victim->type);
            if (!fits) { y += 2 + 4; continue; }
        }
        if (*++y == pose_of(victim)) return y + 1;
        y += 1 + 4;
    }
}

/* the grab of a standing victim; false = no hit at all */
static bool grab_front(obj *att, obj *vic)   /* inside hit_test, from @b0:6CAC */
{
    if (vic->weapon | att->weapon) { vic->f23 = 0; return false; }
    if (vic->type == 0x0A) return false;
    vic->state = HIDDEN; vic->f23 = HIDDEN | 0x80; vic->hits = 0; vic->partner = addr(att);
    att->state = HOLDING; att->partner = addr(vic);
    return true;
}

/* never reached: no reaction list contains state 9, this hold is made by b5:55D4 */
static bool grab_behind(obj *att, obj *vic)   /* inside hit_test, from @b0:6CEA */
{
    u8 side = att->x < vic->x ? 0x80 : 0;
    if (!((side ^ att->facing) & 0x80) || vic->type == 0x0A) return false;
    vic->state = HELD; vic->f23 = HELD | 0x80; vic->hits = 0; vic->partner = addr(att);
    att->state = HOLD_BEHIND; att->partner = addr(vic);
    return true;
}

static bool hit_test(void)   /* @b0:6A9A */
{
    obj *att = atk_obj, *vic = def_obj;
    if (atk_idx == def_idx) return false;
    /* both states initialised, or one of the two still in the set-up of state 0 or 7 */
    if (!(att->state & vic->state & 0x80) && att->state != WALK && att->state != ATTACK && vic->state != WALK && vic->state != ATTACK) return false;
    if (def_idx <= 1 && (att->hitflags & 0x80)) return false;       /* this attack has hit already */
    if ((s8)(atk_set->priority - def_set->priority) < 0) return false;           /* @b0:6ADD wild read for the address $FFFF: 0 */
    if (atk_set->priority == def_set->priority && atk_set->priority == 0) return false;

    if (W(vic, 0x2A) == addr(att)) {                                /* he was the last one to hit: every swing hits once */
        u8 s = att->state & 0x7F;
        bool repeat = s == WALK || (s == ATTACK && (att->attack == 7 || att->attack == 8));  /* blows on a dazed opponent */
        if (!repeat && F(vic, 0x29) == F(att, 0x1D)) return false;
    }
    const box *a = atk_set->attack, *b = def_set->body;
    if (b == &body_box_none) return false;
    if (!overlap(box_left_edge(att, a->x, a->w), a->w, box_left_edge(vic, b->x, b->w), b->w)) return false;
    if (!overlap(att->z + a->z, a->h, vic->z + b->z, b->h)) return false;

    const u8 *r = find_reaction(atk_set->reactions, vic);           /* @b0:6BC5 */
    if (!r) return false;
    u8 picture = (~att->cond & 4) << 1;                             /* which hand -> which picture of the reaction */
    if (!((att->facing ^ vic->facing) & 0x80)) r += 2;              /* same facing: from behind */
    if (r[0] == 0xFF) return false;
    if (r[0] == 0xFC) {                                             /* @b0:6C5B a holder is kicked: both fall */
        obj *held = rec(vic->partner);
        vic->react = r[1]; vic->f23 = KNOCKED;
        vic->hold &= 0xF9; vic->hits = 0x10;
        held->react = (r[1] & 1) ^ 1; held->state = KNOCKED;
        held->hold &= 0xF9; held->hits = 0x10;
    } else {
        if (r[0] >= 0x10) return false;
        vic->f23 = r[0]; vic->react = r[1];
        if (r[0] == HIDDEN && !grab_front(att, vic)) return false;
        if (r[0] == HOLD_BEHIND && !grab_behind(att, vic)) return false;
    }
    vic->damage = atk_set->damage;                                  /* @b0:6D2B */
    vic->cond = (vic->cond & ~8) | picture | 1;                     /* carried out by damage_apply */
    F(vic, 0x29) = F(att, 0x1D);
    W(vic, 0x2A) = addr(att);
    if (atk_idx > 1) att->hitflags |= 0x80;
    return true;
}

static void hit_sound(void)   /* @b0:6DF7 */
{
    static const u8 hit_sounds[24] = { 0x80, 0x81, 0x81, 0x81, 0x80, 0x80, 0x81, 0x80, 0x81, 0, 0, 0x80, 0, 0, 0, 0, 0, 0, 0x81, 0x81, 0, 0x81, 0, 0 };   /* @b0:6E57 */
    if (atk_obj->attack & 0x80) return;
    u8 s = hit_sounds[atk_obj->attack & 0x1F];
    if (s) sound_play(s);
}

static void hit_score(void)   /* @b0:6E0F */
{
    static const u8 hit_score_codes[24] = { 5, 10, 10, 0, 0, 0x2D, 11, 12, 12, 0, 0, 11, 0, 0, 11, 11, 0, 0, 0, 12, 0, 0, 0, 0 };     /* @b0:6E25 */
    if (atk_idx <= 1) score_add(hit_score_codes[atk_obj->attack & 0x1F], atk_obj);
}

static void hit_effects(bool hit)   /* @b0:6D91 */
{
    if (!hit) return;
    if ((atk_obj->state & 0x7F) != ATTACK) { sound_play(0x80); return; }          /* grab */
    hit_sound();
    hit_score();
    if ((def_obj->state & 0x7F) != HELD && (atk_obj->attack & 0x0F) >= 2 && atk_idx < 2) return;            /* of a player only attacks 0 and 1 count */
    def_obj->hits += 2;                                             /* hit_count_tbl @b0:6E3D by type and attack (or reaction of a held one): all 2 */
    def_obj->f24 = 0x40;                                            /* forgotten after 64 updates */
}

static void hits_a_enemies(obj *x)   /* @b0:6865 */
{
    hit_set_a = hit_set_get(x);
    hit_idx_b = 2;
    for (int i = 0; i < 9; i++, hit_idx_b++) {
        obj *e = hit_obj_b = enemy_record(i);
        if (e->state != WALK && e->state != ATTACK && (!(e->state & 0x80) || (e->state & 0x7F) == LYING)) continue;
        if (!in_play(e)) continue;
        /* distances to player 1 / 2, limited to $FF: +$3A x, +$3B depth. For a thrown enemy (hit_idx_a >= 2) this would read behind them.
         * The branch for ladders (+$31 b3/b4) uses the same limit. */
        if (F(e, 0x3B + 2 * hit_idx_a) >= 8 || F(e, 0x3A + 2 * hit_idx_a) >= 0x30) continue;
        hit_set_b = hit_set_get(e);                                 /* @b0:68D1 */
        if (hit_idx_a < 2) { hit_roles(true); hit_effects(hit_test()); }
        hit_roles(false); hit_effects(hit_test());
    }
}

static void hits_player_enemies(void)   /* @b0:6846 */
{
    obj *x = hit_obj_a;
    if (!in_play(x) || !(x->state & 0x80)) return;
    hits_a_enemies(pose_of(x) == INVISIBLE ? rec(x->partner) : x);  /* the holder shows both; hit_obj_a stays the player */
}

static void hits_player_player(void)   /* @b0:690F */
{
    obj *x = &player1, *y = &player2;
    if (!in_play(x) || !in_play(y)) return;
    hit_idx_a = 0; hit_obj_a = x;
    if (!(x->state & 0x80) || ((x->state & 0x7F) == HOLDING && rec(x->partner) == y)) return;
    if (pose_of(x) == INVISIBLE && (x = rec(x->partner)) != y) return;           /* hidden by an enemy: no test */
    hit_set_a = hit_set_get(x);
    hit_idx_b = 1; hit_obj_b = y;
    if (!(y->state & 0x80) || ((y->state & 0x7F) == HOLDING && rec(y->partner) == &player1)) return;
    if (pose_of(y) == INVISIBLE) y = rec(y->partner);               /* @b0:698C no such test here: player 1 can hit the enemy's box and hurts player 2 */
    hit_set_b = hit_set_get(y);
    x = hit_obj_a; y = hit_obj_b;
    if ((u8)distance(x->y, y->y) >= 8 || (u8)distance(x->x, y->x) >= 0x30) return;             /* low bytes only */
    hit_roles(true); hit_effects(hit_test());
    hit_roles(false); hit_effects(hit_test());
}

static void items_check(void);

/* once per pass, before the players move */
void hits_check(void)   /* @b0:681B */
{
    for (hit_idx_a = 0, hit_obj_a = &player1; hit_idx_a < 2; hit_idx_a++, hit_obj_a++) hits_player_enemies();
    hits_player_player();
    items_check();
}

/* a thrown enemy knocks over others; nobody calls it (entry $FEC8) */
void hits_thrown_enemy(obj *x)   /* @b0:6D64 */
{
    if ((x->state & 0x7F) != KNOCKED || (x->react & 0x0F) != 6 || (x->vx & 0xFF00) == 0) return;
    hit_idx_a = enemy_index + 2;
    hit_obj_a = x;
    hits_a_enemies(x);
}

/* ------------------------------------------------------------------ items */
extern u8 item0_n, item3_n, item4_n;                                /* drums, rocks, boxes that exist */

static bool item_limit(u8 kind)   /* @b0:7942 */
{
    u8 *n = kind == DRUM ? &item0_n : kind == BOX ? &item4_n : kind == ROCK ? &item3_n : NULL;
    if (!n || *n >= 2) return false;
    ++*n;
    return true;
}

/* Lists @b0:797B: entries of 7 bytes (kind, x, y, z), $FF ends.
 * mission 0 section 2: 2 drums; mission 1: 1 box per section; mission 2: section 0 a drum, section 3 two rocks, section 4 three rocks (two at most appear);
 * mission 3: no entry, wild read: list at $FFFF in section 0 and at $0004 in section 1. */
static void items_place(void)   /* @b0:78A2 */
{
    static const u8 item_place_types[16] = { 0x0C, 0, 0, 0x0E, 0x0D, 0x11, 0x0F, 0x10, 0, 0, 0, 0, 0, 0, 0x12, 0 };           /* @b0:7932 */
    if (spawn_flags & 0x40) return;
    u16 y = peekw(peekw(0x797B + 2 * spawn_mission) + 2 * spawn_section);
    int i = 0;
    for (; peek(y) != 0xFF; y += 7) {
        while (i < 16 && (item_record(i)->on & ACTIVE)) i++;
        if (i == 16) break;                                         /* no free record */
        u8 kind = peek(y);
        if (!item_limit(kind)) continue;
        obj *x = item_record(i);
        object_clear_bits(x);
        x->on = ACTIVE;
        x->kind = kind; x->type = item_place_types[kind & 0x1F]; x->pose = 0;
        x->x = peekw(y + 1); x->y = peekw(y + 3); x->z = peekw(y + 5);
        x->xf = x->yf = x->zf = 0;
        x->state = LYING;                                           /* 5 = at rest */
        x->hold = 0; x->energy = 0; x->damage = 0;                  /* no owner */
    }
    spawn_flags |= 0x40;
}

/* item boxes have three dimensions; a body gets y offset 0 and depth 4 */
typedef struct { s8 x, y, z; u8 w, d, h; } box3;
extern const box3 *const *const item_box_tbl[16];                   /* @b0:7E30 by kind, then by pose; all 0 = no contact in this pose */

static const u8 item_skip_tbl[20] = { 0, 1, 1, 0, 0, 0, 0, 0, 1, 0, 1, 0, 1, 1, 0, 0, 1, 1, 1, 1 };           /* @b0:7B0D 1 stands for $FF: takes no part */

static void set_hit_pending(obj *x) { x->cond |= 1; }   /* @b0:7C90 */
static void set_item_touched(obj *x, obj *item) { W(x, 0x35) = addr(item); F(x, 0x34) |= 0x80; }   /* @b0:7C9A */
static void no_event(obj *x, obj *item) {}   /* @b0:7C99 */
static void knock(obj *x, u8 damage, u8 reaction) { x->damage = damage; x->react = reaction; x->f23 = KNOCKED; set_hit_pending(x); }

/* drum, rock, box, knife: bank 5 (item_hit) decides with +$34 whether the item really hits */
static void item_contact_0(obj *x, obj *item) { x->damage = 6; set_item_touched(x, item); }   /* @b0:7B6E */
static void item_contact_3(obj *x, obj *item) { x->damage = 6; set_item_touched(x, item); }   /* @b0:7B77 */
static void item_contact_4(obj *x, obj *item) { x->damage = 5; set_item_touched(x, item); }   /* @b0:7B80 */
static void item_contact_6(obj *x, obj *item)   /* @b0:7BB4 */
{ if ((item->state & 0x7F) != 1) { x->damage = 0x10; set_item_touched(x, item); } }

static void item_contact_5(obj *x, obj *item)   /* @b0:7B89 dynamite */
{
    u8 s = item->state & 0x7F;
    if (s == 1) return;                                             /* just knocked out of the hand */
    if (s == 4) { knock(x, 0x20, 1); x->hits = 0x10; }              /* explosion */
    set_item_touched(x, item);
}
static void item_contact_7(obj *x, obj *item)   /* @b0:7BC9 bat; state 5 never comes here */
{ if ((item->state & 0x7F) == 5) set_item_touched(x, item); }
static void item_contact_9(obj *x, obj *item) { knock(x, 0x20, 7); set_item_touched(x, item); }   /* @b0:7BD9 spear of a statue */
static void item_contact_B(obj *x, obj *item) { knock(x, 0x14, 7); set_item_touched(x, item); }   /* @b0:7BEF stone block */

static void item_contact_E(obj *x, obj *item)   /* @b0:7C05 whip */
{
    u8 s = item->state & 0x7F;
    if (s == 5) { set_item_touched(x, item); return; }              /* never: item_contact handles it */
    if (s != 0 || pose_of(item) != 0x13) return;                    /* only the lash of a held whip */
    if ((x->type & 0x3F) < 8) { x->f23 = DAZED; x->hits++; } else x->f23 = KNOCKED;
    x->damage = 3; x->react = 0;
    obj *owner = rec(item->holder);
    if (owner->type <= 1 && !(F(item, 0x1D) & 0x80)) { score_add(0x0B, owner); F(item, 0x1D) |= 0x80; }          /* once per lash */
    set_hit_pending(x);
}
static void item_contact_F(obj *x, obj *item)   /* @b0:7C66 bullet */
{
    if ((x->type & 0x3F) > 1 || pose_of(item) != 0) return;
    knock(x, x->energy, 1);                                         /* kills */
    set_item_touched(x, item);
}

static void item_contact(obj *x, obj *item)   /* @b0:7B2D */
{
    static void (*const item_contact_tbl[16])(obj *, obj *) = {     /* @b0:7B4E */
        item_contact_0, no_event, no_event, item_contact_3, item_contact_4, item_contact_5, item_contact_6, item_contact_7,
        no_event, item_contact_9, no_event, item_contact_B, no_event, no_event, item_contact_E, item_contact_F };
    if ((item->state & 0x7F) == 5) set_item_touched(x, item);       /* at rest: can be picked up */
    else item_contact_tbl[item->kind & 0x1F](x, item);
}

/* box of the item and of the body; false = one of them has none */
static bool item_boxes(const obj *item, const obj *x, box3 *a, box3 *b)   /* @b0:7D14 */
{
    if (pose_of(item) == INVISIBLE || pose_of(x) == INVISIBLE) return false;
    *a = *item_box_tbl[item->kind & 0x1F][pose_of(item)];
    const hit_set *const *list = hit_pose_tbl[pose_of(x)];
    if (list == hit_pose_none) return false;
    const hit_set *set = list[hit_class_tbl[x->type]];
    if (set == &hit_set_none) return false;
    *b = (box3){ set->body->x, 0, set->body->z, set->body->w, 4, set->body->h };
    return true;
}

static bool item_overlap(const obj *item, const box3 *a, const obj *x, const box3 *b)   /* @b0:7D92 */
{
    return overlap(box_left_edge(item, a->x, a->w), a->w, box_left_edge(x, b->x, b->w), b->w)
        && overlap(item->y + a->y, a->d, x->y + b->y, b->d)
        && overlap(item->z + a->z, a->h, x->z + b->z, b->h);        /* z offsets are signed here, unsigned in hit_test; none is above $7F for a body */
}

/* a player knocks a flying knife out of the air: attack box of the pose instead of the body, 6 deep */
static bool item_hit_in_flight(obj *x, obj *item, const box3 *a, u8 who)   /* @b0:7CAA */
{
    u8 p = pose_of(x);
    if (who != 1 || (item->kind & 0x1F) != KNIFE || (item->state & 0x7F) != 2) return false;
    if (p != 0x19 && p != 0x1F && p != 0x37 && p != 0x3A) return false;          /* jump kick, attack 1, attacks 3 and 6, attack 8 */
    const box *k = hit_pose_tbl[p][0]->attack;
    box3 b = { k->x, 0, k->z, k->w, 6, k->h };
    if (!item_overlap(item, a, x, &b)) return false;
    item->state = 1;
    sound_play(0x90);
    return true;
}

static void item_check(obj *x, obj *item, u8 who)   /* @b0:7A81 who: 1 player, 2 enemy */
{
    extern const u8 item_moving_tbl[12];                            /* @b0:7B21 by state: 2 for the states 1, 2, 6, 7. Wild read for $0C-$13 */
    box3 a, b;
    if (!in_play(x) || item_skip_tbl[item->kind & 0x1F]) return;
    if (cam_x >= x->x || (u16)(cam_x + 0x130) < x->x) return;
    if (who != 0) {
        if (W(x, 0x1F) == addr(item)) return;                       /* BUG: energy and damage of x; the owner of the item was meant */
    } else if ((x->state & 0x7F) == DAZED) return;                  /* never */
    if (!item_boxes(item, x, &a, &b)) return;
    if (!item_overlap(item, &a, x, &b)) { item_hit_in_flight(x, item, &a, who); return; }
    item_contact(x, item);
    if (!(F(x, 0x34) & 0x80)) return;                               /* @b0:7AD9 */
    F(x, 0x34) &= ~2;
    F(item, 0x34) &= ~1;                                            /* lies in the next record: +$34 - $21 = +$13 */
    u8 s = item->state & 0x7F;
    if (s == 2) F(item, 0x34) |= 1;                                 /* thrown */
    F(x, 0x34) |= item_moving_tbl[s];                               /* b1 = the item moves */
}

static void items_check(void)   /* @b0:79EB */
{
    for (int i = 0; i < 16; i++) {
        obj *y = item_record(i);
        if (!(y->on & ACTIVE) || item_skip_tbl[y->kind & 0x1F]) continue;
        if (pose_of(y) == INVISIBLE || (y->state & 0x7F) == 3) continue;         /* 3 = burning dynamite */
        if (cam_x >= y->x || (u16)(cam_x + 0x100) < y->x) continue;
        if ((y->kind & 0x3F) == WHIP && pose_of(y) != 0x13) F(y, 0x1D) &= 0x3F;  /* next lash gives a score again */
        if (in_play(&player1)) item_check(&player1, y, 1);
        if (in_play(&player2)) item_check(&player2, y, 1);
        for (int e = 0; e < 9; e++) item_check(enemy_record(e), y, 2);
    }
}
