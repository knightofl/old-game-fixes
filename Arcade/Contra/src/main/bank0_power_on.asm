* bank0_power_on - 시작 주소 $6111, 뱅크 0
* 전원 켜기: RAM 검사, 색 시험 화면, DIP 스위치 읽기.

* 리셋 뒤 시작($8009 에서, DP = 0): 기다리고, 비디오 칩을 설정하고, 작업 RAM, 팔레트 RAM, 두 칩의 비디오 RAM을 검사한다.
* 그 뒤 $800C 가 ROM을 검사하고 결과를 보인 다음 screen_test_init 에서 이어 간다.
        SETDP  $00
reset_hw_ram_test
        LDA    #$01                     ; 6111 8601  워치독 값, 아무 값이나 된다
        LDB    #$05                     ; 6113 c605  5 * 32768 회 반복: 하드웨어가 안정되기를 기다린다
b0_loc_6115
        LDX    #$8000                   ; 6115 8e8000
b0_loc_6118
        STA    >IO_WATCHDOG             ; 6118 b7001e  워치독을 달랜다
        LEAX   <<-1,X                   ; 611B 301f
        BNE    b0_loc_6118              ; 611D 26f9
        DECB                            ; 611F 5a  5번 중 다음 차례
        BNE    b0_loc_6115              ; 6120 26f3
        STB    >K1_CTRL0                ; 6122 f70000  B = 0
        STB    >IO_COIN_COUNTER         ; 6125 f70018  코인 카운터 끔

* 영향 없는 실수: DP = 0이라 이 저장과 $616A 까지의 다른 짧은 저장이 섀도 바이트 $10F1-$10FD 가 아니라 장치가 없는 $00F1-$00FD 로 간다. RAM 검사가
* 나중에 $10xx를 지우고, 필요한 값은 b0:650B 에서 다시 저장한다
        STB    <$00F3                   ; 6128 d7f3  shadow_coin 의 오프셋, 다이렉트 페이지가 틀림
        LDA    #$B6                     ; 612A 86b6  스프라이트 버퍼 0, 추가 열 5개, 나머지 비트는 MAME 메모대로
        STA    >K1_CTRL3                ; 612C b70003
        STA    >K2_CTRL3                ; 612F b70063
        STA    <$00F1                   ; 6132 97f1  shadow_ctrl3 의 오프셋
        LDA    #$00                     ; 6134 8600  타일 뱅크 비트 끔
        STA    >K1_CTRL4                ; 6136 b70004
        STA    >K2_CTRL4                ; 6139 b70064
        LDA    #$E4                     ; 613C 86e4  타일 뱅크를 고르는 속성 비트
        STA    >K1_CTRL5                ; 613E b70005
        STA    >K2_CTRL5                ; 6141 b70065
        STA    <$00F9                   ; 6144 97f9  shadow_ctrl5 의 오프셋
        LDA    #$00                     ; 6146 8600  칩 1에 팔레트 뱅크 0
        STA    >K1_CTRL6                ; 6148 b70006
        STA    <$00FC                   ; 614B 97fc
        LDA    #$10                     ; 614D 8610  칩 2에 팔레트 뱅크 1
        STA    >K2_CTRL6                ; 614F b70066
        STA    <$00FD                   ; 6152 97fd  shadow_k2_ctrl6 의 오프셋
        LDB    #$00                     ; 6154 c600  스크롤 레지스터 모두 0
        STB    >K1_CTRL0                ; 6156 f70000  칩 1
        STB    >K1_CTRL1                ; 6159 f70001
        STB    >K1_CTRL2                ; 615C f70002
        STB    >K2_CTRL0                ; 615F f70060  칩 2
        STB    >K2_CTRL1                ; 6162 f70061
        STB    >K2_CTRL2                ; 6165 f70062
        STB    <$00F2                   ; 6168 d7f2
        STB    <$00FA                   ; 616A d7fa
        LDA    #$10                     ; 616C 8610  여기부터 게임 전체의 다이렉트 페이지
        TFR    A,DP                     ; 616E 1f8b
        SETDP  $10
        LDS    #$2000                   ; 6170 10ce2000  스택은 작업 RAM 맨 위
        CLRB                            ; 6174 5f
        LDA    >IO_DSW3                 ; 6175 b60016  b0 화면 반전, 0 = 반전
        COMA                            ; 6178 43
        ANDA   #$01                     ; 6179 8401  1 = 스위치 닫힘
        BEQ    b0_loc_617F              ; 617B 2702
        EORB   #$08                     ; 617D c808  K1_CTRL7 b3 = 반전
b0_loc_617F
        STB    >K1_CTRL7                ; 617F f70007  인터럽트는 계속 꺼 둔다
        CLRA                            ; 6182 4f  첫 패턴 $00

* 작업 RAM $1000-$1FFF: $00, $55, $AA, $FF 로 채우고 비교한다
b0_loc_6183
        LDU    #demo_no_p2              ; 6183 ce1000
        LDX    #$1000                   ; 6186 8e1000  $1000바이트
