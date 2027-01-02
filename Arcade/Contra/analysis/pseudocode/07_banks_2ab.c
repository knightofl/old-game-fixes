/* Service mode (bank 2, 6000-6900), composed sprites (bank A, 72CA-768B) and helpers of the stage enemies (bank B, 6F18-7201).
 * h = monitor horizontal, 0 = right edge, grows to the LEFT; v = vertical, grows down. */
#include "contra.h"

/* ############################################################ bank 2: service mode (main mode 3) */
extern u8 vram[0x8000];                     /* CPU addresses $0000-$7FFF: chips, tiles, I/O */
#define K1_TILE_A 0x2400                    /* tile codes; the colours lie $400 lower */
#define K1_TILE_B 0x2C00
#define K2_TILE_A 0x4400
#define K2_4C00   0x4C00
#define PALETTE_AT 0x0C00
#define BLANK     0x10
#define IO_COIN_COUNTER vram[0x18]
extern volatile u8 IO_SYSTEM, IO_P1, IO_P2, IO_DSW1, IO_DSW2, IO_DSW3, IO_WATCHDOG, K2_CTRL7, K1_CTRL6, K2_CTRL6;      /* inputs are active low */
extern u8 svc_screen, svc_step, svc_start_now, svc_start_prev, svc_tmp8, svc_tmp9, svc_coin_bit, svc_coin_phases, svc_coin_rounds;      /* $1800-$180C */
extern u8 shadow_ctrl7, flip_flag, shadow_k1_ctrl6, shadow_k2_ctrl6, text_attr, slow_text_flag, clear_busy;
extern u16 slow_text_pos; extern const u8 *slow_text_ptr;
extern u8 snd_queue[0x40]; extern u8 *snd_q_write;          /* $11B0-$11EF */

extern const u8 *const svc_text_table[0x37];                /* @b2:64A4 text = screen address, characters (tile = code - $30, '@' = blank, '[' = apostrophe), $2F = new address, $3F = end */
static const u8 svc_coinage_table[15][2] = { {1,1}, {1,2}, {1,3}, {1,4}, {1,5}, {1,6}, {1,7}, {2,1}, {2,3}, {2,5}, {3,1}, {3,2}, {3,4}, {4,1}, {4,3} };     /* @b2:6C10 coins, plays */
static const u8 svc_bonus_texts[4] = { 0x20, 0x21, 0x22, 0x23 }, svc_difficulty_texts[4] = { 0x2A, 0x29, 0x28, 0x27 };         /* @b2:6C2E @b2:6C32 */
static const u8 svc_lives_digits[4] = { 7, 4, 3, 2 };       /* @b2:6C36 BUG: the second one gives 5 lives in the game (b0:6547: 2, 3, 5, 7 by the inverted switches) */
static const u8 svc_color_bar_tiles[8] = { 0x10, 0x31, 0x32, 0x38, 0x37, 0x36, 0x3B, 0x3F };       /* @b2:6C3A */
extern const u8 svc_color_block_tiles[28];                  /* @b2:6C42 */
extern const u16 svc_palettes[3][16];                       /* @b2:6C5E */
static const u8 svc_hex_tiles[16] = { 0,1,2,3,4,5,6,7,8,9,0x11,0x12,0x13,0x14,0x15,0x16 };     /* @b2:6394 */
#define SVC_SOUNDS 0x44
extern const u8 svc_sound_codes[SVC_SOUNDS];                /* @b2:6901 00, 05-3B, 40-4A, 80 */

static void tile(u16 at, u8 code) { vram[at] = code; }

static void svc_next_screen(void) { svc_screen++; svc_step = 0; }      /* @b2:6087 */
static void svc_next_on_starts(void)   /* @b2:607D both start buttons down, and not both down one frame before */
{
    if (svc_start_now == 0 && svc_start_prev != 0) svc_next_screen();
}
static void svc_show_bits_a(u16 at, u8 n, u8 a) { for (; n; n--, a >>= 1, at += 2) tile(at, a & 1 ? 0 : 1); }          /* @b2:608E one below the other; 1 = pressed */
static void svc_show_bits_b(u16 at, u8 n, u8 a) { for (; n; n--, a >>= 1, at -= 0x40) tile(at, a & 1 ? 0 : 1); }       /* @b2:60A0 side by side */

