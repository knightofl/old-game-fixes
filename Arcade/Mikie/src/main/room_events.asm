* room_events.asm - $C3F2 부터

* ---- door_timer_step: 열린 문을 $30프레임 뒤에 저절로 닫는다
* 매 프레임 한 번. 모든 문 칸(door_slots)을 훑는다. 닫히는 문 자리에 주인공이 있으면 door_phase = 4로
* 만들어 그 문을 통과해 나간 것으로 처리한다($C15A 루틴이 4를 보고 방을 바꾼다).
door_timer_step
        LDU    #door_slots              ; C3F2 ce3120   문 칸 표의 처음부터
door_timer_loop
        LDA    <<1,U                    ; C3F5 a641     열린 문인가
        BEQ    door_timer_next          ; C3F7 2744     닫혀 있으면 다음 문
        INC    <<2,U                    ; C3F9 6c42     열려 있던 시간을 센다
        LDA    <<2,U                    ; C3FB a642     다시 읽어
        CMPA   #$30                     ; C3FD 8130     $30프레임(약 0.8초)이 되면 닫는다
        BNE    door_timer_next          ; C3FF 263c
        CLR    <<1,U                    ; C401 6f41     닫힌 상태로 바꾸고 시간도 되돌림
        CLR    <<2,U                    ; C403 6f42
        LDY    #door_zones              ; C405 108ef6b0 문 영역 표에서 이 문의 항목을 찾는다
        LDA    #$04                     ; C409 8604     영역 항목은 4바이트
        LDB    ,U                       ; C40B e6c4     문 번호
        CMPB   #$0D                     ; C40D c10d     13번 문부터는 표 중간에
        BCS    door_timer_zone          ; C40F 2502
        ADDB   #$02                     ; C411 cb02     문 1, 2가 한 번 더 나오므로 두 항목을 건너뜀
door_timer_zone
        DECB                            ; C413 5a       문 번호는 1부터
        MUL                             ; C414 3d
        LEAY   D,Y                      ; C415 31ab     Y = 이 문의 영역 항목
        LDA    obj0_y                   ; C417 b62c06   주인공 Y
        CMPA   <<1,Y                    ; C41A a121     주인공이 문턱보다 위쪽(Y가 큼)에 있고
        BLS    door_timer_close         ; C41C 2310     문턱 아래면 통과가 아님
        LDA    obj0_x                   ; C41E b62c04   주인공 X
        CMPA   <<3,Y                    ; C421 a123     X가 문 폭 안에 들어 있으면
        BHI    door_timer_close         ; C423 2209     오른쪽으로 벗어남
        CMPA   <<2,Y                    ; C425 a122
        BCS    door_timer_close         ; C427 2505     왼쪽으로 벗어남
        LDA    #$04                     ; C429 8604     4 = 문을 통과함
        STA    door_phase               ; C42B b730f8   닫히는 문 안에 있으므로 나간 것으로 친다
door_timer_close
        LDA    ,U                       ; C42E a6c4     문 번호로
        DECA                            ; C430 4a
        ADDA   #$16                     ; C431 8b16     닫힌 문 그림은 $16번부터
        PSHS   U                        ; C433 3440     U는 다음 문을 찾을 때 필요
        JSR    draw_door                ; C435 bdc444   닫힌 문을 그린다
        PULS   U                        ; C438 3540
        JSR    door_close_sound         ; C43A bdc313   문 닫는 소리
door_timer_next
        LEAU   <<8,U                    ; C43D 3348     다음 문 칸
        TST    <<-1,U                   ; C43F 6d5f     앞 칸의 +7 비트 7이 서 있으면 끝
        BPL    door_timer_loop          ; C441 2ab2
        RTS                             ; C443 39       모든 문을 처리함

* ---- draw_door: 문 하나를 화면에 그린다
* A = 그림 번호(0-21 열린 문, 22-43 닫힌 문), U = 문 칸. door_gfx_idx에서 (타일 묶음, 색 묶음) 번호를 얻어
* 비디오 RAM과 색 RAM에 각각 20바이트(가로 4칸 x 세로 5칸)를 복사한다.
draw_door
        LSLA                            ; C444 48       표 항목은 2바이트
        LDX    <<3,U                    ; C445 ae43     문 왼쪽 끝의 색 RAM 주소
        STX    <tmp_55                  ; C447 9f55     색을 칠할 때 다시 쓰려고 보관
        LDU    #door_gfx_idx            ; C449 cef3e4   문 번호별 그림 표
        LDD    A,U                      ; C44C ecc6     A = 타일 묶음, B = 색 묶음 번호
        STD    <tmp_53                  ; C44E dd53     둘 다 보관
        LDY    #door_tile_ptr           ; C450 108ef43c 타일 묶음 포인터 표
        LEAX   >$400,X                  ; C454 30890400 색 RAM + $400 = 비디오 RAM
        LSLA                            ; C458 48       포인터 표 색인
        LDU    A,Y                      ; C459 eea6     U = 타일 묶음
        JSR    copy_door_block          ; C45B bdc46c   타일을 먼저 그린다
        LDX    <tmp_55                  ; C45E 9e55     이번에는 색 RAM
        LDY    #door_color_ptr          ; C460 108ef460 색 묶음 포인터 표
        LDD    <tmp_53                  ; C464 dc53     보관한 색 묶음 번호
        LSLB                            ; C466 58
        LDU    B,Y                      ; C467 eea5     U = 색 묶음
        JMP    copy_door_block          ; C469 7ec46c   색을 칠하고 돌아감

* ---- copy_door_block: U의 20바이트를 X에 5바이트씩 4줄로 복사한다
copy_door_block
        LDA    #$04                     ; C46C 8604     가로 4칸
        STA    <tmp_50                  ; C46E 9750     줄 수를 센다
copy_door_col
        LDA    #$05                     ; C470 8605     세로 5칸
copy_door_cell
        LDB    ,U+                      ; C472 e6c0     묶음에서 한 바이트
        STB    ,X+                      ; C474 e780
        DECA                            ; C476 4a
        BNE    copy_door_cell           ; C477 26f9
        LEAX   <$1B,X                   ; C479 30881b   이미 5칸 갔으므로 $1B를 더해 옆 칸($20)으로
        DEC    <tmp_50                  ; C47C 0a50     네 줄을 다 그릴 때까지
        BNE    copy_door_col            ; C47E 26f0
        RTS                             ; C480 39       문 하나를 다 그림

* ---- find_door: 주인공이 어느 문 앞에 있는지 찾는다
* 돌려주는 값: 캐리 1 = 문 앞, U = 문 영역 항목(door_zones), Y = 행선지 항목(door_dest).
* 문턱에서 2픽셀 이내면 door_phase = 2로 하고 문 높이와 X 범위를 door_y부터 3바이트에 남긴다.
find_door
        LDX    #obj0_ix                 ; C481 8e2c10   X = 주인공
        LDU    #door_dest               ; C484 cef662   문 배치 표
        LDA    <loops_done              ; C487 9683     마친 바퀴 수의 하위 2비트로 문 배치가 바뀐다
        ANDA   #$03                     ; C489 8403     배치 번호 0-3
        LSLA                            ; C48B 48       배치 네 가지 중 하나
        LDU    A,U                      ; C48C eec6
        LDA    <stage                   ; C48E 9671     방 번호로
        LSLA                            ; C490 48
        LDY    A,U                      ; C491 10aec6   Y = 이 방 문들의 행선지 목록
        LDU    #door_zone_ptr           ; C494 cef6a2   방별 문 영역 표
        LDU    A,U                      ; C497 eec6     U = 이 방 문들의 영역 목록
find_door_loop
        LDA    <<-$0A,X                 ; C499 a616     주인공 Y가
        ADDA   #$02                     ; C49B 8b02     문턱보다 2픽셀 아래까지는 문 앞으로 본다
        CMPA   <<1,U                    ; C49D a141
        BCS    find_door_below          ; C49F 2508     그보다 아래면 문 높이의 넓은 범위인지 확인
        SUBA   #$02                     ; C4A1 8002
        CMPA   <<1,U                    ; C4A3 a141     문턱보다 위에 있으면
        BHI    find_door_none           ; C4A5 222e     문 앞이 아님(목록이 위쪽 문부터라 더 볼 필요 없음)
        BRA    find_door_x              ; C4A7 2008
find_door_below
        ADDA   #$18                     ; C4A9 8b18     문턱에서 $1A픽셀보다 더 아래면
        CMPA   <<1,U                    ; C4AB a141
        BCS    find_door_next           ; C4AD 251e     더 낮은 문을 계속 찾음
        BRA    find_door_none           ; C4AF 2024     층 사이에 있으므로 문 없음
