/* Contra, main CPU bank 0, $74F7-$7D60: aiming, collision tests, name entry.
 * h = monitor horizontal (record -$0C, grows to the LEFT), v = vertical (-$0A, grows DOWN). All positions here are 8 bit and wrap; "a - b + r <= 2r, unsigned" = at most r pixels apart. */
#include "contra.h"

#define H8(o)      F(o, -0x0C)
#define V8(o)      F(o, -0x0A)
#define NEXT(o, n) ((obj *)((u8 *)(o) + (n)))
#define CAN_HIT(o) ((o)->status >= 0xC0)            /* b7 active, b6 can hit and be hit */
#define HITS(o)    F(o, 0x2E)                       /* soldier */
#define BOSS_HITS(o) F(o, 0x2F)
#define PSHOT_H(o) F(o, 5)                          /* player shot: hit point and impact timer; type = player who fired */
#define PSHOT_V(o) F(o, 6)
#define PSHOT_T(o) F(o, 7)
#define BARRIER(p) ((p)->f5 & 0x80)
#define CENTRE_H(p) F(p, 0x2A)                      /* centre of the player, 8B2F */
#define CENTRE_V(p) F(p, 0x2B)
extern obj boss_mid;                                /* X = $1D50 */
extern u8 aim_angle; extern s16 aim_speed_h, aim_speed_v;       /* results of aim_velocity, $3333, $3334, $3336 */
extern u8 dsw3_inv, demo_sound_on; extern u8 snd_queue[0x40], *snd_q_write;

/* ============================================================ sound */
static void sound_request_b0(u8 n)   /* @b0:7D43 the same as 89A3 */
{
    if (!(dsw3_inv & 4) && !demo_sound_on && !game_running) return;     /* silent in the attract mode, except service mode or demo sound */
    *snd_q_write++ = n;
    if (snd_q_write > snd_queue + 0x3F) snd_q_write = snd_queue;        /* $11B0-$11EF */
}
static void sound_request_b0_mapped(u8 n) { sound_request_b0(n); }   /* @b0:7AA5 through a table that maps every number 0-$2F to itself */

/* ============================================================ aiming */
extern const u8 atan_rows[16][16];                  /* b0:7612 [larger distance][smaller]: angle to the axis of the smaller distance, $3F ... $20 ($40 = 90 degrees) */
extern const u8 sine_table[0x40];                   /* b0:7712 255 * sin(0 ... 90 degrees); index 0-$3F */

static s16 three_quarters(s16 x) { return x - (x >> 2); }       /* arithmetic shift; the ROM computes -(x/4 - x) */

static void polar_to_xy(u8 angle, u8 len_h, u8 len_v, s16 *out_h, s16 *out_v)   /* @b0:7574 8.8 pixels per frame */
{
    u8 a = angle & 0x3F;
    u8 sine = sine_table[a], cosine = sine_table[0x3F - a];     /* the ROM reads the table backwards from its end 7751 */
    bool odd = angle & 0x40;
    s16 h = (s16)(len_h * (odd ? sine : cosine));
    s16 v = (s16)(len_v * (odd ? cosine : sine));
    if ((angle & 0xC0) == 0x40 || (angle & 0xC0) == 0x80) h = -h;       /* quadrants 1, 2: to the right */
    if (!(angle & 0x80)) v = -v;                                /* 0-$7F: upwards */
    *out_h = three_quarters(h); *out_v = three_quarters(v);
}

static void aim_velocity(u8 h, u8 v, u8 to_h, u8 to_v)   /* @b0:74F7 angle 0 left, $40 up, $80 right, $C0 down; speed 1.5 pixels per frame */
{
    u8 quadrant = 0;
    u8 dh = to_h - h, dv = to_v - v;
    if (to_h < h) { quadrant |= 1; dh = -dh; }                  /* target to the right */
    if (to_v < v) { quadrant |= 2; dv = -dv; }                  /* target higher */
    bool swapped = dv < dh;
    u8 large = swapped ? dh : dv, small = swapped ? dv : dh;
    do { large >>= 1; small >>= 1; } while (large >= 16);       /* halved at least once */
    u8 a = atan_rows[large][small];
    bool as_is = swapped ? quadrant == 0 || quadrant == 3 : quadrant == 1 || quadrant == 2;
    if (!as_is) a = 0x40 - a;
    static const u8 start[4] = { 0xC0, 0x80, 0x00, 0x40 };
    aim_angle = a + start[quadrant];
    polar_to_xy(aim_angle, 2, 2, &aim_speed_h, &aim_speed_v);
}

