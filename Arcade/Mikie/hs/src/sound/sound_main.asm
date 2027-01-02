; sound_main.asm - $0000 부터

; ---- sound_reset: 전원 켜기. B = 0을 시험 값으로 RAM 검사부터 시작한다.
sound_reset:
        LD     B,$00                    ; 0000 0600     첫 시험 값 0
ram_test_next:
        LD     HL,slot1_cmd             ; 0002 210040   RAM 처음부터 다시
        JP     ram_test                 ; 0005 c31201   RAM 검사로 ($0010-$0040은 RST 벡터가 차지)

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
        CALL   set_tone                 ; 0028 cde002   현재 슬롯의 톤 주기 쓰기
        XOR    A                        ; 002B af       0 = 아직 끝나지 않음
        RET                             ; 002C c9
        DB     $FF,$FF,$FF              ; 002D          빈 자리

; ---- RST $30: 현재 슬롯의 음량을 C($90-$9F)로 바꾸고 A = 0(계속)으로 돌아간다.
rst_set_volume:
        CALL   set_volume               ; 0030 cd1803   현재 슬롯의 음량 쓰기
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
; $00 모두 정지          $01-$0B 효과음(슬롯 1, 6)      $0C-$12 두 채널 효과음(홀수만 받고 다음 번호를 슬롯 6에)
; $13-$1F 효과음(슬롯 1, 6)   $20 슬롯 1의 소리만 끊기   $21-$29 4채널 음악(슬롯 2-5)  $2A-$2F 6채널 음악(슬롯 1-6)  $3F 되풀이 끝내기
; 같은 번호가 연주 중이면 처음부터 다시, 더 큰 번호가 연주 중이면 무시한다.
receive_command:
        LD     A,(SOUND_CMD)            ; 0040 3a0380   메인 CPU가 쓴 명령
        OR     A                        ; 0043 b7       0인지 확인
        JP     Z,stop_all               ; 0044 cac400   0 = 모두 정지
        LD     D,A                      ; 0047 57
        AND    $3F                      ; 0048 e63f     비트 6, 7은 무시
        LD     B,A                      ; 004A 47       B = 명령 번호
        CP     $3F                      ; 004B fe3f
        JR     Z,cmd_stop_loop          ; 004D 281a     $3F = 되풀이 끝내기 요청
        CP     $37                      ; 004F fe37
        RET    NC                       ; 0051 d0       $37-$3E는 없는 명령
        CP     $0C                      ; 0052 fe0c
        JR     C,cmd_01_0b              ; 0054 380f     $01-$0B
        CP     $13                      ; 0056 fe13
        JR     C,cmd_pair               ; 0058 3841     $0C-$12 (받는 것은 $0D, $0F, $11)
        CP     $20                      ; 005A fe20
        JR     NC,cmd_20_up             ; 005C 3017     $20 이상
        ADD    A,$F8                    ; 005E c6f8     $13-$1F -> 곡 표 색인 $0B-$17
store_index:
        LD     (seq_index),A            ; 0060 328640   시작 루틴이 읽을 색인
        JR     claim_slot1              ; 0063 1827     슬롯 1을 차지하러
cmd_01_0b:
        ADD    A,$FF                    ; 0065 c6ff     $01-$0B -> 색인 0-$0A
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
cmd_20_up:
        CP     $20                      ; 0075 fe20     $20은 따로 처리한다 (mikie에는 없는 명령)
        JR     Z,cmd_silence            ; 0077 2839     슬롯 1의 소리만 끊기
cmd_21_up:
        CP     $2A                      ; 0079 fe2a
        JR     NC,cmd_2a_up             ; 007B 3007     $2A 이상
        ADD    A,$DF                    ; 007D c6df     $21-$29 -> 색인 0-8
        LD     (seq_index),A            ; 007F 328640   4채널 음악 표의 색인
        JR     claim_slot2              ; 0082 1812     슬롯 2부터 쓴다
cmd_2a_up:
        CP     $30                      ; 0084 fe30
        RET    NC                       ; 0086 d0       $30 이상은 외부 명령이 아니다 (내부에서만 쓰는 번호)
        ADD    A,$D6                    ; 0087 c6d6     $2A-$2F -> 색인 0-5
        LD     (seq_index),A            ; 0089 328640   6채널 음악 표의 색인
claim_slot1:
        LD     HL,slot1_cmd             ; 008C 210040   슬롯 1을 요청

