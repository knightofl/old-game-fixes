* room_events.asm - $C2EB 부터

* ---- door_timer_step: 열린 문을 $30프레임 뒤에 저절로 닫는다
* 매 프레임 한 번. 모든 문 칸(door_slots)을 훑는다. 닫히는 문 자리에 주인공이 있으면 door_phase = 4로
* 만들어 그 문을 통과해 나간 것으로 처리한다($C053 루틴이 4를 보고 방을 바꾼다).
door_timer_step
        LDU    #door_slots              ; C2EB ce3120   문 칸 표의 처음부터
door_timer_loop
        LDA    <<1,U                    ; C2EE a641     열린 문인가
        BEQ    door_timer_next          ; C2F0 2744     닫혀 있으면 다음 문
        INC    <<2,U                    ; C2F2 6c42     열려 있던 시간을 센다
        LDA    <<2,U                    ; C2F4 a642     다시 읽어
        CMPA   #$30                     ; C2F6 8130     $30프레임(약 0.8초)이 되면 닫는다
        BNE    door_timer_next          ; C2F8 263c
        CLR    <<1,U                    ; C2FA 6f41     닫힌 상태로 바꾸고 시간도 되돌림
        CLR    <<2,U                    ; C2FC 6f42
        LDY    #door_zones              ; C2FE 108ef4e2 문 영역 표에서 이 문의 항목을 찾는다
        LDA    #$04                     ; C302 8604     영역 항목은 4바이트
        LDB    ,U                       ; C304 e6c4     문 번호
        CMPB   #$0D                     ; C306 c10d     13번 문부터는 표 중간에
        BCS    door_timer_zone          ; C308 2502
        ADDB   #$02                     ; C30A cb02     문 1, 2가 한 번 더 나오므로 두 항목을 건너뜀
door_timer_zone
        DECB                            ; C30C 5a       문 번호는 1부터
        MUL                             ; C30D 3d
        LEAY   D,Y                      ; C30E 31ab     Y = 이 문의 영역 항목
        LDA    obj0_y                   ; C310 b62c06   주인공 Y
        CMPA   <<1,Y                    ; C313 a121     주인공이 문턱보다 위쪽(Y가 큼)에 있고
        BLS    door_timer_close         ; C315 2310     문턱 아래면 통과가 아님
        LDA    obj0_x                   ; C317 b62c04   주인공 X
        CMPA   <<3,Y                    ; C31A a123     X가 문 폭 안에 들어 있으면
        BHI    door_timer_close         ; C31C 2209     오른쪽으로 벗어남
        CMPA   <<2,Y                    ; C31E a122
        BCS    door_timer_close         ; C320 2505     왼쪽으로 벗어남
        LDA    #$04                     ; C322 8604     4 = 문을 통과함
        STA    door_phase               ; C324 b730f8   닫히는 문 안에 있으므로 나간 것으로 친다
door_timer_close
        LDA    ,U                       ; C327 a6c4     문 번호로
        DECA                            ; C329 4a
        ADDA   #$16                     ; C32A 8b16     닫힌 문 그림은 $16번부터
        PSHS   U                        ; C32C 3440     U는 다음 문을 찾을 때 필요
        JSR    draw_door                ; C32E bdc33d   닫힌 문을 그린다
        PULS   U                        ; C331 3540
        JSR    door_close_sound         ; C333 bdc20c   문 닫는 소리
door_timer_next
        LEAU   <<8,U                    ; C336 3348     다음 문 칸
        TST    <<-1,U                   ; C338 6d5f     앞 칸의 +7 비트 7이 서 있으면 끝
        BPL    door_timer_loop          ; C33A 2ab2
        RTS                             ; C33C 39       모든 문을 처리함

* ---- draw_door: 문 하나를 화면에 그린다
* A = 그림 번호(0-21 열린 문, 22-43 닫힌 문), U = 문 칸. door_gfx_idx에서 (타일 묶음, 색 묶음) 번호를 얻어
* 비디오 RAM과 색 RAM에 각각 20바이트(가로 4칸 x 세로 5칸)를 복사한다.
draw_door
        LSLA                            ; C33D 48       표 항목은 2바이트
        LDX    <<3,U                    ; C33E ae43     문 왼쪽 끝의 색 RAM 주소
        STX    <tmp_55                  ; C340 9f55     색을 칠할 때 다시 쓰려고 보관
        LDU    #door_gfx_idx            ; C342 cef216   문 번호별 그림 표
        LDD    A,U                      ; C345 ecc6     A = 타일 묶음, B = 색 묶음 번호
        STD    <tmp_53                  ; C347 dd53     둘 다 보관
        LDY    #door_tile_ptr           ; C349 108ef26e 타일 묶음 포인터 표
        LEAX   >$400,X                  ; C34D 30890400 색 RAM + $400 = 비디오 RAM
        LSLA                            ; C351 48       포인터 표 색인
        LDU    A,Y                      ; C352 eea6     U = 타일 묶음
        JSR    copy_door_block          ; C354 bdc365   타일을 먼저 그린다
        LDX    <tmp_55                  ; C357 9e55     이번에는 색 RAM
        LDY    #door_color_ptr          ; C359 108ef292 색 묶음 포인터 표
        LDD    <tmp_53                  ; C35D dc53     보관한 색 묶음 번호
        LSLB                            ; C35F 58
        LDU    B,Y                      ; C360 eea5     U = 색 묶음
        JMP    copy_door_block          ; C362 7ec365   색을 칠하고 돌아감

* ---- copy_door_block: U의 20바이트를 X에 5바이트씩 4줄로 복사한다
copy_door_block
        LDA    #$04                     ; C365 8604     가로 4칸
        STA    <tmp_50                  ; C367 9750     줄 수를 센다
copy_door_col
        LDA    #$05                     ; C369 8605     세로 5칸
copy_door_cell
        LDB    ,U+                      ; C36B e6c0     묶음에서 한 바이트
        STB    ,X+                      ; C36D e780
        DECA                            ; C36F 4a
        BNE    copy_door_cell           ; C370 26f9
        LEAX   <$1B,X                   ; C372 30881b   이미 5칸 갔으므로 $1B를 더해 옆 칸($20)으로
        DEC    <tmp_50                  ; C375 0a50     네 줄을 다 그릴 때까지
        BNE    copy_door_col            ; C377 26f0
        RTS                             ; C379 39       문 하나를 다 그림

* ---- find_door: 주인공이 어느 문 앞에 있는지 찾는다
* 돌려주는 값: 캐리 1 = 문 앞, U = 문 영역 항목(door_zones), Y = 행선지 항목(door_dest).
* 문턱에서 2픽셀 이내면 door_phase = 2로 하고 문 높이와 X 범위를 door_y부터 3바이트에 남긴다.
find_door
        LDX    #obj0_ix                 ; C37A 8e2c10   X = 주인공
        LDU    #door_dest               ; C37D cef494   문 배치 표
        LDA    <loops_done              ; C380 9683     마친 바퀴 수의 하위 2비트로 문 배치가 바뀐다
        ANDA   #$03                     ; C382 8403     배치 번호 0-3
        LSLA                            ; C384 48       배치 네 가지 중 하나
        LDU    A,U                      ; C385 eec6
        LDA    <stage                   ; C387 9671     방 번호로
        LSLA                            ; C389 48
        LDY    A,U                      ; C38A 10aec6   Y = 이 방 문들의 행선지 목록
        LDU    #door_zone_ptr           ; C38D cef4d4   방별 문 영역 표
        LDU    A,U                      ; C390 eec6     U = 이 방 문들의 영역 목록
find_door_loop
        LDA    <<-$0A,X                 ; C392 a616     주인공 Y가
        ADDA   #$02                     ; C394 8b02     문턱보다 2픽셀 아래까지는 문 앞으로 본다
        CMPA   <<1,U                    ; C396 a141
        BCS    find_door_below          ; C398 2508     그보다 아래면 문 높이의 넓은 범위인지 확인
        SUBA   #$02                     ; C39A 8002
        CMPA   <<1,U                    ; C39C a141     문턱보다 위에 있으면
        BHI    find_door_none           ; C39E 222e     문 앞이 아님(목록이 위쪽 문부터라 더 볼 필요 없음)
        BRA    find_door_x              ; C3A0 2008
