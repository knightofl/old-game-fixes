* door_events.asm - $A0C7 부터

* ---- update_doors: 복도(방 1, 3)에서 열린 문마다 뒤에서 무엇이 나오는지 처리한다
* 문은 $3120 + 8 * (문 번호 - 1)의 기록으로 관리한다(+0 번호, +1 열림, +2 열린 시간, +3 그릴 주소). 여기서는 Y = 기록 +1.
* 방 1은 문 4, 7, 9, $0A, $0C, 방 3은 문 $0D, $0F, $11, $12, $14, $15를 본다.
* 문 $0A와 $12 뒤에는 물건이, 나머지 문 뒤에는 5000점짜리 인물 또는 주인공을 때리는 것이 있다.
* 열린 문을 하나 처리하면 그 프레임은 끝나고, 다음 프레임에 목록의 다음 문부터 이어서 본다.
update_doors
        INC    door_dice                ; A0C7 7c28d5   매 프레임 0-5를 돈다
        LDA    door_dice                ; A0CA b628d5   여섯 가지 값
        CMPA   #$06                     ; A0CD 8106     6이 되면
        BNE    doors_check_stage        ; A0CF 2603
        CLR    door_dice                ; A0D1 7f28d5   0으로
doors_check_stage
        LDA    <stage                   ; A0D4 9671     복도인지 확인
        CMPA   #$01                     ; A0D6 8101
        BEQ    door_next                ; A0D8 270e     방 1
        CMPA   #$03                     ; A0DA 8103
        BEQ    door_next                ; A0DC 270a     방 3
        CLR    door_left                ; A0DE 7f28c5   복도가 아니면 순회 상태를 비워 둔다
        CLR    door_list_ptr            ; A0E1 7f28c9   16비트 포인터를 한 바이트씩 지운다
        CLR    door_list_ptr_lo         ; A0E4 7f28ca
        RTS                             ; A0E7 39       복도가 아니면 끝
door_next
        LDA    door_left                ; A0E8 b628c5   순회 중이던 문이 있는가
        BEQ    door_restart             ; A0EB 2705     0이면 목록을 처음부터 다시
        LDX    door_list_ptr            ; A0ED be28c9   지난번에 멈춘 자리
        BRA    door_take                ; A0F0 2016     이어서 본다
door_restart
        LDA    #$06                     ; A0F2 8606     방 1은 문 5개 (+1)
        STA    door_left                ; A0F4 b728c5
        LDX    #hall1_doors             ; A0F7 8ee31c   방 1의 문 목록
        LDA    <stage                   ; A0FA 9671     방 1인지 방 3인지
        CMPA   #$01                     ; A0FC 8101
        BEQ    door_take                ; A0FE 2708
        LDX    #hall3_doors             ; A100 8ee326   방 3의 문 목록
        LDA    #$07                     ; A103 8607     방 3은 문 6개 (+1)
        STA    door_left                ; A105 b728c5
door_take
        DEC    door_left                ; A108 7a28c5   문 하나를 센다
        BEQ    door_ret                 ; A10B 2709     이번 순회 끝
        LDY    ,X++                     ; A10D 10ae81   문 기록의 "열림" 바이트를 가리킨다
        STX    door_list_ptr            ; A110 bf28c9   이어서 볼 자리를 기억
        JMP    door_dispatch            ; A113 7ea117   문 번호별 처리로
door_ret
        RTS                             ; A116 39

* ---- door_dispatch: 문 번호(기록 +0)별로 자리와 사건을 정한다
* 문마다 하는 일은 같다. 닫혀 있으면 그 문에서 시작한 사건을 치우고, 열려 있으면 다음 값을 정해 사건으로 간다.
* trap_x/y = 때리는 것에 맞는 범위의 중심, X = 나올 것의 좌표(상위 X, 하위 Y), B = 문 번호.
* 이미 이 문에서 사건이 시작됐으면 같은 사건을 계속하고, 아니면 door_pick_event에서 고른다.
door_dispatch
        LDA    <<-1,Y                   ; A117 a63f     문 번호
        CMPA   #$04                     ; A119 8104     문 4
        BNE    door7                    ; A11B 2668     문 4가 아니다
        LDA    ,Y                       ; A11D a6a4     열려 있는가
        BNE    door4_open               ; A11F 2641     열림
        LDA    obj4_door                ; A121 b62cf5   문 4가 닫혔다. 여기서 인물이 나왔었는가
        CMPA   #$04                     ; A124 8104
        BEQ    door_clear_bonus         ; A126 271e     인물을 치운다
        LDA    obj5_door                ; A128 b62d2d   여기서 나쁜 사건이 났었는가
        CMPA   #$04                     ; A12B 8104
        BNE    door_next                ; A12D 26b9     아니면 다음 문
door_clear_trap
        LDD    #$0000                   ; A12F cc0000   나쁜 사건을 모두 지운다
        STA    obj5_on                  ; A132 b72d18   스프라이트 끔
        STA    trap_delay               ; A135 b728eb   문 $15의 지연 카운터
        STA    obj5_active              ; A138 b72d2a   다음에 새로 시작하게 한다
        STD    obj5_door                ; A13B fd2d2d   문 번호와 시도 횟수
        STD    obj5_out                 ; A13E fd2d2f   튀어나옴 표시와 시간
        STD    obj5_shake               ; A141 fd2d31   떨림과 맞힘 표시
        BRA    door_next                ; A144 20a2     다음 문으로
door_clear_bonus
        CLRA                            ; A146 4f       인물 사건을 모두 지운다
        CLRB                            ; A147 5f
        STA    trap_delay               ; A148 b728eb   문 $15의 지연 카운터
        STA    obj4_on                  ; A14B b72ce0   인물 끔
        STA    obj4_timer               ; A14E b72cf2   시간을 처음으로
        STD    obj4_door                ; A151 fd2cf5   문 번호와 자리 정함 표시
        STA    obj6_on                  ; A154 b72d50   두 번째 물체도 끔
        STA    obj6_on2                 ; A157 b72d78   두 번째 물체의 위쪽
        STA    obj8_on                  ; A15A b72dc0   ? 복도에서 obj8을 켜는 곳은 이 구획에 없다
        STA    obj8_on2                 ; A15D b72de8
        BRA    door_next                ; A160 2086     다음 문으로
