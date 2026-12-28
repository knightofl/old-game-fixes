/* Main CPU, fixed ROM $E080-$F8F4 and $FCD2: scrolling, drawing of the map, background palettes by region, palette sets, colour cycling.
 *
 * Coordinates. The four missions lie on one world map of 28 x 6 screens of 256 x 256 pixels. view_x / view_y are the lower left corner of the
 * picture in the world, 24 bit 16.8 pixels, Y counts upwards (the video hardware counts downwards). cam_x / cam_y are the copy all other code uses.
 * The background video RAM $3000-$37FF holds 2 x 2 screens. $140 x $110 pixels are kept drawn (20 x 17 tiles), the visible part is 256 x 240,
 * so new tiles are always written outside of the picture.
 *
 * Not covered: the call stubs $F900-$FFDC (select a bank, call, go back; the notes at $F900 tell which registers survive), the held item tables
 * $D013-$E06B (reader: item_follow_holder $CE38), and code without a caller: view_home_unused $E0F6, draw_screen_unused $E7F1,
 * block_read_unused $E8BD, block_address $E8C8, add_24_unused $E955, dummy_e965 $E965, shift_d_4_unused $E969. */
#include "dd.h"

/* ---- variables */
typedef struct { u8 hi, lo, frac; } pos24;                  /* 16.8 pixels, high byte first */
extern pos24 view_x, view_y;                                /* $0A5F, $0A62 */
extern pos24 view_next_x, view_next_y;                      /* $0A46, $0A49: position after this pass */
extern pos24 drawn_right, drawn_top;                        /* $0A65, $0A68: exclusive edges of the drawn tiles */
extern s16 view_vx, view_vy;                                /* $0A42, $0A44: speed, signed 8.8 pixels per pass; +y = up */
extern struct { s16 vote; u16 pos; } scroll_vote_p1, scroll_vote_p2;    /* $0A4C, $0A50; pos is written only */
extern u8 view_region, view_region_old, bg_pal_new, bg_pal_cur;         /* $0A5B-$0A5E */
extern u8 view_state[0x2A];                                 /* $0A41-$0A6A: all variables above */
extern u8 cam_x_frac, cam_y_frac;                           /* $3E, $41 */
extern u8 bank_shadow, nmi_enable, ending_flags;            /* $3A, $0E71, $0B03 */
extern u8 pal_set_spr, pal_set_spr_old, pal_set_fg, pal_set_fg_old, pal_set_bg, pal_set_bg_old;      /* $4B-$50 */
extern u16 spawn_mission;                                   /* $0B04: mission and section whose enemies are used */
extern u8 stage_pal_done, col_cycle_state, col_cycle_n;     /* $0B20, $0ACD, $0B1A */
extern volatile u8 IO_BANKSWITCH, IO_SCROLLX_LO, IO_SCROLLY_LO, IO_EXTRA;
extern u8 palette_lo[0x200], palette_hi[0x200];             /* $1000: green << 4 | red, $1200: blue. 8 rows of text, sprites, background, each 16 colours */
extern u16 bg_vram[0x400];                                  /* $3000 */

/* ---- other ranges */
extern void far_clear_bg_vram(void), far_areas_init(void);  /* b0:41D6, b0:4D9D: scroll script back to the first area */
extern void far_area_advance(void);                         /* b0:4E4B: next segment of the scroll script */
extern void far_scroll_mode_apply(void);                    /* b0:4E76: the segment may forbid or replace view_vx / view_vy */
extern void far_scroll_limit(void);                         /* b0:4F80: clamps view_next_x to the segment */
/* b0:44DC: one colour (row, colour) or a whole row of 16 colours for the next NMI; group 0 = sprites, 1 = background, 2 = text */
extern void queue_colour(u8 group, u8 row, u8 colour, const u16 *rgb), queue_row(u8 group, u8 row, const u16 *rgb);
extern const u16 *rom_words(u8 bank, u16 addr);             /* words in the bank window */

#define WHOLE(p) ((u16)((p).hi << 8 | (p).lo))              /* whole pixels */
#define SUB(p)   ((u16)((p).lo << 8 | (p).frac))            /* low byte and fraction = 8.8 */
static void set_whole(pos24 *p, u16 v) { p->hi = v >> 8; p->lo = (u8)v; }

