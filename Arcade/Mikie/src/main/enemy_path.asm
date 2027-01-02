* enemy_path.asm - $AAD5 부터

* ---- choose_dir: 목표를 향해 장애물을 돌아가는 방향을 고른다
* 앞서 $AA8C가 목표 좌표(chase_x, chase_y)에서 want_dir_h, want_dir_v와 이동 구간(tmp_50-tmp_53), 꺾는 점($2954/$2955)을 만들어 둔다.
* 입력 X = 객체+$10. 결과는 -3,X(방향). 지금 방향으로 간 뒤 한 번 꺾는 길이 비어 있으면 방향을 바꾸지 않는다.
* tmp_50/51 = 구간의 큰/작은 X, tmp_52/53 = 큰/작은 Y.
choose_dir
        LDU    #choose_dir_tbl          ; AAD5 ceaadd   현재 방향별 처리
        LDA    <<-3,X                   ; AAD8 a61d     지금 가는 방향
        LSLA                            ; AADA 48
        JMP    [A,U]                    ; AADB 6ed6

* choose_dir의 방향별 루틴 (오른쪽, 아래, 왼쪽, 위)
choose_dir_tbl
        FDB    choose_right             ; AADD
        FDB    choose_down              ; AADF
        FDB    choose_left              ; AAE1
        FDB    choose_up                ; AAE3

* ---- choose_right: 오른쪽으로 가는 중
choose_right
        LDA    <<-$0C,X                 ; AAE5 a614     자기 X
        LDB    <<-3,X                   ; AAE7 e61d     목표가 오른쪽이 아니면
        CMPB   <want_dir_h              ; AAE9 d156
        BNE    choose_right_turn        ; AAEB 2615     방향을 새로 고른다
        ADDA   #$06                     ; AAED 8b06     6픽셀 앞을 살핀다
        LDB    <<-$0A,X                 ; AAEF e616     같은 높이에서
        JSR    point_blocked            ; AAF1 bdad25   벽이나 장애물인가
        LBCS   detour_v                 ; AAF4 102501f3 막혔으면 위나 아래로 우회
        JSR    leg_hits_left_edge       ; AAF8 bdab66   가로 구간에 장애물의 왼쪽 변이 걸리는가
        BCS    choose_keep              ; AAFB 2548     걸려도 닿을 때까지는 계속 간다
        JSR    second_leg_v_blocked     ; AAFD bdabe6   꺾은 뒤의 세로 구간도 검사
        BCC    choose_keep              ; AB00 2443     비어 있으면 방향 유지
choose_right_turn
        JMP    turn_dir                 ; AB02 7eac26   여기서 꺾는 것을 검토

* ---- choose_up: 위로 가는 중
choose_up
        LDB    <<-$0A,X                 ; AB05 e616     자기 Y
        LDA    <<-3,X                   ; AB07 a61d     목표가 위쪽인가
        CMPA   <want_dir_v              ; AB09 9157
        BNE    choose_up_turn           ; AB0B 2615     아니면 방향을 새로 고른다
        ADDB   #$06                     ; AB0D cb06     6픽셀 위를 살핀다
        LDA    <<-$0C,X                 ; AB0F a614     같은 X에서
        JSR    point_blocked            ; AB11 bdad25   벽이나 장애물인가
        LBCS   detour_h                 ; AB14 102501a5 막혔으면 좌우로 우회
        JSR    leg_up_blocked           ; AB18 bdaba6   세로 구간 검사
        BCS    choose_keep              ; AB1B 2528     멀리 있는 장애물이면 일단 그대로 간다
        JSR    second_leg_h_blocked     ; AB1D bdac06   꺾은 뒤의 가로 구간 검사
        BCC    choose_keep              ; AB20 2423     비어 있으면 방향 유지
choose_up_turn
        JMP    turn_dir                 ; AB22 7eac26   여기서 꺾는 것을 검토

