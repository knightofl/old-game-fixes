; sound_fx.asm - $1C1D 부터

; ---- 명령 $0F 시작 (짝 $10): 최대 음량에서 시작해 톤 주기를 짧게 조이며 사라지는 효과음.
; 변수 3바이트: 이번 단계의 시작 주기, 현재 주기, 음량.
fx0f_start_rtn:
        LD     HL,fx0f_start            ; 1C1D 218940   변수 자리
sweep_init_c0:
        LD     (HL),$C0                 ; 1C20 36c0     다음 단계의 기준 주기 $C0
sweep_init:
        INC    L                        ; 1C22 2c       현재 주기 자리
        LD     (HL),$00                 ; 1C23 3600     첫 갱신에서 $FF가 된다
        INC    L                        ; 1C25 2c       음량 자리
        LD     C,$90                    ; 1C26 0e90     최대 음량
        LD     (HL),C                   ; 1C28 71       음량 기억
        CALL   set_volume               ; 1C29 cd0b03   소리 시작
        LD     HL,$0200                 ; 1C2C 210002   첫 음은 낮은 음 (주기 $200)
        RST    $28                      ; 1C2F ef       톤 주기 쓰고 A = 0
        RET                             ; 1C30 c9

; ---- 명령 $0F 갱신: 현재 주기를 매 틱 1씩 줄이고 64틱마다 칩에 쓴다. $80이 되면 다음 단계로 넘어간다.
fx0f_update:
        LD     HL,fx0f_period           ; 1C31 218a40   현재 주기
sweep64_step:
        DEC    (HL)                     ; 1C34 35       매 틱 1씩 감소
        LD     A,(HL)                   ; 1C35 7e
        CP     $80                      ; 1C36 fe80     $80까지 내려왔는지
        JR     Z,sweep64_next           ; 1C38 280b     단계 끝
        LD     L,A                      ; 1C3A 6f
        AND    $3F                      ; 1C3B e63f     64의 배수일 때만 소리를 바꾼다
        JR     Z,sweep_set_tone         ; 1C3D 2802     64틱마다 한 번
fx_continue:
        XOR    A                        ; 1C3F af       0 = 계속
        RET                             ; 1C40 c9
sweep_set_tone:
        LD     H,$00                    ; 1C41 2600     주기 = 현재 값
        RST    $28                      ; 1C43 ef
        RET                             ; 1C44 c9
sweep64_next:
        DEC    L                        ; 1C45 2d       다음 단계의 시작 주기
        LD     A,(HL)                   ; 1C46 7e       이번 단계가 시작된 주기
        SUB    $08                      ; 1C47 d608     8씩 짧아진다
sweep_next:
        LD     (HL),A                   ; 1C49 77       새 시작 주기
        INC    L                        ; 1C4A 2c
        LD     (HL),A                   ; 1C4B 77       현재 주기도 같이
        INC    L                        ; 1C4C 2c
        INC    (HL)                     ; 1C4D 34       음량 한 단계 작게
        LD     A,(HL)                   ; 1C4E 7e       새 음량
        CP     $98                      ; 1C4F fe98     8단계면 끝
        JR     Z,fx_done                ; 1C51 2803
        LD     C,(HL)                   ; 1C53 4e
        RST    $30                      ; 1C54 f7       음량 쓰고 A = 0
        RET                             ; 1C55 c9
fx_done:LD     A,$FF                    ; 1C56 3eff     $FF = 끝, 슬롯을 비운다
        RET                             ; 1C58 c9

; ---- 명령 $10 시작: $0F와 같은 소리를 슬롯 6(다른 칩)에서 낸다. 칩 클럭이 절반이라 한 옥타브 낮다.
fx10_start_rtn:
        LD     HL,fx10_start            ; 1C59 218e40   변수 자리
        JP     sweep_init_c0            ; 1C5C c3201c

; ---- 명령 $10 갱신: $0F와 같은 처리를 슬롯 6 변수로
fx10_update:
        LD     HL,fx10_period           ; 1C5F 218f40   현재 주기
        JP     sweep64_step             ; 1C62 c3341c

