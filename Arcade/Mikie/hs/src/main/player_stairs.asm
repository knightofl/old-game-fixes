* player_stairs.asm - $8084 부터

* ---- player_stairs_room1: 방 1에서 주인공을 구간별 이동으로 움직인다
*
* 방 1과 3은 층이 셋인 구조다. 객체의 +2(구간 번호)가 지금 있는 층이나 계단을 나타낸다.
* 층마다 좁은 길이 두 줄이라 y는 위쪽 줄과 아래쪽 줄 두 값에 달라붙는다.
* 방 1($D8AF): 0 가운데 층, 1 층과 계단 사이의 세로 길, 2 위쪽 계단, 3 층계참, 4 아래쪽 계단, 5 아래층, 6 위층.
* 방 3($D8BD): 0 위층, 1 층과 계단 사이의 세로 길, 2 위쪽 계단, 3 층계참, 4 아래쪽 계단, 5 가운데 층, 6 아래층.
* 번호가 커질수록 계단을 내려간다. 6번은 계단과 이어지지 않아 문으로만 드나든다.
player_stairs_room1
        JSR    turn_player_on_stairs    ; 8084 bd830e   입력에 맞춰 방향을 바꾼다. C = 1이면 바뀜
        BCC    loc_8094                 ; 8087 240b     그대로면 애니메이션도 그대로
        CMPX   #$2C10                   ; 8089 8c2c10   효과 없는 비교 (지워진 코드의 흔적)
        BNE    loc_808E                 ; 808C 2600
loc_808E
        LDU    #anim_player             ; 808E cedbdd   주인공의 걷는 모습
        JSR    anim_set                 ; 8091 bd6660   새 방향의 애니메이션
loc_8094
        LDB    <pad                     ; 8094 d639     B = 방향 입력
        ANDB   #$0F                     ; 8096 c40f

* ---- stairs_room1_move: 방 1의 구간 표로 객체 X를 움직인다 (추격자도 쓴다, B = 방향 입력)
stairs_room1_move
        LDY    #room1_segment_tbl       ; 8098 108ed8af 방 1의 구간별 루틴
        JMP    loc_82EE                 ; 809C 7e82ee

* ---- r1_mid_floor: 방 1 구간 0, 가운데 층 (y $5C / $52). 왼쪽 끝에서 아래로 가면 계단 쪽 길이다
* 위쪽 줄은 x $18-$EA, 아래쪽 줄은 x $68-$EA이다. 위쪽 줄의 x $1F-$67에서는 아래로 갈 수 없다.
r1_mid_floor
        LDU    #r1_mid_limits           ; 809F ced8da   이 층의 한계
        CMPB   #$08                     ; 80A2 c108     아래
        BEQ    loc_80E5                 ; 80A4 273f
        CMPB   #$01                     ; 80A6 c101     왼쪽
        BEQ    loc_80BB                 ; 80A8 2711
        CMPB   #$02                     ; 80AA c102     오른쪽
        BEQ    loc_80B3                 ; 80AC 2705
        CMPB   #$04                     ; 80AE c104     위
        BEQ    loc_80FA                 ; 80B0 2748
        RTS                             ; 80B2 39
loc_80B3
        JSR    snap_to_lane             ; 80B3 bd83d3   줄 위에 있는가
        BCS    loc_80E4                 ; 80B6 252c     두 줄 사이라면 옆으로 못 간다
        JMP    walk_right_edge          ; 80B8 7e85fc   오른쪽 끝($EA)까지 이동
loc_80BB
        JSR    snap_to_lane             ; 80BB bd83d3   줄 위에 있는가
        BCS    loc_80E4                 ; 80BE 2524     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 80C0 3440     한계 포인터를 지킨다
        JSR    velocity_left            ; 80C2 bd7e79   왼쪽 속도
        JSR    move_actor               ; 80C5 bdaa1c   두 스프라이트를 함께 움직인다
        PULS   U                        ; 80C8 3540     한계 포인터를 되찾는다
        LDA    <<-$0C,X                 ; 80CA a614     A = x, B = y
        LDB    <<-$0A,X                 ; 80CC e616
        CMPB   ,U                       ; 80CE e1c4     위쪽 줄인가
        BEQ    loc_80DC                 ; 80D0 270a     위쪽 줄이면 화면 끝만 본다
        CMPA   <<3,U                    ; 80D2 a143     아래쪽 줄은 계단 구멍의 오른쪽 끝에서
        BHI    loc_80E4                 ; 80D4 220e     아직 여유가 있다
        LDA    <<3,U                    ; 80D6 a643     구멍 바로 옆에
        INCA                            ; 80D8 4c
        STA    <<-$0C,X                 ; 80D9 a714     멈춘다
        RTS                             ; 80DB 39
loc_80DC
        CMPA   #$18                     ; 80DC 8118     위쪽 줄은 화면 왼쪽 끝 $18까지
        BCC    loc_80E4                 ; 80DE 2404
        LDA    #$18                     ; 80E0 8618     넘으면 $18로
        STA    <<-$0C,X                 ; 80E2 a714
loc_80E4
        RTS                             ; 80E4 39
loc_80E5
        LDA    <<-$0C,X                 ; 80E5 a614     아래로 갈 때
        CMPA   #$1E                     ; 80E7 811e     왼쪽 끝의 계단 입구(x <= $1E)인가
        BHI    loc_80F2                 ; 80E9 2207
        INC    <<-$0E,X                 ; 80EB 6c12     구간 1로
        LDA    #$1E                     ; 80ED 861e     세로 길의 한가운데에 맞춘다
        STA    <<-$0C,X                 ; 80EF a714
loc_80F1
        RTS                             ; 80F1 39
