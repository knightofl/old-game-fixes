* selftest.asm - $CCDD 부터

* ---- diag_clear_screen: 화면 뒤집기를 DIP 스위치대로 정하고 화면을 빈칸으로 채운다
* 스택 말고는 작업 RAM을 쓰지 않아 자가 진단과 테스트 모드가 함께 쓴다.
diag_clear_screen
        LDA    #$01                     ; CCDD 8601     기본값 1
        LDB    IO_DSW3                  ; CCDF f62403   DSW3 비트 0 = 화면 뒤집기
        ANDB   #$01                     ; CCE2 c401
        BNE    diag_clear_flip          ; CCE4 2602     스위치 비트가 1이면 1을
        EORA   #$01                     ; CCE6 8801     0이면 0을 쓴다
diag_clear_flip
        STA    IO_FLIP                  ; CCE8 b72006   화면 뒤집기 래치
        LDA    #$FC                     ; CCEB 86fc     용도가 알려지지 않은 출력
        STA    IO_2300                  ; CCED b72300
        LDU    #$1010                   ; CCF0 ce1010   빈칸 타일 두 개
        LDX    #VIDEORAM                ; CCF3 8e3c00
diag_clear_tiles
        STU    ,X++                     ; CCF6 ef81     비디오 RAM 전체
        CMPX   #$4000                   ; CCF8 8c4000
        BCS    diag_clear_tiles         ; CCFB 25f9
        STA    IO_WATCHDOG              ; CCFD b72100   워치독 갱신
        LDX    #COLORRAM                ; CD00 8e3800
        LDU    #$C0C0                   ; CD03 cec0c0   색 0, 스프라이트보다 앞이 아님, 뒤집기 비트 6-7은 1
diag_clear_colors
        STU    ,X++                     ; CD06 ef81     색 RAM 전체
        CMPX   #$3C00                   ; CD08 8c3c00
        BCS    diag_clear_colors        ; CD0B 25f9
        STA    IO_WATCHDOG              ; CD0D b72100   워치독 갱신
        RTS                             ; CD10 39

* ---- ram_test: X부터 Y 앞까지의 RAM을 검사한다. 불량이면 캐리 1
* 먼저 $00, $55, $AA, $FF를 차례로 전체에 쓰며 읽어 보고, 다음에 1씩 늘어나는 값을 쓰며 읽어 본다.
ram_test
        CLRA                            ; CD11 4f       첫 무늬 $00
ram_test_pattern
        TFR    X,U                      ; CD12 1f13     구간의 처음부터
        STY    ramtest_end              ; CD14 10bf2fa1 끝 주소 보관
ram_test_fill
        STA    IO_WATCHDOG              ; CD18 b72100   워치독 갱신
        STA    ,U                       ; CD1B a7c4     써 보고
        CMPA   ,U+                      ; CD1D a1c0     바로 읽어 비교
        BNE    ram_test_bad             ; CD1F 261e     다르면 불량
        CMPU   ramtest_end              ; CD21 11b32fa1 구간의 끝까지
        BCS    ram_test_fill            ; CD25 25f1
        ADDA   #$55                     ; CD27 8b55     다음 무늬
        CMPA   #$54                     ; CD29 8154     $FF까지 네 가지를 마쳤는가
        BNE    ram_test_pattern         ; CD2B 26e5
        CLRA                            ; CD2D 4f       1씩 늘어나는 값은 0부터
        TFR    X,U                      ; CD2E 1f13
ram_test_count
        STA    ,U                       ; CD30 a7c4     써 보고
        CMPA   ,U+                      ; CD32 a1c0     바로 읽어 비교
        BNE    ram_test_bad             ; CD34 2609
        INCA                            ; CD36 4c       주소마다 다른 값
        CMPU   ramtest_end              ; CD37 11b32fa1
        BCS    ram_test_count           ; CD3B 25f3
        CLRA                            ; CD3D 4f       캐리 0 = 정상
        RTS                             ; CD3E 39
ram_test_bad
        COMA                            ; CD3F 43       캐리 1 = 불량
        RTS                             ; CD40 39

* ---- stack_ram_bad: 스택으로 쓸 $2FA0-$2FFF가 불량일 때 "RAM CHECK / RAM1 BAD"를 보이고 다시 리셋한다
* 스택을 믿을 수 없어 서브루틴을 부르지 않고 화면 지우기와 출력을 직접 풀어 썼다. RAM이 정상이 될 때까지 되풀이된다.
stack_ram_bad
        LDA    #$01                     ; CD41 8601
        LDB    IO_DSW3                  ; CD43 f62403   DSW3 비트 0 = 화면 뒤집기
        ANDB   #$01                     ; CD46 c401
        BNE    stack_bad_flip           ; CD48 2602     비트가 1이면 1을
        EORA   #$01                     ; CD4A 8801     0이면 0을 쓴다
