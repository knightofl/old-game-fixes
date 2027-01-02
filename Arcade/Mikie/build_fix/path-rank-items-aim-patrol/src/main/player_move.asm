* player_move.asm - $7C4A 부터

* ---- player_update: 주인공의 버튼 2와 밀기 시작을 판정하고 상태별 루틴으로 보낸다
* 상태(+1): 0 걷기, 1/3 자리, 2 특별 연출, 4 버튼 2 동작, 5 문 드나들기, 6 $8929의 넘어짐(?), 7 잠시 멈춤, 8 밀기.
* 계단 방(1, 3)에서는 상태 대신 구간 번호로 움직이는 루틴($8099, $82EC)으로 간다.
player_update
        LDX    #obj0_ix                 ; 7C4A 8e2c10
        LDA    <<2,X                    ; 7C4D a602
        BITA   #$01                     ; 7C4F 8501     앉아 있는 동안에는
        BEQ    loc_7C56                 ; 7C51 2703
        JSR    anim_step                ; 7C53 bd6680   앉은 채로 애니메이션을 진행
loc_7C56
        LDA    <<-$0F,X                 ; 7C56 a611     현재 상태
        CMPA   #$06                     ; 7C58 8106     상태 6이면 입력을 새로 받지 않는다
        BEQ    loc_7CB2                 ; 7C5A 2756
        CMPA   #$04                     ; 7C5C 8104     버튼 2 동작 중이면
        LBEQ   loc_7D14                 ; 7C5E 102700b2 바로 그 동작을 잇는다
        CMPA   #$01                     ; 7C62 8101     자리에 있거나
        BEQ    loc_7CB2                 ; 7C64 274c
        CMPA   #$02                     ; 7C66 8102     특별 연출 중이면 버튼 2를 무시
        BEQ    loc_7CB2                 ; 7C68 2748
        LDA    <pad_old                 ; 7C6A 963a     이번 프레임에 새로 눌린 것만
        COMA                            ; 7C6C 43
        ANDA   <pad                     ; 7C6D 9439     직전에는 떼고 있던 비트만 남긴다
        ANDA   #$20                     ; 7C6F 8420     버튼 2
        BEQ    loc_7C9E                 ; 7C71 272b
        LDA    <stage                   ; 7C73 9671     방 0에서는
        BNE    loc_7C81                 ; 7C75 260a
        JSR    find_student             ; 7C77 bdc6d6   바로 옆에 학생(의자)이 있으면 C = 1, U = 그 객체
        BCC    loc_7C81                 ; 7C7A 2405
        LDA    <$20,U                   ; 7C7C a6c820   ? 그 객체의 +$20이 0이면
        BEQ    loc_7C9E                 ; 7C7F 271d     버튼 2를 무시
loc_7C81
        LDA    <<-3,X                   ; 7C81 a61d     방향이 0-3이 아닌 특수 동작 중에는
        CMPA   #$04                     ; 7C83 8104
        BCC    loc_7C9E                 ; 7C85 2417     새 동작을 시작하지 않는다
        LDA    <<-$0F,X                 ; 7C87 a611
        CMPA   #$07                     ; 7C89 8107     멈춤 상태에서도 마찬가지
        BEQ    loc_7C9E                 ; 7C8B 2711
        STA    name_col                 ; 7C8D b731f7   끝난 뒤 돌아갈 상태를 기억
        LDA    #$04                     ; 7C90 8604     상태 4 = 버튼 2 동작
        STA    <<-$0F,X                 ; 7C92 a711     상태를 바꾼다
        CLR    name_tick                ; 7C94 7f31f8   동작 경과 시간을 처음으로
        LDA    name_col                 ; 7C97 b631f7
        CMPA   #$05                     ; 7C9A 8105     문을 지나던 중이었다면 계단 방 검사를 건너뛴다
        BEQ    loc_7CB2                 ; 7C9C 2714
loc_7C9E
        LDA    <<-$0F,X                 ; 7C9E a611     문을 드나드는 중이 아니면
        CMPA   #$05                     ; 7CA0 8105
        BEQ    loc_7CB2                 ; 7CA2 270e
        LDA    <stage                   ; 7CA4 9671     계단 방인지 본다
        CMPA   #$01                     ; 7CA6 8101
        LBEQ   player_stairs_room1      ; 7CA8 102703ed 방 1은 구간 이동(왼쪽 계단)
        CMPA   #$03                     ; 7CAC 8103
        LBEQ   player_stairs_room3      ; 7CAE 1027063a 방 3은 구간 이동(오른쪽 계단)
loc_7CB2
        LDA    <<-$0F,X                 ; 7CB2 a611
        CMPA   #$08                     ; 7CB4 8108     이미 미는 중이면
        BEQ    loc_7D14                 ; 7CB6 275c     그대로 계속
        LDB    <pad                     ; 7CB8 d639     B = 방향 입력, 상태 루틴에도 이 값을 넘긴다
        ANDB   #$0F                     ; 7CBA c40f
        LDA    <<2,X                    ; 7CBC a602
        BITA   #$01                     ; 7CBE 8501     앉아 있으면
        BNE    loc_7D14                 ; 7CC0 2652     밀기를 시작할 수 없다
        BITB   #$01                     ; 7CC2 c501     왼쪽
        BNE    loc_7CCF                 ; 7CC4 2609     왼쪽 처리로
        BITB   #$02                     ; 7CC6 c502     오른쪽
        BNE    loc_7CCC                 ; 7CC8 2602     오른쪽 처리로
        BRA    loc_7D14                 ; 7CCA 2048     좌우 입력이 없으면 상태 루틴으로
loc_7CCC
        CLRA                            ; 7CCC 4f       방향 0 = 오른쪽
        BRA    loc_7CD1                 ; 7CCD 2002
