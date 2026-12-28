/* Sound CPU (6809, ROM $8000-$FFFF): the complete driver as C that runs.
 *
 * One processor plays the up to 7 tracks of a song on the YM2151 channels 0-6, one FM effect on channel 7 and two ADPCM samples.
 *   IRQ    the main CPU wrote the sound latch: snd_irq_latch() keeps the command
 *   FIRQ   timer A of the YM2151, every 1.0 ms: snd_firq_timer() only counts and marks what is due
 *   main   snd_main_loop(): executes the kept command, then the due event of each track; all chip writes except the timer restart are here
 * tools/sound_test.sh records the arcade in MAME and compares every chip write with this file (tools/sound_replay.c).
 *
 * To run it: point snd_rom at the 32 KB of regions/sound_8000.bin, supply ym_write, adpcm_write and adpcm_status, call snd_reset() once,
 * snd_main_loop() again and again, and the two interrupt routines as above. Songs, voices, curves and samples are read from the ROM image.
 *
 * Leftover code without a caller is not written out: snd_fx_ext, snd_fx_ext_track, snd_fx_ext_prio (effects numbered from $80 with priorities
 * and a channel of their own) and snd_ext_track_next @85C0, their sequence reader (3 byte notes: note, level, duration). */
#include "dd.h"

extern const u8 *snd_rom;                       /* image of $8000-$FFFF */
extern void ym_write(u8 reg, u8 value);         /* wait until the YM2151 is ready, write; the original holds the FIRQ off between the two bytes */
extern void adpcm_write(u8 port, u8 value);     /* $3800+port: 0/1 start, 2/3 end, 4/5 position, 6/7 stop of chip 0/1; addresses in units of $200 bytes */
extern u8   adpcm_status(void);                 /* $1800: b0/b1 = chip 0/1 is idle */

/* An interrupt can come in at any time. INT_POINT stands before each access to something the interrupts share, that is where it makes a difference.
 * With real interrupts it is empty; the replay test runs the recorded interrupts there. */
#ifndef INT_POINT
#define INT_POINT() ((void)0)
#endif

static u8  rom8(u16 a)  { return snd_rom[a & 0x7FFF]; }
static u16 rom16(u16 a) { return rom8(a) << 8 | rom8(a + 1); }                  /* high byte first */

enum { SND_SONGS = 0x9000, SND_KEY_CODES = 0x89B7, SND_VEL_CURVES = 0x8A18, SND_SAMPLES = 0x8966, SND_VOICES = 0xD88A };
enum { EFFECT = 0x80 };                         /* b7 of the first header byte */
enum { FX_CHAN = 7, CHANS = 8, OPS = 4 };       /* operators always in the order M1 M2 C1 C2, as in the YM2151 registers */

/* ---- RAM ($0000-$010D) ---- */
static u8  cmd_cur;                             /* 00 command being executed, 0 = idle */
static u8  cmd_pending;                         /* 0A written by the IRQ */
static u8  chan_cmd[CHANS];                     /* 02 song or effect that owns the channel, 0 = free */
static u16 seq_base[CHANS], seq_pos[CHANS];     /* 0B 1B start of the sequence; offset of the next event */
static struct { u8 pre, reload, ticks, due; } trk_timer[CHANS];     /* 2B prescaler counts up to 0; due: 0 = nothing, b7 = key off, other = event */
static u8  cur_chan;                            /* 4B */
static u8  chan_con[CHANS], cur_con;            /* 50 58 algorithm 0-7: how the operators modulate each other */
static u8  chan_transpose[CHANS];               /* 59 signed, half tones */
static u8  adpcm_prio[2];                       /* 64 */
static u8  cur_tempo;                           /* 67 256 - tempo = timer periods per tick */
static volatile u8 timer_hold;                  /* 74 nonzero = the timer interrupt leaves the tracks alone */
static struct { u8 pre, reload, ticks; } gate_timer[CHANS];         /* 76 time until key off; pre = 0: stopped */
static u16 loop_a_mark[CHANS], loop_b_mark[CHANS];                  /* 8E 9E */
static u8  loop_a_n[CHANS], loop_b_n[CHANS];    /* AE BE passes left, 0 = not started */
static u8  op_level[CHANS][OPS];                /* CE loudness 0-255 */
static u8  op_vel_curve[CHANS][OPS];            /* EE 0-7 */

