/* Bank 5, $6000-$7FFF: text messages, HUD, contact with items, helpers of the enemy control, ranking of the enemies by distance,
 * GO sign, delay of the attacks, attacks of the last boss. The routines are called through the vectors at $4000-$40E6 and the stubs of the fixed ROM.
 * "pass" = one pass of the main loop; objects are updated on every second pass ("call"). */
#include "dd.h"

/* ---- pointers and records ---- */
extern obj *ptr(u16 address);                               /* a 16 bit address of the 6809 */
extern u16 adr(const obj *o);
#define ENEMY(i) ((obj *)((u8 *)enemies + 0x55 * (i)))      /* enemy records have $55 bytes, item records $21 */
#define ITEM(i)  ((obj *)((u8 *)items + 0x21 * (i)))
#define STATE(o) ((o)->state & 0x3F)                        /* b7 = state is initialised */
#define FLAG45(o) F(o, 0x45)                                /* enemy: counted in enemy_flag45_n (created relative to the camera) */
#define ENTRANCE(o) F(o, 0x4B)                              /* enemy: number of the entrance it waits at */
#define CLIMB(o) F(o, 0x31)                                 /* b4 climbs, b3 on a ladder: no steps sideways */
#define ANIM(o)  F(o, 0x37)                                 /* walking pictures 0 front, 1 back; from 2 on phases of climbing */
#define TOUCH(o) F(o, 0x34)                                 /* object: b7 touches item_touched, b1 that item moves.
                                                             * item: b6/b5 thrown by player 1/2, b3 by an enemy, b2 by a player, b0 flies */
enum { IDLE = 0, KNOCKED = 1, GET_UP = 4, LYING = 5, HOLD_FRONT = 6, ATTACK = 7, ATTACK2 = 8, HOLD_BEHIND = 9, PICK_UP = 0x0D, AMBUSH = 0x10,
       JUMP = 0x11, CLIMBING = 0x12, LIFT_ITEM = 0x16 };
enum { K_DYNAMITE = 5, K_KNIFE = 6 };                       /* item kinds; 0, 3, 4 = heavy things to lift and kick, 7 and $0E = weapons to swing */

extern u16 fg[32][32];                                      /* text layer $1800: b15-13 colour, b10-0 tile */
extern u8 dsw1, sound_latch;                                /* $3804, $380E */
extern u8 stage_end_phase;                                  /* not 0: the walk to the next mission runs */
extern u8 enemy_flag45_n, climb_users, col_surface, touch_probes /* $0B4D */, target_dx, target_dy, target_side, final_boss_pad;
extern obj *target_obj;                                     /* target of the current enemy; target_side b0 = on the left, b1 = nearer to the viewer */
extern u16 move_old_x, move_old_y;
extern u8 item0_n, item3_n, item4_n, item5_free_n, item6_free_n;

extern void far_delay_frames(u8 n), far_state_begin(obj *x), far_score_add(u8 index, obj *player);
extern bool far_target_faces_enemy(const obj *x);
extern void far_bullet_spawn(u16 x, u16 y, u16 z, u8 direction);
extern u8 random_b5(void);

static u8 type_index(u8 type) { return type >= 0x22 ? type - 0x17 : type; }         /* types $22, $23 follow type $0A */
static u8 sub_floor0(u8 a, u8 b) { return a > b ? a - b : 0; }

/* ======================================================= text ======================================================= */
/* Message: colour, address, characters and control codes. $00-$22; those marked (-) are printed by no code of this ROM.
 *  00 score line       01 CREDIT            02 PUSH START BUTTON  03 1 PLAYER ONLY     04 ONE OR TWO PLAYERS  05 START (-)      06 copyright
 *  07 INSERT COIN      08 GET READY! (-)    09/0A GAME OVER       0B/0C INSERT COIN    0D/0E PLAYER1/2 (-)    0F LET'S FIGHT    10-13 MISSION 1-4
 *  14 BONUS POINT      15-17 3000 5000 8000 18/19 PUSH 1P/2P      1A INVADE THE ENEMYS BASE.                  1B/1C NAME        1D zeros (-)
 *  1E MAY YOU LIVE HAPPILY FOREVER.         1F TIME OVER          20 FOR USE IN JAPAN ONLY (-)                21/22 CONTINUE */
extern const u8 *const text_table[0x23];                    /* @b5:6104 */

typedef struct { u16 *cell; bool wait_on, erase; u8 wait, colour; u16 tile_offset; } printer;

static void text_put_char(printer *p, u8 c)   /* @b5:606B */
{
    if (p->erase) c = ' ';
    *p->cell++ = (u16)((u8)(c - 0x20) + p->tile_offset) | p->colour << 13;          /* the font starts with the space at tile 0 */
    if (p->wait_on) far_delay_frames(p->wait);              /* the ending text appears letter by letter */
}

static u16 *vram(u16 address) { return &fg[0][0] + (address - 0x1800) / 2; }
static u16 word(const u8 **t) { u16 w = (*t)[0] << 8 | (*t)[1]; *t += 2; return w; }