; 슬롯 차지하기: B = 명령, HL = 슬롯. 우선순위는 명령 번호 크기다.
claim_slot:
        LD     A,B                      ; 008F 78       A = 새 명령
        CP     (HL)                     ; 0090 be       지금 연주 중인 명령과 비교
        JR     Z,restart_slot           ; 0091 281b     같으면 처음부터 다시
        RET    C                        ; 0093 d8       더 높은 번호가 연주 중이면 무시
        JR     set_slot                 ; 0094 1817     슬롯에 새 명령 기록
claim_slot2:
        LD     HL,slot2_cmd             ; 0096 210240   음악은 슬롯 1을 효과음에 남겨 둔다
        JR     claim_slot               ; 0099 18f4

; $0C-$12: 두 채널이 짝을 이루는 효과음. 홀수 번호만 받는다.
cmd_pair:
        BIT    0,A                      ; 009B cb47     홀수 번호인지
        RET    Z                        ; 009D c8       짝수는 단독으로 쓸 수 없다
        LD     HL,slot1_cmd             ; 009E 210040
        CP     (HL)                     ; 00A1 be       슬롯 1의 현재 명령과 비교
        JR     Z,restart_pair           ; 00A2 2817     같은 효과음이면 두 채널 모두 처음부터
        RET    C                        ; 00A4 d8       우선순위가 낮으면 무시
        LD     (HL),A                   ; 00A5 77       슬롯 1 = 홀수 번호
        INC    HL                       ; 00A6 23       진행 표시로
        LD     (HL),$00                 ; 00A7 3600     시작 전 표시
        INC    A                        ; 00A9 3c       슬롯 6 = 짝이 되는 다음 번호
        LD     HL,slot6_cmd             ; 00AA 210a40   둘째 채널용 슬롯
set_slot:
        LD     (HL),A                   ; 00AD 77       명령 번호 기록
restart_slot:
        INC    HL                       ; 00AE 23
        LD     (HL),$00                 ; 00AF 3600     0 = 시작 루틴부터 실행
        RET                             ; 00B1 c9

; 명령 $20: 슬롯 1을 차지하지만 소리를 내지 않고 바로 끝난다. 번호가 낮은 효과음을 끊는 데 쓸 수 있다.
cmd_silence:
        LD     HL,slot1_cmd             ; 00B2 210040   슬롯 1의 현재 명령과
        CP     (HL)                     ; 00B5 be       비교
        JR     Z,restart_slot           ; 00B6 28f6     같으면 처음부터 다시
        RET    C                        ; 00B8 d8       더 높은 번호가 연주 중이면 무시
        JR     set_slot                 ; 00B9 18f2     슬롯 1에 명령 $20 기록
restart_pair:
        INC    L                        ; 00BB 2c       진행 표시로
        LD     (HL),$00                 ; 00BC 3600     슬롯 1 다시 시작
        LD     HL,slot6_run             ; 00BE 210b40   슬롯 6의 진행 표시
        LD     (HL),$00                 ; 00C1 3600     슬롯 6 다시 시작
        RET                             ; 00C3 c9

; ---- 명령 $00: 여섯 슬롯을 비운다. 톤은 다음 차례에 명령 0의 시작 루틴(mute_slot)이 끈다.
stop_all:
        LD     HL,slot1_cmd             ; 00C4 210040
        LD     B,$0C                    ; 00C7 060c     슬롯 6개 x 2바이트
        XOR    A                        ; 00C9 af
loc_00CA:
        LD     (HL),A                   ; 00CA 77       명령과 진행 표시를 차례로 0으로
        INC    L                        ; 00CB 2c
        DJNZ   loc_00CA                 ; 00CC 10fc     12바이트 모두
        LD     (stop_request),A         ; 00CE 320d40   되풀이 끝내기 요청도 지움
        CALL   mute_sn2_noise           ; 00D1 cdae02   sn2 잡음 끔
        CALL   mute_sn1_noise           ; 00D4 cdda02   sn1 잡음 끔
        RET                             ; 00D7 c9

; RAM 검사 2단계에서 시험 값이 $FE까지 가면 0으로 되돌린다.
ram_test_wrap:
        XOR    A                        ; 00D8 af       시험 값을 0부터 다시
        LD     C,A                      ; 00D9 4f
        LD     B,A                      ; 00DA 47
        JP     ram_test2_next           ; 00DB c33601   다음 주소로

; ---- test_failed: RAM이나 ROM이 불량이면 두 칩에서 소리를 내고 리셋부터 되풀이한다.
test_failed:
        LD     A,$91                    ; 00DE 3e91     톤 0 음량 1단계 감쇠
        LD     (SN1_LATCH),A            ; 00E0 320080
        LD     (SN1_WRITE),A            ; 00E3 320280   두 칩에 같은 소리를 낸다