/* ---- YM2151 ---- */
static const u8 snd_op_offsets[OPS] = { 0x00, 0x08, 0x10, 0x18 };       /* @829A */

static void write_op(u8 reg, int op, u8 v) { ym_write(reg + snd_op_offsets[op] + cur_chan, v); }

/* Total level is an attenuation: loud = 0. */
static void snd_ym_write_tl(void)               /* @8269 */
{
    for (int op = 0; op < OPS; op++) write_op(0x60, op, (255 - op_level[cur_chan][op]) >> 1);
}

/* Register 8: b3 M1, b4 C1, b5 M2, b6 C2, b2-b0 channel. $F0 sets b7, which has no meaning, and leaves out b3:
 * the operator M1 of every voice stays silent. $78 would start all four. */
static void snd_key_on(void)                    /* @87E4 */
{
    ym_write(0x08, cur_chan | 0xF0);
}

static void snd_key_off(void)                   /* @87F8 */
{
    ym_write(0x08, cur_chan);
}

/* ---- voices ---- */
/* What a velocity 0-31 adds to a level. Curve 0 = nothing, 1-7 are tables of 32 bytes, from 0-3 (curve 1) to 0-62 (curve 7). */
static u8 velocity(u8 curve, u8 vel)
{
    curve &= 7;
    return curve ? rom8(SND_VEL_CURVES + 32 * (curve - 1) + vel) : 0;
}

static void snd_add_velocity(u8 v)              /* @8733 */
{
    for (int op = 0; op < OPS; op++) {
        int s = op_level[cur_chan][op] + velocity(op_vel_curve[cur_chan][op], v >> 3);
        op_level[cur_chan][op] = s > 255 ? 255 : s;
    }
}

static void snd_sub_velocity_max(void)          /* @878D */
{
    for (int op = 0; op < OPS; op++) {
        int s = op_level[cur_chan][op] - velocity(op_vel_curve[cur_chan][op], 31);
        op_level[cur_chan][op] = s < 0 ? 0 : s;
    }
}

/* The LFO is one for the whole chip: the last voice that brings values wins. */
static void snd_lfo_load(u16 p)                 /* @8184 */
{
    ym_write(0x18, rom8(p));                    /* frequency */
    ym_write(0x19, rom8(p + 1));                /* amplitude depth (b7 = 0) */
    ym_write(0x19, rom8(p + 2));                /* pitch depth (b7 = 1) */
    ym_write(0x1B, rom8(p + 3));                /* waveform */
}

/* Voice of $25 bytes: +00 LFO flag, +01 LFO values, +05 transpose, +06 feedback and algorithm, +07 key fraction, +08 LFO sensitivity,
 * then per operator +09 detune/multiple, +0D velocity curve, +11 loudest level 0-127, +15 attack, +19 decay, +1D sustain rate, +21 sustain level/release. */
