/* CPU main, banks 2, 3 and 4: map data, high score table, bullets, ending and staff roll, player markers, map collision,
 * title letter colours, animated fires. Banks 2 and 3 $4000-$6BFF are map blocks (data only, described at the end). */
#include "dd.h"

/* ---- shared variables ---- */
extern u8 fg_vram[0x800], bg_vram[0x800];                   /* $1800 text layer 32 x 32, $3000 background 2 pages of 16 x 16; attribute, tile */
extern u8 palette[0x400];                                   /* $1000: green * 16 + red, blue at + $200 */
extern u8 tmp[16];                                          /* $0000 scratch */
extern u8 cur_player_input;
extern u8 stage_end_phase, ending_flags;                    /* ending_flags: b7 pair scene over, b6 screen black, b0 frame and message drawn */
extern u8 fade_state, fade_timer, fade_step, credits_state; /* b7 started, fade_state b0 finished */
extern u8 title_colour;                                     /* $0AF8; b7/b6/b0 also switch the trap door boxes (surface 7) */
extern u8 pal_set_bg, bank_shadow;
extern u8 view_y_frac; extern u16 view_y, view_x, credits_row;
extern u8 hw_scroll_x, hw_scroll_y, hw_bank, hw_sound, hw_dsw1;

extern void far_text_print(u8 text), far_delay_frames(u8 n), far_print_number(u8 field);
extern void far_object_move(obj *o), far_draw_list_add(obj *o);   /* move by the motion mode / put into the sprite list */
extern u8   far_input_read(void);                           /* b0 down b1 up b2 left b3 right b4-b6 buttons of cur_player, 1 = pressed */
extern u16  far_bg_vram_address(u16 x, u16 y);

/* records behind the 16 items */
#define end_npc    (*(obj *)items[16])                              /* $096B the woman */
#define aux_effect (*(obj *)items[17])                              /* $098C muzzle flash or the heart */
#define p1_marker  (*(obj *)items[18])                              /* $09AD, player 2 at $09CE */
#define STATE31(o) F(o, 0x31)                               /* these records use +$31 of the area behind them, as the code does */
#define ITEM(n)    ((obj *)((u8 *)items + 0x21 * (n)))      /* items are $21 bytes apart, not sizeof(obj) */

static void b3_sound_play(u8 command)                              /* @b3:7E5D */
{
    if (in_game || (hw_dsw1 & 4)) hw_sound = command;       /* demo sounds only with the DIP switch */
}

/* =====================================================================================================================
 * High score table: 5 entries of score (3 bytes BCD) and name (3 letter codes, $21 = A ... $3A = Z, $3B dot, $3C blank)
 * ===================================================================================================================== */
typedef struct { u8 score[3], name[3]; } hiscore_entry;
extern hiscore_entry hiscore_tbl[5];                        /* $0E73 */
extern u8 hiscore;                                          /* high byte of the best score shown at the top */
static const hiscore_entry hiscore_default[5] = {           /* @b3:6FA1 */
    { { 2, 0, 0 }, { 0x27, 0x2C, 0x26 } }, { { 2, 0, 0 }, { 0x30, 0x32, 0x2D } }, { { 2, 0, 0 }, { 0x2C, 0x24, 0x33 } },
    { { 2, 0, 0 }, { 0x2A, 0x2A, 0x2D } }, { { 2, 0, 0 }, { 0x34, 0x2A, 0x2C } } };

void hiscore_init(void)                                     /* @b3:6F8C once after power on */
{
    const u8 *from = (const u8 *)hiscore_default; u8 *to = (u8 *)hiscore_tbl;
    for (int i = 0x3C; i >= 0; i--) to[i] = from[i];        /* 61 bytes for a table of 30: code bytes land in $0E91-$0EAF */
    hiscore = 2;                                            /* 20000 */
}

/* player fields of the name entry */
#define LETTER(p)  F(p, 0x13)
#define NLETTER(p) F(p, 0x14)                               /* letters entered = cursor position */
#define REPEAT(p)  F(p, 0x15)
#define TIMEOUT(p) F(p, 0x16)
#define PROMPT(p)  F(p, 0x17)                               /* b7 = prompt shown */
#define RANK(p)    F(p, 0x31)
#define LASTDIR(p) F(p, 0x47)

static void hiscore_insert(obj *p)                          /* @b3:6D80 */
{
    p->status |= 0x10; PROMPT(p) = 0;
    for (RANK(p) = 0; RANK(p) < 5; RANK(p)++) {             /* first entry below the score; equal scores stay in front */
        const u8 *e = hiscore_tbl[RANK(p)].score, *s = p->score;
        u32 entry = (u32)e[0] << 16 | e[1] << 8 | e[2], own = (u32)s[0] << 16 | s[1] << 8 | s[2];
        if (entry < own) break;
    }
    if (RANK(p) >= 5) return;                               /* 5 = not good enough */
    hiscore_entry hold = { { p->score[0], p->score[1], p->score[2] }, { 0x3C, 0x3C, 0x3C } };
    for (u8 i = RANK(p); i < 5; i++) { hiscore_entry old = hiscore_tbl[i]; hiscore_tbl[i] = hold; hold = old; }
}