find_door_below
        ADDA   #$18                     ; C3A2 8b18     문턱에서 $1A픽셀보다 더 아래면
        CMPA   <<1,U                    ; C3A4 a141
        BCS    find_door_next           ; C3A6 251e     더 낮은 문을 계속 찾음
        BRA    find_door_none           ; C3A8 2024     층 사이에 있으므로 문 없음
find_door_x
        CLRB                            ; C3AA 5f
        LDA    <<-$0C,X                 ; C3AB a614     주인공 X
        CMPA   <<2,U                    ; C3AD a142     문의 왼쪽 끝보다 왼쪽
        BCS    find_door_next           ; C3AF 2515
        CMPA   <<3,U                    ; C3B1 a143     문의 오른쪽 끝보다 오른쪽
        BHI    find_door_next           ; C3B3 2211
        INCB                            ; C3B5 5c       2 = 문 앞에 섬
        INCB                            ; C3B6 5c
        STB    door_phase               ; C3B7 f730f8
        LDD    <<2,U                    ; C3BA ec42     문의 X 범위와
        STD    door_xmin                ; C3BC fd30fa
        LDA    <<1,U                    ; C3BF a641     문턱 높이를 문 통과 이동 루틴이 쓰도록 남김
        STA    door_y                   ; C3C1 b730f9
        COMB                            ; C3C4 53       CLRB 다음의 COMB는 캐리를 세우기 위한 것
        RTS                             ; C3C5 39
find_door_next
        LEAY   <<3,Y                    ; C3C6 3123     행선지 항목은 3바이트
        LEAU   <<4,U                    ; C3C8 3344     영역 항목은 4바이트
        TST    <<-4,U                   ; C3CA 6d5c     방금 본 항목의 비트 7이 마지막 표시
        BPL    find_door_loop           ; C3CC 2ac4     마지막 항목까지 본다
find_door_none
        CLRA                            ; C3CE 4f       캐리 0 = 문 앞이 아님
        CLR    door_phase               ; C3CF 7f30f8   문 상태도 지움
        RTS                             ; C3D2 39       문을 찾지 못함

* ---- blink_door: 복도(방 1, 3)에서 열 수 있는 문의 한 줄을 깜박인다
* U = 문 칸. 색 RAM 다섯 칸의 색을 4프레임마다 2번과 0번으로 바꾼다. 다른 방에서는 아무 일도 하지 않는다.
blink_door
        LDA    <stage                   ; C3D3 9671
        CMPA   #$01                     ; C3D5 8101     방 1
        BEQ    loc_C3DD                 ; C3D7 2704
        CMPA   #$03                     ; C3D9 8103     방 3
        BNE    blink_done               ; C3DB 263b     복도가 아니면 끝
loc_C3DD
        LDA    <frame_lo                ; C3DD 9622     4프레임마다 바뀌는 비트
        ANDA   #$04                     ; C3DF 8404
        BNE    unblink_door             ; C3E1 2605     절반은 원래 색으로
        LDY    <<3,U                    ; C3E3 10ae43   문의 색 RAM 주소
        BRA    blink_draw               ; C3E6 2020     절반은 강조색으로

* ---- unblink_door: 깜박이던 문(door_rec_ptr)의 색을 0번으로 되돌린다
unblink_door
        LDA    <stage                   ; C3E8 9671
        CMPA   #$01                     ; C3EA 8101     방 1
        BEQ    unblink_draw             ; C3EC 2704
        CMPA   #$03                     ; C3EE 8103     방 3
        BNE    blink_done               ; C3F0 2626
unblink_draw
        LDU    door_rec_ptr             ; C3F2 fe30fd   마지막으로 다가간 문
        LDY    <<3,U                    ; C3F5 10ae43   그 문의 색 RAM 주소
        LDB    #$05                     ; C3F8 c605     가로 다섯 칸
unblink_loop
        LDA    ,Y                       ; C3FA a6a4
        ANDA   #$F0                     ; C3FC 84f0     색 번호만 0으로, 나머지 속성은 유지
        STA    ,Y                       ; C3FE a7a4     색 0
        LEAY   <$20,Y                   ; C400 31a820   오른쪽 옆 칸
        DECB                            ; C403 5a
        BNE    unblink_loop             ; C404 26f4
        BRA    blink_done               ; C406 2010     끝
blink_draw
        LDB    #$05                     ; C408 c605     가로 다섯 칸
blink_door_loop
        LDA    ,Y                       ; C40A a6a4
        ANDA   #$F0                     ; C40C 84f0     속성은 두고
        ORA    #$02                     ; C40E 8a02     색 2번으로 강조
        STA    ,Y                       ; C410 a7a4
        LEAY   <$20,Y                   ; C412 31a820   오른쪽 옆 칸
        DECB                            ; C415 5a
        BNE    blink_door_loop          ; C416 26f2
blink_done
        RTS                             ; C418 39

* ---- check_player_hit: 방마다 다른 적/물건과 주인공의 충돌을 검사한다
* 맞으면 player_caught = 1. 이 값은 $9B98 루틴이 보고 game_state 6으로 넘긴다.
check_player_hit
        LDA    obj0_state               ; C419 b62c01
        CMPA   #$02                     ; C41C 8102     주인공 상태 2에서는 검사하지 않음
        BEQ    blink_done               ; C41E 27f8     상태 2면 아무 검사도 하지 않음
        LDU    #player_hit_tbl          ; C420 cef6b2
        LDA    <stage                   ; C423 9671     방 번호로 검사 루틴을 고른다
        LSLA                            ; C425 48
        JMP    [A,U]                    ; C426 6ed6     루틴이 check_player_hit을 부른 곳으로 바로 돌아감

* ---- hit_room0: 방 0 - 적 obj1, 물건 sub0, sub1-sub4
hit_room0
        JSR    hit_obj1                 ; C428 bdc431   쫓아오는 적
        JSR    hit_sub0                 ; C42B bdc483   날아오는 물건 하나
        JMP    hit_subs4                ; C42E 7ec4a9   나머지 물건 넷

* ---- hit_obj1: obj1에 닿았는지 검사
hit_obj1
        LDU    #obj1_ix                 ; C431 ce2c48   가장 기본이 되는 적
        BSR    test_enemy_safe          ; C434 8d0a     닿았는지 검사
        BCC    hit_obj1_done            ; C436 2407     닿지 않음
        JSR    snd_enemy_touch          ; C438 bdbd48   잡힌 소리($1C)
        LDA    #$01                     ; C43B 8601
        STA    <player_caught           ; C43D 97b2     잡힘
hit_obj1_done
        RTS                             ; C43F 39

* ---- test_enemy_safe: 주인공이 동작 중(+$12 비트 0)이면 닿지 않은 것으로 하고, 아니면 test_enemy
test_enemy_safe
        LDA    obj0_flags               ; C440 b62c12
        ANDA   #$01                     ; C443 8401     비트 0이 서 있는 동안은 잡히지 않음
        BNE    test_enemy_no            ; C445 263a

* ---- test_enemy: 적 U와 주인공의 거리를 재어 닿았으면 캐리 1
* 기본 범위는 X 7픽셀, Y 5픽셀 이내. 방 1, 3의 obj1만 X 9픽셀이다.
test_enemy
        LDA    <<-$10,U                 ; C447 a650     사용 중인 적인가
        BEQ    test_enemy_no            ; C449 2736
        LDA    <<-$0F,U                 ; C44B a651
        CMPA   #$0A                     ; C44D 810a     상태 $0A = 쓰러져 있음, 닿아도 괜찮음
        BEQ    test_enemy_no            ; C44F 2730     쓰러진 적은 지나쳐도 된다
        LDA    obj0_x                   ; C451 b62c04   X 거리
        SUBA   <<-$0C,U                 ; C454 a054     적의 X
        LDB    <stage                   ; C456 d671
        CMPB   #$01                     ; C458 c101     방 1
        BEQ    test_enemy_wide          ; C45A 270c
        CMPB   #$03                     ; C45C c103     방 3
        BEQ    test_enemy_wide          ; C45E 2708
test_enemy_near
        ADDA   #$07                     ; C460 8b07     좌우 7픽셀 이내
        CMPA   #$0E                     ; C462 810e
        BHI    test_enemy_no            ; C464 221b     좌우로 떨어져 있음
        BRA    test_enemy_y             ; C466 200c