/* a: b5-0 message, b7 = erase: print spaces in its place */
void text_print(u8 a)   /* @b5:5FFF */
{
    const u8 *t = text_table[a & 0x3F];
    printer p = { .erase = a & 0x80 };
    p.colour = *t++ & 7;
    p.cell = vram(word(&t));
    for (;;) {
        u8 c = *t++;
        switch (c) {
        case 0: return;
        case 1: p.cell = vram(word(&t)); break;
        case 3: p.colour = *t++ & 7; break;                 /* 2, 3, 5 and 6 occur in no message */
        case 2: p.cell += (s16)word(&t) / 2; break;
        case 5: p.wait_on = false; break;
        case 4: p.wait_on = !p.wait_on; p.wait = *t++; break;
        case 6: p.tile_offset = word(&t); break;
        default: text_put_char(&p, c);
        }
    }
}

/* ======================================================= numbers and HUD ======================================================= */
static const struct { u16 at; u8 digits; u16 source; u8 colour; } number_fields[14] = {      /* @b5:64C7 */
    { 0x188A, 6, 0x03EB, 0 }, { 0x189C, 6, 0x0023, 0 },     /* 0 score of player 1, 1 high score */
    { 0x1FBA, 2, 0x0048, 0 }, { 0x1AE2, 2, 0x0028, 0 },     /* 2, 3 never printed */
    { 0x1F64, 2, 0x0021, 0 }, { 0x18B0, 6, 0x0449, 0 },     /* 4 credits, 5 score of player 2 */
    { 0x190C, 2, 0x0E60, 0 }, { 0x1912, 1, 0x0E61, 0 }, { 0x1914, 1, 0x0E62, 0 },            /* 6-8 an older clock, never printed */
    { 0x1AE6, 6, 0x0E73, 0 }, { 0x1BE6, 6, 0x0E79, 0 }, { 0x1CE6, 6, 0x0E7F, 0 }, { 0x1DE6, 6, 0x0E85, 0 }, { 0x1EE6, 6, 0x0E8B, 0 },  /* best five */
};
extern u8 ram[];

/* the BCD digit in b3-0; leading zeros become spaces, except the last digit */
static void print_digit(printer *p, u8 *zeros, u8 digit)   /* @b5:64AE */
{
    u8 c = '0' + (digit & 15);
    if (c != '0') *zeros = 0;
    if (*zeros) { --*zeros; c = ' '; }
    text_put_char(p, c);
}

void print_number(u8 a)   /* @b5:6447 */
{
    printer p = { .cell = vram(number_fields[a].at), .colour = number_fields[a].colour };
    u8 digits = number_fields[a].digits, zeros = digits - 1;
    const u8 *n = &ram[number_fields[a].source];
    bool skip_high = digits & 1;                            /* an odd count starts with the low half of a byte */
    for (u8 i = 0; i < (digits + 1) / 2; i++, skip_high = false) {
        if (!skip_high) print_digit(&p, &zeros, n[i] >> 4);
        print_digit(&p, &zeros, n[i]);
    }
}

static const u8 hud_mark_tiles[8] = { 0xD9, 0xD7, 0xDA, 0xD8, 0xDD, 0xDB, 0xDE, 0xDC };       /* @b5:60C5 player 2, 1, 2, 1; second row the same */

/* the 2 x 2 tile pictures in front of the lives: player 1 at column 2, player 2 at column 22 of rows 28 and 29 */
void hud_draw_marks(void)   /* @b5:6094 */
{
    const u8 *t = hud_mark_tiles;
    for (int row = 28; row < 30; row++)
        for (int col = 2; col < 4; col++) { fg[row][col + 20] = 0x4200 | *t++; fg[row][col] = 0x4200 | *t++; }
}

/* black frame over the edges of the picture */
static void fg_fill_border(void)   /* @b5:60CD */
{
    for (int i = 0; i < 32; i++) { (&fg[1][1])[i] = 0x0062; (&fg[30][1])[i] = 0x0062; }      /* the last cell is column 0 of the next row */
    for (int row = 0; row < 32; row++) fg[row][0] = fg[row][31] = 0x0062;
}

void hud_draw(void)   /* @b5:6084 */
{
    text_print(0x00);
    fg_fill_border();
    print_number(0); print_number(1);                       /* not 5: the score of player 2 is still on the screen */
    hud_draw_marks();
}

/* ---- clock ---- */
extern u8 clock_hi, clock_lo, clock_ticks, clock_tens, clock_units, clock_flags;             /* $0E5D; clock_hi is always 0 */
static const u8 clock_start_values[5] = { 0x70, 0x70, 0x90, 0x90, 0x30 };                     /* @b5:6563 missions 0-3, final duel */
static const u8 clock_rates[4] = { 0xA0, 0x90, 0x78, 0x60 };                                  /* @b5:6642 by difficulty */
static const u8 clock_caption[2][4] = { { 0x63, 0x64, 0x65, 0x66 }, { 0x6C, 0x6D, 0x6E, 0x6F } };   /* @b5:6646, $FF behind each row */

/* digits two tiles high: $70-$79 above $7A-$83 (table @b5:6650) */
static void tall_digit(int row, int col, u8 digit) { fg[row][col] = 0x70 + digit; fg[row + 1][col] = 0x7A + digit; }

static void clock_draw(void)   /* @b5:658B */
{
    clock_tens = clock_lo >> 4; clock_units = clock_lo & 15;
    tall_digit(4, 17, clock_tens); tall_digit(4, 18, clock_units);
}

void clock_init(void)   /* @b5:651B */
{
    clock_hi = 0;
    clock_lo = clock_start_values[mission == 3 && section ? 4 : mission];
    clock_ticks = 0;
    for (int row = 0; row < 2; row++) for (int i = 0; i < 4; i++) fg[4 + row][13 + i] = clock_caption[row][i];
    clock_draw();
    clock_flags = 0;
    text_print(0x80 | 0x1F);                                /* erase TIME OVER */
}