* ---- choose_left: 왼쪽으로 가는 중
choose_left
        LDA    <<-$0C,X                 ; AB25 a614     자기 X
        LDB    <<-3,X                   ; AB27 e61d     목표가 왼쪽인가
        CMPB   <want_dir_h              ; AB29 d156
        BNE    choose_left_turn         ; AB2B 2615     아니면 방향을 새로 고른다
        ADDA   #$FA                     ; AB2D 8bfa     6픽셀 왼쪽을 살핀다
        LDB    <<-$0A,X                 ; AB2F e616     같은 높이에서
        JSR    point_blocked            ; AB31 bdad25   벽이나 장애물인가
        LBCS   detour_v                 ; AB34 102501b3 막혔으면 위나 아래로 우회
        JSR    leg_hits_right_edge      ; AB38 bdab86   가로 구간 검사
        BCS    choose_keep              ; AB3B 2508     멀리 있는 장애물이면 일단 그대로 간다
        JSR    second_leg_v_blocked     ; AB3D bdabe6   꺾은 뒤의 세로 구간 검사
        BCC    choose_keep              ; AB40 2403     비어 있으면 방향 유지
choose_left_turn
        JMP    turn_dir                 ; AB42 7eac26   여기서 꺾는 것을 검토
choose_keep
        RTS                             ; AB45 39

* ---- choose_down: 아래로 가는 중
choose_down
        LDB    <<-$0A,X                 ; AB46 e616     자기 Y
        LDA    <<-3,X                   ; AB48 a61d     목표가 아래쪽인가
        CMPA   <want_dir_v              ; AB4A 9157
        BNE    choose_down_turn         ; AB4C 2615     아니면 방향을 새로 고른다
        ADDB   #$FA                     ; AB4E cbfa     6픽셀 아래를 살핀다
        LDA    <<-$0C,X                 ; AB50 a614     같은 X에서
        JSR    point_blocked            ; AB52 bdad25   벽이나 장애물인가
        LBCS   detour_h                 ; AB55 10250164 막혔으면 좌우로 우회
        JSR    leg_down_blocked         ; AB59 bdabc6   세로 구간 검사
        BCS    choose_keep              ; AB5C 25e7     멀리 있는 장애물이면 일단 그대로 간다
        JSR    second_leg_h_blocked     ; AB5E bdac06   꺾은 뒤의 가로 구간 검사
        BCC    choose_keep              ; AB61 24e2     비어 있으면 방향 유지
choose_down_turn
        JMP    turn_dir                 ; AB63 7eac26   여기서 꺾는 것을 검토

* ---- leg_hits_left_edge: 오른쪽으로 가는 가로 구간이 장애물의 왼쪽 변과 만나는가
* 장애물은 zone_ptr의 4바이트 항목 {위 Y, 아래 Y, 왼쪽 X, 오른쪽 X}, 0으로 끝난다. C = 1이면 만난다.
leg_hits_left_edge
        LDU    <zone_ptr                ; AB66 deb4     이 방의 장애물 목록
        LDA    <tmp_55                  ; AB68 9655     가로 구간의 Y
leg_hits_left_edge_loop
        CMPA   ,U                       ; AB6A a1c4     장애물보다 위면 안 걸린다
        BHI    leg_hits_left_edge_next  ; AB6C 2210
        CMPA   <<1,U                    ; AB6E a141     장애물보다 아래면 안 걸린다
        BCS    leg_hits_left_edge_next  ; AB70 250c
        LDB    <<2,U                    ; AB72 e642     왼쪽 변이 구간 안에 있는가
        CMPB   <tmp_50                  ; AB74 d150     구간의 오른쪽 끝과 비교
        BHI    leg_hits_left_edge_next  ; AB76 2206
        CMPB   <tmp_51                  ; AB78 d151     구간의 왼쪽 끝과 비교
        BCS    leg_hits_left_edge_next  ; AB7A 2502
        COMA                            ; AB7C 43       C = 1: 막힘
        RTS                             ; AB7D 39
leg_hits_left_edge_next
        LEAU   <<4,U                    ; AB7E 3344     다음 장애물
        TST    ,U                       ; AB80 6dc4
        BNE    leg_hits_left_edge_loop  ; AB82 26e6     0이 나올 때까지
        CLRA                            ; AB84 4f       C = 0: 비어 있음
        RTS                             ; AB85 39