static void name_entry_prompt(obj *p)                       /* @b3:6C67 */
{
    if (PROMPT(p) & 0x80) return;
    PROMPT(p) |= 0x80; LETTER(p) = 0x21; NLETTER(p) = REPEAT(p) = TIMEOUT(p) = 0;
    far_text_print(p == &player1 ? 0x1B : 0x1C);
}

static void name_entry_read(obj *p)                         /* @b3:6E0D */
{
    static const u8 stick_dir_tbl[16] = { 0,5,1,0, 7,6,8,0, 3,4,2,0, 0,0,0,0 };     /* @b3:6E39: 1 = up, clockwise to 8 */
    u8 in = far_input_read(), buttons = in & 0x70;
    p->held = buttons;
    p->pressed = ((buttons ^ p->f44) & buttons) >> 4;       /* b0-b2 = button 1-3 newly pressed */
    p->f44 = buttons; p->stick = stick_dir_tbl[in & 0x0F];
}

static u16 name_screen_pos(const obj *p) { return p == &player1 ? 0x10E : 0x136; }  /* row 4, column 7 or 27 */

static void name_entry_enter(obj *p)                        /* @b3:6CED button 1 or 3 */
{
    hiscore_tbl[RANK(p)].name[NLETTER(p)] = LETTER(p);
    NLETTER(p)++; LETTER(p) = 0x21;
}

static void name_entry_delete(obj *p)                       /* @b3:6D0C button 2 */
{
    if (NLETTER(p) == 0) return;
    NLETTER(p)--;
    hiscore_tbl[RANK(p)].name[0] = 0x3C;                    /* @b3:6D27 BUG: always the first letter; the position is in B, but not used */
    LETTER(p) = 0x21;
    u8 *t = fg_vram + name_screen_pos(p) + 2 * (NLETTER(p) + 1);
    t[0] = t[1] = 0;                                        /* the old cursor letter */
}

static void name_entry_input(obj *p)                        /* @b3:6C8B */
{
    if (NLETTER(p) >= 3) return;
    name_entry_read(p);
    LASTDIR(p) = p->stick;
    if (p->stick == 0 || ++REPEAT(p) >= 8) {                /* one step per 8 frames while the stick is held */
        s8 step = p->stick == 3 ? 1 : p->stick == 7 ? -1 : 0;       /* right: next letter, left: previous one (@b3:6D49) */
        REPEAT(p) = 0;
        u8 c = LETTER(p) + step;
        if (c == 0x20) c = 0x3C; else if (c == 0x3D) c = 0x21;
        LETTER(p) = c;
    }
    switch (p->pressed & 7) {                               /* @b3:6CDC */
        case 1: case 4: name_entry_enter(p); break;
        case 2: name_entry_delete(p); break;
        default: break;                                     /* two at once: nothing */
    }
}

static void name_entry_draw(const obj *p)                   /* @b3:6D59 letter under the cursor */
{
    if (NLETTER(p) >= 3) return;
    u8 *t = fg_vram + name_screen_pos(p) + 2 * NLETTER(p);
    t[0] = 0x80; t[1] = LETTER(p);
}

void name_entry_update(obj *p)                              /* @b3:6C22 once per frame, twice in a one player game ($8723 and $8863); status b5 = to do, b4 = in progress */
{
    bool done = false;
    if (!(p->status & 0x20)) return;
    if (!(p->status & 0x10)) { hiscore_insert(p); done = RANK(p) >= 5; }
    if (!done) {
        name_entry_prompt(p); name_entry_input(p); name_entry_draw(p);
        if (NLETTER(p) >= 3) done = true;
        else if (frame_count == 0xFF && ++TIMEOUT(p) >= 5) done = true;     /* 1280 frames, about 21 seconds */
    }
    if (done) p->status &= (u8)~0x30;
}

static void big_letter_draw(u8 letter, u16 pos)             /* @b3:6ECF 2 x 2 tiles; 0 = A, $1A dot, $1B blank, $1C-$20 digits 1-5 */
{
    extern const u8 big_letter_tiles[33][4];                /* @b3:6EFA top left, top right, bottom left, bottom right */
    const u8 *n = big_letter_tiles[letter]; u8 *t = fg_vram + pos;
    t[0] = t[2] = t[0x40] = t[0x42] = 0x63;                 /* colour 3, tiles $300-$3FF */
    t[1] = n[0]; t[3] = n[1]; t[0x41] = n[2]; t[0x43] = n[3];
}

void hiscore_show(void)                                     /* @b3:6E49 page of the attract mode */
{
    static const u8 title[10] = { 0x22,0x25,0x33,0x34,0x3C,0x33,0x23,0x2F,0x32,0x25 };      /* BEST SCORE */
    for (int e = 0; e < 5; e++) for (int l = 0; l < 3; l++) big_letter_draw(hiscore_tbl[e].name[l] - 0x21, 0x294 + e * 0x100 + l * 4);
    for (int l = 0; l < 10; l++) big_letter_draw(title[l] - 0x21, 0x10E + l * 4);
    for (int r = 0; r < 5; r++) big_letter_draw(0x1C + r, 0x28C + r * 0x100);
    for (u8 f = 9; f < 14; f++) far_print_number(f);        /* @b3:6F7E the five scores */
    far_delay_frames(0xFF); far_delay_frames(0x40);
}

/* =====================================================================================================================
 * Bullets of the machine gun: items of kind $0F, mission 4 only
 * ===================================================================================================================== */