loc_7CCF
        LDA    #$02                     ; 7CCF 8602     방향 2 = 왼쪽
loc_7CD1
        STA    push_dir                 ; 7CD1 b731f2   밀려는 방향
        LDA    <stage                   ; 7CD4 9671     현재 방
        BNE    loc_7D14                 ; 7CD6 263c     밀기는 방 0에서만
        LDA    <pad_old                 ; 7CD8 963a     방향을 이번 프레임에 새로 눌렀을 때만
        COMA                            ; 7CDA 43
        ANDA   <pad                     ; 7CDB 9439     새로 눌린 비트
        ANDA   #$0F                     ; 7CDD 840f
        BEQ    loc_7D14                 ; 7CDF 2733     누르고만 있으면 밀지 않는다
        PSHS   X,B                      ; 7CE1 3414     이동 입력과 X를 지킨다
        JSR    find_student             ; 7CE3 bdc6d6   바로 옆에 학생이 있는지
        PULS   B,X                      ; 7CE6 3514     되찾기
        BCC    loc_7D14                 ; 7CE8 242a     없으면 보통 이동
        LDA    <<4,U                    ; 7CEA a644     학생의 x
        CMPA   <<-$0C,X                 ; 7CEC a114
        BCS    loc_7CF7                 ; 7CEE 2507     학생이 왼쪽에 있으면 loc_7CF7
        LDA    push_dir                 ; 7CF0 b631f2   학생이 오른쪽에 있을 때
        BEQ    loc_7CFE                 ; 7CF3 2709     오른쪽을 눌렀으면 민다
        BRA    loc_7D14                 ; 7CF5 201d     반대쪽을 눌렀으면 보통 이동
loc_7CF7
        LDA    push_dir                 ; 7CF7 b631f2   학생이 왼쪽에 있을 때
        CMPA   #$02                     ; 7CFA 8102     왼쪽을 눌러야 민다
        BNE    loc_7D14                 ; 7CFC 2616
loc_7CFE
        LDA    #$08                     ; 7CFE 8608     상태 8 = 밀기
        CMPA   <<-$0F,X                 ; 7D00 a111     이미 미는 중이 아닐 때만 시작
        BEQ    loc_7D14                 ; 7D02 2710
        STA    <<-$0F,X                 ; 7D04 a711     상태를 바꾼다
        LDA    push_dir                 ; 7D06 b631f2
        STA    <<-3,X                   ; 7D09 a71d     학생 쪽을 본다
        PSHS   B                        ; 7D0B 3404
        JSR    set_dir_velocity         ; 7D0D bd7de9   방향에 맞는 속도
        PULS   B                        ; 7D10 3504
        CLR    <<9,X                    ; 7D12 6f09     +$19 = 밀기 경과 시간을 0으로
loc_7D14
        LDA    <<-$0F,X                 ; 7D14 a611     X = 주인공+$10, B = 방향 입력으로
        LDU    #player_state_tbl        ; 7D16 ced9a9   상태별 루틴 표
        LSLA                            ; 7D19 48       2바이트 포인터 색인
        JMP    [A,U]                    ; 7D1A 6ed6     상태 루틴 실행

* ---- player_seated: 상태 1, 3. 자리 앞에 있을 때: 아래 = 앉기, 위 = 일어서기, 좌우 = 자리에서 벗어나기
* 의자 그림은 obj14다. 앉으면 끄고(앉은 모습의 그림으로 대신), 일어서면 다시 켠다.
player_seated
        BITB   #$08                     ; 7D1C c508     아래: 앉는다
        LBNE   seat_down                ; 7D1E 102602c6
        BITB   #$04                     ; 7D22 c504     위: 일어선다
        LBNE   stand_up                 ; 7D24 102602f6
        LDA    <<2,X                    ; 7D28 a602     앉아 있으면
        BITA   #$01                     ; 7D2A 8501
        BNE    loc_7D4C                 ; 7D2C 261e     좌우 입력은 듣지 않는다
        BITB   #$01                     ; 7D2E c501
        LBNE   leave_seat_left          ; 7D30 10260311 왼쪽으로 벗어나기
        BITB   #$02                     ; 7D34 c502
        LBNE   leave_seat_right         ; 7D36 10260326 오른쪽으로 벗어나기
        BRA    loc_7D4C                 ; 7D3A 2010     아무 입력도 없으면 그대로

* ---- move_by_pad: 방향 입력 B대로 객체 X를 한 프레임 움직인다 (상태 0, 추격자도 함께 쓴다)
* 우선순위는 왼쪽, 오른쪽, 위, 아래. 방향이 바뀐 프레임에는 애니메이션과 속도를 다시 정한 뒤 움직인다.
* 방향 번호는 0 오른쪽, 1 아래, 2 왼쪽, 3 위. y는 클수록 화면 위쪽이다.
move_by_pad
        BITB   #$01                     ; 7D3C c501     왼쪽
        BNE    loc_7D55                 ; 7D3E 2615
        BITB   #$02                     ; 7D40 c502     오른쪽
        BNE    loc_7D4D                 ; 7D42 2609
        BITB   #$04                     ; 7D44 c504     위
        BNE    loc_7D59                 ; 7D46 2611
        BITB   #$08                     ; 7D48 c508     아래
        BNE    loc_7D51                 ; 7D4A 2605
loc_7D4C
        RTS                             ; 7D4C 39
loc_7D4D
        LDB    #$00                     ; 7D4D c600     오른쪽
        BRA    loc_7D5B                 ; 7D4F 200a
loc_7D51
        LDB    #$01                     ; 7D51 c601     아래
        BRA    loc_7D5B                 ; 7D53 2006
loc_7D55
        LDB    #$02                     ; 7D55 c602     왼쪽
        BRA    loc_7D5B                 ; 7D57 2002
loc_7D59
        LDB    #$03                     ; 7D59 c603     위
