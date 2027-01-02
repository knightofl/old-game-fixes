* player_stairs.asm - $8099 부터

* ---- player_stairs_room1: 방 1에서 주인공을 구간별 이동으로 움직인다
*
* 방 1과 3은 층이 셋인 구조다. 객체의 +2(구간 번호)가 지금 있는 층이나 계단을 나타낸다.
* 층마다 좁은 길이 두 줄이라 y는 위쪽 줄과 아래쪽 줄 두 값에 달라붙는다.
* 방 1($DA2D): 0 가운데 층, 1 층과 계단 사이의 세로 길, 2 위쪽 계단, 3 층계참, 4 아래쪽 계단, 5 아래층, 6 위층.
* 방 3($DA3B): 0 위층, 1 층과 계단 사이의 세로 길, 2 위쪽 계단, 3 층계참, 4 아래쪽 계단, 5 가운데 층, 6 아래층.
* 번호가 커질수록 계단을 내려간다. 6번은 계단과 이어지지 않아 문으로만 드나든다.
player_stairs_room1
        JSR    turn_player_on_stairs    ; 8099 bd8323   입력에 맞춰 방향을 바꾼다. C = 1이면 바뀜
        BCC    loc_80A9                 ; 809C 240b     그대로면 애니메이션도 그대로
        CMPX   #$2C10                   ; 809E 8c2c10   효과 없는 비교 (지워진 코드의 흔적)
        BNE    loc_80A3                 ; 80A1 2600
loc_80A3
        LDU    #anim_player             ; 80A3 cedd71   주인공의 걷는 모습
        JSR    anim_set                 ; 80A6 bd6679   새 방향의 애니메이션
loc_80A9
        LDB    <pad                     ; 80A9 d639     B = 방향 입력
        ANDB   #$0F                     ; 80AB c40f

* ---- stairs_room1_move: 방 1의 구간 표로 객체 X를 움직인다 (추격자도 쓴다, B = 방향 입력)
stairs_room1_move
        LDY    #room1_segment_tbl       ; 80AD 108eda2d 방 1의 구간별 루틴
        JMP    loc_8303                 ; 80B1 7e8303

* ---- r1_mid_floor: 방 1 구간 0, 가운데 층 (y $5C / $52). 왼쪽 끝에서 아래로 가면 계단 쪽 길이다
* 위쪽 줄은 x $18-$EA, 아래쪽 줄은 x $68-$EA이다. 위쪽 줄의 x $1F-$67에서는 아래로 갈 수 없다.
r1_mid_floor
        LDU    #r1_mid_limits           ; 80B4 ceda58   이 층의 한계
        CMPB   #$08                     ; 80B7 c108     아래
        BEQ    loc_80FA                 ; 80B9 273f
        CMPB   #$01                     ; 80BB c101     왼쪽
        BEQ    loc_80D0                 ; 80BD 2711
        CMPB   #$02                     ; 80BF c102     오른쪽
        BEQ    loc_80C8                 ; 80C1 2705
        CMPB   #$04                     ; 80C3 c104     위
        BEQ    loc_810F                 ; 80C5 2748
        RTS                             ; 80C7 39
loc_80C8
        JSR    snap_to_lane             ; 80C8 bd83e8   줄 위에 있는가
        BCS    loc_80F9                 ; 80CB 252c     두 줄 사이라면 옆으로 못 간다
        JMP    walk_right_edge          ; 80CD 7e8611   오른쪽 끝($EA)까지 이동
loc_80D0
        JSR    snap_to_lane             ; 80D0 bd83e8   줄 위에 있는가
        BCS    loc_80F9                 ; 80D3 2524     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 80D5 3440     한계 포인터를 지킨다
        JSR    velocity_left            ; 80D7 bd7e8e   왼쪽 속도
        JSR    move_actor               ; 80DA bdaa22   두 스프라이트를 함께 움직인다
        PULS   U                        ; 80DD 3540     한계 포인터를 되찾는다
        LDA    <<-$0C,X                 ; 80DF a614     A = x, B = y
        LDB    <<-$0A,X                 ; 80E1 e616
        CMPB   ,U                       ; 80E3 e1c4     위쪽 줄인가
        BEQ    loc_80F1                 ; 80E5 270a     위쪽 줄이면 화면 끝만 본다
        CMPA   <<3,U                    ; 80E7 a143     아래쪽 줄은 계단 구멍의 오른쪽 끝에서
        BHI    loc_80F9                 ; 80E9 220e     아직 여유가 있다
        LDA    <<3,U                    ; 80EB a643     구멍 바로 옆에
        INCA                            ; 80ED 4c
        STA    <<-$0C,X                 ; 80EE a714     멈춘다
        RTS                             ; 80F0 39
loc_80F1
        CMPA   #$18                     ; 80F1 8118     위쪽 줄은 화면 왼쪽 끝 $18까지
        BCC    loc_80F9                 ; 80F3 2404
        LDA    #$18                     ; 80F5 8618     넘으면 $18로
        STA    <<-$0C,X                 ; 80F7 a714
loc_80F9
        RTS                             ; 80F9 39
loc_80FA
        LDA    <<-$0C,X                 ; 80FA a614     아래로 갈 때
        CMPA   #$1E                     ; 80FC 811e     왼쪽 끝의 계단 입구(x <= $1E)인가
        BHI    loc_8107                 ; 80FE 2207
        INC    <<-$0E,X                 ; 8100 6c12     구간 1로
        LDA    #$1E                     ; 8102 861e     세로 길의 한가운데에 맞춘다
        STA    <<-$0C,X                 ; 8104 a714
loc_8106
        RTS                             ; 8106 39
