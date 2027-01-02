/* Colour cycles, base map and countdown, finale, enemy placement and the helpers of all enemy types.  Fixed ROM C9AC-D598 (color_anim.asm, enemy_common.asm)
 * h = monitor horizontal (0 = right edge, grows to the left), v = monitor vertical (grows down). The playfield shows v 0-$EF, the 40 pixel rows above it hold the score. */
#include "contra.h"

/* ---- enemy record: 38 slots of $18 bytes, an enemy owns 2-9 neighbours. With layout 0 the second slot is no sprite, its bytes (+8 ... +$1F) are the variables */
#define F2_PLAYER2 0x02         /* +2: target / hit by player 2 */
#define F2_NO_SCORE 0x04
#define F2_NO_SOUND 0x08
#define F2_ARMOURED 0x10
#define CENTRE_H(o) F(o, 0x09)  /* 8 bit centre for collisions: wraps, see enemy_finish */
#define CENTRE_V(o) F(o, 0x0A)
#define TOUCH(o)    F(o, 0x0D)  /* half size for contact with a player (platforms: half length), 0 = harmless */
#define SHOOT(o)    F(o, 0x0F)  /* half size for player shots (platforms: half height), 0 = shots pass */
#define ACC_H(o)    W(o, 0x06)  /* also position in a spawn or motion script */
#define ACC_V(o)    W(o, 0x12)
#define TIMER(o)    F(o, 0x15)
#define VARIANT(o)  F(o, 0x16)
#define WANT_DIR(o) F(o, 0x18)
#define HITS(o)     F(o, 0x1A)
#define WAIT(o)     F(o, 0x1D)
#define TARGET(o)   W(o, 0x1E)  /* record of the target player, or a speed limit */
#define NEXT(o)     ((obj *)((u8 *)(o) + 0x18))
#define H9(o)       ((u16)(((o)->sub & 1) << 8 | PX((o)->h)))
#define V9(o)       ((u16)(((o)->flags & 1) << 8 | PX((o)->v)))

/* ---- from other ranges */
extern u8 script_event;                         /* $10A1: result of the script just stepped: 0 nothing, b7 usually end, other values = marker */
extern u8 kill_all_enemies, type34_dying, boss_dead, spawning_off, core_state, fight_lock, stage_time, stage_palette, continue_count, player_died;
extern u8 maze_boss_new, still_stage_new, maze_room_new;
extern u8 *rom_ptr(u16 address);                /* address in the bank that is selected */
extern u16 rom_word(const u8 *p);               /* big endian word */
extern void bank_select(u8 bank);               /* $7000 */
extern void map_replace_blocks(obj *e), foes_kill_all(void), shots_clear(void), cshots_blow_up(void), palette_load_nr(u8 nr), palette_load(const u8 *const *const *list, u8 a);
extern void stage_start(void), stage_frame(void);
extern void set_sizes_hp(obj *e, const u8 *three);          /* @E3F3: TOUCH, SHOOT, HITS from 3 bytes; step + 1 */
extern obj *group_part(int i);                  /* the 6 records X = $1930-$19A8 of the base core */
/* bank B, bodies of the stubs below */
extern void en_free_if_outside(obj *e), en_free(obj *e), en_follow_scroll(obj *e), en_move(obj *e), en_direction_to_target(obj *e), en_move_script(obj *e), en_speed_to_target(obj *e);
extern bool en_in_range(obj *e, const u16 window[4]);

/* ============================================================ palette animations: 64 channels, one for each colour of the shown palette bank of both chips */
struct color_channel { u8 frames; const u8 *next; };        /* 3 bytes at $3B80 */
extern struct color_channel color_anim_tab[64];
extern u8 shadow_k1_ctrl6, shadow_k2_ctrl6, K1_CTRL6, K2_CTRL6;
extern u8 *const color_anim_palettes[4];                    /* $0C00, $0C40, $0C80, $0CC0: 32 colours each, low byte first */

static u8 *shown_palette(int chip) { return color_anim_palettes[(chip ? shadow_k2_ctrl6 : shadow_k1_ctrl6) >> 4 & 3]; }

/* list: count pointers (bank B). Animation: channel (b5 chip, b0-4 colour), then entries of frames, colour word; 0, flags, pointer to the next entry */
static void color_anim_start(const u16 *list, u8 count)   /* @C9AC */
{
    bank_select(0x0B);
    do {
        const u8 *a = rom_ptr(*list++);
        u8 *pal = shown_palette((a[0] & 0x20) != 0) + (a[0] & 0x1F) * 2;
        pal[0] = a[3]; pal[1] = a[2];                       /* first colour is shown at once */
        color_anim_tab[a[0]].frames = a[1];
        color_anim_tab[a[0]].next = a + 4;
    } while (--count);
}

static void color_anim_step(void)   /* @CA00 every frame */
{
    bank_select(0x0B);
    script_event = 0;
    struct color_channel *c = color_anim_tab;
    for (int chip = 0; chip < 2; chip++) {
        u8 *pal = shown_palette(chip);
        for (int i = 0; i < 32; i++, c++, pal += 2) {
            if (c->frames == 0 || --c->frames != 0) continue;
            const u8 *s = c->next;
            u8 frames = s[0];
            if (frames == 0) {                              /* end record */
                script_event += s[1];                       /* @CA3A no script has flags here: never executed */
                s = rom_ptr(rom_word(s + 2));
                frames = s[0];
            }
            if (frames) { pal[0] = s[2]; pal[1] = s[1]; s += 3; }
            c->frames = frames;                             /* 0 again: channel off */
            c->next = s;
        }
    }
}

