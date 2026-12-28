/* Core helpers and mission events: bank 0, $4000-$5834.
 *
 *   1  motion of objects (called once per frame for every object by the state routines)
 *   2  angle, distance and direction between objects, random numbers
 *   3  clearing, sprite list, timed messages, flip screen
 *   4  score, controls, sound, palette queue
 *   5  title picture of the attract mode
 *   6  scroll areas: which part of a mission can be scrolled, and what ends it
 *   7  mission events: go sign, door with an enemy, gate with the boss
 *
 * Left out, never executed (no caller, or only an unused stub in the fixed ROM): sound_queue_old @b0:4285, input_record @b0:4492, object_delta_xyz @b0:460A,
 * object_angle_old @b0:4652, draw_list_add_old @b0:4736, byte_queue_old_add @b0:47CA, speed_x_halve @b0:47E3, speed_x_min_one @b0:47E9,
 * msg_slot_add_old @b0:488C, div16 @b0:48B1, div16_8 @b0:48EB, div8 @b0:4921, mul16 @b0:4950. See the comments in the listing.
 * $4000-$401D are jumps to the routines below, for the bank call stubs. */
#include "dd.h"
#define random rom_random                                           /* the C library has a function of this name */

/* ---------------------------------------------------------------- 1 motion */

/* Positions are 24 bit, 16.8 fixed point: a word and a fraction byte that is kept elsewhere in the record. Speeds are signed 8.8, pixels per frame. */
static void add_speed(u16 *pos, u8 *frac, s16 v)
{
    uint32_t p = ((uint32_t)*pos << 8 | *frac) + (uint32_t)(int32_t)v;
    *pos = (u16)(p >> 8); *frac = (u8)p;
}

/* per octant: b0 = which component is the ramp (0 = X, 1 = the other one), b7 = the ramp falls */
static const u8 octant_tbl[8] = { 0x00, 0x81, 0x01, 0x80, 0x00, 0x81, 0x01, 0x80 };     /* @b0:41B7 */

/* Angle 0 = +Y (away from the viewer), $40 = +X, $80 = -Y, $C0 = -X. No sine table: one component is $20 * speed, the other a linear ramp,
 * so speed 8 = 1 pixel per frame straight on and 1.41 pixels on the diagonals. */
static void angle_to_velocity(u8 angle, u8 speed, s16 *vx, s16 *vy)   /* @b0:4159 */
{
    u8 oct = octant_tbl[angle >> 5], ramp = angle & 0x1F;
    if (oct & 0x80) ramp = 0x20 - ramp;
    u8 x = oct & 1 ? 0x20 : ramp, y = oct & 1 ? ramp : 0x20;
    *vx = (s16)(x * speed); *vy = (s16)(y * speed);
    if (angle >= 0x80) *vx = -*vx;                                  /* @b0:419B left half */
    if (angle >= 0x40 && angle < 0xC0) *vy = -*vy;                  /* @b0:41AC lower half */
}

static void move_xz(obj *o)   /* @b0:403A mode 0: reached only by records that have just been freed (flags = 0) */
{
    add_speed(&o->x, &o->xf, o->vx);
    uint32_t z = ((uint32_t)o->z << 8 | o->zf) + (u16)o->vz;        /* unsigned: no sign extension yet */
    if (o->vx < 0) z += 0xFF0000;                                   /* @b0:4067 BUG: extends by the sign of vx instead of vz */
    o->z = (u16)(z >> 8); o->zf = (u8)z;
}

static void move_angle_xy(obj *o)   /* @b0:4073 mode 1: walking, bullets */
{
    s16 vx, vy;
    angle_to_velocity(o->dir, o->speed, &vx, &vy);
    add_speed(&o->x, &o->xf, vx);
    add_speed(&o->y, &o->yf, vy);
}

static void move_ballistic(obj *o)   /* @b0:40B2 modes 2 and 3 */
{
    add_speed(&o->x, &o->xf, o->vx);
    if ((o->on & 0x0F) == 3) add_speed(&o->z, &o->zf, (s16)-o->vz); /* @b0:40D6 mode 3 is set nowhere */
    else                     add_speed(&o->z, &o->zf, o->vz);
    o->vz = (s16)(o->vz - o->gravity);                              /* @b0:4110 no lowest value; landing is found by the map collision */
}

static void move_angle_xz(obj *o)   /* @b0:411A mode 4, set nowhere */
{
    s16 vx, vz;
    angle_to_velocity(o->dir, o->speed, &vx, &vz);
    add_speed(&o->x, &o->xf, vx);
    add_speed(&o->z, &o->zf, vz);
}

void object_move(obj *o)   /* @b0:401E */
{
    static void (*const object_move_tbl[5])(obj *) = { move_xz, move_angle_xy, move_ballistic, move_ballistic, move_angle_xz };   /* @b0:4030 */
    object_move_tbl[o->on & 0x0F](o);                               /* no range check */
}

void speed_x_negate(obj *o)   /* @b0:47DB */
{
    o->vx = (s16)-o->vx;
}

static const struct { s16 vz, vx; u16 gravity; } ballistic_tbl[15] = {   /* @b0:482E presets, facing right */
    { 0x0100,  0x0100, 0x90 }, { 0x0100, -0x0100, 0x90 }, { 0x0100, 0x0000, 0x90 }, { 0x0800, 0x0300, 0xC0 },
    { 0x0100,  0x0000, 0x90 }, { 0x0600,  0x0200, 0x90 }, { 0x0100, 0x0300, 0x90 },
    { 0x0000,  0x0000, 0x50 },                  /*  7 falls into a pit */
    { 0x0A00,  0x0200, 0xD0 },                  /*  8 enemy jumps */
    { 0x0900,  0x0200, 0x100 },                 /*  9 enemy jump kick */
    { 0x0700,  0x0000, 0xE0 },
    { 0x09F0,  0x0200, 0x100 },                 /* 11 player jumps */
    { 0x0700,  0x0000, 0xE0 },                  /* 12 player jumps on the spot */
    { 0x0700,  0x0000, 0xE0 },
    { 0x0000,  0x0180, 0x50 },                  /* 14 pit of mission 1 */
};

