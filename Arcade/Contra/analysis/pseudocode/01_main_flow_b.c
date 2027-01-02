/* Main flow of Contra, part b: bank 0, 6000-74F6. Sprite lists, division, power-on tests, DIP switches, drawing commands, start buttons and lives, game steps, continue screen.
 * Text: tile code = character - $30, so '@' ($40) is the blank $10; '/' = new position follows, '?' = end, 0 = skipped.
 * The monitor is turned: one character to the right = tile address - $20; low 5 bits of the address = line; colour RAM = tile RAM - $400. */
#include "contra.h"

extern volatile u8 K1_CTRL[8], K2_CTRL[8], IO_WATCHDOG, IO_COIN_COUNTER, IO_SOUNDLATCH, IO_SOUND_IRQ, IO_DSW1, IO_DSW2, IO_DSW3;
extern volatile u8 MATH_DIVISOR_HI, MATH_DIVISOR_LO, MATH_DIVIDEND_HI, MATH_DIVIDEND_LO, MATH_000E;
extern u8 MEM[0x10000];                                          /* the address space; tile RAM: chip 1 A 2400, B (text column) 2C00; chip 2 A 4400 */
#define K1_TILE_A 0x2400
#define K1_TILE_B 0x2C00
extern u8 K1_SPRITES0[], K1_SPRITES1[], K2_SPRITES0[], K2_SPRITES1[];
extern u8 dsw1_inv, dsw2_inv, dsw3_inv, shadow_ctrl3, shadow_ctrl5, shadow_ctrl7, shadow_k1_ctrl6, shadow_k2_ctrl6, shadow_coin, k1_scroll_x, k1_scroll_y;
extern u8 attract_step, step_timer, sub_step2, title_blink_count, end_wait_timer, join_request, continue_request, credits, credits_shown, free_play;
extern u8 p1_joined, p2_joined, continue_count, all_players_out, stage_time, rank_at_start, difficulty, lives_per_credit, demo_sound_on, cabinet_flag, stage_palette, clear_busy;
extern u8 sys_input, sys_input_prev, text_attr, digit_attr, tmp54, continue_digit, continue_digit_timer, p1_state, p2_state;
extern u8 coin1_rate, coin1_credits, coin2_rate, coin2_credits, bonus_repeat, bonus_interval[3], first_bonus[3];
extern u16 div_word;
extern u16 cmd_queue[32], *cmd_q_read, *cmd_q_write; extern u8 snd_queue[64], *snd_q_read, *snd_q_write;
extern u8 rank_table[8][8], high_score[4];                       /* 1120: 3 letters, unused, 4 BCD bytes */
extern u8 p1_score_rec[12], p2_score_rec[12];                    /* +1 next bonus (3), +4 score (4), +8 first extra life given, +9 lives; all BCD */
#define p1_lives p1_score_rec[9]
#define p2_lives p2_score_rec[9]
extern u8 mem_flags[6];                                          /* 1054-1059 results of the memory tests */
extern obj *part(obj *first, int i);                             /* record or part number i, $18 bytes apart */
extern obj *enemies, *enemies_chip1, *soldiers, *p1_shots, *enemy_shots_last4, *boss_mid;       /* X = 19C0, 1AE0, 1660, 1390, 1600, 1D50 */
_Noreturn extern void boot_reset(void), boot_check_roms(void), main_start(void);
extern void sound_enqueue(u8 b);
#define FEED() (IO_WATCHDOG = 0)
void cmd_add_b0(u8 command, u8 parameter);
void read_lives_switch(void), read_difficulty_switch(void), video_ram_clear(void), player_record_init(obj *x);

/* ======== sprite lists: 5 bytes per sprite, filled into the buffer that is not shown ======== */
static u8 *sprite_add(const obj *x, u8 *u)   /* @b0:60BC b7 of the status = visible */
{ if (x->status & 0x80) { *u++ = x->code; *u++ = x->attr; *u++ = PX(x->h); *u++ = PX(x->v); *u++ = x->flags; } return u; }

static u8 *sprites_run(obj *x, u8 n, u8 *u)   /* @b0:609C */
{ for (int i = 0; i < n; i++) u = sprite_add(part(x, i), u); return u; }

static void sprite_list_hide_rest(u8 *u)   /* @b0:6014 17 entries behind the end: y = F0, 32x32. More would stay if the list shrank by more than 17 in 2 frames */
{ for (int i = 0; i < 17; i++, u += 5) { u[2] = 0xF0; u[4] = 0x08; } }

static void sprite_list_chip2(void)   /* @b0:6026 later entries cover earlier ones */
{
    u8 *u = shadow_ctrl3 & 0x08 ? K2_SPRITES0 : K2_SPRITES1; bool lie1 = false, lie2 = false;
    u = sprites_run(boss_mid, 6, u); u = sprites_run(enemies, 12, u); u = sprites_run(enemy_shots_last4, 4, u);
    if (stage_type == 5) { lie1 = p1_state == 2; lie2 = p2_state == 2; }                    /* corridor: a lying player is behind the shots */
    if (lie1) u = sprites_run(&player1, 8, u);                                              /* sprite_order_table @b0:6059 */
    if (lie2) u = sprites_run(&player2, 8, u);
    u = sprites_run(p1_shots, 26, u);                                                       /* 18 player shots and the first 8 enemy shots */
    if (!lie1) u = sprites_run(&player1, 8, u);
    if (!lie2) u = sprites_run(&player2, 8, u);
    sprite_list_hide_rest(u);
}
void sprite_list_build(void)   /* @b0:6000 */
{
    sprite_list_chip2();
    u8 *u = shadow_ctrl3 & 0x08 ? K1_SPRITES0 : K1_SPRITES1;
    u = sprites_run(enemies_chip1, 26, u); u = sprites_run(soldiers, 36, u);                /* 10 foes of 3 parts and 6 more parts */
    sprite_list_hide_rest(u);
}