static void color_anim_stop_all(void)   /* @CA63 */
{
    for (int i = 0; i < 64; i++) color_anim_tab[i].frames = 0;
}

/* ---- palette changes by scroll distance, table F2FD by stage: only stages 3 and 6 have one */
extern u8 stage3_color_done, stage6_at_6fe, stage6_at_10fe, stage6_sect1_done, stage6_sect2_done, stage6_sect3_done, stage6_section;
extern const u16 stage3_late_colors_list[], stage6_end_cycle_list[], stage6_end_fade_in_list[];

static void color_events_stage3(void)   /* @CA7A */
{
    if (!stage3_color_done && scroll_x_dist >= 0x440) { stage3_color_done++; color_anim_start(stage3_late_colors_list, 3); }
}

static void palette_banks_2_3(void)   /* @CAC7 */
{
    K1_CTRL6 = shadow_k1_ctrl6 = (shadow_k1_ctrl6 & 0xCF) | 0x20;
    K2_CTRL6 = shadow_k2_ctrl6 = shadow_k2_ctrl6 | 0x30;
}
static void palette_banks_0_1(void)   /* @CAF4 */
{
    K1_CTRL6 = shadow_k1_ctrl6 = shadow_k1_ctrl6 & 0xCF;
    K2_CTRL6 = shadow_k2_ctrl6 = (shadow_k2_ctrl6 & 0xCF) | 0x10;
}

static void color_events_stage6(void)   /* @CA92 */
{
    u16 d = scroll_y_dist;
    if (!stage6_at_6fe) { if (d >= 0x6FE) stage6_at_6fe++; }            /* two marks that nothing reads */
    else if (!stage6_at_10fe) { if (d >= 0x10FE) stage6_at_10fe++; }

    if (!stage6_sect1_done) {                                           /* @CAB0 */
        if (d < 0x7FE) return;
        stage6_sect1_done++; stage6_section++;
        stage_time = 0;                                                 /* the difficulty counter starts again */
        sound_request(0x43);
        palette_banks_2_3();
    } else if (!stage6_sect2_done) {                                    /* @CADC */
        if (d < 0xCFE) return;
        stage6_sect2_done++; stage6_section++;
        stage_time = 0;
        palette_load_nr(stage_palette + 1);
        palette_banks_0_1();
    } else if (!stage6_sect3_done) {                                    /* @CB09 */
        if (d < 0x11FE) return;
        stage6_sect3_done++; stage6_section++;
        stage_time = 0;
        sound_request(0x48);
        palette_banks_2_3();
        color_anim_start(stage6_end_cycle_list, 1);
        color_anim_start(stage6_end_fade_in_list, 16);
    }
}

static void color_events(void)   /* @CA71 every frame */
{
    if (stage == 3) color_events_stage3();
    else if (stage == 6) color_events_stage6();
}

/* ============================================================ base stages: plan of the maze, marker (type $0F), countdown (type $29) */
extern u8 K2_TILE_A[], K1_TILE_A[];
extern const u8 base_plans[2][0xD0];                        /* bank 7: 26 rows of 8 tiles */
static const u8 base_map_corners[3][2] = { { 0x62, 0x14 }, { 0x62, 0x14 }, { 0x54, 0x1A } };   /* h, v; third one unused */
extern u8 base_timer_min, base_timer_tens, base_timer_ones, base_timer_frames, room_time_up;
static const u8 base_timer_start_times[2][3] = { { 1, 1, 0 }, { 1, 5, 0 } };                    /* 1:10 and 1:50 */
static const u8 base_timer_digit_x[3] = { 0x38, 0x28, 0x20 };
extern const u8 text_time_up[], text_time_up_erase[];
extern const u16 digit_anims[10], map_marker_anims[];
static void enemy_anim_start(obj *e, const u16 *list);
static void enemy_anim_step(obj *e);

static void base_map_marker_place(void)   /* @CB82 the high bytes of the scroll distances are the row and column of the room */
{
    obj *e = enemy(12);                                     /* X = $1AE0 */
    const u8 *corner = base_map_corners[stage_variant];
    e->h = (u16)((u8)((0x0F - (scroll_y_dist >> 8)) * 8 + corner[0]) << 8 | (e->h & 0xFF));
    e->v = (u16)((u8)((scroll_x_dist >> 8) * 4 + corner[1]) << 8 | (e->v & 0xFF));
}

static void base_map_draw(void)   /* @CB33 */
{
    bank_select(7);
    const u8 *plan = base_plans[stage_variant];
    u8 *tile = K2_TILE_A + 0x61;                            /* row 3, column 1 */
    for (int row = 0; row < 26; row++, tile += 0x18)
        for (int i = 0; i < 8; i++, tile++) { tile[-0x400] = 0xA8; *tile = *plan++; }
    obj *e = enemy(12);
    e->status = 3; F(e, 8) = 1;                             /* in use + sprite; second slot = variables */
    e->type = 0x0F; e->kind = 0; e->f5 = 2;
    e->step = 0; e->sub = 0; e->flags = 0;
    base_map_marker_place();
}