loc_7D5B
        CMPB   <<-3,X                   ; 7D5B e11d     방향이 그대로면
        BEQ    walk_step                ; 7D5D 271e     속도를 다시 계산하지 않고 움직인다
        STB    <<-3,X                   ; 7D5F e71d     새 방향
        CMPX   #$2C10                   ; 7D61 8c2c10   주인공인지 비교하지만
        BNE    loc_7D66                 ; 7D64 2600     바로 다음 명령으로 가므로 아무 효과가 없다 (지워진 코드의 흔적)
loc_7D66
        BSR    set_walk_anim            ; 7D66 8d03     새 방향의 애니메이션
        LBRA   start_walk               ; 7D68 160059   속도를 정하고 움직인다

* ---- set_walk_anim: 캐릭터 종류(+$27의 비트 5-7)에 맞는 걷기 애니메이션을 시작한다 (B = 방향)
set_walk_anim
        LDU    #walk_anim_tbl           ; 7D6B ced9bb   종류별 애니메이션 표의 목록
        LDA    <$17,X                   ; 7D6E a68817   비트 5-7을
        LSRA                            ; 7D71 44       아래로 내려 종류 번호로
        LSRA                            ; 7D72 44
        LSRA                            ; 7D73 44
        LSRA                            ; 7D74 44       다섯 자리를 내린다
        LSRA                            ; 7D75 44
        LSLA                            ; 7D76 48       2바이트 포인터 색인
        LDU    A,U                      ; 7D77 eec6     이 캐릭터의 방향별 표
        JSR    anim_set                 ; 7D79 bd6679   방향 B의 애니메이션 시작
        RTS                             ; 7D7C 39

* 속도만큼 움직이고 부딪힌 것을 처리한다.
walk_step
        LDD    <<-$0C,X                 ; 7D7D ec14     새 x (8.8 고정 소수점)
        ADDD   <<-2,X                   ; 7D7F e31e
        CMPA   <<-$0C,X                 ; 7D81 a114     x가 1픽셀이라도 바뀌었으면
        BEQ    loc_7D8F                 ; 7D83 270a
        PSHS   B,A                      ; 7D85 3406
        LDA    #$02                     ; 7D87 8602     +$12의 비트 1에 표시 (위아래 이동에서 막혔을 때 x를 되돌리는 데 쓴다)
        ORA    <<2,X                    ; 7D89 aa02
        STA    <<2,X                    ; 7D8B a702
        PULS   A,B                      ; 7D8D 3506     새 x를 되찾는다
loc_7D8F
        STD    <<-$0C,X                 ; 7D8F ed14     두 스프라이트의 x는 같다
        STD    <$1C,X                   ; 7D91 ed881c
        LDD    <<-$0A,X                 ; 7D94 ec16     새 y
        ADDD   ,X                       ; 7D96 e384
        STD    <<-$0A,X                 ; 7D98 ed16
        ADDD   #$1000                   ; 7D9A c31000   둘째 스프라이트는 16픽셀 위
        STD    <$1E,X                   ; 7D9D ed881e
        JSR    anim_step                ; 7DA0 bd6680   걷는 그림 진행
        CMPX   #$2C10                   ; 7DA3 8c2c10   여기도 결과를 쓰지 않는 비교
        BNE    loc_7DA8                 ; 7DA6 2600
loc_7DA8
        JSR    check_furniture          ; 7DA8 bd99c7   가구와 자리 검사: C = 1 막힘, A = 닿은 자리 번호, U = 자리 기록
        BCS    loc_7DBA                 ; 7DAB 250d     막혔으면 이동을 되돌린다
        CMPA   #$00                     ; 7DAD 8100     자리에 닿지 않았으면
        BEQ    loc_7DBE                 ; 7DAF 270d     벽 검사만
        STU    <<4,X                    ; 7DB1 ef04     +$14 = 자리의 구역 기록
        JSR    place_at_seat            ; 7DB3 bd8632   의자를 그 자리로 옮기고 켠다
        LDA    #$01                     ; 7DB6 8601     상태 1 = 자리 앞
        STA    <<-$0F,X                 ; 7DB8 a711
loc_7DBA
        LDA    #$08                     ; 7DBA 8608     표의 뒤쪽 네 항목 = 가구에 막힘
        BRA    loc_7DC0                 ; 7DBC 2002
loc_7DBE
        LDA    #$00                     ; 7DBE 8600     표의 앞쪽 네 항목 = 벽 한계 검사
loc_7DC0
        JSR    resolve_block            ; 7DC0 bd7f19   방향별로 처리
        RTS                             ; 7DC3 39

* 계단 방에서는 위아래 속도를 0으로 둔다. 거기서는 구간 루틴이 위아래 이동을 맡는다.
start_walk
        LDB    <<-3,X                   ; 7DC4 e61d     B = 방향
        LDA    <stage                   ; 7DC6 9671
        CMPA   #$01                     ; 7DC8 8101     방 1과
        BEQ    loc_7DD2                 ; 7DCA 2706
        CMPA   #$03                     ; 7DCC 8103     방 3이면
        BEQ    loc_7DD2                 ; 7DCE 2702
        BRA    loc_7DE3                 ; 7DD0 2011     그 밖의 방
loc_7DD2
        CMPB   #$01                     ; 7DD2 c101     아래쪽이나
        BEQ    loc_7DDA                 ; 7DD4 2704
        CMPB   #$03                     ; 7DD6 c103     위쪽 방향일 때
        BNE    loc_7DE3                 ; 7DD8 2609
loc_7DDA
        LDD    #$0000                   ; 7DDA cc0000   멈춘다
        STD    ,X                       ; 7DDD ed84
        STD    <<-2,X                   ; 7DDF ed1e     두 축 모두 0
        BRA    loc_7DE6                 ; 7DE1 2003
