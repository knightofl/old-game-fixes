#include "kicker.h"
/* Power-on test and the service pages. */
extern u8 *mem(u16 address);                          /* RAM as the CPU sees it */
extern u8 rom_byte(uint32_t a);
extern void watchdog(void), silence_all(void), clear_screen(void), delay_65536(void), print_bad(u16 vram), print_message(u8 n);
extern void print_text(const char *name), read_inputs(void), put(u16 vram, u8 tile, u8 colour), set_control(u8);
extern u8 test_page, test_page_timer, in_system, in_system_old, in_p1, in_p2, dsw1_now, dsw2_now, dsw3_now, step_timer, pulses_left, pause;
extern bool ram3000_bad, ram2800_bad, ram3800_bad, rom1_bad, rom2_bad, rom3_bad;
extern _Noreturn void reset(void), game_start(void), ram_fail_restart(void);

static bool ram_ok(u16 from, u16 to)                  /* @B7E1 */
{
    for (int p = 0x00; p <= 0xFF; p += 0x55)          /* 00, 55, AA, FF; every byte is read back at once */
        for (u16 a = from; a < to; a++) { watchdog(); *mem(a) = p; if (*mem(a) != p) return false; }
    u8 v = 0;
    for (u16 a = from; a < to; a++, v++) { *mem(a) = v; if (*mem(a) != v) return false; }
    return true;                                      /* read back immediately, so crossed address lines are not noticed */
}

void reset(void)                                      /* @B853; also the target of SWI, SWI2, SWI3 and FIRQ */
{
    silence_all();
    delay_65536();
    if (!ram_ok(0x33A0, 0x3400)) ram_fail_restart();  /* @B8D1 inline, without a stack: "RAM CHECK / RAM1 BAD", then reset again */
    ram3000_bad = !ram_ok(0x3000, 0x33A0);            /* the message calls this RAM F10 */
    ram2800_bad = !ram_ok(0x2800, 0x2C00);            /* F11 */
    ram3800_bad = !ram_ok(0x3800, 0x4000);            /* H12 */
    clear_screen(); print_message(8);                 /* the text says OK; bad ones are overwritten with BAD */
    if (ram3000_bad) print_bad(0x3DCB);
    if (ram2800_bad) print_bad(0x3DCD);
    if (ram3800_bad) print_bad(0x3DCF);
    delay_65536();                                    /* a RAM error is only shown, the program goes on */

    static const struct { uint32_t from, to; } part[3] = { { 0x6000, 0x8000 }, { 0x8000, 0xC000 }, { 0xC000, 0x10000 } };
    static const u16 expected[3] = { 0x9047, 0x1D2E, 0x7BB9 };              /* rom_checksum_tbl @FC63 */
    bool bad = false;
    clear_screen(); print_message(9);
    for (int i = 0; i < 3; i++) {
        u16 sum = 0;
        for (uint32_t a = part[i].to; a > part[i].from; ) { watchdog(); sum += rom_byte(--a); }          /* @BA01 */
        if (sum != expected[i]) { print_bad(0x3DCB + 2 * i); bad = true; }
    }
    delay_65536();
    if (bad) reset();                                 /* a wrong ROM never gets past this point */
    main_state = dsw3_now & 4 ? 3 : 0;                /* @BA1D service switch: test mode */
    game_start();
}

/* ---- service pages, one step per interrupt. sub_step is shared by all pages; start 1 jumps to the last step. */
static void next_page(void) { test_page++; sub_step = 0; }
static bool skip(u8 last)                             /* @B729 */
{
    if ((in_system_old ^ 8) & in_system & 8) { sub_step = last; return true; }
    return false;
}

void test_mode_frame(void)                            /* @B453, main_state 3 */
{
    read_inputs();
    if (skip(test_page == 2 || test_page == 3 ? 3 : 2)) return;             /* @B465: the last step runs in the next frame */
    switch (test_page) {
    case 0:                                           /* @B460 colour check */
        if (sub_step == 0) {
            clear_screen(); print_text("COLOR CHECK / VRAM COLOR / OBJ COLOR");
            /* 24 sprites (code $33, table @F909) and six 4 x 4 blocks of tile $FF (table @F8F7) */
            test_page_timer = 0; sub_step++;
        } else if (sub_step == 2) { /* clear the sprite list */ next_page(); }
        break;                                        /* step 1 waits for start 1 */
    case 1:                                           /* @B510 inputs */
        if (sub_step == 0) { clear_screen(); print_text("switch names"); sub_step++; }
        else if (sub_step == 1) {                     /* 0 / 1 beside every name, 2 rows apart */
            for (int i = 0; i < 6; i++) { put(0x3E25 + 2 * i, in_p1 >> i & 1, 0); put(0x3C85 + 2 * i, in_p2 >> i & 1, 0); }
            for (int i = 0; i < 5; i++) put(0x3D74 + 2 * i, in_system >> i & 1, 0);
        } else next_page();
        break;
    case 2: case 3: {                                 /* @B561 @B569 coin counters */
        u8 bit = test_page == 2 ? 0x08 : 0x10;
        if (sub_step == 0) { clear_screen(); print_text("COIN COUNTER n"); pulses_left = 8; step_timer = 0; sub_step++; }
        else if (sub_step == 1) {                     /* @B58E 8 pulses, $20 frames on and $20 off */
            if (step_timer == 0) ctrl_shadow |= bit; else if (step_timer == 0x20) ctrl_shadow &= ~bit;
            /* the routine stores the value at $2A00 instead of the latch at $0000 (direct page is $2A) [BUG]; it works all
             * the same because the interrupt exit copies ctrl_shadow to the latch */
            if ((++step_timer & 0x3F) == 0) { step_timer = 0; if (--pulses_left == 0) { pause = 0x40; sub_step++; } }
        } else if (sub_step == 2) { if (--pause == 0) sub_step++; }
        else next_page();
        break; }
    case 4:                                           /* @B60A DIP switches, read again every frame */
        if (sub_step == 0) { clear_screen(); print_text("dip switch labels"); sub_step++; }
        else if (sub_step == 1) {
            extern void show_coinage(u8), show_difficulty(u8), show_lives(u8), show_cabinet(bool), show_demo_sound(bool), show_bonus(u8);
            show_coinage(dsw1_now);                   /* @B630 low nibble 15 = free play, high nibble 15 = coin 2 invalid */
            show_difficulty(dsw2_now >> 5 & 3); show_lives(dsw2_now & 3); show_cabinet(dsw2_now & 4);        /* @B688 */
            show_demo_sound(dsw2_now & 0x80); show_bonus(dsw2_now >> 3 & 3);
        } else next_page();
        break;
    case 5: {                                         /* @B755 plays all 37 request stubs from $AEC3 on, 6 bytes apart */
        extern u16 sound_test_ptr; extern void call(u16); enum { FIRST = 0xAEC3, LAST = 0xAF9B };
        if (sub_step == 0) { clear_screen(); print_text("SOUND CHECK"); sound_test_ptr = FIRST; test_page_timer = 0x10; sub_step++; }
        else if (sub_step == 1) {
            if (--test_page_timer) break;
            sound(0); call(sound_test_ptr); sound_test_ptr += 6;
            if (sound_test_ptr > LAST) sub_step++;    /* the last sound is cut off by the next step */
            test_page_timer = 0x60;
        } else { sound(0); test_page = sub_step = 0; }                      /* @B7A2 back to the first page */
        break; }
    }
}