static void enemy_0f_map_marker(obj *e)   /* @CBA1 seen: small blinking square on the plan at the upper left, bases only */
{
    if (e->step == 0) { e->step++; enemy_anim_start(e, map_marker_anims); }
    else enemy_anim_step(e);
}

static void base_timer_text(const u8 *text, u8 *tile)   /* @CC60 */
{
    for (; *text != 0x3F; tile -= 0x20) { *tile = *text++ - 0x30; tile[-0x400] = 0; }
}

static void base_timer_set_digit(obj *e, u8 value)   /* @CC4E */
{
    enemy_anim_start(e, &digit_anims[value]);
}
static void base_timer_show(void)   /* @CC38 */
{
    base_timer_set_digit(enemy(0), base_timer_min);
    base_timer_set_digit(enemy(2), base_timer_tens);
    base_timer_set_digit(enemy(4), base_timer_ones);
}

static void base_timer_start(void)   /* @CBB1 */
{
    room_time_up = 0;
    base_timer_text(text_time_up_erase, K1_TILE_A + 0x28C);
    base_timer_min = base_timer_start_times[stage_variant][0];
    base_timer_tens = base_timer_start_times[stage_variant][1];
    base_timer_ones = base_timer_start_times[stage_variant][2];
    base_timer_frames = 60;
    for (int i = 0; i < 3; i++) {
        obj *e = enemy(i * 2);
        e->status = 3; F(e, 8) = 1; e->type = 0x29; e->kind = 0; e->f5 = 2;
        e->step = 0; e->sub = 0; e->flags = 0;
        e->h = (u16)(base_timer_digit_x[i] << 8 | (e->h & 0xFF));
        e->v = (u16)(0x30 << 8 | (e->v & 0xFF));
    }
    base_timer_show();
}

static void base_timer_tick(void)   /* @CC13 every frame */
{
    if (room_time_up || --base_timer_frames) return;
    base_timer_frames = 60;
    u8 tens = base_timer_tens, ones = base_timer_ones;
    if ((s8)--ones < 0) {
        ones = 9;
        if ((s8)--tens < 0) {
            tens = 5;
            if ((s8)--base_timer_min < 0) {                 /* @CC57 below 0:00: the digits keep their last value */
                room_time_up++;
                base_timer_text(text_time_up, K1_TILE_A + 0x28C);
                return;
            }
        }
    }
    base_timer_tens = tens; base_timer_ones = ones;
    base_timer_show();
}

static void enemy_29_timer_digit(obj *e)   /* @CC75 seen: digit of the countdown */
{
    enemy_anim_step(e);
}

/* ---- colour cycles that begin with the stage */
extern const u16 stage0_cycles_list[], base_cycles_list[], stage2_cycles_list[], stage3_cycles_list[], stage5_cycles_list[];
static void stage_color_anim(void)   /* @CC78 */
{
    switch (stage) {
    case 0: color_anim_start(stage0_cycles_list, 8); break;
    case 1: case 4: color_anim_start(base_cycles_list, 1); break;
    case 2: color_anim_start(stage2_cycles_list, 20); break;
    case 3: color_anim_start(stage3_cycles_list, 8); break;
    case 5: color_anim_start(stage5_cycles_list, 4); break;
    }                                                       /* 6, 7: none */
}

/* ============================================================ after the last boss (stage 7 = picture of the ending) */
extern u8 ending_step, finale_timer;
extern u16 scroll_x_want, bg_scroll_x_want;
extern const u8 *const *const palette_set_ending[];

static void finale_redraw(void)   /* @CCB3 */
{
    palette_load(palette_set_ending, 0);
    stage_start();
    cmd_add(0x10, 3);
    ending_step++;
    sound_request(0x49);
}
static void finale_scroll(void)   /* @CCCD half a pixel per frame on both chips */
{
    scroll_x_want += 0x80; bg_scroll_x_want += 0x80;
    stage_frame();
    if (scroll_x_dist >= 0x5DE) { finale_timer = 0x80; ending_step++; }
}
static void finale_wait(void)   /* @CCF1 */
{
    if (--finale_timer == 0) { game_step = 6; sub_step = 0; continue_count = 3; }
}
static void finale_run(void)   /* @CCA9 */
{
    switch (ending_step) { case 1: finale_redraw(); break; case 2: finale_scroll(); break; case 3: finale_wait(); break; }
}

/* ============================================================ placing enemies */
extern u8 spawn_list_pos, spawn_slots;
extern u16 spawn_x, spawn_y;                                /* 9 bit positions of the next enemy_spawn */
extern u8 spawn_type, spawn_layout;
extern obj *spawn_last;
extern const u8 enemy_layouts[0x43], enemy_chips[0x43];     /* by type: layout; 1 = drawn by chip 1 */
extern const u8 enemy_centres[0x43][2];                     /* centre relative to the first part */
static const u8 layout_slots[7] = { 2, 2, 4, 9, 2, 6, 2 };
extern const u16 (*const layout_offset_ptrs[7])[2];         /* h, v offset of the second and following parts */
extern const u8 *const enemy_list_ptrs[7];                  /* by stage */
extern const u8 *const room_layout_ptrs[10];
extern void (*const enemy_handler_table[0x43])(obj *e);     /* the handler jumps by e->step, signed */
extern u8 enemy_color_done;