; ---- 명령 $11 시작 (짝 $12): $0F와 같은 방식이나 기준 주기 $E0에서 시작해 더 자주 바뀐다.
fx11_start_rtn:
        LD     HL,fx11_start            ; 1C65 219340   변수 자리
sweep_init_e0:
        LD     (HL),$E0                 ; 1C68 36e0     첫 단계의 기준 주기 $E0
        JR     sweep_init               ; 1C6A 18b6

; ---- 명령 $11 갱신: 32틱마다 칩에 쓰고, 단계마다 시작 주기를 10씩 줄인다.
fx11_update:
        LD     HL,fx11_period           ; 1C6C 219440   현재 주기
sweep32_step:
        DEC    (HL)                     ; 1C6F 35       매 틱 1씩 감소
        LD     A,(HL)                   ; 1C70 7e
        CP     $80                      ; 1C71 fe80     $80까지 내려왔는지
        JR     Z,sweep32_next           ; 1C73 2809     단계 끝
        LD     L,A                      ; 1C75 6f
        AND    $1F                      ; 1C76 e61f     32의 배수일 때만
        JR     NZ,fx_continue           ; 1C78 20c5     32틱마다 한 번
        LD     H,$00                    ; 1C7A 2600
        RST    $28                      ; 1C7C ef       톤 주기 쓰고 A = 0
        RET                             ; 1C7D c9
sweep32_next:
        DEC    L                        ; 1C7E 2d
        LD     A,(HL)                   ; 1C7F 7e       이번 단계가 시작된 주기
        SUB    $0A                      ; 1C80 d60a     10씩 짧아진다
        JR     sweep_next               ; 1C82 18c5

; ---- 명령 $12 시작: $11의 슬롯 6 채널
fx12_start_rtn:
        LD     HL,fx12_start            ; 1C84 219840   변수 자리
        JP     sweep_init_e0            ; 1C87 c3681c

; ---- 명령 $12 갱신: $11과 같은 처리를 슬롯 6 변수로
fx12_update:
        LD     HL,fx12_period           ; 1C8A 219940   현재 주기
        JP     sweep32_step             ; 1C8D c36f1c

; ---- 명령 $0D 시작 (짝 $0E): 높은 음에서 내려갔다가 낮은 음에서 다시 올라오는 효과음, $C0틱 동안.
fx0d_start_rtn:
        LD     HL,$0038                 ; 1C90 213800   첫 주기 $38
        LD     (fx0d_period),HL         ; 1C93 229c40   주기 기억
        CALL   set_tone                 ; 1C96 cdd302   톤 주기 쓰기
        LD     HL,fx0d_time             ; 1C99 219b40   남은 시간 변수
slide_init:
        LD     (HL),$C0                 ; 1C9C 36c0     길이
        LD     C,$90                    ; 1C9E 0e90     최대 음량
        RST    $30                      ; 1CA0 f7       소리 시작, A = 0
        RET                             ; 1CA1 c9

; ---- 명령 $0D 갱신: 남은 시간 $78까지는 주기 +8(음 내림), 거기서 주기를 $180으로 되돌린 뒤 -4, 끝 무렵 -2(음 올림).
fx0d_update:
        LD     HL,fx0d_time             ; 1CA2 219b40   남은 시간
slide_step:
        DEC    (HL)                     ; 1CA5 35       한 틱 지남
        LD     A,(HL)                   ; 1CA6 7e
        JR     Z,fx_done2               ; 1CA7 282a     시간 끝
        INC    L                        ; 1CA9 2c       HL = 주기 변수
        CP     $78                      ; 1CAA fe78     남은 시간 $78에서 방향이 바뀐다
        JR     Z,slide_turn             ; 1CAC 281e     전환점
        JR     C,slide_up               ; 1CAE 3806     후반
        LD     BC,$0008                 ; 1CB0 010800   전반: 매 틱 +8
        JP     add_period               ; 1CB3 c3c01c
slide_up:
        CP     $40                      ; 1CB6 fe40     남은 시간 $40을 기준으로
        LD     BC,$FFFC                 ; 1CB8 01fcff   후반 앞쪽: 매 틱 -4
        JR     NC,add_period            ; 1CBB 3003
        LD     BC,$FFFE                 ; 1CBD 01feff   후반 뒤쪽: 매 틱 -2