stack_bad_flip
        STA    IO_FLIP                  ; CD4C b72006   화면 뒤집기 래치
        LDA    #$FC                     ; CD4F 86fc     용도가 알려지지 않은 출력
        STA    IO_2300                  ; CD51 b72300
        LDU    #$1010                   ; CD54 ce1010   빈칸 타일 두 개
        LDX    #VIDEORAM                ; CD57 8e3c00
stack_bad_clear
        STU    ,X++                     ; CD5A ef81     비디오 RAM 전체를 빈칸으로
        CMPX   #$4000                   ; CD5C 8c4000
        BCS    stack_bad_clear          ; CD5F 25f9
        CLRA                            ; CD61 4f
        STA    IO_WATCHDOG              ; CD62 b72100   워치독 갱신
        LDX    #vram_ram_title          ; CD65 8e3d76   제목 줄
        LDU    #tiles_ram_check         ; CD68 cefb5a   "RAM CHECK" (타일 번호 그대로, 0으로 끝남)
        LDB    #$C0                     ; CD6B c6c0     색
stack_bad_title
        LDA    ,U+                      ; CD6D a6c0     0이면 끝
        BEQ    stack_bad_line2          ; CD6F 270b
        STA    ,X                       ; CD71 a784
        STB    >-$400,X                 ; CD73 e789fc00 색 RAM
        LEAX   <$20,X                   ; CD77 308820   다음 글자 자리
        BRA    stack_bad_title          ; CD7A 20f1
stack_bad_line2
        LDX    #vram_ram_line           ; CD7C 8e3d94   결과 줄
        LDU    #tiles_ram1_bad          ; CD7F cefb64   "RAM1 BAD"
stack_bad_result
        LDA    ,U+                      ; CD82 a6c0     0이면
        BEQ    reset                    ; CD84 270b     리셋부터 다시 시작
        STA    ,X                       ; CD86 a784
        STB    >-$400,X                 ; CD88 e789fc00 색 RAM
        LEAX   <$20,X                   ; CD8C 308820   다음 글자 자리
        BRA    stack_bad_result         ; CD8F 20f1

        SETDP  $30
* ---- reset: 전원을 켜거나 리셋했을 때의 시작점. RAM과 ROM을 검사하고 main_start로 간다
* $5FF0-$5FFF에 $55 $AA가 되풀이되면 추가 ROM이 꽂힌 것으로 보고 $4000으로 넘긴다(irq_handler도 같은 식으로 $5000).
* 순서: 스택용 RAM 검사, $2800-$2F9F와 $3000-$3FFF 검사, 결과 표시, 8KB씩 ROM 합 검사, 결과 표시.
* ROM 합이 틀리면 결과를 보여 준 뒤 여기로 돌아와 되풀이하지만, RAM 불량은 표시만 하고 계속 진행한다.
reset   CLRA                            ; CD91 4f
        STA    IO_IRQ_ENABLE            ; CD92 b72007   인터럽트를 끔
        LDX    #$5FF0                   ; CD95 8e5ff0   추가 ROM 자리의 끝 16바이트
ext_rom_check
        LDA    #$55                     ; CD98 8655     $55
        CMPA   ,X+                      ; CD9A a180
        BNE    selftest                 ; CD9C 260e     다르면 추가 ROM이 없음
        LDA    #$AA                     ; CD9E 86aa     $AA
        CMPA   ,X+                      ; CDA0 a180
        BNE    selftest                 ; CDA2 2608     다르면 추가 ROM이 없음
        CMPX   #$6000                   ; CDA4 8c6000   $5FFF까지 모두 맞으면
        BCS    ext_rom_check            ; CDA7 25ef
        JMP    $4000                    ; CDA9 7e4000   추가 ROM의 프로그램으로 넘어감
selftest
        LDX    #$0000                   ; CDAC 8e0000   65536번 반복
selftest_delay
        STA    IO_WATCHDOG              ; CDAF b72100   워치독 갱신
        MUL                             ; CDB2 3d       시간을 보내려는 곱셈 (한 바퀴 35클럭, 모두 약 1.5초)
        MUL                             ; CDB3 3d
        LEAX   <<-1,X                   ; CDB4 301f
        BNE    selftest_delay           ; CDB6 26f7
        LDS    #$3000                   ; CDB8 10ce3000 진단 동안 스택은 $2FFF부터 아래로
        LDA    #$30                     ; CDBC 8630     진단 변수는 $30xx를 직접 페이지로
        TFR    A,DP                     ; CDBE 1f8b
        CLRA                            ; CDC0 4f       첫 무늬 $00
