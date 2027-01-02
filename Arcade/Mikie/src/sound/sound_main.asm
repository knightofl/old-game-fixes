; sound_main.asm - $0000 부터

; ---- sound_reset: 전원 켜기. B = 0을 시험 값으로 RAM 검사부터 시작한다.
sound_reset:
        LD     B,$00                    ; 0000 0600     첫 시험 값 0
ram_test_next:
        LD     HL,slot1_cmd             ; 0002 210040   RAM 처음부터 다시
        JP     ram_test                 ; 0005 c30501   RAM 검사로 ($0010-$0040은 RST 벡터가 차지)

; ---- RST $08: A를 SN76489A 1번(sn1)에 쓴다. 래치에 값을 두고 쓰기 신호를 준다.
rst_sn1_write:
        LD     (SN1_LATCH),A            ; 0008 320080   데이터 래치
        LD     (SN1_WRITE),A            ; 000B 320280   sn1 쓰기 신호 (쓰는 값은 의미 없음)
        RET                             ; 000E c9       끝
        DB     $FF                      ; 000F          빈 자리

; ---- RST $10: A를 SN76489A 2번(sn2)에 쓴다.
rst_sn2_write:
        LD     (SN1_LATCH),A            ; 0010 320080   데이터 래치 (두 칩이 함께 쓴다)
        LD     (SN2_WRITE),A            ; 0013 320480   sn2 쓰기 신호
        RET                             ; 0016 c9
        DB     $FF                      ; 0017          빈 자리

; ---- RST $18: HL이 가리키는 주소 표에서 A번째 루틴으로 뛴다. 루틴의 RET는 RST를 부른 곳으로 돌아간다.
rst_table_jump:
        ADD    A,A                      ; 0018 87       항목은 2바이트
        ADD    A,L                      ; 0019 85       HL = HL + 2A
        LD     L,A                      ; 001A 6f       L = 하위 바이트
        LD     A,H                      ; 001B 7c
        ADC    A,$00                    ; 001C ce00     자리올림 반영
        LD     H,A                      ; 001E 67       H = 상위 바이트
        LD     A,(HL)                   ; 001F 7e       하위 바이트
        INC    HL                       ; 0020 23
        LD     H,(HL)                   ; 0021 66       상위 바이트
        LD     L,A                      ; 0022 6f
        JP     (HL)                     ; 0023 e9       처리 루틴으로
        DB     $FF,$FF,$FF,$FF          ; 0024          빈 자리

; ---- RST $28: 현재 슬롯의 톤 주기를 HL로 바꾸고 A = 0(계속)으로 돌아간다.
rst_set_tone:
        CALL   set_tone                 ; 0028 cdd302   현재 슬롯의 톤 주기 쓰기
        XOR    A                        ; 002B af       0 = 아직 끝나지 않음
        RET                             ; 002C c9
        DB     $FF,$FF,$FF              ; 002D          빈 자리

; ---- RST $30: 현재 슬롯의 음량을 C($90-$9F)로 바꾸고 A = 0(계속)으로 돌아간다.
rst_set_volume:
        CALL   set_volume               ; 0030 cd0b03   현재 슬롯의 음량 쓰기
        XOR    A                        ; 0033 af       0 = 아직 끝나지 않음
        RET                             ; 0034 c9
        DB     $FF,$FF,$FF              ; 0035          빈 자리

; ---- IRQ (IM 1): 메인 CPU가 새 명령을 보냈다. 보조 레지스터로 바꿔 본 처리의 레지스터를 지킨다.
; 인터럽트는 메인 루프의 정해진 틈(EI/NOP/NOP/DI)에서만 받는다.
irq_vector:
        EXX                             ; 0038 d9       BC, DE, HL 보존
        EX     AF,AF'                   ; 0039 08       AF 보존
        CALL   receive_command          ; 003A cd4000   명령 해석
        EX     AF,AF'                   ; 003D 08       AF 복원
        EXX                             ; 003E d9       BC, DE, HL 복원
        RET                             ; 003F c9       EI 없음: 메인 루프가 다시 허용한다