test_enemy_wide
        CMPU   #obj1_ix                 ; C468 11832c48 복도의 obj1인가
        BNE    test_enemy_near          ; C46C 26f2
        ADDA   #$09                     ; C46E 8b09     복도에서는 좌우 9픽셀 이내
        CMPA   #$12                     ; C470 8112
        BHI    test_enemy_no            ; C472 220d     좌우로 떨어져 있음
test_enemy_y
        LDA    obj0_y                   ; C474 b62c06   Y 거리
        SUBA   <<-$0A,U                 ; C477 a056
        ADDA   #$05                     ; C479 8b05     위아래 5픽셀 이내
        CMPA   #$0A                     ; C47B 810a
        BHI    test_enemy_no            ; C47D 2202     위아래로 떨어져 있음
        COMA                            ; C47F 43       캐리 1 = 닿음
        RTS                             ; C480 39
test_enemy_no
        CLRA                            ; C481 4f       캐리 0 = 닿지 않음
        RTS                             ; C482 39

* ---- hit_sub0: 작은 객체 sub0이 주인공의 두 번째 스프라이트에 맞았는지 검사
hit_sub0
        LDA    <player_caught           ; C483 96b2     이미 맞았으면 그만
        BNE    hit_sub0_done            ; C485 2621
        LDA    sub0_on                  ; C487 b62fb8   sub0이 날고 있는가
        BEQ    hit_sub0_done            ; C48A 271c
        LDA    obj0_x2                  ; C48C b62c2c   주인공 두 번째 스프라이트와의 X 거리
        SUBA   sub0_x                   ; C48F b02fbc
        ADDA   #$07                     ; C492 8b07     좌우 7픽셀 이내
        CMPA   #$0E                     ; C494 810e
        BHI    hit_sub0_done            ; C496 2210     X가 떨어져 있음
        LDA    obj0_y2                  ; C498 b62c2e   Y 거리
        SUBA   sub0_y                   ; C49B b02fbe
        ADDA   #$06                     ; C49E 8b06     위아래 6픽셀 이내
        CMPA   #$0C                     ; C4A0 810c
        BHI    hit_sub0_done            ; C4A2 2204     Y가 떨어져 있음
        LDA    #$01                     ; C4A4 8601     맞음 (여기서는 소리를 내지 않음)
        STA    <player_caught           ; C4A6 97b2
hit_sub0_done
        RTS                             ; C4A8 39
hit_subs4
        TST    <player_caught           ; C4A9 0db2     이미 맞았으면 그만
        BNE    hit_subs_done            ; C4AB 2631
        LDX    #sub1_ix                 ; C4AD 8e2fe8   sub1부터
        LDA    #$04                     ; C4B0 8604     네 개
        STA    <tmp_50                  ; C4B2 9750
hit_subs_loop
        TST    <<-$10,X                 ; C4B4 6d10     사용 중인가
        BEQ    hit_subs_next            ; C4B6 271f
        TST    <<8,X                    ; C4B8 6d08     +$18이 0이 아니면 해가 없는 상태로 봄
        BNE    hit_subs_next            ; C4BA 261b
        LDA    obj0_x2                  ; C4BC b62c2c   X 거리
        SUBA   <<-$0C,X                 ; C4BF a014
        ADDA   #$07                     ; C4C1 8b07     좌우 7픽셀 이내
        CMPA   #$0E                     ; C4C3 810e
        BHI    hit_subs_next            ; C4C5 2210     X가 떨어져 있음
        LDA    obj0_y2                  ; C4C7 b62c2e   Y 거리
        SUBA   <<-$0A,X                 ; C4CA a016
        ADDA   #$06                     ; C4CC 8b06     위아래 6픽셀 이내
        CMPA   #$0C                     ; C4CE 810c
        BHI    hit_subs_next            ; C4D0 2205     Y가 떨어져 있음
        LDA    #$01                     ; C4D2 8601     맞음
        STA    <player_caught           ; C4D4 97b2
        RTS                             ; C4D6 39
hit_subs_next
        LEAX   <$20,X                   ; C4D7 308820   작은 객체는 $20바이트 간격
        DEC    <tmp_50                  ; C4DA 0a50     다음 물건
        BNE    hit_subs_loop            ; C4DC 26d6
hit_subs_done
        RTS                             ; C4DE 39

* ---- hit_room1: 방 1(그리고 2, 3) - 적 obj1, obj13, obj3
* 문에 밀려 벽에 부딪혀 멈춘 적(+$1E = 1)은 닿아도 잡히지 않는다.
hit_room1
        LDA    obj1_flung               ; C4DF b62c56   obj1이 문에 맞아 멈춰 있으면
        BNE    hit_room1_b              ; C4E2 2603     검사하지 않음
        JSR    hit_obj1                 ; C4E4 bdc431   obj1과의 충돌
hit_room1_b
        LDA    <player_caught           ; C4E7 96b2     이미 잡혔으면 그만
        BNE    hit_enemy_done           ; C4E9 2626
        BSR    hit_obj13                ; C4EB 8d11     두 번째 적
        LDA    <player_caught           ; C4ED 96b2     obj13에게 잡혔으면 그만
        BNE    hit_enemy_done           ; C4EF 2620
        LDU    #obj3_ix                 ; C4F1 ce2cb8   세 번째 적 obj3
        LDA    <<2,U                    ; C4F4 a642     +$12가 0이면 검사하지 않음
        BEQ    hit_enemy_done           ; C4F6 2719     obj3이 아직 나오지 않음
        LDA    <<-$0F,U                 ; C4F8 a651     상태 0일 때만 검사
        BNE    hit_enemy_done           ; C4FA 2615
        BRA    hit_enemy_u              ; C4FC 2007     obj13과 같은 처리로

* ---- hit_obj13: obj13에 닿았는지 검사 (문에 맞아 멈춰 있으면 제외)
hit_obj13
        LDU    #obj13_ix                ; C4FE ce2ee8
        LDA    <<$0E,U                  ; C501 a64e     문에 맞아 멈춰 있음
        BNE    hit_enemy_done           ; C503 260c     멈춰 있으면 해가 없음
hit_enemy_u
        JSR    test_enemy               ; C505 bdc447   거리 검사
        BCC    hit_enemy_done           ; C508 2407     닿지 않음
        JSR    snd_enemy_touch          ; C50A bdbd48   잡힌 소리
        LDA    #$01                     ; C50D 8601
        STA    <player_caught           ; C50F 97b2     잡힘
hit_enemy_done
        RTS                             ; C511 39

* ---- hit_room2: 방 2는 방 1과 같은 검사
hit_room2
        BRA    hit_room1                ; C512 20cb

* ---- hit_room3: 방 3도 방 1과 같은 검사
hit_room3
        BRA    hit_room1                ; C514 20c9

* ---- hit_room4: 방 4 - 방 1의 적들에 obj9와 날아오는 sub0을 더함
hit_room4
        BSR    hit_room1                ; C516 8dc7     obj1, obj13, obj3
        BSR    hit_obj9                 ; C518 8d03     obj9
        JMP    hit_sub0                 ; C51A 7ec483   날아오는 물건

* ---- hit_obj9: obj9에 닿았는지 검사
hit_obj9
        LDA    <player_caught           ; C51D 96b2     이미 잡혔으면 그만
        BNE    hit_obj9_done            ; C51F 260f
        LDU    #obj9_ix                 ; C521 ce2e08
        JSR    test_enemy               ; C524 bdc447   거리 검사
        BCC    hit_obj9_done            ; C527 2407     닿지 않음
        JSR    snd_enemy_touch          ; C529 bdbd48   잡힌 소리
        LDA    #$01                     ; C52C 8601
        STA    <player_caught           ; C52E 97b2     잡힘
hit_obj9_done
        RTS                             ; C530 39

* ---- hit_room5: 방 5 - 방 4의 검사에 obj10과 작은 객체 sub1, sub2를 더함
hit_room5
        BSR    hit_room4                ; C531 8de3     방 4와 같은 적들
        BSR    hit_obj10                ; C533 8d02     obj10
        BRA    hit_subs2                ; C535 2014     작은 객체 둘

