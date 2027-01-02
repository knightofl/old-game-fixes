#include <stdio.h>
#include <stdlib.h>
#include <string.h>
/* The whole sound CPU: driver, music player, drums, effects.  Sound ROM $8000-$FFFF (driver.asm, music_drums.asm, music_player.asm, fx_*.asm, command_tables.asm)
 * All addresses here are addresses of the SOUND ROM. One YM2151: channels 0-2 play effects, channels 3-7 the music.
 * Tick = one pass of the main loop = one overflow of timer B = 2.0025 ms. Attenuation: 1 = 0.75 dB.  Bugs: analysis/bugs/sound.md */
#include "contra.h"

/* ---- hardware */
extern void log_write(u8, u8); extern volatile u8 IO_SOUNDLATCH, IO_YM_ADDR, IO_YM_DATA, IO_IRQ_ACK;       /* $0000, $2000, $2001, $4000 */
extern void irq_mask(bool masked);

/* ---- RAM */
typedef void handler(void);                             /* called once per tick; Y = its slot */
struct slot { u8 command; handler *tick; };             /* 3 bytes in RAM. command = priority, 0 = free */
extern struct slot slot[9];                             /* $6000: 0-2 effects, 3-7 music, 8 = dummy that is never used */
static struct slot *Y;                                  /* slot being processed; a handler writes Y->tick to change its state */
extern u8 cur_channel;                                  /* number of that slot = YM2151 channel */
extern u8 cmd_number, cmd_pending;                      /* written by the interrupt */
extern u8 stereo_mode;                                  /* 0 after reset; command $70 / $71 */
extern u8 fade_active, fade_steps, fade_atten, fade_timer;
extern u8 queued_tune, tune_number;
extern u8 extra_tracks;                                 /* 2 = tune $49, 1 = tune $4D: tracks on channels 0-2 too */
extern u8 music_atten, fx_atten;                        /* 7, 8: added to the level of all music / effect carriers */
extern u8 lfo_reset;                                    /* only set by the music command $0C, which no tune uses */
struct track {                                          /* $10 bytes; $6039 */
    u8 units_left;                                      /* +0 of the event; $FF = track has ended */
    u8 ticks_left;                                      /* +1 of the unit */
    const u8 *next;                                     /* +2 next byte of the track */
    u8 octave;                                          /* +4 */
    u8 off_at;                                          /* +5 units left when the note is released, 0 = not before the next event */
    u8 gate;                                            /* +6 silent part of a note, n/256 */
    u8 conn2;                                           /* +7 connection of the voice * 2 */
    u8 drum_mode;                                       /* +8 */
    void (*drum)(struct track *);                       /* +9 tick routine of the drum */
    u8 tempo;                                           /* +B ticks per unit */
    const u8 *back;                                     /* +C return address of a call */
    u8 volume;                                          /* +E */
    u8 repeats;                                         /* +F times the current section was played */
};
extern struct track trk_ch3[8];                         /* in the order channel 3, 4, 5, 6, 7, 0, 1, 2 */

/* ---- ROM */
typedef const u8 patch[27];                             /* voice / parameter block: $20 (b7 right, b6 left, feedback, connection), $30 KF, $38 LFO sensitivity, then
                                                           4 * 6 bytes (M1, C1, M2, C2) for $40 $60 $80 $A0 $C0 $E0. In effects and drums b7 of the level ($60) marks a carrier */
static handler *fx_table[0x3C];                   /* @F2D7 start routines of $00-$3B */
static handler *fx_table_part2[9];                /* @F38B second voices of $1C-$24 */
static u8 fx_mono_map[0x3C];                      /* @F34F $07-$09 -> $09, $0A-$0C -> $0C, $1C-$2D: each three -> the last one, others unchanged */
static u8 semitone_keycodes[96];                  /* @8537 0 = C#0 */
static const u8 note_keycodes[16] = { 0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14, 16, 17, 18, 19 };     /* @F403 last entry should be 20; the chip plays the same tone */
static u8 alg_carriers[8][2];                     /* @C720 per connection: first level register of the carriers, how many (+8 each): 0-3 C2; 4 C1 C2; 5, 6 M2 C1 C2; 7 all */
static s8 rnd_semitones[128];                     /* @F493 random looking steps of -7 ... +8, sum 0 */
static const u8 *music_tune_table[14][5];         /* @9667 first event of channels 3-7 */
static const u8 *music_extra_table[2][3];static u8 release_regs_music[21];static s8 fx_note_steps[16];         /* @96F3 channels 0-2 of tunes $49 and $4D */
extern const u8 *rom_ptr(u16 address);
extern u16 rom_word(const u8 *p);
#define HI(w) ((u8)((w) >> 8))
#define LO(w) ((u8)(w))

/* ============================================================ YM2151 */
static void ym_write(u8 reg, u8 value)   /* @8000 */
{
    
    IO_YM_ADDR = reg;
    
    log_write(reg, value);
}

static void ym_timer_restart(void)   /* @801B */
{
    ym_write(0x14, 0x39);                               /* clear the flags, timer B stopped */
    ym_write(0x12, 0xF9);                               /* 7 * 1024 clocks */
    ym_write(0x14, 0x3B);                               /* run */
}

static void ym_key_on(void)   /* @84E3 */
{
    if (lfo_reset) { ym_write(0x01, 0x02); ym_write(0x01, 0x00); }
    ym_write(0x08, cur_channel | 0x78);
}

static void ym_key_off(void)   /* @84FC */
{
    if (cur_channel != 8) ym_write(0x08, cur_channel & 7);
}

/* pitch in 1/64 semitones, 0 = C#0 */
static void ym_set_pitch(u16 pitch)   /* @850C */
{
    u8 semitone = HI(pitch << 2);
    ym_write(0x30 + cur_channel, LO(pitch << 2));       /* key fraction in b7-2 */
    ym_write(0x28 | cur_channel, semitone_keycodes[semitone % 96]);     /* @8528 */
}

/* the same for whole semitones; negative values wrap: $FF = 63 */
static void ym_set_semitone(u8 semitone)   /* @F3C3 */
{
    ym_write(0x28 | cur_channel, semitone_keycodes[semitone % 96]);
    ym_write(0x30 | cur_channel, 0);
}

/* packed note: b6-4 octave, b3-0 semitone (0 = C#). 12-15 are tones of the next octave, therefore x0 - 1 is 4 semitones HIGHER than x0: a "falling" packed note saws */
static void ym_set_note(u8 note)   /* @F39D */
{
    ym_write(0x28 | cur_channel, (note & 0x70) + note_keycodes[note & 0x0F]);
    ym_write(0x30 | cur_channel, 0);
}

/* level of the carriers of an effect. connection has to be that of the patch */
static void ym_set_level(u8 atten, u8 connection)   /* @F3E5 */
{
    u8 reg = alg_carriers[connection][0] + cur_channel, n = alg_carriers[connection][1];
    do { ym_write(reg, atten + fx_atten); reg += 8; } while (--n);
}

/* the same 2 steps louder: for effects heard on one side only */
static void fx_set_level_side(u8 atten, u8 connection)   /* @E0DE */
{
    ym_set_level(atten - 2, connection);
}

static void ym_fast_release(const u8 *regs)   /* @8390 */
{
    for (; *regs; regs++) ym_write(*regs, 0x1F);        /* release rate 15 */
}

static void ym_write_list(const u8 *p)   /* @839D */
{
    for (; p[0] | p[1]; p += 2) ym_write(p[0], p[1]);
}