find_door_x
        CLRB                            ; C4B1 5f
        LDA    <<-$0C,X                 ; C4B2 a614     주인공 X
        CMPA   <<2,U                    ; C4B4 a142     문의 왼쪽 끝보다 왼쪽
        BCS    find_door_next           ; C4B6 2515
        CMPA   <<3,U                    ; C4B8 a143     문의 오른쪽 끝보다 오른쪽
        BHI    find_door_next           ; C4BA 2211
        INCB                            ; C4BC 5c       2 = 문 앞에 섬
        INCB                            ; C4BD 5c
        STB    door_phase               ; C4BE f730f8
        LDD    <<2,U                    ; C4C1 ec42     문의 X 범위와
        STD    door_xmin                ; C4C3 fd30fa
        LDA    <<1,U                    ; C4C6 a641     문턱 높이를 문 통과 이동 루틴이 쓰도록 남김
        STA    door_y                   ; C4C8 b730f9
        COMB                            ; C4CB 53       CLRB 다음의 COMB는 캐리를 세우기 위한 것
        RTS                             ; C4CC 39
find_door_next
        LEAY   <<3,Y                    ; C4CD 3123     행선지 항목은 3바이트
        LEAU   <<4,U                    ; C4CF 3344     영역 항목은 4바이트
        TST    <<-4,U                   ; C4D1 6d5c     방금 본 항목의 비트 7이 마지막 표시
        BPL    find_door_loop           ; C4D3 2ac4     마지막 항목까지 본다
find_door_none
        CLRA                            ; C4D5 4f       캐리 0 = 문 앞이 아님
        CLR    door_phase               ; C4D6 7f30f8   문 상태도 지움
        RTS                             ; C4D9 39       문을 찾지 못함

* ---- blink_door: 복도(방 1, 3)에서 열 수 있는 문의 한 줄을 깜박인다
* U = 문 칸. 색 RAM 다섯 칸의 색을 4프레임마다 2번과 0번으로 바꾼다. 다른 방에서는 아무 일도 하지 않는다.
blink_door
        LDA    <stage                   ; C4DA 9671
        CMPA   #$01                     ; C4DC 8101     방 1
        BEQ    loc_C4E4                 ; C4DE 2704
        CMPA   #$03                     ; C4E0 8103     방 3
        BNE    blink_done               ; C4E2 263b     복도가 아니면 끝
loc_C4E4
        LDA    <frame_lo                ; C4E4 9622     4프레임마다 바뀌는 비트
        ANDA   #$04                     ; C4E6 8404
        BNE    unblink_door             ; C4E8 2605     절반은 원래 색으로
        LDY    <<3,U                    ; C4EA 10ae43   문의 색 RAM 주소
        BRA    blink_draw               ; C4ED 2020     절반은 강조색으로

* ---- unblink_door: 깜박이던 문(door_rec_ptr)의 색을 0번으로 되돌린다
unblink_door
        LDA    <stage                   ; C4EF 9671
        CMPA   #$01                     ; C4F1 8101     방 1
        BEQ    unblink_draw             ; C4F3 2704
        CMPA   #$03                     ; C4F5 8103     방 3
        BNE    blink_done               ; C4F7 2626
unblink_draw
        LDU    door_rec_ptr             ; C4F9 fe30fd   마지막으로 다가간 문
        LDY    <<3,U                    ; C4FC 10ae43   그 문의 색 RAM 주소
        LDB    #$05                     ; C4FF c605     가로 다섯 칸
unblink_loop
        LDA    ,Y                       ; C501 a6a4
        ANDA   #$F0                     ; C503 84f0     색 번호만 0으로, 나머지 속성은 유지
        STA    ,Y                       ; C505 a7a4     색 0
        LEAY   <$20,Y                   ; C507 31a820   오른쪽 옆 칸
        DECB                            ; C50A 5a
        BNE    unblink_loop             ; C50B 26f4
        BRA    blink_done               ; C50D 2010     끝
blink_draw
        LDB    #$05                     ; C50F c605     가로 다섯 칸
blink_door_loop
        LDA    ,Y                       ; C511 a6a4
        ANDA   #$F0                     ; C513 84f0     속성은 두고
        ORA    #$02                     ; C515 8a02     색 2번으로 강조
        STA    ,Y                       ; C517 a7a4
        LEAY   <$20,Y                   ; C519 31a820   오른쪽 옆 칸
        DECB                            ; C51C 5a
        BNE    blink_door_loop          ; C51D 26f2
blink_done
        RTS                             ; C51F 39

* ---- check_player_hit: 방마다 다른 적/물건과 주인공의 충돌을 검사한다
* 맞으면 player_caught = 1. 이 값은 $9B86 루틴이 보고 game_state 6으로 넘긴다.
check_player_hit
        LDA    obj0_state               ; C520 b62c01
        CMPA   #$02                     ; C523 8102     주인공 상태 2에서는 검사하지 않음
        BEQ    blink_done               ; C525 27f8     상태 2면 아무 검사도 하지 않음
        LDU    #player_hit_tbl          ; C527 cef880
        LDA    <stage                   ; C52A 9671     방 번호로 검사 루틴을 고른다
        LSLA                            ; C52C 48
        JMP    [A,U]                    ; C52D 6ed6     루틴이 check_player_hit을 부른 곳으로 바로 돌아감

* ---- hit_room0: 방 0 - 적 obj1, 물건 sub0, sub1-sub4
hit_room0
        JSR    hit_obj1                 ; C52F bdc538   쫓아오는 적
        JSR    hit_sub0                 ; C532 bdc58a   날아오는 물건 하나
        JMP    hit_subs4                ; C535 7ec5b0   나머지 물건 넷

* ---- hit_obj1: obj1에 닿았는지 검사
hit_obj1
        LDU    #obj1_ix                 ; C538 ce2c48   가장 기본이 되는 적
        BSR    test_enemy_safe          ; C53B 8d0a     닿았는지 검사
        BCC    hit_obj1_done            ; C53D 2407     닿지 않음
        JSR    snd_enemy_touch          ; C53F bdbd6e   잡힌 소리($1C)
        LDA    #$01                     ; C542 8601
        STA    <player_caught           ; C544 97b2     잡힘
hit_obj1_done
        RTS                             ; C546 39

* ---- test_enemy_safe: 주인공이 동작 중(+$12 비트 0)이면 닿지 않은 것으로 하고, 아니면 test_enemy
test_enemy_safe
        LDA    obj0_flags               ; C547 b62c12
        ANDA   #$01                     ; C54A 8401     비트 0이 서 있는 동안은 잡히지 않음
        BNE    test_enemy_no            ; C54C 263a

* ---- test_enemy: 적 U와 주인공의 거리를 재어 닿았으면 캐리 1
* 기본 범위는 X 7픽셀, Y 5픽셀 이내. 방 1, 3의 obj1만 X 9픽셀이다.
test_enemy
        LDA    <<-$10,U                 ; C54E a650     사용 중인 적인가
        BEQ    test_enemy_no            ; C550 2736
        LDA    <<-$0F,U                 ; C552 a651
        CMPA   #$0A                     ; C554 810a     상태 $0A = 쓰러져 있음, 닿아도 괜찮음
        BEQ    test_enemy_no            ; C556 2730     쓰러진 적은 지나쳐도 된다
        LDA    obj0_x                   ; C558 b62c04   X 거리
        SUBA   <<-$0C,U                 ; C55B a054     적의 X
        LDB    <stage                   ; C55D d671
        CMPB   #$01                     ; C55F c101     방 1
        BEQ    test_enemy_wide          ; C561 270c
        CMPB   #$03                     ; C563 c103     방 3
        BEQ    test_enemy_wide          ; C565 2708
test_enemy_near
        ADDA   #$07                     ; C567 8b07     좌우 7픽셀 이내
        CMPA   #$0E                     ; C569 810e
        BHI    test_enemy_no            ; C56B 221b     좌우로 떨어져 있음
        BRA    test_enemy_y             ; C56D 200c
test_enemy_wide
        CMPU   #obj1_ix                 ; C56F 11832c48 복도의 obj1인가
        BNE    test_enemy_near          ; C573 26f2
        ADDA   #$09                     ; C575 8b09     복도에서는 좌우 9픽셀 이내
        CMPA   #$12                     ; C577 8112
        BHI    test_enemy_no            ; C579 220d     좌우로 떨어져 있음
