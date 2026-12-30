# Phase 6 해석 규격과 공용 용어집

목표: `disasm/` 소스의 모든 루틴·상태·데이터 라벨에 **코드로 확인한** 이름과 한국어 설명을 붙인다.

## 읽는 법
`python3 -I analysis/scripts/disasm/view.py <group> <start> <end>` (작업 루트에서 실행). 한 줄에 여러 명령, `?`=실행된 적 없는 코드.
출력이 길면 `$800` 바이트 정도씩 나눠 읽는다. 원문은 `disasm/src/<group>.s` (읽기 전용).
CPU는 HuC6280(65C02 계열). ZP `$xx` = RAM `$20xx`. `references/pce_huc6280.md` 참고.
이전 결과: `analysis/phase3/REPORT.md`(플레이어), `analysis/phase5/REPORT.md`, `phase5/states.tsv`(상태 전이·애니), `phase5/attacks.tsv`, `phase5/types.tsv`.

## 출력 (각자 자기 파일만 쓴다. 다른 파일은 절대 수정 금지)
1. `analysis/phase6/parts/<담당>.tsv` — 탭 구분 4열: `group  addr(4자리 hex)  새이름  설명`
   - 담당 구간의 `L_`가 아닌 라벨 전부(sub_, obj_type_, state_, disp_, job_, dat_, tbl_, ptr_, rank_, rnd*_, anims_, range_, state_table_ 등). `L_`는 다른 루틴에서 뛰어오거나 의미가 큰 것만 선택적으로.
   - 이미 의미 있는 이름(예 `player_physics`)은 이름을 그대로 두고 설명만 단다.
   - 이름: 영문 소문자 snake_case, 전역에서 유일, 45자 이하. 용도를 모르면 원래 이름을 유지하고 설명에 무엇을 하는지와 "용도 미확정"을 쓴다.
   - 상태 핸들러 이름: `<접두어>_s<10진 두 자리>_<동작>` 예 `boss1_s09_punch`.
   - 설명: 1–3문장 한국어. 무엇을 하는지, 입력/출력(레지스터·ZP), 핵심 수치(시간·거리·피해)를 적는다. 줄바꿈은 ` | `. 탭 금지.
     코드에서 바로 확인되지 않는 해석(기술 이름, 의도)에는 `[추정]`을 붙인다.
2. `analysis/phase6/parts/<담당>.ram.tsv` — `addr  이름  설명` 3열. ZP는 `z:XX`. 담당 구간에서 뜻을 확인한 RAM 중 아래 표에 없는 것. 객체 필드인데 객체마다 용도가 다르면 이름은 붙이지 말고 설명에 객체별 용도를 쓴다(이름 칸은 `-`).
3. `analysis/phase6/parts/<담당>.md` — 상태 머신 요약(보스·적은 전이 조건, 거리, 확률표, 쿨다운을 포함한 행동 설명), 질문의 답, 남은 의문, 기존 이름·보고서에서 틀린 점. 근거 주소를 적는다.

원칙: 바이트·디스어셈블에서 확인한 것만 사실로 쓴다. 웹 검색·바이너리 실행·생성기 실행 금지. 추측으로 빈칸을 채우지 않는다.
끝나면 자기 tsv의 (group, addr)가 실제 라벨인지, 이름 중복이 없는지 스스로 검사한다.

## 공용 엔진 (이미 확인됨 — 그대로 쓸 것)
캐리 규약: 대부분의 판정 함수는 **C=0이면 "예/성공/겹침"인 것과 반대인 것이 섞여 있다.** 호출부 분기를 보고 확인할 것.