loc_00E6:
        DEC    A                        ; 00E6 3d       짧은 지연
        JR     NZ,loc_00E6              ; 00E7 20fd     256번 돈다
        LD     HL,$0053                 ; 00E9 215300   톤 주기 $53
        XOR    A                        ; 00EC af
        SCF                             ; 00ED 37       톤 레지스터 바이트 만들기: 비트 7 = 1
        RRA                             ; 00EE 1f
        AND    $E0                      ; 00EF e6e0     채널 0
        LD     B,A                      ; 00F1 47
        LD     A,L                      ; 00F2 7d
        AND    $0F                      ; 00F3 e60f     주기 하위 4비트
        OR     B                        ; 00F5 b0
        LD     (SN1_LATCH),A            ; 00F6 320080   두 칩에 같은 값을 쓴다
        LD     (SN1_WRITE),A            ; 00F9 320280   sn2(sn1과 같은 값)
        ADD    HL,HL                    ; 00FC 29       주기 상위 6비트를 H로 옮김
        ADD    HL,HL                    ; 00FD 29
        ADD    HL,HL                    ; 00FE 29
        ADD    HL,HL                    ; 00FF 29
        LD     A,H                      ; 0100 7c
        AND    $3F                      ; 0101 e63f     데이터 바이트는 비트 7 = 0
        NOP                             ; 0103 00       칩이 받아들일 시간
        NOP                             ; 0104 00
        NOP                             ; 0105 00
        NOP                             ; 0106 00
        LD     (SN1_LATCH),A            ; 0107 320080
        LD     (SN1_WRITE),A            ; 010A 320280   칩에 둘째 바이트
        JP     sound_reset              ; 010D c30000   처음부터 다시 검사
        DB     $71,$19                  ; 0110          실행되지 않는 바이트 (JR NZ,$013D로 풀린다. 고치고 남은 흔적으로 보임)

; ---- RAM 검사 1단계: B = $00, $55, $AA, $FF로 $4000-$43FF를 채우며 바로 되읽는다. 스택을 쓰지 않는다.
ram_test:
        LD     (HL),B                   ; 0112 70       쓰고
        LD     A,(HL)                   ; 0113 7e       방금 쓴 값
        CP     B                        ; 0114 b8       되읽어 비교
        JR     NZ,test_failed           ; 0115 20c7     다르면 불량
        INC    HL                       ; 0117 23
        LD     A,H                      ; 0118 7c
        SUB    $44                      ; 0119 d644     $4400에 닿았는지
        JR     NZ,ram_test              ; 011B 20f5     끝까지 되풀이
        LD     A,B                      ; 011D 78       다음 값: +$55
        ADD    A,$55                    ; 011E c655     $00 -> $55 -> $AA -> $FF
        LD     B,A                      ; 0120 47
        JP     NC,ram_test_next         ; 0121 d20200   넘칠 때까지 (4회)

; RAM 검사 2단계: 주소마다 다른 값(0-$FE 되풀이)을 써서 비교한다.
        LD     B,$00                    ; 0124 0600     B = 기대값
        LD     C,$00                    ; 0126 0e00     C = 쓸 값
        LD     HL,slot1_cmd             ; 0128 210040
ram_test2_loop:
        LD     (HL),C                   ; 012B 71       쓰기
        LD     A,(HL)                   ; 012C 7e       되읽기
        CP     B                        ; 012D b8
        JR     NZ,test_failed           ; 012E 20ae     불량
        INC    C                        ; 0130 0c       다음 주소의 값
        CP     $FF                      ; 0131 feff     $FF는 쓰지 않는다
        JR     Z,ram_test_wrap          ; 0133 28a3     $FE 다음은 0
        INC    B                        ; 0135 04       기대값도 +1
ram_test2_next:
        INC    HL                       ; 0136 23       다음 주소
        LD     A,H                      ; 0137 7c
        SUB    $44                      ; 0138 d644
        JR     NZ,ram_test2_loop        ; 013A 20ef     RAM 끝까지

; ROM 검사: $0000-$1FFF의 16비트 합이 $DFC7이어야 한다.
        LD     DE,$0000                 ; 013C 110000   DE = 읽을 주소
        LD     HL,$0000                 ; 013F 210000   HL = 합
        LD     B,$00                    ; 0142 0600