add_period:
        LD     E,(HL)                   ; 1CC0 5e       DE = 주기
        INC    HL                       ; 1CC1 23
        LD     D,(HL)                   ; 1CC2 56
        EX     DE,HL                    ; 1CC3 eb
add_period_hl:
        ADD    HL,BC                    ; 1CC4 09       HL = 새 주기, DE = 변수 주소 + 1
        EX     DE,HL                    ; 1CC5 eb       HL = 변수 주소, DE = 새 주기
        LD     (HL),D                   ; 1CC6 72       상위 바이트부터 저장
        DEC    HL                       ; 1CC7 2b
        LD     (HL),E                   ; 1CC8 73       하위 바이트 저장
        EX     DE,HL                    ; 1CC9 eb
        RST    $28                      ; 1CCA ef       칩에 쓰고 A = 0
        RET                             ; 1CCB c9
slide_turn:
        LD     (HL),$80                 ; 1CCC 3680     주기 = $0180
        INC    L                        ; 1CCE 2c
        LD     (HL),$01                 ; 1CCF 3601     상위 바이트 = 1
fx_continue2:
        XOR    A                        ; 1CD1 af       0 = 계속
        RET                             ; 1CD2 c9
fx_done2:
        LD     A,$FF                    ; 1CD3 3eff     $FF = 끝
        RET                             ; 1CD5 c9

; ---- 명령 $0E 시작: $0D의 슬롯 6 채널
fx0e_start_rtn:
        LD     HL,$0038                 ; 1CD6 213800   첫 주기 $38
        LD     (fx0e_period),HL         ; 1CD9 229f40   주기 기억
        CALL   set_tone                 ; 1CDC cdd302   톤 주기 쓰기
        LD     HL,fx0e_time             ; 1CDF 219e40   남은 시간 변수
        JP     slide_init               ; 1CE2 c39c1c

; ---- 명령 $0E 갱신: $0D와 같은 처리를 슬롯 6 변수로
fx0e_update:
        LD     HL,fx0e_time             ; 1CE5 219e40   남은 시간
        JP     slide_step               ; 1CE8 c3a51c

; ---- 명령 $13 시작 (짝 $14): 높은 음에서 뚝뚝 떨어지는 소리를 음량을 줄여 가며 5번 되풀이한다.
fx13_start_rtn:
        LD     HL,$0020                 ; 1CEB 212000   첫 주기 $20
        LD     (fx13_period),HL         ; 1CEE 22a340   주기 기억
        CALL   set_tone                 ; 1CF1 cdd302   톤 주기 쓰기
        LD     HL,fx13_count            ; 1CF4 21a140   카운터부터 초기화
drop_init:
        LD     (HL),$00                 ; 1CF7 3600     카운터 0
        INC    L                        ; 1CF9 2c
        LD     C,$90                    ; 1CFA 0e90     최대 음량
        LD     (HL),C                   ; 1CFC 71       음량 기억
        RST    $30                      ; 1CFD f7       소리 시작, A = 0
        RET                             ; 1CFE c9

; ---- 명령 $13 갱신: 32틱마다 주기에 카운터 값($20, $40, $60)을 더해 점점 크게 떨어뜨린다. 97틱에 한 번 되풀이.
fx13_update:
        LD     HL,fx13_count            ; 1CFF 21a140   카운터
drop_step:
        INC    (HL)                     ; 1D02 34       한 틱 지남
        LD     A,(HL)                   ; 1D03 7e
        CP     $61                      ; 1D04 fe61     한 번 끝?
        JR     Z,drop_again             ; 1D06 2811
        LD     C,A                      ; 1D08 4f       더할 값
        AND    $1F                      ; 1D09 e61f     32틱마다
        JR     NZ,fx_continue2          ; 1D0B 20c4     그 밖의 틱은 그대로
        LD     B,$00                    ; 1D0D 0600     BC = 더할 값
        INC    HL                       ; 1D0F 23       HL = 주기 변수
        INC    HL                       ; 1D10 23
        EX     DE,HL                    ; 1D11 eb
        LD     A,(DE)                   ; 1D12 1a       HL = 현재 주기
        LD     L,A                      ; 1D13 6f
        INC    DE                       ; 1D14 13
        LD     A,(DE)                   ; 1D15 1a       주기 상위 바이트
        LD     H,A                      ; 1D16 67
        JR     add_period_hl            ; 1D17 18ab     더해서 저장하고 칩에 쓴다
