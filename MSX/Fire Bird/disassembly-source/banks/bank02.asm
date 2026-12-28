; =============================================================================================
; 불새 봉황편 (火の鳥 鳳凰編, Konami RC747, MSX2) - 뱅크 2
; ROM 파일 04000h-05FFFh, 실행 창 8000h-9FFFh
; 기본 배치의 둘째 창. 메시지 창, 지도 화면, 플레이어, 무기와 탄, 장치(객체 B)와 적(객체 A)의 동작.
; 첫 바이트 8000h는 뱅크 1 끝에 있는 DJNZ의 변위다.
;
; 줄 끝 주석: CPU 주소, 설명. RAM 이름은 ram.inc, BIOS·매퍼 이름은 msx.inc에 있다.
; "(추정)"은 코드만으로 확정하지 못한 해석, "(용도 미확인)"은 쓰임을 찾지 못한 것이다.
; =============================================================================================

        include "msx.inc"
        include "ram.inc"

; ---- 다른 뱅크의 루틴 (줄 끝이 뱅크 번호)
add_hl_a:                            equ 40A4h     ; bank 0
jump_inline_table:                   equ 40AEh     ; bank 0
sound_request_filtered:              equ 41ACh     ; bank 0
sound_request:                       equ 41C1h     ; bank 0
set_state:                           equ 432Eh     ; bank 0
next_substate:                       equ 4348h     ; bank 0
set_state_from_b:                    equ 43EDh     ; bank 0
add_score:                           equ 4815h     ; bank 0
read_word_table_de:                  equ 486Ch     ; bank 0
read_word_table_hl:                  equ 4875h     ; bank 0
reload_all_tile_graphics:            equ 487Eh     ; bank 0
screen_to_ring_addr:                 equ 48BFh     ; bank 0
terrain_solid_at:                    equ 48FBh     ; bank 0
terrain_shot_block_at:               equ 4906h     ; bank 0
terrain_attr_at:                     equ 4913h     ; bank 0
cp_hl_bc:                            equ 491Bh     ; bank 0
cp_hl_de:                            equ 4921h     ; bank 0
vdp_copy_to_vram:                    equ 49F3h     ; bank 0
screen_disable:                      equ 4CA3h     ; bank 0
sprites_disable:                     equ 4CEDh     ; bank 0
sprites_enable:                      equ 4CF8h     ; bank 0
vdp_wait_command_end:                equ 4D4Dh     ; bank 0
copy_tile_rect_to_buffer_ea00:       equ 51C8h     ; bank 0
vdp_copy_logical_scrolled:           equ 51EAh     ; bank 0
vdp_copy_rect_wrap_dy:               equ 5226h     ; bank 0
vdp_copy_rect_wrap_sy:               equ 5252h     ; bank 0
vdp_fill_rect_wrap_dy:               equ 527Eh     ; bank 0
set_bank_A000:                       equ 5434h     ; bank 0
load_tiles_at_block:                 equ 5469h     ; bank 0
load_area_palettes:                  equ 55A2h     ; bank 0
palette_load_list_banked4:           equ 55C6h     ; bank 0
load_weapon_sprite_pattern:          equ 566Eh     ; bank 0
draw_buffer_ea00_screen:             equ 58DCh     ; bank 0
draw_tile_rect_scrolled:             equ 58E5h     ; bank 0
mem_clear_bc_plus_1:                 equ 5DE9h     ; bank 0
gate_warp:                           equ 6077h     ; bank 1
gate_warp_by_index:                  equ 607Ah     ; bank 1
player_in_rect_of_obj:               equ 610Ch     ; bank 1
obj_b_init_slot:                     equ 6134h     ; bank 1
fill_zero_stride:                    equ 6150h     ; bank 1
obj_b_load_part:                     equ 6160h     ; bank 1
obj_b_load_hitbox:                   equ 6184h     ; bank 1
obj_b_load_next_part:                equ 61A3h     ; bank 1
obj_b_list_terminate:                equ 61CDh     ; bank 1
objB_flush_pending_parts:            equ 623Ch     ; bank 1
objB_touch_damage_player:            equ 62D4h     ; bank 1
ring_set_tile:                       equ 630Bh     ; bank 1
ring_fill_tile_rect:                 equ 631Ah     ; bank 1
demo_input_step:                     equ 63D9h     ; bank 1
area_change:                         equ 64CBh     ; bank 1
restart_set_stage_start:             equ 65CDh     ; bank 1
area_from_stage_column:              equ 65F3h     ; bank 1
enemyA_on_hit:                       equ 6945h     ; bank 1
obj_free:                            equ 6A83h     ; bank 1
formation_find_free_slot:            equ 6D10h     ; bank 1
object_a_alloc:                      equ 6D62h     ; bank 1
copy6_to_ix:                         equ 7068h     ; bank 1
obj_load_motion_template:            equ 7071h     ; bank 1
obj_set_hitbox:                      equ 7082h     ; bank 1
neg_vx:                              equ 7097h     ; bank 1
neg_ay:                              equ 709Bh     ; bank 1
neg_ax:                              equ 709Fh     ; bank 1
abs_dx_player:                       equ 70BBh     ; bank 1
cmp_player_y:                        equ 70CDh     ; bank 1
cmp_player_x:                        equ 70D4h     ; bank 1
anim_two_frames:                     equ 70EFh     ; bank 1
anim_colors:                         equ 70FDh     ; bank 1
scroll_follow_y:                     equ 710Dh     ; bank 1
free_if_near_after_column_change:    equ 7117h     ; bank 1
free_if_within_bc:                   equ 7121h     ; bank 1
fire_timer_tick:                     equ 712Eh     ; bank 1
fire_timer_reload:                   equ 713Dh     ; bank 1
appear_blink_tick:                   equ 7153h     ; bank 1
aim_velocity_at_player:              equ 7187h     ; bank 1
bounce_x_between:                    equ 7191h     ; bank 1
hit_sound:                           equ 71A2h     ; bank 1
item_spawn:                          equ 73E1h     ; bank 1
spawn_score_popup:                   equ 73F4h     ; bank 1
obj_b_free:                          equ 75CCh     ; bank 1
enemy_fire_at_obj:                   equ 7807h     ; bank 1
enemy_fire_params:                   equ 7817h     ; bank 1
set_vy:                              equ 792Ah     ; bank 1
set_vx:                              equ 7931h     ; bank 1
item_check_limit:                    equ 7F62h     ; bank 1
shot_power_apply:                    equ 7FA9h     ; bank 1
objA_set_column_x:                   equ 0A8B4h    ; bank 3
kill_small_enemies:                  equ 0AF5Ch    ; bank 3
burst_8way:                          equ 0B625h    ; bank 3

; ---- 다른 뱅크의 데이터 (줄 끝이 뱅크 번호)
tilescript_stage_map:                equ 62A5h     ; bank 4
tilescript_area_map:                 equ 62D2h     ; bank 4
palette_stage_map:                   equ 9E22h     ; bank 5
objA_box_A05A:                       equ 0A05Ah    ; bank 3
tbl_player_pattern_ptr:              equ 0A0BBh    ; bank 6
tilemap_stage_node_1:                equ 0B018h    ; bank 9
tilemap_stage_node_2:                equ 0B03Ch    ; bank 9
tilemap_stage_node_3:                equ 0B060h    ; bank 9
tilemap_stage_node_6:                equ 0B084h    ; bank 9
tilemap_stage_node_5:                equ 0B0A8h    ; bank 9
tilemap_stage_node_4:                equ 0B0CCh    ; bank 9
tilemap_area_map_1:                  equ 0B658h    ; bank 9
tilemap_area_map_2:                  equ 0B6ACh    ; bank 9
tilemap_area_map_3:                  equ 0B700h    ; bank 9
tilemap_area_map_4:                  equ 0B754h    ; bank 9
tilemap_area_map_5:                  equ 0B7A8h    ; bank 9
tilemap_area_map_6:                  equ 0B7FCh    ; bank 9

; ---- 명령 중간을 가리키는 이 뱅크의 주소 (다른 곳에서 표의 기준점으로 쓴다)
b02_data_9407:                       equ tbl_sprite_shape_1-2 ; bank 2: inside the instruction at 9406h

        org  8000h

; 뱅크 1의 마지막 명령(7FFFh의 djnz)에 딸린 변위 바이트와, 그 루프가 끝난 뒤의 ret.
; 뱅크 1과 2가 6000h, 8000h 창에 나란히 매핑되어 있어 collide_enemy_shots가 뱅크 경계를 넘어 이어진다.
        db   0EDh                       ; 8000  djnz의 변위 EDh (7FEEh로 돌아감)
        ret                             ; 8001  collide_enemy_shots의 끝

; ---- enemy_shot_hit_player_check   8002h  (파일 04002h)
; 적 탄 하나가 플레이어에 닿았는지 보고, 닿았으면 탄을 지우고 g_player_hp를 1 줄인다.
; 입력: IX = 적 탄, 대체 레지스터 E' = 플레이어 Y-10h, D' = 플레이어 X-6. 파괴: A, HL, F
; 호출: 뱅크 1 collide_enemy_shots. exx를 켠 채 돌아가며, 호출자가 다시 exx로 되돌린다.
; 맞는 범위: 탄의 Y가 플레이어 Y-10h~Y-1, X가 플레이어 X-6~X+5일 때.
enemy_shot_hit_player_check:
        exx                             ; 8002  호출자가 넣어 둔 판정 기준점(D, E)을 꺼낸다
        ld   a,(ix+003h)                ; 8003  +3 = 탄의 Y
        sub  e                          ; 8006  판정 상자 위쪽과의 차이
        cp   010h                       ; 8007  세로 16픽셀 안인가
        ret  nc                         ; 8009  벗어남 (위쪽으로 벗어나도 부호 없는 비교로 걸러짐)
        ld   a,(ix+005h)                ; 800A  +5 = 탄의 X
        sub  d                          ; 800D
        cp   00ch                       ; 800E  가로 12픽셀 안인가
        ret  nc                         ; 8010  벗어남
        push de                         ; 8011  다음 탄 판정에 쓸 기준점 보존
        call obj_free                   ; 8012  맞은 탄의 칸을 비움
        pop  de                         ; 8015
        ld   hl,g_player_hp             ; 8016  피격 허용 횟수
        dec  (hl)                       ; 8019  음수가 되면 player_timers_and_death_check가 사망 처리
        ret                             ; 801A

; ---- objB_upd_01   801Bh  (파일 0401Bh)
; 객체 B 종류 1 갱신: 아래로 지나가는 스프라이트를 가린다.
; 사각형 크기(폭 40h, 높이 38h)를 정해 objB_mask_sprites_in_rect로 이어진다. 호출: 뱅크 1의 객체 B 갱신 표.
objB_upd_01:
        call objB_flush_pending_parts   ; 801B  다시 그릴 부품이 있으면 표시한다
        ret  c                          ; 801E  carry = 그릴 부품이 남아 있던 틱. 가림은 다음 틱부터
        ld   bc,04038h                  ; 801F  B = 폭 40h, C = 높이 38h
        jp   objB_mask_sprites_in_rect  ; 8022  가리고 돌아감

; ---- objB_upd_03   8025h  (파일 04025h)
; 객체 B 종류 3 갱신: 보스가 주는 영목(아이템 1Ch~20h)으로 열리는 문.
; +1(상태)로 바로 뒤의 표를 골라 뛴다. 종류 2와는 상태 0에서 확인하는 아이템만 다르다.
objB_upd_03:
        call objB_flush_pending_parts   ; 8025  다시 그릴 부품이 있으면 표시한다
        ret  c                          ; 8028  그릴 것이 있던 틱은 여기서 끝
        ld   a,(ix+001h)                ; 8029  +1 = 문의 상태 (0~3)
        call jump_inline_table          ; 802C  뒤따르는 표로 분기. 돌아오지 않음

; ---- b02_jtab_802F   802Fh-8036h  (파일 0402Fh, 8바이트)
; 종류 3 문의 상태별 처리 표 (워드 4개, 색인 = +1).
b02_jtab_802F:
        dw objB_door_key_c8bc           ; 802F  [0] 영목을 기다림
        dw objB_door_open_anim          ; 8031  [1] 문이 열리는 그림
        dw objB_door_clear_terrain      ; 8033  [2] 지형을 통로로 바꿈
        dw objB_door_st3_mask_sprites           ; 8035  [3] 열린 뒤 스프라이트 가림

; ---- objB_upd_02   8037h  (파일 04037h)
; 객체 B 종류 2 갱신: 숨은 영목(아이템 16h~1Bh)으로 열리는 문.
; +1(상태)로 바로 뒤의 표를 골라 뛴다.
objB_upd_02:
        call objB_flush_pending_parts   ; 8037  다시 그릴 부품이 있으면 표시한다
        ret  c                          ; 803A  그릴 것이 있던 틱은 여기서 끝
        ld   a,(ix+001h)                ; 803B  +1 = 문의 상태 (0~3)
        call jump_inline_table          ; 803E  뒤따르는 표로 분기

; ---- b02_jtab_8041   8041h-8048h  (파일 04041h, 8바이트)
; 종류 2 문의 상태별 처리 표 (워드 4개, 색인 = +1).
b02_jtab_8041:
        dw objB_door_key_c8a4           ; 8041  [0] 영목을 기다림
        dw objB_door_open_anim          ; 8043  [1] 문이 열리는 그림
        dw objB_door_clear_terrain      ; 8045  [2] 지형을 통로로 바꿈
        dw objB_door_st3_mask_sprites           ; 8047  [3] 열린 뒤 스프라이트 가림

; ---- objB_door_key_boss_room   8049h  (파일 04049h)
; 종류 4(보스 구역 입구) 상태 0: 아이템 10h~15h 칸을 골라 objB_door_wait_item으로 간다.
objB_door_key_boss_room:
        ld   hl,g_item_boss_door_keys   ; 8049  스테이지 1의 칸 = 아이템 10h
        jr   objB_door_wait_item        ; 804C

; ---- objB_door_key_c8bc   804Eh  (파일 0404Eh)
; 종류 3 문 상태 0: 아이템 1Ch~20h 칸을 골라 objB_door_wait_item으로 간다.
; 칸은 스테이지 1~5용 다섯 개뿐이다. 스테이지 6에는 종류 3 문이 배치되어 있지 않다.
objB_door_key_c8bc:
        ld   hl,g_item_door3_keys       ; 804E  스테이지 1의 칸 = 아이템 1Ch
        jr   objB_door_wait_item        ; 8051

; ---- objB_door_key_c8a4   8053h  (파일 04053h)
; 종류 2 문 상태 0: 아이템 16h~1Bh 칸을 골라 바로 아래 objB_door_wait_item으로 이어진다.
objB_door_key_c8a4:
        ld   hl,g_item_door2_keys       ; 8053  스테이지 1의 칸 = 아이템 16h

; ---- objB_door_wait_item   8056h  (파일 04056h)
; 현재 스테이지의 영목을 가졌으면 문의 상태를 1 올린다. 없으면 그대로 둔다.
; 입력: HL = 스테이지 1에 해당하는 아이템 칸. 칸은 스테이지마다 4바이트 간격이다. 파괴: A, HL, F
objB_door_wait_item:
        ld   a,(g_stage)                ; 8056  스테이지 번호 1~6
        dec  a                          ; 8059  0부터 세는 번호로
        add  a,a                        ; 805A  두 배
        add  a,a                        ; 805B  x4 = 아이템 칸 간격
        call add_hl_a                   ; 805C  HL = 현재 스테이지의 영목 칸
        ld   a,(hl)                     ; 805F
        or   a                          ; 8060  0 = 아직 없음
        ret  z                          ; 8061  없으면 계속 닫힌 채
        jr   L_809E                     ; 8062  다음 상태(열기)로

; ---- objB_door_open_anim   8064h  (파일 04064h)
; 문 상태 1: 단색 틈(부품 1)을 가운데에서 양쪽으로 넓혀 문이 열리는 모습을 만든다.
; 한 걸음마다 폭 +2, 왼쪽 시작점 -1. 폭 1, 시작점 10h에서 출발해 시작점이 4가 되면 다음 상태로 간다.
objB_door_open_anim:
        ld   a,(ix+046h)                ; 8064  +46h = 다시 그릴 부품 표시 (bit7~4 = 부품 0~3)
        or   a                          ; 8067
        ret  nz                         ; 8068  지난 걸음을 아직 그리지 않았으면 기다림
        ld   (ix+046h),040h             ; 8069  bit6 = 부품 1을 다시 그림
        ld   (ix+028h),00bh             ; 806D  +28h = 부품 1의 종류. 0Bh = 단색으로 사각형 채우기
        inc  (ix+02ch)                  ; 8071  +2Ch = 부품 1의 폭, +2
        inc  (ix+02ch)                  ; 8074
        dec  (ix+02ah)                  ; 8077  +2Ah = 부품 1의 가로 위치, -1
        ld   a,(ix+02ah)                ; 807A
        cp   004h                       ; 807D  4까지 왔으면 (폭 19h) 다 열림
        jr   z,L_809E                   ; 807F  다음 상태로
        ld   a,(ix+02ch)                ; 8081  폭으로 첫 걸음인지 확인
        cp   003h                       ; 8084  1 + 2 = 첫 걸음
        ret  nz                         ; 8086  첫 걸음에만 소리를 낸다
        ld   a,023h                     ; 8087  23h = 문이 열리는 효과음
        jp   sound_request_filtered     ; 8089

; ---- objB_door_clear_terrain   808Ch  (파일 0408Ch)
; 문 상태 2: 문이 있던 자리의 지형을 타일 0으로 채워 지나갈 수 있게 한다.
; 범위는 (X+8, Y-20h)부터 가로 2타일, 세로 5타일(16x40픽셀). 화면 그림이 아니라 지도 링 버퍼를 바꾼다.
objB_door_clear_terrain:
        ld   bc,00205h                  ; 808C  B = 가로 2타일, C = 세로 5타일
        call obj_b_get_pos_de           ; 808F  D = 객체 X, E = 객체 Y
        ld   a,d                        ; 8092
        add  a,008h                     ; 8093  문틀 안쪽으로 8픽셀
        ld   d,a                        ; 8095
        ld   a,e                        ; 8096
        add  a,0e0h                     ; 8097  0E0h = -20h, 문의 위쪽부터
        ld   e,a                        ; 8099
        xor  a                          ; 809A  타일 0
        call ring_fill_tile_rect        ; 809B  링 버퍼의 사각형을 타일 0으로

; 문의 공통 마무리: 상태(+1)를 하나 올린다. 상태 0과 1에서도 이리로 온다.
L_809E:
        inc  (ix+001h)                  ; 809E  +1 = 상태
        ret                             ; 80A1

; ---- objB_door_st3_mask_sprites   80A2h  (파일 040A2h)
; 문 상태 3(종류 2, 3): 열린 문 안쪽에 들어간 스프라이트를 계속 가린다.
objB_door_st3_mask_sprites:
        ld   bc,02020h                  ; 80A2  B = 폭 20h, C = 높이 20h
        jr   objB_mask_sprites_in_rect  ; 80A5

; ---- objB_upd_04   80A7h  (파일 040A7h)
; 객체 B 종류 4 갱신: 보스 구역 입구. 숨은 영목(아이템 10h~15h)으로 열린다.
; 상태 3에서 플레이어가 들어오면 보스 구역으로 옮긴다.
objB_upd_04:
        call objB_flush_pending_parts   ; 80A7  다시 그릴 부품이 있으면 표시한다
        ret  c                          ; 80AA  그릴 것이 있던 틱은 여기서 끝
        ld   a,(ix+001h)                ; 80AB  +1 = 문의 상태 (0~3)
        call jump_inline_table          ; 80AE  뒤따르는 표로 분기

; ---- b02_jtab_80B1   80B1h-80B8h  (파일 040B1h, 8바이트)
; 종류 4 문의 상태별 처리 표 (워드 4개, 색인 = +1).
b02_jtab_80B1:
        dw objB_door_key_boss_room      ; 80B1  [0] 영목을 기다림
        dw objB_door_open_anim          ; 80B3  [1] 문이 열리는 그림
        dw objB_door_clear_terrain      ; 80B5  [2] 지형을 통로로 바꿈
        dw objB_boss_door_st3_enter     ; 80B7  [3] 들어온 플레이어를 보스 구역으로

; ---- objB_boss_door_st3_enter   80B9h  (파일 040B9h)
; 보스 구역 입구 상태 3: 스프라이트를 가리면서, 플레이어가 문 안에 들어오면 지역을 옮긴다.
; gate_warp는 +14h(관문 번호)의 목적지를 재시작 기록에 넣고 지역 변경을 요청한다.
; 끝에 ret이 없고 바로 아래 clear_timed_item_effects로 이어져 시간제 아이템 효과도 함께 끝난다.
objB_boss_door_st3_enter:
        ld   bc,02020h                  ; 80B9  B = 폭 20h, C = 높이 20h
        call objB_mask_sprites_in_rect  ; 80BC  문 안쪽의 스프라이트를 가림
        ld   a,(g_player_state)         ; 80BF
        cp   002h                       ; 80C2  2 = 사망 중
        ret  z                          ; 80C4  사망 중이면 옮기지 않음
        ld   de,0ffe0h                  ; 80C5  D = -1, E = -20h: 객체 기준 판정 상자의 시작점
        call player_in_rect_of_obj      ; 80C8  상자 크기는 +16h(폭 40h) x +15h(높이 20h)
        ret  nc                         ; 80CB  carry = 안에 있음
        call gate_warp                  ; 80CC  관문 +14h의 목적지로 지역 변경 요청

; ---- clear_timed_item_effects   80CFh  (파일 040CFh)
; 시간제 아이템 효과(무적, 몸통 공격, 스크롤 정지)와 아이템 0Ch 칸을 모두 끈다.
; 저장해 둔 사운드 채널 0~2의 번호도 지운다. 파괴: A, B, F
; g_snd_save_lock은 스크롤 정지 효과가 없던 때만 지운다. 효과 중이었다면 잠금이 남는다.
; 호출: 보스 구역 입구(위에서 이어짐), 보스 구역 출구, 스테이지 이동, 뱅크 6의 암호 처리.
; 다른 판본(antxiko/Hinotori-disassembly의 ROM)에는 80E4h의 jr이 없어 잠금을 항상 지운다.
clear_timed_item_effects:
        ld   a,(g_scroll_stop_timer)    ; 80CF  지우기 전에 스크롤 정지 타이머를 기억
        ld   b,a                        ; 80D2
        xor  a                          ; 80D3
        ld   (g_invincible_timer),a     ; 80D4  무적 끝
        ld   (g_ram_timer),a            ; 80D7  몸통 공격 끝
        ld   (g_item_0c),a              ; 80DA  아이템 0Ch 칸
        ld   (g_scroll_stop_timer),a    ; 80DD  스크롤 정지 끝
        ld   a,b                        ; 80E0
        or   a                          ; 80E1  스크롤 정지 중이었는지 판정
        ld   a,000h                     ; 80E2  ld는 플래그를 바꾸지 않으므로 위 판정이 유지됨
        jr   nz,L_80E9                  ; 80E4  정지 중이었으면 잠금은 그대로 둔다
        ld   (g_snd_save_lock),a        ; 80E6  채널 저장 잠금 해제
L_80E9:
        ld   (g_snd_saved0_id),a        ; 80E9  저장된 채널 0의 사운드 번호 = 없음
        ld   (g_snd_saved1_id),a        ; 80EC  저장된 채널 1도 없음
        ld   (g_snd_saved2_id),a        ; 80EF  저장된 채널 2도 없음
        ret                             ; 80F2

; ---- objB_upd_05   80F3h  (파일 040F3h)
; 객체 B 종류 5 갱신: 보스 구역 출구(세계 지도의 화살표에 해당).
; 플레이어가 들어오면 화면을 끄고 효과음 55h를 낸 뒤 60틱 후 +14h의 관문으로 옮긴다.
; 다른 종류와 달리 다시 그릴 부품이 있던 틱에도 판정을 계속한다.
objB_upd_05:
        call objB_flush_pending_parts   ; 80F3  carry 결과를 보지 않는다
        ld   a,(ix+001h)                ; 80F6  +1 = 상태 (0 대기, 1 나가는 중)
        or   a                          ; 80F9
        jr   nz,L_8115                  ; 80FA  이미 나가는 중
        ld   de,0ffd8h                  ; 80FC  D = -1, E = -28h: 판정 상자의 시작점
        call player_in_rect_of_obj      ; 80FF  상자 크기는 +16h(폭 40h) x +15h(높이 10h)
        ret  nc                         ; 8102  carry = 안에 있음
        inc  (ix+001h)                  ; 8103  나가는 중으로
        ld   (ix+006h),03ch             ; 8106  +6 = 대기 타이머, 60틱
        call screen_disable             ; 810A  화면 표시를 끔
        call clear_timed_item_effects   ; 810D  무적 등 시간제 효과를 끝냄
        ld   a,055h                     ; 8110  55h = 보스 구역 출구의 소리
        jp   sound_request_filtered     ; 8112

; 나가는 중: 60틱을 기다린 뒤 지역을 옮긴다.
L_8115:
        dec  (ix+006h)                  ; 8115
        ret  nz                         ; 8118  아직 대기
        jp   gate_warp                  ; 8119  관문 +14h의 목적지로 지역 변경 요청

; ---- objB_mask_sprites_in_rect   811Ch  (파일 0411Ch)
; 객체 B 근처의 사각형에 들어온 스프라이트를 가린다. 32개 전부를 검사하며 끝은 L_812D에 있다.
; 입력: IX = 객체 B, B = 폭, C = 높이. 파괴: A, DE, HL, F
; 사각형 위쪽을 T = 객체 Y-30h로 두면 실제로 지워지는 줄은 T+10h부터 T+C-1까지다.
objB_mask_sprites_in_rect:
        call obj_b_get_pos_de           ; 811C  D = 객체 X, E = 객체 Y
        ld   a,e                        ; 811F
        sub  030h                       ; 8120  T = 객체 Y - 30h
        ld   e,a                        ; 8122
        jp   L_812D                     ; 8123  아래 짧은 루틴을 건너뛰어 계속

; ---- obj_b_get_pos_de   8126h  (파일 04126h)
; 객체 B의 위치를 읽는다. 출력: D = +5(X), E = +3(Y). 객체 B 처리 루틴 여러 곳이 부른다.
obj_b_get_pos_de:
        ld   d,(ix+005h)                ; 8126  +5 = 객체 X
        ld   e,(ix+003h)                ; 8129  +3 = 객체 Y
        ret                             ; 812C

; objB_mask_sprites_in_rect의 뒷부분: 스프라이트 32개를 하나씩 검사한다.
L_812D:
        ld   a,020h                     ; 812D  비교할 때 음수를 피하려고 양쪽에 20h를 더한다
        add  a,e                        ; 812F
        ld   e,a                        ; 8130
        ld   a,002h                     ; 8131  2틱 동안 유지
        ld   (g_sprite_mask_timer),a    ; 8133  객체 A의 스프라이트 색을 다시 쓰게 해서 가린 색이 남지 않게 한다
        ld   hl,g_sprite_attrs          ; 8136  속성 버퍼 첫 항목 (Y, X, 패턴, 0)
L_8139:
        call mask_sprite_lines_in_rect  ; 8139  겹치는 줄을 지움
        inc  l                          ; 813C  다음 항목으로 (항목당 4바이트)
        inc  l                          ; 813D
        inc  l                          ; 813E
        inc  l                          ; 813F
        ld   a,l                        ; 8140
        and  07fh                       ; 8141  80h바이트 = 32개를 다 돌면 0
        jr   nz,L_8139                  ; 8143
        ret                             ; 8145

; ---- mask_sprite_lines_in_rect   8146h  (파일 04146h)
; 스프라이트 하나가 사각형과 겹치면 겹친 줄의 색을 0(투명)으로 만든다.
; 입력: HL = 속성 항목, D = 사각형 왼쪽, E = 사각형 위쪽+20h, B = 폭, C = 높이. 파괴: A, F
; d = 스프라이트 Y - 사각형 위쪽. 0~0Fh면 아래쪽 d줄, 10h 이상이면 위쪽 C-d줄(최대 16줄)을 지운다.
; 색 버퍼 g_sprite_colors는 스프라이트마다 16바이트, 한 줄에 한 바이트다.
mask_sprite_lines_in_rect:
        inc  l                          ; 8146  X 바이트로
        ld   a,(hl)                     ; 8147
        dec  l                          ; 8148  HL은 다시 Y를 가리킴
        sub  d                          ; 8149  사각형 왼쪽과의 차이
        cp   b                          ; 814A
        ret  nc                         ; 814B  가로로 벗어남
        ld   a,(hl)                     ; 814C  스프라이트 Y
        add  a,020h                     ; 814D  E에 더한 20h와 맞춤
        sub  e                          ; 814F  A = 사각형 위쪽에서 떨어진 거리 d
        ret  c                          ; 8150  사각형보다 위
        cp   010h                       ; 8151  위쪽 경계에 걸쳤는가
        jr   z,L_8157                   ; 8153
        jr   c,L_8163                   ; 8155  d < 10h: 아래쪽 d줄만 지움

; 사각형 위쪽에서 10h 이상 내려온 스프라이트: 남은 높이 C-d를 구한다.
L_8157:
        sub  c                          ; 8157
        ret  nc                         ; 8158  d >= C: 사각형보다 아래
        neg                             ; 8159  A = C - d (사각형 끝까지 남은 줄)
        cp   010h                       ; 815B
        jr   z,L_8161                   ; 815D
        jr   c,L_817A                   ; 815F  10h 미만: 위쪽 C-d줄만 지움
L_8161:
        ld   a,010h                     ; 8161  완전히 안에 있으면 16줄 전부

; 색 버퍼의 마지막 줄부터 거꾸로 A줄을 지운다.
L_8163:
        or   a                          ; 8163  지울 줄 수
        ret  z                          ; 8164  d = 0이면 지울 줄이 없음
        push hl                         ; 8165
        push de                         ; 8166
        push bc                         ; 8167
        ld   b,a                        ; 8168  줄 수를 루프 횟수로
        ld   h,000h                     ; 8169  L = 스프라이트 번호 x 4
        add  hl,hl                      ; 816B
        add  hl,hl                      ; 816C  HL = 번호 x 16
        ld   de,0e40fh                  ; 816D  색 버퍼 E400h + 0Fh = 마지막 줄
        add  hl,de                      ; 8170
L_8171:
        ld   (hl),000h                  ; 8171  색 0 = 투명
        dec  l                          ; 8173  한 줄 위로
        djnz L_8171                     ; 8174
        pop  bc                         ; 8176
        pop  de                         ; 8177
        pop  hl                         ; 8178
        ret                             ; 8179

; 색 버퍼의 첫 줄부터 A줄을 지운다.
L_817A:
        push hl                         ; 817A
        push de                         ; 817B
        push bc                         ; 817C
        ld   b,a                        ; 817D  줄 수를 루프 횟수로
        ld   h,000h                     ; 817E  L = 스프라이트 번호 x 4
        add  hl,hl                      ; 8180
        add  hl,hl                      ; 8181  HL = 번호 x 16
        ld   de,g_sprite_colors         ; 8182
        add  hl,de                      ; 8185  HL = 이 스프라이트의 첫 줄
L_8186:
        ld   (hl),000h                  ; 8186  색 0 = 투명
        inc  l                          ; 8188  한 줄 아래로
        djnz L_8186                     ; 8189
        pop  bc                         ; 818B
        pop  de                         ; 818C
        pop  hl                         ; 818D
        ret                             ; 818E

; ---- draw_tile16_icon_on_screen   818Fh  (파일 0418Fh)
; 16x16 그림 칸 하나를 화면에 투명 복사한다.
; 입력: A = 그림 칸 번호, HL = 화면 위치(H = X, L = Y). 세로 스크롤은 복사 루틴이 더한다.
; 호출: 뱅크 0 451Ah (일시정지 화면의 스테이지 한자 아이콘).
draw_tile16_icon_on_screen:
        call tile16_index_to_sheet_xy   ; 818F  D, E = 그림 시트 안의 위치
        ex   de,hl                      ; 8192  HL = 원본, DE = 화면 위치
        ld   bc,01010h                  ; 8193  16x16픽셀
        ld   a,048h                     ; 8196  페이지 1 → 0, 논리 연산 8 (TIMP: 색 0은 건너뜀)
        jp   vdp_copy_logical_scrolled  ; 8198

; ---- tile16_index_to_sheet_xy   819Bh  (파일 0419Bh)
; 16x16 그림 칸 번호를 그림 시트(VRAM 페이지 1)의 좌표로 바꾼다. 한 줄에 16칸이고 Y 90h에서 시작한다.
; 입력: A = 칸 번호. 출력: D = X, E = Y, C = 칸 번호. 뱅크 1과 6에서도 부른다.
tile16_index_to_sheet_xy:
        ld   c,a                        ; 819B
        and  00fh                       ; 819C  하위 4비트 = 가로 칸
        add  a,a                        ; 819E  이하 네 번 더하기로 x16
        add  a,a                        ; 819F
        add  a,a                        ; 81A0
        add  a,a                        ; 81A1
        ld   d,a                        ; 81A2  D = 시트의 X
        ld   a,c                        ; 81A3
        and  0f0h                       ; 81A4  상위 4비트 = 세로 칸 x 16
        add  a,090h                     ; 81A6  시트의 첫 줄 위치
        ld   e,a                        ; 81A8
        ret                             ; 81A9

; ---- objB_init_05   81AAh  (파일 041AAh)
; 객체 B 종류 5(보스 구역 출구) 생성: 부품을 싣고 위치, 관문 번호, 판정 상자를 정한다.
; 부품 1에는 82D3h를 읽고, 이어서 부품 2를 읽을 때 DE가 82DBh로 넘어가 코드 8바이트를 자료로 싣는다.
; 그 첫 바이트는 21h라서 그리기 표시(bit7)가 꺼져 있고 +46h도 부품 2를 켜지 않으므로 그려지지 않는다.
objB_init_05:
        call obj_b_init_slot            ; 81AA  칸을 지우고 종류를 기록, Y는 F8h로 시작
        ld   (ix+046h),080h             ; 81AD  bit7 = 부품 0을 그림
        ld   de,objB_part_rec_82BE      ; 81B1  부품 0 자료: 화면 위쪽 그림
        call obj_b_load_part            ; 81B4  +20h에 7바이트를 싣고 표시 바이트는 0
        ld   de,objB_part_rec_82D3      ; 81B7  부품 1 자료 (단색 채우기)
        call obj_b_load_next_part       ; 81BA
        call obj_b_load_next_part       ; 81BD  버그: DE가 82DBh(코드)로 넘어간 상태에서 부품 2를 읽음
        call obj_b_list_terminate       ; 81C0  부품 목록의 끝 표시
        ld   hl,tbl_objB_place          ; 81C3  배치 표
        call object_b_place_by_param    ; 81C6  X와 부품 0의 그림 위치를 정함
        ld   a,(g_spawn_param)          ; 81C9  배치 인자 = 관문 번호 (06h~0Dh)
        ld   (ix+014h),a                ; 81CC  +14h = gate_warp가 쓸 관문 번호
        ld   a,(ix+005h)                ; 81CF  배치 표에서 읽은 X를
        sub  010h                       ; 81D2  16픽셀 왼쪽으로
        ld   (ix+005h),a                ; 81D4
        ld   a,(ix+003h)                ; 81D7  +3 = Y (생성 직후 F8h)
        add  a,024h                     ; 81DA  24h 더해 1Ch로
        ld   (ix+003h),a                ; 81DC
        ld   (ix+016h),040h             ; 81DF  +16h = 판정 상자 폭
        ld   (ix+015h),010h             ; 81E3  +15h = 판정 상자 높이
        ret                             ; 81E7

; ---- objB_init_04   81E8h  (파일 041E8h)
; 객체 B 종류 4(보스 구역 입구) 생성. 부품 0 = 스테이지 한자, 1 = 열리는 틈, 2 = 둘째 글자(추정).
; 배치 인자 00h~05h가 그대로 관문 번호가 된다.
; 부품 2는 7바이트 자료 82CCh를 8바이트로 읽어 여덟째 값이 82D3h의 0Bh가 된다.
objB_init_04:
        call obj_b_init_slot            ; 81E8  칸을 지우고 종류를 기록
        ld   de,objB_part_rec_82CC      ; 81EB  부품 0 자료
        call obj_b_load_part            ; 81EE
        ld   de,objB_part_rec_82D3      ; 81F1  부품 1 자료 (단색 채우기)
        call obj_b_load_next_part       ; 81F4
        ld   de,objB_part_rec_82CC      ; 81F7  부품 2 자료 (부품 0과 같은 것)
        call obj_b_load_next_part       ; 81FA
        call obj_b_list_terminate       ; 81FD  부품 목록의 끝 표시
        ld   a,(ix+022h)                ; 8200  +22h = 부품 0의 가로 위치
        sub  007h                       ; 8203  두 글자가 나란히 들어가게 왼쪽으로 7
        ld   (ix+022h),a                ; 8205
        ld   hl,tbl_objB_place          ; 8208  배치 표
        call object_b_place_by_param    ; 820B  X와 부품 0의 그림 위치를 정함
        ld   a,(ix+032h)                ; 820E  +32h = 부품 2의 가로 위치
        add  a,005h                     ; 8211  오른쪽으로 5
        ld   (ix+032h),a                ; 8213
        ld   (ix+036h),0b0h             ; 8216  +36h = 부품 2의 원본 X
        ld   (ix+035h),0a0h             ; 821A  +35h = 부품 2의 원본 Y (그림 칸 1Bh)
        ld   (ix+046h),0a0h             ; 821E  bit7, bit5 = 부품 0과 2를 그림
        ld   a,(g_spawn_param)          ; 8222  배치 인자 = 관문 번호
        ld   (ix+014h),a                ; 8225  +14h = gate_warp가 쓸 관문 번호
        ld   (ix+016h),040h             ; 8228  +16h = 판정 상자 폭
        ld   (ix+015h),020h             ; 822C  +15h = 판정 상자 높이
        ret                             ; 8230

; ---- objB_init_01   8231h  (파일 04231h)
; 객체 B 종류 1(스프라이트 가림) 생성. 부품은 그림 한 개뿐이다.
objB_init_01:
        call obj_b_init_slot            ; 8231  칸을 지우고 종류를 기록
        ld   (ix+046h),080h             ; 8234  bit7 = 부품 0을 그림
        ld   de,objB_part_rec_82C5      ; 8238  부품 0 자료 (다른 문보다 아래쪽에 놓임)
        call obj_b_load_part            ; 823B
        call obj_b_list_terminate       ; 823E  부품 목록의 끝 표시
        ld   hl,tbl_objB_place          ; 8241  배치 표
        jp   object_b_place_by_param    ; 8244

; ---- objB_init_02   8247h  (파일 04247h)
; 객체 B 종류 2와 3(영목 문) 생성. 두 종류가 함께 쓴다.
; 부품 0 = 문의 한자 그림, 부품 1 = 열릴 때 넓어지는 단색 사각형. 이어서 object_b_place_by_param으로 간다.
objB_init_02:
        call obj_b_init_slot            ; 8247  칸을 지우고 종류를 기록
        ld   (ix+046h),080h             ; 824A  bit7 = 부품 0만 먼저 그림. 부품 1은 문이 열릴 때 그린다
        ld   de,objB_part_rec_82CC      ; 824E  부품 0 자료
        call obj_b_load_part            ; 8251
        ld   de,objB_part_rec_82D3      ; 8254  부품 1 자료
        call obj_b_load_next_part       ; 8257
        call obj_b_list_terminate       ; 825A  부품 목록의 끝 표시
        ld   hl,tbl_objB_place          ; 825D  배치 표
        jr   object_b_place_by_param    ; 8260

; ---- object_b_place_by_param   8262h  (파일 04262h)
; 배치 인자로 표를 찾아 객체의 X와 부품 0의 그림 위치를 정한다.
; 입력: HL = {그림 칸 번호, X} 표, g_spawn_param = 색인, IX = 객체 B. 파괴: A, BC, DE, HL, F
; 마지막 +2Eh는 부품 1의 채우기 색이다. 부품이 하나뿐인 종류 1에서는 쓰이지 않는 바이트에 쓴다.
object_b_place_by_param:
        ld   a,(g_spawn_param)          ; 8262  배치 목록이 준 인자
        add  a,a                        ; 8265  항목당 2바이트
        ld   e,a                        ; 8266
        ld   d,000h                     ; 8267
        add  hl,de                      ; 8269
        ld   a,(hl)                     ; 826A  그림 칸 번호
        inc  hl                         ; 826B
        ld   b,(hl)                     ; 826C
        ld   (ix+005h),b                ; 826D  +5 = 객체 X
        call tile16_index_to_sheet_xy   ; 8270  D, E = 그림 시트 안의 위치
        ld   (ix+026h),d                ; 8273  +26h = 부품 0의 원본 X
        ld   (ix+025h),e                ; 8276  +25h = 부품 0의 원본 Y
        ld   (ix+02eh),0ffh             ; 8279  +2Eh: 단색 채우기 부품에서는 색 바이트 (FFh)
        ret                             ; 827D

; ---- tbl_objB_place   827Eh-82BDh  (파일 0427Eh, 64바이트)
; 객체 B 종류 1~5의 배치 표. 32항목 x {16x16 그림 칸 번호, 객체 X}. 색인 = g_spawn_param (0부터).
; 배치 목록에서 확인한 쓰임: 00h~05h 종류 4, 06h~0Dh 종류 5, 0Eh~13h 종류 1, 14h~19h 종류 2,
; 1Ah, 1Bh, 1Dh~1Fh 종류 3. 1Ch는 배치 목록에 나오지 않는다. 읽는 루틴: object_b_place_by_param.
tbl_objB_place:
        db 0Ah,0A0h                     ; 827E
        db 09h,20h                      ; 8280
        db 0Dh,0C0h                     ; 8282
        db 08h,0C0h                     ; 8284
        db 0Bh,40h                      ; 8286
        db 0Ch,0A0h                     ; 8288
        db 09h,80h                      ; 828A
        db 0Ah,80h                      ; 828C
        db 0Bh,40h                      ; 828E
        db 0Ch,80h                      ; 8290
        db 0Dh,40h                      ; 8292
        db 08h,0C0h                     ; 8294
        db 09h,0C0h                     ; 8296
        db 0Bh,80h                      ; 8298
        db 08h,60h                      ; 829A
        db 09h,60h                      ; 829C
        db 0Ah,60h                      ; 829E
        db 0Bh,60h                      ; 82A0
        db 0Ch,60h                      ; 82A2
        db 0Dh,60h                      ; 82A4
        db 12h,0C0h                     ; 82A6
        db 11h,40h                      ; 82A8
        db 15h,80h                      ; 82AA
        db 10h,0C0h                     ; 82AC
        db 13h,40h                      ; 82AE
        db 14h,40h                      ; 82B0
        db 18h,40h                      ; 82B2
        db 17h,20h                      ; 82B4
        db 1Bh,60h                      ; 82B6
        db 16h,20h                      ; 82B8
        db 19h,0A0h                     ; 82BA
        db 1Ah,40h                      ; 82BC

; ---- objB_part_rec_82BE   82BEh-82C4h  (파일 042BEh, 7바이트)
; 객체 B 부품 자료(7바이트): {종류, dy, dx, 높이, 폭, 원본 Y, 원본 X}. 종류 5의 부품 0.
; 종류 4 = 페이지 1에서 투명 복사. 원본 위치는 생성 때 배치 표의 값으로 바뀐다. 읽는 루틴: obj_b_load_part.
objB_part_rec_82BE:
        db 04h,0BEh,08h,10h,10h,80h,0B0h        ; 82BE  dy = -42h, dx = 8, 16x16

; ---- objB_part_rec_82C5   82C5h-82CBh  (파일 042C5h, 7바이트)
; 객체 B 부품 자료(7바이트, 형식은 위와 같음). 종류 1의 부품 0.
objB_part_rec_82C5:
        db 04h,0F4h,18h,10h,10h,80h,0B0h        ; 82C5  dy = -0Ch, dx = 18h, 16x16

; ---- objB_part_rec_82CC   82CCh-82D2h  (파일 042CCh, 7바이트)
; 객체 B 부품 자료(7바이트, 형식은 위와 같음). 종류 2, 3의 부품 0과 종류 4의 부품 0, 2.
objB_part_rec_82CC:
        db 04h,0F2h,09h,10h,10h,80h,0B0h        ; 82CC  dy = -0Eh, dx = 9, 16x16

; ---- objB_part_rec_82D3   82D3h-82DAh  (파일 042D3h, 8바이트)
; 객체 B 부품 자료(8바이트): {종류, dy, dx, 높이, 폭, 미사용, 색, 표시}. 부품 1, 문이 열릴 때의 틈.
; 종류 0Bh = 단색 채우기이며 원본 X 자리의 값(FFh)이 색이다. 읽는 루틴: obj_b_load_next_part.
; objB_init_05는 이 뒤를 한 번 더 읽어 82DBh~82E2h의 코드까지 부품 자료로 싣는다.
objB_part_rec_82D3:
        db 0Bh,0F0h,10h,13h,01h,0FFh,0FFh,00h   ; 82D3  dy = -10h, dx = 10h, 높이 13h, 폭 1

; ---- area_map_draw_layout   82DBh  (파일 042DBh)
; 지역 지도 화면을 그린다: 지도 타일을 올리고, 창 바탕을 칠하고, 현재 스테이지의 지도를 놓는다.
; 지도는 7x12타일(56x96픽셀)이고 화면 (38h, 18h)에 놓인다. 호출: state14_key_F4 단계 1.
area_map_draw_layout:
        ld   hl,tilescript_area_map     ; 82DB  지도용 타일 스크립트 (뱅크 4)
        ld   a,004h                     ; 82DE  타일 자리 = 4번째 블록 (블록당 타일 8행)
        call load_tiles_at_block        ; 82E0
        ld   hl,03816h                  ; 82E3  창 바탕의 위치: X = 38h, Y = 16h
        ld   bc,03264h                  ; 82E6  폭 32h, 높이 64h
        ld   a,(g_vscroll_px)           ; 82E9  세로 스크롤만큼 아래로 옮겨 화면에 고정
        add  a,l                        ; 82EC
        ld   l,a                        ; 82ED
        ld   a,0ffh                     ; 82EE  색 15로 채움 (바이트당 2픽셀)
        ld   d,000h                     ; 82F0  D = VRAM 페이지 0
        call vdp_fill_rect_wrap_dy      ; 82F2  Y가 255를 넘으면 둘로 나누어 칠함
        ld   a,009h                     ; 82F5  지도 타일맵이 있는 뱅크
        call set_bank_A000              ; 82F7
        ld   a,(g_stage)                ; 82FA
        dec  a                          ; 82FD  표는 스테이지 1부터
        ld   hl,tbl_area_map_layout_ptr ; 82FE
        call read_word_table_hl         ; 8301  HL = 스테이지의 타일맵
        ld   de,03818h                  ; 8304  화면 위치 X = 38h, Y = 18h
        ld   bc,0070ch                  ; 8307  가로 7타일, 세로 12타일
        call draw_tile_rect_scrolled    ; 830A  타일 0은 건너뛰며 그림
        ld   a,003h                     ; 830D  A000h 창을 기본 뱅크 3으로 되돌림
        jp   set_bank_A000              ; 830F

; ---- tbl_area_map_layout_ptr   8312h-831Dh  (파일 04312h, 12바이트)
; 지역 지도의 타일맵 주소 표 (워드 6개, 색인 = 스테이지-1). 뱅크 9의 7x12타일 자료를 가리킨다.
tbl_area_map_layout_ptr:
        dw tilemap_area_map_1           ; 8312
        dw tilemap_area_map_2           ; 8314
        dw tilemap_area_map_3           ; 8316
        dw tilemap_area_map_4           ; 8318
        dw tilemap_area_map_5           ; 831A
        dw tilemap_area_map_6           ; 831C

; ---- area_map_blink_player_marker   831Eh  (파일 0431Eh)
; 지역 지도 위에 플레이어 위치를 2x2픽셀 점으로 찍는다. 부를 때마다 색을 정하므로 점이 깜박인다.
; X = 38h + 열x17 + 플레이어 X/16. 열(g_column)은 여기서 0~2이다.
; Y = 18h + ((192 - 스크롤 위치 + 플레이어 Y/8) mod 192)/2. 지도 1픽셀 = 지형 타일 2행.
area_map_blink_player_marker:
        ld   a,(g_player_x)             ; 831E  화면 X를
        srl  a                          ; 8321  네 번 밀어 1/16로
        srl  a                          ; 8323
        srl  a                          ; 8325
        srl  a                          ; 8327
        ld   c,a                        ; 8329
        ld   a,(g_column)               ; 832A  스테이지 안의 열 (0~2)
        ld   b,a                        ; 832D
        add  a,a                        ; 832E  이하 네 번 더하기로 열 x 16
        add  a,a                        ; 832F
        add  a,a                        ; 8330
        add  a,a                        ; 8331
        add  a,b                        ; 8332  열 x 17 (열 사이 간격 1픽셀 포함)
        add  a,c                        ; 8333  열 안에서의 위치
        add  a,038h                     ; 8334  지도 왼쪽 끝
        ld   d,a                        ; 8336
        ld   a,(g_scroll_pos)           ; 8337  스크롤 위치의 하위 바이트 (0~191)
        neg                             ; 833A  위치는 아래에서 위로 늘어나므로 뒤집는다
        add  a,0c0h                     ; 833C  192 - 위치
        ld   l,a                        ; 833E
        ld   h,000h                     ; 833F
        ld   a,(g_player_y)             ; 8341  화면 Y를
        rrca                            ; 8344  8로 나누어 타일 행으로
        rrca                            ; 8345
        rrca                            ; 8346
        and  01fh                       ; 8347  0~31행
        ld   c,a                        ; 8349
        ld   b,000h                     ; 834A
        add  hl,bc                      ; 834C  플레이어가 있는 행
        ld   bc,000c0h                  ; 834D  192행 = 지도 한 바퀴
        add  hl,bc                      ; 8350  나머지를 구하기 전에 한 바퀴 더함
        call hl_mod_bc                  ; 8351  HL = 0~191행
        ld   a,l                        ; 8354
        or   a                          ; 8355  carry를 지우고
        rra                             ; 8356  2로 나눔
        add  a,018h                     ; 8357  지도 위쪽 끝
        ld   e,a                        ; 8359
        ld   a,(g_vscroll_px)           ; 835A  세로 스크롤 보정
        add  a,e                        ; 835D
        ld   e,a                        ; 835E
        ex   de,hl                      ; 835F  H = 점의 X, L = 점의 Y
        ld   a,(g_frame_counter)        ; 8360
        and  004h                       ; 8363  4틱마다 바뀌는 비트
        ld   a,0ffh                     ; 8365  색 15
        jr   z,L_836B                   ; 8367
        ld   a,0cch                     ; 8369  색 12

; 정한 색으로 2x2픽셀을 채운다.
L_836B:
        ld   bc,00202h                  ; 836B  폭 2, 높이 2
        ld   d,000h                     ; 836E  VRAM 페이지 0
        jp   vdp_fill_rect_wrap_dy      ; 8370

; ---- hl_mod_bc   8373h  (파일 04373h)
; HL을 BC로 나눈 나머지를 뺄셈 반복으로 구한다.
; 입력: HL, BC. 출력: HL = HL mod BC. 파괴: A, F. 호출: area_map_blink_player_marker.
hl_mod_bc:
        call cp_hl_bc                   ; 8373  부호 없는 16비트 비교
        ret  c                          ; 8376  HL < BC면 끝
        or   a                          ; 8377  sbc를 위해 carry를 지움
        sbc  hl,bc                      ; 8378
        jr   hl_mod_bc                  ; 837A

; ---- stage_map_draw_nodes   837Ch  (파일 0437Ch)
; 스테이지 지도의 칸을 EA00h 버퍼에 놓는다. 화면에는 뒤에 draw_buffer_ea00_screen이 옮긴다.
; 칸 수: 이동권이 있으면 6, 없으면 g_stage_map_count(최대 6). 항상 칸 1부터 차례로 놓는다.
; 호출: state15_key_F5 단계 1. 커서 그림과 지도 팔레트도 여기서 준비한다.
stage_map_draw_nodes:
        call stage_map_make_cursor_block; 837C  커서용 단색 사각형을 만들어 둔다
        ld   hl,palette_stage_map       ; 837F  지도용 팔레트 (뱅크 5)
        call palette_load_list_banked4  ; 8382
        ld   hl,g_probes                ; 8385  임시로 쓰는 32x32타일 버퍼
        ld   bc,003ffh                  ; 8388  1 + 3FFh = 400h바이트를 지움
        call mem_clear_bc_plus_1        ; 838B
        ld   a,(g_warp_tickets)         ; 838E  스테이지 이동권 수
        or   a                          ; 8391
        ld   a,006h                     ; 8392  이동권이 있으면 전체 6칸 (플래그는 유지)
        jr   nz,L_8399                  ; 8394
        ld   a,(g_stage_map_count)      ; 8396  없으면 스테이지 지도를 얻은 수만큼
L_8399:
        or   a                          ; 8399  그릴 칸 수
        ret  z                          ; 839A
        cp   006h                       ; 839B  6을 넘으면
        jr   c,L_83A1                   ; 839D
        ld   a,006h                     ; 839F  6으로 제한

; 칸 C = 0부터 B개를 차례로 놓는다.
L_83A1:
        ld   b,a                        ; 83A1  남은 칸 수
        ld   c,000h                     ; 83A2  칸 번호 (0부터)
L_83A4:
        ld   a,c                        ; 83A4
        inc  c                          ; 83A5
        ld   hl,tbl_stage_map_node_ptr  ; 83A6  칸 기록 주소 표
        call read_word_table_hl         ; 83A9  HL = 칸 기록
        push bc                         ; 83AC
        call stage_map_draw_node_tiles  ; 83AD  6x6타일을 버퍼에 복사
        pop  bc                         ; 83B0
        djnz L_83A4                     ; 83B1
        ret                             ; 83B3

; ---- stage_map_walk_nodes_nodraw   83B4h  (파일 043B4h)
; 칸 기록을 읽기만 하고 아무것도 그리지 않는다. 눈에 보이는 효과가 없다.
; 횟수 B = 이동권이 있으면 6. 없으면 A = 0이 그대로 들어가 256번 돈다.
; g_stage_map_count는 0인지만 볼 뿐 횟수로 쓰지 않는다.
; 색인도 B~1이라 표(0~5)와 한 칸 어긋난다. 색인 6은 표 바로 뒤의 자료를 주소로 읽는다.
stage_map_walk_nodes_nodraw:
        ld   a,(g_stage_map_count)      ; 83B4  스테이지 지도가 없으면
        or   a                          ; 83B7
        ret  z                          ; 83B8  할 일 없음
        ld   a,(g_warp_tickets)         ; 83B9  이동권 수
        or   a                          ; 83BC
        jr   z,L_83C1                   ; 83BD  0이면 A = 0인 채로 진행 (256번)
        ld   a,006h                     ; 83BF
L_83C1:
        ld   b,a                        ; 83C1  반복 횟수
L_83C2:
        ld   a,b                        ; 83C2  색인 = 남은 횟수 (1부터 세는 셈)
        ld   hl,tbl_stage_map_node_ptr  ; 83C3
        call read_word_table_hl         ; 83C6  HL = 칸 기록 주소
        push bc                         ; 83C9
        call stage_map_read_node_only   ; 83CA  읽기만 함
        pop  bc                         ; 83CD
        djnz L_83C2                     ; 83CE
        ret                             ; 83D0

; ---- stage_map_draw_node_tiles   83D1h  (파일 043D1h)
; 칸 기록 하나를 읽어 6x6타일 그림을 EA00h 버퍼에 복사한다.
; 입력: HL = 칸 기록. 파괴: A, BC, DE, HL, F. 타일맵이 있는 뱅크 9를 잠시 매핑한다.
stage_map_draw_node_tiles:
        call stage_map_read_node_record ; 83D1  B = X, C = Y, DE = 타일맵 주소
        ld   h,b                        ; 83D4  H = 놓을 X
        ld   l,c                        ; 83D5  L = 놓을 Y
        ld   bc,00606h                  ; 83D6  가로 6타일, 세로 6타일
        ex   de,hl                      ; 83D9  HL = 타일맵, DE = 놓을 위치
        push hl                         ; 83DA
        ld   a,009h                     ; 83DB  칸 타일맵이 있는 뱅크
        call set_bank_A000              ; 83DD
        pop  hl                         ; 83E0
        call copy_tile_rect_to_buffer_ea00; 83E1  32타일 폭의 버퍼에 복사
        ld   a,003h                     ; 83E4  A000h 창을 기본 뱅크 3으로 되돌림
        jp   set_bank_A000              ; 83E6

; ---- stage_map_read_node_only   83E9h  (파일 043E9h)
; 칸 기록을 읽고 바로 돌아간다. 결과를 쓰는 곳이 없다. 호출: stage_map_walk_nodes_nodraw.
stage_map_read_node_only:
        call stage_map_read_node_record ; 83E9  레지스터에 읽기만 함
        ret                             ; 83EC

; ---- stage_map_draw_node_icon   83EDh  (파일 043EDh)
; 칸 위치에서 (10h, 10h) 옮긴 곳에 16x16 그림을 투명 복사한다. 호출하는 코드를 찾지 못함.
; 83F1h의 jp는 바로 다음 줄로 뛰므로 의미가 없다.
stage_map_draw_node_icon:
        ld   hl,01010h                  ; 83ED  가로 10h, 세로 10h
        add  hl,de                      ; 83F0  HL = 그릴 위치
        jp   L_83F4                     ; 83F1

; A의 그림 칸을 HL 위치에 그리려는 부분.
; 원본 DE와 화면 위치 HL을 바꾸지 않고 복사를 불러 draw_tile16_icon_on_screen과 방향이 반대다.
L_83F4:
        call tile16_index_to_sheet_xy   ; 83F4  D, E = 그림 시트 안의 위치
        ld   bc,01010h                  ; 83F7  16x16픽셀
        ld   a,048h                     ; 83FA  페이지 1 → 0, 색 0은 건너뜀
        jp   vdp_copy_logical_scrolled  ; 83FC

; ---- stage_map_read_node_record   83FFh  (파일 043FFh)
; 5바이트 칸 기록을 푼다: {Y, X, 타일맵 주소(워드), 그림 칸 번호}.
; 입력: HL = 기록. 출력: C = Y+20h, B = X+40h, DE = 타일맵 주소, A = 그림 칸 번호. HL은 +4.
stage_map_read_node_record:
        ld   de,04020h                  ; 83FF  D = X에 더할 40h, E = Y에 더할 20h
        ld   a,(hl)                     ; 8402  첫 바이트 = Y
        inc  hl                         ; 8403
        add  a,e                        ; 8404
        ld   c,a                        ; 8405  C = 화면 Y
        ld   a,(hl)                     ; 8406  둘째 바이트 = X
        inc  hl                         ; 8407
        add  a,d                        ; 8408
        ld   b,a                        ; 8409  B = 화면 X
        ld   e,(hl)                     ; 840A  타일맵 주소 하위
        inc  hl                         ; 840B
        ld   d,(hl)                     ; 840C  타일맵 주소 상위
        inc  hl                         ; 840D
        ld   a,(hl)                     ; 840E  그림 칸 번호 (쓰는 곳은 호출자 없는 83EDh뿐)
        ret                             ; 840F

; ---- stage_map_make_cursor_block   8410h  (파일 04410h)
; 커서로 쓸 16x16 단색 사각형을 VRAM 페이지 1의 (C0h, B0h)에 만든다.
; stage_map_toggle_cursor가 이것을 XOR로 화면에 겹친다. 호출: stage_map_draw_nodes.
stage_map_make_cursor_block:
        ld   hl,0c0b0h                  ; 8410  만들 위치 X = C0h, Y = B0h
        ld   bc,01010h                  ; 8413  16x16픽셀
        ld   d,001h                     ; 8416  VRAM 페이지 1
        ld   a,077h                     ; 8418  색 7 (바이트당 2픽셀)
        call vdp_fill_rect_wrap_dy      ; 841A
        ret                             ; 841D

; ---- tbl_stage_map_node_ptr   841Eh-8429h  (파일 0441Eh, 12바이트)
; 스테이지 지도의 칸 기록 주소 표 (워드 6개, 색인 = 스테이지-1).
; 읽는 루틴: stage_map_draw_nodes, stage_map_walk_nodes_nodraw, stage_map_toggle_cursor.
tbl_stage_map_node_ptr:
        dw stage_map_node_1             ; 841E
        dw stage_map_node_2             ; 8420
        dw stage_map_node_3             ; 8422
        dw stage_map_node_4             ; 8424
        dw stage_map_node_5             ; 8426
        dw stage_map_node_6             ; 8428

; ---- stage_map_node_1   842Ah-842Eh  (파일 0442Ah, 5바이트)
; 칸 1의 기록: {Y, X, 타일맵 주소(뱅크 9), 그림 칸 번호}. 읽는 루틴: stage_map_read_node_record.
; 여섯 칸은 위 줄에 1, 2, 3, 아래 줄에 6, 5, 4 순서로 놓여 시계 방향으로 이어진다.
stage_map_node_1:
        db 00h,00h                      ; 842A  Y = 0, X = 0 (위 왼쪽)
        dw tilemap_stage_node_1         ; 842C
        db 08h                          ; 842E  그림 칸 번호

; ---- stage_map_node_2   842Fh-8433h  (파일 0442Fh, 5바이트)
; 칸 2의 기록. 형식은 칸 1과 같다.
stage_map_node_2:
        db 00h,30h                      ; 842F  Y = 0, X = 30h (위 가운데)
        dw tilemap_stage_node_2         ; 8431
        db 09h                          ; 8433  그림 칸 번호

; ---- stage_map_node_3   8434h-8438h  (파일 04434h, 5바이트)
; 칸 3의 기록. 형식은 칸 1과 같다.
stage_map_node_3:
        db 00h,60h                      ; 8434  Y = 0, X = 60h (위 오른쪽)
        dw tilemap_stage_node_3         ; 8436
        db 0Ah                          ; 8438  그림 칸 번호

; ---- stage_map_node_4   8439h-843Dh  (파일 04439h, 5바이트)
; 칸 4의 기록. 형식은 칸 1과 같다.
stage_map_node_4:
        db 30h,60h                      ; 8439  Y = 30h, X = 60h (아래 오른쪽)
        dw tilemap_stage_node_4         ; 843B
        db 0Dh                          ; 843D  그림 칸 번호

; ---- stage_map_node_5   843Eh-8442h  (파일 0443Eh, 5바이트)
; 칸 5의 기록. 형식은 칸 1과 같다.
stage_map_node_5:
        db 30h,30h                      ; 843E  Y = 30h, X = 30h (아래 가운데)
        dw tilemap_stage_node_5         ; 8440
        db 0Ch                          ; 8442  그림 칸 번호

; ---- stage_map_node_6   8443h-8447h  (파일 04443h, 5바이트)
; 칸 6의 기록. 형식은 칸 1과 같다.
stage_map_node_6:
        db 30h,00h                      ; 8443  Y = 30h, X = 0 (아래 왼쪽)
        dw tilemap_stage_node_6         ; 8445
        db 0Bh                          ; 8447  그림 칸 번호

; ---- stage_map_empty_hook   8448h  (파일 04448h)
; 아무 일도 하지 않는 빈 루틴. 호출: state15_key_F5 단계 1.
stage_map_empty_hook:
        ret                             ; 8448  내용 없음

; ---- load_stage_map_tiles   8449h  (파일 04449h)
; 스테이지 지도 화면용 타일을 올린다. 호출: state15_key_F5 단계 0(화면을 여는 때).
load_stage_map_tiles:
        ld   hl,tilescript_stage_map    ; 8449  타일 스크립트 (뱅크 4 62A5h)
        ld   a,004h                     ; 844C  타일 자리 = 4번째 블록
        jp   load_tiles_at_block        ; 844E

; ---- map_screen_save_window   8451h  (파일 04451h)
; 지도 창이 덮을 화면 부분을 VRAM 페이지 1의 (0, 30h)에 보관하고 스크롤 정지 비트를 켠다.
; 입력: H = 화면 X, L = 화면 Y, B = 폭, C = 높이. VDP 복사가 끝날 때까지 기다린다.
; 켜는 곳은 g_scroll_freeze이고 map_screen_restore_window가 끄는 곳은 g_scroll_freeze_req라 짝이 다르다.
; g_scroll_freeze는 플레이로 돌아간 첫 틱에 지워지므로 비트가 남지는 않는다.
map_screen_save_window:
        ld   a,(g_vscroll_px)           ; 8451  세로 스크롤 보정
        add  a,l                        ; 8454
        ld   l,a                        ; 8455
        ld   de,00030h                  ; 8456  보관 위치 X = 0, Y = 30h
        ld   a,004h                     ; 8459  페이지 0 → 페이지 1
        call vdp_copy_rect_wrap_sy      ; 845B  원본 Y가 255를 넘으면 둘로 나누어 복사
        ld   a,(g_scroll_freeze)        ; 845E
        set  1,a                        ; 8461  bit1 = 창 열림
        ld   (g_scroll_freeze),a        ; 8463
        jp   vdp_wait_command_end       ; 8466

; ---- map_screen_restore_window   8469h  (파일 04469h)
; 보관해 둔 화면 부분을 되돌리고 g_scroll_freeze_req의 bit1을 끈다.
; 입력: D = 화면 X, E = 화면 Y, B = 폭, C = 높이. VDP 복사가 끝날 때까지 기다린다.
map_screen_restore_window:
        ld   a,(g_vscroll_px)           ; 8469  세로 스크롤 보정
        add  a,e                        ; 846C
        ld   e,a                        ; 846D
        ld   hl,00030h                  ; 846E  보관 위치 X = 0, Y = 30h
        ld   a,001h                     ; 8471  페이지 1 → 페이지 0
        call vdp_copy_rect_wrap_dy      ; 8473  대상 Y가 255를 넘으면 둘로 나누어 복사
        ld   a,(g_scroll_freeze_req)    ; 8476
        res  1,a                        ; 8479  bit1 = 창 열림
        ld   (g_scroll_freeze_req),a    ; 847B
        jp   vdp_wait_command_end       ; 847E

; ---- stage_map_init_cursor   8481h  (파일 04481h)
; 이동권이 있으면 커서를 현재 스테이지에 놓고 그린다. 호출: state15_key_F5 단계 1.
stage_map_init_cursor:
        ld   a,(g_warp_tickets)         ; 8481
        or   a                          ; 8484
        ret  z                          ; 8485  이동권이 없으면 커서도 없음
        ld   a,(g_stage)                ; 8486
        ld   (g_stage_map_cursor),a     ; 8489  커서 = 현재 스테이지
        call stage_map_toggle_cursor    ; 848C  XOR로 겹쳐 나타나게 함
        ret                             ; 848F

; ---- stage_map_move_cursor   8490h  (파일 04490h)
; 좌우 입력으로 커서를 옮긴다. 1~6을 돌아가며, 옮겨졌으면 효과음 2를 낸다.
; 옛 자리를 XOR로 지우고 새 자리에 XOR로 그린다. 상하 입력이면 같은 자리에 두 번 그려 그대로 남는다.
; 끝에 ret이 없어 stage_map_wrap_stage_number로 이어지지만 그 결과는 쓰이지 않는다.
stage_map_move_cursor:
        ld   a,(g_stage_map_cursor)     ; 8490
        call stage_map_wrap_stage_number; 8493  B = C = 현재 커서
        ld   a,(g_input_pressed)        ; 8496  새로 눌린 입력
        and  00fh                       ; 8499  방향 입력만
        ret  z                          ; 849B  방향 입력 없음
        cp   008h                       ; 849C  오른쪽
        jr   nz,L_84A1                  ; 849E
        inc  c                          ; 84A0  다음 스테이지
L_84A1:
        cp   004h                       ; 84A1  왼쪽
        jr   nz,L_84A6                  ; 84A3
        dec  c                          ; 84A5  이전 스테이지

; 옛 커서를 지우고 새 커서를 그린다. B = 옛 번호, C = 새 번호(범위 정리 전).
L_84A6:
        ld   a,b                        ; 84A6  옛 번호
        push bc                         ; 84A7
        call stage_map_toggle_cursor    ; 84A8  같은 자리에 XOR하면 지워짐
        pop  bc                         ; 84AB
        ld   a,(g_stage_map_cursor)     ; 84AC
        push af                         ; 84AF
        ld   a,c                        ; 84B0  새 번호
        call stage_map_wrap_stage_number; 84B1  0은 6으로, 7은 1로
        ld   (g_stage_map_cursor),a     ; 84B4
        push af                         ; 84B7
        call stage_map_toggle_cursor    ; 84B8  새 자리에 그림
        pop  af                         ; 84BB  A = 새 번호
        pop  bc                         ; 84BC  B = 옛 번호
        cp   b                          ; 84BD  실제로 바뀌었는가
        ret  z                          ; 84BE  그대로면 소리 없음
        ld   a,(g_stage_map_cursor)     ; 84BF  바로 덮어써서 쓰이지 않는 읽기
        ld   a,002h                     ; 84C2  2 = 커서 이동 효과음
        call sound_request              ; 84C4

; ---- stage_map_wrap_stage_number   84C7h  (파일 044C7h)
; 스테이지 번호를 1~6으로 돌려 맞춘다.
; 입력: A. 출력: A = B = C = 1~6 (0이면 6, 7 이상이면 1). stage_map_move_cursor의 끝에서도 이어진다.
stage_map_wrap_stage_number:
        or   a                          ; 84C7  0인가
        jr   nz,L_84CC                  ; 84C8
        ld   a,006h                     ; 84CA  1에서 왼쪽으로 가면 6
L_84CC:
        cp   007h                       ; 84CC  7 이상인가
        jr   c,L_84D2                   ; 84CE
        ld   a,001h                     ; 84D0  6에서 오른쪽으로 가면 1
L_84D2:
        ld   b,a                        ; 84D2
        ld   c,a                        ; 84D3
        ret                             ; 84D4

; ---- stage_map_toggle_cursor   84D5h  (파일 044D5h)
; 스테이지 A의 칸에 커서 사각형을 XOR로 겹친다. 두 번 부르면 원래 그림으로 돌아온다.
; 입력: A = 스테이지 1~6, g_stage_map_cursor = 같은 번호. 파괴: A, BC, DE, HL, F
; 위 줄(1~3)은 칸 위쪽에서 18h, 아래 줄(4~6)은 8만큼 내려간 곳에 놓는다.
stage_map_toggle_cursor:
        dec  a                          ; 84D5  표는 0부터
        ld   hl,tbl_stage_map_node_ptr  ; 84D6
        call read_word_table_hl         ; 84D9  HL = 칸 기록
        call stage_map_read_node_record ; 84DC  B = 칸의 X, C = 칸의 Y
        ld   hl,01008h                  ; 84DF  칸 안쪽으로 X +10h, Y +8
        add  hl,bc                      ; 84E2
        ex   de,hl                      ; 84E3  DE = 그릴 위치
        ld   hl,0c0b0h                  ; 84E4  커서 원본: 페이지 1의 (C0h, B0h)
        ld   bc,01010h                  ; 84E7  16x16픽셀
        ld   a,(g_stage_map_cursor)     ; 84EA
        cp   004h                       ; 84ED  아래 줄(4~6)인가
        jr   nc,L_84F5                  ; 84EF
        ld   a,e                        ; 84F1
        add  a,010h                     ; 84F2  위 줄은 16픽셀 더 아래
        ld   e,a                        ; 84F4
L_84F5:
        ld   a,043h                     ; 84F5  페이지 1 → 0, 논리 연산 3 (XOR)
        jp   vdp_copy_logical_scrolled  ; 84F7  세로 스크롤을 더해 복사

; ---- state14_key_F4   84FAh  (파일 044FAh)
; 게임 상태 14(F4 지역 지도)의 처리. B = 하위 상태, djnz로 나눈다.
; 단계: 0 조건 확인과 화면 보관, 1 지도 그리기, 2 점 깜박임과 입력 대기, 3 되돌리고 플레이로.
; 호출: 뱅크 0 main_tick의 상태 표. 여기는 단계 1이다.
state14_key_F4:
        djnz L_8508                     ; 84FA  B = 1일 때만 이어짐
        call sprites_disable            ; 84FC  지도 위에 스프라이트가 겹치지 않게 함
        call area_map_draw_layout       ; 84FF  타일을 올리고 지도를 그림
        call area_map_blink_player_marker; 8502  플레이어 위치
        jp   next_substate              ; 8505

; 단계 2: 플레이어 점을 깜박이며 아무 입력이나 기다린다.
L_8508:
        djnz L_8515                     ; 8508  B = 2일 때만 이어짐
        call area_map_blink_player_marker; 850A  틱마다 색을 다시 정해 찍음
        ld   a,(g_input_pressed)        ; 850D  방향이든 버튼이든 새로 눌린 입력
        or   a                          ; 8510
        ret  z                          ; 8511  없으면 계속 표시
        jp   next_substate              ; 8512

; 단계 3: 화면을 되돌리고 플레이 상태로 돌아간다.
L_8515:
        djnz L_852B                     ; 8515  B = 3일 때만 이어짐
        ld   de,03814h                  ; 8517  화면 X = 38h, Y = 14h
        ld   bc,04c7ch                  ; 851A  폭 4Ch, 높이 7Ch
        call map_screen_restore_window  ; 851D  보관한 화면을 복원
        call sprites_enable             ; 8520
        call reload_all_tile_graphics   ; 8523  지도 타일이 덮은 지형·글자 타일을 다시 올림

; 상태 5(플레이)로 돌아간다. 단계 0의 조건이 맞지 않을 때도 이리로 온다.
L_8526:
        ld   a,005h                     ; 8526  5 = 플레이
        jp   set_state                  ; 8528

; 단계 0: 지도를 열 수 있는지 보고, 되면 횟수를 1 줄이고 화면을 보관한다.
; 보스 구역(열 3)이거나 지역 지도가 없으면 바로 플레이로 돌아간다.
L_852B:
        ld   a,(g_column)               ; 852B
        cp   003h                       ; 852E  일반 지역의 열은 0~2, 보스 구역은 3
        jr   nc,L_8526                  ; 8530  보스 구역에서는 열 수 없음
        ld   hl,g_area_map_uses         ; 8532
        ld   a,(hl)                     ; 8535
        or   a                          ; 8536  남은 사용 횟수
        jr   z,L_8526                   ; 8537  없으면 열지 않음
        dec  (hl)                       ; 8539  한 번 사용
        push bc                         ; 853A
        ld   a,(g_flags)                ; 853B  bit0 = 데모 재생 중
        and  001h                       ; 853E
        call nz,demo_input_step         ; 8540  데모면 재생 기록을 한 틱 더 진행 (이유 미확인)
        pop  bc                         ; 8543
        ld   hl,03814h                  ; 8544  화면 X = 38h, Y = 14h
        ld   bc,04c7ch                  ; 8547  폭 4Ch, 높이 7Ch
        call map_screen_save_window     ; 854A  덮을 부분을 보관
        ld   a,02fh                     ; 854D  2Fh = 지도 화면을 여는 효과음
        call sound_request              ; 854F
        jp   next_substate              ; 8552

; ---- state15_key_F5   8555h  (파일 04555h)
; 게임 상태 15(F5 스테이지 지도)의 처리. B = 하위 상태, djnz로 나눈다.
; 단계: 0 화면 보관, 1 지도 그리기, 2 커서와 결정, 3 되돌리고 플레이로, 4 다른 스테이지로 이동.
; g_stage_map_count는 열어도 줄지 않는다. 줄어드는 것은 이동할 때의 g_warp_tickets뿐이다.
; 호출: 뱅크 0 main_tick의 상태 표. 여기는 단계 1이다.
state15_key_F5:
        djnz L_857A                     ; 8555  B = 1일 때만 이어짐
        push bc                         ; 8557
        ld   a,(g_flags)                ; 8558  bit0 = 데모 재생 중
        and  001h                       ; 855B
        call nz,demo_input_step         ; 855D  데모면 재생 기록을 한 틱 더 진행 (이유 미확인)
        pop  bc                         ; 8560
        call stage_map_draw_nodes       ; 8561  칸을 버퍼에 놓음
        call sprites_disable            ; 8564
        call draw_buffer_ea00_screen    ; 8567  버퍼를 화면에 그림
        call stage_map_walk_nodes_nodraw; 856A  읽기만 하는 루틴 (효과 없음)
        call stage_map_empty_hook       ; 856D  빈 루틴
        ld   a,(g_warp_tickets)         ; 8570  이동권이 있어야
        or   a                          ; 8573
        call nz,stage_map_init_cursor   ; 8574  커서가 나타남
        jp   next_substate              ; 8577

; 단계 2: 이동권이 있으면 커서를 움직이고, 버튼을 누르면 닫거나 이동을 시작한다.
L_857A:
        djnz L_85B1                     ; 857A  B = 2일 때만 이어짐
        ld   a,(g_warp_tickets)         ; 857C  이동권이 있을 때만
        or   a                          ; 857F
        call nz,stage_map_move_cursor   ; 8580  좌우로 커서 이동
        ld   a,(g_input_pressed)        ; 8583
        and  030h                       ; 8586  bit4, bit5 = 버튼 A, B
        ret  z                          ; 8588  버튼을 누를 때까지 대기
        ld   a,(g_warp_tickets)         ; 8589
        or   a                          ; 858C
        jp   z,next_substate            ; 858D  이동권이 없으면 그냥 닫음 (단계 3)
        ld   a,(g_stage_map_cursor)     ; 8590  고른 스테이지가
        ld   hl,g_stage                 ; 8593
        cp   (hl)                       ; 8596  현재 스테이지와 같으면
        jp   z,next_substate            ; 8597  이동하지 않고 닫음 (단계 3)
        ld   a,058h                     ; 859A  58h = 스테이지 이동의 소리
        call sound_request              ; 859C
        ld   hl,g_warp_tickets          ; 859F
        dec  (hl)                       ; 85A2  이동권 1장 사용
        ld   a,03ch                     ; 85A3  60틱 대기
        ld   (g_state_timer),a          ; 85A5
        ld   a,004h                     ; 85A8  단계 4로 바로 건너뜀
        ld   (g_substate),a             ; 85AA
        call screen_disable             ; 85AD  이동하는 동안 화면을 끔
        ret                             ; 85B0

; 단계 3: 화면과 팔레트를 되돌리고 플레이로 돌아간다.
L_85B1:
        djnz L_85CA                     ; 85B1  B = 3일 때만 이어짐
        ld   de,04020h                  ; 85B3  화면 X = 40h, Y = 20h
        ld   bc,0f860h                  ; 85B6  폭 F8h, 높이 60h
        call map_screen_restore_window  ; 85B9  보관한 화면을 복원
        call load_area_palettes         ; 85BC  지도 팔레트를 지역 팔레트로 되돌림
        call sprites_enable             ; 85BF
        call reload_all_tile_graphics   ; 85C2  지도 타일이 덮은 지형·글자 타일을 다시 올림

; 상태 5(플레이)로 돌아간다. 단계 0에서 지도가 없을 때도 이리로 온다.
L_85C5:
        ld   a,005h                     ; 85C5  5 = 플레이
        jp   set_state                  ; 85C7

; 단계 4: 60틱을 기다린 뒤 고른 스테이지의 시작 위치로 옮긴다.
; 옮기기 전에 g_stage를 새 번호로 바꿔 두므로 area_change는 스테이지가 바뀐 것으로 보지 않는다.
L_85CA:
        djnz L_85E6                     ; 85CA  B = 4일 때만 이어짐
        ld   hl,g_state_timer           ; 85CC  단계 2에서 60으로 맞춘 타이머
        dec  (hl)                       ; 85CF
        ret  nz                         ; 85D0
        call clear_timed_item_effects   ; 85D1  무적 등 시간제 효과를 끝냄
        xor  a                          ; 85D4
        ld   (g_snd_save_lock),a        ; 85D5  채널 저장 잠금을 무조건 해제
        ld   a,(g_stage_map_cursor)     ; 85D8  고른 스테이지
        call restart_set_stage_start    ; 85DB  열 1, 스크롤 위치 1Fh, 좌표 (80h, 90h)로 재시작 기록
        call area_change                ; 85DE  기록한 지역을 적재
        ld   a,005h                     ; 85E1  5 = 플레이
        jp   set_state                  ; 85E3

; 단계 0: 스테이지 지도가 있으면 지도 타일을 올리고 화면을 보관한다.
L_85E6:
        ld   a,(g_stage_map_count)      ; 85E6
        or   a                          ; 85E9
        jr   z,L_85C5                   ; 85EA  지도가 없으면 바로 플레이로
        call load_stage_map_tiles       ; 85EC  지도용 타일
        ld   hl,04020h                  ; 85EF  화면 X = 40h, Y = 20h
        ld   bc,0f860h                  ; 85F2  폭 F8h, 높이 60h
        call map_screen_save_window     ; 85F5  덮을 부분을 보관
        ld   a,02fh                     ; 85F8  2Fh = 지도 화면을 여는 효과음
        call sound_request              ; 85FA
        jp   next_substate              ; 85FD

; ---- player_update   8600h  (파일 04600h)
; 플레이어의 한 틱: 상태 처리, 타이머와 사망 판정, 화면 좌표, 스프라이트, 안전 위치 기록.
; 파괴: 전부. 호출: 뱅크 0의 플레이 갱신.
; 새 타일 행이 나온 틱에만 뒷부분에서 재시작용 안전 위치(g_safe_*)를 갱신한다.
player_update:
        ld   a,(g_cheat_invincible)     ; 8600  무적 치트
        ld   c,a                        ; 8603
        ld   a,(g_cheat_C4D1)           ; 8604  디버그 치트
        or   c                          ; 8607  둘 중 하나라도 켜져 있으면
        jr   z,L_860F                   ; 8608
        ld   a,07fh                     ; 860A  매 틱 최대값으로 채워 죽지 않게 함
        ld   (g_player_hp),a            ; 860C

; 상태 처리와 그리기 준비.
L_860F:
        call player_scroll_adjust_prev_y; 860F  스크롤된 만큼 직전 Y도 옮겨 비교 기준을 맞춤
        call player_state_dispatch      ; 8612  g_player_state별 처리
        call player_timers_and_death_check; 8615  무적·몸통 공격 타이머, HP가 음수면 사망
        call player_save_prev_pos       ; 8618  다음 틱의 벽 충돌 처리에 쓸 위치
        ld   a,(g_player_state)         ; 861B
        cp   003h                       ; 861E  3 = 끌려가는 상태. 화면 Y를 스스로 정한다
        call nz,player_update_screen_pos; 8620  그릴 위치와 점프 그림자
        call player_build_sprites       ; 8623  스프라이트 속성과 색을 만듦
        ld   a,(g_new_row_flag)         ; 8626  새 타일 행으로 넘어간 틱인가
        or   a                          ; 8629
        ret  z                          ; 862A  아니면 안전 위치는 그대로
        ld   a,(g_player_x)             ; 862B
        ld   d,a                        ; 862E  D = 플레이어 X
        ld   a,(g_player_y)             ; 862F
        ld   e,a                        ; 8632  E = 플레이어 Y
        call terrain_attr_at            ; 8633  A = 지형 속성, E = 타일 번호
        dec  e                          ; 8636  E가 0인지 플래그만 세움
        inc  e                          ; 8637
        ret  z                          ; 8638  타일 0은 안전 위치로 쓰지 않음
        cp   000h                       ; 8639  00h = 보통 땅
        jr   z,L_8644                   ; 863B
        cp   028h                       ; 863D  28h = 깊은 물
        jr   z,L_8644                   ; 863F
        cp   020h                       ; 8641  20h = 얕은 물
        ret  nz                         ; 8643  그 밖의 지형은 기록하지 않음

; 화면 양 끝이 아니면 현재 위치를 안전 위치로 기록한다.
L_8644:
        ld   a,(g_player_x)             ; 8644
        sub  00dh                       ; 8647  X가 0Dh~F2h인지 한 번에 비교
        cp   0e6h                       ; 8649
        ret  nc                         ; 864B  옆 열로 넘어가는 가장자리는 제외
        ld   a,(g_vscroll_px)           ; 864C
        and  007h                       ; 864F  타일 행 안의 미세 스크롤 (0~7)
        ld   c,a                        ; 8651
        ld   a,(g_player_x)             ; 8652
        ld   (g_safe_x),a               ; 8655
        ld   a,(g_player_y)             ; 8658
        add  a,c                        ; 865B  Y를 타일 행 기준으로 맞춤
        ld   (g_safe_y),a               ; 865C
        ld   hl,(g_scroll_pos)          ; 865F  스크롤 위치 (타일 행)
        ld   (g_safe_pos),hl            ; 8662
        ld   a,(g_scroll_fine)          ; 8665
        ld   (g_safe_fine),a            ; 8668
        ld   a,(g_area)                 ; 866B
        ld   (g_safe_area),a            ; 866E
        ret                             ; 8671

; ---- player_state_dispatch   8672h  (파일 04672h)
; 플레이어 위치의 지형 속성을 읽어 두고 g_player_state에 맞는 처리로 뛴다.
; 점프(1)가 아니면 먼저 점프 높이와 속도를 0으로 한다. 호출: player_update.
player_state_dispatch:
        ld   a,(g_player_x)             ; 8672
        ld   d,a                        ; 8675  D = 플레이어 X
        ld   a,(g_player_y)             ; 8676
        ld   e,a                        ; 8679  E = 플레이어 Y
        call terrain_attr_at            ; 867A  A = 지형 속성
        ld   (g_player_terrain),a       ; 867D  각 상태가 물인지 등을 볼 때 씀
        ld   a,(g_player_state)         ; 8680
        cp   001h                       ; 8683  1 = 점프
        call nz,player_clear_jump_height; 8685  점프가 아니면 높이와 점프 속도를 0으로
        ld   a,(g_player_state)         ; 8688
        call jump_inline_table          ; 868B  뒤따르는 표로 분기. 처리가 끝나면 player_update로 돌아감

; ---- b02_jtab_868E   868Eh-8699h  (파일 0468Eh, 12바이트)
; 플레이어 상태별 처리 표 (워드 6개, 색인 = g_player_state).
b02_jtab_868E:
        dw player_st0_walk              ; 868E  [0] 걷기
        dw player_st1_jump              ; 8690  [1] 점프
        dw player_st2_death             ; 8692  [2] 사망
        dw player_st3_drawn_in          ; 8694  [3] 지형에 끌려감
        dw player_st4_swim              ; 8696  [4] 헤엄
        dw player_st5_reset             ; 8698  [5] 걷기로 되돌림

; ---- player_st5_reset   869Ah  (파일 0469Ah)
; 상태 5: 상태를 0(걷기)으로 바꾸기만 한다. 단계(g_player_step)는 건드리지 않는다.
player_st5_reset:
        xor  a                          ; 869A
        ld   (g_player_state),a         ; 869B  다음 틱부터 걷기
        ret                             ; 869E

; ---- player_st0_walk_set_state0   869Fh  (파일 0469Fh)
; 상태를 걷기로 바꾸고 바로 걷기 처리로 이어진다. 호출하는 코드를 찾지 못함.
player_st0_walk_set_state0:
        ld   hl,00000h                  ; 869F  상태 0, 단계 0
        call player_set_state           ; 86A2

; ---- player_st0_walk   86A5h  (파일 046A5h)
; 상태 0(걷기): 버튼 B로 점프를 시작하고, 아니면 방향대로 움직인다.
; 이동 뒤 지형이 물(속성 2xh)이면 헤엄 상태로 바꾼다. 끌려갈 조건이면 player_enter_drawn_in로 간다.
player_st0_walk:
        ld   a,(g_input_pressed)        ; 86A5  새로 눌린 입력만 본다
        and  020h                       ; 86A8  bit5 = 버튼 B
        jr   z,L_86B5                   ; 86AA
        ld   hl,00001h                  ; 86AC  상태 1(점프), 단계 0
        call player_set_state           ; 86AF
        jp   player_jump_st0_takeoff    ; 86B2  이번 틱에 바로 도약

; 방향과 속도 단계로 속도를 정해 움직인다.
L_86B5:
        call player_read_direction      ; 86B5  g_player_dir = 방향 (0 정지, 1~8)
        ld   hl,tbl_walk_speed_ptr      ; 86B8
        ld   a,(g_ram_timer)            ; 86BB  몸통 공격 중인가
        or   a                          ; 86BE
        ld   a,003h                     ; 86BF  몸통 공격 중에는 가장 빠른 단계 3 (플래그는 유지)
        jr   nz,L_86C6                  ; 86C1
        ld   a,(g_item_speed_lv)        ; 86C3  평소에는 아이템으로 얻은 속도 단계
L_86C6:
        call read_word_table_hl         ; 86C6  HL = 그 단계의 방향별 속도 표
        call player_set_velocity_from_dir; 86C9  vx, vy를 정함
        call player_integrate_position  ; 86CC  위치에 속도와 외력을 더함
        call player_terrain_collide     ; 86CF  벽이면 되돌리고 지형 속성을 다시 읽음
        call cond_player_drawn_in       ; 86D2  zero = 끌려갈 조건 (E810h = 40h)
        jp   z,player_enter_drawn_in    ; 86D5  상태 3으로
        ld   a,(g_scroll_freeze)        ; 86D8  스크롤이 멈춰 있고
        or   a                          ; 86DB
        jr   z,L_86EF                   ; 86DC
        ld   a,(g_player_dir)           ; 86DE
        or   a                          ; 86E1
        jr   nz,L_86EF                  ; 86E2  방향 입력도 없으면
        ld   a,004h                     ; 86E4  가운데 그림으로 서 있는 자세
        ld   (g_player_anim_frame),a    ; 86E6
        ld   a,002h                     ; 86E9  다시 움직이면 2틱 뒤 다음 그림
        ld   (g_player_anim_timer),a    ; 86EB
        ret                             ; 86EE

; 걷는 그림을 넘기고 물에 들어갔는지 본다.
L_86EF:
        ld   hl,anim_walk               ; 86EF  걷기 그림 목록
        ld   c,005h                     ; 86F2  그림마다 5틱
        call player_anim_tick           ; 86F4
        ld   a,(g_player_terrain)       ; 86F7
        and  0f0h                       ; 86FA  상위 4비트 = 지형 종류
        cp   028h                       ; 86FC  하위 4비트를 지운 뒤라 28h와는 같을 수 없음
        jr   z,L_8703                   ; 86FE
        cp   020h                       ; 8700  2xh = 물
        ret  nz                         ; 8702  물이 아니면 계속 걷기
L_8703:
        ld   hl,00004h                  ; 8703  상태 4(헤엄), 단계 0
        jp   player_set_state           ; 8706

; ---- player_st4_swim   8709h  (파일 04709h)
; 상태 4(헤엄): 걷기와 비슷하지만 깊은 물(28h)에서는 점프할 수 없고 가장 느린 속도로 움직인다.
; 물에서 벗어나면 걷기로 돌아간다.
player_st4_swim:
        ld   a,(g_input_pressed)        ; 8709
        and  020h                       ; 870C  bit5 = 버튼 B
        jr   z,L_8720                   ; 870E
        ld   a,(g_player_terrain)       ; 8710
        cp   028h                       ; 8713  28h = 깊은 물
        jr   z,L_8720                   ; 8715  깊은 물에서는 점프 불가
        ld   hl,00001h                  ; 8717  상태 1(점프), 단계 0
        call player_set_state           ; 871A
        jp   player_jump_st0_takeoff    ; 871D  이번 틱에 바로 도약

; 물의 깊이에 맞는 속도로 움직인다.
L_8720:
        call player_read_direction      ; 8720  g_player_dir = 방향
        ld   hl,tbl_speed_lv0           ; 8723  깊은 물의 속도 = 단계 0
        ld   a,(g_player_terrain)       ; 8726
        and  00fh                       ; 8729  하위 4비트 = 물의 깊이
        cp   008h                       ; 872B  8 = 깊은 물
        jr   z,L_8740                   ; 872D  몸통 공격이나 속도 아이템도 듣지 않음
        ld   hl,tbl_walk_speed_ptr      ; 872F
        ld   a,(g_ram_timer)            ; 8732  얕은 물은 걷기와 같은 규칙
        or   a                          ; 8735
        ld   a,003h                     ; 8736  몸통 공격 중에는 단계 3
        jr   nz,L_873D                  ; 8738
        ld   a,(g_item_speed_lv)        ; 873A  평소에는 아이템으로 얻은 속도 단계
L_873D:
        call read_word_table_hl         ; 873D  HL = 방향별 속도 표
L_8740:
        call player_set_velocity_from_dir; 8740  vx, vy를 정함
        call player_integrate_position  ; 8743  위치에 속도와 외력을 더함
        call player_terrain_collide     ; 8746  벽 처리, 지형 속성을 다시 읽음
        ld   hl,anim_swim               ; 8749  헤엄 그림 목록
        ld   c,005h                     ; 874C  그림마다 5틱
        call player_anim_tick           ; 874E
        ld   a,(g_player_terrain)       ; 8751
        xor  028h                       ; 8754  2xh면 상위 4비트가 0이 됨
        and  0f0h                       ; 8756
        ret  z                          ; 8758  아직 물속
        ld   hl,00000h                  ; 8759  상태 0(걷기), 단계 0
        jp   player_set_state           ; 875C

; ---- player_st1_jump   875Fh  (파일 0475Fh)
; 상태 1(점프): 단계(g_player_step)로 바로 뒤의 표를 골라 뛴다.
player_st1_jump:
        ld   a,(g_player_step)          ; 875F
        call jump_inline_table          ; 8762  뒤따르는 표로 분기

; ---- b02_jtab_8765   8765h-876Ch  (파일 04765h, 8바이트)
; 점프의 단계별 처리 표 (워드 4개, 색인 = g_player_step).
b02_jtab_8765:
        dw player_jump_st0_takeoff      ; 8765  [0] 도약
        dw player_jump_st1_airborne     ; 8767  [1] 공중
        dw player_jump_st2_touchdown            ; 8769  [2] 착지
        dw player_jump_st3_land_result          ; 876B  [3] 착지 결과 판정

; ---- player_jump_st0_takeoff   876Dh  (파일 0476Dh)
; 점프 단계 0: 속도와 그림을 정하고 단계를 올린 뒤 같은 틱에 공중 처리로 이어진다.
; 지형 속성 bit1이면 첫 호출이 상태를 0으로 되돌리지만 여기서 멈추지는 않는다.
; 그래서 소리와 첫 공중 처리는 실행되고, 다음 틱에 걷기로 돌아간다.
player_jump_st0_takeoff:
        call player_jump_cancel_on_attr_bit1; 876D  점프할 수 없는 지형이면 상태를 걷기로
        ld   a,00bh                     ; 8770  0Bh = 점프 효과음
        call sound_request              ; 8772
        call player_read_direction      ; 8775  뛰는 순간의 방향이 끝까지 유지됨
        ld   hl,tbl_jump_velocity       ; 8778  첫 워드 = 점프 속도 0540h, 이어서 방향별 vx, vy
        call player_load_jump_velocity  ; 877B
        ld   a,004h                     ; 877E  4 = 그림 프레임
        ld   (g_player_anim_frame),a    ; 8780
        xor  a                          ; 8783
        ld   (g_player_anim_index),a    ; 8784  그림 목록의 처음부터
        inc  a                          ; 8787
        ld   (g_player_anim_timer),a    ; 8788  다음 갱신 때 바로 다음 그림
        call player_next_substate       ; 878B  단계 1(공중)

; ---- player_jump_st1_airborne   878Eh  (파일 0478Eh)
; 점프 단계 1: 중력을 적용하며 움직이다가 높이가 0 아래로 내려가면 착지 단계로 간다.
player_jump_st1_airborne:
        call player_add_scroll_to_y     ; 878E  스크롤된 틱이면 Y를 1 내려 지형을 따라감
        call player_anim_jump           ; 8791
        call player_apply_jump_gravity  ; 8794  점프 속도를 줄이고 높이와 X, Y를 갱신
        call player_terrain_collide     ; 8797  벽이면 되돌림. 못 되돌리면 g_player_stuck
        ld   a,(g_player_height)        ; 879A  높이 정수부
        or   a                          ; 879D
        ret  p                          ; 879E  아직 0 이상이면 공중
        call cond_player_drawn_in       ; 879F  zero = 끌려갈 조건 (E810h = 40h)
        jp   z,player_enter_drawn_in    ; 87A2  상태 3으로
        call player_clear_jump_height   ; 87A5  높이와 점프 속도를 0으로
        jr   player_next_substate       ; 87A8  단계 2(착지)

; ---- player_jump_st2_touchdown   87AAh  (파일 047AAh)
; 점프 단계 2: 착지한 첫 틱. 점프할 때의 vx, vy로 한 번 더 움직이고 단계 3으로 간다.
player_jump_st2_touchdown:
        call player_add_scroll_to_y     ; 87AA  스크롤된 틱이면 Y를 1 내림
        ld   a,001h                     ; 87AD
        ld   (g_player_delay),a         ; 87AF  쓰기만 하며 점프의 다음 단계는 이 값을 보지 않음
        call player_integrate_position  ; 87B2  남은 속도로 한 번 더 이동
        call player_terrain_collide     ; 87B5
        jr   player_next_substate       ; 87B8  단계 3

; ---- player_jump_st3_land_result   87BAh  (파일 047BAh)
; 점프 단계 3: 내린 곳에 따라 다음 상태를 정한다. 땅은 걷기, 물은 헤엄, 벽 속이면 사망.
player_jump_st3_land_result:
        call player_add_scroll_to_y     ; 87BA  스크롤된 틱이면 Y를 1 내림
        ld   a,001h                     ; 87BD
        ld   (g_player_anim_timer),a    ; 87BF  다음 갱신 때 바로 그림을 바꿈
        ld   a,001h                     ; 87C2
        ld   (g_player_anim_index),a    ; 87C4  목록의 첫 그림부터
        call player_integrate_position  ; 87C7  한 번 더 이동
        call player_terrain_collide     ; 87CA  g_player_terrain도 다시 읽음
        ld   a,(g_player_stuck)         ; 87CD  점프 중 벽에 끼였는가
        or   a                          ; 87D0
        jr   nz,L_87F4                  ; 87D1  끼였으면 사망
        ld   a,(g_player_terrain)       ; 87D3
        cp   028h                       ; 87D6  28h = 깊은 물
        jr   z,L_87E9                   ; 87D8
        cp   020h                       ; 87DA  20h = 얕은 물
        jr   z,L_87E9                   ; 87DC
        ld   a,00dh                     ; 87DE  0Dh = 착지 효과음
        call sound_request              ; 87E0
        ld   hl,00000h                  ; 87E3  상태 0(걷기), 단계 0
        jp   player_set_state           ; 87E6

; 물에 내렸을 때.
L_87E9:
        ld   a,00ch                     ; 87E9  0Ch = 물에 들어가는 효과음
        call sound_request              ; 87EB
        ld   hl,00004h                  ; 87EE  상태 4(헤엄), 단계 0
        jp   player_set_state           ; 87F1

; 벽에 끼인 채 내렸을 때.
L_87F4:
        ld   hl,00002h                  ; 87F4  상태 2(사망), 단계 0
        jp   player_set_state           ; 87F7

; ---- player_next_substate   87FAh  (파일 047FAh)
; 플레이어 상태 안의 단계를 1 올린다. 파괴: HL, F
player_next_substate:
        ld   hl,g_player_step           ; 87FA  g_player_state 바로 다음 바이트
        inc  (hl)                       ; 87FD
        ret                             ; 87FE

; ---- player_set_state   87FFh  (파일 047FFh)
; 플레이어 상태와 단계를 함께 바꾼다. 입력: L = 상태, H = 단계.
player_set_state:
        ld   (g_player_state),hl        ; 87FF  워드로 써서 g_player_step까지 바꿈
        ret                             ; 8802

; ---- player_st2_death   8803h  (파일 04803h)
; 상태 2(사망) 단계 0: 재시작 위치를 정하고 사망 연출을 시작한다. 단계 1은 player_death_wait에 있다.
player_st2_death:
        ld   a,(g_player_step)          ; 8803
        dec  a                          ; 8806  단계 1인가
        jp   z,player_death_wait        ; 8807  이미 시작했으면 연출 계속
        xor  a                          ; 880A
        ld   (g_player_stuck),a         ; 880B  벽에 끼임 표시 해제
        call player_set_restart_after_death; 880E  재시작할 지역과 좌표를 기록
        xor  a                          ; 8811
        ld   (g_snd_resume_req),a       ; 8812  저장한 음악을 되살리지 않음
        ld   (g_snd_save_lock),a        ; 8815  채널 저장 잠금 해제
        ld   (g_player_anim_index),a    ; 8818  사망 그림 목록의 처음부터
        inc  a                          ; 881B
        ld   (g_player_anim_timer),a    ; 881C  다음 갱신 때 바로 다음 그림
        ld   a,05ah                     ; 881F  90틱
        ld   (g_player_death_timer),a   ; 8821
        call player_next_substate       ; 8824  단계 1
        ld   a,06ah                     ; 8827  6Ah = 사망 음악
        jp   sound_request_filtered     ; 8829

; ---- player_set_restart_after_death   882Ch  (파일 0482Ch)
; 사망 뒤 재시작할 위치를 정한다. 뱅크 6의 암호 만들기에서도 부른다.
; 일반 지역(열 0~2)은 안전 위치 g_safe_*를 화면 Y 50h에 맞춰 쓴다.
; 보스 구역(열 3)은 고정 위치를 쓰고 g_restart_area는 바꾸지 않는다. 출력: g_restart_*. 파괴: A, DE, HL, F
player_set_restart_after_death:
        ld   a,(g_column)               ; 882C
        cp   003h                       ; 882F  3 = 보스 구역
        jr   nc,L_8845                  ; 8831  고정 위치로
        ld   a,(g_stage)                ; 8833
        cp   005h                       ; 8836  비교 결과를 쓰는 곳이 없음
        jr   L_8854                     ; 8838

; ---- player_set_restart_column1   883Ah  (파일 0483Ah)
; 현재 스테이지의 열 1로 되돌리고 고정 위치에서 재시작하게 한다. 호출하는 코드를 찾지 못함.
; L_8845부터는 위 루틴이 보스 구역에서 함께 쓴다.
player_set_restart_column1:
        ld   a,001h                     ; 883A  열 1 = 스테이지의 시작 열
        ld   (g_column),a               ; 883C
        call area_from_stage_column     ; 883F  A = (스테이지-1) x 3 + 열
        ld   (g_restart_area),a         ; 8842

; 고정 위치: 좌표 (80h, 80h), 스크롤 위치 1Fh.
L_8845:
        ld   a,080h                     ; 8845  화면 가운데
        ld   (g_restart_x),a            ; 8847
        ld   (g_restart_y),a            ; 884A
        ld   hl,0001fh                  ; 884D  스테이지를 시작할 때와 같은 스크롤 위치
        ld   (g_restart_pos),hl         ; 8850
        ret                             ; 8853

; 안전 위치에서 재시작: 같은 지형 위에 서도록 스크롤 위치를 다시 계산한다.
; 재시작 스크롤 위치 = (안전 위치의 스크롤 위치 + 10 - 안전 Y/8) mod 192. 10은 화면 Y 50h의 타일 행이다.
L_8854:
        ld   a,050h                     ; 8854  재시작할 때의 화면 Y
        ld   (g_restart_y),a            ; 8856
        ld   a,(g_safe_x)               ; 8859  X는 그대로
        ld   (g_restart_x),a            ; 885C
        ld   a,(g_safe_y)               ; 885F
        rrca                            ; 8862  세 번 돌려
        rrca                            ; 8863
        rrca                            ; 8864
        and  01fh                       ; 8865  Y/8 = 화면에서의 타일 행
        sub  00ah                       ; 8867  50h/8 = 10행과의 차이
        neg                             ; 8869  10 - 행. 위쪽에 있었으면 양수
        ld   e,a                        ; 886B  부호 있는 값을 DE로 넓힘
        rlca                            ; 886C  부호를 carry로
        sbc  a,a                        ; 886D  0 또는 FFh
        ld   d,a                        ; 886E
        ld   hl,(g_safe_pos)            ; 886F
        add  hl,de                      ; 8872  그만큼 스크롤 위치를 옮김
        call mod_192                    ; 8873  0~191로 맞춤
        ld   (g_restart_pos),hl         ; 8876
        xor  a                          ; 8879
        ld   (g_restart_height),a       ; 887A  땅에 선 채로 시작
        ld   a,(g_safe_area)            ; 887D
        ld   (g_restart_area),a         ; 8880
        ret                             ; 8883

; ---- mod_192   8884h  (파일 04884h)
; 스크롤 위치를 0~191로 맞춘다. 지도 한 바퀴 = 48블록 x 4행 = 192행.
; 입력: HL(부호 있음). 출력: HL = 0~191. 파괴: A, DE, F. 뱅크 1에서도 부른다.
mod_192:
        ld   a,h                        ; 8884  부호 확인
        or   a                          ; 8885
        ld   de,000c0h                  ; 8886  192행
        jp   m,L_8896                   ; 8889  음수면 더해 가는 쪽으로

; 0 이상: 192보다 작아질 때까지 뺀다.
L_888C:
        or   a                          ; 888C  carry를 지우고 빼고 다시 더해 HL < 192인지 본다
        sbc  hl,de                      ; 888D
        add  hl,de                      ; 888F
        ret  c                          ; 8890  HL < 192면 끝
        or   a                          ; 8891
        sbc  hl,de                      ; 8892  192를 뺌
        jr   L_888C                     ; 8894

; 음수: 0~191에 들어올 때까지 192를 더한다.
L_8896:
        or   a                          ; 8896  위와 같은 방법의 비교
        sbc  hl,de                      ; 8897
        add  hl,de                      ; 8899
        ret  c                          ; 889A  0~191에 들어옴
        add  hl,de                      ; 889B  192를 더함
        jr   L_8896                     ; 889C

; 상태 2(사망) 단계 1: 사망 그림을 넘기며 90틱을 기다린 뒤 플레이를 끝낸다.
player_death_wait:
        call player_anim_death          ; 889E  땅과 물에서 다른 그림 목록을 씀
        ld   hl,g_player_death_timer    ; 88A1  사망 연출 카운터
        dec  (hl)                       ; 88A4
        ret  nz                         ; 88A5  아직 연출 중
        xor  a                          ; 88A6
        ld   (g_play_active),a          ; 88A7  0 = 플레이 종료. 메인 쪽이 잔기 처리로 넘어감
        ret                             ; 88AA

; ---- dec_byte_at_hl   88ABh  (파일 048ABh)
; (HL)을 1 줄인다. 호출하는 코드를 찾지 못함.
dec_byte_at_hl:
        dec  (hl)                       ; 88AB  한 바이트 감소
        ret                             ; 88AC

; 상태 3(지형에 끌려감)으로 들어간다. 걷기와 점프에서 cond_player_drawn_in이 zero일 때 온다.
; 그 조건은 E810h = 40h인데, 일부러 40h를 쓰는 코드를 찾지 못했다. 실제로 일어나는지는 미확인.
; X 속도만 0으로 하고 Y 속도(g_player_vy)는 남긴다.
player_enter_drawn_in:
        ld   a,001h                     ; 88AD
        ld   (g_player_delay),a         ; 88AF  지연 카운터 (단계 2에서 0Ah로 다시 정함)
        ld   (g_weapon_flag_c841),a     ; 88B2  쓰기만 하는 바이트
        ld   hl,00000h                  ; 88B5
        ld   (g_player_vx),hl           ; 88B8  옆으로는 움직이지 않음
        ld   l,003h                     ; 88BB  L = 상태 3, H = 단계 0
        xor  a                          ; 88BD
        ld   (g_player_anim_index),a    ; 88BE  그림 목록의 처음부터
        inc  a                          ; 88C1
        ld   (g_player_anim_timer),a    ; 88C2  다음 갱신 때 바로 다음 그림
        call player_set_state           ; 88C5
        ret                             ; 88C8

; ---- player_st3_drawn_in   88C9h  (파일 048C9h)
; 상태 3(지형에 끌려감). 단계 0 떨어짐, 1 몸이 아래부터 가려짐, 2 대기 뒤 관문 0으로 이동.
; 단계 0: 지형 속성 40h 위에 있는 동안 그리는 위치를 아래로 내린다.
player_st3_drawn_in:
        ld   a,(g_player_step)          ; 88C9
        dec  a                          ; 88CC  단계 1이면 zero, 2 이상이면 양수
        jr   z,L_8906                   ; 88CD  단계 1로
        jp   p,L_894C                   ; 88CF  단계 2로
        call player_anim_drawn_in       ; 88D2
        ld   hl,(g_player_vz)           ; 88D5
        ld   de,0fac0h                  ; 88D8  낙하 속도 한계 -0540h (-5.25)
        call cp_hl_de                   ; 88DB  부호 없는 비교
        jr   nc,L_88E1                  ; 88DE  FAC0h 이상이면 그대로
        ex   de,hl                      ; 88E0  작으면(양수도 포함) FAC0h로. 낙하 속도의 한계가 된다

; 떨어지는 속도로 높이를 줄여 화면에서 내려가게 한다.
L_88E1:
        ld   (g_player_vz),hl           ; 88E1
        call player_apply_jump_gravity  ; 88E4  높이가 음수로 커져 그리는 Y가 내려감
        call player_update_screen_pos   ; 88E7  그리는 X, Y 계산
        ld   a,(g_player_draw_x)        ; 88EA
        ld   d,a                        ; 88ED  D = 그리는 X
        ld   a,(g_player_draw_y)        ; 88EE
        ld   (g_player_drag_y),a        ; 88F1  단계 1에서 고정할 Y
        cp   0f1h                       ; 88F4  화면 아래를 벗어났으면
        jp   nc,player_next_substate    ; 88F6  단계 1로
        add  a,008h                     ; 88F9  8픽셀 아래의 지형을 본다
        ld   e,a                        ; 88FB
        call terrain_solid_at           ; 88FC  D = 지형 속성
        ld   a,d                        ; 88FF
        cp   040h                       ; 8900  40h = 끌어들이는 지형
        ret  z                          ; 8902  아직 그 위면 계속 떨어짐
        jp   player_next_substate       ; 8903  가장자리에 닿으면 단계 1

; 단계 1: 그리는 Y는 고정하고, 더 내려간 깊이에 따라 세 가지 그림으로 바꾼다.
; 깊이 0~4는 14h, 5~9는 18h, 0Ah~0Eh는 1Ch, 0Fh 이상이면 숨기고 단계 2로 간다.
L_8906:
        call player_apply_jump_gravity  ; 8906  보이지 않는 높이는 계속 내려감
        call player_update_screen_pos   ; 8909
        ld   a,(g_player_drag_y)        ; 890C  단계 0에서 멈춘 Y
        ld   d,a                        ; 890F
        ld   a,(g_player_draw_y)        ; 8910
        sub  d                          ; 8913  멈춘 뒤 내려간 깊이
        cp   005h                       ; 8914  깊이 0~4
        jr   nc,L_891C                  ; 8916
        ld   c,014h                     ; 8918  첫 번째 그림
        jr   L_893C                     ; 891A

; 깊이 5~9인지 본다.
L_891C:
        cp   00ah                       ; 891C  깊이 5~9
        jr   nc,L_8924                  ; 891E
        ld   c,018h                     ; 8920  두 번째 그림
        jr   L_893C                     ; 8922

; 깊이 0Ah~0Eh인지 본다.
L_8924:
        cp   00fh                       ; 8924  깊이 0Ah~0Eh
        jr   nc,L_892C                  ; 8926
        ld   c,01ch                     ; 8928  세 번째 그림
        jr   L_893C                     ; 892A

; 완전히 들어감: 화면 밖으로 숨기고 10틱 대기를 건다.
L_892C:
        ld   a,0f0h                     ; 892C  화면 아래 바깥
        ld   (g_player_draw_y),a        ; 892E
        ld   a,002h                     ; 8931  단계 2
        ld   (g_player_step),a          ; 8933
        ld   a,00ah                     ; 8936  10틱
        ld   (g_player_delay),a         ; 8938
        ret                             ; 893B

; 그리는 Y를 고정하고, 목표 그림 C보다 앞선 그림이면 C로 바꾼다.
L_893C:
        ld   a,d                        ; 893C  D = 단계 0에서 멈춘 Y
        ld   (g_player_draw_y),a        ; 893D
        ld   a,(g_player_anim_frame)    ; 8940
        and  07eh                       ; 8943  bit0(패턴 전송 완료 표시)을 뺀 프레임 번호
        cp   c                          ; 8945
        ret  nc                         ; 8946  이미 그 그림이거나 더 뒤의 그림
        ld   a,c                        ; 8947
        ld   (g_player_anim_frame),a    ; 8948  새 그림. bit0 = 0이라 패턴을 다시 전송
        ret                             ; 894B

; 단계 2: 10틱 뒤 현재 위치를 돌아올 위치로 기록하고 관문 0의 목적지(지역 14h)로 옮긴다.
L_894C:
        call player_delay_tick          ; 894C  zero = 대기 끝
        ret  nz                         ; 894F
        call player_save_return_record  ; 8950  g_return_*에 지역, 스크롤 위치, 좌표를 기록
        ld   a,000h                     ; 8953  관문 0
        call gate_warp_by_index         ; 8955  지역 변경 요청
        ld   a,(g_stage)                ; 8958
        cp   008h                       ; 895B  스테이지 번호는 1~6이라 8이 되는 경우를 찾지 못함
        ld   hl,00000h                  ; 895D  상태 0(걷기), 단계 0
        jr   nz,L_8964                  ; 8960
        inc  l                          ; 8962  스테이지 8이면 상태 2(사망)
        inc  l                          ; 8963

; 정한 상태로 바꾸고 끝낸다.
L_8964:
        jp   player_set_state           ; 8964

; ---- player_timers_and_death_check   8967h  (파일 04967h)
; 무적과 몸통 공격 타이머를 줄이고, 둘 다 없을 때 HP가 음수면 사망 상태로 바꾼다.
; 타이머는 32프레임마다 1 줄며 그때마다 소리를 낸다. 남은 값이 1~4면 경고음으로 바뀐다.
; 무적이 켜져 있는 동안에는 몸통 공격 타이머가 줄지 않는다. 호출: player_update.
player_timers_and_death_check:
        ld   a,(g_boss_dead)            ; 8967
        or   a                          ; 896A
        ret  nz                         ; 896B  보스 격파 뒤에는 시간도 사망도 멈춤
        ld   a,(g_player_state)         ; 896C
        cp   002h                       ; 896F  2 = 사망 중
        ret  z                          ; 8971
        ld   hl,g_invincible_timer      ; 8972  무적 타이머
        ld   a,(hl)                     ; 8975
        or   a                          ; 8976
        jr   nz,L_898B                  ; 8977  무적 중
        ld   hl,g_ram_timer             ; 8979  몸통 공격 타이머
        ld   a,(hl)                     ; 897C
        or   a                          ; 897D
        jr   nz,L_89A4                  ; 897E  몸통 공격 중
        ld   a,(g_player_hp)            ; 8980  남은 피격 허용 횟수
        or   a                          ; 8983
        ret  p                          ; 8984  0 이상이면 살아 있음
        ld   hl,00002h                  ; 8985  상태 2(사망), 단계 0
        jp   player_set_state           ; 8988

; 무적 중: 점멸 값을 정하고 32프레임마다 타이머를 줄인다. HL = g_invincible_timer.
L_898B:
        ld   a,(g_play_frame_counter)   ; 898B
        and  002h                       ; 898E  2프레임마다 0과 2가 바뀜
        ld   (g_player_blink_inv),a     ; 8990  무적 점멸 선택값
        ld   a,(g_play_frame_counter)   ; 8993
        and  01fh                       ; 8996  32프레임에 한 번
        ret  nz                         ; 8998
        dec  (hl)                       ; 8999  무적 타이머 -1
        ld   a,(hl)                     ; 899A
        cp   005h                       ; 899B  남은 값이 4 이하
        jr   c,L_89C1                   ; 899D  경고음 쪽으로
        ld   a,015h                     ; 899F  15h = 무적 중의 소리
        jp   sound_request_filtered     ; 89A1

; 몸통 공격 중: 무적과 같은 방식이며, 타이머가 줄 때마다 g_player_hp를 0으로 맞춘다.
L_89A4:
        ld   a,(g_play_frame_counter)   ; 89A4
        and  002h                       ; 89A7  2프레임마다 0과 2가 바뀜
        ld   (g_player_blink_ram),a     ; 89A9  몸통 공격 점멸 선택값
        ld   a,(g_play_frame_counter)   ; 89AC
        and  01fh                       ; 89AF  32프레임에 한 번
        ret  nz                         ; 89B1
        dec  (hl)                       ; 89B2  몸통 공격 타이머 -1
        xor  a                          ; 89B3
        ld   (g_player_hp),a            ; 89B4  효과 중 줄어든 HP를 되돌림 (0 = 한 대 더 맞으면 사망)
        ld   a,(hl)                     ; 89B7
        cp   005h                       ; 89B8  남은 값이 4 이하
        jr   c,L_89C1                   ; 89BA
        ld   a,014h                     ; 89BC  14h = 몸통 공격 중의 소리
        jp   sound_request_filtered     ; 89BE

; 남은 값이 1~4면 경고음을 내고, 0이면 소리 없이 끝낸다.
L_89C1:
        or   a                          ; 89C1
        ret  z                          ; 89C2  방금 효과가 끝남
        ld   a,025h                     ; 89C3  25h = 곧 끝난다는 경고음
        jp   sound_request_filtered     ; 89C5

; ---- player_save_return_record   89C8h  (파일 049C8h)
; 지형에 끌려간 플레이어가 돌아올 위치(지역, 스크롤 위치, x, y)를 g_return_rec에 적는다.
; 입력: 없음. 파괴: A, F, HL. 호출: player_st3_drawn_in의 마지막 단계.
; 이 기록을 읽는 코드는 뱅크 1 6042h뿐인데, 그 루틴을 호출하는 코드를 찾지 못함.
player_save_return_record:
        ld   hl,(g_scroll_pos)          ; 89C8  스크롤 위치 (타일 행 단위)
        ld   (g_return_pos),hl          ; 89CB
        ld   a,(g_area)                 ; 89CE  현재 지역
        ld   (g_return_area),a          ; 89D1
        ld   a,(g_player_x)             ; 89D4  플레이어 x
        ld   (g_return_x),a             ; 89D7
        ld   a,(g_player_y)             ; 89DA  플레이어 y
        ld   (g_return_y),a             ; 89DD
        xor  a                          ; 89E0
        ld   (g_return_height),a        ; 89E1  높이 칸은 0으로
        ld   a,080h                     ; 89E4  bit7 = 기록이 유효하다는 표시
        ld   (g_return_rec),a           ; 89E6
        ret                             ; 89E9

; ---- player_add_scroll_to_y   89EAh  (파일 049EAh)
; 이번 틱에 화면이 스크롤했으면 플레이어 y를 1 늘려 지면에 붙어 있게 한다.
; 파괴: A, F. 호출: 점프 상태의 공중, 착지 단계.
player_add_scroll_to_y:
        ld   a,(g_scroll_delta)         ; 89EA  이번 틱에 움직인 스크롤 픽셀 수
        or   a                          ; 89ED
        ret  z                          ; 89EE  스크롤이 없으면 그대로
        ld   a,(g_player_y)             ; 89EF
        inc  a                          ; 89F2  이동량과 관계없이 1픽셀만 내린다
        ld   (g_player_y),a             ; 89F3
        ret                             ; 89F6

; ---- cond_player_drawn_in   89F7h  (파일 049F7h)
; 플레이어가 지형에 끌려 들어가는 조건인지 검사한다.
; 출력: Z = 조건 성립(E810h가 40h). 파괴: A, F. 호출: 걷기 상태, 점프 상태의 공중 단계.
; 40h를 직접 쓰는 코드를 찾지 못함. E810h에 쓰는 곳은 뱅크 3 A018h(객체 A 주소)뿐이고 하위 바이트는 00h나 80h이다.
; 그래서 이 조건으로 상태 3에 들어가는 일은 없어 보인다(추정).
cond_player_drawn_in:
        ld   a,(0e810h)                 ; 89F7  임시 영역의 바이트. 40h를 직접 쓰는 코드는 찾지 못함
        cp   040h                       ; 89FA  Z면 호출자가 끌려가는 상태 3을 시작
        ret                             ; 89FC

; ---- player_jump_cancel_on_attr_bit1   89FDh  (파일 049FDh)
; 이륙할 때 발밑 지형 속성의 bit1이 켜져 있으면 상태를 0(걷기)으로 되돌려 점프를 막는다.
; 파괴: A, F, HL. 호출: player_jump_st0_takeoff.
; 호출자는 결과를 보지 않으므로 점프 효과음과 속도 설정은 그대로 실행된다.
player_jump_cancel_on_attr_bit1:
        ld   a,(g_player_terrain)       ; 89FD  플레이어 위치의 지형 속성
        and  002h                       ; 8A00  bit1 = 점프할 수 없는 자리
        ret  z                          ; 8A02
        ld   hl,00000h                  ; 8A03  상태 0(걷기), 단계 0
        jp   player_set_state           ; 8A06

; ---- a_xor_half_shl_unused   8A09h  (파일 04A09h)
; A의 비트를 섞는 짧은 계산(A와 A를 오른쪽으로 돌린 값의 XOR 뒤 왼쪽 회전). 용도 미확인.
; 입력: A, carry. 출력: A. 보조 레지스터 H를 쓴다. 호출하는 코드를 찾지 못함.
a_xor_half_shl_unused:
        exx                             ; 8A09
        ld   h,a                        ; 8A0A  원래 값을 H'에 보관
        rra                             ; 8A0B  carry를 끼워 오른쪽으로 회전
        xor  h                          ; 8A0C  원래 값과 XOR
        rla                             ; 8A0D  왼쪽으로 되돌림
        exx                             ; 8A0E
        ret                             ; 8A0F

; ---- player_save_prev_pos   8A10h  (파일 04A10h)
; 현재 좌표를 직전 틱 좌표로 저장한다. 벽에 막혔을 때 되돌릴 값이다.
; 파괴: HL. 호출: player_update(매 틱 상태 처리 뒤), 플레이어 초기화 두 곳.
player_save_prev_pos:
        ld   hl,(g_player_x16)          ; 8A10  x 좌표 (8.8)
        ld   (g_player_prev_x16),hl     ; 8A13
        ld   hl,(g_player_y16)          ; 8A16  y 좌표 (8.8)
        ld   (g_player_prev_y16),hl     ; 8A19
        ret                             ; 8A1C

; ---- player_scroll_adjust_prev_y   8A1Dh  (파일 04A1Dh)
; 화면이 스크롤했으면 저장된 직전 y도 1픽셀 내려 배경과 맞춘다.
; 파괴: A, F, HL. 호출: player_update의 맨 앞.
player_scroll_adjust_prev_y:
        ld   a,(g_scroll_delta)         ; 8A1D  이번 틱의 스크롤 픽셀 수
        or   a                          ; 8A20
        ret  z                          ; 8A21  스크롤이 없으면 그대로
        ld   hl,(g_player_prev_y16)     ; 8A22
        inc  h                          ; 8A25  상위 바이트 = 정수부이므로 1픽셀
        ld   (g_player_prev_y16),hl     ; 8A26
        ret                             ; 8A29

; ---- player_terrain_collide   8A2Ah  (파일 04A2Ah)
; 이동한 뒤의 벽 충돌을 처리하고, 발밑 지형 속성을 g_player_terrain에 갱신한다.
; 파괴: AF, DE, HL. 호출: 걷기, 수영, 점프의 각 단계.
; g_player_in_wall이 켜져 있으면(벽 속에서 시작한 경우) 충돌 처리를 쉬고, 벽을 벗어나면 끈다.
player_terrain_collide:
        ld   a,(g_player_in_wall)       ; 8A2A  벽 속에서 시작했다는 표시
        or   a                          ; 8A2D
        call z,player_resolve_wall_collision; 8A2E  표시가 없을 때만 충돌 처리
        ld   a,(g_player_x)             ; 8A31
        ld   d,a                        ; 8A34  검사할 x
        ld   a,(g_player_y)             ; 8A35
        ld   e,a                        ; 8A38  검사할 y
        call terrain_attr_at            ; 8A39  A = 발밑 지형 속성
        ld   (g_player_terrain),a       ; 8A3C
        rrca                            ; 8A3F  bit0(막힘)을 carry로
        ret  c                          ; 8A40  아직 벽 속이면 표시를 그대로 둔다
        xor  a                          ; 8A41
        ld   (g_player_in_wall),a       ; 8A42  벽을 벗어났으므로 다음 틱부터 충돌 처리
        ret                             ; 8A45

; ---- player_resolve_wall_collision   8A46h  (파일 04A46h)
; 플레이어의 y를 20h~D0h로 제한하고, 벽에 들어갔으면 직전 좌표로 되돌린다.
; y만, x만, 둘 다의 차례로 되돌려 보므로 벽을 따라 미끄러질 수 있다. 정수부만 되돌린다.
; 직전 좌표도 막혀 있으면 끼인 것이다. 점프 중이면 g_player_stuck을 켜고, 아니면 상태 2(사망)로 간다.
; 파괴: AF, DE, HL. 호출: player_terrain_collide.
player_resolve_wall_collision:
        ld   a,(g_player_y)             ; 8A46
        cp   0d0h                       ; 8A49  아래쪽 한계 D0h
        call nc,player_clamp_y_bottom   ; 8A4B  D0h 이상이면 D0h로. A에는 제한된 직전 y가 남는다
        cp   020h                       ; 8A4E  위쪽 한계 20h
        call c,player_clamp_y_top       ; 8A50  20h 미만이면 20h로
        ld   a,(g_player_x)             ; 8A53
        ld   d,a                        ; 8A56  D = 새 x
        ld   a,(g_player_y)             ; 8A57
        ld   e,a                        ; 8A5A  E = 새 y
        call terrain_solid_at           ; 8A5B  carry = 막힌 지형 (속성 bit0)
        ret  nc                         ; 8A5E  막히지 않았으면 끝
        ld   a,(g_player_x)             ; 8A5F  y만 되돌린 자리를 검사
        ld   d,a                        ; 8A62  D = 새 x
        ld   a,(g_player_prev_y)        ; 8A63
        ld   e,a                        ; 8A66  E = 직전 y
        call terrain_solid_at           ; 8A67  y만 되돌리면 빠져나오는가
        jr   nc,L_8ABB                  ; 8A6A  그렇다: 직전 y로
        ld   a,(g_player_prev_x)        ; 8A6C  x만 되돌린 자리를 검사
        ld   d,a                        ; 8A6F  D = 직전 x
        ld   a,(g_player_y)             ; 8A70
        ld   e,a                        ; 8A73  E = 새 y
        call terrain_solid_at           ; 8A74  x만 되돌리면 빠져나오는가
        jr   nc,player_restore_prev_x   ; 8A77  그렇다: 직전 x로
        ld   a,(g_player_prev_x)        ; 8A79  둘 다 되돌린 자리를 검사
        ld   d,a                        ; 8A7C  D = 직전 x
        ld   a,(g_player_prev_y)        ; 8A7D
        ld   e,a                        ; 8A80  E = 직전 y
        call player_restore_prev_pos    ; 8A81  둘 다 되돌린다 (DE는 그대로)
        call terrain_solid_at           ; 8A84  직전 자리 자체가 막혔는지 확인
        ret  nc                         ; 8A87  막히지 않았으면 끝
        ld   a,(g_player_state)         ; 8A88
        cp   001h                       ; 8A8B  점프 중인가
        jr   z,L_8A96                   ; 8A8D  점프 중이면 사망을 착지 때로 미룬다
        ld   hl,00002h                  ; 8A8F  상태 2(사망), 단계 0
        jp   player_set_state           ; 8A92

; ---- noop_unused_8a95   8A95h  (파일 04A95h)
; ret 하나뿐인 자리. 호출하는 코드를 찾지 못함.
noop_unused_8a95:
        ret                             ; 8A95

; 점프 중에 벽에 끼었을 때. 표시만 남기고 스크롤을 멈춘다. 착지 결과 단계가 표시를 보고 사망시킨다.
L_8A96:
        ld   a,001h                     ; 8A96
        ld   (g_player_stuck),a         ; 8A98  착지하면 사망
        ld   hl,g_scroll_freeze_req     ; 8A9B
        set  7,(hl)                     ; 8A9E  bit7 = 끼임에 따른 스크롤 정지 요청
        ret                             ; 8AA0

; ---- player_clamp_y_bottom   8AA1h  (파일 04AA1h)
; y를 아래쪽 한계 D0h로 맞추고, 직전 y도 D0h를 넘지 않게 한다.
; 출력: A = 제한된 직전 y. 파괴: F.
player_clamp_y_bottom:
        ld   a,0d0h                     ; 8AA1  아래쪽 한계
        ld   (g_player_y),a             ; 8AA3
        ld   a,(g_player_prev_y)        ; 8AA6  직전 y의 정수부
        cp   0d0h                       ; 8AA9  직전 y도 D0h 이상인가
        ret  c                          ; 8AAB  한계 안이면 그대로
        ld   a,0d0h                     ; 8AAC
        ld   (g_player_prev_y),a        ; 8AAE
        ret                             ; 8AB1

; ---- player_clamp_y_top   8AB2h  (파일 04AB2h)
; y를 위쪽 한계 20h로 맞춘다. 직전 y는 고치지 않는다. 파괴: A.
player_clamp_y_top:
        ld   a,020h                     ; 8AB2  위쪽 한계
        ld   (g_player_y),a             ; 8AB4
        ret                             ; 8AB7

; ---- player_restore_prev_pos   8AB8h  (파일 04AB8h)
; 직전 x와 y의 정수부를 되돌린다. 8ABBh로 들어오면 y만 되돌린다.
; 파괴: A. DE는 보존되어 호출자가 좌표를 다시 쓴다.
player_restore_prev_pos:
        call player_restore_prev_x      ; 8AB8  x를 먼저 되돌린다
L_8ABB:
        ld   a,(g_player_prev_y)        ; 8ABB  직전 y의 정수부
        ld   (g_player_y),a             ; 8ABE  x는 그대로 두고 y만
        ret                             ; 8AC1

; ---- player_restore_prev_x   8AC2h  (파일 04AC2h)
; x의 정수부를 직전 값으로 되돌린다. 파괴: A.
player_restore_prev_x:
        ld   a,(g_player_prev_x)        ; 8AC2  직전 x의 정수부
        ld   (g_player_x),a             ; 8AC5
        ret                             ; 8AC8

; ---- dec_c82b_if_nonzero   8AC9h  (파일 04AC9h)
; g_unused_c82b가 0이 아니면 1 줄인다. 호출하는 코드를 찾지 못함.
dec_c82b_if_nonzero:
        ld   a,(g_unused_c82b)          ; 8AC9
        or   a                          ; 8ACC
        ret  z                          ; 8ACD  0이면 멈춤
        dec  a                          ; 8ACE
        ld   (g_unused_c82b),a          ; 8ACF  줄인 값 저장
        ret                             ; 8AD2

; ---- player_delay_tick   8AD3h  (파일 04AD3h)
; 플레이어 지연 카운터를 1 줄인다.
; 출력: Z = 다 지났음. 파괴: A, F. 호출: player_st3_drawn_in의 마지막 대기.
player_delay_tick:
        ld   a,(g_player_delay)         ; 8AD3
        or   a                          ; 8AD6  이미 0이면 Z로 복귀
        ret  z                          ; 8AD7
        dec  a                          ; 8AD8  0이 되는 순간에도 Z
        ld   (g_player_delay),a         ; 8AD9
        ret                             ; 8ADC

; ---- player_read_direction   8ADDh  (파일 04ADDh)
; 눌려 있는 방향 입력을 방향 번호 0~8로 바꿔 g_player_dir에 넣는다.
; 파괴: AF, DE, HL. 호출: 걷기, 수영, 점프 이륙.
player_read_direction:
        ld   a,(g_input_held)           ; 8ADD  눌려 있는 입력
        and  00fh                       ; 8AE0  상하좌우 4비트만
        ld   hl,tbl_joy_to_dir          ; 8AE2  입력 비트 조합 -> 방향 번호
        ld   e,a                        ; 8AE5
        ld   d,000h                     ; 8AE6
        add  hl,de                      ; 8AE8
        ld   a,(hl)                     ; 8AE9  방향 번호
        ld   (g_player_dir),a           ; 8AEA
        ret                             ; 8AED

; ---- tbl_joy_to_dir   8AEEh-8AFDh  (파일 04AEEh, 16바이트)
; 입력 비트(bit0 상, 1 하, 2 좌, 3 우)를 방향 번호로 바꾸는 16바이트 표.
; 방향: 0 정지, 1 오른쪽, 2 오른쪽 위, 3 위, 4 왼쪽 위, 5 왼쪽, 6 왼쪽 아래, 7 아래, 8 오른쪽 아래.
; 상하나 좌우를 함께 누르면 그 축은 상쇄된다. player_read_direction이 g_input_held & 0Fh로 읽는다.
tbl_joy_to_dir:
        db 00h,03h,07h,00h,05h,04h,06h,05h,01h,02h,08h,01h,00h,03h,07h,00h          ; 8AEE  색인 = 입력 하위 4비트

; ---- player_set_velocity_from_dir   8AFEh  (파일 04AFEh)
; 속도 표에서 현재 방향의 x, y 속도를 꺼내 g_player_vx, g_player_vy에 넣는다.
; 입력: HL = 표(방향마다 4바이트 {vx, vy}, 8.8). 파괴: AF, BC, DE, HL.
; 호출: 걷기, 수영. player_load_jump_velocity에서도 이어진다.
player_set_velocity_from_dir:
        ld   a,(g_player_dir)           ; 8AFE  방향 0~8
        add  a,a                        ; 8B01  방향 x 4바이트
        add  a,a                        ; 8B02
        ld   e,a                        ; 8B03
        ld   d,000h                     ; 8B04
        add  hl,de                      ; 8B06  그 방향의 항목
        ld   e,(hl)                     ; 8B07  DE = x 속도
        inc  hl                         ; 8B08
        ld   d,(hl)                     ; 8B09
        inc  hl                         ; 8B0A
        ld   c,(hl)                     ; 8B0B  BC = y 속도
        inc  hl                         ; 8B0C
        ld   b,(hl)                     ; 8B0D
        ld   (g_player_vx),de           ; 8B0E
        ld   (g_player_vy),bc           ; 8B12
        ret                             ; 8B16

; ---- player_load_jump_velocity   8B17h  (파일 04B17h)
; 점프 속도를 적재한다. 표의 첫 워드는 위로 뜨는 속도, 그 뒤는 방향별 수평 속도이다.
; 입력: HL = tbl_jump_velocity. 파괴: AF, BC, DE, HL. 호출: player_jump_st0_takeoff.
player_load_jump_velocity:
        ld   e,(hl)                     ; 8B17  DE = 높이 방향의 첫 속도
        inc  hl                         ; 8B18
        ld   d,(hl)                     ; 8B19
        inc  hl                         ; 8B1A
        ld   (g_player_vz),de           ; 8B1B  높이 속도 (8.8)
        jp   player_set_velocity_from_dir; 8B1F  HL은 바로 뒤의 방향별 표를 가리킨다

; ---- player_clear_velocity   8B22h  (파일 04B22h)
; x, y, 높이 속도를 모두 0으로 한다. 파괴: DE. 호출하는 코드를 찾지 못함.
player_clear_velocity:
        ld   de,00000h                  ; 8B22  속도 0
        ld   (g_player_vz),de           ; 8B25  높이 속도
        ld   de,00000h                  ; 8B29
        ld   (g_player_vx),de           ; 8B2C  x 속도
        ld   (g_player_vy),de           ; 8B30  y 속도
        ret                             ; 8B34

; ---- player_apply_jump_gravity   8B35h  (파일 04B35h)
; 점프 중력을 적용하고 높이를 갱신한 뒤, 이어서 아래 player_integrate_position으로 위치를 옮긴다.
; 파괴: F, DE, HL. 호출: 점프의 공중 단계, 끌려가는 상태의 두 단계.
player_apply_jump_gravity:
        ld   hl,0ffa0h                  ; 8B35  중력: 매 틱 속도에서 0060h(0.375)를 뺀다
        ld   de,(g_player_vz)           ; 8B38
        add  hl,de                      ; 8B3C
        ld   (g_player_vz),hl           ; 8B3D  새 높이 속도
        ld   hl,(g_player_height16)     ; 8B40  높이 += 속도 (둘 다 8.8 고정소수점)
        ld   de,(g_player_vz)           ; 8B43
        add  hl,de                      ; 8B47  새 높이
        ld   (g_player_height16),hl     ; 8B48  음수가 되면 호출자가 착지로 본다

; ---- player_integrate_position   8B4Bh  (파일 04B4Bh)
; 플레이어 좌표에 자기 속도와 외력을 더하고, 외력은 한 번 쓴 뒤 지운다.
; 파괴: F, DE, HL. 호출: 걷기, 수영, 점프 착지 단계. 위 루틴에서도 이어진다.
player_integrate_position:
        ld   hl,(g_player_x16)          ; 8B4B
        ld   de,(g_player_vx)           ; 8B4E  자기 x 속도
        add  hl,de                      ; 8B52  자기 속도를 더하고
        ld   de,(g_player_push_x)       ; 8B53  외부에서 더해 준 x 이동량
        add  hl,de                      ; 8B57  외력도 더한다
        ld   (g_player_x16),hl          ; 8B58  새 x (8.8)
        ld   hl,(g_player_y16)          ; 8B5B
        ld   de,(g_player_vy)           ; 8B5E  자기 y 속도
        add  hl,de                      ; 8B62  자기 속도를 더하고
        ld   de,(g_player_push_y)       ; 8B63  외부에서 더해 준 y 이동량
        add  hl,de                      ; 8B67  외력도 더한다
        ld   (g_player_y16),hl          ; 8B68  새 y (8.8)
        ld   hl,00000h                  ; 8B6B  외력은 한 틱만 유효
        ld   (g_player_push_x),hl       ; 8B6E
        ld   (g_player_push_y),hl       ; 8B71
        ret                             ; 8B74

; ---- player_anim_tick   8B75h  (파일 04B75h)
; 플레이어 애니메이션 타이머를 줄이고, 다 되면 목록의 다음 프레임으로 넘긴다.
; 입력: HL = 목록 {감기 값 N, 프레임들}, C = 프레임 지속 틱. 색인은 1~N-1을 돈다.
; 출력: Z = 이번에 프레임이 바뀜, NZ = 그대로. 파괴: AF, DE, HL.
; 호출: 걷기, 수영, 아래의 사망, 끌려감, 점프 루틴.
player_anim_tick:
        ld   a,(g_player_anim_timer)    ; 8B75  현재 프레임의 남은 틱
        dec  a                          ; 8B78
        ld   (g_player_anim_timer),a    ; 8B79
        ret  nz                         ; 8B7C  아직 남았으면 NZ로 복귀
        ld   a,c                        ; 8B7D  다음 프레임의 지속 틱
        ld   (g_player_anim_timer),a    ; 8B7E
        ld   a,(g_player_anim_index)    ; 8B81
        inc  a                          ; 8B84  색인이 감기 값에 닿았는가
        cp   (hl)                       ; 8B85
        jr   c,L_8B8A                   ; 8B86  아직이면 그대로
        ld   a,001h                     ; 8B88  첫 프레임(1)으로 되감는다
L_8B8A:
        ld   (g_player_anim_index),a    ; 8B8A  새 색인
        ld   e,a                        ; 8B8D
        ld   d,000h                     ; 8B8E
        add  hl,de                      ; 8B90  목록의 그 색인. 0번 자리는 감기 값
        ld   a,(hl)                     ; 8B91  새 프레임 값
        ld   (g_player_anim_frame),a    ; 8B92  bit0이 0이므로 새 패턴을 VRAM에 올리게 된다
        xor  a                          ; 8B95  Z = 프레임이 바뀜
        ret                             ; 8B96

; ---- player_anim_death   8B97h  (파일 04B97h)
; 사망 애니메이션. 물(속성 2xh)에서는 anim_death_water, 그 밖에서는 anim_death_ground를 쓴다.
; 파괴: AF, DE, HL. 호출: player_st2_death의 단계 1. 지속 시간은 anim_death_time에서 읽는다.
player_anim_death:
        ld   hl,anim_death_ground       ; 8B97  땅에서 죽는 목록
        ld   a,(g_player_terrain)       ; 8B9A  발밑 지형 속성
        xor  028h                       ; 8B9D  상위 4비트가 2이면 아래 and 뒤 0
        and  0f0h                       ; 8B9F
        jr   nz,L_8BA6                  ; 8BA1  물이 아니면 땅 목록 그대로
        ld   hl,anim_death_water        ; 8BA3  물에서 죽는 목록
L_8BA6:
        call player_anim_tick           ; 8BA6  C는 정하지 않지만 아래에서 지속 틱을 덮어쓴다
        ret  nz                         ; 8BA9  프레임이 바뀌지 않았으면 끝
        ld   hl,anim_death_time         ; 8BAA  프레임별 지속 틱
        jp   L_8BCA                     ; 8BAD

; ---- player_anim_drawn_in   8BB0h  (파일 04BB0h)
; 지형에 끌려갈 때의 애니메이션. 파괴: AF, DE, HL. 호출: player_st3_drawn_in의 첫 단계.
player_anim_drawn_in:
        ld   hl,anim_drawn_in           ; 8BB0  점점 작아지는 것으로 보이는 프레임 목록 (추정)
        call player_anim_tick           ; 8BB3
        ret  nz                         ; 8BB6  프레임이 바뀌지 않았으면 끝
        ld   hl,anim_drawn_in_time      ; 8BB7  프레임별 지속 틱
        jp   L_8BCA                     ; 8BBA

; ---- player_anim_jump   8BBDh  (파일 04BBDh)
; 점프 애니메이션. 파괴: AF, DE, HL. 호출: player_jump_st1_airborne.
player_anim_jump:
        ld   hl,anim_jump               ; 8BBD
        call player_anim_tick           ; 8BC0
        ret  nz                         ; 8BC3  프레임이 바뀌지 않았으면 끝
        ld   hl,anim_jump_time          ; 8BC4  프레임별 지속 틱
        jp   L_8BCA                     ; 8BC7

; 새 프레임의 지속 틱을 시간 목록에서 읽어 타이머에 넣는다. 위 세 루틴의 공통 끝부분.
; 입력: HL = 시간 목록. 색인은 1부터이므로 목록의 0번 바이트는 읽히지 않는다.
L_8BCA:
        ld   a,(g_player_anim_index)    ; 8BCA  방금 바뀐 프레임 색인
        ld   e,a                        ; 8BCD
        ld   d,000h                     ; 8BCE
        add  hl,de                      ; 8BD0
        ld   a,(hl)                     ; 8BD1  그 프레임의 지속 틱
        ld   (g_player_anim_timer),a    ; 8BD2  C로 넣은 값을 덮어쓴다
        ret                             ; 8BD5

; ---- player_clear_jump_height   8BD6h  (파일 04BD6h)
; 점프 높이와 높이 속도를 0으로 한다. 파괴: HL.
; 호출: player_state_dispatch(점프가 아닐 때마다), 점프의 공중 단계가 끝날 때.
player_clear_jump_height:
        ld   hl,00000h                  ; 8BD6
        ld   (g_player_height16),hl     ; 8BD9  높이 (8.8)
        ld   (g_player_vz),hl           ; 8BDC  높이 속도 (8.8)
        ret                             ; 8BDF

; ---- player_update_screen_pos   8BE0h  (파일 04BE0h)
; 화면에 그릴 좌표를 계산하고, 점프 중이면 그림자 좌표도 계산한다.
; 파괴: AF, HL. 호출: player_update(상태 3은 제외), player_st3_drawn_in.
player_update_screen_pos:
        call player_calc_draw_pos       ; 8BE0  그릴 x와 y
        ld   a,(g_player_state)         ; 8BE3
        cp   001h                       ; 8BE6  상태 1 = 점프
        call z,player_calc_shadow_pos   ; 8BE8  점프일 때만 그림자
        ret                             ; 8BEB

; ---- player_calc_draw_pos   8BECh  (파일 04BECh)
; 그릴 좌표를 구한다: x는 그대로, y는 지면의 y에서 점프 높이를 뺀 값.
; y가 0 아래로 내려가면 F1h로 두어 화면 밖에 숨긴다. 파괴: AF, HL.
player_calc_draw_pos:
        ld   hl,g_player_x              ; 8BEC
        ld   a,(hl)                     ; 8BEF
        ld   (g_player_draw_x),a        ; 8BF0  그릴 x
        inc  hl                         ; 8BF3
        inc  hl                         ; 8BF4
        ld   a,(hl)                     ; 8BF5  지면의 y
        inc  hl                         ; 8BF6
        inc  hl                         ; 8BF7
        sub  (hl)                       ; 8BF8  y - 높이 정수부 (HL = g_player_height)
        ld   (g_player_draw_y),a        ; 8BF9
        rra                             ; 8BFC  뺄셈의 빌림을 bit7로 옮긴다
        xor  (hl)                       ; 8BFD  높이가 음수일 때는 빌림의 뜻이 반대
        ret  p                          ; 8BFE  정상 범위면 끝
        ld   a,0f1h                     ; 8BFF  위쪽 밖으로 나감: 화면에 안 보이는 y
        ld   (g_player_draw_y),a        ; 8C01
        ret                             ; 8C04

; ---- player_calc_shadow_pos   8C05h  (파일 04C05h)
; 그림자 좌표에 지면의 x, y를 복사한다(높이는 빼지 않는다). 파괴: A, HL. 점프 중에만 불린다.
player_calc_shadow_pos:
        ld   hl,g_player_x              ; 8C05  그림자는 지면 좌표를 쓴다
        ld   a,(hl)                     ; 8C08
        ld   (g_player_shadow_x),a      ; 8C09  그림자 x
        inc  hl                         ; 8C0C
        inc  hl                         ; 8C0D
        ld   a,(hl)                     ; 8C0E  지면의 y
        ld   hl,g_player_draw_x         ; 8C0F  이 HL은 쓰이지 않는다
        ld   (g_player_shadow_y),a      ; 8C12  그림자 y
        ret                             ; 8C15

; ---- player_build_sprites   8C16h  (파일 04C16h)
; 플레이어 몸 스프라이트 4장(6~9번)과 그림자(31번)의 속성과 색을 버퍼에 만든다.
; 색은 보통 프레임 기록에서 읽고, 무적이나 몸통 공격으로 점멸하는 틱에는 단색으로 바꾼다.
; 파괴: AF, BC, DE, HL, 보조 BC와 HL. 호출: player_update.
player_build_sprites:
        ld   hl,tbl_player_frame_ptr    ; 8C16  프레임별 기록 포인터 표
        call player_copy_frame_attr     ; 8C19  속성 16바이트 복사. HL = 프레임 기록
        ld   a,(g_player_state)         ; 8C1C
        cp   002h                       ; 8C1F  사망 상태인가
        jr   z,L_8C2F                   ; 8C21  사망 중에는 점멸하지 않는다
        ld   a,(g_player_blink_inv)     ; 8C23  무적 점멸 (0 또는 2)
        or   a                          ; 8C26
        jr   nz,L_8C34                  ; 8C27
        ld   a,(g_player_blink_ram)     ; 8C29  몸통 공격 점멸 (0 또는 2)
        or   a                          ; 8C2C
        jr   nz,L_8C39                  ; 8C2D
L_8C2F:
        call player_fill_sprite_colors  ; 8C2F  프레임 기록의 색 사용
        jr   L_8C3F                     ; 8C32
L_8C34:
        ld   hl,player_flash_colours_alt; 8C34  무적 점멸: 네 장 모두 색 0
        jr   L_8C3C                     ; 8C37
L_8C39:
        ld   hl,player_flash_colours    ; 8C39  몸통 공격 점멸: 네 장 모두 색 0Ah
L_8C3C:
        call player_fill_sprite_colors  ; 8C3C
L_8C3F:
        call player_fill_shadow_color   ; 8C3F  그림자 색은 점프와 관계없이 늘 채운다
        call player_offset_sprites_by_pos; 8C42  상대 좌표에 그릴 좌표를 더한다
        ld   a,(g_player_state)         ; 8C45
        cp   001h                       ; 8C48  상태 1 = 점프
        jp   z,L_8C65                   ; 8C4A  점프 중이면 그림자를 보인다
        jp   L_8C7B                     ; 8C4D  아니면 그림자를 숨긴다

; ---- player_copy_frame_attr   8C50h  (파일 04C50h)
; 현재 프레임의 스프라이트 기록 16바이트를 속성 버퍼 E618h(6~9번 스프라이트)로 복사한다.
; 입력: HL = 포인터 표. 출력: HL = 프레임 기록. 파괴: AF, BC, DE.
; g_sprite_attrs_player라는 이름과 달리 이 자리는 플레이어의 몸이다. 플레이어 탄은 E600h~E617h를 쓴다.
player_copy_frame_attr:
        ld   a,(g_player_anim_frame)    ; 8C50  프레임 (4의 배수, bit0 = 전송 표시)
        rrca                            ; 8C53  두 번 돌려 4로 나눔 = 프레임 번호
        rrca                            ; 8C54
        and  03fh                       ; 8C55  회전으로 올라온 하위 비트를 지움
        call read_word_table_hl         ; 8C57  HL = 프레임 기록
        push hl                         ; 8C5A
        ld   bc,00010h                  ; 8C5B  4장 x {y, x, 패턴, 색}
        ld   de,g_sprite_attrs_player   ; 8C5E  6번 스프라이트의 속성 자리
        ldir                            ; 8C61  y와 x는 아직 상대값
        pop  hl                         ; 8C63  색을 채울 때 다시 쓴다
        ret                             ; 8C64

; 점프 그림자를 31번 스프라이트로 놓는다. 파괴: A, F.
L_8C65:
        ld   a,(g_player_shadow_x)      ; 8C65
        add  a,0f8h                     ; 8C68  x - 8: 16픽셀 그림의 가운데 맞춤
        ld   (g_sprite_attrs_31_x),a    ; 8C6A
        ld   a,(g_player_shadow_y)      ; 8C6D
        add  a,0f1h                     ; 8C70  지면의 y - 0Fh
        ld   (g_sprite_attrs_31),a      ; 8C72
        ld   a,010h                     ; 8C75  그림자 패턴 번호
        ld   (g_sprite_attrs_31_pat),a  ; 8C77
        ret                             ; 8C7A

; 점프가 아닐 때 31번 스프라이트를 화면 밖(y = E0h)으로 치운다. 파괴: A.
L_8C7B:
        ld   a,0e0h                     ; 8C7B  화면 아래쪽 밖
        ld   (g_sprite_attrs_31_x),a    ; 8C7D
        ld   (g_sprite_attrs_31),a      ; 8C80
        ret                             ; 8C83

; ---- player_fill_sprite_colors   8C84h  (파일 04C84h)
; 스프라이트 4장의 색 줄(각 16바이트)을 E460h부터 채운다. 한 장은 16줄 모두 같은 색이다.
; 입력: HL = 4바이트 간격 기록. +3, +7, +11, +15의 색을 읽는다. 파괴: AF, BC, DE, HL, 보조 B와 HL.
player_fill_sprite_colors:
        inc  hl                         ; 8C84  기록의 색 바이트(+3)로
        inc  hl                         ; 8C85
        inc  hl                         ; 8C86
        ld   de,00004h                  ; 8C87  다음 장의 색까지 4바이트
        ld   b,004h                     ; 8C8A  스프라이트 4장
        exx                             ; 8C8C
        ld   hl,0e460h                  ; 8C8D  6번 스프라이트의 색 버퍼 (E400h + 6 x 16)
        exx                             ; 8C90
L_8C91:
        ld   a,(hl)                     ; 8C91  이 장의 색 (bit6 = CC, 아래 번호의 장과 색을 겹침)
        exx                             ; 8C92
        ld   b,010h                     ; 8C93  16줄
L_8C95:
        ld   (hl),a                     ; 8C95  이 장의 한 줄
        inc  hl                         ; 8C96
        djnz L_8C95                     ; 8C97
        exx                             ; 8C99  기록 쪽 레지스터로
        add  hl,de                      ; 8C9A  다음 장
        djnz L_8C91                     ; 8C9B  네 장 반복
        ret                             ; 8C9D

; ---- player_fill_shadow_color   8C9Eh  (파일 04C9Eh)
; 31번 스프라이트(그림자)의 색 줄 16바이트를 0Fh로 채운다. 파괴: AF, B, HL.
player_fill_shadow_color:
        ld   hl,0e5f0h                  ; 8C9E  31번 스프라이트의 색 버퍼 (E400h + 31 x 16)
        ld   a,00fh                     ; 8CA1  색 15
        ld   b,010h                     ; 8CA3  16줄
L_8CA5:
        ld   (hl),a                     ; 8CA5
        inc  hl                         ; 8CA6
        djnz L_8CA5                     ; 8CA7
        ret                             ; 8CA9

; ---- player_offset_sprites_by_pos   8CAAh  (파일 04CAAh)
; 속성 버퍼의 플레이어 4장에 그릴 y와 x를 더해 상대 좌표를 화면 좌표로 바꾼다.
; 파괴: AF, B, DE, HL. 호출: player_build_sprites.
player_offset_sprites_by_pos:
        ld   hl,g_sprite_attrs_player   ; 8CAA
        ld   a,(g_player_draw_y)        ; 8CAD
        ld   e,a                        ; 8CB0  E = 그릴 y
        ld   a,(g_player_draw_x)        ; 8CB1
        ld   d,a                        ; 8CB4  D = 그릴 x
        ld   b,004h                     ; 8CB5  4장
L_8CB7:
        ld   a,e                        ; 8CB7
        add  a,(hl)                     ; 8CB8  상대 y + 그릴 y
        ld   (hl),a                     ; 8CB9
        inc  l                          ; 8CBA
        ld   a,d                        ; 8CBB  다음은 x
        add  a,(hl)                     ; 8CBC  상대 x + 그릴 x
        ld   (hl),a                     ; 8CBD
        inc  l                          ; 8CBE  패턴과 색 바이트는 건너뜀
        inc  l                          ; 8CBF
        inc  l                          ; 8CC0
        djnz L_8CB7                     ; 8CC1  네 장 반복
        ret                             ; 8CC3

; ---- tbl_player_frame_ptr   8CC4h-8CEBh  (파일 04CC4h, 40바이트)
; 플레이어 프레임별 스프라이트 기록 포인터 20개. 색인 = g_player_anim_frame / 4.
; 0~8 걷기, 점프, 끌려감, 9~12 땅에서 사망, 13~15 수영, 16~19 물에서 사망.
; player_copy_frame_attr가 읽는다. 그림 자체는 뱅크 6의 tbl_player_pattern_ptr가 프레임마다 따로 정한다.
tbl_player_frame_ptr:
        dw player_frame_recs            ; 8CC4  [0]
        dw player_frame_recs            ; 8CC6  [1]
        dw player_frame_recs            ; 8CC8  [2]
        dw player_frame_recs            ; 8CCA  [3]
        dw player_frame_recs            ; 8CCC  [4]
        dw player_frame_recs            ; 8CCE  [5]
        dw player_frame_recs            ; 8CD0  [6]
        dw player_frame_recs            ; 8CD2  [7]
        dw player_frame_recs            ; 8CD4  [8]
        dw player_frame_recs_death      ; 8CD6  [9]
        dw player_frame_recs_death      ; 8CD8  [10]
        dw player_frame_recs_death      ; 8CDA  [11]
        dw player_frame_recs_death      ; 8CDC  [12]
        dw player_frame_recs_swim       ; 8CDE  [13]
        dw player_frame_recs_swim       ; 8CE0  [14]
        dw player_frame_recs_swim       ; 8CE2  [15]
        dw player_frame_recs_death_water_first  ; 8CE4  [16]
        dw player_frame_recs_death      ; 8CE6  [17]
        dw player_frame_recs_death      ; 8CE8  [18]
        dw player_frame_recs_death      ; 8CEA  [19]

; ---- player_frame_recs   8CECh-8D2Bh  (파일 04CECh, 64바이트)
; 플레이어 스프라이트 기록. 하나가 16바이트로, 4장 x {상대 y, 상대 x, 패턴 번호, 색}이다.
; 위쪽 두 장(패턴 00h, 04h)과 아래쪽 두 장(08h, 0Ch)을 각각 겹쳐 그린다. 색의 bit6은 CC(색 겹침)이다.
; 차례로 보통, 수영, 사망, 물에서 사망의 첫 프레임용. 마지막 기록의 16번째 바이트는 8D2Bh의 00h이다.
; 8D2Bh는 무적 점멸용 색 기록의 시작이기도 하다.
player_frame_recs:
        db 0E3h,0F8h,00h,0Dh,0E3h,0F8h,04h,4Eh,0F3h,0F8h,08h,0Dh,0F3h,0F8h,0Ch,4Eh  ; 8CEC  걷기, 점프, 끌려감: 위쪽 y -29, 아래쪽 y -13
player_frame_recs_swim:
        db 0ECh,0F8h,00h,0Dh,0ECh,0F8h,04h,4Eh,0FCh,0F8h,08h,0Ch,0FCh,0F8h,0Ch,4Fh  ; 8CFC  수영: 위쪽 y -20, 아래쪽 y -4
player_frame_recs_death:
        db 0ECh,0F8h,00h,0Ah,0ECh,0F8h,04h,4Ch,0FCh,0F8h,08h,0Ah,0FCh,0F8h,0Ch,4Ch  ; 8D0C  사망
player_frame_recs_death_water_first:
        db 0ECh,0F8h,00h,0Ah,0ECh,0F8h,04h,4Ch,0FCh,0F8h,08h,00h,0FCh,0F8h,0Ch      ; 8D1C  물에서 사망의 첫 프레임: 아래쪽 두 장은 색 0
player_flash_colours_alt:
        db 00h                          ; 8D2B  위 기록의 마지막 색이자 무적 점멸 기록의 첫 바이트

; ---- player_flash_colours   8D2Ch-8D3Bh  (파일 04D2Ch, 16바이트)
; 점멸할 때의 색 기록. player_fill_sprite_colors가 시작 주소 +3부터 4바이트마다 색만 읽는다.
; 8D2Bh에서 시작하면 네 장 모두 색 0(무적), 8D2Ch에서 시작하면 네 장 모두 색 0Ah(몸통 공격)가 된다.
player_flash_colours:
        db 0ECh,0F8h,00h,0Ah,0ECh,0F8h,00h,0Ah,0FCh,0F8h,00h,0Ah,0FCh,0F8h,00h,0Ah  ; 8D2C  +2, +6, +10, +14가 00h이고 +3, +7, +11, +15가 0Ah

; ---- anim_swim   8D3Ch-8D40h  (파일 04D3Ch, 5바이트)
; 수영 애니메이션: {감기 값, 프레임 4개}. player_st4_swim이 프레임마다 5틱으로 쓴다.
anim_swim:
        db 05h,38h,3Ch,34h,3Ch          ; 8D3C  감기 값 5 = 색인 1~4를 돈다

; ---- anim_walk   8D41h-8D45h  (파일 04D41h, 5바이트)
; 걷기 애니메이션: {감기 값, 프레임 4개}. player_st0_walk가 프레임마다 5틱으로 쓴다.
anim_walk:
        db 05h,00h,04h,08h,04h          ; 8D41  감기 값 5 = 색인 1~4를 돈다

; ---- anim_jump   8D46h-8D49h  (파일 04D46h, 4바이트)
; 점프 애니메이션: {감기 값, 프레임 3개}. player_anim_jump가 쓴다.
anim_jump:
        db 04h,0Ch,0Ch,04h              ; 8D46  감기 값 4 = 색인 1~3

; ---- anim_jump_time   8D4Ah-8D4Ch  (파일 04D4Ah, 3바이트)
; 점프 프레임의 지속 틱. 색인이 1부터라 첫 바이트 02h는 읽히지 않는다.
; 색인 1이 FFh(255틱)이므로 첫 프레임 0Ch가 점프 내내 유지된다.
anim_jump_time:
        db 02h,0FFh,0FFh                ; 8D4A  0번은 읽히지 않음. 색인 1, 2 = FFh

; ---- anim_death_time   8D4Dh-8D56h  (파일 04D4Dh, 10바이트)
; 사망 프레임의 지속 틱(땅과 물 공용). 색인은 1부터이다.
; 색인 8이 FFh라서 거기서 사실상 멈춘다. 사망 연출 타이머(5Ah)가 먼저 끝난다.
anim_death_time:
        db 06h,06h,06h,06h,06h,06h,06h,06h,0FFh,0FFh        ; 8D4D  색인 1~7은 6틱, 8~9는 FFh

; ---- anim_death_ground   8D57h-8D60h  (파일 04D57h, 10바이트)
; 땅에서 사망하는 프레임 목록. 감기 값이 따로 없이 첫 바이트 24h가 감기 값으로 읽힌다.
; 그래서 프레임 24h는 표시되지 않고 28h부터 나온다. 지속 FFh에서 멈추므로 목록 밖까지 가지 않는다.
anim_death_ground:
        db 24h,28h,2Ch,28h,2Ch,28h,2Ch,28h,30h,30h          ; 8D57  첫 바이트는 감기 값으로 쓰임. 실제 표시는 28h부터

; ---- anim_death_water   8D61h-8D6Ah  (파일 04D61h, 10바이트)
; 물에서 사망하는 프레임 목록. 구조는 위와 같고 첫 바이트 40h가 감기 값으로 읽힌다.
; 그래서 프레임 40h와 그 기록 player_frame_recs_death_water_first는 이 경로로는 표시되지 않는다.
anim_death_water:
        db 40h,44h,48h,44h,48h,44h,48h,44h,4Ch,4Ch          ; 8D61  첫 바이트는 감기 값으로 쓰임. 실제 표시는 44h부터

; ---- anim_drawn_in   8D6Bh-8D6Eh  (파일 04D6Bh, 4바이트)
; 지형에 끌려가는 프레임 목록. 첫 바이트 14h는 감기 값으로 읽히고 18h, 1Ch, 20h가 나온다.
anim_drawn_in:
        db 14h,18h,1Ch,20h              ; 8D6B  첫 바이트는 감기 값으로 쓰임

; ---- anim_drawn_in_time   8D6Fh-8D73h  (파일 04D6Fh, 5바이트)
; 끌려가는 프레임의 지속 틱. 색인은 1부터라 첫 바이트 02h는 읽히지 않는다. FFh에서 사실상 멈춘다.
anim_drawn_in_time:
        db 02h,05h,06h,0FFh,0FFh        ; 8D6F  색인 1 = 5틱, 2 = 6틱, 3과 4 = FFh

; ---- tbl_walk_speed_ptr   8D74h-8D7Fh  (파일 04D74h, 12바이트)
; 이동 속도 단계(g_item_speed_lv)별 속도 표 포인터 6개. 단계 3~5는 같은 표를 가리킨다.
; 걷기와 수영(얕은 물)이 읽는다. 몸통 공격 타이머가 도는 동안에는 단계 대신 3을 쓴다.
tbl_walk_speed_ptr:
        dw tbl_speed_lv0                ; 8D74  단계 0
        dw tbl_speed_lv1                ; 8D76  단계 1
        dw tbl_speed_lv2                ; 8D78  단계 2
        dw tbl_speed_lv3                ; 8D7A  단계 3, 몸통 공격 중
        dw tbl_speed_lv3                ; 8D7C  단계 4
        dw tbl_speed_lv3                ; 8D7E  단계 5

; ---- tbl_speed_lv0   8D80h-8DA3h  (파일 04D80h, 36바이트)
; 속도 단계 0: 방향 0~8마다 {vx, vy} (8.8, 부호 있음). 축마다 01A0h(1.625픽셀/틱).
; 깊은 물(속성 하위 4비트 8)에서는 단계와 관계없이 이 표를 쓴다.
; 대각선도 축마다 같은 속도라 실제로는 약 1.4배 빠르다.
tbl_speed_lv0:
        db 00h,00h,00h,00h              ; 8D80  정지: vx +0.00, vy +0.00
        db 0A0h,01h,00h,00h             ; 8D84  오른쪽: vx +1.62, vy +0.00
        db 0A0h,01h,60h,0FEh            ; 8D88  오른쪽 위: vx +1.62, vy -1.62
        db 00h,00h,60h,0FEh             ; 8D8C  위: vx +0.00, vy -1.62
        db 60h,0FEh,60h,0FEh            ; 8D90  왼쪽 위: vx -1.62, vy -1.62
        db 60h,0FEh,00h,00h             ; 8D94  왼쪽: vx -1.62, vy +0.00
        db 60h,0FEh,0A0h,01h            ; 8D98  왼쪽 아래: vx -1.62, vy +1.62
        db 00h,00h,0A0h,01h             ; 8D9C  아래: vx +0.00, vy +1.62
        db 0A0h,01h,0A0h,01h            ; 8DA0  오른쪽 아래: vx +1.62, vy +1.62

; ---- tbl_speed_lv1   8DA4h-8DC7h  (파일 04DA4h, 36바이트)
; 속도 단계 1: 방향 0~8마다 {vx, vy}. 축마다 02C3h(약 2.76픽셀/틱).
tbl_speed_lv1:
        db 00h,00h,00h,00h              ; 8DA4  정지: vx +0.00, vy +0.00
        db 0C3h,02h,00h,00h             ; 8DA8  오른쪽: vx +2.76, vy +0.00
        db 0C3h,02h,3Dh,0FDh            ; 8DAC  오른쪽 위: vx +2.76, vy -2.76
        db 00h,00h,3Dh,0FDh             ; 8DB0  위: vx +0.00, vy -2.76
        db 3Dh,0FDh,3Dh,0FDh            ; 8DB4  왼쪽 위: vx -2.76, vy -2.76
        db 3Dh,0FDh,00h,00h             ; 8DB8  왼쪽: vx -2.76, vy +0.00
        db 3Dh,0FDh,0C3h,02h            ; 8DBC  왼쪽 아래: vx -2.76, vy +2.76
        db 00h,00h,0C3h,02h             ; 8DC0  아래: vx +0.00, vy +2.76
        db 0C3h,02h,0C3h,02h            ; 8DC4  오른쪽 아래: vx +2.76, vy +2.76

; ---- tbl_speed_lv2   8DC8h-8DEBh  (파일 04DC8h, 36바이트)
; 속도 단계 2: 방향 0~8마다 {vx, vy}. 축마다 0340h(3.25픽셀/틱).
tbl_speed_lv2:
        db 00h,00h,00h,00h              ; 8DC8  정지: vx +0.00, vy +0.00
        db 40h,03h,00h,00h              ; 8DCC  오른쪽: vx +3.25, vy +0.00
        db 40h,03h,0C0h,0FCh            ; 8DD0  오른쪽 위: vx +3.25, vy -3.25
        db 00h,00h,0C0h,0FCh            ; 8DD4  위: vx +0.00, vy -3.25
        db 0C0h,0FCh,0C0h,0FCh          ; 8DD8  왼쪽 위: vx -3.25, vy -3.25
        db 0C0h,0FCh,00h,00h            ; 8DDC  왼쪽: vx -3.25, vy +0.00
        db 0C0h,0FCh,40h,03h            ; 8DE0  왼쪽 아래: vx -3.25, vy +3.25
        db 00h,00h,40h,03h              ; 8DE4  아래: vx +0.00, vy +3.25
        db 40h,03h,40h,03h              ; 8DE8  오른쪽 아래: vx +3.25, vy +3.25

; ---- tbl_speed_lv3   8DECh-8E0Fh  (파일 04DECh, 36바이트)
; 속도 단계 3 이상과 몸통 공격 중: 방향 0~8마다 {vx, vy}. 축마다 0393h(약 3.57픽셀/틱).
tbl_speed_lv3:
        db 00h,00h,00h,00h              ; 8DEC  정지: vx +0.00, vy +0.00
        db 93h,03h,00h,00h              ; 8DF0  오른쪽: vx +3.57, vy +0.00
        db 93h,03h,6Dh,0FCh             ; 8DF4  오른쪽 위: vx +3.57, vy -3.57
        db 00h,00h,6Dh,0FCh             ; 8DF8  위: vx +0.00, vy -3.57
        db 6Dh,0FCh,6Dh,0FCh            ; 8DFC  왼쪽 위: vx -3.57, vy -3.57
        db 6Dh,0FCh,00h,00h             ; 8E00  왼쪽: vx -3.57, vy +0.00
        db 6Dh,0FCh,93h,03h             ; 8E04  왼쪽 아래: vx -3.57, vy +3.57
        db 00h,00h,93h,03h              ; 8E08  아래: vx +0.00, vy +3.57
        db 93h,03h,93h,03h              ; 8E0C  오른쪽 아래: vx +3.57, vy +3.57

; ---- tbl_jump_velocity   8E10h-8E11h  (파일 04E10h, 2바이트)
; 점프의 첫 높이 속도(8.8). player_load_jump_velocity가 읽고 바로 뒤의 방향별 표로 이어 간다.
tbl_jump_velocity:
        dw 0540h                        ; 8E10  5.25픽셀/틱. 매 틱 0.375씩 줄어든다

; ---- tbl_player_jump_dir_speed   8E12h-8E35h  (파일 04E12h, 36바이트)
; 점프 중 수평 속도: 방향 0~8마다 {vx, vy} (8.8). 이륙할 때 한 번 정해진다.
; 한 축은 0249h(약 2.29). 대각선은 x만 절반인 0124h이다. 이동 속도 단계는 영향을 주지 않는다.
tbl_player_jump_dir_speed:
        db 00h,00h,00h,00h              ; 8E12  정지: vx +0.00, vy +0.00
        db 49h,02h,00h,00h              ; 8E16  오른쪽: vx +2.29, vy +0.00
        db 24h,01h,0B7h,0FDh            ; 8E1A  오른쪽 위: vx +1.14, vy -2.29
        db 00h,00h,0B7h,0FDh            ; 8E1E  위: vx +0.00, vy -2.29
        db 0DCh,0FEh,0B7h,0FDh          ; 8E22  왼쪽 위: vx -1.14, vy -2.29
        db 0B7h,0FDh,00h,00h            ; 8E26  왼쪽: vx -2.29, vy +0.00
        db 0DCh,0FEh,49h,02h            ; 8E2A  왼쪽 아래: vx -1.14, vy +2.29
        db 00h,00h,49h,02h              ; 8E2E  아래: vx +0.00, vy +2.29
        db 24h,01h,49h,02h              ; 8E32  오른쪽 아래: vx +1.14, vy +2.29

; ---- player_init_at_current_pos   8E36h  (파일 04E36h)
; 플레이어를 현재 좌표에서 초기화한다: 높이를 지우고, 벽에서 밀어내고, 직전 좌표를 맞춘다.
; 이어서 아래 player_set_state_from_terrain으로 상태를 정한다. 파괴: AF, C, DE, HL.
; 호출: 뱅크 0 play_area_setup(g_player_init_state_too가 0이 아닐 때).
; 호출자는 바로 뒤에 player_init_from_restart_point도 늘 부르므로 x, y는 재시작 기록으로 다시 바뀐다.
player_init_at_current_pos:
        xor  a                          ; 8E36
        ld   (g_restart_height),a       ; 8E37
        ld   (g_player_height16),a      ; 8E3A  높이의 소수부(하위 바이트)만 지운다
        call player_nudge_out_of_solid  ; 8E3D  벽 속이면 y를 옮겨 본다
        call player_save_prev_pos       ; 8E40  직전 좌표 = 현재 좌표

; ---- player_set_state_from_terrain   8E43h  (파일 04E43h)
; 발밑 지형으로 상태를 정한다: 속성 2xh(물)면 4(수영), 아니면 0(걷기).
; 파괴: AF, C, DE, HL. 상태 안의 단계(g_player_step)는 건드리지 않는다.
player_set_state_from_terrain:
        ld   a,(g_player_y)             ; 8E43
        ld   e,a                        ; 8E46  검사할 y
        ld   a,(g_player_x)             ; 8E47
        ld   d,a                        ; 8E4A  검사할 x
        call terrain_attr_at            ; 8E4B  A = 지형 속성
        ld   (g_player_terrain),a       ; 8E4E
        and  0f0h                       ; 8E51  상위 4비트 = 지형의 큰 분류
        cp   020h                       ; 8E53  2xh = 물
        ld   a,004h                     ; 8E55  땅: 서 있는 프레임 04h
        ld   c,000h                     ; 8E57  땅: 상태 0
        jr   nz,L_8E5F                  ; 8E59  물이 아니면 땅 값 그대로
        ld   a,03ch                     ; 8E5B  물: 수영 프레임 3Ch
        ld   c,004h                     ; 8E5D  물: 상태 4
L_8E5F:
        ld   (g_player_anim_frame),a    ; 8E5F
        ld   a,c                        ; 8E62
        ld   (g_player_state),a         ; 8E63  단계 번호는 그대로 둔다
        ret                             ; 8E66

; ---- player_init_from_restart_point   8E67h  (파일 04E67h)
; 재시작 기록의 x, y로 플레이어를 놓고 체력, 점멸, 애니메이션, 탄 6칸을 초기화한다.
; 파괴: AF, B, DE, HL. 호출: 뱅크 0 play_area_setup. 상태 번호는 여기서 바꾸지 않는다.
player_init_from_restart_point:
        ld   a,001h                     ; 8E67
        ld   (g_player_anim_timer),a    ; 8E69  다음 틱에 바로 프레임을 고르게 한다
        ld   a,(g_restart_y)            ; 8E6C  재시작 y
        ld   (g_player_y),a             ; 8E6F
        ld   e,a                        ; 8E72  E와 아래의 L은 쓰이지 않는다 (다음 루틴이 다시 읽음)
        ld   a,(g_restart_x)            ; 8E73  재시작 x
        ld   (g_player_x),a             ; 8E76
        ld   l,a                        ; 8E79
        call player_nudge_out_of_solid  ; 8E7A  벽 속이면 y를 옮겨 본다
        call player_save_prev_pos       ; 8E7D  직전 좌표 = 현재 좌표
        ld   a,000h                     ; 8E80  남은 피격 허용 횟수
        ld   (g_player_hp),a            ; 8E82  0 = 한 번 맞으면 음수가 되어 사망
        xor  a                          ; 8E85
        ld   (g_player_blink_inv),a     ; 8E86  무적 점멸 끔
        ld   (g_player_blink_ram),a     ; 8E89  몸통 공격 점멸 끔
        ld   (g_player_anim_index),a    ; 8E8C  애니메이션을 처음부터
        ld   (g_weapon_flag_c841),a     ; 8E8F  쓰기만 하는 값
        ld   a,006h                     ; 8E92
        ld   (g_bullet_slots_free),a    ; 8E94  탄 6칸 모두 비어 있음
        ld   hl,g_player_shots          ; 8E97
        ld   de,00020h                  ; 8E9A  탄 한 칸 = 20h바이트
        ld   b,006h                     ; 8E9D  탄 6칸
        jp   fill_zero_stride           ; 8E9F  각 칸의 첫 바이트(타입)만 0으로

; ---- player_reinit_on_continue   8EA2h  (파일 04EA2h)
; 상태를 다시 정하고 현재 좌표를 안전 위치로 적은 뒤 무기 그림을 올린다. 호출하는 코드를 찾지 못함.
; 끝나면 아래 equip_reset_on_continue로 이어진다.
player_reinit_on_continue:
        call player_set_state_from_terrain; 8EA2  물이면 수영, 아니면 걷기
        ld   a,(g_player_x)             ; 8EA5
        ld   (g_safe_x),a               ; 8EA8  안전 위치 x
        ld   a,(g_player_y)             ; 8EAB
        ld   (g_safe_y),a               ; 8EAE  안전 위치 y (스크롤 미세값은 더하지 않음)
        call load_weapon_sprite_pattern ; 8EB1  현재 무기의 탄 그림을 VRAM으로

; ---- equip_reset_on_continue   8EB4h  (파일 04EB4h)
; 컨티뉴할 때 장비를 정리한다. 장비 보존 횟수(아이템 09h)가 있으면 1회 쓰고 전부 지킨다.
; 없으면 L_8F2B로 가서 무기, 구입용 자원, 아이템 효과를 지운다.
; 파괴: AF, HL (지울 때는 BC, DE도). 호출: 뱅크 0 4487h(컨티뉴를 골랐을 때).
equip_reset_on_continue:
        ld   hl,g_keep_equip_stock      ; 8EB4  장비 보존 횟수
        ld   a,(hl)                     ; 8EB7
        or   a                          ; 8EB8
        jp   z,L_8F2B                   ; 8EB9  0이면 장비를 지운다
        dec  (hl)                       ; 8EBC  1회 쓰고 모두 유지
        ret                             ; 8EBD

; ---- player_nudge_out_of_solid   8EBEh  (파일 04EBEh)
; 시작 자리가 벽이면 y를 8, 16픽셀 아래나 8픽셀 위로 옮긴다. x는 바꾸지 않는다.
; 파괴: AF, DE, HL. 호출: 플레이어 초기화 두 곳.
; 버그로 보임: 두 번째와 세 번째 검사는 terrain_solid_at이 돌려준 타일 번호를 속성처럼 비교한다.
; 그래서 타일 번호가 28h, 20h, 00h일 때만 통과로 보고, 대부분은 8픽셀 위로 간다.
player_nudge_out_of_solid:
        xor  a                          ; 8EBE
        ld   (g_player_in_wall),a       ; 8EBF  벽 충돌 처리를 켠 상태로 시작
        ld   a,(g_player_x)             ; 8EC2
        ld   d,a                        ; 8EC5  검사할 x
        ld   a,(g_player_y)             ; 8EC6
        ld   e,a                        ; 8EC9  검사할 y
        call terrain_attr_at            ; 8ECA  A = 지형 속성
        call attr_is_passable           ; 8ECD  설 수 있는 지형인가 (Z)
        ret  z                          ; 8ED0  그대로 둔다
        ld   a,(g_player_x)             ; 8ED1  이번에는 아래쪽 자리를 본다
        ld   d,a                        ; 8ED4
        ld   a,(g_player_y)             ; 8ED5
        add  a,008h                     ; 8ED8  8픽셀 아래
        ld   e,a                        ; 8EDA
        call terrain_solid_at           ; 8EDB  A = 타일 번호 (속성은 D, 막힘은 carry)
        call attr_is_passable           ; 8EDE  속성이 아니라 타일 번호로 비교하게 된다
        jr   z,L_8F19                   ; 8EE1  통과면 y += 8
        ld   a,(g_player_x)             ; 8EE3  더 아래쪽 자리를 본다
        ld   d,a                        ; 8EE6
        ld   a,(g_player_y)             ; 8EE7
        add  a,010h                     ; 8EEA  16픽셀 아래
        ld   e,a                        ; 8EEC
        call terrain_solid_at           ; 8EED  여기서도 A = 타일 번호
        call attr_is_passable           ; 8EF0
        jr   z,L_8F10                   ; 8EF3  통과면 y += 10h
        ld   a,(g_player_y)             ; 8EF5
        sub  008h                       ; 8EF8  둘 다 아니면 8픽셀 위
        ld   (g_player_y),a             ; 8EFA
        ld   e,a                        ; 8EFD  옮긴 자리의 y
        ld   a,(g_player_x)             ; 8EFE
        ld   d,a                        ; 8F01
        call terrain_attr_at            ; 8F02  옮긴 자리의 지형 속성
        ld   (g_player_terrain),a       ; 8F05  발밑 지형 갱신
        rra                             ; 8F08  bit0(막힘)을 carry로
        ret  nc                         ; 8F09  막히지 않았으면 끝
        ld   a,001h                     ; 8F0A
        ld   (g_player_in_wall),a       ; 8F0C  벽 속에서 시작: 빠져나올 때까지 충돌 처리를 쉼
        ret                             ; 8F0F
L_8F10:
        ld   a,(g_player_y)             ; 8F10
        add  a,010h                     ; 8F13  16픽셀 아래로 확정
        ld   (g_player_y),a             ; 8F15
        ret                             ; 8F18
L_8F19:
        ld   a,(g_player_y)             ; 8F19
        add  a,008h                     ; 8F1C  8픽셀 아래로 확정
        ld   (g_player_y),a             ; 8F1E
        ret                             ; 8F21

; ---- attr_is_passable   8F22h  (파일 04F22h)
; 지형 속성이 설 수 있는 것인지 검사한다: 28h(깊은 물), 20h(얕은 물), 00h(땅)면 Z.
; 입력: A. 출력: Z. 파괴: F.
attr_is_passable:
        cp   028h                       ; 8F22  깊은 물
        ret  z                          ; 8F24
        cp   020h                       ; 8F25  얕은 물
        ret  z                          ; 8F27
        cp   000h                       ; 8F28  보통 땅
        ret                             ; 8F2A

; 장비 보존이 없을 때의 정리. 무기, 구입용 자원, 탄 수와 수명, 아이템 칸을 지운다.
; 탄 수명을 0으로 두므로, 수명을 다시 정하기 전의 탄은 0에서 1씩 빼며 세어 256틱 동안 난다.
L_8F2B:
        xor  a                          ; 8F2B
        ld   (g_weapon_flag_c847),a     ; 8F2C  쓰기만 하는 값
        ld   (g_weapon),a               ; 8F2F  기본 무기
        ld   (g_powerup_currency),a     ; 8F32  구입용 자원 0
        ld   (g_shot_lifetime),a        ; 8F35  0은 실제로 256틱 (새 게임은 10h)
        inc  a                          ; 8F38
        ld   (g_shot_max),a             ; 8F39  탄 수 제한 1
        ld   hl,g_item_speed_lv         ; 8F3C  아이템 01h의 칸부터
        ld   bc,00037h                  ; 8F3F  38h바이트 = C850h~C887h (아이템 01h~0Eh)
        call mem_clear_bc_plus_1        ; 8F42  HL부터 BC+1바이트를 0으로
        ret                             ; 8F45

; ---- weapon_update   8F46h  (파일 04F46h)
; 플레이어 무기의 한 틱: 발사 입력, 탄 이동, 탄 정리와 그리기.
; 호출: 뱅크 0 play_update. 플레이어 사망 중에는 play_update가 뒤의 두 루틴만 직접 부른다.
weapon_update:
        call weapon_fire_input          ; 8F46  발사 입력과 새 탄 만들기
        call player_shots_update_motion ; 8F49  날고 있는 탄 이동
        jp   player_shots_release_and_draw; 8F4C  끝난 탄 반납과 스프라이트 만들기

; ---- weapon_fire_input   8F4Fh  (파일 04F4Fh)
; 버튼 A(입력 bit4)로 탄을 쏜다. 보통은 누른 순간만, 자동 연사 치트와 무기 6은 누르는 동안 쏜다.
; 제한은 두 가지: 날고 있는 탄이 g_shot_max를 넘지 않을 것, 무기에 필요한 빈 칸이 있을 것.
; 같을 때도 쏘므로 한 발짜리 무기는 g_shot_max보다 하나 많이 떠 있을 수 있다.
; 파괴: AF, BC, DE, HL과 보조 레지스터.
weapon_fire_input:
        ld   a,(g_weapon)               ; 8F4F  장비한 무기
        cp   006h                       ; 8F52  무기 6(広)은 따로 처리
        jr   z,L_8FAC                   ; 8F54
        ld   a,(g_cheat_autofire)       ; 8F56  자동 연사 치트 (키워드 AUTOSHOT)
        or   a                          ; 8F59
        jr   z,L_8F73                   ; 8F5A  꺼져 있으면 보통 발사
        ld   a,004h                     ; 8F5C  사격 단계 4 = tbl_shot_power(항목 0~2)의 범위 밖
        ld   (g_shot_power),a           ; 8F5E
        call shot_power_apply           ; 8F61  뒤쪽 코드 바이트를 읽어 최대 B7h발, 수명 C8h가 된다
        ld   a,(g_play_frame_counter)   ; 8F64
        and  007h                       ; 8F67  8틱에 한 번
        jr   nz,L_8F73                  ; 8F69  나머지 틱에는 새로 누른 것만 본다
        ld   a,(g_input_held)           ; 8F6B
        and  010h                       ; 8F6E  bit4 = 버튼 A (누르고 있음)
        ret  z                          ; 8F70
        jr   L_8F79                     ; 8F71  연사: 누른 순간인지 보지 않고 발사
L_8F73:
        ld   a,(g_input_pressed)        ; 8F73
        and  010h                       ; 8F76  bit4 = 버튼 A (새로 눌림)
        ret  z                          ; 8F78  누르지 않았으면 끝

; 발사 조건을 검사하고 탄을 만든다. 무기 6의 반복 발사도 이곳으로 들어온다.
L_8F79:
        ld   a,(g_weapon)               ; 8F79
        cp   006h                       ; 8F7C
        jr   z,L_8F8D                   ; 8F7E  무기 6은 탄 수 제한을 보지 않는다
        ld   a,(g_bullet_slots_free)    ; 8F80  남은 탄 칸 수
        neg                             ; 8F83  6 - 빈 칸 수
        add  a,006h                     ; 8F85  탄 칸은 모두 6개
        ld   c,a                        ; 8F87  C = 날고 있는 탄 수
        ld   a,(g_shot_max)             ; 8F88
        cp   c                          ; 8F8B  제한 < 날고 있는 수면 carry
        ret  c                          ; 8F8C  제한과 같을 때는 아직 쏠 수 있다
L_8F8D:
        call weapon_get_record          ; 8F8D  DE = 무기 기록
        ex   de,hl                      ; 8F90  HL = 무기 기록 {탄 수, 틀 번호들}
        ld   a,(g_bullet_slots_free)    ; 8F91  남은 탄 칸 수
        sub  (hl)                       ; 8F94  빈 칸이 모자라면 쏘지 않음
        ret  c                          ; 8F95
        ld   (g_bullet_slots_free),a    ; 8F96  쓸 칸을 미리 뺀 값
        call weapon_spawn_bullets       ; 8F99  기록에 적힌 탄을 모두 만든다
        ld   a,(g_weapon)               ; 8F9C
        ld   hl,tbl_weapon_sound        ; 8F9F  무기 번호로 효과음을 고른다
        ld   e,a                        ; 8FA2
        ld   d,000h                     ; 8FA3
        add  hl,de                      ; 8FA5
        ld   a,(hl)                     ; 8FA6
        call sound_request_filtered     ; 8FA7  발사음
        xor  a                          ; 8FAA
        ret                             ; 8FAB

; 무기 6(広): 버튼 A를 누르는 동안 3틱마다 한 발씩, 방향을 바꿔 가며 쏜다.
L_8FAC:
        ld   a,(g_input_held)           ; 8FAC
        and  010h                       ; 8FAF  누르고 있는가
        ret  z                          ; 8FB1
        ld   a,(g_input_pressed)        ; 8FB2
        and  010h                       ; 8FB5  이번에 새로 눌렀는가
        call nz,weapon6_reset_repeat_counter; 8FB7  새로 눌렀으면 방향 순서를 처음부터
        ld   a,(g_weapon6_interval)     ; 8FBA  다음 발사까지 남은 틱
        or   a                          ; 8FBD
        jr   z,L_8FCB                   ; 8FBE  간격이 다 지났으면 발사
        dec  a                          ; 8FC0
        ld   (g_weapon6_interval),a     ; 8FC1  아직이면 1 줄이고 끝
        ret                             ; 8FC4

; ---- weapon6_reset_repeat_counter   8FC5h  (파일 04FC5h)
; 무기 6의 발사 순번을 0으로 되돌린다. 발사 직전에 1을 더하므로 첫 발은 순번 1이다. 파괴: HL.
weapon6_reset_repeat_counter:
        ld   hl,g_weapon6_angle         ; 8FC5
        ld   (hl),000h                  ; 8FC8
        ret                             ; 8FCA

; 무기 6의 다음 발사를 준비하고 공통 발사 코드로 간다.
L_8FCB:
        ld   a,002h                     ; 8FCB  다음 발사까지 2틱 쉼 = 3틱에 한 발
        ld   (g_weapon6_interval),a     ; 8FCD
        ld   hl,g_weapon6_angle         ; 8FD0
        inc  (hl)                       ; 8FD3  순번 + 1. 하위 3비트가 발사 방향이 된다
        jr   L_8F79                     ; 8FD4  공통 발사 검사로

; ---- tbl_weapon_sound   8FD6h-8FDCh  (파일 04FD6h, 7바이트)
; 무기 번호(0~6)별 발사음 번호. weapon_fire_input이 읽는다.
tbl_weapon_sound:
        db 05h,06h,06h,07h,08h,09h,0Ah          ; 8FD6  무기 1과 2는 같은 소리

; ---- weapon_get_record   8FDDh  (파일 04FDDh)
; 현재 무기의 기록 주소를 구한다. 출력: DE = 기록. 파괴: AF, HL.
weapon_get_record:
        ld   a,(g_weapon)               ; 8FDD
        ld   de,tbl_weapon_ptr          ; 8FE0  무기 번호별 포인터 표
        jp   read_word_table_de         ; 8FE3  DE = 표[무기 번호]

; ---- find_free_player_shot   8FE6h  (파일 04FE6h)
; 비어 있는 플레이어 탄 칸을 찾는다.
; 출력: Z면 HL = 빈 칸, B = 6 - 칸 번호. 빈 칸이 없으면 NZ. 파괴: AF, DE.
; 호출자가 빈 칸 수를 먼저 확인하므로 결과를 검사하지 않는다.
find_free_player_shot:
        ld   hl,g_player_shots          ; 8FE6
        ld   de,00020h                  ; 8FE9  탄 한 칸 = 20h바이트
        ld   b,006h                     ; 8FEC  6칸
        xor  a                          ; 8FEE
L_8FEF:
        cp   (hl)                       ; 8FEF  타입 0 = 빈 칸
        ret  z                          ; 8FF0
        add  hl,de                      ; 8FF1  다음 칸
        djnz L_8FEF                     ; 8FF2
        ret                             ; 8FF4

; ---- weapon_spawn_bullets   8FF5h  (파일 04FF5h)
; 무기 기록에 적힌 탄 틀마다 빈 칸을 찾아 탄을 만든다.
; 입력: HL = 무기 기록 {탄 수, 틀 번호(1부터)...}. 파괴: 주·보조 레지스터.
weapon_spawn_bullets:
        ld   b,(hl)                     ; 8FF5  B = 만들 탄 수
L_8FF6:
        inc  hl                         ; 8FF6
        ld   a,(hl)                     ; 8FF7  틀 번호
        dec  a                          ; 8FF8  표는 0부터이므로 1을 뺀다
        exx                             ; 8FF9  기록 쪽 HL, B를 보조 레지스터에 보관
        ld   de,tbl_bullet_tmpl_ptr     ; 8FFA  탄 틀 포인터 표
        call read_word_table_de         ; 8FFD  DE = 탄 틀
        push de                         ; 9000
        call find_free_player_shot      ; 9001  HL = 빈 칸, B = 6 - 칸 번호
        ex   de,hl                      ; 9004  DE = 빈 칸
        pop  hl                         ; 9005  HL = 탄 틀
        call player_shot_init_from_template; 9006
        exx                             ; 9009  기록 쪽으로 돌아옴
        djnz L_8FF6                     ; 900A  기록의 탄 수만큼 반복
        ret                             ; 900C

; ---- player_shot_init_from_template   900Dh  (파일 0500Dh)
; 탄 틀을 탄 칸에 풀고, 플레이어 위치에 놓고, 수명과 스프라이트 자리를 정한다.
; 입력: DE = 탄 칸, HL = 틀(12바이트), B = 6 - 칸 번호. 파괴: AF, BC, DE, HL, AF'.
; 탄 칸: +0 타입(bit6 = 높은 곳에서 쏨), +1 카운터, +2 y, +4 x, +6 vy, +8 vx (8.8), +0Ah 관통 횟수,
; +0Bh 수명, +10h 속성 버퍼 위치, +11h 패턴, +12h와 +13h 번갈아 쓰는 두 색.
; 좌표는 정수부(+3, +5)만 쓰고 소수부는 앞 탄의 값이 남는다.
player_shot_init_from_template:
        ld   a,b                        ; 900D  6 - 칸 번호를 A'에 보관
        ex   af,af'                     ; 900E
        ldi                             ; 900F  +0 타입
        ld   a,(g_player_height)        ; 9011  점프 높이 정수부
        cp   007h                       ; 9014  점프 높이가 7 이상인가
        jr   c,L_901E                   ; 9016  낮으면 보통 탄
        dec  e                          ; 9018  E를 되돌려 방금 쓴 타입으로
        ex   de,hl                      ; 9019
        set  6,(hl)                     ; 901A  bit6: 벽에 막히지 않는 탄
        ex   de,hl                      ; 901C
        inc  e                          ; 901D
L_901E:
        ldi                             ; 901E  +1 카운터 = 0
        inc  e                          ; 9020  +2(y 소수부)는 건너뜀
        ld   a,(g_player_draw_y)        ; 9021  플레이어를 그린 y (점프 높이 반영)
        add  a,(hl)                     ; 9024  틀의 상대 y + 플레이어를 그린 y
        ld   (de),a                     ; 9025
        inc  hl                         ; 9026
        inc  e                          ; 9027  +4(x 소수부)는 건너뜀
        inc  e                          ; 9028
        ld   a,(g_player_draw_x)        ; 9029  플레이어를 그린 x
        add  a,(hl)                     ; 902C  틀의 상대 x + 플레이어를 그린 x
        ld   (de),a                     ; 902D
        inc  hl                         ; 902E
        inc  e                          ; 902F
        ld   bc,00005h                  ; 9030  y 속도, x 속도, 관통 횟수
        ldir                            ; 9033  +6~+0Ah를 한꺼번에
        ld   a,(g_weapon)               ; 9035
        cp   005h                       ; 9038  무기 5(六)인가
        ld   a,(g_shot_lifetime)        ; 903A  ld는 플래그를 바꾸지 않는다
        jr   nz,L_9048                  ; 903D  무기 5가 아니면 수명 그대로
        rrca                            ; 903F  무기 5: 수명/4
        rrca                            ; 9040
        and  03fh                       ; 9041  회전으로 올라온 비트를 지움
        ld   b,a                        ; 9043
        rrca                            ; 9044  수명/8
        and  07fh                       ; 9045  회전으로 올라온 비트를 지움
        add  a,b                        ; 9047  수명/4 + 수명/8 = 약 3/8
L_9048:
        ld   (de),a                     ; 9048  +0Bh 수명 (틱)
        inc  e                          ; 9049
        inc  e                          ; 904A  +0Ch~+0Fh는 쓰지 않음
        inc  e                          ; 904B
        inc  e                          ; 904C
        inc  e                          ; 904D
        ex   af,af'                     ; 904E  보관해 둔 (6 - 칸 번호)
        dec  a                          ; 904F  5 - 칸 번호
        add  a,a                        ; 9050  x 4 = 속성 버퍼 안의 위치
        add  a,a                        ; 9051
        ld   (de),a                     ; 9052  +10h: 칸 0은 5번, 칸 5는 0번 스프라이트
        inc  e                          ; 9053
        ldi                             ; 9054  +11h 패턴 번호
        ldi                             ; 9056  +12h 홀수 틱의 색
        ldi                             ; 9058  +13h 짝수 틱의 색
        add  a,a                        ; 905A  다시 x 4 = 색 버퍼 안의 위치 (16바이트 단위)
        add  a,a                        ; 905B
        ld   e,a                        ; 905C
        ld   d,000h                     ; 905D
        ld   a,(hl)                     ; 905F  틀의 13번째 바이트 = 다음 틀의 첫 바이트가 읽힌다
        ld   hl,g_sprite_colors         ; 9060  스프라이트 색 버퍼
        add  hl,de                      ; 9063
        ld   b,010h                     ; 9064  색 16줄. 같은 틱에 그리기 루틴이 다시 써서 눈에 띄지 않는다
L_9066:
        ld   (hl),a                     ; 9066
        inc  hl                         ; 9067
        djnz L_9066                     ; 9068
        ret                             ; 906A

; ---- tbl_weapon_ptr   906Bh-9078h  (파일 0506Bh, 14바이트)
; 무기 번호(0~6)별 기록 포인터. weapon_get_record가 읽는다.
; 무기: 0 기본, 1 炎, 2 双, 3 散, 4 円, 5 六, 6 広.
tbl_weapon_ptr:
        dw weapon_rec_0                 ; 906B  0 기본
        dw weapon_rec_1                 ; 906D  1 炎
        dw weapon_rec_2                 ; 906F  2 双
        dw weapon_rec_3                 ; 9071  3 散
        dw weapon_rec_4                 ; 9073  4 円
        dw weapon_rec_5                 ; 9075  5 六
        dw weapon_rec_6                 ; 9077  6 広

; ---- weapon_rec_0   9079h-907Ah  (파일 05079h, 2바이트)
; 무기 0(기본)의 기록. 기록의 형식은 {탄 수 = 차지하는 칸 수, 탄 틀 번호(1부터)...}이다.
weapon_rec_0:
        db 01h,01h                      ; 9079  1발: 틀 1

; ---- weapon_rec_1   907Bh-907Ch  (파일 0507Bh, 2바이트)
; 무기 1(炎)의 기록 {탄 수, 틀 번호}.
weapon_rec_1:
        db 01h,02h                      ; 907B  1발: 틀 2

; ---- weapon_rec_2   907Dh-907Fh  (파일 0507Dh, 3바이트)
; 무기 2(双)의 기록 {탄 수, 틀 번호...}.
weapon_rec_2:
        db 02h,03h,04h                  ; 907D  2발: 좌우로 나란한 틀 3, 4

; ---- weapon_rec_4   9080h-9082h  (파일 05080h, 3바이트)
; 무기 4(円)의 기록 {탄 수, 틀 번호...}. 데이터에서는 무기 3보다 앞에 있다.
weapon_rec_4:
        db 02h,02h,05h                  ; 9080  2발: 직진 틀 2 + 주위를 도는 틀 5

; ---- weapon_rec_3   9083h-9086h  (파일 05083h, 4바이트)
; 무기 3(散)의 기록 {탄 수, 틀 번호...}.
weapon_rec_3:
        db 03h,02h,06h,07h              ; 9083  3발: 가운데 2, 왼쪽 6, 오른쪽 7

; ---- weapon_rec_5   9087h-908Dh  (파일 05087h, 7바이트)
; 무기 5(六)의 기록 {탄 수, 틀 번호...}. 칸 6개를 모두 쓰므로 앞 탄이 다 사라져야 쏠 수 있다.
weapon_rec_5:
        db 06h,09h,0Ah,0Bh,0Ch,0Dh,0Eh          ; 9087  6방향: 틀 9~14

; ---- weapon_rec_6   908Eh-908Fh  (파일 0508Eh, 2바이트)
; 무기 6(広)의 기록 {탄 수, 틀 번호}.
weapon_rec_6:
        db 01h,0Fh                      ; 908E  1발: 틀 15. 속도는 첫 틱에 정한다

; ---- tbl_bullet_tmpl_ptr   9090h-90ADh  (파일 05090h, 30바이트)
; 탄 틀 포인터 15개. weapon_spawn_bullets가 (틀 번호 - 1)로 읽는다.
; 틀 8을 쓰는 무기 기록은 없다.
tbl_bullet_tmpl_ptr:
        dw bullet_templates             ; 9090  [1]
        dw bullet_tmpl_02               ; 9092  [2]
        dw bullet_tmpl_03               ; 9094  [3]
        dw bullet_tmpl_04               ; 9096  [4]
        dw bullet_tmpl_05               ; 9098  [5]
        dw bullet_tmpl_06               ; 909A  [6]
        dw bullet_tmpl_07               ; 909C  [7]
        dw bullet_tmpl_08               ; 909E  [8]
        dw bullet_tmpl_09               ; 90A0  [9]
        dw bullet_tmpl_0A               ; 90A2  [10]
        dw bullet_tmpl_0B               ; 90A4  [11]
        dw bullet_tmpl_0C               ; 90A6  [12]
        dw bullet_tmpl_0D               ; 90A8  [13]
        dw bullet_tmpl_0E               ; 90AA  [14]
        dw bullet_tmpl_0F               ; 90AC  [15]

; ---- bullet_templates   90AEh-9161h  (파일 050AEh, 180바이트)
; 탄 틀 15개. 하나가 12바이트: {타입, +1 카운터, 상대 y, 상대 x, vy(워드), vx(워드), 관통 횟수,
; 패턴, 홀수 틱 색, 짝수 틱 색}. 타입은 틀 번호와 같고 이동 방식을 정한다. 속도는 8.8이다.
; player_shot_init_from_template는 13번째 바이트도 색으로 읽는다. 다음 틀의 첫 바이트이고,
; 마지막 틀에서는 9162h의 명령 바이트이다. 그 색은 곧 덮어써진다.
bullet_templates:
        db 01h,00h,0FBh,00h,00h,0F9h,00h,00h,00h,14h,0Ch,0Ah            ; 90AE  기본탄: 위로 7, 관통 0
bullet_tmpl_02:
        db 02h,00h,0FBh,00h,00h,0F9h,00h,00h,02h,14h,0Ah,0Ah            ; 90BA  위로 7, 관통 2 (무기 1, 3, 4)
bullet_tmpl_03:
        db 03h,00h,0FBh,0F8h,00h,0FBh,00h,00h,02h,14h,0Ah,0Ah           ; 90C6  왼쪽 8픽셀에서 위로 5 (무기 2)
bullet_tmpl_04:
        db 04h,00h,0FBh,08h,00h,0FBh,00h,00h,02h,14h,0Ah,0Ah            ; 90D2  오른쪽 8픽셀에서 위로 5 (무기 2)
bullet_tmpl_05:
        db 05h,00h,0F8h,0F8h,00h,00h,00h,00h,02h,14h,0Ah,0Ah            ; 90DE  플레이어 주위를 도는 탄 (무기 4)
bullet_tmpl_06:
        db 06h,00h,0FBh,0F8h,00h,0F9h,00h,0FAh,02h,14h,0Ah,0Ah          ; 90EA  왼쪽 위: vy -7, vx -6 (무기 3)
bullet_tmpl_07:
        db 07h,00h,0FBh,0F8h,00h,0F9h,00h,06h,02h,14h,0Ah,0Ah           ; 90F6  오른쪽 위: vy -7, vx +6 (무기 3)
bullet_tmpl_08:
        db 08h,00h,0FBh,00h,00h,0F9h,00h,00h,02h,14h,0Ah,0Ah            ; 9102  위로 7. 쓰는 무기 기록이 없음
bullet_tmpl_09:
        db 09h,00h,0FBh,00h,00h,0F5h,00h,00h,02h,14h,0Ah,0Ah            ; 910E
bullet_tmpl_0A:
        db 0Ah,00h,0FBh,00h,00h,0F8h,00h,0F8h,02h,14h,0Ah,0Ah           ; 911A
bullet_tmpl_0B:
        db 0Bh,00h,0FBh,00h,00h,08h,00h,0F7h,02h,14h,0Ah,0Ah            ; 9126
bullet_tmpl_0C:
        db 0Ch,00h,0FBh,00h,00h,0Bh,00h,00h,02h,14h,0Ah,0Ah ; 9132
bullet_tmpl_0D:
        db 0Dh,00h,0FBh,00h,00h,08h,00h,09h,02h,14h,0Ah,0Ah ; 913E
bullet_tmpl_0E:
        db 0Eh,00h,0FBh,00h,00h,0F8h,00h,08h,02h,14h,0Ah,0Ah            ; 914A
bullet_tmpl_0F:
        db 0Fh,00h,0FBh,00h,00h,00h,00h,00h,02h,14h,0Ah,0Ah ; 9156

; ---- player_shots_update_motion   9162h  (파일 05162h)
; 플레이어 탄 6칸을 한 번씩 움직이고, 화면 밖으로 나간 탄을 표시한다.
; 파괴: 주·보조 레지스터, IX. 호출: weapon_update, 뱅크 0 play_update(플레이어 사망 중).
player_shots_update_motion:
        ld   hl,g_player_shots          ; 9162  탄 칸의 시작
        ld   b,006h                     ; 9165  6칸
L_9167:
        ld   a,(hl)                     ; 9167
        and  03fh                       ; 9168  bit6(높은 곳에서 쏨) 등을 뺀 타입 번호
        jr   z,L_9179                   ; 916A  빈 칸
        push hl                         ; 916C
        push bc                         ; 916D
        push hl                         ; 916E
        pop  ix                         ; 916F  IX = 탄 칸
        call player_shot_update_one     ; 9171  A = 타입 번호를 넘긴다
        pop  bc                         ; 9174
        pop  hl                         ; 9175
        call player_shot_mark_offscreen ; 9176  화면 밖이면 타입을 FFh로
L_9179:
        ld   de,00020h                  ; 9179  다음 칸
        add  hl,de                      ; 917C
        djnz L_9167                     ; 917D  6칸 반복
        ret                             ; 917F

; ---- player_shot_mark_offscreen   9180h  (파일 05180h)
; 탄이 화면 밖이면 타입을 FFh(소멸 대기)로 바꾼다. 조건: y가 E0h 이상이거나 x가 E8h~F7h.
; 입력: HL = 탄 칸(보존). 파괴: AF, DE.
player_shot_mark_offscreen:
        ld   d,h                        ; 9180
        ld   e,l                        ; 9181
        inc  e                          ; 9182  +3 = y의 정수부
        inc  e                          ; 9183
        inc  e                          ; 9184
        ld   a,(de)                     ; 9185
        cp   0e0h                       ; 9186  아래로 나갔거나 위로 넘어 돌아간 y
        jr   nc,L_9192                  ; 9188
        inc  e                          ; 918A  +5 = x의 정수부
        inc  e                          ; 918B
        ld   a,(de)                     ; 918C
        add  a,008h                     ; 918D  x F8h 이상은 0~7로 넘어가 화면 안으로 친다
        cp   0f0h                       ; 918F
        ret  c                          ; 9191  화면 안이면 그대로
L_9192:
        ld   a,0ffh                     ; 9192  소멸 대기 표시
        ld   (hl),a                     ; 9194
        ret                             ; 9195

; ---- player_shot_update_one   9196h  (파일 05196h)
; 탄 하나의 수명을 줄이고 타입별 이동 루틴으로 분기한다.
; 입력: A = 타입(하위 6비트), HL = IX = 탄 칸. HL은 exx로 보관하고 이동 루틴이 exx로 꺼내 쓴다.
; 타입 15의 첫 틱처럼 exx가 홀수 번으로 끝나는 길도 있으나 호출자가 BC, HL, DE를 다시 채운다.
player_shot_update_one:
        exx                             ; 9196  탄 주소(HL)를 보조 레지스터로
        dec  (ix+00bh)                  ; 9197  +0Bh 수명
        jp   z,L_9333                   ; 919A  수명이 끝나면 소멸
        cp   01eh                       ; 919D  소멸 대기 중(FFh는 여기서 3Fh)인 탄
        ret  nc                         ; 919F  움직이지 않는다
        dec  a                          ; 91A0  표는 타입 1부터
        call jump_inline_table          ; 91A1  바로 뒤의 표로 분기

; ---- b02_jtab_91A4   91A4h-91C1h  (파일 051A4h, 30바이트)
; 탄 타입 1~15의 이동 루틴 표. 색인 = 타입 - 1.
; 9~14는 player_shot_move_xy, 15는 player_shot15_init_then_move이다.
b02_jtab_91A4:
        dw player_shot_move_vertical            ; 91A4  [0] 타입 1: 기본탄
        dw player_shot_move_vert_break_tiles    ; 91A6  [1] 타입 2: 지형을 부수는 직진탄
        dw player_shot_move_vert_break_tiles    ; 91A8  [2] 타입 3: 双의 왼쪽
        dw player_shot_move_vert_break_tiles    ; 91AA  [3] 타입 4: 双의 오른쪽
        dw player_shot_orbit_player     ; 91AC  [4] 타입 5: 플레이어 주위 회전
        dw player_shot_move_stop_vx_at_wall     ; 91AE  [5] 타입 6: 散의 왼쪽
        dw player_shot_move_stop_vx_at_wall     ; 91B0  [6] 타입 7: 散의 오른쪽
        dw player_shot_move_vert_break_tiles    ; 91B2  [7] 타입 8: 쓰는 무기 없음
        dw player_shot_move_xy          ; 91B4  [8]
        dw player_shot_move_xy          ; 91B6  [9]
        dw player_shot_move_xy          ; 91B8  [10]
        dw player_shot_move_xy          ; 91BA  [11]
        dw player_shot_move_xy          ; 91BC  [12]
        dw player_shot_move_xy          ; 91BE  [13]
        dw player_shot15_init_then_move         ; 91C0  [14]

; ---- player_shot15_init_then_move   91C2h  (파일 051C2h)
; 무기 6(広)의 탄. 첫 틱에 발사 순번으로 속도를 정하고, 다음 틱부터 player_shot_move_xy로 움직인다.
; 입력: IX = 탄 칸. 첫 틱에는 움직이지 않는다.
player_shot15_init_then_move:
        ld   a,(ix+001h)                ; 91C2  +1 = 속도를 정했는지
        or   a                          ; 91C5
        jr   nz,player_shot_move_xy     ; 91C6  이미 정했으면 이동
        ld   a,(g_weapon6_angle)        ; 91C8  발사 순번
        and  007h                       ; 91CB  8가지 방향
        add  a,a                        ; 91CD  항목이 4바이트라 워드 색인으로 2배
        ld   de,tbl_shot6_speed         ; 91CE  순번별 속도 표
        call read_word_table_de         ; 91D1  DE = vy, HL = vy의 상위 바이트 주소
        ld   (ix+006h),e                ; 91D4  +6, +7 = y 속도
        ld   (ix+007h),d                ; 91D7
        inc  hl                         ; 91DA  이어지는 vx 워드
        ld   e,(hl)                     ; 91DB
        inc  hl                         ; 91DC
        ld   d,(hl)                     ; 91DD
        ld   (ix+008h),e                ; 91DE  +8, +9 = x 속도
        ld   (ix+009h),d                ; 91E1
        inc  (ix+001h)                  ; 91E4  속도를 정했다는 표시
        ret                             ; 91E7

; ---- player_shot_move_stop_vx_at_wall   91E8h  (파일 051E8h)
; 무기 3(散)의 좌우 탄. 이동한 뒤 두 틱 앞이 벽이면 x 속도를 0으로 해 벽을 따라 곧게 날게 한다.
player_shot_move_stop_vx_at_wall:
        call player_shot_move_xy        ; 91E8  DE = 새 y, BC = y 속도로 돌아온다
        jr   L_921E                     ; 91EB

; ---- player_shot_move_xy   91EDh  (파일 051EDh)
; 탄을 x, y 속도로 옮긴다. 옮기기 전에 지금 자리의 지형(부서지는 타일, 벽)을 처리한다.
; 입력: IX = 탄 칸, 보조 HL = 탄 칸. 출력: DE = 새 y, BC = y 속도, g_scratch = 새 x, E802h = x 속도,
; E804h = x 속도 칸의 주소. E806h의 옛 x는 이 뱅크에서 읽는 곳이 없다.
player_shot_move_xy:
        exx                             ; 91ED  HL = 탄 칸
        push hl                         ; 91EE
        call player_shot_terrain_interact; 91EF  부서지는 타일과 벽 처리
        pop  hl                         ; 91F2
        inc  l                          ; 91F3  +4로
        inc  l                          ; 91F4
        inc  l                          ; 91F5
        inc  l                          ; 91F6
        ld   e,(hl)                     ; 91F7  DE = 현재 x (8.8)
        inc  l                          ; 91F8
        ld   d,(hl)                     ; 91F9  DE의 상위 = x 정수부
        inc  l                          ; 91FA  +8로
        inc  l                          ; 91FB
        inc  l                          ; 91FC
        ld   (0e804h),hl                ; 91FD  x 속도 칸의 주소를 보관
        ld   (0e806h),de                ; 9200
        ld   c,(hl)                     ; 9204  BC = x 속도
        inc  l                          ; 9205
        ld   b,(hl)                     ; 9206
        ex   de,hl                      ; 9207
        add  hl,bc                      ; 9208  새 x = x + x 속도
        ex   de,hl                      ; 9209
        dec  l                          ; 920A  +5로 되돌아감
        dec  l                          ; 920B
        dec  l                          ; 920C
        dec  l                          ; 920D
        ld   (hl),d                     ; 920E  새 x 저장
        dec  l                          ; 920F
        ld   (hl),e                     ; 9210
        dec  l                          ; 9211  +2로
        dec  l                          ; 9212
        ld   (g_scratch),de             ; 9213  새 x
        ld   (0e802h),bc                ; 9217  x 속도
        jp   player_shot_add_y_velocity ; 921B  y 속도를 더하고 복귀

; 散의 좌우 탄: 두 틱 뒤의 자리에 벽이 있으면 x 속도를 지운다.
; 입력: DE = 새 y, BC = y 속도, 임시 영역 = 새 x와 x 속도.
L_921E:
        ld   h,b                        ; 921E
        ld   l,c                        ; 921F
        add  hl,hl                      ; 9220  y 속도의 두 배
        add  hl,de                      ; 9221  두 틱 뒤의 y
        ld   a,h                        ; 9222
        add  a,008h                     ; 9223  그보다 8픽셀 아래를 본다
        ld   de,(g_scratch)             ; 9225  새 x
        ld   hl,(0e802h)                ; 9229  x 속도
        add  hl,hl                      ; 922C  x 속도의 두 배
        add  hl,de                      ; 922D  두 틱 뒤의 x
        ld   d,h                        ; 922E  D = 검사할 x
        ld   e,a                        ; 922F  E = 검사할 y
        call terrain_shot_block_at      ; 9230  carry = 탄을 막는 지형 (속성 bit2)
        ret  nc                         ; 9233  막지 않으면 그대로
        ld   hl,(0e804h)                ; 9234  +8 = x 속도 칸
        xor  a                          ; 9237
        ld   (hl),a                     ; 9238  x 속도를 0으로
        inc  l                          ; 9239
        ld   (hl),a                     ; 923A
        ret                             ; 923B

; ---- player_shot_move_vertical   923Ch  (파일 0523Ch)
; 탄을 y 속도로만 옮기고, 새 자리가 탄을 막는 지형이면 없앤다(bit6 탄은 예외).
; 입력: IX = 탄 칸, 보조 HL = 탄 칸. 타입 1이 쓰고, 타입 2~4와 8도 먼저 부른다.
player_shot_move_vertical:
        exx                             ; 923C  HL = 탄 칸
        inc  l                          ; 923D  +2로
        inc  l                          ; 923E
        call player_shot_add_y_velocity ; 923F
        jr   L_927E                     ; 9242  지형 검사

; ---- player_shot_add_y_velocity   9244h  (파일 05244h)
; 탄의 y에 y 속도를 더한다 (8.8).
; 입력: HL = 탄 칸 + 2. 출력: DE = 새 y, BC = y 속도, HL = 처음 값. 파괴: F.
player_shot_add_y_velocity:
        ld   e,(hl)                     ; 9244  DE = 현재 y (8.8)
        inc  l                          ; 9245
        ld   d,(hl)                     ; 9246
        inc  l                          ; 9247  +6으로
        inc  l                          ; 9248
        inc  l                          ; 9249
        ld   c,(hl)                     ; 924A  BC = y 속도
        inc  l                          ; 924B
        ld   b,(hl)                     ; 924C  상위 바이트
        ex   de,hl                      ; 924D
        add  hl,bc                      ; 924E  새 y = y + y 속도
        ex   de,hl                      ; 924F
        dec  l                          ; 9250  +3으로 되돌아감
        dec  l                          ; 9251
        dec  l                          ; 9252
        dec  l                          ; 9253
        ld   (hl),d                     ; 9254  새 y 저장
        dec  l                          ; 9255
        ld   (hl),e                     ; 9256
        ret                             ; 9257

; ---- player_shot_orbit_player   9258h  (파일 05258h)
; 무기 4(円)의 회전 탄. 매 틱 플레이어 주위 8자리를 차례로 돈다. 지형은 검사하지 않는다.
; 입력: IX = 탄 칸, 보조 HL = 탄 칸. 80h틱이 지나거나 수명이 끝나면 사라진다.
player_shot_orbit_player:
        exx                             ; 9258  HL = 탄 칸
        inc  l                          ; 9259
        inc  (hl)                       ; 925A  +1 회전 카운터
        ld   a,(hl)                     ; 925B
        cp   080h                       ; 925C  80h틱이 지났는가
        jp   z,L_928D                   ; 925E  지났으면 소멸
        and  007h                       ; 9261  8자리
        push hl                         ; 9263
        ld   de,tbl_shot_orbit_offset   ; 9264  8자리의 상대 좌표 표
        call read_word_table_de         ; 9267  E = 상대 y, D = 상대 x
        pop  hl                         ; 926A
        inc  l                          ; 926B  +3 = y로
        inc  l                          ; 926C
        ld   a,(g_player_draw_y)        ; 926D
        add  a,e                        ; 9270  플레이어를 그린 y + 상대 y
        add  a,0fch                     ; 9271  4픽셀 위로 보정
        ld   (hl),a                     ; 9273  새 y
        ld   e,a                        ; 9274
        inc  l                          ; 9275  +5 = x로
        inc  l                          ; 9276
        ld   a,(g_player_draw_x)        ; 9277
        add  a,d                        ; 927A  플레이어를 그린 x + 상대 x
        ld   (hl),a                     ; 927B  새 x
        ld   d,a                        ; 927C
        ret                             ; 927D

; 새 자리의 지형이 탄을 막으면 없앤다. 점프 높이 7 이상에서 쏜 탄은 막히지 않는다.
L_927E:
        bit  6,(ix+000h)                ; 927E  bit6 = 높은 곳에서 쏨 (소멸 대기 FFh도 해당)
        ret  nz                         ; 9282
        ld   d,(ix+005h)                ; 9283  검사할 x (정수부)
        ld   e,(ix+003h)                ; 9286  검사할 y (정수부)
        call terrain_shot_block_at      ; 9289  탄을 막는 지형이면 carry (속성 bit2)
        ret  nc                         ; 928C
L_928D:
        ld   (ix+000h),0ffh             ; 928D  소멸 대기 표시
        ret                             ; 9291

; ---- player_shot_move_vert_break_tiles   9292h  (파일 05292h)
; 타입 2, 3, 4, 8: 위아래로 옮긴 뒤 아래로 이어져 부서지는 타일을 처리한다.
player_shot_move_vert_break_tiles:
        call player_shot_move_vertical  ; 9292  벽에 막혀 소멸 표시가 되어도 아래 처리는 한다

; ---- player_shot_terrain_interact   9295h  (파일 05295h)
; 탄이 있는 타일과 바로 아래 타일을 보고, 부서지는 지형을 다른 타일로 바꾼다.
; 아래 타일의 속성이 50h면 바꾸고, 탄 자리의 속성이 51h나 61h면 관통 횟수를 1 줄이고 바꾼다.
; 그 밖에 탄을 막는 지형(bit2)이면 탄을 없앤다(bit6 탄은 예외).
; 새 타일 번호 C440h, C442h는 쓰는 코드의 호출자를 찾지 못해 늘 0으로 보인다(추정).
; 입력: IX = 탄 칸. 파괴: 주·보조 AF, BC, DE, HL. 임시: E830h 좌표, E812h와 E814h {타일, 속성}.
player_shot_terrain_interact:
        ld   a,(ix+003h)                ; 9295
        ld   e,a                        ; 9298  탄의 y
        ld   a,(ix+005h)                ; 9299
        ld   d,a                        ; 929C  탄의 x
        ld   (0e830h),de                ; 929D  좌표 보관
        call screen_to_ring_addr        ; 92A1  HL = 링 버퍼에서 탄 자리의 타일
        ld   e,(hl)                     ; 92A4  타일 번호
        ld   d,0c9h                     ; 92A5  tbl_tile_attr(C900h)의 상위 바이트
        ld   a,(de)                     ; 92A7  탄 자리의 속성
        ld   d,a                        ; 92A8
        ld   (0e812h),de                ; 92A9  E812h = 타일, E813h = 속성
        ld   de,00020h                  ; 92AD  한 행 = 20h바이트
        add  hl,de                      ; 92B0
        res  2,h                        ; 92B1  링 버퍼 끝(E400h)을 넘으면 E000h로
        ld   e,(hl)                     ; 92B3  바로 아래 타일
        ld   d,0c9h                     ; 92B4
        ld   a,(de)                     ; 92B6
        ld   d,a                        ; 92B7
        ld   (0e814h),de                ; 92B8  E814h = 타일, E815h = 속성
        ld   a,d                        ; 92BC
        cp   050h                       ; 92BD  아래가 50h: 51h 블록의 아래쪽으로 보임 (추정)
        jr   nz,L_92E6                  ; 92BF
        ld   de,(0e830h)                ; 92C1  탄의 좌표
        ld   a,e                        ; 92C5
        add  a,008h                     ; 92C6  8픽셀 아래의 좌표
        ld   e,a                        ; 92C8
        push de                         ; 92C9
        ld   a,(g_break_tile_50)        ; 92CA  대신 놓을 타일 번호
        call ring_set_tile              ; 92CD  지도 버퍼의 타일 교체
        pop  de                         ; 92D0
        ld   hl,000b8h                  ; 92D1  원본 그림 (0, B8h)
        ld   a,r                        ; 92D4  R 레지스터를 난수로 쓴다
        rrca                            ; 92D6
        jr   c,L_92DB                   ; 92D7  bit0이 1이면 그대로
        set  3,h                        ; 92D9  0이면 원본 x = 8 (두 그림 가운데 하나)
L_92DB:
        call screen_pos_align8_scrolled ; 92DB  화면의 타일 칸에 맞춘 대상 좌표
        ld   a,001h                     ; 92DE  원본 페이지 1, 대상 페이지 0
        ld   bc,00808h                  ; 92E0  크기 8x8
        call vdp_copy_rect_wrap_dy      ; 92E3  바뀐 타일을 화면에 그린다
L_92E6:
        ld   a,(0e813h)                 ; 92E6  탄 자리의 속성
        cp   061h                       ; 92E9  61h = 부서지는 지형
        jr   z,L_92F1                   ; 92EB
        cp   051h                       ; 92ED  51h = 부서지는 지형
        jr   nz,L_9314                  ; 92EF  둘 다 아니면 벽 검사로
L_92F1:
        dec  (ix+00ah)                  ; 92F1  +0Ah 관통 횟수
        call player_shot_expire_if_negative_0a; 92F4  음수가 되면 탄 소멸
        ld   a,(g_break_tile_51)        ; 92F7  대신 놓을 타일 번호
        ld   de,(0e830h)                ; 92FA
        call ring_set_tile              ; 92FE  탄이 사라져도 타일은 바꾼다
        ld   de,(0e830h)                ; 9301  탄의 좌표
        ld   hl,018b8h                  ; 9305  원본 그림 (18h, B8h)
        call screen_pos_align8_scrolled ; 9308  화면의 타일 칸에 맞춘 대상 좌표
        ld   a,001h                     ; 930B  원본 페이지 1, 대상 페이지 0
        ld   bc,00808h                  ; 930D  크기 8x8
        call vdp_copy_rect_wrap_dy      ; 9310  바뀐 타일을 화면에 그린다
        ret                             ; 9313
L_9314:
        bit  6,(ix+000h)                ; 9314  높은 곳에서 쏜 탄은 벽을 무시
        ret  nz                         ; 9318
        ld   a,(0e813h)                 ; 9319  탄 자리의 속성
        rrca                            ; 931C  세 번 돌려 bit2(탄을 막음)를 carry로
        rrca                            ; 931D
        rrca                            ; 931E
        ret  nc                         ; 931F  막지 않으면 끝
        jr   L_9333                     ; 9320  탄 소멸

; ---- screen_pos_align8_scrolled   9322h  (파일 05322h)
; 화면 좌표를 세로 스크롤을 더한 VRAM 좌표로 바꾸고 8픽셀 칸에 맞춘다.
; 입력, 출력: D = x, E = y. 파괴: A, F.
screen_pos_align8_scrolled:
        ld   a,(g_vscroll_px)           ; 9322  세로 스크롤 픽셀값
        add  a,e                        ; 9325  화면 y -> VRAM y
        and  0f8h                       ; 9326  8의 배수로 내림
        ld   e,a                        ; 9328
        ld   a,d                        ; 9329
        and  0f8h                       ; 932A  x도 8의 배수로
        ld   d,a                        ; 932C
        ret                             ; 932D

; ---- player_shot_expire_if_negative_0a   932Eh  (파일 0532Eh)
; 관통 횟수(+0Ah)가 음수면 탄을 없앤다. 호출자가 방금 1을 뺀 값이다. 입력: IX. 파괴: A, F.
player_shot_expire_if_negative_0a:
        ld   a,(ix+00ah)                ; 932E  관통 횟수
        or   a                          ; 9331
        ret  p                          ; 9332  0 이상이면 살아 있다

; 탄을 소멸 대기로 표시한다. 수명 끝, 벽 충돌도 이곳으로 온다.
L_9333:
        ld   (ix+000h),0ffh             ; 9333  FFh = 소멸 대기. 그리기 루틴이 칸을 비운다
        ret                             ; 9337

; ---- tbl_shot_orbit_offset   9338h-9347h  (파일 05338h, 16바이트)
; 무기 4의 회전 탄이 도는 8자리 {상대 y, 상대 x}. 반지름 약 19h. 색인 = 카운터 & 7.
; player_shot_orbit_player가 읽는다. 위에서 시작해 시계 방향이다.
tbl_shot_orbit_offset:
        db 0E7h,00h                     ; 9338  위
        db 0EFh,11h                     ; 933A  오른쪽 위
        db 00h,19h                      ; 933C  오른쪽
        db 11h,11h                      ; 933E  오른쪽 아래
        db 19h,00h                      ; 9340  아래
        db 11h,0EFh                     ; 9342  왼쪽 아래
        db 00h,0E7h                     ; 9344  왼쪽
        db 0EFh,0EFh                    ; 9346  왼쪽 위

; ---- tbl_shot6_speed   9348h-9367h  (파일 05348h, 32바이트)
; 무기 6(広)의 발사 순번별 속도 {vy, vx} (8.8). 색인 = g_weapon6_angle & 7.
; 순번은 발사 전에 1 늘어나므로 누른 뒤 첫 발은 [1]이다. player_shot15_init_then_move가 읽는다.
tbl_shot6_speed:
        db 00h,0FDh,00h,0FDh            ; 9348  [0] vy -3, vx -3
        db 00h,0F9h,00h,00h             ; 934C  [1] vy -7, vx 0
        db 00h,0F9h,00h,00h             ; 9350  [2] vy -7, vx 0
        db 00h,0FAh,00h,01h             ; 9354  [3] vy -6, vx +1
        db 00h,0FAh,00h,0FFh            ; 9358  [4] vy -6, vx -1
        db 00h,0FBh,00h,02h             ; 935C  [5] vy -5, vx +2
        db 00h,0FBh,00h,0FEh            ; 9360  [6] vy -5, vx -2
        db 00h,0FDh,00h,03h             ; 9364  [7] vy -3, vx +3

; ---- player_shots_release_and_draw   9368h  (파일 05368h)
; 탄 6칸을 돌며 소멸 대기인 칸을 비우고, 살아 있거나 방금 비운 칸의 스프라이트를 만든다.
; 파괴: 주·보조 레지스터. 호출: weapon_update, 뱅크 0 play_update(플레이어 사망 중).
player_shots_release_and_draw:
        ld   hl,g_player_shots          ; 9368  탄 칸의 시작
        ld   de,00020h                  ; 936B  탄 한 칸 = 20h바이트
        ld   b,006h                     ; 936E  6칸
L_9370:
        ld   a,(hl)                     ; 9370
        or   a                          ; 9371  0이면 빈 칸, bit7이면 소멸 대기
        jr   z,L_937E                   ; 9372
        push hl                         ; 9374
        exx                             ; 9375  반복용 HL, DE, B를 보관 (플래그는 그대로)
        pop  hl                         ; 9376
        call m,player_shot_release      ; 9377  FFh면 칸을 비우고 y를 화면 밖으로
        call player_shot_draw_sprite    ; 937A  비운 칸도 한 번 그려 화면에서 치운다
        exx                             ; 937D
L_937E:
        add  hl,de                      ; 937E
        djnz L_9370                     ; 937F  6칸 반복
        ret                             ; 9381

; ---- player_shot_draw_sprite   9382h  (파일 05382h)
; 탄 하나의 속성(y, x, 패턴)과 색 16줄을 버퍼에 쓴다. 색은 틱마다 두 가지를 번갈아 쓴다.
; 입력: HL = 탄 칸. 파괴: AF, BC, DE, HL, AF'.
player_shot_draw_sprite:
        set  4,l                        ; 9382  +10h로
        push hl                         ; 9384
        ld   c,(hl)                     ; 9385  +10h: 속성 버퍼 안의 위치 (4바이트 단위)
        ld   b,000h                     ; 9386
        ld   de,g_sprite_attrs          ; 9388  스프라이트 속성 버퍼
        ex   de,hl                      ; 938B
        add  hl,bc                      ; 938C  속성 버퍼의 항목 주소
        ex   de,hl                      ; 938D
        inc  l                          ; 938E
        ld   a,(hl)                     ; 938F  +11h 패턴 번호
        res  4,l                        ; 9390  +1로 되돌아감
        inc  l                          ; 9392  +3 = y로
        inc  l                          ; 9393
        ex   af,af'                     ; 9394  패턴 번호를 A'에
        ld   a,(hl)                     ; 9395  탄의 y
        add  a,0f8h                     ; 9396  y - 8: 16x16 그림의 가운데 맞춤
        ld   c,a                        ; 9398
        inc  l                          ; 9399  +5 = x로
        inc  l                          ; 939A
        ld   a,(hl)                     ; 939B  탄의 x
        add  a,0f8h                     ; 939C  x도 8을 뺀다
        ld   b,a                        ; 939E
        ex   af,af'                     ; 939F
        ex   de,hl                      ; 93A0
        ld   (hl),c                     ; 93A1  버퍼에 Y
        inc  l                          ; 93A2
        ld   (hl),b                     ; 93A3  버퍼에 X
        inc  l                          ; 93A4
        ld   (hl),a                     ; 93A5  패턴
        pop  hl                         ; 93A6  다시 +10h
        ld   b,(hl)                     ; 93A7  속성 버퍼 안의 위치
        inc  l                          ; 93A8  +12h로
        inc  l                          ; 93A9
        ld   a,(g_play_frame_counter)   ; 93AA
        rrca                            ; 93AD  플레이 틱의 bit0
        jr   c,L_93B1                   ; 93AE  홀수 틱: +12h의 색
        inc  l                          ; 93B0  짝수 틱: +13h의 색
L_93B1:
        ld   c,(hl)                     ; 93B1  이번 틱의 색
        ld   a,b                        ; 93B2
        add  a,a                        ; 93B3  x 4 = 색 버퍼 안의 위치 (16바이트 단위)
        add  a,a                        ; 93B4
        ld   e,a                        ; 93B5
        ld   d,000h                     ; 93B6
        ld   hl,g_sprite_colors         ; 93B8  스프라이트 색 버퍼
        add  hl,de                      ; 93BB
        ld   b,010h                     ; 93BC  색 16줄
L_93BE:
        ld   (hl),c                     ; 93BE  색 한 줄
        inc  hl                         ; 93BF
        djnz L_93BE                     ; 93C0
        ret                             ; 93C2

; ---- player_shot_release   93C3h  (파일 053C3h)
; 탄 칸을 비운다: 빈 칸 수를 늘리고, 타입을 0으로, y를 화면 밖(E5h)으로 한다.
; 입력: HL = 탄 칸(보존). 파괴: AF.
player_shot_release:
        ld   a,(g_bullet_slots_free)    ; 93C3
        inc  a                          ; 93C6  빈 칸 수 + 1
        ld   (g_bullet_slots_free),a    ; 93C7
        xor  a                          ; 93CA
        ld   (hl),a                     ; 93CB  타입 0 = 빈 칸
        inc  l                          ; 93CC  +3 = y로
        inc  l                          ; 93CD
        inc  l                          ; 93CE
        ld   a,0e5h                     ; 93CF  8을 뺀 DDh가 스프라이트 y가 되어 화면 밖
        ld   (hl),a                     ; 93D1
        dec  l                          ; 93D2  HL을 칸의 처음으로
        dec  l                          ; 93D3
        dec  l                          ; 93D4
        ret                             ; 93D5

; ---- player_upload_sprite_patterns   93D6h  (파일 053D6h)
; 플레이어 그림 프레임이 바뀌었을 때 한 번만 스프라이트 패턴 두 덩이(40h바이트씩)를 VRAM F800h, F840h에 올린다.
; 입력: g_player_anim_frame(4의 배수, bit0 = 전송 완료). 출력: bit0을 세움. 파괴: AF, BC, DE, HL
; 호출: 뱅크 0 5C4Ch(play_update). 표와 그림이 뱅크 6에 있어 호출 전에 A000h 창을 뱅크 6으로 바꾼다.
player_upload_sprite_patterns:
        ld   a,(g_player_anim_frame)    ; 93D6
        bit  0,a                        ; 93D9  bit0 = 1이면 이 프레임은 이미 전송했음
        ret  nz                         ; 93DB
        or   001h                       ; 93DC  전송 완료 표시
        ld   (g_player_anim_frame),a    ; 93DE
        rrca                            ; 93E1  프레임/2로 만들고 bit0에서 온 bit7은 다음 and로 버림
        and  07eh                       ; 93E2
        ld   de,tbl_player_pattern_ptr  ; 93E4  항목 4바이트: 그림 주소 두 개 (뱅크 6)
        ld   l,a                        ; 93E7
        ld   h,000h                     ; 93E8
        add  hl,hl                      ; 93EA  다시 두 배: 표 안의 위치 = 프레임 값(4의 배수)
        add  hl,de                      ; 93EB
        ld   e,(hl)                     ; 93EC  DE = 첫째 덩이 주소
        inc  hl                         ; 93ED
        ld   d,(hl)                     ; 93EE
        inc  hl                         ; 93EF
        push hl                         ; 93F0  둘째 주소의 위치를 보관
        ex   de,hl                      ; 93F1  HL = 원본 주소
        ld   de,0f800h                  ; 93F2  스프라이트 패턴 00h~07h 자리
        ld   bc,00040h                  ; 93F5  16x16 스프라이트 두 장 분량
        call vdp_copy_to_vram           ; 93F8
        pop  hl                         ; 93FB
        ld   e,(hl)                     ; 93FC  DE = 둘째 덩이 주소
        inc  hl                         ; 93FD
        ld   d,(hl)                     ; 93FE
        ex   de,hl                      ; 93FF
        ld   de,0f840h                  ; 9400  스프라이트 패턴 08h~0Fh 자리
        ld   bc,00040h                  ; 9403
        jp   vdp_copy_to_vram           ; 9406  복사하고 그대로 돌아감

; ---- tbl_sprite_shape_1   9409h-94BEh  (파일 05409h, 182바이트)
; 객체 A와 적 탄의 모양 데이터 포인터 표. 91항목이고 색인은 모양 번호 1~91이다.
; 읽는 코드는 9407h + 2*모양 번호로 계산한다. 9407h는 앞 명령의 피연산자 자리이며 모양 0은 쓰지 않는다.
; 읽는 루틴: sprite_shape_apply(뱅크 1 6B34h). 객체 +10h가 모양 번호이고 bit7은 '적용 끝' 표시이다.
tbl_sprite_shape_1:
        dw shape_94C3                   ; 9409  [1]
        dw shape_94C6                   ; 940B  [2]
        dw shape_94C9                   ; 940D  [3]
        dw shape_94CC                   ; 940F  [4]
        dw shape_94C3                   ; 9411  [5]
        dw shape_94C3                   ; 9413  [6]
        dw shape_94C6                   ; 9415  [7]
        dw shape_94CF                   ; 9417  [8]
        dw shape_94D4                   ; 9419  [9]
        dw shape_94C3                   ; 941B  [10]
        dw shape_94C3                   ; 941D  [11]
        dw shape_94C3                   ; 941F  [12]
        dw shape_94C6                   ; 9421  [13]
        dw shape_94C3                   ; 9423  [14]
        dw shape_94C6                   ; 9425  [15]
        dw shape_94CF                   ; 9427  [16]
        dw shape_94D4                   ; 9429  [17]
        dw shape_94C3                   ; 942B  [18]
        dw shape_94C6                   ; 942D  [19]
        dw shape_94C3                   ; 942F  [20]
        dw shape_94C6                   ; 9431  [21]
        dw shape_94C3                   ; 9433  [22]
        dw shape_94C3                   ; 9435  [23]
        dw shape_94C6                   ; 9437  [24]
        dw shape_94C9                   ; 9439  [25]
        dw shape_94C3                   ; 943B  [26]
        dw shape_94C6                   ; 943D  [27]
        dw shape_94CF                   ; 943F  [28]
        dw shape_94D4                   ; 9441  [29]
        dw shape_94C3                   ; 9443  [30]
        dw shape_94C6                   ; 9445  [31]
        dw shape_94C9                   ; 9447  [32]
        dw shape_94CC                   ; 9449  [33]
        dw shape_94C3                   ; 944B  [34]
        dw shape_94C6                   ; 944D  [35]
        dw shape_94C3                   ; 944F  [36]
        dw shape_94C6                   ; 9451  [37]
        dw shape_94C3                   ; 9453  [38]
        dw shape_94C6                   ; 9455  [39]
        dw shape_94C3                   ; 9457  [40]
        dw shape_94C6                   ; 9459  [41]
        dw shape_94C3                   ; 945B  [42]
        dw shape_94C6                   ; 945D  [43]
        dw shape_94C3                   ; 945F  [44]
        dw shape_94C6                   ; 9461  [45]
        dw shape_94D9                   ; 9463  [46]
        dw shape_94E2                   ; 9465  [47]
        dw shape_94EB                   ; 9467  [48]
        dw shape_9517                   ; 9469  [49]
        dw shape_9533                   ; 946B  [50]
        dw shape_94D9                   ; 946D  [51]
        dw shape_94E2                   ; 946F  [52]
        dw shape_94EB                   ; 9471  [53]
        dw shape_94F4                   ; 9473  [54]
        dw shape_954F                   ; 9475  [55]
        dw shape_94FD                   ; 9477  [56]
        dw shape_950A                   ; 9479  [57]
        dw shape_94FD                   ; 947B  [58]
        dw shape_950A                   ; 947D  [59]
        dw shape_954F                   ; 947F  [60]
        dw shape_9553                   ; 9481  [61]
        dw shape_94CF                   ; 9483  [62]
        dw shape_94C3                   ; 9485  [63]
        dw shape_94C3                   ; 9487  [64]
        dw shape_94C3                   ; 9489  [65]
        dw shape_94C3                   ; 948B  [66]
        dw shape_94BF                   ; 948D  [67]
        dw shape_94C1                   ; 948F  [68]
        dw shape_94BF                   ; 9491  [69]
        dw shape_94C1                   ; 9493  [70]
        dw shape_9555                   ; 9495  [71]
        dw shape_9558                   ; 9497  [72]
        dw shape_955B                   ; 9499  [73]
        dw shape_955E                   ; 949B  [74]
        dw shape_94C3                   ; 949D  [75]
        dw shape_94C6                   ; 949F  [76]
        dw shape_94BF                   ; 94A1  [77]
        dw shape_94C1                   ; 94A3  [78]
        dw shape_9561                   ; 94A5  [79]
        dw shape_9564                   ; 94A7  [80]
        dw shape_9567                   ; 94A9  [81]
        dw shape_9569                   ; 94AB  [82]
        dw shape_956E                   ; 94AD  [83]
        dw shape_9575                   ; 94AF  [84]
        dw shape_94C3                   ; 94B1  [85]
        dw shape_94CF                   ; 94B3  [86]
        dw shape_94D4                   ; 94B5  [87]
        dw shape_94CF                   ; 94B7  [88]
        dw shape_94D4                   ; 94B9  [89]
        dw shape_94CF                   ; 94BB  [90]
        dw shape_94D4                   ; 94BD  [91]

; ---- shape_94BF   94BFh-9576h  (파일 054BFh, 184바이트)
; 모양 데이터. 첫 바이트가 형식이고 뒤에 스프라이트마다의 내용이 온다. 읽는 루틴: sprite_shape_apply.
; 형식 80h = 16x32, 81h = 16x16, 82h = 32x32, 83h = 32x48: 미리 정한 배치를 쓰고 패턴 번호만 한 바이트씩 둔다.
; 그 밖의 값(여기서는 84h): 스프라이트마다 {dy, dx, 패턴} 3바이트를 둔다.
; 스프라이트 수는 객체 쪽(+20h)에서 온다. 자료에 길이가 없어 이웃 모양과 겹쳐 읽힐 수 있다.
shape_94BF:
        db 81h,00h                      ; 94BF
shape_94C1:
        db 81h,04h                      ; 94C1
shape_94C3:
        db 81h,00h,04h                  ; 94C3
shape_94C6:
        db 81h,08h,0Ch                  ; 94C6
shape_94C9:
        db 81h,10h,14h                  ; 94C9
shape_94CC:
        db 81h,18h,1Ch                  ; 94CC
shape_94CF:
        db 80h,00h,04h,08h,0Ch          ; 94CF
shape_94D4:
        db 80h,10h,14h,18h,1Ch          ; 94D4
shape_94D9:
        db 82h,00h,04h,08h,0Ch,10h,14h,18h,1Ch  ; 94D9
shape_94E2:
        db 82h,20h,24h,28h,2Ch,30h,34h,38h,3Ch  ; 94E2
shape_94EB:
        db 82h,40h,44h,48h,4Ch,50h,54h,58h,5Ch  ; 94EB
shape_94F4:
        db 82h,60h,64h,68h,6Ch,70h,74h,78h,7Ch  ; 94F4
shape_94FD:
        db 83h,00h,04h,08h,0Ch,10h,14h,18h,1Ch  ; 94FD
        db 20h,24h,28h,2Ch              ; 9506
shape_950A:
        db 83h,30h,34h,38h,3Ch,40h,44h,48h,4Ch  ; 950A
        db 50h,54h,58h,5Ch              ; 9513
shape_9517:
        db 84h,0E1h,0F0h,00h,0E1h,0F0h,04h,0F1h,0F0h        ; 9517
        db 08h,0F1h,0F0h,0Ch,0E1h,00h,10h,0E1h,00h          ; 9520
        db 14h,0F1h,00h,18h,0F1h,00h,1Ch,00h,0F8h           ; 9529
        db 40h                          ; 9532
shape_9533:
        db 84h,0E1h,0F0h,20h,0E1h,0F0h,24h,0F1h,0F0h        ; 9533
        db 28h,0F1h,0F0h,2Ch,0E1h,00h,30h,0E1h,00h          ; 953C
        db 34h,0F1h,00h,38h,0F1h,00h,3Ch,00h,0F8h           ; 9545
        db 40h                          ; 954E
shape_954F:
        db 84h,0F8h,0F8h,48h            ; 954F
shape_9553:
        db 81h,0FCh                     ; 9553
shape_9555:
        db 81h,28h,2Ch                  ; 9555
shape_9558:
        db 81h,30h,34h                  ; 9558
shape_955B:
        db 81h,38h,3Ch                  ; 955B
shape_955E:
        db 81h,40h,44h                  ; 955E
shape_9561:
        db 81h,18h,1Ch                  ; 9561
shape_9564:
        db 81h,20h,24h                  ; 9564
shape_9567:
        db 81h,4Ch                      ; 9567
shape_9569:
        db 80h,00h,04h,08h,0Ch          ; 9569
shape_956E:
        db 84h,0F1h,0F8h,10h,0E0h,0B8h,10h      ; 956E
shape_9575:
        db 81h,14h                      ; 9575

; ---- objB_upd_15   9577h  (파일 05577h)
; 객체 B 종류 15(새 조각상)의 매 틱 처리. 닿으면 메시지를 띄우고, 창이 닫힌 뒤 작은 적을 모두 터뜨린다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표. 상태(+01h)에 따라 아래 표로 갈라진다.
objB_upd_15:
        call objB_flush_pending_parts   ; 9577  아직 화면에 그리지 못한 부품을 처리
        ret  c                          ; 957A  그릴 부품이 있었으면 이번 틱은 끝
        ld   a,(ix+001h)                ; 957B  +01h: 상태
        call jump_inline_table          ; 957E  바로 뒤의 주소표로 분기

; ---- b02_jtab_9581   9581h-9586h  (파일 05581h, 6바이트)
; objB_upd_15의 상태별 주소표. 3항목, 색인 = 상태(+01h).
b02_jtab_9581:
        dw objB_statue_st0_wait_touch           ; 9581  상태 0: 플레이어가 닿기를 기다림
        dw objB_statue_st1_show_message         ; 9583  상태 1: 메시지 표시 요청
        dw objB_statue_st2_remove_kill_enemies  ; 9585  상태 2: 조각상 제거와 적 정리

; ---- objB_statue_st0_wait_touch   9587h  (파일 05587h)
; 조각상 상태 0: 플레이어가 닿을 때까지 기다린다.
; 접촉 비트는 점프 높이가 2 미만이고 무적 타이머가 0일 때만 선다(뱅크 1 7D4Ah).
objB_statue_st0_wait_touch:
        bit  2,(ix+055h)                ; 9587  +55h: 판정 결과. bit2 = 플레이어 접촉
        ret  z                          ; 958B

; 다음 상태로 넘어간다. 상태 1의 끝에서도 이리 온다.
L_958C:
        inc  (ix+001h)                  ; 958C  상태 + 1
        ret                             ; 958F

; ---- objB_statue_st1_show_message   9590h  (파일 05590h)
; 조각상 상태 1: 메시지 번호를 정하고 게임 상태를 12h(메시지 창)로 바꾼다. 이미 본 메시지면 조각상만 없앤다.
; 번호 = (g_stage-1)*8 + (+41h). 표시 여부 표는 CD00h부터이며 엔딩의 g_ending_step과 같은 주소를 쓴다.
; 파괴: AF, BC, DE, HL
objB_statue_st1_show_message:
        ld   a,(g_player_state)         ; 9590  0 걷기, 1 점프, 2 사망
        cp   002h                       ; 9593  사망 중이면 메시지를 띄우지 않고 기다림
        ret  z                          ; 9595
        ld   a,(ix+041h)                ; 9596  +41h: 배치 인자의 하위 3비트 (0~7)
        ld   c,a                        ; 9599
        ld   a,(g_stage)                ; 959A  스테이지 번호 1~6
        dec  a                          ; 959D
        add  a,a                        ; 959E  스테이지마다 8개
        add  a,a                        ; 959F
        add  a,a                        ; 95A0
        add  a,c                        ; 95A1  A = 메시지 번호
        ld   hl,g_ending_step           ; 95A2  플레이 중에는 메시지 표시 여부 표
        push af                         ; 95A5
        call add_hl_a                   ; 95A6
        pop  af                         ; 95A9
        bit  0,(hl)                     ; 95AA  bit0 = 1이면 이미 본 메시지
        jp   nz,obj_b_free              ; 95AC  조각상만 제거
        ld   (hl),001h                  ; 95AF  보았다고 표시
        ld   (g_message_no),a           ; 95B1  상태 12h가 읽을 메시지 번호
        ld   b,012h                     ; 95B4  게임 상태 12h = 메시지 창
        call set_state_from_b           ; 95B6
        ld   hl,g_ram_timer             ; 95B9  몸통 공격 타이머
        ld   a,(hl)                     ; 95BC
        or   a                          ; 95BD
        jr   nz,L_95C2                  ; 95BE  이미 돌고 있으면 그대로 둠
        ld   (hl),001h                  ; 95C0  1로 만들어 잠깐 피격 판정을 피하게 함 (의도는 추정)
L_95C2:
        jr   L_958C                     ; 95C2  조각상 상태 + 1

; ---- objB_statue_st2_remove_kill_enemies   95C4h  (파일 055C4h)
; 조각상 상태 2: 메시지가 끝난 뒤 조각상을 해제하고 타입 1Bh 미만의 객체 A를 모두 폭발시킨다.
objB_statue_st2_remove_kill_enemies:
        call obj_b_free                 ; 95C4  객체 B 해제 (그려진 그림을 되돌리지는 않음)
        jp   kill_small_enemies         ; 95C7  뱅크 3 AF5Ch

; ---- objB_init_15   95CAh  (파일 055CAh)
; 객체 B 종류 15(새 조각상) 초기화. 호출: 뱅크 1 객체 B 초기화 표.
; 배치 인자: 상위 5비트 = X, 하위 3비트 = 스테이지 안의 메시지 번호. 파괴: AF, BC, DE, HL
objB_init_15:
        call obj_b_init_slot            ; 95CA  칸을 0으로 지우고 종류와 Y = F8h를 씀
        ld   a,(g_spawn_param)          ; 95CD  배치 목록의 인자
        ld   c,a                        ; 95D0
        and  0f8h                       ; 95D1  상위 5비트: 8픽셀 단위 X
        ld   (ix+005h),a                ; 95D3  +05h: 조각상의 X
        xor  c                          ; 95D6  하위 3비트만 남김
        ld   (ix+041h),a                ; 95D7  +41h: 메시지 번호
        ld   (ix+046h),080h             ; 95DA  +46h bit7: 부품 0을 그려야 함
        ld   de,objB_part_rec_95F0      ; 95DE  조각상 그림 (폭 16, 높이 32)
        call obj_b_load_part            ; 95E1
        call obj_b_list_terminate       ; 95E4  부품 목록 끝 표시
        ld   de,objB_hitbox_rec_95F7    ; 95E7  접촉 판정 상자
        call obj_b_load_hitbox          ; 95EA
        jp   obj_b_list_terminate       ; 95ED  판정 상자 목록 끝 표시

; ---- objB_part_rec_95F0   95F0h-95F6h  (파일 055F0h, 7바이트)
; 조각상의 부품 기록 7바이트. obj_b_load_part(뱅크 1 6160h)가 객체 +20h에 복사한다.
; 형식: {그리기 방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. 방식 4 = 투명색을 뺀 복사.
objB_part_rec_95F0:
        db 04h,0E0h,00h,20h,10h,40h,40h         ; 95F0  dy -20h, dx 0, 폭 10h x 높이 20h, 원본 (40h,40h)

; ---- objB_hitbox_rec_95F7   95F7h-95FCh  (파일 055F7h, 6바이트)
; 조각상의 판정 상자 기록 6바이트. obj_b_load_hitbox(뱅크 1 6184h)가 객체 +50h에 복사한다.
; 형식: {표시, dy, dx, 높이, 폭, 판정 대상}. 앞 5바이트는 +50h~+54h, 마지막은 +56h에 들어간다(+55h는 판정 결과).
; 판정 대상: 0 = 플레이어와 탄, 1 = 플레이어만, 2 = 탄만, 3 = 없음(뱅크 1 7CD5h의 검사 순서로 확인).
objB_hitbox_rec_95F7:
        db 80h,0E0h,00h,20h,10h,00h     ; 95F7  dy -20h, 높이 20h, 폭 10h, 플레이어와 탄 모두

; ---- objB_upd_12   95FDh  (파일 055FDh)
; 객체 B 종류 12, 13, 14(입 벌린 얼굴, HP 3)의 매 틱 처리. 부수면 아이템을 준다. 세 종류가 함께 쓴다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표.
; 지역 시작 때 해제되어도 돌아가지 않고 아래 처리를 한 번 더 거친다.
objB_upd_12:
        ld   a,(g_area_start_timer)     ; 95FD  지역 시작 직후 2틱 동안 0이 아님
        or   a                          ; 9600
        call nz,objB_face_despawn_if_near_at_start; 9601  시작 위치 가까이에 있으면 제거
        call objB_flush_pending_parts   ; 9604  아직 그리지 못한 부품 처리
        ret  c                          ; 9607  그릴 부품이 있었으면 이번 틱은 끝
        ld   a,(ix+001h)                ; 9608  +01h: 상태
        call jump_inline_table          ; 960B  바로 뒤의 주소표로 분기

; ---- b02_jtab_960E   960Eh-9615h  (파일 0560Eh, 8바이트)
; objB_upd_12의 상태별 주소표. 4항목, 색인 = 상태(+01h).
b02_jtab_960E:
        dw objB_face_st0_wait_onscreen          ; 960E  상태 0: 화면에 들어오기를 기다림
        dw objB_face_st1_attack_cycle           ; 9610  상태 1: 공격 반복
        dw objB_face_st2_wait_redraw            ; 9612  상태 2: 배경 복원 준비
        dw objB_face_st3_explode_reward         ; 9614  상태 3: 폭발과 보상

; ---- objB_face_st0_wait_onscreen   9616h  (파일 05616h)
; 얼굴 상태 0: Y가 08h~C7h에 들어오면 지형을 타일 0으로 덮고 상태 1로 간다.
objB_face_st0_wait_onscreen:
        ld   a,(ix+003h)                ; 9616  +03h: 화면에서의 Y
        sub  008h                       ; 9619  Y-8이 C0h 이상이면 아직 화면 가장자리
        cp   0c0h                       ; 961B
        ret  nc                         ; 961D
        set  7,(ix+038h)                ; 961E  +38h bit7: 부품 3 처리 요청 (지형 링 버퍼에 타일 0)
        jr   L_96A0                     ; 9622  상태 + 1

; ---- obj_b_face_player_within_80   9624h  (파일 05624h)
; 플레이어가 가까운지 본다. 출력: carry = 거리(|dx|+|dy|)가 80h 미만. 파괴: A, DE
obj_b_face_player_within_80:
        call obj_b_get_pos_de           ; 9624  얼굴의 위치 (D = X, E = Y)
        call player_manhattan_distance  ; 9627  A = |dx|+|dy| (넘치면 FFh)
        cp   080h                       ; 962A
        ret                             ; 962C

; ---- objB_face_st1_attack_cycle   962Dh  (파일 0562Dh)
; 얼굴 상태 1: 피해를 처리하고 대기 → 발사 준비 → 발사를 되풀이한다. +09h = 공격 단계(0~2), +06h = 타이머.
; 플레이어가 80h보다 멀면 새 공격을 시작하지 않는다. 발사하면 IX가 새 객체로 바뀐 채 돌아간다.
objB_face_st1_attack_cycle:
        call obj_b_face_take_damage     ; 962D  HP가 음수가 되면 상태가 2로 바뀜
        ld   a,(ix+009h)                ; 9630  +09h: 공격 단계
        dec  a                          ; 9633
        jr   z,L_964E                   ; 9634  단계 1: 대기 중
        jp   p,L_965E                   ; 9636  단계 2: 발사 직전
        call obj_b_face_player_within_80; 9639  단계 0: 가까이 왔는지 검사
        ret  nc                         ; 963C  멀면 아무것도 안 함
        call rnd                        ; 963D
        rrca                            ; 9640  난수의 다른 비트를 쓰려고 회전
        rrca                            ; 9641
        rrca                            ; 9642
        and  01fh                       ; 9643
        add  a,020h                     ; 9645  대기 시간 20h~3Fh틱
        ld   (ix+006h),a                ; 9647
        inc  (ix+009h)                  ; 964A  단계 1로
        ret                             ; 964D

; 단계 1: 대기가 끝나면 발사 직전의 얼굴 그림으로 바꾼다.
L_964E:
        dec  (ix+006h)                  ; 964E  대기 시간 감소
        ret  nz                         ; 9651
        ld   (ix+006h),007h             ; 9652  발사까지 7틱
        inc  (ix+009h)                  ; 9656  단계 2로
        set  5,(ix+046h)                ; 9659  +46h bit5: 부품 2(발사 직전 그림)를 그리게 함
        ret                             ; 965D

; 단계 2: 7틱 뒤 평소 그림으로 되돌리고 타입 2Bh(흰 점 모양의 탄)를 (X+8, Y-8)에 만든다.
L_965E:
        dec  (ix+006h)                  ; 965E  발사까지 남은 틱 감소
        ret  nz                         ; 9661
        ld   (ix+009h),000h             ; 9662  단계 0부터 다시
        set  6,(ix+046h)                ; 9666  +46h bit6: 부품 1(평소 그림)을 그리게 함
        ld   c,02bh                     ; 966A  객체 A 타입 2Bh
        call obj_b_get_pos_de           ; 966C
        ld   a,d                        ; 966F
        add  a,008h                     ; 9670  X + 8: 얼굴의 가로 가운데
        ld   d,a                        ; 9672
        ld   a,e                        ; 9673
        sub  008h                       ; 9674  Y - 8: 세로 가운데
        ld   e,a                        ; 9676
        jp   object_a_alloc             ; 9677  빈 칸이 없으면 그냥 돌아감

; ---- obj_b_face_take_damage   967Ah  (파일 0567Ah)
; 얼굴의 피해 처리. HP(+43h)에서 피해를 빼고, 음수가 되면 다음 상태로 보낸다. 파괴: AF, BC, DE, HL
; 닿은 플레이어의 HP도 1 줄어든다. 피해는 무기 0~4, 6이 1이다.
; 무기 5(판정 비트 3)는 피해가 8이 된다: 62D4h가 여기서 넣은 L = 1을 판정 비트로 덮어쓰기 때문이다.
obj_b_face_take_damage:
        ld   de,00101h                  ; 967A  D, E: 판정 bit0, bit1일 때의 피해 1
        ld   hl,00001h                  ; 967D  H: 접촉일 때의 피해 0. L은 호출된 쪽이 덮어씀
        ld   a,(ix+055h)                ; 9680  +55h: 판정 결과
        call objB_touch_damage_player   ; 9683  A = 피해. 접촉이면 g_player_hp - 1
        neg                             ; 9686  HP에서 빼려고 부호를 바꿈
        add  a,(ix+043h)                ; 9688
        ld   (ix+043h),a                ; 968B
        ret  p                          ; 968E  0 이상이면 아직 살아 있음 (HP 3이면 피해 4에서 파괴)
        inc  (ix+001h)                  ; 968F  상태 2로
        ld   (ix+046h),010h             ; 9692  +46h = 부품 3만 요청: 자리의 지형을 다시 타일 0으로
        ret                             ; 9696

; ---- objB_face_st2_wait_redraw   9697h  (파일 05697h)
; 얼굴 상태 2: 밀린 부품 처리가 없으면 부품 0을 요청해 저장해 둔 배경을 되돌린다.
objB_face_st2_wait_redraw:
        ld   a,(ix+046h)                ; 9697  +46h: 처리할 부품 비트
        or   a                          ; 969A
        ret  nz                         ; 969B  남아 있으면 기다림
        set  7,(ix+020h)                ; 969C  부품 0은 배경을 저장한 뒤 방식 7(배경 복원)로 바뀌어 있다

; 다음 상태로 넘어간다. 상태 0의 끝에서도 이리 온다.
L_96A0:
        inc  (ix+001h)                  ; 96A0  상태 + 1
        ret                             ; 96A3

; ---- objB_face_st3_explode_reward   96A4h  (파일 056A4h)
; 얼굴 상태 3: 폭발(타입 2Ch)을 만들고 보상을 준 뒤 사라진다. +41h = 보상 아이템 번호(0 = 없음).
; 폭발을 만들 빈 칸이 없으면 다음 틱에 다시 시도한다. +0Bh = 재시도 횟수(처음 4), 다 쓰면 폭발 없이 넘어간다.
; 이미 상한까지 가진 아이템이면 아이템 대신 타입 2Fh(점수 표시)를 띄운다. 어느 쪽이든 점수 2를 더한다.
objB_face_st3_explode_reward:
        ld   c,02ch                     ; 96A4  객체 A 타입 2Ch = 폭발
        ld   b,000h                     ; 96A6  object_a_alloc이 다시 0으로 만들므로 효과 없음
        call obj_b_get_pos_de           ; 96A8
        ld   a,d                        ; 96AB
        add  a,008h                     ; 96AC  X + 8: 가로 가운데
        ld   d,a                        ; 96AE
        push ix                         ; 96AF  alloc이 IX를 새 객체로 바꾸므로 보관
        call object_a_alloc             ; 96B1
        pop  ix                         ; 96B4
        ld   a,(ix+00bh)                ; 96B6  +0Bh: 남은 재시도 횟수
        or   a                          ; 96B9
        jr   z,L_96C5                   ; 96BA  다 썼으면 폭발 성공 여부를 보지 않음
        dec  a                          ; 96BC
        ld   (ix+00bh),a                ; 96BD
        ld   a,(g_alloc_ok)             ; 96C0  1 = 폭발 생성 성공
        or   a                          ; 96C3
        ret  z                          ; 96C4  실패하면 다음 틱에 다시

; 보상을 고른다. DE = 아이템 자리(X, Y-10h).
L_96C5:
        ld   a,(ix+041h)                ; 96C5  +41h: 보상 아이템 번호
        or   a                          ; 96C8
        jr   z,L_9706                   ; 96C9  0이면 보상 없음
        ex   af,af'                     ; 96CB  아이템 번호를 A'에 보관
        ld   a,(ix+005h)                ; 96CC
        add  a,000h                     ; 96CF  0을 더하므로 효과 없음
        ld   d,a                        ; 96D1
        ld   a,(ix+003h)                ; 96D2
        add  a,0f0h                     ; 96D5  얼굴보다 10h 위
        ld   e,a                        ; 96D7
        ex   af,af'                     ; 96D8  A = 아이템 번호
        cp   00bh                       ; 96D9  0Bh = 스테이지 지도
        jr   z,L_970E                   ; 96DB  지도는 스테이지별 비트로 따로 검사
        ld   c,a                        ; 96DD
        push de                         ; 96DE
        push bc                         ; 96DF
        push ix                         ; 96E0
        call item_check_limit           ; 96E2  carry = 아직 상한 미만
        pop  ix                         ; 96E5
        pop  bc                         ; 96E7
        pop  de                         ; 96E8
        ld   a,c                        ; 96E9  pop과 ld는 carry를 바꾸지 않음
        jr   nc,L_9701                  ; 96EA  상한이면 점수 표시로

; 아이템을 놓고 마무리한다. A = 아이템 번호, DE = 위치.
L_96EC:
        push ix                         ; 96EC
        call item_spawn                 ; 96EE  아이템 객체 생성
        pop  ix                         ; 96F1
L_96F3:
        ld   a,017h                     ; 96F3  효과음 17h
        call sound_request_filtered     ; 96F5
        call obj_b_free                 ; 96F8  얼굴 해제
        ld   hl,00002h                  ; 96FB  점수 2
        jp   add_score                  ; 96FE

; 이미 가진 아이템: 대신 점수 표시 객체를 띄운다.
L_9701:
        call spawn_score_popup          ; 9701  타입 2Fh, 위치 DE
        jr   L_96F3                     ; 9704

; 보상 번호 0: 효과음만 내고 사라진다. 점수도 없다.
L_9706:
        ld   a,012h                     ; 9706  효과음 12h (폭발)
        call sound_request_filtered     ; 9708
        jp   obj_b_free                 ; 970B

; 스테이지 지도(아이템 0Bh): 이 스테이지의 지도를 이미 얻었는지 비트로 본다.
L_970E:
        ld   hl,g_stage_map_bits        ; 970E
        call test_bit_by_stage_number   ; 9711  carry = 이 스테이지의 지도를 이미 얻음
        ld   a,00bh                     ; 9714  아이템 번호를 되살림. ld는 carry를 바꾸지 않음
        jr   c,L_9701                   ; 9716  이미 있으면 점수 표시
        ld   a,00bh                     ; 9718
        jr   L_96EC                     ; 971A  없으면 지도를 놓음

; ---- test_bit_by_stage_number   971Ch  (파일 0571Ch)
; HL이 가리키는 바이트에서 현재 스테이지의 비트를 읽는다. 출력: carry = bit(g_stage-1). 파괴: A, B
test_bit_by_stage_number:
        ld   a,(g_stage)                ; 971C  스테이지 번호 1~6
        ld   b,a                        ; 971F
        ld   a,(hl)                     ; 9720
L_9721:
        rrca                            ; 9721  스테이지 번호만큼 오른쪽으로 회전
        djnz L_9721                     ; 9722
        ret                             ; 9724

; ---- objB_face_despawn_if_near_at_start   9725h  (파일 05725h)
; 플레이어와의 거리가 30h 미만이면 얼굴을 해제한다. 지역 시작 직후 2틱 동안만 불린다. 파괴: AF, BC, DE, HL
objB_face_despawn_if_near_at_start:
        call obj_b_get_pos_de           ; 9725  얼굴의 위치 (D = X, E = Y)
        call player_manhattan_distance  ; 9728
        cp   030h                       ; 972B  거리 30h
        ret  nc                         ; 972D
        jp   obj_b_free                 ; 972E  객체 B 해제

; ---- objB_init_12   9731h  (파일 05731h)
; 객체 B 종류 12, 13, 14(입 벌린 얼굴) 초기화. 호출: 뱅크 1 객체 B 초기화 표(세 종류 공용).
; 배치 인자: 상위 니블 = X, 하위 니블 = 보상 아이템 번호. 종류 13, 14는 원본 그림의 X만 30h 다르다.
; 파괴: AF, BC, DE, HL
objB_init_12:
        call obj_b_init_slot            ; 9731  칸을 0으로 지우고 종류와 Y = F8h를 씀
        ld   a,(g_spawn_param)          ; 9734  배치 목록의 인자
        ld   c,a                        ; 9737
        and  0f0h                       ; 9738
        ld   (ix+005h),a                ; 973A  +05h: X (16픽셀 단위)
        xor  c                          ; 973D  하위 니블만 남김
        ld   (ix+041h),a                ; 973E  +41h: 보상 아이템 번호
        ld   (ix+043h),003h             ; 9741  +43h: 남은 HP
        ld   (ix+00bh),004h             ; 9745  +0Bh: 폭발 생성 재시도 횟수
        ld   (ix+046h),0c0h             ; 9749  +46h: 부품 0(배경 저장)과 1(평소 그림)을 요청
        ld   de,objB_part_rec_9788      ; 974D  부품 0: 뒤의 배경을 저장
        call obj_b_load_part            ; 9750
        ld   de,objB_part_rec_978F      ; 9753  부품 1: 평소 얼굴
        call obj_b_load_next_part       ; 9756
        ld   de,objB_part_rec_9796      ; 9759  부품 2: 발사 직전 얼굴
        call obj_b_load_next_part       ; 975C
        ld   de,objB_part_rec_979D      ; 975F  부품 3: 지형을 타일 0으로 채우기
        call obj_b_load_next_part       ; 9762
        call obj_b_list_terminate       ; 9765  부품 목록 끝 표시
        ld   de,objB_hitbox_rec_97A4    ; 9768  접촉·피격 판정 상자
        call obj_b_load_hitbox          ; 976B
        call obj_b_list_terminate       ; 976E  판정 상자 목록 끝 표시
        ld   a,(ix+000h)                ; 9771  +00h: 종류
        cp   00ch                       ; 9774  종류 12는 기본 그림 그대로
        ret  z                          ; 9776
        ld   a,(ix+02eh)                ; 9777  +2Eh: 부품 1의 원본 X
        add  a,030h                     ; 977A  종류 13, 14는 30h 오른쪽의 그림
        ld   (ix+02eh),a                ; 977C
        ld   a,(ix+036h)                ; 977F  +36h: 부품 2의 원본 X
        add  a,030h                     ; 9782
        ld   (ix+036h),a                ; 9784
        ret                             ; 9787

; ---- objB_part_rec_9788   9788h-978Eh  (파일 05788h, 7바이트)
; 얼굴의 부품 0. {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X} 7바이트, obj_b_load_part가 객체 +20h에 복사한다.
; 방식 2 = 배경 저장. 저장하고 나면 방식 7(배경 복원)로 바뀌어 상태 2에서 배경을 되돌리는 데 쓰인다.
objB_part_rec_9788:
        db 02h,0F0h,00h,10h,10h,40h,60h         ; 9788  배경 저장, dy -10h, 16x16

; ---- objB_part_rec_978F   978Fh-9795h  (파일 0578Fh, 7바이트)
; 얼굴의 부품 1(평소 그림). 7바이트 기록인데 obj_b_load_next_part는 8바이트를 객체 +28h에 복사한다.
; 여덟째 칸(+2Fh)에는 다음 기록의 첫 바이트가 들어간다. 아래 두 기록도 같다.
objB_part_rec_978F:
        db 04h,0F0h,00h,10h,10h,40h,60h         ; 978F  투명 복사, dy -10h, 16x16, 원본 X 60h, Y 40h

; ---- objB_part_rec_9796   9796h-979Ch  (파일 05796h, 7바이트)
; 얼굴의 부품 2(발사 직전 그림). 객체 +30h에 복사된다.
objB_part_rec_9796:
        db 04h,0F0h,00h,10h,10h,40h,50h         ; 9796  투명 복사, dy -10h, 16x16, 원본 X 50h, Y 40h

; ---- objB_part_rec_979D   979Dh-97A3h  (파일 0579Dh, 7바이트)
; 얼굴의 부품 3. 객체 +38h에 복사된다. 방식 0Ch = 그림 대신 지형 링 버퍼를 타일로 채운다(타일 번호 = 원본 Y 칸).
objB_part_rec_979D:
        db 0Ch,0F0h,00h,10h,10h,00h,00h         ; 979D  타일 0으로 채우기, dy -10h, 16x16 (타일 2x2개)

; ---- objB_hitbox_rec_97A4   97A4h-97A9h  (파일 057A4h, 6바이트)
; 얼굴의 판정 상자 기록 6바이트. {표시, dy, dx, 높이, 폭, 판정 대상}. obj_b_load_hitbox가 읽는다.
objB_hitbox_rec_97A4:
        db 80h,0F0h,00h,10h,10h,00h     ; 97A4  dy -10h, 16x16, 플레이어와 탄 모두

; ---- objB_upd_08   97AAh  (파일 057AAh)
; 객체 B 종류 8(뿔 달린 거대한 가면, HP 8)의 매 틱 처리.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표. 거리 때문에 해제되어도 아래 처리를 한 번 더 거친다.
objB_upd_08:
        ld   a,(g_area_start_timer)     ; 97AA  지역 시작 직후 2틱 동안 0이 아님
        or   a                          ; 97AD
        call nz,objB_despawn_if_near_at_start; 97AE  시작 위치 가까이에 있으면 제거
        call objB_flush_pending_parts   ; 97B1  아직 그리지 못한 부품 처리
        ret  c                          ; 97B4  그릴 부품이 있었으면 이번 틱은 끝
        ld   a,(ix+001h)                ; 97B5  +01h: 상태
        call jump_inline_table          ; 97B8  바로 뒤의 주소표로 분기

; ---- b02_jtab_97BB   97BBh-97C0h  (파일 057BBh, 6바이트)
; objB_upd_08의 상태별 주소표. 3항목, 색인 = 상태(+01h).
b02_jtab_97BB:
        dw objB_mask_st0_track_and_fire         ; 97BB  상태 0: 눈으로 쫓으며 발사
        dw objB_mask_st1_break          ; 97BD  상태 1: 부서짐
        dw obj_b_free                   ; 97BF  상태 2: 객체 해제

; ---- objB_despawn_if_near_at_start   97C1h  (파일 057C1h)
; 플레이어와의 거리가 40h 미만이면 가면을 해제한다. 지역 시작 직후 2틱 동안만 불린다. 파괴: AF, BC, DE, HL
objB_despawn_if_near_at_start:
        call obj_b_get_pos_de           ; 97C1  가면의 위치 (D = X, E = Y)
        call player_manhattan_distance  ; 97C4
        cp   040h                       ; 97C7  거리 40h
        ret  nc                         ; 97C9
        jp   obj_b_free                 ; 97CA  객체 B 해제

; ---- objB_mask_st0_track_and_fire   97CDh  (파일 057CDh)
; 가면 상태 0: 피해와 눈동자를 처리하고 타입 2Ah를 3발씩 쏜다. +09h = 공격 단계(0~3), +17h = 원거리 공격 중.
; 거리 60h 안에서는 한 차례(3발)만 쏘고, 60h 밖으로 나가야 단계가 0으로 돌아간다.
objB_mask_st0_track_and_fire:
        call obj_b_mask_take_damage     ; 97CD  HP가 음수가 되면 상태가 1로 바뀜
        call objB_mask_eyes_track       ; 97D0  16틱에 한 번 눈동자 갱신
        call obj_b_mask_player_within_60; 97D3  carry = 거리 60h 미만
        jr   nc,L_97DA                  ; 97D6
        jr   L_9836                     ; 97D8  가까우면 공격 단계를 진행

; 멀리 있을 때: 매 틱 1/32 확률로 공격을 시작한다.
L_97DA:
        ld   a,(ix+017h)                ; 97DA  +17h: 0이 아니면 시작한 공격을 계속
        and  a                          ; 97DD
        jr   nz,L_9836                  ; 97DE
        ld   (ix+009h),000h             ; 97E0  공격 단계 초기화
        call rnd                        ; 97E4
        and  01fh                       ; 97E7  32가지 중 0일 때만 시작
        ld   b,000h                     ; 97E9
        jr   nz,L_97EE                  ; 97EB
        inc  b                          ; 97ED  공격 시작
L_97EE:
        ld   (ix+017h),b                ; 97EE  다음 틱부터 거리와 상관없이 진행
        ret                             ; 97F1

; ---- obj_b_mask_player_within_60   97F2h  (파일 057F2h)
; 플레이어가 가까운지 본다. 출력: carry = 거리(|dx|+|dy|)가 60h 미만. 파괴: A, DE
obj_b_mask_player_within_60:
        call obj_b_get_pos_de           ; 97F2  가면의 위치 (D = X, E = Y)
        call player_manhattan_distance  ; 97F5  A = |dx|+|dy| (넘치면 FFh)
        cp   060h                       ; 97F8
        ret                             ; 97FA

; ---- objB_mask_eyes_track   97FBh  (파일 057FBh)
; 가면의 눈동자 그림을 플레이어 쪽으로 바꾼다. 부품 1의 원본 X: 00h 가운데, 10h 왼쪽, 20h 오른쪽.
; 거리 60h 밖이면 왼쪽이나 오른쪽, 안이면 가운데. 28h보다 가까우면 네 번에 한 번씩은 왼쪽, 오른쪽을 본다.
objB_mask_eyes_track:
        ld   a,(g_play_frame_counter)   ; 97FB  플레이 프레임 카운터
        and  00fh                       ; 97FE
        cp   (ix+040h)                  ; 9800  +40h: 갱신 루프의 남은 칸 수 (칸마다 다른 틱에 처리)
        ret  nz                         ; 9803
        set  7,(ix+028h)                ; 9804  +28h bit7: 부품 1(눈동자)을 다시 그림
        call obj_b_get_pos_de           ; 9808
        call player_manhattan_distance  ; 980B  D = |dx|, E = |dy|, A = 합
        cp   060h                       ; 980E
        jr   c,L_9824                   ; 9810  가까우면 따로 처리
        ld   a,(g_player_x)             ; 9812
        sub  (ix+005h)                  ; 9815  플레이어 X - 가면 X
        jr   c,L_981F                   ; 9818  음수면 플레이어가 왼쪽

; 오른쪽을 보는 그림.
L_981A:
        ld   (ix+02eh),020h             ; 981A  +2Eh: 부품 1의 원본 X
        ret                             ; 981E

; 왼쪽을 보는 그림.
L_981F:
        ld   (ix+02eh),010h             ; 981F  +2Eh: 부품 1의 원본 X
        ret                             ; 9823

; 가까이 있을 때: 기본은 가운데, 거리 28h 미만이면 R 레지스터로 방향을 섞는다.
L_9824:
        ld   (ix+02eh),000h             ; 9824  가운데를 보는 그림
        ld   a,d                        ; 9828  |dx|+|dy| (위에서 60h 미만임을 확인함)
        add  a,e                        ; 9829
        cp   028h                       ; 982A
        ret  nc                         ; 982C  28h 이상이면 가운데 그대로
        ld   a,r                        ; 982D  R 레지스터를 간단한 난수로 씀
        rrca                            ; 982F
        ret  c                          ; 9830  절반은 가운데 그대로
        rrca                            ; 9831
        jr   c,L_981F                   ; 9832  1/4은 왼쪽
        jr   L_981A                     ; 9834  1/4은 오른쪽

; 공격 단계별 처리. objB_mask_st0_track_and_fire에서 온다. 단계 0: 대기 시간을 정한다.
L_9836:
        ld   a,(ix+009h)                ; 9836  +09h: 공격 단계
        dec  a                          ; 9839
        jr   z,L_984C                   ; 983A  단계 1: 대기 중
        dec  a                          ; 983C
        jr   z,L_9858                   ; 983D  단계 2: 발사 중
        ret  p                          ; 983F  단계 3: 발사를 끝냄, 아무것도 안 함
        call rnd                        ; 9840
        and  01fh                       ; 9843  대기 0~1Fh틱 (0이면 256틱이 됨)
        ld   (ix+006h),a                ; 9845  +06h: 타이머
        inc  (ix+009h)                  ; 9848  단계 1로
        ret                             ; 984B

; 단계 1: 대기가 끝나면 31틱짜리 발사 단계로 간다.
L_984C:
        dec  (ix+006h)                  ; 984C  대기 시간 감소
        ret  nz                         ; 984F
        ld   (ix+006h),01fh             ; 9850  발사 단계의 길이
        inc  (ix+009h)                  ; 9854  단계 2로
        ret                             ; 9857

; 단계 2: 타이머가 18h, 10h, 08h일 때 타입 2Ah를 (X+10h, Y-28h)에 하나씩 만든다.
L_9858:
        ld   a,(ix+006h)                ; 9858
        and  007h                       ; 985B  8의 배수인 틱에만 발사
        jr   nz,L_9873                  ; 985D
        ld   c,02ah                     ; 985F  객체 A 타입 2Ah
        call obj_b_get_pos_de           ; 9861
        ld   a,e                        ; 9864
        sub  028h                       ; 9865  가면보다 28h 위
        ld   e,a                        ; 9867
        ld   a,d                        ; 9868
        add  a,010h                     ; 9869  X + 10h: 가면의 가로 가운데
        ld   d,a                        ; 986B
        push ix                         ; 986C  alloc이 IX를 바꾸므로 보관
        call object_a_alloc             ; 986E
        pop  ix                         ; 9871

; 발사 단계의 타이머를 줄이고, 다 되면 단계 3으로 간다.
L_9873:
        dec  (ix+006h)                  ; 9873  0이 되면 발사 끝
        ret  nz                         ; 9876
        inc  (ix+009h)                  ; 9877  단계 3으로
        ld   (ix+017h),000h             ; 987A  원거리 공격 표시 해제: 60h 밖이면 다시 추첨
        ret                             ; 987E

; ---- rnd   987Fh  (파일 0587Fh)
; 의사 난수를 만든다. 출력: A = g_rnd_value(이전 값 XOR 카운터가 가리키는 주소의 바이트). 파괴: F, HL
; 호출: 뱅크 1, 2, 3, 6의 여러 곳.
; 9886h~9889h의 계산 결과는 쓰이지 않는다. H를 50h~5Fh로 제한하려던 ld h,a가 빠진 것으로 보인다(추정).
; 그래서 0000h~FFFFh의 아무 주소나 읽는다.
rnd:
        ld   hl,(g_rnd_counter)         ; 987F  부를 때마다 1 늘어나는 16비트 주소
        inc  hl                         ; 9882
        ld   (g_rnd_counter),hl         ; 9883
        ld   a,h                        ; 9886  여기부터 세 명령의 결과는 버려짐
        and  00fh                       ; 9887
        or   050h                       ; 9889
        ld   a,(g_rnd_value)            ; 988B  바로 앞의 계산을 덮어씀
        xor  (hl)                       ; 988E  카운터를 주소로 삼아 읽은 바이트를 섞음
        ld   (g_rnd_value),a            ; 988F  다음 난수의 바탕값
        ret                             ; 9892

; ---- player_manhattan_distance   9893h  (파일 05893h)
; 점 (D = X, E = Y)와 플레이어의 거리를 |dx|+|dy|로 구한다.
; 출력: A = 거리(넘치면 FFh), D = |dx|, E = |dy|. 파괴: F. 호출: 이 뱅크와 뱅크 1 7830h(적 탄 발사 전 검사).
player_manhattan_distance:
        ld   a,(g_player_x)             ; 9893  플레이어 X 정수부
        sub  d                          ; 9896
        jr   nc,L_989B                  ; 9897  음수가 아니면 그대로
        neg                             ; 9899  절댓값
L_989B:
        ld   d,a                        ; 989B  X 거리
        ld   a,(g_player_y)             ; 989C  플레이어 Y 정수부
        sub  e                          ; 989F
        jr   nc,L_98A4                  ; 98A0
        neg                             ; 98A2  절댓값
L_98A4:
        ld   e,a                        ; 98A4
        add  a,d                        ; 98A5  두 거리의 합
        ret  nc                         ; 98A6
        sbc  a,a                        ; 98A7  carry = 1이므로 A = FFh
        ret                             ; 98A8

; ---- obj_b_mask_take_damage   98A9h  (파일 058A9h)
; 가면의 피해 처리. HP(+43h)에서 피해를 빼고 음수가 되면 다음 상태로 보낸다. 파괴: AF, BC, DE, HL
; obj_b_face_take_damage와 같은 방식이다(접촉한 플레이어 HP - 1, 무기 5의 피해는 8).
obj_b_mask_take_damage:
        ld   de,00101h                  ; 98A9  D, E: 판정 bit0, bit1일 때의 피해 1
        ld   hl,00001h                  ; 98AC  H: 접촉일 때의 피해 0. L은 호출된 쪽이 덮어씀
        ld   a,(ix+055h)                ; 98AF  +55h: 판정 결과
        call objB_touch_damage_player   ; 98B2  A = 피해
        neg                             ; 98B5  HP에서 빼려고 부호를 바꿈
        add  a,(ix+043h)                ; 98B7
        ld   (ix+043h),a                ; 98BA
        ret  p                          ; 98BD  0 이상이면 아직 살아 있음 (HP 8이면 피해 9에서 파괴)
        inc  (ix+001h)                  ; 98BE  상태 1로
        ret                             ; 98C1

; ---- objB_mask_st1_break   98C2h  (파일 058C2h)
; 가면 상태 1: 부서진 그림(부품 2)을 그리게 하고 효과음과 점수를 준다. 다음 틱의 상태 2에서 해제된다.
objB_mask_st1_break:
        set  7,(ix+030h)                ; 98C2  +30h bit7: 부품 2를 그림
        inc  (ix+001h)                  ; 98C6  상태 2로
        ld   a,01ah                     ; 98C9  효과음 1Ah
        call sound_request_filtered     ; 98CB
        ld   hl,00014h                  ; 98CE  점수 14h(20)
        jp   add_score                  ; 98D1

; ---- objB_init_08   98D4h  (파일 058D4h)
; 객체 B 종류 8(거대한 가면) 초기화. 호출: 뱅크 1 객체 B 초기화 표.
; 배치 인자: 상위 니블 = X. 하위 니블은 +41h에 넣지만 가면 코드에는 읽는 곳이 없다. 파괴: AF, BC, DE, HL
objB_init_08:
        call obj_b_init_slot            ; 98D4  칸을 0으로 지우고 종류와 Y = F8h를 씀
        ld   a,(g_spawn_param)          ; 98D7  배치 목록의 인자
        ld   c,a                        ; 98DA
        and  0f0h                       ; 98DB
        ld   (ix+005h),a                ; 98DD  +05h: X (16픽셀 단위)
        xor  c                          ; 98E0
        ld   (ix+041h),a                ; 98E1  +41h: 인자의 하위 니블
        ld   (ix+043h),008h             ; 98E4  +43h: 남은 HP
        ld   (ix+046h),080h             ; 98E8  +46h bit7: 부품 0(가면 전체)을 요청
        ld   de,objB_part_rec_990A      ; 98EC  부품 0: 가면
        call obj_b_load_part            ; 98EF
        ld   de,objB_part_rec_9911      ; 98F2  부품 1: 눈동자
        call obj_b_load_next_part       ; 98F5
        ld   de,objB_part_rec_9918      ; 98F8  부품 2: 부서진 가면
        call obj_b_load_next_part       ; 98FB
        call obj_b_list_terminate       ; 98FE  부품 목록 끝 표시
        ld   de,objB_hitbox_rec_991F    ; 9901  접촉·피격 판정 상자
        call obj_b_load_hitbox          ; 9904
        jp   obj_b_list_terminate       ; 9907  판정 상자 목록 끝 표시

; ---- objB_part_rec_990A   990Ah-9910h  (파일 0590Ah, 7바이트)
; 가면의 부품 0(전체 그림). {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. obj_b_load_part가 객체 +20h에 복사한다.
objB_part_rec_990A:
        db 04h,0CEh,00h,20h,20h,48h,00h         ; 990A  투명 복사, dy -32h, 32x32, 원본 X 00h, Y 48h

; ---- objB_part_rec_9911   9911h-9917h  (파일 05911h, 7바이트)
; 가면의 부품 1(눈동자). 객체 +28h에 복사된다. 원본 X는 objB_mask_eyes_track이 00h, 10h, 20h로 바꾼다.
objB_part_rec_9911:
        db 04h,0D6h,08h,08h,10h,40h,00h         ; 9911  투명 복사, dy -2Ah, dx 8, 폭 16 x 높이 8, 원본 Y 40h

; ---- objB_part_rec_9918   9918h-991Eh  (파일 05918h, 7바이트)
; 가면의 부품 2(부서진 그림). 객체 +30h에 복사된다.
objB_part_rec_9918:
        db 04h,0CEh,00h,20h,20h,48h,20h         ; 9918  투명 복사, dy -32h, 32x32, 원본 X 20h, Y 48h

; ---- objB_hitbox_rec_991F   991Fh-9924h  (파일 0591Fh, 6바이트)
; 가면의 판정 상자 기록 6바이트. {표시, dy, dx, 높이, 폭, 판정 대상}. obj_b_load_hitbox가 읽는다.
objB_hitbox_rec_991F:
        db 80h,0CDh,00h,20h,20h,00h     ; 991F  dy -33h, 32x32, 플레이어와 탄 모두

; ---- objB_upd_10   9925h  (파일 05925h)
; 객체 B 종류 10(숨은 영목 霊木)과 16(마음의 구슬 こころのたま)의 매 틱 처리.
; 같은 아이템을 이미 가졌으면 아무것도 하지 않고, 없으면 아래 objB_upd_11로 이어진다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표.
objB_upd_10:
        ld   a,(ix+041h)                ; 9925  +41h: 아이템 번호 (영목 10h~, 구슬 24h~)
        dec  a                          ; 9928  보유 칸은 아이템 01h부터 시작
        ld   hl,g_item_speed_lv         ; 9929  아이템 보유 칸의 첫 주소
        add  a,a                        ; 992C  칸마다 4바이트
        add  a,a                        ; 992D
        call add_hl_a                   ; 992E
        ld   a,(hl)                     ; 9931  보유 수
        or   a                          ; 9932
        ret  nz                         ; 9933  이미 가졌으면 나오지 않음

; ---- objB_upd_11   9934h  (파일 05934h)
; 객체 B 종류 11(보유 여부를 보지 않는 숨은 아이템)의 매 틱 처리. 한 틱 기다린 뒤 아이템을 놓고 사라진다.
; 입력: IX = 객체 B. 호출: 뱅크 1 enemyB_update의 표. 종류 10, 16도 위에서 이어져 온다.
objB_upd_11:
        call objB_flush_pending_parts   ; 9934  부품이 화면에 들어올 때까지 처리를 미룸
        ret  c                          ; 9937  그릴 부품이 있었으면 이번 틱은 끝
        ld   a,(ix+001h)                ; 9938  +01h: 상태
        dec  a                          ; 993B
        jr   z,L_9942                   ; 993C  상태 1이면 아이템을 놓음
        inc  (ix+001h)                  ; 993E  상태 0: 한 틱 넘김
        ret                             ; 9941

; 아이템을 (X+8, Y-20h)에 놓는다. 이미 상한이면 item_spawn이 대신 점수 표시를 띄운다.
L_9942:
        ld   a,(ix+005h)                ; 9942
        add  a,008h                     ; 9945  가로로 8픽셀 오른쪽
        ld   d,a                        ; 9947
        ld   a,(ix+003h)                ; 9948
        add  a,0e0h                     ; 994B  세로로 20h 위
        ld   e,a                        ; 994D
        ld   a,(ix+041h)                ; 994E  +41h: 아이템 번호
        call item_spawn                 ; 9951
        jp   obj_b_free                 ; 9954  객체 B 해제

; ---- objB_init_16   9957h  (파일 05957h)
; 객체 B 종류 16(숨은 마음의 구슬) 초기화. 아이템 번호 = 24h + 인자의 하위 니블. 호출: 뱅크 1 객체 B 초기화 표.
objB_init_16:
        call objB_init_11               ; 9957  종류 11과 같은 초기화
        ld   a,(ix+041h)                ; 995A
        add  a,024h                     ; 995D  마음의 구슬은 아이템 24h~28h
        ld   (ix+041h),a                ; 995F
        ld   (ix+020h),004h             ; 9962  부품 0의 방식을 4(투명 복사)로: 32x32 그림을 함께 그림
        ret                             ; 9966

; ---- objB_init_10   9967h  (파일 05967h)
; 객체 B 종류 10(숨은 영목) 초기화. 아이템 번호 = 10h + 인자의 하위 니블. 호출: 뱅크 1 객체 B 초기화 표.
objB_init_10:
        call objB_init_11               ; 9967  종류 11과 같은 초기화
        ld   a,(ix+041h)                ; 996A
        add  a,010h                     ; 996D  영목은 아이템 10h부터
        ld   (ix+041h),a                ; 996F
        ld   (ix+020h),004h             ; 9972  부품 0의 방식을 4(투명 복사)로: 32x32 그림을 함께 그림
        ret                             ; 9976

; ---- objB_init_11   9977h  (파일 05977h)
; 객체 B 종류 11(숨은 아이템) 초기화. 호출: 뱅크 1 객체 B 초기화 표, 위의 종류 10과 16.
; 배치 인자: 상위 니블 = X, 하위 니블 = 아이템 번호. 파괴: AF, BC, DE, HL
objB_init_11:
        call obj_b_init_slot            ; 9977  칸을 0으로 지우고 종류와 Y = F8h를 씀
        ld   a,(g_spawn_param)          ; 997A  배치 목록의 인자
        ld   c,a                        ; 997D
        and  0f0h                       ; 997E
        ld   (ix+005h),a                ; 9980  +05h: X (16픽셀 단위)
        xor  c                          ; 9983
        ld   (ix+041h),a                ; 9984  +41h: 아이템 번호
        ld   (ix+046h),080h             ; 9987  +46h bit7: 부품 0이 화면에 들어오기를 기다리게 함
        ld   de,objB_part_rec_9994      ; 998B
        call obj_b_load_part            ; 998E
        jp   obj_b_list_terminate       ; 9991  부품 목록 끝 표시

; ---- objB_part_rec_9994   9994h-999Ah  (파일 05994h, 7바이트)
; 숨은 아이템의 부품 0. {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. obj_b_load_part가 객체 +20h에 복사한다.
; 방식 0은 아무것도 그리지 않는다(종류 11). 종류 10, 16은 초기화에서 방식을 4로 바꿔 이 그림을 그린다.
objB_part_rec_9994:
        db 00h,0E0h,0FCh,20h,20h,50h,0E0h       ; 9994  dy -20h, dx -4, 32x32, 원본 X E0h, Y 50h

; ---- objA_init_01   999Bh  (파일 0599Bh)
; 객체 A 타입 01h(날개 달린 작은 괴물, 지그재그 비행) 초기화. 스테이지 1에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 파괴: AF, BC, DE, HL
; 랭크에 따라 속도와 가속도 묶음 셋 중 하나를 쓴다. 한 번의 선회(10틱)로 정확히 90도 돌도록 짝이 맞춰져 있다.
objA_init_01:
        ld   hl,objA01_box              ; 999B  판정 상자
        call obj_set_hitbox             ; 999E
        ld   a,(g_rank)                 ; 99A1  난이도 랭크 0~15
        ld   hl,objA01_param_0          ; 99A4  랭크 0~4
        cp   005h                       ; 99A7
        jr   c,L_99B5                   ; 99A9
        ld   hl,objA01_param_1          ; 99AB  랭크 5~9
        cp   00ah                       ; 99AE
        jr   c,L_99B5                   ; 99B0
        ld   hl,objA01_param_2          ; 99B2  랭크 10 이상
L_99B5:
        call obj_load_motion_template   ; 99B5  +07h~+11h에 속도, 가속도, 모양, 타이머를 넣음
        bit  7,(ix+005h)                ; 99B8  X의 bit7: 화면 오른쪽 절반에서 나왔는가
        ld   a,000h                     ; 99BC  ld는 Z를 바꾸지 않음
        jr   z,L_99C1                   ; 99BE
        inc  a                          ; 99C0
L_99C1:
        ld   (ix+018h),a                ; 99C1  +18h: 1이면 좌우를 뒤집은 경로
        ld   (ix+060h),000h             ; 99C4  +60h: 애니메이션 카운터
        ld   b,030h                     ; 99C8  사격 간격의 기본값
        jp   fire_timer_reload          ; 99CA  +61h에 첫 사격까지의 시간을 넣고 돌아감

; ---- objA01_param_0   99CDh-99D7h  (파일 059CDh, 11바이트)
; 타입 01h의 움직임 템플릿(랭크 0~4). 11바이트를 obj_load_motion_template이 객체 +07h~+11h에 복사한다.
; 형식: {vy 워드, vx 워드, 가속 사용, ay 워드, ax 워드, 모양 번호, 타이머}. 속도와 가속도는 8.8 고정소수점.
objA01_param_0:
        db 52h,03h,00h,00h,00h,0ABh,0FFh,55h,00h,01h,10h    ; 99CD  vy 0352h, vx 0, ay -55h, ax +55h, 모양 1, 직진 10h틱

; ---- objA01_param_1   99D8h-99E2h  (파일 059D8h, 11바이트)
; 타입 01h의 움직임 템플릿(랭크 5~9). 형식은 objA01_param_0과 같다.
objA01_param_1:
        db 6Ah,04h,00h,00h,00h,8Fh,0FFh,71h,00h,01h,0Ch     ; 99D8  vy 046Ah, vx 0, ay -71h, ax +71h, 모양 1, 직진 0Ch틱

; ---- objA01_param_2   99E3h-99EDh  (파일 059E3h, 11바이트)
; 타입 01h의 움직임 템플릿(랭크 10 이상). 형식은 objA01_param_0과 같다.
objA01_param_2:
        db 8Ch,05h,00h,00h,00h,72h,0FFh,8Eh,00h,01h,0Ah     ; 99E3  vy 058Ch, vx 0, ay -8Eh, ax +8Eh, 모양 1, 직진 0Ah틱

; ---- objA01_box   99EEh-99F1h  (파일 059EEh, 4바이트)
; 타입 01h의 판정 상자 4바이트 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 +70h에 복사하고 +74h를 0으로 둔다.
objA01_box:
        db 0EDh,0F5h,18h,15h            ; 99EE  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA_upd_01   99F2h  (파일 059F2h)
; 타입 01h의 매 틱 처리. 직진과 90도 선회를 번갈아 하며 13단계의 정해진 경로를 난다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표. 랭크 5 이상일 때만 탄을 쏜다.
objA_upd_01:
        call obj_a01_animate_shape      ; 99F2  날갯짓
        ld   a,(g_rank)                 ; 99F5
        cp   005h                       ; 99F8  랭크 5 미만이면 carry
        ld   b,030h                     ; 99FA  사격 간격의 기본값. ld는 carry를 바꾸지 않음
        call nc,fire_timer_tick         ; 99FC  랭크 5 이상: 사격 타이머 진행
        ld   a,(ix+001h)                ; 99FF  +01h: 경로 단계 0~12
        call jump_inline_table          ; 9A02  바로 뒤의 주소표로 분기

; ---- b02_jtab_9A05   9A05h-9A1Eh  (파일 05A05h, 26바이트)
; objA_upd_01의 단계별 주소표. 13항목, 색인 = 상태(+01h) 0~12. 홀수 단계는 선회 중, 짝수 단계는 직진 중이다.
b02_jtab_9A05:
        dw objA01_st0_straight_end      ; 9A05  단계 0: 첫 직진
        dw objA01_turn_end_go_straight          ; 9A07  단계 1: 선회, 끝나면 짧은 직진
        dw objA01_straight_end_turn_neg_xy      ; 9A09  단계 2: 직진, 끝나면 반대로 선회
        dw objA01_turn_end_go_straight_long     ; 9A0B  단계 3: 선회, 끝나면 긴 직진
        dw objA01_straight_end_turn_neg_xy      ; 9A0D  단계 4: 직진, 끝나면 반대로 선회
        dw objA01_turn_end_go_straight          ; 9A0F  단계 5: 선회, 끝나면 짧은 직진
        dw objA01_st6_turn_neg_x        ; 9A11  단계 6: 직진, 끝나면 X 가속만 뒤집어 선회
        dw objA01_turn_end_go_straight_long     ; 9A13  단계 7: 선회, 끝나면 긴 직진
        dw objA01_straight_end_turn_neg_xy      ; 9A15  [8]
        dw objA01_turn_end_go_straight          ; 9A17  [9]
        dw objA01_straight_end_turn_neg_xy      ; 9A19  [10]
        dw objA01_turn_end_go_straight_long     ; 9A1B  [11]
        dw objA01_st12_fly_off          ; 9A1D  [12]

; ---- objA01_st0_straight_end   9A1Fh  (파일 05A1Fh)
; 단계 0: 아래로 직진하다가 첫 선회를 시작한다. 왼쪽에서 나왔으면 오른쪽으로, 오른쪽에서 나왔으면 왼쪽으로 돈다.
objA01_st0_straight_end:
        dec  (ix+011h)                  ; 9A1F  +11h: 단계 타이머
        ret  nz                         ; 9A22
        inc  (ix+001h)                  ; 9A23
        ld   (ix+00bh),001h             ; 9A26  +0Bh bit0: 가속 켬 = 선회 시작
        ld   (ix+011h),00ah             ; 9A2A  선회는 10틱
        bit  0,(ix+018h)                ; 9A2E  오른쪽 절반에서 나왔는가
        ret  z                          ; 9A32
        jp   neg_ax                     ; 9A33  그렇다면 X 가속도를 왼쪽으로 뒤집음

; ---- objA01_turn_end_go_straight   9A36h  (파일 05A36h)
; 단계 1, 5, 9: 선회가 끝나면 가속을 끄고 짧게 직진한다. 직진 시간은 랭크가 높을수록 짧다.
objA01_turn_end_go_straight:
        dec  (ix+011h)                  ; 9A36  선회 남은 틱
        ret  nz                         ; 9A39
        inc  (ix+001h)                  ; 9A3A
        ld   (ix+00bh),000h             ; 9A3D  가속 끔: 그때의 속도로 직진
        ld   a,(g_rank)                 ; 9A41
        ld   b,008h                     ; 9A44  랭크 0~4: 8틱
        cp   005h                       ; 9A46
        jr   c,L_9A52                   ; 9A48
        ld   b,004h                     ; 9A4A  랭크 5~9: 4틱
        cp   00ah                       ; 9A4C
        jr   c,L_9A52                   ; 9A4E
        ld   b,002h                     ; 9A50  랭크 10 이상: 2틱
L_9A52:
        ld   (ix+011h),b                ; 9A52  직진 시간
        ret                             ; 9A55

; ---- objA01_straight_end_turn_neg_xy   9A56h  (파일 05A56h)
; 단계 2, 4, 8, 10: 직진이 끝나면 가속도의 Y와 X를 모두 뒤집어 다음 선회를 시작한다.
objA01_straight_end_turn_neg_xy:
        dec  (ix+011h)                  ; 9A56  직진 남은 틱
        ret  nz                         ; 9A59
        inc  (ix+001h)                  ; 9A5A
        ld   (ix+00bh),001h             ; 9A5D  가속 켬 = 선회 시작
        ld   (ix+011h),00ah             ; 9A61  선회는 10틱
        call neg_ay                     ; 9A65  Y 가속도 부호 반전
        jp   neg_ax                     ; 9A68  X 가속도 부호 반전

; ---- objA01_turn_end_go_straight_long   9A6Bh  (파일 05A6Bh)
; 단계 3, 7, 11: 선회가 끝나면 가속을 끄고 조금 더 길게 직진한다.
objA01_turn_end_go_straight_long:
        dec  (ix+011h)                  ; 9A6B  선회 남은 틱
        ret  nz                         ; 9A6E
        inc  (ix+001h)                  ; 9A6F
        ld   (ix+00bh),000h             ; 9A72  가속 끔
        ld   a,(g_rank)                 ; 9A76
        ld   b,00ch                     ; 9A79  랭크 0~4: 12틱
        cp   005h                       ; 9A7B
        jr   c,L_9A87                   ; 9A7D
        ld   b,008h                     ; 9A7F  랭크 5~9: 8틱
        cp   00ah                       ; 9A81
        jr   c,L_9A87                   ; 9A83
        ld   b,006h                     ; 9A85  랭크 10 이상: 6틱
L_9A87:
        ld   (ix+011h),b                ; 9A87  직진 시간
        ret                             ; 9A8A

; ---- objA01_st6_turn_neg_x   9A8Bh  (파일 05A8Bh)
; 단계 6: X 가속도만 뒤집어 선회한다. 여기서부터 경로의 좌우 방향이 바뀐다.
objA01_st6_turn_neg_x:
        dec  (ix+011h)                  ; 9A8B  직진 남은 틱
        ret  nz                         ; 9A8E
        inc  (ix+001h)                  ; 9A8F
        ld   (ix+00bh),001h             ; 9A92  가속 켬 = 선회 시작
        ld   (ix+011h),00ah             ; 9A96  선회는 10틱
        jp   neg_ax                     ; 9A9A  X 가속도만 부호 반전

; ---- objA01_st12_fly_off   9A9Dh  (파일 05A9Dh)
; 단계 12: 아무것도 하지 않는다. 마지막 속도로 화면 밖까지 날아가면 공통 처리가 해제한다.
objA01_st12_fly_off:
        ret                             ; 9A9D  상태도 타이머도 바꾸지 않음

; ---- obj_a01_animate_shape   9A9Eh  (파일 05A9Eh)
; 타입 01h의 날갯짓. 4틱마다 모양을 1 → 2 → 3 → 4 차례로 바꾼다. 파괴: AF, HL
obj_a01_animate_shape:
        ld   hl,tbl_objA01_anim         ; 9A9E
        inc  (ix+060h)                  ; 9AA1  +60h: 애니메이션 카운터
        ld   a,(ix+060h)                ; 9AA4
        rra                             ; 9AA7  두 번 회전하고 하위 2비트만 남겨 카운터/4를 구함
        rra                             ; 9AA8
        and  003h                       ; 9AA9  표 색인 0~3
        call add_hl_a                   ; 9AAB
        ld   a,(hl)                     ; 9AAE
        ld   (ix+010h),a                ; 9AAF  +10h: 모양 번호 (bit7 = 0이라 다시 적용됨)
        ret                             ; 9AB2

; ---- tbl_objA01_anim   9AB3h-9AB6h  (파일 05AB3h, 4바이트)
; 타입 01h의 모양 번호 4개. obj_a01_animate_shape이 (카운터/4) & 3으로 읽는다.
tbl_objA01_anim:
        db 01h,02h,03h,04h              ; 9AB3  모양 1, 2, 3, 4

; ---- formation01_init_8_slots   9AB7h  (파일 05AB7h)
; 편대 종류 1: 편대 슬롯 8개에 타입 02h를 한 마리씩, 표에 정한 자리로 예약한다.
; 입력: IX = 첫 빈 슬롯. 빈 슬롯이 모자라면 거기서 멈춘다. 파괴: AF, BC, DE, HL, IX
; 호출: 뱅크 1 formation_init_table. 인자(+06h)는 첫 슬롯에만 들어가고 나머지에는 예전 값이 남는다.
formation01_init_8_slots:
        ld   b,008h                     ; 9AB7  B = 8부터 1까지: 위치 표의 색인
L_9AB9:
        push bc                         ; 9AB9
        call formation01_init_slot      ; 9ABA  이 슬롯에 템플릿과 좌표를 넣음
        call formation_find_free_slot   ; 9ABD  HL = 다음 빈 슬롯
        pop  bc                         ; 9AC0
        ret  nz                         ; 9AC1  빈 슬롯이 없으면 끝. pop은 Z를 바꾸지 않음
        push hl                         ; 9AC2  다음 슬롯을 IX로
        pop  ix                         ; 9AC3
        djnz L_9AB9                     ; 9AC5
        ret                             ; 9AC7

; ---- formation01_init_slot   9AC8h  (파일 05AC8h)
; 편대 슬롯 하나를 채운다. 입력: IX = 편대 슬롯, B = 위치 표 색인(1~8). 파괴: AF, BC, DE, HL
; 이름과 달리 대상은 객체 A가 아니라 편대 슬롯(D500h~)이다. +05h = X = 상위 니블*16, +04h = Y = 하위 니블*16.
formation01_init_slot:
        ld   a,b                        ; 9AC8  copy6_to_ix는 A를 바꾸지 않아 색인이 보존됨
        ld   hl,formation01_template    ; 9AC9
        call copy6_to_ix                ; 9ACC  +00h~+05h: 남은 수, 타이머, 간격, 타입, Y, X
        ld   hl,tbl_formation01_x       ; 9ACF
        call add_hl_a                   ; 9AD2
        ld   a,(hl)                     ; 9AD5  한 바이트에 묶은 X와 Y
        ld   b,a                        ; 9AD6
        and  0f0h                       ; 9AD7  상위 니블*16
        ld   (ix+005h),a                ; 9AD9  +05h: 나올 때의 X
        sla  b                          ; 9ADC  네 번 밀어 하위 니블*16
        sla  b                          ; 9ADE
        sla  b                          ; 9AE0
        sla  b                          ; 9AE2
        ld   (ix+004h),b                ; 9AE4  +04h: 나올 때의 Y
        ret                             ; 9AE7

; ---- formation01_template   9AE8h-9AECh  (파일 05AE8h, 5바이트)
; 편대 종류 1의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix는 6바이트를 복사한다.
; 여섯째 바이트(X)는 다음 표의 첫 바이트를 함께 쓴다. 좌표는 곧 덮어쓰므로 값은 상관없다.
formation01_template:
        db 01h,01h,80h,02h,00h          ; 9AE8  1마리, 1틱 뒤, 간격 80h, 타입 02h, Y 0

; ---- tbl_formation01_x   9AEDh-9AF5h  (파일 05AEDh, 9바이트)
; 편대 종류 1의 위치 표. 상위 니블 = X/16, 하위 니블 = Y/16. 색인 1~8을 쓰고 0번은 앞 템플릿의 X를 겸한다.
tbl_formation01_x:
        db 00h,82h,0E6h,8Dh,26h,0E2h,0EDh,2Dh,22h           ; 9AED  차례로 (X,Y)/16 = 8,2  E,6  8,D  2,6  E,2  E,D  2,D  2,2

; ---- objA_init_02   9AF6h  (파일 05AF6h)
; 객체 A 타입 02h(괴물 얼굴) 초기화. 점멸하며 나타나 플레이어에게 돌진한다. 스테이지 2, 3, 4, 6에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 가까워서 해제되어도 돌아가지 않고 나머지를 끝까지 실행한다.
objA_init_02:
        ld   bc,02020h                  ; 9AF6  Y 거리와 X 거리의 한계 20h
        call free_if_within_bc          ; 9AF9  플레이어 바로 옆이면 해제
        ld   hl,objA02_box              ; 9AFC  판정 상자
        call obj_set_hitbox             ; 9AFF
        ld   (ix+006h),000h             ; 9B02  +06h: 속도 사용 끔 (제자리)
        ld   (ix+010h),005h             ; 9B06  +10h: 모양 5
        ld   (ix+011h),03ch             ; 9B0A  +11h: 60틱 동안 점멸
        ld   (ix+074h),003h             ; 9B0E  +74h: 3 = 판정 없음 (나타나는 동안)
        ret                             ; 9B12

; ---- objA02_box   9B13h-9B16h  (파일 05B13h, 4바이트)
; 타입 02h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
objA02_box:
        db 0EDh,0F5h,18h,15h            ; 9B13  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA_upd_02   9B17h  (파일 05B17h)
; 타입 02h의 매 틱 처리. 상태 0 점멸 → 1 돌진 → 2 목표를 지난 뒤 16틱 후 사라짐.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표. 탄은 쏘지 않는다.
objA_upd_02:
        ld   a,(ix+001h)                ; 9B17  +01h: 상태
        dec  a                          ; 9B1A
        jr   z,L_9B44                   ; 9B1B  상태 1
        jp   p,L_9B58                   ; 9B1D  상태 2
        call appear_blink_tick          ; 9B20  상태 0: 점멸. 끝나면 Z
        ret  nz                         ; 9B23
        inc  (ix+001h)                  ; 9B24
        ld   (ix+006h),001h             ; 9B27  +06h: 속도 사용 켬
        ld   a,(g_player_y)             ; 9B2B  이 순간의 플레이어 위치를 목표로 기억
        ld   (ix+017h),a                ; 9B2E  +17h: 목표 Y
        ld   a,(g_player_x)             ; 9B31
        ld   (ix+018h),a                ; 9B34  +18h: 목표 X
        ld   (ix+074h),000h             ; 9B37  +74h: 0 = 플레이어와 탄 모두 판정
        ld   a,(g_rank)                 ; 9B3B
        add  a,a                        ; 9B3E  랭크 * 2
        add  a,080h                     ; 9B3F  호출된 쪽이 랭크를 한 번 더 더해 실제 속도는 80h + 3*랭크
        jp   aim_velocity_at_player     ; 9B41  플레이어 방향으로 속도를 정함

; 상태 1: 기억한 목표의 Y, X 20h 안쪽에 들어오면 사라질 준비를 한다. 속도는 그대로다.
L_9B44:
        call abs_dy_snapshot            ; 9B44  목표와의 Y 거리
        cp   020h                       ; 9B47
        ret  nc                         ; 9B49
        call abs_dx_snapshot            ; 9B4A  목표와의 X 거리
        cp   020h                       ; 9B4D
        ret  nc                         ; 9B4F
        inc  (ix+001h)                  ; 9B50  상태 2로
        ld   (ix+011h),010h             ; 9B53  16틱 더 날아감
        ret                             ; 9B57

; 상태 2: 남은 시간이 끝나면 해제한다.
L_9B58:
        dec  (ix+011h)                  ; 9B58  남은 틱 감소
        ret  nz                         ; 9B5B
        jp   obj_free                   ; 9B5C  객체와 스프라이트 항목 해제

; ---- abs_dy_snapshot   9B5Fh  (파일 05B5Fh)
; 기억한 목표와의 Y 거리. 입력: IX. 출력: A = |(+17h) - Y|. 파괴: F
abs_dy_snapshot:
        ld   a,(ix+017h)                ; 9B5F  +17h: 목표 Y
        sub  (ix+003h)                  ; 9B62
        ret  nc                         ; 9B65  음수가 아니면 그대로
        neg                             ; 9B66  절댓값
        ret                             ; 9B68

; ---- abs_dx_snapshot   9B69h  (파일 05B69h)
; 기억한 목표와의 X 거리. 입력: IX. 출력: A = |(+18h) - X|. 파괴: F
abs_dx_snapshot:
        ld   a,(ix+018h)                ; 9B69  +18h: 목표 X
        sub  (ix+005h)                  ; 9B6C
        ret  nc                         ; 9B6F  음수가 아니면 그대로
        neg                             ; 9B70  절댓값
        ret                             ; 9B72

; ---- formation02_init   9B73h  (파일 05B73h)
; 편대 종류 2(타입 03h 한 마리) 초기화. X는 배치 인자의 상위 니블에서 온다. 호출: 뱅크 1 formation_init_table.
formation02_init:
        ld   hl,formation02_template    ; 9B73  슬롯 템플릿
        jp   formation_init_common      ; 9B76  인자를 X와 드롭 번호로 나눔

; ---- formation02_template   9B79h-9B7Eh  (파일 05B79h, 6바이트)
; 편대 종류 2의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
formation02_template:
        db 01h,01h,01h,03h,00h,00h      ; 9B79  1마리, 1틱 뒤, 타입 03h, Y 0

; ---- spawn_objA03_beside_player   9B7Fh  (파일 05B7Fh)
; 플레이어 가까이에 곧바로 나타나는 타입 03h를 만든다. 호출하는 코드를 찾지 못함.
; 위치: 플레이어보다 40h 위, 화면 안쪽으로 20h 옆. 파괴: AF, BC, DE, HL, IX
spawn_objA03_beside_player:
        ld   a,001h                     ; 9B7F  숨어 있는 시간을 1틱으로 줄이라는 표시
        ld   (g_type03_quick),a         ; 9B81
        ld   a,(g_player_y)             ; 9B84
        add  a,0c0h                     ; 9B87  플레이어보다 40h 위
        ld   e,a                        ; 9B89
        ld   a,(g_player_x)             ; 9B8A
        cp   080h                       ; 9B8D  화면 왼쪽 절반이면 carry
        ld   b,020h                     ; 9B8F  왼쪽 절반: 오른쪽으로 20h
        jr   c,L_9B95                   ; 9B91
        ld   b,0e0h                     ; 9B93  오른쪽 절반: 왼쪽으로 20h
L_9B95:
        add  a,b                        ; 9B95
        ld   d,a                        ; 9B96
        ld   c,003h                     ; 9B97  객체 A 타입 03h
        jp   object_a_alloc             ; 9B99

; ---- objA_init_03   9B9Ch  (파일 05B9Ch)
; 객체 A 타입 03h(뿔 난 머리) 초기화. 제자리에 숨어 있다 나타나 3발을 쏜다. 스테이지 1, 6에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 가까워서 해제되어도 나머지를 끝까지 실행한다.
objA_init_03:
        ld   bc,02020h                  ; 9B9C  Y 거리와 X 거리의 한계 20h
        call free_if_within_bc          ; 9B9F  플레이어 바로 옆이면 해제
        ld   hl,objA03_box              ; 9BA2  판정 상자
        call obj_set_hitbox             ; 9BA5
        xor  a                          ; 9BA8
        ld   (ix+006h),a                ; 9BA9  +06h: 속도 사용 끔
        ld   (ix+014h),a                ; 9BAC  +14h: 0 = 보이지 않음
        ld   (ix+010h),006h             ; 9BAF  +10h: 모양 6
        ld   a,r                        ; 9BB3  R 레지스터를 간단한 난수로 씀
        and  01fh                       ; 9BB5
        add  a,010h                     ; 9BB7
        ld   (ix+011h),a                ; 9BB9  +11h: 숨어 있는 시간 10h~2Fh틱
        ld   (ix+074h),003h             ; 9BBC  +74h: 3 = 판정 없음
        ld   a,(g_type03_quick)         ; 9BC0  바로 나타나라는 표시 (1을 쓰는 9B7Fh의 호출자를 찾지 못함)
        and  a                          ; 9BC3
        ret  z                          ; 9BC4
        xor  a                          ; 9BC5
        ld   (g_type03_quick),a         ; 9BC6  표시는 한 번만 씀
        ld   (ix+011h),001h             ; 9BC9  1틱 뒤에 나타나기 시작
        ret                             ; 9BCD

; ---- objA03_box   9BCEh-9BD1h  (파일 05BCEh, 4바이트)
; 타입 03h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
objA03_box:
        db 0EDh,0F5h,18h,15h            ; 9BCE  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA_upd_03   9BD2h  (파일 05BD2h)
; 타입 03h의 매 틱 처리. 상태 0 숨음 → 1 점멸 → 2 사격(3발) → 0을 되풀이한다. 지형과 함께 움직인다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
objA_upd_03:
        call scroll_follow_y            ; 9BD2  스크롤만큼 Y를 더함
        ld   a,(ix+001h)                ; 9BD5  +01h: 상태
        dec  a                          ; 9BD8
        jr   z,L_9BEA                   ; 9BD9  상태 1
        dec  a                          ; 9BDB
        jr   z,L_9BFA                   ; 9BDC  상태 2
        dec  (ix+011h)                  ; 9BDE  상태 0: 숨어 있는 시간 감소
        ret  nz                         ; 9BE1
        ld   (ix+011h),010h             ; 9BE2  16틱 동안 점멸
        inc  (ix+001h)                  ; 9BE6  상태 1로
        ret                             ; 9BE9

; 상태 1: 점멸이 끝나면 모습을 드러내고 맞을 수 있게 된다.
L_9BEA:
        call appear_blink_tick          ; 9BEA  끝나면 Z이고 +14h = 1(보임)
        ret  nz                         ; 9BED
        inc  (ix+001h)                  ; 9BEE  상태 2로
        ld   (ix+074h),000h             ; 9BF1  +74h: 0 = 플레이어와 탄 모두 판정
        ld   (ix+011h),01fh             ; 9BF5  사격 단계의 길이
        ret                             ; 9BF9

; 상태 2: 타이머가 18h, 10h, 08h일 때 한 발씩 쏜다.
L_9BFA:
        ld   a,(ix+011h)                ; 9BFA
        and  007h                       ; 9BFD  8의 배수인 틱에만 발사
        jr   nz,L_9C08                  ; 9BFF
        ld   (ix+010h),007h             ; 9C01  +10h: 모양 7 (사격)
        call enemy_fire_at_obj          ; 9C05  플레이어를 겨냥해 발사. 아주 가까우면 쏘지 않음

; 사격 단계가 끝나면 다시 숨는다.
L_9C08:
        dec  (ix+011h)                  ; 9C08  남은 틱 감소
        ret  nz                         ; 9C0B
        xor  a                          ; 9C0C
        ld   (ix+001h),a                ; 9C0D  상태 0으로
        ld   (ix+010h),006h             ; 9C10  모양 6
        ld   (ix+011h),018h             ; 9C14  다음에는 18h틱 동안 숨음
        ld   (ix+014h),a                ; 9C18  +14h: 0 = 보이지 않음
        ld   (ix+074h),003h             ; 9C1B  +74h: 3 = 판정 없음
        ret                             ; 9C1F

; ---- formation03_init_at_player_x   9C20h  (파일 05C20h)
; 편대 종류 3(타입 04h 한 마리) 초기화. X를 플레이어의 X로 한다. 입력: IX = 편대 슬롯. 파괴: AF, BC, DE, HL
; 호출: 뱅크 1 formation_init_table, 뱅크 3 AA59h(편대 종류 14).
formation03_init_at_player_x:
        ld   hl,formation03_template    ; 9C20  슬롯 템플릿
        call copy6_to_ix                ; 9C23
        ld   a,(g_player_x)             ; 9C26  플레이어 X 정수부
        ld   (ix+005h),a                ; 9C29  +05h: 나올 때의 X
        ret                             ; 9C2C

; ---- formation03_template   9C2Dh-9C32h  (파일 05C2Dh, 6바이트)
; 편대 종류 3의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
formation03_template:
        db 01h,01h,00h,04h,00h,00h      ; 9C2D  1마리, 1틱 뒤, 타입 04h, Y 0

; ---- objA_init_04   9C33h  (파일 05C33h)
; 객체 A 타입 04h(붉은 뿔 악마, HP 10) 초기화. 내려와 좌우로 왕복하며 타입 05h를 떨어뜨리고 급강하한다.
; 스테이지 1, 2에 나온다. 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
objA_init_04:
        call free_if_near_after_column_change; 9C33  열이 바뀐 직후 가까이 나왔으면 해제
        ld   hl,objA04_box              ; 9C36  판정 상자
        call obj_set_hitbox             ; 9C39
        ld   (ix+015h),009h             ; 9C3C  +15h: 쓰러뜨리면 아이템 09h(컨티뉴 때 장비 보존)
        ld   hl,objA04_param            ; 9C40  움직임 템플릿
        jp   obj_load_motion_template   ; 9C43

; ---- objA04_param   9C46h-9C50h  (파일 05C46h, 11바이트)
; 타입 04h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
objA04_param:
        db 00h,02h,00h,00h,00h,00h,00h,00h,00h,08h,20h      ; 9C46  vy 0200h(아래로 2픽셀), 모양 8, 20h틱 동안 하강

; ---- objA04_box   9C51h-9C54h  (파일 05C51h, 4바이트)
; 타입 04h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. 다른 적보다 세로로 길다.
objA04_box:
        db 0DDh,0F5h,28h,15h            ; 9C51  dy -23h, dx -0Bh, 크기 28h x 15h

; ---- objA_upd_04   9C55h  (파일 05C55h)
; 타입 04h의 매 틱 처리. 상태 0 하강 → 1 좌우 왕복과 투하 → 2 급강하.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
objA_upd_04:
        call hit_sound                  ; 9C55  맞았으면 효과음 10h
        ld   a,(ix+001h)                ; 9C58  +01h: 상태
        dec  a                          ; 9C5B
        jr   z,L_9C88                   ; 9C5C  상태 1
        jp   p,L_9CEC                   ; 9C5E  상태 2
        ld   bc,00808h                  ; 9C61  모양 8, 9를 8틱마다 번갈아 표시
        call anim_two_frames            ; 9C64
        dec  (ix+011h)                  ; 9C67  상태 0: 하강 남은 틱
        ret  nz                         ; 9C6A
        inc  (ix+001h)                  ; 9C6B  상태 1로
        ld   (ix+011h),078h             ; 9C6E  왕복 시간 78h (두 틱에 1씩 줄어 240틱)
        ld   (ix+017h),00ch             ; 9C72  +17h: 투하 간격 0Ch (24틱)
        ld   de,00000h                  ; 9C76  D = 0을 +18h에도 쓴다
        ld   (ix+018h),d                ; 9C79  +18h: 1이면 급강하할 때를 기다림
        call set_vy                     ; 9C7C  하강을 멈춤
        ld   de,00200h                  ; 9C7F  오른쪽으로 2픽셀씩
        call set_vx                     ; 9C82
        jp   obj_a_bounce_vx_on_wall    ; 9C85  벽이 막고 있으면 왼쪽으로

; 상태 1: 벽이나 화면 가장자리에서 방향을 바꾸며 왕복한다. X 28h~D7h 사이를 오간다.
L_9C88:
        ld   bc,00808h                  ; 9C88  모양 8, 9를 8틱마다 번갈아 표시
        call anim_two_frames            ; 9C8B
        call obj_a_bounce_vx_on_wall    ; 9C8E  벽에 닿으면 반대로
        ld   bc,0d828h                  ; 9C91  오른쪽 한계 D8h, 왼쪽 한계 28h
        ld   de,00200h                  ; 9C94  왼쪽 끝에서는 +2픽셀, 오른쪽 끝에서는 -2픽셀
        call bounce_x_between           ; 9C97
        ld   d,(ix+005h)                ; 9C9A
        ld   a,0f0h                     ; 9C9D  Y - 10h: 몸통 가운데쯤
        add  a,(ix+003h)                ; 9C9F
        ld   e,a                        ; 9CA2
        call terrain_solid_at           ; 9CA3  carry = 막힌 지형
        jr   nc,L_9CAF                  ; 9CA6
        call scroll_follow_y            ; 9CA8  지형 안에 있으면 배경과 함께 내려감
        ld   (ix+018h),001h             ; 9CAB  남은 왕복 시간과 상관없이 급강하 대기로

; 아직 투하하는 중이면 타이머를 진행한다.
L_9CAF:
        ld   a,(ix+018h)                ; 9CAF  +18h: 1 = 급강하 대기
        dec  a                          ; 9CB2
        jr   z,L_9CD7                   ; 9CB3
        ld   a,(g_play_frame_counter)   ; 9CB5
        and  001h                       ; 9CB8  두 틱에 한 번만 진행
        ret  z                          ; 9CBA
        dec  (ix+011h)                  ; 9CBB  +11h: 왕복 남은 시간
        jr   z,L_9CD3                   ; 9CBE
        dec  (ix+017h)                  ; 9CC0  +17h: 다음 투하까지
        ret  nz                         ; 9CC3
        ld   (ix+017h),00ch             ; 9CC4  투하 간격 0Ch (24틱)
        ld   c,005h                     ; 9CC8  객체 A 타입 05h
        ld   d,(ix+005h)                ; 9CCA  자기 위치에 만듦
        ld   e,(ix+003h)                ; 9CCD
        jp   object_a_alloc             ; 9CD0

; 왕복 시간이 끝나면 급강하 대기로 바꾼다. 좌우 왕복은 계속한다.
L_9CD3:
        inc  (ix+018h)                  ; 9CD3  +18h: 0에서 1로
        ret                             ; 9CD6

; 플레이어와 X가 거의 같아지면 곧장 아래로 떨어진다.
L_9CD7:
        call abs_dx_player              ; 9CD7
        cp   002h                       ; 9CDA  X 차이 2 미만
        ret  nc                         ; 9CDC
        inc  (ix+001h)                  ; 9CDD  상태 2로
        ld   de,00500h                  ; 9CE0  아래로 5픽셀씩
        call set_vy                     ; 9CE3
        ld   de,00000h                  ; 9CE6  좌우 이동 없음
        jp   set_vx                     ; 9CE9

; 상태 2: 급강하. 날갯짓을 두 배로 빠르게 하고 화면 밖으로 나가면 공통 처리가 해제한다.
L_9CEC:
        ld   bc,00804h                  ; 9CEC  모양 8, 9를 4틱마다 번갈아 표시
        jp   anim_two_frames            ; 9CEF

; ---- obj_a_bounce_vx_on_wall   9CF2h  (파일 05CF2h)
; 나아가는 쪽 앞이 막힌 지형이면 X 속도를 뒤집는다. 입력: IX. 파괴: AF, DE, HL
obj_a_bounce_vx_on_wall:
        ld   a,008h                     ; 9CF2  오른쪽으로 갈 때는 X + 8을 검사
        bit  7,(ix+00ah)                ; 9CF4  +0Ah: X 속도의 상위 바이트. bit7 = 왼쪽
        jr   z,L_9CFC                   ; 9CF8
        ld   a,0f7h                     ; 9CFA  왼쪽으로 갈 때는 X - 9를 검사
L_9CFC:
        add  a,(ix+005h)                ; 9CFC
        ld   d,a                        ; 9CFF
        ld   e,(ix+003h)                ; 9D00
        call terrain_solid_at           ; 9D03  carry = 막힌 지형
        ret  nc                         ; 9D06
        jp   neg_vx                     ; 9D07  X 속도 부호 반전

; ---- objA_init_05   9D0Ah  (파일 05D0Ah)
; 객체 A 타입 05h(붉은 뿔 머리, HP 8) 초기화. 타입 04h가 떨어뜨린다. 입력: IX = 객체.
; 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
objA_init_05:
        ld   hl,objA05_box              ; 9D0A  판정 상자
        call obj_set_hitbox             ; 9D0D
        ld   hl,objA05_param            ; 9D10  움직임 템플릿
        jp   obj_load_motion_template   ; 9D13

; ---- objA05_param   9D16h-9D20h  (파일 05D16h, 11바이트)
; 타입 05h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
objA05_param:
        db 00h,02h,00h,00h,00h,00h,00h,00h,00h,0Ah,08h      ; 9D16  vy 0200h(아래로 2픽셀), 모양 0Ah, 8틱 동안 낙하

; ---- objA05_box   9D21h-9D24h  (파일 05D21h, 4바이트)
; 타입 05h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
objA05_box:
        db 0EDh,0F5h,18h,15h            ; 9D21  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA_upd_05   9D25h  (파일 05D25h)
; 타입 05h의 매 틱 처리. 8틱 떨어진 뒤 바닥에 놓인 것처럼 배경과 함께 움직인다. 두 색으로 깜박인다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
objA_upd_05:
        call hit_sound                  ; 9D25  맞았으면 효과음 10h
        ld   b,008h                     ; 9D28  카운터의 bit3: 8틱마다 색을 바꿈
        ld   de,objA05_colours          ; 9D2A
        call anim_colors                ; 9D2D  아래 표의 색과 원래 색을 번갈아 씀
        ld   a,(ix+001h)                ; 9D30  +01h: 상태
        dec  a                          ; 9D33
        jp   z,scroll_follow_y          ; 9D34  상태 1: 스크롤만 따라감
        dec  (ix+011h)                  ; 9D37  낙하 남은 틱
        ret  nz                         ; 9D3A
        inc  (ix+001h)                  ; 9D3B  상태 1로
        dec  (ix+006h)                  ; 9D3E  +06h: 1 → 0, 속도 사용 끔
        ret                             ; 9D41

; ---- objA05_colours   9D42h-9D43h  (파일 05D42h, 2바이트)
; 타입 05h가 깜박일 때 쓰는 색 2바이트(스프라이트마다 하나). anim_colors가 읽는다.
; 하위 4비트 = 색 번호, bit6 = 앞 스프라이트와 색을 OR.
objA05_colours:
        db 0Ah,4Dh                      ; 9D42  색 0Ah와 색 0Dh(겹침)

; ---- formation04_init   9D44h  (파일 05D44h)
; 편대 종류 4(타입 06h 두 마리) 초기화. 입력: IX = 편대 슬롯. 파괴: BC, DE, HL
; 배치 인자는 나누지 않고 +06h에 그대로 남는다. X는 objA_init_06이 정한다. 호출: 뱅크 1 formation_init_table.
formation04_init:
        ld   hl,formation04_template    ; 9D44
        jp   copy6_to_ix                ; 9D47  슬롯에 복사하고 돌아감

; ---- formation04_template   9D4Ah-9D4Fh  (파일 05D4Ah, 6바이트)
; 편대 종류 4의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
formation04_template:
        db 02h,01h,03h,06h,00h,00h      ; 9D4A  2마리, 1틱 뒤부터 3틱 간격, 타입 06h, Y 0

; ---- objA_init_06   9D50h  (파일 05D50h)
; 객체 A 타입 06h(웃는 둥근 머리) 초기화. 빠르게 내려오며 탄을 뿌린다. 스테이지 3, 4에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
objA_init_06:
        call objA_set_column_x          ; 9D50  X를 30h, 50h, B0h, D0h에서 차례로 고름
        ld   hl,objA06_box              ; 9D53  판정 상자
        call obj_set_hitbox             ; 9D56
        ld   hl,objA06_param            ; 9D59  움직임 템플릿
        jp   obj_load_motion_template   ; 9D5C

; ---- objA06_param   9D5Fh-9D69h  (파일 05D5Fh, 11바이트)
; 타입 06h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
objA06_param:
        db 00h,06h,00h,00h,00h,00h,00h,00h,00h,22h,04h      ; 9D5F  vy 0600h(아래로 6픽셀), 모양 22h, 첫 사격까지 4틱

; ---- objA06_box   9D6Ah-9D6Dh  (파일 05D6Ah, 4바이트)
; 타입 06h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
objA06_box:
        db 0EDh,0F5h,18h,15h            ; 9D6A  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA_upd_06   9D6Eh  (파일 05D6Eh)
; 타입 06h의 매 틱 처리. 멈추지 않고 내려오면서 9틱 동안 4발을 쏘고 14틱 쉬기를 되풀이한다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
objA_upd_06:
        ld   bc,00c04h                  ; 9D6E  모양 0Ch, 0Dh를 4틱마다 번갈아 표시
        call anim_two_frames            ; 9D71
        ld   a,(ix+001h)                ; 9D74  +01h: 상태
        dec  a                          ; 9D77
        jr   z,L_9D86                   ; 9D78  상태 1: 사격 중
        dec  (ix+011h)                  ; 9D7A  상태 0: 쉬는 시간 감소
        ret  nz                         ; 9D7D
        inc  (ix+001h)                  ; 9D7E  상태 1로 (+11h는 0에서 시작)
        ld   (ix+017h),000h             ; 9D81  +17h: 방향 색인
        ret                             ; 9D85

; 상태 1: 틱 2, 4, 6, 8에 한 발씩 쏜다. 발마다 아래 반원과 위 반원의 속도표 중 하나를 무작위로 고른다.
L_9D86:
        inc  (ix+011h)                  ; 9D86  상태 1에서는 타이머가 늘어남
        ld   a,(ix+011h)                ; 9D89
        cp   009h                       ; 9D8C  9틱째에 끝냄
        jr   nc,L_9DC1                  ; 9D8E
        and  001h                       ; 9D90
        ret  nz                         ; 9D92  홀수 틱은 건너뜀
        call rnd                        ; 9D93
        and  001h                       ; 9D96  난수의 bit0
        ld   hl,tbl_objA06_shot_speed_0 ; 9D98  0: 아래쪽 네 방향. ld는 Z를 바꾸지 않음
        jr   z,L_9DA0                   ; 9D9B
        ld   hl,tbl_objA06_shot_speed_1 ; 9D9D  1: 위쪽 네 방향

; 표에서 속도를 꺼내 탄을 만든다. 방향 색인은 1, 2, 3, 0 순서로 쓰인다.
L_9DA0:
        inc  (ix+017h)                  ; 9DA0  다음 방향
        ld   a,(ix+017h)                ; 9DA3
        and  003h                       ; 9DA6  네 방향 반복
        add  a,a                        ; 9DA8  항목 하나가 4바이트
        add  a,a                        ; 9DA9
        call add_hl_a                   ; 9DAA
        ld   e,(hl)                     ; 9DAD  DE = X 속도
        inc  hl                         ; 9DAE
        ld   d,(hl)                     ; 9DAF
        inc  hl                         ; 9DB0
        ld   c,(hl)                     ; 9DB1  BC = Y 속도
        inc  hl                         ; 9DB2
        ld   b,(hl)                     ; 9DB3
        ld   h,b                        ; 9DB4  HL = Y 속도로 옮김
        ld   l,c                        ; 9DB5
        ld   a,001h                     ; 9DB6  적 탄 종류 1
        ld   b,(ix+005h)                ; 9DB8  발사 위치: 객체의 X
        ld   c,(ix+003h)                ; 9DBB  발사 위치: 객체의 Y
        jp   enemy_fire_params          ; 9DBE  아주 가까우면 쏘지 않음

; 사격을 끝내고 쉰다.
L_9DC1:
        dec  (ix+001h)                  ; 9DC1  상태 0으로
        ld   (ix+011h),00eh             ; 9DC4  14틱 쉼
        ret                             ; 9DC8

; ---- tbl_objA06_shot_speed_0   9DC9h-9DD8h  (파일 05DC9h, 16바이트)
; 타입 06h의 탄 속도표(아래쪽). 항목 {vx 워드, vy 워드}(8.8) 4개, 색인 0~3.
tbl_objA06_shot_speed_0:
        db 00h,00h,00h,02h              ; 9DC9  색인 0: 아래
        db 6Bh,01h,6Bh,01h              ; 9DCD  색인 1: 오른쪽 아래
        db 95h,0FEh,6Bh,01h             ; 9DD1  색인 2: 왼쪽 아래
        db 00h,02h,00h,00h              ; 9DD5  색인 3: 오른쪽

; ---- tbl_objA06_shot_speed_1   9DD9h-9DE8h  (파일 05DD9h, 16바이트)
; 타입 06h의 탄 속도표(위쪽). 항목 {vx 워드, vy 워드}(8.8) 4개, 색인 0~3.
tbl_objA06_shot_speed_1:
        db 00h,00h,00h,0FEh             ; 9DD9  색인 0: 위
        db 6Bh,01h,95h,0FEh             ; 9DDD  색인 1: 오른쪽 위
        db 95h,0FEh,95h,0FEh            ; 9DE1  색인 2: 왼쪽 위
        db 00h,0FEh,00h,00h             ; 9DE5  색인 3: 왼쪽

; ---- formation05_init   9DE9h  (파일 05DE9h)
; 편대 종류 5(타입 07h 한 마리) 초기화. 아래 formation_init_common으로 이어진다. 호출: 뱅크 1 formation_init_table.
formation05_init:
        ld   hl,formation05_template    ; 9DE9  슬롯 템플릿

; ---- formation_init_common   9DECh  (파일 05DECh)
; 편대 슬롯의 공용 초기화. 템플릿을 복사하고 배치 인자를 X와 드롭 번호로 나눈다.
; 입력: IX = 편대 슬롯, HL = 템플릿, +06h = 배치 인자. 출력: +05h = 상위 니블*16 + 8, +06h = 하위 니블.
; 파괴: AF, BC, DE, HL. 호출: 편대 종류 2, 5, 6과 뱅크 3의 편대 초기화 다섯 곳.
formation_init_common:
        call copy6_to_ix                ; 9DEC  +00h~+05h만 덮으므로 +06h는 남는다
        ld   a,(ix+006h)                ; 9DEF  배치 인자
        ld   b,a                        ; 9DF2
        and  0f0h                       ; 9DF3  상위 니블 = 16픽셀 단위 X
        add  a,008h                     ; 9DF5  칸의 가운데로
        ld   (ix+005h),a                ; 9DF7
        ld   a,b                        ; 9DFA
        and  00fh                       ; 9DFB  하위 니블
        ld   (ix+006h),a                ; 9DFD  생성될 객체의 +15h가 됨 (보통 쓰러뜨렸을 때의 아이템 번호)
        ret                             ; 9E00

; ---- formation05_template   9E01h-9E06h  (파일 05E01h, 6바이트)
; 편대 종류 5의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
formation05_template:
        db 01h,01h,00h,07h,00h,00h      ; 9E01  1마리, 1틱 뒤, 타입 07h, Y 0

; ---- objA_init_07   9E07h  (파일 05E07h)
; 객체 A 타입 07h(웅크린 괴물, 지상 보행, HP 2) 초기화. 스테이지 1, 5, 6에 나온다.
; 드롭 번호가 0이 아닌 개체는 아이템을 주지 않는 대신 HP 5가 되고, 번호가 홀수면 자폭도 한다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 이어서 obj_load_motion_template으로 끝난다.
objA_init_07:
        call free_if_near_after_column_change; 9E07  열이 바뀐 직후 가까이 나왔으면 해제
        ld   hl,objA07_box              ; 9E0A  판정 상자
        call obj_set_hitbox             ; 9E0D
        ld   a,(ix+015h)                ; 9E10  +15h: 편대 인자의 하위 니블
        ld   (ix+017h),a                ; 9E13  +17h: 강한 개체 표시로 옮김 (bit0 = 자폭)
        ld   (ix+015h),000h             ; 9E16  쓰러뜨려도 아이템이 나오지 않게 함
        and  a                          ; 9E1A
        jr   z,L_9E21                   ; 9E1B
        ld   (ix+012h),005h             ; 9E1D  +12h: 강한 개체의 HP 5
L_9E21:
        ld   b,040h                     ; 9E21  사격 간격의 기본값
        call fire_timer_reload          ; 9E23  +61h에 첫 사격까지의 시간을 넣음
        ld   hl,objA07_param            ; 9E26  움직임 템플릿
        jp   obj_load_motion_template   ; 9E29

; ---- objA07_param   9E2Ch-9E36h  (파일 05E2Ch, 11바이트)
; 타입 07h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
objA07_param:
        db 80h,01h,00h,00h,00h,00h,00h,00h,00h,0Eh,20h      ; 9E2C  vy 0180h(아래로 1.5픽셀), 모양 0Eh, 첫 걷기 20h틱

; ---- objA07_box   9E37h-9E3Ah  (파일 05E37h, 4바이트)
; 타입 07h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
objA07_box:
        db 0EDh,0F5h,18h,15h            ; 9E37  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA_upd_07   9E3Bh  (파일 05E3Bh)
; 타입 07h의 매 틱 처리. 상태 0 플레이어 쪽으로 걷기 → 1 잠깐 멈춤을 되풀이한다. 상태 2는 자폭 예고.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표.
; 버그: 플레이어가 오른쪽이면 9E69h의 분기가 한 바이트 어긋나 9E6Dh의 FFh를 rst 38h로 실행한다.
; 0038h(인터럽트 처리)를 한 번 부르고 9E6Eh로 돌아오므로 걷는 동작은 그대로 이어진다.
objA_upd_07:
        ld   a,(ix+001h)                ; 9E3B  +01h: 상태
        dec  a                          ; 9E3E
        jr   z,L_9E9D                   ; 9E3F  상태 1: 멈춤
        jp   p,L_9E9D                   ; 9E41  상태 2: 자폭 예고도 같은 곳으로
        ld   bc,00e10h                  ; 9E44  모양 0Eh, 0Fh를 16틱마다 번갈아 표시
        call anim_two_frames            ; 9E47
        call cmp_player_y               ; 9E4A  carry = 플레이어가 위쪽
        ld   b,040h                     ; 9E4D  사격 간격의 기본값. ld는 carry를 바꾸지 않음
        call nc,fire_timer_tick         ; 9E4F  플레이어가 같은 높이거나 아래일 때만 사격 진행
        call abs_dx_player              ; 9E52  플레이어와의 X 거리
        and  a                          ; 9E55
        ld   de,00000h                  ; 9E56  속도 0. ld는 Z를 바꾸지 않음
        jr   z,L_9E6E                   ; 9E59  X가 같으면 제자리
        call walker07_wall_ahead        ; 9E5B  carry = 플레이어 쪽 앞이 막힘
        ld   de,00000h                  ; 9E5E
        jr   c,L_9E6E                   ; 9E61  막혔으면 제자리
        call cmp_player_x               ; 9E63  carry = 플레이어가 왼쪽
        ld   de,00050h                  ; 9E66  오른쪽으로 0.31픽셀
        jr   nc,L_9E6B+2                ; 9E69  오른쪽: 9E6Dh로 뛰어 rst 38h를 거친 뒤 9E6Eh로
L_9E6B:
        ld   de,0ffb0h                  ; 9E6B  왼쪽으로 0.31픽셀. 마지막 바이트 FFh(9E6Dh)는 rst 38h로도 실행됨

; 속도를 정하고 걷는 시간이 끝나면 멈춘다. 강한 개체 중 번호가 홀수인 것은 자폭을 준비한다.
L_9E6E:
        call set_vx                     ; 9E6E  X 속도 = DE
        call walker07_gravity           ; 9E71  발밑이 비었으면 낙하
        dec  (ix+011h)                  ; 9E74  걷는 남은 틱
        ret  nz                         ; 9E77
        inc  (ix+001h)                  ; 9E78  상태 1로
        dec  (ix+006h)                  ; 9E7B  +06h: 속도 사용 끔
        ld   (ix+011h),010h             ; 9E7E  16틱 멈춤
        bit  0,(ix+017h)                ; 9E82  +17h bit0: 자폭하는 개체인가
        ret  z                          ; 9E86
        ld   a,(ix+003h)                ; 9E87
        cp   040h                       ; 9E8A  Y가 40h 미만(화면 위쪽)이면 자폭하지 않음
        ret  c                          ; 9E8C
        inc  (ix+001h)                  ; 9E8D  상태 2로
        ld   (ix+011h),018h             ; 9E90  24틱 뒤에 터짐
        ld   (ix+025h),00eh             ; 9E94  +25h: 첫 스프라이트의 색 0Eh (자폭 예고)
        ld   (ix+02ah),04dh             ; 9E98  +2Ah: 둘째 스프라이트의 색 0Dh, bit6 = 색 겹침
        ret                             ; 9E9C

; 상태 1, 2: 배경과 함께 움직이며 기다린다. 상태 2가 끝나면 8방향 탄을 뿌리고 사라진다.
; 빈 적 탄 칸이 4개 미만이면 burst_8way가 그냥 돌아와 상태 1로 이어진다. 이때 +06h가 두 번 올라 2가 되어
; 다음에 걸을 때 속도가 꺼진 채가 된다(bit0 = 0, 버그로 보임).
L_9E9D:
        call scroll_follow_y            ; 9E9D  스크롤만큼 Y를 더함
        dec  (ix+011h)                  ; 9EA0  남은 틱 감소
        ret  nz                         ; 9EA3
        bit  1,(ix+001h)                ; 9EA4  bit1 = 1은 상태 2
        call nz,burst_8way              ; 9EA8  성공하면 자신을 해제하고 8방향 탄을 만듦
        dec  (ix+001h)                  ; 9EAB  상태 1 → 0
        inc  (ix+006h)                  ; 9EAE  +06h: 속도 사용 켬
        call walker07_reset_anim_counter; 9EB1  애니메이션 카운터를 맞춤
        call rnd                        ; 9EB4
        add  a,(ix+005h)                ; 9EB7  난수에 X를 더해 섞음
        and  00fh                       ; 9EBA
        add  a,020h                     ; 9EBC  걷는 시간 20h~2Fh틱
        ld   (ix+011h),a                ; 9EBE  +11h: 단계 타이머
        ret                             ; 9EC1

; ---- walker07_wall_ahead   9EC2h  (파일 05EC2h)
; 플레이어 쪽으로 8픽셀 앞이 막혔는지 본다. 입력: IX. 출력: carry = 막힌 지형. 파괴: A, DE, HL
walker07_wall_ahead:
        call cmp_player_x               ; 9EC2  carry = 플레이어가 왼쪽
        ld   a,008h                     ; 9EC5  오른쪽 8픽셀. ld는 carry를 바꾸지 않음
        jr   nc,L_9ECB                  ; 9EC7
        neg                             ; 9EC9  왼쪽 8픽셀
L_9ECB:
        add  a,(ix+005h)                ; 9ECB  검사할 X
        ld   d,a                        ; 9ECE
        ld   e,(ix+003h)                ; 9ECF
        jp   terrain_solid_at           ; 9ED2  carry = 막힌 지형

; ---- walker07_gravity   9ED5h  (파일 05ED5h)
; 타입 07h의 낙하 처리. 자기 위치가 막힌 지형이면 서서 배경과 함께 움직이고, 아니면 떨어진다.
; 입력: IX. 파괴: AF, DE, HL
walker07_gravity:
        ld   d,(ix+005h)                ; 9ED5
        ld   e,(ix+003h)                ; 9ED8
        call terrain_solid_at           ; 9EDB  carry = 막힌 지형 (땅 위)
        ld   de,00180h                  ; 9EDE  아래로 1.5픽셀. ld는 carry를 바꾸지 않음
        jr   nc,L_9EE6                  ; 9EE1
        ld   de,00000h                  ; 9EE3  땅 위: 낙하 없음
L_9EE6:
        call set_vy                     ; 9EE6  set_vy는 플래그를 바꾸지 않음
        ret  nc                         ; 9EE9  떨어지는 중이면 끝
        jp   scroll_follow_y            ; 9EEA  땅 위: 스크롤만큼 Y를 더함

; ---- walker07_reset_anim_counter   9EEDh  (파일 05EEDh)
; +60h(anim_two_frames의 카운터)를 다시 정한다. 이름과 달리 타이머가 아니다. 파괴: AF
; 모양이 0Eh이면 10h로 하여 다음 걸음을 다른 모양으로 시작하려는 코드로 보인다(추정).
; 실제로는 sprite_shape_apply가 +10h의 bit7을 세워 8Eh나 8Fh가 되어 있으므로 비교가 맞지 않아 늘 0이 된다.
walker07_reset_anim_counter:
        ld   a,(ix+010h)                ; 9EED  +10h: 모양 번호. bit7 = 적용 끝
        cp   00eh                       ; 9EF0  bit7을 지우지 않고 비교함
        ld   a,010h                     ; 9EF2  다음 걸음을 모양 0Fh부터. ld는 Z를 바꾸지 않음
        jr   z,L_9EF7                   ; 9EF4
        xor  a                          ; 9EF6  다음 걸음을 모양 0Eh부터
L_9EF7:
        ld   (ix+060h),a                ; 9EF7  +60h: 애니메이션 카운터
        ret                             ; 9EFA

; ---- objA_init_09   9EFBh  (파일 05EFBh)
; 객체 A 타입 09h(작은 도깨비, 포물선 도약) 초기화. 스테이지 4, 5에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표. 파괴: AF, BC, DE, HL
objA_init_09:
        call objA_set_column_x          ; 9EFB  X를 30h, 50h, B0h, D0h에서 차례로 고름
        ld   hl,objA09_box              ; 9EFE  판정 상자
        call obj_set_hitbox             ; 9F01
        ld   hl,objA09_param            ; 9F04  움직임 템플릿
        call obj_load_motion_template   ; 9F07
        ld   b,030h                     ; 9F0A  사격 간격의 기본값
        jp   fire_timer_reload          ; 9F0C  +61h에 첫 사격까지의 시간을 넣고 돌아감

; ---- objA09_param   9F0Fh-9F19h  (파일 05F0Fh, 11바이트)
; 타입 09h의 처음 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
objA09_param:
        db 00h,02h,00h,00h,00h,00h,00h,00h,00h,12h,0Ah      ; 9F0F  vy 0200h(아래로 2픽셀), 모양 12h, 10틱 동안 하강

; ---- unused_9F1A   9F1Ah-9F1Ah  (파일 05F1Ah, 1바이트)
; 읽는 코드를 찾지 못한 1바이트(용도 미확인).
unused_9F1A:
        db 00h                          ; 9F1A  앞 템플릿은 11바이트라 여기까지 읽지 않음

; ---- objA09_box   9F1Bh-9F1Eh  (파일 05F1Bh, 4바이트)
; 타입 09h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다.
objA09_box:
        db 0EDh,0F5h,18h,15h            ; 9F1B  dy -13h, dx -0Bh, 크기 18h x 15h

; ---- objA_upd_09   9F1Fh  (파일 05F1Fh)
; 타입 09h의 매 틱 처리. 상태 0 멈춤 → 1 도약 → 2 멈춤 → 3 도약을 되풀이한다. 배경과 함께 움직이며 쏜다.
; 첫 도약은 오른쪽, 다음 도약은 왼쪽이다. 플레이어가 그쪽에 있으면 3픽셀씩, 아니면 1픽셀씩 움직인다.
; 입력: IX = 객체. 호출: 뱅크 1 enemyA_dispatch의 표. 생성 직후의 상태 0에서는 멈추지 않고 내려온다.
objA_upd_09:
        call scroll_follow_y            ; 9F1F  스크롤만큼 Y를 더함
        ld   b,030h                     ; 9F22  사격 간격의 기본값
        call fire_timer_tick            ; 9F24  사격 타이머 진행 (랭크 0이면 쏘지 않음)
        ld   a,(ix+001h)                ; 9F27  +01h: 상태
        dec  a                          ; 9F2A
        jr   z,L_9F5D                   ; 9F2B  상태 1: 오른쪽 도약 중
        dec  a                          ; 9F2D
        jp   z,L_9F70                   ; 9F2E  상태 2: 멈춤
        jp   p,L_9F8B                   ; 9F31  상태 3: 왼쪽 도약 중
        dec  (ix+011h)                  ; 9F34  상태 0: 남은 틱 감소
        ret  nz                         ; 9F37
        inc  (ix+001h)                  ; 9F38  상태 1로
        ld   (ix+006h),001h             ; 9F3B  +06h: 속도 사용 켬
        ld   hl,objA09_turn_param       ; 9F3F  도약 템플릿 (vx = +1픽셀)
        call obj_load_motion_template   ; 9F42
        call cmp_player_x               ; 9F45  carry = 플레이어가 왼쪽
        ret  c                          ; 9F48  왼쪽에 있으면 오른쪽으로 짧게 뜀
        ld   a,002h                     ; 9F49  오른쪽에 있으면 vx = +3픽셀

; X 속도의 상위 바이트(정수부)에 A를 더한다. 상태 2의 끝에서도 이리 온다.
L_9F4B:
        add  a,(ix+00ah)                ; 9F4B  +0Ah: X 속도 상위 바이트
        ld   (ix+00ah),a                ; 9F4E
        ret                             ; 9F51

; ---- objA09_turn_param   9F52h-9F5Ch  (파일 05F52h, 11바이트)
; 타입 09h의 도약 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다.
objA09_turn_param:
        db 00h,0FEh,00h,01h,01h,38h,00h,00h,00h,13h,14h     ; 9F52  vy -2픽셀, vx +1픽셀, 가속 켬, ay +38h, 모양 13h, 14h틱

; 상태 1: 오른쪽 도약이 끝나면 5틱 멈춘다.
L_9F5D:
        dec  (ix+011h)                  ; 9F5D  도약 남은 틱
        ret  nz                         ; 9F60
        inc  (ix+001h)                  ; 9F61  상태 2로
        dec  (ix+006h)                  ; 9F64  +06h: 속도 사용 끔
        ld   (ix+010h),012h             ; 9F67  +10h: 모양 12h (멈춤)
        ld   (ix+011h),005h             ; 9F6B  5틱 멈춤
        ret                             ; 9F6F

; 상태 2: 멈춤이 끝나면 왼쪽으로 뛴다.
L_9F70:
        dec  (ix+011h)                  ; 9F70  멈춤 남은 틱
        ret  nz                         ; 9F73
        inc  (ix+001h)                  ; 9F74  상태 3으로
        inc  (ix+006h)                  ; 9F77  +06h: 속도 사용 켬
        ld   hl,objA09_turn_param       ; 9F7A  도약 템플릿 (vx = +1픽셀)
        call obj_load_motion_template   ; 9F7D
        call neg_vx                     ; 9F80  왼쪽으로: vx = -1픽셀
        call cmp_player_x               ; 9F83  carry = 플레이어가 왼쪽
        ret  nc                         ; 9F86  오른쪽에 있거나 X가 같으면 왼쪽으로 짧게 뜀
        ld   a,0feh                     ; 9F87  왼쪽에 있으면 vx = -3픽셀
        jr   L_9F4B                     ; 9F89

; 상태 3: 왼쪽 도약이 끝나면 5틱 멈추고 상태 0으로 돌아간다.
L_9F8B:
        dec  (ix+011h)                  ; 9F8B  도약 남은 틱
        ret  nz                         ; 9F8E
        ld   (ix+001h),000h             ; 9F8F  상태 0으로
        dec  (ix+006h)                  ; 9F93  +06h: 속도 사용 끔
        ld   (ix+010h),012h             ; 9F96  +10h: 모양 12h (멈춤)
        ld   (ix+011h),005h             ; 9F9A  5틱 멈춤
        ret                             ; 9F9E

; ---- snake_redirect_hit_keep_ix   9F9Fh  (파일 05F9Fh)
; IX를 보존하고 snake_redirect_hit을 부른다. 입력: IX = 뱀 머리(타입 0Ah). 파괴: AF, BC, DE, HL, IY
; 호출: 뱅크 1 objA_apply_hit_flags(7E4Fh, 7E56h, 7E69h). 몸통을 맞힌 경우에는 호출자가 머리로 바꿔 부른다.
snake_redirect_hit_keep_ix:
        push ix                         ; 9F9F
        call snake_redirect_hit         ; 9FA1  피격을 꼬리로 넘김
        pop  ix                         ; 9FA4
        ret                             ; 9FA6

; ---- snake_redirect_hit   9FA7h  (파일 05FA7h)
; 뱀이 받은 피격을 맨 끝 마디로 넘긴다. 마디가 남아 있으면 꼬리부터 하나씩 없어지고, 없으면 머리가 맞는다.
; 입력: IX = 머리. 머리의 +17h/+18h = 마지막 마디의 주소(마디가 없으면 자기 자신).
; 마디의 +17h/+18h = 바로 앞 마디의 주소. 머리의 +50h~+57h = 마디 주소 목록(4개), +58h = 끝 표시 FFh.
; 파괴: AF, BC, DE, HL, IX, IY
snake_redirect_hit:
        push ix                         ; 9FA7  IY = 머리
        pop  iy                         ; 9FA9
        ld   l,(ix+017h)                ; 9FAB  HL = 마지막 마디
        ld   h,(ix+018h)                ; 9FAE
        push hl                         ; 9FB1  IX = 마지막 마디
        pop  ix                         ; 9FB2
        ld   (ix+013h),001h             ; 9FB4  +13h: 피격 플래그 bit0 = 피해 1 (무기와 상관없음)
        ld   a,(ix+000h)                ; 9FB8  +00h: 타입
        cp   00ah                       ; 9FBB  0Ah = 머리 자신이면 남은 마디가 없음
        jp   z,enemyA_on_hit            ; 9FBD  머리에 피해를 주고 끝냄
        ld   l,(ix+017h)                ; 9FC0  HL = 앞 마디(또는 머리)
        ld   h,(ix+018h)                ; 9FC3
        ld   (g_snake_link_tmp),hl      ; 9FC6  아래에서 머리의 새 링크로 쓰려고 보관
        call enemyA_on_hit              ; 9FC9  꼬리에 피해. 마디의 HP는 1이라 바로 폭발함
        push iy                         ; 9FCC  HL = 머리
        pop  hl                         ; 9FCE
        ld   a,056h                     ; 9FCF  목록 넷째 항목의 하위 바이트 위치(+56h)
        call add_hl_a                   ; 9FD1
        ld   b,004h                     ; 9FD4  항목 4개

; 목록을 뒤에서부터 훑어 아직 지우지 않은 첫 항목을 찾는다.
; 생성 때 객체 칸이 모자라 마디가 4개보다 적었다면 쓰지 않은 항목을 지울 수 있다.
L_9FD6:
        ld   a,(hl)                     ; 9FD6
        inc  a                          ; 9FD7  FFh면 0이 됨 = 이미 지운 항목
        jr   nz,L_9FDF                  ; 9FD8  아직 남은 항목을 찾음
        dec  hl                         ; 9FDA  앞 항목으로 (항목마다 2바이트)
        dec  hl                         ; 9FDB
        djnz L_9FD6                     ; 9FDC
        ret                             ; 9FDE

; 항목을 지우고 머리의 링크를 한 마디 앞으로 옮긴다.
L_9FDF:
        ld   (hl),0ffh                  ; 9FDF  하위 바이트만 FFh로 표시
        ld   hl,(g_snake_link_tmp)      ; 9FE1  HL = 앞 마디
        ld   (iy+017h),l                ; 9FE4  머리의 +17h/+18h = 새 마지막 마디
        ld   (iy+018h),h                ; 9FE7
        ret                             ; 9FEA

; ---- formation06_init   9FEBh  (파일 05FEBh)
; 편대 종류 6(타입 0Ah 뱀 머리 한 마리) 초기화. X는 배치 인자의 상위 니블에서 온다. 호출: 뱅크 1 formation_init_table.
formation06_init:
        ld   hl,formation06_template    ; 9FEB  슬롯 템플릿
        jp   formation_init_common      ; 9FEE  인자를 X와 드롭 번호로 나눔

; ---- formation06_template   9FF1h-9FF6h  (파일 05FF1h, 6바이트)
; 편대 종류 6의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다.
formation06_template:
        db 01h,01h,00h,0Ah,00h,00h      ; 9FF1  1마리, 1틱 뒤, 타입 0Ah, Y 0

; ---- objA_init_0A   9FF7h  (파일 05FF7h)
; 객체 A 타입 0Ah(뱀 머리, 눈알 모양) 초기화의 앞부분. 몸통(타입 0Bh) 4개를 만든다. 스테이지 2, 4, 6에 나온다.
; 입력: IX = 객체. 호출: 뱅크 1 객체 A 초기화 표.
; 끝에 ret이 없고 뱅크 3의 A000h로 그대로 이어진다. A000h 창이 뱅크 3이어야 한다.
objA_init_0A:
        call free_if_near_after_column_change; 9FF7  열이 바뀐 직후 가까이 나왔으면 해제
        ld   hl,objA_box_A05A           ; 9FFA  판정 상자 (뱅크 3 A05Ah)
        call obj_set_hitbox             ; 9FFD  돌아온 뒤 뱅크 3 A000h에서 계속

; ---- 뱅크 2 끝
