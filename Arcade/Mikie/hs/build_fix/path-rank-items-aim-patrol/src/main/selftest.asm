* selftest.asm - $CB8B 부터

* ---- diag_clear_screen: 화면 뒤집기를 DIP 스위치대로 정하고 화면을 빈칸으로 채운다
* 스택 말고는 작업 RAM을 쓰지 않아 자가 진단과 테스트 모드가 함께 쓴다.
diag_clear_screen
        LDA    #$01                     ; CB8B 8601     기본값 1
        LDB    IO_DSW3                  ; CB8D f62403   DSW3 비트 0 = 화면 뒤집기
        ANDB   #$01                     ; CB90 c401
        BNE    diag_clear_flip          ; CB92 2602     스위치 비트가 1이면 1을
        EORA   #$01                     ; CB94 8801     0이면 0을 쓴다
diag_clear_flip
        STA    IO_FLIP                  ; CB96 b72006   화면 뒤집기 래치
        LDA    #$FC                     ; CB99 86fc     용도가 알려지지 않은 출력
        STA    IO_2300                  ; CB9B b72300
        LDU    #$1010                   ; CB9E ce1010   빈칸 타일 두 개
        LDX    #VIDEORAM                ; CBA1 8e3c00
diag_clear_tiles
        STU    ,X++                     ; CBA4 ef81     비디오 RAM 전체
        CMPX   #$4000                   ; CBA6 8c4000
        BCS    diag_clear_tiles         ; CBA9 25f9
        STA    IO_WATCHDOG              ; CBAB b72100   워치독 갱신
        LDX    #COLORRAM                ; CBAE 8e3800
        LDU    #$C0C0                   ; CBB1 cec0c0   색 0, 스프라이트보다 앞이 아님, 뒤집기 비트 6-7은 1
diag_clear_colors
        STU    ,X++                     ; CBB4 ef81     색 RAM 전체
        CMPX   #$3C00                   ; CBB6 8c3c00
        BCS    diag_clear_colors        ; CBB9 25f9
        STA    IO_WATCHDOG              ; CBBB b72100   워치독 갱신
        RTS                             ; CBBE 39

* ---- ram_test: X부터 Y 앞까지의 RAM을 검사한다. 불량이면 캐리 1
* 먼저 $00, $55, $AA, $FF를 차례로 전체에 쓰며 읽어 보고, 다음에 1씩 늘어나는 값을 쓰며 읽어 본다.
ram_test
        CLRA                            ; CBBF 4f       첫 무늬 $00
ram_test_pattern
        TFR    X,U                      ; CBC0 1f13     구간의 처음부터
        STY    ramtest_end              ; CBC2 10bf2fa1 끝 주소 보관
ram_test_fill
        STA    IO_WATCHDOG              ; CBC6 b72100   워치독 갱신
        STA    ,U                       ; CBC9 a7c4     써 보고
        CMPA   ,U+                      ; CBCB a1c0     바로 읽어 비교
        BNE    ram_test_bad             ; CBCD 261e     다르면 불량
        CMPU   ramtest_end              ; CBCF 11b32fa1 구간의 끝까지
        BCS    ram_test_fill            ; CBD3 25f1
        ADDA   #$55                     ; CBD5 8b55     다음 무늬
        CMPA   #$54                     ; CBD7 8154     $FF까지 네 가지를 마쳤는가
        BNE    ram_test_pattern         ; CBD9 26e5
        CLRA                            ; CBDB 4f       1씩 늘어나는 값은 0부터
        TFR    X,U                      ; CBDC 1f13
ram_test_count
        STA    ,U                       ; CBDE a7c4     써 보고
        CMPA   ,U+                      ; CBE0 a1c0     바로 읽어 비교
        BNE    ram_test_bad             ; CBE2 2609
        INCA                            ; CBE4 4c       주소마다 다른 값
        CMPU   ramtest_end              ; CBE5 11b32fa1
        BCS    ram_test_count           ; CBE9 25f3
        CLRA                            ; CBEB 4f       캐리 0 = 정상
        RTS                             ; CBEC 39
ram_test_bad
        COMA                            ; CBED 43       캐리 1 = 불량
        RTS                             ; CBEE 39

* ---- stack_ram_bad: 스택으로 쓸 $2FA0-$2FFF가 불량일 때 "RAM CHECK / RAM1 BAD"를 보이고 다시 리셋한다
* 스택을 믿을 수 없어 서브루틴을 부르지 않고 화면 지우기와 출력을 직접 풀어 썼다. RAM이 정상이 될 때까지 되풀이된다.
stack_ram_bad
        LDA    #$01                     ; CBEF 8601
        LDB    IO_DSW3                  ; CBF1 f62403   DSW3 비트 0 = 화면 뒤집기
        ANDB   #$01                     ; CBF4 c401
        BNE    stack_bad_flip           ; CBF6 2602     비트가 1이면 1을
        EORA   #$01                     ; CBF8 8801     0이면 0을 쓴다
