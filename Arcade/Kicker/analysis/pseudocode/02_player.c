#include "kicker.h"
extern void attack_test_enemies(void), shot_test_enemies(void), damage_popup(void), update_orbit(obj *);
extern void act_kick(void), act_tumble(void), act_fall(void), player_die(void), award_points_at(u8 index, pos x, pos y);
extern void act_walk(int dir), jump_kick(void), stand(void), boss_hit_test(void);

enum { A_IDLE, A_FLOOR_UP, A_FLOOR_DOWN, A_JUMP, A_RIGHT, A_LEFT, A_KICK, A_JUMP2, A_TUMBLE, A_FALL, A_STAGGER };

/* Movement constants (pixels per frame): walk 1.5; jump 3.0 with gravity $28/256; up one floor 5.5 with $38/256;
 * drop one floor 1.0 with $30/256; knocked down 2.5 with $30/256; staggering back 3.0. */

void player_update(void)                              /* @761C */
{
    if (pl_damage == 3) { /* one unit left: the player's colour flashes (bit 2 of the frame counter) */ }
    extern void item_object_update(void), player_control(void), item_action(void);
    if (pl_item_timer) {                              /* @8737 holding an item */
        if (item_type == 2)      { item_mode = 2; player_control(); }       /* shoots */
        else if (item_type == 3) { item_mode = 3; player_control(); }       /* orbits around the player */
        else item_action();                           /* type 1: carried weapon, own action table @C1CD */
    } else {
        if (item_phase) item_object_update();         /* item in the air */
        player_control();
    }
    /* @7650 bonus object: first wave only, once per round, after two hits on the first enemy slot */
    if (!stage_phase && flyby_state != 2) {
        if (!flyby_active && special_hit_count == 2) {
            flyby[0].on = 1; flyby[0].x = SET(0x10); flyby[0].y = SET(PIX(pl_body.y) + 8);
            flyby_active = flyby_state = 1;
            post_task(TASK_SCORE, 5);
        }
        if (flyby_active) {
            if (PIX(flyby[0].x) <= 0xE8) { flyby[0].x += FX(1.25); flyby[1].x = flyby[0].x + SET(0x10); }
            else { flyby_state = 2; flyby_active = 0; flyby[0].on = flyby[1].on = 0; special_hit_count = 0; }
        }
    }
}

void player_control(void)                             /* @7EA4 */
{
    if (item_type == 3 && !item_phase && item_mode == 3) {
        update_orbit(&item); attack_source = 2; shot_test_enemies();        /* radius $20, @9C26 */
    }
    if (shot_fire_req && !item_phase && item_mode == 2) {
        /* @7EE4 two shots, one to each side, 4 pixels per frame; a new pair starts with the kick button */
        attack_source = 3; shot_test_enemies();
    }
    if (pl_action == A_IDLE && !pl_airborne) {
        pl_vel_y = FX(3.0); pl_vel_y_up = FX(5.5); pl_floor_y = PIX(pl_body.y);
    }
    u8 pressed = ~ctrl_play_old & ctrl_play;          /* requests stay latched until used */
    if (pressed & (C_LEFT | C_RIGHT | C_UP | C_DOWN)) pl_walk_start = 1;
    if (pressed & C_JUMP) pl_jump_req = 1;
    if (pressed & C_KICK) pl_kick_req = 1;

    extern void act_idle_walk(void), act_floor_up(void), act_floor_down(void), act_jump(void), act_hit_stagger(void);
    switch (pl_action) {                              /* player_state_tbl @C1B7 */
    case A_IDLE:       act_idle_walk();   break;
    case A_FLOOR_UP:   act_floor_up();    break;
    case A_FLOOR_DOWN: act_floor_down();  break;
    case A_JUMP: case A_JUMP2: act_jump(); break;
    case A_RIGHT:      act_walk(+1);      break;
    case A_LEFT:       act_walk(-1);      break;
    case A_KICK:       act_kick();        break;
    case A_TUMBLE:     act_tumble();      break;
    case A_FALL:       act_fall();        break;
    case A_STAGGER:    act_hit_stagger(); break;
    }
}