* ---- leg_hits_right_edge: 왼쪽으로 가는 가로 구간이 장애물의 오른쪽 변과 만나는가
* ? 원작 버그로 보인다: Y($2955)를 읽어야 할 자리에서 구간의 큰 X(tmp_50)를 읽어 Y 범위와 비교한다.
leg_hits_right_edge
        LDU    <zone_ptr                ; AB86 deb4     이 방의 장애물 목록
        LDA    <tmp_50                  ; AB88 9650     ? $2955의 잘못으로 보임
leg_hits_right_edge_loop
        CMPA   ,U                       ; AB8A a1c4     X 값을 장애물의 위 Y와 비교하는 셈
        BHI    leg_hits_right_edge_next ; AB8C 2210
        CMPA   <<1,U                    ; AB8E a141     아래 Y와 비교
        BCS    leg_hits_right_edge_next ; AB90 250c
        LDB    <<3,U                    ; AB92 e643     오른쪽 변이 구간 안에 있는가
        CMPB   <tmp_50                  ; AB94 d150     구간의 오른쪽 끝과 비교
        BHI    leg_hits_right_edge_next ; AB96 2206
        CMPB   <tmp_51                  ; AB98 d151     구간의 왼쪽 끝과 비교
        BCS    leg_hits_right_edge_next ; AB9A 2502
        COMA                            ; AB9C 43       C = 1: 막힘
        RTS                             ; AB9D 39
leg_hits_right_edge_next
        LEAU   <<4,U                    ; AB9E 3344     다음 장애물
        TST    ,U                       ; ABA0 6dc4
        BNE    leg_hits_right_edge_loop ; ABA2 26e6     0이 나올 때까지
        CLRA                            ; ABA4 4f       C = 0: 비어 있음
        RTS                             ; ABA5 39

* ---- leg_up_blocked: 위로 가는 세로 구간이 장애물과 만나는가
* ? 원작 버그로 보인다: $ABB0이 BHI가 아니라 BCS라서 X가 오른쪽 변 이상일 때만 걸린다.
leg_up_blocked
        LDU    <zone_ptr                ; ABA6 deb4     이 방의 장애물 목록
        LDA    <tmp_54                  ; ABA8 9654     세로 구간의 X
leg_up_blocked_loop
        CMPA   <<2,U                    ; ABAA a142     왼쪽 변보다 왼쪽이면 안 걸린다
        BCS    leg_up_blocked_next      ; ABAC 2510
        CMPA   <<3,U                    ; ABAE a143     오른쪽 변과 비교
        BCS    leg_up_blocked_next      ; ABB0 250c     ? BHI여야 맞는 분기
        LDB    ,U                       ; ABB2 e6c4     위쪽 변이 구간 안에 있는가
        CMPB   <tmp_52                  ; ABB4 d152     구간의 위 끝과 비교
        BHI    leg_up_blocked_next      ; ABB6 2206
        CMPB   <tmp_53                  ; ABB8 d153     구간의 아래 끝과 비교
        BCS    leg_up_blocked_next      ; ABBA 2502
        COMA                            ; ABBC 43       C = 1: 막힘
        RTS                             ; ABBD 39
leg_up_blocked_next
        LEAU   <<4,U                    ; ABBE 3344     다음 장애물
        TST    ,U                       ; ABC0 6dc4
        BNE    leg_up_blocked_loop      ; ABC2 26e6     0이 나올 때까지
        CLRA                            ; ABC4 4f       C = 0: 비어 있음
        RTS                             ; ABC5 39

* ---- leg_down_blocked: 아래로 가는 세로 구간이 장애물의 아래쪽 변과 만나는가
leg_down_blocked
        LDU    <zone_ptr                ; ABC6 deb4     이 방의 장애물 목록
        LDA    <tmp_54                  ; ABC8 9654     세로 구간의 X
leg_down_blocked_loop
        CMPA   <<2,U                    ; ABCA a142     장애물의 왼쪽이면 안 걸린다
        BCS    leg_down_blocked_next    ; ABCC 2510
        CMPA   <<3,U                    ; ABCE a143     장애물의 오른쪽이면 안 걸린다
        BHI    leg_down_blocked_next    ; ABD0 220c
        LDB    <<1,U                    ; ABD2 e641     아래쪽 변이 구간 안에 있는가
        CMPB   <tmp_52                  ; ABD4 d152     구간의 위 끝과 비교
        BHI    leg_down_blocked_next    ; ABD6 2206
        CMPB   <tmp_53                  ; ABD8 d153     구간의 아래 끝과 비교
        BCS    leg_down_blocked_next    ; ABDA 2502
        COMA                            ; ABDC 43       C = 1: 막힘
        RTS                             ; ABDD 39
