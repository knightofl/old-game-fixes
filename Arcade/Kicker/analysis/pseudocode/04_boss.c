#include "kicker.h"
/* Body record $3260, control record $32A0 (c). The state machine works on the control record. */
extern obj boss_body, c, limb, fire[3];               /* limb $32E0; fire $32E0 $3300 $3340 */
#define boss_state   c.state
#define boss_step    c.step
#define boss_pose_no c.style                          /* 0 stand, 1 lunge, 2 strike a, 3 strike b, 4 jump */
#define cooldown     c.throws                         /* counts up while idle, stops at $FF */
#define hits_taken   c.type
extern void set_boss_pose(u8 n), place_boss_sprites(void), compact_enemy_slots(void), player_take_hit(void);
extern void assign_enemy_types(void), assign_enemy_attr2(void), round_clear_sequence(void), player_update(void), update_enemies(void);
extern void award_points_at(u8, pos, pos);
static bool left_of_boss(void) { return PIX(pl_body.x) <= PIX(boss_body.x) + 8; }       /* @9E57 */
static vel toward(vel v) { return c.dir ? -v : v; }
static void idle(void) { boss_state = boss_step = cooldown = 0; set_boss_pose(0); }

void run_boss_intro(void)                             /* @A620 [RUN] */
{
    switch (boss_intro_step) {
    case 0: boss_intro_step++; break;
    case 1: if (pl_airborne) { player_update(); update_enemies(); break; }
            if (clear_timer != 1) { round_clear_sequence(); break; }
            /* clear $3180-$33FF */ clear_timer = contact_lock = 0; boss_intro_step++; break;
    case 2: popup_score.on = popup_fx.on = 0; boss_intro_step++; break;
    case 3: midstage_timer = 0x30; boss_intro_step++; break;
    case 4: if (--midstage_timer) break;              /* @A67D */
            extern void init_boss(void), set_stage_timer(void);
            pl_damage = 0; enemies_left = 0x15; compact_enemy_slots(); init_boss(); spawn_pending = 3;
            assign_all_slots = 1; assign_enemy_attr2(); assign_enemy_types(); assign_all_slots = 0;
            stage_phase = 1; boss_intro_step = 0; pl_item_timer = item_phase = pl_facing = 0;
            set_stage_timer(); break;
    }
}

void init_boss(void)                                  /* @9B99: falls in from x $80, height $C0 */
{
    boss_round = 1;
    /* clear $3270-$332F */
    boss_body.on = 1; boss_body.type = boss_body.style = 0x0A + stage_in_loop;
    boss_body.x = SET(0x80); boss_body.y = SET(0xC0); boss_body.target_x = 0xE0; boss_body.target_y = 0xB0;
    place_boss_sprites();
}

void update_boss(void)                                /* @9D60; out of range the body walks with move_actor() */
{
    extern void boss_state_run(void), boss_choose_attack(void);
    if (boss_state == 0) {                            /* @A2C2 */
        c.in_range = pl_floor_y == boss_body.floor_y && boss_body.state == 0
                     && abs(PIX(c.x) - 7 - PIX(pl_body.x)) <= 0x3F;
    }
    boss_state_run();
    boss_choose_attack();
    if (hits_taken == 4 && !(FRAME & 2)) c.attr |= 2;                       /* @A3C7 flashes before the last hit */
}

void boss_choose_attack(void)                         /* @A304, only when idle and in range */
{
    static const u8 counter[3][3] = { { 0x27, 0x2C, 2 }, { 0x2D, 0x34, 3 }, { 0x35, 0x3F, 4 } };           /* @E45C */
    static const u8 range[6][3]   = { { 0x01, 0x14, 6 }, { 0x15, 0x24, 1 }, { 0x25, 0x29, 9 },              /* @E44A */
                                      { 0x2A, 0x31, 5 }, { 0x32, 0x36, 9 }, { 0x37, 0x40, 5 } };
    if (boss_state || !c.in_range) return;
    bool pl_left = left_of_boss(); u8 want = 0;
    if (pl_action == 6 && pl_facing == (pl_left ? 0 : 2)) want = 2;         /* kick toward the boss: dodge */
    else if (pl_airborne) {
        if (pl_action == (pl_left ? 4 : 5)) want = 3;                       /* jumping toward the boss: strike */
        else if (pl_action == 3) want = 4;                                  /* straight jump: jump as well */
    }
    if (want) {                                       /* right distance and, on every other frame, an instant answer */
        u8 d = abs(PIX(c.x) - 7 - PIX(pl_body.x));
        const u8 *r = counter[want - 2];
        if (d >= r[0] && d <= r[1] && !(FRAME & 1)) { boss_state = want; return; }
    }
    u8 d = abs(PIX(c.x) - 8 - PIX(pl_body.x));
    for (int i = 0; i < 6; i++) {
        if (d < range[i][0] || d > range[i][1]) continue;
        if (cooldown < (~difficulty & 0x1F) + 7) return;                    /* 38 frames at difficulty 0, 7 at 31 */
        u8 s = range[i][2];
        if (s == 9) {                                 /* special attack of the stage */
            static const u8 special[5] = { 0x0A, 0x0A, 9, 0x0B, 9 };
            s = special[stage_in_loop];
        }
        boss_state = s; return;
    }
}