void ballistic_start(obj *o, u8 preset)   /* @b0:4804 */
{
    o->vz = ballistic_tbl[preset].vz;
    o->vx = ballistic_tbl[preset].vx;           /* the caller negates it when the object faces left */
    o->gravity = ballistic_tbl[preset].gravity;
    o->on = (o->on & 0xF0) | 2;
}

/* ---------------------------------------------------------------- 2 geometry, random numbers */

typedef struct { u8 signs; u16 dx, dy; } delta;                     /* signs: b0 = other one is further left, b1 = nearer to the viewer */

delta object_delta_xy(const obj *o, const obj *other)   /* @b0:45D7 */
{
    delta d = { 0 };
    d.dy = other->y - o->y; if ((s16)d.dy < 0) { d.signs |= 2; d.dy = -d.dy; }
    d.dx = other->x - o->x; if ((s16)d.dx < 0) { d.signs |= 1; d.dx = -d.dx; }
    return d;
}

/* index: b3 = left, b2 = towards the viewer, b1-0 = class: 0 mostly Y, 1 and 3 diagonal, 2 mostly X */
static const u8 direction8_tbl[16] = {   /* @b0:4726 */
    0x00, 0x20, 0x40, 0x20,   0x80, 0x60, 0x40, 0x60,   0x00, 0xE0, 0xC0, 0xE0,   0x80, 0xA0, 0xC0, 0xA0 };

u8 object_direction8(const obj *o, const obj *other)   /* @b0:46E0 result: angle in steps of $20 */
{
    delta d = object_delta_xy(o, other);
    u8 i = (d.signs & 1 ? 8 : 0) | (d.signs & 2 ? 4 : 0);
    if (d.dx >= d.dy) i += d.dx / 2 >= d.dy ? 2 : 3;                /* @b0:4706 */
    else              i += d.dy / 2 >= d.dx ? 0 : 1;                /* @b0:4713 */
    return direction8_tbl[i];
}

/* true = in the picture or at most 32 pixels outside. The ROM returns the opposite in the carry. */
bool object_on_screen(const obj *o)   /* @b0:46A3 */
{
    u16 h = o->y + o->z;                                            /* height in the picture */
    if ((u16)(o->x + 0x20) >> 8 == 0xFF) return true;               /* @b0:46B4 X from -$120 to -$21 counts as visible */
    if ((u16)(o->x + 0x20) < cam_x) return false;
    if ((u16)(cam_x + 0x120) < o->x) return false;
    if ((u16)(h + 0x20) >> 8 == 0xFF) return true;
    if ((u16)(h + 0x20) < cam_y) return false;
    return (u16)(cam_y + 0x120) >= h;
}

extern u8 rng_0, rng_1, rng_2, rng_3;

/* four steps of a 24 bit rotation with a counter mixed in; also called with every read of a joystick */
u8 random(void)   /* @b0:45B1 */
{
    unsigned c = 0, n;                                              /* c = carry */
    rng_0++; rng_2++;
    for (int i = 0; i < 4; i++) {
        n = rng_1 & 1; rng_1 = (u8)(rng_1 >> 1 | c << 7); c = n;
        n = rng_2 & 1; rng_2 = (u8)(rng_2 >> 1 | c << 7); c = n;
        n = rng_3 & 1; rng_3 = (u8)(rng_3 >> 1 | c << 7); c = n;
        if (!c) { n = rng_2 + rng_0; rng_2 = (u8)n; c = n >> 8; }   /* the carry goes into the next rotation */
    }
    n = rng_1 + rng_3 + c; rng_3 = (u8)n;
    return (u8)(rng_3 + rng_2 + (n >> 8));                          /* @b0:45D3 */
}

/* ---------------------------------------------------------------- 3 clearing, sprites, messages, screen */

extern u8 ram[0x1000], palette_lo[0x200], palette_hi[0x200];        /* CPU addresses $0000, $1000, $1200 */
extern u16 fg_vram[0x400], bg_vram[0x400];                          /* $1800 text layer 32 x 32, $3000 background map */
extern u8 com_sprites[76][5], sprite_ram[0x180], com_sprite_n, draw_list_n;     /* $2081 list made by the sprite CPU, $2800, $21FD */
extern u8 bank_shadow, IO_BANKSWITCH, IO_SCROLLX_LO, IO_SCROLLY_LO, IO_SOUNDLATCH;
extern const volatile u8 IO_P1[2], IO_EXTRA, IO_DSW0, IO_DSW1;

void mem_clear(void *p, u16 n)   /* @b0:41BF n = 0 would clear 65536 bytes */
{
    u8 *b = p;
    do *b++ = 0; while (--n);
}
void clear_zp_tail(void) { mem_clear(ram + 0x20, 0xE53); }   /* @b0:41C9 $0020-$0E72: all but scratch bytes and high score table */
void clear_bg_vram(void) { mem_clear(bg_vram, 0x800); }   /* @b0:41D6 */
void clear_fg_vram(void) { mem_clear(fg_vram, 0x800); }   /* @b0:41E3 */

/* blank the entries which the list of the last frame (old_n sprites) had and the new one does not have */
void sprites_hide_rest(u8 old_n)   /* @b0:41F0 */
{
    for (int i = old_n; i > com_sprite_n; i--) for (int k = 0; k < 5; k++) com_sprites[i - 1][k] = 0;
}

void clear_sprites(void)   /* @b0:4213 */
{
    com_sprite_n = 0; draw_list_n = 0;
    player1.on = 0;                                                 /* player 2 is cleared by the caller @8291 */
    sprites_hide_rest(76);
    mem_clear(sprite_ram, 0x180);
}

void copy_sprites(void)   /* @b0:4231 in the vertical blank */
{
    for (int i = 0; i < 76 * 5; i++) sprite_ram[i] = com_sprites[0][i];
}

extern struct { u8 text, frames, x, y; } msg_slots[8];              /* $0060; only the unused msg_slot_add_old would fill it */
extern void far_text_print(u8 text, u16 x, u16 y);                  /* b7 of text = erase; X and Y are ignored in this version */