leg_down_blocked_next
        LEAU   <<4,U                    ; ABDE 3344     다음 장애물
        TST    ,U                       ; ABE0 6dc4
        BNE    leg_down_blocked_loop    ; ABE2 26e6     0이 나올 때까지
        CLRA                            ; ABE4 4f       C = 0: 비어 있음
        RTS                             ; ABE5 39

* ---- second_leg_v_blocked: 가로로 간 뒤 꺾어서 갈 세로 구간이 장애물의 위쪽 변과 만나는가
second_leg_v_blocked
        LDU    <zone_ptr                ; ABE6 deb4     이 방의 장애물 목록
        LDA    <tmp_54                  ; ABE8 9654     꺾는 점의 X(목표 X)
second_leg_v_blocked_loop
        CMPA   <<2,U                    ; ABEA a142     장애물의 왼쪽이면 안 걸린다
        BCS    second_leg_v_blocked_next ; ABEC 2510
        CMPA   <<3,U                    ; ABEE a143     장애물의 오른쪽이면 안 걸린다
        BHI    second_leg_v_blocked_next ; ABF0 220c
        LDB    ,U                       ; ABF2 e6c4     위쪽 변이 구간 안에 있는가
        CMPB   <tmp_52                  ; ABF4 d152     구간의 위 끝과 비교
        BHI    second_leg_v_blocked_next ; ABF6 2206
        CMPB   <tmp_53                  ; ABF8 d153     구간의 아래 끝과 비교
        BCS    second_leg_v_blocked_next ; ABFA 2502
        COMA                            ; ABFC 43       C = 1: 막힘
        RTS                             ; ABFD 39
second_leg_v_blocked_next
        LEAU   <<4,U                    ; ABFE 3344     다음 장애물
        TST    ,U                       ; AC00 6dc4
        BNE    second_leg_v_blocked_loop ; AC02 26e6     0이 나올 때까지
        CLRA                            ; AC04 4f       C = 0: 비어 있음
        RTS                             ; AC05 39

* ---- second_leg_h_blocked: 세로로 간 뒤 꺾어서 갈 가로 구간이 장애물의 왼쪽 변과 만나는가
second_leg_h_blocked
        LDU    <zone_ptr                ; AC06 deb4     이 방의 장애물 목록
        LDA    <tmp_55                  ; AC08 9655     꺾는 점의 Y(목표 Y)
second_leg_h_blocked_loop
        CMPA   ,U                       ; AC0A a1c4     장애물보다 위면 안 걸린다
        BHI    second_leg_h_blocked_next ; AC0C 2210
        CMPA   <<1,U                    ; AC0E a141     장애물보다 아래면 안 걸린다
        BCS    second_leg_h_blocked_next ; AC10 250c
        LDB    <<2,U                    ; AC12 e642     왼쪽 변이 구간 안에 있는가
        CMPB   <tmp_50                  ; AC14 d150     구간의 오른쪽 끝과 비교
        BHI    second_leg_h_blocked_next ; AC16 2206
        CMPB   <tmp_51                  ; AC18 d151     구간의 왼쪽 끝과 비교
        BCS    second_leg_h_blocked_next ; AC1A 2502
        COMA                            ; AC1C 43       C = 1: 막힘
        RTS                             ; AC1D 39
second_leg_h_blocked_next
        LEAU   <<4,U                    ; AC1E 3344     다음 장애물
        TST    ,U                       ; AC20 6dc4
        BNE    second_leg_h_blocked_loop ; AC22 26e6     0이 나올 때까지
        CLRA                            ; AC24 4f       C = 0: 비어 있음
        RTS                             ; AC25 39