u16 divide_word(u16 divisor)   /* @b0:60CF div_word /= divisor, returns the remainder. 007452 */
{
    MATH_000E = 0x3F; MATH_DIVISOR_HI = divisor >> 8;                                       /* $3F opens the math registers; needed again after every write, see references/schematic_facts.md */
    MATH_000E = 0x3F; MATH_DIVISOR_LO = divisor;
    MATH_000E = 0x3F; MATH_DIVIDEND_HI = div_word >> 8;
    MATH_000E = 0x3F; MATH_DIVIDEND_LO = div_word;                                          /* starts; six MUL as waiting time (the chip needs 18 clocks) */
    MATH_000E = 0x3F;
    div_word = MATH_DIVIDEND_LO << 8 | MATH_DIVIDEND_HI;                                    /* read: high byte at the odd offset */
    return MATH_DIVISOR_LO << 8 | MATH_DIVISOR_HI;
}

/* ======== power-on ======== */
static bool ram_ok(u16 at, u16 n)
{   /* in the original four copies, 6183 61E5 623C 6293 */
    for (int p = 0; p < 0x400; p += 0x55) {                                                 /* 00 55 AA FF */
        if (p > 0xFF) break;
        for (u16 i = 0; i < n; i++) { FEED(); MEM[at + i] = p; }
        for (u16 i = 0; i < n; i++) if (MEM[at + i] != (u8)p) return false;
    }
    for (u16 i = 0; i < n; i++) { FEED(); MEM[at + i] = i % 255; }                          /* 0 ... FE: finds address faults */
    for (u16 i = 0; i < n; i++) if (MEM[at + i] != i % 255) return false;
    return true;
}
_Noreturn void reset_hw_ram_test(void)   /* @b0:6111 DP = 0. No stack is used */
{
    for (u32 n = 5 * 0x8000u; n; n--) FEED();
    K1_CTRL[0] = 0; IO_COIN_COUNTER = 0;                                                    /* the shadow stores up to 616A hit 00F1-00FD because DP is still 0: no effect */
    K1_CTRL[3] = K2_CTRL[3] = 0xB6; K1_CTRL[4] = K2_CTRL[4] = 0; K1_CTRL[5] = K2_CTRL[5] = 0xE4; K1_CTRL[6] = 0x00; K2_CTRL[6] = 0x10;
    for (int i = 0; i < 3; i++) K1_CTRL[i] = K2_CTRL[i] = 0;
    K1_CTRL[7] = ~IO_DSW3 & 1 ? 0x08 : 0;                                                   /* flip; interrupts off. From here DP = 10, S = 2000 */
    if (!ram_ok(0x1000, 0x1000)) {                                                          /* @b0:62ED */
        static const u8 txt_13d_bad[] = { 0x01, 0x03, 0x14, 0x10, 0x10, 0x12, 0x11, 0x14, 0 };          /* "13D  BAD"; the normal list says 18C */
        for (int i = 0; txt_13d_bad[i]; i++) { MEM[K1_TILE_A + 0x249 - 0x20 * i] = txt_13d_bad[i]; MEM[K1_TILE_A + 0x249 - 0x20 * i - 0x400] = 0; }
        boot_reset();
    }
    for (int i = 0; i < 6; i++) mem_flags[i] = 2 * i;
    if (!ram_ok(0x0C00, 0x0100)) mem_flags[1] |= 0x80;                                      /* palette RAM; this code is the area the check at 8A6E looks at */
    if (!ram_ok(0x2000, 0x2000)) mem_flags[2] |= 0x80;                                      /* chip 1 */
    if (!ram_ok(0x4000, 0x2000)) mem_flags[3] |= 0x80;                                      /* chip 2 */
    boot_check_roms();
}
static void fill(u16 from, u16 to, u8 v) { for (u16 i = from; i < to; i++) MEM[i] = v; }    /* the original feeds the watchdog in all these loops */
void video_ram_clear(void)   /* @b0:630E */
{
    fill(0x2400, 0x2800, 0x10); fill(0x2000, 0x2400, 0); fill(0x4400, 0x4800, 0x10); fill(0x4000, 0x4400, 0);
    fill(0x2C00, 0x3000, 0x10); fill(0x2800, 0x2C00, 0); fill(0x4C00, 0x5000, 0x10); fill(0x4800, 0x4C00, 0);
    fill(0x3000, 0x4000, 0); fill(0x5000, 0x5E00, 0);                                       /* 5E00-5FFF stay */
}
static void test_pattern_draw(void)   /* @b0:638B yellow grid of 16 pixel squares, colour 0 */
{
    for (int r = 0; r < 14; r++) for (int area = 0; area < 2; area++) for (int c = 0; c < (area ? 15 : 3); c++) {   /* text column from cell 41, picture from 40 */
        u16 at = (area ? K1_TILE_A + 0x40 : K1_TILE_B + 0x41) + 0x40 * r + 2 * c;
        MEM[at] = 0x2E; MEM[at + 1] = 0x2C; MEM[at + 0x20] = 0x2F; MEM[at + 0x21] = 0x2D;
        MEM[at - 0x400] = MEM[at - 0x3FF] = MEM[at - 0x3E0] = MEM[at - 0x3DF] = 0; }
}
_Noreturn void screen_test_init(void)   /* @b0:63E7 */
{
    static const u8 bonus_life_table[4][7] = {                                              /* @b0:654B repeat, first bonus, interval; BCD * 100 */
        { 1, 0x00, 0x03, 0x00, 0x00, 0x07, 0x00 }, { 1, 0x00, 0x04, 0x00, 0x00, 0x08, 0x00 }, { 0, 0x00, 0x04, 0x00, 0, 0, 0 }, { 0, 0x00, 0x05, 0x00, 0, 0, 0 } };
    static const u8 coin1_rate_table[16][2] = { { 1, 1 }, { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 1, 6 }, { 1, 7 }, { 2, 1 }, { 2, 3 }, { 2, 5 }, { 3, 1 }, { 3, 2 }, { 3, 4 }, { 4, 1 }, { 4, 3 }, { 1, 0xFF } };
    static const u8 coin2_rate_table[16][2] = { { 1, 1 }, { 1, 2 }, { 1, 3 }, { 1, 4 }, { 1, 5 }, { 1, 6 }, { 1, 7 }, { 2, 1 }, { 2, 3 }, { 2, 5 }, { 3, 1 }, { 3, 2 }, { 3, 4 }, { 4, 1 }, { 4, 3 }, { 0xFF, 0 } };
    extern const u8 default_rank_table[8][8];                                               /* @b0:65AB KKK 25800, SSS 22200, KKK 19500, HHH 13800, KKK 13000, KKK 12000, NNN 11000, INC 10000 */
    for (u32 n = 7 * 0x10000u; n; n--) FEED();                                              /* memory test result stays on the screen */
    fill(0x2000, 0x2400, 0); test_pattern_draw(); fill(0x3000, 0x4000, 0); fill(0x5000, 0x6000, 0);
    for (u32 n = 3 * 0x10000u; n; n--) FEED();
    fill(0x1000, 0x2000, 0); video_ram_clear();
    snd_q_read = snd_q_write = snd_queue; cmd_q_read = cmd_q_write = cmd_queue;
    for (int i = 0; i < 32; i++) cmd_queue[i] = 0xFFFF;
    for (int i = 0; i < 64; i++) rank_table[0][i] = default_rank_table[0][i];
    for (int i = 0; i < 4; i++) high_score[i] = default_rank_table[0][4 + i];
    IO_SOUNDLATCH = 0; IO_SOUND_IRQ = 0;
    dsw1_inv = ~IO_DSW1; dsw2_inv = ~IO_DSW2; dsw3_inv = ~IO_DSW3;                          /* @b0:6492 1 = switch closed */
    free_play = (dsw1_inv & 0x0F) == 0x0F;
    coin1_rate = coin1_rate_table[dsw1_inv & 0x0F][0]; coin1_credits = coin1_rate_table[dsw1_inv & 0x0F][1];
    coin2_rate = coin2_rate_table[dsw1_inv >> 4][0]; coin2_credits = coin2_rate_table[dsw1_inv >> 4][1];
    read_lives_switch();
    cabinet_flag = !(dsw2_inv & 0x04);                                                      /* never read */
    const u8 *b = bonus_life_table[dsw2_inv >> 3 & 3];
    bonus_repeat = b[0]; for (int i = 0; i < 3; i++) { first_bonus[i] = b[1 + i]; bonus_interval[i] = b[4 + i]; }
    read_difficulty_switch();
    demo_sound_on = dsw2_inv & 0x80 ? 0xFF : 0;
    K1_CTRL[0] = 0; IO_COIN_COUNTER = shadow_coin = 0;
    shadow_ctrl3 = 0xB6; shadow_ctrl5 = 0xE4; shadow_k1_ctrl6 = 0x00; shadow_k2_ctrl6 = 0x10;
    if (dsw3_inv & 0x04) main_mode = 3;                                                     /* service mode */
    main_start();
}
void read_lives_switch(void)   /* @b0:652A */
{ static const u8 lives_table[4] = { 2, 3, 5, 7 }; lives_per_credit = lives_table[dsw2_inv & 3]; }
void read_difficulty_switch(void)   /* @b0:6536 */
{ static const u8 difficulty_table[4] = { 0, 2, 4, 6 }; difficulty = difficulty_table[dsw2_inv >> 5 & 3]; }