test_enemy_y
        LDA    obj0_y                   ; C57B b62c06   Y 거리
        SUBA   <<-$0A,U                 ; C57E a056
        ADDA   #$05                     ; C580 8b05     위아래 5픽셀 이내
        CMPA   #$0A                     ; C582 810a
        BHI    test_enemy_no            ; C584 2202     위아래로 떨어져 있음
        COMA                            ; C586 43       캐리 1 = 닿음
        RTS                             ; C587 39
test_enemy_no
        CLRA                            ; C588 4f       캐리 0 = 닿지 않음
        RTS                             ; C589 39

* ---- hit_sub0: 작은 객체 sub0이 주인공의 두 번째 스프라이트에 맞았는지 검사
hit_sub0
        LDA    <player_caught           ; C58A 96b2     이미 맞았으면 그만
        BNE    hit_sub0_done            ; C58C 2621
        LDA    sub0_on                  ; C58E b62fb8   sub0이 날고 있는가
        BEQ    hit_sub0_done            ; C591 271c
        LDA    obj0_x2                  ; C593 b62c2c   주인공 두 번째 스프라이트와의 X 거리
        SUBA   sub0_x                   ; C596 b02fbc
        ADDA   #$07                     ; C599 8b07     좌우 7픽셀 이내
        CMPA   #$0E                     ; C59B 810e
        BHI    hit_sub0_done            ; C59D 2210     X가 떨어져 있음
        LDA    obj0_y2                  ; C59F b62c2e   Y 거리
        SUBA   sub0_y                   ; C5A2 b02fbe
        ADDA   #$06                     ; C5A5 8b06     위아래 6픽셀 이내
        CMPA   #$0C                     ; C5A7 810c
        BHI    hit_sub0_done            ; C5A9 2204     Y가 떨어져 있음
        LDA    #$01                     ; C5AB 8601     맞음 (여기서는 소리를 내지 않음)
        STA    <player_caught           ; C5AD 97b2
hit_sub0_done
        RTS                             ; C5AF 39
hit_subs4
        TST    <player_caught           ; C5B0 0db2     이미 맞았으면 그만
        BNE    hit_subs_done            ; C5B2 2631
        LDX    #sub1_ix                 ; C5B4 8e2fe8   sub1부터
        LDA    #$04                     ; C5B7 8604     네 개
        STA    <tmp_50                  ; C5B9 9750
hit_subs_loop
        TST    <<-$10,X                 ; C5BB 6d10     사용 중인가
        BEQ    hit_subs_next            ; C5BD 271f
        TST    <<8,X                    ; C5BF 6d08     +$18이 0이 아니면 해가 없는 상태로 봄
        BNE    hit_subs_next            ; C5C1 261b
        LDA    obj0_x2                  ; C5C3 b62c2c   X 거리
        SUBA   <<-$0C,X                 ; C5C6 a014
        ADDA   #$07                     ; C5C8 8b07     좌우 7픽셀 이내
        CMPA   #$0E                     ; C5CA 810e
        BHI    hit_subs_next            ; C5CC 2210     X가 떨어져 있음
        LDA    obj0_y2                  ; C5CE b62c2e   Y 거리
        SUBA   <<-$0A,X                 ; C5D1 a016
        ADDA   #$06                     ; C5D3 8b06     위아래 6픽셀 이내
        CMPA   #$0C                     ; C5D5 810c
        BHI    hit_subs_next            ; C5D7 2205     Y가 떨어져 있음
        LDA    #$01                     ; C5D9 8601     맞음
        STA    <player_caught           ; C5DB 97b2
        RTS                             ; C5DD 39
hit_subs_next
        LEAX   <$20,X                   ; C5DE 308820   작은 객체는 $20바이트 간격
        DEC    <tmp_50                  ; C5E1 0a50     다음 물건
        BNE    hit_subs_loop            ; C5E3 26d6
hit_subs_done
        RTS                             ; C5E5 39

* ---- hit_room1: 방 1(그리고 2, 3) - 적 obj1, obj13, obj3
* 문에 밀려 벽에 부딪혀 멈춘 적(+$1E = 1)은 닿아도 잡히지 않는다.
hit_room1
        LDA    obj1_flung               ; C5E6 b62c56   obj1이 문에 맞아 멈춰 있으면
        BNE    hit_room1_b              ; C5E9 2603     검사하지 않음
        JSR    hit_obj1                 ; C5EB bdc538   obj1과의 충돌
hit_room1_b
        LDA    <player_caught           ; C5EE 96b2     이미 잡혔으면 그만
        BNE    hit_enemy_done           ; C5F0 2626
        BSR    hit_obj13                ; C5F2 8d11     두 번째 적
        LDA    <player_caught           ; C5F4 96b2     obj13에게 잡혔으면 그만
        BNE    hit_enemy_done           ; C5F6 2620
        LDU    #obj3_ix                 ; C5F8 ce2cb8   세 번째 적 obj3
        LDA    <<2,U                    ; C5FB a642     +$12가 0이면 검사하지 않음
        BEQ    hit_enemy_done           ; C5FD 2719     obj3이 아직 나오지 않음
        LDA    <<-$0F,U                 ; C5FF a651     상태 0일 때만 검사
        BNE    hit_enemy_done           ; C601 2615
        BRA    hit_enemy_u              ; C603 2007     obj13과 같은 처리로

* ---- hit_obj13: obj13에 닿았는지 검사 (문에 맞아 멈춰 있으면 제외)
hit_obj13
        LDU    #obj13_ix                ; C605 ce2ee8
        LDA    <<$0E,U                  ; C608 a64e     문에 맞아 멈춰 있음
        BNE    hit_enemy_done           ; C60A 260c     멈춰 있으면 해가 없음
hit_enemy_u
        JSR    test_enemy               ; C60C bdc54e   거리 검사
        BCC    hit_enemy_done           ; C60F 2407     닿지 않음
        JSR    snd_enemy_touch          ; C611 bdbd6e   잡힌 소리
        LDA    #$01                     ; C614 8601
        STA    <player_caught           ; C616 97b2     잡힘
hit_enemy_done
        RTS                             ; C618 39

* ---- hit_room2: 방 2는 방 1과 같은 검사
hit_room2
        BRA    hit_room1                ; C619 20cb

* ---- hit_room3: 방 3도 방 1과 같은 검사
hit_room3
        BRA    hit_room1                ; C61B 20c9

* ---- hit_room4: 방 4 - 방 1의 적들에 obj9와 날아오는 sub0을 더함
hit_room4
        BSR    hit_room1                ; C61D 8dc7     obj1, obj13, obj3
        BSR    hit_obj9                 ; C61F 8d03     obj9
        JMP    hit_sub0                 ; C621 7ec58a   날아오는 물건

* ---- hit_obj9: obj9에 닿았는지 검사
hit_obj9
        LDA    <player_caught           ; C624 96b2     이미 잡혔으면 그만
        BNE    hit_obj9_done            ; C626 260f
        LDU    #obj9_ix                 ; C628 ce2e08
        JSR    test_enemy               ; C62B bdc54e   거리 검사
        BCC    hit_obj9_done            ; C62E 2407     닿지 않음
        JSR    snd_enemy_touch          ; C630 bdbd6e   잡힌 소리
        LDA    #$01                     ; C633 8601
        STA    <player_caught           ; C635 97b2     잡힘
hit_obj9_done
        RTS                             ; C637 39

* ---- hit_room5: 방 5 - 방 4의 검사에 obj10과 작은 객체 sub1, sub2를 더함
hit_room5
        BSR    hit_room4                ; C638 8de3     방 4와 같은 적들
        BSR    hit_obj10                ; C63A 8d02     obj10
        BRA    hit_subs2                ; C63C 2014     작은 객체 둘

* ---- hit_obj10: obj10에 닿았는지 검사
hit_obj10
        LDA    <player_caught           ; C63E 96b2     이미 잡혔으면 그만
        BNE    hit_obj10_done           ; C640 260f
        LDU    #obj10_ix                ; C642 ce2e40
        JSR    test_enemy               ; C645 bdc54e   거리 검사
        BCC    hit_obj10_done           ; C648 2407     닿지 않음
        JSR    snd_enemy_touch          ; C64A bdbd6e   잡힌 소리
        LDA    #$01                     ; C64D 8601
        STA    <player_caught           ; C64F 97b2     잡힘
hit_obj10_done
        RTS                             ; C651 39
hit_subs2
        TST    <player_caught           ; C652 0db2     이미 맞았으면 그만
        BNE    hit_obj10_done           ; C654 26fb
        LDX    #sub1_ix                 ; C656 8e2fe8   sub1과 sub2
        LDA    #$02                     ; C659 8602     두 개만 검사
        STA    <tmp_50                  ; C65B 9750
        JMP    hit_subs_loop            ; C65D 7ec5bb   나머지는 방 0과 같은 반복문