/* ---- tables */
typedef struct { u8 unused, max_y, min_y, min_x, max_x; } limits;       /* low bytes; the high byte is the number of the screen */
extern const limits *const scroll_limits_tbl[4];            /* $EAFA: per mission, index = screen in the mission; entry 0 ($7F everywhere) = empty map */
extern const u8 world_map[6][28];                           /* $EA46: b7-b5 mission, b4-b0 screen in the mission, 0 = empty; top row (Y 05xx) first */
extern const u8 *const screen_number_tbl[4];                /* $EC24: screen in the mission -> tile block */
extern const struct { u8 bank_bits, page; } screen_address_tbl[64];     /* $EC66: tile block -> $40 bank 2 / $60 bank 3, page of $200 bytes */
static const u8 view_start_tbl[4][2] = { { 0x00, 0x02 }, { 0x05, 0x02 }, { 0x08, 0x01 }, { 0x15, 0x01 } };     /* @EAF2 high bytes X, Y; only 0 and 3 are used */
static const u16 player_max_dy[4] = { 127, 127, 127, 32 };              /* @E1E9 */
static const u16 scroll_y_upper[4] = { 0xA000, 0xA000, 0xA000, 0x5000 };        /* @E3E0 8.8 pixels */
static const u16 scroll_y_lower[4] = { 0x3000, 0x3000, 0x3000, 0x3000 };        /* @E3E8 */
static const struct { u16 first_x; u8 region, set; } bg_region_tbl[] = {        /* @EA14 */
    { 0x0000, 0, 0 }, { 0x01FC, 1, 1 }, { 0x03FC, 2, 2 }, { 0x04FC, 3, 3 }, { 0x079C, 4, 4 }, { 0x07FC, 5, 5 }, { 0x088C, 6, 6 },
    { 0x08FC, 7, 7 }, { 0x09F4, 8, 8 }, { 0x1500, 9, 9 }, { 0x196C, 10, 11 }, { 0xFFFF, 0, 0 } };       /* set 10 = title, 12 = staff roll */
extern const u16 *const pal_sets_spr[6][8], *const pal_sets_bg[13][8], *const pal_sets_fg[1][8];        /* $EED5, $F215, $F7E5; words $0GRB */

/* ---- hardware */
static void bank_set_bits(u8 bits)                          /* @E8FB b7-b5 = ROM bank, the other bits of the port stay */
{
    bank_shadow = (bank_shadow & 0x1F) | (bits & 0xE0);
    IO_BANKSWITCH = bank_shadow;
}

static void scroll_regs_write(void)                         /* @E91E */
{
    u16 x = WHOLE(view_x), y = 0x100 - WHOLE(view_y);       /* the hardware counts Y downwards */
    IO_SCROLLX_LO = (u8)x;
    IO_SCROLLY_LO = (u8)y;
    bank_shadow = (bank_shadow & 0xFC) | (x >> 8 & 1) | (y >> 8 & 1) << 1;
    IO_BANKSWITCH = bank_shadow;
}

static void scroll_regs_request(void) { nmi_enable |= 0x40; }           /* @E946 */

void scroll_regs_nmi(void)                                  /* @E90B called by the NMI */
{
    if (!(nmi_enable & 0x40)) return;
    scroll_regs_write();
    nmi_enable &= 0xBF;
}

/* ---- world map */
static u8 world_map_get(u8 xh, u8 yh, u8 *mission_of)       /* @E872 result: screen in the mission */
{
    u8 v = world_map[5 - yh][xh];
    *mission_of = v >> 5;
    return v & 0x1F;
}

static u8 screen_number(u8 m, u8 screen) { return screen_number_tbl[m][screen]; }       /* @E898 */

static const limits *scroll_limits_get(u8 xh, u8 yh)        /* @E79A */
{
    u8 m, s = world_map_get(xh, yh, &m);
    return &scroll_limits_tbl[m][s];
}

