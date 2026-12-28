#include "kicker.h"
extern void check_enemy_player_hits(void), update_hazards(void), check_boss_attack_hit(void), knocked_out(enemy *), slide(enemy *);
extern void pose_ended(enemy *), update_actor(enemy *), move_actor(enemy *), airborne(enemy *), pick_new_target(enemy *);
extern bool check_attack(enemy *), check_ledge(enemy *);
extern u8 choose_direction(enemy *);
extern void set_velocity_for_dir(obj *), move_x_bounce(enemy *), attack_flight(enemy *), move_attack_pose(enemy *);
extern void assign_enemy_types(void), player_take_hit(void), update_boss(void), boss_hurt(void), boss_state_run(void);
typedef struct { u8 formation, attack_mix, unused2, period, unused[3]; } diff_rec;
extern const diff_rec difficulty_tbl[36];             /* @E089, records 32-35 are out of reach */
static const diff_rec *rec(void) { return &difficulty_tbl[difficulty > 0x1F ? 0x1F : difficulty]; }    /* @9D4F */

/* Floor test @AFDC. level = height - 1, x = screen position. Returns the height of a platform that is at most
 * 12 above that level and contains x; every height up to $20 counts as ground. */
typedef struct { u8 y; u16 min, max; } platform;
extern const platform *floor_seg_tbl[5];              /* @F823, per stage */
int floor_under(u8 level, u8 x, bool boss)
{
    if (boss) x += 8;
    u16 world = x - 0x10 + camera_x;
    for (const platform *p = floor_seg_tbl[stage_in_loop]; p->y; p++)
        if (level < p->y && p->y - level <= 12 && world >= p->min && world <= p->max) return p->y;
    return level <= 0x20 ? 0x20 : -1;
}

void update_enemies(void)                             /* @90AF */
{
    check_enemy_player_hits();
    update_hazards();
    if (boss_round == 1) check_boss_attack_hit();
    int n = boss_round ? 4 : 5;                       /* the fourth one is then the boss body */
    for (int i = 0; i < n; i++) {
        enemy *e = &en[i];
        if (!e->a.on) continue;
        u8 s = e->a.state;
        if (s == ST_KO_LINE || s == ST_KO_ARC) knocked_out(e);
        else if (s >= 0x10) {                         /* @910E short pose, a hit ends it at once */
            if ((e->a.hit & 0xC0) || --e->a.timer == 0) { pose_ended(e); e->a.state = e->a.saved_state; }
            if (e->a.state == ST_POSE_THROW) step_anim(&e->a);
        } else if (s >= 7) { /* 7: still in the door */ }
        else if (s == ST_SLIDE) slide(e);             /* no code that sets state 6 for an ordinary enemy was found */
        else update_actor(e);
    }
}

void pose_ended(enemy *e)                             /* @911A, table @DF87 */
{
    switch (e->a.state) {
    case ST_POSE_THROW: {                             /* @9140 the projectile prepared by enemy_throw appears */
        obj *p = linked_shot(e);
        if (p->target_x) { p->target_x = 0; if ((u8)(PIX(p->x) + 0x10) >= 0x20) { p->on = 1; sound(0x16); } }
        break; }
    case ST_POSE_TURN: break;
    case ST_POSE_KICK: move_attack_pose(e); break;    /* @915A kick sprites */
    case ST_POSE_FLYKICK:                             /* @916D 8 above the floor, sometimes 24 from difficulty 16 on */
        e->a.y += SET(difficulty >= 0x10 && !(FRAME & 1) ? 0x18 : 8);
        move_attack_pose(e); break;
    }
}

void update_actor(enemy *e)                           /* @9194 */
{
    if (e->a.style >= 0x0A) {                         /* boss body, type and style are $0A + stage */
        extern u8 boss_state, boss_in_range; extern void place_boss_sprites(void);
        if (boss_state == 7) { boss_hurt(); return; }
        if (boss_state == 8) { boss_state_run(); return; }
        update_boss();
        if (boss_in_range) return;                    /* stands and fights; otherwise walks like an enemy */
        move_actor(e); place_boss_sprites(); step_anim(&e->a);
        return;
    }
    step_anim(&e->a);
    move_actor(e);
}