static void svc_clear_screen(u8 attr)   /* @b2:63F5 */
{
    for (int i = 0; i < 0x400; i++) {
        vram[K1_TILE_A + i] = vram[K2_TILE_A + i] = BLANK;
        vram[K1_TILE_A - 0x400 + i] = vram[K2_TILE_A - 0x400 + i] = attr;
    }
    for (int row = 0; row < 32; row++) for (int i = 0; i < 5; i++) {       /* text columns; behind chip 2 this is work RAM */
        vram[K1_TILE_B + row * 32 + i] = vram[K2_4C00 + row * 32 + i] = BLANK;
        vram[K1_TILE_B - 0x400 + row * 32 + i] = vram[K2_4C00 - 0x400 + row * 32 + i] = attr;
    }
    clear_busy = 0;
}
static void svc_print(u8 number)   /* @b2:6446 b7 = wipe the text, b6 = only note its address; both are never requested */
{
    const u8 *u = svc_text_table[number & 0x3F];
    u16 at = u[0] << 8 | u[1];
    u += 2;
    if (!(number & 0x80) && (number & 0x40)) { slow_text_flag = 1; slow_text_pos = at; slow_text_ptr = u; return; }        /* @b2:6492 */
    for (;;) {
        u8 c = *u++;
        if (c == 0) continue;
        if (c == 0x3F) return;
        if (c == 0x2F) { at = u[0] << 8 | u[1]; u += 2; continue; }
        vram[at - 0x400] = text_attr;
        tile(at, number & 0x80 ? BLANK : c - 0x30);
        at -= 0x20;
    }
}
static void svc_palette_normal(void) { K1_CTRL6 = shadow_k1_ctrl6 = (shadow_k1_ctrl6 & 0xCF) | 0x10; }     /* @b2:63E3 chip 1 on palette bank 1 */
static void svc_palette_color_test(void) { K1_CTRL6 = shadow_k1_ctrl6 |= 0x30; }                           /* @b2:63EB bank 3 */
static void svc_init_palette(void)   /* @b2:63B7 screen 0 */
{
    for (int p = 0; p < 3; p++) for (int i = 0; i < 16; i++) {             /* colours 48-63, 80-95, 112-127; low byte first in the hardware */
        vram[PALETTE_AT + 0x60 + p * 0x40 + 2 * i] = (u8)svc_palettes[p][i];
        vram[PALETTE_AT + 0x61 + p * 0x40 + 2 * i] = svc_palettes[p][i] >> 8;
    }
    svc_palette_normal();
    K2_CTRL6 = shadow_k2_ctrl6 = (shadow_k2_ctrl6 & 0xCF) | 0x20;
    svc_next_screen();
}
static void svc_io_test(void)   /* @b2:602F screen 1 */
{
    if (svc_step == 0) { svc_clear_screen(0); svc_print(0x18); svc_step++; return; }
    svc_show_bits_a(K1_TILE_A + 0x2A4, 6, IO_P1);
    svc_show_bits_a(K1_TILE_A + 0x244, 6, IO_P2);
    svc_show_bits_a(K1_TILE_A + 0xC4, 5, IO_SYSTEM);
    svc_show_bits_b(K1_TILE_A + 0x275, 8, IO_DSW1);
    svc_show_bits_b(K1_TILE_A + 0x277, 8, IO_DSW2);
    svc_show_bits_b(K1_TILE_A + 0x279, 4, IO_DSW3);
    svc_next_on_starts();
}
static void svc_coin_first(void) { tile(K1_TILE_A + 0x109, 1); svc_coin_bit = 1; svc_coin_phases = 0; }    /* @b2:60D6 */
static void svc_coin_test(void)   /* @b2:60B3 screen 2: 4 pulses on each counter, two rounds, 16 frames on and 16 off */
{
    if (svc_step == 0) {
        svc_clear_screen(0); svc_print(0x19); svc_print(0x36);
        svc_tmp8 = 16; svc_tmp9 = 0; svc_coin_rounds = 2; svc_step++;
        svc_coin_first();
        return;
    }
    if (--svc_tmp8 == 0) {                                  /* @b2:60E4 */
        IO_COIN_COUNTER = svc_tmp9 ? 0 : svc_coin_bit;
        svc_coin_phases++;
        svc_tmp8 = 16;
        svc_tmp9 = ~svc_tmp9;
        if (svc_coin_phases == 16) {
            if (--svc_coin_rounds == 0) { svc_next_screen(); return; }
            svc_coin_first();
        } else if (svc_coin_phases == 8) { svc_coin_bit = 2; tile(K1_TILE_A + 0x109, 2); }
    }
    svc_next_on_starts();
}
static void coinage(u8 n, u8 text, u16 coins_at)            /* written out twice */
{
    svc_print(text);
    u8 coins = svc_coinage_table[n][0], plays = svc_coinage_table[n][1];
    tile(coins_at, coins); tile(coins_at - 0x100, plays);
    if (coins == 1) tile(coins_at - 0xC0, BLANK);           /* the plural S */
    if (plays == 1) tile(coins_at - 0x1C0, BLANK);
}
static void svc_dip_screen(void)   /* @b2:6124 screen 3, drawn again in every frame */
{
    if (svc_step == 0) { svc_step++; svc_clear_screen(0); svc_print(0x1A); return; }
    u8 n = ~IO_DSW1 & 0x0F;
    if (n == 15) { svc_print(0x24); svc_print(0x1D); }      /* free play, line of coin 2 wiped */
    else {
        svc_tmp8 = n;
        coinage(n, 0x1B, K1_TILE_A + 0x282);
        n = (u8)~IO_DSW1 >> 4;
        if (n == 15) svc_print(0x1E);                       /* slot 2 not valid */
        else { svc_tmp8 = n; coinage(n, 0x1C, K1_TILE_A + 0x284); }
    }
    svc_print(0x1F);                                        /* @b2:61AB */
    svc_print(svc_bonus_texts[(u8)~IO_DSW2 >> 3 & 3]);
    svc_print(IO_DSW2 & 0x80 ? 0x26 : 0x25);                /* demo sounds */
    svc_print(svc_difficulty_texts[IO_DSW2 >> 5 & 3]);
    tile(K1_TILE_A + 0x192, svc_lives_digits[IO_DSW2 & 3]); /* @b2:61E4 */
    svc_print(IO_DSW3 & 1 ? 0x31 : 0x32);
    svc_print(IO_DSW3 & 4 ? 0x2D : 0x2E);
    svc_print(IO_DSW3 & 8 ? 0x2F : 0x30);
    svc_next_on_starts();
}
static void svc_draw_pattern(void)   /* @b2:6884 crosshatch: 2 x 2 blocks $2E $2C / $2F $2D on both layers of chip 1, colour 0 */
{
    static const struct { u16 at; u8 lines, blocks, skip; } area[2] = { { 0x2C41, 14, 3, 0x3A }, { 0x2440, 14, 15, 0x22 } };
    for (int i = 0; i < 2; i++) {
        u16 x = area[i].at;
        for (u8 a = area[i].lines; a; a--, x += area[i].skip)
            for (u8 b = area[i].blocks; b; b--, x += 2) {
                vram[x] = 0x2E; vram[x + 1] = 0x2C; vram[x + 0x20] = 0x2F; vram[x + 0x21] = 0x2D;
                vram[x - 0x400] = vram[x - 0x3FF] = vram[x - 0x3E0] = vram[x - 0x3DF] = 0;
            }
        IO_WATCHDOG = 0;                                    /* long loop */
    }
}
static void svc_pattern_screen(void)   /* @b2:63A4 screen 4 */
{
    if (svc_step) { svc_next_on_starts(); return; }
    svc_step++;
    svc_draw_pattern();
}
static const u8 *svc_color_blocks(const u8 *u, u16 at, u8 n)   /* @b2:62BC n blocks of 2 x 4 cells, attribute 0 */
{
    for (; n; n--, at += 2, u++)
        for (int i = 0; i < 4; i++) for (int j = 0; j < 2; j++) { vram[at - 0x20 * i + j] = *u; vram[at - 0x400 - 0x20 * i + j] = 0; }
    return u;
}
static void svc_color_test(void)   /* @b2:6216 screen 5 */
{
    if (svc_step == 0) { svc_palette_color_test(); svc_step++; svc_clear_screen(0); svc_print(0x33); return; }
    if (svc_step == 1) {
        u16 at = K1_TILE_A + 0x383;
        for (int bar = 0; bar < 8; bar++) for (int col = 0; col < 3; col++, at -= 0x20)        /* 8 bars of 3 x 8 cells */
            for (int i = 0; i < 8; i++) { vram[at + i] = svc_color_bar_tiles[bar]; vram[at + i - 0x400] = 0; }
        const u8 *u = svc_color_block_tiles;                /* @b2:625E */
        u = svc_color_blocks(u, K1_TILE_A + 0x34E, 7);
        u = svc_color_blocks(u, K2_TILE_A + 0x28E, 3);
        u = svc_color_blocks(u, K1_TILE_A + 0x294, 4);
        u = svc_color_blocks(u, K2_TILE_A + 0x1CE, 6);
        u = svc_color_blocks(u, K1_TILE_A + 0x1DA, 1);
        u = svc_color_blocks(u, K2_TILE_A + 0x10E, 6);
        svc_step++;
        svc_color_blocks(u, K1_TILE_A + 0x11A, 1);
        return;
    }
    svc_next_on_starts();                                   /* @b2:62B1 */
    if (svc_step == 0) svc_palette_normal();
}
static void svc_send_sound(u8 number)   /* @b2:68E0 */
{
    *snd_q_write++ = svc_sound_codes[number];               /* the tests of DSW3 b2 and demo_sound_on before it have no effect */
    if (snd_q_write == snd_queue + 0x40) snd_q_write = snd_queue;
}
static bool start1_pressed(void) { return svc_start_now == 0x10 && svc_start_prev == 0x18; }       /* start 1 alone, new */
static void svc_sound_test(void)   /* @b2:62F9 screen 6 */
{
    if (svc_step == 0) { svc_tmp8 = 1; svc_tmp9 = 24; svc_step++; svc_clear_screen(0); svc_print(0x34); svc_print(0x36); return; }
    if (svc_step != 1) {                                    /* @b2:637A all played */
        if (start1_pressed() || --svc_tmp9 == 0) { svc_send_sound(0); svc_next_screen(); return; }
    } else if (start1_pressed() || --svc_tmp9 == 0) {
        svc_send_sound(0);                                  /* @b2:6331 code 0 stops everything */
        svc_send_sound(svc_tmp8);
        tile(K1_TILE_A + 0x16F, svc_hex_tiles[svc_tmp8 >> 4]);      /* the number, not the code */
        tile(K1_TILE_A + 0x14F, svc_hex_tiles[svc_tmp8 & 15]);
        svc_tmp9 = 240;
        if (++svc_tmp8 == SVC_SOUNDS) svc_step++;
    }
    svc_next_on_starts();                                   /* @b2:636D */
    if (svc_step == 0) svc_send_sound(0);
}
static void svc_restart(void) { svc_screen = 1; }           /* @b2:63B1 screen 7 */

