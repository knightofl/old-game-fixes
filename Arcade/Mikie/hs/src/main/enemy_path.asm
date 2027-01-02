* enemy_path.asm - $AACF 부터

* ---- choose_dir: 목표를 향해 장애물을 돌아가는 방향을 고른다
* 앞서 $AA86가 목표 좌표(chase_x, chase_y)에서 want_dir_h, want_dir_v와 이동 구간(tmp_50-tmp_53), 꺾는 점($2954/$2955)을 만들어 둔다.
* 입력 X = 객체+$10. 결과는 -3,X(방향). 지금 방향으로 간 뒤 한 번 꺾는 길이 비어 있으면 방향을 바꾸지 않는다.
* tmp_50/51 = 구간의 큰/작은 X, tmp_52/53 = 큰/작은 Y.
choose_dir
        LDU    #choose_dir_tbl          ; AACF ceaad7   현재 방향별 처리
        LDA    <<-3,X                   ; AAD2 a61d     지금 가는 방향
        LSLA                            ; AAD4 48
        JMP    [A,U]                    ; AAD5 6ed6

* choose_dir의 방향별 루틴 (오른쪽, 아래, 왼쪽, 위)
choose_dir_tbl
        FDB    choose_right             ; AAD7
        FDB    choose_down              ; AAD9
        FDB    choose_left              ; AADB
        FDB    choose_up                ; AADD

* ---- choose_right: 오른쪽으로 가는 중
choose_right
        LDA    <<-$0C,X                 ; AADF a614     자기 X
        LDB    <<-3,X                   ; AAE1 e61d     목표가 오른쪽이 아니면
        CMPB   <want_dir_h              ; AAE3 d156
        BNE    choose_right_turn        ; AAE5 2615     방향을 새로 고른다
        ADDA   #$06                     ; AAE7 8b06     6픽셀 앞을 살핀다
        LDB    <<-$0A,X                 ; AAE9 e616     같은 높이에서
        JSR    point_blocked            ; AAEB bdad1f   벽이나 장애물인가
        LBCS   detour_v                 ; AAEE 102501f3 막혔으면 위나 아래로 우회
        JSR    leg_hits_left_edge       ; AAF2 bdab60   가로 구간에 장애물의 왼쪽 변이 걸리는가
        BCS    choose_keep              ; AAF5 2548     걸려도 닿을 때까지는 계속 간다
        JSR    second_leg_v_blocked     ; AAF7 bdabe0   꺾은 뒤의 세로 구간도 검사
        BCC    choose_keep              ; AAFA 2443     비어 있으면 방향 유지
choose_right_turn
        JMP    turn_dir                 ; AAFC 7eac20   여기서 꺾는 것을 검토

* ---- choose_up: 위로 가는 중
choose_up
        LDB    <<-$0A,X                 ; AAFF e616     자기 Y
        LDA    <<-3,X                   ; AB01 a61d     목표가 위쪽인가
        CMPA   <want_dir_v              ; AB03 9157
        BNE    choose_up_turn           ; AB05 2615     아니면 방향을 새로 고른다
        ADDB   #$06                     ; AB07 cb06     6픽셀 위를 살핀다
        LDA    <<-$0C,X                 ; AB09 a614     같은 X에서
        JSR    point_blocked            ; AB0B bdad1f   벽이나 장애물인가
        LBCS   detour_h                 ; AB0E 102501a5 막혔으면 좌우로 우회
        JSR    leg_up_blocked           ; AB12 bdaba0   세로 구간 검사
        BCS    choose_keep              ; AB15 2528     멀리 있는 장애물이면 일단 그대로 간다
        JSR    second_leg_h_blocked     ; AB17 bdac00   꺾은 뒤의 가로 구간 검사
        BCC    choose_keep              ; AB1A 2423     비어 있으면 방향 유지
choose_up_turn
        JMP    turn_dir                 ; AB1C 7eac20   여기서 꺾는 것을 검토