loc_7DE3
        JSR    set_dir_velocity         ; 7DE3 bd7de9   그 밖에는 방향대로 속도를 정한다
loc_7DE6
        JMP    walk_step                ; 7DE6 7e7d7d   움직임은 공통 처리

* ---- set_dir_velocity: 방향(+$D)과 속도 번호에 맞춰 x속도(+$E)와 y속도(+$10)를 정한다
set_dir_velocity
        LDU    #dir_velocity_tbl        ; 7DE9 ced9c7   방향별 루틴 표
        LDB    <<-3,X                   ; 7DEC e61d     방향 0-3
        LSLB                            ; 7DEE 58       2바이트 포인터 색인
        JMP    [B,U]                    ; 7DEF 6ed5

* ---- scale_dx: x속도에 속도 번호의 배율을 곱한 값을 D로 돌려준다 (저장하지 않음)
* 배율 표의 한 항목은 (n1, n2)다. 변화량 = v/2^n1, n2가 0이 아니면 여기에 v/2^(n1+n2)를 더한다.
* 속도 번호 0-4는 v에서 빼고(느림), 5는 그대로, 6-15는 더한다(빠름).
scale_dx
        LDU    #speed_ratio_tbl         ; 7DF1 ced9cf   배율 표
        LDA    <$17,X                   ; 7DF4 a68817   +$27의 하위 4비트 = 속도 번호
        ANDA   #$0F                     ; 7DF7 840f
        LSLA                            ; 7DF9 48
        CMPA   #$0A                     ; 7DFA 810a     번호 5까지는
        BHI    loc_7E02                 ; 7DFC 2204
        CLR    <tmp_54                  ; 7DFE 0f54     빼는 쪽
        BRA    loc_7E06                 ; 7E00 2004
loc_7E02
        LDB    #$80                     ; 7E02 c680     6부터는 더하는 쪽
        STB    <tmp_54                  ; 7E04 d754
loc_7E06
        LEAU   A,U                      ; 7E06 33c6     이 번호의 (n1, n2)
        LDD    ,U                       ; 7E08 ecc4     A = n1, B = n2
        TSTA                            ; 7E0A 4d       n1이 0이면 (번호 5)
        BNE    loc_7E10                 ; 7E0B 2603
        LDD    <<-2,X                   ; 7E0D ec1e     원래 속도 그대로
        RTS                             ; 7E0F 39
loc_7E10
        STD    <tmp_50                  ; 7E10 dd50     tmp_50 = n1, tmp_51 = n2
        LDD    <<-2,X                   ; 7E12 ec1e     원래 x속도
loc_7E14
        ASRA                            ; 7E14 47       부호를 지키며 반으로
        RORB                            ; 7E15 56
        DEC    <tmp_50                  ; 7E16 0a50     n1번 되풀이
        BNE    loc_7E14                 ; 7E18 26fa
        STD    <tmp_52                  ; 7E1A dd52     v/2^n1
        TST    <tmp_51                  ; 7E1C 0d51     둘째 항이 있는가
        BEQ    loc_7E2A                 ; 7E1E 270a
loc_7E20
        ASRA                            ; 7E20 47       다시 n2번 반으로
        RORB                            ; 7E21 56
        DEC    <tmp_51                  ; 7E22 0a51     n2번 되풀이
        BNE    loc_7E20                 ; 7E24 26fa
        ADDD   <tmp_52                  ; 7E26 d352     두 항을 더한 것이 변화량
        STD    <tmp_52                  ; 7E28 dd52
loc_7E2A
        LDA    <tmp_54                  ; 7E2A 9654     빼기인가 더하기인가
        BMI    loc_7E33                 ; 7E2C 2b05
        LDD    <<-2,X                   ; 7E2E ec1e     느린 쪽: v - 변화량
        SUBD   <tmp_52                  ; 7E30 9352
        RTS                             ; 7E32 39
loc_7E33
        LDD    <<-2,X                   ; 7E33 ec1e     빠른 쪽: v + 변화량
        ADDD   <tmp_52                  ; 7E35 d352
        RTS                             ; 7E37 39

* ---- scale_dy: scale_dx와 같은 계산을 y속도에 한다. 결과는 D
scale_dy
        LDU    #speed_ratio_tbl         ; 7E38 ced9cf   배율 표
        LDA    <$17,X                   ; 7E3B a68817   속도 번호
        ANDA   #$0F                     ; 7E3E 840f
        LSLA                            ; 7E40 48
        CMPA   #$0A                     ; 7E41 810a     번호 5까지는
        BHI    loc_7E49                 ; 7E43 2204
        CLR    <tmp_54                  ; 7E45 0f54     빼는 쪽
        BRA    loc_7E4D                 ; 7E47 2004
loc_7E49
        LDB    #$80                     ; 7E49 c680     6부터는 더하는 쪽
        STB    <tmp_54                  ; 7E4B d754
loc_7E4D
        LEAU   A,U                      ; 7E4D 33c6     이 번호의 (n1, n2)
        LDD    ,U                       ; 7E4F ecc4     A = n1, B = n2
        TSTA                            ; 7E51 4d       n1이 0이면
        BNE    loc_7E57                 ; 7E52 2603
        LDD    ,X                       ; 7E54 ec84     원래 속도 그대로
        RTS                             ; 7E56 39
loc_7E57
        STD    <tmp_50                  ; 7E57 dd50     tmp_50 = n1, tmp_51 = n2
        LDD    ,X                       ; 7E59 ec84
loc_7E5B
        ASRA                            ; 7E5B 47       부호를 지키며 반으로
        RORB                            ; 7E5C 56
        DEC    <tmp_50                  ; 7E5D 0a50     n1번 되풀이
        BNE    loc_7E5B                 ; 7E5F 26fa
        STD    <tmp_52                  ; 7E61 dd52     v/2^n1
        TST    <tmp_51                  ; 7E63 0d51     둘째 항이 있는가
        BEQ    loc_7E71                 ; 7E65 270a