static obj *spawn_in(obj *first, obj *end)
{
    u8 need = spawn_slots;
    for (obj *o = first; o != end; o = NEXT(o)) {           /* neighbours that are free */
        if (o->status) { need = spawn_slots; continue; }
        if (--need) continue;
        for (u8 n = spawn_slots; ; o = (obj *)((u8 *)o - 0x18)) {       /* @CE43 fill from the last slot back */
            o->status = 3;                                  /* in use, has a sprite */
            o->type = spawn_type; o->kind = spawn_layout; o->f5 = spawn_slots;
            o->step = 0; o->f2 = 0;
            o->sub = spawn_x >> 8; o->h = (u16)(spawn_x << 8);
            o->flags = spawn_y >> 8; o->v = (u16)(spawn_y << 8);
            if (--n == 0) break;
        }                                                   /* sizes, hit points and all other variables keep the values of the last user */
        spawn_last = o;
        if (spawn_layout == 0) F(o, 8) = 1;                 /* second slot: in use, no sprite */
        return o;
    }
    return NULL;                                            /* @CE78 carry clear */
}

static obj *enemy_spawn(u8 type, u8 layout)   /* @CE22 the pair is also in spawn_type, spawn_layout */
{
    spawn_type = type; spawn_layout = layout; spawn_slots = layout_slots[layout];
    return enemy_chips[type] ? spawn_in(enemy(12), enemy(38)) : spawn_in(enemy(0), enemy(12));
}

static obj *spawn_at(u8 type, u16 h, u16 v)
{
    spawn_x = h; spawn_y = v; spawn_type = type; spawn_layout = enemy_layouts[type];
    return enemy_spawn(spawn_type, spawn_layout);
}

/* stage type 0 (stages 2 and 5): all at once, entries type, h, v, end $FF. Both lists need 14-18 of the 26 slots, which are empty then */
static void place_screen(const u8 *list)   /* @CD42 */
{
    if (!still_stage_new) return;
    still_stage_new = 0;
    do {
        if (!spawn_at(list[0], list[1], list[2])) return;   /* @CD66 would lose the rest of the list; does not happen */
        list += 3;
    } while (list[0] != 0xFF);
}

/* stage type 1 (stage 3): entry = distance word, h, type. An enemy is made $58 pixels early, $60 above the picture */
static void place_scroll_x(const u8 *list)   /* @CD6F */
{
    for (;;) {
        const u8 *e = list + spawn_list_pos * 4;
        u16 at = (u16)(rom_word(e) - 0x58);
        if (scroll_x_dist < at) return;                     /* the end mark $FFFF is never reached */
        if (!spawn_at(e[3], e[2], (u16)(scroll_x_dist - at + 0x1A0) & 0x1FF)) return;     /* @CDA5 no slot: again in the next frame */
        spawn_list_pos++;
    }
}

/* stage type 3 (stages 0 and 6): entry = distance word, v, type; made $50 beyond the right edge */
static void place_scroll_y(const u8 *list)   /* @CDAD */
{
    for (;;) {
        const u8 *e = list + spawn_list_pos * 4;
        u16 at = (u16)(rom_word(e) - 0x58);
        if (scroll_y_dist < at) return;
        if (!spawn_at(e[3], (u16)(scroll_y_dist - at + 0x1B0) & 0x1FF, e[2])) return;     /* @CDE3 */
        spawn_list_pos++;
    }
}

/* stage type 5 (bases): the list gives the layout number for each room row; only a room with a core sets maze_boss_new ($C322) */
static void place_room(const u8 *list)   /* @CDEC */
{
    if (!maze_boss_new) return;
    maze_boss_new = 0;
    const u8 *e = room_layout_ptrs[list[scroll_y_dist >> 8]];
    do {
        if (!spawn_at(e[0], e[1], e[2])) return;            /* @CE19 as at CD66 */
        e += 3;
    } while (e[0] != 0xFF);
}

static void enemy_scroll(obj *e)   /* @CFE1 minus the scroll steps of this frame */
{
    bank_select(0x0B); en_follow_scroll(e);
}

/* centre, places of the other parts, status b7 */
static obj *enemy_finish(obj *e)   /* @CFED returns the last slot */
{
    if (e->status == 0) return e;
    u16 h = H9(e), v = V9(e);
    CENTRE_H(e) = PX(e->h) + enemy_centres[e->type][0];     /* 8 bits: an enemy above the picture (v -$60 ... -1) has a centre in its lower part, see D51A */
    CENTRE_V(e) = PX(e->v) + enemy_centres[e->type][1];
    u8 parts = e->f5;
    for (u8 i = 0; ; i++) {
        if (i) {                                            /* @D015 */
            e = NEXT(e);
            const u16 *off = layout_offset_ptrs[e->kind][i - 1];
            u16 ph = (h + off[0]) & 0x1FF, pv = (v + off[1]) & 0x1FF;
            e->sub = ph >> 8; e->h = (u16)(ph << 8 | (e->h & 0xFF));
            e->flags = (e->flags & 0xFE) | pv >> 8; e->v = (u16)(pv << 8 | (e->v & 0xFF));
        }
        u16 x = H9(e);                                      /* @D042 only the horizontal position is looked at */
        if (x > 0xF0 && x < 0x1F0) e->status &= 0x7F;
        else if (e->status & 0x02) e->status |= 0x80;
        if (--parts == 0) return e;
    }
}