/* ============================================================ stage types 0-4: collisions, in this order every frame (8A7C) */
typedef struct { u8 off_h, off_v, half_h, half_v, full_h, full_v; } soldier_box;
static const soldier_box soldier_box_tall = { 0x0F, 0x0B, 0x0C, 0x12, 0x18, 0x24 }, soldier_box_low = { 0x0F, 0x15, 0x10, 0x0B, 0x20, 0x16 };

static void score(u8 n, u8 player) { cmd_add(4, player ? n | 0x80 : n); }       /* 2 = 500, 5 = 2000, 6 = 5000 points */
static void kill_player(obj *p)
{
    p->status &= 0xBF;
    p->type = 0xFF;                                             /* player state -1: dying */
    p->step = 0;
}

static bool hit_shot_boss(obj *s)   /* @b0:7805 */
{
    obj *b = &boss_mid;
    if (!CAN_HIT(b)) return false;
    if ((u8)(H8(s) - H8(b) + F(b, 0x54)) > F(b, 0x55)) return false;
    if ((u8)(V8(s) - V8(b) + F(b, 0x56)) > F(b, 0x57)) return false;
    s->status = 0x80; s->sub = 4; PSHOT_T(s) = 8;                  /* impact, 8 frames */
    if (--BOSS_HITS(b) == 0) {
        sound_request_b0_mapped(0x27);
        score(6, s->type);
        b->status = 0x80; b->step = -1;                         /* being destroyed */
    }
    return true;
}
static void hit_shots_soldiers(void)   /* @b0:7752 */
{
    for (u8 i = 0; i < 18; i++) {
        obj *s = shot(i);
        if (!CAN_HIT(s)) continue;
        for (u8 k = 0; k < 10; k++) {
            obj *u = foe(k);
            if (CAN_HIT(u)) {
                const soldier_box *b = u->kind == 2 ? &soldier_box_low : &soldier_box_tall;     /* picture group 0-15 */
                if ((u8)(H8(u) + b->off_h - PSHOT_H(s) + 4 + b->half_h) <= b->full_h && (u8)(V8(u) + b->off_v - PSHOT_V(s) + 4 + b->half_v) <= b->full_v) {
                    s->status &= 0xBF; s->sub = 4; PSHOT_T(s) = 8;      /* @b0:7792 impact, 8 frames */
                    if (--HITS(u) == 0) {
                        u->step = -1; u->sub = 0; u->status &= 0xBF;
                        sound_request_b0_mapped(0x27);
                        score(2, s->type);
                    }
                    break;                                      /* one shot, one soldier */
                }
            }
            if (hit_shot_boss(s)) break;                        /* @b0:77C6 after every soldier that was missed */
        }
    }
}

/* The registers U and tmp54 of the bullet loop survive it; hit_boss_player uses them by mistake. */
static obj *left_u; static u8 left_n;

typedef struct { u8 off_h, off_v, half_h, half_v; } box;
static const box player_boxes[4] = { { 0x0F, 0x0B, 7, 12 }, { 0x0F, 0x0C, 6, 6 }, { 0x0F, 0x17, 11, 7 }, { 0x0F, 0x17, 7, 7 } };       /* upright, jumping, lying, in the water */
static const struct { u8 off, half; } bullet_boxes[3] = { { 7, 4 }, { 3, 2 }, { 0x0F, 0x0C } };         /* 16 x 16, 8 x 8, 32 x 32 */