door4_open
        LDX    #$66A4                   ; A162 8e66a4   맞는 범위의 중심: X = $66, Y = $A4
        STX    trap_x                   ; A165 bf28d2   때리는 사건에서 쓴다
        LDX    #$6AA8                   ; A168 8e6aa8   나올 자리: X = $6A, Y = $A8 (주소가 아니라 좌표)
        LDD    #$A404                   ; A16B cca404   A는 읽는 곳이 없고 B = 문 번호
        STA    <tmp_50                  ; A16E 9750     이 값은 다시 쓰이지 않는다
        LDA    obj4_door                ; A170 b62cf5   이 문의 인물 사건이 진행 중인가
        CMPA   #$04                     ; A173 8104
        LBEQ   door_bonus_event         ; A175 10270272 계속한다
        LDA    obj5_door                ; A179 b62d2d   이 문의 나쁜 사건이 진행 중인가
        CMPA   #$04                     ; A17C 8104
        LBEQ   door_trap_event          ; A17E 10270309 계속한다
        LBRA   door_pick_event          ; A182 160243   새로 고른다
door7   CMPA   #$07                     ; A185 8107     문 7
        BNE    door9                    ; A187 2639     문 7이 아니다
        LDA    ,Y                       ; A189 a6a4
        BNE    door7_open               ; A18B 2612     열림
        LDA    obj4_door                ; A18D b62cf5   문 7이 닫혔다
        CMPA   #$07                     ; A190 8107
        BEQ    door_clear_bonus         ; A192 27b2     인물을 치운다
        LDA    obj5_door                ; A194 b62d2d   여기서 나쁜 사건이 났었는가
        CMPA   #$07                     ; A197 8107
        LBNE   door_next                ; A199 1026ff4b 다음 문
        BRA    door_clear_trap          ; A19D 2090     나쁜 사건을 치운다
door7_open
        LDX    #$665C                   ; A19F 8e665c   맞는 범위: X = $66, Y = $5C (주소가 아니라 좌표)
        STX    trap_x                   ; A1A2 bf28d2   때리는 사건에서 쓴다
        LDX    #$6B60                   ; A1A5 8e6b60   나올 자리: X = $6B, Y = $60 (주소가 아니라 좌표)
        LDD    #$5C07                   ; A1A8 cc5c07   B = 문 번호 7
        STA    <tmp_50                  ; A1AB 9750
        LDA    obj4_door                ; A1AD b62cf5
        CMPA   #$07                     ; A1B0 8107
        LBEQ   door_bonus_event         ; A1B2 10270235 인물 사건을 계속
        LDA    obj5_door                ; A1B6 b62d2d
        CMPA   #$07                     ; A1B9 8107
        LBEQ   door_trap_event          ; A1BB 102702cc 나쁜 사건을 계속
        LBRA   door_pick_event          ; A1BF 160206   새로 고른다
door9   CMPA   #$09                     ; A1C2 8109     문 9
        BNE    door10                   ; A1C4 263c     문 9가 아니다
        LDA    ,Y                       ; A1C6 a6a4
        BNE    door9_open               ; A1C8 2615     열림
        LDA    obj4_door                ; A1CA b62cf5   여기서 인물이 나왔었는가
        CMPA   #$09                     ; A1CD 8109
        LBEQ   door_clear_bonus         ; A1CF 1027ff73 닫혔으니 인물을 치운다
        LDA    obj5_door                ; A1D3 b62d2d   여기서 나쁜 사건이 났었는가
        CMPA   #$09                     ; A1D6 8109
        LBNE   door_next                ; A1D8 1026ff0c 다음 문
        LBRA   door_clear_trap          ; A1DC 16ff50   나쁜 사건을 치운다
door9_open
        LDX    #$D65C                   ; A1DF 8ed65c   맞는 범위: X = $D6, Y = $5C (좌표)
        STX    trap_x                   ; A1E2 bf28d2   때리는 사건에서 쓴다
        LDX    #$DB60                   ; A1E5 8edb60   나올 자리: X = $DB, Y = $60 (좌표)
        LDD    #$5C09                   ; A1E8 cc5c09   B = 문 번호 9
        STA    <tmp_50                  ; A1EB 9750
        LDA    obj4_door                ; A1ED b62cf5
        CMPA   #$09                     ; A1F0 8109
        LBEQ   door_bonus_event         ; A1F2 102701f5 인물 사건을 계속
        LDA    obj5_door                ; A1F6 b62d2d
        CMPA   #$09                     ; A1F9 8109
        LBEQ   door_trap_event          ; A1FB 1027028c 나쁜 사건을 계속
        LBRA   door_pick_event          ; A1FF 1601c6   새로 고른다
door10  CMPA   #$0A                     ; A202 810a     문 $0A
        BNE    door12                   ; A204 2621     문 $0A가 아니다
        LDA    ,Y                       ; A206 a6a4
        BNE    door10_open              ; A208 2615     열림
        LDA    obj4_door                ; A20A b62cf5
        CMPA   #$0A                     ; A20D 810a
        LBEQ   door_clear_bonus         ; A20F 1027ff33 닫혔으니 치운다. 이 문에서는 인물이 나오지 않는다
        LDA    obj5_door                ; A213 b62d2d   여기서 물건을 보여주고 있었는가
        CMPA   #$0A                     ; A216 810a
        LBNE   door_next                ; A218 1026fecc 다음 문
        LBRA   door_clear_trap          ; A21C 16ff10   보여주던 물건을 치운다
door10_open
        LDX    #$2818                   ; A21F 8e2818   물건을 보여줄 자리: X = $28, Y = $18 (RAM 주소가 아니라 좌표)
        LDB    #$0A                     ; A222 c60a     문 번호
        LBRA   door_item_event          ; A224 16039d   이 문 뒤에는 항상 물건이 있다
door12  CMPA   #$0C                     ; A227 810c     문 $0C
        BNE    door13                   ; A229 263c     문 $0C가 아니다
        LDA    ,Y                       ; A22B a6a4
        BNE    door12_open              ; A22D 2615     열림
        LDA    obj4_door                ; A22F b62cf5   여기서 인물이 나왔었는가
        CMPA   #$0C                     ; A232 810c
        LBEQ   door_clear_bonus         ; A234 1027ff0e 닫혔으니 인물을 치운다
        LDA    obj5_door                ; A238 b62d2d
        CMPA   #$0C                     ; A23B 810c
        LBNE   door_next                ; A23D 1026fea7 다음 문
        LBRA   door_clear_trap          ; A241 16feeb   나쁜 사건을 치운다