stack_ram_test
        LDX    #ramtest_area            ; CDC1 8e2fa0   스택으로 쓸 96바이트부터 검사
stack_ram_fill
        STA    IO_WATCHDOG              ; CDC4 b72100   워치독 갱신
        STA    ,X                       ; CDC7 a784     써 보고
        CMPA   ,X+                      ; CDC9 a180     바로 읽어 비교
        LBNE   stack_ram_bad            ; CDCB 1026ff72 불량이면 서브루틴 없이 오류를 표시
        CMPX   #diag_vars               ; CDCF 8c3000   $2FFF까지
        BCS    stack_ram_fill           ; CDD2 25f0
        ADDA   #$55                     ; CDD4 8b55     $00, $55, $AA, $FF
        CMPA   #$54                     ; CDD6 8154     네 가지를 마쳤는가
        BNE    stack_ram_test           ; CDD8 26e7
        LDX    #ramtest_area            ; CDDA 8e2fa0   이번에는 주소마다 다른 값
        CLRA                            ; CDDD 4f
stack_ram_count
        STA    ,X                       ; CDDE a784
        CMPA   ,X+                      ; CDE0 a180     바로 읽어 비교
        LBNE   stack_ram_bad            ; CDE2 1026ff5b 불량
        INCA                            ; CDE6 4c       1씩 늘어나는 값
        CMPX   #diag_vars               ; CDE7 8c3000
        BCS    stack_ram_count          ; CDEA 25f2
        LDX    #SPRITERAM               ; CDEC 8e2800   나머지 RAM 앞쪽: $2800부터
        LDY    #ramtest_area            ; CDEF 108e2fa0 $2F9F까지
        JSR    ram_test                 ; CDF3 bdcd11   이제 스택을 쓸 수 있다
        LDB    #$01                     ; CDF6 c601     1 = 불량
        BCS    selftest_ram1            ; CDF8 2501
        CLRB                            ; CDFA 5f       0 = 정상
selftest_ram1
        STB    ram1_bad                 ; CDFB f72fa6   RAM1 결과
        LDX    #$3000                   ; CDFE 8e3000   RAM 뒤쪽: $3000부터
        LDY    #$4000                   ; CE01 108e4000 $3FFF까지 (색 RAM과 비디오 RAM 포함)
        JSR    ram_test                 ; CE05 bdcd11   화면에 검사 무늬가 그대로 보인다
        LDB    #$01                     ; CE08 c601     1 = 불량
        BCS    selftest_ram2            ; CE0A 2501
        CLRB                            ; CE0C 5f       0 = 정상
selftest_ram2
        STB    ram2_bad                 ; CE0D f72fa7   RAM2 결과
        JSR    diag_clear_screen        ; CE10 bdccdd   화면을 비움
        LDX    #SPRITERAM               ; CE13 8e2800   스프라이트 RAM을
        LDU    #$0000                   ; CE16 ce0000   0으로 채움
selftest_clr_spr
        STU    ,X++                     ; CE19 ef81
        CMPX   #draw_list               ; CE1B 8c2890
        BCS    selftest_clr_spr         ; CE1E 25f9
        LDA    #$C0                     ; CE20 86c0     메시지 색
        STA    <diag_color              ; CE22 9760     DP가 $30이므로 출력 루틴이 읽는 색은 여기
        LDB    #$08                     ; CE24 c608     메시지 8: "RAM CHECK / RAM1 OK / RAM2 OK"
        JSR    task_print_msg           ; CE26 bd707f
        LDX    #vram_result1            ; CE29 8e3e34   첫 줄의 "OK" 자리
        LDU    #ram1_bad                ; CE2C ce2fa6   RAM1, RAM2 결과
selftest_ram_show
        LDA    ,U+                      ; CE2F a6c0     불량인가
        BEQ    selftest_ram_next        ; CE31 270d     정상이면 "OK" 그대로
        LDD    #$1211                   ; CE33 cc1211   "B", "A"
        STA    ,X                       ; CE36 a784     "OK" 위에 "BAD"를 덮어쓴다
        STB    <$20,X                   ; CE38 e78820
        LDA    #$14                     ; CE3B 8614     "D"
        STA    <$40,X                   ; CE3D a78840