loc_7E67
        ASRA                            ; 7E67 47       다시 n2번 반으로
        RORB                            ; 7E68 56
        DEC    <tmp_51                  ; 7E69 0a51     n2번 되풀이
        BNE    loc_7E67                 ; 7E6B 26fa
        ADDD   <tmp_52                  ; 7E6D d352     두 항을 더한 것이 변화량
        STD    <tmp_52                  ; 7E6F dd52
loc_7E71
        LDA    <tmp_54                  ; 7E71 9654     빼기인가 더하기인가
        BMI    loc_7E7A                 ; 7E73 2b05
        LDD    ,X                       ; 7E75 ec84     느린 쪽: v - 변화량
        SUBD   <tmp_52                  ; 7E77 9352
        RTS                             ; 7E79 39
loc_7E7A
        LDD    ,X                       ; 7E7A ec84     빠른 쪽: v + 변화량
        ADDD   <tmp_52                  ; 7E7C d352
        RTS                             ; 7E7E 39

* ---- velocity_right: 오른쪽. x속도 = 1픽셀 x 배율, y속도 = 0
velocity_right
        LDD    #$0100                   ; 7E7F cc0100   프레임당 1.0픽셀
        STD    <<-2,X                   ; 7E82 ed1e     배율을 읽을 자리에 먼저 넣는다
        JSR    scale_dx                 ; 7E84 bd7df1   속도 번호의 배율
        STD    <<-2,X                   ; 7E87 ed1e     배율을 곱한 속도
        CLR    ,X                       ; 7E89 6f84     위아래로는 움직이지 않는다
        CLR    <<1,X                    ; 7E8B 6f01
        RTS                             ; 7E8D 39

* ---- velocity_left: 왼쪽. 오른쪽 속도의 부호를 바꾼다
velocity_left
        BSR    velocity_right           ; 7E8E 8def     오른쪽 속도를 구해서
        COMA                            ; 7E90 43       2의 보수로 뒤집는다
        COMB                            ; 7E91 53
        ADDD   #$0001                   ; 7E92 c30001
        STD    <<-2,X                   ; 7E95 ed1e     왼쪽은 음수
        RTS                             ; 7E97 39

* ---- velocity_up: 위쪽. 원근에 맞춰 화면 가운데(x = $80)로 조금씩 모이며 올라간다
velocity_up
        BSR    perspective_slope        ; 7E98 8d38     가운데에서 벗어난 기울기(소수 8비트)
        CLRA                            ; 7E9A 4f       정수부는 버린다
        STD    <<-2,X                   ; 7E9B ed1e     x속도에 기울기
        JSR    scale_dx                 ; 7E9D bd7df1   x속도에도 같은 배율
        TST    <<-$0C,X                 ; 7EA0 6d14     x < $80이면 오른쪽(가운데)으로
        BPL    loc_7EA9                 ; 7EA2 2a05
        COMA                            ; 7EA4 43       오른쪽 절반에서는 왼쪽으로
        COMB                            ; 7EA5 53
        ADDD   #$0001                   ; 7EA6 c30001
loc_7EA9
        STD    <<-2,X                   ; 7EA9 ed1e     이어서 y속도

* ---- velocity_up_only: y속도만 위로 1픽셀 x 배율
velocity_up_only
        LDD    #$0100                   ; 7EAB cc0100   프레임당 1.0픽셀
        STD    ,X                       ; 7EAE ed84     배율을 읽을 자리에 먼저 넣는다
        BSR    scale_dy                 ; 7EB0 8d86     속도 번호의 배율
        STD    ,X                       ; 7EB2 ed84     y속도 저장
        RTS                             ; 7EB4 39

* ---- velocity_down: 아래쪽. 원근에 맞춰 화면 가운데에서 바깥으로 벌어지며 내려간다
velocity_down
        BSR    perspective_slope        ; 7EB5 8d1b     가운데에서 벗어난 기울기
        CLRA                            ; 7EB7 4f       정수부는 버린다
        STD    <<-2,X                   ; 7EB8 ed1e     x속도에 기울기
        JSR    scale_dx                 ; 7EBA bd7df1   배율 적용
        TST    <<-$0C,X                 ; 7EBD 6d14     x >= $80이면 오른쪽(바깥)으로
        BMI    loc_7EC6                 ; 7EBF 2b05
        COMA                            ; 7EC1 43       왼쪽 절반에서는 왼쪽으로
        COMB                            ; 7EC2 53
        ADDD   #$0001                   ; 7EC3 c30001
loc_7EC6
        STD    <<-2,X                   ; 7EC6 ed1e     이어서 y속도

* ---- velocity_down_only: y속도만 아래로 1픽셀 x 배율
velocity_down_only
        BSR    velocity_up_only         ; 7EC8 8de1     위쪽 속도를 구해서
        COMA                            ; 7ECA 43       부호를 뒤집는다
        COMB                            ; 7ECB 53
        ADDD   #$0001                   ; 7ECC c30001
        STD    ,X                       ; 7ECF ed84     아래쪽은 음수
        RTS                             ; 7ED1 39

* ---- perspective_slope: 원근 기울기 |x - $80| / ($248 - y)를 소수 8비트로 구한다
* 소실점은 화면 밖 위쪽(x = $80, y = $248)이다. 나눗셈은 시프트와 빼기로 한 비트씩 한다. 결과는 D(tmp_53, tmp_54).
perspective_slope
        LDA    <<-$0C,X                 ; 7ED2 a614     가운데에서의 거리
        SUBA   #$80                     ; 7ED4 8080
        BPL    loc_7ED9                 ; 7ED6 2a01     왼쪽이면
        NEGA                            ; 7ED8 40       절댓값으로