* ---- turn_dir: 가로로 가던 중이면 세로로, 세로면 가로로 꺾는다
* 꺾으려는 쪽 16픽셀 안에 장애물이 붙어 있으면 그 장애물(U)을 돌아가는 우회 루틴으로 넘긴다.
turn_dir
        LDU    <zone_ptr                ; AC26 deb4     이 방의 장애물 목록
        LDA    <<-3,X                   ; AC28 a61d     비트 0 = 세로 방향
        RORA                            ; AC2A 46
        BCS    turn_horizontal          ; AC2B 254a     세로로 가던 중이면 가로로 꺾기
        LDA    <want_dir_v              ; AC2D 9657     목표가 아래쪽인가
        CMPA   #$01                     ; AC2F 8101
        BNE    turn_up_loop             ; AC31 2622     위쪽이면 따로
turn_down_loop
        LDB    <<-$0A,X                 ; AC33 e616     장애물 위쪽 변까지의 거리
        SUBB   ,U                       ; AC35 e0c4
        BCS    turn_down_next           ; AC37 2511     이미 위쪽 변보다 아래면 상관없다
        CMPB   #$10                     ; AC39 c110     16픽셀 안에 붙어 있는가
        BHI    turn_down_next           ; AC3B 220d
        LDA    <<-$0C,X                 ; AC3D a614     X가 장애물 폭 안에 있는가
        CMPA   <<2,U                    ; AC3F a142     왼쪽 변과 비교
        BCS    turn_down_next           ; AC41 2507
        CMPA   <<3,U                    ; AC43 a143     오른쪽 변과 비교
        BHI    turn_down_next           ; AC45 2203
        JMP    detour_h                 ; AC47 7eacbd   바로 아래가 장애물: 좌우 우회
turn_down_next
        LEAU   <<4,U                    ; AC4A 3344     다음 장애물
        TST    ,U                       ; AC4C 6dc4
        BNE    turn_down_loop           ; AC4E 26e3     모든 장애물을 본다
        LDA    #$01                     ; AC50 8601     비어 있으면 아래로
        STA    <<-3,X                   ; AC52 a71d
        RTS                             ; AC54 39
turn_up_loop
        LDB    <<1,U                    ; AC55 e641     장애물 아래쪽 변까지의 거리
        SUBB   <<-$0A,X                 ; AC57 e016
        BCS    turn_up_next             ; AC59 2511     이미 아래쪽 변보다 위면 상관없다
        CMPB   #$10                     ; AC5B c110     16픽셀 안에 붙어 있는가
        BHI    turn_up_next             ; AC5D 220d
        LDA    <<-$0C,X                 ; AC5F a614     X가 장애물 폭 안에 있는가
        CMPA   <<2,U                    ; AC61 a142     왼쪽 변과 비교
        BCS    turn_up_next             ; AC63 2507
        CMPA   <<3,U                    ; AC65 a143     오른쪽 변과 비교
        BHI    turn_up_next             ; AC67 2203
        JMP    detour_h                 ; AC69 7eacbd   바로 위가 장애물: 좌우 우회
turn_up_next
        LEAU   <<4,U                    ; AC6C 3344     다음 장애물
        TST    ,U                       ; AC6E 6dc4
        BNE    turn_up_loop             ; AC70 26e3     모든 장애물을 본다
        LDA    #$03                     ; AC72 8603     비어 있으면 위로
        STA    <<-3,X                   ; AC74 a71d
        RTS                             ; AC76 39
turn_horizontal
        LDA    <want_dir_h              ; AC77 9656     0 = 목표가 오른쪽
        BNE    turn_left_loop           ; AC79 2620     왼쪽이면 따로
turn_right_loop
        LDB    <<2,U                    ; AC7B e642     장애물 왼쪽 변까지의 거리
        SUBB   <<-$0C,X                 ; AC7D e014
        BCS    turn_right_next          ; AC7F 2511     이미 왼쪽 변을 지났으면 상관없다
        CMPB   #$10                     ; AC81 c110     16픽셀 안에 붙어 있는가
        BHI    turn_right_next          ; AC83 220d
        LDA    <<-$0A,X                 ; AC85 a616     Y가 장애물 높이 안에 있는가
        CMPA   ,U                       ; AC87 a1c4     위쪽 변과 비교
        BHI    turn_right_next          ; AC89 2207
        CMPA   <<1,U                    ; AC8B a141     아래쪽 변과 비교
        BCS    turn_right_next          ; AC8D 2503
        JMP    detour_v                 ; AC8F 7eaceb   바로 오른쪽이 장애물: 상하 우회