b0_loc_6189
        STA    >IO_WATCHDOG             ; 6189 b7001e
        STA    ,U+                      ; 618C a7c0  채우기
        LEAX   <<-1,X                   ; 618E 301f
        BNE    b0_loc_6189              ; 6190 26f7
        LDU    #demo_no_p2              ; 6192 ce1000
        LDX    #$1000                   ; 6195 8e1000  $1000바이트
b0_loc_6198
        CMPA   ,U+                      ; 6198 a1c0  비교
        LBNE   b0_loc_62ED              ; 619A 1026014f  작업 RAM 불량: 메시지 후 재시작
        LEAX   <<-1,X                   ; 619E 301f
        BNE    b0_loc_6198              ; 61A0 26f6
        ADDA   #$55                     ; 61A2 8b55  다음 패턴
        CMPA   #$54                     ; 61A4 8154  $FF + $55 = $54: 네 개 모두 끝
        BNE    b0_loc_6183              ; 61A6 26db

* 두 번째 검사: RAM 전체에 0-$FE 를 세어 넣는다. 주기 255 는 페이지 크기를 나누지 못하므로 주소 결함이 드러난다
        CLRA                            ; 61A8 4f
        LDU    #demo_no_p2              ; 61A9 ce1000
        LDX    #$1000                   ; 61AC 8e1000
b0_loc_61AF
        STA    ,U+                      ; 61AF a7c0  채우기
        STA    >IO_WATCHDOG             ; 61B1 b7001e
        INCA                            ; 61B4 4c
        CMPA   #$FF                     ; 61B5 81ff  값 $FF 는 건너뜀
        BNE    b0_loc_61BA              ; 61B7 2601
        CLRA                            ; 61B9 4f
b0_loc_61BA
        LEAX   <<-1,X                   ; 61BA 301f
        BNE    b0_loc_61AF              ; 61BC 26f1
        CLRA                            ; 61BE 4f
        LDU    #demo_no_p2              ; 61BF ce1000
        LDX    #$1000                   ; 61C2 8e1000
b0_loc_61C5
        CMPA   ,U+                      ; 61C5 a1c0  비교
        LBNE   b0_loc_62ED              ; 61C7 10260122  작업 RAM 불량
        INCA                            ; 61CB 4c
        CMPA   #$FF                     ; 61CC 81ff  쓸 때와 같은 순서
        BNE    b0_loc_61D1              ; 61CE 2601
        CLRA                            ; 61D0 4f
b0_loc_61D1
        LEAX   <<-1,X                   ; 61D1 301f
        BNE    b0_loc_61C5              ; 61D3 26f0

* 결과 바이트 $1054-$1059, 메모리마다 하나: b0-6 = 화면 줄 오프셋 0, 2, .. $0A, b7 = 불량. $8067 에서 표시
        LDD    #$0002                   ; 61D5 cc0002  작업 RAM 정상, 팔레트 RAM
        STD    <tmp54                   ; 61D8 dd54
        LDD    #$0406                   ; 61DA cc0406  칩 1의 비디오 RAM, 칩 2의 비디오 RAM
        STD    <tmp56                   ; 61DD dd56
        LDD    #$080A                   ; 61DF cc080a  ROM 뱅크 0-7, ROM 8-B + 고정
        STD    <tmp58                   ; 61E2 dd58
        CLRA                            ; 61E4 4f  첫 패턴 $00

* 팔레트 RAM $0C00-$0CFF, 같은 두 단계 검사
b0_loc_61E5
        LDU    #PALETTE                 ; 61E5 ce0c00
        LDX    #$0100                   ; 61E8 8e0100
b0_loc_61EB
        STA    >IO_WATCHDOG             ; 61EB b7001e
        STA    ,U+                      ; 61EE a7c0  채우기
        LEAX   <<-1,X                   ; 61F0 301f
        BNE    b0_loc_61EB              ; 61F2 26f7
        LDU    #PALETTE                 ; 61F4 ce0c00  처음부터 다시
        LDX    #$0100                   ; 61F7 8e0100
b0_loc_61FA
        CMPA   ,U+                      ; 61FA a1c0  비교
        BNE    b0_loc_6235              ; 61FC 2637  불량
        LEAX   <<-1,X                   ; 61FE 301f
        BNE    b0_loc_61FA              ; 6200 26f8
        ADDA   #$55                     ; 6202 8b55  다음 패턴
        CMPA   #$54                     ; 6204 8154
        BNE    b0_loc_61E5              ; 6206 26dd  패턴 네 개
        CLRA                            ; 6208 4f
        LDU    #PALETTE                 ; 6209 ce0c00  세어 넣는 검사
        LDX    #$0100                   ; 620C 8e0100
b0_loc_620F
        STA    ,U+                      ; 620F a7c0
        STA    >IO_WATCHDOG             ; 6211 b7001e
        INCA                            ; 6214 4c
        CMPA   #$FF                     ; 6215 81ff  $FF 는 건너뜀
        BNE    b0_loc_621A              ; 6217 2601
        CLRA                            ; 6219 4f
b0_loc_621A
        LEAX   <<-1,X                   ; 621A 301f
        BNE    b0_loc_620F              ; 621C 26f1
        CLRA                            ; 621E 4f
        LDU    #PALETTE                 ; 621F ce0c00  처음부터 비교
        LDX    #$0100                   ; 6222 8e0100