drop_again:
        LD     (HL),$00                 ; 1D19 3600     카운터 다시 0
        INC    L                        ; 1D1B 2c
        INC    (HL)                     ; 1D1C 34       음량 한 단계 작게
        LD     A,(HL)                   ; 1D1D 7e
        CP     $95                      ; 1D1E fe95     5번 했으면 끝
        JR     Z,fx_done3               ; 1D20 2811     다섯 번 끝
        LD     C,A                      ; 1D22 4f
        EX     DE,HL                    ; 1D23 eb
        CALL   set_volume               ; 1D24 cd0b03   새 음량 쓰기 (HL은 DE에 잠시 보관)
        EX     DE,HL                    ; 1D27 eb
        INC    HL                       ; 1D28 23
        LD     (HL),$20                 ; 1D29 3620     주기를 $20으로 되돌림
        INC    HL                       ; 1D2B 23
        LD     (HL),$00                 ; 1D2C 3600     주기 상위 바이트 0
        LD     HL,$0020                 ; 1D2E 212000
        RST    $28                      ; 1D31 ef       톤 주기 쓰고 A = 0
        RET                             ; 1D32 c9
fx_done3:
        LD     A,$FF                    ; 1D33 3eff     $FF = 끝
        RET                             ; 1D35 c9

; ---- 명령 $14 시작: $13의 슬롯 6 채널
fx14_start_rtn:
        LD     HL,$0020                 ; 1D36 212000   첫 주기 $20
        LD     (fx14_period),HL         ; 1D39 22a740   주기 기억
        CALL   set_tone                 ; 1D3C cdd302   톤 주기 쓰기
        LD     HL,fx14_count            ; 1D3F 21a540   카운터부터 초기화
        JP     drop_init                ; 1D42 c3f71c

; ---- 명령 $14 갱신: $13과 같은 처리를 슬롯 6 변수로
fx14_update:
        LD     HL,fx14_count            ; 1D45 21a540   카운터
        JP     drop_step                ; 1D48 c3021d

; ---- 명령 $0B 시작 (짝 $0C): 주기를 조금씩 줄여 가는 짧은 음들을 묶음으로 울린다.
; 변수: +0 음의 남은 시간, +1 남은 음 수, +2 남은 묶음 수, +3 주기 16비트.
fx0b_start_rtn:
        LD     HL,fx0b_notes            ; 1D4B 21aa40   남은 음 수
        LD     (HL),$01                 ; 1D4E 3601     첫 묶음은 음 1개
        INC    L                        ; 1D50 2c       남은 묶음 수
        LD     (HL),$05                 ; 1D51 3605     묶음 5개
        LD     C,$9A                    ; 1D53 0e9a     작은 음량으로 시작
        CALL   set_volume               ; 1D55 cd0b03   음량 쓰기
bell_group_start:
        LD     HL,$0030                 ; 1D58 213000   첫 음의 주기 $30
        LD     (fx0b_period),HL         ; 1D5B 22ac40   주기 기억 (칩에는 첫 갱신에서 쓴다)
        LD     HL,fx0b_time             ; 1D5E 21a940   음의 남은 시간
set_note_time:
        LD     (HL),$20                 ; 1D61 3620     32틱
        XOR    A                        ; 1D63 af
        RET                             ; 1D64 c9

; ---- 명령 $0B 갱신
fx0b_update:
        LD     HL,fx0b_time             ; 1D65 21a940   음의 남은 시간
        DEC    (HL)                     ; 1D68 35       한 틱 지남
        LD     A,(HL)                   ; 1D69 7e
        JR     Z,fx0b_next_note         ; 1D6A 2813     음 끝
        AND    $03                      ; 1D6C e603     4틱마다
        JR     NZ,fx0b_continue         ; 1D6E 200d     나머지 틱은 그대로
        LD     BC,$FFFE                 ; 1D70 01feff   주기 -2: 음이 조금씩 올라간다
        LD     HL,(fx0b_period)         ; 1D73 2aac40
        ADD    HL,BC                    ; 1D76 09
        LD     (fx0b_period),HL         ; 1D77 22ac40   새 주기 기억
        CALL   set_tone                 ; 1D7A cdd302   톤 주기 쓰기