* ---- hit_room6: 방 6 - 적 obj1, obj2, obj3
hit_room6
        LDU    #obj1_ix                 ; C660 ce2c48
        LDA    #$03                     ; C663 8603     적 셋
        STA    <tmp_50                  ; C665 9750
hit_room6_loop
        LDA    <player_caught           ; C667 96b2     이미 잡혔으면 더 보지 않음
        BNE    hit_room6_next           ; C669 260d
        JSR    test_enemy               ; C66B bdc54e   적 한 명 검사
        BCC    hit_room6_next           ; C66E 2408     닿지 않음
        JSR    snd_enemy_touch          ; C670 bdbd6e   잡힌 소리
        LDA    #$01                     ; C673 8601
        STA    <player_caught           ; C675 97b2     잡힘
        RTS                             ; C677 39
hit_room6_next
        LEAU   <$38,U                   ; C678 33c838   객체는 $38바이트 간격
        DEC    <tmp_50                  ; C67B 0a50     셋을 모두 볼 때까지
        BNE    hit_room6_loop           ; C67D 26e8
        RTS                             ; C67F 39

* ---- bump_objects: 방 2에서 주인공이 객체 obj2-obj11에 부딪히면 튕겨 나가는 상태로 만든다
* X 11픽셀, Y 9픽셀 이내면 주인공 상태 6. 어느 쪽에서 부딪혔는지는 caught_side에 남긴다.
bump_objects
        LDX    #obj0_ix                 ; C680 8e2c10   X = 주인공
        LDU    #obj2_on                 ; C683 ce2c70
        LDB    #$0A                     ; C686 c60a     객체 열 개
bump_loop
        LDA    ,U                       ; C688 a6c4     쓰고 있는 객체인가
        BEQ    bump_next                ; C68A 271d     빈 객체
        LDA    <<-$0C,X                 ; C68C a614     X 거리
        SUBA   <<4,U                    ; C68E a044
        CLR    caught_side              ; C690 7f31f0   0 = 주인공이 객체의 오른쪽
        TSTA                            ; C693 4d
        BPL    bump_range               ; C694 2a03     부호로 좌우를 가림
        INC    caught_side              ; C696 7c31f0   1 = 주인공이 왼쪽
bump_range
        ADDA   #$0B                     ; C699 8b0b     좌우 11픽셀 이내
        CMPA   #$16                     ; C69B 8116
        BHI    bump_next                ; C69D 220a     X가 떨어져 있음
        LDA    <<-$0A,X                 ; C69F a616     Y 거리
        SUBA   <<6,U                    ; C6A1 a046
        ADDA   #$09                     ; C6A3 8b09     위아래 9픽셀 이내
        CMPA   #$12                     ; C6A5 8112
        BCS    bump_found               ; C6A7 2508
bump_next
        LEAU   <$38,U                   ; C6A9 33c838
        DECB                            ; C6AC 5a
        BNE    bump_loop                ; C6AD 26d9     열 개를 모두 확인
        BRA    bump_done                ; C6AF 2019     부딪힌 것이 없음
bump_found
        LDA    #$06                     ; C6B1 8606     상태 6 = 부딪혀 튕김 (state_knocked가 이어서 처리)
        STA    <<-$0F,X                 ; C6B3 a711
        CLR    fall_timer               ; C6B5 7f31f1   튕김 처리를 처음부터
        STU    <<6,X                    ; C6B8 ef06     부딪힌 객체를 기억
        LDA    <<-$0C,X                 ; C6BA a614     점수 표시 위치: 주인공의
        LDB    <<-$0A,X                 ; C6BC e616     주인공 Y
        ADDB   #$24                     ; C6BE cb24     $24픽셀 위
        TFR    D,U                      ; C6C0 1f03
        LDA    #$0A                     ; C6C2 860a     점수 그림 10번(점수 더하기 작업 인자 11)
        JSR    award_points             ; C6C4 bd96d8   점수 표시와 점수 더하기
        JSR    snd_player_down          ; C6C7 bdbd41   부딪히는 소리($13)
bump_done
        RTS                             ; C6CA 39

* ---- unused_anim_obj11: obj11의 애니메이션을 한 단계 진행. 참조하는 곳이 없다(쓰이지 않는 코드로 보임)
unused_anim_obj11
        PSHS   X                        ; C6CB 3410     호출자의 X 보존
        LDX    #obj11_ix                ; C6CD 8e2e78
        JSR    anim_step                ; C6D0 bd6680
        PULS   X                        ; C6D3 3510
        RTS                             ; C6D5 39

* ---- find_student: 객체 X의 바로 아래에 있는 obj2-obj10을 찾는다
* 좌우 19픽셀 이내이고 X가 0-13픽셀 위에 있으면 캐리 1과 함께 U = 그 객체. 없으면 캐리 0.
find_student
        LDU    #obj2_on                 ; C6D6 ce2c70
        LDB    #$09                     ; C6D9 c609     아홉 명
find_student_loop
        LDA    ,U                       ; C6DB a6c4     쓰고 있는 자리인가
        BEQ    find_student_next        ; C6DD 2712     빈자리
        LDA    <<-$0C,X                 ; C6DF a614     X 거리
        SUBA   <<4,U                    ; C6E1 a044
        ADDA   #$13                     ; C6E3 8b13     좌우 19픽셀 이내
        CMPA   #$26                     ; C6E5 8126
        BHI    find_student_next        ; C6E7 2208     X가 떨어져 있음
        LDA    <<-$0A,X                 ; C6E9 a616     Y 거리
        SUBA   <<6,U                    ; C6EB a046
        CMPA   #$0E                     ; C6ED 810e     0-13픽셀 (음수는 큰 수가 되어 걸러짐)
        BCS    find_student_yes         ; C6EF 2508
find_student_next
        LEAU   <$38,U                   ; C6F1 33c838
        DECB                            ; C6F4 5a       다음 자리
        BNE    find_student_loop        ; C6F5 26e4
        CLRA                            ; C6F7 4f       캐리 0 = 없음
        RTS                             ; C6F8 39       돌려주는 U는 쓸모없음
find_student_yes
        COMA                            ; C6F9 43       캐리 1 = 찾음
        RTS                             ; C6FA 39

* ---- door_hit_obj3: 문에 맞은 obj3을 돌려세운다
* +$19는 $C27A 루틴이 문을 여닫을 때 문 앞의 적에게 1로 세우는 값이다. obj3은 날아가지 않고 방향만 바뀐다.
door_hit_obj3
        LDX    #obj3_ix                 ; C6FB 8e2cb8   X = 문에 맞을 수 있는 셋째 적
        LDA    <<9,X                    ; C6FE a609     문에 맞았는가
        BEQ    door_hit_obj3_end        ; C700 2711
        CMPA   #$02                     ; C702 8102     이미 처리함
        BEQ    door_hit_obj3_end        ; C704 270d
        INC    <<9,X                    ; C706 6c09     1 -> 2로 바꿔 한 번만 처리
        LDB    #$00                     ; C708 c600     방향 0
        LDA    <$13,X                   ; C70A a68813   문의 열림 값(+$23)에 따라
        BEQ    door_hit_obj3_dir        ; C70D 2702
        LDB    #$02                     ; C70F c602     방향 2
door_hit_obj3_dir
        STB    <<-3,X                   ; C711 e71d     새 방향
door_hit_obj3_end
        RTS                             ; C713 39

* ---- door_hit_obj1: 문에 맞은 obj1을 옆으로 날려 보낸다
door_hit_obj1
        LDX    #obj1_ix                 ; C714 8e2c48
        CLR    <tmp_50                  ; C717 0f50     obj1의 애니메이션 묶음(+0)
        BRA    door_hit_step            ; C719 2007

* ---- door_hit_obj13: 문에 맞은 obj13을 옆으로 날려 보낸다
* +$19 = 1 동안 프레임마다 6픽셀씩 밀려가다가 벽에 닿으면 부딪힌 그림으로 바뀌고(+$19 = 2)
* $30프레임 뒤에 원래 애니메이션으로 돌아온다. 화면 가운데에서 막히면 그대로 쓰러진다.
door_hit_obj13
        LDX    #obj13_ix                ; C71B 8e2ee8   두 번째 적
        LDA    #$02                     ; C71E 8602     obj13의 애니메이션 묶음(+2)
        STA    <tmp_50                  ; C720 9750     묶음 번호에 2를 더하게 됨