static void svc_run(void)   /* @b2:6002 once per frame from 81FD */
{
    svc_start_prev = svc_start_now;
    svc_start_now = IO_SYSTEM & 0x18;                       /* 0 = pressed */
    shadow_ctrl7 = (shadow_ctrl7 & 0xF7) | (IO_DSW3 & 1 ? 0 : 8);   /* picture upside down */
    K2_CTRL7 = flip_flag = shadow_ctrl7 & 8;
    switch (svc_screen) {
    case 0: svc_init_palette(); break;  case 1: svc_io_test(); break;       case 2: svc_coin_test(); break;   case 3: svc_dip_screen(); break;
    case 4: svc_pattern_screen(); break; case 5: svc_color_test(); break;   case 6: svc_sound_test(); break;  case 7: svc_restart(); break;
    }
}

/* ############################################################ bank A: composed sprites
 * Players and foes consist of up to 4 sprites, $18 bytes apart: part 0 at X, parts 1-3 behind it.
 * Script: attribute, (kind << 4 | sprite code bits 8-11), then frames = one code per part and a duration (b7 = last frame of the script, a pointer to the next frame follows).
 * The byte in front of the first frame of a script is the kind; so a pointer to a first frame allows a change of script.
 * Kinds: 0 2 5 F = parts 0-2 in one script. 3 4 6 7 E = parts 1-3 (lower half) with the script of part 1, part 0 has its own. 8 9 A = four parts. B C D = one part. 1 = upper half only. */