b0_loc_6225
        CMPA   ,U+                      ; 6225 a1c0
        BNE    b0_loc_6235              ; 6227 260c  불량
        INCA                            ; 6229 4c
        CMPA   #$FF                     ; 622A 81ff
        BNE    b0_loc_622F              ; 622C 2601
        CLRA                            ; 622E 4f
b0_loc_622F
        LEAX   <<-1,X                   ; 622F 301f
        BNE    b0_loc_6225              ; 6231 26f2
        BRA    b0_loc_623B              ; 6233 2006  팔레트 RAM 정상
b0_loc_6235
        LDA    <tmp55                   ; 6235 9655  칩이 불량일 때만
        ORA    #$80                     ; 6237 8a80  $1055 의 b7: 팔레트 RAM 불량
        STA    <tmp55                   ; 6239 9755

* 칩 1의 비디오 RAM, $2000-$3FFF (타일, 색, 스프라이트), 같은 두 단계 검사
b0_loc_623B
        CLRA                            ; 623B 4f
b0_loc_623C
        LDU    #K1_COLOR_A              ; 623C ce2000
        LDX    #$2000                   ; 623F 8e2000  $2000바이트
b0_loc_6242
        STA    >IO_WATCHDOG             ; 6242 b7001e
        STA    ,U+                      ; 6245 a7c0  채우기
        LEAX   <<-1,X                   ; 6247 301f
        BNE    b0_loc_6242              ; 6249 26f7
        LDU    #K1_COLOR_A              ; 624B ce2000
        LDX    #$2000                   ; 624E 8e2000
b0_loc_6251
        CMPA   ,U+                      ; 6251 a1c0  비교
        BNE    b0_loc_628C              ; 6253 2637  불량
        LEAX   <<-1,X                   ; 6255 301f
        BNE    b0_loc_6251              ; 6257 26f8
        ADDA   #$55                     ; 6259 8b55  다음 패턴
        CMPA   #$54                     ; 625B 8154
        BNE    b0_loc_623C              ; 625D 26dd  패턴 네 개
        CLRA                            ; 625F 4f
        LDU    #K1_COLOR_A              ; 6260 ce2000  세어 넣는 검사
        LDX    #$2000                   ; 6263 8e2000
b0_loc_6266
        STA    ,U+                      ; 6266 a7c0
        STA    >IO_WATCHDOG             ; 6268 b7001e
        INCA                            ; 626B 4c
        CMPA   #$FF                     ; 626C 81ff  $FF 는 건너뜀
        BNE    b0_loc_6271              ; 626E 2601
        CLRA                            ; 6270 4f
b0_loc_6271
        LEAX   <<-1,X                   ; 6271 301f
        BNE    b0_loc_6266              ; 6273 26f1
        CLRA                            ; 6275 4f
        LDU    #K1_COLOR_A              ; 6276 ce2000
        LDX    #$2000                   ; 6279 8e2000
b0_loc_627C
        CMPA   ,U+                      ; 627C a1c0  비교
        BNE    b0_loc_628C              ; 627E 260c  불량
        INCA                            ; 6280 4c
        CMPA   #$FF                     ; 6281 81ff
        BNE    b0_loc_6286              ; 6283 2601
        CLRA                            ; 6285 4f
b0_loc_6286
        LEAX   <<-1,X                   ; 6286 301f
        BNE    b0_loc_627C              ; 6288 26f2
        BRA    b0_loc_6292              ; 628A 2006  칩 1 정상
b0_loc_628C
        LDA    <tmp56                   ; 628C 9656  칩이 불량일 때만
        ORA    #$80                     ; 628E 8a80  $1056의 b7: 칩 1의 비디오 RAM 불량
        STA    <tmp56                   ; 6290 9756

* 칩 2의 비디오 RAM, $4000-$5FFF ($4800 의 여유 RAM 포함), 같은 두 단계 검사
b0_loc_6292
        CLRA                            ; 6292 4f
b0_loc_6293
        LDU    #K2_COLOR_A              ; 6293 ce4000
        LDX    #$2000                   ; 6296 8e2000  $2000바이트
b0_loc_6299
        STA    >IO_WATCHDOG             ; 6299 b7001e
        STA    ,U+                      ; 629C a7c0  채우기
        LEAX   <<-1,X                   ; 629E 301f
        BNE    b0_loc_6299              ; 62A0 26f7
        LDU    #K2_COLOR_A              ; 62A2 ce4000
        LDX    #$2000                   ; 62A5 8e2000
b0_loc_62A8
        CMPA   ,U+                      ; 62A8 a1c0  비교
        BNE    b0_loc_62E4              ; 62AA 2638  불량
        LEAX   <<-1,X                   ; 62AC 301f
        BNE    b0_loc_62A8              ; 62AE 26f8
        ADDA   #$55                     ; 62B0 8b55  다음 패턴
        CMPA   #$54                     ; 62B2 8154
        BNE    b0_loc_6293              ; 62B4 26dd  패턴 네 개
        CLRA                            ; 62B6 4f
        LDU    #K2_COLOR_A              ; 62B7 ce4000  세어 넣는 검사
        LDX    #$2000                   ; 62BA 8e2000