/* registers $20, $30, $38 and 4 operators. kind: how the level bytes are treated */
enum { VOICE, DRUM, EFFECT };
static void load_patch(const u8 *p, int kind)
{
    static const u8 op[4] = { 0x40, 0x50, 0x48, 0x58 };     /* M1, C1, M2, C2 */
    ym_key_off();
    ym_write(0x20 + cur_channel, kind == VOICE && !stereo_mode ? p[0] | 0xC0 : p[0]);       /* only music voices are panned to the centre in mono */
    ym_write(0x30 + cur_channel, p[1]);
    ym_write(0x38 + cur_channel, p[2]);
    p += 3;
    for (int i = 0; i < 4; i++) for (int k = 0; k < 6; k++, p++) {
        u8 v = *p;
        if (k == 1 && kind != VOICE && (v & 0x80)) {        /* level of a carrier */
            v &= 0x7F;
            if (kind == EFFECT) v += fx_atten;              /* @84DA no limit at $7F */
            else { v += music_atten + fade_atten; if (v > 0x7F) v = 0x7F; }                 /* @8462 */
        }
        ym_write(op[i] + cur_channel + k * 0x20, v);
    }
}
static void ym_load_voice(const u8 *p)  { load_patch(p, VOICE); }    /* @83A8 */
static void ym_load_drum(const u8 *p)   { load_patch(p, DRUM); }     /* @83FC */
static void ym_load_effect(const u8 *p) { load_patch(p, EFFECT); }   /* @8474 */

/* ============================================================ main loop */
static void chan_idle(void) { }   /* @80F7 */

static void chan_stop(void)   /* @80ED */
{
    ym_key_off();
    Y->command = 0;                                     /* free */
    Y->tick = chan_idle;
}

/* end of an effect: the voice stops in the next tick. Copies: fx_end_center, fx_end_left, fx_end_right */
static void fx_end(void)   /* @CB2D */
{
    Y->tick = chan_stop;
}

static void sound_silence(void)   /* @82B5 */
{
    for (u8 ch = 0; ch < 8; ch++) for (u8 op = 0; op < 4; op++) ym_write(0x60 + ch + op * 8, 0x7F);
    for (int i = 0; i < 9; i++) { slot[i].command = 0; slot[i].tick = chan_stop; }
    /* a running fade and a tune that waits for its end are NOT cancelled: $43, then $00 = silence, and the tune starts all the same */
}

static void sound_irq(void)   /* @8597 */
{
    IO_IRQ_ACK = 0;
    u8 c = IO_SOUNDLATCH;
    if (!stereo_mode && c <= 0x3B) c = fx_mono_map[c];
    cmd_number = c; cmd_pending = 1;                    /* one command is kept, a second one in the same tick replaces it (the main CPU sends one per frame) */
}

static void fade_step(void), command_dispatch(void), music_start(u8 command), music_stop(void);

static void sound_reset(void)   /* @802A */
{
    /* clear RAM, S = $6800, DP = $60, interrupts on */
    sound_silence();
    music_atten = 7; fx_atten = 8;
    ym_timer_restart();
    for (u8 ch = 0; ch < 8; ch++) ym_write(0x08, ch);
    for (;;) { extern void next_tick(void); next_tick();
        irq_mask(true); IO_IRQ_ACK = 0; irq_mask(false);
                          /* @8067 timer B */
        ym_timer_restart();
        if (cmd_pending) { cmd_pending = 0; command_dispatch(); }
        if (fade_active) fade_step();
        for (cur_channel = 0; cur_channel < 9; cur_channel++) { Y = &slot[cur_channel]; Y->tick(); }     /* @80DE */
    }
}

/* fade of the music: + 2 steps (1.5 dB) every 60 ticks; 18 steps (2.2 s), or 12 when a tune waits. The player adds fade_atten to every level it writes and while
 * fade_active is set rewrites the level of the sounding notes in every tick; a drum gets it when it is struck */
static void fade_step(void)   /* inside sound_reset, @8080 */
{
    if (--fade_timer) return;                           /* 0 after reset: the very first fade begins 256 ticks late instead of 60 */
    fade_timer = 60;
    if (fade_atten + 2 <= 0x7F) fade_atten += 2;
    fade_steps++;
    if ((queued_tune ? 12 : 18) > fade_steps) return;   /* @80A2 */
    fade_active = 0; fade_steps = 0;
    if (queued_tune) {                                  /* @80C3 */
        fade_atten = 0;
        cmd_number = queued_tune;                       /* a command that arrived in this tick is lost, and the tune command runs twice */
        queued_tune = 0;
        music_start(cmd_number);
    } else if (extra_tracks) sound_silence();           /* @80B9 */
    else music_stop();                                  /* @80BE; fade_atten stays until the next tune command */
}

/* ============================================================ commands */
static bool command_is_double(void) { return cmd_number >= 0x1C && cmd_number < 0x25; }   /* @8216 */
static bool command_group_2f(u8 n) { return n >= 0x2F && n < 0x35; }   /* @8251 */
static bool command_group_14(u8 n) { return n >= 0x14 && n < 0x16; }   /* @8260 */

/* slot 0-2 in which a member of the group plays, if cmd_number is a member too; else -1 */
static int command_find_group(bool (*member)(u8))   /* @8234 */
{
    if (!member(cmd_number)) return -1;
    for (int i = 0; i < 3; i++) if (member(slot[i].command)) return i;
    return -1;
}

static void effect_start(u8 s, bool part2)   /* @81D0 */
{
    static const u8 release_regs_slot[3][5] = { { 0xE0, 0xE8, 0xF0, 0xF8, 0 }, { 0xE1, 0xE9, 0xF1, 0xF9, 0 }, { 0xE2, 0xEA, 0xF2, 0xFA, 0 } };  /* @826F */
    if (cmd_number < slot[s].command) return;           /* the number is the priority; equal numbers restart */
    slot[s].command = cmd_number;
    slot[s].tick = command_is_double() && part2 ? fx_table_part2[cmd_number - 0x1C] : fx_table[cmd_number];
    ym_fast_release(release_regs_slot[s]);
}

/* slot with the lowest number and the next one. The order of the comparisons decides between equal numbers: with three free slots 0 is the lowest, 1 the next */
static void command_pick_slots(u8 *lowest, u8 *next)   /* @8181 */
{
    u8 c0 = slot[0].command, c1 = slot[1].command, c2 = slot[2].command;
    if (c2 >= c1) {
        if (c1 >= c0)      *lowest = 0, *next = 1;
        else if (c2 >= c0) *lowest = 1, *next = 0;
        else               *lowest = 1, *next = 2;
    } else {
        if (c2 >= c0)      *lowest = 0, *next = 2;
        else if (c1 >= c0) *lowest = 2, *next = 0;
        else               *lowest = 2, *next = 1;
    }
}

static void command_music(void);

static void command_dispatch(void)   /* @80F8 */
{
    u8 c = cmd_number, s, second;
    if (c == 0x00) { sound_silence(); return; }
    if (c == 0x70) { stereo_mode = 1; return; }
    if (c == 0x71) { stereo_mode = 0; return; }
    if (c == 0x80) { fade_active = 1; return; }         /* @810F repeated requests change nothing while the fade runs */
    if (c & 0x40) { command_music(); return; }          /* @8115 */
    if (c > 0x3B) return;

    for (s = 0; s < 3 && slot[s].command != c; s++) ;
    if (s < 3) {                                        /* it plays already: restart it in its slot */
        if (command_is_double()) {                      /* @814C where is the other voice? */
            for (second = s + 1; second < 3 && slot[second].command != c; second++) ;
            if (second == 3) {                          /* not there: lowest slot (perhaps s itself, then only the first voice is heard) */
                u8 c0 = slot[0].command, c1 = slot[1].command, c2 = slot[2].command;
                second = c0 <= c1 && c0 <= c2 ? 0 : c1 < c2 ? 1 : 2;
            }
            effect_start(second, true);                 /* @817C */
        }
    } else {
        int g = command_find_group(command_group_2f);   /* @8137 only one of $2F-$34 at a time; the higher number wins */
        if (g < 0) g = command_find_group(command_group_14);
        if (g >= 0) s = g;
        else {
            command_pick_slots(&s, &second);
            if (command_is_double()) effect_start(second, true);        /* @81C7 */
        }
    }
    effect_start(s, false);                             /* @81CC */
}