#define PART(o, k)  ((obj *)((u8 *)(o) + 0x18 * (k)))
#define KIND(o)     ((o)->kind)             /* +04 */
#define KIND2(o)    (PART(o, 1)->kind)      /* +1C kind of the lower half; its script is +12, its timer +14 */
#define PH(o)       F(o, -0x0C)
#define PV(o)       F(o, -0x0A)
extern const u8 *frame_of(obj *part);       /* the script position -06, in bank A */
extern void frame_store(obj *part, const u8 *u);
extern const u8 *bank_a(u16 address);
static u16 word(const u8 *p) { return p[0] << 8 | p[1]; }
static void comp_place(obj *o);

static void put_code(obj *p, u8 code, u8 head) { p->code = code; p->attr = head & 0x0F; }
static void put_attr(obj *p, u8 a) { p->flags = a | (p->flags & 1); }      /* b0 is bit 8 of v */
static void comp_put_codes012(obj *o, const u8 *u) { for (int k = 0; k < 3; k++) put_code(PART(o, k), u[k], u[-1]); }  /* @bA:733A */
/* u = first frame of a script; the duration is stored with its b7 */
static void comp_load_parts012(obj *o, const u8 *u)   /* @bA:731D */
{
    put_attr(PART(o, 1), u[-2] & 0xF1);                     /* 16 x 16 */
    PART(o, 2)->flags = PART(o, 1)->flags;
    o->anim_t = u[3];
    put_attr(o, u[-2]);
    comp_put_codes012(o, u);
}
static void comp_load_parts123(obj *o, const u8 *u)   /* @bA:734D */
{
    PART(o, 3)->status = 0x80;
    for (int k = 1; k <= 3; k++) { PART(o, k)->flags = u[-2] & 0xF1; put_code(PART(o, k), u[k - 1], u[-1]); }
    PART(o, 1)->anim_t = u[3];
}
static void comp_load_parts0123(obj *o, const u8 *u)   /* @bA:7378 */
{
    PART(o, 3)->status = 0x80;
    o->flags = u[-2];
    for (int k = 1; k <= 3; k++) PART(o, k)->flags = u[-2] & 0xF1;
    o->anim_t = u[4];
    comp_put_codes012(o, u);
    put_code(PART(o, 3), u[3], u[-1]);
}
static void comp_load_part0(obj *o, const u8 *u) { o->anim_t = u[1]; o->flags = u[-2]; put_code(o, u[0], u[-1]); }     /* @bA:7398 */
static void comp_load(obj *o, u8 kind, const u8 *u)         /* table comp_load_table @bA:72FD */
{
    switch (kind) {
    case 0: case 2: case 5: case 15: comp_load_parts012(o, u); break;
    case 3: case 4: case 6: case 7: case 14: comp_load_parts123(o, u); break;
    case 8: case 9: case 10: comp_load_parts0123(o, u); break;
    default: comp_load_part0(o, u); break;                  /* 1 B C D */
    }
}
static void comp_start_frame(obj *o, const u8 *u)   /* @bA:72CC */
{
    frame_store(o, u);
    KIND(o) = u[-1] >> 4;
    comp_load(o, KIND(o), u);
    comp_place(o);
}
static void comp_start(obj *o, const u8 *script) { comp_start_frame(o, script + 2); }  /* @bA:72CA */
static void comp_start_lower_frame(obj *o, const u8 *u)   /* @bA:72E7 */
{
    frame_store(PART(o, 1), u);
    KIND2(o) = u[-1] >> 4;
    comp_load(o, KIND2(o), u);
    comp_place(o);
}
static void comp_start_lower(obj *o, const u8 *script) { comp_start_lower_frame(o, script + 2); }      /* @bA:72E5 */
static void comp_start_lower_by_dir(obj *o, const u16 *table) { comp_start_lower(o, bank_a(table[o->dir & 0x7F])); }   /* @bA:72E0 */