| 주소 | 이름 | 뜻 |
|---|---|---|
| `$E4DB` | obj_spawn | A=종류, `$22/$23`=인자 → 자식 슬롯 할당, 번호는 `$220B`. 필드 초기화 |
| `$E4C8`/`$E4AA` | obj_slot_alloc / obj_slot_free | 빈 슬롯 큐 `$30F1` |
| `$E4B4` | obj_get_ancestor | `$22`단계 위의 부모 슬롯 → Y, `$220B` |
| `$E82A` | obj_remove | 번호를 0으로(다음 갱신 때 슬롯 회수) |
| `$E830` | obj_remove_tree | 번호 `$1E`: 자식이 사라진 뒤 자신도 제거 |
| `$E859` | obj_change_after_jobs | 번호 `$1F`로 얼리고 job_e87a가 큐 순서대로 A로 바꿈 |
| `$E1AA` | job_enqueue | `$24/25`=핸들러, `$22/23`=인자 |
| `$F908` | sound_request | A=효과음/음악 번호, 링 `$3157`(인덱스 `$3177`). bit7이 있으면 데모(`$2708`=0) 중엔 무시 |
| `$6386` | object_state_dispatch | `$26/27` 표에서 obj_state 번호로 점프 |
| `$49B3` | obj_to_screen | 화면 좌표 `$27E1–4`, 플레이어까지 거리 `$27D2/3`(= player_screen_x − obj_x) |
| `$449D` | obj_move_x_limits | 속도 적용. x 상위 바이트를 `$22`~`$23`으로 제한, 넘으면 이동 취소. C=0/1은 이동 가능 여부 |
| `$4493` | obj_move_camera_limits | 위와 같되 한계 `$270B/$270C` |
| `$4435` | obj_on_screen | 화면 안이면 C=1, 밖이면 C=0 |
| `$4417` | obj_player_distance | `$26`=플레이어까지 거리(px 절댓값), N=바라보는 방향과 반대쪽이면 구분 |
| `$6351` | obj_player_distance_div4 | 거리/4 → A |
| `$439F` | player_apply_damage | A bit6=0: A&$3F 정수, bit6=1: (A<<2)&$FF 소수. 체력 0이면 game_events bit5 |
| `$4517`/`$452A` | anim_step_draw / player_make_hurtbox(=anim_draw_frame) | `$26`의 애니 레코드를 진행·그리기. 그 뒤 `$27D4`가 프레임의 상자 포인터 목록을 가리킴 |
| `$E233` | box_to_screen | `$24`의 상자(dx,dy,w,h)를 화면 좌표 `$27E6–EB`로 |
| `$E32A` | box_axis_overlap | 한 축 겹침, 겹치면 C=0 |
| `$E2D0/$E2DB` | box_overlap_enemy_attack | 적 공격 상자 대 player_hurtbox. 겹치면 C=0 |
| `$E3A3/$E3AE` | box_overlap_player_attack | 적 피격 상자 대 player_attackbox. 겹치면 C=0, hit_events bit7 |
| `$E29F/$E2AA`, `$E372/$E37D` | box_list_enemy_attack / box_list_player_attack | 상자 포인터를 `$27D4` 목록에서 꺼내는 변형 |
| `$6860/$6866` | enemy_check_player_attack | 맞으면 C=0, latch bit1. 이미 맞았으면 C=1 |
| `$691D` | enemy_attack_player | `$22`=효과음 `$23`=피해 `$25`=반응. 적중 C=0, latch bit0(1회만) |
| `$6906` | enemy_attack_player_same_box | 상자 포인터를 2 되돌린 뒤 `$691D` |
| `$68D0` | boss_take_damage | `$26`=피해 표[공격 종류]. boss_hp 감소, 0 이하면 latch bit2, C=0 |
| `$649F` | player_attack_kind | 0 킥, 1 펀치, 2 점프 킥, 3 무기 |
| `$68BB` | player_attack_height | 0/1/2로 플레이어 자세·공격 구분(플래그 `$84`→0 앉아 킥, `$24`→1 앉아 펀치, 그 외 2) |
| `$64D2`/`$650E` | rng_next / rng_0_9 | 피보나치식 16비트 난수 / 0–9 |
| `$6A27` | table_pick_random4 | `$26` 표에서 난수&3 |
| `$6551` | table_pick_shuffled10 | `$26` 10칸 표에서 중복 없이 난수 선택. `$24/25`=남은 칸 비트맵 상태 |
| `$6546` | shuffle10_init | `$24/25`=$000A |
| `$6A50`/`$6A57`/`$6A3E`/`$6C48`/`$6C6D` | table_by_variant / ptr_by_variant / ptr2_by_variant / weapon_anim_by_variant / ptr_by_variant_a | obj_gravity(=변종) 색인 |
| `$67A7`/`$67AF` | anim_set_weapon_loop / anim_set_loop | `$26`(및 무기 `$5B`→`$57`) 애니 지정, 속도 `$0F`, 카운터 0 |
| `$67C3`/`$67CB` | anim_set_*_hold | 속도 0(정지 그림), 카운터 0 |
| `$67DD`/`$67E5` | anim_set_*_frame | 속도 0, 카운터=`$22` |
| `$6399–$6467` | anim7/8/9_step_draw 계열 | obj_anim_ptr의 레코드를 뱅크 7/8/9로 그림 |
| `$67F9`/`$67FF`,`$6814` | set_vel_x_forward / set_vel_x_backward | 바라보는 방향/반대로 A 속도, 소수부 0 |
| `$68B4`/`$68B1` | set_vel_y / set_vel_y_neg | |
| `$663A` | accel_x | `$26/27`을 속도에 더하거나 뺌(latch bit7), 부호가 바뀌면 latch bit6 |
| `$65F4`/`$6615` | accel_x_speed_up / accel_x_slow_down | latch bit7(가감 방향)을 속도와 같은 부호/반대 부호로 설정 (2026-12-26 정정: 이전에 서로 뒤바뀌어 있었음) |
| `$66B9` | accel_y | latch bit5면 빼기, 부호가 바뀌면(정점) latch bit4 |
| `$66A2` | gravity_begin | latch bit4 지움, bit5 세움 |
| `$671A`/`$675B`/`$6766` | face_player(이동도 그쪽) / face_away / face_player_move_back | |
| `$69B3` | obj_x_in_range | `$26`의 (lo,hi) 쌍 두 개(첫 쌍 상한, 둘째 쌍 하한) 사이에 x가 있으면 Z=1, 상한 이상이면 C=1 |
| `$6A68`/`$6A70` | clamp_to_ground / clamp_y_min | 지면 `$0B00`(또는 `$24`) 아래면 붙이고 C=0 |
| `$6A97` | cmp_x_with_24 | |
| `$6AA4` | set_patrol_range | |
| `$6AD5` | copy_parent_position | |
| `$6AF8/$6B01/$6B0A/$6B1B` | spawn_block_set/clear, `$27DB` bit0 / bit1 | bit0 졸개 출현 중지, bit1 구역 출현 중지(졸개 생성만 막음) |
| `$6B2C`/`$6B38`/`$6B42` | obj_move_check(카메라/`$270D`한계/직접) | 이동 후 latch bit3=벽, 화면 안 여부 C |
| `$6B8C`/`$6B92`/`$6B98` | score_add_by_attack / score_add_index / score_add_bcd | 점수표 `$6C3C`: 01 02 04 25 50 (BCD) |
| `$6990` | enemy_block_player | 거리<24px이면 C=0. 마주보고 있을 때만 hit_events bit2(플레이어 전진 막음) |

