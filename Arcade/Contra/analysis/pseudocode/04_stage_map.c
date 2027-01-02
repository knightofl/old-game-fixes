/* Contra, main CPU $BE50-$C9AB: difficulty level, stage set-up, scrolling, rooms of the bases, map drawing, map tests, electric fence.
 * h = monitor horizontal (chip y, grows to the LEFT), v = monitor vertical (chip x, grows DOWN).
 * Tile layers are rings of 32 x 32 tiles; here a position is the index 0-$3FF in the layer (the ROM keeps the address). line = index / 32 runs along h, column = index % 32 along v.
 * Bank selects are left out; the bank of each table stands beside it. */
#include "contra.h"

/* ---- RAM ---- */
extern u8 diff_level, diff_floor, dip_difficulty, dip_difficulty_x2, dsw2_inv, two_players, weapon_bits, player_died;
extern u16 diff_timer, diff_floor_timer;
extern u8 stage6_sect1_done, stage6_sect2_done, stage6_sect3_done, stage6_at_6fe, stage6_at_10fe, ending_step;
extern u8 bg_repeats, map_a_bank, map_src_bank, stage_clear, scroll_done, auto_scroll, fight_lock, boss_dead, kill_all_enemies, spawn_list_pos, spawn_row_new, maze_boss_new, maze_room_new, still_stage_new;
extern const u16 *map_a_ptr, *map_b_ptr;            /* strip numbers, or 64 block numbers (still stages) */
extern const u8 *maze_cell;                         /* the same variable as map_a_ptr: in the bases the current cell */
extern u16 stage_length, map_next_row, map_next_col, bg_next_row, bg_next_col, bg_scroll_x_dist, bg_scroll_y_dist;
extern u16 scroll_x_want, scroll_y_want, bg_scroll_x_want, bg_scroll_y_want;        /* 8.8 */
extern u8 scroll_x_next, scroll_y_next, bg_scroll_x_next, bg_scroll_y_next, scroll_x_prev, scroll_y_prev;
extern u8 k1_scroll_x, k1_scroll_y, k2_scroll_x, k2_scroll_y;                       /* chip registers */
extern s8 bg_scroll_dx, bg_scroll_dy, script_event; /* script_event: here only the direction of the movement */
extern u8 maze_walk, maze_dir, maze_byte_e2, maze_view, corridor_type5_done;
extern u8 core_active, core_state, core_anim_time, core_unused; extern const u16 *core_anim_ptr;
extern u8 color_anim_tab[64][3];                    /* 3B80: palette animations, byte 0 = timer, 0 = off */
extern obj *group1_rec, *group2_rec;                /* X = $1930, $1978: 3 parts each */
#define WEAPON(p) ((p)->f5)
#define STATUS_PART(o, n) F(o, -0x10 + 0x18 * (n))
#define HI(w) (((u8 *)&(w))[0])                     /* high byte (big endian): in the bases the cell column / row */

typedef struct { u8 colour[0x400], tile[0x400]; } layer;
extern layer chip1, chip2;                          /* $2000/$2400 and $4000/$4400 */
extern u8 type_map[0x400];                          /* $4800: type of each tile of map A. 0 free, 1 and 6 ground, 2 water, 3 wall ... (users in the player code) */