* ---- hit_obj10: obj10에 닿았는지 검사
hit_obj10
        LDA    <player_caught           ; C537 96b2     이미 잡혔으면 그만
        BNE    hit_obj10_done           ; C539 260f
        LDU    #obj10_ix                ; C53B ce2e40
        JSR    test_enemy               ; C53E bdc447   거리 검사
        BCC    hit_obj10_done           ; C541 2407     닿지 않음
        JSR    snd_enemy_touch          ; C543 bdbd48   잡힌 소리
        LDA    #$01                     ; C546 8601
        STA    <player_caught           ; C548 97b2     잡힘
hit_obj10_done
        RTS                             ; C54A 39
hit_subs2
        TST    <player_caught           ; C54B 0db2     이미 맞았으면 그만
        BNE    hit_obj10_done           ; C54D 26fb
        LDX    #sub1_ix                 ; C54F 8e2fe8   sub1과 sub2
        LDA    #$02                     ; C552 8602     두 개만 검사
        STA    <tmp_50                  ; C554 9750
        JMP    hit_subs_loop            ; C556 7ec4b4   나머지는 방 0과 같은 반복문

* ---- hit_room6: 방 6 - 적 obj1, obj2, obj3
hit_room6
        LDU    #obj1_ix                 ; C559 ce2c48
        LDA    #$03                     ; C55C 8603     적 셋
        STA    <tmp_50                  ; C55E 9750
hit_room6_loop
        LDA    <player_caught           ; C560 96b2     이미 잡혔으면 더 보지 않음
        BNE    hit_room6_next           ; C562 260d
        JSR    test_enemy               ; C564 bdc447   적 한 명 검사
        BCC    hit_room6_next           ; C567 2408     닿지 않음
        JSR    snd_enemy_touch          ; C569 bdbd48   잡힌 소리
        LDA    #$01                     ; C56C 8601
        STA    <player_caught           ; C56E 97b2     잡힘
        RTS                             ; C570 39
hit_room6_next
        LEAU   <$38,U                   ; C571 33c838   객체는 $38바이트 간격
        DEC    <tmp_50                  ; C574 0a50     셋을 모두 볼 때까지
        BNE    hit_room6_loop           ; C576 26e8
        RTS                             ; C578 39

* ---- bump_objects: 방 2에서 주인공이 객체 obj2-obj11에 부딪히면 튕겨 나가는 상태로 만든다
* X 11픽셀, Y 9픽셀 이내면 주인공 상태 6. 어느 쪽에서 부딪혔는지는 caught_side에 남긴다.
bump_objects
        LDX    #obj0_ix                 ; C579 8e2c10   X = 주인공
        LDU    #obj2_on                 ; C57C ce2c70
        LDB    #$0A                     ; C57F c60a     객체 열 개
bump_loop
        LDA    ,U                       ; C581 a6c4     쓰고 있는 객체인가
        BEQ    bump_next                ; C583 271d     빈 객체
        LDA    <<-$0C,X                 ; C585 a614     X 거리
        SUBA   <<4,U                    ; C587 a044
        CLR    caught_side              ; C589 7f31f0   0 = 주인공이 객체의 오른쪽
        TSTA                            ; C58C 4d
        BPL    bump_range               ; C58D 2a03     부호로 좌우를 가림
        INC    caught_side              ; C58F 7c31f0   1 = 주인공이 왼쪽
bump_range
        ADDA   #$0B                     ; C592 8b0b     좌우 11픽셀 이내
        CMPA   #$16                     ; C594 8116
        BHI    bump_next                ; C596 220a     X가 떨어져 있음
        LDA    <<-$0A,X                 ; C598 a616     Y 거리
        SUBA   <<6,U                    ; C59A a046
        ADDA   #$09                     ; C59C 8b09     위아래 9픽셀 이내
        CMPA   #$12                     ; C59E 8112
        BCS    bump_found               ; C5A0 2508
bump_next
        LEAU   <$38,U                   ; C5A2 33c838
        DECB                            ; C5A5 5a
        BNE    bump_loop                ; C5A6 26d9     열 개를 모두 확인
        BRA    bump_done                ; C5A8 2019     부딪힌 것이 없음
bump_found
        LDA    #$06                     ; C5AA 8606     상태 6 = 부딪혀 튕김 (state_knocked가 이어서 처리)
        STA    <<-$0F,X                 ; C5AC a711
        CLR    fall_timer               ; C5AE 7f31f1   튕김 처리를 처음부터
        STU    <<6,X                    ; C5B1 ef06     부딪힌 객체를 기억
        LDA    <<-$0C,X                 ; C5B3 a614     점수 표시 위치: 주인공의
        LDB    <<-$0A,X                 ; C5B5 e616     주인공 Y
        ADDB   #$24                     ; C5B7 cb24     $24픽셀 위
        TFR    D,U                      ; C5B9 1f03
        LDA    #$0A                     ; C5BB 860a     점수 그림 10번(점수 더하기 작업 인자 11)
        JSR    award_points             ; C5BD bd96ea   점수 표시와 점수 더하기
        JSR    snd_player_down          ; C5C0 bdbd1b   부딪히는 소리($13)
bump_done
        RTS                             ; C5C3 39

* ---- unused_anim_obj11: obj11의 애니메이션을 한 단계 진행. 참조하는 곳이 없다(쓰이지 않는 코드로 보임)
unused_anim_obj11
        PSHS   X                        ; C5C4 3410     호출자의 X 보존
        LDX    #obj11_ix                ; C5C6 8e2e78
        JSR    anim_step                ; C5C9 bd6667
        PULS   X                        ; C5CC 3510
        RTS                             ; C5CE 39

* ---- find_student: 객체 X의 바로 아래에 있는 obj2-obj10을 찾는다
* 좌우 19픽셀 이내이고 X가 0-13픽셀 위에 있으면 캐리 1과 함께 U = 그 객체. 없으면 캐리 0.
find_student
        LDU    #obj2_on                 ; C5CF ce2c70
        LDB    #$09                     ; C5D2 c609     아홉 명
find_student_loop
        LDA    ,U                       ; C5D4 a6c4     쓰고 있는 자리인가
        BEQ    find_student_next        ; C5D6 2712     빈자리
        LDA    <<-$0C,X                 ; C5D8 a614     X 거리
        SUBA   <<4,U                    ; C5DA a044
        ADDA   #$13                     ; C5DC 8b13     좌우 19픽셀 이내
        CMPA   #$26                     ; C5DE 8126
        BHI    find_student_next        ; C5E0 2208     X가 떨어져 있음
        LDA    <<-$0A,X                 ; C5E2 a616     Y 거리
        SUBA   <<6,U                    ; C5E4 a046
        CMPA   #$0E                     ; C5E6 810e     0-13픽셀 (음수는 큰 수가 되어 걸러짐)
        BCS    find_student_yes         ; C5E8 2508
find_student_next
        LEAU   <$38,U                   ; C5EA 33c838
        DECB                            ; C5ED 5a       다음 자리
        BNE    find_student_loop        ; C5EE 26e4
        CLRA                            ; C5F0 4f       캐리 0 = 없음
        RTS                             ; C5F1 39       돌려주는 U는 쓸모없음
find_student_yes
        COMA                            ; C5F2 43       캐리 1 = 찾음
        RTS                             ; C5F3 39

* ---- door_hit_obj3: 문에 맞은 obj3을 돌려세운다
* +$19는 $C173 루틴이 문을 여닫을 때 문 앞의 적에게 1로 세우는 값이다. obj3은 날아가지 않고 방향만 바뀐다.
door_hit_obj3
        LDX    #obj3_ix                 ; C5F4 8e2cb8   X = 문에 맞을 수 있는 셋째 적
        LDA    <<9,X                    ; C5F7 a609     문에 맞았는가
        BEQ    door_hit_obj3_end        ; C5F9 2711
        CMPA   #$02                     ; C5FB 8102     이미 처리함
        BEQ    door_hit_obj3_end        ; C5FD 270d
        INC    <<9,X                    ; C5FF 6c09     1 -> 2로 바꿔 한 번만 처리
        LDB    #$00                     ; C601 c600     방향 0
        LDA    <$13,X                   ; C603 a68813   문의 열림 값(+$23)에 따라
        BEQ    door_hit_obj3_dir        ; C606 2702
        LDB    #$02                     ; C608 c602     방향 2
door_hit_obj3_dir
        STB    <<-3,X                   ; C60A e71d     새 방향