static void hit_bullets_player(obj *p)   /* @b0:7864 */
{
    left_u = eshot(0); left_n = 12;
    if (!CAN_HIT(p) || p->type == 4) return;                    /* state 4: under water */
    const box *b = &player_boxes[p->type];
    u8 ph = H8(p) + b->off_h, pv = V8(p) + b->off_v;
    do {
        obj *e = left_u;
        if (CAN_HIT(e)) {
            u8 size = (e->flags & 0x0C) >> 2;
            u8 rh = b->half_h + bullet_boxes[size].half, rv = b->half_v + bullet_boxes[size].half;
            if ((u8)(H8(e) + bullet_boxes[size].off - ph + rh) <= 2 * rh && (u8)(V8(e) + bullet_boxes[size].off - pv + rv) <= 2 * rv) {
                e->status = 0;                                  /* the shot disappears in any case */
                if (!BARRIER(p)) { kill_player(p); return; }
            }
        }
        left_u = NEXT(left_u, 0x18);
    } while (--left_n);
}
static void hit_bullets_players(void) { hit_bullets_player(&player1); hit_bullets_player(&player2); }   /* @b0:785C */

/* Player p touches enemy u: true = the player dies, false = he is protected and u dies. */
static bool body_touch(obj *p, obj *u)   /* @b0:7939 */
{
    if (!BARRIER(p)) { kill_player(p); return true; }
    u->step = -1; u->sub = 0;
    u->status &= 0xBF;
    sound_request_b0_mapped(0x27);
    score(2, p->sub);
    return false;
}
static void soldiers_loop(obj *p)                               /* 7919-7972, with left_u and left_n; returns when the player dies */
{
    do {
        obj *u = left_u;
        if (CAN_HIT(u) && (u8)(H8(u) + 0x10 - CENTRE_H(p) + 16) <= 32 && (u8)(V8(u) + 0x10 - CENTRE_V(p) + 12) <= 24)
            if (body_touch(p, u)) return;
        left_u = NEXT(left_u, 0x48);
    } while (--left_n);
}
static void hit_soldiers_player(obj *p)   /* @b0:790C */
{
    left_u = foe(0); left_n = 10;
    if (CAN_HIT(p)) soldiers_loop(p);
}
/* Original bug @b0:79A2: the contact branches to 7939 without setting U. left_u / left_n come from hit_bullets_player(player 2): shot 0 / 12 if he cannot be hit, else foe 0 / 0 (= 256 passes).
 * With the barrier shot 0 gets state $FF; if it is of type 1 the next eshots_update jumps to 6ED6 and the machine resets (analysis/bugs/maps.md). */
static void hit_boss_player(obj *p)   /* @b0:797D */
{
    if (!CAN_HIT(p) || !CAN_HIT(&boss_mid)) return;
    if ((u8)(H8(p) + 0x10 - H8(&boss_mid) + 28) > 56 || (u8)(V8(p) + 0x10 - V8(&boss_mid) + 36) > 72) return;
    if (body_touch(p, left_u)) return;
    left_u = NEXT(left_u, 0x48);                                /* @b0:796D and on with the soldier loop */
    if (--left_n) soldiers_loop(p);
}
static void hit_boss_players(void) { hit_boss_player(&player1); hit_boss_player(&player2); }    /* @b0:7975 */
static void hit_soldiers_players(void)   /* @b0:7902 */
{
    hit_boss_players();
    hit_soldiers_player(&player1); hit_soldiers_player(&player2);
}

/* ============================================================ stage type 5 (bases) */
static void hit_bullets_type5_player(obj *p)   /* @b0:79AD */
{
    if (!CAN_HIT(p)) return;
    u8 ph = H8(p) + 0x0F, pv = V8(p) + 0x12;
    for (u8 i = 0; i < 12; i++) {
        obj *e = eshot(i);
        if (!CAN_HIT(e)) continue;
        if (e->type != 1 && p->type == 2 && !(e->f2 & 0x80)) continue;          /* flies over a lying player */
        bool large = e->flags & 8;                              /* 32 x 32 */
        u8 rh = large ? 22 : 10, rv = large ? 22 : 12;
        if ((u8)(H8(e) + 8 - ph + rh) > 2 * rh || (u8)(V8(e) + 2 - pv + rv) > 2 * rv) continue;
        e->status = 0;
        if (!BARRIER(p)) { kill_player(p); return; }
    }
}
static void hit_bullets_type5(void) { hit_bullets_type5_player(&player1); hit_bullets_type5_player(&player2); }        /* @b0:79A5 */