static void enemy_update(void)   /* @CD01 every frame */
{
    const u8 *list = enemy_list_ptrs[stage];
    switch (stage_type) {
    case 0: place_screen(list); break;
    case 1: place_scroll_x(list); break;
    case 3: place_scroll_y(list); break;
    case 5: place_room(list); break;
    }                                                       /* 2 (stage 7) and 4: none */
    enemy_color_done = 0;
    for (obj *e = enemy(0); e != enemy(38); e = NEXT(e)) {
        if (e->status == 0) continue;
        if (e->step != 0) enemy_scroll(e);                  /* not in the frame in which it was made */
        enemy_handler_table[e->type](e);
        e = enemy_finish(e);                                /* go on behind its last slot. If the handler has freed it: behind its first */
    }
    player_died = 0;
}

/* ============================================================ collisions */
static u8 dist8(u8 a, u8 b) { return a > b ? a - b : b - a; }

static void enemy_collisions(void)   /* @CEAD every frame */
{
    for (obj *e = enemy(0); e != enemy(38); e = NEXT(e)) {              /* player shots against enemies */
        if (e->status < 0xC0) continue;                                 /* on screen and can be hit */
        for (int i = 0; i < 18; i++) {
            obj *s = shot(i);
            if (s->status < 0xC0) continue;
            if (dist8(CENTRE_V(e), s->f6) > SHOOT(e) || dist8(CENTRE_H(e), s->f5) > SHOOT(e) || SHOOT(e) == 0) continue;
            e->status = (e->status & 0xBF) | 0x30;                      /* hit, by a shot; not again before the handler has run */
            e->f2 = (e->f2 & 0xFD) | (i >= 9 ? F2_PLAYER2 : 0);
            s->status &= 0xBF;
            if (e->f2 & F2_ARMOURED) { s->status = 0; break; }
            if (stage_type == 0 || stage_type == 5) { s->step = 1; s->sub = 0xFF; }     /* impact picture seen from behind */
            else s->sub = s->f7 == 2 ? 4 : 0;
            s->f7 = 8;
            if (HITS(e) <= 1) s->status = 0;                            /* the explosion takes its place */
            break;                                                      /* one shot per enemy and frame */
        }
    }
    for (obj *e = enemy(0); e != enemy(38); e = NEXT(e)) {              /* @CF3B enemies against players */
        if (e->status < 0xC0) continue;
        for (int i = 0; i < 2; i++) {
            obj *p = i ? &player2 : &player1;
            if (p->status < 0xC0) continue;
            if (dist8(CENTRE_V(e), F(p, 0x2B)) > TOUCH(e) || dist8(CENTRE_H(e), F(p, 0x2A)) > TOUCH(e) || TOUCH(e) == 0) continue;
            if (p->f5 & 0x80) continue;                                 /* barrier */
            p->status &= 0xBF; p->type = 0xFF; p->step = 0;             /* dies */
            break;                                                      /* only one player per enemy and frame */
        }
    }
}

/* the enemy with status b3 (can be stood on) under a point. Returns its kind of ground (+$1A), 0 = none; also its record and speeds */
static u8 platform_find(u8 h, u8 v, obj **found, u16 *speed_h, u16 *speed_v)   /* @CF90 */
{
    for (obj *e = enemy(0); e != enemy(38); e = NEXT(e)) {
        if ((e->status & 0x88) != 0x88) continue;
        if (dist8(v, CENTRE_V(e)) > SHOOT(e) || dist8(h, CENTRE_H(e)) > TOUCH(e)) continue;
        *found = e; *speed_h = (u16)e->vh; *speed_v = (u16)e->vv;
        return HITS(e);
    }
    return 0;
}

static void enemy_free_if_outside(obj *e)   /* @CFC9 frees when h is not in -$50..$F0 or v not in -$60..$F0 */
{
    bank_select(0x0B); en_free_if_outside(e);
}
static void enemy_free(obj *e)   /* @CFD5 all its slots */
{
    bank_select(0x0B); en_free(e);
}

/* ============================================================ damage and death */
struct death {                                              /* 12 bytes, F35F-F3B2 */
    void (*sound_left)(void), (*sound_right)(void);         /* enemy in the left half (h >= $80), in the right half */
    const u8 *scores, *explosions;                          /* by type; the same two tables in all records */
    bool (*start)(obj *e, const u16 *explosion), (*run)(obj *e);
};
extern const struct death death_normal, death_snd1f, death_core, death_boss, death_car, death_split, death_drop_item;
extern const u16 *const explosion_anims[12];
static void spawn_script_start(obj *e, const u8 *script);
static void spawn_script_step(obj *e);
extern const u8 item_drop_script[], split_script[];
static void kill_everything(void);

/* the enemy dies now: sound, score, explosion. Also entered from the own hit handling of the types $15, $23, $26 and $2D */
void enemy_die(obj *e, const struct death *d)   /* @D0F0 */
{
    if (!(e->f2 & F2_NO_SOUND)) (PX(e->h) & 0x80 ? d->sound_left : d->sound_right)();
    if (!(e->f2 & F2_NO_SCORE)) cmd_add(4, d->scores[e->type] | (e->f2 & F2_PLAYER2 ? 0x80 : 0));
    e->status |= 0x04;
    e->flags &= 0xCF;                                       /* no flip */
    d->start(e, explosion_anims[d->explosions[e->type]]);
}
void enemy_die_run(obj *e, const struct death *d)   /* @D141 one frame of the running death */ { d->run(e); }