static void snd_voice_load(u16 p)               /* @80F5 */
{
    u8 ch = cur_chan; int op;
    if (rom8(p)) snd_lfo_load(p + 1);
    chan_transpose[ch] = rom8(p + 5);
    chan_con[ch] = rom8(p + 6) & 7;
    ym_write(0x20 + ch, rom8(p + 6) | 0xC0);    /* b7 b6: left and right on */
    ym_write(0x30 + ch, rom8(p + 7));
    ym_write(0x38 + ch, rom8(p + 8));
    for (op = 0; op < OPS; op++) write_op(0x40, op, rom8(p + 0x09 + op));
    for (op = 0; op < OPS; op++) op_vel_curve[ch][op] = rom8(p + 0x0D + op);
    for (op = 0; op < OPS; op++) op_level[ch][op] = rom8(p + 0x11 + op) << 1;
    snd_sub_velocity_max();                     /* the level in the voice is meant for velocity 31 ... */
    snd_add_velocity(0x82);                     /* ... start with velocity 16 */
    for (op = 0; op < OPS; op++) write_op(0x60, op, 0x7F);      /* silent until command 85 or 89 sends the levels */
    for (op = 0; op < OPS; op++) write_op(0x80, op, rom8(p + 0x15 + op));
    for (op = 0; op < OPS; op++) write_op(0xA0, op, rom8(p + 0x19 + op));
    for (op = 0; op < OPS; op++) write_op(0xC0, op, rom8(p + 0x1D + op));
    for (op = 0; op < OPS; op++) write_op(0xE0, op, rom8(p + 0x21 + op) ^ 0xF0);        /* sustain level is stored as loudness */
}

/* Only carriers are heard directly; the level of a modulator changes the timbre and is left alone. */
static void snd_set_carrier_level(u8 v)         /* @870C */
{
    u8 *l = op_level[cur_chan];                 /* M1 M2 C1 C2 */
    if (cur_con == 7) l[0] = v;
    if (cur_con >= 5) l[1] = v;
    if (cur_con >= 4) l[2] = v;
    l[3] = v;
}

/* ---- stopping ---- */
static void snd_stop_channel(u8 owner)          /* @8332 */
{
    INT_POINT(); chan_cmd[owner] = 0;
    snd_key_off();                              /* channel cur_chan */
}

static void snd_stop_music_keep(void)           /* @831B */
{
    for (cur_chan = 0; cur_chan < 7; cur_chan++)
        if (chan_cmd[cur_chan]) snd_stop_channel(cur_chan);
}

static void snd_stop_music(void)                /* @8319 */
{
    INT_POINT(); cmd_cur = 0;
    snd_stop_music_keep();
}

/* BUG of the original: channel 7 is keyed off, but the owner of channel 6 is cleared (pointer one too low). So the effect sequence goes on,
 * and track 6 of the music is lost until the next song; the note it is playing gets no key off. */
static void snd_stop_fx_channel(void)           /* @834F */
{
    cur_chan = FX_CHAN;
    snd_stop_channel(FX_CHAN - 1);
}

static void snd_stop_fx(void)                   /* @834D */
{
    INT_POINT(); cmd_cur = 0;
    snd_stop_fx_channel();
}

static void snd_stop_all(void)                  /* @8314 */
{
    snd_stop_music();
    snd_stop_fx();
}

/* F0-F7 stop one channel. F8-FC are not caught: they clear the byte behind chan_cmd (cmd_pending or a sequence pointer), and "key off" with b3 set
 * in register 8 starts the operator M1 of channel 0-4 instead. If F9-FC come while a song plays, the original goes on
 * reading its sequence from RAM, which this file does not copy. The main CPU sends none of F0-FC. */
static void snd_stop_one(void)                  /* @8338 */
{
    u8 n = cmd_cur & 0x0F;
    INT_POINT(); cmd_cur = 0;
    cur_chan = n;
    INT_POINT();
    switch (n) {
    default: chan_cmd[n] = 0; break;
    case 8:  cmd_pending = 0; break;
    case 9:  seq_base[0] &= 0x00FF; break;
    case 10: seq_base[0] &= 0xFF00; break;
    case 11: seq_base[1] &= 0x00FF; break;
    case 12: seq_base[1] &= 0xFF00; break;
    }
    snd_key_off();
}

/* Make room for command cmd_cur. False: this song is playing already, nothing to do. */
static bool snd_stop_for_new(void)              /* @82F7 */
{
    if (rom8(rom16(SND_SONGS + 2 * cmd_cur)) & EFFECT) snd_stop_fx_channel();
    else if (chan_cmd[0] == cmd_cur) { INT_POINT(); cmd_cur = 0; return false; }
    else if (chan_cmd[0]) snd_stop_music_keep();        /* channel 0 free: channels 1-6 are not stopped, a song always owns 0 until its end */
    return true;
}