; ---- receive_command: 사운드 명령 바이트를 해석해 슬롯에 넣는다.
; $00 모두 정지          $01-$0A 효과음(슬롯 1, 6)      $0B-$14 두 채널 효과음(홀수만 받고 다음 번호를 슬롯 6에)
; $15-$20 효과음(슬롯 1, 6)   $21-$29 4채널 음악(슬롯 2-5)  $2A-$2F 6채널 음악(슬롯 1-6)  $3F 되풀이 끝내기
; 같은 번호가 연주 중이면 처음부터 다시, 더 큰 번호가 연주 중이면 무시한다.
receive_command:
        LD     A,(SOUND_CMD)            ; 0040 3a0380   메인 CPU가 쓴 명령
        OR     A                        ; 0043 b7       0인지 확인
        JP     Z,stop_all               ; 0044 cab700   0 = 모두 정지
        LD     D,A                      ; 0047 57
        AND    $3F                      ; 0048 e63f     비트 6, 7은 무시
        LD     B,A                      ; 004A 47       B = 명령 번호
        CP     $3F                      ; 004B fe3f
        JR     Z,cmd_stop_loop          ; 004D 281a     $3F = 되풀이 끝내기 요청
        CP     $37                      ; 004F fe37
        RET    NC                       ; 0051 d0       $37-$3E는 없는 명령
        CP     $0B                      ; 0052 fe0b
        JR     C,cmd_01_0a              ; 0054 380f     $01-$0A
        CP     $15                      ; 0056 fe15
        JR     C,cmd_pair               ; 0058 383d     $0B-$14
        CP     $21                      ; 005A fe21
        JR     NC,cmd_21_up             ; 005C 3017     $21 이상
        ADD    A,$F5                    ; 005E c6f5     $15-$20 -> 곡 표 색인 $0A-$15
store_index:
        LD     (seq_index),A            ; 0060 328640   시작 루틴이 읽을 색인
        JR     claim_slot1              ; 0063 1823     슬롯 1을 차지하러
cmd_01_0a:
        ADD    A,$FF                    ; 0065 c6ff     $01-$0A -> 색인 0-9
        JR     store_index              ; 0067 18f7     색인 저장 뒤 슬롯 1로

; 명령 $3F: 6채널 음악 $2A가 연주 중일 때만 되풀이를 끝내게 한다.
cmd_stop_loop:
        LD     HL,slot1_cmd             ; 0069 210040   슬롯 1의 명령을 본다
        LD     A,(HL)                   ; 006C 7e
        CP     $2A                      ; 006D fe2a     $2A가 아니면 무시
        RET    NZ                       ; 006F c0       다른 소리면 요청을 버린다
        LD     A,B                      ; 0070 78
        LD     (stop_request),A         ; 0071 320d40   0이 아닌 값이면 된다
        RET                             ; 0074 c9
cmd_21_up:
        CP     $2A                      ; 0075 fe2a
        JR     NC,cmd_2a_up             ; 0077 3007     $2A 이상
        ADD    A,$DF                    ; 0079 c6df     $21-$29 -> 색인 0-8
        LD     (seq_index),A            ; 007B 328640   4채널 음악 표의 색인
        JR     claim_slot2              ; 007E 1812     슬롯 2부터 쓴다
cmd_2a_up:
        CP     $30                      ; 0080 fe30
        RET    NC                       ; 0082 d0       $30 이상은 외부 명령이 아니다 (내부에서만 쓰는 번호)
        ADD    A,$D6                    ; 0083 c6d6     $2A-$2F -> 색인 0-5
        LD     (seq_index),A            ; 0085 328640   6채널 음악 표의 색인
claim_slot1:
        LD     HL,slot1_cmd             ; 0088 210040   슬롯 1을 요청

; 슬롯 차지하기: B = 명령, HL = 슬롯. 우선순위는 명령 번호 크기다.
claim_slot:
        LD     A,B                      ; 008B 78       A = 새 명령
        CP     (HL)                     ; 008C be       지금 연주 중인 명령과 비교
        JR     Z,restart_slot           ; 008D 281b     같으면 처음부터 다시
        RET    C                        ; 008F d8       더 높은 번호가 연주 중이면 무시
        JR     set_slot                 ; 0090 1817     슬롯에 새 명령 기록
claim_slot2:
        LD     HL,slot2_cmd             ; 0092 210240   음악은 슬롯 1을 효과음에 남겨 둔다
        JR     claim_slot               ; 0095 18f4

; $0B-$14: 두 채널이 짝을 이루는 효과음. 홀수 번호만 받는다.
cmd_pair:
        BIT    0,A                      ; 0097 cb47     홀수 번호인지
        RET    Z                        ; 0099 c8       짝수는 단독으로 쓸 수 없다
        LD     HL,slot1_cmd             ; 009A 210040
        CP     (HL)                     ; 009D be       슬롯 1의 현재 명령과 비교
        JR     Z,restart_pair           ; 009E 280e     같은 효과음이면 두 채널 모두 처음부터
        RET    C                        ; 00A0 d8       우선순위가 낮으면 무시
        LD     (HL),A                   ; 00A1 77       슬롯 1 = 홀수 번호
        INC    HL                       ; 00A2 23       진행 표시로
        LD     (HL),$00                 ; 00A3 3600     시작 전 표시
        INC    A                        ; 00A5 3c       슬롯 6 = 짝이 되는 다음 번호
        LD     HL,slot6_cmd             ; 00A6 210a40   둘째 채널용 슬롯
set_slot:
        LD     (HL),A                   ; 00A9 77       명령 번호 기록
restart_slot:
        INC    HL                       ; 00AA 23
        LD     (HL),$00                 ; 00AB 3600     0 = 시작 루틴부터 실행
        RET                             ; 00AD c9