void move_actor(enemy *e)                             /* @91C2 */
{
    /* close to the target (8 pixels, and not more than $28 below it): next one. Routes 6 and 7 alternate. */
    if ((u8)(e->a.target_x - PIX(e->a.x) + 8) <= 16 && e->a.target_y <= e->a.floor_y + 0x28) {              /* @96E4 */
        u8 r = e->a.route & 15;
        if (r == 6) r = 7; else if (r == 7) r = 6; else if (r > 7) r = 0;
        e->a.route = (e->a.route & 0xF0) | r;
        pick_new_target(e);
    }
    if (e->a.state != ST_WALK) { airborne(e); return; }
    move_x_bounce(e);                                 /* turns round at x 8 and $F8, @988C */
    if (check_ledge(e)) {                             /* no floor 5 pixels ahead: state 2, small hop */
        e->a.vx = e->a.dir ? -FX(1.0) : FX(1.0); e->a.vy = FX(2.5); return;
    }
    if (check_attack(e)) return;
    u8 d = choose_direction(e);
    if (d == e->a.dir) return;
    e->a.dir = d;
    set_anim_from_state(&e->a); set_velocity_for_dir(&e->a);
    if (d & 1) { e->a.saved_state = ST_JUMP; e->a.timer = 16; e->a.state = ST_POSE_TURN; }
}

/* Vertical moves are only chosen when the target is at least as far away in height as in width. */
u8 choose_direction(enemy *e)                         /* @9714 */
{
    u8 side = e->a.target_x < PIX(e->a.x) ? 2 : 0;
    u8 dx = abs(e->a.target_x - PIX(e->a.x));
    int dh = e->a.target_y - e->a.floor_y;
    if (dh >= 0 && dh < 0x28) return side;
    /* [BUG][RUN] here $000F is read (unmapped, 0 in MAME) and compared with 1 and 2; both branches are dead */
    if (abs(dh) < dx) return side;
    if (dh < 0) return 1;                             /* hop down through the floor */
    if (floor_under(e->a.floor_y + 0x3F, PIX(e->a.x), false) < 0) {         /* nothing above: go to one side first */
        e->a.target_x = (frame_count & 0x100) ? 0xF0 : 0x10; e->a.target_y = PIX(e->a.y);
    }
    return 3;                                         /* high jump, 5.5 */
}

/* Routes (low nibble of route), shared out by the formation record of the difficulty: @977F */
void pick_new_target(enemy *e)
{
    extern const u8 (*const waypoint_tbl[6])[2]; static const u8 len[6] = { 0, 12, 9, 13, 13, 12 };
    u8 px = PIX(pl_body.x), r = e->a.route & 15;
    switch (r) {
    case 0:                                           /* @978E to the player; if already there, a floor up or down */
        if (pl_floor_y == e->a.target_y && (u8)(px - e->a.target_x + 16) <= 0x20)
            e->a.target_y += e->a.target_y == 0x20 ? 0x40 : -0x40;
        else { e->a.target_x = px; e->a.target_y = pl_floor_y; }
        break;
    case 1: case 2: case 3: case 4: case 5: {         /* @97B5 fixed round trips, step in the high nibble */
        u8 step = (e->a.route >> 4) + 1; if (step >= len[r]) step = 0;
        e->a.route = step << 4 | r;
        e->a.target_x = waypoint_tbl[r][step][0]; e->a.target_y = waypoint_tbl[r][step][1];
        break; }
    case 6:                                           /* @97F2 $30 in front of the player [INFERRED from the facing] */
        e->a.target_x = pl_facing ? (px > 0x40 ? px : 0x40) - 0x30 : (px < 0xC0 ? px : 0xC0) + 0x30;
        e->a.target_y = pl_floor_y; break;
    case 7:                                           /* @9812 $20 behind the player */
        e->a.target_x = pl_facing ? (px < 0xD0 ? px : 0xD0) + 0x20 : (px > 0x30 ? px : 0x30) - 0x20;
        e->a.target_y = pl_floor_y; break;
    }
}