static void muzzle_flash_start(u16 x, u16 y, u16 z, u8 angle)   /* @b3:70F6 */
{
    obj *f = &aux_effect;
    if (f->on & 0x80) return;                               /* the last one is still shown */
    f->on |= 0x80; f->x = x; f->y = y; f->z = z;
    f->facing = angle & 0x80; f->type = 0x20; f->timer = f->step = 0;
}

void bullet_spawn(u16 x, u16 y, u16 z, u8 angle)            /* @b3:6FBF angle $40 right, $C0 left */
{
    for (int i = 0; i < 16; i++) {
        obj *b = ITEM(i);
        if (b->on & 0x80) continue;
        b->on = 0x81; b->kind = 0x0F; b->x = x; b->y = y; b->z = z;
        b->dir = angle; b->facing = angle - 0x40; b->speed = 0x30;
        STATE31(b) = 0; b->timer = b->step = 0; b->type = 0x20; b->state = 2;
        muzzle_flash_start(x, y, z, angle);
        return;
    }                                                       /* no free record: no bullet and no flash */
}

/* +$31 b1-b0: 0 flies, 1 has hit the map, 2 has hit an object (set at b5:68CC) */
extern void col_map_check(obj *o);
extern struct col_state { u16 old_x, old_y, old_z, new_x, new_y, new_z; u8 facing; s8 probe[4][3];      /* $0B31 */
    u8 surface, blocked, floor2, floor; u16 out_x, out_y, out_z; } col;                                  /* $0B4A */

static void bullet_move(obj *b)                             /* @b3:7033 */
{
    if (STATE31(b) & 3) return;
    col.old_x = b->x; col.old_y = b->y; col.old_z = b->z;
    far_object_move(b);
    col.new_x = b->x; col.new_y = b->y; col.new_z = b->z; col.facing = b->facing;
    for (int i = 0; i < 12; i++) col.probe[i / 3][i % 3] = 0;
    col.probe[0][0] = 1;                                    /* one probe, 1 pixel ahead */
    col_map_check(b);
    b->x = col.out_x; b->y = col.out_y; b->z = col.out_z;
    if (col.blocked & 5) STATE31(b) = 1;                    /* stopped in X */
}

static void bullet_animate(obj *b)                          /* @b3:7097; value 3 of +$31 would run past the table, it is never set */
{
    u8 mirror = b->dir & 0x80 ? 0 : 0x80;                   /* the pictures are drawn for the left */
    switch (STATE31(b) & 3) {
    case 0: b->pose = 0 | mirror; break;
    case 1: b->pose = (7 + b->step) | mirror;               /* two pictures, 4 frames each */
        if (++b->timer >= 4) { b->timer = 0; b->step ^= 1; if (b->step == 0) b->on = 0; } break;
    case 2: b->pose = 2 | mirror;                           /* one picture, 4 frames */
        if (++b->timer >= 4) b->on = 0; break;
    }
}

static void muzzle_flash_update(void)                       /* @b3:712A pictures 3-6, 2 frames each */
{
    obj *f = &aux_effect;
    if (!(f->on & 0x80)) return;
    f->pose = (3 + f->step) | (f->facing & 0x80 ? 0 : 0x80);
    far_draw_list_add(f);
    if (++f->timer < 2) return;
    f->timer = 0;
    if (++f->step >= 4) { f->step = 0; f->on = 0; }
}

void bullets_update(void)                                   /* @b3:700C */
{
    for (int i = 0; i < 16; i++) { obj *b = ITEM(i); if ((b->on & 0x80) && b->kind == 0x0F) { bullet_move(b); bullet_animate(b); } }
    muzzle_flash_update();
}

/* =====================================================================================================================
 * Ending of mission 4 for a single survivor
 * ===================================================================================================================== */
#define TYPE_ENDING 0x1F                                    /* picture set: woman, pair, heart, markers */
#define NO_PICTURE  0x7F

static void end_player_place(void)                          /* @b3:718E every frame until the screen is black */
{
    if (ending_flags & 0x40) return;
    bool two = !(player1.on & 0x80); obj *p = two ? &player2 : &player1, *w = ITEM(16);
    LETTER(p) = two; LETTER(w) = two;                       /* +$13 number of the survivor, selects his clothes */
    p->type = TYPE_ENDING; p->on = (p->on & 0xF0) | 1;
    p->x = 0x1AD2; p->y = 0x0075; p->z = 0x0100; p->speed = 0;
    p->pose = 0x14 + two;
    if ((w->state & 0x7F) == 5) p->pose = NO_PICTURE;       /* the pictures of the embrace show both */
    p->hold = 0;
    far_draw_list_add(p);
}

static void end_npc_state_begin(obj *w)                     /* @b3:7209 first frame of a state */
{
    if (w->state & 0x80) return;
    u8 s = w->state; w->state |= 0x80;
    w->on = 0x81; w->speed = 0;
    switch (s) {
    case 0: STATE31(w) |= 1; break;                         /* @b3:723A not read again */
    case 1: case 6:                                         /* @b3:7243 free fall */
        w->on = (w->on & 0xF0) | 2; w->vx = w->vz = 0; w->gravity = 0x0020;
        if (s == 6) title_colour = 0x80;                    /* opens the trap door in the map; state 6 is never set */
        break;
    case 3: w->speed = 4; w->dir = 0x40; b3_sound_play(0x06); break;       /* @b3:7267 walks right, 1/2 pixel per pass */
    default: break;                                         /* 2, 4, 5, 7 */
    }
    w->timer = w->step = 0;
}