/* ======== drawing commands (main loop) ======== */
extern const u8 *const text_table[24];           /* @b0:6649 0 PLAYER ONE, 1 PLAYER TWO, 2 3 PRESS START, 4 ONE PLAYER ONLY, 5 ONE OR TWO PLAYERS, 6 PLEASE DEPOSIT COIN, 7 KONAMI logo,
                                                    8 memory names, 9 A KONAMI logo and copyright, B START, C D PRESS SHOOT BUTTON; E-17 not text. Requested: 3-8, A, B */
extern const u8 *const attr_text_table[8];       /* @b0:6A70 0 CREDIT, 1 rank list, 2 4 FREE PLAY, 3 list from 3RD, 5 SCORE RANKING, 6 1ST BONUS AT, 7 AND THEN EVERY + 6 */

static void text_run(const u8 *u, bool with_attr, bool erase, u8 attr)
{
    for (;;) {
        u16 x = u[0] << 8 | u[1]; u += 2; if (with_attr) attr = *u++;
        for (;;) {
            u8 c = *u++;
            if (c == 0) continue;
            if (c == 0x3F) return;
            if (c == 0x2F) break;                                                           /* new position */
            MEM[x - 0x400] = attr; MEM[x] = erase ? 0x10 : (u8)(c - 0x30); x -= 0x20;
        }
    }
}
void cmd_text(u8 b)   /* @b0:65EB command 1 */
{
    if (!(b & 0x80) && (b & 0x40)) return;                                                  /* cmd_text_slow @b0:6637: only notes the text, nobody reads that; never requested */
    text_run(text_table[b & 0x3F], false, b & 0x80, text_attr);
}
static void attr_text_draw(u8 b)   /* @b0:6A2B b7 = erase (never used) */
{ text_run(attr_text_table[b & 0x7F], true, b & 0x80, 0); }
void cmd_set_text_attr(u8 b) { text_attr = b; }   /* @b0:678A command 2 */
void cmd_set_digit_attr(u8 b) { digit_attr = b; }   /* @b0:678D command 3, always 0 */

