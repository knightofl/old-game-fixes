* 하드웨어 레지스터와 RAM 변수

IO_SOUNDLATCH           EQU    $0000
IO_YM_ADDR              EQU    $2000
IO_YM_DATA              EQU    $2001
IO_IRQ_ACK              EQU    $4000
chan0_command           EQU    $6000   ; 채널 0의 슬롯: 울리는 소리의 번호(곧 우선순위), 0 = 비어 있음. 3바이트 슬롯 9개: 번호, 처리기
chan0_handler           EQU    $6001   ; Y가 여기를 가리키는 채로 틱마다 한 번 호출된다
chan1_command           EQU    $6003
chan1_handler           EQU    $6004
chan2_command           EQU    $6006
chan2_handler           EQU    $6007
chan3_command           EQU    $6009   ; 채널 3-7 은 음악을 연주한다: 곡 번호
chan3_handler           EQU    $600A
chan4_handler           EQU    $600D
chan5_handler           EQU    $6010
chan6_handler           EQU    $6013
chan7_handler           EQU    $6016
cur_channel             EQU    $601B   ; 처리 중인 음색의 YM2151 채널 번호
cmd_number              EQU    $601C   ; 메인 CPU에서 받은 명령
lfo_reset               EQU    $601D   ; 음악 명령 $0C 의 b7: 키 온마다 LFO를 다시 시작한다(쓰는 곡 없음)
tl_count                EQU    $601E   ; 아직 쓸 캐리어 수
slot_count              EQU    $601F   ; 이 틱에 남은 채널 슬롯
loop_count              EQU    $6020
pitch_tmp               EQU    $6021   ; 음높이를 변환하는 동안의 반음 또는 옥타브 비트
ym_data_tmp             EQU    $6022   ; ym_write 가 기다리는 동안 YM 레지스터에 쓸 값
trk_count               EQU    $6026   ; 초기화할 남은 트랙
trk_event               EQU    $6027   ; 읽고 있는 트랙의 이벤트 바이트
cmd_pending             EQU    $6028   ; 인터럽트가 설정한다
fade_active             EQU    $602C   ; 1 = 음악이 페이드아웃 중
fade_steps              EQU    $602D   ; 마친 단계
fade_atten              EQU    $602E   ; 음악의 TL에 더한다, 단계마다 + 2
fade_timer              EQU    $602F   ; 다음 단계까지의 틱
music_atten             EQU    $6031   ; 7, 음악의 TL에 더한다(0.75 dB 단위)
tl_next                 EQU    $6032   ; 1 = 다음 오퍼레이터 바이트가 TL
op_reg                  EQU    $6033   ; 모든 TL을 설정하는 동안의 채널 카운터
fx_atten                EQU    $6034   ; 8, 효과음의 TL에 더한다
stereo_mode             EQU    $6035   ; 0이 아니면 스테레오(명령 $70), 0 = 모노($71): 효과음 번호를 표 $F34F 로 변환한다
extra_tracks            EQU    $6036   ; 곡이 채널 0-2 에 트랙을 갖는다: 1 = 곡 $4D, 2 = 곡 $49
queued_tune             EQU    $6037   ; 페이드가 끝나면 시작하는 곡 명령
tune_number             EQU    $6038   ; 곡 명령 AND $3F = music_tune_table 의 인덱스
trk_ch3                 EQU    $6039   ; $10 바이트짜리 트랙 기록 8개. 구조는 music_track_tick 참고
trk_ch3_ptr             EQU    $603B
trk_ch4                 EQU    $6049
trk_ch5                 EQU    $6059
trk_ch6                 EQU    $6069
trk_ch7                 EQU    $6079
trk_ch0                 EQU    $6089   ; 곡 $49 와 $4D 만
trk_ch1                 EQU    $6099
trk_ch2                 EQU    $60A9
drum3_steps             EQU    $60BA   ; 드럼 음색: 남은 단계, 1/64 반음 단위 음높이, 다음 단계까지의 틱
drum3_pitch             EQU    $60BB
drum3_timer             EQU    $60BD
drum1_pitch             EQU    $60BE
drum1_steps             EQU    $60C0
drum1_timer             EQU    $60C1
drum2_timer             EQU    $60C2
drumu1_steps            EQU    $60C3
drumu1_pitch            EQU    $60C4
drumu1_timer            EQU    $60C6
drumu2_timer            EQU    $60C7
drum4_timer             EQU    $60C8   ; 드럼 루틴 4와 7
drum4_steps             EQU    $60C9
drum4_pitch             EQU    $60CA
drum4_falling           EQU    $60CC   ; 1 = 지금 음높이가 내려간다
drum8_timer             EQU    $60CD
drum8_steps             EQU    $60CE
drum8_pitch             EQU    $60CF
drum9_pitch             EQU    $60D1
drum9_steps             EQU    $60D3
drum9_timer             EQU    $60D4
drum10_timer            EQU    $60D5   ; 드럼 11 과 12 도 실수로 여기에 쓴다(89C4, 8A06)
drum11_timer            EQU    $60D6   ; 설정되는 일 없이 감소만 한다
drum12_timer            EQU    $60D7   ; 설정되는 일 없이 감소만 한다
drum13_steps            EQU    $60D8
drum13_note             EQU    $60D9   ; 상위 니블에 옥타브, 하위 니블에 반음
drum13_timer            EQU    $60DB
drum14_steps            EQU    $60DC
drum14_pitch            EQU    $60DD
drum14_timer            EQU    $60DF
drum15_steps            EQU    $60E0
drum15_pitch            EQU    $60E1
drum15_timer            EQU    $60E3
drum6_steps             EQU    $60E4
drum6_pitch             EQU    $60E5
drum6_timer             EQU    $60E7
drum5_steps             EQU    $60E8
drum5_pitch             EQU    $60E9
drum5_timer             EQU    $60EB
fx1a_timer              EQU    $6108   ; 남은 틱
fx1a_fade_tick          EQU    $610A   ; 지난 음량 단계 뒤의 틱 수
fx1a_wob_tick           EQU    $610B   ; 지난 떨림 단계 뒤의 틱 수
fx1a_pitch              EQU    $610C   ; 현재 음높이(반음)
fx1a_wob_idx            EQU    $610D   ; 음높이 변화 표의 인덱스
fx1a_atten              EQU    $610E   ; 캐리어의 감쇠
fx1a_falling            EQU    $610F   ; 0 = 상승 표, 1 = 하강 표
fx1b_timer              EQU    $6110   ; 남은 틱
fx1b_pitch              EQU    $6112   ; 현재 음높이(반음)
fx02_on                 EQU    $6118   ; 1 = 계속 울림, 사운드 $01 이 지움
fx03_timer              EQU    $6120   ; 남은 틱
fx16_tick               EQU    $6128   ; 이 구간의 남은 틱
fx16_glide_tick         EQU    $6129   ; 지난 미끄러짐 단계 뒤의 틱 수
fx16_wob_tick           EQU    $612A   ; 지난 떨림 단계 뒤의 틱 수
fx16_pitch              EQU    $612B   ; 현재 음: b6-4 옥타브, b3-0 반음
fx16_wob_idx            EQU    $612C   ; 음높이 변화 표의 인덱스
fx05_timer              EQU    $6130   ; 남은 틱
fx05_glide_tick         EQU    $6132   ; 지난 미끄러짐 단계 뒤의 틱 수
fx05_pitch              EQU    $6133   ; 현재 음: b6-4 옥타브, b3-0 반음
fx06_tick               EQU    $6138   ; 이 구간의 남은 틱
fx06_atten              EQU    $6139   ; 캐리어의 감쇠
fx06_pitch              EQU    $613A   ; 쓰기만 하고 읽는 곳 없음
fx07_tick               EQU    $6140   ; 이 구간의 남은 틱
fx07_repeats            EQU    $6141   ; 남은 구간 수
fx07_pitch              EQU    $6142   ; 16 비트, 1/64 반음 단위
fx07_atten              EQU    $6144   ; 캐리어의 감쇠
fx08_tick               EQU    $6148   ; 이 구간의 남은 틱
fx08_repeats            EQU    $6149   ; 남은 구간 수
fx08_pitch              EQU    $614A   ; 16 비트, 1/64 반음 단위
fx08_atten              EQU    $614C   ; 캐리어의 감쇠
fx09_tick               EQU    $6150   ; 이 구간의 남은 틱
fx09_repeats            EQU    $6151   ; 남은 구간 수
fx09_pitch              EQU    $6152   ; 16 비트, 1/64 반음 단위
fx09_atten              EQU    $6154   ; 캐리어의 감쇠
fx0a_timer              EQU    $6158   ; 남은 틱
fx0a_glide_tick         EQU    $615A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx0a_wob_tick           EQU    $615B   ; 지난 떨림 단계 뒤의 틱 수
fx0a_fade_tick          EQU    $615C   ; 지난 음량 단계 뒤의 틱 수
fx0a_pitch              EQU    $615D   ; 현재 음높이(반음)
fx0a_wob_idx            EQU    $615E   ; 음높이 변화 표의 인덱스
fx0a_atten              EQU    $615F   ; 캐리어의 감쇠
fx0b_timer              EQU    $6160   ; 남은 틱
fx0b_glide_tick         EQU    $6162   ; 지난 미끄러짐 단계 뒤의 틱 수
fx0b_wob_tick           EQU    $6163   ; 지난 떨림 단계 뒤의 틱 수
fx0b_fade_tick          EQU    $6164   ; 지난 음량 단계 뒤의 틱 수
fx0b_pitch              EQU    $6165   ; 현재 음높이(반음)
fx0b_wob_idx            EQU    $6166   ; 음높이 변화 표의 인덱스
fx0b_atten              EQU    $6167   ; 캐리어의 감쇠
fx0c_timer              EQU    $6168   ; 남은 틱
fx0c_glide_tick         EQU    $616A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx0c_wob_tick           EQU    $616B   ; 지난 떨림 단계 뒤의 틱 수
fx0c_fade_tick          EQU    $616C   ; 지난 음량 단계 뒤의 틱 수
fx0c_pitch              EQU    $616D   ; 현재 음높이(반음)
fx0c_wob_idx            EQU    $616E   ; 음높이 변화 표의 인덱스
fx0c_atten              EQU    $616F   ; 캐리어의 감쇠
fx0d_timer              EQU    $6170   ; 남은 틱
fx0d_unused             EQU    $6172   ; 지우기만 하고 읽는 곳 없음
fx0d_pitch              EQU    $6173   ; 현재 음: b6-4 옥타브, b3-0 반음
fx0d_wob_idx            EQU    $6174   ; 음높이 변화 표의 인덱스
fx0d_glide_tick         EQU    $6175   ; 지난 미끄러짐 단계 뒤의 틱 수
fx0e_timer              EQU    $6178   ; 남은 틱
fx0e_glide_tick         EQU    $617A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx0e_wob_tick           EQU    $617B   ; 지난 떨림 단계 뒤의 틱 수
fx0e_fade_tick          EQU    $617C   ; 지난 음량 단계 뒤의 틱 수
fx0e_pitch              EQU    $617D   ; 현재 음높이(반음)
fx0e_wob_idx            EQU    $617E   ; 음높이 변화 표의 인덱스
fx0e_atten              EQU    $617F   ; 캐리어의 감쇠
fx0f_timer              EQU    $6180   ; 남은 틱
fx0f_glide_tick         EQU    $6182   ; 지난 미끄러짐 단계 뒤의 틱 수
fx0f_wob_tick           EQU    $6183   ; 지난 떨림 단계 뒤의 틱 수
fx0f_fade_tick          EQU    $6184   ; 지난 음량 단계 뒤의 틱 수
fx0f_pitch              EQU    $6185   ; 현재 음높이(반음)
fx0f_wob_idx            EQU    $6186   ; 음높이 변화 표의 인덱스
fx0f_atten              EQU    $6187   ; 캐리어의 감쇠
fx10_timer              EQU    $6188   ; 남은 틱
fx10_pitch              EQU    $618A   ; 16 비트, 1/64 반음 단위
fx11_timer              EQU    $6190   ; 남은 틱
fx11_glide_tick         EQU    $6192   ; 지난 미끄러짐 단계 뒤의 틱 수
fx11_wob_tick           EQU    $6193   ; 지난 떨림 단계 뒤의 틱 수
fx11_pitch              EQU    $6194   ; 현재 음: b6-4 옥타브, b3-0 반음
fx11_wob_idx            EQU    $6195   ; 음높이 변화 표의 인덱스
fx12_timer              EQU    $6198   ; 남은 틱
fx12_wob_tick           EQU    $619A   ; 지난 떨림 단계 뒤의 틱 수
fx12_fade_tick          EQU    $619B   ; 지난 음량 단계 뒤의 틱 수
fx12_pitch              EQU    $619C   ; 현재 음: b6-4 옥타브, b3-0 반음
fx12_wob_idx            EQU    $619D   ; 음높이 변화 표의 인덱스
fx12_atten              EQU    $619E   ; 캐리어의 감쇠
fx13_timer              EQU    $61A0   ; 남은 틱
fx13_fade_tick          EQU    $61A2   ; 지난 음량 단계 뒤의 틱 수
fx13_glide_tick         EQU    $61A3   ; 지난 미끄러짐 단계 뒤의 틱 수
fx13_pitch              EQU    $61A4   ; 현재 음높이(반음)
fx13_atten              EQU    $61A5   ; 캐리어의 감쇠
fx14_timer              EQU    $61A8   ; 남은 틱
fx14_pitch              EQU    $61AA   ; 현재 음: b6-4 옥타브, b3-0 반음
fx14_wob_idx            EQU    $61AB   ; 음높이 변화 표의 인덱스
fx14_glide_tick         EQU    $61AC   ; 지난 미끄러짐 단계 뒤의 틱 수
fx04_timer              EQU    $61B0   ; 남은 틱
fx04_fade_tick          EQU    $61B2   ; 지난 음량 단계 뒤의 틱 수
fx04_wob_tick           EQU    $61B3   ; 지난 떨림 단계 뒤의 틱 수
fx04_pitch              EQU    $61B4   ; 현재 음높이(반음)
fx04_wob_idx            EQU    $61B5   ; 음높이 변화 표의 인덱스
fx04_atten              EQU    $61B6   ; 캐리어의 감쇠
fx_unused_timer         EQU    $61B8   ; 남은 틱
fx_unused_pitch         EQU    $61BA   ; 16 비트, 1/64 반음 단위
fx18_timer              EQU    $61C0   ; 남은 틱
fx18_wob_tick           EQU    $61C2   ; 지난 떨림 단계 뒤의 틱 수
fx18_jump_tick          EQU    $61C3   ; 지난 음높이 도약 뒤의 틱 수
fx18_wob_idx            EQU    $61C4   ; 음높이 변화 표의 인덱스
fx18_jump_flip          EQU    $61C5   ; 0 = 다음 도약이 음높이를 3 낮춤, 1 = 변화 없음
fx18_pitch              EQU    $61C6   ; 현재 음: b6-4 옥타브, b3-0 반음
fx19_tick               EQU    $61C8   ; 이 구간의 남은 틱
fx19_repeats            EQU    $61C9   ; 남은 구간 수
fx19_atten              EQU    $61CA   ; 캐리어의 감쇠
fx1c_timer              EQU    $61D0   ; 남은 틱
fx1c_glide_tick         EQU    $61D2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1c_wob_tick           EQU    $61D3   ; 지난 떨림 단계 뒤의 틱 수
fx1c_fade_tick          EQU    $61D4   ; 지난 음량 단계 뒤의 틱 수
fx1c_pitch              EQU    $61D5   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1c_wob_idx            EQU    $61D6   ; 음높이 변화 표의 인덱스
fx1c_atten              EQU    $61D7   ; 캐리어의 감쇠
fx1d_timer              EQU    $61D8   ; 남은 틱
fx1d_glide_tick         EQU    $61DA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1d_wob_tick           EQU    $61DB   ; 지난 떨림 단계 뒤의 틱 수
fx1d_fade_tick          EQU    $61DC   ; 지난 음량 단계 뒤의 틱 수
fx1d_pitch              EQU    $61DD   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1d_wob_idx            EQU    $61DE   ; 음높이 변화 표의 인덱스
fx1d_atten              EQU    $61DF   ; 캐리어의 감쇠
fx1e_timer              EQU    $61E0   ; 남은 틱
fx1e_glide_tick         EQU    $61E2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1e_wob_tick           EQU    $61E3   ; 지난 떨림 단계 뒤의 틱 수
fx1e_fade_tick          EQU    $61E4   ; 지난 음량 단계 뒤의 틱 수
fx1e_pitch              EQU    $61E5   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1e_wob_idx            EQU    $61E6   ; 음높이 변화 표의 인덱스
fx1e_atten              EQU    $61E7   ; 캐리어의 감쇠
fx1f_timer              EQU    $61E8   ; 남은 틱
fx1f_glide_tick         EQU    $61EA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1f_wob_tick           EQU    $61EB   ; 지난 떨림 단계 뒤의 틱 수
fx1f_fade_tick          EQU    $61EC   ; 지난 음량 단계 뒤의 틱 수
fx1f_pitch              EQU    $61ED   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1f_wob_idx            EQU    $61EE   ; 음높이 변화 표의 인덱스
fx1f_atten              EQU    $61EF   ; 캐리어의 감쇠
fx20_timer              EQU    $61F0   ; 남은 틱
fx20_glide_tick         EQU    $61F2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx20_wob_tick           EQU    $61F3   ; 지난 떨림 단계 뒤의 틱 수
fx20_fade_tick          EQU    $61F4   ; 지난 음량 단계 뒤의 틱 수
fx20_pitch              EQU    $61F5   ; 현재 음: b6-4 옥타브, b3-0 반음
fx20_wob_idx            EQU    $61F6   ; 음높이 변화 표의 인덱스
fx20_atten              EQU    $61F7   ; 캐리어의 감쇠
fx21_timer              EQU    $61F8   ; 남은 틱
fx21_glide_tick         EQU    $61FA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx21_wob_tick           EQU    $61FB   ; 지난 떨림 단계 뒤의 틱 수
fx21_fade_tick          EQU    $61FC   ; 지난 음량 단계 뒤의 틱 수
fx21_pitch              EQU    $61FD   ; 현재 음: b6-4 옥타브, b3-0 반음
fx21_wob_idx            EQU    $61FE   ; 음높이 변화 표의 인덱스
fx21_atten              EQU    $61FF   ; 캐리어의 감쇠
fx22_timer              EQU    $6200   ; 남은 틱
fx22_glide_tick         EQU    $6202   ; 지난 미끄러짐 단계 뒤의 틱 수
fx22_wob_tick           EQU    $6203   ; 지난 떨림 단계 뒤의 틱 수
fx22_fade_tick          EQU    $6204   ; 지난 음량 단계 뒤의 틱 수
fx22_pitch              EQU    $6205   ; 현재 음: b6-4 옥타브, b3-0 반음
fx22_wob_idx            EQU    $6206   ; 음높이 변화 표의 인덱스
fx22_atten              EQU    $6207   ; 캐리어의 감쇠
fx23_timer              EQU    $6208   ; 남은 틱
fx23_glide_tick         EQU    $620A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx23_wob_tick           EQU    $620B   ; 지난 떨림 단계 뒤의 틱 수
fx23_fade_tick          EQU    $620C   ; 지난 음량 단계 뒤의 틱 수
fx23_pitch              EQU    $620D   ; 현재 음: b6-4 옥타브, b3-0 반음
fx23_wob_idx            EQU    $620E   ; 음높이 변화 표의 인덱스
fx23_atten              EQU    $620F   ; 캐리어의 감쇠
fx24_timer              EQU    $6210   ; 남은 틱
fx24_glide_tick         EQU    $6212   ; 지난 미끄러짐 단계 뒤의 틱 수
fx24_wob_tick           EQU    $6213   ; 지난 떨림 단계 뒤의 틱 수
fx24_fade_tick          EQU    $6214   ; 지난 음량 단계 뒤의 틱 수
fx24_pitch              EQU    $6215   ; 현재 음: b6-4 옥타브, b3-0 반음
fx24_wob_idx            EQU    $6216   ; 음높이 변화 표의 인덱스
fx24_atten              EQU    $6217   ; 캐리어의 감쇠
fx25_timer              EQU    $6218   ; 남은 틱
fx25_glide_tick         EQU    $621A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx25_wob_tick           EQU    $621B   ; 지난 떨림 단계 뒤의 틱 수
fx25_fade_tick          EQU    $621C   ; 지난 음량 단계 뒤의 틱 수
fx25_pitch              EQU    $621D   ; 현재 음: b6-4 옥타브, b3-0 반음
fx25_wob_idx            EQU    $621E   ; 음높이 변화 표의 인덱스
fx25_atten              EQU    $621F   ; 캐리어의 감쇠
fx26_timer              EQU    $6220   ; 남은 틱
fx26_glide_tick         EQU    $6222   ; 지난 미끄러짐 단계 뒤의 틱 수
fx26_wob_tick           EQU    $6223   ; 지난 떨림 단계 뒤의 틱 수
fx26_fade_tick          EQU    $6224   ; 지난 음량 단계 뒤의 틱 수
fx26_pitch              EQU    $6225   ; 현재 음: b6-4 옥타브, b3-0 반음
fx26_wob_idx            EQU    $6226   ; 음높이 변화 표의 인덱스
fx26_atten              EQU    $6227   ; 캐리어의 감쇠
fx27_timer              EQU    $6228   ; 남은 틱
fx27_glide_tick         EQU    $622A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx27_wob_tick           EQU    $622B   ; 지난 떨림 단계 뒤의 틱 수
fx27_fade_tick          EQU    $622C   ; 지난 음량 단계 뒤의 틱 수
fx27_pitch              EQU    $622D   ; 현재 음: b6-4 옥타브, b3-0 반음
fx27_wob_idx            EQU    $622E   ; 음높이 변화 표의 인덱스
fx27_atten              EQU    $622F   ; 캐리어의 감쇠
fx28_timer              EQU    $6230   ; 남은 틱
fx28_glide_tick         EQU    $6232   ; 지난 미끄러짐 단계 뒤의 틱 수
fx28_wob_tick           EQU    $6233   ; 지난 떨림 단계 뒤의 틱 수
fx28_fade_tick          EQU    $6234   ; 지난 음량 단계 뒤의 틱 수
fx28_pitch              EQU    $6235   ; 현재 음: b6-4 옥타브, b3-0 반음
fx28_wob_idx            EQU    $6236   ; 음높이 변화 표의 인덱스
fx28_atten              EQU    $6237   ; 캐리어의 감쇠
fx29_timer              EQU    $6238   ; 남은 틱
fx29_glide_tick         EQU    $623A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx29_wob_tick           EQU    $623B   ; 지난 떨림 단계 뒤의 틱 수
fx29_fade_tick          EQU    $623C   ; 지난 음량 단계 뒤의 틱 수
fx29_pitch              EQU    $623D   ; 현재 음: b6-4 옥타브, b3-0 반음
fx29_wob_idx            EQU    $623E   ; 음높이 변화 표의 인덱스
fx29_atten              EQU    $623F   ; 캐리어의 감쇠
fx2a_timer              EQU    $6240   ; 남은 틱
fx2a_glide_tick         EQU    $6242   ; 지난 미끄러짐 단계 뒤의 틱 수
fx2a_wob_tick           EQU    $6243   ; 지난 떨림 단계 뒤의 틱 수
fx2a_fade_tick          EQU    $6244   ; 지난 음량 단계 뒤의 틱 수
fx2a_pitch              EQU    $6245   ; 현재 음: b6-4 옥타브, b3-0 반음
fx2a_wob_idx            EQU    $6246   ; 음높이 변화 표의 인덱스
fx2a_atten              EQU    $6247   ; 캐리어의 감쇠
fx2b_timer              EQU    $6248   ; 남은 틱
fx2b_glide_tick         EQU    $624A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx2b_wob_tick           EQU    $624B   ; 지난 떨림 단계 뒤의 틱 수
fx2b_fade_tick          EQU    $624C   ; 지난 음량 단계 뒤의 틱 수
fx2b_pitch              EQU    $624D   ; 현재 음: b6-4 옥타브, b3-0 반음
fx2b_wob_idx            EQU    $624E   ; 음높이 변화 표의 인덱스
fx2b_atten              EQU    $624F   ; 캐리어의 감쇠
fx2c_timer              EQU    $6250   ; 남은 틱
fx2c_glide_tick         EQU    $6252   ; 지난 미끄러짐 단계 뒤의 틱 수
fx2c_wob_tick           EQU    $6253   ; 지난 떨림 단계 뒤의 틱 수
fx2c_fade_tick          EQU    $6254   ; 지난 음량 단계 뒤의 틱 수
fx2c_pitch              EQU    $6255   ; 현재 음: b6-4 옥타브, b3-0 반음
fx2c_wob_idx            EQU    $6256   ; 음높이 변화 표의 인덱스
fx2c_atten              EQU    $6257   ; 캐리어의 감쇠
fx2d_timer              EQU    $6258   ; 남은 틱
fx2d_glide_tick         EQU    $625A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx2d_wob_tick           EQU    $625B   ; 지난 떨림 단계 뒤의 틱 수
fx2d_fade_tick          EQU    $625C   ; 지난 음량 단계 뒤의 틱 수
fx2d_pitch              EQU    $625D   ; 현재 음: b6-4 옥타브, b3-0 반음
fx2d_wob_idx            EQU    $625E   ; 음높이 변화 표의 인덱스
fx2d_atten              EQU    $625F   ; 캐리어의 감쇠
fx2e_timer              EQU    $6260   ; 남은 틱
fx2e_glide_tick         EQU    $6262   ; 지난 미끄러짐 단계 뒤의 틱 수
fx2e_wob_tick           EQU    $6263   ; 지난 떨림 단계 뒤의 틱 수
fx2e_fade_tick          EQU    $6264   ; 지난 음량 단계 뒤의 틱 수
fx2e_pitch              EQU    $6265   ; 현재 음: b6-4 옥타브, b3-0 반음
fx2e_wob_idx            EQU    $6266   ; 음높이 변화 표의 인덱스
fx2e_atten              EQU    $6267   ; 캐리어의 감쇠
fx2f_timer              EQU    $6268   ; 남은 틱
fx33_timer              EQU    $6270   ; 남은 틱
fx34_timer              EQU    $6278   ; 남은 틱
fx32_timer              EQU    $6280   ; 남은 틱
fx30_tick               EQU    $6288   ; 이 구간의 남은 틱
fx30_repeats            EQU    $6289   ; 남은 구간 수
fx31_tick               EQU    $6290   ; 이 구간의 남은 틱
fx31_repeats            EQU    $6291   ; 남은 구간 수
fx35_timer              EQU    $6298   ; 남은 틱
fx35_wob_tick           EQU    $629A   ; 지난 떨림 단계 뒤의 틱 수
fx35_fade_tick          EQU    $629B   ; 지난 음량 단계 뒤의 틱 수
fx35_pitch              EQU    $629C   ; 현재 음: b6-4 옥타브, b3-0 반음
fx35_wob_idx            EQU    $629D   ; 음높이 변화 표의 인덱스
fx35_atten              EQU    $629E   ; 캐리어의 감쇠
fx36_timer              EQU    $62A0   ; 남은 틱
fx36_glide_tick         EQU    $62A2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx36_pitch              EQU    $62A4   ; 현재 음: b6-4 옥타브, b3-0 반음
fx37_timer              EQU    $62A8   ; 남은 틱
fx37_glide_tick         EQU    $62AA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx37_unused             EQU    $62AB   ; 지우기만 하고 읽는 곳 없음
fx37_pitch              EQU    $62AC   ; 현재 음: b6-4 옥타브, b3-0 반음
fx37_wob_idx            EQU    $62AD   ; 음높이 변화 표의 인덱스
fx38_timer              EQU    $62B0   ; 남은 틱
fx38_glide_tick         EQU    $62B2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx38_pitch              EQU    $62B3   ; 현재 음: b6-4 옥타브, b3-0 반음
fx39_timer              EQU    $62B8   ; 남은 틱
fx39_glide_tick         EQU    $62BA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx39_unused1            EQU    $62BB   ; 지우기만 하고 읽는 곳 없음
fx39_pitch              EQU    $62BC   ; 현재 음: b6-4 옥타브, b3-0 반음
fx39_unused2            EQU    $62BD   ; 지우기만 하고 읽는 곳 없음
fx3a_tick               EQU    $62C0   ; 이 구간의 남은 틱
fx3a_repeats            EQU    $62C1   ; 남은 구간 수
fx3b_timer              EQU    $62C8   ; 남은 틱
fx3b_fade_tick          EQU    $62CA   ; 지난 음량 단계 뒤의 틱 수
fx3b_pitch              EQU    $62CB   ; 현재 음높이(반음)
fx3b_wob_idx            EQU    $62CC   ; 음높이 변화 표의 인덱스
fx3b_atten              EQU    $62CD   ; 캐리어의 감쇠
fx1c_second_timer       EQU    $62D0   ; 남은 틱
fx1c_second_glide_tick  EQU    $62D2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1c_second_wob_tick    EQU    $62D3   ; 지난 떨림 단계 뒤의 틱 수
fx1c_second_fade_tick   EQU    $62D4   ; 지우기만 하고 읽는 곳 없음
fx1c_second_pitch       EQU    $62D5   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1c_second_wob_idx     EQU    $62D6   ; 음높이 변화 표의 인덱스
fx1c_second_atten       EQU    $62D7   ; 캐리어의 감쇠
fx1d_second_timer       EQU    $62D8   ; 남은 틱
fx1d_second_glide_tick  EQU    $62DA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1d_second_wob_tick    EQU    $62DB   ; 지난 떨림 단계 뒤의 틱 수
fx1d_second_fade_tick   EQU    $62DC   ; 지우기만 하고 읽는 곳 없음
fx1d_second_pitch       EQU    $62DD   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1d_second_wob_idx     EQU    $62DE   ; 음높이 변화 표의 인덱스
fx1d_second_atten       EQU    $62DF   ; 캐리어의 감쇠
fx1e_second_timer       EQU    $62E0   ; 남은 틱
fx1e_second_glide_tick  EQU    $62E2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1e_second_wob_tick    EQU    $62E3   ; 지난 떨림 단계 뒤의 틱 수
fx1e_second_fade_tick   EQU    $62E4   ; 지우기만 하고 읽는 곳 없음
fx1e_second_pitch       EQU    $62E5   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1e_second_wob_idx     EQU    $62E6   ; 음높이 변화 표의 인덱스
fx1e_second_atten       EQU    $62E7   ; 캐리어의 감쇠
fx1f_second_timer       EQU    $62E8   ; 남은 틱
fx1f_second_glide_tick  EQU    $62EA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx1f_second_wob_tick    EQU    $62EB   ; 지난 떨림 단계 뒤의 틱 수
fx1f_second_fade_tick   EQU    $62EC   ; 지우기만 하고 읽는 곳 없음
fx1f_second_pitch       EQU    $62ED   ; 현재 음: b6-4 옥타브, b3-0 반음
fx1f_second_wob_idx     EQU    $62EE   ; 음높이 변화 표의 인덱스
fx1f_second_atten       EQU    $62EF   ; 캐리어의 감쇠
fx20_second_timer       EQU    $62F0   ; 남은 틱
fx20_second_glide_tick  EQU    $62F2   ; 지난 미끄러짐 단계 뒤의 틱 수
fx20_second_wob_tick    EQU    $62F3   ; 지난 떨림 단계 뒤의 틱 수
fx20_second_fade_tick   EQU    $62F4   ; 지우기만 하고 읽는 곳 없음
fx20_second_pitch       EQU    $62F5   ; 현재 음: b6-4 옥타브, b3-0 반음
fx20_second_wob_idx     EQU    $62F6   ; 음높이 변화 표의 인덱스
fx20_second_atten       EQU    $62F7   ; 캐리어의 감쇠
fx21_second_timer       EQU    $62F8   ; 남은 틱
fx21_second_glide_tick  EQU    $62FA   ; 지난 미끄러짐 단계 뒤의 틱 수
fx21_second_wob_tick    EQU    $62FB   ; 지난 떨림 단계 뒤의 틱 수
fx21_second_fade_tick   EQU    $62FC   ; 지우기만 하고 읽는 곳 없음
fx21_second_pitch       EQU    $62FD   ; 현재 음: b6-4 옥타브, b3-0 반음
fx21_second_wob_idx     EQU    $62FE   ; 음높이 변화 표의 인덱스
fx21_second_atten       EQU    $62FF   ; 캐리어의 감쇠
fx22_second_timer       EQU    $6300   ; 남은 틱
fx22_second_glide_tick  EQU    $6302   ; 지난 미끄러짐 단계 뒤의 틱 수
fx22_second_wob_tick    EQU    $6303   ; 지난 떨림 단계 뒤의 틱 수
fx22_second_fade_tick   EQU    $6304   ; 지우기만 하고 읽는 곳 없음
fx22_second_pitch       EQU    $6305   ; 현재 음: b6-4 옥타브, b3-0 반음
fx22_second_wob_idx     EQU    $6306   ; 음높이 변화 표의 인덱스
fx22_second_atten       EQU    $6307   ; 캐리어의 감쇠
fx23_second_timer       EQU    $6308   ; 남은 틱
fx23_second_glide_tick  EQU    $630A   ; 지난 미끄러짐 단계 뒤의 틱 수
fx23_second_wob_tick    EQU    $630B   ; 지난 떨림 단계 뒤의 틱 수
fx23_second_fade_tick   EQU    $630C   ; 지우기만 하고 읽는 곳 없음
fx23_second_pitch       EQU    $630D   ; 현재 음: b6-4 옥타브, b3-0 반음
fx23_second_wob_idx     EQU    $630E   ; 음높이 변화 표의 인덱스
fx23_second_atten       EQU    $630F   ; 캐리어의 감쇠
fx24_second_timer       EQU    $6310   ; 남은 틱
fx24_second_glide_tick  EQU    $6312   ; 지난 미끄러짐 단계 뒤의 틱 수
fx24_second_wob_tick    EQU    $6313   ; 지난 떨림 단계 뒤의 틱 수
fx24_second_fade_tick   EQU    $6314   ; 지우기만 하고 읽는 곳 없음
fx24_second_pitch       EQU    $6315   ; 현재 음: b6-4 옥타브, b3-0 반음
fx24_second_wob_idx     EQU    $6316   ; 음높이 변화 표의 인덱스
fx24_second_atten       EQU    $6317   ; 캐리어의 감쇠
fx17_timer              EQU    $6320   ; 남은 틱
fx17_glide_tick         EQU    $6322   ; 지난 미끄러짐 단계 뒤의 틱 수
fx17_fade_tick          EQU    $6323   ; 지난 음량 단계 뒤의 틱 수
fx17_pitch              EQU    $6324   ; 현재 음높이(반음)
fx17_atten              EQU    $6325   ; 캐리어의 감쇠
ram_67FF                EQU    $67FF