* ---- choose_left: 왼쪽으로 가는 중
choose_left
        LDA    <<-$0C,X                 ; AB1F a614     자기 X
        LDB    <<-3,X                   ; AB21 e61d     목표가 왼쪽인가
        CMPB   <want_dir_h              ; AB23 d156
        BNE    choose_left_turn         ; AB25 2615     아니면 방향을 새로 고른다
        ADDA   #$FA                     ; AB27 8bfa     6픽셀 왼쪽을 살핀다
        LDB    <<-$0A,X                 ; AB29 e616     같은 높이에서
        JSR    point_blocked            ; AB2B bdad1f   벽이나 장애물인가
        LBCS   detour_v                 ; AB2E 102501b3 막혔으면 위나 아래로 우회
        JSR    leg_hits_right_edge      ; AB32 bdab80   가로 구간 검사
        BCS    choose_keep              ; AB35 2508     멀리 있는 장애물이면 일단 그대로 간다
        JSR    second_leg_v_blocked     ; AB37 bdabe0   꺾은 뒤의 세로 구간 검사
        BCC    choose_keep              ; AB3A 2403     비어 있으면 방향 유지
choose_left_turn
        JMP    turn_dir                 ; AB3C 7eac20   여기서 꺾는 것을 검토
choose_keep
        RTS                             ; AB3F 39

* ---- choose_down: 아래로 가는 중
choose_down
        LDB    <<-$0A,X                 ; AB40 e616     자기 Y
        LDA    <<-3,X                   ; AB42 a61d     목표가 아래쪽인가
        CMPA   <want_dir_v              ; AB44 9157
        BNE    choose_down_turn         ; AB46 2615     아니면 방향을 새로 고른다
        ADDB   #$FA                     ; AB48 cbfa     6픽셀 아래를 살핀다
        LDA    <<-$0C,X                 ; AB4A a614     같은 X에서
        JSR    point_blocked            ; AB4C bdad1f   벽이나 장애물인가
        LBCS   detour_h                 ; AB4F 10250164 막혔으면 좌우로 우회
        JSR    leg_down_blocked         ; AB53 bdabc0   세로 구간 검사
        BCS    choose_keep              ; AB56 25e7     멀리 있는 장애물이면 일단 그대로 간다
        JSR    second_leg_h_blocked     ; AB58 bdac00   꺾은 뒤의 가로 구간 검사
        BCC    choose_keep              ; AB5B 24e2     비어 있으면 방향 유지
choose_down_turn
        JMP    turn_dir                 ; AB5D 7eac20   여기서 꺾는 것을 검토

* ---- leg_hits_left_edge: 오른쪽으로 가는 가로 구간이 장애물의 왼쪽 변과 만나는가
* 장애물은 zone_ptr의 4바이트 항목 {위 Y, 아래 Y, 왼쪽 X, 오른쪽 X}, 0으로 끝난다. C = 1이면 만난다.
leg_hits_left_edge
        LDU    <zone_ptr                ; AB60 deb4     이 방의 장애물 목록
        LDA    <tmp_55                  ; AB62 9655     가로 구간의 Y
leg_hits_left_edge_loop
        CMPA   ,U                       ; AB64 a1c4     장애물보다 위면 안 걸린다
        BHI    leg_hits_left_edge_next  ; AB66 2210
        CMPA   <<1,U                    ; AB68 a141     장애물보다 아래면 안 걸린다
        BCS    leg_hits_left_edge_next  ; AB6A 250c
        LDB    <<2,U                    ; AB6C e642     왼쪽 변이 구간 안에 있는가
        CMPB   <tmp_50                  ; AB6E d150     구간의 오른쪽 끝과 비교
        BHI    leg_hits_left_edge_next  ; AB70 2206
        CMPB   <tmp_51                  ; AB72 d151     구간의 왼쪽 끝과 비교
        BCS    leg_hits_left_edge_next  ; AB74 2502
        COMA                            ; AB76 43       C = 1: 막힘
        RTS                             ; AB77 39
leg_hits_left_edge_next
        LEAU   <<4,U                    ; AB78 3344     다음 장애물
        TST    ,U                       ; AB7A 6dc4
        BNE    leg_hits_left_edge_loop  ; AB7C 26e6     0이 나올 때까지
        CLRA                            ; AB7E 4f       C = 0: 비어 있음
        RTS                             ; AB7F 39