/* the kind in front of a jump target, shifted down with sign: kinds 8-F give F8-FF and never equal a stored kind */
static bool same_kind(const u8 *u, u8 kind) { return (u8)((s8)u[-1] >> 4) == kind; }   /* @bA:73EE a full load instead, no visible difference */
static void comp_step_part0(obj *o)   /* @bA:747B */
{
    if (--o->anim_t) return;
    const u8 *u = frame_of(o) + 2;
    if (u[-1] & 0x80) u = bank_a(word(u));                  /* no look at the kind */
    frame_store(o, u);
    o->anim_t = u[1] & 0x7F;
    o->code = u[0];
}
static void comp_step_parts012(obj *o)   /* @bA:73DE */
{
    if (--o->anim_t) return;
    const u8 *u = frame_of(o) + 4;
    if (u[-1] & 0x80) { u = bank_a(word(u)); if (!same_kind(u, KIND(o))) { comp_start_frame(o, u); return; } }
    frame_store(o, u);
    o->anim_t = u[3] & 0x7F;
    for (int k = 0; k < 3; k++) PART(o, k)->code = u[k];
}
static void comp_step_two_scripts(obj *o)   /* @bA:740F */
{
    comp_step_part0(o);
    if (--PART(o, 1)->anim_t) return;
    const u8 *u = frame_of(PART(o, 1)) + 4;
    if (u[-1] & 0x80) { u = bank_a(word(u)); if (!same_kind(u, KIND2(o))) { comp_start_lower_frame(o, u); return; } }
    frame_store(PART(o, 1), u);
    PART(o, 1)->anim_t = u[3] & 0x7F;
    for (int k = 1; k <= 3; k++) PART(o, k)->code = u[k - 1];
}
static void comp_step_parts0123(obj *o)   /* @bA:7448 */
{
    if (--o->anim_t) return;
    const u8 *u = frame_of(o) + 5;
    if (u[-1] & 0x80) { u = bank_a(word(u)); if (!same_kind(u, KIND(o))) { comp_start_frame(o, u); return; } }
    frame_store(o, u);
    o->anim_t = u[4] & 0x7F;
    for (int k = 0; k <= 3; k++) PART(o, k)->code = u[k];
}
static void mirror(obj *p, bool m) { p->flags = m ? p->flags | 0x20 : p->flags & 0xDF; }
static void comp_flip_part0(obj *o) { mirror(o, o->dir & 0x80); }          /* @bA:7650 */
static void comp_animate(obj *o)   /* @bA:73A9 */
{
    u8 k = KIND(o);
    if (k == 1) { comp_flip_part0(o); k = KIND2(o); }
    switch (k) {                                            /* comp_step_table @bA:73BE */
    case 0: case 2: case 5: case 15: comp_step_parts012(o); break;
    case 1: break;                                          /* no lower half */
    case 3: case 4: case 6: case 7: case 14: comp_step_two_scripts(o); break;
    case 8: case 9: case 10: comp_step_parts0123(o); break;
    default: comp_step_part0(o); break;                     /* B C D */
    }
    comp_place(o);
}

