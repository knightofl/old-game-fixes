#include "kicker.h"
/* Drawing. The picture is rotated: character column c (0 left), row r (0 top) is at $3C00 + (31 - c) * 32 + r, so text goes
 * on at address - $20. Colour RAM is $400 below video RAM. Tile = ASCII - $30, '@' = blank ($10). */
extern u8 video[0x400], colour[0x400];                /* $3C00, $3800 */
extern u8 text_colour, digit_colour, show_2p_score, extend_repeat_flag, stage_x2, start_lives;
extern uint32_t score_bcd_of(int player), hi_score_bcd; extern u8 score[4];
extern void set_scroll(u8), wait_for_interrupt(void);
extern u16 extend_first, extend_step;
typedef struct { u8 name[3], step; uint32_t score_bcd; } rank_entry; extern rank_entry ranking[8];
static void put(u16 vram, u8 tile, u8 col) { video[vram - 0x3C00] = tile; colour[vram - 0x3C00] = col; }

/* ---- text. Records: address, characters; $00 skips a cell, '/' starts a new record, '?' ends */
static const u8 *text(const u8 *s, bool own_colour, u8 col, bool erase)
{
    for (;;) {
        u16 a = s[0] << 8 | s[1]; s += 2;
        if (own_colour) col = *s++;
        for (;; a -= 0x20) {
            u8 c = *s++;
            if (c == '?') return s;
            if (c == '/') break;
            if (c) put(a, erase ? 0x10 : c - 0x30, col);
        }
    }
}
void task_print_string(u8 arg)                        /* @6F5F task 1, table @BE6C */
{
    extern const u8 *const msg_ptr_tbl[12];
    if (arg & 0x40 && !(arg & 0x80)) { /* only stores the string for later; nothing reads it and nobody asks for it */ return; }
    text(msg_ptr_tbl[arg & 0x3F], false, text_colour, arg & 0x80);
}
void print_attr_string(u8 arg)                        /* @7207, table @BFFF: records with their own colour byte */
{
    extern const u8 *const cmsg_ptr_tbl[10];
    text(cmsg_ptr_tbl[arg & 0x7F], true, 0, arg & 0x80);
}

/* ---- numbers */
void draw_bcd(uint32_t v, u16 a, u8 col, int digits)  /* @7031 the low 6 digits (all shown from 1,000,000 on), @7037 8 digits */
{
    bool on = digits == 6 && v >> 24;
    for (int i = digits - 1; i >= 0; i--, a -= 0x20) {
        u8 d = v >> (4 * i) & 15;
        if (d || i == 0) on = true;
        put(a, on ? d : 0x10, col);                   /* leading zeros blank */
    }
}
void draw_number(u16 v, u16 a)                        /* @71BD up to 6 decimal digits, left aligned, after bin16_to_digits @7168 */
{
    u8 d[5]; int n = 0;
    do d[n++] = v % 10; while (v /= 10);              /* the original adds BCD powers of two, table @BFCF */
    for (int i = 0; i < 6; i++) put(a - 0x20 * i, i < n ? d[n - 1 - i] : 0x10, digit_colour);
}

/* ---- tasks */
void task_clear_screen(void)                          /* @6EAE task 0 */
{
    for (int i = 0; i < 0x400; i++) { video[i] = 0x10; colour[i] = 0; }     /* starts at the column at the screen edge */
    camera_x = 0x38; set_scroll(0xFF);
    if (game_active || (attract_state != 1 && attract_state != 4)) {        /* no scores on the title screen */
        put(0x3FA0, 1, 0);    put(0x3F80, 0x20, 0);                         /* "1P" */
        draw_bcd(score_bcd_of(0), 0x3F60, 0, 6);
        /* "HI" at $3E60 */ draw_bcd(hi_score_bcd, 0x3E20, 0, 6);
        if (game_active) show_2p_score = two_player_game;
        if (show_2p_score) { /* "2P" at $3D20 */ draw_bcd(score_bcd_of(1), 0x3CE0, 0, 6); }
    }
    screen_busy = 0;                                  /* the state machines in the interrupt wait for this */
}

void task_add_score(u8 index)                         /* @6FCC task 4 */
{
    extern uint32_t score_bcd, bcd_add(uint32_t, uint32_t);
    static const uint32_t value[12] = { 0, 0x100, 0x200, 0x300, 0x400, 0x500, 0x800, 0x1000, 0x2000, 0x3000, 0x5000, 0x10000 };   /* BCD, [0] in RAM */
    /* table @BF83 holds pointers to the END of each 4 byte value. award_points_at() posts its own index + 1 */
    if (!game_active) return;                         /* the demo scores nothing */
    score_bcd = bcd_add(score_bcd, value[index]);
    if (score_bcd >= hi_score_bcd) { hi_score_bcd = score_bcd; draw_bcd(hi_score_bcd, 0x3E20, 0, 6); }
    draw_bcd(score_bcd, cur_player ? 0x3CE0 : 0x3F60, 0, 6);
}

void task_reset_score(u8 which)                       /* @70D6 task 5: 0 all, 1 player in turn, 2 the other, 3 high score */
{
    /* [BUG] harmless: for the waiting player it clears $2BCC-$2BCF instead of $2BC9-$2BCC. A new game sets the whole block anyway.
     * Task 6 (@7109, draw scores) has the same slip, but nothing ever queues it. */
}

