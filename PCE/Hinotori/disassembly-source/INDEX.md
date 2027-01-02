# 루틴과 자료 찾아보기

원본 이름이 있는 것은 `z_`(코드), `d_`(자료)를 뺀 나머지가 MSX2 원본 디스어셈블리의 이름이다. `(x)`는 보조 레지스터 묶음에서 부르는 사본이 따로 있다는 표시다.

## kernel/play.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `reset` |  | 전원을 켰을 때. 뱅크 0이 $E000에 있고 나머지는 정해지지 않은 상태다 |
| `tick` |  | 게임의 한 틱 |
| `map_scr` |  | $4000~$BFFF = 화면 코드. A와 X 보존 안 함 |
| `map_play` |  | $4000~$BFFF = 플레이 코드 |
| `k_play_update` |  | 상태 기계가 부르는 플레이의 한 틱 (원본 5C38h) |
| `k_area_load` |  | A: 0 = 타일은 그대로, 1 = 처음부터, 2 = 그룹이 바뀜 (원본 5D05h, 5D20h, 5D0Eh) |
| `ram_back` |  | 치워 둔 플레이 RAM을 되돌린다 |
| `k_win_close` |  | 창이 덮은 스프라이트 그림을 다시 올리고 플레이 화면으로 |
| `play_update` |  | 플레이의 한 틱 (원본 5C38h). 순서가 결과를 바꾸므로 원본과 똑같이 부른다 |
| `sprites` |  | 적과 적 탄의 모양을 정하고 스프라이트 표에 넣는다 (원본 5C8Ah~5C95h) |
| `spawn` |  | 난이도 갱신, 적 출현, 보스 (원본 5C75h~5C7Dh) |
| `enemyB` |  | 객체 B의 갱신과 그리기 (원본 5C96h~5C9Bh) |
| `items` |  | 아이템, 옆 구역으로 넘어갔는지 검사 (원본 5C9Fh~5CA4h) |
| `far_call` |  | 갈아 끼우는 뱅크의 루틴으로 간다. A = 물리 뱅크(0이면 늘 보이는 코드), zFar = 주소 |
| `rnd_xor` |  | 원본은 카운터를 주소로 메모리를 읽는다. 여기서는 코드 영역을 읽는다 |
| `r_reg` |  | Z80의 R 대신: 7비트 값 |
| `scroll` |  | 스크롤. 원본 56EEh와 570Fh의 계산과 같고, 새 행은 풀어 둔 지도에서 가져온다. |
| `row_to_ring` |  | 지도 행 A를 링 버퍼의 쓰기 위치에 넣는다 |
| `area_bank` |  | 구역 자료 뱅크 = FIRST + 구역 |
| `cell_of` |  | X = 스프라이트 그림 번호(0~63 한 장짜리, 64~127 겹친 쌍) → zSrcB, zPtr. MPR6는 구역 자료 뱅크 |
| `area_load` |  | 구역 적재 (원본 64CBh, 5D05h~5D7Dh) |
| `draw_bat` |  | 링 버퍼 전체 → BAT |
| `load_area_video` |  | 구역 자료 뱅크를 읽어 VRAM과 표를 채운다 |
| `load_cells` |  | 이 구역의 스프라이트 그림 128칸 |
| `args0` |  | 보통 레지스터 묶음의 인자를 zV로: 원본 x y, 대상 x y, 폭, 높이 |
| `args1` |  | 보조 묶음(exx)의 인자를 zV로 |
| `vdp_copy_rect_wrap_sy` (x) |  | 배경 저장: 배경은 바뀌지 않으므로 할 일이 없다 |
| `vdp_copy_rect_wrap_dy` (x) |  | 되돌리기 또는 타일 하나 놓기 |
| `vdp_fill_rect_wrap_dy` (x) |  | HL = 대상, BC = 크기 |
| `vdp_copy_logical_wrap_dy` (x) |  | 투명 복사 = 그림을 목록에 넣는다 |
| `dec_add` |  | A = 칸 (80h = 색 15로 채우기) |
| `dec_del` |  | X번을 빼고 뒤를 당긴다. X 보존 |
| `dec_remove` |  | 대상 사각형 안에 다 들어가는 그림을 뺀다 |
| `dec_drop_row` |  | A = 새 행의 VRAM 줄: 거기서 시작하는 그림은 덮여 없어진다 |
| `rects` |  | {원본 x, y, 폭, 높이, 칸 번호} |
| `palmap` |  | 색 두 개 → 팔레트 번호 |
| `read_pad` |  | 패드: 두 번 스캔해서 방향이 모두 눌린 쪽을 6버튼 패드의 추가 버튼으로 본다. |
| `pad_play` |  | MSX 입력: bit0 상, 1 하, 2 좌, 3 우, 4 사격(II), 5 점프(I). SELECT를 누른 동안 방향은 뺀다 |
| `pad_bits` |  | 타이틀용: RUN도 버튼 |
| `pad_conv` |  | 패드의 비트 8개를 msxb 표로 바꿔 모은다. 출력 A |
| `pad_wait` |  | 패드 회로가 안정될 때까지 잠깐 기다린다 |
| `vbl` |  | 귀선 구간. 스프라이트 표는 다음 귀선에 복사되므로 세로 스크롤도 한 프레임 늦춰 맞춘다. |
| `end_sprites` |  | 엔딩: 스프라이트마다 한 장씩. 팔레트 = 색 번호 |
| `fill_col` |  | zK줄에 폭 dc_w의 띠(16줄 높이) |
| `put_dec` |  | zK = 화면 줄, dc_x = 화면 열 |
| `put_yx` |  | X = sat 안의 위치. 화면 0줄 = 64, 0열 = 32. MSX는 y + 1에 그린다 |
| `mask_pat` |  | A = 만들어 둔 칸 번호 + 1 |
| `mono_pat` |  | 한 장짜리 그림의 패턴 번호를 쓴다 |
| `vdc_init` |  | VDC와 스프라이트 표의 초기화 |
| `regs` |  | VDC 레지스터의 첫 값 {번호, 값} |
| `load_fixed` |  | 구역이 바뀌어도 그대로인 그림: 플레이어 20프레임을 VRAM에 |
| `screen_disable` |  | 보스 구역 출구에 들어간 뒤: 구역을 옮길 때까지 화면을 끈다 |
| `palette_set` |  | 색 A를 바꾼다. D = 빨강 << 4 / 파랑, E = 초록. 실제로 달라진 것만 다음 귀선에 올린다 |
| `palette_load_list` |  | HL = {색, 빨강·파랑, 초록}..., FFh |
| `vbl_pal` |  | 바뀐 색을 배경과, 그 색이 든 스프라이트 팔레트 칸에 쓴다 |
| `palpos` |  | 색 번호마다 {칸 수, 칸...} |
| `palposi` |  | palpos 안의 시작 위치 |
| `load_weapon` |  | 장비한 무기의 탄 그림을 5번 칸에 (원본 566Eh) |
| `wkind` |  | 무기 0~6의 탄 그림 종류 |
| `build_masks` |  | 일부 줄만 보이는 스프라이트의 그림을 만든다. sat_msk의 줄 수를 {0 = 그대로, 1~32 = 칸 번호 + 1, FFh = 안 보임}으로 바꾼다 |
| `sound_request_filtered` |  | 게임 중(C102h bit6)이 아니고 음소거(C13Ah bit0)면 버린다 (원본 41ACh) |
| `snd_vbl` |  | 귀선마다 한 번 |
| `snd_map` |  | $8000, $A000 = 원본 뱅크 14, 15 그대로, $C000 = 드라이버. A 보존 |
| `play_area_bgm` |  | 구역 그룹의 음악 (원본 60AEh) |
| `bgm_tab` |  | 그룹 0~8 |
| `nmi` |  | 쓰지 않는 인터럽트 |

## kernel/screen.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `scr_tick` |  | 한 틱 (원본 4200h) |
| `states` |  | 게임 상태 0~18의 처리기. 9, 11, 16은 쓰지 않는 번호 |
| `q_play_update` |  | 커널로 넘기는 것 |
| `q_play_area_setup` |  | 1 = 처음부터 |
| `q_area_load_tiles_and_bgm` |  | 2 = 그룹이 바뀜 |
| `q_area_load_keep_tiles` |  | 0 = 타일은 그대로 |
| `q_sprite_upload` |  | PC 엔진에서는 할 일이 없는 것: 스프라이트 그림은 구역을 읽을 때 모두 올리고, 창 밑의 저장은 q_win_save가 한다 |
| `q_vdp_copy_rect_wrap_sy` (x) |  | PC 엔진에서는 할 일이 없는 것: 스프라이트 그림은 구역을 읽을 때 모두 올리고, 창 밑의 저장은 q_win_save가 한다 |
| `q_SNSMAT` |  | 행 8: bit1 = HOME(SELECT). 0 = 눌림. RETURN(음소거)은 쓰지 않는다 |
| `q_read_joy_and_keys` |  | 타이틀과 데모에서 보는 실제 입력. RUN도 버튼으로 친다 |
| `q_WRTVDP` |  | R#7 = 테두리 색만 쓴다 |
| `q_load_tiles_at_block` |  | 타일 스크립트 대신 그림 시트를 고른다. HL = 시트 번호 (tools/phase5_cfg.py의 values) |
| `q_load_tiles_at_row` |  | 타일 스크립트 대신 그림 시트를 고른다. HL = 시트 번호 (tools/phase5_cfg.py의 values) |
| `set_cr` |  | Y = VDC의 제어 레지스터(CR)에 쓸 값 |
| `q_palette_fade_begin` |  | 지금 팔레트를 원본 형식 {빨강 << 4 / 파랑, 초록}으로 |
| `q_boot_logo_draw` |  | 시트 7에 조립해 둔 로고 |
| `q_ram_clear` |  | 새 게임: C155h부터 끝까지 0 |
| `q_clear_page0_color_00` |  | 화면 전체를 비트맵으로 |
| `q_clear_page0_color_ff` |  | 화면을 색 0이나 15로 지우고 비트맵 모드로 들어간다 |
| `bmp_bat` |  | BAT의 n번 칸 = 비트맵 타일 n |
| `q_win_save` |  | 창 열기: 지금 화면을 비트맵으로 옮긴다 |
| `row_addr` |  | A = 행 → A:X = 행 x 32 |
| `set_marr` |  | A:X = VRAM 읽기 주소 |
| `set_mawr` |  | A:X = VRAM 쓰기 주소 |
| `bg_tile_ptr` |  | BAT 값 Y:A의 그림 주소를 zTia에, 뱅크를 $C000에 |
| `q_win_restore` |  | 창 닫기 |
| `q_vdp_copy_rect` (x) |  | 원본의 VDP 명령 |
| `q_vdp_copy_rect_wrap_dy` (x) |  | 원본의 VDP 명령 |
| `q_vdp_copy_logical_scrolled` (x) |  | 화면 좌표로 받는 논리 복사: 스크롤을 더해 VRAM 줄로 바꾼다 |
| `q_vdp_fill_rect` (x) |  | HL = 대상, D = 페이지, BC = 크기, A = 색 두 점 |
| `fill_src` |  | 색 A로 찬 타일을 bS에. A 파괴 |
| `maskl` |  | 첫 열: 왼쪽 n점을 뺀 나머지 |
| `maskr` |  | 마지막 열: 왼쪽부터 n + 1점 |
| `blit_tile` |  | 대상 타일 하나를 만든다: 원본을 bS에 맞추고, 필요하면 대상과 섞어 VRAM에 쓴다 |
| `fetch` (x) |  | 원본 (A, Y)가 든 8x8 타일을 bA+X에 (X = 낮은 주소) |
| `fetch_cell` |  | 겹친 그림: 16x16 스프라이트 칸의 4분의 1을 타일 형식으로. A = x, Y = y (0~31) |
| `set_marr2` |  | A:X = VRAM 읽기 주소 (이 뱅크에서 쓰는 사본) |
| `q_sprite_script_run_banked` |  | 엔딩의 스프라이트 그림을 비트맵 뒤의 VRAM에 |
| `xorbar` |  | zV+2, zV+4, zV+5 = x, 폭, 높이. A = 화면 y |
| `box` |  | (X, Y)부터 zV+4 x zV+5를 색 A로. 화면 좌표 |
| `cap_glyph` |  | 글꼴의 글자 A를 한 색 8줄로 bD에. 시트 0 (글자색 12: 판 2가 모양) |

## kernel/sound.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `snd_request` |  | A = 사운드 번호 |
| `snd_tick` |  | 사운드의 한 틱. 귀선마다 한 번 (초당 60번) |
| `ch_step` |  | 채널 하나의 한 틱. X = 채널, sC = 1, 3, 5, 7 |
| `parse_raw` |  | 효과음과 타악의 한 단계: {20h~2Fh 믹서와 길이}, {10h~1Fh 노이즈 주기}, {음량 / 주기 상위, 주기 하위} |
| `music_tick` |  | 음악 채널의 한 틱: 음의 길이, 타악, 비브라토, 감쇠 |
| `vibrato` |  | 비브라토: 10틱 기다린 뒤, 값의 상위 4비트 틱마다 주기를 하위 4비트만큼 더하고 뺀다 |
| `parse_music` |  | 음악의 명령: Dx 박자 단위, Fx yz 음량과 감쇠, E0~E7 옥타브, E8 디튠, EC 비브라토, EF 끔, 그 밖의 Ex는 리듬 세트, 0x~Cx 음표 |
| `drum_start` |  | A = 리듬 세트, sB = 타악 번호 |
| `drum_tick` |  | 타악의 다음 단계로 |
| `rest` |  | 쉼표: 주기와 음량을 0으로 |
| `end_or_return` |  | 시퀀스의 끝(FFh). 호출한 곳이 있으면 돌아가고, 없으면 채널을 쉰다 |
| `refresh` |  | 되살린 틱에만 주기와 음량을 다시 쓴다 |
| `vol_gated` |  | 음량을 쓴다. PSG C는 효과음이 먼저다 |
| `tone_gated` |  | 톤 주기를 쓴다. 효과음과 겹치는 규칙은 vol_gated와 같다 |
| `fade_step` |  | 페이드아웃: 16틱마다 음량을 1씩 내리고, 9가 되면 정해 둔 소리를 낸다 |
| `cmd_FE` |  | 제어 명령 FEh: 00 = 음악과 효과음 형식 바꾸기, FF 주소 = 부르기, n 주소 = n번 되풀이 |
| `set_ptr` |  | 읽던 자리의 다음을 채널에 적는다 |
| `set_mixer` |  | +05h bit0 = 노이즈, bit1 = 톤. 믹서는 1 = 끔 |
| `bitt` |  | R7의 톤 비트 |
| `bitn` |  | R7의 노이즈 비트 |
| `snd_init` |  | 파형을 넣고 모두 끈다 |
| `saw` |  | 31 x 10^(-0.15 x 단계): 포락선 모양 8의 한 바퀴 |

## game/01_objects_b.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_add_hl_a` | 0:40A4 | HL에 A(0~255)를 더한다. |
| `z_set_state` | 0:432E | 게임 상태를 A로 바꾼다. 단계 = 0, g_state_timer = 20h. |
| `z_terrain_solid_at` | 0:48FB | 화면 좌표의 지형이 막혀 있는지 검사한다. |
| `z_objA_upd_34` | 1:68EA | 타입 34h~39h(보스의 부속 판정 객체)의 공용 갱신. 보스가 나타나는 동안에는 판정을 끈다. |
| `z_objA_init_2C` | 1:69CC | 폭발(타입 2Ch)의 초기화. 모양 47h부터 3틱 간격으로 시작하고 폭발음을 낸다. 화면에는 소용돌이처럼 보인다. |
| `z_objA_upd_2C` | 1:6A4E | 폭발(타입 2Ch)의 갱신. 모양 47h~4Ah를 차례로 보여 준 뒤 객체를 해제한다. 화면에는 소용돌이처럼 보인다. |
| `z_obj_free` | 1:6A83 | 객체 A 하나(IX)를 해제한다. HL = IX로 두고 아래로 이어진다. 파괴: AF, B, DE, HL |
| `z_obj_free_hl` | 1:6A86 | 객체 A 하나(HL = 칸의 시작)를 비우고 잡고 있던 스프라이트 항목을 모두 반납한다. |
| `z_objA_upd_3A` | 1:6B0D | 타입 3Ah(일괄 파괴로 흩어지는 적)의 갱신. 10틱 뒤 폭발로 바뀐다. 입력: IX |
| `z_object_a_alloc` | 1:6D62 | 인자 0으로 객체 A를 만드는 입구. 입력: C = 타입, E = Y, D = X. 아래로 이어진다. |
| `z_object_a_alloc_with_param` | 1:6D64 | 객체 A를 하나 만든다: 빈 칸 찾기 → 스프라이트 항목 확보 → 필드 초기화 → 타입별 초기화. |
| `z_obj_load_motion_template` | 1:7071 | 움직임 템플릿 11바이트(HL)를 객체의 +07h~+11h에 복사한다. 파괴: AF, BC, DE, HL |
| `z_neg_vx` | 1:7097 | X 속도(+09h/0Ah)의 부호를 뒤집는다. 뱅크 2와 3에서 호출. |
| `z_neg_ay` | 1:709B | Y 가속도(+0Ch/0Dh)의 부호를 뒤집는다. 뱅크 2와 3에서 호출. |
| `z_neg_ax` | 1:709F | X 가속도(+0Eh/0Fh)의 부호를 뒤집는다. 뱅크 1, 2, 3에서 호출. |
| `z_anim_two_frames` | 1:70EF | 두 모양을 번갈아 보여 준다. 입력: IX, B = 첫 모양 번호, C = 카운터 마스크. 파괴: AF, B |
| `z_scroll_follow_y` | 1:710D | 객체를 배경과 함께 움직인다: Y += 이번 틱의 스크롤 픽셀 수. 입력: IX. 파괴: AF |
| `z_free_if_near_after_column_change` | 1:7117 | 열이 바뀐 직후(g_column_change_timer = 1~20h)라면 플레이어 가까이 생긴 객체를 없앤다. |
| `z_free_if_within_bc` | 1:7121 | 플레이어와의 Y 거리가 B보다 작고 X 거리가 C보다 작으면 객체를 해제한다. |
| `z_aim_velocity_at_point` | 1:7169 | 지정한 화면 좌표를 향하는 속도를 계산해 객체의 속도에 넣는다. |
| `z_aim_velocity_at_player` | 1:7187 | 플레이어를 향하는 속도를 계산해 객체의 속도에 넣는다. |
| `z_spawn_obj_b_kind_none` | 1:73BC | 표의 빈 종류가 오는 곳. 아무것도 하지 않는다. |
| `z_item_spawn` | 1:73E1 | 아이템을 내놓는다. 이미 한도만큼 가진 아이템이면 대신 점수 표시(객체 A 타입 2Fh)를 만든다. |
| `z_spawn_score_popup` | 1:73F4 | 점수 표시용 객체 A(타입 2Fh)를 만든다. 입력: D = X, E = Y. IX는 보존한다. |
| `z_obj_b_upd_none` | 1:75A6 | 표의 빈 종류가 오는 곳. 아무것도 하지 않는다. |
| `z_obj_b_free` | 1:75CC | 객체 B를 없앤다. 입력: IX = 객체. 호출: 뱅크 2, 3, 6의 객체 B 처리. 파괴: A, B, DE, HL |
| `z_obj_b_part_draw_none` (x) | 1:7661 | 부품 종류 1: 아무것도 그리지 않는다. |
| `z_obj_b_part_save_bg` | 1:7662 | 부품 종류 2: 부품이 덮을 화면 영역을 VRAM 페이지 1의 저장 칸에 복사한다. |
| `z_obj_b_part_copy_page1` | 1:7690 | 부품 종류 3과 8: VRAM 페이지 1의 그림을 화면에 그대로 복사한다. |
| `z_obj_b_part_copy_page1_transparent` | 1:7699 | 부품 종류 4: VRAM 페이지 1의 그림을 투명색(색 0)을 빼고 복사한다. |
| `z_obj_b_part_draw_scan_only` (x) | 1:76A2 | 부품 종류 5와 6: 76F8h의 검색으로 간다. EXX 없이 가므로 HL은 부품이 아니라 이 코드의 주소이다. |
| `z_obj_b_part_restore_bg` | 1:76A4 | 부품 종류 7: 저장해 둔 배경을 화면에 되돌리고 저장 칸을 반납한다. |
| `z_obj_b_part_draw_none_kind9` (x) | 1:76C4 | 부품 종류 9: 아무것도 하지 않는다. |
| `z_obj_b_part_draw_none_kind10` (x) | 1:76C5 | 부품 종류 0Ah: 아무것도 하지 않는다. 75FEh의 점프 대상이기도 하다. |
| `z_obj_b_part_fill_rect` | 1:76D0 | 부품 종류 0Bh: 사각형을 한 가지 색으로 칠한다. 원본 X 자리의 바이트가 색이다. |
| `z_obj_b_part_fill_ring` | 1:76DB | 부품 종류 0Ch: 배경 타일 링 버퍼의 사각형을 한 타일로 채운다. 원본 Y 자리의 바이트가 타일 번호이다. |
| `z_enemy_fire_at_obj` | 1:7807 | 객체의 현재 위치에서 탄을 쏜다. 탄 종류는 객체 타입으로 tbl_shot_kind_base에서 고른다. |
| `z_enemy_fire_params` | 1:7817 | 종류, 위치, 속도를 지정하여 적 탄을 쏜다. IX는 보존한다. |
| `z_shot1_setup_given_velocity` | 1:78D5 | 탄 종류 1의 초기화. enemy_shot_spawn이 이미 HL/DE로 받은 속도를 넣었으므로 할 일이 없다. |
| `z_shot2_setup_aimed` | 1:78D6 | 탄 종류 2의 초기화. 기본 속력 58h(+랭크)로 플레이어를 향하는 속도를 넣는다. |
| `z_shot3_setup_wall_pass_area13` | 1:78E0 | 탄 종류 3의 초기화. 지역 13h(스테이지 2의 보스 구역)에서만 탄이 지형을 통과하게 한다. 속도는 받은 값 그대로다. |
| `z_objA_30_init_motion` | 1:78EB | 아래로 떨어지면서 플레이어 쪽으로 가속하는 움직임을 넣는다. 탄 종류 4와 객체 타입 30h(뱅크 3 ADDBh)가 함께 쓴다. |
| `z_set_vy` | 1:792A | 객체의 Y 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 아래가 양수). 여러 뱅크에서 부른다. |
| `z_set_vx` | 1:7931 | 객체의 X 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 오른쪽이 양수). 여러 뱅크에서 부른다. |
| `z_item_fx_02_screen_clear` | 1:7F04 | 아이템 02h(붉은 잎): 화면의 적 일괄 파괴를 요청한다. 보유 칸은 늘리지 않는다. |
| `z_item_fx_0D_scroll_stop` | 1:7F0A | 아이템 0Dh(모래시계): 5Ah틱 동안 스크롤을 멈춘다. scroll_update가 타이머를 줄이고, 끝나면 원래 곡을 되살린다. |
| `z_item_fx_03_invincible` | 1:7F19 | 아이템 03h(항아리): 무적 타이머를 건다. 몸통 공격은 해제된다(두 효과는 함께 켜지지 않는다). |
| `z_item_fx_05_ram_invincible` | 1:7F1F | 아이템 05h(호리병): 몸통 공격 타이머를 건다. 무적은 해제된다. 아래 item_fx_set_timer_13로 이어진다. |
| `z_item_fx_set_timer_13` | 1:7F23 | 아이템 칸을 타이머로 써서 0Dh를 넣는다. 입력: C = 번호(03h, 05h, 07h). 07h의 칸(C868h)을 읽는 코드는 찾지 못함. |
| `z_item_fx_counter_01_0C` | 1:7F2D | 아이템 01h(신발, 이동 속도 단계)와 0Ch(효과를 읽는 코드 없음): 개수만 늘린다. |
| `z_item_fx_0A_0B_map` | 1:7F38 | 아이템 0Ah(지역 지도)와 0Bh(스테이지 지도): 사용 횟수를 늘리고 현재 스테이지의 비트를 켠다. |
| `z_item_fx_0E_warp_ticket` | 1:7F4B | 아이템 0Eh(나침반): 스테이지 이동권(g_warp_tickets)을 늘린다. |
| `z_item_fx_count_only` | 1:7F53 | 아이템 06h, 08h, 09h: 칸의 수만 늘린다. 09h는 g_keep_equip_stock(장비 유지)이다. |
| `z_item_fx_04_shot_power` | 1:7FA1 | 아이템 04h(붉은 벌레): 사격 단계를 올리고 탄 성능을 다시 정한다. 아래 shot_power_apply로 이어진다. |
| `z_shot_power_apply` | 1:7FA9 | 사격 단계에 맞는 동시 발사 수와 탄 수명을 정한다. 입력: g_shot_power. 파괴: A, DE, HL. |
| `z_objB_upd_01` | 2:801B | 객체 B 종류 1 갱신: 아래로 지나가는 스프라이트를 가린다. |
| `z_objB_upd_03` | 2:8025 | 객체 B 종류 3 갱신: 보스가 주는 영목(아이템 1Ch~20h)으로 열리는 문. |
| `z_objB_upd_02` | 2:8037 | 객체 B 종류 2 갱신: 숨은 영목(아이템 16h~1Bh)으로 열리는 문. |
| `z_objB_door_key_boss_room` | 2:8049 | 종류 4(보스 구역 입구) 상태 0: 아이템 10h~15h 칸을 골라 objB_door_wait_item으로 간다. |
| `z_objB_door_key_c8bc` | 2:804E | 종류 3 문 상태 0: 아이템 1Ch~20h 칸을 골라 objB_door_wait_item으로 간다. |
| `z_objB_door_key_c8a4` | 2:8053 | 종류 2 문 상태 0: 아이템 16h~1Bh 칸을 골라 바로 아래 objB_door_wait_item으로 이어진다. |
| `z_objB_door_wait_item` | 2:8056 | 현재 스테이지의 영목을 가졌으면 문의 상태를 1 올린다. 없으면 그대로 둔다. |
| `z_objB_door_open_anim` | 2:8064 | 문 상태 1: 단색 틈(부품 1)을 가운데에서 양쪽으로 넓혀 문이 열리는 모습을 만든다. |
| `z_objB_door_clear_terrain` | 2:808C | 문 상태 2: 문이 있던 자리의 지형을 타일 0으로 채워 지나갈 수 있게 한다. |
| `z_objB_door_st3_mask_sprites` | 2:80A2 | 문 상태 3(종류 2, 3): 열린 문 안쪽에 들어간 스프라이트를 계속 가린다. |
| `z_objB_upd_04` | 2:80A7 | 객체 B 종류 4 갱신: 보스 구역 입구. 숨은 영목(아이템 10h~15h)으로 열린다. |
| `z_objB_boss_door_st3_enter` | 2:80B9 | 보스 구역 입구 상태 3: 스프라이트를 가리면서, 플레이어가 문 안에 들어오면 지역을 옮긴다. |
| `z_clear_timed_item_effects` | 2:80CF | 시간제 아이템 효과(무적, 몸통 공격, 스크롤 정지)와 아이템 0Ch 칸을 모두 끈다. |
| `z_objB_upd_05` | 2:80F3 | 객체 B 종류 5 갱신: 보스 구역 출구(세계 지도의 화살표에 해당). |
| `z_objB_mask_sprites_in_rect` | 2:811C | 객체 B 근처의 사각형에 들어온 스프라이트를 가린다. 32개 전부를 검사하며 끝은 L_812D에 있다. |
| `z_objB_init_05` | 2:81AA | 객체 B 종류 5(보스 구역 출구) 생성: 부품을 싣고 위치, 관문 번호, 판정 상자를 정한다. |
| `z_objB_init_04` | 2:81E8 | 객체 B 종류 4(보스 구역 입구) 생성. 부품 0 = 스테이지 한자, 1 = 열리는 틈, 2 = 둘째 글자(추정). |
| `z_objB_init_01` | 2:8231 | 객체 B 종류 1(스프라이트 가림) 생성. 부품은 그림 한 개뿐이다. |
| `z_objB_init_02` | 2:8247 | 객체 B 종류 2와 3(영목 문) 생성. 두 종류가 함께 쓴다. |
| `z_object_b_place_by_param` | 2:8262 | 배치 인자로 표를 찾아 객체의 X와 부품 0의 그림 위치를 정한다. |

## game/02_player_states.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_player_st5_reset` | 2:869A | 상태 5: 상태를 0(걷기)으로 바꾸기만 한다. 단계(g_player_step)는 건드리지 않는다. |
| `z_player_st0_walk` | 2:86A5 | 상태 0(걷기): 버튼 B로 점프를 시작하고, 아니면 방향대로 움직인다. |
| `z_player_st4_swim` | 2:8709 | 상태 4(헤엄): 걷기와 비슷하지만 깊은 물(28h)에서는 점프할 수 없고 가장 느린 속도로 움직인다. |
| `z_player_st1_jump` | 2:875F | 상태 1(점프): 단계(g_player_step)로 바로 뒤의 표를 골라 뛴다. |
| `z_player_jump_st0_takeoff` | 2:876D | 점프 단계 0: 속도와 그림을 정하고 단계를 올린 뒤 같은 틱에 공중 처리로 이어진다. |
| `z_player_jump_st1_airborne` | 2:878E | 점프 단계 1: 중력을 적용하며 움직이다가 높이가 0 아래로 내려가면 착지 단계로 간다. |
| `z_player_jump_st2_touchdown` | 2:87AA | 점프 단계 2: 착지한 첫 틱. 점프할 때의 vx, vy로 한 번 더 움직이고 단계 3으로 간다. |
| `z_player_jump_st3_land_result` | 2:87BA | 점프 단계 3: 내린 곳에 따라 다음 상태를 정한다. 땅은 걷기, 물은 헤엄, 벽 속이면 사망. |
| `z_player_next_substate` | 2:87FA | 플레이어 상태 안의 단계를 1 올린다. 파괴: HL, F |
| `z_player_set_state` | 2:87FF | 플레이어 상태와 단계를 함께 바꾼다. 입력: L = 상태, H = 단계. |
| `z_player_st2_death` | 2:8803 | 상태 2(사망) 단계 0: 재시작 위치를 정하고 사망 연출을 시작한다. 단계 1은 player_death_wait에 있다. |
| `z_player_death_wait` |  | 상태 2(사망) 단계 1: 사망 그림을 넘기며 90틱을 기다린 뒤 플레이를 끝낸다. |
| `z_player_enter_drawn_in` |  | 상태 3(지형에 끌려감)으로 들어간다. 걷기와 점프에서 cond_player_drawn_in이 zero일 때 온다. |
| `z_player_st3_drawn_in` | 2:88C9 | 상태 3(지형에 끌려감). 단계 0 떨어짐, 1 몸이 아래부터 가려짐, 2 대기 뒤 관문 0으로 이동. |
| `z_player_shot15_init_then_move` | 2:91C2 | 무기 6(広)의 탄. 첫 틱에 발사 순번으로 속도를 정하고, 다음 틱부터 player_shot_move_xy로 움직인다. |
| `z_player_shot_move_stop_vx_at_wall` | 2:91E8 | 무기 3(散)의 좌우 탄. 이동한 뒤 두 틱 앞이 벽이면 x 속도를 0으로 해 벽을 따라 곧게 날게 한다. |
| `z_player_shot_move_xy` | 2:91ED | 탄을 x, y 속도로 옮긴다. 옮기기 전에 지금 자리의 지형(부서지는 타일, 벽)을 처리한다. |
| `z_player_shot_move_vertical` | 2:923C | 탄을 y 속도로만 옮기고, 새 자리가 탄을 막는 지형이면 없앤다(bit6 탄은 예외). |
| `z_player_shot_orbit_player` | 2:9258 | 무기 4(円)의 회전 탄. 매 틱 플레이어 주위 8자리를 차례로 돈다. 지형은 검사하지 않는다. |
| `z_player_shot_move_vert_break_tiles` | 2:9292 | 타입 2, 3, 4, 8: 위아래로 옮긴 뒤 아래로 이어져 부서지는 타일을 처리한다. |