door12_open
        LDX    #$D614                   ; A244 8ed614   맞는 범위: X = $D6, Y = $14 (좌표)
        STX    trap_x                   ; A247 bf28d2   때리는 사건에서 쓴다
        LDX    #$DB18                   ; A24A 8edb18   나올 자리: X = $DB, Y = $18 (좌표)
        LDD    #$140C                   ; A24D cc140c   B = 문 번호 $0C
        STA    <tmp_50                  ; A250 9750
        LDA    obj4_door                ; A252 b62cf5
        CMPA   #$0C                     ; A255 810c
        LBEQ   door_bonus_event         ; A257 10270190 인물 사건을 계속
        LDA    obj5_door                ; A25B b62d2d
        CMPA   #$0C                     ; A25E 810c
        LBEQ   door_trap_event          ; A260 10270227 나쁜 사건을 계속
        LBRA   door_pick_event          ; A264 160161   새로 고른다
door13  CMPA   #$0D                     ; A267 810d     문 $0D
        BNE    door15                   ; A269 263c     문 $0D가 아니다. 여기부터는 방 3의 문
        LDA    ,Y                       ; A26B a6a4
        BNE    door13_open              ; A26D 2615     열림
        LDA    obj4_door                ; A26F b62cf5   여기서 인물이 나왔었는가
        CMPA   #$0D                     ; A272 810d
        LBEQ   door_clear_bonus         ; A274 1027fece 닫혔으니 인물을 치운다
        LDA    obj5_door                ; A278 b62d2d
        CMPA   #$0D                     ; A27B 810d
        LBNE   door_next                ; A27D 1026fe67 다음 문
        LBRA   door_clear_trap          ; A281 16feab   나쁜 사건을 치운다
door13_open
        LDX    #$22A4                   ; A284 8e22a4   맞는 범위: X = $22, Y = $A4
        STX    trap_x                   ; A287 bf28d2   때리는 사건에서 쓴다
        LDX    #$26A8                   ; A28A 8e26a8   나올 자리: X = $26, Y = $A8
        LDD    #$A40D                   ; A28D cca40d   B = 문 번호 $0D
        STA    <tmp_50                  ; A290 9750
        LDA    obj4_door                ; A292 b62cf5
        CMPA   #$0D                     ; A295 810d
        LBEQ   door_bonus_event         ; A297 10270150 인물 사건을 계속
        LDA    obj5_door                ; A29B b62d2d
        CMPA   #$0D                     ; A29E 810d
        LBEQ   door_trap_event          ; A2A0 102701e7 나쁜 사건을 계속
        LBRA   door_pick_event          ; A2A4 160121   새로 고른다
door15  CMPA   #$0F                     ; A2A7 810f     문 $0F
        BNE    door17                   ; A2A9 263c     문 $0F가 아니다
        LDA    ,Y                       ; A2AB a6a4
        BNE    door15_open              ; A2AD 2615     열림
        LDA    obj4_door                ; A2AF b62cf5   여기서 인물이 나왔었는가
        CMPA   #$0F                     ; A2B2 810f
        LBEQ   door_clear_bonus         ; A2B4 1027fe8e 닫혔으니 인물을 치운다
        LDA    obj5_door                ; A2B8 b62d2d
        CMPA   #$0F                     ; A2BB 810f
        LBNE   door_next                ; A2BD 1026fe27 다음 문
        LBRA   door_clear_trap          ; A2C1 16fe6b   나쁜 사건을 치운다
door15_open
        LDX    #$92A4                   ; A2C4 8e92a4   맞는 범위: X = $92, Y = $A4
        STX    trap_x                   ; A2C7 bf28d2   때리는 사건에서 쓴다
        LDX    #$96A8                   ; A2CA 8e96a8   나올 자리: X = $96, Y = $A8
        LDD    #$A40F                   ; A2CD cca40f   B = 문 번호 $0F
        STA    <tmp_50                  ; A2D0 9750
        LDA    obj4_door                ; A2D2 b62cf5
        CMPA   #$0F                     ; A2D5 810f
        LBEQ   door_bonus_event         ; A2D7 10270110 인물 사건을 계속
        LDA    obj5_door                ; A2DB b62d2d
        CMPA   #$0F                     ; A2DE 810f
        LBEQ   door_trap_event          ; A2E0 102701a7 나쁜 사건을 계속
        LBRA   door_pick_event          ; A2E4 1600e1   새로 고른다
door17  CMPA   #$11                     ; A2E7 8111     문 $11
        BNE    door18                   ; A2E9 263c     문 $11이 아니다
        LDA    ,Y                       ; A2EB a6a4
        BNE    door17_open              ; A2ED 2615     열림
        LDA    obj4_door                ; A2EF b62cf5   여기서 인물이 나왔었는가
        CMPA   #$11                     ; A2F2 8111
        LBEQ   door_clear_bonus         ; A2F4 1027fe4e 닫혔으니 인물을 치운다
        LDA    obj5_door                ; A2F8 b62d2d
        CMPA   #$11                     ; A2FB 8111
        LBNE   door_next                ; A2FD 1026fde7 다음 문
        LBRA   door_clear_trap          ; A301 16fe2b   나쁜 사건을 치운다
door17_open
        LDX    #$5A5C                   ; A304 8e5a5c   맞는 범위: X = $5A, Y = $5C
        STX    trap_x                   ; A307 bf28d2   때리는 사건에서 쓴다
        LDX    #$5F60                   ; A30A 8e5f60   나올 자리: X = $5F, Y = $60
        LDD    #$5C11                   ; A30D cc5c11   B = 문 번호 $11
        STA    <tmp_50                  ; A310 9750
        LDA    obj4_door                ; A312 b62cf5
        CMPA   #$11                     ; A315 8111
        LBEQ   door_bonus_event         ; A317 102700d0 인물 사건을 계속
        LDA    obj5_door                ; A31B b62d2d
        CMPA   #$11                     ; A31E 8111
        LBEQ   door_trap_event          ; A320 10270167 나쁜 사건을 계속
        LBRA   door_pick_event          ; A324 1600a1   새로 고른다
door18  CMPA   #$12                     ; A327 8112     문 $12
        BNE    door20                   ; A329 2621     문 $12가 아니다
        LDA    ,Y                       ; A32B a6a4
        BNE    door18_open              ; A32D 2615     열림
        LDA    obj4_door                ; A32F b62cf5
        CMPA   #$12                     ; A332 8112
        LBEQ   door_clear_bonus         ; A334 1027fe0e 닫혔으니 치운다. 이 문에서는 인물이 나오지 않는다