* ---- leg_hits_right_edge: 왼쪽으로 가는 가로 구간이 장애물의 오른쪽 변과 만나는가
* ? 원작 버그로 보인다: Y($2955)를 읽어야 할 자리에서 구간의 큰 X(tmp_50)를 읽어 Y 범위와 비교한다.
leg_hits_right_edge
        LDU    <zone_ptr                ; AB80 deb4     이 방의 장애물 목록
        LDA    <tmp_50                  ; AB82 9650     ? $2955의 잘못으로 보임
leg_hits_right_edge_loop
        CMPA   ,U                       ; AB84 a1c4     X 값을 장애물의 위 Y와 비교하는 셈
        BHI    leg_hits_right_edge_next ; AB86 2210
        CMPA   <<1,U                    ; AB88 a141     아래 Y와 비교
        BCS    leg_hits_right_edge_next ; AB8A 250c
        LDB    <<3,U                    ; AB8C e643     오른쪽 변이 구간 안에 있는가
        CMPB   <tmp_50                  ; AB8E d150     구간의 오른쪽 끝과 비교
        BHI    leg_hits_right_edge_next ; AB90 2206
        CMPB   <tmp_51                  ; AB92 d151     구간의 왼쪽 끝과 비교
        BCS    leg_hits_right_edge_next ; AB94 2502
        COMA                            ; AB96 43       C = 1: 막힘
        RTS                             ; AB97 39
leg_hits_right_edge_next
        LEAU   <<4,U                    ; AB98 3344     다음 장애물
        TST    ,U                       ; AB9A 6dc4
        BNE    leg_hits_right_edge_loop ; AB9C 26e6     0이 나올 때까지
        CLRA                            ; AB9E 4f       C = 0: 비어 있음
        RTS                             ; AB9F 39

* ---- leg_up_blocked: 위로 가는 세로 구간이 장애물과 만나는가
* ? 원작 버그로 보인다: $ABAA이 BHI가 아니라 BCS라서 X가 오른쪽 변 이상일 때만 걸린다.
leg_up_blocked
        LDU    <zone_ptr                ; ABA0 deb4     이 방의 장애물 목록
        LDA    <tmp_54                  ; ABA2 9654     세로 구간의 X
leg_up_blocked_loop
        CMPA   <<2,U                    ; ABA4 a142     왼쪽 변보다 왼쪽이면 안 걸린다
        BCS    leg_up_blocked_next      ; ABA6 2510
        CMPA   <<3,U                    ; ABA8 a143     오른쪽 변과 비교
        BCS    leg_up_blocked_next      ; ABAA 250c     ? BHI여야 맞는 분기
        LDB    ,U                       ; ABAC e6c4     위쪽 변이 구간 안에 있는가
        CMPB   <tmp_52                  ; ABAE d152     구간의 위 끝과 비교
        BHI    leg_up_blocked_next      ; ABB0 2206
        CMPB   <tmp_53                  ; ABB2 d153     구간의 아래 끝과 비교
        BCS    leg_up_blocked_next      ; ABB4 2502
        COMA                            ; ABB6 43       C = 1: 막힘
        RTS                             ; ABB7 39
leg_up_blocked_next
        LEAU   <<4,U                    ; ABB8 3344     다음 장애물
        TST    ,U                       ; ABBA 6dc4
        BNE    leg_up_blocked_loop      ; ABBC 26e6     0이 나올 때까지
        CLRA                            ; ABBE 4f       C = 0: 비어 있음
        RTS                             ; ABBF 39

* ---- leg_down_blocked: 아래로 가는 세로 구간이 장애물의 아래쪽 변과 만나는가
leg_down_blocked
        LDU    <zone_ptr                ; ABC0 deb4     이 방의 장애물 목록
        LDA    <tmp_54                  ; ABC2 9654     세로 구간의 X
leg_down_blocked_loop
        CMPA   <<2,U                    ; ABC4 a142     장애물의 왼쪽이면 안 걸린다
        BCS    leg_down_blocked_next    ; ABC6 2510
        CMPA   <<3,U                    ; ABC8 a143     장애물의 오른쪽이면 안 걸린다
        BHI    leg_down_blocked_next    ; ABCA 220c
        LDB    <<1,U                    ; ABCC e641     아래쪽 변이 구간 안에 있는가
        CMPB   <tmp_52                  ; ABCE d152     구간의 위 끝과 비교
        BHI    leg_down_blocked_next    ; ABD0 2206
        CMPB   <tmp_53                  ; ABD2 d153     구간의 아래 끝과 비교
        BCS    leg_down_blocked_next    ; ABD4 2502
        COMA                            ; ABD6 43       C = 1: 막힘
        RTS                             ; ABD7 39
