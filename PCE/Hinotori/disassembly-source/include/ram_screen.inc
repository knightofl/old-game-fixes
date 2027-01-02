; 창·타이틀·엔딩 코드의 RAM 이름표 (screens/가 쓴다)
; 이름과 설명은 MSX2 원본의 변수표(ram.inc)를 따르고, 값은 PC 엔진에서의 CPU 주소($2000~$3FFF)다.
; 오른쪽의 "원본 xxxx"는 같은 변수의 MSX 주소. 이 이식판이 자리를 주지 않은 변수는 뺐다.

; ---- 사운드 드라이버 (뱅크 14가 관리, 채널 하나가 20h바이트)
g_ram_start = $2200                     ; 원본 C000  지워지는 작업 RAM의 첫 주소
g_snd_ch = $2210                        ; 원본 C010  사운드 채널 0 구조체 시작 (채널 0~3 = C010/C030/C050/C070h, 각 20h바이트)
g_snd_ch0_id = $2212                    ; 원본 C012  채널 0에서 재생 중인 사운드 번호 (0 = 없음)
g_snd_ch0_ptr = $2213                   ; 원본 C013  채널 0의 시퀀스 읽기 위치 (워드)
g_snd_ch1_id = $2232                    ; 원본 C032  채널 1의 사운드 번호
g_snd_ch2 = $2250                       ; 원본 C050  채널 2 구조체 시작
g_snd_ch2_id = $2252                    ; 원본 C052  채널 2의 사운드 번호
g_snd_ch3_id = $2272                    ; 원본 C072  채널 3의 사운드 번호
g_snd_saved = $2290                     ; 원본 C090  저장해 둔 채널 0~2 구조체 (60h바이트)
g_snd_saved0_id = $2292                 ; 원본 C092  저장된 채널 0의 사운드 번호
g_snd_saved1_id = $22B2                 ; 원본 C0B2  저장된 채널 1의 사운드 번호
g_snd_saved2_id = $22D2                 ; 원본 C0D2  저장된 채널 2의 사운드 번호
g_snd_mixer = $22F0                     ; 원본 C0F0  PSG R7(믹서)에 쓸 값
g_snd_resume_req = $22F1                ; 원본 C0F1  저장한 채널을 되살리라는 요청
g_snd_save_lock = $22F2                 ; 원본 C0F2  채널 저장 상태. 0이 아니면 겹쳐 저장하지 않음
g_snd_restored_flag = $22F3             ; 원본 C0F3  이번 틱에 채널을 되살렸음 (PSG 레지스터를 다시 쓰게 함)
g_snd_fade_next_id = $22F4              ; 원본 C0F4  페이드아웃이 끝나면 재생할 사운드 번호
g_snd_fade_ticks = $22F5                ; 원본 C0F5  페이드아웃 틱 카운터
g_snd_fade_atten = $22F6                ; 원본 C0F6  페이드아웃 감쇠량
g_snd_hold = $22F7                      ; 원본 C0F7  0이 아니면 음악 채널은 시간만 진행하고 새 음·포락선·타악을 출력하지 않음 (켜는 코드를 찾지 못함)