static void music_start_after_fade(u8 c)   /* @831A */
{
    queued_tune = c; fade_active = 1;
}

static void command_music(void)   /* @82ED */
{
    u8 c = cmd_number;
    if (c > 0x4D) return;
    extra_tracks = 0;                                   /* the tracks of a playing $49 / $4D on channels 0-2 go on, see the bug list */
    queued_tune = 0; fade_atten = 0; fade_active = 0;   /* @82FA fade_steps is forgotten */
    if (c == 0x49) extra_tracks = 2;
    else if (c == 0x4D) extra_tracks = 1;
    else if (c == 0x43 || c == 0x48) { music_start_after_fade(c); return; }
    music_start(c);
}

/* ============================================================ music player */
static struct track *const track_of_channel[8] = { &trk_ch3[5], &trk_ch3[6], &trk_ch3[7], &trk_ch3[0], &trk_ch3[1], &trk_ch3[2], &trk_ch3[3], &trk_ch3[4] };
static u8 music_track_tick(struct track *t);

/* one tick of the track of cur_channel. The ROM has a small routine per channel that loads the address of the record: music_ch0_tick ... music_ch7_tick, @85EC-@861C */
static void music_run_track(void)   /* @85EF */
{
    if (music_track_tick(track_of_channel[cur_channel]) == 0xFF) Y->tick = chan_stop;
}

static void music_init_tracks(void)   /* @C7E1 */
{
    for (int i = 0; i < (extra_tracks ? 8 : 5); i++) {
        struct track *t = &trk_ch3[i];
        t->units_left = 1; t->ticks_left = 1;           /* first event in the next tick */
        t->drum_mode = 0; t->repeats = 0;
        t->next = i < 5 ? music_tune_table[tune_number][i] : music_extra_table[extra_tracks == 1][i - 5];
    }
}

/* first tick of the channels. Channel 3 sets up all records; channels 0-2 run before it, 4-7 after it, all begin to play in the next tick (@85C2 ...) */
static void music_ch3_first(void)   /* @85B9 */
{
    music_init_tracks();
    Y->tick = music_run_track;
}
static void music_other_first(void) { Y->tick = music_run_track; }

static void music_release_old(void)   /* @838D */
{
             /* $E3-$E7, $EB-$EF, $F3-$F7, $FB-$FF, 0 */
    ym_fast_release(release_regs_music);
}

static void music_start(u8 command)   /* @8323 */
{
    tune_number = command & 0x3F;
    if (extra_tracks) for (int i = 0; i < 3; i++) slot[i].tick = music_other_first;     /* the effects there are cut off; their numbers stay, so lower effects are refused */
    slot[3].command = tune_number;
    slot[3].tick = music_ch3_first;
    for (int i = 4; i < 8; i++) slot[i].tick = music_other_first;
    music_release_old();
}

static void music_stop(void)   /* @8362 */
{
    slot[3].command = 0;
    for (int i = 3; i < 8; i++) slot[i].tick = chan_stop;
    music_release_old();                                /* the branch for extra_tracks (@8388) never runs */
}

/* level of the carriers of the voice of t */
static void music_write_volume(struct track *t)         /* loops @C5C6 and @C6FB */
{
    u8 reg = alg_carriers[t->conn2 / 2][0] + cur_channel, n = alg_carriers[t->conn2 / 2][1];
    do {
        u8 v = t->volume + fade_atten + music_atten;
        ym_write(reg, v > 0x7F ? 0x7F : v);
        reg += 8;
    } while (--n);
}

static u8 music_next_event(struct track *t);

/* result $FF: the track has ended */
static u8 music_track_tick(struct track *t)   /* @C594 */
{
    if (t->units_left == 0xFF) return 0xFF;
    if (--t->ticks_left == 0) {                         /* next unit */
        t->ticks_left = t->tempo;
        if (--t->units_left == 0) return music_next_event(t);
        if (!t->drum_mode) {
            if (t->units_left == t->off_at) ym_key_off();       /* @C5AA */
            return 0;
        }
    }
    if (t->drum_mode) t->drum(t);                       /* @C5E3 */
    else if (fade_active) music_write_volume(t);        /* @C5B4 */
    return 0;
}

/* events. High nibble: length index, low nibble: note 1-15 (C, C#, ... B, C, C#, D), in drum mode the drum, 0 = rest. $01-$07 octave 0-6, $08-$0F commands */
static u8 music_next_event(struct track *t)   /* @C5E8 */
{
    static const u8 music_lengths[16] = { 0x39, 0xFF, 3, 6, 12, 24, 48, 0xFF, 9, 18, 36, 72, 2, 4, 8, 16 };     /* read from @C695; 0, 1 and 7 are not used */
    static const u8 music_note_keycodes[15] = { 0xFE, 0, 1, 2, 4, 5, 6, 8, 9, 10, 12, 13, 14, 16, 17 };         /* @C667 */
    extern void (*const music_drum_table[15])(struct track *);
    for (;;) {
        u8 e = *t->next, a, b;
        if ((e & 0x0F) == 0) {                          /* @C676 rest */
            extern void nothing(struct track *);
            t->units_left = music_lengths[e >> 4];
            ym_key_off();
            t->drum = nothing;
            t->next++;
            return 0;
        }
        if (e & 0xF0) {
            t->units_left = music_lengths[e >> 4];
            if (t->drum_mode) music_drum_table[(e & 0x0F) - 1](t);      /* @C642 */
            else {
                ym_write(0x28 + cur_channel, t->octave * 16 + music_note_keycodes[(e & 0x0F) - 1]);     /* the fraction comes from the voice */
                t->off_at = (t->gate * t->units_left + 0x80) >> 8;                                      /* @C61F */
                ym_key_on();
            }
            t->next++;
            return 0;
        }
        a = t->next[1]; b = t->next[2];
        switch (e) {
        default: t->octave = e - 1; t->next++; break;                               /* @C6D5 $01-$07 */
        case 0x08: t->drum_mode = a; t->next += 2; break;                           /* @C6CE */
        case 0x09: t->ticks_left = t->tempo = a; t->next += 2; break;               /* @C6DD */
        case 0x0A: t->volume = stereo_mode ? a : b; music_write_volume(t); t->next += 3; break;     /* @C6E6 after $0E only: a voice brings its own levels */
        case 0x0B: t->gate = a; t->next += 2; break;                                /* @C730 */
        case 0x0C:                                                                  /* @C793 LFO, in no tune */
            ym_write(0x18, a); ym_write(0x19, b); ym_write(0x19, t->next[3]);
            lfo_reset = t->next[4] & 0x80;
            ym_write(0x1B, t->next[4] & 3);
            t->next += 5; break;
        case 0x0D:                                                                  /* @C747 */
            if (a == 0) {                               /* section: play b times, 0 = for ever. One counter per track: no nesting */
                if (b && ++t->repeats == b) { t->repeats = 0; t->next += 5; }
                else t->next = rom_ptr(rom_word(t->next + 3));
            }
            else if (a == 1) { t->back = t->next + 4; t->next = rom_ptr(rom_word(t->next + 2)); }   /* call; 1-3 are in no tune */
            else if (a == 3) t->next += 3;
            else t->next = t->back;
            break;
        case 0x0E: {                                                                /* @C7C9 */
            const u8 *voice = rom_ptr(rom_word(t->next + 1));
            t->conn2 = (voice[0] & 7) * 2;
            ym_load_voice(voice);
            t->next += 3; break; }
        case 0x0F: t->units_left = 0xFF; return 0xFF;                               /* @C7DC */
        }
    }
}