loc_80F2
        JSR    check_lane_down          ; 80F2 bd83af   이 자리에서 아래로 갈 수 있는가
        BCS    loc_80F1                 ; 80F5 25fa     막혔다
        JMP    walk_down_to_lane        ; 80F7 7e83fe   아래쪽 줄까지 내려간다
loc_80FA
        JSR    check_lane_up            ; 80FA bd83cb   위로 갈 수 있는가
        BCS    loc_80F1                 ; 80FD 25f2     막혔다
        JMP    walk_up_to_lane          ; 80FF 7e840f   위쪽 줄까지 올라간다

* ---- r1_stair_top: 방 1 구간 1, 가운데 층과 계단을 잇는 짧은 세로 길 (x $1E, y $55-$5C)
r1_stair_top
        CMPB   #$01                     ; 8102 c101     왼쪽
        BEQ    loc_8113                 ; 8104 270d
        CMPB   #$02                     ; 8106 c102     오른쪽
        BEQ    loc_8140                 ; 8108 2736
        CMPB   #$04                     ; 810A c104     위
        BEQ    r1_stair_top_up          ; 810C 2714
        CMPB   #$08                     ; 810E c108     아래
        BEQ    loc_8130                 ; 8110 271e
        RTS                             ; 8112 39
loc_8113
        BSR    r1_stair_top_up          ; 8113 8d0d     왼쪽도 위로 가는 것과 같다
        LDA    <<-$0A,X                 ; 8115 a616     지금 높이
        CMPA   #$5A                     ; 8117 815a     위쪽 끝 가까이 왔으면
        BCS    loc_8121                 ; 8119 2506     아직이면 그대로
        DEC    <<-$0E,X                 ; 811B 6a12     구간 0(가운데 층)으로
        LDA    #$5C                     ; 811D 865c     위쪽 줄에 맞춘다
        STA    <<-$0A,X                 ; 811F a716
loc_8121
        RTS                             ; 8121 39

* ---- r1_stair_top_up: 위로 움직이되 y $5C를 넘지 않는다
r1_stair_top_up
        JSR    step_up                  ; 8122 bd841c   위로 이동
        LDA    <<-$0A,X                 ; 8125 a616
        CMPA   #$5C                     ; 8127 815c     한계 안이면
        BLS    loc_8121                 ; 8129 23f6     끝
        LDA    #$5C                     ; 812B 865c     넘으면 $5C로
        STA    <<-$0A,X                 ; 812D a716     한계에 맞춘다
        RTS                             ; 812F 39
loc_8130
        JSR    step_down                ; 8130 bd842b   아래로 이동
        LDA    <<-$0A,X                 ; 8133 a616     지금 높이
        CMPA   #$55                     ; 8135 8155     계단에 닿지 않았으면
        BCC    loc_8121                 ; 8137 24e8     끝
        LDA    #$55                     ; 8139 8655     계단의 맨 윗단에 맞추고
        STA    <<-$0A,X                 ; 813B a716
        INC    <<-$0E,X                 ; 813D 6c12     구간 2(계단)로
        RTS                             ; 813F 39
loc_8140
        LDA    <<-$0A,X                 ; 8140 a616     오른쪽을 누르면 가까운 쪽 끝으로 나간다
        CMPA   #$5A                     ; 8142 815a     위쪽 끝 가까이면
        BCS    loc_814C                 ; 8144 2506     아니면 아래쪽 끝을 본다
        DEC    <<-$0E,X                 ; 8146 6a12     구간 0(가운데 층)으로
        LDA    #$5C                     ; 8148 865c     위쪽 줄에 맞춘다
        BRA    loc_8154                 ; 814A 2008
loc_814C
        CMPA   #$57                     ; 814C 8157     계단 가까이면
        BHI    loc_8156                 ; 814E 2206
        INC    <<-$0E,X                 ; 8150 6c12     구간 2(계단)로
        LDA    #$55                     ; 8152 8655     계단의 맨 윗단에 맞춘다
loc_8154
        STA    <<-$0A,X                 ; 8154 a716     정한 높이에 맞춘다
loc_8156
        RTS                             ; 8156 39

* ---- r1_stairs_upper: 방 1 구간 2, 위쪽 계단. (x $1E, y $55)와 ($48, $2B) 사이의 비스듬한 길
r1_stairs_upper
        CMPB   #$01                     ; 8157 c101     왼쪽 = 올라가기
        BEQ    loc_8168                 ; 8159 270d
        CMPB   #$02                     ; 815B c102     오른쪽 = 내려가기
        BEQ    loc_817A                 ; 815D 271b
        CMPB   #$04                     ; 815F c104     위 = 올라가기
        BEQ    loc_818C                 ; 8161 2729
        CMPB   #$08                     ; 8163 c108     아래 = 내려가기
        BEQ    loc_818E                 ; 8165 2727
        RTS                             ; 8167 39
loc_8168
        BSR    move_up_left             ; 8168 8d26     왼쪽 위로
        LDA    <<-$0C,X                 ; 816A a614     지금 x
        CMPA   #$1E                     ; 816C 811e     맨 윗단에 닿았는가
        BCC    loc_8179                 ; 816E 2409     아직 계단 위
        LDD    #$1E55                   ; 8170 cc1e55   맨 윗단의 좌표
        STA    <<-$0C,X                 ; 8173 a714
        STB    <<-$0A,X                 ; 8175 e716
        DEC    <<-$0E,X                 ; 8177 6a12     구간 1(세로 길)로
loc_8179
        RTS                             ; 8179 39