/* In the ROM the routine does not return for a dead enemy: it drops the return address into the handler. Here: true = the handler has to return */
static bool enemy_damage_y(obj *e, const struct death *d)   /* @D08F */
{
    if (!(e->status & 0x20)) {                              /* not hit */
        if (!kill_all_enemies && !(e->type == 0x35 && type34_dying)) return false;
        e->status = (e->status | 0x30) & 0xBF;              /* @D0A8 dies without score and sound */
        HITS(e) = 0;
        e->f2 |= F2_NO_SCORE | F2_NO_SOUND;
    }
    if (e->status & 0x04) { enemy_die_run(e, d); return true; }     /* explosion is running */
    if (e->status & 0x10) {                                 /* by a shot; otherwise it was touched by a player and dies at once */
        u8 before = HITS(e)--;
        if (before > 1) {                                   /* survives */
            e->status = (e->status & 0xDF) | 0x40;
            sound_request(e->f2 & F2_ARMOURED ? 0x04 : 0x15);
            return false;
        }
    }
    enemy_die(e, d);
    return true;
}
static bool enemy_damage(obj *e)   /* @D08B */
{
    return enemy_damage_y(e, &death_normal);
}
static bool enemy_damage_drop_item(obj *e)   /* @D067 types 0-6 */
{
    return enemy_damage_y(e, &death_drop_item);
}
static bool enemy_damage_split(obj *e)   /* @D06D type $34 */
{
    return enemy_damage_y(e, &death_split);
}
static bool enemy_damage_type20(obj *e)   /* @D073 */
{
    return enemy_damage_y(e, &death_car);
}
static bool enemy_damage_boss(obj *e)   /* @D07F types $10, $11 */
{
    return enemy_damage_y(e, &death_core);
}
static bool enemy_damage_snd1f(obj *e)   /* @D085 types $1D, $1E, $27 */
{
    return enemy_damage_y(e, &death_snd1f);
}

static bool die_start(obj *e, const u16 *explosion)   /* @D16A */
{
    enemy_anim_start(e, explosion);
    enemy_free_if_outside(e);
    return true;
}
static bool die_drop_item(obj *e, const u16 *explosion)   /* @D144 */
{
    enemy_anim_start(e, explosion);
    spawn_script_start(e, item_drop_script);                /* type 7 at the same place, at once */
    if (script_event) VARIANT(spawn_last) = VARIANT(e);
    enemy_free_if_outside(e);
    return true;
}
static bool die_split(obj *e, const u16 *explosion)   /* @D15D */
{
    enemy_anim_start(e, explosion);
    fight_lock = 0;                                         /* the picture may scroll again and soldiers appear as before */
    spawn_script_start(e, split_script);                    /* blast types $3B after 1 frame, $3C after 4 more */
    enemy_free_if_outside(e);
    return true;
}

/* one frame of the explosion. b7: over; another value: a marker, the background under the enemy is replaced */
static bool dying(obj *e)   /* @D172 */
{
    enemy_anim_step(e);
    if (script_event & 0x80) { enemy_free(e); return true; }
    if (script_event) map_replace_blocks(e);
    enemy_free_if_outside(e);
    return true;
}
static bool dying_split(obj *e)   /* @D16F */
{
    spawn_script_step(e);
    return dying(e);
}
static bool dying_boss(obj *e)   /* @D18E types $10, $11: core of a base room */
{
    enemy_anim_step(e);
    if (!(script_event & 0x80)) { if (script_event) map_replace_blocks(e); enemy_free_if_outside(e); return true; }
    if (e->type == 0x11) { spawning_off++; boss_dead++; sound_request(0x24); sound_request(0x80); }     /* last core of the base */
    kill_everything();
    core_state++;
    enemy_free(e);
    return true;
}
static bool dying_stage_boss(obj *e)   /* @D1B9 types $15, $2D */
{
    enemy_anim_step(e);
    if (!(script_event & 0x80)) { if (script_event) map_replace_blocks(e); enemy_free_if_outside(e); return true; }
    boss_dead++; kill_all_enemies++;
    enemy_free(e);
    foes_kill_all();
    shots_clear();
    return true;
}
/* sounds of the death records: @D1E3 $28, @D1E8 $29, @D1ED $2D, @D1F2 $1F, @D1F7 $29, @D1FC $22, @D201 $23 */

static void kill_everything(void)   /* @D444 */
{
    kill_all_enemies++;
    for (int i = 0; i < 6; i++) group_part(i)->status = 0;
    foes_kill_all(); cshots_blow_up(); shots_clear();
}

static void enemy_score(obj *e)   /* @D4F2 for types with their own hit handling */
{
    extern const u8 enemy_scores[];
    cmd_add(4, enemy_scores[e->type] | (e->f2 & F2_PLAYER2 ? 0x80 : 0));
}

/* ============================================================ one colour cycle shared by all enemies */
extern u8 enemy_color_timer, enemy_color_index;             /* read and written as a pair */
extern u16 enemy_color_value;
extern const u8 *enemy_color_ptr;