static void end_npc_finish(obj *w)                          /* @b3:73A6 state 7 */
{
    w->pose = 9;
    if (ending_flags & 1) return;
    if (++w->timer < 0x80) return;
    ending_flags |= 0x81;                                   /* starts the fade */
    for (int i = 0; i < 0x800; i++) fg_vram[i] = 0;
    for (int c = 0; c < 32; c++) {                          /* frame of tile $62 */
        W(fg_vram, 0x042 + 2 * c) = 0x0062; W(fg_vram, 0x782 + 2 * c) = 0x0062;
        W(fg_vram, 0x40 * c) = 0x0062; W(fg_vram, 0x40 * c + 0x3E) = 0x0062;
    }
    far_text_print(0x1E);
    for (int i = 0; i < 16; i++) ITEM(i)->on = 0;
    /* BUG: X = $2000 (end of the text layer) on return, not the woman: see end_npc_act */
}

static void end_npc_act(obj *w)                             /* @b3:7279 */
{
    static const u8 poses[2][4] = { { 0x0C,0x0D,0x0E,0x0F }, { 0x10,0x11,0x12,0x13 } }, times[4] = { 0x20,0x20,0xFF,0x20 };
    switch (w->state & 0x7F) {
    case 0: w->pose = 0; break;                             /* hangs at the wall; the exit sequence sets state 1 ($B0F0) */
    case 1: w->pose = 1; if (w->z < 0x0100) w->state = 2; break;
    case 2: w->pose = w->step ? 9 : 2;                      /* lies, gets up */
        if (++w->timer > (w->step ? 8 : 16)) { w->timer = 0; w->step ^= 1; if (w->step == 0) w->state = 3; } break;
    case 3: w->pose = 8 + w->step;                          /* walks */
        if (++w->timer >= 16) { w->timer = 0; if (++w->step >= 4) w->step = 0; }
        if (w->x >= 0x1AC0) w->state = 4; break;
    case 4: w->pose = 9; if (++w->timer >= 32) w->state = 5; break;
    case 5:                                                 /* @b3:7329 embrace */
        if (w->step == 1 && w->timer == 0x14) b3_sound_play(0x9A);
        if (w->step == 2 && w->timer == 0x10) b3_sound_play(0xFE);
        w->pose = poses[LETTER(w) != 0][w->step];
        if (++w->timer >= times[w->step]) { w->timer = 0; if (++w->step >= 4) w->state = 7; } break;
    case 6: w->pose = 1; if (w->z < 0x0100) w->on &= 0x7F; break;   /* @b3:7393 never reached */
    case 7: {
        bool before = ending_flags & 1; end_npc_finish(w);
        if (!before && (ending_flags & 1)) {                /* only in that frame the code below works on $2000, the shared RAM: */
            extern u8 com_ram[0x200];                       /* $2001 and $2016 are written and $2000 is entered in the draw list */
            com_ram[1] = TYPE_ENDING; com_ram[0x16] = 0; far_draw_list_add((obj *)com_ram); return;     /* pose reads $FF = none */
        }
        break; }
    }
    w->type = TYPE_ENDING; w->hold = 0;
    far_draw_list_add(w);
}

static void end_npc_update(void)                            /* @b3:71ED */
{
    obj *w = ITEM(16);
    if (ending_flags & 0x40) return;
    if (!(ending_flags & 0x80) && (w->on & 0x80)) { end_npc_state_begin(w); far_object_move(w); }
    end_npc_act(w);                                         /* also while the record is not in use: it is then listed at position 0, off the screen */
}

void end_npc_ingame(void)                                   /* @b3:74E7 during the normal game */
{
    obj *w = ITEM(16);
    if (mission != 3) return;
    if (!(ending_flags & 0xC0) && !(w->on & 0x80) && cam_x >= 0x1900) {     /* @b3:74F4 */
        w->on |= 0x80; w->x = 0x1A38; w->y = 0x0078; w->z = 0x0130; w->state = 0;
    }
    end_npc_update();
}

static void end_effect_update(void)                         /* @b3:7420 the heart */
{
    obj *w = ITEM(16), *h = &aux_effect;
    if ((w->state & 0x7F) != 5 || w->step != 2) return;
    if (!(STATE31(h) & 0x80)) {                             /* @b3:7444 */
        STATE31(h) = 0x80; h->x = w->x + 0x10; h->y = w->y; h->z = w->z + 0x40; h->on |= 0x81; h->dir = 0;
    }
    h->speed = 4; far_object_move(h);                       /* @b3:746F angle swings between $E0 and $20 */
    if (STATE31(h) & 1) { h->dir -= 2; if ((h->dir & 0x80) && h->dir < 0xE0) { h->dir = 0xE0; STATE31(h) &= 0xFE; } }
    else                { h->dir += 2; if (!(h->dir & 0x80) && h->dir >= 0x20) { h->dir = 0x20; STATE31(h) |= 1; } }
    h->type = TYPE_ENDING; h->pose = 0x16 + h->step; h->hold = 0;                   /* @b3:74BD */
    far_draw_list_add(h);
    if (++h->timer >= 8) { h->timer = 0; h->step ^= 1; }
}