stack_bad_flip
        STA    IO_FLIP                  ; CBFA b72006   화면 뒤집기 래치
        LDA    #$FC                     ; CBFD 86fc     용도가 알려지지 않은 출력
        STA    IO_2300                  ; CBFF b72300
        LDU    #$1010                   ; CC02 ce1010   빈칸 타일 두 개
        LDX    #VIDEORAM                ; CC05 8e3c00
stack_bad_clear
        STU    ,X++                     ; CC08 ef81     비디오 RAM 전체를 빈칸으로
        CMPX   #$4000                   ; CC0A 8c4000
        BCS    stack_bad_clear          ; CC0D 25f9
        CLRA                            ; CC0F 4f
        STA    IO_WATCHDOG              ; CC10 b72100   워치독 갱신
        LDX    #vram_ram_title          ; CC13 8e3d76   제목 줄
        LDU    #tiles_ram_check         ; CC16 cef990   "RAM CHECK" (타일 번호 그대로, 0으로 끝남)
        LDB    #$C0                     ; CC19 c6c0     색
stack_bad_title
        LDA    ,U+                      ; CC1B a6c0     0이면 끝
        BEQ    stack_bad_line2          ; CC1D 270b
        STA    ,X                       ; CC1F a784
        STB    >-$400,X                 ; CC21 e789fc00 색 RAM
        LEAX   <$20,X                   ; CC25 308820   다음 글자 자리
        BRA    stack_bad_title          ; CC28 20f1
stack_bad_line2
        LDX    #vram_ram_line           ; CC2A 8e3d94   결과 줄
        LDU    #tiles_ram1_bad          ; CC2D cef99a   "RAM1 BAD"
stack_bad_result
        LDA    ,U+                      ; CC30 a6c0     0이면
        BEQ    reset                    ; CC32 270b     리셋부터 다시 시작
        STA    ,X                       ; CC34 a784
        STB    >-$400,X                 ; CC36 e789fc00 색 RAM
        LEAX   <$20,X                   ; CC3A 308820   다음 글자 자리
        BRA    stack_bad_result         ; CC3D 20f1

        SETDP  $30
* ---- reset: 전원을 켜거나 리셋했을 때의 시작점. RAM과 ROM을 검사하고 main_start로 간다
* $5FF0-$5FFF에 $55 $AA가 되풀이되면 추가 ROM이 꽂힌 것으로 보고 $4000으로 넘긴다(irq_handler도 같은 식으로 $5000).
* 순서: 스택용 RAM 검사, $2800-$2F9F와 $3000-$3FFF 검사, 결과 표시, 8KB씩 ROM 합 검사, 결과 표시.
* ROM 합이 틀리면 결과를 보여 준 뒤 여기로 돌아와 되풀이하지만, RAM 불량은 표시만 하고 계속 진행한다.
reset   CLRA                            ; CC3F 4f
        STA    IO_IRQ_ENABLE            ; CC40 b72007   인터럽트를 끔
        LDX    #$5FF0                   ; CC43 8e5ff0   추가 ROM 자리의 끝 16바이트
ext_rom_check
        LDA    #$55                     ; CC46 8655     $55
        CMPA   ,X+                      ; CC48 a180
        BNE    selftest                 ; CC4A 260e     다르면 추가 ROM이 없음
        LDA    #$AA                     ; CC4C 86aa     $AA
        CMPA   ,X+                      ; CC4E a180
        BNE    selftest                 ; CC50 2608     다르면 추가 ROM이 없음
        CMPX   #$6000                   ; CC52 8c6000   $5FFF까지 모두 맞으면
        BCS    ext_rom_check            ; CC55 25ef
        JMP    $4000                    ; CC57 7e4000   추가 ROM의 프로그램으로 넘어감
selftest
        LDX    #$0000                   ; CC5A 8e0000   65536번 반복
selftest_delay
        STA    IO_WATCHDOG              ; CC5D b72100   워치독 갱신
        MUL                             ; CC60 3d       시간을 보내려는 곱셈 (한 바퀴 35클럭, 모두 약 1.5초)
        MUL                             ; CC61 3d
        LEAX   <<-1,X                   ; CC62 301f
        BNE    selftest_delay           ; CC64 26f7
        LDS    #$3000                   ; CC66 10ce3000 진단 동안 스택은 $2FFF부터 아래로
        LDA    #$30                     ; CC6A 8630     진단 변수는 $30xx를 직접 페이지로
        TFR    A,DP                     ; CC6C 1f8b
        CLRA                            ; CC6E 4f       첫 무늬 $00