loc_8107
        JSR    check_lane_down          ; 8107 bd83c4   이 자리에서 아래로 갈 수 있는가
        BCS    loc_8106                 ; 810A 25fa     막혔다
        JMP    walk_down_to_lane        ; 810C 7e8413   아래쪽 줄까지 내려간다
loc_810F
        JSR    check_lane_up            ; 810F bd83e0   위로 갈 수 있는가
        BCS    loc_8106                 ; 8112 25f2     막혔다
        JMP    walk_up_to_lane          ; 8114 7e8424   위쪽 줄까지 올라간다

* ---- r1_stair_top: 방 1 구간 1, 가운데 층과 계단을 잇는 짧은 세로 길 (x $1E, y $55-$5C)
r1_stair_top
        CMPB   #$01                     ; 8117 c101     왼쪽
        BEQ    loc_8128                 ; 8119 270d
        CMPB   #$02                     ; 811B c102     오른쪽
        BEQ    loc_8155                 ; 811D 2736
        CMPB   #$04                     ; 811F c104     위
        BEQ    r1_stair_top_up          ; 8121 2714
        CMPB   #$08                     ; 8123 c108     아래
        BEQ    loc_8145                 ; 8125 271e
        RTS                             ; 8127 39
loc_8128
        BSR    r1_stair_top_up          ; 8128 8d0d     왼쪽도 위로 가는 것과 같다
        LDA    <<-$0A,X                 ; 812A a616     지금 높이
        CMPA   #$5A                     ; 812C 815a     위쪽 끝 가까이 왔으면
        BCS    loc_8136                 ; 812E 2506     아직이면 그대로
        DEC    <<-$0E,X                 ; 8130 6a12     구간 0(가운데 층)으로
        LDA    #$5C                     ; 8132 865c     위쪽 줄에 맞춘다
        STA    <<-$0A,X                 ; 8134 a716
loc_8136
        RTS                             ; 8136 39

* ---- r1_stair_top_up: 위로 움직이되 y $5C를 넘지 않는다
r1_stair_top_up
        JSR    step_up                  ; 8137 bd8431   위로 이동
        LDA    <<-$0A,X                 ; 813A a616
        CMPA   #$5C                     ; 813C 815c     한계 안이면
        BLS    loc_8136                 ; 813E 23f6     끝
        LDA    #$5C                     ; 8140 865c     넘으면 $5C로
        STA    <<-$0A,X                 ; 8142 a716     한계에 맞춘다
        RTS                             ; 8144 39
loc_8145
        JSR    step_down                ; 8145 bd8440   아래로 이동
        LDA    <<-$0A,X                 ; 8148 a616     지금 높이
        CMPA   #$55                     ; 814A 8155     계단에 닿지 않았으면
        BCC    loc_8136                 ; 814C 24e8     끝
        LDA    #$55                     ; 814E 8655     계단의 맨 윗단에 맞추고
        STA    <<-$0A,X                 ; 8150 a716
        INC    <<-$0E,X                 ; 8152 6c12     구간 2(계단)로
        RTS                             ; 8154 39
loc_8155
        LDA    <<-$0A,X                 ; 8155 a616     오른쪽을 누르면 가까운 쪽 끝으로 나간다
        CMPA   #$5A                     ; 8157 815a     위쪽 끝 가까이면
        BCS    loc_8161                 ; 8159 2506     아니면 아래쪽 끝을 본다
        DEC    <<-$0E,X                 ; 815B 6a12     구간 0(가운데 층)으로
        LDA    #$5C                     ; 815D 865c     위쪽 줄에 맞춘다
        BRA    loc_8169                 ; 815F 2008
loc_8161
        CMPA   #$57                     ; 8161 8157     계단 가까이면
        BHI    loc_816B                 ; 8163 2206
        INC    <<-$0E,X                 ; 8165 6c12     구간 2(계단)로
        LDA    #$55                     ; 8167 8655     계단의 맨 윗단에 맞춘다
loc_8169
        STA    <<-$0A,X                 ; 8169 a716     정한 높이에 맞춘다
loc_816B
        RTS                             ; 816B 39

* ---- r1_stairs_upper: 방 1 구간 2, 위쪽 계단. (x $1E, y $55)와 ($48, $2B) 사이의 비스듬한 길
r1_stairs_upper
        CMPB   #$01                     ; 816C c101     왼쪽 = 올라가기
        BEQ    loc_817D                 ; 816E 270d
        CMPB   #$02                     ; 8170 c102     오른쪽 = 내려가기
        BEQ    loc_818F                 ; 8172 271b
        CMPB   #$04                     ; 8174 c104     위 = 올라가기
        BEQ    loc_81A1                 ; 8176 2729
        CMPB   #$08                     ; 8178 c108     아래 = 내려가기
        BEQ    loc_81A3                 ; 817A 2727
        RTS                             ; 817C 39
loc_817D
        BSR    move_up_left             ; 817D 8d26     왼쪽 위로
        LDA    <<-$0C,X                 ; 817F a614     지금 x
        CMPA   #$1E                     ; 8181 811e     맨 윗단에 닿았는가
        BCC    loc_818E                 ; 8183 2409     아직 계단 위
        LDD    #$1E55                   ; 8185 cc1e55   맨 윗단의 좌표
        STA    <<-$0C,X                 ; 8188 a714
        STB    <<-$0A,X                 ; 818A e716
        DEC    <<-$0E,X                 ; 818C 6a12     구간 1(세로 길)로
loc_818E
        RTS                             ; 818E 39