loc_817A
        BSR    move_down_right          ; 817A 8d23     오른쪽 아래로
        LDA    <<-$0C,X                 ; 817C a614
        CMPA   #$48                     ; 817E 8148     층계참에 닿았는가
        BLS    loc_8179                 ; 8180 23f7     아직 계단 위
        INC    <<-$0E,X                 ; 8182 6c12     구간 3(층계참)으로
        LDD    #$482B                   ; 8184 cc482b   층계참 왼쪽 끝의 좌표
        STA    <<-$0C,X                 ; 8187 a714
        STB    <<-$0A,X                 ; 8189 e716
        RTS                             ; 818B 39
loc_818C
        BRA    loc_8168                 ; 818C 20da     왼쪽 입력과 같다
loc_818E
        BRA    loc_817A                 ; 818E 20ea     오른쪽 입력과 같다

* ---- move_up_left: 왼쪽 위로 비스듬히 한 프레임 움직인다 (축마다 0.75픽셀 x 배율)
move_up_left
        JSR    slope_speed              ; 8190 bd84c7   한 축의 속도
        STD    ,X                       ; 8193 ed84     위로는 양수
        COMA                            ; 8195 43       부호를 뒤집은 값이
        COMB                            ; 8196 53
        ADDD   #$0001                   ; 8197 c30001
        STD    <<-2,X                   ; 819A ed1e     왼쪽으로는 음수
        JMP    move_actor               ; 819C 7eaa1c   두 스프라이트를 움직인다

* ---- move_down_right: 오른쪽 아래로 비스듬히 한 프레임 움직인다
move_down_right
        JSR    slope_speed              ; 819F bd84c7   한 축의 속도
        STD    <<-2,X                   ; 81A2 ed1e     오른쪽으로는 양수
        COMA                            ; 81A4 43       부호를 뒤집은 값이
        COMB                            ; 81A5 53
        ADDD   #$0001                   ; 81A6 c30001
        STD    ,X                       ; 81A9 ed84     아래로는 음수
        JMP    move_actor               ; 81AB 7eaa1c   두 스프라이트를 움직인다

* ---- r1_landing: 방 1 구간 3, 층계참 (y $2B, x $48-$5C)
r1_landing
        CMPB   #$01                     ; 81AE c101     왼쪽
        BEQ    loc_81BF                 ; 81B0 270d
        CMPB   #$02                     ; 81B2 c102     오른쪽
        BEQ    loc_81D2                 ; 81B4 271c
        CMPB   #$04                     ; 81B6 c104     위 = 위쪽 계단이 있는 왼쪽으로
        BEQ    loc_81E5                 ; 81B8 272b
        CMPB   #$08                     ; 81BA c108     아래 = 아래쪽 계단이 있는 오른쪽으로
        BEQ    loc_81E7                 ; 81BC 2729
        RTS                             ; 81BE 39
loc_81BF
        JSR    velocity_left            ; 81BF bd7e79   왼쪽 속도
        JSR    move_actor               ; 81C2 bdaa1c   이동
        LDA    <<-$0C,X                 ; 81C5 a614
        CMPA   #$48                     ; 81C7 8148     위쪽 계단에 닿았는가
        BCC    loc_81D1                 ; 81C9 2406     아직 층계참 위
        LDA    #$48                     ; 81CB 8648     층계참 왼쪽 끝에 맞추고
        STA    <<-$0C,X                 ; 81CD a714
        DEC    <<-$0E,X                 ; 81CF 6a12     구간 2(위쪽 계단)로
loc_81D1
        RTS                             ; 81D1 39
loc_81D2
        JSR    velocity_right           ; 81D2 bd7e6a   오른쪽 속도
        JSR    move_actor               ; 81D5 bdaa1c   이동
        LDA    <<-$0C,X                 ; 81D8 a614
        CMPA   #$5C                     ; 81DA 815c     아래쪽 계단에 닿았는가
        BLS    loc_81D1                 ; 81DC 23f3     아직 층계참 위
        LDA    #$5C                     ; 81DE 865c     층계참 오른쪽 끝에 맞추고
        STA    <<-$0C,X                 ; 81E0 a714
        INC    <<-$0E,X                 ; 81E2 6c12     구간 4(아래쪽 계단)로
        RTS                             ; 81E4 39
loc_81E5
        BRA    loc_81BF                 ; 81E5 20d8     왼쪽 입력과 같다
loc_81E7
        BRA    loc_81D2                 ; 81E7 20e9     오른쪽 입력과 같다

* ---- r1_stairs_lower: 방 1 구간 4, 아래쪽 계단. ($5C, $2B)에서 아래층 ($77, $10)까지
r1_stairs_lower
        CMPB   #$01                     ; 81E9 c101     왼쪽 = 올라가기
        BEQ    loc_81FA                 ; 81EB 270d
        CMPB   #$02                     ; 81ED c102     오른쪽 = 내려가기
        BEQ    loc_820C                 ; 81EF 271b
        CMPB   #$04                     ; 81F1 c104     위 = 올라가기
        BEQ    loc_8221                 ; 81F3 272c
        CMPB   #$08                     ; 81F5 c108     아래 = 내려가기
        BEQ    loc_821F                 ; 81F7 2726
loc_81F9
        RTS                             ; 81F9 39
loc_81FA
        BSR    move_up_left             ; 81FA 8d94     왼쪽 위로
        LDA    <<-$0C,X                 ; 81FC a614
        CMPA   #$5C                     ; 81FE 815c     층계참에 닿았는가
        BCC    loc_81F9                 ; 8200 24f7     아직 계단 위
        DEC    <<-$0E,X                 ; 8202 6a12     구간 3(층계참)으로
        LDD    #$5C2B                   ; 8204 cc5c2b   층계참 오른쪽 끝의 좌표
        STA    <<-$0C,X                 ; 8207 a714
        STB    <<-$0A,X                 ; 8209 e716
        RTS                             ; 820B 39