b0_loc_62BD
        STA    ,U+                      ; 62BD a7c0
        STA    >IO_WATCHDOG             ; 62BF b7001e
        INCA                            ; 62C2 4c
        CMPA   #$FF                     ; 62C3 81ff  $FF 는 건너뜀
        BNE    b0_loc_62C8              ; 62C5 2601
        CLRA                            ; 62C7 4f
b0_loc_62C8
        LEAX   <<-1,X                   ; 62C8 301f
        BNE    b0_loc_62BD              ; 62CA 26f1
        CLRA                            ; 62CC 4f
        LDU    #K2_COLOR_A              ; 62CD ce4000
        LDX    #$2000                   ; 62D0 8e2000
b0_loc_62D3
        CMPA   ,U+                      ; 62D3 a1c0  비교
        BNE    b0_loc_62E4              ; 62D5 260d  불량
        INCA                            ; 62D7 4c
        CMPA   #$FF                     ; 62D8 81ff
        BNE    b0_loc_62DD              ; 62DA 2601
        CLRA                            ; 62DC 4f
b0_loc_62DD
        LEAX   <<-1,X                   ; 62DD 301f
        BNE    b0_loc_62D3              ; 62DF 26f2
        JMP    boot_check_roms          ; 62E1 7e800c  RAM 검사 모두 끝, 이제 ROM 체크섬
b0_loc_62E4
        LDA    <tmp57                   ; 62E4 9657  칩이 불량일 때만
        ORA    #$80                     ; 62E6 8a80  $1057의 b7: 칩 2의 비디오 RAM 불량
        STA    <tmp57                   ; 62E8 9757
        JMP    boot_check_roms          ; 62EA 7e800c

* 작업 RAM 불량: RAM과 스택을 쓰지 않고 화면에 "13D  BAD"를 쓰고 리셋부터 다시 시작한다, 끝없이.
* 메시지는 13D 라고 하고, 보통 검사의 목록(txt_memory_test)은 작업 RAM을 18C 라고 부른다. 회로도에서는 18B 이고 13D 는 플립플롭(LS74)이다: 그 기판에는 두 이름 모두 틀리다
b0_loc_62ED
        LDX    #K1_TILE_A+$249          ; 62ED 8e2649  줄 9, 열 18
        LDU    #txt_13d_bad             ; 62F0 ce6305
        CLRB                            ; 62F3 5f  색 0
b0_loc_62F4
        LDA    ,U+                      ; 62F4 a6c0
        LBEQ   boot_reset               ; 62F6 10271d06  메시지 끝: 리셋
        STB    >-$400,X                 ; 62FA e789fc00  속성
        STA    ,X                       ; 62FE a784
        LEAX   <-$20,X                  ; 6300 3088e0  돌려 놓은 모니터의 다음 열
        BRA    b0_loc_62F4              ; 6303 20ef

* 타일 코드 "13D  BAD", 0 = 끝
txt_13d_bad
        FCB    $01,$03,$14,$10,$10,$12,$11,$14,$00 ; 6305

* 모든 타일 맵을 색 0의 빈 타일 $10 으로 채우고 두 칩의 스프라이트 버퍼를 지운다.
* $5E00-$5FFF 의 작업 RAM은 건드리지 않고, 스프라이트 목록 뒤의 나머지 여유 RAM도 지운다
video_ram_clear
        LDU    #$1010                   ; 630E ce1010  빈 타일 $10 두 개
        LDD    #$0000                   ; 6311 cc0000  색 0
        LDX    #K1_TILE_A               ; 6314 8e2400  칩 1, 레이어 A
        LDY    #K1_COLOR_A              ; 6317 108e2000
b0_loc_631B
        STU    ,X++                     ; 631B ef81
        STD    ,Y++                     ; 631D eda1
        STA    >IO_WATCHDOG             ; 631F b7001e
        CMPX   #$2800                   ; 6322 8c2800  $2400-$27FF 끝났나?
        BCS    b0_loc_631B              ; 6325 25f4
        LDX    #K2_TILE_A               ; 6327 8e4400  칩 2, 레이어 A
        LDY    #K2_COLOR_A              ; 632A 108e4000
b0_loc_632E
        STU    ,X++                     ; 632E ef81
        STD    ,Y++                     ; 6330 eda1
        STA    >IO_WATCHDOG             ; 6332 b7001e
        CMPX   #$4800                   ; 6335 8c4800  $4400-$47FF 끝났나?
        BCS    b0_loc_632E              ; 6338 25f4
        LDX    #K1_TILE_B               ; 633A 8e2c00  칩 1, 텍스트 열
        LDY    #K1_COLOR_B              ; 633D 108e2800
b0_loc_6341
        STU    ,X++                     ; 6341 ef81
        STD    ,Y++                     ; 6343 eda1
        STA    >IO_WATCHDOG             ; 6345 b7001e
        CMPX   #$3000                   ; 6348 8c3000
        BCS    b0_loc_6341              ; 634B 25f4
        LDX    #k2_ram_4C00             ; 634D 8e4c00  칩 2, 같은 영역(나중에 RAM으로 사용)
        LDY    #K2_WORK                 ; 6350 108e4800
