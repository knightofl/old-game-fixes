* zone_check.asm - $99D9 부터

* ---- check_furniture: 걸어간 자리가 가구와 겹치면 밀어낸다
* X = 움직이는 객체. 캐리 1 = 막힘. 캐리 0이고 A가 0이 아니면 빈 의자 번호이며 U가 그 좌석 항목을 가리킨다.
* 방 0은 좌석표(seat_front 등), 방 4-6은 zone_ptr의 장애물 표, 나머지 방은 검사하지 않는다.
check_furniture
        LDA    <stage                   ; 99D9 9671     방 번호
        BEQ    seat_check               ; 99DB 2714     방 0은 책상과 의자
        CMPA   #$04                     ; 99DD 8104     방 4-6은 장애물 표
        LBEQ   obstacle_room            ; 99DF 10270131
        CMPA   #$05                     ; 99E3 8105     방 5
        LBEQ   obstacle_room            ; 99E5 1027012b
        CMPA   #$06                     ; 99E9 8106     방 6
        LBEQ   obstacle_room            ; 99EB 10270125
        CLRA                            ; 99EF 4f       다른 방은 언제나 통과
        RTS                             ; 99F0 39
seat_check
        LDU    #seat_front              ; 99F1 cedfd9   Y로 책상 줄을 고른다. 맨 위는 교탁 줄
        LDA    <<-$0C,X                 ; 99F4 a614     A = X좌표
        LDB    <<-$0A,X                 ; 99F6 e616     B = Y좌표
        CMPB   #$90                     ; 99F8 c190     $90보다 위
        BHI    seat_loop                ; 99FA 2211
        LDU    #seat_row1               ; 99FC cedfe3   윗줄 책상 3개
        CMPB   #$68                     ; 99FF c168     $68보다 위
        BHI    seat_loop                ; 9A01 220a
        LDU    #seat_row2               ; 9A03 cedfff   가운뎃줄 책상 3개
        CMPB   #$40                     ; 9A06 c140     $40보다 위
        BHI    seat_loop                ; 9A08 2203
        LDU    #seat_row3               ; 9A0A cee01b   아랫줄 책상 3개
seat_loop
        CMPA   <<1,U                    ; 9A0D a141     왼쪽 끝보다 왼쪽
        LBCS   seat_next                ; 9A0F 102500b5
        CMPA   <<2,U                    ; 9A13 a142     오른쪽 끝보다 오른쪽
        LBHI   seat_next                ; 9A15 102200af 이 책상과 겹치지 않는다
        CMPB   <<3,U                    ; 9A19 e143     위 끝보다 위
        BHI    seat_outside             ; 9A1B 2211
        CMPB   <<8,U                    ; 9A1D e148     아래 끝보다 아래
        BCS    seat_outside             ; 9A1F 250d
        CMPX   #obj0_ix                 ; 9A21 8c2c10   주인공만
        BNE    seat_inside              ; 9A24 2618
        LDA    #$04                     ; 9A26 8604     +$12 비트 2 = 책상 범위 안
        ORA    <<2,X                    ; 9A28 aa02     비트 2를 더한다
        STA    <<2,X                    ; 9A2A a702     표시해 둔다
        BRA    seat_inside              ; 9A2C 2010
seat_outside
        CMPX   #obj0_ix                 ; 9A2E 8c2c10   주인공이 아니면 다음 책상
        LBNE   seat_next                ; 9A31 10260093
        LDA    #$FB                     ; 9A35 86fb     범위 표시를 지운다
        ANDA   <<2,X                    ; 9A37 a402
        STA    <<2,X                    ; 9A39 a702
        LBRA   seat_next                ; 9A3B 16008a
seat_inside
        LDA    <<-3,X                   ; 9A3E a61d     상하로 걷는 중이면
        BITA   #$01                     ; 9A40 8501     비트 0 = 상하 방향
        BNE    seat_push                ; 9A42 2642     옆으로 밀어낸다
        LDA    ,U                       ; 9A44 a6c4     $FF = 앉을 수 없는 가구
        CMPA   #$FF                     ; 9A46 81ff     가구면 밀어낸다
        BEQ    seat_push                ; 9A48 273c
        CMPX   #obj0_ix                 ; 9A4A 8c2c10   주인공만 앉을 수 있다
        BNE    seat_push                ; 9A4D 2637
        CMPB   <<7,U                    ; 9A4F e147     아래쪽 의자 높이보다 위인가
        BHI    seat_upper               ; 9A51 2207
        LDA    <<7,U                    ; 9A53 a647     의자 높이에 맞춘다
        INCA                            ; 9A55 4c
        STA    <<-$0A,X                 ; 9A56 a716     1픽셀 위
        BRA    seat_enter               ; 9A58 200f
