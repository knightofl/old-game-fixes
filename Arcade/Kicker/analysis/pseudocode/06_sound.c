#include "kicker.h"
/* Sound driver. The game (vblank interrupt) queues command bytes; the NMI (8 per frame) plays them on two SN76489A.
 * Unlike the other files this one is complete and runs: tools/sound_test.sh replays the commands recorded in MAME
 * and compares every byte written to the sound chips. */
extern const u8 rom[0x10000];                         /* program ROM at its own addresses */
extern void psg(int chip, u8 value);                  /* data latch + strobe: chip 1 or 2 */
#define W(a) ((u16)(rom[(u16)(a)] << 8 | rom[(u16)((a) + 1)]))

enum { PITCH_TABLE_PTRS = 0xAC28, SFX_STREAM_TABLE = 0xE51E, MUSIC_STREAM_TABLE = 0xE54E };

typedef struct {                                      /* $15 bytes; initial values @ADB8: ticks, prescale, tempo = 1, rest 0 */
    u8  ticks;                                        /* +00 time units left, $FF = track has ended */
    u8  prescale;                                     /* +01 NMIs left in the current unit */
    u16 ptr;                                          /* +02 stream */
    u16 pitch;                                        /* +04 table of periods: selects the key */
    u8  start_vol, vol;                               /* +06 +07 0 silent .. 15 loudest */
    u8  envelope, detune, tempo;                      /* +08 +09 +0A */
    u16 pitch2;                                       /* +0B second oscillator of an effect, 0 = same pitch */
    u8  noise;                                        /* +0D effect plays on the noise channel */
    u8  loops, looping;                               /* +11 +12 */
    u16 ret;                                          /* +13 return address, one level */
} track;

track trk_sfx, trk_music[4];                          /* voice 1; voices 2-5 */
u8 sfx_active, sfx_ready, music_active, music_ready, sfx_id, music_id;
static u8 voice, music_mode, cur;                     /* cur = current stream byte */

/* ---- game side: requests */
extern u8 snd_queue[0x40], snd_q_rd, snd_q_wr, snd_cmd, snd_cmd_pending, demo_sound_flag, dsw3;
void snd_request_if_allowed(const u8 *s)              /* @AE60, called through the stubs from @AEBD on */
{
    if (!(dsw3 & 4) && !demo_sound_flag && !game_active) return;            /* attract mode is silent unless the DIP says so */
    do { snd_queue[snd_q_wr] = *s & 0x7F; snd_q_wr = (snd_q_wr + 1) & 0x3F; } while (!(*s++ & 0x80));
}
void snd_queue_to_nmi(void)                           /* @AE97 one command per frame */
{
    if (snd_q_rd == snd_q_wr) return;
    snd_cmd_pending = 0; snd_cmd = snd_queue[snd_q_rd]; snd_q_rd = (snd_q_rd + 1) & 0x3F; snd_cmd_pending = 1;
}

/* ---- sound chips */
static void silence_sfx(void)   { psg(2, 0x9F); psg(1, 0xDF); psg(1, 0xFF); }                               /* @A866 */
static void silence_music(void) { psg(2, 0xBF); psg(2, 0xDF); psg(2, 0xFF); psg(1, 0x9F); psg(1, 0xBF); }   /* @A884 */

static void write_period(track *t, u16 p)             /* @A8B6; voices 2, 3 = chip 2 channels 1, 2; 4, 5 = chip 1 channels 0, 1 */
{
    if (voice != 1) {
        int chip = voice >= 4 ? 1 : 2, ch = voice >= 4 ? voice - 4 : voice - 1;
        psg(chip, 0x80 | ch << 5 | (p & 15)); psg(chip, p >> 4 & 0x3F);
    } else if (t->noise) {                            /* @A9B6 chip 1 channel 2 only clocks the noise generator */
        psg(1, 0xC0 | (p & 15)); psg(1, p >> 4 & 0x3F);
    } else {                                          /* @A925 an effect uses two oscillators */
        u16 q = p;
        if (t->pitch2 >> 8) { q = W(t->pitch2 + 2 * ((cur & 0x1F) - 1)); q = (q & 0xFF00) | (u8)(q + t->detune); }
        psg(2, 0x80 | (p & 15)); psg(1, 0xC0 | (q & 15));
        psg(2, p >> 4 & 0x3F);   psg(1, q >> 4 & 0x3F);
    }
}

static void set_volume(track *t, u8 v)                /* @AA25; the chip wants attenuation */
{
    u8 att = 15 - (v & 15);                           /* table @AA60 */
    if (voice == 1) {
        if (trk_sfx.noise) psg(1, 0xF0 | att); else { psg(2, 0x90 | att); psg(1, 0xD0 | att); }
    } else if (voice >= 4) psg(1, 0x90 | (voice - 4) << 5 | att);
    else psg(2, 0x90 | (voice - 1) << 5 | att);
}

/* ---- stream interpreter. Byte = length code (3 bits) + pitch (5 bits) */
static void set_note_length(track *t) { u8 n = cur >> 5; t->ticks = n ? 1 << (n - 1) : 0; }     /* @AC14; 0 counts as 256 */