void act_idle_walk(void)                              /* @7FCF: up/down win over left/right, those over the buttons */
{
    extern void act_floor_up(void), act_floor_down(void), act_jump(void);
    if (ctrl_play & C_UP) {
        if (pl_floor_y != 0xA0) act_floor_up(); else act_jump();            /* top floor: ordinary jump */
    } else if ((ctrl_play & C_DOWN) && pl_floor_y != 0x20) act_floor_down();
    else if (!(ctrl_play & C_DOWN) && (ctrl_play & C_LEFT))  act_walk(-1);
    else if (!(ctrl_play & C_DOWN) && (ctrl_play & C_RIGHT)) act_walk(+1);
    else if (pl_jump_req) act_jump();
    else if (pl_kick_req) act_kick();
}

void act_walk(int dir)                                /* @81C4 right, @81E8 left; also used to steer a jump */
{
    pl_action = dir > 0 ? A_RIGHT : A_LEFT;
    pl_facing = dir > 0 ? 0 : 2;
    camera_target_x = PIX(pl_body.x);
    if (dir > 0 ? PIX(pl_body.x) <= 0xE7 : PIX(pl_body.x) >= 0x18) pl_body.x += dir * FX(1.5);
    if (!pl_airborne && floor_under(PIX(pl_body.y) - 1, PIX(pl_body.x), false) < 0) {
        pl_action = A_IDLE; act_tumble(); return;     /* walking off an edge costs a damage unit on landing */
    }
    extern void jump_move(void);
    if (pl_jump_req || pl_kick_req == 2) { jump_move(); return; }
    pl_action = A_IDLE; pl_airborne = 0;
    if (pl_kick_req) act_kick();
}

void jump_move(void)                                  /* @8280 */
{
    pl_airborne = 1;
    pl_body.y += pl_vel_y;                            /* skipped above height $F0 */
    pl_vel_y -= 0x28;
    if (pl_vel_y < 0) {
        int f = floor_under(PIX(pl_body.y) - 1, PIX(pl_body.x), false);
        if (f >= 0) {
            pl_body.y = SET(f); pl_airborne = pl_jump_req = 0;
            if (!pl_act_phase && pl_kick_req) pl_kick_req = 2;              /* unfinished kick goes on */
            else pl_action = pl_act_phase = pl_kick_req = 0;
        }
    }
    if (pl_kick_req) jump_kick();
}

void act_floor_up(void)                               /* @8024 */
{
    pl_action = A_FLOOR_UP; pl_airborne = 1;
    pl_body.y += pl_vel_y_up;  pl_vel_y_up -= 0x38;
    /* lands as in jump_move once the speed is negative; the kick button starts jump_kick */
}

void act_floor_down(void)                             /* @80CE */
{
    if (!pl_airborne) { pl_action = A_FLOOR_DOWN; pl_vel_y = FX(1.0); }
    pl_airborne = 1;
    pl_body.y += pl_vel_y;  pl_vel_y -= 0x30;
    if (pl_vel_y >= 0 && PIX(pl_body.y) >= (u8)(pl_floor_y - 8) && !(ctrl_play & C_DOWN)) {
        pl_body.y = SET(pl_floor_y); pl_airborne = 0; stand(); return;      /* released early: cancelled */
    }
    /* more than 12 below the starting floor: lands on the next floor as in jump_move */
}

void act_kick(void)                                   /* @83E7 */
{
    if (item_mode == 2 && !pl_act_timer) { shot_fire_req = 1; return; }     /* fires instead of kicking */
    if (pl_action != A_KICK) { pl_action = A_KICK; pl_act_timer = 12; pose(0x18, 0x10); sound(0x08); }
    pl_act_timer--;
    if (pl_act_timer <= 10 && pl_act_timer > 3) {     /* foot out for 7 frames, tested on each of them */
        pose(0x19, 0x11);
        pl_limb.on = 1; pl_limb.y = pl_body.y + SET(8);
        pl_limb.x = pl_body.x + (pl_facing ? -SET(0x10) : SET(0x10));
        attack_source = 1; hit_test_mode = 1; attack_test_enemies();
    } else if (pl_act_timer <= 3) {
        pl_limb.on = 0;
        if (pl_act_timer == 0) { pl_kick_req = 0; pl_action = A_IDLE; stand(); }
    }
}

void jump_kick(void)                                  /* @8322: same with timer $13, foot out at 16..4 */
{
    if (item_mode == 2 && !pl_act_timer) { act_kick(); return; }
    if (pl_act_phase) return;                         /* one kick per jump */
    if (!pl_act_timer) { pl_act_timer = 0x13; sound(0x08); }
    pl_act_timer--;
    if (pl_act_timer <= 16 && pl_act_timer > 3) { attack_source = 1; hit_test_mode = 1; attack_test_enemies(); }
    if (pl_act_timer == 0) { pl_kick_req = 0; pl_act_phase = 1; if (!pl_airborne) stand(); }
}