void msg_slots_run(void)   /* @b0:4242 */
{
    for (int i = 0; i < 4; i++) {
        if (!msg_slots[i].text) continue;                           /* @b0:4257 always */
        if (msg_slots[i].text & 0x80 && --msg_slots[i].frames) continue;
        far_text_print(msg_slots[i].text, msg_slots[i].x, msg_slots[i].y);
        msg_slots[i].text ^= 0x80;                                  /* printed: wait for the erase; erased: free */
        if (!(msg_slots[i].text & 0x80)) msg_slots[i].text = 0;
    }
}

void flip_screen_set(void)   /* @b0:42B4 */
{
    u8 upright = 1;                                                 /* the cabinet switch (b6) is tested without an effect */
    if (~IO_DSW0 & 0x80) upright ^= 1;
    bank_shadow |= upright << 2;                                    /* @b0:42CA can only set the bit */
    IO_BANKSWITCH = bank_shadow;
}

/* ---------------------------------------------------------------- 4 score, controls, sound, palette */

extern u8 hiscore[3];                                               /* BCD */
extern void far_print_number_fc78(u8 field);                        /* fields of @b5:64C7: 0 score 1, 1 high score, 5 score 2 */
extern void far_hud_draw_lives(void);

void sound_play(u8 code)   /* @b0:44CD */
{
    if (in_game || IO_DSW1 & 4) IO_SOUNDLATCH = code;               /* demo sound switch */
}

static const u8 bonus_first_tbl[4] = { 0x03, 0x04, 0x02, 0x04 };    /* @b0:43B3 first extra life at 30000, 40000, 20000, 40000 */
static const u8 bonus_step_tbl[4] = { 0x06, 0x08, 0x08, 0x08 };     /* @b0:43BB next ones every 60000 or 80000; settings 2 and 3 give only one */

/* Points / 10 (the ROM has three BCD bytes per entry). Used by the game: 5 = 50, $0A = 100, $0B = 200, $0C = 300, $0D-$16 for items, $15/$17/$1A = bonus
 * of the missions 0-2, $2D = 180. */
static const u16 score_tbl[46] = {   /* @b0:43BF */
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9,   10, 20, 30, 40, 50, 60, 70, 80, 90,   100, 200, 300, 400, 500, 600, 700, 800, 900,
    1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000,   10000, 20000, 30000, 40000,   15, 150, 50000, 12, 18 };

static u8 bcd_add(u8 a, u8 b, u8 *carry)                            /* ADCA + DAA */
{
    unsigned lo = (a & 15) + (b & 15) + *carry, hi = (a >> 4) + (b >> 4);
    if (lo > 9) { lo -= 10; hi++; }
    *carry = hi > 9; if (hi > 9) hi -= 10;
    return (u8)(hi << 4 | lo);
}

void score_add(obj *player, u8 entry)   /* @b0:42D3 */
{
    if (!in_game) return;
    unsigned v = score_tbl[entry];                                  /* to three BCD bytes, as they stand in the ROM */
    u8 add[3] = { (u8)(v / 10000 % 10 << 4 | v / 1000 % 10), (u8)(v / 100 % 10 << 4 | v / 10 % 10), (u8)(v % 10 << 4) };
    u8 c = 0, *s = player->score;
    for (int i = 2; i >= 0; i--) s[i] = bcd_add(s[i], add[i], &c);
    if (c) { s[0] = s[1] = 0x99; s[2] = 0x90; }                     /* @b0:4301 */
    far_print_number_fc78(0);
    far_print_number_fc78(5);

    u8 setting = (~IO_DSW1 & 0x30) >> 4, *given = &F(player, 0x4D);  /* extra lives given so far */
    if (!*given || !(setting & 2)) {
        u8 limit = bonus_first_tbl[setting];                        /* in 10000 points, BCD */
        for (u8 n = *given; n; n--) { u8 k = 0; limit = bcd_add(limit, bonus_step_tbl[setting], &k); }  /* @b0:435C BUG: the carry is lost, see bugs/b0a.md */
        if ((s[0] << 8 | s[1]) >= limit << 8) {
            u8 k = 0, lives = bcd_add(player->lives, 1, &k);
            player->lives = k ? 0x99 : lives;                       /* @b0:4381 $99 also stands for "endless" */
            ++*given;
            sound_play(4);
            far_hud_draw_lives();
        }
    }
    if ((s[0] << 16 | s[1] << 8 | s[2]) > (hiscore[0] << 16 | hiscore[1] << 8 | hiscore[2])) {   /* @b0:4391 */
        for (int i = 0; i < 3; i++) hiscore[i] = s[i];
        far_print_number_fc78(1);
    }
}

extern void far_demo_input_read(obj *player);                       /* next pair of the recording: +$5A input, +$5C further frames */

/* b0 down, b1 up, b2 left, b3 right, b4 / b5 / b6 button 1 / 2 / 3; 1 = pressed */
u8 input_read(obj *player)   /* @b0:4449 */
{
    if (!in_game) {
        if (F(player, 0x5C)) F(player, 0x5C)--;
        else far_demo_input_read(player);
        return F(player, 0x5A);
    }
    u8 p = ~IO_P1[cur_player] & 0x3F, r = p & 0x30;
    for (int i = 0; i < 4; i++) if (p >> i & 1) r |= 8 >> i;        /* @b0:446F the port has right at b0 and down at b3 */
    if (~IO_EXTRA & (cur_player ? 4 : 2)) r |= 0x40;                /* @b0:4480 button 3 */
    return r;
}

extern struct { u16 address; u8 lo, hi; } pal_queue[16];            /* $0B80 */
extern struct { u16 address; struct { u8 lo, hi; } c[16]; } pal_queue16[16];    /* $0BC1 */
extern u8 pal_queue_n, pal_queue16_n;
static const u16 palette_group_tbl[3] = { 0x1080, 0x1100, 0x1000 }; /* @b0:4560 sprites, background, text */