/* Address of the tile word for a world position; bank 2 or 3 in *bank_bits. A block is 16 x 16 words, top row first. */
static u16 map_address(u16 x, u16 y, u8 *bank_bits)         /* @E7AB with map_address_in_screen @E7C7 and screen_address @E8A4 */
{
    u8 m, s = world_map_get(x >> 8, y >> 8, &m), block = screen_number(m, s);
    *bank_bits = screen_address_tbl[block].bank_bits;
    u8 cell = (~y & 0xF0) + ((x & 0xFF) >> 4);              /* row * 16 + column */
    return 0x4000 + screen_address_tbl[block].page * 0x200 + cell * 2;
}

/* Cell of the background video RAM for a world position. Quarter = X bit 8, inverted Y bit 8. Also used by the mission events ($FE30). */
u16 bg_vram_address(u16 x, u16 y)                           /* @E828 */
{
    static const u8 quarter[4] = { 4, 0, 6, 2 };            /* @E868 index: X bit 8 * 2 + Y bit 8 */
    u16 base = 0x3000 + (quarter[(x >> 8 & 1) << 1 | (y >> 8 & 1)] << 8);       /* bg_vram_quarter @E855 */
    return base + ((x & 0xFF) >> 3) + ((~y & 0xF0) << 1);   /* x is always a multiple of 16 here */
}

/* Tile word of the map -> video RAM: b15 flip and b14-b12 palette row move one bit down, b10-b0 tile number stays, b11 is dropped. */
static u16 map_attr_convert(u16 w) { return (w & 0xF000) >> 1 | (w & 0x07FF); }         /* @E972 */

static void draw_cell(u16 x, u16 y)
{
    u8 bits;
    u16 a = map_address(x, y, &bits);
    bank_set_bits(bits);
    bg_vram[(bg_vram_address(x, y) - 0x3000) / 2] = map_attr_convert(*rom_words(bits >> 5, a));
}

/* The original steps both addresses from cell to cell and works them out anew only at a screen border ($E61D, $E70A). Same result.
 * Its test for column 15 of the video RAM at $E751-$E759 can never succeed: the screen border comes at the same cell. */
static void draw_columns(void)                              /* @E5BD */
{
    u8 caller_bank = bank_shadow;
    u16 old = WHOLE(view_x), new = WHOLE(view_next_x), first, end;
    if ((new & 0xFFF0) != (old & 0xFFF0)) {
        if (old > new) { first = new & 0xFFF0; end = old & 0xFFF0; }                    /* to the left */
        else {                                                                          /* @E5F0 to the right */
            first = WHOLE(drawn_right) & 0xFFF0;
            end = (WHOLE(drawn_right) + new - old + 15) & 0xFFF0;
        }
        for (u16 x = first; x != end; x += 16)                                          /* @E619 */
            for (u16 y = WHOLE(view_y) & 0xFFF0; y != (WHOLE(drawn_top) & 0xFFF0); y += 16) draw_cell(x, y);
        set_whole(&drawn_right, (new & 0xFFF0) + WHOLE(drawn_right) - (old & 0xFFF0));  /* @E67B */
        drawn_right.frac = view_next_x.frac;
        view_x = view_next_x;
    }
    bank_set_bits(caller_bank);
}

static void draw_rows(void)                                 /* @E6AA after draw_columns: view_x is already the new one */
{
    u8 caller_bank = bank_shadow;
    u16 old = WHOLE(view_y), new = WHOLE(view_next_y), first, end;
    if ((new & 0xFFF0) != (old & 0xFFF0)) {
        if (old > new) { first = new & 0xFFF0; end = old & 0xFFF0; }                    /* down */
        else {                                                                          /* @E6DD up */
            first = WHOLE(drawn_top) & 0xFFF0;
            end = (WHOLE(drawn_top) + new - old + 15) & 0xFFF0;
        }
        for (u16 y = first; y != end; y += 16)
            for (u16 x = WHOLE(view_x) & 0xFFF0; x != (WHOLE(drawn_right) & 0xFFF0); x += 16) draw_cell(x, y);
        set_whole(&drawn_top, (new & 0xFFF0) + WHOLE(drawn_top) - (old & 0xFFF0));      /* @E76B */
        drawn_top.frac = view_next_y.frac;
        view_y = view_next_y;
    }
    bank_set_bits(caller_bank);
}