door18_closed
        LDA    obj5_door                ; A338 b62d2d   여기서 물건을 보여주고 있었는가
        CMPA   #$12                     ; A33B 8112
        LBNE   door_next                ; A33D 1026fda7 다음 문
        LBRA   door_clear_trap          ; A341 16fdeb   보여주던 물건을 치운다
door18_open
        LDX    #$D860                   ; A344 8ed860   물건을 보여줄 자리: X = $D8, Y = $60 (좌표)
        LDB    #$12                     ; A347 c612
        LBRA   door_item_event          ; A349 160278   이 문 뒤에는 항상 물건이 있다
door20  CMPA   #$14                     ; A34C 8114     문 $14
        BNE    door21                   ; A34E 263a     문 $14가 아니다
        LDA    ,Y                       ; A350 a6a4
        BNE    door20_open              ; A352 2615     열림
        LDA    obj4_door                ; A354 b62cf5   여기서 인물이 나왔었는가
        CMPA   #$14                     ; A357 8114
        LBEQ   door_clear_bonus         ; A359 1027fde9 닫혔으니 인물을 치운다
        LDA    obj5_door                ; A35D b62d2d
        CMPA   #$14                     ; A360 8114
        LBNE   door_next                ; A362 1026fd82 다음 문
        LBRA   door_clear_trap          ; A366 16fdc6   나쁜 사건을 치운다
door20_open
        LDX    #$5A14                   ; A369 8e5a14   맞는 범위: X = $5A, Y = $14
        STX    trap_x                   ; A36C bf28d2   때리는 사건에서 쓴다
        LDX    #$5F18                   ; A36F 8e5f18   나올 자리: X = $5F, Y = $18
        LDD    #$1414                   ; A372 cc1414   B = 문 번호 $14
        STA    <tmp_50                  ; A375 9750
        LDA    obj4_door                ; A377 b62cf5
        CMPA   #$14                     ; A37A 8114
        BEQ    door_bonus_event         ; A37C 276d     인물 사건을 계속
        LDA    obj5_door                ; A37E b62d2d
        CMPA   #$14                     ; A381 8114
        LBEQ   door_trap_event          ; A383 10270104 나쁜 사건을 계속
        BRA    door_pick_event          ; A387 203f     새로 고른다
        RTS                             ; A389 39       실행되지 않는다
door21  CMPA   #$15                     ; A38A 8115     문 $15
        BNE    loc_A3C7                 ; A38C 2639     목록에 없는 번호는 무시
        LDA    ,Y                       ; A38E a6a4
        BNE    door21_open              ; A390 2615     열림
        LDA    obj4_door                ; A392 b62cf5   여기서 인물이 나왔었는가
        CMPA   #$15                     ; A395 8115
        LBEQ   door_clear_bonus         ; A397 1027fdab 닫혔으니 인물을 치운다
        LDA    obj5_door                ; A39B b62d2d
        CMPA   #$15                     ; A39E 8115
        LBNE   door_next                ; A3A0 1026fd44 다음 문
        LBRA   door_clear_trap          ; A3A4 16fd88   나쁜 사건을 치운다
door21_open
        LDX    #$9414                   ; A3A7 8e9414   맞는 범위: X = $94, Y = $14
        STX    trap_x                   ; A3AA bf28d2   때리는 사건에서 쓴다
        LDX    #$9618                   ; A3AD 8e9618   나올 자리: X = $96, Y = $18 (주소가 아니라 좌표)
        LDD    #$1515                   ; A3B0 cc1515   B = 문 번호 $15
        STA    <tmp_50                  ; A3B3 9750
        LDA    obj4_door                ; A3B5 b62cf5
        CMPA   #$15                     ; A3B8 8115
        BEQ    door_bonus_event         ; A3BA 272f     인물 사건을 계속
        LDA    obj5_door                ; A3BC b62d2d
        CMPA   #$15                     ; A3BF 8115
        LBEQ   door_trap_event          ; A3C1 102700c6 나쁜 사건을 계속
        BRA    door_pick_event          ; A3C5 2001     새로 고른다
loc_A3C7
        RTS                             ; A3C7 39       목록 밖의 문

* ---- door_pick_event: 막 열린 문 뒤에 무엇이 있을지 고른다
* 난수 대신 매 프레임 도는 door_dice를 쓴다. 1-4는 나쁜 사건, 5는 5000점 인물.
* 0이면 이번 프레임은 아무 일도 없고, 문이 아직 열려 있으면 다음에 다시 고른다.
door_pick_event
        LDA    door_dice                ; A3C8 b628d5   0-5 중 하나
        CMPA   #$01                     ; A3CB 8101
        LBEQ   door_trap_event          ; A3CD 102700ba 1: 나쁜 사건
        CMPA   #$02                     ; A3D1 8102
        LBEQ   door_trap_event          ; A3D3 102700b4 2: 나쁜 사건
        CMPA   #$03                     ; A3D7 8103
        LBEQ   door_trap_event          ; A3D9 102700ae 3: 나쁜 사건
        CMPA   #$04                     ; A3DD 8104
        LBEQ   door_trap_event          ; A3DF 102700a8 4: 나쁜 사건
        CMPA   #$05                     ; A3E3 8105
        BEQ    door_bonus_event         ; A3E5 2704     5: 인물이 나온다
        CLR    door_dice                ; A3E7 7f28d5   0: 이번에는 고르지 않는다
        RTS                             ; A3EA 39       문이 열려 있으면 다음에 다시 고른다

* ---- door_bonus_event: 문에서 인물이 나와 5000점을 준다. 복도마다 한 번뿐이다
* X = 나올 좌표, B = 문 번호. 16프레임 뒤 점수를 주고 32프레임이 지나면 사라진다.
door_bonus_event
        LDA    door_bonus_done          ; A3EB b628d4
        BNE    bonus_step               ; A3EE 262c     이미 점수를 준 뒤에는 자리를 새로 잡지 않는다
        LDA    obj4_placed              ; A3F0 b62cf6
        BNE    bonus_step               ; A3F3 2627     자리를 이미 정했다
        STB    obj4_door                ; A3F5 f72cf5   어느 문의 사건인지 기억
        TFR    X,D                      ; A3F8 1f10     A = X좌표, B = Y좌표
        STA    obj4_x                   ; A3FA b72ce4   아래쪽 스프라이트
        STA    obj4_x2                  ; A3FD b72d0c   위쪽 스프라이트도 같은 X
        STB    obj4_y                   ; A400 f72ce6   아래쪽 스프라이트의 높이
        ADDB   #$10                     ; A403 cb10     16픽셀 위
        STB    obj4_y2                  ; A405 f72d0e
        LDU    #$3B70                   ; A408 ce3b70   아래 타일 $3B, 속성 $70 (주소가 아니라 값)
        STU    obj4_tile                ; A40B ff2ce8   타일과 속성을 한꺼번에
        LDU    #$3370                   ; A40E ce3370   위 타일 $33, 속성 $70 (주소가 아니라 값)
        STU    obj4_tile2               ; A411 ff2d10
        LDA    obj6_on                  ; A414 b62d50
        BNE    bonus_step               ; A417 2603     두 번째 물체가 남아 있으면 다음 프레임에 다시 정한다
        INC    obj4_placed              ; A419 7c2cf6   자리 정함