; ---- 전역 상태와 입력
g_state = $2300                         ; 원본 C100  게임 상태 번호 (main_tick의 분기표 색인). 워드로 쓰면 하위 상태까지 함께 바뀜
g_substate = $2301                      ; 원본 C101  상태 안의 단계
g_flags = $2302                         ; 원본 C102  전역 플래그 (bit0 = 데모 재생 중, bit6 = 게임 진행 쪽. 자세한 뜻은 사용처 주석)
g_frame_counter = $2303                 ; 원본 C103  main_tick마다 1 증가
g_state_timer = $2304                   ; 원본 C104  상태가 쓰는 대기 타이머
g_main_tick_busy = $2305                ; 원본 C105  0이 아니면 main_tick 실행 중 (인터럽트 재진입 방지)
g_input_pressed = $2306                 ; 원본 C106  새로 눌린 입력 (에지)
g_input_held = $2307                    ; 원본 C107  눌려 있는 입력 (bit0 상, 1 하, 2 좌, 3 우, 4 버튼 A, 5 버튼 B)
g_fkey123_pressed = $2308               ; 원본 C108  새로 눌린 기능 키 (F1~F3 쪽)
g_fkey123_held = $2309                  ; 원본 C109  눌려 있는 기능 키
g_unused_c10a = $230A                   ; 원본 C10A  0을 쓰기만 함 (읽는 코드 없음)
g_demo_index = $230B                    ; 원본 C10B  데모 번호. 시작할 때 1 늘린 뒤 입력 기록과 자막도 이 값으로 고름 (재생 순서 1, 2, 0)
g_bank_A000 = $230C                     ; 원본 C10C  A000h 창에 되돌려 놓을 뱅크 번호 (0이면 기본 뱅크 3)
g_demo_record_no = $230D                ; 원본 C10D  데모 입력 자료의 현재 기록 번호 (8비트). demo_start가 0으로 만들고 첫 틱에 1이 됨
g_countdown = $230E                     ; 원본 C10E  범용 카운트다운
g_sprite_rotate = $230F                 ; 원본 C10F  스프라이트 표시 순서를 돌리는 속성 버퍼 시작 오프셋 (0~78h, 8 = 스프라이트 2개, 깜박임 분산)
g_other_cart_type = $2310               ; 원본 C110  다른 슬롯에서 찾은 카트리지 종류 (0 = 없음)
g_pause_flag = $2311                    ; 원본 C111  일시정지 표시
g_menu_input_xy = $2312                 ; 원본 C112  메뉴 숫자 입력 칸의 화면 좌표 (워드)
g_menu_selected = $2314                 ; 원본 C114  동반 카트리지 메뉴에서 고른 항목 비트
g_menu_stage_bcd = $2315                ; 원본 C115  메뉴에서 입력한 스테이지 (BCD)
g_menu_stage = $2316                    ; 원본 C116  메뉴에서 입력한 스테이지 (이진)
g_menu_rest_bcd = $2317                 ; 원본 C117  메뉴에서 입력한 남은 수 (BCD)
g_digit_keys_held = $2318               ; 원본 C118  숫자 키의 눌림 상태 (워드, 키보드 행 0과 1의 일부)
g_digit_keys_held_hi = $2319            ; 원본 C119  위 워드의 상위 바이트
g_return_key_held = $231A               ; 원본 C11A  RETURN 키의 직전 눌림 상태 (read_return_key_edge). 뱅크 9의 테이프 불러오기도 1을 씀
g_menu_cursor = $231B                   ; 원본 C11B  동반 메뉴의 커서 (0~2)
g_menu_digits_bin = $231E               ; 원본 C11E  입력한 두 자리 수의 이진값
g_menu_digits_bcd = $231F               ; 원본 C11F  입력한 두 자리 수 (BCD)
g_pause_keys_prev = $2320               ; 원본 C120  일시정지 키의 직전 상태
g_psg_vol_save_a = $2321                ; 원본 C121  일시정지 동안 보관하는 PSG R8(음량 A)
g_psg_vol_save_b = $2322                ; 원본 C122  PSG R9(음량 B)
g_psg_vol_save_c = $2323                ; 원본 C123  PSG R10(음량 C)
g_row7_pressed = $2324                  ; 원본 C124  키보드 행 7에서 새로 눌린 키 (F4, F5, ESC, RETURN 등)
g_row7_held = $2325                     ; 원본 C125  키보드 행 7의 눌림 상태
g_tick_count = $2330                    ; 원본 C130  인터럽트마다 1 증가
g_sat_attr_ptr = $2332                  ; 원본 C132  다음에 쓸 스프라이트 속성표의 VRAM 주소 (F200h/F600h 교대)
g_sat_attr_ptr_hi = $2333               ; 원본 C133  위 워드의 상위 바이트
g_sat_color_ptr = $2334                 ; 원본 C134  다음에 쓸 스프라이트 색표의 VRAM 주소 (F000h/F400h 교대)
g_password_step = $2337                 ; 원본 C137  암호 화면 단계 (0~5)
g_vdp_copy_page = $2338                 ; 원본 C138  VDP 복사의 페이지 인자
g_isr_lock = $2339                      ; 원본 C139  인터럽트 처리 잠금
g_snd_filter_flags = $233A              ; 원본 C13A  bit0 = 1이면 sound_request_filtered가 요청을 버림. RETURN을 누르면 켜지고 부팅 때만 지워짐
g_demo_end_wait = $233B                 ; 원본 C13B  데모를 끝내기 전 대기
g_demo_caption_flag = $233C             ; 원본 C13C  데모 자막 대기 중과 스페이스로 끝낸 뒤에 1, 시간이 다 되면 0 (읽는 코드를 찾지 못함)
g_kk2_close_mark = $2348                ; 원본 C148  저장 확인(Y), 불러오기 성공, ESC 취소 때 FFh를 씀
g_attract_input_held = $2351            ; 원본 C151  타이틀·데모 중 입력의 눌림 상태 (C150h = 새로 눌림)