static u8 bcd_dec(u8 v) { return v & 15 ? v - 1 : v ? v - 7 : 0x99; }

/* true = no time left */
static bool clock_tick(void)   /* @b5:65C9 */
{
    if (!(frame_count & 1)) return false;
    if (++clock_ticks > clock_rates[difficulty]) {          /* 2 * (rate + 1) passes per count */
        clock_ticks = 0;
        clock_lo = bcd_dec(clock_lo);
        if (clock_lo == 0x99) { clock_lo = 0x59; clock_hi = bcd_dec(clock_hi); }             /* never happens: it ends at 0000 */
    }
    return clock_hi == 0 && clock_lo == 0;
}

void clock_update(void)   /* @b5:6568 */
{
    if ((stage_flags | clock_flags) & 0x80) return;         /* final enemy gone, or the time was over already */
    if (clock_tick()) { clock_flags |= 0x80; text_print(0x1F); }                             /* TIME OVER */
    if (clock_ticks == 0) clock_draw();
}

/* ---- lives and energy ---- */
void hud_draw_lives(void)   /* @b5:6608 */
{
    tall_digit(28, 4,  player1.lives < 9 ? player1.lives : 9);
    tall_digit(28, 24, player2.lives < 9 ? player2.lives : 9);
}

static u8 energy_to_segments(u8 energy)   /* @b5:66B8 */
{
    if (energy == 0) return 0;
    u8 n = energy / 10 + 1;                                 /* energy never exceeds $40 */
    return n < 5 ? n : 5;
}

static void energy_bar_draw(u8 energy, u16 *cell, u16 colour)   /* @b5:6687 */
{
    u8 n = energy_to_segments(energy);
    for (u8 i = 0; i < 5; i++) *cell++ = colour | (i < n ? 0x61 : 0x60);
}

void hud_draw_energy(void)   /* @b5:6664 */
{
    energy_bar_draw(player1.energy, &fg[29][5], 0xC000);
    energy_bar_draw(player2.energy, &fg[29][25], 0x0000);
}

/* a hold hurts: the partner of x loses a points */
void damage_partner(obj *x, u8 a)   /* @b5:66CA */
{
    obj *y = ptr(x->partner);
    y->energy = sub_floor0(y->energy, a);
    hud_draw_energy();
}

static void sound_play_b5(u8 a)   /* @b5:66E2 */
{
    if (in_game || dsw1 & 4) sound_latch = a;
}

/* ======================================================= contact with items ======================================================= */
static const u8 item_pickup_states[15] = { LIFT_ITEM, 0xFF, 0xFF, LIFT_ITEM, LIFT_ITEM, PICK_UP, PICK_UP, PICK_UP, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, PICK_UP };  /* @b5:6881 */
static const u8 item_hit_scores[18] = { 0x0B, 0xFF, 0xFF, 0x0B, 0x0B, 0x11, 0x0E, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x0B, 0xFF, 0xFF, 0xFF };             /* @b5:6890 index of score_tbl */

/* a short flash 16 pixels to the left of and 32 above x (item kind 8) */
void spawn_item8(const obj *x)   /* @b5:755D */
{
    for (int i = 0; i < 16; i++) {
        obj *y = ITEM(i);
        if (y->on & 0x80) continue;
        y->on = 0x80; y->kind = 8; y->type = 0x20; y->pose = 2;
        y->x = x->x - 0x10; y->y = x->y; y->z = x->z + 0x20;
        y->timer = 0;
        return;
    }
}

void item8_update(obj *x)   /* @b5:759A */
{
    if (++x->timer >= 4) x->on = 0;
}

/* the moving item y hits x; x->damage was set by the contact routine of the kind (b0:7B2D) */
static void item_hit(obj *x, obj *y)   /* @b5:67F4 */
{
    TOUCH(y) &= 0x93;                                       /* forget b6, b5, b3 and b2 - too early, see the score below */
    u8 side = (s16)(y->x - x->x) < 0 ? 0x80 : 0;            /* the item is on the left */
    u8 reaction = x->facing != side;
    if ((x->vx >> 8 & 0xFF) == side) reaction ^= 1;         /* compares the whole high byte of the X speed, not only its sign: equal only for
                                                             * 0..$FF from the right and $80xx from the left. @b5:6810 */
    x->state = KNOCKED;
    x->react = reaction;
    x->energy = sub_floor0(x->energy, x->damage);
    u8 kind = y->kind & 0x3F;
    if (x->type >= 2 && item_hit_scores[kind] != 0xFF)      /* bug: b5 (player 2) was cleared above, so player 1 always gets the points. @b5:684E */
        far_score_add(item_hit_scores[kind], TOUCH(y) & 0x20 ? &player2 : &player1);
    if (kind == K_KNIFE) {
        y->state = 0x11;                                    /* the knife disappears */
        if (y->hold & 0x80) {                               /* carried: never, both callers have sorted that out. @b5:6868 */
            obj *u = ptr(y->holder);
            x->hold = 0;                                    /* the item was meant */
            y->holder = 0; u->item = 0; u->weapon = 0;
            item6_free_n--;
        }
    }
}

static bool no_contact_damage(u8 kind) { return kind == 7 || kind == 0x0E || kind == K_DYNAMITE; }