stack_ram_test
        LDX    #ramtest_area            ; CC6F 8e2fa0   스택으로 쓸 96바이트부터 검사
stack_ram_fill
        STA    IO_WATCHDOG              ; CC72 b72100   워치독 갱신
        STA    ,X                       ; CC75 a784     써 보고
        CMPA   ,X+                      ; CC77 a180     바로 읽어 비교
        LBNE   stack_ram_bad            ; CC79 1026ff72 불량이면 서브루틴 없이 오류를 표시
        CMPX   #diag_vars               ; CC7D 8c3000   $2FFF까지
        BCS    stack_ram_fill           ; CC80 25f0
        ADDA   #$55                     ; CC82 8b55     $00, $55, $AA, $FF
        CMPA   #$54                     ; CC84 8154     네 가지를 마쳤는가
        BNE    stack_ram_test           ; CC86 26e7
        LDX    #ramtest_area            ; CC88 8e2fa0   이번에는 주소마다 다른 값
        CLRA                            ; CC8B 4f
stack_ram_count
        STA    ,X                       ; CC8C a784
        CMPA   ,X+                      ; CC8E a180     바로 읽어 비교
        LBNE   stack_ram_bad            ; CC90 1026ff5b 불량
        INCA                            ; CC94 4c       1씩 늘어나는 값
        CMPX   #diag_vars               ; CC95 8c3000
        BCS    stack_ram_count          ; CC98 25f2
        LDX    #SPRITERAM               ; CC9A 8e2800   나머지 RAM 앞쪽: $2800부터
        LDY    #ramtest_area            ; CC9D 108e2fa0 $2F9F까지
        JSR    ram_test                 ; CCA1 bdcbbf   이제 스택을 쓸 수 있다
        LDB    #$01                     ; CCA4 c601     1 = 불량
        BCS    selftest_ram1            ; CCA6 2501
        CLRB                            ; CCA8 5f       0 = 정상
selftest_ram1
        STB    ram1_bad                 ; CCA9 f72fa6   RAM1 결과
        LDX    #$3000                   ; CCAC 8e3000   RAM 뒤쪽: $3000부터
        LDY    #$4000                   ; CCAF 108e4000 $3FFF까지 (색 RAM과 비디오 RAM 포함)
        JSR    ram_test                 ; CCB3 bdcbbf   화면에 검사 무늬가 그대로 보인다
        LDB    #$01                     ; CCB6 c601     1 = 불량
        BCS    selftest_ram2            ; CCB8 2501
        CLRB                            ; CCBA 5f       0 = 정상
selftest_ram2
        STB    ram2_bad                 ; CCBB f72fa7   RAM2 결과
        JSR    diag_clear_screen        ; CCBE bdcb8b   화면을 비움
        LDX    #SPRITERAM               ; CCC1 8e2800   스프라이트 RAM을
        LDU    #$0000                   ; CCC4 ce0000   0으로 채움
selftest_clr_spr
        STU    ,X++                     ; CCC7 ef81
        CMPX   #draw_list               ; CCC9 8c2890
        BCS    selftest_clr_spr         ; CCCC 25f9
        LDA    #$C0                     ; CCCE 86c0     메시지 색
        STA    <diag_color              ; CCD0 9760     DP가 $30이므로 출력 루틴이 읽는 색은 여기
        LDB    #$08                     ; CCD2 c608     메시지 8: "RAM CHECK / RAM1 OK / RAM2 OK"
        JSR    task_print_msg           ; CCD4 bd706a
        LDX    #vram_result1            ; CCD7 8e3e34   첫 줄의 "OK" 자리
        LDU    #ram1_bad                ; CCDA ce2fa6   RAM1, RAM2 결과
selftest_ram_show
        LDA    ,U+                      ; CCDD a6c0     불량인가
        BEQ    selftest_ram_next        ; CCDF 270d     정상이면 "OK" 그대로
        LDD    #$1211                   ; CCE1 cc1211   "B", "A"
        STA    ,X                       ; CCE4 a784     "OK" 위에 "BAD"를 덮어쓴다
        STB    <$20,X                   ; CCE6 e78820
        LDA    #$14                     ; CCE9 8614     "D"
        STA    <$40,X                   ; CCEB a78840