loc_820C
        JSR    move_down_right          ; 820C bd819f   오른쪽 아래로
        LDA    <<-$0C,X                 ; 820F a614
        CMPA   #$75                     ; 8211 8175     아래층에 닿았는가
        BLS    loc_81F9                 ; 8213 23e4     아직 계단 위
        INC    <<-$0E,X                 ; 8215 6c12     구간 5(아래층)로
        LDD    #$7710                   ; 8217 cc7710   아래층에서 시작하는 좌표
        STA    <<-$0C,X                 ; 821A a714
        STB    <<-$0A,X                 ; 821C e716
        RTS                             ; 821E 39
loc_821F
        BRA    loc_820C                 ; 821F 20eb     오른쪽 입력과 같다
loc_8221
        BRA    loc_81FA                 ; 8221 20d7     왼쪽 입력과 같다

* ---- r1_bottom_floor: 방 1 구간 5, 아래층 (y $12 / $0A)
* 위쪽 줄은 x $30-$74가 계단으로 끊겨 있다. 오른쪽에서 왼쪽으로 가다 끊긴 곳에 닿으면 계단으로 올라선다.
r1_bottom_floor
        LDU    #r1_bottom_limits        ; 8223 ced8df   이 층의 한계
        CMPB   #$01                     ; 8226 c101     왼쪽
        BEQ    loc_8237                 ; 8228 270d
        CMPB   #$02                     ; 822A c102     오른쪽
        BEQ    loc_8266                 ; 822C 2738
        CMPB   #$04                     ; 822E c104     위
        BEQ    loc_8293                 ; 8230 2761
        CMPB   #$08                     ; 8232 c108     아래
        BEQ    loc_829B                 ; 8234 2765
        RTS                             ; 8236 39
loc_8237
        JSR    snap_to_lane             ; 8237 bd83d3   줄 위에 있는가
        BCS    loc_8265                 ; 823A 2529     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 823C 3440
        JSR    velocity_left            ; 823E bd7e79   왼쪽 속도
        JSR    move_actor               ; 8241 bdaa1c   이동
        PULS   U                        ; 8244 3540
        LDA    <<-$0C,X                 ; 8246 a614     A = x, B = y
        LDB    <<-$0A,X                 ; 8248 e616
        CMPB   ,U                       ; 824A e1c4     위쪽 줄에서만 계단에 닿는다
        BNE    loc_825D                 ; 824C 260f     아래쪽 줄은 화면 끝만 본다
        CMPA   #$70                     ; 824E 8170     계단 바로 오른쪽(x $70-$75)인가
        BCS    loc_825D                 ; 8250 250b
        CMPA   #$75                     ; 8252 8175     아직 닿지 않았으면
        BHI    loc_8265                 ; 8254 220f     그대로
        LDA    #$75                     ; 8256 8675     계단의 맨 아랫단에 맞추고
        STA    <<-$0C,X                 ; 8258 a714     x를 $75로
        DEC    <<-$0E,X                 ; 825A 6a12     구간 4(아래쪽 계단)로
        RTS                             ; 825C 39
loc_825D
        CMPA   #$18                     ; 825D 8118     왼쪽 끝 $18까지
        BCC    loc_8265                 ; 825F 2404
        LDA    #$18                     ; 8261 8618     넘으면 $18로
        STA    <<-$0C,X                 ; 8263 a714
loc_8265
        RTS                             ; 8265 39
loc_8266
        JSR    snap_to_lane             ; 8266 bd83d3   줄 위에 있는가
        BCS    loc_8265                 ; 8269 25fa     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 826B 3440
        JSR    velocity_right           ; 826D bd7e6a   오른쪽 속도
        JSR    move_actor               ; 8270 bdaa1c   이동
        PULS   U                        ; 8273 3540
        LDA    <<-$0C,X                 ; 8275 a614     A = x, B = y
        LDB    <<-$0A,X                 ; 8277 e616
        CMPB   ,U                       ; 8279 e1c4     위쪽 줄에서만
        BNE    loc_828A                 ; 827B 260d     아래쪽 줄은 화면 끝만 본다
        CMPA   #$30                     ; 827D 8130     계단의 왼쪽 옆면에 닿았는가
        BCS    loc_8265                 ; 827F 25e4     아직 아니다
        CMPA   #$75                     ; 8281 8175     계단보다 오른쪽이면
        BCC    loc_828A                 ; 8283 2405     상관없다
        LDA    #$2F                     ; 8285 862f     계단 옆면에서 멈춘다
        STA    <<-$0C,X                 ; 8287 a714     x를 $2F로
        RTS                             ; 8289 39
loc_828A
        CMPA   #$EA                     ; 828A 81ea     오른쪽 끝 $EA까지
        BLS    loc_8265                 ; 828C 23d7
        LDA    #$EA                     ; 828E 86ea     넘으면 $EA로
        STA    <<-$0C,X                 ; 8290 a714
        RTS                             ; 8292 39
loc_8293
        JSR    check_lane_up            ; 8293 bd83cb   위로 갈 수 있는가
        BCS    loc_8265                 ; 8296 25cd     막혔다
        JMP    walk_up_to_lane          ; 8298 7e840f   위쪽 줄까지 올라간다
loc_829B
        JSR    check_lane_down          ; 829B bd83af   아래로 갈 수 있는가
        BCS    loc_8265                 ; 829E 25c5     막혔다
        JMP    walk_down_to_lane        ; 82A0 7e83fe   아래쪽 줄까지 내려간다