bonus_step
        INC    obj4_timer               ; A41C 7c2cf2   나온 뒤의 시간
        LDA    obj4_timer               ; A41F b62cf2
        CMPA   #$20                     ; A422 8120     32프레임까지 보인다
        BHI    bonus_hide               ; A424 2251     끝났다
        LDA    door_bonus_done          ; A426 b628d4   점수를 준 뒤인가
        BNE    bonus_ret                ; A429 265f     점수를 이미 주었으면 그대로 서 있는다
        LDA    #$01                     ; A42B 8601     인물을 보이게 한다
        STA    obj4_on                  ; A42D b72ce0
        STA    obj4_on2                 ; A430 b72d08   위쪽 스프라이트도
        LDA    obj4_timer               ; A433 b62cf2
        CMPA   #$10                     ; A436 8110     16프레임째에
        BNE    bonus_ret                ; A438 2650     아직
        TFR    X,D                      ; A43A 1f10
        ADDD   #$0820                   ; A43C c30820   두 번째 물체는 8픽셀 오른쪽, 32픽셀 위
        STA    obj6_x                   ; A43F b72d54   두 번째 물체의 자리
        STB    obj6_y                   ; A442 f72d56
        SUBA   #$07                     ; A445 8007     점수는 그보다 7픽셀 왼쪽에
        STD    <tmp_50                  ; A447 dd50     점수 좌표를 잠시 보관
        LDA    obj6_on                  ; A449 b62d50
        BNE    bonus_ret                ; A44C 263c     이미 나와 있다
        LDU    <tmp_50                  ; A44E de50     점수를 띄울 좌표
        LDA    #$07                     ; A450 8607     5000점
        JSR    award_points             ; A452 bd96d8   점수 스프라이트를 띄우고 점수를 더한다
        JSR    snd_door_bonus           ; A455 bdbd87   효과음 $21
        INC    door_bonus_done          ; A458 7c28d4   이 복도에서는 다시 주지 않는다
        LDD    #$6F30                   ; A45B cc6f30   두 번째 물체의 타일 $6F, 속성 $30
        STA    obj6_tile                ; A45E b72d58
        STB    obj6_attr                ; A461 f72d59   색
        LDA    #$01                     ; A464 8601
        STA    obj6_on                  ; A466 b72d50   두 번째 물체를 켠다
        LDU    #$3D70                   ; A469 ce3d70   인물의 자세를 바꾼다: 아래 타일 $3D (주소가 아니라 값)
        STU    obj4_tile                ; A46C ff2ce8
        LDU    #$3570                   ; A46F ce3570   위 타일 $35 (주소가 아니라 값)
        STU    obj4_tile2               ; A472 ff2d10   위쪽 스프라이트도 바꾼다
        BRA    bonus_step               ; A475 20a5     한 번 더 세고 끝난다
bonus_hide
        CLRA                            ; A477 4f
        CLRB                            ; A478 5f
        STA    obj6_on                  ; A479 b72d50   두 번째 물체 끔
        STB    obj4_on                  ; A47C f72ce0   인물 끔
        STA    obj4_on2                 ; A47F b72d08
        LDA    door_bonus_done          ; A482 b628d4
        BNE    bonus_ret                ; A485 2603     이미 끝난 것으로 되어 있다
        INC    door_bonus_done          ; A487 7c28d4   점수를 주지 못했어도 다시 나오지 않는다
bonus_ret
        RTS                             ; A48A 39

* ---- door_trap_event: 문 뒤에서 무언가 튀어나와 가까이 있는 주인공을 때린다
* X = 나올 좌표, B = 문 번호, trap_x/y = 맞는 범위. 첫 프레임에 자리를 잡고, 다음 프레임에 튀어나와 $40프레임 동안 떤다.
door_trap_event
        CMPB   #$15                     ; A48B c115     문 $15만
        BNE    trap_start               ; A48D 260b
        INC    trap_delay               ; A48F 7c28eb   5프레임 늦게 나온다
        LDA    trap_delay               ; A492 b628eb
        CMPA   #$05                     ; A495 8105
        BHI    trap_start               ; A497 2201     이제 나온다
        RTS                             ; A499 39       아직 기다린다
trap_start
        CLR    obj4_on                  ; A49A 7f2ce0   인물 객체를 끈다
        LDA    obj5_active              ; A49D b62d2a
        BNE    trap_hit                 ; A4A0 265c     이미 나왔다
        INC    trap_side                ; A4A2 7c28d9   좌우 모습을 정할 횟수
        STB    obj5_door                ; A4A5 f72d2d   어느 문의 사건인지 기억
        INC    obj5_tries               ; A4A8 7c2d2e   준비 횟수
        LDA    obj5_tries               ; A4AB b62d2e
        CMPA   #$0B                     ; A4AE 810b     ? 11번째 준비에서만 자리 잡기를 건너뛴다. 까닭 미확인
        BEQ    trap_hit                 ; A4B0 274c
        TFR    X,D                      ; A4B2 1f10     A = X좌표, B = Y좌표
        ADDA   #$FE                     ; A4B4 8bfe     반대쪽 모습: 2픽셀 왼쪽
        ADDB   #$0B                     ; A4B6 cb0b     11픽셀 위
        STA    obj5_x                   ; A4B8 b72d1c
        STB    obj5_y                   ; A4BB f72d1e
        LDY    #$1C50                   ; A4BE 108e1c50 첫 회의 타일 $1C, 속성 $50
        LDA    <loops_done              ; A4C2 9683     첫 회인지 확인
        BEQ    trap_side_pick           ; A4C4 2704
        LDY    #$EF10                   ; A4C6 108eef10 2회째부터는 타일 $EF, 속성 $10 (주소가 아니라 값)
