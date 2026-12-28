; =============================================================================================
; ram.inc - 게임 RAM 이름표 (모든 뱅크 공용)
; 이름은 분석하면서 붙인 것이며 제작사의 원래 이름이 아니다. 설명은 그 주소를 읽고 쓰는 코드에서 확인한 쓰임이다.
; =============================================================================================

; ---- 사운드 드라이버 (뱅크 14가 관리, 채널 하나가 20h바이트)
g_ram_start:                     equ 0C000h   ; 지워지는 작업 RAM의 첫 주소
g_snd_ch:                        equ 0C010h   ; 사운드 채널 0 구조체 시작 (채널 0~3 = C010/C030/C050/C070h, 각 20h바이트)
g_snd_ch0_id:                    equ 0C012h   ; 채널 0에서 재생 중인 사운드 번호 (0 = 없음)
g_snd_ch0_ptr:                   equ 0C013h   ; 채널 0의 시퀀스 읽기 위치 (워드)
g_snd_ch1_id:                    equ 0C032h   ; 채널 1의 사운드 번호
g_snd_ch2:                       equ 0C050h   ; 채널 2 구조체 시작
g_snd_ch2_id:                    equ 0C052h   ; 채널 2의 사운드 번호
g_snd_ch3_id:                    equ 0C072h   ; 채널 3의 사운드 번호
g_snd_saved:                     equ 0C090h   ; 저장해 둔 채널 0~2 구조체 (60h바이트)
g_snd_saved0_id:                 equ 0C092h   ; 저장된 채널 0의 사운드 번호
g_snd_saved1_id:                 equ 0C0B2h   ; 저장된 채널 1의 사운드 번호
g_snd_saved2_id:                 equ 0C0D2h   ; 저장된 채널 2의 사운드 번호
g_snd_mixer:                     equ 0C0F0h   ; PSG R7(믹서)에 쓸 값
g_snd_resume_req:                equ 0C0F1h   ; 저장한 채널을 되살리라는 요청
g_snd_save_lock:                 equ 0C0F2h   ; 채널 저장 상태. 0이 아니면 겹쳐 저장하지 않음
g_snd_restored_flag:             equ 0C0F3h   ; 이번 틱에 채널을 되살렸음 (PSG 레지스터를 다시 쓰게 함)
g_snd_fade_next_id:              equ 0C0F4h   ; 페이드아웃이 끝나면 재생할 사운드 번호
g_snd_fade_ticks:                equ 0C0F5h   ; 페이드아웃 틱 카운터
g_snd_fade_atten:                equ 0C0F6h   ; 페이드아웃 감쇠량
g_snd_hold:                      equ 0C0F7h   ; 0이 아니면 음악 채널은 시간만 진행하고 새 음·포락선·타악을 출력하지 않음 (켜는 코드를 찾지 못함)