/* ---- start of a mission */
static void cam_from_view(void)                             /* @E28E */
{
    cam_x = WHOLE(view_x); cam_x_frac = view_x.frac;
    cam_y = WHOLE(view_y); cam_y_frac = view_y.frac;
}

static void view_clear(void)                                /* @E0E8 */
{
    for (int i = 0; i < 0x2A; i++) view_state[i] = 0;
    cam_from_view();
}

static void view_set_start(void)                            /* @E0A1 */
{
    view_x = (pos24){ view_start_tbl[mission][0], 0, 0 };
    view_y = (pos24){ view_start_tbl[mission][1], 0, 0 };
    cam_from_view();
}

static void view_draw_all(void)                             /* @E0BC */
{
    u16 x = WHOLE(view_x);
    set_whole(&view_next_y, WHOLE(view_y));
    set_whole(&drawn_top, WHOLE(view_y) + 0x110);
    set_whole(&drawn_right, x);                             /* nothing drawn yet: pretend a move of $140 pixels to the right */
    set_whole(&view_next_x, x + 0x140);
    draw_columns();
    set_whole(&drawn_right, WHOLE(view_next_x));
    set_whole(&view_x, x);
    scroll_regs_write();
}

void stage_scroll_init(void)                                /* @E080 dispatch through $E089 */
{
    if (mission == 0) { far_clear_bg_vram(); view_clear(); }                            /* @E091 */
    if (mission == 0 || mission == 3) { view_set_start(); view_draw_all(); }            /* @E097 the last mission starts at another place */
    far_areas_init();                                       /* @E09D missions 1 and 2: the view goes on from where it is */
}

/* ---- what the players want */
/* Screen position modulo 256 pixels into +$38 and +$3A (8.8). Enough, because player_update keeps the players inside the picture. */
static void object_screen_pos(obj *o)                       /* @E174 */
{
    W(o, 0x38) = (u16)((o->x << 8 | o->xf) - ((u8)cam_x << 8 | cam_x_frac));
    W(o, 0x3A) = (u16)((o->y << 8 | o->yf) + (o->z << 8 | o->zf) - ((u8)cam_y << 8 | cam_y_frac));      /* depth + height, upwards */
}

static void players_screen_pos(void) { object_screen_pos(&player1); object_screen_pos(&player2); }      /* @E167 */

/* Two players in a hold with each other (states $0A and $0C) steer together, around the middle of the picture. true = *v decides. */
static bool scroll_vote_hold(const obj *p, s16 *v)          /* @E315 */
{
    u8 state = p->state & 0x7F;
    if (state != 0x0C && state != 0x0A) return false;
    const obj *partner = (const obj *)(uintptr_t)p->partner;
    if (partner->type >= 2) return false;                   /* an enemy */
    u16 x = W(p, 0x38);
    if (x >= 136 << 8) { *v = 0x100; return true; }
    if (x <= 120 << 8) { *v = -0x100; return true; }
    return false;
}

static void scroll_vote_x(const obj *p, s16 *vote)          /* @E2ED */
{
    if (!(p->on & 0x80)) return;
    u16 x = W(p, 0x38);
    *vote = x >= 192 << 8 ? 0x100 : x <= 64 << 8 ? -0x100 : 0;
}

static s16 sum_of_votes(void)                               /* opposite votes cancel out, equal ones count once */
{
    s16 v = scroll_vote_p1.vote + scroll_vote_p2.vote;
    return v == 0 ? 0 : v < 0 ? -0x100 : 0x100;
}

static void scroll_wish_x(void)                             /* @E2A3 */
{
    scroll_vote_p1.vote = scroll_vote_p2.vote = 0;
    if (scroll_vote_hold(&player1, &view_vx) || scroll_vote_hold(&player2, &view_vx)) return;
    scroll_vote_x(&player1, &scroll_vote_p1.vote);
    scroll_vote_x(&player2, &scroll_vote_p2.vote);
    view_vx = sum_of_votes();
}