/* ---- fade to black @b4:780C ---- */
extern const u8 *const fade_sets[6];                        /* @b4:7892 per step 5 rows of 16 colours: green * 16 + red, blue. Entry 0 = entry 1, not used */
static const u16 fade_rows[5] = { 0x100, 0x120, 0x150, 0x160, 0x170 };              /* offsets in the palette */

static void fade_tick(void)                                 /* @b4:7830 */
{
    if (++fade_timer != 0x20) return;
    fade_timer = 0;
    if (++fade_step >= 6) { fade_state |= 1; ending_flags |= 0x40; return; }
    const u8 *c = fade_sets[fade_step];
    for (int r = 0; r < 5; r++) for (int i = 0; i < 16; i++) { palette[fade_rows[r] + i] = *c++; palette[fade_rows[r] + i + 0x200] = *c++; }
}

static void fade_update(void)                               /* @b4:780C */
{
    if (!(ending_flags & 0x80) || (fade_state & 1)) return;
    if (!(fade_state & 0x80)) { fade_timer = fade_step = 0; fade_state |= 0x80; }
    fade_tick();
}

/* ---- staff roll ---- */
extern const u8 credits_pages[9];                           /* @b3:76C0 0,1,2,..7,0: page for the high byte of the position */
extern const u8 *const credits_attr_tbl[9];                 /* @b3:76C9 per page 16 attributes, one per row */
extern const u8 *const credits_page_tbl[9];                 /* @b3:76DB per page 16 rows of 16 tile numbers */

static void credits_draw_row(u16 pos)                       /* @b3:765A pos = scroll position, multiple of 16 */
{
    u8 page = credits_pages[pos >> 8], row = (pos & 0xF0) >> 4;
    u8 *t = bg_vram + ((pos >> 8) & 1) * 0x400 + row * 0x20;
    for (int c = 0; c < 16; c++) { t[2 * c] = credits_attr_tbl[page][row]; t[2 * c + 1] = credits_page_tbl[page][row * 16 + c]; }
    view_x = 0x1000 | (view_x & 0xFF);                      /* its high byte was the column counter */
}

extern void clear_1800_37ff(void);                          /* loop at @b3:763A: text layer, shared RAM, sprites, background */
static void credits_start(void)                             /* @b3:75CD */
{
    clear_1800_37ff();
    credits_draw_row(0x100); credits_draw_row(0x110);
    bg_vram[0x416] = 0x55;                                  /* @b3:7654 first row, column 11: other attribute = another tile, hides a superfluous dash behind STAFF */
    pal_set_bg = 0x0C; view_y = 0; view_y_frac = 0;
    hw_scroll_x = hw_scroll_y = 0; hw_bank = bank_shadow &= 0xFC;
    credits_row = 0x0110;
}

static void credits_scroll(void)                            /* @b3:75F5 */
{
    u32 p = ((u32)view_y << 8 | view_y_frac) + 0xC0;        /* 0.75 pixel per frame */
    view_y = (u16)(p >> 8); view_y_frac = (u8)p;
    hw_bank = bank_shadow = (bank_shadow & 0xFC) | ((view_y >> 8 & 1) << 1); hw_scroll_y = (u8)view_y;
    u16 row = (view_y + 0x120) & 0xFFF0;                    /* one row below the picture */
    if (row != credits_row) { credits_row = row; credits_draw_row(row); }
}

static void credits_update(void)                            /* @b3:7590 */
{
    if ((ending_flags & 0xC0) != 0xC0 || (fade_state & 0x81) != 0x81) return;
    if (!(credits_state & 0x80)) { credits_start(); credits_state |= 0x80; }
    credits_scroll();
    if (view_y < 0x700) return;
    far_delay_frames(0xFF);                                 /* THE END stays */
    stage_end_phase = 0xFF; mission = 4;                    /* no further mission: leaves the stage end loop */
}

u8 ending_update(void)                                      /* @b3:715E 0 = the ending has the control, 1 = it does not apply */
{
    if (mission != 3 || (player_mask & 3) == 3 || (stage_end_phase & 0x0F) != 2) return 1;
    end_player_place(); end_npc_update(); end_effect_update(); fade_update(); credits_update();
    return 0;
}

/* ---- markers 1P / 2P ---- */
void player_markers_update(void)                            /* @b3:752B switched on by the player entry, b5:541B */
{
    for (int n = 0; n < 2; n++) {
        obj *m = ITEM(18 + n); const obj *p = n ? &player2 : &player1;
        if (!(m->on & 0x80)) continue;
        m->pose = m->step & 1 ? NO_PICTURE : 0x18 + n;      /* @b3:7545 blinks 8 times, 4 frames on, 4 off */
        m->type = TYPE_ENDING; m->x = p->x; m->y = p->y; m->z = p->z + 0x48;
        far_draw_list_add(m);
        if (++m->timer >= 4) { m->timer = 0; if (++m->step >= 0x10) { m->step = 0; m->on = 0; } }
    }
}

/* =====================================================================================================================
 * Map collision @b4:4000. X across, Y depth, Z height above the ground plane ($0100 = street). On the screen a point is at
 * Y + Z = "v", and the boxes are sorted by v.
 * ===================================================================================================================== */