; ---- 전역 상태와 입력
g_state:                         equ 0C100h   ; 게임 상태 번호 (main_tick의 분기표 색인). 워드로 쓰면 하위 상태까지 함께 바뀜
g_substate:                      equ 0C101h   ; 상태 안의 단계
g_flags:                         equ 0C102h   ; 전역 플래그 (bit0 = 데모 재생 중, bit6 = 게임 진행 쪽. 자세한 뜻은 사용처 주석)
g_frame_counter:                 equ 0C103h   ; main_tick마다 1 증가
g_state_timer:                   equ 0C104h   ; 상태가 쓰는 대기 타이머
g_main_tick_busy:                equ 0C105h   ; 0이 아니면 main_tick 실행 중 (인터럽트 재진입 방지)
g_input_pressed:                 equ 0C106h   ; 새로 눌린 입력 (에지)
g_input_held:                    equ 0C107h   ; 눌려 있는 입력 (bit0 상, 1 하, 2 좌, 3 우, 4 버튼 A, 5 버튼 B)
g_fkey123_pressed:               equ 0C108h   ; 새로 눌린 기능 키 (F1~F3 쪽)
g_fkey123_held:                  equ 0C109h   ; 눌려 있는 기능 키
g_unused_c10a:                   equ 0C10Ah   ; 0을 쓰기만 함 (읽는 코드 없음)
g_demo_index:                    equ 0C10Bh   ; 데모 번호. 시작할 때 1 늘린 뒤 입력 기록과 자막도 이 값으로 고름 (재생 순서 1, 2, 0)
g_bank_A000:                     equ 0C10Ch   ; A000h 창에 되돌려 놓을 뱅크 번호 (0이면 기본 뱅크 3)
g_demo_record_no:                equ 0C10Dh   ; 데모 입력 자료의 현재 기록 번호 (8비트). demo_start가 0으로 만들고 첫 틱에 1이 됨
g_countdown:                     equ 0C10Eh   ; 범용 카운트다운
g_sprite_rotate:                 equ 0C10Fh   ; 스프라이트 표시 순서를 돌리는 속성 버퍼 시작 오프셋 (0~78h, 8 = 스프라이트 2개, 깜박임 분산)
g_other_cart_type:               equ 0C110h   ; 다른 슬롯에서 찾은 카트리지 종류 (0 = 없음)
g_pause_flag:                    equ 0C111h   ; 일시정지 표시
g_menu_input_xy:                 equ 0C112h   ; 메뉴 숫자 입력 칸의 화면 좌표 (워드)
g_menu_selected:                 equ 0C114h   ; 동반 카트리지 메뉴에서 고른 항목 비트
g_menu_stage_bcd:                equ 0C115h   ; 메뉴에서 입력한 스테이지 (BCD)
g_menu_stage:                    equ 0C116h   ; 메뉴에서 입력한 스테이지 (이진)
g_menu_rest_bcd:                 equ 0C117h   ; 메뉴에서 입력한 남은 수 (BCD)
g_digit_keys_held:               equ 0C118h   ; 숫자 키의 눌림 상태 (워드, 키보드 행 0과 1의 일부)
g_digit_keys_held_hi:            equ 0C119h   ; 위 워드의 상위 바이트
g_return_key_held:               equ 0C11Ah   ; RETURN 키의 직전 눌림 상태 (read_return_key_edge). 뱅크 9의 테이프 불러오기도 1을 씀
g_menu_cursor:                   equ 0C11Bh   ; 동반 메뉴의 커서 (0~2)
g_menu_digits_bin:               equ 0C11Eh   ; 입력한 두 자리 수의 이진값
g_menu_digits_bcd:               equ 0C11Fh   ; 입력한 두 자리 수 (BCD)
g_pause_keys_prev:               equ 0C120h   ; 일시정지 키의 직전 상태
g_psg_vol_save_a:                equ 0C121h   ; 일시정지 동안 보관하는 PSG R8(음량 A)
g_psg_vol_save_b:                equ 0C122h   ; PSG R9(음량 B)
g_psg_vol_save_c:                equ 0C123h   ; PSG R10(음량 C)
g_row7_pressed:                  equ 0C124h   ; 키보드 행 7에서 새로 눌린 키 (F4, F5, ESC, RETURN 등)
g_row7_held:                     equ 0C125h   ; 키보드 행 7의 눌림 상태
g_tick_count:                    equ 0C130h   ; 인터럽트마다 1 증가
g_sat_attr_ptr:                  equ 0C132h   ; 다음에 쓸 스프라이트 속성표의 VRAM 주소 (F200h/F600h 교대)
g_sat_attr_ptr_hi:               equ 0C133h   ; 위 워드의 상위 바이트
g_sat_color_ptr:                 equ 0C134h   ; 다음에 쓸 스프라이트 색표의 VRAM 주소 (F000h/F400h 교대)
g_password_step:                 equ 0C137h   ; 암호 화면 단계 (0~5)
g_vdp_copy_page:                 equ 0C138h   ; VDP 복사의 페이지 인자
g_isr_lock:                      equ 0C139h   ; 인터럽트 처리 잠금
g_snd_filter_flags:              equ 0C13Ah   ; bit0 = 1이면 sound_request_filtered가 요청을 버림. RETURN을 누르면 켜지고 부팅 때만 지워짐
g_demo_end_wait:                 equ 0C13Bh   ; 데모를 끝내기 전 대기
g_demo_caption_flag:             equ 0C13Ch   ; 데모 자막 대기 중과 스페이스로 끝낸 뒤에 1, 시간이 다 되면 0 (읽는 코드를 찾지 못함)
g_kk2_close_mark:                equ 0C148h   ; 저장 확인(Y), 불러오기 성공, ESC 취소 때 FFh를 씀
g_attract_input_held:            equ 0C151h   ; 타이틀·데모 중 입력의 눌림 상태 (C150h = 새로 눌림)

; ---- 게임 진행 (새 게임 때 C155h부터 F000h까지 0으로 지워짐)
g_newgame_clear_start:           equ 0C155h   ; 새 게임 초기화가 지우는 영역의 첫 주소. 일시정지 화면의 점수 BCD 임시 자리(3바이트)로도 씀
g_score:                         equ 0C158h   ; 점수의 하위 16비트 (100점 단위 24비트 이진값, 표시할 때만 BCD로 바꿈)
g_score_hi:                      equ 0C15Ah   ; 점수의 상위 8비트
g_extend_counter:                equ 0C15Bh   ; 추가 잔기까지 쌓인 점수 (100점 단위 이진값, 1000 = 100,000점마다 잔기 1)
g_rest_bcd:                      equ 0C160h   ; 남은 수(잔기), BCD
g_stage_copy:                    equ 0C161h   ; 화면 표시용 스테이지 번호
g_play_active:                   equ 0C163h   ; 플레이 중이면 0이 아님
g_unused_c170:                   equ 0C170h   ; 0을 쓰기만 함 (워드)
g_stage_change_count:            equ 0C172h   ; 지역 이동으로 스테이지가 바뀐 횟수 (상한 10, 랭크에 더함)
g_boot_logo_timer:               equ 0C200h   ; 부팅 로고: 3Ch에서 감소 (다른 곳에서 읽지 않음)
g_boot_logo_rows:                equ 0C201h   ; 부팅 로고를 펼치는 남은 횟수 (31h에서 감소). 플레이 중에는 0
g_boot_logo_done:                equ 0C202h   ; 부팅 로고를 다 펼쳤으면 1 (g_override_ptr의 하위 바이트와 같은 주소)
g_override_ptr:                  equ 0C202h   ; 상태 11이 점프할 주소 (워드). ROM 안에는 0이 아닌 상위 바이트를 쓰는 코드가 없음
g_override_ptr_hi:               equ 0C203h   ; 위 워드의 상위 바이트. 0이 아니면 매 틱 상태 11로 감
g_scroll_freeze:                 equ 0C204h   ; 0이 아니면 스크롤 정지 (매 틱 C581h에서 복사). 창을 열면 bit1을 켬
g_play_block_flag:               equ 0C205h   ; 0이 아니면 일시정지·무기 구입을 상태 5로 되돌림. 0이 아닌 값을 쓰는 ROM 코드는 없음