restart_pair:
        INC    L                        ; 00AE 2c       진행 표시로
        LD     (HL),$00                 ; 00AF 3600     슬롯 1 다시 시작
        LD     HL,slot6_run             ; 00B1 210b40   슬롯 6의 진행 표시
        LD     (HL),$00                 ; 00B4 3600     슬롯 6 다시 시작
        RET                             ; 00B6 c9

; ---- 명령 $00: 여섯 슬롯을 비운다. 톤은 다음 차례에 명령 0의 시작 루틴(mute_slot)이 끈다.
stop_all:
        LD     HL,slot1_cmd             ; 00B7 210040
        LD     B,$0C                    ; 00BA 060c     슬롯 6개 x 2바이트
        XOR    A                        ; 00BC af
loc_00BD:
        LD     (HL),A                   ; 00BD 77       명령과 진행 표시를 차례로 0으로
        INC    L                        ; 00BE 2c
        DJNZ   loc_00BD                 ; 00BF 10fc     12바이트 모두
        LD     (stop_request),A         ; 00C1 320d40   되풀이 끝내기 요청도 지움
        CALL   mute_sn2_noise           ; 00C4 cda102   sn2 잡음 끔
        CALL   mute_sn1_noise           ; 00C7 cdcd02   sn1 잡음 끔
        RET                             ; 00CA c9

; RAM 검사 2단계에서 시험 값이 $FE까지 가면 0으로 되돌린다.
ram_test_wrap:
        XOR    A                        ; 00CB af       시험 값을 0부터 다시
        LD     C,A                      ; 00CC 4f
        LD     B,A                      ; 00CD 47
        JP     ram_test2_next           ; 00CE c32901   다음 주소로

; ---- test_failed: RAM이나 ROM이 불량이면 두 칩에서 소리를 내고 리셋부터 되풀이한다.
test_failed:
        LD     A,$91                    ; 00D1 3e91     톤 0 음량 1단계 감쇠
        LD     (SN1_LATCH),A            ; 00D3 320080
        LD     (SN1_WRITE),A            ; 00D6 320280   두 칩에 같은 소리를 낸다
loc_00D9:
        DEC    A                        ; 00D9 3d       짧은 지연
        JR     NZ,loc_00D9              ; 00DA 20fd     256번 돈다
        LD     HL,$0053                 ; 00DC 215300   톤 주기 $53
        XOR    A                        ; 00DF af
        SCF                             ; 00E0 37       톤 레지스터 바이트 만들기: 비트 7 = 1
        RRA                             ; 00E1 1f
        AND    $E0                      ; 00E2 e6e0     채널 0
        LD     B,A                      ; 00E4 47
        LD     A,L                      ; 00E5 7d
        AND    $0F                      ; 00E6 e60f     주기 하위 4비트
        OR     B                        ; 00E8 b0
        LD     (SN1_LATCH),A            ; 00E9 320080   두 칩에 같은 값을 쓴다
        LD     (SN1_WRITE),A            ; 00EC 320280   sn2(sn1과 같은 값)
        ADD    HL,HL                    ; 00EF 29       주기 상위 6비트를 H로 옮김
        ADD    HL,HL                    ; 00F0 29
        ADD    HL,HL                    ; 00F1 29
        ADD    HL,HL                    ; 00F2 29
        LD     A,H                      ; 00F3 7c
        AND    $3F                      ; 00F4 e63f     데이터 바이트는 비트 7 = 0
        NOP                             ; 00F6 00       칩이 받아들일 시간
        NOP                             ; 00F7 00
        NOP                             ; 00F8 00
        NOP                             ; 00F9 00
        LD     (SN1_LATCH),A            ; 00FA 320080
        LD     (SN1_WRITE),A            ; 00FD 320280   칩에 둘째 바이트
        JP     sound_reset              ; 0100 c30000   처음부터 다시 검사
        DB     $20,$38                  ; 0103          실행되지 않는 바이트 (JR NZ,$013D로 풀린다. 고치고 남은 흔적으로 보임)

; ---- RAM 검사 1단계: B = $00, $55, $AA, $FF로 $4000-$43FF를 채우며 바로 되읽는다. 스택을 쓰지 않는다.
ram_test:
        LD     (HL),B                   ; 0105 70       쓰고
        LD     A,(HL)                   ; 0106 7e       방금 쓴 값
        CP     B                        ; 0107 b8       되읽어 비교
        JR     NZ,test_failed           ; 0108 20c7     다르면 불량
        INC    HL                       ; 010A 23
        LD     A,H                      ; 010B 7c
        SUB    $44                      ; 010C d644     $4400에 닿았는지
        JR     NZ,ram_test              ; 010E 20f5     끝까지 되풀이
        LD     A,B                      ; 0110 78       다음 값: +$55
        ADD    A,$55                    ; 0111 c655     $00 -> $55 -> $AA -> $FF
        LD     B,A                      ; 0113 47
        JP     NC,ram_test_next         ; 0114 d20200   넘칠 때까지 (4회)