/* ---- map data ---- */
extern const u16 map_strips[0x100][8];              /* b1:6000 strip = 8 block numbers across the picture, 32 pixels long */
extern const u8 block_tiles[0x44F][16];             /* b3:6000 (000-1FF), b4:6000 (200-3FF), b5:6000 (400-44E): 4 lines of 4 tiles */
extern const u8 block_colours[0x450];               /* b5:64F0 */
extern const u8 block_types[0x450][8];              /* b8:6000 (000-3FF), b9:6000 (400-44F): 4 lines of 4 nibbles, high nibble first */
extern const u8 maze_rooms[0x23][24];               /* b9:6280: 24 line numbers */
extern const u8 room_lines[0xF1][20], room_line_colours[0xF0];      /* b7:6000, b7:72D4 */
extern const u16 maze_wall_blocks[64], core_wall_pictures[7][5];    /* b9:65C8, b9:6648 */
extern const u16 core_room_cycles_list[]; extern const u8 core_room_sprites_1[], core_room_sprites_2[];
extern const u16 *const stage_map_a_ptrs[8], *const stage_map_b_ptrs[8];
extern const u8 stage_map_a_banks[8];               /* 5 9 5 5 9 5 5 5 */
static const u16 diff_step_times[4] = { 3000, 2700, 2400, 2100 }, diff_floor_times[4] = { 6000, 5400, 4800, 4200 };
static const u8 stage_type_by_stage[8] = { 3, 5, 0, 1, 5, 0, 3, 2 };
static const u8 stage_variants[8] = { 0, 0, 0, 0, 1, 1, 1, 0 }, stage_bg_repeats[8] = { 1, 0, 0, 1, 0, 0, 0, 0 };
static const u16 stage_lengths[8] = { 0x654, 0, 0, 0x4EE, 0, 0, 0x17DE, 0x5FF };    /* second word of each entry; the first is 0 and never read */
extern const u8 enemy_replacements[0x43];           /* FB36: by enemy type, b7 = chip 2, b0-6 = record of map_replacements */
typedef struct { u8 h, v, rows, cols; const u16 *blocks; } replacement;
extern const replacement map_replacements[12];      /* FC94; blocks column by column, bank 5 or fixed */

/* ---- other ranges ---- */
extern void color_events(void), color_anim_step(void), stage_color_anim(void), color_anim_start(const u16 *list, u8 n), enemy_update(void), stage_enemy_list_init(void);
extern void base_map_draw(void), base_map_marker_place(void), base_timer_start(void), base_timer_tick(void), script_set(obj *o, const u8 *script);

static void stage_type_run(void), map_draw_row(layer *l, u16 dest, const u16 *strip, u8 sub), maze_draw_room(u8 room), core_anim_step(void), maze_draw_walls(void);

/* ============================================================ running difficulty */
static void difficulty_init(void)   /* @BE50 start of a game */
{
    stage6_sect1_done = stage6_sect2_done = stage6_sect3_done = stage6_at_6fe = stage6_at_10fe = 0;
    ending_step = 0;
    dip_difficulty = dsw2_inv >> 5 & 3;                         /* 0 easy ... 3 hardest */
    diff_level = diff_floor = dip_difficulty * 2;
    dip_difficulty_x2 = dip_difficulty * 2;
    diff_timer = diff_step_times[dip_difficulty];
    diff_floor_timer = diff_floor_times[dip_difficulty];
}

static void difficulty_update(void)   /* @BE90 every frame of play */
{
    two_players = (players_active & 3) == 3;
    u8 w = 0;
    if (player1.status & 0x80) w |= WEAPON(&player1);
    if (player2.status & 0x80) w |= WEAPON(&player2);
    weapon_bits = w & 0xFE;                                     /* b0 = the first gun does not count */

    if (--diff_timer == 0) {                                    /* @BEB7 */
        if (diff_level != 15) diff_level++;
        diff_timer = diff_step_times[dip_difficulty];
    }
    if (--diff_floor_timer == 0) {                              /* @BED4 */
        if (diff_floor != 15) diff_floor++;
        diff_floor_timer = diff_floor_times[dip_difficulty];
    }
    if (player_died) {                                          /* @BEEE a life was lost in this frame */
        u8 down = two_players ? 1 : 2;
        u8 level = diff_level >= down ? diff_level - down : 0;
        diff_level = level < diff_floor ? diff_floor : level;
    }
}

/* ============================================================ stage set-up */
static void stage_init_vars(void)   /* @BF10 */
{
    stage_type = stage_type_by_stage[stage];
    stage_variant = stage_variants[stage];
    bg_repeats = stage_bg_repeats[stage];
    map_a_ptr = stage_map_a_ptrs[stage]; map_b_ptr = stage_map_b_ptrs[stage];
    map_a_bank = stage_map_a_banks[stage];
    scroll_y_dist = map_next_row = scroll_x_dist = map_next_col = 0;
    bg_scroll_y_dist = bg_next_row = bg_scroll_x_dist = bg_next_col = 0;
    stage_clear = scroll_done = auto_scroll = fight_lock = 0;
    boss_dead = kill_all_enemies = 0;
    stage_step = 0;
    spawn_list_pos = 0;
    maze_boss_new = still_stage_new = 0;
}