door_hit_obj3_end
        RTS                             ; C60C 39

* ---- door_hit_obj1: 문에 맞은 obj1을 옆으로 날려 보낸다
door_hit_obj1
        LDX    #obj1_ix                 ; C60D 8e2c48
        CLR    <tmp_50                  ; C610 0f50     obj1의 애니메이션 묶음(+0)
        BRA    door_hit_step            ; C612 2007

* ---- door_hit_obj13: 문에 맞은 obj13을 옆으로 날려 보낸다
* +$19 = 1 동안 프레임마다 6픽셀씩 밀려가다가 벽에 닿으면 부딪힌 그림으로 바뀌고(+$19 = 2)
* $30프레임 뒤에 원래 애니메이션으로 돌아온다. mikie와 달리 화면 가운데에서 막혀도 쓰러지지 않는다.
door_hit_obj13
        LDX    #obj13_ix                ; C614 8e2ee8   두 번째 적
        LDA    #$02                     ; C617 8602     obj13의 애니메이션 묶음(+2)
        STA    <tmp_50                  ; C619 9750     묶음 번호에 2를 더하게 됨
door_hit_step
        LDA    obj0_state               ; C61B b62c01
        CMPA   #$02                     ; C61E 8102     주인공 상태 2에서는 멈춤
        LBEQ   door_hit_end             ; C620 10270086
        LDA    <<9,X                    ; C624 a609     문에 맞지 않았음
        LBEQ   door_hit_end             ; C626 10270080
        CMPA   #$02                     ; C62A 8102     이미 벽에 부딪힘
        BEQ    door_hit_wait            ; C62C 2764     멈춰 있는 처리로
        LDU    #$18E8                   ; C62E ce18e8   밀려갈 수 있는 X 범위 $18-$E8
        STU    <tmp_51                  ; C631 df51     위 바이트 = 최소, 아래 바이트 = 최대
        LDA    <<-$0E,X                 ; C633 a612     적의 상태가
        CMPA   #$05                     ; C635 8105     5이면 범위가 화면 절반으로 줄어든다
        BNE    door_hit_move            ; C637 2610
        LDU    #$78E8                   ; C639 ce78e8   $78-$E8 (방 1)
        STU    <tmp_51                  ; C63C df51     새 범위로 바꿈
        LDA    <stage                   ; C63E 9671     방 1만 다른 한계
        CMPA   #$01                     ; C640 8101     방 1
        BEQ    door_hit_move            ; C642 2705
        LDU    #$1888                   ; C644 ce1888   $18-$88 (다른 방)
        STU    <tmp_51                  ; C647 df51     새 범위로 바꿈
door_hit_move
        LDA    <<-$0C,X                 ; C649 a614     왼쪽으로 6픽셀
        SUBA   #$06                     ; C64B 8006
        LDB    <$13,X                   ; C64D e68813   문의 열림 값에 따라
        BNE    door_hit_left            ; C650 2602
        ADDA   #$0C                     ; C652 8b0c     오른쪽으로 6픽셀
door_hit_left
        LDB    #$09                     ; C654 c609     9번 그림 = 왼쪽 벽에 부딪힘
        CMPA   <tmp_51                  ; C656 9151     왼쪽 한계
        BHI    door_hit_right           ; C658 2204
        LDA    <tmp_51                  ; C65A 9651     한계에 맞춰 세움
        BRA    door_hit_wall            ; C65C 2011     벽에 닿음
door_hit_right
        LDB    #$08                     ; C65E c608     8번 그림 = 오른쪽 벽에 부딪힘
        CMPA   <tmp_52                  ; C660 9152     오른쪽 한계
        BCS    door_hit_fly             ; C662 2504     아직 한계 안쪽
        LDA    <tmp_52                  ; C664 9652     한계에 맞춰 세움
        BRA    door_hit_wall            ; C666 2007
door_hit_fly
        STA    <<-$0C,X                 ; C668 a714     아직 날아가는 중
        STA    <$1C,X                   ; C66A a7881c   두 번째 스프라이트도 같은 X
        BRA    door_hit_end             ; C66D 203b     다음 프레임에 이어서 밀림
door_hit_wall
        STA    <<-$0C,X                 ; C66F a714     벽 위치에 멈춤
        STA    <$1C,X                   ; C671 a7881c
door_hit_splat
        LDU    <<-6,X                   ; C674 ee1a     지금 애니메이션을 보관해 두고
        STU    <$14,X                   ; C676 ef8814
        LDA    #$01                     ; C679 8601     멈춰 있는 동안은 닿아도 잡히지 않음
        STA    <<$0E,X                  ; C67B a70e
        INC    <<9,X                    ; C67D 6c09     1 -> 2: 벽에 붙어 있음
        ADDB   <tmp_50                  ; C67F db50     적의 종류에 맞는 묶음
door_hit_state
        LDA    obj0_state               ; C681 b62c01   주인공이 상태 2이면
        CMPA   #$02                     ; C684 8102     (쓰이지 않는 상태)
        BEQ    door_hit_pose            ; C686 2702     적의 상태는 그대로
        CLR    <<-$0F,X                 ; C688 6f11     벽에 부딪힌 적의 상태를 0으로
door_hit_pose
        LDU    #char_anim_tbl           ; C68A cedadf   적 애니메이션 표
        JSR    anim_set                 ; C68D bd6660   부딪힌 그림
        BRA    door_hit_end             ; C690 2018     이 프레임은 끝
door_hit_wait
        INC    <<$0A,X                  ; C692 6c0a     벽에 붙어 있던 시간
        LDA    <<$0A,X                  ; C694 a60a
        CMPA   #$30                     ; C696 8130     $30프레임 동안
        BHI    door_hit_recover         ; C698 2205     $30프레임이 지남
        JSR    anim_step                ; C69A bd6667   부딪힌 그림을 움직임
        BRA    door_hit_end             ; C69D 200b
door_hit_recover
        LDU    <$14,X                   ; C69F ee8814   보관한 애니메이션으로 되돌림
        STU    <<-6,X                   ; C6A2 ef1a
        CLR    <<9,X                    ; C6A4 6f09     문에 맞은 상태를 모두 해제
        CLR    <<$0A,X                  ; C6A6 6f0a
        CLR    <<$0E,X                  ; C6A8 6f0e
door_hit_end
        RTS                             ; C6AA 39

* ---- students_step: 방 0에서 앉아 있는 학생과 밀려난 학생(obj2-obj10)을 진행한다
* +$16 = 0이면 밀려나 움직이는 중이다. +$1B가 가리키는 (dx, dy) 목록을 끝(dy = $FF)까지 따라간 뒤
* +$20/+$21에 적힌 자리에 앉는다. 주인공이 그 자리 근처면 빈자리(obj0_20)와 맞바꾼다.
students_step
        PSHS   X                        ; C6AB 3410
        LDX    #obj2_ix                 ; C6AD 8e2c80   X = obj2 + $10
        LDA    #$09                     ; C6B0 8609     아홉 명
        STA    <tmp_50                  ; C6B2 9750
students_loop
        LDA    <<6,X                    ; C6B4 a606     앉아 있는가
        BEQ    student_slide            ; C6B6 271d     밀려나 움직이는 중
        LDA    <$13,X                   ; C6B8 a68813   ? 밀치기를 쉬는 중인가(+$23)
        BEQ    students_skip            ; C6BB 2715     쉬고 있지 않으면 할 일이 없음
        LDA    <frame_lo                ; C6BD 9622     8프레임마다
        ANDA   #$07                     ; C6BF 8407
        CMPA   #$07                     ; C6C1 8107
        BNE    students_skip            ; C6C3 260d
        INC    <<$0E,X                  ; C6C5 6c0e     시간을 세어
        LDA    <<$0E,X                  ; C6C7 a60e
        CMPA   <<$0D,X                  ; C6C9 a10d     학생별 한도(+$1D)에 이르면
        BCS    students_skip            ; C6CB 2505
        CLR    <$13,X                   ; C6CD 6f8813   다시 주인공을 밀칠 수 있게 됨
        CLR    <<$0E,X                  ; C6D0 6f0e
students_skip
        LBRA   students_next            ; C6D2 16009d