RAM: `$22–$27`,`$16–$1F`,`$38–$3B`,`$57–$5C` 임시 레지스터(이름 안 붙임).
obj_dir_flags bit7=왼쪽. obj_hit_latch: bit0 내 공격 적중, bit1 맞음, bit2 보스 HP 0, bit3 벽, bit4 y정점, bit5 y감속, bit6 x정지, bit7 x감속방향.
`$2950` 트리 깊이(bit0–4)·bit6 정지, `$298F` 다음 슬롯, `$2A0D/$2A4C` obj_param0/1, `$2E7B/$2EBA` 속도 소수부, `$2DFD/$2E3C` obj_anim_ptr,
`$27B9/BA` player_x, `$27BB/BC` player_y, `$27BD/BE` player_anim_ptr, `$27BF` player_dir[추정], `$27C4/5` player_screen_x,
`$27CB/CC` 붙잡은 졸개 수(왼쪽/오른쪽), `$270B/C`,`$270D/E` x 한계, `$27DA` 출현 예산, `$27DB` 출현/보스 플래그, `$27DD` 보스 플래그,
`$5D` 누르고 있는 패드, `$67` 새로 눌린 패드(I=1 II=2 Sel=4 Run=8 Up=10 Right=20 Down=40 Left=80), `$4D/4E` 카메라 x, `$2702` 프레임 카운터, `$2708` 데모가 아님(게임 중), `$22D7` 데모[추정].
