* zone_check.asm - $99C7 부터

* ---- check_furniture: 걸어간 자리가 가구와 겹치면 밀어낸다
* X = 움직이는 객체. 캐리 1 = 막힘. 캐리 0이고 A가 0이 아니면 빈 의자 번호이며 U가 그 좌석 항목을 가리킨다.
* 방 0은 좌석표(seat_front 등), 방 4-6은 zone_ptr의 장애물 표, 나머지 방은 검사하지 않는다.
check_furniture
        LDA    <stage                   ; 99C7 9671     방 번호
        BEQ    seat_check               ; 99C9 2714     방 0은 책상과 의자
        CMPA   #$04                     ; 99CB 8104     방 4-6은 장애물 표
        LBEQ   obstacle_room            ; 99CD 10270131
        CMPA   #$05                     ; 99D1 8105     방 5
        LBEQ   obstacle_room            ; 99D3 1027012b
        CMPA   #$06                     ; 99D7 8106     방 6
        LBEQ   obstacle_room            ; 99D9 10270125
        CLRA                            ; 99DD 4f       다른 방은 언제나 통과
        RTS                             ; 99DE 39
seat_check
        LDU    #seat_front              ; 99DF cee195   Y로 책상 줄을 고른다. 맨 위는 교탁 줄
        LDA    <<-$0C,X                 ; 99E2 a614     A = X좌표
        LDB    <<-$0A,X                 ; 99E4 e616     B = Y좌표
        CMPB   #$90                     ; 99E6 c190     $90보다 위
        BHI    seat_loop                ; 99E8 2211
        LDU    #seat_row1               ; 99EA cee19f   윗줄 책상 3개
        CMPB   #$68                     ; 99ED c168     $68보다 위
        BHI    seat_loop                ; 99EF 220a
        LDU    #seat_row2               ; 99F1 cee1bb   가운뎃줄 책상 3개
        CMPB   #$40                     ; 99F4 c140     $40보다 위
        BHI    seat_loop                ; 99F6 2203
        LDU    #seat_row3               ; 99F8 cee1d7   아랫줄 책상 3개
seat_loop
        CMPA   <<1,U                    ; 99FB a141     왼쪽 끝보다 왼쪽
        LBCS   seat_next                ; 99FD 102500b5
        CMPA   <<2,U                    ; 9A01 a142     오른쪽 끝보다 오른쪽
        LBHI   seat_next                ; 9A03 102200af 이 책상과 겹치지 않는다
        CMPB   <<3,U                    ; 9A07 e143     위 끝보다 위
        BHI    seat_outside             ; 9A09 2211
        CMPB   <<8,U                    ; 9A0B e148     아래 끝보다 아래
        BCS    seat_outside             ; 9A0D 250d
        CMPX   #obj0_ix                 ; 9A0F 8c2c10   주인공만
        BNE    seat_inside              ; 9A12 2618
        LDA    #$04                     ; 9A14 8604     +$12 비트 2 = 책상 범위 안
        ORA    <<2,X                    ; 9A16 aa02     비트 2를 더한다
        STA    <<2,X                    ; 9A18 a702     표시해 둔다
        BRA    seat_inside              ; 9A1A 2010
seat_outside
        CMPX   #obj0_ix                 ; 9A1C 8c2c10   주인공이 아니면 다음 책상
        LBNE   seat_next                ; 9A1F 10260093
        LDA    #$FB                     ; 9A23 86fb     범위 표시를 지운다
        ANDA   <<2,X                    ; 9A25 a402
        STA    <<2,X                    ; 9A27 a702
        LBRA   seat_next                ; 9A29 16008a
seat_inside
        LDA    <<-3,X                   ; 9A2C a61d     상하로 걷는 중이면
        BITA   #$01                     ; 9A2E 8501     비트 0 = 상하 방향
        BNE    seat_push                ; 9A30 2642     옆으로 밀어낸다
        LDA    ,U                       ; 9A32 a6c4     $FF = 앉을 수 없는 가구
        CMPA   #$FF                     ; 9A34 81ff     가구면 밀어낸다
        BEQ    seat_push                ; 9A36 273c
        CMPX   #obj0_ix                 ; 9A38 8c2c10   주인공만 앉을 수 있다
        BNE    seat_push                ; 9A3B 2637
        CMPB   <<7,U                    ; 9A3D e147     아래쪽 의자 높이보다 위인가
        BHI    seat_upper               ; 9A3F 2207
        LDA    <<7,U                    ; 9A41 a647     의자 높이에 맞춘다
        INCA                            ; 9A43 4c
        STA    <<-$0A,X                 ; 9A44 a716     1픽셀 위
        BRA    seat_enter               ; 9A46 200f