loc_818F
        BSR    move_down_right          ; 818F 8d23     오른쪽 아래로
        LDA    <<-$0C,X                 ; 8191 a614
        CMPA   #$48                     ; 8193 8148     층계참에 닿았는가
        BLS    loc_818E                 ; 8195 23f7     아직 계단 위
        INC    <<-$0E,X                 ; 8197 6c12     구간 3(층계참)으로
        LDD    #$482B                   ; 8199 cc482b   층계참 왼쪽 끝의 좌표
        STA    <<-$0C,X                 ; 819C a714
        STB    <<-$0A,X                 ; 819E e716
        RTS                             ; 81A0 39
loc_81A1
        BRA    loc_817D                 ; 81A1 20da     왼쪽 입력과 같다
loc_81A3
        BRA    loc_818F                 ; 81A3 20ea     오른쪽 입력과 같다

* ---- move_up_left: 왼쪽 위로 비스듬히 한 프레임 움직인다 (축마다 0.75픽셀 x 배율)
move_up_left
        JSR    slope_speed              ; 81A5 bd84dc   한 축의 속도
        STD    ,X                       ; 81A8 ed84     위로는 양수
        COMA                            ; 81AA 43       부호를 뒤집은 값이
        COMB                            ; 81AB 53
        ADDD   #$0001                   ; 81AC c30001
        STD    <<-2,X                   ; 81AF ed1e     왼쪽으로는 음수
        JMP    move_actor               ; 81B1 7eaa22   두 스프라이트를 움직인다

* ---- move_down_right: 오른쪽 아래로 비스듬히 한 프레임 움직인다
move_down_right
        JSR    slope_speed              ; 81B4 bd84dc   한 축의 속도
        STD    <<-2,X                   ; 81B7 ed1e     오른쪽으로는 양수
        COMA                            ; 81B9 43       부호를 뒤집은 값이
        COMB                            ; 81BA 53
        ADDD   #$0001                   ; 81BB c30001
        STD    ,X                       ; 81BE ed84     아래로는 음수
        JMP    move_actor               ; 81C0 7eaa22   두 스프라이트를 움직인다

* ---- r1_landing: 방 1 구간 3, 층계참 (y $2B, x $48-$5C)
r1_landing
        CMPB   #$01                     ; 81C3 c101     왼쪽
        BEQ    loc_81D4                 ; 81C5 270d
        CMPB   #$02                     ; 81C7 c102     오른쪽
        BEQ    loc_81E7                 ; 81C9 271c
        CMPB   #$04                     ; 81CB c104     위 = 위쪽 계단이 있는 왼쪽으로
        BEQ    loc_81FA                 ; 81CD 272b
        CMPB   #$08                     ; 81CF c108     아래 = 아래쪽 계단이 있는 오른쪽으로
        BEQ    loc_81FC                 ; 81D1 2729
        RTS                             ; 81D3 39
loc_81D4
        JSR    velocity_left            ; 81D4 bd7e8e   왼쪽 속도
        JSR    move_actor               ; 81D7 bdaa22   이동
        LDA    <<-$0C,X                 ; 81DA a614
        CMPA   #$48                     ; 81DC 8148     위쪽 계단에 닿았는가
        BCC    loc_81E6                 ; 81DE 2406     아직 층계참 위
        LDA    #$48                     ; 81E0 8648     층계참 왼쪽 끝에 맞추고
        STA    <<-$0C,X                 ; 81E2 a714
        DEC    <<-$0E,X                 ; 81E4 6a12     구간 2(위쪽 계단)로
loc_81E6
        RTS                             ; 81E6 39
loc_81E7
        JSR    velocity_right           ; 81E7 bd7e7f   오른쪽 속도
        JSR    move_actor               ; 81EA bdaa22   이동
        LDA    <<-$0C,X                 ; 81ED a614
        CMPA   #$5C                     ; 81EF 815c     아래쪽 계단에 닿았는가
        BLS    loc_81E6                 ; 81F1 23f3     아직 층계참 위
        LDA    #$5C                     ; 81F3 865c     층계참 오른쪽 끝에 맞추고
        STA    <<-$0C,X                 ; 81F5 a714
        INC    <<-$0E,X                 ; 81F7 6c12     구간 4(아래쪽 계단)로
        RTS                             ; 81F9 39
loc_81FA
        BRA    loc_81D4                 ; 81FA 20d8     왼쪽 입력과 같다
loc_81FC
        BRA    loc_81E7                 ; 81FC 20e9     오른쪽 입력과 같다

* ---- r1_stairs_lower: 방 1 구간 4, 아래쪽 계단. ($5C, $2B)에서 아래층 ($77, $10)까지
r1_stairs_lower
        CMPB   #$01                     ; 81FE c101     왼쪽 = 올라가기
        BEQ    loc_820F                 ; 8200 270d
        CMPB   #$02                     ; 8202 c102     오른쪽 = 내려가기
        BEQ    loc_8221                 ; 8204 271b
        CMPB   #$04                     ; 8206 c104     위 = 올라가기
        BEQ    loc_8236                 ; 8208 272c
        CMPB   #$08                     ; 820A c108     아래 = 내려가기
        BEQ    loc_8234                 ; 820C 2726
loc_820E
        RTS                             ; 820E 39
loc_820F
        BSR    move_up_left             ; 820F 8d94     왼쪽 위로
        LDA    <<-$0C,X                 ; 8211 a614
        CMPA   #$5C                     ; 8213 815c     층계참에 닿았는가
        BCC    loc_820E                 ; 8215 24f7     아직 계단 위
        DEC    <<-$0E,X                 ; 8217 6a12     구간 3(층계참)으로
        LDD    #$5C2B                   ; 8219 cc5c2b   층계참 오른쪽 끝의 좌표
        STA    <<-$0C,X                 ; 821C a714
        STB    <<-$0A,X                 ; 821E e716
        RTS                             ; 8220 39