; RAM 검사 2단계: 주소마다 다른 값(0-$FE 되풀이)을 써서 비교한다.
        LD     B,$00                    ; 0117 0600     B = 기대값
        LD     C,$00                    ; 0119 0e00     C = 쓸 값
        LD     HL,slot1_cmd             ; 011B 210040
ram_test2_loop:
        LD     (HL),C                   ; 011E 71       쓰기
        LD     A,(HL)                   ; 011F 7e       되읽기
        CP     B                        ; 0120 b8
        JR     NZ,test_failed           ; 0121 20ae     불량
        INC    C                        ; 0123 0c       다음 주소의 값
        CP     $FF                      ; 0124 feff     $FF는 쓰지 않는다
        JR     Z,ram_test_wrap          ; 0126 28a3     $FE 다음은 0
        INC    B                        ; 0128 04       기대값도 +1
ram_test2_next:
        INC    HL                       ; 0129 23       다음 주소
        LD     A,H                      ; 012A 7c
        SUB    $44                      ; 012B d644
        JR     NZ,ram_test2_loop        ; 012D 20ef     RAM 끝까지

; ROM 검사: $0000-$1FFF의 16비트 합이 $DFC7이어야 한다.
        LD     DE,$0000                 ; 012F 110000   DE = 읽을 주소
        LD     HL,$0000                 ; 0132 210000   HL = 합
        LD     B,$00                    ; 0135 0600
rom_sum_loop:
        LD     A,(DE)                   ; 0137 1a       ROM 한 바이트
        LD     C,A                      ; 0138 4f
        ADD    HL,BC                    ; 0139 09       합에 더함
        INC    DE                       ; 013A 13
        LD     A,D                      ; 013B 7a
        CP     $20                      ; 013C fe20     8KB 끝까지
        JR     NZ,rom_sum_loop          ; 013E 20f7     8192바이트
        LD     A,H                      ; 0140 7c
        CP     $DF                      ; 0141 fedf     합의 상위 바이트
        JR     NZ,test_failed           ; 0143 208c     불량
        LD     A,L                      ; 0145 7d
        CP     $C7                      ; 0146 fec7     합의 하위 바이트
        JR     NZ,test_failed           ; 0148 2087     불량

; RAM을 지우고 장치를 초기화한다.
        LD     B,$00                    ; 014A 0600     채울 값 0
        LD     HL,slot1_cmd             ; 014C 210040
ram_clear_loop:
        LD     (HL),B                   ; 014F 70       0으로 채움
        INC    HL                       ; 0150 23
        LD     A,H                      ; 0151 7c
        SUB    $44                      ; 0152 d644
        JR     NZ,ram_clear_loop        ; 0154 20f9     RAM 1KB 끝까지
        LD     SP,HL                    ; 0156 f9       스택 = $4400 (RAM 끝)
        IM     1                        ; 0157 ed56     IRQ는 $0038로
        CALL   port_busy                ; 0159 cd5303   용도 미확인 포트
        XOR    A                        ; 015C af
        LD     (IO_A003),A              ; 015D 3203a0   용도 미확인 포트
        CALL   mute_sn2_tone0           ; 0160 cd7f02   sn2 톤 0 끔
        CALL   mute_sn2_tone1           ; 0163 cd8e02   sn2 톤 1 끔
        CALL   mute_sn2_tone2           ; 0166 cd9402   sn2 톤 2와 잡음 끔
        CALL   mute_sn2_noise           ; 0169 cda102   sn2 잡음 끔 (한 번 더)
        CALL   mute_sn1_tone0           ; 016C cdab02   sn1 톤 0 끔
        CALL   mute_sn1_tone1           ; 016F cdba02   sn1 톤 1 끔
        CALL   mute_sn1_tone2           ; 0172 cdc002   sn1 톤 2와 잡음 끔
        CALL   mute_sn1_noise           ; 0175 cdcd02   sn1 잡음 끔 (한 번 더)

; ---- main_loop: 타이머 비트 2가 0에서 1로 바뀔 때마다 한 번(4096 CPU 클럭, 약 874 Hz) 여섯 슬롯을 처리한다.
; 슬롯마다 명령이 새것이면 slot_start, 진행 중이면 slot_update를 부른다. 슬롯 사이에서만 IRQ를 받는다.
main_loop:
        EI                              ; 0178 fb       기다리는 동안 명령을 받을 수 있다
wait_timer_low:
        LD     A,(SOUND_TIMER)          ; 0179 3a0580   비트 2 = 1024로 나눈 타이머
        AND    $04                      ; 017C e604     비트 2만
        JR     NZ,wait_timer_low        ; 017E 20f9     0이 될 때까지