seat_upper
        CMPB   <<4,U                    ; 9A48 e144     윗부분에 걸렸는가
        BCS    seat_enter               ; 9A4A 250b
        SUBB   #$04                     ; 9A4C c004     4픽셀 여유
        CMPB   <<4,U                    ; 9A4E e144     그래도 위면 책상 뒤쪽
        BHI    seat_top_edge            ; 9A50 2213
        LDA    <<4,U                    ; 9A52 a644     의자 높이에 맞춘다
        DECA                            ; 9A54 4a
        STA    <<-$0A,X                 ; 9A55 a716     1픽셀 아래
seat_enter
        PSHS   U                        ; 9A57 3440     좌석 항목을 보관
        JSR    find_student             ; 9A59 bdc6d6   이 자리에 학생이 있는가
        PULS   U                        ; 9A5C 3540
        BCS    seat_blocked             ; 9A5E 2503     있으면 막힌다
        LDA    ,U                       ; 9A60 a6c4     A = 의자 번호, 캐리 0. 호출한 쪽이 앉힌다($7DB1)
        RTS                             ; 9A62 39
seat_blocked
        COMA                            ; 9A63 43       캐리 1 = 막힘
        RTS                             ; 9A64 39
seat_top_edge
        TFR    B,A                      ; 9A65 1f98     위쪽 끝까지 6픽셀 이내면
        ADDA   #$0A                     ; 9A67 8b0a     -4 + 10 = 6픽셀
        CMPA   <<3,U                    ; 9A69 a143
        BCS    seat_blocked             ; 9A6B 25f6     멀면 막힘
        LDA    <<3,U                    ; 9A6D a643     책상 위쪽 가장자리로 비켜 준다
        INCA                            ; 9A6F 4c
        STA    <<-$0A,X                 ; 9A70 a716
        CLRA                            ; 9A72 4f       통과
        RTS                             ; 9A73 39
seat_push
        LDA    <<-3,X                   ; 9A74 a61d     걷는 방향
        BITA   #$01                     ; 9A76 8501
        BNE    seat_push_side           ; 9A78 261d     상하면 X를 고친다
        LDA    <<-$0A,X                 ; 9A7A a616     좌우로 걷다가 부딪혔다
        LDB    <<3,U                    ; 9A7C e643     위쪽 가장자리 + 1
        INCB                            ; 9A7E 5c
        ADDA   #$06                     ; 9A7F 8b06     6픽셀 이내면
        CMPA   <<3,U                    ; 9A81 a143     위 가장자리까지의 거리
        BHI    seat_push_y              ; 9A83 2209     위로 비켜 간다
        LDB    <<8,U                    ; 9A85 e648     아래쪽 가장자리 - 1
        DECB                            ; 9A87 5a
        SUBA   #$08                     ; 9A88 8008     6 - 8 = -2픽셀
        CMPA   <<8,U                    ; 9A8A a148     아래 가장자리까지의 거리
        BHI    seat_hit                 ; 9A8C 2224     가장자리에서 멀면 그대로 막힌다
seat_push_y
        STB    <<-$0A,X                 ; 9A8E e716     가장자리에 맞춘다
        ADDB   #$10                     ; 9A90 cb10
        STB    <$1E,X                   ; 9A92 e7881e   두 번째 스프라이트도
        BRA    seat_hit                 ; 9A95 201b
seat_push_side
        LDA    <<-$0C,X                 ; 9A97 a614     상하로 걷다가 부딪혔다
        LDB    <<1,U                    ; 9A99 e641     왼쪽 가장자리 - 1
        DECB                            ; 9A9B 5a
        SUBA   #$04                     ; 9A9C 8004     4픽셀 이내면
        CMPA   <<1,U                    ; 9A9E a141     왼쪽 가장자리까지의 거리
        BCS    seat_push_x              ; 9AA0 2509     왼쪽으로 비켜 간다
        LDB    <<2,U                    ; 9AA2 e642     오른쪽 가장자리 + 1
        INCB                            ; 9AA4 5c
        ADDA   #$08                     ; 9AA5 8b08     -4 + 8 = 4픽셀
        CMPA   <<2,U                    ; 9AA7 a142     오른쪽 가장자리까지의 거리
        BCS    seat_hit                 ; 9AA9 2507     가장자리에서 멀면 그대로 막힌다