static u16 digit_put_attr(u8 tile, u16 x, u8 attr)   /* @b0:6BF3 */
{ MEM[x - 0x400] = attr; MEM[x] = tile; return x - 0x20; }

static void number_draw_attr(const u8 *u, u16 x, u8 attr)   /* @b0:6B5E 8 BCD digits, leading zeros blank, the last one always drawn. The original has two unrolled copies of this */
{
    bool on = false;
    for (int i = 0; i < 8; i++) { u8 d = i & 1 ? u[i / 2] & 0x0F : u[i / 2] >> 4; on |= d != 0 || i == 7; x = digit_put_attr(on ? d : 0x10, x, attr); }
}
static void number_draw(const u8 *u, u16 x)   /* @b0:685F digit_put @b0:68F4 always takes colour 0, not digit_attr */
{ number_draw_attr(u, x, 0); }
static void number_draw_10(const u8 *u, u16 x)   /* @b0:6845 the same, but if the first two digits are 0 two blanks more in front: 10 cells */
{ if (u[0] == 0) { x = digit_put_attr(0x10, x, 0); x = digit_put_attr(0x10, x, 0); } number_draw(u, x); }

static u8 bcd_add(u8 a, u8 b, u8 *carry)
{ u8 lo = (a & 15) + (b & 15) + *carry, hi = (a >> 4) + (b >> 4); if (lo > 9) { lo -= 10; hi++; } *carry = hi > 9; return (hi > 9 ? hi - 10 : hi) << 4 | lo; }

void cmd_add_score(u8 b)   /* @b0:67C8 command 4: b7 player 2, b0-3 value */
{
    static const u8 value[9][4] = { { 0 }, { 0, 0, 0x03, 0 }, { 0, 0, 0x05, 0 }, { 0, 0, 0x07, 0 }, { 0, 0, 0x10, 0 }, { 0, 0, 0x20, 0 }, { 0, 0, 0x50, 0 }, { 0, 0, 0x70, 0 }, { 0, 1, 0, 0 } };
    static const u8 million[4] = { 1, 0, 0, 0 };                                            /* value 9 */
    if (!game_running) return;
    const u8 *y = (b & 15) == 9 ? million : value[b & 15];                                  /* A-F would read other data. Value 0 is really the four bytes in front of rank_table, never written: 0 */
    u8 *x = (b & 0x80 ? p2_score_rec : p1_score_rec) + 4, c = 0;
    for (int i = 3; i >= 0; i--) x[i] = bcd_add(x[i], y[i], &c);
    int d = 0; for (int i = 0; i < 4 && !d; i++) d = x[i] - high_score[i];
    if (d >= 0) { for (int i = 0; i < 4; i++) high_score[i] = x[i]; number_draw(high_score, K1_TILE_B + 0x261); }
    number_draw(x, K1_TILE_B + (b & 0x80 ? 0x121 : 0x3A1));
}
static void clear4(u8 *x) { for (int i = 0; i < 4; i++) x[i] = 0; }
void cmd_clear_score(u8 b)   /* @b0:6900 command 5; requested with 1 and 2 only, so the high score is never cleared */
{
    if (!game_running) b = 0;
    if (b == 0 || b == 1) clear4(p1_score_rec + 4);
    if (b == 0 || b == 2) clear4(p2_score_rec + 4);
    if (b == 0 || b == 3) clear4(high_score);
}
void cmd_draw_score(u8 b)   /* @b0:6932 command 6; requested with 1 and 2 only */
{
    if (!game_running) b = 0;
    if (b == 0 || b == 1) number_draw(p1_score_rec + 4, K1_TILE_B + 0x3A1);
    if (b == 0 || b == 2) number_draw(p2_score_rec + 4, K1_TILE_B + 0x121);
    if (b == 0 || b == 3) number_draw_10(high_score, K1_TILE_B + 0x261);                    /* @b0:694A not executed; two columns too far right */
}