void enemy_item_contact(obj *x)   /* @b5:66F1 */
{
    obj *y = ptr(x->item_touched);
    if (y->hold & 0x80 || !(TOUCH(x) & 0x80)) return;       /* carried, or no contact */
    if (y->kind == 9) spawn_item8(x);
    if (!(TOUCH(x) & 2)) return;                            /* the item does not move */
    if (no_contact_damage(y->kind) || TOUCH(y) & 8) return; /* enemies do not hurt each other */
    item_hit(x, y);
}

void player_item_contact(obj *x)   /* @b5:6730 */
{
    if (STATE(x) == KNOCKED && x->react == 8) return;       /* dying */
    if (!(TOUCH(x) & 0x80)) return;
    obj *y = ptr(x->item_touched);
    if (y->hold & 0x80) return;
    if (y->kind == 9) spawn_item8(x);

    if (TOUCH(x) & 2) {                                     /* it moves. @b5:67B1 */
        if (STATE(x) == ATTACK && (x->pose & 0x7F) == 0x52) return;                          /* is hurling something himself */
        if (no_contact_damage(y->kind) || !(TOUCH(y) & 1)) return;                           /* only while it flies */
        if (TOUCH(y) & 4) {                                 /* thrown by a player: only by the other one. @b5:67E4 */
            u8 bit = x->type == 0 ? 0x20 : 0x40;            /* the bit of the other player */
            if ((TOUCH(y) ^ bit) & 0x60) return;
        }
        item_hit(x, y);
    } else if (x->held & 0x40) {                            /* button 3: pick up. @b5:6781 */
        if (x->weapon || STATE(x) == PICK_UP || STATE(x) == LIFT_ITEM) return;
        u8 s = item_pickup_states[y->kind];
        if (s == 0xFF) return;
        x->state = s;
        x->item = adr(y);
    } else if (x->held & 0x10 && item_pickup_states[y->kind] == LIFT_ITEM) {                 /* button 1: kick a heavy item */
        x->state = ATTACK;
        x->attack = 9;
    }
}

/* bullet of the last boss: players, and enemy type 3 when it starts its jump */
void object_bullet_contact(obj *x)   /* @b5:68A2 */
{
    if (!(TOUCH(x) & 0x80)) return;
    obj *y = ptr(x->item_touched);
    if ((y->kind & 0x7F) != 0x0F) return;
    x->state = KNOCKED;
    x->react = 1;
    x->energy = sub_floor0(x->energy, x->damage);           /* damage = the whole energy, b0:7C66 */
    F(y, 0x31) = 2;                                         /* bullet has hit: it ends */
}

/* ======================================================= removing enemies and items ======================================================= */
static u8 *item_counter(u8 kind)                            /* tables @b5:734B and @b5:7352; NULL = kind is not counted */
{
    switch (kind) {
    case 0: return &item0_n; case 3: return &item3_n; case 4: return &item4_n;
    case K_DYNAMITE: return &item5_free_n; case K_KNIFE: return &item6_free_n; default: return NULL;
    }
}
static void item_uncount(const obj *y) { u8 *n = item_counter(y->kind); if (n && *n) --*n; }
static void item_free(obj *y) { y->on = 0; y->hold = 0; y->holder = 0; }

/* common to enemy_remove_mission1 and enemy_remove, which has this code twice; enemy_count and the boss flag included */
static void remove_with_item(obj *x)
{
    x->on = 0; F(x, 0x13) = 0; x->cond = 0;
    enemy_count--;
    if (FLAG45(x)) enemy_flag45_n--;
    if (x->kind & 0x80) stage_flags |= 0x80;                /* boss of the mission */
    if (x->weapon) {
        obj *y = ptr(x->item);
        item_free(y);
        x->weapon = 0; x->item = 0;
        item_uncount(y);
    }
}

static void enemy_remove(obj *x)   /* @b5:6E71 */
{
    remove_with_item(x);
}

/* out of the lower edge of the picture by more than $40 */
void enemy_remove_far(obj *x)   /* @b5:68D0 */
{
    if (stage_end_phase || (x->on & 0xC0) != 0xC0) return;
    u16 h = x->y + x->z;
    if ((u16)(cam_y + 0x180) < h) return;                   /* far above: a test of "in the air" without effect follows. @b5:6905 */
    u16 low = h + 0x40;
    if (low >> 8 != 0xFF && low >= cam_y) { x->on |= 0x40; return; }                         /* set already */
    x->on = 0;                                              /* @b5:690E */
    if (x->kind & 0x80) stage_flags |= 0x80;
    enemy_count--;
    if (FLAG45(x)) enemy_flag45_n--;
    if (x->weapon) {                                        /* its item goes without being counted off */
        obj *y = ptr(x->item);
        item_free(y);
        x->weapon = 0; F(x, 0x42) = 0;                      /* only the low byte of the pointer */
    }
}

/* mission 1: the way back behind the lift is closed */
void enemy_remove_mission1(obj *x)   /* @b5:6D61 */
{
    if (mission == 1 && cam_x >= 0x0618 && x->x <= 0x0600) remove_with_item(x);
}

void enemy_remove_mission2(obj *x)   /* @b5:6E57 */
{
    if (section == 0) { if (x->x > 0x1120) enemy_remove(x); }
    else if (cam_y >= 0x0170 && (u16)(x->z + x->y + 0x10) < cam_y) enemy_remove(x);
}