; ---- 게임 진행 (새 게임 때 C155h부터 F000h까지 0으로 지워짐)
g_newgame_clear_start = $2355           ; 원본 C155  새 게임 초기화가 지우는 영역의 첫 주소. 일시정지 화면의 점수 BCD 임시 자리(3바이트)로도 씀
g_score = $2358                         ; 원본 C158  점수의 하위 16비트 (100점 단위 24비트 이진값, 표시할 때만 BCD로 바꿈)
g_score_hi = $235A                      ; 원본 C15A  점수의 상위 8비트
g_extend_counter = $235B                ; 원본 C15B  추가 잔기까지 쌓인 점수 (100점 단위 이진값, 1000 = 100,000점마다 잔기 1)
g_rest_bcd = $2360                      ; 원본 C160  남은 수(잔기), BCD
g_stage_copy = $2361                    ; 원본 C161  화면 표시용 스테이지 번호
g_play_active = $2363                   ; 원본 C163  플레이 중이면 0이 아님
g_unused_c170 = $2370                   ; 원본 C170  0을 쓰기만 함 (워드)
g_stage_change_count = $2372            ; 원본 C172  지역 이동으로 스테이지가 바뀐 횟수 (상한 10, 랭크에 더함)
g_boot_logo_timer = $2380               ; 원본 C200  부팅 로고: 3Ch에서 감소 (다른 곳에서 읽지 않음)
g_boot_logo_rows = $2381                ; 원본 C201  부팅 로고를 펼치는 남은 횟수 (31h에서 감소). 플레이 중에는 0
g_boot_logo_done = $2382                ; 원본 C202  부팅 로고를 다 펼쳤으면 1 (g_override_ptr의 하위 바이트와 같은 주소)
g_override_ptr = $2382                  ; 원본 C202  상태 11이 점프할 주소 (워드). ROM 안에는 0이 아닌 상위 바이트를 쓰는 코드가 없음
g_override_ptr_hi = $2383               ; 원본 C203  위 워드의 상위 바이트. 0이 아니면 매 틱 상태 11로 감
g_scroll_freeze = $2384                 ; 원본 C204  0이 아니면 스크롤 정지 (매 틱 C581h에서 복사). 창을 열면 bit1을 켬
g_play_block_flag = $2385               ; 원본 C205  0이 아니면 일시정지·무기 구입을 상태 5로 되돌림. 0이 아닌 값을 쓰는 ROM 코드는 없음