turn_right_next
        LEAU   <<4,U                    ; AC92 3344     다음 장애물
        TST    ,U                       ; AC94 6dc4
        BNE    turn_right_loop          ; AC96 26e3     모든 장애물을 본다
        CLR    <<-3,X                   ; AC98 6f1d     비어 있으면 오른쪽으로
        RTS                             ; AC9A 39
turn_left_loop
        LDB    <<-$0C,X                 ; AC9B e614     장애물 오른쪽 변까지의 거리
        SUBB   <<3,U                    ; AC9D e043
        BCS    turn_left_next           ; AC9F 2511     이미 오른쪽 변을 지났으면 상관없다
        CMPB   #$10                     ; ACA1 c110     16픽셀 안에 붙어 있는가
        BHI    turn_left_next           ; ACA3 220d
        LDA    <<-$0A,X                 ; ACA5 a616     Y가 장애물 높이 안에 있는가
        CMPA   ,U                       ; ACA7 a1c4     위쪽 변과 비교
        BHI    turn_left_next           ; ACA9 2207
        CMPA   <<1,U                    ; ACAB a141     아래쪽 변과 비교
        BCS    turn_left_next           ; ACAD 2503
        JMP    detour_v                 ; ACAF 7eaceb   바로 왼쪽이 장애물: 상하 우회
turn_left_next
        LEAU   <<4,U                    ; ACB2 3344     다음 장애물
        TST    ,U                       ; ACB4 6dc4
        BNE    turn_left_loop           ; ACB6 26e3     모든 장애물을 본다
        LDA    #$02                     ; ACB8 8602     비어 있으면 왼쪽으로
        STA    <<-3,X                   ; ACBA a71d
        RTS                             ; ACBC 39

* ---- detour_h: 위아래가 막혔을 때 장애물 U의 왼쪽과 오른쪽 중 가까운 쪽으로 돈다
* 거리 = (자기 -> 변) + (변 -> 목표). 목표가 장애물 폭 밖이면 그냥 목표 쪽으로 간다.
* ? 벽 때문에 막혀 들어온 경우($AD25)에는 U가 장애물이 아니라 벽 표 등을 가리킨 채다.
detour_h
        LDB    <chase_x                 ; ACBD d65a     목표 X
        CMPB   <<2,U                    ; ACBF e142     장애물의 왼쪽 변과 비교
        BCS    detour_toward_h          ; ACC1 255d     목표가 장애물 왼쪽 바깥
        CMPB   <<3,U                    ; ACC3 e143     장애물의 오른쪽 변과 비교
        BHI    detour_toward_h          ; ACC5 2259     목표가 장애물 오른쪽 바깥
        SUBB   <<2,U                    ; ACC7 e042     목표에서 왼쪽 변까지
        LDA    <<-$0C,X                 ; ACC9 a614     자기 자리에서 왼쪽 변까지
        SUBA   <<2,U                    ; ACCB a042
        STA    <cost_a                  ; ACCD 9758
        ADDB   <cost_a                  ; ACCF db58     왼쪽으로 도는 거리
        STB    <cost_a                  ; ACD1 d758
        LDA    <<3,U                    ; ACD3 a643     자기 자리에서 오른쪽 변까지
        SUBA   <<-$0C,X                 ; ACD5 a014
        LDB    <<3,U                    ; ACD7 e643     목표에서 오른쪽 변까지
        SUBB   <chase_x                 ; ACD9 d05a
        STB    <cost_b                  ; ACDB d759
        ADDA   <cost_b                  ; ACDD 9b59     오른쪽으로 도는 거리
        CMPA   <cost_a                  ; ACDF 9158     두 거리를 비교
        BHI    detour_go_left           ; ACE1 2203     왼쪽이 더 짧다
        CLR    <<-3,X                   ; ACE3 6f1d     오른쪽으로
        RTS                             ; ACE5 39
detour_go_left
        LDA    #$02                     ; ACE6 8602     왼쪽으로
        STA    <<-3,X                   ; ACE8 a71d
        RTS                             ; ACEA 39