leg_down_blocked_next
        LEAU   <<4,U                    ; ABD8 3344     다음 장애물
        TST    ,U                       ; ABDA 6dc4
        BNE    leg_down_blocked_loop    ; ABDC 26e6     0이 나올 때까지
        CLRA                            ; ABDE 4f       C = 0: 비어 있음
        RTS                             ; ABDF 39

* ---- second_leg_v_blocked: 가로로 간 뒤 꺾어서 갈 세로 구간이 장애물의 위쪽 변과 만나는가
second_leg_v_blocked
        LDU    <zone_ptr                ; ABE0 deb4     이 방의 장애물 목록
        LDA    <tmp_54                  ; ABE2 9654     꺾는 점의 X(목표 X)
second_leg_v_blocked_loop
        CMPA   <<2,U                    ; ABE4 a142     장애물의 왼쪽이면 안 걸린다
        BCS    second_leg_v_blocked_next ; ABE6 2510
        CMPA   <<3,U                    ; ABE8 a143     장애물의 오른쪽이면 안 걸린다
        BHI    second_leg_v_blocked_next ; ABEA 220c
        LDB    ,U                       ; ABEC e6c4     위쪽 변이 구간 안에 있는가
        CMPB   <tmp_52                  ; ABEE d152     구간의 위 끝과 비교
        BHI    second_leg_v_blocked_next ; ABF0 2206
        CMPB   <tmp_53                  ; ABF2 d153     구간의 아래 끝과 비교
        BCS    second_leg_v_blocked_next ; ABF4 2502
        COMA                            ; ABF6 43       C = 1: 막힘
        RTS                             ; ABF7 39
second_leg_v_blocked_next
        LEAU   <<4,U                    ; ABF8 3344     다음 장애물
        TST    ,U                       ; ABFA 6dc4
        BNE    second_leg_v_blocked_loop ; ABFC 26e6     0이 나올 때까지
        CLRA                            ; ABFE 4f       C = 0: 비어 있음
        RTS                             ; ABFF 39

* ---- second_leg_h_blocked: 세로로 간 뒤 꺾어서 갈 가로 구간이 장애물의 왼쪽 변과 만나는가
second_leg_h_blocked
        LDU    <zone_ptr                ; AC00 deb4     이 방의 장애물 목록
        LDA    <tmp_55                  ; AC02 9655     꺾는 점의 Y(목표 Y)
second_leg_h_blocked_loop
        CMPA   ,U                       ; AC04 a1c4     장애물보다 위면 안 걸린다
        BHI    second_leg_h_blocked_next ; AC06 2210
        CMPA   <<1,U                    ; AC08 a141     장애물보다 아래면 안 걸린다
        BCS    second_leg_h_blocked_next ; AC0A 250c
        LDB    <<2,U                    ; AC0C e642     왼쪽 변이 구간 안에 있는가
        CMPB   <tmp_50                  ; AC0E d150     구간의 오른쪽 끝과 비교
        BHI    second_leg_h_blocked_next ; AC10 2206
        CMPB   <tmp_51                  ; AC12 d151     구간의 왼쪽 끝과 비교
        BCS    second_leg_h_blocked_next ; AC14 2502
        COMA                            ; AC16 43       C = 1: 막힘
        RTS                             ; AC17 39
second_leg_h_blocked_next
        LEAU   <<4,U                    ; AC18 3344     다음 장애물
        TST    ,U                       ; AC1A 6dc4
        BNE    second_leg_h_blocked_loop ; AC1C 26e6     0이 나올 때까지
        CLRA                            ; AC1E 4f       C = 0: 비어 있음
        RTS                             ; AC1F 39

