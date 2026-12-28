/* Runs analysis/pseudocode/06_sound.c on the command log of tools/mame/psg.lua and compares the chip writes. */
#include <stdio.h>
#include <string.h>
#include "../analysis/pseudocode/06_sound.c"
const u8 rom[0x10000] __attribute__((section("__DATA,__data"))) = { 1 };
static char out[4096]; static int n;
u8 snd_queue[0x40], snd_q_rd, snd_q_wr, snd_cmd, snd_cmd_pending, demo_sound_flag, dsw3, game_active;
void psg(int chip, u8 v) { n += sprintf(out + n, " %d%02X", chip, v); }
int main(int c, char **v)
{
    FILE *f = fopen(v[1], "rb"); fread((u8 *)rom + 0x6000, 1, 0xA000, f); fclose(f);
    static char l[4096]; long nmi = 0, bad = 0, writes = 0, cmds = 0; bool seen[128] = { 0 }; int kinds = 0;
    f = fopen(v[2], "r");
    while (fgets(l, sizeof l, f)) {
        l[strcspn(l, "\n")] = 0; n = 0; out[0] = 0; nmi++;
        if (l[0] == 'c') { snd_cmd = strtol(l + 1, 0, 16); snd_cmd_pending = 1; cmds++; kinds += !seen[snd_cmd & 127]; seen[snd_cmd & 127] = 1; }
        nmi_handler();
        char *w = strchr(l, ' '); if (!w) w = "";
        writes += strlen(w) / 4;
        if (strcmp(w, out) && bad++ < 5) printf("NMI %ld (%s)\n  rom%s\n  c  %s\n", nmi, l[0] == 'c' ? "command" : "-", w, out);
    }
    printf("%ld NMIs, %ld commands (%d different), %ld chip writes, %ld NMIs differ\n", nmi, cmds, kinds, writes, bad);
    return bad != 0;
}