static void scroll_distance_reset(void)   /* @C274 positions, not the distances */
{
    scroll_x_want = scroll_y_want = bg_scroll_x_want = bg_scroll_y_want = 0;
    scroll_x_next = scroll_y_next = bg_scroll_x_next = bg_scroll_y_next = 0;
    k1_scroll_x = k1_scroll_y = k2_scroll_x = k2_scroll_y = scroll_x_prev = scroll_y_prev = 0;
    scroll_dx = scroll_dy = bg_scroll_dx = bg_scroll_dy = 0;
}

/* first_draw_ptrs F280, by stage type - 1 */
static const struct first_draw { s8 dx, dy; u16 *dist_a, *dist_b; u8 *scroll_a, *scroll_b; s8 step; } first_draw[4] = {
    { -1, 0, &scroll_x_dist, &bg_scroll_x_dist, &scroll_x_next, &bg_scroll_x_next, -8 },
    {  1, 0, &scroll_x_dist, &bg_scroll_x_dist, &scroll_x_next, &bg_scroll_x_next,  8 },
    { 0, -1, &scroll_y_dist, &bg_scroll_y_dist, &scroll_y_next, &bg_scroll_y_next, -8 },
    { 0,  1, &scroll_y_dist, &bg_scroll_y_dist, &scroll_y_next, &bg_scroll_y_next,  8 },
};
static void stage_draw_first(void)   /* @BF83 draws the first picture by 32 pretended scroll steps of 8 pixels; play starts at distance 256 */
{
    const struct first_draw *f = &first_draw[stage_type - 1];
    scroll_dx = bg_scroll_dx = f->dx;
    scroll_dy = bg_scroll_dy = f->dy;
    stage_type_run();                                           /* stage_step 0: init only */
    for (u8 n = 32; n; n--) {
        stage_type_run();                                       /* draws the row or column that is due */
        *f->dist_a += 8; *f->dist_b += 8;
        *f->scroll_a += f->step; *f->scroll_b += f->step;
    }
}

static void stage_start(void)   /* @BF73 */
{
    stage_init_vars();
    scroll_distance_reset();
    if (stage_type != 0 && stage_type != 5) stage_draw_first(); /* still pictures and rooms are drawn by their handlers */
}

/* ============================================================ one frame */
static u16 scroll_one(u8 *shown, u8 *next, u8 *prev, u16 want, s8 *move)    /* C001-C00D and its three copies; returns the pixels moved */
{
    if (prev) *prev = *shown;                                   /* only chip 1 keeps the old value */
    *shown = *next;                                             /* what was drawn in the last frame is shown now */
    *next = PX(want);
    *move = (s8)(*next - *shown);
    return (u8)(*move < 0 ? -*move : *move);                    /* -128 would count as $FF80 (SEX); speeds are a few pixels */
}
static void stage_scroll(void)   /* @BFD5 */
{
    color_events();                                             /* palette and music at fixed distances */
    color_anim_step();
    scroll_dx = scroll_dy = bg_scroll_dx = bg_scroll_dy = 0;
    if (!scroll_done) {
        scroll_x_dist += scroll_one(&k1_scroll_x, &scroll_x_next, &scroll_x_prev, scroll_x_want, &scroll_dx);       /* the distance counts up in both directions */
        scroll_y_dist += scroll_one(&k1_scroll_y, &scroll_y_next, &scroll_y_prev, scroll_y_want, &scroll_dy);
        bg_scroll_x_dist += scroll_one(&k2_scroll_x, &bg_scroll_x_next, NULL, bg_scroll_x_want, &bg_scroll_dx);
        bg_scroll_y_dist += scroll_one(&k2_scroll_y, &bg_scroll_y_next, NULL, bg_scroll_y_want, &bg_scroll_dy);
    }
    stage_type_run();
}
static void stage_frame(void)   /* @BFCD */
{
    stage_scroll();
    difficulty_update();
    enemy_update();
}