fx0b_continue:
        XOR    A                        ; 1D7D af       0 = 계속
        RET                             ; 1D7E c9
fx0b_next_note:
        INC    L                        ; 1D7F 2c
        DEC    (HL)                     ; 1D80 35       남은 음 수
        JR     Z,fx0b_next_group        ; 1D81 2825     묶음 끝
        BIT    0,(HL)                   ; 1D83 cb46     홀짝에 따라 두 음을 번갈아 내려는 검사
        DEC    L                        ; 1D85 2d
        JR     Z,fx0b_even_note         ; 1D86 2810     ? 원작 버그 후보: 바로 앞의 DEC L이 BIT의 Z를 덮어 이 분기는 일어나지 않는다. 짝수 음의 코드($1D98)는 실행되지 않는다
        LD     (HL),$20                 ; 1D88 3620     홀수: 32틱, 주기 $40
        LD     C,$90                    ; 1D8A 0e90     최대 음량
        CALL   set_volume               ; 1D8C cd0b03   음량을 처음으로
        LD     HL,$0040                 ; 1D8F 214000
        LD     (fx0b_period),HL         ; 1D92 22ac40   주기 기억
        JP     fx0b_continue            ; 1D95 c37d1d
fx0b_even_note:
        LD     (HL),$10                 ; 1D98 3610     (실행되지 않음) 짝수: 16틱, 주기 $80 (한 옥타브 낮은 음)
        LD     C,$90                    ; 1D9A 0e90
        CALL   set_volume               ; 1D9C cd0b03   음량을 처음으로
        LD     HL,$0080                 ; 1D9F 218000
        LD     (fx0b_period),HL         ; 1DA2 22ac40   주기 기억
        JP     fx0b_continue            ; 1DA5 c37d1d
fx0b_next_group:
        INC    L                        ; 1DA8 2c
        DEC    (HL)                     ; 1DA9 35       남은 묶음 수
        LD     A,(HL)                   ; 1DAA 7e
        JR     Z,fx_done4               ; 1DAB 2812     모두 끝
        LD     C,$90                    ; 1DAD 0e90     최대 음량
        CALL   set_volume               ; 1DAF cd0b03   음량을 처음으로
        LD     HL,fx0b_notes            ; 1DB2 21aa40   남은 음 수
        LD     (HL),$08                 ; 1DB5 3608     마지막 묶음이면 음 8개로 하려는 값
        CP     $01                      ; 1DB7 fe01     ? 원작 버그 후보: A는 $1DAF의 set_volume이 $90으로 바꿔 놓아 늘 거짓이다. 마지막 묶음도 음 4개가 된다
        JR     Z,bell_group_start       ; 1DB9 289d     다음 묶음 시작
        LD     (HL),$04                 ; 1DBB 3604     음 4개 (실제로는 모든 묶음)
        JR     bell_group_start         ; 1DBD 1899     다음 묶음 시작
fx_done4:
        LD     A,$FF                    ; 1DBF 3eff     $FF = 끝
        RET                             ; 1DC1 c9

; ---- 명령 $0C 시작: $0B의 슬롯 6 채널
fx0c_start_rtn:
        LD     HL,fx0c_notes            ; 1DC2 21af40   남은 음 수
        LD     (HL),$01                 ; 1DC5 3601     음 1개
        INC    L                        ; 1DC7 2c
        LD     (HL),$05                 ; 1DC8 3605     묶음 5개로 정하지만 읽는 코드가 실행되지 않는다 ($1DF9 참고)
        LD     C,$9A                    ; 1DCA 0e9a     작은 음량으로 시작
        CALL   set_volume               ; 1DCC cd0b03   음량 쓰기