rom_sum_loop:
        LD     A,(DE)                   ; 0144 1a       ROM 한 바이트
        LD     C,A                      ; 0145 4f
        ADD    HL,BC                    ; 0146 09       합에 더함
        INC    DE                       ; 0147 13
        LD     A,D                      ; 0148 7a
        CP     $20                      ; 0149 fe20     8KB 끝까지
        JR     NZ,rom_sum_loop          ; 014B 20f7     8192바이트
        LD     A,H                      ; 014D 7c
        CP     $8E                      ; 014E fe8e     합의 상위 바이트
        JR     NZ,test_failed           ; 0150 208c     불량
        LD     A,L                      ; 0152 7d
        CP     $E6                      ; 0153 fee6     합의 하위 바이트
        JR     NZ,test_failed           ; 0155 2087     불량

; RAM을 지우고 장치를 초기화한다.
        LD     B,$00                    ; 0157 0600     채울 값 0
        LD     HL,slot1_cmd             ; 0159 210040
ram_clear_loop:
        LD     (HL),B                   ; 015C 70       0으로 채움
        INC    HL                       ; 015D 23
        LD     A,H                      ; 015E 7c
        SUB    $44                      ; 015F d644
        JR     NZ,ram_clear_loop        ; 0161 20f9     RAM 1KB 끝까지
        LD     SP,HL                    ; 0163 f9       스택 = $4400 (RAM 끝)
        IM     1                        ; 0164 ed56     IRQ는 $0038로
        CALL   port_busy                ; 0166 cd6003   용도 미확인 포트
        XOR    A                        ; 0169 af
        LD     (IO_A003),A              ; 016A 3203a0   용도 미확인 포트
        CALL   mute_sn2_tone0           ; 016D cd8c02   sn2 톤 0 끔
        CALL   mute_sn2_tone1           ; 0170 cd9b02   sn2 톤 1 끔
        CALL   mute_sn2_tone2           ; 0173 cda102   sn2 톤 2와 잡음 끔
        CALL   mute_sn2_noise           ; 0176 cdae02   sn2 잡음 끔 (한 번 더)
        CALL   mute_sn1_tone0           ; 0179 cdb802   sn1 톤 0 끔
        CALL   mute_sn1_tone1           ; 017C cdc702   sn1 톤 1 끔
        CALL   mute_sn1_tone2           ; 017F cdcd02   sn1 톤 2와 잡음 끔
        CALL   mute_sn1_noise           ; 0182 cdda02   sn1 잡음 끔 (한 번 더)

; ---- main_loop: 타이머 비트 2가 0에서 1로 바뀔 때마다 한 번(4096 CPU 클럭, 약 874 Hz) 여섯 슬롯을 처리한다.
; 슬롯마다 명령이 새것이면 slot_start, 진행 중이면 slot_update를 부른다. 슬롯 사이에서만 IRQ를 받는다.
main_loop:
        EI                              ; 0185 fb       기다리는 동안 명령을 받을 수 있다
wait_timer_low:
        LD     A,(SOUND_TIMER)          ; 0186 3a0580   비트 2 = 1024로 나눈 타이머
        AND    $04                      ; 0189 e604     비트 2만
        JR     NZ,wait_timer_low        ; 018B 20f9     0이 될 때까지
wait_timer_high:
        LD     A,(SOUND_TIMER)          ; 018D 3a0580
        AND    $04                      ; 0190 e604     비트 2만
        JR     Z,wait_timer_high        ; 0192 28f9     1이 될 때까지
        DI                              ; 0194 f3       슬롯 처리 중에는 명령을 받지 않는다
        LD     A,$01                    ; 0195 3e01     슬롯 1
        LD     (cur_slot),A             ; 0197 320c40   set_tone 등이 채널을 고를 때 쓴다
        LD     A,(slot1_run)            ; 019A 3a0140   진행 중인지
        OR     A                        ; 019D b7       진행 표시가 0이면 새 명령
        LD     A,(slot1_cmd)            ; 019E 3a0040   A = 명령 번호
        JR     Z,slot1_new              ; 01A1 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 01A3 cd5f02   진행 중: 갱신
        JP     slot1_end                ; 01A6 c3ac01   다음 슬롯으로
slot1_new:
        CALL   slot_start               ; 01A9 cd4c02   시작
slot1_end:
        EI                              ; 01AC fb       여기서 잠깐 IRQ를 받는다
        NOP                             ; 01AD 00
        NOP                             ; 01AE 00
        DI                              ; 01AF f3
        LD     A,$02                    ; 01B0 3e02     슬롯 2
        LD     (cur_slot),A             ; 01B2 320c40   현재 슬롯 = 2
        LD     A,(slot2_run)            ; 01B5 3a0340   진행 표시
        OR     A                        ; 01B8 b7
        LD     A,(slot2_cmd)            ; 01B9 3a0240   A = 명령 번호
        JR     Z,slot2_new              ; 01BC 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 01BE cd5f02   진행 중: 갱신
        JP     slot2_end                ; 01C1 c3c701
