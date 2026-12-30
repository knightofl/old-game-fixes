/*
 * Vigilante (Japan) (En).pce - 플레이어 상태 머신 (Phase 3)
 * analysis/phase2/listing.txt 의 디스어셈블을 손으로 옮긴 C 형태 의사코드. 디컴파일러 출력 아님.
 * 이동·점프·공격 tick, $30 생성, $3C-$3F 는 실행으로 확인 (VERIFY.md). 그 외는 정적 분석만.
 * 이름은 주소 기반이며, 주석의 동작 이름(서기/걷기 등)은 INFERRED.
 *
 * 1 tick = 객체 핸들러 1회 호출. X = 플레이어 객체 슬롯. o.* = 객체 배열 필드.
 * 상태 번호 = o.type ($2911,X). 핸들러 표 $6C80.
 */

/* ---- 입력 ($4C83) ---------------------------------------------------- */
enum { I = 0x01, II = 0x02, SEL = 0x04, RUN = 0x08, UP = 0x10, RIGHT = 0x20, DOWN = 0x40, LEFT = 0x80 };
/* I = 킥, II = 펀치 */

typedef struct { u8 cur, buf, pressed; } Pad;
Pad read_4C83(void) {
    Pad p;
    p.cur     = (ZP_5D /*held*/ & (LEFT|DOWN|RIGHT)) | (ZP_67 /*new*/ & (UP|SEL|II|I));
    p.pressed = ZP_67;              /* $22 */
    p.buf     = ZP_07;  ZP_07 = 0;  /* $23: 지난 소비 이후 눌린 것(선입력) */
    if (p.cur & SEL) p.cur = SEL;   /* $E1C7 이 Select 를 지우므로 통상 도달 안 함 (INFERRED) */
    return p;
}

/* ---- 상태 플래그 o.flags ($2D01,X), 적에게는 $27C6 으로 공개 ----------- */
enum { F_STRUGGLE = 0x01, F_WALK = 0x02, F_CROUCH = 0x04, F_AIR = 0x08,
       F_HURT = 0x10, F_PUNCH = 0x20, F_GRABBED = 0x40, F_KICK = 0x80 };

/* ---- 공통: 상태 진입 ($4E7E) ----------------------------------------- */
void enter_4E7E(u8 a, u8 flags /* $22 */) {
    if (!(a & 0x80)) o.cnt = 0;               /* $2CC2 */
    o.speed = a & 0x0F;                       /* $2C83 */
    if (o.prev_flags /* $2D40 */ != flags) g_27C7++;
    o.flags = o.prev_flags = g_27C6 = flags;  /* $2D40 덮어쓰기 = 적중 latch 해제 */
    draw_4D75();
}

/* draw_4D75 -> $4D91: cnt 의 상위 nibble 로 프레임 선택 -> 그림 + 피격/공격 상자 계산,
 * 그 뒤 cnt += (speed & anim_header & 0x0F).  상자 형식은 player_anims.txt 참조. */

/* ---- 물리 ($4845) ---------------------------------------------------- */
/* x,y: 1/16 px 고정소수점. y 는 위쪽이 +, 지면 y = 0x0B00 (176 px). */
void physics_4845(void) {
    u16 nx = o.x + (s8)o.vx;                                  /* $2B09 */
    if (!(o.attr & 0x01) && (hi(nx) < stage_min_270B || hi(nx) >= stage_max_270C))
        nx = o.x;                                             /* 스테이지 경계 */
    o.x = nx;
    o.y += (s8)o.vy;                                          /* $2B48 */
    update_screen_pos_49C7();
    if (!(o.attr & 0x02)) camera_follow_48E8();
}

void steer_4AFF(void) {                      /* 좌우 입력 -> vx, 방향 */
    u8 d = ZP_5D & (LEFT|RIGHT);
    o.vx = 0;
    if (!d) return;
    o.vx = (d & LEFT) ? -0x13 : +0x13;       /* 0x13 = ROM $4000, 1.1875 px/tick */
    face_4AEE(o.vx);                         /* attr bit7 = 왼쪽 */
}

void set_vx_forward_4A3A(s8 v) { o.vx = (o.attr & 0x80) ? -v : v; }
void block_4A87(void)          { if (g_27D6 & 0x04) o.vx = 0; }   /* $6996: 앞의 적이 막음 */

