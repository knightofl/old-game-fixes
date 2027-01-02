; =============================================================================================
; 화면 코드: 타이틀, 데모, 창, 게임 오버, 암호, 엔딩. 원본의 뱅크 0·1·2·6·9에서 옮긴 것
; 물리 뱅크 8~11($4000~$BFFF). 창이나 화면이 떠 있는 동안 플레이 코드 대신 이 자리에 올라온다.
; 플레이 코드와 이름이 같은 루틴은 두 묶음이 저마다 필요해서 따로 든 사본이다.
; =============================================================================================

.setcpu "huc6280"
.include "zregs.inc"
.include "ram_screen.inc"

.export s_state00_boot_seq := z_state00_boot_seq
.export s_state01_title := z_state01_title
.export s_state02_demo := z_state02_demo
.export s_state03_play_start := z_state03_play_start
.export s_state04_stage_setup := z_state04_stage_setup
.export s_state05_play := z_state05_play
.export s_state06_rest_check := z_state06_rest_check
.export s_state07_game_over := z_state07_game_over
.export s_state08_rest_inc := z_state08_rest_inc
.export s_state10_pause := z_state10_pause
.export s_state12_ending := z_state12_ending
.export s_state13_key_F2 := z_state13_key_F2
.export s_state14_key_F4 := z_state14_key_F4
.export s_state15_key_F5 := z_state15_key_F5
.export s_state17_key_F3 := z_state17_key_F3
.export s_state18_message := z_state18_message
.export s_state_post := z_state_post
.export s_demo_input_step := z_demo_input_step
.export s_input_update_from_a := z_input_update_from_a
.export s_password_check := z_password_check
.export s_password_init_input_buffer := z_password_init_input_buffer
.export s_draw_text_list_scrolled := z_draw_text_list_scrolled
.export s_fill_rect_scrolled := z_fill_rect_scrolled
.export s_draw_text_run_scrolled := z_draw_text_run_scrolled
.export s_draw_char_scrolled := z_draw_char_scrolled
.import q_SNSMAT,q_WRTVDP,q_area_load_keep_tiles,q_area_load_tiles_and_bgm,q_boot_logo_draw,q_clear_page0_color_00,q_clear_page0_color_ff,q_demo_caption,q_hide_all_sprites,q_load_tiles_at_block,q_load_tiles_at_row,q_palette_fade_begin,q_password_keyboard,q_pause_menu,q_play_area_setup,q_play_update,q_ram_clear,q_read_joy_and_keys,q_screen_disable,q_screen_enable,q_sprite_script_run_banked,q_sprite_upload,q_vdp_copy_logical_scrolled,q_vdp_copy_logical_wrap_dy,q_vdp_copy_rect,q_vdp_copy_rect_logical,q_vdp_copy_rect_wrap_dy,q_vdp_copy_rect_wrap_sy,q_vdp_fill_rect,q_vdp_fill_rect_wrap_dy,q_win_restore,q_win_save
.import q_vdp_copy_logical_scrolled_x,q_vdp_copy_logical_wrap_dy_x,q_vdp_copy_rect_logical_x,q_vdp_copy_rect_wrap_dy_x,q_vdp_copy_rect_wrap_sy_x,q_vdp_copy_rect_x,q_vdp_fill_rect_wrap_dy_x,q_vdp_fill_rect_x

.include "screens/01_handlers.s"            ; 분기표에서 불리는 루틴: 객체 B의 부품, 엔딩 단계, 키워드 효과
.include "screens/02_common.s"              ; 색 애니메이션, 객체 B 만들기, 무기 위력 등 공용 루틴
.include "screens/03_states.s"              ; 게임 상태 기계(부팅, 타이틀, 데모, 시작, 일시정지, 게임 오버)와 글·창 그리기
.include "screens/04_objects_demo_area.s"   ; 객체 B 부품, 데모 재생, 구역 정보와 재시작, 부팅 로고, 객체 갱신
.include "screens/05_maps.s"                ; 아이템 그림, 지역 지도와 스테이지 지도, 이어 하기 준비
.include "screens/06_ending.s"              ; 엔딩
.include "screens/07_password.s"            ; 암호: 입력, 만들기, 풀기, 키워드
.include "screens/08_item_info_message.s"   ; 아이템 정보 창과 조각상 메시지
.include "screens/09_powerup_menu.s"        ; 무기 구입 창
.include "screens/10_tables.s"              ; 화면 코드가 읽는 분기표, 글, 팔레트, 자료 표