/* x lets go of its item; returns it, flying (state 2). At most one knife and one dynamite dropped by enemies lie around */
static obj *drop_item(obj *x)   /* @b5:6B6C */
{
    obj *y = ptr(x->item);
    x->item = 0; x->pressed = 0; x->weapon = 0;
    y->holder = 0; y->hold = 0;
    y->state = 2;
    y->facing = x->facing;
    TOUCH(y) &= 0x93;
    if (x->type < 2) { TOUCH(y) |= x->type == 0 ? 0x44 : 0x24; return y; }                   /* never: the only caller has enemies */
    TOUCH(y) |= 8;
    u8 kind = y->kind & 0x1F;
    u8 *n = kind == K_DYNAMITE ? &item5_free_n : kind == K_KNIFE ? &item6_free_n : NULL;
    if (n && ++*n >= 2) { --*n; y->on = 0; }
    return y;
}

/* final enemy gone: enemies that have not come into play vanish, the others drop their items */
void enemies_leave(void)   /* @b5:6B2B */
{
    if (!(stage_flags & 0x80) || stage_end_phase) return;
    for (int i = 0; i < 9; i++) {
        obj *x = ENEMY(i);
        if ((x->on & 0xC0) == 0x80) { x->on = 0; enemy_count--; if (FLAG45(x)) enemy_flag45_n--; }
        if (x->weapon) drop_item(x)->state = 1;             /* falls down */
    }
}

/* X range in which items off the screen are kept: { highest, lowest } by mission and area_no */
static const u16 item_keep_ranges[4][5][2] = {              /* pointers @b5:69E3 */
    { { 0x01D4, 0x0020 }, { 0x03C8, 0x01D8 }, { 0x04F0, 0x0380 } },
    { { 0x071E, 0x0510 }, { 0x08A0, 0x071E } },
    { { 0x0A09, 0x0800 }, { 0x0C10, 0x0A10 }, { 0x0F29, 0x0C10 }, { 0x1122, 0x0F30 }, { 0x1430, 0x1126 } },
    { { 0x1A00, 0x1510 }, { 0x1BF0, 0x1510 } },
};

void item_remove_offscreen(obj *x)   /* @b5:6A1B */
{
    if (stage_flags & 0x80) return;
    const u16 *range = item_keep_ranges[mission][area_no];
    if ((u16)(x->x + 0x40) >= cam_x && x->x >> 8 != 0xFF) {                                  /* otherwise far left of the camera: no range test */
        bool left = cam_x >= x->x;
        if (left || range[0] >= x->x) {                     /* beyond the upper limit: remove at once */
            if (!left && (u16)(cam_x + 0x120) >= x->x) return;                               /* in the picture */
            if (range[1] < x->x) return;
        }
    }
    if (x->hold & 0x80) { const obj *h = ptr(x->holder); if (h->on & 0x80 && h->weapon) return; }                /* @b5:6A61 */
    u8 s = STATE(x);
    if (x->kind == K_DYNAMITE && (s == 4 || s == 0x10)) return;                              /* states that end by themselves */
    if (x->kind == K_KNIFE && s == 3) return;
    item_free(x);
    item_uncount(x);
}

/* stage end sequence: items the camera has left behind. The counters are lowered without a test for 0 */
static void items_remove_left(void)   /* @b5:72AD */
{
    for (int i = 0; i < 16; i++) {
        obj *x = ITEM(i);
        if (!(x->on & 0x80) || (x->hold & 0x80 && ptr(x->holder)->on & 0x80)) continue;
        if ((u16)(x->x + 0x10) >= cam_x) continue;
        x->on = 0;
        u8 *n = item_counter(x->kind); if (n) --*n;
    }
}
static void items_remove_above(void)   /* @b5:72F9 */
{
    for (int i = 0; i < 16; i++) {
        obj *x = ITEM(i);
        if (!(x->on & 0x80) || (x->hold & 0x80 && ptr(x->holder)->on & 0x80)) continue;
        if ((u16)(cam_y + 0x110) >= (u16)(x->z + x->y)) continue;
        x->on = 0;
        u8 *n = item_counter(x->kind); if (n) --*n;
    }
}
void items_remove_behind(void)   /* @b5:729B */
{
    if (mission == 1) items_remove_above(); else items_remove_left();
}

/* ======================================================= decisions of the enemies ======================================================= */
static const u8 enemy_throw_attacks[13] = { 0x0C, 0x0C, 0xFF, 0x0D, 0xFF, 0xFF, 0xFF, 0xFF, 3, 2, 0xFF, 3, 2 };    /* @b5:69D6 by type index */

/* knife or dynamite in the hand and the target in line, looking here */
void enemy_throw_item(obj *x)   /* @b5:6945 */
{
    if (x->weapon == 1) { if (item6_free_n >= 1) return; }                                   /* knife */
    else if (x->weapon == 4) { if (item5_free_n >= 1) return; }                              /* dynamite */
    else return;
    bool at_entrance = ENTRANCE(x) == 4 || ENTRANCE(x) == 6;
    if (!(STATE(x) == IDLE || (STATE(x) == AMBUSH && at_entrance))) return;
    if (target_dy >= 8 || target_dx >= 0xE0) return;
    if (target_dx < 0x30) {                                 /* enemy_too_close_to_throw @b5:69C0 */
        if (at_entrance) { x->state = JUMP; F(x, 0x4E) = 3; }
        return;
    }
    if (!far_target_faces_enemy(x)) return;
    /* the original also handles state 7 here (@b5:69A3), which the test above has excluded */
    x->state = ATTACK;
    x->attack = enemy_throw_attacks[type_index(x->type)];
}