/* ============================================================ map lookup and drawing */
/* Finds the strip for a distance. sub = which of its four 8 pixel lines; when the scroll value goes down the strip is entered from its far side. */
static const u16 *map_find_strip(const u16 *map, u16 distance, u8 *sub)   /* @C344 */
{
    u16 strip = map[distance >> 5];
    u8 low = (u8)distance;
    if (script_event < 0) low = ~low;
    *sub = (low & 0x1F) >> 3;
    return map_strips[strip];                                   /* @C366 strips from 200 on would come from bank 2; no map has them */
}
static const u16 *map_a_find_strip(u16 distance, u8 *sub) { return map_find_strip(map_a_ptr, distance, sub); }   /* @C336 */
static const u16 *map_b_find_strip(u16 distance, u8 *sub) { return map_find_strip(map_b_ptr, distance, sub); }   /* @C329 */

static u8 block_type(u16 block, u8 line, u8 column)             /* nibble of block_types */
{
    u8 two = block_types[block][line * 2 + column / 2];
    return column & 1 ? two & 0x0F : two >> 4;
}

static void map_draw_col_chip1(layer *l, u16 dest, const u16 *strip, u8 sub)   /* @C392; entry C38D for chip 2 */
{
    u16 pos = dest;
    for (u8 b = 0; b < 8; b++)
        for (u8 line = 0; line < 4; line++) {
            l->colour[pos] = block_colours[strip[b]];
            l->tile[pos] = block_tiles[strip[b]][line * 4 + sub];
            pos += 32; if (pos >= 0x400) pos -= 0x400;
        }
    if (l == &chip1)                                            /* @C411 for chip 2 the same writes go to $6800-$6BFF = ROM, without effect */
        for (u8 i = 0; i < 32; i++) type_map[dest + i * 32] = block_type(strip[i / 4], i & 3, sub);
}
static void map_draw_row(layer *l, u16 dest, const u16 *strip, u8 sub)   /* @C465 */
{
    for (u8 i = 0; i < 32; i++) {
        u16 block = strip[i / 4];
        l->colour[dest + i] = block_colours[block];
        l->tile[dest + i] = block_tiles[block][sub * 4 + (i & 3)];
        if (l == &chip1) type_map[dest + i] = block_type(block, sub, i & 3);        /* @C4D4 chip 2: ROM */
    }
}

/* tile RAM position of the line that comes into view */
static u16 dest_col(s8 move, u8 next)                           /* C522-C53A */
{
    u8 col = (move < 0 ? 31 : 30) + ((u8)(next + 7) >> 3);
    return col >= 32 ? col - 32 : col;
}
static u16 dest_row(s8 move, u8 next)                           /* C560-C57D */
{
    u16 pos = (move < 0 ? 1 : 30) * 32 + ((u8)(next + 7) & 0xF8) * 4;
    return pos >= 0x400 ? pos - 0x400 : pos;
}
static u16 map_a_dest_col(void) { return dest_col(scroll_dx, scroll_x_next); }          /* @C51F */
static u16 map_b_dest_col(void) { return dest_col(bg_scroll_dx, bg_scroll_x_next); }    /* @C53D */
static u16 map_a_dest_row(void) { return dest_row(scroll_dy, scroll_y_next); }          /* @C55D */
static u16 map_b_dest_row(void) { return dest_row(bg_scroll_dy, bg_scroll_y_next); }    /* @C580 */

/* Is a line of the background due? Advances its counters; map B of stages 0 and 3 starts again after $300 pixels. */
static bool bg_line_due(u16 *next, u16 *dist)                   /* C0CB-C0F5, C160-C18A */
{
    if (*next > *dist) return false;
    *next += 8;
    if (bg_repeats && *next >= 0x308) { *next -= 0x300; *dist -= 0x300; }
    return true;
}

/* ============================================================ stage types */
static void next_game_step(void) { game_step = 5; sub_step = 0; }                       /* the stage is over */

static void stage_wait_clear(void)   /* @C108 */
{
    if (stage_clear) next_game_step();
}
static void stage_scroll_end(void)   /* @C102 */
{
    auto_scroll = 0;
    scroll_done++;                                              /* from now on stage_scroll moves nothing */
    stage_step++;
    stage_wait_clear();
}

