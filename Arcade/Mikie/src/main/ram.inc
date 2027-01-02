* 하드웨어 레지스터와 RAM 변수

IO_COIN1                EQU    $2000
IO_COIN2                EQU    $2001
IO_SOUNDON              EQU    $2002
IO_END                  EQU    $2003
IO_FLIP                 EQU    $2006
IO_IRQ_ENABLE           EQU    $2007
IO_WATCHDOG             EQU    $2100
IO_PALBANK              EQU    $2200
IO_2300                 EQU    $2300
IO_SYSTEM               EQU    $2400
IO_SOUNDLATCH           EQU    $2400
IO_P1                   EQU    $2401
IO_P2                   EQU    $2402
IO_DSW3                 EQU    $2403
IO_DSW1                 EQU    $2500
IO_DSW2                 EQU    $2501
SPRITERAM               EQU    $2800
draw_list               EQU    $2890   ; 그리기 정렬 목록: 3바이트 항목(Y좌표, 객체 포인터)
draw_list_ptr           EQU    $2891   ; draw_list 첫 항목의 객체 포인터 자리
pickup_match            EQU    $28C0   ; 방금 얻은 물건이 지정 위치와 맞았으면 1 ($9E54). 글자를 다른 색($DD)으로 쓴다
bonus_hearts            EQU    $28C1   ; 보너스 표시와 겹친 하트를 주운 횟수 (전부면 $8EA2에서 따로 처리)
heart_vram_ofs          EQU    $28C2   ; 방금 얻은 하트의 화면 위치 (VRAM 시작에서의 거리, 16비트)
clear_bonus_tick        EQU    $28C4   ; 물건을 다 모은 뒤 4프레임마다 오르는 보너스 카운터. $1E = 끝남
door_left               EQU    $28C5   ; 이번 순회에서 아직 검사하지 않은 문의 수 + 1
letter_vram             EQU    $28C6   ; 하트 표시판에서 다음 글자를 쓸 VRAM 주소
letter_started          EQU    $28C8   ; 0이면 화면 위 글자 쓰기 위치를 새로 정한다
door_list_ptr           EQU    $28C9   ; 문 목록에서 다음에 볼 자리
door_list_ptr_lo        EQU    $28CA
arrow_phase             EQU    $28CB   ; 복도의 네 칸 점멸 표시에서 지금 켜진 칸 (0-3)
fly_step                EQU    $28CC   ; 하트가 날아가기 전 준비 단계 (0-2), heart_fly_tbl의 색인
letter_x                EQU    $28CD   ; 날아가는 하트의 목표 X좌표, 글자마다 +8
unused_28CE             EQU    $28CE   ; 방을 그릴 때 0으로 지우기만 하고 읽는 곳이 없다
heart_x                 EQU    $28CF   ; 방금 주운 하트의 X좌표
heart_y                 EQU    $28D0   ; 방금 주운 하트의 Y좌표
heart_fly               EQU    $28D1   ; 1 = 하트를 글자 칸으로 날려 보내라는 요청
trap_x                  EQU    $28D2   ; 문에서 나온 것에 맞는 범위의 중심 X
trap_y                  EQU    $28D3   ; 문에서 나온 것에 맞는 범위의 중심 Y
door_bonus_done         EQU    $28D4   ; 이번 복도에서 5000점 문 사건이 끝났으면 1
door_dice               EQU    $28D5   ; 매 프레임 0-5를 도는 카운터. 문 뒤에 무엇이 있을지 정하는 난수 대신 쓴다
clear_snd_done          EQU    $28D6   ; 물건을 다 모은 효과음을 이미 냈으면 0이 아님
heart_bonus_done        EQU    $28D7   ; 하트 완성 연출이 끝나면 0이 아님 (출구 점멸 허용)
intro_bonus_cnt         EQU    $28D8   ; 다음 방 시작 때 100점씩 더한 횟수, $1E = 끝
trap_side               EQU    $28D9   ; 나쁜 문 사건마다 +1. 4로 나누어떨어질 때만 반대쪽 모습
item_taken              EQU    $28DB   ; 방 안의 물건 8개 획득 표시, 8바이트
item_taken_2            EQU    $28DD   ; item_taken($28DB부터 8바이트)의 3-4번째
item_taken_4            EQU    $28DF   ; item_taken의 5-6번째
item_taken_6            EQU    $28E1   ; item_taken의 7-8번째
heart_done_7            EQU    $28E2   ; 방 5 첫 회의 물건 속 하트를 주웠으면 1 ($28DB 배열의 8번째)
items_placed            EQU    $28E3   ; 방 안의 물건 타일을 이미 놓았으면 1
letter_ptr              EQU    $28E4   ; 표시판에 쓸 다음 글자 데이터 포인터
letter_req              EQU    $28E6   ; 날아간 하트가 표시판에 닿으면 1 (글자 하나 쓰기 요청)
empty_sign_timer        EQU    $28E7   ; 물건이 떨어진 자리 표시 스프라이트의 시간, $80이면 지움
hall_items_placed       EQU    $28E8   ; 복도(방 1, 3)의 물건을 이미 놓았으면 0이 아님
door_item_got           EQU    $28E9   ; 문 뒤 물건의 점수를 이미 주었으면 1
car_state               EQU    $28EA   ; 방 7 연출의 빨간 자동차: 0 없음, 1 들어오는 중, 2 서 있음 또는 떠나는 중
trap_delay              EQU    $28EB   ; 문 $15의 나쁜 사건을 몇 프레임 늦추는 카운터
dp_vars                 EQU    $2900   ; DP 변수 영역의 시작 ($2900). 리셋 때 여기부터 지운다
main_state              EQU    $2902   ; IRQ 단계 번호: 0 초기화, 1 대기/데모, 2 게임, 3 테스트 모드
attract_state           EQU    $2905   ; 대기 화면 단계 (main_state = 1)
wait_timer              EQU    $2906   ; 단계 전환 대기 카운터
blink_timer             EQU    $2907
game_state              EQU    $2908   ; 세부 단계 (main_state별 표의 색인)
test_dsw2               EQU    $2909   ; 테스트 모드: 이번에 읽은 DSW2 반전값
sub_state               EQU    $290B   ; game_state 안의 단계
test_page               EQU    $290D   ; 테스트 모드 화면 번호: 0 입력, 1 코인 카운터 1, 2 코인 카운터 2, 3 DIP 스위치
sub_state2              EQU    $290E   ; sub_state 안의 단계
task_wr                 EQU    $2912   ; 작업 큐 쓰기 포인터
task_rd                 EQU    $2914   ; 작업 큐 읽기 포인터
sndq_wr                 EQU    $2916   ; 사운드 큐 쓰기 포인터
sndq_rd                 EQU    $2918   ; 사운드 큐 읽기 포인터
cur_player              EQU    $291E   ; 0 = 1P, 1 = 2P
two_players             EQU    $291F   ; 0이 아니면 2인용
game_active             EQU    $2920   ; 크레딧을 넣고 하는 게임이면 1 (데모는 0)
frame_count             EQU    $2921   ; 16비트, IRQ마다 +1
frame_lo                EQU    $2922   ; frame_count 하위 바이트
credits                 EQU    $2923
credits_old             EQU    $2924
coin1_rec               EQU    $2925   ; 코인 1 기록 5바이트: 미처리 펄스 수, 투입 수, 카운터 시간, 필요 코인 수, 지급 크레딧
coin1_need              EQU    $2928   ; coin1_rec+3: 필요 코인 수. 다음 바이트($2929)가 지급 크레딧
coin2_rec               EQU    $292A   ; 코인 2 기록 5바이트 (coin1_rec과 같은 형식)
coin2_need              EQU    $292D   ; coin2_rec+3: 필요 코인 수. 다음 바이트($292E)가 지급 크레딧
dsw1                    EQU    $292F   ; IO_DSW1 반전값
dsw2                    EQU    $2930   ; IO_DSW2 반전값
in_system               EQU    $2931   ; IO_SYSTEM 반전값 (1 = 눌림)
in_p1                   EQU    $2932   ; IO_P1 반전값
in_p2                   EQU    $2933   ; IO_P2 반전값
in_system_old           EQU    $2934
in_p1_old               EQU    $2935
in_p2_old               EQU    $2936
in_system_old2          EQU    $2937
in_system_old3          EQU    $2938
pad                     EQU    $2939   ; 현재 플레이어 입력 (비트 0-5 = 왼쪽, 오른쪽, 위, 아래, 버튼1, 버튼2)
pad_old                 EQU    $293A   ; 직전 프레임의 pad
demo_timer              EQU    $293B   ; 데모 입력 한 항목의 남은 시간
demo_ptr                EQU    $293C   ; 데모 입력 데이터 포인터
lives_setting           EQU    $293F   ; DIP 스위치 잔기 수
free_play               EQU    $2940   ; 1 = 무료 플레이
demo_sound              EQU    $2941   ; 0이 아니면 데모 중에도 소리
cocktail_mode           EQU    $2942   ; 1 = 테이블형(2P 차례에 화면을 뒤집고 P2 입력을 쓴다), 0 = 업라이트
difficulty              EQU    $2943   ; DIP 스위치 난이도 (라운드 난이도 초기값)
bonus_repeat            EQU    $2944   ; 0이 아니면 보너스 잔기를 되풀이해 준다 (DIP 스위치 표에서)
extend_step             EQU    $2945   ; 반복 보너스 간격(점수 상위 BCD 2바이트)
bonus_step_lo           EQU    $2946   ; 다음 보너스 점수까지의 간격, BCD 하위 바이트 (상위는 $2945)
extend_step_lo          EQU    $2947   ; 보너스 간격의 셋째 바이트 (저장만 하고 읽는 곳은 못 찾음)
extend_first            EQU    $2948   ; 첫 보너스 점수(점수 상위 BCD 2바이트)
extend_first_lo         EQU    $294A   ; 첫 보너스 점수의 셋째 바이트 (직접 읽는 곳은 없고 $66FE의 3바이트 복사로만 쓰임)
tmp_50                  EQU    $2950   ; 임시 변수
tmp_51                  EQU    $2951   ; 임시 변수
tmp_52                  EQU    $2952   ; 임시 변수
tmp_53                  EQU    $2953   ; 임시 변수
tmp_54                  EQU    $2954   ; 임시 변수 (속도 계산에서는 부호: $80 = 더하기, 0 = 빼기)
tmp_55                  EQU    $2955   ; 임시 변수
want_dir_h              EQU    $2956   ; 목표 쪽 가로 방향(0 오른쪽, 2 왼쪽). 복도 AI에서는 가상 목표의 Y, 그 밖에서는 임시 변수
want_dir_v              EQU    $2957   ; 목표 쪽 세로 방향(1 아래, 3 위). 다른 루틴에서는 임시 변수
cost_a                  EQU    $2958   ; 우회 거리 비교용 임시 변수
cost_b                  EQU    $2959   ; 우회 거리 비교용 임시 변수
chase_x                 EQU    $295A   ; 적이 가려는 목표 X
chase_y                 EQU    $295B   ; 적이 가려는 목표 Y
probe_x                 EQU    $295C   ; 벽/장애물 검사 지점 X
probe_y                 EQU    $295D   ; 검사 지점 Y
knock_anim              EQU    $295F   ; 적이 쓰러질 때 쓸 애니메이션 번호 (4 = 문에 밀려 날아가거나 부딪힘, 5 = 방 4, 6 = 방 5)
text_color              EQU    $2960   ; 메시지 출력 색 속성
num_color               EQU    $2961   ; 숫자 출력 색 속성
msg_save_ptr            EQU    $2964   ; 메시지 번호에 비트 6이 서 있을 때 저장하는 글자 포인터 (읽는 곳 없음)
msg_save_vram           EQU    $2966   ; 위와 함께 저장하는 화면 위치 (읽는 곳 없음)
msg_save_flag           EQU    $2969   ; 위 두 값을 저장하면 1 (읽는 곳 없음)
task_busy               EQU    $296A   ; 화면 지우기 작업이 끝날 때까지 0이 아님
show_2p_score           EQU    $296B   ; 마지막 게임이 2인용이었으면 0이 아님: 대기 화면에도 2P 점수를 표시
draw_cnt1               EQU    $296C   ; 화면 작업용 반복 횟수. 임시 BCD 숫자 4바이트의 시작으로도 쓴다
draw_cnt2               EQU    $296D   ; 화면 작업용 두 번째 반복 횟수
draw_attr_l             EQU    $296E   ; 방 그리기: 왼쪽 절반의 색 속성
draw_attr_r             EQU    $296F   ; 방 그리기: 오른쪽(거울상) 절반의 색 속성
player_state            EQU    $2970   ; 현재 플레이어 상태 블록($38바이트)의 시작 = 남은 잔기
stage                   EQU    $2971   ; 현재 방(스테이지) 번호, 표 색인
entry_pos               EQU    $2972   ; 방에 들어온 문의 위치 번호, 하위 4비트가 $D641 표의 색인
round_level             EQU    $2973   ; 난이도 단계(최대 $1F)
chase_level             EQU    $2974   ; 지금 적용 중인 난이도. 방에 들어올 때 round_level에서 시작해 시간이 지나면 오른다(최대 $1F)
bonus_given             EQU    $2975   ; 보너스 잔기를 한 번이라도 받았으면 1
next_bonus              EQU    $2976   ; 다음 보너스 점수, 점수 상위 2바이트와 비교 (BCD)
next_bonus_lo           EQU    $2977   ; next_bonus의 하위 바이트
score                   EQU    $297C   ; 현재 플레이어 점수, BCD 4바이트
score_lo                EQU    $297E   ; score의 하위 2바이트
score_end               EQU    $2980   ; score 바로 뒤. 점수 더하기는 여기서부터 거꾸로 읽는다
retry_flag              EQU    $2982   ; 1 = 이 방을 이미 시작했다. 다시 배치할 때 START 표시와 일부 초기화를 생략
loops_done              EQU    $2983   ; 마친 바퀴 수. 화면의 STEP = 이 값 + 1. 방 7(엔딩)이 끝날 때만 늘어난다($6959)
obj11_joined            EQU    $2984   ; 0이 아니면 obj11을 주인공과 함께 배치한다 ($98AD에서 +1)
stage_ready             EQU    $2985
enter_step              EQU    $2986   ; 적이 문에서 나오는 연출 단계 (0 = 평상시)
entry_x                 EQU    $2987   ; 다음 방에서 주인공이 나타날 X. $2988 = Y
entry_y                 EQU    $2988   ; 방에 들어올 때의 세로 위치 (복도 추격자를 세울 때 사용)
chase_delay             EQU    $2989   ; 이전 방의 추적자가 문으로 따라 들어올 때까지 남은 프레임. 0이 되면 등장 단계가 시작된다
entry_zone              EQU    $298A   ; 복도(방 1, 3)에 들어설 때의 구간 번호(0, 5, 6). 추적자의 +2에 들어간다
entry_door_no           EQU    $298C   ; 방에 들어올 때 쓴 문 번호 (1부터, $3120의 8바이트 항목 번호)
visits_room0            EQU    $298D   ; 방 0에 들어온 횟수. $298E = 방 4, $298F = 방 5, $2990 = 방 2. 1이면 물건을 모으는 단계
visits_stage4           EQU    $298E   ; 이번 라운드에 방 4에 들어온 횟수 (1 = 첫 방문, 하트 있음)
visits_room5            EQU    $298F   ; 방 5에 들어온 횟수 ($2990 = 방 2)
visits_stage2           EQU    $2990   ; 이번 라운드에 방 2에 들어온 횟수
secret_flags            EQU    $2991   ; 방별 숨은 보너스를 이미 얻었는지: 비트 2 = 방 0, 3 = 방 5, 4 = 방 2, 5 = 방 4, 6 = duo_step 장면
items_hall1             EQU    $2993   ; 방 1의 물건 3개를 주웠는지 (3바이트)
items_hall1_c           EQU    $2995   ; 복도 물건 획득 표시 6바이트($2993-$2998) 중 셋째. $2993부터 방 1, $2996부터 방 3
items_hall3             EQU    $2996   ; 방 3의 물건 3개를 주웠는지 (3바이트)
items_hall3_b           EQU    $2997   ; 복도 물건 획득 표시 중 다섯째 (방 3의 둘째)
door_item_done3         EQU    $2999   ; 방 3의 문($12) 뒤 물건이 끝났으면 1
door_item_done1         EQU    $299A   ; 방 1의 문($0A) 뒤 물건이 끝났으면 1
intro_panel             EQU    $299B   ; 방 시작 안내판: 0 안 그림, 1 그려져 있음, 2 지웠음
player_caught           EQU    $29B2   ; 1 = 주인공이 적이나 던진 물건에 맞음
zone_ptr                EQU    $29B4   ; 스테이지별 영역 표 포인터 ($F158 표에서)
zone_func               EQU    $29B6   ; 스테이지별 영역 검사 루틴 주소 ($F1F3 표에서)
blk_width               EQU    $29D8   ; 블록 그리기: 한 글자 열에 쓰는 칸 수
blk_columns             EQU    $29D9   ; 블록 그리기: 남은 글자 열 수
blk_skip                EQU    $29DA   ; 블록 그리기: 다음 열로 가는 증분 2바이트 (왼쪽, 오른쪽)
snd_seq_left            EQU    $29E0   ; 연속 사운드 명령의 남은 바이트 수
snd_seq_ptr             EQU    $29E1   ; 연속 사운드 명령 데이터 포인터
hiscore                 EQU    $29F0   ; 최고 점수, BCD 4바이트
hiscore_lo              EQU    $29F2   ; hiscore의 하위 2바이트
msg_score_ram           EQU    $29F8   ; RAM에 만들어 쓰는 점수 메시지 ($D33F의 0번)
draw_flip               EQU    $29FA   ; 스프라이트 좌표 변환 방식 (0 = X, Y 모두 뒤집기)
ranking                 EQU    $2A00   ; 순위표 5항목 x 9바이트 (이름 3, 0, 마친 바퀴 수, 점수 4)
rank_score1             EQU    $2A05   ; 순위표 1위 항목의 점수 (ranking+5)
rank_entry5             EQU    $2A24   ; 순위표 5위 항목의 시작. 항목을 밀어 내릴 때 원본의 끝
task_queue              EQU    $2A40   ; 작업 큐 $40바이트, 2바이트 항목(번호, 인자), $FFFF = 빈 칸
snd_queue               EQU    $2A80   ; 사운드 명령 큐 $40바이트
other_player            EQU    $2AC0   ; 다른 플레이어의 상태 블록 $38바이트
other_level             EQU    $2AC3   ; 다른 플레이어의 round_level, 다음 바이트는 chase_level
other_next_extend       EQU    $2AC6   ; 다른 플레이어의 다음 보너스 점수 (앞 바이트 $2AC5 = 보너스 받음 표시)
other_score             EQU    $2ACC   ; 다른 플레이어의 점수, BCD 4바이트
other_rest              EQU    $2AD0   ; 다른 플레이어 상태 블록에서 점수 다음 부분
other_visits0           EQU    $2ADD   ; 다른 플레이어의 visits_room0
other_visits5           EQU    $2ADF   ; 다른 플레이어의 visits_room5
other_end               EQU    $2AF8   ; 다른 플레이어 상태 블록의 끝 바로 뒤
obj_work                EQU    $2B00   ; 객체 작업 영역의 시작. clear_objects가 $2B00-$31EF를 지운다
item_stock0             EQU    $2B0D   ; 방 4, 5의 던질 물건 자리 0에 남은 개수 (처음 3)
item_stock1             EQU    $2B0E   ; 물건 자리 1의 남은 개수
item_stock2             EQU    $2B0F   ; 물건 자리 2의 남은 개수
aim_dist                EQU    $2B10   ; 조준 후보까지의 거리(가로+세로), 16비트 x 최대 4
aim_obj                 EQU    $2B1A   ; 조준 후보의 객체 주소+$28, 16비트 x 최대 4
aim_work                EQU    $2B24   ; aim_dist의 사본, 최솟값을 찾을 때 순서가 바뀐다
open_timer              EQU    $2BF0   ; 오프닝 장면의 프레임 수. 게임 중에는 다른 카운터로 쓴다($9385)
open_timer2             EQU    $2BF1   ; 오프닝 장면의 두 번째 카운터
open_repeat             EQU    $2BF2   ; 오프닝 장면의 되풀이 횟수
duo_step                EQU    $2BF8   ; 주인공 상태 2 장면의 단계 (0-6). 상태 2로 만드는 코드는 찾지 못함
duo_step_time           EQU    $2BF9   ; duo_step 단계별 프레임 수
secret_near             EQU    $2BFA   ; 방 4의 숨은 보너스 자리 앞에 서 있으면 1 (효과음 중복 방지)
tile_d7_hits            EQU    $2BFF   ; 타일 $D7인 상대를 박치기한 횟수, 방 5의 숨은 보너스 조건
obj0_on                 EQU    $2C00   ; 주인공 객체의 시작
obj0_state              EQU    $2C01   ; 주인공 동작 번호 ($D9A9 표): 0 걷기, 4 박치기, 5 문 통과, 6 붙잡혀 넘어짐, 7 던지기
obj0_x                  EQU    $2C04   ; 주인공 X
obj0_y                  EQU    $2C06   ; 주인공 Y
obj0_tile               EQU    $2C08   ; 주인공 첫 스프라이트 타일
obj0_dir                EQU    $2C0D   ; 주인공 방향: 0 오른쪽, 1 아래, 2 왼쪽, 3 위
obj0_ix                 EQU    $2C10   ; 주인공 기준 주소(obj0 + $10). X나 Y에 넣고 -$10..+$27로 접근한다
obj0_flags              EQU    $2C12   ; 비트 0 충돌 무시, 비트 1 이동함, 비트 6 물건을 들고 있음
obj0_hitter             EQU    $2C16   ; 주인공을 때린 객체의 주소
end_step                EQU    $2C20   ; 방 7에서는 연출 단계(end_step_tbl의 색인). 방 0에서는 주인공 자리의 X좌표로 쓰인다($C84F에서 학생의 자리와 맞바꿈)
end_timer               EQU    $2C21   ; 방 7에서는 연출 대기 프레임. 방 0에서는 주인공 자리의 Y좌표
obj0_speed              EQU    $2C27   ; 주인공의 +$27: 비트 0-3 속도 번호($D9CF 표), 비트 5-7 애니메이션 표 번호($D9BB 표)
obj0_on2                EQU    $2C28   ; 주인공 두 번째 스프라이트 묶음의 시작
scene_on                EQU    $2C29   ; 방 7 연출이 시작되면 1. obj13을 두 번 애니메이션하지 않게 막는다
obj0_x2                 EQU    $2C2C   ; 주인공 두 번째 스프라이트 X
obj0_y2                 EQU    $2C2E   ; 주인공 두 번째 스프라이트의 Y
obj0_tile2              EQU    $2C30   ; 주인공 두 번째 스프라이트 타일
obj1_on                 EQU    $2C38   ; obj1 사용 중. 방마다 주된 추적자, 방 7에서는 탈것
obj1_dir                EQU    $2C45   ; obj1의 방향
obj1_ix                 EQU    $2C48   ; 첫째 추적자 객체의 색인 기준(시작 + $10)
car_ready               EQU    $2C4B   ; 탈것 스프라이트 초기화를 마쳤으면 1 (obj1 + $13)
car_shake_time          EQU    $2C4C   ; 태운 뒤 떨리는 시간. $90이 되면 출발한다
car_shake_step          EQU    $2C4D   ; 떨림 한 주기(8프레임) 안의 위치
obj1_frozen             EQU    $2C51   ; 0이 아니면 obj1의 이동 처리를 멈춘다
obj1_flung              EQU    $2C56   ; obj1이 문에 밀려 벽에 부딪힌 뒤 멈춰 있는 동안 1
obj1_on2                EQU    $2C60   ; obj1의 두 번째 스프라이트 묶음 (조준 후보)
obj2_on                 EQU    $2C70   ; 객체 2 사용 중 (교실에서는 학생 9명 obj2-obj10의 첫 번째)
obj2_x                  EQU    $2C74
obj2_y                  EQU    $2C76
obj2_tile               EQU    $2C78
obj2_ix                 EQU    $2C80   ; obj2의 +$10. 방 4, 5에서는 obj2-obj4가 손에 든/던진 물건이다
obj2_bumped             EQU    $2C93   ; 학생(obj2부터 $38 간격)의 +$23: 한 번 밀려나서 당분간 다시 밀 수 없음
obj2_on2                EQU    $2C98
obj2_x2                 EQU    $2C9C
obj2_y2                 EQU    $2C9E
obj2_tile2              EQU    $2CA0
obj3_on                 EQU    $2CA8
obj3_ix                 EQU    $2CB8   ; obj3 + $10. 복도에서는 날아가는 물건, 방 2에서는 춤추는 무리의 첫 번째
obj4_on                 EQU    $2CE0   ; 복도에서는 5000점 문 사건의 인물
obj4_x                  EQU    $2CE4
obj4_y                  EQU    $2CE6
obj4_tile               EQU    $2CE8
obj4_ix                 EQU    $2CF0   ; obj4의 +$10 (X, U가 가리키는 기준점)
obj4_timer              EQU    $2CF2   ; 5000점 문 사건이 시작된 뒤의 프레임 수
obj4_door               EQU    $2CF5   ; 인물이 나온 문 번호, 0 = 없음
obj4_placed             EQU    $2CF6   ; 인물의 좌표와 타일을 정했으면 1
obj4_on2                EQU    $2D08
obj4_x2                 EQU    $2D0C
obj4_y2                 EQU    $2D0E
obj4_tile2              EQU    $2D10
obj5_on                 EQU    $2D18   ; 복도에서는 나쁜 문 사건 또는 문 뒤의 물건
obj5_x                  EQU    $2D1C
obj5_y                  EQU    $2D1E
obj5_tile               EQU    $2D20   ; 타일과 속성
obj5_attr               EQU    $2D21
obj5_ix                 EQU    $2D28
obj5_active             EQU    $2D2A   ; 나쁜 문 사건 진행 중, 또는 물건을 보여준 프레임 수
obj5_door               EQU    $2D2D   ; 사건이 일어난 문 번호, 0 = 없음
obj5_tries              EQU    $2D2E   ; 나쁜 사건을 준비한 횟수, $0B이면 자리 잡기를 건너뛴다
obj5_out                EQU    $2D2F   ; 튀어나온 모습으로 바뀌었으면 1
obj5_time               EQU    $2D30   ; 튀어나온 뒤의 프레임 수 ($40에서 끝)
obj5_shake              EQU    $2D31   ; 좌우 떨림 주기 (0-3)
obj5_hit                EQU    $2D32   ; 주인공을 이미 맞혔으면 1
obj5_on2                EQU    $2D40
obj6_on                 EQU    $2D50   ; 복도에서는 5000점 문 사건의 두 번째 물체
obj6_x                  EQU    $2D54
obj6_y                  EQU    $2D56
obj6_tile               EQU    $2D58
obj6_attr               EQU    $2D59
obj6_ix                 EQU    $2D60
obj6_on2                EQU    $2D78
obj7_on                 EQU    $2D88
obj7_attr               EQU    $2D91
obj7_ix                 EQU    $2D98   ; 방 5에서 박치기로 부수는 물건 1 (+$10 위치)
obj7_on2                EQU    $2DB0
obj8_on                 EQU    $2DC0   ; 방 5 박치기 코드는 obj7의 두 번째 스프라이트(물건 2)를 읽는 기준점으로 쓴다
obj8_attr               EQU    $2DC9
obj8_ix                 EQU    $2DD0
obj8_on2                EQU    $2DE8
obj9_on                 EQU    $2DF8   ; obj9 사용 중. 방 4, 5에서는 추격자
obj9_ix                 EQU    $2E08   ; 객체 9의 색인 기준
obj9_on2                EQU    $2E20   ; obj9의 두 번째 스프라이트 묶음 (조준 후보)
obj10_on                EQU    $2E30   ; obj10 사용 중. 방 5에서는 추격자
obj10_ix                EQU    $2E40   ; 객체 10의 색인 기준
obj10_on2               EQU    $2E58   ; obj10의 두 번째 스프라이트 묶음 (조준 후보)
obj11_on                EQU    $2E68   ; obj11 사용 중
obj11_x                 EQU    $2E6C
obj11_y                 EQU    $2E6E
obj11_anim              EQU    $2E72
obj11_dir               EQU    $2E75   ; obj11 방향
obj11_ix                EQU    $2E78
obj11_on2               EQU    $2E90
obj11_x2                EQU    $2E94
obj11_y2                EQU    $2E96
obj12_on                EQU    $2EA0   ; 방 6, 7에서는 배경 위쪽을 흐르는 두 칸짜리 물체
obj12_ix                EQU    $2EB0   ; obj12 + $10
cloud1_ready            EQU    $2EB3   ; 구름 1(obj12)을 초기화했으면 1
obj13_on                EQU    $2ED8   ; obj13 사용 중. 방 1-5의 추격자
obj13_dir               EQU    $2EE5   ; obj13 방향
obj13_ix                EQU    $2EE8   ; obj13 + $10. 방 1-5의 두 번째 추적자, 방 6, 7에서는 기다리는 인물
ending_done             EQU    $2EEA   ; obj13의 +$12. 방 7의 연출이 끝나면 1 ($BF7E)
obj13_frozen            EQU    $2EF1   ; 0이 아니면 obj13의 이동 처리를 멈춘다
obj13_on2               EQU    $2F00   ; obj13의 두 번째 스프라이트 묶음 (조준 후보, 기본 목표)
obj14_on                EQU    $2F10
obj14_x                 EQU    $2F14
obj14_y                 EQU    $2F16
obj14_attr              EQU    $2F19
obj14_ix                EQU    $2F20
heart_flags_m1          EQU    $2F2F   ; 하트별 상태 배열 $2F30의 한 칸 앞. 남은 개수(1-8)를 그대로 색인으로 쓴다
heart_state             EQU    $2F30   ; 하트별 상태 바이트 배열(최대 8): 0 아직, 1 방금 얻음(방 4는 물건을 부숴 하트가 드러남), 2 처리 끝
heart_open_6            EQU    $2F36   ; 물건이 부서져 드러났다는 표시 (방 5, 물건 1)
heart_open_7            EQU    $2F37   ; 물건이 부서져 드러났다는 표시 (방 5, 물건 2 또는 첫 회의 물건 1)
obj14_on2               EQU    $2F38
obj15_12                EQU    $2F5A   ; obj15의 +$12. 방 6을 끝낼 때 지운다. 뜻은 미확인
obj16_on                EQU    $2F80
obj16_x                 EQU    $2F84
obj16_y                 EQU    $2F86
obj16_tile              EQU    $2F88
obj16_ix                EQU    $2F90
room0_timer             EQU    $2F95   ; 방 0에서 매 프레임 +1, $EFFF에서 멈춤. 읽는 곳은 찾지 못함. mikiehs에서는 일제 투척(volley_wait)이 이 시계를 읽는데 여기서는 room_timer를 읽는다
ramtest_area            EQU    $2FA0   ; 자가 진단이 스택으로 쓰기 전에 먼저 검사하는 96바이트의 시작
ramtest_end             EQU    $2FA1   ; RAM 검사 구간의 끝 주소(16비트)
ram1_bad                EQU    $2FA6   ; 1 = $2800-$2F9F 불량
ram2_bad                EQU    $2FA7   ; 1 = $3000-$3FFF 불량
sub0_on                 EQU    $2FB8   ; sub0 사용 중
secret_timer            EQU    $2FBB   ; 오프닝에서 숨은 문장을 보여 줄 남은 프레임 수 (sub0 객체의 +3 자리)
sub0_x                  EQU    $2FBC   ; 작은 객체 0의 X. 오프닝에서는 숨은 입력을 넣은 횟수
sub0_y                  EQU    $2FBE   ; 작은 객체 sub0의 Y
sub0_ix                 EQU    $2FC8   ; 적이 던진 물건(+$10 위치)
cloud2_ready            EQU    $2FCC   ; 구름 2(sub0)를 초기화했으면 1
sub1_on                 EQU    $2FD8   ; 교실에서는 선생님 머리 위의 표시
sub1_ix                 EQU    $2FE8   ; 던진 물건 객체의 색인 기준
sub2_on                 EQU    $2FF8
diag_vars               EQU    $3000   ; 자가 진단 변수 16바이트의 시작 (DP = $30)
rom6_sum                EQU    $3002   ; $6000-$7FFF의 바이트 합
rom1_bad                EQU    $3004   ; 1 = $6000-$7FFF 합 불일치
rom2_bad                EQU    $3005   ; 1 = $8000-$9FFF 합 불일치
rom3_bad                EQU    $3006   ; 1 = $A000-$BFFF 합 불일치
rom4_bad                EQU    $3007   ; 1 = $C000-$DFFF 합 불일치
rom5_bad                EQU    $3008   ; 1 = $E000-$FFFF 합 불일치
rom_layout              EQU    $3009   ; 0 = $4000쪽과 $6000쪽의 합이 같음(ROM 5개로 표시), 1 = 다름(ROM 3개로 표시)
rom_bad_count           EQU    $300A   ; 합이 틀린 8KB 구간 수
rom_end                 EQU    $300C   ; 검사할 8KB 구간의 끝 주소
sub3_on                 EQU    $3018   ; 복도의 깜박이는 표시
sub4_on                 EQU    $3038   ; 물건이 떨어진 자리에 잠깐 뜨는 표시 스프라이트
sub4_x                  EQU    $303C
sub4_y                  EQU    $303E
sub4_tile               EQU    $3040   ; 타일과 속성 (16비트로 쓴다)
sign_shown0             EQU    $304D   ; 물건 자리 0의 표시를 이미 띄웠으면 1
sign_shown2             EQU    $304E   ; 물건 자리 2의 표시를 이미 띄웠으면 1
sign_shown1             EQU    $304F   ; 물건 자리 1의 표시를 이미 띄웠으면 1
sub5_y                  EQU    $305E   ; 날아가는 하트의 Y좌표
diag_color              EQU    $3060   ; 자가 진단 메시지 색 (DP가 $30이라 text_color 대신 여기를 읽음)
sub5_ix                 EQU    $3068   ; 날아가는 하트 객체(+$10 위치)
popup_on                EQU    $3078   ; 점수 표시 객체 3개(sub6-sub8)의 시작
bump_flag               EQU    $309A   ; 엉덩이로 학생을 밀어낼 때 1. sub7의 +2. 읽는 곳은 찾지 못함. mikiehs에서는 일제 투척(volley_wait)이 이 시계를 읽는데 여기서는 room_timer를 읽는다
room_timer              EQU    $30AB   ; 방에 머문 프레임 수 (16비트). 커지면 적이 빨라진다
bonus_obj_on            EQU    $30B8   ; 숨은 보너스 물건(sub8) 사용 중
bonus_obj_x             EQU    $30BC
bonus_obj_y             EQU    $30BE
bonus_obj_tile          EQU    $30C0   ; 타일과 속성
sub8_attr               EQU    $30C1   ; 작은 객체 sub8의 속성
bonus_obj_ix            EQU    $30C8
bonus_obj_time          EQU    $30CA   ; 사라질 때까지 남은 프레임
sub8_shove              EQU    $30D0   ; 학생이 주인공을 밀쳐 내는 그림이 켜져 있으면 1
mark_on                 EQU    $30D8   ; 보너스 표시(하트 자리를 옮겨 다니는 스프라이트) 사용 중
mark_x                  EQU    $30DC   ; 보너스 표시의 X좌표
mark_y                  EQU    $30DE   ; 보너스 표시의 Y좌표
mark_tile               EQU    $30E0   ; 보너스 표시의 타일, 속성
mark_attr               EQU    $30E1   ; 8프레임마다 색이 바뀐다
door_phase              EQU    $30F8   ; 문 통과 단계: 0 문 밖, 2 문 앞, 4 문을 지나감
door_y                  EQU    $30F9   ; 지금 문의 바닥 Y. 이어서 $30FA 왼쪽 한계, $30FB 오른쪽 한계
door_xmin               EQU    $30FA   ; 주인공이 서 있는 문의 X 범위 (최소, 최대 2바이트)
door_rec_ptr            EQU    $30FD   ; 주인공이 서 있는 문의 상태 기록 주소($3120 표 안)
aim_lock                EQU    $3100   ; 조준 계산(작업 $10)을 누가 쓰는 중이면 0이 아님
aim_shot                EQU    $3101   ; 조준 결과(속도)를 받을 객체 포인터
volley_step             EQU    $3104   ; 일제 투척 단계 (volley_tbl의 색인)
div_den                 EQU    $3105   ; 나눗셈의 제수 (16비트)
div_den_lo              EQU    $3106
div_bits                EQU    $3107   ; 나눗셈의 남은 자리 수
div_quot                EQU    $3108   ; 나눗셈의 몫 (16비트)
div_quot_lo             EQU    $3109
aim_from_x              EQU    $310A   ; 조준 계산: 출발 객체의 X
aim_from_y              EQU    $310B   ; 조준 계산: 출발 객체의 Y
aim_to_x                EQU    $310C   ; 조준 계산: 목표 객체의 X
aim_to_y                EQU    $310D   ; 조준 계산: 목표 객체의 Y
aim_dx                  EQU    $310E   ; 조준 계산: 가로 거리(절댓값, $80 미만으로 줄임)
aim_dy                  EQU    $310F   ; 조준 계산: 세로 거리(절댓값)
aim_sum                 EQU    $3110   ; 가로 거리 + 세로 거리
aim_product             EQU    $3111   ; 가로 거리 x 세로 거리
aim_length              EQU    $3113   ; 두 점 사이 직선거리의 근삿값
volley_src              EQU    $3115   ; 던지는 객체 포인터. 이 주소를 객체 시작처럼 써서 +4/+6에 목표 좌표를 둔다
volley_time             EQU    $3118   ; 일제 투척이 끝날 때까지의 프레임
fly_target_x            EQU    $3119   ; 하트가 날아갈 목적지 X. $3115를 객체처럼 볼 때의 +4
fly_target_y            EQU    $311B   ; 하트가 날아갈 목적지 Y. $3115를 객체처럼 볼 때의 +6
throw_step              EQU    $311D   ; 던지기 단계: 0 자세 잡기, 1 던지기
throw_wait              EQU    $311E   ; 던지는 자세를 유지할 남은 프레임
patrol_leg              EQU    $311F   ; 순찰 목표 (0 = 왼쪽 지점, 1 = 오른쪽 지점)
door_slots              EQU    $3120   ; 문 22개 x 8바이트: +0 문 번호, +1 열림, +2 열린 시간, +3 색 RAM 주소, +7 비트 7 = 마지막
door04_state            EQU    $3139   ; 문 4의 상태 (문 표 +1)
door07_state            EQU    $3151   ; 문 7의 상태 (문 표 +1)
door09_state            EQU    $3161   ; 문 9의 상태 (문 표 +1)
door10_state            EQU    $3169   ; 문 10의 상태 (문 표 +1)
door12_state            EQU    $3179   ; 문 12의 상태 (문 표 +1)
door13_state            EQU    $3181   ; 문 13의 상태 (문 표 +1)
door15_state            EQU    $3191   ; 문 15의 상태 (문 표 +1)
door17_state            EQU    $31A1   ; 문 17의 상태 (문 표 +1)
door18_state            EQU    $31A9   ; 문 18의 상태 (문 표 +1)
door20_state            EQU    $31B9   ; 문 20의 상태 (문 표 +1)
door21_state            EQU    $31C1   ; 문 21의 상태 (문 표 +1)
door_tbl_end            EQU    $31CF   ; 문 표($3120, 8바이트 x 22)의 마지막 바이트. 비트 7이 표의 끝 표시
teacher_mode            EQU    $31D0   ; 교실 선생님: 0 칠판과 자리 주변, 1 추적, 2 칠판으로 돌아감
teacher_step            EQU    $31D1   ; teacher_mode 0의 단계: 0 칠판 쓰기, 1 주인공 옆으로, 2 옆에 서 있기, 3 돌아가기
teacher_dest_x          EQU    $31D2   ; 단계 1에서 걸어갈 목표 X
teacher_dest_y          EQU    $31D3   ; 단계 1에서 걸어갈 목표 Y
board_msg               EQU    $31D4   ; 칠판에 쓰는 글의 번호 (0, 1)
board_row               EQU    $31D5   ; 글 안의 줄 번호 (0, 1)
board_wait              EQU    $31D6   ; 한 줄을 다 써서 다음 왕복까지 쓰지 않으면 1 이상
teacher_timer           EQU    $31D7   ; 단계 0에서는 8프레임마다 +1, 단계 2에서는 남은 프레임
throwing                EQU    $31D8   ; obj1이 물건을 던지는 중이면 1 (이동과 박치기 판정이 멈춘다)
enemy_throw_timer       EQU    $31D9   ; 다음 던지기까지 남은 시간, 16프레임 단위
swoop_on                EQU    $31DB   ; 1 = 돌아가던 적이 주인공을 직접 쫓는 중
swoop_time              EQU    $31DC   ; 직접 쫓는 남은 프레임
stage_timer             EQU    $31E0   ; 방에서 지난 시간(16비트). 난이도 단계가 홀수이면 $0100에서 시작해 난이도가 더 빨리 오른다
stage_timer_end         EQU    $31E2   ; 방 경과 시간 $31E0(16비트) 바로 뒤. X = 여기, -2,X로 읽는다. 난이도 보정값도 여기부터
caught_side             EQU    $31F0   ; 잡힌 방향(잡은 상대의 obj1_dir). 주인공을 상대의 왼쪽과 오른쪽 중 어디에 놓을지 고른다
fall_timer              EQU    $31F1   ; 붙잡혀 넘어진 뒤 지난 프레임 수
push_dir                EQU    $31F2   ; 밀기를 시작할 방향 (0 오른쪽, 2 왼쪽)
rank_ptr                EQU    $31F3   ; 이름 입력 중: 순위표에서 다음에 쓸 글자의 주소. 게임 중($8722, $8839)에는 다른 임시값
throw_pose_timer        EQU    $31F4   ; 던지기 자세의 남은 프레임 수
rank_row                EQU    $31F5   ; 이름 입력 중: 순위의 역순(5 = 1위 ... 1 = 5위). 방 시작 연출과 글자 표시에서도 임시로 쓴다
heart_goal              EQU    $31F6   ; 하트 목표 수 + 1. 방 시작 연출에서는 프레임 카운터로 쓴다
name_col                EQU    $31F7   ; 이름 입력 중: 글자 자리 0-2. 다른 루틴에서도 임시로 쓴다
name_tick               EQU    $31F8   ; 이름 입력 중: 16프레임 주기 계산용. 다른 루틴에서도 임시로 쓴다
sec_frames              EQU    $31F9   ; 이름 입력 중: 1초(60프레임) 계수. 게임 중에는 다른 용도(X 이동량)
sec_count               EQU    $31FA   ; 이름 입력 중: 지난 초, 그 뒤에는 남은 표시 시간(초). 게임 중에는 다른 용도(Y 이동량)
mark_timer              EQU    $31FB   ; 보너스 표시가 자리를 옮길 때까지 세는 카운터 (0-$60)
mark_index              EQU    $31FC   ; 보너스 표시가 지금 있는 자리 번호 (0-7)
exit_open               EQU    $31FD   ; 0이 아니면 방 0, 2, 4, 5, 6에서 나갈 수 있다 ($C1B3, $C1D0)
scene_boarded           EQU    $31FF   ; 방 7에서 두 사람이 사라진 뒤 1. 탈것이 그림을 바꾸고 떠난다
unk_3200                EQU    $3200   ; $3202를 쓰기만 하고 읽는 곳이 없음, 용도 미확인
sprite_buf              EQU    $36D0   ; 스프라이트 버퍼, IRQ가 SPRITERAM으로 복사
small_sprites           EQU    $3740   ; 스프라이트 버퍼 중 작은 객체 10개의 자리
sprite_buf_end36        EQU    $3760   ; 스프라이트 버퍼 36개분의 끝 (실제 복사는 38개, $3767까지)
stack_top               EQU    $37FE   ; 스택 시작 ($37FE부터 아래로)
boot_mode               EQU    $37FF   ; 리셋 때 정한 main_state 초기값 (3 = START1+START2로 테스트 모드)
COLORRAM                EQU    $3800
cram_logo_l             EQU    $3877   ; vram_logo_l의 색
col_locker1             EQU    $38C9   ; 사물함실에서 스프라이트보다 앞에 그릴 색 칸 (첫 번째 줄)
col_hall1_front         EQU    $390B   ; 첫째 복도에서 스프라이트보다 앞에 그릴 색 칸
col_locker3             EQU    $392F   ; 사물함실에서 스프라이트보다 앞에 그릴 색 칸 (세 번째 줄)
cram_scene_front1       EQU    $3975   ; 방 7에서 스프라이트보다 앞에 보이게 바꾸는 두 칸의 색 RAM
col_box_left            EQU    $397D   ; 위쪽 표시 상자 왼쪽 끝의 색
col_locker4             EQU    $3A6F   ; 사물함실에서 스프라이트보다 앞에 그릴 색 칸 (네 번째 줄)
col_locker2             EQU    $3A89   ; 사물함실에서 스프라이트보다 앞에 그릴 색 칸 (두 번째 줄)
col_hall2_front         EQU    $3A94   ; 둘째 복도에서 스프라이트보다 앞에 그릴 색 칸
cram_scene_front2       EQU    $3A95   ; 같은 처리를 하는 다른 두 칸
col_box_right           EQU    $3ABD   ; 위쪽 표시 상자 오른쪽 끝의 색
cram_logo_r             EQU    $3B37   ; vram_logo_r의 색
VIDEORAM                EQU    $3C00
vram_visible            EQU    $3C40   ; 보이는 화면의 첫 글자 (이 앞 $40바이트는 쓰지 않는다)
vram_play_area          EQU    $3C46   ; 화면 가운데를 지우는 시작 위치
scr_lives               EQU    $3C5D   ; 남은 마이키 수 아이콘 자리
vram_label_1p           EQU    $3C5F   ; "1P" 표시 자리
vram_logo_l             EQU    $3C77   ; 로고 화면의 한쪽 장식 타일 (3 x 5)
vram_arrow1             EQU    $3C8E   ; 방 1의 점멸 표시 위치
vram_secret3            EQU    $3C94   ; 숨은 문구를 지울 때 세 번째 줄 시작
vram_secret2            EQU    $3C97   ; 두 번째 줄 시작
vram_secret1            EQU    $3C9A   ; 첫 번째 줄 시작
scr_lives_num           EQU    $3C9D   ; 남은 수가 많을 때 숫자를 쓰는 자리
scr_score1              EQU    $3C9F   ; 1P 점수 자리
vram_item5_0            EQU    $3CE9   ; 방 5의 물건 자리 0
vram_item4_0            EQU    $3CEC   ; 방 4의 물건 자리 0
vram_exit_left          EQU    $3CFA   ; 왼쪽 출구 위의 표지
vram_pic_a              EQU    $3D28   ; 대기 화면 그림 1의 왼쪽 위
vram_bonus2             EQU    $3D2D   ; 테스트 화면: 보너스 둘째 줄
vram_konami_k           EQU    $3D62   ; 제작사 표시 "KONAMI"의 K 자리
vram_demo_over          EQU    $3D6C   ; 데모 중 GAME OVER가 깜박이는 위치
vram_intro_panel        EQU    $3D72   ; 방 시작 안내판 (가로 10칸)
vram_ram_title          EQU    $3D76   ; RAM 불량 화면의 제목 줄
vram_coin2              EQU    $3D77   ; 테스트 화면: COIN2 요금 숫자
vram_coin1              EQU    $3D79   ; 테스트 화면: COIN1 요금 숫자
scr_box_bottom          EQU    $3D7C   ; 위쪽 표시 상자(가로 11칸)의 아랫줄
scr_box_top             EQU    $3D7E   ; 위쪽 표시 상자의 윗줄
vram_konami_o           EQU    $3D82   ; 제작사 표시 "KONAMI"의 O 자리
vram_rank_name          EQU    $3D85   ; 순위표 5위 이름의 첫 글자. 한 순위 위로 갈 때마다 +2, 다음 글자는 +$20
vram_bonus_text         EQU    $3D92   ; 하트 보너스 글자 (가로 8칸)
vram_ram_line           EQU    $3D94   ; RAM 불량 화면의 결과 줄
vram_letters8           EQU    $3D9D   ; 표시판 글자 시작 (글자 9칸)
scr_hi_label            EQU    $3D9F   ; "HI" 글자 자리
scr_konami_nam          EQU    $3DA2   ; 제목 화면 "KONAMI"의 N 자리 (복제 방지 검사)
scr_class_board         EQU    $3DB8   ; 교실 앞쪽 벽 가운데 그림 자리
vram_letters6           EQU    $3DBD   ; 표시판 글자 시작 (글자 7칸)
vram_p1_bits            EQU    $3DDA   ; 테스트 화면: 1P 입력 비트
vram_letters5           EQU    $3DDD   ; 표시판 글자 시작 (글자 5칸)
scr_hiscore             EQU    $3DDF   ; 최고 점수 자리
scr_locker_mid          EQU    $3DE7   ; 사물함실 아래쪽 가운데 2x2칸
vram_item4_2            EQU    $3DEA   ; 방 4의 물건 자리 2
vram_result3            EQU    $3E30   ; 자가 진단 결과 셋째 줄의 OK/BAD 자리
vram_result2            EQU    $3E32   ; 자가 진단 결과 둘째 줄의 OK/BAD 자리
vram_result1            EQU    $3E34   ; 자가 진단 결과 첫 줄의 OK/BAD 자리
vram_lives              EQU    $3E49   ; 테스트 화면: 잔기 수
vram_bonus_nth          EQU    $3E4D   ; 테스트 화면: 둘째 보너스 점수
vram_bonus_1st          EQU    $3E51   ; 테스트 화면: 첫 보너스 점수
vram_pic_b              EQU    $3E6A   ; 대기 화면 그림 2의 왼쪽 위
vram_sys_bits           EQU    $3E8B   ; 테스트 화면: 코인/서비스/시작 입력 비트
vram_item5_2            EQU    $3EB0   ; 방 5의 물건 자리 2
scr_box_right           EQU    $3EBD   ; 위쪽 표시 상자의 오른쪽 끝
scr_wall_fix1           EQU    $3ED7   ; 교실형 방의 위쪽 벽에서 대칭이 깨지는 칸
vram_exit_right         EQU    $3EDA   ; 오른쪽 출구 위의 표지
vram_label_2p           EQU    $3EDF   ; "2P" 표시 자리
vram_item5_1            EQU    $3EE9   ; 방 5의 물건 자리 1
vram_item4_1            EQU    $3EEC   ; 방 4의 물건 자리 1
scr_wall_fix2           EQU    $3F17   ; 위와 같음
scr_score2              EQU    $3F1F   ; 2P 점수 자리
vram_logo_mid           EQU    $3F33   ; 로고 화면의 타일 2 x 5
vram_logo_r             EQU    $3F37   ; 로고 화면의 다른 쪽 장식 타일 (3 x 5)
vram_arrow3             EQU    $3F38   ; 방 3의 점멸 표시 위치
scr_credit_num          EQU    $3F40   ; 크레딧 숫자 자리
scr_step_num            EQU    $3F5E   ; STEP 숫자 자리
vram_p2_bits            EQU    $3F7A   ; 테스트 화면: 2P 입력 비트
vram_last_col           EQU    $3FBE   ; 화면 끝 줄. 호출되지 않는 코드($61FC)만 쓴다