/* ---- 지상 상태의 사건 검사 ($4A96/$4AA3) -------------------------------- */
/* false 를 반환하면 이번 tick 은 반응 상태로 넘어갔으므로 입력을 읽지 않는다. */
bool events_4A96(void) {
    if (!(o.flags & 0xFC)) {
        if (g_27CA & 0x08) { stage_clear_431B(); return false; }
        if (g_27CA & 0x10) { die_42C6();         return false; }  /* $F9FA 가 설정 (시간 초과로 INFERRED) */
    }
    if (!zone_40B3()) { fall_42A0(); return false; }  /* stage 4, x 1352..1392 px */
    u8 ev = g_27D6;  g_27D6 = 0;
    if (ev & 0x01) { hit_4159();        return false; }  /* 일반 타격 */
    if (ev & 0x02) { grab_drain_40E4(); return false; }  /* 지속 피해 잡기 -> $2A */
    if (ev & 0x08) { grab_hold_4103();  return false; }  /* 붙잡기 -> $28 */
    if (ev & 0x10) { grab_lift_412D();  return false; }  /* 들어올리기 -> $2B */
    return true;
}

/* ---- 공통 전이 ------------------------------------------------------- */
void to_stand_4A54(void)  { o.type = 0x20; o.anim = 0xC039; enter_4E7E(0x80, 0); }
void to_walk_4A6A(void)   { o.vy = 0; o.type = 0x21; o.anim = 0xC039; enter_4E7E(0x84, F_WALK); }
void to_crouch_4B17(void) { o.type = 0x22; o.anim = weapon_2757 ? 0xC12E : 0xC0E5; enter_4E7E(0x0F, F_CROUCH); }
void to_recover_4C2B(void){ if (o.flags & F_CROUCH) to_crouch_4B17();
                            else { o.type = 0x23; o.anim = 0xC04D; enter_4E7E(0x00, 0); } }
void to_jump_4B3E(void) {
    o.jump_v0 /*$2EF9*/ = 0x3B;  o.gravity /*$2D7F*/ = -4;  o.vy = 0;
    o.type = 0x2C; o.anim = 0xC082; enter_4E7E(0x0F, F_AIR);
}
void to_kick_4BF2(void) {                    /* I */
    sound(0x1F); g_27D8 = g_27D9 = 0;
    u8 f = F_KICK | (o.flags & F_CROUCH);
    o.type = 0x25; o.anim = (f & F_CROUCH) ? 0xC0E8 : 0xC071;
    enter_4E7E(0x0F, f);
}
void to_punch_4B6A(void) {                   /* II */
    o.type = 0x24;  sound(weapon_2757 ? 0x1E : 0x1F);  g_27D8 = g_27D9 = 0;
    u8 f = o.flags;
    if (!(f & F_PUNCH)) {                    /* 첫 타 */
        g_275F = 0;
        f = F_PUNCH | (f & F_CROUCH);
        o.anim = (f & F_CROUCH) ? (weapon_2757 ? 0xC131 : 0xC0F9)
                                : (weapon_2757 ? 0xC11D : 0xC050);
        o.cnt = 0;
    } else {                                 /* 연타: 다음 4프레임 묶음으로 */
        g_275F++;
        o.cnt = (o.cnt + 0x40) & 0xC0;
    }
    o.cmp /*$3034*/ = o.cnt;
    enter_4E7E(0x8F, f);                     /* flags 동일해도 적중 latch 는 해제 */
}

/* ---- $20 서기 ($4F3D) ------------------------------------------------- */
void st20(void) {
    screen_pos_4DF1();
    if (!events_4A96()) return;
    Pad p = read_4C83();
    if      (p.cur & DOWN)         to_crouch_4B17();
    else if (p.cur & UP)           to_jump_4B3E();
    else if (p.cur & II)           to_punch_4B6A();
    else if (p.cur & I)            to_kick_4BF2();
    else if (p.cur & (LEFT|RIGHT)) to_walk_4A6A();
    else draw_4D75();
}

/* ---- $21 걷기 ($4F73) ------------------------------------------------- */
void st21(void) {
    block_4A87();  physics_4845();  steer_4AFF();   /* vx 는 다음 tick 에 적용 */
    if (!events_4A96()) return;
    Pad p = read_4C83();
    if      (p.cur & DOWN)         to_crouch_4B17();
    else if (p.cur & UP)           to_jump_4B3E();
    else if (p.cur & II)           to_punch_4B6A();
    else if (p.cur & I)            to_kick_4BF2();
    else if (p.cur & (LEFT|RIGHT)) draw_4D75();
    else to_stand_4A54();
}