void airborne(enemy *e)                               /* @928E states 1, 2, 3 */
{
    if (e->a.state == ST_ATTACK) { attack_flight(e); return; }
    move_x_bounce(e);
    e->a.y += e->a.vy;
    if (PIX(e->a.y) > 0xF8) {                         /* below the screen: comes back up */
        e->a.vy = FX(4.0); e->a.y = SET(0); e->a.floor_y = 0x20; e->a.state = ST_FALL;
        if (!e->a.vx) e->a.vx = PIX(e->a.x) > 0x80 ? -FX(1.0) : FX(1.0);
        return;
    }
    e->a.vy -= e->a.vy >= 0 ? 0x30 : 0x38;  if (e->a.vy < -FX(4.0)) e->a.vy = -FX(4.0);
    if (e->a.vy > 0) return;
    int f = floor_under(PIX(e->a.y) - 1, PIX(e->a.x), e->a.type >= 0x0A);
    if (f < 0 || (e->a.state == ST_JUMP && e->a.dir == 1 && f == e->a.floor_y)) return;    /* own floor when hopping down */
    e->a.y = SET(f); e->a.floor_y = f; e->a.vy = 0; e->a.state = ST_WALK;
    u8 d = e->a.vx < 0 ? 2 : 0;
    if (d != e->a.dir) { e->a.dir = d; set_anim_from_state(&e->a); set_velocity_for_dir(&e->a); }
}

/* ---- attacks. style is shared out by the attack mix of the difficulty record; period = 255 .. 3 walking frames. */
bool check_attack(enemy *e)                           /* @9325, style table @DF8F */
{
    if ((u8)(PIX(e->a.x) + 0x18) < 0x30 || e->a.type >= 0x0A) return false;
    u8 st = e->a.style;
    if (st == 0 || st >= 6) return false;             /* styles 0 and 6 never attack */
    u8 reach = (st == 1 || st == 3) ? 0x50 : 0x40;
    bool left = e->a.dir != 0;
    bool in_reach = (u8)(PIX(pl_body.x) + (left ? reach : -reach) - PIX(e->a.x)) < 0x10;
    bool same_level = PIX(pl_body.y) == PIX(e->a.y);
    bool due = ++e->a.attack_count == rec()->period;
    if (!due && !(in_reach && (same_level || st == 3))) return false;
    e->a.attack_count = 0; e->a.state = ST_ATTACK;
    switch (st) {
    case 1: case 3:                                   /* @936A @940C jump kick, after 16 frames of wind-up */
        e->a.vy = FX(3.5); e->a.vx = left ? -FX(2.0) : FX(2.0);
        e->a.saved_state = ST_ATTACK; e->a.state = ST_POSE_KICK; e->a.timer = 16; break;
    case 2: case 4:                                   /* @93BD level flying kick over 64 pixels */
        e->a.aux = PIX(e->a.x) + (left ? -0x40 : 0x40); e->a.vx = left ? -FX(2.0) : FX(2.0);
        e->a.saved_state = ST_ATTACK; e->a.state = ST_POSE_FLYKICK; e->a.timer = 16; break;
    case 5:                                           /* @945F charge: 1 pixel per frame faster, no wind-up */
        e->a.aux = PIX(e->a.x) + (left ? -0x40 : 0x40); e->a.vx += left ? -FX(1.0) : FX(1.0); break;
    }
    return true;
}