seat_upper
        CMPB   <<4,U                    ; 9A5A e144     윗부분에 걸렸는가
        BCS    seat_enter               ; 9A5C 250b
        SUBB   #$04                     ; 9A5E c004     4픽셀 여유
        CMPB   <<4,U                    ; 9A60 e144     그래도 위면 책상 뒤쪽
        BHI    seat_top_edge            ; 9A62 2213
        LDA    <<4,U                    ; 9A64 a644     의자 높이에 맞춘다
        DECA                            ; 9A66 4a
        STA    <<-$0A,X                 ; 9A67 a716     1픽셀 아래
seat_enter
        PSHS   U                        ; 9A69 3440     좌석 항목을 보관
        JSR    find_student             ; 9A6B bdc5cf   이 자리에 학생이 있는가
        PULS   U                        ; 9A6E 3540
        BCS    seat_blocked             ; 9A70 2503     있으면 막힌다
        LDA    ,U                       ; 9A72 a6c4     A = 의자 번호, 캐리 0. 호출한 쪽이 앉힌다($7D9C)
        RTS                             ; 9A74 39
seat_blocked
        COMA                            ; 9A75 43       캐리 1 = 막힘
        RTS                             ; 9A76 39
seat_top_edge
        TFR    B,A                      ; 9A77 1f98     위쪽 끝까지 6픽셀 이내면
        ADDA   #$0A                     ; 9A79 8b0a     -4 + 10 = 6픽셀
        CMPA   <<3,U                    ; 9A7B a143
        BCS    seat_blocked             ; 9A7D 25f6     멀면 막힘
        LDA    <<3,U                    ; 9A7F a643     책상 위쪽 가장자리로 비켜 준다
        INCA                            ; 9A81 4c
        STA    <<-$0A,X                 ; 9A82 a716
        CLRA                            ; 9A84 4f       통과
        RTS                             ; 9A85 39
seat_push
        LDA    <<-3,X                   ; 9A86 a61d     걷는 방향
        BITA   #$01                     ; 9A88 8501
        BNE    seat_push_side           ; 9A8A 261d     상하면 X를 고친다
        LDA    <<-$0A,X                 ; 9A8C a616     좌우로 걷다가 부딪혔다
        LDB    <<3,U                    ; 9A8E e643     위쪽 가장자리 + 1
        INCB                            ; 9A90 5c
        ADDA   #$06                     ; 9A91 8b06     6픽셀 이내면
        CMPA   <<3,U                    ; 9A93 a143     위 가장자리까지의 거리
        BHI    seat_push_y              ; 9A95 2209     위로 비켜 간다
        LDB    <<8,U                    ; 9A97 e648     아래쪽 가장자리 - 1
        DECB                            ; 9A99 5a
        SUBA   #$08                     ; 9A9A 8008     6 - 8 = -2픽셀
        CMPA   <<8,U                    ; 9A9C a148     아래 가장자리까지의 거리
        BHI    seat_hit                 ; 9A9E 2224     가장자리에서 멀면 그대로 막힌다
seat_push_y
        STB    <<-$0A,X                 ; 9AA0 e716     가장자리에 맞춘다
        ADDB   #$10                     ; 9AA2 cb10
        STB    <$1E,X                   ; 9AA4 e7881e   두 번째 스프라이트도
        BRA    seat_hit                 ; 9AA7 201b
seat_push_side
        LDA    <<-$0C,X                 ; 9AA9 a614     상하로 걷다가 부딪혔다
        LDB    <<1,U                    ; 9AAB e641     왼쪽 가장자리 - 1
        DECB                            ; 9AAD 5a
        SUBA   #$04                     ; 9AAE 8004     4픽셀 이내면
        CMPA   <<1,U                    ; 9AB0 a141     왼쪽 가장자리까지의 거리
        BCS    seat_push_x              ; 9AB2 2509     왼쪽으로 비켜 간다
        LDB    <<2,U                    ; 9AB4 e642     오른쪽 가장자리 + 1
        INCB                            ; 9AB6 5c
        ADDA   #$08                     ; 9AB7 8b08     -4 + 8 = 4픽셀
        CMPA   <<2,U                    ; 9AB9 a142     오른쪽 가장자리까지의 거리
        BCS    seat_hit                 ; 9ABB 2507     가장자리에서 멀면 그대로 막힌다