loc_7ED9
        CLRB                            ; 7ED9 5f       거리 x 256이 나뉘는 수
        TFR    D,U                      ; 7EDA 1f03     잠시 U에 둔다
        LDB    <<-$0A,X                 ; 7EDC e616     객체의 y
        STB    <tmp_51                  ; 7EDE d751
        CLR    <tmp_50                  ; 7EE0 0f50
        LDD    #$0248                   ; 7EE2 cc0248   소실점의 높이
        SUBD   <tmp_50                  ; 7EE5 9350     소실점까지 남은 높이가 나누는 수
        CMPD   #$0000                   ; 7EE7 10830000
        BEQ    loc_7F18                 ; 7EEB 272b     0이면 나누지 않는다 (y는 최대 $FF라서 실제로는 0이 되지 않는다)
        CLR    <tmp_52                  ; 7EED 0f52     자릿수
        CLR    <tmp_53                  ; 7EEF 0f53     몫의 윗자리
loc_7EF1
        INC    <tmp_52                  ; 7EF1 0c52     나누는 수를 왼쪽 끝까지 밀며
        LSLB                            ; 7EF3 58
        ROLA                            ; 7EF4 49
        BCC    loc_7EF1                 ; 7EF5 24fa     자릿수를 센다
        RORA                            ; 7EF7 46       넘친 한 비트를 되돌린다
        RORB                            ; 7EF8 56
        STD    <tmp_50                  ; 7EF9 dd50     맞춰진 나누는 수
        TFR    U,D                      ; 7EFB 1f30     나뉘는 수
        CLR    <tmp_54                  ; 7EFD 0f54     몫의 아랫자리
loc_7EFF
        LSL    <tmp_54                  ; 7EFF 0854     몫을 한 자리 올리고
        ROL    <tmp_53                  ; 7F01 0953
        CMPD   <tmp_50                  ; 7F03 109350   뺄 수 있으면
        BCS    loc_7F0C                 ; 7F06 2504     뺄 수 없으면 몫의 비트는 0
        SUBD   <tmp_50                  ; 7F08 9350     빼고
        INC    <tmp_54                  ; 7F0A 0c54     몫의 비트를 1로
loc_7F0C
        DEC    <tmp_52                  ; 7F0C 0a52     자릿수만큼 했으면 끝
        BEQ    loc_7F16                 ; 7F0E 2706
        LSR    <tmp_50                  ; 7F10 0450     나누는 수를 한 자리 내린다
        ROR    <tmp_51                  ; 7F12 0651
        BRA    loc_7EFF                 ; 7F14 20e9     다음 자리
loc_7F16
        LDD    <tmp_53                  ; 7F16 dc53     D = 몫
loc_7F18
        RTS                             ; 7F18 39

* ---- resolve_block: 방향별로 벽 한계를 검사하거나(A = 0) 이동을 되돌린다(A = 8)
resolve_block
        LDB    <<-3,X                   ; 7F19 e61d     방향
        LSLB                            ; 7F1B 58       2바이트 포인터 색인
        STA    <tmp_54                  ; 7F1C 9754     A = 0 또는 8을
        ADDB   <tmp_54                  ; 7F1E db54     색인에 더해 표의 앞뒤 절반을 고른다
        LDU    #block_tbl               ; 7F20 ced9ef
        JMP    [B,U]                    ; 7F23 6ed5     방향별 루틴으로

* ---- limit_right: 오른쪽 벽을 넘으면 x 이동을 되돌린다. 오른쪽 벽은 왼쪽 벽 표를 좌우로 뒤집어 쓴다
limit_right
        LDA    <<-$0C,X                 ; 7F25 a614
        CMPA   #$B8                     ; 7F27 81b8     x가 $B8 이하면 벽까지 갈 수 없다
        BLS    loc_7F3F                 ; 7F29 2314
        BSR    room_wall_index          ; 7F2B 8d13     U = 벽 표, B = y / 8
        LDB    B,U                      ; 7F2D e6c5     이 높이의 왼쪽 벽 x
        NEGB                            ; 7F2F 50       부호를 바꾸면 오른쪽 벽 x
        STB    <tmp_50                  ; 7F30 d750
        CMPA   <tmp_50                  ; 7F32 9150     벽을 넘지 않았으면
        BCS    loc_7F3F                 ; 7F34 2509     그대로 둔다

* ---- undo_right: 이번 프레임의 x 이동을 되돌린다
undo_right
        LDD    <<-$0C,X                 ; 7F36 ec14     움직이기 전의 x로
        SUBD   <<-2,X                   ; 7F38 a31e     이번 프레임의 이동량을 뺀다
        STD    <<-$0C,X                 ; 7F3A ed14
        STA    <$1C,X                   ; 7F3C a7881c   둘째 스프라이트도 같은 x
loc_7F3F
        RTS                             ; 7F3F 39

* ---- room_wall_index: U = 이 방의 왼쪽 벽 표, B = 객체의 y / 8 (A는 바꾸지 않음)
room_wall_index
        LDU    #left_wall_x             ; 7F40 ced9ff   보통 방의 벽
        LDB    <stage                   ; 7F43 d671
        CMPB   #$06                     ; 7F45 c106     방 6만
        BNE    loc_7F4C                 ; 7F47 2603
        LDU    #left_wall_x_room6       ; 7F49 ceda16   벽이 더 안쪽에 있다
loc_7F4C
        LDB    <<-$0A,X                 ; 7F4C e616     벽은 높이에 따라 비스듬하므로
        ANDB   #$F8                     ; 7F4E c4f8     8픽셀 단위로 찾는다
        LSRB                            ; 7F50 54
        LSRB                            ; 7F51 54
        LSRB                            ; 7F52 54
        RTS                             ; 7F53 39

