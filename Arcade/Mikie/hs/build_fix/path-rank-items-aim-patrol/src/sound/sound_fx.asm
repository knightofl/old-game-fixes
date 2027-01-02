; sound_fx.asm - $1B1D 부터

; ---- 명령 $0D 시작 (짝 $0E): 최대 음량에서 시작해 톤 주기를 짧게 조이며 사라지는 효과음.
; 변수 3바이트: 이번 단계의 시작 주기, 현재 주기, 음량.
fx0d_start_rtn:
        LD     HL,fx0d_start            ; 1B1D 218940   변수 자리
sweep_init_c0:
        LD     (HL),$C0                 ; 1B20 36c0     다음 단계의 기준 주기 $C0
sweep_init:
        INC    L                        ; 1B22 2c       현재 주기 자리
        LD     (HL),$00                 ; 1B23 3600     첫 갱신에서 $FF가 된다
        INC    L                        ; 1B25 2c       음량 자리
        LD     C,$90                    ; 1B26 0e90     최대 음량
        LD     (HL),C                   ; 1B28 71       음량 기억
        CALL   set_volume               ; 1B29 cd1803   소리 시작
        LD     HL,$0200                 ; 1B2C 210002   첫 음은 낮은 음 (주기 $200)
        RST    $28                      ; 1B2F ef       톤 주기 쓰고 A = 0
        RET                             ; 1B30 c9

; ---- 명령 $0D 갱신: 현재 주기를 매 틱 1씩 줄이고 64틱마다 칩에 쓴다. $80이 되면 다음 단계로 넘어간다.
fx0d_update:
        LD     HL,fx0d_period           ; 1B31 218a40   현재 주기
sweep64_step:
        DEC    (HL)                     ; 1B34 35       매 틱 1씩 감소
        LD     A,(HL)                   ; 1B35 7e
        CP     $80                      ; 1B36 fe80     $80까지 내려왔는지
        JR     Z,sweep64_next           ; 1B38 280b     단계 끝
        LD     L,A                      ; 1B3A 6f
        AND    $3F                      ; 1B3B e63f     64의 배수일 때만 소리를 바꾼다
        JR     Z,sweep_set_tone         ; 1B3D 2802     64틱마다 한 번
fx_continue:
        XOR    A                        ; 1B3F af       0 = 계속
        RET                             ; 1B40 c9
sweep_set_tone:
        LD     H,$00                    ; 1B41 2600     주기 = 현재 값
        RST    $28                      ; 1B43 ef
        RET                             ; 1B44 c9
sweep64_next:
        DEC    L                        ; 1B45 2d       다음 단계의 시작 주기
        LD     A,(HL)                   ; 1B46 7e       이번 단계가 시작된 주기
        SUB    $08                      ; 1B47 d608     8씩 짧아진다
sweep_next:
        LD     (HL),A                   ; 1B49 77       새 시작 주기
        INC    L                        ; 1B4A 2c
        LD     (HL),A                   ; 1B4B 77       현재 주기도 같이
        INC    L                        ; 1B4C 2c
        INC    (HL)                     ; 1B4D 34       음량 한 단계 작게
        LD     A,(HL)                   ; 1B4E 7e       새 음량
        CP     $98                      ; 1B4F fe98     8단계면 끝
        JR     Z,fx_done                ; 1B51 2803
        LD     C,(HL)                   ; 1B53 4e
        RST    $30                      ; 1B54 f7       음량 쓰고 A = 0
        RET                             ; 1B55 c9
fx_done:LD     A,$FF                    ; 1B56 3eff     $FF = 끝, 슬롯을 비운다
        RET                             ; 1B58 c9

; ---- 명령 $0E 시작: $0D와 같은 소리를 슬롯 6(다른 칩)에서 낸다. 칩 클럭이 절반이라 한 옥타브 낮다.
fx0e_start_rtn:
        LD     HL,fx0e_start            ; 1B59 218e40   변수 자리
        JP     sweep_init_c0            ; 1B5C c3201b

; ---- 명령 $0E 갱신: $0D와 같은 처리를 슬롯 6 변수로
fx0e_update:
        LD     HL,fx0e_period           ; 1B5F 218f40   현재 주기
        JP     sweep64_step             ; 1B62 c3341b