b0_loc_6354
        STU    ,X++                     ; 6354 ef81
        STD    ,Y++                     ; 6356 eda1
        STA    >IO_WATCHDOG             ; 6358 b7001e
        CMPX   #$5000                   ; 635B 8c5000
        BCS    b0_loc_6354              ; 635E 25f4
        LDX    #K1_SPRITES0             ; 6360 8e3000  칩 1의 두 버퍼
        LDU    #K1_SPRITES1             ; 6363 ce3800
b0_loc_6366
        STD    ,X++                     ; 6366 ed81
        STD    ,U++                     ; 6368 edc1
        STA    >IO_WATCHDOG             ; 636A b7001e  워치독
        CMPX   #$3800                   ; 636D 8c3800  $3000-$3FFF 끝났나?
        BCS    b0_loc_6366              ; 6370 25f4
        LDX    #K2_SPRITES0             ; 6372 8e5000  칩 2: 버퍼 0, $57FF 까지
        LDU    #K2_SPRITES1             ; 6375 ce5800
b0_loc_6378
        STD    ,X++                     ; 6378 ed81
        STA    >IO_WATCHDOG             ; 637A b7001e
        CMPX   #$5800                   ; 637D 8c5800  이 루프는 U를 건드리지 않는다
        BCS    b0_loc_6378              ; 6380 25f6
b0_loc_6382
        STD    ,U++                     ; 6382 edc1  버퍼 1은 $5DFF 까지만
        CMPU   #$5E00                   ; 6384 11835e00
        BCS    b0_loc_6382              ; 6388 25f8
        RTS                             ; 638A 39

* 텍스트 열과 그림 레이어를 색 0의 타일 $2C-$2F 로 된 2x2 블록으로 채운다: 파란 바탕에 16 픽셀 정사각형의 노란 격자로 보이며, 모니터 조정용
test_pattern_draw
        LDU    #$2E2C                   ; 638B ce2e2c  블록 위쪽 절반: 타일 $2E, $2C
        LDY    #$2F2D                   ; 638E 108e2f2d  블록 둘째 열: 타일 $2F, $2D
        LDX    #K1_TILE_B+$41           ; 6392 8e2c41  텍스트 열: 줄 1-6, 맵 행 2-29
        LDB    #$0E                     ; 6395 c60e  블록 14 행
        STB    <cmd_tmp                 ; 6397 d770
b0_loc_6399
        LDB    #$03                     ; 6399 c603  행마다 블록 3개
        STB    <cmd_tmp1                ; 639B d771
b0_loc_639D
        LDD    #$0000                   ; 639D cc0000  색 0
        STY    <$20,X                   ; 63A0 10af8820  타일 $2F, $2D
        STD    >-$3E0,X                 ; 63A4 ed89fc20  그 색
        STD    >-$400,X                 ; 63A8 ed89fc00  첫 쌍의 색
        STU    ,X++                     ; 63AC ef81  타일 $2E, $2C
        DEC    <cmd_tmp1                ; 63AE 0a71
        BNE    b0_loc_639D              ; 63B0 26eb
        STB    >IO_WATCHDOG             ; 63B2 f7001e
        LEAX   <$3A,X                   ; 63B5 30883a  $3A + 6 = $40: 맵 두 행 뒤
        DEC    <cmd_tmp                 ; 63B8 0a70
        BNE    b0_loc_6399              ; 63BA 26dd
        LDX    #K1_TILE_A+$40           ; 63BC 8e2440  그림 레이어도 같음
        LDB    #$0E                     ; 63BF c60e  14행
        STB    <cmd_tmp                 ; 63C1 d770
b0_loc_63C3
        LDB    #$0F                     ; 63C3 c60f  행마다 블록 15개
        STB    <cmd_tmp1                ; 63C5 d771
b0_loc_63C7
        LDD    #$0000                   ; 63C7 cc0000
        STY    <$20,X                   ; 63CA 10af8820  타일 $2F, $2D
        STD    >-$3E0,X                 ; 63CE ed89fc20  그 색
        STD    >-$400,X                 ; 63D2 ed89fc00
        STU    ,X++                     ; 63D6 ef81  타일 $2E, $2C
        DEC    <cmd_tmp1                ; 63D8 0a71
        BNE    b0_loc_63C7              ; 63DA 26eb
        STB    >IO_WATCHDOG             ; 63DC f7001e
        LEAX   <$22,X                   ; 63DF 308822  $22 + 30 = $40: 맵 두 행 뒤
        DEC    <cmd_tmp                 ; 63E2 0a70
        BNE    b0_loc_63C3              ; 63E4 26dd
        RTS                             ; 63E6 39

* 시작 처리의 후반($80A1 에서): 검사 결과를 화면에 남겨 두었다가 테스트 패턴을 보이고, 모두 지운 뒤
* 큐, 최고 점수표, DIP 스위치 설정을 준비한다. $80EC 의 메인 루프로 끝난다
screen_test_init
        LDB    #$07                     ; 63E7 c607  메모리 검사 결과를 띄운 채 7 * 65536 회 반복
b0_loc_63E9
        LDX    #$0000                   ; 63E9 8e0000  0 = 65536 회