loc_8221
        JSR    move_down_right          ; 8221 bd81b4   오른쪽 아래로
        LDA    <<-$0C,X                 ; 8224 a614
        CMPA   #$75                     ; 8226 8175     아래층에 닿았는가
        BLS    loc_820E                 ; 8228 23e4     아직 계단 위
        INC    <<-$0E,X                 ; 822A 6c12     구간 5(아래층)로
        LDD    #$7710                   ; 822C cc7710   아래층에서 시작하는 좌표
        STA    <<-$0C,X                 ; 822F a714
        STB    <<-$0A,X                 ; 8231 e716
        RTS                             ; 8233 39
loc_8234
        BRA    loc_8221                 ; 8234 20eb     오른쪽 입력과 같다
loc_8236
        BRA    loc_820F                 ; 8236 20d7     왼쪽 입력과 같다

* ---- r1_bottom_floor: 방 1 구간 5, 아래층 (y $12 / $0A)
* 위쪽 줄은 x $30-$74가 계단으로 끊겨 있다. 오른쪽에서 왼쪽으로 가다 끊긴 곳에 닿으면 계단으로 올라선다.
r1_bottom_floor
        LDU    #r1_bottom_limits        ; 8238 ceda5d   이 층의 한계
        CMPB   #$01                     ; 823B c101     왼쪽
        BEQ    loc_824C                 ; 823D 270d
        CMPB   #$02                     ; 823F c102     오른쪽
        BEQ    loc_827B                 ; 8241 2738
        CMPB   #$04                     ; 8243 c104     위
        BEQ    loc_82A8                 ; 8245 2761
        CMPB   #$08                     ; 8247 c108     아래
        BEQ    loc_82B0                 ; 8249 2765
        RTS                             ; 824B 39
loc_824C
        JSR    snap_to_lane             ; 824C bd83e8   줄 위에 있는가
        BCS    loc_827A                 ; 824F 2529     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 8251 3440
        JSR    velocity_left            ; 8253 bd7e8e   왼쪽 속도
        JSR    move_actor               ; 8256 bdaa22   이동
        PULS   U                        ; 8259 3540
        LDA    <<-$0C,X                 ; 825B a614     A = x, B = y
        LDB    <<-$0A,X                 ; 825D e616
        CMPB   ,U                       ; 825F e1c4     위쪽 줄에서만 계단에 닿는다
        BNE    loc_8272                 ; 8261 260f     아래쪽 줄은 화면 끝만 본다
        CMPA   #$70                     ; 8263 8170     계단 바로 오른쪽(x $70-$75)인가
        BCS    loc_8272                 ; 8265 250b
        CMPA   #$75                     ; 8267 8175     아직 닿지 않았으면
        BHI    loc_827A                 ; 8269 220f     그대로
        LDA    #$75                     ; 826B 8675     계단의 맨 아랫단에 맞추고
        STA    <<-$0C,X                 ; 826D a714     x를 $75로
        DEC    <<-$0E,X                 ; 826F 6a12     구간 4(아래쪽 계단)로
        RTS                             ; 8271 39
loc_8272
        CMPA   #$18                     ; 8272 8118     왼쪽 끝 $18까지
        BCC    loc_827A                 ; 8274 2404
        LDA    #$18                     ; 8276 8618     넘으면 $18로
        STA    <<-$0C,X                 ; 8278 a714
loc_827A
        RTS                             ; 827A 39
loc_827B
        JSR    snap_to_lane             ; 827B bd83e8   줄 위에 있는가
        BCS    loc_827A                 ; 827E 25fa     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 8280 3440
        JSR    velocity_right           ; 8282 bd7e7f   오른쪽 속도
        JSR    move_actor               ; 8285 bdaa22   이동
        PULS   U                        ; 8288 3540
        LDA    <<-$0C,X                 ; 828A a614     A = x, B = y
        LDB    <<-$0A,X                 ; 828C e616
        CMPB   ,U                       ; 828E e1c4     위쪽 줄에서만
        BNE    loc_829F                 ; 8290 260d     아래쪽 줄은 화면 끝만 본다
        CMPA   #$30                     ; 8292 8130     계단의 왼쪽 옆면에 닿았는가
        BCS    loc_827A                 ; 8294 25e4     아직 아니다
        CMPA   #$75                     ; 8296 8175     계단보다 오른쪽이면
        BCC    loc_829F                 ; 8298 2405     상관없다
        LDA    #$2F                     ; 829A 862f     계단 옆면에서 멈춘다
        STA    <<-$0C,X                 ; 829C a714     x를 $2F로
        RTS                             ; 829E 39
loc_829F
        CMPA   #$EA                     ; 829F 81ea     오른쪽 끝 $EA까지
        BLS    loc_827A                 ; 82A1 23d7
        LDA    #$EA                     ; 82A3 86ea     넘으면 $EA로
        STA    <<-$0C,X                 ; 82A5 a714
        RTS                             ; 82A7 39
loc_82A8
        JSR    check_lane_up            ; 82A8 bd83e0   위로 갈 수 있는가
        BCS    loc_827A                 ; 82AB 25cd     막혔다
        JMP    walk_up_to_lane          ; 82AD 7e8424   위쪽 줄까지 올라간다
loc_82B0
        JSR    check_lane_down          ; 82B0 bd83c4   아래로 갈 수 있는가
        BCS    loc_827A                 ; 82B3 25c5     막혔다
        JMP    walk_down_to_lane        ; 82B5 7e8413   아래쪽 줄까지 내려간다