/* ---- offsets h, v of the parts from part 0: [not mirrored, mirrored][part 1, part 2] and [not mirrored, mirrored] of part 3 */
typedef s8 offs12[2][2][2]; typedef s8 offs3[2][2];
static const offs12 comp_offs_0 = {{{16,-16},{0,-16}}, {{0,-16},{16,-16}}}, comp_offs_2 = {{{-16,0},{-16,16}}, {{32,0},{32,16}}}, comp_offs_5 = {{{0,-16},{-16,0}}, {{16,-16},{32,0}}},
    comp_offs_f = {{{16,-16},{16,-32}}, {{0,-16},{0,-32}}}, comp_offs_6 = {{{16,-8},{0,-8}}, {{0,-8},{16,-8}}}, comp_offs_e = {{{16,12},{0,12}}, {{0,12},{16,12}}},
    comp_offs_347 = {{{16,-8},{0,-8}}, {{0,-8},{16,-8}}}, comp_offs_89a = {{{16,-16},{0,-16}}, {{0,-16},{16,-16}}};
static const offs3 comp_offs_3 = {{-8,-16},{24,-16}}, comp_offs_4 = {{8,-24},{8,-24}}, comp_offs_7 = {{-16,-8},{32,-8}}, comp_offs_8 = {{-16,0},{32,0}}, comp_offs_9 = {{-8,-24},{24,-24}},
    comp_offs_a = {{32,16},{-16,16}};
static const s8 comp_offs_6_part3[8][2] = { {32,-8}, {16,8}, {0,0}, {0,8}, {-16,-8}, {-8,-24}, {0,0}, {24,-24} };      /* @bA:75C5 by direction */
static const s8 comp_offs_e_part3[8][2] = { {32,12}, {0,0}, {0,0}, {0,0}, {-16,12}, {-8,-4}, {8,0}, {24,-4} };         /* @bA:7640 */

static void at(obj *o, int k, const s8 *d) { PH(PART(o, k)) = PH(o) + d[0]; PV(PART(o, k)) = PV(o) + d[1]; }       /* 8 bits: bit 8 of v is not carried over */
static void comp_place_parts12(obj *o, const offs12 t)   /* @bA:74C8 */
{
    bool m = o->dir & 0x80;
    for (int k = 0; k < 3; k++) mirror(PART(o, k), m);      /* comp_flip_parts012 @bA:74E1 */
    at(o, 1, t[m][0]); at(o, 2, t[m][1]);
}
static void comp_place_parts123(obj *o, const offs12 t, const offs3 t3)   /* @bA:75DC */
{
    bool m = o->dir & 0x80;
    comp_place_parts12(o, t);
    mirror(PART(o, 3), m);                                  /* comp_flip_part3 @bA:75A5 */
    at(o, 3, t3[m]);
}
static void comp_place_part3_dir(obj *o, const s8 (*t)[2]) { at(o, 3, t[o->dir & 0x7F]); }     /* @bA:7595 */
static void comp_place_2(obj *o)   /* @bA:751E lying body, 48 pixels wide: hides the parts that would appear at the opposite edge */
{
    comp_place_parts12(o, comp_offs_2);
    u8 a = PH(o) + 16, b = PH(PART(o, 1));
    bool wrapped = o->dir & 0x80 ? (a & 0x80) && !(b & 0x80) : !(a & 0x80) && ((u8)(b + 16) & 0x80);    /* h E0-EF, or F0-FF when not mirrored */
    if (wrapped) PART(o, 1)->status = PART(o, 2)->status = 0;       /* they stay off until somebody sets the status again */
}
static void comp_place_6(obj *o) { comp_place_parts12(o, comp_offs_6); mirror(PART(o, 3), o->dir & 0x80); comp_place_part3_dir(o, comp_offs_6_part3); }        /* @bA:758A */
static void comp_place_e(obj *o) { comp_place_parts12(o, comp_offs_e); mirror(PART(o, 3), o->dir & 0x80); comp_place_part3_dir(o, comp_offs_e_part3); }        /* @bA:7629 */
static void comp_place(obj *o)   /* @bA:7496 */
{
    u8 k = KIND(o);
    if (k == 1) k = KIND2(o);
    switch (k) {                                            /* comp_place_table @bA:74A5 */
    case 0: comp_place_parts12(o, comp_offs_0); break;
    case 1: break;
    case 2: comp_place_2(o); break;
    case 3: comp_place_parts123(o, comp_offs_347, comp_offs_3); break;
    case 4: comp_place_parts123(o, comp_offs_347, comp_offs_4); break;
    case 5: comp_place_parts12(o, comp_offs_5); break;
    case 6: comp_place_6(o); break;
    case 7: comp_place_parts123(o, comp_offs_347, comp_offs_7); break;
    case 8: comp_place_parts123(o, comp_offs_89a, comp_offs_8); break;
    case 9: comp_place_parts123(o, comp_offs_89a, comp_offs_9); break;
    case 10: comp_place_parts123(o, comp_offs_89a, comp_offs_a); break;
    case 14: comp_place_e(o); break;
    case 15: comp_place_parts12(o, comp_offs_f); break;
    default: comp_flip_part0(o); break;                     /* B C D */
    }
}
static void shot_set_picture(obj *s, const u16 *table)   /* @bA:7662 player shot: one frame by direction, b4-5 of the direction = mirror bits */
{
    const u8 *u = bank_a(table[s->dir & 0x0F]) + 2;
    s->kind = u[-1] >> 4;
    s->anim_t = u[1];
    s->flags = u[-2] | (s->dir & 0x30);
    put_code(s, u[0], u[-1]);
}