typedef struct {                                            /* 11 bytes, 179 of them */
    u16 x, y, v;                                            /* left side at the front, front side, Y + height of the bottom */
    u8  size_x, size_y, size_h;                             /* 0 = 256 */
    u8  form_type;                                          /* b7-b6 form: 0 sides lean right with the depth, 1 lean left, 2 (3) upright; b3-b0 surface type */
    u8  sides;                                              /* sides that count: b0 top b1 left b2 front b3 right b4 back b5 bottom */
} col_box;
/* Surface type: 0 floor / wall, 1 ladder, 2 wire fence, 3 rock face to climb, 4 hole, 5 water, 6 pit, 7 trap door (see col_respond),
 * 8 lift and wall behind the belt, 9 conveyor belt, A stacked boxes in the factory, B box item, C and E not used, D statue walk (lets enemies pass), F upper edge of a ladder */
extern const u16 col_block_tbl[3][64];                      /* @b4:4800 [v / 256 - 1][X / 128] -> grid of 32 lists, one per 8 units of v */
extern const u8 *rom(u16 address);                          /* bank 4 pointer */
#define WORD(a) ((u16)(rom(a)[0] << 8 | rom(a)[1]))
extern const col_box col_box_5773, col_box_57CB, col_box_4F75, col_box_4FC2, col_box_5844, col_item1_box, col_item4_box;

enum { TOP, LEFT, FRONT, RIGHT, BACK, BOTTOM };
static u8  dist[6];                                         /* $0B68 distance of the probe to each side, $FF = side does not count */
static u8  move_dir, probe_n;                               /* direction 0-8 of the move, probe 1-4 */
static s16 probe_x, probe_edge, probe_y, probe_h, box_x, box_y, box_h;
static u8  n_ramp, n_top, n_side, n_climb;                  /* counted, never read */
static const s8 col_lookahead[9][2] = { {0,0}, {0,4}, {6,4}, {6,0}, {6,-4}, {0,-4}, {-6,-4}, {-6,0}, {-6,4} };      /* @b4:4130 */

static void col_get_move_dir(void)                          /* @b4:407F */
{
    static const u8 tbl[3][3] = { { 8, 1, 2 }, { 7, 0, 3 }, { 6, 5, 4 } };          /* back, same, front; left, same, right */
    int c = (s16)col.old_x < (s16)col.new_x ? 2 : col.old_x == col.new_x ? 1 : 0;
    int r = (s16)col.old_y > (s16)col.new_y ? 2 : col.old_y == col.new_y ? 1 : 0;
    move_dir = tbl[r][c];
}

static bool col_get_probe(void)                             /* @b4:40E6 */
{
    const s8 *p = col.probe[probe_n - 1];
    if (!(p[0] | p[1] | p[2])) return false;                /* not used for this pose */
    probe_x = col.out_x + p[0]; probe_y = col.out_y + p[1];
    probe_h = col.out_z + p[2] - probe_y - 1;               /* out_z holds Y + Z here; the pixel below the feet */
    probe_x += col_lookahead[move_dir][0]; if (probe_x < 0) probe_x = 0;
    probe_y += col_lookahead[move_dir][1];
    return true;
}

static u16 col_find_list(void)                              /* @b4:4154 0 = no boxes: the whole map test ends (col_give_up) */
{
    u16 v = (u16)(probe_h + probe_y), grid = 0;
    if (v >> 8 >= 1 && v >> 8 <= 3) grid = col_block_tbl[(v >> 8) - 1][(probe_x >> 7) & 63];
    if (!grid) return 0;                                    /* the ROM reads the table without a limit; the test below catches it */
    if (col.new_x >> 8 >= 0x20 || col.new_z >> 8 == 0 || col.new_z >> 8 >= 4) return 0;     /* new_z = Y + Z */
    return WORD(grid + (v & 0xFF) / 8 * 2);
}

static void slant(const col_box *b)                         /* leaning sides become a constant */
{
    switch (b->form_type >> 6) {
    case 0:  box_x -= box_y; probe_edge = probe_x - probe_y; break;
    case 1:  box_x += box_y; probe_edge = probe_x + probe_y; break;
    default: probe_edge = probe_x; break;
    }
}

static bool col_inside_box(const col_box *b)                /* @b4:41E0 */
{
    int sx = b->size_x ? b->size_x : 256, sy = b->size_y ? b->size_y : 256, sh = b->size_h ? b->size_h : 256;
    if (box_x > probe_edge || (s16)(box_x + sx) <= probe_edge) return false;
    if (box_y > probe_y || (s16)(box_y + sy) <= probe_y) return false;
    if (box_h > probe_h || (s16)(box_h + sh) <= probe_h) return false;
    dist[LEFT] = (u8)(probe_edge - box_x); dist[RIGHT] = (u8)(b->size_x - 1 - dist[LEFT]);
    dist[FRONT] = (u8)(probe_y - box_y); dist[BACK] = (u8)(b->size_y - 1 - dist[FRONT]);
    dist[BOTTOM] = (u8)(probe_h - box_h); dist[TOP] = (u8)(b->size_h - 1 - dist[BOTTOM]);
    return true;
}

static void col_error_hang(void) { /* @b4:45CF writes "ERR" to $21D0 and loops for ever; no path leads here with a side that does not count */ }