* ---- r1_top_floor: 방 1 구간 6, 위층 (y $A4 / $9A). 계단과 이어지지 않는다
r1_top_floor
        LDU    #r1_top_limits           ; 82A3 ced8e4   이 층의 한계
        CMPB   #$01                     ; 82A6 c101     왼쪽
        BEQ    loc_82B7                 ; 82A8 270d
        CMPB   #$02                     ; 82AA c102     오른쪽
        BEQ    loc_82BF                 ; 82AC 2711
        CMPB   #$04                     ; 82AE c104     위
        BEQ    loc_82C7                 ; 82B0 2715
        CMPB   #$08                     ; 82B2 c108     아래
        BEQ    loc_82CF                 ; 82B4 2719
loc_82B6
        RTS                             ; 82B6 39
loc_82B7
        JSR    snap_to_lane             ; 82B7 bd83d3   줄 위에 있는가
        BCS    loc_82B6                 ; 82BA 25fa
        JMP    walk_left_to_edge        ; 82BC 7e8375   왼쪽 끝 $18까지 이동
loc_82BF
        JSR    snap_to_lane             ; 82BF bd83d3   줄 위에 있는가
        BCS    loc_82B6                 ; 82C2 25f2
        JMP    walk_right_edge          ; 82C4 7e85fc   오른쪽 끝 $EA까지 이동
loc_82C7
        JSR    check_lane_up            ; 82C7 bd83cb   위로 갈 수 있는가
        BCS    loc_82B6                 ; 82CA 25ea
        JMP    walk_up_to_lane          ; 82CC 7e840f   위쪽 줄까지 올라간다
loc_82CF
        JSR    check_lane_down          ; 82CF bd83af   아래로 갈 수 있는가
        BCS    loc_82B6                 ; 82D2 25e2
        JMP    walk_down_to_lane        ; 82D4 7e83fe   아래쪽 줄까지 내려간다

* ---- player_stairs_room3: 방 3에서 주인공을 구간별 이동으로 움직인다. 구간의 뜻은 player_stairs_room1의 설명에 있다.
player_stairs_room3
        BSR    turn_player_on_stairs    ; 82D7 8d35     입력에 맞춰 방향을 바꾼다
        BCC    loc_82E6                 ; 82D9 240b     그대로면 애니메이션도 그대로
        CMPX   #$2C10                   ; 82DB 8c2c10   효과 없는 비교
        BNE    loc_82E0                 ; 82DE 2600
loc_82E0
        LDU    #anim_player             ; 82E0 cedbdd   주인공의 걷는 모습
        JSR    anim_set                 ; 82E3 bd6660
loc_82E6
        LDB    <pad                     ; 82E6 d639     B = 방향 입력
        ANDB   #$0F                     ; 82E8 c40f

* ---- stairs_room3_move: 방 3의 구간 표로 객체 X를 움직인다 (추격자도 쓴다, B = 방향 입력)
stairs_room3_move
        LDY    #room3_segment_tbl       ; 82EA 108ed8bd 방 3의 구간별 루틴
loc_82EE
        PSHS   B                        ; 82EE 3404     입력을 나중에 다시 본다
        LDA    <<-$0E,X                 ; 82F0 a612     +2 = 구간 번호
        LSLA                            ; 82F2 48       2바이트 포인터 색인
        JSR    [A,Y]                    ; 82F3 adb6     구간 루틴이 좌표와 구간 번호를 바꾼다
        LDA    <<-$0C,X                 ; 82F5 a614     둘째 스프라이트를
        STA    <$1C,X                   ; 82F7 a7881c   같은 x에
        LDA    <<-$0A,X                 ; 82FA a616     첫째 스프라이트의 y
        ADDA   #$10                     ; 82FC 8b10     16픽셀 위에 맞춘다
        STA    <$1E,X                   ; 82FE a7881e
        LDB    ,S+                      ; 8301 e6e0     입력이 있었을 때만
        BEQ    loc_830D                 ; 8303 2708
        JSR    anim_step                ; 8305 bd6667   걷는 그림을 진행
        CMPX   #$2C10                   ; 8308 8c2c10   효과 없는 비교
        BNE    loc_830D                 ; 830B 2600
loc_830D
        RTS                             ; 830D 39

* ---- turn_player_on_stairs: 주인공의 입력으로 turn_on_stairs를 부른다
turn_player_on_stairs
        LDB    <pad                     ; 830E d639     B = 방향 입력
        ANDB   #$0F                     ; 8310 c40f

* ---- turn_on_stairs: 계단 방에서 입력 B에 맞는 방향을 +$D에 넣는다. 방향이 바뀌었으면 C = 1
* 계단(구간 2-4)에서는 위아래 입력도 올라가고 내려가는 쪽의 좌우 방향으로 바꿔 그린다.
turn_on_stairs
        LDA    <<-$0E,X                 ; 8312 a612     구간 번호
        CMPA   #$02                     ; 8314 8102     0, 1은 층과 세로 길
        BCS    loc_8331                 ; 8316 2519
        CMPA   #$04                     ; 8318 8104     5, 6도 층
        BHI    loc_8331                 ; 831A 2215
        CMPB   #$02                     ; 831C c102     좌우 입력이면
        BLS    loc_8331                 ; 831E 2311     그대로
        LDA    <stage                   ; 8320 9671     현재 방
        CMPA   #$03                     ; 8322 8103     방 3은 계단이 반대로 기울었다
        BEQ    loc_832A                 ; 8324 2704
        LSRB                            ; 8326 54       방 1: 위(4)는 왼쪽(1)으로, 아래(8)는 오른쪽(2)으로
        LSRB                            ; 8327 54
        BRA    loc_8331                 ; 8328 2007