selftest_ram_next
        LEAX   <<-2,X                   ; CCEE 301e     두 칸 아래 = 다음 결과 줄
        CMPX   #vram_result3            ; CCF0 8c3e30   두 줄을 다 봤는가
        BHI    selftest_ram_show        ; CCF3 22e8
        JSR    diag_delay               ; CCF5 bdcdfa   약 1.5초 동안 보여 줌
        CLRA                            ; CCF8 4f
        CLRB                            ; CCF9 5f
        LDX    #SPRITERAM               ; CCFA 8e2800   스프라이트 RAM을 다시 비움
selftest_clr_spr2
        STD    ,X++                     ; CCFD ed81
        CMPX   #draw_list               ; CCFF 8c2890
        BCS    selftest_clr_spr2        ; CD02 25f9
        STA    IO_WATCHDOG              ; CD04 b72100   워치독 갱신
        JSR    diag_clear_screen        ; CD07 bdcb8b   화면을 비움
        STA    IO_WATCHDOG              ; CD0A b72100
        LDD    #$0010                   ; CD0D cc0010   진단 변수 16바이트를
        LDX    #diag_vars               ; CD10 8e3000
selftest_clr_vars
        STA    ,X+                      ; CD13 a780     0으로
        DECB                            ; CD15 5a
        BNE    selftest_clr_vars        ; CD16 26fb
        LDY    #$8000                   ; CD18 108e8000 끝 주소: $6000-$7FFF
        JSR    rom_sum                  ; CD1C bdcda2   바이트 합
        STD    >rom6_sum                ; CD1F fd3002   첫 ROM의 합
        LDY    #$6000                   ; CD22 108e6000 끝 주소: $4000-$5FFF
        JSR    rom_sum                  ; CD26 bdcda2
        CMPD   >rom6_sum                ; CD29 10b33002 ? 두 합이 같으면 같은 ROM이 두 번 보이는 기판으로 여기는 듯
        BNE    selftest_rom             ; CD2D 2603
        INC    >rom_layout              ; CD2F 7c3009   다르면 1 = ROM 3개로 나누어 표시
selftest_rom
        LDD    #$8000                   ; CD32 cc8000   첫 구간의 끝은 $8000
        STD    >rom_end                 ; CD35 fd300c
        LDX    #rom1_bad                ; CD38 8e3004   구간별 결과
        LDU    #rom_sums                ; CD3B cef9a3   구간별 올바른 합
selftest_rom_loop
        LDY    >rom_end                 ; CD3E 10be300c 이번 구간의 끝 주소
        PSHS   X                        ; CD42 3410
        JSR    rom_sum                  ; CD44 bdcda2   8KB의 바이트 합
        PULS   X                        ; CD47 3510
        CMPD   ,U++                     ; CD49 10a3c1   올바른 값과 비교
        BEQ    selftest_rom_next        ; CD4C 2705
        INC    >rom_bad_count           ; CD4E 7c300a   틀린 구간 수
        INC    ,X                       ; CD51 6c84     이 구간은 불량
selftest_rom_next
        LDD    >rom_end                 ; CD53 fc300c
        ADDD   #$2000                   ; CD56 c32000   다음 8KB
        STD    >rom_end                 ; CD59 fd300c
        LEAX   <<1,X                    ; CD5C 3001     다음 결과 자리
        CMPX   #rom_layout              ; CD5E 8c3009   다섯 구간 (마지막 끝 주소는 $10000 = 0)
        BCS    selftest_rom_loop        ; CD61 25db
        TST    >rom_layout              ; CD63 7d3009   표시 방식
        BEQ    selftest_rom5            ; CD66 2759     ROM 5개짜리 화면으로
        LDA    #$C0                     ; CD68 86c0     메시지 색
        STA    <diag_color              ; CD6A 9760
        LDB    #$0C                     ; CD6C c60c     메시지 12: "ROM CHECK / 11C / 12A / 12D"
        JSR    task_print_msg           ; CD6E bd706a
        LDA    >rom1_bad                ; CD71 b63004   11C = $6000-$7FFF
        BEQ    selftest_rom_12a         ; CD74 2705
        LDX    #vram_result1            ; CD76 8e3e34
        BSR    put_bad                  ; CD79 8d38     "BAD"
selftest_rom_12a
        LDA    >rom2_bad                ; CD7B b63005   12A = $8000-$BFFF
        ORA    >rom3_bad                ; CD7E ba3006   두 구간 가운데 하나라도 틀리면
        BEQ    selftest_rom_12d         ; CD81 2705
        LDX    #vram_result2            ; CD83 8e3e32
        BSR    put_bad                  ; CD86 8d2b     "BAD"