static void number_draw_bin(u16 n, u16 x)   /* @b0:69F3 the digits come from bin_to_digits @b0:696E (sum of BCD powers of two) */
{
    static const u16 p10[6] = { 0, 10000, 1000, 100, 10, 1 };
    for (int i = 0; i < 3; i++) for (int k = 0; k < 2; k++) { MEM[x - 0x40 * i + k] = 0x10; MEM[x - 0x40 * i + k - 0x400] = digit_attr; }    /* clears columns 0 2 4 of two lines; column 1 keeps an old digit ("90") */
    bool on = false;
    for (int i = 0; i < 6; i++) { u8 d = p10[i] ? n / p10[i] % 10 : 0; on |= d != 0; if (on) { MEM[x] = d; x -= 0x20; } }
    if (!on) MEM[x] = 0;
}
void cmd_draw_credits(u8 b)   /* @b0:6AFB command A */
{ if (free_play) { attr_text_draw(4); return; } attr_text_draw(0); number_draw_bin(credits, K1_TILE_A + 0x9D); }

void cmd_draw_ranking(u8 b)   /* @b0:6B10 command D */
{
    attr_text_draw(1); attr_text_draw(5);
    for (int i = 0; i < 8; i++) {                                                           /* ranking_line_table @b0:6BFD */
        u16 x = 0x2629 + 2 * i; u8 attr = 7 - i;
        for (int k = 0; k < 3; k++) { MEM[x - 0x20 * k] = rank_table[i][k]; MEM[x - 0x20 * k - 0x400] = attr; }
        number_draw_attr(&rank_table[i][4], x - 0xA0, attr);
    }
}
void cmd_draw_bonus_info(u8 b)   /* @b0:6C25 command E: "1ST BONUS AT n PTS", "AND THEN EVERY n PTS" */
{
    u8 n[4] = { first_bonus[0], first_bonus[1], 0, 0 };                                     /* the third byte is dropped, it is 0 in every setting */
    number_draw_10(n, 0x27B2 - 0x1A0);
    if (!bonus_repeat) { attr_text_draw(6); return; }
    n[0] = bonus_interval[0]; n[1] = bonus_interval[1];
    number_draw_10(n, 0x27B5 - 0x1A0);
    attr_text_draw(7);                                                                      /* runs on into string 6 */
}
static void label_draw(const char *y, u16 x)   /* @b0:6CFC */
{ for (; *y != 0x3F; y++) x = digit_put_attr(*y - 0x30, x, 0); }
void cmd_draw_top_line(u8 b)   /* @b0:6CAD command 10 */
{
    label_draw("HIGH?", K1_TILE_B + 0x220); number_draw(high_score, K1_TILE_B + 0x261);
    label_draw("1UP?", K1_TILE_B + 0x340); label_draw("2UP?", K1_TILE_B + 0xE0);
    if (b & 1) number_draw(p1_score_rec + 4, K1_TILE_B + 0x3A1);
    if (b & 2) number_draw(p2_score_rec + 4, K1_TILE_B + 0x121);
}
/* cmd_nop, cmd_nop_0f: commands 8 9 B C F do nothing */

/* ======== start buttons, status text, lives ======== */
#define NEW(bit) ((sys_input & (bit)) && !(sys_input_prev & (bit)))
static bool pay(void) { if (free_play) return true; if (!credits) return false; credits--; return true; }

void start_buttons(void)   /* @b0:6D1D outside of a game */
{
    bool any = false;
    if (credits | free_play) {
        if (NEW(0x08)) { pay(); p1_joined++; p1_lives = 0; join_request |= 1; any = true; }
        if (NEW(0x10) && pay()) { p2_joined++; p2_lives = 0; join_request |= 2; any = true; }       /* the last credit may have gone to player 1 */
        if (any) { game_running = 1; cmd_add_b0(5, 1); cmd_add_b0(5, 2); attract_step = game_step = sub_step = sub_step2 = 0; main_mode++; }
    }
    credits_shown = credits;
}
void cmd_add_b0(u8 command, u8 parameter)   /* @b0:6D94 */
{ *cmd_q_write++ = command << 8 | parameter; if (cmd_q_write > &cmd_queue[31]) cmd_q_write = cmd_queue; }