/* ---- being hit */
void player_take_hit(void)                            /* @8626; the callers have set contact_lock and pl_action = 0 */
{
    if (pl_hit_by_shot) {                             /* boss flame, or a projectile while airborne */
        pl_vel_y = FX(2.5); pl_act_phase = 1; act_fall(); return;           /* damage is taken on landing */
    }
    if (pl_damage == 3) { player_die(); return; }     /* so the fourth hit is fatal */
    if (pl_action != A_STAGGER) {
        pl_damage++; damage_popup();
        pl_action = A_STAGGER; pl_airborne = 10; pl_act_timer = 16; pose(0x1F, 0x17);
    }
    extern void act_hit_stagger(void); act_hit_stagger();
}

void act_hit_stagger(void)                            /* @866D */
{
    if (pl_act_timer >= 8) {                          /* pushed 3 pixels per frame, turned round at the borders */
        pl_facing = pl_knock_left ? 2 : 0;
        pl_body.x += pl_knock_left ? -FX(3.0) : FX(3.0);
        if (floor_under(PIX(pl_body.y) - 1, PIX(pl_body.x), false) < 0) { pl_action = 0; pl_act_timer = 0; act_tumble(); return; }
    }
    if (--pl_act_timer == 0) { pl_action = pl_airborne = pl_knock_left = pl_jump_req = pl_kick_req = 0; pl_hit_grace = 0x20; }
}

void act_tumble(void)                                 /* @84D4 off an edge */
{
    if (pl_action != A_TUMBLE) {                      /* first time: hang in the air for $30 frames */
        pl_action = A_TUMBLE; pl_airborne = contact_lock = 1; pl_act_timer = 0x30; pl_act_phase++;
    }
    if (pl_damage == 4) { pl_dead = 1; player_die(); return; }              /* @858C */
    if (--pl_act_timer) return;
    if (pl_act_phase == 2) {                          /* lay on the floor for $20 frames: get up (@85EB) */
        pl_action = pl_act_phase = pl_airborne = pl_jump_req = pl_kick_req = pl_hit_by_shot = 0; pl_hit_grace = 0x20;
    } else { pl_action = 0; pl_vel_y = FX(1.0); act_fall(); }
}

void act_fall(void)                                   /* @854F */
{
    pl_action = A_FALL; pl_airborne = 1;
    pl_body.y += pl_vel_y;  pl_vel_y -= 0x30;
    int f = floor_under(PIX(pl_body.y) - 1, PIX(pl_body.x), false);
    if (f >= 0 && f <= pl_floor_y) {                  /* @8576 */
        pl_body.y = SET(f); pl_act_timer = 0x20; pl_act_phase++; pl_action = A_TUMBLE;
        pl_damage++; damage_popup();
    }
}

void player_die(void)                                 /* @8723 */
{
    round_end_flag = 1;                               /* picked up by update_round_timers */
    if (boss_round == 2) boss_round = 0;
    item.on = contact_lock = 0;
}

/* ---- hitting */
void attack_test_enemies(void)                        /* @7915; the shot version @7C9E uses an 11 pixel window */
{
    if (round_end_flag) return;
    bool with_item = hit_test_mode == 2 || pl_item_timer || item_mode == 1;
    obj *w = with_item ? &item : &pl_limb;
    int n = boss_round ? 6 : 17;                      /* records from $31A0: enemies, then boss parts / bonus / hazards */
    for (int i = 0; i < n; i++) {
        obj *o = &sprites[5 + i];
        bool y_ok = with_item ? NEAR(PIX(o->y), PIX(w->y), 14, 28) : NEAR(PIX(w->y) - 8, PIX(o->y), 8, 16);
        if (!NEAR(PIX(o->x), PIX(w->x), 14, 28) || !y_ok) continue;
        if (!o->on || o->state == ST_IN_DOOR || (o->hit & 0xC0)) continue;
        if (flyby_active && (o == &flyby[0] || o == &flyby[1])) {           /* @76D4 1000 points, once */
            if (flyby[1].code != 0x50) post_task(TASK_SCORE, 7);
            return;
        }
        bool airborne = pl_airborne != 0;
        if (pl_item_timer || (with_item && airborne)) {
            o->hit |= pl_facing ? 0x70 : 0x50;        /* thrown straight away. The test of $2A88 bit 7 that would give
                                                         $60 / $40 never succeeds: only zero is ever stored there */
        } else {
            if (!item_phase && i < 2) { item_phase = 1; special_hit_count++; }        /* first slot carries the item */
            else if (!item_throw_timer) special_hit_count = 0;
            o->hit |= pl_facing ? 0xB0 : 0x90;        /* thrown in an arc */
            if (combo_timer) combo_hit = 1; else { combo_timer = 16; combo_hit = 0; }
        }
        last_hit_x = o->x; last_hit_y = o->y;         /* @7A80 */
        u8 idx = airborne ? 4 : 1;
        if (item_mode != 1 && combo_hit) idx = 6;     /* second enemy within 16 frames */
        award_points_at(idx, o->x, o->y + SET(0x10));
        return;                                       /* one enemy per call */
    }
    if (boss_round) boss_hit_test();
}