seat_push_x
        STB    <<-$0C,X                 ; 9ABD e714
        STB    <$1C,X                   ; 9ABF e7881c   두 번째 스프라이트도
        BRA    seat_hit                 ; 9AC2 2000
seat_hit
        COMA                            ; 9AC4 43       막힘
        RTS                             ; 9AC5 39
        CLRA                            ; 9AC6 4f       닿지 않는 명령
        RTS                             ; 9AC7 39
seat_next
        LEAU   <<9,U                    ; 9AC8 3349     9바이트 항목
        TST    ,U                       ; 9ACA 6dc4     0 = 줄의 끝
        LBNE   seat_loop                ; 9ACC 1026ff3d 다음 가구를 검사
        CLRA                            ; 9AD0 4f       겹치는 가구가 없다
        RTS                             ; 9AD1 39

* ---- check_missile: 던져진 물건이 벽이나 가구에 닿았는지 검사한다 (캐리 1 = 닿음)
* X = 물건(작은 객체). 물건의 움직임 처리 $B28C와 $B3E1 부근에서 부른다.
* 양쪽 벽은 비스듬해서 Y가 클수록 안쪽으로 들어온다(side_wall_x). 오른쪽 벽은 왼쪽 값의 1의 보수다.
check_missile
        LDA    <stage                   ; 9AD2 9671     방 번호로
        LSLA                            ; 9AD4 48
        LDU    #missile_obs_tbl         ; 9AD5 cee037   물건용 장애물 표를 고른다
        LDU    A,U                      ; 9AD8 eec6     U = 표
        BSR    check_obstacles          ; 9ADA 8d3a     장애물 검사
        BCS    missile_rts              ; 9ADC 2535     닿았다
        LDA    <<-$0A,X                 ; 9ADE a616     위쪽 벽
        CMPA   #$C0                     ; 9AE0 81c0     Y $C0을 넘으면 닿음
        BHI    missile_hit              ; 9AE2 222e
        LDU    #side_wall_x             ; 9AE4 cedfd1   벽 위치표
        LDB    <<-$0A,X                 ; 9AE7 e616     Y를 16픽셀 단위로
        LSRB                            ; 9AE9 54
        LSRB                            ; 9AEA 54
        LSRB                            ; 9AEB 54
        LSRB                            ; 9AEC 54
        TST    <<-$0C,X                 ; 9AED 6d14     X의 부호로 좌우 반쪽을 나눈다
        BMI    missile_right_half       ; 9AEF 2b10     오른쪽 반이면
        SUBB   #$05                     ; 9AF1 c005     표는 Y $50부터
        BMI    missile_low_left         ; 9AF3 2b04     더 아래는
        LDB    B,U                      ; 9AF5 e6c5     왼쪽 벽의 X
        BRA    missile_left             ; 9AF7 2002
missile_low_left
        LDB    <<7,U                    ; 9AF9 e647     마지막 칸 = 가장 바깥쪽
missile_left
        CMPB   <<-$0C,X                 ; 9AFB e114     벽보다 왼쪽이면 닿음
        BHI    missile_hit              ; 9AFD 2213
missile_clear
        CLRA                            ; 9AFF 4f       닿지 않았다
        RTS                             ; 9B00 39
missile_right_half
        SUBB   #$05                     ; 9B01 c005     오른쪽 반도 같은 표
        BPL    missile_wall_x           ; 9B03 2a04
        LDA    <<7,U                    ; 9B05 a647     가장 바깥쪽
        BRA    missile_right            ; 9B07 2002
missile_wall_x
        LDA    B,U                      ; 9B09 a6c5     이 높이의 벽 위치
missile_right
        COMA                            ; 9B0B 43       좌우 대칭 위치
        CMPA   <<-$0C,X                 ; 9B0C a114     벽보다 오른쪽이면 닿음
        BCS    missile_hit              ; 9B0E 2502
        BRA    missile_clear            ; 9B10 20ed
missile_hit
        COMA                            ; 9B12 43       닿았다
missile_rts
        RTS                             ; 9B13 39
obstacle_room
        LDU    <zone_ptr                ; 9B14 deb4     이 방의 장애물 표