* ---- turn_dir: 가로로 가던 중이면 세로로, 세로면 가로로 꺾는다
* 꺾으려는 쪽 16픽셀 안에 장애물이 붙어 있으면 그 장애물(U)을 돌아가는 우회 루틴으로 넘긴다.
turn_dir
        LDU    <zone_ptr                ; AC20 deb4     이 방의 장애물 목록
        LDA    <<-3,X                   ; AC22 a61d     비트 0 = 세로 방향
        RORA                            ; AC24 46
        BCS    turn_horizontal          ; AC25 254a     세로로 가던 중이면 가로로 꺾기
        LDA    <want_dir_v              ; AC27 9657     목표가 아래쪽인가
        CMPA   #$01                     ; AC29 8101
        BNE    turn_up_loop             ; AC2B 2622     위쪽이면 따로
turn_down_loop
        LDB    <<-$0A,X                 ; AC2D e616     장애물 위쪽 변까지의 거리
        SUBB   ,U                       ; AC2F e0c4
        BCS    turn_down_next           ; AC31 2511     이미 위쪽 변보다 아래면 상관없다
        CMPB   #$10                     ; AC33 c110     16픽셀 안에 붙어 있는가
        BHI    turn_down_next           ; AC35 220d
        LDA    <<-$0C,X                 ; AC37 a614     X가 장애물 폭 안에 있는가
        CMPA   <<2,U                    ; AC39 a142     왼쪽 변과 비교
        BCS    turn_down_next           ; AC3B 2507
        CMPA   <<3,U                    ; AC3D a143     오른쪽 변과 비교
        BHI    turn_down_next           ; AC3F 2203
        JMP    detour_h                 ; AC41 7eacb7   바로 아래가 장애물: 좌우 우회
turn_down_next
        LEAU   <<4,U                    ; AC44 3344     다음 장애물
        TST    ,U                       ; AC46 6dc4
        BNE    turn_down_loop           ; AC48 26e3     모든 장애물을 본다
        LDA    #$01                     ; AC4A 8601     비어 있으면 아래로
        STA    <<-3,X                   ; AC4C a71d
        RTS                             ; AC4E 39
turn_up_loop
        LDB    <<1,U                    ; AC4F e641     장애물 아래쪽 변까지의 거리
        SUBB   <<-$0A,X                 ; AC51 e016
        BCS    turn_up_next             ; AC53 2511     이미 아래쪽 변보다 위면 상관없다
        CMPB   #$10                     ; AC55 c110     16픽셀 안에 붙어 있는가
        BHI    turn_up_next             ; AC57 220d
        LDA    <<-$0C,X                 ; AC59 a614     X가 장애물 폭 안에 있는가
        CMPA   <<2,U                    ; AC5B a142     왼쪽 변과 비교
        BCS    turn_up_next             ; AC5D 2507
        CMPA   <<3,U                    ; AC5F a143     오른쪽 변과 비교
        BHI    turn_up_next             ; AC61 2203
        JMP    detour_h                 ; AC63 7eacb7   바로 위가 장애물: 좌우 우회
turn_up_next
        LEAU   <<4,U                    ; AC66 3344     다음 장애물
        TST    ,U                       ; AC68 6dc4
        BNE    turn_up_loop             ; AC6A 26e3     모든 장애물을 본다
        LDA    #$03                     ; AC6C 8603     비어 있으면 위로
        STA    <<-3,X                   ; AC6E a71d
        RTS                             ; AC70 39
turn_horizontal
        LDA    <want_dir_h              ; AC71 9656     0 = 목표가 오른쪽
        BNE    turn_left_loop           ; AC73 2620     왼쪽이면 따로
turn_right_loop
        LDB    <<2,U                    ; AC75 e642     장애물 왼쪽 변까지의 거리
        SUBB   <<-$0C,X                 ; AC77 e014
        BCS    turn_right_next          ; AC79 2511     이미 왼쪽 변을 지났으면 상관없다
        CMPB   #$10                     ; AC7B c110     16픽셀 안에 붙어 있는가
        BHI    turn_right_next          ; AC7D 220d
        LDA    <<-$0A,X                 ; AC7F a616     Y가 장애물 높이 안에 있는가
        CMPA   ,U                       ; AC81 a1c4     위쪽 변과 비교
        BHI    turn_right_next          ; AC83 2207
        CMPA   <<1,U                    ; AC85 a141     아래쪽 변과 비교
        BCS    turn_right_next          ; AC87 2503
        JMP    detour_v                 ; AC89 7eace5   바로 오른쪽이 장애물: 상하 우회