/* last boss: machine gun */
void type2_try_shot(obj *x)   /* @b5:6ABD */
{
    if (area_no == 0 || x->type != 2 || x->cond & 0x40 || STATE(x) != IDLE) return;
    u8 s = STATE(target_obj);
    if (s == LYING || s == KNOCKED || s == GET_UP) return;
    if (target_dy >= 8 || target_dx < 0x39) return;
    random_b5();                                            /* would pick one of 8 chances (@b5:6B23), but all of them say yes */
    x->state = ATTACK;
    x->attack = 4;
    x->facing = target_side & 1 ? 0x80 : 0;
}

void enemy_face_target(obj *x)   /* @b5:6BE1 */
{
    ANIM(x) = !(target_side & 2) && (CLIMB(target_obj) & 0x18 || target_dy >= 8);            /* back view: target further back or climbing */
    if ((x->ai_mode & 15) != 3) x->facing = target_side & 1 ? 0x80 : 0;                      /* mode 3 walks to an item */
}

static const u8 ladder_types[13] = { 0, 0, 0xFF, 0, 0xFF, 0xFF, 0xFF, 0xFF, 0, 0, 0xFF, 0, 0 };                     /* @b5:6C3E 0 = can climb */

static void enemy_ladder_start(obj *x, obj *y)   /* @b5:6C4B */
{
    u8 phase = 2;                                           /* up */
    s16 dz = y->z - x->z;
    if (dz == 0) return;
    if (dz < 0) { if ((u16)-dz < 0x60) return; phase = 3; } /* down */
    else if (dz < 0x38) return;
    if (!(touch_probes & 15)) return;                       /* nothing to climb here */
    if (x->weapon && (x->type < 2 || !(x->weapon < 3 || x->weapon == 4 || x->weapon == 7))) return;                 /* heavy item */

    F(x, 0x32) &= 0xBF;
    u8 mode = 0;                                            /* surfaces 1 and 3 */
    if (col_surface == 2) {                                 /* fence. @b5:6CB3 */
        mode = x->z & 0xFF;                                 /* by accident: D is used for the compare */
        if (x->z >= 0x110 && x->z < 0x160) { x->x = move_old_x; x->y = move_old_y; return; }
    } else if (col_surface != 1 && col_surface != 3) { F(x, 0x32) |= 0x40; mode = 0x80; }    /* $0F, ladder of mission 2 */
    u8 list = mode & 15;                                    /* 0 in play */
    if ((&climb_users)[list] >= list + 1) return;           /* one climber at a time */
    (&climb_users)[list]++;
    x->ai_mode = mode;
    ANIM(x) = phase;
    x->state = CLIMBING;
    CLIMB(x) |= list == 0 ? 0x18 : 0x10;                    /* so a fence is climbed like a ladder */
    x->partner = adr(y);
}

void enemy_try_ladder(obj *x)   /* @b5:6C1A */
{
    if (ladder_types[type_index(x->type)] == 0 && STATE(x) != CLIMBING) enemy_ladder_start(x, target_obj);
}

/* mission 2, ladder of section 1: AI mode $0F for enemies that still have the ladder bit, unless a player is on a ladder */
void enemy_mode_f_check(obj *x)   /* @b5:6D17 */
{
    if (mission != 2 || section != 1 || cam_x < 0x1100 || cam_y >= 0x0120) return;
    if ((CLIMB(&player1) | CLIMB(&player2)) & 8) return;
    if (ladder_types[type_index(x->type)] || (x->ai_mode & 15) == 15) return;
    if (CLIMB(x) & 8) x->ai_mode = 15;
}

/* the clock shows 0: player x dies */
void player_time_over(obj *x)   /* @b5:6DD0 */
{
    if (clock_hi || clock_lo) return;
    u8 s = x->state & 0x7F;
    if (s == KNOCKED) return;
    if (s == IDLE) {
        if (ANIM(x) >= 2) { x->state = KNOCKED; x->react = 1; return; }                      /* climbs: falls off first */
    } else {
        if (x->cond & 0x40) return;                         /* wait for the landing */
        x->status = s & 0xF7;                               /* a slip: the status was meant to be read first. No effect. @b5:6E02 */
        if (s == HOLD_FRONT || s == ATTACK2 || s == HOLD_BEHIND) {
            obj *y = ptr(x->partner);
            y->hold &= 0xF9;
            if (y->type < 2) { y->state = KNOCKED; y->react = 8; y->energy = 0; }
            else y->state = IDLE;
        }
    }
    x->state = KNOCKED; x->react = 8; x->energy = 0;        /* 8 = death. @b5:6E40 */
    x->hold &= 0xF9;
}

/* ======================================================= ranking by distance ======================================================= */
typedef struct { u8 distance, enemy; } pair;
typedef struct { u8 n; pair e[9]; } rank_list;              /* 1 + 18 bytes, $0080, $0093, $00A6, $00B9 */
extern rank_list near_p1, far_p1, near_p2, far_p2;
extern u16 p1_nearest_enemy, p2_nearest_enemy;              /* +$3C of the players */
extern u8 p1_near_enemies[3], p2_near_enemies[3];           /* +$54 */