static const char *status_text_select(u8 lives, u8 joined, bool *steady)   /* @b0:6DC3 */
{
    *steady = joined && lives;
    if (!joined) return credits | free_play ? "PRESS@/@@START?" : "INSERT/@COIN@@?";
    return lives ? "REMAIN/@P@?" : "GAME@@/@@OVER@?";
}
static void status_text_draw(const char *u, u16 x, bool steady)   /* @b0:6DE7 */
{
    if (game_running && !steady && !(frame_count & 1)) u = "@@@@@@/@@@@@@@?";               /* flicker: blank in every even frame */
    u16 line = x;
    for (; *u != 0x3F; u++) if (*u == 0x2F) x = line + 1; else x = digit_put_attr(*u - 0x30, x, 0);
}
void status_text_update(void)   /* @b0:6DA7 every frame */
{
    bool s; const char *t;
    t = status_text_select(p1_lives, p1_joined, &s); status_text_draw(t, K1_TILE_B + 0x383, s);
    t = status_text_select(p2_lives, p2_joined, &s); status_text_draw(t, K1_TILE_B + 0x123, s);
}
void lives_draw_one(u8 lives, u16 x)   /* @b0:6E75 the life in play is not counted */
{
    u8 b = lives - 1; if ((b & 15) > 9) b = (b & 0xF0) | 9;                                 /* BCD minus 1 */
    MEM[x] = b & 15; MEM[x + 0x20] = b >> 4; MEM[x - 0x400] = MEM[x - 0x3E0] = 0; MEM[x - 0x20] = MEM[x - 0x40] = 0x10;
}
void lives_draw_active(void)   /* @b0:6E5A */
{ if (players_active & 1) lives_draw_one(p1_lives, K1_TILE_B + 0x304); if (players_active & 2) lives_draw_one(p2_lives, K1_TILE_B + 0xA4); }

static void lives_add_and_draw(u8 player)   /* @b0:6EBD lives_add @b0:6EC7 */
{
    u8 c = 0;
    if (player == 0) { p1_lives = bcd_add(p1_lives, lives_per_credit, &c); lives_draw_one(p1_lives, K1_TILE_B + 0x304); }
    else { p2_lives = bcd_add(p2_lives, lives_per_credit, &c); lives_draw_one(p2_lives, K1_TILE_B + 0xA4); }
    lives_draw_active();
}
void continue_give_lives(void)   /* @b0:6EA2 */
{ if (continue_request & 1) lives_add_and_draw(0); if (continue_request & 2) lives_add_and_draw(1); continue_request = 0; }

void player_setup(void)   /* @b0:6EEA start or restart the players in join_request, which is not cleared */
{
    for (int i = 0; i < 2; i++) {
        u8 bit = 1 << i; obj *x = i ? &player2 : &player1;
        if (!(join_request & bit)) continue;
        players_active |= bit;
        if (game_step == 3 && stage_palette == 0) lives_add_and_draw(i);                    /* start of the first stage; a late or continuing player gets his lives from continue_give_lives */
        x->sub = i; player_record_init(x);
    }
}
void player_record_init(obj *x)   /* @b0:6F36 */
{
    extern const u8 player1_template[0x48], player2_template[0x48];                         /* three parts */
    static const u8 start_pos_table[2][6][2] = {                                            /* @b0:7007 h, v by stage_type */
        { { 0x90, 0xBF }, { 0x98, 0x30 }, { 0, 0 }, { 0x98, 0x30 }, { 0, 0 }, { 0x90, 0xA0 } }, { { 0x50, 0xBF }, { 0x48, 0x30 }, { 0, 0 }, { 0xB0, 0x30 }, { 0, 0 }, { 0x50, 0xA0 } } };
    const u8 *t = x->sub ? player2_template : player1_template, *p;
    for (int i = 0; i < 0x48; i++) ((u8 *)x)[i] = t[i];
    p = start_pos_table[x->sub][stage_type];
    F(x, -0x0C) = F(x, 0x06) = F(x, 0x24) = p[0]; F(x, 0x0C) = p[0] + 0x10;                 /* high bytes of h: parts 1, old position, 3; part 2 */
    F(x, -0x0A) = F(x, 0x07) = p[1]; F(x, 0x0E) = F(x, 0x26) = p[1] - 0x10;                 /* v */
}

/* ======== steps of the game ======== */
void game_over_check(void)   /* @b0:7023 */
{ if (all_players_out) { game_step = 6; sub_step = sub_step2 = 0; step_timer = 0x20; } }

void join_check(void)   /* @b0:7035 start buttons during a game or the continue screen */
{
    if (!game_running) return;
    join_request = 0;
    if (credits | free_play) {
        u8 *joined[2] = { &p1_joined, &p2_joined };                                         /* cleared only on the continue screen: whoever has lost his lives has to wait for it */
        for (int i = 0; i < 2; i++) {
            if (*joined[i] || !NEW(0x08 << i)) continue;
            if (!pay()) break;
            continue_request |= 1 << i;
            if ((players_active & 1 << i) && game_step != 6) continue;                      /* cannot happen: active players have joined */
            ++*joined[i]; join_request |= 1 << i; cmd_add_b0(5, i + 1); cmd_add_b0(6, i + 1);
        }
    }
    credits_shown = credits;
}
static void extra_life_player(u8 *rec, u16 lives_at)   /* @b0:70E1 */
{
    u8 c = 0;
    if ((rec[4] << 8 | rec[5]) < (rec[1] << 8 | rec[2])) return;                            /* upper 4 digits; the third byte is not compared */
    if (!bonus_repeat && rec[8]) return;                                                    /* one only, already given */
    rec[8] = 1; tmp54++;
    rec[9] = bcd_add(rec[9], 1, &c); lives_draw_one(rec[9], lives_at);
    if (bonus_repeat) { c = 0; rec[2] = bcd_add(rec[2], bonus_interval[1], &c); rec[1] = bcd_add(rec[1], bonus_interval[0], &c); }
}
void extra_life_check(void)   /* @b0:70CA */
{
    if (!game_running) return;
    if (players_active & 1) extra_life_player(p1_score_rec, K1_TILE_B + 0x304);
    if (players_active & 2) extra_life_player(p2_score_rec, K1_TILE_B + 0xA4);
}
static void set_first_bonus(u8 *rec)   /* @b0:7150 */
{ for (int i = 0; i < 3; i++) rec[1 + i] = first_bonus[i]; rec[8] = 0; }
void game_init_rank(void)   /* @b0:7138 */
{ rank = rank_at_start = difficulty; read_lives_switch(); set_first_bonus(p1_score_rec); set_first_bonus(p2_score_rec); players_active = 0; sub_step++; }