static void object_explode(obj *u)   /* @b0:7A92 */
{
    u->step = -2; u->sub = 0; u->f5 = 32;
    sound_request_b0_mapped(0x21);
}
static void hit_shots_objects(void)   /* @b0:7A2C shots against the records 8-11 of the enemy shots, 5 hits each (sub counts) */
{
    for (u8 i = 0; i < 18; i++) {
        obj *s = shot(i);
        if (!(s->status & 0x80) || s->sub != 0) continue;       /* only while it flies */
        for (u8 k = 8; k < 12; k++) {
            obj *u = eshot(k);
            if (!(u->status & 0x80) || u->step < 0) continue;
            if ((u8)(H8(u) + 8 - PSHOT_H(s) + 8) > 16 || (u8)(V8(u) + 8 - PSHOT_V(s) + 8) > 16) continue;
            PSHOT_T(s) = 8; s->step = 1; s->sub = 0xFF;         /* D = $01FF */
            if (++u->sub >= 5) { object_explode(u); score(5, s->type); }
            break;
        }
    }
}

/* ============================================================ name entry: game step 7, sub steps 2-4 */
typedef struct { u8 name[4], score[4]; } rank_entry;
extern rank_entry rank_table[8];                    /* $1120-$115F; scores 4 BCD bytes */
extern u8 clear_busy, p1_score[4], p2_score[4], sys_input, sys_input_prev, p1_input, p2_input, p1_input_prev, p2_input_prev;
#pragma pack(push, 1)
typedef struct { u8 colour; u8 *name; u8 *tile; } name_rec;     /* $3300, $3305: colour 0 = enters nothing, 3 = player 1, 2 = player 2; next letter; its tile (one character to the right = -32) */
#pragma pack(pop)
extern name_rec hs[2]; extern u8 hs_rank[2], hs_time, hs_time_quarter, hs_flash_mask, hs_players;
extern u8 k1_tiles[0x400];                          /* $2400; colour RAM $400 below */
#define COLOUR(t) ((t)[-0x400])

#define HS_LETTERS(p) (((u8 *)&hs[p])[0x10])                /* letters entered: $3310 player 1, $3315 player 2 (+$10 of the 5 byte record, behind both records) */
static void name_rank_p1(u8 r) { hs_rank[0] = r; }   /* @b0:7BDC */
static void name_rank_p2(u8 r)   /* @b0:7BE2 */
{
    hs_rank[1] = r;
    if (r > hs_rank[0]) return;
    hs[0].name += sizeof(rank_entry);                           /* player 1 has moved down by one line */
    hs[0].tile += 2;
    if (++hs_rank[0] == 9) { hs[0].colour = 0; hs_players--; }  /* @b0:7C04 original bug: ranks are 0-7, must be 8. Player 1 goes on at $1160 behind the table */
}
static void name_line_colour(const name_rec *y)   /* @b0:7BC1 20 characters */
{
    if (!y->colour) return;
    u8 *t = y->tile + 7 * 32;
    for (u8 i = 0; i < 20; i++, t -= 32) COLOUR(t) = y->colour;
}
static bool bcd4_not_less(const u8 *a, const u8 *b)
{
    for (u8 i = 0; i < 4; i++) if (a[i] != b[i]) return a[i] > b[i];
    return true;                                                /* equal: the new score goes first */
}
static void name_entry_init(void)   /* @b0:7AFA */
{
    if (clear_busy) return;
    hs_flash_mask = 0x0F;
    hs_rank[0] = hs_rank[1] = 0x0F;                             /* not in the list */
    for (u8 p = 0; p < 2; p++) {                                /* player 1 first */
        const u8 *sc = p ? p2_score : p1_score;
        u8 r = 0;
        while (r < 8 && !bcd4_not_less(sc, rank_table[r].score)) r++;
        if (r == 8) continue;
        hs[p].name = rank_table[r].name;
        for (u8 k = 7; k > r; k--) rank_table[k] = rank_table[k - 1];
        hs_players++;
        for (u8 i = 0; i < 4; i++) { rank_table[r].name[i] = 0x11; rank_table[r].score[i] = sc[i]; }    /* "AAA" */
        hs[p].tile = k1_tiles + 0x229 + r * 2;
        hs[p].colour = p ? 2 : 3;
        if (p) name_rank_p2(r); else name_rank_p1(r);
    }
    if (!hs_players) { sub_step += 3; return; }                 /* @b0:7BBA nobody: back to the attract mode */
    sound_request_b0(0x45);
    cmd_add(0x02, 0x00); cmd_add(0x01, 0x07); cmd_add(0x0D, 0x00); cmd_add(0x01, 0x0A); cmd_add(0x10, 0x03);   /* colour, texts, table, scores */
    name_line_colour(&hs[0]); name_line_colour(&hs[1]);
    sub_step++;
}