static void rank_add(rank_list *near, rank_list *far, const u8 dist[2])
{
    u8 d = dist[0];
    rank_list *l = far;
    if (d < 0x40) {
        l = near;
        d = (u16)(dist[0] * dist[0] + dist[1] * dist[1]) >> 8;                               /* 16 bits: wraps when dist[1] is $F8 or more. @b5:6EE5 */
    }
    l->e[l->n++] = (pair){ d, enemy_index };
}
void rank_add_p1(const obj *x)   /* @b5:6ED3 */
{ rank_add(&near_p1, &far_p1, x->dist1); }
void rank_add_p2(const obj *x)   /* @b5:6F1A */
{ rank_add(&near_p2, &far_p2, x->dist2); }

/* two players: only the nearer one gets the enemy */
void rank_add_nearer(const obj *x)   /* @b5:6F61 */
{
    bool first = x->dist1[0] != x->dist2[0] ? x->dist1[0] < x->dist2[0] : x->dist1[1] < x->dist2[1];
    if (first) rank_add_p1(x); else rank_add_p2(x);
}

/* bubble sort, nearest first; equal distances are decided by the depth */
static void rank_sort(rank_list *l, int player)   /* @b5:6FAA */
{
    bool swapped = l->n != 0;
    while (swapped) {
        swapped = false;
        for (u8 i = 0; i + 1 < l->n; i++) {
            pair a = l->e[i], b = l->e[i + 1];
            const obj *ea = ENEMY(a.enemy), *eb = ENEMY(b.enemy);
            u8 da = player ? ea->dist2[1] : ea->dist1[1], db = player ? eb->dist2[1] : eb->dist1[1];
            if (b.distance < a.distance || (b.distance == a.distance && db < da)) { l->e[i] = b; l->e[i + 1] = a; swapped = true; }
        }
    }
}
void rank_sort_all(void)   /* @b5:6F7F */
{
    rank_sort(&near_p1, 0); rank_sort(&far_p1, 0); rank_sort(&near_p2, 1); rank_sort(&far_p2, 1);
}

/* Rank for enemy number n, target = player p (0 or 1). *next = next free rank of that player. The original has this text four times
 * (@b5:7011, @b5:708A and both halves of @b5:7103). b7 of rank: used, no new choice of the AI mode ($BAB2) */
static void rank_assign(u8 n, int p, u8 *next)
{
    obj *x = ENEMY(n), *pl = p ? &player2 : &player1;
    x->hitflags = p ? x->hitflags | 0x40 : x->hitflags & 0xBF;
    u8 old = x->rank & 0x7F;
    bool sits_out = (x->ai_mode & 0x7F) == 6 || STATE(x) == LYING;                           /* circling or on the floor: keeps its rank */
    if (old != *next) {
        if (x->kind & 0x80) { if (old) x->rank = 0; return; }                                /* boss: always rank 0 */
        if (!sits_out) x->rank = *next;
    }
    if (x->z != pl->z) { x->rank = 0x80; return; }          /* on another level */
    u8 r = x->rank & 0x7F;
    if (r == 0) *(p ? &p2_nearest_enemy : &p1_nearest_enemy) = adr(x);
    if (r < 3) (p ? p2_near_enemies : p1_near_enemies)[r] = n;
    if (!sits_out) ++*next;
}

/* The callers in bank 1 keep the next ranks in tmp0/tmp1 and count the entries; **e = enemy number of the pair at hand */
void rank_assign_p1(const u8 **e, u8 *next, u8 *done)   /* @b5:7011 */
{ rank_assign(**e, 0, next); *e += 2; ++*done; }
void rank_assign_p2(const u8 **e, u8 *next, u8 *done)   /* @b5:708A */
{ rank_assign(**e, 1, next); *e += 2; ++*done; }
void rank_assign_both(const u8 **e, u8 next[2], int player, u8 *done)   /* @b5:7103 */
{ rank_assign(**e, player, &next[player]); *e += 2; ++*done; }

/* enemy_ptr_from_index @b5:71F3 = ENEMY(n) */

/* ======================================================= GO sign ======================================================= */
extern u8 sign_active, sign_on, sign_timer, sign_count;
static const u8 sign_times[2] = { 0x10, 0x20 };             /* @b5:7258 passes dark, lit */
static const u8 sign_tiles[4][4] = { { 0x7A, 0x7B, 0x7C, 0x7D }, { 0x81, 0x82, 0x83, 0x84 }, { 0x85, 0x86, 0x87, 0x88 }, { 0x89, 0x8A, 0x8B, 0x8C } };  /* @b5:728A */

void sign_draw(bool on)   /* @b5:725A */
{
    for (int r = 0; r < 4; r++) for (int c = 0; c < 4; c++) fg[10 + r][22 + c] = on ? 0x6300 | sign_tiles[r][c] : 0;
}

void sign_update(void)   /* @b5:7203 */
{
    if (!sign_active) return;
    if (!(sign_active & 0x80)) { sign_active |= 0x80; sign_on = sign_timer = sign_count = 0; }
    if (++sign_timer < sign_times[sign_on]) return;
    sign_on ^= 1;
    sign_timer = 0;
    if (sign_on) { sign_count++; sound_play_b5(0x12); }
    sign_draw(sign_on);
    if (sign_count >= 4) { sign_active = 0; sign_draw(false); }                              /* the fourth time it is only heard */
}