selftest_ram_next
        LEAX   <<-2,X                   ; CE40 301e     두 칸 아래 = 다음 결과 줄
        CMPX   #vram_result3            ; CE42 8c3e30   두 줄을 다 봤는가
        BHI    selftest_ram_show        ; CE45 22e8
        JSR    diag_delay               ; CE47 bdcf4c   약 1.5초 동안 보여 줌
        CLRA                            ; CE4A 4f
        CLRB                            ; CE4B 5f
        LDX    #SPRITERAM               ; CE4C 8e2800   스프라이트 RAM을 다시 비움
selftest_clr_spr2
        STD    ,X++                     ; CE4F ed81
        CMPX   #draw_list               ; CE51 8c2890
        BCS    selftest_clr_spr2        ; CE54 25f9
        STA    IO_WATCHDOG              ; CE56 b72100   워치독 갱신
        JSR    diag_clear_screen        ; CE59 bdccdd   화면을 비움
        STA    IO_WATCHDOG              ; CE5C b72100
        LDD    #$0010                   ; CE5F cc0010   진단 변수 16바이트를
        LDX    #diag_vars               ; CE62 8e3000
selftest_clr_vars
        STA    ,X+                      ; CE65 a780     0으로
        DECB                            ; CE67 5a
        BNE    selftest_clr_vars        ; CE68 26fb
        LDY    #$8000                   ; CE6A 108e8000 끝 주소: $6000-$7FFF
        JSR    rom_sum                  ; CE6E bdcef4   바이트 합
        STD    >rom6_sum                ; CE71 fd3002   첫 ROM의 합
        LDY    #$6000                   ; CE74 108e6000 끝 주소: $4000-$5FFF
        JSR    rom_sum                  ; CE78 bdcef4
        CMPD   >rom6_sum                ; CE7B 10b33002 ? 두 합이 같으면 같은 ROM이 두 번 보이는 기판으로 여기는 듯
        BNE    selftest_rom             ; CE7F 2603
        INC    >rom_layout              ; CE81 7c3009   다르면 1 = ROM 3개로 나누어 표시
selftest_rom
        LDD    #$8000                   ; CE84 cc8000   첫 구간의 끝은 $8000
        STD    >rom_end                 ; CE87 fd300c
        LDX    #rom1_bad                ; CE8A 8e3004   구간별 결과
        LDU    #rom_sums                ; CE8D cefb6d   구간별 올바른 합
selftest_rom_loop
        LDY    >rom_end                 ; CE90 10be300c 이번 구간의 끝 주소
        PSHS   X                        ; CE94 3410
        JSR    rom_sum                  ; CE96 bdcef4   8KB의 바이트 합
        PULS   X                        ; CE99 3510
        CMPD   ,U++                     ; CE9B 10a3c1   올바른 값과 비교
        BEQ    selftest_rom_next        ; CE9E 2705
        INC    >rom_bad_count           ; CEA0 7c300a   틀린 구간 수
        INC    ,X                       ; CEA3 6c84     이 구간은 불량
selftest_rom_next
        LDD    >rom_end                 ; CEA5 fc300c
        ADDD   #$2000                   ; CEA8 c32000   다음 8KB
        STD    >rom_end                 ; CEAB fd300c
        LEAX   <<1,X                    ; CEAE 3001     다음 결과 자리
        CMPX   #rom_layout              ; CEB0 8c3009   다섯 구간 (마지막 끝 주소는 $10000 = 0)
        BCS    selftest_rom_loop        ; CEB3 25db
        TST    >rom_layout              ; CEB5 7d3009   표시 방식
        BEQ    selftest_rom5            ; CEB8 2759     ROM 5개짜리 화면으로
        LDA    #$C0                     ; CEBA 86c0     메시지 색
        STA    <diag_color              ; CEBC 9760
        LDB    #$0C                     ; CEBE c60c     메시지 12: "ROM CHECK / 11C / 12A / 12D"
        JSR    task_print_msg           ; CEC0 bd707f
        LDA    >rom1_bad                ; CEC3 b63004   11C = $6000-$7FFF
        BEQ    selftest_rom_12a         ; CEC6 2705
        LDX    #vram_result1            ; CEC8 8e3e34
        BSR    put_bad                  ; CECB 8d38     "BAD"
selftest_rom_12a
        LDA    >rom2_bad                ; CECD b63005   12A = $8000-$BFFF
        ORA    >rom3_bad                ; CED0 ba3006   두 구간 가운데 하나라도 틀리면
        BEQ    selftest_rom_12d         ; CED3 2705
        LDX    #vram_result2            ; CED5 8e3e32
        BSR    put_bad                  ; CED8 8d2b     "BAD"