static void name_flash_letter(name_rec *y)   /* @b0:7CFB */
{
    if ((frame_count & hs_flash_mask) != hs_flash_mask) return;
    COLOUR(y->tile) = COLOUR(y->tile) == y->colour ? 0 : y->colour;
}
static void name_take_letter(u8 p, u8 now, u8 before)           /* 7C91 */
{
    name_rec *y = &hs[p];
    if (!(~before & now & 0x30)) return;                        /* button 1 or 2 newly pressed */
    sound_request_b0(0x3A);
    COLOUR(y->tile) = 0;
    *y->name++ = *y->tile;
    y->tile -= 32;
    if (++HS_LETTERS(p) != 3) return;
    ((u8 *)y)[1] = y->colour;                                   /* the high byte of the name pointer keeps the colour for name_flash_line */
    y->colour = 0;
    if (--hs_players) return;
    hs_time = 0;
    sound_request_b0(0x80);                                     /* fade the music out */
    sub_step++;
}
static void name_change_letter(u8 p, u8 now, u8 before)   /* @b0:7C5F every 8th frame */
{
    name_rec *y = &hs[p];
    if (!y->colour) return;
    name_flash_letter(y);
    u8 c = *y->tile;
    if (now & 2) c = c == 0x2B ? 0x0D : c + 1;                  /* right: next of the tiles $0D-$2B */
    else if (now & 1) c = c == 0x0D ? 0x2B : c - 1;             /* left */
    else return;                                                /* a button pressed in this frame is not seen (it still counts in the next frame only if newly pressed then) */
    *y->tile = c;
    name_take_letter(p, now, before);
}
static void name_flash_button(u8 p, u8 now, u8 before)   /* @b0:7C8B the other frames */
{
    if (!hs[p].colour) return;
    name_flash_letter(&hs[p]);
    name_take_letter(p, now, before);
}
static void name_entry(void)   /* @b0:7C0F */
{
    if (~sys_input_prev & sys_input & 0x18) { sub_step += 2; return; }          /* start 1 or 2: leave */
    if ((frame_count & 7) != 7) {
        name_flash_button(0, p1_input, p1_input_prev);
        name_flash_button(1, p2_input, p2_input_prev);
        return;
    }
    name_change_letter(0, p1_input, p1_input_prev);
    name_change_letter(1, p2_input, p2_input_prev);
    if (++hs_time == 0xFF) { sub_step += 2; return; }           /* 255 * 8 frames */
    if ((hs_time & 0xC0) != hs_time_quarter) { hs_time_quarter = hs_time & 0xC0; hs_flash_mask >>= 1; }         /* flash twice as fast */
}

static void name_flash_line(const name_rec *y)   /* @b0:7D16 */
{
    u8 colour = ((const u8 *)y)[1];
    if (colour == 0 || colour >= 4) return;                     /* never in the list / a pointer: name not finished */
    if ((frame_count & 7) != 7) return;
    u8 *t = y->tile + 10 * 32;
    u8 c = COLOUR(t) == colour ? 0 : colour;                    /* the first character decides for all */
    for (u8 i = 0; i < 20; i++, t -= 32) COLOUR(t) = c;
}
static void name_entry_end(void)   /* @b0:7CDB */
{
    name_flash_line(&hs[0]); name_flash_line(&hs[1]);
    if ((~sys_input_prev & sys_input & 0x18) || ++hs_time == 0xD0) sub_step++;
}