b0_loc_63EC
        STA    >IO_WATCHDOG             ; 63EC b7001e
        LEAX   <<-1,X                   ; 63EF 301f
        BNE    b0_loc_63EC              ; 63F1 26f9
        DECB                            ; 63F3 5a  다음 차례
        BNE    b0_loc_63E9              ; 63F4 26f3
        LDX    #K1_COLOR_A              ; 63F6 8e2000  그림 레이어는 색 0
        LDD    #$0001                   ; 63F9 cc0001
b0_loc_63FC
        STA    ,X+                      ; 63FC a780  B는 워치독에만 쓴다
        STB    >IO_WATCHDOG             ; 63FE f7001e
        CMPX   #$23FF                   ; 6401 8c23ff  칸 1024 개 전부
        BLS    b0_loc_63FC              ; 6404 23f6
        LDA    #$10                     ; 6406 8610
        TFR    A,DP                     ; 6408 1f8b
        JSR    test_pattern_draw        ; 640A bd638b  화면에 격자 표시
        LDU    #K1_SPRITES0             ; 640D ce3000  스프라이트 없음, 두 칩의 두 버퍼 모두
        LDY    #K2_SPRITES0             ; 6410 108e5000
        CLRA                            ; 6414 4f  D = 0
        CLRB                            ; 6415 5f
        LDX    #$0800                   ; 6416 8e0800  각각 $800 워드
b0_loc_6419
        STD    ,U++                     ; 6419 edc1
        STD    ,Y++                     ; 641B eda1
        LEAX   <<-1,X                   ; 641D 301f
        BNE    b0_loc_6419              ; 641F 26f8
        LDA    #$03                     ; 6421 8603  테스트 패턴을 띄운 채 3 * 65536 회 반복
        LDB    #$01                     ; 6423 c601
b0_loc_6425
        LDX    #$0000                   ; 6425 8e0000
b0_loc_6428
        STB    >IO_WATCHDOG             ; 6428 f7001e  워치독
        LEAX   <<-1,X                   ; 642B 301f
        BNE    b0_loc_6428              ; 642D 26f9
        DECA                            ; 642F 4a
        BNE    b0_loc_6425              ; 6430 26f3
        LDA    #$10                     ; 6432 8610  다이렉트 페이지와 스택을 한 번 더
        TFR    A,DP                     ; 6434 1f8b
        LDS    #$2000                   ; 6436 10ce2000
        LDY    #demo_no_p2              ; 643A 108e1000  작업 RAM을 지운다
        LDD    #$0000                   ; 643E cc0000
b0_loc_6441
        STD    ,Y++                     ; 6441 eda1
        CMPY   #$2000                   ; 6443 108c2000  스택까지; 스택에는 아무것도 없다
        BNE    b0_loc_6441              ; 6447 26f8
        JSR    video_ram_clear          ; 6449 bd630e  빈 화면
        LDX    #snd_queue               ; 644C 8e11b0  사운드 큐 비움
        STX    <snd_q_read              ; 644F 9f12
        STX    <snd_q_write             ; 6451 9f10
        LDX    #cmd_queue               ; 6453 8e1170  명령 큐 비움
        STX    <cmd_q_read              ; 6456 9f0e
        STX    <cmd_q_write             ; 6458 9f0c
        LDD    #$FFFF                   ; 645A ccffff  워드의 b7이 1 = 빈 항목
b0_loc_645D
        STD    ,X++                     ; 645D ed81
        STD    ,X++                     ; 645F ed81
        CMPX   #$11AF                   ; 6461 8c11af  큐 전체, $1170-$11AF
        BLS    b0_loc_645D              ; 6464 23f7

* 기본 최고 점수표
        LDU    #default_rank_table      ; 6466 ce65ab  기본값
        LDX    #rank_table              ; 6469 8e1120
        LDB    #$08                     ; 646C c608  기록 8개
        STB    ,-S                      ; 646E e7e2
        LEAY   ,U                       ; 6470 31c4  최고 점수용으로 시작 주소 보존
b0_loc_6472
        LDB    #$08                     ; 6472 c608  각 8바이트
b0_loc_6474
        LDA    ,Y+                      ; 6474 a6a0
        STA    ,X+                      ; 6476 a780
        DECB                            ; 6478 5a
        BNE    b0_loc_6474              ; 6479 26f9
        DEC    ,S                       ; 647B 6ae4  다음 기록
        BNE    b0_loc_6472              ; 647D 26f3
        LEAS   <<1,S                    ; 647F 3261
        LDX    <<4,U                    ; 6481 ae44  첫 기록의 점수
        LDD    <<6,U                    ; 6483 ec46
        STX    high_score               ; 6485 bf1118  화면에 표시할 최고 점수이기도 하다
        STD    high_score_lo            ; 6488 fd111a
        CLRB                            ; 648B 5f  사운드 0 = 무음
        STB    >IO_SOUNDLATCH           ; 648C f7001c
        STB    >IO_SOUND_IRQ            ; 648F f7001a  사운드 CPU에 알린다