/* 64 block numbers, 8 columns of 8, first word top left, then downwards */
static const u16 *block_column_draw(layer *l, u16 pos, const u16 *blocks, u8 rows)   /* @C63F */
{
    for (; rows; rows--, blocks++)
        for (u8 line = 0; line < 4; line++, pos += 32)
            for (u8 c = 0; c < 4; c++) {
                l->tile[pos + c] = block_tiles[*blocks][line * 4 + c];
                l->colour[pos + c] = block_colours[*blocks];
            }
    return blocks;
}
static void block_screen_draw(layer *l, const u16 *blocks)   /* @C637 */
{
    for (u8 col = 0; col < 8; col++) blocks = block_column_draw(l, col * 4, blocks, 8);
}
static void still_draw_types(void)   /* @C6C4 */
{
    for (u8 col = 0; col < 32; col++)
        for (u8 line = 0; line < 32; line++)
            type_map[line * 32 + col] = block_type(map_a_ptr[(col / 4) * 8 + line / 4], line & 3, col & 3);
}
static void still_draw_map_a(void)   /* @C628 */
{
    block_screen_draw(&chip2, map_a_ptr);
    still_draw_types();
}
static void still_draw_map_b(void) { block_screen_draw(&chip1, map_b_ptr); }    /* @C61B */
static void maze_draw_walls(void) { block_screen_draw(&chip1, maze_wall_blocks); }   /* @C5F9 */

static void stage_run_still(void)   /* @C065 type 0: stages 2 and 5 */
{
    if (stage_step == 0) {
        stage_color_anim();
        stage_step++;
        still_stage_new++;                                      /* the enemies are placed (CD42) */
        still_draw_map_b();
        still_draw_map_a();
    } else if (stage_clear) next_game_step();
}

static void stage_run_scroll_x(void)   /* @C082 type 1 (stage 3, scroll goes down), 2 (stage 7, up) */
{
    u8 sub;
    if (stage_step == 0) { stage_color_anim(); stage_length = stage_lengths[stage]; stage_step++; return; }
    if (stage_step != 1) { stage_wait_clear(); return; }
    if (scroll_x_dist >= stage_length) { stage_scroll_end(); return; }          /* @C09B */
    if (scroll_dx) {
        script_event = scroll_dx;
        if (map_next_col <= scroll_x_dist) {
            map_next_col += 8;
            const u16 *strip = map_a_find_strip(scroll_x_dist, &sub);
            map_draw_col_chip1(&chip1, map_a_dest_col(), strip, sub);
            spawn_row_new = 1;                                  /* BC40 looks for ground at the borders */
        }
    }
    if (bg_scroll_dx) {                                         /* @C0C4 */
        script_event = bg_scroll_dx;
        if (bg_line_due(&bg_next_col, &bg_scroll_x_dist)) {
            const u16 *strip = map_b_find_strip(bg_scroll_x_dist, &sub);
            map_draw_col_chip1(&chip2, map_b_dest_col(), strip, sub);
        }
    }
}

static void stage_run_scroll_y(void)   /* @C11C type 3 (stages 0 and 6, scroll goes down), 4 (no stage) */
{
    u8 sub;
    if (stage_step == 0) { stage_color_anim(); stage_length = stage_lengths[stage]; stage_step++; return; }
    if (stage_step != 1) { stage_wait_clear(); return; }
    if (scroll_y_dist >= stage_length) { stage_scroll_end(); return; }          /* @C135 */
    if (scroll_dy) {
        script_event = scroll_dy;
        if (map_next_row <= scroll_y_dist) {
            map_next_row += 8;
            const u16 *strip = map_a_find_strip(scroll_y_dist, &sub);
            map_draw_row(&chip1, map_a_dest_row(), strip, sub);
        }
    }
    if (bg_scroll_dy) {                                         /* @C159 */
        script_event = bg_scroll_dy;
        if (bg_line_due(&bg_next_row, &bg_scroll_y_dist)) {
            const u16 *strip = map_b_find_strip(bg_scroll_y_dist, &sub);
            map_draw_row(&chip2, map_b_dest_row(), strip, sub);
        }
    }
}

/* ============================================================ type 5, the bases: 11 x 16 cells of 4 bytes, byte = what is seen in direction 0-3 (x-1, x+1, y+1, y-1).
 * b7 = room with a core, b0-5 = picture; below 3 = closed ahead: 0 no room, 1 corner with the way out on the right, 2 on the left. Plans: docs/mazes.md */