student_slide
        LDU    <<$0B,X                  ; C6D5 ee0b     이동 목록에서
        LDD    ,U++                     ; C6D7 ecc1     A = 가로, B = 세로 이동량
        CMPB   #$FF                     ; C6D9 c1ff     $FF면 목록 끝
        BEQ    student_reseat           ; C6DB 272b
        STU    <<$0B,X                  ; C6DD ef0b     다음 항목을 가리켜 둠
        TFR    D,U                      ; C6DF 1f03     이동량을 잠시 보관
        LDA    <<$0A,X                  ; C6E1 a60a     미는 방향이 왼쪽인가
        BEQ    student_slide_right      ; C6E3 270e     0이면 오른쪽으로 밀림
        TFR    U,D                      ; C6E5 1f30
        NEGA                            ; C6E7 40       왼쪽이면 가로 이동을 뒤집는다
        ADDA   <<-$0C,X                 ; C6E8 ab14     현재 X에
        STA    <<-$0C,X                 ; C6EA a714     새 X
        SUBA   #$10                     ; C6EC 8010     두 번째 스프라이트는 16픽셀 왼쪽
        STA    <$1C,X                   ; C6EE a7881c
        BRA    student_slide_y          ; C6F1 200b     세로로
student_slide_right
        TFR    U,D                      ; C6F3 1f30
        ADDA   <<-$0C,X                 ; C6F5 ab14     오른쪽으로 이동
        STA    <<-$0C,X                 ; C6F7 a714     새 X
        ADDA   #$10                     ; C6F9 8b10     두 번째 스프라이트는 16픽셀 오른쪽
        STA    <$1C,X                   ; C6FB a7881c
student_slide_y
        NEGB                            ; C6FE 50       세로 이동량만큼 아래로
        ADDB   <<-$0A,X                 ; C6FF eb16
        STB    <<-$0A,X                 ; C701 e716     새 Y
        STB    <$1E,X                   ; C703 e7881e   두 번째 스프라이트도 같은 높이
        BRA    students_next            ; C706 206a     다음 학생
student_reseat
        LDA    <$10,X                   ; C708 a68810   돌아갈 자리와 주인공의 X 거리
        SUBA   obj0_x                   ; C70B b02c04
        ADDA   #$20                     ; C70E 8b20     32픽셀보다 멀면 그대로 앉음
        CMPA   #$40                     ; C710 8140
        BHI    student_sit              ; C712 2220     멀다
        LDA    <$11,X                   ; C714 a68811   Y 거리
        SUBA   obj0_y                   ; C717 b02c06
        ADDA   #$20                     ; C71A 8b20     역시 32픽셀
        CMPA   #$40                     ; C71C 8140
        BHI    student_sit              ; C71E 2214     멀다
        LDD    <$10,X                   ; C720 ec8810   주인공이 가까이 있으면
        LDY    end_step                 ; C723 10be2c20 비어 있는 자리와 맞바꾸고
        STD    end_step                 ; C727 fd2c20   원래 자리가 새 빈자리가 됨
        STY    <$10,X                   ; C72A 10af8810 이 학생은 빈자리였던 곳에 앉게 됨
        LDA    #$10                     ; C72E 8610     ? 비트 4를 세우지만 바로 아래에서 1로 덮어쓴다
        ORA    <<6,X                    ; C730 aa06
        STA    <<6,X                    ; C732 a706
student_sit
        LDD    <$10,X                   ; C734 ec8810   자리에 앉힌다
        STA    <<-$0C,X                 ; C737 a714
        STA    <$1C,X                   ; C739 a7881c   두 번째 스프라이트는 같은 X
        STB    <<-$0A,X                 ; C73C e716     자리의 Y
        ADDB   #$10                     ; C73E cb10     그리고 16픽셀 위
        STB    <$1E,X                   ; C740 e7881e
        LDA    #$01                     ; C743 8601     앉아 있음
        STA    <<6,X                    ; C745 a706     앉은 상태로
        CLR    bonus_obj_on             ; C747 7f30b8   밀치는 그림을 지움
        CLR    sub8_shove               ; C74A 7f30d0
        LDA    #$00                     ; C74D 8600     다음에 밀릴 때의 방향과
        STA    <<$0A,X                  ; C74F a70a
        LDD    #student_slide_path      ; C751 ccd8fb   이동 목록을 처음으로 되돌림
        STD    <<$0B,X                  ; C754 ed0b
        LDA    <<5,X                    ; C756 a605     학생 종류(+$15)에 맞는 앉은 모습
        BITA   #$01                     ; C758 8501
        BEQ    student_tiles0           ; C75A 270e     비트 0이 0이면 짝수 종류
        CMPA   #$03                     ; C75C 8103     종류 3
        BEQ    student_tiles3           ; C75E 2705
        LDD    #$9F83                   ; C760 cc9f83   종류 1: 아래/위 타일
        BRA    student_set_tiles        ; C763 2008
student_tiles3
        LDD    #$C3C4                   ; C765 ccc3c4   종류 3의 타일
        BRA    student_set_tiles        ; C768 2003
student_tiles0
        LDD    #$9780                   ; C76A cc9780   짝수 종류의 타일
student_set_tiles
        STA    <<-8,X                   ; C76D a718     아래 타일
        STB    <$20,X                   ; C76F e78820   위 타일
students_next
        LEAX   <$38,X                   ; C772 308838   다음 학생
        DEC    <tmp_50                  ; C775 0a50     아홉 명을 모두 처리
        LBNE   students_loop            ; C777 1026ff39
        PULS   X                        ; C77B 3510
        RTS                             ; C77D 39

* ---- find_student_narrow: 객체 X의 바로 위에 겹친 학생을 좁은 범위로 찾는다
* 좌우 8픽셀, 학생이 0-14픽셀 위. 찾으면 캐리 1, U = 학생.
find_student_narrow
        LDU    #obj2_on                 ; C77E ce2c70   obj2부터
        LDB    #$09                     ; C781 c609     아홉 명
find_narrow_loop
        LDA    ,U                       ; C783 a6c4     쓰고 있는 자리인가
        BEQ    find_narrow_next         ; C785 2712
        LDA    <<4,U                    ; C787 a644     X 거리
        SUBA   <<-$0C,X                 ; C789 a014
        ADDA   #$08                     ; C78B 8b08     좌우 8픽셀 이내
        CMPA   #$10                     ; C78D 8110
        BHI    find_narrow_next         ; C78F 2208     X가 떨어져 있음
        LDA    <<6,U                    ; C791 a646     Y 거리
        SUBA   <<-$0A,X                 ; C793 a016
        CMPA   #$0E                     ; C795 810e     0-14픽셀
        BLS    find_narrow_yes          ; C797 2308
find_narrow_next
        LEAU   <$38,U                   ; C799 33c838
        DECB                            ; C79C 5a
        BNE    find_narrow_loop         ; C79D 26e4
        CLRA                            ; C79F 4f       캐리 0 = 없음
        RTS                             ; C7A0 39
find_narrow_yes
        COMA                            ; C7A1 43       캐리 1 = 찾음
        RTS                             ; C7A2 39

* ---- student_shove: 학생 옆에 오래 붙어 있으면 학생이 주인공을 밀쳐 낸다 (방 0)
* X = 주인공. 학생마다 붙어 있던 시간(+$17)을 세어 한도(+$1F)에 이르면 밀치는 그림으로 바꾸고
* 주인공을 학생에게서 $18픽셀 떨어진 곳으로 옮긴다. 밀친 그림은 16프레임 동안 보인다.
student_shove
        LDA    <<2,X                    ; C7A3 a602
        BITA   #$08                     ; C7A5 8508     비트 3 = 밀쳐진 직후
        BEQ    shove_scan               ; C7A7 2716     아니면 학생 검사로
        INC    <<$0C,X                  ; C7A9 6c0c     밀쳐진 뒤의 시간
        LDA    <<$0C,X                  ; C7AB a60c
        CMPA   #$10                     ; C7AD 8110     16프레임이 지나면
        BCS    shove_scan               ; C7AF 250e
        CLR    <<$0C,X                  ; C7B1 6f0c
        CLR    bonus_obj_on             ; C7B3 7f30b8   밀치는 그림을 지우고
        CLR    sub8_shove               ; C7B6 7f30d0   밀치는 중 표시도 지움
        LDA    <<2,X                    ; C7B9 a602
        ANDA   #$F7                     ; C7BB 84f7     밀쳐진 표시를 푼다
        STA    <<2,X                    ; C7BD a702