/* ---- stage picture: 42 columns of 27 tiles; 28 columns fit on the screen, the camera moves 0..$70 pixels */
extern const u8 *const stage_map_end_tbl[6];          /* each map is stored backwards from its end */
extern const u8 *const *const stage_overlay_tbl[5];   /* per column: cells drawn upside down, bit 7 = last, $FF = none */
static void draw_map_column(u16 a, u8 col)            /* @69F5 + @72CC; col 41 = first stored, 0 = last */
{
    static const u8 attr[5] = { 0x40, 0x40, 0x40, 0, 0 };                   /* @C0C9: $40 = tile number + 256 */
    const u8 *m = stage_map_end_tbl[stage_in_loop + 1] - 27 * (41 - col);
    for (int r = 0; r < 27; r++) put(a + r, *--m, attr[stage_in_loop]);
    const u8 *p = stage_overlay_tbl[stage_in_loop][col];
    if (*p != 0xFF) do colour[a - 0x3C00 + (*p & 0x7F)] = attr[stage_in_loop] ^ 0x20; while (!(*p++ & 0x80));
}
void task_draw_stage(void)                            /* @7268 task 8 */
{
    static const u8 gauge[9] = { 0x69, 0x68, 0x52, 0x51, 0x50, 0x58, 0x57, 0x56, 0x55 };        /* "DAMAGE 123 OUT" @C0C0 */
    for (int i = 0; i < 9; i++) put(0x3D83 + 0x20 * i, gauge[i], 0);
    for (int i = 0; i < 31; i++) { draw_map_column(0x3C25 + 0x20 * i, 35 - i); wait_for_interrupt(); }      /* one per frame */
    screen_busy = 0;
}
void redraw_edge_column(void)                         /* @69AE every frame: the column that is about to become visible */
{
    static const u16 edge[16] = { 0x3CE5, 0x3CC5, 0x3CA5, 0x3C85, 0x3C65, 0x3C45, 0x3C25, 0x3C05, 0x3FE5,   /* @BDDA */
                                  0x3FC5, 0x3FA5, 0x3F85, 0x3F65, 0x3F45, 0x3F25, 0x3F05 };
    u8 c = camera_x >> 3;
    if (pl_facing == 0) { u8 col = (camera_x + 0xE8) >> 3; if (col <= 41) draw_map_column(edge[c], col); }
    else if (pl_facing == 2 && c >= 2) draw_map_column(edge[c + 1], c - 2);
}

void task_draw_lives(void)                            /* @72E1 tasks 9 and 11: the life in play is not counted */
{
    /* clear 8 columns from $3FA2, 2 rows */
    u8 n = lives > 1 ? lives - 1 : 0;
    int icons = n > 4 ? 1 : n;                        /* more than 4: one icon and the number */
    for (int i = 0; i < icons; i++) {                 /* 2 x 2 tiles $30 $31 / $40 $41 */
        u16 a = 0x3FA2 - 0x40 * i;
        put(a, 0x30, 0); put(a + 1, 0x40, 0); put(a - 0x20, 0x31, 0); put(a - 0x1F, 0x41, 0);
    }
    if (n > 4) { digit_colour = 0; draw_number(n, 0x3F62); /* the old colour is put back */ }
}
void task_draw_credits(void)                          /* @7345 task 10 */
{
    if (free_play) print_attr_string(4); else { print_attr_string(0); draw_number(credits, 0x3CBF); }
}
void task_draw_step_number(void)                      /* @735A task 12 */
{
    print_attr_string(2); draw_number(loop_count * 5 + stage_in_loop + 1, 0x3CA1);
}
void task_draw_ranking(void)                          /* @7381 task 13 */
{
    typedef struct { const rank_entry *e; u16 a; u8 col; } row; extern const row ranking_row_tbl[8];         /* @C0CE */
    print_attr_string(1); print_attr_string(5);
    for (int i = 0; i < 8; i++) {
        const row *r = &ranking_row_tbl[i];
        for (int k = 0; k < 3; k++) put(r->a - 0x20 * k, r->e->name[k], r->col);
        /* step + 1 in 4 cells from a - $80 (@73CF), score in 8 cells from a - $120 */
        draw_bcd(r->e->score_bcd, r->a - 0x120, r->col, 8);
    }
}
void task_draw_bonus_info(void)                       /* @7416 task 14: "1ST BONUS AFTER ... PTS", "AND EVERY BONUS ..." */
{
    if (extend_repeat_flag) print_attr_string(7);     /* string 7 contains both lines */
    else print_attr_string(6);
    /* values: extend_first and extend_step, two BCD bytes shown as 8 digits, 14 cells after the start of the line */
}

/* ---- sprites */
void build_sprite_buffer(void)                        /* @8FA1 the list goes to the hardware in the next interrupt (@6250) */
{
    extern u8 sprite_buffer[24][4], sprite_flip; int n = 0;
    for (int i = 23; i >= 0; i--) {                   /* active records only; record 0 (the player) is last */
        obj *o = &sprites[i]; u8 *s = sprite_buffer[n];
        if (!o->on) continue;
        n++; s[3] = o->code;
        if (!sprite_flip) { s[0] = o->attr;        s[1] = PIX(o->x) - 7;             s[2] = ~PIX(o->y) - 15; }  /* @8FDE */
        else              { s[0] = o->attr ^ 0xC0; s[1] = (u8)~PIX(o->x) - 7;        s[2] = PIX(o->y); }        /* @8FC2 */
    }
    for (; n < 24; n++) sprite_buffer[n][1] = 0;      /* unused entries: moved out of sight */
}