selftest_rom_12d
        LDA    >rom4_bad                ; CD88 b63007   12D = $C000-$FFFF
        ORA    >rom5_bad                ; CD8B ba3008   두 구간 가운데 하나라도 틀리면
        BEQ    selftest_rom_end3        ; CD8E 2705
        LDX    #vram_result3            ; CD90 8e3e30
        BSR    put_bad                  ; CD93 8d1e     "BAD"
selftest_rom_end3
        JSR    diag_delay               ; CD95 bdcdfa   약 1.5초 동안 보여 줌
        LDA    >rom_bad_count           ; CD98 b6300a   틀린 구간이 있으면
        LBNE   reset                    ; CD9B 1026fea0 리셋부터 되풀이
        JMP    selftest_done            ; CD9F 7ecde7   모두 맞으면 게임으로

* ---- rom_sum: Y 바로 앞의 8KB를 더한 16비트 합을 D로 돌려준다 (뒤에서 앞으로)
rom_sum LDX    #$2000                   ; CDA2 8e2000   8KB
        CLRA                            ; CDA5 4f       합은 0부터
        CLRB                            ; CDA6 5f
rom_sum_loop
        STA    IO_WATCHDOG              ; CDA7 b72100   워치독 갱신
        ADDB   ,-Y                      ; CDAA eba2     한 바이트 더하고
        ADCA   #$00                     ; CDAC 8900     올림은 상위 바이트로
        LEAX   <<-1,X                   ; CDAE 301f
        BNE    rom_sum_loop             ; CDB0 26f5
        RTS                             ; CDB2 39

* ---- put_bad: X 위치의 "OK" 위에 "BAD"를 덮어쓴다
put_bad LDD    #$1211                   ; CDB3 cc1211   "B", "A"
        STA    ,X                       ; CDB6 a784
        STB    <$20,X                   ; CDB8 e78820
        LDA    #$14                     ; CDBB 8614     "D"
        STA    <$40,X                   ; CDBD a78840
        RTS                             ; CDC0 39
selftest_rom5
        LDA    #$C0                     ; CDC1 86c0     메시지 색
        STA    <diag_color              ; CDC3 9760
        LDB    #$09                     ; CDC5 c609     메시지 9: "ROM CHECK / 11C / 11D / 12A / 12C / 12D"
        JSR    task_print_msg           ; CDC7 bd706a
        LDX    #vram_result1            ; CDCA 8e3e34   첫 줄의 "OK" 자리
        LDU    #rom1_bad                ; CDCD ce3004   다섯 구간의 결과
selftest_rom5_loop
        LDA    ,U+                      ; CDD0 a6c0     불량인가
        BEQ    selftest_rom5_next       ; CDD2 2703
        JSR    put_bad                  ; CDD4 bdcdb3   "BAD"
selftest_rom5_next
        LEAX   <<-2,X                   ; CDD7 301e     다음 결과 줄
        CMPX   #$3E2A                   ; CDD9 8c3e2a   다섯 줄
        BNE    selftest_rom5_loop       ; CDDC 26f2
        BSR    diag_delay               ; CDDE 8d1a     약 1.5초 동안 보여 줌
        LDA    >rom_bad_count           ; CDE0 b6300a   틀린 구간이 있으면
        LBNE   reset                    ; CDE3 1026fe58 리셋부터 되풀이
selftest_done
        LDA    IO_SYSTEM                ; CDE7 b62400
        COMA                            ; CDEA 43       1 = 눌림으로 뒤집음
        ANDA   #$18                     ; CDEB 8418     START1과 START2
        CLRB                            ; CDED 5f       0 = 보통 시작
        CMPA   #$18                     ; CDEE 8118     둘 다 누르고 있으면
        BNE    selftest_boot            ; CDF0 2602
        LDB    #$03                     ; CDF2 c603     3 = 테스트 모드
selftest_boot
        STB    boot_mode                ; CDF4 f737ff   main_start가 main_state에 옮긴다
        JMP    main_start               ; CDF7 7e6000   게임 초기화로

* ---- diag_delay: 진단 결과를 보여 주는 동안 약 1.5초 기다린다 (X, D가 바뀜)
diag_delay
        LDX    #$0000                   ; CDFA 8e0000   65536번 반복
diag_delay_loop
        STA    IO_WATCHDOG              ; CDFD b72100   워치독 갱신
        MUL                             ; CE00 3d       시간을 보내려는 곱셈
        MUL                             ; CE01 3d
        LEAX   <<-1,X                   ; CE02 301f
        BNE    diag_delay_loop          ; CE04 26f7
        RTS                             ; CE06 39