static void scroll_vote_y(const obj *p, s16 *vote)          /* @E386 */
{
    if (!(p->on & 0x80)) return;
    bool alone = (player1.on ^ player2.on) & 0x80;
    if ((mission == 3 || !alone) && ((player1.cond | player2.cond) & 0x40)) return;     /* somebody jumps: the picture stays */
    u16 y = W(p, 0x3A);
    *vote = y >= scroll_y_upper[mission] ? 0x100 : y <= scroll_y_lower[mission] ? -0x100 : 0;
}

static void scroll_wish_y(void)                             /* @E34C */
{
    scroll_vote_p1.vote = scroll_vote_p2.vote = 0;
    scroll_vote_y(&player1, &scroll_vote_p1.vote);
    scroll_vote_y(&player2, &scroll_vote_p2.vote);
    view_vy = sum_of_votes();
}

/* ---- restrictions, in the order of scroll_update */
static void scroll_mission2_auto_y(void)                    /* @E1F1 the two slopes of mission 2 scroll by themselves */
{
    if (mission != 2) return;
    if (cam_x >= 0x1000 && cam_x < 0x1040) view_vy = cam_y >= 0x128 ? -0x100 : 0;
    else if (cam_x >= 0x12B0 && cam_x < 0x1400) view_vy = cam_y < 0x1E8 ? 0x100 : 0;
}

static void scroll_mission2_no_up(void)                     /* @E23E */
{
    if (mission == 2 && area_no == 4 && WHOLE(view_x) < 0x1161 && view_vy >= 0) view_vy = 0;
}

static void scroll_mission3_down(void)                      /* @E25D do not lose the lower one of two players */
{
    if (mission != 3 || (player_mask & 3) != 3) return;
    if ((u16)(player1.y + player1.z - cam_y) < 32 || (u16)(player2.y + player2.z - cam_y) < 32) view_vy = -0x100;
}

static void scroll_stop_if_apart(void)                      /* @E1A1 */
{
    if ((player_mask & 3) != 3) return;
    /* Tests for "equal", so from 129 pixels on the view may move again until both players are in opposite scroll bands and their votes cancel out
     * (at most 15 pixels). player_screen_clamp ($8CE9) keeps both between 48 and 193: nobody leaves the picture. */
    if (abs((s16)(player1.x - player2.x)) == 128) view_vx = 0;
    if (abs((s16)(player1.y - player2.y)) == player_max_dy[mission]) view_vy = 0;       /* depth only */
}

static void scroll_restrict(void)                           /* @FCD2 */
{
    scroll_stop_if_apart();
    if (mission != 1 || !(stage_flags & 0x80) || view_vy < 0) return;
    view_vy = cam_y >= 0x2B4 ? -0x100 : 0;                  /* the boss is gone: only down, to the lift */
}

/* ---- move */
/* One axis of view_move_x / view_move_y. pos, v: position and speed; lo/hi: limits on this axis; other, olo/ohi: the same on the other axis.
 * cur = screen the view is in, nxt = screen of the new position. */
typedef struct { u16 lo, hi, olo, ohi; } bounds;
static pos24 move_axis(pos24 pos, s16 v, u16 other, bounds cur, bounds nxt, pos24 to)
{
    u16 now = WHOLE(to), stop;
    bool same = pos.hi == to.hi, refused;
    if (v >= 0) {
        stop = cur.hi;
        /* now > nxt.lo looks reversed (meant: below its lower limit). No effect: where a screen can be entered the limit is 0 and now is equal to it */
        refused = same ? cur.hi < now : now > nxt.lo || other > nxt.ohi || other < nxt.olo;
    } else {
        stop = cur.lo;
        refused = same ? cur.lo > now : now > nxt.hi || other > nxt.ohi || other < nxt.olo;
    }
    if (refused) to = (pos24){ stop >> 8, (u8)stop, 0 };
    return to;
}

/* new position; false = above the world or left of it (never happens: the scripts and limits stop the view before) */
static bool add_speed(pos24 *p, s16 v)
{
    u32 n = (p->hi << 16 | p->lo << 8 | p->frac) + (u32)(int)v;
    *p = (pos24){ (u8)(n >> 16), (u8)(n >> 8), (u8)n };
    return !(p->hi & 0x80);
}

