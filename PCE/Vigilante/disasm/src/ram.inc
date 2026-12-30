; RAM과 하드웨어 이름. $00xx는 제로 페이지(CPU 주소 $20xx)이다. 원본 표: analysis/phase4/ram.tsv
VDC_AR                  = $0000   ; 쓰기=레지스터 선택, 읽기=상태
VDC_DL                  = $0002   ; VDC 데이터 하위
VDC_DH                  = $0003   ; VDC 데이터 상위
VCE_CR                  = $0400   ; 색상 칩 제어
VCE_CTA_LO              = $0402   ; 색 번호 하위
VCE_CTA_HI              = $0403   ; 색 번호 상위
VCE_CTW_LO              = $0404   ; 색 값 하위
VCE_CTW_HI              = $0405   ; 색 값 상위
PSG_CHSEL               = $0800   ; 음원 채널 선택
PSG_MAINVOL             = $0801   ; 전체 음량
PSG_FREQ_LO             = $0802   ; 주파수 하위
PSG_FREQ_HI             = $0803   ; 주파수 상위
PSG_CTRL                = $0804   ; 채널 켜기, DDA, 음량
PSG_CHVOL               = $0805   ; 채널 좌우 음량
PSG_WAVE                = $0806   ; 파형 데이터
PSG_NOISE               = $0807   ; 잡음 켜기와 주파수
PSG_LFO_FREQ            = $0808   ; LFO 주파수
PSG_LFO_CTRL            = $0809   ; LFO 제어
TIMER_LATCH             = $0C00   ; 타이머 주기
TIMER_CTRL              = $0C01   ; 타이머 켜기
JOYPAD_PORT             = $1000   ; 패드 입출력 포트
IRQ_DISABLE             = $1402   ; 인터럽트 금지 비트
IRQ_STATUS              = $1403   ; 인터럽트 상태, 쓰면 타이머 인터럽트 해제
job_vector              = $2024   ; 작업 큐 핸들러로 가는 간접 점프 주소
dispatch_vector         = $2026   ; 상태 핸들러로 가는 간접 점프 주소
dyn_copy_code           = $2200   ; $2200–$2207. vram_copy_template을 복사해 원본 주소를 바꿔 실행하는 RAM 코드.
clear_bonus_busy        = $2208   ; 3면 끝 연출이 $FF로 하고 정산이 끝나면 0이 된다.
title_secret_flag       = $2209   ; 타이틀의 숨은 입력이 맞으면 $FF. 읽는 코드가 없다.
title_secret_count      = $220A   ; 타이틀에서 왼쪽을 누른 채 II를 누른 횟수.
obj_result_slot         = $220B   ; obj_spawn이 만든 자식 또는 obj_get_ancestor가 찾은 조상의 슬롯 번호.
ancestor_slot_tmp       = $220C   ; 2인조가 참조하는 조율자($93) 슬롯 번호. boss2_update가 부모를 찾아 매번 쓴다.
obj_spawn_type          = $220D   ; obj_spawn이 만들 객체 번호를 잠시 두는 곳.
obj_prev_slot           = $220E   ; 갱신 순회에서 직전 슬롯. 삭제할 때 연결을 고치는 데 쓴다.
obj_handler_lo          = $220F   ; object_dispatch의 간접 점프 주소 하위. $2210이 상위.
metatile_rows_left      = $2211   ; 메타타일에서 그릴 남은 타일 행 수.
map_metatiles_left      = $2212   ; 지도 한 열에서 그릴 남은 메타타일 수.
sprite_pattern_base_lo  = $2213   ; 프레임의 패턴 번호에 더하는 값의 하위.
sprite_pattern_base_hi  = $2214   ; 위 값의 상위.
sprite_buffer_frame     = $2215   ; 프레임 카운터. bit0으로 동적 패턴 버퍼($4000/$4C00)를 고른다.
raster_wait             = $2216   ; VBlank에서 $FF, 첫 래스터 분할에서 0. 0이 된 뒤 동적 패턴을 전송한다.
dyn_sprite_list         = $2217   ; 동적 패턴 번호 목록(항목 2바이트, 두 버퍼 각 48개).
attract_enabled         = $22D7   ; 회사 로고가 끝나면 $FF. 이때부터 RUN으로 시작 화면에 갈 수 있고 데모 입력을 쓴다. 데모 여부 자체는 $2708=0으로 판단한다.
palette_bg_pending      = $22D8   ; 0이 아니면 배경 팔레트 전송 대기
palette_spr_pending     = $22D9   ; 0이 아니면 스프라이트 팔레트 전송 대기
palette_bg_buf          = $22DA   ; 배경 팔레트 버퍼(256색, 512바이트)
palette_spr_buf         = $24DA   ; 스프라이트 팔레트 버퍼(256색, 512바이트)
satb_front_lo           = $26DE   ; SATB 앞쪽 채우기 위치 하위. $7F00에서 올라간다.
satb_front_hi           = $26DF   ; SATB 앞쪽 채우기 위치 상위.
satb_back_lo            = $26E0   ; SATB 뒤쪽 채우기 위치 하위. $8000에서 내려간다.
satb_back_hi            = $26E1   ; SATB 뒤쪽 채우기 위치 상위.
level_clear_arg         = $26E7   ; 스테이지 헤더 8번째 바이트. BAT 지우기 작업에 넘기지만 효과가 없다.
level_header_unused     = $26E8   ; $26E8–$26ED. 스테이지 헤더 11–16번째 바이트. 쓰기만 하고 읽는 코드가 없다.
map_last_column         = $26EE   ; 마지막으로 그린 지도 열. 같은 열을 다시 그리지 않게 한다.
player_vel_x_sign       = $26EF   ; 플레이어 x 속도의 부호 확장 바이트($00/$FF). 새로 그릴 지도 열을 앞쪽·뒤쪽 중 고른다.
config_lives            = $26F2   ; 하위 2비트로 시작 잔기를 고르는 설정값. 리셋 때 0으로만 쓰인다.
config_flags            = $26F3   ; bit6이면 시간 초과를 무시하는 설정값. 리셋 때 0으로만 쓰인다.
continues               = $26FC   ; 남은 컨티뉴 수
frame_counter           = $2702   ; 프레임 카운터
frame_counter_rise      = $2703   ; $2702에서 0→1로 바뀐 비트. 읽는 코드가 없다.
start_lives             = $2704   ; 시작·컨티뉴 때의 잔기(항상 2).
sprites_left            = $2706   ; 이번 프레임에 더 그릴 수 있는 스프라이트 수. 64에서 시작.
game_paused             = $2707   ; 0이 아니면 일시정지. 게임 논리와 소리가 멈춘다.
game_active             = $2708   ; 0이면 데모
stage_walk_speed        = $2709   ; 스테이지 진행 방향의 이동 속도(부호 있음). 등장·클리어 때 플레이어 속도로 쓴다. 다섯 면 모두 $13(오른쪽).
player_start_x_hi       = $270A   ; 플레이어 시작 x 상위 바이트. 5면만 2, 나머지 1.
stage_x_min             = $270B   ; 레벨 헤더: 플레이어·카메라 한계 이동의 x 상위 최솟값.
stage_x_max             = $270C   ; 레벨 헤더: 같은 한계의 최댓값(미포함).
enemy_x_min             = $270D   ; 레벨 헤더: 적 이동 검사 obj_move_check의 x 상위 최솟값.
enemy_x_max             = $270E   ; 레벨 헤더: 같은 한계의 최댓값(미포함).
game_timer              = $270F   ; 남은 시간 BCD
metatile_base_lo        = $2710   ; 현재 스테이지의 메타타일 기준 주소 하위(뱅크 $0B 기준 오프셋).
metatile_base_hi        = $2711   ; 현재 스테이지의 메타타일 기준 주소 상위.
hiscore_lo              = $2712   ; 하이스코어 BCD 하위. 표시값은 10배. 리셋 때 $0500(표시 5000).
hiscore_hi              = $2713   ; 하이스코어 BCD 상위.
armed_interval_row      = $2751   ; armed_spawn_interval의 행. 0으로 쓰는 코드만 확인.
stage_index             = $2753   ; 현재 면(0–4)
lives                   = $2755   ; 남은 목숨
weapon                  = $2757   ; 들고 있는 무기. 0 맨손, 1 쌍절곤
stage_music             = $2759   ; 현재 스테이지의 음악 번호.
demo_stage_counter      = $275A   ; 데모마다 1 늘고 하위 2비트가 데모 스테이지.
stage_result            = $275B   ; 0=면 클리어로 다음 면, 1=플레이 끝으로 타이틀.
game_started            = $275C   ; 타이틀에서 0, RUN으로 시작하면 1. 읽는 코드가 없다.
punch_chain_count       = $275F   ; 펀치 애니 진행 중 다시 치면 1씩 늘고 새 펀치에서 0. 펀치 경직 애니 두 종을 고르지만 내용이 같다.
score_lo                = $2780   ; 점수 BCD 하위. 표시값은 10배
score_hi                = $2781   ; 점수 BCD 상위
extend_ptr_lo           = $2783   ; 다음 잔기 추가 점수의 주소 하위(extend_score_table).
extend_ptr_hi           = $2784   ; 다음 잔기 추가 점수의 주소 상위.
rng_a_lo                = $278A   ; 난수 상태(피보나치식)
rng_a_hi                = $278B   ; 난수 상태 A 상위(초기 $92).
rng_b_lo                = $278C   ; 난수 상태 B 하위(초기 $BA).
rng_b_hi                = $278D   ; 난수 상태 B 상위(초기 $92).
enemy_box_list_ptr_lo   = $278E   ; 적의 피격·공격 상자 포인터 목록 위치 하위. enemy_check_player_attack이 정하고 enemy_attack_player가 +2 한다.
enemy_box_list_ptr_hi   = $278F   ; 위 포인터의 상위.
player_x_lo             = $27B9   ; 플레이어 월드 x, 1/16px 단위
player_x_hi             = $27BA   ; 플레이어 월드 x, 1/16px 단위 (상위 바이트)
player_y_lo             = $27BB   ; 플레이어 월드 y, 1/16px 단위. 위쪽이 +
player_y_hi             = $27BC   ; 플레이어 월드 y, 1/16px 단위. 위쪽이 + (상위 바이트)
player_anim_ptr_lo      = $27BD   ; 플레이어 애니 레코드 주소(뱅크 6)
player_anim_ptr_hi      = $27BE   ; 플레이어 애니 레코드 주소(뱅크 6) (상위 바이트)
player_dir              = $27BF   ; bit7 왼쪽
death_pos_x_lo          = $27C0   ; 사망한 x, 부활 위치
death_pos_x_hi          = $27C1   ; 사망한 x, 부활 위치 (상위 바이트)
player_screen_y_lo      = $27C2   ; 읽는 코드 없음
player_screen_y_hi      = $27C3   ; 읽는 코드 없음 (상위 바이트)
player_screen_x_lo      = $27C4   ; 플레이어 화면 x(px)
player_screen_x_hi      = $27C5   ; 플레이어 화면 x(px) (상위 바이트)
player_public_flags     = $27C6   ; $01 버튼 새로 누름(잡힘) $02 걷기 $04 앉기 $08 공중 $10 경직 $20 펀치/무기 $40 잡힘 $80 킥
player_flags_change_count= $27C7   ; 상태 플래그가 바뀌면 +1, 같으면 0. 읽는 코드를 찾지 못했다.
player_hp_lo            = $27C8   ; 플레이어 체력의 소수부
player_hp_hi            = $27C9   ; 플레이어 체력의 정수부(가득 = $70)
game_events             = $27CA   ; bit0 플레이어 처리 끝, bit1 5면 마돈나 도착, bit2 목표 진행 신호, bit3 목표 도달, bit4 시간 0, bit5 체력 0, bit7 클리어 연출 시작
grabbers_left           = $27CB   ; 왼쪽에서 붙잡은 졸개 수
grabbers_right          = $27CC   ; 오른쪽에서 붙잡은 졸개 수
last_world_x_lo         = $27CE   ; 마지막으로 화면 좌표를 계산한 객체의 x
last_world_x_hi         = $27CF   ; 마지막으로 화면 좌표를 계산한 객체의 x (상위 바이트)
last_world_y_lo         = $27D0   ; 같은 객체의 y
last_world_y_hi         = $27D1   ; 같은 객체의 y (상위 바이트)
obj_player_dx_lo        = $27D2   ; 플레이어 화면 x - 객체 화면 x (px)
obj_player_dx_hi        = $27D3   ; 부호 = 방향
anim_box_list_ptr_lo    = $27D4   ; 방금 그린 프레임의 상자 포인터 목록
anim_box_list_ptr_hi    = $27D5   ; 방금 그린 프레임의 상자 포인터 목록 (상위 바이트)
hit_events              = $27D6   ; bit0 정수 피해, bit1 소수 피해, bit2 앞이 막힘, bit3 보스1 붙잡기, bit4 보스5 들어올림, bit7 플레이어 공격 적중
hit_reaction            = $27D7   ; $04 뒤로 32프레임 $08 뒤로 16 $10/$20 제자리 8 $80 뒤로 48, 없음 제자리 16
combo_last_kind         = $27D8   ; 직전에 점수를 준 연쇄 종류. 졸개는 1. 플레이어가 펀치·킥·점프 공격을 시작하면 0.
combo_step              = $27D9   ; 한 번의 공격으로 졸개를 연달아 처치한 단계 0–2. 위와 같은 때 0.
spawn_budget            = $27DA   ; 동시 출현 예산, 4에서 시작
spawn_flags             = $27DB   ; bit0 졸개 출현 중지, bit1 구역 출현 중지, bit2 플레이어 사망~무적(적 행동 정지), bit3 클리어 연출
boss_hp                 = $27DC   ; 보스 체력
boss_result_flags       = $27DD   ; bit7 보스 격파 완료, bit6 적 공격으로 체력 0(읽는 코드 없음)
attacker_dir            = $27DE   ; 플레이어를 때린 적의 방향
obj_screen_x_lo         = $27E1   ; 화면 안 = 96-415
obj_screen_x_hi         = $27E2   ; 화면 안 = 96-415 (상위 바이트)
obj_screen_y_lo         = $27E3   ; 위쪽이 +, 지면 176
obj_screen_y_hi         = $27E4   ; 위쪽이 +, 지면 176 (상위 바이트)
sprite_flip_x           = $27E5   ; 8이면 좌우 뒤집기.
box_x_lo                = $27E6   ; 화면 좌표로 바꾼 상자 중심
box_x_hi                = $27E7   ; 화면 좌표로 바꾼 상자 중심 (상위 바이트)
box_y_lo                = $27E8   ; 화면 좌표로 바꾼 상자 중심 y
box_y_hi                = $27E9   ; 화면 좌표로 바꾼 상자 중심 y (상위 바이트)
box_w                   = $27EA   ; 비교 중인 상자의 폭
box_h                   = $27EB   ; 비교 중인 상자의 높이
hurtbox_extra           = $27EC   ; $27EC/$27ED. 겹친 플레이어 피격 상자의 마지막 2바이트 사본. 읽는 코드가 없다.
player_hurtbox          = $27EE   ; 플레이어 피격 상자(화면 좌표)
player_attackbox        = $27F6   ; 플레이어 공격 상자(화면 좌표)
player_attackbox_cx_lo  = $27FA   ; 플레이어 공격 상자의 중심 x 하위. $27FB가 상위.
player_attackbox_w      = $27FC   ; 플레이어 공격 상자의 폭. 0이면 공격 판정 없음.
player_attackbox_cy_lo  = $27FD   ; 플레이어 공격 상자의 중심 y 하위. $27FE가 상위.
player_attackbox_h      = $27FF   ; 플레이어 공격 상자의 높이.
spawned_columns         = $2800   ; $2800–$280F. 이미 배치 객체를 만든 지도 열의 비트맵.
armed_interval          = $2810   ; 현재 면의 무장 적 간격. armed_spawn_interval에서 읽는다.
job_queue               = $2811   ; VBlank 작업 큐. 4바이트 항목의 256바이트 링
obj_type                = $2911   ; 객체 번호. 플레이어는 이 번호가 곧 동작 상태
obj_tree_depth          = $2950   ; bit0-4 트리 깊이, bit6 정지(job_e87a 대기)
obj_next_slot           = $298F   ; 갱신 순서의 다음 슬롯
obj_var_29CE            = $29CE   ; 객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고
obj_param0              = $2A0D   ; obj_spawn의 $22
obj_param1              = $2A4C   ; obj_spawn의 $23
obj_dir_flags           = $2A8B   ; bit7=왼쪽을 봄
obj_param2              = $2ACA   ; 배치 레코드 4번째 바이트에서 온 인자
obj_vel_x               = $2B09   ; x 속도, 1/16px/프레임(부호 있음)
obj_vel_y               = $2B48   ; y 속도, 1/16px/프레임(부호 있음, 위쪽이 +)
obj_x_lo                = $2B87   ; 월드 x, 1/16px 단위
obj_x_hi                = $2BC6   ; 월드 x, 1/16px 단위 (상위 바이트)
obj_y_lo                = $2C05   ; 월드 y, 1/16px 단위. 위쪽이 +
obj_y_hi                = $2C44   ; 월드 y, 1/16px 단위. 위쪽이 + (상위 바이트)
obj_anim_speed          = $2C83   ; 애니 속도 마스크. 0이면 정지, $0F면 레코드가 정한 속도
obj_anim_count          = $2CC2   ; 애니 카운터. 상위 4비트가 그림 번호
obj_state               = $2D01   ; 상태 번호. 플레이어는 상태 플래그
obj_hit_latch           = $2D40   ; bit0 내 공격 적중, bit1 맞음, bit2 보스 HP 0, bit3 벽, bit4 y 정점, bit5 y 감속, bit6 x 정지, bit7 x 가감 방향
obj_gravity             = $2D7F   ; 플레이어는 중력, 적은 변종 번호
obj_timer               = $2DBE   ; 프레임 타이머
obj_anim_ptr_lo         = $2DFD   ; 재생 중인 애니 레코드 주소
obj_anim_ptr_hi         = $2E3C   ; 재생 중인 애니 레코드 주소 (상위 바이트)
obj_vel_x_frac          = $2E7B   ; x 속도 소수부
obj_vel_y_frac          = $2EBA   ; y 속도 소수부
obj_hp                  = $2EF9   ; 적의 체력. 플레이어는 점프 초속
obj_var_2F38            = $2F38   ; 객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고
obj_var_2F77            = $2F77   ; 객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고
obj_var_2FB6            = $2FB6   ; 객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고
obj_var_2FF5            = $2FF5   ; 객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고
obj_counter_limit       = $3034   ; 애니 카운터나 대기의 끝 값
obj_var_3073            = $3073   ; 객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고
obj_var_30B2            = $30B2   ; 객체마다 용도가 다르다. 아래 '객체별 필드 용도' 참고
slot_queue              = $30F1   ; $30F1–$3130. 빈 객체 슬롯 번호의 64칸 링.
depth_slot              = $3131   ; 깊이별 현재 슬롯. 조상 찾기에 쓴다.
snd_tempo_accum         = $3151   ; 템포 누산기. 매 프레임 $3153을 더하고 자리올림이 난 프레임은 음악 틱을 건너뛴다.
snd_current_song        = $3152   ; 현재 음악 번호. 음악 슬롯의 번호가 이와 다르면 스스로 멈춘다.
snd_tempo               = $3153   ; 템포. 클수록 느리다(0이면 매 프레임이 음악 틱).
snd_music_attenuation   = $3154   ; 음악 음량에서 빼는 값(좌우 4비트씩). 페이드가 $11씩 늘린다.
snd_unused_3155         = $3155   ; snd_init이 $20을 쓸 뿐 읽는 곳이 없다.
snd_stop_song_count     = $3156   ; snd_slot_s06_stop_song이 1 늘릴 뿐 읽는 곳이 없다.
snd_request_ring        = $3157   ; 소리 요청 링 16바이트($3157–$3166). 인덱스는 15→0으로 준다. 가득 참 검사가 없다.
snd_free_slot_ring      = $3167   ; 빈 논리 슬롯 번호의 링 16바이트($3167–$3176). 처음에 0–11이 들어 있다.
snd_request_write_idx   = $3177   ; 요청 링 쓰기 인덱스(sound_request가 갱신).
snd_request_read_idx    = $3178   ; 요청 링 읽기 인덱스.
snd_free_slot_write_idx = $3179   ; 빈 슬롯 링 쓰기 인덱스.
snd_free_slot_read_idx  = $317A   ; 빈 슬롯 링 읽기 인덱스.
snd_slot_index          = $317B   ; 이번에 갱신하는 슬롯 번호(11→0).
snd_music_tick          = $317C   ; 1이면 이번 프레임이 음악 틱.
snd_command_byte        = $317D   ; 처리 중인 스트림 명령 바이트. 곡 정지 요청에서는 정지할 번호.
snd_slot_state          = $317E   ; 슬롯 상태[12]. 0 빔, 1 시작, 2 다음 음, 3 울림, 4 릴리스, 5 정지, 6 곡 정지, 7 페이드, 8 효과음 대기.
snd_slot_is_sfx         = $318A   ; [12] 1이면 효과음(매 프레임 갱신, 감쇠 없음). 시작한 뒤에만 1이 된다.
snd_slot_sound_id       = $3196   ; [12] 소리 번호. 효과음 우선순위로도 쓴다(작을수록 우선).
snd_slot_psg_channel    = $31A2   ; [12] PSG 채널. 음악 0–3, 효과음 4.
snd_slot_ptr_lo         = $31AE   ; [12] 스트림 위치 하위. 상태 7에서는 페이드 간격.
snd_slot_ptr_hi         = $31BA   ; [12] 스트림 위치 상위. 상태 7에서는 페이드 카운터.
snd_slot_note           = $31C6   ; [12] 음 번호(잡음 모드에서는 아래 5비트가 잡음 주파수).
snd_slot_length         = $31D2   ; [12] 음의 남은 틱.
snd_slot_gate           = $31DE   ; [12] 릴리스까지 남은 틱.
snd_slot_volume         = $31EA   ; [12] 음표의 음량(위 4비트 왼쪽, 아래 4비트 오른쪽).
snd_slot_instrument     = $31F6   ; [12] 악기(=파형) 번호.
snd_slot_env_level      = $3202   ; [12] 엔벨로프 레벨 0–255. PSG에는 1/8로 쓴다.
snd_slot_env_stage      = $320E   ; [12] 엔벨로프 단계 0 어택, 1 디케이, 2 서스테인, 3 릴리스, 4 끝.
snd_slot_env_attack     = $321A   ; [12] 어택 증가량.
snd_slot_env_decay      = $3226   ; [12] 디케이 감소량.
snd_slot_env_sustain_level= $3232   ; [12] 서스테인 레벨.
snd_slot_env_sustain_rate= $323E   ; [12] 서스테인 중 감소량.
snd_slot_env_release    = $324A   ; [12] 릴리스 감소량.
snd_slot_repeat_count   = $3256   ; [12] $Ax 반복의 남은 횟수.
snd_slot_repeat_ptr_lo  = $3262   ; [12] $Ax 반복 시작 위치 하위.
snd_slot_repeat_ptr_hi  = $326E   ; [12] $Ax 반복 시작 위치 상위.
snd_slot_restart_ptr_lo = $327A   ; [12] $FD가 기억한 위치 하위.
snd_slot_restart_ptr_hi = $3286   ; [12] $FD가 기억한 위치 상위.
snd_slot_noise          = $3292   ; [12] 0이 아니면 잡음 모드.
main_vdc_ar             = $0001   ; 메인 루프(작업)가 고른 VDC 레지스터 번호 사본. 인터럽트가 끝날 때 되돌린다.
irq_vdc_ar              = $0002   ; VBlank 논리가 고른 VDC 레지스터 번호 사본. $04≠0일 때 래스터 인터럽트가 되돌린다.
vblank_busy             = $0004   ; VBlank 논리 실행 중 표시. 0이 아닐 때 다시 VBlank가 오면 그 프레임의 논리를 건너뛴다.
pad_new_accum           = $0007   ; player_read_input이 읽을 때까지 새로 눌린 버튼을 모아 두는 값.
demo_pad_held           = $0008   ; 데모 입력열의 현재 바이트.
demo_pad_prev           = $0009   ; 데모 입력열의 직전 바이트. 상승 엣지 계산용.
pause_allowed           = $000A   ; 0이 아니면 RUN 일시정지 허용. 플레이 중 $FF.
pause_block             = $000B   ; 0이 아니면 일시정지 금지. 마지막 잔기를 잃고 컨티뉴를 기다리는 동안 $FF.
parallax_split_on       = $000C   ; 0이 아니면 화면을 두 번 나눠 위 배경을 느리게 스크롤한다. 3면·5면에서 1.
parallax_split_phase    = $000D   ; 두 분할 중 몇 번째인지 세는 값(bit0).
parallax_split_line_lo  = $000E   ; 두 번째 분할의 RCR 값 하위. 3면 $C8, 5면 $F8(화면 줄 = 값-64).
parallax_split_line_hi  = $000F   ; 두 번째 분할의 RCR 값 상위. 항상 0.
irq_save_22_27          = $0028   ; $28–$2D. VBlank 논리가 메인 루프의 임시 레지스터 $22–$27을 보관하는 자리(6바이트).
draw_dynamic_flag       = $002E   ; 그리기 때 0이면 VRAM 고정 패턴, 1이면 이번 프레임에 전송하는 동적 패턴($2217)을 쓴다.
dyn_sprite_count        = $002F   ; 동적 패턴 요청 수. 짝수 프레임은 0부터, 홀수 프레임은 $30부터 센다.
mpr2_save               = $0033   ; $33–$37. VBlank 논리 동안 보관하는 MPR2–MPR6.
sprite_attr_shift_flag  = $003D   ; 0이 아니면 $47C2 경로로 그려 속성 바이트에서 $3E를 뺀다.
sprite_attr_shift       = $003E   ; 스프라이트 속성 바이트에서 뺄 값(anim8_step_draw_obj_variant_pal에서 4).
intro_picture_ptr_lo    = $003F   ; 면 사이 그림의 메타타일 표 주소 하위. $40이 상위.
intro_picture_ptr_hi    = $0040   ; 면 사이 그림의 메타타일 표 주소 상위.
intro_picture_rows      = $0041   ; 면 사이 그림의 남은 메타타일 행 수.
intro_picture_cols      = $0042   ; 면 사이 그림의 남은 메타타일 열 수.
anim_bank               = $0043   ; 애니·판정 상자를 읽을 때 MPR6에 놓는 뱅크 번호(6–9).
job_write_idx           = $0045   ; 작업 큐 쓰기 인덱스
job_read_idx            = $0046   ; 작업 큐 읽기 인덱스
slot_queue_write        = $0047   ; 빈 슬롯 큐 $30F1의 넣기 인덱스(0–63).
slot_queue_read         = $0048   ; 빈 슬롯 큐 $30F1의 꺼내기 인덱스(0–63).
demo_input_ptr_lo       = $0049   ; 데모 입력열 읽기 위치 하위.
demo_input_ptr_hi       = $004A   ; 데모 입력열 읽기 위치 상위.
level_objects_ptr_lo    = $004B   ; 현재 스테이지의 열별 출현·배치 데이터 주소 하위.
level_objects_ptr_hi    = $004C   ; 현재 스테이지의 열별 출현·배치 데이터 주소 상위.
camera_x_lo             = $004D   ; 카메라 월드 x, 1/16px 단위
camera_x_hi             = $004E   ; 카메라 월드 x, 1/16px 단위 (상위 바이트)
scroll_main_x_lo        = $004F   ; 주 화면 구역의 BXR 하위(카메라 x/16).
scroll_main_x_hi        = $0050   ; 주 화면 구역의 BXR 상위.
scroll_hud_x_lo         = $0051   ; 화면 위 48줄(HUD) 구역의 BXR 하위. 타이틀 인트로에서만 움직인다.
scroll_hud_x_hi         = $0052   ; HUD 구역의 BXR 상위.
stage_map_ptr_lo        = $0053   ; 현재 스테이지 지도 시작 주소 하위(뱅크 $4F).
stage_map_ptr_hi        = $0054   ; 현재 스테이지 지도 시작 주소 상위.
scroll_parallax_x_lo    = $0055   ; 시차 배경 구역의 BXR 하위. ((카메라 x/16)+$80)을 5면은 1/4, 나머지는 1/8로 줄인 값에 $0F80을 더한 것.
scroll_parallax_x_hi    = $0056   ; 시차 배경 구역의 BXR 상위.
pad_held                = $005D   ; 누르고 있는 버튼. $01 I, $02 II, $04 Select, $08 Run, $10 위, $20 오른쪽, $40 아래, $80 왼쪽
pad_prev                = $0062   ; $62–$66. 포트별 직전 프레임의 누름 값. $5D–$61이 현재, $67–$6B가 새로 눌림.
pad_pressed             = $0067   ; 새로 눌린 버튼
soft_reset_port_mask    = $006C   ; SELECT+RUN 리셋을 받는 포트 비트맵. 리셋 때 1(1P만).
snd_pcm_ptr_lo          = $006E   ; 재생 중인 PCM 위치 하위(뱅크 $09–$0A가 $4000–$7FFF에 있을 때의 주소).
snd_pcm_ptr_hi          = $006F   ; 재생 중인 PCM 위치 상위.