void boss_state_run(void)                             /* @9D6B, table @E2AD */
{
    switch (boss_state) {
    case 0: case 7: if (cooldown != 0xFF) cooldown++; break;                /* 7 is served by boss_hurt() */
    case 1:                                           /* @9D7F walk up at 2.0 until $1E away, lunge for 22 frames */
        if (boss_step == 0) { boss_body.dir = left_of_boss(); boss_body.vx = boss_body.dir ? -FX(2.0) : FX(2.0); boss_step = 1; }
        else if (boss_step == 1) {
            if ((u8)(PIX(boss_body.x) + 8 - PIX(pl_body.x) + 0x1E) > 0x3C) boss_body.x += boss_body.vx;
            else { c.timer = 0x16; c.dir = boss_body.dir; set_boss_pose(1); boss_step = 2; }
        } else if (--c.timer == 0) idle();
        break;
    case 2:                                           /* @9DF2 back off about 10 pixels, speed 2.0 */
        if (boss_step == 0) { c.floor_y = PIX(c.x); c.vx = pl_facing ? -FX(2.0) : FX(2.0); boss_step = 1; }
        else { c.x += c.vx; if (!NEAR(PIX(c.x), c.floor_y, 10, 20)) boss_state = boss_step = cooldown = 0; }
        break;
    case 3: case 6:                                   /* @9E30 @9EE0 strike on the spot for 22 frames */
        if (boss_step == 0) { c.dir = left_of_boss(); c.timer = 0x16; set_boss_pose(boss_state == 3 ? 2 : 3); boss_step = 1; }
        else if (--c.timer == 0) idle();
        break;
    case 4: case 5: case 0x0A:                        /* @9E64 jump, @9EB5 jump kick, @A122 longer jump kick */
        if (boss_step == 0) { c.dir = left_of_boss(); c.vy = boss_state == 0x0A ? 0x0220 : 0x0360; set_boss_pose(4); boss_step = 1; break; }
        if (boss_state != 4) {
            c.x += toward(boss_state == 0x0A ? FX(2.5) : FX(1.75));
            if (c.vy < 0) set_boss_pose(1);           /* kicks on the way down */
        }
        c.y += c.vy;
        int f = floor_under(PIX(c.y) - 1, PIX(c.x), false);
        if (f >= 0) { boss_body.y = SET(f); boss_body.floor_y = f; idle(); } else c.vy -= 0x30;
        break;
    case 8: {                                         /* @9FC6 beaten: thrown out of the screen */
        if (boss_step == 0) {
            c.vx = pl_facing ? -FX(1.5) : FX(1.5); c.vy = FX(2.75); boss_step = 1;
            award_points_at(8, c.x, c.y);             /* 3000 points; see the [BUG] note in award_points_at() */
            break;
        }
        c.x += c.vx; c.y += c.vy; c.vy -= 0x30;
        if ((u8)(PIX(c.x) - 7) <= 2 || (u8)(PIX(c.x) - 7) >= 0xFE || PIX(c.y) <= 8) {                      /* @A016 */
            /* clear $3260-$32FF */ boss_round = 0;
            spawn_pending += enemies_left <= 3 ? 0 : enemies_left == 4 ? 1 : 2;     /* two more slots are free now */
        }
        break; }
    case 9: case 0x0B: {                              /* weapon: @A04B, @A161 */
        /* 9:   [RUN] the stage 3 and stage 5 bosses breathe fire.
         * $0B: [RUN] stage 4 boss throws an iron ball on a chain.
         * Three parts 16 pixels apart in front of the boss; one more is visible in each step. */
        static const u8 parts9[3][3] = { { 0x65, 0, 0 }, { 0x76, 0x77, 0 }, { 0x76, 0x2B, 0x77 } };        /* @E2F6 */
        static const u8 partsB[3][3] = { { 0x4F, 0, 0 }, { 0x52, 0x4F, 0 }, { 0x52, 0x52, 0x4F } };        /* @E30B */
        bool nine = boss_state == 9;
        if (boss_step == 0) c.dir = left_of_boss(); else if (--c.timer) break;
        if (boss_step == 3) { for (int i = 0; i < 3; i++) fire[i].on = 0; if (nine) boss_state = boss_step = cooldown = 0; else idle(); break; }
        for (int i = 0; i < 3; i++) {
            /* [BUG][RUN] step 0 of state 9 forgets to load the table pointer (@A053): codes 0,0,0 are used, so the
             * first small flame ($65) never shows */
            fire[i].code = nine ? parts9[boss_step][i] : partsB[boss_step][i];
            fire[i].on = fire[i].code != 0;
            fire[i].x = c.x + toward(SET((nine ? 12 : 23) + 16 * i));       /* minus 7 for the sprite offset */
            fire[i].y = c.y + SET(nine ? 14 : 8);
        }
        c.timer = boss_step == 2 ? (nine ? 0x18 : 0x10) : 4;
        boss_step++;
        break; }
    }
}