static void track_tick(track *t)                      /* @AA70 */
{
    if (--t->prescale) return;
    t->prescale = t->tempo;
    if (music_mode) {                                 /* an effect reads one item per unit; music has lengths and decay */
        if (t->envelope == 2 || (t->envelope != 1 && !(t->ticks & 1))) {
            if ((s8)--t->vol < 0) t->vol = 0;
            set_volume(t, t->vol);
        }
        if (--t->ticks) return;
    }
    for (;;) {                                        /* track_fetch @AA9E: commands take no time */
        cur = rom[t->ptr];
        if (!(cur & 0x1F)) { set_note_length(t); set_volume(t, 0); t->ptr++; return; }         /* rest */
        if ((cur & 0x1F) != 0x1F) {
            if (cur == 0x10) {                        /* @AAC0 noise on (value for the chip) or off (0) */
                u8 v = rom[++t->ptr]; t->noise = v ? 0x10 : 0;
                if (v) { psg(1, v); psg(1, 0xDF); } else psg(1, 0xFF);
                t->ptr++; continue;
            }
            if (cur < 0x1F) { t->start_vol = cur; t->ptr++; continue; }
            if (music_mode) set_note_length(t);       /* @ABD9 note */
            u16 p = W(t->pitch + 2 * ((cur & 0x1F) - 1));
            if (music_mode) p = (p & 0xFF00) | (u8)(p + t->detune);         /* no carry into the high byte */
            write_period(t, p);
            t->vol = t->start_vol; set_volume(t, t->vol);
            t->ptr++; return;
        }
        u8 arg = rom[++t->ptr];
        switch (cur >> 5) {                           /* snd_cmd_table @AB04 */
        case 0: t->pitch = W(PITCH_TABLE_PTRS + 2 * arg); break;            /* $1F key: every step is two semitones */
        case 1: t->tempo = t->prescale = arg;                               /* $3F NMIs per unit */
                if (t->noise) psg(2, 0x9F); else psg(1, 0xFF); break;
        case 2: t->start_vol = t->vol = arg; break;                         /* $5F */
        case 3: t->envelope = arg; break;                                   /* $7F 1 hold, 2 fast, other slow decay */
        case 4: t->detune = arg; break;                                     /* $9F */
        case 5:                                                             /* $BF @AB67 */
            if (arg == 0x20) { t->ret = t->ptr + 3; t->ptr = W(t->ptr + 1); }
            else if (arg == 0x30) t->ptr = t->ret;
            else if (arg == 0 && !t->loops && !t->looping) t->ptr = W(t->ptr + 1);              /* for ever */
            else if (!t->loops && t->looping) { t->looping = 0; t->ptr += 3; }
            else { if (!t->loops) t->loops = t->looping = arg; t->loops--; t->ptr = W(t->ptr + 1); }
            continue;                                 /* the pointer is already right */
        case 6: t->pitch2 = arg ? W(PITCH_TABLE_PTRS + 2 * arg) : 0; break;                     /* $DF */
        case 7: set_volume(t, 0); t->ticks = 0xFF; return;                  /* $FF end */
        }
        t->ptr++;
    }
}

static bool track_has_ended(track *t)                     /* @A85B; true only on the tick after the end was reached */
{
    if (t->ticks == 0xFF) return true;
    track_tick(t); return false;
}

/* ---- commands @A6E1 */
static void sound_poll_command(void)
{
    if (!snd_cmd_pending) return;
    snd_cmd_pending = 0;
    u8 c = snd_cmd;
    if (c == 0) { sfx_active = sfx_ready = music_active = music_ready = 0; silence_sfx(); silence_music(); }
    else if (c & 0x80) { }
    else if (c & 0x40) {                              /* @A739 music */
        /* The routine also compares with $51, but A then holds the number of the music being played (or 0) and not the
         * new command, so nothing is ever rejected. Harmless: the game only sends valid numbers. [BUG] */
        if (music_active && music_id == 9) return;    /* the start jingle is not interrupted */
        music_id = c - 0x40; music_active = 2; music_ready = 0;
    } else if (c & 0x20) { for (int i = 0; i < 4; i++) trk_music[i].tempo = c - 0x20; }        /* @A721 */
    else if (c < 0x18) {
        if (sfx_active && (sfx_id == 0x0C || sfx_id == 0x15)) return;
        sfx_id = c; sfx_active = 1; sfx_ready = 0;
    }
}

static const track trk_init = { .ticks = 1, .prescale = 1, .tempo = 1 };

void nmi_handler(void)                                /* @A75C */
{
    sound_poll_command();
    if (!sfx_ready) {                                 /* a new effect starts on the next NMI */
        if (sfx_active) { trk_sfx = trk_init; trk_sfx.ptr = W(SFX_STREAM_TABLE + 2 * sfx_id); } else silence_sfx();
        sfx_ready = 1;
    } else if (sfx_active) {
        music_mode = 0; voice = 1;
        if (track_has_ended(&trk_sfx)) sfx_active = sfx_ready = 0;
    }
    if (!music_ready) {
        if (music_active) for (int i = 0; i < 4; i++) { trk_music[i] = trk_init; trk_music[i].ptr = W(MUSIC_STREAM_TABLE + 8 * music_id + 2 * i); }
        else silence_music();
        music_ready = 1;
    } else if (music_active) {
        bool end = false;
        music_mode = 2;
        for (int i = 0; i < 4; i++) { voice = 2 + i; end = track_has_ended(&trk_music[i]); }
        if (end) music_active = music_ready = 0;      /* only the fourth track counts */
    }
}