seat_push_x
        STB    <<-$0C,X                 ; 9AAB e714
        STB    <$1C,X                   ; 9AAD e7881c   두 번째 스프라이트도
        BRA    seat_hit                 ; 9AB0 2000
seat_hit
        COMA                            ; 9AB2 43       막힘
        RTS                             ; 9AB3 39
        CLRA                            ; 9AB4 4f       닿지 않는 명령
        RTS                             ; 9AB5 39
seat_next
        LEAU   <<9,U                    ; 9AB6 3349     9바이트 항목
        TST    ,U                       ; 9AB8 6dc4     0 = 줄의 끝
        LBNE   seat_loop                ; 9ABA 1026ff3d 다음 가구를 검사
        CLRA                            ; 9ABE 4f       겹치는 가구가 없다
        RTS                             ; 9ABF 39

* ---- check_missile: 던져진 물건이 벽이나 가구에 닿았는지 검사한다 (캐리 1 = 닿음)
* X = 물건(작은 객체). 물건의 움직임 처리 $B2B2와 $B407 부근에서 부른다.
* 양쪽 벽은 비스듬해서 Y가 클수록 안쪽으로 들어온다(side_wall_x). 오른쪽 벽은 왼쪽 값의 1의 보수다.
check_missile
        LDA    <stage                   ; 9AC0 9671     방 번호로
        LSLA                            ; 9AC2 48
        LDU    #missile_obs_tbl         ; 9AC3 cee1f3   물건용 장애물 표를 고른다
        LDU    A,U                      ; 9AC6 eec6     U = 표
        BSR    check_obstacles          ; 9AC8 8d3a     장애물 검사
        BCS    missile_rts              ; 9ACA 2535     닿았다
        LDA    <<-$0A,X                 ; 9ACC a616     위쪽 벽
        CMPA   #$C0                     ; 9ACE 81c0     Y $C0을 넘으면 닿음
        BHI    missile_hit              ; 9AD0 222e
        LDU    #side_wall_x             ; 9AD2 cee18d   벽 위치표
        LDB    <<-$0A,X                 ; 9AD5 e616     Y를 16픽셀 단위로
        LSRB                            ; 9AD7 54
        LSRB                            ; 9AD8 54
        LSRB                            ; 9AD9 54
        LSRB                            ; 9ADA 54
        TST    <<-$0C,X                 ; 9ADB 6d14     X의 부호로 좌우 반쪽을 나눈다
        BMI    missile_right_half       ; 9ADD 2b10     오른쪽 반이면
        SUBB   #$05                     ; 9ADF c005     표는 Y $50부터
        BMI    missile_low_left         ; 9AE1 2b04     더 아래는
        LDB    B,U                      ; 9AE3 e6c5     왼쪽 벽의 X
        BRA    missile_left             ; 9AE5 2002
missile_low_left
        LDB    <<7,U                    ; 9AE7 e647     마지막 칸 = 가장 바깥쪽
missile_left
        CMPB   <<-$0C,X                 ; 9AE9 e114     벽보다 왼쪽이면 닿음
        BHI    missile_hit              ; 9AEB 2213
missile_clear
        CLRA                            ; 9AED 4f       닿지 않았다
        RTS                             ; 9AEE 39
missile_right_half
        SUBB   #$05                     ; 9AEF c005     오른쪽 반도 같은 표
        BPL    missile_wall_x           ; 9AF1 2a04
        LDA    <<7,U                    ; 9AF3 a647     가장 바깥쪽
        BRA    missile_right            ; 9AF5 2002
missile_wall_x
        LDA    B,U                      ; 9AF7 a6c5     이 높이의 벽 위치
missile_right
        COMA                            ; 9AF9 43       좌우 대칭 위치
        CMPA   <<-$0C,X                 ; 9AFA a114     벽보다 오른쪽이면 닿음
        BCS    missile_hit              ; 9AFC 2502
        BRA    missile_clear            ; 9AFE 20ed
missile_hit
        COMA                            ; 9B00 43       닿았다
missile_rts
        RTS                             ; 9B01 39
obstacle_room
        LDU    <zone_ptr                ; 9B02 deb4     이 방의 장애물 표