* ---- r1_top_floor: 방 1 구간 6, 위층 (y $A4 / $9A). 계단과 이어지지 않는다
r1_top_floor
        LDU    #r1_top_limits           ; 82B8 ceda62   이 층의 한계
        CMPB   #$01                     ; 82BB c101     왼쪽
        BEQ    loc_82CC                 ; 82BD 270d
        CMPB   #$02                     ; 82BF c102     오른쪽
        BEQ    loc_82D4                 ; 82C1 2711
        CMPB   #$04                     ; 82C3 c104     위
        BEQ    loc_82DC                 ; 82C5 2715
        CMPB   #$08                     ; 82C7 c108     아래
        BEQ    loc_82E4                 ; 82C9 2719
loc_82CB
        RTS                             ; 82CB 39
loc_82CC
        JSR    snap_to_lane             ; 82CC bd83e8   줄 위에 있는가
        BCS    loc_82CB                 ; 82CF 25fa
        JMP    walk_left_to_edge        ; 82D1 7e838a   왼쪽 끝 $18까지 이동
loc_82D4
        JSR    snap_to_lane             ; 82D4 bd83e8   줄 위에 있는가
        BCS    loc_82CB                 ; 82D7 25f2
        JMP    walk_right_edge          ; 82D9 7e8611   오른쪽 끝 $EA까지 이동
loc_82DC
        JSR    check_lane_up            ; 82DC bd83e0   위로 갈 수 있는가
        BCS    loc_82CB                 ; 82DF 25ea
        JMP    walk_up_to_lane          ; 82E1 7e8424   위쪽 줄까지 올라간다
loc_82E4
        JSR    check_lane_down          ; 82E4 bd83c4   아래로 갈 수 있는가
        BCS    loc_82CB                 ; 82E7 25e2
        JMP    walk_down_to_lane        ; 82E9 7e8413   아래쪽 줄까지 내려간다

* ---- player_stairs_room3: 방 3에서 주인공을 구간별 이동으로 움직인다. 구간의 뜻은 player_stairs_room1의 설명에 있다.
player_stairs_room3
        BSR    turn_player_on_stairs    ; 82EC 8d35     입력에 맞춰 방향을 바꾼다
        BCC    loc_82FB                 ; 82EE 240b     그대로면 애니메이션도 그대로
        CMPX   #$2C10                   ; 82F0 8c2c10   효과 없는 비교
        BNE    loc_82F5                 ; 82F3 2600
loc_82F5
        LDU    #anim_player             ; 82F5 cedd71   주인공의 걷는 모습
        JSR    anim_set                 ; 82F8 bd6679
loc_82FB
        LDB    <pad                     ; 82FB d639     B = 방향 입력
        ANDB   #$0F                     ; 82FD c40f

* ---- stairs_room3_move: 방 3의 구간 표로 객체 X를 움직인다 (추격자도 쓴다, B = 방향 입력)
stairs_room3_move
        LDY    #room3_segment_tbl       ; 82FF 108eda3b 방 3의 구간별 루틴
loc_8303
        PSHS   B                        ; 8303 3404     입력을 나중에 다시 본다
        LDA    <<-$0E,X                 ; 8305 a612     +2 = 구간 번호
        LSLA                            ; 8307 48       2바이트 포인터 색인
        JSR    [A,Y]                    ; 8308 adb6     구간 루틴이 좌표와 구간 번호를 바꾼다
        LDA    <<-$0C,X                 ; 830A a614     둘째 스프라이트를
        STA    <$1C,X                   ; 830C a7881c   같은 x에
        LDA    <<-$0A,X                 ; 830F a616     첫째 스프라이트의 y
        ADDA   #$10                     ; 8311 8b10     16픽셀 위에 맞춘다
        STA    <$1E,X                   ; 8313 a7881e
        LDB    ,S+                      ; 8316 e6e0     입력이 있었을 때만
        BEQ    loc_8322                 ; 8318 2708
        JSR    anim_step                ; 831A bd6680   걷는 그림을 진행
        CMPX   #$2C10                   ; 831D 8c2c10   효과 없는 비교
        BNE    loc_8322                 ; 8320 2600
loc_8322
        RTS                             ; 8322 39

* ---- turn_player_on_stairs: 주인공의 입력으로 turn_on_stairs를 부른다
turn_player_on_stairs
        LDB    <pad                     ; 8323 d639     B = 방향 입력
        ANDB   #$0F                     ; 8325 c40f

* ---- turn_on_stairs: 계단 방에서 입력 B에 맞는 방향을 +$D에 넣는다. 방향이 바뀌었으면 C = 1
* 계단(구간 2-4)에서는 위아래 입력도 올라가고 내려가는 쪽의 좌우 방향으로 바꿔 그린다.
turn_on_stairs
        LDA    <<-$0E,X                 ; 8327 a612     구간 번호
        CMPA   #$02                     ; 8329 8102     0, 1은 층과 세로 길
        BCS    loc_8346                 ; 832B 2519
        CMPA   #$04                     ; 832D 8104     5, 6도 층
        BHI    loc_8346                 ; 832F 2215
        CMPB   #$02                     ; 8331 c102     좌우 입력이면
        BLS    loc_8346                 ; 8333 2311     그대로
        LDA    <stage                   ; 8335 9671     현재 방
        CMPA   #$03                     ; 8337 8103     방 3은 계단이 반대로 기울었다
        BEQ    loc_833F                 ; 8339 2704
        LSRB                            ; 833B 54       방 1: 위(4)는 왼쪽(1)으로, 아래(8)는 오른쪽(2)으로
        LSRB                            ; 833C 54
        BRA    loc_8346                 ; 833D 2007