/* ############################################################ bank B: helpers for the stage enemies (records enemy() and eshot(), 9 bit positions) */
#define CENTRE_H(o) F(o, 0x09)
#define CENTRE_V(o) F(o, 0x0A)
#define TOUCH(o)    F(o, 0x0D)              /* reach for contact, 0 = cannot be touched */
#define SCRIPT_T(o) F(o, 0x1D)
#define PL_CENTRE_H(p) F(p, 0x2A)
#define PL_CENTRE_V(p) F(p, 0x2B)
extern u8 script_event;                     /* result: 0 nothing, b7 end, other values = marker */
extern u16 spawn_x, spawn_y; extern u8 fade_all_black; extern u8 *fade_ptr;    /* $3FE2 */
extern obj **target_of(obj *e);
extern void move_script_store(obj *e, const u8 *u); extern const u8 *move_script_of(obj *e);       /* +06, in the fixed ROM */
extern const u8 *rom(u16 address);
extern const u8 angle_table[0x100];         /* @bB:7302 [distance h / 16][distance v / 16]: 0 = along v ... 4 = along h */
extern const u16 pull_table[0x100];         /* @bB:742B [own distance / 16][other distance / 16] */

static u16 h9(obj *e) { return (e->sub & 1) << 8 | PH(e); }
static u16 v9(obj *e) { return (e->flags & 1) << 8 | PV(e); }
static void set_v9(obj *e, u16 v) { e->flags = (e->flags & 0xFE) | (v >> 8 & 1); PV(e) = (u8)v; }
static u8 dist(u8 a, u8 b) { return a > b ? a - b : b - a; }