static void col_report(u8 type)                             /* @b4:44CA */
{
    if (type) col.surface = type;
    if (type == 0) col.floor |= 0x80 >> (probe_n - 1);                              /* stands on something */
    else if (type <= 3) col.floor |= 0x08 >> (probe_n - 1);                         /* at a climbable front */
    else if (type >= 8 && type <= 0x0C) col.floor2 |= 0x80 >> (probe_n - 1);        /* stands on a special surface */
}

static void move_x(int d) { col.out_x += d; probe_x += d; }
static void move_y(int d) { col.out_y += d; probe_y += d; col.out_z += d; }         /* Y + Z follows: the height stays */
static bool flying(const obj *o) { return (o->on & 0x0F) == 2; }

static void col_snap_ladder(const col_box *b)               /* @b4:43BE */
{
    static const struct { const col_box *box; u16 x; } ladder[4] = {                /* @b4:43EB */
        { &col_box_4F75, 0x020A }, { &col_box_4FC2, 0x030A }, { &col_box_5844, 0x07AE }, { &col_box_5773, 0x0618 } };
    for (int i = 0; i < 4; i++) if (ladder[i].box == b) { col.out_x = ladder[i].x; break; }
    col.out_y += col_lookahead[move_dir][1]; col.out_z += col_lookahead[move_dir][1];
}

static void col_push_y_down(const obj *o, const col_box *b)  /* @b4:4363 out through the front */
{
    u8 d = dist[FRONT], type = b->form_type & 0x0F;
    if (d == 0xFF) col_error_hang();
    if (b == &col_box_5773 && flying(o)) return;
    if (type >= 1 && type <= 3) {
        n_climb++; col_report(type); col_snap_ladder(b);
        if (b == &col_box_5773) col.surface = 0x0F;         /* tells the player code which ladder it is ($8DC2) */
    } else { n_side++; col.blocked = 2; d++; }              /* one pixel clear */
    move_y(-(int)d);
}

static void col_push_nearest(const obj *o, const col_box *b)        /* @b4:4343 ties: left, front, right, back */
{
    int s = LEFT;
    if (dist[s] > dist[FRONT]) s = FRONT;
    if (dist[s] > dist[RIGHT]) s = RIGHT;
    if (dist[s] > dist[BACK]) s = BACK;
    if (s == FRONT) { col_push_y_down(o, b); return; }
    if (dist[s] == 0xFF) col_error_hang();
    if (s == BACK && b == &col_box_57CB && flying(o)) return;       /* passed in a jump */
    n_side++;
    if (s == LEFT)  { move_x(-(dist[LEFT] + 1)); col.blocked = 1; } /* @b4:4406 */
    if (s == RIGHT) { move_x(dist[RIGHT] + 1);   col.blocked = 4; } /* @b4:4470 */
    if (s == BACK)  { move_y(dist[BACK] + 1);    col.blocked = 8; } /* @b4:442F */
}   /* the last contact wins: col.blocked is written, not ORed */

static void col_respond(const obj *o, const col_box *b)     /* @b4:4251 */
{
    u8 type = b->form_type & 0x0F; bool top = true;
    for (int i = 0; i < 6; i++) if (!(b->sides >> i & 1)) dist[i] = 0xFF;
    if (type >= 4 && type <= 7) {                           /* zone: only reported */
        u8 t = title_colour & 0xC1;
        if (type == 7 && (t == 0 || t == 0xC1)) return;     /* trap door closed. $0AF8 is also lift_enemies + 3 of mission 2: a leftover opens it */
        col.surface = type; return;
    }
    for (int i = 1; i < 6 && dist[TOP]; i++) if (dist[TOP] > dist[i]) { top = false; break; }
    if (top) {
        col.out_z += dist[TOP]; probe_h += dist[TOP];       /* onto the top; 0 = stands on it already */
        if (o->cond & 0x40) { col.out_x += col_lookahead[move_dir][0]; probe_x += col_lookahead[move_dir][0]; }     /* landing */
        col_report(type < 4 ? 0 : type); n_top++;
        return;
    }
    if (type == 0x0F) {                                     /* @b4:449A stepped over the upper edge of a ladder: back 1, down 1 */
        if (dist[BACK] == 0xFF) col_error_hang();
        n_ramp++; move_y(1); col.out_z--; probe_h--; return;
    }
    if (type == 0x0E && o->type >= 2) return;               /* stops players only; not used by any box */
    if (type == 0x0D && o->type >= 2 && (u16)probe_y < 0x48 && (move_dir == 3 || move_dir == 7)) return;
    col_push_nearest(o, b);
}   /* @b4:430E-4316 and the table at @b4:4317: an older version with one reaction per direction, unreachable */

static void col_test_map(const obj *o)                      /* @b4:40AF */
{
    for (probe_n = 1; probe_n < 5; probe_n++) {
        if (!col_get_probe()) continue;
        u16 list = col_find_list();
        if (!list) return;                                  /* also gives up the probes that are left */
        do {                                                /* a list has at least one box */
            const col_box *b = (const col_box *)rom(WORD(list));
            box_x = b->x; box_y = b->y; box_h = b->v - b->y; slant(b);              /* @b4:41A7 */
            if (col_inside_box(b)) col_respond(o, b);
            list += 2;
        } while (WORD(list) != 0xFFFF);
    }
}