loc_833F
        LSRB                            ; 833F 54       방 3: 위(4)는 오른쪽(2)으로
        CMPB   #$02                     ; 8340 c102
        BEQ    loc_8346                 ; 8342 2702
        LDB    #$01                     ; 8344 c601     아래(8)는 왼쪽(1)으로
loc_8346
        CMPB   #$01                     ; 8346 c101     왼쪽
        BEQ    loc_8358                 ; 8348 270e
        CMPB   #$02                     ; 834A c102     오른쪽
        BEQ    loc_835C                 ; 834C 270e
        CMPB   #$04                     ; 834E c104     위
        BEQ    loc_8360                 ; 8350 270e
        CMPB   #$08                     ; 8352 c108     아래
        BEQ    loc_8364                 ; 8354 270e
loc_8356
        CLRA                            ; 8356 4f       대각선이나 입력 없음: 바뀐 것 없음
        RTS                             ; 8357 39
loc_8358
        LDB    #$02                     ; 8358 c602     왼쪽을 본다
        BRA    loc_8366                 ; 835A 200a
loc_835C
        LDB    #$00                     ; 835C c600     오른쪽을 본다
        BRA    loc_8366                 ; 835E 2006
loc_8360
        LDB    #$03                     ; 8360 c603     위를 본다
        BRA    loc_8366                 ; 8362 2002
loc_8364
        LDB    #$01                     ; 8364 c601     아래를 본다
loc_8366
        CMPB   <<-3,X                   ; 8366 e11d     지금 방향과 같은가
        BEQ    loc_8356                 ; 8368 27ec
        STB    <<-3,X                   ; 836A e71d     새 방향 저장
        COMA                            ; 836C 43       C = 1: 애니메이션을 바꿔야 한다
        RTS                             ; 836D 39

* ---- r3_top_floor: 방 3 구간 0, 위층 (y $A4 / $9A). 오른쪽 끝에서 아래로 가면 계단 쪽 길이다
* 위쪽 줄은 x $18-$EA, 아래쪽 줄은 x $18-$97이다. 위쪽 줄의 x $98-$E0에서는 아래로 갈 수 없다.
r3_top_floor
        LDU    #r3_top_limits           ; 836E ceda49   이 층의 한계
        CMPB   #$08                     ; 8371 c108     아래
        LBEQ   loc_8402                 ; 8373 1027008b
        CMPB   #$01                     ; 8377 c101     왼쪽
        BEQ    loc_8386                 ; 8379 270b
        CMPB   #$02                     ; 837B c102     오른쪽
        BEQ    loc_839B                 ; 837D 271c
        CMPB   #$04                     ; 837F c104     위
        LBEQ   loc_8420                 ; 8381 1027009b
        RTS                             ; 8385 39
loc_8386
        BSR    snap_to_lane             ; 8386 8d60     줄 위에 있는가
        BCS    loc_839A                 ; 8388 2510     두 줄 사이라면 옆으로 못 간다

* 왼쪽으로 움직이되 화면 왼쪽 끝 x $18에서 멈춘다. 다른 구간에서도 뛰어들어 쓴다.
walk_left_to_edge
        JSR    velocity_left            ; 838A bd7e8e   왼쪽 속도
        JSR    move_actor               ; 838D bdaa22   이동
        LDA    <<-$0C,X                 ; 8390 a614
        CMPA   #$18                     ; 8392 8118     왼쪽 끝
        BCC    loc_839A                 ; 8394 2404
        LDA    #$18                     ; 8396 8618     넘으면 $18로
        STA    <<-$0C,X                 ; 8398 a714
loc_839A
        RTS                             ; 839A 39
loc_839B
        BSR    snap_to_lane             ; 839B 8d4b     줄 위에 있는가
        BCS    loc_839A                 ; 839D 25fb     두 줄 사이라면 옆으로 못 간다
        PSHS   U                        ; 839F 3440
        JSR    velocity_right           ; 83A1 bd7e7f   오른쪽 속도
        JSR    move_actor               ; 83A4 bdaa22   이동
        PULS   U                        ; 83A7 3540
        LDA    <<-$0C,X                 ; 83A9 a614     A = x, B = y
        LDB    <<-$0A,X                 ; 83AB e616
        CMPB   ,U                       ; 83AD e1c4     위쪽 줄인가
        BEQ    loc_83BB                 ; 83AF 270a
        CMPA   <<2,U                    ; 83B1 a142     아래쪽 줄은 계단 구멍의 왼쪽 끝까지
        BCS    loc_839A                 ; 83B3 25e5
        LDA    <<2,U                    ; 83B5 a642     구멍 바로 옆에
        DECA                            ; 83B7 4a
        STA    <<-$0C,X                 ; 83B8 a714     멈춘다
        RTS                             ; 83BA 39
loc_83BB
        CMPA   #$EA                     ; 83BB 81ea     위쪽 줄은 오른쪽 끝 $EA까지
        BLS    loc_839A                 ; 83BD 23db
        LDA    #$EA                     ; 83BF 86ea     넘으면 $EA로
        STA    <<-$0C,X                 ; 83C1 a714
        RTS                             ; 83C3 39

* ---- check_lane_down: 층에서 아래로 갈 수 있는지 본다. C = 1이면 막힘
* U = 층의 한계 5바이트: +0 위쪽 줄 y, +1 아래쪽 줄 y, +2/+3 계단으로 끊긴 x 범위, +4 그 범위에서 위아래로 못 움직이는 줄의 y
check_lane_down
        LDB    <<-$0A,X                 ; 83C4 e616
        CMPB   <<1,U                    ; 83C6 e141     이미 아래쪽 줄이면
        BEQ    loc_83DC                 ; 83C8 2712     막힘
