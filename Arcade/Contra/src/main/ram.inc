* 하드웨어 레지스터와 RAM 변수

K1_CTRL0                EQU    $0000
K1_CTRL1                EQU    $0001
K1_CTRL2                EQU    $0002
K1_CTRL3                EQU    $0003
K1_CTRL4                EQU    $0004
K1_CTRL5                EQU    $0005
K1_CTRL6                EQU    $0006
K1_CTRL7                EQU    $0007
MATH_MUL_A              EQU    $0008
MATH_MUL_B              EQU    $0009
MATH_DIVISOR_HI         EQU    $000A
MATH_DIVISOR_LO         EQU    $000B
MATH_DIVIDEND_HI        EQU    $000C
MATH_DIVIDEND_LO        EQU    $000D
IO_SYSTEM               EQU    $0010
IO_P1                   EQU    $0011
IO_P2                   EQU    $0012
IO_DSW1                 EQU    $0014
IO_DSW2                 EQU    $0015
IO_DSW3                 EQU    $0016
IO_COIN_COUNTER         EQU    $0018
IO_SOUND_IRQ            EQU    $001A
IO_SOUNDLATCH           EQU    $001C
IO_WATCHDOG             EQU    $001E
K1_SCROLLRAM            EQU    $0020
K2_CTRL0                EQU    $0060
K2_CTRL1                EQU    $0061
K2_CTRL2                EQU    $0062
K2_CTRL3                EQU    $0063
K2_CTRL4                EQU    $0064
K2_CTRL5                EQU    $0065
K2_CTRL6                EQU    $0066
K2_CTRL7                EQU    $0067
K2_SCROLLRAM            EQU    $0080
PALETTE                 EQU    $0C00
demo_no_p2              EQU    $1000   ; 0이 아니면 플레이어 2가 데모에 나오지 않음; 쓰는 곳은 RAM 지우기뿐
main_mode               EQU    $1001   ; $81F0 의 인덱스: 0 전원 투입 초기화, 1 어트랙트, 2 게임, 3 서비스 모드
attract_step            EQU    $1003   ; $8241의 인덱스
step_timer              EQU    $1004
game_step               EQU    $1005   ; $8491 (게임) 또는 $82FC 등(어트랙트)의 인덱스
title_blink_count       EQU    $1006
sub_step                EQU    $1007
end_wait_timer          EQU    $1008   ; THE END 뒤의 화면 지우기부터 센 프레임 수
sub_step2               EQU    $1009
cmd_q_write             EQU    $100C   ; 명령 큐 $1170-$11AF 의 다음 빈 워드
cmd_q_read              EQU    $100E
snd_q_write             EQU    $1010   ; 사운드 큐 $11B0-$11EF 의 다음 빈 바이트
snd_q_read              EQU    $1012
players_active          EQU    $1015   ; b0 플레이어 1, b1 플레이어 2
join_request            EQU    $1016   ; b0 플레이어 1, b1 플레이어 2: join_players 가 준비할 기록
game_running            EQU    $1017   ; 0 = 어트랙트 모드, 0이 아니면 크레디트를 넣은 게임
frame_count             EQU    $1018   ; 인터럽트마다 센다
stage_time              EQU    $1019   ; 256 프레임 단위로 센다; $3E 에서 플레이어가 죽고, 죽으면 $29 로 되돌린다
credits                 EQU    $101A   ; 이진수, 최대 255
credits_shown           EQU    $101B   ; 지난번 시작 버튼을 살폈을 때의 크레디트
coin1_pulses            EQU    $101C   ; 코인 슬롯 1 기록(5바이트): +0 더 줄 카운터 펄스, +1 아직 크레디트가 안 된 코인, +2 펄스 타이머, +3 필요한 코인, +4 주는 크레디트
coin1_count             EQU    $101D
coin1_timer             EQU    $101E
coin1_rate              EQU    $101F   ; 바이트 0 필요한 코인, 바이트 1 받는 크레디트(코인 투입구 1)
coin1_credits           EQU    $1020
coin2_pulses            EQU    $1021   ; 코인 슬롯 2 기록, 코인 슬롯 1과 같음
coin2_count             EQU    $1022
coin2_timer             EQU    $1023
coin2_rate              EQU    $1024   ; 코인 투입구 2에 대해 같음
coin2_credits           EQU    $1025
demo_p2_timer           EQU    $1026   ; 데모 입력 스크립트의 다음 단계까지 프레임 수
demo_p2_script          EQU    $1027
demo_p2_input           EQU    $1029
demo_p2_input_prev      EQU    $102A
dsw1_inv                EQU    $102B   ; DSW1 반전값
dsw2_inv                EQU    $102C   ; DSW2 반전값
dsw3_inv                EQU    $102D   ; DSW3 반전값
sys_input               EQU    $102E   ; 반전한 IO_SYSTEM (b0-1 코인, b2 서비스, b3 시작 1, b4 시작 2)
p1_input                EQU    $102F   ; 반전한 IO_P1
p2_input                EQU    $1030   ; 반전한 IO_P2
demo_p1_input           EQU    $1031
sys_input_prev          EQU    $1032   ; 이전 프레임의 sys_input
p1_input_prev           EQU    $1033
p2_input_prev           EQU    $1034
demo_p1_input_prev      EQU    $1035
sys_input_prev2         EQU    $1036   ; 두 프레임 전의 값
sys_input_prev3         EQU    $1037   ; 세 프레임 전의 값
cur_input               EQU    $1038   ; 처리 중인 플레이어의 입력 비트
cur_input_prev          EQU    $1039
demo_p1_timer           EQU    $103A
demo_p1_script          EQU    $103B
coin1_lamp              EQU    $103D   ; 코인 카운터 1의 상태, 1 = 켜짐
coin2_lamp              EQU    $103F   ; 코인 카운터 2의 상태, 1 = 켜짐
lives_per_credit        EQU    $1048   ; BCD, DSW2에서
free_play               EQU    $1049   ; 1 = 무료 플레이(DSW1 하위 니블 0)
demo_sound_on           EQU    $104A   ; FF = 데모 소리 켜짐
cabinet_flag            EQU    $104B   ; DSW2 b2가 열려 있으면 1; 읽는 곳 없음
difficulty              EQU    $104C   ; DSW2에서 온 0, 2, 4, 6
bonus_repeat            EQU    $104D   ; 1 = bonus_interval 점마다 보너스 목숨 추가
bonus_interval          EQU    $104E   ; 보너스 목숨 사이의 점수, BCD 3바이트(점수의 상위 3바이트)
bonus_interval_mid      EQU    $104F   ; bonus_interval 의 가운데 바이트
bonus_interval_lo       EQU    $1050
first_bonus             EQU    $1051   ; 3바이트, 첫 추가 목숨에 필요한 점수의 윗자리들
first_bonus_lo          EQU    $1053
tmp54                   EQU    $1054
tmp55                   EQU    $1055
tmp56                   EQU    $1056
tmp57                   EQU    $1057
tmp58                   EQU    $1058
tmp59                   EQU    $1059
tmp5a                   EQU    $105A
tmp5b                   EQU    $105B
tmp5c                   EQU    $105C
tmp5e                   EQU    $105E
tmp5f                   EQU    $105F
grav_step_lo            EQU    $1060   ; 프레임당 중력, 1/256 픽셀 단위
div_tmp                 EQU    $1061
div_word                EQU    $1062   ; 결과: 몫
div_word_lo             EQU    $1063
text_attr               EQU    $1064   ; 명령 2이 설정
digit_attr              EQU    $1065   ; 명령 3이 설정
slow_text_ptr           EQU    $1068   ; 쓰기만 한다
slow_text_pos           EQU    $106A   ; 쓰기만 한다
slow_text_flag          EQU    $106D   ; 쓰기만 한다
clear_busy              EQU    $106E   ; 명령 0(화면 지우기)과 함께 설정, 끝나면 지워진다
cmd_tmp                 EQU    $1070   ; 그리기 명령의 작업 바이트
cmd_tmp1                EQU    $1071
cmd_tmp2                EQU    $1072
cmd_tmp3                EQU    $1073
p1_score_rec            EQU    $1078   ; +1 다음 보너스 점수(3), +4 점수(4), +8 보너스 지급됨, +9 목숨
p1_next_bonus           EQU    $1079   ; 3바이트
p1_score                EQU    $107C   ; 4바이트 BCD, 상위 바이트 먼저
p1_bonus_given          EQU    $1080
p1_lives                EQU    $1081   ; BCD
p2_score_rec            EQU    $1084   ; p1_score_rec 과 같음
p2_next_bonus           EQU    $1085   ; 3바이트
p2_score                EQU    $1088   ; 4바이트 BCD, 상위 바이트 먼저
p2_bonus_given          EQU    $108C
p2_lives                EQU    $108D   ; BCD
rank                    EQU    $1090   ; 현재 난이도, 0-0F, 시간이 갈수록 오름
rank_at_start           EQU    $1091   ; 스테이지를 시작할 때 되돌리는 랭크
stage_palette           EQU    $1092   ; 스테이지의 팔레트 세트, 스테이지와 함께 올라감
all_players_out         EQU    $1094   ; 1 = 남은 플레이어 없음, 게임 오버
unread_1098             EQU    $1098   ; 플레이 중 매 프레임 지움; 읽는 곳 없음(리스팅과 실행 중인 게임)
continue_count          EQU    $109A   ; 3 = 더는 컨티뉴 불가
p1_joined               EQU    $109B   ; 0이 아니면 플레이어 1이 이 게임에 크레디트를 냈다
p2_joined               EQU    $109C
unread_109d             EQU    $109D   ; 스테이지 사이에 지움; 읽는 곳 없음(리스팅과 실행 중인 게임)
continue_request        EQU    $109F   ; b0 플레이어 1, b1 플레이어 2: 게임 중이나 컨티뉴 화면에서 시작을 누름
tmpa0                   EQU    $10A0
script_event            EQU    $10A1   ; 적의 애니메이션과 스크립트 진행 루틴이 알리는 플래그, 0 = 아무 일 없음, b7 = 끝; 다른 곳에서는 임시 변수
tmpa2                   EQU    $10A2
tmpa3                   EQU    $10A3
tmpa4                   EQU    $10A4
tmpa5                   EQU    $10A5
tmpa6                   EQU    $10A6
tmp_a7                  EQU    $10A7
tmpa8                   EQU    $10A8
tmpaa                   EQU    $10AA
tmpac                   EQU    $10AC
tmp_ae                  EQU    $10AE
scroll_y_dist           EQU    $10B0   ; y로 스크롤한 거리, 픽셀
scroll_y_dist_lo        EQU    $10B1
map_next_row            EQU    $10B2   ; 맵 A의 다음 줄을 그리는 거리
scroll_x_dist           EQU    $10B4   ; x로 스크롤한 거리, 픽셀
scroll_x_dist_lo        EQU    $10B5
map_next_col            EQU    $10B6   ; 맵 A의 다음 열을 그리는 거리
scroll_dx               EQU    $10B8   ; 이번 프레임에 스크롤한 픽셀, 부호 있음, 칩 x = 모니터 세로
scroll_dy               EQU    $10B9   ; 이번 프레임에 스크롤한 픽셀, 부호 있음, 칩 y = 모니터 가로
scroll_x_next           EQU    $10BA   ; 맵을 그릴 때 기준이 된 x 스크롤; 한 프레임 뒤에 표시
scroll_y_next           EQU    $10BC   ; 맵을 그릴 때 기준이 된 y 스크롤; 한 프레임 뒤에 표시
k1_scroll_x             EQU    $10BE   ; 인터럽트가 K1_CTRL0 에 쓴다
k1_scroll_y             EQU    $10C0   ; 인터럽트가 K1_CTRL2 에 쓴다
scroll_x_prev           EQU    $10C2   ; 지난 프레임의 x 스크롤
scroll_y_prev           EQU    $10C4   ; 지난 프레임의 y 스크롤
stage                   EQU    $10C6   ; 스테이지 번호, 0-6; 7 = 엔딩 뒤의 배경 그림, 플레이하지 않음
stage_step              EQU    $10C7   ; 스테이지 안의 진행도, $F2B4 의 처리 루틴들이 사용
strip_no                EQU    $10C8   ; 스테이지 맵에서 읽은 워드
block_no                EQU    $10CA   ; 32x32 픽셀 블록의 번호
strip_sub               EQU    $10CC   ; 32 픽셀 띠에서 그리는 8픽셀 줄의 번호, 0-3
map_a_bank              EQU    $10CD   ; 맵 A의 ROM 뱅크
stage_length            EQU    $10CE   ; 스테이지 스크롤이 멈추는 거리
scroll_x_want           EQU    $10D0   ; 게임이 요구한 x 스크롤, 8.8 고정소수점
scroll_y_want           EQU    $10D2   ; 게임이 요구한 y 스크롤, 8.8 고정소수점
stage_type              EQU    $10D4   ; 0-5, 표 $F220 에서 가져옴
strip_ptr               EQU    $10D5   ; 그리는 띠의 블록 목록
strip_dest              EQU    $10D7   ; 줄 또는 열의 첫 타일 RAM 주소
stage_clear             EQU    $10D9   ; 0이 아님 = 스테이지 완료, game_step 5로
turn_step               EQU    $10DA   ; turn_amount 의 부호 있는 결과. 다른 코드는 카운터로 쓴다
repl_rows               EQU    $10DC   ; 블록 교체의 높이, 블록 단위
repl_cols               EQU    $10DD   ; 블록 교체의 폭, 블록 단위
map_a_ptr               EQU    $10DE   ; 맵 A(띠 목록, 8x8 블록 또는 미로 칸); 미로에서는 현재 칸
maze_walk               EQU    $10E0   ; 플레이어들이 앞쪽으로 방을 나가면 켜진다
maze_dir                EQU    $10E1   ; 미로에서 보는 방향, 0-3: x-1, x+1, y+1, y-1
maze_byte_e2            EQU    $10E2   ; 미로 스테이지 시작 때 지워진다; 이 주소로 읽는 곳은 찾지 못함
fight_lock              EQU    $10E3   ; 0이 아니면 스테이지 끝의 싸움: 스크롤이 잠기고 통로 벽이 닫힌다(C31D, DA8E, EA53, EDC1 에서 설정)
stage_variant           EQU    $10E4   ; 0 또는 1, 스테이지별 표 $F238 에서: 맵과 카운트다운을 고른다
auto_scroll             EQU    $10E5   ; 요구한 스크롤에 더하는 프레임당 픽셀, 부호 있음, 0 = 꺼짐
scroll_done             EQU    $10E6   ; stage_length 에 도달하면 켜진다
saved_a                 EQU    $10E7   ; 뱅크 전환 동안 보존하는 레지스터 A
block_no_lo             EQU    $10E8
strip_bank              EQU    $10EB   ; 블록 목록의 뱅크
map_src_bank            EQU    $10EC   ; 8x8 블록 맵의 뱅크
bg_repeats              EQU    $10ED   ; 0이 아님 = 맵 B가 $300 픽셀 뒤 처음부터 다시 시작
shadow_ctrl7            EQU    $10F0   ; K1_CTRL7 의 사본
shadow_ctrl3            EQU    $10F1   ; K1_CTRL3 / K2_CTRL3 의 사본
shadow_coin             EQU    $10F3   ; IO_COIN_COUNTER 의 사본
coin_edges              EQU    $10F5   ; 이번 프레임에 닫힌 코인, 서비스 스위치
credit_event            EQU    $10F7   ; 크레디트가 늘었음; 어트랙트 모드가 씀
flip_flag               EQU    $10F8   ; K2_CTRL7 에 쓴 화면 뒤집기 비트
shadow_ctrl5            EQU    $10F9   ; 쓰기만 한다
shadow_k1_ctrl6         EQU    $10FC   ; 칩 1의 팔레트 뱅크
shadow_k2_ctrl6         EQU    $10FD   ; 칩 2의 팔레트 뱅크
ram_10FE                EQU    $10FE
high_score              EQU    $1118   ; BCD 4바이트
high_score_lo           EQU    $111A
rank_table              EQU    $1120   ; 8바이트 기록 8개: 글자 3개(타일 코드), 1바이트 쓰이지 않음, 점수(BCD 4바이트)
rank_table_score        EQU    $1124   ; 첫 순위 항목의 점수
rank_table_last         EQU    $1158   ; 마지막(여덟째) 순위 항목
cmd_queue               EQU    $1170
ram_11AF                EQU    $11AF
snd_queue               EQU    $11B0
ram_11EF                EQU    $11EF
ram_11FE                EQU    $11FE
p1_obj                  EQU    $1200   ; 플레이어 1의 기록, X = $1210
p1_state                EQU    $1201   ; FF = 죽는 중
p1_pos_h                EQU    $1204   ; 플레이어 1: 모니터의 가로 위치(칩 y), 기록 -$0C
p1_pos_v                EQU    $1206   ; 플레이어 1: 모니터의 세로 위치(칩 x), 기록 -$0A
p1_anim                 EQU    $120A   ; 플레이어 1 첫 부분의 필드 -6: 몸의 애니메이션 스크립트, 뱅크 A의 진행 루틴이 읽음
p1_rec                  EQU    $1210   ; 플레이어 1 기록, 중간(X)
p1_weapon               EQU    $1215
p1_blink                EQU    $1245   ; 플레이어 1 기록 +$35, 0이 아니면 시작 직후의 깜박임
p2_obj                  EQU    $12C0   ; 플레이어 2의 기록, X = $12D0
p2_state                EQU    $12C1   ; FF = 죽는 중
p2_pos_h                EQU    $12C4   ; 플레이어 2: 가로 위치
p2_pos_v                EQU    $12C6   ; 플레이어 2: 세로 위치
p2_anim                 EQU    $12CA   ; 플레이어 2도 같음
p2_rec                  EQU    $12D0   ; 플레이어 2 기록, 중간(X)
p2_weapon               EQU    $12D5
p2_blink                EQU    $1305   ; 플레이어 2 기록 +$35
continue_dot11          EQU    $1308   ; 카운트다운 숫자의 점 11 의 기록(플레이어 2의 메모리를 사용)
p1_shot1_pos_h          EQU    $1384   ; 첫 번째 탄의 가로 위치
p1_shots                EQU    $1390   ; 플레이어 1 의 탄 기록 9 개 중 첫째의 중간(X)
p2_shots                EQU    $1468   ; 플레이어 2 의 탄 기록 9 개 중 첫째의 중간(X)
enemy_shots             EQU    $1540   ; 기록 12 개 중 첫 번째의 가운데(X)
enemy_shot2             EQU    $1570   ; 적탄 기록 2
enemy_shots_last4       EQU    $1600   ; 적탄 기록 8-11. 스테이지 유형 5: 쏠 수 있는 물체, 각각 5발(-$0D 가 센다)
soldiers                EQU    $1660   ; $48 바이트 기록(스프라이트 부분 3개) 10 개 중 첫 번째의 가운데(X). +4 그림 묶음, +$2E 내구력
soldier3                EQU    $1738   ; 보병 기록 3
svc_screen              EQU    $1800   ; 서비스 모드의 화면, $6C00 표의 인덱스
svc_step                EQU    $1801   ; 화면 안의 단계, 0 = 화면을 그린다
svc_start_now           EQU    $1802   ; 스타트 버튼, b3 플레이어 1, b4 플레이어 2, 0 = 눌림
svc_start_prev          EQU    $1803   ; 같은 값의 한 프레임 전
svc_tmp8                EQU    $1808   ; 코인 시험: 타이머 / 스위치 화면: DSW1의 니블 / 소리 시험: 코드의 번호
svc_tmp9                EQU    $1809   ; 코인 시험: 0이 아님 = 펄스 꺼짐 / 소리 시험: 타이머
svc_coin_bit            EQU    $180A   ; 펄스를 받는 코인 카운터, 1 또는 2
svc_coin_phases         EQU    $180B   ; 끝난 반 펄스 수
svc_coin_rounds         EQU    $180C   ; 남은 회차
group1_part0            EQU    $1920   ; 기록 X = $1930 의 상태 바이트: 상태 바이트 여섯 개는 $1920-$1998
group1_rec              EQU    $1930   ; 기록 여섯 개 중 첫 번째, 가운데
group1_part1            EQU    $1938
group1_part2            EQU    $1950
group2_part0            EQU    $1968
group2_part1            EQU    $1980
group2_part2            EQU    $1998
enemies                 EQU    $19C0   ; $18 바이트짜리 적 기록 38 개(가운데); 처음 12 개는 칩 2가 그린다
enemy_slot2             EQU    $19F0
enemy_slot4             EQU    $1A20
enemies_chip1           EQU    $1AE0   ; 적 기록 12-37, 칩 1이 그린다
boss_obj                EQU    $1D40   ; 보스 기록, X = $1D50: $18 바이트짜리 부분 4개(32 x 32 그림 2 x 2)
boss_y                  EQU    $1D44
boss_x                  EQU    $1D46
boss_mid                EQU    $1D50   ; 보스 기록의 가운데(X). +$2F 내구력, +$54-$57 피격 상자
boss_hits               EQU    $1D7F   ; 남은 내구력
boss_level              EQU    $1D87   ; 보스가 나타날 때 복사한 $1090 값
boss_variant            EQU    $1D89   ; 0과 2는 점프하고 던짐, 1은 위에서 떨어뜨림
ram_1F80                EQU    $1F80
K1_COLOR_A              EQU    $2000
K1_TILE_A               EQU    $2400
K1_COLOR_B              EQU    $2800
K1_TILE_B               EQU    $2C00
K1_SPRITES0             EQU    $3000
hs_p1_colour            EQU    $3300   ; 이름 입력, 플레이어 1: 3 = 이름을 입력함, 0 = 입력하지 않음
hs_p1_name_ptr          EQU    $3301   ; 순위표에서 다음 글자의 자리
hs_p1_tile_ptr          EQU    $3303   ; 글자의 타일 주소
hs_p2_colour            EQU    $3305   ; 이름 입력, 플레이어 2: 2 = 이름을 입력함. 플레이어 1과 같은 5바이트
hs_time                 EQU    $330F   ; 8 프레임 단위
hs_p1_letters           EQU    $3310   ; 입력한 글자 수, 0-3
hs_flash_mask           EQU    $3311   ; $0F, $07, $03 ..: 깜박임 주기 - 1
hs_time_quarter         EQU    $3312
hs_players              EQU    $3313   ; 아직 이름을 입력 중인 플레이어 수
hs_p2_letters           EQU    $3315
hs_p1_rank              EQU    $3316   ; 0-7, $0F = 목록에 없음
hs_p2_rank              EQU    $3317
spawn_list_ptr          EQU    $3320   ; 스테이지 출현 목록의 다음 항목
spawn_list_page         EQU    $3322   ; 다음 항목이 속하는 스크롤 위치의 상위 바이트
aim_from_y              EQU    $3328   ; aim_velocity 의 작업 영역: 자기 위치
aim_from_x              EQU    $3329
aim_to_y                EQU    $332A   ; 표적
aim_to_x                EQU    $332B
aim_dist_y              EQU    $332C   ; 거리의 절댓값
aim_dist_x              EQU    $332D
aim_quadrant            EQU    $332E   ; b0 표적의 y가 더 작음, b1 표적의 x가 더 작음
aim_swapped             EQU    $3332   ; 1 = y 거리가 더 큼
aim_angle               EQU    $3333   ; 모니터 기준 0 왼쪽, $40 위, $80 오른쪽, $C0 아래
aim_speed_y             EQU    $3334   ; b0:74F7 의 결과, 기록 오프셋 -2용 워드
aim_speed_x             EQU    $3336   ; b0:74F7 의 결과, 기록 오프셋 0용 워드
vec_angle               EQU    $3340   ; polar_to_xy 의 작업 영역
vec_length              EQU    $3342   ; 두 바이트: y용, x용
vec_y                   EQU    $3344
vec_x                   EQU    $3346
spawn_entry_pos         EQU    $3350   ; 검사 중인 항목의 스크롤 위치
target_side_y           EQU    $3366   ; 0 목표가 물체보다 아래, 1 같은 높이, 2 위(쓰이지 않는 코드만 쓴다)
target_side_x           EQU    $3368   ; 0 목표가 물체의 오른쪽, 1 같은 x, 2 왼쪽; foe_calc_lob_speed 에서는 부호 플래그로도 쓴다
target_toggle           EQU    $3369   ; b0 = 다음 보병의 표적이 될 플레이어(2인 게임)
corridor_type5_done     EQU    $336F   ; 1 = 하나뿐인 종류 5 보병을 이미 내보냄
continue_digit          EQU    $3391   ; 컨티뉴 화면에 표시되는 숫자, 10-0
continue_digit_timer    EQU    $3392   ; 이 숫자의 남은 프레임
spawn_points            EQU    $33A0   ; $18 바이트 기록 12 개의 가운데(X): 0-5 왼쪽; -$0C x, -$0A y, -3 방향, +4 유형, +5 타이머. 통로에서는 바이트 0이 카운터
spawn_point0_timer      EQU    $33A5
spawn_point1_timer      EQU    $33BD
spawn_row_new           EQU    $341F   ; 맵 A의 열을 그렸음, BC40 에서 검사
spawn_points_right      EQU    $3430   ; spawn_points 의 기록 6-11, 오른쪽
big_obj_index           EQU    $34B8   ; big_obj_list 의 다음 항목
spawn_type_count        EQU    $34C8
K1_SPRITES1             EQU    $3800
spawn_list_pos          EQU    $3B00   ; 스크롤에 따라 진행하는 적 목록의 다음 항목
spawn_x                 EQU    $3B02   ; 다음 enemy_spawn 의 x, 9비트, 모니터 가로
spawn_y                 EQU    $3B04   ; 다음 enemy_spawn 의 y, 9비트, 모니터 세로
spawn_type              EQU    $3B06
spawn_layout            EQU    $3B07
spawn_slots             EQU    $3B08
blast_step              EQU    $3B09   ; 종류 8-B가 이미 교체한 배경 조각 수
eshoot_total            EQU    $3B0A   ; eshoot_step 의 탄을 센다. 쓰기만 하고 읽는 곳 없음
pair_dead               EQU    $3B0B   ; 유형 2D: 두 보스 가운데 이미 파괴된 수
player_died             EQU    $3B0C   ; 목숨을 잃은 플레이어 번호 + 1, 9488 에서 설정
eshoot_by_dir           EQU    $3B0D   ; 0이 아니면 이 종류의 탄 오프셋이 방향에 따라 달라진다
stage3_color_done       EQU    $3B0E
enemy_color_timer       EQU    $3B10   ; 적 공용 색 순환: 남은 프레임
enemy_color_index       EQU    $3B11
enemy_color_value       EQU    $3B12
enemy_color_ptr         EQU    $3B14
enemy_color_done        EQU    $3B16   ; 0 아님 = 이번 프레임에 순환을 이미 진행함
maze_room_new           EQU    $3B17   ; 다른 방이 표시되는 프레임에 켜진다
maze_boss_new           EQU    $3B18   ; 핵이 있는 기지 방(칸 바이트 b7)에 들어가면 설정. CDEC 에 적을 배치하라고 알린다
still_stage_new         EQU    $3B19   ; 고정 화면 스테이지가 시작되면 설정
maze_view               EQU    $3B1A   ; 표시된 방 그림의 번호, 0-22
base_timer_tens         EQU    $3B1B   ; 초의 십의 자리, 다음 바이트는 일의 자리
base_timer_ones         EQU    $3B1C
base_timer_frames       EQU    $3B1D
room_time_up            EQU    $3B1E   ; 0 아님 = 카운트다운이 끝났다
base_timer_min          EQU    $3B1F
core_active             EQU    $3B20   ; 핵 방의 전기 울타리가 켜져 있음
core_state              EQU    $3B21   ; 표 F2E9 의 인덱스
core_unused             EQU    $3B22   ; 한 번 쓰고, 읽는 곳 없음
core_anim_time          EQU    $3B23
core_anim_ptr           EQU    $3B24
burst_count             EQU    $3B28   ; 한 번에 연달아 쏘는 탄 수, E017 에서 비교
kill_all_enemies        EQU    $3B2C   ; 0 아님 = 모든 적이 점수와 소리 없이 죽는다
boss_dead               EQU    $3B2D   ; 보스 적이 죽으면 설정
bg_scroll_y_dist        EQU    $3B30   ; 맵 B가 y로 스크롤된 거리
bg_scroll_x_dist        EQU    $3B32   ; 맵 B가 x로 스크롤된 거리
bg_next_row             EQU    $3B34
bg_next_col             EQU    $3B36
bg_scroll_dx            EQU    $3B38
bg_scroll_dy            EQU    $3B39
bg_scroll_x_next        EQU    $3B3A
bg_scroll_y_next        EQU    $3B3C
k2_scroll_x             EQU    $3B3E   ; 인터럽트가 K2_CTRL0 에 쓴다
k2_scroll_y             EQU    $3B40   ; 인터럽트가 K2_CTRL2 에 쓴다
bg_scroll_x_want        EQU    $3B42   ; 8.8 고정소수점
bg_scroll_y_want        EQU    $3B44   ; 8.8 고정소수점
map_b_ptr               EQU    $3B46
lift_right_go           EQU    $3B48   ; 오른쪽 승강기에 오른 플레이어 수
lift_right_speed        EQU    $3B49   ; 워드
lift_left_go            EQU    $3B4B   ; 왼쪽 승강기에 오른 플레이어 수
lift_left_speed         EQU    $3B4C   ; 워드
lifts_done              EQU    $3B4E   ; 화면을 벗어난 승강기(유형 22, 23)의 수
small_targets_dead      EQU    $3B4F   ; 파괴된 유형 25 표적의 수. 4개면 유형 15 와 2D 가 열린다
boss_rate               EQU    $3B50   ; 유형 15 와 2D: 0-15, 시간이 갈수록 커지고 발사 지연을 줄인다
boss_rate_timer         EQU    $3B51   ; 워드, boss_rate 의 다음 단계까지의 프레임
burst_shot_ptr          EQU    $3B53   ; -> 3바이트: 탄 기록의 종류, 상태, +2 플래그
burst_offset_ptr        EQU    $3B55   ; -> x, y 오프셋 바이트, 탄마다 한 쌍
burst_dir_ptr           EQU    $3B57   ; -> 방향 0-15, 탄마다 1바이트
lift_sound_on           EQU    $3B59   ; 0이 아니면 소리 $4B 를 이미 요청했다
repl_layer_end          EQU    $3B5A   ; 바꾸는 타일 RAM의 끝
repl_index              EQU    $3B5C   ; FB36 의 항목; b7 = 칩 2의 레이어
spawn_last              EQU    $3B5D   ; 마지막 enemy_spawn 이 만든 기록
type34_dying            EQU    $3B5F   ; 유형 34 가 폭발하는 동안 설정: 유형 35 도 모두 죽는다
two_players             EQU    $3B60   ; 1 = 두 플레이어 모두 게임 중
weapon_bits             EQU    $3B61   ; 살아 있는 플레이어들의 무기 번호를 OR한 값, b0 은 0
spawning_off            EQU    $3B62   ; 0이 아니면 새 보병 없음(B9D4, BA3B, BACC, BD39 에서 검사; D19D, DA2B, E629 에서 설정, 종류 $41 이 전환)
stage6_section          EQU    $3B63   ; 스테이지 6에서 지금까지 한 팔레트 변경 수
homing_off              EQU    $3B64   ; 보이지 않는 유형 42 가 전환: 유형 40 / 2E 탄이 곧장 날아간다
color_anim_tab          EQU    $3B80   ; 3바이트 기록 64 개: 남은 프레임(0 = 꺼짐), 뱅크 B의 포인터. 칩 1에 32 개, 칩 2에 32 개
diff_level              EQU    $3FC0   ; 진행 난이도, 0-15
random_state            EQU    $3FC1
diff_floor              EQU    $3FC2   ; diff_level 의 하한, 더 느리게 오른다
dip_difficulty          EQU    $3FC3   ; 0 쉬움 .. 3 가장 어려움
diff_timer              EQU    $3FC4   ; diff_level 이 오를 때까지의 프레임
diff_floor_timer        EQU    $3FC6   ; diff_floor 가 오를 때까지의 프레임
dip_difficulty_x2       EQU    $3FC8
stage6_sect1_done       EQU    $3FC9
stage6_sect2_done       EQU    $3FCA
stage6_sect3_done       EQU    $3FCB
stage6_at_6fe           EQU    $3FCC   ; 스크롤 거리 $6FE에서 설정
stage6_at_10fe          EQU    $3FCD   ; 스크롤 거리 $10FE에서 설정
ending_step             EQU    $3FE0   ; $F344 의 인덱스, 0 = 꺼짐
finale_timer            EQU    $3FE1
fade_ptr                EQU    $3FE2   ; 검은색으로 페이드할 다음 색
fade_all_black          EQU    $3FE4   ; 이번 훑기의 모든 색이 검은색인 동안 1로 남음
K2_COLOR_A              EQU    $4000
K2_TILE_A               EQU    $4400
K2_WORK                 EQU    $4800
k2_ram_4C00             EQU    $4C00   ; 종류 맵 뒤의 작업 RAM; 855A 에서 지워진다
k2_ram_4C02             EQU    $4C02
K2_SPRITES0             EQU    $5000
K2_SPRITES1             EQU    $5800
weapon_store            EQU    $5B00   ; 플레이어마다 2바이트: 무기, 배리어 시간; 스테이지가 바뀌어도 남는다
exit_players            EQU    $5B04   ; 스테이지 끝에서 화면을 떠난 플레이어, b0 플레이어 1, b1 플레이어 2
room_exit_dir           EQU    $5B05   ; 플레이어가 방을 떠나는 방향 0-7, 0 = 없음
walk_away_step          EQU    $5B06   ; $9CB2의 인덱스
room_move_timer         EQU    $5B07   ; 다음 방에 들어가는 동안 $18 에서 0까지 줄어든다
room_exit_heading       EQU    $5B08   ; 다음 방의 맵 방향 0-3
demo_p2_delay           EQU    $5B0E   ; 플레이어 2가 데모에 들어올 때까지 프레임 수
IO_BANKSWITCH           EQU    $7000