/* ============================================================ drums: a struck note whose pitch falls. The tunes use 5, 6, 9, 10, 11, 13 and 14 */
static void drum_idle(struct track *t) { }   /* @86F7 */

/* Every drum has its own copy of the code and its own variables; here one program per kind.
 * Falling: 'steps' times one step of 'step'/64 semitones every 'ticks' ticks, then key off. (The start routine falls into the tick routine.) */
struct falling_drum { u16 pitch; s16 step; u8 ticks, steps; };
static const struct falling_drum falling[] = {
    { 0x0750, -16, 4, 128 },    /* drum 1  @86B3   not used by any tune */
    { 0x0C80, -32, 8,  64 },    /* drum 3  @8653   not used */
    { 0x0980,  -4, 1, 192 },    /* drum 5  @8BF8   right in stereo (other patch, 3 steps louder), centre in mono */
    { 0x0900,  -4, 1, 192 },    /* drum 6  @8B7D */
    { 0x0B00, -16, 2, 128 },    /* drum 9  @8914 */
    { 0x0A00,  -4, 1, 192 },    /* drum 14 @8AB3   left in stereo */
    { 0x0C80, -20, 8,  64 },    /* drum 15 @8B1D   not used */
    { 0x0C80, -32, 8,  64 },    /* no number @8755 no reference */
};
static void falling_drum_start(struct track *t, const u8 *params, const struct falling_drum *d, struct falling_drum *v, void (*tick)(struct track *))
{
    ym_load_drum(params);
    *v = *d;
    ym_set_pitch(v->pitch);
    t->drum = tick;
    ym_key_on();
    tick(t);
}
static void falling_drum_tick(struct track *t, const struct falling_drum *d, struct falling_drum *v)
{
    if (--v->ticks) return;
    v->ticks = d->ticks;
    v->pitch += d->step;
    ym_set_pitch(v->pitch);
    if (--v->steps == 0) { ym_key_off(); t->drum = drum_idle; }
}

/* Constant: key off after a time.   drum 2 @8713: $1280, 87 ticks (not used);   drum 10 @8974: $1200, 87 ticks;   no number @87B5: $1200, 192 ticks (no reference) */
extern u8 drum10_timer, drum11_timer, drum12_timer;
static const u8 *rp(u16 a);
#define drum10_params rom_ptr(0x8959)
#define drum11_params rom_ptr(0x899B)
#define drum13_params rom_ptr(0x8A1F)
static void drum10_tick(struct track *t)   /* @898D */
{
    if (--drum10_timer == 0) { ym_key_off(); t->drum = drum_idle; }
}
static void drum10_start(struct track *t)   /* @8974 */
{
    ym_load_drum(drum10_params);
    ym_set_pitch(0x1200);
    drum10_timer = 87;
    t->drum = drum10_tick;
    ym_key_on();
    drum10_tick(t);
}
static void drum11_tick(struct track *t)   /* @89CF */
{
    if (--drum11_timer == 0) { ym_key_off(); t->drum = drum_idle; }     /* a free running counter: comes at any time or not at all */
}
static void drum11_start(struct track *t)   /* @89B6 */
{
    ym_load_drum(drum11_params);
    ym_set_pitch(0x1280);
    drum10_timer = 43;                                  /* @89C4 wrong variable; drum 12 (@8A06, $1440, 64 ticks, not used) has the same mistake */
    t->drum = drum11_tick;
    ym_key_on();
    drum11_tick(t);
}

/* Drum 13: packed note, $38, then minus 5 every 8 ticks: $33 $2E $29 ... $01; the 12th step gives $FC, octave 7 (ym_set_note masks b7) */
extern u8 drum13_note, drum13_timer, drum13_steps;
static void drum13_tick(struct track *t)   /* @8A5A */
{
    if (--drum13_timer) return;
    drum13_timer = 8;
    drum13_note -= 5;
    ym_set_note(drum13_note);
    if (--drum13_steps == 0) { ym_key_off(); t->drum = drum_idle; }
}
static void drum13_start(struct track *t)   /* @8A3A */
{
    ym_load_drum(drum13_params);
    drum13_note = 0x38;
    ym_set_note(drum13_note);
    drum13_steps = 64; drum13_timer = 8;
    t->drum = drum13_tick;
    ym_key_on();
    drum13_tick(t);
}

/* Drums 4 and 7 (@8801 $14C0, @8807 $1500): tone with LFO vibrato (registers $18 = $C8, $19 = $D6, $19 = 0, $1B = 2), 64 steps of 4 ticks, the last 22 fall by 37/64 semitone.
 * Drum 8 (@8865): slide of 32/64 semitone every 3 ticks: $1100 up to $14E0 (40 steps), 32 steps down, up to $1420. These three use ym_load_voice, so they do not fade. Not used. */

/* ============================================================ effects
 * Start routine = first handler of the slot: load the patch, level, pitch, key on, next handler. The variables are fixed RAM of each effect, therefore an effect cannot
 * play twice at the same time (it is restarted); $14 and $15 share theirs. ym_set_level replaces the level of the carriers in the patch. */
struct fx_vars { u16 time, pitch16; u8 tick, repeats, glide, wob, fade, jump, idx, pitch, atten, flip; };
extern struct fx_vars fx_vars[2][0x3C];                 /* [1] = second voices of $1C-$24 */
#define v (fx_vars[0][Y->command])
#define w (fx_vars[1][Y->command])
#define TIME_OR_END() do { if (--v.time == 0) { fx_end(); return; } } while (0)
extern const u8 *fx_patch(u8 command);                  /* the 27 bytes in front of the start routine (fx_24_patch ...); of two patches the first */
extern const u8 *fx_patch2(u8 command);                 /* second patch of $06, $11, $39 and of the second voices */

/* ------------------------------------------------------------ general program of 27 of the 59 sounds
 *   every tick: time - 1, at 0 end; volume step in the last ticks (in the tick of a volume step glide and wobble stand still);
 *   glide = one step down every n ticks while the pitch is above a floor; wobble = a value of rnd_semitones is ADDED to the pitch, it wanders.
 * Every sound has its own copy of the code. Left / right versions differ from the one for both sides in the pan bits of the patch, the start level and the use of
 * fx_set_level_side, nothing else (compared by program). The addresses in the functions below are those of $24. */
