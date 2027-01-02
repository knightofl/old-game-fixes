* player_move.asm - $7C35 부터

* ---- player_update: 주인공의 버튼 2와 밀기 시작을 판정하고 상태별 루틴으로 보낸다
* 상태(+1): 0 걷기, 1/3 자리, 2 특별 연출, 4 버튼 2 동작, 5 문 드나들기, 6 $8914의 넘어짐(?), 7 잠시 멈춤, 8 밀기.
* 계단 방(1, 3)에서는 상태 대신 구간 번호로 움직이는 루틴($8084, $82D7)으로 간다.
player_update
        LDX    #obj0_ix                 ; 7C35 8e2c10
        LDA    <<2,X                    ; 7C38 a602
        BITA   #$01                     ; 7C3A 8501     앉아 있는 동안에는
        BEQ    loc_7C41                 ; 7C3C 2703
        JSR    anim_step                ; 7C3E bd6667   앉은 채로 애니메이션을 진행
loc_7C41
        LDA    <<-$0F,X                 ; 7C41 a611     현재 상태
        CMPA   #$06                     ; 7C43 8106     상태 6이면 입력을 새로 받지 않는다
        BEQ    loc_7C9D                 ; 7C45 2756
        CMPA   #$04                     ; 7C47 8104     버튼 2 동작 중이면
        LBEQ   loc_7CFF                 ; 7C49 102700b2 바로 그 동작을 잇는다
        CMPA   #$01                     ; 7C4D 8101     자리에 있거나
        BEQ    loc_7C9D                 ; 7C4F 274c
        CMPA   #$02                     ; 7C51 8102     특별 연출 중이면 버튼 2를 무시
        BEQ    loc_7C9D                 ; 7C53 2748
        LDA    <pad_old                 ; 7C55 963a     이번 프레임에 새로 눌린 것만
        COMA                            ; 7C57 43
        ANDA   <pad                     ; 7C58 9439     직전에는 떼고 있던 비트만 남긴다
        ANDA   #$20                     ; 7C5A 8420     버튼 2
        BEQ    loc_7C89                 ; 7C5C 272b
        LDA    <stage                   ; 7C5E 9671     방 0에서는
        BNE    loc_7C6C                 ; 7C60 260a
        JSR    find_student             ; 7C62 bdc5cf   바로 옆에 학생(의자)이 있으면 C = 1, U = 그 객체
        BCC    loc_7C6C                 ; 7C65 2405
        LDA    <$20,U                   ; 7C67 a6c820   ? 그 객체의 +$20이 0이면
        BEQ    loc_7C89                 ; 7C6A 271d     버튼 2를 무시
loc_7C6C
        LDA    <<-3,X                   ; 7C6C a61d     방향이 0-3이 아닌 특수 동작 중에는
        CMPA   #$04                     ; 7C6E 8104
        BCC    loc_7C89                 ; 7C70 2417     새 동작을 시작하지 않는다
        LDA    <<-$0F,X                 ; 7C72 a611
        CMPA   #$07                     ; 7C74 8107     멈춤 상태에서도 마찬가지
        BEQ    loc_7C89                 ; 7C76 2711
        STA    name_col                 ; 7C78 b731f7   끝난 뒤 돌아갈 상태를 기억
        LDA    #$04                     ; 7C7B 8604     상태 4 = 버튼 2 동작
        STA    <<-$0F,X                 ; 7C7D a711     상태를 바꾼다
        CLR    name_tick                ; 7C7F 7f31f8   동작 경과 시간을 처음으로
        LDA    name_col                 ; 7C82 b631f7
        CMPA   #$05                     ; 7C85 8105     문을 지나던 중이었다면 계단 방 검사를 건너뛴다
        BEQ    loc_7C9D                 ; 7C87 2714
loc_7C89
        LDA    <<-$0F,X                 ; 7C89 a611     문을 드나드는 중이 아니면
        CMPA   #$05                     ; 7C8B 8105
        BEQ    loc_7C9D                 ; 7C8D 270e
        LDA    <stage                   ; 7C8F 9671     계단 방인지 본다
        CMPA   #$01                     ; 7C91 8101
        LBEQ   player_stairs_room1      ; 7C93 102703ed 방 1은 구간 이동(왼쪽 계단)
        CMPA   #$03                     ; 7C97 8103
        LBEQ   player_stairs_room3      ; 7C99 1027063a 방 3은 구간 이동(오른쪽 계단)
loc_7C9D
        LDA    <<-$0F,X                 ; 7C9D a611
        CMPA   #$08                     ; 7C9F 8108     이미 미는 중이면
        BEQ    loc_7CFF                 ; 7CA1 275c     그대로 계속
        LDB    <pad                     ; 7CA3 d639     B = 방향 입력, 상태 루틴에도 이 값을 넘긴다
        ANDB   #$0F                     ; 7CA5 c40f
        LDA    <<2,X                    ; 7CA7 a602
        BITA   #$01                     ; 7CA9 8501     앉아 있으면
        BNE    loc_7CFF                 ; 7CAB 2652     밀기를 시작할 수 없다
        BITB   #$01                     ; 7CAD c501     왼쪽
        BNE    loc_7CBA                 ; 7CAF 2609     왼쪽 처리로
        BITB   #$02                     ; 7CB1 c502     오른쪽
        BNE    loc_7CB7                 ; 7CB3 2602     오른쪽 처리로
        BRA    loc_7CFF                 ; 7CB5 2048     좌우 입력이 없으면 상태 루틴으로
loc_7CB7
        CLRA                            ; 7CB7 4f       방향 0 = 오른쪽
        BRA    loc_7CBC                 ; 7CB8 2002
loc_7CBA
        LDA    #$02                     ; 7CBA 8602     방향 2 = 왼쪽
