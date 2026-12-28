/* Runs analysis/pseudocode/14_sound.c on a recording of tools/mame/sndrec.lua: the recorded interrupts come in at the same points of the main loop,
 * and every write to the YM2151 and the ADPCM ports, and the RAM now and then, must be the same. usage: sound_replay sound_8000.bin recording */
#include <setjmp.h>
#include <stdio.h>
#include <string.h>
static void int_point(void);
#define INT_POINT() int_point()
#include "../analysis/pseudocode/14_sound.c"
static u8 rom[0x8000]; const u8 *snd_rom = rom;
static FILE *f; static char l[1024]; static long line, points, ints, cmds, writes, adpcm, rams, bad, late; static long at_line, at_point; static bool in_int, seen[256]; static jmp_buf done;

static void next(void) { if (!fgets(l, sizeof l, f)) longjmp(done, 1); l[strcspn(l, "\n")] = 0; line++; }
static void differ(const char *c) { if (bad++ < 10) printf("line %ld, point %ld: arcade \"%s\", C \"%s\"\n", line, points, l, c); }
static u8 hex(int i) { int v; sscanf(l + 2 + 2 * i, "%2x", &v); return v; }

/* The RAM of the original between two rounds of the main loop against the variables here. Scratch bytes are left out. */
static void ram(void)
{
    char t[80]; rams++;
#define CK(name, v, a) do { if ((u8)(v) != hex(a)) { char k[1024]; sprintf(t, "%s (%02X) = %02X, arcade %02X", name, a, (u8)(v), hex(a)); strcpy(k, l); l[0] = 0; differ(t); strcpy(l, k); } } while (0)
    CK("cmd_cur", cmd_cur, 0); CK("cmd_pending", cmd_pending, 0x0A); CK("timer_hold", timer_hold, 0x74); CK("prio0", adpcm_prio[0], 0x64); CK("prio1", adpcm_prio[1], 0x65);
    for (int i = 0; i < 8; i++) {
        CK("chan_cmd", chan_cmd[i], 2 + i); CK("con", chan_con[i], 0x50 + i); CK("transpose", chan_transpose[i], 0x59 + i);
        CK("base", seq_base[i] >> 8, 0x0B + 2 * i); CK("base", seq_base[i], 0x0C + 2 * i); CK("pos", seq_pos[i] >> 8, 0x1B + 2 * i); CK("pos", seq_pos[i], 0x1C + 2 * i);
        for (int j = 0; j < 4; j++) { CK("trk_timer", ((u8 *)&trk_timer[i])[j], 0x2B + 4 * i + j); CK("level", op_level[i][j], 0xCE + 4 * i + j); CK("curve", op_vel_curve[i][j], 0xEE + 4 * i + j); }
        for (int j = 0; j < 3; j++) CK("gate_timer", ((u8 *)&gate_timer[i])[j], 0x76 + 3 * i + j);
        CK("mark a", loop_a_mark[i] >> 8, 0x8E + 2 * i); CK("mark a", loop_a_mark[i], 0x8F + 2 * i); CK("mark b", loop_b_mark[i] >> 8, 0x9E + 2 * i); CK("mark b", loop_b_mark[i], 0x9F + 2 * i);
        CK("loop a", loop_a_n[i], 0xAE + i); CK("loop b", loop_b_n[i], 0xBE + i);
    }
}
/* interrupts recorded before the main loop passed its next point */
static void run_interrupts(void)
{
    if (in_int) return;
    for (;;) {
        long at; int v;
        if (l[0] == 'M' && (at = atol(l + 2 + 2 * 0x10E)) <= points) { late += at < points; ram(); next(); continue; }
        if (l[0] == 'F' && (at = atol(l + 2)) <= points) { late += at < points; ints++; next(); in_int = true; snd_firq_timer(); in_int = false; continue; }
        if (l[0] == 'I' && sscanf(l, "I %x %ld", &v, &at) == 2 && at <= points) { late += at < points; cmds++; seen[v] = 1; next(); snd_irq_latch(v); continue; }
        break;
    }
}
static void int_point(void)
{
    if (in_int) return;
    run_interrupts();
    if (line != at_line) at_line = line, at_point = points;
    if (points - at_point > 200000) { differ("(stuck: this event never comes)"); longjmp(done, 1); }
    points++;
}
static void expect(const char *t) { if (strcmp(l, t)) { differ(t); if (l[0] == t[0]) next(); } else next(); }
/* the latch IRQ, unlike the FIRQ, can also come between the register number and the data */
void ym_write(u8 r, u8 v) { char t[20]; int_point(); run_interrupts(); sprintf(t, "%c %02X %02X", in_int ? 'T' : 'W', r, v); writes++; expect(t); }
void adpcm_write(u8 p, u8 v)
{   /* the data of start and stop writes has no meaning */
    char t[20]; int_point(); adpcm++; if ((p < 2 || p > 5) && l[0] == 'A') v = strtol(l + 4, 0, 16); sprintf(t, "A %d %02X", p, v); expect(t); }
u8 adpcm_status(void) { int_point(); points--; if (l[0] != 'S') { differ("S"); return 3; } u8 v = strtol(l + 2, 0, 16); next(); return v; }
int main(int c, char **a)
{
    f = fopen(a[1], "rb"); if (!f || fread(rom, 1, sizeof rom, f) != sizeof rom) return 2; fclose(f);
    if (!(f = fopen(a[2], "r"))) return 2;
    if (!setjmp(done)) { next(); snd_reset(); while (bad < 1000) snd_main_loop(); }
    int k = 0; for (int i = 0; i < 256; i++) k += seen[i];
    printf("%ld interrupts of the timer, %ld commands (%d different), %ld YM2151 writes, %ld ADPCM writes, %ld RAM images: %ld differences%s\n", ints, cmds, k, writes, adpcm, rams, bad, late ? ", interrupts out of step" : "");
    return bad != 0 || late != 0;
}