* ---- limit_down: 화면 맨 아래(y = 0)를 넘지 못하게 한다
limit_down
        LDA    <<-$0A,X                 ; 7F54 a616     y가 0이면
        BNE    loc_7F5D                 ; 7F56 2605
        INC    <<-$0A,X                 ; 7F58 6c16     1로 올린다
        INCA                            ; 7F5A 4c
        BRA    loc_7F67                 ; 7F5B 200a
loc_7F5D
        CMPA   #$F0                     ; 7F5D 81f0     $F0 이상이면 0 아래로 넘어간 것
        BCS    loc_7F70                 ; 7F5F 250f     정상 범위
        LDD    <<-$0A,X                 ; 7F61 ec16     이번 이동을 되돌린다
        SUBD   ,X                       ; 7F63 a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7F65 ed16
loc_7F67
        ADDA   #$10                     ; 7F67 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7F69 a7881e
        CLR    <<-2,X                   ; 7F6C 6f1e     옆으로 벌어지는 속도도 없앤다
        CLR    <<-1,X                   ; 7F6E 6f1f
loc_7F70
        RTS                             ; 7F70 39

* ---- undo_down: 아래로 가다 가구에 막혔을 때 이동을 되돌린다
undo_down
        LDA    <<2,X                    ; 7F71 a602     이동 표시
        BITA   #$02                     ; 7F73 8502     이번에 x가 1픽셀 이상 바뀌었으면
        BEQ    loc_7F86                 ; 7F75 270f
        LDD    <<-$0C,X                 ; 7F77 ec14     x도 되돌리고
        SUBD   <<-2,X                   ; 7F79 a31e
        STD    <<-$0C,X                 ; 7F7B ed14
        STA    <$1C,X                   ; 7F7D a7881c
        LDA    <<2,X                    ; 7F80 a602     표시를
        ANDA   #$FD                     ; 7F82 84fd     지운다
        STA    <<2,X                    ; 7F84 a702
loc_7F86
        LDD    <<-$0A,X                 ; 7F86 ec16     y를 되돌린다
        SUBD   ,X                       ; 7F88 a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7F8A ed16
        ADDA   #$10                     ; 7F8C 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7F8E a7881e
        RTS                             ; 7F91 39

* ---- limit_up: 위쪽 벽(y = $AD, 방 6은 $90)을 넘지 못하게 한다
limit_up
        LDA    #$AD                     ; 7F92 86ad     보통 방의 위쪽 한계
        LDB    <stage                   ; 7F94 d671
        CMPB   #$06                     ; 7F96 c106     방 6은
        BNE    loc_7F9C                 ; 7F98 2602
        LDA    #$90                     ; 7F9A 8690     한계가 더 아래에 있다
loc_7F9C
        CMPA   <<-$0A,X                 ; 7F9C a116     한계보다 아래면
        BHI    loc_7FAF                 ; 7F9E 220f     그대로 둔다
        LDD    <<-$0A,X                 ; 7FA0 ec16     y 이동을 되돌린다
        SUBD   ,X                       ; 7FA2 a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7FA4 ed16
        ADDA   #$10                     ; 7FA6 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7FA8 a7881e
        CLR    <<-2,X                   ; 7FAB 6f1e     가운데로 모이는 속도도 없앤다
        CLR    <<-1,X                   ; 7FAD 6f1f
loc_7FAF
        RTS                             ; 7FAF 39

* ---- undo_up: 위로 가다 가구에 막혔을 때 이동을 되돌린다 (undo_down과 내용이 같다)
undo_up LDA    <<2,X                    ; 7FB0 a602     이동 표시
        BITA   #$02                     ; 7FB2 8502     이번에 x가 1픽셀 이상 바뀌었으면
        BEQ    loc_7FC5                 ; 7FB4 270f
        LDD    <<-$0C,X                 ; 7FB6 ec14     x도 되돌리고
        SUBD   <<-2,X                   ; 7FB8 a31e
        STD    <<-$0C,X                 ; 7FBA ed14
        STA    <$1C,X                   ; 7FBC a7881c
        LDA    <<2,X                    ; 7FBF a602     표시를
        ANDA   #$FD                     ; 7FC1 84fd     지운다
        STA    <<2,X                    ; 7FC3 a702
loc_7FC5
        LDD    <<-$0A,X                 ; 7FC5 ec16     y를 되돌린다
        SUBD   ,X                       ; 7FC7 a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7FC9 ed16
        ADDA   #$10                     ; 7FCB 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7FCD a7881e
        RTS                             ; 7FD0 39

* ---- limit_left: 왼쪽 벽을 넘으면 x 이동을 되돌린다
limit_left
        LDA    <<-$0C,X                 ; 7FD1 a614
        CMPA   #$48                     ; 7FD3 8148     x가 $48 이상이면 벽까지 갈 수 없다
        BCC    loc_7FE7                 ; 7FD5 2410
        LBSR   room_wall_index          ; 7FD7 17ff66   U = 벽 표, B = y / 8
        CMPA   B,U                      ; 7FDA a1c5     벽보다 오른쪽이면
        BHI    loc_7FE7                 ; 7FDC 2209     그대로 둔다

* ---- undo_left: 이번 프레임의 x 이동을 되돌린다 (undo_right와 내용이 같다)
undo_left
        LDD    <<-$0C,X                 ; 7FDE ec14     움직이기 전의 x로
        SUBD   <<-2,X                   ; 7FE0 a31e     이번 프레임의 이동량을 뺀다
        STD    <<-$0C,X                 ; 7FE2 ed14
        STA    <$1C,X                   ; 7FE4 a7881c   둘째 스프라이트도 같은 x
loc_7FE7
        RTS                             ; 7FE7 39