; ---- 스크롤과 배경 지도
g_map_list = $2400                      ; 원본 C300  현재 지역의 블록 목록 주소
g_scroll_pos = $2402                    ; 원본 C302  스크롤 위치 (타일 행 단위, 아래에서 위로 증가)
g_metatile_table = $2404                ; 원본 C304  메타타일 표 주소
g_block_table = $2406                   ; 원본 C306  블록 표 주소
g_block_table_hi = $2407                ; 원본 C307  위 워드의 상위 바이트
g_metatile_row_ptr = $2408              ; 원본 C308  그리는 중인 메타타일 행 주소
g_ring_write_ptr = $240C                ; 원본 C30C  지도 링 버퍼의 다음 쓰기 위치
g_kk2_area_c321 = $2421                 ; 원본 C321  동반 카트리지의 저장 영역 (테이프에 저장)
g_kk2_flag_c325 = $2425                 ; 원본 C325  동반 카트리지 쪽 표시
g_row_transfer_step = $2480             ; 원본 C380  새 행을 VRAM으로 옮기는 단계
g_vscroll_px_low3_prev = $2481          ; 원본 C381  직전 g_vscroll_px의 하위 3비트
g_scroll_speed = $2482                  ; 원본 C382  스크롤 속도 (8.8)
g_scroll_fine = $2484                   ; 원본 C384  세로 스크롤 누적 (8.8). 상위 바이트가 g_vscroll_px
g_vscroll_px = $2485                    ; 원본 C385  세로 스크롤 픽셀값 (VDP R#23에 씀)
g_scroll_delta = $2488                  ; 원본 C388  이번 틱에 움직인 스크롤 픽셀 수
g_new_row_flag = $2489                  ; 원본 C389  새 타일 행으로 넘어간 틱에 1. 그 직후 스크롤이 멈추면 풀릴 때까지 1로 남음
g_scroll_hold_flag = $248C              ; 원본 C38C  bit0 = 스크롤 정지. 켜는 코드가 없음
g_map_jump_pos = $2490                  ; 원본 C390  맵 목록의 FDh·FEh 코드를 점프하지 않고 지나갈 때 쓰기만 하는 워드
g_map_wide_tile_flag = $2492            ; 원본 C392  bit0 = 32x8 조각 그리기. 켜는 코드가 없음
g_break_tile_51 = $2540                 ; 원본 C440  지형 속성 51h/61h를 탄으로 부쉈을 때 놓을 타일 번호
g_break_tile_c441 = $2541               ; 원본 C441  타일 속성 목록이 설정하는 값 (목록 처리 코드는 미사용)
g_break_tile_50 = $2542                 ; 원본 C442  지형 속성 50h를 부쉈을 때 놓을 타일 번호
g_break_tile_c443 = $2543               ; 원본 C443  위와 같은 미사용 설정값
g_break_tile_c444 = $2544               ; 원본 C444  위와 같은 미사용 설정값
g_break_tile_c445 = $2545               ; 원본 C445  위와 같은 미사용 설정값
g_break_tile_c446 = $2546               ; 원본 C446  위와 같은 미사용 설정값

; ---- 지역·스테이지와 재시작 위치
g_area = $2580                          ; 원본 C480  지역 번호 (0~17 일반, 18~23 보스 구역)
g_stage = $2581                         ; 원본 C481  스테이지 번호 (1~6)
g_area_group = $2582                    ; 원본 C482  지역 그룹 (0~7, 타일·팔레트 선택)
g_column = $2583                        ; 원본 C483  스테이지 안의 열 (0~2, 보스 구역은 3)
g_restart_flag = $2585                  ; 원본 C485  재시작 요청. bit7 = 1이면 다음 틱에 지역 변경
g_restart_area = $2586                  ; 원본 C486  재시작할 지역
g_restart_pos = $2587                   ; 원본 C487  재시작할 스크롤 위치 (워드)
g_restart_y = $2589                     ; 원본 C489  재시작할 플레이어 Y
g_restart_x = $258A                     ; 원본 C48A  재시작할 플레이어 X
g_restart_height = $258B                ; 원본 C48B  재시작할 때의 점프 높이
g_saved_objb_recs = $258C               ; 원본 C48C  객체 B 임시 기록 2개 (사용하는 코드의 호출자 없음)
g_return_rec = $2598                    ; 원본 C498  지형에 끌려간 뒤 돌아올 위치 기록의 첫 바이트 (플래그)
g_return_area = $2599                   ; 원본 C499  위 기록의 지역
g_return_pos = $259A                    ; 원본 C49A  위 기록의 스크롤 위치 (워드)
g_return_y = $259C                      ; 원본 C49C  위 기록의 Y
g_return_x = $259D                      ; 원본 C49D  위 기록의 X
g_return_height = $259E                 ; 원본 C49E  위 기록의 마지막 바이트
g_safe_x = $259F                        ; 원본 C49F  마지막 안전 위치 X
g_safe_y = $25A0                        ; 원본 C4A0  마지막 안전 위치 Y (스크롤 미세값을 더한 값)
g_safe_pos = $25A1                      ; 원본 C4A1  마지막 안전 위치의 스크롤 위치 (워드)
g_safe_fine = $25A3                     ; 원본 C4A3  마지막 안전 위치의 스크롤 미세값
g_safe_area = $25A4                     ; 원본 C4A4  마지막 안전 위치의 지역
g_enemyA_sat_count = $25A8              ; 원본 C4A8  객체 A가 쓸 수 있는 스프라이트 항목 수
g_enemy_shot_sat_count = $25A9          ; 원본 C4A9  적 탄이 쓸 수 있는 스프라이트 항목 수
g_rank = $25AA                          ; 원본 C4AA  난이도 랭크 (적 속도와 사격 간격)
g_boss_kill_count = $25AB               ; 원본 C4AB  보스 격파 수 (늘리기만 하고 읽는 코드를 찾지 못함)

; ---- 플레이 화면 보조 변수
g_play_frame_counter = $25B0            ; 원본 C4B0  플레이 중 프레임 카운터 (점멸 위상)
g_tile_vram_hi_base = $25B2             ; 원본 C4B2  타일을 올릴 VRAM 상위 바이트 기준
g_password_cursor = $25B4               ; 원본 C4B4  암호 입력 커서
g_msg_win_left = $25B6                  ; 원본 C4B6  메시지 창 왼쪽 열 (C4B7h = 폭, 워드로 씀)
g_msg_win_width = $25B7                 ; 원본 C4B7  메시지 창 폭
g_msg_win_top = $25B8                   ; 원본 C4B8  메시지 창 위쪽 행 (C4B9h = 높이, 워드로 씀)
g_msg_win_height = $25B9                ; 원본 C4B9  메시지 창 높이
g_msg_char_count = $25BB                ; 원본 C4BB  이번 틱까지 표시할 글자 수 (워드)
g_message_no = $25BD                    ; 원본 C4BD  표시할 메시지 번호
g_sprite_mask_timer = $25BE             ; 원본 C4BE  가림 처리 뒤 2틱 동안 0이 아님
g_rnd_value = $25BF                     ; 원본 C4BF  난수값
g_rnd_counter = $25C0                   ; 원본 C4C0  난수가 읽을 주소로 쓰는 카운터 (워드)
g_objA_request_type = $25C2             ; 원본 C4C2  객체 A 생성 요청의 타입. 0이 아닌 값을 쓰는 ROM 코드 없음
g_objA_request_yx = $25C3               ; 원본 C4C3  위 요청의 좌표 (워드)
g_objA_request_x = $25C4                ; 원본 C4C4  위 워드의 상위 바이트
g_objA_request_param = $25C5            ; 원본 C4C5  위 요청의 인자
g_unused_hit_obj_type = $25C7           ; 원본 C4C7  방금 맞은 객체 A의 타입 (읽는 코드를 찾지 못함)
g_column_change_timer = $25C8           ; 원본 C4C8  열이 바뀐 뒤의 카운터. 0에서 시작하게 만드는 코드가 없음
g_restart_mark = $25C9                  ; 원본 C4C9  열 변경용 재시작 기록이 유효함
g_area_start_timer = $25D0              ; 원본 C4D0  지역 시작 직후 2틱 동안 0이 아님 (시작 위치 근처의 객체 B 제거)
g_cheat_C4D1 = $25D1                    ; 원본 C4D1  디버그 표시와 무적 치트 (키워드 aaaaa)
g_powerup_cursor = $25D2                ; 원본 C4D2  무기 구입 창의 커서 (1~7)
g_player_init_state_too = $25D8         ; 원본 C4D8  1이면 재시작 위치를 넣기 전에 player_init_at_current_pos도 불러 높이와 상태를 정함
g_next_state = $25DA                    ; 원본 C4DA  암호 화면이 끝난 뒤의 상태 (워드, 상위 = 하위 상태)
g_demo_caption_index = $25DB            ; 원본 C4DB  데모 자막 번호
g_password_keyword_matched = $25DC      ; 원본 C4DC  입력이 키워드와 일치했으면 1
g_cheat_inf_rest = $25E0                ; 원본 C4E0  잔기가 줄지 않음 (키워드 NANDANANDANANDA)
g_cheat_autofire = $25E1                ; 원본 C4E1  자동 연사 (키워드 AUTOSHOT)
g_cheat_invincible = $25E2              ; 원본 C4E2  피격 무효 (키워드 ILOVEHINOTORI)
g_cheat_big_pickups = $25E3             ; 원본 C4E3  구입용 자원이 모두 큰 것(+10)으로 나옴 (키워드 HANEYOKAGAYAKE)
g_tile_color_map = $24A0                ; 원본 C500  1·2·3bpp 타일을 펼칠 때 쓰는 색 변환표 (최대 8항목)
g_fade_palette_now = $2500              ; 원본 C510  페이드 중 현재 팔레트 (20h바이트)
g_fade_palette_target = $2520           ; 원본 C530  페이드 목표 팔레트 (20h바이트)
g_fade_counter = $24B0                  ; 원본 C550  페이드 카운터 (80h에서 감소)
g_mass_destroy_req = $24B8              ; 원본 C580  화면의 적 일괄 파괴 요청
g_scroll_freeze_req = $24B9             ; 원본 C581  스크롤 정지 요청 비트 (bit0 보스나 맵 목록의 FCh 코드, bit7 플레이어 끼임). 매 틱 C204h로 복사
g_keyword_used = $24C0                  ; 원본 C600  키워드별 사용 표시의 기준 주소. 실제 칸은 C601h~C611h (키워드 1~17)

; ---- 플레이어
g_player_state = $2600                  ; 원본 C800  플레이어 상태 (0 걷기, 1 점프, 2 사망 등)
g_player_step = $2601                   ; 원본 C801  플레이어 상태 안의 단계
g_player_delay = $2603                  ; 원본 C803  플레이어 지연 카운터
g_player_dir = $2604                    ; 원본 C804  방향 (0 정지, 1~8)
g_player_x16 = $2608                    ; 원본 C808  X 좌표 (8.8)
g_player_x = $2609                      ; 원본 C809  X 좌표 정수부
g_player_y16 = $260A                    ; 원본 C80A  Y 좌표 (8.8)
g_player_y = $260B                      ; 원본 C80B  Y 좌표 정수부
g_player_height16 = $260C               ; 원본 C80C  점프 높이 (8.8)
g_player_height = $260D                 ; 원본 C80D  점프 높이 정수부
g_player_vx = $2610                     ; 원본 C810  X 속도 (8.8)
g_player_vy = $2612                     ; 원본 C812  Y 속도 (8.8)
g_player_vz = $2614                     ; 원본 C814  점프 속도 (8.8)
g_player_anim_timer = $2618             ; 원본 C818  애니메이션 타이머
g_player_anim_index = $261A             ; 원본 C81A  애니메이션 목록 색인
g_player_anim_frame = $261C             ; 원본 C81C  그림 프레임 (4의 배수, bit0 = 패턴 전송 완료)
g_player_draw_x = $2620                 ; 원본 C820  화면에 그릴 X
g_player_draw_y = $2621                 ; 원본 C821  화면에 그릴 Y (점프 높이를 뺀 값)
g_player_drag_y = $2622                 ; 원본 C822  끌려가는 상태가 보관하는 Y
g_player_shadow_x = $2624               ; 원본 C824  점프 중 그림자 X
g_player_shadow_y = $2625               ; 원본 C825  점프 중 그림자 Y
g_player_prev_y16 = $2626               ; 원본 C826  직전 틱의 Y (8.8)
g_player_prev_y = $2627                 ; 원본 C827  직전 틱의 Y 정수부
g_player_prev_x16 = $2628               ; 원본 C828  직전 틱의 X (8.8)
g_player_prev_x = $2629                 ; 원본 C829  직전 틱의 X 정수부
g_unused_c82b = $262B                   ; 원본 C82B  감소시키는 코드만 있고 호출자가 없음
g_player_blink_inv = $262C              ; 원본 C82C  무적 점멸 선택값 (0 또는 2)
g_player_terrain = $262E                ; 원본 C82E  플레이어 위치의 지형 속성
g_player_push_x = $2630                 ; 원본 C830  다음 이동에 더하고 지우는 X 외력 (8.8)
g_player_push_y = $2632                 ; 원본 C832  다음 이동에 더하고 지우는 Y 외력 (8.8)
g_player_hp = $2634                     ; 원본 C834  남은 피격 허용 횟수 (부호 있음, 음수면 사망)
g_player_death_timer = $2636            ; 원본 C836  사망 연출 카운터
g_player_in_wall = $2637                ; 원본 C837  1이면 벽 충돌 처리를 건너뜀
g_weapon = $2640                        ; 원본 C840  장비한 무기 번호 (0~6)
g_weapon_flag_c841 = $2641              ; 원본 C841  1이나 0을 쓰기만 함 (읽는 코드 없음)
g_shot_lifetime = $2642                 ; 원본 C842  탄의 수명
g_unused_c843 = $2643                   ; 원본 C843  새 게임 때 7을 쓰기만 함
g_weapon6_interval = $2644              ; 원본 C844  무기 6의 연사 간격 카운터
g_powerup_currency = $2645              ; 원본 C845  무기 구입용 자원(깃털로 보임)의 수
g_weapon_flag_c847 = $2647              ; 원본 C847  쓰기만 함 (읽는 코드 없음)
g_weapon6_angle = $2648                 ; 원본 C848  무기 6의 반복 횟수 (탄 방향에 사용)
g_player_blink_ram = $2649              ; 원본 C849  몸통 공격 점멸 선택값 (0 또는 2)
g_shot_max = $264A                      ; 원본 C84A  발사를 막는 탄 수 기준. 날고 있는 탄이 이 수와 같아도 쏠 수 있어 한 발짜리 무기는 최대 +1발
g_player_stuck = $264B                  ; 원본 C84B  점프 중 벽에 끼임. 착지하면 사망

; ---- 아이템 보유 칸 (아이템 번호 n의 칸 = C84Ch + 4n)
g_item_speed_lv = $2650                 ; 원본 C850  아이템 01h: 이동 속도 단계
g_item_speed_lv_1 = $2651               ; 원본 C851  위 칸의 다음 바이트 (블록 지우기용)
g_screen_clear_now = $2657              ; 원본 C857  이번 틱에 적 일괄 파괴 중 (아이템 02h 칸의 네 번째 바이트)
g_invincible_timer = $2658              ; 원본 C858  아이템 03h: 무적 타이머
g_shot_power = $265C                    ; 원본 C85C  아이템 04h: 사격 단계
g_ram_timer = $2660                     ; 원본 C860  아이템 05h: 몸통 공격 타이머
g_keep_equip_stock = $2670              ; 원본 C870  아이템 09h: 컨티뉴 때 장비를 지키는 횟수
g_area_map_uses = $2674                 ; 원본 C874  아이템 0Ah: 지역 지도(F4) 사용 횟수
g_area_map_bits = $2675                 ; 원본 C875  지역 지도를 얻은 스테이지 비트
g_stage_map_count = $2678               ; 원본 C878  아이템 0Bh: 얻은 스테이지 지도 수 (F5로 열어도 줄지 않음)
g_stage_map_bits = $2679                ; 원본 C879  스테이지 지도를 얻은 스테이지 비트
g_item_0c = $267C                       ; 원본 C87C  아이템 0Ch 칸 (효과를 읽는 코드 없음)
g_scroll_stop_timer = $2680             ; 원본 C880  아이템 0Dh: 스크롤 정지 타이머
g_warp_tickets = $2684                  ; 원본 C884  아이템 0Eh: 스테이지 이동권
g_stage_map_cursor = $2687              ; 원본 C887  스테이지 지도 화면의 커서 (1~6)
g_item_boss_door_keys = $268C           ; 원본 C88C  아이템 10h~15h: 보스 구역 입구의 영목 (스테이지마다 4바이트 간격)
g_item_boss_door_keys_6 = $26A0         ; 원본 C8A0  위 배열의 여섯째 칸 (아이템 15h)
g_item_door2_keys = $26A4               ; 원본 C8A4  아이템 16h~1Bh: 객체 B 종류 2 문의 영목
g_item_door2_keys_6 = $26B8             ; 원본 C8B8  위 배열의 여섯째 칸 (아이템 1Bh)
g_item_door3_keys = $26BC               ; 원본 C8BC  아이템 1Ch~20h: 객체 B 종류 3 문의 영목 (보스가 줌)
g_item_hearts = $26DC                   ; 원본 C8DC  아이템 24h~28h: 마음의 구슬 5개

; ---- 타일 속성표와 객체 배열
tbl_tile_attr = $2700                   ; 원본 C900  타일 번호별 지형 속성 (100h바이트)
tbl_tile_attr_1 = $2701                 ; 원본 C901  위 표의 둘째 바이트 (블록 지우기용)
g_player_shots = $2800                  ; 원본 CA00  플레이어 탄 6칸 (칸마다 20h바이트)
g_bullet_slots_free = $28D0             ; 원본 CAD0  남은 탄 칸 수
g_spawn_index = $2900                   ; 원본 CB00  객체 B 배치 목록의 색인
g_spawn_list = $2902                    ; 원본 CB02  객체 B 배치 목록 주소
g_spawn_kind = $2904                    ; 원본 CB04  만들 객체 B의 종류
g_spawn_param = $2906                   ; 원본 CB06  배치 항목의 인자
g_objB_request_kind = $2940             ; 원본 CB40  객체 B 생성 요청의 종류. 0이 아닌 값을 쓰는 ROM 코드 없음
g_objB_request_param = $2941            ; 원본 CB41  위 요청의 인자
g_unused_cb44 = $2944                   ; 원본 CB44  감소시키는 코드만 있고 호출자가 없음
g_shake_request = $2949                 ; 원본 CB49  화면 흔들기: bit0 요청, bit7 되돌리기 대기 (호출자 없는 루틴)
g_shake_index = $294A                   ; 원본 CB4A  화면 흔들기 표의 색인 0~5 (호출자 없는 루틴)
g_unused_cb4c = $294C                   ; 원본 CB4C  처리 중인 배치 항목의 색인 (쓰기만 함)
g_bg_save_slots = $2980                 ; 원본 CB80  16x16 배경 저장 칸 24개의 사용 표시
g_bg_save_slots_last = $2997            ; 원본 CB97  위 배열의 마지막 칸
g_items = $2A00                         ; 원본 CC00  화면에 나온 아이템 객체 배열

; ---- 엔딩 (플레이 중에는 같은 주소를 다른 용도로 씀)
g_ending_step = $2B20                   ; 원본 CD00  엔딩 단계 (0~17). 플레이 중에는 조각상 메시지 표시 여부 표의 시작
g_ending_substep = $2B21                ; 원본 CD01  엔딩의 부단계
g_flight_timer = $2B30                  ; 원본 CD10  비행 장면 타이머 (워드)
g_flight_index = $2B32                  ; 원본 CD12  비행 장면 표의 항목 번호
g_credit_line = $2BA0                   ; 원본 CD80  제작진 자막의 줄 번호
g_ending_fade_done = $2BA1              ; 원본 CD81  팔레트 전환 완료 표시
g_ending_fade_step = $2BA2              ; 원본 CD82  팔레트 전환 단계
g_ending_fade_in = $2BA3                ; 원본 CD83  1이면 목표 팔레트로 밝아짐
g_flight_scroll_stop = $2BA4            ; 원본 CD84  0이 아니면 비행 장면의 스크롤 중지
g_ending_page = $2BA5                   ; 원본 CD85  엔딩 글의 쪽 번호
g_ending_secret_shown = $2BA6           ; 원본 CD86  숨은 메시지를 이미 띄웠음
g_ending_color12 = $2BA7                ; 원본 CD87  색 12의 현재값 (2바이트)
g_ending_color_count = $2BA9            ; 원본 CD89  색 바꾸기 남은 횟수
g_ending_obj0 = $3900                   ; 원본 CE00  비행 장면의 객체 작업 영역 1
g_ending_obj1 = $3980                   ; 원본 CE80  비행 장면의 객체 작업 영역 2
g_type_sprite_base = $29B0              ; 원본 CF00  객체 타입별 스프라이트 패턴 시작 번호
g_type16_sprite_base = $29C6            ; 원본 CF16  타입 16h의 스프라이트 패턴 시작 번호
g_enemyB = $2C00                        ; 원본 D000  객체 B 배열 (8칸, 칸마다 80h바이트)
g_enemyB_state = $2C01                  ; 원본 D001  객체 B 0번 칸의 상태
g_enemyB_slot6 = $2F00                  ; 원본 D300  객체 B 6번 칸 (종류 1~5는 6·7번 칸만 씀)

; ---- 보스와 자동 출현
g_D400 = $3D00                          ; 원본 D400  진행 중인 보스 번호 (0 = 없음, 1~6)
g_boss_step = $3D01                     ; 원본 D401  보스 관리 단계
g_boss_dead = $3D02                     ; 원본 D402  보스를 격파했거나, 스테이지 6에서 구슬이 모자라 보스전이 시작되지 않을 때 1
g_boss_end_timer = $3D03                ; 원본 D403  보스 폭발 뒤 대기 틱
g_unused_d404 = $3D04                   ; 원본 D404  맵 목록의 FDh 코드를 지나갈 때 1, 스크롤 처리마다 0 (읽는 코드 없음)
g_boss_dead_yx = $3D05                  ; 원본 D405  격파된 자리 (D405h = Y, D406h = X)
g_boss_dead_x = $3D06                   ; 원본 D406  격파된 자리의 X
g_boss_defeated_bits = $3D07            ; 원본 D407  격파한 보스 비트 (보스 n = bit n-1)
g_boss_shot_no = $3D08                  ; 원본 D408  보스 4·5: 새 탄의 번호. 보스 6: 투하 횟수 (& 3으로 조준 자리 선택)
g_boss_appearing = $3D09                ; 원본 D409  보스가 나타나는 중이거나 숨어 있을 때 0이 아님 (보조 객체의 판정을 끔)
g_boss_hp_now = $3D0A                   ; 원본 D40A  살아 있는 보스의 HP (매 틱 기록)
g_boss_hp_carry = $3D0B                 ; 원본 D40B  재도전 때 이어받는 HP
g_formation_off = $3D10                 ; 원본 D410  0이 아니면 편대 처리를 건너뜀. 0이 아닌 값을 쓰는 ROM 코드 없음
g_alloc_ok = $3D11                      ; 원본 D411  object_a_alloc 결과 (1 성공, 0 실패)
g_formation_index = $3D12               ; 원본 D412  편대 목록의 색인
g_unused_d413 = $3D13                   ; 원본 D413  지역 적재 때 08h로 채우는 2바이트 (읽는 코드를 찾지 못함)
g_snake_prev_node = $3D17               ; 원본 D417  뱀형 적(타입 0Ah/0Bh)을 만들거나 움직일 때 직전 마디의 주소 (워드)
g_snake_link_tmp = $3D18                ; 원본 D418  뱀형 적의 연결용 임시 워드
g_shot_near_ok = $3D1A                  ; 원본 D41A  1이면 플레이어 가까이에서도 적 탄 발사
g_type03_quick = $3D1B                  ; 원본 D41B  1이면 타입 03이 바로 출현. 1을 쓰는 루틴의 호출자가 없음
g_autospawn_timer0 = $3D30              ; 원본 D430  자동 출현 타이머 0 (타이머 0~5 = D430h~D435h)
g_autospawn_timer1 = $3D31              ; 원본 D431  자동 출현 타이머 1
g_autospawn_timer2 = $3D32              ; 원본 D432  자동 출현 타이머 2
g_autospawn_timer3 = $3D33              ; 원본 D433  자동 출현 타이머 3
g_autospawn_timer4 = $3D34              ; 원본 D434  자동 출현 타이머 4
g_autospawn_timer5 = $3D35              ; 원본 D435  자동 출현 타이머 5
g_autospawn_x_idx1 = $3D36              ; 원본 D436  자동 출현 X 순환 색인
g_autospawn_x_idx2 = $3D37              ; 원본 D437  자동 출현 X 순환 색인 (타입 13h도 사용)
g_objA12_x_idx = $3D38                  ; 원본 D438  타입 12h의 X 순환 색인
g_group_no = $3D39                      ; 원본 D439  적 무리 번호 카운터 (0~3)
g_autospawn_delay = $3D3B               ; 원본 D43B  자동 출현을 미루는 카운터 (새 게임 때 B4h)
g_unused_d43c = $3D3C                   ; 원본 D43C  줄이기만 하고 출현에는 영향이 없는 카운터 (새 게임 때 FFh)
g_group_left = $3D50                    ; 원본 D450  무리별 남은 적 수 4칸. 줄여서 쓰는 것은 0번 칸뿐이라 전멸 보상도 0번 무리에서만 나옴
g_type1a_kill_count = $3D54             ; 원본 D454  타입 1Ah 격파 수 (4마리마다 아이템 01h 이동 속도가 나옴)
g_formation_slots = $3D60               ; 원본 D500  편대 슬롯 10개 (칸마다 10h바이트)
g_enemyA = $3400                        ; 원본 D700  객체 A 배열 (10칸, 칸마다 80h바이트)
g_enemyA0_f14 = $3414                   ; 원본 D714  객체 A 0번 칸의 +14h. 엔딩에서는 주인공 스프라이트를 표시할지 (0 = 감춤)

; ---- 화면 버퍼와 임시 영역
g_map_ring = $3000                      ; 원본 E000  배경 타일 링 버퍼 (400h바이트, 한 행 20h)
g_map_ring_bottom = $3360               ; 원본 E360  링 버퍼에서 처음 채우는 행
g_sprite_attrs = $3E00                  ; 원본 E600  스프라이트 속성 버퍼 (32개 x 4바이트: Y, X, 패턴, 0)
g_sprite_attrs_x = $3E01                ; 원본 E601  위 버퍼 첫 항목의 X
g_sprite_attrs_player = $3E18           ; 원본 E618  스프라이트 속성 버퍼 가운데 플레이어 몸 4장(6~9번). 탄은 E600h~E617h(0~5번)를 씀
g_sprite_attrs_enemyA = $3E28           ; 원본 E628  객체 A의 스프라이트 속성 (10번부터)
g_sprite_attrs_shotE = $3E78            ; 원본 E678  적 탄의 스프라이트 속성 (30번에서 앞으로)
g_sprite_attrs_31 = $3E7C               ; 원본 E67C  31번 스프라이트의 속성 (Y)
g_sprite_attrs_31_x = $3E7D             ; 원본 E67D  31번 스프라이트의 X
g_sprite_attrs_31_pat = $3E7E           ; 원본 E67E  31번 스프라이트의 패턴
g_scratch = $3F00                       ; 원본 E800  루틴마다 다르게 쓰는 임시 영역
g_item_count_tmp = $3F80                ; 원본 E880  아이템 개수 출력용 임시 바이트
g_password_print_pos = $3500            ; 원본 E900  암호 출력 위치 (워드). 객체 B를 그리는 동안에는 그 객체의 Y, X
g_password_out = $3502                  ; 원본 E902  만든 암호 문자열
g_password_input_pos = $3580            ; 원본 E980  암호 입력 줄의 위치 (워드)
g_password_input = $3582                ; 원본 E982  입력한 암호 문자열
g_probes = $3000                        ; 원본 EA00  충돌 판정 점 목록 {맞음 표시, Y, X} (플레이어 3점, EA09h부터 탄, FFh 끝). 타일 버퍼로도 씀
g_probes_1 = $3001                      ; 원본 EA01  위 목록의 둘째 바이트 (블록 지우기용)
g_password_values = $3200               ; 원본 EC00  암호로 묶거나 푼 값의 작업 영역. 스프라이트 좌우 반전의 결과 버퍼로도 씀