slot2_new:
        CALL   slot_start               ; 01C4 cd4c02   시작
slot2_end:
        EI                              ; 01C7 fb       IRQ 틈
        NOP                             ; 01C8 00
        NOP                             ; 01C9 00
        DI                              ; 01CA f3
        LD     A,$03                    ; 01CB 3e03     슬롯 3
        LD     (cur_slot),A             ; 01CD 320c40   현재 슬롯 = 3
        LD     A,(slot3_run)            ; 01D0 3a0540   진행 표시
        OR     A                        ; 01D3 b7
        LD     A,(slot3_cmd)            ; 01D4 3a0440   A = 명령 번호
        JR     Z,slot3_new              ; 01D7 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 01D9 cd5f02   진행 중: 갱신
        JP     slot3_end                ; 01DC c3e201
slot3_new:
        CALL   slot_start               ; 01DF cd4c02   시작
slot3_end:
        EI                              ; 01E2 fb       IRQ 틈
        NOP                             ; 01E3 00
        NOP                             ; 01E4 00
        DI                              ; 01E5 f3
        LD     A,$04                    ; 01E6 3e04     슬롯 4 (여기부터 sn1)
        LD     (cur_slot),A             ; 01E8 320c40   현재 슬롯 = 4
        LD     A,(slot4_run)            ; 01EB 3a0740   진행 표시
        OR     A                        ; 01EE b7
        LD     A,(slot4_cmd)            ; 01EF 3a0640   A = 명령 번호
        JR     Z,slot4_new              ; 01F2 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 01F4 cd5f02   진행 중: 갱신
        JP     slot4_end                ; 01F7 c3fd01
slot4_new:
        CALL   slot_start               ; 01FA cd4c02   시작
slot4_end:
        EI                              ; 01FD fb       IRQ 틈
        NOP                             ; 01FE 00
        NOP                             ; 01FF 00
        DI                              ; 0200 f3
        LD     A,$05                    ; 0201 3e05     슬롯 5
        LD     (cur_slot),A             ; 0203 320c40   현재 슬롯 = 5
        LD     A,(slot5_run)            ; 0206 3a0940   진행 표시
        OR     A                        ; 0209 b7
        LD     A,(slot5_cmd)            ; 020A 3a0840   A = 명령 번호
        JR     Z,slot5_new              ; 020D 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 020F cd5f02   진행 중: 갱신
        JP     slot5_end                ; 0212 c31802
slot5_new:
        CALL   slot_start               ; 0215 cd4c02   시작
slot5_end:
        EI                              ; 0218 fb       IRQ 틈
        NOP                             ; 0219 00
        NOP                             ; 021A 00
        DI                              ; 021B f3
        LD     A,$06                    ; 021C 3e06     슬롯 6
        LD     (cur_slot),A             ; 021E 320c40   현재 슬롯 = 6
        LD     A,(slot6_run)            ; 0221 3a0b40   진행 표시
        OR     A                        ; 0224 b7
        LD     A,(slot6_cmd)            ; 0225 3a0a40   A = 명령 번호
        JR     Z,slot6_new              ; 0228 2806     새 명령이면 시작 루틴
        CALL   slot_update              ; 022A cd5f02   진행 중: 갱신
        JP     check_idle               ; 022D c33302
slot6_new:
        CALL   slot_start               ; 0230 cd4c02   시작
check_idle:
        LD     B,$06                    ; 0233 0606     여섯 슬롯이 모두 비었는지 확인
        LD     HL,slot1_cmd             ; 0235 210040
check_idle_loop:
        LD     A,(HL)                   ; 0238 7e       명령 번호
        OR     A                        ; 0239 b7
        JR     NZ,not_idle              ; 023A 200a     하나라도 연주 중
        INC    HL                       ; 023C 23       다음 슬롯
        INC    HL                       ; 023D 23
        DJNZ   check_idle_loop          ; 023E 10f8     여섯 슬롯
        CALL   port_idle                ; 0240 cd5c03   조용할 때: 포트 $8079에 쓴다
        JP     main_loop                ; 0243 c38501   다음 틱을 기다린다
not_idle:
        CALL   port_busy                ; 0246 cd6003   소리가 날 때: 포트 $8001에 쓴다
        JP     main_loop                ; 0249 c38501   다음 틱을 기다린다