/* ---- starting ---- */
static void snd_track_reset(void)               /* @82B4 */
{
    u8 ch = cur_chan;
    loop_a_n[ch] = loop_b_n[ch] = 0;
    seq_pos[ch] = 0;
    trk_timer[ch].pre = 0xFF;                   /* overflows at the next interrupt, */
    trk_timer[ch].reload = cur_tempo;
    trk_timer[ch].ticks = 1;                    /* which makes the first event due */
    trk_timer[ch].due = 0;
    INT_POINT(); chan_cmd[ch] = cmd_cur;
    gate_timer[ch].pre = gate_timer[ch].reload = cur_tempo + 1; /* one period per tick faster: a note of n ticks ends n ms before the next one */
}

static void snd_dispatch_end(void)              /* @8085 */
{
    INT_POINT(); timer_hold = 0;
    INT_POINT(); cmd_cur = 0;
}

/* Header: number of tracks (b7 = effect: one track, on channel 7), tempo, then per track the addresses of sequence and first voice.
 * Commands 13-7E are not caught and take their header from whatever is behind the table of 18 entries. */
static void snd_start_song(void)                /* @8052 */
{
    INT_POINT(); timer_hold = 0xFF;
    if (snd_stop_for_new()) {
        u16 h = rom16(SND_SONGS + 2 * cmd_cur);
        bool fx = rom8(h) & EFFECT;
        u8 n = fx ? 1 : rom8(h);
        cur_chan = fx ? FX_CHAN : 0;
        cur_tempo = rom8(h + 1);
        h += 2;
        do {
            snd_track_reset();
            seq_base[cur_chan] = rom16(h);
            snd_voice_load(rom16(h + 2));
            h += 4; cur_chan++;
        } while (--n);
    }
    snd_dispatch_end();
}

/* Sample table: b7-b4 priority, b1/b0 = chip 1/0, start and end in units of $100 bytes (odd values are rounded down, the hardware counts in $200). */
static void snd_play_sample(void)               /* @88E5 */
{
    INT_POINT(); timer_hold = 0xFF;             /* no reason to be seen; the music waits for less than 1 ms */
    INT_POINT(); cmd_cur &= 0x7F;               /* 0 for command 80: from here on the IRQ does not take the driver for busy */
    u16 e = SND_SAMPLES + 3 * cmd_cur;
    int chip = rom8(e) & 1 ? 0 : 1;
    u8 prio = rom8(e) & 0xF0;
    bool play = true;
    if (!(rom8(e) & adpcm_status() & 3)) {      /* the chip is busy */
        /* The original always takes the priority of chip 1 here (its test uses a register that is 0). All priorities in the table are 0: */
        play = adpcm_prio[1] >= prio;           /* always true, a new sample cuts the running one off */
        if (play) adpcm_write(6 + chip, prio);  /* stop; then a delay of 70 x 5 clocks */
    }
    if (play) {
        adpcm_prio[chip] = prio;
        adpcm_write(4 + chip, rom8(e + 1) >> 1);
        adpcm_write(2 + chip, rom8(e + 2) >> 1);
        adpcm_write(0 + chip, 1);
    }
    INT_POINT(); timer_hold = 0;                /* @895F */
    INT_POINT(); cmd_cur = 0;
}

static void snd_dispatch(void)                  /* @8012 */
{
    INT_POINT(); cmd_cur = cmd_pending; cmd_pending = 0;        /* IRQ held off */
    u8 c = cmd_cur;
    if (c == 0) snd_dispatch_end();
    else if (c == 0xFF) snd_stop_music();
    else if (c == 0xFE) snd_stop_fx();
    else if (c == 0xFD) snd_stop_all();
    else if (c >= 0xF0) snd_stop_one();
    else if (c >= 0x80) snd_play_sample();
    else if (c != 0x7F) snd_start_song();
    else snd_dispatch_end();                    /* 7F: nothing */
}