wait_timer_high:
        LD     A,(SOUND_TIMER)          ; 0180 3a0580
        AND    $04                      ; 0183 e604     비트 2만
        JR     Z,wait_timer_high        ; 0185 28f9     1이 될 때까지
        DI                              ; 0187 f3       슬롯 처리 중에는 명령을 받지 않는다
        LD     A,$01                    ; 0188 3e01     슬롯 1
        LD     (cur_slot),A             ; 018A 320c40   set_tone 등이 채널을 고를 때 쓴다
        LD     A,(slot1_run)            ; 018D 3a0140   진행 중인지
        OR     A                        ; 0190 b7       진행 표시가 0이면 새 명령
        LD     A,(slot1_cmd)            ; 0191 3a0040   A = 명령 번호
        JR     Z,slot1_new              ; 0194 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 0196 cd5202   진행 중: 갱신
        JP     slot1_end                ; 0199 c39f01   다음 슬롯으로
slot1_new:
        CALL   slot_start               ; 019C cd3f02   시작
slot1_end:
        EI                              ; 019F fb       여기서 잠깐 IRQ를 받는다
        NOP                             ; 01A0 00
        NOP                             ; 01A1 00
        DI                              ; 01A2 f3
        LD     A,$02                    ; 01A3 3e02     슬롯 2
        LD     (cur_slot),A             ; 01A5 320c40   현재 슬롯 = 2
        LD     A,(slot2_run)            ; 01A8 3a0340   진행 표시
        OR     A                        ; 01AB b7
        LD     A,(slot2_cmd)            ; 01AC 3a0240   A = 명령 번호
        JR     Z,slot2_new              ; 01AF 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 01B1 cd5202   진행 중: 갱신
        JP     slot2_end                ; 01B4 c3ba01
slot2_new:
        CALL   slot_start               ; 01B7 cd3f02   시작
slot2_end:
        EI                              ; 01BA fb       IRQ 틈
        NOP                             ; 01BB 00
        NOP                             ; 01BC 00
        DI                              ; 01BD f3
        LD     A,$03                    ; 01BE 3e03     슬롯 3
        LD     (cur_slot),A             ; 01C0 320c40   현재 슬롯 = 3
        LD     A,(slot3_run)            ; 01C3 3a0540   진행 표시
        OR     A                        ; 01C6 b7
        LD     A,(slot3_cmd)            ; 01C7 3a0440   A = 명령 번호
        JR     Z,slot3_new              ; 01CA 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 01CC cd5202   진행 중: 갱신
        JP     slot3_end                ; 01CF c3d501
slot3_new:
        CALL   slot_start               ; 01D2 cd3f02   시작
slot3_end:
        EI                              ; 01D5 fb       IRQ 틈
        NOP                             ; 01D6 00
        NOP                             ; 01D7 00
        DI                              ; 01D8 f3
        LD     A,$04                    ; 01D9 3e04     슬롯 4 (여기부터 sn1)
        LD     (cur_slot),A             ; 01DB 320c40   현재 슬롯 = 4
        LD     A,(slot4_run)            ; 01DE 3a0740   진행 표시
        OR     A                        ; 01E1 b7
        LD     A,(slot4_cmd)            ; 01E2 3a0640   A = 명령 번호
        JR     Z,slot4_new              ; 01E5 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 01E7 cd5202   진행 중: 갱신
        JP     slot4_end                ; 01EA c3f001
slot4_new:
        CALL   slot_start               ; 01ED cd3f02   시작
slot4_end:
        EI                              ; 01F0 fb       IRQ 틈
        NOP                             ; 01F1 00
        NOP                             ; 01F2 00
        DI                              ; 01F3 f3
        LD     A,$05                    ; 01F4 3e05     슬롯 5
        LD     (cur_slot),A             ; 01F6 320c40   현재 슬롯 = 5
        LD     A,(slot5_run)            ; 01F9 3a0940   진행 표시
        OR     A                        ; 01FC b7
        LD     A,(slot5_cmd)            ; 01FD 3a0840   A = 명령 번호
        JR     Z,slot5_new              ; 0200 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 0202 cd5202   진행 중: 갱신
        JP     slot5_end                ; 0205 c30b02
slot5_new:
        CALL   slot_start               ; 0208 cd3f02   시작
slot5_end:
        EI                              ; 020B fb       IRQ 틈
        NOP                             ; 020C 00
        NOP                             ; 020D 00
        DI                              ; 020E f3
        LD     A,$06                    ; 020F 3e06     슬롯 6
        LD     (cur_slot),A             ; 0211 320c40   현재 슬롯 = 6
        LD     A,(slot6_run)            ; 0214 3a0b40   진행 표시
        OR     A                        ; 0217 b7
        LD     A,(slot6_cmd)            ; 0218 3a0a40   A = 명령 번호
        JR     Z,slot6_new              ; 021B 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 021D cd5202   진행 중: 갱신
        JP     check_idle               ; 0220 c32602
slot6_new:
        CALL   slot_start               ; 0223 cd3f02   시작
check_idle:
        LD     B,$06                    ; 0226 0606     여섯 슬롯이 모두 비었는지 확인
        LD     HL,slot1_cmd             ; 0228 210040
