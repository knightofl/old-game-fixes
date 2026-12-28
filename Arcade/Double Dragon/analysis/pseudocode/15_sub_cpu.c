/* Sprite CPU (HD63701, internal ROM $C000-$FFFF), complete. It turns the object records of the main CPU into the list of hardware sprites.
 *
 * One frame: the main CPU halts this CPU, fills the shared RAM (b1:4120), lets it run and requests an NMI. The NMI handler does everything:
 * sort the objects by depth, look up the pose of each, write one 5 byte entry per part. Then port 6 raises the IRQ of the main CPU,
 * which copies the list to the sprite RAM in the next vertical blank. Outside the NMI the CPU sits in an endless loop.
 *
 * It runs: point sub_rom at the 16 KB of regions/sub_c000.bin, fill com and call spr_draw_objects(). Compared with the arcade with tools/sub_replay.c and tools/mame/subrec.lua. */
#include "dd.h"

extern const u8 *sub_rom;                       /* image of $C000-$FFFF */
static u8  rom8(u16 a)  { return sub_rom[a & 0x3FFF]; }
static u16 rom16(u16 a) { return rom8(a) << 8 | rom8(a + 1); }          /* high byte first */
static u16 word(const u8 *p) { return p[0] << 8 | p[1]; }

enum { ROM_COLORS = 0xC27F,                     /* 3 bytes per set: colour in b7-b4, chosen by b5-b4 of the part */
       ROM_SETS   = 0xC2EF };                   /* word per set 00-23: its table of pose records. Set = type of the object */
enum { MAX_SPRITES = 75, NOT_DRAWN = 0x7F };

/* Shared RAM, $8000 here, $2000 on the main CPU. Words have the high byte first. */
typedef struct { u8 set;                        /* +0 b7 = other palette (player 2 in a hold) */
                 u8 pose;                       /* +1 b7 = mirrored */
                 u8 x[2], y[2], z[2]; } com_object;     /* +2 across, +4 depth (larger = farther away), +6 height above the ground */
typedef struct { u8 y, attr, color, tile, x; } sprite;  /* attr: b7 visible, b5-b4 size, b3 flip x, b2 flip y, b1 x and b0 y overflow; color: b7-b4 colour, b3-b0 tile bits 11-8 */
struct com_ram {
    u8 count;                                   /* 8000 1 + 8 x number of objects, 0 = none; cleared when the list is done */
    com_object object[16];                      /* 8001 */
    sprite sprites[MAX_SPRITES];                /* 8081 */
    u8 f1f8, cam_x[2], cam_y[2], sprite_n;      /* 81F8 81F9 81FB 81FD */
    u8 f1fe[2];
};
_Static_assert(offsetof(struct com_ram, sprites) == 0x81 && offsetof(struct com_ram, cam_x) == 0x1F9 && sizeof(struct com_ram) == 0x200, "layout");
extern struct com_ram com;
extern volatile u8 P4DDR, P6DDR, PORT6;         /* port 6: b0 = 0 holds the NMI request cleared, b1 rising = IRQ of the main CPU */

static u8 port6_shadow, boot_done;
static void port6(u8 clear, u8 set) { port6_shadow = (port6_shadow & ~clear) | set; PORT6 = port6_shadow; }

/* ---- depth order ---- */
/* Bubble sort, farthest object first: it is drawn first and lies behind the others. Equal depths keep the order of the main CPU. */
static void spr_sort_objects(void)              /* @C0A8 */
{
    int n = com.count >> 3;
    bool swapped = n > 0;
    while (swapped) {
        swapped = false;
        for (int i = 0; i + 1 < n; i++)
            if (word(com.object[i].y) < word(com.object[i + 1].y)) {    /* unsigned */
                com_object t = com.object[i]; com.object[i] = com.object[i + 1]; com.object[i + 1] = t;
                swapped = true;
            }
    }
}

/* ---- one object ---- */
/* Pose record: head byte: b4-b0 number of parts, b7 one attribute for all parts, b6 one first tile and counting up, b5 positions in a shared list.
 * Then, as the head says: the attribute, the tile, the address of the list. Then per part what is not common: attribute, tile, dx, dy.
 * Attribute: b7 16x32 pixels instead of 16x16, b6 flip x, b5-b4 which colour of the set, b3-b0 tile bits 11-8.
 * dx, dy: from the position of the object to the centre of the part, signed, dy upwards. */