* ---- check_obstacles: 장애물 표(4바이트 항목: Y 위, Y 아래, X 왼쪽, X 오른쪽, 0으로 끝)와 겹치는지 검사한다
* 겹치면 캐리 1. 걷는 객체(+$27이 0이 아님)는 가까운 가장자리로 8픽셀까지 비켜 세운다.
check_obstacles
        TST    ,U                       ; 9B16 6dc4     표의 끝
        BEQ    obstacle_clear           ; 9B18 2763     끝이면 통과
        LDA    <<-$0C,X                 ; 9B1A a614     A = X좌표
        LDB    <<-$0A,X                 ; 9B1C e616     B = Y좌표
        CMPA   <<2,U                    ; 9B1E a142     왼쪽 끝보다 왼쪽
        BCS    obstacle_next            ; 9B20 2555
        CMPA   <<3,U                    ; 9B22 a143     오른쪽 끝보다 오른쪽
        BHI    obstacle_next            ; 9B24 2251
        CMPB   ,U                       ; 9B26 e1c4     위 끝보다 위
        BHI    obstacle_next            ; 9B28 224d
        CMPB   <<1,U                    ; 9B2A e141     아래 끝보다 아래
        BCS    obstacle_next            ; 9B2C 2549
        LDA    <$17,X                   ; 9B2E a68817   +$27(종류와 속도)이 0이면 던져진 물건
        BNE    obstacle_push            ; 9B31 2602
        COMA                            ; 9B33 43       위치를 고치지 않고 닿음만 알린다
        RTS                             ; 9B34 39
obstacle_push
        LDA    <<-3,X                   ; 9B35 a61d     걷는 방향
        BITA   #$01                     ; 9B37 8501     비트 0 = 상하 방향
        BNE    obstacle_push_side       ; 9B39 261d     상하면 X를 고친다
        LDA    <<-$0A,X                 ; 9B3B a616     좌우로 걷다가 부딪혔다
        LDB    ,U                       ; 9B3D e6c4     위쪽 가장자리 + 1
        INCB                            ; 9B3F 5c
        ADDA   #$08                     ; 9B40 8b08     8픽셀 이내면
        CMPA   ,U                       ; 9B42 a1c4     위 가장자리까지의 거리
        BHI    obstacle_push_y          ; 9B44 2209     위로 비켜 간다
        LDB    <<1,U                    ; 9B46 e641     아래쪽 가장자리 - 1
        DECB                            ; 9B48 5a
        SUBA   #$10                     ; 9B49 8010     8 - 16 = -8픽셀
        CMPA   <<1,U                    ; 9B4B a141     아래 가장자리까지의 거리
        BHI    obstacle_hit             ; 9B4D 2224     가장자리에서 멀면 그대로
obstacle_push_y
        STB    <<-$0A,X                 ; 9B4F e716     가장자리에 맞춘다
        ADDB   #$10                     ; 9B51 cb10
        STB    <$1E,X                   ; 9B53 e7881e   두 번째 스프라이트도
        BRA    obstacle_hit             ; 9B56 201b
obstacle_push_side
        LDA    <<-$0C,X                 ; 9B58 a614     상하로 걷다가 부딪혔다
        LDB    <<2,U                    ; 9B5A e642     왼쪽 가장자리 - 1
        DECB                            ; 9B5C 5a
        SUBA   #$08                     ; 9B5D 8008     8픽셀 이내면
        CMPA   <<2,U                    ; 9B5F a142     왼쪽 가장자리까지의 거리
        BCS    obstacle_push_x          ; 9B61 2509     왼쪽으로 비켜 간다
        LDB    <<3,U                    ; 9B63 e643     오른쪽 가장자리 + 1
        INCB                            ; 9B65 5c
        ADDA   #$10                     ; 9B66 8b10     -8 + 16 = 8픽셀
        CMPA   <<3,U                    ; 9B68 a143     오른쪽 가장자리까지의 거리
        BCS    obstacle_hit             ; 9B6A 2507     가장자리에서 멀면 그대로
obstacle_push_x
        STB    <<-$0C,X                 ; 9B6C e714
        STB    <$1C,X                   ; 9B6E e7881c   두 번째 스프라이트도
        BRA    obstacle_hit             ; 9B71 2000
obstacle_hit
        COMA                            ; 9B73 43       막힘
        RTS                             ; 9B74 39
        CLRA                            ; 9B75 4f       닿지 않는 명령
        RTS                             ; 9B76 39
obstacle_next
        LEAU   <<4,U                    ; 9B77 3344     다음 항목
        LDA    ,U                       ; 9B79 a6c4     끝 표시인가
        BNE    check_obstacles          ; 9B7B 2699     0이 아니면 계속
obstacle_clear
        CLRA                            ; 9B7D 4f       겹치지 않았다
        RTS                             ; 9B7E 39