loc_7CBC
        STA    push_dir                 ; 7CBC b731f2   밀려는 방향
        LDA    <stage                   ; 7CBF 9671     현재 방
        BNE    loc_7CFF                 ; 7CC1 263c     밀기는 방 0에서만
        LDA    <pad_old                 ; 7CC3 963a     방향을 이번 프레임에 새로 눌렀을 때만
        COMA                            ; 7CC5 43
        ANDA   <pad                     ; 7CC6 9439     새로 눌린 비트
        ANDA   #$0F                     ; 7CC8 840f
        BEQ    loc_7CFF                 ; 7CCA 2733     누르고만 있으면 밀지 않는다
        PSHS   X,B                      ; 7CCC 3414     이동 입력과 X를 지킨다
        JSR    find_student             ; 7CCE bdc5cf   바로 옆에 학생이 있는지
        PULS   B,X                      ; 7CD1 3514     되찾기
        BCC    loc_7CFF                 ; 7CD3 242a     없으면 보통 이동
        LDA    <<4,U                    ; 7CD5 a644     학생의 x
        CMPA   <<-$0C,X                 ; 7CD7 a114
        BCS    loc_7CE2                 ; 7CD9 2507     학생이 왼쪽에 있으면 loc_7CE2
        LDA    push_dir                 ; 7CDB b631f2   학생이 오른쪽에 있을 때
        BEQ    loc_7CE9                 ; 7CDE 2709     오른쪽을 눌렀으면 민다
        BRA    loc_7CFF                 ; 7CE0 201d     반대쪽을 눌렀으면 보통 이동
loc_7CE2
        LDA    push_dir                 ; 7CE2 b631f2   학생이 왼쪽에 있을 때
        CMPA   #$02                     ; 7CE5 8102     왼쪽을 눌러야 민다
        BNE    loc_7CFF                 ; 7CE7 2616
loc_7CE9
        LDA    #$08                     ; 7CE9 8608     상태 8 = 밀기
        CMPA   <<-$0F,X                 ; 7CEB a111     이미 미는 중이 아닐 때만 시작
        BEQ    loc_7CFF                 ; 7CED 2710
        STA    <<-$0F,X                 ; 7CEF a711     상태를 바꾼다
        LDA    push_dir                 ; 7CF1 b631f2
        STA    <<-3,X                   ; 7CF4 a71d     학생 쪽을 본다
        PSHS   B                        ; 7CF6 3404
        JSR    set_dir_velocity         ; 7CF8 bd7dd4   방향에 맞는 속도
        PULS   B                        ; 7CFB 3504
        CLR    <<9,X                    ; 7CFD 6f09     +$19 = 밀기 경과 시간을 0으로
loc_7CFF
        LDA    <<-$0F,X                 ; 7CFF a611     X = 주인공+$10, B = 방향 입력으로
        LDU    #player_state_tbl        ; 7D01 ced82b   상태별 루틴 표
        LSLA                            ; 7D04 48       2바이트 포인터 색인
        JMP    [A,U]                    ; 7D05 6ed6     상태 루틴 실행

* ---- player_seated: 상태 1, 3. 자리 앞에 있을 때: 아래 = 앉기, 위 = 일어서기, 좌우 = 자리에서 벗어나기
* 의자 그림은 obj14다. 앉으면 끄고(앉은 모습의 그림으로 대신), 일어서면 다시 켠다.
player_seated
        BITB   #$08                     ; 7D07 c508     아래: 앉는다
        LBNE   seat_down                ; 7D09 102602c6
        BITB   #$04                     ; 7D0D c504     위: 일어선다
        LBNE   stand_up                 ; 7D0F 102602f6
        LDA    <<2,X                    ; 7D13 a602     앉아 있으면
        BITA   #$01                     ; 7D15 8501
        BNE    loc_7D37                 ; 7D17 261e     좌우 입력은 듣지 않는다
        BITB   #$01                     ; 7D19 c501
        LBNE   leave_seat_left          ; 7D1B 10260311 왼쪽으로 벗어나기
        BITB   #$02                     ; 7D1F c502
        LBNE   leave_seat_right         ; 7D21 10260326 오른쪽으로 벗어나기
        BRA    loc_7D37                 ; 7D25 2010     아무 입력도 없으면 그대로

* ---- move_by_pad: 방향 입력 B대로 객체 X를 한 프레임 움직인다 (상태 0, 추격자도 함께 쓴다)
* 우선순위는 왼쪽, 오른쪽, 위, 아래. 방향이 바뀐 프레임에는 애니메이션과 속도를 다시 정한 뒤 움직인다.
* 방향 번호는 0 오른쪽, 1 아래, 2 왼쪽, 3 위. y는 클수록 화면 위쪽이다.
move_by_pad
        BITB   #$01                     ; 7D27 c501     왼쪽
        BNE    loc_7D40                 ; 7D29 2615
        BITB   #$02                     ; 7D2B c502     오른쪽
        BNE    loc_7D38                 ; 7D2D 2609
        BITB   #$04                     ; 7D2F c504     위
        BNE    loc_7D44                 ; 7D31 2611
        BITB   #$08                     ; 7D33 c508     아래
        BNE    loc_7D3C                 ; 7D35 2605
loc_7D37
        RTS                             ; 7D37 39
loc_7D38
        LDB    #$00                     ; 7D38 c600     오른쪽
        BRA    loc_7D46                 ; 7D3A 200a
loc_7D3C
        LDB    #$01                     ; 7D3C c601     아래
        BRA    loc_7D46                 ; 7D3E 2006
loc_7D40
        LDB    #$02                     ; 7D40 c602     왼쪽
        BRA    loc_7D46                 ; 7D42 2002
loc_7D44
        LDB    #$03                     ; 7D44 c603     위