static void enemy_color_write(void)     /* D228 */
{
    u8 *pal = shown_palette(0) + enemy_color_index * 2;
    pal[0] = (u8)enemy_color_value; pal[1] = enemy_color_value >> 8;
}
static void enemy_color_start(const u8 *s)   /* @D20B colour number, frames, colour word, then entries of 3 bytes */
{
    bank_select(0x0B);
    enemy_color_index = s[0]; enemy_color_timer = s[1]; enemy_color_value = rom_word(s + 2);
    enemy_color_ptr = s + 4;
    enemy_color_done++;                                     /* not again in this frame */
    enemy_color_write();
}
static void enemy_color_step(void)   /* @D244 */
{
    bank_select(0x0B);
    script_event = 0;
    if (enemy_color_done) return;                           /* only the first caller of a frame gets the events */
    enemy_color_done++;
    if (enemy_color_timer == 0 || --enemy_color_timer) return;
    const u8 *s = enemy_color_ptr;
    u8 frames = s[0];
    if (frames == 0) { script_event |= s[1]; s = rom_ptr(rom_word(s + 2)); frames = s[0]; }
    if (frames) { enemy_color_value = rom_word(s + 1); s += 3; }
    enemy_color_timer = frames; enemy_color_ptr = s;
    enemy_color_write();
}

/* ============================================================ animations (bank B) */
/* attribute, colour byte, frames, code; then entries of frames, code; 0, flags, [colour byte if b6], [attribute if b5], pointer */
static void anim_load(obj *slot, const u8 *a)
{
    slot->flags = (slot->flags & 1) | a[0];
    slot->attr = a[1]; slot->anim_t = a[2]; slot->code = a[3];
    slot->anim = (u16)(uintptr_t)(a + 4);
}
static void enemy_anim_start(obj *e, const u16 *list)   /* @D28B one pointer for each slot with a sprite (status b1) */
{
    bank_select(0x0B);
    for (u8 n = e->f5; n; n--, e = NEXT(e)) {
        if (e->status & 0x02) anim_load(e, rom_ptr(*list++));
        else e->anim_t = 0;
    }
}
static void enemy_anim_start_one(obj *slot, const u8 *a)   /* @D2C8 */
{
    bank_select(0x0B); anim_load(slot, a);
}
static void anim_run(obj *e, u8 slots)
{
    bank_select(0x0B);
    script_event = 0;
    for (; slots; slots--, e = NEXT(e)) {
        if (e->anim_t == 0 || --e->anim_t) continue;
        const u8 *s = rom_ptr(e->anim);
        u8 frames = s[0];
        if (frames == 0) {
            u8 fl = s[1];
            if (fl & 0x40) { e->attr = s[2]; s++; }
            if (fl & 0x20) { e->flags = (e->flags & 1) | s[2]; s++; }
            script_event |= fl & 0x9F;
            s = rom_ptr(rom_word(s + 2));
            frames = s[0];
        }
        if (frames) { e->code = s[1]; s += 2; }             /* else it stands still for good */
        e->anim_t = frames; e->anim = (u16)(uintptr_t)s;
    }
}
static void enemy_anim_step(obj *e)   /* @D2E8 */
{
    anim_run(e, e->f5);
}
static void enemy_anim_step_one(obj *slot)   /* @D2DB */
{
    anim_run(slot, 1);
}

/* ============================================================ movement */
static void enemy_move(obj *e)   /* @D38F h += vh, v += vv */
{
    bank_select(0x0B); en_move(e);
}
static void enemy_swing_x_move(obj *e)   /* @D343 */
{
    e->vh += (s16)ACC_H(e);
    if ((u16)(e->vh < 0 ? -e->vh : e->vh) >= TARGET(e)) ACC_H(e) = -ACC_H(e);       /* limit reached: the acceleration turns round */
    enemy_move(e);
}
static void enemy_swing_y_move(obj *e)   /* @D361 */
{
    e->vv += (s16)ACC_V(e);
    if ((u16)(e->vv < 0 ? -e->vv : e->vv) >= TARGET(e)) ACC_V(e) = -ACC_V(e);
    enemy_move(e);
}
static void enemy_accel_y_move(obj *e)   /* @D388 */
{
    e->vv += (s16)ACC_V(e); enemy_move(e);
}
static void enemy_accel_xy_move(obj *e)   /* @D382 */
{
    e->vh += (s16)ACC_H(e); enemy_accel_y_move(e);
}

/* motion script: frames, word vh, word vv; 0, flags, pointer */
static void motion_script_start(obj *e, const u8 *s)   /* @D462 */
{
    WAIT(e) = s[0]; e->vh = (s16)rom_word(s + 1); e->vv = (s16)rom_word(s + 3);
    ACC_H(e) = (u16)(uintptr_t)(s + 5);
}
static void motion_script_step(obj *e)   /* @D474 */
{
    bank_select(0x0B); en_move_script(e);
}