static void request_clear(void) { clear_busy = 1; cmd_add_b0(0, 0); }                       /* the original sets or increments the flag */
static void set_screen_flip_b0(void)   /* @b0:71EE */
{ shadow_ctrl7 = (shadow_ctrl7 & ~0x08) | (dsw3_inv & 1 ? 0x08 : 0); K1_CTRL[7] = shadow_ctrl7; }
static void scroll_reset_b0(void)   /* @b0:7200 */
{ K1_CTRL[0] = K2_CTRL[0] = K1_CTRL[2] = K2_CTRL[2] = 0; k1_scroll_x = k1_scroll_y = 0; }
static void clear_object_ram_b0(void)   /* @b0:7212 as objects_clear */
{ fill(0x1200, 0x1F80, 0); fill(0x3300, 0x3800, 0); fill(0x3B00, 0x3FC0, 0); fill(0x5300, 0x5800, 0); }
static void coin_port(u8 mask) { shadow_coin &= mask; IO_COIN_COUNTER = shadow_coin; }      /* b0 b1 coin counters, b2 (END pin) never set, b6 not connected */

void game_init_clear(void)   /* @b0:715E */
{ sub_step++; request_clear(); }
void game_init_end(void)   /* @b0:7168 */
{ if (!clear_busy) { scroll_reset_b0(); coin_port(0xF8); game_step++; sub_step = 0; } }
void stage_init_end(void)   /* @b0:717D */
{
    set_screen_flip_b0(); end_wait_timer = stage_time = 0; shadow_k1_ctrl6 = 0x00; shadow_k2_ctrl6 = 0x10;
    clear_object_ram_b0(); game_step++; sub_step = sub_step2 = 0;
}
void stage_intro_text(void)   /* @b0:7199 */
{ sub_step++; cmd_add_b0(2, 0); cmd_add_b0(1, 0x0B); step_timer = 0x20; }                   /* "START" */
void stage_intro_wait(void)   /* @b0:71AC */
{ if (--step_timer == 0) { request_clear(); sub_step++; } }
void stage_intro_clear(void)   /* @b0:71BB */
{ if (!clear_busy) { all_players_out = 0; clear_busy = 1; /* stays until the next clear screen */ cmd_add_b0(0x0B, 0); cmd_add_b0(8, 0x10); /* no operation */ sub_step++; } }

void stage_end_init(void)   /* @b0:724F */
{
    stage_time = 0;
    if (stage_type == 0) { u8 b = rank_at_start + 3; if (b > 0x0C) b = 0x0C; rank_at_start = rank = b; }
    join_request = players_active; clear_object_ram_b0(); sub_step++; request_clear();
}

void main_mode_init(void)   /* @b0:71D4 main mode 0, once */
{ set_screen_flip_b0(); coin_port(0xBF); scroll_reset_b0(); game_step = sub_step = sub_step2 = game_running = 0; main_mode++; }
void attract_init(void)   /* @b0:728A */
{ coin_port(0xB8); attract_step++; game_step = sub_step = 0; }
void title_init(void)   /* @b0:723C */
{ scroll_reset_b0(); set_screen_flip_b0(); request_clear(); sub_step++; }
void title_no_credit(void)   /* @b0:729C */
{ cmd_add_b0(1, 6); step_timer = 0x60; sub_step++; sub_step2 = 0; player1.status = 0; p1_state = 0; }
void title_no_credit_wait(void)   /* @b0:72B1 */
{ if (--step_timer == 0) { attract_step++; sub_step = sub_step2 = 0; step_timer = 0x20; } }
void title_credit(void)   /* @b0:72C0 */
{
    if (--step_timer == 0) { attract_step++; game_step = sub_step = step_timer = title_blink_count = 0; return; }
    cmd_add_b0(2, 0); cmd_add_b0(1, 3);                                                     /* PRESS START */
    u8 t = title_blink_count++ & 0x1F;
    if (t == 0) cmd_add_b0(1, credits == 1 && !free_play ? 4 : 5);                          /* ONE PLAYER ONLY / ONE OR TWO PLAYERS */
    else if (t == 0x14) cmd_add_b0(1, 0x85);                                                /* erase */
}
void demo_init(void)   /* @b0:7302 */
{ if (!clear_busy) { game_step++; request_clear(); } }
void ranking_init(void)   /* @b0:7311 */
{ if (!clear_busy) { game_step++; request_clear(); } }
void ranking_wait(void)   /* @b0:7321 */
{ if (--step_timer == 0) attract_step = game_step = sub_step = 0; }