turn_right_next
        LEAU   <<4,U                    ; AC8C 3344     다음 장애물
        TST    ,U                       ; AC8E 6dc4
        BNE    turn_right_loop          ; AC90 26e3     모든 장애물을 본다
        CLR    <<-3,X                   ; AC92 6f1d     비어 있으면 오른쪽으로
        RTS                             ; AC94 39
turn_left_loop
        LDB    <<-$0C,X                 ; AC95 e614     장애물 오른쪽 변까지의 거리
        SUBB   <<3,U                    ; AC97 e043
        BCS    turn_left_next           ; AC99 2511     이미 오른쪽 변을 지났으면 상관없다
        CMPB   #$10                     ; AC9B c110     16픽셀 안에 붙어 있는가
        BHI    turn_left_next           ; AC9D 220d
        LDA    <<-$0A,X                 ; AC9F a616     Y가 장애물 높이 안에 있는가
        CMPA   ,U                       ; ACA1 a1c4     위쪽 변과 비교
        BHI    turn_left_next           ; ACA3 2207
        CMPA   <<1,U                    ; ACA5 a141     아래쪽 변과 비교
        BCS    turn_left_next           ; ACA7 2503
        JMP    detour_v                 ; ACA9 7eace5   바로 왼쪽이 장애물: 상하 우회
turn_left_next
        LEAU   <<4,U                    ; ACAC 3344     다음 장애물
        TST    ,U                       ; ACAE 6dc4
        BNE    turn_left_loop           ; ACB0 26e3     모든 장애물을 본다
        LDA    #$02                     ; ACB2 8602     비어 있으면 왼쪽으로
        STA    <<-3,X                   ; ACB4 a71d
        RTS                             ; ACB6 39

* ---- detour_h: 위아래가 막혔을 때 장애물 U의 왼쪽과 오른쪽 중 가까운 쪽으로 돈다
* 거리 = (자기 -> 변) + (변 -> 목표). 목표가 장애물 폭 밖이면 그냥 목표 쪽으로 간다.
* ? 벽 때문에 막혀 들어온 경우($AD1F)에는 U가 장애물이 아니라 벽 표 등을 가리킨 채다.
detour_h
        LDB    <chase_x                 ; ACB7 d65a     목표 X
        CMPB   <<2,U                    ; ACB9 e142     장애물의 왼쪽 변과 비교
        BCS    detour_toward_h          ; ACBB 255d     목표가 장애물 왼쪽 바깥
        CMPB   <<3,U                    ; ACBD e143     장애물의 오른쪽 변과 비교
        BHI    detour_toward_h          ; ACBF 2259     목표가 장애물 오른쪽 바깥
        SUBB   <<2,U                    ; ACC1 e042     목표에서 왼쪽 변까지
        LDA    <<-$0C,X                 ; ACC3 a614     자기 자리에서 왼쪽 변까지
        SUBA   <<2,U                    ; ACC5 a042
        STA    <cost_a                  ; ACC7 9758
        ADDB   <cost_a                  ; ACC9 db58     왼쪽으로 도는 거리
        STB    <cost_a                  ; ACCB d758
        LDA    <<3,U                    ; ACCD a643     자기 자리에서 오른쪽 변까지
        SUBA   <<-$0C,X                 ; ACCF a014
        LDB    <<3,U                    ; ACD1 e643     목표에서 오른쪽 변까지
        SUBB   <chase_x                 ; ACD3 d05a
        STB    <cost_b                  ; ACD5 d759
        ADDA   <cost_b                  ; ACD7 9b59     오른쪽으로 도는 거리
        CMPA   <cost_a                  ; ACD9 9158     두 거리를 비교
        BHI    detour_go_left           ; ACDB 2203     왼쪽이 더 짧다
        CLR    <<-3,X                   ; ACDD 6f1d     오른쪽으로
        RTS                             ; ACDF 39
detour_go_left
        LDA    #$02                     ; ACE0 8602     왼쪽으로
        STA    <<-3,X                   ; ACE2 a71d
        RTS                             ; ACE4 39