selftest_rom_12d
        LDA    >rom4_bad                ; CEDA b63007   12D = $C000-$FFFF
        ORA    >rom5_bad                ; CEDD ba3008   두 구간 가운데 하나라도 틀리면
        BEQ    selftest_rom_end3        ; CEE0 2705
        LDX    #vram_result3            ; CEE2 8e3e30
        BSR    put_bad                  ; CEE5 8d1e     "BAD"
selftest_rom_end3
        JSR    diag_delay               ; CEE7 bdcf4c   약 1.5초 동안 보여 줌
        LDA    >rom_bad_count           ; CEEA b6300a   틀린 구간이 있으면
        LBNE   reset                    ; CEED 1026fea0 리셋부터 되풀이
        JMP    selftest_done            ; CEF1 7ecf39   모두 맞으면 게임으로

* ---- rom_sum: Y 바로 앞의 8KB를 더한 16비트 합을 D로 돌려준다 (뒤에서 앞으로)
rom_sum LDX    #$2000                   ; CEF4 8e2000   8KB
        CLRA                            ; CEF7 4f       합은 0부터
        CLRB                            ; CEF8 5f
rom_sum_loop
        STA    IO_WATCHDOG              ; CEF9 b72100   워치독 갱신
        ADDB   ,-Y                      ; CEFC eba2     한 바이트 더하고
        ADCA   #$00                     ; CEFE 8900     올림은 상위 바이트로
        LEAX   <<-1,X                   ; CF00 301f
        BNE    rom_sum_loop             ; CF02 26f5
        RTS                             ; CF04 39

* ---- put_bad: X 위치의 "OK" 위에 "BAD"를 덮어쓴다
put_bad LDD    #$1211                   ; CF05 cc1211   "B", "A"
        STA    ,X                       ; CF08 a784
        STB    <$20,X                   ; CF0A e78820
        LDA    #$14                     ; CF0D 8614     "D"
        STA    <$40,X                   ; CF0F a78840
        RTS                             ; CF12 39
selftest_rom5
        LDA    #$C0                     ; CF13 86c0     메시지 색
        STA    <diag_color              ; CF15 9760
        LDB    #$09                     ; CF17 c609     메시지 9: "ROM CHECK / 11C / 11D / 12A / 12C / 12D"
        JSR    task_print_msg           ; CF19 bd707f
        LDX    #vram_result1            ; CF1C 8e3e34   첫 줄의 "OK" 자리
        LDU    #rom1_bad                ; CF1F ce3004   다섯 구간의 결과
selftest_rom5_loop
        LDA    ,U+                      ; CF22 a6c0     불량인가
        BEQ    selftest_rom5_next       ; CF24 2703
        JSR    put_bad                  ; CF26 bdcf05   "BAD"
selftest_rom5_next
        LEAX   <<-2,X                   ; CF29 301e     다음 결과 줄
        CMPX   #$3E2A                   ; CF2B 8c3e2a   다섯 줄
        BNE    selftest_rom5_loop       ; CF2E 26f2
        BSR    diag_delay               ; CF30 8d1a     약 1.5초 동안 보여 줌
        LDA    >rom_bad_count           ; CF32 b6300a   틀린 구간이 있으면
        LBNE   reset                    ; CF35 1026fe58 리셋부터 되풀이
selftest_done
        LDA    IO_SYSTEM                ; CF39 b62400
        COMA                            ; CF3C 43       1 = 눌림으로 뒤집음
        ANDA   #$18                     ; CF3D 8418     START1과 START2
        CLRB                            ; CF3F 5f       0 = 보통 시작
        CMPA   #$18                     ; CF40 8118     둘 다 누르고 있으면
        BNE    selftest_boot            ; CF42 2602
        LDB    #$03                     ; CF44 c603     3 = 테스트 모드
selftest_boot
        STB    boot_mode                ; CF46 f737ff   main_start가 main_state에 옮긴다
        JMP    main_start               ; CF49 7e6000   게임 초기화로

* ---- diag_delay: 진단 결과를 보여 주는 동안 약 1.5초 기다린다 (X, D가 바뀜)
diag_delay
        LDX    #$0000                   ; CF4C 8e0000   65536번 반복
diag_delay_loop
        STA    IO_WATCHDOG              ; CF4F b72100   워치독 갱신
        MUL                             ; CF52 3d       시간을 보내려는 곱셈
        MUL                             ; CF53 3d
        LEAX   <<-1,X                   ; CF54 301f
        BNE    diag_delay_loop          ; CF56 26f7
        RTS                             ; CF58 39