/* ======== continue screen: letters in the foe records, the number out of 30 dots in the player records ======== */
static const u16 word_continue[8] = { 0x048C, 0x078C, 0x0788, 0x0980, 0x0684, 0x0788, 0x0984, 0x0584 };       /* @b0:7432 sprite code, sub tile */
static const u16 word_the_end[8] = { 0x0980, 0x0680, 0x0584, 0x0480, 0x0584, 0x0788, 0x0580, 0x0480 };        /* @b0:7442 "THE END " */

static void dot(obj *x, u8 h, u8 v, u16 tile)
{ x->status = 0x81; x->flags = 0x06; F(x, -0x0C) = h; F(x, -0x0A) = v; x->code = tile >> 8; x->attr = tile; }                /* 8x8 pixels */
static void word_init(const u16 *u)   /* @b0:7381 */
{ for (int i = 0; i < 8; i++) dot(part(soldiers, i), 0x98 - 8 * i, 0x50, u[i]); }
static void dots_init(void)   /* @b0:7354 */
{
    static const u8 dot_offsets[30][2] = {                                                  /* @b0:7452 to the left, down */
        { 0, 0 }, { 0, 8 }, { 0, 16 }, { 0, 24 }, { 0, 32 }, { 0, 40 }, { 0, 48 }, { 8, 0 }, { 8, 24 }, { 8, 48 }, { 16, 0 }, { 16, 24 }, { 16, 48 }, { 24, 0 }, { 24, 8 }, { 24, 16 }, { 24, 24 }, { 24, 32 }, { 24, 40 }, { 24, 48 },    /* 8 */
        { 40, 48 }, { 48, 0 }, { 48, 8 }, { 48, 16 }, { 48, 24 }, { 48, 32 }, { 48, 40 }, { 48, 48 }, { 56, 8 }, { 56, 48 } };                                                                                                               /* 1 */
    for (int i = 0; i < 30; i++) dot(part(&player1, i), 0x70 + dot_offsets[i][0], 0x70 + dot_offsets[i][1], 0x0200);
}
void continue_init(void)   /* @b0:732C */
{
    if (continue_count < 3) { word_init(word_continue); dots_init(); }
    part(&player1, 8)->status = part(&player1, 11)->status = 0;                             /* the bar of the 8: the number reads 10 */
    p1_joined = p2_joined = 0;                                                              /* both may buy in again */
    continue_digit = 10; continue_digit_timer = 0x80; sub_step++; all_players_out = 0;
}
static void countdown_draw(void)   /* @b0:73F9 */
{
    static const u8 digit_patterns[11][3] = { { 0x0F, 0xF6, 0xFF }, { 0, 0, 0x7F }, { 0x0F, 0x3F, 0xCF }, { 0x09, 0x3F, 0xFF }, { 0x01, 0xE9, 0x7E }, { 0x09, 0xFF, 0xF9 }, { 0x0F, 0xFF, 0xF9 }, { 0, 0x24, 0xFF }, { 0x0F, 0xFF, 0xFF }, { 0x09, 0xFF, 0xFF }, { 0, 0, 0 } };
    for (int i = 0; i < 24; i++) part(&player1, i)->status = digit_patterns[continue_digit][2 - i / 8] >> (i & 7) & 1 ? 0x81 : 0;
    for (int i = 24; i < 30; i++) part(&player1, i)->status = 0;
}
static void continue_blank(void)   /* @b0:73C3 */
{ continue_digit = 10; countdown_draw(); sub_step++; }
void continue_countdown_step(void)   /* @b0:73AC */
{
    if (game_step == 4) {                                                                   /* somebody continues */
        continue_count++; continue_blank();                                                 /* sub_step becomes 1; play does not use it */
        for (int i = 0; i < 30; i++) part(soldiers, i)->status = 0;
        for (int p = 0; p < 2; p++) if (players_active & 1 << p) for (int i = 0; i < 3; i++) part(p ? &player2 : &player1, i)->status = 0x83;         /* set_player_status @b0:73F1 */
        return;
    }
    if (--continue_digit_timer) return;                                                     /* 128 frames for the 10, 64 for 9 ... 0 */
    continue_digit_timer = 0x40;
    if ((s8)--continue_digit >= 0) { countdown_draw(); return; }
    continue_count = 0; continue_blank();                                                   /* nobody: on to THE END */
}
void the_end_init(void)   /* @b0:74AF */
{ word_init(word_the_end); step_timer = 0xFF; sub_step++; }
void the_end_wait(void)   /* @b0:7274 */
{ if (--step_timer == 0) { clear_object_ram_b0(); request_clear(); sub_step++; end_wait_timer = 0x50; } }
void the_end_clear(void)   /* @b0:74BC */
{
    if (clear_busy) return;
    shadow_k1_ctrl6 &= 0xCF; K1_CTRL[6] = shadow_k1_ctrl6;
    if (--end_wait_timer == 0) { game_step++; sub_step = sub_step2 = 0; }                   /* name entry */
}
void text_draw_rom(const u8 *u, u16 x)   /* @b0:74D5 at once, not by command: colour, characters, '?' */
{
    u8 colour = *u++;
    for (; *u != 0x3F; u++) { MEM[x - 0x400] = colour; MEM[x] = *u - 0x30; x -= 0x20; if (x < 0x2400) x += 0x400; }
}
/* Not called: unused_show_lives @b0:7126 (as player_lives_draw in the fixed ROM). */