loc_832A
        LSRB                            ; 832A 54       방 3: 위(4)는 오른쪽(2)으로
        CMPB   #$02                     ; 832B c102
        BEQ    loc_8331                 ; 832D 2702
        LDB    #$01                     ; 832F c601     아래(8)는 왼쪽(1)으로
loc_8331
        CMPB   #$01                     ; 8331 c101     왼쪽
        BEQ    loc_8343                 ; 8333 270e
        CMPB   #$02                     ; 8335 c102     오른쪽
        BEQ    loc_8347                 ; 8337 270e
        CMPB   #$04                     ; 8339 c104     위
        BEQ    loc_834B                 ; 833B 270e
        CMPB   #$08                     ; 833D c108     아래
        BEQ    loc_834F                 ; 833F 270e
loc_8341
        CLRA                            ; 8341 4f       대각선이나 입력 없음: 바뀐 것 없음
        RTS                             ; 8342 39
loc_8343
        LDB    #$02                     ; 8343 c602     왼쪽을 본다
        BRA    loc_8351                 ; 8345 200a
loc_8347
        LDB    #$00                     ; 8347 c600     오른쪽을 본다
        BRA    loc_8351                 ; 8349 2006
loc_834B
        LDB    #$03                     ; 834B c603     위를 본다
        BRA    loc_8351                 ; 834D 2002
loc_834F
        LDB    #$01                     ; 834F c601     아래를 본다
loc_8351
        CMPB   <<-3,X                   ; 8351 e11d     지금 방향과 같은가
        BEQ    loc_8341                 ; 8353 27ec
        STB    <<-3,X                   ; 8355 e71d     새 방향 저장
        COMA                            ; 8357 43       C = 1: 애니메이션을 바꿔야 한다
        RTS                             ; 8358 39

* ---- r3_top_floor: 방 3 구간 0, 위층 (y $A4 / $9A). 오른쪽 끝에서 아래로 가면 계단 쪽 길이다
* 위쪽 줄은 x $18-$EA, 아래쪽 줄은 x $18-$97이다. 위쪽 줄의 x $98-$E0에서는 아래로 갈 수 없다.
r3_top_floor
        LDU    #r3_top_limits           ; 8359 ced8cb   이 층의 한계
        CMPB   #$08                     ; 835C c108     아래
        LBEQ   loc_83ED                 ; 835E 1027008b
        CMPB   #$01                     ; 8362 c101     왼쪽
        BEQ    loc_8371                 ; 8364 270b
        CMPB   #$02                     ; 8366 c102     오른쪽
        BEQ    loc_8386                 ; 8368 271c
        CMPB   #$04                     ; 836A c104     위
        LBEQ   loc_840B                 ; 836C 1027009b
        RTS                             ; 8370 39
loc_8371
        BSR    snap_to_lane             ; 8371 8d60     줄 위에 있는가
        BCS    loc_8385                 ; 8373 2510     두 줄 사이라면 옆으로 못 간다

* 왼쪽으로 움직이되 화면 왼쪽 끝 x $18에서 멈춘다. 다른 구간에서도 뛰어들어 쓴다.
walk_left_to_edge
        JSR    velocity_left            ; 8375 bd7e79   왼쪽 속도
        JSR    move_actor               ; 8378 bdaa1c   이동
        LDA    <<-$0C,X                 ; 837B a614
        CMPA   #$18                     ; 837D 8118     왼쪽 끝
        BCC    loc_8385                 ; 837F 2404
        LDA    #$18                     ; 8381 8618     넘으면 $18로
        STA    <<-$0C,X                 ; 8383 a714
loc_8385
        RTS                             ; 8385 39
loc_8386
        BSR    snap_to_lane             ; 8386 8d4b     줄 위에 있는가
        BCS    loc_8385                 ; 8388 25fb     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 838A 3440
        JSR    velocity_right           ; 838C bd7e6a   오른쪽 속도
        JSR    move_actor               ; 838F bdaa1c   이동
        PULS   U                        ; 8392 3540
        LDA    <<-$0C,X                 ; 8394 a614     A = x, B = y
        LDB    <<-$0A,X                 ; 8396 e616
        CMPB   ,U                       ; 8398 e1c4     위쪽 줄인가
        BEQ    loc_83A6                 ; 839A 270a
        CMPA   <<2,U                    ; 839C a142     아래쪽 줄은 계단 구멍의 왼쪽 끝까지
        BCS    loc_8385                 ; 839E 25e5
        LDA    <<2,U                    ; 83A0 a642     구멍 바로 옆에
        DECA                            ; 83A2 4a
        STA    <<-$0C,X                 ; 83A3 a714     멈춘다
        RTS                             ; 83A5 39
loc_83A6
        CMPA   #$EA                     ; 83A6 81ea     위쪽 줄은 오른쪽 끝 $EA까지
        BLS    loc_8385                 ; 83A8 23db
        LDA    #$EA                     ; 83AA 86ea     넘으면 $EA로
        STA    <<-$0C,X                 ; 83AC a714
        RTS                             ; 83AE 39

* ---- check_lane_down: 층에서 아래로 갈 수 있는지 본다. C = 1이면 막힘
* U = 층의 한계 5바이트: +0 위쪽 줄 y, +1 아래쪽 줄 y, +2/+3 계단으로 끊긴 x 범위, +4 그 범위에서 위아래로 못 움직이는 줄의 y
check_lane_down
        LDB    <<-$0A,X                 ; 83AF e616
        CMPB   <<1,U                    ; 83B1 e141     이미 아래쪽 줄이면
        BEQ    loc_83C7                 ; 83B3 2712     막힘
