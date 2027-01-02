/* Contra (Konami 1987, MAME set contra): common types for the C-like pseudocode in this directory.
 * A reading aid written from the disassembly in src/, not meant to run. "@8574" = address in the fixed ROM, "@b0:6111" = address in bank 0.
 * Names are the names of src/ (ours, not the original ones). Words are big endian on the 6809. */
#ifndef CONTRA_H
#define CONTRA_H
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#define random game_random   /* the C library has another random() */
typedef uint8_t u8; typedef int8_t s8; typedef uint16_t u16; typedef int16_t s16; typedef uint32_t u32;

/* Object record. The 6809 code holds a pointer to the MIDDLE (+$10), so offsets in src/ run from -$10; here the names. One part = $18 bytes = one sprite.
 * h = horizontal on the monitor (chip y), grows to the LEFT; v = vertical (chip x), grows DOWN. 8.8 fixed point, speeds in 1/256 pixel per frame. */
#pragma pack(push, 1)
typedef struct obj {
    u8  status;         /* -10 b7 shown / active, b6 can hit and be hit; rest by kind of record */
    u8  type;           /* -0F enemy, foe, shot type; player: state (0 ground, 1 air, 2 lying, 3 water, 4 under water, $FF dying) */
    s8  step;           /* -0E state; -1, -2 = dying */
    u8  sub;            /* -0D sub state; player number; enemies: high byte of h */
    u16 h;              /* -0C */
    u16 v;              /* -0A bit 8 of the pixel position is b0 of flags */
    u8  code, attr;     /* -08 sprite bytes 0, 1 */
    u16 anim;           /* -06 animation script */
    u8  anim_t;         /* -04 */
    u8  dir;            /* -03 */
    s16 vh, vv;         /* -02 00 */
    u8  f2;             /* +02 */
    u8  flags;          /* +03 sprite byte 4: b7-6 code, b5-4 flip, b3-1 size, b0 v bit 8 */
    u8  kind;           /* +04 layout / script kind */
    u8  f5, f6, f7;     /* +05 */
                        /* +08 ... second part or variables: use F() / W() with a #define. x + 1 = the next part ($18 bytes) */
} obj;
#pragma pack(pop)
#define F(o, off) (((u8 *)(o))[0x10 + (off)])                   /* byte at the offset used in src/ (relative to the middle), e.g. F(o, 0x1A) */
#define W(o, off) (*(u16 *)((u8 *)(o) + 0x10 + (off)))          /* the same as a word */
#define PX(w) ((u8)((w) >> 8))                                  /* whole pixels of an 8.8 word */
_Static_assert(offsetof(obj, flags) == 0x13 && offsetof(obj, vh) == 0x0E && sizeof(obj) == 0x18, "layout");

extern obj player1, player2;                                    /* X = $1210, $12D0 */
extern obj *shot(int i), *eshot(int i), *foe(int i), *enemy(int i);     /* records X = $1390 (18 x $18), $1540 (12 x $18), $1660 (10 x $48), $19C0 (38 x $18) */
extern u8 stage, stage_type, stage_variant, stage_step, game_step, sub_step, main_mode, frame_count, rank, game_running, players_active;
extern u16 scroll_x_dist, scroll_y_dist; extern s8 scroll_dx, scroll_dy;
extern void sound_request(u8 number); extern void cmd_add(u8 command, u8 parameter);
extern u8 random(void);
#endif