/* ======================================================= attacks ======================================================= */
/* Calls to wait before attack x->attack of a type starts (tables @b5:73A9). All 1, except the jump kicks: type 8 attack 1 and type 9 attack 5 */
static u8 attack_delay(u8 type, u8 m, u8 attack)
{
    static const u8 jump_kick[4] = { 0x10, 0x10, 0x0C, 0x01 };                               /* by mission */
    return (type == 8 && attack == 1) || (type == 9 && attack == 5) ? jump_kick[m] : 1;
}

void attack_prepare(obj *x)   /* @b5:735C */
{
    F(x, 0x3F) = attack_delay(x->type, mission, x->attack);
    F(x, 0x3E) |= 0x80;                                     /* loaded */
    if ((x->type == 3 || x->type == 0x0A) && (x->attack == 4 || x->attack == 0x13)) {        /* backward attacks: turn the back to the target */
        x->facing ^= 0x80;
        x->pose ^= 0x80;
    }
}

/* true = strike now */
bool attack_wait(obj *x)   /* @b5:7537 */
{
    if (--F(x, 0x3F) == 0) { F(x, 0x3E) = 0; return true; }
    x->speed = 0;
    if (target_dy >= 6 || target_dx >= 0x2C) { x->state = IDLE; x->ai_mode = 0; }            /* target has gone */
    return false;
}

/* an attack that only shows n poses one after the other */
static void pose_sequence(obj *x, const u8 *pose, const u8 *time, int stride, u8 n)
{
    if (!(x->state & 0x80)) { far_state_begin(x); x->pose = pose[0] | x->facing; x->timer = time[0]; }
    if (--x->timer) return;
    if (++x->step >= n) { x->state = IDLE; return; }
    x->pose = pose[x->step * stride] | x->facing;
    x->timer = time[x->step * stride];
}

static const u8 type2_attack_0_steps[8] = { 0x21, 3, 0x22, 3, 0x23, 3, 0x24, 3 };            /* @b5:75E2 pose, calls */
static const u8 type2_attack_1_steps[8] = { 0x24, 3, 0x23, 3, 0x22, 3, 0x21, 3 };            /* @b5:7625 */
static const u8 type2_attack_2_steps[4] = { 0x27, 3, 0x28, 3 };                              /* @b5:766E */
static const u8 type2_attack_3_steps[4] = { 0x25, 2, 0x26, 15 };                             /* @b5:76AC */

void type2_attack_0(obj *x)   /* @b5:75A7 */
{ pose_sequence(x, type2_attack_0_steps, type2_attack_0_steps + 1, 2, 4); }
void type2_attack_1(obj *x)   /* @b5:75EA */
{ pose_sequence(x, type2_attack_1_steps, type2_attack_1_steps + 1, 2, 4); }
void type2_attack_2(obj *x)   /* @b5:762D */
{
    if (!(x->state & 0x80)) x->facing ^= 0x80;              /* turns round first */
    pose_sequence(x, type2_attack_2_steps, type2_attack_2_steps + 1, 2, 2);
}
void type2_attack_3(obj *x)   /* @b5:7672 */
{ pose_sequence(x, type2_attack_3_steps, type2_attack_3_steps + 1, 2, 2); }

/* types 8 and $22, attack 4 */
void enemy_attack_2c(obj *x)   /* @b5:76B0 */
{
    static const u8 pose[3] = { 0x2C, 0x2D, 0x2E }, time[3] = { 3, 3, 8 };                   /* @b5:76F6 @b5:76F9 */
    if (!(x->state & 0x80) && x->weapon == 2) { far_state_begin(x); x->state = IDLE; return; }
    pose_sequence(x, pose, time, 1, 3);
}

/* types 4-7, attack 2 */
void enemy_attack_43(obj *x)   /* @b5:76FC */
{
    static const u8 pose[4] = { 0x43, 0x44, 0x45, 0x46 };                                    /* @b5:7741 */
    static const u8 time[4][4] = { { 4, 4, 4, 5 }, { 3, 3, 3, 4 }, { 2, 2, 2, 3 }, { 2, 2, 2, 2 } };       /* @b5:7745 by mission */
    pose_sequence(x, pose, time[mission], 1, 4);
}

/* last boss, attack 4: one bullet every 4 calls while the target is in line */
void type2_attack_shoot(obj *x)   /* @b5:7755 */
{
    static const u8 pose[2] = { 0x1F, 0x20 };               /* @b5:77F9 */
    if (STATE(target_obj) == LYING) goto stop;
    x->facing = target_side & 1 ? 0x80 : 0;
    if (!(x->state & 0x80)) {
        far_state_begin(x);
        x->pose = pose[0] | x->facing;
        x->timer = 2;
        x->speed = 0;
        far_bullet_spawn(x->x + (x->facing ? -0x20 : 0x20), x->y, x->z + 0x29, 0x40 | x->facing);
        if (F(x, 0x31) == 0) { sound_play_b5(0x96); F(x, 0x31) = 1; }                        /* one sound per burst */
    }
    if (--x->timer) return;
    if (++x->step < 2) { x->pose = pose[x->step] | x->facing; x->timer = 2; return; }
    if (target_dy < 0x0C && (u16)(cam_x + 0x10) < x->x && (u16)(cam_x + 0xF0) >= x->x) { x->state = ATTACK; return; }      /* next shot. @b5:77EC */
stop:
    F(x, 0x31) = 0;
    x->state = IDLE;
}

/* b5_unused_rts @b5:729A: empty. @b5:77FB-$7FFF: rest of a CP/M system of the development computer, not part of the game. */
