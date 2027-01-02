; 하드웨어 레지스터와 RAM 변수

slot1_cmd               EQU    $4000   ; 슬롯 1 명령 번호 (0 = 비어 있음). 번호가 큰 명령이 우선한다
slot1_run               EQU    $4001   ; 0 = 아직 시작 안 함, 1 = 진행 중
slot2_cmd               EQU    $4002   ; 슬롯 2 (배경음악 $21-$29의 첫 채널)
slot2_run               EQU    $4003
slot3_cmd               EQU    $4004
slot3_run               EQU    $4005
slot4_cmd               EQU    $4006
slot4_run               EQU    $4007
slot5_cmd               EQU    $4008
slot5_run               EQU    $4009
slot6_cmd               EQU    $400A   ; 슬롯 6 (효과음의 둘째 채널)
slot6_run               EQU    $400B
cur_slot                EQU    $400C   ; 처리 중인 슬롯 번호 1-6. 1-3 = sn2의 톤 0-2, 4-6 = sn1의 톤 0-2
stop_request            EQU    $400D   ; 0이 아니면 음악 명령 $09가 되풀이하지 않고 지나간다 (명령 $3F가 설정)
rec1                    EQU    $400E   ; 채널 기록 1 (15바이트, 형식은 $0357 머리 주석)
rec1_ptr                EQU    $4010
rec2                    EQU    $401D
rec2_ptr                EQU    $401F
rec3                    EQU    $402C
rec3_ptr                EQU    $402E
rec4                    EQU    $403B
rec4_ptr                EQU    $403D
rec5                    EQU    $404A
rec5_ptr                EQU    $404C
rec6                    EQU    $4059
rec6_ptr                EQU    $405B
fxrec1                  EQU    $4068   ; 효과음용 채널 기록 (슬롯 1)
fxrec1_ptr              EQU    $406A
fxrec2                  EQU    $4077   ; 효과음용 채널 기록 (슬롯 6)
fxrec2_ptr              EQU    $4079
seq_index               EQU    $4086   ; 방금 받은 명령의 곡 표 색인
fx0f_start              EQU    $4089   ; 명령 $0F: 이번 단계의 시작 주기. 이어서 +1 현재 주기, +2 음량
fx0f_period             EQU    $408A
fx10_start              EQU    $408E   ; 명령 $10: 위와 같은 형식 (둘째 채널)
fx10_period             EQU    $408F
fx11_start              EQU    $4093   ; 명령 $11
fx11_period             EQU    $4094
fx12_start              EQU    $4098   ; 명령 $12 (둘째 채널)
fx12_period             EQU    $4099
fx0d_time               EQU    $409B   ; 명령 $0D: 남은 시간
fx0d_period             EQU    $409C   ; 명령 $0D: 톤 주기 16비트
fx0e_time               EQU    $409E   ; 명령 $0E (둘째 채널)
fx0e_period             EQU    $409F
fx13_count              EQU    $40A1   ; 명령 $13: 단계 안 카운터. 이어서 +1 음량, +2 주기 16비트
fx13_period             EQU    $40A3
fx14_count              EQU    $40A5   ; 명령 $14 (둘째 채널)
fx14_period             EQU    $40A7
fx0b_time               EQU    $40A9   ; 명령 $0B: 한 음의 남은 시간
fx0b_notes              EQU    $40AA   ; 명령 $0B: 묶음 안에 남은 음 수
fx0b_period             EQU    $40AC   ; ($40AB = 남은 묶음 수)
fx0c_time               EQU    $40AE   ; 명령 $0C (둘째 채널)
fx0c_notes              EQU    $40AF
fx0c_period             EQU    $40B1
SN1_LATCH               EQU    $8000
IO_8001                 EQU    $8001
SN1_WRITE               EQU    $8002
SOUND_CMD               EQU    $8003
SN2_WRITE               EQU    $8004
SOUND_TIMER             EQU    $8005
IO_8079                 EQU    $8079
IO_A003                 EQU    $A003