/* source colours are words $0GRB; the first plane holds green and red, the second blue. group: b1-0, b7 = whole row of 16. A full queue drops the request. */
void palette_queue_add(const u16 *colours, u8 group, u8 row, u8 number)   /* @b0:44DC */
{
    u16 address = palette_group_tbl[group & 3] + row * 16;
    if (group & 0x80) {
        if (pal_queue16_n >= 16) return;
        u8 e = pal_queue16_n++;
        pal_queue16[e].address = address;
        for (int i = 0; i < 16; i++) { pal_queue16[e].c[i].lo = (u8)(colours[i] >> 4); pal_queue16[e].c[i].hi = (u8)colours[i]; }
    } else {
        if (pal_queue_n >= 16) return;
        u8 e = pal_queue_n++;
        pal_queue[e].address = address + number;
        pal_queue[e].lo = (u8)(*colours >> 4); pal_queue[e].hi = (u8)*colours;
    }
}

void palette_queue_flush(void)   /* @b0:4566 in the vertical blank, last entry first */
{
    for (; pal_queue_n; pal_queue_n--) {
        u16 a = pal_queue[pal_queue_n - 1].address - 0x1000;
        palette_lo[a] = pal_queue[pal_queue_n - 1].lo; palette_hi[a] = pal_queue[pal_queue_n - 1].hi;
    }
    for (; pal_queue16_n; pal_queue16_n--) {
        u16 a = pal_queue16[pal_queue16_n - 1].address - 0x1000;
        for (int i = 0; i < 16; i++) { palette_lo[a + i] = pal_queue16[pal_queue16_n - 1].c[i].lo; palette_hi[a + i] = pal_queue16[pal_queue16_n - 1].c[i].hi; }
    }
}

/* ---------------------------------------------------------------- 5 title picture */

extern void far_delay_frames(u8 frames);
extern void far_intro_palette_load(void);                           /* letter palettes for the brightness title_colour, 0-5 */
extern void far_palette_sets_load_fe36(void);
extern u8 title_init, title_step_n, title_timer, title_colour;      /* $0AF5-$0AF8; mission 1 uses the bytes otherwise */
extern u8 pal_set_spr, pal_set_fg, pal_set_bg;

typedef struct { u16 screen; u8 w, h, attr; u8 tile[]; } text_block;
extern const text_block title_block_1, title_block_2, title_block_3, title_block_4;   /* @b0:4B7A @b0:4BE2 @b0:4C53 @b0:4CC6 */
extern const struct { u16 address; u8 tile[4]; } title_bg_tbl[9];   /* @b0:4D16 */
extern const u8 title_sprite_tbl[9][9];                             /* @b0:4D4C low byte of the sprite code $3xx, $FF = none */

static void text_block_draw(const text_block *b)   /* @b0:4B46 */
{
    u16 *line = fg_vram + (b->screen - 0x1800) / 2;
    const u8 *t = b->tile;
    for (int r = 0; r < b->h; r++, line += 32)
        for (int c = 0; c < b->w; c++, t++) line[c] = *t == 0xFF ? 0 : b->attr << 8 | *t;
}

static void title_letters_draw(void)   /* @b0:4B2E */
{
    static const text_block *const title_block_tbl[4] = { &title_block_1, &title_block_2, &title_block_3, &title_block_4 };
    for (int i = 0; i < 4; i++) text_block_draw(title_block_tbl[i]);
}

static void title_bg_blank(void) { for (int i = 0; i < 0x400; i++) bg_vram[i] = 0x07FF; }   /* @b0:4A97 */

static void scroll_home(void)   /* @b0:4AA5 */
{
    IO_SCROLLX_LO = IO_SCROLLY_LO = 0;
    bank_shadow &= 0xFC; IO_BANKSWITCH = bank_shadow;               /* high bits of the scroll position */
}

static void title_palettes(void)   /* @b0:4AB7 */
{
    pal_set_spr = 4; pal_set_fg = 0; pal_set_bg = 10;
    far_palette_sets_load_fe36();
}

static void title_letters_black(void)   /* @b0:4A7E text rows 1 and 7 */
{
    for (int i = 0; i < 16; i++) palette_lo[0x10 + i] = palette_hi[0x10 + i] = palette_lo[0x70 + i] = palette_hi[0x70 + i] = 0;
}

static void title_bg_draw(void)   /* @b0:4AC7 */
{
    for (int r = 0; r < 9; r++) for (int c = 0; c < 4; c++) bg_vram[(title_bg_tbl[r].address - 0x3000) / 2 + c] = 0x0700 | title_bg_tbl[r].tile[c];
}

static void title_sprites_draw(void)   /* @b0:4AE4 */
{
    u8 *s = sprite_ram;
    for (int r = 0; r < 9; r++) for (int c = 0; c < 9; c++) {
        u8 code = title_sprite_tbl[r][c];
        if (code == 0xFF) continue;
        *s++ = (u8)((13 - r) * 16); *s++ = 0x80; *s++ = 3; *s++ = code; *s++ = (u8)((13 - c) * 16);   /* Y, on, code high, code low, X */
    }
}

static void title_draw_dark(void)   /* @b0:4A58 the letters follow later */
{
    title_bg_blank(); scroll_home(); title_palettes(); title_letters_black(); title_bg_draw(); title_sprites_draw();
}

void title_draw(void)   /* @b0:4A6B start page after a coin */
{
    title_bg_blank(); scroll_home(); title_palettes(); title_bg_draw(); title_sprites_draw(); title_letters_draw();
}

static void title_flash_colour(void)   /* @b0:4A3C colour 12 of background row 0 and sprite row 0: black or yellow */
{
    u8 on = title_colour & 1;
    palette_lo[0x10C] = palette_lo[0x8C] = on ? 0xFF : 0;
    palette_hi[0x10C] = palette_hi[0x8C] = on ? 0x04 : 0;
}

static void title_step_fade_in(void)   /* @b0:49CE */
{
    if (!(title_init & 0x80)) { title_timer = title_colour = 0; title_letters_draw(); far_intro_palette_load(); title_init |= 0x80; }
    if (++title_timer != 12) return;
    title_timer = 0; title_colour++;
    far_intro_palette_load();
    if (title_colour == 5) { title_step_n++; title_init = 0; }
}

