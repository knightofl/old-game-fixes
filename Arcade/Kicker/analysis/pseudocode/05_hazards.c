#include "kicker.h"
extern u8 boss_state, boss_substate; extern obj boss_body, fire[4];
extern void player_take_hit(void), check_round_clear(void), update_time_limit(void), step_wave(obj *);
static const u8 rate_mask[32] = {                     /* @E28D */
    0xFF, 0xFF, 0x7F, 0x7F, 0x3F, 0x7F, 0x3F, 0x3F, 0x1F, 0x1F, 0x3F, 0x3F, 0x3F, 0x1F, 0x1F, 0x3F,
    0x1F, 0x1F, 0x1F, 0x0F, 0x3F, 0x1F, 0x0F, 0x1F, 0x0F, 0x0F, 0x0F, 0x07, 0x07, 0x07, 0x07, 0x03 };

void stage_hazards(void)                              /* @AFA1 */
{
    extern void enemies_try_throw(void), boss_try_throw(void), update_shots(void), spawn_bird(void), check_fire_hit(void);
    extern void check_shot_hits(void), check_all_enemies_gone(void);
    if (!round_end_flag && PIX(pl_body.y) <= 0x10) round_end_flag = 1;      /* @B020 */
    check_round_clear();
    /* @B2EE if every active enemy has a non-zero route, the first one gets route 0: someone always goes for the player */
    enemies_try_throw(); boss_try_throw(); update_shots(); spawn_bird();
    check_fire_hit(); check_shot_hits(); check_all_enemies_gone(); update_time_limit();
}

static bool facing_far_player(const obj *o)           /* on the player's floor, looking at the player, $50 or more away */
{
    int d = PIX(o->x) - PIX(pl_body.x);
    return PIX(o->y) == pl_floor_y && o->dir == (d >= 0 ? 2 : 0) && (u8)(d + 0x50) > 0xA0;
}

void enemies_try_throw(void)                          /* @B095 */
{
    extern bool throw_shot(enemy *);
    if (difficulty < 6 || boss_state == 9 || boss_state == 0x0B) return;
    /* [BUG][RUN] the mask is looked up with boss_state instead of the difficulty (compare boss_try_throw). Without a
     * boss that byte is the state of the fifth enemy, so the throwing rate depends on what that enemy is doing. */
    u8 i = boss_state; if (i > 0x1F) i = 0x1F;
    if (FRAME & rate_mask[i]) return;
    for (int k = 0; k < (boss_round ? 3 : 5); k++) {
        obj *o = &en[k].a;
        if (!o->on || (o->hit & 0x12) || o->throws >= 2 || !facing_far_player(o)) continue;
        if (throw_shot(&en[k])) o->throws++;          /* [INFERRED] meant as a limit of two, but the contact
                                                         test clears it on every frame the enemy is not next to the player */
        return;
    }
}

bool throw_shot(enemy *e)                             /* @B107 */
{
    if (e->a.state >= 0x10 || (u8)(PIX(e->a.x) + 0x18) < 0x30) return false;
    for (int i = 0; i < 4; i++) {
        obj *s = &shot[i];
        if (s->on || s->target_x) continue;           /* target_x (+16) here means "waiting for the throw pose to end" */
        s->state = 0; s->type = 0; s->target_x = 1; s->x = e->a.x; s->y = SET(PIX(e->a.y) + 4);
        s->vx = e->a.dir ? -FX(2.5) : FX(2.5); s->vy = 0; s->style = 16;
        s->route = PIX(e->a.x) + 0x80 + (e->a.dir ? 1 : 0);                 /* end point: half a screen away */
        e->a.saved_state = e->a.state; e->a.state = ST_POSE_THROW; e->a.timer = 16;    /* appears in pose_ended() */
        return true;
    }
    return false;
}

void boss_try_throw(void)                             /* @B373 */
{
    if (boss_round != 1 || stage_in_loop == 2 || stage_in_loop == 3 || difficulty <= 4) return;
    if ((FRAME & rate_mask[difficulty > 0x1F ? 0x1F : difficulty]) || !boss_body.on || !facing_far_player(&boss_body)) return;
    /* like throw_shot() with the fixed slot shot[3] and a pose of $20 frames, @B3C7 */
}