* DIP 스위치를 읽는다; 반전하므로 1 = 스위치 닫힘
        LDA    >IO_DSW1                 ; 6492 b60014  코인 설정
        COMA                            ; 6495 43
        STA    <dsw1_inv                ; 6496 972b
        LDA    >IO_DSW2                 ; 6498 b60015  목숨, 보너스, 난이도, 데모 소리
        COMA                            ; 649B 43
        STA    <dsw2_inv                ; 649C 972c
        LDA    >IO_DSW3                 ; 649E b60016  반전, 서비스 모드, 소리
        COMA                            ; 64A1 43
        STA    <dsw3_inv                ; 64A2 972d
        CLRB                            ; 64A4 5f  무료 플레이 아님
        LDA    <dsw1_inv                ; 64A5 962b
        ANDA   #$0F                     ; 64A7 840f  코인 투입구 1
        CMPA   #$0F                     ; 64A9 810f  네 개 모두 닫힘 = 무료 플레이
        BNE    b0_loc_64AE              ; 64AB 2601
        INCB                            ; 64AD 5c
b0_loc_64AE
        STB    <free_play               ; 64AE d749
        LSLA                            ; 64B0 48  항목당 2바이트
        LDX    #coin1_rate_table        ; 64B1 8e6567
        LDD    A,X                      ; 64B4 ec86
        STD    <coin1_rate              ; 64B6 dd1f  코인과 크레디트
        LDA    <dsw1_inv                ; 64B8 962b
        ANDA   #$F0                     ; 64BA 84f0  코인 투입구 2는 상위 니블
        LSRA                            ; 64BC 44  니블 * 2
        LSRA                            ; 64BD 44
        LSRA                            ; 64BE 44
        LDX    #coin2_rate_table        ; 64BF 8e6587
        LDD    A,X                      ; 64C2 ec86
        STD    <coin2_rate              ; 64C4 dd24  코인과 크레디트
        BSR    read_lives_switch        ; 64C6 8d62  DSW2 b0-1
        CLRB                            ; 64C8 5f
        LDA    <dsw2_inv                ; 64C9 962c
        BITA   #$04                     ; 64CB 8504  캐비닛 스위치
        BNE    b0_loc_64D1              ; 64CD 2602
        LDB    #$01                     ; 64CF c601  열림
b0_loc_64D1
        STB    <cabinet_flag            ; 64D1 d74b  읽는 곳 없음
        LDB    <dsw2_inv                ; 64D3 d62c
        ANDB   #$18                     ; 64D5 c418  보너스 목숨 설정 n * 8
        LSRB                            ; 64D7 54  4n
        PSHS   B                        ; 64D8 3404
        LSRB                            ; 64DA 54  2n
        PSHS   B                        ; 64DB 3404
        LSRB                            ; 64DD 54  n
        ADDB   ,S+                      ; 64DE ebe0  합계 7n
        ADDB   ,S+                      ; 64E0 ebe0
        LDX    #bonus_life_table        ; 64E2 8e654b  설정당 7바이트
        LEAX   B,X                      ; 64E5 3085
        LDA    ,X+                      ; 64E7 a680
        STA    <bonus_repeat            ; 64E9 974d  반복 보너스인가 한 번뿐인가
        LDD    ,X++                     ; 64EB ec81
        STD    <first_bonus             ; 64ED dd51  첫 보너스 목숨의 점수
        LDB    ,X+                      ; 64EF e680
        STB    <first_bonus_lo          ; 64F1 d753  그 셋째 바이트
        LDD    ,X++                     ; 64F3 ec81
        STD    <bonus_interval          ; 64F5 dd4e  이후 보너스의 간격
        LDB    ,X+                      ; 64F7 e680
        STB    <bonus_interval_lo       ; 64F9 d750
        BSR    read_difficulty_switch   ; 64FB 8d39  DSW2 b5-6
        LDB    <dsw2_inv                ; 64FD d62c
        ANDB   #$80                     ; 64FF c480  데모 소리, 1 = 켬
        SEX                             ; 6501 1d  A = FF 또는 0
        STA    <demo_sound_on           ; 6502 974a
        CLRB                            ; 6504 5f
        STB    >K1_CTRL0                ; 6505 f70000  B = 0
        STB    >IO_COIN_COUNTER         ; 6508 f70018
        STB    <shadow_coin             ; 650B d7f3
        LDA    #$B6                     ; 650D 86b6  스프라이트 버퍼 0 등, 시작 때와 같음; 첫 전환은 인터럽트가 한다
        STA    <shadow_ctrl3            ; 650F 97f1
        LDA    #$E4                     ; 6511 86e4  타일 뱅크 속성 비트
        STA    <shadow_ctrl5            ; 6513 97f9
        LDA    #$00                     ; 6515 8600  팔레트 뱅크 0
        STA    <shadow_k1_ctrl6         ; 6517 97fc
        LDA    #$10                     ; 6519 8610  팔레트 뱅크 1
        STA    <shadow_k2_ctrl6         ; 651B 97fd
        LDA    <dsw3_inv                ; 651D 962d
        BITA   #$04                     ; 651F 8504  서비스 모드 스위치
        BEQ    b0_loc_6527              ; 6521 2704
        LDA    #$03                     ; 6523 8603  3 = 어트랙트 대신 서비스 모드
        STA    <main_mode               ; 6525 9701
b0_loc_6527
        JMP    main_start               ; 6527 7e80ec  메인 루프: 소리를 시작하고 인터럽트를 켠다