loc_7D46
        CMPB   <<-3,X                   ; 7D46 e11d     방향이 그대로면
        BEQ    walk_step                ; 7D48 271e     속도를 다시 계산하지 않고 움직인다
        STB    <<-3,X                   ; 7D4A e71d     새 방향
        CMPX   #$2C10                   ; 7D4C 8c2c10   주인공인지 비교하지만
        BNE    loc_7D51                 ; 7D4F 2600     바로 다음 명령으로 가므로 아무 효과가 없다 (지워진 코드의 흔적)
loc_7D51
        BSR    set_walk_anim            ; 7D51 8d03     새 방향의 애니메이션
        LBRA   start_walk               ; 7D53 160059   속도를 정하고 움직인다

* ---- set_walk_anim: 캐릭터 종류(+$27의 비트 5-7)에 맞는 걷기 애니메이션을 시작한다 (B = 방향)
set_walk_anim
        LDU    #walk_anim_tbl           ; 7D56 ced83d   종류별 애니메이션 표의 목록
        LDA    <$17,X                   ; 7D59 a68817   비트 5-7을
        LSRA                            ; 7D5C 44       아래로 내려 종류 번호로
        LSRA                            ; 7D5D 44
        LSRA                            ; 7D5E 44
        LSRA                            ; 7D5F 44       다섯 자리를 내린다
        LSRA                            ; 7D60 44
        LSLA                            ; 7D61 48       2바이트 포인터 색인
        LDU    A,U                      ; 7D62 eec6     이 캐릭터의 방향별 표
        JSR    anim_set                 ; 7D64 bd6660   방향 B의 애니메이션 시작
        RTS                             ; 7D67 39

* 속도만큼 움직이고 부딪힌 것을 처리한다.
walk_step
        LDD    <<-$0C,X                 ; 7D68 ec14     새 x (8.8 고정 소수점)
        ADDD   <<-2,X                   ; 7D6A e31e
        CMPA   <<-$0C,X                 ; 7D6C a114     x가 1픽셀이라도 바뀌었으면
        BEQ    loc_7D7A                 ; 7D6E 270a
        PSHS   B,A                      ; 7D70 3406
        LDA    #$02                     ; 7D72 8602     +$12의 비트 1에 표시 (위아래 이동에서 막혔을 때 x를 되돌리는 데 쓴다)
        ORA    <<2,X                    ; 7D74 aa02
        STA    <<2,X                    ; 7D76 a702
        PULS   A,B                      ; 7D78 3506     새 x를 되찾는다
loc_7D7A
        STD    <<-$0C,X                 ; 7D7A ed14     두 스프라이트의 x는 같다
        STD    <$1C,X                   ; 7D7C ed881c
        LDD    <<-$0A,X                 ; 7D7F ec16     새 y
        ADDD   ,X                       ; 7D81 e384
        STD    <<-$0A,X                 ; 7D83 ed16
        ADDD   #$1000                   ; 7D85 c31000   둘째 스프라이트는 16픽셀 위
        STD    <$1E,X                   ; 7D88 ed881e
        JSR    anim_step                ; 7D8B bd6667   걷는 그림 진행
        CMPX   #$2C10                   ; 7D8E 8c2c10   여기도 결과를 쓰지 않는 비교
        BNE    loc_7D93                 ; 7D91 2600
loc_7D93
        JSR    check_furniture          ; 7D93 bd99d9   가구와 자리 검사: C = 1 막힘, A = 닿은 자리 번호, U = 자리 기록
        BCS    loc_7DA5                 ; 7D96 250d     막혔으면 이동을 되돌린다
        CMPA   #$00                     ; 7D98 8100     자리에 닿지 않았으면
        BEQ    loc_7DA9                 ; 7D9A 270d     벽 검사만
        STU    <<4,X                    ; 7D9C ef04     +$14 = 자리의 구역 기록
        JSR    place_at_seat            ; 7D9E bd861d   의자를 그 자리로 옮기고 켠다
        LDA    #$01                     ; 7DA1 8601     상태 1 = 자리 앞
        STA    <<-$0F,X                 ; 7DA3 a711
loc_7DA5
        LDA    #$08                     ; 7DA5 8608     표의 뒤쪽 네 항목 = 가구에 막힘
        BRA    loc_7DAB                 ; 7DA7 2002
loc_7DA9
        LDA    #$00                     ; 7DA9 8600     표의 앞쪽 네 항목 = 벽 한계 검사
loc_7DAB
        JSR    resolve_block            ; 7DAB bd7f04   방향별로 처리
        RTS                             ; 7DAE 39

* 계단 방에서는 위아래 속도를 0으로 둔다. 거기서는 구간 루틴이 위아래 이동을 맡는다.
start_walk
        LDB    <<-3,X                   ; 7DAF e61d     B = 방향
        LDA    <stage                   ; 7DB1 9671
        CMPA   #$01                     ; 7DB3 8101     방 1과
        BEQ    loc_7DBD                 ; 7DB5 2706
        CMPA   #$03                     ; 7DB7 8103     방 3이면
        BEQ    loc_7DBD                 ; 7DB9 2702
        BRA    loc_7DCE                 ; 7DBB 2011     그 밖의 방
loc_7DBD
        CMPB   #$01                     ; 7DBD c101     아래쪽이나
        BEQ    loc_7DC5                 ; 7DBF 2704
        CMPB   #$03                     ; 7DC1 c103     위쪽 방향일 때
        BNE    loc_7DCE                 ; 7DC3 2609
loc_7DC5
        LDD    #$0000                   ; 7DC5 cc0000   멈춘다
        STD    ,X                       ; 7DC8 ed84
        STD    <<-2,X                   ; 7DCA ed1e     두 축 모두 0
        BRA    loc_7DD1                 ; 7DCC 2003
loc_7DCE
        JSR    set_dir_velocity         ; 7DCE bd7dd4   그 밖에는 방향대로 속도를 정한다