check_idle_loop:
        LD     A,(HL)                   ; 022B 7e       명령 번호
        OR     A                        ; 022C b7
        JR     NZ,not_idle              ; 022D 200a     하나라도 연주 중
        INC    HL                       ; 022F 23       다음 슬롯
        INC    HL                       ; 0230 23
        DJNZ   check_idle_loop          ; 0231 10f8     여섯 슬롯
        CALL   port_idle                ; 0233 cd4f03   조용할 때: 포트 $8079에 쓴다
        JP     main_loop                ; 0236 c37801   다음 틱을 기다린다
not_idle:
        CALL   port_busy                ; 0239 cd5303   소리가 날 때: 포트 $8001에 쓴다
        JP     main_loop                ; 023C c37801   다음 틱을 기다린다

; ---- slot_start: A = 명령 번호의 시작 루틴을 실행한다. 루틴이 0을 돌려주면 진행 중으로 표시하고, 아니면 슬롯을 비운다.
slot_start:
        LD     HL,start_table           ; 023F 21371e   명령별 시작 루틴 표
        RST    $18                      ; 0242 df       시작 루틴 표로
        OR     A                        ; 0243 b7       0 = 계속 연주
        JR     NZ,free_slot             ; 0244 2014     0이 아니면 바로 끝난 소리
        LD     HL,slot1_cmd             ; 0246 210040   이 뒤로 L만 바꿔 슬롯을 고른다
        LD     A,(cur_slot)             ; 0249 3a0c40   슬롯 n의 진행 표시 = $4000 + 2n - 1
        ADD    A,A                      ; 024C 87       슬롯 번호 x 2
        DEC    A                        ; 024D 3d       진행 표시는 홀수 주소
        LD     L,A                      ; 024E 6f
        LD     (HL),$01                 ; 024F 3601     진행 중으로 표시
        RET                             ; 0251 c9

; ---- slot_update: A = 명령 번호의 갱신 루틴을 실행한다. 0이 아닌 값을 돌려주면 연주가 끝난 것이다.
slot_update:
        OR     A                        ; 0252 b7       명령 0은 갱신할 것이 없다
        RET    Z                        ; 0253 c8       빈 슬롯
        LD     HL,update_table          ; 0254 21a51e   명령별 갱신 루틴 표
        RST    $18                      ; 0257 df       갱신 루틴 표로
        OR     A                        ; 0258 b7       0 = 계속 연주
        RET    Z                        ; 0259 c8       아직 연주 중
free_slot:
        LD     HL,slot1_cmd             ; 025A 210040   슬롯 비우기: 명령과 진행 표시를 0으로
        LD     A,(cur_slot)             ; 025D 3a0c40   슬롯 번호로
        DEC    A                        ; 0260 3d
        ADD    A,A                      ; 0261 87       2바이트씩
        LD     L,A                      ; 0262 6f       명령 번호의 주소
        XOR    A                        ; 0263 af
        LD     (HL),A                   ; 0264 77       명령 = 0
        INC    L                        ; 0265 2c
        LD     (HL),A                   ; 0266 77       진행 표시 = 0
        RET                             ; 0267 c9

; ---- mute_slot: 명령 0의 시작 루틴. 현재 슬롯에 해당하는 톤 채널의 음량을 끈다.
mute_slot:
        LD     A,(cur_slot)             ; 0268 3a0c40
        CP     $02                      ; 026B fe02     슬롯 1이면 그대로 아래의 mute_sn2_tone0으로
        JR     Z,mute_sn2_tone1         ; 026D 281f     슬롯 2: sn2 톤 1
        CP     $03                      ; 026F fe03
        JR     Z,mute_sn2_tone2         ; 0271 2821     슬롯 3: sn2 톤 2
        CP     $04                      ; 0273 fe04
        JR     Z,mute_sn1_tone0         ; 0275 2834     슬롯 4: sn1 톤 0
        CP     $05                      ; 0277 fe05
        JR     Z,mute_sn1_tone1         ; 0279 283f     슬롯 5: sn1 톤 1
        CP     $06                      ; 027B fe06
        JR     Z,mute_sn1_tone2         ; 027D 2841     슬롯 6: sn1 톤 2

; ---- 슬롯 1 정지: sn2 톤 0
mute_sn2_tone0:
        LD     A,$9F                    ; 027F 3e9f     $9F = 톤 0 음량 끔
        LD     C,$20                    ; 0281 0e20     (이 값은 쓰이지 않음)
sn2_write_clear:
        RST    $10                      ; 0283 d7       sn2에 쓰기
        LD     IX,$0000                 ; 0284 dd210000 IX, IY도 지움
        LD     IY,$0000                 ; 0288 fd210000
        XOR    A                        ; 028C af       0 = 정상
        RET                             ; 028D c9

; ---- 슬롯 2 정지: sn2 톤 1
mute_sn2_tone1:
        LD     A,$9F                    ; 028E 3e9f     톤 0의 값을 바탕으로
        ADD    A,$20                    ; 0290 c620     $BF = 톤 1 음량 끔
        JR     sn2_write_clear          ; 0292 18ef     sn2에 쓰고 끝