void attack_flight(enemy *e)                          /* @9485, table @DF9D */
{
    u8 st = e->a.style, x; int f = -1; bool end = false;
    if (st == 5) {                                    /* @9575 */
        move_x_bounce(e);
        if (check_ledge(e)) {
            e->a.vx = e->a.dir ? -FX(1.0) : FX(1.0); e->a.vy = FX(2.5);
            e->a.state = e->a.dir;                    /* [BUG] register reuse: facing left gives state 2 (fall) as intended,
                                                         facing right state 0; it then falls from the next ledge test.
                                                         The hop speeds are lost too: set_velocity_for_dir() below resets them */
        } else if (NEAR(e->a.aux, PIX(e->a.x), 8, 16)) e->a.state = ST_WALK;
        else return;
    } else if (st == 2 || st == 4) {                  /* @94E1 */
        move_attack_pose(e); x = PIX(e->a.x);
        if ((u8)(x + 16) >= 0x20) {                   /* not at the screen edge */
            if (!NEAR(e->a.aux, x, 8, 16)) return;
            e->a.y = SET(e->a.floor_y);
        }
        e->a.vy = 0; e->a.state = ST_WALK;
    } else if (st == 1 || st == 3 || st == 6) {       /* @9492; @951C for style 3 */
        move_attack_pose(e); x = PIX(e->a.x);
        end = (u8)(x + 16) < 0x20;                    /* screen edge: stops at the present height */
        if (!end) {
            e->a.vy -= e->a.vy >= 0 ? 0x30 : 0x38;  if (e->a.vy < -FX(4.0)) e->a.vy = -FX(4.0);
            if (e->a.vy >= 0 || (f = floor_under(PIX(e->a.y) - 1, x, false)) < 0) return;
            if (st == 3 && (FRAME & 15) && f != 0x20) return;               /* style 3 falls through to the bottom */
            e->a.floor_y = f; e->a.y = SET(f);
        }
        e->a.vy = 0; e->a.state = ST_WALK;
    } else return;
    e->a.dir = e->a.vx < 0 ? 2 : 0;
    set_anim_from_state(&e->a); set_velocity_for_dir(&e->a);
}

/* ---- contact between enemies and the player */
void check_enemy_player_hits(void)                    /* @992B */
{
    int n = boss_round ? 3 : 5;
    for (int i = 0; i < n; i++) {
        enemy *e = &en[i]; u8 px = PIX(pl_body.x), ex = PIX(e->a.x);
        if (e->a.state >= 7 || !e->a.on || e->a.hit == 0xFF) continue;     /* also harmless during a wind-up pose */
        if (!(e->a.hit & 0xC0)) {
            e->a.hit = e->b.hit;                      /* the upper half can be hit too */
            if (e->a.hit == 0xFF) continue;
        }
        if (e->a.hit & 0xC0) {                        /* @99CB beaten */
            e->b.hit = e->a.hit;
            if (e->a.state >= ST_KO_LINE && e->a.state <= ST_SLIDE) continue;
            bool arc = e->a.hit & 0x80;
            e->a.vx = arc ? FX(2.0) : FX(5.0);  if (e->a.hit & 0x20) e->a.vx = -e->a.vx;
            e->a.vy = FX(3.0); e->a.state = arc ? ST_KO_ARC : ST_KO_LINE; e->a.aux = 0;
            if ((boss_round == 1 ? 3 : 5) < enemies_left) spawn_pending++;
            if (enemies_left && --enemies_left == 0 && !stage_phase) midstage_timer = 0x80;    /* first wave gone */
            set_anim(&e->a, e->a.type, 3);
            continue;
        }
        if ((e->a.hit & 2) || pl_airborne) continue;  /* a jumping player is not hurt by contact */
        if ((u8)(ex - px + 8) > 16) { e->a.throws = 0; continue; }
        if ((u8)(PIX(e->a.y) - PIX(pl_body.y) + 8) > 0x1C) continue;
        pl_knock_left = px < ex;
        if (contact_lock) return;
        contact_lock++; pl_action = 0;
        e->a.target_x = (s8)(px - ex) < 0 ? 0xF0 : 0x10;                    /* the enemy walks away afterwards */
        if (px < 0x28 || px >= 0xD8) e->a.target_y = e->a.target_y == 0x60 ? 0xA0 : 0x60;    /* near a border: other floor */
        else e->a.target_y = e->a.floor_y;
        player_take_hit();
        return;
    }
}