door_hit_step
        LDA    obj0_state               ; C722 b62c01
        CMPA   #$02                     ; C725 8102     주인공 상태 2에서는 멈춤
        LBEQ   door_hit_end             ; C727 102700ab
        LDA    <<9,X                    ; C72B a609     문에 맞지 않았음
        LBEQ   door_hit_end             ; C72D 102700a5
        CMPA   #$02                     ; C731 8102     이미 벽에 부딪힘
        LBEQ   door_hit_wait            ; C733 10270083
        LDU    #$18E8                   ; C737 ce18e8   밀려갈 수 있는 X 범위 $18-$E8
        STU    <tmp_51                  ; C73A df51     위 바이트 = 최소, 아래 바이트 = 최대
        LDA    <<-$0E,X                 ; C73C a612     적의 상태가
        CMPA   #$05                     ; C73E 8105     5이면 범위가 화면 절반으로 줄어든다
        BNE    door_hit_move            ; C740 2610
        LDU    #$78E8                   ; C742 ce78e8   $78-$E8 (방 1)
        STU    <tmp_51                  ; C745 df51     새 범위로 바꿈
        LDA    <stage                   ; C747 9671     방 1만 다른 한계
        CMPA   #$01                     ; C749 8101     방 1
        BEQ    door_hit_move            ; C74B 2705
        LDU    #$1888                   ; C74D ce1888   $18-$88 (다른 방)
        STU    <tmp_51                  ; C750 df51     새 범위로 바꿈
door_hit_move
        LDA    <<-$0C,X                 ; C752 a614     왼쪽으로 6픽셀
        SUBA   #$06                     ; C754 8006
        LDB    <$13,X                   ; C756 e68813   문의 열림 값에 따라
        BNE    door_hit_left            ; C759 2602
        ADDA   #$0C                     ; C75B 8b0c     오른쪽으로 6픽셀
door_hit_left
        LDB    #$09                     ; C75D c609     9번 그림 = 왼쪽 벽에 부딪힘
        CMPA   <tmp_51                  ; C75F 9151     왼쪽 한계
        BHI    door_hit_right           ; C761 2204
        LDA    <tmp_51                  ; C763 9651     한계에 맞춰 세움
        BRA    door_hit_wall            ; C765 2011     벽에 닿음
door_hit_right
        LDB    #$08                     ; C767 c608     8번 그림 = 오른쪽 벽에 부딪힘
        CMPA   <tmp_52                  ; C769 9152     오른쪽 한계
        BCS    door_hit_fly             ; C76B 2504     아직 한계 안쪽
        LDA    <tmp_52                  ; C76D 9652     한계에 맞춰 세움
        BRA    door_hit_wall            ; C76F 2007
door_hit_fly
        STA    <<-$0C,X                 ; C771 a714     아직 날아가는 중
        STA    <$1C,X                   ; C773 a7881c   두 번째 스프라이트도 같은 X
        BRA    door_hit_end             ; C776 205e     다음 프레임에 이어서 밀림
door_hit_wall
        STA    <<-$0C,X                 ; C778 a714     벽 위치에 멈춤
        STA    <$1C,X                   ; C77A a7881c
        LDA    <<-$0E,X                 ; C77D a612
        CMPA   #$05                     ; C77F 8105     상태 5가 아니면 벽에 부딪힌 것
        BNE    door_hit_splat           ; C781 2622
        LDA    <<-$0C,X                 ; C783 a614     멈춘 X가
        CMPA   #$28                     ; C785 8128     X가 $29-$D7이면 벽이 아니라
        BLS    door_hit_splat           ; C787 231c
        CMPA   #$D8                     ; C789 81d8     화면 가운데에서 막힌 것이므로
        BCC    door_hit_splat           ; C78B 2418     바깥벽에 부딪힌 것으로 처리
        TFR    X,U                      ; C78D 1f13     쓰러뜨리는 루틴은 U를 적으로 쓴다
        LDA    #$04                     ; C78F 8604     쓰러지는 애니메이션 4번으로
        STA    <knock_anim              ; C791 975f
        LDA    <$12,U                   ; C793 a6c812
        ORA    #$02                     ; C796 8a02     +$22 비트 1을 세우고
        STA    <$12,U                   ; C798 a7c812
        JSR    knock_down               ; C79B bdca77   쓰러뜨린다
        CLR    <<9,X                    ; C79E 6f09     문에 맞은 상태를 모두 해제
        CLR    <<$0A,X                  ; C7A0 6f0a
        CLR    <<$0E,X                  ; C7A2 6f0e     다시 잡힐 수 있는 상태로
        RTS                             ; C7A4 39
door_hit_splat
        LDU    <<-6,X                   ; C7A5 ee1a     지금 애니메이션을 보관해 두고
        STU    <$14,X                   ; C7A7 ef8814
        LDA    #$01                     ; C7AA 8601     멈춰 있는 동안은 닿아도 잡히지 않음
        STA    <<$0E,X                  ; C7AC a70e
        INC    <<9,X                    ; C7AE 6c09     1 -> 2: 벽에 붙어 있음
        ADDB   <tmp_50                  ; C7B0 db50     적의 종류에 맞는 묶음
        LDU    #char_anim_tbl           ; C7B2 cedc73   적 애니메이션 표
        JSR    anim_set                 ; C7B5 bd6679   부딪힌 그림
        BRA    door_hit_end             ; C7B8 201c     이 프레임은 끝
door_hit_wait
        INC    <<$0A,X                  ; C7BA 6c0a     벽에 붙어 있던 시간
        LDA    <<$0A,X                  ; C7BC a60a
        CMPA   #$30                     ; C7BE 8130     $30프레임 동안
        BHI    door_hit_recover         ; C7C0 2205     $30프레임이 지남
        JSR    anim_step                ; C7C2 bd6680   부딪힌 그림을 움직임
        BRA    door_hit_end             ; C7C5 200f
door_hit_recover
        LDU    <$14,X                   ; C7C7 ee8814   보관한 애니메이션으로 되돌림
        STU    <<-6,X                   ; C7CA ef1a
        CLR    <<9,X                    ; C7CC 6f09     문에 맞은 상태를 모두 해제
        CLR    <<$0A,X                  ; C7CE 6f0a
        CLR    <<$0E,X                  ; C7D0 6f0e
        LDA    #$01                     ; C7D2 8601     이동 시간 1 = 곧 다음 행동을 고름
        STA    <<-$0D,X                 ; C7D4 a713
door_hit_end
        RTS                             ; C7D6 39

* ---- students_step: 방 0에서 앉아 있는 학생과 밀려난 학생(obj2-obj10)을 진행한다
* +$16 = 0이면 밀려나 움직이는 중이다. +$1B가 가리키는 (dx, dy) 목록을 끝(dy = $FF)까지 따라간 뒤
* +$20/+$21에 적힌 자리에 앉는다. 주인공이 그 자리 근처면 빈자리(obj0_20)와 맞바꾼다.
students_step
        PSHS   X                        ; C7D7 3410
        LDX    #obj2_ix                 ; C7D9 8e2c80   X = obj2 + $10
        LDA    #$09                     ; C7DC 8609     아홉 명
        STA    <tmp_50                  ; C7DE 9750
students_loop
        LDA    <<6,X                    ; C7E0 a606     앉아 있는가
        BEQ    student_slide            ; C7E2 271d     밀려나 움직이는 중
        LDA    <$13,X                   ; C7E4 a68813   ? 밀치기를 쉬는 중인가(+$23)
        BEQ    students_skip            ; C7E7 2715     쉬고 있지 않으면 할 일이 없음
        LDA    <frame_lo                ; C7E9 9622     8프레임마다
        ANDA   #$07                     ; C7EB 8407
        CMPA   #$07                     ; C7ED 8107
        BNE    students_skip            ; C7EF 260d
        INC    <<$0E,X                  ; C7F1 6c0e     시간을 세어
        LDA    <<$0E,X                  ; C7F3 a60e
        CMPA   <<$0D,X                  ; C7F5 a10d     학생별 한도(+$1D)에 이르면
        BCS    students_skip            ; C7F7 2505
        CLR    <$13,X                   ; C7F9 6f8813   다시 주인공을 밀칠 수 있게 됨
        CLR    <<$0E,X                  ; C7FC 6f0e
students_skip
        LBRA   students_next            ; C7FE 16009d