loc_7DD1
        JMP    walk_step                ; 7DD1 7e7d68   움직임은 공통 처리

* ---- set_dir_velocity: 방향(+$D)과 속도 번호에 맞춰 x속도(+$E)와 y속도(+$10)를 정한다
set_dir_velocity
        LDU    #dir_velocity_tbl        ; 7DD4 ced849   방향별 루틴 표
        LDB    <<-3,X                   ; 7DD7 e61d     방향 0-3
        LSLB                            ; 7DD9 58       2바이트 포인터 색인
        JMP    [B,U]                    ; 7DDA 6ed5

* ---- scale_dx: x속도에 속도 번호의 배율을 곱한 값을 D로 돌려준다 (저장하지 않음)
* 배율 표의 한 항목은 (n1, n2)다. 변화량 = v/2^n1, n2가 0이 아니면 여기에 v/2^(n1+n2)를 더한다.
* 속도 번호 0-4는 v에서 빼고(느림), 5는 그대로, 6-15는 더한다(빠름).
scale_dx
        LDU    #speed_ratio_tbl         ; 7DDC ced851   배율 표
        LDA    <$17,X                   ; 7DDF a68817   +$27의 하위 4비트 = 속도 번호
        ANDA   #$0F                     ; 7DE2 840f
        LSLA                            ; 7DE4 48
        CMPA   #$0A                     ; 7DE5 810a     번호 5까지는
        BHI    loc_7DED                 ; 7DE7 2204
        CLR    <tmp_54                  ; 7DE9 0f54     빼는 쪽
        BRA    loc_7DF1                 ; 7DEB 2004
loc_7DED
        LDB    #$80                     ; 7DED c680     6부터는 더하는 쪽
        STB    <tmp_54                  ; 7DEF d754
loc_7DF1
        LEAU   A,U                      ; 7DF1 33c6     이 번호의 (n1, n2)
        LDD    ,U                       ; 7DF3 ecc4     A = n1, B = n2
        TSTA                            ; 7DF5 4d       n1이 0이면 (번호 5)
        BNE    loc_7DFB                 ; 7DF6 2603
        LDD    <<-2,X                   ; 7DF8 ec1e     원래 속도 그대로
        RTS                             ; 7DFA 39
loc_7DFB
        STD    <tmp_50                  ; 7DFB dd50     tmp_50 = n1, tmp_51 = n2
        LDD    <<-2,X                   ; 7DFD ec1e     원래 x속도
loc_7DFF
        ASRA                            ; 7DFF 47       부호를 지키며 반으로
        RORB                            ; 7E00 56
        DEC    <tmp_50                  ; 7E01 0a50     n1번 되풀이
        BNE    loc_7DFF                 ; 7E03 26fa
        STD    <tmp_52                  ; 7E05 dd52     v/2^n1
        TST    <tmp_51                  ; 7E07 0d51     둘째 항이 있는가
        BEQ    loc_7E15                 ; 7E09 270a
loc_7E0B
        ASRA                            ; 7E0B 47       다시 n2번 반으로
        RORB                            ; 7E0C 56
        DEC    <tmp_51                  ; 7E0D 0a51     n2번 되풀이
        BNE    loc_7E0B                 ; 7E0F 26fa
        ADDD   <tmp_52                  ; 7E11 d352     두 항을 더한 것이 변화량
        STD    <tmp_52                  ; 7E13 dd52
loc_7E15
        LDA    <tmp_54                  ; 7E15 9654     빼기인가 더하기인가
        BMI    loc_7E1E                 ; 7E17 2b05
        LDD    <<-2,X                   ; 7E19 ec1e     느린 쪽: v - 변화량
        SUBD   <tmp_52                  ; 7E1B 9352
        RTS                             ; 7E1D 39
loc_7E1E
        LDD    <<-2,X                   ; 7E1E ec1e     빠른 쪽: v + 변화량
        ADDD   <tmp_52                  ; 7E20 d352
        RTS                             ; 7E22 39

* ---- scale_dy: scale_dx와 같은 계산을 y속도에 한다. 결과는 D
scale_dy
        LDU    #speed_ratio_tbl         ; 7E23 ced851   배율 표
        LDA    <$17,X                   ; 7E26 a68817   속도 번호
        ANDA   #$0F                     ; 7E29 840f
        LSLA                            ; 7E2B 48
        CMPA   #$0A                     ; 7E2C 810a     번호 5까지는
        BHI    loc_7E34                 ; 7E2E 2204
        CLR    <tmp_54                  ; 7E30 0f54     빼는 쪽
        BRA    loc_7E38                 ; 7E32 2004
loc_7E34
        LDB    #$80                     ; 7E34 c680     6부터는 더하는 쪽
        STB    <tmp_54                  ; 7E36 d754
loc_7E38
        LEAU   A,U                      ; 7E38 33c6     이 번호의 (n1, n2)
        LDD    ,U                       ; 7E3A ecc4     A = n1, B = n2
        TSTA                            ; 7E3C 4d       n1이 0이면
        BNE    loc_7E42                 ; 7E3D 2603
        LDD    ,X                       ; 7E3F ec84     원래 속도 그대로
        RTS                             ; 7E41 39
loc_7E42
        STD    <tmp_50                  ; 7E42 dd50     tmp_50 = n1, tmp_51 = n2
        LDD    ,X                       ; 7E44 ec84
loc_7E46
        ASRA                            ; 7E46 47       부호를 지키며 반으로
        RORB                            ; 7E47 56
        DEC    <tmp_50                  ; 7E48 0a50     n1번 되풀이
        BNE    loc_7E46                 ; 7E4A 26fa
        STD    <tmp_52                  ; 7E4C dd52     v/2^n1
        TST    <tmp_51                  ; 7E4E 0d51     둘째 항이 있는가
        BEQ    loc_7E5C                 ; 7E50 270a