/* ---- $22 앉기 ($4FAF) ------------------------------------------------- */
void st22(void) {
    screen_pos_4DF1();  steer_4AFF();               /* physics 없음: 방향만 바뀜 */
    if (!events_4A96()) return;
    Pad p = read_4C83();
    if      (p.buf & UP)      to_jump_4B3E();
    else if (!(p.cur & DOWN)) to_stand_4A54();
    else if (p.cur & II)      to_punch_4B6A();
    else if (p.cur & I)       to_kick_4BF2();
    else draw_4D75();
}

/* ---- $23 공격 후 자세 ($4FE5) ------------------------------------------ */
void st23(void) {
    screen_pos_4DF1();  steer_4AFF();
    if (!events_4A96()) return;
    if (o.cnt & 0x80) { to_stand_4A54(); return; }  /* speed 0 이므로 통상 미도달 (INFERRED) */
    Pad p = read_4C83();
    if      (p.buf & UP)   to_jump_4B3E();
    else if (p.cur & DOWN) to_crouch_4B17();
    else if (p.cur & II)   to_punch_4B6A();
    else if (p.cur & I)    to_kick_4BF2();
    else if ((p.cur & (LEFT|RIGHT)) && !(p.pressed & (LEFT|RIGHT))) to_stand_4A54();
    else draw_4D75();
}

/* ---- $24 펀치 ($5035) -------------------------------------------------- */
void st24(void) {
    screen_pos_4DF1();  steer_4AFF();
    u8 c = o.cnt, fell = (c ^ o.cmp) & ~c;  o.cmp = c;
    if (fell & 0x40) { to_recover_4C2B(); return; }        /* cnt bit6 1->0 = 8프레임 끝 */
    if (!(c & 0x20)) { draw_4D75(); return; }              /* 연계 창: 프레임 묶음의 뒤쪽 2프레임 */
    if (!events_4A96()) return;
    Pad p = read_4C83();
    if      (p.buf & UP)                            to_jump_4B3E();
    else if (!!(p.cur & DOWN) != !!(o.flags & F_CROUCH)) to_crouch_4B17(); /* 자세 변화: $4A4D */
    else if (p.buf & I)                             to_kick_4BF2();
    else if (p.buf & II)                            to_punch_4B6A();
    else draw_4D75();
}

/* ---- $25 킥 ($5095) ---------------------------------------------------- */
void st25(void) {
    screen_pos_4DF1();  steer_4AFF();
    u8 c = o.cnt;
    if (c & 0x80)    { to_recover_4C2B(); return; }
    if (!(c & 0x40)) { ZP_07 &= 0x7F; draw_4D75(); return; }  /* RMB7 $07: bit7 = Left 만 지움 */
    if (!events_4A96()) return;
    Pad p = read_4C83();
    if      (p.buf & UP)                            to_jump_4B3E();
    else if (!!(p.cur & DOWN) != !!(o.flags & F_CROUCH)) to_crouch_4B17();
    else if (p.buf & II)                            to_punch_4B6A();
    else if (p.buf & I)                             to_kick_4BF2();
    else draw_4D75();
}

/* ---- $2C 도약 준비 ($525B) --------------------------------------------- */
void st2C(void) {
    block_4A87();  physics_4845();
    if (o.cnt < 0x10) { draw_4D75(); return; }   /* 약 3 tick */
    steer_4AFF();                                /* 점프 수평속도는 여기서 결정 */
    o.vy = o.jump_v0;  o.type = 0x2D;  draw_4D75();
}

/* 공중 공격 시작: $2D 에서만, 점프당 1회. cnt 를 초기화하지 않는다. */
void air_attack(u8 btn) {
    if      (btn & I)     { o.anim = 0xC0C4; }             /* 점프 킥 */
    else if (weapon_2757) { o.anim = 0xC142; }
    else                  { o.anim = 0xC0A3; }             /* 점프 펀치 */
    u8 f = (btn & I ? F_KICK : 0) | (btn & II ? F_PUNCH : 0);   /* $4C4B */
    o.flags |= f;  g_27C6 = o.flags;
    g_27D8 = g_27D9 = 0;  sound(0x1F);
}