/* ---- sequences ---- */
/* Note 1-127, duration in ticks. Note 0 = rest. */
static void snd_track_note(u8 note, u8 dur)     /* @841D */
{
    u8 ch = cur_chan;
    INT_POINT(); gate_timer[ch].ticks = dur;
    if (dur == 0) {                             /* 0: the next event comes after 8 ticks, the key off after 32, so notes in a row are tied */
        INT_POINT(); gate_timer[ch].ticks = 32;
        dur = 8;
    }
    INT_POINT(); gate_timer[ch].pre = gate_timer[ch].reload;

    /* If the main loop comes late, ticks has gone below 0 since the event became due: take that off the new duration, the tempo stays right. */
    bool late;
    INT_POINT(); late = trk_timer[ch].ticks != 0;
    if (late) {
        INT_POINT();
        int left = dur + (s8)trk_timer[ch].ticks;
        dur = left;
        late = left <= 0;
    }
    INT_POINT(); trk_timer[ch].ticks = dur;
    if (!late) { INT_POINT(); trk_timer[ch].due = 0; }          /* late by the whole note: leave the next event due */

    if (note == 0) return;                      /* rest: the note before has got its key off from the gate timer */
    int n = note + chan_transpose[ch];
    if (n <= 0xFF) { if (n >= 0x5F) n = 0x5F; } /* too high; but a negative transpose that goes below 0 also lands here and gives the highest note */
    else { n &= 0xFF; if (n >= 0x5F) n = 1; }   /* sum with a negative transpose is still too high: lowest note */
    ym_write(0x28 + ch, rom8(SND_KEY_CODES + n));
    snd_key_on();                               /* a channel that is still on goes on without a new attack */
}

/* End of a loop body: n passes in all (0 = 256). False = go on behind the command. */
static bool loop_again(u8 *left, u8 n)
{
    *left = *left ? *left - 1 : n - 1;
    return *left != 0;
}

/* Gate time: how much shorter than the tick the clock of the gate timer is, in timer periods. A note of n ticks is off for the last n x this. */
static void snd_h_gate(u8 g)                    /* @8555 */
{
    u8 tempo = trk_timer[cur_chan].reload, p = ~tempo, cut;     /* p = periods per tick - 1 */
    switch (g >> 6) {
    case 0:  cut = p >> 1; break;
    case 1:  cut = p >> 2; break;
    case 2:  cut = p >> 3; break;
    default: cut = 0;
    }
    if (cut) tempo += cut;
    else tempo = tempo + 5 > 255 ? 255 : tempo + 5;
    INT_POINT(); gate_timer[cur_chan].reload = tempo;
}

/* BUG of the original: the gate records are 3 bytes long, the index is 2 x channel. The end of an effect (channel 7) clears the ticks of channel 4
 * and the prescaler of channel 5: their notes get no key off and run into the next note, which then has no attack. */
static void snd_h_end(void)                     /* @85AC */
{
    INT_POINT(); chan_cmd[cur_chan] = 0;
    INT_POINT(); ((u8 *)gate_timer)[2 * cur_chan] = 0;
    INT_POINT(); ((u8 *)gate_timer)[2 * cur_chan + 1] = 0;
}