loc_7E52
        ASRA                            ; 7E52 47       다시 n2번 반으로
        RORB                            ; 7E53 56
        DEC    <tmp_51                  ; 7E54 0a51     n2번 되풀이
        BNE    loc_7E52                 ; 7E56 26fa
        ADDD   <tmp_52                  ; 7E58 d352     두 항을 더한 것이 변화량
        STD    <tmp_52                  ; 7E5A dd52
loc_7E5C
        LDA    <tmp_54                  ; 7E5C 9654     빼기인가 더하기인가
        BMI    loc_7E65                 ; 7E5E 2b05
        LDD    ,X                       ; 7E60 ec84     느린 쪽: v - 변화량
        SUBD   <tmp_52                  ; 7E62 9352
        RTS                             ; 7E64 39
loc_7E65
        LDD    ,X                       ; 7E65 ec84     빠른 쪽: v + 변화량
        ADDD   <tmp_52                  ; 7E67 d352
        RTS                             ; 7E69 39

* ---- velocity_right: 오른쪽. x속도 = 1픽셀 x 배율, y속도 = 0
velocity_right
        LDD    #$0100                   ; 7E6A cc0100   프레임당 1.0픽셀
        STD    <<-2,X                   ; 7E6D ed1e     배율을 읽을 자리에 먼저 넣는다
        JSR    scale_dx                 ; 7E6F bd7ddc   속도 번호의 배율
        STD    <<-2,X                   ; 7E72 ed1e     배율을 곱한 속도
        CLR    ,X                       ; 7E74 6f84     위아래로는 움직이지 않는다
        CLR    <<1,X                    ; 7E76 6f01
        RTS                             ; 7E78 39

* ---- velocity_left: 왼쪽. 오른쪽 속도의 부호를 바꾼다
velocity_left
        BSR    velocity_right           ; 7E79 8def     오른쪽 속도를 구해서
        COMA                            ; 7E7B 43       2의 보수로 뒤집는다
        COMB                            ; 7E7C 53
        ADDD   #$0001                   ; 7E7D c30001
        STD    <<-2,X                   ; 7E80 ed1e     왼쪽은 음수
        RTS                             ; 7E82 39

* ---- velocity_up: 위쪽. 원근에 맞춰 화면 가운데(x = $80)로 조금씩 모이며 올라간다
velocity_up
        BSR    perspective_slope        ; 7E83 8d38     가운데에서 벗어난 기울기(소수 8비트)
        CLRA                            ; 7E85 4f       정수부는 버린다
        STD    <<-2,X                   ; 7E86 ed1e     x속도에 기울기
        JSR    scale_dx                 ; 7E88 bd7ddc   x속도에도 같은 배율
        TST    <<-$0C,X                 ; 7E8B 6d14     x < $80이면 오른쪽(가운데)으로
        BPL    loc_7E94                 ; 7E8D 2a05
        COMA                            ; 7E8F 43       오른쪽 절반에서는 왼쪽으로
        COMB                            ; 7E90 53
        ADDD   #$0001                   ; 7E91 c30001
loc_7E94
        STD    <<-2,X                   ; 7E94 ed1e     이어서 y속도

* ---- velocity_up_only: y속도만 위로 1픽셀 x 배율
velocity_up_only
        LDD    #$0100                   ; 7E96 cc0100   프레임당 1.0픽셀
        STD    ,X                       ; 7E99 ed84     배율을 읽을 자리에 먼저 넣는다
        BSR    scale_dy                 ; 7E9B 8d86     속도 번호의 배율
        STD    ,X                       ; 7E9D ed84     y속도 저장
        RTS                             ; 7E9F 39

* ---- velocity_down: 아래쪽. 원근에 맞춰 화면 가운데에서 바깥으로 벌어지며 내려간다
velocity_down
        BSR    perspective_slope        ; 7EA0 8d1b     가운데에서 벗어난 기울기
        CLRA                            ; 7EA2 4f       정수부는 버린다
        STD    <<-2,X                   ; 7EA3 ed1e     x속도에 기울기
        JSR    scale_dx                 ; 7EA5 bd7ddc   배율 적용
        TST    <<-$0C,X                 ; 7EA8 6d14     x >= $80이면 오른쪽(바깥)으로
        BMI    loc_7EB1                 ; 7EAA 2b05
        COMA                            ; 7EAC 43       왼쪽 절반에서는 왼쪽으로
        COMB                            ; 7EAD 53
        ADDD   #$0001                   ; 7EAE c30001
loc_7EB1
        STD    <<-2,X                   ; 7EB1 ed1e     이어서 y속도

* ---- velocity_down_only: y속도만 아래로 1픽셀 x 배율
velocity_down_only
        BSR    velocity_up_only         ; 7EB3 8de1     위쪽 속도를 구해서
        COMA                            ; 7EB5 43       부호를 뒤집는다
        COMB                            ; 7EB6 53
        ADDD   #$0001                   ; 7EB7 c30001
        STD    ,X                       ; 7EBA ed84     아래쪽은 음수
        RTS                             ; 7EBC 39

* ---- perspective_slope: 원근 기울기 |x - $80| / ($248 - y)를 소수 8비트로 구한다
* 소실점은 화면 밖 위쪽(x = $80, y = $248)이다. 나눗셈은 시프트와 빼기로 한 비트씩 한다. 결과는 D(tmp_53, tmp_54).
perspective_slope
        LDA    <<-$0C,X                 ; 7EBD a614     가운데에서의 거리
        SUBA   #$80                     ; 7EBF 8080
        BPL    loc_7EC4                 ; 7EC1 2a01     왼쪽이면
        NEGA                            ; 7EC3 40       절댓값으로