void knocked_out(enemy *e)                            /* @95B1 spins and flies out of the screen */
{
    if (!(FRAME & 3) && e->a.hit != 0xFF) e->a.aux = (e->a.aux + 1) & 3;    /* 4 spin frames, @DFAB */
    e->a.y += e->a.vy; e->b.y += e->a.vy; e->a.x += e->a.vx; e->b.x += e->a.vx;
    if ((u8)(PIX(e->a.y) + 8) < 16 || (u8)(PIX(e->a.x) + 8) <= 16) {
        e->a.on = e->b.on = e->a.state = e->b.state = e->a.hit = e->b.hit = 0;
        assign_enemy_types();                         /* routes are shared out again among the others */
    }
    if (e->a.state != ST_KO_LINE && (e->a.vy > -FX(7.0) && e->a.vy < FX(4.0))) e->a.vy -= 0x30;
}

void set_velocity_for_dir(obj *o)                     /* @984F */
{
    static const vel up[4] = { 0, 0x0280, 0, 0x0580 };                      /* @E04B */
    extern const vel walk_speed[32];                  /* @E245: 0.56 .. 1.44 pixels, not strictly rising */
    u8 d = difficulty + (o->type >= 0x0A ? 5 : 0);  if (d > 0x1F) d = 0x1F;
    o->vy = up[o->dir];
    o->vx = (o->dir & 1) ? 0 : o->dir ? -walk_speed[d] : walk_speed[d];
}

/* ---- doors: replacements for beaten enemies */
void schedule_door(void)                              /* @A3FC */
{
    if (!spawn_pending) return;
    u16 pw = PIX(pl_body.x) + camera_x - 0x10;
    int far = abs((int)pw - doors[1].world_x) > abs((int)pw - doors[0].world_x) ? 1 : 0;
    door *d = &doors[far];                            /* the farther door first, the other one if it is busy */
    if (d->state) d = &doors[!far];
    if (!d->state) { d->state = 1; spawn_pending--; }
}

void update_door(door *d)                             /* @A444, state table @E465 */
{
    extern enemy *find_free_enemy_slot(void); extern void enemy_slot_reset(enemy *), place_at_door(enemy *, door *);
    enemy *e = d->e;
    switch (d->state) {
    case 0: break;
    case 1: /* draw the open door */ d->timer = 0x20; d->state = 2; break;
    case 2: if (--d->timer) break;
            if (!(e = find_free_enemy_slot())) { d->timer = 1; break; }
            d->e = e; e->a.on = 1; e->a.state = ST_IN_DOOR; e->a.code = 0x20; place_at_door(e, d);
            d->timer = 0x40; d->state = 3; break;
    case 3: if (--d->timer) { e->a.code = (FRAME & 8) ? 5 : 0x20; break; }  /* blinks */
            enemy_slot_reset(e); e->a.state = ST_IN_DOOR; place_at_door(e, d);
            if ((u16)(stage_time_initial - stage_timer) >= (((~difficulty & 0x1F) >> 2) * 255 + 10))
                e->a.dir = (PIX(pl_body.x) + camera_x - 0x10 > d->world_x) ? 1 : 3;    /* late in the round: leaves by a jump */
            e->a.y += SET(12); d->timer = 10; d->state = 4; break;
    case 4: if (--d->timer) break;
            e->a.state = ST_WALK; /* draw the closed door */ d->timer = 0x18; d->state = 5; break;
    case 5: if (--d->timer == 0) d->state = 0; break;
    }
}