* ---- detour_v: 좌우가 막혔을 때 장애물 U의 위와 아래 중 가까운 쪽으로 돈다
detour_v
        LDB    <chase_y                 ; ACEB d65b     목표 Y
        CMPB   <<1,U                    ; ACED e141     장애물의 아래쪽 변과 비교
        BCS    detour_toward_v          ; ACEF 252a     목표가 장애물보다 아래
        CMPB   ,U                       ; ACF1 e1c4     장애물의 위쪽 변과 비교
        BHI    detour_toward_v          ; ACF3 2226     목표가 장애물보다 위
        SUBB   <<1,U                    ; ACF5 e041     목표에서 아래쪽 변까지
        LDA    <<-$0A,X                 ; ACF7 a616     자기 자리에서 아래쪽 변까지
        SUBA   <<1,U                    ; ACF9 a041
        STA    <cost_a                  ; ACFB 9758
        ADDB   <cost_a                  ; ACFD db58     아래로 도는 거리
        STB    <cost_a                  ; ACFF d758
        LDA    ,U                       ; AD01 a6c4     자기 자리에서 위쪽 변까지
        SUBA   <<-$0A,X                 ; AD03 a016
        LDB    ,U                       ; AD05 e6c4     목표에서 위쪽 변까지
        SUBB   <chase_y                 ; AD07 d05b
        STB    <cost_b                  ; AD09 d759
        ADDA   <cost_b                  ; AD0B 9b59     위로 도는 거리
        CMPA   <cost_a                  ; AD0D 9158     두 거리를 비교
        BHI    detour_go_down           ; AD0F 2205     아래가 더 짧다
        LDA    #$03                     ; AD11 8603     위로
        STA    <<-3,X                   ; AD13 a71d
        RTS                             ; AD15 39
detour_go_down
        LDA    #$01                     ; AD16 8601     아래로
        STA    <<-3,X                   ; AD18 a71d
        RTS                             ; AD1A 39
detour_toward_v
        LDA    <want_dir_v              ; AD1B 9657     목표 쪽 세로 방향 그대로
        STA    <<-3,X                   ; AD1D a71d
        RTS                             ; AD1F 39
detour_toward_h
        LDA    <want_dir_h              ; AD20 9656     목표 쪽 가로 방향 그대로
        STA    <<-3,X                   ; AD22 a71d
        RTS                             ; AD24 39

* ---- point_blocked: 점 (A = X, B = Y)가 방의 벽 밖이거나 장애물 안이면 C = 1
* 좌우 벽은 비스듬해서 Y 8픽셀마다 왼쪽 한계를 표($D9FF, 방 6은 $DA16)로 두고 오른쪽은 뒤집어 쓴다.
point_blocked
        STD    <probe_x                 ; AD25 dd5c     검사 지점 저장
        LDA    <stage                   ; AD27 9671
        CMPA   #$06                     ; AD29 8106     방 6만 위쪽 한계가 다르다
        BNE    point_wall_top           ; AD2B 2606     다른 방은 $B0까지
        CMPB   #$90                     ; AD2D c190     방 6의 위쪽 벽 Y
        BHI    point_is_blocked         ; AD2F 2210
        BRA    point_wall_side          ; AD31 2004
point_wall_top
        CMPB   #$B0                     ; AD33 c1b0     그 밖의 방의 위쪽 벽 Y
        BHI    point_is_blocked         ; AD35 220a
point_wall_side
        LDA    <probe_x                 ; AD37 965c
        BMI    point_wall_right         ; AD39 2b08     화면 오른쪽 절반
        BSR    wall_table               ; AD3B 8d13     이 높이의 왼쪽 벽 X
        CMPA   B,U                      ; AD3D a1c5     자기 X가 벽보다 오른쪽인가
        BHI    point_check_zone         ; AD3F 220b     벽 안쪽이면 장애물 검사로
point_is_blocked
        COMA                            ; AD41 43       C = 1: 막힘
        RTS                             ; AD42 39
point_wall_right
        BSR    wall_table               ; AD43 8d0b     이 높이의 벽 한계
        LDB    B,U                      ; AD45 e6c5
        COMB                            ; AD47 53       왼쪽 한계를 뒤집으면 오른쪽 벽 X
        CMPB   <probe_x                 ; AD48 d15c
        BCS    point_is_blocked         ; AD4A 25f5     벽 바깥