; ---- slot_start: A = 명령 번호의 시작 루틴을 실행한다. 루틴이 0을 돌려주면 진행 중으로 표시하고, 아니면 슬롯을 비운다.
slot_start:
        LD     HL,start_table           ; 024C 21011c   명령별 시작 루틴 표
        RST    $18                      ; 024F df       시작 루틴 표로
        OR     A                        ; 0250 b7       0 = 계속 연주
        JR     NZ,free_slot             ; 0251 2014     0이 아니면 바로 끝난 소리
        LD     HL,slot1_cmd             ; 0253 210040   이 뒤로 L만 바꿔 슬롯을 고른다
        LD     A,(cur_slot)             ; 0256 3a0c40   슬롯 n의 진행 표시 = $4000 + 2n - 1
        ADD    A,A                      ; 0259 87       슬롯 번호 x 2
        DEC    A                        ; 025A 3d       진행 표시는 홀수 주소
        LD     L,A                      ; 025B 6f
        LD     (HL),$01                 ; 025C 3601     진행 중으로 표시
        RET                             ; 025E c9

; ---- slot_update: A = 명령 번호의 갱신 루틴을 실행한다. 0이 아닌 값을 돌려주면 연주가 끝난 것이다.
slot_update:
        OR     A                        ; 025F b7       명령 0은 갱신할 것이 없다
        RET    Z                        ; 0260 c8       빈 슬롯
        LD     HL,update_table          ; 0261 216f1c   명령별 갱신 루틴 표
        RST    $18                      ; 0264 df       갱신 루틴 표로
        OR     A                        ; 0265 b7       0 = 계속 연주
        RET    Z                        ; 0266 c8       아직 연주 중
free_slot:
        LD     HL,slot1_cmd             ; 0267 210040   슬롯 비우기: 명령과 진행 표시를 0으로
        LD     A,(cur_slot)             ; 026A 3a0c40   슬롯 번호로
        DEC    A                        ; 026D 3d
        ADD    A,A                      ; 026E 87       2바이트씩
        LD     L,A                      ; 026F 6f       명령 번호의 주소
        XOR    A                        ; 0270 af
        LD     (HL),A                   ; 0271 77       명령 = 0
        INC    L                        ; 0272 2c
        LD     (HL),A                   ; 0273 77       진행 표시 = 0
        RET                             ; 0274 c9

; ---- mute_slot: 명령 0의 시작 루틴. 현재 슬롯에 해당하는 톤 채널의 음량을 끈다.
mute_slot:
        LD     A,(cur_slot)             ; 0275 3a0c40
        CP     $02                      ; 0278 fe02     슬롯 1이면 그대로 아래의 mute_sn2_tone0으로
        JR     Z,mute_sn2_tone1         ; 027A 281f     슬롯 2: sn2 톤 1
        CP     $03                      ; 027C fe03
        JR     Z,mute_sn2_tone2         ; 027E 2821     슬롯 3: sn2 톤 2
        CP     $04                      ; 0280 fe04
        JR     Z,mute_sn1_tone0         ; 0282 2834     슬롯 4: sn1 톤 0
        CP     $05                      ; 0284 fe05
        JR     Z,mute_sn1_tone1         ; 0286 283f     슬롯 5: sn1 톤 1
        CP     $06                      ; 0288 fe06
        JR     Z,mute_sn1_tone2         ; 028A 2841     슬롯 6: sn1 톤 2

; ---- 슬롯 1 정지: sn2 톤 0
mute_sn2_tone0:
        LD     A,$9F                    ; 028C 3e9f     $9F = 톤 0 음량 끔
        LD     C,$20                    ; 028E 0e20     (이 값은 쓰이지 않음)
sn2_write_clear:
        RST    $10                      ; 0290 d7       sn2에 쓰기
        LD     IX,$0000                 ; 0291 dd210000 IX, IY도 지움
        LD     IY,$0000                 ; 0295 fd210000
        XOR    A                        ; 0299 af       0 = 정상
        RET                             ; 029A c9

; ---- 슬롯 2 정지: sn2 톤 1
mute_sn2_tone1:
        LD     A,$9F                    ; 029B 3e9f     톤 0의 값을 바탕으로
        ADD    A,$20                    ; 029D c620     $BF = 톤 1 음량 끔
        JR     sn2_write_clear          ; 029F 18ef     sn2에 쓰고 끝

; ---- 슬롯 3 정지: sn2 톤 2와 잡음
mute_sn2_tone2:
        LD     A,$BF                    ; 02A1 3ebf     톤 1의 값을 바탕으로
        ADD    A,$20                    ; 02A3 c620     $DF = 톤 2 음량 끔
        RST    $10                      ; 02A5 d7       쓰고 이어서 잡음도 끈다
        LD     IX,$0000                 ; 02A6 dd210000
        LD     IY,$0000                 ; 02AA fd210000