typedef struct { u8 centre, left, right, conn; u16 time, fade_from; u8 fade_every, silent, atten, atten_side, pitch; bool packed; u8 glide_every, floor, wobble_every, wobble_mask; } fx_param;
static const fx_param fx_regular[] = {
/*    both  left  right conn  time  fade: from every end   atten side  pitch packed glide floor wobble mask */
    { 0x0C, 0x0B, 0x0A, 5,    832,  576,  12, 0x70, 0x0C, 0x0C, 0x20, false, 16, 0x0A, 2, 0x7F },     /* @EEDD @EF9D @F05D  shot of a big gun */
    { 0x0E, 0,    0,    3,    192,  144,   7, 0x70, 0x05, 0,    0x32, false,  5, 0x80, 1, 0x0F },     /* @C97E  no floor. Rifle */
    { 0x0F, 0,    0,    3,    704,  576,   7, 0x70, 0x05, 0,    0x38, false,  5, 0x80, 1, 0x0F },     /* @CA3A  no floor. Rifle, corridor stages */
    { 0x1E, 0x1D, 0x1C, 2,    832,  576,  16, 0x40, 0x06, 0x0B, 0x3F, true,   8, 0x10, 1, 0x7F },     /* @DDD7 @E4D9 @EBBB  small explosion + echo */
    { 0x21, 0x20, 0x1F, 2,   1024,  640,  16, 0x40, 0x05, 0x06, 0x31, true,  10, 0x10, 1, 0x7F },     /* @DD17 @E419 @EAFB  medium + echo */
    { 0x24, 0x23, 0x22, 0,   1232, 1000,  36, 0x70, 0x02, 0x03, 0x20, true,  30, 0x0A, 2, 0x7F },     /* @DC57 @E359 @EA3B  large + echo */
    { 0x27, 0x26, 0x25, 2,    832,  576,  16, 0x40, 0x06, 0x0B, 0x3F, true,   8, 0x10, 1, 0x7F },     /* @DB97 @E299 @E97B  small without echo */
    { 0x2A, 0x29, 0x28, 2,   1024,  640,  16, 0x40, 0x05, 0x06, 0x31, true,  10, 0x10, 1, 0x7F },     /* @DAD7 @E1D9 @E8BB  medium without echo */
    { 0x2D, 0x2C, 0x2B, 0,   1232, 1000,  36, 0x70, 0x02, 0x03, 0x20, true,  30, 0x0A, 2, 0x7F },     /* @DA17 @E119 @E7FB  large without echo */
    { 0x2E, 0,    0,    0,   2000, 1000,  36, 0x70, 0x00, 0,    0x20, true,  30, 0x0A, 2, 0x7F },     /* @D957  very large */
};
static const fx_param *regular(u8 c) { const fx_param *p = fx_regular; while (p->centre != c && p->left != c && p->right != c) p++; return p; }
static bool one_side(void) { return regular(Y->command)->centre != Y->command; }
static void set_level(u8 atten, u8 conn) { if (one_side()) fx_set_level_side(atten, conn); else ym_set_level(atten, conn); }
static void set_tone(u8 pitch, bool packed) { if (packed) ym_set_note(pitch); else ym_set_semitone(pitch); }

static void glide_and_wobble(struct fx_vars *x, const fx_param *p)
{
    if (++x->glide == p->glide_every) {                             /* @DCBD */
        x->glide = 0;
        if (p->floor == 0x80 || (s8)x->pitch > p->floor) set_tone(--x->pitch, p->packed);   /* signed: below 0 there is no glide */
    }
    if (++x->wob == p->wobble_every) {                              /* @DCD8 */
        x->wob = 0;
        x->pitch += rnd_semitones[++x->idx & p->wobble_mask];       /* begins with entry 1 */
        set_tone(x->pitch, p->packed);
    }
}
static void fx_regular_step(void)
{   /* @DC8A */
    const fx_param *p = regular(Y->command);
    TIME_OR_END();
    if (v.time < p->fade_from && ++v.fade == p->fade_every) {       /* @DC97 */
        v.fade = 0;
        if ((u8)(v.atten + 1) >= p->silent) { fx_end(); return; }   /* reached by none of them: the time is over before */
        set_level(++v.atten, p->conn);
        return;
    }
    glide_and_wobble(&v, p);
}
static void fx_regular_start(void)
{   /* @DC57 */
    const fx_param *p = regular(Y->command);
    ym_load_effect(fx_patch(Y->command));
    v.time = p->time;
    v.pitch = p->pitch; set_tone(v.pitch, p->packed);
    v.atten = one_side() ? p->atten_side : p->atten; set_level(v.atten, p->conn);
    v.glide = v.wob = v.fade = v.idx = 0;
    ym_key_on();
    Y->tick = fx_regular_step;
}

/* second voice of $1C-$24, an echo in another slot: 128 ticks of silence, then bursts of 128 ticks, each with a new key on and 3 steps quieter, while the attenuation is below $20 */
static void second_burst(void);
static void second_step(void)
{   /* @DEE9 */
    if (--w.time == 0) {
        if ((u8)(w.atten + 3) >= 0x20) { fx_end(); return; }
        w.atten += 3;
        Y->tick = second_burst;
        return;
    }
    glide_and_wobble(&w, regular(Y->command));                      /* no volume steps */
}
static void second_burst(void)
{   /* @DEB8 */
    const fx_param *p = regular(Y->command);
    ym_load_effect(fx_patch2(Y->command));
    w.time = 128;
    w.pitch = p->centre == 0x1E ? 0x36 : p->pitch; ym_set_note(w.pitch);
    set_level(w.atten, p->conn);
    w.glide = w.wob = w.idx = 0;
    ym_key_on();
    Y->tick = second_step;
}
static void second_begin(void)
{   /* @DEB3 */
    u8 c = regular(Y->command)->centre;
    w.atten = c == 0x24 ? 0x08 : c == 0x21 ? 0x0B : one_side() ? 0x0D : 0x0C;
    second_burst();
}
static void second_wait(void) { if (--w.time == 0) Y->tick = second_begin; }                /* @DEA3 */
static void second_start(void) { w.time = 128; Y->tick = second_wait; }                     /* @DE97 */

/* ------------------------------------------------------------ all others: start values. Handlers below; the text says what is heard in the game */
static handler fx_02_step, fx_03_step, fx_04_step, fx_05_step, fx_06_step1, fx_09_step1, fx_0d_step, fx_10_step1, fx_11_step, fx_12_step, fx_13_step, fx_14_15_step, fx_16_step1,
    fx_17_step, fx_18_step, fx_19_step, fx_1a_step, fx_1b_step, fx_35_step, fx_36_step, fx_37_step, fx_38_step, fx_39_step1, fx_3b_step, fx_hold_step;