student_slide
        LDU    <<$0B,X                  ; C801 ee0b     이동 목록에서
        LDD    ,U++                     ; C803 ecc1     A = 가로, B = 세로 이동량
        CMPB   #$FF                     ; C805 c1ff     $FF면 목록 끝
        BEQ    student_reseat           ; C807 272b
        STU    <<$0B,X                  ; C809 ef0b     다음 항목을 가리켜 둠
        TFR    D,U                      ; C80B 1f03     이동량을 잠시 보관
        LDA    <<$0A,X                  ; C80D a60a     미는 방향이 왼쪽인가
        BEQ    student_slide_right      ; C80F 270e     0이면 오른쪽으로 밀림
        TFR    U,D                      ; C811 1f30
        NEGA                            ; C813 40       왼쪽이면 가로 이동을 뒤집는다
        ADDA   <<-$0C,X                 ; C814 ab14     현재 X에
        STA    <<-$0C,X                 ; C816 a714     새 X
        SUBA   #$10                     ; C818 8010     두 번째 스프라이트는 16픽셀 왼쪽
        STA    <$1C,X                   ; C81A a7881c
        BRA    student_slide_y          ; C81D 200b     세로로
student_slide_right
        TFR    U,D                      ; C81F 1f30
        ADDA   <<-$0C,X                 ; C821 ab14     오른쪽으로 이동
        STA    <<-$0C,X                 ; C823 a714     새 X
        ADDA   #$10                     ; C825 8b10     두 번째 스프라이트는 16픽셀 오른쪽
        STA    <$1C,X                   ; C827 a7881c
student_slide_y
        NEGB                            ; C82A 50       세로 이동량만큼 아래로
        ADDB   <<-$0A,X                 ; C82B eb16
        STB    <<-$0A,X                 ; C82D e716     새 Y
        STB    <$1E,X                   ; C82F e7881e   두 번째 스프라이트도 같은 높이
        BRA    students_next            ; C832 206a     다음 학생
student_reseat
        LDA    <$10,X                   ; C834 a68810   돌아갈 자리와 주인공의 X 거리
        SUBA   obj0_x                   ; C837 b02c04
        ADDA   #$20                     ; C83A 8b20     32픽셀보다 멀면 그대로 앉음
        CMPA   #$40                     ; C83C 8140
        BHI    student_sit              ; C83E 2220     멀다
        LDA    <$11,X                   ; C840 a68811   Y 거리
        SUBA   obj0_y                   ; C843 b02c06
        ADDA   #$20                     ; C846 8b20     역시 32픽셀
        CMPA   #$40                     ; C848 8140
        BHI    student_sit              ; C84A 2214     멀다
        LDD    <$10,X                   ; C84C ec8810   주인공이 가까이 있으면
        LDY    end_step                 ; C84F 10be2c20 비어 있는 자리와 맞바꾸고
        STD    end_step                 ; C853 fd2c20   원래 자리가 새 빈자리가 됨
        STY    <$10,X                   ; C856 10af8810 이 학생은 빈자리였던 곳에 앉게 됨
        LDA    #$10                     ; C85A 8610     ? 비트 4를 세우지만 바로 아래에서 1로 덮어쓴다
        ORA    <<6,X                    ; C85C aa06
        STA    <<6,X                    ; C85E a706
student_sit
        LDD    <$10,X                   ; C860 ec8810   자리에 앉힌다
        STA    <<-$0C,X                 ; C863 a714
        STA    <$1C,X                   ; C865 a7881c   두 번째 스프라이트는 같은 X
        STB    <<-$0A,X                 ; C868 e716     자리의 Y
        ADDB   #$10                     ; C86A cb10     그리고 16픽셀 위
        STB    <$1E,X                   ; C86C e7881e
        LDA    #$01                     ; C86F 8601     앉아 있음
        STA    <<6,X                    ; C871 a706     앉은 상태로
        CLR    bonus_obj_on             ; C873 7f30b8   밀치는 그림을 지움
        CLR    sub8_shove               ; C876 7f30d0
        LDA    #$00                     ; C879 8600     다음에 밀릴 때의 방향과
        STA    <<$0A,X                  ; C87B a70a
        LDD    #student_slide_path      ; C87D ccda79   이동 목록을 처음으로 되돌림
        STD    <<$0B,X                  ; C880 ed0b
        LDA    <<5,X                    ; C882 a605     학생 종류(+$15)에 맞는 앉은 모습
        BITA   #$01                     ; C884 8501
        BEQ    student_tiles0           ; C886 270e     비트 0이 0이면 짝수 종류
        CMPA   #$03                     ; C888 8103     종류 3
        BEQ    student_tiles3           ; C88A 2705
        LDD    #$9F83                   ; C88C cc9f83   종류 1: 아래/위 타일
        BRA    student_set_tiles        ; C88F 2008
student_tiles3
        LDD    #$C3C4                   ; C891 ccc3c4   종류 3의 타일
        BRA    student_set_tiles        ; C894 2003
student_tiles0
        LDD    #$9780                   ; C896 cc9780   짝수 종류의 타일
student_set_tiles
        STA    <<-8,X                   ; C899 a718     아래 타일
        STB    <$20,X                   ; C89B e78820   위 타일
students_next
        LEAX   <$38,X                   ; C89E 308838   다음 학생
        DEC    <tmp_50                  ; C8A1 0a50     아홉 명을 모두 처리
        LBNE   students_loop            ; C8A3 1026ff39
        PULS   X                        ; C8A7 3510
        RTS                             ; C8A9 39

* ---- find_student_narrow: 객체 X의 바로 위에 겹친 학생을 좁은 범위로 찾는다
* 좌우 8픽셀, 학생이 0-14픽셀 위. 찾으면 캐리 1, U = 학생.
find_student_narrow
        LDU    #obj2_on                 ; C8AA ce2c70   obj2부터
        LDB    #$09                     ; C8AD c609     아홉 명
find_narrow_loop
        LDA    ,U                       ; C8AF a6c4     쓰고 있는 자리인가
        BEQ    find_narrow_next         ; C8B1 2712
        LDA    <<4,U                    ; C8B3 a644     X 거리
        SUBA   <<-$0C,X                 ; C8B5 a014
        ADDA   #$08                     ; C8B7 8b08     좌우 8픽셀 이내
        CMPA   #$10                     ; C8B9 8110
        BHI    find_narrow_next         ; C8BB 2208     X가 떨어져 있음
        LDA    <<6,U                    ; C8BD a646     Y 거리
        SUBA   <<-$0A,X                 ; C8BF a016
        CMPA   #$0E                     ; C8C1 810e     0-14픽셀
        BLS    find_narrow_yes          ; C8C3 2308
find_narrow_next
        LEAU   <$38,U                   ; C8C5 33c838
        DECB                            ; C8C8 5a
        BNE    find_narrow_loop         ; C8C9 26e4
        CLRA                            ; C8CB 4f       캐리 0 = 없음
        RTS                             ; C8CC 39
find_narrow_yes
        COMA                            ; C8CD 43       캐리 1 = 찾음
        RTS                             ; C8CE 39

* ---- student_shove: 학생 옆에 오래 붙어 있으면 학생이 주인공을 밀쳐 낸다 (방 0)
* X = 주인공. 학생마다 붙어 있던 시간(+$17)을 세어 한도(+$1F)에 이르면 밀치는 그림으로 바꾸고
* 주인공을 학생에게서 $18픽셀 떨어진 곳으로 옮긴다. 밀친 그림은 16프레임 동안 보인다.
student_shove
        LDA    <<2,X                    ; C8CF a602
        BITA   #$08                     ; C8D1 8508     비트 3 = 밀쳐진 직후
        BEQ    shove_scan               ; C8D3 2716     아니면 학생 검사로
        INC    <<$0C,X                  ; C8D5 6c0c     밀쳐진 뒤의 시간
        LDA    <<$0C,X                  ; C8D7 a60c
        CMPA   #$10                     ; C8D9 8110     16프레임이 지나면
        BCS    shove_scan               ; C8DB 250e
        CLR    <<$0C,X                  ; C8DD 6f0c
        CLR    bonus_obj_on             ; C8DF 7f30b8   밀치는 그림을 지우고
        CLR    sub8_shove               ; C8E2 7f30d0   밀치는 중 표시도 지움
        LDA    <<2,X                    ; C8E5 a602
        ANDA   #$F7                     ; C8E7 84f7     밀쳐진 표시를 푼다
        STA    <<2,X                    ; C8E9 a702
shove_scan
        LDU    #obj2_on                 ; C8EB ce2c70   obj2부터
        LDB    #$09                     ; C8EE c609     아홉 명