trap_side_pick
        LDB    trap_side                ; A4CA f628d9
        ANDB   #$03                     ; A4CD c403     네 번에 한 번만 반대쪽 모습
        BEQ    trap_show                ; A4CF 2718
        TFR    X,D                      ; A4D1 1f10
        ADDA   #$04                     ; A4D3 8b04     보통 모습: 4픽셀 오른쪽
        ADDB   #$0B                     ; A4D5 cb0b
        STA    obj5_x                   ; A4D7 b72d1c
        STB    obj5_y                   ; A4DA f72d1e
        LDY    #$1C70                   ; A4DD 108e1c70 같은 타일을 뒤집은 속성 $70
        LDA    <loops_done              ; A4E1 9683     첫 회인지 확인
        BEQ    trap_show                ; A4E3 2704
        LDY    #$EF30                   ; A4E5 108eef30 2회째부터는 타일 $EF, 속성 $30 (주소가 아니라 값)
trap_show
        STY    obj5_tile                ; A4E9 10bf2d20
        LDA    obj5_on                  ; A4ED b62d18
        BNE    trap_begin               ; A4F0 2603     이미 보이면 소리를 다시 내지 않는다
        JSR    snd_door_trap            ; A4F2 bdbd8c   튀어나오는 소리 $22
trap_begin
        LDA    #$01                     ; A4F5 8601
        STA    obj5_on                  ; A4F7 b72d18   보이게 한다
        STA    obj5_active              ; A4FA b72d2a   다음 프레임부터 때리는 단계
        RTS                             ; A4FD 39       때리는 단계는 다음 프레임부터
trap_hit
        LDA    obj5_out                 ; A4FE b62d2f
        BNE    trap_check               ; A501 2617     이미 뻗은 상태
        LDA    #$01                     ; A503 8601     한 번만 자리를 옮긴다
        STA    obj5_out                 ; A505 b72d2f
        LDA    obj5_x                   ; A508 b62d1c   현재 X좌표
        ADDA   #$0D                     ; A50B 8b0d     반대쪽 모습은 13픽셀 오른쪽으로
        LDB    trap_side                ; A50D f628d9
        ANDB   #$03                     ; A510 c403
        BEQ    trap_reach               ; A512 2702     반대쪽 모습이다
        SUBA   #$16                     ; A514 8016     보통 모습은 9픽셀 왼쪽으로 (13 - 22)
trap_reach
        STA    obj5_x                   ; A516 b72d1c
        RTS                             ; A519 39       이번 프레임은 자리만 옮긴다
trap_check
        LDA    obj5_hit                 ; A51A b62d32
        BNE    trap_anim                ; A51D 263d     이미 맞혔으면 다시 검사하지 않는다
        LDX    #obj0_ix                 ; A51F 8e2c10
        LDA    trap_x                   ; A522 b628d2   맞는 범위의 중심 X
        LDB    trap_side                ; A525 f628d9
        ANDB   #$03                     ; A528 c403     보통 모습이면 그대로
        BNE    trap_check_x             ; A52A 2602
        ADDA   #$0A                     ; A52C 8b0a     반대쪽 모습이면 범위도 10픽셀 오른쪽
trap_check_x
        SUBA   <<-$0C,X                 ; A52E a014     주인공과의 X 차이
        ADDA   #$0D                     ; A530 8b0d     범위의 시작을 0으로
        CMPA   #$17                     ; A532 8117     -13..+10
        BHI    trap_anim                ; A534 2226     빗나감
        LDA    trap_y                   ; A536 b628d3   맞는 범위의 중심 Y
        SUBA   <<-$0A,X                 ; A539 a016     주인공과의 Y 차이
        ADDA   #$0B                     ; A53B 8b0b     범위의 시작을 0으로
        CMPA   #$13                     ; A53D 8113     -11..+8
        BHI    trap_anim                ; A53F 221b     빗나감
        JSR    snd_player_down          ; A541 bdbd41   맞는 소리 $13
        LDU    #obj5_on                 ; A544 ce2d18   때린 객체를 주인공에게 알린다
        STU    obj0_hitter              ; A547 ff2c16
        LDB    #$01                     ; A54A c601     ? B는 바로 다음에 쓰이지 않는다
        LDA    #$06                     ; A54C 8606     주인공 동작 6 = 맞음
        STA    obj0_state               ; A54E b72c01
        LDA    #$01                     ; A551 8601     한 사건에 한 번만 맞힌다
        STA    obj5_hit                 ; A553 b72d32
        LDD    #$0100                   ; A556 cc0100   ? $31F0 = 1, $31F1 = 0. 맞은 연출의 초기값으로 보인다
        STD    caught_side              ; A559 fd31f0   두 바이트를 함께 쓴다
trap_anim
        LDY    #$1450                   ; A55C 108e1450 뻗은 모습: 타일 $14, 속성 $50
        LDA    <loops_done              ; A560 9683
        BEQ    trap_anim_side           ; A562 2704
        LDY    #$F510                   ; A564 108ef510 2회째부터는 타일 $F5, 속성 $10 (주소가 아니라 값)
trap_anim_side
        LDB    trap_side                ; A568 f628d9
        ANDB   #$03                     ; A56B c403
        BEQ    trap_shake               ; A56D 270c     반대쪽 모습이다
        LDY    #$1470                   ; A56F 108e1470 뒤집은 속성 $70
        LDA    <loops_done              ; A573 9683
        BEQ    trap_shake               ; A575 2704
        LDY    #$F530                   ; A577 108ef530 2회째부터는 타일 $F5, 속성 $30 (주소가 아니라 값)
trap_shake
        STY    obj5_tile                ; A57B 10bf2d20 타일과 속성을 쓴다
        LDA    obj5_time                ; A57F b62d30
        CMPA   #$40                     ; A582 8140     $40프레임이 지나면 끝
        BEQ    trap_end                 ; A584 2723
        INC    obj5_time                ; A586 7c2d30   뻗은 시간
        INC    obj5_shake               ; A589 7c2d31   떨림 주기 4프레임
        LDA    obj5_shake               ; A58C b62d31
        CMPA   #$02                     ; A58F 8102
        BEQ    trap_left                ; A591 2705     두 번째 프레임에 왼쪽으로
        CMPA   #$04                     ; A593 8104
        BEQ    trap_right               ; A595 2708     네 번째 프레임에 되돌린다
        RTS                             ; A597 39       나머지 프레임은 그대로
trap_left
        DEC    obj5_x                   ; A598 7a2d1c   2픽셀 왼쪽
        DEC    obj5_x                   ; A59B 7a2d1c
        RTS                             ; A59E 39