loc_7EC4
        CLRB                            ; 7EC4 5f       거리 x 256이 나뉘는 수
        TFR    D,U                      ; 7EC5 1f03     잠시 U에 둔다
        LDB    <<-$0A,X                 ; 7EC7 e616     객체의 y
        STB    <tmp_51                  ; 7EC9 d751
        CLR    <tmp_50                  ; 7ECB 0f50
        LDD    #$0248                   ; 7ECD cc0248   소실점의 높이
        SUBD   <tmp_50                  ; 7ED0 9350     소실점까지 남은 높이가 나누는 수
        CMPD   #$0000                   ; 7ED2 10830000
        BEQ    loc_7F03                 ; 7ED6 272b     0이면 나누지 않는다 (y는 최대 $FF라서 실제로는 0이 되지 않는다)
        CLR    <tmp_52                  ; 7ED8 0f52     자릿수
        CLR    <tmp_53                  ; 7EDA 0f53     몫의 윗자리
loc_7EDC
        INC    <tmp_52                  ; 7EDC 0c52     나누는 수를 왼쪽 끝까지 밀며
        LSLB                            ; 7EDE 58
        ROLA                            ; 7EDF 49
        BCC    loc_7EDC                 ; 7EE0 24fa     자릿수를 센다
        RORA                            ; 7EE2 46       넘친 한 비트를 되돌린다
        RORB                            ; 7EE3 56
        STD    <tmp_50                  ; 7EE4 dd50     맞춰진 나누는 수
        TFR    U,D                      ; 7EE6 1f30     나뉘는 수
        CLR    <tmp_54                  ; 7EE8 0f54     몫의 아랫자리
loc_7EEA
        LSL    <tmp_54                  ; 7EEA 0854     몫을 한 자리 올리고
        ROL    <tmp_53                  ; 7EEC 0953
        CMPD   <tmp_50                  ; 7EEE 109350   뺄 수 있으면
        BCS    loc_7EF7                 ; 7EF1 2504     뺄 수 없으면 몫의 비트는 0
        SUBD   <tmp_50                  ; 7EF3 9350     빼고
        INC    <tmp_54                  ; 7EF5 0c54     몫의 비트를 1로
loc_7EF7
        DEC    <tmp_52                  ; 7EF7 0a52     자릿수만큼 했으면 끝
        BEQ    loc_7F01                 ; 7EF9 2706
        LSR    <tmp_50                  ; 7EFB 0450     나누는 수를 한 자리 내린다
        ROR    <tmp_51                  ; 7EFD 0651
        BRA    loc_7EEA                 ; 7EFF 20e9     다음 자리
loc_7F01
        LDD    <tmp_53                  ; 7F01 dc53     D = 몫
loc_7F03
        RTS                             ; 7F03 39

* ---- resolve_block: 방향별로 벽 한계를 검사하거나(A = 0) 이동을 되돌린다(A = 8)
resolve_block
        LDB    <<-3,X                   ; 7F04 e61d     방향
        LSLB                            ; 7F06 58       2바이트 포인터 색인
        STA    <tmp_54                  ; 7F07 9754     A = 0 또는 8을
        ADDB   <tmp_54                  ; 7F09 db54     색인에 더해 표의 앞뒤 절반을 고른다
        LDU    #block_tbl               ; 7F0B ced871
        JMP    [B,U]                    ; 7F0E 6ed5     방향별 루틴으로

* ---- limit_right: 오른쪽 벽을 넘으면 x 이동을 되돌린다. 오른쪽 벽은 왼쪽 벽 표를 좌우로 뒤집어 쓴다
limit_right
        LDA    <<-$0C,X                 ; 7F10 a614
        CMPA   #$B8                     ; 7F12 81b8     x가 $B8 이하면 벽까지 갈 수 없다
        BLS    loc_7F2A                 ; 7F14 2314
        BSR    room_wall_index          ; 7F16 8d13     U = 벽 표, B = y / 8
        LDB    B,U                      ; 7F18 e6c5     이 높이의 왼쪽 벽 x
        NEGB                            ; 7F1A 50       부호를 바꾸면 오른쪽 벽 x
        STB    <tmp_50                  ; 7F1B d750
        CMPA   <tmp_50                  ; 7F1D 9150     벽을 넘지 않았으면
        BCS    loc_7F2A                 ; 7F1F 2509     그대로 둔다

* ---- undo_right: 이번 프레임의 x 이동을 되돌린다
undo_right
        LDD    <<-$0C,X                 ; 7F21 ec14     움직이기 전의 x로
        SUBD   <<-2,X                   ; 7F23 a31e     이번 프레임의 이동량을 뺀다
        STD    <<-$0C,X                 ; 7F25 ed14
        STA    <$1C,X                   ; 7F27 a7881c   둘째 스프라이트도 같은 x
loc_7F2A
        RTS                             ; 7F2A 39

* ---- room_wall_index: U = 이 방의 왼쪽 벽 표, B = 객체의 y / 8 (A는 바꾸지 않음)
room_wall_index
        LDU    #left_wall_x             ; 7F2B ced881   보통 방의 벽
        LDB    <stage                   ; 7F2E d671
        CMPB   #$06                     ; 7F30 c106     방 6만
        BNE    loc_7F37                 ; 7F32 2603
        LDU    #left_wall_x_room6       ; 7F34 ced898   벽이 더 안쪽에 있다
loc_7F37
        LDB    <<-$0A,X                 ; 7F37 e616     벽은 높이에 따라 비스듬하므로
        ANDB   #$F8                     ; 7F39 c4f8     8픽셀 단위로 찾는다
        LSRB                            ; 7F3B 54
        LSRB                            ; 7F3C 54
        LSRB                            ; 7F3D 54
        RTS                             ; 7F3E 39