point_check_zone
        JMP    [zone_func]              ; AD4C 6e9f29b6 방별 장애물 검사(zone_func_tbl에서 고른 것)

* ---- wall_table: U = 이 방의 벽 표, B = Y / 8
wall_table
        PSHS   A                        ; AD50 3402
        LDU    #left_wall_x             ; AD52 ced9ff   보통 방의 왼쪽 벽 X 표
        LDA    <stage                   ; AD55 9671
        CMPA   #$06                     ; AD57 8106     방 6은 다른 표
        BNE    wall_table_index         ; AD59 2603
        LDU    #left_wall_x_room6       ; AD5B ceda16   방 6의 왼쪽 벽 X 표
wall_table_index
        ANDB   #$F8                     ; AD5E c4f8     Y 8픽셀 단위
        LSRB                            ; AD60 54
        LSRB                            ; AD61 54
        LSRB                            ; AD62 54
        PULS   A                        ; AD63 3502     A = 검사할 X
        RTS                             ; AD65 39

* ---- zone_check_room0: 방 0의 장애물 검사. Y에 따라 목록의 필요한 줄부터 본다
zone_check_room0
        LDU    #zones_room0             ; AD66 cef166   위쪽 줄부터 목록 끝까지
        LDB    <probe_y                 ; AD69 d65d
        CMPB   #$68                     ; AD6B c168     Y > $68이면 위쪽 줄부터
        BHI    point_in_zones           ; AD6D 220c
        CMPB   #$40                     ; AD6F c140     Y > $40이면 가운데 줄부터
        BHI    zone_check_room0_mid     ; AD71 2205
        LDU    #zones_room0_low         ; AD73 cef182   나머지는 아래쪽 줄
        BRA    point_in_zones           ; AD76 2003
zone_check_room0_mid
        LDU    #zones_room0_mid         ; AD78 cef176   가운데 줄부터 목록 끝까지

* ---- point_in_zones: probe_x와 B(Y)가 U부터의 장애물 중 하나 안에 있으면 C = 1
point_in_zones
        LDA    <probe_x                 ; AD7B 965c
        CMPA   <<2,U                    ; AD7D a142     왼쪽 변
        BCS    point_in_zones_next      ; AD7F 250e
        CMPA   <<3,U                    ; AD81 a143     오른쪽 변
        BHI    point_in_zones_next      ; AD83 220a
        CMPB   ,U                       ; AD85 e1c4     위쪽 변
        BHI    point_in_zones_next      ; AD87 2206
        CMPB   <<1,U                    ; AD89 e141     아래쪽 변
        BCS    point_in_zones_next      ; AD8B 2502
        COMA                            ; AD8D 43       C = 1: 장애물 안
        RTS                             ; AD8E 39
point_in_zones_next
        LEAU   <<4,U                    ; AD8F 3344     다음 장애물, 0이면 끝
        LDA    ,U                       ; AD91 a6c4
        BNE    point_in_zones           ; AD93 26e6     남은 장애물 계속
        CLRA                            ; AD95 4f       C = 0: 비어 있음
        RTS                             ; AD96 39

* ---- zone_check_room1: 방 1은 장애물 검사를 하지 않는다 (앞선 비교에서 C = 0)
zone_check_room1
        RTS                             ; AD97 39

* ---- zone_check_room2: 방 2도 장애물이 없다
zone_check_room2
        CLRA                            ; AD98 4f       C = 0
        RTS                             ; AD99 39

* ---- zone_check_room3: 방 3도 검사하지 않는다
zone_check_room3
        RTS                             ; AD9A 39

* ---- zone_check_list: 방 4의 검사. zone_ptr 목록 전체를 본다
zone_check_list
        LDB    <probe_y                 ; AD9B d65d
        LDU    <zone_ptr                ; AD9D deb4     초기화 때 고른 이 방의 목록
        BSR    point_in_zones           ; AD9F 8dda
        RTS                             ; ADA1 39

* ---- zone_check_room56: 방 5와 6도 목록 전체를 본다
zone_check_room56
        BRA    zone_check_list          ; ADA2 20f7