static void title_step_flash(void)   /* @b0:4A08 */
{
    if (!(title_init & 0x80)) { title_timer = title_colour = 0; title_init |= 0x80; }
    if (++title_timer != 4) return;
    title_timer = 0; title_colour++;
    title_flash_colour();
    if (title_colour == 10) { title_step_n++; title_init = 0; }
}

static void title_step(void)   /* @b0:49C0 */
{
    if (title_step_n == 0) title_step_fade_in(); else title_step_flash();
}

void title_sequence(void)   /* @b0:49A0 about 132 frames */
{
    title_init = title_step_n = 0;
    title_draw_dark();
    far_delay_frames(0x20);
    for (;;) {
        title_step();
        if (title_step_n == 2) return;
        far_delay_frames(1);
    }
}

/* ---------------------------------------------------------------- 6 scroll areas */

enum { STOP = 0, RIGHT = 1, LEFT = 2, FREE = 3, SCRIPT = 4, END = 0xFF };       /* LEFT occurs in no list; END acts like FREE without limits */
typedef struct { u8 mode; u16 min_x, max_x; } area;

static const area areas_m0[8] = {   /* @b0:4FC2           ends when */
    { RIGHT,  0x0000, 0x00D4 },                         /* cam_x >= $00D4 */
    { STOP,   0x0000, 0xFFFF },                         /* the enemies are dead, next wave */
    { RIGHT,  0x00D4, 0x01CE },                         /* cam_x >= $01CE */
    { FREE,   0x01CE, 0x02C8 },                         /* the enemies are dead, next wave */
    { RIGHT,  0x0000, 0xFFFF },                         /* cam_x >= $0380 */
    { FREE,   0x0380, 0x0400 },                         /* boss; the stage end sequence sets area_done @AF44 */
    { SCRIPT, 0x0000, 0xFFFF }, { END, 0x0000, 0xFFFF } };
static const area areas_m1[6] = {   /* @b0:4FEA */
    { RIGHT,  0x0500, 0xFFFF },                         /* view_x >= $057C */
    { FREE,   0x057C, 0x061E },                         /* the enemies are dead, next wave */
    { FREE,   0x057C, 0xFFFF },                         /* view_x >= $0750 */
    { FREE,   0x0750, 0x0800 },                         /* lift and boss; stage end sequence */
    { SCRIPT, 0x0000, 0xFFFF }, { END, 0x0000, 0xFFFF } };
static const area areas_m2[13] = {   /* @b0:5008 */
    { RIGHT,  0x0800, 0x0909 },                         /* view_x >= $0909 */
    { STOP,   0x0000, 0xFFFF },                         /* the enemies are dead, next wave */
    { RIGHT,  0x0909, 0x0B10 },                         /* cam_x >= $0B10 */
    { STOP,   0x0000, 0xFFFF },                         /* the enemies are dead, next wave */
    { RIGHT,  0x0000, 0x0DE6 },                         /* cam_x >= $0DE6 */
    { FREE,   0x0DE6, 0x0E29 },                         /* the enemies are dead, next wave */
    { RIGHT,  0x0000, 0x1000 },                         /* cam_x >= $1000 */
    { FREE,   0x1000, 0x1022 },                         /* end of the first part; stage end sequence */
    { SCRIPT, 0x0000, 0xFFFF },                         /* scroll_script_m2 sets area_done */
    { RIGHT,  0x0000, 0x1200 },                         /* cam_x >= $1200 */
    { FREE,   0x1200, 0x1241 },                         /* cam_x >= $1241 */
    { RIGHT,  0x0000, 0x1308 },                         /* cam_x >= $1308 */
    { FREE,   0x1308, 0x1329 } };                       /* the enemies are dead. Then area 13 is loaded: it is areas_m3[0] */
static const area areas_m3[7] = {   /* @b0:5049 */
    { RIGHT,  0x0000, 0x18DE },                         /* view_x >= $18DE */
    { FREE,   0x18DE, 0x1905 },                         /* the enemies are dead, next wave */
    { RIGHT,  0x0000, 0x1A05 },                         /* view_x >= $1A05 */
    { FREE,   0x1A05, 0xFFFF },                         /* last boss, duel; with one player the ending sets area_done @B0D2 */
    { SCRIPT, 0x0000, 0xFFFF },                         /* scroll_script_m3 sets area_done */
    { STOP,   0x0000, 0xFFFF }, { END, 0x0000, 0xFFFF } };
static const area *const area_tbl[4] = { areas_m0, areas_m1, areas_m2, areas_m3 };      /* @b0:4FBA */

extern u8 area_done, area_index, scroll_mode, scroll_script_flags, lift_flags, stage_end_phase;
extern u16 scroll_min_x, scroll_max_x, view_x, view_y, view_next_x;
extern s16 view_vx, view_vy;                                        /* 8.8 pixels per frame; view_vy positive = up */
extern u8 gate_flags, gate_timer, gate_frame, gate_boss_flags, gate_boss_step, door_flags;
extern u8 final_spawn_n, bg_anim_state, fade_state, credits_state, wall_enemies_counted, go_sign_shown, mission3_music_done, stage_pal_done, ending_flags, sign_active;

static void area_load(void)   /* @b0:4E56 */
{
    const area *a = &area_tbl[mission][area_index];                 /* no check of the index */
    scroll_mode = a->mode; scroll_min_x = a->min_x; scroll_max_x = a->max_x;
}

void areas_init(void)   /* @b0:4D9D at every mission start */
{
    if (area_no == 0) { area_index = 0; scroll_script_flags = 0; gate_boss_flags = 0; gate_flags = 0; }     /* otherwise go on where the mission was left */
    final_spawn_n = bg_anim_state = gate_flags = door_flags = fade_state = credits_state = wall_enemies_counted = 0;
    go_sign_shown = mission3_music_done = stage_pal_done = 0;       /* @b0:4DC4 $0B1B-$0B1E are cleared too and used nowhere */
    area_load();
}