loc_83B5
        LDA    <<2,U                    ; 83B5 a642     계단으로 끊긴 곳이 있는 층인가
        BEQ    loc_83C9                 ; 83B7 2710     없으면 갈 수 있다
        LDA    <<-$0C,X                 ; 83B9 a614     지금 x
        CMPA   <<2,U                    ; 83BB a142     끊긴 범위의 왼쪽이면
        BCS    loc_83C9                 ; 83BD 250a     갈 수 있다
        CMPA   <<3,U                    ; 83BF a143     끊긴 범위의 오른쪽이면
        BHI    loc_83C9                 ; 83C1 2206     갈 수 있다
        CMPB   <<4,U                    ; 83C3 e144     이 줄에서는 반대쪽 줄이 끊겨 있는가
        BNE    loc_83C9                 ; 83C5 2602
loc_83C7
        COMA                            ; 83C7 43       C = 1: 막힘
        RTS                             ; 83C8 39
loc_83C9
        CLRA                            ; 83C9 4f       C = 0: 갈 수 있다
        RTS                             ; 83CA 39

* ---- check_lane_up: 층에서 위로 갈 수 있는지 본다. C = 1이면 막힘 (U는 check_lane_down과 같다)
check_lane_up
        LDB    <<-$0A,X                 ; 83CB e616
        CMPB   ,U                       ; 83CD e1c4     이미 위쪽 줄이면
        BEQ    loc_83C7                 ; 83CF 27f6     막힘
        BRA    loc_83B5                 ; 83D1 20e2     끊긴 범위 검사는 같다

* ---- snap_to_lane: 옆으로 가기 전에 y를 가까운 줄에 맞춘다
* 줄에서 4픽셀 안이면 그 줄의 y로 맞추고 C = 0, 두 줄 사이에 있으면 C = 1을 돌려준다.
snap_to_lane
        LDD    ,U                       ; 83D3 ecc4     A = 위쪽 줄, B = 아래쪽 줄
        SUBA   #$04                     ; 83D5 8004     위쪽 줄의 4픽셀 아래까지 허용
        CMPA   <<-$0A,X                 ; 83D7 a116
        BHI    loc_83E1                 ; 83D9 2206     그보다 아래다
        LDA    ,U                       ; 83DB a6c4     위쪽 줄에 맞춘다
loc_83DD
        CLRB                            ; 83DD 5f       C = 0
        STA    <<-$0A,X                 ; 83DE a716     줄의 y로 맞춘다
        RTS                             ; 83E0 39
loc_83E1
        ADDB   #$04                     ; 83E1 cb04     아래쪽 줄의 4픽셀 위까지 허용
        CMPB   <<-$0A,X                 ; 83E3 e116
        BCS    loc_83EB                 ; 83E5 2504     그보다 위면 두 줄 사이
        LDA    <<1,U                    ; 83E7 a641     아래쪽 줄에 맞춘다
        BRA    loc_83DD                 ; 83E9 20f2
loc_83EB
        COMB                            ; 83EB 53       C = 1: 옆으로 갈 수 없다
        RTS                             ; 83EC 39
loc_83ED
        LDA    <<-$0C,X                 ; 83ED a614     방 3 위층에서 아래로 갈 때
        CMPA   #$E1                     ; 83EF 81e1     오른쪽 끝의 계단 입구(x >= $E1)인가
        BCS    loc_83FA                 ; 83F1 2507
        LDA    #$E1                     ; 83F3 86e1     세로 길에 맞추고
        STA    <<-$0C,X                 ; 83F5 a714
        INC    <<-$0E,X                 ; 83F7 6c12     구간 1로
loc_83F9
        RTS                             ; 83F9 39
loc_83FA
        BSR    check_lane_down          ; 83FA 8db3     이 자리에서 아래로 갈 수 있는가
        BCS    loc_83F9                 ; 83FC 25fb     막혔다

* 아래로 움직이되 아래쪽 줄(+1,U)에서 멈춘다. 여러 층에서 함께 쓴다.
walk_down_to_lane
        BSR    step_down                ; 83FE 8d2b     아래로 이동
        LDA    <<-$0A,X                 ; 8400 a616
        CMPA   <<1,U                    ; 8402 a141     아래쪽 줄을
        BCC    loc_840A                 ; 8404 2404     아직 줄 위쪽이면 그대로
        LDA    <<1,U                    ; 8406 a641     넘으면 줄에 맞춘다
        STA    <<-$0A,X                 ; 8408 a716
loc_840A
        RTS                             ; 840A 39
loc_840B
        BSR    check_lane_up            ; 840B 8dbe     위로 갈 수 있는가
        BCS    loc_83F9                 ; 840D 25ea     막혔다

* 위로 움직이되 위쪽 줄(+0,U)에서 멈춘다. 여러 층에서 함께 쓴다.
walk_up_to_lane
        BSR    step_up                  ; 840F 8d0b     위로 이동
        LDA    <<-$0A,X                 ; 8411 a616
        CMPA   ,U                       ; 8413 a1c4     위쪽 줄을
        BLS    loc_841B                 ; 8415 2304     아직 줄 아래쪽이면 그대로
        LDA    ,U                       ; 8417 a6c4     넘으면 줄에 맞춘다
        STA    <<-$0A,X                 ; 8419 a716
loc_841B
        RTS                             ; 841B 39

* ---- step_up: 똑바로 위로 한 프레임 움직인다 (U 보존)
step_up PSHS   U                        ; 841C 3440
        JSR    velocity_up_only         ; 841E bd7e96   위쪽 속도
        CLR    <<-2,X                   ; 8421 6f1e     옆으로는 움직이지 않는다
        CLR    <<-1,X                   ; 8423 6f1f
        JSR    move_actor               ; 8425 bdaa1c   두 스프라이트를 움직인다
        PULS   U                        ; 8428 3540
        RTS                             ; 842A 39