* ---- limit_down: 화면 맨 아래(y = 0)를 넘지 못하게 한다
limit_down
        LDA    <<-$0A,X                 ; 7F3F a616     y가 0이면
        BNE    loc_7F48                 ; 7F41 2605
        INC    <<-$0A,X                 ; 7F43 6c16     1로 올린다
        INCA                            ; 7F45 4c
        BRA    loc_7F52                 ; 7F46 200a
loc_7F48
        CMPA   #$F0                     ; 7F48 81f0     $F0 이상이면 0 아래로 넘어간 것
        BCS    loc_7F5B                 ; 7F4A 250f     정상 범위
        LDD    <<-$0A,X                 ; 7F4C ec16     이번 이동을 되돌린다
        SUBD   ,X                       ; 7F4E a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7F50 ed16
loc_7F52
        ADDA   #$10                     ; 7F52 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7F54 a7881e
        CLR    <<-2,X                   ; 7F57 6f1e     옆으로 벌어지는 속도도 없앤다
        CLR    <<-1,X                   ; 7F59 6f1f
loc_7F5B
        RTS                             ; 7F5B 39

* ---- undo_down: 아래로 가다 가구에 막혔을 때 이동을 되돌린다
undo_down
        LDA    <<2,X                    ; 7F5C a602     이동 표시
        BITA   #$02                     ; 7F5E 8502     이번에 x가 1픽셀 이상 바뀌었으면
        BEQ    loc_7F71                 ; 7F60 270f
        LDD    <<-$0C,X                 ; 7F62 ec14     x도 되돌리고
        SUBD   <<-2,X                   ; 7F64 a31e
        STD    <<-$0C,X                 ; 7F66 ed14
        STA    <$1C,X                   ; 7F68 a7881c
        LDA    <<2,X                    ; 7F6B a602     표시를
        ANDA   #$FD                     ; 7F6D 84fd     지운다
        STA    <<2,X                    ; 7F6F a702
loc_7F71
        LDD    <<-$0A,X                 ; 7F71 ec16     y를 되돌린다
        SUBD   ,X                       ; 7F73 a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7F75 ed16
        ADDA   #$10                     ; 7F77 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7F79 a7881e
        RTS                             ; 7F7C 39

* ---- limit_up: 위쪽 벽(y = $AD, 방 6은 $90)을 넘지 못하게 한다
limit_up
        LDA    #$AD                     ; 7F7D 86ad     보통 방의 위쪽 한계
        LDB    <stage                   ; 7F7F d671
        CMPB   #$06                     ; 7F81 c106     방 6은
        BNE    loc_7F87                 ; 7F83 2602
        LDA    #$90                     ; 7F85 8690     한계가 더 아래에 있다
loc_7F87
        CMPA   <<-$0A,X                 ; 7F87 a116     한계보다 아래면
        BHI    loc_7F9A                 ; 7F89 220f     그대로 둔다
        LDD    <<-$0A,X                 ; 7F8B ec16     y 이동을 되돌린다
        SUBD   ,X                       ; 7F8D a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7F8F ed16
        ADDA   #$10                     ; 7F91 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7F93 a7881e
        CLR    <<-2,X                   ; 7F96 6f1e     가운데로 모이는 속도도 없앤다
        CLR    <<-1,X                   ; 7F98 6f1f
loc_7F9A
        RTS                             ; 7F9A 39

* ---- undo_up: 위로 가다 가구에 막혔을 때 이동을 되돌린다 (undo_down과 내용이 같다)
undo_up LDA    <<2,X                    ; 7F9B a602     이동 표시
        BITA   #$02                     ; 7F9D 8502     이번에 x가 1픽셀 이상 바뀌었으면
        BEQ    loc_7FB0                 ; 7F9F 270f
        LDD    <<-$0C,X                 ; 7FA1 ec14     x도 되돌리고
        SUBD   <<-2,X                   ; 7FA3 a31e
        STD    <<-$0C,X                 ; 7FA5 ed14
        STA    <$1C,X                   ; 7FA7 a7881c
        LDA    <<2,X                    ; 7FAA a602     표시를
        ANDA   #$FD                     ; 7FAC 84fd     지운다
        STA    <<2,X                    ; 7FAE a702
loc_7FB0
        LDD    <<-$0A,X                 ; 7FB0 ec16     y를 되돌린다
        SUBD   ,X                       ; 7FB2 a384     이번 프레임의 이동량
        STD    <<-$0A,X                 ; 7FB4 ed16
        ADDA   #$10                     ; 7FB6 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7FB8 a7881e
        RTS                             ; 7FBB 39

* ---- limit_left: 왼쪽 벽을 넘으면 x 이동을 되돌린다
limit_left
        LDA    <<-$0C,X                 ; 7FBC a614
        CMPA   #$48                     ; 7FBE 8148     x가 $48 이상이면 벽까지 갈 수 없다
        BCC    loc_7FD2                 ; 7FC0 2410
        LBSR   room_wall_index          ; 7FC2 17ff66   U = 벽 표, B = y / 8
        CMPA   B,U                      ; 7FC5 a1c5     벽보다 오른쪽이면
        BHI    loc_7FD2                 ; 7FC7 2209     그대로 둔다

* ---- undo_left: 이번 프레임의 x 이동을 되돌린다 (undo_right와 내용이 같다)
undo_left
        LDD    <<-$0C,X                 ; 7FC9 ec14     움직이기 전의 x로
        SUBD   <<-2,X                   ; 7FCB a31e     이번 프레임의 이동량을 뺀다
        STD    <<-$0C,X                 ; 7FCD ed14
        STA    <$1C,X                   ; 7FCF a7881c   둘째 스프라이트도 같은 x
loc_7FD2
        RTS                             ; 7FD2 39