static void col_test_item(const obj *o, const obj *it, const col_box *b)            /* @b4:4546 */
{
    for (probe_n = 1; probe_n < 5; probe_n++) {
        if (!col_get_probe()) continue;
        box_x = it->x + b->x; box_y = it->y + b->y; box_h = it->z + b->v; slant(b); /* @b4:4565; here +4 is a plain height */
        if (col_inside_box(b)) col_respond(o, b);
    }
}

static void col_test_items(const obj *o)                    /* @b4:4507 */
{
    for (int i = 0; i < 16; i++) {
        const obj *it = ITEM(i);
        if (!(it->on & 0x80)) continue;
        if (it->kind == 1) col_test_item(o, it, &col_item1_box);                    /* lift: -12, -28, -16; 72 x 26 x 16, only the top */
        if (it->kind == 4 && !(it->state & 0x7F)) col_test_item(o, it, &col_item4_box);     /* standing crate: 24 x 16 x 24 */
    }
}

void col_map_check(obj *o)                                  /* @b4:4000 */
{
    col.surface = col.blocked = col.floor2 = col.floor = 0; n_ramp = n_top = n_side = n_climb = 0;
    col.old_z += col.old_y; col.new_z += col.new_y;         /* Y + Z from here on */
    if (col.facing) for (int i = 0; i < 4; i++) col.probe[i][0] = -col.probe[i][0];
    col_get_move_dir();
    col.out_x = col.new_x + 2; col.out_y = col.new_y + 6; col.out_z = col.new_z + 6;        /* @b4:4079 bias 2, 6, 0 */
    col_test_map(o);
    col_test_items(o);
    col.out_x -= 2; col.out_y -= 6; col.out_z -= 6;
    col.out_z -= col.out_y;                                 /* back to a height */
}

/* =====================================================================================================================
 * Title letters and animated fires
 * ===================================================================================================================== */
extern const u16 intro_pal[6][16];                          /* @b4:7C1D words 0GRB, dark to bright; both tables $7C05 and $7C11 name these rows */

void intro_palette_load(void)                               /* @b4:7BBE title_colour = step 0-5 */
{
    for (int r = 0; r < 2; r++) for (int i = 0; i < 16; i++) {
        u16 c = intro_pal[title_colour][i]; int a = (r ? 0x70 : 0x10) + i;
        palette[a + 0x200] = (u8)c; palette[a] = (u8)(c >> 4);
    }
}

typedef struct { u8 flags; u16 x, y; u8 timer, step, width; } bg_anim;      /* 8 bytes; b7 used, b6 left edge in reach, b5 right edge in reach */
extern bg_anim bg_anim_recs[2]; extern u8 bg_anim_state;

void bg_anim_update(void)                                   /* @b4:7D9D */
{
    static const u16 pos[2][2] = { { 0x1600, 0x1B0 }, { 0x16F0, 0x1B0 } };          /* @b4:7EA5 */
    static const u16 tiles[3][6] = { { 0x1447,0x1448,0x144D,0x144E,0x1453,0x1454 }, { 0x1449,0x144A,0x144F,0x1450,0x1455,0x1456 },
                                     { 0x144B,0x144C,0x1451,0x1452,0x1457,0x1458 } };
    static const u8 steps[4] = { 0, 1, 2, 1 };
    if (cam_x >= 0x1500 && !(bg_anim_state & 0x80)) {       /* @b4:7DAF; timer and step are 0 from the clearing of the RAM */
        for (int i = 0; i < 2; i++) { bg_anim *r = &bg_anim_recs[i]; r->flags = 0x80; r->x = pos[i][0]; r->y = pos[i][1]; r->width = 0x20; }
        bg_anim_state |= 0x80;
    }
    if (!(bg_anim_state & 0x80)) return;
    for (int i = 0; i < 2; i++) {
        bg_anim *r = &bg_anim_recs[i];
        r->flags &= 0x9F;                                   /* @b4:7DE3 */
        if ((u16)(r->x - cam_x) <= 0x100) r->flags |= 0x40;
        if ((u16)(r->x + r->width) >= cam_x) r->flags |= 0x20;
        if ((r->flags & 0x60) == 0x60 && ++r->timer == 5) { r->timer = 0; if (++r->step == 4) r->step = 0; }        /* @b4:7E14 */
        if (!(frame_count & 1) && (r->flags & 0x40))        /* @b4:7E3B even frames: draw 2 x 3 tiles, top row first */
            for (int t = 0; t < 6; t++) {
                u16 a = far_bg_vram_address(r->x + (t & 1) * 16, r->y + 0x20 - t / 2 * 16), w = tiles[steps[r->step]][t];
                bg_vram[a - 0x3000] = (u8)(w >> 8); bg_vram[a - 0x3000 + 1] = (u8)w;
            }
    }
}

/* =====================================================================================================================
 * Map blocks, bank 2 $4000-$7FFF (00-1F) and bank 3 $4000-$6BFF (20-35): u16 block[16][16], top row first, 256 x 256 pixels.
 * Word: b15 mirror X, b14-b12 colour set, b11 always 0, b10-b0 tile. Block for a world position: b0-fixed ROM $E872-$E8BC.
 * Not transcribed: jump vectors b3:6C00-6C21 and b4:7800-780B, b3:7032 bullet_nop (empty), leftovers of older builds at b4:45E4-47FF,
 * b4:73E7-77FF and b4:7EE5-7FFF, unused title colours b4:7CDD.
 * ===================================================================================================================== */