enum { NOTE, SEMI, FINE };                              /* ym_set_note, ym_set_semitone, ym_set_pitch */
static const struct fx_init { u8 command, conn, atten, kind; u16 pitch, time; u8 tick, repeats; handler *next; } fx_irregular[] = {
/*    nr   conn atten  pitch          time tick repeats */
    { 0x02, 3, 0x10, NOTE, 0x002A,      0,  0,  0, fx_02_step },        /* @CDEF endless tone, never requested */
    { 0x03, 3, 0x12, NOTE, 0x0038,    384,  0,  0, fx_03_step },        /* @CF40 extra life */
    { 0x04, 1, 0x07, SEMI, 0x0018,     71,  0,  0, fx_04_step },        /* @D13E hit on armour. The patch has connection 2: same carrier */
    { 0x05, 0, 0x08, NOTE, 0x0040,     96,  0,  0, fx_05_step },        /* @D490 landing */
    { 0x06, 0, 0x0A, FINE, 0x0500,      0, 160, 0, fx_06_step1 },       /* @CD64 */
    { 0x07, 0, 0x00, FINE, 0x0800,      0, 24, 14, fx_09_step1 },       /* @F256 right */
    { 0x08, 0, 0x00, FINE, 0x0800,      0, 24, 14, fx_09_step1 },       /* @F1BA left */
    { 0x09, 0, 0x00, FINE, 0x0800,      0, 24, 14, fx_09_step1 },       /* @F11D enemy shot */
    { 0x0D, 4, 0x07, NOTE, 0x0026,    384,  0,  0, fx_0d_step },        /* @D02B */
    { 0x10, 3, 0x05, FINE, 0x0E00,     64,  0,  0, fx_10_step1 },       /* @CC50 laser, electric barrier. @CCCD: copy with atten $0A and a second part of 32 ticks, no reference */
    { 0x11, 0, 0x02, NOTE, 0x0011,    128,  0,  0, fx_11_step },        /* @CB9C machine gun */
    { 0x12, 1, 0x00, NOTE, 0x002C,     80,  0,  0, fx_12_step },        /* @D8AA fire */
    { 0x13, 4, 0x0A, SEMI, 0x0020,    272,  0,  0, fx_13_step },        /* @D1E3 spread gun */
    { 0x14, 4, 0x08, NOTE, 0x0040,     32,  0,  0, fx_14_15_step },     /* @CFB4 shot hits the back wall */
    { 0x15, 4, 0x08, NOTE, 0x0040,     32,  0,  0, fx_14_15_step },     /* @CFAF hit; other patch */
    { 0x16, 4, 0x03, NOTE, 0x0020,      0,  3,  0, fx_16_step1 },       /* @D6E3 */
    { 0x17, 6, 0x0C, SEMI, 0x0058,    800,  0,  0, fx_17_step },        /* @D405 */
    { 0x18, 5, 0x0C, NOTE, 0x0018,    160,  0,  0, fx_18_step },        /* @C860 */
    { 0x19, 5, 0x07, FINE, 0x0C00,      0, 64,  2, fx_19_step },        /* @C8FF */
    { 0x1A, 7, 0x0A, SEMI, 0x0010,    384,  0,  0, fx_1a_step },        /* @D2CB */
    { 0x1B, 2, 0x00, SEMI, 0x0010,    224,  0,  0, fx_1b_step },        /* @D3A3 */
    /* struck once, no change afterwards */
    { 0x2F, 4, 0x0C, NOTE, 0x0017,    512,  0,  0, fx_hold_step },      /* @CE6F */
    { 0x30, 5, 0x0A, FINE, 0x0700,    192,  0,  0, fx_hold_step },      /* @D79A 12 sections of 16 ticks in the code */
    { 0x31, 5, 0x06, FINE, 0x0A00,    192,  0,  0, fx_hold_step },      /* @D7E9 */
    { 0x32, 4, 0x0D, NOTE, 0x0021,    160,  0,  0, fx_hold_step },      /* @CEF8 */
    { 0x33, 4, 0x0A, NOTE, 0x0021,    160,  0,  0, fx_hold_step },      /* @CE9C */
    { 0x34, 4, 0x0C, NOTE, 0x0031,    160,  0,  0, fx_hold_step },      /* @CECB patch of $33 */
    { 0x3A, 2, 0x07, FINE, 0x0C00,    480,  0,  0, fx_hold_step },      /* @D278 3 sections of 160 ticks. The patch has connection 4: carrier C1 keeps its own level, 4 steps quieter */
    { 0x35, 1, 0x00, NOTE, 0x0020,    128,  0,  0, fx_35_step },        /* @D5CD weapon item */
    { 0x36, 0, 0x00, NOTE, 0x0030,    256,  0,  0, fx_36_step },        /* @D67A body falls down */
    { 0x37, 1, 0x07, NOTE, 0x0040,    250,  0,  0, fx_37_step },        /* @CAF6 water */
    { 0x38, 0, 0x00, NOTE, 0x0028,     96,  0,  0, fx_38_step },        /* @D838 */
    { 0x39, 0, 0x00, NOTE, 0x0036,    128,  0,  0, fx_39_step1 },       /* @D511 player dies */
    { 0x3B, 7, 0x03, SEMI, 0x0020,    159,  0,  0, fx_3b_step },        /* @D0B4 coin */
};
extern u8 fx02_on;                                      /* $6118 */
static void fx_irregular_start(void)
{
    const struct fx_init *i = fx_irregular;
    while (i->command != Y->command) i++;
    ym_load_effect(fx_patch(i->command));
    if (i->command == 0x07 || i->command == 0x08) fx_set_level_side(i->atten, i->conn); else ym_set_level(i->atten, i->conn);
    if (i->kind == NOTE) ym_set_note(i->pitch); else if (i->kind == SEMI) ym_set_semitone(i->pitch); else if (i->command != 0x10) ym_set_pitch(i->pitch);   /* $10: first pitch in the next tick */
    v.pitch = i->pitch; v.pitch16 = i->pitch; v.atten = i->atten; v.time = i->time; v.tick = i->tick; v.repeats = i->repeats;
    v.glide = v.wob = v.jump = v.idx = v.flip = 0;
    if (i->command != 0x13) v.fade = 0;                 /* $13 does not clear it: the first volume step comes up to 7 ticks early */
    if (i->command == 0x02) fx02_on = 1;
    ym_key_on();
    Y->tick = i->next;
}
static void fx_01_start(void)   /* @CE18 */
{
    fx02_on = 0;                                        /* stops sound $02 */
    fx_end();
}

static void fx_hold_step(void) { TIME_OR_END(); }                                           /* @CE8F @CEBD @CEEB @CF18 @D7BA @D809 @D29E */

static void fx_02_step(void)   /* @CE0F */
{
    if (!fx02_on) fx_end();
}

static void fx_03_step(void)   /* @CF61 */
{
    TIME_OR_END();
    if (v.time == 0x150) ym_set_note(0x43);             /* after 48 ticks E4, no new key on */
}

static void fx_04_step(void)   /* @D16D */
{
    static const s8 fx_04_pitch_steps[16] = { 1, 1, 1, 1, 1, 1, 1, 0, -1, -1, -1, -1, -1, -1, 0, 0 };   /* @D1B8 */
    TIME_OR_END();
    if (++v.fade == 32) { v.fade = 0; ym_set_level(++v.atten, 1); }
    v.pitch += fx_04_pitch_steps[++v.idx & 0x0F];
    ym_set_semitone(v.pitch);
}

static void fx_05_step(void)   /* @D4B6 */
{
    TIME_OR_END();
    if (++v.glide == 3) { v.glide = 0; ym_set_note(--v.pitch); }
}

static void fx_06_step2(void)   /* @CDB6 */
{
    if (--v.tick) return;
    v.tick = 24;
    v.atten += 3;
    if (v.atten >= 0x28) { fx_end(); return; }
    ym_set_level(v.atten, 1);
}
static void fx_06_step1(void)   /* @CD88 */
{
    if (--v.tick) return;
    v.tick = 24;
    ym_key_off(); ym_load_effect(fx_patch2(0x06));
    ym_set_pitch(0x1300);                               /* F6 */
    v.atten = 0x0F; ym_set_level(v.atten, 1);
    ym_key_on();
    Y->tick = fx_06_step2;
}

/* $07 and $08 are copies with fx_set_level_side */
static void level_09(u8 atten) { if (Y->command == 0x09) ym_set_level(atten, 0); else fx_set_level_side(atten, 0); }
static void fx_09_step2(void)   /* @F161 */
{
    if (--v.tick) return;
    if (--v.repeats == 0) { fx_end(); return; }
    v.tick = 21;
    level_09(++v.atten);
    ym_set_pitch(v.pitch16 -= 40);
}
static void fx_09_step1(void)   /* @F140 */
{
    if (--v.tick > 8) {
        if (v.tick & 2) { v.atten += 4; level_09(v.atten); }
        return;
    }
    Y->tick = fx_09_step2;
    v.pitch16 = 0x0A00; ym_set_pitch(v.pitch16);        /* second strike without key on */
    v.atten = 0; level_09(0);
}