void area_advance(void)   /* @b0:4E4B first step of the scrolling code */
{
    if (!area_done) return;
    area_done = 0; area_index++;
    area_load();
}

/* ways out: the program moves the view, the wishes of the players are overwritten */
static void scroll_script_m0(void)   /* @b0:4EC5 */
{
    if (view_x < 0x0500) view_vx = 0x100; else scroll_mode = STOP;  /* the stage end sequence waits for STOP */
}

static void scroll_script_m1(void)   /* @b0:4EDA to the lift, and down with it */
{
    view_vx = 0; view_vy = 0;
    if (view_x < 0x0800) { view_vx = 0x100; return; }
    if (!(scroll_script_flags & 0x80)) scroll_script_flags |= 0x80; /* read @AFBC */
    if (view_y > 0x0270) { view_vy = -0x100; return; }
    if ((lift_flags & 3) != 3) return;                              /* @b0:4F18 both players on the lift (or not in the game) */
    if (view_y > 0x0180) view_vy = -0x100; else scroll_mode = STOP;
}

static void scroll_script_m2(void)   /* @b0:4F36 from the first to the second part */
{
    if (!(scroll_script_flags & 1)) {
        if (view_x < 0x1102) { view_vx = 0x100; return; }
        scroll_script_flags |= 1;
    }
    if (view_y > 0x0128) view_vy = -0x100; else area_done ^= 0xFF;
}

static void scroll_script_m3(void)   /* @b0:4F6B ending with one player */
{
    if (view_x > 0x1A05) view_vx = -0x200; else area_done ^= 0xFF;
}

void scroll_mode_apply(void)   /* @b0:4E76 view_vx is the wish of the players at first */
{
    static void (*const scroll_script_tbl[4])(void) = { scroll_script_m0, scroll_script_m1, scroll_script_m2, scroll_script_m3 };   /* @b0:4EBD */
    switch (scroll_mode) {
    case STOP:   view_vx = 0; break;
    case RIGHT:  if (view_vx < 0) view_vx = 0; break;
    case LEFT:   if (view_vx >= 0) view_vx = 0; break;              /* @b0:4EA0 not used */
    case SCRIPT: scroll_script_tbl[mission](); break;
    }
}

static void scroll_limit_right(void) { if (scroll_max_x < view_next_x) view_next_x = scroll_max_x; }   /* @b0:4FA0 */
static void scroll_limit_left(void) { if (scroll_min_x > view_next_x) view_next_x = scroll_min_x; }   /* @b0:4FAD */

void scroll_limit(void)   /* @b0:4F80 after the speed was added */
{
    if (scroll_mode == RIGHT || scroll_mode == FREE) scroll_limit_right();
    if (scroll_mode == LEFT || scroll_mode == FREE) scroll_limit_left();
}

/* ---------------------------------------------------------------- 7 mission events */

static void wave_next(void) { area_no++; go_sign_shown = 0; }   /* @b0:50E2 area_no selects the enemy lists */

static void end_at(u16 pos, u16 x) { if (pos >= x) area_done ^= 0xFF; }         /* 15 copies of this in the ROM, @b0:50CE and following */

static void area_trig_enemies_dead(void)   /* @b0:50DA */
{
    if (enemy_count) return;
    area_done ^= 0xFF; wave_next();
}

static void area_trig_enemies_dead_same_wave(void)   /* @b0:5185 */
{
    if (enemy_count) return;
    area_done ^= 0xFF; go_sign_shown = 0;
}

static void area_trig_m2_wave_end(void)   /* @b0:514B end of the first part of mission 2 */
{
    if (enemy_count || stage_flags & 0x80) return;
    wave_next();
    stage_flags |= 0x80;                                            /* the main loop starts the stage end sequence, which ends the area @AF44 */
}

static void go_sign_check(void)   /* @b0:51AB */
{
    u16 w = mission << 8 | area_no;
    if (stage_flags & 0x80) return;
    if (w >= 0x0301 || w == 0x0002 || w == 0x0101 || w == 0x0203 || w == 0x0204) return;        /* last waves: a stage end sequence follows */
    if (go_sign_shown || enemy_count) return;
    go_sign_shown++; sign_active = 1;
}

static void area_triggers_m0(void)   /* @b0:506C */
{
    go_sign_check();
    switch (area_index) {   /* @b0:508A */
    case 0: end_at(cam_x, 0x00D4); break;
    case 1: case 3: area_trig_enemies_dead(); break;
    case 2: end_at(cam_x, 0x01CE); break;
    case 4: end_at(cam_x, 0x0380); break;
    }
}

static void area_triggers_m1(void)   /* @b0:5071 */
{
    go_sign_check();
    switch (area_index) {   /* @b0:509A */
    case 0: end_at(view_x, 0x057C); break;
    case 1: area_trig_enemies_dead(); break;
    case 2: end_at(view_x, 0x0750); break;
    }
}

static void area_triggers_m2(void)   /* @b0:5076 */
{
    go_sign_check();
    switch (area_index) {   /* @b0:50A4 */
    case 0:  end_at(view_x, 0x0909); break;
    case 1: case 3: case 5: area_trig_enemies_dead(); break;
    case 2:  end_at(cam_x, 0x0B10); break;
    case 4:  end_at(cam_x, 0x0DE6); break;
    case 6:  end_at(cam_x, 0x1000); break;
    case 7:  area_trig_m2_wave_end(); break;
    case 9:  end_at(cam_x, 0x1200); break;
    case 10: end_at(cam_x, 0x1241); break;
    case 11: end_at(cam_x, 0x1308); break;
    case 12: area_trig_enemies_dead_same_wave(); break;
    }
}

static void area_triggers_m3(void)   /* @b0:507B */
{
    go_sign_check();
    switch (area_index) {   /* @b0:50C0 */
    case 0: end_at(view_x, 0x18DE); break;
    case 1: area_trig_enemies_dead(); break;
    case 2: end_at(view_x, 0x1A05); break;
    }
}

/* ---- door in the background, missions 0 and 2: opens once and lets one enemy with a whip out */