void update_shots(void)                               /* @B1A0 */
{
    if (boss_round != 1 && !enemies_left) shot[0].on = 0;
    for (int i = 0; i < 4; i++) {
        obj *s = &shot[i];
        if (!s->on || s->aux) continue;
        if (!s->step && s->type != 9) {
            if (s->state == 0) {
                step_anim(s); s->x += s->vx;
                if ((u8)(PIX(s->x) + 10) < 20) { s->on = s->hit = 0; continue; }       /* off the screen */
                if (NEAR(PIX(s->x), s->route, 16, 32)) { s->hit = 0xC0; s->state = 1; s->code = 0x20; continue; }   /* end point */
            } else if (s->style <= 16 && --s->style) continue;              /* stays 16 more frames, then goes (hit = $C0) */
        }
        if (s->hit & 0xC0) s->on = s->hit = 0;        /* also when the player has kicked it away */
    }
}

void check_shot_hits(void)                            /* @B030 */
{
    for (int i = 0; i < 4; i++) {
        obj *s = &shot[i]; u8 w = s->type == 9 ? 10 : 6;
        if (!s->on || (u8)(PIX(s->x) - PIX(pl_body.x) + w) > 2 * w) continue;
        if ((u8)(PIX(s->y) - PIX(pl_body.y) + 8) > 0x1B) continue;
        pl_hit_by_shot = pl_airborne ? 1 : 0;         /* in the air: knocked down instead of staggering */
        pl_knock_left = 0;
        if (s->aux) continue;
        pl_knock_left = PIX(pl_body.x) < PIX(s->x);
        if (contact_lock) return;
        pl_action = 0; contact_lock++; s->on = 0; player_take_hit();
        return;
    }
}

void check_fire_hit(void)                             /* @B20D flame or iron ball, only when fully extended */
{
    if ((boss_state != 9 && boss_state != 0x0B) || boss_substate != 3) return;
    for (int i = 0; i < 3; i++) {                     /* $32E0, $3300, $3340 */
        if (!fire[i].on || (u8)(PIX(fire[i].x) - PIX(pl_body.x) + 12) > 24) continue;
        if ((u8)(PIX(fire[i].y) - PIX(pl_body.y) + 5) > 0x19) continue;
        pl_knock_left = PIX(pl_body.x) < PIX(boss_body.x);
        if (contact_lock) return;
        pl_action = 0; contact_lock++; pl_hit_by_shot = 1; player_take_hit();          /* always a knock-down */
        return;
    }
}

/* ---- bird with a rock [RUN]: from the second loop on, tried every 256 frames */
void spawn_bird(void)                                 /* @B27D */
{
    obj *rock = &shot[0];
    if (!loop_count || FRAME || bird.on) return;
    bird.on = 1; bird.type = 8; bird.state = 0; bird.x = SET(0x10); bird.y = SET(0xE0); bird.vx = FX(1.0);
    if (boss_state == 9 || rock->on || rock->target_x) return;              /* a bird without a rock */
    bird.state = 1;                                   /* carrying */
    rock->on = 1; rock->type = 9; rock->state = 0; rock->vy = -FX(3.0);
    rock->x = bird.x; rock->y = bird.y - SET(12);
}

void update_hazards(void)                             /* @920F */
{
    obj *rock = &shot[0];
    if (!boss_round && !enemies_left) return;
    if (bird.on) {
        if ((u8)(PIX(bird.x) + 8) < 16) bird.on = bird.state = 0;
        else {
            if (bird.state && (u8)(PIX(bird.x) + 0x18) >= 0x30 && (u8)(PIX(pl_body.x) - PIX(bird.x) + 8) <= 16) {
                bird.state = 0; rock->state++;        /* within 8 pixels of the player: let go */
            }
            step_wave(&bird);                         /* sine path @9CD6 */
        }
    }
    if (rock->on && rock->type == 9 && !rock->aux) {  /* @9266 */
        if (!rock->state) { rock->x = bird.x; rock->y = bird.y - SET(12); }
        else { rock->y += rock->vy; if (PIX(rock->y) <= 8) rock->on = rock->state = 0; }
    }
}

void check_all_enemies_gone(void)                     /* @B31D safety net against an empty screen */
{
    for (int i = 0; i < 5; i++) if (en[i].a.on) { idle_spawn_timer = 0; return; }
    if (enemies_left) {
        if (spawn_pending) { idle_spawn_timer = 0; return; }
        if (++idle_spawn_timer < 0xF0) return;
        spawn_pending = enemies_left;
    }
    boss_round = 0; idle_spawn_timer = 0;             /* the boss body counts as an enemy here */
}