static bounds bounds_of(u8 xh, u8 yh, bool y_axis)
{
    const limits *l = scroll_limits_get(xh, yh);
    bounds x = { xh << 8 | l->min_x, xh << 8 | l->max_x, yh << 8 | l->min_y, yh << 8 | l->max_y };
    return y_axis ? (bounds){ x.olo, x.ohi, x.lo, x.hi } : x;
}

static void view_move_x(void)                               /* @E3F0 */
{
    pos24 to = view_x;
    if (view_vx == 0) { view_next_x = view_x; return; }     /* @E4BC */
    if (!add_speed(&to, view_vx)) { view_next_x = (pos24){ 0, 0, 0 }; return; }         /* @E40F */
    view_next_x = move_axis(view_x, view_vx, WHOLE(view_y), bounds_of(view_x.hi, view_y.hi, false), bounds_of(to.hi, view_y.hi, false), to);
}

static void view_move_y(void)                               /* @E4D6 uses the X before the move */
{
    pos24 to = view_y;
    if (view_vy == 0) { view_next_y = view_y; return; }     /* @E5A3 */
    if (!add_speed(&to, view_vy)) { view_next_y = (pos24){ 0, 0, 0 }; return; }         /* @E4F5 */
    view_next_y = move_axis(view_y, view_vy, WHOLE(view_x), bounds_of(view_x.hi, view_y.hi, true), bounds_of(view_x.hi, to.hi, true), to);
}

static void view_commit_x(void) { draw_columns(); view_x = view_next_x; }               /* @E147 */
static void view_commit_y(void) { draw_rows(); view_y = view_next_y; }                  /* @E157 */

/* ---- background palettes by region */
static void bg_palette_change(void)                         /* @E9CE queue the rows that differ */
{
    for (u8 row = 0; row < 8; row++)
        if (pal_sets_bg[bg_pal_new][row] != pal_sets_bg[bg_pal_cur][row]) queue_row(1, row, pal_sets_bg[bg_pal_new][row]);
}

static void bg_palette_by_x(void)                           /* @E982 */
{
    u8 n = 0;
    while (WHOLE(view_x) >= bg_region_tbl[n].first_x) n++;
    view_region = n - 1;
    if (view_region == bg_region_tbl[n].set) return;        /* @E9A3 compares with the record behind; true for no entry of the table */
    if (bg_region_tbl[view_region].set == bg_pal_cur) return;
    bg_pal_new = bg_region_tbl[view_region].set;
    bg_palette_change();
    bg_pal_cur = bg_pal_new;
    view_region_old = view_region;                          /* written only */
}

/* Mission 2, section 4, once: colours of the boss that comes out of the gate, straight into sprite palette row 3 */
static void stage_pal_patch(void)                           /* @EDDE */
{
    extern const u8 stage_pal_patch_colors[16][2];          /* $EE10: green/red, blue */
    if (spawn_mission != 0x0204 || stage_pal_done & 0x80) return;
    for (int i = 0; i < 16; i++) {
        palette_hi[0xB0 + i] = stage_pal_patch_colors[i][1];
        palette_lo[0xB0 + i] = stage_pal_patch_colors[i][0];
    }
    stage_pal_done |= 0x80;
}

/* ---- once per pass of the main loop */
void scroll_update(void)                                    /* @E107 */
{
    if ((ending_flags & 0xC0) == 0xC0) return;              /* the staff roll moves the picture itself */
    players_screen_pos();
    scroll_wish_x();
    scroll_wish_y();
    far_area_advance();
    far_scroll_mode_apply();
    scroll_mission2_auto_y();
    scroll_mission2_no_up();
    scroll_mission3_down();
    scroll_restrict();
    view_move_x();
    view_move_y();
    far_scroll_limit();
    view_commit_x();
    view_commit_y();
    cam_from_view();
    scroll_regs_request();                                  /* the NMI writes the registers together with the sprites */
    bg_palette_by_x();
    stage_pal_patch();
}

/* ---- conveyor belt of mission 1: three colours of background row 7 rotate */
static const u16 col_cycle_colors_0[3] = { 0x0506, 0x0608, 0x070A }, col_cycle_colors_1[3] = { 0x070A, 0x0506, 0x0608 },
                 col_cycle_colors_2[3] = { 0x0608, 0x070A, 0x0506 };                    /* @EDCC @EDD2 @EDD8 */