; ---- 슬롯 3 정지: sn2 톤 2와 잡음
mute_sn2_tone2:
        LD     A,$BF                    ; 0294 3ebf     톤 1의 값을 바탕으로
        ADD    A,$20                    ; 0296 c620     $DF = 톤 2 음량 끔
        RST    $10                      ; 0298 d7       쓰고 이어서 잡음도 끈다
        LD     IX,$0000                 ; 0299 dd210000
        LD     IY,$0000                 ; 029D fd210000

; ---- mute_sn2_noise: sn2 잡음 채널을 끈다
mute_sn2_noise:
        LD     A,$DF                    ; 02A1 3edf     톤 2의 값을 바탕으로
        ADD    A,$20                    ; 02A3 c620     $FF = 잡음 음량 끔
        NOP                             ; 02A5 00
        NOP                             ; 02A6 00
        NOP                             ; 02A7 00
        NOP                             ; 02A8 00
        JR     sn2_write_clear          ; 02A9 18d8

; ---- 슬롯 4 정지: sn1 톤 0
mute_sn1_tone0:
        LD     A,$9F                    ; 02AB 3e9f
        LD     C,$20                    ; 02AD 0e20     (쓰이지 않음)
sn1_write_clear:
        RST    $08                      ; 02AF cf       sn1에 쓰기
        LD     IX,$0000                 ; 02B0 dd210000
        LD     IY,$0000                 ; 02B4 fd210000
        XOR    A                        ; 02B8 af       0 = 정상
        RET                             ; 02B9 c9

; ---- 슬롯 5 정지: sn1 톤 1
mute_sn1_tone1:
        LD     A,$9F                    ; 02BA 3e9f
        ADD    A,$20                    ; 02BC c620     $BF = 톤 1 음량 끔
        JR     sn1_write_clear          ; 02BE 18ef     sn1에 쓰고 끝

; ---- 슬롯 6 정지: sn1 톤 2와 잡음
mute_sn1_tone2:
        LD     A,$BF                    ; 02C0 3ebf
        ADD    A,$20                    ; 02C2 c620     $DF = 톤 2 음량 끔
        RST    $08                      ; 02C4 cf       쓰고 이어서 잡음도 끈다
        LD     IX,$0000                 ; 02C5 dd210000
        LD     IY,$0000                 ; 02C9 fd210000

; ---- mute_sn1_noise: sn1 잡음 채널을 끈다
mute_sn1_noise:
        LD     A,$DF                    ; 02CD 3edf
        ADD    A,$20                    ; 02CF c620     $FF = 잡음 음량 끔
        JR     sn1_write_clear          ; 02D1 18dc     sn1에 쓰고 끝

; ---- set_tone: HL = 톤 주기(10비트)를 현재 슬롯의 채널에 쓴다. 슬롯 1-3은 sn2, 4-6은 sn1.
set_tone:
        LD     A,(cur_slot)             ; 02D3 3a0c40   슬롯 번호로 칩과 채널을 정한다
        CP     $04                      ; 02D6 fe04
        JR     NC,set_tone_sn1          ; 02D8 301a     슬롯 4-6
        DEC    A                        ; 02DA 3d       채널 0-2
        RRCA                            ; 02DB 0f       채널 번호를 비트 5-6 자리로
        RRCA                            ; 02DC 0f       비트 0-1이 비트 6-7로
        SCF                             ; 02DD 37       비트 7 = 1 (레지스터 선택 바이트)
        RRA                             ; 02DE 1f       채널 번호가 비트 5-6으로 내려온다
        AND    $E0                      ; 02DF e6e0     1cc0 0000
        LD     B,A                      ; 02E1 47       B = 채널 부분
        LD     A,L                      ; 02E2 7d
        AND    $0F                      ; 02E3 e60f     주기 하위 4비트
        OR     B                        ; 02E5 b0       채널과 주기를 합침
        RST    $10                      ; 02E6 d7       첫 바이트
        ADD    HL,HL                    ; 02E7 29       HL x 16: 상위 6비트가 H로
        ADD    HL,HL                    ; 02E8 29
        ADD    HL,HL                    ; 02E9 29
        ADD    HL,HL                    ; 02EA 29
        LD     A,H                      ; 02EB 7c
        AND    $3F                      ; 02EC e63f
        NOP                             ; 02EE 00       칩이 받아들일 시간
        NOP                             ; 02EF 00
        NOP                             ; 02F0 00
        NOP                             ; 02F1 00
        RST    $10                      ; 02F2 d7       둘째 바이트
        RET                             ; 02F3 c9