; 객체별 필드 용도. 필드는 객체 63개 분량의 배열이고, 같은 칸을 객체마다 다른 뜻으로 쓴다.
; obj_var_29CE ($29CE): $02,$D0/$D1,$F2/$F3: 대기 카운터. $F3에서는 $2A0D와 함께 쓰는 상위 카운터.
; obj_var_29CE ($29CE): $A2: 죽거나 떨어진 순간의 player_public_flags(bit2로 애니 선택).
; obj_var_29CE ($29CE): 객체별 용도: $ED/$EE=256프레임 반복 수, $A2=맞은 순간의 플레이어 공개 플래그.
; obj_param0 ($2A0D): $62/$63: 스크립트 읽기 위치 하위($2A4C 상위). $AE/$AF: 재생 간격. $D1: 남은 페이드 단계.
; $F3: 대기 카운터.
; obj_param0 ($2A0D): $65/$68=출현 방향($0E 왼쪽, $F2 오른쪽), $67=무적 남은 프레임, $58–$5B=bit0 시작 신호·bit7
; 내려옴, $F5=문이 닫힐 때까지 프레임.
; obj_param1 ($2A4C): $62/$63: 스크립트 읽기 위치 상위. $AE/$AF: 한 번에 회복하는 양.
; obj_param1 ($2A4C): $69=열 레코드의 졸개 종류, $F5=쓰러진 뒤 유지 프레임(80).
; obj_dir_flags ($2A8B): $99 변종1/$86: bit0=1이면 다이너마이트를 던지지 않고 떨어뜨림
; obj_dir_flags ($2A8B): $A0–$A3: 방향 필드에 부호 있는 속도 값을 그대로 저장(bit7=왼쪽은 같음).
; obj_param2 ($2ACA): $0C/$0D: 64프레임 대기 카운터. $8C: 구역 길이(지도 열 수, 1열=32픽셀).
; obj_param2 ($2ACA): $9B: 이동 시작 때 $FF를 쓴다. 이 구간에서 읽는 곳은 없음, 용도 미확정.
; obj_param2 ($2ACA): 배치 인자. $8E: 부모의 값이 0이 아니면 탄의 시작 위치가 앞 48px, 위 16px. $CE: 구역 폭(32px
; 단위).
; obj_param2 ($2ACA): 배치 인자. $BF: 발판 위 대기 타이머(256프레임). $C1: 0이면 앞에서, 아니면 지나친 뒤
; 뛰어내림. $9F: $10으로 덮어씀.
; obj_param2 ($2ACA): 배치 레코드 4번째 바이트. 목표 객체에서는 발동 거리(px).
; obj_anim_speed ($2C83): 슬롯 0의 obj_anim_speed 자리. 항상 도는 프레임 카운터로 쓰며 $62/$63의 시각과 플레이어
; 깜빡임(bit0)에 쓰인다.
; obj_anim_count ($2CC2): 슬롯 0: $2C83에서 0→1로 바뀐 비트. 이 용도로 읽는 코드는 찾지 못했다.
; obj_state ($2D01): $62/$63: 다음에 동작할 프레임 번호. $A7: 남은 120프레임 카운터. $8D/$A5: 상태 번호.
; obj_state ($2D01): $A0: bit7=이미 한 번 도망 판정을 했음. 그 밖은 상태 번호.
; obj_hit_latch ($2D40): $62/$63: 동작 간격(프레임).
; obj_hit_latch ($2D40): 플레이어=상태 플래그 사본(플래그 변화 감지용). $65=출현 수, $F7/$FA/$79–$7C/$ED/$EE=남은
; 프레임.
; obj_gravity ($2D7F): $62: 토글 횟수. $63: BAT 주소 하위.
; obj_gravity ($2D7F): $A1: 붙잡은 순번(1부터, 플레이어와의 간격). $B1: 변종 0–3. $BD: 걸어 나온 것 0, $BC에서 온
; 것 4.
; obj_timer ($2DBE): $63: BAT 주소 상위.
; obj_timer ($2DBE): $61=무장 적 순환 번호, 플레이어 $28·$2B·$38–$3D·$41·$4E·$4F=프레임 타이머, $DF=타이머.
; obj_anim_ptr_lo ($2DFD): $63: 글자 속성.
; obj_vel_y_frac ($2EBA): 플레이어 $3A에서는 컨티뉴 화면 종료 신호(0이 아니면 끝).
; obj_hp ($2EF9): $8D: 구역 왼쪽 끝 x 하위($2F38 상위). $A5: 묶음의 남은 프레임. $AF: 재생까지 남은 프레임.
; obj_hp ($2EF9): $93: 받치는 보스의 x 하위.
; $9B: 행동 타이머(120/30/180/240프레임), 상태 6·7·8에서만 감소.
; obj_hp ($2EF9): $99: 체력이 아니라 플래그. 변종0 bit4=투척 요청, bit5=구슬 비행 중, bit6=맞아서 구슬 분리. 상태
; 24 bit0/bit1=연타 단계, 상태 10 bit0=정점 지남, 상태 8 bit0=투척 완료. $87: 도화선 타이머(180)
; obj_hp ($2EF9): $B1, $BD: HP(4). $8B, $CF: 구역 왼쪽 경계 x 하위. $C7: bit0=플레이어 16px 안을 지났음.
; obj_hp ($2EF9): $BF/$B9: HP 4. $91: s15 피하기 45, s21 눕기 90, s23 깜박임 128 타이머, s24 뿌리치기 6, s25 타격
; 4. $9D/$9F: 구역 왼쪽 x 하위. $C5: s01 60, s03 4. $C1: bit7=플레이어를 한 번 지나침.
; obj_var_2F38 ($2F38): $93: 받치는 보스의 x 상위.
; $9B: bit1=이동 상태의 첫 동작(64프레임)이 끝남.
; obj_var_2F38 ($2F38): $99: 상태 32 대기, 피격 경직(16/24/32), 점멸(128) 타이머
; obj_var_2F38 ($2F38): $B1: bit5 마지막 타격 끝, bit6 후퇴 시간 끝, bit7 공격 거리 밖으로 나감.
; $BD: 대기·후퇴 타이머. $8B, $CF: 구역 왼쪽 경계 x 상위. $C7: 잔해 표시 타이머 30.
; obj_var_2F38 ($2F38): $91: bit1 2단 공격 예약, bit2 공격 판정 끝남, bit4 2단째 타격, bit5 붙잡기 뒤(재붙잡기
; 금지). $B9: bit4 보스 호출함, bit6 40px 이상 벌어짐, bit7 후퇴 16프레임 지남. $BF: 남은 연타 수. $9D/$9F: 구역
; 왼쪽 x 상위. $C1: 왼쪽 한계 하위. $C5: bit7 오르기 끝.
; obj_var_2F77 ($2F77): $8D: 구역 오른쪽 끝 x 하위($2FB6 상위).
; obj_var_2F77 ($2F77): $9B: 경직(32)·격파 깜박임(128) 카운터.
; obj_var_2F77 ($2F77): $99: 접근전에서는 돌진까지, 변종1 투척 단계에서는 다음 투척까지 남은 프레임
; obj_var_2F77 ($2F77): $B1: 대기(6)·후퇴(16)·경직(16) 타이머. $BD: 발 수 묶음의 셔플 상태 하위. $8B, $CF: 구역
; 오른쪽 경계 x 하위.
; obj_var_2F77 ($2F77): $B9: 준비·경직·후퇴 타이머. $BF: 연타 수 가방 하위. $91: 2단 공격 가방 하위. $9D/$9F: 구역
; 오른쪽 x 하위. $C1: 왼쪽 한계 상위.
; obj_var_2FB6 ($2FB6): $93: 변종0의 보고(거리/4, bit7=보스가 플레이어 왼쪽).
; $9B: 회피 표 셔플 비트맵 하위.
; obj_var_2FB6 ($2FB6): $99: 막기 난수(10칸) 비트맵 하위. 상위는 $2FF5
; obj_var_2FB6 ($2FB6): $B1: 공격 횟수 묶음의 셔플 상태 하위. $BD: 발 수 묶음의 셔플 상태 상위. $8B, $CF: 구역
; 오른쪽 경계 x 상위.
; obj_var_2FB6 ($2FB6): $B9: 연타 수 가방 하위. $BF: 연타 수 가방 상위. $91: 2단 공격 가방 상위. $9D/$9F: 구역
; 오른쪽 x 상위.
; obj_var_2FF5 ($2FF5): $93: 변종1의 보고(형식은 $2FB6과 같음).
; $96: 남은 날아차기 횟수(3부터).
; $9B: 회피 표 셔플 비트맵 상위.
; obj_var_2FF5 ($2FF5): $99: 막기 난수 비트맵 상위
; obj_var_2FF5 ($2FF5): $B1: 공격 횟수 묶음의 셔플 상태 상위. $BD: 이번에 남은 발 수. $CF: bit7=자기 오토바이가
; 살아 있음.
; obj_var_2FF5 ($2FF5): $B9: 연타 수 가방 상위. $BF: 애니 가방 하위. $9D: bit7=인자≠0 구역. $9F: 생성 간격
; 30프레임.
; obj_counter_limit ($3034): $93: 상태 2 대기 프레임.
; $96: 등장 30, 킥 준비 8, 경직 16, 깜박임 128, 동료 위 대기 60프레임 카운터.
; obj_counter_limit ($3034): $99 변종0: 구슬 회전축 dx(px, 방향 적용됨)
; obj_counter_limit ($3034): $B1: 변종 0, 1, 3은 애니 선택 묶음의 셔플 상태 하위, 변종 2는 남은 찌르기 횟수. $BD:
; 남은 사격 횟수(3 또는 1).
; obj_var_3073 ($3073): $93: 명령(상위 니블 변종0, 하위 변종1; 0 자세, 1 날아차기, 2 뛰어넘기, 3 동료 위로, 4
; 받침).
; $96: bit0 킥 판정 종료, bit1 변종1이 신호 받음, bit4 높은 도약(4)/드롭킥 적중 뒤(7), bit5 동료 위로 도약, bit6
; 뒤로 회전 중간 효과음 냄.
; obj_var_3073 ($3073): $99 변종0: 구슬 회전축 dy(px). $85: 나간 비행 프레임 수
; obj_var_3073 ($3073): $A0/$A1: 남은 몸부림 횟수(4). $B1: 애니 선택 묶음의 셔플 상태 상위. $BD: bit7 발사함, bit6
; 발 수 소진, bit5 평생 10발에 도달.
; obj_var_3073 ($3073): $91: 다음 돌진까지 타이머. $BF: bit0 매복형, bit1 도약 동작 끝, bit6 후퇴 16프레임 지남,
; bit7 40px 이상 벌어짐. $B9: 애니 가방 상위. $9D: 75프레임 간격. $9F: 칸 0–7 점유 비트맵.
; obj_var_3073 ($3073): 객체별 용도: $61=마지막 중심 열, $65=플레이어의 이전 열, $A1=탈출까지 남은 입력 수(4),
; $69→적 전환 때 0.
; obj_var_30B2 ($30B2): $93: 협동 플래그. bit0 변종1 생존, bit1 변종0 생존, bit2 변종1 준비, bit3 변종0 준비, bit4
; 집합 요청, bit5 신호(등장 개시·동료 위 공격), bit7 전멸.
; $96: 공중회전 그림의 속도(2에서 시작해 한 바퀴마다 +2).
; obj_var_30B2 ($30B2): $99 변종1: 던진 다이너마이트 수(최대 19). $85: 회전 위상
; obj_var_30B2 ($30B2): $B1: 남은 연속 공격 횟수(변종 0, 1, 3). $BD: 지금까지 쏜 총 발 수.
; obj_var_30B2 ($30B2): $91: 곤봉 적과의 신호. bit0 생성됨, bit1 보스 전진, bit2 짝 준비, bit3 짝이 공격했거나
; 사라짐, bit4 변종0 사라짐, bit5 변종1 사라짐. $BF: 대기·경직 타이머. $B9: 남은 연타 수. $9D: 남은 생성 수. $9F:
; 칸 8–15 점유 비트맵.
; obj_var_30B2 ($30B2): 객체별 용도: $65=다음 출현까지 남은 프레임.