/* Execute commands until a note (or the end) is reached. Commands take no time. */
static void snd_track_next(void)                /* @83CE */
{
    u8 ch = cur_chan;
    for (;;) {
        u16 p = seq_base[ch] + seq_pos[ch];
        u8 b = rom8(p), v = rom8(p + 1);
        cur_con = chan_con[ch] & 7;
        if (b < 0x80) {
            snd_track_note(b, v);
            seq_pos[ch] += 2;
            return;
        }
        switch (b & 0x0F) {                     /* table @8409; A-F would jump through the code behind it, no song has them */
        case 0: seq_pos[ch]++; loop_a_mark[ch] = seq_pos[ch]; break;                            /* 80 loop A starts here */
        case 1: seq_pos[ch]++; loop_b_mark[ch] = seq_pos[ch]; break;                            /* 81 loop B starts here */
        case 2: seq_pos[ch] = loop_again(&loop_a_n[ch], v) ? loop_a_mark[ch] : seq_pos[ch] + 2; break;  /* 82 n */
        case 3: seq_pos[ch] = loop_again(&loop_b_n[ch], v) ? loop_b_mark[ch] : seq_pos[ch] + 2; break;  /* 83 n */
        case 4: snd_voice_load(rom16(p + 1)); seq_pos[ch] += 3; break;                          /* 84 voice address */
        case 5: snd_set_carrier_level(v); snd_ym_write_tl(); seq_pos[ch] += 2; break;           /* 85 level */
        case 6: chan_transpose[ch] += v; seq_pos[ch] += 2; break;                               /* 86 transpose, relative */
        case 7: snd_h_end(); return;                                                            /* 87 */
        case 8: snd_h_gate(v); seq_pos[ch] += 2; break;                                         /* 88 gate time */
        case 9: snd_add_velocity(v); snd_ym_write_tl(); seq_pos[ch] += 2; break;                /* 89 velocity, added to the present levels */
        }
    }
}

static void snd_track_event(u8 due)             /* @83B6 */
{
    if (due & 0x80) {
        snd_key_off();
        if (!(due & 0x7F)) {
            /* BUG of the original: this is the value read before the key off. An event that became due in between is wiped out,
             * and the track waits until its tick counter has gone once round: 256 ticks. */
            INT_POINT(); trk_timer[cur_chan].due = 0;
            return;
        }
    }
    snd_track_next();
}

static void snd_tracks_run(void)                /* @8396 */
{
    for (cur_chan = 0; cur_chan < CHANS; cur_chan++) {
        if (!chan_cmd[cur_chan]) continue;
        INT_POINT();
        u8 due = trk_timer[cur_chan].due;
        if (due) snd_track_event(due);
    }
}

/* ---- interrupts ---- */
/* Only one command is kept, a second one before the next pass of the main loop replaces it.
 * BUG of the original: while a command is being executed the new value is overwritten by the old cmd_pending, which is 0: the new command is lost. */
void snd_irq_latch(u8 latch)                    /* @880D */
{
    if (latch == chan_cmd[0]) return;           /* this song is playing */
    if (cmd_cur != 0) {
        latch = cmd_pending;                    /* @881B */
        if (latch & 0x80) return;
    }
    cmd_pending = latch;
}

void snd_firq_timer(void)                       /* @8885 */
{
    ym_write(0x14, 0x15);                       /* clear the flag, timer A goes on */
    if (timer_hold) return;
    for (int i = 0; i < CHANS; i++)             /* also for channels nobody uses */
        if (++trk_timer[i].pre == 0) {
            trk_timer[i].pre = trk_timer[i].reload;
            if (--trk_timer[i].ticks == 0) trk_timer[i].due++;
        }
    for (int i = 0; i < CHANS; i++)
        if (gate_timer[i].pre != 0 && ++gate_timer[i].pre == 0) {
            if (--gate_timer[i].ticks == 0) trk_timer[i].due |= 0x80;   /* key off; pre stays 0 = stopped until the next note */
            else gate_timer[i].pre = gate_timer[i].reload;
        }
}

/* ---- start ---- */
static void snd_init(void)                      /* @8826 */
{
    /* RAM is cleared first. Timer A = $3C8: 64 x (1024 - 968) clocks of 3.58 MHz = 1.0 ms */
    ym_write(0x10, 0xF2);
    ym_write(0x11, 0x10);
    ym_write(0x14, 0x15);                       /* load, enable the interrupt, clear the flag */
    for (cur_chan = 0; cur_chan < CHANS; cur_chan++) snd_key_off();
}                                               /* interrupts on from here */

void snd_reset(void)                            /* @8000 */
{
    snd_init();
    timer_hold = 0;
}

void snd_main_loop(void)                        /* @800B one pass */
{
    snd_dispatch();
    snd_tracks_run();
}