; ---- mute_sn2_noise: sn2 잡음 채널을 끈다
mute_sn2_noise:
        LD     A,$DF                    ; 02AE 3edf     톤 2의 값을 바탕으로
        ADD    A,$20                    ; 02B0 c620     $FF = 잡음 음량 끔
        NOP                             ; 02B2 00
        NOP                             ; 02B3 00
        NOP                             ; 02B4 00
        NOP                             ; 02B5 00
        JR     sn2_write_clear          ; 02B6 18d8

; ---- 슬롯 4 정지: sn1 톤 0
mute_sn1_tone0:
        LD     A,$9F                    ; 02B8 3e9f
        LD     C,$20                    ; 02BA 0e20     (쓰이지 않음)
sn1_write_clear:
        RST    $08                      ; 02BC cf       sn1에 쓰기
        LD     IX,$0000                 ; 02BD dd210000
        LD     IY,$0000                 ; 02C1 fd210000
        XOR    A                        ; 02C5 af       0 = 정상
        RET                             ; 02C6 c9

; ---- 슬롯 5 정지: sn1 톤 1
mute_sn1_tone1:
        LD     A,$9F                    ; 02C7 3e9f
        ADD    A,$20                    ; 02C9 c620     $BF = 톤 1 음량 끔
        JR     sn1_write_clear          ; 02CB 18ef     sn1에 쓰고 끝

; ---- 슬롯 6 정지: sn1 톤 2와 잡음
mute_sn1_tone2:
        LD     A,$BF                    ; 02CD 3ebf
        ADD    A,$20                    ; 02CF c620     $DF = 톤 2 음량 끔
        RST    $08                      ; 02D1 cf       쓰고 이어서 잡음도 끈다
        LD     IX,$0000                 ; 02D2 dd210000
        LD     IY,$0000                 ; 02D6 fd210000

; ---- mute_sn1_noise: sn1 잡음 채널을 끈다
mute_sn1_noise:
        LD     A,$DF                    ; 02DA 3edf
        ADD    A,$20                    ; 02DC c620     $FF = 잡음 음량 끔
        JR     sn1_write_clear          ; 02DE 18dc     sn1에 쓰고 끝

; ---- set_tone: HL = 톤 주기(10비트)를 현재 슬롯의 채널에 쓴다. 슬롯 1-3은 sn2, 4-6은 sn1.
set_tone:
        LD     A,(cur_slot)             ; 02E0 3a0c40   슬롯 번호로 칩과 채널을 정한다
        CP     $04                      ; 02E3 fe04
        JR     NC,set_tone_sn1          ; 02E5 301a     슬롯 4-6
        DEC    A                        ; 02E7 3d       채널 0-2
        RRCA                            ; 02E8 0f       채널 번호를 비트 5-6 자리로
        RRCA                            ; 02E9 0f       비트 0-1이 비트 6-7로
        SCF                             ; 02EA 37       비트 7 = 1 (레지스터 선택 바이트)
        RRA                             ; 02EB 1f       채널 번호가 비트 5-6으로 내려온다
        AND    $E0                      ; 02EC e6e0     1cc0 0000
        LD     B,A                      ; 02EE 47       B = 채널 부분
        LD     A,L                      ; 02EF 7d
        AND    $0F                      ; 02F0 e60f     주기 하위 4비트
        OR     B                        ; 02F2 b0       채널과 주기를 합침
        RST    $10                      ; 02F3 d7       첫 바이트
        ADD    HL,HL                    ; 02F4 29       HL x 16: 상위 6비트가 H로
        ADD    HL,HL                    ; 02F5 29
        ADD    HL,HL                    ; 02F6 29
        ADD    HL,HL                    ; 02F7 29
        LD     A,H                      ; 02F8 7c
        AND    $3F                      ; 02F9 e63f
        NOP                             ; 02FB 00       칩이 받아들일 시간
        NOP                             ; 02FC 00
        NOP                             ; 02FD 00
        NOP                             ; 02FE 00
        RST    $10                      ; 02FF d7       둘째 바이트
        RET                             ; 0300 c9
set_tone_sn1:
        SUB    $04                      ; 0301 d604     채널 0-2
        RRCA                            ; 0303 0f
        RRCA                            ; 0304 0f
        SCF                             ; 0305 37       비트 7 = 1
        RRA                             ; 0306 1f
        AND    $E0                      ; 0307 e6e0
        LD     B,A                      ; 0309 47       B = 채널 부분
        LD     A,L                      ; 030A 7d
        AND    $0F                      ; 030B e60f     주기 하위 4비트
        OR     B                        ; 030D b0       채널과 주기를 합침
        RST    $08                      ; 030E cf       첫 바이트
        ADD    HL,HL                    ; 030F 29       HL x 16
        ADD    HL,HL                    ; 0310 29
        ADD    HL,HL                    ; 0311 29
        ADD    HL,HL                    ; 0312 29
        LD     A,H                      ; 0313 7c       상위 부분
        AND    $3F                      ; 0314 e63f     주기 상위 6비트
        RST    $08                      ; 0316 cf       둘째 바이트
        RET                             ; 0317 c9