trap_right
        INC    obj5_x                   ; A59F 7c2d1c   2픽셀 오른쪽
        INC    obj5_x                   ; A5A2 7c2d1c
        CLR    obj5_shake               ; A5A5 7f2d31   주기를 다시 시작
        RTS                             ; A5A8 39
trap_end
        CLRA                            ; A5A9 4f
        CLRB                            ; A5AA 5f
        STA    trap_delay               ; A5AB b728eb   문 $15의 지연도 다시
        STD    obj5_tile                ; A5AE fd2d20   타일을 지운다
        STA    obj5_active              ; A5B1 b72d2a   문이 계속 열려 있으면 같은 사건을 다시 시작한다
        STA    obj5_on                  ; A5B4 b72d18   스프라이트 끔
        STA    obj5_hit                 ; A5B7 b72d32
        STD    obj5_out                 ; A5BA fd2d2f   튀어나옴 표시와 시간을 지운다
        STA    obj0_state               ; A5BD b72c01   주인공을 보통 동작 0으로 풀어 준다
        STD    obj0_hitter              ; A5C0 fd2c16   때린 객체 기록을 지운다
        RTS                             ; A5C3 39

* ---- door_item_event: 문 $0A(방 1)와 $12(방 3) 뒤의 물건을 보여주고 1000점을 준다
* X = 물건 좌표, B = 문 번호. 방마다 한 번뿐이다. 물건은 32프레임 가까이 보인 뒤 사라진다.
door_item_event
        LDA    <stage                   ; A5C4 9671
        CMPA   #$01                     ; A5C6 8101
        BEQ    item_hall1               ; A5C8 2706     방 1
        LDA    <door_item_done3         ; A5CA 9699     방 3의 물건
        BNE    item_ret                 ; A5CC 2661     이미 끝났다
        BRA    item_start               ; A5CE 2004     아직이면 보여준다
item_hall1
        LDA    <door_item_done1         ; A5D0 969a     방 1의 물건
        BNE    item_ret                 ; A5D2 265b     이미 끝났다
item_start
        LDA    obj5_active              ; A5D4 b62d2a
        BNE    item_wait                ; A5D7 263a     이미 보이고 있다
        STB    obj5_door                ; A5D9 f72d2d   어느 문인지 기억
        TFR    X,D                      ; A5DC 1f10     A = X좌표, B = Y좌표
        STA    obj5_x                   ; A5DE b72d1c
        STB    obj5_y                   ; A5E1 f72d1e
        LDY    #$4470                   ; A5E4 108e4470 첫 회의 타일 $44, 속성 $70
        LDA    <loops_done              ; A5E8 9683     첫 회인지 확인
        BEQ    item_show                ; A5EA 2704
        LDY    #$4570                   ; A5EC 108e4570 2회째부터는 타일 $45
item_show
        STY    obj5_tile                ; A5F0 10bf2d20
        LDA    door_item_got            ; A5F4 b628e9
        BNE    item_on                  ; A5F7 260e     점수는 한 번만
        JSR    snd_pickup               ; A5F9 bdbdb9   물건을 줍는 소리 $2B
        TFR    X,D                      ; A5FC 1f10
        ADDB   #$10                     ; A5FE cb10     점수는 16픽셀 위에
        TFR    D,U                      ; A600 1f03
        LDA    #$04                     ; A602 8604     1000점
        JSR    award_points             ; A604 bd96d8   점수 스프라이트를 띄우고 점수를 더한다
item_on LDA    #$01                     ; A607 8601
        STA    obj5_on                  ; A609 b72d18   보이게 한다
        STA    obj5_active              ; A60C b72d2a   시간을 세기 시작
        STA    door_item_got            ; A60F b728e9   점수를 주었다
        RTS                             ; A612 39
item_wait
        INC    obj5_active              ; A613 7c2d2a   보인 시간
        LDA    obj5_active              ; A616 b62d2a
        CMPA   #$20                     ; A619 8120     $20이 될 때까지 보인다
        BNE    item_ret                 ; A61B 2612
        LDA    <stage                   ; A61D 9671     방별로 끝났다고 기록
        CMPA   #$01                     ; A61F 8101
        BNE    item_done3               ; A621 2604
        STA    <door_item_done1         ; A623 979a     방 1 (A = 1)
        BRA    item_hide                ; A625 2002
item_done3
        STA    <door_item_done3         ; A627 9799     방 3 (A = 3)
item_hide
        CLR    obj5_on                  ; A629 7f2d18   물건을 없앤다
        CLR    obj5_active              ; A62C 7f2d2a
item_ret
        RTS                             ; A62F 39

* ---- draw_hall_marker: 복도에서 깜박이는 표시 하나를 그린다
* 주인공이 위층에 있는지 아래층에 있는지에 따라 자리가 바뀐다. ? 나갈 문을 알려주는 표시로 보이나 용도 미확인.
draw_hall_marker
        LDA    <stage                   ; A630 9671
        CMPA   #$01                     ; A632 8101
        BEQ    marker_hall1             ; A634 2705     방 1
        CMPA   #$03                     ; A636 8103
        BEQ    marker_hall3             ; A638 2714     방 3
        RTS                             ; A63A 39       다른 방에는 없다
marker_hall1
        LDA    obj0_y                   ; A63B b62c06
        CMPA   #$90                     ; A63E 8190     높이 $90이 경계
        BCS    marker_hall1_low         ; A640 2506     경계보다 아래
        LDY    #$DAC8                   ; A642 108edac8 X = $DA, Y = $C8 (주소가 아니라 좌표)
        BRA    marker_draw              ; A646 2017
marker_hall1_low
        LDY    #$A338                   ; A648 108ea338 X = $A3, Y = $38 (주소가 아니라 좌표)
        BRA    marker_draw              ; A64C 2011
marker_hall3
        LDA    obj0_y                   ; A64E b62c06
        CMPA   #$48                     ; A651 8148     높이 $48이 경계
        BCS    marker_hall3_low         ; A653 2506
        LDY    #$2680                   ; A655 108e2680 X = $26, Y = $80
        BRA    marker_draw              ; A659 2004
marker_hall3_low
        LDY    #$CF38                   ; A65B 108ecf38 X = $CF, Y = $38
marker_draw
        LDA    #$70                     ; A65F 8670     속성 $70과 $78을
        STA    <tmp_50                  ; A661 9750     기본 속성
        LDA    <frame_lo                ; A663 9622     8프레임마다 바꿔 깜박인다
        ANDA   #$08                     ; A665 8408
        BEQ    marker_put               ; A667 2704
        LDA    #$78                     ; A669 8678
        STA    <tmp_50                  ; A66B 9750