; ---- 스크롤과 배경 지도
g_map_list:                      equ 0C300h   ; 현재 지역의 블록 목록 주소
g_scroll_pos:                    equ 0C302h   ; 스크롤 위치 (타일 행 단위, 아래에서 위로 증가)
g_metatile_table:                equ 0C304h   ; 메타타일 표 주소
g_block_table:                   equ 0C306h   ; 블록 표 주소
g_block_table_hi:                equ 0C307h   ; 위 워드의 상위 바이트
g_metatile_row_ptr:              equ 0C308h   ; 그리는 중인 메타타일 행 주소
g_ring_write_ptr:                equ 0C30Ch   ; 지도 링 버퍼의 다음 쓰기 위치
g_kk2_area_c321:                 equ 0C321h   ; 동반 카트리지의 저장 영역 (테이프에 저장)
g_kk2_flag_c325:                 equ 0C325h   ; 동반 카트리지 쪽 표시
g_row_transfer_step:             equ 0C380h   ; 새 행을 VRAM으로 옮기는 단계
g_vscroll_px_low3_prev:          equ 0C381h   ; 직전 g_vscroll_px의 하위 3비트
g_scroll_speed:                  equ 0C382h   ; 스크롤 속도 (8.8)
g_scroll_fine:                   equ 0C384h   ; 세로 스크롤 누적 (8.8). 상위 바이트가 g_vscroll_px
g_vscroll_px:                    equ 0C385h   ; 세로 스크롤 픽셀값 (VDP R#23에 씀)
g_scroll_delta:                  equ 0C388h   ; 이번 틱에 움직인 스크롤 픽셀 수
g_new_row_flag:                  equ 0C389h   ; 새 타일 행으로 넘어간 틱에 1. 그 직후 스크롤이 멈추면 풀릴 때까지 1로 남음
g_scroll_hold_flag:              equ 0C38Ch   ; bit0 = 스크롤 정지. 켜는 코드가 없음
g_map_jump_pos:                  equ 0C390h   ; 맵 목록의 FDh·FEh 코드를 점프하지 않고 지나갈 때 쓰기만 하는 워드
g_map_wide_tile_flag:            equ 0C392h   ; bit0 = 32x8 조각 그리기. 켜는 코드가 없음
g_break_tile_51:                 equ 0C440h   ; 지형 속성 51h/61h를 탄으로 부쉈을 때 놓을 타일 번호
g_break_tile_c441:               equ 0C441h   ; 타일 속성 목록이 설정하는 값 (목록 처리 코드는 미사용)
g_break_tile_50:                 equ 0C442h   ; 지형 속성 50h를 부쉈을 때 놓을 타일 번호
g_break_tile_c443:               equ 0C443h   ; 위와 같은 미사용 설정값
g_break_tile_c444:               equ 0C444h   ; 위와 같은 미사용 설정값
g_break_tile_c445:               equ 0C445h   ; 위와 같은 미사용 설정값
g_break_tile_c446:               equ 0C446h   ; 위와 같은 미사용 설정값

; ---- 지역·스테이지와 재시작 위치
g_area:                          equ 0C480h   ; 지역 번호 (0~17 일반, 18~23 보스 구역)
g_stage:                         equ 0C481h   ; 스테이지 번호 (1~6)
g_area_group:                    equ 0C482h   ; 지역 그룹 (0~7, 타일·팔레트 선택)
g_column:                        equ 0C483h   ; 스테이지 안의 열 (0~2, 보스 구역은 3)
g_restart_flag:                  equ 0C485h   ; 재시작 요청. bit7 = 1이면 다음 틱에 지역 변경
g_restart_area:                  equ 0C486h   ; 재시작할 지역
g_restart_pos:                   equ 0C487h   ; 재시작할 스크롤 위치 (워드)
g_restart_y:                     equ 0C489h   ; 재시작할 플레이어 Y
g_restart_x:                     equ 0C48Ah   ; 재시작할 플레이어 X
g_restart_height:                equ 0C48Bh   ; 재시작할 때의 점프 높이
g_saved_objb_recs:               equ 0C48Ch   ; 객체 B 임시 기록 2개 (사용하는 코드의 호출자 없음)
g_return_rec:                    equ 0C498h   ; 지형에 끌려간 뒤 돌아올 위치 기록의 첫 바이트 (플래그)
g_return_area:                   equ 0C499h   ; 위 기록의 지역
g_return_pos:                    equ 0C49Ah   ; 위 기록의 스크롤 위치 (워드)
g_return_y:                      equ 0C49Ch   ; 위 기록의 Y
g_return_x:                      equ 0C49Dh   ; 위 기록의 X
g_return_height:                 equ 0C49Eh   ; 위 기록의 마지막 바이트
g_safe_x:                        equ 0C49Fh   ; 마지막 안전 위치 X
g_safe_y:                        equ 0C4A0h   ; 마지막 안전 위치 Y (스크롤 미세값을 더한 값)
g_safe_pos:                      equ 0C4A1h   ; 마지막 안전 위치의 스크롤 위치 (워드)
g_safe_fine:                     equ 0C4A3h   ; 마지막 안전 위치의 스크롤 미세값
g_safe_area:                     equ 0C4A4h   ; 마지막 안전 위치의 지역
g_enemyA_sat_count:              equ 0C4A8h   ; 객체 A가 쓸 수 있는 스프라이트 항목 수
g_enemy_shot_sat_count:          equ 0C4A9h   ; 적 탄이 쓸 수 있는 스프라이트 항목 수
g_rank:                          equ 0C4AAh   ; 난이도 랭크 (적 속도와 사격 간격)
g_boss_kill_count:               equ 0C4ABh   ; 보스 격파 수 (늘리기만 하고 읽는 코드를 찾지 못함)

; ---- 플레이 화면 보조 변수
g_play_frame_counter:            equ 0C4B0h   ; 플레이 중 프레임 카운터 (점멸 위상)
g_tile_vram_hi_base:             equ 0C4B2h   ; 타일을 올릴 VRAM 상위 바이트 기준
g_password_cursor:               equ 0C4B4h   ; 암호 입력 커서
g_msg_win_left:                  equ 0C4B6h   ; 메시지 창 왼쪽 열 (C4B7h = 폭, 워드로 씀)
g_msg_win_width:                 equ 0C4B7h   ; 메시지 창 폭
g_msg_win_top:                   equ 0C4B8h   ; 메시지 창 위쪽 행 (C4B9h = 높이, 워드로 씀)
g_msg_win_height:                equ 0C4B9h   ; 메시지 창 높이
g_msg_char_count:                equ 0C4BBh   ; 이번 틱까지 표시할 글자 수 (워드)
g_message_no:                    equ 0C4BDh   ; 표시할 메시지 번호
g_sprite_mask_timer:             equ 0C4BEh   ; 가림 처리 뒤 2틱 동안 0이 아님
g_rnd_value:                     equ 0C4BFh   ; 난수값
g_rnd_counter:                   equ 0C4C0h   ; 난수가 읽을 주소로 쓰는 카운터 (워드)
g_objA_request_type:             equ 0C4C2h   ; 객체 A 생성 요청의 타입. 0이 아닌 값을 쓰는 ROM 코드 없음
g_objA_request_yx:               equ 0C4C3h   ; 위 요청의 좌표 (워드)
g_objA_request_x:                equ 0C4C4h   ; 위 워드의 상위 바이트
g_objA_request_param:            equ 0C4C5h   ; 위 요청의 인자
g_unused_hit_obj_type:           equ 0C4C7h   ; 방금 맞은 객체 A의 타입 (읽는 코드를 찾지 못함)
g_column_change_timer:           equ 0C4C8h   ; 열이 바뀐 뒤의 카운터. 0에서 시작하게 만드는 코드가 없음
g_restart_mark:                  equ 0C4C9h   ; 열 변경용 재시작 기록이 유효함
g_area_start_timer:              equ 0C4D0h   ; 지역 시작 직후 2틱 동안 0이 아님 (시작 위치 근처의 객체 B 제거)
g_cheat_C4D1:                    equ 0C4D1h   ; 디버그 표시와 무적 치트 (키워드 aaaaa)
g_powerup_cursor:                equ 0C4D2h   ; 무기 구입 창의 커서 (1~7)
g_player_init_state_too:         equ 0C4D8h   ; 1이면 재시작 위치를 넣기 전에 player_init_at_current_pos도 불러 높이와 상태를 정함
g_next_state:                    equ 0C4DAh   ; 암호 화면이 끝난 뒤의 상태 (워드, 상위 = 하위 상태)
g_demo_caption_index:            equ 0C4DBh   ; 데모 자막 번호
g_password_keyword_matched:      equ 0C4DCh   ; 입력이 키워드와 일치했으면 1
g_cheat_inf_rest:                equ 0C4E0h   ; 잔기가 줄지 않음 (키워드 NANDANANDANANDA)
g_cheat_autofire:                equ 0C4E1h   ; 자동 연사 (키워드 AUTOSHOT)
g_cheat_invincible:              equ 0C4E2h   ; 피격 무효 (키워드 ILOVEHINOTORI)
g_cheat_big_pickups:             equ 0C4E3h   ; 구입용 자원이 모두 큰 것(+10)으로 나옴 (키워드 HANEYOKAGAYAKE)
g_tile_color_map:                equ 0C500h   ; 1·2·3bpp 타일을 펼칠 때 쓰는 색 변환표 (최대 8항목)
g_fade_palette_now:              equ 0C510h   ; 페이드 중 현재 팔레트 (20h바이트)
g_fade_palette_target:           equ 0C530h   ; 페이드 목표 팔레트 (20h바이트)
g_fade_counter:                  equ 0C550h   ; 페이드 카운터 (80h에서 감소)
g_kk2_busy_c560:                 equ 0C560h   ; 동반 카트리지의 저장·불러오기 조건
g_mass_destroy_req:              equ 0C580h   ; 화면의 적 일괄 파괴 요청
g_scroll_freeze_req:             equ 0C581h   ; 스크롤 정지 요청 비트 (bit0 보스나 맵 목록의 FCh 코드, bit7 플레이어 끼임). 매 틱 C204h로 복사
g_keyword_used:                  equ 0C600h   ; 키워드별 사용 표시의 기준 주소. 실제 칸은 C601h~C611h (키워드 1~17)

; ---- 플레이어
g_player_state:                  equ 0C800h   ; 플레이어 상태 (0 걷기, 1 점프, 2 사망 등)
g_player_step:                   equ 0C801h   ; 플레이어 상태 안의 단계
g_player_delay:                  equ 0C803h   ; 플레이어 지연 카운터
g_player_dir:                    equ 0C804h   ; 방향 (0 정지, 1~8)
g_player_x16:                    equ 0C808h   ; X 좌표 (8.8)
g_player_x:                      equ 0C809h   ; X 좌표 정수부
g_player_y16:                    equ 0C80Ah   ; Y 좌표 (8.8)
g_player_y:                      equ 0C80Bh   ; Y 좌표 정수부
g_player_height16:               equ 0C80Ch   ; 점프 높이 (8.8)
g_player_height:                 equ 0C80Dh   ; 점프 높이 정수부
g_player_vx:                     equ 0C810h   ; X 속도 (8.8)
g_player_vy:                     equ 0C812h   ; Y 속도 (8.8)
g_player_vz:                     equ 0C814h   ; 점프 속도 (8.8)
g_player_anim_timer:             equ 0C818h   ; 애니메이션 타이머
g_player_anim_index:             equ 0C81Ah   ; 애니메이션 목록 색인
g_player_anim_frame:             equ 0C81Ch   ; 그림 프레임 (4의 배수, bit0 = 패턴 전송 완료)
g_player_draw_x:                 equ 0C820h   ; 화면에 그릴 X
g_player_draw_y:                 equ 0C821h   ; 화면에 그릴 Y (점프 높이를 뺀 값)
g_player_drag_y:                 equ 0C822h   ; 끌려가는 상태가 보관하는 Y
g_player_shadow_x:               equ 0C824h   ; 점프 중 그림자 X
g_player_shadow_y:               equ 0C825h   ; 점프 중 그림자 Y
g_player_prev_y16:               equ 0C826h   ; 직전 틱의 Y (8.8)
g_player_prev_y:                 equ 0C827h   ; 직전 틱의 Y 정수부
g_player_prev_x16:               equ 0C828h   ; 직전 틱의 X (8.8)
g_player_prev_x:                 equ 0C829h   ; 직전 틱의 X 정수부
g_unused_c82b:                   equ 0C82Bh   ; 감소시키는 코드만 있고 호출자가 없음
g_player_blink_inv:              equ 0C82Ch   ; 무적 점멸 선택값 (0 또는 2)
g_player_terrain:                equ 0C82Eh   ; 플레이어 위치의 지형 속성
g_player_push_x:                 equ 0C830h   ; 다음 이동에 더하고 지우는 X 외력 (8.8)
g_player_push_y:                 equ 0C832h   ; 다음 이동에 더하고 지우는 Y 외력 (8.8)
g_player_hp:                     equ 0C834h   ; 남은 피격 허용 횟수 (부호 있음, 음수면 사망)
g_player_death_timer:            equ 0C836h   ; 사망 연출 카운터
g_player_in_wall:                equ 0C837h   ; 1이면 벽 충돌 처리를 건너뜀
g_weapon:                        equ 0C840h   ; 장비한 무기 번호 (0~6)
g_weapon_flag_c841:              equ 0C841h   ; 1이나 0을 쓰기만 함 (읽는 코드 없음)
g_shot_lifetime:                 equ 0C842h   ; 탄의 수명
g_unused_c843:                   equ 0C843h   ; 새 게임 때 7을 쓰기만 함
g_weapon6_interval:              equ 0C844h   ; 무기 6의 연사 간격 카운터
g_powerup_currency:              equ 0C845h   ; 무기 구입용 자원(깃털로 보임)의 수
g_weapon_flag_c847:              equ 0C847h   ; 쓰기만 함 (읽는 코드 없음)
g_weapon6_angle:                 equ 0C848h   ; 무기 6의 반복 횟수 (탄 방향에 사용)
g_player_blink_ram:              equ 0C849h   ; 몸통 공격 점멸 선택값 (0 또는 2)
g_shot_max:                      equ 0C84Ah   ; 발사를 막는 탄 수 기준. 날고 있는 탄이 이 수와 같아도 쏠 수 있어 한 발짜리 무기는 최대 +1발
g_player_stuck:                  equ 0C84Bh   ; 점프 중 벽에 끼임. 착지하면 사망

; ---- 아이템 보유 칸 (아이템 번호 n의 칸 = C84Ch + 4n)
g_item_speed_lv:                 equ 0C850h   ; 아이템 01h: 이동 속도 단계
g_item_speed_lv_1:               equ 0C851h   ; 위 칸의 다음 바이트 (블록 지우기용)
g_screen_clear_now:              equ 0C857h   ; 이번 틱에 적 일괄 파괴 중 (아이템 02h 칸의 네 번째 바이트)
g_invincible_timer:              equ 0C858h   ; 아이템 03h: 무적 타이머
g_shot_power:                    equ 0C85Ch   ; 아이템 04h: 사격 단계
g_ram_timer:                     equ 0C860h   ; 아이템 05h: 몸통 공격 타이머
g_keep_equip_stock:              equ 0C870h   ; 아이템 09h: 컨티뉴 때 장비를 지키는 횟수
g_area_map_uses:                 equ 0C874h   ; 아이템 0Ah: 지역 지도(F4) 사용 횟수
g_area_map_bits:                 equ 0C875h   ; 지역 지도를 얻은 스테이지 비트
g_stage_map_count:               equ 0C878h   ; 아이템 0Bh: 얻은 스테이지 지도 수 (F5로 열어도 줄지 않음)
g_stage_map_bits:                equ 0C879h   ; 스테이지 지도를 얻은 스테이지 비트
g_item_0c:                       equ 0C87Ch   ; 아이템 0Ch 칸 (효과를 읽는 코드 없음)
g_scroll_stop_timer:             equ 0C880h   ; 아이템 0Dh: 스크롤 정지 타이머
g_warp_tickets:                  equ 0C884h   ; 아이템 0Eh: 스테이지 이동권
g_stage_map_cursor:              equ 0C887h   ; 스테이지 지도 화면의 커서 (1~6)
g_item_boss_door_keys:           equ 0C88Ch   ; 아이템 10h~15h: 보스 구역 입구의 영목 (스테이지마다 4바이트 간격)
g_item_boss_door_keys_6:         equ 0C8A0h   ; 위 배열의 여섯째 칸 (아이템 15h)
g_item_door2_keys:               equ 0C8A4h   ; 아이템 16h~1Bh: 객체 B 종류 2 문의 영목
g_item_door2_keys_6:             equ 0C8B8h   ; 위 배열의 여섯째 칸 (아이템 1Bh)
g_item_door3_keys:               equ 0C8BCh   ; 아이템 1Ch~20h: 객체 B 종류 3 문의 영목 (보스가 줌)
g_item_hearts:                   equ 0C8DCh   ; 아이템 24h~28h: 마음의 구슬 5개

; ---- 타일 속성표와 객체 배열
tbl_tile_attr:                   equ 0C900h   ; 타일 번호별 지형 속성 (100h바이트)
tbl_tile_attr_1:                 equ 0C901h   ; 위 표의 둘째 바이트 (블록 지우기용)
g_player_shots:                  equ 0CA00h   ; 플레이어 탄 6칸 (칸마다 20h바이트)
g_bullet_slots_free:             equ 0CAD0h   ; 남은 탄 칸 수
g_spawn_index:                   equ 0CB00h   ; 객체 B 배치 목록의 색인
g_spawn_list:                    equ 0CB02h   ; 객체 B 배치 목록 주소
g_spawn_kind:                    equ 0CB04h   ; 만들 객체 B의 종류
g_spawn_param:                   equ 0CB06h   ; 배치 항목의 인자
g_objB_request_kind:             equ 0CB40h   ; 객체 B 생성 요청의 종류. 0이 아닌 값을 쓰는 ROM 코드 없음
g_objB_request_param:            equ 0CB41h   ; 위 요청의 인자
g_unused_cb44:                   equ 0CB44h   ; 감소시키는 코드만 있고 호출자가 없음
g_shake_request:                 equ 0CB49h   ; 화면 흔들기: bit0 요청, bit7 되돌리기 대기 (호출자 없는 루틴)
g_shake_index:                   equ 0CB4Ah   ; 화면 흔들기 표의 색인 0~5 (호출자 없는 루틴)
g_unused_cb4c:                   equ 0CB4Ch   ; 처리 중인 배치 항목의 색인 (쓰기만 함)
g_bg_save_slots:                 equ 0CB80h   ; 16x16 배경 저장 칸 24개의 사용 표시
g_bg_save_slots_last:            equ 0CB97h   ; 위 배열의 마지막 칸
g_items:                         equ 0CC00h   ; 화면에 나온 아이템 객체 배열

; ---- 엔딩 (플레이 중에는 같은 주소를 다른 용도로 씀)
g_ending_step:                   equ 0CD00h   ; 엔딩 단계 (0~17). 플레이 중에는 조각상 메시지 표시 여부 표의 시작
g_ending_substep:                equ 0CD01h   ; 엔딩의 부단계
g_flight_timer:                  equ 0CD10h   ; 비행 장면 타이머 (워드)
g_flight_index:                  equ 0CD12h   ; 비행 장면 표의 항목 번호
g_credit_line:                   equ 0CD80h   ; 제작진 자막의 줄 번호
g_ending_fade_done:              equ 0CD81h   ; 팔레트 전환 완료 표시
g_ending_fade_step:              equ 0CD82h   ; 팔레트 전환 단계
g_ending_fade_in:                equ 0CD83h   ; 1이면 목표 팔레트로 밝아짐
g_flight_scroll_stop:            equ 0CD84h   ; 0이 아니면 비행 장면의 스크롤 중지
g_ending_page:                   equ 0CD85h   ; 엔딩 글의 쪽 번호
g_ending_secret_shown:           equ 0CD86h   ; 숨은 메시지를 이미 띄웠음
g_ending_color12:                equ 0CD87h   ; 색 12의 현재값 (2바이트)
g_ending_color_count:            equ 0CD89h   ; 색 바꾸기 남은 횟수
g_ending_obj0:                   equ 0CE00h   ; 비행 장면의 객체 작업 영역 1
g_ending_obj1:                   equ 0CE80h   ; 비행 장면의 객체 작업 영역 2
g_type_sprite_base:              equ 0CF00h   ; 객체 타입별 스프라이트 패턴 시작 번호
g_type16_sprite_base:            equ 0CF16h   ; 타입 16h의 스프라이트 패턴 시작 번호
g_enemyB:                        equ 0D000h   ; 객체 B 배열 (8칸, 칸마다 80h바이트)
g_enemyB_state:                  equ 0D001h   ; 객체 B 0번 칸의 상태
g_enemyB_slot6:                  equ 0D300h   ; 객체 B 6번 칸 (종류 1~5는 6·7번 칸만 씀)

; ---- 보스와 자동 출현
g_D400:                          equ 0D400h   ; 진행 중인 보스 번호 (0 = 없음, 1~6)
g_boss_step:                     equ 0D401h   ; 보스 관리 단계
g_boss_dead:                     equ 0D402h   ; 보스를 격파했거나, 스테이지 6에서 구슬이 모자라 보스전이 시작되지 않을 때 1
g_boss_end_timer:                equ 0D403h   ; 보스 폭발 뒤 대기 틱
g_unused_d404:                   equ 0D404h   ; 맵 목록의 FDh 코드를 지나갈 때 1, 스크롤 처리마다 0 (읽는 코드 없음)
g_boss_dead_yx:                  equ 0D405h   ; 격파된 자리 (D405h = Y, D406h = X)
g_boss_dead_x:                   equ 0D406h   ; 격파된 자리의 X
g_boss_defeated_bits:            equ 0D407h   ; 격파한 보스 비트 (보스 n = bit n-1)
g_boss_shot_no:                  equ 0D408h   ; 보스 4·5: 새 탄의 번호. 보스 6: 투하 횟수 (& 3으로 조준 자리 선택)
g_boss_appearing:                equ 0D409h   ; 보스가 나타나는 중이거나 숨어 있을 때 0이 아님 (보조 객체의 판정을 끔)
g_boss_hp_now:                   equ 0D40Ah   ; 살아 있는 보스의 HP (매 틱 기록)
g_boss_hp_carry:                 equ 0D40Bh   ; 재도전 때 이어받는 HP
g_formation_off:                 equ 0D410h   ; 0이 아니면 편대 처리를 건너뜀. 0이 아닌 값을 쓰는 ROM 코드 없음
g_alloc_ok:                      equ 0D411h   ; object_a_alloc 결과 (1 성공, 0 실패)
g_formation_index:               equ 0D412h   ; 편대 목록의 색인
g_unused_d413:                   equ 0D413h   ; 지역 적재 때 08h로 채우는 2바이트 (읽는 코드를 찾지 못함)
g_snake_prev_node:               equ 0D417h   ; 뱀형 적(타입 0Ah/0Bh)을 만들거나 움직일 때 직전 마디의 주소 (워드)
g_snake_link_tmp:                equ 0D418h   ; 뱀형 적의 연결용 임시 워드
g_shot_near_ok:                  equ 0D41Ah   ; 1이면 플레이어 가까이에서도 적 탄 발사
g_type03_quick:                  equ 0D41Bh   ; 1이면 타입 03이 바로 출현. 1을 쓰는 루틴의 호출자가 없음
g_autospawn_timer0:              equ 0D430h   ; 자동 출현 타이머 0 (타이머 0~5 = D430h~D435h)
g_autospawn_timer1:              equ 0D431h   ; 자동 출현 타이머 1
g_autospawn_timer2:              equ 0D432h   ; 자동 출현 타이머 2
g_autospawn_timer3:              equ 0D433h   ; 자동 출현 타이머 3
g_autospawn_timer4:              equ 0D434h   ; 자동 출현 타이머 4
g_autospawn_timer5:              equ 0D435h   ; 자동 출현 타이머 5
g_autospawn_x_idx1:              equ 0D436h   ; 자동 출현 X 순환 색인
g_autospawn_x_idx2:              equ 0D437h   ; 자동 출현 X 순환 색인 (타입 13h도 사용)
g_objA12_x_idx:                  equ 0D438h   ; 타입 12h의 X 순환 색인
g_group_no:                      equ 0D439h   ; 적 무리 번호 카운터 (0~3)
g_autospawn_delay:               equ 0D43Bh   ; 자동 출현을 미루는 카운터 (새 게임 때 B4h)
g_unused_d43c:                   equ 0D43Ch   ; 줄이기만 하고 출현에는 영향이 없는 카운터 (새 게임 때 FFh)
g_group_left:                    equ 0D450h   ; 무리별 남은 적 수 4칸. 줄여서 쓰는 것은 0번 칸뿐이라 전멸 보상도 0번 무리에서만 나옴
g_type1a_kill_count:             equ 0D454h   ; 타입 1Ah 격파 수 (4마리마다 아이템 01h 이동 속도가 나옴)
g_formation_slots:               equ 0D500h   ; 편대 슬롯 10개 (칸마다 10h바이트)
g_enemyA:                        equ 0D700h   ; 객체 A 배열 (10칸, 칸마다 80h바이트)
g_enemyA0_f14:                   equ 0D714h   ; 객체 A 0번 칸의 +14h. 엔딩에서는 주인공 스프라이트를 표시할지 (0 = 감춤)
g_enemy_shots:                   equ 0DC00h   ; 적 탄 배열

; ---- 화면 버퍼와 임시 영역
g_map_ring:                      equ 0E000h   ; 배경 타일 링 버퍼 (400h바이트, 한 행 20h)
g_map_ring_bottom:               equ 0E360h   ; 링 버퍼에서 처음 채우는 행
g_sprite_colors:                 equ 0E400h   ; 스프라이트 색 버퍼 (32개 x 16바이트)
g_sprite_attrs:                  equ 0E600h   ; 스프라이트 속성 버퍼 (32개 x 4바이트: Y, X, 패턴, 0)
g_sprite_attrs_x:                equ 0E601h   ; 위 버퍼 첫 항목의 X
g_sprite_attrs_player:           equ 0E618h   ; 스프라이트 속성 버퍼 가운데 플레이어 몸 4장(6~9번). 탄은 E600h~E617h(0~5번)를 씀
g_sprite_attrs_enemyA:           equ 0E628h   ; 객체 A의 스프라이트 속성 (10번부터)
g_sprite_attrs_shotE:            equ 0E678h   ; 적 탄의 스프라이트 속성 (30번에서 앞으로)
g_sprite_attrs_31:               equ 0E67Ch   ; 31번 스프라이트의 속성 (Y)
g_sprite_attrs_31_x:             equ 0E67Dh   ; 31번 스프라이트의 X
g_sprite_attrs_31_pat:           equ 0E67Eh   ; 31번 스프라이트의 패턴
g_scratch:                       equ 0E800h   ; 루틴마다 다르게 쓰는 임시 영역
g_item_count_tmp:                equ 0E880h   ; 아이템 개수 출력용 임시 바이트
g_password_print_pos:            equ 0E900h   ; 암호 출력 위치 (워드). 객체 B를 그리는 동안에는 그 객체의 Y, X
g_password_out:                  equ 0E902h   ; 만든 암호 문자열
g_password_input_pos:            equ 0E980h   ; 암호 입력 줄의 위치 (워드)
g_password_input:                equ 0E982h   ; 입력한 암호 문자열
g_probes:                        equ 0EA00h   ; 충돌 판정 점 목록 {맞음 표시, Y, X} (플레이어 3점, EA09h부터 탄, FFh 끝). 타일 버퍼로도 씀
g_probes_1:                      equ 0EA01h   ; 위 목록의 둘째 바이트 (블록 지우기용)
g_password_values:               equ 0EC00h   ; 암호로 묶거나 푼 값의 작업 영역. 스프라이트 좌우 반전의 결과 버퍼로도 씀

; ---- 뱅크 그림자와 동반 카트리지(King Kong 2) 연동
g_stack_top:                     equ 0F0F0h   ; 스택 꼭대기 (아래로 자람)
g_shadow_bank6000:               equ 0F0F1h   ; 6000h 창에 매핑한 뱅크 번호의 사본
g_shadow_bank8000:               equ 0F0F2h   ; 8000h 창 뱅크 번호의 사본
g_shadow_bankA000:               equ 0F0F3h   ; A000h 창 뱅크 번호의 사본
g_snd_saved_bank8000:            equ 0F0F4h   ; 사운드 요청 중에 보관하는 8000h 창 뱅크
g_snd_saved_bankA000:            equ 0F0F5h   ; 사운드 요청 중에 보관하는 A000h 창 뱅크
g_sheet_y_offset_flag:           equ 0F0FFh   ; 0이 아니면 그림 시트의 Y에서 30h를 뺌
g_own_slot:                      equ 0F100h   ; 이 카트리지의 슬롯 번호
g_companion_slot:                equ 0F101h   ; 동반 카트리지의 슬롯 번호
g_companion_init:                equ 0F102h   ; 동반 카트리지의 INIT 주소
g_companion_hook_addr:           equ 0F104h   ; 동반 카트리지가 H.TIMI에 걸려던 처리기 주소
g_kk2_busy:                      equ 0F106h   ; 연동 코드가 한 단계를 처리하는 동안만 1 (훅 재진입 방지)
g_kk2_mode:                      equ 0F107h   ; 저장(1)·불러오기(2) 구분
g_kk2_step:                      equ 0F108h   ; 저장·불러오기 단계
g_kk2_name_len:                  equ 0F109h   ; 입력한 파일 이름 길이
g_kk2_name:                      equ 0F10Ah   ; 입력한 파일 이름 (6바이트)
g_kk2_tape_name:                 equ 0F110h   ; 테이프에서 읽은 파일 이름 (6바이트)