fx0c_group_start:
        LD     HL,$0018                 ; 1DCF 211800   첫 음의 주기 $18
        LD     (fx0c_period),HL         ; 1DD2 22b140   주기 기억
        CALL   set_tone                 ; 1DD5 cdd302   톤 주기 쓰기
        LD     HL,fx0c_time             ; 1DD8 21ae40   음의 남은 시간
        JR     set_note_time            ; 1DDB 1884     32틱으로 정하고 끝

; ---- 명령 $0C 갱신: $0B와 같은 구조.
; ? 원작 버그 후보: 묶음이 끝나면 $0B처럼 다음 묶음(fx0c_next_group, $1E20)으로 가지 않고 곧바로 끝낸다.
; 그래서 둘째 채널은 첫 음만 울리고 멈춘다. $1E20의 코드는 어디에서도 부르지 않는다.
fx0c_update:
        LD     HL,fx0c_time             ; 1DDD 21ae40   음의 남은 시간
        DEC    (HL)                     ; 1DE0 35       한 틱 지남
        LD     A,(HL)                   ; 1DE1 7e
        JR     Z,fx0c_next_note         ; 1DE2 2813
        AND    $03                      ; 1DE4 e603     4틱마다
        JR     NZ,fx0c_continue         ; 1DE6 200d     나머지 틱은 그대로
        LD     BC,$FFFE                 ; 1DE8 01feff   주기 -2
        LD     HL,(fx0c_period)         ; 1DEB 2ab140
        ADD    HL,BC                    ; 1DEE 09
        LD     (fx0c_period),HL         ; 1DEF 22b140   새 주기 기억
        CALL   set_tone                 ; 1DF2 cdd302   톤 주기 쓰기
fx0c_continue:
        XOR    A                        ; 1DF5 af       0 = 계속
        RET                             ; 1DF6 c9
fx0c_next_note:
        INC    L                        ; 1DF7 2c
        DEC    (HL)                     ; 1DF8 35       남은 음 수
        JR     Z,fx_done4               ; 1DF9 28c4     0이면 끝 (fx0c_next_group으로 가야 할 자리로 보임)
        BIT    0,(HL)                   ; 1DFB cb46     두 음을 번갈아
        DEC    L                        ; 1DFD 2d
        JR     Z,fx0c_even_note         ; 1DFE 2810     짝수 음으로 가려는 분기. DEC L이 Z를 덮어 일어나지 않는다($1D86과 같다)
        LD     (HL),$20                 ; 1E00 3620     홀수 음: 32틱, 주기 $20
        LD     C,$90                    ; 1E02 0e90     최대 음량
        CALL   set_volume               ; 1E04 cd0b03   음량을 처음으로
        LD     HL,$0020                 ; 1E07 212000
        LD     (fx0c_period),HL         ; 1E0A 22b140   주기 기억
        JP     fx0c_continue            ; 1E0D c3f51d
fx0c_even_note:
        LD     (HL),$10                 ; 1E10 3610     (실행되지 않음) 짝수 음: 16틱, 주기 $40
        LD     C,$90                    ; 1E12 0e90     최대 음량
        CALL   set_volume               ; 1E14 cd0b03   음량을 처음으로
        LD     HL,$0040                 ; 1E17 214000
        LD     (fx0c_period),HL         ; 1E1A 22b140   주기 기억
        JP     fx0c_continue            ; 1E1D c3f51d

; 실행되지 않는 코드: 명령 $0C의 다음 묶음 처리 ($1DA8과 짝). 참조하는 곳이 없다.
fx0c_next_group:
        INC    L                        ; 1E20 2c
        DEC    (HL)                     ; 1E21 35       남은 묶음 수
        LD     A,(HL)                   ; 1E22 7e
        JR     Z,fx_done4               ; 1E23 289a
        LD     C,$90                    ; 1E25 0e90     최대 음량
        CALL   set_volume               ; 1E27 cd0b03   음량을 처음으로
        LD     HL,fx0c_notes            ; 1E2A 21af40   남은 음 수
        LD     (HL),$08                 ; 1E2D 3608     음 8개
        CP     $01                      ; 1E2F fe01     마지막 묶음인지
        JR     Z,fx0c_group_start       ; 1E31 289c     다음 묶음 시작
        LD     (HL),$04                 ; 1E33 3604     음 4개
        JR     fx0c_group_start         ; 1E35 1898