shove_loop
        LDA    ,U                       ; C8F0 a6c4
        BEQ    shove_next               ; C8F2 2712     빈자리
        LDA    <<-$0C,X                 ; C8F4 a614     X 거리
        SUBA   <<4,U                    ; C8F6 a044
        ADDA   #$15                     ; C8F8 8b15     좌우 21픽셀 이내
        CMPA   #$2A                     ; C8FA 812a
        BHI    shove_next               ; C8FC 2208     X가 떨어져 있음
        LDA    <<-$0A,X                 ; C8FE a616     Y 거리
        SUBA   <<6,U                    ; C900 a046
        CMPA   #$0E                     ; C902 810e     주인공이 0-13픽셀 위
        BCS    shove_contact            ; C904 250c
shove_next
        CLR    <$17,U                   ; C906 6fc817   떨어지면 붙어 있던 시간을 되돌림
        LEAU   <$38,U                   ; C909 33c838
        DECB                            ; C90C 5a
        BNE    shove_loop               ; C90D 26e1     아홉 명을 모두 확인
        LBRA   shove_done               ; C90F 16008a   아무에게도 붙어 있지 않음
shove_contact
        LDA    <$23,U                   ; C912 a6c823   아직 쉬는 중인 학생은 밀치지 않음
        LBNE   shove_done               ; C915 10260083
        INC    <$17,U                   ; C919 6cc817   붙어 있던 시간
        LDA    <$17,U                   ; C91C a6c817
        CMPA   <$1F,U                   ; C91F a1c81f   학생별 한도
        BCS    shove_done               ; C922 2578
        LDA    <$15,U                   ; C924 a6c815   학생 종류에 맞는 밀치는 그림
        BITA   #$01                     ; C927 8501
        BEQ    shove_tiles0             ; C929 2718     종류의 비트 0이 0
        CMPA   #$03                     ; C92B 8103     종류 3
        BEQ    shove_tiles3             ; C92D 270a
        LDA    #$95                     ; C92F 8695     종류 1: 뻗은 부분의 타일
        STA    bonus_obj_tile           ; C931 b730c0
        LDD    #$8B96                   ; C934 cc8b96   몸 타일 아래/위
        BRA    shove_draw               ; C937 2012
shove_tiles3
        LDA    #$CC                     ; C939 86cc     종류 3: 뻗은 부분의 타일
        STA    bonus_obj_tile           ; C93B b730c0
        LDD    #$CFCD                   ; C93E cccfcd   몸 타일 아래/위
        BRA    shove_draw               ; C941 2008
shove_tiles0
        LDA    #$9D                     ; C943 869d     짝수 종류: 뻗은 부분의 타일
        STA    bonus_obj_tile           ; C945 b730c0
        LDD    #$889E                   ; C948 cc889e   몸 타일 아래/위
shove_draw
        STA    <<8,U                    ; C94B a748     아래 스프라이트의 타일
        STB    <$30,U                   ; C94D e7c830   위 스프라이트의 타일
        LDA    <<4,U                    ; C950 a644     주인공이 학생의 왼쪽인가
        CMPA   <<-$0C,X                 ; C952 a114
        BHI    shove_left               ; C954 220a
        ADDA   #$10                     ; C956 8b10     뻗은 부분은 오른쪽 16픽셀
        LDB    #$18                     ; C958 c618     주인공은 오른쪽 $18픽셀로
        STB    <tmp_50                  ; C95A d750     옮길 거리를 보관
        LDB    #$50                     ; C95C c650     속성의 방향 비트
        BRA    shove_place              ; C95E 2008
shove_left
        LDB    #$E8                     ; C960 c6e8     주인공은 왼쪽 $18픽셀로
        STB    <tmp_50                  ; C962 d750     옮길 거리(-$18)를 보관
        LDB    #$70                     ; C964 c670     비트 5까지 세운 반대쪽 속성
        SUBA   #$10                     ; C966 8010     뻗은 부분은 왼쪽 16픽셀
shove_place
        STA    bonus_obj_x              ; C968 b730bc
        LDA    <$2E,U                   ; C96B a6c82e   학생의 위쪽 스프라이트와 같은 높이
        STA    bonus_obj_y              ; C96E b730be   뻗은 부분의 Y
        LDA    <<9,U                    ; C971 a649
        ANDA   #$0F                     ; C973 840f     색만 남기고
        STA    <<9,U                    ; C975 a749
        ORB    <<9,U                    ; C977 ea49     방향 비트를 더함
        STB    <<9,U                    ; C979 e749
        STB    <$31,U                   ; C97B e7c831   위쪽 스프라이트와
        STB    sub8_attr                ; C97E f730c1   뻗은 부분도 같은 속성
        INC    bonus_obj_on             ; C981 7c30b8   뻗은 부분을 켬
        LDA    #$01                     ; C984 8601     밀치는 중
        STA    sub8_shove               ; C986 b730d0   밀치는 그림이 켜져 있다는 표시
        LDA    <<4,U                    ; C989 a644     학생 위치에서
        ADDA   <tmp_50                  ; C98B 9b50     좌우 $18픽셀 떨어진 곳으로 주인공을 옮김
        STA    <<-$0C,X                 ; C98D a714
        STA    <$1C,X                   ; C98F a7881c
        LDA    <<2,X                    ; C992 a602     주인공에게
        ORA    #$08                     ; C994 8a08     밀쳐진 표시
        STA    <<2,X                    ; C996 a702
        LDA    #$10                     ; C998 8610     학생의 애니메이션 시간 16
        STA    <<$0C,U                  ; C99A a74c
shove_done
        RTS                             ; C99C 39

* ---- popup_timers: 점수 표시 등 sub6부터 네 칸의 남은 시간을 줄이고 0이 되면 지운다
popup_timers
        LDU    #popup_on                ; C99D ce3078   sub6부터
        LDB    #$04                     ; C9A0 c604     네 칸
popup_loop
        LDA    <$12,U                   ; C9A2 a6c812   시간이 정해지지 않은 칸은 건너뜀
        BEQ    popup_next               ; C9A5 2707
        DEC    <$12,U                   ; C9A7 6ac812   남은 시간을 줄여
        BNE    popup_next               ; C9AA 2602
        CLR    ,U                       ; C9AC 6fc4     다 되면 끔
popup_next
        LEAU   <$20,U                   ; C9AE 33c820
        DECB                            ; C9B1 5a
        BNE    popup_loop               ; C9B2 26ee
        RTS                             ; C9B4 39

* ---- open_entry_door: 들어온 문(entry_door_no)을 연 그림으로 바꾼다
open_entry_door
        LDA    #$01                     ; C9B5 8601     1 = 열기
        STA    <want_dir_v              ; C9B7 9757
        BRA    entry_door_set           ; C9B9 2002

* ---- close_entry_door: 들어온 문(entry_door_no)을 닫은 그림으로 바꾼다
close_entry_door
        CLR    <want_dir_v              ; C9BB 0f57     0 = 닫기
entry_door_set
        LDU    #door_slots              ; C9BD ce3120
        LDA    <entry_door_no           ; C9C0 968c     들어온 문의 번호
        DECA                            ; C9C2 4a
        LDB    #$08                     ; C9C3 c608     문 칸은 8바이트
        MUL                             ; C9C5 3d
        LEAU   D,U                      ; C9C6 33cb     U = 들어온 문의 칸
        LDA    <want_dir_v              ; C9C8 9657     열기인가 닫기인가
        BEQ    entry_door_close         ; C9CA 270f
        CLR    <<2,U                    ; C9CC 6f42     열린 시간을 처음부터
        INC    <<1,U                    ; C9CE 6c41     열림
        LDA    ,U                       ; C9D0 a6c4     문 번호
        DECA                            ; C9D2 4a
        PSHS   X                        ; C9D3 3410     호출자의 X 보존
        JSR    draw_door                ; C9D5 bdc444   열린 문을 그림
        PULS   X                        ; C9D8 3510
        RTS                             ; C9DA 39
entry_door_close
        CLR    <<1,U                    ; C9DB 6f41     닫힘
        CLR    <<2,U                    ; C9DD 6f42     시간도 되돌림
        LDA    ,U                       ; C9DF a6c4     문 번호
        DECA                            ; C9E1 4a
        ADDA   #$16                     ; C9E2 8b16     닫힌 문 그림은 $16번부터
        PSHS   X                        ; C9E4 3410
        JSR    draw_door                ; C9E6 bdc444   닫힌 문을 그림
        PULS   X                        ; C9E9 3510
entry_door_done
        RTS                             ; C9EB 39