static const s8 maze_cell_steps[4] = { -64, 64, 4, -4 };
static const s8 maze_row_col_steps[4][2] = { { 0, -1 }, { 0, 1 }, { 1, 0 }, { -1, 0 } };
static const u8 maze_start_cells[3][2] = { { 0, 10 }, { 0, 10 }, { 0, 10 } };           /* row, column; third entry unused */
static const u8 maze_start_dirs[3] = { 0, 2, 0 };

static void maze_draw_room(u8 room)   /* @C2A3 20 x 24 tiles at line 4, column 10 of chip 2 */
{
    if (boss_dead) return;                                      /* the last picture stays */
    maze_view = room & 0x3F;
    for (u8 line = 0; line < 24; line++) {
        u8 n = maze_rooms[maze_view][line];
        for (u8 c = 0; c < 20; c++) {
            chip2.colour[0x8A + line * 32 + c] = room_line_colours[n];
            chip2.tile[0x8A + line * 32 + c] = room_lines[n][c];
        }
    }
    if (!(room & 0x80)) {                                       /* @C30A no core: no fence */
        for (u8 i = 0; i < 3; i++) STATUS_PART(group1_rec, i) = STATUS_PART(group2_rec, i) = 0;
        return;
    }
    fight_lock++;                                               /* @C31D no way ahead until the core is destroyed */
    core_active++;
    maze_boss_new++;                                            /* CDEC places the enemies of the room */
    core_state = 0;
}

static bool maze_dir_blocked(u8 dir) { return maze_cell[dir] < 3; }     /* @C1F7 */

static void maze_go_forward(u8 dir)   /* @C22F */
{
    HI(scroll_y_dist) += maze_row_col_steps[dir][0];
    HI(scroll_x_dist) += maze_row_col_steps[dir][1];
    maze_cell += maze_cell_steps[dir];
    maze_draw_room(maze_cell[dir]);
    base_map_marker_place();
}

/* the fence: two flashes across the floor between boxes at the side walls */
static void core_state_start(void)   /* @C8D0 */
{
    core_anim_ptr = core_wall_pictures[0];
    core_anim_time = 1;
    core_anim_step();
    core_state++;
    core_unused = 0xFF;
    color_anim_start(core_room_cycles_list, 5);
    for (u8 i = 0; i < 3; i++) STATUS_PART(group1_rec, i) = STATUS_PART(group2_rec, i) = 0x81;
    F(group1_rec, -0x0C) = 0xA8; F(group1_rec, -0x0A) = 0x84;
    F(group2_rec, -0x0C) = 0x38; F(group2_rec, -0x0A) = 0x84;
    script_set(group1_rec, core_room_sprites_2);
    script_set(group2_rec, core_room_sprites_1);
}
static void core_anim_step(void)   /* @C976 */
{
    if (--core_anim_time == 0) return;                          /* @C979 original bug: inverted. Meant: draw only at 0, every 16 frames; as it is, every frame */
    block_column_draw(&chip1, 0xD6, core_anim_ptr, 5);          /* line 6, column 22 */
    core_anim_ptr += 5;
    if (core_anim_ptr >= core_wall_pictures[0] + 7 * 5) core_anim_ptr = core_wall_pictures[0];
    core_anim_time = 16;
}
static void core_state_stop(void)   /* @C924 */
{
    extern const u8 core_cycle_colour[5];                       /* first bytes of the 5 palette cycles, bB:6352 6369 6380 6397 63AE */
    for (u8 i = 0; i < 5; i++) color_anim_tab[core_cycle_colour[i]][0] = 0;
    core_state++;
    maze_draw_walls();
}
static void core_update(void)   /* @C8C1 */
{
    if (!core_active) return;
    switch (core_state) {
    case 0: core_state_start(); break;
    case 1: core_anim_step(); break;                            /* @C921 */
    case 2: core_state_stop(); break;                           /* set at D1B0 when the core (type $10 or $11) is gone */
    case 3: core_active = kill_all_enemies = fight_lock = corridor_type5_done = 0; break;       /* @C96A */
    }
}