; ---- set_volume: C = $90-$9F(감쇠 0-15)를 현재 슬롯의 톤 채널 음량에 쓴다.
set_volume:
        LD     A,(cur_slot)             ; 0318 3a0c40   슬롯 번호
        CP     $04                      ; 031B fe04     슬롯 4-6은 sn1
        JR     NC,set_volume_sn1        ; 031D 3007     슬롯 4-6
        DEC    A                        ; 031F 3d
set_volume_sn2:
        RRCA                            ; 0320 0f       채널 번호 x $20
        RRCA                            ; 0321 0f
        RRCA                            ; 0322 0f       채널 번호가 비트 5-6에 온다
        OR     C                        ; 0323 b1       음량 명령과 합침
        RST    $10                      ; 0324 d7       sn2로
        RET                             ; 0325 c9
set_volume_sn1:
        SUB    $04                      ; 0326 d604     채널 0-2
set_volume_sn1_ch:
        RRCA                            ; 0328 0f       채널 번호 x $20 (3 = 잡음)
        RRCA                            ; 0329 0f
        RRCA                            ; 032A 0f
        OR     C                        ; 032B b1       음량 명령과 합침
        RST    $08                      ; 032C cf       sn1로
        RET                             ; 032D c9

; ---- set_noise_volume: 잡음 소리의 음량. 슬롯 6이면 sn1의 잡음 채널, 슬롯 3이면 sn2의 잡음 채널에 쓴다.
; 잡음은 톤 2의 주파수를 따라가도록 설정되므로(noise_mode) 톤 2를 끄고 잡음만 들리게 한다.
set_noise_volume:
        LD     A,(cur_slot)             ; 032E 3a0c40   슬롯 번호
        CP     $06                      ; 0331 fe06     슬롯 6?
        JR     Z,set_noise_volume_sn1   ; 0333 2803
        JP     set_volume_sn2           ; 0335 c32003   슬롯 번호를 그대로 채널로 쓴다: 슬롯 3 -> 채널 3 = 잡음
set_noise_volume_sn1:
        SUB    $03                      ; 0338 d603     6 - 3 = 채널 3 = 잡음
        JP     set_volume_sn1_ch        ; 033A c32803   채널 3으로 음량 쓰기

; ---- noise_mode: 잡음 종류 A를 쓴다. 3 = 주기 잡음, 7 = 백색 잡음 (둘 다 톤 2의 주파수를 따라감).
noise_mode:
        NOP                             ; 033D 00       시간 지연용
        NOP                             ; 033E 00
        NOP                             ; 033F 00
        NOP                             ; 0340 00
        NOP                             ; 0341 00
        NOP                             ; 0342 00
        NOP                             ; 0343 00
        NOP                             ; 0344 00
        NOP                             ; 0345 00
        NOP                             ; 0346 00
        CP     $08                      ; 0347 fe08     0-7만 허용
        RET    NC                       ; 0349 d0       잘못된 값은 무시
        LD     B,A                      ; 034A 47
        LD     A,(cur_slot)             ; 034B 3a0c40   슬롯 6이면 sn1
        CP     $06                      ; 034E fe06
        JR     Z,noise_mode_sn1         ; 0350 2805
        LD     A,B                      ; 0352 78
        OR     $E0                      ; 0353 f6e0     $E0 = 잡음 제어 레지스터
        RST    $10                      ; 0355 d7       sn2로
        RET                             ; 0356 c9
noise_mode_sn1:
        LD     A,B                      ; 0357 78
        OR     $E0                      ; 0358 f6e0
        RST    $08                      ; 035A cf       sn1로
        RET                             ; 035B c9

; ---- port_idle: 모든 슬롯이 비었을 때 포트 $8079에 쓴다. 하드웨어 기능은 미확인.
port_idle:
        LD     (IO_8079),A              ; 035C 327980
        RET                             ; 035F c9

; ---- port_busy: 소리가 날 때와 초기화 때 포트 $8001에 쓴다. 하드웨어 기능은 미확인.
port_busy:
        LD     (IO_8001),A              ; 0360 320180
        RET                             ; 0363 c9