## game/03_objects_b_formations.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_objB_upd_15` | 2:9577 | 객체 B 종류 15(새 조각상)의 매 틱 처리. 닿으면 메시지를 띄우고, 창이 닫힌 뒤 작은 적을 모두 터뜨린다. |
| `z_objB_statue_st0_wait_touch` | 2:9587 | 조각상 상태 0: 플레이어가 닿을 때까지 기다린다. |
| `z_objB_statue_st1_show_message` | 2:9590 | 조각상 상태 1: 메시지 번호를 정하고 게임 상태를 12h(메시지 창)로 바꾼다. 이미 본 메시지면 조각상만 없앤다. |
| `z_objB_statue_st2_remove_kill_enemies` | 2:95C4 | 조각상 상태 2: 메시지가 끝난 뒤 조각상을 해제하고 타입 1Bh 미만의 객체 A를 모두 폭발시킨다. |
| `z_objB_init_15` | 2:95CA | 객체 B 종류 15(새 조각상) 초기화. 호출: 뱅크 1 객체 B 초기화 표. |
| `z_objB_upd_12` | 2:95FD | 객체 B 종류 12, 13, 14(입 벌린 얼굴, HP 3)의 매 틱 처리. 부수면 아이템을 준다. 세 종류가 함께 쓴다. |
| `z_objB_face_st0_wait_onscreen` | 2:9616 | 얼굴 상태 0: Y가 08h~C7h에 들어오면 지형을 타일 0으로 덮고 상태 1로 간다. |
| `z_objB_face_st1_attack_cycle` | 2:962D | 얼굴 상태 1: 피해를 처리하고 대기 → 발사 준비 → 발사를 되풀이한다. +09h = 공격 단계(0~2), +06h = 타이머. |
| `z_objB_face_st2_wait_redraw` | 2:9697 | 얼굴 상태 2: 밀린 부품 처리가 없으면 부품 0을 요청해 저장해 둔 배경을 되돌린다. |
| `z_objB_face_st3_explode_reward` | 2:96A4 | 얼굴 상태 3: 폭발(타입 2Ch)을 만들고 보상을 준 뒤 사라진다. +41h = 보상 아이템 번호(0 = 없음). |
| `z_objB_init_12` | 2:9731 | 객체 B 종류 12, 13, 14(입 벌린 얼굴) 초기화. 호출: 뱅크 1 객체 B 초기화 표(세 종류 공용). |
| `z_objB_upd_08` | 2:97AA | 객체 B 종류 8(뿔 달린 거대한 가면, HP 8)의 매 틱 처리. |
| `z_objB_mask_st0_track_and_fire` | 2:97CD | 가면 상태 0: 피해와 눈동자를 처리하고 타입 2Ah를 3발씩 쏜다. +09h = 공격 단계(0~3), +17h = 원거리 공격 중. |
| `z_objB_mask_st1_break` | 2:98C2 | 가면 상태 1: 부서진 그림(부품 2)을 그리게 하고 효과음과 점수를 준다. 다음 틱의 상태 2에서 해제된다. |
| `z_objB_init_08` | 2:98D4 | 객체 B 종류 8(거대한 가면) 초기화. 호출: 뱅크 1 객체 B 초기화 표. |
| `z_objB_upd_10` | 2:9925 | 객체 B 종류 10(숨은 영목 霊木)과 16(마음의 구슬 こころのたま)의 매 틱 처리. |
| `z_objB_upd_11` | 2:9934 | 객체 B 종류 11(보유 여부를 보지 않는 숨은 아이템)의 매 틱 처리. 한 틱 기다린 뒤 아이템을 놓고 사라진다. |
| `z_objB_init_16` | 2:9957 | 객체 B 종류 16(숨은 마음의 구슬) 초기화. 아이템 번호 = 24h + 인자의 하위 니블. 호출: 뱅크 1 객체 B 초기화 표. |
| `z_objB_init_10` | 2:9967 | 객체 B 종류 10(숨은 영목) 초기화. 아이템 번호 = 10h + 인자의 하위 니블. 호출: 뱅크 1 객체 B 초기화 표. |
| `z_objB_init_11` | 2:9977 | 객체 B 종류 11(숨은 아이템) 초기화. 호출: 뱅크 1 객체 B 초기화 표, 위의 종류 10과 16. |
| `z_formation01_init_8_slots` | 2:9AB7 | 편대 종류 1: 편대 슬롯 8개에 타입 02h를 한 마리씩, 표에 정한 자리로 예약한다. |
| `z_formation02_init` | 2:9B73 | 편대 종류 2(타입 03h 한 마리) 초기화. X는 배치 인자의 상위 니블에서 온다. 호출: 뱅크 1 formation_init_table. |
| `z_formation04_init` | 2:9D44 | 편대 종류 4(타입 06h 두 마리) 초기화. 입력: IX = 편대 슬롯. 파괴: BC, DE, HL |
| `z_formation05_init` | 2:9DE9 | 편대 종류 5(타입 07h 한 마리) 초기화. 아래 formation_init_common으로 이어진다. 호출: 뱅크 1 formation_init_table. |
| `z_formation_init_common` | 2:9DEC | 편대 슬롯의 공용 초기화. 템플릿을 복사하고 배치 인자를 X와 드롭 번호로 나눈다. |
| `z_formation06_init` | 2:9FEB | 편대 종류 6(타입 0Ah 뱀 머리 한 마리) 초기화. X는 배치 인자의 상위 니블에서 온다. 호출: 뱅크 1 formation_init_table. |
| `z_formation07_init_objA0C` | 3:A10C | 편대 종류 7의 초기화: 타입 0Ch 하나를 예약한다. 뱅크 1 formation_init_table에서 온다. |
| `z_formation08_init_objA0D` | 3:A312 | 편대 종류 8의 초기화: 타입 0Dh 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table. |
| `z_formation09_init_objA0F` | 3:A44B | 편대 종류 9의 초기화: 타입 0Fh 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table. |
| `z_formation10_init_objA10_x4` | 3:A5E1 | 편대 종류 10의 초기화: 편대 슬롯을 쓰지 않고 타입 10h 네 개를 바로 가로로 늘어놓는다(간격 10h픽셀, Y = 0). |
| `z_objA_init_08` (x) | 3:A5F9 | 타입 08h의 초기화. 아무것도 하지 않는다. 쓰이지 않는 타입이다(스프라이트 수도 0). |
| `z_objA_upd_08` | 3:A5FA | 타입 08h의 매 틱 갱신. 아무것도 하지 않는다. |
| `z_formation11_init_objA11` | 3:A6AC | 편대 종류 11의 초기화: 타입 11h 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table. |
| `z_formation12_init_objA15` | 3:A919 | 편대 종류 12의 초기화: 타입 15h 하나를 예약한다. 입력: IX = 편대 슬롯. 호출: 뱅크 1 formation_init_table. |
| `z_formation13_init_objA17` | 3:A9E4 | 편대 종류 13: 타입 17h 한 마리를 내보내는 편대 슬롯을 만든다. |
| `z_formation14_init_objA18` | 3:AA59 | 편대 종류 14: 플레이어의 X에서 타입 18h 하나를 내보내는 편대 슬롯을 만든다. |
| `z_formation15_init_objA19` | 3:AA61 | 편대 종류 15: 플레이어의 반대쪽 절반에서 타입 19h 하나를 내보내는 편대 슬롯을 만든다. |
| `z_formation16_init_objA1A` | 3:AA7C | 편대 종류 16: 플레이어의 반대쪽 절반에서 타입 1Ah 하나를 내보내는 편대 슬롯을 만든다. |
| `z_objA_init_18` | 3:AA84 | 타입 18h의 초기화: 다가오며 타입 30h를 떨어뜨리는 적. 붉은 병사로 보이며 스테이지 5에 나온다. |
| `z_objA_init_19` | 3:AAAA | 타입 19h의 초기화: 다가오며 총을 쏘는 적. 무장한 해골로 보이며 스테이지 4, 5에 나온다. |
| `z_obj_a18_init_common` | 3:AAB1 | 타입 18h, 19h, 1Ah의 공통 초기화. 이동값과 상자를 넣고, 랭크에 따라 공격 간격과 이동 시간을 정한다. |
| `z_objA_upd_18` | 3:AB03 | 타입 18h와 19h의 갱신: 벽과 추적을 처리하고 상태별로 분기한다. |
| `z_walker_st0_accel_down` | 3:AB12 | 상태 0: Y 가속으로 아래쪽 속도를 붙인다. 시간이 되면 가속을 뒤집어 감속 상태로 넘긴다. |
| `z_walker_st1_decel_then_stop` | 3:AB24 | 상태 1: 감속한다. 시간이 되면 이동과 가속을 멈추고 48틱 동안 서 있는 상태로 넘긴다. |
| `z_walker_st2_stand_attack` | 3:AB3B | 상태 2: 48틱 서서 공격한다. 끝나면 이동을 다시 켜고 상태 0으로 돌아간다. |
| `z_objA_init_2F` | 3:AC4E | 타입 2Fh의 초기화: 아이템이 이미 한도일 때 아이템 대신 나오는 점수 표시. 숫자 그림으로 보인다. |
| `z_objA_upd_2F` | 3:AC6F | 타입 2Fh의 갱신: 8틱 동안 떠오르고(상태 0), 멈춰서 24틱 더 보인 뒤(상태 1) 사라진다. 입력: IX = 객체. |
| `z_objA_init_2D` | 3:AC8F | 타입 2Dh(아이템 06h, 자원 +10)와 2Eh(아이템 08h, 자원 +1)의 공용 초기화. 붉은 깃털로 보인다. |
| `z_objA_upd_2D` | 3:ACD5 | 타입 2Dh/2Eh의 갱신: 좌우로 흔들리게 하고, 플레이어와 닿으면 자원을 준다. 입력: IX = 객체. |
| `z_objA_init_34` | 3:AF1D | 타입 34h의 초기화: 보스 3의 짝 객체(플레이어와 부딪치는 몸통 상자). 입력: IX = 객체. |
| `z_objA_init_35` | 3:AF22 | 타입 35h의 초기화: 보스 2의 짝 객체. |
| `z_objA_init_36` | 3:AF27 | 타입 36h의 초기화: 보스 4의 짝 객체. |
| `z_objA_init_37` | 3:AF2C | 타입 37h의 초기화: 보스 5의 짝 객체. |
| `z_objA_init_38` | 3:AF31 | 타입 38h의 초기화: 보스 6의 짝 객체. |
| `z_objA_init_39` | 3:AF36 | 타입 39h의 초기화: 보스 1의 짝 객체. 끝의 L_AF39는 34h~39h가 같이 쓴다. |
| `z_kill_small_enemies` | 3:AF5C | 화면의 일반 적(타입 01h~1Ah)을 모두 폭발로 바꾼다. 점수와 아이템은 주지 않는다. 파괴: AF, BC, DE, HL, IX. |
| `z_burst_8way` | 3:B625 | IX 객체를 지우고 그 자리에서 적 탄을 8방향으로 쏜다. |