* ---- step_down: 똑바로 아래로 한 프레임 움직인다 (U 보존)
step_down
        PSHS   U                        ; 842B 3440
        JSR    velocity_down_only       ; 842D bd7eb3   아래쪽 속도
        CLR    <<-2,X                   ; 8430 6f1e     옆으로는 움직이지 않는다
        CLR    <<-1,X                   ; 8432 6f1f
        JSR    move_actor               ; 8434 bdaa1c   두 스프라이트를 움직인다
        PULS   U                        ; 8437 3540
        RTS                             ; 8439 39

* ---- r3_stair_top: 방 3 구간 1, 위층과 계단을 잇는 짧은 세로 길 (x $E1, y $9D-$A4)
r3_stair_top
        CMPB   #$01                     ; 843A c101     왼쪽
        BEQ    loc_8476                 ; 843C 2738
        CMPB   #$02                     ; 843E c102     오른쪽
        BEQ    loc_844B                 ; 8440 2709
        CMPB   #$04                     ; 8442 c104     위
        BEQ    r3_stair_top_up          ; 8444 2714
        CMPB   #$08                     ; 8446 c108     아래
        BEQ    loc_8467                 ; 8448 271d
        RTS                             ; 844A 39
loc_844B
        BSR    r3_stair_top_up          ; 844B 8d0d     오른쪽도 위로 가는 것과 같다
        LDA    <<-$0A,X                 ; 844D a616
        CMPA   #$A2                     ; 844F 81a2     위쪽 끝 가까이 왔으면
        BCS    loc_8459                 ; 8451 2506     아직이면 그대로
        DEC    <<-$0E,X                 ; 8453 6a12     구간 0(위층)으로
        LDA    #$A4                     ; 8455 86a4     위쪽 줄에 맞춘다
        STA    <<-$0A,X                 ; 8457 a716
loc_8459
        RTS                             ; 8459 39

* ---- r3_stair_top_up: 위로 움직이되 y $A4를 넘지 않는다
r3_stair_top_up
        BSR    step_up                  ; 845A 8dc0     위로 이동
        LDA    <<-$0A,X                 ; 845C a616
        CMPA   #$A4                     ; 845E 81a4     한계 안이면 끝
        BLS    loc_8466                 ; 8460 2304
        LDA    #$A4                     ; 8462 86a4     넘으면 $A4로
        STA    <<-$0A,X                 ; 8464 a716
loc_8466
        RTS                             ; 8466 39
loc_8467
        BSR    step_down                ; 8467 8dc2     아래로 이동
        LDA    <<-$0A,X                 ; 8469 a616
        CMPA   #$9D                     ; 846B 819d     계단에 닿지 않았으면 끝
        BCC    loc_8466                 ; 846D 24f7
        LDA    #$9D                     ; 846F 869d     계단의 맨 윗단에 맞추고
        STA    <<-$0A,X                 ; 8471 a716
        INC    <<-$0E,X                 ; 8473 6c12     구간 2(계단)로
        RTS                             ; 8475 39
loc_8476
        LDA    <<-$0A,X                 ; 8476 a616     왼쪽을 누르면 가까운 쪽 끝으로 나간다
        CMPA   #$A2                     ; 8478 81a2     위쪽 끝 가까이면
        BCS    loc_8482                 ; 847A 2506     아니면 아래쪽 끝을 본다
        DEC    <<-$0E,X                 ; 847C 6a12     구간 0(위층)으로
        LDB    #$A4                     ; 847E c6a4     위쪽 줄에 맞춘다
        BRA    loc_848A                 ; 8480 2008
loc_8482
        CMPA   #$9F                     ; 8482 819f     계단 가까이면
        BHI    loc_848C                 ; 8484 2206     가운데쯤이면 그대로 둔다
        INC    <<-$0E,X                 ; 8486 6c12     구간 2(계단)로
        LDB    #$9D                     ; 8488 c69d     계단의 맨 윗단에 맞춘다
loc_848A
        STB    <<-$0A,X                 ; 848A e716
loc_848C
        RTS                             ; 848C 39

* ---- r3_stairs_upper: 방 3 구간 2, 위쪽 계단. ($E1, $9D)와 층계참 ($B7, $73) 사이의 비스듬한 길
r3_stairs_upper
        CMPB   #$01                     ; 848D c101     왼쪽 = 내려가기
        BEQ    loc_849E                 ; 848F 270d
        CMPB   #$02                     ; 8491 c102     오른쪽 = 올라가기
        BEQ    loc_84CF                 ; 8493 273a
        CMPB   #$04                     ; 8495 c104     위 = 올라가기
        BEQ    loc_84E1                 ; 8497 2748
        CMPB   #$08                     ; 8499 c108     아래 = 내려가기
        BEQ    loc_84E3                 ; 849B 2746
        RTS                             ; 849D 39
loc_849E
        BSR    move_down_left           ; 849E 8d10     왼쪽 아래로
        LDA    <<-$0C,X                 ; 84A0 a614
        CMPA   #$B7                     ; 84A2 81b7     층계참에 닿았는가
        BCC    loc_84AF                 ; 84A4 2409     아직 계단 위
        INC    <<-$0E,X                 ; 84A6 6c12     구간 3(층계참)으로
        LDD    #$B773                   ; 84A8 ccb773   층계참 오른쪽 끝의 좌표
        STA    <<-$0C,X                 ; 84AB a714     x = $B7
        STB    <<-$0A,X                 ; 84AD e716     y = $73
loc_84AF
        RTS                             ; 84AF 39