/* ============================================================ aiming */
extern s8 turn_step;
extern const s8 turn_table[16][16];                         /* bank B: shortest signed way, -7 ... 8 */
static s8 turn_amount(obj *e)   /* @D39B */
{
    bank_select(0x0B);
    return turn_step = turn_table[e->dir][WANT_DIR(e)];
}
static obj *target_nearest_player(obj *e)   /* @D3BA */
{
    bool second;
    if (!(player1.status & 0x40)) second = true;            /* whatever the state of player 2 */
    else if (!(player2.status & 0x40)) second = false;
    else {
        u16 d1 = dist8(PX(e->h), PX(player1.h)) + dist8(PX(e->v), PX(player1.v));
        u16 d2 = dist8(PX(e->h), PX(player2.h)) + dist8(PX(e->v), PX(player2.v));
        second = d2 < d1;
    }
    e->f2 = (e->f2 & 0xFD) | (second ? F2_PLAYER2 : 0);
    TARGET(e) = (u16)(uintptr_t)(second ? &player2 : &player1);
    return second ? &player2 : &player1;
}
static void aim_at_target(obj *e)   /* @D417 WANT_DIR = 0-15, 0 up, 4 right, 8 down, 12 left; unchanged if the target cannot be hit */
{
    bank_select(0x0B); en_direction_to_target(e);
}
static void accel_to_target(obj *e)   /* @D4E6 */
{
    bank_select(0x0B); en_speed_to_target(e);
}

extern u8 random_state;
static u8 ror8(u8 a, unsigned *c) { u8 r = (u8)(a >> 1 | *c << 7); *c = a & 1; return r; }
static u8 add8(u8 a, u8 b, unsigned *c) { *c = (unsigned)a + b > 0xFF; return a + b; }
u8 random(void)   /* @D423 */
{
    unsigned c;
    u8 a = (u8)scroll_y_dist;
    a = add8(a, (u8)scroll_x_dist, &c); a = add8(a, PX(player1.h), &c); a = add8(a, PX(player2.h), &c);
    a = ror8(a, &c); a = ror8(a, &c); a = ror8(a, &c);
    a = (u8)((a + random_state + frame_count) << 2);
    a = add8(a, frame_count, &c);
    a = ror8(a, &c); a = ror8(a, &c); a = ror8(a, &c);
    random_state = a;
    return ror8(a, &c) ^ random_state;
}

/* ============================================================ spawn scripts: delay, type, signed dh, signed dv; end: delay 0 */
static void spawn_script_make(obj *e)
{
    const u8 *s = rom_ptr(ACC_H(e));
    obj *n = spawn_at(s[1], (u16)(((e->sub << 8 | PX(e->h)) + (s8)s[2]) & 0x1FF), (u16)(((e->flags << 8 | PX(e->v)) + (s8)s[3]) & 0x1FF));   /* @D49C */
    if (!n) { WAIT(e) = 1; return; }                        /* again in the next frame */
    ACC_H(e) += 4;
    WAIT(e) = s[4];
    script_event++;                                         /* 1 = one was made */
}
static void spawn_script_start(obj *e, const u8 *script)   /* @D480 */
{
    script_event = 0;
    ACC_H(e) = (u16)(uintptr_t)script;
    WAIT(e) = script[0];
    if (WAIT(e) == 0) spawn_script_make(e);                 /* first one at once */
}
static void spawn_script_step(obj *e)   /* @D48C */
{
    script_event = 0;
    if (WAIT(e) == 0) script_event = 0xFF;                  /* list is over */
    else if (--WAIT(e) == 0) spawn_script_make(e);
}

/* ============================================================ windows */
/* window: h min, h max, v min, v max, limits included. Stage types 0-2 test only v, types 3-5 only h. Clears script_event! */
static bool in_window(obj *e, const u16 window[4])   /* @D58D */
{
    bank_select(0x0B); return en_in_range(e, window);
}
static const u16 middle_window[4] = { 0x20, 0xE0, 0x10, 0xE0 };
static bool in_window_middle(obj *e)   /* @D58A */
{
    return in_window(e, middle_window);
}

/* ============================================================ enemy types 1-6: weapon box */
/* seen: octagonal box in the ground or wall with a red eagle on blue (closed), green while it moves, dark red (open). Stages 0, 3 and 6 */
extern const u16 weapon_box_opening_anims[], weapon_box_closing_anims[];
extern const u8 weapon_box_colors[];
static const u8 weapon_box_sizes[3] = { 0, 12, 0xFF };

static void enemy_01_weapon_box(obj *e)   /* @D506 */
{
    if (enemy_damage_drop_item(e)) return;                  /* leaves item type 7 of its variant */
    switch (e->step) {
    case 0:                                                 /* @D50E */
        enemy_anim_start(e, weapon_box_opening_anims);
        VARIANT(e) = e->type - 1;
        e->status |= 0x40;                                  /* @D51A at once, not only inside the window: in stage 3 it catches shots low in the picture while it is still above it */
        set_sizes_hp(e, weapon_box_sizes);                  /* step 1 */
        return;
    case 1:                                                 /* @D526 closed: each hit still takes 1 of 255 */
        if (in_window_middle(e)) { enemy_color_start(weapon_box_colors); e->step++; }
        break;
    case 2:                                                 /* @D536 opens */
        enemy_color_step(); enemy_anim_step(e);
        if (script_event & 0x80) { TIMER(e) = 64; sound_request(0x2F); e->step++; }
        else if (script_event) HITS(e) = 1;
        break;
    case 3:                                                 /* @D558 open */
        if (in_window_middle(e)) { enemy_color_step(); if (--TIMER(e)) break; }
        enemy_anim_start(e, weapon_box_closing_anims); e->step++;
        break;
    case 4:                                                 /* @D570 closes */
        enemy_color_step(); enemy_anim_step(e);
        if (script_event & 0x80) e->step = 1;
        else if (script_event) HITS(e) = 0xFF;
        break;
    }
    enemy_free_if_outside(e);
}
