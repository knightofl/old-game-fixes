; =============================================================================================
; 플레이 코드: 원본의 뱅크 0~3에서 옮긴 것
; 물리 뱅크 1~4($4000~$BFFF)에 늘 있고, 뱅크 5·6·7은 $C000 창에 갈아 끼운다.
; 이 파일 하나를 조립하면 아래 조각이 차례로 들어온다. 순서를 바꾸면 주소가 바뀐다.
; =============================================================================================

.setcpu "huc6280"
.include "zregs.inc"
.include "ram_play.inc"

.export z_player_update
.export z_weapon_update
.export z_enemy_shot_apply_shapes
.export z_enemy_shot_sprites_to_sat
.export z_enemyA_apply_shapes
.export z_enemyA_sprites_to_sat
.export z_collision_all
.export z_rank_update
.export z_spawn_update
.export z_boss_update
.export z_enemyA_update_all
.export z_enemy_shot_update_all
.export z_enemyB_update_all
.export z_enemyB_draw_all
.export z_item_update_all
.export z_column_wrap_check
.export z_player_shots_update_motion
.export z_player_shots_release_and_draw
.export z_enemyA_update_slots
.export z_play_latch_destroy_freeze_requests
.export z_area_info_lookup
.export z_area_info_store
.export z_autospawn_timers_reset
.export z_reset_d413_d439
.export z_clear_item_timers
.export z_clear_sat_buffer
.export z_set_default_scroll_speed
.export z_player_init_at_current_pos
.export z_player_init_from_restart_point
.export z_area_objects_reset
.export z_stage_spawn_init
.export z_reset_spawn_indices

.include "game/01_objects_b.s"              ; 분기표에서 불리는 루틴 1: 객체 공용, 객체 B의 처리기, 아이템 효과, 탄 모양
.include "game/02_player_states.s"          ; 분기표에서 불리는 루틴 2: 플레이어의 상태(걷기, 헤엄, 점프, 끌려감)와 무기별 탄
.include "game/03_objects_b_formations.s"   ; 분기표에서 불리는 루틴 3: 객체 B 나머지(가면, 조각상, 기둥 등), 편대 출현, 공용 적
.include "game/04_objects_b_items.s"        ; 문과 장치, 점수, 관문 이동, 객체 공용 보조 루틴
.include "game/05_enemy_common.s"           ; 적(객체 A) 공용: 배열 갱신, 이동, 피해, 색, 스프라이트 속성 만들기
.include "game/06_spawn.s"                  ; 적과 장치의 출현: 편대 표, 자동 출현, 배치 표, 아이템 놓기
.include "game/07_objects_b_engine.s"       ; 객체 B의 배열 갱신과 그리기 (배경에 겹쳐 그리는 부품)
.include "game/08_enemy_shots_math.s"       ; 적 탄 만들기와 조준, 각도·사인·곱셈
.include "game/09_items.s"                  ; 떨어진 아이템의 상태와 표시
.include "game/10_collision.s"              ; 충돌 판정: 플레이어, 탄, 적, 아이템, 지형
.include "game/11_player.s"                 ; 플레이어의 한 틱: 상태 분기, 타이머와 사망, 좌표, 점프, 그림
.include "game/12_weapons.s"                ; 무기 발사와 플레이어 탄의 이동
.include "game/13_misc.s"                   ; 난수, 뱀형 적, 걷는 적의 공용 루틴
.include "game/14_boss_trigger.s"           ; 보스의 출현 조건과 분기
.include "game/15_area_start.s"             ; 뱅크 7 (OV_SYS): 구역에 들어갈 때의 초기화와 재시작
.include "game/16_enemies.s"                ; 뱅크 6 (OV_ENEMY): 일반 적, 타입 01h~1Ah
.include "game/17_bosses.s"                 ; 뱅크 5 (OV_BOSS): 보스 여섯과 그 부속, 타입 1Bh~30h
.include "game/18_jump_tables.s"            ; 분기표. 커널 뱅크($E000~)에 있어 어느 뱅크에서도 읽힌다
.include "game/19_tables.s"                 ; 플레이 코드가 읽는 자료 표: 객체 특성, 모양, 판정 상자, 출현 배치