void award_points_at(u8 index, pos x, pos y)          /* @7AA1 */
{
    if (!hurry_active && (combo_hit || !popup_score.on)) {
        popup_score.on = 1; popup_score.x = x; popup_score.y = y;           /* and the impact flash */
        popup_points_index = index;
    }
    /* [BUG][RUN] When a popup is still shown, or during the time warning, the new index is dropped and the points of
     * the previous award are added again. The 3000 points for beating the boss (index 8) are asked for right after
     * the last hit has opened its popup: in 6 of 6 observed cases 1000 or 200 points were added instead. */
    post_task(TASK_SCORE, popup_points_index + 1);    /* 1: 200, 4: 500, 6: 1000, 8: 3000 points */
    combo_hit = 0;
}

/* ---- item (power-up) life cycle; item_phase 0 none, 1 released, 2 flying, 3 expired, 4 leaving, 5 thrown */
void item_object_update(void)                         /* @775D */
{
    if (item_phase == 1 || item_phase == 3) {         /* @7778 */
        item_vel_y = pl_floor_y == 0xA0 ? FX(5.0) : FX(6.0);
        /* starts at the enemy (type 1) or at the player (types 2, 3 and when expiring) */
        if (item_type == 0 || item_type == 4) item_type = 1;
        if (item_phase == 3) { item_mode = 0; orbit_started = 0; }
        item_phase++;
    }
    if (item_mode == 1) {                             /* @783C thrown weapon: 4.5 pixels per frame, hits enemies */
        if (!item_throw_timer) { pl_item_timer = 0; item_phase = 3; }
        item.x += pl_facing ? -FX(4.5) : FX(4.5);
        hit_test_mode = 2; attack_source = 2; attack_test_enemies();
    } else {
        item.y += item_vel_y; item_vel_y -= 0x30;
        item.x += (pl_facing ? 1 : -1) * (item_phase == 4 ? FX(2.0) : FX(1.0));
    }
    if (PIX(item.x) > 0xF8 || PIX(item.x) < 8 || PIX(item.y) <= 0x10) {     /* @787D missed */
        item_type++;                                  /* the next one will be of the next type: 1, 2, 3, 1 ... */
        item.on = item_phase = pl_item_timer = item_mode = 0;
    } else if (item_vel_y < 0 && NEAR(PIX(item.x), PIX(pl_body.x), 13, 26) && NEAR(PIX(item.y), PIX(pl_body.y), 13, 27)) {
        pl_item_timer = item_type == 1 ? 0x90 : 0x60; /* @78C9 caught; counts every second frame */
        if (item_type == 1 && !item_throw_timer) item_throw_timer = 0x90;
        item_phase = shot_fire_req = item_mode = 0;
    }
}
/* With the carried weapon (type 1) the actions are the same except: the kick is a swing (@8C34, 10 frames, tested on
 * every frame, afterwards the weapon is thrown: item_mode 1, item_phase 5); in the air the swing lasts 25 frames
 * (@8B1A); tumbling loses the weapon (@8CD6). */

/* ---- end of a wave: each remaining energy unit gives 1000 points (score 7), one unit per 16 frames */
void round_clear_sequence(void)                       /* @7B38 */
{
    if (!clear_timer) { clear_timer = contact_lock = 0xD0; clear_damage_saved = pl_damage; pl_limb.on = item.on = shot2.on = 0; }
    if (pl_damage != 4) {
        if (pl_damage != 0 && (FRAME & 15)) return;
        if (++pl_damage != 4) { post_task(TASK_SCORE, 7); return; }
    }
    clear_timer--;                                    /* victory pose from $C0 on, jingle at $A0, finished at 1 */
}