; ---- 명령 $0F 시작 (짝 $10): $0D와 같은 방식이나 기준 주기 $E0에서 시작해 더 자주 바뀐다.
fx0f_start_rtn:
        LD     HL,fx0f_start            ; 1B65 219340   변수 자리
sweep_init_e0:
        LD     (HL),$E0                 ; 1B68 36e0     첫 단계의 기준 주기 $E0
        JR     sweep_init               ; 1B6A 18b6

; ---- 명령 $0F 갱신: 32틱마다 칩에 쓰고, 단계마다 시작 주기를 10씩 줄인다.
fx0f_update:
        LD     HL,fx0f_period           ; 1B6C 219440   현재 주기
sweep32_step:
        DEC    (HL)                     ; 1B6F 35       매 틱 1씩 감소
        LD     A,(HL)                   ; 1B70 7e
        CP     $80                      ; 1B71 fe80     $80까지 내려왔는지
        JR     Z,sweep32_next           ; 1B73 2809     단계 끝
        LD     L,A                      ; 1B75 6f
        AND    $1F                      ; 1B76 e61f     32의 배수일 때만
        JR     NZ,fx_continue           ; 1B78 20c5     32틱마다 한 번
        LD     H,$00                    ; 1B7A 2600
        RST    $28                      ; 1B7C ef       톤 주기 쓰고 A = 0
        RET                             ; 1B7D c9
sweep32_next:
        DEC    L                        ; 1B7E 2d
        LD     A,(HL)                   ; 1B7F 7e       이번 단계가 시작된 주기
        SUB    $0A                      ; 1B80 d60a     10씩 짧아진다
        JR     sweep_next               ; 1B82 18c5

; ---- 명령 $10 시작: $0F의 슬롯 6 채널
fx10_start_rtn:
        LD     HL,fx10_start            ; 1B84 219840   변수 자리
        JP     sweep_init_e0            ; 1B87 c3681b

; ---- 명령 $10 갱신: $0F와 같은 처리를 슬롯 6 변수로
fx10_update:
        LD     HL,fx10_period           ; 1B8A 219940   현재 주기
        JP     sweep32_step             ; 1B8D c36f1b

; ---- 명령 $11 시작 (짝 $12): 높은 음에서 뚝뚝 떨어지는 소리를 음량을 줄여 가며 7번 되풀이한다 (mikie는 5번).
fx11_start_rtn:
        LD     HL,$0020                 ; 1B90 212000   첫 주기 $20
        LD     (fx11_period),HL         ; 1B93 229d40   주기 기억
        CALL   set_tone                 ; 1B96 cde002   톤 주기 쓰기
        LD     HL,fx11_count            ; 1B99 219b40   카운터부터 초기화
drop_init:
        LD     (HL),$00                 ; 1B9C 3600     카운터 0
        INC    L                        ; 1B9E 2c
        LD     C,$90                    ; 1B9F 0e90     최대 음량
        LD     (HL),C                   ; 1BA1 71       음량 기억
        RST    $30                      ; 1BA2 f7       소리 시작, A = 0
fx_continue2:
        XOR    A                        ; 1BA3 af       0 = 계속
        RET                             ; 1BA4 c9

; ---- 명령 $11 갱신: 32틱마다 주기에 카운터 값($20, $40, $60)을 더해 점점 크게 떨어뜨린다. 97틱에 한 번 되풀이.
fx11_update:
        LD     HL,fx11_count            ; 1BA5 219b40   카운터