* DSW2 b0-1에서 lives_per_credit
read_lives_switch
        LDA    <dsw2_inv                ; 652A 962c
        ANDA   #$03                     ; 652C 8403  목숨 스위치
        LDX    #lives_table             ; 652E 8e6547
        LDA    A,X                      ; 6531 a686  2, 3, 5 또는 7
        STA    <lives_per_credit        ; 6533 9748
        RTS                             ; 6535 39

* DSW2 b5-6에서 difficulty
read_difficulty_switch
        LDA    <dsw2_inv                ; 6536 962c
        ANDA   #$60                     ; 6538 8460  난이도 스위치
        LSRA                            ; 653A 44  b5-6을 b0-1로 옮긴다
        LSRA                            ; 653B 44
        LSRA                            ; 653C 44
        LSRA                            ; 653D 44
        LSRA                            ; 653E 44
        LDX    #difficulty_table        ; 653F 8e65a7
        LDA    A,X                      ; 6542 a686  0, 2, 4 또는 6
        STA    <difficulty              ; 6544 974c
        RTS                             ; 6546 39

* 크레디트당 목숨; 인덱스: 반전한 DSW2 b0-1
lives_table
        FCB    $02,$03,$05,$07          ; 6547

* 보너스 목숨 설정, 7바이트; 인덱스: 반전한 DSW2 b3-4. 열: 반복 플래그, 첫 보너스의 점수(BCD 3바이트, * 100), 다음 보너스까지의 간격(3)
bonus_life_table
        FCB    $01,$00,$03,$00,$00,$07,$00 ; 654B  30000, 그 뒤 70000마다
        FCB    $01,$00,$04,$00,$00,$08,$00 ; 6552  40000, 그 뒤 80000마다
        FCB    $00,$00,$04,$00,$00,$00,$00 ; 6559  40000 한 번만
        FCB    $00,$00,$05,$00,$00,$00,$00 ; 6560  50000 한 번만

* 코인 투입구 1; 인덱스: 반전한 DSW1 b0-3. 열: 필요한 코인, 받는 크레디트. 마지막 항목 = 무료 플레이
coin1_rate_table
        FCB    $01,$01                  ; 6567  코인 1개 크레디트 1개
        FCB    $01,$02                  ; 6569  코인 1개 크레디트 2개
        FCB    $01,$03                  ; 656B
        FCB    $01,$04                  ; 656D
        FCB    $01,$05                  ; 656F
        FCB    $01,$06                  ; 6571
        FCB    $01,$07                  ; 6573
        FCB    $02,$01                  ; 6575  코인 2개 크레디트 1개
        FCB    $02,$03                  ; 6577
        FCB    $02,$05                  ; 6579
        FCB    $03,$01                  ; 657B  코인 3개 크레디트 1개
        FCB    $03,$02                  ; 657D
        FCB    $03,$04                  ; 657F
        FCB    $04,$01                  ; 6581
        FCB    $04,$03                  ; 6583
        FCB    $01,$FF                  ; 6585  무료 플레이

* 코인 투입구 2; 인덱스: 반전한 DSW1 b4-7. 마지막 항목: 코인 255 개에 크레디트 없음 = 효과 없는 투입구
coin2_rate_table
        FCB    $01,$01                  ; 6587  코인 1개 크레디트 1개
        FCB    $01,$02                  ; 6589
        FCB    $01,$03                  ; 658B
        FCB    $01,$04                  ; 658D
        FCB    $01,$05                  ; 658F
        FCB    $01,$06                  ; 6591
        FCB    $01,$07                  ; 6593
        FCB    $02,$01                  ; 6595
        FCB    $02,$03                  ; 6597
        FCB    $02,$05                  ; 6599
        FCB    $03,$01                  ; 659B
        FCB    $03,$02                  ; 659D
        FCB    $03,$04                  ; 659F
        FCB    $04,$01                  ; 65A1
        FCB    $04,$03                  ; 65A3
        FCB    $FF,$00                  ; 65A5  크레디트 없음

* 난이도; 인덱스: 반전한 DSW2 b5-6 (0 = 가장 쉬움)
difficulty_table
        FCB    $00,$02,$04,$06          ; 65A7

* 기본 최고 점수표, rank_table 로 복사된다. 기록 8개: 글자 세 개(타일 코드, $11 = A), 쓰이지 않는 바이트, 점수(BCD 4바이트)
default_rank_table
        FCB    $1B,$1B,$1B,$01,$00,$02,$58,$00 ; 65AB  KKK 25800
        FCB    $23,$23,$23,$01,$00,$02,$22,$00 ; 65B3  SSS 22200
        FCB    $1B,$1B,$1B,$00,$00,$01,$95,$00 ; 65BB  KKK 19500
        FCB    $18,$18,$18,$00,$00,$01,$38,$00 ; 65C3  HHH 13800
        FCB    $1B,$1B,$1B,$00,$00,$01,$30,$00 ; 65CB  KKK 13000
        FCB    $1B,$1B,$1B,$00,$00,$01,$20,$00 ; 65D3  KKK 12000
        FCB    $1E,$1E,$1E,$00,$00,$01,$10,$00 ; 65DB  NNN 11000
        FCB    $19,$1E,$13,$00,$00,$01,$00,$00 ; 65E3  INC 10000