## game/04_objects_b_items.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_objB_upd_06` | 3:BD08 | 객체 B 종류 6 갱신: 순간이동 블록 한 쌍. 입력: IX = 객체. 호출: 뱅크 1의 객체 B 갱신 표. |
| `z_objB_init_06` | 3:BDB5 | 객체 B 종류 6 초기화: 순간이동 블록 한 쌍을 만든다. 처음에는 아무것도 그리지 않아 보이지 않는다. |
| `z_add_score` (x) | 0:4815 | 점수에 HL을 더한다(이진, 100점 단위). 누적 1000(= 100,000점)마다 잔기를 1 늘린다. |
| `z_gate_warp` | 1:6077 | 문이나 출구 객체에 닿았을 때 그 객체가 가리키는 지역으로 이동을 예약한다. |
| `z_gate_warp_by_index` | 1:607A | 관문 번호로 도착지 기록을 찾아 재시작 기록에 복사하고 지역 변경을 요청한다. |
| `z_obj_b_list_terminate` | 1:61CD | 파트나 충돌 상자 목록의 다음 자리에 0을 써서 목록을 끝낸다. |
| `z_obj_turn_into_explosion` | 1:699D | 객체를 폭발(타입 2Ch)로 바꾼다. 스프라이트를 모두 반납한 뒤 2장을 다시 예약하고 아래로 이어진다. |
| `z_copy6_to_ix` | 1:7068 | 템플릿 6바이트(HL)를 IX가 가리키는 곳에 복사한다. 파괴: BC, DE, HL |
| `z_obj_set_hitbox_kind3` (x) | 1:707E | 판정 상자를 넣되 판정 종류를 3(없음)으로 둔다. 입력과 파괴는 obj_set_hitbox와 같다. 뱅크 3에서 호출. |
| `z_player_shot_add_y_velocity` | 2:9244 | 탄의 y에 y 속도를 더한다 (8.8). |
| `z_player_shot_terrain_interact` | 2:9295 | 탄이 있는 타일과 바로 아래 타일을 보고, 부서지는 지형을 다른 타일로 바꾼다. |
| `z_ring_fill_tile_rect` (x) | 1:631A | 지도 링 버퍼의 직사각형을 한 가지 타일로 채운다. VRAM은 바꾸지 않는다. |
| `z_add_de_a` | 0:40A9 | DE에 A(0~255)를 더한다. add_hl_a의 DE판. |
| `z_set_state_from_b` | 0:43ED | 상태를 B로 바꾼다. 입력: B = 새 상태. 단계와 타이머는 set_state가 정한다. 뱅크 2, 6, 9에서도 부른다. |
| `z_read_word_table_de` (x) | 0:486C | DE가 가리키는 워드 표에서 A번째 항목을 읽는다. |
| `z_read_word_table_hl` | 0:4875 | HL이 가리키는 워드 표에서 A번째 항목을 읽는다. 아래로 이어진다. |
| `z_screen_to_ring_addr` (x) | 0:48BF | 화면 좌표의 타일이 든 지도 링 버퍼 주소를 구한다. 세로 스크롤을 더하고 아래로 이어진다. |
| `z_terrain_shot_block_at` (x) | 0:4906 | 화면 좌표의 지형이 탄을 막는지 검사한다. |
| `z_terrain_attr_at` | 0:4913 | 화면 좌표에 있는 배경 타일의 지형 속성을 읽는다. |
| `z_cp_hl_de` | 0:4921 | HL과 DE를 부호 없는 16비트로 비교한다. carry = HL < DE, zero = 같음. |
| `z_collision_all` | 0:5CE1 | 플레이어와 탄의 판정 상자를 목록에 넣고 모든 대상과 충돌을 검사한다. |
| `z_player_in_rect_of_obj` | 1:610C | 플레이어가 객체에 딸린 사각형 안에 있는지 검사한다. |
| `z_obj_b_init_slot` | 1:6134 | 객체 B 한 칸(80h바이트)을 초기화한다. 종류를 쓰고 나머지는 0, Y는 F8h(화면 바로 위)로 둔다. |
| `z_obj_b_load_part` | 1:6160 | 객체 B의 첫 그림 조각(파트 0, +20h~+27h)을 원본 기록에서 채운다. |
| `z_obj_b_load_hitbox` | 1:6184 | 객체 B의 첫 충돌 상자(+50h~+57h)를 원본 기록에서 채운다. |
| `z_obj_b_load_next_part` | 1:61A3 | 객체 B의 다음 그림 조각 하나를 8바이트 그대로 복사한다. |
| `z_objB_flush_pending_parts` | 1:623C | 그리기를 미룬 파트 가운데 화면 안에 다 들어온 것을 그리게 한다. |
| `z_objB_part0_flush_if_visible` | 1:6258 | 파트 0이 그릴 수 있는 높이에 있으면 그리기를 요청하고 대기 비트를 지운다. |
| `z_objB_part1_flush_if_visible` | 1:6277 | 파트 1(+28h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit6이다. |
| `z_objB_part2_flush_if_visible` | 1:6296 | 파트 2(+30h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit5이다. |
| `z_objB_part3_flush_if_visible` | 1:62B5 | 파트 3(+38h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit4이다. |
| `z_objB_touch_damage_player` | 1:62D4 | 객체 B가 맞은 결과로 피해량을 구하고, 플레이어와 닿았으면 플레이어의 피격 허용 횟수도 1 줄인다. |
| `z_objB_hit_damage_lookup` | 1:62E0 | 맞은 결과에서 가장 낮은 비트를 찾아 그에 해당하는 피해량을 고르고, 상자 5개의 결과를 지운다. |
| `z_ring_set_tile` (x) | 1:630B | 화면 좌표에 해당하는 지도 링 버퍼 칸의 타일 번호를 바꾼다. VRAM은 바꾸지 않는다. |
| `z_column_wrap_check` | 1:6506 | 플레이어가 화면 왼쪽·오른쪽 끝에 닿으면 같은 스테이지의 옆 열로 이동을 예약한다. 열 0~2는 좌우로 이어진다. |
| `z_restart_record_mark_clear` | 1:6588 | 열 변경 기록의 표시를 지운다. 먼저 부르는 noop_hook_restart_mark는 빈 루틴이다. |
| `z_noop_hook_restart_mark` | 1:6591 | 아무 일도 하지 않는 빈 루틴이다. restart_record_mark_clear만 부른다. |
| `z_area_from_stage_column` | 1:65F3 | 스테이지와 열로 일반 지역 번호를 구한다: (스테이지 - 1) x 3 + 열 |

## game/05_enemy_common.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_enemyA_update_all` | 1:6819 | 객체 A(적·보스·폭발 등)의 한 틱 처리: 먼저 새 객체를 만들고, 아래로 이어져 10칸을 갱신한다. |
| `z_enemyA_update_slots` | 1:681C | 객체 A 10칸을 차례로 갱신한다. 새로 만들지는 않는다. |
| `z_obj_copy_pos_to_prev_slot` | 1:6862 | 객체의 Y와 X 정수부를 바로 앞 칸(IX-80h)의 객체에 복사한다. +68h bit0이 켜진 객체가 매 틱 쓴다. |
| `z_enemyA_dispatch` | 1:686F | 타입별 갱신 루틴으로 분기한다. 입력: IX. 처리 루틴의 ret은 enemyA_update_slots로 돌아간다. |
| `z_obj_apply_accel` | 1:68F7 | 속도에 가속도를 더한다(16비트, 8.8 고정소수점). 입력: IX. 파괴: DE, HL, F |
| `z_obj_apply_velocity` | 1:691E | 좌표에 속도를 더한다. Y를 갱신한 뒤 DE = X 속도로 아래 obj_add_de_to_x에 이어진다. |
| `z_enemyA_on_hit` (x) | 1:6945 | 피격 플래그가 있는 객체 A의 피해를 계산하고, 격파됐으면 점수·아이템·폭발을 처리한다. |
| `z_obj_apply_damage` (x) | 1:69F3 | 피격 플래그를 읽어 지우고 체력에서 피해를 뺀다. 출력: carry = 1이면 격파. 파괴: AF, B |
| `z_obj_free_if_offscreen` | 1:6A72 | 화면 밖으로 나간 객체를 해제한다. 조건: Y >= E3h, X >= F8h, X < 07h 가운데 하나. |
| `z_obj_update_colors` | 1:6A9F | 점멸 표시에 맞춰 스프라이트 색을 지우거나 타입의 원래 색으로 되돌린다. 입력: IX. 파괴: AF, B, DE, HL |
| `z_obj_set_colors` | 1:6EF3 | 객체 타입의 색 목록을 찾아 아래 obj_write_sprite_colors로 이어진다. |
| `z_obj_write_sprite_colors` | 1:6EF9 | 색 목록(DE)을 스프라이트마다 한 바이트씩 항목의 색 칸(+25h부터 5바이트 간격)에 쓴다. |
| `z_obj_screen_clear_convert` | 1:6AC1 | 적 일괄 파괴: 보이는 일반 적을 플레이어 반대쪽으로 흩어지는 객체(타입 3Ah)로 바꾼다. |
| `z_enemy_shot_apply_shapes` | 1:6B18 | 적 탄 8칸의 모양을 반영한다. 아래 enemyA_apply_shapes와 루프를 같이 쓴다. 호출: 뱅크 0 5C8Ah, 5CCFh. |
| `z_enemyA_apply_shapes` | 1:6B1F | 객체 A 10칸 가운데 살아 있는 칸마다 sprite_shape_apply를 부른다. 파괴: AF, BC, DE, HL |
| `z_sprite_shape_apply` | 1:6B34 | 객체의 모양 번호(+10h)에 맞춰 스프라이트마다 {Y 차이, X 차이, 패턴 번호}를 채운다. |
| `z_enemy_shot_sprites_to_sat` | 1:6BD1 | 적 탄 8칸을 스프라이트 속성·색 버퍼에 쓴다. 패턴 번호를 그대로 쓰도록 C = 0으로 둔다. |
| `z_enemyA_sprites_to_sat` | 1:6BDA | 객체 A 10칸을 스프라이트 속성·색 버퍼에 쓴다. 파괴: AF, BC, DE, HL과 HL' |
| `z_obj_sprites_to_sat` | 1:6BF1 | 객체 하나의 스프라이트를 속성 버퍼(Y, X, 패턴)와 색 버퍼(16줄)에 쓴다. |
| `z_object_a_alloc_deferred` | 1:6C65 | 예약된 객체 A 생성 요청이 있으면 처리한다. 요청 = 타입(C4C2h), Y·X(C4C3h), 인자(C4C5h). |
| `z_object_a_spawners` | 1:6C7F | 한 틱의 객체 A 생성 처리: 예약 요청 → 자동 출현 → 편대 목록 → 편대 슬롯 10개. |
| `z_formation_list_step` | 1:6CA0 | 새 타일 행이 나온 틱에 지역의 편대 목록(뱅크 9)을 읽어, 스크롤 위치가 맞는 편대를 시작한다. |

## game/06_spawn.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_formation_read_entry` | 1:6CFA | 편대 목록의 3바이트 항목을 읽는다. 입력: DE = 항목. 뱅크 9가 A000h 창에 있어야 한다. |
| `z_formation_find_free_slot` | 1:6D10 | 빈 편대 슬롯을 찾는다. 출력: 있으면 Z와 HL = 슬롯, 없으면 NZ. 파괴: A, B, DE, HL |
| `z_formation_init_dispatch` | 1:6D1F | 편대 종류별 초기화 루틴으로 분기한다. 입력: IX = 편대 슬롯, g_scratch = 종류(1~16), IX+06h = 인자. |
| `z_formation_slot_tick` | 1:6D46 | 편대 슬롯 하나를 진행한다. 타이머가 다 되면 남은 수를 줄이고 적 하나를 만든다. |
| `z_obj_set_sprite_sat_slot` (x) | 1:6F10 | 생성 중인 객체(E803h)의 스프라이트 E번 항목에 속성표 위치 D를 적는다. 파괴: AF (HL은 보존) |
| `z_rank_update` | 1:7047 | 난이도 랭크를 다시 계산한다: g_rank = min(15, g_stage_change_count + 무기별 값). 파괴: AF, C, HL |
| `z_obj_set_hitbox` (x) | 1:7082 | 판정 상자 4바이트(HL)를 객체의 +70h~+73h에 넣고 판정 종류(+74h)를 0으로 둔다. |
| `z_neg_vy` | 1:7093 | Y 속도(+07h/08h)의 부호를 뒤집는다. 입력: IX. 파괴: AF, DE, HL. 네 입구가 70A1h를 같이 쓴다. 뱅크 3에서 호출. |
| `z_abs_dy_player` (x) | 1:70B1 | 플레이어와 객체의 Y 거리를 구한다. 입력: IX. 출력: A = /g_player_y - 객체 Y/. 파괴: F |
| `z_abs_dx_player` (x) | 1:70BB | 플레이어와 객체의 X 거리를 구한다. 입력: IX. 출력: A = /g_player_x - 객체 X/. 파괴: F |
| `z_cmp_player_y` | 1:70CD | 플레이어와 객체의 Y를 비교한다. 입력: IX. 출력: carry = 플레이어가 위쪽(Y가 작음), Z = 같음. 파괴: A |
| `z_anim_colors` | 1:70FD | 두 색 목록을 번갈아 적용한다. 입력: IX, B = 카운터 마스크, DE = 다른 색 목록. 파괴: AF, B, DE, HL |
| `z_bounce_x_between` | 1:7191 | 객체가 좌우 한계를 넘으면 X 속도를 화면 안쪽 방향으로 정한다. 한계 안이면 그대로 둔다. |
| `z_autospawn_update` | 1:71AD | 지역 구간마다 정해진 비트에 따라 적 무리를 주기적으로 내보낸다(자동 출현). |
| `z_autospawn_type01` | 1:720A | bit0: 타입 01h 4마리를 내보낸다. X는 플레이어의 반대쪽(30h 또는 D0h)이다. |
| `z_autospawn_type09` | 1:723C | bit1: 타입 09h 4마리를 내보낸다. X는 tbl_autospawn_x에서 차례로 고른다. |
| `z_autospawn_type0E` | 1:7258 | bit2: 타입 0Eh 4마리를 내보낸다. X와 무리 번호는 타입 01h와 같은 코드(7210h)로 정한다. |
| `z_autospawn_type12` | 1:7260 | bit3: 타입 12h 5마리를 내보낸다. 슬롯의 X는 0 그대로이며 타입 12h의 초기화가 X를 정한다. |
| `z_autospawn_tick_alloc_slot` | 1:728D | 자동 출현 타이머를 줄이고, 0이 되면 7바이트 기록을 빈 편대 슬롯에 복사한다. |
| `z_autospawn_type13` | 1:726A | bit4: 타입 13h 5마리를 내보낸다. X는 g_autospawn_x_idx2로 차례로 고른다. |
| `z_autospawn_timers_reset_on_section` | 1:72A7 | 새 타일 행이 나온 틱이고 스크롤 위치가 32의 배수이면 자동 출현 타이머를 초기화한다. |
| `z_autospawn_timers_reset` | 1:72B2 | 자동 출현 타이머 6개(D430h~D435h)를 모두 20h로 맞춘다. |
| `z_spawn_update` | 1:72EB | 객체 B의 생성을 매 틱 처리한다. 따로 요청이 있으면 그것을, 없으면 배치 목록을 본다. |
| `z_spawn_check_new_row` | 1:7306 | 새 타일 행이 나온 틱에만 배치 목록을 확인한다. |
| `z_spawn_replay_at_pos` | 1:7321 | 배치 목록에서 현재 위치와 같은 항목을 모두 생성하고, 이미 지난 항목은 건너뛴다. |
| `z_spawn_obj_b_by_kind` | 1:735F | 종류에 맞는 빈 칸을 찾아 IX로 잡고 종류별 초기화 루틴으로 점프한다. |
| `z_spawn_object` | 1:7350 | 배치 항목의 상위 바이트에서 종류를 꺼내 객체 B를 만든다. |
| `z_item_spawn_kind` (x) | 1:73FE | 아이템 번호에 따라 객체 A 또는 배경에 그리는 타일 아이템을 만든다. |
| `z_item_spawn_tile_check` (x) | 1:7434 | 아이템(16x16)이 덮을 타일 2x2칸 가운데 타일 0이 있으면 놓지 못하게 한다. |
| `z_item_find_free_slot` (x) | 1:749D | 아이템 배열(16칸, 칸마다 10h바이트)에서 빈 칸을 찾는다. |
| `z_obj_b_find_free_slot_d300` | 1:74AC | 종류 1~5가 쓰는 객체 B의 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다. |

## game/07_objects_b_engine.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_obj_b_find_free_slot` | 1:74B3 | 객체 B의 0~5번 칸에서 빈 칸을 찾는다. |
| `z_spawn_entry_compare_pos` | 1:752F | 배치 항목의 9비트 위치를 현재 위치와 비교한다. |
| `z_enemyB_update_all` | 1:7537 | 객체 B 8칸을 차례로 갱신한다. |
| `z_enemyB_update` | 1:754E | 객체 B 하나를 스크롤만큼 내리고 종류별 갱신 루틴으로 점프한다. |
| `z_enemyB_draw_all` | 1:7601 | 객체 B 8칸의 그림 부품 가운데 다시 그릴 것을 그린다. |
| `z_obj_b_draw_parts` (x) | 1:7618 | 객체 B 하나의 부품(최대 4개)을 훑어 다시 그리기 표시(bit7)가 있는 것만 그린다. 입력: HL = 객체. |
| `z_obj_b_part_draw_dispatch` (x) | 1:763F | 부품 종류의 하위 4비트로 그리기 방법을 골라 점프한다. 다시 그리기 표시(bit7)는 여기서 지워진다. |
| `z_bg_save_alloc_vram_pos` | 1:7701 | 16x16 배경 저장 칸을 하나 잡고 그 칸의 VRAM 위치를 구한다. |
| `z_bg_save_vram_pos_from_ix40` (x) | 1:7707 | 객체 B의 +40h(1~8)를 저장 칸 번호로 삼아 VRAM 위치를 구한다. 호출: obj_b_part_save_bg. |
| `z_bg_save_slot_alloc` | 1:771C | 배경 저장 칸 24개를 뒤(CB97h)에서부터 살펴 빈 칸을 잡는다. |
| `z_obj_b_part_read_copy_params` (x) | 1:7739 | 부품의 필드를 VDP 복사에 쓸 값으로 바꾼다. |
| `z_enemy_shot_update_all` | 1:7755 | 적 탄 8개를 움직이고, 지형에 막히거나 화면을 벗어난 탄을 없앤다. |

## game/08_enemy_shots_math.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_enemy_shot_spawn` | 1:7845 | 적 탄 하나를 만든다. 빈 칸과 빈 스프라이트를 잡아 필드를 채우고 종류별 속도 설정으로 점프한다. |
| `z_calc_aimed_velocity` | 1:7946 | 기본 속력 58h로 플레이어 조준 속도를 구한다. 아래 calc_aimed_velocity_with_speed로 이어진다. |
| `z_calc_aimed_velocity_with_speed` (x) | 1:7948 | 객체에서 플레이어로 향하는 속도를 구한다. |
| `z_aim_velocity_from_angle` (x) | 1:795C | 구해 둔 각도와 부호로 속도 두 성분을 만든다. aim_velocity_at_point(7169h)도 부른다. |
| `z_calc_aim_angle_to_player` (x) | 1:7995 | 점(D = X, E = Y)에서 플레이어로 향하는 각도를 구한다. 목표 좌표를 채우고 calc_aim_angle_to_point로 이어진다. |
| `z_calc_aim_angle_to_point` (x) | 1:79A1 | 점(D = X, E = Y)에서 목표(E80Bh = X, E80Ah = Y)로 향하는 각도를 표로 구한다. 파괴: AF, BC, E, HL. |
| `z_neg_de` (x) | 1:79E9 | DE의 부호를 바꾼다(2의 보수). 파괴: A. 뱅크 3에서도 부른다. |
| `z_scale_speed_by_sine` (x) | 1:79F1 | 속력에 사인값을 곱해 속도로 바꾼다. DE = (g_scratch × E) >> 5. |
| `z_mul8_h_by_e` (x) | 1:7A03 | 8비트 곱셈. HL = H × E. 파괴: B, D(= 0), F. |

## game/09_items.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_item_update_all` | 1:7B13 | 아이템 16칸을 갱신한다. play_update가 충돌 판정(collision_all) 다음에 부른다. 파괴: AF, BC, DE, HL. |
| `z_item_state_step` | 1:7B31 | 아이템의 상태를 한 단계 처리한다. 입력: HL = 아이템 칸(+0), C = 상태. |
| `z_item_state2_show_icon` | 1:7B5E | 상태 2: 아이템 그림을 그리고 상태 3(대기)으로 넘긴다. 입력: HL = 아이템 칸(+0). |
| `z_item_draw_icon` | 1:7B66 | 아이템 그림 하나를 화면에 그린다. 입력: A = 아이템 번호(그림 = 번호 + 1Fh), HL = 아이템 칸 + 1. |
| `z_item_scroll_or_despawn` | 1:7BDC | 스크롤에 맞춰 아이템을 내리고, 화면 아래로 나가면 없앤다. 입력: HL = 아이템 칸(+0). |
| `z_probe_add_player` | 1:7BFC | 충돌 판정 점 목록(g_probes)에 플레이어의 점 3개를 넣는다. collision_all이 매번 처음에 부른다. |

## game/10_collision.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_probe_add_shots` | 1:7C33 | 판정 점 목록에 살아 있는 플레이어 탄의 위치를 차례로 넣고 FFh로 끝낸다. |
| `z_probe_vs_box` (x) | 1:7D21 | 판정 점 하나가 상자 안에 있는지 검사한다. |
| `z_player_hit_allowance_dec` (x) | 1:7D5D | 남은 피격 횟수(g_player_hp)를 1 줄인다. exx로 HL을 보존한다. objA_vs_probes가 접촉한 점마다 부른다. |
| `z_player_shots_mark_hit` (x) | 1:7D75 | 무언가에 맞은 플레이어 탄을 없앨 탄으로 표시한다. collision_all의 마지막 단계다. |
| `z_objA_vs_probes` (x) | 1:7DB1 | 객체 A의 판정 상자(+70h)를 판정 점들과 비교한다. 입력: HL = 객체(+0). 출력: IX = 객체, C' = 피격 플래그. |
| `z_objA_apply_hit_flags` (x) | 1:7E20 | 객체 A에 피격을 적용한다. 입력: IX = 객체, C = 피격 플래그(bit0, 1, 3 탄의 피해, bit2 플레이어 접촉). |
| `z_snake_redirect_hit_keep_ix` (x) | 2:9F9F | IX를 보존하고 snake_redirect_hit을 부른다. 입력: IX = 뱀 머리(타입 0Ah). 파괴: AF, BC, DE, HL, IY |
| `z_collide_items` (x) | 1:7E6F | 플레이어가 닿은 아이템을 줍는다. collision_all에서 부른다. 사망 상태(2)면 아무것도 하지 않는다. |
| `z_item_check_pickup` (x) | 1:7E9B | 아이템 하나가 플레이어에 닿았는지 보고, 닿았으면 효과를 적용하고 1점을 더한다. |
| `z_item_pickup` (x) | 1:7EBE | 아이템을 주웠을 때의 처리. 입력: HL = 아이템 칸 + 3. 상태를 4로 바꾸어 다음 갱신에서 지워지게 한다. |
| `z_item_count_inc` (x) | 1:7F5B | 아이템 칸을 한도 안에서 1 늘린다. 입력: C = 번호. |
| `z_item_check_limit` (x) | 1:7F62 | 아이템을 더 가질 수 있는지 본다. 입력: C = 번호(1부터). 출력: carry = 1이면 한도 미만, HL = 칸 주소. 파괴: A, B, DE. |
| `z_noop_hook_item_counter` (x) | 1:7F78 | 내용이 없는 루틴. item_fx_counter_01_0C가 개수를 늘렸을 때 부른다. |
| `z_bit_mask_from_index` (x) | 1:7FCA | 번호를 비트값으로 바꾼다. 입력: B = 번호(1부터). 출력: A = 1 << (B - 1), B = 0. |
| `z_collide_enemy_shots` (x) | 1:7FD0 | 적 탄 8칸이 플레이어에 맞았는지 검사한다. collision_all에서 부른다. |
| `z_enemy_shot_hit_player_check` (x) | 2:8002 | 적 탄 하나가 플레이어에 닿았는지 보고, 닿았으면 탄을 지우고 g_player_hp를 1 줄인다. |
| `z_obj_b_get_pos_de` | 2:8126 | 객체 B의 위치를 읽는다. 출력: D = +5(X), E = +3(Y). 객체 B 처리 루틴 여러 곳이 부른다. |
| `z_mask_sprite_lines_in_rect` | 2:8146 | 스프라이트 하나가 사각형과 겹치면 겹친 줄의 색을 0(투명)으로 만든다. |
| `z_tile16_index_to_sheet_xy` | 2:819B | 16x16 그림 칸 번호를 그림 시트(VRAM 페이지 1)의 좌표로 바꾼다. 한 줄에 16칸이고 Y 90h에서 시작한다. |
| `z_player_update` | 2:8600 | 플레이어의 한 틱: 상태 처리, 타이머와 사망 판정, 화면 좌표, 스프라이트, 안전 위치 기록. |

## game/11_player.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_player_state_dispatch` | 2:8672 | 플레이어 위치의 지형 속성을 읽어 두고 g_player_state에 맞는 처리로 뛴다. |
| `z_player_set_restart_after_death` | 2:882C | 사망 뒤 재시작할 위치를 정한다. 뱅크 6의 암호 만들기에서도 부른다. |
| `z_mod_192` | 2:8884 | 스크롤 위치를 0~191로 맞춘다. 지도 한 바퀴 = 48블록 x 4행 = 192행. |
| `z_player_timers_and_death_check` | 2:8967 | 무적과 몸통 공격 타이머를 줄이고, 둘 다 없을 때 HP가 음수면 사망 상태로 바꾼다. |
| `z_player_save_return_record` | 2:89C8 | 지형에 끌려간 플레이어가 돌아올 위치(지역, 스크롤 위치, x, y)를 g_return_rec에 적는다. |
| `z_player_add_scroll_to_y` | 2:89EA | 이번 틱에 화면이 스크롤했으면 플레이어 y를 1 늘려 지면에 붙어 있게 한다. |
| `z_cond_player_drawn_in` | 2:89F7 | 플레이어가 지형에 끌려 들어가는 조건인지 검사한다. |
| `z_player_jump_cancel_on_attr_bit1` | 2:89FD | 이륙할 때 발밑 지형 속성의 bit1이 켜져 있으면 상태를 0(걷기)으로 되돌려 점프를 막는다. |
| `z_player_save_prev_pos` | 2:8A10 | 현재 좌표를 직전 틱 좌표로 저장한다. 벽에 막혔을 때 되돌릴 값이다. |
| `z_player_scroll_adjust_prev_y` | 2:8A1D | 화면이 스크롤했으면 저장된 직전 y도 1픽셀 내려 배경과 맞춘다. |
| `z_player_terrain_collide` | 2:8A2A | 이동한 뒤의 벽 충돌을 처리하고, 발밑 지형 속성을 g_player_terrain에 갱신한다. |
| `z_player_resolve_wall_collision` | 2:8A46 | 플레이어의 y를 20h~D0h로 제한하고, 벽에 들어갔으면 직전 좌표로 되돌린다. |
| `z_player_clamp_y_bottom` | 2:8AA1 | y를 아래쪽 한계 D0h로 맞추고, 직전 y도 D0h를 넘지 않게 한다. |
| `z_player_clamp_y_top` | 2:8AB2 | y를 위쪽 한계 20h로 맞춘다. 직전 y는 고치지 않는다. 파괴: A. |
| `z_player_restore_prev_pos` | 2:8AB8 | 직전 x와 y의 정수부를 되돌린다. 8ABBh로 들어오면 y만 되돌린다. |
| `z_player_delay_tick` | 2:8AD3 | 플레이어 지연 카운터를 1 줄인다. |
| `z_player_read_direction` | 2:8ADD | 눌려 있는 방향 입력을 방향 번호 0~8로 바꿔 g_player_dir에 넣는다. |
| `z_player_set_velocity_from_dir` | 2:8AFE | 속도 표에서 현재 방향의 x, y 속도를 꺼내 g_player_vx, g_player_vy에 넣는다. |
| `z_player_load_jump_velocity` | 2:8B17 | 점프 속도를 적재한다. 표의 첫 워드는 위로 뜨는 속도, 그 뒤는 방향별 수평 속도이다. |
| `z_player_apply_jump_gravity` | 2:8B35 | 점프 중력을 적용하고 높이를 갱신한 뒤, 이어서 아래 player_integrate_position으로 위치를 옮긴다. |
| `z_player_integrate_position` | 2:8B4B | 플레이어 좌표에 자기 속도와 외력을 더하고, 외력은 한 번 쓴 뒤 지운다. |
| `z_player_anim_tick` | 2:8B75 | 플레이어 애니메이션 타이머를 줄이고, 다 되면 목록의 다음 프레임으로 넘긴다. |
| `z_player_anim_death` | 2:8B97 | 사망 애니메이션. 물(속성 2xh)에서는 anim_death_water, 그 밖에서는 anim_death_ground를 쓴다. |
| `z_player_anim_drawn_in` | 2:8BB0 | 지형에 끌려갈 때의 애니메이션. 파괴: AF, DE, HL. 호출: player_st3_drawn_in의 첫 단계. |
| `z_player_anim_jump` | 2:8BBD | 점프 애니메이션. 파괴: AF, DE, HL. 호출: player_jump_st1_airborne. |
| `z_player_clear_jump_height` | 2:8BD6 | 점프 높이와 높이 속도를 0으로 한다. 파괴: HL. |
| `z_player_update_screen_pos` | 2:8BE0 | 화면에 그릴 좌표를 계산하고, 점프 중이면 그림자 좌표도 계산한다. |
| `z_player_calc_draw_pos` | 2:8BEC | 그릴 좌표를 구한다: x는 그대로, y는 지면의 y에서 점프 높이를 뺀 값. |
| `z_player_calc_shadow_pos` | 2:8C05 | 그림자 좌표에 지면의 x, y를 복사한다(높이는 빼지 않는다). 파괴: A, HL. 점프 중에만 불린다. |
| `z_player_build_sprites` | 2:8C16 | 플레이어 몸 스프라이트 4장(6~9번)과 그림자(31번)의 속성과 색을 버퍼에 만든다. |
| `z_player_copy_frame_attr` | 2:8C50 | 현재 프레임의 스프라이트 기록 16바이트를 속성 버퍼 E618h(6~9번 스프라이트)로 복사한다. |
| `z_player_fill_sprite_colors` | 2:8C84 | 스프라이트 4장의 색 줄(각 16바이트)을 E460h부터 채운다. 한 장은 16줄 모두 같은 색이다. |
| `z_player_fill_shadow_color` | 2:8C9E | 31번 스프라이트(그림자)의 색 줄 16바이트를 0Fh로 채운다. 파괴: AF, B, HL. |
| `z_player_offset_sprites_by_pos` | 2:8CAA | 속성 버퍼의 플레이어 4장에 그릴 y와 x를 더해 상대 좌표를 화면 좌표로 바꾼다. |

## game/12_weapons.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_weapon_update` | 2:8F46 | 플레이어 무기의 한 틱: 발사 입력, 탄 이동, 탄 정리와 그리기. |
| `z_player_shots_release_and_draw` (x) | 2:9368 | 탄 6칸을 돌며 소멸 대기인 칸을 비우고, 살아 있거나 방금 비운 칸의 스프라이트를 만든다. |
| `z_weapon_fire_input` | 2:8F4F | 버튼 A(입력 bit4)로 탄을 쏜다. 보통은 누른 순간만, 자동 연사 치트와 무기 6은 누르는 동안 쏜다. |
| `z_weapon6_reset_repeat_counter` | 2:8FC5 | 무기 6의 발사 순번을 0으로 되돌린다. 발사 직전에 1을 더하므로 첫 발은 순번 1이다. 파괴: HL. |
| `z_weapon_get_record` | 2:8FDD | 현재 무기의 기록 주소를 구한다. 출력: DE = 기록. 파괴: AF, HL. |
| `z_weapon_spawn_bullets` | 2:8FF5 | 무기 기록에 적힌 탄 틀마다 빈 칸을 찾아 탄을 만든다. |
| `z_player_shots_update_motion` | 2:9162 | 플레이어 탄 6칸을 한 번씩 움직이고, 화면 밖으로 나간 탄을 표시한다. |
| `z_player_shot_mark_offscreen` (x) | 2:9180 | 탄이 화면 밖이면 타입을 FFh(소멸 대기)로 바꾼다. 조건: y가 E0h 이상이거나 x가 E8h~F7h. |
| `z_player_shot_update_one` (x) | 2:9196 | 탄 하나의 수명을 줄이고 타입별 이동 루틴으로 분기한다. |
| `z_screen_pos_align8_scrolled` (x) | 2:9322 | 화면 좌표를 세로 스크롤을 더한 VRAM 좌표로 바꾸고 8픽셀 칸에 맞춘다. |
| `z_player_shot_expire_if_negative_0a` (x) | 2:932E | 관통 횟수(+0Ah)가 음수면 탄을 없앤다. 호출자가 방금 1을 뺀 값이다. 입력: IX. 파괴: A, F. |
| `z_player_shot_draw_sprite` (x) | 2:9382 | 탄 하나의 속성(y, x, 패턴)과 색 16줄을 버퍼에 쓴다. 색은 틱마다 두 가지를 번갈아 쓴다. |
| `z_player_shot_release` (x) | 2:93C3 | 탄 칸을 비운다: 빈 칸 수를 늘리고, 타입을 0으로, y를 화면 밖(E5h)으로 한다. |
| `z_obj_b_face_player_within_80` | 2:9624 | 플레이어가 가까운지 본다. 출력: carry = 거리(/dx/+/dy/)가 80h 미만. 파괴: A, DE |
| `z_obj_b_face_take_damage` | 2:967A | 얼굴의 피해 처리. HP(+43h)에서 피해를 빼고, 음수가 되면 다음 상태로 보낸다. 파괴: AF, BC, DE, HL |
| `z_test_bit_by_stage_number` | 2:971C | HL이 가리키는 바이트에서 현재 스테이지의 비트를 읽는다. 출력: carry = bit(g_stage-1). 파괴: A, B |
| `z_objB_face_despawn_if_near_at_start` | 2:9725 | 플레이어와의 거리가 30h 미만이면 얼굴을 해제한다. 지역 시작 직후 2틱 동안만 불린다. 파괴: AF, BC, DE, HL |
| `z_objB_despawn_if_near_at_start` | 2:97C1 | 플레이어와의 거리가 40h 미만이면 가면을 해제한다. 지역 시작 직후 2틱 동안만 불린다. 파괴: AF, BC, DE, HL |
| `z_obj_b_mask_player_within_60` | 2:97F2 | 플레이어가 가까운지 본다. 출력: carry = 거리(/dx/+/dy/)가 60h 미만. 파괴: A, DE |
| `z_objB_mask_eyes_track` | 2:97FB | 가면의 눈동자 그림을 플레이어 쪽으로 바꾼다. 부품 1의 원본 X: 00h 가운데, 10h 왼쪽, 20h 오른쪽. |

## game/13_misc.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_rnd` | 2:987F | 의사 난수를 만든다. 출력: A = g_rnd_value(이전 값 XOR 카운터가 가리키는 주소의 바이트). 파괴: F, HL |
| `z_player_manhattan_distance` | 2:9893 | 점 (D = X, E = Y)와 플레이어의 거리를 /dx/+/dy/로 구한다. |
| `z_obj_b_mask_take_damage` | 2:98A9 | 가면의 피해 처리. HP(+43h)에서 피해를 빼고 음수가 되면 다음 상태로 보낸다. 파괴: AF, BC, DE, HL |
| `z_formation01_init_slot` | 2:9AC8 | 편대 슬롯 하나를 채운다. 입력: IX = 편대 슬롯, B = 위치 표 색인(1~8). 파괴: AF, BC, DE, HL |
| `z_snake_redirect_hit` (x) | 2:9FA7 | 뱀이 받은 피격을 맨 끝 마디로 넘긴다. 마디가 남아 있으면 꼬리부터 하나씩 없어지고, 없으면 머리가 맞는다. |
| `z_walker_anim` | 3:ABBF | 타입 18h와 19h의 걷는 그림을 8틱마다 바꾼다. 입력: IX = 객체. 파괴: AF, BC. |
| `z_obj_a_follow_scroll_get_state` | 3:ABCE | 스크롤만큼 Y를 옮기고 상태 번호를 돌려준다. 입력: IX = 객체. 출력: A = +01h(상태). |
| `z_walker_attack_timer` | 3:ABD5 | 공격 간격을 세고, 때가 되면 공격한다. 타입 18h는 타입 30h를 만들고 19h·1Ah는 탄을 쏜다. |
| `z_walker_wall_chase` | 3:AC0B | 진행 방향 8픽셀 앞이 벽이면 X 속도를 뒤집는다. 타입 18h는 이어서 X 속도를 플레이어 쪽 1픽셀로 다시 정한다. |
| `z_walker_probe_wall_ahead` | 3:AC2C | X 속도의 방향으로 8픽셀 떨어진 곳이 벽인지 검사한다. 입력: IX = 객체. 출력: 캐리 = 벽. 파괴: AF, DE, HL. |
| `z_obj_a2d_count_fire_presses` | 3:ACF1 | 버튼 A가 새로 눌릴 때마다 +17h를 1 늘린다. 입력: IX = 객체. 이 값을 읽는 코드를 찾지 못함. |
| `z_obj_a2d_ease_x_to_center` | 3:AD5C | X(8.8)에 (80h - X)의 1/16을 더해 화면 가운데로 끌어당긴다. 입력: IX = 객체. 파괴: AF, DE, HL. |

## game/14_boss_trigger.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_boss_update` | 3:ADE5 | 보스전의 한 틱 처리: 시작 조건을 검사하고, 진행 중인 보스의 관리 루틴으로 분기한다. |
| `z_boss_trigger` | 3:B02D | 보스전의 시작 조건을 검사한다. 보스 구역(지역 12h 이상)에서 스크롤 위치가 23h일 때 한 번 시작한다. |

## game/15_area_start.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_reset_spawn_indices` | 0:581B | 편대 목록과 객체 B 배치 목록의 색인을 0으로 한다. 파괴: A, HL. 호출: 57B8h의 점프 처리. |
| `z_clear_item_timers` | 0:5D94 | 아이템 효과 타이머 셋을 0으로 한다. 파괴: A, F. 호출: play_area_setup. |
| `z_set_default_scroll_speed` | 0:5DE2 | 스크롤 속도를 기본값으로 한다. 파괴: HL. 호출: 지역 적재(5D49h). |
| `z_clear_sat_buffer` | 0:5DF1 | 스프라이트 속성 버퍼를 E0h로 채워 모두 화면 밖으로 보낸다. 파괴: BC, DE, HL. |
| `z_fill_zero_stride` | 1:6150 | 일정한 간격으로 떨어진 바이트 B개를 0으로 지운다. 객체 배열의 첫 바이트(사용 표시)를 지우는 데 쓴다. |
| `z_area_info_store` | 1:65AE | 지역 정보를 전역 변수에 저장한다. area_info_lookup의 출력을 그대로 받는다. |
| `z_area_info_lookup` | 1:65BD | 지역 번호로 스테이지·그룹·열을 찾는다. |
| `z_play_latch_destroy_freeze_requests` | 1:6654 | 플레이 틱마다 일괄 파괴와 스크롤 정지 요청을 받아 이번 틱의 상태 변수로 옮긴다. |
| `z_area_start_timer_dec` | 1:666A | g_area_start_timer를 1 줄인다. 0이 아닌 동안 객체 B(얼굴·가면)가 플레이어 가까이에 있으면 없어진다. |
| `z_mass_destroy_latch` | 1:666E | 일괄 파괴 요청이 있으면 이번 한 틱만 유효한 g_screen_clear_now로 옮기고 효과음을 낸다. |
| `z_scroll_freeze_latch` | 1:667F | 스크롤 정지 요청이 있으면 이번 틱의 스크롤을 멈춘다. 요청 비트는 건 쪽이 지울 때까지 남는다. |
| `z_spawn_restore_window` | 1:746E | 지역을 불러온 직후, 화면에 이미 들어와 있어야 할 객체 B를 되살린다. |
| `z_stage_spawn_init` | 1:74C2 | 지역을 시작할 때 객체 B 배치를 준비한다. 목록 주소를 정하고, 비우고, 화면에 보일 객체를 되살린다. |
| `z_spawn_list_load` | 1:74D1 | 현재 지역의 객체 B 배치 목록 주소를 g_spawn_list에 넣는다. 표는 뱅크 9의 A130h에 있다. |
| `z_spawn_state_clear` | 1:74E7 | 객체 B와 아이템을 모두 비우고 배치 색인과 배경 저장 칸 표시를 지운다. 파괴: A, BC, DE, HL |
| `z_mem_clear_bc_plus_1` | 0:5DE9 | HL부터 BC + 1바이트를 0으로 지운다. 파괴: BC, DE, HL. |
| `z_obj_b_replay_scroll_all` | 1:75A7 | 초기 배치를 재생할 때 살아 있는 객체 B를 모두 한 행(8픽셀) 내린다. 호출: spawn_restore_window. |
| `z_obj_b_replay_scroll_8px` | 1:75BE | 객체 B 하나의 Y에 8을 더한다. 결과가 F0h~F8h이면 화면을 벗어난 것이므로 칸을 비운다. |
| `z_area_objects_reset` | 1:7AD3 | 지역을 시작할 때 편대, 보스, 객체 A, 적 탄의 상태를 지운다. 뱅크 0의 지역 적재(5D65h)에서 부른다. |
| `z_set_sat_split_by_area` |  | 지역별로 객체 A와 적 탄이 쓸 스프라이트 항목 수를 정한다. area_objects_reset의 끝에서 이어진다. |
| `z_reset_d413_d439` | 1:7AEB | g_unused_d413의 2바이트를 08h로, 적 무리 번호를 0으로 되돌린다. 뱅크 0 play_area_setup에서만 부른다. |
| `z_formation_slots_clear` | 1:7AF8 | 편대 슬롯 10개(D500h부터 A0h바이트)를 0으로 지운다. |
| `z_enemyA_array_clear` | 1:7B01 | 객체 A 배열 10칸(D700h부터 500h바이트)을 0으로 지운다. 뱅크 6의 엔딩에서도 부른다. |
| `z_enemy_shot_array_clear` | 1:7B0A | 적 탄 배열 8칸(DC00h부터 400h바이트)을 0으로 지운다. |
| `z_player_init_at_current_pos` | 2:8E36 | 플레이어를 현재 좌표에서 초기화한다: 높이를 지우고, 벽에서 밀어내고, 직전 좌표를 맞춘다. |
| `z_player_init_from_restart_point` | 2:8E67 | 재시작 기록의 x, y로 플레이어를 놓고 체력, 점멸, 애니메이션, 탄 6칸을 초기화한다. |
| `z_player_nudge_out_of_solid` | 2:8EBE | 시작 자리가 벽이면 y를 8, 16픽셀 아래나 8픽셀 위로 옮긴다. x는 바꾸지 않는다. |
| `z_attr_is_passable` | 2:8F22 | 지형 속성이 설 수 있는 것인지 검사한다: 28h(깊은 물), 20h(얕은 물), 00h(땅)면 Z. |
| `d_tbl_area_info` | 1:6609 | 지역 25개의 정보. 항목 3바이트: 스테이지, 그룹, 열. 색인 = 지역 번호. area_info_lookup이 읽는다. |
| `d_tbl_sat_split_by_area` | 1:7AA3 | 지역별 스프라이트 항목 배분. 지역 0~23마다 {객체 A, 적 탄}. 바로 위 7A8Fh가 읽는다. |

## game/16_enemies.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_objA_init_01` (x) | 2:999B | 객체 A 타입 01h(날개 달린 작은 괴물, 지그재그 비행) 초기화. 스테이지 1에 나온다. |
| `z_objA_upd_01` | 2:99F2 | 타입 01h의 매 틱 처리. 직진과 90도 선회를 번갈아 하며 13단계의 정해진 경로를 난다. |
| `z_objA01_st0_straight_end` | 2:9A1F | 단계 0: 아래로 직진하다가 첫 선회를 시작한다. 왼쪽에서 나왔으면 오른쪽으로, 오른쪽에서 나왔으면 왼쪽으로 돈다. |
| `z_objA01_turn_end_go_straight` | 2:9A36 | 단계 1, 5, 9: 선회가 끝나면 가속을 끄고 짧게 직진한다. 직진 시간은 랭크가 높을수록 짧다. |
| `z_objA01_straight_end_turn_neg_xy` | 2:9A56 | 단계 2, 4, 8, 10: 직진이 끝나면 가속도의 Y와 X를 모두 뒤집어 다음 선회를 시작한다. |
| `z_objA01_turn_end_go_straight_long` | 2:9A6B | 단계 3, 7, 11: 선회가 끝나면 가속을 끄고 조금 더 길게 직진한다. |
| `z_objA01_st12_fly_off` | 2:9A9D | 단계 12: 아무것도 하지 않는다. 마지막 속도로 화면 밖까지 날아가면 공통 처리가 해제한다. |
| `z_objA_init_02` (x) | 2:9AF6 | 객체 A 타입 02h(괴물 얼굴) 초기화. 점멸하며 나타나 플레이어에게 돌진한다. 스테이지 2, 3, 4, 6에 나온다. |
| `z_objA_upd_02` | 2:9B17 | 타입 02h의 매 틱 처리. 상태 0 점멸 → 1 돌진 → 2 목표를 지난 뒤 16틱 후 사라짐. |
| `z_objA_init_03` (x) | 2:9B9C | 객체 A 타입 03h(뿔 난 머리) 초기화. 제자리에 숨어 있다 나타나 3발을 쏜다. 스테이지 1, 6에 나온다. |
| `z_objA_upd_03` | 2:9BD2 | 타입 03h의 매 틱 처리. 상태 0 숨음 → 1 점멸 → 2 사격(3발) → 0을 되풀이한다. 지형과 함께 움직인다. |
| `z_objA_init_04` (x) | 2:9C33 | 객체 A 타입 04h(붉은 뿔 악마, HP 10) 초기화. 내려와 좌우로 왕복하며 타입 05h를 떨어뜨리고 급강하한다. |
| `z_objA_upd_04` | 2:9C55 | 타입 04h의 매 틱 처리. 상태 0 하강 → 1 좌우 왕복과 투하 → 2 급강하. |
| `z_obj_a_bounce_vx_on_wall` | 2:9CF2 | 나아가는 쪽 앞이 막힌 지형이면 X 속도를 뒤집는다. 입력: IX. 파괴: AF, DE, HL |
| `z_objA_init_05` (x) | 2:9D0A | 객체 A 타입 05h(붉은 뿔 머리, HP 8) 초기화. 타입 04h가 떨어뜨린다. 입력: IX = 객체. |
| `z_objA_upd_05` | 2:9D25 | 타입 05h의 매 틱 처리. 8틱 떨어진 뒤 바닥에 놓인 것처럼 배경과 함께 움직인다. 두 색으로 깜박인다. |
| `z_objA_init_06` (x) | 2:9D50 | 객체 A 타입 06h(웃는 둥근 머리) 초기화. 빠르게 내려오며 탄을 뿌린다. 스테이지 3, 4에 나온다. |
| `z_objA_upd_06` | 2:9D6E | 타입 06h의 매 틱 처리. 멈추지 않고 내려오면서 9틱 동안 4발을 쏘고 14틱 쉬기를 되풀이한다. |
| `z_objA_init_07` (x) | 2:9E07 | 객체 A 타입 07h(웅크린 괴물, 지상 보행, HP 2) 초기화. 스테이지 1, 5, 6에 나온다. |
| `z_objA_upd_07` | 2:9E3B | 타입 07h의 매 틱 처리. 상태 0 플레이어 쪽으로 걷기 → 1 잠깐 멈춤을 되풀이한다. 상태 2는 자폭 예고. |
| `z_objA_init_09` (x) | 2:9EFB | 객체 A 타입 09h(작은 도깨비, 포물선 도약) 초기화. 스테이지 4, 5에 나온다. |
| `z_objA_upd_09` | 2:9F1F | 타입 09h의 매 틱 처리. 상태 0 멈춤 → 1 도약 → 2 멈춤 → 3 도약을 되풀이한다. 배경과 함께 움직이며 쏜다. |
| `z_objA_init_0A` (x) | 2:9FF7 | 객체 A 타입 0Ah(뱀 머리, 눈알 모양) 초기화의 앞부분. 몸통(타입 0Bh) 4개를 만든다. 스테이지 2, 4, 6에 나온다. |
| `z_objA_upd_0A` | 3:A05E | 적 타입 0Ah(뱀의 머리, 눈알 모양, 스테이지 2·4·6)의 매 틱 갱신. 목표점 쪽으로 가속해 그 둘레를 흔들리며 난다. |
| `z_objA_init_0B` (x) | 3:A095 | 적 타입 0Bh(뱀의 몸통)의 초기화. 직전 마디와 머리 주소를 기억하고 위치 기록 8칸을 현재 위치로 채운다. |
| `z_objA_upd_0B` | 3:A0D2 | 적 타입 0Bh(뱀의 몸통)의 매 틱 갱신. 앞 마디가 8틱 전에 있던 자리로 옮긴다. |
| `z_objA_init_0C` (x) | 3:A118 | 적 타입 0Ch(네모난 이빨 얼굴, 네 방향 도약, 스테이지 1·2·6)의 초기화. 타입 17h의 초기화도 이 루틴을 부른다. |
| `z_objA_upd_0C` | 3:A13A | 적 타입 0Ch의 매 틱 갱신. 배경과 함께 내려가면서 상태(+01h)별 처리기로 간다. |
| `z_jumper_st6_rechoose_jump` | 3:A151 | 상태 6. 착지하고 4틱 뒤, 가로세로 중 플레이어와 더 멀리 떨어진 축으로 다시 뛴다. 상태 1과 달리 줄이 맞지 않아도 뛴다. |
| `z_jumper_st0_wait` | 3:A172 | 상태 0. +11h틱을 기다린 뒤 상태 1로 간다. 타입 0Ch, 0Fh, 17h가 함께 쓴다. |
| `z_jumper_choose_dir` | 3:A17A | 상태 1. 플레이어와 가로나 세로로 줄이 맞을 때(±10h)만 그쪽으로 뛴다. 맞지 않으면 기다린다. |
| `z_jumper_set_state` | 3:A1CB | 상태를 C로 바꾸고 도약용 변수를 지운다. 타입 0Fh의 방향 고르기(A561h)도 부른다. |
| `z_hopper_short_jump_down` | 3:A1EE | 타입 0Fh의 상태 7: 아래로 짧게(8단계, 모두 +15픽셀) 뛴다. |
| `z_hopper_short_jump_up` | 3:A1F3 | 타입 0Fh의 상태 6: 위로 짧게(8단계, 모두 -15픽셀) 뛴다. |
| `z_hopper_long_jump_up` | 3:A201 | 타입 0Fh의 상태 2: 위로 길게(32단계, 모두 -96픽셀) 뛴다. |
| `z_jumper_jump_up` | 3:A208 | 상태 2: 위로 뛴다(22단계, 모두 -37픽셀). 타입 0Ch와 17h가 쓴다. |
| `z_hopper_long_jump_down` | 3:A217 | 타입 0Fh의 상태 3: 아래로 길게(32단계, 모두 +92픽셀) 뛴다. 위 도약 표를 거꾸로 읽고 부호를 뒤집는다. |
| `z_jumper_jump_down` | 3:A21E | 상태 3: 아래로 뛴다(22단계, 모두 +37픽셀). 타입 0Ch와 17h가 쓴다. |
| `z_hopper_long_jump_left` | 3:A24E | 타입 0Fh의 상태 4: 왼쪽으로 길게(틱마다 3픽셀, 32단계) 뛴다. |
| `z_jumper_jump_left` | 3:A25B | 상태 4: 왼쪽으로 뛴다(틱마다 2.5픽셀, 22단계). 타입 0Ch와 17h가 쓴다. |
| `z_hopper_short_jump_left` | 3:A275 | 타입 0Fh의 상태 8: 왼쪽으로 짧게(틱마다 1픽셀, 8단계) 뛴다. |
| `z_hopper_short_jump_right` | 3:A27F | 타입 0Fh의 상태 9: 오른쪽으로 짧게 뛴다. 방향 말고는 상태 8과 같다. |
| `z_hopper_long_jump_right` | 3:A284 | 타입 0Fh의 상태 5: 오른쪽으로 길게 뛴다. 방향 말고는 상태 4와 같다. |
| `z_jumper_jump_right` | 3:A289 | 상태 5: 오른쪽으로 뛴다. 방향 말고는 A25Bh와 같다. 타입 0Ch와 17h가 쓴다. |
| `z_objA_init_0D` (x) | 3:A31E | 적 타입 0Dh(납작한 모양, 스테이지 1·2·4·5)의 초기화. 땅에서 솟아오른 뒤 플레이어에게 돌진하는 적이다. |
| `z_objA_upd_0D` | 3:A342 | 적 타입 0Dh의 매 틱 갱신. 상태 0에서 모양을 19h, 18h로 바꾸며 솟고(8틱씩, 판정 없음), |
| `z_objA_init_0E` (x) | 3:A382 | 적 타입 0Eh(방울 모양 괴물, 스테이지 2·6)의 초기화. 위로 오른 뒤 원을 돌고 다시 위로 나간다. |
| `z_objA_upd_0E` | 3:A3AE | 적 타입 0Eh의 매 틱 갱신. 상태 0 상승(20h틱), 1 원운동(약 192틱, 세 바퀴), 2 다시 상승해 화면 밖으로. |
| `z_objA_init_0F` (x) | 3:A457 | 적 타입 0Fh(크게 뛰는 괴물, 스테이지 3)의 초기화. 깊은 곳(속성 28h)만 골라 뛰어다닌다. |
| `z_objA_upd_0F` | 3:A485 | 적 타입 0Fh의 매 틱 갱신. 사격, 모양, 판정을 처리한 뒤 상태별 처리기로 간다. |
| `z_hopper_land_reset_state` | 3:A4ED | 타입 0Fh의 착지 처리. A498h가 스택에 넣은 이 주소로 도약 처리기의 ret가 들어온다. |
| `z_hopper_choose_dir` | 3:A4FB | 타입 0Fh의 상태 1. 플레이어와 더 멀리 떨어진 축부터 시도하고, 안 되면 다른 축, 그래도 안 되면 아무 방향이나 고른다. |
| `z_objA_init_10` (x) | 3:A5FB | 적 타입 10h(땅속에서 솟는 머리, 스테이지 2·3·4·6)의 초기화. 숨은 상태로 시작한다. 끝은 아래로 이어진다. |
| `z_turret10_enter_hidden` | 3:A60C | 포대를 숨긴다: 보이지 않고 맞지도 않는 채로 1Eh틱 기다리게 한다. |
| `z_objA_upd_10` | 3:A62B | 적 타입 10h의 매 틱 갱신. 배경에 붙어 내려가며 솟기, 사격, 숨기를 되풀이한다. |
| `z_objA_init_11` (x) | 3:A6B8 | 적 타입 11h(손가락이나 풀 같은 모양, 스테이지 2·5)의 초기화. 벽을 피해 배회하는 적이다. |
| `z_objA_upd_11` | 3:A6DF | 적 타입 11h의 매 틱 갱신. 멈췄거나 가로로 갈 때는 배경과 함께 내려가고, 세로로 갈 때는 제 속도로만 움직인다. |
| `z_wander_st0_initial_wait` | 3:A702 | 상태 0. 10h틱 동안 내려온 뒤 상태 1로 간다. |
| `z_wander_st1_choose_dir` | 3:A710 | 상태 1. 멈춰서 방향을 고르고 상태 2로 간다. |
| `z_wander_st2_move` | 3:A740 | 상태 2. 벽에 닿거나 20h틱이 지나면 상태 1로 돌아가 방향을 다시 고른다. |
| `z_wander_turn_toward_player_y` | 3:A770 | 플레이어가 있는 위아래 방향으로 속도를 정한다. 입력과 출력은 A75Eh와 같다(기준은 Y). |
| `z_wander_set_velocity_up` | 3:A79A | 위로 가는 속도를 넣는다. 입력: IX = 객체. 파괴: DE, HL. |
| `z_wander_set_velocity_down` | 3:A79F | 아래로 가는 속도를 넣는다. |
| `z_wander_set_velocity_right` | 3:A7A4 | 오른쪽으로 가는 속도를 넣는다. 플레이어가 오른쪽에 있거나 난수가 0·1일 때 쓴다. |
| `z_wander_set_velocity_left` | 3:A7A9 | 왼쪽으로 가는 속도를 넣는다. 플레이어가 왼쪽에 있거나 난수가 2·3일 때 쓴다. |
| `z_objA_init_12` (x) | 3:A802 | 적 타입 12h(날벌레 모양, 스테이지 1·3·4)의 초기화. 나온 순간의 플레이어 위치로 곧장 날아간다. |
| `z_objA_upd_12` | 3:A813 | 적 타입 12h의 매 틱 갱신. 날갯짓과 사격만 한다. 이동은 뱅크 1이 속도로 처리한다. |
| `z_objA_init_14` (x) | 3:A81C | 적 타입 14h(세 갈래 회전체, 스테이지 4·5·6)의 초기화. 좌우 가장자리에서 튕기며 위로 오른다. |
| `z_objA_upd_14` | 3:A842 | 적 타입 14h의 매 틱 갱신. 효과음을 내며 오르고, 좌우 가장자리에 닿으면 X 속도를 뒤집는다. |
| `z_obj_a_high_rank_fire_tick` | 3:A87B | 랭크가 0Ch 이상일 때만 도는 사격 타이머. +17h가 0이 되면 다시 채우고 쏜다. |
| `z_objA_init_13` (x) | 3:A8D0 | 적 타입 13h(해골, 스테이지 2·5·6)의 초기화. 정해진 점을 향해 날다가 도중에 플레이어 쪽으로 방향을 바꾼다. |
| `z_objA_upd_13` | 3:A908 | 적 타입 13h의 매 틱 갱신. +11h틱 뒤 한 번만 플레이어 쪽으로 방향을 바꾼다. 입력: IX = 객체. |
| `z_objA_init_15` (x) | 3:A925 | 적 타입 15h(회색 바위, 스테이지 1~6)의 초기화. 가만히 있다가 플레이어가 다가오면 옆으로 돌진한다. |
| `z_objA_upd_15` | 3:A944 | 적 타입 15h의 매 틱 갱신. 상태 0 매복, 1 떨며 기다림, 2 돌진(10h틱, 64픽셀), 3 멈춤(이후 배경만 따라감). |
| `z_objA_init_16` (x) | 3:A9CB | 적 타입 16h(갈색 괴물)의 초기화. 나온 순간의 플레이어 위치로 곧장 날아간다. |
| `z_objA_upd_16` | 3:A9DE | 타입 16h의 갱신: 두 그림을 번갈아 보여 주기만 한다. 플레이어 쪽으로 곧장 날아가는 속도는 초기화에서 정해진다. |
| `z_objA_init_17` (x) | 3:A9EC | 타입 17h의 초기화: 처음에는 보이지 않고 판정도 없다. 나머지는 타입 0Ch와 같다. |
| `z_objA_upd_17` | 3:A9FE | 타입 17h의 갱신. 배경을 따라 움직이며 상태별 처리로 분기한다. |
| `z_objA17_st1_blink_before_jump` | 3:AA15 | 타입 17h의 상태 1: 도약 방향을 고른다. 첫 도약 때만 고른 상태를 미뤄 두고 16틱 점멸하며 나타난다. |
| `z_objA_init_1A` (x) | 3:AAE6 | 타입 1Ah의 초기화: 위에서 비스듬히 내려와 플레이어 위에서 멈춰 쏘는 적. 마른 인간형, 스테이지 5와 6. |
| `z_objA_upd_1A` | 3:AB58 | 타입 1Ah의 갱신: 벽에서 X 속도를 뒤집고 상태별로 분기한다. 입력: IX = 객체. |
| `z_objA1A_st0_fly_until_over_player` | 3:AB69 | 타입 1Ah의 상태 0: 비스듬히 내려오다가 플레이어 위쪽에서 X가 맞으면 멈춘다. |
| `z_objA1A_st1_hover_attack` | 3:AB85 | 타입 1Ah의 상태 1: 48틱 동안 멈춰 쏜 뒤 위로 방향을 바꾼다. |
| `z_objA1A_st2_rise_to_ceiling` | 3:AB95 | 타입 1Ah의 상태 2: 위쪽 16픽셀에 벽이 나올 때까지 올라간 뒤 마지막 돌진 방향을 정한다. |
| `z_objA1A_st3_leave_anim` | 3:ABB9 | 타입 1Ah의 상태 3: 정한 속도로 계속 날아가며 그림만 바꾼다. 화면 밖에서 공통 처리가 해제한다. |
| `z_fire_timer_reload` (x) | 1:713D | 다음 사격까지의 간격을 +61h에 넣는다. 간격 = B + 난수(0~15) - 2 x 랭크, 최소 6. |
| `z_enemy_fire_at_obj_not_near` | 1:7803 | 가까이에서 쏘기 허용(g_shot_near_ok)을 끄고 enemy_fire_at_obj로 이어진다. |
| `z_fire_timer_tick` | 1:712E | 적의 사격 타이머를 1 줄이고, 0이 되면 타이머를 다시 정한 뒤 자기 위치에서 탄을 쏜다. |
| `z_appear_blink_tick` | 1:7153 | 적이 나타날 때의 점멸을 처리한다. 2프레임마다 표시 여부를 바꾸고 +11h를 1 줄인다. |
| `z_hit_sound` | 1:71A2 | 이번에 맞은 표시가 있으면 피격음(사운드 10h)을 요청한다. |
| `z_obj_a01_animate_shape` | 2:9A9E | 타입 01h의 날갯짓. 4틱마다 모양을 1 → 2 → 3 → 4 차례로 바꾼다. 파괴: AF, HL |
| `z_abs_dy_snapshot` | 2:9B5F | 기억한 목표와의 Y 거리. 입력: IX. 출력: A = /(+17h) - Y/. 파괴: F |
| `z_abs_dx_snapshot` | 2:9B69 | 기억한 목표와의 X 거리. 입력: IX. 출력: A = /(+18h) - X/. 파괴: F |
| `z_walker07_wall_ahead` | 2:9EC2 | 플레이어 쪽으로 8픽셀 앞이 막혔는지 본다. 입력: IX. 출력: carry = 막힌 지형. 파괴: A, DE, HL |
| `z_walker07_gravity` | 2:9ED5 | 타입 07h의 낙하 처리. 자기 위치가 막힌 지형이면 서서 배경과 함께 움직이고, 아니면 떨어진다. |
| `z_walker07_reset_anim_counter` | 2:9EED | +60h(anim_two_frames의 카운터)를 다시 정한다. 이름과 달리 타이머가 아니다. 파괴: AF |
| `z_snake_fire_timer_tick` | 3:A101 | 뱀의 사격 타이머. +11h를 줄여 0이 되면 40h로 되돌리고 플레이어를 향해 쏜다. |
| `z_jumper_probe_landing` | 3:A1D9 | 도약의 착지점을 검사한다. 지형 속성이 00h(땅)나 20h(얕은 곳)면 뛸 수 있다. |
| `z_orbit_position` | 3:A40A | 각도를 4 늘리고 중심에서 최대 63픽셀 떨어진 원 위의 좌표를 구해 넣는다. 한 바퀴는 256(64틱)이다. |
| `z_sine_quarter_lookup` | 3:A432 | 각도의 사인값을 1/4로 줄여 돌려준다. |
| `z_obj_a0f_reload_fire_timer` (x) | 3:A469 | 타입 0Fh의 사격 타이머를 다시 채운다: +1Fh = 17h - 랭크/2. 입력: IX = 객체. 파괴: A, F. |
| `z_obj_a0f_update_hitbox_kind` | 3:A4B0 | 긴 도약으로 높이 떠 있는 동안(상태 2~5, 단계 04h~1Bh)은 플레이어와 부딪히지 않고 탄에만 맞게 한다. |
| `z_obj_a0f_set_shape_by_state` | 3:A4CC | 타입 0Fh의 모양을 정한다: 상태 0·1이면 1Ch, 도약 중(2 이상)이면 1Dh. 파괴: A, C, F. |
| `z_obj_a0f_fire_tick` | 3:A4DB | 타입 0Fh의 사격 타이머. +1Fh를 줄여 0이 되면 쏘고 다시 채운다. 입력: IX = 객체. |
| `z_hopper_try_horizontal` | 3:A52A | 좌우 도약을 시도한다. 되면 긴 도약(상태 4·5)이나 짧은 도약(8·9)으로 바꾼다. 출력: carry = 1이면 실패. |
| `z_hopper_try_vertical_toward_player` | 3:A546 | 플레이어 쪽 위아래 도약을 시도한다. 되면 상태 2·3(길게)이나 6·7(짧게)로 바꾼다. 출력: carry = 1이면 실패. |
| `z_hopper_try_dir` | 3:A59D | 한 방향의 착지점을 60h픽셀 앞(긴 도약), 10h픽셀 앞(짧은 도약) 순서로 조사한다. |
| `z_hopper_probe_spot_attr28` | 3:A5B3 | 조사점의 지형 속성이 28h(깊은 곳)인지 본다. 입력: A = 방향, C = 거리. 출력: carry = 0이면 28h, 1이면 아님. |
| `z_hopper_calc_probe_point` | 3:A5BF | 객체에서 A 방향으로 C픽셀 떨어진 좌표를 구한다. |
| `z_turret10_set_step_shape` | 3:A696 | 솟는 단계(+17h)에 맞는 모양을 넣고 타이머를 4틱으로 한다. 입력: IX = 객체. 파괴: A, F, HL. 호출: objA_upd_10. |
| `z_wander_advance_choice_counter` | 3:A72A | 방향 고르기 횟수(+7Bh)를 0~3에서 돌린다. 출력: A = 새 값, 0이면 zero. 파괴: F. |
| `z_obj_a11_fire_tick` | 3:A734 | 타입 11h의 사격 타이머. +61h가 0이 되면 다시 채우고 플레이어를 향해 쏜다. 입력: IX = 객체. |
| `z_wander_choose_dir` | 3:A74B | 이동 방향을 고른다. 네 번에 한 번은 플레이어 쪽(가로 먼저), 나머지 세 번은 난수다. 입력: IX = 객체. |
| `z_wander_step_check_wall` | 3:A7CB | 다음 틱의 위치에서 벽에 닿는지 본다. 오른쪽 아래(+8, +8)와 왼쪽 위(-8, -8) 두 점을 조사한다. |
| `z_obj_a14_reached_side_edge` | 3:A86B | 진행 방향의 화면 가장자리에 닿았는지 본다. 입력: IX = 객체. |
| `z_obj_a_reload_fire_delay_30` | 3:A88B | 사격 지연을 기본값 30h로 정한다. 아래로 이어진다. |
| `z_obj_a_set_random_fire_delay` (x) | 3:A88D | 사격 지연을 정한다: +17h = C + 난수(0~7) - 랭크 x 2, 최소 6. |
| `z_objA_load_tpl_and_column` (x) | 3:A8A6 | 이동 템플릿을 넣고 이어서 사격 지연, 상자, 시작 X까지 정한다. 입력: IX = 객체, HL = 템플릿. 호출: objA_init_14. |
| `z_obj_a12_init_common` (x) | 3:A8A9 | 타입 12h와 14h의 공통 초기화: 사격 지연과 판정 상자를 넣는다. 아래 objA_set_column_x로 이어진다. |
| `z_obj_a_probe_solid_16px_above` | 3:AC41 | 객체의 16픽셀 위가 벽인지 검사한다. 입력: IX = 객체. 출력: 캐리 = 벽. 호출: objA1A_st2_rise_to_ceiling. |
| `d_objA01_param_0` | 2:99CD | 타입 01h의 움직임 템플릿(랭크 0~4). 11바이트를 obj_load_motion_template이 객체 +07h~+11h에 복사한다. |
| `d_objA01_param_1` | 2:99D8 | 타입 01h의 움직임 템플릿(랭크 5~9). 형식은 objA01_param_0과 같다. |
| `d_objA01_param_2` | 2:99E3 | 타입 01h의 움직임 템플릿(랭크 10 이상). 형식은 objA01_param_0과 같다. |
| `d_objA01_box` | 2:99EE | 타입 01h의 판정 상자 4바이트 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 +70h에 복사하고 +74h를 0으로 둔다. |
| `d_objA02_box` | 2:9B13 | 타입 02h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다. |
| `d_objA03_box` | 2:9BCE | 타입 03h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다. |
| `d_objA04_param` | 2:9C46 | 타입 04h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다. |
| `d_objA04_box` | 2:9C51 | 타입 04h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. 다른 적보다 세로로 길다. |
| `d_objA05_param` | 2:9D16 | 타입 05h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다. |
| `d_objA05_box` | 2:9D21 | 타입 05h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다. |
| `d_objA05_colours` | 2:9D42 | 타입 05h가 깜박일 때 쓰는 색 2바이트(스프라이트마다 하나). anim_colors가 읽는다. |
| `d_objA06_param` | 2:9D5F | 타입 06h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다. |
| `d_objA06_box` | 2:9D6A | 타입 06h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다. |
| `d_tbl_objA06_shot_speed_0` | 2:9DC9 | 타입 06h의 탄 속도표(아래쪽). 항목 {vx 워드, vy 워드}(8.8) 4개, 색인 0~3. |
| `d_tbl_objA06_shot_speed_1` | 2:9DD9 | 타입 06h의 탄 속도표(위쪽). 항목 {vx 워드, vy 워드}(8.8) 4개, 색인 0~3. |
| `d_objA07_param` | 2:9E2C | 타입 07h의 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다. |
| `d_objA07_box` | 2:9E37 | 타입 07h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다. |
| `d_objA09_param` | 2:9F0F | 타입 09h의 처음 움직임 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다. |
| `d_unused_9F1A` | 2:9F1A | 읽는 코드를 찾지 못한 1바이트(용도 미확인). |
| `d_objA09_box` | 2:9F1B | 타입 09h의 판정 상자 {dy, dx, Y쪽 크기, X쪽 크기}. obj_set_hitbox가 읽는다. |
| `d_objA09_turn_param` | 2:9F52 | 타입 09h의 도약 템플릿 11바이트 {vy, vx, 가속 사용, ay, ax, 모양, 타이머}. obj_load_motion_template이 읽는다. |
| `d_objA_param_A04F` | 3:A04F | 타입 0Ah의 이동 템플릿 11바이트. obj_load_motion_template이 IX+07h~11h에 복사한다. |
| `d_objA_box_A05A` | 3:A05A | 타입 0Ah와 0Bh의 판정 상자 4바이트. obj_set_hitbox가 IX+70h~73h에 복사한다. |
| `d_objA0C_param` | 3:A12B | 타입 0Ch의 이동 템플릿(형식은 A04Fh와 같음). |
| `d_objA0C_box` | 3:A136 | 타입 0Ch의 판정 상자(형식은 A05Ah와 같음). |
| `d_tbl_jump_arc_22` | 3:A28E | 보통 좌우 도약의 Y 변화량 22개(부호 있는 바이트, 음수 = 위). 색인 = 도약 단계(+17h, 0부터). |
| `d_tbl_jump_arc_32` | 3:A2A4 | 긴 좌우 도약의 Y 변화량 32개. 가장 높을 때 -32픽셀, 합은 0이다. 읽는 곳: A256h(타입 0Fh). |
| `d_tbl_jump_arc_22b` | 3:A2C4 | 보통 위 도약의 Y 변화량 22개. 합 -37픽셀, 가장 높을 때 -44픽셀. 읽는 곳: A208h(위), A21Eh(아래, 거꾸로). |
| `d_tbl_jump_arc_32b` | 3:A2DA | 긴 위 도약의 Y 변화량 32개. 합 -96픽셀, 가장 높을 때 -111픽셀. 읽는 곳: A201h(위), A217h(아래, 거꾸로). |
| `d_tbl_jump_arc_8` | 3:A2FA | 짧은 좌우 도약의 Y 변화량 8개. 가장 높을 때 -7픽셀, 합은 0이다. 읽는 곳: A27Ah(타입 0Fh). |
| `d_tbl_jump_arc_8b` | 3:A302 | 짧은 위 도약의 Y 변화량 8개. 합 -15픽셀, 가장 높을 때 -21픽셀. 읽는 곳: A1F3h(타입 0Fh). |
| `d_tbl_jump_arc_8c` | 3:A30A | 짧은 아래 도약의 Y 변화량 8개. 조금 솟았다가(-6픽셀) 내려가며 합은 +15픽셀이다. 읽는 곳: A1EEh(타입 0Fh). |
| `d_objA0D_box` | 3:A33E | 타입 0Dh의 판정 상자(형식은 A05Ah와 같음). |
| `d_objA0E_param` | 3:A39F | 타입 0Eh의 이동 템플릿(형식은 A04Fh와 같음). |
| `d_objA0E_box` | 3:A3AA | 타입 0Eh의 판정 상자(형식은 A05Ah와 같음). |
| `d_objA0F_param` | 3:A476 | 타입 0Fh의 이동 템플릿(형식은 A04Fh와 같음). |
| `d_objA0F_box` | 3:A481 | 타입 0Fh의 판정 상자(형식은 A05Ah와 같음). 다른 적보다 위아래로 길다. |
| `d_tbl_hopper_dir_order` | 3:A58D | 방향을 시도할 순서 4행 x 4개(0 위, 1 아래, 2 왼쪽, 3 오른쪽). A566h가 R & 0Ch로 행을 고른다. |
| `d_objA10_box` | 3:A627 | 타입 10h의 판정 상자(형식은 A05Ah와 같음). |
| `d_objA11_param` | 3:A6D0 | 타입 11h의 이동 템플릿(형식은 A04Fh와 같음). |
| `d_objA11_box` | 3:A6DB | 타입 11h의 판정 상자(형식은 A05Ah와 같음). |
| `d_tbl_wander_velocity` | 3:A7BB | 타입 11h의 방향별 속도 {X 속도, Y 속도}(각 8.8 워드) 네 벌. 위, 아래, 오른쪽, 왼쪽 순서다. 읽는 곳: A7ACh. |
| `d_tbl_wander_velocity_1` | 3:A7BF | d_tbl_wander_velocity_1 = 원본 3:A7BF |
| `d_tbl_wander_velocity_2` | 3:A7C3 | d_tbl_wander_velocity_2 = 원본 3:A7C3 |
| `d_tbl_wander_velocity_3` | 3:A7C7 | d_tbl_wander_velocity_3 = 원본 3:A7C7 |
| `d_objA14_param` | 3:A837 | 타입 14h의 이동 템플릿(형식은 A04Fh와 같음). |
| `d_tbl_objA13_variant` | 3:A8F8 | 타입 13h의 경로 기록 4개. 한 기록은 {방향 전환까지 틱, 목표 Y, 목표 X} 3바이트로 보인다. 읽는 곳: A8E5h. |
| `d_objA13_box` | 3:A904 | 타입 13h의 판정 상자(형식은 A05Ah와 같음). |
| `d_objA15_param` | 3:A935 | 타입 15h의 이동 템플릿(형식은 A04Fh와 같음). |
| `d_objA15_box` | 3:A940 | 타입 15h의 판정 상자(형식은 A05Ah와 같음). 다른 적보다 작다. |
| `d_objA16_box` | 3:A9DA | 타입 16h의 판정 상자 {dY, dX, 높이, 너비}. 바로 앞의 objA_init_16이 obj_set_hitbox로 +70h~+73h에 복사한다. |
| `d_objA1A_param` | 3:AAF8 | 타입 1Ah의 이동값 11바이트 (형식은 AA9Fh와 같음). |
| `d_tbl_objA01_anim` | 2:9AB3 | 타입 01h의 모양 번호 4개. obj_a01_animate_shape이 (카운터/4) & 3으로 읽는다. |
| `d_tbl_objA10_shape_step` | 3:A6A8 | 타입 10h의 단계별 모양 번호. 색인 = +17h(0 가장 낮음 ~ 3 다 솟음). 읽는 루틴: turret10_set_step_shape. |
| `d_objA12_box` | 3:A8C8 | 타입 12h와 14h의 판정 상자(형식은 A05Ah와 같음). |

## game/17_bosses.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_objA_init_2A` (x) | 3:AD77 | 타입 2Ah의 초기화: 객체 B 종류 8이 뱉는 지그재그 선 모양의 탄. 8틱 멈췄다가 발사된다. 입력: IX = 객체. |
| `z_objA_upd_2A` | 3:AD8E | 타입 2Ah의 갱신: 상태 0에서 8틱 기다린 뒤 플레이어를 겨누어 날아간다(상태 1). 입력: IX = 객체. |
| `z_objA_init_2B` (x) | 3:ADAE | 타입 2Bh의 초기화: 얼굴 장치가 쏘는 흰 점 모양의 탄. 나오자마자 플레이어 쪽으로 날아간다. 입력: IX = 객체. |
| `z_objA_upd_2B` | 3:ADC1 | 타입 2Bh의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동은 공통 처리가 한다. |
| `z_objA_init_30` (x) | 3:ADC4 | 타입 30h의 초기화: 타입 18h가 떨어뜨리는, 떨어지는 몸처럼 보이는 객체. 입력: IX = 객체. |
| `z_objA_upd_30` | 3:ADE2 | 타입 30h의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동과 가속은 공통 처리가 한다. |
| `z_objA_shootable_no_score` | 3:AE55 | 탄에 맞으면 HP를 줄이고, 격파되면 점수나 폭발 없이 소리만 내고 사라진다. 입력: IX = 객체. |
| `z_objA_init_21` (x) | 3:AFA8 | 타입 21h의 초기화: 보스가 나올 때 둘레를 도는 불꽃. 두 개가 서로 반대 방향에서 들어온다. 입력: IX = 객체. |
| `z_objA_upd_21` | 3:AFCF | 타입 21h의 갱신: 상태 0은 궤도까지 날아가고, 상태 1은 12점 궤도를 56틱 돌다 사라진다. 입력: IX = 객체. |
| `z_boss1_control` | 3:B07F | 스테이지 1 보스(斬鬼로 추정)의 관리. g_boss_step: 0 = 생성, 1 = 격파 기다림, 2 이상 = 폭발 뒤 대기. |
| `z_objA_init_1B` (x) | 3:B0CB | 스테이지 1 보스 본체(타입 1Bh, 푸른 거인)의 초기화. 기본 HP는 32. 입력: IX = 객체. |
| `z_objA_upd_1B` | 3:B0F7 | 보스 1 본체의 갱신: 피격을 처리하고 살아 있으면 상태별로 분기한다. 입력: IX = 보스. |
| `z_boss1_st0_appear` | 3:B112 | 상태 0: 등장 점멸이 끝나면 처음 9틱의 이동(오른쪽 8픽셀씩)을 시작한다. |
| `z_boss1_st1_move` | 3:B123 | 상태 1: 정해진 틱 동안 한 방향으로 움직인다. 좌우로 가다 플레이어와 X가 맞으면 멈춰서 쏜다. |
| `z_boss1_st2_stop_and_fire` | 3:B191 | 상태 2: 8틱 동안 멈춰 있고 그 가운데 한 번 쏜다. 끝나면 떠는 상태로 넘어간다. 상태 4도 L_B1A6으로 쏜다. |
| `z_boss1_st3_shake_choose_move` | 3:B1C0 | 상태 3: 24틱 동안 좌우로 4픽셀씩 떨고, 끝나면 L_B1DC에서 다음 이동을 고른다. |
| `z_boss1_st4_fire_in_line` | 3:B259 | 상태 4: 플레이어와 X가 맞아 멈춘 동안 한 번 쏘고, 멈추기 전의 이동을 이어서 한다. |
| `z_objA_init_24` (x) | 3:B272 | 타입 24h의 초기화: 보스 1이 쏘는 떨어지는 불기둥. 입력: IX = 객체. |
| `z_objA_upd_24` | 3:B2AA | 타입 24h의 갱신: 탄에 맞으면 피해를 계산하고 격파되면 사라진다. 이동과 가속은 공통 처리가 한다. |
| `z_boss3_control` | 3:B2AD | 스테이지 3 보스(邪鬼)의 관리. 단계 구성은 boss1_control과 같다. 호출: boss_update의 분기표. |
| `z_objA_init_1C` (x) | 3:B2F8 | 스테이지 3 보스 본체(타입 1Ch, 거대한 얼굴)의 초기화. 기본 HP는 30. 입력: IX = 객체. |
| `z_objA_upd_1C` | 3:B325 | 보스 3 본체의 갱신. 상태 0 = 등장(B3CDh), 1 = 물결 모양으로 이동(여기), 2 = 멈춰서 발사(B3A0h). 입력: IX = 보스. |
| `z_objA_init_29` (x) | 3:B3DA | 객체 A 타입 29h 초기화: 스테이지 3 보스 邪鬼가 던지는 부메랑 (붉은 소용돌이 모양). |
| `z_objA_upd_29` | 3:B416 | 객체 A 타입 29h 갱신: 邪鬼의 부메랑. 타이머가 끝날 때마다 가로 가속도를 뒤집어 좌우로 오가게 한다. |
| `z_boss2_control` | 3:B445 | 스테이지 2 보스 凶鬼전의 진행 관리. boss_update가 g_D400 = 2일 때 매 틱 부른다. |
| `z_objA_init_1D` (x) | 3:B490 | 객체 A 타입 1Dh 초기화: 스테이지 2 보스 凶鬼 본체 (주황색의 땅딸막한 괴물). |
| `z_objA_upd_1D` | 3:B4C3 | 객체 A 타입 1Dh 갱신: 스테이지 2 보스 凶鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update. |
| `z_objA_init_22` (x) | 3:B5AC | 객체 A 타입 22h 초기화: 凶鬼의 낙하탄 (단검 모양). 속도 5.0으로 곧게 떨어진다. |
| `z_objA_init_23` (x) | 3:B5C6 | 객체 A 타입 23h 초기화: 凶鬼의 둥근 폭탄. 보스에서 플레이어 쪽으로 10h만큼 옆에서 출발한다. |
| `z_objA_upd_22` | 3:B5FA | 객체 A 타입 22h 갱신: 凶鬼의 낙하탄. 피격 처리만 하고, 이동은 객체 A 공통 갱신이 맡는다. |
| `z_objA_upd_23` | 3:B5FD | 객체 A 타입 23h 갱신: 凶鬼의 폭탄. 28h틱 날아가고 3Ch틱 멈춘 뒤 8방향으로 터진다. |
| `z_boss4_control` | 3:B690 | 스테이지 4 보스 狂鬼전의 진행 관리. boss_update가 g_D400 = 4일 때 매 틱 부른다. |
| `z_objA_init_1E` (x) | 3:B6E7 | 객체 A 타입 1Eh 초기화: 스테이지 4 보스 狂鬼 본체 (큰 낫을 든 황갈색 무사). |
| `z_objA_upd_1E` | 3:B710 | 객체 A 타입 1Eh 갱신: 스테이지 4 보스 狂鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update. |
| `z_boss4_st0_blink_in` | 3:B732 | 상태 0: 배경과 보스 그림을 번갈아 그려 깜박이며 나타난다. 입력: IX = 보스. |
| `z_boss4_st1_wait_then_fire` | 3:B752 | 상태 1: 18h틱 기다렸다가 7방향 탄을 쏘고 상태 2로 간다. |
| `z_boss4_st2_wait_then_vanish` | 3:B760 | 상태 2: 18h틱 기다렸다가 배경을 되돌려 사라지고 상태 3으로 간다. |
| `z_boss4_st3_relocate` | 3:B776 | 상태 3: 숨은 시간이 끝나면 다음 위치 번호의 좌표로 옮기고 그 자리의 배경을 저장한다. |
| `z_boss4_st4_reappear` | 3:B7B0 | 상태 4: 새 자리에 보스 그림을 그리고 판정을 켠 뒤 상태 1로 간다. |
| `z_boss4_save_bg` (x) | 3:B7C1 | 보스가 설 자리의 배경 32x48을 화면에서 페이지 1의 (E0h, 40h)로 저장한다. 입력: IX = 보스. |
| `z_boss4_restore_bg` | 3:B7DB | 저장해 둔 배경 32x48을 화면에 되돌려 보스를 지운다. 입력: IX = 보스. |
| `z_boss4_draw_body` | 3:B7F5 | 보스 그림 32x48을 색 0을 투명하게 하여 화면에 그린다. 입력: IX = 보스. |
| `z_boss4_fire_spread` | 3:B80F | 보스 자리에서 타입 25h 탄 7발을 반원 모양으로 쏜다. 입력: IX = 보스. 호출: boss4_st1_wait_then_fire. |
| `z_objA_init_25` (x) | 3:B85D | 객체 A 타입 25h 초기화: 狂鬼의 부채꼴 탄 (푸른 가시 모양). |
| `z_objA_upd_25` | 3:B8A5 | 객체 A 타입 25h 갱신: 狂鬼의 부채꼴 탄. 피격 처리만 하고, 이동은 객체 A 공통 갱신이 맡는다. |
| `z_boss5_control` | 3:B8A8 | 스테이지 5 보스 武鬼전의 진행 관리. boss_update가 g_D400 = 5일 때 매 틱 부른다. |
| `z_objA_init_1F` (x) | 3:B8E7 | 객체 A 타입 1Fh 초기화: 스테이지 5 보스 武鬼 본체 (금빛 뿔 괴물). |
| `z_objA_upd_1F` | 3:B907 | 객체 A 타입 1Fh 갱신: 스테이지 5 보스 武鬼. 다섯 자리 사이를 도약하며 다섯 갈래 탄을 쏜다. |
| `z_boss5_st0_appear` | 3:B92C | 상태 0: 점멸하며 나타난다. 끝나면 boss_appear_blink가 상태를 1로 올린다. |
| `z_boss5_st1_pos1_choose_move` | 3:B93F | 자리 1(위 가운데)에서 다음 이동을 고른다. 이동 번호는 tbl_boss5_moves의 1~16. |
| `z_boss5_st2_pos2_choose_move` | 3:B970 | 자리 2(왼쪽)에서 다음 이동을 고른다. +18h = 0이면 이동 6, 세로로 50h 이상 떨어졌으면 4, 아니면 5. |
| `z_boss5_st3_pos3_choose_move` | 3:B991 | 자리 3(가운데)에서 다음 이동을 고른다. +18h = 0이면 이동 9. 가로 10h 이상, 세로 50h 이상 떨어졌으면 이동 7, |
| `z_boss5_st4_pos4_choose_move` | 3:B9C6 | 자리 4(오른쪽)에서 다음 이동을 고른다. +18h = 0이면 이동 13, 세로로 50h 이상 떨어졌으면 11, 아니면 12. |
| `z_boss5_st5_pos5_choose_move` | 3:B9E4 | 자리 5(아래 가운데)에서 다음 이동을 고른다. +18h = 0이면 이동 14. |
| `z_boss5_st6_moving` | 3:BA1E | 상태 6: 이동 시간이 끝나면 멈춰 도착한 자리의 상태로 바꾼다. 첫 도착과 그 뒤 5번째 도착마다 탄을 쏜다. |
| `z_boss5_start_move` |  | 이동 번호로 도착할 자리와 속도를 정한다. 입력: IX = 보스, A = 이동 번호(1~16). |
| `z_boss5_fire_spread` |  | 武鬼의 자리에서 타입 26h 탄 5발을 쏜다. 입력: IX = 보스. 호출: boss5_st6_moving (BA45h). |
| `z_objA_init_26` (x) | 3:BACA | 객체 A 타입 26h 초기화: 武鬼의 탄 (회색 갈고리 모양). 아래로 4.0, 가로 속도는 탄 번호마다 다르다. |
| `z_objA_upd_26` | 3:BAF4 | 객체 A 타입 26h 갱신: 武鬼의 탄. 화면 아래쪽에 닿으면 한 번만 튀어 곧장 위로 올라간다. |
| `z_boss6_control` | 3:BB2E | 스테이지 6 보스 怒鬼전의 진행 관리. boss_update가 g_D400 = 6일 때 매 틱 부른다. |
| `z_boss6_end_wait` |  | 단계 2 이상: 폭발 뒤 3Ch틱이 지나면 보스전을 끝내고 게임 상태 0Ch(엔딩)로 간다. 호출: boss6_control. |
| `z_objA_init_20` (x) | 3:BB87 | 객체 A 타입 20h 초기화: 스테이지 6 보스 怒鬼 본체 (팔이 여럿인 푸른 무사). |
| `z_objA_upd_20` | 3:BBB4 | 객체 A 타입 20h 갱신: 스테이지 6 보스 怒鬼. 입력: IX = 객체. 호출: 뱅크 1 tbl_obj_a_update. |
| `z_objA_init_27` (x) | 3:BC8C | 객체 A 타입 27h 초기화: 怒鬼의 낙하탄 (푸른 표창 모양). 속도 4.0으로 곧게 떨어진다. |
| `z_objA_upd_27` | 3:BCA6 | 객체 A 타입 27h 갱신: 怒鬼의 낙하탄. 피격 처리와 회전 그림만 맡는다. 호출: 뱅크 1 tbl_obj_a_update. |
| `z_objA_init_28` (x) | 3:BCAF | 객체 A 타입 28h 초기화: 怒鬼의 조준탄 (푸른 표창 모양). 먼저 왼쪽이나 오른쪽의 정해진 지점으로 날아간다. |
| `z_objA_upd_28` | 3:BCEE | 객체 A 타입 28h 갱신: 怒鬼의 조준탄. 정해진 시간이 지나면 한 번만 플레이어 쪽으로 방향을 바꾼다. |
| `z_boss_end_wait` | 3:AE66 | 보스 1~5의 관리 단계 2: 폭발 뒤 대기가 끝나면 보스전을 끝내고 스크롤을 다시 움직인다. |
| `z_boss_spawn_intro_pair` (x) | 3:AF91 | 보스 등장 장식(타입 21h) 두 개를 화면 양 끝에 만든다. 둘째는 아래 루틴으로 이어져 만든다. |
| `z_obj_a_alloc_from_3byte_record` (x) | 3:AF9A | 3바이트 기록 {타입, X, Y}로 객체 A 하나를 만든다. 입력: HL = 기록. 출력: g_alloc_ok(1 = 성공), IX = 새 객체. |
| `z_boss_body_damage` | 3:ADFC | 보스 본체가 맞았을 때의 처리: 피격색, 소리, HP 감소, 격파 기록. 여섯 보스의 갱신 루틴이 매 틱 처음에 부른다. |
| `z_boss_drop_item` | 3:AE7F | 격파한 자리에 스테이지별 영목(다른 스테이지의 문을 여는 아이템)을 놓는다. 이미 가졌으면 놓지 않는다. |
| `z_boss_appear_blink` | 3:AEA4 | 보스의 등장 연출: 처음에는 계속 보이고, 남은 시간이 38h 아래면 2틱 간격으로 점멸한다. 끝나면 상태를 1 늘린다. |
| `z_boss_hp_carry_apply` (x) | 3:AED6 | 보스를 다시 만났을 때 HP를 이어받는다. 보스전 도중에 끊긴 기록이 없으면 타입의 기본 HP 그대로 둔다. |
| `z_boss_hp_carry_publish` | 3:AEF0 | 보스의 현재 HP를 매 틱 기록해 둔다. 재도전 때 boss_hp_carry_apply가 읽는다. 입력: IX = 보스. |
| `z_boss_explode_at` | 3:AEF7 | 보스 폭발: 객체 A를 모두 지우고, 격파된 자리 둘레에 폭발(타입 2Ch)을 B개 만든다. |
| `z_objA_free_all` | 3:AF7A | 객체 A 10칸을 모두 해제하고 쓰던 스프라이트를 화면에서 치운다. 파괴: AF, BC, DE, HL. 호출: boss_explode_at. |
| `z_boss2_attack_substate` | 3:B534 | 凶鬼의 공격 단계(+16h)를 진행한다. 입력: IX = 보스. 호출: 상태 1의 L_B4EF. |
| `z_alloc_child_at_self` | 3:B58E | IX 객체와 같은 자리에 타입 C의 객체 A를 만든다. IX는 보존한다. |
| `z_boss2_set_facing_shape` | 3:B5A0 | 凶鬼가 플레이어 쪽을 보게 한다. 입력: IX = 보스. 출력: +10h(모양). 파괴: A, B, F |
| `z_boss4_palette_flash` | 3:B833 | 狂鬼가 탄에 맞은 틱에는 색 6~9를 흰색으로, 아니면 원래 색으로 매 틱 다시 정한다. |
| `z_boss6_drop_projectiles` | 3:BC5D | 怒鬼가 20h틱마다 탄 3발을 만든다: 곧장 떨어지는 27h 하나, 조준하는 28h 둘. |
| `d_objA2A_box` | 3:AD8A | 타입 2Ah의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA2B_box` | 3:ADBD | 타입 2Bh의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA30_box` | 3:ADDE | 타입 30h의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA21_param` | 3:AFC4 | 타입 21h의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}. |
| `d_tbl_objA21_orbit` | 3:B015 | 등장 장식의 궤도 {Y, X} 12점. objA_upd_21이 매 틱 한 점씩 옮긴다. 색인 0이 위쪽, 6이 아래쪽이다. |
| `d_tbl_boss1_explosions` | 3:B0BF | 보스 1의 폭발 위치 {dY, dX} 6쌍. 격파된 자리에 더한다. boss_explode_at이 읽는다. |
| `d_objA1B_param` | 3:B0E8 | 보스 1의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}. |
| `d_objA1B_box` | 3:B0F3 | 보스 1 본체의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_rec_boss1_move_0` | 3:B24D | 보스 1의 이동 기록: 아래 {Y 속도, X 속도, 틱 수}. 속도는 정수부만. L_B23A가 읽는다. |
| `d_rec_boss1_move_1` | 3:B250 | 보스 1의 이동 기록: 위 {Y 속도, X 속도, 틱 수}. |
| `d_rec_boss1_move_2` | 3:B253 | 보스 1의 이동 기록: 오른쪽 {Y 속도, X 속도, 틱 수}. |
| `d_rec_boss1_move_3` | 3:B256 | 보스 1의 이동 기록: 왼쪽 {Y 속도, X 속도, 틱 수}. |
| `d_objA24_param` | 3:B29B | 타입 24h의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}. |
| `d_objA24_box` | 3:B2A6 | 타입 24h의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_tbl_boss3_explosions` | 3:B2EC | 보스 3의 폭발 위치 {dY, dX} 6쌍. 격파된 자리에 더한다. boss_explode_at이 읽는다. |
| `d_objA1C_param` | 3:B316 | 보스 3의 이동값 {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}. |
| `d_objA1C_box` | 3:B321 | 보스 3 본체의 판정 상자 {dY, dX, 높이, 너비}. 몸통(짝 객체의 상자)보다 작아 탄에 맞는 곳이 좁다. |
| `d_tbl_boss3_wave_dy` | 3:B390 | 보스 3의 물결 이동용 Y 변위 14개(부호 있음, -7~+48). Y = 30h + 값. |
| `d_tbl_boss3_wave_dy_last` | 3:B39D | d_tbl_boss3_wave_dy_last = 원본 3:B39D |
| `d_objA29_param` | 3:B407 | 타입 29h의 초기값 11바이트. obj_load_motion_template이 +07h~+11h에 복사한다. |
| `d_objA29_box` | 3:B412 | 타입 29h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}. |
| `d_tbl_boss2_explosions` | 3:B484 | 凶鬼 격파 폭발 6개의 위치. {dy, dx}, 죽은 자리(g_boss_dead_yx)에 더한다. boss_explode_at이 읽는다. |
| `d_objA1D_box` | 3:B4BF | 凶鬼 본체의 판정 상자 {dy = -14h, dx = -9, 높이 0Bh, 폭 12h}. |
| `d_objA22_box` | 3:B5C2 | 타입 22h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}. |
| `d_objA23_param` | 3:B5EB | 타입 23h의 초기값 11바이트 (+07h~+11h). |
| `d_objA23_box` | 3:B5F6 | 타입 23h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}. |
| `d_tbl_boss45_explosions` | 3:B6D7 | 狂鬼와 武鬼가 함께 쓰는 격파 폭발 8개의 위치. {dy, dx}, 죽은 자리에 더한다. boss_explode_at이 읽는다. |
| `d_objA1E_box` | 3:B70C | 狂鬼 본체의 판정 상자 {dy = -2Dh, dx = -7, 높이 0Ch, 폭 12h}. |
| `d_tbl_boss4_positions` | 3:B79E | 狂鬼가 나타나는 위치 9개 {X, Y}. boss4_st3_relocate가 B79Ch + 2*n (n = 1~9)으로 읽는다. |
| `d_P_B79E` | 3:B79E | 狂鬼가 나타나는 위치 9개 {X, Y}. boss4_st3_relocate가 B79Ch + 2*n (n = 1~9)으로 읽는다. |
| `d_tbl_objA25_velocity` | 3:B885 | 타입 25h의 속도 7개 {vx, vy}, 8.8 고정소수점, 속력 5.0. B881h + 4*g_boss_shot_no(1~7)로 읽는다. |
| `d_objA25_box` | 3:B8A1 | 타입 25h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}. |
| `d_objA1F_box` | 3:B903 | 武鬼 본체의 판정 상자 {dy = -2Ch, dx = -9, 높이 0Fh, 폭 12h}. |
| `d_tbl_boss5_moves` | 3:BA6A | 武鬼의 이동 16가지 {도착할 자리, 속도 번호}. boss5_start_move이 BA68h + 2*이동 번호(1~16)로 읽는다. |
| `d_P_BA6A` | 3:BA6A | 武鬼의 이동 16가지 {도착할 자리, 속도 번호}. boss5_start_move이 BA68h + 2*이동 번호(1~16)로 읽는다. |
| `d_tbl_boss5_velocity` | 3:BA8A | 武鬼의 속도 8가지 {vx, vy}, 8.8 고정소수점. 0 위, 1 오른쪽 위, 2 오른쪽, 3 오른쪽 아래, |
| `d_objA26_box` | 3:BAE6 | 타입 26h의 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}. |
| `d_tbl_objA26_vx_base` | 3:BAE8 | d_tbl_objA26_vx_base = 원본 3:BAE8 |
| `d_tbl_objA26_vx` | 3:BAEA | 타입 26h의 가로 속도 5개 (8.8 고정소수점). objA_init_26이 BAE8h + 2*g_boss_shot_no(1~5)로 읽는다. |
| `d_tbl_boss6_explosions` | 3:BB65 | 怒鬼 격파 폭발 10개의 위치. {dy, dx}, 죽은 자리에 더한다. boss_explode_at이 읽는다. |
| `d_objA20_param` | 3:BBA5 | 怒鬼 본체의 초기값 11바이트 (+07h~+11h). |
| `d_objA20_box` | 3:BBB0 | 怒鬼 본체의 판정 상자 {dy = -2Bh, dx = -6, 높이 0Eh, 폭 0Bh}. |
| `d_objA27_box` | 3:BCA2 | 타입 27h와 28h가 함께 쓰는 판정 상자 {dy = -0Fh, dx = -8, 높이 10h, 폭 10h}. |
| `d_tbl_objA28_variant` | 3:BCDE | 타입 28h의 첫 목표 4가지. {시간, 목표 Y, 왼쪽 목표 X, 오른쪽 목표 X}. 색인 = g_boss_shot_no & 3. |
| `d_rec_boss_intro_a` | 3:AFA2 | 등장 장식 1의 기록 {타입, X, Y}. obj_a_alloc_from_3byte_record가 읽는다. |
| `d_rec_boss_intro_b` | 3:AFA5 | 등장 장식 2의 기록 {타입, X, Y}. |
| `d_tbl_colors_boss_hit` | 3:AE49 | 보스가 맞았을 때 쓰는 스프라이트 색 12개. AE26h에서 obj_write_sprite_colors에 넘긴다. |
| `d_tbl_boss_item_by_stage` | 3:AE9F | 스테이지 1~5의 보스가 주는 영목 번호 n (아이템 번호 = 1Bh + n). 기준 주소는 AE9Eh, 색인은 스테이지(1부터). |
| `d_palette_boss4_normal` | 3:B843 | 狂鬼의 평소 색 4개. {색 번호, 빨강·파랑, 초록}, FFh로 끝. palette_load_list가 읽는다. |
| `d_palette_boss4_hit` | 3:B850 | 狂鬼가 맞았을 때의 색. 색 6~9를 모두 흰색(R7 G7 B7)으로. 형식은 위와 같다. |

## game/19_tables.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `d_tbl_object_a_sprite_count` |  | 객체 A의 타입별 스프라이트 수. 색인 = 타입 번호(0번 항목은 쓰이지 않는다) |
| `d_tbl_obj_a_health_base` | 1:6F58 | d_tbl_obj_a_health_base = 원본 1:6F58 |
| `d_tbl_obj_a_f16_base` | 1:6F91 | d_tbl_obj_a_f16_base = 원본 1:6F91 |
| `d_tbl_obj_a_colors` | 1:6FAA | d_tbl_obj_a_colors = 원본 1:6FAA |
| `d_obj_colors_701E` | 1:701E | 객체 A의 색 목록들. 스프라이트마다 한 바이트이고 tbl_obj_a_colors가 가리킨다. |
| `d_obj_colors_7022` | 1:7022 | d_obj_colors_7022 = 원본 1:7022 |
| `d_obj_colors_7024` | 1:7024 | d_obj_colors_7024 = 원본 1:7024 |
| `d_obj_colors_7026` | 1:7026 | d_obj_colors_7026 = 원본 1:7026 |
| `d_obj_colors_7028` | 1:7028 | d_obj_colors_7028 = 원본 1:7028 |
| `d_obj_colors_7034` | 1:7034 | d_obj_colors_7034 = 원본 1:7034 |
| `d_obj_colors_703D` | 1:703D | d_obj_colors_703D = 원본 1:703D |
| `d_obj_colors_703F` | 1:703F | d_obj_colors_703F = 원본 1:703F |
| `d_obj_colors_7043` | 1:7043 | d_obj_colors_7043 = 원본 1:7043 |
| `d_obj_colors_7044` | 1:7044 | d_obj_colors_7044 = 원본 1:7044 |
| `d_obj_colors_7046` | 1:7046 | d_obj_colors_7046 = 원본 1:7046 |
| `d_tbl_motion_30` | 1:7905 | tbl_motion_30은 이동 템플릿 11바이트다. obj_load_motion_template이 IX+07h~11h에 복사한다. |
| `d_tbl_shot_kind_base` | 1:790F | d_tbl_shot_kind_base = 원본 1:790F |
| `d_tbl_shot_power` | 1:7FBB | 사격 단계별 {동시 발사 수 g_shot_max, 탄 수명 g_shot_lifetime}. 단계 0~2의 세 항목뿐이다. |
| `d_tbl_objB_place` | 2:827E | 객체 B 종류 1~5의 배치 표. 32항목 x {16x16 그림 칸 번호, 객체 X}. 색인 = g_spawn_param (0부터). |
| `d_objB_part_rec_82BE` | 2:82BE | 객체 B 부품 자료(7바이트): {종류, dy, dx, 높이, 폭, 원본 Y, 원본 X}. 종류 5의 부품 0. |
| `d_objB_part_rec_82C5` | 2:82C5 | 객체 B 부품 자료(7바이트, 형식은 위와 같음). 종류 1의 부품 0. |
| `d_objB_part_rec_82CC` | 2:82CC | 객체 B 부품 자료(7바이트, 형식은 위와 같음). 종류 2, 3의 부품 0과 종류 4의 부품 0, 2. |
| `d_objB_part_rec_82D3` | 2:82D3 | 객체 B 부품 자료(8바이트): {종류, dy, dx, 높이, 폭, 미사용, 색, 표시}. 부품 1, 문이 열릴 때의 틈. |
| `d_tbl_player_frame_ptr` | 2:8CC4 | 플레이어 프레임별 스프라이트 기록 포인터 20개. 색인 = g_player_anim_frame / 4. |
| `d_player_frame_recs` | 2:8CEC | 플레이어 스프라이트 기록. 하나가 16바이트로, 4장 x {상대 y, 상대 x, 패턴 번호, 색}이다. |
| `d_player_frame_recs_swim` | 2:8CFC | d_player_frame_recs_swim = 원본 2:8CFC |
| `d_player_frame_recs_death` | 2:8D0C | d_player_frame_recs_death = 원본 2:8D0C |
| `d_player_frame_recs_death_water_first` | 2:8D1C | d_player_frame_recs_death_water_first = 원본 2:8D1C |
| `d_player_flash_colours_alt` | 2:8D2B | d_player_flash_colours_alt = 원본 2:8D2B |
| `d_player_flash_colours` | 2:8D2C | 점멸할 때의 색 기록. player_fill_sprite_colors가 시작 주소 +3부터 4바이트마다 색만 읽는다. |
| `d_anim_swim` | 2:8D3C | 수영 애니메이션: {감기 값, 프레임 4개}. player_st4_swim이 프레임마다 5틱으로 쓴다. |
| `d_anim_walk` | 2:8D41 | 걷기 애니메이션: {감기 값, 프레임 4개}. player_st0_walk가 프레임마다 5틱으로 쓴다. |
| `d_anim_jump` | 2:8D46 | 점프 애니메이션: {감기 값, 프레임 3개}. player_anim_jump가 쓴다. |
| `d_anim_jump_time` | 2:8D4A | 점프 프레임의 지속 틱. 색인이 1부터라 첫 바이트 02h는 읽히지 않는다. |
| `d_anim_death_time` | 2:8D4D | 사망 프레임의 지속 틱(땅과 물 공용). 색인은 1부터이다. |
| `d_anim_death_ground` | 2:8D57 | 땅에서 사망하는 프레임 목록. 감기 값이 따로 없이 첫 바이트 24h가 감기 값으로 읽힌다. |
| `d_anim_death_water` | 2:8D61 | 물에서 사망하는 프레임 목록. 구조는 위와 같고 첫 바이트 40h가 감기 값으로 읽힌다. |
| `d_anim_drawn_in` | 2:8D6B | 지형에 끌려가는 프레임 목록. 첫 바이트 14h는 감기 값으로 읽히고 18h, 1Ch, 20h가 나온다. |
| `d_anim_drawn_in_time` | 2:8D6F | 끌려가는 프레임의 지속 틱. 색인은 1부터라 첫 바이트 02h는 읽히지 않는다. FFh에서 사실상 멈춘다. |
| `d_tbl_walk_speed_ptr` | 2:8D74 | 이동 속도 단계(g_item_speed_lv)별 속도 표 포인터 6개. 단계 3~5는 같은 표를 가리킨다. |
| `d_tbl_speed_lv0` | 2:8D80 | 속도 단계 0: 방향 0~8마다 {vx, vy} (8.8, 부호 있음). 축마다 01A0h(1.625픽셀/틱). |
| `d_tbl_speed_lv1` | 2:8DA4 | 속도 단계 1: 방향 0~8마다 {vx, vy}. 축마다 02C3h(약 2.76픽셀/틱). |
| `d_tbl_speed_lv2` | 2:8DC8 | 속도 단계 2: 방향 0~8마다 {vx, vy}. 축마다 0340h(3.25픽셀/틱). |
| `d_tbl_speed_lv3` | 2:8DEC | 속도 단계 3 이상과 몸통 공격 중: 방향 0~8마다 {vx, vy}. 축마다 0393h(약 3.57픽셀/틱). |
| `d_tbl_jump_velocity` | 2:8E10 | 점프의 첫 높이 속도(8.8). player_load_jump_velocity가 읽고 바로 뒤의 방향별 표로 이어 간다. |
| `d_tbl_player_jump_dir_speed` | 2:8E12 | 점프 중 수평 속도: 방향 0~8마다 {vx, vy} (8.8). 이륙할 때 한 번 정해진다. |
| `d_tbl_shot_orbit_offset` | 2:9338 | 무기 4의 회전 탄이 도는 8자리 {상대 y, 상대 x}. 반지름 약 19h. 색인 = 카운터 & 7. |
| `d_tbl_shot6_speed` | 2:9348 | 무기 6(広)의 발사 순번별 속도 {vy, vx} (8.8). 색인 = g_weapon6_angle & 7. |
| `d_objB_part_rec_95F0` | 2:95F0 | 조각상의 부품 기록 7바이트. obj_b_load_part(뱅크 1 6160h)가 객체 +20h에 복사한다. |
| `d_objB_hitbox_rec_95F7` | 2:95F7 | 조각상의 판정 상자 기록 6바이트. obj_b_load_hitbox(뱅크 1 6184h)가 객체 +50h에 복사한다. |
| `d_objB_part_rec_9788` | 2:9788 | 얼굴의 부품 0. {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X} 7바이트, obj_b_load_part가 객체 +20h에 복사한다. |
| `d_objB_part_rec_978F` | 2:978F | 얼굴의 부품 1(평소 그림). 7바이트 기록인데 obj_b_load_next_part는 8바이트를 객체 +28h에 복사한다. |
| `d_objB_part_rec_9796` | 2:9796 | 얼굴의 부품 2(발사 직전 그림). 객체 +30h에 복사된다. |
| `d_objB_part_rec_979D` | 2:979D | 얼굴의 부품 3. 객체 +38h에 복사된다. 방식 0Ch = 그림 대신 지형 링 버퍼를 타일로 채운다(타일 번호 = 원본 Y 칸). |
| `d_objB_hitbox_rec_97A4` | 2:97A4 | 얼굴의 판정 상자 기록 6바이트. {표시, dy, dx, 높이, 폭, 판정 대상}. obj_b_load_hitbox가 읽는다. |
| `d_objB_part_rec_990A` | 2:990A | 가면의 부품 0(전체 그림). {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. obj_b_load_part가 객체 +20h에 복사한다. |
| `d_objB_part_rec_9911` | 2:9911 | 가면의 부품 1(눈동자). 객체 +28h에 복사된다. 원본 X는 objB_mask_eyes_track이 00h, 10h, 20h로 바꾼다. |
| `d_objB_part_rec_9918` | 2:9918 | 가면의 부품 2(부서진 그림). 객체 +30h에 복사된다. |
| `d_objB_hitbox_rec_991F` | 2:991F | 가면의 판정 상자 기록 6바이트. {표시, dy, dx, 높이, 폭, 판정 대상}. obj_b_load_hitbox가 읽는다. |
| `d_objB_part_rec_9994` | 2:9994 | 숨은 아이템의 부품 0. {방식, dy, dx, 높이, 폭, 원본 Y, 원본 X}. obj_b_load_part가 객체 +20h에 복사한다. |
| `d_formation02_template` | 2:9B79 | 편대 종류 2의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다. |
| `d_formation03_template` | 2:9C2D | 편대 종류 3의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다. |
| `d_formation04_template` | 2:9D4A | 편대 종류 4의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다. |
| `d_formation05_template` | 2:9E01 | 편대 종류 5의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다. |
| `d_formation06_template` | 2:9FF1 | 편대 종류 6의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix가 읽는다. |
| `d_formation_tpl_A112` | 3:A112 | 편대 틀 6바이트. formation_init_common이 슬롯 +00h~+05h에 복사한다. |
| `d_formation_tpl_A318` | 3:A318 | 편대 틀(형식은 A112h와 같음). |
| `d_formation_tpl_A451` | 3:A451 | 편대 틀(형식은 A112h와 같음). |
| `d_formation_tpl_A6B2` | 3:A6B2 | 편대 틀(형식은 A112h와 같음). |
| `d_formation_tpl_A91F` | 3:A91F | 편대 틀(형식은 A112h와 같음). |
| `d_formation_tpl_AA76` | 3:AA76 | 편대 슬롯의 처음 6바이트: {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix로 복사한다. |
| `d_objA18_param` | 3:AA9F | 타입 18h의 이동값 11바이트. obj_load_motion_template이 +07h~+11h에 복사한다. |
| `d_objA19_param` | 3:AAD7 | 타입 19h의 이동값 11바이트 (형식은 AA9Fh와 같음). |
| `d_objA18_box` | 3:AAE2 | 타입 18h, 19h, 1Ah의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA2F_param` | 3:AC60 | 타입 2Fh의 이동값 11바이트. {Y 속도(2), X 속도(2), 가속 사용, Y 가속(2), X 가속(2), 그림, 타이머}. |
| `d_objA2F_box` | 3:AC6B | 타입 2Fh의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA2D_param` | 3:ACC6 | 타입 2Dh/2Eh의 이동값 11바이트 (형식은 AC60h와 같음). |
| `d_objA2D_box` | 3:ACD1 | 타입 2Dh/2Eh의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA2D_colour` | 3:ACF0 | 큰 깃털이 깜박일 때의 색 (스프라이트 1개분). anim_colors가 읽는다. |
| `d_objA3x_box_0` | 3:AF44 | 타입 39h(보스 1)의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA3x_box_1` | 3:AF48 | 타입 34h(보스 3)의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA3x_box_2` | 3:AF4C | 타입 35h(보스 2)의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA3x_box_3` | 3:AF50 | 타입 36h(보스 4)의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA3x_box_4` | 3:AF54 | 타입 37h(보스 5)의 판정 상자 {dY, dX, 높이, 너비}. |
| `d_objA3x_box_5` | 3:AF58 | 타입 38h(보스 6)의 판정 상자 {dY, dX, 높이, 너비}. 보스 5의 상자와 같은 값이다. |
| `d_tbl_burst_8way` | 3:B670 | 8방향 탄의 속도 8개. {vx, vy} 워드 두 개씩, 8.8 고정소수점. burst_8way가 읽는다. |
| `d_objB06_part_rec` | 3:BE36 | 순간이동 블록의 부품 자료 7바이트. {종류 4(투명 복사), dy, dx, 높이 10h, 폭 10h, 원본 Y B0h, 원본 X 70h}. |
| `d_objB06_hitbox_rec` | 3:BE3D | 순간이동 블록의 판정 상자 6바이트. {80h = 상자 하나뿐, dy, dx, 높이 10h, 폭 10h, 판정 종류 0}. |
| `d_fill_bank3_end` | 3:BE43 | 뱅크 3 끝까지의 빈 공간 445바이트 (FFh). 읽는 코드를 찾지 못함. |
| `d_tbl_spawn_object_b` | 9:A130 | 구역별 객체 B 배치 목록의 주소 25개(색인 = g_area, 0부터). |
| `d_tbl_formation_object_a` | 9:A162 | 구역별 객체 A(적) 편대 목록의 주소 18개(색인 = g_area, 보스 구역은 없음). |
| `d_tbl_autospawn_mask` | 9:A186 | 구역별 자동 출현 마스크의 주소 18개(색인 = g_area). |
| `d_spawn_b_area00` | 9:A1AA | 구역 0(스테이지 1, 1열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area01` | 9:A1D3 | 구역 1(스테이지 1, 2열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area02` | 9:A20B | 구역 2(스테이지 1, 3열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area18` | 9:A243 | 구역 18(스테이지 1 보스 구역)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area19` | 9:A248 | 구역 19(스테이지 2 보스 구역)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area20` | 9:A24D | 구역 20(스테이지 3 보스 구역)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area21` | 9:A255 | 구역 21(스테이지 4 보스 구역)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area22` | 9:A25A | 구역 22(스테이지 5 보스 구역)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area23` | 9:A262 | 구역 23(스테이지 6 보스 구역)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area24` | 9:A267 | 구역 24의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_tbl_gate_dest` | 9:A269 | 관문 목적지 18개. 6바이트씩: {구역, 스크롤 행(워드), y, x, 점프 높이}. |
| `d_spawn_b_area03` | 9:A2D5 | 구역 3(스테이지 2, 1열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area04` | 9:A30A | 구역 4(스테이지 2, 2열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area05` | 9:A33C | 구역 5(스테이지 2, 3열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area06` | 9:A362 | 구역 6(스테이지 3, 1열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area07` | 9:A3A6 | 구역 7(스테이지 3, 2열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area08` | 9:A3DE | 구역 8(스테이지 3, 3열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area09` | 9:A41C | 구역 9(스테이지 4, 1열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area10` | 9:A45A | 구역 10(스테이지 4, 2열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area11` | 9:A48C | 구역 11(스테이지 4, 3열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area12` | 9:A4D9 | 구역 12(스테이지 5, 1열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area13` | 9:A51D | 구역 13(스테이지 5, 2열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area14` | 9:A564 | 구역 14(스테이지 5, 3열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area15` | 9:A599 | 구역 15(스테이지 6, 1열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area16` | 9:A5E6 | 구역 16(스테이지 6, 2열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_b_area17` | 9:A62A | 구역 17(스테이지 6, 3열)의 객체 B 배치 목록. {스크롤 행 / 종류<<10, 매개변수} 3바이트씩, FFFFh로 끝. |
| `d_spawn_a_area00` | 9:A67A | 구역 0(스테이지 1, 1열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area01` | 9:A6FD | 구역 1(스테이지 1, 2열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area02` | 9:A71D | 구역 2(스테이지 1, 3열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area03` | 9:A770 | 구역 3(스테이지 2, 1열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area04` | 9:A7A8 | 구역 4(스테이지 2, 2열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area05` | 9:A804 | 구역 5(스테이지 2, 3열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area06` | 9:A854 | 구역 6(스테이지 3, 1열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area07` | 9:A880 | 구역 7(스테이지 3, 2열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area08` | 9:A89A | 구역 8(스테이지 3, 3열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area09` | 9:A8C9 | 구역 9(스테이지 4, 1열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area10` | 9:A916 | 구역 10(스테이지 4, 2열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area11` | 9:A954 | 구역 11(스테이지 4, 3열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area12` | 9:A986 | 구역 12(스테이지 5, 1열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area13` | 9:A9F7 | 구역 13(스테이지 5, 2열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area14` | 9:AA2F | 구역 14(스테이지 5, 3열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area15` | 9:AA85 | 구역 15(스테이지 6, 1열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area16` | 9:AAE7 | 구역 16(스테이지 6, 2열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_spawn_a_area17` | 9:AB19 | 구역 17(스테이지 6, 3열)의 객체 A 편대 목록. {스크롤 행 / 종류<<9, 매개변수} 3바이트씩, 종류 0으로 끝. |
| `d_tbl_score_by_type` | 1:6A18 | 격파 점수표. 워드 27개, 색인 = 타입(00h~1Ah). enemyA_on_hit가 읽어 add_score에 넘긴다. |
| `d_tbl_colors_blink` | 1:6AB5 | 숨길 때 쓰는 색 목록. 0이 12개로 스프라이트 최대 수(12장)와 같다. obj_update_colors가 읽는다. |
| `d_tbl_sprite_shape_1` | 2:9409 | 객체 A와 적 탄의 모양 데이터 포인터 표. 91항목이고 색인은 모양 번호 1~91이다. |
| `d_shape_94BF` | 2:94BF | 모양 데이터. 첫 바이트가 형식이고 뒤에 스프라이트마다의 내용이 온다. 읽는 루틴: sprite_shape_apply. |
| `d_shape_94C1` | 2:94C1 | d_shape_94C1 = 원본 2:94C1 |
| `d_shape_94C3` | 2:94C3 | d_shape_94C3 = 원본 2:94C3 |
| `d_shape_94C6` | 2:94C6 | d_shape_94C6 = 원본 2:94C6 |
| `d_shape_94C9` | 2:94C9 | d_shape_94C9 = 원본 2:94C9 |
| `d_shape_94CC` | 2:94CC | d_shape_94CC = 원본 2:94CC |
| `d_shape_94CF` | 2:94CF | d_shape_94CF = 원본 2:94CF |
| `d_shape_94D4` | 2:94D4 | d_shape_94D4 = 원본 2:94D4 |
| `d_shape_94D9` | 2:94D9 | d_shape_94D9 = 원본 2:94D9 |
| `d_shape_94E2` | 2:94E2 | d_shape_94E2 = 원본 2:94E2 |
| `d_shape_94EB` | 2:94EB | d_shape_94EB = 원본 2:94EB |
| `d_shape_94F4` | 2:94F4 | d_shape_94F4 = 원본 2:94F4 |
| `d_shape_94FD` | 2:94FD | d_shape_94FD = 원본 2:94FD |
| `d_shape_950A` | 2:950A | d_shape_950A = 원본 2:950A |
| `d_shape_9517` | 2:9517 | d_shape_9517 = 원본 2:9517 |
| `d_shape_9533` | 2:9533 | d_shape_9533 = 원본 2:9533 |
| `d_shape_954F` | 2:954F | d_shape_954F = 원본 2:954F |
| `d_shape_9553` | 2:9553 | d_shape_9553 = 원본 2:9553 |
| `d_shape_9555` | 2:9555 | d_shape_9555 = 원본 2:9555 |
| `d_shape_9558` | 2:9558 | d_shape_9558 = 원본 2:9558 |
| `d_shape_955B` | 2:955B | d_shape_955B = 원본 2:955B |
| `d_shape_955E` | 2:955E | d_shape_955E = 원본 2:955E |
| `d_shape_9561` | 2:9561 | d_shape_9561 = 원본 2:9561 |
| `d_shape_9564` | 2:9564 | d_shape_9564 = 원본 2:9564 |
| `d_shape_9567` | 2:9567 | d_shape_9567 = 원본 2:9567 |
| `d_shape_9569` | 2:9569 | d_shape_9569 = 원본 2:9569 |
| `d_shape_956E` | 2:956E | d_shape_956E = 원본 2:956E |
| `d_shape_9575` | 2:9575 | d_shape_9575 = 원본 2:9575 |
| `d_spr_preset_80_16x32` | 1:6B9D | 정해진 배치 네 가지의 {dy, dx} 표. sprite_shape_apply가 형식 80h~83h에서 읽는다. |
| `d_spr_preset_81_16x16` | 1:6BA5 | d_spr_preset_81_16x16 = 원본 1:6BA5 |
| `d_spr_preset_82_32x32` | 1:6BA9 | d_spr_preset_82_32x32 = 원본 1:6BA9 |
| `d_spr_preset_83_32x48` | 1:6BB9 | d_spr_preset_83_32x48 = 원본 1:6BB9 |
| `d_tbl_rank_by_weapon` | 1:7060 | 무기 번호별 랭크 가산값 8개. rank_update가 g_weapon(0~6)으로 읽는다. 마지막 항목은 무기 번호 범위 밖이다. |
| `d_autospawn_rec_01` | 1:72BD | 자동 출현 기록 6개와 X 순환표. autospawn_tick_alloc_slot이 7바이트를 편대 슬롯(D500h)에 복사한다. |
| `d_autospawn_rec_09` | 1:72C4 | d_autospawn_rec_09 = 원본 1:72C4 |
| `d_autospawn_rec_0E` | 1:72CB | d_autospawn_rec_0E = 원본 1:72CB |
| `d_autospawn_rec_12` | 1:72D2 | d_autospawn_rec_12 = 원본 1:72D2 |
| `d_autospawn_rec_13` | 1:72D9 | d_autospawn_rec_13 = 원본 1:72D9 |
| `d_autospawn_rec_14` | 1:72E0 | d_autospawn_rec_14 = 원본 1:72E0 |
| `d_tbl_atan` | 1:7A0F | 각도 표와 사인 표. |
| `d_tbl_sine` | 1:7A4F | d_tbl_sine = 원본 1:7A4F |
| `d_tbl_item_icon` | 1:7B97 | 아이템 번호 10h~29h의 한자 그림 번호 26개. 색인 = 번호 - 10h. 위 7B8Eh가 읽는다. |
| `d_tbl_weapon_damage_flag` | 1:7D6E | 무기 번호(g_weapon 0~6)별 피해 플래그. probe_vs_box가 C'에 합친다. |
| `d_tbl_item_limit` | 1:7F79 | 아이템 번호별 보유 한도 40바이트. 색인 = 번호(0번은 안 씀). item_check_limit이 읽는다. |
| `d_tbl_joy_to_dir` | 2:8AEE | 입력 비트(bit0 상, 1 하, 2 좌, 3 우)를 방향 번호로 바꾸는 16바이트 표. |
| `d_tbl_weapon_sound` | 2:8FD6 | 무기 번호(0~6)별 발사음 번호. weapon_fire_input이 읽는다. |
| `d_tbl_weapon_ptr` | 2:906B | 무기 번호(0~6)별 기록 포인터. weapon_get_record가 읽는다. |
| `d_weapon_rec_0` | 2:9079 | 무기 0(기본)의 기록. 기록의 형식은 {탄 수 = 차지하는 칸 수, 탄 틀 번호(1부터)...}이다. |
| `d_weapon_rec_1` | 2:907B | 무기 1(炎)의 기록 {탄 수, 틀 번호}. |
| `d_weapon_rec_2` | 2:907D | 무기 2(双)의 기록 {탄 수, 틀 번호...}. |
| `d_weapon_rec_4` | 2:9080 | 무기 4(円)의 기록 {탄 수, 틀 번호...}. 데이터에서는 무기 3보다 앞에 있다. |
| `d_weapon_rec_3` | 2:9083 | 무기 3(散)의 기록 {탄 수, 틀 번호...}. |
| `d_weapon_rec_5` | 2:9087 | 무기 5(六)의 기록 {탄 수, 틀 번호...}. 칸 6개를 모두 쓰므로 앞 탄이 다 사라져야 쏠 수 있다. |
| `d_weapon_rec_6` | 2:908E | 무기 6(広)의 기록 {탄 수, 틀 번호}. |
| `d_tbl_bullet_tmpl_ptr` | 2:9090 | 탄 틀 포인터 15개. weapon_spawn_bullets가 (틀 번호 - 1)로 읽는다. |
| `d_bullet_templates` | 2:90AE | 탄 틀 15개. 하나가 12바이트: {타입, +1 카운터, 상대 y, 상대 x, vy(워드), vx(워드), 관통 횟수, |
| `d_bullet_tmpl_02` | 2:90BA | d_bullet_tmpl_02 = 원본 2:90BA |
| `d_bullet_tmpl_03` | 2:90C6 | d_bullet_tmpl_03 = 원본 2:90C6 |
| `d_bullet_tmpl_04` | 2:90D2 | d_bullet_tmpl_04 = 원본 2:90D2 |
| `d_bullet_tmpl_05` | 2:90DE | d_bullet_tmpl_05 = 원본 2:90DE |
| `d_bullet_tmpl_06` | 2:90EA | d_bullet_tmpl_06 = 원본 2:90EA |
| `d_bullet_tmpl_07` | 2:90F6 | d_bullet_tmpl_07 = 원본 2:90F6 |
| `d_bullet_tmpl_08` | 2:9102 | d_bullet_tmpl_08 = 원본 2:9102 |
| `d_bullet_tmpl_09` | 2:910E | d_bullet_tmpl_09 = 원본 2:910E |
| `d_bullet_tmpl_0A` | 2:911A | d_bullet_tmpl_0A = 원본 2:911A |
| `d_bullet_tmpl_0B` | 2:9126 | d_bullet_tmpl_0B = 원본 2:9126 |
| `d_bullet_tmpl_0C` | 2:9132 | d_bullet_tmpl_0C = 원본 2:9132 |
| `d_bullet_tmpl_0D` | 2:913E | d_bullet_tmpl_0D = 원본 2:913E |
| `d_bullet_tmpl_0E` | 2:914A | d_bullet_tmpl_0E = 원본 2:914A |
| `d_bullet_tmpl_0F` | 2:9156 | d_bullet_tmpl_0F = 원본 2:9156 |
| `d_formation01_template` | 2:9AE8 | 편대 종류 1의 슬롯 템플릿 {남은 수, 타이머, 간격, 타입, Y, X}. copy6_to_ix는 6바이트를 복사한다. |
| `d_spawn_m_area00` | 9:ACDC | 구역 0(스테이지 1, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area01` | 9:ACE2 | 구역 1(스테이지 1, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area02` | 9:ACE8 | 구역 2(스테이지 1, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area03` | 9:ACEE | 구역 3(스테이지 2, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area04` | 9:ACF4 | 구역 4(스테이지 2, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area05` | 9:ACFA | 구역 5(스테이지 2, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area06` | 9:AD00 | 구역 6(스테이지 3, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area07` | 9:AD06 | 구역 7(스테이지 3, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area08` | 9:AD0C | 구역 8(스테이지 3, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area09` | 9:AD12 | 구역 9(스테이지 4, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area10` | 9:AD18 | 구역 10(스테이지 4, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area11` | 9:AD1E | 구역 11(스테이지 4, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area12` | 9:AD24 | 구역 12(스테이지 5, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area13` | 9:AD2A | 구역 13(스테이지 5, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area14` | 9:AD30 | 구역 14(스테이지 5, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area15` | 9:AD36 | 구역 15(스테이지 6, 1열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area16` | 9:AD3C | 구역 16(스테이지 6, 2열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |
| `d_spawn_m_area17` | 9:AD42 | 구역 17(스테이지 6, 3열)의 자동 출현 마스크. 스크롤 32행 구간마다 1바이트, 비트의 뜻은 tbl_autospawn_mask 참고. |

## screens/01_handlers.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_add_hl_a` | 0:40A4 | HL에 A(0~255)를 더한다. |
| `z_state16_nop` (x) | 0:427D | 상태 16. 아무 일도 하지 않는다. 이 상태 번호를 쓰는 코드는 찾지 못했다. |
| `z_return_to_boot_seq` | 0:4447 | 게임을 끝내고 부팅 로고(상태 0)로 돌아간다. |
| `z_spawn_obj_b_kind_none` | 1:73BC | 표의 빈 종류가 오는 곳. 아무것도 하지 않는다. |
| `z_obj_b_upd_none` | 1:75A6 | 표의 빈 종류가 오는 곳. 아무것도 하지 않는다. |
| `z_obj_b_part_draw_none` (x) | 1:7661 | 부품 종류 1: 아무것도 그리지 않는다. |
| `z_obj_b_part_save_bg` | 1:7662 | 부품 종류 2: 부품이 덮을 화면 영역을 VRAM 페이지 1의 저장 칸에 복사한다. |
| `z_obj_b_part_copy_page1` | 1:7690 | 부품 종류 3과 8: VRAM 페이지 1의 그림을 화면에 그대로 복사한다. |
| `z_obj_b_part_copy_page1_transparent` | 1:7699 | 부품 종류 4: VRAM 페이지 1의 그림을 투명색(색 0)을 빼고 복사한다. |
| `z_obj_b_part_draw_scan_only` (x) | 1:76A2 | 부품 종류 5와 6: 76F8h의 검색으로 간다. EXX 없이 가므로 HL은 부품이 아니라 이 코드의 주소이다. |
| `z_obj_b_part_restore_bg` | 1:76A4 | 부품 종류 7: 저장해 둔 배경을 화면에 되돌리고 저장 칸을 반납한다. |
| `z_obj_b_part_draw_none_kind9` (x) | 1:76C4 | 부품 종류 9: 아무것도 하지 않는다. |
| `z_obj_b_part_draw_none_kind10` (x) | 1:76C5 | 부품 종류 0Ah: 아무것도 하지 않는다. 75FEh의 점프 대상이기도 하다. |
| `z_obj_b_part_fill_rect` | 1:76D0 | 부품 종류 0Bh: 사각형을 한 가지 색으로 칠한다. 원본 X 자리의 바이트가 색이다. |
| `z_obj_b_part_fill_ring` | 1:76DB | 부품 종류 0Ch: 배경 타일 링 버퍼의 사각형을 한 타일로 채운다. 원본 Y 자리의 바이트가 타일 번호이다. |
| `z_ending_st0_setup_scene1` | 6:AD2E | 엔딩 단계 0: 화면을 어둡게 한 뒤 비행 장면의 타일과 배경을 만든다. |
| `z_ending_st1_init_flight_objects` | 6:AD63 | 엔딩 단계 1: 30틱을 기다린 뒤 스프라이트 패턴을 올리고 비행 장면의 객체를 만든다. |
| `z_ending_st2_fade_in` | 6:AD76 | 엔딩 단계 2: 객체를 움직이면서 비행 장면의 팔레트로 밝아진다. 끝나면 단계 3. |
| `z_ending_st3_flight` | 6:AD86 | 엔딩 단계 3: 비행 장면을 진행한다. |
| `z_ending_st4_setup_scene2` | 6:AD8C | 엔딩 단계 4: 어두워진 뒤 둘째 장면의 그림을 그리고 반짝이는 별을 만든다. |
| `z_ending_next_step` | 6:ADB1 | 엔딩 단계를 1 올린다. 비행 대본의 명령 5로도 불린다. 파괴: HL, F. |
| `z_ending_st_wait_countdown` | 6:ADB6 | 엔딩 단계 5·10·16: g_countdown이 0이 될 때까지 기다린 뒤 다음 단계로 간다. |
| `z_ending_st6_fade_in_text1` | 6:ADBD | 엔딩 단계 6: 글 장면의 팔레트로 밝아진 뒤 글 1쪽을 그린다. 다음 대기는 256틱. |
| `z_ending_st7_page_text` | 6:ADD4 | 엔딩 단계 7: 글을 어둡게 했다가 다음 쪽을 그려 밝게 하기를 두 번 한다. |
| `z_ending_st8_wait_hidden_key` | 6:AE27 | 엔딩 단계 8: 256틱 동안 기다리며 HOME 키를 살핀다. 대기가 끝나면 단계 9로 간다. |
| `z_ending_st9_setup_scene3` | 6:AE5B | 엔딩 단계 9: 어두워진 뒤 제목 로고 화면을 만든다. 단계 10이 30틱 기다린다. |
| `z_ending_st11_fade_in_draw_block` | 6:AE7F | 엔딩 단계 11: 화면이 밝아진 뒤 「完」을 그린다. 다음 대기는 256틱. |
| `z_ending_st12_wait_queue_song67` | 6:AE91 | 엔딩 단계 12: 「完」을 256틱 보인다. 남은 틱이 90일 때 사운드 67h를 예약한다. |
| `z_ending_st13_scroll_credits` | 6:AEAA | 엔딩 단계 13: 제작진 자막을 매 틱 0.5픽셀씩 위로 올린다. 객체는 갱신하지 않는다. |
| `z_ending_credits_sub0_wait` | 6:AEDE | 자막 부단계 0: g_countdown번(8 x 32틱) 기다린 뒤 부단계를 올린다. |
| `z_ending_credits_sub1_print_list1` | 6:AEE8 | 자막 부단계 1: 첫 묶음(STAFF~AND YOU)에서 다음 줄을 출력한다. 아래로 이어진다. |
| `z_ending_print_next_credit_line` | 6:AEEB | 자막의 다음 줄을 화면 아래쪽(y=D8h)에 그린다. 묶음의 끝이면 부단계를 올린다. |
| `z_ending_credits_sub2_wait_reset` | 6:AF07 | 자막 부단계 2: 9 x 32틱 기다린 뒤 줄 번호를 0으로 되돌려 둘째 묶음을 준비한다. |
| `z_ending_credits_sub3_print_list2` | 6:AF12 | 자막 부단계 3: 둘째 묶음(PRESENTED~©KONAMI 1987)에서 다음 줄을 출력한다. |
| `z_ending_credits_sub4_wait_done` | 6:AF1E | 자막 부단계 4: 5 x 32틱 기다린 뒤 대기 120을 넣고 단계 14로 간다. 스크롤은 멈춘다. |
| `z_ending_st15_queue_song74` | 6:AF28 | 엔딩 단계 15: 페이드아웃 뒤에 재생할 사운드 74h를 예약하고 대기 90을 넣는다. |
| `z_ending_st14_wait_after_credits` | 6:AF32 | 엔딩 단계 14: 마지막 자막이 멈춘 화면을 120틱 보인다. |
| `z_ending_update_objects` | 6:AF7A | 엔딩에서 매 틱 하는 객체 처리: 스크롤 반영, 객체 A와 B 갱신, 스프라이트 전송. |
| `z_ending_flight_spawn_objB09` | 6:AFEB | 비행 대본 명령 2: 객체 B 종류 9(불사조)를 만든다. |
| `z_ending_flight_inc_objB09_state` | 6:AFF0 | 비행 대본 명령 3·4: 불사조의 상태를 1 올린다(0 점멸, 1 표시, 2 퇴장). |
| `z_objA_upd_31` | 6:B125 | 객체 A 타입 31h(엔딩의 주인공)의 갱신. y = CCh - (작업 영역 0의 거리 - 작업 영역 1의 거리). |
| `z_objA_upd_32` | 6:B174 | 객체 A 타입 32h(비행 장면의 별)의 갱신. 8틱마다 색을 바꾸고 배경 속도로 아래로 흐른다. |
| `z_objA_init_32` | 6:B1B6 | 객체 A 타입 32h의 초기화. 모양 53h를 정하고 b06_L_B392에서 색 변화의 위상을 정한다. |
| `z_objA_init_31` | 6:B1BD | 객체 A 타입 31h의 초기화. 속도로 움직이는 공통 처리를 끄고 처음 y와 모양을 정한다. |
| `z_ending_flight_start_accel_obj1` | 6:B256 | 비행 대본 명령 0: 주인공 쪽 작업 영역의 가속을 시작한다. |
| `z_ending_flight_start_accel_obj2` | 6:B25C | 비행 대본 명령 1: 배경 쪽 작업 영역의 가속을 시작한다. 파괴: AF, HL, IX. |
| `z_objB_upd_09` | 6:B270 | 객체 B 종류 9(엔딩 비행 장면의 불사조)의 갱신. +1의 상태로 나눠 처리한다. |
| `z_objB09_st0_blink` | 6:B27F | 불사조 상태 0: 2틱마다 불사조와 주인공을 함께 보였다 감췄다 한다. |
| `z_objB09_st1_show` | 6:B29C | 불사조 상태 1: 주인공은 감추고 불사조만 계속 보인다. 주인공이 불사조로 바뀐 모습이다. |
| `z_objB09_st2_leave_up` | 6:B2A8 | 불사조 상태 2: 화면 전체를 틱마다 1픽셀 올리며 불사조를 화면 위로 내보낸다. |
| `z_objB_init_09` | 6:B315 | 객체 B 종류 9(불사조)의 초기화. 위치를 정하고 부품 4개를 붙인다. |
| `z_objA_init_33` | 6:B38A | 객체 A 타입 33h의 초기화. 움직이지 않게 하고 모양 54h를 정한다. |
| `z_objA_upd_33` | 6:B39F | 객체 A 타입 33h(둘째 장면의 별)의 갱신. 8틱마다 색만 바꾼다. |
| `z_set_state` | 0:432E | 게임 상태를 A로 바꾼다. 단계 = 0, g_state_timer = 20h. |
| `z_draw_text_run_scrolled` | 0:4FC8 | 스크롤 좌표용 문자 반복부. 좌표를 직접 정한 호출자는 이곳으로 들어온다. |
| `z_obj_b_list_terminate` | 1:61CD | 파트나 충돌 상자 목록의 다음 자리에 0을 써서 목록을 끝낸다. |

## screens/02_common.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_anim_colors` | 1:70FD | 두 색 목록을 번갈아 적용한다. 입력: IX, B = 카운터 마스크, DE = 다른 색 목록. 파괴: AF, B, DE, HL |
| `z_spawn_obj_b_kind_from_b` | 1:7349 | B에 준 종류로 객체 B를 만든다. |
| `z_spawn_obj_b_by_kind` | 1:735F | 종류에 맞는 빈 칸을 찾아 IX로 잡고 종류별 초기화 루틴으로 점프한다. |
| `z_obj_b_free` | 1:75CC | 객체 B를 없앤다. 입력: IX = 객체. 호출: 뱅크 2, 3, 6의 객체 B 처리. 파괴: A, B, DE, HL |
| `z_shot_power_apply` | 1:7FA9 | 사격 단계에 맞는 동시 발사 수와 탄 수명을 정한다. 입력: g_shot_power. 파괴: A, DE, HL. |
| `z_draw_text_list_scrolled` | 0:4FBE | draw_text_list와 같은 일을 하되 y에 g_vscroll_px를 더해, 스크롤된 화면의 제 위치에 그린다. |
| `z_obj_b_init_slot` | 1:6134 | 객체 B 한 칸(80h바이트)을 초기화한다. 종류를 쓰고 나머지는 0, Y는 F8h(화면 바로 위)로 둔다. |
| `z_ring_fill_tile_rect` | 1:631A | 지도 링 버퍼의 직사각형을 한 가지 타일로 채운다. VRAM은 바꾸지 않는다. |
| `z_obj_set_colors` | 1:6EF3 | 객체 타입의 색 목록을 찾아 아래 obj_write_sprite_colors로 이어진다. |
| `z_obj_write_sprite_colors` | 1:6EF9 | 색 목록(DE)을 스프라이트마다 한 바이트씩 항목의 색 칸(+25h부터 5바이트 간격)에 쓴다. |
| `z_add_de_a` | 0:40A9 | DE에 A(0~255)를 더한다. add_hl_a의 DE판. |

## screens/03_states.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_state00_boot_seq` | 0:427E | 상태 0: 부팅 로고. 단계 0 준비 → 1 로고 펼치기 → 2 대기 → 3 어둡게 → 4 타이틀 화면 만들기 → 상태 1. |
| `z_set_timer_next_substate` | 0:4345 | g_state_timer = A로 하고 아래 next_substate로 이어진다. 입력: A. |
| `z_next_substate` | 0:4348 | 현재 상태의 단계를 1 올린다. 파괴: HL, F. 뱅크 2, 6, 9에서도 부른다. |
| `z_next_state` | 0:4390 | 다음 번호의 상태로 넘어간다. 단계 = 0, 타이머 = 20h. 파괴: A, F, HL. |
| `z_state01_title` | 0:42C3 | 상태 1: 타이틀. 단계 0 밝게 → 1 대기 → 2 어둡게 → 상태 2(데모). |
| `z_state02_demo` | 0:42EB | 상태 2: 데모 재생. 단계 0에서 준비하고 단계 1에서 플레이 갱신을 돌린다. |
| `z_set_state_from_b` | 0:43ED | 상태를 B로 바꾼다. 입력: B = 새 상태. 단계와 타이머는 set_state가 정한다. 뱅크 2, 6, 9에서도 부른다. |
| `z_state03_play_start` | 0:434D | 상태 3: 플레이 시작. 단계 0 곡 요청 → 1 "PLAY START" 점멸 → 2 새 게임 변수 초기화 → 상태 4. |
| `z_draw_text_list` | 0:4F87 | 텍스트 목록을 화면(페이지 0)에 그린다. 스크롤은 더하지 않는다. |
| `z_erase_text_list` | 0:4F8B | 같은 목록을 읽되 모든 문자를 코드 0(빈칸)으로 그려 글을 지운다. |
| `z_state04_stage_setup` | 0:4383 | 상태 4: 스테이지 준비. 단계 0에서 잔기를 하나 줄이고, 단계 1에서 지역을 적재한 뒤 상태 5로 간다. |
| `z_state05_play` | 0:43B5 | 상태 5: 플레이. 한 틱의 플레이를 갱신하고, 끝났는지와 기능 키를 확인한다. |
| `z_state06_rest_check` | 0:4411 | 상태 6: 사망 뒤 잔기 확인. 잔기가 남았으면 상태 4(재시작), 0이면 게임 오버(상태 7)로 간다. |
| `z_state07_game_over` | 0:4439 | 상태 7: 게임 오버. 단계 0 화면 표시 → 1 컨티뉴 선택 대기 → 2 곡이 끝나면 재시작. |
| `z_state08_rest_inc` | 0:44A0 | 상태 8: 스테이지가 바뀔 때 area_change가 고른다. 잔기를 1 늘리고 상태 4로 간다. |
| `z_state10_pause` | 0:44AD | 상태 10: F1 일시정지. 단계 0 창 열기 → 1 키 대기 → 2 닫고 복귀. 1에서 HOME을 누르면 3(암호 화면). |
| `z_consume_snd_save_lock` | 0:45F0 | 사운드 보관 잠금(g_snd_save_lock)을 푼다. 잠겨 있었으면 B=0, 아니면 B를 그대로 둔다. |
| `z_state12_ending` | 0:4603 | 상태 12: 엔딩. 단계 0에서 준비하고 단계 1에서 뱅크 6의 ending_update를 매 틱 부른다. |
| `z_state13_key_F2` | 0:4647 | 상태 13: F2 무기 구입 창. 뱅크 9의 powerup_menu_update를 부른다. B = 단계를 그대로 넘긴다. |
| `z_state17_key_F3` | 0:465A | 상태 17: F3 아이템 정보 화면. 뱅크 6의 item_info_screen_update를 부른다. B = 단계를 그대로 넘긴다. |
| `z_state18_message` | 0:466D | 상태 18: 조각상의 메시지 창. 뱅크 6의 message_screen_update를 부른다. B = 단계를 그대로 넘긴다. |
| `z_state_post` | 0:4680 | 상태 0~2이거나 데모 중일 때 상태 처리기 뒤에 이어 실행된다(main_tick이 주소를 스택에 넣어 둠). |
| `z_mute_attract_sound` | 0:46DB | 타이틀·데모의 소리를 끈다. state_post에서 RETURN이 눌려 있을 때 부른다. |
| `z_draw_continue_prompt` | 0:471B | 게임 오버 화면에 "F5 > CONTINUE"를 그린다. 호출: state07_game_over. |
| `z_init_new_game_vars` | 0:47B6 | 새 게임의 변수를 초기화한다: C155h~F000h를 지우고 잔기, 무기, 지역의 첫 값을 넣는다. |
| `z_add_score` | 0:4815 | 점수에 HL을 더한다(이진, 100점 단위). 누적 1000(= 100,000점)마다 잔기를 1 늘린다. |
| `z_draw_bcd_digits` | 0:4850 | BCD 수를 B바이트(자리 수 = B x 2) 그린다. 앞자리의 0도 그린다. |
| `z_draw_digit_advance` | 0:4860 | 숫자 한 자리를 그리고 x를 8 늘린다. 입력: A의 하위 4비트, D = x, E = y. 출력: D += 8. |
| `z_read_word_table_de` (x) | 0:486C | DE가 가리키는 워드 표에서 A번째 항목을 읽는다. |
| `z_read_word_table_hl` (x) | 0:4875 | HL이 가리키는 워드 표에서 A번째 항목을 읽는다. 아래로 이어진다. |
| `z_read_word_at_hl_plus_a` | 0:4876 | HL + A에 있는 워드를 읽는다. 입력: HL, A = 바이트 거리. 출력: HL = 워드, A = 하위 바이트. |
| `z_bin16_to_bcd` | 0:4893 | 16비트 이진수 HL을 BCD로 바꾼다. B=0으로 하고 아래 24비트 변환으로 이어진다. |
| `z_bin24_to_bcd` | 0:4895 | 24비트 이진수 B:HL을 BCD 6자리 C:D:E로 바꾼다. 999,999를 넘는 자리는 버려진다. |
| `z_add_tile_offset_from_xy` | 0:48B3 | 32칸 폭의 타일 버퍼 HL에 픽셀 좌표의 타일 위치를 더한다: HL += (y/8)*32 + x/8. |
| `z_screen_to_ring_addr` (x) | 0:48BF | 화면 좌표의 타일이 든 지도 링 버퍼 주소를 구한다. 세로 스크롤을 더하고 아래로 이어진다. |
| `z_ring_addr_from_xy` | 0:48C3 | 픽셀 좌표를 링 버퍼 주소로 바꾼다: HL = g_map_ring + (A/8)*32 + D/8. |
| `z_cp_hl_bc` | 0:491B | HL과 BC를 부호 없는 16비트로 비교한다. 플래그는 cp HL,BC와 같다(carry = HL < BC, zero = 같음). |
| `z_draw_tile_transparent_scrolled` | 0:4937 | 타일 A를 색 0은 투명하게 두고 화면에 겹쳐 그린다(스크롤 반영). |
| `z_popup_window_open` | 0:4941 | 화면 위에 창을 연다. 창이 덮을 화면을 페이지 1의 (10h,0)에 저장하고 그 자리를 한 색으로 채운다. |
| `z_popup_window_open_at_de` | 0:4944 | popup_window_open과 같지만 저장할 곳을 호출자가 정한다. |
| `z_fill_rect_scrolled` (x) | 0:4961 | 화면의 사각형을 한 색으로 채운다(스크롤 반영). 저장은 하지 않는다. 창의 안쪽을 칠할 때 쓴다. |
| `z_popup_window_close` | 0:496D | popup_window_open으로 연 창을 닫고 저장한 화면을 되돌린다. |
| `z_popup_window_close_from_de` | 0:497B | 페이지 1에 저장한 화면을 되돌리고 복사가 끝날 때까지 기다린다. |
| `z_popup_window_close_reload_tiles` | 0:4972 | 창을 닫은 뒤 타일 그림을 모두 다시 올린다. |
| `z_play_screen_init` | 0:4C78 | 새 게임의 플레이 화면을 준비한다. 화면을 끄고 지운 뒤 기본 팔레트를 넣고 다시 켠다. |
| `z_screen_clear_and_enable` (x) | 0:4C8D | 스프라이트를 숨기고 페이지 0을 색 15로 지운 뒤 화면을 켠다. 아래 screen_enable로 이어진다. |
| `z_palette_load_default_list` | 0:4D2D | 기본 팔레트(색 12~15)를 넣는다. 호출: play_screen_init, 뱅크 1 boot_logo_setup |
| `z_draw_char` | 0:4FA3 | 글자 하나(8x8)를 페이지 1의 글꼴에서 페이지 0의 (D,E)로 복사한다. HMMM이라 배경까지 덮는다. |
| `z_erase_text_list_scrolled` | 0:4FC2 | 스크롤 좌표용 지우기. 문자마다 8x8을 색 15(FFh)로 칠한다. |
| `z_draw_char_scrolled` (x) | 0:4FE7 | 글자 하나를 스크롤된 화면 위치에 그린다. 색 0 픽셀은 건너뛴다(투명 LMMM). |
| `z_tile_index_to_sheet_xy` (x) | 0:507B | 타일 번호를 그림 시트의 픽셀 좌표로 바꾼다. 시트는 한 줄에 8x8 타일 32개다. |
| `z_advance_tile_cursor` (x) | 0:5095 | 타일 좌표를 한 칸 오른쪽으로 옮긴다. x가 256을 넘어 0이 되면 y를 8 늘린다. |
| `z_copy_tile_rect_to_buffer_ea00` | 0:51C8 | 타일 번호 사각형을 g_probes(EA00h)부터의 32칸 폭 임시 버퍼에 복사한다. 스크롤은 더하지 않는다. |
| `z_input_update_from_a` | 0:533B | A의 입력값으로 g_input_held와 g_input_pressed를 갱신한다. |
| `z_update_edge_held` | 0:533E | 눌림 상태를 새 값으로 바꾸고, 바로 앞 바이트에 새로 눌린 비트를 쓴다. |
| `z_load_message_window_tiles` | 0:558A | 메시지 창 타일을 페이지 1의 맨 위에 푼다. 지역 타일을 덮어 쓴다. 뱅크 6 BB71h가 부른다. |
| `z_load_ending_tiles_picture1` | 0:5592 | 엔딩의 첫 그림 타일을 페이지 1의 맨 위에 푼다. 뱅크 6의 ending_st0_setup_scene1이 부른다. |
| `z_load_ending_tiles_picture2` (x) | 0:559A | 엔딩의 둘째 그림 타일을 페이지 1의 맨 위에 푼다. 뱅크 6의 ending_st4_setup_scene2가 부른다. |
| `z_load_area_palettes` | 0:55A2 | 팔레트를 기본, 지역 그룹, 지역 순서로 적용한다. 나중 것이 앞의 색을 덮는다. |
| `z_palette_load_list_banked4` | 0:55C6 | 뱅크 4~6에 있는 팔레트 목록 하나를 적용하고 기본 뱅크로 되돌린다. |
| `z_draw_map_tile` (x) | 0:5879 | 배경 타일 한 장을 페이지 1의 그림 시트에서 화면으로 복사한다. |
| `z_blit_ring_to_screen` (x) | 0:589F | 링 버퍼 전체(32x32 타일)를 페이지 0에 그린다. 아래 draw_map_tile_rect로 이어진다. |
| `z_draw_map_tile_rect` (x) | 0:58AD | 타일 번호 배열을 직사각형으로 그린다. 번호 0도 그린다. |
| `z_draw_tilemap` | 0:58C3 | 타일 번호 배열을 직사각형으로 그리되 번호 0인 칸은 건너뛴다. |
| `z_draw_buffer_ea00_screen` | 0:58DC | EA00h 버퍼에 만들어 둔 32x32 타일 화면을 투명 복사로 그린다. 아래로 이어진다. |
| `z_draw_tile_rect_scrolled` | 0:58E5 | 타일 번호 배열을 스크롤에 맞춰 투명 복사로 그린다. 번호 0인 칸은 건너뛴다. |
| `z_palette_apply_title` | 0:5A4D | 타이틀 팔레트 16색을 페이드 없이 바로 설정한다. 파괴: AF, BC, DE, HL. |
| `z_title_screen_blank_setup` | 0:5A60 | 타이틀을 그리기 전에 화면을 비우고 팔레트를 검게 한다. |
| `z_draw_title_screen` | 0:5A84 | 타이틀 그림 두 장과 로고를 그린다. 아래 draw_title_logo로 이어진다. |
| `z_draw_title_logo` | 0:5AC0 | 로고 「火の鳥」와 부제 「鳳凰編」을 그리고 화면을 켠다. |
| `z_title_screen_build` | 0:5B07 | 타이틀 그림과 글자를 그리고 팔레트 페이드를 준비한다. 파괴: AF, BC, DE, HL. |
| `z_palette_fade_set_target` (x) | 0:5B70 | 페이드 인의 목표 팔레트를 복사한다. 입력: HL = 32바이트 팔레트. 파괴: BC, DE, HL. |
| `z_palette_fade_in_2_entries` (x) | 0:5B25 | 페이드 인을 두 색만큼 진행한다. 출력: Z = 페이드 끝. 파괴: AF, BC, DE, HL과 보조 레지스터. |
| `z_palette_fade_in_entry` (x) | 0:5BAC | 색 하나의 R, B, G를 목표값과 다르면 각각 1씩 늘린다. |
| `z_palette_fade_out_2_entries` (x) | 0:5B31 | 페이드 아웃을 두 색만큼 진행한다. 출력: Z = 페이드 끝. 파괴: AF, BC, DE, HL. |
| `z_palette_fade_out_entry` (x) | 0:5B88 | 색 하나의 R, B, G를 각각 1씩 줄인다. 0이면 그대로 둔다. |
| `z_palette_fade_next_entry` (x) | 0:5B79 | 페이드 카운터를 줄이고 이번에 바꿀 색을 고른다. |
| `z_mem_clear_bc_plus_1` | 0:5DE9 | HL부터 BC + 1바이트를 0으로 지운다. 파괴: BC, DE, HL. |

## screens/04_objects_demo_area.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_fill_zero_stride` (x) | 1:6150 | 일정한 간격으로 떨어진 바이트 B개를 0으로 지운다. 객체 배열의 첫 바이트(사용 표시)를 지우는 데 쓴다. |
| `z_obj_b_load_part` | 1:6160 | 객체 B의 첫 그림 조각(파트 0, +20h~+27h)을 원본 기록에서 채운다. |
| `z_obj_b_load_next_part` | 1:61A3 | 객체 B의 다음 그림 조각 하나를 8바이트 그대로 복사한다. |
| `z_objB_flush_pending_parts` | 1:623C | 그리기를 미룬 파트 가운데 화면 안에 다 들어온 것을 그리게 한다. |
| `z_objB_part0_flush_if_visible` | 1:6258 | 파트 0이 그릴 수 있는 높이에 있으면 그리기를 요청하고 대기 비트를 지운다. |
| `z_objB_part1_flush_if_visible` | 1:6277 | 파트 1(+28h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit6이다. |
| `z_objB_part2_flush_if_visible` | 1:6296 | 파트 2(+30h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit5이다. |
| `z_objB_part3_flush_if_visible` | 1:62B5 | 파트 3(+38h)에 대해 objB_part0_flush_if_visible과 같은 일을 한다. 대기 비트는 bit4이다. |
| `z_demo_start` | 1:6333 | 다음 데모를 시작한다. 데모 번호에 맞는 지역·위치·무기·아이템을 넣고 지역을 적재한다. |
| `z_demo_give_full_shot_power` | 1:63BB | 데모용으로 자원 40, 사격 단계 3, 자동 연사를 준다. |
| `z_demo_play_update` | 1:63CB | 데모 중의 한 틱을 진행한다. 끝내기 전 대기 중이면 화면을 멈춘 채 둔다. |
| `z_demo_input_step` | 1:63D9 | 데모의 입력을 한 틱 만든다. 끝 대기 중이면 대기 카운터를 줄이고 다 되면 데모를 끝낸다. |
| `z_demo_input_read` | 1:63F6 | 데모 입력 자료에서 이번 틱의 입력을 읽는다. 자료는 {입력, 지속 틱} 2바이트 기록의 나열이다. |
| `z_demo_stream_get_record` | 1:6432 | 현재 데모의 입력 자료에서 (HL)번 기록 2바이트를 읽는다. |
| `z_demo_show_caption` | 1:6479 | 데모 자막을 표시한다. 자막 자리 128x64를 VRAM 페이지 1로 옮겨 두고, 표시가 끝나면 되돌린다. |
| `z_area_change` | 1:64CB | 예약된 지역 변경을 실행한다. 요청 비트를 지우고 바로 아래 area_enter_after_gate로 이어진다. |
| `z_area_info_store` | 1:65AE | 지역 정보를 전역 변수에 저장한다. area_info_lookup의 출력을 그대로 받는다. |
| `z_area_info_lookup` | 1:65BD | 지역 번호로 스테이지·그룹·열을 찾는다. |
| `z_restart_set_stage_start` | 1:65CD | 고른 스테이지의 가운데 열 시작 위치로 가도록 재시작 기록을 만든다. |
| `z_area_from_stage_column` | 1:65F3 | 스테이지와 열로 일반 지역 번호를 구한다: (스테이지 - 1) x 3 + 열 |
| `z_play_latch_destroy_freeze_requests` | 1:6654 | 플레이 틱마다 일괄 파괴와 스크롤 정지 요청을 받아 이번 틱의 상태 변수로 옮긴다. |
| `z_area_start_timer_dec` | 1:666A | g_area_start_timer를 1 줄인다. 0이 아닌 동안 객체 B(얼굴·가면)가 플레이어 가까이에 있으면 없어진다. |
| `z_mass_destroy_latch` | 1:666E | 일괄 파괴 요청이 있으면 이번 한 틱만 유효한 g_screen_clear_now로 옮기고 효과음을 낸다. |
| `z_scroll_freeze_latch` | 1:667F | 스크롤 정지 요청이 있으면 이번 틱의 스크롤을 멈춘다. 요청 비트는 건 쪽이 지울 때까지 남는다. |
| `z_boot_logo_setup` | 1:668C | 부팅 로고 화면을 준비한다. 로고는 안 보이는 페이지 1에 그려 두고 페이지 0은 흰색으로 채운다. |
| `z_boot_logo_reveal_step` | 1:66EE | 부팅 로고를 위에서부터 한 줄씩 늘려 가며 페이지 0에 보여 준다. |
| `z_enemyA_update_slots` | 1:681C | 객체 A 10칸을 차례로 갱신한다. 새로 만들지는 않는다. |
| `z_obj_copy_pos_to_prev_slot` | 1:6862 | 객체의 Y와 X 정수부를 바로 앞 칸(IX-80h)의 객체에 복사한다. +68h bit0이 켜진 객체가 매 틱 쓴다. |
| `z_enemyA_dispatch` | 1:686F | 타입별 갱신 루틴으로 분기한다. 입력: IX. 처리 루틴의 ret은 enemyA_update_slots로 돌아간다. |
| `z_obj_apply_accel` | 1:68F7 | 속도에 가속도를 더한다(16비트, 8.8 고정소수점). 입력: IX. 파괴: DE, HL, F |
| `z_obj_apply_velocity` | 1:691E | 좌표에 속도를 더한다. Y를 갱신한 뒤 DE = X 속도로 아래 obj_add_de_to_x에 이어진다. |
| `z_enemyA_on_hit` | 1:6945 | 피격 플래그가 있는 객체 A의 피해를 계산하고, 격파됐으면 점수·아이템·폭발을 처리한다. |
| `z_obj_turn_into_explosion` | 1:699D | 객체를 폭발(타입 2Ch)로 바꾼다. 스프라이트를 모두 반납한 뒤 2장을 다시 예약하고 아래로 이어진다. |
| `z_obj_apply_damage` | 1:69F3 | 피격 플래그를 읽어 지우고 체력에서 피해를 뺀다. 출력: carry = 1이면 격파. 파괴: AF, B |
| `z_obj_free_if_offscreen` | 1:6A72 | 화면 밖으로 나간 객체를 해제한다. 조건: Y >= E3h, X >= F8h, X < 07h 가운데 하나. |
| `z_obj_free` | 1:6A83 | 객체 A 하나(IX)를 해제한다. HL = IX로 두고 아래로 이어진다. 파괴: AF, B, DE, HL |
| `z_obj_update_colors` | 1:6A9F | 점멸 표시에 맞춰 스프라이트 색을 지우거나 타입의 원래 색으로 되돌린다. 입력: IX. 파괴: AF, B, DE, HL |
| `z_obj_screen_clear_convert` | 1:6AC1 | 적 일괄 파괴: 보이는 일반 적을 플레이어 반대쪽으로 흩어지는 객체(타입 3Ah)로 바꾼다. |
| `z_set_vy` | 1:792A | 객체의 Y 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 아래가 양수). 여러 뱅크에서 부른다. |
| `z_enemyA_apply_shapes` | 1:6B1F | 객체 A 10칸 가운데 살아 있는 칸마다 sprite_shape_apply를 부른다. 파괴: AF, BC, DE, HL |
| `z_sprite_shape_apply` | 1:6B34 | 객체의 모양 번호(+10h)에 맞춰 스프라이트마다 {Y 차이, X 차이, 패턴 번호}를 채운다. |
| `z_enemyA_sprites_to_sat` | 1:6BDA | 객체 A 10칸을 스프라이트 속성·색 버퍼에 쓴다. 파괴: AF, BC, DE, HL과 HL' |
| `z_obj_sprites_to_sat` | 1:6BF1 | 객체 하나의 스프라이트를 속성 버퍼(Y, X, 패턴)와 색 버퍼(16줄)에 쓴다. |
| `z_object_a_alloc` (x) | 1:6D62 | 인자 0으로 객체 A를 만드는 입구. 입력: C = 타입, E = Y, D = X. 아래로 이어진다. |
| `z_obj_set_sprite_sat_slot` (x) | 1:6F10 | 생성 중인 객체(E803h)의 스프라이트 E번 항목에 속성표 위치 D를 적는다. 파괴: AF (HL은 보존) |
| `z_item_spawn` | 1:73E1 | 아이템을 내놓는다. 이미 한도만큼 가진 아이템이면 대신 점수 표시(객체 A 타입 2Fh)를 만든다. |
| `z_spawn_score_popup` | 1:73F4 | 점수 표시용 객체 A(타입 2Fh)를 만든다. 입력: D = X, E = Y. IX는 보존한다. |
| `z_item_spawn_kind` | 1:73FE | 아이템 번호에 따라 객체 A 또는 배경에 그리는 타일 아이템을 만든다. |
| `z_item_spawn_tile_check` | 1:7434 | 아이템(16x16)이 덮을 타일 2x2칸 가운데 타일 0이 있으면 놓지 못하게 한다. |
| `z_item_find_free_slot` | 1:749D | 아이템 배열(16칸, 칸마다 10h바이트)에서 빈 칸을 찾는다. |
| `z_obj_b_find_free_slot_d300` | 1:74AC | 종류 1~5가 쓰는 객체 B의 6·7번 칸(D300h, D380h)에서 빈 칸을 찾는다. |
| `z_obj_b_find_free_slot` | 1:74B3 | 객체 B의 0~5번 칸에서 빈 칸을 찾는다. |
| `z_spawn_state_clear` (x) | 1:74E7 | 객체 B와 아이템을 모두 비우고 배치 색인과 배경 저장 칸 표시를 지운다. 파괴: A, BC, DE, HL |
| `z_enemyB_update_all` | 1:7537 | 객체 B 8칸을 차례로 갱신한다. |
| `z_enemyB_update` | 1:754E | 객체 B 하나를 스크롤만큼 내리고 종류별 갱신 루틴으로 점프한다. |
| `z_enemyB_draw_all` | 1:7601 | 객체 B 8칸의 그림 부품 가운데 다시 그릴 것을 그린다. |
| `z_obj_b_draw_parts` (x) | 1:7618 | 객체 B 하나의 부품(최대 4개)을 훑어 다시 그리기 표시(bit7)가 있는 것만 그린다. 입력: HL = 객체. |
| `z_obj_b_part_draw_dispatch` (x) | 1:763F | 부품 종류의 하위 4비트로 그리기 방법을 골라 점프한다. 다시 그리기 표시(bit7)는 여기서 지워진다. |
| `z_bg_save_vram_pos_from_ix40` (x) | 1:7707 | 객체 B의 +40h(1~8)를 저장 칸 번호로 삼아 VRAM 위치를 구한다. 호출: obj_b_part_save_bg. |
| `z_obj_b_part_read_copy_params` (x) | 1:7739 | 부품의 필드를 VDP 복사에 쓸 값으로 바꾼다. |
| `z_set_vx` | 1:7931 | 객체의 X 속도를 넣는다. 입력: IX = 객체, DE = 속도(8.8, 오른쪽이 양수). 여러 뱅크에서 부른다. |
| `z_calc_aimed_velocity_with_speed` | 1:7948 | 객체에서 플레이어로 향하는 속도를 구한다. |
| `z_calc_aim_angle_to_player` | 1:7995 | 점(D = X, E = Y)에서 플레이어로 향하는 각도를 구한다. 목표 좌표를 채우고 calc_aim_angle_to_point로 이어진다. |
| `z_neg_de` | 1:79E9 | DE의 부호를 바꾼다(2의 보수). 파괴: A. 뱅크 3에서도 부른다. |
| `z_scale_speed_by_sine` | 1:79F1 | 속력에 사인값을 곱해 속도로 바꾼다. DE = (g_scratch × E) >> 5. |
| `z_mul8_h_by_e` | 1:7A03 | 8비트 곱셈. HL = H × E. 파괴: B, D(= 0), F. |
| `z_enemyA_array_clear` (x) | 1:7B01 | 객체 A 배열 10칸(D700h부터 500h바이트)을 0으로 지운다. 뱅크 6의 엔딩에서도 부른다. |

## screens/05_maps.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_item_draw_icon` | 1:7B66 | 아이템 그림 하나를 화면에 그린다. 입력: A = 아이템 번호(그림 = 번호 + 1Fh), HL = 아이템 칸 + 1. |
| `z_item_check_limit` | 1:7F62 | 아이템을 더 가질 수 있는지 본다. 입력: C = 번호(1부터). 출력: carry = 1이면 한도 미만, HL = 칸 주소. 파괴: A, B, DE. |
| `z_clear_timed_item_effects` | 2:80CF | 시간제 아이템 효과(무적, 몸통 공격, 스크롤 정지)와 아이템 0Ch 칸을 모두 끈다. |
| `z_tile16_index_to_sheet_xy` | 2:819B | 16x16 그림 칸 번호를 그림 시트(VRAM 페이지 1)의 좌표로 바꾼다. 한 줄에 16칸이고 Y 90h에서 시작한다. |
| `z_area_map_draw_layout` | 2:82DB | 지역 지도 화면을 그린다: 지도 타일을 올리고, 창 바탕을 칠하고, 현재 스테이지의 지도를 놓는다. |
| `z_area_map_blink_player_marker` | 2:831E | 지역 지도 위에 플레이어 위치를 2x2픽셀 점으로 찍는다. 부를 때마다 색을 정하므로 점이 깜박인다. |
| `z_hl_mod_bc` | 2:8373 | HL을 BC로 나눈 나머지를 뺄셈 반복으로 구한다. |
| `z_stage_map_draw_nodes` | 2:837C | 스테이지 지도의 칸을 EA00h 버퍼에 놓는다. 화면에는 뒤에 draw_buffer_ea00_screen이 옮긴다. |
| `z_stage_map_draw_node_tiles` | 2:83D1 | 칸 기록 하나를 읽어 6x6타일 그림을 EA00h 버퍼에 복사한다. |
| `z_stage_map_read_node_record` | 2:83FF | 5바이트 칸 기록을 푼다: {Y, X, 타일맵 주소(워드), 그림 칸 번호}. |
| `z_stage_map_make_cursor_block` | 2:8410 | 커서로 쓸 16x16 단색 사각형을 VRAM 페이지 1의 (C0h, B0h)에 만든다. |
| `z_load_stage_map_tiles` | 2:8449 | 스테이지 지도 화면용 타일을 올린다. 호출: state15_key_F5 단계 0(화면을 여는 때). |
| `z_map_screen_save_window` | 2:8451 | 지도 창이 덮을 화면 부분을 VRAM 페이지 1의 (0, 30h)에 보관하고 스크롤 정지 비트를 켠다. |
| `z_map_screen_restore_window` | 2:8469 | 보관해 둔 화면 부분을 되돌리고 g_scroll_freeze_req의 bit1을 끈다. |
| `z_stage_map_init_cursor` | 2:8481 | 이동권이 있으면 커서를 현재 스테이지에 놓고 그린다. 호출: state15_key_F5 단계 1. |
| `z_stage_map_move_cursor` | 2:8490 | 좌우 입력으로 커서를 옮긴다. 1~6을 돌아가며, 옮겨졌으면 효과음 2를 낸다. |
| `z_stage_map_wrap_stage_number` | 2:84C7 | 스테이지 번호를 1~6으로 돌려 맞춘다. |
| `z_stage_map_toggle_cursor` | 2:84D5 | 스테이지 A의 칸에 커서 사각형을 XOR로 겹친다. 두 번 부르면 원래 그림으로 돌아온다. |
| `z_state14_key_F4` | 2:84FA | 게임 상태 14(F4 지역 지도)의 처리. B = 하위 상태, djnz로 나눈다. |
| `z_state15_key_F5` | 2:8555 | 게임 상태 15(F5 스테이지 지도)의 처리. B = 하위 상태, djnz로 나눈다. |
| `z_player_set_restart_after_death` | 2:882C | 사망 뒤 재시작할 위치를 정한다. 뱅크 6의 암호 만들기에서도 부른다. |
| `z_mod_192` | 2:8884 | 스크롤 위치를 0~191로 맞춘다. 지도 한 바퀴 = 48블록 x 4행 = 192행. |
| `z_equip_reset_on_continue` | 2:8EB4 | 컨티뉴할 때 장비를 정리한다. 장비 보존 횟수(아이템 09h)가 있으면 1회 쓰고 전부 지킨다. |
| `z_rnd` (x) | 2:987F | 의사 난수를 만든다. 출력: A = g_rnd_value(이전 값 XOR 카운터가 가리키는 주소의 바이트). 파괴: F, HL |

## screens/06_ending.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_ending_update` | 6:AD00 | 엔딩의 한 틱을 처리한다. 프레임 카운터를 올리고 g_ending_step에 맞는 단계로 간다. |
| `z_ending_hidden_message` (x) | 6:AE34 | HOME 키가 눌렸으면 글 자리를 지우고 숨은 메시지를 한 번만 보인다. |
| `z_ending_transition_with_flag_cd83` (x) | 6:AF3C | 목표 팔레트로 밝아지는 페이드를 진행한다. 아래 ending_transition으로 이어진다. |
| `z_ending_transition` (x) | 6:AF41 | 엔딩의 팔레트 페이드를 한 틱 진행한다. 끝날 때까지 매 틱 부른다. |
| `z_ending_clear_type31_33_sprite_base` | 6:AF96 | 엔딩 객체 타입 31h~33h의 스프라이트 패턴 시작 번호를 0으로 한다. 파괴: AF, B, HL. |
| `z_ending_clear_map_ring` (x) | 6:AFA6 | 배경 링 버퍼 400h바이트(32x32타일)를 0으로 채운다. |
| `z_ending_put_tile_strip_32x3` | 6:AFAF | 비행 장면의 띠 그림 32열 x 3행을 링 버퍼에 놓는다. |
| `z_copy_tile_rect_to_ring` (x) | 0:51C2 | 타일 번호 사각형을 배경 지도 링 버퍼(g_map_ring)에 복사한다. 화면에는 그리지 않는다. |
| `z_ending_put_tile_block_16x14` (x) | 6:AFBA | 둘째 장면의 그림 16열 x 14행을 링 버퍼에 놓는다. |
| `z_script_timer_step_next_entry` | 6:AFC6 | 대본 타이머를 1 줄이고, 0이 되면 표에서 다음 항목을 읽는다. |
| `z_ending_copy_32x32_block_to_screen` | 6:AFF6 | 페이지 1의 (E0h, 90h)에 있는 32x32픽셀 글자 「完」을 화면 (70h, 90h)에 복사한다. |
| `z_ending_scroll_by_object_speed` | 6:B004 | 비행 장면의 배경을 g_ending_obj1의 속도만큼 아래로 내린다. 32픽셀을 움직이면 멈춘다. |
| `z_ending_fade_out_color12` (x) | 6:B02D | 글자 색(팔레트 12)을 2틱마다 한 단계 어둡게 한다. |
| `z_palette_color_step_darker` (x) | 6:B040 | 팔레트 색 하나를 빨강·파랑·초록 모두 1씩 어둡게 하고 VDP에 쓴다. 0에서 멈춘다. |
| `z_ending_fade_in_color12` (x) | 6:B05E | 글자 색(팔레트 12)을 2틱마다 한 단계 밝게 한다. 상한은 빨강·파랑·초록 모두 7. |
| `z_palette_color_step_brighter` (x) | 6:B077 | 팔레트 색 하나를 1씩 밝게 하고 VDP에 쓴다. |
| `z_ending_spawn_hero` | 6:B0F8 | 비행 장면의 주인공(객체 A 타입 31h)을 만든다. 배열을 지운 직후라 항상 0번 칸이다. |
| `z_ending_spawn_stars` | 6:B100 | 비행 장면의 별(객체 A 타입 32h) 8개를 표의 자리에 만든다. 파괴: AF, BC, DE, HL, IX. |
| `z_sub24_c_de_minus_shadow` | 6:B165 | 24비트 뺄셈: C:DE = C:DE - C':DE'. 파괴: AF, HL. 보조 레지스터는 그대로다. |
| `z_scale_de_by_7_8_per_object_slot` | 6:B199 | DE에서 1/8을 빼는 일을 n번 한다. n = 객체 칸 번호로 정한 0~3. |
| `z_ending_init_objects` | 6:B1CE | 비행 장면의 타이머, 작업 영역, 객체를 준비한다. 호출: ending_st1_init_flight_objects. |
| `z_ending_set_obj_field0c_first` | 6:B1F1 | 주인공 쪽 작업 영역의 y 가속도(+0Ch 워드)를 0010h로 정한다. |
| `z_ending_set_obj_field0c_second` | 6:B1F6 | 배경 쪽 작업 영역의 y 가속도를 정한다. 값이 위와 같아 두 진입점의 동작은 똑같다. |
| `z_ending_flight_update` | 6:B201 | 비행 장면의 한 틱: 두 작업 영역을 움직이고, 배경을 스크롤하고, 대본을 진행한다. |
| `z_ending_move_two_objects` | 6:B21E | 두 작업 영역을 차례로 움직인다. 둘째는 아래 루틴으로 이어져 처리한다. |
| `z_ending_obj_move_capped_accel` | 6:B229 | 작업 영역 하나의 속도를 거리에 더한다. 가속 중이면 먼저 속도를 올린다. |
| `z_objB09_erase_all` | 6:B2E2 | 부품 2(64x64 채우기)의 bit7을 켜서 불사조 자리를 지우게 한다. |
| `z_objB09_animate_4frames` | 6:B2EC | 불사조의 날개 그림을 8틱마다 바꾼다. 표를 3, 2, 1, 0 순서로 돈다. |
| `z_ending_spawn_sparkles` (x) | 6:B35B | 둘째 장면의 반짝이는 별(객체 A 타입 33h) 10개를 만든다. 먼저 이전 장면의 객체를 모두 지운다. |
| `z_password_screen` | 6:B3A8 | 암호 화면의 한 틱. g_password_step에 맞는 처리로 간다. |

## screens/07_password.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_password_check` | 6:B7FA | 암호 화면 단계 3: 입력을 판정해 CORRECT나 WRONG을 표시하고 다음 단계로 간다. |
| `z_password_show_current_code` | 6:B43E | 현재 진행 상황을 암호 21글자로 만들어 표시하고 입력 버퍼를 준비한다. |
| `z_password_init_input_buffer` | 6:B457 | 암호 입력 버퍼 80h바이트를 FFh로 채우고, 표시 좌표와 커서를 처음으로 돌린다. |
| `z_password_xor` | 6:B46E | 값 배열을 ROM 바이트로 XOR한다. 첫 값(소금값)이 열쇠의 시작 위치를 정하고 자신은 바뀌지 않는다. |
| `z_password_put_value_and_xor` | 6:B480 | 암호 값 하나를 기록하고 검사용 XOR에 더한다. |
| `z_password_encode` | 6:B48B | 현재 진행 상황을 5비트 값 21개로 만들어 g_password_out에 쓴다. 끝은 FFh. |
| `z_password_char_swap_dec` | 6:B593 | 입력한 암호 글자를 값으로 바꾸기 전에 바꿔 읽는다: 'Z' → '0', 'Y' → 'O'. |
| `z_password_char_swap_enc` | 6:B59F | 표시할 암호 글자에서 헷갈리는 두 글자를 바꾼다: '0' → 'Z', 'O' → 'Y'. |
| `z_password_pack5` | 6:B5B4 | 4바이트 간격으로 놓인 아이템 칸 5개의 bit0을 모아 5비트 값으로 만든다. 첫 칸이 bit4가 된다. |
| `z_password_unpack5` | 6:B5D9 | password_pack5의 반대. 5비트 값을 4바이트 간격의 칸 5개에 한 비트씩 나눠 넣는다. bit4가 첫 칸. |
| `z_password_decode_fields` | 6:B5FE | 해독된 암호 값(E982h부터, 한 글자에 5비트)을 풀어 게임 상태에 넣는다. |
| `z_count_set_bits_a` | 6:B74D | A에서 1인 비트의 수를 센다. |
| `z_password_values_to_chars` | 6:B758 | 값 문자열을 화면에 보일 암호 글자로 그 자리에서 바꾼다. |
| `z_password_value_to_char` | 6:B766 | 값을 글자로 바꾼다: 0~9는 '0'~'9', 10 이상은 'A'부터. |
| `z_password_chars_to_values` | 6:B770 | 입력한 암호 글자들을 값으로 그 자리에서 바꾼다. FFh에서 멈춘다. |
| `z_password_char_to_value` | 6:B77E | 글자를 값으로 바꾼다: '0'~'9' → 0~9, 'A'부터 → 10 이상. |
| `z_password_xor_check` | 6:B7EE | 입력한 암호 값 전체의 XOR을 구한다. 올바른 암호면 0이다(마지막 값이 앞 값들의 XOR이므로). |
| `z_password_show_correct` | 6:B852 | 제목 PASSWORD를 지우고 같은 자리에 CORRECT를 쓴다. |
| `z_password_match_keywords` | 6:B85E | 입력을 키워드 17개와 차례로 비교하고, 맞으면 그 효과를 실행한다. |
| `z_password_try_keyword` | 6:B876 | 키워드 하나를 입력과 비교하고, 맞으면 문자열 바로 뒤의 효과 코드로 뛴다. |

## screens/08_item_info_message.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_item_info_screen_update` | 6:BA4B | 상태 17: F3 아이템 정보 화면. 단계 0 창 열기 → 1 보유 아이템 그리기 → 2 키 대기 → 3 닫고 플레이로. |
| `z_item_info_draw_owned_items` | 6:BAC2 | 아이템 칸 41개를 훑어 0이 아닌 것만 그린다. |
| `z_item_info_draw_one_item` | 6:BAD9 | 아이템 하나의 그림을 정해진 자리에 그리고, 필요하면 개수도 쓴다. |
| `z_item_state2_show_icon` | 1:7B5E | 상태 2: 아이템 그림을 그리고 상태 3(대기)으로 넘긴다. 입력: HL = 아이템 칸(+0). |
| `z_message_screen_update` | 6:BB69 | 상태 18: 조각상의 메시지 창. 단계 0 창 열기 → 1 한 틱에 한 글자씩 표시 → 2 이상 키를 기다려 닫기. |
| `z_text_expand_to_e800` | 6:BBD2 | 메시지 원문을 펼쳐 g_scratch(E800h)에 넣고 끝에 FFh를 붙인다. |
| `z_text_expand_tokens` | 6:BBDC | FFh가 나올 때까지 복사하면서 C0h 이상의 바이트는 사전의 낱말로 펼친다. |
| `z_text_expand_dictionary_word` | 6:BBEC | 낱말 코드(C0h~D2h) 하나를 사전에서 찾아 펼친다. |
| `z_message_box_init` | 6:BBFD | 메시지 창의 표시 글자 수를 1로 하고, 아래로 이어져 글 영역을 정한다. |
| `z_message_box_set_window` | 6:BC04 | 메시지의 글 영역을 정한다: 왼쪽 05h열, 폭 16h칸, 위 0Bh행, 높이 4줄. |
| `z_message_next_char` | 6:BCA7 | 펼친 글에서 글자 하나를 읽고 그 글자 자리로 커서를 옮긴다. |
| `z_message_advance_cursor_check_full` | 6:BCC8 | 커서를 한 칸 옮긴다. 영역이 가득 찼으면 A = 1, carry = 1로 돌아간다. |
| `z_message_cursor_advance` | 6:BCEF | 커서를 오른쪽으로 한 칸 옮기고, 폭을 넘으면 다음 줄 첫 열로 보낸다. |

## screens/09_powerup_menu.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `z_powerup_menu_update` | 9:BD38 | 무기 구입 창(F2)의 매 틱 처리. 뱅크 0 state13_key_F2가 뱅크 9를 A000h 창에 놓고 부른다. |
| `z_powerup_fill_cursor_source_rect` | 9:BDAA | 커서로 쓸 20x20 사각형을 VRAM 페이지 1의 (E0h,00h)에 색 77h로 그린다. 파괴: A, BC, DE, HL |
| `z_powerup_print_currency` | 9:BDB8 | 가진 깃털 수(g_powerup_currency)를 화면 (B8h,2Ch)에 4자리로 쓴다. 파괴: AF, BC, DE, HL |
| `z_powerup_draw_menu` | 9:BDFD | 구입 창의 내용을 그린다. 커서는 지금 가진 무기에서 시작한다. |
| `z_powerup_toggle_cursor` | 9:BE0F | 커서 사각형을 XOR로 겹친다. 같은 자리에 두 번 부르면 지워진다. 파괴: AF, BC, DE, HL |
| `z_powerup_draw_item_list` | 9:BE2D | 무기 그림 B개와 값을 가로로 그리고, 끝 칸에 "1UP"과 값 36을 쓴다. |
| `z_powerup_draw_icon_and_price` | 9:BE6F | 무기 그림 16x16 하나와 그 아래에 두 자리 값을 그린다. |

## screens/10_tables.s

| 이름 | 원본 | 하는 일 |
|---|---|---|
| `d_tilemap_ending_phoenix` | 6:A7CB | 엔딩 비행 장면의 불사조 그림. 타일 번호 24열 x 8행이며, 64x64 그림 3장이 가로로 붙어 있다. |
| `d_tilemap_ending_A88B` | 6:A88B | 둘째 엔딩 장면의 그림. 타일 번호 16열 x 14행. 타일은 load_ending_tiles_picture2가 올린다. |
| `d_tilemap_ending_A96B` | 6:A96B | 비행 장면 아래쪽에 깔리는 띠 그림. 타일 번호 32열 x 3행(화면 전체 폭). |
| `d_tbl_text_ptr_b06_A9CB` | 6:A9CB | 엔딩 글 3쪽의 주소 표. 색인은 g_ending_page(0~2). |
| `d_text_b06_A9D1` | 6:A9D1 | 엔딩 글 1쪽. 형식: x, y, 글자들. FEh x y = 새 위치, FDh dx dy = 상대 이동, FFh = 끝. |
| `d_text_b06_AA26` | 6:AA26 | 엔딩 글 2쪽. 형식은 1쪽과 같다. |
| `d_text_b06_AA7A` | 6:AA7A | 엔딩 글 3쪽(마지막). 형식은 1쪽과 같다. |
| `d_text_b06_AAB1` | 6:AAB1 | 숨은 메시지. 엔딩 단계 8에서 HOME 키를 누르면 나온다(ending_hidden_message). 형식은 엔딩 글과 같다. |
| `d_tbl_credit_list1_base` | 6:AAEF | d_tbl_credit_list1_base = 원본 6:AAEF |
| `d_tbl_credit_line_ptr` | 6:AAF1 | 제작진 자막의 줄 순서표. 워드 32개이며 두 묶음으로 나뉜다. 읽는 루틴: ending_print_next_credit_line. |
| `d_tbl_credit_list2_ptr` | 6:AB23 | d_tbl_credit_list2_ptr = 원본 6:AB23 |
| `d_text_b06_AB31` | 6:AB31 | 제작진 자막의 빈 줄. 글자 없이 바로 끝난다. |
| `d_text_b06_AB33` | 6:AB33 | 제작진 자막 「STAFF」. 형식: x, 글자들, FFh. |
| `d_text_b06_AB3A` | 6:AB3A | 제작진 자막 「PROGRAMMER  ULTRAMAN ADACHI」. 형식: x, 글자들, FFh. |
| `d_text_b06_AB57` | 6:AB57 | 제작진 자막 「ADDE EDA」. 형식: x, 글자들, FFh. |
| `d_text_b06_AB61` | 6:AB61 | 제작진 자막 「YOSHIMOTO OHTA」. 형식: x, 글자들, FFh. |
| `d_text_b06_AB71` | 6:AB71 | 제작진 자막 「DARENANDA SUZUKI」. 형식: x, 글자들, FFh. |
| `d_text_b06_AB83` | 6:AB83 | 제작진 자막 「27INCH NAGAE」. 형식: x, 글자들, FFh. |
| `d_text_b06_AB91` | 6:AB91 | 제작진 자막 「DESIGNER    SHU IWAMOTO」. 형식: x, 글자들, FFh. |
| `d_text_b06_ABAA` | 6:ABAA | 제작진 자막 「KI MIZUTANI」. 형식: x, 글자들, FFh. |
| `d_text_b06_ABB7` | 6:ABB7 | 제작진 자막 「HAAAA MAKITANI」. 형식: x, 글자들, FFh. |
| `d_text_b06_ABC7` | 6:ABC7 | 제작진 자막 「METALSLAVE NAOKI」. 형식: x, 글자들, FFh. |
| `d_text_b06_ABD9` | 6:ABD9 | 제작진 자막 「SOUND       MOAI SASAKI」. 형식: x, 글자들, FFh. |
| `d_text_b06_ABF2` | 6:ABF2 | 제작진 자막 「SG FURUKAWA」. 형식: x, 글자들, FFh. |
| `d_text_b06_ABFF` | 6:ABFF | 제작진 자막 「SPECIAL THANKS TO」. 형식: x, 글자들, FFh. |
| `d_text_b06_AC12` | 6:AC12 | 제작진 자막 「AKEMI KAMIO」. 형식: x, 글자들, FFh. |
| `d_text_b06_AC1F` | 6:AC1F | 제작진 자막 「ROOM 1013」. 형식: x, 글자들, FFh. |
| `d_text_b06_AC2A` | 6:AC2A | 제작진 자막 「AND YOU」. 형식: x, 글자들, FFh. |
| `d_text_b06_AC33` | 6:AC33 | 제작진 자막 「PRESENTED」. 형식: x, 글자들, FFh. |
| `d_text_b06_AC3E` | 6:AC3E | 제작진 자막 「BY」. 형식: x, 글자들, FFh. |
| `d_text_b06_AC42` | 6:AC42 | 제작진 자막 「KONAMI」. 형식: x, 글자들, FFh. |
| `d_text_b06_AC4A` | 6:AC4A | 제작진 자막 「©KONAMI 1987」. 형식: x, 글자들, FFh. |
| `d_palette_ending_B0A0` | 6:B0A0 | 비행 장면의 목표 팔레트. 16색 x 2바이트 = {빨강 x 16 + 파랑, 초록}, 각 0~7. |
| `d_palette_ending_B0C0` | 6:B0C0 | 글 장면과 마지막 로고 장면의 목표 팔레트. 형식은 위와 같다. |
| `d_tbl_ending_flight_script` | 6:B0E0 | 비행 장면의 대본. 4바이트 항목 6개 = {명령, 인자(쓰지 않음), 다음 항목까지의 틱(워드)}. |
| `d_tbl_objA32_colors` | 6:B197 | 별의 점멸 색 2바이트(스프라이트 2장). anim_colors가 읽는다. |
| `d_objB09_part_rec_0` | 6:B33F | 불사조 부품 0: 그림의 위 절반. {종류, dy, dx, 높이, 폭, 원본 y, 원본 x}. |
| `d_objB09_part_rec_1` | 6:B346 | 불사조 부품 1: 그림의 아래 절반. 형식은 부품 0과 같다. |
| `d_objB09_part_rec_2` | 6:B34D | 불사조 부품 2: 그림 자리 전체를 색 FFh로 채워 지운다. {0Bh, dy, dx, 높이, 폭, 미사용, 색}. |
| `d_objB09_part_rec_3` | 6:B354 | 불사조 부품 3: 그림의 아래 절반을 색 FFh로 채워 지운다. 형식은 부품 2와 같다. |
| `d_tbl_objA33_colors` | 6:B3A7 | 둘째 장면 별의 점멸 색(스프라이트 1장). |
| `d_tbl_object_a_sprite_count` |  | 객체 A의 타입별 스프라이트 수. 색인 = 타입 번호(0번 항목은 쓰이지 않는다) |
| `d_tbl_obj_a_health_base` | 1:6F58 | d_tbl_obj_a_health_base = 원본 1:6F58 |
| `d_tbl_obj_a_f16_base` | 1:6F91 | d_tbl_obj_a_f16_base = 원본 1:6F91 |
| `d_tbl_obj_a_colors` | 1:6FAA | d_tbl_obj_a_colors = 원본 1:6FAA |
| `d_obj_colors_701E` | 1:701E | 객체 A의 색 목록들. 스프라이트마다 한 바이트이고 tbl_obj_a_colors가 가리킨다. |
| `d_obj_colors_7022` | 1:7022 | d_obj_colors_7022 = 원본 1:7022 |
| `d_obj_colors_7024` | 1:7024 | d_obj_colors_7024 = 원본 1:7024 |
| `d_obj_colors_7026` | 1:7026 | d_obj_colors_7026 = 원본 1:7026 |
| `d_obj_colors_7028` | 1:7028 | d_obj_colors_7028 = 원본 1:7028 |
| `d_obj_colors_7034` | 1:7034 | d_obj_colors_7034 = 원본 1:7034 |
| `d_obj_colors_703D` | 1:703D | d_obj_colors_703D = 원본 1:703D |
| `d_obj_colors_703F` | 1:703F | d_obj_colors_703F = 원본 1:703F |
| `d_obj_colors_7043` | 1:7043 | d_obj_colors_7043 = 원본 1:7043 |
| `d_obj_colors_7044` | 1:7044 | d_obj_colors_7044 = 원본 1:7044 |
| `d_obj_colors_7046` | 1:7046 | d_obj_colors_7046 = 원본 1:7046 |
| `d_tbl_shot_power` | 1:7FBB | 사격 단계별 {동시 발사 수 g_shot_max, 탄 수명 g_shot_lifetime}. 단계 0~2의 세 항목뿐이다. |
| `d_txt_unref_5382` | 0:5382 | 텍스트 목록: 화면 위쪽의 "HI-", "SCORE-", "P-", "STAGE-" 표시 (문자 @ = 40h는 긴 가로줄 글자). |
| `d_txt_unref_539F` | 0:539F | 텍스트 목록: "STAGE"와 빈칸 3개. 형식은 위와 같다(추정). 읽는 코드를 찾지 못함. |
| `d_txt_title_konami` | 0:53AA | 타이틀의 저작권 줄과 "PUSH SPACE KEY". title_screen_build가 draw_text_list로 그린다. |
| `d_txt_play_start` | 0:53CB | 시작할 때 깜박이는 "PLAY START". state03_play_start가 번갈아 그리고 지운다. |
| `d_txt_game_over` | 0:53DC | 게임 오버 화면의 "GAME  OVER". 상태 7의 L_448C가 draw_text_list_scrolled로 그린다. |
| `d_txt_pause_screen` | 0:4525 | 일시정지 창의 글자. draw_text_list_scrolled가 읽는다. |
| `d_tbl_pause_icon_by_stage` | 0:4549 | 일시정지 창에 그릴 스테이지 이름 그림 번호. 색인 = g_stage-1, state10_pause가 읽어 뱅크 2 818Fh에 넘긴다. |
| `d_txt_continue_prompt` | 0:4721 | 컨티뉴 안내 글자. draw_text_list_scrolled가 읽는다. |
| `d_tbl_new_game_rest` | 0:4812 | 새 게임의 첫 값. init_new_game_vars가 C160h~C162h로 복사한다. |
| `d_palette_default_list` | 0:4D32 | 기본 팔레트 목록. 항목: {색 번호, 0RRR0BBB, 00000GGG}, FFh = 끝. palette_load_default_list가 쓴다. |
| `d_palette_base` | 5:9D58 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_tbl_palette_group_ptr` | 5:9D77 | 지역 묶음(g_area_group)별 팔레트 목록 주소. 읽는 곳: load_area_palettes. |
| `d_palette_b05_9D87` | 5:9D87 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9D97` | 5:9D97 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9DAD` | 5:9DAD | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9DBD` | 5:9DBD | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9DCD` | 5:9DCD | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9DEF` | 5:9DEF | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E05` | 5:9E05 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E18` | 5:9E18 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_stage_map` | 5:9E22 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_tbl_palette_area_ptr` | 5:9E2C | 구역(g_area)별 팔레트 목록 주소. 공통, 지역 묶음 팔레트 뒤에 덧씌운다. 읽는 곳: load_area_palettes. |
| `d_palette_b05_9E5C` | 5:9E5C | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E5D` | 5:9E5D | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E5E` | 5:9E5E | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E5F` | 5:9E5F | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E60` | 5:9E60 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E61` | 5:9E61 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E62` | 5:9E62 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E63` | 5:9E63 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E64` | 5:9E64 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E65` | 5:9E65 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E66` | 5:9E66 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E67` | 5:9E67 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E68` | 5:9E68 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E69` | 5:9E69 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E6A` | 5:9E6A | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E6B` | 5:9E6B | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E6C` | 5:9E6C | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E6D` | 5:9E6D | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E6E` | 5:9E6E | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E75` | 5:9E75 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E7C` | 5:9E7C | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E83` | 5:9E83 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E8D` | 5:9E8D | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_b05_9E94` | 5:9E94 | 팔레트 목록. 레코드 {색 번호, 0RRR0BBB, 00000GGG}, FFh 끝. 읽는 곳: palette_load_list. |
| `d_palette_title_target` | 0:5BE9 | 타이틀 화면 팔레트 16색. 색마다 {0RRR0BBB, 00000GGG}. |
| `d_data_unknown_5C09` | 0:5C09 | 용도 미확인 4바이트. 참조하는 코드를 찾지 못함. |
| `d_palette_list_unref_5C0D` | 0:5C0D | 참조를 찾지 못한 팔레트 목록. {색 번호, 0RRR0BBB, 00000GGG}가 이어지고 FFh로 끝난다. |
| `d_tilemap_title_a` | 13:7640 | 타이틀 그림 A의 타일맵, 32x18. |
| `d_tilemap_title_b` | 13:79A0 | 타이틀 그림 B의 타일맵, 32x18. |
| `d_tilemap_logo_hinotori` | 13:7D00 | 타이틀 로고 「火の鳥」의 타일맵, 12x4. |
| `d_tilemap_logo_houou_hen` | 13:7D30 | 타이틀 로고 「鳳凰編」의 타일맵, 9x3. |
| `d_txt_title_credits` | 0:5ADD | 타이틀 화면의 저작권 글자. title_screen_build가 draw_text_list로 그린다. |
| `d_tbl_demo_start_records` | 1:63AE | 데모 시작 기록 3개, 5바이트 간격. demo_start가 올리기 전의 데모 번호로 읽는다. |
| `d_tbl_demo_caption_ptr` | 14:8D4B | 데모 자막 문자열의 주소 표. 색인 = 자막 번호(0-4), 한 항목 2바이트. |
| `d_demo_caption_text_0` | 14:8D55 | 데모 자막 0 "JUMP >SHOT2 KEY". 문자 코드는 ASCII 배치와 같다. 자막 다섯 개의 형식이 모두 같다. |
| `d_demo_caption_text_1` | 14:8D69 | 데모 자막 1 "F2 >SHOT CHANGE". 무기를 바꾸는 키 설명. |
| `d_demo_caption_text_2` | 14:8D7D | 데모 자막 2 "F3 >ITEM DISP". 아이템 표시 키 설명. |
| `d_demo_caption_text_3` | 14:8D8F | 데모 자막 3 "F4 >AREA MAP". 지역 지도 키 설명. |
| `d_demo_caption_text_4` | 14:8DA0 | 데모 자막 4 "F5 >STAGE MAP". 스테이지 지도 키 설명. |
| `d_tbl_demo_caption_pos_ptr` | 14:8DB2 | 데모마다 어떤 자막을 어디에 띄울지 적은 목록의 주소 표. 색인 = g_demo_index, 한 항목 2바이트. |
| `d_demo_caption_pos_1` | 14:8DB8 | 데모 자막 목록. 한 항목 3바이트 {자막 번호, X, Y}. X, Y는 글자를 쓰기 시작할 화면 좌표다. |
| `d_demo_caption_pos_2` | 14:8DBB | d_demo_caption_pos_2 = 원본 14:8DBB |
| `d_demo_caption_pos_0` | 14:8DC4 | d_demo_caption_pos_0 = 원본 14:8DC4 |
| `d_demo_input_stream_1` | 14:8DCD | g_demo_index = 1일 때의 데모 입력 기록. 가장 먼저 재생된다. 한 항목 2바이트 {입력, 프레임 수}. |
| `d_demo_input_stream_2` | 14:8F1A | g_demo_index = 2일 때의 데모 입력 기록. 두 번째로 재생된다. 형식은 demo_input_stream_1과 같다. |
| `d_demo_input_stream_0` | 14:90E7 | g_demo_index = 0일 때의 데모 입력 기록. 세 번째로 재생된다. 형식은 demo_input_stream_1과 같다. |
| `d_demo_data_ptrs_bank14` | 1:642C | 데모 입력 자료의 주소 3개(뱅크 14). 색인 = g_demo_index(올린 뒤의 값). demo_stream_get_record가 읽는다. |
| `d_demo_ptrs` | 1:642C | 데모 입력 자료의 주소 3개(뱅크 14). 색인 = g_demo_index(올린 뒤의 값). demo_stream_get_record가 읽는다. |
| `d_tbl_area_info` | 1:6609 | 지역 25개의 정보. 항목 3바이트: 스테이지, 그룹, 열. 색인 = 지역 번호. area_info_lookup이 읽는다. |
| `d_palette_boot_logo` | 1:66DE | 부팅 로고의 팔레트. palette_load_list 형식: {색 번호, 0RRR0BBB, 00000GGG}, FFh = 끝 |
| `d_tbl_score_by_type` | 1:6A18 | 격파 점수표. 워드 27개, 색인 = 타입(00h~1Ah). enemyA_on_hit가 읽어 add_score에 넘긴다. |
| `d_tbl_colors_blink` | 1:6AB5 | 숨길 때 쓰는 색 목록. 0이 12개로 스프라이트 최대 수(12장)와 같다. obj_update_colors가 읽는다. |
| `d_tbl_sprite_shape_1` | 2:9409 | 객체 A와 적 탄의 모양 데이터 포인터 표. 91항목이고 색인은 모양 번호 1~91이다. |
| `d_shape_94BF` | 2:94BF | 모양 데이터. 첫 바이트가 형식이고 뒤에 스프라이트마다의 내용이 온다. 읽는 루틴: sprite_shape_apply. |
| `d_shape_94C1` | 2:94C1 | d_shape_94C1 = 원본 2:94C1 |
| `d_shape_94C3` | 2:94C3 | d_shape_94C3 = 원본 2:94C3 |
| `d_shape_94C6` | 2:94C6 | d_shape_94C6 = 원본 2:94C6 |
| `d_shape_94C9` | 2:94C9 | d_shape_94C9 = 원본 2:94C9 |
| `d_shape_94CC` | 2:94CC | d_shape_94CC = 원본 2:94CC |
| `d_shape_94CF` | 2:94CF | d_shape_94CF = 원본 2:94CF |
| `d_shape_94D4` | 2:94D4 | d_shape_94D4 = 원본 2:94D4 |
| `d_shape_94D9` | 2:94D9 | d_shape_94D9 = 원본 2:94D9 |
| `d_shape_94E2` | 2:94E2 | d_shape_94E2 = 원본 2:94E2 |
| `d_shape_94EB` | 2:94EB | d_shape_94EB = 원본 2:94EB |
| `d_shape_94F4` | 2:94F4 | d_shape_94F4 = 원본 2:94F4 |
| `d_shape_94FD` | 2:94FD | d_shape_94FD = 원본 2:94FD |
| `d_shape_950A` | 2:950A | d_shape_950A = 원본 2:950A |
| `d_shape_9517` | 2:9517 | d_shape_9517 = 원본 2:9517 |
| `d_shape_9533` | 2:9533 | d_shape_9533 = 원본 2:9533 |
| `d_shape_954F` | 2:954F | d_shape_954F = 원본 2:954F |
| `d_shape_9553` | 2:9553 | d_shape_9553 = 원본 2:9553 |
| `d_shape_9555` | 2:9555 | d_shape_9555 = 원본 2:9555 |
| `d_shape_9558` | 2:9558 | d_shape_9558 = 원본 2:9558 |
| `d_shape_955B` | 2:955B | d_shape_955B = 원본 2:955B |
| `d_shape_955E` | 2:955E | d_shape_955E = 원본 2:955E |
| `d_shape_9561` | 2:9561 | d_shape_9561 = 원본 2:9561 |
| `d_shape_9564` | 2:9564 | d_shape_9564 = 원본 2:9564 |
| `d_shape_9567` | 2:9567 | d_shape_9567 = 원본 2:9567 |
| `d_shape_9569` | 2:9569 | d_shape_9569 = 원본 2:9569 |
| `d_shape_956E` | 2:956E | d_shape_956E = 원본 2:956E |
| `d_shape_9575` | 2:9575 | d_shape_9575 = 원본 2:9575 |
| `d_spr_preset_80_16x32` | 1:6B9D | 정해진 배치 네 가지의 {dy, dx} 표. sprite_shape_apply가 형식 80h~83h에서 읽는다. |
| `d_spr_preset_81_16x16` | 1:6BA5 | d_spr_preset_81_16x16 = 원본 1:6BA5 |
| `d_spr_preset_82_32x32` | 1:6BA9 | d_spr_preset_82_32x32 = 원본 1:6BA9 |
| `d_spr_preset_83_32x48` | 1:6BB9 | d_spr_preset_83_32x48 = 원본 1:6BB9 |
| `d_tbl_atan` | 1:7A0F | 각도 표와 사인 표. |
| `d_tbl_sine` | 1:7A4F | d_tbl_sine = 원본 1:7A4F |
| `d_tbl_item_limit` | 1:7F79 | 아이템 번호별 보유 한도 40바이트. 색인 = 번호(0번은 안 씀). item_check_limit이 읽는다. |
| `d_tbl_area_map_layout_ptr` | 2:8312 | 지역 지도의 타일맵 주소 표 (워드 6개, 색인 = 스테이지-1). 뱅크 9의 7x12타일 자료를 가리킨다. |
| `d_tbl_stage_map_node_ptr` | 2:841E | 스테이지 지도의 칸 기록 주소 표 (워드 6개, 색인 = 스테이지-1). |
| `d_stage_map_node_1` | 2:842A | 칸 1의 기록: {Y, X, 타일맵 주소(뱅크 9), 그림 칸 번호}. 읽는 루틴: stage_map_read_node_record. |
| `d_stage_map_node_2` | 2:842F | 칸 2의 기록. 형식은 칸 1과 같다. |
| `d_stage_map_node_3` | 2:8434 | 칸 3의 기록. 형식은 칸 1과 같다. |
| `d_stage_map_node_4` | 2:8439 | 칸 4의 기록. 형식은 칸 1과 같다. |
| `d_stage_map_node_5` | 2:843E | 칸 5의 기록. 형식은 칸 1과 같다. |
| `d_stage_map_node_6` | 2:8443 | 칸 6의 기록. 형식은 칸 1과 같다. |
| `d_tbl_ending_star_init` | 6:B115 | 비행 장면의 별 8개의 처음 위치. {y, x} 2바이트씩. |
| `d_tbl_objB09_pattern` | 6:B30D | 불사조 그림의 원본 x 표. 워드의 두 바이트가 위·아래 절반의 x이며 값이 같다. |
| `d_tbl_ending_twinkle_init` | 6:B376 | 둘째 장면의 별 10개의 위치. {y, x} 2바이트씩. |
| `d_text_b06_B3EC` | 6:B3EC | 암호 창의 제목 「PASSWORD」. 형식: x, y, 글자들, FFh. |
| `d_text_b06_B3F7` | 6:B3F7 | 암호 창의 안내 「ENTRY>PUSH HOME KEY」(HOME 키를 누르면 입력). 0은 8x8을 색 FFh로 채우는 빈칸. |
| `d_text_b06_B3F9` | 6:B3F9 | d_text_b06_B3F9 = 원본 6:B3F9 |
| `d_text_b06_B840` | 6:B840 | 글: CORRECT. 앞 2바이트는 화면 좌표(x, y), 그 뒤는 문자 코드, FFh 끝. |
| `d_text_b06_B84A` | 6:B84A | 글: WRONG. 형식은 위와 같다(x, y, 문자 코드, FFh 끝). 읽는 곳: password_check(B82Dh). |
| `d_pw_key` |  | 암호의 글자를 섞는 표. 원본은 뱅크 0의 코드 5000h~5033h를 그대로 표로 읽으므로 그 52바이트를 떼어 두었다 |
| `d_KRW0` |  | 한글판 낱말 0 (코드 C0h): "의 영목을 / 손에 넣어야 합니다." |
| `d_KRW1` |  | 한글판 낱말 1 (코드 C1h): "아왕이여," |
| `d_KRW2` |  | 한글판 낱말 2 (코드 C2h): "의 문을 지나려면" |
| `d_KRW3` |  | 한글판 낱말 3 (코드 C3h): "[鬼]를 쓰러뜨리고" |
| `d_KRW4` |  | 한글판 낱말 4 (코드 C4h): "가세요." |
| `d_KRW5` |  | 한글판 낱말 5 (코드 C5h): "의 영목을 가졌다면 / 이" |
| `d_KRW6` |  | 한글판 낱말 6 (코드 C6h): "에서 왼쪽으로 / 돌아 들어가세요." |
| `d_KRW7` |  | 한글판 낱말 7 (코드 C7h): "" |
| `d_KRW8` |  | 한글판 낱말 8 (코드 C8h): "니다. 자," |
| `d_KRW9` |  | 한글판 낱말 9 (코드 C9h): "필요합니다. 자, 가세요." |
| `d_password_keyword_ptrs` | 6:B8A0 | 키워드 문자열의 주소표. 워드 17개, 색인 = 키워드 번호 0~16. 읽는 곳: password_try_keyword. |
| `d_keyword_16` | 6:B8C2 | 키워드 16번 "SUPERBALL"(00h 끝). 뒤의 코드가 효과다. |
| `d_text_b06_BA87` | 6:BA87 | 글: ITEM INFORMATION(낱말 사이는 40h). 앞 2바이트는 화면 좌표(x, y), 그 뒤는 문자 코드, FFh 끝. |
| `d_tbl_item_info_pos` | 6:BB11 | 아이템 정보 화면의 그림 위치. {y, x} 2바이트씩 44개, 색인 = 아이템 번호 - 1. 앞의 41개만 읽는다. |
| `d_tbl_item_icon` | 1:7B97 | 아이템 번호 10h~29h의 한자 그림 번호 26개. 색인 = 번호 - 10h. 위 7B8Eh가 읽는다. |
| `d_tilemap_message_window` | 6:BD3E | 메시지 창 위쪽 그림의 타일 배치. 가로 16칸 x 세로 6칸, 0은 빈칸. |
| `d_tbl_dictionary_ptr` | 6:BD9E | 메시지에 쓰는 낱말의 주소표. 워드 19개, 색인 = 낱말 코드 - C0h. 읽는 곳: text_expand_dictionary_word. |
| `d_dictionary_text_00` | 6:BDC4 | 낱말 C0h: がおうよ、 (아왕이여,) |
| `d_dictionary_text_01` | 6:BDCB | 낱말 C1h: もん (문) |
| `d_dictionary_text_02` | 6:BDCE | 낱말 C2h: れいぼく (영목) |
| `d_dictionary_text_03` | 6:BDD4 | 낱말 C3h: のもんをとおるためには、 (~의 문을 지나려면). 안에 낱말 C1h, CCh를 쓴다. |
| `d_dictionary_text_04` | 6:BDDD | 낱말 C4h: をたおし、 (~을 쓰러뜨리고) |
| `d_dictionary_text_05` | 6:BDE3 | 낱말 C5h: のれいぼくをてに (~의 영목을 손에). 안에 낱말 C2h를 쓴다. |
| `d_dictionary_text_06` | 6:BDE9 | 낱말 C6h: いれなければなりません。 (넣어야 합니다) |
| `d_dictionary_text_07` | 6:BDF7 | 낱말 C7h: さあ、おゆきなさい。 (자, 가거라) |
| `d_dictionary_text_08` | 6:BE02 | 낱말 C8h: にまわりこみなさい。 (~으로 돌아 들어가라) |
| `d_dictionary_text_09` | 6:BE0D | 낱말 C9h: ところで (곳에서). 이 코드를 쓰는 메시지나 낱말은 없다. 메시지 1, 3은 글자를 그대로 적었다. |
| `d_dictionary_text_10` | 6:BE13 | 낱말 CAh: ひだり (왼쪽) |
| `d_dictionary_text_11` | 6:BE18 | 낱말 CBh: ぬま (늪) |
| `d_dictionary_text_12` | 6:BE1B | 낱말 CCh: ためには (~하려면). 낱말 C3h와 CFh 안에서 쓴다. |
| `d_dictionary_text_13` | 6:BE20 | 낱말 CDh: のれいぼくをもつている (~의 영목을 가지고 있다). 안에 낱말 C2h를 쓴다. |
| `d_dictionary_text_14` | 6:BE29 | 낱말 CEh: なら、 (~라면) |
| `d_dictionary_text_15` | 6:BE2D | 낱말 CFh: もんをとおるためには、 (문을 지나려면). 안에 낱말 C1h, CCh를 쓴다. |
| `d_dictionary_text_16` | 6:BE35 | 낱말 D0h: このさき (이 앞) |
| `d_dictionary_text_17` | 6:BE3A | 낱말 D1h: みぎ (오른쪽) |
| `d_dictionary_text_18` | 6:BE3E | 낱말 D2h: ひつよう (필요) |
| `d_tbl_message_ptr` | 6:BE43 | 메시지 원문의 주소표. 워드 48개, 색인 = g_message_no = (스테이지 - 1) * 8 + 조각상 번호. |
| `d_message_text_00` | 6:BEA3 | 메시지 0(스테이지 1): "아왕이여, 天의 문을 지나려면 / 凶鬼를 쓰러뜨리고 天의 영목을 손에 / 넣어야 한다." |
| `d_message_text_08` | 6:BEAF | 메시지 8(스테이지 2): "아왕이여, 空의 문을 지나려면 / 邪鬼를 쓰러뜨리고 空의 영목을 손에 / 넣어야 한다." |
| `d_message_text_16` | 6:BEBB | 메시지 16(스테이지 3): "아왕이여, 水의 문을 지나려면 / 狂鬼를 쓰러뜨리고 水의 영목을 손에 / 넣어야 한다." |
| `d_message_text_24` | 6:BEC7 | 메시지 24(스테이지 4): "아왕이여, 明의 문을 지나려면 / 武鬼를 쓰러뜨리고 明의 영목을 손에 / 넣어야 한다." |
| `d_message_text_32` | 6:BED3 | 메시지 32(스테이지 5): "아왕이여, 充의 문을 지나려면 / 邪鬼를 쓰러뜨리고 充의 영목을 손에 / 넣어야 한다." |
| `d_message_text_40` | 6:BEDF | 메시지 40(스테이지 6): "아왕이여, 怒鬼와 싸우려면 / 마음의 구슬이 다섯 개 필요하다. / 자, 가거라." |
| `d_message_text_01` | 6:BF00 | 메시지 1(스테이지 1): "아왕이여, 斬의 영목을 가지고 있다면 / 이 늪을 넘은 곳에서 왼쪽 / 으로 돌아 들어가라." |
| `d_message_text_02` | 6:BF15 | 메시지 2(스테이지 1): "아왕이여, 문을 지나려면 문의 / 이름과 같은 영목이 필요하다. / 자, 가거라." |
| `d_message_text_03` | 6:BF2F | 메시지 3(스테이지 1): "아왕이여, 斬의 영목을 가지고 있다면 / 이 앞의 늪에서 왼쪽 / 으로 돌아 들어가라." |
| `d_message_text_09` | 6:BF41 | 메시지 9(스테이지 2): "아왕이여, 凶의 영목을 가지고 있다면 / 이 앞에서 오른쪽으로 꺾어라. / 鬼의 문이 있을 것이다." |
| `d_message_text_33` | 6:BF62 | 메시지 33(스테이지 5): "아왕이여, 武의 세계부터는 転 / 과 生을 잘 쓰지 않으면 나아갈 / 수 없다. 자, 가거라." |
| `d_text_b09_BD9D` | 9:BD9D | 창의 제목 "POWER UP". {x 28h, y 28h} 뒤에 글자들, FFh = 끝. 40h는 빈칸 자리의 글자다. |
| `d_text_b09_BDA8` | 9:BDA8 | 깃털 수 앞에 쓰는 글자 하나(3Ch, 모양 미확인)와 끝 표시. draw_text_run_scrolled가 읽는다. |
| `d_tbl_powerup_price` | 9:BE90 | 구입 값(깃털 수) 8바이트. 색인 = g_powerup_cursor, 0번은 쓰지 않는다. |
| `d_text_b09_BE6A` | 9:BE6A | 1UP 칸의 윗줄 "1"과 끝 표시. |
| `d_text_b09_BE6C` | 9:BE6C | 1UP 칸의 아랫줄 "UP"과 끝 표시. |
| `d_tilemap_area_map_1` | 9:B658 | 지역 지도(F4)의 스테이지 1 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음). |
| `d_tilemap_area_map_2` | 9:B6AC | 지역 지도(F4)의 스테이지 2 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음). |
| `d_tilemap_area_map_3` | 9:B700 | 지역 지도(F4)의 스테이지 3 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음). |
| `d_tilemap_area_map_4` | 9:B754 | 지역 지도(F4)의 스테이지 4 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음). |
| `d_tilemap_area_map_5` | 9:B7A8 | 지역 지도(F4)의 스테이지 5 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음). |
| `d_tilemap_area_map_6` | 9:B7FC | 지역 지도(F4)의 스테이지 6 배치. 타일 번호 가로 7 x 세로 12, 위 줄부터(0이면 그리지 않음). |
| `d_tilemap_stage_node_1` | 9:B018 | 스테이지 지도(F5)의 1번 칸(스테이지 1 斬, 왼쪽 위). 타일 번호 6x6, 위 줄부터. |
| `d_tilemap_stage_node_2` | 9:B03C | 스테이지 지도(F5)의 2번 칸(스테이지 2 凶, 가운데 위). 타일 번호 6x6, 위 줄부터. |
| `d_tilemap_stage_node_3` | 9:B060 | 스테이지 지도(F5)의 3번 칸(스테이지 3 邪, 오른쪽 위). 타일 번호 6x6, 위 줄부터. |
| `d_tilemap_stage_node_6` | 9:B084 | 스테이지 지도(F5)의 6번 칸(스테이지 6 怒, 왼쪽 아래). 타일 번호 6x6, 위 줄부터. |
| `d_tilemap_stage_node_5` | 9:B0A8 | 스테이지 지도(F5)의 5번 칸(스테이지 5 武, 가운데 아래). 타일 번호 6x6, 위 줄부터. |
| `d_tilemap_stage_node_4` | 9:B0CC | 스테이지 지도(F5)의 4번 칸(스테이지 4 狂, 오른쪽 아래). 타일 번호 6x6, 위 줄부터. |
| `d_keyword_00` | 6:B8D4 | 키워드 0번 "KINOOOIHITODANE"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_01` | 6:B8F3 | 키워드 1번 "HANEYOKAGAYAKE"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_02` | 6:B908 | 키워드 2번 "ULTRABOX"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_03` | 6:B917 | 키워드 3번 "TURBO"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_04` | 6:B923 | 키워드 4번 "METALSLAVE"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_05` | 6:B934 | 키워드 5번 "HOIHOIHOINOHOI"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_06` | 6:B949 | 키워드 6번 "FULLITEMDAYOON"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_07` | 6:B960 | 키워드 7번 "GAOOOOOOOOOOH"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_08` | 6:B979 | 키워드 8번 "ENDDEMOGAMITAINA"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_09` | 6:B9A6 | 키워드 9번 "aaaaa"(소문자 61h, 00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_10` | 6:B9BC | 키워드 10번 "KOKOWADOKO"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_11` | 6:B9D2 | 키워드 11번 "NANDANANDANANDA"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_12` | 6:B9E8 | 키워드 12번 "AUTOSHOT"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_13` | 6:B9FC | 키워드 13번 "ILOVEHINOTORI"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_14` | 6:BA10 | 키워드 14번 "DOKODEMOMAP"(00h 끝). 뒤의 코드가 효과다. |
| `d_keyword_15` | 6:BA27 | 키워드 15번 "HAYAME"(00h 끝). 뒤의 코드가 효과다. |