void boss_hurt(void)                                  /* @9F08 state 7 */
{
    switch (boss_step) {
    case 0: c.floor_y = PIX(c.x); c.vy = 0; c.vx = left_of_boss() ? FX(4.0) : -FX(4.0); boss_step = 1; break;
    case 1: {                                         /* slides away from the player, at least $30 */
        c.x += c.vx; c.y += c.vy; c.vy -= 0x50;       /* all five sprites */
        int f = floor_under(PIX(c.y) - 1, PIX(c.x), false);
        if (f >= 0) { c.vy = 0; c.y = SET(f); boss_body.floor_y = f;
                      if (!NEAR(PIX(c.x), c.floor_y, 0x30, 0x60)) { c.timer = 10; boss_step = 2; } }
        break; }
    case 2: if (--c.timer) { c.x += (FRAME & 2) ? SET(1) : -SET(1); break; }
            boss_state = boss_step = 0; cooldown = ~difficulty & 0x1F;       /* exactly 7 frames short of the limit in
                                                                                boss_choose_attack(): same pause at every difficulty */
            set_boss_pose(0); break;
    }
}

void boss_hit_test(void)                              /* @7D8C */
{
    extern obj *attack_object(int n);
    if (boss_state > 6) return;                       /* no hits while reacting or using a weapon */
    int sources = attack_source == 3 ? 2 : 1;
    for (int s = 0; s < sources; s++)
        for (int i = 0; i < 11; i++) {
            obj *o = &sprites[11 + i], *w = attack_object(s);               /* $3260 onward */
            if (!NEAR(PIX(o->x), PIX(w->x), 10, 20) || !NEAR(PIX(o->y), PIX(w->y), 10, 20) || !o->on) continue;
            if (i >= 5) {                             /* @7E79 projectile and the like: 500 points */
                if (o->hit & 0xC0) continue;
                o->hit |= 0xC0; award_points_at(4, o->x, o->y + SET(0x10)); return;
            }
            boss_step = cooldown = 0; boss_body.state = 0; limb.on = fire[1].on = fire[2].on = 0;
            if (++hits_taken >= 5) { boss_round = 2; boss_state = 8; set_boss_pose(0); } else boss_state = 7;
            award_points_at(6, o->x + SET(8), o->y + SET(0x10));
            return;
        }
}

void check_boss_attack_hit(void)                      /* @9A42, box by state and side, table @E05D */
{
    extern bool boss_box_hit(u8 state, u8 dir);
    if (boss_round != 1 || pl_airborne || boss_state > 6) return;           /* touching the boss hurts in states 0-6 */
    if (!boss_box_hit(boss_state, c.dir)) return;
    pl_knock_left = PIX(pl_body.x) < PIX(c.x);
    if (contact_lock) return;
    contact_lock++; pl_action = 0; player_take_hit();
}