/* ---- $2D 상승 ($527A) --------------------------------------------------- */
void st2D(void) {
    block_4A87();  physics_4845();  draw_4D75();
    u8 ev = g_27D6;                       /* 여기서는 지우지 않음: 착지 후 처리됨 */
    if (ev & 0x01) { o.cnt = 0; o.vx = 0; goto apex; }     /* 공중 피격 */
    if (ev & 0x1A) { o.anim = 0xC163; o.cnt = 0; o.vx = 0; goto apex; }
    s8 nv = o.vy + o.gravity;
    if (nv < 0) goto apex;
    o.vy = nv;
    if (o.flags & (F_KICK|F_PUNCH)) return;
    Pad p = read_4C83();
    if (p.cur & (I|II)) air_attack(p.cur & (I|II));
    return;
apex:
    o.vy = -o.vy;  o.type = 0x2E;
}

/* ---- $2E 하강 ($5355) --------------------------------------------------- */
void st2E(void) {
    block_4A87();  physics_4845();
    if ((o.flags & F_KICK) && (g_27D6 & 0x80)) { kick_rebound_5318(); return; }
    if (g_27D6 & 0x1B) { o.anim = 0xC163; o.vx = 0; }
    if (o.cnt >= 0xF0) o.speed = 0;
    o.vy += o.gravity;
    if (hi(o.y) < 0x0B) {                       /* 착지 */
        o.flags &= ~(F_KICK|F_PUNCH);
        o.y = 0x0B00;  o.vy = 0;  o.type = 0x2F;
    }
    draw_4D75();
}

void kick_rebound_5318(void) {                  /* 점프 킥 적중 시 반동 */
    g_27D6 &= 0x7F;
    set_vx_forward_4A3A(-0x13);                 /* 뒤로 */
    if (ZP_5D & (LEFT|RIGHT)) face_4AEE(ZP_5D);
    o.vy = -(o.gravity * 8);                    /* +32 */
    o.cnt = 0x40;  o.type = 0x2D;  o.anim = 0xC082;  draw_4D75();
}

/* ---- $2F 착지 ($53C1) --------------------------------------------------- */
void st2F(void) {
    block_4A87();  physics_4845();
    if (!events_4A96()) return;
    Pad p = read_4C83();
    if      (p.cur & DOWN)         to_crouch_4B17();
    else if (p.buf & I)            to_kick_4BF2();
    else if (p.buf & II)           to_punch_4B6A();
    else if (p.cur & (LEFT|RIGHT)) { o.cnt = 0; to_stand_4A54(); }
    else to_recover_4C2B();
}

/* ---- 피격 반응 선택 ($4159) -------------------------------------------- */
/* g_27D7 = 공격 종류 bit (적의 $25), g_27DE = 공격자 방향 */
void hit_4159(void) {
    lose_weapon_4098();                          /* 어떤 타격이든 무기 상실 */
    u8 k = g_27D7;  g_27D7 = 0;  g_27CD = 0;
    u8 crouch = o.flags & F_CROUCH;
    if      (k & 0x04) { knockback(0xC173, 32); o.flags = F_HURT; }
    else if (k & 0x08) { knockback(crouch ? 0xC188 : 0xC178, 16); o.flags = crouch | F_HURT; }
    else if (k & 0x30) { o.vx = 0; react(crouch ? 0xC188 : 0xC178, 8); o.flags = crouch | F_HURT; }
    else if (k & 0x80) { knockback(0xC178, 48); o.flags = F_HURT; }
    else               { o.vx = 0; react(crouch ? 0xC166 : 0xC178, 16);
                         o.flags = (o.flags & (F_GRABBED|F_CROUCH)) | F_HURT; }
    o.type = 0x26;                               /* react(anim, n): o.cmp = n, speed F (실효 1/tick) */
}
/* knockback(): 공격자를 향해 돌고 vx = 뒤로 0x13, react() */

/* ---- $26 피격 ($50E9) --------------------------------------------------- */
void st26(void) {
    block_4A87();  physics_4845();
    if (o.y < 0x0B00) o.y = 0x0B00, o.vy = 0;
    if (o.cnt >= 8) {
        if (o.cnt == 8) sound(0x27);
        if (g_27CA & 0x20) { die_42C6(); return; }          /* 체력 0 */
        if (!zone_40B3())  { fall_42A0(); return; }
    }
    if (o.cnt < o.cmp) { draw_4D75(); return; }
    g_27D6 = g_27D7 = 0;                         /* 경직 중 발생한 사건 폐기 (피해는 이미 적용) */
    if (o.flags & F_GRABBED) grab_drain_40E4();
    else if (o.flags & F_CROUCH) to_crouch_4B17();
    else to_stand_4A54();
}