drop_step:
        INC    (HL)                     ; 1BA8 34       한 틱 지남
        LD     A,(HL)                   ; 1BA9 7e
        CP     $61                      ; 1BAA fe61     한 번 끝?
        JR     Z,drop_again             ; 1BAC 2817
        LD     C,A                      ; 1BAE 4f       더할 값
        AND    $1F                      ; 1BAF e61f     32틱마다
        JR     NZ,fx_continue2          ; 1BB1 20f0     그 밖의 틱은 그대로
        LD     B,$00                    ; 1BB3 0600     BC = 더할 값
        INC    HL                       ; 1BB5 23       HL = 주기 변수
        INC    HL                       ; 1BB6 23
        EX     DE,HL                    ; 1BB7 eb
        LD     A,(DE)                   ; 1BB8 1a       HL = 현재 주기
        LD     L,A                      ; 1BB9 6f
        INC    DE                       ; 1BBA 13
        LD     A,(DE)                   ; 1BBB 1a       주기 상위 바이트
        LD     H,A                      ; 1BBC 67
        ADD    HL,BC                    ; 1BBD 09       새 주기 = 현재 주기 + 카운터 값
        EX     DE,HL                    ; 1BBE eb       HL = 변수의 상위 바이트, DE = 새 주기
        LD     (HL),D                   ; 1BBF 72       상위 바이트 저장
        DEC    HL                       ; 1BC0 2b
        LD     (HL),E                   ; 1BC1 73       하위 바이트 저장
        EX     DE,HL                    ; 1BC2 eb
        RST    $28                      ; 1BC3 ef       칩에 쓰고 A = 0
        RET                             ; 1BC4 c9
drop_again:
        LD     (HL),$00                 ; 1BC5 3600     카운터 다시 0
        INC    L                        ; 1BC7 2c
        INC    (HL)                     ; 1BC8 34       음량 한 단계 작게
        LD     A,(HL)                   ; 1BC9 7e
        CP     $97                      ; 1BCA fe97     7번 했으면 끝 (mikie는 $95 = 5번)
        JR     Z,fx_done3               ; 1BCC 2811     다섯 번 끝
        LD     C,A                      ; 1BCE 4f
        EX     DE,HL                    ; 1BCF eb
        CALL   set_volume               ; 1BD0 cd1803   새 음량 쓰기 (HL은 DE에 잠시 보관)
        EX     DE,HL                    ; 1BD3 eb
        INC    HL                       ; 1BD4 23
        LD     (HL),$20                 ; 1BD5 3620     주기를 $20으로 되돌림
        INC    HL                       ; 1BD7 23
        LD     (HL),$00                 ; 1BD8 3600     주기 상위 바이트 0
        LD     HL,$0020                 ; 1BDA 212000
        RST    $28                      ; 1BDD ef       톤 주기 쓰고 A = 0
        RET                             ; 1BDE c9
fx_done3:
        LD     A,$FF                    ; 1BDF 3eff     $FF = 끝
        RET                             ; 1BE1 c9

; ---- 명령 $12 시작: $11의 슬롯 6 채널
fx12_start_rtn:
        LD     HL,$0020                 ; 1BE2 212000   첫 주기 $20
        LD     (fx12_period),HL         ; 1BE5 22a140   주기 기억
        CALL   set_tone                 ; 1BE8 cde002   톤 주기 쓰기
        LD     HL,fx12_count            ; 1BEB 219f40   카운터부터 초기화
        JP     drop_init                ; 1BEE c39c1b

; ---- 명령 $12 갱신: $11과 같은 처리를 슬롯 6 변수로
fx12_update:
        LD     HL,fx12_count            ; 1BF1 219f40   카운터
        JP     drop_step                ; 1BF4 c3a81b

; ---- 명령 $0C 시작: 자리만 채우는 루틴. $0C는 짝수라 cmd_pair가 받지 않으므로 실행되지 않는다.
none0c_start:
        XOR    A                        ; 1BF7 af       0 = 진행
        RET                             ; 1BF8 c9

; ---- 명령 $0C 갱신: 곧바로 끝 (실행되지 않음)
none0c_update:
        LD     A,$FF                    ; 1BF9 3eff     $FF = 끝
        RET                             ; 1BFB c9

; ---- 명령 $20 시작: 소리를 내지 않는다. slot_start가 슬롯을 진행 중으로 표시한다.
silence_start:
        XOR    A                        ; 1BFC af       0 = 진행
        RET                             ; 1BFD c9

; ---- 명령 $20 갱신: 다음 틱에 바로 끝내 슬롯을 비운다.
silence_update:
        LD     A,$FF                    ; 1BFE 3eff     $FF = 끝
        RET                             ; 1C00 c9