* ---- check_obstacles: 장애물 표(4바이트 항목: Y 위, Y 아래, X 왼쪽, X 오른쪽, 0으로 끝)와 겹치는지 검사한다
* 겹치면 캐리 1. 걷는 객체(+$27이 0이 아님)는 가까운 가장자리로 8픽셀까지 비켜 세운다.
check_obstacles
        TST    ,U                       ; 9B04 6dc4     표의 끝
        BEQ    obstacle_clear           ; 9B06 2763     끝이면 통과
        LDA    <<-$0C,X                 ; 9B08 a614     A = X좌표
        LDB    <<-$0A,X                 ; 9B0A e616     B = Y좌표
        CMPA   <<2,U                    ; 9B0C a142     왼쪽 끝보다 왼쪽
        BCS    obstacle_next            ; 9B0E 2555
        CMPA   <<3,U                    ; 9B10 a143     오른쪽 끝보다 오른쪽
        BHI    obstacle_next            ; 9B12 2251
        CMPB   ,U                       ; 9B14 e1c4     위 끝보다 위
        BHI    obstacle_next            ; 9B16 224d
        CMPB   <<1,U                    ; 9B18 e141     아래 끝보다 아래
        BCS    obstacle_next            ; 9B1A 2549
        LDA    <$17,X                   ; 9B1C a68817   +$27(종류와 속도)이 0이면 던져진 물건
        BNE    obstacle_push            ; 9B1F 2602
        COMA                            ; 9B21 43       위치를 고치지 않고 닿음만 알린다
        RTS                             ; 9B22 39
obstacle_push
        LDA    <<-3,X                   ; 9B23 a61d     걷는 방향
        BITA   #$01                     ; 9B25 8501     비트 0 = 상하 방향
        BNE    obstacle_push_side       ; 9B27 261d     상하면 X를 고친다
        LDA    <<-$0A,X                 ; 9B29 a616     좌우로 걷다가 부딪혔다
        LDB    ,U                       ; 9B2B e6c4     위쪽 가장자리 + 1
        INCB                            ; 9B2D 5c
        ADDA   #$08                     ; 9B2E 8b08     8픽셀 이내면
        CMPA   ,U                       ; 9B30 a1c4     위 가장자리까지의 거리
        BHI    obstacle_push_y          ; 9B32 2209     위로 비켜 간다
        LDB    <<1,U                    ; 9B34 e641     아래쪽 가장자리 - 1
        DECB                            ; 9B36 5a
        SUBA   #$10                     ; 9B37 8010     8 - 16 = -8픽셀
        CMPA   <<1,U                    ; 9B39 a141     아래 가장자리까지의 거리
        BHI    obstacle_hit             ; 9B3B 2224     가장자리에서 멀면 그대로
obstacle_push_y
        STB    <<-$0A,X                 ; 9B3D e716     가장자리에 맞춘다
        ADDB   #$10                     ; 9B3F cb10
        STB    <$1E,X                   ; 9B41 e7881e   두 번째 스프라이트도
        BRA    obstacle_hit             ; 9B44 201b
obstacle_push_side
        LDA    <<-$0C,X                 ; 9B46 a614     상하로 걷다가 부딪혔다
        LDB    <<2,U                    ; 9B48 e642     왼쪽 가장자리 - 1
        DECB                            ; 9B4A 5a
        SUBA   #$08                     ; 9B4B 8008     8픽셀 이내면
        CMPA   <<2,U                    ; 9B4D a142     왼쪽 가장자리까지의 거리
        BCS    obstacle_push_x          ; 9B4F 2509     왼쪽으로 비켜 간다
        LDB    <<3,U                    ; 9B51 e643     오른쪽 가장자리 + 1
        INCB                            ; 9B53 5c
        ADDA   #$10                     ; 9B54 8b10     -8 + 16 = 8픽셀
        CMPA   <<3,U                    ; 9B56 a143     오른쪽 가장자리까지의 거리
        BCS    obstacle_hit             ; 9B58 2507     가장자리에서 멀면 그대로
obstacle_push_x
        STB    <<-$0C,X                 ; 9B5A e714
        STB    <$1C,X                   ; 9B5C e7881c   두 번째 스프라이트도
        BRA    obstacle_hit             ; 9B5F 2000
obstacle_hit
        COMA                            ; 9B61 43       막힘
        RTS                             ; 9B62 39
        CLRA                            ; 9B63 4f       닿지 않는 명령
        RTS                             ; 9B64 39
obstacle_next
        LEAU   <<4,U                    ; 9B65 3344     다음 항목
        LDA    ,U                       ; 9B67 a6c4     끝 표시인가
        BNE    check_obstacles          ; 9B69 2699     0이 아니면 계속
obstacle_clear
        CLRA                            ; 9B6B 4f       겹치지 않았다
        RTS                             ; 9B6C 39