* ---- detour_v: 좌우가 막혔을 때 장애물 U의 위와 아래 중 가까운 쪽으로 돈다
detour_v
        LDB    <chase_y                 ; ACE5 d65b     목표 Y
        CMPB   <<1,U                    ; ACE7 e141     장애물의 아래쪽 변과 비교
        BCS    detour_toward_v          ; ACE9 252a     목표가 장애물보다 아래
        CMPB   ,U                       ; ACEB e1c4     장애물의 위쪽 변과 비교
        BHI    detour_toward_v          ; ACED 2226     목표가 장애물보다 위
        SUBB   <<1,U                    ; ACEF e041     목표에서 아래쪽 변까지
        LDA    <<-$0A,X                 ; ACF1 a616     자기 자리에서 아래쪽 변까지
        SUBA   <<1,U                    ; ACF3 a041
        STA    <cost_a                  ; ACF5 9758
        ADDB   <cost_a                  ; ACF7 db58     아래로 도는 거리
        STB    <cost_a                  ; ACF9 d758
        LDA    ,U                       ; ACFB a6c4     자기 자리에서 위쪽 변까지
        SUBA   <<-$0A,X                 ; ACFD a016
        LDB    ,U                       ; ACFF e6c4     목표에서 위쪽 변까지
        SUBB   <chase_y                 ; AD01 d05b
        STB    <cost_b                  ; AD03 d759
        ADDA   <cost_b                  ; AD05 9b59     위로 도는 거리
        CMPA   <cost_a                  ; AD07 9158     두 거리를 비교
        BHI    detour_go_down           ; AD09 2205     아래가 더 짧다
        LDA    #$03                     ; AD0B 8603     위로
        STA    <<-3,X                   ; AD0D a71d
        RTS                             ; AD0F 39
detour_go_down
        LDA    #$01                     ; AD10 8601     아래로
        STA    <<-3,X                   ; AD12 a71d
        RTS                             ; AD14 39
detour_toward_v
        LDA    <want_dir_v              ; AD15 9657     목표 쪽 세로 방향 그대로
        STA    <<-3,X                   ; AD17 a71d
        RTS                             ; AD19 39
detour_toward_h
        LDA    <want_dir_h              ; AD1A 9656     목표 쪽 가로 방향 그대로
        STA    <<-3,X                   ; AD1C a71d
        RTS                             ; AD1E 39

* ---- point_blocked: 점 (A = X, B = Y)가 방의 벽 밖이거나 장애물 안이면 C = 1
* 좌우 벽은 비스듬해서 Y 8픽셀마다 왼쪽 한계를 표($D881, 방 6은 $D898)로 두고 오른쪽은 뒤집어 쓴다.
point_blocked
        STD    <probe_x                 ; AD1F dd5c     검사 지점 저장
        LDA    <stage                   ; AD21 9671
        CMPA   #$06                     ; AD23 8106     방 6만 위쪽 한계가 다르다
        BNE    point_wall_top           ; AD25 2606     다른 방은 $B0까지
        CMPB   #$90                     ; AD27 c190     방 6의 위쪽 벽 Y
        BHI    point_is_blocked         ; AD29 2210
        BRA    point_wall_side          ; AD2B 2004
point_wall_top
        CMPB   #$B0                     ; AD2D c1b0     그 밖의 방의 위쪽 벽 Y
        BHI    point_is_blocked         ; AD2F 220a
point_wall_side
        LDA    <probe_x                 ; AD31 965c
        BMI    point_wall_right         ; AD33 2b08     화면 오른쪽 절반
        BSR    wall_table               ; AD35 8d13     이 높이의 왼쪽 벽 X
        CMPA   B,U                      ; AD37 a1c5     자기 X가 벽보다 오른쪽인가
        BHI    point_check_zone         ; AD39 220b     벽 안쪽이면 장애물 검사로
point_is_blocked
        COMA                            ; AD3B 43       C = 1: 막힘
        RTS                             ; AD3C 39
point_wall_right
        BSR    wall_table               ; AD3D 8d0b     이 높이의 벽 한계
        LDB    B,U                      ; AD3F e6c5
        COMB                            ; AD41 53       왼쪽 한계를 뒤집으면 오른쪽 벽 X
        CMPB   <probe_x                 ; AD42 d15c
        BCS    point_is_blocked         ; AD44 25f5     벽 바깥