* 자리 앞에서 아래를 눌렀을 때: 의자에 앉는다.
seat_down
        CLR    obj14_on                 ; 7FE8 7f2f10   따로 그리던 의자를 끈다
        LDB    #$01                     ; 7FEB c601     아래쪽을 향한 것이 앉은 방향
        CMPB   <<-3,X                   ; 7FED e11d
        BEQ    loc_801D                 ; 7FEF 272c     이미 앉아 있으면 끝
        STB    <<-3,X                   ; 7FF1 e71d
        LDU    #anim_player_sit         ; 7FF3 cedd79   앉은 모습의 애니메이션 표, 1번
        JSR    anim_set                 ; 7FF6 bd6679   애니메이션 시작
        LDA    <<-$0A,X                 ; 7FF9 a616     일어설 때 돌아갈 y를
        STA    <<$0D,X                  ; 7FFB a70d     +$1D에 기억
        LDA    obj14_x                  ; 7FFD b62f14   의자의 자리에 맞춰 앉는다
        STA    <<-$0C,X                 ; 8000 a714     두 스프라이트의 x
        STA    <$1C,X                   ; 8002 a7881c
        LDA    obj14_y                  ; 8005 b62f16   의자의 y에 맞춘다
        STA    <<-$0A,X                 ; 8008 a716     의자의 y
        ADDA   #$10                     ; 800A 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 800C a7881e
        LDA    #$01                     ; 800F 8601     +$12의 비트 0 = 앉음
        ORA    <<2,X                    ; 8011 aa02
        BITA   #$10                     ; 8013 8510     ? 비트 4가 켜져 있으면
        BEQ    loc_801B                 ; 8015 2704
        ANDA   #$EF                     ; 8017 84ef     끈다
        STA    <<2,X                    ; 8019 a702
loc_801B
        STA    <<2,X                    ; 801B a702
loc_801D
        RTS                             ; 801D 39

* 자리 앞에서 위를 눌렀을 때: 일어선다.
stand_up
        LDA    #$01                     ; 801E 8601     빈 의자를
        STA    obj14_on                 ; 8020 b72f10   다시 그린다
        LDB    #$03                     ; 8023 c603     위쪽을 본다
        CMPB   <<-3,X                   ; 8025 e11d
        BEQ    loc_8044                 ; 8027 271b     이미 위를 보고 있으면 끝
        STB    <<-3,X                   ; 8029 e71d
        LDU    #anim_player             ; 802B cedd71   걷는 모습으로
        JSR    anim_set                 ; 802E bd6679   애니메이션 시작
        LDA    <<2,X                    ; 8031 a602
        BITA   #$01                     ; 8033 8501     앉아 있던 것이 아니면
        BEQ    loc_8044                 ; 8035 270d     방향만 바꾼다
        ANDA   #$FE                     ; 8037 84fe     앉음 표시를 지운다
        STA    <<2,X                    ; 8039 a702
        LDA    <<$0D,X                  ; 803B a60d     앉기 전의 y로 돌아간다
        STA    <<-$0A,X                 ; 803D a716
        ADDA   #$10                     ; 803F 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 8041 a7881e
loc_8044
        RTS                             ; 8044 39
leave_seat_left
        LDB    #$02                     ; 8045 c602     왼쪽을 본다
        CMPB   <<-3,X                   ; 8047 e11d
        BEQ    loc_8056                 ; 8049 270b     이미 왼쪽을 보고 있으면 이동만
        STB    <<-3,X                   ; 804B e71d
        LDU    #anim_player             ; 804D cedd71   걷는 모습
        JSR    anim_set                 ; 8050 bd6679
        JSR    velocity_left            ; 8053 bd7e8e   왼쪽으로 가는 속도
loc_8056
        LDU    <<4,X                    ; 8056 ee04     자리의 구역 기록
        LDD    <<-$0C,X                 ; 8058 ec14
        CMPA   <<5,U                    ; 805A a145     자리 구역의 왼쪽 끝
        BCS    loc_807B                 ; 805C 251d     벗어났으면 자리 상태를 끝낸다
        BRA    loc_8080                 ; 805E 2020
leave_seat_right
        LDB    #$00                     ; 8060 c600     오른쪽을 본다
        CMPB   <<-3,X                   ; 8062 e11d
        BEQ    loc_8071                 ; 8064 270b     이미 오른쪽을 보고 있으면 이동만
        STB    <<-3,X                   ; 8066 e71d
        LDU    #anim_player             ; 8068 cedd71   걷는 모습
        JSR    anim_set                 ; 806B bd6679
        JSR    velocity_right           ; 806E bd7e7f   오른쪽으로 가는 속도
loc_8071
        LDU    <<4,X                    ; 8071 ee04     자리의 구역 기록
        LDD    <<-$0C,X                 ; 8073 ec14
        CMPA   <<6,U                    ; 8075 a146     자리 구역의 오른쪽 끝
        BHI    loc_807B                 ; 8077 2202     벗어났으면 자리 상태를 끝낸다
        BRA    loc_8080                 ; 8079 2005
loc_807B
        CLR    <<-$0F,X                 ; 807B 6f11     상태 0 = 보통 걷기로
        CLR    obj14_on                 ; 807D 7f2f10   의자 그림을 끈다
loc_8080
        LDD    <<-$0C,X                 ; 8080 ec14     여기서는 벽 검사 없이 움직인다
        ADDD   <<-2,X                   ; 8082 e31e
        STD    <<-$0C,X                 ; 8084 ed14
        STD    <$1C,X                   ; 8086 ed881c   두 스프라이트의 x
        LDD    <<-$0A,X                 ; 8089 ec16     y도 속도만큼
        ADDD   ,X                       ; 808B e384
        STD    <<-$0A,X                 ; 808D ed16
        ADDD   #$1000                   ; 808F c31000   둘째 스프라이트는 16픽셀 위
        STD    <$1E,X                   ; 8092 ed881e
        JSR    anim_step                ; 8095 bd6680   걷는 그림 진행
        RTS                             ; 8098 39