static void fx_0d_step(void)   /* @D057 */
{
    TIME_OR_END();
    u8 p = v.pitch + rnd_semitones[++v.idx & 0x7F];
    if (v.time < 100 && ++v.glide == 15) { v.glide = 0; p -= 2; if ((s8)p < 0) p = 0; }     /* @D07B */
    v.pitch = p; ym_set_note(p);
}

static void fx_10_step2(void)   /* @CC95 */
{
    ym_set_pitch(v.pitch16 -= 4);
    if (--v.time == 0) Y->tick = chan_stop;
}
static void fx_10_step1(void)   /* @CC72 */
{
    ym_set_pitch(v.pitch16 -= 8);                       /* 64 ticks */
    if (--v.time == 0) { v.time = 768; Y->tick = fx_10_step2; }
}

static void fx_11_step(void)   /* @CBC9 */
{
    TIME_OR_END();
    if (v.time == 64) {                                 /* @CBD6 */
        ym_key_off(); ym_load_effect(fx_patch2(0x11)); ym_set_level(0x14, 4);
        v.pitch = 0x20; ym_set_note(v.pitch); ym_key_on();
    }
    if (++v.glide == 5) { v.glide = 0; if ((s8)v.pitch > 0x0A) ym_set_note(--v.pitch); }
    if (++v.wob == 2) { v.wob = 0; v.pitch += rnd_semitones[++v.idx & 0x1F]; ym_set_note(v.pitch); }
}

/* $12 and $35: a run that is struck again and again until the attenuation reaches a limit */
static void repeat_run(u16 time, u8 pitch, handler *next)
{   /* @D8BA @D5DD */
    v.time = time;
    v.pitch = pitch; ym_set_note(v.pitch);
    v.wob = v.fade = v.idx = 0;                         /* the attenuation goes on */
    ym_key_on();
    Y->tick = next;
}
static void fx_12_step(void)   /* @D8DA */
{
    static const s8 fx_12_pitch_steps[16] = { 0, 2, 0, 2, 0, -2, 0, -3, 0, 2, 0, 2, 0, -2, 0, -3 };             /* @D92C */
    if (--v.time == 0) { repeat_run(80, 0x2C, fx_12_step); return; }
    if (++v.fade == 8) {
        v.fade = 0;
        if (v.atten + 1 >= 0x30) { fx_end(); return; }
        ym_set_level(++v.atten, 1);
        return;                                         /* no pitch step in this tick */
    }
    v.pitch += fx_12_pitch_steps[++v.idx & 0x0F]; ym_set_note(v.pitch);
}
static void fx_35_step(void)   /* @D5FD */
{
    static const s8 fx_35_pitch_steps[16] = { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -2 };                /* @D64F */
    if (--v.time == 0) { repeat_run(128, 0x20, fx_35_step); return; }
    if (++v.fade == 16) {
        v.fade = 0;
        if (v.atten + 1 >= 0x28) { fx_end(); return; }
        ym_set_level(++v.atten, 1);
        return;
    }
    if (++v.wob == 3) { v.wob = 0; v.pitch += fx_35_pitch_steps[++v.idx & 0x0F]; ym_set_note(v.pitch); }
}

static void fx_13_step(void)   /* @D20C */
{
    TIME_OR_END();
    if (v.time >= 256) { ym_set_semitone(--v.pitch); return; }                              /* first 16 ticks */
    if (v.time < 128 && ++v.fade >= 8) { v.fade = 0; ym_set_level(++v.atten, 4); }
    if (++v.glide >= 5) { v.glide = 0; ym_set_semitone(++v.pitch); }
}

static void fx_14_15_step(void)   /* @CFDE */
{
                  /* @F513 15 times 1, -15 */
    TIME_OR_END();
    v.pitch += fx_note_steps[++v.idx & 0x0F];
    if (++v.glide == 3) { v.glide = 0; v.pitch++; }
    ym_set_note(v.pitch);
}

/* $16: 3 ticks, key off for one tick, then the second strike */
static void fx_16_pitch(void)   /* @D743 */
{
    if (++v.wob == 2) { v.wob = 0; v.pitch += rnd_semitones[++v.idx & 0x7F]; }
    if (++v.glide >= 16) { v.glide = 0; v.pitch--; }
    if ((s8)v.pitch >= 0) ym_set_note(v.pitch);         /* below 0 the last tone stays */
}
static void fx_16_step2(void)   /* @D73B */
{
    if (--v.tick) fx_16_pitch(); else fx_end();
}
static void fx_16_part2(void)   /* @D71C */
{
    ym_set_level(2, 4);
    v.tick = 72; v.glide = 0;
    v.pitch = 0x28; ym_set_note(v.pitch); ym_key_on();
    Y->tick = fx_16_step2;
}
static void fx_16_step1(void)   /* @D70E */
{
    if (--v.tick) { fx_16_pitch(); return; }
    ym_key_off();
    Y->tick = fx_16_part2;
}

static void fx_17_step(void)   /* @D431 */
{
    TIME_OR_END();
    if (v.time <= 768 && ++v.fade >= 32) { v.fade = 0; ym_set_level(++v.atten, 6); }
    if (++v.glide == 36) { v.glide = 0; if ((s8)(v.pitch - 1) >= 0) ym_set_semitone(--v.pitch); }
}

static void fx_18_step(void)   /* @C88F */
{
    TIME_OR_END();
    if (++v.jump >= 32) { v.jump = 0; if (!v.flip) v.pitch -= 3; v.flip ^= 1; }             /* heard with the next wobble step */
    if (++v.wob == 5) { v.wob = 0; v.pitch += rnd_semitones[++v.idx & 0x7F]; ym_set_note(v.pitch); }
}

static void fx_19_step(void)   /* @C922 */
{
    if (--v.tick == 0) {
        if (--v.repeats == 0) { fx_end(); return; }
        v.tick = 64;
        v.atten = 7; ym_set_level(v.atten, 5);
        return;
    }
    if ((v.tick & 7) == 0) ym_set_level(++v.atten, 5);
    ym_set_pitch(v.tick & 1 ? 0x0900 : 0x0C00);         /* one octave, every tick */
}

static void fx_1a_step(void)   /* @D2FD */
{
    static const s8 rise[16] = { -2, 3, -5, 3, 2, 6, 8, -15, 4, -2, 2, 3, -5, 6, 8, -15 };  /* @D368 sum + 1 */
    static const s8 fall[16] = { -2, 3, -5, 3, 2, 6, 8, -15, 2, -2, 2, 3, -5, 6, 8, -15 };  /* @D378 sum - 1 */
    TIME_OR_END();
    if (v.time < 96 && ++v.fade == 16) { v.fade = 0; ym_set_level(++v.atten, 7); }
    v.pitch += (v.flip ? fall : rise)[++v.idx & 0x0F];
    if (!v.flip && v.pitch >= 0x21) { v.flip = 1; v.idx = 0; }      /* unsigned: a pitch below 0 also turns the direction */
    ym_set_semitone(v.pitch);
}

static void fx_1b_step(void)   /* @D3C6 */
{
    TIME_OR_END();
    if (v.time == 128) { ym_key_off(); ym_set_semitone(++v.pitch); ym_key_on(); }
}