extern u8 door_step, door_timer, door_enemy_n, door_released_n, door_request, door_is_open;     /* the last two: interface to the door item of bank 5 */
extern obj *door_enemies[];
extern obj *enemy_record(int i);                                    /* $045E + i * $55 */
extern void object_reset(obj *o);                                   /* @b0:6350 */
extern u8 type_to_index(u8 type);                                   /* @b0:6480 types $22 and $23 become $0B and $0C */
extern u8 enemy_energy(u8 type);                                    /* @b0:6419 by type, mission and difficulty */
extern void give_item(obj *o, u8 item);                             /* @b0:6394 */
extern u16 *far_bg_vram_address(u16 x, u16 y);                      /* @E828 */

extern const u8 door_type_tbl[8][3];                                /* @b0:5304 every row begins with type $0A; the lift uses all columns */
static const u16 door_pos_tbl[2][3] = { { 0x0238, 0x0140, 0x0100 }, { 0x09B8, 0x00E0, 0x0100 } };  /* @b0:531C @b0:532E first of three positions each */
static const struct { u16 left, right, bottom; } door_place_a = { 0x0220, 0x0250, 0x0240 }, door_place_b = { 0x09A0, 0x09D0, 0x01E0 };   /* @b0:5413 @b0:5419 */

static void enemy_set_up(obj *e, u8 type, const u16 pos[3])         /* the same lines in door_enemies_create and boss_create */
{
    object_reset(e);
    F(e, 0x45) = 0;
    e->type = type;
    e->kind = type_to_index(type) - 2;
    e->state = 0x57;                                                /* state $17, b6 set */
    e->x = pos[0]; e->y = pos[1]; e->z = pos[2];
    e->energy = enemy_energy(type);
}

static bool door_enemies_create(void)   /* @b0:5258 */
{
    const u8 *type = door_type_tbl[random() & 7];
    const u16 *pos = door_pos_tbl[mission != 0];
    int wanted = 1, i = 0;                                          /* @b0:527D written for more, but the number is fixed */
    door_enemy_n = 0;
    do {
        while (enemy_record(i)->on & 0x80) if (++i == 8) return door_enemy_n != 0;      /* the ninth record belongs to the boss */
        obj *e = enemy_record(i);
        e->on = 0x81;                                               /* b6 clear: not yet in play */
        enemy_set_up(e, *type++, pos + 3 * door_enemy_n);
        if (door_enemy_n == 0 && e->kind == 8) give_item(e, 7);     /* @b0:52D2 item 7 = whip */
        door_enemies[door_enemy_n++] = e;
        enemy_count++;
    } while (--wanted);
    return true;
}

static void door_step_open(void)   /* @b0:5237 */
{
    if (door_timer) { door_timer--; return; }                       /* never */
    if (!door_enemies_create()) return;                             /* no free record: next frame again */
    door_request = mission ? 0x81 : 0x80;
    door_step++; door_timer = 0;
}

static void door_step_release(void)   /* @b0:5340 */
{
    if (!(door_is_open & 1)) return;
    if (door_timer) { door_timer--; return; }
    door_enemies[door_released_n++]->on |= 0x40;
    if (door_released_n != door_enemy_n) { door_timer = 0x20; return; }   /* never, there is only one */
    door_step++; door_timer = 0x80;
}

static void door_step_close(void)   /* @b0:537B */
{
    if (--door_timer) return;
    door_request = mission ? 0x41 : 0x40;
    door_step++;
}

static void door_step_wait_closed(void)   /* @b0:538F */
{
    if (door_is_open & 1) return;
    door_timer = 0xFF; door_step++;
}

static void door_step_end(void)   /* @b0:539F */
{
    if (--door_timer) return;
    door_step = 0; door_flags |= 1;
}

static void door_tiles_draw(void)   /* @b0:53B0 3 x 5 tiles, repeated because the scrolling code draws over them */
{
    if (frame_count & 3) return;
    u16 left = mission < 2 ? door_place_a.left : door_place_b.left, bottom = mission < 2 ? door_place_a.bottom : door_place_b.bottom;
    bool closed = door_step == 0 || door_step == 4;
    for (int i = 0; i < 15; i++) {                                  /* top row first; @b0:5459 @b0:5477 @b0:5495 */
        u16 *cell = far_bg_vram_address(left + i % 3 * 16, bottom + 0x40 - i / 3 * 16);
        *cell = closed ? (mission < 2 ? 0x0011 : 0x0811) + i : 0;   /* open: empty, the door item is seen there */
    }
}

static void door_spawn_run(void)   /* @b0:51E5 */
{
    static void (*const door_spawn_tbl[5])(void) = { door_step_open, door_step_release, door_step_close, door_step_wait_closed, door_step_end };   /* @b0:522D */
    if (door_flags & 1) return;
    if (!(door_flags & 0x80)) { door_step = door_timer = door_enemy_n = door_released_n = 0; door_flags = 0x80; }   /* @b0:5211 */
    if (cam_x >= (mission < 2 ? door_place_a.right : door_place_b.right)) return;
    if ((u16)(cam_x + 0xC0) < (mission < 2 ? door_place_a.left : door_place_b.left)) return;    /* the steps wait while the door is not in view */
    door_spawn_tbl[door_step]();
    door_tiles_draw();
}

/* ---- gate: mission 2 (the boss comes out of it) and mission 3 (behind the last boss)
 * gate_flags: b7 = please move, b6 = moving, b0 = open. The enemy code (@b1:4949, @b1:56B4) and the stage end sequence (@B030, @B05C) ask in the same way. */