/* ---- 잡기 $28/$29 ($513E/$5164): 붙잡힘 --------------------------------- */
void st28(void) { screen_pos_4DF1(); if (--o.timer /*16*/) { draw_4D75(); return; }
                  sound(0x29); o.type = 0x29; o.anim = 0xC16E; enter_4E7E(0x0F, F_GRABBED); }
void st29(void) {
    screen_pos_4DF1();
    if ((o.cnt & 0x1F) == 0x0F) o.speed = 0;
    if ((o.cnt & 0x1F) == 0x18) sound(0x27);
    u8 ev = g_27D6; g_27D6 = g_27D7 = 0;                       /* $40A6 */
    if (ev & 0x01) { o.flags |= F_HURT; lose_weapon_4098();
                     if (o.cnt & 0x40) knockback_41C4(); else { o.speed = 0x0F; draw_4D75(); } return; }
    if (o.flags & F_HURT) { draw_4D75(); return; }
    if (ev & 0x08) {                                           /* 적이 아직 잡고 있음 */
        Pad p = read_4C83();
        o.flags = (o.flags & (F_GRABBED|F_HURT)) | ((p.pressed & (LEFT|RIGHT|I|II)) ? F_STRUGGLE : 0);
        g_27C6 = o.flags;  draw_4D75();  return;               /* 적이 bit0 횟수를 세어 놓아줌 */
    }
    if (o.flags & F_CROUCH) to_crouch_4B17(); else to_stand_4A54();   /* $4A4D */
}

/* ---- $2A ($51CE): 지속 피해 잡기 --------------------------------------- */
void st2A(void) {
    screen_pos_4DF1();
    if (g_27CA & 0x30) { die_42C6(); return; }
    u8 ev = g_27D6; g_27D6 = g_27D7 = 0;
    if (ev & 0x01) { hit_4159(); return; }
    if (!(ev & 0x02)) { sound(0x28); to_stand_or_crouch_4A4D(); return; }
    draw_4D75();
    Pad p = read_4C83();
    u8 m = p.pressed & (LEFT|RIGHT|I|II);
    if (m) { o.vx = (o.vx & 0x80) ? +0x13 : -0x13; face_4AEE(o.vx); }  /* 몸부림: 좌우 뒤집기 */
    o.speed = m ? (o.attr & 0x0F) : 0;                /* A = $4AEE 반환값(attr). 의도인지는 UNKNOWN */
    o.flags = (o.flags & (F_GRABBED|F_HURT)) | (m ? F_STRUGGLE : 0);  g_27C6 = o.flags;
}

/* ---- $2B ($5231): 들어올려짐 (412D: 공격자를 향해 돌고 vx=뒤로 12, vy=+24) - */
void st2B(void) {
    screen_pos_4DF1();  o.timer++;
    if (o.timer < 8) { draw_4D75(); return; }
    if (o.timer < 0x16) physics_4845();              /* 중력 없음 */
    u8 ev = g_27D6; g_27D6 = g_27D7 = 0;
    if (!(ev & 0x01)) { draw_4D75(); return; }
    o.vy = -12;  lose_weapon_4098();  knockback_41C4();
}

/* ---- 사망/부활/컨티뉴 ---------------------------------------------------- */
void die_42C6(void) {                 /* -> $38 */
    respawn_x_27C0 = o.x;  lose_weapon_4098();  sound(0x2A);  g_27DB |= 0x04;
    o.attr |= 0x03;                   /* 경계 제한·카메라 추적 해제 */
    set_vx_forward_4A3A(-0x13);  o.vy = -40;  o.type = 0x38;  o.anim = 0xC169;
    enter_4E7E(0x0F, o.flags & (F_GRABBED|F_HURT));
}
void st38(void) {                     /* 화면 밖으로 떨어질 때까지 */
    physics_4845();  draw_4D75();
    if (on_screen_4435()) { if (o.cnt >= 0x10) o.speed = 0; return; }
    if (g_27DB & 0x01) { sound(0x23); o.timer = 32; } else o.timer = 1;
    o.type = 0x39;
}
void st39(void) {
    o.x = respawn_x_27C0;  screen_pos_4DF1();
    if (--o.timer) return;
    o.timer = 1;
    if ((s8)(lives_2755 - 1) >= 0) { lives_2755--; set_state_E859(0x34); return; }
    ZP_0B = 0xFF;  sound(0xFF);
    if (continues_26FC) job(0xE8);
    o.f2EBA = 0;  o.type = 0x3A;
}
void st3A(void) {                     /* 컨티뉴 대기 */
    if (!o.f2EBA && continues_26FC) {
        if (ZP_67 != RUN) return;
        continues_26FC--;  lives_2755 = initial_lives_2704;
        sound(stage_music_2759 | 0x80);  o.f2EBA++;  ZP_0B = 0;
        set_state_E859(0x34);  return;
    }
    if (g_2708) { continues_26FC = 0; job(0xEC); }
    o.timer = 0;  o.type = 0x3B;      /* $3B 1 tick -> $4F: 게임 종료 */
}
void st34(void) {                     /* 부활 */
    health_27C8 = 0x7000;  enter_stage_4E25(respawn_x_27C0);
    g_27CA &= 0x0F;  job(0xA6);  job(0x66);  to_stand_4A54();
}