point_check_zone
        JMP    [zone_func]              ; AD46 6e9f29b6 방별 장애물 검사(zone_func_tbl에서 고른 것)

* ---- wall_table: U = 이 방의 벽 표, B = Y / 8
wall_table
        PSHS   A                        ; AD4A 3402
        LDU    #left_wall_x             ; AD4C ced881   보통 방의 왼쪽 벽 X 표
        LDA    <stage                   ; AD4F 9671
        CMPA   #$06                     ; AD51 8106     방 6은 다른 표
        BNE    wall_table_index         ; AD53 2603
        LDU    #left_wall_x_room6       ; AD55 ced898   방 6의 왼쪽 벽 X 표
wall_table_index
        ANDB   #$F8                     ; AD58 c4f8     Y 8픽셀 단위
        LSRB                            ; AD5A 54
        LSRB                            ; AD5B 54
        LSRB                            ; AD5C 54
        PULS   A                        ; AD5D 3502     A = 검사할 X
        RTS                             ; AD5F 39

* ---- zone_check_room0: 방 0의 장애물 검사. Y에 따라 목록의 필요한 줄부터 본다
zone_check_room0
        LDU    #zones_room0             ; AD60 ceefaa   위쪽 줄부터 목록 끝까지
        LDB    <probe_y                 ; AD63 d65d
        CMPB   #$68                     ; AD65 c168     Y > $68이면 위쪽 줄부터
        BHI    point_in_zones           ; AD67 220c
        CMPB   #$40                     ; AD69 c140     Y > $40이면 가운데 줄부터
        BHI    zone_check_room0_mid     ; AD6B 2205
        LDU    #zones_room0_low         ; AD6D ceefc6   나머지는 아래쪽 줄
        BRA    point_in_zones           ; AD70 2003
zone_check_room0_mid
        LDU    #zones_room0_mid         ; AD72 ceefba   가운데 줄부터 목록 끝까지

* ---- point_in_zones: probe_x와 B(Y)가 U부터의 장애물 중 하나 안에 있으면 C = 1
point_in_zones
        LDA    <probe_x                 ; AD75 965c
        CMPA   <<2,U                    ; AD77 a142     왼쪽 변
        BCS    point_in_zones_next      ; AD79 250e
        CMPA   <<3,U                    ; AD7B a143     오른쪽 변
        BHI    point_in_zones_next      ; AD7D 220a
        CMPB   ,U                       ; AD7F e1c4     위쪽 변
        BHI    point_in_zones_next      ; AD81 2206
        CMPB   <<1,U                    ; AD83 e141     아래쪽 변
        BCS    point_in_zones_next      ; AD85 2502
        COMA                            ; AD87 43       C = 1: 장애물 안
        RTS                             ; AD88 39
point_in_zones_next
        LEAU   <<4,U                    ; AD89 3344     다음 장애물, 0이면 끝
        LDA    ,U                       ; AD8B a6c4
        BNE    point_in_zones           ; AD8D 26e6     남은 장애물 계속
        CLRA                            ; AD8F 4f       C = 0: 비어 있음
        RTS                             ; AD90 39

* ---- zone_check_room1: 방 1은 장애물 검사를 하지 않는다 (앞선 비교에서 C = 0)
zone_check_room1
        RTS                             ; AD91 39

* ---- zone_check_room2: 방 2도 장애물이 없다
zone_check_room2
        CLRA                            ; AD92 4f       C = 0
        RTS                             ; AD93 39

* ---- zone_check_room3: 방 3도 검사하지 않는다
zone_check_room3
        RTS                             ; AD94 39

* ---- zone_check_list: 방 4의 검사. zone_ptr 목록 전체를 본다
zone_check_list
        LDB    <probe_y                 ; AD95 d65d
        LDU    <zone_ptr                ; AD97 deb4     초기화 때 고른 이 방의 목록
        BSR    point_in_zones           ; AD99 8dda
        RTS                             ; AD9B 39

* ---- zone_check_room56: 방 5와 6도 목록 전체를 본다
zone_check_room56
        BRA    zone_check_list          ; AD9C 20f7