typedef struct { u16 first_x, end_x; u8 passes, steps, row, colour; const u16 *colors; } col_cycle;
static const col_cycle col_cycle_tbl[] = {                  /* @EDAC ends with first_x = $FFFF */
    { 0x0710, 0x0890, 16, 3, 7, 13, col_cycle_colors_0 }, { 0x0710, 0x0890, 16, 3, 7, 14, col_cycle_colors_1 },
    { 0x0710, 0x0890, 16, 3, 7, 15, col_cycle_colors_2 }, { 0xFFFF } };
extern struct { u8 flags, step, timer; const col_cycle *rec; } col_cycle_recs[];        /* $0ACE, 5 bytes each */

static void col_cycle_init(void)                            /* @ECF2 */
{
    if (col_cycle_state & 0x80) return;
    u8 n = 0;
    for (const col_cycle *c = col_cycle_tbl; c->first_x != 0xFFFF; c++, n++) {
        col_cycle_recs[n].flags = 0x80;
        col_cycle_recs[n].timer = col_cycle_recs[n].step = 0;
        col_cycle_recs[n].rec = c;
    }
    col_cycle_n = n;
    col_cycle_state = 0x80;
}

static void col_cycle_range(u8 i)                           /* @ED50 */
{
    const col_cycle *c = col_cycle_recs[i].rec;
    col_cycle_recs[i].flags &= 0x9F;
    if (cam_x >= c->first_x) col_cycle_recs[i].flags |= 0x40;
    if (cam_x < c->end_x) col_cycle_recs[i].flags |= 0x20;
}

static void col_cycle_step(u8 i)                            /* @ED77 */
{
    const col_cycle *c = col_cycle_recs[i].rec;
    if (++col_cycle_recs[i].timer < c->passes) return;
    col_cycle_recs[i].timer = 0;
    if (++col_cycle_recs[i].step >= c->steps) col_cycle_recs[i].step = 0;
    queue_colour(1, c->row, c->colour, &c->colors[col_cycle_recs[i].step]);
}

static void col_cycle_run(void)                             /* @ED28 */
{
    for (u8 i = 0; i < col_cycle_n; i++) {
        if (!(col_cycle_recs[i].flags & 0x80)) continue;
        col_cycle_range(i);
        if ((col_cycle_recs[i].flags & 0x60) == 0x60) col_cycle_step(i);
    }
}

void col_cycle_update(void)                                 /* @ECE6 */
{
    if (!(col_cycle_state & 0x80)) col_cycle_init();
    col_cycle_run();
}

/* ---- palette sets */
static u16 palette_row_copy(const u16 *rgb, u16 at)         /* @EEAC result: next row. Words $0GRB */
{
    while (!(IO_EXTRA & 0x08)) ;                            /* wait for the vertical blank before every row */
    for (int i = 0; i < 16; i++, at++) {
        palette_hi[at] = (u8)rgb[i];                        /* blue in the low nibble; the red above it is ignored by the hardware */
        palette_lo[at] = rgb[i] >> 4;                       /* green, red */
    }
    return at;
}

static void load_set(u8 want, u8 *loaded, const u16 *const sets[][8], u16 at)
{
    if (want == *loaded) return;
    *loaded = want;
    for (int row = 0; row < 8; row++) at = palette_row_copy(sets[want][row], at);
}

/* Every NMI that transfers a frame, and directly at the start of a screen. Row 5 of sprite set 0 has the pointer 0: the RAM at $0000-$001F becomes
 * its colours. Nothing in mission 0 uses that row. */
void palette_sets_load(void)                                /* @EE3E */
{
    load_set(pal_set_spr, &pal_set_spr_old, pal_sets_spr, 0x80);
    load_set(pal_set_fg, &pal_set_fg_old, pal_sets_fg, 0x00);
    load_set(pal_set_bg, &pal_set_bg_old, pal_sets_bg, 0x100);
}

void palette_sets_init(void)                                /* @EE30 */
{
    pal_set_spr = pal_set_fg = pal_set_bg = 0;
    pal_set_spr_old = pal_set_fg_old = pal_set_bg_old = 0xFF;
    palette_sets_load();
}
