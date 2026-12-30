;==============================================================================
; 엘리베이터 액션 (Elevator Action, 타이토 1983) 본체 Z80 프로그램
; ROM: ba3__01.2764.ic1 ~ ba3__04-1.2764.ic6 (0000h~7FFFh, 32KB)
;
; 조립: pasmo --bin elevator_main.asm main.bin   (build.sh 가 원본 롬 파일로 나누고 대조한다)
; 이 소스는 원본과 한 바이트도 다르지 않게 조립된다.
;
; 읽는 법
;   - 오른쪽 주석의 앞 네 자리는 그 명령이 놓이는 주소다.
;   - "쓰는 곳" 은 그 루틴을 부르거나 그리로 뛰는 루틴이다.
;   - (추측) 이라고 적은 것은 코드만으로 확인하지 못한 풀이다.
;   - [보호 장치] [숨은 코드] [안 쓰임] [버그] [찌꺼기] [눈속임] 으로 찾으면 숨은 요소가 모두 나온다.
;   - 틱: 게임의 한 박자. 게임 중에는 화면 4장마다, 1초에 약 15번이다.
;   - 층 번호는 화면에 나오는 층수가 아니라 프로그램 안의 번호다(0 = 지하).
;
; 기판
;   본체 Z80 4MHz, 사운드 Z80 3MHz, 보호칩 MC68705P3, 소리 칩 AY-3-8910 네 개
;   화면은 타일맵 세 장과 스프라이트 32개. 타일 그림은 롬에서 9000h~BFFFh 의 램으로 옮겨 쓴다.
;
; 메모리 지도
;   0000h~7FFFh  롬
;   8000h~87FFh  작업 램(보호칩이 준 코드 네 조각도 여기서 돈다)
;   8800h, 8801h 보호칩 자료, 상태
;   9000h~BFFFh  글자 모양 램
;   C400h~C7FFh  타일맵 1 (글자)          C800h~CBFFh  타일맵 2 (건물)
;   CC00h~CFFFh  타일맵 3 (엘리베이터)    D000h~D05Fh  열 스크롤
;   D100h~D17Fh  스프라이트               D200h~D27Fh  팔레트
;   D300h~D60Fh  화면 우선순위, 충돌, 스크롤, 조작, 소리 명령, 워치독
;
; 전체 흐름
;   reset > 램, 롬 검사 > 보호칩 인사 > 제목, 동전 안내, 데모를 되풀이
;   시작 버튼 > 옥상 장면 > stage_loop (한 틱마다 stage_tick) > 지하 도착 > 도주 차 > 다음 라운드
;   38h 인터럽트(화면 주사, 60Hz)가 화면을 옮기고 소리와 보호칩을 돌본다.
;==============================================================================

;------------------------------------------------------------------------------
; 작업 램 (8000h~87FFh)
;------------------------------------------------------------------------------
last_ai_delay    equ 8000h        ; 직전에 정한 적의 대기 시간
scroll_fine      equ 8001h        ; 세로 스크롤의 화소 단위 나머지(0~7)
scroll_row       equ 8002h        ; 화면 맨 아래 줄이 그 층의 몇째 타일 줄인지(0~5)
scroll_floor     equ 8003h        ; 화면 맨 아래에 걸린 층 번호
scroll_delta     equ 8004h        ; 이번 틱에 화면이 움직인 양(+2 위로, -2 아래로, 0 정지)
scroll_colval    equ 8005h        ; 타일맵 세로 스크롤 레지스터(열 32개)에 줄 값
maprow_vram      equ 8006h        ; 새로 드러난 지도 한 줄을 쓸 화면 메모리 주소
maprow_new       equ 8007h        ; 이번에 새 지도 줄을 준비했는지(1 이면 화면 주사 때 복사)
maprow_buf       equ 8008h        ; 새로 드러난 지도 한 줄(타일 32개)의 임시 저장소
scroll_top       equ 8028h        ; 화면 맨 위의 건물 높이(화소)
scroll_bottom    equ 802ah        ; 화면 맨 아래의 건물 높이(화소)
start_floor      equ 802ch        ; 시작하거나 되살아날 층
basement_shaft   equ 802dh        ; 지하로 내려가는 엘리베이터가 있는 통로 번호(0~5)
reg_prev         equ 802eh        ; 총알 구역 검사: 왼쪽 옆 구역의 종류
reg_left         equ 802fh        ; 총알 구역 검사: 지금 구역의 왼쪽 경계 x
reg_kind         equ 8030h        ; 총알 구역 검사: 지금 구역의 종류(0~10 엘리베이터 통로 번호, 0B 벽, 0C 복도)
reg_right        equ 8031h        ; 총알 구역 검사: 지금 구역의 오른쪽 경계 x
reg_next         equ 8032h        ; 총알 구역 검사: 오른쪽 옆 구역의 종류
car_seq          equ 8033h        ; 도주 차 연출의 진행 칸(0 없음, FF 끝)
car_frame        equ 8034h        ; 도주 차 그림 번호(0 대기, 1~2 출발 떨림, 3 회전, 4 되돌아옴, 6~7 방향 바꿈)
car_x            equ 8035h        ; 도주 차의 가로 위치
car_phase        equ 8036h        ; 도주 차 구간 안의 위치(음수면 그 구간)
bonus_text1      equ 8037h        ; 지하 바닥에 깔리는 BONUS 큰 글자 윗줄 버퍼
bonus_text1_num  equ 803ch        ; 보너스 숫자 윗줄 자리
bonus_text1_end  equ 8040h        ; 보너스 숫자 윗줄의 마지막 자리
bonus_text2      equ 8041h        ; BONUS 큰 글자 아랫줄 버퍼
ram_smoke_tile   equ 805bh        ; [보호칩이 준 코드] 자동차 매연 타일이 옅어지는 단계를 정한다
ram_smoke_grow   equ 8071h        ; [보호칩이 준 코드] 자동차 매연 타일이 짙어지는 단계를 정한다
mcu_dl1_idx      equ 8080h        ; 보호칩에서 받는 첫째 램 코드(37바이트)의 진행 번호. 비트6 이 서면 다 받음
elev_ctl         equ 8081h        ; 통로 7개의 엘리베이터 조종값 쌍(속도, 대기 시간)
elev_ctl_s3      equ 8087h        ; 3번 통로 조종값(속도)
elev_ctl_s3w     equ 8088h        ; 3번 통로 조종값(대기)
elev_req         equ 8097h        ; 엘리베이터 이동 명령 모음(80h 는 명령 없음)
elev_req3        equ 809ah        ; 엘리베이터 3번부터의 이동 명령
elev_req7        equ 809eh        ; 엘리베이터 7번의 이동 명령(0번과 같은 통로)
elev_req8        equ 809fh        ; 엘리베이터 8~10번의 이동 명령(3~5번과 같은 통로)
credits          equ 80a2h        ; 크레딧 수
coin_cnt_a       equ 80a3h        ; 왼쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
coin_cnt_b       equ 80a4h        ; 오른쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
coinage_a        equ 80a5h        ; 왼쪽 투입구 요금(필요한 동전 수, 주는 크레딧 수)
coinage_b        equ 80a7h        ; 오른쪽 투입구 요금(필요한 동전 수, 주는 크레딧 수)
frames_per_tick  equ 80a9h        ; 게임 한 틱에 쓰는 화면 주사 횟수
frame_countdown  equ 80aah        ; 다음 틱까지 남은 화면 주사 횟수
tick_wait        equ 80abh        ; 주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다(동기 신호)
screen_mode      equ 80ach        ; 화면 상태 번호(인터럽트의 분기 번호)
opendoor1        equ 80adh        ; 열려 있는 문 1 의 상태(8바이트)
opendoor1_floor  equ 80afh        ; 열려 있는 문 1 의 층
opendoor1_timer  equ 80b2h        ; 열려 있는 문 1 의 시간(FF 는 비어 있음)
opendoor2        equ 80b5h        ; 열려 있는 문 2 의 상태(8바이트)
opendoor2_floor  equ 80b7h        ; 열려 있는 문 2 의 층
opendoor2_timer  equ 80bah        ; 열려 있는 문 2 의 시간(FF 는 비어 있음)
tilelist         equ 80bdh        ; 다음 화면 주사 때 고칠 타일 목록(문, 글자)
tilelist_ptr     equ 80edh        ; 타일 목록의 쓰기 위치
door_spr_ptr     equ 80efh        ; 지금 그리는 문 스프라이트 두 칸의 주소
spr_player       equ 80f1h        ; 주인공 스프라이트 두 칸(우선순위, x, y, 속성, 그림)
spr_player_x     equ 80f2h        ; 주인공 스프라이트의 x
spr_player_attr  equ 80f4h        ; 주인공 스프라이트의 속성
spr_player_low   equ 80f6h        ; 주인공 아랫몸 스프라이트
spr_enemy        equ 80fbh        ; 적 스프라이트 네 명분(두 칸씩)
spr_bullet       equ 8123h        ; 총알 스프라이트 일곱 칸
spr_bullet3      equ 812dh        ; 셋째 총알 칸부터
spr_bullet4      equ 8132h        ; 넷째 총알 칸(적의 총알)부터
spr_car1         equ 8146h        ; 도주 차 왼쪽 스프라이트
spr_car2         equ 814bh        ; 도주 차 오른쪽 스프라이트
spr_door         equ 8150h        ; 열린 문 1 의 스프라이트 두 칸
spr_door_code    equ 8154h        ; 열린 문 1 의 그림 번호
spr_door1b       equ 8155h        ; 열린 문 1 의 아래 칸
spr_door2        equ 815ah        ; 열린 문 2 의 스프라이트 두 칸
spr_door2_code   equ 815eh        ; 열린 문 2 의 그림 번호
spr_door2b       equ 815fh        ; 열린 문 2 의 아래 칸
spr_lamp         equ 8164h        ; 떨어지는 전등 또는 에스컬레이터 덮개 스프라이트
spr_lamp_y       equ 8166h        ; 떨어지는 전등의 y
spr_sorted       equ 8169h        ; 우선순위로 줄 세운 하드웨어 스프라이트 목록(4바이트씩 24칸)
spr_sorted_x3    equ 8176h        ; 전기 충격(틸트) 화면을 지울 때 쓰는 자리
copyright_calc   equ 8194h        ; 저작권 글자 합을 엉뚱한 자리에서 빼서 찾는 기준점(실제 목표는 81CD)
copyright_chars  equ 81c9h        ; 제목 화면에서 베껴 둔 T A I T O 다섯 글자(+53h)
wall_table0      equ 81ceh        ; 지하층의 벽 표(본체 롬 표는 1층부터라 램에 따로 만든다)
rng              equ 81d6h        ; 난수 상태(16비트)
flip             equ 81d8h        ; 화면 뒤집기 상태
gfx_set          equ 81d9h        ; 현재 불러온 그림 묶음(0 게임, 1 제목)
lamps            equ 81dah        ; 층별 전등(8층부터 30층까지. 비트0 왼쪽, 비트1 오른쪽이 켜져 있음)
lamps_l11        equ 81ddh        ; 11층 전등
lamps_l20        equ 81e6h        ; 20층 전등
door_exist       equ 81f1h        ; 층별로 문이 있는 자리 비트맵(비트7 이 0번 문, 비트0 이 7번 문)
red_door         equ 8210h        ; 층별 빨간 문의 번호(8 은 없음)
red_door_30      equ 822eh        ; 30층의 빨간 문 번호
wait_cnt         equ 822fh        ; 안내 화면의 남은 시간
stage_time       equ 8231h        ; 스테이지 경과 시간의 아래 바이트
stage_time_hi    equ 8232h        ; 스테이지 경과 시간의 위 바이트(10h 이상이면 경보)
tick_speed       equ 8233h        ; 한 틱의 화면 주사 횟수 원본(4)
lives            equ 8234h        ; 남은 목숨
num_players      equ 8235h        ; 플레이어 수(1 또는 2)
cur_player       equ 8236h        ; 현재 플레이어(0 또는 1)
round            equ 8237h        ; 현재 라운드(0 부터)
elev_snd_state   equ 8238h        ; 엘리베이터 소리 상태
prev_buttons     equ 823ah        ; 직전 틱의 버튼(새로 눌린 것만 골라내는 데 쓴다)
demo_mode        equ 823bh        ; 데모 상태(0 사람이 조작, 2 데모 재생, 1 은 개발용 녹화)
demo_ptr         equ 823ch        ; 데모 입력 기록의 읽는 위치
lamp_floor       equ 823eh        ; 떨어지는 전등의 층
lamp_height      equ 823fh        ; 떨어지는 전등의 높이
lamp_state       equ 8240h        ; 떨어지는 전등의 상태(0 없음, 1 떨어지는 중, 2 깨짐)
lamp_x           equ 8241h        ; 떨어지는 전등의 x
blackout         equ 8242h        ; 정전 남은 시간(0 이면 불이 켜져 있음)
lamp_killed      equ 8243h        ; 이번에 떨어진 전등에 적이 맞았는지
credits_after_start equ 8244h     ; 직전 1인용 시작 뒤에 남은 크레딧 수(숨은 글자의 조건)
secret_flag      equ 8245h        ; 시작 버튼마다 숨은 루틴을 한 번만 부르게 하는 표시(0 이면 아직 안 부름)
secret_jump      equ 8246h        ; 램에 만들어 둔 두 바이트 코드 DD E9 (jp (ix)). 숨은 루틴으로 건너뛰는 발판
secret_target    equ 8248h        ; 숨은 코드 쪽 주소(2F1Fh)를 담는 자리
resume_flag      equ 824ah        ; 두 번째 플레이어가 이어서 하는 중인지
coin_prev1       equ 824bh        ; 직전 동전 입력(왼쪽, 오른쪽)
coin_prev2       equ 824ch        ; 직전 서비스 동전 입력
ctl_shadow       equ 824dh        ; 제어 포트 D50E 에 마지막으로 쓴 값
dsw1             equ 824eh        ; 딥스위치 1(뒤집어 켜짐이 1)
dsw2             equ 824fh        ; 딥스위치 2(뒤집어 켜짐이 1. 동전 요금)
dsw3             equ 8250h        ; 딥스위치 3(뒤집어 켜짐이 1)
demo_no          equ 8251h        ; 다음에 보여 줄 데모 번호(0~2)
start_lives      equ 8252h        ; 시작 목숨 수(딥스위치에서 +2)
save_player      equ 8253h        ; 쉬고 있는 플레이어의 저장 공간
score_p2         equ 8254h        ; 2번 플레이어 점수
save_player_5e   equ 82b1h        ; 저장 공간 안쪽 주소(여기에 44h 를 더해 82F5 를 가리키는 눈속임)
tilt_flag        equ 82eah        ; 틸트 처리 중
scream_t         equ 82ebh        ; 비명 소리 재생 제한 시간(적)
fall_t           equ 82ech        ; 비명 소리 재생 제한 시간(주인공)
door_stay        equ 82edh        ; 문 안에 머무는 시간
lever_prev       equ 82eeh        ; 주인공이 직전에 넣은 위아래 조작
lever_hold       equ 82efh        ; 위아래 조작을 이어서 누른 틱 수
lever_delay      equ 82f0h        ; 손잡이가 듣기까지 눌러야 하는 틱 수(경보가 울리면 최대 12 로 늘어난다)
service_t        equ 82f1h        ; 서비스 동전 신호 길이
chk3_ptr         equ 82f2h        ; 셋째 검사합의 읽는 위치
chk3_sum         equ 82f4h        ; 셋째 검사합의 누적값
tamper_crash     equ 82f5h        ; 셋째 검사에서 걸리면 44h. 스테이지 끝에서 프로그램을 고장 낸다
bullet_timer     equ 82f6h        ; 총알 칸 일곱 개의 발사 불꽃 시간
bullet_timer2    equ 82f8h        ; 셋째 총알 칸의 불꽃 시간부터
bullets          equ 82fdh        ; 총알 일곱 개(8바이트씩)
bullets_state    equ 82ffh        ; 첫 총알의 상태
bullet_no        equ 8335h        ; 처리 중인 총알 번호
bullet_spr       equ 8336h        ; 처리 중인 총알의 스프라이트 주소
bullet_x         equ 8338h        ; 처리 중인 총알의 새 x
bullet_hit       equ 8339h        ; 총알이 무엇에 맞았는지(0 없음, 1 사람, 3 전등, 4 벽이나 엘리베이터)
bullet_target    equ 833ah        ; 총알에 맞은 상대의 구조체 주소
intro_cnt        equ 833ch        ; 옥상 침투 장면의 단계 시간
intro_erase      equ 833dh        ; 옥상 침투 장면에서 줄을 지우는 단계
intro_spr        equ 833eh        ; 옥상 침투 장면의 스프라이트(4바이트씩)
intro_spr2       equ 8342h        ; 옥상 침투 장면의 둘째 스프라이트
rope_vram1       equ 8346h        ; 새로 그릴 줄 타일 1 의 화면 주소
rope_tile1       equ 8348h        ; 새로 그릴 줄 타일 1 의 번호
rope_vram2       equ 8349h        ; 새로 그릴 줄 타일 2 의 화면 주소
rope_tile2       equ 834bh        ; 새로 그릴 줄 타일 2 의 번호
bullet_speed     equ 834ch        ; 적 총알의 속도
score            equ 834dh        ; 현재 플레이어 점수(BCD 3바이트, 낮은 자리부터)
hiscore          equ 8350h        ; 최고 점수(BCD 3바이트)
score_text       equ 8353h        ; 점수 줄에 찍을 글자 버퍼
score_text_p1    equ 8358h        ; 1번 점수 글자의 마지막 자리
score_text_hi    equ 8362h        ; 최고 점수 글자의 마지막 자리
score_text_p2    equ 836ch        ; 2번 점수 글자의 마지막 자리
stage_bonus      equ 836dh        ; 스테이지 보너스(BCD 3바이트)
extra_score      equ 8370h        ; 보너스 목숨을 주는 점수(BCD 3바이트)
extra_given      equ 8373h        ; 보너스 목숨을 이미 받았는지
enemy_skill      equ 8374h        ; 적의 실력(0~15)
spawn_delay      equ 8375h        ; 적이 다시 나오기까지의 시간
shot_alert       equ 8376h        ; 주인공이 총을 쏜 뒤 적들이 경계하는 남은 시간
enemy_per_floor  equ 8377h        ; 주인공 층을 기준으로 위, 같은, 아래 층에 있는 적의 수
floor_limit      equ 837ah        ; 한 층에 나올 수 있는 적의 수(시간이 갈수록 1, 2, 3)
max_enemies      equ 837bh        ; 동시에 나오는 적의 수(3 또는 4)
same_floor_p     equ 837ch        ; 경계 중에 적이 주인공과 같은 층에서 나올 확률(256분의 몇)
elev             equ 837dh        ; 엘리베이터 11대(8바이트씩)
elev_floor0      equ 837eh        ; 첫 엘리베이터의 층
elev_x0          equ 8381h        ; 첫 엘리베이터의 왼쪽 x
elev_double0     equ 8383h        ; 첫 엘리베이터가 2단인지
elev_cmd0        equ 8384h        ; 첫 엘리베이터에 내린 명령
elev2            equ 838dh        ; 둘째 줄 엘리베이터
elev3_floor      equ 8396h        ; 넷째 엘리베이터의 층
elev3_cmd        equ 839ch        ; 넷째 엘리베이터의 명령
elev6            equ 83adh        ; 일곱째 엘리베이터
elev7_floor      equ 83b6h        ; 여덟째 엘리베이터의 층
elev7_cmd        equ 83bch        ; 여덟째 엘리베이터의 명령
elev8_floor      equ 83beh        ; 아홉째 엘리베이터의 층
elev8_cmd        equ 83c4h        ; 아홉째 엘리베이터의 명령
elev9_floor      equ 83c6h        ; 열째 엘리베이터의 층
elev9_cmd        equ 83cch        ; 열째 엘리베이터의 명령
elev10           equ 83cdh        ; 열한째 엘리베이터
elev10_floor     equ 83ceh        ; 열한째 엘리베이터의 층
elev10_cmd       equ 83d4h        ; 열한째 엘리베이터의 명령
elevdraw         equ 83d5h        ; 엘리베이터 그리기 상태 11대분(21바이트씩)
elevdraw_speed0  equ 83e1h        ; 첫 엘리베이터의 실제 속도 칸
elevdraw3_c      equ 8420h        ; 엘리베이터 3 그리기 상태의 속도 칸
elevdraw7_c      equ 8474h        ; 엘리베이터 7 그리기 상태의 속도 칸
elevdraw8_c      equ 8489h        ; 엘리베이터 8 그리기 상태의 속도 칸
elevdraw9_c      equ 849eh        ; 엘리베이터 9 그리기 상태의 속도 칸
elevdraw10       equ 84a7h        ; 엘리베이터 10 그리기 상태
elevdraw10_c     equ 84b3h        ; 엘리베이터 10 그리기 상태의 속도 칸
elev_tilelist    equ 84bch        ; 엘리베이터를 다시 그릴 타일 목록
edraw_row        equ 850ch        ; 엘리베이터 그리기 임시값: 화면 줄
edraw_cnt        equ 850dh        ; 엘리베이터 그리기 임시값: 남은 줄 수
edraw_idx        equ 850eh        ; 처리 중인 엘리베이터 번호
edraw_ptr        equ 850fh        ; 엘리베이터 타일 목록의 쓰기 위치
edraw_ctl        equ 8511h        ; 처리 중인 엘리베이터의 조종값 주소
shaft_scroll     equ 8513h        ; 엘리베이터 통로 7개의 세로 스크롤 값
player           equ 851ah        ; 주인공 구조체
enemy1           equ 853ah        ; 적 1 구조체
enemy2           equ 855ah        ; 적 2 구조체
enemy3           equ 857ah        ; 적 3 구조체
enemy4           equ 859ah        ; 적 4 구조체
actor_no         equ 85bah        ; 처리 중인 인물 번호(0 주인공, 1~4 적)
actor_spr        equ 85bbh        ; 처리 중인 인물의 스프라이트 주소
actor_bullet     equ 85bdh        ; 처리 중인 인물의 총알 칸 주소
overlay_spr      equ 85bfh        ; 에스컬레이터 덮개 스프라이트 주소
chk2_ptr         equ 85c1h        ; 둘째 검사합의 읽는 위치
chk2_ptr_hi      equ 85c2h        ; 둘째 검사합 위치의 위 바이트
chk2_sum         equ 85c3h        ; 둘째 검사합의 누적값
tamper_rom       equ 85c4h        ; 둘째 검사에서 걸리면 33h. 정전이 풀릴 때 무료 플레이로 바뀐다
tilt_t           equ 85c5h        ; 틸트 뒤 남은 시간
mcu_dl2_idx      equ 85c6h        ; 보호칩에서 받는 둘째 램 코드(64바이트)의 진행 번호
mcu_dl2_buf      equ 85c7h        ; 둘째 램 코드가 놓이는 자리
ram_press_prone  equ 85cfh        ; [보호칩이 준 코드] 엎드릴 때까지 아래 버튼을 누른다
ram_press_crouch equ 85efh        ; [보호칩이 준 코드] 앉은 자세가 될 때까지 위나 아래 버튼을 누른다
logo_pos         equ 8607h        ; 처리 중인 로고 글자의 위치
logo_spd         equ 8608h        ; 처리 중인 로고 글자의 속도
logo_vram        equ 8609h        ; 처리 중인 로고 글자의 화면 주소
logo_tiles       equ 860bh        ; 처리 중인 로고 글자의 타일 표 주소
logo_out         equ 860dh        ; 로고 그리기 목록의 쓰기 위치
logo_list        equ 860fh        ; 로고 그리기 목록 8칸(타일 표 주소, 화면 주소)
logo_list7       equ 862bh        ; 로고 그리기 목록의 마지막 칸(8642h 를 숨겨 가리키는 기준점으로도 쓴다)
logo_state       equ 862fh        ; 로고 글자 8개의 상태(속도, 위치)
logo_state_end   equ 863eh        ; 로고 상태 배열의 끝
title_t          equ 863fh        ; 제목 화면의 진행 시간
title_phase      equ 8640h        ; 제목 화면의 단계
death_music      equ 8641h        ; 죽는 순간 배경음악을 이미 껐는지
tamper_text      equ 8642h        ; 저작권 글자가 바뀌었으면 0 이 아닌 값
msg_wait         equ 8643h        ; 안내 글자를 보여 줄 남은 시간
msg_kind         equ 8645h        ; 안내 글자의 종류
msg_which        equ 8646h        ; GAME OVER 에 플레이어 번호를 붙일지
mcu_key          equ 8647h        ; 보호칩 통신의 암호 열쇠(주고받을 때마다 바뀐다)
mcu_beat         equ 8648h        ; 보호칩에 보내는 심장박동 값
noise8           equ 8649h        ; 안 쓰이는 잡음 루틴의 상태
snd_ch           equ 8700h        ; 배경음악 채널 구조체(96바이트)
snd_wr           equ 8760h        ; 배경음악 명령 대기열의 쓰는 위치
snd_rd           equ 8761h        ; 배경음악 명령 대기열의 읽는 위치
snd_queue        equ 8762h        ; 배경음악 명령 대기열(16칸)
snd_chleft       equ 8772h        ; 음악 처리에서 남은 채널 수
snd_ffcmd        equ 8773h        ; FF 명령을 받았다는 표시(읽는 곳이 없음)
snd_reg          equ 8774h        ; 음악 처리에서 보고 있는 AY 레지스터 번호
snd_ixsave       equ 8775h        ; 음악 처리에서 IX 를 잠시 넣어 두는 곳
snd_mask_lo      equ 8777h        ; 이번에 바꿀 AY 레지스터 0~7 비트
snd_mask_hi      equ 8778h        ; 이번에 바꿀 AY 레지스터 8~15 비트
snd_request      equ 8779h        ; 다음에 틀 배경음악(FF 는 없음)

;------------------------------------------------------------------------------
; 보호칩 창구 (8800h~)
;------------------------------------------------------------------------------
MCU_DATA         equ 8800h        ; 보호칩 자료 창구
MCU_STAT         equ 8801h        ; 보호칩 상태(비트0 받을 준비됨, 비트1 보낸 값 있음)

;------------------------------------------------------------------------------
; 화면 메모리 (9000h~D3FFh)
;------------------------------------------------------------------------------
CHRAM            equ 9000h        ; 글자 모양 램(그림 롬에서 베껴 온다)
VRAM_BASE        equ 0c000h       ; 타일맵 바로 앞의 빈 영역
VRAM_TXT         equ 0c400h       ; 타일맵 1(점수와 글자 층)
VRAM_MAP         equ 0c800h       ; 타일맵 2(건물 층)
VRAM_ELEV        equ 0cc00h       ; 타일맵 3(엘리베이터 칸이 그려지는 층)
COLSCR           equ 0d000h       ; 열마다의 세로 스크롤(타일맵 3장 x 32열)
SPRRAM           equ 0d100h       ; 스프라이트 램
PALETTE          equ 0d200h       ; 팔레트 램(한 색에 2바이트)
PRIORITY         equ 0d300h       ; 층의 앞뒤 순서

;------------------------------------------------------------------------------
; 입출력 포트 (D400h~)
;------------------------------------------------------------------------------
GFX_DATA         equ 0d404h       ; 그림 롬에서 한 바이트 읽기(주소가 저절로 늘어난다)
IN_P1            equ 0d408h       ; 1번 플레이어 조작(누르면 0)
IN_P2            equ 0d409h       ; 2번 플레이어 조작(누르면 0)
IN_DSW1          equ 0d40ah       ; 딥스위치 1
IN_SYS           equ 0d40bh       ; 동전과 시작 버튼(누르면 0)
IN_MISC          equ 0d40ch       ; 서비스 동전(비트4), 틸트(비트5)
AY0_ADDR         equ 0d40eh       ; 0번 소리 칩 레지스터 번호
AY0_DATA         equ 0d40fh       ; 0번 소리 칩 자료
SCR1_X           equ 0d500h       ; 타일맵 1 가로 스크롤
SCR1_Y           equ 0d501h       ; 타일맵 1 세로 스크롤
SCR2_X           equ 0d502h       ; 타일맵 2(건물) 가로 스크롤
SCR2_Y           equ 0d503h       ; 타일맵 2(건물) 세로 스크롤
SCR3_X           equ 0d504h       ; 타일맵 3(엘리베이터) 가로 스크롤
SCR3_Y           equ 0d505h       ; 타일맵 3(엘리베이터) 세로 스크롤
COLBANK1         equ 0d506h       ; 타일맵 1, 2 의 색 묶음
COLBANK2         equ 0d507h       ; 타일맵 3 과 스프라이트의 색 묶음
COLL_CLR         equ 0d508h       ; 충돌 기록 지우기
GFX_ADDR         equ 0d509h       ; 그림 롬 읽기 주소
SND_CMD          equ 0d50bh       ; 사운드 CPU 에 보내는 명령
WATCHDOG         equ 0d50dh       ; 워치독 초기화
CONTROL          equ 0d50eh       ; 제어 포트(비트0 동전 투입구 잠금, 비트1 소리 켬, 비트7 롬 뱅크)
VIDMODE          equ 0d600h       ; 화면 켜기와 뒤집기

;------------------------------------------------------------------------------
; 인물 구조체(주인공 851Ah, 적 네 명 853Ah~). 한 명에 32바이트
;------------------------------------------------------------------------------
ACT_XL           equ 00h          ; 왼쪽 x
ACT_XR           equ 01h          ; 오른쪽 x
ACT_TOP          equ 02h          ; 머리 높이(발에서 잰 값)
ACT_FEET         equ 03h          ; 층 바닥에서 발까지의 높이
ACT_VIS          equ 04h          ; 보임 상태(FF 감춤)
ACT_DX           equ 05h          ; 가로 속도
ACT_LOC          equ 06h          ; 있는 곳(0 층, 1 엘리베이터 안, 2 엘리베이터 지붕, 3 통로에서 추락, 4 에스컬레이터, 5 문 안)
ACT_FLOOR        equ 07h          ; 층
ACT_ELEV         equ 08h          ; 타고 있는 엘리베이터 번호(비트7 은 2단의 아래 칸) 또는 문 번호
ACT_MOTION       equ 09h          ; 동작(0 서기, 1 걷기, 2 앉기, 3 뛰기, 4 엎드리기, 5 쓰러짐, 6 깔림, 7 발차기, 8 착지, FF 없음)
ACT_ANIM         equ 0ah          ; 동작 안의 시간
ACT_FACE         equ 0bh          ; 보는 쪽(1 오른쪽)
ACT_FRAME        equ 0ch          ; 그림 번호
ACT_INPUT        equ 0dh          ; 조작 비트(1 왼쪽, 2 오른쪽, 4 아래, 8 위, 10 점프, 20 총)
ACT_ALERT        equ 0eh          ; 경계 시간(0 이 아니면 뒤쪽도 살피고 더 잘 피한다)
ACT_AWARE        equ 0fh          ; 주인공을 알아챘는지(1 이면 공격 AI, 0 이면 순찰 AI)
ACT_TIMER        equ 10h          ; 범용 시간
ACT_BLOCK        equ 11h          ; 막힌 방향
ACT_ACTION       equ 12h          ; AI 가 고른 행동(0~7)
ACT_SKILL        equ 13h          ; 적은 실력(0~15), 주인공은 문서를 든 그림을 보여 줄 남은 시간
ACT_BLKT         equ 14h          ; 막힌 상태가 이어진 틱 수
ACT_SCRTOP       equ 15h          ; 화면 위 y
ACT_SCRBOT       equ 16h          ; 화면 아래 y
ACT_LEVER        equ 17h          ; 엘리베이터 손잡이(0 없음, 1 위, 2 아래)
ACT_TFLOOR       equ 18h          ; 가려는 층
ACT_COOL         equ 19h          ; 다음 총을 쏠 수 있을 때까지의 시간
ACT_TX           equ 1ah          ; 가려는 x
ACT_STAY         equ 1bh          ; 엘리베이터에 머물지 여부
ACT_GOAL         equ 1ch          ; 목표의 종류(3 엘리베이터, 0B 에스컬레이터, 0C 문, 0D 배회)
ACT_GDOOR        equ 1dh          ; 목표로 삼은 문
ACT_RELY         equ 1eh          ; 가려는 방향(0 위로, 1 아래로)
ACT_EXTRA        equ 1fh          ; 남는 칸
ACT_SIZE         equ 20h

;------------------------------------------------------------------------------
; 엘리베이터 구조체(837Dh~, 11대). 한 대에 8바이트
;------------------------------------------------------------------------------
ELV_OFS          equ 00h          ; 층 바닥에서 떨어진 높이
ELV_FLOOR        equ 01h          ; 현재 층
ELV_TOP          equ 02h          ; 다닐 수 있는 맨 위층
ELV_BOT          equ 03h          ; 다닐 수 있는 맨 아래층
ELV_XL           equ 04h          ; 통로 왼쪽 x
ELV_XR           equ 05h          ; 통로 오른쪽 x
ELV_DBL          equ 06h          ; 2단 엘리베이터인지
ELV_CMD          equ 07h          ; 탄 사람이 내린 명령
ELV_SIZE         equ 08h

;------------------------------------------------------------------------------
; 총알 구조체(82FDh~, 7발). 하나에 8바이트
;------------------------------------------------------------------------------
BUL_FLOOR        equ 00h          ; 층
BUL_HEIGHT       equ 01h          ; 높이
BUL_STATE        equ 02h          ; 상태(FF 없음, 0~ 날아가는 중, FB~FE 사라지는 중)
BUL_DX           equ 03h          ; 가로 속도
BUL_X            equ 04h          ; x
BUL_OWNLO        equ 05h          ; 쏜 사람 주소(아래)
BUL_OWNHI        equ 06h          ; 쏜 사람 주소(위)
BUL_OWNER        equ 07h          ; 쏜 사람 번호
BUL_SIZE         equ 08h

;------------------------------------------------------------------------------
; 열린 문 구조체(80ADh, 80B5h). 하나에 8바이트
;------------------------------------------------------------------------------
DOR_X0           equ 00h          ; 문 왼쪽 x
DOR_X1           equ 01h          ; 문 오른쪽 x
DOR_FLOOR        equ 02h          ; 층
DOR_SIDE         equ 03h          ; 열리는 쪽
DOR_NO           equ 04h          ; 문 번호(0~7)
DOR_TIMER        equ 05h          ; 진행 시간(FF 비어 있음)
DOR_FLAGS        equ 06h          ; 비트0 빨간 문, 비트1 문서를 꺼냈음
DOR_HOLD         equ 07h          ; 0 이 아니면 문이 열린 뒤 8틱 멈춰 있는다
DOR_SIZE         equ 08h

;------------------------------------------------------------------------------
; 엘리베이터 그리기 상태(83D5h~, 11대). 한 대에 21바이트
;------------------------------------------------------------------------------
EDR_CLIPT        equ 00h          ; 화면 위 끝과 통로 위 끝 가운데 낮은 쪽(화소)
EDR_CLIPTH       equ 01h          ; 위와 같은 값의 위 바이트
EDR_CLIPB        equ 02h          ; 화면 아래 끝과 통로 아래 끝 가운데 높은 쪽(화소)
EDR_CLIPBH       equ 03h          ; 위와 같은 값의 위 바이트
EDR_TOPL         equ 04h          ; 통로 위 끝(화소)
EDR_TOPH         equ 05h          ; 통로 위 끝의 위 바이트
EDR_BOTL         equ 06h          ; 통로 아래 끝(화소)
EDR_BOTH         equ 07h          ; 통로 아래 끝의 위 바이트
EDR_TFINE        equ 08h          ; 그릴 범위 위쪽의 화소 나머지
EDR_TROW         equ 09h          ; 그릴 범위 위쪽의 타일 줄
EDR_BFINE        equ 0ah          ; 그릴 범위 아래쪽의 화소 나머지
EDR_BROW         equ 0bh          ; 그릴 범위 아래쪽의 타일 줄
EDR_SPEED        equ 0ch          ; 지금 속도(부호 있음)
EDR_SHOWN        equ 0dh          ; 화면에 보이는지
EDR_DBL          equ 0eh          ; 2단인지
EDR_POSL         equ 0fh          ; 지금 높이(화소)
EDR_POSH         equ 10h          ; 지금 높이의 위 바이트
EDR_MAXL         equ 11h          ; 다닐 수 있는 가장 높은 자리(화소)
EDR_MAXH         equ 12h          ; 위와 같은 값의 위 바이트
EDR_MINL         equ 13h          ; 다닐 수 있는 가장 낮은 자리(화소)
EDR_MINH         equ 14h          ; 위와 같은 값의 위 바이트
EDR_SIZE         equ 15h

;------------------------------------------------------------------------------
; 음악 채널 구조체(8700h). 96바이트
;------------------------------------------------------------------------------
SND_FLAGS        equ 00h          ; 비트0 새 곡, 비트1 연주 중
SND_HDRLO        equ 01h          ; 곡 머리 주소(아래)
SND_HDRHI        equ 02h          ; 곡 머리 주소(위)
SND_PRIO         equ 03h          ; 우선순위
SND_REPEAT       equ 04h          ; 전체 반복 횟수(FF 무한)
SND_NSEG         equ 05h          ; 마디 수
SND_PTRLO        equ 06h          ; 읽는 위치(아래)
SND_PTRHI        equ 07h          ; 읽는 위치(위)
SND_FXLO         equ 08h          ; 음색 변화 표 주소(아래)
SND_FXHI         equ 09h          ; 음색 변화 표 주소(위)
SND_SEGREP       equ 0ah          ; 마디 반복 횟수
SND_WAIT         equ 0bh          ; 다음 줄까지 남은 시간
SND_SEGLEFT      equ 0ch          ; 남은 마디 수
SND_DIRTYLO      equ 0dh          ; 바뀐 AY 레지스터 0~7
SND_DIRTYHI      equ 0eh          ; 바뀐 AY 레지스터 8~15
SND_REG          equ 0fh          ; AY 레지스터 값 16개
SND_REGHI        equ 10h          ; 바로 다음 AY 레지스터 값
SND_REG7         equ 16h          ; AY 7번(믹서) 값
SND_SLIDE        equ 1fh          ; 레지스터별 미끄러짐 상태(4바이트씩)
SND_FXSTATE      equ 43h          ; 음색 변화 상태(2바이트씩)
SND_SIZE         equ 60h

;------------------------------------------------------------------------------
; 음악 레지스터의 미끄러짐 상태. 4바이트
;------------------------------------------------------------------------------
SLD_STATE        equ 00h          ; 미끄러짐 상태(비트7 16비트 값, 비트6 켜짐, 비트5 표를 읽음, 비트4 증가, 비트0~3 남은 틱)
SLD_RATE         equ 01h          ; 빠르기(위 4비트 = 틱 간격, 아래 4비트 = 크기)
SLD_TABLO        equ 02h          ; 표를 읽는 위치(아래)
SLD_TABHI        equ 03h          ; 표를 읽는 위치(위)
SLD_SIZE         equ 04h

;------------------------------------------------------------------------------
; 음색 변화 표의 한 칸(롬). 4바이트
;------------------------------------------------------------------------------
SFX_TYPE         equ 00h          ; 종류(비트4~6)와 AY 레지스터(비트0~3). 비트7 은 16비트 값
SFX_RATE         equ 01h          ; 빠르기(위 4비트 = 틱 간격, 아래 4비트 = 크기)
SFX_MAX          equ 02h          ; 올라갈 한도 또는 표 주소(아래)
SFX_MIN          equ 03h          ; 내려갈 한도 또는 표 주소(위)
SFX_SIZE         equ 04h

;------------------------------------------------------------------------------
; 음색 변화의 진행 상태. 2바이트
;------------------------------------------------------------------------------
FXS_STATE        equ 00h          ; 상태(비트6 올라가는 중, 비트5 음수, 비트0~3 남은 틱)
FXS_PHASE        equ 01h          ; 지금까지 더한 양 또는 표의 위치
FXS_SIZE         equ 02h

        org 0

;==============================================================================
; 리셋과 RST 루틴
;==============================================================================

;------------------------------------------------------------------------------
; 전원을 켜거나 리셋하면 여기서 시작한다
;   쓰는 곳: tilt_wait
reset:
        jp boot                             ; 0000  리셋 뒤의 준비

;------------------------------------------------------------------------------
; [안 쓰임] 작은 잡음 바이트를 만들어 보호칩에 보내는 루틴의 앞부분
;   부르는 곳이 롬 전체에 하나도 없다. 정상 프로그램에서는 아래 RST 08h 부분만 쓰인다.
dead_noise:
        ld hl,noise8                        ; 0003  안 쓰이는 잡음 루틴의 상태
        ld a,(hl)                           ; 0006
        ret z                               ; 0007  상태가 0 이면 아무것도 안 함

;------------------------------------------------------------------------------
; RST 08h: 보호칩에 잡음 명령(9Ch)을 보낸다
;   보호칩은 (값 AND A5h) = 84h 인 명령을 받으면 아무 일도 하지 않는다. 암호 열쇠만 한 칸 굴러간다.
;   쓰는 곳: lamp_shake
rst08_noise:
        cpl                                 ; 0008  상태 뒤집기
        ld (noise8),a                       ; 0009  안 쓰이는 잡음 루틴의 상태
        ld a,9ch                            ; 000C  보호칩이 무시하는 값
        rst 020h                            ; 000E  RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다
        ret                                 ; 000F

;------------------------------------------------------------------------------
; RST 10h: 방금 주고받은 값으로 통신 암호 열쇠를 굴린다
;   양쪽이 같은 계산을 하므로, 본체 코드를 고쳐 통신 횟수나 값이 하나라도 달라지면
;   그 뒤의 암호가 전부 어긋난다.
;   쓰는 곳: rst20_send, mcu_recv
rst10_key:
        rlca                                ; 0010  값의 맨 위 비트를 자리올림으로
        ld hl,mcu_key                       ; 0011  보호칩 통신의 암호 열쇠
        ld a,(hl)                           ; 0014
        jr c,L_001B                         ; 0015  맨 위 비트가 1 이면 나누기 단계를 건너뜀
        add a,0f3h                          ; 0017
        sra a                               ; 0019
L_001B:
        add a,17h                           ; 001B  두 경우 모두 17h 를 더해 마무리
        ld (hl),a                           ; 001D
        ret                                 ; 001E

;------------------------------------------------------------------------------
; RST 사이의 빈칸
pad_1f:
        db 00h                              ; 001F

;------------------------------------------------------------------------------
; RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다
;   쓰는 곳: rst08_noise, rst28_query, kick_move, snd_output, tilt_wait, stage_death 외 1곳
rst20_send:
        push hl                             ; 0020
        call mcu_send                       ; 0021  A 를 열쇠만큼 빼서 보호칩에 보낸다
        rst 010h                            ; 0024  RST 10h: 방금 주고받은 값으로 통신 암호 열쇠를 굴린다
        pop hl                              ; 0025
        ret                                 ; 0026

;------------------------------------------------------------------------------
; RST 사이의 빈칸
pad_27:
        db 00h                              ; 0027

;------------------------------------------------------------------------------
; RST 28h: 보호칩 표에서 한 바이트를 읽는다
;   A 의 아래 5비트가 표 안의 위치다. 위쪽 위치(8바이트 단위)는 mcu_set_bank 로 먼저 보내 둔다.
;   쓰는 곳: elev_take_cmds, mcu_dl2_step, wait_tick_auth
rst28_query:
        and 1fh                             ; 0028  0~31 번째
        rst 020h                            ; 002A  RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다
        ld hl,mcu_beat                      ; 002B  보호칩에 보내는 심장박동 값
        or (hl)                             ; 002E  심장박동 값에도 섞어 다음 심장박동을 예측하기 어렵게 만든다
        ld (hl),a                           ; 002F
        call mcu_recv                       ; 0030  보호칩의 값을 기다려 받고, 암호를 풀어 A 에 돌려준다
        ret                                 ; 0033

;------------------------------------------------------------------------------
; RST 28h 와 인터럽트 사이의 빈칸
pad_34:
        db 00h,00h,00h,00h                  ; 0034

;------------------------------------------------------------------------------
; 화면 주사 인터럽트(약 60Hz)
irq:
        jp irq_main                         ; 0038  화면 주사 인터럽트의 본체

;==============================================================================
; 적의 행동을 조작 버튼으로 바꾸기
;==============================================================================

;------------------------------------------------------------------------------
; AI 가 고른 행동(0~7)을 조작 비트로 바꾼다
;   적도 주인공과 같은 '조작 버튼' 자료로 움직인다. 그래서 이동과 총 쏘기 루틴을 함께 쓴다.
;   행동 0~3 은 가만히/앉기/엎드리기/걷기, 4~7 은 같은 동작을 하면서 총을 쏜다.
;   쓰는 곳: ai_do_action, ai_hot_floor, ai_ride_act, ai_floor_act
ai_act:
        ld a,(ix+ACT_MOTION)                ; 003B  동작
        inc a                               ; 003E  없는 적(FF)이면 끝
        ret z                               ; 003F
        ld a,(ix+ACT_LOC)                   ; 0040  있는 곳
        cp 03h                              ; 0043  통로로 추락인가
        ret nc                              ; 0045  추락, 에스컬레이터, 문 안이면 조작할 수 없음
        ld a,(ix+ACT_TIMER)                 ; 0046  범용 시간
        or a                                ; 0049
        ret z                               ; 004A  행동 시간이 끝났으면 새 판단을 기다림
        ld a,(ix+ACT_ACTION)                ; 004B  AI 가 고른 행동
        and 07h                             ; 004E
        ld e,a                              ; 0050
        cp 04h                              ; 0051  4 이상이면 총 쏘는 행동
        jr c,L_0065                         ; 0053
        ; 다음 총까지의 시간 = 50h - 실력 x 8. 실력이 좋을수록 연달아 쏜다
        ld a,(ix+ACT_SKILL)                 ; 0055  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        add a,a                             ; 0058
        add a,a                             ; 0059
        add a,a                             ; 005A
        sub 50h                             ; 005B
        jr c,L_0060                         ; 005D  실력이 10 을 넘으면 여유 시간 0
        xor a                               ; 005F
L_0060:
        neg                                 ; 0060
        ld (ix+ACT_COOL),a                  ; 0062  다음 총을 쏠 수 있을 때까지의 시간
L_0065:
        ; 행동 번호 x 3 위치의 점프 명령으로 간다
        ld a,e                              ; 0065
        add a,e                             ; 0066
        add a,e                             ; 0067
        ld e,a                              ; 0068
        ld d,00h                            ; 0069
        ld hl,0070h                         ; 006B
        add hl,de                           ; 006E
        jp (hl)                             ; 006F

;------------------------------------------------------------------------------
; 행동 번호별 점프 표(JP 명령 8개)
ai_act_jump:
        jp act_idle                         ; 0070  행동 0: 서 있기
        jp act_crouch                       ; 0073  행동 1: 앉기
        jp act_prone                        ; 0076  행동 2: 엎드리기
        jp act_walk                         ; 0079  행동 3: 걷기
        jp act_idle_shoot                   ; 007C  행동 4: 서서 쏘기
        jp act_crouch_shoot                 ; 007F  행동 5: 앉아서 쏘기
        jp act_prone_shoot                  ; 0082  행동 6: 엎드려 쏘기
        jp act_walk_shoot                   ; 0085  행동 7: 걸으며 쏘기

; 행동 0: 서 있기(가끔 돌아본다)
act_idle:
        call act_turn                       ; 0088  서 있거나 앉은 적이 정해진 시각에 뒤를 돌아본다
        ld d,00h                            ; 008B
        ld (ix+ACT_BLOCK),d                 ; 008D  막힌 방향
        jr act_common_up                    ; 0090  앉거나 엎드려 있었으면 위 버튼으로 일어난다

; 행동 4: 서서 쏘기
act_idle_shoot:
        ld d,00h                            ; 0092
        ld (ix+ACT_BLOCK),d                 ; 0094  막힌 방향
        call act_maybe_block                ; 0097  21번에 1번꼴로 '막힘' 표시를 켜서 방향을 바꾸게 만든다
        ld a,(last_ai_delay)                ; 009A  행동을 시작한 바로 그 틱에만
        cp (ix+ACT_TIMER)                   ; 009D  범용 시간
        jr nz,act_common_up                 ; 00A0  앉거나 엎드려 있었으면 위 버튼으로 일어난다
        ld d,20h                            ; 00A2  총 버튼을 누른다

; 앉거나 엎드려 있었으면 위 버튼으로 일어난다
act_common_up:
        ld a,(ix+ACT_MOTION)                ; 00A4  동작
        cp 02h                              ; 00A7  서기나 걷기면 그대로
        jr c,L_00AF                         ; 00A9
        ld a,08h                            ; 00AB  위 버튼
        or d                                ; 00AD
        ld d,a                              ; 00AE
L_00AF:
        call act_store                      ; 00AF  엘리베이터 손잡이 조작을 합쳐 조작 비트로 저장한다
        ret                                 ; 00B2

; 행동 1: 앉기(가끔 돌아본다)
act_crouch:
        call act_turn                       ; 00B3  서 있거나 앉은 적이 정해진 시각에 뒤를 돌아본다
        ld d,00h                            ; 00B6
        ld (ix+ACT_BLOCK),d                 ; 00B8  막힌 방향
        jp ram_press_crouch                 ; 00BB

;------------------------------------------------------------------------------
; 행동 5: 앉아서 쏘기
;   행동을 시작한 틱만 빼고 총 버튼을 누르고 있는다. 실제 발사 간격은 ACT_COOL 이 정한다.
;   쓰는 곳: ai_act_jump
act_crouch_shoot:
        ld d,00h                            ; 00BE
        ld (ix+ACT_BLOCK),d                 ; 00C0  막힌 방향
        call act_maybe_block                ; 00C3  21번에 1번꼴로 '막힘' 표시를 켜서 방향을 바꾸게 만든다
        ld a,(last_ai_delay)                ; 00C6  직전에 정한 적의 대기 시간
        cp (ix+ACT_TIMER)                   ; 00C9  범용 시간
        jr z,L_00D0                         ; 00CC
        ld d,20h                            ; 00CE
L_00D0:
        jp ram_press_crouch                 ; 00D0

; 행동 2: 엎드리기
act_prone:
        ld d,00h                            ; 00D3
        ld (ix+ACT_BLOCK),d                 ; 00D5  막힌 방향
        jp ram_press_prone                  ; 00D8

; 행동 6: 엎드려 쏘기
act_prone_shoot:
        ld d,00h                            ; 00DB
        ld (ix+ACT_BLOCK),d                 ; 00DD  막힌 방향
        call act_maybe_block                ; 00E0  21번에 1번꼴로 '막힘' 표시를 켜서 방향을 바꾸게 만든다
        ld a,(last_ai_delay)                ; 00E3  직전에 정한 적의 대기 시간
        cp (ix+ACT_TIMER)                   ; 00E6  범용 시간
        jr z,L_00ED                         ; 00E9
        ld d,20h                            ; 00EB
L_00ED:
        jp ram_press_prone                  ; 00ED

; 행동 3: 걷기
act_walk:
        ld d,00h                            ; 00F0
        ld (ix+ACT_BLOCK),d                 ; 00F2  막힌 방향
        jr act_walk_common                  ; 00F5  보는 쪽으로 걷는 버튼을 만든다

; 행동 7: 걸으며 쏘기
act_walk_shoot:
        ld d,00h                            ; 00F7
        ld (ix+ACT_BLOCK),d                 ; 00F9  막힌 방향
        call act_maybe_block                ; 00FC  21번에 1번꼴로 '막힘' 표시를 켜서 방향을 바꾸게 만든다
        ld a,(last_ai_delay)                ; 00FF  직전에 정한 적의 대기 시간
        cp (ix+ACT_TIMER)                   ; 0102  범용 시간
        jr nz,act_walk_common               ; 0105  보는 쪽으로 걷는 버튼을 만든다
        ld d,20h                            ; 0107

; 보는 쪽으로 걷는 버튼을 만든다
act_walk_common:
        ld a,(ix+ACT_MOTION)                ; 0109  동작
        ld b,08h                            ; 010C  앉거나 엎드려 있으면 먼저 위 버튼으로 일어난다
        cp 02h                              ; 010E
        jr nc,L_011B                        ; 0110
        ld a,(ix+ACT_FACE)                  ; 0112  보는 쪽
        ld b,01h                            ; 0115  왼쪽 버튼
        or a                                ; 0117
        jr z,L_011B                         ; 0118
        inc b                               ; 011A  오른쪽 버튼
L_011B:
        ld a,b                              ; 011B
        or d                                ; 011C
        ld d,a                              ; 011D
        call act_store                      ; 011E  엘리베이터 손잡이 조작을 합쳐 조작 비트로 저장한다
        ; 뒤로 밀려나는 중이면(속도 부호와 보는 쪽이 다르면) 몸을 돌린다
        ld a,(ix+ACT_DX)                    ; 0121  가로 속도
        or a                                ; 0124
        ret z                               ; 0125
        rla                                 ; 0126  속도의 부호 비트를 0/1 로
        rla                                 ; 0127
        and 01h                             ; 0128
        cp (ix+ACT_FACE)                    ; 012A  보는 쪽
        ret nz                              ; 012D
        xor 01h                             ; 012E
        ld (ix+ACT_FACE),a                  ; 0130
        ret                                 ; 0133

;------------------------------------------------------------------------------
; 엘리베이터 손잡이 조작을 합쳐 조작 비트로 저장한다
;   쓰는 곳: act_common_up, act_walk_common
act_store:
        ld a,(ix+ACT_LEVER)                 ; 0134  엘리베이터 손잡이
        or a                                ; 0137  그대로인가
        jr z,L_0143                         ; 0138
        jp m,L_0141                         ; 013A  음수면 아래로
        ld a,08h                            ; 013D  위 버튼
        jr L_0143                           ; 013F
L_0141:
        ld a,04h                            ; 0141  아래 버튼
L_0143:
        or d                                ; 0143
        ld (ix+ACT_INPUT),a                 ; 0144  조작 비트
        ret                                 ; 0147

;------------------------------------------------------------------------------
; 서 있거나 앉은 적이 정해진 시각에 뒤를 돌아본다
;   주인공을 알아챈 적은 돌아보지 않는다.
;   쓰는 곳: act_idle, act_crouch
act_turn:
        ld a,(ix+ACT_AWARE)                 ; 0148  주인공을 알아챘는지
        or a                                ; 014B
        ret nz                              ; 014C
        ld a,(ix+ACT_ALERT)                 ; 014D  경계 시간
        or a                                ; 0150
        jr nz,L_015F                        ; 0151
        ld a,(ix+ACT_TIMER)                 ; 0153  범용 시간
        cp 0ah                              ; 0156  평소에는 10, 20 틱이 남았을 때
        jr z,act_flip                       ; 0158  보는 쪽을 반대로
        cp 14h                              ; 015A
        jr z,act_flip                       ; 015C
        ret                                 ; 015E
L_015F:
        ld a,(ix+ACT_TIMER)                 ; 015F
        cp 07h                              ; 0162  경계 중이면 7, 14 틱이 남았을 때 더 자주
        jr z,act_flip                       ; 0164
        cp 0eh                              ; 0166
        jr z,act_flip                       ; 0168
        ret                                 ; 016A

; 보는 쪽을 반대로
act_flip:
        ld a,(ix+ACT_FACE)                  ; 016B  보는 쪽
        xor 01h                             ; 016E
        ld (ix+ACT_FACE),a                  ; 0170
        ret                                 ; 0173

;------------------------------------------------------------------------------
; 21번에 1번꼴(12/256)로 '막힘' 표시를 켜서 방향을 바꾸게 만든다
;   쓰는 곳: act_idle_shoot, act_crouch_shoot, act_prone_shoot, act_walk_shoot
act_maybe_block:
        call rnd                            ; 0174  난수 한 바이트
        cp 0ch                              ; 0177
        ret nc                              ; 0179
        ld (ix+ACT_BLOCK),0ffh              ; 017A  막힌 방향
        ret                                 ; 017E

;==============================================================================
; 세로 스크롤과 건물 그리기
;==============================================================================

;------------------------------------------------------------------------------
; 주인공을 따라 화면을 위아래로 움직인다
;   쓰는 곳: stage_escape_loop, ride_basement_tick, intro_tick, stage_tick
scroll_update:
        call scroll_decide                  ; 017F  이번 틱의 스크롤 방향을 정한다
        call scroll_move                    ; 0182  scroll_delta 만큼 화면을 움직이고, 새로 드러난 지도 한 줄을 준비한다
        ret                                 ; 0185

;------------------------------------------------------------------------------
; 이번 틱의 스크롤 방향을 정한다
;   주인공이 화면 아래에서 110화소(6Eh) 높이에 오도록 2화소씩 움직인다.
;   쓰는 곳: scroll_update
scroll_decide:
        xor a                               ; 0186
        ld (scroll_delta),a                 ; 0187  이번 틱에 화면이 움직인 양
        call player_screen_y                ; 018A  주인공의 화면 높이를 구한다
        ret c                               ; 018D  화면 아래로 벗어난 값이면 그대로 둠
        ld a,l                              ; 018E
        sub 6eh                             ; 018F
        ret z                               ; 0191  딱 맞으면 움직이지 않음
        jr c,L_01A0                         ; 0192
        ld a,(scroll_floor)                 ; 0194  화면 맨 아래에 걸린 층 번호
        cp 1dh                              ; 0197  29층이 맨 아래면 더 올라가지 않음(옥상)
        ret z                               ; 0199
        ld a,02h                            ; 019A
        ld (scroll_delta),a                 ; 019C  이번 틱에 화면이 움직인 양
        ret                                 ; 019F
L_01A0:
        ; 지하(FF층) 아래로는 내려가지 않는다
        ld a,(scroll_floor)                 ; 01A0
        inc a                               ; 01A3
        jp nz,L_01B4                        ; 01A4
        ld a,(scroll_row)                   ; 01A7  화면 맨 아래 줄이 그 층의 몇째 타일 줄인지
        or a                                ; 01AA
        jp nz,L_01B4                        ; 01AB
        ld a,(scroll_fine)                  ; 01AE  세로 스크롤의 화소 단위 나머지
        sub 02h                             ; 01B1
        ret m                               ; 01B3
L_01B4:
        ld a,0feh                           ; 01B4
        ld (scroll_delta),a                 ; 01B6  이번 틱에 화면이 움직인 양
        ret                                 ; 01B9

;------------------------------------------------------------------------------
; 주인공의 화면 높이를 구한다(HL = 화면 아래에서 잰 화소)
;   쓰는 곳: scroll_decide
player_screen_y:
        ld ix,player                        ; 01BA  주인공 구조체
        ld a,(ix+ACT_LOC)                   ; 01BE  있는 곳
        or a                                ; 01C1  층 바닥인가
        jr z,L_01DA                         ; 01C2
        dec a                               ; 01C4
        jr z,L_01E4                         ; 01C5
        dec a                               ; 01C7
        jr z,L_01ED                         ; 01C8
        cp 03h                              ; 01CA  에스컬레이터 위인가
        jp z,L_01DA                         ; 01CC
        ; 추락 중이거나 문 안: 발 높이를 그대로 쓴다
        ld b,(ix+ACT_FLOOR)                 ; 01CF  층
        ld c,00h                            ; 01D2
        ld d,(ix+ACT_FEET)                  ; 01D4  층 바닥에서 발까지의 높이
        jp screen_y                         ; 01D7  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
L_01DA:
        ld b,(ix+ACT_FLOOR)                 ; 01DA
        ld c,00h                            ; 01DD
        ld d,06h                            ; 01DF  층 바닥은 6화소 위
        jp screen_y                         ; 01E1
L_01E4:
        ; 엘리베이터 안: 엘리베이터 바닥 높이를 쓴다
        call my_elev                        ; 01E4  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld b,(iy+ELV_FLOOR)                 ; 01E7  현재 층
        jp L_01F4                           ; 01EA
L_01ED:
        ; 엘리베이터 지붕: 한 층 위로 친다
        call my_elev                        ; 01ED
        ld b,(iy+ELV_FLOOR)                 ; 01F0
        inc b                               ; 01F3
L_01F4:
        ld c,00h                            ; 01F4
        ld a,(iy+ELV_OFS)                   ; 01F6  층 바닥에서 떨어진 높이
        ld d,a                              ; 01F9
        ld a,(ix+ACT_ELEV)                  ; 01FA  타고 있는 엘리베이터 번호 또는 문 번호
        rla                                 ; 01FD  2단 엘리베이터의 아래 칸이면 두 층 내려서 계산
        jp nc,screen_y                      ; 01FE  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        dec b                               ; 0201
        dec b                               ; 0202
        jp screen_y                         ; 0203

;------------------------------------------------------------------------------
; scroll_delta 만큼 화면을 움직이고, 새로 드러난 지도 한 줄을 준비한다
;   쓰는 곳: scroll_update, return_loop, return_shoot
scroll_move:
        xor a                               ; 0206
        ld (maprow_new),a                   ; 0207  이번에 새 지도 줄을 준비했는지
        ld a,(scroll_delta)                 ; 020A  이번 틱에 화면이 움직인 양
        ld c,a                              ; 020D
        ld b,00h                            ; 020E
        rla                                 ; 0210
        jr nc,L_0215                        ; 0211
        ld b,0ffh                           ; 0213
L_0215:
        ld hl,(scroll_bottom)               ; 0215  화면 맨 아래의 건물 높이
        add hl,bc                           ; 0218
        ld (scroll_bottom),hl               ; 0219
        ld de,00dfh                         ; 021C  화면 높이 224 - 1
        add hl,de                           ; 021F
        ld (scroll_top),hl                  ; 0220  화면 맨 위의 건물 높이
        ld a,(scroll_colval)                ; 0223  타일맵 세로 스크롤 레지스터에 줄 값
        sub c                               ; 0226
        ld (scroll_colval),a                ; 0227
        ld a,c                              ; 022A
        or a                                ; 022B
        ret z                               ; 022C  안 움직였으면 끝
        jp p,L_027D                         ; 022D
        ; 아래로 내려갈 때: 화소 단위 나머지를 줄이고, 8화소마다 한 줄 내려간다
        ld hl,scroll_fine                   ; 0230  세로 스크롤의 화소 단위 나머지
        ld a,(hl)                           ; 0233
        add a,c                             ; 0234
        ld (hl),a                           ; 0235
        ret c                               ; 0236  아직 같은 타일 줄 안
        add a,08h                           ; 0237
        ld (hl),a                           ; 0239
        inc hl                              ; 023A
        dec (hl)                            ; 023B
        jp p,L_0244                         ; 023C
        ld (hl),05h                         ; 023F  한 층은 타일 6줄. 0 밑으로 가면 아래층의 맨 윗줄(5)
        inc hl                              ; 0241
        dec (hl)                            ; 0242
        dec hl                              ; 0243
L_0244:
        ld c,(hl)                           ; 0244
        inc hl                              ; 0245
        ld b,(hl)                           ; 0246

;------------------------------------------------------------------------------
; 건물 지도 한 줄(타일 32개)을 그림 롬에서 읽는다
;   지도는 그림 롬 5F80h 부터 층마다 6줄 x 32칸씩 위층에서 아래층 순서로 들어 있다.
;   줄 번호 = (102 - 3 x 층) x 2 - 층 안의 줄
;   쓰는 곳: map_draw_all
maprow_load:
        ld a,66h                            ; 0247
        sub b                               ; 0249
        sub b                               ; 024A
        sub b                               ; 024B
        add a,a                             ; 024C
        sub c                               ; 024D
        ld l,a                              ; 024E
        ld h,00h                            ; 024F
        add hl,hl                           ; 0251
        add hl,hl                           ; 0252
        add hl,hl                           ; 0253
        add hl,hl                           ; 0254
        add hl,hl                           ; 0255
        ex de,hl                            ; 0256
        ld hl,5f80h                         ; 0257
        add hl,de                           ; 025A
        push de                             ; 025B
        ld (GFX_ADDR),hl                    ; 025C  그림 롬 주소를 넣으면 D404 를 읽을 때마다 한 바이트씩 나온다
        ld de,maprow_buf                    ; 025F  새로 드러난 지도 한 줄의 임시 저장소
        ld hl,GFX_DATA                      ; 0262  그림 롬에서 한 바이트 읽기
        ld b,20h                            ; 0265
L_0267:
        ld a,(hl)                           ; 0267
        ld (de),a                           ; 0268
        inc de                              ; 0269
        djnz L_0267                         ; 026A
        ; 같은 오프셋의 아래 10비트가 타일맵 2 안의 자리다(타일맵이 32줄로 돌고 돈다)
        pop hl                              ; 026C
        ld a,h                              ; 026D
        and 03h                             ; 026E
        add a,0c8h                          ; 0270
        ld h,a                              ; 0272
        ld (maprow_vram),hl                 ; 0273  새로 드러난 지도 한 줄을 쓸 화면 메모리 주소
        call maprow_decorate                ; 0276  지도 줄에 빨간 문과 전등을 덧그린다
        call maprow_shaft                   ; 0279  아래로 내려갈 때 1층과 지하 사이의 통로 구멍을 만든다
        ret                                 ; 027C
L_027D:
        ; 위로 올라갈 때: 8화소마다 한 줄 올라가고, 6줄마다 위층으로 넘어간다
        ld hl,scroll_fine                   ; 027D  세로 스크롤의 화소 단위 나머지
        ld a,(hl)                           ; 0280
        add a,c                             ; 0281
        ld (hl),a                           ; 0282
        sub 08h                             ; 0283
        ret c                               ; 0285
        ld (hl),a                           ; 0286
        inc hl                              ; 0287
        inc (hl)                            ; 0288
        ld a,(hl)                           ; 0289
        sub 06h                             ; 028A
        jp c,L_0293                         ; 028C
        ld (hl),a                           ; 028F
        inc hl                              ; 0290
        inc (hl)                            ; 0291
        dec hl                              ; 0292
L_0293:
        ld c,(hl)                           ; 0293
        inc hl                              ; 0294
        ld a,(hl)                           ; 0295
        add a,05h                           ; 0296  새로 드러나는 줄은 맨 아래줄보다 5층 위
        ld b,a                              ; 0298
        jp maprow_load                      ; 0299

;------------------------------------------------------------------------------
; 지도 줄에 빨간 문과 전등을 덧그린다
;   지도 롬에는 파란 문과 켜진 전등만 있다. 빨간 문, 꺼진 전등은 여기서 타일을 바꿔 만든다.
;   주의: maprow_new 는 0206 에서 0 이 된 뒤 여기 오기 전에 켜지지 않으면 건너뛴다.
;   쓰는 곳: maprow_load
maprow_decorate:
        ld a,(maprow_new)                   ; 029C  이번에 새 지도 줄을 준비했는지
        or a                                ; 029F
        ret z                               ; 02A0
        ld hl,(scroll_row)                  ; 02A1  화면 맨 아래 줄이 그 층의 몇째 타일 줄인지
        ld a,(scroll_delta)                 ; 02A4  이번 틱에 화면이 움직인 양
        or a                                ; 02A7
        jp m,L_02AF                         ; 02A8
        ld a,h                              ; 02AB  위로 갈 때는 5층 위의 줄
        add a,05h                           ; 02AC
        ld h,a                              ; 02AE
L_02AF:
        ld c,l                              ; 02AF
        ld a,h                              ; 02B0
        cp 08h                              ; 02B1  7층 이하는 문 배치가 달라 따로
        jp c,maprow_reddoor_low             ; 02B3  1~7층: 빨간 문은 맨 왼쪽 아니면 오른쪽 문 하나뿐
        cp 1fh                              ; 02B6
        ret nc                              ; 02B8  31층 이상은 문이 없음
        ld e,a                              ; 02B9
        ld d,00h                            ; 02BA
        ld a,c                              ; 02BC
        cp 05h                              ; 02BD  층의 맨 윗줄(5)은 전등 줄
        jp z,L_02C6                         ; 02BF
        call maprow_reddoor                 ; 02C2  8층 이상: 빨간 문의 타일을 바꾼다
        ret                                 ; 02C5
L_02C6:
        call maprow_lamp                    ; 02C6  전등 줄: 꺼진 전등은 빈 천장 타일로 바꾼다
        ret                                 ; 02C9

;------------------------------------------------------------------------------
; 8층 이상: 빨간 문의 타일을 바꾼다
;   쓰는 곳: maprow_decorate
maprow_reddoor:
        ld hl,red_door                      ; 02CA  층별 빨간 문의 번호
        add hl,de                           ; 02CD
        ld a,(hl)                           ; 02CE
        cp 08h                              ; 02CF
        ret nc                              ; 02D1  8 이면 이 층에는 빨간 문이 없음
        ld hl,maprow_buf                    ; 02D2  새로 드러난 지도 한 줄의 임시 저장소
        ; 문 번호 x 3 + 4 가 문의 왼쪽 타일 칸
        ld b,a                              ; 02D5
        push de                             ; 02D6
        add a,a                             ; 02D7
        add a,b                             ; 02D8
        add a,04h                           ; 02D9
        ld e,a                              ; 02DB
        add hl,de                           ; 02DC
        pop de                              ; 02DD

; 층 안의 줄(C)에 맞는 빨간 문 타일 두 개를 쓴다
maprow_doortile:
        ld a,c                              ; 02DE
        or a                                ; 02DF
        jp z,L_0322                         ; 02E0
        cp 03h                              ; 02E3
        jp z,L_0309                         ; 02E5
        jp nc,L_030F                        ; 02E8
        dec a                               ; 02EB  1번과 3번 줄은 문의 몸통
        jp z,L_0309                         ; 02EC
        ; 2번 줄은 손잡이가 있는 줄. 문이 열리는 쪽에 따라 손잡이가 왼쪽이나 오른쪽에 온다
        ld c,04h                            ; 02EF
        ld a,e                              ; 02F1
        cp 14h                              ; 02F2  20층은 문 배치가 달라 6번까지 왼손잡이
        jr nz,L_02F8                        ; 02F4
        ld c,06h                            ; 02F6
L_02F8:
        ld a,b                              ; 02F8
        cp c                                ; 02F9
        jp nc,L_0303                        ; 02FA
        ld (hl),83h                         ; 02FD  손잡이가 왼쪽인 문
        inc hl                              ; 02FF
        ld (hl),82h                         ; 0300
        ret                                 ; 0302
L_0303:
        ld (hl),82h                         ; 0303  손잡이가 오른쪽인 문
        inc hl                              ; 0305
        ld (hl),84h                         ; 0306
        ret                                 ; 0308
L_0309:
        ld (hl),82h                         ; 0309
        inc hl                              ; 030B
        ld (hl),82h                         ; 030C
        ret                                 ; 030E
L_030F:
        ; 4번 줄은 문 위의 벽. 11~15층은 어두운 벽 타일(80h)을 쓴다
        ld b,9eh                            ; 030F
        ld a,e                              ; 0311
        cp 10h                              ; 0312  16층 이상
        jp nc,L_031E                        ; 0314
        cp 0bh                              ; 0317  10층 이하
        jp c,L_031E                         ; 0319
        ld b,80h                            ; 031C
L_031E:
        ld (hl),b                           ; 031E
        inc hl                              ; 031F
        ld (hl),b                           ; 0320
        ret                                 ; 0321
L_0322:
        ; 0번 줄은 문 아래 바닥. 문 앞의 붉은 반사까지 그린다
        ld c,0e0h                           ; 0322
        dec hl                              ; 0324
        ld a,b                              ; 0325
        cp 04h                              ; 0326
        jr c,L_032E                         ; 0328
        ld c,0e2h                           ; 032A
        inc hl                              ; 032C
        inc hl                              ; 032D
L_032E:
        ld a,e                              ; 032E
        cp 0bh                              ; 032F
        jr c,L_033B                         ; 0331
        cp 10h                              ; 0333
        jr nc,L_033B                        ; 0335
        ld a,c                              ; 0337
        add a,04h                           ; 0338  11~15층은 어두운 층용 타일
        ld c,a                              ; 033A
L_033B:
        ld (hl),c                           ; 033B
        inc hl                              ; 033C
        inc c                               ; 033D
        ld (hl),c                           ; 033E
        ret                                 ; 033F

; 1~7층: 빨간 문은 맨 왼쪽(0번) 아니면 오른쪽(1번) 문 하나뿐
maprow_reddoor_low:
        or a                                ; 0340
        ret z                               ; 0341  지하에는 문이 없음
        ld e,a                              ; 0342
        ld d,00h                            ; 0343
        ld a,c                              ; 0345
        cp 05h                              ; 0346
        ret z                               ; 0348
        ld hl,red_door                      ; 0349  층별 빨간 문의 번호
        add hl,de                           ; 034C
        ld a,(hl)                           ; 034D
        ld b,a                              ; 034E
        cp 08h                              ; 034F
        ret nc                              ; 0351
        ld hl,maprow_buf+3                  ; 0352  왼쪽 문 자리(3번 칸)
        or a                                ; 0355
        jp z,maprow_doortile                ; 0356  층 안의 줄에 맞는 빨간 문 타일 두 개를 쓴다
        ld hl,maprow_buf+26                 ; 0359  오른쪽 문 자리(26번 칸)
        jp maprow_doortile                  ; 035C

;------------------------------------------------------------------------------
; 전등 줄: 꺼진 전등은 빈 천장 타일로 바꾼다
;   쓰는 곳: maprow_decorate
maprow_lamp:
        ld a,e                              ; 035F
        sub 08h                             ; 0360
        ld e,a                              ; 0362
        cp 03h                              ; 0363  8~10층은 전등이 있음
        jp c,L_036B                         ; 0365
        cp 08h                              ; 0368
        ret c                               ; 036A  11~15층은 처음부터 전등이 없는 어두운 층
L_036B:
        ld hl,lamps                         ; 036B  층별 전등
        add hl,de                           ; 036E
        ld b,(hl)                           ; 036F
        ld a,e                              ; 0370
        cp 0ch                              ; 0371  20층은 왼쪽 전등이 원래 없음
        ld a,97h                            ; 0373
        jp z,L_0380                         ; 0375
        bit 0,b                             ; 0378
        jp nz,L_0380                        ; 037A
        ld (maprow_buf+21),a                ; 037D  왼쪽 전등 자리
L_0380:
        bit 1,b                             ; 0380
        ret nz                              ; 0382
        ld (maprow_buf+9),a                 ; 0383  오른쪽 전등 자리
        ret                                 ; 0386

;------------------------------------------------------------------------------
; 아래로 내려갈 때 1층과 지하 사이의 통로 구멍을 만든다
;   지하로 내려가는 통로는 판마다 자리가 달라서 지도 롬에 없고, 여기서 뚫는다.
;   쓰는 곳: maprow_load
maprow_shaft:
        ld a,(scroll_delta)                 ; 0387  이번 틱에 화면이 움직인 양
        or a                                ; 038A
        ret p                               ; 038B  위로 가거나 멈춰 있으면 할 일 없음
        ld hl,(scroll_row)                  ; 038C  화면 맨 아래 줄이 그 층의 몇째 타일 줄인지
        dec h                               ; 038F
        jp z,L_03AC                         ; 0390
        inc h                               ; 0393
        ret nz                              ; 0394
        dec l                               ; 0395
        ret m                               ; 0396
        ; 통로가 지나가는 줄은 타일 세 개를 비운다
        ld a,(basement_shaft)               ; 0397  지하로 내려가는 엘리베이터가 있는 통로 번호
        add a,a                             ; 039A
        add a,a                             ; 039B
        ld d,00h                            ; 039C
        ld e,a                              ; 039E
        ld hl,maprow_buf+6                  ; 039F  새로 드러난 지도 한 줄의 임시 저장소 +6
        add hl,de                           ; 03A2
        ld (hl),00h                         ; 03A3
        inc hl                              ; 03A5
        ld (hl),00h                         ; 03A6
        inc hl                              ; 03A8
        ld (hl),00h                         ; 03A9
        ret                                 ; 03AB
L_03AC:
        ; 맨 아래 줄에는 통로 양쪽 벽의 테두리 타일을 놓는다
        dec l                               ; 03AC
        ret p                               ; 03AD
        ld a,(basement_shaft)               ; 03AE  지하로 내려가는 엘리베이터가 있는 통로 번호
        add a,a                             ; 03B1
        add a,a                             ; 03B2
        ld d,00h                            ; 03B3
        ld e,a                              ; 03B5
        ld hl,maprow_buf+6                  ; 03B6  새로 드러난 지도 한 줄의 임시 저장소 +6
        add hl,de                           ; 03B9
        ld (hl),4dh                         ; 03BA
        inc hl                              ; 03BC
        ld (hl),00h                         ; 03BD
        inc hl                              ; 03BF
        ld (hl),4eh                         ; 03C0
        ret                                 ; 03C2

;==============================================================================
; 화면 주사 때 하는 복사와 적의 후퇴
;==============================================================================

;------------------------------------------------------------------------------
; 화면 주사 때 스크롤 값을 넣고, 준비된 지도 한 줄을 타일맵으로 옮긴다
;   쓰는 곳: vbl_mode5
vbl_mapcopy:
        ld a,(scroll_delta)                 ; 03C3  이번 틱에 화면이 움직인 양
        or a                                ; 03C6
        ret z                               ; 03C7  안 움직였으면 끝
        ld a,(scroll_colval)                ; 03C8  타일맵 세로 스크롤 레지스터에 줄 값
        ; 타일맵 2 의 열 스크롤 32칸을 모두 같은 값으로
        ld hl,COLSCR+020h                   ; 03CB  열 스크롤 +20
        ld b,20h                            ; 03CE
L_03D0:
        ld (hl),a                           ; 03D0
        inc hl                              ; 03D1
        djnz L_03D0                         ; 03D2
        ld hl,(maprow_vram)                 ; 03D4  새로 드러난 지도 한 줄을 쓸 화면 메모리 주소
        ld a,h                              ; 03D7
        or a                                ; 03D8
        ret z                               ; 03D9  준비된 줄이 없음(주소의 위 바이트가 0)
        ex de,hl                            ; 03DA
        ld hl,maprow_buf                    ; 03DB  새로 드러난 지도 한 줄의 임시 저장소
        ; 반복문 대신 LDI 를 32번 늘어놓아 화면 주사 시간 안에 끝낸다
        ldi                                 ; 03DE
        ldi                                 ; 03E0
        ldi                                 ; 03E2
        ldi                                 ; 03E4
        ldi                                 ; 03E6
        ldi                                 ; 03E8
        ldi                                 ; 03EA
        ldi                                 ; 03EC
        ldi                                 ; 03EE
        ldi                                 ; 03F0
        ldi                                 ; 03F2
        ldi                                 ; 03F4
        ldi                                 ; 03F6
        ldi                                 ; 03F8
        ldi                                 ; 03FA
        ldi                                 ; 03FC
        ldi                                 ; 03FE
        ldi                                 ; 0400
        ldi                                 ; 0402
        ldi                                 ; 0404
        ldi                                 ; 0406
        ldi                                 ; 0408
        ldi                                 ; 040A
        ldi                                 ; 040C
        ldi                                 ; 040E
        ldi                                 ; 0410
        ldi                                 ; 0412
        ldi                                 ; 0414
        ldi                                 ; 0416
        ldi                                 ; 0418
        ldi                                 ; 041A
        ldi                                 ; 041C
        ret                                 ; 041E

;------------------------------------------------------------------------------
; 적이 너무 몰리면 한 명을 가까운 문으로 돌려보낸다
;   위층, 같은 층, 아래층 가운데 적이 3명 이상인 층의 적이나, 화면에서 80화소(50h) 넘게
;   아래로 벗어난 적 가운데 주인공을 못 본 적 한 명에게 '문으로 들어가기' 목표를 준다.
;   쓰는 곳: spawn_control
enemy_retreat:
        ld hl,enemy_per_floor               ; 041F  주인공 층을 기준으로 위, 같은, 아래 층에 있는 적의 수
        ld a,(player+ACT_FLOOR)             ; 0422  주인공 층
        ld c,a                              ; 0425
        dec c                               ; 0426  주인공 층 - 1 부터 세 층
        ld b,03h                            ; 0427
L_0429:
        ld a,(hl)                           ; 0429
        cp 03h                              ; 042A  그 층에 3명 이상
        jr nc,L_0434                        ; 042C
        inc hl                              ; 042E
        inc c                               ; 042F
        djnz L_0429                         ; 0430
        ld c,28h                            ; 0432  붐비는 층이 없으면 있을 수 없는 층 번호
L_0434:
        ld a,(player+ACT_SCRBOT)            ; 0434  주인공 화면 아래 y
        ld d,a                              ; 0437
        ld b,04h                            ; 0438
        ld ix,enemy1                        ; 043A  적 1 구조체
L_043E:
        ld a,(ix+ACT_MOTION)                ; 043E  동작
        cp 05h                              ; 0441  쓰러짐인가
        jr nc,L_0468                        ; 0443
        ld a,(ix+ACT_AWARE)                 ; 0445  주인공을 알아챘는지
        or a                                ; 0448
        jr nz,L_0468                        ; 0449  주인공을 본 적은 그대로 둔다
        ld a,(ix+ACT_GOAL)                  ; 044B  목표의 종류
        cp 0ch                              ; 044E  이미 문으로 가는 중
        jr z,L_0468                         ; 0450
        ld a,(ix+ACT_LOC)                   ; 0452  있는 곳
        or a                                ; 0455  층 바닥인가
        jr nz,L_0468                        ; 0456
        ld a,(ix+ACT_FLOOR)                 ; 0458  층
        cp c                                ; 045B
        jr z,retreat_pick_door              ; 045C  돌려보낼 적에게 가장 가까운 문을 골라 준다
        ld a,(ix+ACT_SCRBOT)                ; 045E  화면 아래 y
        sub d                               ; 0461
        jr c,L_0468                         ; 0462
        cp 50h                              ; 0464  화면 아래로 80화소 넘게 벗어남
        jr nc,retreat_pick_door             ; 0466
L_0468:
        ld a,d                              ; 0468
        ld de,0020h                         ; 0469
        add ix,de                           ; 046C
        ld d,a                              ; 046E
        djnz L_043E                         ; 046F
        ret                                 ; 0471

; 돌려보낼 적에게 가장 가까운 문을 골라 준다
retreat_pick_door:
        ld a,(ix+ACT_FLOOR)                 ; 0472  층
        cp 08h                              ; 0475
        ret c                               ; 0477  7층 아래는 하지 않음
        cp 14h                              ; 0478
        ret z                               ; 047A  20층도 하지 않음
        ld e,a                              ; 047B
        ld a,(ix+ACT_XL)                    ; 047C  왼쪽 x
        ld c,a                              ; 047F
        cp 10h                              ; 0480
        ret c                               ; 0482
        cp 0e0h                             ; 0483
        ret nc                              ; 0485
        ld d,00h                            ; 0486
        ld hl,red_door                      ; 0488  층별 빨간 문의 번호
        add hl,de                           ; 048B
        ld b,(hl)                           ; 048C
        ; 빨간 문의 비트만 0 인 마스크를 만들어, 파란 문만 남긴다
        inc b                               ; 048D
        xor a                               ; 048E
        dec a                               ; 048F
L_0490:
        rra                                 ; 0490
        djnz L_0490                         ; 0491
        ld hl,door_exist                    ; 0493  층별로 문이 있는 자리 비트맵
        add hl,de                           ; 0496
        and (hl)                            ; 0497
        ld d,a                              ; 0498
        ; 적의 가운데 x 를 구한다
        ld a,c                              ; 0499
        add a,(ix+ACT_XR)                   ; 049A  오른쪽 x
        rra                                 ; 049D
        ld c,a                              ; 049E
        cp 7bh                              ; 049F  화면 왼쪽 절반인가
        jr nc,L_04BE                        ; 04A1
        ; 왼쪽 절반: 0번 문부터 오른쪽으로 찾는다(문 간격 24화소)
        ld b,04h                            ; 04A3
        ld e,00h                            ; 04A5
        ld a,08h                            ; 04A7
L_04A9:
        add a,18h                           ; 04A9
        rlc d                               ; 04AB
        jr nc,L_04B2                        ; 04AD
        cp c                                ; 04AF
        jr nc,retreat_set_goal              ; 04B0  찾은 문을 목표로 넣는다
L_04B2:
        inc e                               ; 04B2
        djnz L_04A9                         ; 04B3
L_04B5:
        dec e                               ; 04B5
        rrc d                               ; 04B6
        jr c,retreat_set_goal               ; 04B8
        sub 18h                             ; 04BA
        jr L_04B5                           ; 04BC
L_04BE:
        ; 오른쪽 절반: 7번 문부터 왼쪽으로 찾는다
        ld b,04h                            ; 04BE
        ld e,07h                            ; 04C0
        ld a,0f0h                           ; 04C2
L_04C4:
        sub 18h                             ; 04C4
        rrc d                               ; 04C6
        jr nc,L_04CD                        ; 04C8
        cp c                                ; 04CA
        jr c,retreat_set_goal               ; 04CB
L_04CD:
        dec e                               ; 04CD
        djnz L_04C4                         ; 04CE
L_04D0:
        inc e                               ; 04D0
        rlc d                               ; 04D1
        jr c,retreat_set_goal               ; 04D3
        add a,18h                           ; 04D5
        jr L_04D0                           ; 04D7

; 찾은 문을 목표로 넣는다
retreat_set_goal:
        sub 04h                             ; 04D9
        ld (ix+ACT_TX),a                    ; 04DB  가려는 x
        ld (ix+ACT_GOAL),0ch                ; 04DE  목표 = 문으로 들어가기
        ld (ix+ACT_GDOOR),e                 ; 04E2  목표로 삼은 문
        ret                                 ; 04E5

;==============================================================================
; 적의 행동 고르기와 시야
;==============================================================================

;------------------------------------------------------------------------------
; 걷기와 멈추기를 번갈아 하도록 다음 행동과 시간을 정한다
;   쓰는 곳: ai_walk_or_stop
ai_next_action:
        ld a,(ix+ACT_ACTION)                ; 04E6  AI 가 고른 행동
        and 03h                             ; 04E9
        cp 03h                              ; 04EB
        jr nz,ai_start_walk                 ; 04ED  걷던 중이면 멈추고, 멈춰 있었으면 걷는다
        call ai_stand_or_crouch             ; 04EF  실력에 따른 확률로 서 있을지 앉을지 고른다
        ld b,0ah                            ; 04F2  멈추는 시간 기본값
        ld a,(ix+ACT_TIMER)                 ; 04F4  범용 시간
        or a                                ; 04F7
        jr z,L_04FC                         ; 04F8
        ld b,07h                            ; 04FA
L_04FC:
        ld c,b                              ; 04FC
        call rnd                            ; 04FD  난수 한 바이트
        cp 40h                              ; 0500  1/4 확률(40h/100h)
        jr c,L_0507                         ; 0502
        ld a,c                              ; 0504
        add a,a                             ; 0505  4번에 3번은 시간을 두 배로
        ld c,a                              ; 0506
L_0507:
        call rnd_b                          ; 0507  0~B-1 난수
        add a,c                             ; 050A
        ld (ix+ACT_TIMER),a                 ; 050B  범용 시간
        ret                                 ; 050E

; 다시 걷기 시작한다
ai_start_walk:
        ld (ix+ACT_ACTION),03h              ; 050F  AI 가 고른 행동 = 걷기
        ld b,0ah                            ; 0513  난수 폭
        ld c,14h                            ; 0515  기본 시간 20틱
        ld a,(ix+ACT_ALERT)                 ; 0517  경계 시간
        or a                                ; 051A
        jr z,L_0521                         ; 051B
        ld b,08h                            ; 051D  경계 중이면 짧게
        ld c,0fh                            ; 051F
L_0521:
        call rnd_b                          ; 0521  0~B-1 난수
        add a,c                             ; 0524
        ld (ix+ACT_TIMER),a                 ; 0525  범용 시간
        ret                                 ; 0528

;------------------------------------------------------------------------------
; 실력에 따른 확률로 서 있을지 앉을지 고른다
;   쓰는 곳: ai_next_action, ai_cool_elev_low
ai_stand_or_crouch:
        ld hl,tbl_crouch                    ; 0529  실력별 앉을 확률
        ld a,(ix+ACT_ALERT)                 ; 052C  경계 시간
        or a                                ; 052F
        jr z,L_0535                         ; 0530
        ld hl,tbl_crouch_dodge              ; 0532  경계 중이면 더 잘 앉는다
L_0535:
        ld e,(ix+ACT_SKILL)                 ; 0535  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        ld d,00h                            ; 0538
        add hl,de                           ; 053A
        call rnd                            ; 053B  난수 한 바이트
        cp (hl)                             ; 053E
        ld b,00h                            ; 053F
        jr nc,L_0544                        ; 0541
        inc b                               ; 0543
L_0544:
        ld (ix+ACT_ACTION),b                ; 0544  AI 가 고른 행동
        ret                                 ; 0547

;------------------------------------------------------------------------------
; 실력(0~15)별 앉을 확률(256분의 몇)
tbl_crouch:
        db 00h,00h,10h,10h,20h,20h,30h,30h,40h,40h,50h,50h,60h,60h,70h,70h ; 0548

;------------------------------------------------------------------------------
; 경계 중일 때 실력별 앉을 확률
tbl_crouch_dodge:
        db 00h,10h,20h,30h,40h,50h,60h,70h,80h,90h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h ; 0558

;------------------------------------------------------------------------------
; 적이 주인공을 볼 수 있는가(보이면 자리올림 1)
;   보는 쪽이 맞아야 하고, 화면 높이가 겹쳐야 하고, 사이에 벽이 없어야 한다.
;   경계 중인 적은 뒤쪽도 본다.
;   쓰는 곳: ai_hot_elev, ai_hot_low, ai_hot_roof, ai_hot_floor, ai_cool_elev, ai_cool_roof 외 1곳
ai_sees_player:
        ld a,(ix+ACT_ALERT)                 ; 0568  경계 시간
        or a                                ; 056B
        jr nz,L_057E                        ; 056C
        ld a,(player)                       ; 056E  주인공 구조체
        sub (ix+ACT_XL)                     ; 0571  주인공이 어느 쪽에 있는지
        ccf                                 ; 0574
        rla                                 ; 0575
        and 01h                             ; 0576
        cp (ix+ACT_FACE)                    ; 0578  보는 쪽
        jp nz,L_058E                        ; 057B
L_057E:
        ld a,(player+ACT_LOC)               ; 057E  주인공 있는 곳
        cp 03h                              ; 0581  통로로 추락인가
        ret nc                              ; 0583  추락, 에스컬레이터, 문 안에 있으면 못 본다
        call ai_same_height                 ; 0584  두 사람의 화면 높이가 겹치는가
        ret nc                              ; 0587
        call ai_wall_between                ; 0588  18층과 20층의 가운데 벽이 둘 사이를 막는지 본다
        ret                                 ; 058B
L_058C:
        scf                                 ; 058C
        ret                                 ; 058D
L_058E:
        xor a                               ; 058E
        ret                                 ; 058F

;------------------------------------------------------------------------------
; 18층과 20층의 가운데 벽이 둘 사이를 막는지 본다
;   18층은 x=7Dh, 20층은 x=ACh 에 벽이 있다. 같은 쪽에 있으면 자리올림 1.
;   쓰는 곳: ai_sees_player
ai_wall_between:
        ld a,(player+ACT_FLOOR)             ; 0590  주인공 층
        ld b,a                              ; 0593
        cp 12h                              ; 0594  주인공이 18층
        jr nz,L_05AE                        ; 0596
        ld a,(player)                       ; 0598  주인공 구조체
        cp 7dh                              ; 059B
        jr c,L_05C8                         ; 059D
        ld a,(ix+ACT_FLOOR)                 ; 059F  층
        cp 12h                              ; 05A2
        jp nz,L_058E                        ; 05A4
        ld a,(ix+ACT_XL)                    ; 05A7  왼쪽 x
        cp 7dh                              ; 05AA
        ccf                                 ; 05AC
        ret                                 ; 05AD
L_05AE:
        ld a,b                              ; 05AE
        cp 14h                              ; 05AF  주인공이 20층
        jr nz,L_05C8                        ; 05B1
        ld a,(player)                       ; 05B3  주인공 구조체
        cp 0ach                             ; 05B6
        jr c,L_05C8                         ; 05B8
        ld a,(ix+ACT_FLOOR)                 ; 05BA  층
        cp 14h                              ; 05BD
        jr nz,L_058E                        ; 05BF
        ld a,(ix+ACT_XL)                    ; 05C1  왼쪽 x
        cp 0ach                             ; 05C4
        ccf                                 ; 05C6
        ret                                 ; 05C7
L_05C8:
        ld a,(ix+ACT_FLOOR)                 ; 05C8
        ld b,a                              ; 05CB
        cp 12h                              ; 05CC  적이 18층
        jr nz,L_05D6                        ; 05CE
        ld a,(ix+ACT_XL)                    ; 05D0
        cp 7dh                              ; 05D3
        ret                                 ; 05D5
L_05D6:
        ld a,b                              ; 05D6
        cp 14h                              ; 05D7  적이 20층
        jr nz,L_058C                        ; 05D9
        ld a,(ix+ACT_XL)                    ; 05DB
        cp 0ach                             ; 05DE
        ret                                 ; 05E0

;------------------------------------------------------------------------------
; 두 사람의 화면 높이가 겹치는가
;   쓰는 곳: ai_sees_player
ai_same_height:
        ld a,(player+ACT_SCRBOT)            ; 05E1  주인공 화면 아래 y
        cp (ix+ACT_SCRBOT)                  ; 05E4  화면 아래 y
        jr c,L_05ED                         ; 05E7
        cp (ix+ACT_SCRTOP)                  ; 05E9  화면 위 y
        ret                                 ; 05EC
L_05ED:
        ld a,(player+ACT_SCRTOP)            ; 05ED  주인공 화면 위 y
        cp (ix+ACT_SCRBOT)                  ; 05F0
        ccf                                 ; 05F3
        ret                                 ; 05F4

;------------------------------------------------------------------------------
; 날아오는 총알을 보고 피하는 자세를 고른다
;   실력에 따른 확률로, 같은 층에서 20화소(14h) 안에 있는 주인공 총알만 본다.
;   쓰는 곳: ai_hot_floor
ai_dodge_bullet:
        call rnd                            ; 05F5  난수 한 바이트
        ld hl,tbl_dodge                     ; 05F8  실력별 총알을 피할 확률
        ld e,(ix+ACT_SKILL)                 ; 05FB  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        ld d,00h                            ; 05FE
        add hl,de                           ; 0600
        cp (hl)                             ; 0601
        ret nc                              ; 0602  이번에는 못 피함
        ld iy,bullets                       ; 0603  총알 일곱 개
        ld a,(ix+ACT_XR)                    ; 0607  오른쪽 x
        add a,(ix+ACT_XL)                   ; 060A  왼쪽 x
        rr a                                ; 060D
        ld c,a                              ; 060F
        ld b,03h                            ; 0610  주인공의 총알 3개
        ld de,0008h                         ; 0612
L_0615:
        ld a,(iy+BUL_STATE)                 ; 0615  상태
        inc a                               ; 0618
        jr z,L_063D                         ; 0619  빈 칸(FF)
        ld a,(iy+BUL_FLOOR)                 ; 061B  층
        cp (ix+ACT_FLOOR)                   ; 061E
        jr nz,L_063D                        ; 0621
        ld a,(iy+BUL_HEIGHT)                ; 0623  높이
        cp 1fh                              ; 0626  너무 높은 총알은 안 피해도 됨
        jr nc,L_063D                        ; 0628
        cp 0ch                              ; 062A  너무 낮은 총알
        jr c,L_063D                         ; 062C
        ld a,(iy+BUL_X)                     ; 062E  x
        add a,(iy+BUL_DX)                   ; 0631  가로 속도
        sub c                               ; 0634
        jr nc,L_0639                        ; 0635
        neg                                 ; 0637
L_0639:
        cp 14h                              ; 0639  20화소 안
        jr c,ai_dodge_pose                  ; 063B  총알 높이에 맞는 자세를 정한다
L_063D:
        add iy,de                           ; 063D
        djnz L_0615                         ; 063F
        ret                                 ; 0641

; 총알 높이에 맞는 자세를 정한다
ai_dodge_pose:
        ld a,(iy+BUL_HEIGHT)                ; 0642  높이
        ld b,01h                            ; 0645  앉기
        cp 15h                              ; 0647  21 이상이면 앉기, 그보다 낮으면 엎드리기
        jr nc,L_064C                        ; 0649
        inc b                               ; 064B
L_064C:
        ld a,(ix+ACT_ACTION)                ; 064C  AI 가 고른 행동
        and 04h                             ; 064F
        or b                                ; 0651
        ld (ix+ACT_ACTION),a                ; 0652
        call ai_no_prone_here               ; 0655  엎드릴 수 없는 자리에서는 앉기로 바꾼다
        ret                                 ; 0658

;------------------------------------------------------------------------------
; 실력(0~15)별 총알을 피할 확률(256분의 몇). 15 면 거의 항상 피한다
tbl_dodge:
        db 00h,00h,02h,02h,04h,08h,10h,10h,20h,20h,40h,40h,60h,80h,0c4h,0ffh ; 0659

;------------------------------------------------------------------------------
; 엎드릴 수 없는 자리에서는 앉기로 바꾼다
;   엘리베이터 통로가 많은 1~7층과 벽 옆에서는 엎드리면 몸이 통로 밖으로 나가기 때문이다.
;   쓰는 곳: ai_dodge_pose
ai_no_prone_here:
        ld a,(ix+ACT_ACTION)                ; 0669  AI 가 고른 행동
        and 03h                             ; 066C
        cp 02h                              ; 066E  엎드리기가 아니면 그대로
        ret nz                              ; 0670
        ld a,(ix+ACT_XL)                    ; 0671  왼쪽 x
        cp 10h                              ; 0674
        jr c,L_06AA                         ; 0676
        cp 0f0h                             ; 0678
        jr nc,L_06AA                        ; 067A
        ld a,(ix+ACT_FLOOR)                 ; 067C  층
        or a                                ; 067F
        ret z                               ; 0680
        cp 06h                              ; 0681
        jr c,L_068C                         ; 0683
        jr z,L_0697                         ; 0685
        cp 07h                              ; 0687
        jr z,L_06A1                         ; 0689
        ret                                 ; 068B
L_068C:
        ld a,(ix+ACT_XL)                    ; 068C  왼쪽 x
        cp 41h                              ; 068F
        ret c                               ; 0691
        cp 0b4h                             ; 0692
        ret nc                              ; 0694
        jr L_06AA                           ; 0695
L_0697:
        ld a,(ix+ACT_XL)                    ; 0697
        cp 41h                              ; 069A
        ret c                               ; 069C
        cp 5ah                              ; 069D
        jr c,L_06AA                         ; 069F
L_06A1:
        ld a,(ix+ACT_XL)                    ; 06A1
        cp 0a0h                             ; 06A4
        ret c                               ; 06A6
        cp 0b4h                             ; 06A7
        ret nc                              ; 06A9
L_06AA:
        ld a,(ix+ACT_ACTION)                ; 06AA  AI 가 고른 행동
        and 04h                             ; 06AD
        inc a                               ; 06AF
        ld (ix+ACT_ACTION),a                ; 06B0
        ret                                 ; 06B3

;==============================================================================
; 총알의 충돌
;==============================================================================

;------------------------------------------------------------------------------
; 총알과 벽, 엘리베이터의 충돌
;   총알이 있는 '구역'(복도, 엘리베이터 통로, 벽)을 벽 표에서 찾아, 이번 틱에 지나갈 자리를 검사한다.
;   쓰는 곳: bullet_collide
bullet_vs_wall:
        call bullet_find_region             ; 06B4  총알이 있는 구역의 좌우 경계와 종류를 reg_prev~reg_next 에 담는다
        ld a,(reg_kind)                     ; 06B7  총알 구역 검사: 지금 구역의 종류
        cp 0ch                              ; 06BA  복도
        jp z,bullet_region_edge             ; 06BC  구역의 경계를 넘는지 본다
        ; 통로 안: 엘리베이터 바닥판이나 천장판에 맞았는가
        call bullet_vs_slab                 ; 06BF  A 번 엘리베이터의 바닥판이나 천장판이 총알 높이에 있는가
        dec d                               ; 06C2
        jp nz,L_06D1                        ; 06C3
        ld b,04h                            ; 06C6  맞은 것 = 벽
        ld a,(ix+BUL_X)                     ; 06C8  x
        sub (ix+BUL_DX)                     ; 06CB  가로 속도
        jp bullet_note_hit                  ; 06CE  맞은 것 가운데 총알에 가장 가까운 것을 기록한다
L_06D1:
        ; 층 바닥 두께(6화소) 안의 낮은 총알은 통로 벽면에 막힌다
        ld a,(ix+BUL_HEIGHT)                ; 06D1  높이
        cp 06h                              ; 06D4
        jp nc,L_06F6                        ; 06D6
        ld a,(iy+ELV_XR)                    ; 06D9  통로 오른쪽 x
        cp (ix+BUL_X)                       ; 06DC
        jp nc,L_06E7                        ; 06DF
        ld b,04h                            ; 06E2
        jp bullet_note_hit                  ; 06E4
L_06E7:
        ld a,(ix+BUL_X)                     ; 06E7
        cp (iy+ELV_XL)                      ; 06EA  통로 왼쪽 x
        ret nc                              ; 06ED
        ld a,(iy+ELV_XL)                    ; 06EE
        ld b,04h                            ; 06F1
        jp bullet_note_hit                  ; 06F3
L_06F6:
        ld a,(ix+BUL_FLOOR)                 ; 06F6  층
        cp 1fh                              ; 06F9  서서 쏜 높이(1Fh)일 때만 옆 구역까지 본다
        ret nz                              ; 06FB

; 구역의 경계를 넘는지 본다
bullet_region_edge:
        ld a,(ix+BUL_DX)                    ; 06FC  가로 속도
        or a                                ; 06FF
        jp p,L_0729                         ; 0700
        ; 왼쪽으로 가는 총알
        ld hl,reg_left                      ; 0703  총알 구역 검사: 지금 구역의 왼쪽 경계 x
        ld e,(hl)                           ; 0706
        ld a,(ix+BUL_X)                     ; 0707  x
        sub (ix+BUL_DX)                     ; 070A
        add a,(ix+BUL_DX)                   ; 070D
        jp nc,bullet_hit_edge               ; 0710  구역 경계에 맞았다
        cp e                                ; 0713
        ret nc                              ; 0714
        dec hl                              ; 0715
        ld a,(hl)                           ; 0716
        cp 0bh                              ; 0717  옆 구역이 벽
        jp z,bullet_hit_edge                ; 0719
        ; 옆이 엘리베이터 통로면 엘리베이터 판에 맞는지 본다
        call bullet_vs_slab                 ; 071C  A 번 엘리베이터의 바닥판이나 천장판이 총알 높이에 있는가
        dec d                               ; 071F
        ret nz                              ; 0720
        ld a,(iy+ELV_XR)                    ; 0721  통로 오른쪽 x
        ld b,04h                            ; 0724
        jp bullet_note_hit                  ; 0726  맞은 것 가운데 총알에 가장 가까운 것을 기록한다
L_0729:
        ; 오른쪽으로 가는 총알
        ld hl,reg_right                     ; 0729  총알 구역 검사: 지금 구역의 오른쪽 경계 x
        ld e,(hl)                           ; 072C
        ld a,(ix+BUL_X)                     ; 072D  x
        sub (ix+BUL_DX)                     ; 0730  가로 속도
        add a,(ix+BUL_DX)                   ; 0733
        jp c,bullet_hit_edge                ; 0736  구역 경계에 맞았다
        cp e                                ; 0739
        ret c                               ; 073A
        inc hl                              ; 073B
        ld a,(hl)                           ; 073C
        cp 0bh                              ; 073D
        jp z,bullet_hit_edge                ; 073F
        call bullet_vs_slab                 ; 0742  A 번 엘리베이터의 바닥판이나 천장판이 총알 높이에 있는가
        dec d                               ; 0745
        ret nz                              ; 0746
        ld a,(iy+ELV_XL)                    ; 0747  통로 왼쪽 x
        ld b,04h                            ; 074A
        jp bullet_note_hit                  ; 074C  맞은 것 가운데 총알에 가장 가까운 것을 기록한다

; 구역 경계(벽)에 맞았다
bullet_hit_edge:
        ld a,e                              ; 074F
        ld b,04h                            ; 0750
        jp bullet_note_hit                  ; 0752  맞은 것 가운데 총알에 가장 가까운 것을 기록한다

;------------------------------------------------------------------------------
; 총알이 있는 구역의 좌우 경계와 종류를 reg_prev~reg_next 에 담는다
;   쓰는 곳: bullet_vs_wall
bullet_find_region:
        call wall_row_addr                  ; 0755  층 번호로 벽 표의 줄 주소를 구한다
        ld c,0bh                            ; 0758  표의 처음은 벽(0B)
        inc hl                              ; 075A
        ld b,(hl)                           ; 075B
        inc hl                              ; 075C
        ld a,(ix+BUL_X)                     ; 075D  x
        sub (ix+BUL_DX)                     ; 0760  가로 속도
L_0763:
        cp (hl)                             ; 0763
        jp c,L_076E                         ; 0764
        inc hl                              ; 0767
        ld c,b                              ; 0768
        ld b,(hl)                           ; 0769
        inc hl                              ; 076A
        jp L_0763                           ; 076B
L_076E:
        ld de,reg_next                      ; 076E  총알 구역 검사: 오른쪽 옆 구역의 종류
        ld a,c                              ; 0771
        inc hl                              ; 0772
        ld bc,0004h                         ; 0773
        lddr                                ; 0776
        ld (de),a                           ; 0778
        ret                                 ; 0779

;------------------------------------------------------------------------------
; 층 번호로 벽 표의 줄 주소를 구한다(HL)
;   쓰는 곳: bullet_find_region
wall_row_addr:
        ld hl,wall_table0                   ; 077A  지하층의 벽 표
        ld a,(ix+BUL_FLOOR)                 ; 077D  층
        or a                                ; 0780
        ret z                               ; 0781  지하는 램에 만든 표를 쓴다
        add a,a                             ; 0782  한 층에 32바이트
        add a,a                             ; 0783
        ld l,a                              ; 0784
        ld h,00h                            ; 0785
        add hl,hl                           ; 0787
        add hl,hl                           ; 0788
        add hl,hl                           ; 0789
        ld de,tbl_walls                     ; 078A  층마다의 구역 표
        add hl,de                           ; 078D
        ret                                 ; 078E

;------------------------------------------------------------------------------
; A 번 엘리베이터의 바닥판이나 천장판이 총알 높이에 있는가(D=1 이면 있음)
;   쓰는 곳: bullet_vs_wall, bullet_region_edge
bullet_vs_slab:
        call elev_addr                      ; 078F  A 번 엘리베이터 구조체의 주소를 IY 에 넣는다
        ld d,00h                            ; 0792
        ld a,(ix+BUL_FLOOR)                 ; 0794  층
        add a,02h                           ; 0797  2단 엘리베이터까지 생각해 두 층 아래부터 본다
        sub (iy+ELV_FLOOR)                  ; 0799  현재 층
        ret c                               ; 079C
        ld c,a                              ; 079D
        ld a,(ix+BUL_HEIGHT)                ; 079E  높이
        sub (iy+ELV_OFS)                    ; 07A1  층 바닥에서 떨어진 높이
        jp nc,L_07AB                        ; 07A4
        add a,30h                           ; 07A7  한 층은 48화소(30h)
        dec c                               ; 07A9
        ret m                               ; 07AA
L_07AB:
        cp 06h                              ; 07AB  판의 두께는 6화소
        ret nc                              ; 07AD
        ld a,c                              ; 07AE
        cp 04h                              ; 07AF
        ret nc                              ; 07B1
        ld d,01h                            ; 07B2
        ld a,(iy+ELV_DBL)                   ; 07B4  2단 엘리베이터인지
        or a                                ; 07B7
        ret nz                              ; 07B8  2단이면 판이 4장
        ld a,c                              ; 07B9
        cp 02h                              ; 07BA  1단이면 아래 두 장은 없음
        ret nc                              ; 07BC
        ld d,00h                            ; 07BD
        ret                                 ; 07BF

;------------------------------------------------------------------------------
; A 번 엘리베이터 구조체의 주소를 IY 에 넣는다
;   쓰는 곳: bullet_vs_slab
elev_addr:
        add a,a                             ; 07C0
        add a,a                             ; 07C1
        add a,a                             ; 07C2
        ld e,a                              ; 07C3
        ld d,00h                            ; 07C4
        ld iy,elev                          ; 07C6  엘리베이터 11대
        add iy,de                           ; 07CA
        ret                                 ; 07CC

;------------------------------------------------------------------------------
; 맞은 것 가운데 총알에 가장 가까운 것을 기록한다
;   입력: A = 맞은 x, B = 맞은 것의 종류, IY = 맞은 상대
;   쓰는 곳: bullet_vs_wall, bullet_region_edge, bullet_hit_edge, bullet_vs_door1, bullet_lamp_lit, bullet_vs_body
bullet_note_hit:
        ld c,a                              ; 07CD
        ld a,(ix+BUL_DX)                    ; 07CE  가로 속도
        or a                                ; 07D1
        jp p,L_07DC                         ; 07D2
        ld a,(bullet_x)                     ; 07D5  처리 중인 총알의 새 x
        cp c                                ; 07D8
        jp c,L_07E1                         ; 07D9
L_07DC:
        ld a,(bullet_x)                     ; 07DC
        cp c                                ; 07DF
        ret c                               ; 07E0
L_07E1:
        ld a,c                              ; 07E1
        ld (bullet_x),a                     ; 07E2
        ld a,b                              ; 07E5
        ld (bullet_hit),a                   ; 07E6  총알이 무엇에 맞았는지
        ld (bullet_target),iy               ; 07E9  총알에 맞은 상대의 구조체 주소
        ret                                 ; 07ED

;------------------------------------------------------------------------------
; 열려 있는 문짝에 총알이 막히는지 본다
;   쓰는 곳: bullet_collide
bullet_vs_door:
        ld a,(ix+BUL_HEIGHT)                ; 07EE  높이
        cp 06h                              ; 07F1  문 높이 안의 총알만
        ret c                               ; 07F3
        cp 22h                              ; 07F4
        ret nc                              ; 07F6
        ld iy,opendoor1                     ; 07F7  열려 있는 문 1 의 상태
        ld a,(spr_door_code)                ; 07FB  열린 문 1 의 그림 번호
        call bullet_vs_door1                ; 07FE  열린 문 하나에 대한 검사
        ld iy,opendoor2                     ; 0801  열려 있는 문 2 의 상태
        ld a,(spr_door2_code)               ; 0805  열린 문 2 의 그림 번호

;------------------------------------------------------------------------------
; 열린 문 하나에 대한 검사
;   쓰는 곳: bullet_vs_door
bullet_vs_door1:
        cp 60h                              ; 0808  문짝이 완전히 접힌 그림이면 안 막힘
        ret z                               ; 080A
        inc a                               ; 080B
        ret z                               ; 080C
        ld a,(iy+DOR_TIMER)                 ; 080D  진행 시간
        or a                                ; 0810
        ret m                               ; 0811  비어 있는 문
        cp 01h                              ; 0812
        ret c                               ; 0814
        ld a,(iy+DOR_FLOOR)                 ; 0815  층
        cp (ix+BUL_FLOOR)                   ; 0818
        ret nz                              ; 081B
        ld d,(ix+BUL_DX)                    ; 081C  가로 속도
        ld a,d                              ; 081F
        or a                                ; 0820
        jp p,L_0838                         ; 0821
        ld a,(ix+BUL_X)                     ; 0824  x
        ld e,a                              ; 0827
        sub (ix+BUL_DX)                     ; 0828
        ld d,a                              ; 082B
        ld a,(iy+DOR_X1)                    ; 082C  문 오른쪽 x
        cp d                                ; 082F
        ret nc                              ; 0830
        cp e                                ; 0831
        ret c                               ; 0832
        ld b,04h                            ; 0833
        jp bullet_note_hit                  ; 0835  맞은 것 가운데 총알에 가장 가까운 것을 기록한다
L_0838:
        ld a,(ix+BUL_X)                     ; 0838  x
        ld e,a                              ; 083B
        sub (ix+BUL_DX)                     ; 083C  가로 속도
        ld d,a                              ; 083F
        ld a,(iy+DOR_X0)                    ; 0840  문 왼쪽 x
        cp d                                ; 0843
        ret c                               ; 0844
        cp e                                ; 0845
        ret nc                              ; 0846
        ld b,04h                            ; 0847
        jp bullet_note_hit                  ; 0849  맞은 것 가운데 총알에 가장 가까운 것을 기록한다

;------------------------------------------------------------------------------
; 총알이 천장 전등에 맞았는지 본다
;   쓰는 곳: bullet_collide
bullet_vs_lamp:
        ld a,(lamp_state)                   ; 084C  떨어지는 전등의 상태
        inc a                               ; 084F
        ret nz                              ; 0850  이미 떨어지는 전등이 있으면(FF 가 아니면) 검사하지 않음
        ld a,(ix+BUL_HEIGHT)                ; 0851  높이
        cp 2ah                              ; 0854  42(2Ah) 높이 이상. 뛰면서 쏜 총알만 전등에 닿는다
        ret c                               ; 0856
        ld e,(ix+BUL_X)                     ; 0857  x
        ld a,e                              ; 085A
        sub (ix+BUL_DX)                     ; 085B  가로 속도
        ld d,a                              ; 085E
        sub e                               ; 085F
        jp m,L_087C                         ; 0860
        ; 오른쪽으로 가는 총알: 왼쪽 전등(x=4Fh)부터
        ld c,4fh                            ; 0863
        ld b,02h                            ; 0865
        ld a,c                              ; 0867
        cp d                                ; 0868
        jp nc,L_0870                        ; 0869
        cp e                                ; 086C
        call nc,bullet_lamp_lit             ; 086D  그 전등이 아직 켜져 있을 때만 맞은 것으로 친다
L_0870:
        ld c,0afh                           ; 0870  오른쪽 전등(x=AFh)
        ld b,01h                            ; 0872
        ld a,c                              ; 0874
        cp d                                ; 0875
        ret nc                              ; 0876
        cp e                                ; 0877
        jp nc,bullet_lamp_lit               ; 0878
        ret                                 ; 087B
L_087C:
        ; 왼쪽으로 가는 총알: 오른쪽 전등부터
        ld c,0a8h                           ; 087C
        ld b,01h                            ; 087E
        ld a,c                              ; 0880
        cp d                                ; 0881
        jp c,L_0889                         ; 0882
        cp e                                ; 0885
        call c,bullet_lamp_lit              ; 0886
L_0889:
        ld c,48h                            ; 0889
        ld b,02h                            ; 088B
        ld a,c                              ; 088D
        cp d                                ; 088E
        ret c                               ; 088F
        cp e                                ; 0890
        jp c,bullet_lamp_lit                ; 0891
        ret                                 ; 0894

;------------------------------------------------------------------------------
; 그 전등이 아직 켜져 있을 때만 맞은 것으로 친다
;   쓰는 곳: bullet_vs_lamp
bullet_lamp_lit:
        ld a,(ix+BUL_FLOOR)                 ; 0895  층
        sub 08h                             ; 0898  전등 표는 8층부터
        ret c                               ; 089A
        cp 17h                              ; 089B
        ret nc                              ; 089D
        exx                                 ; 089E
        ld hl,lamps                         ; 089F  층별 전등
        ld e,a                              ; 08A2
        ld d,00h                            ; 08A3
        add hl,de                           ; 08A5
        ld a,(hl)                           ; 08A6
        exx                                 ; 08A7
        and b                               ; 08A8
        ret z                               ; 08A9  이미 꺼진 전등
        ld b,03h                            ; 08AA  맞은 것 = 전등
        ld iy,lamp_floor                    ; 08AC  떨어지는 전등의 층
        ld a,c                              ; 08B0
        jp bullet_note_hit                  ; 08B1  맞은 것 가운데 총알에 가장 가까운 것을 기록한다

;------------------------------------------------------------------------------
; 총알이 사람에게 맞았는지 본다
;   적의 총알은 주인공만, 주인공의 총알은 적 네 명만 검사한다.
;   쓰는 곳: bullet_collide
bullet_vs_people:
        ld a,(ix+BUL_OWNER)                 ; 08B4  총알의 넷째 바이트 이후는 쏜 사람 정보. 0 이면 주인공의 총알
        or a                                ; 08B7
        jp z,L_08D2                         ; 08B8
        ld a,(dsw3)                         ; 08BB  딥스위치 3
        bit 6,a                             ; 08BE  딥스위치 3 의 비트6: 무적(NO HIT)
        ret nz                              ; 08C0
        ld iy,player                        ; 08C1  주인공 구조체
        call bullet_vs_actor                ; 08C5  IY 의 사람 한 명과 총알의 충돌
        ld a,(bullet_hit)                   ; 08C8  총알이 무엇에 맞았는지
        or a                                ; 08CB
        ret z                               ; 08CC
        xor a                               ; 08CD
        ld (scream_t),a                     ; 08CE  비명을 바로 낼 수 있게 제한 시간을 지운다
        ret                                 ; 08D1
L_08D2:
        ld iy,enemy1                        ; 08D2  적 1 구조체
        call bullet_vs_actor                ; 08D6
        ld iy,enemy2                        ; 08D9  적 2 구조체
        call bullet_vs_actor                ; 08DD
        ld iy,enemy3                        ; 08E0  적 3 구조체
        call bullet_vs_actor                ; 08E4
        ld iy,enemy4                        ; 08E7  적 4 구조체
        call bullet_vs_actor                ; 08EB
        ld a,(bullet_hit)                   ; 08EE  총알이 무엇에 맞았는지
        or a                                ; 08F1
        ret z                               ; 08F2
        xor a                               ; 08F3
        ld (fall_t),a                       ; 08F4  비명 소리 재생 제한 시간
        ret                                 ; 08F7

;------------------------------------------------------------------------------
; IY 의 사람 한 명과 총알의 충돌
;   쓰는 곳: bullet_vs_people
bullet_vs_actor:
        ld a,(iy+ACT_VIS)                   ; 08F8  보임 상태
        cp 02h                              ; 08FB  화면에 보통으로 보일 때만
        ret nz                              ; 08FD
        ld a,(iy+ACT_MOTION)                ; 08FE  동작
        cp 05h                              ; 0901  이미 쓰러지는 중
        ret z                               ; 0903
        ld a,(iy+ACT_LOC)                   ; 0904  있는 곳
        or a                                ; 0907  층 바닥인가
        jr z,L_0920                         ; 0908
        sub 03h                             ; 090A
        jr z,L_0920                         ; 090C  추락 중이면 층 기준으로 검사
        jp c,bullet_vs_rider                ; 090E  엘리베이터 안이나 지붕
        cp 04h                              ; 0911
        ret z                               ; 0913
        ; 에스컬레이터와 문: 막 들어가거나 나오는 순간에만 맞는다
        ld a,(iy+ACT_ANIM)                  ; 0914  동작 안의 시간
        or a                                ; 0917
        jp p,L_091D                         ; 0918
        neg                                 ; 091B
L_091D:
        cp 02h                              ; 091D
        ret nc                              ; 091F
L_0920:
        ld a,(iy+ACT_FLOOR)                 ; 0920  층
        cp (ix+BUL_FLOOR)                   ; 0923
        ret nz                              ; 0926
        ld a,(ix+BUL_HEIGHT)                ; 0927  높이
        cp (iy+ACT_TOP)                     ; 092A  머리 높이
        ret nc                              ; 092D
        cp (iy+ACT_FEET)                    ; 092E  층 바닥에서 발까지의 높이
        ret c                               ; 0931

; 총알이 지나간 구간에 몸이 있는가
bullet_vs_body:
        ld e,(ix+BUL_X)                     ; 0932  x
        ld a,e                              ; 0935
        sub (ix+BUL_DX)                     ; 0936  가로 속도
        ld d,a                              ; 0939
        sub e                               ; 093A
        jp m,L_094D                         ; 093B
        inc d                               ; 093E  몸 가장자리 3화소는 봐준다
        inc d                               ; 093F
        inc d                               ; 0940
        ld a,(iy+ACT_XR)                    ; 0941  오른쪽 x
        cp d                                ; 0944
        ret nc                              ; 0945
        cp e                                ; 0946
        ret c                               ; 0947
        ld b,01h                            ; 0948  맞은 것 = 사람
        jp bullet_note_hit                  ; 094A  맞은 것 가운데 총알에 가장 가까운 것을 기록한다
L_094D:
        ld a,(iy+ACT_XL)                    ; 094D  왼쪽 x
        dec d                               ; 0950
        dec d                               ; 0951
        dec d                               ; 0952
        cp d                                ; 0953
        ret c                               ; 0954
        cp e                                ; 0955
        ret nc                              ; 0956
        ld b,01h                            ; 0957
        jp bullet_note_hit                  ; 0959

; 엘리베이터에 탄 사람: 엘리베이터 높이를 더해서 비교한다
bullet_vs_rider:
        ld hl,elev                          ; 095C  엘리베이터 11대
        ld a,(iy+ACT_ELEV)                  ; 095F  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 0962
        add a,a                             ; 0964
        add a,a                             ; 0965
        add a,a                             ; 0966
        ld e,a                              ; 0967
        ld d,00h                            ; 0968
        add hl,de                           ; 096A
        ld c,(hl)                           ; 096B
        inc hl                              ; 096C
        ld b,(hl)                           ; 096D
        ld a,(iy+ACT_ELEV)                  ; 096E  타고 있는 엘리베이터 번호 또는 문 번호
        and 80h                             ; 0971
        jp z,L_0978                         ; 0973
        dec b                               ; 0976  2단의 아래 칸은 두 층 아래
        dec b                               ; 0977
L_0978:
        ld a,b                              ; 0978
        add a,(iy+ACT_LOC)                  ; 0979  있는 곳
        sub (ix+ACT_XL)                     ; 097C  왼쪽 x
        ret c                               ; 097F
        cp 02h                              ; 0980
        ret nc                              ; 0982
        ld b,00h                            ; 0983
        or a                                ; 0985
        jp z,L_098B                         ; 0986
        ld b,30h                            ; 0989
L_098B:
        ; 총알과 사람의 층 차이만큼 한 층(48화소)을 더해 준다
        ld a,b                              ; 098B
        add a,c                             ; 098C
        add a,(iy+ACT_FEET)                 ; 098D  층 바닥에서 발까지의 높이
        ld d,a                              ; 0990
        ld a,b                              ; 0991
        add a,c                             ; 0992
        add a,(iy+ACT_TOP)                  ; 0993  머리 높이
        ld e,a                              ; 0996
        ld a,(ix+ACT_XR)                    ; 0997  오른쪽 x
        add a,30h                           ; 099A
        cp d                                ; 099C
        ret c                               ; 099D
        cp e                                ; 099E
        ret nc                              ; 099F
        jp bullet_vs_body                   ; 09A0  총알이 지나간 구간에 몸이 있는가

;==============================================================================
; 스테이지 끝: 빠뜨린 문서가 있으면 되돌려 보내고, 아니면 차로 도망친다
;==============================================================================

;------------------------------------------------------------------------------
; 지하에 도착한 뒤의 처리(돌아올 때 A = 0 이면 다음 라운드, 1 이면 이어서 계속)
;   쓰는 곳: stage_cleared
stage_end:
        xor a                               ; 09A3
        ld (tick_wait),a                    ; 09A4  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        call clear_enemy_sprites            ; 09A7  적과 총알 스프라이트를 모두 감춘다
        call bgm_stop                       ; 09AA  배경음악을 멈춘다
        ld a,0c0h                           ; 09AD
        ld (SND_CMD),a                      ; 09AF  사운드 CPU 에 보내는 명령
        call ride_to_basement               ; 09B2  마지막 엘리베이터가 지하 바닥에 닿을 때까지 저절로 내려가게 한다
        ld hl,red_door_30                   ; 09B5  30층부터 1층까지
        ld b,1eh                            ; 09B8
L_09BA:
        ld a,(hl)                           ; 09BA
        cp 08h                              ; 09BB  8 은 빨간 문이 없거나 이미 처리함
        jr nz,stage_missed                  ; 09BD  빠뜨린 빨간 문이 있다: 그 가운데 가장 높은 층으로 되돌려 보낸다
        dec hl                              ; 09BF
        djnz L_09BA                         ; 09C0
        jp stage_escape_loop                ; 09C2  차까지 걸어가서 타고 떠나는 장면의 반복

; 빠뜨린 빨간 문이 있다: 그 가운데 가장 높은 층으로 되돌려 보낸다
stage_missed:
        ld a,b                              ; 09C5
        ld (start_floor),a                  ; 09C6  시작하거나 되살아날 층
        xor a                               ; 09C9
        ld (player+ACT_TFLOOR),a            ; 09CA  주인공 가려는 층
        ld (player+ACT_ACTION),a            ; 09CD  주인공 AI 가 고른 행동
        jp return_loop                      ; 09D0  갈고리를 쏘아 올려 위층으로 되돌아가는 장면

; 차까지 걸어가서 타고 떠나는 장면의 반복
stage_escape_loop:
        ld a,(car_seq)                      ; 09D3  도주 차 연출의 진행 칸
        or a                                ; 09D6
        jr nz,L_09E8                        ; 09D7
        ld a,(player)                       ; 09D9  주인공 구조체
        cp 34h                              ; 09DC  x 가 34h 보다 작으면 차 앞에 온 것
        jr c,L_09E5                         ; 09DE
        call walk_to_car                    ; 09E0  차가 있는 왼쪽으로 걷게 한다
        jr L_09E8                           ; 09E3
L_09E5:
        call jump_into_car                  ; 09E5  차 앞에서 뛰어 올라탄다
L_09E8:
        call scroll_update                  ; 09E8  주인공을 따라 화면을 위아래로 움직인다
        call basement_elev_up               ; 09EB  지하로 가는 엘리베이터의 대기 시간을 10 으로 묶어 움직이지 않게 한다
        call elevators_update               ; 09EE  엘리베이터 11대를 움직이고 그린다
        call doors_update                   ; 09F1  열린 문 두 개를 진행시키고, 고칠 타일 목록을 만든다
        call player_update                  ; 09F4  주인공의 한 틱
        call car_update                     ; 09F7  지하의 도주 차를 움직인다
        call spr_sort                       ; 09FA  스프라이트 24칸을 우선순위 순서로 늘어놓는다
        call wait_tick                      ; 09FD  다음 틱까지 기다린다
        ld a,(car_seq)                      ; 0A00  도주 차 연출의 진행 칸
        cp 0ffh                             ; 0A03  차 연출이 끝났나
        jr nz,stage_escape_loop             ; 0A05
        call score_stage                    ; 0A07  스테이지 보너스를 점수에 더한다
        ld hl,round                         ; 0A0A  현재 라운드
        inc (hl)                            ; 0A0D  다음 라운드
        ld a,1eh                            ; 0A0E  30층(옥상)에서 시작
        ld (start_floor),a                  ; 0A10  시작하거나 되살아날 층
        xor a                               ; 0A13
        ret                                 ; 0A14

;------------------------------------------------------------------------------
; 갈고리를 쏘아 올려 위층으로 되돌아가는 장면
;   ACT_ACTION 칸을 장면의 시간으로 잠깐 빌려 쓴다. 0~3 뛰기, 4~8 갈고리 쏘기, 1Eh 부터는 화면만 위로 올라간다.
;   쓰는 곳: stage_missed, return_shoot
return_loop:
        ld hl,player+ACT_ACTION             ; 0A15  주인공 AI 가 고른 행동
        ld a,(hl)                           ; 0A18
        cp 1eh                              ; 0A19  30틱이 지나면 사람을 감춘다
        jr c,return_shoot                   ; 0A1B  뛰어올라 갈고리를 쏘는 앞부분
        ld a,0ffh                           ; 0A1D
        ld (player+ACT_VIS),a               ; 0A1F  주인공 보임 상태
        ld (spr_player),a                   ; 0A22  주인공 스프라이트 두 칸
        ld (spr_player_low),a               ; 0A25  주인공 아랫몸 스프라이트
        xor a                               ; 0A28
        ld (player+ACT_LOC),a               ; 0A29  주인공 있는 곳
        ld a,(start_floor)                  ; 0A2C  시작하거나 되살아날 층
        ld (player+ACT_FLOOR),a             ; 0A2F  주인공 층
        ld a,01h                            ; 0A32  화면을 최고 속도로
        ld (frames_per_tick),a              ; 0A34  게임 한 틱에 쓰는 화면 주사 횟수
        call return_scroll                  ; 0A37  시작 층이 화면 가운데로 올 때까지 위로 스크롤한다
        ld hl,player+ACT_TFLOOR             ; 0A3A  주인공 가려는 층
        ld a,(scroll_delta)                 ; 0A3D  이번 틱에 화면이 움직인 양
        or a                                ; 0A40  목표 층에 닿았는지(스크롤이 멈췄는지)
        jr nz,L_0A44                        ; 0A41
        inc (hl)                            ; 0A43
L_0A44:
        ld a,(hl)                           ; 0A44
        cp 14h                              ; 0A45  닿은 뒤 20틱을 더 기다림
        jr c,L_0A54                         ; 0A47
        ld a,39h                            ; 0A49  도착 소리
        ld (SND_CMD),a                      ; 0A4B  사운드 CPU 에 보내는 명령
        call player_init                    ; 0A4E  주인공을 시작 층에 세운다
        ld a,01h                            ; 0A51
        ret                                 ; 0A53
L_0A54:
        call scroll_move                    ; 0A54  scroll_delta 만큼 화면을 움직이고, 새로 드러난 지도 한 줄을 준비한다
        call basement_elev_up               ; 0A57  지하로 가는 엘리베이터의 대기 시간을 10 으로 묶어 움직이지 않게 한다
        call elevators_update               ; 0A5A  엘리베이터 11대를 움직이고 그린다
        call doors_update                   ; 0A5D  열린 문 두 개를 진행시키고, 고칠 타일 목록을 만든다
        call car_update                     ; 0A60  지하의 도주 차를 움직인다
        call spr_sort                       ; 0A63  스프라이트 24칸을 우선순위 순서로 늘어놓는다
        call wait_tick                      ; 0A66  다음 틱까지 기다린다
        jp return_loop                      ; 0A69

; 뛰어올라 갈고리를 쏘는 앞부분
return_shoot:
        ld a,(player+ACT_MOTION)            ; 0A6C  주인공 동작
        cp 03h                              ; 0A6F  뛰기인가
        jr c,L_0A77                         ; 0A71
        ld a,(hl)                           ; 0A73
        or a                                ; 0A74
        jr z,L_0AB5                         ; 0A75
L_0A77:
        xor a                               ; 0A77
        ld (player+ACT_DX),a                ; 0A78  주인공 가로 속도
        ld (player+ACT_FACE),a              ; 0A7B  주인공 보는 쪽
        ld a,(hl)                           ; 0A7E
        inc (hl)                            ; 0A7F
        cp 04h                              ; 0A80
        jr c,L_0AA3                         ; 0A82
        call z,return_snd                   ; 0A84  갈고리 소리
        cp 09h                              ; 0A87
        jr nc,L_0AAB                        ; 0A89
        ; 갈고리 스프라이트(총알 칸을 빌려 쓴다)
        ld hl,spr_bullet                    ; 0A8B  총알 스프라이트 일곱 칸
        ld (hl),00h                         ; 0A8E
        inc hl                              ; 0A90
        ld a,(spr_player_x)                 ; 0A91  주인공 스프라이트의 x
        add a,09h                           ; 0A94
        ld (hl),a                           ; 0A96
        inc hl                              ; 0A97
        ld (hl),67h                         ; 0A98  y 위치
        inc hl                              ; 0A9A
        ld (hl),00h                         ; 0A9B
        inc hl                              ; 0A9D
        ld (hl),7dh                         ; 0A9E  갈고리 그림
        jp L_0AB5                           ; 0AA0
L_0AA3:
        ld a,10h                            ; 0AA3  점프 버튼을 대신 누른다
        ld (player+ACT_INPUT),a             ; 0AA5  주인공 조작 비트
        jp L_0AB5                           ; 0AA8
L_0AAB:
        ; 갈고리를 지우고 버튼에서 손을 뗀다
        ld a,00h                            ; 0AAB
        ld (player+ACT_INPUT),a             ; 0AAD
        ld hl,spr_bullet                    ; 0AB0  총알 스프라이트 일곱 칸
        ld (hl),0ffh                        ; 0AB3
L_0AB5:
        call scroll_move                    ; 0AB5  scroll_delta 만큼 화면을 움직이고, 새로 드러난 지도 한 줄을 준비한다
        call basement_elev_up               ; 0AB8  지하로 가는 엘리베이터의 대기 시간을 10 으로 묶어 움직이지 않게 한다
        call elevators_update               ; 0ABB  엘리베이터 11대를 움직이고 그린다
        call doors_update                   ; 0ABE  열린 문 두 개를 진행시키고, 고칠 타일 목록을 만든다
        call player_update                  ; 0AC1  주인공의 한 틱
        call car_update                     ; 0AC4  지하의 도주 차를 움직인다
        call spr_sort                       ; 0AC7  스프라이트 24칸을 우선순위 순서로 늘어놓는다
        call wait_tick                      ; 0ACA  다음 틱까지 기다린다
        jp return_loop                      ; 0ACD  갈고리를 쏘아 올려 위층으로 되돌아가는 장면

;------------------------------------------------------------------------------
; 갈고리 소리
;   쓰는 곳: return_shoot
return_snd:
        push af                             ; 0AD0
        ld a,38h                            ; 0AD1
        ld (SND_CMD),a                      ; 0AD3  사운드 CPU 에 보내는 명령
        pop af                              ; 0AD6
        ret                                 ; 0AD7

;------------------------------------------------------------------------------
; 적과 총알 스프라이트를 모두 감춘다
;   쓰는 곳: stage_end
clear_enemy_sprites:
        ld hl,spr_enemy                     ; 0AD8  적 스프라이트 네 명분
        ld de,0005h                         ; 0ADB
        ld b,08h                            ; 0ADE
L_0AE0:
        ld (hl),0ffh                        ; 0AE0
        add hl,de                           ; 0AE2
        djnz L_0AE0                         ; 0AE3
        ld hl,spr_bullet                    ; 0AE5  총알 스프라이트 일곱 칸
        ld b,07h                            ; 0AE8
L_0AEA:
        ld (hl),0ffh                        ; 0AEA
        add hl,de                           ; 0AEC
        djnz L_0AEA                         ; 0AED
        ret                                 ; 0AEF

;------------------------------------------------------------------------------
; 지하로 가는 엘리베이터의 대기 시간을 10 으로 묶어 움직이지 않게 한다
;   쓰는 곳: stage_escape_loop, return_loop, return_shoot
basement_elev_up:
        ld hl,elev_ctl                      ; 0AF0  통로 7개의 엘리베이터 조종값 쌍
        ld a,(basement_shaft)               ; 0AF3  지하로 내려가는 엘리베이터가 있는 통로 번호
        inc a                               ; 0AF6  통로 번호 0~5 가 1~6 번 엘리베이터에 해당
        add a,a                             ; 0AF7
        inc a                               ; 0AF8
        ld e,a                              ; 0AF9
        ld d,00h                            ; 0AFA
        add hl,de                           ; 0AFC
        ld a,(hl)                           ; 0AFD
        or a                                ; 0AFE
        ret z                               ; 0AFF
        ld (hl),0ah                         ; 0B00
        ret                                 ; 0B02

;------------------------------------------------------------------------------
; 시작 층이 화면 가운데로 올 때까지 위로 스크롤한다
;   쓰는 곳: return_loop
return_scroll:
        ld a,00h                            ; 0B03
        ld (scroll_delta),a                 ; 0B05  이번 틱에 화면이 움직인 양
        ld a,(start_floor)                  ; 0B08  시작하거나 되살아날 층
        ld b,a                              ; 0B0B
        ld c,00h                            ; 0B0C
        ld d,06h                            ; 0B0E
        call screen_y                       ; 0B10  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld de,006eh                         ; 0B13
        xor a                               ; 0B16
        sbc hl,de                           ; 0B17
        ret z                               ; 0B19
        ret c                               ; 0B1A
        ld a,02h                            ; 0B1B
        ld (scroll_delta),a                 ; 0B1D  이번 틱에 화면이 움직인 양
        ret                                 ; 0B20

;------------------------------------------------------------------------------
; 차가 있는 왼쪽으로 걷게 한다
;   쓰는 곳: stage_escape_loop
walk_to_car:
        ld b,08h                            ; 0B21  앉거나 뛰는 중이면 위 버튼
        ld a,(player+ACT_MOTION)            ; 0B23  주인공 동작
        cp 02h                              ; 0B26  앉기인가
        jr nc,L_0B2C                        ; 0B28
        ld b,01h                            ; 0B2A  왼쪽 버튼
L_0B2C:
        ld a,b                              ; 0B2C
        ld (player+ACT_INPUT),a             ; 0B2D  주인공 조작 비트
        ret                                 ; 0B30

;------------------------------------------------------------------------------
; 차 앞에서 뛰어 올라탄다
;   쓰는 곳: stage_escape_loop
jump_into_car:
        cp 20h                              ; 0B31  x 가 20h 보다 작으면 다 탔다
        jr c,car_start                      ; 0B33  사람을 감추고 차 연출을 시작한다
        ld b,00h                            ; 0B35
        cp 28h                              ; 0B37  28h 부터는 왼쪽을 보고 뛴다
        jr nc,L_0B3D                        ; 0B39
        ld b,01h                            ; 0B3B  차에 앉을 때는 오른쪽을 본다
L_0B3D:
        ld a,10h                            ; 0B3D
        ld (player+ACT_INPUT),a             ; 0B3F  주인공 조작 비트
        ld a,0feh                           ; 0B42  왼쪽으로 2화소씩
        ld (player+ACT_DX),a                ; 0B44  주인공 가로 속도
        ld a,b                              ; 0B47
        ld (player+ACT_FACE),a              ; 0B48  주인공 보는 쪽
        ret                                 ; 0B4B

; 사람을 감추고 차 연출을 시작한다
car_start:
        ld a,0ffh                           ; 0B4C
        ld (player+ACT_VIS),a               ; 0B4E  주인공 보임 상태
        ld (player+ACT_MOTION),a            ; 0B51  주인공 동작
        ld a,01h                            ; 0B54
        ld (car_seq),a                      ; 0B56  도주 차 연출의 진행 칸
        ld a,03h                            ; 0B59  연출은 한 틱에 화면 주사 3번
        ld (frames_per_tick),a              ; 0B5B  게임 한 틱에 쓰는 화면 주사 횟수
        dec a                               ; 0B5E
        ld (frame_countdown),a              ; 0B5F  다음 틱까지 남은 화면 주사 횟수
        ld a,00h                            ; 0B62
        ld (tick_wait),a                    ; 0B64  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ret                                 ; 0B67

;==============================================================================
; 적 네 명의 AI
;==============================================================================

;------------------------------------------------------------------------------
; 적 네 명을 차례로 판단시킨다
;   쓰는 곳: stage_tick
enemies_ai:
        call spawn_control                  ; 0B68  난이도를 갱신하고 새 적을 내보낸다
        ld ix,enemy1                        ; 0B6B  적 1 구조체
        ld hl,spr_bullet4                   ; 0B6F  적의 총알은 넷째 칸부터 한 명에 한 칸
        ld (actor_bullet),hl                ; 0B72  처리 중인 인물의 총알 칸 주소
        ld a,01h                            ; 0B75
        ld (actor_no),a                     ; 0B77  처리 중인 인물 번호
L_0B7A:
        call ai_dispatch                    ; 0B7A  적 한 명을 상태에 맞는 AI 로 보낸다
        ld de,0020h                         ; 0B7D
        add ix,de                           ; 0B80
        ld hl,(actor_bullet)                ; 0B82
        ld de,0005h                         ; 0B85
        add hl,de                           ; 0B88
        ld (actor_bullet),hl                ; 0B89
        ld a,(actor_no)                     ; 0B8C
        inc a                               ; 0B8F
        ld (actor_no),a                     ; 0B90
        cp 05h                              ; 0B93
        jr nz,L_0B7A                        ; 0B95
        ret                                 ; 0B97

;------------------------------------------------------------------------------
; 적 한 명을 상태에 맞는 AI 로 보낸다
;   분기 번호 = 주인공을 알아챘는지(ACT_AWARE) x 3 + 있는 곳(복도, 엘리베이터 안, 지붕)
;   쓰는 곳: enemies_ai
ai_dispatch:
        ld (ix+ACT_LEVER),00h               ; 0B98  엘리베이터 손잡이 = 그대로
        ld a,(ix+ACT_MOTION)                ; 0B9C  동작
        or a                                ; 0B9F  서기인가
        ret m                               ; 0BA0  없는 적
        cp 05h                              ; 0BA1
        ret nc                              ; 0BA3  쓰러지는 중이면 판단하지 않음
        ld a,(ix+ACT_LOC)                   ; 0BA4  있는 곳
        ld c,a                              ; 0BA7
        cp 03h                              ; 0BA8
        jp nc,ai_reset                      ; 0BAA  추락, 에스컬레이터, 문 안
        ld a,(ix+ACT_AWARE)                 ; 0BAD  주인공을 알아챘는지
        ld b,a                              ; 0BB0
        add a,b                             ; 0BB1
        add a,b                             ; 0BB2
        add a,c                             ; 0BB3
        ld e,a                              ; 0BB4
        add a,e                             ; 0BB5
        add a,e                             ; 0BB6
        ld e,a                              ; 0BB7
        ld d,00h                            ; 0BB8
        ld hl,ai_jump                       ; 0BBA  AI 점프 표
        add hl,de                           ; 0BBD
        jp (hl)                             ; 0BBE

;------------------------------------------------------------------------------
; AI 점프 표(JP 명령 6개)
ai_jump:
        jp ai_cool_floor                    ; 0BBF  순찰 중인 적이 복도에 있을 때: 목표를 정하고 그리로 걷는다
        jp ai_cool_elev                     ; 0BC2  순찰 중인 적이 엘리베이터 안에 있을 때
        jp ai_cool_roof                     ; 0BC5  순찰 중인 적이 엘리베이터 지붕에 있을 때: 벽에 닿을 때마다 돌아서 걷는다
        jp ai_hot_floor                     ; 0BC8  알아챈 적이 복도에 있을 때
        jp ai_hot_elev                      ; 0BCB  알아챈 적이 엘리베이터 안에 있을 때
        jp ai_hot_roof                      ; 0BCE  알아챈 적이 엘리베이터 지붕에 있을 때

; 목표를 지운다
ai_reset:
        xor a                               ; 0BD1
        ld (ix+ACT_TIMER),a                 ; 0BD2  범용 시간
        ld (ix+ACT_TX),a                    ; 0BD5  가려는 x
        ld (ix+ACT_TFLOOR),a                ; 0BD8  가려는 층
        ret                                 ; 0BDB

;------------------------------------------------------------------------------
; 도주 차 연출을 처음 상태로
;   쓰는 곳: intro_enter, stage_vars_reset
car_reset:
        xor a                               ; 0BDC
        ld (car_seq),a                      ; 0BDD  도주 차 연출의 진행 칸
        ret                                 ; 0BE0

;==============================================================================
; 도주 차와 보너스 글자
;==============================================================================

;------------------------------------------------------------------------------
; 지하의 도주 차를 움직인다
;   쓰는 곳: stage_escape_loop, return_loop, return_shoot, ride_basement_tick, intro_tick, stage_tick
car_update:
        call bonus_smoke                    ; 0BE1  차가 지나간 자리에 매연이 피어나고, 매연이 걷히면 BONUS 숫자가 나타나게 한다
        ld a,0ffh                           ; 0BE4
        ld (spr_car1),a                     ; 0BE6  도주 차 왼쪽 스프라이트
        ld (spr_car2),a                     ; 0BE9  도주 차 오른쪽 스프라이트
        ld a,(car_seq)                      ; 0BEC  도주 차 연출의 진행 칸
        cp 0ffh                             ; 0BEF
        ret z                               ; 0BF1
        ld a,(car_seq)                      ; 0BF2
        or a                                ; 0BF5
        jp z,car_parked                     ; 0BF6  아직 타지 않은 차: 왼쪽 끝에 세워 둔다
        cp 01h                              ; 0BF9
        call z,car_snd                      ; 0BFB  첫 칸에서 시동 소리
        ld a,(car_seq)                      ; 0BFE
        ; 0~4 칸: 시동(떨림), 5~8 칸: 한 번 더 떨림
        sub 05h                             ; 0C01
        ld (car_phase),a                    ; 0C03  도주 차 구간 안의 위치
        jp c,car_shake                      ; 0C06  시동 거는 동안 차를 떤다
        sub 04h                             ; 0C09
        ld (car_phase),a                    ; 0C0B
        jp c,car_shake                      ; 0C0E
        ; 그 뒤 44칸: 오른쪽으로 달린다
        sub 2ch                             ; 0C11
        jp c,car_right                      ; 0C13  오른쪽으로 4화소씩 달린다
        ; 3칸씩 세 번: 방향을 바꾸는 그림
        sub 03h                             ; 0C16
        ld (car_phase),a                    ; 0C18
        jp c,car_turn                       ; 0C1B  차를 돌린다
        sub 03h                             ; 0C1E
        ld (car_phase),a                    ; 0C20
        jp c,car_turn                       ; 0C23
        sub 03h                             ; 0C26
        ld (car_phase),a                    ; 0C28
        jp c,car_turn                       ; 0C2B
        jp car_left                         ; 0C2E  왼쪽으로 4화소씩 달려 화면 밖으로 나간다

;------------------------------------------------------------------------------
; 차 소리
;   쓰는 곳: car_update
car_snd:
        ld a,0c8h                           ; 0C31
        ld (SND_CMD),a                      ; 0C33  사운드 CPU 에 보내는 명령
        ret                                 ; 0C36

; 아직 타지 않은 차: 왼쪽 끝에 세워 둔다
car_parked:
        ld a,00h                            ; 0C37
        ld (car_x),a                        ; 0C39  도주 차의 가로 위치
        ld (car_frame),a                    ; 0C3C  도주 차 그림 번호
        call car_sprites                    ; 0C3F  차 그림 번호에 맞는 스프라이트를 놓는다
        ret                                 ; 0C42

;------------------------------------------------------------------------------
; 시동 거는 동안 차를 떤다. [보호 장치의 함정이 여기 있다]
;   82F5 가 0 이 아니면(롬이 고쳐진 게 들통났으면) POP DE 를 하지 않고 넘어간다.
;   쌓아 둔 DE 가 남아 다음 RET 가 엉뚱한 곳으로 돌아가므로, 첫 스테이지를 깨자마자 프로그램이 멈춘다.
;   판본 B 는 이 여덟 바이트(0C43~0C50)를 NOP 로 지워 함정을 없앴다.
;   쓰는 곳: car_update
car_shake:
        push de                             ; 0C43
        ld de,bullet_timer                  ; 0C44  82F6 을 넣고 하나 줄여 82F5 를 만든다. 직접 주소를 쓰지 않은 것은 눈속임
        dec de                              ; 0C47
        ld a,(de)                           ; 0C48
        and a                               ; 0C49
        jp z,L_0C50                         ; 0C4A  정상
        jp car_right                        ; 0C4D  함정: 스택에 DE 가 남은 채로 진행
L_0C50:
        pop de                              ; 0C50
        ld a,02h                            ; 0C51
        ld (car_frame),a                    ; 0C53  도주 차 그림 번호
        ld a,(car_phase)                    ; 0C56  도주 차 구간 안의 위치
        cp 0ffh                             ; 0C59
        jp z,car_draw_next                  ; 0C5B  차를 그리고 다음 칸으로
        cp 0fch                             ; 0C5E
        jp z,car_draw_next                  ; 0C60
        ld a,01h                            ; 0C63
        ld (car_frame),a                    ; 0C65

; 차를 그리고 다음 칸으로
car_draw_next:
        call car_sprites                    ; 0C68  차 그림 번호에 맞는 스프라이트를 놓는다
        call car_smoke_spr                  ; 0C6B  운전석의 주인공 머리를 화면 밖에 치워 둔다
        ld a,(car_seq)                      ; 0C6E  도주 차 연출의 진행 칸
        inc a                               ; 0C71
        ld (car_seq),a                      ; 0C72
        ld a,(car_x)                        ; 0C75  도주 차의 가로 위치
        cp 0e0h                             ; 0C78  왼쪽 화면 밖(E0h)까지 나가면 끝
        ret nz                              ; 0C7A
        ld a,0ffh                           ; 0C7B
        ld (car_seq),a                      ; 0C7D
        ret                                 ; 0C80

; 오른쪽으로 4화소씩 달린다
car_right:
        ld a,01h                            ; 0C81
        ld (car_frame),a                    ; 0C83  도주 차 그림 번호
        ld a,(car_x)                        ; 0C86  도주 차의 가로 위치
        add a,04h                           ; 0C89
        ld (car_x),a                        ; 0C8B
        jp car_draw_next                    ; 0C8E  차를 그리고 다음 칸으로

; 차를 돌린다
car_turn:
        ld a,03h                            ; 0C91
        ld (car_frame),a                    ; 0C93  도주 차 그림 번호
        ld a,(car_phase)                    ; 0C96  도주 차 구간 안의 위치
        cp 0fdh                             ; 0C99
        jp nz,car_draw_next                 ; 0C9B  차를 그리고 다음 칸으로
        ld a,(car_x)                        ; 0C9E  도주 차의 가로 위치
        add a,04h                           ; 0CA1
        ld (car_x),a                        ; 0CA3
        ld a,07h                            ; 0CA6
        ld (car_frame),a                    ; 0CA8
        jp car_draw_next                    ; 0CAB

; 왼쪽으로 4화소씩 달려 화면 밖으로 나간다
car_left:
        ld a,04h                            ; 0CAE
        ld (car_frame),a                    ; 0CB0  도주 차 그림 번호
        ld a,(car_x)                        ; 0CB3  도주 차의 가로 위치
        sub 04h                             ; 0CB6
        ld (car_x),a                        ; 0CB8
        cp 0e0h                             ; 0CBB  화면 가장자리를 넘는 동안은 반쪽만 그리는 그림을 쓴다
        jp c,car_draw_next                  ; 0CBD  차를 그리고 다음 칸으로
        cp 0f0h                             ; 0CC0
        jp nc,car_draw_next                 ; 0CC2
        ld a,06h                            ; 0CC5
        ld (car_frame),a                    ; 0CC7
        jp car_draw_next                    ; 0CCA

;------------------------------------------------------------------------------
; 차 그림 번호에 맞는 스프라이트를 놓는다
;   쓰는 곳: car_parked, car_draw_next
car_sprites:
        ld b,00h                            ; 0CCD
        ld c,00h                            ; 0CCF
        ld d,06h                            ; 0CD1
        call screen_y                       ; 0CD3  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld a,h                              ; 0CD6
        or a                                ; 0CD7
        ret nz                              ; 0CD8  지하가 화면에 안 보이면 그리지 않음
        ld a,(car_frame)                    ; 0CD9  도주 차 그림 번호
        ld c,l                              ; 0CDC
        add a,a                             ; 0CDD
        add a,a                             ; 0CDE
        add a,a                             ; 0CDF
        add a,a                             ; 0CE0
        ld e,a                              ; 0CE1
        ld d,00h                            ; 0CE2
        ld hl,tbl_car                       ; 0CE4  도주 차 그림 8가지
        add hl,de                           ; 0CE7
        ld de,spr_car1                      ; 0CE8  도주 차 왼쪽 스프라이트
        ld b,03h                            ; 0CEB
        call car_put_sprite                 ; 0CED  그림 표에서 스프라이트 하나를 꺼내 놓는다
        call car_put_sprite                 ; 0CF0
        ld a,(car_frame)                    ; 0CF3  도주 차 그림 번호
        or a                                ; 0CF6
        ret z                               ; 0CF7  서 있는 차는 두 칸뿐
        ld de,spr_bullet                    ; 0CF8  총알 스프라이트 일곱 칸
        ld b,02h                            ; 0CFB
        call car_put_sprite                 ; 0CFD
        ld de,spr_player_low                ; 0D00  주인공 아랫몸 스프라이트

;------------------------------------------------------------------------------
; 그림 표에서 스프라이트 하나를 꺼내 놓는다
;   표의 한 칸 = x 차이, y 차이, 속성, 그림 번호
;   쓰는 곳: car_sprites
car_put_sprite:
        ld a,b                              ; 0D03
        ld (de),a                           ; 0D04
        inc de                              ; 0D05
        ld a,(car_x)                        ; 0D06  도주 차의 가로 위치
        add a,(hl)                          ; 0D09
        inc hl                              ; 0D0A
        ld (de),a                           ; 0D0B
        inc de                              ; 0D0C
        ld a,c                              ; 0D0D
        add a,(hl)                          ; 0D0E
        inc hl                              ; 0D0F
        ld (de),a                           ; 0D10
        inc de                              ; 0D11
        ld a,(hl)                           ; 0D12
        ld (de),a                           ; 0D13
        inc hl                              ; 0D14
        inc de                              ; 0D15
        ld a,(hl)                           ; 0D16
        ld (de),a                           ; 0D17
        inc hl                              ; 0D18
        inc de                              ; 0D19
        ret                                 ; 0D1A

;------------------------------------------------------------------------------
; 운전석의 주인공 머리를 화면 밖에 치워 둔다
;   쓰는 곳: car_draw_next
car_smoke_spr:
        ld hl,spr_player                    ; 0D1B  주인공 스프라이트 두 칸
        ld (hl),04h                         ; 0D1E
        inc hl                              ; 0D20
        ld (hl),0f0h                        ; 0D21
        inc hl                              ; 0D23
        ld (hl),3eh                         ; 0D24
        inc hl                              ; 0D26
        ld (hl),04h                         ; 0D27
        inc hl                              ; 0D29
        ld (hl),03h                         ; 0D2A
        ret                                 ; 0D2C

;------------------------------------------------------------------------------
; 도주 차 그림 8가지(한 가지에 스프라이트 4칸, 한 칸에 4바이트)
;   스프라이트 순서: 차 왼쪽, 차 오른쪽, 앞이나 뒤의 덧그림(6Bh), 주인공 머리(4Eh)
tbl_car:
        db 10h,00h,01h,6dh,20h,00h,01h,6ch,00h,00h,01h,00h,00h,00h,00h,00h ; 0D2D  0: 서 있는 차
        db 10h,00h,01h,6dh,20h,00h,01h,6ch,00h,00h,01h,00h,14h,07h,01h,4eh ; 0D3D  1: 오른쪽으로 달림
        db 10h,02h,01h,6dh,20h,02h,01h,6ch,00h,02h,01h,6bh,14h,09h,01h,4eh ; 0D4D  2: 시동(2화소 내려앉음)
        db 10h,00h,00h,6eh,20h,00h,00h,6fh,00h,00h,01h,00h,00h,00h,00h,00h ; 0D5D  3: 방향 바꾸는 중
        db 00h,00h,00h,6ch,10h,00h,00h,6dh,00h,00h,00h,00h,0ch,07h,00h,4eh ; 0D6D  4: 왼쪽으로 달림
        db 00h,02h,00h,6ch,10h,02h,00h,6dh,20h,02h,00h,6bh,0ch,09h,00h,4eh ; 0D7D  5: 왼쪽 시동. [안 쓰임] 이 번호를 넣는 코드가 없다
        db 00h,00h,00h,00h,10h,00h,00h,6dh,00h,00h,00h,00h,0ch,07h,00h,4eh ; 0D8D  6: 왼쪽 화면 가장자리를 넘는 중
        db 00h,00h,00h,00h,10h,02h,00h,6eh,20h,02h,00h,6fh,00h,00h,00h,00h ; 0D9D  7: 방향 바꾸기 끝

;------------------------------------------------------------------------------
; 차가 지나간 자리에 매연이 피어나고, 매연이 걷히면 BONUS 숫자가 나타나게 한다
;   타일 26칸(bonus_text2)에 칸마다 2틱씩 늦게 같은 애니메이션을 건다.
;   쓰는 곳: car_update
bonus_smoke:
        ld a,(car_seq)                      ; 0DAD  도주 차 연출의 진행 칸
        cp 0ffh                             ; 0DB0
        ret z                               ; 0DB2
        or a                                ; 0DB3
        ret z                               ; 0DB4
        cp 01h                              ; 0DB5  첫 칸에서 글자를 만든다
        jp z,bonus_make_text                ; 0DB7  보너스 점수를 큰 글자 타일 번호로 바꾼다
        sub 07h                             ; 0DBA
        ret c                               ; 0DBC
        ld hl,bonus_text2                   ; 0DBD  BONUS 큰 글자 아랫줄 버퍼
        ld d,a                              ; 0DC0
        ld b,09h                            ; 0DC1
L_0DC3:
        call ram_smoke_tile                 ; 0DC3
        dec d                               ; 0DC6
        dec d                               ; 0DC7
        inc hl                              ; 0DC8
        djnz L_0DC3                         ; 0DC9
        ; BONUS 다섯 글자
        ld b,05h                            ; 0DCB
        ld c,00h                            ; 0DCD
L_0DCF:
        call bonus_char_anim                ; 0DCF  매연 뒤에 글자가 남는 칸의 애니메이션
        inc c                               ; 0DD2
        dec d                               ; 0DD3
        dec d                               ; 0DD4
        inc hl                              ; 0DD5
        djnz L_0DCF                         ; 0DD6
        call ram_smoke_tile                 ; 0DD8
        dec d                               ; 0DDB
        dec d                               ; 0DDC
        inc hl                              ; 0DDD
        ; 숫자 다섯 자리
        ld b,05h                            ; 0DDE
        ld c,05h                            ; 0DE0
L_0DE2:
        call bonus_char_anim                ; 0DE2  매연 뒤에 글자가 남는 칸의 애니메이션
        inc c                               ; 0DE5
        dec d                               ; 0DE6
        dec d                               ; 0DE7
        inc hl                              ; 0DE8
        djnz L_0DE2                         ; 0DE9
        ld b,06h                            ; 0DEB
L_0DED:
        call ram_smoke_tile                 ; 0DED
        dec d                               ; 0DF0
        dec d                               ; 0DF1
        inc hl                              ; 0DF2
        djnz L_0DED                         ; 0DF3
        ret                                 ; 0DF5

; 보너스 점수를 큰 글자 타일 번호로 바꾼다
bonus_make_text:
        ld de,bonus_text1_end               ; 0DF6  보너스 숫자 윗줄의 마지막 자리
        ld hl,stage_bonus                   ; 0DF9  스테이지 보너스
        ld b,03h                            ; 0DFC
L_0DFE:
        ld c,(hl)                           ; 0DFE
        ld a,c                              ; 0DFF
        and 0fh                             ; 0E00
        add a,a                             ; 0E02
        add a,0c6h                          ; 0E03  큰 숫자 0 의 타일은 C6h, 한 글자에 두 타일씩
        ld (de),a                           ; 0E05
        dec de                              ; 0E06
        ld a,c                              ; 0E07
        rrca                                ; 0E08
        rrca                                ; 0E09
        rrca                                ; 0E0A
        rrca                                ; 0E0B
        and 0fh                             ; 0E0C
        add a,a                             ; 0E0E
        add a,0c6h                          ; 0E0F
        ld (de),a                           ; 0E11
        dec de                              ; 0E12
        inc hl                              ; 0E13
        djnz L_0DFE                         ; 0E14
        ; 앞자리의 0 을 지운다
        ld hl,bonus_text1_num               ; 0E16  보너스 숫자 윗줄 자리
L_0E19:
        ld a,(hl)                           ; 0E19
        cp 0c6h                             ; 0E1A
        jr nz,L_0E23                        ; 0E1C
        ld (hl),00h                         ; 0E1E
        inc hl                              ; 0E20
        jr L_0E19                           ; 0E21
L_0E23:
        ; BONUS 다섯 글자(타일 DAh 부터)
        ld hl,bonus_text1                   ; 0E23  지하 바닥에 깔리는 BONUS 큰 글자 윗줄 버퍼
        ld a,0dah                           ; 0E26
        ld b,05h                            ; 0E28
L_0E2A:
        ld (hl),a                           ; 0E2A
        add a,02h                           ; 0E2B
        inc hl                              ; 0E2D
        djnz L_0E2A                         ; 0E2E
        ld hl,bonus_text2                   ; 0E30  BONUS 큰 글자 아랫줄 버퍼
        xor a                               ; 0E33
        ld b,1ah                            ; 0E34  매연 자리 26칸 비우기
L_0E36:
        ld (hl),a                           ; 0E36
        inc hl                              ; 0E37
        djnz L_0E36                         ; 0E38
        ret                                 ; 0E3A

;------------------------------------------------------------------------------
; 매연 뒤에 글자가 남는 칸의 애니메이션
;   쓰는 곳: bonus_smoke
bonus_char_anim:
        ld a,d                              ; 0E3B
        or a                                ; 0E3C
        ret m                               ; 0E3D
        cp 08h                              ; 0E3E
        jp c,ram_smoke_grow                 ; 0E40
        sub 08h                             ; 0E43
        ld e,a                              ; 0E45
        cp 14h                              ; 0E46  20단계가 지나면 진짜 글자를 놓는다
        jr z,bonus_char_final               ; 0E48  글자를 놓는다
        ret nc                              ; 0E4A
        push hl                             ; 0E4B
        push bc                             ; 0E4C
        ld hl,tbl_smoke                     ; 0E4D  매연이 피어오르는 타일 순서
        ld b,00h                            ; 0E50
        ld c,e                              ; 0E52
        add hl,bc                           ; 0E53
        ld a,(hl)                           ; 0E54
        pop bc                              ; 0E55
        pop hl                              ; 0E56
        ld (hl),a                           ; 0E57
        ret                                 ; 0E58

; 글자를 놓는다
bonus_char_final:
        push hl                             ; 0E59
        push bc                             ; 0E5A
        ld hl,bonus_text1                   ; 0E5B  지하 바닥에 깔리는 BONUS 큰 글자 윗줄 버퍼
        ld b,00h                            ; 0E5E
        add hl,bc                           ; 0E60
        ld a,(hl)                           ; 0E61
        pop bc                              ; 0E62
        pop hl                              ; 0E63
        ld (hl),a                           ; 0E64
        ret                                 ; 0E65

;------------------------------------------------------------------------------
; 매연이 피어오르는 타일 순서
tbl_smoke:
        db 0e4h,0e6h,0e8h,0e8h,0e6h,0e4h,0e6h,0eah,0eah,0e6h ; 0E66
        db 0e4h,0e6h,0e8h,0e8h,0e6h,0e4h,0e6h,0eah,0eah,0e6h ; 0E70

;------------------------------------------------------------------------------
; 화면 주사 때 보너스 글자 26칸을 두 줄로 찍는다
;   쓰는 곳: vbl_mode6
bonus_vbl:
        ld a,(car_seq)                      ; 0E7A  도주 차 연출의 진행 칸
        or a                                ; 0E7D
        ret z                               ; 0E7E
        ret m                               ; 0E7F
        cp 02h                              ; 0E80
        jr z,bonus_load_font                ; 0E82  보너스 큰 글자의 매연 모양을 본체 롬에서 글자 모양 램으로 옮긴다
        ld hl,bonus_text2                   ; 0E84  BONUS 큰 글자 아랫줄 버퍼
        ld de,VRAM_TXT+2c1h                 ; 0E87  타일맵1(글자) 22행 1열
        ld bc,001ah                         ; 0E8A
        ldir                                ; 0E8D
        ld hl,bonus_text2                   ; 0E8F
        ld de,VRAM_TXT+2e1h                 ; 0E92  타일맵1(글자) 23행 1열
        ld b,1ah                            ; 0E95
L_0E97:
        ld a,(hl)                           ; 0E97
        inc a                               ; 0E98  아랫줄은 타일 번호 + 1
        ld (de),a                           ; 0E99
        inc hl                              ; 0E9A
        inc de                              ; 0E9B
        djnz L_0E97                         ; 0E9C
        ret                                 ; 0E9E

; 보너스 큰 글자의 매연 모양을 본체 롬에서 글자 모양 램으로 옮긴다
bonus_load_font:
        ld hl,CHRAM+700h                    ; 0E9F  글자 모양 램 +700
        ld b,68h                            ; 0EA2  타일 13개분
L_0EA4:
        ld (hl),00h                         ; 0EA4
        inc hl                              ; 0EA6
        djnz L_0EA4                         ; 0EA7
        ld hl,tbl_smoke_font                ; 0EA9  이 모양만 그림 롬이 아니라 본체 롬 끝에 들어 있다
        ld de,CHRAM+0f00h                   ; 0EAC  글자 모양 램 +F00
        ld bc,0068h                         ; 0EAF
        ldir                                ; 0EB2
        ld hl,CHRAM+1700h                   ; 0EB4  글자 모양 램 +1700
        ld b,68h                            ; 0EB7
L_0EB9:
        ld (hl),00h                         ; 0EB9
        inc hl                              ; 0EBB
        djnz L_0EB9                         ; 0EBC
        ret                                 ; 0EBE

;==============================================================================
; 엘리베이터 전체 처리
;==============================================================================

;------------------------------------------------------------------------------
; 엘리베이터 11대를 움직이고 그린다
;   쓰는 곳: stage_escape_loop, return_loop, return_shoot, ride_basement_tick, intro_tick, stage_tick
elevators_update:
        call elev_merge_cmds                ; 0EBF  같은 통로를 쓰는 엘리베이터의 명령을 합친다
        call elev_take_cmds                 ; 0EC2  탄 사람의 명령을 통로별 조종값에 옮긴다
        call elev_apply_ctl                 ; 0EC5  통로별 조종값을 그리기 상태로 옮긴다
        call elev_ai_requests               ; 0EC8  적이 부른 엘리베이터의 명령을 통로별로 넘긴다
        call elevs_move_draw                ; 0ECB  엘리베이터를 움직이고, 새로 드러나거나 사라진 줄만 다시 그린다
        call elev_clear_cmds                ; 0ECE  모든 명령 칸을 '없음'으로 되돌린다
        ret                                 ; 0ED1

;------------------------------------------------------------------------------
; 같은 통로를 쓰는 엘리베이터의 명령을 합친다
;   8, 9, 10번에 내린 명령은 모두 3번 통로로, 7번에 내린 명령은 0번 통로로 간다.
;   쓰는 곳: elevators_update
elev_merge_cmds:
        ld a,(elev8_cmd)                    ; 0ED2  아홉째 엘리베이터의 명령
        cp 80h                              ; 0ED5  80h 는 명령 없음
        jp z,L_0EDD                         ; 0ED7
        ld (elev3_cmd),a                    ; 0EDA  넷째 엘리베이터의 명령
L_0EDD:
        ld a,(elev9_cmd)                    ; 0EDD  열째 엘리베이터의 명령
        cp 80h                              ; 0EE0
        jp z,L_0EE8                         ; 0EE2
        ld (elev3_cmd),a                    ; 0EE5
L_0EE8:
        ld a,(elev10_cmd)                   ; 0EE8  열한째 엘리베이터의 명령
        cp 80h                              ; 0EEB
        jp z,L_0EF3                         ; 0EED
        ld (elev3_cmd),a                    ; 0EF0
L_0EF3:
        ld a,(elev7_cmd)                    ; 0EF3  여덟째 엘리베이터의 명령
        cp 80h                              ; 0EF6
        ret z                               ; 0EF8
        ld (elev_cmd0),a                    ; 0EF9  첫 엘리베이터에 내린 명령
        ret                                 ; 0EFC

;------------------------------------------------------------------------------
; 탄 사람의 명령을 통로별 조종값에 옮긴다. 보호칩의 램 코드도 한 바이트씩 받는다
;   쓰는 곳: elevators_update
elev_take_cmds:
        ld hl,elev_cmd0                     ; 0EFD  첫 엘리베이터에 내린 명령
        ld de,elev_ctl                      ; 0F00  통로 7개의 엘리베이터 조종값 쌍
        ld b,07h                            ; 0F03
L_0F05:
        ld a,(hl)                           ; 0F05
        cp 80h                              ; 0F06
        jr z,L_0F0F                         ; 0F08
        ld (de),a                           ; 0F0A
        inc de                              ; 0F0B
        xor a                               ; 0F0C  대기 시간을 0 으로 해서 바로 움직이게 한다
        ld (de),a                           ; 0F0D
        dec de                              ; 0F0E
L_0F0F:
        inc de                              ; 0F0F
        inc de                              ; 0F10
        push de                             ; 0F11
        ld de,0008h                         ; 0F12
        add hl,de                           ; 0F15
        pop de                              ; 0F16
        djnz L_0F05                         ; 0F17
        ; 스테이지가 진행되는 동안 보호칩에서 매연 코드 37바이트를 몰래 받아 온다
        ld hl,mcu_dl1_idx                   ; 0F19  보호칩에서 받는 첫째 램 코드의 진행 번호
        bit 6,(hl)                          ; 0F1C
        ret nz                              ; 0F1E  다 받았으면 끝
        call mcu_set_bank                   ; 0F1F  표의 0번 묶음
        ld a,(hl)                           ; 0F22
        inc (hl)                            ; 0F23
        rst 028h                            ; 0F24  RST 28h: 보호칩 표에서 한 바이트를 읽는다
        ld hl,mcu_dl1_idx                   ; 0F25
        ld c,(hl)                           ; 0F28
        add hl,bc                           ; 0F29
        ccf                                 ; 0F2A
        ld c,25h                            ; 0F2B  805B 를 직접 쓰지 않고 8080 + 순번 - 37 로 계산해 감춘다
        sbc hl,bc                           ; 0F2D
        ld (hl),a                           ; 0F2F
        ret                                 ; 0F30

;------------------------------------------------------------------------------
; 적이 부른 엘리베이터의 명령을 통로별로 넘긴다
;   쓰는 곳: elevators_update
elev_ai_requests:
        ld a,(elev_req7)                    ; 0F31  엘리베이터 7번의 이동 명령
        cp 80h                              ; 0F34
        jr z,L_0F3B                         ; 0F36
        ld (elev_req),a                     ; 0F38  엘리베이터 이동 명령 모음
L_0F3B:
        ld hl,elev_req8                     ; 0F3B  엘리베이터 8~10번의 이동 명령
        ld de,elev_req3                     ; 0F3E  엘리베이터 3번부터의 이동 명령
        ld b,03h                            ; 0F41
L_0F43:
        ld a,(hl)                           ; 0F43
        cp 80h                              ; 0F44
        jr z,L_0F49                         ; 0F46
        ld (de),a                           ; 0F48
L_0F49:
        inc hl                              ; 0F49
        djnz L_0F43                         ; 0F4A
        ld de,elev_req                      ; 0F4C
        ld hl,elevdraw_speed0               ; 0F4F  첫 엘리베이터의 실제 속도 칸
        ld b,07h                            ; 0F52
L_0F54:
        ld a,(de)                           ; 0F54
        cp 80h                              ; 0F55
        jp z,L_0F5B                         ; 0F57
        ld (hl),a                           ; 0F5A
L_0F5B:
        inc de                              ; 0F5B
        push de                             ; 0F5C
        ld de,0015h                         ; 0F5D
        add hl,de                           ; 0F60
        pop de                              ; 0F61
        djnz L_0F54                         ; 0F62
        ret                                 ; 0F64

;------------------------------------------------------------------------------
; 통로별 조종값을 그리기 상태로 옮긴다
;   쓰는 곳: elevators_update
elev_apply_ctl:
        ld a,(scroll_floor)                 ; 0F65  화면 맨 아래에 걸린 층 번호
        cp 14h                              ; 0F68  20층보다 위가 보일 때
        jr c,L_0F84                         ; 0F6A
        ld a,(elev10_floor)                 ; 0F6C  열한째 엘리베이터의 층
        cp 1eh                              ; 0F6F  맨 위 엘리베이터(10번)가 30층에 있으면
        jr c,L_0F84                         ; 0F71
        ld a,0feh                           ; 0F73  저절로 내려오게 한다
        ld (elev_ctl_s3),a                  ; 0F75  3번 통로 조종값
        ld a,(elev3_cmd)                    ; 0F78  넷째 엘리베이터의 명령
        cp 02h                              ; 0F7B
        jr nz,L_0F84                        ; 0F7D
        ld a,0fh                            ; 0F7F  주인공이 손잡이를 내리고 있으면 15틱 쉬었다가
        ld (elev_ctl_s3w),a                 ; 0F81
L_0F84:
        ld de,elev_ctl                      ; 0F84  통로 7개의 엘리베이터 조종값 쌍
        ld hl,elevdraw_speed0               ; 0F87  첫 엘리베이터의 실제 속도 칸
        ld b,07h                            ; 0F8A
L_0F8C:
        ld a,(de)                           ; 0F8C
        ld (hl),a                           ; 0F8D
        inc de                              ; 0F8E
        inc de                              ; 0F8F
        push de                             ; 0F90
        ld de,0015h                         ; 0F91
        add hl,de                           ; 0F94
        pop de                              ; 0F95
        djnz L_0F8C                         ; 0F96
        ret                                 ; 0F98

;------------------------------------------------------------------------------
; 모든 명령 칸을 '없음'(80h)으로 되돌린다
;   쓰는 곳: elevators_update, elev_init_all
elev_clear_cmds:
        ld hl,elev_cmd0                     ; 0F99  첫 엘리베이터에 내린 명령
        ld de,0008h                         ; 0F9C
        ld b,0bh                            ; 0F9F
        ld a,80h                            ; 0FA1
L_0FA3:
        ld (hl),a                           ; 0FA3
        add hl,de                           ; 0FA4
        djnz L_0FA3                         ; 0FA5
        ld hl,elev_req                      ; 0FA7  엘리베이터 이동 명령 모음
        ld b,0bh                            ; 0FAA
L_0FAC:
        ld (hl),a                           ; 0FAC
        inc hl                              ; 0FAD
        djnz L_0FAC                         ; 0FAE
        ret                                 ; 0FB0

;==============================================================================
; 동전과 크레딧
;==============================================================================

;------------------------------------------------------------------------------
; 딥스위치 2 에서 요금을 읽는다
;   아래 4비트가 왼쪽 투입구, 위 4비트가 오른쪽 투입구다.
;   쓰는 곳: settings_init
coin_setup:
        ld hl,coinage_a                     ; 0FB1  왼쪽 투입구 요금
        ld a,(dsw2)                         ; 0FB4  딥스위치 2
        call coin_decode                    ; 0FB7  요금 4비트를 로 푼다
        ld hl,coinage_b                     ; 0FBA  오른쪽 투입구 요금
        ld a,(dsw2)                         ; 0FBD
        rrca                                ; 0FC0
        rrca                                ; 0FC1
        rrca                                ; 0FC2
        rrca                                ; 0FC3
        call coin_decode                    ; 0FC4
        xor a                               ; 0FC7
        ld (credits),a                      ; 0FC8  크레딧 수
        ld (coin_cnt_a),a                   ; 0FCB  왼쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ld (coin_cnt_b),a                   ; 0FCE  오른쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ret                                 ; 0FD1

;------------------------------------------------------------------------------
; 요금 4비트를 (동전 수, 크레딧 수)로 푼다
;   0~7: 동전 9~2개에 1크레딧. 8~15: 동전 1개에 8~1크레딧.
;   쓰는 곳: coin_setup
coin_decode:
        and 0fh                             ; 0FD2
        cp 08h                              ; 0FD4
        jr nc,L_0FE1                        ; 0FD6
        sub 09h                             ; 0FD8
        neg                                 ; 0FDA
        ld (hl),a                           ; 0FDC
        inc hl                              ; 0FDD
        ld (hl),01h                         ; 0FDE
        ret                                 ; 0FE0
L_0FE1:
        ld (hl),01h                         ; 0FE1
        inc hl                              ; 0FE3
        sub 10h                             ; 0FE4
        neg                                 ; 0FE6
        ld (hl),a                           ; 0FE8
        ret                                 ; 0FE9

;------------------------------------------------------------------------------
; 모인 동전을 크레딧으로 바꾼다
;   쓰는 곳: wait_tick, wait_tick_auth
coin_to_credit:
        ld a,(screen_mode)                  ; 0FEA  화면 상태 번호
        or a                                ; 0FED
        ret z                               ; 0FEE  전원을 켠 직후에는 하지 않음
        call coin_lockout                   ; 0FEF  크레딧이 9 면 동전 투입구를 잠근다
        ld a,(coin_cnt_a)                   ; 0FF2  왼쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ld hl,coinage_a                     ; 0FF5  왼쪽 투입구 요금
        call coin_exchange                  ; 0FF8  투입구 하나의 동전을 크레딧으로 바꾼다
        ld a,b                              ; 0FFB
        ld (coin_cnt_a),a                   ; 0FFC
        call coin_lockout                   ; 0FFF
        ld a,(dsw3)                         ; 1002  딥스위치 3
        bit 7,a                             ; 1005  딥스위치 3 의 비트7: 오른쪽 투입구를 쓰지 않음
        ret nz                              ; 1007
        ld a,(coin_cnt_b)                   ; 1008  오른쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ld hl,coinage_b                     ; 100B  오른쪽 투입구 요금
        call coin_exchange                  ; 100E
        ld a,b                              ; 1011
        ld (coin_cnt_b),a                   ; 1012
        call coin_lockout                   ; 1015
        ret                                 ; 1018

;------------------------------------------------------------------------------
; 투입구 하나의 동전을 크레딧으로 바꾼다
;   쓰는 곳: coin_to_credit
coin_exchange:
        ld b,a                              ; 1019
        ld a,(credits)                      ; 101A  크레딧 수
        ld c,a                              ; 101D
        ld d,(hl)                           ; 101E
        inc hl                              ; 101F
        ld e,(hl)                           ; 1020
L_1021:
        ld a,b                              ; 1021
        sub d                               ; 1022
        jr c,L_1031                         ; 1023
        ld b,a                              ; 1025
        ld a,c                              ; 1026
        add a,e                             ; 1027
        cp 09h                              ; 1028  크레딧은 9 까지
        jr c,L_102E                         ; 102A
        ld a,09h                            ; 102C
L_102E:
        ld c,a                              ; 102E
        jr L_1021                           ; 102F
L_1031:
        ld a,c                              ; 1031
        ld (credits),a                      ; 1032  크레딧 수
        ret                                 ; 1035

;------------------------------------------------------------------------------
; 크레딧이 9 면 동전 투입구를 잠근다
;   쓰는 곳: coin_to_credit
coin_lockout:
        ld a,(credits)                      ; 1036  크레딧 수
        cp 09h                              ; 1039
        jr nc,coin_lock                     ; 103B  투입구 잠금
        xor a                               ; 103D
        ld (secret_flag),a                  ; 103E  시작 버튼마다 숨은 루틴을 한 번만 부르게 하는 표시
        ld a,(ctl_shadow)                   ; 1041  제어 포트 D50E 에 마지막으로 쓴 값
        or 01h                              ; 1044
        ld (ctl_shadow),a                   ; 1046
        ld (CONTROL),a                      ; 1049  제어 포트
        ret                                 ; 104C

; 투입구 잠금
coin_lock:
        ld a,(ctl_shadow)                   ; 104D  제어 포트 D50E 에 마지막으로 쓴 값
        and 0feh                            ; 1050
        ld (ctl_shadow),a                   ; 1052
        ld (CONTROL),a                      ; 1055  제어 포트
        ret                                 ; 1058

;------------------------------------------------------------------------------
; 동전 스위치를 읽어 센다(화면 주사마다)
;   쓰는 곳: irq_common
coin_poll:
        ld hl,coin_cnt_a                    ; 1059  왼쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ld a,(coin_prev1)                   ; 105C  직전 동전 입력
        ld b,a                              ; 105F
        ld a,(IN_SYS)                       ; 1060  동전과 시작 버튼
        ld (coin_prev1),a                   ; 1063
        cpl                                 ; 1066
        and b                               ; 1067  이번에 새로 눌린(1 에서 0) 비트만
        ld b,a                              ; 1068
        bit 5,b                             ; 1069
        jr z,L_1073                         ; 106B
        ld a,0c1h                           ; 106D  동전 소리
        ld (SND_CMD),a                      ; 106F  사운드 CPU 에 보내는 명령
        inc (hl)                            ; 1072
L_1073:
        ld a,(dsw3)                         ; 1073  딥스위치 3
        bit 7,a                             ; 1076
        jr nz,coin_service                  ; 1078  서비스 동전
        bit 4,b                             ; 107A
        jr z,coin_service                   ; 107C
        inc hl                              ; 107E
        ld a,0c1h                           ; 107F
        ld (SND_CMD),a                      ; 1081
        inc (hl)                            ; 1084

;------------------------------------------------------------------------------
; 서비스 동전
;   신호가 켜지고 정확히 3번째 화면 주사까지 유지돼야 한 크레딧을 준다. 아주 짧은 잡음은 무시된다.
;   쓰는 곳: coin_poll
coin_service:
        ld a,(coin_prev2)                   ; 1085  직전 서비스 동전 입력
        ld b,a                              ; 1088
        ld a,(IN_MISC)                      ; 1089  서비스 동전, 틸트
        ld (coin_prev2),a                   ; 108C
        bit 4,a                             ; 108F
        ret z                               ; 1091
        bit 4,b                             ; 1092
        jr nz,L_109C                        ; 1094
        ld a,03h                            ; 1096
        ld (service_t),a                    ; 1098  서비스 동전 신호 길이
        ret                                 ; 109B
L_109C:
        ld a,(service_t)                    ; 109C
        dec a                               ; 109F
        ret m                               ; 10A0
        ld (service_t),a                    ; 10A1
        ret nz                              ; 10A4
        ld a,(credits)                      ; 10A5  크레딧 수
        cp 09h                              ; 10A8
        ret nc                              ; 10AA
        inc a                               ; 10AB
        ld (credits),a                      ; 10AC
        ret                                 ; 10AF

;------------------------------------------------------------------------------
; 화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
;   쓰는 곳: vbl_mode3, vbl_mode4, vbl_mode5, vbl_mode8, insert_coin_draw, start_screen_init 외 2곳
show_credit:
        ld a,(dsw1)                         ; 10B0  딥스위치 1
        bit 2,a                             ; 10B3  무료 플레이인가
        jr nz,show_free_play                ; 10B5  무료 플레이면 숫자 대신 글자를 찍는다
        ld a,(credits)                      ; 10B7  크레딧 수
        add a,10h                           ; 10BA  숫자 타일은 10h 부터
        ld (VRAM_TXT+3beh),a                ; 10BC  타일맵1(글자) 29행 30열
        ret                                 ; 10BF

; 무료 플레이면 숫자 대신 글자를 찍는다
show_free_play:
        ld hl,txt_free_play                 ; 10C0  [버그] "FREE PLAY" 뒤에 필요 없는 E 가 하나 더 들어 있다
        ld de,VRAM_TXT+3b7h                 ; 10C3  타일맵1(글자) 29행 23열
        call print                          ; 10C6  FF 가 나올 때까지 글자를 찍는다
        ret                                 ; 10C9

;------------------------------------------------------------------------------
; [버그] "FREE PLAY" 뒤에 필요 없는 E 가 하나 더 들어 있다
;   문구 9글자가 딱 줄 끝에 맞으므로 열 번째 글자 E 는 다음 줄 맨 앞(화면 밖)에 찍혀 보이지 않는다.
txt_free_play:
        db 27h,1fh,1eh,1eh,33h,1ah,1bh,1ch,1dh,1eh,0ffh ; 10CA  "FREE PLAYE"

;------------------------------------------------------------------------------
; [숨은 코드] 화면 한가운데에 "TAITO" 를 쓰거나 지운다
;   2F1Fh 의 짧은 코드가 IX = 10D5h(자기 자신의 주소)로 맞춰 놓고 여기로 뛴다. 자료는 모두 IX + 37h
;   뒤에 있어서, 롬을 훑어봐도 화면 주소나 글자가 바로 보이지 않는다.
;   글자마다 앞 자료와의 차이를 구한 다음, 화면에 이미 있는 값을 뺀다. 그래서 빈 화면에 하면 글자가
;   써지고, 글자가 있는 화면에 한 번 더 하면 지워진다.
secret_draw:
        ld b,(ix+55)                        ; 10D5  글자 수 5
        ld h,(ix+57)                        ; 10D8  화면 주소 C633h
        ld c,(ix+56)                        ; 10DB  첫 글자를 풀 열쇠 14h
        ld l,(ix+58)                        ; 10DE
L_10E1:
        ; 화면 주소를 거꾸로 가며 O, T, I, A, T 순서로 쓴다
        dec hl                              ; 10E1
        inc ix                              ; 10E2
        ld a,(ix+58)                        ; 10E4
        sub c                               ; 10E7  앞 자료를 빼면 타일 번호
        ld c,a                              ; 10E8
        sub (hl)                            ; 10E9  화면에 있던 값을 뺀다(같은 글자면 0 = 지워짐)
        ld (hl),a                           ; 10EA
        djnz L_10E1                         ; 10EB
        cp 00h                              ; 10ED  마지막에 쓴 값이 0 이면 지운 것
        jp z,secret_ret                     ; 10EF  지웠으면 평소의 시작 처리로 돌아간다
        ; 썼으면 버튼을 놓을 때까지 기다리는 루틴(7227h)을 부를 값을 꺼낸다
        ld h,(ix+59)                        ; 10F2
        ld a,(ix+61)                        ; 10F5  기다릴 버튼 값 E7h(위 + 총)
        ld b,(ix+62)                        ; 10F8
        ld l,(ix+60)                        ; 10FB
        push hl                             ; 10FE
        ld l,(ix+63)                        ; 10FF
        ld h,(ix+64)                        ; 1102
        push hl                             ; 1105
        pop ix                              ; 1106  다음에 돌아갈 곳 = 다시 여기(지우러)
        pop hl                              ; 1108  HL = D408h, 1번 플레이어 조작
        jp secret_hold                      ; 1109  [숨은 코드] 위와 총 버튼을 누르고 있는 동안 멈춰 있는다

;------------------------------------------------------------------------------
; [숨은 자료] 글자 수, 열쇠, 화면 주소, 글자 5개, 조작 포트 주소, 돌아갈 주소
secret_data:
        db 05h,14h,0c6h,33h,43h,60h,5dh,48h,4dh,0d4h,08h,0e7h,0c9h,0d5h,10h ; 110C

;------------------------------------------------------------------------------
; 시연(데모) 한 판을 돌린다
;   세 가지 데모(28층, 18층, 5층에서 시작)를 번갈아 보여 준다. 데모는 녹화된 조작과
;   난수 씨앗을 그대로 재생하므로 항상 똑같이 흘러간다.
;   쓰는 곳: main_demo
demo_play:
        nop                                 ; 111B  다섯 바이트가 NOP 로 지워져 있다. 개발 중의 코드를 지운 자리로 보인다(추측)
        nop                                 ; 111C
        nop                                 ; 111D
        nop                                 ; 111E
        nop                                 ; 111F
        ld a,02h                            ; 1120  2 = 재생. 여기를 1 로 바꾸면 녹화 모드가 된다
        ld (demo_mode),a                    ; 1122  데모 상태
        ld a,(demo_no)                      ; 1125  다음에 보여 줄 데모 번호
        or a                                ; 1128
        jp z,demo_0                         ; 1129  데모 0
        dec a                               ; 112C
        jp z,demo_1                         ; 112D  데모 1
        ; 데모 2: 5층에서 시작
        ld hl,demo_data2                    ; 1130  데모 2
        ld (demo_ptr),hl                    ; 1133  데모 입력 기록의 읽는 위치
        ld a,05h                            ; 1136
        ld (start_floor),a                  ; 1138  시작하거나 되살아날 층

; 데모 공통 준비
demo_common:
        xor a                               ; 113B
        ld (tick_wait),a                    ; 113C  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ld (lives),a                        ; 113F  남은 목숨
        ld (VIDMODE),a                      ; 1142  화면 켜기와 뒤집기
        call demo_seed                      ; 1145  데모 자료의 첫 두 바이트에서 난수 씨앗을 꺼낸다
        ld a,02h                            ; 1148  데모는 언제나 3라운드 난이도
        ld (round),a                        ; 114A  현재 라운드
        call stage_vars                     ; 114D  스테이지마다 새로 정하는 값
        call stage_init                     ; 1150  전등, 문, 지하 통로, 스크롤을 새로 정한다
        call elev_init                      ; 1153  엘리베이터를 처음 상태로 만든다
        call stage_resume                   ; 1156  스테이지를 이어서 시작한다
        ret                                 ; 1159

; 데모 1: 18층에서 시작
demo_1:
        ld hl,demo_data1                    ; 115A  데모 1
        ld (demo_ptr),hl                    ; 115D  데모 입력 기록의 읽는 위치
        ld a,12h                            ; 1160
        ld (start_floor),a                  ; 1162  시작하거나 되살아날 층
        jr demo_common                      ; 1165  데모 공통 준비

; 데모 0: 28층에서 시작
demo_0:
        ld hl,demo_data0                    ; 1167  데모 0 : 난수 씨앗 2바이트 뒤로 한 틱에 한 바이트씩 버튼 자료
        ld (demo_ptr),hl                    ; 116A  데모 입력 기록의 읽는 위치
        ld a,1ch                            ; 116D
        ld (start_floor),a                  ; 116F  시작하거나 되살아날 층
        jr demo_common                      ; 1172  데모 공통 준비

;------------------------------------------------------------------------------
; [안 쓰임] 아무도 부르지 않는 RET 한 바이트
dead_ret:
        db 0c9h                             ; 1174

;------------------------------------------------------------------------------
; 데모 자료의 첫 두 바이트에서 난수 씨앗을 꺼낸다
;   쓰는 곳: demo_common
demo_seed:
        ld a,(demo_mode)                    ; 1175  데모 상태
        dec a                               ; 1178
        jr z,demo_seed_rec                  ; 1179  1 = 녹화 모드
        ld hl,(demo_ptr)                    ; 117B  데모 입력 기록의 읽는 위치
        ld e,(hl)                           ; 117E
        inc hl                              ; 117F
        ld d,(hl)                           ; 1180
        inc hl                              ; 1181
        ld (demo_ptr),hl                    ; 1182
        ld (rng),de                         ; 1185  난수 상태
        ret                                 ; 1189

;------------------------------------------------------------------------------
; [개발용으로 남은 코드] 녹화 모드: 지금 난수 씨앗을 자료에 써 넣는다
;   데모를 만들 때 롬 자리에 램을 꽂고 돌린 흔적이다. 이 롬에는 demo_mode 를 1 로 만드는 코드가 없다.
;   쓰는 곳: demo_seed
demo_seed_rec:
        ld hl,(demo_ptr)                    ; 118A  데모 입력 기록의 읽는 위치
        ld de,(rng)                         ; 118D  난수 상태
        ld (hl),e                           ; 1191
        inc hl                              ; 1192
        ld (hl),d                           ; 1193
        inc hl                              ; 1194
        ld (demo_ptr),hl                    ; 1195
        ret                                 ; 1198

;==============================================================================
; 화면 주사 인터럽트
;==============================================================================

;------------------------------------------------------------------------------
; 화면 주사 인터럽트의 본체
;   주 루프가 한 틱의 계산을 끝내고 tick_wait 를 1 로 만들면, 정해진 횟수의 화면 주사가 지난 뒤
;   여기서 결과를 화면에 옮기고 0 으로 되돌린다. 소리와 보호칩 처리는 매번 한다.
;   쓰는 곳: irq
irq_main:
        di                                  ; 1199
        push af                             ; 119A
        push hl                             ; 119B
        push de                             ; 119C
        push bc                             ; 119D
        ex af,af'                           ; 119E
        exx                                 ; 119F
        push af                             ; 11A0
        push hl                             ; 11A1
        push de                             ; 11A2
        push bc                             ; 11A3
        push ix                             ; 11A4
        push iy                             ; 11A6
        ; 아직 틱이 안 끝났거나 계산이 안 끝났으면 화면은 건드리지 않는다
        ld hl,frame_countdown               ; 11A8  다음 틱까지 남은 화면 주사 횟수
        dec (hl)                            ; 11AB
        jp p,irq_common                     ; 11AC  매번 하는 일: 동전, 틸트, 워치독, 검사합, 소리, 보호칩
        ld a,(tick_wait)                    ; 11AF  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        or a                                ; 11B2
        jp z,irq_common                     ; 11B3
        ; 뒤집기 상태를 두 비트로 늘려 화면 켜기 비트와 합친다
        ld a,(flip)                         ; 11B6  화면 뒤집기 상태
        ld b,a                              ; 11B9
        add a,b                             ; 11BA
        add a,b                             ; 11BB
        or 0f0h                             ; 11BC
        ld (VIDMODE),a                      ; 11BE  화면 켜기와 뒤집기
        ; 화면 상태 번호 x 3 위치의 점프 명령으로 간다
        ld a,(screen_mode)                  ; 11C1  화면 상태 번호
        ld b,a                              ; 11C4
        add a,b                             ; 11C5
        add a,b                             ; 11C6
        ld e,a                              ; 11C7
        ld d,00h                            ; 11C8
        ld hl,irq_jump                      ; 11CA  화면 상태별 점프 표
        add hl,de                           ; 11CD
        jp (hl)                             ; 11CE

;------------------------------------------------------------------------------
; 화면 상태별 점프 표(JP 명령 10개)
irq_jump:
        jp vbl_mode0                        ; 11CF  상태 0: 아무것도 안 함
        jp vbl_mode1                        ; 11D2  상태 1: 제목 화면
        jp vbl_mode2                        ; 11D5  상태 2: 아무것도 안 함
        jp vbl_mode3                        ; 11D8  상태 3: 시작 버튼 안내 화면
        jp vbl_mode4                        ; 11DB  상태 4: 옥상 침투 장면
        jp vbl_mode5                        ; 11DE  상태 5: 게임 중
        jp vbl_mode6                        ; 11E1  상태 6: 스테이지 끝
        jp vbl_mode7                        ; 11E4  상태 7: 스테이지 준비
        jp vbl_mode8                        ; 11E7  상태 8: 안내 글자 화면
        jp vbl_mode9                        ; 11EA  상태 9: 아무것도 안 함

; 상태 0: 아무것도 안 함
vbl_mode0:
        jp irq_tick_done                    ; 11ED  다음 틱을 시작하게 한다

; 상태 1: 제목 화면
vbl_mode1:
        call title_vbl                      ; 11F0  화면 주사 때의 제목 화면
        jp irq_tick_done                    ; 11F3  다음 틱을 시작하게 한다

; 상태 2: 아무것도 안 함
vbl_mode2:
        jp irq_tick_done                    ; 11F6  다음 틱을 시작하게 한다

; 상태 3: 시작 버튼 안내 화면
vbl_mode3:
        call start_text                     ; 11F9  시작 화면의 문구를 찍는다
        call show_credit                    ; 11FC  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        jp irq_tick_done                    ; 11FF  다음 틱을 시작하게 한다

; 상태 4: 옥상 침투 장면
vbl_mode4:
        call intro_vbl                      ; 1202  화면 주사 때 스프라이트와 줄 타일을 찍는다
        call show_credit                    ; 1205  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        call score_line                     ; 1208  점수 줄 26글자를 화면에 옮긴다
        call lives_show                     ; 120B  남은 목숨을 그림으로 찍는다
        jp irq_tick_done                    ; 120E  다음 틱을 시작하게 한다

; 상태 5: 게임 중
vbl_mode5:
        call vbl_mapcopy                    ; 1211  화면 주사 때 스크롤 값을 넣고, 준비된 지도 한 줄을 타일맵으로 옮긴다
        call tilelist_flush                 ; 1214  화면 주사 때 타일 목록을 화면 메모리에 옮긴다
        call elev_vbl                       ; 1217  화면 주사 때 통로 스크롤과 타일을 옮긴다
        call spr_copy                       ; 121A  화면 주사 때 스프라이트 24칸을 하드웨어로 옮긴다
        call score_line                     ; 121D  점수 줄 26글자를 화면에 옮긴다
        call show_credit                    ; 1220  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        call lives_show                     ; 1223  남은 목숨을 그림으로 찍는다
        jp irq_tick_done                    ; 1226  다음 틱을 시작하게 한다

; 상태 6: 스테이지 끝(보너스 글자까지)
vbl_mode6:
        call bonus_vbl                      ; 1229  화면 주사 때 보너스 글자 26칸을 두 줄로 찍는다
        jp vbl_mode5                        ; 122C  상태 5: 게임 중

; 상태 7: 스테이지 준비(팔레트)
vbl_mode7:
        call palette_load                   ; 122F  팔레트를 넣는다
        jp irq_tick_done                    ; 1232  다음 틱을 시작하게 한다

; 상태 8: 안내 글자 화면
vbl_mode8:
        call show_credit                    ; 1235  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        jp irq_tick_done                    ; 1238  다음 틱을 시작하게 한다

; 상태 9: 아무것도 안 함
vbl_mode9:
        jp irq_tick_done                    ; 123B  다음 틱을 시작하게 한다

; 다음 틱을 시작하게 한다
irq_tick_done:
        ld a,(frames_per_tick)              ; 123E  게임 한 틱에 쓰는 화면 주사 횟수
        dec a                               ; 1241
        ld (frame_countdown),a              ; 1242  다음 틱까지 남은 화면 주사 횟수
        xor a                               ; 1245
        ld (tick_wait),a                    ; 1246  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다

; 매번 하는 일: 동전, 틸트, 워치독, 검사합, 소리, 보호칩
irq_common:
        ld a,(tilt_flag)                    ; 1249  틸트 처리 중
        or a                                ; 124C
        jr nz,L_125A                        ; 124D
        call coin_poll                      ; 124F  동전 스위치를 읽어 센다
        ld a,(IN_MISC)                      ; 1252  서비스 동전, 틸트
        bit 5,a                             ; 1255  틸트 스위치(0 이면 기울임)
        jp z,tilt                           ; 1257  틸트 스위치가 눌렸다: TILT 를 띄우고 기계를 다시 시작한다
L_125A:
        ld (WATCHDOG),a                     ; 125A  워치독 초기화
        call snd_output                     ; 125D  롬 검사합 한 바이트와 소리 칩 출력
        call snd_dequeue                    ; 1260  대기열에서 곡 하나를 꺼낸다
        call snd_channels                   ; 1263  채널을 진행시킨다
        ; 심장박동: 정해진 규칙으로 바뀌는 값을 매번 보호칩에 보낸다
        ld hl,mcu_beat                      ; 1266  보호칩에 보내는 심장박동 값
        ld a,(hl)                           ; 1269
        inc a                               ; 126A
        inc a                               ; 126B
        set 3,a                             ; 126C
        ; 비트7 과 비트0 이 1 인 값이 심장박동 명령이다. 끊기면 보호칩이 이상을 알아챈다
        jp m,L_1273                         ; 126E
        xor 9ah                             ; 1271
L_1273:
        ld (hl),a                           ; 1273
        call mcu_send                       ; 1274  A 를 열쇠만큼 빼서 보호칩에 보낸다
        pop iy                              ; 1277
        pop ix                              ; 1279
        pop bc                              ; 127B
        pop de                              ; 127C
        pop hl                              ; 127D
        pop af                              ; 127E
        exx                                 ; 127F
        ex af,af'                           ; 1280
        pop bc                              ; 1281
        pop de                              ; 1282
        pop hl                              ; 1283
        pop af                              ; 1284
        ei                                  ; 1285
        ret                                 ; 1286

;------------------------------------------------------------------------------
; 열린 문 두 개와 그 스프라이트를 비운다
;   쓰는 곳: intro_enter, stage_vars_reset
doors_init:
        ld a,0ffh                           ; 1287
        ld (opendoor1_timer),a              ; 1289  열려 있는 문 1 의 시간
        ld (opendoor2_timer),a              ; 128C  열려 있는 문 2 의 시간
        ld (opendoor1_floor),a              ; 128F  열려 있는 문 1 의 층
        ld (opendoor2_floor),a              ; 1292  열려 있는 문 2 의 층
        ld (spr_door),a                     ; 1295  열린 문 1 의 스프라이트 두 칸
        ld (spr_door1b),a                   ; 1298  열린 문 1 의 아래 칸
        ld (spr_door2),a                    ; 129B  열린 문 2 의 스프라이트 두 칸
        ld (spr_door2b),a                   ; 129E  열린 문 2 의 아래 칸
        ret                                 ; 12A1

;==============================================================================
; 문
;==============================================================================

;------------------------------------------------------------------------------
; 열린 문 두 개를 진행시키고, 고칠 타일 목록을 만든다
;   쓰는 곳: stage_escape_loop, return_loop, return_shoot, ride_basement_tick, intro_tick, stage_tick
doors_update:
        ld hl,tilelist                      ; 12A2  다음 화면 주사 때 고칠 타일 목록
        ld (tilelist_ptr),hl                ; 12A5  타일 목록의 쓰기 위치
        ld ix,opendoor1                     ; 12A8  열려 있는 문 1 의 상태
        ld hl,spr_door                      ; 12AC  열린 문 1 의 스프라이트 두 칸
        ld (door_spr_ptr),hl                ; 12AF  지금 그리는 문 스프라이트 두 칸의 주소
        call door_step                      ; 12B2  열린 문 하나의 한 틱
        ld ix,opendoor2                     ; 12B5  열려 있는 문 2 의 상태
        ld hl,spr_door2                     ; 12B9  열린 문 2 의 스프라이트 두 칸
        ld (door_spr_ptr),hl                ; 12BC
        call door_step                      ; 12BF
        ld hl,(tilelist_ptr)                ; 12C2
        ld (hl),00h                         ; 12C5  목록의 끝 표시
        ret                                 ; 12C7

;------------------------------------------------------------------------------
; 열린 문 하나의 한 틱
;   시간표: 0 문을 연다, 1~12 열렸다 닫히는 그림, 13 닫힌 문으로 되돌린다,
;   14~47 문서를 꺼낸 문이면 "500" 점수를 깜빡인다.
;   쓰는 곳: doors_update
door_step:
        ld a,(ix+DOR_HOLD)                  ; 12C8  0 이 아니면 문이 열린 뒤 8틱 멈춰 있는다
        or a                                ; 12CB
        jr nz,door_step_hold                ; 12CC  천천히 닫히는 문: 처음 8틱 동안 멈춰 있는다
        ld a,(ix+DOR_TIMER)                 ; 12CE  진행 시간
        or a                                ; 12D1
        ret m                               ; 12D2  비어 있음(FF)
        inc (ix+DOR_TIMER)                  ; 12D3
        or a                                ; 12D6
        jp z,door_open                      ; 12D7  문을 연다: 문짝 타일을 빈 문틀로 바꾸고 스프라이트 문짝을 놓는다
        cp 0dh                              ; 12DA
        jp c,door_anim                      ; 12DC  문짝이 열렸다 닫히는 그림을 고른다
        jp z,door_close                     ; 12DF  닫힌 문의 타일을 되돌린다
        cp 30h                              ; 12E2
        jp c,door_500                       ; 12E4  문 위에 "500" 을 깜빡인다
        call door_free                      ; 12E7  문 칸을 비운다
        ret                                 ; 12EA

; 천천히 닫히는 문: 처음 8틱 동안 멈춰 있는다
door_step_hold:
        ld a,(ix+DOR_TIMER)                 ; 12EB  진행 시간
        or a                                ; 12EE
        ret m                               ; 12EF
        inc (ix+DOR_TIMER)                  ; 12F0
        or a                                ; 12F3
        jp z,door_open                      ; 12F4  문을 연다: 문짝 타일을 빈 문틀로 바꾸고 스프라이트 문짝을 놓는다
        sub 08h                             ; 12F7
        jr c,L_1304                         ; 12F9
        inc a                               ; 12FB
        cp 0dh                              ; 12FC
        jp c,door_anim                      ; 12FE  문짝이 열렸다 닫히는 그림을 고른다
        jp door_close                       ; 1301  닫힌 문의 타일을 되돌린다
L_1304:
        ld a,01h                            ; 1304
        jp door_anim                        ; 1306

; 문을 연다: 문짝 타일을 빈 문틀로 바꾸고 스프라이트 문짝을 놓는다
door_open:
        call door_is_red                    ; 1309  이 문이 그 층의 빨간 문인지 표시한다
        ld a,(ix+DOR_FLOOR)                 ; 130C  층
        cp 07h                              ; 130F  7층 아래는 문이 양쪽 끝에 하나씩뿐
        jr c,door_low_floor                 ; 1311  아래층의 문 위치
        ; 문 왼쪽 x = 문 번호 x 24 + 32
        ld a,(ix+DOR_NO)                    ; 1313  문 번호
        add a,a                             ; 1316
        add a,a                             ; 1317
        add a,a                             ; 1318
        ld b,a                              ; 1319
        add a,b                             ; 131A
        add a,b                             ; 131B
        add a,20h                           ; 131C
        ld (ix+DOR_X0),a                    ; 131E  문 왼쪽 x
        add a,0fh                           ; 1321
        ld (ix+DOR_X1),a                    ; 1323  문 오른쪽 x
L_1326:
        call door_sprites                   ; 1326  문짝 스프라이트 두 칸을 놓는다
        ld a,(ix+DOR_FLOOR)                 ; 1329  층
        ld hl,tbl_door_open                 ; 132C  밝은 층의 빈 문틀 타일
        cp 10h                              ; 132F
        jp nc,L_133C                        ; 1331
        cp 0bh                              ; 1334
        jp c,L_133C                         ; 1336
        ld hl,tbl_door_open+8               ; 1339  11~15층은 어두운 층의 타일
L_133C:
        call door_tiles                     ; 133C  문 한 짝의 타일을 목록에 넣는다
        ret                                 ; 133F

;------------------------------------------------------------------------------
; 열린 문틀의 타일(밝은 층 8개, 어두운 층 8개)
tbl_door_open:
        db 9dh,9dh,00h,00h,00h,00h,00h,00h  ; 1340
        db 9fh,9fh,00h,00h,00h,00h,00h,00h  ; 1348

; 아래층의 문 위치(왼쪽 18h, 오른쪽 D0h)
door_low_floor:
        ld a,(ix+DOR_NO)                    ; 1350  문 번호
        or a                                ; 1353
        jr nz,L_1360                        ; 1354
        ld (ix+DOR_X0),18h                  ; 1356  문 왼쪽 x
        ld (ix+DOR_X1),27h                  ; 135A  문 오른쪽 x
        jr L_1326                           ; 135E
L_1360:
        ld (ix+DOR_X0),0d0h                 ; 1360
        ld (ix+DOR_X1),0dfh                 ; 1364
        jr L_1326                           ; 1368

; 문짝이 열렸다 닫히는 그림을 고른다(0,1,2,3,3,..,2,1,0)
door_anim:
        dec a                               ; 136A
        ld b,a                              ; 136B
        cp 04h                              ; 136C
        jp c,L_137B                         ; 136E
        ld a,0bh                            ; 1371
        sub b                               ; 1373
        cp 04h                              ; 1374
        jp c,L_137B                         ; 1376
        ld a,03h                            ; 1379
L_137B:
        ld b,a                              ; 137B
        call door_edge                      ; 137C  그림에 맞춰 문짝이 가리는 범위를 고친다
        ld a,b                              ; 137F
        add a,a                             ; 1380
        add a,60h                           ; 1381  문짝 그림은 60h 부터 두 개씩
        ld b,a                              ; 1383
        ld a,(scroll_delta)                 ; 1384  이번 틱에 화면이 움직인 양
        neg                                 ; 1387
        ld c,a                              ; 1389
        ld hl,(door_spr_ptr)                ; 138A  지금 그리는 문 스프라이트 두 칸의 주소
        inc hl                              ; 138D
        inc hl                              ; 138E
        ld a,(hl)                           ; 138F
        add a,c                             ; 1390
        ld (hl),a                           ; 1391
        cp 18h                              ; 1392  화면 위아래로 벗어났나
        jr c,L_139A                         ; 1394
        cp 0d8h                             ; 1396
        jr c,L_13A8                         ; 1398
L_139A:
        ld (ix+DOR_TIMER),0dh               ; 139A  벗어났으면 바로 닫힌 것으로
        ld a,(ix+DOR_HOLD)                  ; 139E  0 이 아니면 문이 열린 뒤 8틱 멈춰 있는다
        or a                                ; 13A1
        jr z,L_13A8                         ; 13A2
        ld (ix+DOR_TIMER),15h               ; 13A4  멈추는 문은 8틱이 더 있으므로 21
L_13A8:
        inc hl                              ; 13A8
        inc hl                              ; 13A9
        ld (hl),b                           ; 13AA
        inc b                               ; 13AB
        inc hl                              ; 13AC
        inc hl                              ; 13AD
        inc hl                              ; 13AE
        ld a,(hl)                           ; 13AF
        add a,c                             ; 13B0
        ld (hl),a                           ; 13B1
        inc hl                              ; 13B2
        inc hl                              ; 13B3
        ld (hl),b                           ; 13B4
        ret                                 ; 13B5

; 닫힌 문의 타일을 되돌린다
door_close:
        call door_is_red                    ; 13B6  이 문이 그 층의 빨간 문인지 표시한다
        ; 빨간 문인지, 열리는 쪽, 어두운 층인지로 타일 묶음을 고른다
        ld a,(ix+DOR_FLAGS)                 ; 13B9  비트0 빨간 문, 비트1 문서를 꺼냈음
        and 01h                             ; 13BC
        ld b,(ix+DOR_SIDE)                  ; 13BE  열리는 쪽
        add a,b                             ; 13C1
        add a,b                             ; 13C2
        add a,a                             ; 13C3
        ld b,a                              ; 13C4
        ld c,00h                            ; 13C5
        ld a,(ix+DOR_FLOOR)                 ; 13C7  층
        cp 10h                              ; 13CA
        jp nc,L_13D6                        ; 13CC
        cp 0bh                              ; 13CF
        jp c,L_13D6                         ; 13D1
        ld c,01h                            ; 13D4
L_13D6:
        ld a,b                              ; 13D6
        add a,c                             ; 13D7
        add a,a                             ; 13D8
        add a,a                             ; 13D9
        add a,a                             ; 13DA
        ld c,a                              ; 13DB
        ld b,00h                            ; 13DC
        ld hl,tbl_door_closed               ; 13DE  닫힌 문의 타일
        add hl,bc                           ; 13E1
        call door_tiles                     ; 13E2  문 한 짝의 타일을 목록에 넣는다
        ld a,(ix+DOR_FLAGS)                 ; 13E5  비트0 빨간 문, 비트1 문서를 꺼냈음
        cp 02h                              ; 13E8  문서를 꺼낸 문인가
        jr nc,door_doc_taken                ; 13EA  문서를 꺼낸 문: 바닥의 붉은 빛을 지우고 "500" 을 띄울 준비를 한다

;------------------------------------------------------------------------------
; 문 칸을 비운다
;   쓰는 곳: door_step
door_free:
        ld a,0ffh                           ; 13EC
        ld (ix+DOR_TIMER),a                 ; 13EE  진행 시간
        ld (ix+DOR_FLOOR),a                 ; 13F1  층
        ld hl,(door_spr_ptr)                ; 13F4  지금 그리는 문 스프라이트 두 칸의 주소
        ld (hl),a                           ; 13F7
        ld de,0005h                         ; 13F8
        add hl,de                           ; 13FB
        ld (hl),a                           ; 13FC
        ret                                 ; 13FD

; 문서를 꺼낸 문: 바닥의 붉은 빛을 지우고 "500" 을 띄울 준비를 한다
door_doc_taken:
        call door_unglow                    ; 13FE  문 앞 바닥의 붉은 빛 타일을 보통 바닥으로 되돌린다
        ld a,0ffh                           ; 1401
        ld hl,(door_spr_ptr)                ; 1403  지금 그리는 문 스프라이트 두 칸의 주소
        ld (hl),a                           ; 1406
        ld de,0005h                         ; 1407
        add hl,de                           ; 140A
        ld (hl),a                           ; 140B
        inc hl                              ; 140C
        inc hl                              ; 140D
        ld a,(scroll_delta)                 ; 140E  이번 틱에 화면이 움직인 양
        neg                                 ; 1411
        add a,(hl)                          ; 1413
        ld (hl),a                           ; 1414
        ret                                 ; 1415

;------------------------------------------------------------------------------
; 닫힌 문의 타일(묶음 하나에 8개)
tbl_door_closed:
        db 57h,57h,58h,58h,59h,58h,58h,58h  ; 1416  파란 문, 손잡이 왼쪽, 밝은 층
        db 40h,40h,40h,40h,40h,40h,40h,40h  ; 141E  파란 문, 어두운 층(문이 안 보인다)
        db 9eh,9eh,82h,82h,83h,82h,82h,82h  ; 1426  빨간 문, 손잡이 왼쪽, 밝은 층
        db 80h,80h,82h,82h,83h,82h,82h,82h  ; 142E  빨간 문, 손잡이 왼쪽, 어두운 층
        db 57h,57h,58h,58h,58h,5ah,58h,58h  ; 1436  파란 문, 손잡이 오른쪽, 밝은 층
        db 40h,40h,40h,40h,40h,40h,40h,40h  ; 143E  파란 문, 어두운 층
        db 9eh,9eh,82h,82h,82h,84h,82h,82h  ; 1446  빨간 문, 손잡이 오른쪽, 밝은 층
        db 80h,80h,82h,82h,82h,84h,82h,82h  ; 144E  빨간 문, 손잡이 오른쪽, 어두운 층

; 문 위에 "500" 을 깜빡인다
door_500:
        ld a,(ix+DOR_TIMER)                 ; 1456  진행 시간
        bit 2,a                             ; 1459  4틱마다 켜졌다 꺼짐
        ld b,2fh                            ; 145B  "500" 그림
        jr nz,L_1461                        ; 145D
        ld b,01h                            ; 145F  빈 그림
L_1461:
        ld hl,(door_spr_ptr)                ; 1461  지금 그리는 문 스프라이트 두 칸의 주소
        ld (hl),0ffh                        ; 1464
        ld de,0005h                         ; 1466
        add hl,de                           ; 1469
        ld (hl),00h                         ; 146A
        inc hl                              ; 146C
        inc hl                              ; 146D
        ld a,(scroll_delta)                 ; 146E  이번 틱에 화면이 움직인 양
        neg                                 ; 1471
        add a,(hl)                          ; 1473
        ld (hl),a                           ; 1474
        inc hl                              ; 1475
        ld (hl),00h                         ; 1476
        inc hl                              ; 1478
        ld (hl),b                           ; 1479
        ld a,(ix+DOR_TIMER)                 ; 147A  진행 시간
        cp 0fh                              ; 147D
        ret nz                              ; 147F
        ld a,36h                            ; 1480  문서를 꺼낸 소리
        call play_sound                     ; 1482  효과음 명령을 보낸다
        ret                                 ; 1485

;------------------------------------------------------------------------------
; 문짝 스프라이트 두 칸(위, 아래)을 놓는다
;   쓰는 곳: door_open
door_sprites:
        ld hl,(door_spr_ptr)                ; 1486  지금 그리는 문 스프라이트 두 칸의 주소
        ld (hl),01h                         ; 1489
        inc hl                              ; 148B
        ld a,(ix+DOR_X0)                    ; 148C  문 왼쪽 x
        ld (hl),a                           ; 148F
        inc hl                              ; 1490
        ld b,(ix+DOR_FLOOR)                 ; 1491  층
        ld c,00h                            ; 1494
        ld d,04h                            ; 1496
        push hl                             ; 1498
        call screen_y                       ; 1499  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld c,l                              ; 149C
        pop hl                              ; 149D
        ld (hl),c                           ; 149E
        inc hl                              ; 149F
        ; 속성 = 색(파란 문이면 4) + 열리는 쪽
        ld a,(ix+DOR_FLAGS)                 ; 14A0  비트0 빨간 문, 비트1 문서를 꺼냈음
        cpl                                 ; 14A3
        and 01h                             ; 14A4
        add a,a                             ; 14A6
        add a,a                             ; 14A7
        add a,(ix+DOR_SIDE)                 ; 14A8  열리는 쪽
        ld d,a                              ; 14AB
        ld (hl),d                           ; 14AC
        inc hl                              ; 14AD
        ld (hl),60h                         ; 14AE  문짝 위쪽 그림
        inc hl                              ; 14B0
        ld (hl),01h                         ; 14B1
        inc hl                              ; 14B3
        ld a,(ix+DOR_X0)                    ; 14B4  문 왼쪽 x
        ld (hl),a                           ; 14B7
        inc hl                              ; 14B8
        ld a,c                              ; 14B9
        add a,10h                           ; 14BA
        ld (hl),a                           ; 14BC
        inc hl                              ; 14BD
        ld (hl),d                           ; 14BE
        inc hl                              ; 14BF
        ld (hl),61h                         ; 14C0  문짝 아래쪽 그림
        ret                                 ; 14C2

;------------------------------------------------------------------------------
; 문 한 짝(2칸 x 4줄)의 타일을 목록에 넣는다
;   쓰는 곳: door_open, door_close
door_tiles:
        push hl                             ; 14C3
        ld b,(ix+DOR_FLOOR)                 ; 14C4  층
        ld c,(ix+DOR_NO)                    ; 14C7  문 번호
        call door_vram                      ; 14CA  B층 C번 문의 왼쪽 위 타일이 타일맵 2 의 어디인지 구한다
        ld b,h                              ; 14CD
        ld c,l                              ; 14CE
        pop hl                              ; 14CF
        ld de,(tilelist_ptr)                ; 14D0  타일 목록의 쓰기 위치
        call door_tile_row                  ; 14D4  타일 두 개를 목록에 넣고 다음 줄로
        call door_tile_row                  ; 14D7
        call door_tile_row                  ; 14DA
        call door_tile_row                  ; 14DD
        ld (tilelist_ptr),de                ; 14E0
        ret                                 ; 14E4

;------------------------------------------------------------------------------
; 타일 두 개를 목록에 넣고 다음 줄로
;   쓰는 곳: door_tiles
door_tile_row:
        ld a,0c8h                           ; 14E5  타일맵 2 의 주소(C800h)
        add a,b                             ; 14E7
        ld (de),a                           ; 14E8
        inc de                              ; 14E9
        ld a,c                              ; 14EA
        ld (de),a                           ; 14EB
        inc de                              ; 14EC
        ld a,(hl)                           ; 14ED
        ld (de),a                           ; 14EE
        inc hl                              ; 14EF
        inc de                              ; 14F0
        ld a,(hl)                           ; 14F1
        ld (de),a                           ; 14F2
        inc hl                              ; 14F3
        inc de                              ; 14F4
        ld a,c                              ; 14F5
        add a,20h                           ; 14F6
        ld c,a                              ; 14F8
        ld a,b                              ; 14F9
        adc a,00h                           ; 14FA
        and 03h                             ; 14FC  타일맵 끝을 넘으면 처음으로 돌아간다
        ld b,a                              ; 14FE
        ret                                 ; 14FF

;------------------------------------------------------------------------------
; 문 앞 바닥의 붉은 빛 타일을 보통 바닥으로 되돌린다
;   쓰는 곳: door_doc_taken
door_unglow:
        ld b,(ix+DOR_FLOOR)                 ; 1500  층
        ld c,(ix+DOR_NO)                    ; 1503  문 번호
        call door_vram                      ; 1506  B층 C번 문의 왼쪽 위 타일이 타일맵 2 의 어디인지 구한다
        ld de,VRAM_MAP+07fh                 ; 1509  타일맵2(건물) 3행 31열
        add hl,de                           ; 150C
        ld a,h                              ; 150D
        and 0cbh                            ; 150E
        ld h,a                              ; 1510  타일맵 2 안으로 접는다
        ex de,hl                            ; 1511
        ld b,5ch                            ; 1512  밝은 층 바닥
        ld a,(ix+DOR_NO)                    ; 1514
        cp 04h                              ; 1517
        jr c,L_151D                         ; 1519
        inc de                              ; 151B
        inc de                              ; 151C
L_151D:
        ld a,(ix+DOR_FLOOR)                 ; 151D  층
        cp 0bh                              ; 1520
        jr c,L_152A                         ; 1522
        cp 10h                              ; 1524
        jr nc,L_152A                        ; 1526
        ld b,85h                            ; 1528  어두운 층 바닥
L_152A:
        ld hl,(tilelist_ptr)                ; 152A  타일 목록의 쓰기 위치
        ld (hl),d                           ; 152D
        inc hl                              ; 152E
        ld (hl),e                           ; 152F
        inc hl                              ; 1530
        ld (hl),b                           ; 1531
        inc hl                              ; 1532
        ld (hl),b                           ; 1533
        inc hl                              ; 1534
        ld (tilelist_ptr),hl                ; 1535
        ret                                 ; 1538

;------------------------------------------------------------------------------
; 그림에 맞춰 문짝이 가리는 범위를 고친다(총알과의 충돌에 쓴다)
;   문이 열리는 단계마다 0, 2, 5, 8 화소만큼 좁아진다.
;   쓰는 곳: door_anim
door_edge:
        ld a,(ix+DOR_NO)                    ; 1539  문 번호
        add a,a                             ; 153C
        add a,a                             ; 153D
        add a,a                             ; 153E
        ld d,a                              ; 153F
        add a,d                             ; 1540
        add a,d                             ; 1541
        add a,20h                           ; 1542
        ld d,a                              ; 1544
        ld a,b                              ; 1545
        ld c,00h                            ; 1546
        cp 01h                              ; 1548
        jp m,L_155B                         ; 154A
        ld c,02h                            ; 154D
        jp z,L_155B                         ; 154F
        ld c,05h                            ; 1552
        cp 02h                              ; 1554
        jp z,L_155B                         ; 1556
        ld c,08h                            ; 1559
L_155B:
        ld a,(ix+DOR_SIDE)                  ; 155B  열리는 쪽
        or a                                ; 155E
        jp nz,L_1568                        ; 155F
        ld a,d                              ; 1562
        add a,c                             ; 1563
        ld (ix+DOR_X0),a                    ; 1564  문 왼쪽 x
        ret                                 ; 1567
L_1568:
        ld a,d                              ; 1568
        add a,10h                           ; 1569
        sub c                               ; 156B
        ld (ix+DOR_X1),a                    ; 156C  문 오른쪽 x
        ret                                 ; 156F

;------------------------------------------------------------------------------
; 화면 주사 때 타일 목록을 화면 메모리에 옮긴다
;   목록 한 칸 = 주소 위, 주소 아래, 타일 2개. 0 이면 끝.
;   쓰는 곳: vbl_mode5
tilelist_flush:
        ld hl,tilelist                      ; 1570  다음 화면 주사 때 고칠 타일 목록
L_1573:
        ld a,(hl)                           ; 1573
        or a                                ; 1574
        ret z                               ; 1575
        ld d,a                              ; 1576
        inc hl                              ; 1577
        ld e,(hl)                           ; 1578
        inc hl                              ; 1579
        ldi                                 ; 157A
        ldi                                 ; 157C
        jp L_1573                           ; 157E

;------------------------------------------------------------------------------
; 이 문이 그 층의 빨간 문인지 표시한다
;   쓰는 곳: door_open, door_close
door_is_red:
        ld hl,red_door                      ; 1581  층별 빨간 문의 번호
        ld a,(ix+DOR_FLAGS)                 ; 1584  비트0 빨간 문, 비트1 문서를 꺼냈음
        and 0feh                            ; 1587
        ld (ix+DOR_FLAGS),a                 ; 1589
        ld c,(ix+DOR_FLOOR)                 ; 158C  층
        ld b,00h                            ; 158F
        add hl,bc                           ; 1591
        ld a,(hl)                           ; 1592
        cp (ix+DOR_NO)                      ; 1593  문 번호
        ret nz                              ; 1596
        ld a,01h                            ; 1597
        or (ix+DOR_FLAGS)                   ; 1599
        ld (ix+DOR_FLAGS),a                 ; 159C
        ret                                 ; 159F

;==============================================================================
; 스프라이트
;==============================================================================

;------------------------------------------------------------------------------
; 스프라이트 24칸을 우선순위(4~0) 순서로 늘어놓는다
;   칸 하나 = 우선순위(FF 감춤), x, y, 속성, 그림. 앞 칸일수록 앞에 그려진다.
;   쓰는 곳: stage_escape_loop, return_loop, return_shoot, ride_basement_tick, intro_tick, stage_tick
spr_sort:
        ld de,spr_sorted                    ; 15A0  우선순위로 줄 세운 하드웨어 스프라이트 목록
        ld a,(flip)                         ; 15A3  화면 뒤집기 상태
        ld b,02h                            ; 15A6  보통 화면의 x 보정
        ld c,00h                            ; 15A8
        or a                                ; 15AA
        jr z,L_15B1                         ; 15AB
        ; 뒤집은 화면의 좌표 보정
        ld b,0ffh                           ; 15AD
        ld c,0feh                           ; 15AF
L_15B1:
        exx                                 ; 15B1
        ld a,04h                            ; 15B2
        ld de,0005h                         ; 15B4
L_15B7:
        ld b,18h                            ; 15B7
        ld hl,spr_player                    ; 15B9  주인공 스프라이트 두 칸
L_15BC:
        cp (hl)                             ; 15BC
        jr z,spr_sort_put                   ; 15BD  스프라이트 하나를 목록에 옮긴다
L_15BF:
        add hl,de                           ; 15BF
        djnz L_15BC                         ; 15C0
        dec a                               ; 15C2
        jp p,L_15B7                         ; 15C3
        exx                                 ; 15C6

;------------------------------------------------------------------------------
; 남은 칸을 0 으로 지운다(목록의 끝은 81C9)
spr_sort_clear:
        ld hl,copyright_chars               ; 15C7  제목 화면에서 베껴 둔 T A I T O 다섯 글자
        xor a                               ; 15CA
        sbc hl,de                           ; 15CB
        ret z                               ; 15CD
        ld b,l                              ; 15CE
L_15CF:
        ld (de),a                           ; 15CF
        inc de                              ; 15D0
        djnz L_15CF                         ; 15D1
        ret                                 ; 15D3

; 스프라이트 하나를 목록에 옮긴다
spr_sort_put:
        ex af,af'                           ; 15D4
        push hl                             ; 15D5
        exx                                 ; 15D6
        pop hl                              ; 15D7
        inc hl                              ; 15D8
        ld a,(hl)                           ; 15D9
        add a,b                             ; 15DA
        ld (de),a                           ; 15DB
        inc hl                              ; 15DC
        inc de                              ; 15DD
        ld a,(hl)                           ; 15DE
        add a,c                             ; 15DF
        ld (de),a                           ; 15E0
        inc hl                              ; 15E1
        inc de                              ; 15E2
        ld a,(hl)                           ; 15E3
        ld (de),a                           ; 15E4
        inc hl                              ; 15E5
        inc de                              ; 15E6
        ld a,(hl)                           ; 15E7
        ld (de),a                           ; 15E8
        inc hl                              ; 15E9
        inc de                              ; 15EA
        exx                                 ; 15EB
        ex af,af'                           ; 15EC
        jp L_15BF                           ; 15ED

;------------------------------------------------------------------------------
; 화면 주사 때 스프라이트 24칸을 하드웨어로 옮긴다
;   첫 칸은 맨 끝 자리(D17C)로 간다. 하드웨어가 한 칸씩 밀어 그리기 때문이다.
;   쓰는 곳: vbl_mode5
spr_copy:
        ld hl,spr_sorted                    ; 15F0  우선순위로 줄 세운 하드웨어 스프라이트 목록
        ld de,SPRRAM+07ch                   ; 15F3  스프라이트 램 +7C
        ldi                                 ; 15F6
        ldi                                 ; 15F8
        ldi                                 ; 15FA
        ldi                                 ; 15FC
        ld de,SPRRAM                        ; 15FE  스프라이트 램
        ldi                                 ; 1601
        ldi                                 ; 1603
        ldi                                 ; 1605
        ldi                                 ; 1607
        ldi                                 ; 1609
        ldi                                 ; 160B
        ldi                                 ; 160D
        ldi                                 ; 160F
        ldi                                 ; 1611
        ldi                                 ; 1613
        ldi                                 ; 1615
        ldi                                 ; 1617
        ldi                                 ; 1619
        ldi                                 ; 161B
        ldi                                 ; 161D
        ldi                                 ; 161F
        ldi                                 ; 1621
        ldi                                 ; 1623
        ldi                                 ; 1625
        ldi                                 ; 1627
        ldi                                 ; 1629
        ldi                                 ; 162B
        ldi                                 ; 162D
        ldi                                 ; 162F
        ldi                                 ; 1631
        ldi                                 ; 1633
        ldi                                 ; 1635
        ldi                                 ; 1637
        ldi                                 ; 1639
        ldi                                 ; 163B
        ldi                                 ; 163D
        ldi                                 ; 163F
        ldi                                 ; 1641
        ldi                                 ; 1643
        ldi                                 ; 1645
        ldi                                 ; 1647
        ldi                                 ; 1649
        ldi                                 ; 164B
        ldi                                 ; 164D
        ldi                                 ; 164F
        ldi                                 ; 1651
        ldi                                 ; 1653
        ldi                                 ; 1655
        ldi                                 ; 1657
        ldi                                 ; 1659
        ldi                                 ; 165B
        ldi                                 ; 165D
        ldi                                 ; 165F
        ldi                                 ; 1661
        ldi                                 ; 1663
        ldi                                 ; 1665
        ldi                                 ; 1667
        ldi                                 ; 1669
        ldi                                 ; 166B
        ldi                                 ; 166D
        ldi                                 ; 166F
        ldi                                 ; 1671
        ldi                                 ; 1673
        ldi                                 ; 1675
        ldi                                 ; 1677
        ldi                                 ; 1679
        ldi                                 ; 167B
        ldi                                 ; 167D
        ldi                                 ; 167F
        ld de,SPRRAM+060h                   ; 1681  스프라이트 램 +60
        ldi                                 ; 1684
        ldi                                 ; 1686
        ldi                                 ; 1688
        ldi                                 ; 168A
        ldi                                 ; 168C
        ldi                                 ; 168E
        ldi                                 ; 1690
        ldi                                 ; 1692
        ldi                                 ; 1694
        ldi                                 ; 1696
        ldi                                 ; 1698
        ldi                                 ; 169A
        ldi                                 ; 169C
        ldi                                 ; 169E
        ldi                                 ; 16A0
        ldi                                 ; 16A2
        ldi                                 ; 16A4
        ldi                                 ; 16A6
        ldi                                 ; 16A8
        ldi                                 ; 16AA
        ldi                                 ; 16AC
        ldi                                 ; 16AE
        ldi                                 ; 16B0
        ldi                                 ; 16B2
        ldi                                 ; 16B4
        ldi                                 ; 16B6
        ldi                                 ; 16B8
        ldi                                 ; 16BA
        ret                                 ; 16BC

;==============================================================================
; 벽 표
;==============================================================================

;------------------------------------------------------------------------------
; 지하층의 벽 표를 램에 만든다(지하 통로의 자리가 판마다 다르기 때문)
;   쓰는 곳: stage_scroll_init
walls_make_f0:
        ld hl,wall_table0                   ; 16BD  지하층의 벽 표
        ld (hl),06h                         ; 16C0  왼쪽 벽의 x
        inc hl                              ; 16C2
        ld (hl),0ch                         ; 16C3  첫 구역은 복도
        inc hl                              ; 16C5
        ; 통로 왼쪽 x = 통로 번호 x 32 + 31h
        ld a,(basement_shaft)               ; 16C6  지하로 내려가는 엘리베이터가 있는 통로 번호
        ld c,a                              ; 16C9
        inc c                               ; 16CA
        add a,a                             ; 16CB
        add a,a                             ; 16CC
        add a,a                             ; 16CD
        add a,a                             ; 16CE
        add a,a                             ; 16CF
        add a,31h                           ; 16D0
        ld (hl),a                           ; 16D2
        inc hl                              ; 16D3
        ld (hl),c                           ; 16D4  통로 번호 + 1 이 그 자리의 엘리베이터 번호
        inc hl                              ; 16D5
        add a,16h                           ; 16D6  통로 너비 22화소
        ld (hl),a                           ; 16D8
        inc hl                              ; 16D9
        ld (hl),0ch                         ; 16DA
        inc hl                              ; 16DC
        ld (hl),0fah                        ; 16DD  오른쪽 벽의 x
        inc hl                              ; 16DF
        ld (hl),0bh                         ; 16E0  벽으로 끝난다
        ret                                 ; 16E2

;------------------------------------------------------------------------------
; 층마다의 구역 표(한 층에 32바이트, 0층~31층)
;   첫 바이트가 왼쪽 벽의 x, 그 뒤는 (구역 종류, 오른쪽 경계 x) 쌍이고 종류 0Bh(벽)에서 끝난다.
;   종류 0~0Ah 는 엘리베이터 번호, 0Ch 는 복도다.
;   각 줄의 0Bh 뒤에 남은 바이트는 읽히지 않는다. 개발 때의 작업 메모리 찌꺼기로 보인다(추측).
;   예외가 하나 있다. 0층 줄의 끝 다섯 바이트(171E~1722)는 저작권 글자 TAITO 의 정답이다.
tbl_walls:
        db 06h,0ch,31h,01h,47h,0ch,51h,02h,67h,0ch,71h,03h,87h,0ch,91h,04h ; 16E3  0층(실제로는 램의 표를 쓴다)
        db 0a7h,0ch,0b1h,05h,0c7h,0ch,0fah,0bh,5bh,20h,2bh,36h,4bh,24h,2fh,1ch ; 16F3
        db 06h,0ch,31h,01h,47h,0ch,51h,02h,67h,0ch,71h,03h,87h,0ch,91h,04h ; 1703
        db 0a7h,0ch,0b1h,05h,0c7h,0ch,0fah,0bh,5bh,20h,2bh ; 1713

;------------------------------------------------------------------------------
; 저작권 글자의 정답(T A I T O 의 타일 번호 + 53h)을 벽 표의 빈자리에 숨겨 두었다
tbl_taito_answer:
        db 84h,6fh,7fh,84h,82h              ; 171E  31h+53h, 1Ch+53h, 2Ch+53h, 31h+53h, 2Fh+53h
        db 06h,0ch,31h,01h,47h,0ch,51h,02h,67h,0ch,71h,03h,87h,0ch,91h,04h ; 1723  1층
        db 0a7h,0ch,0b1h,05h,0c7h,0ch,0fah,0bh,5bh,20h,2bh,36h,4bh,24h,2fh,1ch ; 1733
        db 06h,0ch,31h,01h,47h,0ch,51h,02h,67h,0ch,71h,03h,87h,0ch,91h,04h ; 1743
        db 0a7h,0ch,0b1h,05h,0c7h,0ch,0fah,0bh,5bh,20h,2bh,36h,4bh,24h,2fh,1ch ; 1753
        db 06h,0ch,31h,01h,47h,0ch,51h,02h,67h,0ch,71h,03h,87h,0ch,91h,04h ; 1763
        db 0a7h,0ch,0b1h,05h,0c7h,0ch,0fah,0bh,5bh,20h,2bh,36h,4bh,24h,2fh,1ch ; 1773
        db 06h,0ch,31h,01h,47h,0ch,51h,02h,67h,0ch,71h,03h,87h,0ch,91h,04h ; 1783
        db 0a7h,0ch,0b1h,05h,0c7h,0ch,0fah,0bh,5bh,20h,2bh,36h,4bh,24h,2fh,1ch ; 1793
        db 06h,0ch,31h,01h,47h,0ch,51h,02h,67h,0ch,91h,04h,0a7h,0ch,0b1h,05h ; 17A3
        db 0c7h,0ch,0fah,0bh,5bh,20h,2bh,36h,4bh,24h,2fh,1ch,45h,0d2h,37h,0d4h ; 17B3
        db 06h,0ch,11h,00h,27h,0ch,51h,02h,67h,0ch,91h,04h,0a7h,0ch,0b1h,05h ; 17C3  6층
        db 0c7h,0ch,0d1h,06h,0e7h,0ch,0fah,0bh,5bh,20h,2bh,36h,4bh,24h,2fh,1ch ; 17D3
        db 06h,0ch,11h,00h,27h,0ch,0d1h,06h,0e7h,0ch,0fah,0bh,5bh,20h,2bh,36h ; 17E3
        db 4bh,24h,2fh,1ch,3bh,6eh,01h,20h,21h,36h,5fh,24h,39h,62h,31h,0d2h ; 17F3
        db 06h,0ch,11h,00h,27h,0ch,0d1h,06h,0e7h,0ch,0fah,0bh,0bfh,20h,35h,36h ; 1803
        db 55h,24h,2fh,30h,3bh,6eh,01h,0e8h,49h,36h,19h,24h,25h,62h,27h,0d2h ; 1813
        db 06h,0ch,11h,00h,27h,0ch,71h,08h,87h,0ch,0d1h,06h,0e7h,0ch,0fah,0bh ; 1823  9층
        db 1fh,52h,2bh,40h,4bh,4ch,1bh,1ch,29h,34h,21h,40h,5fh,38h,25h,62h ; 1833
        db 06h,0ch,11h,00h,27h,0ch,71h,08h,87h,0ch,0d1h,06h,0e7h,0ch,0fah,0bh ; 1843
        db 33h,2ah,17h,0eh,5fh,38h,1bh,76h,29h,34h,21h,40h,5fh,38h,25h,0e4h ; 1853
        db 06h,0ch,71h,08h,87h,0ch,0d1h,06h,0e7h,0ch,0fah,0bh,0bfh,20h,35h,36h ; 1863
        db 55h,24h,2fh,30h,3bh,6eh,01h,0e8h,49h,36h,19h,24h,25h,62h,27h,0d2h ; 1873
        db 06h,0ch,11h,07h,27h,0ch,0d1h,06h,0e7h,0ch,0fah,0bh,0bfh,20h,35h,36h ; 1883
        db 55h,24h,2fh,30h,3bh,6eh,01h,0e8h,49h,36h,19h,24h,25h,62h,27h,0d2h ; 1893
        db 06h,0ch,11h,07h,27h,0ch,0fah,0bh,0bfh,20h,35h,36h,55h,24h,2fh,30h ; 18A3
        db 3bh,6eh,6fh,70h,5bh,0e8h,35h,22h,19h,24h,43h,44h,27h,0d2h,6fh,70h ; 18B3
        db 06h,0ch,11h,07h,27h,0ch,71h,09h,87h,0ch,0fah,0bh,8dh,0ch,17h,36h ; 18C3
        db 2dh,24h,43h,30h,3bh,6eh,1fh,84h,49h,36h,19h,2eh,25h,1ch,27h,0d2h ; 18D3
        db 06h,0ch,71h,09h,87h,0ch,0fah,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 18E3
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 18F3
        db 06h,0ch,71h,09h,87h,0ch,0fah,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1903
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1913
        db 06h,0ch,79h,0bh,7fh,0ch,0fah,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1923  18층: 79h 에 가운데 벽
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1933
        db 06h,0ch,71h,0ah,87h,0ch,0fah,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1943
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1953
        db 06h,0ch,71h,0ah,87h,0ch,0a9h,0bh,0afh,0ch,0fah,0bh,35h,18h,55h,1ah ; 1963  20층: A9h 에 가운데 벽
        db 1bh,30h,1dh,6eh,0bh,0ch,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1973
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1983
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1993
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 19A3
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 19B3
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 19C3
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 19D3
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 19E3
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 19F3
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1A03
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1A13
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1A23
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1A33
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1A43
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1A53
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1A63
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1A73
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1A83
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1A93
        db 26h,0ch,71h,0ah,87h,0ch,0d2h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h ; 1AA3
        db 1dh,6eh,0bh,0ch,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch ; 1AB3
        db 26h,0ch,71h,0ah,87h,0bh,79h,16h,35h,18h,55h,1ah,1bh,30h,1dh,6eh ; 1AC3  31층(옥상)
        db 0bh,0ch,71h,01h,0deh,49h,18h,19h,1ah,1bh,62h,3bh,0d2h,0bh,0ch,71h ; 1AD3

;==============================================================================
; 적 AI: 주인공을 알아챘을 때
;==============================================================================

; 알아챈 적이 엘리베이터 안에 있을 때
ai_hot_elev:
        xor a                               ; 1AE3
        ld (ix+ACT_TFLOOR),a                ; 1AE4  가려는 층
        ld (ix+ACT_TX),a                    ; 1AE7  가려는 x
        ld (ix+ACT_LEVER),a                 ; 1AEA  엘리베이터 손잡이
        ld (ix+ACT_ALERT),5ah               ; 1AED  경계 시간 90틱
        ld a,(player+ACT_FLOOR)             ; 1AF1  주인공 층
        cp 07h                              ; 1AF4  주인공이 7층 아래면 복도에서처럼 행동
        jp c,ai_hot_low                     ; 1AF6  7층 아래의 엘리베이터
        ld a,(ix+ACT_TIMER)                 ; 1AF9  범용 시간
        or a                                ; 1AFC
        jp nz,ai_do_action                  ; 1AFD  하던 행동을 계속
        call ai_sees_player                 ; 1B00  적이 주인공을 볼 수 있는가
        jp nc,ai_lose                       ; 1B03  주인공을 놓쳤다: 순찰 AI 로 돌아간다
        ; 주인공과 같은 엘리베이터에 탔는가
        ld a,(player+ACT_LOC)               ; 1B06  주인공 있는 곳
        or a                                ; 1B09  층 바닥인가
        jr z,ai_hot_elev2                   ; 1B0A  다른 곳에 있는 주인공을 노린다
        ld a,(player+ACT_ELEV)              ; 1B0C  주인공 타고 있는 엘리베이터 번호 또는 문 번호
        cp (ix+ACT_ELEV)                    ; 1B0F  타고 있는 엘리베이터 번호 또는 문 번호
        jr nz,ai_hot_elev2                  ; 1B12
        call ai_same_elev                   ; 1B14  같은 엘리베이터에 탄 주인공: 쏘거나 돌아서서 걷는다
        jr ai_do_action                     ; 1B17

; 다른 곳에 있는 주인공을 노린다
ai_hot_elev2:
        call ai_leave_elev                  ; 1B19  엘리베이터 바닥이 층과 거의 맞으면 걸어 나간다

; 고른 행동을 조작 비트로 바꾼다
ai_do_action:
        call ai_act                         ; 1B1C  AI 가 고른 행동을 조작 비트로 바꾼다
        ret                                 ; 1B1F

; 주인공을 놓쳤다: 순찰 AI 로 돌아간다
ai_lose:
        ld (ix+ACT_AWARE),00h               ; 1B20  주인공을 알아챘는지
        ret                                 ; 1B24

; 7층 아래의 엘리베이터
ai_hot_low:
        ld a,(ix+ACT_TIMER)                 ; 1B25  범용 시간
        or a                                ; 1B28
        jp nz,ai_do_action                  ; 1B29  고른 행동을 조작 비트로 바꾼다
        call ai_sees_player                 ; 1B2C  적이 주인공을 볼 수 있는가
        jp nc,ai_lose                       ; 1B2F  주인공을 놓쳤다: 순찰 AI 로 돌아간다
        call ai_choose_attack               ; 1B32  복도에서의 공격 행동을 고른다
        jp ai_do_action                     ; 1B35

; 알아챈 적이 엘리베이터 지붕에 있을 때
ai_hot_roof:
        xor a                               ; 1B38
        ld (ix+ACT_TFLOOR),a                ; 1B39  가려는 층
        ld (ix+ACT_TX),a                    ; 1B3C  가려는 x
        ld (ix+ACT_LEVER),a                 ; 1B3F  엘리베이터 손잡이
        ld (ix+ACT_ALERT),5ah               ; 1B42  경계 시간
        ld a,(ix+ACT_BLOCK)                 ; 1B46  막힌 방향
        or a                                ; 1B49
        jr z,L_1B61                         ; 1B4A  막히지 않았으면
        ld a,(ix+ACT_ACTION)                ; 1B4C  AI 가 고른 행동
        cp 04h                              ; 1B4F  서서 쏘기인가
        jr nc,L_1B5D                        ; 1B51  총 쏘는 행동이면
        ; 벽에 막히면 돌아선다
        ld a,(ix+ACT_FACE)                  ; 1B53  보는 쪽
        xor 01h                             ; 1B56
        ld (ix+ACT_FACE),a                  ; 1B58
        jr L_1B61                           ; 1B5B
L_1B5D:
        ld (ix+ACT_ACTION),04h              ; 1B5D  막혔으면 그 자리에서 쏜다
L_1B61:
        ld a,(ix+ACT_TIMER)                 ; 1B61  범용 시간
        or a                                ; 1B64
        jp nz,ai_do_action                  ; 1B65  고른 행동을 조작 비트로 바꾼다
        call ai_sees_player                 ; 1B68  적이 주인공을 볼 수 있는가
        jp nc,ai_lose                       ; 1B6B  주인공을 놓쳤다: 순찰 AI 로 돌아간다
        call ai_roof_walk                   ; 1B6E  지붕에서는 늘 걸으며 쏜다
        jp ai_do_action                     ; 1B71

;------------------------------------------------------------------------------
; 엘리베이터 바닥이 층과 거의 맞으면(16화소 안) 걸어 나간다
;   쓰는 곳: ai_hot_elev2
ai_leave_elev:
        call my_elev                        ; 1B74  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        call ai_try_shoot                   ; 1B77  총을 쏠지 정하고, 주인공 쪽을 본다
        ld a,(iy+ELV_OFS)                   ; 1B7A  층 바닥에서 떨어진 높이
        cp 10h                              ; 1B7D
        ret nc                              ; 1B7F
        ld a,03h                            ; 1B80
        or (ix+ACT_ACTION)                  ; 1B82  AI 가 고른 행동
        ld (ix+ACT_ACTION),a                ; 1B85
        ret                                 ; 1B88

;------------------------------------------------------------------------------
; 같은 엘리베이터에 탄 주인공: 쏘거나 돌아서서 걷는다
;   쓰는 곳: ai_hot_elev
ai_same_elev:
        call ai_try_shoot                   ; 1B89  총을 쏠지 정하고, 주인공 쪽을 본다
        ld a,(ix+ACT_ACTION)                ; 1B8C  AI 가 고른 행동
        or a                                ; 1B8F  서기인가
        ret nz                              ; 1B90
        ld (ix+ACT_ACTION),03h              ; 1B91  AI 가 고른 행동 = 걷기
        ld a,(ix+ACT_FACE)                  ; 1B95  보는 쪽
        xor 01h                             ; 1B98
        ld (ix+ACT_FACE),a                  ; 1B9A
        ret                                 ; 1B9D

;------------------------------------------------------------------------------
; 지붕에서는 늘 걸으며 쏜다
;   쓰는 곳: ai_hot_roof
ai_roof_walk:
        call ai_try_shoot                   ; 1B9E  총을 쏠지 정하고, 주인공 쪽을 본다
        ld a,(ix+ACT_ACTION)                ; 1BA1  AI 가 고른 행동
        or 03h                              ; 1BA4
        ld (ix+ACT_ACTION),a                ; 1BA6
        ret                                 ; 1BA9

;------------------------------------------------------------------------------
; 총을 쏠지 정하고, 주인공 쪽을 본다
;   쓰는 곳: ai_leave_elev, ai_same_elev, ai_roof_walk
ai_try_shoot:
        ld (ix+ACT_ACTION),00h              ; 1BAA  AI 가 고른 행동 = 서기
        ; 이 적의 총알이 아직 날아가고 있거나 쏜 지 얼마 안 됐으면 쏘지 않는다
        ld hl,(actor_bullet)                ; 1BAE  처리 중인 인물의 총알 칸 주소
        ld a,(hl)                           ; 1BB1
        inc a                               ; 1BB2
        or (ix+ACT_COOL)                    ; 1BB3  다음 총을 쏠 수 있을 때까지의 시간
        jr nz,ai_aim_time                   ; 1BB6  실력이 좋을수록 짧게 겨눈다
        ; 주인공이 쓰러지는 중이어도 쏘지 않는다
        ld a,(player+ACT_MOTION)            ; 1BB8  주인공 동작
        sub 05h                             ; 1BBB
        jr z,ai_aim_time                    ; 1BBD
        dec a                               ; 1BBF
        jr z,ai_aim_time                    ; 1BC0
        ld hl,tbl_shoot                     ; 1BC2  실력별 총을 쏠 확률
        ld e,(ix+ACT_SKILL)                 ; 1BC5  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        ld d,00h                            ; 1BC8
        add hl,de                           ; 1BCA
        call rnd                            ; 1BCB  난수 한 바이트
        cp (hl)                             ; 1BCE
        jr nc,ai_aim_time                   ; 1BCF  이번에는 안 쏨
        ld (ix+ACT_ACTION),04h              ; 1BD1  서서 쏘기

; 실력이 좋을수록 짧게 겨눈다(10 - 실력, 최소 0)
ai_aim_time:
        ld a,(actor_no)                     ; 1BD5  처리 중인 인물 번호
        ld e,a                              ; 1BD8
        ld d,00h                            ; 1BD9
        ld hl,bullet_timer2                 ; 1BDB  셋째 총알 칸의 불꽃 시간부터
        add hl,de                           ; 1BDE
        ld a,0ah                            ; 1BDF
        sub (ix+ACT_SKILL)                  ; 1BE1  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        jr nc,L_1BE7                        ; 1BE4
        xor a                               ; 1BE6
L_1BE7:
        ld (hl),a                           ; 1BE7
        add a,02h                           ; 1BE8
        cp 07h                              ; 1BEA
        jr nc,L_1BF0                        ; 1BEC
        ld a,07h                            ; 1BEE  행동 시간은 최소 7틱
L_1BF0:
        ld (ix+ACT_TIMER),a                 ; 1BF0  범용 시간
        ld (last_ai_delay),a                ; 1BF3  직전에 정한 적의 대기 시간
        ld a,(player)                       ; 1BF6  주인공 구조체
        sub (ix+ACT_XL)                     ; 1BF9  왼쪽 x
        ccf                                 ; 1BFC
        rla                                 ; 1BFD
        and 01h                             ; 1BFE  주인공 쪽을 본다
        ld (ix+ACT_FACE),a                  ; 1C00  보는 쪽
        ret                                 ; 1C03

;------------------------------------------------------------------------------
; 실력(0~15)별 총을 쏠 확률(256분의 몇)
tbl_shoot:
        db 00h,20h,40h,80h,90h,0a0h,0b0h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 1C04

; 알아챈 적이 복도에 있을 때
ai_hot_floor:
        ld (ix+ACT_STAY),00h                ; 1C14  엘리베이터에 머물지 여부
        ld (ix+ACT_TFLOOR),00h              ; 1C18  가려는 층
        ld (ix+ACT_ALERT),5ah               ; 1C1C  경계 시간
        ld a,(ix+ACT_TIMER)                 ; 1C20  범용 시간
        or a                                ; 1C23
        jp nz,L_1C30                        ; 1C24
        call ai_sees_player                 ; 1C27  적이 주인공을 볼 수 있는가
        jp nc,ai_hot_floor_lose             ; 1C2A  주인공을 놓쳤다
        call ai_choose_attack               ; 1C2D  복도에서의 공격 행동을 고른다
L_1C30:
        call ai_dodge_bullet                ; 1C30  날아오는 총알을 보고 피하는 자세를 고른다
        call ai_act                         ; 1C33  고른 행동을 조작 비트로
        ld (ix+ACT_ELEV),0ffh               ; 1C36  타고 있는 엘리베이터 번호 또는 문 번호
        ret                                 ; 1C3A

; 주인공을 놓쳤다
ai_hot_floor_lose:
        ld (ix+ACT_AWARE),00h               ; 1C3B  주인공을 알아챘는지
        ld (ix+ACT_TIMER),00h               ; 1C3F  범용 시간
        ret                                 ; 1C43

;------------------------------------------------------------------------------
; 복도에서의 공격 행동을 고른다
;   쓰는 곳: ai_hot_low, ai_hot_floor
ai_choose_attack:
        ld hl,(actor_bullet)                ; 1C44  처리 중인 인물의 총알 칸 주소
        ld a,(hl)                           ; 1C47
        inc a                               ; 1C48
        or (ix+ACT_COOL)                    ; 1C49  다음 총을 쏠 수 있을 때까지의 시간
        jr z,ai_shoot_choose                ; 1C4C  지금 쏠 수 있을 때: 쏘는 자세를 고른다

; 지금 쏠 수 없을 때: 자세만 고른다
ai_wait_choose:
        ld a,(actor_no)                     ; 1C4E  처리 중인 인물 번호
        cp 03h                              ; 1C51  3, 4번 적은 다른 확률표를 쓴다
        ld hl,tbl_wait_b                    ; 1C53  3, 4번 적: 같은 표
        jr nc,L_1C5B                        ; 1C56
        ld hl,tbl_wait_a                    ; 1C58  1, 2번 적: 쏠 수 없을 때 서기/앉기/걷기/반대로 걷기의 누적 확률
L_1C5B:
        call ai_pick_wait_pose              ; 1C5B  쏠 수 없는 동안의 자세를 고른다
        ret                                 ; 1C5E

; 지금 쏠 수 있을 때: 쏘는 자세를 고른다
ai_shoot_choose:
        ld a,(player+ACT_MOTION)            ; 1C5F  주인공 동작
        sub 05h                             ; 1C62
        jr z,ai_wait_choose                 ; 1C64  지금 쏠 수 없을 때: 자세만 고른다
        dec a                               ; 1C66
        jr z,ai_wait_choose                 ; 1C67
        ld a,(actor_no)                     ; 1C69  처리 중인 인물 번호
        cp 03h                              ; 1C6C
        ld hl,tbl_atk_b                     ; 1C6E  3, 4번 적: 같은 표
        jr nc,L_1C76                        ; 1C71
        ld hl,tbl_atk_a                     ; 1C73  1, 2번 적: 서서/앉아서/엎드려/걸으며 쏘기의 누적 확률
L_1C76:
        call ai_pick_shoot_pose             ; 1C76  확률표에서 서서, 앉아서, 엎드려, 걸으며 쏘기 가운데 하나를 고른다
        ret                                 ; 1C79

;------------------------------------------------------------------------------
; 확률표에서 서서, 앉아서, 엎드려, 걸으며 쏘기 가운데 하나를 고른다
;   쓰는 곳: ai_shoot_choose
ai_pick_shoot_pose:
        ld a,(ix+ACT_SKILL)                 ; 1C7A  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        and 0feh                            ; 1C7D
        add a,a                             ; 1C7F  실력 두 단계마다 한 줄(4바이트)
        ld e,a                              ; 1C80
        ld d,00h                            ; 1C81
        add hl,de                           ; 1C83
        call rnd                            ; 1C84  난수 한 바이트
        ld b,04h                            ; 1C87  4 서서 쏘기
        cp (hl)                             ; 1C89
        jr c,L_1C97                         ; 1C8A
        inc b                               ; 1C8C  5 앉아서 쏘기
        inc hl                              ; 1C8D
        cp (hl)                             ; 1C8E
        jr c,L_1C97                         ; 1C8F
        inc b                               ; 1C91  6 엎드려 쏘기
        inc hl                              ; 1C92
        cp (hl)                             ; 1C93
        jr c,L_1C97                         ; 1C94
        inc b                               ; 1C96  7 걸으며 쏘기
L_1C97:
        ld (ix+ACT_ACTION),b                ; 1C97  AI 가 고른 행동
        ld a,(actor_no)                     ; 1C9A  처리 중인 인물 번호
        ld e,a                              ; 1C9D
        ld d,00h                            ; 1C9E
        ld hl,bullet_timer2                 ; 1CA0  셋째 총알 칸의 불꽃 시간부터
        add hl,de                           ; 1CA3
        ld a,0ah                            ; 1CA4
        sub (ix+ACT_SKILL)                  ; 1CA6  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        jr nc,L_1CAC                        ; 1CA9
        xor a                               ; 1CAB
L_1CAC:
        ld (hl),a                           ; 1CAC
        add a,02h                           ; 1CAD
        cp 07h                              ; 1CAF
        jr nc,L_1CB5                        ; 1CB1
        ld a,07h                            ; 1CB3
L_1CB5:
        ld (ix+ACT_TIMER),a                 ; 1CB5  범용 시간
        ld (last_ai_delay),a                ; 1CB8  직전에 정한 적의 대기 시간
        ld a,(player)                       ; 1CBB  주인공 구조체
        cp (ix+ACT_XL)                      ; 1CBE  왼쪽 x
        ccf                                 ; 1CC1
        ld a,00h                            ; 1CC2
        rla                                 ; 1CC4  주인공 쪽을 본다
        ld (ix+ACT_FACE),a                  ; 1CC5  보는 쪽
        call ai_fix_pose                    ; 1CC8  고른 자세를 높이와 자리에 맞게 고친다
        ret                                 ; 1CCB

;------------------------------------------------------------------------------
; 고른 자세를 높이와 자리에 맞게 고친다
;   실력이 0 이면 고치지 않는다. 그래서 첫 라운드 초반의 적은 엉뚱한 높이로 쏘기도 한다.
;   쓰는 곳: ai_pick_shoot_pose
ai_fix_pose:
        ld a,(ix+ACT_ACTION)                ; 1CCC  AI 가 고른 행동
        cp 06h                              ; 1CCF  엎드려 쏘기인가
        jr z,ai_no_prone_here2              ; 1CD1  엘리베이터 통로 가까이에서는 엎드려 쏘지 않고 앉아서 쏜다
L_1CD3:
        ld a,(ix+ACT_SKILL)                 ; 1CD3  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        or a                                ; 1CD6
        ret z                               ; 1CD7
        ; 주인공이 8화소 넘게 위에 있으면 서서, 아래에 있으면 앉아서 쏜다
        ld a,(player+ACT_SCRBOT)            ; 1CD8  주인공 화면 아래 y
        sub (ix+ACT_SCRBOT)                 ; 1CDB  화면 아래 y
        add a,08h                           ; 1CDE
        jp m,L_1CF1                         ; 1CE0
        cp 10h                              ; 1CE3
        ret c                               ; 1CE5
        ld a,(ix+ACT_ACTION)                ; 1CE6  AI 가 고른 행동
        cp 07h                              ; 1CE9  걸으며 쏘기인가
        ret z                               ; 1CEB
        ld (ix+ACT_ACTION),04h              ; 1CEC  AI 가 고른 행동 = 서서 쏘기
        ret                                 ; 1CF0
L_1CF1:
        ld a,(ix+ACT_ACTION)                ; 1CF1
        cp 06h                              ; 1CF4  엎드려 쏘기인가
        ret z                               ; 1CF6
        ld (ix+ACT_ACTION),05h              ; 1CF7  AI 가 고른 행동 = 앉아 쏘기
        ret                                 ; 1CFB

; 엘리베이터 통로 가까이에서는 엎드려 쏘지 않고 앉아서 쏜다
ai_no_prone_here2:
        ld a,(ix+ACT_XL)                    ; 1CFC  왼쪽 x
        cp 10h                              ; 1CFF
        jr c,L_1D3A                         ; 1D01
        cp 0f0h                             ; 1D03
        jr nc,L_1D3A                        ; 1D05
        ld a,(ix+ACT_FLOOR)                 ; 1D07  층
        cp 07h                              ; 1D0A
        jr z,L_1D2F                         ; 1D0C
        cp 06h                              ; 1D0E
        jr z,L_1D24                         ; 1D10
        jr nc,L_1CD3                        ; 1D12
        or a                                ; 1D14
        jr z,L_1CD3                         ; 1D15
        ld a,(ix+ACT_XL)                    ; 1D17  왼쪽 x
        cp 41h                              ; 1D1A
        jr c,L_1CD3                         ; 1D1C
        cp 0b4h                             ; 1D1E
        jr c,L_1D3A                         ; 1D20
        jr L_1CD3                           ; 1D22
L_1D24:
        ld a,(ix+ACT_XL)                    ; 1D24
        cp 41h                              ; 1D27
        jr c,L_1CD3                         ; 1D29
        cp 5ah                              ; 1D2B
        jr c,L_1D3A                         ; 1D2D
L_1D2F:
        ld a,(ix+ACT_XL)                    ; 1D2F
        cp 0a0h                             ; 1D32
        jr c,L_1CD3                         ; 1D34
        cp 0b4h                             ; 1D36
        jr nc,L_1CD3                        ; 1D38
L_1D3A:
        ld (ix+ACT_ACTION),05h              ; 1D3A  AI 가 고른 행동 = 앉아 쏘기
        ret                                 ; 1D3E

;------------------------------------------------------------------------------
; 쏠 수 없는 동안의 자세(서기, 앉기, 걷기, 반대로 걷기)를 고른다
;   쓰는 곳: ai_wait_choose
ai_pick_wait_pose:
        ld a,(ix+ACT_SKILL)                 ; 1D3F  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        and 0feh                            ; 1D42
        add a,a                             ; 1D44
        ld e,a                              ; 1D45
        ld d,00h                            ; 1D46
        add hl,de                           ; 1D48
        call rnd                            ; 1D49  난수 한 바이트
        ld bc,0000h                         ; 1D4C
        cp (hl)                             ; 1D4F
        jr c,L_1D5F                         ; 1D50
        inc b                               ; 1D52
        inc hl                              ; 1D53
        cp (hl)                             ; 1D54
        jr c,L_1D5F                         ; 1D55
        ld b,03h                            ; 1D57  걷기
        inc hl                              ; 1D59
        cp (hl)                             ; 1D5A
        jr c,L_1D5F                         ; 1D5B
        ld c,01h                            ; 1D5D  주인공 반대쪽으로
L_1D5F:
        ld (ix+ACT_ACTION),b                ; 1D5F  AI 가 고른 행동
        ld (ix+ACT_TIMER),0ah               ; 1D62  범용 시간
        ld a,(player)                       ; 1D66  주인공 구조체
        cp (ix+ACT_XL)                      ; 1D69  왼쪽 x
        ccf                                 ; 1D6C
        ld a,00h                            ; 1D6D
        rla                                 ; 1D6F
        xor c                               ; 1D70
        ld (ix+ACT_FACE),a                  ; 1D71  보는 쪽
        ret                                 ; 1D74

;------------------------------------------------------------------------------
; 1, 2번 적: 서서/앉아서/엎드려/걸으며 쏘기의 누적 확률(실력 두 단계마다 한 줄)
tbl_atk_a:
        db 0c4h,0c4h,0c4h,00h               ; 1D75
        db 80h,0c4h,0c4h,00h                ; 1D79
        db 40h,0c4h,0c4h,00h                ; 1D7D
        db 20h,80h,0c4h,00h                 ; 1D81
        db 08h,40h,0c4h,00h                 ; 1D85
        db 08h,20h,0c4h,00h                 ; 1D89
        db 08h,10h,0c4h,00h                 ; 1D8D
        db 00h,08h,0c4h,00h                 ; 1D91

;------------------------------------------------------------------------------
; 3, 4번 적: 같은 표. 걸으며 쏘는 경우가 훨씬 많다
tbl_atk_b:
        db 40h,40h,40h,00h                  ; 1D95
        db 30h,40h,40h,00h                  ; 1D99
        db 20h,40h,40h,00h                  ; 1D9D
        db 18h,30h,40h,00h                  ; 1DA1
        db 10h,20h,40h,00h                  ; 1DA5
        db 08h,10h,40h,00h                  ; 1DA9
        db 00h,08h,40h,00h                  ; 1DAD
        db 00h,00h,40h,00h                  ; 1DB1

;------------------------------------------------------------------------------
; 1, 2번 적: 쏠 수 없을 때 서기/앉기/걷기/반대로 걷기의 누적 확률
tbl_wait_a:
        db 0c4h,0c4h,0dch,00h               ; 1DB5
        db 90h,0c4h,0dch,00h                ; 1DB9
        db 80h,0c4h,0dch,00h                ; 1DBD
        db 40h,0c4h,0dch,00h                ; 1DC1
        db 20h,0c4h,0dch,00h                ; 1DC5
        db 10h,0c4h,0dch,00h                ; 1DC9
        db 00h,0c4h,0dch,00h                ; 1DCD
        db 00h,0c4h,0dch,00h                ; 1DD1

;------------------------------------------------------------------------------
; 3, 4번 적: 같은 표. 반대로 걷지 않는다
tbl_wait_b:
        db 80h,80h,0ffh,00h                 ; 1DD5
        db 70h,80h,0ffh,00h                 ; 1DD9
        db 60h,80h,0ffh,00h                 ; 1DDD
        db 40h,80h,0ffh,00h                 ; 1DE1
        db 20h,0c4h,0ffh,00h                ; 1DE5
        db 10h,0c4h,0ffh,00h                ; 1DE9
        db 08h,0c4h,0ffh,00h                ; 1DED
        db 00h,0c4h,0ffh,00h                ; 1DF1

;==============================================================================
; 난수와 좌표 계산
;==============================================================================

;------------------------------------------------------------------------------
; 난수 한 바이트(A). HL 은 그대로 둔다
;   낮은 바이트에 C7h 를 더하고, 높은 바이트에는 낮은 바이트와 자리올림을 더하는 간단한 방식이다.
;   쓰는 곳: act_maybe_block, ai_next_action, ai_stand_or_crouch, ai_dodge_bullet, ai_try_shoot, ai_pick_shoot_pose 외 9곳
rnd:
        push hl                             ; 1DF5
        ld hl,(rng)                         ; 1DF6  난수 상태
        ld a,l                              ; 1DF9
        add a,0c7h                          ; 1DFA
        ld l,a                              ; 1DFC
        adc a,h                             ; 1DFD
        sub 0c7h                            ; 1DFE
        ld h,a                              ; 1E00
        ld (rng),hl                         ; 1E01
        pop hl                              ; 1E04
        ret                                 ; 1E05

;------------------------------------------------------------------------------
; 같은 난수. HL 에 새 상태 16비트가 남는다
;   쓰는 곳: dead_rnd5, rnd3, rnd7, rnd_b
rnd_hl:
        ld hl,(rng)                         ; 1E06  난수 상태
        ld a,l                              ; 1E09
        add a,0c7h                          ; 1E0A
        ld l,a                              ; 1E0C
        adc a,h                             ; 1E0D
        sub 0c7h                            ; 1E0E
        ld h,a                              ; 1E10
        ld (rng),hl                         ; 1E11
        ret                                 ; 1E14

;------------------------------------------------------------------------------
; [안 쓰임] 0~4 난수. 부르는 곳이 없다
dead_rnd5:
        push hl                             ; 1E15
        call rnd_hl                         ; 1E16  같은 난수
        ld h,0a0h                           ; 1E19  A0h 를 여섯 번 반씩 나누면 5

; 나눗셈 준비(6단계)
rnd_mod6:
        ld l,06h                            ; 1E1B

; A 를 H, H/2, H/4 ... 로 빼 가며 나머지를 구한다
rnd_mod:
        cp h                                ; 1E1D
        jp c,L_1E22                         ; 1E1E
        sub h                               ; 1E21
L_1E22:
        rrc h                               ; 1E22
        dec l                               ; 1E24
        jp nz,rnd_mod                       ; 1E25
        pop hl                              ; 1E28
        ret                                 ; 1E29

;------------------------------------------------------------------------------
; 0~2 난수
;   쓰는 곳: spawn_normal, spawn_alert
rnd3:
        push hl                             ; 1E2A
        call rnd_hl                         ; 1E2B  같은 난수
        ld h,0c0h                           ; 1E2E  C0h 를 일곱 번 나누면 3
        ld l,07h                            ; 1E30
        jp rnd_mod                          ; 1E32  A 를 H, H/2, H/4 ..

;------------------------------------------------------------------------------
; 0~6 난수
;   쓰는 곳: elev_pick_double
rnd7:
        push hl                             ; 1E35
        call rnd_hl                         ; 1E36  같은 난수
        ld h,0e0h                           ; 1E39  E0h 를 여섯 번 나누면 7
        jp rnd_mod6                         ; 1E3B  나눗셈 준비

;------------------------------------------------------------------------------
; 0~B-1 난수
;   쓰는 곳: ai_next_action, ai_start_walk, reddoor_place_one, elev_init_floor
rnd_b:
        push hl                             ; 1E3E
        call rnd_hl                         ; 1E3F  같은 난수
        ld h,b                              ; 1E42
        ld l,00h                            ; 1E43
L_1E45:
        ; 나누는 수 B 를 맨 위 비트까지 밀어 올린다. B 가 0 이면 여기서 끝없이 돈다
        inc l                               ; 1E45
        rlc h                               ; 1E46
        jp nc,L_1E45                        ; 1E48
        rrc h                               ; 1E4B
L_1E4D:
        cp h                                ; 1E4D
        jp c,L_1E52                         ; 1E4E
        sub h                               ; 1E51
L_1E52:
        rrc h                               ; 1E52
        dec l                               ; 1E54
        jp nz,L_1E4D                        ; 1E55
        pop hl                              ; 1E58
        ret                                 ; 1E59

;------------------------------------------------------------------------------
; 건물 안의 높이(화소)를 구한다: ((B+1) x 6 + C + 1) x 8 + D
;   B = 층, C = 층 안의 타일 줄, D = 화소
;   쓰는 곳: screen_y
height_calc:
        inc b                               ; 1E5A
        ld a,b                              ; 1E5B
        add a,b                             ; 1E5C
        add a,b                             ; 1E5D
        add a,a                             ; 1E5E
        add a,c                             ; 1E5F
        inc a                               ; 1E60
        ld h,00h                            ; 1E61
        ld l,a                              ; 1E63
        add hl,hl                           ; 1E64
        add hl,hl                           ; 1E65
        add hl,hl                           ; 1E66
        ld e,d                              ; 1E67
        ld d,00h                            ; 1E68
        add hl,de                           ; 1E6A
        ret                                 ; 1E6B

;------------------------------------------------------------------------------
; 건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다(H 가 0 이면 화면 안)
;   쓰는 곳: player_screen_y, return_scroll, car_sprites, door_sprites, lamp_screen_y, escal_cover_l 외 8곳
screen_y:
        call height_calc                    ; 1E6C  건물 안의 높이를 구한다:  x 8 + D
        ld de,(scroll_bottom)               ; 1E6F  화면 맨 아래의 건물 높이
        xor a                               ; 1E73
        sbc hl,de                           ; 1E74
        ret                                 ; 1E76

;==============================================================================
; 정체를 알 수 없는 1,941바이트
;==============================================================================

;------------------------------------------------------------------------------
; [안 쓰임] 아무도 읽지 않는 자료 1,941바이트
;   이 구간을 실행하거나 표로 읽는 코드는 본체에 없다. 롬 전체를 더하는 검사만 한 바이트씩 읽는다.
;   글자, 타일, 지도, 음악, 데모 자료의 어느 형식과도 맞지 않고, 다른 롬의 내용과도 겹치지 않는다.
;   바이트가 거의 고르게 흩어져 있다(엔트로피 7.79비트). 뒤쪽 절반은 991바이트 앞의 값과 비슷한데,
;   4비트씩 떼어 보면 차이가 0, 2, 3, 4 뿐이다. 무언가를 규칙적으로 섞은 자료로 보이지만 쓰임은 알 수 없다.
unknown_blob:
        db 2ch,75h,4ch,26h,85h,34h,0b7h,45h,7ah,26h,2bh,12h,0bbh,57h,0c3h,75h ; 1E77
        db 38h,6bh,12h,63h,3dh,0c1h,9ah,26h,2bh,10h,3fh,1fh,5fh,70h,9ch,88h ; 1E87
        db 0a0h,4ch,97h,0b4h,0c3h,8ch,73h,90h,0a0h,4fh,0bh,4fh,58h,1eh,0a4h,0c6h ; 1E97
        db 49h,94h,0beh,8ch,39h,0c3h,89h,38h,8bh,0fdh,6fh,0fbh,6fh,0e7h,0bdh,0c3h ; 1EA7
        db 4ah,8fh,55h,0f7h,0b2h,2bh,68h,0c7h,35h,93h,0f9h,9bh,0e7h,83h,4eh,0dbh ; 1EB7
        db 87h,0edh,0b6h,2eh,0cch,18h,78h,86h,11h,73h,0fh,0fbh,0b7h,44h,0efh,0eh ; 1EC7
        db 3fh,44h,54h,00h,30h,69h,27h,0a4h,5fh,27h,0b7h,9ah,0e8h,7ah,50h,0fh ; 1ED7
        db 4bh,4dh,0ddh,67h,0c1h,67h,0a5h,2bh,66h,7ah,0d5h,0f1h,39h,0e3h,8eh,0eeh ; 1EE7
        db 0a2h,0ech,0b1h,54h,0ebh,2dh,0a0h,52h,92h,79h,0c9h,0b6h,0edh,0c8h,62h,8dh ; 1EF7
        db 0e5h,5fh,5eh,05h,3ah,3eh,0b0h,4bh,30h,0f7h,0aeh,87h,3ah,21h,4eh,0e7h ; 1F07
        db 0c3h,75h,38h,17h,0ach,82h,68h,49h,10h,4ch,94h,03h,06h,04h,2ch,10h ; 1F17
        db 24h,77h,2ch,7bh,0e1h,0afh,9dh,62h,0f0h,0f7h,0b0h,0eh,42h,41h,9ah,26h ; 1F27
        db 2bh,18h,3ah,2ch,0f7h,0f5h,61h,18h,0e8h,7dh,7eh,0e3h,11h,71h,44h,9eh ; 1F37
        db 2fh,40h,04h,6ah,81h,0f9h,51h,77h,0a5h,47h,0f4h,7bh,90h,17h,57h,91h ; 1F47
        db 0b7h,41h,61h,62h,0dch,0ach,86h,65h,55h,3dh,88h,0a2h,0cah,0c7h,66h,26h ; 1F57
        db 1ah,0dah,0ebh,6fh,2bh,29h,00h,0ebh,97h,9dh,77h,0afh,0ech,88h,0d7h,4dh ; 1F67
        db 9ah,0fdh,0c0h,4bh,74h,0c4h,0efh,8eh,64h,03h,75h,3ch,36h,5eh,0afh,0c3h ; 1F77
        db 92h,5dh,0cdh,0ach,5fh,0efh,63h,0a2h,62h,0b1h,0b0h,0f9h,1bh,44h,0b1h,38h ; 1F87
        db 43h,6dh,75h,0abh,22h,0a3h,0bh,0b0h,0bfh,0bdh,35h,0d2h,84h,0a1h,13h,37h ; 1F97
        db 62h,40h,7ah,0d1h,0f3h,0d5h,55h,0eah,0ch,8ah,9eh,2dh,0dah,2fh,7ch,0f5h ; 1FA7
        db 7dh,5fh,41h,0e1h,6bh,0dfh,57h,0f4h,0efh,0f1h,91h,41h,0b1h,0dch,44h,0eh ; 1FB7
        db 0a5h,2bh,4ch,74h,3ah,0e3h,0a2h,67h,0d5h,0f1h,41h,0c8h,90h,41h,87h,0c7h ; 1FC7
        db 53h,0b3h,9bh,61h,4dh,0d6h,41h,60h,48h,0b4h,0c4h,0c4h,0b3h,9ah,26h,2bh ; 1FD7
        db 1fh,0c9h,0c7h,40h,0ch,9ch,51h,26h,3eh,0a7h,76h,24h,52h,88h,0bfh,0d6h ; 1FE7
        db 12h,61h,0b9h,0e9h,0d5h,0c7h,0d6h,0dh,13h,66h,5dh,7dh,5ah,31h,6eh,0aeh ; 1FF7
        db 77h,1eh,38h,27h,0dfh,2bh,0dfh,95h,0d7h,0c7h,0aah,0e8h,7eh,5fh,7ch,8eh ; 2007
        db 7ch,8bh,0e1h,0ceh,5fh,73h,3eh,0e4h,76h,62h,67h,8ch,4ch,0d6h,2ch,45h ; 2017
        db 04h,03h,0f7h,92h,89h,60h,0feh,0e8h,0e2h,5dh,0c5h,26h,1ch,91h,0c7h,9ah ; 2027
        db 0e8h,79h,0e0h,0efh,0dch,73h,0ech,86h,52h,0a1h,14h,0c7h,39h,0eh,0c2h,8ch ; 2037
        db 0aeh,0e9h,9eh,0e8h,76h,2bh,10h,28h,0a1h,4ch,73h,77h,91h,0feh,0c2h,63h ; 2047
        db 0b5h,0a0h,23h,9bh,49h,9ch,59h,0a3h,4eh,0aeh,0aeh,0adh,0a8h,54h,0eh,3dh ; 2057
        db 6ch,29h,3ah,23h,9bh,5eh,82h,6eh,9ch,00h,9bh,0d5h,78h,4bh,44h,83h ; 2067
        db 0a2h,0e6h,4ch,44h,0e4h,0c2h,0c5h,0d3h,1bh,0cdh,09h,0aeh,87h,0eah,75h,4bh ; 2077
        db 5bh,46h,44h,0cch,0bch,9bh,0a4h,0f0h,47h,45h,4eh,39h,0e4h,13h,0cdh,0fdh ; 2087
        db 96h,52h,0ddh,0e9h,0c6h,7dh,7ch,0c7h,52h,0c2h,5dh,0c5h,0f2h,66h,26h,4fh ; 2097
        db 16h,24h,0bah,0c8h,66h,29h,0d9h,0fh,0eah,11h,5eh,0e8h,0b2h,0a0h,17h,5eh ; 20A7
        db 0abh,3bh,50h,5fh,10h,5dh,0c5h,0b3h,8bh,15h,0fdh,3bh,5dh,0c3h,9ch,4ah ; 20B7
        db 0dah,0e9h,9eh,0a3h,50h,0ah,0fah,0e9h,0dbh,00h,1ch,96h,4ah,0c3h,75h,38h ; 20C7
        db 26h,0eh,98h,60h,26h,16h,29h,2bh,0f9h,97h,72h,5dh,0cbh,0e7h,66h,26h ; 20D7
        db 0adh,71h,4ch,7bh,26h,04h,10h,05h,04h,3dh,68h,37h,53h,8eh,58h,0c2h ; 20E7
        db 5dh,0c8h,0a9h,95h,64h,0a2h,02h,0b5h,39h,0f2h,56h,75h,0eah,07h,95h,0dfh ; 20F7
        db 0b8h,09h,0e4h,0c9h,0ebh,0f5h,2eh,0aeh,0c4h,30h,37h,0b4h,0c8h,0a3h,0c6h,40h ; 2107
        db 34h,2ah,0f5h,0dch,3bh,5fh,0fh,17h,79h,0aeh,87h,86h,11h,2ah,34h,0c9h ; 2117
        db 0afh,0b1h,50h,5dh,0d3h,0c6h,0ech,01h,14h,0eeh,51h,49h,0c8h,8ah,0d6h,13h ; 2127
        db 50h,5bh,5bh,21h,02h,4dh,99h,0aeh,0aeh,0aeh,0ach,24h,0b4h,62h,94h,0eh ; 2137
        db 3ah,0dfh,71h,1bh,37h,3eh,93h,58h,0a3h,9ah,26h,2bh,1bh,0fah,9bh,12h ; 2147
        db 6dh,0a5h,25h,5ah,0cdh,74h,73h,0d6h,81h,8dh,5ch,02h,0deh,5fh,71h,0eeh ; 2157
        db 0bfh,75h,86h,5dh,79h,0b5h,0e3h,0e8h,02h,81h,40h,8fh,0eeh,00h,09h,2fh ; 2167
        db 93h,15h,2dh,8fh,34h,0c9h,0dah,0f3h,74h,00h,28h,8dh,74h,26h,43h,8fh ; 2177
        db 0d8h,0d7h,51h,8bh,4bh,17h,8ah,24h,0dah,13h,89h,0e8h,63h,0c8h,99h,0b0h ; 2187
        db 0eh,0c7h,5dh,0bfh,0d5h,23h,0a1h,0f7h,5dh,0beh,0bdh,82h,4ch,4eh,88h,66h ; 2197
        db 0fh,87h,2ah,0a3h,5ch,4bh,0d8h,38h,89h,0eah,0c3h,70h,24h,9bh,0fbh,94h ; 21A7
        db 0dah,86h,60h,0f5h,12h,0fbh,0bch,9bh,0e6h,6bh,0a0h,62h,6bh,0d5h,0a4h,85h ; 21B7
        db 0afh,87h,39h,20h,26h,0e7h,5fh,0cbh,1ah,0d5h,0f8h,0cah,04h,0c2h,0b7h,0bah ; 21C7
        db 04h,0a2h,83h,1dh,0e2h,77h,0bh,2ah,00h,0ah,0fbh,1bh,71h,8bh,1ch,25h ; 21D7
        db 0dch,61h,65h,5eh,20h,2eh,4ch,0a5h,4bh,1ah,0eh,90h,3bh,01h,70h,0eah ; 21E7
        db 0fh,0c5h,02h,40h,26h,8bh,3bh,61h,4ch,73h,0b1h,29h,60h,0fbh,12h,6fh ; 21F7
        db 0eah,0fdh,9ch,86h,60h,0f9h,0c5h,0fh,0b4h,0a2h,13h,48h,26h,0d7h,2ah,0b2h ; 2207
        db 3bh,0ch,3eh,0bah,11h,39h,0c4h,0adh,0aeh,82h,86h,60h,0f6h,29h,4dh,58h ; 2217
        db 50h,0f5h,4eh,0a8h,47h,5eh,0a5h,0fbh,5fh,0cah,39h,0a2h,62h,0b1h,0ach,73h ; 2227
        db 7eh,91h,0d0h,71h,0d1h,0ceh,30h,0dbh,32h,54h,0e8h,0d6h,20h,31h,0c6h,60h ; 2237
        db 0f1h,20h,29h,0b5h,0e4h,58h,0ach,37h,53h,8ch,60h,81h,78h,03h,7dh,0ebh ; 2247
        db 7ah,0eah,0e2h,9bh,5eh,2dh,0efh,0cbh,41h,15h,3ah,0f4h,8dh,0d9h,0d9h,0aeh ; 2257
        db 0aeh,01h,4eh,1ah,28h,8dh,11h,3dh,9ah,0e8h,79h,72h,0fh,0c8h,89h,60h ; 2267
        db 9ah,0d5h,0f0h,9dh,85h,1fh,4bh,0d9h,78h,47h,0ebh,0c4h,0c7h,0ebh,73h,31h ; 2277
        db 36h,16h,0ebh,0b1h,26h,02h,0c0h,00h,1fh,0b1h,0dh,5eh,0a3h,82h,83h,80h ; 2287
        db 47h,3eh,93h,94h,0e8h,00h,70h,0ah,83h,0e3h,6eh,0e1h,0c0h,0cbh,0ceh,0ach ; 2297
        db 0bh,0ch,20h,87h,0bh,75h,0eah,37h,0c5h,41h,0cdh,62h,00h,0e9h,44h,59h ; 22A7
        db 27h,99h,0fh,0bbh,95h,0d7h,97h,0adh,5fh,6ah,76h,81h,65h,0dch,69h,3ch ; 22B7
        db 4dh,0aeh,87h,0cbh,61h,0a4h,5ah,0e2h,25h,4ch,75h,11h,90h,0eah,32h,61h ; 22C7
        db 83h,0adh,0cdh,74h,20h,0fbh,65h,66h,39h,0b6h,0b1h,23h,74h,00h,0f0h,0c0h ; 22D7
        db 0ach,4bh,0eeh,5ch,0b3h,1fh,0f6h,15h,60h,1bh,0f0h,0bch,0a0h,0e5h,96h,29h ; 22E7
        db 6fh,0d7h,55h,0ebh,92h,4bh,0fch,0d6h,25h,73h,0e9h,47h,0dh,5dh,7fh,60h ; 22F7
        db 0f6h,0fh,5ch,0b1h,0cch,46h,0fah,74h,0c2h,0e2h,0f6h,11h,0bdh,0e0h,96h,26h ; 2307
        db 0a8h,00h,0a9h,3ch,41h,0b6h,20h,65h,0eh,82h,45h,0f8h,0aeh,00h,6bh,0a7h ; 2317
        db 69h,06h,0adh,0a4h,2dh,81h,79h,0a8h,7ah,17h,0adh,0b0h,47h,87h,0d4h,0d7h ; 2327
        db 45h,61h,65h,0d0h,0dch,86h,97h,77h,30h,88h,0d4h,0eah,0cah,66h,26h,4ah ; 2337
        db 0dah,0efh,62h,5eh,5bh,00h,0eeh,99h,90h,7ah,0a2h,0eeh,0c8h,0d7h,40h,9ah ; 2347
        db 2fh,0c2h,4dh,74h,0f8h,0efh,0b1h,86h,23h,77h,5ch,68h,80h,0d2h,0c5h,0c2h ; 2357
        db 5dh,0cfh,0afh,71h,2fh,95h,0d2h,62h,0b1h,0e3h,0fbh,1eh,47h,0e1h,38h,73h ; 2367
        db 90h,75h,0eeh,25h,0a6h,0eh,0e0h,0e2h,0bfh,57h,16h,86h,0d1h,13h,5ah,62h ; 2377
        db 43h,7dh,14h,13h,0f8h,75h,0eah,3fh,8eh,0deh,5fh,0ddh,22h,0beh,27h,0adh ; 2387
        db 5fh,73h,14h,8eh,11h,79h,38h,0efh,11h,0b1h,74h,0b3h,1ch,67h,0eh,0c7h ; 2397
        db 2fh,4fh,77h,6ah,06h,0a2h,0aah,0d5h,0f4h,64h,0fbh,0c4h,83h,89h,0fah,56h ; 23A7
        db 0e6h,0cbh,61h,8fh,06h,85h,90h,4ah,0b4h,0c7h,0c7h,0e7h,9ah,26h,2bh,12h ; 23B7
        db 0f9h,0fah,70h,0fh,9fh,81h,66h,5eh,0aah,0a6h,24h,84h,0b8h,0bfh,0d6h,46h ; 23C7
        db 64h,0bch,2ch,0d8h,0f7h,09h,00h,46h,86h,5dh,70h,9eh,35h,60h,0eeh,0a7h ; 23D7
        db 41h,6bh,5ah,0fh,5bh,03h,0c8h,07h,0f7h,0ddh,0e8h,72h,9fh,0afh,82h,0afh ; 23E7
        db 8fh,14h,0f0h,8fh,0a3h,61h,0e6h,0a6h,62h,69h,8ch,4ch,06h,20h,48h,04h ; 23F7
        db 23h,29h,95h,8bh,90h,0f0h,0e8h,15h,5dh,0c8h,26h,4fh,95h,0fah,9ah,0e8h ; 2407
        db 7ch,00h,1fh,0dfh,73h,1fh,86h,94h,0a1h,44h,0c7h,69h,01h,0c2h,0c0h,0d2h ; 2417
        db 19h,92h,18h,7ah,2bh,13h,5ch,0a4h,8ch,0a6h,7ah,0b1h,21h,0c2h,96h,0b5h ; 2427
        db 0e3h,56h,0ceh,7ch,9fh,5ch,0e3h,8eh,0eeh,0aeh,0d1h,0abh,84h,0eh,6dh,6fh ; 2437
        db 59h,6ch,26h,9bh,5eh,0b5h,60h,0dfh,40h,0ceh,05h,0b8h,7bh,47h,0b6h,0a2h ; 2447
        db 1ah,4ch,47h,0e7h,0c2h,0f5h,0d6h,4eh,0f1h,4ch,0aeh,87h,1ah,0a5h,4bh,7dh ; 2457
        db 49h,47h,0cfh,0ech,9bh,0d6h,0f0h,7ah,48h,8eh,79h,08h,13h,0f1h,3dh,0d9h ; 2467
        db 72h,10h,19h,0f6h,0b0h,70h,0f7h,92h,0f2h,5dh,0c8h,0f2h,96h,26h,6fh,49h ; 2477
        db 24h,0fdh,0c8h,69h,2ch,0dh,02h,0edh,14h,50h,0e8h,0e2h,0d3h,4bh,5eh,0aeh ; 2487
        db 6eh,93h,5fh,14h,50h,0f5h,0e6h,0bfh,18h,0fdh,7eh,80h,0c3h,0cch,4ah,0dah ; 2497
        db 0ech,0c1h,0e3h,80h,0dh,2ah,1ch,0dbh,03h,10h,99h,4dh,0c3h,75h,38h,49h ; 24A7
        db 3eh,9bh,94h,26h,36h,29h,5bh,29h,0cah,75h,5dh,0cfh,1ah,66h,26h,0e1h ; 24B7
        db 74h,4ch,7eh,26h,04h,43h,08h,04h,6dh,6bh,67h,53h,80h,9bh,0c2h,5dh ; 24C7
        db 0cch,0ach,98h,94h,0a4h,42h,0e5h,69h,22h,5ah,75h,0eah,3ah,0c8h,0d3h,0bch ; 24D7
        db 4ch,18h,0c9h,1bh,0f8h,51h,0a2h,0c4h,73h,77h,0e4h,0cch,0d6h,06h,73h,64h ; 24E7
        db 5ah,28h,0dch,6bh,93h,02h,4ah,79h,0aeh,87h,0b6h,11h,5dh,64h,0c9h,0dfh ; 24F7
        db 0b1h,94h,51h,03h,0f9h,0efh,34h,44h,1eh,81h,7ch,0c8h,8eh,09h,16h,54h ; 2507
        db 5fh,8bh,54h,32h,80h,0d9h,0eeh,0aeh,0eeh,0efh,54h,0b4h,92h,97h,0eh,6ah ; 2517
        db 02h,0a4h,4eh,3ah,3eh,96h,9ch,0a3h,9ah,26h,2bh,1eh,0feh,0cbh,12h,60h ; 2527
        db 0a9h,25h,8dh,0edh,74h,0b3h,0d6h,0c5h,81h,8ch,25h,02h,9fh,0a1h,11h,0bfh ; 2537
        db 0b5h,0c6h,5dh,7dh,0b5h,0e7h,18h,32h,0b4h,43h,0b2h,0e1h,40h,0ch,62h,97h ; 2547
        db 49h,20h,0b3h,64h,0c9h,1ah,27h,74h,00h,68h,8dh,74h,5ah,46h,0c2h,0dbh ; 2557
        db 17h,84h,0bfh,4fh,1bh,0bdh,27h,1dh,53h,0b9h,18h,96h,0fbh,99h,0b0h,0eh ; 2567
        db 0fah,9dh,0b2h,0d9h,56h,0a4h,1bh,9dh,0b1h,0b0h,0b6h,4fh,82h,8bh,66h,0fh ; 2577
        db 0bah,2ah,0e3h,8fh,4eh,08h,68h,0b9h,0eah,0c6h,73h,27h,0dbh,3eh,0c7h,0dah ; 2587
        db 0b6h,60h,0f8h,12h,2eh,0ech,9bh,18h,9eh,0d0h,0a2h,6eh,18h,0a7h,0c9h,0dfh ; 2597
        db 0b7h,39h,54h,26h,2ah,5fh,0ceh,1dh,0d5h,0fbh,0fdh,07h,0c2h,0ebh,0edh,07h ; 25A7
        db 0a6h,86h,50h,14h,9ah,0dh,5eh,00h,0dh,0fbh,1eh,0a1h,8eh,1fh,25h,0dch ; 25B7
        db 91h,68h,8eh,40h,50h,4ch,0c5h,4bh,5dh,0eh,93h,6bh,04h,0a0h,0edh,02h ; 25C7
        db 0c8h,32h,44h,26h,0beh,6fh,94h,4ch,76h,0e4h,5ch,60h,0feh,15h,62h,0eah ; 25D7
        db 3dh,0d0h,0b6h,60h,0fdh,0f5h,3fh,0b7h,0a2h,46h,7ah,26h,0ah,2ah,0e5h,6bh ; 25E7
        db 0fh,51h,0eah,11h,3ch,0c4h,0adh,0aeh,0b5h,86h,60h,0f9h,29h,7dh,88h,80h ; 25F7
        db 28h,8eh,0ach,7bh,5eh             ; 2607

;==============================================================================
; 화면 준비와 팔레트
;==============================================================================

;------------------------------------------------------------------------------
; 화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
;   쓰는 곳: start_screen_init, fatal_screen, intro_init, tilt_screen, title_init, stage_redraw 외 1곳
screen_setup:
        ld a,06h                            ; 260C  층의 앞뒤 순서
        ld (PRIORITY),a                     ; 260E  층의 앞뒤 순서
        xor a                               ; 2611
        ld (VIDMODE),a                      ; 2612  화면 켜기와 뒤집기
        ld (tick_wait),a                    ; 2615  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        call clear_screen                   ; 2618  타일맵 3장, 스프라이트, 열 스크롤을 지운다
        ld (SCR1_Y),a                       ; 261B  타일맵 1 세로 스크롤
        ld (SCR2_Y),a                       ; 261E  타일맵 2 세로 스크롤
        ld (SCR3_Y),a                       ; 2621  타일맵 3 세로 스크롤
        ld a,10h                            ; 2624
        ld (COLBANK1),a                     ; 2626  타일맵 1, 2 의 색 묶음
        ld a,32h                            ; 2629
        ld (COLBANK2),a                     ; 262B  타일맵 3 과 스프라이트의 색 묶음
        ld a,(flip)                         ; 262E  화면 뒤집기 상태
        or a                                ; 2631
        jr nz,L_2644                        ; 2632  뒤집힌 화면은 가로 스크롤 값이 다르다
        ld a,0dh                            ; 2634
        ld (SCR1_X),a                       ; 2636  타일맵 1 가로 스크롤
        ld a,16h                            ; 2639
        ld (SCR2_X),a                       ; 263B  타일맵 2 가로 스크롤
        ld (SCR3_X),a                       ; 263E  타일맵 3 가로 스크롤
        jp L_2651                           ; 2641
L_2644:
        ld a,0fdh                           ; 2644
        ld (SCR1_X),a                       ; 2646
        ld a,0f5h                           ; 2649
        ld (SCR2_X),a                       ; 264B
        ld (SCR3_X),a                       ; 264E
L_2651:
        ld a,(gfx_set)                      ; 2651  현재 불러온 그림 묶음
        or a                                ; 2654
        jp z,load_gfx_game                  ; 2655  게임용 그림 12KB
        dec a                               ; 2658
        jp z,load_gfx_title                 ; 2659  제목용 그림 12KB

; 게임용 그림 12KB (그림 롬 0000h~2FFFh)
load_gfx_game:
        ld hl,0000h                         ; 265C
        ld (GFX_ADDR),hl                    ; 265F  그림 롬 읽기 주소
        ld de,CHRAM                         ; 2662  글자 모양 램
        ld bc,0030h                         ; 2665
L_2668:
        ld a,(GFX_DATA)                     ; 2668  그림 롬에서 한 바이트 읽기
        ld (de),a                           ; 266B
        inc de                              ; 266C
        djnz L_2668                         ; 266D
        dec c                               ; 266F
        jp nz,L_2668                        ; 2670
        jp screen_setup_end                 ; 2673  팔레트를 넣는 상태로 두고 한 번 기다린다

; 제목용 그림 12KB (그림 롬 3000h~5FFFh)
load_gfx_title:
        ld hl,3000h                         ; 2676
        ld (GFX_ADDR),hl                    ; 2679  그림 롬 읽기 주소
        ld de,CHRAM                         ; 267C  글자 모양 램
        ld bc,0030h                         ; 267F
L_2682:
        ld a,(GFX_DATA)                     ; 2682  그림 롬에서 한 바이트 읽기
        ld (de),a                           ; 2685
        inc de                              ; 2686
        djnz L_2682                         ; 2687
        dec c                               ; 2689
        jp nz,L_2682                        ; 268A

; 팔레트를 넣는 상태로 두고 한 번 기다린다
screen_setup_end:
        ld a,07h                            ; 268D
        ld (screen_mode),a                  ; 268F  화면 상태 번호
        ld a,01h                            ; 2692
        ld (frames_per_tick),a              ; 2694  게임 한 틱에 쓰는 화면 주사 횟수
        call tick_restart                   ; 2697  한 틱의 남은 시간을 새로 센다
        call wait_tick                      ; 269A  다음 틱까지 기다린다
        ret                                 ; 269D

;------------------------------------------------------------------------------
; 타일맵 3장, 스프라이트, 열 스크롤을 지운다
;   쓰는 곳: screen_setup
clear_screen:
        ld hl,VRAM_TXT                      ; 269E  타일맵 1
        ld bc,000ch                         ; 26A1
L_26A4:
        ld (hl),00h                         ; 26A4
        inc hl                              ; 26A6
        djnz L_26A4                         ; 26A7
        dec c                               ; 26A9
        jp nz,L_26A4                        ; 26AA
        ld hl,SPRRAM                        ; 26AD  스프라이트 램
        ld b,80h                            ; 26B0
L_26B2:
        ld (hl),00h                         ; 26B2
        inc hl                              ; 26B4
        djnz L_26B2                         ; 26B5
        ld hl,COLSCR                        ; 26B7  열마다의 세로 스크롤
        ld b,60h                            ; 26BA
L_26BC:
        ld (hl),00h                         ; 26BC
        inc hl                              ; 26BE
        djnz L_26BC                         ; 26BF
        ret                                 ; 26C1

;------------------------------------------------------------------------------
; 한 틱의 남은 시간을 새로 센다
;   쓰는 곳: screen_setup_end, insert_coin_draw, start_screen, intro_init, tilt, title 외 2곳
tick_restart:
        ld a,(frames_per_tick)              ; 26C2  게임 한 틱에 쓰는 화면 주사 횟수
        dec a                               ; 26C5
        ld (frame_countdown),a              ; 26C6  다음 틱까지 남은 화면 주사 횟수
        ret                                 ; 26C9

;------------------------------------------------------------------------------
; 팔레트를 넣는다(화면 주사 때)
;   쓰는 곳: vbl_mode7
palette_load:
        ld a,(gfx_set)                      ; 26CA  현재 불러온 그림 묶음
        or a                                ; 26CD
        jr z,L_26D3                         ; 26CE
        dec a                               ; 26D0
        jr z,palette_title                  ; 26D1  제목용 팔레트
L_26D3:
        ld hl,tbl_palette                   ; 26D3  게임용 팔레트 네 벌
        ld a,(demo_mode)                    ; 26D6  데모 상태
        or a                                ; 26D9
        jr nz,L_26EE                        ; 26DA  데모는 늘 첫째 팔레트
        ; 라운드마다 건물 색이 바뀐다: (라운드 - 시작 라운드)를 4로 나눈 나머지가 팔레트 번호
        ld a,(dsw3)                         ; 26DC  딥스위치 3
        ld b,a                              ; 26DF
        ld a,(round)                        ; 26E0  현재 라운드
        sub b                               ; 26E3
        and 03h                             ; 26E4
        rrca                                ; 26E6
        rrca                                ; 26E7  x 128 바이트
        ex de,hl                            ; 26E8
        ld h,00h                            ; 26E9
        ld l,a                              ; 26EB
        add hl,hl                           ; 26EC
        add hl,de                           ; 26ED
L_26EE:
        ld de,PALETTE                       ; 26EE  팔레트 램
        ld bc,0080h                         ; 26F1
        ldir                                ; 26F4
        xor a                               ; 26F6
        ld (tick_wait),a                    ; 26F7  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ret                                 ; 26FA

; 제목용 팔레트
palette_title:
        ld hl,tbl_palette_title             ; 26FB  제목 화면의 팔레트
        jr L_26EE                           ; 26FE

;==============================================================================
; 스테이지 준비
;==============================================================================

;------------------------------------------------------------------------------
; 전등, 문, 지하 통로, 스크롤을 새로 정한다
;   쓰는 곳: demo_common, play_next_stage, intro_init
stage_init:
        call stage_doors                    ; 2700  전등과 문을 놓는다
        call stage_basement                 ; 2703  지하로 내려가는 엘리베이터를 통로 다섯 개 가운데서 고른다
        call stage_scroll_init              ; 2706  시작 층에 맞춰 화면을 처음부터 그린다
        ret                                 ; 2709

;------------------------------------------------------------------------------
; 전등과 문을 놓는다
;   쓰는 곳: stage_init
stage_doors:
        ld hl,lamps                         ; 270A  층별 전등
        ld b,17h                            ; 270D  8층부터 30층까지 23개 층
L_270F:
        ld (hl),03h                         ; 270F  전등 두 개가 모두 켜짐
        inc hl                              ; 2711
        djnz L_270F                         ; 2712
        ld a,02h                            ; 2714  20층은 오른쪽 전등만 있다
        ld (lamps_l20),a                    ; 2716  20층 전등
        ld hl,lamps_l11                     ; 2719  11층 전등
        ld b,05h                            ; 271C  11~15층은 전등이 없는 어두운 층
L_271E:
        ld (hl),00h                         ; 271E
        inc hl                              ; 2720
        djnz L_271E                         ; 2721
        ld de,door_exist                    ; 2723  층별로 문이 있는 자리 비트맵
        ld hl,tbl_door_exist                ; 2726  층마다 문이 있는 자리
        ld bc,001fh                         ; 2729
        ldir                                ; 272C
        ld hl,red_door                      ; 272E  층별 빨간 문의 번호
        ld b,1fh                            ; 2731
L_2733:
        ld (hl),08h                         ; 2733  빨간 문 없음
        inc hl                              ; 2735
        djnz L_2733                         ; 2736
        call stage_reddoor_low              ; 2738  1~6층의 빨간 문을 놓는다
        call stage_reddoor_high             ; 273B  8층 이상의 빨간 문을 일곱 구역으로 나누어 놓는다
        ret                                 ; 273E

;------------------------------------------------------------------------------
; 지하로 내려가는 엘리베이터를 통로 다섯 개 가운데서 고른다
;   쓰는 곳: stage_init
stage_basement:
        call rnd                            ; 273F  난수 한 바이트
        ; A0h 를 여섯 번 반씩 나누며 빼서 5로 나눈 나머지(0~4)를 얻는다
        ld c,0a0h                           ; 2742
        ld b,06h                            ; 2744
L_2746:
        cp c                                ; 2746
        jp c,L_274B                         ; 2747
        sub c                               ; 274A
L_274B:
        rrc c                               ; 274B
        djnz L_2746                         ; 274D
        ld (basement_shaft),a               ; 274F  지하로 내려가는 엘리베이터가 있는 통로 번호
        ret                                 ; 2752

;------------------------------------------------------------------------------
; 1~6층의 빨간 문을 놓는다
;   쓰는 곳: stage_doors
stage_reddoor_low:
        ld hl,tbl_reddoor_n1                ; 2753  라운드 0~8 의 1~6층 빨간 문 수
        ld b,06h                            ; 2756
        ld c,01h                            ; 2758
        call reddoor_place                  ; 275A  C층부터 B층 사이에 빨간 문을 라운드에 맞는 개수만큼 놓는다
        ld a,(round)                        ; 275D  현재 라운드
        cp 02h                              ; 2760  처음 두 라운드(0, 1)는 그대로
        ret c                               ; 2762
        cp 04h                              ; 2763  라운드 4 이상
        jr c,stage_reddoor_same             ; 2765  라운드 2, 3: 아래층 빨간 문 두 개를 같은 쪽에 놓는다
        ; 라운드 4부터: 아래층 빨간 문 두 개를 건물의 서로 반대쪽에 놓는다
        ld hl,red_door                      ; 2767  층별 빨간 문의 번호
        call reddoor_next                   ; 276A  다음 빨간 문을 찾는다
        ld b,a                              ; 276D
        call reddoor_next                   ; 276E
        dec hl                              ; 2771
        ld a,07h                            ; 2772
        sub b                               ; 2774
        ld (hl),a                           ; 2775
        ret                                 ; 2776

; 라운드 2, 3: 아래층 빨간 문 두 개를 같은 쪽에 놓는다
stage_reddoor_same:
        ld hl,red_door                      ; 2777  층별 빨간 문의 번호
        call reddoor_next                   ; 277A  다음 빨간 문을 찾는다
        ld b,a                              ; 277D
        call reddoor_next                   ; 277E
        dec hl                              ; 2781
        ld (hl),a                           ; 2782
        ret                                 ; 2783

;------------------------------------------------------------------------------
; 다음 빨간 문을 찾는다(A = 문 번호, HL = 그다음 층)
;   쓰는 곳: stage_reddoor_low, stage_reddoor_same
reddoor_next:
        ld a,(hl)                           ; 2784
        inc hl                              ; 2785
        cp 08h                              ; 2786
        jr nc,reddoor_next                  ; 2788
        ret                                 ; 278A

;------------------------------------------------------------------------------
; 8층 이상의 빨간 문을 일곱 구역으로 나누어 놓는다
;   쓰는 곳: stage_doors
stage_reddoor_high:
        ld hl,tbl_reddoor_n2                ; 278B  8층의 빨간 문 수
        ld b,08h                            ; 278E  8층
        ld c,08h                            ; 2790
        call reddoor_place                  ; 2792  C층부터 B층 사이에 빨간 문을 라운드에 맞는 개수만큼 놓는다
        ld hl,tbl_reddoor_n3                ; 2795  9~11층의 빨간 문 수
        ld b,0bh                            ; 2798  9~11층
        ld c,09h                            ; 279A
        call reddoor_place                  ; 279C
        ld hl,tbl_reddoor_n4                ; 279F  12~14층의 빨간 문 수
        ld b,0eh                            ; 27A2  12~14층
        ld c,0ch                            ; 27A4
        call reddoor_place                  ; 27A6
        ld hl,tbl_reddoor_n5                ; 27A9  15~17층의 빨간 문 수
        ld b,11h                            ; 27AC  15~17층
        ld c,0fh                            ; 27AE
        call reddoor_place                  ; 27B0
        ld hl,tbl_reddoor_n6                ; 27B3  18~20층의 빨간 문 수
        ld b,14h                            ; 27B6  18~20층
        ld c,12h                            ; 27B8
        call reddoor_place                  ; 27BA
        ld hl,tbl_reddoor_n7                ; 27BD  21~25층의 빨간 문 수
        ld b,19h                            ; 27C0  21~25층
        ld c,15h                            ; 27C2
        call reddoor_place                  ; 27C4
        ld hl,tbl_reddoor_n8                ; 27C7  26~30층의 빨간 문 수
        ld b,1eh                            ; 27CA  26~30층
        ld c,1ah                            ; 27CC
        call reddoor_place                  ; 27CE
        ret                                 ; 27D1

;------------------------------------------------------------------------------
; C층부터 B층 사이에 빨간 문을 라운드에 맞는 개수만큼 놓는다
;   쓰는 곳: stage_reddoor_low, stage_reddoor_high
reddoor_place:
        ld a,(round)                        ; 27D2  현재 라운드
        ld e,a                              ; 27D5
        cp 09h                              ; 27D6  개수 표는 라운드 8 까지
        jr c,L_27DC                         ; 27D8
        ld e,08h                            ; 27DA
L_27DC:
        ld d,00h                            ; 27DC
        add hl,de                           ; 27DE
        ld d,(hl)                           ; 27DF
        ld a,d                              ; 27E0
        or a                                ; 27E1
        ret z                               ; 27E2  0 개
        ld a,b                              ; 27E3
        sub c                               ; 27E4
        ld b,a                              ; 27E5
        inc b                               ; 27E6

; 빨간 문이 아직 없는 층을 골라 한 개 놓는다
reddoor_place_one:
        push de                             ; 27E7
L_27E8:
        call rnd_b                          ; 27E8  0~B-1 난수
        add a,c                             ; 27EB
        ld e,a                              ; 27EC
        ld d,00h                            ; 27ED
        ld hl,red_door                      ; 27EF  층별 빨간 문의 번호
        add hl,de                           ; 27F2
        ld a,(hl)                           ; 27F3
        cp 08h                              ; 27F4  이미 있는 층이면 다시 고른다
        jr c,L_27E8                         ; 27F6
        push hl                             ; 27F8
        ; 층마다 두 후보 가운데 하나를 고른다
        ld hl,tbl_reddoor_pos               ; 27F9  층마다 빨간 문이 될 수 있는 문 번호 두 개
        add hl,de                           ; 27FC
        add hl,de                           ; 27FD
        call rnd                            ; 27FE  난수 한 바이트
        and 01h                             ; 2801
        jr nz,L_2806                        ; 2803
        inc hl                              ; 2805
L_2806:
        pop de                              ; 2806
        ld a,(hl)                           ; 2807
        ld (de),a                           ; 2808
        pop de                              ; 2809
        dec d                               ; 280A
        jr nz,reddoor_place_one             ; 280B
        ret                                 ; 280D

;------------------------------------------------------------------------------
; 층마다 문이 있는 자리(비트7 = 0번 문, 비트0 = 7번 문). 0층부터 30층
tbl_door_exist:
        db 00000000b                        ; 280E
        db 10000001b                        ; 280F
        db 10000001b                        ; 2810
        db 10000001b                        ; 2811
        db 10000001b                        ; 2812
        db 10000001b                        ; 2813
        db 10000001b                        ; 2814
        db 00000000b                        ; 2815
        db 01111110b                        ; 2816
        db 01111110b                        ; 2817
        db 01100110b                        ; 2818
        db 01100110b                        ; 2819
        db 11100110b                        ; 281A
        db 01111110b                        ; 281B
        db 01111111b                        ; 281C
        db 01100111b                        ; 281D
        db 11100110b                        ; 281E
        db 01100110b                        ; 281F
        db 01111110b                        ; 2820
        db 01100110b                        ; 2821
        db 01100110b                        ; 2822
        db 01100110b                        ; 2823
        db 01100110b                        ; 2824
        db 01100110b                        ; 2825
        db 01100110b                        ; 2826
        db 01100110b                        ; 2827
        db 01100110b                        ; 2828
        db 01100110b                        ; 2829
        db 01100110b                        ; 282A
        db 01100110b                        ; 282B
        db 01100110b                        ; 282C

;------------------------------------------------------------------------------
; 라운드 0~8 의 1~6층 빨간 문 수
tbl_reddoor_n1:
        db 00h,01h,02h,02h,02h,02h,03h,04h,05h ; 282D

;------------------------------------------------------------------------------
; 8층의 빨간 문 수
tbl_reddoor_n2:
        db 00h,00h,00h,01h,01h,01h,01h,01h,01h ; 2836

;------------------------------------------------------------------------------
; 9~11층의 빨간 문 수
tbl_reddoor_n3:
        db 02h,02h,02h,01h,01h,02h,01h,01h,01h ; 283F

;------------------------------------------------------------------------------
; 12~14층의 빨간 문 수
tbl_reddoor_n4:
        db 01h,01h,01h,01h,01h,01h,01h,01h,01h ; 2848

;------------------------------------------------------------------------------
; 15~17층의 빨간 문 수
tbl_reddoor_n5:
        db 01h,01h,01h,01h,01h,01h,01h,01h,01h ; 2851

;------------------------------------------------------------------------------
; 18~20층의 빨간 문 수
tbl_reddoor_n6:
        db 01h,01h,01h,01h,01h,01h,01h,01h,01h ; 285A

;------------------------------------------------------------------------------
; 21~25층의 빨간 문 수
tbl_reddoor_n7:
        db 00h,00h,00h,01h,01h,01h,01h,01h,00h ; 2863

;------------------------------------------------------------------------------
; 26~30층의 빨간 문 수
tbl_reddoor_n8:
        db 00h,00h,00h,00h,01h,01h,01h,00h,00h ; 286C

;------------------------------------------------------------------------------
; 층마다 빨간 문이 될 수 있는 문 번호 두 개(0층부터)
tbl_reddoor_pos:
        db 00h,00h                          ; 2875
        db 00h,07h                          ; 2877
        db 00h,07h                          ; 2879
        db 00h,07h                          ; 287B
        db 00h,07h                          ; 287D
        db 00h,07h                          ; 287F
        db 00h,07h                          ; 2881
        db 00h,00h                          ; 2883
        db 02h,05h                          ; 2885
        db 03h,04h                          ; 2887
        db 02h,05h                          ; 2889
        db 01h,06h                          ; 288B
        db 00h,05h                          ; 288D
        db 02h,04h                          ; 288F
        db 01h,05h                          ; 2891
        db 02h,06h                          ; 2893
        db 01h,05h                          ; 2895
        db 02h,05h                          ; 2897
        db 03h,04h                          ; 2899
        db 02h,05h                          ; 289B
        db 01h,06h                          ; 289D
        db 01h,05h                          ; 289F
        db 02h,06h                          ; 28A1
        db 01h,05h                          ; 28A3
        db 02h,06h                          ; 28A5
        db 01h,05h                          ; 28A7
        db 02h,06h                          ; 28A9
        db 01h,05h                          ; 28AB
        db 02h,06h                          ; 28AD
        db 01h,05h                          ; 28AF
        db 02h,06h                          ; 28B1

;------------------------------------------------------------------------------
; 시작 층에 맞춰 화면을 처음부터 그린다
;   쓰는 곳: stage_init, stage_redraw
stage_scroll_init:
        call scroll_init                    ; 28B3  스크롤 값을 시작 층에 맞춘다
        call map_draw_all                   ; 28B6  지도 31줄을 한꺼번에 그린다
        call scroll_calc                    ; 28B9  화면 위아래 끝의 건물 높이를 계산한다:  x 8
        call walls_make_f0                  ; 28BC  지하층의 벽 표를 램에 만든다
        ret                                 ; 28BF

;------------------------------------------------------------------------------
; 스크롤 값을 시작 층에 맞춘다
;   쓰는 곳: stage_scroll_init
scroll_init:
        ld hl,scroll_fine                   ; 28C0  세로 스크롤의 화소 단위 나머지
        ld (hl),00h                         ; 28C3
        inc hl                              ; 28C5
        ld (hl),00h                         ; 28C6
        inc hl                              ; 28C8
        ld a,(start_floor)                  ; 28C9  시작하거나 되살아날 층
        ld b,a                              ; 28CC
        dec a                               ; 28CD
        dec a                               ; 28CE
        ld (hl),a                           ; 28CF  화면 맨 아래는 시작 층보다 두 층 아래
        inc hl                              ; 28D0
        inc hl                              ; 28D1
        ; 열 스크롤 = (31 - 층) x 48
        ld a,1fh                            ; 28D2
        sub b                               ; 28D4
        ld b,a                              ; 28D5
        add a,b                             ; 28D6
        add a,b                             ; 28D7
        add a,a                             ; 28D8
        add a,a                             ; 28D9
        add a,a                             ; 28DA
        add a,a                             ; 28DB
        ld (hl),a                           ; 28DC
        ret                                 ; 28DD

;------------------------------------------------------------------------------
; 지도 31줄을 한꺼번에 그린다
;   쓰는 곳: stage_scroll_init
map_draw_all:
        ld hl,(scroll_row)                  ; 28DE  화면 맨 아래 줄이 그 층의 몇째 타일 줄인지
        ld a,0ffh                           ; 28E1  위로 가는 것처럼 꾸며서 통로 구멍까지 그리게 한다
        ld (scroll_delta),a                 ; 28E3  이번 틱에 화면이 움직인 양
        push hl                             ; 28E6
        ld b,1fh                            ; 28E7
L_28E9:
        push bc                             ; 28E9
        ld hl,(scroll_row)                  ; 28EA
        ld b,h                              ; 28ED
        ld c,l                              ; 28EE
        call maprow_load                    ; 28EF  건물 지도 한 줄을 그림 롬에서 읽는다
        ld hl,(maprow_vram)                 ; 28F2  새로 드러난 지도 한 줄을 쓸 화면 메모리 주소
        ex de,hl                            ; 28F5
        ld hl,maprow_buf                    ; 28F6  새로 드러난 지도 한 줄의 임시 저장소
        ld bc,0020h                         ; 28F9
        ldir                                ; 28FC
        pop bc                              ; 28FE
        ld hl,(scroll_row)                  ; 28FF
        inc l                               ; 2902
        ld a,l                              ; 2903
        sub 06h                             ; 2904
        jp nz,L_290B                        ; 2906
        ld l,a                              ; 2909
        inc h                               ; 290A
L_290B:
        ld (scroll_row),hl                  ; 290B
        djnz L_28E9                         ; 290E
        pop hl                              ; 2910
        ld (scroll_row),hl                  ; 2911
        ld hl,COLSCR+020h                   ; 2914  열 스크롤 +20
        ld b,20h                            ; 2917
        ld a,(scroll_colval)                ; 2919  타일맵 세로 스크롤 레지스터에 줄 값
L_291C:
        ld (hl),a                           ; 291C
        inc hl                              ; 291D
        djnz L_291C                         ; 291E
        ret                                 ; 2920

;------------------------------------------------------------------------------
; 화면 위아래 끝의 건물 높이를 계산한다: ((층 + 1) x 6 + 줄) x 8
;   쓰는 곳: stage_scroll_init
scroll_calc:
        ld bc,scroll_floor                  ; 2921  화면 맨 아래에 걸린 층 번호
        ld h,00h                            ; 2924
        ld a,(bc)                           ; 2926
        ld l,a                              ; 2927
        inc l                               ; 2928
        ld d,h                              ; 2929
        ld e,l                              ; 292A
        add hl,de                           ; 292B
        add hl,de                           ; 292C
        add hl,hl                           ; 292D
        dec bc                              ; 292E
        ld a,(bc)                           ; 292F
        ld e,a                              ; 2930
        add hl,de                           ; 2931
        add hl,hl                           ; 2932
        add hl,hl                           ; 2933
        add hl,hl                           ; 2934
        ld (scroll_bottom),hl               ; 2935  화면 맨 아래의 건물 높이
        ld de,00dfh                         ; 2938
        add hl,de                           ; 293B
        ld (scroll_top),hl                  ; 293C  화면 맨 위의 건물 높이
        ret                                 ; 293F

;==============================================================================
; 동전 넣기 안내
;==============================================================================

; INSERT COIN 화면을 보여 주고 동전을 기다린다
insert_coin_screen:
        call insert_coin_draw               ; 2940  안내 화면을 그린다

; 크레딧이 생기거나 시간이 다 될 때까지
insert_coin_wait:
        call wait_tick                      ; 2943  다음 틱까지 기다린다
        ld a,(credits)                      ; 2946  크레딧 수
        or a                                ; 2949
        ret nz                              ; 294A
        ld hl,coin_cnt_a                    ; 294B  왼쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ld a,(hl)                           ; 294E
        inc hl                              ; 294F
        or (hl)                             ; 2950
        jr nz,insert_coin_wait              ; 2951  요금이 모자란 동전이 들어 있으면 시간이 줄지 않는다
        ld hl,(wait_cnt)                    ; 2953  안내 화면의 남은 시간
        dec hl                              ; 2956
        ld (wait_cnt),hl                    ; 2957
        ld a,h                              ; 295A
        or l                                ; 295B
        jr nz,insert_coin_wait              ; 295C
        ret                                 ; 295E

;------------------------------------------------------------------------------
; 안내 화면을 그린다
;   쓰는 곳: insert_coin_screen
insert_coin_draw:
        xor a                               ; 295F
        ld (tick_wait),a                    ; 2960  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ld (VIDMODE),a                      ; 2963  화면 켜기와 뒤집기
        ld hl,VRAM_TXT                      ; 2966  타일맵 1
        ld c,0ch                            ; 2969
L_296B:
        ld b,a                              ; 296B
L_296C:
        ld (hl),a                           ; 296C
        inc hl                              ; 296D
        djnz L_296C                         ; 296E
        dec c                               ; 2970
        jr nz,L_296B                        ; 2971
        call status_top                     ; 2973  화면 위의 점수 줄과 아래의 크레딧 줄을 만든다
        call score_line                     ; 2976  점수 줄 26글자를 화면에 옮긴다
        call show_credit                    ; 2979  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        call coin_text                      ; 297C  요금 안내를 찍는다
        ld hl,012ch                         ; 297F  300번(5초)
        ld (wait_cnt),hl                    ; 2982  안내 화면의 남은 시간
        ld a,09h                            ; 2985
        ld (screen_mode),a                  ; 2987  화면 상태 번호
        call tick_restart                   ; 298A  한 틱의 남은 시간을 새로 센다
        ret                                 ; 298D

;------------------------------------------------------------------------------
; 요금 안내를 찍는다
;   쓰는 곳: insert_coin_draw
coin_text:
        ld hl,txt_insert_coin               ; 298E  안내 문구
        ld de,VRAM_TXT+189h                 ; 2991  타일맵1(글자) 12행 9열
        call print                          ; 2994  FF 가 나올 때까지 글자를 찍는다
        ld a,(dsw3)                         ; 2997  딥스위치 3
        bit 4,a                             ; 299A  딥스위치 3 의 비트4: 요금 안내를 줄여서 보여 준다
        ret nz                              ; 299C
        bit 7,a                             ; 299D  비트7: 투입구 한쪽만 쓴다
        jr nz,coin_text_one                 ; 299F  투입구 하나만 쓸 때의 안내
        ld hl,txt_left_slot                 ; 29A1  왼쪽 투입구
        ld de,VRAM_TXT+1eah                 ; 29A4  타일맵1(글자) 15행 10열
        call print                          ; 29A7
        ld hl,(coinage_a)                   ; 29AA  왼쪽 투입구 요금
        ld de,VRAM_TXT+228h                 ; 29AD  타일맵1(글자) 17행 8열
        call coin_text_line                 ; 29B0  "n COIN m CREDIT" 한 줄을 찍는다
        ld hl,txt_right_slot                ; 29B3  오른쪽 투입구
        ld de,VRAM_TXT+289h                 ; 29B6  타일맵1(글자) 20행 9열
        call print                          ; 29B9
        ld hl,(coinage_b)                   ; 29BC  오른쪽 투입구 요금
        ld de,VRAM_TXT+2c8h                 ; 29BF  타일맵1(글자) 22행 8열
        call coin_text_line                 ; 29C2
        ret                                 ; 29C5

; 투입구 하나만 쓸 때의 안내
coin_text_one:
        ld hl,(coinage_a)                   ; 29C6  왼쪽 투입구 요금
        ld de,VRAM_TXT+228h                 ; 29C9  타일맵1(글자) 17행 8열
        call coin_text_line                 ; 29CC  "n COIN m CREDIT" 한 줄을 찍는다
        ret                                 ; 29CF

;------------------------------------------------------------------------------
; "n COIN(S) m CREDIT(S)" 한 줄을 찍는다
;   쓰는 곳: coin_text, coin_text_one
coin_text_line:
        ld b,h                              ; 29D0
        ld c,l                              ; 29D1
        ld a,c                              ; 29D2
        or 10h                              ; 29D3  숫자 타일
        ld (de),a                           ; 29D5
        inc de                              ; 29D6
        inc de                              ; 29D7
        ld hl,txt_coin                      ; 29D8  동전
        call print                          ; 29DB  FF 가 나올 때까지 글자를 찍는다
        dec c                               ; 29DE
        jr z,L_29E4                         ; 29DF  하나면 S 를 붙이지 않는다
        ld a,2dh                            ; 29E1  S
        ld (de),a                           ; 29E3
L_29E4:
        inc de                              ; 29E4
        inc de                              ; 29E5
        inc de                              ; 29E6
        ld a,b                              ; 29E7
        or 10h                              ; 29E8
        ld (de),a                           ; 29EA
        inc de                              ; 29EB
        inc de                              ; 29EC
        ld hl,txt_credit                    ; 29ED  크레딧
        call print                          ; 29F0  FF 가 나올 때까지 글자를 찍는다
        dec b                               ; 29F3
        ret z                               ; 29F4
        ld a,2dh                            ; 29F5
        ld (de),a                           ; 29F7
        ret                                 ; 29F8

;------------------------------------------------------------------------------
; FF 가 나올 때까지 글자를 찍는다(HL = 문구, DE = 화면 자리)
;   쓰는 곳: show_free_play, coin_text, coin_text_line, start_text, lives_no_hit, tilt 외 3곳
print:
        ld a,(hl)                           ; 29F9
        cp 0ffh                             ; 29FA
        ret z                               ; 29FC
        ld (de),a                           ; 29FD
        inc hl                              ; 29FE
        inc de                              ; 29FF
        jr print                            ; 2A00

;------------------------------------------------------------------------------
; 안내 문구
txt_insert_coin:
        db 2ch,25h,2dh,1eh,1fh,31h,00h,00h,00h,2eh,2fh,2ch,25h,07h,2dh,08h ; 2A02  "INSERT   COIN(S)"
        db 0ffh                             ; 2A12  ""

;------------------------------------------------------------------------------
; 왼쪽 투입구
txt_left_slot:
        db 1bh,1eh,27h,31h,00h,2eh,2fh,2ch,25h,00h,2dh,1bh,2fh,31h,0ffh ; 2A13  "LEFT COIN SLOT"

;------------------------------------------------------------------------------
; 오른쪽 투입구
txt_right_slot:
        db 1fh,2ch,28h,2bh,31h,00h,2eh,2fh,2ch,25h,00h,2dh,1bh,2fh,31h,0ffh ; 2A22  "RIGHT COIN SLOT"

;------------------------------------------------------------------------------
; 동전
txt_coin:
        db 2eh,2fh,2ch,25h,0ffh             ; 2A32  "COIN"

;------------------------------------------------------------------------------
; 크레딧
txt_credit:
        db 2eh,1fh,1eh,30h,2ch,31h,0ffh     ; 2A37  "CREDIT"

;==============================================================================
; 스테이지 변수와 엘리베이터 준비
;==============================================================================

;------------------------------------------------------------------------------
; 스테이지마다 새로 정하는 값
;   쓰는 곳: demo_common, play_next_stage, intro_init
stage_vars:
        ld hl,0000h                         ; 2A3E
        ld (stage_time),hl                  ; 2A41  스테이지 경과 시간의 아래 바이트
        ld a,04h                            ; 2A44  한 틱 = 화면 주사 4번(초당 15틱)
        ld (tick_speed),a                   ; 2A46  한 틱의 화면 주사 횟수 원본
        ; 적 총알의 속도 = 6 + 라운드/4, 최대 8
        ld a,(round)                        ; 2A49  현재 라운드
        srl a                               ; 2A4C
        srl a                               ; 2A4E
        add a,06h                           ; 2A50
        cp 08h                              ; 2A52
        jr c,L_2A58                         ; 2A54
        ld a,08h                            ; 2A56
L_2A58:
        ld (bullet_speed),a                 ; 2A58  적 총알의 속도
        ld a,46h                            ; 2A5B  문 안에 머무는 시간 70틱
        ld (door_stay),a                    ; 2A5D  문 안에 머무는 시간
        xor a                               ; 2A60
        ld (shot_alert),a                   ; 2A61  주인공이 총을 쏜 뒤 적들이 경계하는 남은 시간
        ret                                 ; 2A64

;------------------------------------------------------------------------------
; 엘리베이터를 처음 상태로 만든다
;   쓰는 곳: demo_common, play_next_stage, intro_init
elev_init:
        call elev_pick_double               ; 2A65  0~6번 엘리베이터 가운데 두 대를 골라 2단으로 만든다

;------------------------------------------------------------------------------
; 2단 여부는 그대로 두고 나머지를 다시 만든다(되살아날 때)
;   쓰는 곳: stage_redraw
elev_init2:
        call elev_init_all                  ; 2A68  엘리베이터 구조체를 채운다
        call edraw_init                     ; 2A6B  엘리베이터 그리기 상태를 만든다
        call edraw_init_pos                 ; 2A6E  지금 높이와 움직일 수 있는 범위를 화소로 넣는다
        call edraw_all                      ; 2A71  보이는 엘리베이터를 모두 그린다
        ret                                 ; 2A74

;------------------------------------------------------------------------------
; 0~6번 엘리베이터 가운데 두 대를 골라 2단으로 만든다
;   쓰는 곳: elev_init
elev_pick_double:
        ld b,0bh                            ; 2A75
        ld hl,elev_double0                  ; 2A77  첫 엘리베이터가 2단인지
        ld de,0008h                         ; 2A7A
L_2A7D:
        ld (hl),00h                         ; 2A7D
        add hl,de                           ; 2A7F
        djnz L_2A7D                         ; 2A80
        ld b,02h                            ; 2A82
L_2A84:
        call rnd7                           ; 2A84  0~6 난수
        ld h,00h                            ; 2A87
        ld l,a                              ; 2A89
        add hl,hl                           ; 2A8A
        add hl,hl                           ; 2A8B
        add hl,hl                           ; 2A8C
        ld de,elev_double0                  ; 2A8D  첫 엘리베이터가 2단인지
        add hl,de                           ; 2A90
        ld a,(hl)                           ; 2A91
        or a                                ; 2A92
        jp nz,L_2A84                        ; 2A93  이미 고른 것이면 다시
        inc (hl)                            ; 2A96
        djnz L_2A84                         ; 2A97
        ret                                 ; 2A99

;------------------------------------------------------------------------------
; 엘리베이터 구조체를 채운다
;   쓰는 곳: elev_init2
elev_init_all:
        call elev_init_range                ; 2A9A  다닐 수 있는 층의 범위를 넣는다
        call elev_init_x                    ; 2A9D  통로의 좌우 x 를 넣는다
        call elev_init_floor                ; 2AA0  시작 층 근처에서 난수로 처음 위치를 정한다
        call elev_clear_cmds                ; 2AA3  모든 명령 칸을 '없음'으로 되돌린다
        call elev_init_ctl                  ; 2AA6  처음 방향을 난수로 정하고 20틱 쉬게 한다
        ret                                 ; 2AA9

;------------------------------------------------------------------------------
; 다닐 수 있는 층의 범위를 넣는다
;   쓰는 곳: elev_init_all
elev_init_range:
        ld ix,elev                          ; 2AAA  엘리베이터 11대
        ld de,tbl_elev_range                ; 2AAE  엘리베이터 0~10 의 맨 아래층과 맨 위층
        ld b,00h                            ; 2AB1
L_2AB3:
        ld a,(de)                           ; 2AB3
        ld (ix+ELV_BOT),a                   ; 2AB4  다닐 수 있는 맨 아래층
        inc de                              ; 2AB7
        ld a,(de)                           ; 2AB8
        ld (ix+ELV_TOP),a                   ; 2AB9  다닐 수 있는 맨 위층
        inc de                              ; 2ABC
        ld a,(basement_shaft)               ; 2ABD  지하로 내려가는 엘리베이터가 있는 통로 번호
        inc a                               ; 2AC0
        cp b                                ; 2AC1
        jp nz,L_2AC8                        ; 2AC2
        dec (ix+ELV_BOT)                    ; 2AC5  지하 통로의 엘리베이터는 한 층 더(지하까지) 내려간다
L_2AC8:
        push bc                             ; 2AC8
        ld bc,0008h                         ; 2AC9
        add ix,bc                           ; 2ACC
        pop bc                              ; 2ACE
        inc b                               ; 2ACF
        ld a,b                              ; 2AD0
        cp 0bh                              ; 2AD1
        jp nz,L_2AB3                        ; 2AD3
        ret                                 ; 2AD6

;------------------------------------------------------------------------------
; 엘리베이터 0~10 의 맨 아래층과 맨 위층
tbl_elev_range:
        db 07h,0bh                          ; 2AD7
        db 01h,06h                          ; 2AD9
        db 01h,07h                          ; 2ADB
        db 01h,05h                          ; 2ADD
        db 01h,07h                          ; 2ADF
        db 01h,07h                          ; 2AE1
        db 07h,0dh                          ; 2AE3
        db 0dh,0fh                          ; 2AE5
        db 0ah,0ch                          ; 2AE7
        db 0fh,11h                          ; 2AE9
        db 13h,1fh                          ; 2AEB

;------------------------------------------------------------------------------
; 통로의 좌우 x 를 넣는다(너비 21화소)
;   쓰는 곳: elev_init_all
elev_init_x:
        ld hl,elev_x0                       ; 2AED  첫 엘리베이터의 왼쪽 x
        ld de,tbl_elev_x                    ; 2AF0  엘리베이터 0~10 의 왼쪽 x
        ld b,0bh                            ; 2AF3
L_2AF5:
        push bc                             ; 2AF5
        ld a,(de)                           ; 2AF6
        ld (hl),a                           ; 2AF7
        inc de                              ; 2AF8
        inc hl                              ; 2AF9
        add a,15h                           ; 2AFA
        ld (hl),a                           ; 2AFC
        ld bc,0007h                         ; 2AFD
        add hl,bc                           ; 2B00
        pop bc                              ; 2B01
        djnz L_2AF5                         ; 2B02
        ret                                 ; 2B04

;------------------------------------------------------------------------------
; 엘리베이터 0~10 의 왼쪽 x
tbl_elev_x:
        db 11h,31h,51h,71h,91h,0b1h,0d1h,11h,71h,71h,71h ; 2B05

;------------------------------------------------------------------------------
; 시작 층 근처에서 난수로 처음 위치를 정한다
;   쓰는 곳: elev_init_all
elev_init_floor:
        ld hl,elev                          ; 2B10  엘리베이터 11대
        ld b,0bh                            ; 2B13
        ld de,0008h                         ; 2B15
L_2B18:
        ld (hl),00h                         ; 2B18
        add hl,de                           ; 2B1A
        djnz L_2B18                         ; 2B1B
        ; 6번부터 0번까지
        ld ix,elev6                         ; 2B1D  일곱째 엘리베이터
        ld c,07h                            ; 2B21
L_2B23:
        call elev_floor_range               ; 2B23  C번 엘리베이터가 화면 근처에 놓이도록 위치의 범위를 구한다
        ld a,e                              ; 2B26
        sub d                               ; 2B27
        inc a                               ; 2B28
        ld b,a                              ; 2B29
        call rnd_b                          ; 2B2A  0~B-1 난수
        add a,d                             ; 2B2D
        ld (ix+ELV_FLOOR),a                 ; 2B2E  현재 층
        ld de,0fff8h                        ; 2B31
        add ix,de                           ; 2B34
        dec c                               ; 2B36
        jr nz,L_2B23                        ; 2B37
        ; 7~10번은 같은 통로를 쓰는 짝과 늘 같은 간격으로 붙어 다닌다
        ld a,(elev_floor0)                  ; 2B39  첫 엘리베이터의 층
        add a,04h                           ; 2B3C  7번 = 0번 + 4층
        ld (elev7_floor),a                  ; 2B3E  여덟째 엘리베이터의 층
        call elev_init_center               ; 2B41  시작 층에 가운데 통로의 엘리베이터가 와 있도록 맞춘다
        ld a,(elev3_floor)                  ; 2B44  넷째 엘리베이터의 층
        add a,07h                           ; 2B47  8번 = 3번 + 7층
        ld (elev8_floor),a                  ; 2B49  아홉째 엘리베이터의 층
        add a,05h                           ; 2B4C  9번 = 8번 + 5층
        ld (elev9_floor),a                  ; 2B4E  열째 엘리베이터의 층
        add a,04h                           ; 2B51  10번 = 9번 + 4층
        ld (elev10_floor),a                 ; 2B53  열한째 엘리베이터의 층
        ret                                 ; 2B56

;------------------------------------------------------------------------------
; 시작 층에 가운데 통로의 엘리베이터가 와 있도록 맞춘다
;   주인공이 엘리베이터 없이 갇히는 일을 막는다.
;   쓰는 곳: elev_init_floor
elev_init_center:
        ld a,(start_floor)                  ; 2B57  시작하거나 되살아날 층
        cp 13h                              ; 2B5A  19층 이상: 10번 엘리베이터
        jr nc,L_2B71                        ; 2B5C
        cp 12h                              ; 2B5E  18층은 엘리베이터가 없는 층
        ret nc                              ; 2B60
        cp 0fh                              ; 2B61  15~17층: 9번 엘리베이터
        jr nc,L_2B75                        ; 2B63
        cp 0dh                              ; 2B65
        ret nc                              ; 2B67
        cp 0ah                              ; 2B68  10~12층: 8번 엘리베이터
        jr nc,L_2B79                        ; 2B6A
        cp 05h                              ; 2B6C
        jr z,L_2B7B                         ; 2B6E
        ret                                 ; 2B70
L_2B71:
        sub 10h                             ; 2B71
        jr L_2B7B                           ; 2B73
L_2B75:
        sub 0ch                             ; 2B75
        jr L_2B7B                           ; 2B77
L_2B79:
        sub 07h                             ; 2B79
L_2B7B:
        ld (elev3_floor),a                  ; 2B7B  넷째 엘리베이터의 층
        ret                                 ; 2B7E

;------------------------------------------------------------------------------
; C번 엘리베이터가 화면 근처에 놓이도록 위치의 범위(D~E)를 구한다
;   쓰는 곳: elev_init_floor
elev_floor_range:
        ld a,(scroll_floor)                 ; 2B7F  화면 맨 아래에 걸린 층 번호
        ld b,a                              ; 2B82
        ; 0번과 3번은 짝이 되는 엘리베이터 때문에 따로 계산한다
        ld a,c                              ; 2B83
        dec a                               ; 2B84
        jp z,elev_range_left                ; 2B85  0번: 7번과 함께 움직이는 것을 따진다
        cp 03h                              ; 2B88
        jp z,elev_range_mid                 ; 2B8A  3번: 18층 위에서는 10번 엘리베이터의 위치로 바꿔 계산한다

; 보통 엘리베이터: 화면 아래 끝 층과 다닐 수 있는 범위를 함께 따진다
elev_range_std:
        ld a,(ix+ELV_DBL)                   ; 2B8D  2단 엘리베이터인지
        add a,a                             ; 2B90
        add a,(ix+ELV_BOT)                  ; 2B91  다닐 수 있는 맨 아래층
        add a,02h                           ; 2B94
        ld l,a                              ; 2B96
        ld h,b                              ; 2B97
        ld a,h                              ; 2B98
        cp l                                ; 2B99
        jr nc,L_2B9E                        ; 2B9A
        ld h,l                              ; 2B9C
        ld l,a                              ; 2B9D
L_2B9E:
        ld l,(ix+ELV_TOP)                   ; 2B9E  다닐 수 있는 맨 위층
        ld a,h                              ; 2BA1
        cp l                                ; 2BA2
        jr nc,L_2BA7                        ; 2BA3
        ld h,l                              ; 2BA5
        ld l,a                              ; 2BA6
L_2BA7:
        ld a,l                              ; 2BA7
        sub 02h                             ; 2BA8
        ld d,a                              ; 2BAA
        ld a,(ix+ELV_DBL)                   ; 2BAB  2단 엘리베이터인지
        add a,a                             ; 2BAE
        add a,b                             ; 2BAF
        add a,04h                           ; 2BB0
        ld l,a                              ; 2BB2
        ld h,(ix+ELV_TOP)                   ; 2BB3  다닐 수 있는 맨 위층
        ld a,h                              ; 2BB6
        cp l                                ; 2BB7
        jr nc,L_2BBC                        ; 2BB8
        ld h,l                              ; 2BBA
        ld l,a                              ; 2BBB
L_2BBC:
        ld e,l                              ; 2BBC
        ret                                 ; 2BBD

; 3번: 18층 위에서는 10번 엘리베이터의 위치로 바꿔 계산한다
elev_range_mid:
        ld a,b                              ; 2BBE
        sub 12h                             ; 2BBF
        jp c,elev_range_std                 ; 2BC1  보통 엘리베이터: 화면 아래 끝 층과 다닐 수 있는 범위를 함께 따진다
        ld b,a                              ; 2BC4
        ld l,a                              ; 2BC5
        ld h,03h                            ; 2BC6
        ld a,h                              ; 2BC8
        cp l                                ; 2BC9
        jr nc,L_2BCE                        ; 2BCA
        ld h,l                              ; 2BCC
        ld l,a                              ; 2BCD
L_2BCE:
        ld d,h                              ; 2BCE
        ld l,b                              ; 2BCF
        ld h,0ah                            ; 2BD0
        ld a,h                              ; 2BD2
        cp l                                ; 2BD3
        jr nc,L_2BD8                        ; 2BD4
        ld h,l                              ; 2BD6
        ld l,a                              ; 2BD7
L_2BD8:
        ld a,l                              ; 2BD8
        add a,05h                           ; 2BD9
        ld e,a                              ; 2BDB
        ret                                 ; 2BDC

; 0번: 7번과 함께 움직이는 것을 따진다
elev_range_left:
        ld a,(ix+ELV_DBL)                   ; 2BDD  2단 엘리베이터인지
        add a,a                             ; 2BE0
        add a,(ix+ELV_BOT)                  ; 2BE1  다닐 수 있는 맨 아래층
        ld l,a                              ; 2BE4
        ld h,b                              ; 2BE5
        inc h                               ; 2BE6
        ld a,h                              ; 2BE7
        cp l                                ; 2BE8
        jr nc,L_2BED                        ; 2BE9
        ld h,l                              ; 2BEB
        ld l,a                              ; 2BEC
L_2BED:
        ld l,(ix+ELV_TOP)                   ; 2BED  다닐 수 있는 맨 위층
        dec l                               ; 2BF0
        dec l                               ; 2BF1
        ld a,h                              ; 2BF2
        cp l                                ; 2BF3
        jr nc,L_2BF8                        ; 2BF4
        ld h,l                              ; 2BF6
        ld l,a                              ; 2BF7
L_2BF8:
        ld d,l                              ; 2BF8
        ld a,b                              ; 2BF9
        add a,06h                           ; 2BFA
        ld l,a                              ; 2BFC
        ld h,(ix+ELV_TOP)                   ; 2BFD  다닐 수 있는 맨 위층
        ld a,h                              ; 2C00
        cp l                                ; 2C01
        jr nc,L_2C06                        ; 2C02
        ld h,l                              ; 2C04
        ld l,a                              ; 2C05
L_2C06:
        ld e,l                              ; 2C06
        ret                                 ; 2C07

;------------------------------------------------------------------------------
; 처음 방향을 난수로 정하고 20틱 쉬게 한다
;   쓰는 곳: elev_init_all
elev_init_ctl:
        ld hl,elev_ctl                      ; 2C08  통로 7개의 엘리베이터 조종값 쌍
        ld b,0bh                            ; 2C0B  7개면 되는데 11개를 써서 뒤의 명령 칸까지 채운다. 곧바로 덮이므로 문제는 없다
        call rnd                            ; 2C0D  난수 한 바이트
        ld c,a                              ; 2C10
L_2C11:
        rrc c                               ; 2C11
        ld a,c                              ; 2C13
        and 04h                             ; 2C14
        sub 02h                             ; 2C16  +2 또는 -2
        ld (hl),a                           ; 2C18
        inc hl                              ; 2C19
        ld (hl),14h                         ; 2C1A
        inc hl                              ; 2C1C
        djnz L_2C11                         ; 2C1D
        ret                                 ; 2C1F

;------------------------------------------------------------------------------
; 엘리베이터 그리기 상태를 만든다
;   쓰는 곳: elev_init2
edraw_init:
        call edraw_init_shaft               ; 2C20  통로의 위아래 끝을 넣는다
        call edraw_init_clip                ; 2C23  통로와 화면이 겹치는 범위를 구한다
        call edraw_init_dbl                 ; 2C26  2단 여부를 옮긴다
        call edraw_init_rows                ; 2C29  화면 범위를 엘리베이터 기준의 타일 줄로 바꾼다
        ret                                 ; 2C2C

;------------------------------------------------------------------------------
; 통로의 위아래 끝을 넣는다
;   쓰는 곳: edraw_init
edraw_init_shaft:
        ld ix,elevdraw                      ; 2C2D  엘리베이터 그리기 상태 11대분
        ld hl,tbl_shaft_px                  ; 2C31  엘리베이터 0~10 통로의 위 끝과 아래 끝
        ld b,00h                            ; 2C34
L_2C36:
        ld a,(hl)                           ; 2C36
        ld (ix+EDR_TOPL),a                  ; 2C37  통로 위 끝
        inc hl                              ; 2C3A
        ld a,(hl)                           ; 2C3B
        ld (ix+EDR_TOPH),a                  ; 2C3C  통로 위 끝의 위 바이트
        inc hl                              ; 2C3F
        ld e,(hl)                           ; 2C40
        inc hl                              ; 2C41
        ld d,(hl)                           ; 2C42
        inc hl                              ; 2C43
        push hl                             ; 2C44
        ld a,(basement_shaft)               ; 2C45  지하로 내려가는 엘리베이터가 있는 통로 번호
        inc a                               ; 2C48
        cp b                                ; 2C49
        jp nz,L_2C52                        ; 2C4A
        ld hl,0ffd0h                        ; 2C4D  지하 통로는 48화소 더 아래까지
        add hl,de                           ; 2C50
        ex de,hl                            ; 2C51
L_2C52:
        ld (ix+EDR_BOTL),e                  ; 2C52  통로 아래 끝
        ld (ix+EDR_BOTH),d                  ; 2C55  통로 아래 끝의 위 바이트
        pop hl                              ; 2C58
        ld de,0015h                         ; 2C59
        add ix,de                           ; 2C5C
        inc b                               ; 2C5E
        ld a,0bh                            ; 2C5F
        cp b                                ; 2C61
        jp nz,L_2C36                        ; 2C62
        ret                                 ; 2C65

;------------------------------------------------------------------------------
; 엘리베이터 0~10 통로의 위 끝과 아래 끝(화소)
tbl_shaft_px:
        dw 026fh,0184h                      ; 2C66
        dw 017fh,0064h                      ; 2C6A
        dw 01afh,0064h                      ; 2C6E
        dw 014fh,0064h                      ; 2C72
        dw 01afh,0064h                      ; 2C76
        dw 01afh,0064h                      ; 2C7A
        dw 02cfh,0184h                      ; 2C7E
        dw 032fh,02a4h                      ; 2C82
        dw 029fh,0214h                      ; 2C86
        dw 038fh,0304h                      ; 2C8A
        dw 062fh,03c4h                      ; 2C8E

;------------------------------------------------------------------------------
; 통로와 화면이 겹치는 범위를 구한다
;   쓰는 곳: edraw_init
edraw_init_clip:
        ld ix,elevdraw                      ; 2C92  엘리베이터 그리기 상태 11대분
        ld b,0bh                            ; 2C96
L_2C98:
        ld hl,(scroll_top)                  ; 2C98  화면 맨 위의 건물 높이
        ld d,(ix+EDR_TOPH)                  ; 2C9B  통로 위 끝의 위 바이트
        ld e,(ix+EDR_TOPL)                  ; 2C9E  통로 위 끝
        ld a,l                              ; 2CA1
        sub e                               ; 2CA2
        ld a,h                              ; 2CA3
        sbc a,d                             ; 2CA4
        jp p,L_2CA9                         ; 2CA5
        ex de,hl                            ; 2CA8
L_2CA9:
        ld (ix+EDR_CLIPT),e                 ; 2CA9  화면 위 끝과 통로 위 끝 가운데 낮은 쪽
        ld (ix+EDR_CLIPTH),d                ; 2CAC  위와 같은 값의 위 바이트
        ld hl,(scroll_bottom)               ; 2CAF  화면 맨 아래의 건물 높이
        ld d,(ix+EDR_BOTH)                  ; 2CB2  통로 아래 끝의 위 바이트
        ld e,(ix+EDR_BOTL)                  ; 2CB5  통로 아래 끝
        ld a,l                              ; 2CB8
        sub e                               ; 2CB9
        ld a,h                              ; 2CBA
        sbc a,d                             ; 2CBB
        jp p,L_2CC0                         ; 2CBC
        ex de,hl                            ; 2CBF
L_2CC0:
        ld (ix+EDR_CLIPB),l                 ; 2CC0  화면 아래 끝과 통로 아래 끝 가운데 높은 쪽
        ld (ix+EDR_CLIPBH),h                ; 2CC3  위와 같은 값의 위 바이트
        ex de,hl                            ; 2CC6
        ld (ix+EDR_SHOWN),01h               ; 2CC7  화면에 보이는지
        ld h,(ix+EDR_CLIPTH)                ; 2CCB  겹치는 곳이 없으면 안 보임
        ld l,(ix+EDR_CLIPT)                 ; 2CCE  화면 위 끝과 통로 위 끝 가운데 낮은 쪽
        xor a                               ; 2CD1
        sbc hl,de                           ; 2CD2
        jp nc,L_2CDA                        ; 2CD4
        dec (ix+EDR_SHOWN)                  ; 2CD7
L_2CDA:
        ld de,0015h                         ; 2CDA
        add ix,de                           ; 2CDD
        djnz L_2C98                         ; 2CDF
        ret                                 ; 2CE1

;------------------------------------------------------------------------------
; 2단 여부를 옮긴다
;   쓰는 곳: edraw_init
edraw_init_dbl:
        ld ix,elevdraw                      ; 2CE2  엘리베이터 그리기 상태 11대분
        ld iy,elev                          ; 2CE6  엘리베이터 11대
        ld b,0bh                            ; 2CEA
L_2CEC:
        ld a,(iy+ELV_DBL)                   ; 2CEC  2단 엘리베이터인지
        ld (ix+EDR_DBL),a                   ; 2CEF  2단인지
        ld de,0015h                         ; 2CF2
        add ix,de                           ; 2CF5
        ld de,0008h                         ; 2CF7
        add iy,de                           ; 2CFA
        djnz L_2CEC                         ; 2CFC
        ret                                 ; 2CFE

;------------------------------------------------------------------------------
; 화면 범위를 엘리베이터 기준의 타일 줄로 바꾼다
;   쓰는 곳: edraw_init
edraw_init_rows:
        ld ix,elev                          ; 2CFF  엘리베이터 11대
        ld iy,elevdraw                      ; 2D03  엘리베이터 그리기 상태 11대분
        ld b,0bh                            ; 2D07
L_2D09:
        push bc                             ; 2D09
        ld h,(iy+EDR_CLIPTH)                ; 2D0A  위와 같은 값의 위 바이트
        ld l,(iy+EDR_CLIPT)                 ; 2D0D  화면 위 끝과 통로 위 끝 가운데 낮은 쪽
        call edraw_px_to_row                ; 2D10  높이를 화소 나머지와 엘리베이터 바닥에서 잰 타일 줄로 나눈다
        ld (iy+EDR_TFINE),c                 ; 2D13  그릴 범위 위쪽의 화소 나머지
        ld (iy+EDR_TROW),b                  ; 2D16  그릴 범위 위쪽의 타일 줄
        ld h,(iy+EDR_CLIPBH)                ; 2D19
        ld l,(iy+EDR_CLIPB)                 ; 2D1C  화면 아래 끝과 통로 아래 끝 가운데 높은 쪽
        call edraw_px_to_row                ; 2D1F
        ld (iy+EDR_BFINE),c                 ; 2D22  그릴 범위 아래쪽의 화소 나머지
        ld (iy+EDR_BROW),b                  ; 2D25  그릴 범위 아래쪽의 타일 줄
        pop bc                              ; 2D28
        ld de,0015h                         ; 2D29
        add iy,de                           ; 2D2C
        ld de,0008h                         ; 2D2E
        add ix,de                           ; 2D31
        djnz L_2D09                         ; 2D33
        ret                                 ; 2D35

;------------------------------------------------------------------------------
; 높이(HL)를 화소 나머지(C)와 엘리베이터 바닥에서 잰 타일 줄(B)로 나눈다
;   쓰는 곳: edraw_init_rows
edraw_px_to_row:
        ld a,l                              ; 2D36
        and 07h                             ; 2D37
        ld c,a                              ; 2D39
        ld a,l                              ; 2D3A
        sra h                               ; 2D3B
        rra                                 ; 2D3D
        sra h                               ; 2D3E
        rra                                 ; 2D40
        sra h                               ; 2D41
        rra                                 ; 2D43
        ld l,a                              ; 2D44
        ld a,(ix+ELV_FLOOR)                 ; 2D45  현재 층
        inc a                               ; 2D48
        ld b,a                              ; 2D49
        add a,b                             ; 2D4A
        add a,b                             ; 2D4B
        add a,a                             ; 2D4C
        ld b,a                              ; 2D4D
        ld a,l                              ; 2D4E
        sub b                               ; 2D4F
        ld b,a                              ; 2D50
        ret                                 ; 2D51

;------------------------------------------------------------------------------
; 지금 높이와 움직일 수 있는 범위를 화소로 넣는다
;   쓰는 곳: elev_init2
edraw_init_pos:
        ld ix,elevdraw                      ; 2D52  엘리베이터 그리기 상태 11대분
        ld iy,elev                          ; 2D56  엘리베이터 11대
        ld b,07h                            ; 2D5A
L_2D5C:
        push bc                             ; 2D5C
        call edraw_pos                      ; 2D5D  지금 높이
        call edraw_minmax                   ; 2D60  움직일 수 있는 위아래 끝
        pop bc                              ; 2D63
        ld de,0015h                         ; 2D64
        add ix,de                           ; 2D67
        ld de,0008h                         ; 2D69
        add iy,de                           ; 2D6C
        djnz L_2D5C                         ; 2D6E
        call shaft_scroll_calc              ; 2D70  통로마다의 세로 스크롤 값 = 화면 스크롤 + 엘리베이터 높이
        call shaft_scroll_vbl               ; 2D73  통로마다 세 열씩 스크롤 값을 넣는다
        ret                                 ; 2D76

;------------------------------------------------------------------------------
; 지금 높이
;   쓰는 곳: edraw_init_pos
edraw_pos:
        ld a,(iy+ELV_FLOOR)                 ; 2D77  현재 층
        call floor_to_px                    ; 2D7A  층 x 48
        ld (ix+EDR_POSL),l                  ; 2D7D  지금 높이
        ld (ix+EDR_POSH),h                  ; 2D80  지금 높이의 위 바이트
        ret                                 ; 2D83

;------------------------------------------------------------------------------
; 층 x 48
;   쓰는 곳: edraw_pos, edraw_minmax
floor_to_px:
        ld b,a                              ; 2D84
        add a,b                             ; 2D85
        add a,b                             ; 2D86
        add a,a                             ; 2D87
        ld l,a                              ; 2D88
        ld h,00h                            ; 2D89
        add hl,hl                           ; 2D8B
        add hl,hl                           ; 2D8C
        add hl,hl                           ; 2D8D
        ret                                 ; 2D8E

;------------------------------------------------------------------------------
; 움직일 수 있는 위아래 끝
;   쓰는 곳: edraw_init_pos
edraw_minmax:
        ld a,(iy+ELV_TOP)                   ; 2D8F  다닐 수 있는 맨 위층
        call floor_to_px                    ; 2D92  층 x 48
        ld (ix+EDR_MAXH),h                  ; 2D95  위와 같은 값의 위 바이트
        ld (ix+EDR_MAXL),l                  ; 2D98  다닐 수 있는 가장 높은 자리
        ld a,(iy+ELV_DBL)                   ; 2D9B  2단 엘리베이터인지
        add a,a                             ; 2D9E  2단이면 아래 끝이 두 층 높다
        add a,(iy+ELV_BOT)                  ; 2D9F  다닐 수 있는 맨 아래층
        call floor_to_px                    ; 2DA2
        ld (ix+EDR_MINH),h                  ; 2DA5
        ld (ix+EDR_MINL),l                  ; 2DA8  다닐 수 있는 가장 낮은 자리
        ret                                 ; 2DAB

;------------------------------------------------------------------------------
; 보이는 엘리베이터를 모두 그린다
;   쓰는 곳: elev_init2
edraw_all:
        ld ix,elevdraw                      ; 2DAC  엘리베이터 그리기 상태 11대분
        ld b,00h                            ; 2DB0
L_2DB2:
        ld a,(ix+EDR_SHOWN)                 ; 2DB2  화면에 보이는지
        or a                                ; 2DB5
        jp z,L_2DE1                         ; 2DB6
        ld a,b                              ; 2DB9
        ld (edraw_idx),a                    ; 2DBA  처리 중인 엘리베이터 번호
        ld c,(ix+EDR_TROW)                  ; 2DBD  그릴 범위 위쪽의 타일 줄
L_2DC0:
        push bc                             ; 2DC0
        ld hl,elev_tilelist                 ; 2DC1  엘리베이터를 다시 그릴 타일 목록
        ld (edraw_ptr),hl                   ; 2DC4  엘리베이터 타일 목록의 쓰기 위치
        call edraw_addr                     ; 2DC7  엘리베이터 B, 줄 C 의 화면 메모리 주소를 목록에 넣는다
        ld b,(ix+EDR_DBL)                   ; 2DCA  2단인지
        call edraw_tiles                    ; 2DCD  줄 번호에 맞는 타일 3개를 고른다
        ld hl,(edraw_ptr)                   ; 2DD0
        ld (hl),00h                         ; 2DD3
        call elev_tiles_vbl                 ; 2DD5  타일 목록을 화면 메모리에 옮긴다
        pop bc                              ; 2DD8
        dec c                               ; 2DD9
        ld a,c                              ; 2DDA
        cp (ix+EDR_BROW)                    ; 2DDB  그릴 범위 아래쪽의 타일 줄
        jp p,L_2DC0                         ; 2DDE
L_2DE1:
        ld de,0015h                         ; 2DE1
        add ix,de                           ; 2DE4
        inc b                               ; 2DE6
        ld a,b                              ; 2DE7
        cp 0bh                              ; 2DE8
        jp nz,L_2DB2                        ; 2DEA
        ret                                 ; 2DED

;==============================================================================
; 시작 버튼
;==============================================================================

;------------------------------------------------------------------------------
; PUSH ... PLAYER BUTTON 화면에서 시작 버튼을 기다린다
;   쓰는 곳: play_game
start_screen:
        call start_screen_init              ; 2DEE  시작 화면을 그린다
        call tick_restart                   ; 2DF1  한 틱의 남은 시간을 새로 센다

; 버튼을 기다린다
start_wait:
        call wait_tick                      ; 2DF4  다음 틱까지 기다린다
        ld a,(IN_SYS)                       ; 2DF7  동전과 시작 버튼
        and 0c0h                            ; 2DFA  비트6 1인용, 비트7 2인용
        jr z,start_wait                     ; 2DFC  둘 다 누르면 무시
        cp 0c0h                             ; 2DFE
        jr z,start_wait                     ; 2E00
        bit 7,a                             ; 2E02
        jr nz,start_one                     ; 2E04  1인용 시작
        ld a,(dsw1)                         ; 2E06  딥스위치 1
        bit 2,a                             ; 2E09
        jr nz,L_2E17                        ; 2E0B
        ld a,(credits)                      ; 2E0D  크레딧 수
        sub 02h                             ; 2E10  2인용은 크레딧 2개
        jr c,start_wait                     ; 2E12
        ld (credits),a                      ; 2E14
L_2E17:
        call start_2p                       ; 2E17  2인용 시작: 두 사람의 값을 모두 처음 상태로
        ret                                 ; 2E1A

; 1인용 시작
start_one:
        ld a,(dsw1)                         ; 2E1B  딥스위치 1
        bit 2,a                             ; 2E1E
        jr nz,L_2E26                        ; 2E20
        ld hl,credits                       ; 2E22  크레딧 수
        dec (hl)                            ; 2E25
L_2E26:
        call start_1p                       ; 2E26  1인용 시작
        ret                                 ; 2E29

;------------------------------------------------------------------------------
; 시작 화면을 그린다
;   쓰는 곳: start_screen
start_screen_init:
        xor a                               ; 2E2A
        ld (tick_wait),a                    ; 2E2B  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ld (cur_player),a                   ; 2E2E  현재 플레이어
        call flip_set                       ; 2E31  화면을 뒤집을지 정한다
        ld a,01h                            ; 2E34
        ld (gfx_set),a                      ; 2E36  현재 불러온 그림 묶음
        call screen_setup                   ; 2E39  화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
        ld a,03h                            ; 2E3C
        ld (screen_mode),a                  ; 2E3E  화면 상태 번호
        ld a,01h                            ; 2E41
        ld (frames_per_tick),a              ; 2E43  게임 한 틱에 쓰는 화면 주사 횟수
        call status_top                     ; 2E46  화면 위의 점수 줄과 아래의 크레딧 줄을 만든다
        call score_line                     ; 2E49  점수 줄 26글자를 화면에 옮긴다
        call show_credit                    ; 2E4C  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        ret                                 ; 2E4F

;------------------------------------------------------------------------------
; 1인용 시작. [숨은 코드의 입구가 여기 있다]
;   겉보기에는 남은 크레딧 수를 적어 두는 코드지만, 도중에 램의 두 바이트 코드(jp (ix))를 거쳐
;   2F1Fh 를 부른다. 그 코드가 직전 1인용 시작 뒤에 크레딧이 정확히 4개 남았는지를 본다.
;   쓰는 곳: start_one
start_1p:
        call player_reset                   ; 2E50  한 사람의 점수와 목숨을 처음 상태로
L_2E53:
        ld ix,(secret_target)               ; 2E53  IX = 2F1Fh
        ld l,(ix+23)                        ; 2E57  2F36h 의 값: HL = 8244h(직전 시작 뒤에 남은 크레딧 수)
        ld h,(ix+24)                        ; 2E5A
        ld a,(secret_flag)                  ; 2E5D  시작 버튼마다 숨은 루틴을 한 번만 부르게 하는 표시
        neg                                 ; 2E60  표시가 0 이면(이번 시작에서 아직 안 불렀으면) Z
        call z,secret_jump                  ; 2E62  숨은 루틴으로. 돌아올 때 Z 면 한 바퀴 더 돈다
        ld a,0ddh                           ; 2E65
        ld ix,secret_jump                   ; 2E67  램에 만들어 둔 두 바이트 코드 DD E9
        ld (ix+0),a                         ; 2E6B  발판 코드를 되살린다
        ld ix,secret_flag                   ; 2E6E
        ld (ix+0),a                         ; 2E72  표시를 켜서 두 번째 바퀴에는 부르지 않게 한다
        jr z,L_2E53                         ; 2E75  두 번째 바퀴에서는 NZ 라서 빠져나간다
        ld a,(credits)                      ; 2E77  크레딧 수
        ld (hl),a                           ; 2E7A  이번에 남은 크레딧 수를 기억해 둔다(다음 시작의 조건)
        ld a,01h                            ; 2E7B
        ld (num_players),a                  ; 2E7D  플레이어 수
        xor a                               ; 2E80
        ld (cur_player),a                   ; 2E81  현재 플레이어
        ret                                 ; 2E84

;------------------------------------------------------------------------------
; 2인용 시작: 두 사람의 값을 모두 처음 상태로
;   쓰는 곳: start_wait
start_2p:
        call player_reset                   ; 2E85  한 사람의 점수와 목숨을 처음 상태로
        call swap_players                   ; 2E88  두 사람의 상태를 바꿔치기한다
        call player_reset                   ; 2E8B
        ld a,02h                            ; 2E8E
        ld (num_players),a                  ; 2E90  플레이어 수
        xor a                               ; 2E93
        ld (cur_player),a                   ; 2E94  현재 플레이어
        ret                                 ; 2E97

;------------------------------------------------------------------------------
; 한 사람의 점수와 목숨을 처음 상태로
;   쓰는 곳: start_1p, start_2p
player_reset:
        ld a,(start_lives)                  ; 2E98  시작 목숨 수
        ld (lives),a                        ; 2E9B  남은 목숨
        xor a                               ; 2E9E
        ld hl,score                         ; 2E9F  현재 플레이어 점수
        ld (hl),a                           ; 2EA2
        inc hl                              ; 2EA3
        ld (hl),a                           ; 2EA4
        inc hl                              ; 2EA5
        ld (hl),a                           ; 2EA6
        ld (resume_flag),a                  ; 2EA7  두 번째 플레이어가 이어서 하는 중인지
        ld (extra_given),a                  ; 2EAA  보너스 목숨을 이미 받았는지
        ld a,(dsw3)                         ; 2EAD  딥스위치 3
        and 03h                             ; 2EB0  딥스위치 3 의 난이도가 곧 시작 라운드(0~3)다
        ld (round),a                        ; 2EB2  현재 라운드
        ret                                 ; 2EB5

;------------------------------------------------------------------------------
; 시작 화면의 문구를 찍는다(화면 주사 때)
;   쓰는 곳: vbl_mode3
start_text:
        ld hl,txt_push                      ; 2EB6  시작 화면 문구
        ld de,VRAM_TXT+14eh                 ; 2EB9  타일맵1(글자) 10행 14열
        call print                          ; 2EBC  FF 가 나올 때까지 글자를 찍는다
        ld a,(dsw1)                         ; 2EBF  딥스위치 1
        bit 2,a                             ; 2EC2
        jr nz,L_2ED6                        ; 2EC4
        ld a,(credits)                      ; 2EC6  크레딧 수
        dec a                               ; 2EC9
        jr nz,L_2ED6                        ; 2ECA  크레딧이 2개 이상이거나 무료 플레이
        ld hl,txt_only_1p                   ; 2ECC  1인용만 가능할 때
        ld de,VRAM_TXT+1a4h                 ; 2ECF  타일맵1(글자) 13행 4열
        call print                          ; 2ED2
        ret                                 ; 2ED5
L_2ED6:
        ld hl,txt_1p_2p                     ; 2ED6  1인용과 2인용이 모두 가능할 때
        ld de,VRAM_TXT+1a4h                 ; 2ED9
        call print                          ; 2EDC
        ret                                 ; 2EDF

;------------------------------------------------------------------------------
; 시작 화면 문구
txt_push:
        db 1ah,22h,2dh,2bh,0ffh             ; 2EE0  "PUSH"

;------------------------------------------------------------------------------
; 1인용만 가능할 때
txt_only_1p:
        db 00h,00h,2fh,25h,1bh,1dh,00h,11h,00h,1ah,1bh,1ch,1dh,1eh,1fh,00h ; 2EE5  "  ONLY 1 PLAYER "
        db 29h,22h,31h,31h,2fh,25h,00h,0ffh ; 2EF5  "BUTTON "

;------------------------------------------------------------------------------
; 1인용과 2인용이 모두 가능할 때
txt_1p_2p:
        db 11h,2ah,00h,2fh,1fh,00h,00h,12h,2ah,1ah,1bh,1ch,1dh,1eh,1fh,00h ; 2EFD  "1- OR  2-PLAYER "
        db 00h,29h,22h,31h,31h,2fh,25h,0ffh ; 2F0D  " BUTTON"

; 숨은 글자의 조건이 안 맞을 때: Z 로 돌아가 평소처럼 시작한다
secret_no:
        xor a                               ; 2F15

; 숨은 글자를 지운 뒤 돌아가는 곳(A = 14h)
secret_ret:
        ld a,14h                            ; 2F16
        ret                                 ; 2F18

;------------------------------------------------------------------------------
; [안 쓰임] push hl / ld a,1 / ld hl,2E2Ah 에 해당하는 6바이트
;   실행되지 않는다. 다음 코드를 자료처럼 보이게 하려는 눈속임이거나 고치다 남은 조각이다(추측).
dead_push:
        db 0e5h,3eh,01h,21h,2ah,2eh         ; 2F19

;------------------------------------------------------------------------------
; [숨은 코드] 남은 크레딧이 정확히 4개였는지 본다
;   스택과 IY 를 바꿔치기하는 명령은 아무 효과가 없다. 읽기 어렵게 하려고 넣은 것이다.
secret_check:
        add a,(hl)                          ; 2F1F  A 는 0 이므로 A = 직전 시작 뒤에 남은 크레딧 수
        ex (sp),iy                          ; 2F20
        ld b,0c9h                           ; 2F22  C9h 를 빼고 C5h 를 더하면 결국 4 를 빼는 것
        sbc a,b                             ; 2F24
        add a,0c5h                          ; 2F25
        ex (sp),iy                          ; 2F27
        jr nz,secret_no                     ; 2F29  4 가 아니면 평소의 시작 처리로
        ld l,(ix+25)                        ; 2F2B  2F38h 의 값 10D5h(숨은 글자 루틴)
        ld h,(ix+26)                        ; 2F2E
        push hl                             ; 2F31
        pop ix                              ; 2F32
        jp (ix)                             ; 2F34  IX 를 자기 주소로 맞추고 뛴다

;------------------------------------------------------------------------------
; [숨은 자료] 8244h(크레딧을 기억하는 칸)와 10D5h(숨은 글자 루틴)
secret_ptrs:
        dw 8244h                            ; 2F36
        dw 10d5h                            ; 2F38

;==============================================================================
; 인물 준비
;==============================================================================

;------------------------------------------------------------------------------
; 적 네 명과 스프라이트를 비운다
;   쓰는 곳: intro_enter, stage_vars_reset
enemies_init:
        ld hl,spr_enemy                     ; 2F3A  적 스프라이트 네 명분
        ld b,28h                            ; 2F3D
L_2F3F:
        ld (hl),0ffh                        ; 2F3F
        inc hl                              ; 2F41
        djnz L_2F3F                         ; 2F42
        ld hl,enemy1                        ; 2F44  적 1 구조체
        ld b,80h                            ; 2F47
L_2F49:
        ld (hl),00h                         ; 2F49
        inc hl                              ; 2F4B
        djnz L_2F49                         ; 2F4C
        ld hl,enemy1                        ; 2F4E  앞 14바이트는 FF(없음)
        ld c,04h                            ; 2F51
        ld de,0012h                         ; 2F53
L_2F56:
        ld b,0eh                            ; 2F56
L_2F58:
        ld (hl),0ffh                        ; 2F58
        inc hl                              ; 2F5A
        djnz L_2F58                         ; 2F5B
        add hl,de                           ; 2F5D
        dec c                               ; 2F5E
        jr nz,L_2F56                        ; 2F5F
        ; 처음 나오는 시간을 10, 25, 40, 55틱으로 어긋나게 한다
        ld hl,enemy1+ACT_TIMER              ; 2F61  적 1 범용 시간
        ld de,0020h                         ; 2F64
        ld b,04h                            ; 2F67
        ld a,0ah                            ; 2F69
L_2F6B:
        ld (hl),a                           ; 2F6B
        add a,0fh                           ; 2F6C
        add hl,de                           ; 2F6E
        djnz L_2F6B                         ; 2F6F
        ret                                 ; 2F71

;------------------------------------------------------------------------------
; 주인공을 시작 층에 세운다
;   쓰는 곳: return_loop, intro_enter, stage_redraw
player_init:
        call lever_reset                    ; 2F72  손잡이 상태를 지운다
        ld b,0ah                            ; 2F75
L_2F77:
        ld (hl),0ffh                        ; 2F77
        inc hl                              ; 2F79
        djnz L_2F77                         ; 2F7A
        ld hl,tbl_player_init               ; 2F7C  주인공 구조체의 처음 값
        ld de,player                        ; 2F7F  주인공 구조체
        ld bc,000eh                         ; 2F82
        ldir                                ; 2F85
        ld b,12h                            ; 2F87
        ld a,00h                            ; 2F89
        ld (elev_snd_state),a               ; 2F8B  엘리베이터 소리 상태
L_2F8E:
        ld (de),a                           ; 2F8E
        inc de                              ; 2F8F
        djnz L_2F8E                         ; 2F90
        ld a,(start_floor)                  ; 2F92  시작하거나 되살아날 층
        ld (player+ACT_FLOOR),a             ; 2F95  주인공 층
        call player_at_reddoor              ; 2F98  빨간 문이 있는 층이면 그 문 앞에 세운다
        ret                                 ; 2F9B

;------------------------------------------------------------------------------
; 주인공 구조체의 처음 값
tbl_player_init:
        db 67h,6fh,1ch,06h,02h,00h,00h,00h,00h,00h,00h,01h,00h,00h ; 2F9C

;------------------------------------------------------------------------------
; 빨간 문이 있는 층이면 그 문 앞에 세운다
;   쓰는 곳: player_init
player_at_reddoor:
        ld ix,player                        ; 2FAA  주인공 구조체
        ld a,(ix+ACT_FLOOR)                 ; 2FAE  층
        cp 1fh                              ; 2FB1
        ret nc                              ; 2FB3
        ld e,a                              ; 2FB4
        ld d,00h                            ; 2FB5
        ld hl,red_door                      ; 2FB7  층별 빨간 문의 번호
        add hl,de                           ; 2FBA
        ld a,(hl)                           ; 2FBB
        cp 08h                              ; 2FBC
        ret nc                              ; 2FBE  이 층에는 빨간 문이 없음
        ld d,a                              ; 2FBF
        ld a,e                              ; 2FC0
        cp 07h                              ; 2FC1
        jr nc,L_2FD0                        ; 2FC3
        ld a,d                              ; 2FC5
        cp 04h                              ; 2FC6
        ld a,1ch                            ; 2FC8
        jr c,L_2FD8                         ; 2FCA
        ld a,0d4h                           ; 2FCC
        jr L_2FD8                           ; 2FCE
L_2FD0:
        ; 문 번호 x 24 + 36
        ld a,d                              ; 2FD0
        add a,d                             ; 2FD1
        add a,d                             ; 2FD2
        add a,a                             ; 2FD3
        add a,a                             ; 2FD4
        add a,a                             ; 2FD5
        add a,24h                           ; 2FD6
L_2FD8:
        ld (ix+ACT_XL),a                    ; 2FD8  왼쪽 x
        add a,08h                           ; 2FDB
        ld (ix+ACT_XR),a                    ; 2FDD  오른쪽 x
        cp 80h                              ; 2FE0  화면 오른쪽이면 왼쪽을 보게 한다
        ret nc                              ; 2FE2
        ld (ix+ACT_FACE),00h                ; 2FE3  보는 쪽 = 왼쪽
        ret                                 ; 2FE7

;------------------------------------------------------------------------------
; 주인공의 한 틱
;   쓰는 곳: stage_escape_loop, return_shoot, ride_basement_tick, intro_tick, stage_tick
player_update:
        ld ix,player                        ; 2FE8  주인공 구조체
        ld a,00h                            ; 2FEC
        ld (actor_no),a                     ; 2FEE  처리 중인 인물 번호
        ld hl,spr_player                    ; 2FF1  주인공 스프라이트 두 칸
        ld (overlay_spr),hl                 ; 2FF4  에스컬레이터 덮개 스프라이트 주소
        ld hl,spr_lamp                      ; 2FF7  떨어지는 전등 또는 에스컬레이터 덮개 스프라이트
        ld (actor_spr),hl                   ; 2FFA  처리 중인 인물의 스프라이트 주소
        ld hl,spr_bullet3                   ; 2FFD  셋째 총알 칸부터
        ld (actor_bullet),hl                ; 3000  처리 중인 인물의 총알 칸 주소
        call block_debounce                 ; 3003  막힌 상태가 8틱 이어져야 확실히 막힌 것으로 친다
        ld (ix+ACT_STAY),01h                ; 3006  엘리베이터에 머물지 여부
        call actor_update                   ; 300A  인물 한 명의 한 틱: 동작과 있는 곳에 맞는 처리로 나눈다
        call actor_draw                     ; 300D  인물 한 명의 스프라이트를 놓는다
        call elev_sound                     ; 3010  주인공이 탄 엘리베이터가 움직이거나 멈출 때 소리를 낸다
        ld a,(ix+ACT_SKILL)                 ; 3013  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        or a                                ; 3016
        ret z                               ; 3017
        dec (ix+ACT_SKILL)                  ; 3018
        ret                                 ; 301B

;------------------------------------------------------------------------------
; 막힌 상태가 8틱 이어져야 확실히 막힌 것(FF)으로 친다
;   쓰는 곳: player_update
block_debounce:
        ld a,(ix+ACT_BLOCK)                 ; 301C  막힌 방향
        or a                                ; 301F
        jr z,L_303D                         ; 3020
        dec a                               ; 3022
        jr z,L_303D                         ; 3023
        inc (ix+ACT_BLKT)                   ; 3025  막힌 상태가 이어진 틱 수
        ld a,(ix+ACT_BLKT)                  ; 3028
        cp 08h                              ; 302B
        jr nc,L_3034                        ; 302D
        ld (ix+ACT_BLOCK),00h               ; 302F
        ret                                 ; 3033
L_3034:
        ld (ix+ACT_BLOCK),0ffh              ; 3034
        ld (ix+ACT_BLKT),00h                ; 3038
        ret                                 ; 303C
L_303D:
        ld (ix+ACT_BLOCK),00h               ; 303D
        ld (ix+ACT_BLKT),00h                ; 3041
        ret                                 ; 3045

;------------------------------------------------------------------------------
; 주인공이 탄 엘리베이터가 움직이거나 멈출 때 소리를 낸다
;   쓰는 곳: player_update
elev_sound:
        ld d,00h                            ; 3046
        ld a,(player+ACT_LOC)               ; 3048  주인공 있는 곳
        or a                                ; 304B  층 바닥인가
        jr z,L_306F                         ; 304C
        cp 03h                              ; 304E  통로로 추락인가
        jr nc,L_306F                        ; 3050
        ld a,(player+ACT_MOTION)            ; 3052  주인공 동작
        cp 05h                              ; 3055  쓰러짐인가
        jr c,L_305D                         ; 3057
        cp 07h                              ; 3059  발차기인가
        jr nz,L_306F                        ; 305B
L_305D:
        ld a,(player+ACT_ELEV)              ; 305D  주인공 타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 3060  엘리베이터 번호 x 21 위치의 속도를 읽는다
        ld e,a                              ; 3062
        add a,a                             ; 3063
        add a,a                             ; 3064
        add a,e                             ; 3065
        add a,a                             ; 3066
        add a,a                             ; 3067
        add a,e                             ; 3068
        ld e,a                              ; 3069
        ld hl,elevdraw_speed0               ; 306A  첫 엘리베이터의 실제 속도 칸
        add hl,de                           ; 306D
        ld d,(hl)                           ; 306E
L_306F:
        ld hl,elev_snd_state                ; 306F  엘리베이터 소리 상태
        ld a,(hl)                           ; 3072
        ld (hl),d                           ; 3073
        cp d                                ; 3074
        ret z                               ; 3075
        ld a,d                              ; 3076
        or a                                ; 3077
        ld a,64h                            ; 3078  움직이는 소리 64h, 멈추는 소리 65h
        jr nz,L_307D                        ; 307A
        inc a                               ; 307C
L_307D:
        call play_sound                     ; 307D  효과음 명령을 보낸다
        ret                                 ; 3080

;------------------------------------------------------------------------------
; 적 네 명의 한 틱
;   쓰는 곳: stage_tick
enemies_update:
        ld ix,enemy1                        ; 3081  적 1 구조체
        ld a,01h                            ; 3085
        ld (actor_no),a                     ; 3087  처리 중인 인물 번호
        ld hl,spr_enemy                     ; 308A  적 스프라이트 네 명분
        ld (overlay_spr),hl                 ; 308D  에스컬레이터 덮개 스프라이트 주소
        ld hl,spr_bullet4                   ; 3090  넷째 총알 칸부터
        ld (actor_bullet),hl                ; 3093  처리 중인 인물의 총알 칸 주소
        ld (actor_spr),hl                   ; 3096  처리 중인 인물의 스프라이트 주소
L_3099:
        call actor_update                   ; 3099  인물 한 명의 한 틱: 동작과 있는 곳에 맞는 처리로 나눈다
        call actor_draw                     ; 309C  인물 한 명의 스프라이트를 놓는다
        ld de,0020h                         ; 309F
        add ix,de                           ; 30A2
        ld hl,(overlay_spr)                 ; 30A4
        ld de,0005h                         ; 30A7
        add hl,de                           ; 30AA
        add hl,de                           ; 30AB
        ld (overlay_spr),hl                 ; 30AC
        ld hl,(actor_bullet)                ; 30AF  처리 중인 인물의 총알 칸 주소
        add hl,de                           ; 30B2
        ld (actor_bullet),hl                ; 30B3
        ld hl,(actor_spr)                   ; 30B6  처리 중인 인물의 스프라이트 주소
        add hl,de                           ; 30B9
        ld (actor_spr),hl                   ; 30BA
        ld a,(actor_no)                     ; 30BD  처리 중인 인물 번호
        inc a                               ; 30C0
        ld (actor_no),a                     ; 30C1
        cp 05h                              ; 30C4
        jp nz,L_3099                        ; 30C6
        ret                                 ; 30C9

;------------------------------------------------------------------------------
; 버튼 기억을 지운다
;   쓰는 곳: stage_vars_reset
buttons_reset:
        xor a                               ; 30CA
        ld (prev_buttons),a                 ; 30CB  직전 틱의 버튼
        ret                                 ; 30CE

;==============================================================================
; 조작 읽기와 데모
;==============================================================================

;------------------------------------------------------------------------------
; 조작을 읽어 주인공의 조작 비트로 바꾼다
;   쓰는 곳: stage_tick
read_input:
        ld a,(demo_mode)                    ; 30CF  데모 상태
        or a                                ; 30D2
        jp nz,input_demo                    ; 30D3  데모: 녹화된 버튼 자료를 한 바이트씩 읽는다
        ; 마주 보는 기계(칵테일)면 뒤집힌 차례에 2번 조작을 읽는다
        ld a,(dsw1)                         ; 30D6  딥스위치 1
        rlca                                ; 30D9
        rlca                                ; 30DA
        and 01h                             ; 30DB
        ld b,a                              ; 30DD
        ld a,(flip)                         ; 30DE  화면 뒤집기 상태
        xor b                               ; 30E1
        jr nz,L_30E9                        ; 30E2
        ld a,(IN_P1)                        ; 30E4  1번 플레이어 조작
        jr input_decode                     ; 30E7  버튼 자료를 조작 비트로 바꾼다
L_30E9:
        ld a,(IN_P2)                        ; 30E9  2번 플레이어 조작

; 버튼 자료를 조작 비트로 바꾼다
input_decode:
        cpl                                 ; 30EC
        ld b,a                              ; 30ED
        and 0fh                             ; 30EE  방향 네 비트
        ld c,a                              ; 30F0
        ld a,b                              ; 30F1
        and 20h                             ; 30F2  점프 버튼
        rrca                                ; 30F4
        ld d,a                              ; 30F5
        ld a,b                              ; 30F6
        and 10h                             ; 30F7  총 버튼
        rlca                                ; 30F9
        or d                                ; 30FA
        ld b,a                              ; 30FB
        ld a,(prev_buttons)                 ; 30FC  점프와 총은 새로 눌린 순간만 친다
        cpl                                 ; 30FF
        and b                               ; 3100
        and 30h                             ; 3101
        or c                                ; 3103
        ld (player+ACT_INPUT),a             ; 3104  주인공 조작 비트
        ld a,b                              ; 3107
        ld (prev_buttons),a                 ; 3108
        ret                                 ; 310B

; 데모: 녹화된 버튼 자료를 한 바이트씩 읽는다
input_demo:
        ld hl,(demo_ptr)                    ; 310C  데모 입력 기록의 읽는 위치
        dec a                               ; 310F
        jr z,input_demo_rec                 ; 3110  1 이면 녹화 모드
        ld a,(hl)                           ; 3112
        inc hl                              ; 3113
        res 7,h                             ; 3114  주소가 8000h 를 넘으면 롬 처음으로 돌아간다. 자료가 모자라도 멈추지 않는다
        ld (demo_ptr),hl                    ; 3116
        jp input_decode                     ; 3119  버튼 자료를 조작 비트로 바꾼다

; [개발용으로 남은 코드] 실제 버튼 자료를 데모 자리에 써 넣는다(녹화)
input_demo_rec:
        ld a,(IN_P1)                        ; 311C  1번 플레이어 조작
        ld (hl),a                           ; 311F
        inc hl                              ; 3120
        ld (demo_ptr),hl                    ; 3121  데모 입력 기록의 읽는 위치
        jp input_decode                     ; 3124  버튼 자료를 조작 비트로 바꾼다

;==============================================================================
; 발차기와 전등
;==============================================================================

;------------------------------------------------------------------------------
; 뛰어 차기에 맞은 적이 있는지 본다
;   쓰는 곳: stage_tick
kick_enemies:
        ld a,(player+ACT_MOTION)            ; 3127  주인공 동작
        cp 07h                              ; 312A  발차기 동작일 때만
        ret nz                              ; 312C
        ld a,(player+ACT_LOC)               ; 312D  주인공 있는 곳
        cp 03h                              ; 3130  통로로 추락인가
        ret nc                              ; 3132
        ld ix,player                        ; 3133  주인공 구조체
        ld d,(ix+ACT_XL)                    ; 3137  왼쪽 x
        ld e,(ix+ACT_XR)                    ; 313A  오른쪽 x
        ld h,(ix+ACT_SCRTOP)                ; 313D  화면 위 y
        ld l,(ix+ACT_SCRBOT)                ; 3140  화면 아래 y
        xor a                               ; 3143
        ld (player+ACT_ALERT),a             ; 3144  주인공 경계 시간
        ld ix,enemy1                        ; 3147  적 1 구조체
        call kick_check                     ; 314B  적 한 명과 겹치는지 본다
        ld ix,enemy2                        ; 314E  적 2 구조체
        call kick_check                     ; 3152
        ld ix,enemy3                        ; 3155  적 3 구조체
        call kick_check                     ; 3159
        ld ix,enemy4                        ; 315C  적 4 구조체
        call kick_check                     ; 3160
        ret                                 ; 3163

;------------------------------------------------------------------------------
; 적 한 명과 겹치는지 본다
;   쓰는 곳: kick_enemies
kick_check:
        ld a,(ix+ACT_MOTION)                ; 3164  동작
        cp 05h                              ; 3167  쓰러짐인가
        ret nc                              ; 3169
        ld a,(ix+ACT_LOC)                   ; 316A  있는 곳
        cp 03h                              ; 316D  통로로 추락인가
        ret nc                              ; 316F
        ld a,(ix+ACT_SCRTOP)                ; 3170  화면 위 y
        cp l                                ; 3173
        ret c                               ; 3174
        ld a,(ix+ACT_SCRBOT)                ; 3175  화면 아래 y
        cp h                                ; 3178
        ret nc                              ; 3179
        ld a,(ix+ACT_XL)                    ; 317A  왼쪽 x
        cp e                                ; 317D
        ret nc                              ; 317E
        ld a,(ix+ACT_XR)                    ; 317F  오른쪽 x
        cp d                                ; 3182
        ret c                               ; 3183
        ld (ix+ACT_ANIM),00h                ; 3184  동작 안의 시간
        ld (ix+ACT_MOTION),05h              ; 3188  적이 쓰러진다
        call score_kick                     ; 318C  발차기 점수
        ld a,0cbh                           ; 318F  맞는 소리
        call play_sound                     ; 3191  효과음 명령을 보낸다
        xor a                               ; 3194
        ld (fall_t),a                       ; 3195  비명 소리 재생 제한 시간
        ld a,(demo_mode)                    ; 3198  데모 상태
        or a                                ; 319B
        ret nz                              ; 319C
        push hl                             ; 319D
        ; [보호 장치] 85C2h + 2 = 85C4h. 롬 검사에 걸렸으면 적을 찰 때마다 불이 꺼진다
        ld hl,chk2_ptr_hi                   ; 319E  둘째 검사합 위치의 위 바이트
        inc hl                              ; 31A1
        inc hl                              ; 31A2
        xor a                               ; 31A3
        or (hl)                             ; 31A4
        pop hl                              ; 31A5
        ld (tamper_text),a                  ; 31A6  저작권 글자가 바뀌었으면 0 이 아닌 값
        jp nz,lights_out                    ; 31A9  정전: 건물의 색 묶음을 어두운 것으로 바꾼다
        ret                                 ; 31AC

;------------------------------------------------------------------------------
; 떨어지는 전등을 없애고 불을 켠다
;   쓰는 곳: lights_on, intro_enter, stage_vars_reset
lamp_reset:
        ld a,0ffh                           ; 31AD
        ld (lamp_state),a                   ; 31AF  떨어지는 전등의 상태
        ld (spr_lamp),a                     ; 31B2  떨어지는 전등 또는 에스컬레이터 덮개 스프라이트
        xor a                               ; 31B5
        ld (blackout),a                     ; 31B6  정전 남은 시간
        ret                                 ; 31B9

;------------------------------------------------------------------------------
; 떨어지는 전등의 한 틱
;   시간표: 0 전등이 떨어지기 시작, 1~3 흔들림, 4~20 낙하, 21~23 바닥에서 깨짐,
;   24 정전, 90 불이 다시 켜짐(정전은 약 4.4초).
;   쓰는 곳: stage_tick
lamp_update:
        ld a,(lamp_state)                   ; 31BA  떨어지는 전등의 상태
        inc a                               ; 31BD
        ret z                               ; 31BE  떨어지는 전등이 없음(FF)
        ld (lamp_state),a                   ; 31BF
        dec a                               ; 31C2
        jp z,lamp_start                     ; 31C3  전등이 끊어진다
        cp 03h                              ; 31C6
        jp c,lamp_shake                     ; 31C8  잠깐 매달려 흔들린다
        jp z,lamp_loose                     ; 31CB  그림을 떨어지는 전등으로 바꾼다
        cp 15h                              ; 31CE
        jp c,lamp_fall                      ; 31D0  2화소씩 떨어진다
        cp 18h                              ; 31D3
        jp c,lamp_break                     ; 31D5  바닥에서 깨지며 반짝인다
        jp z,lights_out                     ; 31D8  정전: 건물의 색 묶음을 어두운 것으로 바꾼다
        cp 5ah                              ; 31DB
        jp z,lights_on                      ; 31DD  불이 다시 켜진다
        ret                                 ; 31E0

; 전등이 끊어진다
lamp_start:
        ld a,24h                            ; 31E1  처음 높이 36화소
        ld (lamp_height),a                  ; 31E3  떨어지는 전등의 높이
        call lamp_clear_bit                 ; 31E6  전등 표에서 지운다
        call lamp_clear_tile                ; 31E9  천장 타일을 빈 것으로 바꾼다
        ld hl,spr_lamp                      ; 31EC  떨어지는 전등 또는 에스컬레이터 덮개 스프라이트
        ld (hl),00h                         ; 31EF
        inc hl                              ; 31F1
        ld a,(lamp_x)                       ; 31F2  떨어지는 전등의 x
        sub 04h                             ; 31F5
        ld (hl),a                           ; 31F7
        inc hl                              ; 31F8
        call lamp_screen_y                  ; 31F9  전등의 화면 y 를 구한다
        inc hl                              ; 31FC
        ld (hl),00h                         ; 31FD
        inc hl                              ; 31FF
        ld (hl),7fh                         ; 3200
        ld a,0c7h                           ; 3202  전등이 끊어지는 소리
        jp play_sound                       ; 3204  효과음 명령을 보낸다

; 잠깐 매달려 흔들린다
lamp_shake:
        rst 008h                            ; 3207  보호칩에 잡음 명령을 보낸다
        ld a,(scroll_delta)                 ; 3208  이번 틱에 화면이 움직인 양
        ld b,a                              ; 320B
        ld a,(spr_lamp_y)                   ; 320C  떨어지는 전등의 y
        sub b                               ; 320F
        ld (spr_lamp_y),a                   ; 3210
        ret                                 ; 3213

; 그림을 떨어지는 전등으로 바꾼다
lamp_loose:
        ld hl,spr_lamp_y                    ; 3214  떨어지는 전등의 y
        ld a,(scroll_delta)                 ; 3217  이번 틱에 화면이 움직인 양
        ld b,a                              ; 321A
        ld a,(hl)                           ; 321B
        sub b                               ; 321C
        ld (hl),a                           ; 321D
        inc hl                              ; 321E
        ld (hl),04h                         ; 321F
        inc hl                              ; 3221
        ld (hl),7eh                         ; 3222
        ret                                 ; 3224

; 2화소씩 떨어진다
lamp_fall:
        ld a,(lamp_height)                  ; 3225  떨어지는 전등의 높이
        sub 02h                             ; 3228
        ld (lamp_height),a                  ; 322A
        ld hl,spr_lamp_y                    ; 322D  떨어지는 전등의 y
        ld a,(scroll_delta)                 ; 3230  이번 틱에 화면이 움직인 양
        ld b,a                              ; 3233
        ld a,(hl)                           ; 3234
        sub b                               ; 3235
        sub 02h                             ; 3236
        ld (hl),a                           ; 3238
        inc hl                              ; 3239
        ; 두 틱마다 색을 바꿔 반짝이게 한다
        ld a,(lamp_state)                   ; 323A  떨어지는 전등의 상태
        rra                                 ; 323D
        and 01h                             ; 323E
        add a,04h                           ; 3240
        ld (hl),a                           ; 3242
        call lamp_vs_enemies                ; 3243  떨어지는 전등에 적이 맞았는지 본다
        ld a,(lamp_killed)                  ; 3246  적이 맞았으면
        or a                                ; 3249
        ret z                               ; 324A
        ld a,15h                            ; 324B  바로 깨지는 단계로
        ld (lamp_state),a                   ; 324D
        ret                                 ; 3250

; 바닥에서 깨지며 반짝인다
lamp_break:
        ld hl,spr_lamp_y                    ; 3251  떨어지는 전등의 y
        ld a,(scroll_delta)                 ; 3254  이번 틱에 화면이 움직인 양
        ld b,a                              ; 3257
        ld a,(hl)                           ; 3258
        sub b                               ; 3259
        ld (hl),a                           ; 325A
        inc hl                              ; 325B
        ld a,(lamp_state)                   ; 325C  떨어지는 전등의 상태
        and 01h                             ; 325F
        add a,04h                           ; 3261
        ld (hl),a                           ; 3263
        ret                                 ; 3264

; 정전: 건물의 색 묶음을 어두운 것으로 바꾼다
lights_out:
        ld a,0ffh                           ; 3265
        ld (spr_lamp),a                     ; 3267  떨어지는 전등 또는 에스컬레이터 덮개 스프라이트
        ld a,30h                            ; 326A  타일맵 1, 2 의 어두운 색
        ld (COLBANK1),a                     ; 326C  타일맵 1, 2 의 색 묶음
        ld a,22h                            ; 326F
        ld (COLBANK2),a                     ; 3271  타일맵 3 과 스프라이트의 색 묶음
        ld a,01h                            ; 3274
        ld (blackout),a                     ; 3276  정전 남은 시간
        ld a,(demo_mode)                    ; 3279  데모 상태
        or a                                ; 327C
        ret nz                              ; 327D
        push ix                             ; 327E
        ; [보호 장치] 862Bh + 17h = 8642h. 저작권 글자가 바뀐 롬이면 스테이지 시간을 난수로 바꾼다
        ld ix,logo_list7                    ; 3280  로고 그리기 목록의 마지막 칸
        ld a,(ix+23)                        ; 3284
        and a                               ; 3287
        pop ix                              ; 3288
        ret z                               ; 328A
        ld a,(rng)                          ; 328B  난수 상태
        ld (stage_time_hi),a                ; 328E  시간이 갑자기 늘어 경보가 울리고 적이 빨라진다
        ret                                 ; 3291

; 불이 다시 켜진다
lights_on:
        call lamp_reset                     ; 3292  떨어지는 전등을 없애고 불을 켠다
        ld a,10h                            ; 3295
        ld (COLBANK1),a                     ; 3297  타일맵 1, 2 의 색 묶음
        ld a,32h                            ; 329A
        ld (COLBANK2),a                     ; 329C  타일맵 3 과 스프라이트의 색 묶음
        ld a,(demo_mode)                    ; 329F  데모 상태
        or a                                ; 32A2
        ret nz                              ; 32A3
        ; [보호 장치] 858Fh + 35h = 85C4h. 롬 검사에 걸렸는지 본다
        push iy                             ; 32A4
        ld iy,enemy3+ACT_SCRTOP             ; 32A6  적 3 화면 위 y
        ld a,(iy+53)                        ; 32AA
        and a                               ; 32AD
        pop iy                              ; 32AE
        ret z                               ; 32B0
        ld a,(rng)                          ; 32B1  난수 상태
        ld (stage_time_hi),a                ; 32B4  스테이지 시간을 난수로
        xor a                               ; 32B7
        push ix                             ; 32B8
        ld ix,enemy4+ACT_ANIM               ; 32BA  적 4 동작 안의 시간
        ld (ix+32),a                        ; 32BE  85A4h + 20h = 85C4h. 걸렸다는 표시를 지워 흔적을 없앤다
        ; 8244h + 0Ah = 824Eh. 딥스위치 1 의 무료 플레이 비트를 켠다.
        ; 복제 기계는 이때부터 동전 없이 돌아가 오락실 주인이 손해를 본다
        ld ix,credits_after_start           ; 32C1  직전 1인용 시작 뒤에 남은 크레딧 수
        set 2,(ix+10)                       ; 32C5
        pop ix                              ; 32C9
        ret                                 ; 32CB

;------------------------------------------------------------------------------
; 떨어지는 전등에 적이 맞았는지 본다
;   쓰는 곳: lamp_fall
lamp_vs_enemies:
        xor a                               ; 32CC
        ld (lamp_killed),a                  ; 32CD  이번에 떨어진 전등에 적이 맞았는지
        ld ix,enemy1                        ; 32D0  적 1 구조체
        call lamp_vs_enemy                  ; 32D4  적 한 명과의 충돌
        ld ix,enemy2                        ; 32D7  적 2 구조체
        call lamp_vs_enemy                  ; 32DB
        ld ix,enemy3                        ; 32DE  적 3 구조체
        call lamp_vs_enemy                  ; 32E2
        ld ix,enemy4                        ; 32E5  적 4 구조체
        call lamp_vs_enemy                  ; 32E9
        ret                                 ; 32EC

;------------------------------------------------------------------------------
; 적 한 명과의 충돌
;   쓰는 곳: lamp_vs_enemies
lamp_vs_enemy:
        ld a,(ix+ACT_MOTION)                ; 32ED  동작
        inc a                               ; 32F0
        ret z                               ; 32F1
        ld a,(ix+ACT_LOC)                   ; 32F2  있는 곳
        or a                                ; 32F5  층 바닥인가
        ret nz                              ; 32F6  복도에 있는 적만
        ld a,(lamp_floor)                   ; 32F7  떨어지는 전등의 층
        cp (ix+ACT_FLOOR)                   ; 32FA  층
        ret nz                              ; 32FD
        ld a,(lamp_height)                  ; 32FE  떨어지는 전등의 높이
        cp (ix+ACT_TOP)                     ; 3301  머리 높이
        ret nc                              ; 3304
        ld a,(lamp_x)                       ; 3305  떨어지는 전등의 x
        cp (ix+ACT_XL)                      ; 3308  왼쪽 x
        jp c,L_3315                         ; 330B
        cp (ix+ACT_XR)                      ; 330E  오른쪽 x
        ret nc                              ; 3311
        jp L_331B                           ; 3312
L_3315:
        add a,08h                           ; 3315
        cp (ix+ACT_XL)                      ; 3317
        ret c                               ; 331A
L_331B:
        ld (lamp_killed),a                  ; 331B  맞았다는 표시
        ld a,(ix+ACT_MOTION)                ; 331E  동작
        cp 05h                              ; 3321  쓰러짐인가
        ret z                               ; 3323
        ld (ix+ACT_MOTION),05h              ; 3324  동작 = 쓰러짐
        ld (ix+ACT_ANIM),00h                ; 3328  동작 안의 시간
        call score_lamp                     ; 332C  전등 점수
        ld a,0cbh                           ; 332F
        call play_sound                     ; 3331  효과음 명령을 보낸다
        xor a                               ; 3334
        ld (fall_t),a                       ; 3335  비명 소리 재생 제한 시간
        pop af                              ; 3338  부른 곳까지 건너뛰어 나간다(한 번에 한 명만)
        ret                                 ; 3339

;------------------------------------------------------------------------------
; 전등 표에서 떨어진 전등의 비트를 지운다
;   쓰는 곳: lamp_start
lamp_clear_bit:
        ld a,(lamp_floor)                   ; 333A  떨어지는 전등의 층
        sub 08h                             ; 333D
        ld e,a                              ; 333F
        ld d,00h                            ; 3340
        ld hl,lamps                         ; 3342  층별 전등
        add hl,de                           ; 3345
        ld a,(lamp_x)                       ; 3346  떨어지는 전등의 x
        ld b,02h                            ; 3349
        cp 80h                              ; 334B
        jp nc,L_3351                        ; 334D
        dec b                               ; 3350
L_3351:
        ld a,b                              ; 3351
        and (hl)                            ; 3352
        ld (hl),a                           ; 3353
        ret                                 ; 3354

;------------------------------------------------------------------------------
; 천장의 전등 타일을 지운다
;   쓰는 곳: lamp_start
lamp_clear_tile:
        ld a,(lamp_floor)                   ; 3355  떨어지는 전등의 층
        cp 10h                              ; 3358
        jp nc,L_3360                        ; 335A  16층 이상
        cp 0bh                              ; 335D
        ret nc                              ; 335F  11~15층은 전등이 없음
L_3360:
        call floor_vram                     ; 3360  A층 바닥 줄의 화면 메모리 위치
        ld hl,0ff69h                        ; 3363
        ld a,(lamp_x)                       ; 3366  떨어지는 전등의 x
        cp 80h                              ; 3369
        jp c,L_3371                         ; 336B
        ld hl,0ff75h                        ; 336E
L_3371:
        add hl,de                           ; 3371  화면 메모리 안에서의 자리
        ld a,h                              ; 3372
        and 03h                             ; 3373
        ld h,a                              ; 3375
        ld de,VRAM_MAP                      ; 3376  타일맵 2
        add hl,de                           ; 3379
        ld (hl),97h                         ; 337A
        ret                                 ; 337C

;------------------------------------------------------------------------------
; 전등의 화면 y 를 구한다
;   쓰는 곳: lamp_start
lamp_screen_y:
        push hl                             ; 337D
        ld a,(lamp_height)                  ; 337E  떨어지는 전등의 높이
        ld d,a                              ; 3381
        ld c,00h                            ; 3382
        ld a,(lamp_floor)                   ; 3384  떨어지는 전등의 층
        ld b,a                              ; 3387
        call screen_y                       ; 3388  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld a,l                              ; 338B
        pop hl                              ; 338C
        ld (hl),a                           ; 338D
        ret                                 ; 338E

;==============================================================================
; 리셋 처리
;==============================================================================

; 리셋 뒤의 준비
boot:
        di                                  ; 338F
        ld sp,MCU_DATA                      ; 3390  보호칩 자료 창구
        im 1                                ; 3393
        ld hl,last_ai_delay                 ; 3395  직전에 정한 적의 대기 시간
        xor a                               ; 3398
L_3399:
        ld (hl),a                           ; 3399
        inc hl                              ; 339A
        bit 3,h                             ; 339B  8000h~87FFh 를 지운다
        jr z,L_3399                         ; 339D
        ld (tilt_flag),a                    ; 339F  틸트 처리 중
        call settings_init                  ; 33A2  딥스위치를 읽어 설정을 정한다
        ; 저작권 글자의 정답을 미리 넣어 둔다. 제목 화면을 거치면 실제로 찍은 글자로 바뀐다
        ld hl,tbl_taito_answer              ; 33A5  저작권 글자의 정답을 벽 표의 빈자리에 숨겨 두었다
        ld de,copyright_chars               ; 33A8  제목 화면에서 베껴 둔 T A I T O 다섯 글자
        ld bc,0005h                         ; 33AB
        ldir                                ; 33AE
        xor a                               ; 33B0
        ld (tick_wait),a                    ; 33B1  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ld (screen_mode),a                  ; 33B4  화면 상태 번호
        ld a,0ffh                           ; 33B7
        ld (mcu_dl1_idx),a                  ; 33B9  보호칩에서 받는 첫째 램 코드의 진행 번호
        call mcu_hello                      ; 33BC  보호칩과 인사한다(Z 면 정상)
        ld hl,txt_bad_hw                    ; 33BF  보호칩이 이상하면 ( BAD HW )
        ld bc,000ah                         ; 33C2
        ei                                  ; 33C5
        jp nz,fatal_screen                  ; 33C6  판본 B 는 이 분기를 NOP 로 지웠다
        call rom_check                      ; 33C9  롬 검사
        ld (mcu_dl1_idx),a                  ; 33CC
        ld (mcu_dl2_idx),a                  ; 33CF  보호칩에서 받는 둘째 램 코드의 진행 번호

; 전체 흐름: 제목, 시작 화면과 게임, 또는 데모
main_loop:
        ld a,(dsw1)                         ; 33D2  딥스위치 1
        bit 2,a                             ; 33D5  무료 플레이면 제목을 건너뛴다
        jr nz,main_game                     ; 33D7  게임 한 판
        call title                          ; 33D9  제목 화면
        ld a,(credits)                      ; 33DC  크레딧 수
        or a                                ; 33DF
        jr z,main_demo                      ; 33E0  크레딧이 없으면 데모를 하나 보여 준다
        jr main_game                        ; 33E2

; 게임 한 판
main_game:
        call play_game                      ; 33E4  시작부터 게임 오버까지
        ld a,0c0h                           ; 33E7
        ld (SND_CMD),a                      ; 33E9  사운드 CPU 에 보내는 명령
        call bgm_stop                       ; 33EC  배경음악을 멈춘다
        ld a,(dsw1)                         ; 33EF  딥스위치 1
        bit 2,a                             ; 33F2
        jr nz,main_game                     ; 33F4
        ld a,(credits)                      ; 33F6  크레딧 수
        or a                                ; 33F9
        jr nz,main_game                     ; 33FA
        ld (demo_no),a                      ; 33FC  다음에 보여 줄 데모 번호
        jr main_loop                        ; 33FF  전체 흐름: 제목, 시작 화면과 게임, 또는 데모

; 크레딧이 없으면 데모를 하나 보여 준다
main_demo:
        call demo_play                      ; 3401  시연 한 판을 돌린다
        ld a,(credits)                      ; 3404  크레딧 수
        or a                                ; 3407
        jr nz,main_game                     ; 3408  게임 한 판
        ld hl,demo_no                       ; 340A  다음에 보여 줄 데모 번호
        inc (hl)                            ; 340D
        ld a,(hl)                           ; 340E
        cp 03h                              ; 340F  데모는 세 가지
        jr c,main_loop                      ; 3411  전체 흐름: 제목, 시작 화면과 게임, 또는 데모
        ld (hl),00h                         ; 3413
        jr main_loop                        ; 3415

;------------------------------------------------------------------------------
; 딥스위치를 읽어 설정을 정한다
;   쓰는 곳: boot
settings_init:
        call read_dips                      ; 3417  딥스위치 세 개를 읽어 뒤집어 저장한다
        ld hl,hiscore                       ; 341A  최고 점수
        xor a                               ; 341D
        ld (hl),a                           ; 341E
        inc hl                              ; 341F
        ld (hl),a                           ; 3420
        inc hl                              ; 3421
        ld (hl),01h                         ; 3422  최고 점수는 10,000점에서 시작
        ld hl,score                         ; 3424  현재 플레이어 점수
        ld de,score_p2                      ; 3427  2번 플레이어 점수
        ld b,03h                            ; 342A
L_342C:
        ld (hl),a                           ; 342C
        ld (de),a                           ; 342D
        inc hl                              ; 342E
        inc de                              ; 342F
        djnz L_342C                         ; 3430
        call coin_setup                     ; 3432  딥스위치 2 에서 요금을 읽는다
        ld a,01h                            ; 3435
        ld (num_players),a                  ; 3437  플레이어 수
        xor a                               ; 343A
        ld (coin_prev1),a                   ; 343B  직전 동전 입력
        ld (coin_prev2),a                   ; 343E  직전 서비스 동전 입력
        ld b,03h                            ; 3441
        ld a,(dsw3)                         ; 3443  딥스위치 3
        bit 7,a                             ; 3446
        jr z,L_344C                         ; 3448
        ld b,23h                            ; 344A  딥스위치 3 의 비트7(투입구 한쪽만)이면 비트5 도 켠다. 둘째 투입구를 막는 신호로 보인다(추측)
L_344C:
        ld a,b                              ; 344C
        ld (CONTROL),a                      ; 344D  제어 포트
        ld (ctl_shadow),a                   ; 3450  제어 포트 D50E 에 마지막으로 쓴 값
        ld a,0c0h                           ; 3453
        ld (SND_CMD),a                      ; 3455  사운드 CPU 에 보내는 명령
        call bgm_stop                       ; 3458  배경음악을 멈춘다
        ld a,(dsw1)                         ; 345B  딥스위치 1
        rrca                                ; 345E  비트3~4 가 목숨 수
        rrca                                ; 345F
        rrca                                ; 3460
        and 03h                             ; 3461
        add a,02h                           ; 3463
        ld (start_lives),a                  ; 3465  시작 목숨 수
        ld a,(dsw1)                         ; 3468
        and 03h                             ; 346B  비트0~1 이 보너스 목숨 점수
        inc a                               ; 346D
        ld hl,tbl_extra_score-3             ; 346E
L_3471:
        inc hl                              ; 3471
        inc hl                              ; 3472
        inc hl                              ; 3473
        dec a                               ; 3474
        jr nz,L_3471                        ; 3475
        ld de,extra_score                   ; 3477  보너스 목숨을 주는 점수
        ld bc,0003h                         ; 347A
        ldir                                ; 347D
        ; 숨은 글자로 가는 발판을 램에 만든다: 8246h 에 DD E9 (jp (ix)), 8248h 에 2F1Fh
        ld a,0ddh                           ; 347F
        ld (secret_flag),a                  ; 3481  시작 버튼마다 숨은 루틴을 한 번만 부르게 하는 표시
        ld hl,secret_jump                   ; 3484  램에 만들어 둔 두 바이트 코드 DD E9
        ld (hl),a                           ; 3487
        inc hl                              ; 3488
        ld a,0e9h                           ; 3489
        ld (hl),a                           ; 348B
        ld bc,secret_check                  ; 348C  [숨은 코드] 남은 크레딧이 정확히 4개였는지 본다
        ld hl,secret_target                 ; 348F  숨은 코드 쪽 주소를 담는 자리
        ld (hl),c                           ; 3492
        inc hl                              ; 3493
        ld (hl),b                           ; 3494
        ld hl,snd_ch                        ; 3495  배경음악 채널 구조체
        ld b,0a0h                           ; 3498
        xor a                               ; 349A
L_349B:
        ld (hl),a                           ; 349B
        inc hl                              ; 349C
        djnz L_349B                         ; 349D
        ret                                 ; 349F

;------------------------------------------------------------------------------
; 보너스 목숨 점수(BCD, 낮은 자리부터): 10,000 / 15,000 / 20,000 / 25,000
tbl_extra_score:
        db 00h,00h,01h                      ; 34A0
        db 00h,50h,01h                      ; 34A3
        db 00h,00h,02h                      ; 34A6
        db 00h,50h,02h                      ; 34A9

;------------------------------------------------------------------------------
; [보호 장치 1] 롬 32KB 를 모두 더한 8비트 합이 0 인지 본다
;   판본 B 는 끝부분을 '항상 0 을 돌려준다'로 바꿔 검사를 무력하게 만들었다.
;   쓰는 곳: boot
rom_check:
        nop                                 ; 34AC
        ld b,00h                            ; 34AD
        ld h,b                              ; 34AF
        ld l,b                              ; 34B0
L_34B1:
        ld a,(hl)                           ; 34B1
        add a,b                             ; 34B2
        ld b,a                              ; 34B3
        inc hl                              ; 34B4
        ld a,h                              ; 34B5
        xor 80h                             ; 34B6  8000h 에 닿으면 A = 0
        ld (WATCHDOG),a                     ; 34B8  워치독 초기화
        jr nz,L_34B1                        ; 34BB
        xor b                               ; 34BD
        ret z                               ; 34BE
        ld hl,txt_bad_rom                   ; 34BF  ( BAD ROM 0000H-7FFFH )
        ld bc,0017h                         ; 34C2

; 오류 문구를 띄우고 영원히 멈춘다
fatal_screen:
        push hl                             ; 34C5
        push bc                             ; 34C6
        xor a                               ; 34C7
        ld (cur_player),a                   ; 34C8  현재 플레이어
        call flip_set                       ; 34CB  화면을 뒤집을지 정한다
        ld a,01h                            ; 34CE
        ld (gfx_set),a                      ; 34D0  현재 불러온 그림 묶음
        call screen_setup                   ; 34D3  화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
        pop bc                              ; 34D6
        pop hl                              ; 34D7
        ld de,VRAM_TXT+184h                 ; 34D8  가운데 줄
        ldir                                ; 34DB

; 워치독만 건드리며 멈춰 있는다
fatal_loop:
        ld (WATCHDOG),a                     ; 34DD  워치독 초기화
        jr fatal_loop                       ; 34E0

;------------------------------------------------------------------------------
; 롬 오류 문구 23글자(FF 끝 표시가 없다)
txt_bad_rom:
        db 07h,00h,29h,1ch,30h,00h,1fh,2fh,20h,00h,10h,10h,10h,10h,2bh,2ah ; 34E2  "( BAD ROM 0000H-"
        db 17h,27h,27h,27h,2bh,00h,08h      ; 34F2  "7FFFH )"

;------------------------------------------------------------------------------
; 보호칩 오류 문구 10글자
txt_bad_hw:
        db 07h,00h,29h,1ch,30h,00h,2bh,26h,00h,08h ; 34F9  "( BAD HW )"

;------------------------------------------------------------------------------
; 딥스위치 세 개를 읽어 뒤집어 저장한다
;   2, 3번은 0번 소리 칩의 입력 포트에 물려 있다.
;   쓰는 곳: settings_init
read_dips:
        ld a,(IN_DSW1)                      ; 3503  딥스위치 1
        cpl                                 ; 3506
        ld (dsw1),a                         ; 3507
        ld hl,3f07h                         ; 350A  소리 칩 7번 레지스터 = 3Fh (입출력 포트를 입력으로)
        ld (AY0_ADDR),hl                    ; 350D  0번 소리 칩 레지스터 번호
        ld a,0eh                            ; 3510
        ld (AY0_ADDR),a                     ; 3512
        ld a,(AY0_DATA)                     ; 3515  0번 소리 칩 자료
        cpl                                 ; 3518
        ld (dsw2),a                         ; 3519  딥스위치 2
        ld a,0fh                            ; 351C
        ld (AY0_ADDR),a                     ; 351E
        ld a,(AY0_DATA)                     ; 3521
        cpl                                 ; 3524
        ld (dsw3),a                         ; 3525  딥스위치 3
        ret                                 ; 3528

;==============================================================================
; 게임 한 판의 흐름
;==============================================================================

;------------------------------------------------------------------------------
; 시작부터 게임 오버까지
;   쓰는 곳: main_game
play_game:
        call start_screen                   ; 3529  PUSH ..
        ld a,00h                            ; 352C
        ld (demo_mode),a                    ; 352E  데모 상태

; 한 사람의 차례
play_turn:
        ld a,(resume_flag)                  ; 3531  두 번째 플레이어가 이어서 하는 중인지
        or a                                ; 3534
        jr nz,play_resume                   ; 3535  이어서 하는 차례
        call show_player                    ; 3537  2인용이면 PLAYER 번호를 띄운다
        call intro_scene                    ; 353A  처음 시작할 때만 옥상 침투 장면을 보여 준다
        ld a,01h                            ; 353D
        ld (resume_flag),a                  ; 353F
        call stage_start                    ; 3542  스테이지를 시작한다
        jr play_result                      ; 3545  스테이지가 끝난 까닭에 따라 나눈다

; 이어서 하는 차례
play_resume:
        call show_player                    ; 3547  2인용이면 PLAYER 번호를 띄운다
        call bgm_start                      ; 354A  라운드에 맞는 배경음악을 튼다
        call stage_resume                   ; 354D  스테이지를 이어서 시작한다

; 스테이지가 끝난 까닭에 따라 나눈다
play_result:
        or a                                ; 3550
        jr z,play_next_stage                ; 3551  0 이면 스테이지를 깼다
        ld a,(lives)                        ; 3553  남은 목숨
        or a                                ; 3556
        jp m,play_over                      ; 3557  목숨이 다 떨어졌으면
        ld a,(num_players)                  ; 355A  플레이어 수
        dec a                               ; 355D
        jr z,play_turn                      ; 355E  혼자 하면 바로 다시
        ld a,(save_player)                  ; 3560  쉬고 있는 플레이어의 저장 공간
        or a                                ; 3563
        jp m,play_turn                      ; 3564  상대가 이미 끝났으면 계속 혼자
        call swap_players                   ; 3567  두 사람의 상태를 바꿔치기한다
        jr play_turn                        ; 356A

; 게임 오버
play_over:
        xor a                               ; 356C
        ld (msg_which),a                    ; 356D  GAME OVER 에 플레이어 번호를 붙일지
        call show_game_over                 ; 3570  GAME OVER 를 띄운다
        ld a,(num_players)                  ; 3573  플레이어 수
        dec a                               ; 3576
        ret z                               ; 3577
        call swap_players                   ; 3578  두 사람의 상태를 바꿔치기한다
        ld a,(lives)                        ; 357B  남은 목숨
        or a                                ; 357E
        jp p,play_turn                      ; 357F  한 사람의 차례
        ld a,(cur_player)                   ; 3582  현재 플레이어
        or a                                ; 3585
        call nz,swap_players                ; 3586
        ld a,01h                            ; 3589
        ld (msg_which),a                    ; 358B  GAME OVER 에 플레이어 번호를 붙일지
        call show_game_over                 ; 358E  GAME OVER 를 띄운다
        ret                                 ; 3591

; 다음 스테이지를 만든다
play_next_stage:
        call stage_vars                     ; 3592  스테이지마다 새로 정하는 값
        call stage_init                     ; 3595  전등, 문, 지하 통로, 스크롤을 새로 정한다
        call elev_init                      ; 3598  엘리베이터를 처음 상태로 만든다
        jp play_resume                      ; 359B  이어서 하는 차례

;------------------------------------------------------------------------------
; 두 사람의 상태를 바꿔치기한다
;   쓰는 곳: start_2p, play_result, play_over
swap_players:
        ld a,(cur_player)                   ; 359E  현재 플레이어
        xor 01h                             ; 35A1
        ld (cur_player),a                   ; 35A3
        ld hl,save_player                   ; 35A6  쉬고 있는 플레이어의 저장 공간
        ld de,lives                         ; 35A9  남은 목숨
        call swap_byte                      ; 35AC  한 바이트 맞바꾸기
        ld de,score                         ; 35AF  현재 플레이어 점수
        call swap_3                         ; 35B2  3바이트
        ld de,resume_flag                   ; 35B5  두 번째 플레이어가 이어서 하는 중인지
        call swap_byte                      ; 35B8
        ld de,extra_given                   ; 35BB  보너스 목숨을 이미 받았는지
        call swap_byte                      ; 35BE
        ld de,round                         ; 35C1  현재 라운드
        call swap_byte                      ; 35C4
        ld de,start_floor                   ; 35C7  시작하거나 되살아날 층
        call swap_byte                      ; 35CA
        ld de,stage_time                    ; 35CD  스테이지 경과 시간의 아래 바이트
        call swap_byte                      ; 35D0
        call swap_byte                      ; 35D3
        ld de,tick_speed                    ; 35D6  한 틱의 화면 주사 횟수 원본
        call swap_byte                      ; 35D9
        ld de,last_ai_delay                 ; 35DC  직전에 정한 적의 대기 시간
        call swap_byte                      ; 35DF
        ld de,bullet_speed                  ; 35E2  적 총알의 속도
        call swap_byte                      ; 35E5
        ld de,door_stay                     ; 35E8  문 안에 머무는 시간
        call swap_byte                      ; 35EB
        ld de,wall_table0                   ; 35EE  지하층의 벽 표
        call swap_8                         ; 35F1  8바이트
        ld de,basement_shaft                ; 35F4  지하로 내려가는 엘리베이터가 있는 통로 번호
        call swap_byte                      ; 35F7
        ld de,elev_double0                  ; 35FA  첫 엘리베이터가 2단인지
        call swap_elev_dbl                  ; 35FD  엘리베이터마다 한 바이트씩
        ld de,lamps                         ; 3600  층별 전등
        call swap_23                        ; 3603  23바이트
        ld de,red_door                      ; 3606  층별 빨간 문의 번호
        call swap_31                        ; 3609  31바이트
        ld de,door_exist                    ; 360C  층별로 문이 있는 자리 비트맵
        call swap_31                        ; 360F
        ret                                 ; 3612

;------------------------------------------------------------------------------
; 한 바이트 맞바꾸기
;   쓰는 곳: swap_players, swap_n, swap_elev_dbl
swap_byte:
        ld a,(de)                           ; 3613
        ld c,(hl)                           ; 3614
        ld (hl),a                           ; 3615
        ld a,c                              ; 3616
        ld (de),a                           ; 3617
        inc hl                              ; 3618
        inc de                              ; 3619
        ret                                 ; 361A

;------------------------------------------------------------------------------
; 3바이트
;   쓰는 곳: swap_players
swap_3:
        ld b,03h                            ; 361B

; B 바이트
swap_n:
        call swap_byte                      ; 361D  한 바이트 맞바꾸기
        djnz swap_n                         ; 3620
        ret                                 ; 3622

;------------------------------------------------------------------------------
; 8바이트
;   쓰는 곳: swap_players
swap_8:
        ld b,08h                            ; 3623
        jr swap_n                           ; 3625  B 바이트

;------------------------------------------------------------------------------
; 23바이트(전등)
;   쓰는 곳: swap_players
swap_23:
        ld b,17h                            ; 3627
        jr swap_n                           ; 3629  B 바이트

;------------------------------------------------------------------------------
; 31바이트(문)
;   쓰는 곳: swap_players
swap_31:
        ld b,1fh                            ; 362B
        jr swap_n                           ; 362D  B 바이트

;------------------------------------------------------------------------------
; 엘리베이터마다 한 바이트씩(2단 여부)
;   쓰는 곳: swap_players
swap_elev_dbl:
        ld b,0ah                            ; 362F  열 대만 옮긴다. 열한째는 2단이 될 수 없어 문제가 없다
L_3631:
        push bc                             ; 3631
        call swap_byte                      ; 3632  한 바이트 맞바꾸기
        ld bc,0007h                         ; 3635
        ex de,hl                            ; 3638
        add hl,bc                           ; 3639
        ex de,hl                            ; 363A
        pop bc                              ; 363B
        djnz L_3631                         ; 363C
        ret                                 ; 363E

;------------------------------------------------------------------------------
; 라운드에 맞는 배경음악을 튼다
;   쓰는 곳: play_resume, intro_land, stage_cleared
bgm_start:
        ld a,(demo_mode)                    ; 363F  데모 상태
        or a                                ; 3642
        ret nz                              ; 3643
        call bgm_select                     ; 3644  배경음악을 고른다
        nop                                 ; 3647  NOP 두 개가 남아 있다
        nop                                 ; 3648
        call snd_enqueue                    ; 3649  snd_request 의 곡을 대기열에 넣는다
        ret                                 ; 364C

;------------------------------------------------------------------------------
; 배경음악을 멈춘다
;   쓰는 곳: stage_end, main_game, settings_init, tilt, stage_death_bgm, stage_death
bgm_stop:
        ld a,80h                            ; 364D
        ld (snd_request),a                  ; 364F  다음에 틀 배경음악
        call snd_enqueue                    ; 3652  snd_request 의 곡을 대기열에 넣는다
        ret                                 ; 3655

;------------------------------------------------------------------------------
; 효과음 명령을 보낸다(데모에서는 소리를 내지 않는다)
;   쓰는 곳: door_500, elev_sound, kick_check, lamp_start, lamp_vs_enemy, scream_tick 외 17곳
play_sound:
        ld b,a                              ; 3656
        ld a,(demo_mode)                    ; 3657  데모 상태
        or a                                ; 365A
        ret nz                              ; 365B
        ld a,b                              ; 365C
        ld (SND_CMD),a                      ; 365D  사운드 CPU 에 보내는 명령
        ret                                 ; 3660

;==============================================================================
; 엘리베이터에 탄 사람과 추락
;==============================================================================

;------------------------------------------------------------------------------
; 엘리베이터에 탄 사람의 층과 벽 충돌을 처리한다(복도면 벽 검사로)
;   쓰는 곳: kick_update, actor_walkable
actor_ride:
        ld a,(ix+ACT_LOC)                   ; 3661  있는 곳
        or a                                ; 3664  층 바닥인가
        jp nz,L_366B                        ; 3665
        jp floor_collide                    ; 3668  복도에 있는 사람의 벽 충돌과 엘리베이터 타기를 처리한다
L_366B:
        ; 엘리베이터 높이에 발 높이를 더해 지금 몇 층에 있는지 정한다
        call my_elev                        ; 366B  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld b,(iy+ELV_FLOOR)                 ; 366E  현재 층
        ld a,(ix+ACT_FEET)                  ; 3671  층 바닥에서 발까지의 높이
        add a,(iy+ELV_OFS)                  ; 3674  층 바닥에서 떨어진 높이
        cp 30h                              ; 3677  한 층 높이를 넘지 않으면 아래층
        jr nc,L_367C                        ; 3679
        dec b                               ; 367B
L_367C:
        ld a,b                              ; 367C
        add a,(ix+ACT_LOC)                  ; 367D  지붕에 있으면 한 층 위
        ld b,a                              ; 3680
        ld a,(ix+ACT_ELEV)                  ; 3681  타고 있는 엘리베이터 번호 또는 문 번호
        and 80h                             ; 3684  2단의 아래 칸이면 두 층 아래
        jr z,L_368A                         ; 3686
        dec b                               ; 3688
        dec b                               ; 3689
L_368A:
        ld (ix+ACT_FLOOR),b                 ; 368A  층
        call check_crushed                  ; 368D  천장에 깔렸는지 본다
        ld a,(ix+ACT_MOTION)                ; 3690  동작
        cp 05h                              ; 3693  쓰러짐인가
        ret z                               ; 3695
        ld b,(ix+ACT_XL)                    ; 3696  왼쪽 x
        ld c,(ix+ACT_XR)                    ; 3699  오른쪽 x
        ld d,(iy+ELV_XL)                    ; 369C  통로 왼쪽 x
        ld e,(iy+ELV_XR)                    ; 369F  통로 오른쪽 x
        ; 오른쪽 벽을 넘었는가
        ld a,e                              ; 36A2
        sub c                               ; 36A3
        ld h,a                              ; 36A4
        jp c,ride_exit_right                ; 36A5  오른쪽으로 나가려 한다
        ; 왼쪽 벽을 넘었는가
        ld a,b                              ; 36A8
        sub d                               ; 36A9
        ld h,a                              ; 36AA
        jp c,ride_exit_left                 ; 36AB  왼쪽으로 나가려 한다
        ld a,(ix+ACT_LOC)                   ; 36AE  있는 곳
        dec a                               ; 36B1
        ret z                               ; 36B2  안에 있으면 벽만 보면 된다
        ; 지붕에서는 가운데의 줄(폭 10화소씩)을 지나갈 수 없다
        ld a,b                              ; 36B3
        add a,c                             ; 36B4
        sub d                               ; 36B5
        sub e                               ; 36B6
        jp p,ride_rope_right                ; 36B7  줄의 오른쪽에 있을 때
        ld a,d                              ; 36BA
        add a,0ah                           ; 36BB
        sub c                               ; 36BD
        ld h,a                              ; 36BE
        jp c,ride_rope_push_l               ; 36BF  줄에 막힘: 왼쪽으로 밀어낸다
        ret                                 ; 36C2

; 줄의 오른쪽에 있을 때
ride_rope_right:
        ld a,b                              ; 36C3
        add a,0ah                           ; 36C4
        sub e                               ; 36C6
        ld h,a                              ; 36C7
        jp c,ride_rope_push_r               ; 36C8  줄에 막힘: 오른쪽으로 밀어낸다
        ret                                 ; 36CB

; 줄에 막힘: 왼쪽으로 밀어낸다
ride_rope_push_l:
        ld (ix+ACT_BLOCK),03h               ; 36CC  막힌 방향
        jp actor_push_left                  ; 36D0  H 만큼 왼쪽으로 밀어낸다

; 줄에 막힘: 오른쪽으로 밀어낸다
ride_rope_push_r:
        ld (ix+ACT_BLOCK),03h               ; 36D3  막힌 방향
        jp actor_push_right                 ; 36D7  H 만큼 오른쪽으로 밀어낸다

; 오른쪽으로 나가려 한다
ride_exit_right:
        ld a,(ix+ACT_MOTION)                ; 36DA  동작
        cp 08h                              ; 36DD  착지하는 중에는 못 나간다
        jp z,actor_push_left                ; 36DF  H 만큼 왼쪽으로 밀어낸다
        ld a,(ix+ACT_DX)                    ; 36E2  가로 속도
        or a                                ; 36E5
        jp z,actor_push_left                ; 36E6
        ret m                               ; 36E9
        ld a,(ix+ACT_FLOOR)                 ; 36EA  층
        cp 1fh                              ; 36ED  옥상에서는 벽
        jp z,ride_wall_right                ; 36EF  바닥 높이가 안 맞아 벽에 막힌다
        exx                                 ; 36F2
        ld b,(ix+ACT_TOP)                   ; 36F3  머리 높이
        ld c,(ix+ACT_FEET)                  ; 36F6  층 바닥에서 발까지의 높이
        ld d,(iy+ELV_OFS)                   ; 36F9  층 바닥에서 떨어진 높이
        ld a,b                              ; 36FC
        add a,d                             ; 36FD
        cp 30h                              ; 36FE  머리가 위층 바닥에 닿지 않는 높이면 지금 층으로 나갈 수 있다
        jp c,ride_off_same                  ; 3700  지금 층으로 내린다
        ld a,(iy+ELV_FLOOR)                 ; 3703  현재 층
        cp 1eh                              ; 3706
        jp z,L_3712                         ; 3708
        ld a,c                              ; 370B
        add a,d                             ; 370C
        cp 34h                              ; 370D  발이 위층 바닥보다 높으면 위층으로 나갈 수 있다
        jp nc,ride_off_up                   ; 370F  위층으로 내린다
L_3712:
        exx                                 ; 3712

; 바닥 높이가 안 맞아 벽에 막힌다
ride_wall_right:
        ld (ix+ACT_BLOCK),04h               ; 3713  막힌 방향
        jp actor_push_left                  ; 3717  H 만큼 왼쪽으로 밀어낸다

; 왼쪽으로 나가려 한다
ride_exit_left:
        ld a,(ix+ACT_MOTION)                ; 371A  동작
        cp 08h                              ; 371D  착지인가
        jp z,actor_push_right               ; 371F  H 만큼 오른쪽으로 밀어낸다
        ld a,(ix+ACT_DX)                    ; 3722  가로 속도
        or a                                ; 3725
        jp z,actor_push_right               ; 3726
        ret p                               ; 3729
        ld a,(ix+ACT_FLOOR)                 ; 372A  층
        cp 1fh                              ; 372D
        jp z,ride_wall_left                 ; 372F  바닥 높이가 안 맞아 벽에 막힌다
        exx                                 ; 3732
        ld b,(ix+ACT_TOP)                   ; 3733  머리 높이
        ld c,(ix+ACT_FEET)                  ; 3736  층 바닥에서 발까지의 높이
        ld d,(iy+ELV_OFS)                   ; 3739  층 바닥에서 떨어진 높이
        ld a,b                              ; 373C
        add a,d                             ; 373D
        cp 30h                              ; 373E
        jp c,ride_off_same                  ; 3740  지금 층으로 내린다
        ld a,(ix+ACT_FLOOR)                 ; 3743  층
        cp 1eh                              ; 3746
        jp z,L_3752                         ; 3748
        ld a,c                              ; 374B
        add a,d                             ; 374C
        cp 34h                              ; 374D
        jp nc,ride_off_up                   ; 374F  위층으로 내린다
L_3752:
        exx                                 ; 3752

; 바닥 높이가 안 맞아 벽에 막힌다
ride_wall_left:
        ld (ix+ACT_BLOCK),04h               ; 3753  막힌 방향
        jp actor_push_right                 ; 3757  H 만큼 오른쪽으로 밀어낸다

; H 만큼(음수) 왼쪽으로 밀어낸다
actor_push_left:
        ld a,b                              ; 375A
        add a,h                             ; 375B
        ld (ix+ACT_XL),a                    ; 375C  왼쪽 x
        ld a,c                              ; 375F
        add a,h                             ; 3760
        ld (ix+ACT_XR),a                    ; 3761  오른쪽 x
        ret                                 ; 3764

; H 만큼 오른쪽으로 밀어낸다
actor_push_right:
        ld a,b                              ; 3765
        sub h                               ; 3766
        ld (ix+ACT_XL),a                    ; 3767  왼쪽 x
        ld a,c                              ; 376A
        sub h                               ; 376B
        ld (ix+ACT_XR),a                    ; 376C  오른쪽 x
        ret                                 ; 376F

; 지금 층으로 내린다
ride_off_same:
        ld a,c                              ; 3770
        add a,d                             ; 3771
        ld c,a                              ; 3772
        ld d,0ffh                           ; 3773
        jp ride_off                         ; 3775  내린 층을 계산하고 복도로 바꾼다

; 위층으로 내린다
ride_off_up:
        sub 30h                             ; 3778
        ld c,a                              ; 377A
        ld d,00h                            ; 377B
        jp ride_off                         ; 377D  내린 층을 계산하고 복도로 바꾼다

; 내린 층을 계산하고 복도로 바꾼다
ride_off:
        ld a,(iy+ELV_FLOOR)                 ; 3780  현재 층
        add a,(ix+ACT_LOC)                  ; 3783  있는 곳
        add a,d                             ; 3786
        ld b,a                              ; 3787
        ld a,(ix+ACT_ELEV)                  ; 3788  타고 있는 엘리베이터 번호 또는 문 번호
        rla                                 ; 378B  2단 아래 칸이면 두 층을 뺀다
        rla                                 ; 378C
        and 01h                             ; 378D
        add a,a                             ; 378F
        neg                                 ; 3790
        add a,b                             ; 3792
        ld (ix+ACT_FLOOR),a                 ; 3793  층
        ld (ix+ACT_LOC),00h                 ; 3796  있는 곳 = 층 바닥
        jp hop_start                        ; 379A  발밑이 없어졌다: 떨어지는 동작을 시작한다

;------------------------------------------------------------------------------
; 발밑이 없어졌다: 떨어지는 동작(뛰기의 뒷부분)을 시작한다
;   C = 바닥에서 발까지의 높이. 그 높이에 맞는 뛰기 그림을 표에서 찾는다.
;   쓰는 곳: ride_off, step_r_roof, step_l_roof, step_r_car, step_l_car
hop_start:
        ld a,(ix+ACT_MOTION)                ; 379D  동작
        cp 07h                              ; 37A0  발차기 중이면 자세를 유지
        jr nz,L_37A8                        ; 37A2
        call kick_fall                      ; 37A4  발차기 중에 떨어질 때는 높이만 고친다
        ret                                 ; 37A7
L_37A8:
        ld (ix+ACT_MOTION),03h              ; 37A8  동작 = 뛰기
        ld b,05h                            ; 37AC
        ld hl,tbl_hop+21                    ; 37AE
        ld de,0004h                         ; 37B1
        ld a,c                              ; 37B4
L_37B5:
        cp (hl)                             ; 37B5
        jp nc,hop_set                       ; 37B6  표에서 찾은 칸을 넣는다
        add hl,de                           ; 37B9
        djnz L_37B5                         ; 37BA
        ld hl,tbl_hop+45                    ; 37BC

; 표에서 찾은 칸(머리, 발, 그림, 시간)을 넣는다
hop_set:
        dec hl                              ; 37BF
        ld a,(hl)                           ; 37C0
        ld (ix+ACT_TOP),a                   ; 37C1  머리 높이
        inc hl                              ; 37C4
        ld a,(hl)                           ; 37C5
        ld (ix+ACT_FEET),a                  ; 37C6  층 바닥에서 발까지의 높이
        inc hl                              ; 37C9
        ld a,(hl)                           ; 37CA
        ld (ix+ACT_FRAME),a                 ; 37CB  그림 번호
        inc hl                              ; 37CE
        ld a,(hl)                           ; 37CF
        ld (ix+ACT_ANIM),a                  ; 37D0  동작 안의 시간
        ret                                 ; 37D3

;------------------------------------------------------------------------------
; 발차기 중에 떨어질 때는 높이만 고친다
;   쓰는 곳: hop_start
kick_fall:
        ld a,c                              ; 37D4
        cp 06h                              ; 37D5
        jr nc,L_37DB                        ; 37D7
        ld c,06h                            ; 37D9
L_37DB:
        ld a,c                              ; 37DB
        sub (ix+ACT_FEET)                   ; 37DC  층 바닥에서 발까지의 높이
        add a,(ix+ACT_TOP)                  ; 37DF  머리 높이
        ld (ix+ACT_TOP),a                   ; 37E2
        ld (ix+ACT_FEET),c                  ; 37E5
        ret                                 ; 37E8

;------------------------------------------------------------------------------
; 지붕에 탄 사람이 통로 천장에 깔렸는지 본다
;   쓰는 곳: actor_ride
check_crushed:
        ld a,(ix+ACT_LOC)                   ; 37E9  있는 곳
        dec a                               ; 37EC
        ret z                               ; 37ED  안에 있으면 안전
        ld a,(ix+ACT_ELEV)                  ; 37EE  타고 있는 엘리베이터 번호 또는 문 번호
        and 80h                             ; 37F1
        ret nz                              ; 37F3  2단의 아래 칸
        ld a,(iy+ELV_TOP)                   ; 37F4  다닐 수 있는 맨 위층
        sub (iy+ELV_FLOOR)                  ; 37F7  현재 층
        cp 02h                              ; 37FA  통로 맨 위 근처일 때만
        ret nc                              ; 37FC
        ld a,(iy+ELV_OFS)                   ; 37FD  층 바닥에서 떨어진 높이
        add a,(ix+ACT_TOP)                  ; 3800  머리 높이
        cp 30h                              ; 3803  머리가 천장에 닿았다
        ret c                               ; 3805
        ld (ix+ACT_MOTION),06h              ; 3806  깔림
        ld (ix+ACT_ANIM),00h                ; 380A  동작 안의 시간
        ld a,(actor_no)                     ; 380E  처리 중인 인물 번호
        or a                                ; 3811
        jr z,crushed_player                 ; 3812  주인공이 깔렸다
        ld a,02h                            ; 3814
        ld (fall_t),a                       ; 3816  비명 소리 재생 제한 시간
        ; 주인공이 같은 엘리베이터에 타고 있으면 깔아 죽인 점수를 준다
        ld a,(player+ACT_LOC)               ; 3819  주인공 있는 곳
        dec a                               ; 381C
        ret nz                              ; 381D
        ld a,(player+ACT_ELEV)              ; 381E  주인공 타고 있는 엘리베이터 번호 또는 문 번호
        xor (ix+ACT_ELEV)                   ; 3821  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 3824
        call z,score_crush                  ; 3826  엘리베이터로 깔아뭉갠 점수
        ret                                 ; 3829

; 주인공이 깔렸다
crushed_player:
        ld a,02h                            ; 382A
        ld (scream_t),a                     ; 382C  비명 소리 재생 제한 시간
        ret                                 ; 382F

;==============================================================================
; 쓰러지는 동작
;==============================================================================

; 쓰러지거나 깔린 사람의 한 틱
dying_update:
        ld a,(ix+ACT_ANIM)                  ; 3830  동작 안의 시간
        or a                                ; 3833
        jp z,dying_first                    ; 3834  첫 틱
        cp 01h                              ; 3837
        jp z,L_3880                         ; 3839
        inc (ix+ACT_ANIM)                   ; 383C
        ld b,a                              ; 383F
        ld c,11h                            ; 3840  적은 17틱
        ld a,(actor_no)                     ; 3842  처리 중인 인물 번호
        or a                                ; 3845
        jp nz,L_384B                        ; 3846
        ld c,28h                            ; 3849  주인공은 40틱 뒤에
L_384B:
        ld a,b                              ; 384B
        cp c                                ; 384C
        jp c,L_3884                         ; 384D
        ld b,a                              ; 3850
        ld a,(actor_no)                     ; 3851
        or a                                ; 3854
        jp nz,dying_end                     ; 3855  사라진다
        ld a,b                              ; 3858
        cp 3ch                              ; 3859  60틱까지 누워 있다가
        jp c,dying_wait                     ; 385B  누워 있는 동안에도 엘리베이터에 깔리는지는 본다

; 사라진다. 다시 나올 시간을 넣는다
dying_end:
        ld a,0ffh                           ; 385E
        ld (ix+ACT_MOTION),a                ; 3860  동작
        ld (ix+ACT_VIS),a                   ; 3863  보임 상태
        ld a,(spawn_delay)                  ; 3866  적이 다시 나오기까지의 시간
        ld (ix+ACT_TIMER),a                 ; 3869  범용 시간
        ld hl,(overlay_spr)                 ; 386C  에스컬레이터 덮개 스프라이트 주소
        ld (hl),a                           ; 386F
        ld de,0005h                         ; 3870
        add hl,de                           ; 3873
        ld (hl),a                           ; 3874
        ret                                 ; 3875

; 첫 틱
dying_first:
        call dying_begin                    ; 3876  쓰러지기 시작: 공중이면 그 높이에서 떨어진다
        call scream_tick                    ; 3879  비명 소리를 정해진 만큼만 되풀이한다
        call body_vs_elev                   ; 387C  쓰러진 몸이 엘리베이터에 깔리는지 본다
        ret                                 ; 387F
L_3880:
        call dying_drop                     ; 3880  4화소씩 떨어지며 두 그림을 번갈아 보여 준다
        ret                                 ; 3883
L_3884:
        call dying_anim                     ; 3884  4틱마다 표의 다음 그림으로
        call body_vs_elev                   ; 3887
        ret                                 ; 388A

; 누워 있는 동안에도 엘리베이터에 깔리는지는 본다
dying_wait:
        call body_vs_elev                   ; 388B  쓰러진 몸이 엘리베이터에 깔리는지 본다
        ret                                 ; 388E

;------------------------------------------------------------------------------
; 쓰러지기 시작: 공중이면 그 높이에서 떨어진다
;   쓰는 곳: dying_first
dying_begin:
        ld (ix+ACT_FRAME),05h               ; 388F  그림 번호
        inc (ix+ACT_ANIM)                   ; 3893  동작 안의 시간
        ld a,(ix+ACT_TOP)                   ; 3896  머리 높이
        sub 0fh                             ; 3899
        jp c,dying_low                      ; 389B  바닥에 있을 때의 몸 높이
        ld (ix+ACT_FEET),a                  ; 389E  층 바닥에서 발까지의 높이
        jp L_38AC                           ; 38A1

; 바닥에 있을 때의 몸 높이
dying_low:
        ld (ix+ACT_TOP),15h                 ; 38A4  머리 높이
        ld (ix+ACT_FEET),06h                ; 38A8  층 바닥에서 발까지의 높이
L_38AC:
        ld a,(ix+ACT_LOC)                   ; 38AC  있는 곳
        or a                                ; 38AF  층 바닥인가
        jp nz,L_38B7                        ; 38B0
        call body_place                     ; 38B3  쓰러진 몸이 통로에 걸쳤는지 보고, 추락할지 가장자리에 걸칠지 정한다
        ret                                 ; 38B6
L_38B7:
        call body_in_car                    ; 38B7  엘리베이터 안에서 쓰러지면 벽 안쪽으로 맞춘다
        ret                                 ; 38BA

;------------------------------------------------------------------------------
; 4화소씩 떨어지며 두 그림을 번갈아 보여 준다
;   쓰는 곳: dying_first
dying_drop:
        ld a,0bh                            ; 38BB
        sub (ix+ACT_FRAME)                  ; 38BD  그림 번호
        ld (ix+ACT_FRAME),a                 ; 38C0
        ld a,(ix+ACT_FEET)                  ; 38C3  층 바닥에서 발까지의 높이
        sub 04h                             ; 38C6
        cp 07h                              ; 38C8
        jp nc,L_38D9                        ; 38CA
        ld (ix+ACT_FEET),06h                ; 38CD
        ld (ix+ACT_TOP),15h                 ; 38D1  머리 높이
        inc (ix+ACT_ANIM)                   ; 38D5  동작 안의 시간
        ret                                 ; 38D8
L_38D9:
        ld (ix+ACT_FEET),a                  ; 38D9
        add a,0fh                           ; 38DC
        ld (ix+ACT_TOP),a                   ; 38DE
        ret                                 ; 38E1

;------------------------------------------------------------------------------
; 4틱마다 표의 다음 그림으로
;   쓰는 곳: dying_first
dying_anim:
        and 0fch                            ; 38E2
        srl a                               ; 38E4
        srl a                               ; 38E6
        ld l,a                              ; 38E8
        ld h,00h                            ; 38E9
        call dying_table                    ; 38EB  주인공인지 적인지, 쓰러짐인지 깔림인지에 따라 그림표를 고른다
        add hl,de                           ; 38EE
        ld a,(ix+ACT_FRAME)                 ; 38EF  그림 번호
        cp 0dh                              ; 38F2  그림 13 은 '사라짐'
        jr z,L_38FB                         ; 38F4
        ld a,(hl)                           ; 38F6
        ld (ix+ACT_FRAME),a                 ; 38F7
        ret                                 ; 38FA
L_38FB:
        ld (ix+ACT_VIS),0ffh                ; 38FB  보임 상태 = 감춤
        ret                                 ; 38FF

;------------------------------------------------------------------------------
; 주인공인지 적인지, 쓰러짐인지 깔림인지에 따라 그림표를 고른다
;   쓰는 곳: dying_anim
dying_table:
        ld a,(actor_no)                     ; 3900  처리 중인 인물 번호
        or a                                ; 3903
        jr nz,L_3913                        ; 3904
        ld de,tbl_die_player                ; 3906  주인공이 쓰러지는 그림
        ld a,(ix+ACT_MOTION)                ; 3909  동작
        cp 05h                              ; 390C  쓰러짐인가
        ret z                               ; 390E
        ld de,tbl_crush_player              ; 390F  주인공이 깔리는 그림
        ret                                 ; 3912
L_3913:
        ld de,tbl_die_enemy                 ; 3913  적이 쓰러지는 그림
        ld a,(ix+ACT_MOTION)                ; 3916
        cp 05h                              ; 3919  쓰러짐인가
        ret z                               ; 391B
        ld de,tbl_crush_enemy               ; 391C  적이 깔리는 그림
        ret                                 ; 391F

;------------------------------------------------------------------------------
; 주인공이 쓰러지는 그림
tbl_die_player:
        db 04h,03h,05h,0ah,0ah,05h,0ah,05h,0ah,0dh,0dh,0dh ; 3920

;------------------------------------------------------------------------------
; 적이 쓰러지는 그림
tbl_die_enemy:
        db 04h,03h,05h,0ah,0dh,0dh,0dh,0dh  ; 392C

;------------------------------------------------------------------------------
; 주인공이 깔리는 그림
tbl_crush_player:
        db 04h,0bh,0bh,0bh,0ch,0ch,0ch,0ch,0dh,0dh,0dh,0dh ; 3934

;------------------------------------------------------------------------------
; 적이 깔리는 그림
tbl_crush_enemy:
        db 04h,0bh,0bh,0ch,0dh,0dh,0dh,0dh  ; 3940

;------------------------------------------------------------------------------
; 쓰러진 몸이 엘리베이터에 깔리는지 본다
;   쓰는 곳: dying_first, dying_wait
body_vs_elev:
        ld a,(ix+ACT_VIS)                   ; 3948  보임 상태
        inc a                               ; 394B
        ret z                               ; 394C
        ld a,(ix+ACT_LOC)                   ; 394D  있는 곳
        or a                                ; 3950  층 바닥인가
        jp z,body_floor_vs_elev             ; 3951  통로에 걸쳐 쓰러진 몸 위로 엘리베이터가 내려오는지 본다
        cp 02h                              ; 3954  엘리베이터 지붕인가
        ret nz                              ; 3956  지붕에 있을 때만
        ld a,(ix+ACT_ELEV)                  ; 3957  타고 있는 엘리베이터 번호 또는 문 번호
        and 80h                             ; 395A
        ret nz                              ; 395C
        call my_elev                        ; 395D  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(iy+ELV_TOP)                   ; 3960  다닐 수 있는 맨 위층
        sub (iy+ELV_FLOOR)                  ; 3963  현재 층
        cp 02h                              ; 3966
        ret nc                              ; 3968
        ld a,(iy+ELV_OFS)                   ; 3969  층 바닥에서 떨어진 높이
        add a,(ix+ACT_TOP)                  ; 396C  머리 높이
        cp 30h                              ; 396F
        ret c                               ; 3971
        call elev_req_addr                  ; 3972  이 사람이 탄 엘리베이터의 명령 칸 주소
        ld (hl),0feh                        ; 3975  그 엘리베이터를 아래로 비키게 한다
        ld (ix+ACT_MOTION),06h              ; 3977  동작 = 깔림
        call scream_start                   ; 397B  비명을 새로 지른다
        ret                                 ; 397E

; 통로에 걸쳐 쓰러진 몸 위로 엘리베이터가 내려오는지 본다
body_floor_vs_elev:
        ld a,(ix+ACT_ELEV)                  ; 397F  타고 있는 엘리베이터 번호 또는 문 번호
        cp 0ch                              ; 3982  0Ch = 통로에 걸치지 않음
        ret z                               ; 3984
        call my_elev                        ; 3985  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(iy+ELV_DBL)                   ; 3988  2단 엘리베이터인지
        add a,a                             ; 398B
        add a,(ix+ACT_FLOOR)                ; 398C  층
        sub (iy+ELV_FLOOR)                  ; 398F  현재 층
        ret c                               ; 3992
        ld a,(ix+ACT_TOP)                   ; 3993  머리 높이
        sub (iy+ELV_OFS)                    ; 3996  층 바닥에서 떨어진 높이
        ret c                               ; 3999
        call elev_req_addr                  ; 399A  이 사람이 탄 엘리베이터의 명령 칸 주소
        ld (hl),02h                         ; 399D  그 엘리베이터를 위로 비키게 한다
        ld (ix+ACT_MOTION),06h              ; 399F  동작 = 깔림
        call scream_start                   ; 39A3  비명을 새로 지른다
        ret                                 ; 39A6

;------------------------------------------------------------------------------
; 이 사람이 탄 엘리베이터의 명령 칸 주소
;   쓰는 곳: body_vs_elev, body_floor_vs_elev
elev_req_addr:
        ld a,(ix+ACT_ELEV)                  ; 39A7  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 39AA
        ld l,a                              ; 39AC
        ld h,00h                            ; 39AD
        ld de,elev_req                      ; 39AF  엘리베이터 이동 명령 모음
        add hl,de                           ; 39B2
        ret                                 ; 39B3

;------------------------------------------------------------------------------
; 쓰러진 몸이 통로에 걸쳤는지 보고, 추락할지 가장자리에 걸칠지 정한다
;   쓰는 곳: dying_low
body_place:
        ld (ix+ACT_ELEV),0ch                ; 39B4  타고 있는 엘리베이터 번호 또는 문 번호
        ld (ix+ACT_DX),00h                  ; 39B8  가로 속도
        call floor_walls                    ; 39BC  이 층의 벽 표 주소를 HL 에
        ld b,(ix+ACT_XL)                    ; 39BF  왼쪽 x
        ld c,(ix+ACT_XR)                    ; 39C2  오른쪽 x
        ; 몸이 어느 구역에 있는지 벽 표에서 찾는다
        ld d,0bh                            ; 39C5
        ld a,b                              ; 39C7
L_39C8:
        cp (hl)                             ; 39C8
        jp c,L_39D2                         ; 39C9
        inc hl                              ; 39CC
        ld d,(hl)                           ; 39CD
        inc hl                              ; 39CE
        jp L_39C8                           ; 39CF
L_39D2:
        ld e,(hl)                           ; 39D2
        inc hl                              ; 39D3
        ld a,e                              ; 39D4
        dec a                               ; 39D5
        sub c                               ; 39D6
        jp c,L_39E4                         ; 39D7  두 구역에 걸쳤다
        ld (ix+ACT_ELEV),d                  ; 39DA  구역 번호를 기억
        ld a,d                              ; 39DD
        cp 0ch                              ; 39DE
        jp nz,body_fall_shaft               ; 39E0  몸 전체가 통로 위에 있으면 추락한다
        ret                                 ; 39E3
L_39E4:
        ld a,d                              ; 39E4
        cp 0bh                              ; 39E5
        jr c,body_edge                      ; 39E7  통로 가장자리에 걸쳤다
        ld a,(hl)                           ; 39E9
        cp 0bh                              ; 39EA
        jr c,body_edge                      ; 39EC
        cp 0ch                              ; 39EE
        jp z,body_shift_right               ; 39F0  복도 쪽으로 옮긴다

;------------------------------------------------------------------------------
; 벽 쪽으로 붙여 놓는다
body_wall:
        ld a,e                              ; 39F3
        dec a                               ; 39F4
        ld (ix+ACT_XR),a                    ; 39F5  오른쪽 x
        sub 08h                             ; 39F8
        ld (ix+ACT_XL),a                    ; 39FA  왼쪽 x
        ret                                 ; 39FD

; 복도 쪽으로 옮긴다
body_shift_right:
        ld a,e                              ; 39FE
        ld (ix+ACT_XL),a                    ; 39FF  왼쪽 x
        add a,08h                           ; 3A02
        ld (ix+ACT_XR),a                    ; 3A04  오른쪽 x
        ret                                 ; 3A07

; 몸 전체가 통로 위에 있으면 추락한다
body_fall_shaft:
        call my_elev                        ; 3A08  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(iy+ELV_BOT)                   ; 3A0B  다닐 수 있는 맨 아래층
        cp (ix+ACT_FLOOR)                   ; 3A0E  층
        ret z                               ; 3A11  통로 맨 아래면 떨어질 곳이 없음
        ld (ix+ACT_MOTION),00h              ; 3A12  동작 = 서기
        ld (ix+ACT_ANIM),00h                ; 3A16  동작 안의 시간
        ld (ix+ACT_LOC),03h                 ; 3A1A  있는 곳 = 통로로 추락
        ret                                 ; 3A1E

; 통로 가장자리에 걸쳤다
body_edge:
        ld (ix+ACT_ELEV),a                  ; 3A1F  타고 있는 엘리베이터 번호 또는 문 번호
        call my_elev                        ; 3A22  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(ix+ACT_FLOOR)                 ; 3A25  층
        cp (iy+ELV_BOT)                     ; 3A28  다닐 수 있는 맨 아래층
        jr z,body_edge_stay                 ; 3A2B  통로 밖으로 밀어 놓는다
        ld b,a                              ; 3A2D
        ; 엘리베이터가 그 자리를 막고 있으면 떨어지지 않는다
        ld a,(iy+ELV_FLOOR)                 ; 3A2E  현재 층
        inc a                               ; 3A31
        cp b                                ; 3A32
        jr c,body_edge_fall                 ; 3A33  통로 안으로 떨어진다
        ld a,b                              ; 3A35
        add a,(iy+ELV_DBL)                  ; 3A36  2단 엘리베이터인지
        add a,(iy+ELV_DBL)                  ; 3A39
        cp (iy+ELV_FLOOR)                   ; 3A3C
        jr c,body_edge_fall                 ; 3A3F
        jr nz,body_edge_stay                ; 3A41  통로 밖으로 밀어 놓는다
        ld a,(ix+ACT_TOP)                   ; 3A43  머리 높이
        cp (iy+ELV_OFS)                     ; 3A46  층 바닥에서 떨어진 높이
        jr c,body_edge_fall                 ; 3A49

; 통로 밖으로 밀어 놓는다
body_edge_stay:
        ld (ix+ACT_ELEV),0ch                ; 3A4B  타고 있는 엘리베이터 번호 또는 문 번호
        ld a,(ix+ACT_XL)                    ; 3A4F  왼쪽 x
        add a,(ix+ACT_XR)                   ; 3A52  오른쪽 x
        rr a                                ; 3A55
        ld b,a                              ; 3A57
        ld a,(iy+ELV_XR)                    ; 3A58  통로 오른쪽 x
        add a,(iy+ELV_XL)                   ; 3A5B  통로 왼쪽 x
        rr a                                ; 3A5E
        cp b                                ; 3A60
        jr c,body_edge_right                ; 3A61  오른쪽 복도로
        ld a,(iy+ELV_XL)                    ; 3A63
        dec a                               ; 3A66
        ld (ix+ACT_XR),a                    ; 3A67
        sub 08h                             ; 3A6A
        ld (ix+ACT_XL),a                    ; 3A6C  왼쪽 x
        ret                                 ; 3A6F

; 오른쪽 복도로
body_edge_right:
        ld a,(iy+ELV_XR)                    ; 3A70  통로 오른쪽 x
        inc a                               ; 3A73
        ld (ix+ACT_XL),a                    ; 3A74  왼쪽 x
        add a,08h                           ; 3A77
        ld (ix+ACT_XR),a                    ; 3A79  오른쪽 x
        ret                                 ; 3A7C

; 통로 안으로 떨어진다
body_edge_fall:
        ld (ix+ACT_MOTION),00h              ; 3A7D  동작 = 서기
        ld (ix+ACT_ANIM),00h                ; 3A81  동작 안의 시간
        ld (ix+ACT_LOC),03h                 ; 3A85  있는 곳 = 통로로 추락
        ld a,(ix+ACT_XL)                    ; 3A89  왼쪽 x
        add a,(ix+ACT_XR)                   ; 3A8C  오른쪽 x
        rr a                                ; 3A8F
        ld b,a                              ; 3A91
        ld a,(iy+ELV_XR)                    ; 3A92  통로 오른쪽 x
        add a,(iy+ELV_XL)                   ; 3A95  통로 왼쪽 x
        rr a                                ; 3A98
        cp b                                ; 3A9A
        jr nc,body_edge_fall_l              ; 3A9B  왼쪽으로 붙어 떨어진다
        ld a,(iy+ELV_XR)                    ; 3A9D
        ld (ix+ACT_XR),a                    ; 3AA0
        sub 08h                             ; 3AA3
        ld (ix+ACT_XL),a                    ; 3AA5  왼쪽 x
        ret                                 ; 3AA8

; 왼쪽으로 붙어 떨어진다
body_edge_fall_l:
        ld a,(iy+ELV_XL)                    ; 3AA9  통로 왼쪽 x
        ld (ix+ACT_XL),a                    ; 3AAC  왼쪽 x
        add a,08h                           ; 3AAF
        ld (ix+ACT_XR),a                    ; 3AB1  오른쪽 x
        ret                                 ; 3AB4

;------------------------------------------------------------------------------
; 엘리베이터 안에서 쓰러지면 벽 안쪽으로 맞춘다
;   쓰는 곳: dying_low
body_in_car:
        ld (ix+ACT_DX),00h                  ; 3AB5  가로 속도
        call my_elev                        ; 3AB9  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(ix+ACT_XL)                    ; 3ABC  왼쪽 x
        cp (iy+ELV_XL)                      ; 3ABF  통로 왼쪽 x
        jp c,body_in_car_l                  ; 3AC2  왼쪽 벽에 맞춘다
        ld a,(iy+ELV_XR)                    ; 3AC5  통로 오른쪽 x
        cp (ix+ACT_XR)                      ; 3AC8  오른쪽 x
        ret nc                              ; 3ACB
        ld (ix+ACT_XR),a                    ; 3ACC
        sub 08h                             ; 3ACF
        ld (ix+ACT_XL),a                    ; 3AD1
        ret                                 ; 3AD4

; 왼쪽 벽에 맞춘다
body_in_car_l:
        ld a,(iy+ELV_XL)                    ; 3AD5  통로 왼쪽 x
        ld (ix+ACT_XL),a                    ; 3AD8  왼쪽 x
        add a,08h                           ; 3ADB
        ld (ix+ACT_XR),a                    ; 3ADD  오른쪽 x
        ret                                 ; 3AE0

;------------------------------------------------------------------------------
; 비명 소리를 정해진 만큼만 되풀이한다
;   쓰는 곳: dying_first
scream_tick:
        ld a,(actor_no)                     ; 3AE1  처리 중인 인물 번호
        or a                                ; 3AE4
        jr z,scream_tick_p                  ; 3AE5  0 이면 주인공
        ld a,(fall_t)                       ; 3AE7  비명 소리 재생 제한 시간
        or a                                ; 3AEA
        ret z                               ; 3AEB
        dec a                               ; 3AEC
        ld (fall_t),a                       ; 3AED
        ret z                               ; 3AF0
        ld a,0c9h                           ; 3AF1  적의 비명
        call play_sound                     ; 3AF3  효과음 명령을 보낸다
        ret                                 ; 3AF6

; 주인공 쪽
scream_tick_p:
        ld a,(scream_t)                     ; 3AF7  비명 소리 재생 제한 시간
        or a                                ; 3AFA
        ret z                               ; 3AFB
        dec a                               ; 3AFC
        ld (scream_t),a                     ; 3AFD
        ret z                               ; 3B00
        ld a,0c5h                           ; 3B01  주인공의 비명
        call play_sound                     ; 3B03  효과음 명령을 보낸다
        ret                                 ; 3B06

;------------------------------------------------------------------------------
; 비명을 새로 지른다(이미 지르는 중이면 안 함)
;   쓰는 곳: body_vs_elev, body_floor_vs_elev
scream_start:
        ld a,(actor_no)                     ; 3B07  처리 중인 인물 번호
        or a                                ; 3B0A
        jr z,scream_start_p                 ; 3B0B  주인공 쪽
        ld a,(fall_t)                       ; 3B0D  비명 소리 재생 제한 시간
        or a                                ; 3B10
        ret nz                              ; 3B11
        inc a                               ; 3B12
        ld (fall_t),a                       ; 3B13
        ld a,0c9h                           ; 3B16
        call play_sound                     ; 3B18  효과음 명령을 보낸다
        ret                                 ; 3B1B

; 주인공 쪽
scream_start_p:
        ld a,(scream_t)                     ; 3B1C  비명 소리 재생 제한 시간
        or a                                ; 3B1F
        ret nz                              ; 3B20
        inc a                               ; 3B21
        ld (scream_t),a                     ; 3B22
        ld a,0c5h                           ; 3B25
        call play_sound                     ; 3B27  효과음 명령을 보낸다
        ret                                 ; 3B2A

; 엘리베이터 통로로 떨어지는 사람의 한 틱
falling_update:
        call fall_snd                       ; 3B2B  주인공이 떨어지기 시작할 때 비명
        inc (ix+ACT_ANIM)                   ; 3B2E  동작 안의 시간
        call fall_anim                      ; 3B31  떨어지면서 빙글빙글 도는 그림
        call fall_move                      ; 3B34  한 틱에 6화소씩 떨어진다
        call my_elev                        ; 3B37  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(iy+ELV_FLOOR)                 ; 3B3A  현재 층
        sub (ix+ACT_FLOOR)                  ; 3B3D  엘리베이터가 몇 층 아래에 있는지
        jp nc,fall_on_bottom                ; 3B40  통로 바닥에 떨어졌다
        ; 바로 아래층이나 같은 층에 엘리베이터가 있으면 지붕에 닿았는지 본다
        ld b,00h                            ; 3B43
        neg                                 ; 3B45
        dec a                               ; 3B47
        jp z,L_3B52                         ; 3B48
        jp m,fall_on_roof                   ; 3B4B  엘리베이터 지붕에 떨어졌다
        ld b,30h                            ; 3B4E
        dec a                               ; 3B50
        ret nz                              ; 3B51
L_3B52:
        ld a,b                              ; 3B52
        add a,(ix+ACT_FEET)                 ; 3B53  층 바닥에서 발까지의 높이
        sub (iy+ELV_OFS)                    ; 3B56  층 바닥에서 떨어진 높이
        sub 06h                             ; 3B59  아직 닿지 않음
        ret p                               ; 3B5B

; 엘리베이터 지붕에 떨어졌다
fall_on_roof:
        ld (ix+ACT_LOC),02h                 ; 3B5C  있는 곳 = 엘리베이터 지붕
        jr fall_land                        ; 3B60  떨어진 자리에서 쓰러진다

; 통로 바닥에 떨어졌다
fall_on_bottom:
        ld a,(ix+ACT_FLOOR)                 ; 3B62  층
        cp (iy+ELV_BOT)                     ; 3B65  다닐 수 있는 맨 아래층
        ret nz                              ; 3B68
        ld a,(ix+ACT_FEET)                  ; 3B69  층 바닥에서 발까지의 높이
        cp 06h                              ; 3B6C
        ret nc                              ; 3B6E
        ld (ix+ACT_LOC),00h                 ; 3B6F  있는 곳 = 층 바닥

; 떨어진 자리에서 쓰러진다
fall_land:
        ld (ix+ACT_FEET),06h                ; 3B73  층 바닥에서 발까지의 높이
        ld (ix+ACT_TOP),15h                 ; 3B77  머리 높이
        ld (ix+ACT_MOTION),05h              ; 3B7B  동작 = 쓰러짐
        ld (ix+ACT_ANIM),00h                ; 3B7F  동작 안의 시간
        ld a,(actor_no)                     ; 3B83  처리 중인 인물 번호
        or a                                ; 3B86
        jr z,fall_land_p                    ; 3B87  주인공이 바닥에 부딪히는 소리
        ld a,01h                            ; 3B89
        ld (fall_t),a                       ; 3B8B  비명 소리 재생 제한 시간
        ret                                 ; 3B8E

; 주인공이 바닥에 부딪히는 소리
fall_land_p:
        ld a,01h                            ; 3B8F
        ld (scream_t),a                     ; 3B91  비명 소리 재생 제한 시간
        ld a,0c4h                           ; 3B94
        call play_sound                     ; 3B96  효과음 명령을 보낸다
        ret                                 ; 3B99

;------------------------------------------------------------------------------
; 주인공이 떨어지기 시작할 때 비명
;   쓰는 곳: falling_update
fall_snd:
        ld a,(actor_no)                     ; 3B9A  처리 중인 인물 번호
        or (ix+ACT_ANIM)                    ; 3B9D  동작 안의 시간
        ret nz                              ; 3BA0
        ld a,0c3h                           ; 3BA1
        call play_sound                     ; 3BA3  효과음 명령을 보낸다
        ret                                 ; 3BA6

;------------------------------------------------------------------------------
; 떨어지면서 빙글빙글 도는 그림
;   쓰는 곳: falling_update
fall_anim:
        ld a,(ix+ACT_ANIM)                  ; 3BA7  동작 안의 시간
        rra                                 ; 3BAA
        ld b,a                              ; 3BAB
        and 01h                             ; 3BAC
        add a,05h                           ; 3BAE
        ld (ix+ACT_FRAME),a                 ; 3BB0  그림 번호
        ld a,b                              ; 3BB3
        rra                                 ; 3BB4
        and 01h                             ; 3BB5
        ld (ix+ACT_FACE),a                  ; 3BB7  보는 쪽
        ret                                 ; 3BBA

;------------------------------------------------------------------------------
; 한 틱에 6화소씩 떨어진다
;   쓰는 곳: falling_update
fall_move:
        ld a,(ix+ACT_FEET)                  ; 3BBB  층 바닥에서 발까지의 높이
        sub 06h                             ; 3BBE
        jp nc,fall_move2                    ; 3BC0  층 경계를 넘으면
        add a,30h                           ; 3BC3
        ld (ix+ACT_FEET),a                  ; 3BC5
        add a,0fh                           ; 3BC8
        ld (ix+ACT_TOP),a                   ; 3BCA  머리 높이
        dec (ix+ACT_FLOOR)                  ; 3BCD  층
        ret                                 ; 3BD0

; 같은 층 안
fall_move2:
        ld (ix+ACT_FEET),a                  ; 3BD1  층 바닥에서 발까지의 높이
        add a,0fh                           ; 3BD4
        ld (ix+ACT_TOP),a                   ; 3BD6  머리 높이
        ret                                 ; 3BD9

;==============================================================================
; 문으로 드나들기
;==============================================================================

;------------------------------------------------------------------------------
; 주인공이 빨간 문 앞에서 문 쪽을 보면 들어간다(들어가면 Z)
;   쓰는 곳: floor_collide
try_reddoor:
        ld a,(ix+ACT_MOTION)                ; 3BDA  동작
        or a                                ; 3BDD  서기인가
        jp nz,try_reddoor_no                ; 3BDE  서 있을 때만
        ld a,(actor_no)                     ; 3BE1  처리 중인 인물 번호
        or a                                ; 3BE4
        jp nz,try_reddoor_no                ; 3BE5
        call reddoor_of_floor               ; 3BE8  이 층의 빨간 문 번호를 C 에
        ld a,c                              ; 3BEB
        cp 08h                              ; 3BEC  이 층에는 빨간 문이 없음
        jp z,try_reddoor_no                 ; 3BEE
        ld (ix+ACT_ELEV),c                  ; 3BF1  타고 있는 엘리베이터 번호 또는 문 번호
        ; 문이 열리는 쪽에 바로 붙어서(폭 7화소) 문 쪽을 봐야 한다
        call door_side                      ; 3BF4  문의 왼쪽 x와 열리는 쪽을 구한다
        ld a,c                              ; 3BF7
        cp (ix+ACT_FACE)                    ; 3BF8  보는 쪽
        jp z,try_reddoor_no                 ; 3BFB
        ld a,c                              ; 3BFE
        ld c,0f7h                           ; 3BFF
        or a                                ; 3C01
        jp z,L_3C07                         ; 3C02
        ld c,09h                            ; 3C05
L_3C07:
        add a,b                             ; 3C07
        add a,c                             ; 3C08
        ld b,a                              ; 3C09
        add a,07h                           ; 3C0A
        ld c,a                              ; 3C0C
        ld a,(ix+ACT_XL)                    ; 3C0D  왼쪽 x
        cp b                                ; 3C10
        jp c,try_reddoor_no                 ; 3C11  들어가지 않음
        cp c                                ; 3C14
        jp nc,try_reddoor_no                ; 3C15
        ld (ix+ACT_LOC),05h                 ; 3C18  문 안으로
        xor a                               ; 3C1C
        ld (ix+ACT_ANIM),00h                ; 3C1D  동작 안의 시간
        ld (ix+ACT_VIS),00h                 ; 3C21  보임 상태
        ret                                 ; 3C25

; 들어가지 않음(NZ)
try_reddoor_no:
        ld a,01h                            ; 3C26
        or a                                ; 3C28
        ret                                 ; 3C29

;------------------------------------------------------------------------------
; 이 층의 빨간 문 번호를 C 에
;   쓰는 곳: try_reddoor
reddoor_of_floor:
        ld c,08h                            ; 3C2A
        ld a,(ix+ACT_FLOOR)                 ; 3C2C  층
        or a                                ; 3C2F
        ret z                               ; 3C30
        cp 1fh                              ; 3C31
        ret nc                              ; 3C33  바로 위와 같은 명령이 한 번 더 들어 있다. 필요 없는 바이트다
        ret nc                              ; 3C34
        ld d,00h                            ; 3C35
        ld e,a                              ; 3C37
        ld hl,red_door                      ; 3C38  층별 빨간 문의 번호
        add hl,de                           ; 3C3B
        ld c,(hl)                           ; 3C3C
        ret                                 ; 3C3D

;------------------------------------------------------------------------------
; 문 안에 있는 사람의 한 틱
;   시간표: 0 문을 열기 시작, 1~7 들어가는 그림, 8 안 보임, 그 뒤로는 문 안에서 기다린다.
;   E0h 문을 다시 열기 시작, F7h~F9h 나오는 그림, FAh 밖으로 나옴.
;   쓰는 곳: actor_by_place
in_door_update:
        ld a,(ix+ACT_ANIM)                  ; 3C3E  동작 안의 시간
        inc (ix+ACT_ANIM)                   ; 3C41
        or a                                ; 3C44
        jp z,door_enter                     ; 3C45  문을 열고 들어가기 시작한다
        cp 08h                              ; 3C48
        jp c,door_walk                      ; 3C4A  문틀 사이를 걷는 그림
        jp z,door_inside                    ; 3C4D  문 안에 다 들어갔다
        ld hl,door_stay                     ; 3C50  머무는 시간(70틱)이 지나면 저절로 나온다
        cp (hl)                             ; 3C53
        jp c,door_leave_key                 ; 3C54  문 안에서 문 반대쪽 방향키를 누르면 일찍 나온다
        jp z,door_come_out                  ; 3C57  문을 열고 나오기 시작한다
        cp 0e0h                             ; 3C5A
        jp c,door_leave_key                 ; 3C5C
        jp z,door_come_out                  ; 3C5F
        cp 0e1h                             ; 3C62
        jr z,door_exit_wait                 ; 3C64  문이 다 열릴 때까지의 시간을 건너뛴다
        cp 0f7h                             ; 3C66
        ret c                               ; 3C68
        cp 0fah                             ; 3C69
        jp nz,door_walk                     ; 3C6B  문틀 사이를 걷는 그림
        jp door_out                         ; 3C6E  문 밖으로 나왔다

; 문이 다 열릴 때까지의 시간을 건너뛴다
door_exit_wait:
        ld (ix+ACT_VIS),00h                 ; 3C71  보임 상태
        ld b,12h                            ; 3C75  보통은 빨리
        ld a,(actor_no)                     ; 3C77  처리 중인 인물 번호
        or a                                ; 3C7A
        jr z,L_3C86                         ; 3C7B
        ld a,(round)                        ; 3C7D  현재 라운드
        cp 02h                              ; 3C80
        jr nc,L_3C86                        ; 3C82
        ld b,0ah                            ; 3C84  처음 두 라운드의 적은 문이 열린 뒤 8틱을 더 머문다(그만큼 쏘기 쉽다)
L_3C86:
        ld a,(ix+ACT_ANIM)                  ; 3C86  동작 안의 시간
        add a,b                             ; 3C89
        ld (ix+ACT_ANIM),a                  ; 3C8A
        ret                                 ; 3C8D

; 문 안에 다 들어갔다
door_inside:
        ld (ix+ACT_VIS),0ffh                ; 3C8E  보임 상태 = 감춤
        ld a,(actor_no)                     ; 3C92  처리 중인 인물 번호
        or a                                ; 3C95
        ret z                               ; 3C96
        ld (ix+ACT_MOTION),0ffh             ; 3C97  적은 이제 없는 것으로 치고, 다시 나올 시간을 잰다
        ld a,(spawn_delay)                  ; 3C9B  적이 다시 나오기까지의 시간
        ld (ix+ACT_TIMER),a                 ; 3C9E  범용 시간
        ret                                 ; 3CA1

;------------------------------------------------------------------------------
; [안 쓰임] 아무도 부르지 않는 RET
dead_ret2:
        db 0c9h                             ; 3CA2

; 문 밖으로 나왔다
door_out:
        ld (ix+ACT_VIS),02h                 ; 3CA3  보임 상태 = 보통
        ld (ix+ACT_LOC),00h                 ; 3CA7  있는 곳 = 층 바닥
        ld (ix+ACT_TOP),1dh                 ; 3CAB  머리 높이
        ld (ix+ACT_FEET),06h                ; 3CAF  층 바닥에서 발까지의 높이
        ld (ix+ACT_MOTION),00h              ; 3CB3  동작 = 서기
        ld (ix+ACT_FRAME),00h               ; 3CB7  그림 번호
        ld (ix+ACT_DX),00h                  ; 3CBB  가로 속도
        ld a,(actor_no)                     ; 3CBF  처리 중인 인물 번호
        or a                                ; 3CC2
        ret nz                              ; 3CC3
        ld e,(ix+ACT_FLOOR)                 ; 3CC4  층
        ld d,00h                            ; 3CC7
        ld hl,red_door                      ; 3CC9  층별 빨간 문의 번호
        add hl,de                           ; 3CCC
        ld (hl),08h                         ; 3CCD  주인공이 나온 빨간 문은 이제 파란 문이다
        call score_document                 ; 3CCF  문서 점수 500
        ret                                 ; 3CD2

; 문틀 사이를 걷는 그림
door_walk:
        ld (ix+ACT_VIS),00h                 ; 3CD3  보임 상태
        ld b,(ix+ACT_DX)                    ; 3CD7  가로 속도
        ld a,(ix+ACT_XL)                    ; 3CDA  왼쪽 x
        add a,b                             ; 3CDD
        ld (ix+ACT_XL),a                    ; 3CDE
        ld a,(ix+ACT_XR)                    ; 3CE1  오른쪽 x
        add a,b                             ; 3CE4
        ld (ix+ACT_XR),a                    ; 3CE5
        ld a,01h                            ; 3CE8
        sub (ix+ACT_FRAME)                  ; 3CEA  그림 번호
        ld (ix+ACT_FRAME),a                 ; 3CED
        add a,06h                           ; 3CF0
        ld (ix+ACT_FEET),a                  ; 3CF2  층 바닥에서 발까지의 높이
        add a,17h                           ; 3CF5
        ld (ix+ACT_TOP),a                   ; 3CF7  머리 높이
        ret                                 ; 3CFA

; 문 안에서 문 반대쪽 방향키를 누르면 일찍 나온다
door_leave_key:
        ld a,(ix+ACT_INPUT)                 ; 3CFB  조작 비트
        rrca                                ; 3CFE
        jp c,L_3D0C                         ; 3CFF
        rrca                                ; 3D02
        ret nc                              ; 3D03
        ld a,(ix+ACT_FACE)                  ; 3D04  보는 쪽
        or a                                ; 3D07  왼쪽인가
        call z,door_come_out                ; 3D08  문을 열고 나오기 시작한다
        ret                                 ; 3D0B
L_3D0C:
        ld a,(ix+ACT_FACE)                  ; 3D0C
        or a                                ; 3D0F  왼쪽인가
        call nz,door_come_out               ; 3D10
        ret                                 ; 3D13

; 문을 열고 들어가기 시작한다
door_enter:
        call door_alloc                     ; 3D14  열린 문 칸 두 개 가운데 빈 것을 잡는다
        jp nz,door_busy                     ; 3D17  문 두 개가 모두 쓰이고 있으면 들어갈 수 없다
        call door_side                      ; 3D1A  문의 왼쪽 x와 열리는 쪽을 구한다
        ld a,c                              ; 3D1D
        or a                                ; 3D1E
        jp nz,door_enter_l                  ; 3D1F  왼쪽으로 들어가는 문
        ; 오른쪽으로 들어가는 문
        ld a,b                              ; 3D22
        sub 02h                             ; 3D23
        ld (ix+ACT_XR),a                    ; 3D25  오른쪽 x
        sub 08h                             ; 3D28
        ld (ix+ACT_XL),a                    ; 3D2A  왼쪽 x
        ld (ix+ACT_FACE),01h                ; 3D2D  보는 쪽 = 오른쪽
        ld (ix+ACT_DX),02h                  ; 3D31  가로 속도
        jp door_enter2                      ; 3D35  들어가는 동작의 처음 값

; 왼쪽으로 들어가는 문
door_enter_l:
        ld a,b                              ; 3D38
        add a,19h                           ; 3D39
        ld (ix+ACT_XR),a                    ; 3D3B  오른쪽 x
        sub 08h                             ; 3D3E
        ld (ix+ACT_XL),a                    ; 3D40  왼쪽 x
        ld (ix+ACT_FACE),00h                ; 3D43  보는 쪽 = 왼쪽
        ld (ix+ACT_DX),0feh                 ; 3D47  가로 속도

; 들어가는 동작의 처음 값
door_enter2:
        ld (ix+ACT_VIS),00h                 ; 3D4B  보임 상태
        ld (ix+ACT_ANIM),01h                ; 3D4F  동작 안의 시간
        ld (ix+ACT_FRAME),01h               ; 3D53  그림 번호
        ld (iy+DOR_SIDE),c                  ; 3D57  열리는 쪽
        ld a,(actor_no)                     ; 3D5A  처리 중인 인물 번호
        or a                                ; 3D5D
        ret nz                              ; 3D5E
        ld a,37h                            ; 3D5F  문서를 가지러 들어가는 소리
        call play_sound                     ; 3D61  효과음 명령을 보낸다
        ret                                 ; 3D64

; 들어갈 수 없으면 복도에 그대로
door_busy:
        ld (ix+ACT_LOC),00h                 ; 3D65  있는 곳 = 층 바닥
        ret                                 ; 3D69

;------------------------------------------------------------------------------
; 열린 문 칸 두 개 가운데 빈 것을 잡는다(성공하면 Z)
;   쓰는 곳: door_enter, door_come_out
door_alloc:
        ; 같은 문이 이미 열려 있으면 실패
        ld iy,opendoor1                     ; 3D6A  열려 있는 문 1 의 상태
        call door_same                      ; 3D6E  같은 층의 같은 문인가
        jp z,door_alloc_no                  ; 3D71  실패
        ld iy,opendoor2                     ; 3D74  열려 있는 문 2 의 상태
        call door_same                      ; 3D78
        jp z,door_alloc_no                  ; 3D7B
        ld iy,opendoor1                     ; 3D7E
        ld a,(iy+DOR_TIMER)                 ; 3D82  진행 시간
        inc a                               ; 3D85
        jp z,door_alloc_ok                  ; 3D86  빈 칸을 잡았다
        ld iy,opendoor2                     ; 3D89
        ld a,(iy+DOR_TIMER)                 ; 3D8D
        inc a                               ; 3D90
        ret nz                              ; 3D91

; 빈 칸을 잡았다
door_alloc_ok:
        ld a,(ix+ACT_FLOOR)                 ; 3D92  층
        ld (iy+DOR_FLOOR),a                 ; 3D95
        ld a,(ix+ACT_ELEV)                  ; 3D98  타고 있는 엘리베이터 번호 또는 문 번호
        ld (iy+DOR_NO),a                    ; 3D9B  문 번호
        xor a                               ; 3D9E
        ld (iy+DOR_TIMER),a                 ; 3D9F  진행 시간
        ld (iy+DOR_FLAGS),a                 ; 3DA2  비트0 빨간 문, 비트1 문서를 꺼냈음
        ld (iy+DOR_HOLD),a                  ; 3DA5  0 이 아니면 문이 열린 뒤 8틱 멈춰 있는다
        ret                                 ; 3DA8

; 실패
door_alloc_no:
        ld a,01h                            ; 3DA9
        or a                                ; 3DAB
        ret                                 ; 3DAC

;------------------------------------------------------------------------------
; 같은 층의 같은 문인가
;   쓰는 곳: door_alloc
door_same:
        ld a,(iy+DOR_FLOOR)                 ; 3DAD  층
        cp (ix+ACT_FLOOR)                   ; 3DB0
        ret nz                              ; 3DB3
        ld a,(iy+DOR_NO)                    ; 3DB4  문 번호
        cp (ix+ACT_ELEV)                    ; 3DB7  타고 있는 엘리베이터 번호 또는 문 번호
        ret                                 ; 3DBA

;------------------------------------------------------------------------------
; 문의 왼쪽 x(B)와 열리는 쪽(C)을 구한다
;   쓰는 곳: try_reddoor, door_enter, door_come_enemy
door_side:
        ld a,(ix+ACT_FLOOR)                 ; 3DBB  층
        cp 07h                              ; 3DBE
        jp c,door_side_low                  ; 3DC0  아래층은 문이 양쪽 끝에 하나씩
        ld a,(ix+ACT_ELEV)                  ; 3DC3  타고 있는 엘리베이터 번호 또는 문 번호
        add a,a                             ; 3DC6
        add a,a                             ; 3DC7
        add a,a                             ; 3DC8
        ld b,a                              ; 3DC9
        add a,b                             ; 3DCA
        add a,b                             ; 3DCB
        add a,20h                           ; 3DCC  문 번호 x 24 + 32
        ld b,a                              ; 3DCE
        ld c,00h                            ; 3DCF
        cp 98h                              ; 3DD1  98h = 5번 문
        jp z,door_side_20f                  ; 3DD3  20층의 5번 문은 벽 때문에 왼쪽으로 열린다
        cp 80h                              ; 3DD6
        ret c                               ; 3DD8
        ld c,01h                            ; 3DD9  오른쪽 절반의 문은 오른쪽으로 열린다
        ret                                 ; 3DDB

; 20층의 5번 문은 벽 때문에 왼쪽으로 열린다
door_side_20f:
        ld a,(ix+ACT_FLOOR)                 ; 3DDC  층
        cp 14h                              ; 3DDF
        ret z                               ; 3DE1
        ld c,01h                            ; 3DE2
        ret                                 ; 3DE4

; 아래층은 문이 양쪽 끝에 하나씩
door_side_low:
        ld bc,1800h                         ; 3DE5
        ld a,(ix+ACT_ELEV)                  ; 3DE8  타고 있는 엘리베이터 번호 또는 문 번호
        or a                                ; 3DEB
        ret z                               ; 3DEC
        ld bc,0d001h                        ; 3DED  B = D0h, C = 1
        ret                                 ; 3DF0

;------------------------------------------------------------------------------
; 문을 열고 나오기 시작한다
;   쓰는 곳: in_door_update, door_leave_key
door_come_out:
        call door_alloc                     ; 3DF1  열린 문 칸 두 개 가운데 빈 것을 잡는다
        jp nz,door_come_retry               ; 3DF4  빈 칸이 없으면 다음 틱에 다시
        ld a,(actor_no)                     ; 3DF7  처리 중인 인물 번호
        or a                                ; 3DFA
        jr nz,door_come_enemy               ; 3DFB  적이 나온다
        ld (iy+DOR_FLAGS),02h               ; 3DFD  문서를 꺼냈다는 표시(문 위에 500 이 뜬다)
        ld (ix+ACT_SKILL),30h               ; 3E01  48틱 동안 문서를 든 그림을 보여 준다
        jr L_3E12                           ; 3E05

; 적이 나온다
door_come_enemy:
        ld a,(round)                        ; 3E07  현재 라운드
        cp 02h                              ; 3E0A
        jr nc,L_3E12                        ; 3E0C
        ld (iy+DOR_HOLD),01h                ; 3E0E  처음 두 라운드에서는 문이 천천히 닫힌다
L_3E12:
        call door_side                      ; 3E12  문의 왼쪽 x와 열리는 쪽을 구한다
        ld a,c                              ; 3E15
        or a                                ; 3E16
        jp z,L_3E30                         ; 3E17
        ld a,b                              ; 3E1A
        add a,04h                           ; 3E1B
        ld (ix+ACT_XL),a                    ; 3E1D  왼쪽 x
        add a,08h                           ; 3E20
        ld (ix+ACT_XR),a                    ; 3E22  오른쪽 x
        ld (ix+ACT_FACE),01h                ; 3E25  보는 쪽 = 오른쪽
        ld (ix+ACT_DX),02h                  ; 3E29  가로 속도
        jp L_3E43                           ; 3E2D
L_3E30:
        ld a,b                              ; 3E30
        add a,03h                           ; 3E31
        ld (ix+ACT_XL),a                    ; 3E33
        add a,08h                           ; 3E36
        ld (ix+ACT_XR),a                    ; 3E38
        ld (ix+ACT_FACE),00h                ; 3E3B  보는 쪽 = 왼쪽
        ld (ix+ACT_DX),0feh                 ; 3E3F
L_3E43:
        ld (ix+ACT_VIS),0ffh                ; 3E43  보임 상태 = 감춤
        ld (ix+ACT_ANIM),0e1h               ; 3E47  동작 안의 시간
        ld (ix+ACT_TOP),1fh                 ; 3E4B  머리 높이
        ld (ix+ACT_FEET),08h                ; 3E4F  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),00h               ; 3E53  그림 번호
        ld (iy+DOR_SIDE),c                  ; 3E57  열리는 쪽
        ret                                 ; 3E5A

; 빈 칸이 없으면 다음 틱에 다시
door_come_retry:
        ld (ix+ACT_ANIM),0e0h               ; 3E5B  동작 안의 시간
        ld (ix+ACT_LOC),05h                 ; 3E5F  있는 곳 = 문 안
        ret                                 ; 3E63

;==============================================================================
; 에스컬레이터
;==============================================================================

;------------------------------------------------------------------------------
; 에스컬레이터를 타고 있는 사람의 한 틱
;   방향(ACT_DX 의 부호가 오르내림, ACT_FACE 가 좌우)에 따라 네 가지 동작표를 따라간다.
;   쓰는 곳: actor_by_place
escal_update:
        ld a,(ix+ACT_DX)                    ; 3E64  가로 속도
        or a                                ; 3E67
        jp p,escal_up                       ; 3E68  올라가기
        ld a,(ix+ACT_FACE)                  ; 3E6B  보는 쪽
        or a                                ; 3E6E  왼쪽인가
        jp z,escal_down_left                ; 3E6F  내려가기
        jp escal_down_right                 ; 3E72

; 올라가기
escal_up:
        ld a,(ix+ACT_FACE)                  ; 3E75  보는 쪽
        or a                                ; 3E78  왼쪽인가
        jp z,escal_up_left                  ; 3E79  왼쪽 에스컬레이터로 올라가기
        jp escal_up_right                   ; 3E7C  오른쪽 에스컬레이터로 올라가기

; 왼쪽 에스컬레이터로 올라가기
escal_up_left:
        ld a,(ix+ACT_ANIM)                  ; 3E7F  동작 안의 시간
        inc (ix+ACT_ANIM)                   ; 3E82
        or a                                ; 3E85
        jp z,eul_start                      ; 3E86  왼쪽 올라가기 0: 발판에 오른다
        cp 01h                              ; 3E89
        jp z,eul_1                          ; 3E8B  왼쪽 올라가기 1
        cp 17h                              ; 3E8E
        jp c,eul_climb                      ; 3E90  왼쪽 올라가기: 한 틱에 왼쪽 1, 위로 2화소
        jp z,eul_top                        ; 3E93  왼쪽 올라가기: 꼭대기
        cp 19h                              ; 3E96
        jp c,eul_top2                       ; 3E98  왼쪽 올라가기: 발판에서 내린다
        jp z,eul_top3                       ; 3E9B  왼쪽 올라가기: 복도에 선다
        cp 1eh                              ; 3E9E
        jp c,eul_walk                       ; 3EA0  왼쪽 올라가기: 화면 끝까지 걷는다
        jp eul_end                          ; 3EA3  왼쪽 올라가기: 끝

; 오른쪽 에스컬레이터로 올라가기
escal_up_right:
        ld a,(ix+ACT_ANIM)                  ; 3EA6  동작 안의 시간
        inc (ix+ACT_ANIM)                   ; 3EA9
        or a                                ; 3EAC
        jp z,eur_start                      ; 3EAD  오른쪽 올라가기 0
        cp 01h                              ; 3EB0
        jp z,eur_1                          ; 3EB2  오른쪽 올라가기 1
        cp 17h                              ; 3EB5
        jp c,eur_climb                      ; 3EB7  오른쪽 올라가기: 한 틱에 오른쪽 1, 위로 2화소
        jp z,eur_top                        ; 3EBA  오른쪽 올라가기: 꼭대기
        cp 19h                              ; 3EBD
        jp c,eur_top2                       ; 3EBF  오른쪽 올라가기: 발판에서 내린다
        jp z,eur_top3                       ; 3EC2  오른쪽 올라가기: 복도에 선다
        cp 1eh                              ; 3EC5
        jp c,eur_walk                       ; 3EC7  오른쪽 올라가기: 화면 끝까지 걷는다
        jp eur_end                          ; 3ECA  오른쪽 올라가기: 끝

; 왼쪽 올라가기 0: 발판에 오른다
eul_start:
        ld (ix+ACT_XL),2eh                  ; 3ECD  왼쪽 x
        ld (ix+ACT_FEET),08h                ; 3ED1  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),01h               ; 3ED5  그림 번호

; 왼쪽 에스컬레이터의 난간 덮개 스프라이트를 놓는다
escal_cover_l:
        ld b,(ix+ACT_FLOOR)                 ; 3ED9  층
        ld c,00h                            ; 3EDC
        ld d,08h                            ; 3EDE
        call screen_y                       ; 3EE0  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld b,l                              ; 3EE3
        ld hl,(actor_spr)                   ; 3EE4  처리 중인 인물의 스프라이트 주소
        ld (hl),01h                         ; 3EE7
        inc hl                              ; 3EE9
        ld (hl),20h                         ; 3EEA
        inc hl                              ; 3EEC
        ld (hl),b                           ; 3EED
        inc hl                              ; 3EEE
        ld (hl),04h                         ; 3EEF
        inc hl                              ; 3EF1
        ld (hl),68h                         ; 3EF2
        jp escal_snd                        ; 3EF4  주인공이 올라가기 시작할 때의 소리

; 오른쪽 올라가기 0
eur_start:
        ld (ix+ACT_XL),0c2h                 ; 3EF7  왼쪽 x
        ld (ix+ACT_FEET),08h                ; 3EFB  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),01h               ; 3EFF  그림 번호

; 오른쪽 에스컬레이터의 난간 덮개
escal_cover_r:
        ld b,(ix+ACT_FLOOR)                 ; 3F03  층
        ld c,00h                            ; 3F06
        ld d,08h                            ; 3F08
        call screen_y                       ; 3F0A  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld b,l                              ; 3F0D
        ld hl,(actor_spr)                   ; 3F0E  처리 중인 인물의 스프라이트 주소
        ld (hl),01h                         ; 3F11
        inc hl                              ; 3F13
        ld (hl),0c8h                        ; 3F14
        inc hl                              ; 3F16
        ld (hl),b                           ; 3F17
        inc hl                              ; 3F18
        ld (hl),05h                         ; 3F19
        inc hl                              ; 3F1B
        ld (hl),68h                         ; 3F1C

; 주인공이 올라가기 시작할 때의 소리
escal_snd:
        ld a,(actor_no)                     ; 3F1E  처리 중인 인물 번호
        or a                                ; 3F21
        ret nz                              ; 3F22
        ld a,(ix+ACT_ANIM)                  ; 3F23  동작 안의 시간
        dec a                               ; 3F26
        ret nz                              ; 3F27
        ld a,62h                            ; 3F28
        call play_sound                     ; 3F2A  효과음 명령을 보낸다
        ret                                 ; 3F2D

; 왼쪽 올라가기 1
eul_1:
        ld (ix+ACT_XL),29h                  ; 3F2E  왼쪽 x
        ld (ix+ACT_FRAME),07h               ; 3F32  그림 번호
        ld b,(ix+ACT_FLOOR)                 ; 3F36  층
        ld c,00h                            ; 3F39
        ld d,30h                            ; 3F3B
        call screen_y                       ; 3F3D  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld b,l                              ; 3F40
        ld hl,(actor_spr)                   ; 3F41  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 3F44
        ld (hl),26h                         ; 3F45
        inc hl                              ; 3F47
        ld (hl),b                           ; 3F48
        inc hl                              ; 3F49
        inc hl                              ; 3F4A
        ld (hl),00h                         ; 3F4B
        ret                                 ; 3F4D

; 오른쪽 올라가기 1
eur_1:
        ld (ix+ACT_XL),0c6h                 ; 3F4E  왼쪽 x
        ld (ix+ACT_FRAME),07h               ; 3F52  그림 번호
        ld b,(ix+ACT_FLOOR)                 ; 3F56  층
        ld c,00h                            ; 3F59
        ld d,30h                            ; 3F5B
        call screen_y                       ; 3F5D  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld b,l                              ; 3F60
        ld hl,(actor_spr)                   ; 3F61  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 3F64
        ld (hl),0c4h                        ; 3F65
        inc hl                              ; 3F67
        ld (hl),b                           ; 3F68
        inc hl                              ; 3F69
        inc hl                              ; 3F6A
        ld (hl),00h                         ; 3F6B
        ret                                 ; 3F6D

; 왼쪽 올라가기: 한 틱에 왼쪽 1, 위로 2화소
eul_climb:
        dec (ix+ACT_XL)                     ; 3F6E  왼쪽 x
        inc (ix+ACT_FEET)                   ; 3F71  층 바닥에서 발까지의 높이
        inc (ix+ACT_FEET)                   ; 3F74
        ld hl,(actor_spr)                   ; 3F77  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 3F7A
        dec (hl)                            ; 3F7B
        inc hl                              ; 3F7C
        ld a,(scroll_delta)                 ; 3F7D  이번 틱에 화면이 움직인 양
        neg                                 ; 3F80
        add a,(hl)                          ; 3F82
        ld (hl),a                           ; 3F83
        jr escal_cover_mid                  ; 3F84  중간에서 덮개 그림을 바꾼다

; 오른쪽 올라가기: 한 틱에 오른쪽 1, 위로 2화소
eur_climb:
        inc (ix+ACT_XL)                     ; 3F86  왼쪽 x
        inc (ix+ACT_FEET)                   ; 3F89  층 바닥에서 발까지의 높이
        inc (ix+ACT_FEET)                   ; 3F8C
        ld hl,(actor_spr)                   ; 3F8F  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 3F92
        inc (hl)                            ; 3F93
        inc hl                              ; 3F94
        ld a,(scroll_delta)                 ; 3F95  이번 틱에 화면이 움직인 양
        neg                                 ; 3F98
        add a,(hl)                          ; 3F9A
        ld (hl),a                           ; 3F9B

; 중간에서 덮개 그림을 바꾼다
escal_cover_mid:
        ld a,(ix+ACT_ANIM)                  ; 3F9C  동작 안의 시간
        cp 0bh                              ; 3F9F
        ret nz                              ; 3FA1
        inc hl                              ; 3FA2
        inc hl                              ; 3FA3
        ld (hl),6ah                         ; 3FA4
        ret                                 ; 3FA6

; 왼쪽 올라가기: 꼭대기
eul_top:
        ld (ix+ACT_XL),13h                  ; 3FA7  왼쪽 x
        ld (ix+ACT_FEET),34h                ; 3FAB  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),00h               ; 3FAF  그림 번호
        ld hl,(actor_spr)                   ; 3FB3  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 3FB6
        ld (hl),10h                         ; 3FB7
        inc hl                              ; 3FB9
        ld a,(scroll_delta)                 ; 3FBA  이번 틱에 화면이 움직인 양
        neg                                 ; 3FBD
        add a,(hl)                          ; 3FBF
        ld (hl),a                           ; 3FC0
        inc hl                              ; 3FC1
        inc hl                              ; 3FC2
        ld (hl),69h                         ; 3FC3
        ret                                 ; 3FC5

; 오른쪽 올라가기: 꼭대기
eur_top:
        ld (ix+ACT_XL),0dch                 ; 3FC6  왼쪽 x
        ld (ix+ACT_FEET),34h                ; 3FCA  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),00h               ; 3FCE  그림 번호
        ld hl,(actor_spr)                   ; 3FD2  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 3FD5
        ld (hl),0d8h                        ; 3FD6
        inc hl                              ; 3FD8
        ld a,(scroll_delta)                 ; 3FD9  이번 틱에 화면이 움직인 양
        neg                                 ; 3FDC
        add a,(hl)                          ; 3FDE
        ld (hl),a                           ; 3FDF
        inc hl                              ; 3FE0
        inc hl                              ; 3FE1
        ld (hl),69h                         ; 3FE2
        ret                                 ; 3FE4

; 왼쪽 올라가기: 발판에서 내린다
eul_top2:
        ld (ix+ACT_XL),12h                  ; 3FE5  왼쪽 x
        ld (ix+ACT_FEET),36h                ; 3FE9  층 바닥에서 발까지의 높이

; 덮개 스프라이트를 화면 스크롤만큼 옮긴다
escal_cover_scroll:
        ld hl,(actor_spr)                   ; 3FED  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 3FF0
        inc hl                              ; 3FF1
        ld a,(scroll_delta)                 ; 3FF2  이번 틱에 화면이 움직인 양
        neg                                 ; 3FF5
        add a,(hl)                          ; 3FF7
        ld (hl),a                           ; 3FF8
        ret                                 ; 3FF9

; 오른쪽 올라가기: 발판에서 내린다
eur_top2:
        ld (ix+ACT_XL),0ddh                 ; 3FFA  왼쪽 x
        ld (ix+ACT_FEET),36h                ; 3FFE  층 바닥에서 발까지의 높이
        jp escal_cover_scroll               ; 4002  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 왼쪽 올라가기: 복도에 선다
eul_top3:
        ld (ix+ACT_XL),11h                  ; 4005  왼쪽 x
        ld (ix+ACT_FEET),38h                ; 4009  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),01h               ; 400D  그림 번호
        jp escal_cover_scroll               ; 4011  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 오른쪽 올라가기: 복도에 선다
eur_top3:
        ld (ix+ACT_XL),0deh                 ; 4014  왼쪽 x
        ld (ix+ACT_FEET),38h                ; 4018  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),01h               ; 401C  그림 번호
        jp escal_cover_scroll               ; 4020  덮개 스프라이트를 화면 스크롤만큼 옮긴다

;------------------------------------------------------------------------------
; 왼쪽 올라가기: 화면 끝까지 걷는다. [버그] 다리가 움직이지 않는다
;   오른쪽(4038h)은 시간의 홀짝을 그림 번호에 '저장'하는데, 여기서는 그림 번호를 '읽기'만 한다.
;   LD (IX+0Ch),A (77h) 를 LD A,(IX+0Ch) (7Eh) 로 잘못 쓴 한 글자 실수다.
;   쓰는 곳: escal_up_left
eul_walk:
        dec (ix+ACT_XL)                     ; 4023  왼쪽 x
        dec (ix+ACT_XL)                     ; 4026
        ld a,(ix+ACT_ANIM)                  ; 4029  동작 안의 시간
        and 01h                             ; 402C
        ld a,(ix+ACT_FRAME)                 ; 402E  [버그] 저장해야 할 자리에서 읽고 있다
        ld (ix+ACT_FEET),38h                ; 4031  층 바닥에서 발까지의 높이
        jp escal_cover_scroll               ; 4035  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 오른쪽 올라가기: 화면 끝까지 걷는다
eur_walk:
        inc (ix+ACT_XL)                     ; 4038  왼쪽 x
        inc (ix+ACT_XL)                     ; 403B
        ld a,(ix+ACT_ANIM)                  ; 403E  동작 안의 시간
        and 01h                             ; 4041
        ld (ix+ACT_FRAME),a                 ; 4043  그림 번호
        ld (ix+ACT_FEET),38h                ; 4046  층 바닥에서 발까지의 높이
        jp escal_cover_scroll               ; 404A  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 왼쪽 올라가기: 끝
eul_end:
        ld (ix+ACT_XL),06h                  ; 404D  왼쪽 x
        ld (ix+ACT_XR),0fh                  ; 4051  오른쪽 x

; 한 층 위로
escal_floor_up:
        inc (ix+ACT_FLOOR)                  ; 4055  층

; 에스컬레이터에서 내렸다
escal_end:
        ld hl,(actor_spr)                   ; 4058  처리 중인 인물의 스프라이트 주소
        ld (hl),0ffh                        ; 405B
        ld (ix+ACT_TOP),1dh                 ; 405D  머리 높이
        ld (ix+ACT_FEET),06h                ; 4061  층 바닥에서 발까지의 높이
        ld (ix+ACT_LOC),00h                 ; 4065  있는 곳 = 층 바닥
        ld a,(actor_no)                     ; 4069  처리 중인 인물 번호
        or a                                ; 406C
        jr z,escal_end_p                    ; 406D  주인공은 뛰어내리는 동작으로 이어진다
        xor a                               ; 406F
        ld (ix+ACT_MOTION),a                ; 4070  동작
        ld (ix+ACT_FRAME),a                 ; 4073  그림 번호
        ld (ix+ACT_DX),a                    ; 4076  가로 속도
        ld (ix+ACT_ANIM),a                  ; 4079  동작 안의 시간
        ret                                 ; 407C

; 주인공은 뛰어내리는 동작으로 이어진다
escal_end_p:
        ld (ix+ACT_MOTION),03h              ; 407D  동작 = 뛰기
        ld (ix+ACT_FRAME),01h               ; 4081  그림 번호
        ld a,(ix+ACT_FACE)                  ; 4085  보는 쪽
        add a,a                             ; 4088
        add a,a                             ; 4089
        sub 02h                             ; 408A  보는 쪽으로 2화소씩
        ld (ix+ACT_DX),a                    ; 408C  가로 속도
        ld (ix+ACT_ANIM),0ch                ; 408F  동작 안의 시간
        ld a,60h                            ; 4093  뛰어내리는 소리
        call play_sound                     ; 4095  효과음 명령을 보낸다
        ret                                 ; 4098

; 오른쪽 올라가기: 끝
eur_end:
        ld (ix+ACT_XL),0ech                 ; 4099  왼쪽 x
        ld (ix+ACT_XR),0f4h                 ; 409D  오른쪽 x
        jp escal_floor_up                   ; 40A1  한 층 위로

; 내려가기(왼쪽 에스컬레이터를 오른쪽으로)
escal_down_right:
        ld a,(ix+ACT_ANIM)                  ; 40A4  동작 안의 시간
        inc (ix+ACT_ANIM)                   ; 40A7
        or a                                ; 40AA
        jp z,edr_start                      ; 40AB  왼쪽 에스컬레이터 내려가기 0
        cp 05h                              ; 40AE
        jp c,edr_walk                       ; 40B0  발판까지 걷는다
        jp z,edr_step                       ; 40B3  발판에 오른다
        cp 07h                              ; 40B6
        jp c,edr_step2                      ; 40B8  발판이 내려가기 시작한다
        jp z,edr_mid                        ; 40BB  덮개 그림을 바꾼다
        cp 1dh                              ; 40BE
        jp c,edr_ride                       ; 40C0  한 틱에 오른쪽 1, 아래로 2화소
        jp z,edr_bottom                     ; 40C3  바닥에 닿기 직전
        jp edr_end                          ; 40C6  다 내려왔다

; 내려가기(오른쪽 에스컬레이터를 왼쪽으로)
escal_down_left:
        ld a,(ix+ACT_ANIM)                  ; 40C9  동작 안의 시간
        inc (ix+ACT_ANIM)                   ; 40CC
        or a                                ; 40CF
        jp z,edl_start                      ; 40D0  오른쪽 에스컬레이터 내려가기 0
        cp 05h                              ; 40D3
        jp c,edl_walk                       ; 40D5  발판까지 걷는다
        jp z,edl_step                       ; 40D8  발판에 오른다
        cp 07h                              ; 40DB
        jp c,edl_step2                      ; 40DD  발판이 내려가기 시작한다
        jp z,edl_mid                        ; 40E0  덮개 그림을 바꾼다
        cp 1dh                              ; 40E3
        jp c,edl_ride                       ; 40E5  한 틱에 왼쪽 1, 아래로 2화소
        jp z,edl_bottom                     ; 40E8  바닥에 닿기 직전
        jp edl_end                          ; 40EB  다 내려왔다

; 왼쪽 에스컬레이터 내려가기 0
edr_start:
        ld (ix+ACT_XL),09h                  ; 40EE  왼쪽 x
        ld (ix+ACT_FEET),38h                ; 40F2  층 바닥에서 발까지의 높이
        dec (ix+ACT_FLOOR)                  ; 40F6  층
        ld (ix+ACT_FRAME),01h               ; 40F9  그림 번호
        ld b,(ix+ACT_FLOOR)                 ; 40FD
        ld c,00h                            ; 4100
        ld d,30h                            ; 4102
        call screen_y                       ; 4104  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld b,l                              ; 4107
        ld hl,(actor_spr)                   ; 4108  처리 중인 인물의 스프라이트 주소
        ld (hl),01h                         ; 410B
        inc hl                              ; 410D
        ld (hl),10h                         ; 410E
        inc hl                              ; 4110
        ld (hl),b                           ; 4111
        inc hl                              ; 4112
        ld (hl),04h                         ; 4113
        inc hl                              ; 4115
        ld (hl),69h                         ; 4116
        jp escal_snd_down                   ; 4118  주인공이 내려가기 시작할 때의 소리

; 오른쪽 에스컬레이터 내려가기 0
edl_start:
        ld (ix+ACT_XL),0e6h                 ; 411B  왼쪽 x
        ld (ix+ACT_FEET),38h                ; 411F  층 바닥에서 발까지의 높이
        dec (ix+ACT_FLOOR)                  ; 4123  층
        ld (ix+ACT_FRAME),01h               ; 4126  그림 번호
        ld b,(ix+ACT_FLOOR)                 ; 412A
        ld c,00h                            ; 412D
        ld d,30h                            ; 412F
        call screen_y                       ; 4131  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld b,l                              ; 4134
        ld hl,(actor_spr)                   ; 4135  처리 중인 인물의 스프라이트 주소
        ld (hl),01h                         ; 4138
        inc hl                              ; 413A
        ld (hl),0d8h                        ; 413B
        inc hl                              ; 413D
        ld (hl),b                           ; 413E
        inc hl                              ; 413F
        ld (hl),05h                         ; 4140
        inc hl                              ; 4142
        ld (hl),69h                         ; 4143

; 주인공이 내려가기 시작할 때의 소리
escal_snd_down:
        ld a,(actor_no)                     ; 4145  처리 중인 인물 번호
        or a                                ; 4148
        ret nz                              ; 4149
        ld a,63h                            ; 414A
        call play_sound                     ; 414C  효과음 명령을 보낸다
        ret                                 ; 414F

; 발판까지 걷는다(오른쪽으로)
edr_walk:
        inc (ix+ACT_XL)                     ; 4150  왼쪽 x
        inc (ix+ACT_XL)                     ; 4153
        ld a,(ix+ACT_ANIM)                  ; 4156  동작 안의 시간
        and 01h                             ; 4159
        ld (ix+ACT_FRAME),a                 ; 415B  그림 번호
        jp escal_cover_scroll               ; 415E  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 발판까지 걷는다(왼쪽으로)
edl_walk:
        dec (ix+ACT_XL)                     ; 4161  왼쪽 x
        dec (ix+ACT_XL)                     ; 4164
        ld a,(ix+ACT_ANIM)                  ; 4167  동작 안의 시간
        and 01h                             ; 416A
        ld (ix+ACT_FRAME),a                 ; 416C  그림 번호
        jp escal_cover_scroll               ; 416F  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 발판에 오른다
edr_step:
        ld (ix+ACT_XL),12h                  ; 4172  왼쪽 x
        ld (ix+ACT_FEET),36h                ; 4176  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),00h               ; 417A  그림 번호
        jp escal_cover_scroll               ; 417E  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 발판에 오른다
edl_step:
        ld (ix+ACT_XL),0deh                 ; 4181  왼쪽 x
        ld (ix+ACT_FEET),36h                ; 4185  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),00h               ; 4189  그림 번호
        jp escal_cover_scroll               ; 418D  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 발판이 내려가기 시작한다
edr_step2:
        ld (ix+ACT_XL),13h                  ; 4190  왼쪽 x
        ld (ix+ACT_FEET),34h                ; 4194  층 바닥에서 발까지의 높이
        jp escal_cover_scroll               ; 4198  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 발판이 내려가기 시작한다
edl_step2:
        ld (ix+ACT_XL),0dch                 ; 419B  왼쪽 x
        ld (ix+ACT_FEET),34h                ; 419F  층 바닥에서 발까지의 높이
        jp escal_cover_scroll               ; 41A3  덮개 스프라이트를 화면 스크롤만큼 옮긴다

; 덮개 그림을 바꾼다
edr_mid:
        ld (ix+ACT_XL),15h                  ; 41A6  왼쪽 x
        ld (ix+ACT_FEET),32h                ; 41AA  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),08h               ; 41AE  그림 번호
        ld hl,(actor_spr)                   ; 41B2  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 41B5
        ld (hl),10h                         ; 41B6
        inc hl                              ; 41B8
        ld a,(scroll_delta)                 ; 41B9  이번 틱에 화면이 움직인 양
        neg                                 ; 41BC
        add a,(hl)                          ; 41BE
        ld (hl),a                           ; 41BF
        inc hl                              ; 41C0
        inc hl                              ; 41C1
        ld (hl),6ah                         ; 41C2
        ret                                 ; 41C4

; 덮개 그림을 바꾼다
edl_mid:
        ld (ix+ACT_XL),0dah                 ; 41C5  왼쪽 x
        ld (ix+ACT_FEET),32h                ; 41C9  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),08h               ; 41CD  그림 번호
        ld hl,(actor_spr)                   ; 41D1  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 41D4
        ld (hl),0d8h                        ; 41D5
        inc hl                              ; 41D7
        ld a,(scroll_delta)                 ; 41D8  이번 틱에 화면이 움직인 양
        neg                                 ; 41DB
        add a,(hl)                          ; 41DD
        ld (hl),a                           ; 41DE
        inc hl                              ; 41DF
        inc hl                              ; 41E0
        ld (hl),6ah                         ; 41E1
        ret                                 ; 41E3

; 한 틱에 오른쪽 1, 아래로 2화소
edr_ride:
        inc (ix+ACT_XL)                     ; 41E4  왼쪽 x
        dec (ix+ACT_FEET)                   ; 41E7  층 바닥에서 발까지의 높이
        dec (ix+ACT_FEET)                   ; 41EA
        ld hl,(actor_spr)                   ; 41ED  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 41F0
        inc (hl)                            ; 41F1
        inc hl                              ; 41F2
        ld a,(scroll_delta)                 ; 41F3  이번 틱에 화면이 움직인 양
        neg                                 ; 41F6
        add a,(hl)                          ; 41F8
        ld (hl),a                           ; 41F9
        jr escal_cover_mid2                 ; 41FA  중간에서 덮개 그림을 바꾼다

; 한 틱에 왼쪽 1, 아래로 2화소
edl_ride:
        dec (ix+ACT_XL)                     ; 41FC  왼쪽 x
        dec (ix+ACT_FEET)                   ; 41FF  층 바닥에서 발까지의 높이
        dec (ix+ACT_FEET)                   ; 4202
        ld hl,(actor_spr)                   ; 4205  처리 중인 인물의 스프라이트 주소
        inc hl                              ; 4208
        dec (hl)                            ; 4209
        inc hl                              ; 420A
        ld a,(scroll_delta)                 ; 420B  이번 틱에 화면이 움직인 양
        neg                                 ; 420E
        add a,(hl)                          ; 4210
        ld (hl),a                           ; 4211

; 중간에서 덮개 그림을 바꾼다
escal_cover_mid2:
        ld a,(ix+ACT_ANIM)                  ; 4212  동작 안의 시간
        cp 16h                              ; 4215
        ret nz                              ; 4217
        inc hl                              ; 4218
        inc hl                              ; 4219
        ld (hl),00h                         ; 421A
        ret                                 ; 421C

; 바닥에 닿기 직전
edr_bottom:
        ld (ix+ACT_XL),2ah                  ; 421D  왼쪽 x
        ld (ix+ACT_FEET),08h                ; 4221  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),01h               ; 4225  그림 번호
        jp escal_cover_l                    ; 4229  왼쪽 에스컬레이터의 난간 덮개 스프라이트를 놓는다

; 바닥에 닿기 직전
edl_bottom:
        ld (ix+ACT_XL),0c5h                 ; 422C  왼쪽 x
        ld (ix+ACT_FEET),08h                ; 4230  층 바닥에서 발까지의 높이
        ld (ix+ACT_FRAME),01h               ; 4234  그림 번호
        jp escal_cover_r                    ; 4238  오른쪽 에스컬레이터의 난간 덮개

; 다 내려왔다
edr_end:
        ld (ix+ACT_XL),34h                  ; 423B  왼쪽 x
        ld (ix+ACT_XR),3ch                  ; 423F  오른쪽 x
        jp escal_end                        ; 4243  에스컬레이터에서 내렸다

; 다 내려왔다
edl_end:
        ld (ix+ACT_XL),0beh                 ; 4246  왼쪽 x
        ld (ix+ACT_XR),0c6h                 ; 424A  오른쪽 x
        jp escal_end                        ; 424E  에스컬레이터에서 내렸다

;==============================================================================
; 발차기
;==============================================================================

; 공중 발차기의 한 틱
kick_update:
        call kick_move                      ; 4251  발차기의 높이와 그림을 진행시킨다
        call actor_ride                     ; 4254  엘리베이터에 탄 사람의 층과 벽 충돌을 처리한다
        ld a,(ix+ACT_MOTION)                ; 4257  동작
        cp 08h                              ; 425A  착지인가
        jr nz,L_4262                        ; 425C
        ld (ix+ACT_MOTION),00h              ; 425E  동작 = 서기
L_4262:
        call shoot_update                   ; 4262  총 버튼이 눌렸으면 총알을 만든다
        ret                                 ; 4265

;------------------------------------------------------------------------------
; 발차기의 높이와 그림을 진행시킨다
;   쓰는 곳: kick_update
kick_move:
        ; 보호칩에 잡음 명령을 하나 보낸다. 값은 매번 다르지만 보호칩이 무시하는 형식에 늘 맞는다
        ld hl,mcu_beat                      ; 4266  보호칩에 보내는 심장박동 값
        add a,(hl)                          ; 4269
        or 0bdh                             ; 426A
        dec hl                              ; 426C  8647h(암호 열쇠)
        or (hl)                             ; 426D
        xor 63h                             ; 426E
        rst 020h                            ; 4270  RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다
        call kick_step                      ; 4271  좌우 이동과 표의 높이를 더한다
        ld a,(ix+ACT_TOP)                   ; 4274  머리 높이
        sub 30h                             ; 4277
        jr nc,kick_ceiling                  ; 4279  머리가 천장에 닿으면 바로 내려오는 부분으로 넘어간다
        ld a,(ix+ACT_FEET)                  ; 427B  층 바닥에서 발까지의 높이
        cp 07h                              ; 427E  바닥에 닿기 전
        ret p                               ; 4280
        ld a,(ix+ACT_ANIM)                  ; 4281  동작 안의 시간
        cp 08h                              ; 4284  오르는 중에는 착지하지 않음
        ret c                               ; 4286
        ; 착지
        ld (ix+ACT_FEET),06h                ; 4287
        ld (ix+ACT_TOP),1dh                 ; 428B
        ld (ix+ACT_MOTION),08h              ; 428F  동작 = 착지
        xor a                               ; 4293
        ld (ix+ACT_DX),a                    ; 4294  가로 속도
        ld (ix+ACT_FRAME),a                 ; 4297  그림 번호
        ld (ix+ACT_ANIM),a                  ; 429A
        ret                                 ; 429D

; 머리가 천장에 닿으면 바로 내려오는 부분으로 넘어간다
kick_ceiling:
        ld (ix+ACT_TOP),2eh                 ; 429E  머리 높이
        ld (ix+ACT_ANIM),08h                ; 42A2  동작 안의 시간
        ret                                 ; 42A6

;------------------------------------------------------------------------------
; 좌우 이동과 표의 높이를 더한다
;   쓰는 곳: kick_move
kick_step:
        ld a,(ix+ACT_INPUT)                 ; 42A7  조작 비트
        and 03h                             ; 42AA  공중에서도 보는 쪽은 바꿀 수 있다
        jr z,L_42B3                         ; 42AC
        srl a                               ; 42AE
        ld (ix+ACT_FACE),a                  ; 42B0  보는 쪽
L_42B3:
        ld a,(ix+ACT_DX)                    ; 42B3  가로 속도
        add a,(ix+ACT_XL)                   ; 42B6  왼쪽 x
        ld (ix+ACT_XL),a                    ; 42B9
        add a,08h                           ; 42BC
        ld (ix+ACT_XR),a                    ; 42BE  오른쪽 x
        ld h,00h                            ; 42C1
        ld a,(ix+ACT_ANIM)                  ; 42C3  동작 안의 시간
        add a,a                             ; 42C6
        add a,a                             ; 42C7
        ld l,a                              ; 42C8
        ld de,tbl_kick                      ; 42C9  표의 한 칸 = 발 높이 변화, 몸 길이, 그림
        add hl,de                           ; 42CC
        ld a,(hl)                           ; 42CD
        inc hl                              ; 42CE
        add a,(ix+ACT_FEET)                 ; 42CF  층 바닥에서 발까지의 높이
        ld (ix+ACT_FEET),a                  ; 42D2
        add a,(hl)                          ; 42D5
        inc hl                              ; 42D6
        ld (ix+ACT_TOP),a                   ; 42D7  머리 높이
        ld a,(hl)                           ; 42DA
        ld (ix+ACT_FRAME),a                 ; 42DB  그림 번호
        inc (ix+ACT_ANIM)                   ; 42DE  동작 안의 시간
        ret                                 ; 42E1

;------------------------------------------------------------------------------
; 발차기 18틱의 표. 한 칸은 (발 높이 변화, 몸 길이, 그림, 순번)
tbl_kick:
        db 07h,15h,03h,00h                  ; 42E2
        db 05h,15h,03h,01h                  ; 42E6
        db 07h,0fh,05h,02h                  ; 42EA
        db 03h,0fh,05h,03h                  ; 42EE
        db 02h,0fh,05h,04h                  ; 42F2
        db 01h,0fh,05h,05h                  ; 42F6
        db 00h,0fh,05h,06h                  ; 42FA
        db 0ffh,0fh,05h,07h                 ; 42FE
        db 0feh,0fh,05h,08h                 ; 4302
        db 0fdh,0fh,05h,09h                 ; 4306
        db 0fch,0fh,05h,0ah                 ; 430A
        db 0fbh,0fh,05h,0bh                 ; 430E
        db 0f9h,15h,03h,0ch                 ; 4312
        db 0f9h,15h,03h,0dh                 ; 4316
        db 0f9h,15h,03h,0eh                 ; 431A
        db 0f9h,15h,03h,0fh                 ; 431E
        db 0f9h,15h,03h,10h                 ; 4322
        db 0f9h,15h,03h,11h                 ; 4326

;==============================================================================
; 인물의 동작
;==============================================================================

;------------------------------------------------------------------------------
; 인물 한 명의 한 틱: 동작과 있는 곳에 맞는 처리로 나눈다
;   쓰는 곳: player_update, enemies_update
actor_update:
        ld a,(ix+ACT_MOTION)                ; 432A  동작
        or a                                ; 432D  서기인가
        ret m                               ; 432E  없는 사람
        cp 05h                              ; 432F
        jp c,actor_by_place                 ; 4331  있는 곳에 따라 나눈다
        cp 07h                              ; 4334
        jp c,dying_update                   ; 4336  쓰러짐이나 깔림
        jp kick_update                      ; 4339  공중 발차기의 한 틱

; 있는 곳에 따라 나눈다
actor_by_place:
        ld a,(ix+ACT_LOC)                   ; 433C  있는 곳
        cp 03h                              ; 433F  통로로 추락인가
        jp c,actor_walkable                 ; 4341  복도, 엘리베이터 안, 지붕: 자세, 이동, 총
        jp z,falling_update                 ; 4344  엘리베이터 통로로 떨어지는 사람의 한 틱
        cp 05h                              ; 4347  문 안인가
        jp c,escal_update                   ; 4349  에스컬레이터를 타고 있는 사람의 한 틱
        jp in_door_update                   ; 434C  문 안에 있는 사람의 한 틱

; 복도, 엘리베이터 안, 지붕: 자세, 이동, 총
actor_walkable:
        call pose_update                    ; 434F  서기, 걷기, 앉기, 뛰기, 엎드리기를 조작에 따라 바꾼다
        call actor_ride                     ; 4352  엘리베이터에 탄 사람의 층과 벽 충돌을 처리한다
        call shoot_update                   ; 4355  총 버튼이 눌렸으면 총알을 만든다
        ret                                 ; 4358

;------------------------------------------------------------------------------
; 서기, 걷기, 앉기, 뛰기, 엎드리기를 조작에 따라 바꾼다
;   쓰는 곳: actor_walkable
pose_update:
        ld a,(ix+ACT_MOTION)                ; 4359  동작
        cp 01h                              ; 435C  걷기인가
        jp z,pose_walk                      ; 435E  걷는 중
        jp c,pose_idle                      ; 4361  서 있을 때
        cp 03h                              ; 4364  뛰기인가
        jp z,pose_hop                       ; 4366  뛰는 중
        jp c,pose_crouch                    ; 4369  앉아 있을 때
        ; 엎드려 있을 때: 위를 누르면 앉은 자세로
        ld a,(ix+ACT_INPUT)                 ; 436C  조작 비트
        bit 3,a                             ; 436F
        ret z                               ; 4371
        ld a,(ix+ACT_XL)                    ; 4372  왼쪽 x
        add a,05h                           ; 4375  엎드리면 몸이 옆으로 길어지므로 x 를 되돌린다
        ld (ix+ACT_XL),a                    ; 4377
        add a,08h                           ; 437A
        ld (ix+ACT_XR),a                    ; 437C  오른쪽 x
        ld (ix+ACT_TOP),14h                 ; 437F  앉은 키 20화소
        ld (ix+ACT_MOTION),02h              ; 4383  동작 = 앉기
        ld (ix+ACT_FRAME),02h               ; 4387  그림 번호
        ret                                 ; 438B

; 걷는 중
pose_walk:
        call lever_update                   ; 438C  엘리베이터 안에서 위아래 조작을 엘리베이터의 명령으로 바꾼다
        ld a,(ix+ACT_INPUT)                 ; 438F  조작 비트
        bit 4,a                             ; 4392  점프 버튼
        jp nz,kick_start                    ; 4394  점프 버튼: 뛰어 차기를 시작한다
        rrca                                ; 4397
        jp c,walk_left                      ; 4398  왼쪽으로 걷기
        rrca                                ; 439B
        jp c,walk_right                     ; 439C  오른쪽으로 걷기

; 선다
pose_stand:
        ld (ix+ACT_TOP),1dh                 ; 439F  서 있는 키 29화소
        ld (ix+ACT_FEET),06h                ; 43A3  층 바닥에서 발까지의 높이
        xor a                               ; 43A7
        ld (ix+ACT_DX),a                    ; 43A8  가로 속도
        ld (ix+ACT_MOTION),a                ; 43AB  동작
        ld (ix+ACT_FRAME),a                 ; 43AE  그림 번호
        ret                                 ; 43B1

; 왼쪽으로 걷기
walk_left:
        ld a,(ix+ACT_FACE)                  ; 43B2  보는 쪽
        ld (ix+ACT_FACE),00h                ; 43B5  보는 쪽 = 왼쪽
        or a                                ; 43B9
        jp nz,pose_stand                    ; 43BA  돌아설 때는 한 틱 멈춘다

; 한 걸음. 두 그림을 번갈아 쓰며 몸이 1화소씩 오르내린다
walk_step:
        ld a,(ix+ACT_ANIM)                  ; 43BD  동작 안의 시간
        xor 01h                             ; 43C0
        call nz,step_sound                  ; 43C2  주인공의 발소리
        ld (ix+ACT_ANIM),a                  ; 43C5
        ld (ix+ACT_FRAME),a                 ; 43C8  그림 번호
        ld b,a                              ; 43CB
        ld a,06h                            ; 43CC
        add a,b                             ; 43CE
        ld (ix+ACT_FEET),a                  ; 43CF  층 바닥에서 발까지의 높이
        add a,17h                           ; 43D2
        ld (ix+ACT_TOP),a                   ; 43D4  머리 높이
        ld b,(ix+ACT_DX)                    ; 43D7  가로 속도
        ld a,(ix+ACT_XL)                    ; 43DA  왼쪽 x
        add a,b                             ; 43DD
        ld (ix+ACT_XL),a                    ; 43DE
        add a,08h                           ; 43E1
        ld (ix+ACT_XR),a                    ; 43E3  오른쪽 x
        ret                                 ; 43E6

; 오른쪽으로 걷기
walk_right:
        ld a,(ix+ACT_FACE)                  ; 43E7  보는 쪽
        ld (ix+ACT_FACE),01h                ; 43EA  보는 쪽 = 오른쪽
        or a                                ; 43EE
        jp z,pose_stand                     ; 43EF  선다
        jp walk_step                        ; 43F2  한 걸음

;------------------------------------------------------------------------------
; 점프 버튼: 뛰어 차기를 시작한다
;   [버그] 적은 뛰지 못하게 하려던 검사가 듣지 않는다. OR A (B7h) 를 XOR A (AFh) 로 잘못 써서
;   늘 0 이 되므로 RET NZ 는 절대로 돌아가지 않는다. 적의 AI 가 점프 버튼을 누르는 일이 없어 티는 안 난다.
;   쓰는 곳: pose_walk, pose_idle, pose_crouch
kick_start:
        ld a,(actor_no)                     ; 43F5  처리 중인 인물 번호
        xor a                               ; 43F8  [버그] OR A 여야 한다. 이러면 A 가 늘 0
        ret nz                              ; 43F9  그래서 절대로 돌아가지 않는다
        ld a,(ix+ACT_INPUT)                 ; 43FA  조작 비트
        and 03h                             ; 43FD
        ld c,00h                            ; 43FF
        or a                                ; 4401
        jr z,L_440B                         ; 4402
        ld c,0feh                           ; 4404  왼쪽으로
        dec a                               ; 4406
        jr z,L_440B                         ; 4407
        ld c,02h                            ; 4409  오른쪽으로
L_440B:
        ld (ix+ACT_DX),c                    ; 440B  가로 속도
        ld (ix+ACT_ANIM),00h                ; 440E  동작 안의 시간
        ld (ix+ACT_MOTION),07h              ; 4412  동작 = 발차기
        ld a,33h                            ; 4416  뛰는 소리
        call play_sound                     ; 4418  효과음 명령을 보낸다
        ret                                 ; 441B

;------------------------------------------------------------------------------
; 주인공의 발소리
;   쓰는 곳: walk_step
step_sound:
        push af                             ; 441C
        ld a,(actor_no)                     ; 441D  처리 중인 인물 번호
        or a                                ; 4420
        jr nz,L_4428                        ; 4421
        ld a,66h                            ; 4423
        call play_sound                     ; 4425  효과음 명령을 보낸다
L_4428:
        pop af                              ; 4428
        ret                                 ; 4429

; 서 있을 때
pose_idle:
        call lever_update                   ; 442A  엘리베이터 안에서 위아래 조작을 엘리베이터의 명령으로 바꾼다
        ld a,(ix+ACT_INPUT)                 ; 442D  조작 비트
        bit 4,a                             ; 4430
        jp nz,kick_start                    ; 4432  점프 버튼: 뛰어 차기를 시작한다
        rrca                                ; 4435
        jp c,pose_walk_l                    ; 4436  왼쪽으로 걷기 시작
        rrca                                ; 4439
        jp c,pose_walk_r                    ; 443A  오른쪽으로 걷기 시작
        rrca                                ; 443D
        ret nc                              ; 443E  아래를 누르지 않았으면 그대로
        ld (ix+ACT_TOP),14h                 ; 443F  머리 높이
        ld (ix+ACT_FEET),06h                ; 4443  층 바닥에서 발까지의 높이
        ld (ix+ACT_MOTION),02h              ; 4447  동작 = 앉기
        ld (ix+ACT_FRAME),02h               ; 444B  그림 번호
        ret                                 ; 444F

; 왼쪽으로 걷기 시작
pose_walk_l:
        ld (ix+ACT_DX),0feh                 ; 4450  가로 속도
        ld (ix+ACT_MOTION),01h              ; 4454  동작 = 걷기
        ld (ix+ACT_ANIM),00h                ; 4458  동작 안의 시간
        jp walk_left                        ; 445C  왼쪽으로 걷기

; 오른쪽으로 걷기 시작
pose_walk_r:
        ld (ix+ACT_DX),02h                  ; 445F  가로 속도
        ld (ix+ACT_MOTION),01h              ; 4463  동작 = 걷기
        ld (ix+ACT_ANIM),00h                ; 4467  동작 안의 시간
        jp walk_right                       ; 446B  오른쪽으로 걷기

; 뛰는 중(떨어지는 중)
pose_hop:
        ld a,(ix+ACT_INPUT)                 ; 446E  조작 비트
        and 03h                             ; 4471
        jp z,L_4482                         ; 4473
        ld (ix+ACT_FACE),00h                ; 4476  보는 쪽 = 왼쪽
        rra                                 ; 447A
        jp c,L_4482                         ; 447B
        ld (ix+ACT_FACE),01h                ; 447E  보는 쪽 = 오른쪽
L_4482:
        ld a,(ix+ACT_INPUT)                 ; 4482
        bit 4,a                             ; 4485
        jp nz,hop_to_kick                   ; 4487  공중에서 점프 버튼을 다시 누르면 발차기로
        ld a,(ix+ACT_DX)                    ; 448A  가로 속도
        add a,(ix+ACT_XL)                   ; 448D  왼쪽 x
        ld (ix+ACT_XL),a                    ; 4490
        add a,08h                           ; 4493
        ld (ix+ACT_XR),a                    ; 4495  오른쪽 x
        ld a,(ix+ACT_ANIM)                  ; 4498  동작 안의 시간
        cp 0eh                              ; 449B  14틱이면 끝
        jp z,pose_stand                     ; 449D  선다
        ld h,00h                            ; 44A0
        add a,a                             ; 44A2
        add a,a                             ; 44A3
        ld l,a                              ; 44A4
        ld de,tbl_hop                       ; 44A5  표의 한 칸 = 머리, 발, 그림, 순번
        add hl,de                           ; 44A8
        ld a,(hl)                           ; 44A9
        ld (ix+ACT_TOP),a                   ; 44AA  머리 높이
        inc hl                              ; 44AD
        ld a,(hl)                           ; 44AE
        ld (ix+ACT_FEET),a                  ; 44AF  층 바닥에서 발까지의 높이
        inc hl                              ; 44B2
        ld a,(hl)                           ; 44B3
        ld (ix+ACT_FRAME),a                 ; 44B4  그림 번호
        inc (ix+ACT_ANIM)                   ; 44B7  동작 안의 시간
        ret                                 ; 44BA

; 뛰다가 발차기로 바꾼다
hop_to_kick:
        ld (ix+ACT_ANIM),00h                ; 44BB  동작 안의 시간
        ld (ix+ACT_MOTION),07h              ; 44BF  동작 = 발차기
        ld a,06h                            ; 44C3
        sub (ix+ACT_FEET)                   ; 44C5  층 바닥에서 발까지의 높이
        ld (ix+ACT_FEET),06h                ; 44C8
        add a,(ix+ACT_TOP)                  ; 44CC  머리 높이
        ld (ix+ACT_TOP),a                   ; 44CF
        ld a,33h                            ; 44D2
        call play_sound                     ; 44D4  효과음 명령을 보낸다
        ret                                 ; 44D7

;------------------------------------------------------------------------------
; 뛰기 14틱의 표. 한 칸은 (머리 높이, 발 높이, 그림, 순번)
tbl_hop:
        db 22h,0dh,03h,00h                  ; 44D8
        db 27h,12h,03h,01h                  ; 44DC
        db 28h,19h,05h,02h                  ; 44E0
        db 2bh,1ch,05h,03h                  ; 44E4
        db 2dh,1eh,05h,04h                  ; 44E8
        db 2eh,1fh,05h,05h                  ; 44EC
        db 2eh,1fh,05h,06h                  ; 44F0
        db 2dh,1eh,05h,07h                  ; 44F4
        db 2bh,1ch,05h,08h                  ; 44F8
        db 28h,19h,05h,09h                  ; 44FC
        db 24h,15h,05h,0ah                  ; 4500
        db 22h,0dh,03h,0bh                  ; 4504
        db 21h,0ah,00h,0ch                  ; 4508
        db 1fh,08h,01h,0dh                  ; 450C

; 앉아 있을 때
pose_crouch:
        ld a,(ix+ACT_INPUT)                 ; 4510  조작 비트
        bit 4,a                             ; 4513
        jp nz,kick_start                    ; 4515  점프 버튼: 뛰어 차기를 시작한다
        rrca                                ; 4518
        jp c,crouch_left                    ; 4519  왼쪽 보기
        rrca                                ; 451C
        jp c,crouch_right                   ; 451D  오른쪽 보기
        rrca                                ; 4520
        jp c,crouch_down                    ; 4521  아래를 한 번 더 누르면 엎드린다
        rrca                                ; 4524
        ret nc                              ; 4525
        jp pose_stand                       ; 4526  선다

; 왼쪽 보기
crouch_left:
        ld (ix+ACT_FACE),00h                ; 4529  보는 쪽 = 왼쪽
        ret                                 ; 452D

; 오른쪽 보기
crouch_right:
        ld (ix+ACT_FACE),01h                ; 452E  보는 쪽 = 오른쪽
        ret                                 ; 4532

; 아래를 한 번 더 누르면 엎드린다(적만 할 수 있다)
crouch_down:
        ld a,(ix+ACT_LOC)                   ; 4533  있는 곳
        cp 02h                              ; 4536  엘리베이터 지붕인가
        ret z                               ; 4538  엘리베이터 지붕에서는 못 엎드림
        ld a,(actor_no)                     ; 4539  처리 중인 인물 번호
        or a                                ; 453C
        ret z                               ; 453D  주인공은 엎드리지 못한다
        ld a,(ix+ACT_XL)                    ; 453E  왼쪽 x
        sub 05h                             ; 4541
        ld (ix+ACT_XL),a                    ; 4543
        add a,12h                           ; 4546  엎드리면 폭 18화소
        ld (ix+ACT_XR),a                    ; 4548  오른쪽 x
        ld (ix+ACT_TOP),0bh                 ; 454B  엎드린 키 11화소
        ld (ix+ACT_MOTION),04h              ; 454F  동작 = 엎드리기
        ld (ix+ACT_FRAME),09h               ; 4553  그림 번호
        ret                                 ; 4557

;------------------------------------------------------------------------------
; 총 버튼이 눌렸으면 총알을 만든다
;   쓰는 곳: kick_update, actor_walkable
shoot_update:
        ld a,(ix+ACT_INPUT)                 ; 4558  조작 비트
        bit 5,a                             ; 455B
        ret z                               ; 455D  총 버튼이 아님
        ld b,02h                            ; 455E
        ld a,(actor_no)                     ; 4560  처리 중인 인물 번호
        or a                                ; 4563
        jr z,shoot_slot                     ; 4564  주인공은 세 칸 가운데 빈 칸을 찾는다
        ld hl,(actor_bullet)                ; 4566  처리 중인 인물의 총알 칸 주소
        ld a,(hl)                           ; 4569
        inc a                               ; 456A
        ret nz                              ; 456B  적은 한 번에 한 발만

; 총알 칸 하나를 준비한다. 실제 발사는 조금 뒤에 bullet_step 이 한다
shoot_make:
        ld a,(ix+ACT_LOC)                   ; 456C  있는 곳
        cp 03h                              ; 456F  통로로 추락인가
        ret nc                              ; 4571  추락, 에스컬레이터, 문 안에서는 못 쏨
        ld a,(ix+ACT_MOTION)                ; 4572  동작
        cp 07h                              ; 4575  발차기 중에는 쏠 수 있다
        jr z,L_457C                         ; 4577
        cp 05h                              ; 4579  쓰러짐인가
        ret nc                              ; 457B
L_457C:
        ld hl,bullets_state                 ; 457C  첫 총알의 상태
        ld a,(actor_no)                     ; 457F  처리 중인 인물 번호
        add a,b                             ; 4582
        add a,a                             ; 4583
        add a,a                             ; 4584
        add a,a                             ; 4585
        add a,l                             ; 4586
        ld l,a                              ; 4587
        ld a,h                              ; 4588
        adc a,00h                           ; 4589
        ld h,a                              ; 458B
        ld (hl),00h                         ; 458C  상태 0 = 겨누는 중
        inc hl                              ; 458E
        inc hl                              ; 458F
        inc hl                              ; 4590
        ; 쏜 사람의 주소와 번호를 적는다
        push ix                             ; 4591
        pop de                              ; 4593
        ld (hl),e                           ; 4594
        inc hl                              ; 4595
        ld (hl),d                           ; 4596
        inc hl                              ; 4597
        ld a,(actor_no)                     ; 4598  처리 중인 인물 번호
        ld (hl),a                           ; 459B
        ret                                 ; 459C

; 주인공은 세 칸 가운데 빈 칸을 찾는다(한꺼번에 세 발까지)
shoot_slot:
        ld hl,(actor_bullet)                ; 459D  처리 중인 인물의 총알 칸 주소
        ld a,(hl)                           ; 45A0
        inc a                               ; 45A1
        jr z,shoot_make                     ; 45A2  총알 칸 하나를 준비한다
        dec b                               ; 45A4
        ld de,0fffbh                        ; 45A5
        add hl,de                           ; 45A8
        ld a,(hl)                           ; 45A9
        inc a                               ; 45AA
        jr z,shoot_make                     ; 45AB
        dec b                               ; 45AD
        add hl,de                           ; 45AE
        ld a,(hl)                           ; 45AF
        inc a                               ; 45B0
        jr z,shoot_make                     ; 45B1
        ret                                 ; 45B3

;==============================================================================
; 엘리베이터 손잡이
;==============================================================================

;------------------------------------------------------------------------------
; 엘리베이터 안에서 위아래 조작을 엘리베이터의 명령으로 바꾼다
;   쓰는 곳: pose_walk, pose_idle
lever_update:
        ld a,(ix+ACT_LOC)                   ; 45B4  있는 곳
        dec a                               ; 45B7
        ret nz                              ; 45B8  엘리베이터 안에 있을 때만
        ld a,(actor_no)                     ; 45B9  처리 중인 인물 번호
        jp lever_player                     ; 45BC  주인공의 손잡이: 경보 뒤에는 같은 방향을 lever_delay 틱 동안 눌러야 듣는다

; 적은 주인공이 7층 이상에 있을 때만 엘리베이터를 조종한다
lever_enemy:
        ld a,(player+ACT_FLOOR)             ; 45BF  주인공 층
        cp 07h                              ; 45C2
        ret c                               ; 45C4

; 명령을 넣는다
lever_apply:
        ld a,(ix+ACT_INPUT)                 ; 45C5  조작 비트
        ld b,a                              ; 45C8
        and 0f3h                            ; 45C9  위아래 비트는 여기서 써 버린다(앉기나 일어서기가 되지 않게)
        ld (ix+ACT_INPUT),a                 ; 45CB
        bit 3,b                             ; 45CE
        jr nz,lever_up                      ; 45D0  위로
        bit 2,b                             ; 45D2
        ret z                               ; 45D4
        call my_elev                        ; 45D5  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld (iy+ELV_CMD),0feh                ; 45D8  아래로 2화소씩
        ret                                 ; 45DC

; 위로
lever_up:
        call my_elev                        ; 45DD  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld (iy+ELV_CMD),02h                 ; 45E0  위로 2화소씩
        ret                                 ; 45E4

;------------------------------------------------------------------------------
; 마지막 엘리베이터가 지하 바닥에 닿을 때까지 저절로 내려가게 한다
;   쓰는 곳: stage_end
ride_to_basement:
        ld a,06h                            ; 45E5
        ld (screen_mode),a                  ; 45E7  화면 상태 번호
L_45EA:
        ld hl,elev_ctl                      ; 45EA  통로 7개의 엘리베이터 조종값 쌍
        ld a,(basement_shaft)               ; 45ED  지하로 내려가는 엘리베이터가 있는 통로 번호
        inc a                               ; 45F0
        add a,a                             ; 45F1
        ld e,a                              ; 45F2
        ld d,00h                            ; 45F3
        add hl,de                           ; 45F5
        ld (hl),0feh                        ; 45F6  아래로
        ld ix,player                        ; 45F8  주인공 구조체
        ld (ix+ACT_INPUT),00h               ; 45FC  조작 비트
        call my_elev                        ; 4600  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        jp hidden_basement1                 ; 4603  반복 조건은 스프라이트 표의 빈칸에 숨긴 코드(6352h)에 있다
        db 00h,00h                          ; 4606  안 쓰이는 2바이트

; 그동안의 한 틱
ride_basement_tick:
        call scroll_update                  ; 4608  주인공을 따라 화면을 위아래로 움직인다
        call elevators_update               ; 460B  엘리베이터 11대를 움직이고 그린다
        call doors_update                   ; 460E  열린 문 두 개를 진행시키고, 고칠 타일 목록을 만든다
        call player_update                  ; 4611  주인공의 한 틱
        call car_update                     ; 4614  지하의 도주 차를 움직인다
        call spr_sort                       ; 4617  스프라이트 24칸을 우선순위 순서로 늘어놓는다
        call wait_tick                      ; 461A  다음 틱까지 기다린다
        jp L_45EA                           ; 461D

;------------------------------------------------------------------------------
; 적의 실력을 넣고, 경보 상태를 처리한다
;   스테이지 시간이 정해진 값을 넘으면(10h 이상) 경보가 울린다. 경보 뒤에는 시간이 갈수록
;   엘리베이터 손잡이가 늦게 듣고(최대 12틱), 적의 총알이 빨라진다.
;   쓰는 곳: skill_calc
set_skill_alarm:
        ld (enemy_skill),a                  ; 4620  적의 실력
        xor a                               ; 4623
        ld (lever_delay),a                  ; 4624  손잡이가 듣기까지 눌러야 하는 틱 수
        ld a,(stage_time_hi)                ; 4627  스테이지 경과 시간의 위 바이트
        sub 10h                             ; 462A
        ret c                               ; 462C  아직 경보 전
        inc a                               ; 462D
        add a,a                             ; 462E  (지난 단계 + 1) x 2
        cp 0ch                              ; 462F
        jr c,L_4635                         ; 4631
        ld a,0ch                            ; 4633
L_4635:
        ld (lever_delay),a                  ; 4635
        and 04h                             ; 4638
        jp nz,L_4649                        ; 463A
        ld a,(bullet_speed)                 ; 463D  적 총알의 속도
        cp 08h                              ; 4640
        jp nc,L_4649                        ; 4642  총알 속도는 8 까지
        inc a                               ; 4645
        ld (bullet_speed),a                 ; 4646
L_4649:
        ; 경보가 막 울린 순간의 소리 순서: 음악 멈춤, 경보음, 빠른 음악
        ld a,(stage_time_hi)                ; 4649  스테이지 경과 시간의 위 바이트
        cp 10h                              ; 464C
        ret nz                              ; 464E
        ld a,(stage_time)                   ; 464F  스테이지 경과 시간의 아래 바이트
        or a                                ; 4652
        jp z,alarm_stop_bgm                 ; 4653  0: 배경음악을 멈춘다
        dec a                               ; 4656
        jp z,alarm_sound                    ; 4657  1: 경보음
        dec a                               ; 465A
        ret nz                              ; 465B
        ld a,82h                            ; 465C  경보 음악
        ld (snd_request),a                  ; 465E  다음에 틀 배경음악
        call snd_enqueue                    ; 4661  snd_request 의 곡을 대기열에 넣는다
        ret                                 ; 4664

; 0: 배경음악을 멈춘다
alarm_stop_bgm:
        ld a,80h                            ; 4665
        ld (snd_request),a                  ; 4667  다음에 틀 배경음악
        call snd_enqueue                    ; 466A  snd_request 의 곡을 대기열에 넣는다
        ret                                 ; 466D

; 1: 경보음
alarm_sound:
        ld a,3eh                            ; 466E
        ld (SND_CMD),a                      ; 4670  사운드 CPU 에 보내는 명령
        ret                                 ; 4673

; 주인공의 손잡이: 경보 뒤에는 같은 방향을 lever_delay 틱 동안 눌러야 듣는다
lever_player:
        or a                                ; 4674
        jp nz,lever_enemy                   ; 4675  적은 주인공이 7층 이상에 있을 때만 엘리베이터를 조종한다
        ld a,(ix+ACT_INPUT)                 ; 4678  조작 비트
        and 0ch                             ; 467B
        ld b,a                              ; 467D
        ld hl,lever_prev                    ; 467E  주인공이 직전에 넣은 위아래 조작
        cp (hl)                             ; 4681
        ld (hl),a                           ; 4682
        jp nz,lever_restart                 ; 4683  방향이 바뀌었으면 처음부터 센다
        ld hl,lever_hold                    ; 4686  위아래 조작을 이어서 누른 틱 수
        inc (hl)                            ; 4689

; 충분히 눌렀는가
lever_check:
        ld a,(lever_delay)                  ; 468A  손잡이가 듣기까지 눌러야 하는 틱 수
        ld b,a                              ; 468D
        ld a,(hl)                           ; 468E
        cp b                                ; 468F
        jp c,lever_not_yet                  ; 4690  아직 듣지 않는다
        ld (hl),00h                         ; 4693
        jp lever_apply                      ; 4695  명령을 넣는다

; 다시 센다
lever_restart:
        ld hl,lever_hold                    ; 4698  위아래 조작을 이어서 누른 틱 수
        ld (hl),00h                         ; 469B
        jp lever_check                      ; 469D  충분히 눌렀는가

; 아직 듣지 않는다
lever_not_yet:
        ld a,(ix+ACT_INPUT)                 ; 46A0  조작 비트
        and 0f3h                            ; 46A3
        ld (ix+ACT_INPUT),a                 ; 46A5
        ret                                 ; 46A8

;------------------------------------------------------------------------------
; 손잡이 상태를 지운다(HL = 주인공 스프라이트)
;   쓰는 곳: player_init
lever_reset:
        xor a                               ; 46A9
        ld (lever_prev),a                   ; 46AA  주인공이 직전에 넣은 위아래 조작
        ld (lever_hold),a                   ; 46AD  위아래 조작을 이어서 누른 틱 수
        ld (lever_delay),a                  ; 46B0  손잡이가 듣기까지 눌러야 하는 틱 수
        ld hl,spr_player                    ; 46B3  주인공 스프라이트 두 칸
        ret                                 ; 46B6

;------------------------------------------------------------------------------
; 배경음악을 고른다(보통 81h, 경보 뒤 83h)
;   쓰는 곳: bgm_start
bgm_select:
        ld hl,snd_request                   ; 46B7  다음에 틀 배경음악
        ld (hl),81h                         ; 46BA
        ld a,(stage_time_hi)                ; 46BC  스테이지 경과 시간의 위 바이트
        cp 10h                              ; 46BF
        ret c                               ; 46C1
        inc (hl)                            ; 46C2
        inc (hl)                            ; 46C3
        ret                                 ; 46C4

;==============================================================================
; 복도의 벽과 엘리베이터 통로
;==============================================================================

; 복도에 있는 사람의 벽 충돌과 엘리베이터 타기를 처리한다
floor_collide:
        ld (ix+ACT_VIS),02h                 ; 46C5  보임 상태 = 보통
        call floor_walls                    ; 46C9  이 층의 벽 표 주소를 HL 에
        ; 벽 표에서 왼쪽 가장자리가 있는 구역을 찾는다
        ld b,(ix+ACT_XL)                    ; 46CC  왼쪽 x
        ld c,(ix+ACT_XR)                    ; 46CF  오른쪽 x
        ld d,0bh                            ; 46D2
L_46D4:
        ld a,b                              ; 46D4
        cp (hl)                             ; 46D5
        jp c,L_46DF                         ; 46D6
        inc hl                              ; 46D9
        ld d,(hl)                           ; 46DA
        inc hl                              ; 46DB
        jp L_46D4                           ; 46DC
L_46DF:
        ld e,(hl)                           ; 46DF
        ld a,e                              ; 46E0
        dec a                               ; 46E1
        sub c                               ; 46E2
        jp c,floor_straddle                 ; 46E3  몸이 두 구역에 걸쳤다
        ld a,d                              ; 46E6
        cp 0bh                              ; 46E7
        jp c,in_shaft                       ; 46E9  통로 한가운데에 있다
        call try_reddoor                    ; 46EC  빨간 문으로 들어가는지
        ret z                               ; 46EF
        call escal_try                      ; 46F0  에스컬레이터를 타는지
        ret                                 ; 46F3

; 두 구역의 경계에 걸쳤을 때
floor_straddle:
        inc hl                              ; 46F4
        ld h,(hl)                           ; 46F5
        ld a,d                              ; 46F6
        cp 0bh                              ; 46F7
        jp z,wall_left                      ; 46F9  왼쪽이 벽
        ld a,h                              ; 46FC
        cp 0bh                              ; 46FD
        jr z,wall_right                     ; 46FF  오른쪽이 벽
        ld a,(ix+ACT_MOTION)                ; 4701  동작
        cp 08h                              ; 4704  착지인가
        jp nz,step_to_shaft                 ; 4706  착지하는 중에는 구역을 넘지 못한다
        ld a,d                              ; 4709
        cp 0ch                              ; 470A
        jp nz,wall_left                     ; 470C

; 오른쪽 벽에 막힌다
wall_right:
        ld (ix+ACT_BLOCK),01h               ; 470F  막힌 방향

; 경계 왼쪽으로 붙인다
push_to_left:
        dec e                               ; 4713
        ld a,e                              ; 4714
        sub c                               ; 4715
        add a,b                             ; 4716
        ld (ix+ACT_XL),a                    ; 4717  왼쪽 x
        ld (ix+ACT_XR),e                    ; 471A  오른쪽 x
        ret                                 ; 471D

; 왼쪽 벽에 막힌다
wall_left:
        ld (ix+ACT_BLOCK),01h               ; 471E  막힌 방향

; 경계 오른쪽으로 붙인다
push_to_right:
        ld a,e                              ; 4722
        sub b                               ; 4723
        add a,c                             ; 4724
        ld (ix+ACT_XR),a                    ; 4725  오른쪽 x
        ld (ix+ACT_XL),e                    ; 4728  왼쪽 x
        ret                                 ; 472B

; 복도에서 통로로 발을 내디딘다(오른쪽으로 가는 경우부터)
step_to_shaft:
        ld a,d                              ; 472C
        ld (ix+ACT_ELEV),a                  ; 472D  타고 있는 엘리베이터 번호 또는 문 번호
        cp 0ch                              ; 4730
        jp c,step_to_shaft_l                ; 4732  왼쪽으로 가는 경우
        ld a,(ix+ACT_DX)                    ; 4735  가로 속도
        or a                                ; 4738
        ret m                               ; 4739
        ld a,h                              ; 473A
        ld (ix+ACT_ELEV),a                  ; 473B
        call my_elev                        ; 473E  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ; 층 - 엘리베이터 층 으로 경우를 나눈다: 1 이면 엘리베이터가 한 층 아래, 0 이면 같은 층, -1 이면 위층
        ld a,(ix+ACT_FLOOR)                 ; 4741  층
        sub (iy+ELV_FLOOR)                  ; 4744  현재 층
        cp 03h                              ; 4747
        jp p,shaft_fall_r                   ; 4749  빈 통로로 떨어진다
        cp 01h                              ; 474C
        jp z,step_r_1below                  ; 474E  엘리베이터가 한 층 아래
        jp p,step_r_2below                  ; 4751  엘리베이터가 두 층 아래: 지붕이 발밑 32화소 안이면 올라탄다
        cp 0ffh                             ; 4754
        jp z,step_r_above                   ; 4756  엘리베이터가 위층: 2단이면 아래 칸을 탈 수 있다
        jp p,step_r_same                    ; 4759  엘리베이터가 같은 층
        cp 0feh                             ; 475C
        jp z,step_r_2above                  ; 475E  엘리베이터가 두 층 위
        ld a,(iy+ELV_BOT)                   ; 4761  다닐 수 있는 맨 아래층
        cp (ix+ACT_FLOOR)                   ; 4764  층
        jp nz,shaft_fall_r                  ; 4767  빈 통로로 떨어진다
        ret                                 ; 476A

; 왼쪽으로 가는 경우
step_to_shaft_l:
        ld a,(ix+ACT_DX)                    ; 476B  가로 속도
        dec a                               ; 476E
        ret p                               ; 476F
        ld a,d                              ; 4770
        ld (ix+ACT_ELEV),a                  ; 4771  타고 있는 엘리베이터 번호 또는 문 번호
        call my_elev                        ; 4774  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(ix+ACT_FLOOR)                 ; 4777  층
        sub (iy+ELV_FLOOR)                  ; 477A  현재 층
        cp 03h                              ; 477D
        jp p,shaft_fall_l                   ; 477F  빈 통로로 떨어진다
        cp 01h                              ; 4782
        jp z,step_l_1below                  ; 4784  왼쪽: 한 층 아래
        jp p,step_l_2below                  ; 4787  왼쪽: 두 층 아래
        cp 0ffh                             ; 478A
        jp z,step_l_above                   ; 478C  왼쪽: 위층
        jp p,step_l_same                    ; 478F  왼쪽: 같은 층
        cp 0feh                             ; 4792
        jp z,step_l_2above                  ; 4794  왼쪽: 두 층 위
        ld a,(iy+ELV_BOT)                   ; 4797  다닐 수 있는 맨 아래층
        cp (ix+ACT_FLOOR)                   ; 479A  층
        jp nz,shaft_fall_l                  ; 479D  빈 통로로 떨어진다
        ret                                 ; 47A0

; 엘리베이터가 두 층 아래: 지붕이 발밑 32화소 안이면 올라탄다
step_r_2below:
        ld a,(ix+ACT_DX)                    ; 47A1  가로 속도
        or a                                ; 47A4
        jp z,step_r_blocked                 ; 47A5  막힌다
        ld a,(ix+ACT_FEET)                  ; 47A8  층 바닥에서 발까지의 높이
        add a,30h                           ; 47AB
        sub (iy+ELV_OFS)                    ; 47AD  층 바닥에서 떨어진 높이
        cp 20h                              ; 47B0
        jp nc,shaft_fall_r                  ; 47B2  빈 통로로 떨어진다

; 지붕으로 뛰어내린다
step_r_roof:
        ld l,a                              ; 47B5
        call may_ride_roof                  ; 47B6  적이면 그럴 마음이 있는지 본다
        jr nc,step_r_blocked                ; 47B9  막힌다
        ld c,l                              ; 47BB
        call hop_start                      ; 47BC  발밑이 없어졌다: 떨어지는 동작을 시작한다
        ld (ix+ACT_DX),02h                  ; 47BF  가로 속도
        ld (ix+ACT_LOC),02h                 ; 47C3  있는 곳 = 엘리베이터 지붕
        ret                                 ; 47C7

; 막힌다(오른쪽)
step_r_blocked:
        ld (ix+ACT_BLOCK),02h               ; 47C8  막힌 방향
        jp push_to_left                     ; 47CC  경계 왼쪽으로 붙인다

; 왼쪽: 두 층 아래
step_l_2below:
        ld a,(ix+ACT_DX)                    ; 47CF  가로 속도
        or a                                ; 47D2
        jp z,step_l_blocked                 ; 47D3  막힌다
        ld a,(ix+ACT_FEET)                  ; 47D6  층 바닥에서 발까지의 높이
        add a,30h                           ; 47D9
        sub (iy+ELV_OFS)                    ; 47DB  층 바닥에서 떨어진 높이
        cp 20h                              ; 47DE
        jp nc,shaft_fall_l                  ; 47E0  빈 통로로 떨어진다

; 왼쪽: 지붕으로
step_l_roof:
        ld l,a                              ; 47E3
        call may_ride_roof                  ; 47E4  지붕에 타도 되는가
        jr nc,step_l_blocked                ; 47E7  막힌다
        ld c,l                              ; 47E9
        call hop_start                      ; 47EA  발밑이 없어졌다: 떨어지는 동작을 시작한다
        ld (ix+ACT_DX),0feh                 ; 47ED  가로 속도
        ld (ix+ACT_LOC),02h                 ; 47F1  있는 곳 = 엘리베이터 지붕
        ret                                 ; 47F5

; 막힌다(왼쪽)
step_l_blocked:
        ld (ix+ACT_BLOCK),02h               ; 47F6  막힌 방향
        jp push_to_right                    ; 47FA  경계 오른쪽으로 붙인다

; 엘리베이터가 한 층 아래
step_r_1below:
        ld a,(ix+ACT_DX)                    ; 47FD  가로 속도
        or a                                ; 4800
        jp z,step_r_blocked                 ; 4801  막힌다
        ld a,(ix+ACT_FEET)                  ; 4804  층 바닥에서 발까지의 높이
        sub (iy+ELV_OFS)                    ; 4807  층 바닥에서 떨어진 높이
        cp 04h                              ; 480A
        jp p,step_r_roof                    ; 480C  바닥보다 4화소 넘게 낮으면 지붕으로
        add a,30h                           ; 480F
        ld l,a                              ; 4811
        ld a,(ix+ACT_TOP)                   ; 4812  머리 높이
        sub (iy+ELV_OFS)                    ; 4815
        jp nc,step_r_blocked                ; 4818

; 엘리베이터 안으로 들어간다
step_r_car:
        call may_ride_car                   ; 481B  엘리베이터 안에 타도 되는가
        jp nc,step_r_blocked                ; 481E  막힌다
        ld c,l                              ; 4821
        call hop_start                      ; 4822  발밑이 없어졌다: 떨어지는 동작을 시작한다
        ld (ix+ACT_DX),02h                  ; 4825  가로 속도
        ld (ix+ACT_LOC),01h                 ; 4829  있는 곳 = 엘리베이터 안
        ret                                 ; 482D

; 왼쪽: 한 층 아래
step_l_1below:
        ld a,(ix+ACT_DX)                    ; 482E  가로 속도
        or a                                ; 4831
        jp z,step_l_blocked                 ; 4832  막힌다
        ld a,(ix+ACT_FEET)                  ; 4835  층 바닥에서 발까지의 높이
        sub (iy+ELV_OFS)                    ; 4838  층 바닥에서 떨어진 높이
        cp 04h                              ; 483B
        jp p,step_l_roof                    ; 483D  왼쪽: 지붕으로
        add a,30h                           ; 4840
        ld l,a                              ; 4842
        ld a,(ix+ACT_TOP)                   ; 4843  머리 높이
        sub (iy+ELV_OFS)                    ; 4846
        jp nc,step_l_blocked                ; 4849

; 왼쪽: 엘리베이터 안으로
step_l_car:
        call may_ride_car                   ; 484C  엘리베이터 안에 타도 되는가
        jp nc,step_l_blocked                ; 484F  막힌다
        ld c,l                              ; 4852
        call hop_start                      ; 4853  발밑이 없어졌다: 떨어지는 동작을 시작한다
        ld (ix+ACT_DX),0feh                 ; 4856  가로 속도
        ld (ix+ACT_LOC),01h                 ; 485A  있는 곳 = 엘리베이터 안
        ret                                 ; 485E

; 엘리베이터가 같은 층
step_r_same:
        ld a,(iy+ELV_DBL)                   ; 485F  2단 엘리베이터인지
        or a                                ; 4862
        jp z,step_r_same1                   ; 4863  1단 엘리베이터
        ld a,(ix+ACT_DX)                    ; 4866  가로 속도
        or a                                ; 4869
        jp z,step_r_blocked                 ; 486A  막힌다
        ld a,(ix+ACT_FEET)                  ; 486D  층 바닥에서 발까지의 높이
        sub (iy+ELV_OFS)                    ; 4870  층 바닥에서 떨어진 높이
        ld l,a                              ; 4873
        cp 04h                              ; 4874
        jp p,step_r_car                     ; 4876  엘리베이터 안으로 들어간다
        add a,30h                           ; 4879
        ld l,a                              ; 487B
        ld a,(ix+ACT_ELEV)                  ; 487C  타고 있는 엘리베이터 번호 또는 문 번호
        or 80h                              ; 487F  2단이면 아래 칸의 지붕
        ld (ix+ACT_ELEV),a                  ; 4881
        ld a,(ix+ACT_TOP)                   ; 4884  머리 높이
        sub (iy+ELV_OFS)                    ; 4887
        jp nc,step_r_blocked                ; 488A  막힌다
        ld a,l                              ; 488D
        jp step_r_roof                      ; 488E  지붕으로 뛰어내린다

; 1단 엘리베이터
step_r_same1:
        ld a,(ix+ACT_FEET)                  ; 4891  층 바닥에서 발까지의 높이
        sub (iy+ELV_OFS)                    ; 4894  층 바닥에서 떨어진 높이
        ld l,a                              ; 4897
        cp 04h                              ; 4898
        jp p,step_r_car                     ; 489A  엘리베이터 안으로 들어간다
        ld a,(ix+ACT_TOP)                   ; 489D  머리 높이
        sub (iy+ELV_OFS)                    ; 48A0
        jp nc,step_r_blocked                ; 48A3  막힌다
        ld a,(ix+ACT_FLOOR)                 ; 48A6  층
        cp (iy+ELV_BOT)                     ; 48A9  다닐 수 있는 맨 아래층
        ret z                               ; 48AC  통로 맨 아래면 그냥 지나간다
        jp shaft_fall_r                     ; 48AD  빈 통로로 떨어진다

; 왼쪽: 같은 층
step_l_same:
        ld a,(iy+ELV_DBL)                   ; 48B0  2단 엘리베이터인지
        or a                                ; 48B3
        jp z,step_l_same1                   ; 48B4  왼쪽: 1단
        ld a,(ix+ACT_DX)                    ; 48B7  가로 속도
        or a                                ; 48BA
        jp z,step_l_blocked                 ; 48BB  막힌다
        ld a,(ix+ACT_FEET)                  ; 48BE  층 바닥에서 발까지의 높이
        sub (iy+ELV_OFS)                    ; 48C1  층 바닥에서 떨어진 높이
        ld l,a                              ; 48C4
        cp 04h                              ; 48C5
        jp p,step_l_car                     ; 48C7  왼쪽: 엘리베이터 안으로
        add a,30h                           ; 48CA
        ld l,a                              ; 48CC
        ld a,(ix+ACT_ELEV)                  ; 48CD  타고 있는 엘리베이터 번호 또는 문 번호
        or 80h                              ; 48D0
        ld (ix+ACT_ELEV),a                  ; 48D2
        ld a,(ix+ACT_TOP)                   ; 48D5  머리 높이
        sub (iy+ELV_OFS)                    ; 48D8
        jp nc,step_l_blocked                ; 48DB  막힌다
        ld a,l                              ; 48DE
        jp step_l_roof                      ; 48DF  왼쪽: 지붕으로

; 왼쪽: 1단
step_l_same1:
        ld a,(ix+ACT_FEET)                  ; 48E2  층 바닥에서 발까지의 높이
        sub (iy+ELV_OFS)                    ; 48E5  층 바닥에서 떨어진 높이
        ld l,a                              ; 48E8
        cp 04h                              ; 48E9
        jp p,step_l_car                     ; 48EB  왼쪽: 엘리베이터 안으로
        ld a,(ix+ACT_TOP)                   ; 48EE  머리 높이
        sub (iy+ELV_OFS)                    ; 48F1
        jp nc,step_l_blocked                ; 48F4  막힌다
        ld a,(ix+ACT_FLOOR)                 ; 48F7  층
        cp (iy+ELV_BOT)                     ; 48FA  다닐 수 있는 맨 아래층
        ret z                               ; 48FD
        jp shaft_fall_l                     ; 48FE  빈 통로로 떨어진다

; 엘리베이터가 위층: 2단이면 아래 칸을 탈 수 있다
step_r_above:
        ld a,(iy+ELV_DBL)                   ; 4901  2단 엘리베이터인지
        or a                                ; 4904
        jp z,step_r_empty                   ; 4905  빈 통로
        ld a,(ix+ACT_ELEV)                  ; 4908  타고 있는 엘리베이터 번호 또는 문 번호
        or 80h                              ; 490B
        ld (ix+ACT_ELEV),a                  ; 490D
        jp step_r_1below                    ; 4910  엘리베이터가 한 층 아래

; 빈 통로
step_r_empty:
        ld a,(iy+ELV_BOT)                   ; 4913  다닐 수 있는 맨 아래층
        cp (ix+ACT_FLOOR)                   ; 4916  층
        ret z                               ; 4919
        ld a,(ix+ACT_DX)                    ; 491A  가로 속도
        or a                                ; 491D
        jp z,step_r_blocked                 ; 491E  막힌다
        jp shaft_fall_r                     ; 4921  빈 통로로 떨어진다

; 왼쪽: 위층
step_l_above:
        ld a,(iy+ELV_DBL)                   ; 4924  2단 엘리베이터인지
        or a                                ; 4927
        jp z,step_l_empty                   ; 4928  왼쪽: 빈 통로
        ld a,(ix+ACT_ELEV)                  ; 492B  타고 있는 엘리베이터 번호 또는 문 번호
        or 80h                              ; 492E
        ld (ix+ACT_ELEV),a                  ; 4930
        jp step_l_1below                    ; 4933  왼쪽: 한 층 아래

; 왼쪽: 빈 통로
step_l_empty:
        ld a,(iy+ELV_BOT)                   ; 4936  다닐 수 있는 맨 아래층
        cp (ix+ACT_FLOOR)                   ; 4939  층
        ret z                               ; 493C
        ld a,(ix+ACT_DX)                    ; 493D  가로 속도
        or a                                ; 4940
        jp z,step_l_blocked                 ; 4941  막힌다
        jp shaft_fall_l                     ; 4944  빈 통로로 떨어진다

; 엘리베이터가 두 층 위
step_r_2above:
        ld a,(iy+ELV_DBL)                   ; 4947  2단 엘리베이터인지
        or a                                ; 494A
        jp z,step_r_empty                   ; 494B  빈 통로
        ld a,(ix+ACT_ELEV)                  ; 494E  타고 있는 엘리베이터 번호 또는 문 번호
        or 80h                              ; 4951
        ld (ix+ACT_ELEV),a                  ; 4953
        jp step_r_same1                     ; 4956  1단 엘리베이터

; 왼쪽: 두 층 위
step_l_2above:
        ld a,(iy+ELV_DBL)                   ; 4959  2단 엘리베이터인지
        or a                                ; 495C
        jp z,step_l_empty                   ; 495D  왼쪽: 빈 통로
        ld a,(ix+ACT_ELEV)                  ; 4960  타고 있는 엘리베이터 번호 또는 문 번호
        or 80h                              ; 4963
        ld (ix+ACT_ELEV),a                  ; 4965
        jp step_l_same1                     ; 4968  왼쪽: 1단

; 빈 통로로 떨어진다(왼쪽으로 가던 중)
shaft_fall_l:
        ld a,(ix+ACT_MOTION)                ; 496B  동작
        cp 07h                              ; 496E  발차기인가
        ret z                               ; 4970  발차기 중이면 건너뛸 수 있다
        ; 바로 떨어지지 않고, 8틱 동안 계속 밀어야 떨어진다(block_debounce)
        ld a,(ix+ACT_BLOCK)                 ; 4971  막힌 방향
        inc a                               ; 4974
        jp nz,step_l_blocked                ; 4975  막힌다
        ld a,(iy+ELV_XR)                    ; 4978  통로 오른쪽 x
        dec a                               ; 497B
        ld (ix+ACT_XR),a                    ; 497C  오른쪽 x
        sub 08h                             ; 497F
        ld (ix+ACT_XL),a                    ; 4981  왼쪽 x

; 추락을 시작한다
shaft_fall:
        ld (ix+ACT_ANIM),00h                ; 4984  동작 안의 시간
        ld (ix+ACT_LOC),03h                 ; 4988  있는 곳 = 통로로 추락
        ld (ix+ACT_DX),00h                  ; 498C  가로 속도
        ld a,(ix+ACT_ELEV)                  ; 4990  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 4993
        ld (ix+ACT_ELEV),a                  ; 4995
        ret                                 ; 4998

; 빈 통로로 떨어진다(오른쪽으로 가던 중)
shaft_fall_r:
        ld a,(ix+ACT_MOTION)                ; 4999  동작
        cp 07h                              ; 499C  발차기인가
        ret z                               ; 499E
        ld a,(ix+ACT_BLOCK)                 ; 499F  막힌 방향
        inc a                               ; 49A2
        jp nz,step_r_blocked                ; 49A3  막힌다
        ld a,(iy+ELV_XL)                    ; 49A6  통로 왼쪽 x
        inc a                               ; 49A9
        ld (ix+ACT_XL),a                    ; 49AA  왼쪽 x
        add a,08h                           ; 49AD
        ld (ix+ACT_XR),a                    ; 49AF  오른쪽 x
        jp shaft_fall                       ; 49B2  추락을 시작한다

;------------------------------------------------------------------------------
; 지붕에 타도 되는가(되면 자리올림 1)
;   쓰는 곳: step_r_roof, step_l_roof
may_ride_roof:
        ld a,(actor_no)                     ; 49B5  처리 중인 인물 번호
        or a                                ; 49B8
        jr z,L_49DD                         ; 49B9  주인공은 언제나
        ld a,(ix+ACT_AWARE)                 ; 49BB  주인공을 알아챘는지
        or a                                ; 49BE
        jr nz,L_49DD                        ; 49BF  주인공을 알아챈 적도
        ; 순찰 중인 적은 주인공이 탄 엘리베이터에는 타지 않고, 갈 방향도 따진다
        ld a,(player+ACT_LOC)               ; 49C1  주인공 있는 곳
        or a                                ; 49C4  층 바닥인가
        jr z,L_49D7                         ; 49C5
        cp 03h                              ; 49C7  통로로 추락인가
        jr nc,L_49D7                        ; 49C9
        ld a,(player+ACT_ELEV)              ; 49CB  주인공 타고 있는 엘리베이터 번호 또는 문 번호
        xor (ix+ACT_ELEV)                   ; 49CE  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 49D1
        jr nz,L_49D7                        ; 49D3
L_49D5:
        xor a                               ; 49D5
        ret                                 ; 49D6
L_49D7:
        ld a,(ix+ACT_RELY)                  ; 49D7  가려는 방향
        or a                                ; 49DA  위로인가
        jr z,L_49D5                         ; 49DB
L_49DD:
        scf                                 ; 49DD
        ret                                 ; 49DE

;------------------------------------------------------------------------------
; 엘리베이터 안에 타도 되는가(되면 자리올림 1)
;   쓰는 곳: step_r_car, step_l_car
may_ride_car:
        ld a,(actor_no)                     ; 49DF  처리 중인 인물 번호
        or a                                ; 49E2
        jp z,L_49DD                         ; 49E3
        ld a,(ix+ACT_AWARE)                 ; 49E6  주인공을 알아챘는지
        or a                                ; 49E9
        jp nz,L_49DD                        ; 49EA
        ; 순찰 중인 적은 2단 엘리베이터에서 갈 방향의 끝에 가까운 칸이면 타지 않는다
        ld a,(iy+ELV_DBL)                   ; 49ED  2단 엘리베이터인지
        or a                                ; 49F0
        jp z,L_49DD                         ; 49F1
        ld a,(ix+ACT_RELY)                  ; 49F4  가려는 방향
        or a                                ; 49F7  위로인가
        jr z,may_ride_car_up                ; 49F8  올라가려는 적
        ld a,(ix+ACT_FLOOR)                 ; 49FA  층
        sub (iy+ELV_BOT)                    ; 49FD  다닐 수 있는 맨 아래층
        cp 03h                              ; 4A00
        jp nc,L_49DD                        ; 4A02
        ld a,(ix+ACT_FLOOR)                 ; 4A05
        sub (iy+ELV_FLOOR)                  ; 4A08  현재 층
        jp z,L_49D5                         ; 4A0B
        dec a                               ; 4A0E
        jp z,L_49D5                         ; 4A0F
        jp L_49DD                           ; 4A12

; 올라가려는 적
may_ride_car_up:
        ld a,(iy+ELV_TOP)                   ; 4A15  다닐 수 있는 맨 위층
        sub (ix+ACT_FLOOR)                  ; 4A18  층
        cp 03h                              ; 4A1B
        jp nc,L_49DD                        ; 4A1D
        ld a,(ix+ACT_FLOOR)                 ; 4A20
        sub (iy+ELV_FLOOR)                  ; 4A23  현재 층
        jp z,L_49DD                         ; 4A26
        dec a                               ; 4A29
        jp z,L_49DD                         ; 4A2A
        jp L_49D5                           ; 4A2D

; 몸이 통로 한가운데 있다: 떨어지거나 엘리베이터에 부딪힌다
in_shaft:
        ld (ix+ACT_ELEV),d                  ; 4A30  타고 있는 엘리베이터 번호 또는 문 번호
        call my_elev                        ; 4A33  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        call shaft_hit_car                  ; 4A36  내려오는 엘리베이터에 머리를 맞았는지 본다
        ld a,(ix+ACT_FLOOR)                 ; 4A39  층
        cp (iy+ELV_BOT)                     ; 4A3C  다닐 수 있는 맨 아래층
        ret z                               ; 4A3F  통로 맨 아래면 괜찮다
        ld a,(ix+ACT_MOTION)                ; 4A40  동작
        cp 07h                              ; 4A43  발차기인가
        jr nz,in_shaft_die                  ; 4A45  쓰러진다
        ; 발차기 중이면 엘리베이터가 아래에 있고 아직 절반을 못 넘었을 때만 계속 난다
        ld a,(iy+ELV_FLOOR)                 ; 4A47  현재 층
        cp (ix+ACT_FLOOR)                   ; 4A4A
        ret nc                              ; 4A4D
        ld a,(iy+ELV_XL)                    ; 4A4E  통로 왼쪽 x
        add a,(iy+ELV_XR)                   ; 4A51  통로 오른쪽 x
        rr a                                ; 4A54
        cp (ix+ACT_XR)                      ; 4A56  오른쪽 x
        ret nc                              ; 4A59
        cp (ix+ACT_XL)                      ; 4A5A  왼쪽 x
        ret c                               ; 4A5D

; 쓰러진다(추락의 시작)
in_shaft_die:
        ld (ix+ACT_MOTION),05h              ; 4A5E  동작 = 쓰러짐
        ld (ix+ACT_ANIM),00h                ; 4A62  동작 안의 시간

;------------------------------------------------------------------------------
; 비명을 두 번 지르게 한다
;   쓰는 곳: shaft_hit_car
set_scream:
        ld a,(actor_no)                     ; 4A66  처리 중인 인물 번호
        or a                                ; 4A69
        jr z,L_4A72                         ; 4A6A
        ld a,02h                            ; 4A6C
        ld (fall_t),a                       ; 4A6E  비명 소리 재생 제한 시간
        ret                                 ; 4A71
L_4A72:
        ld a,02h                            ; 4A72
        ld (scream_t),a                     ; 4A74
        ret                                 ; 4A77

;------------------------------------------------------------------------------
; 내려오는 엘리베이터에 머리를 맞았는지 본다
;   쓰는 곳: in_shaft
shaft_hit_car:
        ld a,(ix+ACT_FLOOR)                 ; 4A78  층
        add a,(iy+ELV_DBL)                  ; 4A7B  2단 엘리베이터인지
        add a,(iy+ELV_DBL)                  ; 4A7E
        cp (iy+ELV_FLOOR)                   ; 4A81  현재 층
        ret nz                              ; 4A84
        ld a,(ix+ACT_TOP)                   ; 4A85  머리 높이
        sub (iy+ELV_OFS)                    ; 4A88  층 바닥에서 떨어진 높이
        ret c                               ; 4A8B
        ld (ix+ACT_MOTION),05h              ; 4A8C  동작 = 쓰러짐
        ld (ix+ACT_ANIM),00h                ; 4A90  동작 안의 시간
        call set_scream                     ; 4A94  비명을 두 번 지르게 한다
        ld a,(actor_no)                     ; 4A97  처리 중인 인물 번호
        or a                                ; 4A9A
        ret z                               ; 4A9B
        ld a,(player+ACT_LOC)               ; 4A9C  주인공 있는 곳
        dec a                               ; 4A9F
        ret nz                              ; 4AA0
        ld a,(player+ACT_ELEV)              ; 4AA1  주인공 타고 있는 엘리베이터 번호 또는 문 번호
        xor (ix+ACT_ELEV)                   ; 4AA4  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 4AA7
        call z,score_crush                  ; 4AA9  주인공이 몰던 엘리베이터면 점수
        ret                                 ; 4AAC

;------------------------------------------------------------------------------
; 이 층의 벽 표 주소를 HL 에(첫 바이트부터)
;   쓰는 곳: body_place, floor_collide
floor_walls:
        ld hl,wall_table0                   ; 4AAD  지하층의 벽 표
        ld a,(ix+ACT_FLOOR)                 ; 4AB0  층
        or a                                ; 4AB3
        ret z                               ; 4AB4
        add a,a                             ; 4AB5
        add a,a                             ; 4AB6
        ld l,a                              ; 4AB7
        ld h,00h                            ; 4AB8
        add hl,hl                           ; 4ABA
        add hl,hl                           ; 4ABB
        add hl,hl                           ; 4ABC
        ld de,tbl_walls                     ; 4ABD  층마다의 구역 표
        add hl,de                           ; 4AC0
        ret                                 ; 4AC1

;==============================================================================
; 에스컬레이터 타기
;==============================================================================

;------------------------------------------------------------------------------
; 에스컬레이터 입구에서 위나 아래를 누르면 탄다
;   에스컬레이터는 16~20층에 있다. 16층은 올라가기만, 20층은 내려가기만 된다.
;   쓰는 곳: floor_collide
escal_try:
        ld a,(ix+ACT_MOTION)                ; 4AC2  동작
        cp 03h                              ; 4AC5  뛰기인가
        ret nc                              ; 4AC7
        ld a,(ix+ACT_STAY)                  ; 4AC8  엘리베이터에 머물지 여부
        or a                                ; 4ACB
        ret z                               ; 4ACC  목적지가 있는 적은 타지 않는다
        ld hl,(actor_spr)                   ; 4ACD  처리 중인 인물의 스프라이트 주소
        ld a,(hl)                           ; 4AD0
        inc a                               ; 4AD1
        ret nz                              ; 4AD2  덮개 스프라이트를 이미 쓰고 있으면 못 탄다
        ld a,(ix+ACT_FLOOR)                 ; 4AD3  층
        cp 10h                              ; 4AD6
        jp z,escal_16f                      ; 4AD8  16층
        ret c                               ; 4ADB
        cp 11h                              ; 4ADC
        jp z,escal_17f                      ; 4ADE  17층
        cp 14h                              ; 4AE1
        jp z,escal_20f                      ; 4AE3  20층
        ret nc                              ; 4AE6
        call escal_up_r                     ; 4AE7  오른쪽 에스컬레이터 올라가기
        ret z                               ; 4AEA
        call escal_down_r                   ; 4AEB  오른쪽 에스컬레이터 내려가기
        ret z                               ; 4AEE
        call escal_up_l                     ; 4AEF  왼쪽 에스컬레이터 올라가기
        ret z                               ; 4AF2
        call escal_down_l                   ; 4AF3  왼쪽 에스컬레이터 내려가기
        ret                                 ; 4AF6

; 16층
escal_16f:
        call escal_up_r                     ; 4AF7  오른쪽 에스컬레이터 올라가기
        ret                                 ; 4AFA

; 17층
escal_17f:
        call escal_up_r                     ; 4AFB  오른쪽 에스컬레이터 올라가기
        ret z                               ; 4AFE
        call escal_down_r                   ; 4AFF  오른쪽 에스컬레이터 내려가기
        ret z                               ; 4B02
        call escal_up_l                     ; 4B03  왼쪽 에스컬레이터 올라가기
        ret                                 ; 4B06

; 20층
escal_20f:
        call escal_down_r                   ; 4B07  오른쪽 에스컬레이터 내려가기
        ret z                               ; 4B0A
        call escal_down_l                   ; 4B0B  왼쪽 에스컬레이터 내려가기
        ret                                 ; 4B0E

;------------------------------------------------------------------------------
; 오른쪽 에스컬레이터 올라가기(x = BFh~C6h, 위)
;   쓰는 곳: escal_try, escal_16f, escal_17f
escal_up_r:
        ld a,(ix+ACT_INPUT)                 ; 4B0F  조작 비트
        cpl                                 ; 4B12
        bit 3,a                             ; 4B13
        ret nz                              ; 4B15
        ld a,(ix+ACT_XL)                    ; 4B16  왼쪽 x
        cp 0bfh                             ; 4B19
        jp c,escal_not                      ; 4B1B  타지 않음
        cp 0c7h                             ; 4B1E
        jp nc,escal_not                     ; 4B20
        ld (ix+ACT_FACE),01h                ; 4B23  보는 쪽 = 오른쪽
        ld (ix+ACT_DX),01h                  ; 4B27  가로 속도

; 타기 시작한다
escal_begin:
        ld (ix+ACT_LOC),04h                 ; 4B2B  있는 곳 = 에스컬레이터
        xor a                               ; 4B2F
        ld (ix+ACT_VIS),a                   ; 4B30  보임 상태
        ld (ix+ACT_ANIM),a                  ; 4B33  동작 안의 시간
        ret                                 ; 4B36

; 타지 않음(NZ)
escal_not:
        ld a,01h                            ; 4B37
        or a                                ; 4B39
        ret                                 ; 4B3A

;------------------------------------------------------------------------------
; 오른쪽 에스컬레이터 내려가기(x = E4h~EBh, 아래)
;   쓰는 곳: escal_try, escal_17f, escal_20f
escal_down_r:
        ld a,(ix+ACT_INPUT)                 ; 4B3B  조작 비트
        cpl                                 ; 4B3E
        bit 2,a                             ; 4B3F
        ret nz                              ; 4B41
        ld a,(ix+ACT_XL)                    ; 4B42  왼쪽 x
        cp 0e4h                             ; 4B45
        jp c,escal_not                      ; 4B47  타지 않음
        cp 0ech                             ; 4B4A
        jp nc,escal_not                     ; 4B4C
        ld (ix+ACT_FACE),00h                ; 4B4F  보는 쪽 = 왼쪽
        ld (ix+ACT_DX),0ffh                 ; 4B53  가로 속도
        jr escal_begin                      ; 4B57  타기 시작한다

;------------------------------------------------------------------------------
; 왼쪽 에스컬레이터 올라가기(x = 2Ah~31h, 위)
;   쓰는 곳: escal_try, escal_17f
escal_up_l:
        ld a,(ix+ACT_INPUT)                 ; 4B59  조작 비트
        cpl                                 ; 4B5C
        bit 3,a                             ; 4B5D
        ret nz                              ; 4B5F
        ld a,(ix+ACT_XL)                    ; 4B60  왼쪽 x
        cp 2ah                              ; 4B63
        jp c,escal_not                      ; 4B65  타지 않음
        cp 32h                              ; 4B68
        jp nc,escal_not                     ; 4B6A
        ld (ix+ACT_FACE),00h                ; 4B6D  보는 쪽 = 왼쪽
        ld (ix+ACT_DX),01h                  ; 4B71  가로 속도
        jr escal_begin                      ; 4B75  타기 시작한다

;------------------------------------------------------------------------------
; 왼쪽 에스컬레이터 내려가기(x = 04h~0Bh, 아래)
;   쓰는 곳: escal_try, escal_20f
escal_down_l:
        ld a,(ix+ACT_INPUT)                 ; 4B77  조작 비트
        cpl                                 ; 4B7A
        bit 2,a                             ; 4B7B
        ret nz                              ; 4B7D
        ld a,(ix+ACT_XL)                    ; 4B7E  왼쪽 x
        cp 04h                              ; 4B81
        jp c,escal_not                      ; 4B83  타지 않음
        cp 0ch                              ; 4B86
        jp nc,escal_not                     ; 4B88
        ld (ix+ACT_FACE),01h                ; 4B8B  보는 쪽 = 오른쪽
        ld (ix+ACT_DX),0ffh                 ; 4B8F  가로 속도
        jr escal_begin                      ; 4B93  타기 시작한다

;==============================================================================
; 총알
;==============================================================================

;------------------------------------------------------------------------------
; 총알 일곱 개를 비운다
;   쓰는 곳: intro_enter, stage_vars_reset
bullets_init:
        ld b,07h                            ; 4B95
        ld de,0008h                         ; 4B97
        ld hl,bullets_state                 ; 4B9A  첫 총알의 상태
L_4B9D:
        ld (hl),0ffh                        ; 4B9D
        add hl,de                           ; 4B9F
        djnz L_4B9D                         ; 4BA0
        ld b,07h                            ; 4BA2
        ld de,0005h                         ; 4BA4
        ld hl,spr_bullet                    ; 4BA7  총알 스프라이트 일곱 칸
L_4BAA:
        ld (hl),0ffh                        ; 4BAA
        add hl,de                           ; 4BAC
        djnz L_4BAA                         ; 4BAD
        ld hl,bullet_timer                  ; 4BAF  총알 칸 일곱 개의 발사 불꽃 시간
        xor a                               ; 4BB2
        ld b,07h                            ; 4BB3
L_4BB5:
        ld (hl),a                           ; 4BB5
        inc hl                              ; 4BB6
        djnz L_4BB5                         ; 4BB7
        ret                                 ; 4BB9

;------------------------------------------------------------------------------
; 총알 일곱 개의 한 틱
;   0~2번이 주인공, 3~6번이 적 네 명의 총알이다.
;   쓰는 곳: stage_tick
bullets_update:
        ld ix,bullets                       ; 4BBA  총알 일곱 개
        ld hl,spr_bullet                    ; 4BBE  총알 스프라이트 일곱 칸
        ld (bullet_spr),hl                  ; 4BC1  처리 중인 총알의 스프라이트 주소
        xor a                               ; 4BC4
        ld (bullet_no),a                    ; 4BC5  처리 중인 총알 번호
L_4BC8:
        call bullet_step                    ; 4BC8  총알 하나의 한 틱
        ld de,0008h                         ; 4BCB
        add ix,de                           ; 4BCE
        ld hl,(bullet_spr)                  ; 4BD0
        ld de,0005h                         ; 4BD3
        add hl,de                           ; 4BD6
        ld (bullet_spr),hl                  ; 4BD7
        ld a,(bullet_no)                    ; 4BDA
        inc a                               ; 4BDD
        ld (bullet_no),a                    ; 4BDE
        cp 07h                              ; 4BE1
        jp nz,L_4BC8                        ; 4BE3
        ret                                 ; 4BE6

;------------------------------------------------------------------------------
; 총알 하나의 한 틱
;   상태가 겨누는 시간(bullet_timer)에 닿으면 발사된다. 실력이 좋은 적일수록 이 시간이 짧다.
;   쓰는 곳: bullets_update
bullet_step:
        ld a,(bullet_no)                    ; 4BE7  처리 중인 총알 번호
        ld hl,bullet_timer                  ; 4BEA  총알 칸 일곱 개의 발사 불꽃 시간
        ld e,a                              ; 4BED
        ld d,00h                            ; 4BEE
        add hl,de                           ; 4BF0
        ld c,(hl)                           ; 4BF1
        ld a,(ix+BUL_STATE)                 ; 4BF2  상태
        cp c                                ; 4BF5
        jp c,bullet_aim                     ; 4BF6  아직 겨누는 중
        jp z,bullet_fire                    ; 4BF9  지금 발사
        cp 0fbh                             ; 4BFC
        jp z,bullet_fly                     ; 4BFE  FB = 날아가는 중
        cp 0feh                             ; 4C01
        jp c,bullet_burst                   ; 4C03  FC, FD = 부딪혀 터지는 중
        jp z,bullet_gone                    ; 4C06  총알을 없앤다
        ret                                 ; 4C09

; 총구 위치를 따라다닌다
bullet_aim:
        inc (ix+BUL_STATE)                  ; 4C0A  상태
        call muzzle_place                   ; 4C0D  쏜 사람의 자세에 맞춰 총알의 시작 위치와 속도를 정한다
        ret                                 ; 4C10

;------------------------------------------------------------------------------
; 발사. [보호 장치 3] 여기서 롬 검사합을 16바이트씩 몰래 계산한다
;   총알이 한 발 나갈 때마다 16바이트. 0000h~7FF5h 를 다 훑으려면 2,048발이 필요하므로
;   롬을 고친 사람은 한참 뒤에야 이상을 알게 된다.
;   쓰는 곳: bullet_step
bullet_fire:
        ld (ix+BUL_STATE),0fbh              ; 4C11  상태
        call muzzle_place                   ; 4C15  쏜 사람의 자세에 맞춰 총알의 시작 위치와 속도를 정한다
        ld b,10h                            ; 4C18
L_4C1A:
        push bc                             ; 4C1A
        ld a,(chk3_sum)                     ; 4C1B  셋째 검사합의 누적값
        ld hl,(chk3_ptr)                    ; 4C1E  셋째 검사합의 읽는 위치
        xor l                               ; 4C21  누적값과 주소의 아래 바이트를 섞는다
        sub (hl)                            ; 4C22
        ld (chk3_sum),a                     ; 4C23
        inc hl                              ; 4C26
        ld (chk3_ptr),hl                    ; 4C27
        ld bc,800ah                         ; 4C2A  800Ah 를 더해 자리올림이 나면 7FF6h 에 닿은 것
        add hl,bc                           ; 4C2D
        jr nc,L_4C47                        ; 4C2E
        ld (chk3_ptr),hl                    ; 4C30  자리올림이 나면 HL = 0 이므로 처음으로 되돌아간다
        ld hl,chk3_sum                      ; 4C33
        ld a,(7ff8h)                        ; 4C36  정답 73h. 명령어 LD A,... 처럼 보이게 꾸며 둔 자료다
        nop                                 ; 4C39
        xor (hl)                            ; 4C3A
        ld (hl),a                           ; 4C3B
        jr z,L_4C47                         ; 4C3C
        ; 틀렸으면 82B1h + 44h = 82F5h 에 44h 를 쓴다. 스테이지 끝의 자동차 장면이 이 값을 본다
        ld hl,save_player_5e                ; 4C3E  저장 공간 안쪽 주소
        ld b,00h                            ; 4C41
        ld c,44h                            ; 4C43
        add hl,bc                           ; 4C45
        ld (hl),c                           ; 4C46
L_4C47:
        pop bc                              ; 4C47
        djnz L_4C1A                         ; 4C48
        ld hl,(bullet_spr)                  ; 4C4A  처리 중인 총알의 스프라이트 주소
        ld a,(hl)                           ; 4C4D
        inc a                               ; 4C4E
        ret z                               ; 4C4F  화면에 안 보이는 총알
        ld de,0003h                         ; 4C50
        add hl,de                           ; 4C53
        ld a,(hl)                           ; 4C54
        ; 총구 불꽃 그림으로 바꾼다
        and 0fbh                            ; 4C55
        ld (hl),a                           ; 4C57
        inc hl                              ; 4C58
        inc (hl)                            ; 4C59
        ld a,(ix+BUL_OWNER)                 ; 4C5A  쏜 사람 번호
        or a                                ; 4C5D
        jr nz,bullet_fire_enemy             ; 4C5E  적의 총알
        ; 주인공의 총구 불꽃 그림
        ld a,(hl)                           ; 4C60
        sub 73h                             ; 4C61
        sra a                               ; 4C63
        add a,70h                           ; 4C65
        ld (hl),a                           ; 4C67
        ld a,91h                            ; 4C68  주인공의 총소리
        call play_sound                     ; 4C6A  효과음 명령을 보낸다
        jr bullet_fire_hit                  ; 4C6D  쏘는 순간에도 맞았는지 본다

; 적의 총소리
bullet_fire_enemy:
        ld a,92h                            ; 4C6F
        call play_sound                     ; 4C71  효과음 명령을 보낸다

; 쏘는 순간에도 맞았는지 본다(바로 앞의 상대)
bullet_fire_hit:
        call bullet_collide                 ; 4C74  벽, 문, 전등, 사람 순서로 부딪힌 것을 찾아 가장 가까운 것 하나를 처리한다
        ret                                 ; 4C77

; 날아가는 총알
bullet_fly:
        ld hl,(bullet_spr)                  ; 4C78  처리 중인 총알의 스프라이트 주소
        ld (hl),04h                         ; 4C7B
        inc hl                              ; 4C7D
        ld a,(hl)                           ; 4C7E
        add a,(ix+BUL_DX)                   ; 4C7F  가로 속도
        ld (hl),a                           ; 4C82
        inc hl                              ; 4C83
        ld a,(scroll_delta)                 ; 4C84  이번 틱에 화면이 움직인 양
        neg                                 ; 4C87
        add a,(hl)                          ; 4C89
        ld (hl),a                           ; 4C8A
        inc hl                              ; 4C8B
        inc hl                              ; 4C8C
        ld (hl),78h                         ; 4C8D  날아가는 총알 그림
        ld a,(ix+BUL_X)                     ; 4C8F  x
        add a,(ix+BUL_DX)                   ; 4C92  가로 속도
        ld (ix+BUL_X),a                     ; 4C95
        call bullet_collide                 ; 4C98  벽, 문, 전등, 사람 순서로 부딪힌 것을 찾아 가장 가까운 것 하나를 처리한다
        ret                                 ; 4C9B

; 벽에 맞아 터지는 그림
bullet_burst:
        inc (ix+BUL_STATE)                  ; 4C9C  상태
        ld hl,(bullet_spr)                  ; 4C9F  처리 중인 총알의 스프라이트 주소
        inc hl                              ; 4CA2
        inc hl                              ; 4CA3
        ld a,(scroll_delta)                 ; 4CA4  이번 틱에 화면이 움직인 양
        neg                                 ; 4CA7
        add a,(hl)                          ; 4CA9
        ld (hl),a                           ; 4CAA
        inc hl                              ; 4CAB
        inc hl                              ; 4CAC
        ld (hl),79h                         ; 4CAD
        ret                                 ; 4CAF

; 총알을 없앤다
bullet_gone:
        inc (ix+BUL_STATE)                  ; 4CB0  상태
        ld hl,(bullet_spr)                  ; 4CB3  처리 중인 총알의 스프라이트 주소
        ld (hl),0ffh                        ; 4CB6
        ret                                 ; 4CB8

;------------------------------------------------------------------------------
; 벽, 문, 전등, 사람 순서로 부딪힌 것을 찾아 가장 가까운 것 하나를 처리한다
;   쓰는 곳: bullet_fire_hit, bullet_fly
bullet_collide:
        xor a                               ; 4CB9
        ld (bullet_hit),a                   ; 4CBA  총알이 무엇에 맞았는지
        ; 가장 먼 자리에서 시작해 더 가까운 것이 나올 때마다 바꾼다
        ld b,0ffh                           ; 4CBD
        ld a,(ix+BUL_DX)                    ; 4CBF  가로 속도
        or a                                ; 4CC2
        jp p,L_4CC8                         ; 4CC3
        ld b,00h                            ; 4CC6
L_4CC8:
        ld a,b                              ; 4CC8
        ld (bullet_x),a                     ; 4CC9  처리 중인 총알의 새 x
        call bullet_vs_wall                 ; 4CCC  총알과 벽, 엘리베이터의 충돌
        call bullet_vs_door                 ; 4CCF  열려 있는 문짝에 총알이 막히는지 본다
        ld a,(bullet_no)                    ; 4CD2  처리 중인 총알 번호
        cp 03h                              ; 4CD5  전등은 주인공의 총알만 떨어뜨릴 수 있다
        jp nc,L_4CDD                        ; 4CD7
        call bullet_vs_lamp                 ; 4CDA  총알이 천장 전등에 맞았는지 본다
L_4CDD:
        call bullet_vs_people               ; 4CDD  총알이 사람에게 맞았는지 본다
        ld a,(bullet_hit)                   ; 4CE0  총알이 무엇에 맞았는지
        or a                                ; 4CE3
        ret z                               ; 4CE4
        ld hl,(bullet_spr)                  ; 4CE5  처리 중인 총알의 스프라이트 주소
        ld de,0004h                         ; 4CE8
        add hl,de                           ; 4CEB
        ld (hl),79h                         ; 4CEC  터지는 그림
        dec a                               ; 4CEE  1 = 사람
        jp z,bullet_hit_person              ; 4CEF  사람이 맞았다
        sub 02h                             ; 4CF2  3 = 전등
        jp z,bullet_hit_lamp                ; 4CF4  전등이 맞았다: 떨어지기 시작한다
        jp bullet_hit_wall                  ; 4CF7  벽에 맞는 소리

; 사람이 맞았다
bullet_hit_person:
        ld iy,(bullet_target)               ; 4CFA  총알에 맞은 상대의 구조체 주소
        ld a,(iy+ACT_MOTION)                ; 4CFE  동작
        cp 07h                              ; 4D01  발차기인가
        jr z,L_4D0A                         ; 4D03
        cp 05h                              ; 4D05  쓰러짐인가
        jp nc,bullet_stop                   ; 4D07  이미 쓰러지는 중
L_4D0A:
        ld a,(iy+ACT_LOC)                   ; 4D0A  있는 곳
        cp 03h                              ; 4D0D  통로로 추락인가
        jp nc,bullet_stop                   ; 4D0F  추락 중이거나 에스컬레이터, 문 안
        ld (iy+ACT_ANIM),00h                ; 4D12  동작 안의 시간
        ld (iy+ACT_MOTION),05h              ; 4D16  동작 = 쓰러짐
        ld a,(ix+BUL_OWNER)                 ; 4D1A  0 이면 주인공이 쏜 총알
        or a                                ; 4D1D
        jr z,bullet_kill_enemy              ; 4D1E  적이 맞았다
        ld a,0c4h                           ; 4D20  주인공이 맞는 소리
        call play_sound                     ; 4D22  효과음 명령을 보낸다
        jp bullet_stop                      ; 4D25

; 적이 맞았다
bullet_kill_enemy:
        ld a,3ah                            ; 4D28  적이 맞는 소리
        call play_sound                     ; 4D2A  효과음 명령을 보낸다
        call score_shot                     ; 4D2D  총으로 맞힌 점수
        jp bullet_stop                      ; 4D30  맞은 자리에서 멈추고 터지는 그림으로 바꾼다

; 전등이 맞았다: 떨어지기 시작한다
bullet_hit_lamp:
        ld iy,(bullet_target)               ; 4D33  총알에 맞은 상대의 구조체 주소
        ld a,(ix+BUL_FLOOR)                 ; 4D37  전등의 층
        ld (iy+0),a                         ; 4D3A
        ld (iy+2),00h                       ; 4D3D  상태 0 = 떨어지기 시작
        ld b,48h                            ; 4D41  왼쪽 전등
        ld a,(ix+BUL_X)                     ; 4D43  x
        cp 80h                              ; 4D46
        jp c,L_4D4D                         ; 4D48
        ld b,0a8h                           ; 4D4B  오른쪽 전등
L_4D4D:
        ld (iy+3),b                         ; 4D4D
        jp bullet_stop                      ; 4D50  맞은 자리에서 멈추고 터지는 그림으로 바꾼다

; 벽에 맞는 소리
bullet_hit_wall:
        ld a,93h                            ; 4D53
        call play_sound                     ; 4D55  효과음 명령을 보낸다

; 맞은 자리에서 멈추고 터지는 그림으로 바꾼다
bullet_stop:
        ld (ix+BUL_STATE),0fch              ; 4D58  상태
        ld a,(bullet_x)                     ; 4D5C  처리 중인 총알의 새 x
        ld b,(ix+BUL_X)                     ; 4D5F  x
        ld (ix+BUL_X),a                     ; 4D62
        sub b                               ; 4D65
        sub (ix+BUL_DX)                     ; 4D66  가로 속도
        ld hl,(bullet_spr)                  ; 4D69  처리 중인 총알의 스프라이트 주소
        inc hl                              ; 4D6C
        add a,(hl)                          ; 4D6D
        ld (hl),a                           ; 4D6E
        ret                                 ; 4D6F

;==============================================================================
; 옥상 침투 장면
;==============================================================================

;------------------------------------------------------------------------------
; 옆 건물에서 쏜 줄을 타고 옥상에 내리는 첫 장면
;   쓰는 곳: play_turn
intro_scene:
        xor a                               ; 4D70
        ld (tick_wait),a                    ; 4D71  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ld a,1fh                            ; 4D74
        ld (start_floor),a                  ; 4D76  시작하거나 되살아날 층
        call intro_init                     ; 4D79  옥상 장면의 화면을 만든다
        xor a                               ; 4D7C
        ld (intro_cnt),a                    ; 4D7D  옥상 침투 장면의 단계 시간
        ld (intro_erase),a                  ; 4D80  옥상 침투 장면에서 줄을 지우는 단계

; 20번 기다린다
intro_wait:
        call wait_tick                      ; 4D83  다음 틱까지 기다린다
        ld hl,intro_cnt                     ; 4D86  옥상 침투 장면의 단계 시간
        inc (hl)                            ; 4D89
        ld a,(hl)                           ; 4D8A
        cp 14h                              ; 4D8B
        jp c,intro_wait                     ; 4D8D
        ld a,0c2h                           ; 4D90  줄이 날아오는 소리
        ld (SND_CMD),a                      ; 4D92  사운드 CPU 에 보내는 명령
        xor a                               ; 4D95
        ld (intro_cnt),a                    ; 4D96

; 느슨한 줄이 한 칸씩 날아온다(13칸)
intro_rope1:
        call intro_rope_loose               ; 4D99  느슨한 줄 타일 두 개의 자리와 번호를 정한다
        call wait_tick                      ; 4D9C  다음 틱까지 기다린다
        ld hl,intro_cnt                     ; 4D9F  옥상 침투 장면의 단계 시간
        inc (hl)                            ; 4DA2
        ld a,(hl)                           ; 4DA3
        cp 0dh                              ; 4DA4
        jp c,intro_rope1                    ; 4DA6
        xor a                               ; 4DA9
        ld (intro_cnt),a                    ; 4DAA

; 줄이 팽팽해진다(7칸)
intro_rope2:
        call intro_rope_tight               ; 4DAD  팽팽한 줄 타일
        call wait_tick                      ; 4DB0  다음 틱까지 기다린다
        ld hl,intro_cnt                     ; 4DB3  옥상 침투 장면의 단계 시간
        inc (hl)                            ; 4DB6
        ld a,(hl)                           ; 4DB7
        cp 07h                              ; 4DB8
        jp c,intro_rope2                    ; 4DBA
        xor a                               ; 4DBD
        ld (intro_cnt),a                    ; 4DBE

; 주인공이 줄을 타고 들어온다(18칸)
intro_slide1:
        call intro_spr_enter                ; 4DC1  화면 왼쪽 위에서 들어오는 주인공 스프라이트
        call wait_tick                      ; 4DC4  다음 틱까지 기다린다
        ld hl,intro_cnt                     ; 4DC7  옥상 침투 장면의 단계 시간
        inc (hl)                            ; 4DCA
        ld a,(hl)                           ; 4DCB
        cp 12h                              ; 4DCC
        jp c,intro_slide1                   ; 4DCE
        xor a                               ; 4DD1
        ld (intro_cnt),a                    ; 4DD2

; 계속 미끄러진다(16칸)
intro_slide2:
        call intro_spr_slide                ; 4DD5  1화소씩 비스듬히 미끄러진다
        call wait_tick                      ; 4DD8  다음 틱까지 기다린다
        ld hl,intro_cnt                     ; 4DDB  옥상 침투 장면의 단계 시간
        inc (hl)                            ; 4DDE
        ld a,(hl)                           ; 4DDF
        cp 10h                              ; 4DE0
        jp c,intro_slide2                   ; 4DE2
        xor a                               ; 4DE5
        ld (intro_cnt),a                    ; 4DE6

; 줄에서 뛰어내린다(9칸)
intro_jump:
        call intro_spr_jump                 ; 4DE9  뛰어내리는 그림 아홉 칸
        call wait_tick                      ; 4DEC  다음 틱까지 기다린다
        ld hl,intro_cnt                     ; 4DEF  옥상 침투 장면의 단계 시간
        inc (hl)                            ; 4DF2
        ld a,(hl)                           ; 4DF3
        cp 09h                              ; 4DF4
        jp c,intro_jump                     ; 4DF6
        xor a                               ; 4DF9
        ld (intro_cnt),a                    ; 4DFA

; 착지하고 둘러본다(26칸). 그동안 줄을 지운다
intro_land:
        call intro_spr_land                 ; 4DFD  착지한 뒤 자리에서 둘러보는 그림
        call wait_tick                      ; 4E00  다음 틱까지 기다린다
        ld hl,intro_cnt                     ; 4E03  옥상 침투 장면의 단계 시간
        inc (hl)                            ; 4E06
        ld a,(hl)                           ; 4E07
        cp 1ah                              ; 4E08
        jp c,intro_land                     ; 4E0A
        call bgm_start                      ; 4E0D  라운드에 맞는 배경음악을 튼다
        call intro_enter                    ; 4E10  엘리베이터가 올 때까지의 짧은 자동 조작
        ret                                 ; 4E13

;------------------------------------------------------------------------------
; 엘리베이터가 올 때까지의 짧은 자동 조작
;   쓰는 곳: intro_land
intro_enter:
        ld a,05h                            ; 4E14
        ld (screen_mode),a                  ; 4E16  화면 상태 번호
        call enemies_init                   ; 4E19  적 네 명과 스프라이트를 비운다
        call lamp_reset                     ; 4E1C  떨어지는 전등을 없애고 불을 켠다
        call doors_init                     ; 4E1F  열린 문 두 개와 그 스프라이트를 비운다
        call car_reset                      ; 4E22  도주 차 연출을 처음 상태로
        call bullets_init                   ; 4E25  총알 일곱 개를 비운다
        call player_init                    ; 4E28  주인공을 시작 층에 세운다
        xor a                               ; 4E2B
        ld (intro_cnt),a                    ; 4E2C  옥상 침투 장면의 단계 시간
        ei                                  ; 4E2F
L_4E30:
        ld hl,intro_cnt                     ; 4E30
        ld a,(hl)                           ; 4E33
        inc (hl)                            ; 4E34
        cp 08h                              ; 4E35
        jr nc,intro_wait_elev               ; 4E37  8틱 동안
        ld a,02h                            ; 4E39  오른쪽으로 걷는다
        ld (player+ACT_INPUT),a             ; 4E3B  주인공 조작 비트
        jr intro_tick                       ; 4E3E  자동 조작 중의 한 틱

; 옥상의 엘리베이터를 기다린다
intro_wait_elev:
        xor a                               ; 4E40
        ld (player+ACT_INPUT),a             ; 4E41  주인공 조작 비트
        ld a,(elev10_floor)                 ; 4E44  열한째 엘리베이터의 층
        cp 1eh                              ; 4E47  30층에 왔는가
        jr nz,intro_call_elev               ; 4E49  아래 버튼을 대신 눌러 내려 보낸다
        ld a,(elev10)                       ; 4E4B  열한째 엘리베이터
        or a                                ; 4E4E
        jr nz,intro_tick                    ; 4E4F  자동 조작 중의 한 틱
        ret                                 ; 4E51  바닥이 딱 맞으면 게임 시작

; 아래 버튼을 대신 눌러 내려 보낸다
intro_call_elev:
        ld a,04h                            ; 4E52
        ld (player+ACT_INPUT),a             ; 4E54  주인공 조작 비트

; 자동 조작 중의 한 틱
intro_tick:
        call scroll_update                  ; 4E57  주인공을 따라 화면을 위아래로 움직인다
        call elevators_update               ; 4E5A  엘리베이터 11대를 움직이고 그린다
        call doors_update                   ; 4E5D  열린 문 두 개를 진행시키고, 고칠 타일 목록을 만든다
        call player_update                  ; 4E60  주인공의 한 틱
        call car_update                     ; 4E63  지하의 도주 차를 움직인다
        call spr_sort                       ; 4E66  스프라이트 24칸을 우선순위 순서로 늘어놓는다
        call wait_tick                      ; 4E69  다음 틱까지 기다린다
        jp L_4E30                           ; 4E6C

;------------------------------------------------------------------------------
; 옥상 장면의 화면을 만든다
;   쓰는 곳: intro_scene
intro_init:
        ld hl,intro_spr                     ; 4E6F  옥상 침투 장면의 스프라이트
        ld b,08h                            ; 4E72
L_4E74:
        ld (hl),00h                         ; 4E74
        inc hl                              ; 4E76
        djnz L_4E74                         ; 4E77
        ld hl,rope_tile2                    ; 4E79  새로 그릴 줄 타일 2 의 번호
        ld (rope_vram1),hl                  ; 4E7C  새로 그릴 줄 타일 1 의 화면 주소
        ld (rope_vram2),hl                  ; 4E7F  새로 그릴 줄 타일 2 의 화면 주소
        call flip_set                       ; 4E82  화면을 뒤집을지 정한다
        xor a                               ; 4E85
        ld (gfx_set),a                      ; 4E86  현재 불러온 그림 묶음
        call screen_setup                   ; 4E89  화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
        ld a,04h                            ; 4E8C
        ld (screen_mode),a                  ; 4E8E  화면 상태 번호
        call stage_vars                     ; 4E91  스테이지마다 새로 정하는 값
        call status_bar                     ; 4E94  화면 아래의 벽돌 땅을 그린다
        call stage_init                     ; 4E97  전등, 문, 지하 통로, 스크롤을 새로 정한다
        call elev_init                      ; 4E9A  엘리베이터를 처음 상태로 만든다
        call lives_show                     ; 4E9D  남은 목숨을 그림으로 찍는다
        call score_line                     ; 4EA0  점수 줄 26글자를 화면에 옮긴다
        ld a,05h                            ; 4EA3  한 칸 = 화면 주사 5번
        ld (frames_per_tick),a              ; 4EA5  게임 한 틱에 쓰는 화면 주사 횟수
        call tick_restart                   ; 4EA8  한 틱의 남은 시간을 새로 센다
        ret                                 ; 4EAB

;------------------------------------------------------------------------------
; 느슨한 줄 타일 두 개의 자리와 번호를 정한다
;   쓰는 곳: intro_rope1
intro_rope_loose:
        ld a,(intro_cnt)                    ; 4EAC  옥상 침투 장면의 단계 시간
        ld b,a                              ; 4EAF
        ; 두 칸 갈 때마다 한 줄씩 내려간다
        and 0feh                            ; 4EB0
        add a,a                             ; 4EB2
        add a,a                             ; 4EB3
        add a,a                             ; 4EB4
        add a,a                             ; 4EB5
        add a,b                             ; 4EB6
        ld e,a                              ; 4EB7
        ld d,00h                            ; 4EB8
        ld hl,VRAM_MAP+0c0h                 ; 4EBA  타일맵2(건물) 6행 0열
        add hl,de                           ; 4EBD
        ld (rope_vram1),hl                  ; 4EBE  새로 그릴 줄 타일 1 의 화면 주소
        ld de,98feh                         ; 4EC1
        inc hl                              ; 4EC4
        bit 0,b                             ; 4EC5
        jp z,L_4ED1                         ; 4EC7
        ld bc,0020h                         ; 4ECA
        add hl,bc                           ; 4ECD
        ld de,99fdh                         ; 4ECE
L_4ED1:
        ld a,(intro_cnt)                    ; 4ED1  옥상 침투 장면의 단계 시간
        cp 0ch                              ; 4ED4
        jp nz,L_4EDB                        ; 4ED6
        ld e,9ch                            ; 4ED9  줄 끝의 갈고리
L_4EDB:
        ld (rope_vram2),hl                  ; 4EDB  새로 그릴 줄 타일 2 의 화면 주소
        ld a,d                              ; 4EDE
        ld (rope_tile1),a                   ; 4EDF  새로 그릴 줄 타일 1 의 번호
        ld a,e                              ; 4EE2
        ld (rope_tile2),a                   ; 4EE3  새로 그릴 줄 타일 2 의 번호
        ret                                 ; 4EE6

;------------------------------------------------------------------------------
; 팽팽한 줄 타일(대각선)
;   쓰는 곳: intro_rope2
intro_rope_tight:
        ld a,(intro_cnt)                    ; 4EE7  옥상 침투 장면의 단계 시간
        ld b,a                              ; 4EEA
        add a,a                             ; 4EEB
        add a,a                             ; 4EEC
        add a,a                             ; 4EED
        add a,a                             ; 4EEE
        add a,a                             ; 4EEF
        add a,b                             ; 4EF0
        add a,b                             ; 4EF1
        ld e,a                              ; 4EF2
        ld d,00h                            ; 4EF3
        ld hl,VRAM_MAP+0c0h                 ; 4EF5  타일맵2(건물) 6행 0열
        add hl,de                           ; 4EF8
        ld (rope_vram1),hl                  ; 4EF9  새로 그릴 줄 타일 1 의 화면 주소
        inc hl                              ; 4EFC
        ld (rope_vram2),hl                  ; 4EFD  새로 그릴 줄 타일 2 의 화면 주소
        ld a,9ah                            ; 4F00
        ld (rope_tile1),a                   ; 4F02  새로 그릴 줄 타일 1 의 번호
        inc a                               ; 4F05
        ld (rope_tile2),a                   ; 4F06  새로 그릴 줄 타일 2 의 번호
        ld a,b                              ; 4F09
        cp 06h                              ; 4F0A
        ret c                               ; 4F0C
        ld a,9ch                            ; 4F0D
        ld (rope_tile2),a                   ; 4F0F
        ret                                 ; 4F12

;------------------------------------------------------------------------------
; 화면 왼쪽 위에서 들어오는 주인공 스프라이트
;   쓰는 곳: intro_slide1
intro_spr_enter:
        ld a,(intro_cnt)                    ; 4F13  옥상 침투 장면의 단계 시간
        add a,a                             ; 4F16
        ld b,a                              ; 4F17
        add a,a                             ; 4F18
        add a,0f0h                          ; 4F19
        ld c,a                              ; 4F1B
        ld a,0c8h                           ; 4F1C
        sub b                               ; 4F1E
        ld b,a                              ; 4F1F
        ld hl,intro_spr                     ; 4F20  옥상 침투 장면의 스프라이트
        ld (hl),0f0h                        ; 4F23
        inc hl                              ; 4F25
        ld (hl),b                           ; 4F26
        inc hl                              ; 4F27
        ld (hl),04h                         ; 4F28
        inc hl                              ; 4F2A
        ld (hl),02h                         ; 4F2B
        inc hl                              ; 4F2D
        ld (hl),c                           ; 4F2E
        inc hl                              ; 4F2F
        ld (hl),b                           ; 4F30
        inc hl                              ; 4F31
        ld (hl),00h                         ; 4F32
        inc hl                              ; 4F34
        ld (hl),4dh                         ; 4F35
        ld hl,intro_spr                     ; 4F37  옥상 침투 장면의 스프라이트
        call intro_flip_x                   ; 4F3A  스프라이트 x 를 화면 방향에 맞춘다
        ld hl,intro_spr2                    ; 4F3D  옥상 침투 장면의 둘째 스프라이트

;------------------------------------------------------------------------------
; 스프라이트 x 를 화면 방향에 맞춘다
;   쓰는 곳: intro_spr_enter, intro_spr_jump, intro_spr_land
intro_flip_x:
        ld a,(flip)                         ; 4F40  화면 뒤집기 상태
        or a                                ; 4F43
        jp nz,L_4F4A                        ; 4F44
        inc (hl)                            ; 4F47
        inc (hl)                            ; 4F48
        ret                                 ; 4F49
L_4F4A:
        dec (hl)                            ; 4F4A
        inc hl                              ; 4F4B
        dec (hl)                            ; 4F4C
        dec (hl)                            ; 4F4D
        ret                                 ; 4F4E

;------------------------------------------------------------------------------
; 1화소씩 비스듬히 미끄러진다. 두 그림을 번갈아 쓴다
;   쓰는 곳: intro_slide2
intro_spr_slide:
        ld hl,intro_spr2                    ; 4F4F  옥상 침투 장면의 둘째 스프라이트
        inc (hl)                            ; 4F52
        inc (hl)                            ; 4F53
        inc hl                              ; 4F54
        dec (hl)                            ; 4F55
        inc hl                              ; 4F56
        inc hl                              ; 4F57
        ld a,99h                            ; 4F58
        sub (hl)                            ; 4F5A
        ld (hl),a                           ; 4F5B
        ret                                 ; 4F5C

;------------------------------------------------------------------------------
; 뛰어내리는 그림 아홉 칸
;   쓰는 곳: intro_jump
intro_spr_jump:
        ld a,(intro_cnt)                    ; 4F5D  옥상 침투 장면의 단계 시간
        add a,a                             ; 4F60
        add a,a                             ; 4F61
        add a,a                             ; 4F62
        ld e,a                              ; 4F63
        ld d,00h                            ; 4F64
        ld hl,tbl_intro_jump                ; 4F66  뛰어내리는 그림
        add hl,de                           ; 4F69
        ld de,intro_spr                     ; 4F6A  옥상 침투 장면의 스프라이트
        ld bc,0008h                         ; 4F6D
        ldir                                ; 4F70
        ld hl,intro_spr                     ; 4F72
        call intro_flip_x                   ; 4F75  스프라이트 x 를 화면 방향에 맞춘다
        ld hl,intro_spr2                    ; 4F78  옥상 침투 장면의 둘째 스프라이트
        call intro_flip_x                   ; 4F7B
        ret                                 ; 4F7E

;------------------------------------------------------------------------------
; 뛰어내리는 그림. 한 칸은 스프라이트 두 개(x, y, 속성, 그림)
tbl_intro_jump:
        db 53h,94h,01h,44h,00h,00h,00h,00h  ; 4F7F
        db 54h,93h,01h,44h,00h,00h,00h,00h  ; 4F87
        db 55h,91h,01h,44h,00h,00h,00h,00h  ; 4F8F
        db 56h,8eh,01h,44h,00h,00h,00h,00h  ; 4F97
        db 57h,86h,01h,43h,57h,96h,01h,4eh  ; 4F9F
        db 59h,81h,01h,43h,59h,91h,01h,4eh  ; 4FA7
        db 5ah,7bh,01h,43h,5ah,8bh,01h,4eh  ; 4FAF
        db 5bh,6eh,01h,43h,5bh,7eh,01h,4eh  ; 4FB7
        db 60h,6eh,01h,42h,00h,00h,00h,00h  ; 4FBF

;------------------------------------------------------------------------------
; 착지한 뒤 자리에서 둘러보는 그림
;   쓰는 곳: intro_land
intro_spr_land:
        ld a,(intro_cnt)                    ; 4FC7  옥상 침투 장면의 단계 시간
        ld (intro_erase),a                  ; 4FCA  옥상 침투 장면에서 줄을 지우는 단계
        and 0f8h                            ; 4FCD
        ld e,a                              ; 4FCF
        ld d,00h                            ; 4FD0
        ld hl,tbl_intro_land                ; 4FD2  착지한 뒤의 그림 네 칸
        add hl,de                           ; 4FD5
        ld de,intro_spr                     ; 4FD6  옥상 침투 장면의 스프라이트
        ld bc,0008h                         ; 4FD9
        ldir                                ; 4FDC
        ld hl,intro_spr                     ; 4FDE
        call intro_flip_x                   ; 4FE1  스프라이트 x 를 화면 방향에 맞춘다
        ld hl,intro_spr2                    ; 4FE4  옥상 침투 장면의 둘째 스프라이트
        call intro_flip_x                   ; 4FE7
        ret                                 ; 4FEA

;------------------------------------------------------------------------------
; 착지한 뒤의 그림 네 칸
tbl_intro_land:
        db 60h,6eh,01h,42h,00h,00h,00h,00h  ; 4FEB
        db 5ch,6eh,00h,42h,00h,00h,00h,00h  ; 4FF3
        db 60h,6eh,01h,42h,00h,00h,00h,00h  ; 4FFB
        db 5ch,6eh,01h,41h,5dh,7eh,01h,4eh  ; 5003

;------------------------------------------------------------------------------
; 화면 주사 때 스프라이트와 줄 타일을 찍는다
;   쓰는 곳: vbl_mode4
intro_vbl:
        ld hl,intro_spr                     ; 500B  옥상 침투 장면의 스프라이트
        ld de,SPRRAM                        ; 500E  스프라이트 램
        ld bc,0008h                         ; 5011
        ldir                                ; 5014
        ld a,(intro_erase)                  ; 5016  옥상 침투 장면에서 줄을 지우는 단계
        or a                                ; 5019
        jp z,intro_vbl_rope                 ; 501A  줄 타일 두 개를 찍는다
        dec a                               ; 501D
        jp z,intro_vbl_erase1               ; 501E  줄을 지운다
        dec a                               ; 5021
        jp z,intro_vbl_erase2               ; 5022
        ret                                 ; 5025

; 줄 타일 두 개를 찍는다
intro_vbl_rope:
        ld hl,(rope_vram1)                  ; 5026  새로 그릴 줄 타일 1 의 화면 주소
        ld a,(rope_tile1)                   ; 5029  새로 그릴 줄 타일 1 의 번호
        ld (hl),a                           ; 502C
        ld hl,(rope_vram2)                  ; 502D  새로 그릴 줄 타일 2 의 화면 주소
        ld a,(rope_tile2)                   ; 5030  새로 그릴 줄 타일 2 의 번호
        ld (hl),a                           ; 5033
        ret                                 ; 5034

; 줄을 지운다(대각선 첫 줄)
intro_vbl_erase1:
        ld hl,VRAM_MAP+0c0h                 ; 5035  타일맵2(건물) 6행 0열
        ld de,0022h                         ; 5038
        ld b,07h                            ; 503B

;------------------------------------------------------------------------------
; 대각선으로 내려가며 옥상 하늘 타일을 놓는다
;   쓰는 곳: intro_vbl_erase2
intro_erase_loop:
        ld (hl),40h                         ; 503D
        add hl,de                           ; 503F
        djnz intro_erase_loop               ; 5040
        ret                                 ; 5042

; 줄을 지운다(대각선 둘째 줄)
intro_vbl_erase2:
        ld hl,VRAM_MAP+0c1h                 ; 5043  타일맵2(건물) 6행 1열
        ld de,0022h                         ; 5046
        ld b,06h                            ; 5049
        call intro_erase_loop               ; 504B  대각선으로 내려가며 옥상 하늘 타일을 놓는다
        ld a,41h                            ; 504E
        ld (VRAM_MAP+18dh),a                ; 5050  타일맵2(건물) 12행 13열
        ret                                 ; 5053

;==============================================================================
; 총구의 위치
;==============================================================================

;------------------------------------------------------------------------------
; 쏜 사람의 자세에 맞춰 총알의 시작 위치와 속도를 정한다
;   쓰는 곳: bullet_aim, bullet_fire
muzzle_place:
        push ix                             ; 5054
        ld e,(ix+BUL_OWNLO)                 ; 5056  쏜 사람 주소
        ld d,(ix+BUL_OWNHI)                 ; 5059
        push de                             ; 505C
        pop ix                              ; 505D
        ld a,(ix+ACT_MOTION)                ; 505F  동작
        cp 07h                              ; 5062  발차기인가
        jr z,L_506B                         ; 5064  발차기 중에는 쏠 수 있다
        cp 05h                              ; 5066  쓰러짐인가
        jp nc,muzzle_cancel                 ; 5068  쓰러졌으면 취소
L_506B:
        ld a,(ix+ACT_LOC)                   ; 506B  있는 곳
        cp 03h                              ; 506E  통로로 추락인가
        jp z,muzzle_cancel                  ; 5070
        call actor_abs_pos                  ; 5073  엘리베이터에 탄 사람까지 따져서 층과 높이를 구한다
        call muzzle_offset                  ; 5076  그림 번호와 보는 쪽으로 총구의 위치 차이를 표에서 꺼낸다
        pop ix                              ; 5079
        ld (ix+BUL_FLOOR),b                 ; 507B  층
        ld (ix+BUL_HEIGHT),c                ; 507E  높이
        ld (ix+BUL_X),d                     ; 5081  x
        ld b,e                              ; 5084
        ld a,(ix+BUL_OWNER)                 ; 5085  쏜 사람 번호
        or a                                ; 5088
        jp z,L_5099                         ; 5089  주인공의 총알은 늘 8화소
        ; 적의 총알은 bullet_speed
        ld a,(bullet_speed)                 ; 508C  적 총알의 속도
        ld b,a                              ; 508F
        neg                                 ; 5090
        ld c,a                              ; 5092
        ld a,e                              ; 5093
        or a                                ; 5094
        jp p,L_5099                         ; 5095
        ld b,c                              ; 5098
L_5099:
        ld (ix+BUL_DX),b                    ; 5099  가로 속도
        call muzzle_sprite                  ; 509C  총구 불꽃 스프라이트를 놓는다
        ret                                 ; 509F

; 쏜 사람이 쓰러지거나 떨어지면 총알을 취소한다
muzzle_cancel:
        pop ix                              ; 50A0
        ld (ix+BUL_STATE),0ffh              ; 50A2  상태
        ld hl,(bullet_spr)                  ; 50A6  처리 중인 총알의 스프라이트 주소
        ld (hl),0ffh                        ; 50A9
        ret                                 ; 50AB

;------------------------------------------------------------------------------
; 그림 번호와 보는 쪽으로 총구의 위치 차이를 표에서 꺼낸다
;   쓰는 곳: muzzle_place
muzzle_offset:
        ld hl,tbl_muzzle                    ; 50AC  총구 표
        ld a,(ix+ACT_FRAME)                 ; 50AF  그림 번호
        cp 07h                              ; 50B2  그림 3~6 은 없으므로 당겨서 찾는다
        jr c,L_50B8                         ; 50B4
        sub 03h                             ; 50B6
L_50B8:
        add a,a                             ; 50B8
        add a,(ix+ACT_FACE)                 ; 50B9  보는 쪽
        add a,a                             ; 50BC
        add a,a                             ; 50BD
        ld e,a                              ; 50BE
        ld d,00h                            ; 50BF
        add hl,de                           ; 50C1
        ld a,(hl)                           ; 50C2
        inc hl                              ; 50C3
        add a,c                             ; 50C4
        cp 30h                              ; 50C5  한 층 높이를 넘으면 위층으로
        jp c,L_50CD                         ; 50C7
        sub 30h                             ; 50CA
        inc b                               ; 50CC
L_50CD:
        ld c,a                              ; 50CD
        ld a,(hl)                           ; 50CE
        inc hl                              ; 50CF
        add a,(ix+ACT_XL)                   ; 50D0  왼쪽 x
        ld d,a                              ; 50D3
        ld e,(hl)                           ; 50D4
        inc hl                              ; 50D5
        ld h,(hl)                           ; 50D6
        ret                                 ; 50D7

;------------------------------------------------------------------------------
; 총구 표. 한 칸은 (높이 차이, x 차이, 속도, 총구 불꽃 그림), 왼쪽과 오른쪽이 번갈아 온다
tbl_muzzle:
        db 0fh,0feh,0f8h,72h                ; 50D8
        db 0fh,0bh,08h,72h                  ; 50DC
        db 0fh,0feh,0f8h,72h                ; 50E0
        db 0fh,0bh,08h,72h                  ; 50E4
        db 09h,0feh,0f8h,74h                ; 50E8
        db 09h,0bh,08h,74h                  ; 50EC
        db 0ch,0feh,0f8h,72h                ; 50F0
        db 0ch,0bh,08h,72h                  ; 50F4
        db 0ch,0feh,0f8h,00h                ; 50F8
        db 0ch,0bh,08h,00h                  ; 50FC
        db 06h,0feh,0f8h,74h                ; 5100
        db 06h,0bh,08h,74h                  ; 5104
        db 03h,0feh,0f8h,76h                ; 5108
        db 03h,15h,08h,76h                  ; 510C

;------------------------------------------------------------------------------
; 엘리베이터에 탄 사람까지 따져서 층(B)과 높이(C)를 구한다
;   쓰는 곳: muzzle_place
actor_abs_pos:
        ld a,(ix+ACT_LOC)                   ; 5110  있는 곳
        or a                                ; 5113  층 바닥인가
        jp z,actor_abs_floor                ; 5114  복도
        dec a                               ; 5117
        jp z,actor_abs_car                  ; 5118  엘리베이터 안
        ; 지붕 위
        call my_elev                        ; 511B  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(ix+ACT_ELEV)                  ; 511E  타고 있는 엘리베이터 번호 또는 문 번호
        and 80h                             ; 5121
        rlca                                ; 5123
        rlca                                ; 5124
        neg                                 ; 5125
        add a,(iy+ELV_FLOOR)                ; 5127  현재 층
        inc a                               ; 512A  지붕은 한 층 위
        ld b,a                              ; 512B
        ld a,(ix+ACT_FEET)                  ; 512C  층 바닥에서 발까지의 높이
        add a,(iy+ELV_OFS)                  ; 512F  층 바닥에서 떨어진 높이
        ld c,a                              ; 5132
        ret                                 ; 5133

; 엘리베이터 안
actor_abs_car:
        call my_elev                        ; 5134  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(ix+ACT_ELEV)                  ; 5137  타고 있는 엘리베이터 번호 또는 문 번호
        and 80h                             ; 513A
        rlca                                ; 513C
        rlca                                ; 513D
        neg                                 ; 513E
        add a,(iy+ELV_FLOOR)                ; 5140  현재 층
        ld b,a                              ; 5143
        ld a,(ix+ACT_FEET)                  ; 5144  층 바닥에서 발까지의 높이
        add a,(iy+ELV_OFS)                  ; 5147  층 바닥에서 떨어진 높이
        ld c,a                              ; 514A
        ret                                 ; 514B

; 복도
actor_abs_floor:
        ld b,(ix+ACT_FLOOR)                 ; 514C  층
        ld c,(ix+ACT_FEET)                  ; 514F  층 바닥에서 발까지의 높이
        ret                                 ; 5152

;------------------------------------------------------------------------------
; 총구 불꽃 스프라이트를 놓는다
;   쓰는 곳: muzzle_place
muzzle_sprite:
        ld c,h                              ; 5153
        ld hl,(bullet_spr)                  ; 5154  처리 중인 총알의 스프라이트 주소
        ld de,0004h                         ; 5157
        add hl,de                           ; 515A
        ld (hl),c                           ; 515B
        ld b,(ix+BUL_FLOOR)                 ; 515C  층
        ld c,00h                            ; 515F
        ld d,(ix+BUL_HEIGHT)                ; 5161  높이
        call screen_y                       ; 5164  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        ld a,h                              ; 5167
        or a                                ; 5168
        jp nz,muzzle_offscreen              ; 5169  화면 밖
        ld a,l                              ; 516C
        sub 08h                             ; 516D
        ld c,a                              ; 516F
        ld hl,(bullet_spr)                  ; 5170  처리 중인 총알의 스프라이트 주소
        ld (hl),00h                         ; 5173
        inc hl                              ; 5175
        ld b,0fbh                           ; 5176  오른쪽으로 쏠 때의 x 보정
        ld a,(ix+BUL_DX)                    ; 5178  가로 속도
        or a                                ; 517B
        jp p,L_5181                         ; 517C
        ld b,0f5h                           ; 517F  왼쪽으로 쏠 때의 x 보정
L_5181:
        ld a,(ix+BUL_X)                     ; 5181  x
        add a,b                             ; 5184
        ld (hl),a                           ; 5185
        inc hl                              ; 5186
        ld (hl),c                           ; 5187
        inc hl                              ; 5188
        push hl                             ; 5189
        ; 쏜 사람의 스프라이트 속성(색)을 그대로 쓴다: 번호 x 10
        ld hl,spr_player_attr               ; 518A  주인공 스프라이트의 속성
        ld a,(ix+BUL_OWNER)                 ; 518D  쏜 사람 번호
        ld b,a                              ; 5190
        add a,a                             ; 5191
        add a,a                             ; 5192
        add a,b                             ; 5193
        add a,a                             ; 5194
        ld e,a                              ; 5195
        ld d,00h                            ; 5196
        add hl,de                           ; 5198
        ld a,(hl)                           ; 5199
        pop hl                              ; 519A
        ld (hl),a                           ; 519B
        ret                                 ; 519C

; 화면 밖에서 쏜 총알은 없앤다
muzzle_offscreen:
        ld (ix+BUL_STATE),0ffh              ; 519D  상태
        ld hl,(bullet_spr)                  ; 51A1  처리 중인 총알의 스프라이트 주소
        ld (hl),0ffh                        ; 51A4
        ret                                 ; 51A6

;==============================================================================
; 적 AI: 순찰 중
;==============================================================================

; 순찰 중인 적이 엘리베이터 안에 있을 때
ai_cool_elev:
        call my_elev                        ; 51A7  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        xor a                               ; 51AA
        ld (ix+ACT_TX),a                    ; 51AB  가려는 x
        ld (ix+ACT_LEVER),a                 ; 51AE  엘리베이터 손잡이
        call ai_sees_player                 ; 51B1  적이 주인공을 볼 수 있는가
        jp c,ai_found                       ; 51B4  주인공을 보았다
        ld a,(player+ACT_FLOOR)             ; 51B7  주인공 층
        cp 07h                              ; 51BA
        jr c,ai_cool_elev_low               ; 51BC  주인공이 7층 아래면 다른 방식으로
        ld a,(ix+ACT_TIMER)                 ; 51BE  범용 시간
        or a                                ; 51C1
        jr nz,ai_ride_lift                  ; 51C2  갈 층이 정해져 있으면 손잡이를 당긴다
        ld (ix+ACT_ACTION),00h              ; 51C4  AI 가 고른 행동 = 서기

; 잠시 그대로 있는다
ai_ride_wait:
        ld (ix+ACT_TIMER),0ah               ; 51C8  범용 시간
        ld a,(ix+ACT_ALERT)                 ; 51CC  경계 시간
        or a                                ; 51CF
        jr z,ai_ride_lift                   ; 51D0  갈 층이 정해져 있으면 손잡이를 당긴다
        ld (ix+ACT_TIMER),07h               ; 51D2

; 갈 층이 정해져 있으면 손잡이를 당긴다
ai_ride_lift:
        ld a,(ix+ACT_TFLOOR)                ; 51D6  가려는 층
        or a                                ; 51D9
        jr nz,L_51E1                        ; 51DA
        call ai_ride_target                 ; 51DC  타고 갈 층을 정한다
        jr ai_ride_act                      ; 51DF  고른 행동을 조작 비트로
L_51E1:
        call ai_pull_lever                  ; 51E1  목표 층으로 손잡이를 정한다
        ld a,(ix+ACT_FLOOR)                 ; 51E4  층
        cp (ix+ACT_TFLOOR)                  ; 51E7
        jr nz,ai_ride_act                   ; 51EA  아직 도착하지 않음
        ld a,(iy+ELV_OFS)                   ; 51EC  층 바닥에서 떨어진 높이
        cp 10h                              ; 51EF
        jp c,ai_get_off                     ; 51F1  거의 다 왔으면 내릴 준비

; 고른 행동을 조작 비트로
ai_ride_act:
        call ai_act                         ; 51F4  AI 가 고른 행동을 조작 비트로 바꾼다
        ret                                 ; 51F7

; 주인공을 찾았다: 공격 AI 로 바꾼다
ai_found:
        ld (ix+ACT_TFLOOR),00h              ; 51F8  가려는 층
        ld (ix+ACT_AWARE),01h               ; 51FC  주인공을 알아챘는지
        ld (ix+ACT_TIMER),00h               ; 5200  범용 시간
        ret                                 ; 5204

; 주인공이 7층 아래에 있을 때
ai_cool_elev_low:
        call ai_ride_low_wait               ; 5205  주인공이 아래층에 있을 때: 적은 손잡이를 잡지 않고 기다린다
        ld a,(ix+ACT_TIMER)                 ; 5208  범용 시간
        or a                                ; 520B
        jp nz,ai_ride_act                   ; 520C  고른 행동을 조작 비트로
        ld a,(player+ACT_FLOOR)             ; 520F  주인공 층
        cp 07h                              ; 5212
        jr nc,L_521F                        ; 5214
        ld a,(player+ACT_LOC)               ; 5216  주인공 있는 곳
        dec a                               ; 5219
        jr z,ai_ride_leave                  ; 521A  주인공 쪽으로 걸어 내린다
        dec a                               ; 521C
        jr z,ai_ride_leave                  ; 521D
L_521F:
        call elev_going                     ; 521F  이 엘리베이터가 어디로 가는지
        ld a,(player+ACT_FLOOR)             ; 5222
        sub (ix+ACT_FLOOR)                  ; 5225  층
        ld a,00h                            ; 5228
        rla                                 ; 522A
        cp b                                ; 522B
        jp nz,ai_ride_leave                 ; 522C
        ; 엘리베이터가 주인공 쪽으로 가고 있으면 그냥 타고 있는다
        call ai_stand_or_crouch             ; 522F  실력에 따른 확률로 서 있을지 앉을지 고른다
        jp ai_ride_wait                     ; 5232  잠시 그대로 있는다

; 주인공 쪽으로 걸어 내린다
ai_ride_leave:
        ld a,(player)                       ; 5235  주인공 구조체
        ld b,a                              ; 5238
        ld a,(ix+ACT_XL)                    ; 5239  왼쪽 x
        sub b                               ; 523C
        ld a,00h                            ; 523D
        rla                                 ; 523F
        ld (ix+ACT_FACE),a                  ; 5240  보는 쪽
        ld (ix+ACT_ACTION),03h              ; 5243  AI 가 고른 행동 = 걷기
        ld (ix+ACT_TIMER),0fh               ; 5247  범용 시간
        jp ai_ride_act                      ; 524B  고른 행동을 조작 비트로

; 순찰 중인 적이 엘리베이터 지붕에 있을 때: 벽에 닿을 때마다 돌아서 걷는다
ai_cool_roof:
        ld (ix+ACT_TX),00h                  ; 524E  가려는 x
        call ai_sees_player                 ; 5252  적이 주인공을 볼 수 있는가
        jp c,ai_found                       ; 5255  주인공을 찾았다: 공격 AI 로 바꾼다
        ld a,(ix+ACT_BLOCK)                 ; 5258  막힌 방향
        or a                                ; 525B
        jr nz,L_5267                        ; 525C
        ld a,(ix+ACT_TIMER)                 ; 525E  범용 시간
        or a                                ; 5261
        jr z,L_5267                         ; 5262
        jp ai_ride_act                      ; 5264  고른 행동을 조작 비트로
L_5267:
        ld a,(ix+ACT_FACE)                  ; 5267  보는 쪽
        xor 01h                             ; 526A
        ld (ix+ACT_FACE),a                  ; 526C
        ld (ix+ACT_TIMER),05h               ; 526F
        ld (ix+ACT_ACTION),03h              ; 5273  AI 가 고른 행동 = 걷기
        jp ai_ride_act                      ; 5277

;------------------------------------------------------------------------------
; 이 엘리베이터가 어디로 가는지(B = 0 위로, 1 아래로)
;   쓰는 곳: ai_cool_elev_low
elev_going:
        ld b,01h                            ; 527A
        ld a,(iy+ELV_FLOOR)                 ; 527C  현재 층
        cp (iy+ELV_TOP)                     ; 527F  다닐 수 있는 맨 위층
        ret z                               ; 5282  맨 위에 있으면 내려올 일만 남았다
        ld b,00h                            ; 5283
        ; 맨 아래에 딱 맞춰 있으면 올라갈 일만 남았다
        sub (iy+ELV_DBL)                    ; 5285  2단 엘리베이터인지
        sub (iy+ELV_DBL)                    ; 5288
        cp (iy+ELV_BOT)                     ; 528B  다닐 수 있는 맨 아래층
        jr nz,L_5295                        ; 528E
        ld a,(iy+ELV_OFS)                   ; 5290  층 바닥에서 떨어진 높이
        or a                                ; 5293
        ret z                               ; 5294
L_5295:
        ld hl,elev_ctl                      ; 5295  통로 7개의 엘리베이터 조종값 쌍
        ld a,(ix+ACT_ELEV)                  ; 5298  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 529B
        add a,a                             ; 529D
        ld e,a                              ; 529E
        ld d,00h                            ; 529F
        add hl,de                           ; 52A1
        ld a,(hl)                           ; 52A2
        or a                                ; 52A3
        ret p                               ; 52A4  조종값이 양수면 올라가는 중
        ld b,01h                            ; 52A5
        ret                                 ; 52A7

;------------------------------------------------------------------------------
; 타고 갈 층을 정한다
;   쓰는 곳: ai_ride_lift
ai_ride_target:
        ld a,(actor_no)                     ; 52A8  처리 중인 인물 번호
        add a,03h                           ; 52AB  적마다 판단하는 시점을 어긋나게 한다
        ld (ix+ACT_TIMER),a                 ; 52AD  범용 시간
        call ai_ride_target2                ; 52B0  주인공의 층으로, 닿지 않으면 가장 가까운 끝 층으로
        ret                                 ; 52B3

;------------------------------------------------------------------------------
; 주인공의 층으로, 닿지 않으면 가장 가까운 끝 층으로
;   쓰는 곳: ai_ride_target
ai_ride_target2:
        ld a,(player+ACT_FLOOR)             ; 52B4  주인공 층
        ld b,a                              ; 52B7
        ld a,(ix+ACT_ELEV)                  ; 52B8  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 52BB
        cp 0ah                              ; 52BD  19~30층을 다니는 10번 엘리베이터
        jp z,ai_ride_top                    ; 52BF  10번 엘리베이터에서의 특별한 경우

; 엘리베이터가 다닐 수 있는 범위로 줄인다
ai_ride_clip:
        ld a,(ix+ACT_ELEV)                  ; 52C2  타고 있는 엘리베이터 번호 또는 문 번호
        and 80h                             ; 52C5
        rlca                                ; 52C7
        rlca                                ; 52C8
        ld d,a                              ; 52C9
        ld a,(iy+ELV_TOP)                   ; 52CA  다닐 수 있는 맨 위층
        sub d                               ; 52CD
        ld e,a                              ; 52CE
        cp b                                ; 52CF
        jr c,L_52DF                         ; 52D0
        ld a,(iy+ELV_DBL)                   ; 52D2  2단 엘리베이터인지
        add a,a                             ; 52D5
        add a,(iy+ELV_BOT)                  ; 52D6  다닐 수 있는 맨 아래층
        sub d                               ; 52D9
        ld e,a                              ; 52DA
        ld a,b                              ; 52DB
        cp e                                ; 52DC
        jr nc,L_52E0                        ; 52DD
L_52DF:
        ld b,e                              ; 52DF
L_52E0:
        ld (ix+ACT_TFLOOR),b                ; 52E0  가려는 층
        ret                                 ; 52E3

; 10번 엘리베이터에서의 특별한 경우
ai_ride_top:
        ld a,b                              ; 52E4
        cp 1eh                              ; 52E5
        jr nc,ai_ride_30                    ; 52E7  30층 위는 30층으로
        cp 14h                              ; 52E9
        jr nz,ai_ride_clip                  ; 52EB  엘리베이터가 다닐 수 있는 범위로 줄인다
        ; 주인공이 20층의 벽 오른쪽에 있으면 20층에서 내려도 만날 수 없으므로 19층으로 간다
        ld a,(player)                       ; 52ED  주인공 구조체
        cp 0ach                             ; 52F0
        jr c,ai_ride_clip                   ; 52F2
        ld b,13h                            ; 52F4
        ld d,00h                            ; 52F6
        jr L_52E0                           ; 52F8

; 30층 위는 30층으로
ai_ride_30:
        ld (ix+ACT_TFLOOR),1eh              ; 52FA  가려는 층
        ret                                 ; 52FE

;------------------------------------------------------------------------------
; 목표 층으로 손잡이를 정한다
;   쓰는 곳: ai_ride_lift
ai_pull_lever:
        ld b,00h                            ; 52FF
        ld a,(ix+ACT_ELEV)                  ; 5301  타고 있는 엘리베이터 번호 또는 문 번호
        rlca                                ; 5304
        rlca                                ; 5305
        and 02h                             ; 5306
        ld c,a                              ; 5308
        ld a,(iy+ELV_FLOOR)                 ; 5309  현재 층
        sub c                               ; 530C
        cp (ix+ACT_TFLOOR)                  ; 530D  가려는 층
        jr z,L_5318                         ; 5310
        ld b,01h                            ; 5312
        jr c,L_5320                         ; 5314
        jr L_531E                           ; 5316
L_5318:
        ld a,(iy+ELV_OFS)                   ; 5318  층 바닥에서 떨어진 높이
        or a                                ; 531B
        jr z,L_5320                         ; 531C  딱 맞게 섰으면 놓는다
L_531E:
        ld b,0ffh                           ; 531E  FF = 아래로
L_5320:
        ld (ix+ACT_LEVER),b                 ; 5320  엘리베이터 손잡이
        ret                                 ; 5323

;------------------------------------------------------------------------------
; 주인공이 아래층에 있을 때: 적은 손잡이를 잡지 않고 기다린다
;   쓰는 곳: ai_cool_elev_low
ai_ride_low_wait:
        ld a,(ix+ACT_TFLOOR)                ; 5324  가려는 층
        or a                                ; 5327
        ret nz                              ; 5328
        ld a,(actor_no)                     ; 5329  처리 중인 인물 번호
        add a,03h                           ; 532C
        ld (ix+ACT_TIMER),a                 ; 532E  범용 시간
        ld a,(ix+ACT_MOTION)                ; 5331  동작
        or a                                ; 5334  서기인가
        ret nz                              ; 5335
        ld (ix+ACT_TFLOOR),28h              ; 5336  있을 수 없는 층 번호를 넣어 '정해짐'으로 만든다
        ret                                 ; 533A

; 목표 층에 닿았다: 어느 쪽으로 내릴지 정한다
ai_get_off:
        ld a,(ix+ACT_TFLOOR)                ; 533B  가려는 층
        cp 13h                              ; 533E  19층
        jr z,ai_get_off_19                  ; 5340  19층: 20층에 있는 주인공의 쪽으로
        cp 11h                              ; 5342  17층
        jr z,ai_get_off_17                  ; 5344  17층: 18층에 있는 주인공의 쪽으로
L_5346:
        ; 짝수 번호의 적과 홀수 번호의 적이 서로 다른 쪽을 고르게 한다
        ld a,(actor_no)                     ; 5346  처리 중인 인물 번호
        and 01h                             ; 5349
        jr nz,ai_get_off_odd                ; 534B  홀수 번호
        call ai_exit_left                   ; 534D  보통 왼쪽으로 내리되, 왼쪽이 막힌 통로에서는 오른쪽으로
        jp ai_ride_act                      ; 5350  고른 행동을 조작 비트로

; 홀수 번호
ai_get_off_odd:
        call ai_exit_right                  ; 5353  보통 오른쪽으로 내리되, 오른쪽이 막힌 통로에서는 왼쪽으로
        jp ai_ride_act                      ; 5356  고른 행동을 조작 비트로

; 19층: 20층에 있는 주인공의 쪽으로
ai_get_off_19:
        ld a,(player+ACT_FLOOR)             ; 5359  주인공 층
        cp 14h                              ; 535C
        jr nz,L_5370                        ; 535E
        ld a,(player)                       ; 5360  주인공 구조체
        cp 0ach                             ; 5363
        jr c,L_5346                         ; 5365
        ld (ix+ACT_FACE),01h                ; 5367  보는 쪽 = 오른쪽
        jr ai_get_off_walk                  ; 536B  20틱 동안 걸어 내린다

; 17층: 18층에 있는 주인공의 쪽으로
ai_get_off_17:
        ld a,(player+ACT_FLOOR)             ; 536D  주인공 층
L_5370:
        cp 12h                              ; 5370
        jr nz,L_5346                        ; 5372
        ld a,(player)                       ; 5374  주인공 구조체
        sub 7dh                             ; 5377  18층의 가운데 벽(7Dh)
        ccf                                 ; 5379
        rla                                 ; 537A
        and 01h                             ; 537B
        ld (ix+ACT_FACE),a                  ; 537D  보는 쪽

; 20틱 동안 걸어 내린다
ai_get_off_walk:
        ld (ix+ACT_ACTION),03h              ; 5380  AI 가 고른 행동 = 걷기
        ld (ix+ACT_TIMER),14h               ; 5384  범용 시간
        jp ai_ride_act                      ; 5388  고른 행동을 조작 비트로

;------------------------------------------------------------------------------
; 보통 왼쪽으로 내리되, 왼쪽이 막힌 통로에서는 오른쪽으로
;   쓰는 곳: ai_get_off
ai_exit_left:
        ld (ix+ACT_FACE),00h                ; 538B  보는 쪽 = 왼쪽
        ; 엘리베이터 0, 1, 7번은 왼쪽 끝 통로
        ld a,(ix+ACT_ELEV)                  ; 538F  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 5392
        cp 02h                              ; 5394
        jr c,L_53B4                         ; 5396
        cp 07h                              ; 5398
        jr z,L_53B4                         ; 539A
        cp 08h                              ; 539C  8번은 12층에서만
        jr nz,L_53A9                        ; 539E
        ld a,(ix+ACT_FLOOR)                 ; 53A0  층
        cp 0ch                              ; 53A3
        jr z,L_53B4                         ; 53A5
        jr ai_exit_go                       ; 53A7  30틱 동안 걷는다
L_53A9:
        cp 09h                              ; 53A9  9번은 16층에서만
        jr nz,ai_exit_go                    ; 53AB
        ld a,(ix+ACT_FLOOR)                 ; 53AD
        cp 10h                              ; 53B0
        jr nz,ai_exit_go                    ; 53B2
L_53B4:
        ld (ix+ACT_FACE),01h                ; 53B4  보는 쪽 = 오른쪽
        jr ai_exit_go                       ; 53B8

;------------------------------------------------------------------------------
; 보통 오른쪽으로 내리되, 오른쪽이 막힌 통로에서는 왼쪽으로
;   쓰는 곳: ai_get_off_odd
ai_exit_right:
        ld (ix+ACT_FACE),01h                ; 53BA  보는 쪽 = 오른쪽
        ld a,(ix+ACT_ELEV)                  ; 53BE  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 53C1
        cp 02h                              ; 53C3
        jr z,L_53E9                         ; 53C5
        cp 06h                              ; 53C7
        jr z,L_53E9                         ; 53C9
        cp 09h                              ; 53CB
        jr nz,L_53D8                        ; 53CD
        ld a,(ix+ACT_FLOOR)                 ; 53CF  층
        cp 0fh                              ; 53D2
        jr z,L_53E9                         ; 53D4
        jr ai_exit_go                       ; 53D6  30틱 동안 걷는다
L_53D8:
        cp 0ah                              ; 53D8
        jr nz,ai_exit_go                    ; 53DA
        ld a,(ix+ACT_FLOOR)                 ; 53DC
        cp 14h                              ; 53DF
        jp z,L_53E9                         ; 53E1
        cp 1fh                              ; 53E4
        jp nz,ai_exit_go                    ; 53E6
L_53E9:
        ld (ix+ACT_FACE),00h                ; 53E9  보는 쪽 = 왼쪽

; 30틱 동안 걷는다
ai_exit_go:
        ld (ix+ACT_ACTION),03h              ; 53ED  AI 가 고른 행동 = 걷기
        ld (ix+ACT_TIMER),1eh               ; 53F1  범용 시간
        ret                                 ; 53F5

; 순찰 중인 적이 복도에 있을 때: 목표를 정하고 그리로 걷는다
ai_cool_floor:
        xor a                               ; 53F6
        ld (ix+ACT_STAY),a                  ; 53F7  엘리베이터에 머물지 여부
        ld (ix+ACT_TFLOOR),a                ; 53FA  가려는 층
        call ai_sees_player                 ; 53FD  적이 주인공을 볼 수 있는가
        jp c,ai_found_floor                 ; 5400  주인공을 찾았다
        ld a,(ix+ACT_TX)                    ; 5403  가려는 x
        or a                                ; 5406
        call z,ai_pick_goal                 ; 5407  목표가 없으면 새로 정한다
        ld a,(ix+ACT_ELEV)                  ; 540A  타고 있는 엘리베이터 번호 또는 문 번호
        inc a                               ; 540D
        jp nz,ai_at_shaft                   ; 540E  통로 앞에 와 있다
        ld a,(ix+ACT_XL)                    ; 5411  왼쪽 x
        sub (ix+ACT_TX)                     ; 5414
        add a,02h                           ; 5417
        cp 05h                              ; 5419
        jp c,ai_arrived                     ; 541B  목표 2화소 안에 왔다
        ld a,(ix+ACT_BLOCK)                 ; 541E  막힌 방향
        inc a                               ; 5421
        cp 02h                              ; 5422
        jp nc,ai_hit_wall                   ; 5424  벽에 막혔다
        ld a,(ix+ACT_TIMER)                 ; 5427  범용 시간
        or a                                ; 542A
        call z,ai_walk_or_stop              ; 542B  행동 시간이 끝나면 다음 행동

; 고른 행동을 조작 비트로
ai_floor_act:
        ld (ix+ACT_ELEV),0ffh               ; 542E  타고 있는 엘리베이터 번호 또는 문 번호
        call ai_act                         ; 5432  AI 가 고른 행동을 조작 비트로 바꾼다
        ret                                 ; 5435

; 주인공을 찾았다
ai_found_floor:
        ld (ix+ACT_AWARE),01h               ; 5436  주인공을 알아챘는지
        ld (ix+ACT_TIMER),00h               ; 543A  범용 시간
        ld (ix+ACT_TX),00h                  ; 543E  가려는 x
        ret                                 ; 5442

; 목표에 닿았다
ai_arrived:
        ld a,(ix+ACT_GOAL)                  ; 5443  목표의 종류
        sub 0bh                             ; 5446
        jp z,ai_at_escal                    ; 5448  에스컬레이터 앞에 왔다: 목표 x 로 네 입구를 구별한다
        dec a                               ; 544B
        jp z,ai_at_door                     ; 544C  들어갈 문 앞에 왔다
        ld (ix+ACT_ACTION),00h              ; 544F  AI 가 고른 행동 = 서기
        ld (ix+ACT_TIMER),07h               ; 5453  범용 시간
        ld (ix+ACT_TX),00h                  ; 5457  가려는 x
        jp ai_floor_act                     ; 545B  고른 행동을 조작 비트로

; 통로 앞에서의 행동
ai_at_shaft:
        call ai_wait_elev                   ; 545E  엘리베이터를 기다릴지, 지나갈지 정한다
        jp ai_floor_act                     ; 5461  고른 행동을 조작 비트로

;------------------------------------------------------------------------------
; 엘리베이터를 기다릴지, 지나갈지 정한다
;   쓰는 곳: ai_at_shaft
ai_wait_elev:
        call my_elev                        ; 5464  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld a,(ix+ACT_BLOCK)                 ; 5467  막힌 방향
        inc a                               ; 546A
        cp 02h                              ; 546B
        jp nc,ai_blocked_shaft              ; 546D  통로에서 막혔다
        ld a,(ix+ACT_GOAL)                  ; 5470  목표의 종류
        cp 0bh                              ; 5473  에스컬레이터인가
        jr nc,L_5485                        ; 5475
        ; 목표가 통로에서 17화소 안이면 여기서 기다린다
        ld a,(ix+ACT_TX)                    ; 5477  가려는 x
        sub (ix+ACT_XL)                     ; 547A  왼쪽 x
        jr nc,L_5481                        ; 547D
        neg                                 ; 547F
L_5481:
        cp 11h                              ; 5481
        jr c,ai_judge_elev                  ; 5483  엘리베이터가 탈 만한 높이에 있는지 본다
L_5485:
        ; [버그로 보임] 엘리베이터의 층(+1)을 읽어야 할 자리에서 명령 칸(+7)을 읽는다. 명령 칸은 보통 80h 라서
        ; 층과 같을 수 없으므로 바로 아래의 '엘리베이터가 막 떠나려 하면 걸어 들어간다'는 코드는 실행되지 않는다
        ld a,(iy+ELV_CMD)                   ; 5485  [버그로 보임] ELV_FLOOR 가 아니라 ELV_CMD
        sub (iy+ELV_DBL)                    ; 5488  2단 엘리베이터인지
        sub (iy+ELV_DBL)                    ; 548B
        cp (ix+ACT_FLOOR)                   ; 548E  층
        ret nz                              ; 5491  늘 여기서 돌아간다. 시험 실행에서도 아래 코드는 한 번도 돌지 않았다
        ld a,(ix+ACT_ELEV)                  ; 5492  타고 있는 엘리베이터 번호 또는 문 번호
        add a,a                             ; 5495
        ld e,a                              ; 5496
        ld d,00h                            ; 5497
        ld hl,elev_ctl                      ; 5499  통로 7개의 엘리베이터 조종값 쌍
        add hl,de                           ; 549C
        ld a,(hl)                           ; 549D
        or a                                ; 549E
        ret p                               ; 549F
        ld (ix+ACT_ACTION),03h              ; 54A0  AI 가 고른 행동 = 걷기
        ld (ix+ACT_TIMER),01h               ; 54A4  범용 시간
        ret                                 ; 54A8

; 통로에서 막혔다
ai_blocked_shaft:
        ld a,(iy+ELV_BOT)                   ; 54A9  다닐 수 있는 맨 아래층
        cp (ix+ACT_FLOOR)                   ; 54AC  층
        ret z                               ; 54AF

; 엘리베이터가 탈 만한 높이에 있는지 본다
ai_judge_elev:
        ld a,(iy+ELV_DBL)                   ; 54B0  2단 엘리베이터인지
        or a                                ; 54B3
        jr z,ai_judge_single                ; 54B4  한 칸만 본다
        ; 2단이면 가려는 방향의 끝에서 먼 칸을 고른다
        ld a,(ix+ACT_RELY)                  ; 54B6  가려는 방향
        or a                                ; 54B9  위로인가
        jr z,ai_judge_up                    ; 54BA  올라가려는 적
        ld a,(ix+ACT_FLOOR)                 ; 54BC  층
        sub (iy+ELV_BOT)                    ; 54BF  다닐 수 있는 맨 아래층
        cp 03h                              ; 54C2
        jr nc,ai_judge_both                 ; 54C4  두 칸 모두 괜찮다
        ld b,(iy+ELV_FLOOR)                 ; 54C6  현재 층
        dec b                               ; 54C9
        dec b                               ; 54CA
        jr L_54EE                           ; 54CB

; 올라가려는 적
ai_judge_up:
        ld a,(iy+ELV_TOP)                   ; 54CD  다닐 수 있는 맨 위층
        sub (ix+ACT_FLOOR)                  ; 54D0  층
        cp 03h                              ; 54D3
        jr c,ai_judge_single                ; 54D5  한 칸만 본다

; 두 칸 모두 괜찮다
ai_judge_both:
        ld a,(ix+ACT_FLOOR)                 ; 54D7  층
        sub (iy+ELV_FLOOR)                  ; 54DA  현재 층
        jr z,ai_stand5                      ; 54DD  5틱 서서 기다린다
        dec a                               ; 54DF
        jr z,ai_stand5                      ; 54E0
        add a,03h                           ; 54E2
        jr z,ai_stand5                      ; 54E4
        dec a                               ; 54E6
        jr z,ai_stand5                      ; 54E7
        jr ai_pace                          ; 54E9  멀리 있으면 근처를 서성인다

; 한 칸만 본다
ai_judge_single:
        ld b,(iy+ELV_FLOOR)                 ; 54EB  현재 층
L_54EE:
        ld a,(ix+ACT_FLOOR)                 ; 54EE  층
        sub b                               ; 54F1
        jr z,ai_stand5                      ; 54F2  5틱 서서 기다린다
        dec a                               ; 54F4
        jr z,ai_stand5                      ; 54F5

; 멀리 있으면 근처를 서성인다(0~15화소)
ai_pace:
        ld (ix+ACT_GOAL),0dh                ; 54F7  목표의 종류 = 배회
        call rnd                            ; 54FB  난수 한 바이트
        and 0fh                             ; 54FE
        ld b,a                              ; 5500
        ld a,(ix+ACT_FACE)                  ; 5501  보는 쪽
        or a                                ; 5504  왼쪽인가
        ld a,b                              ; 5505
        jr z,L_550A                         ; 5506
        neg                                 ; 5508
L_550A:
        add a,(ix+ACT_XL)                   ; 550A  왼쪽 x
        ld (ix+ACT_TX),a                    ; 550D  가려는 x

; 5틱 서서 기다린다
ai_stand5:
        ld (ix+ACT_ACTION),00h              ; 5510  AI 가 고른 행동 = 서기
        ld (ix+ACT_TIMER),05h               ; 5514  범용 시간
        ret                                 ; 5518

; 에스컬레이터 앞에 왔다: 목표 x 로 네 입구를 구별한다
ai_at_escal:
        ld a,(ix+ACT_TX)                    ; 5519  가려는 x
        cp 09h                              ; 551C
        jr z,ai_escal_down                  ; 551E  내려가는 입구
        cp 2fh                              ; 5520
        jr z,ai_escal_up                    ; 5522  올라가는 입구
        cp 0c2h                             ; 5524
        jr z,ai_escal_up                    ; 5526
        cp 0e7h                             ; 5528
        jr z,ai_escal_down                  ; 552A
        jp ai_floor_act                     ; 552C  고른 행동을 조작 비트로

; 올라가는 입구
ai_escal_up:
        ld hl,(actor_bullet)                ; 552F  처리 중인 인물의 총알 칸 주소
        ld a,(hl)                           ; 5532
        inc a                               ; 5533
        jr nz,ai_wait1                      ; 5534  총알이 날아가는 동안은 기다린다
        call escal_in_use                   ; 5536  주인공이 같은 에스컬레이터를 쓰고 있는가
        jp z,ai_step_back                   ; 5539  주인공이 그 에스컬레이터를 쓰고 있으면 비켜선다
        ld (ix+ACT_ACTION),00h              ; 553C  AI 가 고른 행동 = 서기
        ld (ix+ACT_TIMER),01h               ; 5540  범용 시간
        ; 앉은 자세에서 일어서는 척해서 '위' 버튼이 눌리게 한다. 그 버튼으로 에스컬레이터를 탄다
        ld (ix+ACT_MOTION),02h              ; 5544  동작 = 앉기
        ld (ix+ACT_STAY),01h                ; 5548  엘리베이터에 머물지 여부
        jp ai_floor_act                     ; 554C  고른 행동을 조작 비트로

; 내려가는 입구
ai_escal_down:
        ld hl,(actor_bullet)                ; 554F  처리 중인 인물의 총알 칸 주소
        ld a,(hl)                           ; 5552
        inc a                               ; 5553
        jr nz,ai_wait1                      ; 5554  한 틱 기다린다
        call escal_in_use                   ; 5556  주인공이 같은 에스컬레이터를 쓰고 있는가
        jp z,ai_step_back                   ; 5559  10화소 비켜선다
        ; 앉기 행동으로 '아래' 버튼이 눌리게 한다
        ld (ix+ACT_ACTION),01h              ; 555C  AI 가 고른 행동 = 앉기
        ld (ix+ACT_TIMER),01h               ; 5560  범용 시간
        ld (ix+ACT_MOTION),00h              ; 5564  동작 = 서기
        ld (ix+ACT_STAY),01h                ; 5568  엘리베이터에 머물지 여부
        jp ai_floor_act                     ; 556C  고른 행동을 조작 비트로

; 한 틱 기다린다
ai_wait1:
        ld (ix+ACT_ACTION),00h              ; 556F  AI 가 고른 행동 = 서기
        ld (ix+ACT_TIMER),01h               ; 5573  범용 시간
        jp ai_floor_act                     ; 5577  고른 행동을 조작 비트로

;------------------------------------------------------------------------------
; 주인공이 같은 에스컬레이터를 쓰고 있는가(Z 면 그렇다)
;   쓰는 곳: ai_escal_up, ai_escal_down
escal_in_use:
        ld a,(player+ACT_LOC)               ; 557A  주인공 있는 곳
        cp 04h                              ; 557D  에스컬레이터인가
        ret nz                              ; 557F
        ld a,(player+ACT_FLOOR)             ; 5580  주인공 층
        sub (ix+ACT_FLOOR)                  ; 5583  층
        jr z,L_558A                         ; 5586
        inc a                               ; 5588
        ret nz                              ; 5589
L_558A:
        ld a,(player)                       ; 558A  주인공 구조체
        xor (ix+ACT_XL)                     ; 558D  왼쪽 x
        and 80h                             ; 5590
        ret                                 ; 5592

; 10화소 비켜선다
ai_step_back:
        ld a,(ix+ACT_FACE)                  ; 5593  보는 쪽
        or a                                ; 5596  왼쪽인가
        ld a,0ah                            ; 5597
        jr nz,L_559D                        ; 5599
        ld a,0f6h                           ; 559B
L_559D:
        add a,(ix+ACT_XL)                   ; 559D  왼쪽 x
        ld (ix+ACT_TX),a                    ; 55A0  가려는 x
        ld (ix+ACT_ACTION),03h              ; 55A3  AI 가 고른 행동 = 걷기
        ld (ix+ACT_TIMER),07h               ; 55A7  범용 시간
        ld (ix+ACT_GOAL),0dh                ; 55AB  목표의 종류 = 배회
        ret                                 ; 55AF

; 들어갈 문 앞에 왔다
ai_at_door:
        ld a,(ix+ACT_SCRBOT)                ; 55B0  화면 아래 y
        cp 0cfh                             ; 55B3  화면 밖(207화소 위)이면 문을 그릴 수 없으니 기다린다
        jr nc,ai_door_wait                  ; 55B5  10틱 뒤에 목표를 다시 정한다
        ld (ix+ACT_ANIM),00h                ; 55B7  동작 안의 시간
        ld (ix+ACT_VIS),00h                 ; 55BB  보임 상태
        ld (ix+ACT_LOC),05h                 ; 55BF  문 안으로
        ld a,(ix+ACT_GDOOR)                 ; 55C3  목표로 삼은 문
        ld (ix+ACT_ELEV),a                  ; 55C6  타고 있는 엘리베이터 번호 또는 문 번호
        ret                                 ; 55C9

; 10틱 뒤에 목표를 다시 정한다
ai_door_wait:
        ld (ix+ACT_TIMER),0ah               ; 55CA  범용 시간
        ld (ix+ACT_ACTION),00h              ; 55CE  AI 가 고른 행동 = 서기
        ld (ix+ACT_TX),00h                  ; 55D2  가려는 x
        ret                                 ; 55D6

; 벽에 막혔다: 목표를 버리고 잠시 선다
ai_hit_wall:
        ld (ix+ACT_TX),00h                  ; 55D7  가려는 x
        ld b,0ah                            ; 55DB
        ld a,(ix+ACT_ALERT)                 ; 55DD  경계 시간
        or a                                ; 55E0
        jr z,L_55E5                         ; 55E1
        ld b,07h                            ; 55E3
L_55E5:
        ld (ix+ACT_TIMER),b                 ; 55E5  범용 시간
        ld (ix+ACT_ACTION),00h              ; 55E8  AI 가 고른 행동 = 서기
        jp ai_floor_act                     ; 55EC  고른 행동을 조작 비트로

;------------------------------------------------------------------------------
; 걷기와 멈추기를 번갈아 하며, 걸을 때는 목표 쪽을 본다
;   쓰는 곳: ai_cool_floor
ai_walk_or_stop:
        call ai_next_action                 ; 55EF  걷기와 멈추기를 번갈아 하도록 다음 행동과 시간을 정한다
        ld a,(ix+ACT_ACTION)                ; 55F2  AI 가 고른 행동
        cp 03h                              ; 55F5  걷기인가
        ret nz                              ; 55F7
        ld a,(ix+ACT_XL)                    ; 55F8  왼쪽 x
        sub (ix+ACT_TX)                     ; 55FB  가려는 x
        ld a,00h                            ; 55FE
        rla                                 ; 5600
        ld (ix+ACT_FACE),a                  ; 5601  보는 쪽
        ret                                 ; 5604

;==============================================================================
; 화면 메모리 주소
;==============================================================================

;------------------------------------------------------------------------------
; B층 C번 문의 왼쪽 위 타일이 타일맵 2 의 어디인지 구한다(HL = 0~3FFh)
;   쓰는 곳: door_tiles, door_unglow
door_vram:
        ld hl,tbl_floor_vram                ; 5605  0~31층 바닥 줄의 화면 메모리 위치
        ld d,00h                            ; 5608
        ld e,b                              ; 560A
        add hl,de                           ; 560B
        add hl,de                           ; 560C
        ld e,(hl)                           ; 560D
        inc hl                              ; 560E
        ld d,(hl)                           ; 560F
        ld a,b                              ; 5610
        cp 07h                              ; 5611
        jr c,door_vram_low                  ; 5613  아래층: 왼쪽 문은 3번 칸, 오른쪽 문은 26번 칸
        ld hl,0ff84h                        ; 5615  -7Ch: 네 줄 위의 네 번째 칸
        add hl,de                           ; 5618
        ld a,h                              ; 5619
        and 03h                             ; 561A
        ld h,a                              ; 561C
        ld a,c                              ; 561D
        add a,c                             ; 561E
        add a,c                             ; 561F
        add a,l                             ; 5620  문 하나에 세 칸
        ld l,a                              ; 5621
        ret                                 ; 5622

; 아래층: 왼쪽 문은 3번 칸, 오른쪽 문은 26번 칸
door_vram_low:
        ld a,c                              ; 5623
        ld hl,0ff83h                        ; 5624
        or a                                ; 5627
        jr z,L_562D                         ; 5628
        ld hl,0ff9ah                        ; 562A
L_562D:
        add hl,de                           ; 562D
        ld a,h                              ; 562E
        and 03h                             ; 562F
        ld h,a                              ; 5631
        ret                                 ; 5632

;------------------------------------------------------------------------------
; A층 바닥 줄의 화면 메모리 위치(DE)
;   쓰는 곳: lamp_clear_tile
floor_vram:
        add a,a                             ; 5633
        ld e,a                              ; 5634
        ld d,00h                            ; 5635
        ld hl,tbl_floor_vram                ; 5637  0~31층 바닥 줄의 화면 메모리 위치
        add hl,de                           ; 563A
        ld e,(hl)                           ; 563B
        inc hl                              ; 563C
        ld d,(hl)                           ; 563D
        ret                                 ; 563E

;------------------------------------------------------------------------------
; 0~31층 바닥 줄의 화면 메모리 위치(타일맵이 32줄로 돌아간다)
tbl_floor_vram:
        dw 0180h,00c0h,0000h,0340h          ; 563F
        dw 0280h,01c0h,0100h,0040h          ; 5647
        dw 0380h,02c0h,0200h,0140h          ; 564F
        dw 0080h,03c0h,0300h,0240h          ; 5657
        dw 0180h,00c0h,0000h,0340h          ; 565F
        dw 0280h,01c0h,0100h,0040h          ; 5667
        dw 0380h,02c0h,0200h,0140h          ; 566F
        dw 0080h,03c0h,0300h,0240h          ; 5677

;==============================================================================
; 점수
;==============================================================================

;------------------------------------------------------------------------------
; [안 쓰임] 두 사람의 점수를 모두 0 으로 한다. 부르는 곳이 없다
dead_clear_scores:
        ld hl,score                         ; 567F  현재 플레이어 점수
        ld b,03h                            ; 5682
L_5684:
        ld (hl),00h                         ; 5684
        inc hl                              ; 5686
        djnz L_5684                         ; 5687
        ld hl,score_p2                      ; 5689  2번 플레이어 점수
        ld b,03h                            ; 568C
L_568E:
        ld (hl),00h                         ; 568E
        inc hl                              ; 5690
        djnz L_568E                         ; 5691
        ret                                 ; 5693

;------------------------------------------------------------------------------
; 총으로 적을 맞힌 점수(100, 어두운 곳에서는 150)
;   쓰는 곳: bullet_kill_enemy
score_shot:
        push bc                             ; 5694
        push de                             ; 5695
        push hl                             ; 5696
        ld hl,tbl_pt_shot_dark              ; 5697  어두운 곳의 총 150
        ld a,(blackout)                     ; 569A  정전 중이면
        or a                                ; 569D
        jp nz,score_add                     ; 569E  의 점수를 더하고 글자로 바꾼다
        ld a,(iy+ACT_LOC)                   ; 56A1  있는 곳
        or a                                ; 56A4  층 바닥인가
        jr nz,score_shot_100                ; 56A5  밝은 곳
        ; 11~15층(어두운 층)이면 150점
        ld a,(iy+ACT_FLOOR)                 ; 56A7  층
        cp 0bh                              ; 56AA
        jr c,score_shot_100                 ; 56AC
        cp 10h                              ; 56AE
        jp c,score_add                      ; 56B0

; 밝은 곳
score_shot_100:
        ld hl,tbl_pt_shot                   ; 56B3  점수표: 총 100
        jp score_add                        ; 56B6  의 점수를 더하고 글자로 바꾼다

;------------------------------------------------------------------------------
; 발차기 점수(150, 어두운 곳에서는 200)
;   쓰는 곳: kick_check
score_kick:
        push bc                             ; 56B9
        push de                             ; 56BA
        push hl                             ; 56BB
        ld hl,tbl_pt_kick_dark              ; 56BC  어두운 곳의 발차기 200
        ld a,(blackout)                     ; 56BF  정전 남은 시간
        or a                                ; 56C2
        jp nz,score_add                     ; 56C3  의 점수를 더하고 글자로 바꾼다
        ld a,(ix+ACT_LOC)                   ; 56C6  있는 곳
        or a                                ; 56C9  층 바닥인가
        jr nz,score_kick_150                ; 56CA  밝은 곳
        ld a,(ix+ACT_FLOOR)                 ; 56CC  층
        cp 0bh                              ; 56CF
        jr c,score_kick_150                 ; 56D1
        cp 10h                              ; 56D3
        jp c,score_add                      ; 56D5

; 밝은 곳
score_kick_150:
        ld hl,tbl_pt_kick                   ; 56D8  발차기 150
        jp score_add                        ; 56DB  의 점수를 더하고 글자로 바꾼다

;------------------------------------------------------------------------------
; 전등을 떨어뜨려 맞힌 점수(300)
;   쓰는 곳: lamp_vs_enemy
score_lamp:
        push bc                             ; 56DE
        push de                             ; 56DF
        push hl                             ; 56E0
        ld hl,tbl_pt_lamp                   ; 56E1  전등 300
        jp score_add                        ; 56E4  의 점수를 더하고 글자로 바꾼다

;------------------------------------------------------------------------------
; 엘리베이터로 깔아뭉갠 점수(300)
;   쓰는 곳: check_crushed, shaft_hit_car
score_crush:
        push bc                             ; 56E7
        push de                             ; 56E8
        push hl                             ; 56E9
        ld hl,tbl_pt_crush                  ; 56EA  엘리베이터 300
        jp score_add                        ; 56ED  의 점수를 더하고 글자로 바꾼다

;------------------------------------------------------------------------------
; 문서 점수(500)
;   쓰는 곳: door_out
score_document:
        push bc                             ; 56F0
        push de                             ; 56F1
        push hl                             ; 56F2
        ld hl,tbl_pt_doc                    ; 56F3  문서 500
        jp score_add                        ; 56F6  의 점수를 더하고 글자로 바꾼다

;------------------------------------------------------------------------------
; 스테이지 보너스(1,000 x 스테이지 수)
;   쓰는 곳: stage_escape_loop
score_stage:
        push bc                             ; 56F9
        push de                             ; 56FA
        push hl                             ; 56FB
        ld hl,stage_bonus                   ; 56FC  스테이지 보너스
        jp score_add                        ; 56FF  의 점수를 더하고 글자로 바꾼다

; (HL) 의 점수를 더하고 글자로 바꾼다
score_add:
        ld a,(demo_mode)                    ; 5702  데모 상태
        or a                                ; 5705
        jr nz,score_show                    ; 5706  데모에서는 더하지 않는다
        ld de,score                         ; 5708  현재 플레이어 점수
        ld b,03h                            ; 570B
        xor a                               ; 570D
L_570E:
        ld a,(de)                           ; 570E
        adc a,(hl)                          ; 570F
        daa                                 ; 5710
        ld (de),a                           ; 5711
        inc hl                              ; 5712
        inc de                              ; 5713
        djnz L_570E                         ; 5714

; 점수 글자를 만든다
score_show:
        ld hl,score                         ; 5716  현재 플레이어 점수
        ld de,score_text_p1                 ; 5719  1번 점수 글자의 마지막 자리
        ld a,(cur_player)                   ; 571C  현재 플레이어
        or a                                ; 571F
        jr z,L_5725                         ; 5720
        ld de,score_text_p2                 ; 5722  2번 점수 글자의 마지막 자리
L_5725:
        call bcd_to_text                    ; 5725  BCD 3바이트를 숫자 타일 6개로 바꾼다
        call extra_life                     ; 5728  정해진 점수를 넘으면 목숨을 하나 준다
        pop hl                              ; 572B
        pop de                              ; 572C
        pop bc                              ; 572D
        ret                                 ; 572E

;------------------------------------------------------------------------------
; 최고 점수를 넘었으면 바꾼다
;   쓰는 곳: show_game_over
hiscore_check:
        ld hl,hiscore                       ; 572F  최고 점수
        ld de,score                         ; 5732  현재 플레이어 점수
        ld b,03h                            ; 5735
        xor a                               ; 5737
L_5738:
        ld a,(de)                           ; 5738
        sbc a,(hl)                          ; 5739
        inc hl                              ; 573A
        inc de                              ; 573B
        djnz L_5738                         ; 573C
        ret c                               ; 573E
        ld hl,score                         ; 573F
        ld de,hiscore                       ; 5742  최고 점수
        ld bc,0003h                         ; 5745
        ldir                                ; 5748
        ld hl,hiscore                       ; 574A
        ld de,score_text_hi                 ; 574D  최고 점수 글자의 마지막 자리
        call bcd_to_text                    ; 5750  BCD 3바이트를 숫자 타일 6개로 바꾼다
        ret                                 ; 5753

;------------------------------------------------------------------------------
; 정해진 점수를 넘으면 목숨을 하나 준다(한 번만)
;   쓰는 곳: score_show
extra_life:
        ld a,(extra_given)                  ; 5754  보너스 목숨을 이미 받았는지
        or a                                ; 5757
        ret nz                              ; 5758  이미 받음
        ld hl,extra_score                   ; 5759  보너스 목숨을 주는 점수
        ld de,score                         ; 575C  현재 플레이어 점수
        ld b,03h                            ; 575F
        xor a                               ; 5761
L_5762:
        ld a,(de)                           ; 5762
        sbc a,(hl)                          ; 5763
        inc hl                              ; 5764
        inc de                              ; 5765
        djnz L_5762                         ; 5766
        ret c                               ; 5768
        ld a,01h                            ; 5769
        ld (extra_given),a                  ; 576B  보너스 목숨을 이미 받았는지
        ld a,(lives)                        ; 576E  남은 목숨
        inc a                               ; 5771
        ld (lives),a                        ; 5772
        ld a,3dh                            ; 5775  보너스 소리
        ld (SND_CMD),a                      ; 5777  사운드 CPU 에 보내는 명령
        ret                                 ; 577A

;------------------------------------------------------------------------------
; 점수표(BCD 3바이트, 낮은 자리부터): 총 100
tbl_pt_shot:
        db 00h,01h,00h                      ; 577B

;------------------------------------------------------------------------------
; 어두운 곳의 총 150
tbl_pt_shot_dark:
        db 50h,01h,00h                      ; 577E

;------------------------------------------------------------------------------
; 발차기 150
tbl_pt_kick:
        db 50h,01h,00h                      ; 5781

;------------------------------------------------------------------------------
; 어두운 곳의 발차기 200
tbl_pt_kick_dark:
        db 00h,02h,00h                      ; 5784

;------------------------------------------------------------------------------
; 전등 300
tbl_pt_lamp:
        db 00h,03h,00h                      ; 5787

;------------------------------------------------------------------------------
; 엘리베이터 300
tbl_pt_crush:
        db 00h,03h,00h                      ; 578A

;------------------------------------------------------------------------------
; 문서 500
tbl_pt_doc:
        db 00h,05h,00h                      ; 578D

;------------------------------------------------------------------------------
; 보너스 단위 1,000
tbl_pt_bonus:
        db 00h,10h,00h                      ; 5790

;------------------------------------------------------------------------------
; 스테이지 보너스를 계산한다: 1,000 x (지금까지 깬 스테이지 + 1), 최대 10,000
;   쓰는 곳: stage_redraw, stage_vars_reset
stage_bonus_calc:
        ld a,(dsw3)                         ; 5793  딥스위치 3
        and 03h                             ; 5796
        ld b,a                              ; 5798
        ld a,(round)                        ; 5799  현재 라운드
        sub b                               ; 579C
L_579D:
        inc a                               ; 579D  라운드 - 시작 라운드 + 1
        jr z,L_579D                         ; 579E
        cp 0bh                              ; 57A0  열 번째부터는 10,000점 그대로
        jr c,L_57A6                         ; 57A2
        ld a,0ah                            ; 57A4
L_57A6:
        ld c,a                              ; 57A6
        ld hl,stage_bonus                   ; 57A7  스테이지 보너스
        xor a                               ; 57AA
        ld b,03h                            ; 57AB
L_57AD:
        ld (hl),a                           ; 57AD
        inc hl                              ; 57AE
        djnz L_57AD                         ; 57AF
L_57B1:
        ld b,03h                            ; 57B1
        ld de,stage_bonus                   ; 57B3
        ld hl,tbl_pt_bonus                  ; 57B6  보너스 단위 1,000
        xor a                               ; 57B9
L_57BA:
        ld a,(de)                           ; 57BA
        adc a,(hl)                          ; 57BB
        daa                                 ; 57BC
        ld (de),a                           ; 57BD
        inc hl                              ; 57BE
        inc de                              ; 57BF
        djnz L_57BA                         ; 57C0
        dec c                               ; 57C2
        jr nz,L_57B1                        ; 57C3
        ret                                 ; 57C5

;------------------------------------------------------------------------------
; 점수 줄 26글자를 화면에 옮긴다
;   쓰는 곳: vbl_mode4, vbl_mode5, insert_coin_draw, start_screen_init, intro_init, title_init 외 1곳
score_line:
        ld hl,score_text                    ; 57C6  점수 줄에 찍을 글자 버퍼
        ld de,VRAM_TXT+063h                 ; 57C9  타일맵1(글자) 3행 3열
        ldi                                 ; 57CC
        ldi                                 ; 57CE
        ldi                                 ; 57D0
        ldi                                 ; 57D2
        ldi                                 ; 57D4
        ldi                                 ; 57D6
        ldi                                 ; 57D8
        ldi                                 ; 57DA
        ldi                                 ; 57DC
        ldi                                 ; 57DE
        ldi                                 ; 57E0
        ldi                                 ; 57E2
        ldi                                 ; 57E4
        ldi                                 ; 57E6
        ldi                                 ; 57E8
        ldi                                 ; 57EA
        ldi                                 ; 57EC
        ldi                                 ; 57EE
        ldi                                 ; 57F0
        ldi                                 ; 57F2
        ldi                                 ; 57F4
        ldi                                 ; 57F6
        ldi                                 ; 57F8
        ldi                                 ; 57FA
        ldi                                 ; 57FC
        ldi                                 ; 57FE
        ret                                 ; 5800

;------------------------------------------------------------------------------
; 남은 목숨을 그림으로 찍는다
;   쓰는 곳: vbl_mode4, vbl_mode5, intro_init
lives_show:
        ld a,(dsw3)                         ; 5801  딥스위치 3
        bit 6,a                             ; 5804
        jr nz,lives_no_hit                  ; 5806  무적이면
        ld hl,VRAM_TXT+3a1h                 ; 5808  타일맵1(글자) 29행 1열
        ld a,(lives)                        ; 580B  남은 목숨
        or a                                ; 580E
        jr z,L_581A                         ; 580F
        jp m,L_581A                         ; 5811
        ld b,a                              ; 5814
L_5815:
        ld (hl),0ffh                        ; 5815  목숨 그림(타일 FFh)
        inc hl                              ; 5817
        djnz L_5815                         ; 5818
L_581A:
        ld (hl),33h                         ; 581A  빈칸
        ret                                 ; 581C

; 무적이면 목숨 대신 NO HIT 를 찍는다
lives_no_hit:
        ld hl,txt_no_hit                    ; 581D  무적 표시
        ld de,VRAM_TXT+3a1h                 ; 5820  타일맵1(글자) 29행 1열
        call print                          ; 5823  FF 가 나올 때까지 글자를 찍는다
        ret                                 ; 5826

;------------------------------------------------------------------------------
; 무적(딥스위치 3 의 비트6) 표시
txt_no_hit:
        db 25h,2fh,33h,2bh,2ch,31h,0ffh     ; 5827  "NO HIT"

;------------------------------------------------------------------------------
; 화면 아래의 벽돌 땅을 그린다
;   쓰는 곳: intro_init, stage_redraw
status_bar:
        ld hl,VRAM_TXT+340h                 ; 582E  타일맵1(글자) 26행 0열
        ld a,32h                            ; 5831
        ld b,60h                            ; 5833
L_5835:
        ld (hl),a                           ; 5835
        inc hl                              ; 5836
        djnz L_5835                         ; 5837

;------------------------------------------------------------------------------
; 화면 위의 점수 줄과 아래의 크레딧 줄을 만든다
;   쓰는 곳: insert_coin_draw, start_screen_init, title_init, msg_init
status_top:
        ld hl,VRAM_TXT+040h                 ; 5839  타일맵1(글자) 2행 0열
        ld a,33h                            ; 583C
        ld b,40h                            ; 583E
L_5840:
        ld (hl),a                           ; 5840
        inc hl                              ; 5841
        djnz L_5840                         ; 5842
        ld bc,0012h                         ; 5844
        ld a,(num_players)                  ; 5847  혼자면 PLAYER-2 를 빼고 18글자
        dec a                               ; 584A
        jr z,L_5850                         ; 584B
        ld bc,001ch                         ; 584D
L_5850:
        ld hl,txt_header                    ; 5850  "PLAYER-1  HI-SCORE  PLAYER-2"
        ld de,VRAM_TXT+042h                 ; 5853  타일맵1(글자) 2행 2열
        ldir                                ; 5856
        call score_text_all                 ; 5858  점수 세 개를 글자로 바꾼다
        ld hl,VRAM_TXT+3a0h                 ; 585B  타일맵1(글자) 29행 0열
        ld a,33h                            ; 585E
        ld b,20h                            ; 5860
L_5862:
        ld (hl),a                           ; 5862
        inc hl                              ; 5863
        djnz L_5862                         ; 5864
        ld hl,txt_credit2                   ; 5866  "CREDIT-"
        ld de,VRAM_TXT+3b7h                 ; 5869  타일맵1(글자) 29행 23열
        ld bc,0007h                         ; 586C
        ldir                                ; 586F
        ret                                 ; 5871

;------------------------------------------------------------------------------
; "PLAYER-1  HI-SCORE  PLAYER-2"
txt_header:
        db 1ah,1bh,1ch,1dh,1eh,1fh,2ah,11h,33h,33h,2bh,2ch,2ah,2dh,2eh,2fh ; 5872  "PLAYER-1  HI-SCO"
        db 1fh,1eh,33h,33h,1ah,1bh,1ch,1dh,1eh,1fh,2ah,12h ; 5882  "RE  PLAYER-2"

;------------------------------------------------------------------------------
; "CREDIT-"
txt_credit2:
        db 2eh,1fh,1eh,30h,2ch,31h,2ah      ; 588E  "CREDIT-"

;------------------------------------------------------------------------------
; 점수 세 개를 글자로 바꾼다
;   쓰는 곳: status_top
score_text_all:
        ld hl,score_text                    ; 5895  점수 줄에 찍을 글자 버퍼
        ld b,1ah                            ; 5898
        ld a,33h                            ; 589A
L_589C:
        ld (hl),a                           ; 589C
        inc hl                              ; 589D
        djnz L_589C                         ; 589E
        ld hl,score                         ; 58A0  현재 플레이어 점수
        ld de,score_text_p1                 ; 58A3  1번 점수 글자의 마지막 자리
        ld a,(cur_player)                   ; 58A6  현재 플레이어
        or a                                ; 58A9
        jr z,L_58AF                         ; 58AA
        ld de,score_text_p2                 ; 58AC  2번 점수 글자의 마지막 자리
L_58AF:
        call bcd_to_text                    ; 58AF  BCD 3바이트를 숫자 타일 6개로 바꾼다
        ld hl,hiscore                       ; 58B2  최고 점수
        ld de,score_text_hi                 ; 58B5  최고 점수 글자의 마지막 자리
        call bcd_to_text                    ; 58B8
        ld a,(num_players)                  ; 58BB  플레이어 수
        dec a                               ; 58BE
        ret z                               ; 58BF
        ld hl,score_p2                      ; 58C0  2번 플레이어 점수
        ld de,score_text_p1                 ; 58C3  1번 점수 글자의 마지막 자리
        ld a,(cur_player)                   ; 58C6  현재 플레이어
        or a                                ; 58C9
        jr nz,L_58CF                        ; 58CA
        ld de,score_text_p2                 ; 58CC  2번 점수 글자의 마지막 자리
L_58CF:
        call bcd_to_text                    ; 58CF
        ret                                 ; 58D2

;------------------------------------------------------------------------------
; BCD 3바이트를 숫자 타일 6개로 바꾼다(뒤에서부터)
;   쓰는 곳: score_show, hiscore_check, score_text_all
bcd_to_text:
        ld b,03h                            ; 58D3
L_58D5:
        ld a,(hl)                           ; 58D5
        and 0fh                             ; 58D6
        add a,10h                           ; 58D8
        ld (de),a                           ; 58DA
        dec de                              ; 58DB
        ld a,(hl)                           ; 58DC
        rrca                                ; 58DD
        rrca                                ; 58DE
        rrca                                ; 58DF
        rrca                                ; 58E0
        and 0fh                             ; 58E1
        add a,10h                           ; 58E3
        ld (de),a                           ; 58E5
        dec de                              ; 58E6
        inc hl                              ; 58E7
        djnz L_58D5                         ; 58E8
        ret                                 ; 58EA

;==============================================================================
; 적의 수와 난이도
;==============================================================================

;------------------------------------------------------------------------------
; 난이도를 갱신하고 새 적을 내보낸다
;   쓰는 곳: enemies_ai
spawn_control:
        call difficulty_tick                ; 58EB  스테이지 시간을 세고 난이도를 다시 계산한다
        call count_enemies                  ; 58EE  주인공의 위층, 같은 층, 아래층에 있는 적을 센다
        call shot_alarm                     ; 58F1  주인공이 총을 쏘면 모든 적을 90틱 동안 경계시킨다
        call spawn_enemies                  ; 58F4  적을 내보낸다
        call enemy_retreat                  ; 58F7  적이 너무 몰리면 한 명을 가까운 문으로 돌려보낸다
        ret                                 ; 58FA

;------------------------------------------------------------------------------
; 스테이지 시간을 세고 난이도를 다시 계산한다
;   쓰는 곳: spawn_control
difficulty_tick:
        ld hl,(stage_time)                  ; 58FB  스테이지 경과 시간의 아래 바이트
        inc hl                              ; 58FE
        ld (stage_time),hl                  ; 58FF
        call skill_calc                     ; 5902  적의 실력 = 라운드 + 시간/4, 경보 뒤에는 라운드 + 시간 - 12
        ; 한 층에 나올 수 있는 적의 수: 약 51초 전까지 1, 약 205초 전까지 2, 그 뒤 3
        ld b,01h                            ; 5905
        ld a,(stage_time_hi)                ; 5907  스테이지 경과 시간의 위 바이트
        cp 03h                              ; 590A
        jr c,L_5914                         ; 590C
        inc b                               ; 590E
        cp 0ch                              ; 590F
        jr c,L_5914                         ; 5911
        inc b                               ; 5913
L_5914:
        ld a,b                              ; 5914
        ld (floor_limit),a                  ; 5915  한 층에 나올 수 있는 적의 수
        ; 다시 나오는 시간 = 80 - 6 x 실력 틱. 실력 14 부터는 바로 나온다
        ld a,(enemy_skill)                  ; 5918  적의 실력
        add a,a                             ; 591B
        ld b,a                              ; 591C
        ld a,50h                            ; 591D
        sub b                               ; 591F
        sub b                               ; 5920
        sub b                               ; 5921
        jr nc,L_5925                        ; 5922
        xor a                               ; 5924
L_5925:
        ld (spawn_delay),a                  ; 5925  적이 다시 나오기까지의 시간
        call max_enemy_calc                 ; 5928  동시에 나오는 적의 수: 라운드 x 4 + 시간이 14 이상이면 4명, 아니면 3명
        call enemy_timers                   ; 592B  적의 여러 시간을 줄이고, 약 17초마다 실력을 한 단계 올린다
        ret                                 ; 592E

;------------------------------------------------------------------------------
; 적의 실력 = 라운드 + 시간/4, 경보 뒤에는 라운드 + 시간 - 12. 최대 15
;   쓰는 곳: difficulty_tick
skill_calc:
        ld a,(stage_time_hi)                ; 592F  스테이지 경과 시간의 위 바이트
        cp 10h                              ; 5932  경보가 울렸는가(4,096틱, 약 4분 33초)
        jr nc,skill_calc_alarm              ; 5934  경보 뒤에는 약 17초마다 실력이 오른다
        srl a                               ; 5936
        srl a                               ; 5938
L_593A:
        ld b,a                              ; 593A
        ld a,(round)                        ; 593B  현재 라운드
        add a,b                             ; 593E
        cp 10h                              ; 593F
        jr c,L_5945                         ; 5941
        ld a,0fh                            ; 5943
L_5945:
        call set_skill_alarm                ; 5945  적의 실력을 넣고, 경보 상태를 처리한다
        ret                                 ; 5948

; 경보 뒤에는 약 17초마다 실력이 오른다
skill_calc_alarm:
        sub 0ch                             ; 5949
        jr L_593A                           ; 594B

;------------------------------------------------------------------------------
; 동시에 나오는 적의 수: 라운드 x 4 + 시간이 14 이상이면 4명, 아니면 3명
;   쓰는 곳: difficulty_tick
max_enemy_calc:
        ld b,03h                            ; 594D
        ld a,(round)                        ; 594F  현재 라운드
        add a,a                             ; 5952
        add a,a                             ; 5953
        ld c,a                              ; 5954
        ld a,(stage_time_hi)                ; 5955  스테이지 경과 시간의 위 바이트
        add a,c                             ; 5958
        cp 0eh                              ; 5959
        jr c,L_595F                         ; 595B
        ld b,04h                            ; 595D
L_595F:
        ld a,b                              ; 595F
        ld (max_enemies),a                  ; 5960  동시에 나오는 적의 수
        ld a,(enemy_skill)                  ; 5963  적의 실력
        add a,a                             ; 5966
        add a,a                             ; 5967
        ld (same_floor_p),a                 ; 5968  경계 중에 적이 주인공과 같은 층에서 나올 확률
        ret                                 ; 596B

;------------------------------------------------------------------------------
; 주인공의 위층, 같은 층, 아래층에 있는 적을 센다
;   쓰는 곳: spawn_control
count_enemies:
        ld hl,enemy_per_floor               ; 596C  주인공 층을 기준으로 위, 같은, 아래 층에 있는 적의 수
        xor a                               ; 596F
        ld (hl),a                           ; 5970
        inc hl                              ; 5971
        ld (hl),a                           ; 5972
        inc hl                              ; 5973
        ld (hl),a                           ; 5974
        ld ix,enemy1                        ; 5975  적 1 구조체
        ld de,0020h                         ; 5979
        ld b,04h                            ; 597C
        ld a,(player+ACT_FLOOR)             ; 597E  주인공 층
        ld c,a                              ; 5981
        dec c                               ; 5982
L_5983:
        ld a,(ix+ACT_MOTION)                ; 5983  동작
        inc a                               ; 5986
        jp z,L_59B6                         ; 5987
        ld a,(ix+ACT_LOC)                   ; 598A  있는 곳
        cp 05h                              ; 598D  문 안인가
        jr z,count_in_door                  ; 598F  문에서 막 나오는 적은 센다
        or a                                ; 5991  층 바닥인가
        jr nz,L_59B6                        ; 5992
        ld a,(ix+ACT_GOAL)                  ; 5994  목표의 종류
        cp 0ch                              ; 5997  문으로 돌아가는 적은 빼고 센다
        jr z,L_59B6                         ; 5999
        jr L_59A4                           ; 599B

; 문에서 막 나오는 적은 센다
count_in_door:
        ld a,(ix+ACT_ANIM)                  ; 599D  동작 안의 시간
        or a                                ; 59A0
        jp p,L_59B6                         ; 59A1
L_59A4:
        ld a,(ix+ACT_FLOOR)                 ; 59A4  층
        ld hl,enemy_per_floor               ; 59A7  주인공 층을 기준으로 위, 같은, 아래 층에 있는 적의 수
        sub c                               ; 59AA
        jr z,L_59B5                         ; 59AB
        inc hl                              ; 59AD
        dec a                               ; 59AE
        jr z,L_59B5                         ; 59AF
        inc hl                              ; 59B1
        dec a                               ; 59B2
        jr nz,L_59B6                        ; 59B3
L_59B5:
        inc (hl)                            ; 59B5
L_59B6:
        add ix,de                           ; 59B6
        djnz L_5983                         ; 59B8
        ret                                 ; 59BA

;------------------------------------------------------------------------------
; 주인공이 총을 쏘면 모든 적을 90틱 동안 경계시킨다
;   쓰는 곳: spawn_control
shot_alarm:
        ld hl,shot_alert                    ; 59BB  주인공이 총을 쏜 뒤 적들이 경계하는 남은 시간
        ld a,(hl)                           ; 59BE
        or a                                ; 59BF
        jr z,L_59C3                         ; 59C0
        dec (hl)                            ; 59C2
L_59C3:
        ld a,(enemy_skill)                  ; 59C3  적의 실력
        or a                                ; 59C6
        ret z                               ; 59C7  실력이 0 인 동안에는 경계하지 않는다
        ld hl,spr_bullet                    ; 59C8  총알 스프라이트 일곱 칸
        ld de,0004h                         ; 59CB
        ld b,03h                            ; 59CE
        ld c,70h                            ; 59D0  주인공 총구 불꽃의 그림 번호 70h, 71h
L_59D2:
        ld a,(hl)                           ; 59D2
        add hl,de                           ; 59D3
        inc a                               ; 59D4
        jr z,L_59DE                         ; 59D5
        ld a,(hl)                           ; 59D7
        sub c                               ; 59D8
        jr z,L_59E2                         ; 59D9
        dec a                               ; 59DB
        jr z,L_59E2                         ; 59DC
L_59DE:
        inc hl                              ; 59DE
        djnz L_59D2                         ; 59DF
        ret                                 ; 59E1
L_59E2:
        ld a,5ah                            ; 59E2
        ld (shot_alert),a                   ; 59E4  주인공이 총을 쏜 뒤 적들이 경계하는 남은 시간
        ld hl,enemy1+ACT_ALERT              ; 59E7  적 1 경계 시간
        ld de,0020h                         ; 59EA
        ld b,04h                            ; 59ED
L_59EF:
        ld (hl),a                           ; 59EF
        add hl,de                           ; 59F0
        djnz L_59EF                         ; 59F1
        ret                                 ; 59F3

;------------------------------------------------------------------------------
; 적을 내보낸다
;   쓰는 곳: spawn_control
spawn_enemies:
        ld a,(player+ACT_LOC)               ; 59F4  주인공 있는 곳
        or a                                ; 59F7  주인공이 복도에 있고 경계 중이면 같은 층에서 더 잘 나온다
        jp z,L_59FF                         ; 59F8
        call spawn_normal                   ; 59FB  평소: 위층, 같은 층, 아래층 가운데 아무 곳
        ret                                 ; 59FE
L_59FF:
        ld a,(shot_alert)                   ; 59FF  주인공이 총을 쏜 뒤 적들이 경계하는 남은 시간
        or a                                ; 5A02
        jr nz,L_5A09                        ; 5A03
        call spawn_normal                   ; 5A05
        ret                                 ; 5A08
L_5A09:
        call spawn_alert                    ; 5A09  경계 중: 같은 층을 먼저 노리고, 한 층에 floor_limit 명까지
        ret                                 ; 5A0C

;------------------------------------------------------------------------------
; 평소: 위층, 같은 층, 아래층 가운데 아무 곳. 한 층에 한 명씩
;   쓰는 곳: spawn_enemies
spawn_normal:
        ld a,(max_enemies)                  ; 5A0D  동시에 나오는 적의 수
        ld b,a                              ; 5A10
        ld ix,enemy1                        ; 5A11  적 1 구조체
L_5A15:
        call rnd3                           ; 5A15  0~2 난수
        ld e,a                              ; 5A18
        ld c,01h                            ; 5A19
        call spawn_one                      ; 5A1B  적 한 명을 문 뒤에 놓는다
        ld de,0020h                         ; 5A1E
        add ix,de                           ; 5A21
        djnz L_5A15                         ; 5A23
        ret                                 ; 5A25

;------------------------------------------------------------------------------
; 경계 중: 같은 층을 먼저 노리고, 한 층에 floor_limit 명까지
;   쓰는 곳: spawn_enemies
spawn_alert:
        ld a,(max_enemies)                  ; 5A26  동시에 나오는 적의 수
        ld b,a                              ; 5A29
        ld ix,enemy1                        ; 5A2A  적 1 구조체
L_5A2E:
        ld a,(floor_limit)                  ; 5A2E  한 층에 나올 수 있는 적의 수
        ld c,a                              ; 5A31
        ld e,01h                            ; 5A32
        call rnd                            ; 5A34  난수 한 바이트
        ld hl,same_floor_p                  ; 5A37  경계 중에 적이 주인공과 같은 층에서 나올 확률
        cp (hl)                             ; 5A3A
        jr c,L_5A41                         ; 5A3B
        call rnd3                           ; 5A3D  0~2 난수
        ld e,a                              ; 5A40
L_5A41:
        call spawn_one                      ; 5A41  적 한 명을 문 뒤에 놓는다
        ld de,0020h                         ; 5A44
        add ix,de                           ; 5A47
        djnz L_5A2E                         ; 5A49
        ret                                 ; 5A4B

;------------------------------------------------------------------------------
; 적 한 명을 문 뒤에 놓는다
;   쓰는 곳: spawn_normal, spawn_alert
spawn_one:
        ld a,(ix+ACT_MOTION)                ; 5A4C  동작
        inc a                               ; 5A4F
        jr z,L_5A5E                         ; 5A50
        ld a,(ix+ACT_LOC)                   ; 5A52  있는 곳
        cp 05h                              ; 5A55  문 안인가
        ret nz                              ; 5A57  살아 있는 적은 그대로
        ld a,(ix+ACT_ANIM)                  ; 5A58  동작 안의 시간
        cp 0e0h                             ; 5A5B
        ret nz                              ; 5A5D
L_5A5E:
        ld a,(ix+ACT_TIMER)                 ; 5A5E  범용 시간
        or a                                ; 5A61
        ret nz                              ; 5A62  아직 나올 때가 아님
        ld hl,enemy_per_floor               ; 5A63  주인공 층을 기준으로 위, 같은, 아래 층에 있는 적의 수
        ld d,00h                            ; 5A66
        add hl,de                           ; 5A68
        ld a,(hl)                           ; 5A69
        cp c                                ; 5A6A
        ret nc                              ; 5A6B  그 층은 이미 찼다
        ld a,(player+ACT_FLOOR)             ; 5A6C  주인공 층
        add a,e                             ; 5A6F
        dec a                               ; 5A70
        ld (ix+ACT_FLOOR),a                 ; 5A71  층
        call rnd                            ; 5A74  난수 한 바이트
        and 07h                             ; 5A77  문 번호를 난수로
        ld (ix+ACT_ELEV),a                  ; 5A79  타고 있는 엘리베이터 번호 또는 문 번호
        push hl                             ; 5A7C
        call spawn_door_ok                  ; 5A7D  그 문으로 나올 수 있는가
        pop hl                              ; 5A80
        ld (ix+ACT_MOTION),0ffh             ; 5A81  동작 = 없음
        ret z                               ; 5A85  나올 수 없는 문이면 다음 틱에 다시
        ld a,00h                            ; 5A86
        ld (ix+ACT_INPUT),a                 ; 5A88  조작 비트
        ld (ix+ACT_COOL),a                  ; 5A8B  다음 총을 쏠 수 있을 때까지의 시간
        ld (ix+ACT_MOTION),a                ; 5A8E
        ld (ix+ACT_AWARE),a                 ; 5A91  주인공을 알아챘는지
        ld (ix+ACT_TIMER),a                 ; 5A94  범용 시간
        ld (ix+ACT_LOC),05h                 ; 5A97  있는 곳 = 문 안
        ld (ix+ACT_VIS),0ffh                ; 5A9B  보임 상태 = 감춤
        ld (ix+ACT_ANIM),0e0h               ; 5A9F  문이 열리는 단계부터
        inc (hl)                            ; 5AA3
        ld a,(enemy_skill)                  ; 5AA4  적의 실력
        ld (ix+ACT_SKILL),a                 ; 5AA7  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        ret                                 ; 5AAA

;------------------------------------------------------------------------------
; 그 문으로 나올 수 있는가(NZ 면 된다)
;   쓰는 곳: spawn_one
spawn_door_ok:
        push bc                             ; 5AAB
        ld a,(ix+ACT_FLOOR)                 ; 5AAC  층
        or a                                ; 5AAF
        jp c,L_5ADC                         ; 5AB0
        cp 1fh                              ; 5AB3
        jp nc,L_5ADC                        ; 5AB5  옥상
        cp 14h                              ; 5AB8
        jr z,spawn_door_20f                 ; 5ABA  20층의 특별한 경우
L_5ABC:
        ld e,(ix+ACT_FLOOR)                 ; 5ABC
        ld d,00h                            ; 5ABF
        ld hl,red_door                      ; 5AC1  층별 빨간 문의 번호
        add hl,de                           ; 5AC4
        ld a,(hl)                           ; 5AC5
        cp (ix+ACT_ELEV)                    ; 5AC6  타고 있는 엘리베이터 번호 또는 문 번호
        jr z,L_5ADC                         ; 5AC9  빨간 문에서는 적이 나오지 않는다
        ld hl,door_exist                    ; 5ACB  층별로 문이 있는 자리 비트맵
        add hl,de                           ; 5ACE
        ld a,(hl)                           ; 5ACF
        ld b,(ix+ACT_ELEV)                  ; 5AD0
L_5AD3:
        ; 문이 있는 자리인지 비트로 확인한다
        rlca                                ; 5AD3
        dec b                               ; 5AD4
        jp p,L_5AD3                         ; 5AD5
        and 01h                             ; 5AD8
        pop bc                              ; 5ADA
        ret                                 ; 5ADB
L_5ADC:
        xor a                               ; 5ADC
        pop bc                              ; 5ADD
        ret                                 ; 5ADE

; 20층의 특별한 경우
spawn_door_20f:
        ld a,(player+ACT_FLOOR)             ; 5ADF  주인공 층
        cp 14h                              ; 5AE2
        jr nz,L_5ABC                        ; 5AE4
        ; 경보가 울린 뒤 주인공이 20층 오른쪽 끝(벽 너머)에 숨어 있으면, 표에 없는 6번 자리에서도 적이 나온다
        ld a,(player)                       ; 5AE6  주인공 구조체
        cp 0aeh                             ; 5AE9
        jr c,L_5ABC                         ; 5AEB
        ld a,(stage_time_hi)                ; 5AED  스테이지 경과 시간의 위 바이트
        cp 10h                              ; 5AF0
        jr c,L_5ABC                         ; 5AF2
        ld (ix+ACT_ELEV),06h                ; 5AF4  타고 있는 엘리베이터 번호 또는 문 번호
        or 01h                              ; 5AF8
        pop bc                              ; 5AFA
        ret                                 ; 5AFB

;------------------------------------------------------------------------------
; 적의 여러 시간을 줄이고, 약 17초마다 실력을 한 단계 올린다
;   쓰는 곳: difficulty_tick
enemy_timers:
        ld a,(stage_time)                   ; 5AFC  스테이지 경과 시간의 아래 바이트
        and 0ffh                            ; 5AFF
        cp 0ffh                             ; 5B01
        jr nz,L_5B16                        ; 5B03
        ld hl,enemy1+ACT_SKILL              ; 5B05  적 1 적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        ld de,0020h                         ; 5B08
        ld b,04h                            ; 5B0B
L_5B0D:
        ld a,(hl)                           ; 5B0D
        cp 0fh                              ; 5B0E
        jr z,L_5B13                         ; 5B10
        inc (hl)                            ; 5B12
L_5B13:
        add hl,de                           ; 5B13
        djnz L_5B0D                         ; 5B14
L_5B16:
        ld hl,enemy1+ACT_ALERT              ; 5B16  적 1 경계 시간
        call dec_four                       ; 5B19  적 네 명의 같은 칸을 1씩 줄인다
        ld hl,enemy1+ACT_TIMER              ; 5B1C  적 1 범용 시간
        call dec_four                       ; 5B1F
        ld hl,enemy1+ACT_COOL               ; 5B22  적 1 다음 총을 쏠 수 있을 때까지의 시간

;------------------------------------------------------------------------------
; 적 네 명의 같은 칸을 1씩 줄인다(0 이면 그대로)
;   쓰는 곳: enemy_timers
dec_four:
        ld de,0020h                         ; 5B25
        ld b,04h                            ; 5B28
L_5B2A:
        ld a,(hl)                           ; 5B2A
        or a                                ; 5B2B
        jr z,L_5B2F                         ; 5B2C
        dec (hl)                            ; 5B2E
L_5B2F:
        add hl,de                           ; 5B2F
        djnz L_5B2A                         ; 5B30
        ret                                 ; 5B32

;==============================================================================
; 순찰하는 적의 목표
;==============================================================================

;------------------------------------------------------------------------------
; 주인공이 있는 층으로 가려면 어디로 걸어야 하는지 정한다
;   쓰는 곳: ai_cool_floor
ai_pick_goal:
        ld (ix+ACT_ELEV),0ffh               ; 5B33  타고 있는 엘리베이터 번호 또는 문 번호
        ld a,(player+ACT_FLOOR)             ; 5B37  주인공 층
        ld b,a                              ; 5B3A
        cp 1fh                              ; 5B3B
        jr c,L_5B41                         ; 5B3D
        ld b,1eh                            ; 5B3F  옥상에 있으면 30층으로 친다
L_5B41:
        ld a,(ix+ACT_FLOOR)                 ; 5B41  층
        cp b                                ; 5B44
        jp z,goal_same                      ; 5B45  같은 층
        jp c,goal_up                        ; 5B48  주인공이 위에 있다
        jp goal_down                        ; 5B4B  아래로 가는 길

; 위로 가는 길: 층마다 엘리베이터나 에스컬레이터의 x 를 고른다
goal_up:
        ld (ix+ACT_GOAL),03h                ; 5B4E  목표의 종류 = 엘리베이터
        ld (ix+ACT_RELY),00h                ; 5B52  가려는 방향 = 위로
        ld (ix+ACT_TX),78h                  ; 5B56  기본은 가운데 통로
        ld a,(ix+ACT_FLOOR)                 ; 5B5A  층
        cp 14h                              ; 5B5D  20층
        jr z,goal_up_20                     ; 5B5F  20층: 벽 오른쪽이면 에스컬레이터로 내려가서 돌아간다
        ret nc                              ; 5B61  21층 이상은 가운데 엘리베이터뿐
        cp 12h                              ; 5B62  18층
        jp z,goal_up_18                     ; 5B64  18층: 가운데 벽 때문에 자기 쪽 에스컬레이터로
        jp nc,goal_up_19                    ; 5B67  19층: 주인공이 20층의 어느 쪽에 있는지에 맞춘다
        cp 11h                              ; 5B6A  17층
        jp z,goal_up_17                     ; 5B6C  17층: 주인공이 18층의 어느 쪽에 있는지에 맞춘다
        or a                                ; 5B6F
        jp z,goal_basement                  ; 5B70  지하: 하나뿐인 엘리베이터로
        cp 07h                              ; 5B73
        jp z,goal_up_7                      ; 5B75  7층: 양쪽 끝의 엘리베이터 가운데 가까운 쪽
        add a,a                             ; 5B78
        ld e,a                              ; 5B79
        ; 짝수 번호와 홀수 번호의 적이 서로 다른 길을 고른다
        ld a,(actor_no)                     ; 5B7A  처리 중인 인물 번호
        and 01h                             ; 5B7D
        add a,e                             ; 5B7F
        ld e,a                              ; 5B80
        ld d,00h                            ; 5B81
        ld hl,tbl_goal_up-2                 ; 5B83
        add hl,de                           ; 5B86
        ld a,(hl)                           ; 5B87
        ld (ix+ACT_TX),a                    ; 5B88  가려는 x
        cp 0c2h                             ; 5B8B  C2h 는 오른쪽 에스컬레이터
        ret nz                              ; 5B8D
        ld (ix+ACT_GOAL),0bh                ; 5B8E  목표의 종류 = 에스컬레이터
        ret                                 ; 5B92

;------------------------------------------------------------------------------
; 위로 갈 때 층마다의 목표 x (1~16층, 짝수 번호 적과 홀수 번호 적)
tbl_goal_up:
        db 58h,98h                          ; 5B93
        db 58h,98h                          ; 5B95
        db 58h,98h                          ; 5B97
        db 58h,98h                          ; 5B99
        db 58h,98h                          ; 5B9B
        db 58h,98h                          ; 5B9D
        db 18h,0d8h                         ; 5B9F
        db 18h,0d8h                         ; 5BA1
        db 18h,0d8h                         ; 5BA3
        db 18h,0d8h                         ; 5BA5
        db 78h,0d8h                         ; 5BA7
        db 0d8h,0d8h                        ; 5BA9
        db 18h,18h                          ; 5BAB
        db 18h,18h                          ; 5BAD
        db 78h,78h                          ; 5BAF
        db 78h,0c2h                         ; 5BB1

; 20층: 벽 오른쪽이면 에스컬레이터로 내려가서 돌아간다
goal_up_20:
        ld (ix+ACT_TX),78h                  ; 5BB3  가려는 x
        ld a,(ix+ACT_XL)                    ; 5BB7  왼쪽 x
        cp 0ach                             ; 5BBA
        ret c                               ; 5BBC
        ld (ix+ACT_GOAL),0bh                ; 5BBD  목표의 종류 = 에스컬레이터
        ld (ix+ACT_TX),0e7h                 ; 5BC1
        ret                                 ; 5BC5

; 19층: 주인공이 20층의 어느 쪽에 있는지에 맞춘다
goal_up_19:
        ld a,(player+ACT_FLOOR)             ; 5BC6  주인공 층
        cp 14h                              ; 5BC9
        jr nz,goal_up_19b                   ; 5BCB  주인공이 더 위에 있으면 번호에 따라 나뉜다
        ld a,(player)                       ; 5BCD  주인공 구조체
        cp 0ach                             ; 5BD0
        jr nc,goal_up_r                     ; 5BD2  오른쪽 에스컬레이터로
        ld (ix+ACT_GOAL),0bh                ; 5BD4  목표의 종류 = 에스컬레이터
        ld (ix+ACT_TX),2fh                  ; 5BD8  가려는 x
        ret                                 ; 5BDC

; 주인공이 더 위에 있으면 번호에 따라 나뉜다
goal_up_19b:
        ld (ix+ACT_TX),2fh                  ; 5BDD  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5BE1  목표의 종류 = 에스컬레이터
        ld a,(actor_no)                     ; 5BE5  처리 중인 인물 번호
        and 01h                             ; 5BE8
        ret z                               ; 5BEA

; 오른쪽 에스컬레이터로
goal_up_r:
        ld (ix+ACT_TX),0c2h                 ; 5BEB  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5BEF  목표의 종류 = 에스컬레이터
        ret                                 ; 5BF3

; 18층: 가운데 벽 때문에 자기 쪽 에스컬레이터로
goal_up_18:
        ld (ix+ACT_GOAL),0bh                ; 5BF4  목표의 종류 = 에스컬레이터
        ld (ix+ACT_TX),2fh                  ; 5BF8  가려는 x
        ld a,(ix+ACT_XL)                    ; 5BFC  왼쪽 x
        cp 7dh                              ; 5BFF
        ret c                               ; 5C01
        ld (ix+ACT_TX),0c2h                 ; 5C02
        ret                                 ; 5C06

; 17층: 주인공이 18층의 어느 쪽에 있는지에 맞춘다
goal_up_17:
        ld a,(player+ACT_FLOOR)             ; 5C07  주인공 층
        cp 12h                              ; 5C0A
        jr nz,goal_up_17b                   ; 5C0C  번호에 따라 나뉜다
        ld a,(player)                       ; 5C0E  주인공 구조체
        cp 7dh                              ; 5C11
        jr nc,goal_up_17r                   ; 5C13  오른쪽 에스컬레이터로
        ld (ix+ACT_TX),2fh                  ; 5C15  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5C19  목표의 종류 = 에스컬레이터
        ret                                 ; 5C1D

; 번호에 따라 나뉜다
goal_up_17b:
        ld (ix+ACT_TX),2fh                  ; 5C1E  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5C22  목표의 종류 = 에스컬레이터
        ld a,(actor_no)                     ; 5C26  처리 중인 인물 번호
        and 01h                             ; 5C29
        ret z                               ; 5C2B

; 오른쪽 에스컬레이터로
goal_up_17r:
        ld (ix+ACT_TX),0c2h                 ; 5C2C  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5C30  목표의 종류 = 에스컬레이터
        ret                                 ; 5C34

; 7층: 양쪽 끝의 엘리베이터 가운데 가까운 쪽
goal_up_7:
        ld (ix+ACT_TX),18h                  ; 5C35  가려는 x
        ld a,(ix+ACT_XL)                    ; 5C39  왼쪽 x
        cp 91h                              ; 5C3C
        ret c                               ; 5C3E
        ld (ix+ACT_TX),0d8h                 ; 5C3F
        ret                                 ; 5C43

; 지하: 하나뿐인 엘리베이터로
goal_basement:
        ld a,(basement_shaft)               ; 5C44  지하로 내려가는 엘리베이터가 있는 통로 번호
        add a,a                             ; 5C47
        add a,a                             ; 5C48
        add a,a                             ; 5C49
        add a,a                             ; 5C4A
        add a,a                             ; 5C4B
        add a,38h                           ; 5C4C
        ld (ix+ACT_TX),a                    ; 5C4E  가려는 x
        ret                                 ; 5C51

; 아래로 가는 길
goal_down:
        ld (ix+ACT_GOAL),03h                ; 5C52  목표의 종류 = 엘리베이터
        ld (ix+ACT_RELY),01h                ; 5C56  가려는 방향 = 아래로
        ld (ix+ACT_TX),78h                  ; 5C5A  가려는 x
        ld a,(ix+ACT_FLOOR)                 ; 5C5E  층
        cp 14h                              ; 5C61
        jr z,goal_down_20                   ; 5C63  20층
        ret nc                              ; 5C65
        cp 12h                              ; 5C66
        jp z,goal_down_18                   ; 5C68  18층: 자기 쪽 에스컬레이터로
        jp nc,goal_down_19                  ; 5C6B  19층
        or a                                ; 5C6E
        jp z,goal_basement                  ; 5C6F  지하: 하나뿐인 엘리베이터로
        add a,a                             ; 5C72
        ld e,a                              ; 5C73
        ld a,(actor_no)                     ; 5C74  처리 중인 인물 번호
        and 01h                             ; 5C77
        add a,e                             ; 5C79
        ld e,a                              ; 5C7A
        ld d,00h                            ; 5C7B
        ld hl,tbl_goal_down-2               ; 5C7D
        add hl,de                           ; 5C80
        ld a,(hl)                           ; 5C81
        ld (ix+ACT_TX),a                    ; 5C82  가려는 x
        cp 0e7h                             ; 5C85  E7h 는 오른쪽 내려가는 에스컬레이터
        ret nz                              ; 5C87
        ld (ix+ACT_GOAL),0bh                ; 5C88  목표의 종류 = 에스컬레이터
        ret                                 ; 5C8C

;------------------------------------------------------------------------------
; 아래로 갈 때 층마다의 목표 x (1~17층)
tbl_goal_down:
        db 58h,98h                          ; 5C8D
        db 58h,98h                          ; 5C8F
        db 58h,98h                          ; 5C91
        db 58h,98h                          ; 5C93
        db 58h,98h                          ; 5C95
        db 58h,98h                          ; 5C97
        db 58h,98h                          ; 5C99
        db 18h,0d8h                         ; 5C9B
        db 18h,0d8h                         ; 5C9D
        db 18h,0d8h                         ; 5C9F
        db 18h,0d8h                         ; 5CA1
        db 78h,0d8h                         ; 5CA3
        db 0d8h,0d8h                        ; 5CA5
        db 18h,18h                          ; 5CA7
        db 18h,18h                          ; 5CA9
        db 78h,78h                          ; 5CAB
        db 78h,0e7h                         ; 5CAD

; 20층
goal_down_20:
        ld a,(ix+ACT_XL)                    ; 5CAF  왼쪽 x
        cp 0ach                             ; 5CB2
        jr nc,goal_down_20r                 ; 5CB4  벽 오른쪽이면 오른쪽 에스컬레이터로
        ld a,(actor_no)                     ; 5CB6  처리 중인 인물 번호
        ld (ix+ACT_TX),78h                  ; 5CB9  가려는 x
        and 01h                             ; 5CBD
        ret nz                              ; 5CBF
        ld (ix+ACT_GOAL),0bh                ; 5CC0  목표의 종류 = 에스컬레이터
        ld (ix+ACT_TX),09h                  ; 5CC4
        ret                                 ; 5CC8

; 벽 오른쪽이면 오른쪽 에스컬레이터로
goal_down_20r:
        ld (ix+ACT_TX),0e7h                 ; 5CC9  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5CCD  목표의 종류 = 에스컬레이터
        ret                                 ; 5CD1

; 19층
goal_down_19:
        ld a,(player+ACT_FLOOR)             ; 5CD2  주인공 층
        cp 12h                              ; 5CD5
        jr nz,goal_down_19b                 ; 5CD7  번호에 따라 나뉜다
        ld a,(player)                       ; 5CD9  주인공 구조체
        cp 7dh                              ; 5CDC
        jr nc,goal_down_19r                 ; 5CDE  오른쪽 에스컬레이터로
        ld (ix+ACT_TX),09h                  ; 5CE0  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5CE4  목표의 종류 = 에스컬레이터
        ret                                 ; 5CE8

; 번호에 따라 나뉜다
goal_down_19b:
        ld (ix+ACT_TX),09h                  ; 5CE9  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5CED  목표의 종류 = 에스컬레이터
        ld a,(actor_no)                     ; 5CF1  처리 중인 인물 번호
        and 01h                             ; 5CF4
        ret z                               ; 5CF6

; 오른쪽 에스컬레이터로
goal_down_19r:
        ld (ix+ACT_TX),0e7h                 ; 5CF7  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5CFB  목표의 종류 = 에스컬레이터
        ret                                 ; 5CFF

; 18층: 자기 쪽 에스컬레이터로
goal_down_18:
        ld (ix+ACT_TX),09h                  ; 5D00  가려는 x
        ld (ix+ACT_GOAL),0bh                ; 5D04  목표의 종류 = 에스컬레이터
        ld a,(ix+ACT_XL)                    ; 5D08  왼쪽 x
        cp 7dh                              ; 5D0B
        ret c                               ; 5D0D
        ld (ix+ACT_TX),0e7h                 ; 5D0E
        ret                                 ; 5D12

; 같은 층: 18층과 20층은 가운데 벽의 어느 쪽인지 본다
goal_same:
        ld a,(ix+ACT_FLOOR)                 ; 5D13  층
        cp 14h                              ; 5D16
        jr z,goal_same_20                   ; 5D18  20층의 벽
        cp 12h                              ; 5D1A
        jp nz,goal_wander                   ; 5D1C  목표 없이 근처를 돌아다닌다
        ld a,(player)                       ; 5D1F  주인공 구조체
        sub 7bh                             ; 5D22
        rla                                 ; 5D24
        ld b,a                              ; 5D25
        ld a,(ix+ACT_XL)                    ; 5D26  왼쪽 x
        sub 7bh                             ; 5D29
        rla                                 ; 5D2B
        xor b                               ; 5D2C
        and 01h                             ; 5D2D
        jp nz,goal_down                     ; 5D2F  아래로 가는 길
        jr goal_wander                      ; 5D32  목표 없이 근처를 돌아다닌다

; 20층의 벽
goal_same_20:
        ld a,(player)                       ; 5D34  주인공 구조체
        sub 0abh                            ; 5D37
        rla                                 ; 5D39
        ld b,a                              ; 5D3A
        ld a,(ix+ACT_XL)                    ; 5D3B  왼쪽 x
        sub 0abh                            ; 5D3E
        rla                                 ; 5D40
        xor b                               ; 5D41
        and 01h                             ; 5D42
        jp nz,goal_down                     ; 5D44  아래로 가는 길

; 목표 없이 근처를 돌아다닌다
goal_wander:
        ld (ix+ACT_GOAL),0dh                ; 5D47  목표의 종류 = 배회
        call rnd                            ; 5D4B  난수 한 바이트
        and 0fh                             ; 5D4E
        add a,40h                           ; 5D50
        ld b,a                              ; 5D52
        ; [버그로 보임] 층이 음수인지 보지만 층은 음수가 될 수 없으므로 늘 화면 왼쪽(40h~4Fh)만 고른다.
        ; 보는 쪽(ACT_FACE)에 따라 좌우를 나누려던 코드로 보인다(추측)
        ld a,(ix+ACT_FLOOR)                 ; 5D53  층
        or a                                ; 5D56
        ld a,b                              ; 5D57
        jp p,L_5D5D                         ; 5D58
        neg                                 ; 5D5B
L_5D5D:
        ld (ix+ACT_TX),a                    ; 5D5D  가려는 x
        ret                                 ; 5D60

;==============================================================================
; 엘리베이터의 움직임과 그림
;==============================================================================

;------------------------------------------------------------------------------
; 엘리베이터를 움직이고, 새로 드러나거나 사라진 줄만 다시 그린다
;   쓰는 곳: elevators_update
elevs_move_draw:
        call elevs_move                     ; 5D61  속도를 정하고 통로의 스크롤 값을 만든다
        ; 10번부터 0번까지
        ld a,0ah                            ; 5D64
        ld (edraw_idx),a                    ; 5D66  처리 중인 엘리베이터 번호
        ld hl,elev_tilelist                 ; 5D69  엘리베이터를 다시 그릴 타일 목록
        ld (edraw_ptr),hl                   ; 5D6C  엘리베이터 타일 목록의 쓰기 위치
        ld ix,elevdraw10                    ; 5D6F  엘리베이터 10 그리기 상태
L_5D73:
        call elev_redraw                    ; 5D73  한 대의 새로 드러난 줄을 다시 그린다
        ld de,0ffebh                        ; 5D76
        add ix,de                           ; 5D79
        ld a,(edraw_idx)                    ; 5D7B
        dec a                               ; 5D7E
        ld (edraw_idx),a                    ; 5D7F
        jp p,L_5D73                         ; 5D82
        ld hl,(edraw_ptr)                   ; 5D85
        ld (hl),00h                         ; 5D88
        call elevs_advance                  ; 5D8A  속도를 더해 층과 높이를 갱신한다
        ret                                 ; 5D8D

;------------------------------------------------------------------------------
; 속도를 정하고 통로의 스크롤 값을 만든다
;   쓰는 곳: elevs_move_draw
elevs_move:
        call elevs_step_all                 ; 5D8E  0~6번을 움직인다
        call shaft_scroll_calc              ; 5D91  통로마다의 세로 스크롤 값 = 화면 스크롤 + 엘리베이터 높이
        ret                                 ; 5D94

;------------------------------------------------------------------------------
; 0~6번을 움직인다
;   쓰는 곳: elevs_move
elevs_step_all:
        ld ix,elevdraw                      ; 5D95  엘리베이터 그리기 상태 11대분
        ld iy,elev                          ; 5D99  엘리베이터 11대
        ld hl,elev_ctl                      ; 5D9D  통로 7개의 엘리베이터 조종값 쌍
        ld (edraw_ctl),hl                   ; 5DA0  처리 중인 엘리베이터의 조종값 주소
        xor a                               ; 5DA3
        ld (edraw_idx),a                    ; 5DA4  처리 중인 엘리베이터 번호
L_5DA7:
        call elev_step                      ; 5DA7  엘리베이터 하나의 한 틱
        ld de,0015h                         ; 5DAA
        add ix,de                           ; 5DAD
        ld de,0008h                         ; 5DAF
        add iy,de                           ; 5DB2
        ld hl,(edraw_ctl)                   ; 5DB4
        inc hl                              ; 5DB7
        inc hl                              ; 5DB8
        ld (edraw_ctl),hl                   ; 5DB9
        ld a,(edraw_idx)                    ; 5DBC
        inc a                               ; 5DBF
        ld (edraw_idx),a                    ; 5DC0
        cp 07h                              ; 5DC3
        jp nz,L_5DA7                        ; 5DC5
        ; 짝이 되는 엘리베이터는 같은 속도로 움직인다: 7번 = 0번, 8~10번 = 3번
        ld a,(elevdraw_speed0)              ; 5DC8  첫 엘리베이터의 실제 속도 칸
        ld (elevdraw7_c),a                  ; 5DCB  엘리베이터 7 그리기 상태의 속도 칸
        ld a,(elevdraw3_c)                  ; 5DCE  엘리베이터 3 그리기 상태의 속도 칸
        ld (elevdraw8_c),a                  ; 5DD1  엘리베이터 8 그리기 상태의 속도 칸
        ld (elevdraw9_c),a                  ; 5DD4  엘리베이터 9 그리기 상태의 속도 칸
        ld (elevdraw10_c),a                 ; 5DD7  엘리베이터 10 그리기 상태의 속도 칸
        ret                                 ; 5DDA

;------------------------------------------------------------------------------
; 엘리베이터 하나의 한 틱
;   쓰는 곳: elevs_step_all
elev_step:
        ld hl,(edraw_ctl)                   ; 5DDB  처리 중인 엘리베이터의 조종값 주소
        inc hl                              ; 5DDE
        ld a,(hl)                           ; 5DDF
        or a                                ; 5DE0
        jp z,L_5DE8                         ; 5DE1  대기 시간이 남아 있으면 속도 0
        ld (ix+EDR_SPEED),00h               ; 5DE4  지금 속도
L_5DE8:
        ; 새 높이 = 지금 높이 + 속도
        ld h,(ix+EDR_POSH)                  ; 5DE8  지금 높이의 위 바이트
        ld l,(ix+EDR_POSL)                  ; 5DEB  지금 높이
        ld c,(ix+EDR_SPEED)                 ; 5DEE
        ld b,00h                            ; 5DF1
        ld a,c                              ; 5DF3
        or a                                ; 5DF4
        jp p,L_5DFA                         ; 5DF5
        ld b,0ffh                           ; 5DF8
L_5DFA:
        add hl,bc                           ; 5DFA
        push hl                             ; 5DFB
        call elev_limits                    ; 5DFC  갈 수 있는 위아래 한계
        pop bc                              ; 5DFF
        ex de,hl                            ; 5E00
        xor a                               ; 5E01
        sbc hl,bc                           ; 5E02
        jp m,elev_hit_top                   ; 5E04  위 한계를 넘었다
        ld h,b                              ; 5E07
        ld l,c                              ; 5E08
        xor a                               ; 5E09
        sbc hl,de                           ; 5E0A
        jp m,elev_hit_bottom                ; 5E0C  아래 한계를 넘었다
        ld (ix+EDR_POSL),c                  ; 5E0F  지금 높이
        ld (ix+EDR_POSH),b                  ; 5E12  지금 높이의 위 바이트
        ; 대기 시간이 0 이 될 때까지 센다
        ld hl,(edraw_ctl)                   ; 5E15  처리 중인 엘리베이터의 조종값 주소
        inc hl                              ; 5E18
        ld a,(hl)                           ; 5E19
        dec (hl)                            ; 5E1A
        or a                                ; 5E1B
        ret nz                              ; 5E1C
        inc (hl)                            ; 5E1D
        ; 층에 딱 맞게 닿았을 때만 새로 쉰다
        ld a,(iy+ELV_OFS)                   ; 5E1E  층 바닥에서 떨어진 높이
        add a,(ix+EDR_SPEED)                ; 5E21  지금 속도
        or a                                ; 5E24
        jp z,elev_wait_floor                ; 5E25  층마다 멈추는 시간을 정한다
        cp 30h                              ; 5E28
        ret nz                              ; 5E2A

; 층마다 멈추는 시간을 정한다
elev_wait_floor:
        ld b,1eh                            ; 5E2B  30틱
        ld a,(edraw_idx)                    ; 5E2D  처리 중인 엘리베이터 번호
        ; 1, 2, 4, 5번은 5~20틱 사이의 난수라서 움직임을 짐작하기 어렵다
        sub 03h                             ; 5E30
        jp z,elev_wait_set                  ; 5E32  대기 시간을 넣는다
        jp nc,L_5E3A                        ; 5E35
        neg                                 ; 5E38
L_5E3A:
        cp 03h                              ; 5E3A
        jp nc,elev_wait_set                 ; 5E3C
        call rnd                            ; 5E3F  난수 한 바이트
        and 0fh                             ; 5E42
        add a,05h                           ; 5E44
        ld b,a                              ; 5E46

; 대기 시간을 넣는다
elev_wait_set:
        ld (hl),b                           ; 5E47
        ret                                 ; 5E48

; 위 한계에서 멈추고 아래로 방향을 바꾼다
elev_hit_top:
        ld a,l                              ; 5E49
        add a,(ix+EDR_SPEED)                ; 5E4A  지금 속도
        ld (ix+EDR_SPEED),a                 ; 5E4D
        add hl,bc                           ; 5E50
        ld (ix+EDR_POSL),l                  ; 5E51  지금 높이
        ld (ix+EDR_POSH),h                  ; 5E54  지금 높이의 위 바이트
        ld hl,(edraw_ctl)                   ; 5E57  처리 중인 엘리베이터의 조종값 주소
        ld (hl),0feh                        ; 5E5A
        inc hl                              ; 5E5C
        ld (hl),00h                         ; 5E5D
        ret                                 ; 5E5F

; 아래 한계에서 멈추고 위로 방향을 바꾼다
elev_hit_bottom:
        ld a,(ix+EDR_SPEED)                 ; 5E60  지금 속도
        sub l                               ; 5E63
        ld (ix+EDR_SPEED),a                 ; 5E64
        ld (ix+EDR_POSL),e                  ; 5E67  지금 높이
        ld (ix+EDR_POSH),d                  ; 5E6A  지금 높이의 위 바이트
        ld hl,(edraw_ctl)                   ; 5E6D  처리 중인 엘리베이터의 조종값 주소
        ld (hl),02h                         ; 5E70
        inc hl                              ; 5E72
        ld (hl),00h                         ; 5E73
        ret                                 ; 5E75

;------------------------------------------------------------------------------
; 지금 화면을 기준으로 움직일 수 있는 범위를 구한다(HL = 아래 한계, DE = 위 한계)
;   엘리베이터는 화면에서 두 층쯤 벗어난 곳까지만 다닌다. 멀리 있으면 화면 쪽으로 따라온다.
;   쓰는 곳: elev_step
elev_limits:
        ld hl,(scroll_bottom)               ; 5E76  화면 맨 아래의 건물 높이
        ld a,(edraw_idx)                    ; 5E79  처리 중인 엘리베이터 번호
        or a                                ; 5E7C
        jp z,elev_limits_0                  ; 5E7D  0번(7번과 짝)
        cp 03h                              ; 5E80
        jr nz,elev_limits_std               ; 5E82  3번(8~10번과 짝)
        ; 화면이 18층보다 위에 있으면 10번 엘리베이터를 기준으로 삼는다
        ld a,h                              ; 5E84
        cp 03h                              ; 5E85
        jr nz,L_5E8C                        ; 5E87
        ld a,l                              ; 5E89
        cp 60h                              ; 5E8A
L_5E8C:
        jp nc,elev_limits_3top              ; 5E8C  3번의 위쪽 구간: 10번의 범위를 3번의 높이로 바꾼다

; 보통 엘리베이터
elev_limits_std:
        ld d,(ix+EDR_MINH)                  ; 5E8F  위와 같은 값의 위 바이트
        ld e,(ix+EDR_MINL)                  ; 5E92  다닐 수 있는 가장 낮은 자리
        ex de,hl                            ; 5E95
        ld bc,0060h                         ; 5E96
        add hl,bc                           ; 5E99
        ld a,l                              ; 5E9A
        sub e                               ; 5E9B
        ld a,h                              ; 5E9C
        sbc a,d                             ; 5E9D
        jp p,L_5EA2                         ; 5E9E
        ex de,hl                            ; 5EA1
L_5EA2:
        ld d,(ix+EDR_MAXH)                  ; 5EA2  위와 같은 값의 위 바이트
        ld e,(ix+EDR_MAXL)                  ; 5EA5  다닐 수 있는 가장 높은 자리
        ld a,l                              ; 5EA8
        sub e                               ; 5EA9
        ld a,h                              ; 5EAA
        sbc a,d                             ; 5EAB
        jp p,L_5EB0                         ; 5EAC
        ex de,hl                            ; 5EAF
L_5EB0:
        ld hl,0ffa0h                        ; 5EB0  -96화소(두 층)
        add hl,de                           ; 5EB3
        push hl                             ; 5EB4
        ld hl,(scroll_bottom)               ; 5EB5  화면 맨 아래의 건물 높이
        ld de,00c0h                         ; 5EB8
        ld a,(ix+EDR_DBL)                   ; 5EBB  2단인지
        or a                                ; 5EBE
        jr z,elev_limits_top                ; 5EBF  위 한계
        ld de,0120h                         ; 5EC1  2단이면 두 층 더 위까지

; 위 한계
elev_limits_top:
        add hl,de                           ; 5EC4
        ld d,(ix+EDR_MAXH)                  ; 5EC5  위와 같은 값의 위 바이트
        ld e,(ix+EDR_MAXL)                  ; 5EC8  다닐 수 있는 가장 높은 자리
        ld a,l                              ; 5ECB
        sub e                               ; 5ECC
        ld a,h                              ; 5ECD
        sbc a,d                             ; 5ECE
        jp p,L_5ED3                         ; 5ECF
        ex de,hl                            ; 5ED2
L_5ED3:
        pop hl                              ; 5ED3
        ret                                 ; 5ED4

; 3번의 위쪽 구간: 10번의 범위를 3번의 높이로 바꾼다
elev_limits_3top:
        ld de,03f0h                         ; 5ED5
        ld a,l                              ; 5ED8
        sub e                               ; 5ED9
        ld a,h                              ; 5EDA
        sbc a,d                             ; 5EDB
        jp p,L_5EE0                         ; 5EDC
        ex de,hl                            ; 5EDF
L_5EE0:
        ld de,0fca0h                        ; 5EE0
        add hl,de                           ; 5EE3
        push hl                             ; 5EE4
        ld hl,(scroll_bottom)               ; 5EE5  화면 맨 아래의 건물 높이
        ld de,0540h                         ; 5EE8
        ld a,l                              ; 5EEB
        sub e                               ; 5EEC
        ld a,h                              ; 5EED
        sbc a,d                             ; 5EEE
        jp p,L_5EF3                         ; 5EEF
        ex de,hl                            ; 5EF2
L_5EF3:
        ld hl,0fd90h                        ; 5EF3
        add hl,de                           ; 5EF6
        ex de,hl                            ; 5EF7
        pop hl                              ; 5EF8
        ret                                 ; 5EF9

; 0번: 7번이 갈 수 있는 범위까지 함께 따진다
elev_limits_0:
        ld d,(ix+EDR_MINH)                  ; 5EFA  위와 같은 값의 위 바이트
        ld e,(ix+EDR_MINL)                  ; 5EFD  다닐 수 있는 가장 낮은 자리
        ld bc,0ffe0h                        ; 5F00
        add hl,bc                           ; 5F03
        ld a,l                              ; 5F04
        sub e                               ; 5F05
        ld a,h                              ; 5F06
        sbc a,d                             ; 5F07
        jp p,L_5F0C                         ; 5F08
        ex de,hl                            ; 5F0B
L_5F0C:
        ex de,hl                            ; 5F0C
        ld h,(ix+EDR_MAXH)                  ; 5F0D  위와 같은 값의 위 바이트
        ld l,(ix+EDR_MAXL)                  ; 5F10  다닐 수 있는 가장 높은 자리
        ld bc,0ffa0h                        ; 5F13
        add hl,bc                           ; 5F16
        ld a,l                              ; 5F17
        sub e                               ; 5F18
        ld a,h                              ; 5F19
        sbc a,d                             ; 5F1A
        jp p,L_5F1F                         ; 5F1B
        ex de,hl                            ; 5F1E
L_5F1F:
        push de                             ; 5F1F
        ld hl,(scroll_bottom)               ; 5F20  화면 맨 아래의 건물 높이
        ld de,0120h                         ; 5F23
        jp elev_limits_top                  ; 5F26  위 한계

;------------------------------------------------------------------------------
; 통로마다의 세로 스크롤 값 = 화면 스크롤 + 엘리베이터 높이
;   쓰는 곳: edraw_init_pos, elevs_move
shaft_scroll_calc:
        ld a,(scroll_colval)                ; 5F29  타일맵 세로 스크롤 레지스터에 줄 값
        ld c,a                              ; 5F2C
        ld ix,elevdraw                      ; 5F2D  엘리베이터 그리기 상태 11대분
        ld hl,shaft_scroll                  ; 5F31  엘리베이터 통로 7개의 세로 스크롤 값
        ld de,0015h                         ; 5F34
        ld b,07h                            ; 5F37
L_5F39:
        ld a,(ix+EDR_POSL)                  ; 5F39  지금 높이
        add a,c                             ; 5F3C
        ld (hl),a                           ; 5F3D
        inc hl                              ; 5F3E
        add ix,de                           ; 5F3F
        djnz L_5F39                         ; 5F41
        ret                                 ; 5F43

;------------------------------------------------------------------------------
; 한 대의 새로 드러난 줄을 다시 그린다
;   쓰는 곳: elevs_move_draw
elev_redraw:
        call edraw_clip_top                 ; 5F44  화면 위쪽 경계를 갱신하고, 바뀐 타일 줄을 구한다
        call edraw_clip_bottom              ; 5F47  화면 아래쪽 경계를 갱신한다
        ld h,(ix+EDR_CLIPTH)                ; 5F4A  위와 같은 값의 위 바이트
        ld l,(ix+EDR_CLIPT)                 ; 5F4D  화면 위 끝과 통로 위 끝 가운데 낮은 쪽
        ld d,(ix+EDR_CLIPBH)                ; 5F50
        ld e,(ix+EDR_CLIPB)                 ; 5F53  화면 아래 끝과 통로 아래 끝 가운데 높은 쪽
        xor a                               ; 5F56
        sbc hl,de                           ; 5F57
        jp nc,elev_redraw_vis               ; 5F59  화면과 겹친다
        ld a,(ix+EDR_SHOWN)                 ; 5F5C  화면에 보이는지
        or a                                ; 5F5F
        ret z                               ; 5F60  이미 안 보였으면 할 일 없음
        ; 방금 화면 밖으로 나갔다: 남은 줄을 지운다
        dec (ix+EDR_SHOWN)                  ; 5F61
        ld a,(edraw_row)                    ; 5F64  엘리베이터 그리기 임시값: 화면 줄
        ld d,a                              ; 5F67
        push de                             ; 5F68
        call edraw_erase_row                ; 5F69  한 줄을 비운다
        pop de                              ; 5F6C
        ld a,(edraw_cnt)                    ; 5F6D  엘리베이터 그리기 임시값: 남은 줄 수
        cp d                                ; 5F70
        ret z                               ; 5F71
        jp edraw_erase_row                  ; 5F72

; 보이는 엘리베이터
elev_redraw_vis:
        ld a,(ix+EDR_SHOWN)                 ; 5F75  화면에 보이는지
        or a                                ; 5F78
        jp z,elev_redraw_new                ; 5F79  방금 화면에 들어왔다
        call edraw_row_top                  ; 5F7C  위쪽 줄이 바뀌었으면 그리거나 지운다
        call edraw_row_bottom               ; 5F7F  아래쪽 줄이 바뀌었으면 그리거나 지운다
        ret                                 ; 5F82

; 방금 화면에 들어왔다
elev_redraw_new:
        inc (ix+EDR_SHOWN)                  ; 5F83  화면에 보이는지
        ld d,(ix+EDR_TROW)                  ; 5F86  그릴 범위 위쪽의 타일 줄
        call edraw_put_row                  ; 5F89  한 줄을 그린다
        ld d,(ix+EDR_BROW)                  ; 5F8C  그릴 범위 아래쪽의 타일 줄
        cp (ix+EDR_TROW)                    ; 5F8F
        ret z                               ; 5F92
        jp edraw_put_row                    ; 5F93

;------------------------------------------------------------------------------
; 화면 위쪽 경계를 갱신하고, 바뀐 타일 줄을 구한다
;   쓰는 곳: elev_redraw
edraw_clip_top:
        ld hl,(scroll_top)                  ; 5F96  화면 맨 위의 건물 높이
        ld b,h                              ; 5F99
        ld c,l                              ; 5F9A
        ld d,(ix+EDR_TOPH)                  ; 5F9B  통로 위 끝의 위 바이트
        ld e,(ix+EDR_TOPL)                  ; 5F9E  통로 위 끝
        xor a                               ; 5FA1
        sbc hl,de                           ; 5FA2
        jp nc,L_5FA9                        ; 5FA4
        ld d,b                              ; 5FA7
        ld e,c                              ; 5FA8
L_5FA9:
        ld h,(ix+EDR_CLIPTH)                ; 5FA9  위와 같은 값의 위 바이트
        ld l,(ix+EDR_CLIPT)                 ; 5FAC  화면 위 끝과 통로 위 끝 가운데 낮은 쪽
        ld (ix+EDR_CLIPTH),d                ; 5FAF
        ld (ix+EDR_CLIPT),e                 ; 5FB2
        ex de,hl                            ; 5FB5
        xor a                               ; 5FB6
        sbc hl,de                           ; 5FB7
        ld a,(ix+EDR_TROW)                  ; 5FB9  그릴 범위 위쪽의 타일 줄
        ld (edraw_row),a                    ; 5FBC  엘리베이터 그리기 임시값: 화면 줄
        ld a,l                              ; 5FBF
        add a,(ix+EDR_TFINE)                ; 5FC0  그릴 범위 위쪽의 화소 나머지
        sub (ix+EDR_SPEED)                  ; 5FC3  지금 속도
        ld (ix+EDR_TFINE),a                 ; 5FC6
        jp m,edraw_top_down                 ; 5FC9  한 줄 내려감
        sub 08h                             ; 5FCC
        ret c                               ; 5FCE
        ld (ix+EDR_TFINE),a                 ; 5FCF
        inc (ix+EDR_TROW)                   ; 5FD2
        ret                                 ; 5FD5

; 한 줄 내려감
edraw_top_down:
        add a,08h                           ; 5FD6
        ld (ix+EDR_TFINE),a                 ; 5FD8  그릴 범위 위쪽의 화소 나머지
        dec (ix+EDR_TROW)                   ; 5FDB  그릴 범위 위쪽의 타일 줄
        ret                                 ; 5FDE

;------------------------------------------------------------------------------
; 화면 아래쪽 경계를 갱신한다
;   쓰는 곳: elev_redraw
edraw_clip_bottom:
        ld hl,(scroll_bottom)               ; 5FDF  화면 맨 아래의 건물 높이
        ld b,h                              ; 5FE2
        ld c,l                              ; 5FE3
        ld d,(ix+EDR_BOTH)                  ; 5FE4  통로 아래 끝의 위 바이트
        ld e,(ix+EDR_BOTL)                  ; 5FE7  통로 아래 끝
        xor a                               ; 5FEA
        sbc hl,de                           ; 5FEB
        jp c,L_5FF2                         ; 5FED
        ld d,b                              ; 5FF0
        ld e,c                              ; 5FF1
L_5FF2:
        ld h,(ix+EDR_CLIPBH)                ; 5FF2  위와 같은 값의 위 바이트
        ld l,(ix+EDR_CLIPB)                 ; 5FF5  화면 아래 끝과 통로 아래 끝 가운데 높은 쪽
        ld (ix+EDR_CLIPBH),d                ; 5FF8
        ld (ix+EDR_CLIPB),e                 ; 5FFB
        ex de,hl                            ; 5FFE
        xor a                               ; 5FFF
        sbc hl,de                           ; 6000
        ld a,(ix+EDR_BROW)                  ; 6002  그릴 범위 아래쪽의 타일 줄
        ld (edraw_cnt),a                    ; 6005  엘리베이터 그리기 임시값: 남은 줄 수
        ld a,l                              ; 6008
        add a,(ix+EDR_BFINE)                ; 6009  그릴 범위 아래쪽의 화소 나머지
        sub (ix+EDR_SPEED)                  ; 600C  지금 속도
        ld (ix+EDR_BFINE),a                 ; 600F
        jp m,edraw_bot_down                 ; 6012  한 줄 내려감
        sub 08h                             ; 6015
        ret c                               ; 6017
        ld (ix+EDR_BFINE),a                 ; 6018
        inc (ix+EDR_BROW)                   ; 601B
        ret                                 ; 601E

; 한 줄 내려감
edraw_bot_down:
        add a,08h                           ; 601F
        ld (ix+EDR_BFINE),a                 ; 6021  그릴 범위 아래쪽의 화소 나머지
        dec (ix+EDR_BROW)                   ; 6024  그릴 범위 아래쪽의 타일 줄
        ret                                 ; 6027

;------------------------------------------------------------------------------
; 위쪽 줄이 바뀌었으면 그리거나 지운다
;   쓰는 곳: elev_redraw_vis
edraw_row_top:
        ld a,(edraw_row)                    ; 6028  엘리베이터 그리기 임시값: 화면 줄
        ld d,(ix+EDR_TROW)                  ; 602B  그릴 범위 위쪽의 타일 줄
        cp d                                ; 602E
        ret z                               ; 602F
        jp m,edraw_put_row                  ; 6030  한 줄을 그린다

;------------------------------------------------------------------------------
; 한 줄(타일 3개)을 비운다
;   쓰는 곳: elev_redraw, edraw_row_bottom
edraw_erase_row:
        ld c,a                              ; 6033
        ld a,(edraw_idx)                    ; 6034  처리 중인 엘리베이터 번호
        ld b,a                              ; 6037
        call edraw_addr                     ; 6038  엘리베이터 B, 줄 C 의 화면 메모리 주소를 목록에 넣는다
        ld hl,(edraw_ptr)                   ; 603B  엘리베이터 타일 목록의 쓰기 위치
        ld (hl),00h                         ; 603E
        inc hl                              ; 6040
        ld (hl),00h                         ; 6041
        inc hl                              ; 6043
        ld (hl),00h                         ; 6044
        inc hl                              ; 6046
        ld (edraw_ptr),hl                   ; 6047
        ret                                 ; 604A

;------------------------------------------------------------------------------
; 한 줄을 그린다
;   쓰는 곳: elev_redraw_new, edraw_row_top, edraw_row_bottom
edraw_put_row:
        ld c,d                              ; 604B
        ld a,(edraw_idx)                    ; 604C  처리 중인 엘리베이터 번호
        ld b,a                              ; 604F
        call edraw_addr                     ; 6050  엘리베이터 B, 줄 C 의 화면 메모리 주소를 목록에 넣는다
        ld b,(ix+EDR_DBL)                   ; 6053  2단인지
        call edraw_tiles                    ; 6056  줄 번호에 맞는 타일 3개를 고른다
        ret                                 ; 6059

;------------------------------------------------------------------------------
; 아래쪽 줄이 바뀌었으면 그리거나 지운다
;   쓰는 곳: elev_redraw_vis
edraw_row_bottom:
        ld a,(edraw_cnt)                    ; 605A  엘리베이터 그리기 임시값: 남은 줄 수
        ld d,(ix+EDR_BROW)                  ; 605D  그릴 범위 아래쪽의 타일 줄
        cp d                                ; 6060
        ret z                               ; 6061
        jp p,edraw_put_row                  ; 6062  한 줄을 그린다
        jp edraw_erase_row                  ; 6065  한 줄을 비운다

;------------------------------------------------------------------------------
; 엘리베이터 B, 줄 C 의 화면 메모리 주소를 목록에 넣는다
;   쓰는 곳: edraw_all, edraw_erase_row, edraw_put_row
edraw_addr:
        push bc                             ; 6068
        ld hl,tbl_edraw_base                ; 6069  엘리베이터 0~10 의 화면 메모리 기준값
        ld d,00h                            ; 606C
        ld e,b                              ; 606E
        add hl,de                           ; 606F
        add hl,de                           ; 6070
        ld e,(hl)                           ; 6071
        inc hl                              ; 6072
        ld d,(hl)                           ; 6073
        ld h,c                              ; 6074
        xor a                               ; 6075
        sra h                               ; 6076
        rra                                 ; 6078
        sra h                               ; 6079
        rra                                 ; 607B
        sra h                               ; 607C
        rra                                 ; 607E
        ld l,a                              ; 607F
        ex de,hl                            ; 6080
        xor a                               ; 6081
        sbc hl,de                           ; 6082
        ld a,h                              ; 6084
        and 03h                             ; 6085
        add a,0cch                          ; 6087  타일맵 2 의 끝(CC00h)에서 거꾸로 센다
        ld h,a                              ; 6089
        ex de,hl                            ; 608A
        ld hl,(edraw_ptr)                   ; 608B  엘리베이터 타일 목록의 쓰기 위치
        ld (hl),d                           ; 608E
        inc hl                              ; 608F
        ld (hl),e                           ; 6090
        inc hl                              ; 6091
        ld (edraw_ptr),hl                   ; 6092
        pop bc                              ; 6095
        ret                                 ; 6096

;------------------------------------------------------------------------------
; 엘리베이터 0~10 의 화면 메모리 기준값
tbl_edraw_base:
        dw 0182h,0186h,018ah,018eh          ; 6097
        dw 0192h,0196h,019ah,0282h          ; 609F
        dw 004eh,008eh,018eh                ; 60A7

;------------------------------------------------------------------------------
; 줄 번호에 맞는 타일 3개를 고른다
;   쓰는 곳: edraw_all, edraw_put_row
edraw_tiles:
        ld d,07h                            ; 60AD  1단은 7줄
        ld a,c                              ; 60AF
        dec b                               ; 60B0
        jp nz,L_60B8                        ; 60B1
        ; 2단은 19줄. 표의 12번째 줄부터 쓴다
        ld d,13h                            ; 60B4
        add a,0ch                           ; 60B6
L_60B8:
        ld hl,tbl_edraw_tiles+76            ; 60B8  바닥보다 아래: 줄이 없는 빈 통로
        or a                                ; 60BB
        jp m,L_60CF                         ; 60BC
        ld hl,tbl_edraw_tiles+28            ; 60BF  천장보다 위: 줄이 있는 통로
        cp d                                ; 60C2
        jp nc,L_60CF                        ; 60C3
        ld h,00h                            ; 60C6
        add a,a                             ; 60C8
        add a,a                             ; 60C9
        ld l,a                              ; 60CA
        ld de,tbl_edraw_tiles               ; 60CB
        add hl,de                           ; 60CE
L_60CF:
        ld de,(edraw_ptr)                   ; 60CF  엘리베이터 타일 목록의 쓰기 위치
        ldi                                 ; 60D3
        ldi                                 ; 60D5
        ldi                                 ; 60D7
        ld (edraw_ptr),de                   ; 60D9
        ret                                 ; 60DD

;------------------------------------------------------------------------------
; 엘리베이터 한 줄의 타일 3개와 채움 0. 1단은 처음 7줄, 2단은 13번째 줄부터 19줄
tbl_edraw_tiles:
        db 3ah,0fch,38h,00h                 ; 60DE  바닥판
        db 3bh,3bh,3bh,00h                  ; 60E2
        db 3bh,3bh,3bh,00h                  ; 60E6
        db 3bh,3bh,3bh,00h                  ; 60EA
        db 3bh,3bh,3bh,00h                  ; 60EE
        db 3bh,3bh,3bh,00h                  ; 60F2
        db 3eh,3dh,3ch,00h                  ; 60F6  천장판
        db 3fh,37h,3fh,00h                  ; 60FA  줄이 지나가는 통로
        db 3fh,37h,3fh,00h                  ; 60FE
        db 3fh,37h,3fh,00h                  ; 6102
        db 3fh,37h,3fh,00h                  ; 6106
        db 3fh,37h,3fh,00h                  ; 610A
        db 3ah,0fch,38h,00h                 ; 610E  2단의 바닥판
        db 3bh,3bh,3bh,00h                  ; 6112
        db 3bh,3bh,3bh,00h                  ; 6116
        db 3bh,3bh,3bh,00h                  ; 611A
        db 3bh,3bh,3bh,00h                  ; 611E
        db 3bh,3bh,3bh,00h                  ; 6122
        db 3eh,3dh,3ch,00h                  ; 6126  2단의 천장판
        db 3fh,3fh,3fh,00h                  ; 612A  빈 통로

;------------------------------------------------------------------------------
; 속도를 더해 층과 높이를 갱신한다
;   쓰는 곳: elevs_move_draw
elevs_advance:
        ld hl,elev                          ; 612E  엘리베이터 11대
        ld de,elevdraw_speed0               ; 6131  첫 엘리베이터의 실제 속도 칸
        ld b,0bh                            ; 6134
L_6136:
        push bc                             ; 6136
        ld a,(de)                           ; 6137
        add a,(hl)                          ; 6138
        ld (hl),a                           ; 6139
        jp m,elevs_advance_dn               ; 613A  0 밑으로 내려가면 층 - 1
        sub 30h                             ; 613D  한 층(48화소)을 넘으면 층 + 1
        jp c,L_6146                         ; 613F
        ld (hl),a                           ; 6142
        inc hl                              ; 6143
        inc (hl)                            ; 6144
L_6145:
        dec hl                              ; 6145
L_6146:
        ld bc,0008h                         ; 6146
        add hl,bc                           ; 6149
        ex de,hl                            ; 614A
        ld bc,0015h                         ; 614B
        add hl,bc                           ; 614E
        ex de,hl                            ; 614F
        pop bc                              ; 6150
        djnz L_6136                         ; 6151
        ret                                 ; 6153

; 0 밑으로 내려가면 층 - 1
elevs_advance_dn:
        add a,30h                           ; 6154
        ld (hl),a                           ; 6156
        inc hl                              ; 6157
        dec (hl)                            ; 6158
        jp L_6145                           ; 6159

;------------------------------------------------------------------------------
; 화면 주사 때 통로 스크롤과 타일을 옮긴다
;   쓰는 곳: vbl_mode5
elev_vbl:
        call shaft_scroll_vbl               ; 615C  통로마다 세 열씩 스크롤 값을 넣는다
        call elev_tiles_vbl                 ; 615F  타일 목록을 화면 메모리에 옮긴다
        ret                                 ; 6162

;------------------------------------------------------------------------------
; 통로마다 세 열씩 스크롤 값을 넣는다
;   쓰는 곳: edraw_init_pos, elev_vbl
shaft_scroll_vbl:
        ld hl,COLSCR+042h                   ; 6163  열 스크롤 +42
        ld de,shaft_scroll                  ; 6166  엘리베이터 통로 7개의 세로 스크롤 값
        ld b,07h                            ; 6169
L_616B:
        ld a,(de)                           ; 616B
        ld (hl),a                           ; 616C
        inc hl                              ; 616D
        ld (hl),a                           ; 616E
        inc hl                              ; 616F
        ld (hl),a                           ; 6170
        inc hl                              ; 6171
        inc hl                              ; 6172
        inc de                              ; 6173
        djnz L_616B                         ; 6174
        ret                                 ; 6176

;------------------------------------------------------------------------------
; 타일 목록을 화면 메모리에 옮긴다
;   쓰는 곳: edraw_all, elev_vbl
elev_tiles_vbl:
        ld hl,elev_tilelist                 ; 6177  엘리베이터를 다시 그릴 타일 목록
L_617A:
        ld a,(hl)                           ; 617A
        or a                                ; 617B
        ret z                               ; 617C
        ld d,a                              ; 617D
        inc hl                              ; 617E
        ld e,(hl)                           ; 617F
        inc hl                              ; 6180
        ldi                                 ; 6181
        ldi                                 ; 6183
        ldi                                 ; 6185
        jp L_617A                           ; 6187

;==============================================================================
; 인물 스프라이트
;==============================================================================

;------------------------------------------------------------------------------
; 인물 한 명의 스프라이트를 놓는다
;   쓰는 곳: player_update, enemies_update
actor_draw:
        ld a,(ix+ACT_MOTION)                ; 618A  동작
        inc a                               ; 618D
        jr z,actor_hide                     ; 618E  없는 사람
        call actor_screen_y                 ; 6190  발의 화면 높이를 구한다
        ld a,h                              ; 6193
        or a                                ; 6194
        jp nz,actor_offscreen               ; 6195  화면 밖
        ld a,l                              ; 6198
        cp 18h                              ; 6199
        jp c,actor_offscreen                ; 619B
        cp 0e8h                             ; 619E
        jp nc,actor_offscreen               ; 61A0
        ld a,l                              ; 61A3
        ld (ix+ACT_SCRBOT),a                ; 61A4  화면 아래 y
        add a,(ix+ACT_TOP)                  ; 61A7  머리 높이
        sub (ix+ACT_FEET)                   ; 61AA  층 바닥에서 발까지의 높이
        ld (ix+ACT_SCRTOP),a                ; 61AD  화면 위 y
        push hl                             ; 61B0
        call actor_frame                    ; 61B1  그림표에서 이 사람의 그림을 찾는다
        pop hl                              ; 61B4
        ld b,l                              ; 61B5
        ld hl,(overlay_spr)                 ; 61B6  에스컬레이터 덮개 스프라이트 주소
        call actor_put_sprite               ; 61B9  그림표에서 스프라이트 하나를 꺼내 놓는다
        call actor_put_sprite               ; 61BC
        call player_document                ; 61BF  문서를 가지고 나온 직후에는 문서를 든 그림으로 바꾼다
        ret                                 ; 61C2

; 화면 밖으로 나간 사람은 없앤다(적은 이렇게 사라졌다가 다시 나온다)
actor_offscreen:
        ld hl,(overlay_spr)                 ; 61C3  에스컬레이터 덮개 스프라이트 주소
        ld a,0ffh                           ; 61C6
        ld (hl),a                           ; 61C8
        ld de,0005h                         ; 61C9
        add hl,de                           ; 61CC
        ld (hl),a                           ; 61CD
        ld (ix+ACT_VIS),a                   ; 61CE  보임 상태
        ld (ix+ACT_MOTION),a                ; 61D1  동작
        ld (ix+ACT_TIMER),00h               ; 61D4  범용 시간
        ld a,(ix+ACT_LOC)                   ; 61D8  있는 곳
        cp 04h                              ; 61DB  에스컬레이터인가
        ret nz                              ; 61DD  에스컬레이터의 덮개도 없앤다
        ld hl,(actor_spr)                   ; 61DE  처리 중인 인물의 스프라이트 주소
        ld (hl),0ffh                        ; 61E1
        ret                                 ; 61E3

; 스프라이트 두 칸을 감춘다
actor_hide:
        ld hl,(overlay_spr)                 ; 61E4  에스컬레이터 덮개 스프라이트 주소
        ld a,0ffh                           ; 61E7
        ld (hl),a                           ; 61E9
        ld de,0005h                         ; 61EA
        add hl,de                           ; 61ED
        ld (hl),a                           ; 61EE
        ret                                 ; 61EF

;------------------------------------------------------------------------------
; 그림표에서 스프라이트 하나를 꺼내 놓는다
;   쓰는 곳: actor_draw
actor_put_sprite:
        ld a,(ix+ACT_VIS)                   ; 61F0  보임 상태
        ld (hl),a                           ; 61F3
        inc hl                              ; 61F4
        ld a,(de)                           ; 61F5
        add a,(ix+ACT_XL)                   ; 61F6  왼쪽 x
        ld (hl),a                           ; 61F9
        inc de                              ; 61FA
        inc hl                              ; 61FB
        ld a,(de)                           ; 61FC
        add a,b                             ; 61FD
        ld (hl),a                           ; 61FE
        inc de                              ; 61FF
        inc hl                              ; 6200
        ld (hl),c                           ; 6201
        ld a,(de)                           ; 6202
        or c                                ; 6203
        ld (hl),a                           ; 6204
        inc de                              ; 6205
        inc hl                              ; 6206
        ld a,(de)                           ; 6207
        ld (hl),a                           ; 6208
        inc de                              ; 6209
        inc hl                              ; 620A
        ret                                 ; 620B

;------------------------------------------------------------------------------
; 발의 화면 높이를 구한다
;   쓰는 곳: actor_draw
actor_screen_y:
        ld a,(ix+ACT_LOC)                   ; 620C  있는 곳
        dec a                               ; 620F
        jp z,actor_y_car                    ; 6210  엘리베이터 안
        dec a                               ; 6213
        jp z,actor_y_roof                   ; 6214  지붕 위
        ld b,(ix+ACT_FLOOR)                 ; 6217  층
        ld c,00h                            ; 621A
        ld d,(ix+ACT_FEET)                  ; 621C  층 바닥에서 발까지의 높이
        jp screen_y                         ; 621F  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다

; 엘리베이터 안
actor_y_car:
        call my_elev                        ; 6222  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld b,(iy+ELV_FLOOR)                 ; 6225  현재 층
        jp actor_y_elev                     ; 6228  엘리베이터 높이를 더한다

; 지붕 위
actor_y_roof:
        call my_elev                        ; 622B  이 사람이 탄 엘리베이터 구조체의 주소를 IY 에
        ld b,(iy+ELV_FLOOR)                 ; 622E  현재 층
        inc b                               ; 6231

; 엘리베이터 높이를 더한다
actor_y_elev:
        ld c,00h                            ; 6232
        ld a,(iy+ELV_OFS)                   ; 6234  층 바닥에서 떨어진 높이
        add a,(ix+ACT_FEET)                 ; 6237  층 바닥에서 발까지의 높이
        ld d,a                              ; 623A
        ld a,(ix+ACT_ELEV)                  ; 623B  타고 있는 엘리베이터 번호 또는 문 번호
        rla                                 ; 623E
        jp nc,screen_y                      ; 623F  건물 안의 높이를 화면 아래에서 잰 높이로 바꾼다
        dec b                               ; 6242
        dec b                               ; 6243
        jp screen_y                         ; 6244

;------------------------------------------------------------------------------
; 그림표에서 이 사람의 그림을 찾는다(DE = 표, C = 색)
;   쓰는 곳: actor_draw
actor_frame:
        ld a,(actor_no)                     ; 6247  처리 중인 인물 번호
        ld b,a                              ; 624A
        xor a                               ; 624B
        sub b                               ; 624C
        ld a,00h                            ; 624D
        rla                                 ; 624F
        rla                                 ; 6250
        add a,(ix+ACT_FACE)                 ; 6251  주인공은 0, 1줄, 적은 2, 3줄
        add a,a                             ; 6254
        add a,a                             ; 6255
        add a,a                             ; 6256
        add a,a                             ; 6257
        add a,(ix+ACT_FRAME)                ; 6258  그림 번호
        ld l,a                              ; 625B
        ld h,00h                            ; 625C
        add hl,hl                           ; 625E
        add hl,hl                           ; 625F
        add hl,hl                           ; 6260
        ld de,tbl_player_l                  ; 6261  주인공 그림표, 왼쪽을 볼 때
        add hl,de                           ; 6264
        ex de,hl                            ; 6265
        ld c,00h                            ; 6266  보통 색
        ld a,(actor_no)                     ; 6268  처리 중인 인물 번호
        or a                                ; 626B
        ret z                               ; 626C
        ld a,(ix+ACT_FRAME)                 ; 626D  그림 번호
        ; 두 칸을 나란히 쓰는 누운 그림
        cp 0dh                              ; 6270
        jr z,actor_flat                     ; 6272  완전히 사라지는 그림: 몸의 크기를 0 으로 한다
        ld a,(ix+ACT_LOC)                   ; 6274  있는 곳
        or a                                ; 6277  층 바닥인가
        jr z,L_627D                         ; 6278
        cp 04h                              ; 627A  에스컬레이터인가
        ret nz                              ; 627C
L_627D:
        ld a,(blackout)                     ; 627D  정전 남은 시간
        or a                                ; 6280
        jr nz,actor_dark                    ; 6281  정전 중
        ld a,(ix+ACT_FLOOR)                 ; 6283  층
        cp 10h                              ; 6286
        ret nc                              ; 6288
        cp 0bh                              ; 6289
        ret c                               ; 628B

; 어두운 층이나 정전 중의 적은 어두운 색으로 그린다
actor_dark:
        ld c,04h                            ; 628C
        ret                                 ; 628E

; 완전히 사라지는 그림: 몸의 크기를 0 으로 한다
actor_flat:
        ld a,(ix+ACT_XL)                    ; 628F  왼쪽 x
        ld (ix+ACT_XR),a                    ; 6292  오른쪽 x
        ld a,(ix+ACT_FEET)                  ; 6295  층 바닥에서 발까지의 높이
        ld (ix+ACT_TOP),a                   ; 6298  머리 높이
        ret                                 ; 629B

;------------------------------------------------------------------------------
; 문서를 가지고 나온 직후(48틱)에는 문서를 든 그림으로 바꾼다
;   쓰는 곳: actor_draw
player_document:
        ld a,(actor_no)                     ; 629C  처리 중인 인물 번호
        or a                                ; 629F
        ret nz                              ; 62A0
        ld a,(ix+ACT_SKILL)                 ; 62A1  적은 실력, 주인공은 문서를 든 그림을 보여 줄 남은 시간
        or a                                ; 62A4
        ret z                               ; 62A5
        ld hl,(overlay_spr)                 ; 62A6  에스컬레이터 덮개 스프라이트 주소
        ld de,0004h                         ; 62A9
        add hl,de                           ; 62AC
        ld a,(hl)                           ; 62AD
        sub 40h                             ; 62AE
        jr z,L_62BF                         ; 62B0
        dec a                               ; 62B2
        jr z,L_62C2                         ; 62B3
        dec a                               ; 62B5
        jr z,L_62C5                         ; 62B6
        dec a                               ; 62B8
        jr z,L_62C8                         ; 62B9
        dec a                               ; 62BB
        jr z,L_62CB                         ; 62BC
        ret                                 ; 62BE
L_62BF:
        ld (hl),08h                         ; 62BF
        ret                                 ; 62C1
L_62C2:
        ld (hl),30h                         ; 62C2
        ret                                 ; 62C4
L_62C5:
        ld (hl),7ah                         ; 62C5
        ret                                 ; 62C7
L_62C8:
        ld (hl),7bh                         ; 62C8
        ret                                 ; 62CA
L_62CB:
        ld (hl),7ch                         ; 62CB
        ret                                 ; 62CD

;------------------------------------------------------------------------------
; 이 사람이 탄 엘리베이터 구조체의 주소를 IY 에(다른 레지스터는 그대로)
;   쓰는 곳: player_screen_y, ai_leave_elev, actor_ride, body_vs_elev, body_floor_vs_elev, body_fall_shaft 외 15곳
my_elev:
        exx                                 ; 62CE
        ld a,(ix+ACT_ELEV)                  ; 62CF  타고 있는 엘리베이터 번호 또는 문 번호
        and 7fh                             ; 62D2
        add a,a                             ; 62D4
        add a,a                             ; 62D5
        add a,a                             ; 62D6
        ld d,00h                            ; 62D7
        ld e,a                              ; 62D9
        ld iy,elev                          ; 62DA  엘리베이터 11대
        add iy,de                           ; 62DE
        exx                                 ; 62E0
        ret                                 ; 62E1

;------------------------------------------------------------------------------
; 주인공 그림표, 왼쪽을 볼 때. 그림마다 (x 차이, y 차이, 속성, 그림 번호) 두 칸
;   그림 번호: 0 서기, 1 걷기, 2 앉기, 3 뛰기, 4 발차기, 5~8 추락과 에스컬레이터, 9 엎드리기, 0Ah~ 쓰러짐.
;   번호 14, 15 의 자리는 쓰이지 않는다. 개발자는 그 빈 16바이트에 코드를 숨겨 두었다.
tbl_player_l:
        db 0fbh,00h,00h,40h,0fbh,10h,00h,4eh ; 62E2
        db 0fbh,00h,00h,41h,0fah,10h,00h,4eh ; 62EA
        db 0fah,00h,00h,42h,00h,00h,00h,00h ; 62F2
        db 0fbh,0feh,00h,43h,0fbh,0eh,00h,4eh ; 62FA
        db 0fbh,00h,00h,49h,0fbh,10h,00h,4fh ; 6302
        db 0fch,00h,00h,44h,00h,00h,00h,00h ; 630A
        db 0fdh,00h,03h,44h,00h,00h,00h,00h ; 6312
        db 0fbh,08h,00h,45h,00h,00h,00h,00h ; 631A
        db 0fbh,08h,00h,46h,00h,00h,00h,00h ; 6322
        db 00h,00h,00h,00h,00h,00h,00h,00h  ; 632A
        db 0fdh,00h,00h,4ah,00h,00h,00h,00h ; 6332
        db 0fch,00h,00h,47h,00h,00h,00h,00h ; 633A
        db 0fch,00h,00h,48h,00h,00h,00h,00h ; 6342
        db 0fdh,00h,00h,4bh,00h,00h,00h,00h ; 634A

;------------------------------------------------------------------------------
; [숨은 코드] 그림표의 빈칸에 들어 있는 코드. 엘리베이터가 지하 바닥에 닿았는지 본다
;   4603h 에서 뛰어온다. 표의 한가운데라서 디스어셈블러가 자료로 보고 지나치기 쉽다.
;   쓰는 곳: ride_to_basement
hidden_basement1:
        ld a,(iy+ELV_OFS)                   ; 6352  층 바닥에서 떨어진 높이
        or a                                ; 6355
        ret z                               ; 6356  바닥에 딱 닿았으면 끝(부른 곳으로 돌아간다)
        ld a,(ix+ACT_LOC)                   ; 6357  있는 곳
        or a                                ; 635A  층 바닥인가
        jp hidden_basement2                 ; 635B  [숨은 코드] 이어지는 부분

;------------------------------------------------------------------------------
; 남은 4바이트. FD 7E 00 C9 (LD A,(IY+0) / RET) 인데 쓰이지 않는다
dead_frame1:
        db 0fdh,7eh,00h,0c9h                ; 635E

;------------------------------------------------------------------------------
; 주인공 그림표, 오른쪽을 볼 때
tbl_player_r:
        db 0feh,00h,01h,40h,0feh,10h,01h,4eh ; 6362
        db 0feh,00h,01h,41h,0ffh,10h,01h,4eh ; 636A
        db 0ffh,00h,01h,42h,00h,00h,00h,00h ; 6372
        db 0feh,0feh,01h,43h,0feh,0eh,01h,4eh ; 637A
        db 0feh,00h,01h,49h,0feh,10h,01h,4fh ; 6382
        db 0fdh,00h,01h,44h,00h,00h,00h,00h ; 638A
        db 0fch,00h,02h,44h,00h,00h,00h,00h ; 6392
        db 0feh,08h,01h,45h,00h,00h,00h,00h ; 639A
        db 0feh,08h,01h,46h,00h,00h,00h,00h ; 63A2
        db 00h,00h,00h,00h,00h,00h,00h,00h  ; 63AA
        db 0fch,00h,01h,4ah,00h,00h,00h,00h ; 63B2
        db 0fdh,00h,01h,47h,00h,00h,00h,00h ; 63BA
        db 0fdh,00h,01h,48h,00h,00h,00h,00h ; 63C2
        db 0fch,00h,01h,4bh,00h,00h,00h,00h ; 63CA

; [숨은 코드] 이어지는 부분. 엘리베이터 안이나 지붕에 있으면 계속 내려간다
hidden_basement2:
        jp nz,ride_basement_tick            ; 63D2  그동안의 한 틱
        ld a,(ix+ACT_FEET)                  ; 63D5  층 바닥에서 발까지의 높이
        cp 07h                              ; 63D8
        ret c                               ; 63DA  바닥에 섰으면 끝
        jp ride_basement_tick               ; 63DB

;------------------------------------------------------------------------------
; 남은 4바이트. DD 7E 03 D8 인데 쓰이지 않는다
dead_frame2:
        db 0ddh,7eh,03h,0d8h                ; 63DE

;------------------------------------------------------------------------------
; 적 그림표, 왼쪽을 볼 때
tbl_enemy_l:
        db 0fbh,00h,00h,50h,0fbh,10h,00h,5eh ; 63E2
        db 0fbh,00h,00h,51h,0fah,10h,00h,5eh ; 63EA
        db 0fah,00h,00h,52h,00h,00h,00h,00h ; 63F2
        db 0fbh,0feh,00h,53h,0fbh,0eh,00h,5eh ; 63FA
        db 0fbh,00h,00h,59h,0fbh,10h,00h,5fh ; 6402
        db 0fch,00h,00h,54h,00h,00h,00h,00h ; 640A
        db 0fdh,00h,03h,54h,00h,00h,00h,00h ; 6412
        db 0fbh,08h,00h,55h,00h,00h,00h,00h ; 641A
        db 0fbh,08h,00h,56h,00h,00h,00h,00h ; 6422
        db 0f6h,00h,00h,5dh,06h,00h,00h,5ch ; 642A
        db 0fdh,00h,00h,5ah,00h,00h,00h,00h ; 6432
        db 0fch,00h,00h,57h,00h,00h,00h,00h ; 643A
        db 0fch,00h,00h,58h,00h,00h,00h,00h ; 6442
        db 0fdh,00h,00h,5bh,00h,00h,00h,00h ; 644A

;------------------------------------------------------------------------------
; [찌꺼기] 그림 14, 15 의 자리. 팔레트의 첫 줄(01FF 0019 0000 016D 00A7 0053 000A)과 같은 값이 남아 있다
dead_frame3:
        db 0fah,01h,0ffh,00h,19h,00h,00h,01h,6dh,00h,0a7h,00h,53h,00h,0ah,00h ; 6452

;------------------------------------------------------------------------------
; 적 그림표, 오른쪽을 볼 때
tbl_enemy_r:
        db 0feh,00h,01h,50h,0feh,10h,01h,5eh ; 6462
        db 0feh,00h,01h,51h,0ffh,10h,01h,5eh ; 646A
        db 0ffh,00h,01h,52h,00h,00h,00h,00h ; 6472
        db 0feh,0feh,01h,53h,0feh,0eh,01h,5eh ; 647A
        db 0feh,00h,01h,59h,0feh,10h,01h,5fh ; 6482
        db 0fdh,00h,01h,54h,00h,00h,00h,00h ; 648A
        db 0fch,00h,02h,54h,00h,00h,00h,00h ; 6492
        db 0feh,08h,01h,55h,00h,00h,00h,00h ; 649A
        db 0feh,08h,01h,56h,00h,00h,00h,00h ; 64A2
        db 0fdh,00h,01h,5ch,0dh,00h,01h,5dh ; 64AA
        db 0fch,00h,01h,5ah,00h,00h,00h,00h ; 64B2
        db 0fdh,00h,01h,57h,00h,00h,00h,00h ; 64BA
        db 0fdh,00h,01h,58h,00h,00h,00h,00h ; 64C2
        db 0fch,00h,01h,5bh,00h,00h,00h,00h ; 64CA

;==============================================================================
; 소리: 본체가 직접 연주하는 배경음악
;==============================================================================

;------------------------------------------------------------------------------
; snd_request 의 곡을 대기열에 넣는다(FF 면 아무것도 안 함)
;   쓰는 곳: bgm_start, bgm_stop, set_skill_alarm, alarm_stop_bgm
snd_enqueue:
        ld a,(snd_request)                  ; 64D2  다음에 틀 배경음악
        cp 0ffh                             ; 64D5
        jr z,L_64FF                         ; 64D7
        ld b,a                              ; 64D9
        ld a,0ffh                           ; 64DA
        ld (snd_request),a                  ; 64DC
        ld a,(snd_rd)                       ; 64DF  배경음악 명령 대기열의 읽는 위치
        ld c,a                              ; 64E2
        ld a,(snd_wr)                       ; 64E3  배경음악 명령 대기열의 쓰는 위치
        inc a                               ; 64E6
        and 0fh                             ; 64E7
        cp c                                ; 64E9
        ; 대기열이 가득 차면 가장 오래된 것을 버린다
        jr nz,L_64ED                        ; 64EA
        inc c                               ; 64EC
L_64ED:
        ld l,a                              ; 64ED
        ld h,00h                            ; 64EE
        ld (snd_wr),a                       ; 64F0
        ld a,c                              ; 64F3
        and 0fh                             ; 64F4
        ld (snd_rd),a                       ; 64F6  배경음악 명령 대기열의 읽는 위치
        ld a,b                              ; 64F9
        ld bc,snd_queue                     ; 64FA  배경음악 명령 대기열
        add hl,bc                           ; 64FD
        ld (hl),a                           ; 64FE
L_64FF:
        ret                                 ; 64FF

;------------------------------------------------------------------------------
; [보호 장치 2] 검사합을 한 바이트 더한 다음, 바뀐 소리 칩 레지스터를 내보낸다
;   화면 주사 한 번에 한 바이트씩 0000h~5FFFh 를 더한다. 한 바퀴에 약 6분 50초가 걸린다.
;   쓰는 곳: irq_common
snd_output:
        ld hl,(chk2_ptr)                    ; 6500  둘째 검사합의 읽는 위치
        ld a,(chk2_sum)                     ; 6503  둘째 검사합의 누적값
        ld c,a                              ; 6506
        ld a,(hl)                           ; 6507
        xor l                               ; 6508  주소의 아래 바이트를 섞는다
        add a,c                             ; 6509
        ld (chk2_sum),a                     ; 650A
        inc hl                              ; 650D
        ld (chk2_ptr),hl                    ; 650E
        ld a,h                              ; 6511
        cp 60h                              ; 6512  6000h 에 닿았나
        jp nz,snd_ay_write                  ; 6514  판본 B 는 이 분기를 무조건 점프로 바꿔 검사를 막았다
        ld hl,0000h                         ; 6517
        ld (chk2_ptr),hl                    ; 651A
        ld hl,chk2_sum                      ; 651D
        ld a,(7ffah)                        ; 6520  정답 BDh
        nop                                 ; 6523
        xor (hl)                            ; 6524
        ld (hl),a                           ; 6525
        jp z,snd_ay_write                   ; 6526
        ld a,33h                            ; 6529  틀렸으면 표시를 남긴다. 효과는 한참 뒤, 전등이 다시 켜질 때 나타난다
        ld (tamper_rom),a                   ; 652B  둘째 검사에서 걸리면 33h
        ld a,24h                            ; 652E  보호칩에도 잘못된 명령(24h)을 보내 이상을 알린다
        rst 020h                            ; 6530  RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다

; 바뀐 레지스터만 0번 소리 칩에 쓴다
snd_ay_write:
        ld ix,snd_ch                        ; 6531  배경음악 채널 구조체
        ld hl,AY0_ADDR                      ; 6535  0번 소리 칩 레지스터 번호
        res 6,(ix+SND_REG7)                 ; 6538  7번(믹서)의 입출력 방향 비트는 늘 입력으로. 딥스위치가 여기 물려 있다
        res 7,(ix+SND_REG7)                 ; 653C
        ld b,00h                            ; 6540
        push ix                             ; 6542
        pop iy                              ; 6544
        ld e,(ix+SND_DIRTYLO)               ; 6546  바뀐 AY 레지스터 0~7
        ld d,(ix+SND_DIRTYHI)               ; 6549  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYLO),00h             ; 654C
        ld (ix+SND_DIRTYHI),00h             ; 6550
L_6554:
        srl d                               ; 6554
        rr e                                ; 6556
        jr nc,L_6561                        ; 6558
        ld a,(iy+SND_REG)                   ; 655A  AY 레지스터 값 16개
        ld (hl),b                           ; 655D
        inc hl                              ; 655E
        ld (hl),a                           ; 655F
        dec hl                              ; 6560
L_6561:
        inc iy                              ; 6561
        inc b                               ; 6563
        ld a,b                              ; 6564
        cp 10h                              ; 6565
        jr c,L_6554                         ; 6567
        ret                                 ; 6569

;------------------------------------------------------------------------------
; 대기열에서 곡 하나를 꺼낸다
;   쓰는 곳: irq_common
snd_dequeue:
        ld a,(snd_wr)                       ; 656A  배경음악 명령 대기열의 쓰는 위치
        ld b,a                              ; 656D
        ld a,(snd_rd)                       ; 656E  배경음악 명령 대기열의 읽는 위치
        cp b                                ; 6571
        jr z,L_6590                         ; 6572
        inc a                               ; 6574
        and 0fh                             ; 6575
        ld (snd_rd),a                       ; 6577
        ld hl,snd_queue                     ; 657A  배경음악 명령 대기열
        ld b,00h                            ; 657D
        ld c,a                              ; 657F
        add hl,bc                           ; 6580
        ld a,(hl)                           ; 6581
        cp 0ffh                             ; 6582  FF 명령은 표시만 하고 지나간다(그 표시를 읽는 곳이 없다)
        jr nz,L_658D                        ; 6584
        ld a,01h                            ; 6586
        ld (snd_ffcmd),a                    ; 6588  FF 명령을 받았다는 표시
        jr L_6590                           ; 658B
L_658D:
        call snd_start                      ; 658D  명령 번호로 곡을 찾아 채널에 건다
L_6590:
        ret                                 ; 6590

;------------------------------------------------------------------------------
; 명령 번호로 곡을 찾아 채널에 건다
;   쓰는 곳: snd_dequeue
snd_start:
        ld bc,0006h                         ; 6591
        ld hl,tbl_commands-6                ; 6594  명령 표의 한 칸 앞에서 시작
L_6597:
        ; 첫 번호가 더 큰 칸이 나올 때까지 간 다음 한 칸 되돌아온다
        add hl,bc                           ; 6597
        cp (hl)                             ; 6598
        jr nc,L_6597                        ; 6599
        ccf                                 ; 659B
        sbc hl,bc                           ; 659C
        ld b,(hl)                           ; 659E
        sub b                               ; 659F
        ld b,a                              ; 65A0
        inc hl                              ; 65A1
        ld a,(hl)                           ; 65A2
        cp b                                ; 65A3
        jr nc,L_65A8                        ; 65A4
        ld b,00h                            ; 65A6  범위를 넘는 번호는 첫 곡으로
L_65A8:
        inc hl                              ; 65A8
        ld e,(hl)                           ; 65A9
        inc hl                              ; 65AA
        ld d,(hl)                           ; 65AB
        push de                             ; 65AC
        inc hl                              ; 65AD
        ld e,(hl)                           ; 65AE
        inc hl                              ; 65AF
        ld d,(hl)                           ; 65B0
        ld a,d                              ; 65B1
        push de                             ; 65B2
        pop ix                              ; 65B3
        pop de                              ; 65B5
        ld h,00h                            ; 65B6
        ld l,b                              ; 65B8
        add hl,hl                           ; 65B9
        add hl,de                           ; 65BA
        ld c,(hl)                           ; 65BB
        inc hl                              ; 65BC
        ld b,(hl)                           ; 65BD
        ; 연주 중인 곡의 우선순위 숫자가 더 작으면 새 곡을 버린다
        ld a,(bc)                           ; 65BE
        and 1fh                             ; 65BF
        ld d,a                              ; 65C1
        ld a,(ix+SND_PRIO)                  ; 65C2  우선순위
        and 1fh                             ; 65C5
        cp d                                ; 65C7
        jr nc,snd_start_ok                  ; 65C8  새 곡의 머리 주소를 넣고 표시한다
        bit 1,(ix+SND_FLAGS)                ; 65CA  "연주 중" 인가
        jr nz,L_65DE                        ; 65CE

; 새 곡의 머리 주소를 넣고 표시한다
snd_start_ok:
        set 0,(ix+SND_FLAGS)                ; 65D0  "새 곡" 표시
        res 1,(ix+SND_FLAGS)                ; 65D4  "연주 중" 표시를 지움
        ld (ix+SND_HDRLO),c                 ; 65D8  곡 머리 주소
        ld (ix+SND_HDRHI),b                 ; 65DB
L_65DE:
        ret                                 ; 65DE

;------------------------------------------------------------------------------
; 채널을 진행시킨다(본체는 한 채널뿐)
;   쓰는 곳: irq_common
snd_channels:
        ld ix,snd_ch                        ; 65DF  배경음악 채널 구조체
        ld a,01h                            ; 65E3
L_65E5:
        ld (snd_chleft),a                   ; 65E5  음악 처리에서 남은 채널 수
        bit 0,(ix+SND_FLAGS)                ; 65E8  "새 곡" 인가
        jr z,L_6614                         ; 65EC
        ; 새 곡이면 머리 8바이트를 채널 구조체에 옮긴다
        push ix                             ; 65EE
        pop de                              ; 65F0
        inc de                              ; 65F1
        inc de                              ; 65F2
        inc de                              ; 65F3
        ld h,(ix+SND_HDRHI)                 ; 65F4  곡 머리 주소
        ld l,(ix+SND_HDRLO)                 ; 65F7
        ld bc,0008h                         ; 65FA
        ldir                                ; 65FD
        ld a,(ix+SND_NSEG)                  ; 65FF  마디 수
        ld (ix+SND_SEGLEFT),a               ; 6602  남은 마디 수
        ld (ix+SND_WAIT),01h                ; 6605  다음 줄까지 남은 시간
        set 1,(ix+SND_FLAGS)                ; 6609  "연주 중" 표시
        res 0,(ix+SND_FLAGS)                ; 660D  "새 곡" 표시를 지움
        call snd_clear                      ; 6611  채널의 레지스터와 변화 상태를 지운다
L_6614:
        bit 1,(ix+SND_FLAGS)                ; 6614  "연주 중" 인가
        jr z,L_661D                         ; 6618
        call snd_row                        ; 661A  곡의 다음 줄을 읽는다
L_661D:
        bit 1,(ix+SND_FLAGS)                ; 661D  "연주 중" 인가
        jr z,L_662F                         ; 6621
        ld a,(ix+SND_FXHI)                  ; 6623  음색 변화 표 주소
        and a                               ; 6626
        jr z,L_662C                         ; 6627
        call snd_fx                         ; 6629  곡에 딸린 음색 변화 최대 8개를 진행시킨다
L_662C:
        call snd_slides                     ; 662C  레지스터 16개의 미끄러짐을 진행시킨다
L_662F:
        ld b,00h                            ; 662F
        ld c,60h                            ; 6631
        add ix,bc                           ; 6633
        ld a,(snd_chleft)                   ; 6635  음악 처리에서 남은 채널 수
        dec a                               ; 6638
        jp nz,L_65E5                        ; 6639
        ret                                 ; 663C

;------------------------------------------------------------------------------
; 곡의 다음 줄을 읽는다
;   한 줄 = 길이(비트7 = 1), 그 뒤로 (종류+레지스터, 값 ...) 이 이어지고, 다음 길이에서 끝난다. 80h 는 마디의 끝.
;   쓰는 곳: snd_channels
snd_row:
        dec (ix+SND_WAIT)                   ; 663D  다음 줄까지 남은 시간
        jp nz,L_677E                        ; 6640
        ld l,(ix+SND_PTRLO)                 ; 6643  읽는 위치
        ld h,(ix+SND_PTRHI)                 ; 6646
        ld a,(hl)                           ; 6649
        cp 80h                              ; 664A  마디의 끝
        jr nz,snd_row_data                  ; 664C  줄의 자료를 읽어 레지스터 값에 넣는다
        ; 마디를 정해진 횟수만큼 되풀이한다
        ld a,0ffh                           ; 664E
        cp (ix+SND_SEGREP)                  ; 6650  마디 반복 횟수
        jr z,snd_repeat_seg                 ; 6653  같은 마디를 다시
        dec (ix+SND_SEGREP)                 ; 6655
        jr nz,snd_repeat_seg                ; 6658
        dec (ix+SND_SEGLEFT)                ; 665A  남은 마디 수
        jr nz,snd_next_seg                  ; 665D  다음 마디로
        ld a,0ffh                           ; 665F
        cp (ix+SND_REPEAT)                  ; 6661  전체 반복 횟수
        jr z,snd_loop                       ; 6664  곡을 처음부터 되풀이한다
        dec (ix+SND_REPEAT)                 ; 6666
        jr z,snd_finish                     ; 6669  곡이 끝났다

; 곡을 처음부터 되풀이한다
snd_loop:
        ld a,(ix+SND_NSEG)                  ; 666B  마디 수
        ld (ix+SND_SEGLEFT),a               ; 666E  남은 마디 수
        jr snd_next_seg                     ; 6671  다음 마디로

; 곡이 끝났다
snd_finish:
        res 1,(ix+SND_FLAGS)                ; 6673  "연주 중" 표시를 지움

; 다음 마디로
snd_next_seg:
        call snd_seg_info                   ; 6677  지금 마디의 자료 주소, 음색 변화 표, 반복 횟수를 꺼낸다
        ld (ix+SND_SEGREP),a                ; 667A  마디 반복 횟수
        ld (ix+SND_PTRHI),b                 ; 667D  읽는 위치
        ld (ix+SND_PTRLO),c                 ; 6680
        ld (ix+SND_FXHI),d                  ; 6683  음색 변화 표 주소
        ld (ix+SND_FXLO),e                  ; 6686
        jr L_6694                           ; 6689

; 같은 마디를 다시
snd_repeat_seg:
        call snd_seg_info                   ; 668B  지금 마디의 자료 주소, 음색 변화 표, 반복 횟수를 꺼낸다
        ld (ix+SND_PTRHI),b                 ; 668E  읽는 위치
        ld (ix+SND_PTRLO),c                 ; 6691
L_6694:
        ld (ix+SND_WAIT),01h                ; 6694  다음 줄까지 남은 시간
        call snd_clear                      ; 6698  채널의 레지스터와 변화 상태를 지운다
        jp L_677E                           ; 669B

; 줄의 자료를 읽어 레지스터 값에 넣는다
snd_row_data:
        and 7fh                             ; 669E
        ld (ix+SND_WAIT),a                  ; 66A0  다음 줄까지 남은 시간

; 항목 하나
snd_row_item:
        inc hl                              ; 66A3
        ld a,(hl)                           ; 66A4
        bit 7,a                             ; 66A5
        jp nz,snd_row_end                   ; 66A7  읽던 위치를 저장한다
        ld b,a                              ; 66AA
        and 0fh                             ; 66AB
        ld c,a                              ; 66AD
        ld a,b                              ; 66AE
        and 70h                             ; 66AF
        ld b,a                              ; 66B1
        push ix                             ; 66B2
        ld e,c                              ; 66B4
        ld d,00h                            ; 66B5
        add ix,de                           ; 66B7
        inc hl                              ; 66B9
        ld a,(hl)                           ; 66BA
        ld (ix+SND_REG),a                   ; 66BB  레지스터 값
        pop ix                              ; 66BE
        ld a,b                              ; 66C0
        srl a                               ; 66C1
        srl a                               ; 66C3
        srl a                               ; 66C5
        ld e,a                              ; 66C7
        ld d,00h                            ; 66C8
        ld iy,tbl_snd_item                  ; 66CA  항목 종류별 처리 주소
        add iy,de                           ; 66CE
        ld e,(iy+0)                         ; 66D0
        inc iy                              ; 66D3
        ld d,(iy+0)                         ; 66D5
        push de                             ; 66D8
        pop iy                              ; 66D9
        ld b,00h                            ; 66DB
        jp (iy)                             ; 66DD  종류별 처리로 간다

;------------------------------------------------------------------------------
; 종류 0: 값만 넣는다
snd_it_set:
        call snd_slide_addr                 ; 66DF  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 66E2
        jr z,L_66EA                         ; 66E4
        ld (iy+SLD_STATE),01h               ; 66E6  미끄러짐 상태
L_66EA:
        jr snd_item_mark                    ; 66EA  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 1, 5: 값을 넣고 조금씩 올린다
snd_it_up:
        call snd_slide_addr                 ; 66EC  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 66EF
        jr z,L_6703                         ; 66F1
        ld b,50h                            ; 66F3
        call snd_is_tone                    ; 66F5  음높이 레지스터면 16비트 표시를 붙인다
        ld (iy+SLD_STATE),b                 ; 66F8  미끄러짐 상태
        inc (iy+SLD_STATE)                  ; 66FB
        inc hl                              ; 66FE
        ld a,(hl)                           ; 66FF
        ld (iy+SLD_RATE),a                  ; 6700  빠르기
L_6703:
        jr snd_item_mark                    ; 6703  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 2, 6: 값을 넣고 조금씩 내린다
snd_it_down:
        call snd_slide_addr                 ; 6705  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 6708
        jr z,L_671C                         ; 670A
        ld b,40h                            ; 670C
        call snd_is_tone                    ; 670E  음높이 레지스터면 16비트 표시를 붙인다
        ld (iy+SLD_STATE),b                 ; 6711  미끄러짐 상태
        inc (iy+SLD_STATE)                  ; 6714
        inc hl                              ; 6717
        ld a,(hl)                           ; 6718
        ld (iy+SLD_RATE),a                  ; 6719  빠르기
L_671C:
        jr snd_item_mark                    ; 671C  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 3, 7: 16비트 값(음높이)을 넣는다
snd_it_word:
        inc hl                              ; 671E
        ld a,c                              ; 671F
        cp 0fh                              ; 6720  15번 뒤에는 자리가 없음
        jr z,L_6731                         ; 6722
        push ix                             ; 6724
        ld e,c                              ; 6726
        ld d,00h                            ; 6727
        add ix,de                           ; 6729
        ld a,(hl)                           ; 672B
        ld (ix+SND_REGHI),a                 ; 672C  바로 다음 AY 레지스터 값
        pop ix                              ; 672F
L_6731:
        call snd_slide_addr                 ; 6731  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 6734
        jr z,L_673C                         ; 6736
        ld (iy+SLD_STATE),81h               ; 6738  미끄러짐 상태
L_673C:
        ld b,80h                            ; 673C
        jr snd_item_mark                    ; 673E  바뀐 레지스터로 표시한다

;------------------------------------------------------------------------------
; 종류 4: 값을 넣고 표를 따라 바꾼다
snd_it_env:
        call snd_slide_addr                 ; 6740  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 6743
        jr z,snd_item_mark                  ; 6745  바뀐 레지스터로 표시한다
        ld b,60h                            ; 6747
        call snd_is_tone                    ; 6749  음높이 레지스터면 16비트 표시를 붙인다
        ld (iy+SLD_STATE),b                 ; 674C  미끄러짐 상태
        inc (iy+SLD_STATE)                  ; 674F
        inc hl                              ; 6752
        ld a,(hl)                           ; 6753
        ld (iy+SLD_RATE),a                  ; 6754  빠르기
        inc hl                              ; 6757
        ld a,(hl)                           ; 6758
        ld (iy+SLD_TABLO),a                 ; 6759  표를 읽는 위치
        inc hl                              ; 675C
        ld a,(hl)                           ; 675D
        ld (iy+SLD_TABHI),a                 ; 675E

; 바뀐 레지스터로 표시한다
snd_item_mark:
        ld a,b                              ; 6761
        or c                                ; 6762
        ld c,a                              ; 6763
        call snd_reg_mask                   ; 6764  레지스터 번호를 비트로 바꾼다
        ld a,(ix+SND_DIRTYLO)               ; 6767  바뀐 AY 레지스터 0~7
        or e                                ; 676A
        ld (ix+SND_DIRTYLO),a               ; 676B
        ld a,(ix+SND_DIRTYHI)               ; 676E  바뀐 AY 레지스터 8~15
        or d                                ; 6771
        ld (ix+SND_DIRTYHI),a               ; 6772
        jp snd_row_item                     ; 6775  항목 하나

; 읽던 위치를 저장한다
snd_row_end:
        ld (ix+SND_PTRHI),h                 ; 6778  읽는 위치
        ld (ix+SND_PTRLO),l                 ; 677B
L_677E:
        ret                                 ; 677E

;------------------------------------------------------------------------------
; 항목 종류별 처리 주소
tbl_snd_item:
        dw snd_it_set                       ; 677F  종류 0: 값만 넣는다
        dw snd_it_up                        ; 6781  종류 1, 5: 값을 넣고 조금씩 올린다
        dw snd_it_down                      ; 6783  종류 2, 6: 값을 넣고 조금씩 내린다
        dw snd_it_word                      ; 6785  종류 3, 7: 16비트 값을 넣는다
        dw snd_it_env                       ; 6787  종류 4: 값을 넣고 표를 따라 바꾼다
        dw snd_it_up                        ; 6789  종류 1, 5: 값을 넣고 조금씩 올린다
        dw snd_it_down                      ; 678B  종류 2, 6: 값을 넣고 조금씩 내린다
        dw snd_it_word                      ; 678D  종류 3, 7: 16비트 값을 넣는다

;------------------------------------------------------------------------------
; 지금 마디의 자료 주소(BC), 음색 변화 표(DE), 반복 횟수(A)를 꺼낸다
;   쓰는 곳: snd_next_seg, snd_repeat_seg
snd_seg_info:
        ld e,(ix+SND_HDRLO)                 ; 678F  곡 머리 주소
        ld d,(ix+SND_HDRHI)                 ; 6792
        inc de                              ; 6795
        inc de                              ; 6796
        inc de                              ; 6797
        ld a,(ix+SND_NSEG)                  ; 6798  마디 수
        ld b,(ix+SND_SEGLEFT)               ; 679B  남은 마디 수
        sub b                               ; 679E
        ld b,00h                            ; 679F
        ld c,a                              ; 67A1
        push bc                             ; 67A2
        pop hl                              ; 67A3
        add hl,hl                           ; 67A4  마디 하나에 5바이트
        add hl,hl                           ; 67A5
        add hl,bc                           ; 67A6
        add hl,de                           ; 67A7
        ld c,(hl)                           ; 67A8
        inc hl                              ; 67A9
        ld b,(hl)                           ; 67AA
        inc hl                              ; 67AB
        ld e,(hl)                           ; 67AC
        inc hl                              ; 67AD
        ld d,(hl)                           ; 67AE
        inc hl                              ; 67AF
        ld a,(hl)                           ; 67B0
        ret                                 ; 67B1

;------------------------------------------------------------------------------
; 레지스터 C 의 미끄러짐 상태 주소를 IY 에(A = 0 이면 없음)
;   쓰는 곳: snd_it_set, snd_it_up, snd_it_down, snd_it_word, snd_it_env, snd_slides
snd_slide_addr:
        push de                             ; 67B2
        ld iy,tbl_slide_ofs                 ; 67B3  레지스터 0~15 의 상태 위치
        ld e,c                              ; 67B7
        ld d,00h                            ; 67B8
        add iy,de                           ; 67BA
        ld a,(iy+0)                         ; 67BC
        ld e,a                              ; 67BF
        ld d,00h                            ; 67C0
        push ix                             ; 67C2
        pop iy                              ; 67C4
        add iy,de                           ; 67C6
        pop de                              ; 67C8
        ret                                 ; 67C9

;------------------------------------------------------------------------------
; 레지스터 0~15 의 상태 위치(0 은 미끄러질 수 없는 레지스터)
tbl_slide_ofs:
        db 1fh,00h,23h,00h,27h,00h,2bh,00h,2fh,33h,37h,00h,00h,00h,3bh,3fh ; 67CA

;------------------------------------------------------------------------------
; 음높이 레지스터(0, 2, 4)면 16비트 표시를 붙인다
;   쓰는 곳: snd_it_up, snd_it_down, snd_it_env
snd_is_tone:
        ld a,c                              ; 67DA
        cp 00h                              ; 67DB
        jr z,L_67E9                         ; 67DD
        cp 02h                              ; 67DF
        jr z,L_67E9                         ; 67E1
        cp 04h                              ; 67E3
        jr z,L_67E9                         ; 67E5
        jr L_67EB                           ; 67E7
L_67E9:
        set 7,b                             ; 67E9
L_67EB:
        ret                                 ; 67EB

;------------------------------------------------------------------------------
; 레지스터 번호를 비트로 바꾼다(DE). 16비트 값이면 두 비트
;   쓰는 곳: snd_item_mark, snd_slides, snd_fx_one, fx_store
snd_reg_mask:
        ld de,0001h                         ; 67EC
        bit 7,c                             ; 67EF
        jr z,L_67F6                         ; 67F1
        ld de,0003h                         ; 67F3
L_67F6:
        ld a,c                              ; 67F6
        and 0fh                             ; 67F7
L_67F9:
        cp 00h                              ; 67F9
        jr z,L_6804                         ; 67FB
        sla e                               ; 67FD
        rl d                                ; 67FF
        dec a                               ; 6801
        jr L_67F9                           ; 6802
L_6804:
        ret                                 ; 6804

;------------------------------------------------------------------------------
; 레지스터 16개의 미끄러짐을 진행시킨다
;   쓰는 곳: snd_channels
snd_slides:
        sub a                               ; 6805
L_6806:
        ld (snd_reg),a                      ; 6806  음악 처리에서 보고 있는 AY 레지스터 번호
        ld c,a                              ; 6809
        call snd_slide_addr                 ; 680A  레지스터 C 의 미끄러짐 상태 주소를 IY 에
        cp 00h                              ; 680D
        jp z,snd_slide_next                 ; 680F  다음 레지스터
        bit 6,(iy+SLD_STATE)                ; 6812  미끄러짐 상태
        jp z,snd_slide_next                 ; 6816
        dec (iy+SLD_STATE)                  ; 6819
        ld a,(iy+SLD_STATE)                 ; 681C
        and 0fh                             ; 681F
        jp nz,snd_slide_next                ; 6821  아직 때가 아님
        ld a,(iy+SLD_RATE)                  ; 6824  빠르기
        and 0f0h                            ; 6827
        srl a                               ; 6829
        srl a                               ; 682B
        srl a                               ; 682D
        srl a                               ; 682F
        or (iy+SLD_STATE)                   ; 6831
        ld (iy+SLD_STATE),a                 ; 6834
        ld a,(snd_reg)                      ; 6837  음악 처리에서 보고 있는 AY 레지스터 번호
        bit 7,(iy+SLD_STATE)                ; 683A
        jr z,L_6842                         ; 683E
        set 7,a                             ; 6840
L_6842:
        ld c,a                              ; 6842
        call snd_reg_mask                   ; 6843  레지스터 번호를 비트로 바꾼다
        ld a,e                              ; 6846
        or (ix+SND_DIRTYLO)                 ; 6847  바뀐 AY 레지스터 0~7
        ld (ix+SND_DIRTYLO),a               ; 684A
        ld a,d                              ; 684D
        or (ix+SND_DIRTYHI)                 ; 684E  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYHI),a               ; 6851
        push ix                             ; 6854
        ld a,(snd_reg)                      ; 6856  음악 처리에서 보고 있는 AY 레지스터 번호
        ld e,a                              ; 6859
        ld d,00h                            ; 685A
        add ix,de                           ; 685C
        ld l,(ix+SND_REG)                   ; 685E  AY 레지스터 값 16개
        ld h,(ix+SND_REGHI)                 ; 6861  바로 다음 AY 레지스터 값
        pop ix                              ; 6864
        bit 5,(iy+SLD_STATE)                ; 6866  미끄러짐 상태
        jr z,snd_slide_step                 ; 686A  한 단계 올리거나 내린다
        ld e,(iy+SLD_TABLO)                 ; 686C  표를 읽는 위치
        ld d,(iy+SLD_TABHI)                 ; 686F
        ld a,(de)                           ; 6872
        ld c,a                              ; 6873
        inc de                              ; 6874
        ld a,(de)                           ; 6875
        ld (iy+SLD_TABLO),e                 ; 6876
        ld (iy+SLD_TABHI),d                 ; 6879
        cp 00h                              ; 687C
        jr z,L_6899                         ; 687E
        ld a,(iy+SLD_RATE)                  ; 6880  빠르기
        and 0fh                             ; 6883
        call snd_mul                        ; 6885  표의 값에 A 를 곱한다
        call neg_bc                         ; 6888  BC 의 부호를 바꾼다
        add hl,bc                           ; 688B
        ld a,(de)                           ; 688C
        ld c,a                              ; 688D
        ld a,(iy+SLD_RATE)                  ; 688E
        and 0fh                             ; 6891
        call snd_mul                        ; 6893
        add hl,bc                           ; 6896
        jr L_689D                           ; 6897
L_6899:
        res 6,(iy+SLD_STATE)                ; 6899  미끄러짐 상태
L_689D:
        jr L_68B4                           ; 689D

; 한 단계 올리거나 내린다
snd_slide_step:
        ld a,(iy+SLD_RATE)                  ; 689F  빠르기
        and 0fh                             ; 68A2
        ld c,a                              ; 68A4
        ld b,00h                            ; 68A5
        bit 4,(iy+SLD_STATE)                ; 68A7  미끄러짐 상태
        jr z,L_68B0                         ; 68AB
        add hl,bc                           ; 68AD
        jr L_68B4                           ; 68AE
L_68B0:
        call neg_bc                         ; 68B0  BC 의 부호를 바꾼다
        add hl,bc                           ; 68B3
L_68B4:
        push ix                             ; 68B4
        ld a,(snd_reg)                      ; 68B6  음악 처리에서 보고 있는 AY 레지스터 번호
        ld e,a                              ; 68B9
        ld d,00h                            ; 68BA
        add ix,de                           ; 68BC
        ld (ix+SND_REG),l                   ; 68BE  AY 레지스터 값 16개
        bit 7,(iy+SLD_STATE)                ; 68C1  미끄러짐 상태
        jr z,L_68CA                         ; 68C5
        ld (ix+SND_REGHI),h                 ; 68C7  바로 다음 AY 레지스터 값
L_68CA:
        pop ix                              ; 68CA

; 다음 레지스터
snd_slide_next:
        ld a,(snd_reg)                      ; 68CC  음악 처리에서 보고 있는 AY 레지스터 번호
        inc a                               ; 68CF
        cp 10h                              ; 68D0
        jp c,L_6806                         ; 68D2
        ret                                 ; 68D5

;------------------------------------------------------------------------------
; 표의 값(80h 가 0)에 A 를 곱한다(BC)
;   쓰는 곳: snd_slides, fx_table
snd_mul:
        push hl                             ; 68D6
        push af                             ; 68D7
        ld a,c                              ; 68D8
        add a,80h                           ; 68D9
        ld c,a                              ; 68DB
        pop af                              ; 68DC
        ld b,00h                            ; 68DD
        bit 7,c                             ; 68DF
        jr z,L_68E5                         ; 68E1
        ld b,0ffh                           ; 68E3
L_68E5:
        ld hl,0000h                         ; 68E5
L_68E8:
        cp 00h                              ; 68E8
        jr z,L_68F0                         ; 68EA
        add hl,bc                           ; 68EC
        dec a                               ; 68ED
        jr L_68E8                           ; 68EE
L_68F0:
        push hl                             ; 68F0
        pop bc                              ; 68F1
        pop hl                              ; 68F2
        ret                                 ; 68F3

;------------------------------------------------------------------------------
; 곡에 딸린 음색 변화(떨림 등) 최대 8개를 진행시킨다
;   쓰는 곳: snd_channels
snd_fx:
        ld (snd_ixsave),ix                  ; 68F4  음악 처리에서 IX 를 잠시 넣어 두는 곳
        push ix                             ; 68F8
        pop iy                              ; 68FA
        ld de,0043h                         ; 68FC
        add iy,de                           ; 68FF
        ld e,(ix+SND_FXLO)                  ; 6901  음색 변화 표 주소
        ld d,(ix+SND_FXHI)                  ; 6904
        push de                             ; 6907
        pop ix                              ; 6908
        sub a                               ; 690A

; 변화 하나
snd_fx_one:
        ld (snd_reg),a                      ; 690B  음악 처리에서 보고 있는 AY 레지스터 번호
        cp 08h                              ; 690E
        jp nc,fx_finish                     ; 6910  바뀐 레지스터 표시를 합친다
        ld a,(ix+SFX_TYPE)                  ; 6913  종류와 AY 레지스터
        and 70h                             ; 6916
        jp z,fx_finish                      ; 6918
        ld c,(ix+SFX_TYPE)                  ; 691B
        call fx_reg_ok                      ; 691E  그 레지스터에 변화를 걸 수 있는가
        jp c,L_6A25                         ; 6921
        call snd_reg_mask                   ; 6924  레지스터 번호를 비트로 바꾼다
        push ix                             ; 6927
        ld ix,(snd_ixsave)                  ; 6929  음악 처리에서 IX 를 잠시 넣어 두는 곳
        ld a,(ix+SND_DIRTYLO)               ; 692D  바뀐 AY 레지스터 0~7
        and e                               ; 6930
        jp nz,fx_reset                      ; 6931  방금 새 값이 들어온 레지스터는 처음부터
        ld a,(ix+SND_DIRTYHI)               ; 6934  바뀐 AY 레지스터 8~15
        and d                               ; 6937
        jp nz,fx_reset                      ; 6938
        pop ix                              ; 693B
        dec (iy+FXS_STATE)                  ; 693D  상태
        ld a,(iy+FXS_STATE)                 ; 6940
        and 0fh                             ; 6943
        jp nz,L_6A01                        ; 6945
        ld a,(ix+SFX_RATE)                  ; 6948  빠르기
        and 0f0h                            ; 694B
        srl a                               ; 694D
        srl a                               ; 694F
        srl a                               ; 6951
        srl a                               ; 6953
        or (iy+FXS_STATE)                   ; 6955
        ld (iy+FXS_STATE),a                 ; 6958
        ld a,c                              ; 695B
        and 70h                             ; 695C
        srl a                               ; 695E
        srl a                               ; 6960
        srl a                               ; 6962
        ld e,a                              ; 6964
        ld d,00h                            ; 6965
        ld hl,tbl_fx                        ; 6967  변화 종류별 처리 주소
        add hl,de                           ; 696A
        ld e,(hl)                           ; 696B
        inc hl                              ; 696C
        ld d,(hl)                           ; 696D
        push de                             ; 696E
        pop hl                              ; 696F
        push ix                             ; 6970
        ld a,c                              ; 6972
        and 0fh                             ; 6973
        ld e,a                              ; 6975
        ld d,00h                            ; 6976
        ld ix,(snd_ixsave)                  ; 6978  음악 처리에서 IX 를 잠시 넣어 두는 곳
        add ix,de                           ; 697C
        ld e,(ix+SND_REG)                   ; 697E  AY 레지스터 값 16개
        ld d,(ix+SND_REGHI)                 ; 6981  바로 다음 AY 레지스터 값
        pop ix                              ; 6984
        jp (hl)                             ; 6986

;------------------------------------------------------------------------------
; 종류 0: 없음
fx_0:
        jr fx_store                         ; 6987  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 1: 올라가다가 한도에서 내려앉는다
fx_1:
        call fx_up                          ; 6989  한 단계 올린다
        jr nc,L_69A6                        ; 698C
        ld a,(ix+SFX_MIN)                   ; 698E  내려갈 한도 또는 표 주소
        cpl                                 ; 6991
        ld l,a                              ; 6992
        ld h,0ffh                           ; 6993
        inc hl                              ; 6995
        ld (iy+FXS_PHASE),l                 ; 6996  지금까지 더한 양 또는 표의 위치
        set 5,(iy+FXS_STATE)                ; 6999  상태
        bit 7,h                             ; 699D
        jr nz,L_69A5                        ; 699F
        res 5,(iy+FXS_STATE)                ; 69A1
L_69A5:
        add hl,de                           ; 69A5
L_69A6:
        jr fx_store                         ; 69A6  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 2: 내려가다가 한도에서 튀어 오른다
fx_2:
        call fx_down                        ; 69A8  한 단계 내린다
        jr nc,L_69BA                        ; 69AB
        ld l,(ix+SFX_MAX)                   ; 69AD  올라갈 한도 또는 표 주소
        ld h,00h                            ; 69B0
        ld (iy+FXS_PHASE),l                 ; 69B2  지금까지 더한 양 또는 표의 위치
        res 5,(iy+FXS_STATE)                ; 69B5  상태
        add hl,de                           ; 69B9
L_69BA:
        jr fx_store                         ; 69BA  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 3: 오르내린다
fx_3:
        call fx_triangle                    ; 69BC  한도에서 방향을 바꾼다
        jr fx_store                         ; 69BF  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 4: 오르내린다(3 과 같음)
fx_4:
        call fx_triangle                    ; 69C1  한도에서 방향을 바꾼다
        jr fx_store                         ; 69C4  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 5: 올렸다 내렸다 하며 원래 값에서 다시 시작
fx_5:
        call fx_triangle0                   ; 69C6  한도에서 방향을 바꾸고 원래 값부터 다시
        jr fx_store                         ; 69C9  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 6: 5 와 같음
fx_6:
        call fx_triangle0                   ; 69CB  한도에서 방향을 바꾸고 원래 값부터 다시
        jr fx_store                         ; 69CE  바뀐 값을 레지스터에 넣는다

;------------------------------------------------------------------------------
; 종류 7: 표를 따라 바꾼다
fx_7:
        call fx_table                       ; 69D0  표의 다음 값을 더한다

; 바뀐 값을 레지스터에 넣는다
fx_store:
        ld c,(ix+SFX_TYPE)                  ; 69D3  종류와 AY 레지스터
        push ix                             ; 69D6
        ld a,c                              ; 69D8
        and 0fh                             ; 69D9
        ld e,a                              ; 69DB
        ld d,00h                            ; 69DC
        ld ix,(snd_ixsave)                  ; 69DE  음악 처리에서 IX 를 잠시 넣어 두는 곳
        add ix,de                           ; 69E2
        ld (ix+SND_REG),l                   ; 69E4  AY 레지스터 값 16개
        bit 7,c                             ; 69E7
        jr z,L_69EE                         ; 69E9
        ld (ix+SND_REGHI),h                 ; 69EB  바로 다음 AY 레지스터 값
L_69EE:
        pop ix                              ; 69EE
        call snd_reg_mask                   ; 69F0  레지스터 번호를 비트로 바꾼다
        ld a,(snd_mask_lo)                  ; 69F3  이번에 바꿀 AY 레지스터 0~7 비트
        or e                                ; 69F6
        ld (snd_mask_lo),a                  ; 69F7
        ld a,(snd_mask_hi)                  ; 69FA  이번에 바꿀 AY 레지스터 8~15 비트
        or d                                ; 69FD
        ld (snd_mask_hi),a                  ; 69FE
L_6A01:
        jr fx_next                          ; 6A01  다음 변화

; 새 음이 시작되면 변화도 처음으로
fx_reset:
        pop ix                              ; 6A03
        ld a,(ix+SFX_RATE)                  ; 6A05  빠르기
        and 0f0h                            ; 6A08
        srl a                               ; 6A0A
        srl a                               ; 6A0C
        srl a                               ; 6A0E
        srl a                               ; 6A10
        bit 4,(ix+SFX_TYPE)                 ; 6A12  종류와 AY 레지스터
        jr z,L_6A1A                         ; 6A16
        set 6,a                             ; 6A18
L_6A1A:
        ld (iy+FXS_STATE),a                 ; 6A1A  상태
        ld (iy+FXS_PHASE),00h               ; 6A1D  지금까지 더한 양 또는 표의 위치

; 다음 변화
fx_next:
        inc iy                              ; 6A21
        inc iy                              ; 6A23
L_6A25:
        ld bc,0004h                         ; 6A25
        add ix,bc                           ; 6A28
        ld a,(snd_reg)                      ; 6A2A  음악 처리에서 보고 있는 AY 레지스터 번호
        inc a                               ; 6A2D
        jp snd_fx_one                       ; 6A2E  변화 하나

; 바뀐 레지스터 표시를 합친다
fx_finish:
        ld ix,(snd_ixsave)                  ; 6A31  음악 처리에서 IX 를 잠시 넣어 두는 곳
        ld a,(snd_mask_lo)                  ; 6A35  이번에 바꿀 AY 레지스터 0~7 비트
        or (ix+SND_DIRTYLO)                 ; 6A38  바뀐 AY 레지스터 0~7
        ld (ix+SND_DIRTYLO),a               ; 6A3B
        ld a,(snd_mask_hi)                  ; 6A3E  이번에 바꿀 AY 레지스터 8~15 비트
        or (ix+SND_DIRTYHI)                 ; 6A41  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYHI),a               ; 6A44
        ret                                 ; 6A47

;------------------------------------------------------------------------------
; 변화 종류별 처리 주소
tbl_fx:
        dw fx_0                             ; 6A48  종류 0: 없음
        dw fx_1                             ; 6A4A  종류 1: 올라가다가 한도에서 내려앉는다
        dw fx_2                             ; 6A4C  종류 2: 내려가다가 한도에서 튀어 오른다
        dw fx_3                             ; 6A4E  종류 3: 오르내린다
        dw fx_4                             ; 6A50  종류 4: 오르내린다
        dw fx_5                             ; 6A52  종류 5: 올렸다 내렸다 하며 원래 값에서 다시 시작
        dw fx_6                             ; 6A54  종류 6: 5 와 같음
        dw fx_7                             ; 6A56  종류 7: 표를 따라 바꾼다

;------------------------------------------------------------------------------
; 그 레지스터에 변화를 걸 수 있는가(안 되면 자리올림 1)
;   쓰는 곳: snd_fx_one
fx_reg_ok:
        push hl                             ; 6A58
        push de                             ; 6A59
        ld a,c                              ; 6A5A
        and 0fh                             ; 6A5B
        ld e,a                              ; 6A5D
        ld d,00h                            ; 6A5E
        ld hl,tbl_fx_reg                    ; 6A60  레지스터별 허용 표
        add hl,de                           ; 6A63
        ld a,(hl)                           ; 6A64
        cp 00h                              ; 6A65
        jr nz,L_6A6D                        ; 6A67
        scf                                 ; 6A69
        ccf                                 ; 6A6A
        jr L_6A7A                           ; 6A6B
L_6A6D:
        cp 01h                              ; 6A6D
        jr nz,L_6A79                        ; 6A6F
        scf                                 ; 6A71
        bit 7,c                             ; 6A72
        jr nz,L_6A77                        ; 6A74
        ccf                                 ; 6A76
L_6A77:
        jr L_6A7A                           ; 6A77
L_6A79:
        scf                                 ; 6A79
L_6A7A:
        pop de                              ; 6A7A
        pop hl                              ; 6A7B
        ret                                 ; 6A7C

;------------------------------------------------------------------------------
; 레지스터별 허용 표(0 됨, 1 16비트일 때만 안 됨, 10h 안 됨)
tbl_fx_reg:
        db 00h,00h,00h,00h,00h,00h,01h,10h,00h,00h,01h,10h,10h,10h,00h,01h ; 6A7D

;------------------------------------------------------------------------------
; 한 단계 올린다. 한도를 넘으면 자리올림 1
;   쓰는 곳: fx_1, fx_triangle, fx_triangle0
fx_up:
        ex de,hl                            ; 6A8D
        ld c,(iy+FXS_PHASE)                 ; 6A8E  지금까지 더한 양 또는 표의 위치
        ld b,00h                            ; 6A91
        bit 5,(iy+FXS_STATE)                ; 6A93  상태
        jr z,L_6A9B                         ; 6A97
        ld b,0ffh                           ; 6A99
L_6A9B:
        push bc                             ; 6A9B
        call neg_bc                         ; 6A9C  BC 의 부호를 바꾼다
        add hl,bc                           ; 6A9F
        ex de,hl                            ; 6AA0
        pop hl                              ; 6AA1
        ld a,(ix+SFX_RATE)                  ; 6AA2  빠르기
        and 0fh                             ; 6AA5
        ld c,a                              ; 6AA7
        ld b,00h                            ; 6AA8
        add hl,bc                           ; 6AAA
        set 5,(iy+FXS_STATE)                ; 6AAB  상태
        bit 7,h                             ; 6AAF
        jr nz,L_6AC4                        ; 6AB1
        res 5,(iy+FXS_STATE)                ; 6AB3
        sub a                               ; 6AB7
        cp h                                ; 6AB8
        jr c,L_6AC1                         ; 6AB9
        ld a,(ix+SFX_MAX)                   ; 6ABB  올라갈 한도 또는 표 주소
        cp l                                ; 6ABE
        jr nc,L_6AC4                        ; 6ABF
L_6AC1:
        scf                                 ; 6AC1
        jr L_6ACA                           ; 6AC2
L_6AC4:
        ld (iy+FXS_PHASE),l                 ; 6AC4  지금까지 더한 양 또는 표의 위치
        add hl,de                           ; 6AC7
        scf                                 ; 6AC8
        ccf                                 ; 6AC9
L_6ACA:
        ret                                 ; 6ACA

;------------------------------------------------------------------------------
; 한 단계 내린다. 한도를 넘으면 자리올림 1
;   쓰는 곳: fx_2, fx_triangle, fx_triangle0
fx_down:
        ex de,hl                            ; 6ACB
        ld c,(iy+FXS_PHASE)                 ; 6ACC  지금까지 더한 양 또는 표의 위치
        ld b,00h                            ; 6ACF
        bit 5,(iy+FXS_STATE)                ; 6AD1  상태
        jr z,L_6AD9                         ; 6AD5
        ld b,0ffh                           ; 6AD7
L_6AD9:
        push bc                             ; 6AD9
        call neg_bc                         ; 6ADA  BC 의 부호를 바꾼다
        add hl,bc                           ; 6ADD
        ex de,hl                            ; 6ADE
        pop hl                              ; 6ADF
        ld a,(ix+SFX_RATE)                  ; 6AE0  빠르기
        and 0fh                             ; 6AE3
        ld c,a                              ; 6AE5
        ld b,00h                            ; 6AE6
        call neg_bc                         ; 6AE8
        add hl,bc                           ; 6AEB
        res 5,(iy+FXS_STATE)                ; 6AEC  상태
        bit 7,h                             ; 6AF0
        jr z,L_6B07                         ; 6AF2
        set 5,(iy+FXS_STATE)                ; 6AF4
        ld a,h                              ; 6AF8
        cp 0ffh                             ; 6AF9
        jr c,L_6B04                         ; 6AFB
        ld a,(ix+SFX_MIN)                   ; 6AFD  내려갈 한도 또는 표 주소
        cpl                                 ; 6B00
        cp l                                ; 6B01
        jr c,L_6B07                         ; 6B02
L_6B04:
        scf                                 ; 6B04
        jr L_6B0D                           ; 6B05
L_6B07:
        ld (iy+FXS_PHASE),l                 ; 6B07  지금까지 더한 양 또는 표의 위치
        add hl,de                           ; 6B0A
        scf                                 ; 6B0B
        ccf                                 ; 6B0C
L_6B0D:
        ret                                 ; 6B0D

;------------------------------------------------------------------------------
; 한도에서 방향을 바꾼다
;   쓰는 곳: fx_3, fx_4
fx_triangle:
        bit 6,(iy+FXS_STATE)                ; 6B0E  상태
        jr z,L_6B33                         ; 6B12
        call fx_up                          ; 6B14  한 단계 올린다
        jr nc,L_6B31                        ; 6B17
        call neg_bc                         ; 6B19  BC 의 부호를 바꾼다
        add hl,bc                           ; 6B1C
        res 6,(iy+FXS_STATE)                ; 6B1D
        ld (iy+FXS_PHASE),l                 ; 6B21  지금까지 더한 양 또는 표의 위치
        res 5,(iy+FXS_STATE)                ; 6B24
        bit 7,h                             ; 6B28
        jr z,L_6B30                         ; 6B2A
        set 5,(iy+FXS_STATE)                ; 6B2C
L_6B30:
        add hl,de                           ; 6B30
L_6B31:
        jr L_6B50                           ; 6B31
L_6B33:
        call fx_down                        ; 6B33  한 단계 내린다
        jr nc,L_6B50                        ; 6B36
        call neg_bc                         ; 6B38  BC 의 부호를 바꾼다
        add hl,bc                           ; 6B3B
        set 6,(iy+FXS_STATE)                ; 6B3C
        ld (iy+FXS_PHASE),l                 ; 6B40  지금까지 더한 양 또는 표의 위치
        set 5,(iy+FXS_STATE)                ; 6B43
        bit 7,h                             ; 6B47
        jr nz,L_6B30                        ; 6B49
        res 5,(iy+FXS_STATE)                ; 6B4B
        add hl,de                           ; 6B4F
L_6B50:
        ret                                 ; 6B50

;------------------------------------------------------------------------------
; 한도에서 방향을 바꾸고 원래 값부터 다시
;   쓰는 곳: fx_5, fx_6
fx_triangle0:
        bit 6,(iy+FXS_STATE)                ; 6B51  상태
        jr z,L_6B6B                         ; 6B55
        call fx_up                          ; 6B57  한 단계 올린다
        jr nc,L_6B69                        ; 6B5A
        res 6,(iy+FXS_STATE)                ; 6B5C
        res 5,(iy+FXS_STATE)                ; 6B60
        ld (iy+FXS_PHASE),00h               ; 6B64  지금까지 더한 양 또는 표의 위치
        ex de,hl                            ; 6B68
L_6B69:
        jr L_6B7D                           ; 6B69
L_6B6B:
        call fx_down                        ; 6B6B  한 단계 내린다
        jr nc,L_6B7D                        ; 6B6E
        set 6,(iy+FXS_STATE)                ; 6B70
        res 5,(iy+FXS_STATE)                ; 6B74
        ld (iy+FXS_PHASE),00h               ; 6B78
        ex de,hl                            ; 6B7C
L_6B7D:
        ret                                 ; 6B7D

;------------------------------------------------------------------------------
; 표의 다음 값을 더한다(0 이면 처음으로)
;   쓰는 곳: fx_7
fx_table:
        ld l,(ix+SFX_MAX)                   ; 6B7E  올라갈 한도 또는 표 주소
        ld h,(ix+SFX_MIN)                   ; 6B81  내려갈 한도 또는 표 주소
        ld c,(iy+FXS_PHASE)                 ; 6B84  지금까지 더한 양 또는 표의 위치
        ld b,00h                            ; 6B87
        add hl,bc                           ; 6B89
        ld c,(hl)                           ; 6B8A
        ld a,(ix+SFX_RATE)                  ; 6B8B  빠르기
        and 0fh                             ; 6B8E
        call snd_mul                        ; 6B90  표의 값에 A 를 곱한다
        call neg_bc                         ; 6B93  BC 의 부호를 바꾼다
        ex de,hl                            ; 6B96
        add hl,bc                           ; 6B97
        ex de,hl                            ; 6B98
        inc hl                              ; 6B99
        inc (iy+FXS_PHASE)                  ; 6B9A  지금까지 더한 양 또는 표의 위치
        ld a,(hl)                           ; 6B9D
        cp 00h                              ; 6B9E
        jr nz,L_6BAD                        ; 6BA0
        ld l,(ix+SFX_MAX)                   ; 6BA2  올라갈 한도 또는 표 주소
        ld h,(ix+SFX_MIN)                   ; 6BA5  내려갈 한도 또는 표 주소
        ld a,(hl)                           ; 6BA8
        ld (iy+FXS_PHASE),00h               ; 6BA9
L_6BAD:
        ld c,a                              ; 6BAD
        ld a,(ix+SFX_RATE)                  ; 6BAE  빠르기
        and 0fh                             ; 6BB1
        call snd_mul                        ; 6BB3  표의 값에 A 를 곱한다
        ex de,hl                            ; 6BB6
        add hl,bc                           ; 6BB7
        ret                                 ; 6BB8

;------------------------------------------------------------------------------
; BC 의 부호를 바꾼다
;   쓰는 곳: snd_slides, snd_slide_step, fx_up, fx_down, fx_triangle, fx_table
neg_bc:
        ld a,b                              ; 6BB9
        cpl                                 ; 6BBA
        ld b,a                              ; 6BBB
        ld a,c                              ; 6BBC
        cpl                                 ; 6BBD
        ld c,a                              ; 6BBE
        inc bc                              ; 6BBF
        ret                                 ; 6BC0

;------------------------------------------------------------------------------
; 채널의 레지스터와 변화 상태를 지운다
;   쓰는 곳: snd_channels, snd_repeat_seg
snd_clear:
        push ix                             ; 6BC1
        pop hl                              ; 6BC3
        ld bc,000fh                         ; 6BC4
        add hl,bc                           ; 6BC7
        ld b,51h                            ; 6BC8
L_6BCA:
        ld (hl),00h                         ; 6BCA
        inc hl                              ; 6BCC
        djnz L_6BCA                         ; 6BCD
        ld (ix+SND_REG7),0ffh               ; 6BCF  AY 7번 값
        ld (ix+SND_DIRTYHI),7fh             ; 6BD3  바뀐 AY 레지스터 8~15
        ld (ix+SND_DIRTYLO),0ffh            ; 6BD7  바뀐 AY 레지스터 0~7
        ret                                 ; 6BDB

;------------------------------------------------------------------------------
; 명령 번호로 곡을 찾는 표(첫 번호, 개수 - 1, 곡 주소 표, 채널)
tbl_commands:
        db 80h,03h                          ; 6BDC  명령 80h 부터 4개
        dw tbl_cmd_80,snd_ch
        db 0ffh                             ; 6BE2  명령 표의 끝

;------------------------------------------------------------------------------
; 명령 80h~83h 의 곡 주소
tbl_cmd_80:
        dw snd_80                           ; 6BE3  명령 80h
        dw snd_81                           ; 6BE5  명령 81h
        dw snd_82                           ; 6BE7  명령 82h
        dw snd_83                           ; 6BE9  명령 83h

;------------------------------------------------------------------------------
; 명령 80h: 음악 멈춤(소리 없음)
snd_80:
        db 00h,01h,01h                      ; 6BEB  우선순위 0, 반복 1, 마디 1개
        dw mus_6C10,0000h                   ; 6BEE
        db 01h                              ; 음표, 음색 변화, 반복 1

;------------------------------------------------------------------------------
; 명령 81h: 보통 배경음악
snd_81:
        db 01h,01h,01h                      ; 6BF3  우선순위 1, 반복 1, 마디 1개
        dw mus_6C2E,vib_6FD2                ; 6BF6
        db 0ffh                             ; 음표, 음색 변화, 반복 255

;------------------------------------------------------------------------------
; 명령 82h: 경보 음악의 첫머리(경보음 뒤)
snd_82:
        db 01h,01h,02h                      ; 6BFB  우선순위 1, 반복 1, 마디 2개
        dw mus_70E2,0000h                   ; 6BFE
        db 01h                              ; 음표, 음색 변화, 반복 1
        dw mus_6FDF,vib_70D5                ; 6C03
        db 0ffh                             ; 음표, 음색 변화, 반복 255

;------------------------------------------------------------------------------
; 명령 83h: 경보가 울린 뒤의 빠른 배경음악
snd_83:
        db 01h,01h,01h                      ; 6C08  우선순위 1, 반복 1, 마디 1개
        dw mus_6FDF,vib_70D5                ; 6C0B
        db 0ffh                             ; 음표, 음색 변화, 반복 255

;------------------------------------------------------------------------------
; 음표 자료
mus_6C10:
        db 81h,00h,00h,01h,00h,02h,00h,03h,00h,04h ; 6C10  1틱: A음(아래)=0, A음(위)=0, B음(아래)=0, B음(위)=0, C음(아래)=0, C음(위)=0, 잡음 높이=0, 믹서=255, A세기=0, B세기=0, C세기=0, 엔벨로프 주기=0, 엔벨로프 주기(위)=0, 엔벨로프 모양=0
        db 00h,05h,00h,06h,00h,07h,0ffh,08h,00h,09h
        db 00h,0ah,00h,0bh,00h,0ch,00h,0dh,00h
        db 80h                              ; 6C2D  마디 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_6C2E:
        db 8fh,07h,0f8h,08h,10h,09h,10h,0ah,10h,0bh ; 6C2E  15틱: 믹서=248, A세기=16, B세기=16, C세기=16, 엔벨로프 주기=0, 엔벨로프 주기(위)=16, 엔벨로프 모양=0, A=솔5, B=레5, C=솔2
        db 00h,0ch,10h,0dh,00h,30h,78h,00h,32h,0a0h
        db 00h,34h,0bdh,03h
        db 8dh,0ch,08h,0dh,00h              ; 6C46  13틱: 엔벨로프 주기(위)=8, 엔벨로프 모양=0
        db 8fh,07h,0ffh                     ; 6C4B  15틱: 믹서=255
        db 9ch,07h,0f8h,0ch,0ah,0dh,00h,00h,5fh,02h ; 6C4E  28틱: 믹서=248, 엔벨로프 주기(위)=10, 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C=솔4
        db 0beh,34h,0efh,00h
        db 9ch,0dh,00h,00h,50h,02h,0a0h,34h,1ch,01h ; 6C5C  28틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C=미4
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6C66  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0ch,0dh,0dh,00h,00h,43h,02h,86h,04h ; 6C6F  14틱: 엔벨로프 주기(위)=13, 엔벨로프 모양=0, A음(아래)=67, B음(아래)=134, C음(아래)=28
        db 1ch
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6C7A  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0dh,00h,00h,50h,02h,0a0h,04h,7ch ; 6C83  14틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C음(아래)=124
        db 8eh,0dh,00h,00h,55h,02h,0a9h,04h,0aah ; 6C8C  14틱: 엔벨로프 모양=0, A음(아래)=85, B음(아래)=169, C음(아래)=170
        db 8eh,08h,0fh,09h,0fh,0dh,00h,40h,50h,32h ; 6C95  14틱: A세기=15, B세기=15, 엔벨로프 모양=0, A음(아래)=80(표), B음(아래)=160(표), C음(아래)=222
        db 84h,6fh,42h,0a0h,23h,84h,6fh,04h,0deh
        db 8eh,0dh,00h,34h,39h,02h          ; 6CA8  14틱: 엔벨로프 모양=0, C=미3
        db 8eh,08h,10h,09h,10h,0ah,0fh,0dh,00h,04h ; 6CAE  14틱: A세기=16, B세기=16, C세기=15, 엔벨로프 모양=0, C음(아래)=126
        db 7eh
        db 8eh,08h,0fh,09h,0fh,0ah,10h,0dh,00h,00h ; 6CB9  14틱: A세기=15, B세기=15, C세기=16, 엔벨로프 모양=0, A음(아래)=120, B음(아래)=239
        db 78h,02h,0efh
        db 8fh,08h,10h,09h,10h,0ch,10h,0dh,00h,00h ; 6CC6  15틱: A세기=16, B세기=16, 엔벨로프 주기(위)=16, 엔벨로프 모양=0, A음(아래)=120, B음(아래)=160, C=솔2
        db 78h,02h,0a0h,34h,0bdh,03h
        db 8dh,0ch,08h,0dh,00h              ; 6CD6  13틱: 엔벨로프 주기(위)=8, 엔벨로프 모양=0
        db 8fh,07h,0ffh                     ; 6CDB  15틱: 믹서=255
        db 9ch,07h,0f8h,0ch,0ah,0dh,00h,00h,5fh,02h ; 6CDE  28틱: 믹서=248, 엔벨로프 주기(위)=10, 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C=솔4
        db 0beh,34h,0efh,00h
        db 9ch,0dh,00h,00h,50h,02h,0a0h,34h,1ch,01h ; 6CEC  28틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C=미4
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6CF6  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0ch,0dh,0dh,00h,00h,43h,02h,86h,04h ; 6CFF  14틱: 엔벨로프 주기(위)=13, 엔벨로프 모양=0, A음(아래)=67, B음(아래)=134, C음(아래)=28
        db 1ch
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6D0A  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0dh,00h,00h,50h,02h,0a0h,04h,7ch ; 6D13  14틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C음(아래)=124
        db 8eh,0dh,00h,00h,5fh,02h,0beh,04h,0aah ; 6D1C  14틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C음(아래)=170
        db 8eh,08h,0fh,09h,0fh,0dh,00h,40h,78h,33h ; 6D25  14틱: A세기=15, B세기=15, 엔벨로프 모양=0, A음(아래)=120(표), B음(아래)=239(표), C음(아래)=222
        db 84h,6fh,42h,0efh,34h,84h,6fh,04h,0deh
        db 8eh,0dh,00h,34h,39h,02h          ; 6D38  14틱: 엔벨로프 모양=0, C=미3
        db 8eh,08h,10h,09h,10h,0ah,0fh,0dh,00h,34h ; 6D3E  14틱: A세기=16, B세기=16, C세기=15, 엔벨로프 모양=0, C=솔3
        db 0deh,01h
        db 8eh,08h,0fh,09h,0fh,0ah,10h,0dh,00h,30h ; 6D4A  14틱: A세기=15, B세기=15, C세기=16, 엔벨로프 모양=0, A=레4, B=레3
        db 3fh,01h,32h,7eh,02h
        db 8fh,08h,10h,09h,10h,0ch,10h,0dh,00h,30h ; 6D59  15틱: A세기=16, B세기=16, 엔벨로프 주기(위)=16, 엔벨로프 모양=0, A=솔5, B=레5, C=솔2
        db 78h,00h,32h,0a0h,00h,34h,0bdh,03h
        db 8dh,0ch,08h,0dh,00h              ; 6D6B  13틱: 엔벨로프 주기(위)=8, 엔벨로프 모양=0
        db 8fh,07h,0ffh                     ; 6D70  15틱: 믹서=255
        db 9ch,07h,0f8h,0ch,0ah,0dh,00h,00h,5fh,02h ; 6D73  28틱: 믹서=248, 엔벨로프 주기(위)=10, 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C=솔4
        db 0beh,34h,0efh,00h
        db 9ch,0dh,00h,00h,50h,02h,0a0h,34h,1ch,01h ; 6D81  28틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C=미4
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6D8B  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0ch,0dh,0dh,00h,00h,43h,02h,86h,04h ; 6D94  14틱: 엔벨로프 주기(위)=13, 엔벨로프 모양=0, A음(아래)=67, B음(아래)=134, C음(아래)=28
        db 1ch
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6D9F  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0dh,00h,00h,50h,02h,0a0h,04h,7ch ; 6DA8  14틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C음(아래)=124
        db 8eh,0dh,00h,00h,55h,02h,0a9h,04h,0aah ; 6DB1  14틱: 엔벨로프 모양=0, A음(아래)=85, B음(아래)=169, C음(아래)=170
        db 8eh,08h,0fh,09h,0fh,0dh,00h,40h,50h,32h ; 6DBA  14틱: A세기=15, B세기=15, 엔벨로프 모양=0, A음(아래)=80(표), B음(아래)=160(표), C음(아래)=222
        db 84h,6fh,42h,0a0h,23h,84h,6fh,04h,0deh
        db 8eh,0dh,00h,34h,39h,02h          ; 6DCD  14틱: 엔벨로프 모양=0, C=미3
        db 8eh,08h,10h,09h,10h,0ah,0fh,0dh,00h,04h ; 6DD3  14틱: A세기=16, B세기=16, C세기=15, 엔벨로프 모양=0, C음(아래)=126
        db 7eh
        db 8eh,08h,0fh,09h,0fh,0ah,10h,0dh,00h,00h ; 6DDE  14틱: A세기=15, B세기=15, C세기=16, 엔벨로프 모양=0, A음(아래)=120, B음(아래)=239
        db 78h,02h,0efh
        db 8fh,08h,10h,09h,10h,0ch,10h,0dh,00h,00h ; 6DEB  15틱: A세기=16, B세기=16, 엔벨로프 주기(위)=16, 엔벨로프 모양=0, A음(아래)=120, B음(아래)=160, C=솔2
        db 78h,02h,0a0h,34h,0bdh,03h
        db 8dh,0ch,08h,0dh,00h              ; 6DFB  13틱: 엔벨로프 주기(위)=8, 엔벨로프 모양=0
        db 8fh,07h,0ffh                     ; 6E00  15틱: 믹서=255
        db 9ch,07h,0f8h,0ch,0ah,0dh,00h,00h,5fh,02h ; 6E03  28틱: 믹서=248, 엔벨로프 주기(위)=10, 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C=솔4
        db 0beh,34h,0efh,00h
        db 9ch,0dh,00h,00h,50h,02h,0a0h,34h,1ch,01h ; 6E11  28틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C=미4
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6E1B  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0ch,0dh,0dh,00h,00h,43h,02h,86h,04h ; 6E24  14틱: 엔벨로프 주기(위)=13, 엔벨로프 모양=0, A음(아래)=67, B음(아래)=134, C음(아래)=28
        db 1ch
        db 8eh,0dh,00h,00h,47h,02h,8eh,04h,3fh ; 6E2F  14틱: 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142, C음(아래)=63
        db 8eh,0dh,00h,00h,50h,02h,0a0h,04h,7ch ; 6E38  14틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C음(아래)=124
        db 8eh,0dh,00h,00h,5fh,02h,0beh,04h,0aah ; 6E41  14틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C음(아래)=170
        db 9ch,0ch,20h,0dh,00h,40h,78h,33h,84h,6fh ; 6E4A  28틱: 엔벨로프 주기(위)=32, 엔벨로프 모양=0, A음(아래)=120(표), B음(아래)=239(표), C음(아래)=222
        db 42h,0efh,34h,84h,6fh,04h,0deh
        db 89h,0ch,0ah,0dh,00h,00h,8eh,32h,1ch,01h ; 6E5B  9틱: 엔벨로프 주기(위)=10, 엔벨로프 모양=0, A음(아래)=142, B=미4, C=미3
        db 34h,39h,02h
        db 89h,0dh,00h,00h,78h,32h,0efh,00h,34h,0deh ; 6E68  9틱: 엔벨로프 모양=0, A음(아래)=120, B=솔4, C=솔3
        db 01h
        db 89h,0dh,00h,00h,6bh,02h,0d5h,04h,0aah ; 6E73  9틱: 엔벨로프 모양=0, A음(아래)=107, B음(아래)=213, C음(아래)=170
        db 94h,0dh,00h,00h,65h,02h,0c9h,34h,0bdh,03h ; 6E7C  20틱: 엔벨로프 모양=0, A음(아래)=101, B음(아래)=201, C=솔2
        db 88h,0dh,00h,00h,5fh,02h,0beh     ; 6E86  8틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190
        db 94h,0dh,00h,00h,65h,02h,0c9h,34h,0f7h,02h ; 6E8D  20틱: 엔벨로프 모양=0, A음(아래)=101, B음(아래)=201, C=시2
        db 88h,0dh,00h,00h,5fh,02h,0beh     ; 6E97  8틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190
        db 94h,0dh,00h,00h,50h,02h,0a0h,04h,7eh ; 6E9E  20틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C음(아래)=126
        db 88h,0dh,00h,00h,5ah,02h,0b3h     ; 6EA7  8틱: 엔벨로프 모양=0, A음(아래)=90, B음(아래)=179
        db 94h,0dh,00h,00h,5fh,02h,0beh,04h,39h ; 6EAE  20틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C음(아래)=57
        db 88h,0dh,00h,00h,78h,02h,0efh,04h,7eh ; 6EB7  8틱: 엔벨로프 모양=0, A음(아래)=120, B음(아래)=239, C음(아래)=126
        db 94h,0dh,00h,00h,5fh,02h,0beh,34h,0bdh,03h ; 6EC0  20틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C=솔2
        db 88h,0dh,00h,00h,5ah,02h,0b3h     ; 6ECA  8틱: 엔벨로프 모양=0, A음(아래)=90, B음(아래)=179
        db 94h,0dh,00h,00h,5fh,02h,0beh,34h,0f7h,02h ; 6ED1  20틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C=시2
        db 88h,08h,0fh,09h,0fh,0dh,00h,00h,50h,02h ; 6EDB  8틱: A세기=15, B세기=15, 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160
        db 0a0h
        db 94h,08h,10h,09h,10h,0dh,00h,04h,7eh ; 6EE6  20틱: A세기=16, B세기=16, 엔벨로프 모양=0, C음(아래)=126
        db 87h,0dh,00h                      ; 6EEF  7틱: 엔벨로프 모양=0
        db 89h,0ah,0fh,0dh,00h,04h,39h      ; 6EF2  9틱: C세기=15, 엔벨로프 모양=0, C음(아래)=57
        db 89h,0ah,10h,0dh,00h,00h,47h,02h,8eh ; 6EF9  9틱: C세기=16, 엔벨로프 모양=0, A음(아래)=71, B음(아래)=142
        db 89h,0dh,00h,00h,3fh,02h,7fh,04h,7eh ; 6F02  9틱: 엔벨로프 모양=0, A음(아래)=63, B음(아래)=127, C음(아래)=126
        db 9ch,0dh,00h,00h,3ch,02h,50h,34h,0deh,01h ; 6F0B  28틱: 엔벨로프 모양=0, A음(아래)=60, B음(아래)=80, C=솔3
        db 8eh,08h,0fh,09h,0fh,0ah,0dh,00h,2fh,02h ; 6F15  14틱: A세기=15, B세기=15, C세기=13, A음(아래)=47, B음(아래)=95
        db 5fh
        db 8eh,00h,2eh,22h,5eh,41h          ; 6F20  14틱: A음(아래)=46, B음(아래)=94↓1/4틱
        db 94h,08h,10h,09h,10h,0dh,00h,00h,2ch,02h ; 6F26  20틱: A세기=16, B세기=16, 엔벨로프 모양=0, A음(아래)=44, B음(아래)=90
        db 5ah
        db 88h,0dh,00h,00h,2fh,02h,5fh      ; 6F31  8틱: 엔벨로프 모양=0, A음(아래)=47, B음(아래)=95
        db 94h,0dh,00h,00h,3ch,02h,78h      ; 6F38  20틱: 엔벨로프 모양=0, A음(아래)=60, B음(아래)=120
        db 88h,0dh,00h,00h,50h,02h,0a0h     ; 6F3F  8틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160
        db 89h,0ah,10h,0dh,00h,00h,3ch,02h,78h,34h ; 6F46  9틱: C세기=16, 엔벨로프 모양=0, A음(아래)=60, B음(아래)=120, C=솔2
        db 0bdh,03h
        db 89h,0dh,00h,00h,43h,02h,86h,34h,0deh,01h ; 6F52  9틱: 엔벨로프 모양=0, A음(아래)=67, B음(아래)=134, C=솔3
        db 89h,0dh,00h,00h,50h,02h,0a0h,34h,7eh,02h ; 6F5C  9틱: 엔벨로프 모양=0, A음(아래)=80, B음(아래)=160, C=레3
        db 94h,0dh,00h,00h,3fh,02h,7fh,34h,0fbh,01h ; 6F66  20틱: 엔벨로프 모양=0, A음(아래)=63, B음(아래)=127, C=파#3
        db 0c0h,0ch,30h,0dh,00h,40h,3ch,12h,84h,6fh ; 6F70  64틱: 엔벨로프 주기(위)=48, 엔벨로프 모양=0, A음(아래)=60(표), B음(아래)=120(표), C=레3
        db 42h,78h,13h,84h,6fh,34h,7eh,02h
        db 9ch                              ; 6F82  28틱: 그대로
        db 80h                              ; 6F83  마디 끝

;------------------------------------------------------------------------------
; 변화량 표
env_6F84:
        db 80h,81h,80h,7fh,80h,81h,80h,7fh,80h,81h,80h,7fh ; 6F84  80h 가 0. 변화 +0 +1 +0 -1 +0 +1 +0 -1 +0 +1 +0 -1
        db 80h,81h,80h,7fh,80h,81h,80h,7fh,80h,81h,80h,7fh ; 6F90  80h 가 0. 변화 +0 +1 +0 -1 +0 +1 +0 -1 +0 +1 +0 -1
        db 80h,81h,80h,7fh,80h,81h,80h,7fh,80h,81h,80h,7fh ; 6F9C  80h 가 0. 변화 +0 +1 +0 -1 +0 +1 +0 -1 +0 +1 +0 -1
        db 80h,81h,80h,7fh,80h,81h,80h,7fh,80h,81h,80h,7fh ; 6FA8  80h 가 0. 변화 +0 +1 +0 -1 +0 +1 +0 -1 +0 +1 +0 -1
        db 80h,81h,80h,7fh,80h,81h,80h,7fh,80h,81h,80h,7fh ; 6FB4  80h 가 0. 변화 +0 +1 +0 -1 +0 +1 +0 -1 +0 +1 +0 -1
        db 80h,81h,80h,7fh,80h,81h,80h,7fh,80h,81h,80h,7fh ; 6FC0  80h 가 0. 변화 +0 +1 +0 -1 +0 +1 +0 -1 +0 +1 +0 -1
        db 80h,81h,80h,7fh,80h,00h          ; 6FCC  80h 가 0. 변화 +0 +1 +0 -1 +0 끝

;------------------------------------------------------------------------------
; 음색 변화 표
vib_6FD2:
        db 0b0h,11h,01h,01h                 ; 6FD2  A음(아래) 오르내림: 1틱마다 1, 한도 +1/-1
        db 0b2h,11h,01h,01h                 ; 6FD6  B음(아래) 오르내림: 1틱마다 1, 한도 +1/-1
        db 0d4h,14h,10h,10h                 ; 6FDA  C음(아래) 오르내림(원래 값부터): 1틱마다 4, 한도 +16/-16
        db 00h                              ; 6FDE  변화 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_6FDF:
        db 86h,37h,0f8h,0fh,39h,0dh,10h,3bh,00h,0ah ; 6FDF  6틱: 믹서=248, B세기=13, 엔벨로프 주기=0, 엔벨로프 모양=0, A=라#5, B=라#4, C=파#2
        db 0dh,00h,30h,65h,00h,32h,0c9h,00h,34h,0f6h
        db 03h
        db 86h,00h,6bh,02h,0d5h             ; 6FF4  6틱: A음(아래)=107, B음(아래)=213
        db 86h,0dh,00h,00h,71h,02h,0e2h,34h,0a4h,02h ; 6FF9  6틱: 엔벨로프 모양=0, A음(아래)=113, B음(아래)=226, C=도#3
        db 86h,00h,78h,02h,0efh             ; 7003  6틱: A음(아래)=120, B음(아래)=239
        db 8dh,38h,10h,10h,0dh,00h,00h,7fh,02h,0fdh ; 7008  13틱: A세기=16, 엔벨로프 모양=0, A음(아래)=127, B음(아래)=253, C=파#2
        db 34h,0f6h,03h
        db 8dh,0dh,00h,00h,0a9h,32h,52h,01h,34h,0a4h ; 7015  13틱: 엔벨로프 모양=0, A음(아래)=169, B=도#4, C=도#3
        db 02h
        db 86h,38h,0fh,0dh,0dh,00h,00h,65h,32h,0c9h ; 7020  6틱: A세기=15, 엔벨로프 모양=0, A음(아래)=101, B=라#4, C=파#2
        db 00h,34h,0f6h,03h
        db 86h,00h,6bh,02h,0d5h             ; 702E  6틱: A음(아래)=107, B음(아래)=213
        db 86h,0dh,00h,00h,71h,02h,0e2h,34h,0a4h,02h ; 7033  6틱: 엔벨로프 모양=0, A음(아래)=113, B음(아래)=226, C=도#3
        db 86h,00h,78h,02h,0efh             ; 703D  6틱: A음(아래)=120, B음(아래)=239
        db 8dh,38h,10h,10h,0dh,00h,00h,7fh,02h,0fdh ; 7042  13틱: A세기=16, 엔벨로프 모양=0, A음(아래)=127, B음(아래)=253, C=파#2
        db 34h,0f6h,03h
        db 8dh,0dh,00h,00h,0a9h,32h,52h,01h,34h,0a4h ; 704F  13틱: 엔벨로프 모양=0, A음(아래)=169, B=도#4, C=도#3
        db 02h
        db 86h,38h,0fh,0dh,0dh,00h,00h,55h,32h,0a9h ; 705A  6틱: A세기=15, 엔벨로프 모양=0, A음(아래)=85, B=도#5, C=도#2
        db 00h,34h,49h,05h
        db 86h,00h,5ah,02h,0b3h             ; 7068  6틱: A음(아래)=90, B음(아래)=179
        db 86h,0dh,00h,00h,5fh,02h,0beh,34h,87h,03h ; 706D  6틱: 엔벨로프 모양=0, A음(아래)=95, B음(아래)=190, C=솔#2
        db 86h,00h,65h,02h,0c9h             ; 7077  6틱: A음(아래)=101, B음(아래)=201
        db 8dh,38h,10h,10h,0dh,00h,00h,71h,02h,0e2h ; 707C  13틱: A세기=16, 엔벨로프 모양=0, A음(아래)=113, B음(아래)=226, C=도#2
        db 34h,49h,05h
        db 8dh,0dh,00h,00h,65h,02h,0c9h,34h,87h,03h ; 7089  13틱: 엔벨로프 모양=0, A음(아래)=101, B음(아래)=201, C=솔#2
        db 87h,38h,0fh,0dh,0dh,00h,00h,7fh,02h,0fdh ; 7093  7틱: A세기=15, 엔벨로프 모양=0, A음(아래)=127, B음(아래)=253, C=파#3
        db 34h,0fbh,01h
        db 86h,00h,0b3h,32h,66h,01h         ; 70A0  6틱: A음(아래)=179, B=도4
        db 86h,0dh,00h,00h,0a9h,02h,52h,34h,0a4h,02h ; 70A6  6틱: 엔벨로프 모양=0, A음(아래)=169, B음(아래)=82, C=도#3
        db 86h,00h,0a0h,02h,3fh             ; 70B0  6틱: A음(아래)=160, B음(아래)=63
        db 86h,0dh,00h,00h,97h,02h,2dh,34h,0f6h,03h ; 70B5  6틱: 엔벨로프 모양=0, A음(아래)=151, B음(아래)=45, C=파#2
        db 86h,00h,8eh,02h,1ch              ; 70BF  6틱: A음(아래)=142, B음(아래)=28
        db 86h,0dh,00h,00h,86h,02h,0ch,34h,49h,05h ; 70C4  6틱: 엔벨로프 모양=0, A음(아래)=134, B음(아래)=12, C=도#2
        db 86h,00h,7fh,32h,0fdh,00h         ; 70CE  6틱: A음(아래)=127, B=파#4
        db 80h                              ; 70D4  마디 끝

;------------------------------------------------------------------------------
; 음색 변화 표
vib_70D5:
        db 0e0h,11h,03h,03h                 ; 70D5  A음(아래) 오르내림(원래 값부터): 1틱마다 1, 한도 +3/-3
        db 0d2h,12h,06h,06h                 ; 70D9  B음(아래) 오르내림(원래 값부터): 1틱마다 2, 한도 +6/-6
        db 0c4h,14h,0ch,0ch                 ; 70DD  C음(아래) 오르내림: 1틱마다 4, 한도 +12/-12
        db 00h                              ; 70E1  변화 끝

;------------------------------------------------------------------------------
; 음표 자료
mus_70E2:
        db 0ffh,37h,0ffh,00h,39h,00h,00h    ; 70E2  127틱: 믹서=255, B세기=0
        db 0f0h                             ; 70E9  112틱: 그대로
        db 80h                              ; 70EA  마디 끝

;==============================================================================
; 틸트
;==============================================================================

; 틸트 스위치가 눌렸다: TILT 를 띄우고 기계를 다시 시작한다
tilt:
        ld sp,MCU_DATA                      ; 70EB  하던 일을 모두 버리고 스택을 처음으로
        ld a,01h                            ; 70EE
        ld (tilt_flag),a                    ; 70F0  틸트 처리 중
        call tilt_screen                    ; 70F3  화면을 새로 만든다
        ld a,00h                            ; 70F6
        ld (screen_mode),a                  ; 70F8  화면 상태 번호
        ld a,20h                            ; 70FB  비트5 만 켜고 소리를 끈다
        ld (CONTROL),a                      ; 70FD  제어 포트
        ld (ctl_shadow),a                   ; 7100  제어 포트 D50E 에 마지막으로 쓴 값
        ld a,0c0h                           ; 7103
        ld (SND_CMD),a                      ; 7105  사운드 CPU 에 보내는 명령
        call bgm_stop                       ; 7108  배경음악을 멈춘다
        ld hl,txt_tilt                      ; 710B  "TILT"
        ld de,VRAM_TXT+1eeh                 ; 710E  타일맵1(글자) 15행 14열
        call print                          ; 7111  FF 가 나올 때까지 글자를 찍는다
        ld a,5ah                            ; 7114  스위치가 풀린 뒤 90틱
        ld (tilt_t),a                       ; 7116  틸트 뒤 남은 시간
        call tick_restart                   ; 7119  한 틱의 남은 시간을 새로 센다

; 스위치가 풀리고 90틱이 지날 때까지
tilt_wait:
        call wait_tick                      ; 711C  다음 틱까지 기다린다
        ld a,(IN_MISC)                      ; 711F  서비스 동전, 틸트
        bit 5,a                             ; 7122
        jp nz,L_712C                        ; 7124
        ld a,5ah                            ; 7127
        ld (tilt_t),a                       ; 7129  틸트 뒤 남은 시간
L_712C:
        ld a,(tilt_t)                       ; 712C
        dec a                               ; 712F
        ld (tilt_t),a                       ; 7130
        jr nz,tilt_wait                     ; 7133
        di                                  ; 7135
        ld a,33h                            ; 7136  보호칩에 리셋 명령(33h)을 보내고
        rst 020h                            ; 7138  RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다
        rst 000h                            ; 7139  본체도 처음부터

;------------------------------------------------------------------------------
; 틸트 화면을 준비한다
;   쓰는 곳: tilt
tilt_screen:
        xor a                               ; 713A
        ld (tick_wait),a                    ; 713B  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ei                                  ; 713E
        ld hl,3f07h                         ; 713F
        ld (AY0_ADDR),hl                    ; 7142  0번 소리 칩 레지스터 번호
        xor a                               ; 7145
        ld (cur_player),a                   ; 7146  현재 플레이어
        call flip_set                       ; 7149  화면을 뒤집을지 정한다
        ld a,01h                            ; 714C
        ld (gfx_set),a                      ; 714E  현재 불러온 그림 묶음
        call screen_setup                   ; 7151  화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
        ld a,02h                            ; 7154
        ld (frames_per_tick),a              ; 7156  게임 한 틱에 쓰는 화면 주사 횟수
        ret                                 ; 7159

;------------------------------------------------------------------------------
; "TILT"
txt_tilt:
        db 31h,2ch,1bh,31h,0ffh             ; 715A  "TILT"

;==============================================================================
; 제목 화면
;==============================================================================

;------------------------------------------------------------------------------
; 제목 화면. 동전이 들어오거나 시간이 다 되면 다음으로 넘어간다
;   쓰는 곳: main_loop
title:
        call title_init                     ; 715F  제목 화면을 준비한다
        call logo_init                      ; 7162  로고의 상태를 지운다
        ld hl,coin_cnt_a                    ; 7165  왼쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ld a,(hl)                           ; 7168
        inc hl                              ; 7169
        or (hl)                             ; 716A
        jp nz,insert_coin_screen            ; 716B  INSERT COIN 화면을 보여 주고 동전을 기다린다
        call tick_restart                   ; 716E  한 틱의 남은 시간을 새로 센다

; 로고를 움직이는 반복
title_loop:
        call logo_step                      ; 7171  로고 글자 여덟 개를 한 틱 움직인다
        call wait_tick_auth                 ; 7174  [보호 장치] 제목 화면에서 기다리는 동안 보호칩이 진짜인지 확인한다
        ld a,(credits)                      ; 7177  크레딧 수
        or a                                ; 717A
        ret nz                              ; 717B
        ld hl,coin_cnt_a                    ; 717C  왼쪽 투입구에 넣은 동전 중 아직 크레딧이 안 된 수
        ld a,(hl)                           ; 717F
        inc hl                              ; 7180
        or (hl)                             ; 7181
        jp nz,insert_coin_screen            ; 7182  INSERT COIN 화면을 보여 주고 동전을 기다린다
        ld hl,title_t                       ; 7185  제목 화면의 진행 시간
        inc (hl)                            ; 7188
        ld a,(hl)                           ; 7189
        cp 08h                              ; 718A  8틱마다 한 단계
        jr c,title_loop                     ; 718C
        ld (hl),00h                         ; 718E
        inc hl                              ; 7190
        inc (hl)                            ; 7191
        ld a,(hl)                           ; 7192
        cp 5ah                              ; 7193  90단계(약 12초)에서 동전 넣기 안내로
        jr c,title_loop                     ; 7195
        jp insert_coin_screen               ; 7197  INSERT COIN 화면을 보여 주고 동전을 기다린다

;------------------------------------------------------------------------------
; 제목 화면을 준비한다
;   쓰는 곳: title
title_init:
        xor a                               ; 719A
        ld (cur_player),a                   ; 719B  현재 플레이어
        call flip_set                       ; 719E  화면을 뒤집을지 정한다
        ld a,01h                            ; 71A1
        ld (gfx_set),a                      ; 71A3  현재 불러온 그림 묶음
        call screen_setup                   ; 71A6  화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
        ld a,01h                            ; 71A9
        ld (screen_mode),a                  ; 71AB  화면 상태 번호
        ld a,01h                            ; 71AE
        ld (frames_per_tick),a              ; 71B0  게임 한 틱에 쓰는 화면 주사 횟수
        call status_top                     ; 71B3  화면 위의 점수 줄과 아래의 크레딧 줄을 만든다
        call score_line                     ; 71B6  점수 줄 26글자를 화면에 옮긴다
        call show_credit                    ; 71B9  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        call copyright_print                ; 71BC  저작권 글자를 찍는다
        ; [보호 장치] 화면에 찍힌 저작권 글자 TAITO 를 다시 읽어, 53h 를 더해 81C9h 에 적어 둔다.
        ; 화면 주소(C746h)와 저장 주소를 83바이트씩 어긋나게 써서 무엇을 읽는지 숨겼다
        push iy                             ; 71BF
        push ix                             ; 71C1
        ld ix,VRAM_TXT+399h                 ; 71C3  타일맵1(글자) 28행 25열
        ld iy,spr_sorted_x3                 ; 71C7  전기 충격 화면을 지울 때 쓰는 자리
        ld b,05h                            ; 71CB
        ld c,53h                            ; 71CD
L_71CF:
        ld a,(ix-83)                        ; 71CF  C746h~C74Ah: 저작권 줄의 T A I T O
        add a,c                             ; 71D2
        ld (iy+83),a                        ; 71D3  81C9h~81CDh
        inc iy                              ; 71D6
        inc ix                              ; 71D8
        djnz L_71CF                         ; 71DA
        pop ix                              ; 71DC
        pop iy                              ; 71DE
        ret                                 ; 71E0

;------------------------------------------------------------------------------
; 화면을 뒤집을지 정한다
;   쓰는 곳: start_screen_init, fatal_screen, intro_init, tilt_screen, title_init, stage_redraw 외 1곳
flip_set:
        ld a,(dsw1)                         ; 71E1  딥스위치 1
        ld d,a                              ; 71E4
        ld a,(cur_player)                   ; 71E5  현재 플레이어
        bit 7,d                             ; 71E8  비트7: 서서 하는 기계. 켜져 있으면 2번 플레이어도 뒤집지 않는다
        jr z,L_71ED                         ; 71EA
        xor a                               ; 71EC
L_71ED:
        ld b,a                              ; 71ED
        xor a                               ; 71EE
        bit 6,d                             ; 71EF  비트6: 화면 뒤집기
        jr z,L_71F4                         ; 71F1
        inc a                               ; 71F3
L_71F4:
        xor b                               ; 71F4
        ld (flip),a                         ; 71F5  화면 뒤집기 상태
        ret                                 ; 71F8

;------------------------------------------------------------------------------
; 저작권 글자를 찍는다
;   쓰는 곳: title_init
copyright_print:
        ld a,(dsw3)                         ; 71F9  딥스위치 3
        ld hl,txt_copyright_year            ; 71FC  "© TAITO CORP
        bit 5,a                             ; 71FF  딥스위치 3 의 비트5: 연도를 보일지
        jr z,L_7206                         ; 7201
        ld hl,txt_copyright                 ; 7203  "© TAITO CORPORATION"
L_7206:
        ld de,VRAM_TXT+344h                 ; 7206  타일맵1(글자) 26행 4열
        ld bc,0018h                         ; 7209
        ldir                                ; 720C
        ret                                 ; 720E

;------------------------------------------------------------------------------
; "© TAITO CORP. MCMLXXXIII"
txt_copyright_year:
        db 24h,00h,31h,1ch,2ch,31h,2fh,00h,2eh,2fh,1fh,1ah,06h,00h,20h,2eh ; 720F  "© TAITO CORP. MC"
        db 20h,1bh,21h,21h,21h,2ch,2ch,2ch  ; 721F  "MLXXXIII"

;------------------------------------------------------------------------------
; [숨은 코드] 위와 총 버튼을 누르고 있는 동안 멈춰 있는다
;   10D5h 가 화면에 TAITO 를 쓴 다음 여기로 온다. 버튼을 놓으면 IX 에 든 주소(10D5h)로 돌아가
;   글자를 지운다.
;   쓰는 곳: secret_draw
secret_hold:
        ld c,a                              ; 7227  C = E7h: 위(비트3)와 총(비트4)만 눌린 상태
L_7228:
        ld a,(hl)                           ; 7228
        or 0c0h                             ; 7229
        cp c                                ; 722B
        ld (WATCHDOG),a                     ; 722C  워치독 초기화
        jr z,L_7228                         ; 722F  누르고 있는 동안 반복
        ld a,b                              ; 7231
        ld (secret_jump),a                  ; 7232  램의 발판을 C9h (RET) 로 바꿔, 다음 시작까지는 다시 불리지 않게 한다
        push ix                             ; 7235
        ret                                 ; 7237  RET 로 IX 의 주소로 간다

;------------------------------------------------------------------------------
; "© TAITO CORPORATION"
txt_copyright:
        db 24h,00h,31h,1ch,2ch,31h,2fh,00h,2eh,2fh,1fh,1ah,2fh,1fh,1ch,31h ; 7238  "© TAITO CORPORAT"
        db 2ch,2fh,25h,00h,00h,00h,00h,00h  ; 7248  "ION     "

;------------------------------------------------------------------------------
; 로고의 상태를 지운다
;   쓰는 곳: title
logo_init:
        ld hl,0000h                         ; 7250
        ld (title_t),hl                     ; 7253  제목 화면의 진행 시간
        ld hl,logo_state                    ; 7256  로고 글자 8개의 상태
        ld b,10h                            ; 7259
L_725B:
        ld (hl),00h                         ; 725B
        inc hl                              ; 725D
        djnz L_725B                         ; 725E
        ret                                 ; 7260

;------------------------------------------------------------------------------
; 로고 글자 여덟 개(ELEVATOR)를 한 틱 움직인다
;   쓰는 곳: title_loop
logo_step:
        call logo_keyframe                  ; 7261  지금 단계에 맞는 속도를 표에서 찾아 위치를 움직인다
        ld hl,VRAM_ELEV+008h                ; 7264  타일맵3(엘리베이터) 0행 8열
        ld (logo_vram),hl                   ; 7267  처리 중인 로고 글자의 화면 주소
        ld hl,tbl_logo_tiles                ; 726A  ELEVATOR 여덟 글자의 타일
        ld (logo_tiles),hl                  ; 726D  처리 중인 로고 글자의 타일 표 주소
        ld hl,logo_list                     ; 7270  로고 그리기 목록 8칸
        ld (logo_out),hl                    ; 7273  로고 그리기 목록의 쓰기 위치
        ; 글자마다 속도와 위치를 꺼내 그릴 타일을 정한다
        ld de,logo_state                    ; 7276  로고 글자 8개의 상태
        ld b,08h                            ; 7279

; 글자 하나
logo_letter:
        ld a,(de)                           ; 727B
        ld (logo_spd),a                     ; 727C  처리 중인 로고 글자의 속도
        inc de                              ; 727F
        ld a,(de)                           ; 7280
        ld (logo_pos),a                     ; 7281  처리 중인 로고 글자의 위치
        inc de                              ; 7284
        push de                             ; 7285
        push bc                             ; 7286
        call logo_tile                      ; 7287  글자의 어느 줄을 그릴지 정한다
        call logo_vram_calc                 ; 728A  그릴 자리의 화면 주소를 목록에 넣는다
        ld hl,(logo_vram)                   ; 728D  처리 중인 로고 글자의 화면 주소
        inc hl                              ; 7290
        inc hl                              ; 7291
        ld (logo_vram),hl                   ; 7292
        ld hl,(logo_tiles)                  ; 7295  처리 중인 로고 글자의 타일 표 주소
        ld de,0008h                         ; 7298
        add hl,de                           ; 729B
        ld (logo_tiles),hl                  ; 729C
        pop bc                              ; 729F
        pop de                              ; 72A0
        djnz logo_letter                    ; 72A1
        ; 위치 값을 두 열에 똑같이 넣는다(글자 너비가 두 칸)
        ld hl,logo_state_end                ; 72A3  로고 상태 배열의 끝
        ld b,08h                            ; 72A6
L_72A8:
        ld a,(hl)                           ; 72A8
        dec hl                              ; 72A9
        ld (hl),a                           ; 72AA
        dec hl                              ; 72AB
        djnz L_72A8                         ; 72AC
        ret                                 ; 72AE

;------------------------------------------------------------------------------
; 지금 단계에 맞는 속도를 표에서 찾아 위치를 움직인다
;   쓰는 곳: logo_step
logo_keyframe:
        ld a,(title_phase)                  ; 72AF  제목 화면의 단계
        ld c,a                              ; 72B2
        ld de,logo_state                    ; 72B3  로고 글자 8개의 상태
        ld hl,tbl_logo_key-2                ; 72B6  표의 두 바이트 앞
        ld b,08h                            ; 72B9
L_72BB:
        push bc                             ; 72BB
        push hl                             ; 72BC
        ld a,c                              ; 72BD
L_72BE:
        inc hl                              ; 72BE
        inc hl                              ; 72BF
        cp (hl)                             ; 72C0
        jr nc,L_72BE                        ; 72C1
        inc hl                              ; 72C3
        ld a,(hl)                           ; 72C4
        ld (de),a                           ; 72C5
        inc de                              ; 72C6
        ld a,(de)                           ; 72C7
        add a,(hl)                          ; 72C8
        ld (de),a                           ; 72C9
        inc de                              ; 72CA
        pop hl                              ; 72CB
        ld bc,000ch                         ; 72CC
        add hl,bc                           ; 72CF
        pop bc                              ; 72D0
        djnz L_72BB                         ; 72D1
        ret                                 ; 72D3

;------------------------------------------------------------------------------
; 로고 글자별 움직임(12바이트씩): (끝나는 단계, 속도) 쌍. 단계가 FF 면 끝까지
;   속도 FF 는 내려오기, 0 은 멈춤, 1 과 2 는 올라가기다. 짝수 글자가 한 번 더 오르내린다.
tbl_logo_key:
        db 01h,00h,15h,0ffh,1fh,02h,26h,00h,31h,0ffh,0ffh,00h ; 72D4
        db 02h,00h,16h,0ffh,1fh,01h,0ffh,00h,0ffh,00h,0ffh,00h ; 72E0
        db 03h,00h,17h,0ffh,21h,02h,26h,00h,31h,0ffh,0ffh,00h ; 72EC
        db 04h,00h,18h,0ffh,21h,01h,0ffh,00h,0ffh,00h,0ffh,00h ; 72F8
        db 05h,00h,19h,0ffh,23h,02h,26h,00h,31h,0ffh,0ffh,00h ; 7304
        db 06h,00h,1ah,0ffh,23h,01h,0ffh,00h,0ffh,00h,0ffh,00h ; 7310
        db 07h,00h,1bh,0ffh,25h,02h,26h,00h,31h,0ffh,0ffh,00h ; 731C
        db 08h,00h,1ch,0ffh,25h,01h,0ffh,00h,0ffh,00h,0ffh,00h ; 7328

;------------------------------------------------------------------------------
; 글자의 어느 줄을 그릴지 정한다
;   쓰는 곳: logo_letter
logo_tile:
        ld a,(logo_spd)                     ; 7334  처리 중인 로고 글자의 속도
        dec a                               ; 7337
        ld de,tbl_logo_blank                ; 7338  빈 타일 두 칸
        jp p,logo_tile_put                  ; 733B  올라가는 중이면 빈 타일로 지운다
        ld a,(logo_pos)                     ; 733E  처리 중인 로고 글자의 위치
        neg                                 ; 7341
        cp 20h                              ; 7343
        ld de,tbl_logo_rope                 ; 7345  줄 타일 두 칸
        jr nc,logo_tile_put                 ; 7348  글자가 다 나왔으면 줄 타일을 그린다
        and 0f8h                            ; 734A
        rrca                                ; 734C
        rrca                                ; 734D
        ld e,a                              ; 734E
        ld d,00h                            ; 734F
        ld hl,(logo_tiles)                  ; 7351  처리 중인 로고 글자의 타일 표 주소
        add hl,de                           ; 7354
        ex de,hl                            ; 7355

; 타일 주소를 목록에 넣는다
logo_tile_put:
        ld hl,(logo_out)                    ; 7356  로고 그리기 목록의 쓰기 위치
        ld (hl),e                           ; 7359
        inc hl                              ; 735A
        ld (hl),d                           ; 735B
        inc hl                              ; 735C
        ld (logo_out),hl                    ; 735D
        ret                                 ; 7360

;------------------------------------------------------------------------------
; ELEVATOR 여덟 글자의 타일(글자마다 두 칸 x 네 줄, 아래 줄부터)
tbl_logo_tiles:
        db 86h,87h,84h,85h,82h,83h,80h,81h  ; 7361
        db 8dh,8eh,8bh,8ch,8bh,00h,89h,8ah  ; 7369
        db 86h,87h,84h,85h,82h,83h,80h,81h  ; 7371
        db 95h,96h,93h,94h,91h,92h,8fh,90h  ; 7379
        db 9dh,9dh,9bh,9ch,99h,9ah,97h,98h  ; 7381
        db 0a5h,0a6h,0a3h,0a4h,0a1h,0a2h,9fh,0a0h ; 7389
        db 0abh,0ach,0a9h,0aah,0a9h,0aah,0a7h,0a8h ; 7391
        db 0b3h,0b4h,0b1h,0b2h,0afh,0b0h,0adh,0aeh ; 7399

;------------------------------------------------------------------------------
; 빈 타일 두 칸
tbl_logo_blank:
        db 00h,00h                          ; 73A1

;------------------------------------------------------------------------------
; 줄 타일 두 칸
tbl_logo_rope:
        db 0f8h,0f9h                        ; 73A3

;------------------------------------------------------------------------------
; 그릴 자리의 화면 주소를 목록에 넣는다
;   쓰는 곳: logo_letter
logo_vram_calc:
        ld a,(logo_pos)                     ; 73A5  처리 중인 로고 글자의 위치
        and 0f8h                            ; 73A8
        ld l,a                              ; 73AA
        ld h,00h                            ; 73AB
        add hl,hl                           ; 73AD
        add hl,hl                           ; 73AE
        ld a,(logo_spd)                     ; 73AF  처리 중인 로고 글자의 속도
        dec a                               ; 73B2
        jp p,L_73BE                         ; 73B3
        ld de,0020h                         ; 73B6
        add hl,de                           ; 73B9
        ld a,h                              ; 73BA
        and 03h                             ; 73BB
        ld h,a                              ; 73BD
L_73BE:
        ld de,(logo_vram)                   ; 73BE  처리 중인 로고 글자의 화면 주소
        add hl,de                           ; 73C2
        ex de,hl                            ; 73C3
        ld hl,(logo_out)                    ; 73C4  로고 그리기 목록의 쓰기 위치
        ld (hl),e                           ; 73C7
        inc hl                              ; 73C8
        ld (hl),d                           ; 73C9
        inc hl                              ; 73CA
        ld (logo_out),hl                    ; 73CB
        ret                                 ; 73CE

;==============================================================================
; 한 틱 기다리기
;==============================================================================

;------------------------------------------------------------------------------
; 다음 틱까지 기다린다. 기다리는 동안 보호칩의 램 코드를 한 바이트씩 받는다
;   쓰는 곳: stage_escape_loop, return_loop, return_shoot, screen_setup_end, insert_coin_wait, start_wait 외 12곳
wait_tick:
        call coin_to_credit                 ; 73CF  모인 동전을 크레딧으로 바꾼다
        ld a,01h                            ; 73D2
        ld (tick_wait),a                    ; 73D4  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ld hl,mcu_dl2_idx                   ; 73D7  보호칩에서 받는 둘째 램 코드의 진행 번호
        bit 6,(hl)                          ; 73DA
        jr nz,wait_tick_loop                ; 73DC  다 받았으면 바로 기다린다

; 둘째 램 코드 64바이트를 받는다. 앞 32개와 뒤 32개의 표 위치가 뒤바뀌어 있다
mcu_dl2_step:
        ld a,06h                            ; 73DE  표의 30h 부터
        bit 5,(hl)                          ; 73E0
        jr z,L_73E6                         ; 73E2
        ld a,03h                            ; 73E4  표의 18h 부터
L_73E6:
        call mcu_set_bank                   ; 73E6  보호칩 표의 위쪽 위치를 정한다
        ld a,(hl)                           ; 73E9
        inc (hl)                            ; 73EA
        rst 028h                            ; 73EB  RST 28h: 보호칩 표에서 한 바이트를 읽는다
        ld hl,mcu_dl2_idx                   ; 73EC  보호칩에서 받는 둘째 램 코드의 진행 번호
        ld c,(hl)                           ; 73EF
        add hl,bc                           ; 73F0
        ld (hl),a                           ; 73F1

; 인터럽트가 0 으로 만들 때까지
wait_tick_loop:
        ld a,(tick_wait)                    ; 73F2  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        or a                                ; 73F5
        jr nz,wait_tick_loop                ; 73F6
        ret                                 ; 73F8  이 RET (C9h) 도 아래 대조표의 첫 글자로 쓰인다

;------------------------------------------------------------------------------
; 보호칩 표의 48h~4Fh 와 똑같아야 하는 값(첫 값은 바로 위의 RET)
tbl_auth:
        db 1eh,12h,08h,1dh,02h,08h,5eh      ; 73F9

;------------------------------------------------------------------------------
; [보호 장치] 제목 화면에서 기다리는 동안 보호칩이 진짜인지 확인한다
;   난수로 고른 8개 가운데 하나를 보호칩에 물어 본체의 값과 견준다. 다르면 스택에서 엉뚱한 주소를
;   꺼내 뛰어 버리므로 프로그램이 멈춘다.
;   쓰는 곳: title_loop
wait_tick_auth:
        call coin_to_credit                 ; 7400  모인 동전을 크레딧으로 바꾼다
        ld a,01h                            ; 7403
        ld (tick_wait),a                    ; 7405  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        ld hl,mcu_dl2_idx                   ; 7408  보호칩에서 받는 둘째 램 코드의 진행 번호
        bit 6,(hl)                          ; 740B
        jr z,mcu_dl2_step                   ; 740D  둘째 램 코드 64바이트를 받는다
        ld a,09h                            ; 740F
        call mcu_set_bank                   ; 7411  표의 48h 부터
        ld a,(tick_wait)                    ; 7414
        or a                                ; 7417
        ret z                               ; 7418
        ld a,(rng)                          ; 7419  난수 상태
        and 07h                             ; 741C
        ld c,a                              ; 741E
        ld b,00h                            ; 741F
        rst 028h                            ; 7421  RST 28h: 보호칩 표에서 한 바이트를 읽는다
        ld hl,tbl_auth-1                    ; 7422
        add hl,bc                           ; 7425
        xor (hl)                            ; 7426  같아야 0
        jr z,wait_tick_loop                 ; 7427  인터럽트가 0 으로 만들 때까지
        ; 다르다: 돌아갈 주소를 네 번 버리고 엉뚱한 곳으로 뛴다
        pop hl                              ; 7429
        pop bc                              ; 742A
        pop de                              ; 742B
        pop ix                              ; 742C
        jp (ix)                             ; 742E  멈춤

;------------------------------------------------------------------------------
; 화면 주사 때의 제목 화면
;   쓰는 곳: vbl_mode1
title_vbl:
        call logo_vbl                       ; 7430  로고의 열 스크롤 16칸과 타일을 옮긴다
        call action_vbl                     ; 7433  정해진 단계마다 ACTION 의 글자를 하나씩 놓는다
        ret                                 ; 7436

;------------------------------------------------------------------------------
; 로고의 열 스크롤 16칸과 타일을 옮긴다
;   쓰는 곳: title_vbl
logo_vbl:
        ld hl,logo_state                    ; 7437  로고 글자 8개의 상태
        ld de,COLSCR+048h                   ; 743A  열 스크롤 +48
        ldi                                 ; 743D
        ldi                                 ; 743F
        ldi                                 ; 7441
        ldi                                 ; 7443
        ldi                                 ; 7445
        ldi                                 ; 7447
        ldi                                 ; 7449
        ldi                                 ; 744B
        ldi                                 ; 744D
        ldi                                 ; 744F
        ldi                                 ; 7451
        ldi                                 ; 7453
        ldi                                 ; 7455
        ldi                                 ; 7457
        ldi                                 ; 7459
        ldi                                 ; 745B
        ld hl,logo_list                     ; 745D  로고 그리기 목록 8칸
        ld b,08h                            ; 7460
L_7462:
        push bc                             ; 7462
        ld c,(hl)                           ; 7463
        inc hl                              ; 7464
        ld b,(hl)                           ; 7465
        inc hl                              ; 7466
        ld e,(hl)                           ; 7467
        inc hl                              ; 7468
        ld d,(hl)                           ; 7469
        inc hl                              ; 746A
        ld a,(bc)                           ; 746B
        ld (de),a                           ; 746C
        inc bc                              ; 746D
        inc de                              ; 746E
        ld a,(bc)                           ; 746F
        ld (de),a                           ; 7470
        pop bc                              ; 7471
        djnz L_7462                         ; 7472
        ret                                 ; 7474

;------------------------------------------------------------------------------
; 정해진 단계마다 ACTION 의 글자를 하나씩 놓는다
;   쓰는 곳: title_vbl
action_vbl:
        ld a,(title_phase)                  ; 7475  제목 화면의 단계
        ld hl,tbl_action_phase              ; 7478  지우기, A, C, T, I, O, N 이 나타나는 단계
        cp (hl)                             ; 747B
        jp z,action_clear                   ; 747C  ACTION 이 들어갈 자리의 줄을 지운다
        inc hl                              ; 747F
        cp (hl)                             ; 7480
        jr z,action_a                       ; 7481  A
        inc hl                              ; 7483
        cp (hl)                             ; 7484
        jr z,action_c                       ; 7485  C
        inc hl                              ; 7487
        cp (hl)                             ; 7488
        jr z,action_t                       ; 7489  T
        inc hl                              ; 748B
        cp (hl)                             ; 748C
        jr z,action_i                       ; 748D  I
        inc hl                              ; 748F
        cp (hl)                             ; 7490
        jr z,action_o                       ; 7491  O
        inc hl                              ; 7493
        cp (hl)                             ; 7494
        jr z,action_n                       ; 7495  N 과 총을 든 사람
        ret                                 ; 7497

;------------------------------------------------------------------------------
; 지우기, A, C, T, I, O, N 이 나타나는 단계
tbl_action_phase:
        db 30h,32h,36h,3ah,3eh,42h,46h      ; 7498

; A
action_a:
        ld hl,tbl_act_a                     ; 749F  A 의 타일
        ld de,VRAM_MAP+1e6h                 ; 74A2  타일맵2(건물) 15행 6열
        jr put_3x6                          ; 74A5  타일 3칸 x 6줄을 놓는다

; C
action_c:
        ld hl,tbl_act_c                     ; 74A7  C 의 타일
        ld de,VRAM_MAP+1e9h                 ; 74AA  타일맵2(건물) 15행 9열
        jr put_3x6                          ; 74AD  타일 3칸 x 6줄을 놓는다

; T
action_t:
        ld hl,tbl_act_t                     ; 74AF  T 의 타일
        ld de,VRAM_MAP+1ech                 ; 74B2  타일맵2(건물) 15행 12열
        jr put_3x6                          ; 74B5  타일 3칸 x 6줄을 놓는다

; O
action_o:
        ld hl,tbl_act_o                     ; 74B7  O 의 타일
        ld de,VRAM_MAP+1f1h                 ; 74BA  타일맵2(건물) 15행 17열

; 타일 3칸 x 6줄을 놓는다
put_3x6:
        ld a,06h                            ; 74BD
L_74BF:
        ldi                                 ; 74BF
        ldi                                 ; 74C1
        ldi                                 ; 74C3
        ex de,hl                            ; 74C5
        ld bc,001dh                         ; 74C6
        add hl,bc                           ; 74C9
        ex de,hl                            ; 74CA
        dec a                               ; 74CB
        jr nz,L_74BF                        ; 74CC
        ret                                 ; 74CE

; I (2칸 x 6줄)
action_i:
        ld hl,tbl_act_i                     ; 74CF  I 의 타일
        ld de,VRAM_MAP+1efh                 ; 74D2  타일맵2(건물) 15행 15열
        ld a,06h                            ; 74D5
L_74D7:
        ldi                                 ; 74D7
        ldi                                 ; 74D9
        ex de,hl                            ; 74DB
        ld bc,001eh                         ; 74DC
        add hl,bc                           ; 74DF
        ex de,hl                            ; 74E0
        dec a                               ; 74E1
        jr nz,L_74D7                        ; 74E2
        ret                                 ; 74E4

; N 과 총을 든 사람(6칸 x 8줄)
action_n:
        ld hl,tbl_act_n                     ; 74E5  N 과 총을 든 사람의 타일
        ld de,VRAM_MAP+1b4h                 ; 74E8  타일맵2(건물) 13행 20열
        ld a,08h                            ; 74EB
L_74ED:
        ldi                                 ; 74ED
        ldi                                 ; 74EF
        ldi                                 ; 74F1
        ldi                                 ; 74F3
        ldi                                 ; 74F5
        ldi                                 ; 74F7
        ex de,hl                            ; 74F9
        ld bc,001ah                         ; 74FA
        add hl,bc                           ; 74FD
        ex de,hl                            ; 74FE
        dec a                               ; 74FF
        jr nz,L_74ED                        ; 7500
        ret                                 ; 7502

; ACTION 이 들어갈 자리의 줄을 지운다
action_clear:
        ld hl,VRAM_ELEV+3a8h                ; 7503  타일맵3(엘리베이터) 29행 8열
        ld de,0ffd0h                        ; 7506
        xor a                               ; 7509
        ld c,07h                            ; 750A
L_750C:
        ld b,10h                            ; 750C
L_750E:
        ld (hl),a                           ; 750E
        inc hl                              ; 750F
        djnz L_750E                         ; 7510
        add hl,de                           ; 7512
        dec c                               ; 7513
        jr nz,L_750C                        ; 7514
        ret                                 ; 7516

;------------------------------------------------------------------------------
; A 의 타일
tbl_act_a:
        db 9eh,0b5h,00h                     ; 7517
        db 0c8h,0c9h,0cah                   ; 751A
        db 0dch,0ddh,0deh                   ; 751D
        db 0f0h,0f1h,0f2h                   ; 7520
        db 53h,54h,55h                      ; 7523
        db 66h,67h,68h                      ; 7526

;------------------------------------------------------------------------------
; C 의 타일
tbl_act_c:
        db 0b7h,0b8h,0b9h                   ; 7529
        db 0cbh,0cch,0cdh                   ; 752C
        db 0dfh,0e0h,0e1h                   ; 752F
        db 0f3h,0f4h,0f5h                   ; 7532
        db 56h,57h,58h                      ; 7535
        db 69h,6ah,6bh                      ; 7538

;------------------------------------------------------------------------------
; T 의 타일
tbl_act_t:
        db 0bah,0bbh,0bch                   ; 753B
        db 0ceh,0cfh,0d0h                   ; 753E
        db 0e2h,0e3h,0e4h                   ; 7541
        db 0f6h,0f7h,00h                    ; 7544
        db 59h,5ah,00h                      ; 7547
        db 6ch,6dh,6eh                      ; 754A

;------------------------------------------------------------------------------
; I 의 타일
tbl_act_i:
        db 0bdh,0beh                        ; 754D
        db 0d1h,0d2h                        ; 754F
        db 0e5h,0e6h                        ; 7551
        db 0e5h,0e6h                        ; 7553
        db 5bh,5ch                          ; 7555
        db 6fh,70h                          ; 7557

;------------------------------------------------------------------------------
; O 의 타일
tbl_act_o:
        db 0bfh,0c0h,0c1h                   ; 7559
        db 0d3h,0d4h,0d5h                   ; 755C
        db 0e7h,0e8h,0e9h                   ; 755F
        db 0fah,0fbh,0fch                   ; 7562
        db 5dh,5eh,5fh                      ; 7565
        db 71h,72h,73h                      ; 7568

;------------------------------------------------------------------------------
; N 과 총을 든 사람의 타일
tbl_act_n:
        db 7ah,7bh,7ch,7dh,7eh,00h          ; 756B
        db 7fh,0b6h,52h,65h,79h,00h         ; 7571
        db 0c2h,0c3h,0c4h,0c5h,0c6h,0c7h    ; 7577
        db 0d6h,0d7h,0d8h,0d9h,0dah,0dbh    ; 757D
        db 0eah,0ebh,0ech,0edh,0eeh,0efh    ; 7583
        db 0fdh,0feh,0ffh,50h,51h,00h       ; 7589
        db 60h,61h,62h,63h,64h,00h          ; 758F
        db 74h,75h,76h,77h,78h,00h          ; 7595

;==============================================================================
; 스테이지의 반복
;==============================================================================

;------------------------------------------------------------------------------
; 스테이지를 이어서 시작한다(되살아났을 때)
;   쓰는 곳: demo_common, play_resume
stage_resume:
        call stage_redraw                   ; 759B  화면을 다시 만든다

;------------------------------------------------------------------------------
; 스테이지를 시작한다
;   쓰는 곳: play_turn, stage_cleared
stage_start:
        call stage_vars_reset               ; 759E  움직이는 것들을 비운다
        xor a                               ; 75A1
        ld (death_music),a                  ; 75A2  죽는 순간 배경음악을 이미 껐는지

; 한 틱씩 되풀이한다
stage_loop:
        call stage_tick                     ; 75A5  게임 한 틱에 하는 일의 순서
        call wait_tick                      ; 75A8  다음 틱까지 기다린다
        ld a,(demo_mode)                    ; 75AB  데모 상태
        or a                                ; 75AE
        jr z,L_75B6                         ; 75AF  데모가 아니면
        ld a,(credits)                      ; 75B1  크레딧 수
        or a                                ; 75B4
        ret nz                              ; 75B5  데모 중에 동전이 들어오면 바로 끝낸다
L_75B6:
        ld ix,player                        ; 75B6  주인공 구조체
        call stage_death_bgm                ; 75BA  쓰러지기 시작하는 순간 배경음악을 멈춘다
        ld a,(ix+ACT_MOTION)                ; 75BD  동작
        cp 0ffh                             ; 75C0  없음인가
        jp z,stage_death                    ; 75C2  다 쓰러졌다
        cp 05h                              ; 75C5  쓰러짐인가
        jp nc,stage_loop                    ; 75C7  쓰러지는 중
        ld a,(ix+ACT_LOC)                   ; 75CA  있는 곳
        cp 02h                              ; 75CD  엘리베이터 지붕인가
        jp nc,stage_loop                    ; 75CF  복도나 엘리베이터 안에 있을 때만 스테이지 끝을 본다
        ; NOP 13바이트. 개발 중에 있던 조건 하나를 지운 자리로 보인다(추측)
        nop                                 ; 75D2
        nop                                 ; 75D3
        nop                                 ; 75D4
        nop                                 ; 75D5
        nop                                 ; 75D6
        nop                                 ; 75D7
        nop                                 ; 75D8
        nop                                 ; 75D9
        nop                                 ; 75DA
        nop                                 ; 75DB
        nop                                 ; 75DC
        nop                                 ; 75DD
        nop                                 ; 75DE
        ld a,(ix+ACT_FLOOR)                 ; 75DF  층
        or a                                ; 75E2
        jr nz,stage_loop                    ; 75E3  지하에 닿았는가
        jp stage_cleared                    ; 75E5  지하에 닿았다

;------------------------------------------------------------------------------
; 쓰러지기 시작하는 순간 배경음악을 멈춘다
;   쓰는 곳: stage_loop
stage_death_bgm:
        ld a,(ix+ACT_MOTION)                ; 75E8  동작
        cp 05h                              ; 75EB  쓰러짐인가
        ret c                               ; 75ED
        cp 07h                              ; 75EE  발차기인가
        ret nc                              ; 75F0
        ld a,(death_music)                  ; 75F1  죽는 순간 배경음악을 이미 껐는지
        or a                                ; 75F4
        ret nz                              ; 75F5
        inc a                               ; 75F6
        ld (death_music),a                  ; 75F7
        call bgm_stop                       ; 75FA  배경음악을 멈춘다
        ret                                 ; 75FD

; 죽었을 때. [보호 장치] 저작권 글자를 여기서 확인한다
stage_death:
        call bgm_stop                       ; 75FE  배경음악을 멈춘다
        ; 8194h + 39h = 81CDh 부터 거꾸로 다섯 글자를 더한다
        ld de,copyright_calc                ; 7601  저작권 글자 합을 엉뚱한 자리에서 빼서 찾는 기준점
        ld l,39h                            ; 7604
        ld h,00h                            ; 7606
        add hl,de                           ; 7608
        ex de,hl                            ; 7609  EX DE,HL 이 두 번 겹쳐 있다. 아무 효과가 없다
        ex de,hl                            ; 760A
        ld b,05h                            ; 760B
        xor a                               ; 760D
L_760E:
        add a,(hl)                          ; 760E
        dec hl                              ; 760F
        djnz L_760E                         ; 7610
        cp 78h                              ; 7612  T+A+I+T+O + 5 x 53h 의 아래 8비트
        nop                                 ; 7614  NOP 하나가 남아 있다
        jr z,death_pause                    ; 7615  잠깐 멈춘다
        ; 틀렸으면 85C1h + 81h = 8642h 에 81h 를 쓴다. 정전될 때 스테이지 시간이 난수로 바뀐다
        ld e,81h                            ; 7617
        ld d,00h                            ; 7619
        ld hl,chk2_ptr                      ; 761B  둘째 검사합의 읽는 위치
        add hl,de                           ; 761E
        ld (hl),e                           ; 761F
        ; 보호칩에도 잘못된 값을 보내 이상을 알린다
        ld a,(mcu_beat)                     ; 7620  보호칩에 보내는 심장박동 값
        xor 99h                             ; 7623
        rst 020h                            ; 7625  RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다

; 잠깐 멈춘다(약 0.05초)
death_pause:
        ld bc,2000h                         ; 7626
L_7629:
        dec bc                              ; 7629
        ld a,b                              ; 762A
        or c                                ; 762B
        jr nz,L_7629                        ; 762C
        ld a,0c0h                           ; 762E
        ld (SND_CMD),a                      ; 7630  사운드 CPU 에 보내는 명령
        ld a,(player+ACT_FLOOR)             ; 7633  주인공 층
        cp 05h                              ; 7636  5층 아래에서 죽으면 5층에서 다시 시작한다
        jp nc,L_763D                        ; 7638
        ld a,05h                            ; 763B
L_763D:
        ld (start_floor),a                  ; 763D  시작하거나 되살아날 층
        ld a,(dsw3)                         ; 7640  딥스위치 3
        bit 6,a                             ; 7643  무적이면 목숨이 줄지 않는다
        jr nz,death_ret                     ; 7645  A = 1: 이어서 하기
        ld hl,lives                         ; 7647  남은 목숨
        dec (hl)                            ; 764A

; A = 1: 이어서 하기
death_ret:
        ld a,01h                            ; 764B
        ret                                 ; 764D

; 지하에 닿았다
stage_cleared:
        call stage_end                      ; 764E  지하에 도착한 뒤의 처리
        push af                             ; 7651
        ld a,0c0h                           ; 7652
        ld (SND_CMD),a                      ; 7654  사운드 CPU 에 보내는 명령
        pop af                              ; 7657
        or a                                ; 7658
        ret z                               ; 7659  0 이면 다음 라운드
        call bgm_start                      ; 765A  빠뜨린 문서가 있으면 음악을 다시 틀고 계속한다
        jp stage_start                      ; 765D  스테이지를 시작한다

;------------------------------------------------------------------------------
; 화면을 다시 만든다(되살아났을 때)
;   쓰는 곳: stage_resume
stage_redraw:
        call flip_set                       ; 7660  화면을 뒤집을지 정한다
        xor a                               ; 7663
        ld (gfx_set),a                      ; 7664  현재 불러온 그림 묶음
        call screen_setup                   ; 7667  화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
        call status_bar                     ; 766A  화면 아래의 벽돌 땅을 그린다
        call stage_scroll_init              ; 766D  시작 층에 맞춰 화면을 처음부터 그린다
        call elev_init2                     ; 7670  2단 여부는 그대로 두고 나머지를 다시 만든다
        call stage_bonus_calc               ; 7673  스테이지 보너스를 계산한다: 1,000 x , 최대 10,000
        call player_init                    ; 7676  주인공을 시작 층에 세운다
        ret                                 ; 7679

;------------------------------------------------------------------------------
; 움직이는 것들을 비운다
;   쓰는 곳: stage_start
stage_vars_reset:
        xor a                               ; 767A
        ld (tick_wait),a                    ; 767B  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        call car_reset                      ; 767E  도주 차 연출을 처음 상태로
        call enemies_init                   ; 7681  적 네 명과 스프라이트를 비운다
        call bullets_init                   ; 7684  총알 일곱 개를 비운다
        call lamp_reset                     ; 7687  떨어지는 전등을 없애고 불을 켠다
        call doors_init                     ; 768A  열린 문 두 개와 그 스프라이트를 비운다
        call stage_bonus_calc               ; 768D  스테이지 보너스를 계산한다: 1,000 x , 최대 10,000
        call buttons_reset                  ; 7690  버튼 기억을 지운다
        ld a,(tick_speed)                   ; 7693  한 틱의 화면 주사 횟수 원본
        ld (frames_per_tick),a              ; 7696  게임 한 틱에 쓰는 화면 주사 횟수
        ld a,05h                            ; 7699
        ld (screen_mode),a                  ; 769B  화면 상태 번호
        call tick_restart                   ; 769E  한 틱의 남은 시간을 새로 센다
        ret                                 ; 76A1

;------------------------------------------------------------------------------
; 게임 한 틱에 하는 일의 순서
;   쓰는 곳: stage_loop
stage_tick:
        call read_input                     ; 76A2  조작을 읽어 주인공의 조작 비트로 바꾼다
        call scroll_update                  ; 76A5  주인공을 따라 화면을 위아래로 움직인다
        call elevators_update               ; 76A8  엘리베이터 11대를 움직이고 그린다
        call doors_update                   ; 76AB  열린 문 두 개를 진행시키고, 고칠 타일 목록을 만든다
        call lamp_update                    ; 76AE  떨어지는 전등의 한 틱
        call enemies_ai                     ; 76B1  적 네 명을 차례로 판단시킨다
        call player_update                  ; 76B4  주인공의 한 틱
        call kick_enemies                   ; 76B7  뛰어 차기에 맞은 적이 있는지 본다
        call enemies_update                 ; 76BA  적 네 명의 한 틱
        call bullets_update                 ; 76BD  총알 일곱 개의 한 틱
        call car_update                     ; 76C0  지하의 도주 차를 움직인다
        call spr_sort                       ; 76C3  스프라이트 24칸을 우선순위 순서로 늘어놓는다
        ret                                 ; 76C6

;==============================================================================
; 안내 글자
;==============================================================================

;------------------------------------------------------------------------------
; GAME OVER 를 띄운다
;   쓰는 곳: play_over
show_game_over:
        call hiscore_check                  ; 76C7  최고 점수를 넘었으면 바꾼다
        ld a,0c0h                           ; 76CA
        ld (SND_CMD),a                      ; 76CC  사운드 CPU 에 보내는 명령
        xor a                               ; 76CF
        ld (msg_kind),a                     ; 76D0  안내 글자의 종류
        jr msg_show                         ; 76D3  안내 글자를 띄우고 기다린다

;------------------------------------------------------------------------------
; 2인용이면 PLAYER 번호를 띄운다
;   쓰는 곳: play_turn, play_resume
show_player:
        ld a,(num_players)                  ; 76D5  플레이어 수
        dec a                               ; 76D8
        ret z                               ; 76D9
        ld a,01h                            ; 76DA
        ld (msg_kind),a                     ; 76DC  안내 글자의 종류
        jr msg_show                         ; 76DF  안내 글자를 띄우고 기다린다

; 안내 글자를 띄우고 기다린다
msg_show:
        call msg_init                       ; 76E1  안내 화면을 만든다
        call tick_restart                   ; 76E4  한 틱의 남은 시간을 새로 센다
L_76E7:
        call wait_tick                      ; 76E7  다음 틱까지 기다린다
        ld hl,(msg_wait)                    ; 76EA  안내 글자를 보여 줄 남은 시간
        dec hl                              ; 76ED
        ld (msg_wait),hl                    ; 76EE
        ld a,h                              ; 76F1
        or l                                ; 76F2
        jr nz,L_76E7                        ; 76F3
        ret                                 ; 76F5

;------------------------------------------------------------------------------
; 안내 화면을 만든다
;   쓰는 곳: msg_show
msg_init:
        xor a                               ; 76F6
        ld (tick_wait),a                    ; 76F7  주 루프가 1 을 넣고 기다리면 인터럽트가 0 으로 되돌린다
        call flip_set                       ; 76FA  화면을 뒤집을지 정한다
        ld a,01h                            ; 76FD
        ld (gfx_set),a                      ; 76FF  현재 불러온 그림 묶음
        call screen_setup                   ; 7702  화면을 끄고 비운 뒤, 그림 묶음을 글자 모양 램으로 옮긴다
        ld a,08h                            ; 7705
        ld (screen_mode),a                  ; 7707  화면 상태 번호
        ld a,02h                            ; 770A
        ld (frames_per_tick),a              ; 770C  게임 한 틱에 쓰는 화면 주사 횟수
        call status_top                     ; 770F  화면 위의 점수 줄과 아래의 크레딧 줄을 만든다
        call score_line                     ; 7712  점수 줄 26글자를 화면에 옮긴다
        call show_credit                    ; 7715  화면 오른쪽 아래의 크레딧 숫자나 FREE PLAY 를 찍는다
        ld a,(msg_kind)                     ; 7718  안내 글자의 종류
        or a                                ; 771B
        jr nz,msg_player                    ; 771C  PLAYER n
        call msg_over                       ; 771E  GAME OVER
        ret                                 ; 7721

; PLAYER n
msg_player:
        call msg_player_text                ; 7722  "PLAYER< >" 와 번호
        ld hl,003ch                         ; 7725  60틱
        ld (msg_wait),hl                    ; 7728  안내 글자를 보여 줄 남은 시간
        ret                                 ; 772B

;------------------------------------------------------------------------------
; GAME OVER
;   쓰는 곳: msg_init
msg_over:
        ld a,(msg_which)                    ; 772C  GAME OVER 에 플레이어 번호를 붙일지
        or a                                ; 772F
        jr nz,L_7738                        ; 7730
        ld a,(num_players)                  ; 7732  플레이어 수
        dec a                               ; 7735
        jr nz,msg_over_2p                   ; 7736  2인용에서는 누구의 게임 오버인지 함께 띄운다
L_7738:
        ld hl,txt_game_over                 ; 7738  "GAME OVER"
        ld de,VRAM_TXT+1abh                 ; 773B  타일맵1(글자) 13행 11열
        call print                          ; 773E  FF 가 나올 때까지 글자를 찍는다
        ld a,0cah                           ; 7741  게임 오버 소리
        ld (SND_CMD),a                      ; 7743  사운드 CPU 에 보내는 명령
        ld hl,0078h                         ; 7746
        ld (msg_wait),hl                    ; 7749  안내 글자를 보여 줄 남은 시간
        ret                                 ; 774C

; 2인용에서는 누구의 게임 오버인지 함께 띄운다
msg_over_2p:
        ld hl,txt_player_over               ; 774D  "PLAYER< > GAME OVER"
        ld de,VRAM_TXT+227h                 ; 7750  타일맵1(글자) 17행 7열
        call print                          ; 7753  FF 가 나올 때까지 글자를 찍는다
        ld a,(cur_player)                   ; 7756  현재 플레이어
        add a,11h                           ; 7759  숫자 타일
        ld (VRAM_TXT+22eh),a                ; 775B  타일맵1(글자) 17행 14열
        ld hl,003ch                         ; 775E
        ld (msg_wait),hl                    ; 7761  안내 글자를 보여 줄 남은 시간
        ret                                 ; 7764

;------------------------------------------------------------------------------
; "GAME OVER"
txt_game_over:
        db 28h,1ch,20h,1eh,00h,2fh,23h,1eh,1fh,0ffh ; 7765  "GAME OVER"

;------------------------------------------------------------------------------
; "PLAYER< > GAME OVER"
txt_player_over:
        db 1ah,1bh,1ch,1dh,1eh,1fh,04h,00h,05h,00h,28h,1ch,20h,1eh,00h,2fh ; 776F  "PLAYER< > GAME O"
        db 23h,1eh,1fh,0ffh                 ; 777F  "VER"

;------------------------------------------------------------------------------
; "PLAYER< >" 와 번호
;   쓰는 곳: msg_player
msg_player_text:
        ld hl,txt_player                    ; 7783  "PLAYER< >"
        ld de,VRAM_TXT+1cch                 ; 7786  타일맵1(글자) 14행 12열
        call print                          ; 7789  FF 가 나올 때까지 글자를 찍는다
        ld a,(cur_player)                   ; 778C  현재 플레이어
        add a,11h                           ; 778F
        ld (VRAM_TXT+1d3h),a                ; 7791  타일맵1(글자) 14행 19열
        ret                                 ; 7794

;------------------------------------------------------------------------------
; "PLAYER< >"
txt_player:
        db 1ah,1bh,1ch,1dh,1eh,1fh,04h,00h,05h,0ffh ; 7795  "PLAYER< >"

;==============================================================================
; 보호칩과의 통신
;==============================================================================

;------------------------------------------------------------------------------
; 보호칩과 처음 인사한다(정상이면 Z)
;   쓰는 곳: boot
mcu_hello:
        ld a,(MCU_DATA)                     ; 779F  남아 있던 값을 버린다
        ld a,(7ff4h)                        ; 77A2  인사말 52h. 명령처럼 꾸민 자료(7FF3h)의 가운데 바이트다
        ld hl,mcu_key                       ; 77A5  보호칩 통신의 암호 열쇠
        ld (hl),00h                         ; 77A8  열쇠 0 으로 시작
        push hl                             ; 77AA
        call mcu_send                       ; 77AB  A 를 열쇠만큼 빼서 보호칩에 보낸다
        call mcu_recv                       ; 77AE  보호칩의 값을 기다려 받고, 암호를 풀어 A 에 돌려준다
        pop hl                              ; 77B1
        cp 17h                              ; 77B2  정답은 17h
        ld a,58h                            ; 77B4  그 뒤의 첫 열쇠
        ld (hl),a                           ; 77B6
        set 0,a                             ; 77B7  첫 심장박동 값 59h
        ld (mcu_beat),a                     ; 77B9  보호칩에 보내는 심장박동 값
        ret                                 ; 77BC

;------------------------------------------------------------------------------
; 보호칩의 값을 기다려 받고, 암호를 풀어 A 에 돌려준다
;   쓰는 곳: rst28_query, mcu_hello
mcu_recv:
        ld a,(mcu_key)                      ; 77BD  보호칩 통신의 암호 열쇠
        ld hl,MCU_STAT                      ; 77C0  보호칩 상태
L_77C3:
        bit 1,(hl)                          ; 77C3
        jr z,L_77C3                         ; 77C5  보호칩이 값을 놓을 때까지 끝없이 기다린다. 칩이 없으면 여기서 멈춘다
        dec hl                              ; 77C7
        ld l,(hl)                           ; 77C8
        add a,l                             ; 77C9
        push af                             ; 77CA
        ld a,l                              ; 77CB
        rst 010h                            ; 77CC  열쇠를 굴린다
        pop af                              ; 77CD
        ret                                 ; 77CE

;------------------------------------------------------------------------------
; A 를 열쇠만큼 빼서 보호칩에 보낸다(열쇠는 굴리지 않는다)
;   쓰는 곳: rst20_send, irq_common, mcu_hello
mcu_send:
        ld hl,mcu_key                       ; 77CF  보호칩 통신의 암호 열쇠
        sub (hl)                            ; 77D2
        ld hl,MCU_STAT                      ; 77D3  보호칩 상태
L_77D6:
        bit 0,(hl)                          ; 77D6
        jr z,L_77D6                         ; 77D8  보호칩이 앞의 값을 가져갈 때까지
        dec hl                              ; 77DA
        ld (hl),a                           ; 77DB
        ret                                 ; 77DC

;------------------------------------------------------------------------------
; 보호칩 표의 위쪽 위치를 정한다(A x 8)
;   쓰는 곳: elev_take_cmds, mcu_dl2_step, wait_tick_auth
mcu_set_bank:
        and 7fh                             ; 77DD
        or 40h                              ; 77DF
        rst 020h                            ; 77E1  RST 20h: A 를 암호화해 보호칩에 보내고 열쇠를 굴린다
        ret                                 ; 77E2

;==============================================================================
; 팔레트, 데모, 글자 모양, 검사용 숫자
;==============================================================================

;------------------------------------------------------------------------------
; 게임용 팔레트 네 벌(한 벌 = 8색 x 8묶음, 색 하나에 2바이트)
;   라운드가 바뀔 때마다 다음 벌을 쓴다. 0번이 첫 라운드와 데모의 색이다.
tbl_palette:
        db 01h,0ffh,00h,19h,00h,00h,01h,6dh,00h,0a7h,00h,53h,00h,0ah,00h,3fh ; 77E3  색 000 746 777 222 530 654 765 700
        db 01h,0ffh,00h,92h,01h,92h,00h,49h,01h,0b1h,00h,3fh,00h,00h,01h,6dh ; 77F3  색 000 555 155 666 116 700 777 222
        db 00h,98h,01h,0a4h,01h,0b6h,00h,92h,00h,11h,00h,92h,00h,49h,01h,0f8h ; 7803  색 547 133 111 555 756 555 666 007
        db 01h,0ffh,01h,0e2h,01h,0ffh,01h,0ffh,01h,0ffh,00h,3fh,01h,24h,01h,0ffh ; 7813  색 000 035 000 000 000 700 333 000
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,0ffh ; 7823  색 000 700 530 654 765 777 764 000
        db 01h,0ffh,01h,0fah,01h,0e2h,01h,0ffh,01h,0ffh,01h,24h,01h,0ffh,01h,0fah ; 7833  색 000 005 035 000 000 333 000 005
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,6dh ; 7843  색 000 700 530 654 765 777 764 222
        db 01h,0ffh,01h,0f8h,00h,92h,00h,49h,01h,92h,00h,00h,01h,6dh,01h,0fah ; 7853  색 000 007 555 666 155 777 222 005

;------------------------------------------------------------------------------
; 둘째 벌
tbl_palette1:
        db 01h,0ffh,00h,19h,00h,00h,01h,6dh,00h,0a7h,00h,53h,00h,0ah,00h,03h ; 7863  색 000 746 777 222 530 654 765 774
        db 01h,0ffh,00h,92h,00h,59h,00h,49h,01h,0b1h,00h,3fh,00h,00h,01h,6dh ; 7873  색 000 555 646 666 116 700 777 222
        db 00h,98h,00h,08h,01h,0b6h,00h,92h,00h,80h,00h,92h,00h,49h,01h,0f8h ; 7883  색 547 767 111 555 577 555 666 007
        db 01h,0ffh,01h,0e2h,01h,0ffh,01h,0ffh,01h,0ffh,00h,3fh,01h,24h,01h,0ffh ; 7893  색 000 035 000 000 000 700 333 000
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,0ffh ; 78A3  색 000 700 530 654 765 777 764 000
        db 01h,0ffh,01h,0fah,01h,0e2h,01h,0ffh,01h,0ffh,01h,24h,01h,0ffh,01h,0fah ; 78B3  색 000 005 035 000 000 333 000 005
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,6dh ; 78C3  색 000 700 530 654 765 777 764 222
        db 01h,0ffh,01h,0f8h,00h,92h,00h,49h,00h,59h,00h,00h,01h,6dh,01h,0fah ; 78D3  색 000 007 555 666 646 777 222 005

;------------------------------------------------------------------------------
; 셋째 벌
tbl_palette2:
        db 01h,0ffh,00h,19h,00h,00h,01h,6dh,00h,0a7h,00h,53h,00h,0ah,00h,3fh ; 78E3  색 000 746 777 222 530 654 765 700
        db 01h,0ffh,00h,92h,00h,40h,00h,49h,01h,0b1h,00h,3fh,00h,00h,01h,6dh ; 78F3  색 000 555 677 666 116 700 777 222
        db 00h,98h,01h,0d1h,01h,0b6h,00h,92h,00h,1ah,00h,92h,00h,49h,01h,0f8h ; 7903  색 547 056 111 555 745 555 666 007
        db 01h,0ffh,01h,0e2h,01h,0ffh,01h,0ffh,01h,0ffh,00h,3fh,01h,24h,01h,0ffh ; 7913  색 000 035 000 000 000 700 333 000
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,0ffh ; 7923  색 000 700 530 654 765 777 764 000
        db 01h,0ffh,01h,0fah,01h,0e2h,01h,0ffh,01h,0ffh,01h,24h,01h,0ffh,01h,0fah ; 7933  색 000 005 035 000 000 333 000 005
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,6dh ; 7943  색 000 700 530 654 765 777 764 222
        db 01h,0ffh,01h,0f8h,00h,92h,00h,49h,00h,40h,00h,00h,01h,6dh,01h,0fah ; 7953  색 000 007 555 666 677 777 222 005

;------------------------------------------------------------------------------
; 넷째 벌
tbl_palette3:
        db 01h,0ffh,00h,19h,00h,00h,01h,6dh,00h,0a7h,00h,53h,00h,0ah,00h,87h ; 7963  색 000 746 777 222 530 654 765 570
        db 01h,0ffh,00h,92h,00h,0dbh,00h,49h,01h,0b1h,00h,3fh,00h,00h,01h,6dh ; 7973  색 000 555 444 666 116 700 777 222
        db 00h,98h,01h,0ffh,01h,0b6h,00h,92h,01h,89h,00h,92h,00h,49h,01h,0f8h ; 7983  색 547 000 111 555 166 555 666 007
        db 01h,0ffh,01h,0e2h,01h,0ffh,01h,0ffh,01h,0ffh,00h,3fh,01h,24h,01h,0ffh ; 7993  색 000 035 000 000 000 700 333 000
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,0ffh ; 79A3  색 000 700 530 654 765 777 764 000
        db 01h,0ffh,01h,0fah,01h,0e2h,01h,0ffh,01h,0ffh,01h,24h,01h,0ffh,01h,0fah ; 79B3  색 000 005 035 000 000 333 000 005
        db 01h,0ffh,00h,3fh,00h,0a7h,00h,53h,00h,0ah,00h,00h,00h,0bh,01h,6dh ; 79C3  색 000 700 530 654 765 777 764 222
        db 01h,0ffh,01h,0f8h,00h,92h,00h,49h,00h,0dbh,00h,00h,01h,6dh,01h,0fah ; 79D3  색 000 007 555 666 444 777 222 005

;------------------------------------------------------------------------------
; 제목 화면의 팔레트
tbl_palette_title:
        db 01h,20h,01h,0ffh,00h,00h,01h,6dh,00h,0a7h,00h,53h,00h,0ah,00h,3fh ; 79E3  색 337 000 777 222 530 654 765 700
        db 01h,0ffh,01h,0c7h,00h,3fh,00h,07h,00h,0ah,00h,9ch,01h,0d8h,00h,00h ; 79F3  색 000 070 700 770 765 543 047 777
        db 01h,0ffh,01h,0c7h,01h,0ffh,00h,07h,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh ; 7A03  색 000 070 000 770 000 000 000 000
        db 01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh ; 7A13  색 000 000 000 000 000 000 000 000
        db 01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh ; 7A23  색 000 000 000 000 000 000 000 000
        db 01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh ; 7A33  색 000 000 000 000 000 000 000 000
        db 01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh ; 7A43  색 000 000 000 000 000 000 000 000
        db 01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh,01h,0ffh ; 7A53  색 000 000 000 000 000 000 000 000

;------------------------------------------------------------------------------
; 데모 0 (28층): 난수 씨앗 2바이트 뒤로 한 틱에 한 바이트씩 버튼 자료(누르면 0)
demo_data0:
        db 05h,0afh                         ; 7A63  난수 씨앗
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0ffh ; 7A65  -x7 오x8 -
        db 0ffh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0fbh,0fbh,0fbh,0fbh ; 7A75  -x2 왼 -x8 아래x5
        db 0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7A85  아래x7 -x9
        db 0ffh,0ffh,0ffh,0f7h,0f7h,0f7h,0ffh,0ffh,0fbh,0fbh,0fbh,0fbh,0fbh,0ffh,0ffh,0f7h ; 7A95  -x3 위x3 -x2 아래x5 -x2 위
        db 0f7h,0f7h,0ffh,0ffh,0ffh,0efh,0efh,0efh,0fbh,0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7AA5  위x2 -x3 총x3 아래x3 -x5
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0ffh,0ffh,0ffh ; 7AB5  -x7 위x6 -x3
        db 0ffh,0ffh,0ffh,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ebh,0ebh,0fbh,0fbh,0fbh ; 7AC5  -x3 오x2 -x5 총 아래+총x2 아래x3
        db 0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0f5h,0f5h,0f5h,0f5h,0f5h ; 7AD5  아래x2 -x8 오 오+위x5
        db 0f5h,0f5h,0f5h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,0deh,0deh ; 7AE5  오+위x3 -x6 왼x5 왼+점프x2
        db 0deh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh ; 7AF5  왼+점프 왼x15
        db 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0fdh,0fdh,0ffh,0ffh,0ffh,0ffh ; 7B05  왼x9 - 오x2 -x4
        db 0ffh,0ffh,0ffh,0fbh,0fbh,0fbh,0fbh,0fbh,0ebh,0ebh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh ; 7B15  -x3 아래x5 아래+총x2 아래x6
        db 0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0ffh,0ffh,0f7h,0f7h ; 7B25  아래x12 -x2 위x2
        db 0f7h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0d5h,0d5h,0d5h,0f5h,0f5h ; 7B35  위 오+위x10 오+위+점프x3 오+위x2
        db 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h ; 7B45  오+위x16
        db 0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0f5h,0fdh ; 7B55  오+위x15 오
        db 0ffh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0fdh,0fdh,0fdh,0fdh ; 7B65  - 왼x9 -x2 오x4
        db 0fdh,0fdh,0feh,0feh,0feh,0feh,0feh,0deh,0deh,0deh,0deh,0feh,0feh,0feh,0feh,0feh ; 7B75  오x2 왼x5 왼+점프x4 왼x5
        db 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh ; 7B85  왼x14 -x2
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7B95  -x16
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7BA5  -x16
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7BB5  -x16
        db 0ffh,0ffh,0ffh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh ; 7BC5  -x3 아래x11

;------------------------------------------------------------------------------
; 데모 1 (18층)
demo_data1:
        db 02h,94h                          ; 7BD3  난수 씨앗
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,0feh,0feh ; 7BD5  -x9 왼x7
        db 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh ; 7BE5  왼x16
        db 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh ; 7BF5  왼x16
        db 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah ; 7C05  왼+아래x16
        db 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah,0feh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7C15  왼+아래x10 왼 -x5
        db 0ffh,0ffh,0ffh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh ; 7C25  -x3 오x13
        db 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh ; 7C35  오x16
        db 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0feh,0ffh,0ffh,0ffh,0fbh,0ebh,0ebh,0fbh,0ebh,0ebh ; 7C45  오x6 왼 -x3 아래 아래+총x2 아래 아래+총x2
        db 0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7C55  아래x9 -x7
        db 0ffh,0ffh,0ebh,0ebh,0fbh,0fbh,0ebh,0fbh,0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7C65  -x2 아래+총x2 아래x2 아래+총 아래x3 -x6
        db 0ffh,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0ffh,0ffh ; 7C75  - 위x6 -x6 오 -x2
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7C85  -x16
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0fbh,0fbh ; 7C95  -x13 아래x3
        db 0fbh,0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,0f7h,0f7h,0f7h ; 7CA5  아래x3 -x8 위x5
        db 0f7h,0f7h,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh ; 7CB5  위x2 -x5 아래x9
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7CC5  -x7 위x2 -x7
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0ffh,0fbh,0fbh ; 7CD5  -x6 아래x7 - 아래x2
        db 0fbh,0fbh,0fbh,0fbh,0fbh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh ; 7CE5  아래x5 -x5 오x6
        db 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh ; 7CF5  오x16
        db 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh ; 7D05  오x16
        db 0fdh,0fdh,0fdh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0fdh ; 7D15  오x3 왼 -x10 오x2
        db 0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0feh,0feh ; 7D25  오x14 왼x2
        db 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0fbh,0fbh,0fbh,0fbh,0ebh ; 7D35  왼x10 - 아래x4 아래+총
        db 0ebh,0ebh,0fbh,0ebh,0ebh,0fbh,0ebh,0ebh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh ; 7D45  아래+총x2 아래 아래+총x2 아래 아래+총x2 아래x8
        db 0fbh,0ffh,0f7h,0f7h,0f7h,0ffh,0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh ; 7D55  아래 - 위x3 -x3 왼x5 -x3
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7D65  -x16
        db 0ffh,0ffh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh ; 7D75  -x2 왼x14
        db 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh ; 7D85  왼x16
        db 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7D95  왼x11 -x5
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7DA5  -x16
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7DB5  -x16
        db 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh ; 7DC5  -x14

;------------------------------------------------------------------------------
; 데모 2 (5층)
demo_data2:
        db 69h,0f9h                         ; 7DD3  난수 씨앗
        db 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bdh,0bdh,0bdh,0bdh,0bdh,0bfh ; 7DD5  -x10 오x5 -
        db 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh ; 7DE5  아래x9 -x7
        db 0bfh,0beh,0beh,0beh,0beh,0beh,0bfh,0bbh,0b9h,0b9h,0b9h,0b9h,0b9h,0a9h,0a9h,0b9h ; 7DF5  - 왼x5 - 아래 오+아래x5 오+아래+총x2 오+아래
        db 0a9h,0b9h,0b9h,0b9h,0bdh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0b7h,0b7h,0b7h,0bfh,0bfh ; 7E05  오+아래+총 오+아래x3 오 -x6 위x3 -x2
        db 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh ; 7E15  -x16
        db 0bfh,0bfh,0bfh,0bfh,0beh,0beh,0beh,0beh,0beh,0bfh,0bfh,0bfh,0bbh,0bbh,0bbh,0bbh ; 7E25  -x4 왼x5 -x3 아래x4
        db 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bah,0beh,0beh,0beh,0beh,0beh,0beh,0beh ; 7E35  아래x8 왼+아래 왼x7
        db 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0bdh,0bdh,0bfh,0bfh,0bfh,0abh ; 7E45  왼x10 오x2 -x3 아래+총
        db 0abh,0bbh,0bbh,0bbh,0bfh,0bfh,9fh,9fh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh ; 7E55  아래+총 아래x3 -x2 점프x2 -x7 왼
        db 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh ; 7E65  왼x16
        db 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0bdh,0bfh,0bfh,0bfh,0bfh ; 7E75  왼x11 오 -x4
        db 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0bfh,0bfh ; 7E85  -x7 왼x7 -x2
        db 0bfh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bfh,0abh,0bbh,0bbh ; 7E95  - 오x11 - 아래+총 아래x2
        db 0abh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bfh,0bfh,0b7h,0b7h,0b5h,0b5h ; 7EA5  아래+총 아래x9 -x2 위x2 오+위x2
        db 0b5h,0b5h,0b5h,0b5h,0b5h,0bfh,0bfh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh ; 7EB5  오+위x5 -x2 아래x9
        db 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh ; 7EC5  아래x16
        db 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bfh,0bfh,0bfh,0bdh,0bdh ; 7ED5  아래x11 -x3 오x2
        db 0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,9dh,9dh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh ; 7EE5  오x7 오+점프x2 오x7
        db 0bdh,0bdh,0bfh,0bfh,0bfh,0bfh,9fh,9fh,9fh,0bfh,0bfh,0bfh,0beh,0beh,0beh,0beh ; 7EF5  오x2 -x4 점프x3 -x3 왼x4
        db 0beh,0beh,0bfh,0bfh,0bfh,0bdh,0bdh,9dh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh ; 7F05  왼x2 -x3 오x2 오+점프 오x8
        db 0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,0bdh,9dh,9dh ; 7F15  오x14 오+점프x2
        db 0bdh,0bdh,0bdh,0bfh,0bfh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh,0beh ; 7F25  오x3 -x2 왼x11
        db 0beh,0beh,0beh,0beh,0beh,0beh,0beh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh ; 7F35  왼x7 -x9
        db 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh ; 7F45  -x16
        db 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh ; 7F55  -x16
        db 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh ; 7F65  -x16
        db 0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh,0bfh ; 7F75  -x14

;------------------------------------------------------------------------------
; 매연 글자 모양 13개(8바이트씩). 이 모양만 본체 롬에 들어 있다
tbl_smoke_font:
        db 00000000b,00000000b,00000000b,00000000b,11000110b,11000110b,11000110b,11000110b ; 7F83
        db 11000110b,11000110b,11000110b,11000110b,11000110b,11111110b,01111100b,00000000b ; 7F8B
        db 00000000b,00000000b,00000000b,00000000b,01111100b,11111110b,11000110b,00000110b ; 7F93
        db 00000110b,01111100b,11000000b,11000000b,11000110b,11111110b,01111100b,00000000b ; 7F9B
        db 00000000b,00000000b,00000000b,00000000b,00010000b,00010000b,00010000b,00010000b ; 7FA3
        db 00010000b,00010000b,00010000b,00010000b,00010000b,00010000b,00010000b,00000000b ; 7FAB
        db 00000000b,00000000b,00000000b,00000000b,00111000b,01000100b,01000100b,01000100b ; 7FB3
        db 01000100b,01000100b,01000100b,01000100b,01000100b,01000100b,00111000b,00000000b ; 7FBB
        db 00000000b,00000000b,00000000b,00000000b,01111100b,10000110b,10000110b,10000110b ; 7FC3
        db 10000110b,10000110b,10000110b,10000110b,10000110b,10000110b,01111100b,00000000b ; 7FCB
        db 00000000b,00000000b,00000000b,00000000b,01111100b,11000010b,11000010b,11000010b ; 7FD3
        db 11000010b,11000010b,11000010b,11000010b,11000010b,11000010b,01111100b,00000000b ; 7FDB
        db 00000000b,00000000b,00000000b,00000000b,00000000b,00000000b,00000000b,00000000b ; 7FE3

;------------------------------------------------------------------------------
; 남은 바이트
tail_pad:
        db 00h,00h,00h,08h,3ch,08h,00h,00h  ; 7FEB

;------------------------------------------------------------------------------
; [눈속임] 명령어처럼 꾸민 자료: LD A,52h / RET. 실행되지 않고 가운데의 52h(보호칩 인사말)만 읽힌다
fake_code1:
        ld a,52h                            ; 7FF3
        ret                                 ; 7FF5

;------------------------------------------------------------------------------
; [눈속임] PUSH DE / LD D,73h / LD E,BDh / ADD HL,DE / LD A,E4h / POP DE / RET
;   실행되지 않는다. 7FF8h 의 73h 는 셋째 검사합, 7FFAh 의 BDh 는 둘째 검사합의 정답이고,
;   7FFDh 의 E4h 는 롬 전체의 합을 0 으로 맞추는 값으로 보인다(추측).
fake_code2:
        push de                             ; 7FF6
        ld d,73h                            ; 7FF7
        ld e,0bdh                           ; 7FF9
        add hl,de                           ; 7FFB
        ld a,0e4h                           ; 7FFC
        pop de                              ; 7FFE
        ret                                 ; 7FFF
        end