loc_83CA
        LDA    <<2,U                    ; 83CA a642     계단으로 끊긴 곳이 있는 층인가
        BEQ    loc_83DE                 ; 83CC 2710     없으면 갈 수 있다
        LDA    <<-$0C,X                 ; 83CE a614     지금 x
        CMPA   <<2,U                    ; 83D0 a142     끊긴 범위의 왼쪽이면
        BCS    loc_83DE                 ; 83D2 250a     갈 수 있다
        CMPA   <<3,U                    ; 83D4 a143     끊긴 범위의 오른쪽이면
        BHI    loc_83DE                 ; 83D6 2206     갈 수 있다
        CMPB   <<4,U                    ; 83D8 e144     이 줄에서는 반대쪽 줄이 끊겨 있는가
        BNE    loc_83DE                 ; 83DA 2602
loc_83DC
        COMA                            ; 83DC 43       C = 1: 막힘
        RTS                             ; 83DD 39
loc_83DE
        CLRA                            ; 83DE 4f       C = 0: 갈 수 있다
        RTS                             ; 83DF 39

* ---- check_lane_up: 층에서 위로 갈 수 있는지 본다. C = 1이면 막힘 (U는 check_lane_down과 같다)
check_lane_up
        LDB    <<-$0A,X                 ; 83E0 e616
        CMPB   ,U                       ; 83E2 e1c4     이미 위쪽 줄이면
        BEQ    loc_83DC                 ; 83E4 27f6     막힘
        BRA    loc_83CA                 ; 83E6 20e2     끊긴 범위 검사는 같다

* ---- snap_to_lane: 옆으로 가기 전에 y를 가까운 줄에 맞춘다
* 줄에서 4픽셀 안이면 그 줄의 y로 맞추고 C = 0, 두 줄 사이에 있으면 C = 1을 돌려준다.
snap_to_lane
        LDD    ,U                       ; 83E8 ecc4     A = 위쪽 줄, B = 아래쪽 줄
        SUBA   #$04                     ; 83EA 8004     위쪽 줄의 4픽셀 아래까지 허용
        CMPA   <<-$0A,X                 ; 83EC a116
        BHI    loc_83F6                 ; 83EE 2206     그보다 아래다
        LDA    ,U                       ; 83F0 a6c4     위쪽 줄에 맞춘다
loc_83F2
        CLRB                            ; 83F2 5f       C = 0
        STA    <<-$0A,X                 ; 83F3 a716     줄의 y로 맞춘다
        RTS                             ; 83F5 39
loc_83F6
        ADDB   #$04                     ; 83F6 cb04     아래쪽 줄의 4픽셀 위까지 허용
        CMPB   <<-$0A,X                 ; 83F8 e116
        BCS    loc_8400                 ; 83FA 2504     그보다 위면 두 줄 사이
        LDA    <<1,U                    ; 83FC a641     아래쪽 줄에 맞춘다
        BRA    loc_83F2                 ; 83FE 20f2
loc_8400
        COMB                            ; 8400 53       C = 1: 옆으로 갈 수 없다
        RTS                             ; 8401 39
loc_8402
        LDA    <<-$0C,X                 ; 8402 a614     방 3 위층에서 아래로 갈 때
        CMPA   #$E1                     ; 8404 81e1     오른쪽 끝의 계단 입구(x >= $E1)인가
        BCS    loc_840F                 ; 8406 2507
        LDA    #$E1                     ; 8408 86e1     세로 길에 맞추고
        STA    <<-$0C,X                 ; 840A a714
        INC    <<-$0E,X                 ; 840C 6c12     구간 1로
loc_840E
        RTS                             ; 840E 39
loc_840F
        BSR    check_lane_down          ; 840F 8db3     이 자리에서 아래로 갈 수 있는가
        BCS    loc_840E                 ; 8411 25fb     막혔다

* 아래로 움직이되 아래쪽 줄(+1,U)에서 멈춘다. 여러 층에서 함께 쓴다.
walk_down_to_lane
        BSR    step_down                ; 8413 8d2b     아래로 이동
        LDA    <<-$0A,X                 ; 8415 a616
        CMPA   <<1,U                    ; 8417 a141     아래쪽 줄을
        BCC    loc_841F                 ; 8419 2404     아직 줄 위쪽이면 그대로
        LDA    <<1,U                    ; 841B a641     넘으면 줄에 맞춘다
        STA    <<-$0A,X                 ; 841D a716
loc_841F
        RTS                             ; 841F 39
loc_8420
        BSR    check_lane_up            ; 8420 8dbe     위로 갈 수 있는가
        BCS    loc_840E                 ; 8422 25ea     막혔다

* 위로 움직이되 위쪽 줄(+0,U)에서 멈춘다. 여러 층에서 함께 쓴다.
walk_up_to_lane
        BSR    step_up                  ; 8424 8d0b     위로 이동
        LDA    <<-$0A,X                 ; 8426 a616
        CMPA   ,U                       ; 8428 a1c4     위쪽 줄을
        BLS    loc_8430                 ; 842A 2304     아직 줄 아래쪽이면 그대로
        LDA    ,U                       ; 842C a6c4     넘으면 줄에 맞춘다
        STA    <<-$0A,X                 ; 842E a716
loc_8430
        RTS                             ; 8430 39

* ---- step_up: 똑바로 위로 한 프레임 움직인다 (U 보존)
step_up PSHS   U                        ; 8431 3440
        JSR    velocity_up_only         ; 8433 bd7eab   위쪽 속도
        CLR    <<-2,X                   ; 8436 6f1e     옆으로는 움직이지 않는다
        CLR    <<-1,X                   ; 8438 6f1f
        JSR    move_actor               ; 843A bdaa22   두 스프라이트를 움직인다
        PULS   U                        ; 843D 3540
        RTS                             ; 843F 39