* 자리 앞에서 아래를 눌렀을 때: 의자에 앉는다.
seat_down
        CLR    obj14_on                 ; 7FD3 7f2f10   따로 그리던 의자를 끈다
        LDB    #$01                     ; 7FD6 c601     아래쪽을 향한 것이 앉은 방향
        CMPB   <<-3,X                   ; 7FD8 e11d
        BEQ    loc_8008                 ; 7FDA 272c     이미 앉아 있으면 끝
        STB    <<-3,X                   ; 7FDC e71d
        LDU    #anim_player_sit         ; 7FDE cedbe5   앉은 모습의 애니메이션 표, 1번
        JSR    anim_set                 ; 7FE1 bd6660   애니메이션 시작
        LDA    <<-$0A,X                 ; 7FE4 a616     일어설 때 돌아갈 y를
        STA    <<$0D,X                  ; 7FE6 a70d     +$1D에 기억
        LDA    obj14_x                  ; 7FE8 b62f14   의자의 자리에 맞춰 앉는다
        STA    <<-$0C,X                 ; 7FEB a714     두 스프라이트의 x
        STA    <$1C,X                   ; 7FED a7881c
        LDA    obj14_y                  ; 7FF0 b62f16   의자의 y에 맞춘다
        STA    <<-$0A,X                 ; 7FF3 a716     의자의 y
        ADDA   #$10                     ; 7FF5 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7FF7 a7881e
        LDA    #$01                     ; 7FFA 8601     +$12의 비트 0 = 앉음
        ORA    <<2,X                    ; 7FFC aa02
        BITA   #$10                     ; 7FFE 8510     ? 비트 4가 켜져 있으면
        BEQ    loc_8006                 ; 8000 2704
        ANDA   #$EF                     ; 8002 84ef     끈다
        STA    <<2,X                    ; 8004 a702
loc_8006
        STA    <<2,X                    ; 8006 a702
loc_8008
        RTS                             ; 8008 39

* 자리 앞에서 위를 눌렀을 때: 일어선다.
stand_up
        LDA    #$01                     ; 8009 8601     빈 의자를
        STA    obj14_on                 ; 800B b72f10   다시 그린다
        LDB    #$03                     ; 800E c603     위쪽을 본다
        CMPB   <<-3,X                   ; 8010 e11d
        BEQ    loc_802F                 ; 8012 271b     이미 위를 보고 있으면 끝
        STB    <<-3,X                   ; 8014 e71d
        LDU    #anim_player             ; 8016 cedbdd   걷는 모습으로
        JSR    anim_set                 ; 8019 bd6660   애니메이션 시작
        LDA    <<2,X                    ; 801C a602
        BITA   #$01                     ; 801E 8501     앉아 있던 것이 아니면
        BEQ    loc_802F                 ; 8020 270d     방향만 바꾼다
        ANDA   #$FE                     ; 8022 84fe     앉음 표시를 지운다
        STA    <<2,X                    ; 8024 a702
        LDA    <<$0D,X                  ; 8026 a60d     앉기 전의 y로 돌아간다
        STA    <<-$0A,X                 ; 8028 a716
        ADDA   #$10                     ; 802A 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 802C a7881e
loc_802F
        RTS                             ; 802F 39
leave_seat_left
        LDB    #$02                     ; 8030 c602     왼쪽을 본다
        CMPB   <<-3,X                   ; 8032 e11d
        BEQ    loc_8041                 ; 8034 270b     이미 왼쪽을 보고 있으면 이동만
        STB    <<-3,X                   ; 8036 e71d
        LDU    #anim_player             ; 8038 cedbdd   걷는 모습
        JSR    anim_set                 ; 803B bd6660
        JSR    velocity_left            ; 803E bd7e79   왼쪽으로 가는 속도
loc_8041
        LDU    <<4,X                    ; 8041 ee04     자리의 구역 기록
        LDD    <<-$0C,X                 ; 8043 ec14
        CMPA   <<5,U                    ; 8045 a145     자리 구역의 왼쪽 끝
        BCS    loc_8066                 ; 8047 251d     벗어났으면 자리 상태를 끝낸다
        BRA    loc_806B                 ; 8049 2020
leave_seat_right
        LDB    #$00                     ; 804B c600     오른쪽을 본다
        CMPB   <<-3,X                   ; 804D e11d
        BEQ    loc_805C                 ; 804F 270b     이미 오른쪽을 보고 있으면 이동만
        STB    <<-3,X                   ; 8051 e71d
        LDU    #anim_player             ; 8053 cedbdd   걷는 모습
        JSR    anim_set                 ; 8056 bd6660
        JSR    velocity_right           ; 8059 bd7e6a   오른쪽으로 가는 속도
loc_805C
        LDU    <<4,X                    ; 805C ee04     자리의 구역 기록
        LDD    <<-$0C,X                 ; 805E ec14
        CMPA   <<6,U                    ; 8060 a146     자리 구역의 오른쪽 끝
        BHI    loc_8066                 ; 8062 2202     벗어났으면 자리 상태를 끝낸다
        BRA    loc_806B                 ; 8064 2005
loc_8066
        CLR    <<-$0F,X                 ; 8066 6f11     상태 0 = 보통 걷기로
        CLR    obj14_on                 ; 8068 7f2f10   의자 그림을 끈다
loc_806B
        LDD    <<-$0C,X                 ; 806B ec14     여기서는 벽 검사 없이 움직인다
        ADDD   <<-2,X                   ; 806D e31e
        STD    <<-$0C,X                 ; 806F ed14
        STD    <$1C,X                   ; 8071 ed881c   두 스프라이트의 x
        LDD    <<-$0A,X                 ; 8074 ec16     y도 속도만큼
        ADDD   ,X                       ; 8076 e384
        STD    <<-$0A,X                 ; 8078 ed16
        ADDD   #$1000                   ; 807A c31000   둘째 스프라이트는 16픽셀 위
        STD    <$1E,X                   ; 807D ed881e
        JSR    anim_step                ; 8080 bd6667   걷는 그림 진행
        RTS                             ; 8083 39