static void fx_36_step(void)   /* @D6A0 */
{
    TIME_OR_END();
    if (++v.glide == 16) { v.glide = 0; if ((s8)v.pitch > 0x0A) ym_set_note(--v.pitch); }
}

static void fx_37_step(void)   /* @CB23 */
{
    TIME_OR_END();
    if (++v.glide == 64) { v.glide = 0; if ((s8)v.pitch > 0x17) ym_set_note(v.pitch -= 12); }
    v.pitch += rnd_semitones[++v.idx & 0x1F]; ym_set_note(v.pitch);
}

static void fx_38_step(void)   /* @D85E */
{
    TIME_OR_END();
    if (++v.glide == 3) { v.glide = 0; v.pitch += v.time < 20 ? -3 : 1; ym_set_note(v.pitch); }
}

static void fx_39_step2(void)   /* @D58C */
{
    TIME_OR_END();
    if (++v.glide == 10) { v.glide = 0; if ((s8)v.pitch >= 0) ym_set_note(--v.pitch); }     /* down to $FF */
}
static void fx_39_part2(void)   /* @D560 */
{
    ym_load_effect(fx_patch2(0x39)); ym_set_level(0, 1);
    v.time = 768; v.glide = 0;
    v.pitch = 0x3F; ym_set_note(v.pitch); ym_key_on();
    Y->tick = fx_39_step2;
}
static void fx_39_step1(void)   /* @D537 */
{
    if (--v.time == 0) { fx_39_part2(); return; }
    if (++v.glide == 30) { v.glide = 0; if ((s8)v.pitch > 0x0A) ym_set_note(++v.pitch); }
}

static void fx_3b_step(void)   /* @D0E0 */
{
    static const s8 fx_3b_pitch_steps[8] = { 1, 1, 1, 1, 1, 1, 1, 0 };                      /* @D11B */
    TIME_OR_END();
    if (++v.fade == 5) { v.fade = 0; ym_set_level(v.atten + 1, 7); }                        /* @D0FA not stored: always 4 */
    v.pitch += fx_3b_pitch_steps[++v.idx & 7]; ym_set_semitone(v.pitch);
}

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
static u8 rom[0x8000]; static long tick; static int nc; static struct { long t; int c; } cmds[4000]; static long lastt;
volatile u8 IO_SOUNDLATCH, IO_YM_ADDR, IO_YM_DATA, IO_IRQ_ACK;
struct slot slot[9]; u8 cur_channel, cmd_number, cmd_pending, stereo_mode, fade_active, fade_steps, fade_atten, fade_timer, queued_tune, tune_number, extra_tracks, music_atten, fx_atten, lfo_reset;
struct track trk_ch3[8]; struct fx_vars fx_vars[2][0x3C]; u8 fx02_on, drum10_timer, drum11_timer, drum12_timer, drum13_note, drum13_timer, drum13_steps;
#define A(x) (&rom[(x) - 0x8000])
const u8 *rom_ptr(u16 a) { return A(a); } u16 rom_word(const u8 *p) { return p[0] << 8 | p[1]; }
void irq_mask(bool m) { }
void nothing(struct track *t) { }
static int cp(void) { static int i; return i; }
void log_write(u8 r, u8 val) { if (r != 0x12 && r != 0x14) printf("%ld %02X %02X\n", tick, r, val); }
void next_tick(void) { static int i; tick++; if (tick > lastt) exit(0); if (i < nc && cmds[i].t < tick) { IO_SOUNDLATCH = cmds[i++].c; sound_irq(); } }
static const u16 pat[0x3C] = {[24]=0xC845,[25]=0xC8E4,[14]=0xC963,[15]=0xCA1F,[55]=0xCADB,[17]=0xCB66,[16]=0xCC35,[6]=0xCD2E,[2]=0xCDD4,[47]=0xCE1E,[51]=0xCE39,[52]=0xCE39,[50]=0xCE54,[3]=0xCF25,[21]=0xCF79,[20]=0xCF94,[13]=0xD010,[59]=0xD099,[4]=0xD123,[19]=0xD1C8,[58]=0xD25D,[26]=0xD2B0,[27]=0xD388,[23]=0xD3EA,[5]=0xD475,[57]=0xD4DB,[53]=0xD5B2,[54]=0xD65F,[22]=0xD6C8,[48]=0xD77F,[49]=0xD7CE,[56]=0xD81D,[18]=0xD88F,[46]=0xD93C,[45]=0xD9FC,[42]=0xDABC,[39]=0xDB7C,[36]=0xDC3C,[33]=0xDCFC,[30]=0xDDBC,[44]=0xE0FE,[41]=0xE1BE,[38]=0xE27E,[35]=0xE33E,[32]=0xE3FE,[29]=0xE4BE,[43]=0xE7E0,[40]=0xE8A0,[37]=0xE960,[34]=0xEA20,[31]=0xEAE0,[28]=0xEBA0,[12]=0xEEC2,[11]=0xEF82,[10]=0xF042,[9]=0xF102,[8]=0xF19F,[7]=0xF23B};
const u8 *fx_patch(u8 c) { return A(pat[c]); }
const u8 *fx_patch2(u8 c) { return c == 6 ? A(0xCD49) : c == 0x11 ? A(0xCB81) : c == 0x39 ? A(0xD4F6) : A(rom_word(A(0xF38B + (c - 0x1C) * 2)) - 27); }
static struct falling_drum fd[8];
#define FALL(n, i, addr) static void ft##n(struct track *t) { falling_drum_tick(t, &falling[i], &fd[i]); } static void fs##n(struct track *t) { falling_drum_start(t, A(addr), &falling[i], &fd[i], ft##n); }
FALL(5, 2, stereo_mode ? 0x8BDD : 0x8BC2) FALL(6, 3, 0x8B62) FALL(9, 4, 0x88F9) FALL(14, 5, stereo_mode ? 0x8A98 : 0x8A7D)
void (*const music_drum_table[15])(struct track *) = { 0, 0, 0, 0, fs5, fs6, 0, 0, fs9, drum10_start, drum11_start, 0, drum13_start, fs14, 0 };
int main(int c, char **v_) {
    FILE *f = fopen(v_[1], "rb"); fread(rom, 1, 0x8000, f); lastt = atol(v_[2]);
    for (int i = 3; i < c; i++) { cmds[nc].t = atol(v_[i]); cmds[nc++].c = strtol(strchr(v_[i], ':') + 1, 0, 16); }
    for (int i = 1; i < 0x3C; i++) { bool reg = false; for (unsigned k = 0; k < sizeof fx_regular / sizeof *fx_regular; k++) reg |= fx_regular[k].centre == i || fx_regular[k].left == i || fx_regular[k].right == i;
        *(handler **)&fx_table[i] = i == 1 ? fx_01_start : reg ? fx_regular_start : fx_irregular_start; }
    for (int i = 0; i < 9; i++) *(handler **)&fx_table_part2[i] = second_start;
    memcpy((void *)fx_mono_map, A(0xF34F), 0x3C); memcpy((void *)semitone_keycodes, A(0x8537), 96); memcpy((void *)alg_carriers, A(0xC720), 16); memcpy((void *)rnd_semitones, A(0xF493), 128);
    for (int i = 0; i < 70; i++) ((const u8 **)music_tune_table)[i] = A(rom_word(A(0x9667 + i * 2))); for (int i = 0; i < 6; i++) ((const u8 **)music_extra_table)[i] = A(rom_word(A(0x96F3 + i * 2)));
    memcpy((void *)release_regs_music, A(0x827E), 21); memcpy((void *)fx_note_steps, A(0xF513), 16);
    sound_reset(); }