/* ---- 스테이지 시작 $30 -> $31 -> $32 -------------------------------------- */
/* $30 은 객체 0 의 $13 핸들러가 생성: $F481 LDA #$30; $F483 JSR $E4DB */
/* $30: x=$270A<<8, y=지면, 걷기 애니, timer=80, HUD 작업
 * $31: 80 tick 걸어 들어옴 (입력은 읽고 버림), timer=32
 * $32: 32 tick 정지 후 작업 $60/$A6, 음악($2759|0x80), $4C2B */

/* ---- 그 밖의 상태 -------------------------------------------------------- */
/* 스테이지 클리어 $431B (g_27CA bit3):
 *   stage 0..2: $40 (화면 밖으로 걸어감) -> g_27CA bit2 대기 -> $41 -> $4E -> $4F (g_27CA |= 1)
 *   stage 3   : $44 (이동) -> $45 -> $4E -> $4F
 *   stage 4   : $48 -> $49 -> $4A -> $4F
 * 철골 틈 $42A0 (stage 4, x 1352..1392): $3C 낙하(y<0x0800 이면 y=0x0B00),
 *   $3D (64 tick) -> $3E 가장자리에 매달림 (anim $C194, 피격 상자 높이 39..47)
 *   $3E 탈출: DOWN 이면 유지. 좌우 입력이 있으면 왼쪽을 보고 있을 때만 탈출, 좌우 입력이 없으면 UP 으로 탈출.
 *   -> $3F (32 tick) -> 서기. $3D..$3F 중 맞으면 피해 63 (실행 미확인).
 */

/* ---- 피해 ($439F) -------------------------------------------------------- */
bool damage_439F(u8 d) {                       /* 반환: 생존 */
    if (d & 0x40) { g_27D6 |= 0x02; health_27C8 -= (u8)(d << 2); }   /* 지속 피해, 1/256 단위 */
    else          { g_27D6 |= 0x01; health_27C8 -= (u16)(d & 0x3F) << 8; }
    if (underflow) health_27C8 = 0;
    hud_health(hi(health_27C8));               /* 작업 $EAA8 */
    if (hi(health_27C8) == 0 && !(g_27CA & 0x0F)) g_27CA |= 0x20;
    return !(g_27CA & 0x20);
}

/* ---- 적 -> 플레이어 ($691D) ---------------------------------------------- */
/* 인자: $22=효과음, $23=피해, $25=반응 종류. 적의 $2D40 bit0 이 서 있으면(이미 적중) 무시.
 * $689D 상자 겹침 -> g_27DE = 적 방향, g_27D7 |= $25, damage_439F($23), latch 설정. */

/* ---- 플레이어 -> 적 ------------------------------------------------------- */
/* $6860/$6866: 적의 $2D40 bit1 (이미 적중) 이 아니면 $E3AE 로 플레이어 공격 상자($27FA..)와 겹침 검사,
 *              겹치면 latch 설정 + g_27D6 |= 0x80 (점프 킥 반동의 조건).
 * 일반 적    : $86DD 등에서 HP($2EF9) 를 타격당 1 감소, 0 이면 $87CA.
 * 보스($68D0): 보스 HP($27DC) -= table[kind_649F()].
 */
u8 kind_649F(void) {
    if ((g_27C6 & 0xAC) == (F_KICK|F_AIR)) return 2;   /* 점프 킥 */
    if (g_27C6 & F_PUNCH) return weapon_2757 ? 3 : 1;  /* 무기 / 맨손 펀치 */
    return 0;                                          /* 킥 */
}

/* ---- 무기 (객체 $6C/$6D) --------------------------------------------------- */
/* $6D ($57B0): (g_27C6 & F_CROUCH) && 플레이어와 겹침($E29F) -> weapon_2757 = 1, 객체 제거. */