static void stage_run_maze(void)   /* @C197 */
{
    maze_room_new = 0;                                          /* one frame pulse */
    switch (stage_step) {
    case 0:                                                     /* @C1A2 */
        stage_color_anim();
        maze_byte_e2 = maze_walk = 0;
        scroll_distance_reset();
        HI(scroll_y_dist) = maze_start_cells[stage_variant][0];
        HI(scroll_x_dist) = maze_start_cells[stage_variant][1];
        maze_dir = maze_start_dirs[stage_variant];
        maze_draw_walls();
        stage_step++;
        break;
    case 1:                                                     /* @C1C8 */
        maze_cell += (HI(scroll_x_dist) * 16 + HI(scroll_y_dist)) * 4;
        maze_draw_room(maze_cell[maze_dir]);
        base_map_draw();
        base_timer_start();
        stage_step++;
        break;
    case 2:                                                     /* @C207 */
        base_timer_tick();
        core_update();
        if (boss_dead) { stage_step++; break; }
        if (!maze_walk) break;                                  /* set by b6:6129 24 frames after a player took a way out; maze_dir is then already the new direction */
        maze_walk = 0;
        maze_room_new++;                                        /* the enemies of the old room go */
        if (maze_cell[maze_dir] == 4) { stage_step++; break; }  /* @C22B never: no cell holds 4 */
        maze_go_forward(maze_dir);
        break;
    case 3:                                                     /* @C25E the players walk 4 rooms on; only the marker of the plan moves */
        if (stage_clear) { next_game_step(); break; }
        if (maze_walk) { maze_walk = 0; maze_go_forward(maze_dir); }
        break;
    }
}

static void stage_type_run(void)   /* @C05B table stage_run_table F2B4 */
{
    switch (stage_type) {
    case 0: stage_run_still(); break;
    case 1: case 2: stage_run_scroll_x(); break;
    case 3: case 4: stage_run_scroll_y(); break;
    case 5: stage_run_maze(); break;
    }
}

/* ============================================================ map tests */
static u16 map_cell_pos(u8 h, u8 v)                             /* the handlers of map_cell_table F2DD */
{
    switch (stage_type) {
    case 1: case 2: v += scroll_x_next; break;                  /* @C5C8 8 bit wrap = ring of 32 columns */
    case 3: case 4: h += scroll_y_next; break;                  /* @C5DF */
    case 5: return 0;                                           /* @C5F8 no lookup: the ROM returns h unchanged as "type"; never called in a base */
    }
    return (h & 0xF8) * 4 + (v >> 3);
}
static u8 map_type_at(u8 h, u8 v)   /* @C5A5 the caller has added +$10 and +$20 or so for the feet, the side ... */
{
    return type_map[map_cell_pos(h, v)];
}

/* ============================================================ replacing blocks */
static u16 ring_right(u16 pos) { pos++; return pos & 0x1F ? pos : pos - 32; }
static u16 ring_down(u16 pos)  { pos += 32; return pos >= 0x400 ? pos - 0x400 : pos; }

static void map_replace_blocks(obj *e)   /* @C72D destroyed gun, opened wall ...: tiles, colours and types */
{
    u8 index = enemy_replacements[e->type];
    const replacement *r = &map_replacements[index & 0x7F];
    layer *l = index & 0x80 ? &chip2 : &chip1;
    u16 column = map_cell_pos((u8)(r->h + PX(e->h)), (u8)(r->v + PX(e->v)));
    const u16 *block = r->blocks;
    for (u8 c = 0; c < r->cols; c++) {
        u16 line_pos = column;
        for (u8 b = 0; b < r->rows; b++, block++)
            for (u8 line = 0; line < 4; line++) {
                u16 pos = line_pos;
                for (u8 t = 0; t < 4; t++) {
                    l->tile[pos] = block_tiles[*block][line * 4 + t];
                    l->colour[pos] = block_colours[*block];
                    type_map[pos] = block_type(*block, line, t);        /* @C810 a second pass in the ROM; for both layers the same type map */
                    pos = ring_right(pos);
                }
                line_pos = ring_down(line_pos);
            }
        column += 4;
        if ((column & 0x1F) < 4) column -= 32;                  /* @C803 */
    }
}

/* Without a caller: C114 stage_skip_unused (next stage without clearing the screen), C606 block_screen_unused. */