typedef struct { u16 left, bottom, right; u8 ticks, frames, tiles; const u8 *cells; const u16 *frame[4]; } gate;    /* cells: high nibble X, low nibble Y in tiles */
extern const u8 gate_a_cells[30], gate_b_cells[15];                 /* @b0:5718 @b0:5736 5 x 6 and 3 x 5 tiles, top row first */
extern const u16 gate_a_frame0[30], gate_a_frame1[30], gate_a_frame2[30], gate_a_frame3[30];    /* @b0:5745 @b0:5781 @b0:57BD @b0:57F9 closed to open */
extern const u16 gate_b_frame0[15], gate_b_frame1[15], gate_b_frame2[15];                       /* @b0:5835 */
static const gate gate_a = { 0x13A0, 0x0270, 0x13F0, 16, 4, 30, gate_a_cells, { gate_a_frame0, gate_a_frame1, gate_a_frame2, gate_a_frame3 } };   /* @b0:56F4 */
static const gate gate_b = { 0x1AC0, 0x01B0, 0x1AF0, 16, 3, 15, gate_b_cells, { gate_b_frame0, gate_b_frame1, gate_b_frame2 } };   /* @b0:5707 */
extern const gate *gate_rec;
extern u8 spawn_mission, spawn_section;                             /* wave whose enemies are used */

static void gate_init(void)   /* @b0:550A */
{
    gate_flags = gate_timer = gate_frame = gate_boss_step = 0;
    gate_rec = spawn_mission < 3 ? &gate_a : &gate_b;               /* @b0:5538 @b0:56EC */
    if (spawn_mission == 2) enemy_count++;                          /* the boss counts from now on */
    gate_boss_flags = 0x80;
}

static bool boss_create(void)   /* @b0:55C1 */
{
    static const u16 pos[3] = { 0x13C8, 0x0138, 0x0130 };           /* @b0:560D inside the gate */
    obj *b = enemy_record(8);
    if (b->on & 0x80) return false;
    enemy_set_up(b, 7, pos);
    b->on = 0xC1;
    b->kind |= 0x80;                                                /* boss */
    return true;
}

static void gate_boss_trigger(void)   /* @b0:553E */
{
    if (gate_boss_flags & 0x40) return;
    if (mission == 2) {
        if (cam_x <= 0x1300 || enemy_count > 7) return;
        sound_play(3);
        gate_flags = 0x80;
    }
    gate_timer = gate_boss_step = 0;
    gate_boss_flags |= 0x40;
}

static void gate_boss_step_run(void)   /* @b0:5573 */
{
    if (!(gate_boss_flags & 0x80)) return;
    switch (gate_boss_step) {
    case 0: if (gate_flags & 1 && boss_create()) { gate_boss_step++; gate_timer = 0; } break;   /* @b0:5588 */
    case 1: if (++gate_timer >= 0x80) { gate_flags |= 0x80; gate_boss_step++; } break;          /* @b0:559B close it */
    case 2: if (!(gate_flags & 1)) gate_boss_flags |= 1; break;                                 /* @b0:55B1 b0 is read nowhere */
    }
}

static bool gate_in_view(void) { return cam_x < gate_rec->right && (u16)(cam_x + 0x100) >= gate_rec->left; }   /* @b0:5633 */

static void gate_anim_step(void)   /* @b0:5653 */
{
    if (++gate_timer < gate_rec->ticks) return;
    gate_timer = 0;
    if (++gate_frame < gate_rec->frames) return;
    gate_flags = (gate_flags ^ 1) & 1;                              /* open <-> closed, ready for the next request */
    gate_frame = 0;
}

static void gate_animate(void)   /* @b0:5614 */
{
    if (!(gate_flags & 0x40)) {
        if (!(gate_flags & 0x80)) return;
        gate_flags |= 0x40;
        gate_frame = gate_timer = 0;                                /* @b0:564C */
        if (!gate_in_view()) return;
    }
    gate_anim_step();
}

static void gate_draw(void)   /* @b0:567B */
{
    if (frame_count & 3 || !gate_in_view()) return;
    const gate *g = gate_rec;
    u8 f = gate_flags & 1 ? g->frames - 1 - gate_frame : gate_frame;    /* open: last frame, closes backwards */
    for (int i = 0; i < g->tiles; i++)
        *far_bg_vram_address(g->left + (g->cells[i] & 0xF0), g->bottom + (u8)(g->cells[i] << 4)) = g->frame[f][i];
}

static void gate_boss_run(void)   /* @b0:54DB */
{
    u16 w = spawn_mission << 8 | spawn_section;
    if (!(gate_boss_flags & 0x80)) {
        if (w != 0x0301 && w != 0x0204 && w != 0x0302) return;      /* 3/2 does not exist */
        gate_init();
    }
    if (mission >= 3) return;
    gate_boss_trigger();
    gate_boss_step_run();
    gate_animate();                                                 /* @b0:5506 and again in gate_run: double speed in mission 2 */
}

static void gate_run(void)   /* @b0:54B3 */
{
    u16 w = spawn_mission << 8 | spawn_section;
    if (w != 0x0204 && w != 0x0301 && (mission << 8 | area_no) != 0x0301 && !stage_end_phase) return;
    gate_boss_run();
    gate_animate();
    gate_draw();
}

/* ---- the events of the missions */

extern void wall_holes_draw(void), wall_event(void), lift_event(void), far_col_cycle_update(void), far_bg_anim_update(void);

static void mission3_music(void)   /* @b0:4E33 */
{
    if (mission3_music_done & 0x80 || cam_x < 0x1960) return;
    sound_play(1);
    mission3_music_done = 0x80;
}

static void mission0_events(void) { area_triggers_m0(); wall_holes_draw(); wall_event(); door_spawn_run(); }   /* @b0:4DF7 */
static void mission1_events(void) { area_triggers_m1(); far_col_cycle_update(); lift_event(); }   /* @b0:4E04 */
static void mission2_events(void) { area_triggers_m2(); door_spawn_run(); gate_run(); }   /* @b0:4E0E */
static void mission3_events(void)   /* @b0:4E18 */
{
    area_triggers_m3();
    if (area_no != 1) { wall_holes_draw(); wall_event(); far_bg_anim_update(); }
    else { gate_run(); mission3_music(); }
}

void mission_events_run(void)   /* @b0:4DDD once per frame, also during the stage end sequence */
{
    static void (*const mission_events_tbl[4])(void) = { mission0_events, mission1_events, mission2_events, mission3_events };   /* @b0:4DEF */
    if ((ending_flags & 0xC0) == 0xC0) return;                      /* staff roll */
    mission_events_tbl[mission]();
}