marker_put
        LDU    #sub3_on                 ; A66D ce3018   표시용 작은 객체
        TFR    Y,D                      ; A670 1f20     A = X좌표, B = Y좌표
        STA    <<4,U                    ; A672 a744
        STB    <<6,U                    ; A674 e746
        LDA    #$BF                     ; A676 86bf     표시 타일 $BF
        STA    <<8,U                    ; A678 a748
        LDA    <tmp_50                  ; A67A 9650     색을 바꾼다
        STA    <<9,U                    ; A67C a749
        LDA    #$01                     ; A67E 8601
        STA    ,U                       ; A680 a7c4     켠다
        RTS                             ; A682 39

* ---- heart_fly_start: 주운 하트를 화면 위의 글자 칸으로 날려 보낼 준비를 한다
* 요청(heart_fly)이 있으면 fly_step에 따라 세 단계를 거친다. 속도 계산은 작업 $10에 맡긴다.
heart_fly_start
        LDA    heart_fly                ; A683 b628d1
        BEQ    heart_fly_ret            ; A686 270c     요청 없음
        LDX    #sub5_ix                 ; A688 8e3068   날아가는 하트 객체
        LDU    #heart_fly_tbl           ; A68B cee332
        LDA    fly_step                 ; A68E b628cc   단계 번호로 갈라진다
        LSLA                            ; A691 48
        JMP    [A,U]                    ; A692 6ed6
heart_fly_ret
        RTS                             ; A694 39

* ---- fly_set_target: 단계 0. 하트를 놓고 목적지를 정한다
fly_set_target
        LDA    aim_lock                 ; A695 b63100
        BNE    heart_fly_ret            ; A698 26fa     다른 물체가 속도 계산을 쓰는 중이면 기다린다
        INC    aim_lock                 ; A69A 7c3100   속도 계산 자리를 차지한다
        LDA    letter_x                 ; A69D b628cd   다음 글자 칸의 X좌표. 글자마다 8씩 커진다($8E41)
        LDB    #$E8                     ; A6A0 c6e8     글자 칸의 높이 $E8
        STA    fly_target_x             ; A6A2 b73119
        STB    fly_target_y             ; A6A5 f7311b
        LDD    heart_x                  ; A6A8 fc28cf   하트를 주운 자리에서 출발
        STA    <<-$0C,X                 ; A6AB a714
        STB    <<-$0A,X                 ; A6AD e716
        LDD    #$9F30                   ; A6AF cc9f30   하트 타일 $9F, 속성 $30
        STD    <<-8,X                   ; A6B2 ed18
        LDU    #obj0_on                 ; A6B4 ce2c00   거리를 잴 때의 출발점은 주인공 자리로 한다
        STU    volley_src               ; A6B7 ff3115   출발 객체로 등록
        STX    aim_shot                 ; A6BA bf3101   결과를 받을 객체
        INC    fly_step                 ; A6BD 7c28cc   다음 단계
        RTS                             ; A6C0 39

* ---- fly_ask_speed: 단계 1. 거리를 구하고 속도 계산 작업을 요청한다
fly_ask_speed
        LDU    #obj0_on                 ; A6C1 ce2c00
        LDY    #volley_src              ; A6C4 108e3115 목적지를 객체처럼 본 주소 (+4 = X, +6 = Y)
        JSR    aim_setup                ; A6C8 bdb275   두 점의 X, Y 거리
        LDD    #$1000                   ; A6CB cc1000   작업 $10. A는 0이 아니므로 대기 표시로도 쓴다
        STA    <task_busy               ; A6CE 976a
        JSR    post_task                ; A6D0 bd665c   작업 큐에 넣는다
        JSR    snd_heart_out            ; A6D3 bdbd64   하트가 날아가는 소리 $1A
        INC    fly_step                 ; A6D6 7c28cc   다음 단계
        RTS                             ; A6D9 39

* ---- fly_launch: 단계 2. 계산이 끝나면 하트를 띄운다
fly_launch
        LDA    <task_busy               ; A6DA 966a
        BNE    heart_fly_ret            ; A6DC 26b6     계산 작업이 아직 끝나지 않았다
        LDA    #$01                     ; A6DE 8601
        STA    <<-$10,X                 ; A6E0 a710     하트를 보이게 한다
        STA    <<8,X                    ; A6E2 a708     ? 작은 객체의 +$18 = 1, 용도 미확인
        LDD    ,X                       ; A6E4 ec84     Y속도를 4배로
        LSLB                            ; A6E6 58       16비트 왼쪽 두 칸 = 4배
        ROLA                            ; A6E7 49
        LSLB                            ; A6E8 58
        ROLA                            ; A6E9 49
        STD    ,X                       ; A6EA ed84
        LDD    <<-2,X                   ; A6EC ec1e     X속도도 4배로
        LSLB                            ; A6EE 58
        ROLA                            ; A6EF 49
        LSLB                            ; A6F0 58
        ROLA                            ; A6F1 49
        STD    <<-2,X                   ; A6F2 ed1e
        CLR    aim_lock                 ; A6F4 7f3100   속도 계산 자리를 내놓는다
        CLR    fly_step                 ; A6F7 7f28cc   다음 하트를 위해 단계를 되돌린다
        CLR    heart_fly                ; A6FA 7f28d1   요청 처리 완료
heart_move_ret
        RTS                             ; A6FD 39

* ---- heart_fly_move: 날아가는 하트를 움직이고, 도착하면 글자 하나를 보여준다
heart_fly_move
        LDX    #sub5_ix                 ; A6FE 8e3068
        LDA    <<-$10,X                 ; A701 a610
        BEQ    heart_move_ret           ; A703 27f8     날아가는 하트 없음
        JSR    add_velocity             ; A705 bdb3d7   속도만큼 움직인다
        LDA    sub5_y                   ; A708 b6305e
        CMPA   #$E0                     ; A70B 81e0     글자 줄 가까이($E0) 왔는가
        BCS    heart_move_ret           ; A70D 25ee
        CLR    <<-$10,X                 ; A70F 6f10     하트를 없앤다
        CLR    fly_step                 ; A711 7f28cc   단계를 처음으로
        LDA    #$01                     ; A714 8601     글자를 나타내라는 신호
        STA    letter_req               ; A716 b728e6
        JMP    letter_update            ; A719 7e8d7f   바로 글자를 하나 표시한다