* ---- check_enemy_hit: 주인공이 던진 물건(obj2-obj4)이 적에게 맞았는지 방별로 검사한다
check_enemy_hit
        LDU    #enemy_hit_tbl           ; C9EC cef88e   방별 루틴 표
        LDA    <stage                   ; C9EF 9671     방 번호로 고름
        LSLA                            ; C9F1 48
        JMP    [A,U]                    ; C9F2 6ed6     고른 루틴이 바로 돌아감

* ---- enemy_hit_none: 방 0-3에는 던질 물건이 없다
enemy_hit_none
        RTS                             ; C9F4 39

* ---- enemy_hit_scan: 방 4, 5, 6 - 적 obj1, obj13, obj10, obj9를 차례로 검사
* 방 6에서는 obj2, obj3이 적이지만 +$13(비행 표시)이 0이라 아무 일도 하지 않는다. MAME 실행에서도 방 6에서는 비교까지 간 적이 없다.
enemy_hit_scan
        LDU    #obj1_ix                 ; C9F5 ce2c48   첫 번째 적
        BSR    enemy_hit_one            ; C9F8 8d0d
        LDU    #obj13_ix                ; C9FA ce2ee8   두 번째 적
        BSR    enemy_hit_one            ; C9FD 8d08
        LDU    #obj10_ix                ; C9FF ce2e40   방에 따라 나오는 적
        BSR    enemy_hit_one            ; CA02 8d03
        LDU    #obj9_ix                 ; CA04 ce2e08   마지막은 아래로 이어서 검사

* ---- enemy_hit_one: 적 U를 물건 세 개와 비교한다. 맞으면 점수를 띄우고 적을 쓰러뜨린다
enemy_hit_one
        LDX    #obj2_ix                 ; CA07 8e2c80   물건은 obj2부터
        LDA    #$03                     ; CA0A 8603     세 개
        LDB    <<-$10,U                 ; CA0C e650     없는 적이면 끝
        BEQ    entry_door_done          ; CA0E 27db
        LDB    <<-$0F,U                 ; CA10 e651
        CMPB   #$0A                     ; CA12 c10a     이미 쓰러진 적이면 끝
        BEQ    entry_door_done          ; CA14 27d5     쓰러져 있으면 물건이 지나감
enemy_hit_loop
        LDB    <<-$10,X                 ; CA16 e610     쓰고 있는 물건인가
        LBEQ   enemy_hit_next           ; CA18 102700a9
        LDB    <<3,X                    ; CA1C e603     +$13이 0이면 날고 있지 않음
        LBEQ   enemy_hit_next           ; CA1E 102700a3
        LDB    <$1C,U                   ; CA22 e6c81c   적의 두 번째 스프라이트와 X 거리
        SUBB   <<-$0C,X                 ; CA25 e014
        ADDB   #$0B                     ; CA27 cb0b     좌우 11픽셀 이내
        CMPB   #$16                     ; CA29 c116
        LBHI   enemy_hit_next           ; CA2B 10220096 X가 떨어져 있음
        LDB    <$1E,U                   ; CA2F e6c81e   Y 거리
        SUBB   <<-$0A,X                 ; CA32 e016
        ADDB   #$0C                     ; CA34 cb0c     위아래 12픽셀 이내
        CMPB   #$18                     ; CA36 c118
        LBHI   enemy_hit_next           ; CA38 10220089 Y가 떨어져 있음
        PSHS   U                        ; CA3C 3440
        LDA    <<-$0C,U                 ; CA3E a654     점수 표시 위치: 적의
        LDB    <<-$0A,U                 ; CA40 e656
        ADDB   #$18                     ; CA42 cb18     $18픽셀 위
        TFR    D,U                      ; CA44 1f03
        LDA    #$01                     ; CA46 8601     점수 그림 1번(점수 더하기 작업 인자 2)
        JSR    award_points             ; CA48 bd96d8   점수 표시와 점수 더하기
        PULS   U                        ; CA4B 3540
        PSHS   U                        ; CA4D 3440
        JSR    shot_hit_sound           ; CA4F bdb2c3   물건 종류에 맞는 명중 소리
        PULS   U                        ; CA52 3540
        LDA    <stage                   ; CA54 9671     방 4이면
        CMPA   #$04                     ; CA56 8104
        BNE    enemy_hit_room5          ; CA58 2604
        LDB    #$05                     ; CA5A c605     쓰러지는 애니메이션 5번
        STB    <knock_anim              ; CA5C d75f
enemy_hit_room5
        CMPA   #$05                     ; CA5E 8105     방 5이면
        BNE    enemy_hit_clear          ; CA60 2604
        LDB    #$06                     ; CA62 c606     쓰러지는 애니메이션 6번 (방 6에서는 앞의 값이 그대로 쓰임)
        STB    <knock_anim              ; CA64 d75f
enemy_hit_clear
        CLRB                            ; CA66 5f       맞은 물건을 없앤다
        STB    <<-$10,X                 ; CA67 e710     +0 사용 안 함
        STB    <<-$0E,X                 ; CA69 e712     물건의 상태, 비행 표시, 보조 값도 지움
        STB    <<3,X                    ; CA6B e703
        STB    <<5,X                    ; CA6D e705
        LDB    <$12,U                   ; CA6F e6c812   적의 +$22 비트 1을 내림
        ANDB   #$FD                     ; CA72 c4fd
        STB    <$12,U                   ; CA74 e7c812

* ---- knock_down: 적 U를 상태 $0A(쓰러짐)로 만들고 쓰러져 있을 시간을 정한다
* knock_anim = 애니메이션 번호. 방에 오래 있을수록(room_timer = 프레임마다 +1) 적이 빨리 일어난다.
knock_down
        LDB    <$12,U                   ; CA77 e6c812   +$22 비트 0을 내림
        ANDB   #$FE                     ; CA7A c4fe
        STB    <$12,U                   ; CA7C e7c812   저장
        LDB    #$0A                     ; CA7F c60a     상태 $0A = 쓰러짐
        STB    <<-$0F,U                 ; CA81 e751
        LDB    <stage                   ; CA83 d671     방에 따라
        CMPB   #$06                     ; CA85 c106     방 6은
        BNE    knock_down_long          ; CA87 2604
        LDB    #$60                     ; CA89 c660     $60프레임으로 짧음
        BRA    knock_down_time          ; CA8B 2002
knock_down_long
        LDB    #$FF                     ; CA8D c6ff     다른 방은 $FF프레임(약 4초)
knock_down_time
        LDY    room_timer               ; CA8F 10be30ab 이 방에서 지난 시간
        CMPY   #$2004                   ; CA93 108c2004 $2004프레임(약 2분 15초)부터는
        BCS    knock_down_set           ; CA97 250e     오래되지 않았으면 원래 시간
        LDB    #$30                     ; CA99 c630     $30프레임이면 일어남
        TST    <stage                   ; CA9B 0d71     방 0에서
        BNE    knock_down_set           ; CA9D 2608
        CMPY   #$2500                   ; CA9F 108c2500 $2500프레임을 넘기면
        BCS    knock_down_set           ; CAA3 2502
        LDB    #$20                     ; CAA5 c620     $20프레임으로 더 짧아짐
knock_down_set
        STB    <<-$0D,U                 ; CAA7 e753     쓰러져 있을 시간
        LDB    <<-$0C,U                 ; CAA9 e654     쓰러진 X를 +$36에 보관
        STB    <$26,U                   ; CAAB e7c826   +$36
        LDY    #char_anim_tbl           ; CAAE 108edc73 적 종류별 애니메이션 묶음 표
        LDB    <$17,U                   ; CAB2 e6c817   +$27의 상위 3비트가 적의 종류
        LSRB                            ; CAB5 54
        LSRB                            ; CAB6 54
        LSRB                            ; CAB7 54
        LSRB                            ; CAB8 54
        LSRB                            ; CAB9 54       (다섯 번 밀어 종류를 꺼냄)
        LSLB                            ; CABA 58       포인터 색인
        TFR    U,X                      ; CABB 1f31     anim_set은 X를 객체로 쓴다
        LDU    B,Y                      ; CABD eea5     U = 이 적의 애니메이션 묶음
        LDB    <knock_anim              ; CABF d65f     정해 둔 쓰러지는 애니메이션
        JSR    anim_set                 ; CAC1 bd6679   쓰러지는 그림을 시작
        RTS                             ; CAC4 39
enemy_hit_next
        LEAX   <$38,X                   ; CAC5 308838   다음 물건
        DECA                            ; CAC8 4a       물건 세 개를 모두 볼 때까지
        LBNE   enemy_hit_loop           ; CAC9 1026ff49
        RTS                             ; CACD 39       맞은 물건 없음