* ---- step_down: 똑바로 아래로 한 프레임 움직인다 (U 보존)
step_down
        PSHS   U                        ; 8440 3440
        JSR    velocity_down_only       ; 8442 bd7ec8   아래쪽 속도
        CLR    <<-2,X                   ; 8445 6f1e     옆으로는 움직이지 않는다
        CLR    <<-1,X                   ; 8447 6f1f
        JSR    move_actor               ; 8449 bdaa22   두 스프라이트를 움직인다
        PULS   U                        ; 844C 3540
        RTS                             ; 844E 39

* ---- r3_stair_top: 방 3 구간 1, 위층과 계단을 잇는 짧은 세로 길 (x $E1, y $9D-$A4)
r3_stair_top
        CMPB   #$01                     ; 844F c101     왼쪽
        BEQ    loc_848B                 ; 8451 2738
        CMPB   #$02                     ; 8453 c102     오른쪽
        BEQ    loc_8460                 ; 8455 2709
        CMPB   #$04                     ; 8457 c104     위
        BEQ    r3_stair_top_up          ; 8459 2714
        CMPB   #$08                     ; 845B c108     아래
        BEQ    loc_847C                 ; 845D 271d
        RTS                             ; 845F 39
loc_8460
        BSR    r3_stair_top_up          ; 8460 8d0d     오른쪽도 위로 가는 것과 같다
        LDA    <<-$0A,X                 ; 8462 a616
        CMPA   #$A2                     ; 8464 81a2     위쪽 끝 가까이 왔으면
        BCS    loc_846E                 ; 8466 2506     아직이면 그대로
        DEC    <<-$0E,X                 ; 8468 6a12     구간 0(위층)으로
        LDA    #$A4                     ; 846A 86a4     위쪽 줄에 맞춘다
        STA    <<-$0A,X                 ; 846C a716
loc_846E
        RTS                             ; 846E 39

* ---- r3_stair_top_up: 위로 움직이되 y $A4를 넘지 않는다
r3_stair_top_up
        BSR    step_up                  ; 846F 8dc0     위로 이동
        LDA    <<-$0A,X                 ; 8471 a616
        CMPA   #$A4                     ; 8473 81a4     한계 안이면 끝
        BLS    loc_847B                 ; 8475 2304
        LDA    #$A4                     ; 8477 86a4     넘으면 $A4로
        STA    <<-$0A,X                 ; 8479 a716
loc_847B
        RTS                             ; 847B 39
loc_847C
        BSR    step_down                ; 847C 8dc2     아래로 이동
        LDA    <<-$0A,X                 ; 847E a616
        CMPA   #$9D                     ; 8480 819d     계단에 닿지 않았으면 끝
        BCC    loc_847B                 ; 8482 24f7
        LDA    #$9D                     ; 8484 869d     계단의 맨 윗단에 맞추고
        STA    <<-$0A,X                 ; 8486 a716
        INC    <<-$0E,X                 ; 8488 6c12     구간 2(계단)로
        RTS                             ; 848A 39
loc_848B
        LDA    <<-$0A,X                 ; 848B a616     왼쪽을 누르면 가까운 쪽 끝으로 나간다
        CMPA   #$A2                     ; 848D 81a2     위쪽 끝 가까이면
        BCS    loc_8497                 ; 848F 2506     아니면 아래쪽 끝을 본다
        DEC    <<-$0E,X                 ; 8491 6a12     구간 0(위층)으로
        LDB    #$A4                     ; 8493 c6a4     위쪽 줄에 맞춘다
        BRA    loc_849F                 ; 8495 2008
loc_8497
        CMPA   #$9F                     ; 8497 819f     계단 가까이면
        BHI    loc_84A1                 ; 8499 2206     가운데쯤이면 그대로 둔다
        INC    <<-$0E,X                 ; 849B 6c12     구간 2(계단)로
        LDB    #$9D                     ; 849D c69d     계단의 맨 윗단에 맞춘다
loc_849F
        STB    <<-$0A,X                 ; 849F e716
loc_84A1
        RTS                             ; 84A1 39

* ---- r3_stairs_upper: 방 3 구간 2, 위쪽 계단. ($E1, $9D)와 층계참 ($B7, $73) 사이의 비스듬한 길
r3_stairs_upper
        CMPB   #$01                     ; 84A2 c101     왼쪽 = 내려가기
        BEQ    loc_84B3                 ; 84A4 270d
        CMPB   #$02                     ; 84A6 c102     오른쪽 = 올라가기
        BEQ    loc_84E4                 ; 84A8 273a
        CMPB   #$04                     ; 84AA c104     위 = 올라가기
        BEQ    loc_84F6                 ; 84AC 2748
        CMPB   #$08                     ; 84AE c108     아래 = 내려가기
        BEQ    loc_84F8                 ; 84B0 2746
        RTS                             ; 84B2 39
loc_84B3
        BSR    move_down_left           ; 84B3 8d10     왼쪽 아래로
        LDA    <<-$0C,X                 ; 84B5 a614
        CMPA   #$B7                     ; 84B7 81b7     층계참에 닿았는가
        BCC    loc_84C4                 ; 84B9 2409     아직 계단 위
        INC    <<-$0E,X                 ; 84BB 6c12     구간 3(층계참)으로
        LDD    #$B773                   ; 84BD ccb773   층계참 오른쪽 끝의 좌표
        STA    <<-$0C,X                 ; 84C0 a714     x = $B7
        STB    <<-$0A,X                 ; 84C2 e716     y = $73
loc_84C4
        RTS                             ; 84C4 39