set_tone_sn1:
        SUB    $04                      ; 02F4 d604     채널 0-2
        RRCA                            ; 02F6 0f
        RRCA                            ; 02F7 0f
        SCF                             ; 02F8 37       비트 7 = 1
        RRA                             ; 02F9 1f
        AND    $E0                      ; 02FA e6e0
        LD     B,A                      ; 02FC 47       B = 채널 부분
        LD     A,L                      ; 02FD 7d
        AND    $0F                      ; 02FE e60f     주기 하위 4비트
        OR     B                        ; 0300 b0       채널과 주기를 합침
        RST    $08                      ; 0301 cf       첫 바이트
        ADD    HL,HL                    ; 0302 29       HL x 16
        ADD    HL,HL                    ; 0303 29
        ADD    HL,HL                    ; 0304 29
        ADD    HL,HL                    ; 0305 29
        LD     A,H                      ; 0306 7c       상위 부분
        AND    $3F                      ; 0307 e63f     주기 상위 6비트
        RST    $08                      ; 0309 cf       둘째 바이트
        RET                             ; 030A c9

; ---- set_volume: C = $90-$9F(감쇠 0-15)를 현재 슬롯의 톤 채널 음량에 쓴다.
set_volume:
        LD     A,(cur_slot)             ; 030B 3a0c40   슬롯 번호
        CP     $04                      ; 030E fe04     슬롯 4-6은 sn1
        JR     NC,set_volume_sn1        ; 0310 3007     슬롯 4-6
        DEC    A                        ; 0312 3d
set_volume_sn2:
        RRCA                            ; 0313 0f       채널 번호 x $20
        RRCA                            ; 0314 0f
        RRCA                            ; 0315 0f       채널 번호가 비트 5-6에 온다
        OR     C                        ; 0316 b1       음량 명령과 합침
        RST    $10                      ; 0317 d7       sn2로
        RET                             ; 0318 c9
set_volume_sn1:
        SUB    $04                      ; 0319 d604     채널 0-2
set_volume_sn1_ch:
        RRCA                            ; 031B 0f       채널 번호 x $20 (3 = 잡음)
        RRCA                            ; 031C 0f
        RRCA                            ; 031D 0f
        OR     C                        ; 031E b1       음량 명령과 합침
        RST    $08                      ; 031F cf       sn1로
        RET                             ; 0320 c9

; ---- set_noise_volume: 잡음 소리의 음량. 슬롯 6이면 sn1의 잡음 채널, 슬롯 3이면 sn2의 잡음 채널에 쓴다.
; 잡음은 톤 2의 주파수를 따라가도록 설정되므로(noise_mode) 톤 2를 끄고 잡음만 들리게 한다.
set_noise_volume:
        LD     A,(cur_slot)             ; 0321 3a0c40   슬롯 번호
        CP     $06                      ; 0324 fe06     슬롯 6?
        JR     Z,set_noise_volume_sn1   ; 0326 2803
        JP     set_volume_sn2           ; 0328 c31303   슬롯 번호를 그대로 채널로 쓴다: 슬롯 3 -> 채널 3 = 잡음
set_noise_volume_sn1:
        SUB    $03                      ; 032B d603     6 - 3 = 채널 3 = 잡음
        JP     set_volume_sn1_ch        ; 032D c31b03   채널 3으로 음량 쓰기

; ---- noise_mode: 잡음 종류 A를 쓴다. 3 = 주기 잡음, 7 = 백색 잡음 (둘 다 톤 2의 주파수를 따라감).
noise_mode:
        NOP                             ; 0330 00       시간 지연용
        NOP                             ; 0331 00
        NOP                             ; 0332 00
        NOP                             ; 0333 00
        NOP                             ; 0334 00
        NOP                             ; 0335 00
        NOP                             ; 0336 00
        NOP                             ; 0337 00
        NOP                             ; 0338 00
        NOP                             ; 0339 00
        CP     $08                      ; 033A fe08     0-7만 허용
        RET    NC                       ; 033C d0       잘못된 값은 무시
        LD     B,A                      ; 033D 47
        LD     A,(cur_slot)             ; 033E 3a0c40   슬롯 6이면 sn1
        CP     $06                      ; 0341 fe06
        JR     Z,noise_mode_sn1         ; 0343 2805
        LD     A,B                      ; 0345 78
        OR     $E0                      ; 0346 f6e0     $E0 = 잡음 제어 레지스터
        RST    $10                      ; 0348 d7       sn2로
        RET                             ; 0349 c9
noise_mode_sn1:
        LD     A,B                      ; 034A 78
        OR     $E0                      ; 034B f6e0
        RST    $08                      ; 034D cf       sn1로
        RET                             ; 034E c9

; ---- port_idle: 모든 슬롯이 비었을 때 포트 $8079에 쓴다. 하드웨어 기능은 미확인.
port_idle:
        LD     (IO_8079),A              ; 034F 327980
        RET                             ; 0352 c9

; ---- port_busy: 소리가 날 때와 초기화 때 포트 $8001에 쓴다. 하드웨어 기능은 미확인.
port_busy:
        LD     (IO_8001),A              ; 0353 320180
        RET                             ; 0356 c9