static void spr_draw_object(const com_object *o)        /* @C10B */
{
    if (com.sprite_n >= MAX_SPRITES) return;            /* @C112 the nearest objects are the ones that get lost */

    u16 org_y = word(o->y) + word(o->z) - word(com.cam_y);      /* depth and height both go up the screen */
    u16 org_x = word(o->x) - word(com.cam_x);
    bool mirrored = o->pose & 0x80;
    u8 set = o->set & 0x7F;
    u16 p = rom16(rom16(ROM_SETS + 2 * set) + 2 * (o->pose & 0x7F));    /* neither set nor pose is range checked */

    u8 head = rom8(p++), parts = head & 0x1F, attr_all = 0, tile_next = 0;
    u16 shape = 0;
    if (head & 0x80) attr_all = rom8(p++);
    if (head & 0x40) tile_next = rom8(p++);
    if (head & 0x20) { shape = rom16(p); p += 2; }

    do {                                                /* @C189; no record has 0 parts */
        sprite *s = &com.sprites[com.sprite_n];
        u8 a = head & 0x80 ? attr_all : rom8(p++);

        u8 color = rom8(ROM_COLORS + 3 * set + (a >> 4 & 3)) | (a & 0x0F);
        if (color < 0x20 && (o->set & 0x80)) color ^= 0x10;     /* @C1BB colours 0 and 1 are the two players: the other one in a hold */

        bool tall = a & 0x80;
        u8 attr = 0x80 | (tall ? 0x10 : 0) | (a & 0x40 ? 0x08 : 0);     /* table @C2EB */
        if (mirrored) attr ^= 0x08;

        u8 tile = tile_next;
        tile_next += tall ? 2 : 1;                      /* 8 bits, no carry into the high digit of the tile; the data never needs one */
        if (!(head & 0x40)) tile = rom8(p++);

        u16 *q = head & 0x20 ? &shape : &p;
        s8 dx = rom8((*q)++), dy = rom8((*q)++);
        if (mirrored) dx = -dx;                         /* -128 would stay; not in the data */

        u16 x = org_x + dx + 7, y = org_y + dy - 7;
        if (x > 0xFF) attr |= 0x02;                     /* outside on either side: the hardware hides it by its ninth bit */
        if (tall) y -= 8;
        if (y > 0xFF) attr |= 0x01;

        s->y = y; s->attr = attr; s->color = color; s->tile = tile;
        s->x = ~x;                                      /* the hardware counts x from the right */
        if (++com.sprite_n >= MAX_SPRITES) return;      /* @C274 */
    } while (--parts);
}

static void spr_draw_objects(void)              /* @C06C */
{
    spr_sort_objects();
    for (int i = 0; i < com.count >> 3; i++)            /* object k is there when 1 + 8k < count */
        if ((com.object[i].pose & 0x7F) != NOT_DRAWN) spr_draw_object(&com.object[i]);
    com.count = 0;                                      /* done */
}

/* ---- NMI and start ---- */
/* The first NMI after a reset: sum of all ROM bytes for the self test of the main CPU, which wants $84 ($B8E2 there). */
static void spr_rom_checksum(void)              /* @C058 */
{
    u8 sum = 0;
    for (u32 a = 0xC000; a <= 0xFFFF; a++) sum += rom8(a);
    com.count = sum;
    boot_done++;
}

void spr_nmi(void)                              /* @C02E */
{
    if (boot_done) spr_draw_objects(); else spr_rom_checksum();
    port6(0x02, 0);                                     /* @C039 b1 low ... */
    port6_shadow |= 0x02;                               /* ... and high with the next write */
    port6(0x01, 0);                                     /* acknowledge the NMI; the main CPU gets its IRQ here */
    port6(0, 0x01);
}

void spr_reset(void)                            /* @C009 */
{
    P4DDR = P6DDR = 0xFF;                               /* outputs; the I mask stays set: all other interrupts are unused, one RTI each @C000 */
    boot_done = port6_shadow = 0;
    port6(0x01, 0);
    port6(0, 0x01);
    for (;;) ;                                          /* @C02B wait for NMIs */
}
