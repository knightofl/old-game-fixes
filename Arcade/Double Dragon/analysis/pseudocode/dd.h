/* Double Dragon (Technos 1987, MAME set ddragon): common types for the C-like pseudocode in this directory.
 * A reading aid written from the disassembly in src/, never executed. "@8550" = address in the fixed ROM, "@b1:4D90" = address in bank 1.
 * Names are the names of src/ (they are ours, not the original ones). Words are big endian on the 6809. */
#ifndef DD_H
#define DD_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
typedef uint8_t u8; typedef int8_t s8; typedef uint16_t u16; typedef int16_t s16; typedef uint32_t u32;

#pragma pack(push, 1)
/* Object record. Players $5E bytes, enemies $55, items $21 (items end after +$20). */
typedef struct obj {
    u8  on;             /* +00 b7 active, b6 in play / can be hit, b3-0 motion mode (1 direction + speed, 2 ballistic) */
    u8  type;           /* +01 0/1 = player 1/2, enemies from 2, items */
    u8  pose;           /* +02 */
    u8  facing;         /* +03 b7 mirrored */
    u16 x, y, z;        /* +04 +06 +08 across, depth, height */
    u8  xf, yf, zf;     /* +0A fractions */
    union { struct { u8 dir, speed; }; u16 gravity; };      /* +0D */
    s16 vx, vz;         /* +0F +11 */
    u8  f13;            /* +13 */
    u8  hitflags;       /* +14 b7 attack landed, b6 target is player 2 */
    u8  cond;           /* +15 b6 airborne, b0 hit pending */
    u8  hold;           /* +16 hold bits; item: b7 carried */
    u8  kind;           /* +17 enemy kind, b7 boss; item kind; player: double tap timer */
    u8  step, timer, f1a;                                   /* +18 */
    u8  state;          /* +1B b7 = initialised */
    u8  f1c, f1d, attack;                                   /* +1C */
    union { struct { u8 energy, damage; }; u16 holder; };   /* +1F */
    u8  weapon, react, f23, f24, hits;                      /* +21 */
    u8  f26[4], attacker, f2b[2];                           /* +26 */
    u16 partner;        /* +2D partner in a hold */
    u8  f2f[5]; u16 item_touched; u8 f36[2];                /* +2F */
    u8  ai_mode, rank, dist1[2], dist2[2];                  /* +38 */
    u8  f3e[2], pressed; u16 item; u8 held, f44, stick;     /* +3E */
    u8  f46[2], lives, score[3], status, f4d[17];           /* +46 players only from here */
} obj;
#pragma pack(pop)
#define AT(f, o) _Static_assert(offsetof(obj, f) == o, #f)
AT(xf, 0xA); AT(dir, 0xD); AT(vx, 0xF); AT(vz, 0x11); AT(hitflags, 0x14); AT(kind, 0x17); AT(state, 0x1B); AT(attack, 0x1E); AT(energy, 0x1F); AT(weapon, 0x21); AT(hits, 0x25); AT(attacker, 0x2A); AT(partner, 0x2D); AT(item_touched, 0x34); AT(ai_mode, 0x38); AT(pressed, 0x40); AT(item, 0x41); AT(held, 0x43); AT(stick, 0x45); AT(lives, 0x48); AT(score, 0x49); AT(status, 0x4C);
_Static_assert(sizeof(obj) == 0x5E, "size");
#define F(o, off) (((u8 *)(o))[off])                        /* a field without a name: byte at that offset */
#define W(o, off) (*(u16 *)((u8 *)(o) + (off)))             /* the same as a word */

extern obj player1, player2;
extern u8 enemies[9][0x55], items[20][0x21];                /* shorter than obj: use a pointer (obj *)enemies[n], (obj *)items[n] */
extern u8 mission, section, area_no, frame_count, difficulty, player_mask, cur_player, in_game, enemy_count, enemy_index, stage_flags;
extern u16 cam_x, cam_y;
extern void sound(u8 command);                              /* far_sound_play */
extern u8 random8(void);
#endif