shove_scan
        LDU    #obj2_on                 ; C7BF ce2c70   obj2부터
        LDB    #$09                     ; C7C2 c609     아홉 명
shove_loop
        LDA    ,U                       ; C7C4 a6c4
        BEQ    shove_next               ; C7C6 2712     빈자리
        LDA    <<-$0C,X                 ; C7C8 a614     X 거리
        SUBA   <<4,U                    ; C7CA a044
        ADDA   #$15                     ; C7CC 8b15     좌우 21픽셀 이내
        CMPA   #$2A                     ; C7CE 812a
        BHI    shove_next               ; C7D0 2208     X가 떨어져 있음
        LDA    <<-$0A,X                 ; C7D2 a616     Y 거리
        SUBA   <<6,U                    ; C7D4 a046
        CMPA   #$0E                     ; C7D6 810e     주인공이 0-13픽셀 위
        BCS    shove_contact            ; C7D8 250c
shove_next
        CLR    <$17,U                   ; C7DA 6fc817   떨어지면 붙어 있던 시간을 되돌림
        LEAU   <$38,U                   ; C7DD 33c838
        DECB                            ; C7E0 5a
        BNE    shove_loop               ; C7E1 26e1     아홉 명을 모두 확인
        LBRA   shove_done               ; C7E3 16008a   아무에게도 붙어 있지 않음
shove_contact
        LDA    <$23,U                   ; C7E6 a6c823   아직 쉬는 중인 학생은 밀치지 않음
        LBNE   shove_done               ; C7E9 10260083
        INC    <$17,U                   ; C7ED 6cc817   붙어 있던 시간
        LDA    <$17,U                   ; C7F0 a6c817
        CMPA   <$1F,U                   ; C7F3 a1c81f   학생별 한도
        BCS    shove_done               ; C7F6 2578
        LDA    <$15,U                   ; C7F8 a6c815   학생 종류에 맞는 밀치는 그림
        BITA   #$01                     ; C7FB 8501
        BEQ    shove_tiles0             ; C7FD 2718     종류의 비트 0이 0
        CMPA   #$03                     ; C7FF 8103     종류 3
        BEQ    shove_tiles3             ; C801 270a
        LDA    #$95                     ; C803 8695     종류 1: 뻗은 부분의 타일
        STA    bonus_obj_tile           ; C805 b730c0
        LDD    #$8B96                   ; C808 cc8b96   몸 타일 아래/위
        BRA    shove_draw               ; C80B 2012
shove_tiles3
        LDA    #$CC                     ; C80D 86cc     종류 3: 뻗은 부분의 타일
        STA    bonus_obj_tile           ; C80F b730c0
        LDD    #$CFCD                   ; C812 cccfcd   몸 타일 아래/위
        BRA    shove_draw               ; C815 2008
shove_tiles0
        LDA    #$9D                     ; C817 869d     짝수 종류: 뻗은 부분의 타일
        STA    bonus_obj_tile           ; C819 b730c0
        LDD    #$889E                   ; C81C cc889e   몸 타일 아래/위
shove_draw
        STA    <<8,U                    ; C81F a748     아래 스프라이트의 타일
        STB    <$30,U                   ; C821 e7c830   위 스프라이트의 타일
        LDA    <<4,U                    ; C824 a644     주인공이 학생의 왼쪽인가
        CMPA   <<-$0C,X                 ; C826 a114
        BHI    shove_left               ; C828 220a
        ADDA   #$10                     ; C82A 8b10     뻗은 부분은 오른쪽 16픽셀
        LDB    #$18                     ; C82C c618     주인공은 오른쪽 $18픽셀로
        STB    <tmp_50                  ; C82E d750     옮길 거리를 보관
        LDB    #$50                     ; C830 c650     속성의 방향 비트
        BRA    shove_place              ; C832 2008
shove_left
        LDB    #$E8                     ; C834 c6e8     주인공은 왼쪽 $18픽셀로
        STB    <tmp_50                  ; C836 d750     옮길 거리(-$18)를 보관
        LDB    #$70                     ; C838 c670     비트 5까지 세운 반대쪽 속성
        SUBA   #$10                     ; C83A 8010     뻗은 부분은 왼쪽 16픽셀
shove_place
        STA    bonus_obj_x              ; C83C b730bc
        LDA    <$2E,U                   ; C83F a6c82e   학생의 위쪽 스프라이트와 같은 높이
        STA    bonus_obj_y              ; C842 b730be   뻗은 부분의 Y
        LDA    <<9,U                    ; C845 a649
        ANDA   #$0F                     ; C847 840f     색만 남기고
        STA    <<9,U                    ; C849 a749
        ORB    <<9,U                    ; C84B ea49     방향 비트를 더함
        STB    <<9,U                    ; C84D e749
        STB    <$31,U                   ; C84F e7c831   위쪽 스프라이트와
        STB    sub8_attr                ; C852 f730c1   뻗은 부분도 같은 속성
        INC    bonus_obj_on             ; C855 7c30b8   뻗은 부분을 켬
        LDA    #$01                     ; C858 8601     밀치는 중
        STA    sub8_shove               ; C85A b730d0   밀치는 그림이 켜져 있다는 표시
        LDA    <<4,U                    ; C85D a644     학생 위치에서
        ADDA   <tmp_50                  ; C85F 9b50     좌우 $18픽셀 떨어진 곳으로 주인공을 옮김
        STA    <<-$0C,X                 ; C861 a714
        STA    <$1C,X                   ; C863 a7881c
        LDA    <<2,X                    ; C866 a602     주인공에게
        ORA    #$08                     ; C868 8a08     밀쳐진 표시
        STA    <<2,X                    ; C86A a702
        LDA    #$10                     ; C86C 8610     학생의 애니메이션 시간 16
        STA    <<$0C,U                  ; C86E a74c
shove_done
        RTS                             ; C870 39

* ---- popup_timers: 점수 표시 등 sub6부터 네 칸의 남은 시간을 줄이고 0이 되면 지운다
popup_timers
        LDU    #popup_on                ; C871 ce3078   sub6부터
        LDB    #$04                     ; C874 c604     네 칸
popup_loop
        LDA    <$12,U                   ; C876 a6c812   시간이 정해지지 않은 칸은 건너뜀
        BEQ    popup_next               ; C879 2707
        DEC    <$12,U                   ; C87B 6ac812   남은 시간을 줄여
        BNE    popup_next               ; C87E 2602
        CLR    ,U                       ; C880 6fc4     다 되면 끔
popup_next
        LEAU   <$20,U                   ; C882 33c820
        DECB                            ; C885 5a
        BNE    popup_loop               ; C886 26ee
        RTS                             ; C888 39

* ---- open_entry_door: 들어온 문(entry_door_no)을 연 그림으로 바꾼다
open_entry_door
        LDA    #$01                     ; C889 8601     1 = 열기
        STA    <want_dir_v              ; C88B 9757
        BRA    entry_door_set           ; C88D 2002

* ---- close_entry_door: 들어온 문(entry_door_no)을 닫은 그림으로 바꾼다
close_entry_door
        CLR    <want_dir_v              ; C88F 0f57     0 = 닫기
entry_door_set
        LDU    #door_slots              ; C891 ce3120
        LDA    <entry_door_no           ; C894 968c     들어온 문의 번호
        DECA                            ; C896 4a
        LDB    #$08                     ; C897 c608     문 칸은 8바이트
        MUL                             ; C899 3d
        LEAU   D,U                      ; C89A 33cb     U = 들어온 문의 칸
        LDA    <want_dir_v              ; C89C 9657     열기인가 닫기인가
        BEQ    entry_door_close         ; C89E 270f
        CLR    <<2,U                    ; C8A0 6f42     열린 시간을 처음부터
        INC    <<1,U                    ; C8A2 6c41     열림
        LDA    ,U                       ; C8A4 a6c4     문 번호
        DECA                            ; C8A6 4a
        PSHS   X                        ; C8A7 3410     호출자의 X 보존
        JSR    draw_door                ; C8A9 bdc33d   열린 문을 그림
        PULS   X                        ; C8AC 3510
        RTS                             ; C8AE 39