static bool en_in_range(obj *e, const u16 *r)   /* @bB:6F18 r: h min, h max, v min, v max, limits included; the axis along which the stage scrolls (types 0-2: v) */
{
    script_event = 0;
    u16 d = stage_type >= 3 ? h9(e) : v9(e);
    if (stage_type < 3) r += 2;
    return d >= r[0] && d <= r[1];
}
static void item_touch_player(obj *e)   /* @bB:6F43 */
{
    obj *p = &player1;
    for (int i = 0; i < 2; i++, p = &player2) {
        if (!(p->status & 0x80) || (p->type & 0x80)) continue;      /* not there or dying */
        if (dist(CENTRE_V(e), PL_CENTRE_V(p)) > TOUCH(e) || dist(CENTRE_H(e), PL_CENTRE_H(p)) > TOUCH(e) || TOUCH(e) == 0) continue;
        e->status |= 0x20;
        F(p, 0x22) = F(e, 0x17);                            /* what the player gets */
        return;                                             /* player 1 has the first choice */
    }
}
static obj *shot_group_spawn(u8 type, u8 count, obj *e)   /* @bB:6F84 count free enemy shot records in a row; NULL: no room */
{
    extern u8 spawn_type; spawn_type = type;
    u8 left = count;
    for (int i = 0; i < 12; i++) {
        if (eshot(i)->status) { left = count; continue; }
        if (--left) continue;
        for (int n = count - 1; ; n--, i--) {
            obj *s = eshot(i);
            s->status = 0xC3; s->type = type; s->f5 = 1; s->f6 = n; s->dir = e->dir; s->step = 0;
            s->sub = spawn_x >> 8; s->h = (u16)(spawn_x << 8);
            s->v = (u16)(spawn_y << 8);
            s->code = 0x1F; s->attr = 0;                    /* blank */
            s->flags = (u8)(spawn_y >> 8) | 0x86;
            if (n == 0) return s;
        }
    }
    return NULL;
}
static void fade_step(void)   /* @bB:6FE1 fade to black: 8 colours per call, 16 calls for one level */
{
    script_event = 0;
    u8 *u = fade_ptr, *end = u + 16;
    if (u == &vram[0x0C00]) fade_all_black = 1;
    do {
        u16 c = u[1] << 8 | u[0];
        if (c & 0x7C00) c -= 0x0400;                        /* blue */
        if (c & 0x03E0) c -= 0x0020;                        /* green */
        if (c & 0x001F) c -= 0x0001;                        /* red */
        u[0] = (u8)c; u[1] = c >> 8;
        if (c) fade_all_black = 0;
        u += 2;
    } while (u < end);
    if (u == &vram[0x0D00]) { u = &vram[0x0C00]; script_event = fade_all_black; }
    fade_ptr = u;
}
static void en_free(obj *e)   /* @bB:704B */
{
    u8 n = e->f5;                                           /* number of records, 0 = 256 */
    do { e->status = 0; e = PART(e, 1); } while (--n);
}
static void en_free_if_outside(obj *e)   /* @bB:703B */
{
    u16 h = F(e, -0x0D) << 8 | PH(e), v = v9(e);            /* h with all 8 upper bits, they are 0 or 1 */
    if ((h > 0xF0 && h < 0x1B0) || (v > 0xF0 && v < 0x1A0)) en_free(e);
}
static void en_follow_scroll(obj *e)   /* @bB:706B */
{
    set_v9(e, v9(e) - scroll_dx);
    u16 h = (F(e, -0x0D) << 8 | PH(e)) - scroll_dy;
    e->sub = h >> 8 & 1; PH(e) = (u8)h;
}
static void en_move(obj *e)   /* @bB:7092 17 bit sums */
{
    int32_t h = (h9(e) << 8 | F(e, -0x0B)) + e->vh, v = (v9(e) << 8 | F(e, -9)) + e->vv;
    e->h = (u16)h; e->sub = h >> 16 & 1;
    e->v = (u16)v; e->flags = (e->flags & 0xFE) | (v >> 16 & 1);
}
static void en_direction_to_target(obj *e)   /* @bB:70B9 out +$18: 0-15, 0 = up, 4 = right, 8 = down, 12 = left */
{
    static const u8 en_quadrant_base[4] = { 0, 4, 12, 8 };  /* @bB:7123 b1 = target further left, b0 = target lower */
    obj *p = *target_of(e);
    if (!(p->status & 0x40)) return;                        /* the old direction stays */
    bool left = ((e->sub << 8 | CENTRE_H(e)) - PL_CENTRE_H(p)) >> 8 & 1;
    bool below = (((e->flags & 1) << 8 | CENTRE_V(e)) - PL_CENTRE_V(p)) >> 8 & 1;
    u8 a = angle_table[(dist(CENTRE_H(e), PL_CENTRE_H(p)) & 0xF0) + (dist(CENTRE_V(e), PL_CENTRE_V(p)) >> 4)];
    if (left != below) a = 4 - a;                           /* this quadrant counts from the other axis */
    F(e, 0x18) = (en_quadrant_base[left << 1 | below] + a) & 15;
}
/* step: frames, vh, vv (words); end: 0, flags (b4 stop h, b5 stop v, rest to script_event), pointer to the next step */
static void en_move_script(obj *e)   /* @bB:7127 */
{
    script_event = 0;
    if (SCRIPT_T(e) == 0 || --SCRIPT_T(e)) return;          /* 0 = stopped */
    const u8 *u = move_script_of(e);
    if (u[0] == 0) {
        if (u[1] & 0x10) e->vh = 0;
        if (u[1] & 0x20) e->vv = 0;
        script_event |= u[1] & 0x8F;
        u = rom(word(u + 2));
    }
    SCRIPT_T(e) = u[0];
    if (u[0]) { e->vh = (s16)word(u + 1); e->vv = (s16)word(u + 3); u += 5; }
    move_script_store(e, u);
}
#define SWING(e)     ((s8)F(e, 0x12))       /* last offset */
#define SWING_MAX(e) F(e, 0x13)
static void en_shake_apply(obj *e, u8 b) { F(e, 0x12) = -b; PH(e) += F(e, 0x12); }     /* @bB:7186 the other way each time */
static void en_shake_grow(obj *e)   /* @bB:7167 */
{
    s8 b = SWING(e);
    script_event = 0;
    if ((u8)(b < 0 ? -b : b) >= SWING_MAX(e)) script_event++;       /* full swing reached: keep it */
    else b += b < 0 ? -1 : 1;
    en_shake_apply(e, b);
}
static void en_shake_shrink(obj *e)   /* @bB:718F */
{
    s8 b = SWING(e);
    script_event = 0;
    if (b == 0) { script_event++; return; }
    en_shake_apply(e, b < 0 ? b + 1 : b - 1);
}
static void en_speed_to_target(obj *e)   /* @bB:71A3 acceleration to the target: +06 for h, +12 for v */
{
    obj *p = *target_of(e);
    u8 dh = dist(PH(e), PH(p)), dv = dist(PV(e), PV(p));
    u16 a = pull_table[(dh & 0xF0) + (dv >> 4)], b = pull_table[(dv & 0xF0) + (dh >> 4)];
    W(e, 0x06) = PH(e) < PH(p) ? a : -a;
    W(e, 0x12) = PV(e) < PV(p) ? b : -b;
}
/* not reached: unused_6000 (two zero bytes at b2:6000); texts $00-$17 of the table are fillers, $2B, $2C and $35 are never requested */