entry_door_close
        CLR    <<1,U                    ; C8AF 6f41     닫힘
        CLR    <<2,U                    ; C8B1 6f42     시간도 되돌림
        LDA    ,U                       ; C8B3 a6c4     문 번호
        DECA                            ; C8B5 4a
        ADDA   #$16                     ; C8B6 8b16     닫힌 문 그림은 $16번부터
        PSHS   X                        ; C8B8 3410
        JSR    draw_door                ; C8BA bdc33d   닫힌 문을 그림
        PULS   X                        ; C8BD 3510
entry_door_done
        RTS                             ; C8BF 39

* ---- check_enemy_hit: 주인공이 던진 물건(obj2-obj4)이 적에게 맞았는지 방별로 검사한다
check_enemy_hit
        LDU    #enemy_hit_tbl           ; C8C0 cef6c0   방별 루틴 표
        LDA    <stage                   ; C8C3 9671     방 번호로 고름
        LSLA                            ; C8C5 48
        JMP    [A,U]                    ; C8C6 6ed6     고른 루틴이 바로 돌아감

* ---- enemy_hit_none: 방 0-3에는 던질 물건이 없다
enemy_hit_none
        RTS                             ; C8C8 39

* ---- enemy_hit_scan: 방 4, 5, 6 - 적 obj1, obj13, obj10, obj9를 차례로 검사
* 방 6에서는 obj2, obj3이 적이지만 +$13(비행 표시)이 0이라 아무 일도 하지 않는다. MAME 실행에서도 방 6에서는 비교까지 간 적이 없다.
enemy_hit_scan
        LDU    #obj1_ix                 ; C8C9 ce2c48   첫 번째 적
        BSR    enemy_hit_one            ; C8CC 8d0d
        LDU    #obj13_ix                ; C8CE ce2ee8   두 번째 적
        BSR    enemy_hit_one            ; C8D1 8d08
        LDU    #obj10_ix                ; C8D3 ce2e40   방에 따라 나오는 적
        BSR    enemy_hit_one            ; C8D6 8d03
        LDU    #obj9_ix                 ; C8D8 ce2e08   마지막은 아래로 이어서 검사

* ---- enemy_hit_one: 적 U를 물건 세 개와 비교한다. 맞으면 점수를 띄우고 적을 쓰러뜨린다
enemy_hit_one
        LDX    #obj2_ix                 ; C8DB 8e2c80   물건은 obj2부터
        LDA    #$03                     ; C8DE 8603     세 개
        LDB    <<-$10,U                 ; C8E0 e650     없는 적이면 끝
        BEQ    entry_door_done          ; C8E2 27db
        LDB    <<-$0F,U                 ; C8E4 e651
        CMPB   #$0A                     ; C8E6 c10a     이미 쓰러진 적이면 끝
        BEQ    entry_door_done          ; C8E8 27d5     쓰러져 있으면 물건이 지나감
enemy_hit_loop
        LDB    <<-$10,X                 ; C8EA e610     쓰고 있는 물건인가
        LBEQ   enemy_hit_next           ; C8EC 10270083
        LDB    <<3,X                    ; C8F0 e603     +$13이 0이면 날고 있지 않음
        BEQ    enemy_hit_next           ; C8F2 277f
        LDB    <$1C,U                   ; C8F4 e6c81c   적의 두 번째 스프라이트와 X 거리
        SUBB   <<-$0C,X                 ; C8F7 e014
        ADDB   #$0A                     ; C8F9 cb0a     좌우 10픽셀 이내 (mikie는 11)
        CMPB   #$14                     ; C8FB c114
        BHI    enemy_hit_next           ; C8FD 2274     X가 떨어져 있음
        LDB    <$1E,U                   ; C8FF e6c81e   Y 거리
        SUBB   <<-$0A,X                 ; C902 e016
        ADDB   #$0A                     ; C904 cb0a     위아래 10픽셀 이내 (mikie는 12)
        CMPB   #$14                     ; C906 c114
        BHI    enemy_hit_next           ; C908 2269     Y가 떨어져 있음
        PSHS   U                        ; C90A 3440
        LDA    <<-$0C,U                 ; C90C a654     점수 표시 위치: 적의
        LDB    <<-$0A,U                 ; C90E e656
        ADDB   #$18                     ; C910 cb18     $18픽셀 위
        TFR    D,U                      ; C912 1f03
        LDA    #$01                     ; C914 8601     점수 그림 1번(점수 더하기 작업 인자 2)
        JSR    award_points             ; C916 bd96ea   점수 표시와 점수 더하기
        PULS   U                        ; C919 3540
        PSHS   U                        ; C91B 3440
        JSR    shot_hit_sound           ; C91D bdb29d   물건 종류에 맞는 명중 소리
        PULS   U                        ; C920 3540
        LDA    <stage                   ; C922 9671     방 4이면
        CMPA   #$04                     ; C924 8104
        BNE    enemy_hit_room5          ; C926 2604
        LDB    #$05                     ; C928 c605     쓰러지는 애니메이션 5번
        STB    <knock_anim              ; C92A d75f
enemy_hit_room5
        CMPA   #$05                     ; C92C 8105     방 5이면
        BNE    enemy_hit_clear          ; C92E 2604
        LDB    #$06                     ; C930 c606     쓰러지는 애니메이션 6번 (방 6에서는 앞의 값이 그대로 쓰임)
        STB    <knock_anim              ; C932 d75f
enemy_hit_clear
        CLRB                            ; C934 5f       맞은 물건을 없앤다
        STB    <<-$10,X                 ; C935 e710     +0 사용 안 함
        STB    <<-$0E,X                 ; C937 e712     물건의 상태, 비행 표시, 보조 값도 지움
        STB    <<3,X                    ; C939 e703
        STB    <<5,X                    ; C93B e705

* ---- knock_down: 적 U를 상태 $0A(쓰러짐)로 만들고 쓰러져 있을 시간을 정한다
* knock_anim = 애니메이션 번호. 방에 오래 있어도 쓰러져 있는 시간은 줄지 않는다 (mikie는 줄어든다).
knock_down
        LDB    <$12,U                   ; C93D e6c812   적의 표시 (+$22)
        ANDB   #$FE                     ; C940 c4fe     비트 0(비틀거림)을 내림
        STB    <$12,U                   ; C942 e7c812   저장
        LDB    #$0A                     ; C945 c60a     상태 $0A = 쓰러짐
        STB    <<-$0F,U                 ; C947 e751
        LDB    <stage                   ; C949 d671     방에 따라
        CMPB   #$06                     ; C94B c106     방 6은
        BNE    knock_down_long          ; C94D 2604
        LDB    #$60                     ; C94F c660     $60프레임으로 짧음
        BRA    knock_down_set           ; C951 2002
knock_down_long
        LDB    #$FF                     ; C953 c6ff     다른 방은 $FF프레임(약 4초)
knock_down_set
        STB    <<-$0D,U                 ; C955 e753     쓰러져 있을 시간
        LDB    <<-$0C,U                 ; C957 e654     쓰러진 X를 +$36에 보관
        STB    <$26,U                   ; C959 e7c826   +$36
        LDY    #char_anim_tbl           ; C95C 108edadf 적 종류별 애니메이션 묶음 표
        LDB    <$17,U                   ; C960 e6c817   +$27의 상위 3비트가 적의 종류
        LSRB                            ; C963 54
        LSRB                            ; C964 54
        LSRB                            ; C965 54
        LSRB                            ; C966 54
        LSRB                            ; C967 54       (다섯 번 밀어 종류를 꺼냄)
        LSLB                            ; C968 58       포인터 색인
        TFR    U,X                      ; C969 1f31     anim_set은 X를 객체로 쓴다
        LDU    B,Y                      ; C96B eea5     U = 이 적의 애니메이션 묶음
        LDB    <knock_anim              ; C96D d65f     정해 둔 쓰러지는 애니메이션
        JSR    anim_set                 ; C96F bd6660   쓰러지는 그림을 시작
        RTS                             ; C972 39
enemy_hit_next
        LEAX   <$38,X                   ; C973 308838   다음 물건
        DECA                            ; C976 4a       물건 세 개를 모두 볼 때까지
        LBNE   enemy_hit_loop           ; C977 1026ff6f
        RTS                             ; C97B 39       맞은 물건 없음
