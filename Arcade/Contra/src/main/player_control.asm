* player_control - 시작 주소 $8B07
* 플레이어의 상태 기계: 달리기, 점프, 엎드리기, 조준 방향, 떨어지기, 죽기.

* 두 플레이어와 모든 플레이어 탄을 한 프레임 진행한다. 게임 단계에서 호출된다.
* 모니터와 칩의 축: 그림이 회전되어 있으므로 기록 워드 -$0C 는 칩 y 위치(클수록 모니터에서 왼쪽)
* 그리고 워드 -$0A 는 칩 x 위치(클수록 모니터에서 아래). 속도 워드 -2는 -$0C 의 것(양수 = 왼쪽), 속도 워드 0은 -$0A 의 것(양수 = 아래).
* 플레이어 기록 필드(X 기준 오프셋):
* -$0F 상태: 0 서기 / 달리기, 1 공중, 2 엎드림, 3 물속(통로: 감전), 4 잠수, $FF 죽는 중; -$0E 죽는 중의 단계; -$0D 플레이어 0/1
* -3 방향: b0-2 = 0 왼쪽, 1 왼쪽 아래, 2 아래, 3 오른쪽 아래, 4 오른쪽, 5 오른쪽 위, 6 위, 7 왼쪽 위; b7 = 몸이 왼쪽을 본다
* +5 무기: b0-4 = 1 소총, 2 레이저, 4 기관총, $0A 스프레드, $14 파이어; b5 빠른 탄, b6 더 높은 점프, b7 배리어; +$0A 배리어 시간
* +6/+7 이전 프레임의 위치 바이트; +9 = 1 점프로 올라가는 중; +$15 총이 향해야 할 방향; +$17 남은 회전 단계; +$18 총 각도 0-$1F
* (0 왼쪽, 8 아래, $10 오른쪽, $18 위); +$19 회전 단계 +1/-1; +$1A 이전 프레임의 방향; +$1D 탄 발사됨; +$1E 자세 / 대기 타이머
* +$1F 발판 물체 위에 서 있음; +$21 아래로 내려갈 수 없는 바닥; +$22 방금 주운 아이템; +$23 = 1 떨어져 들어오는 중, 바닥 무시; +$2A/+$2B 판정 중심
* +$2C 남은 잠수 시간; +$2D 통로 스테이지; +$2F 발밑의 맵 코드; +$35/+$36 무적 플래그 / 타이머; +$37 스테이지 끝 걷기의 단계
players_update
        CLR    K2_SPRITES1+$309         ; 8B07 7f5b09  아직 스크롤을 민 플레이어가 없다
        LDX    #p1_rec                  ; 8B0A 8e1210
        BSR    player_update            ; 8B0D 8d10
        LDX    #p2_rec                  ; 8B0F 8e12d0
        BSR    player_update            ; 8B12 8d0b
        JSR    shots_update             ; 8B14 bd9277  탄은 플레이어 다음에 움직여 새 탄도 바로 움직인다
        LDA    #$06                     ; 8B17 8606
        STA    IO_BANKSWITCH            ; 8B19 b77000
        JMP    scroll_auto              ; 8B1C 7e60e6  방 전환 타이머와 스크롤 연동

* 플레이어 하나: 상태를 실행한 뒤, 다음 프레임용 위치와 판정 중심을 저장한다. 입력: X = 플레이어 기록.
player_update
        LDA    <<-$10,X                 ; 8B1F a610
        BEQ    loc_8B3D                 ; 8B21 271a  쓰지 않는 기록
        BSR    player_run_state         ; 8B23 8d19
        LDA    <<-$0C,X                 ; 8B25 a614  칩 y 바이트(모니터: 좌우)
        LDB    <<-$0A,X                 ; 8B27 e616  칩 x 바이트(모니터: 높이)
        STD    <<6,X                    ; 8B29 ed06  벽으로 들어간 이동을 되돌리려고 보관
        ADDA   #$10                     ; 8B2B 8b10  판정 중심은 안쪽으로 16 픽셀, 아래로 8픽셀
        ADDB   #$08                     ; 8B2D cb08
        STD    <$2A,X                   ; 8B2F ed882a
        LDA    <<-$0F,X                 ; 8B32 a611
        CMPA   #$02                     ; 8B34 8102  상태 2 = 엎드림
        BNE    loc_8B3D                 ; 8B36 2605
        ADDB   #$10                     ; 8B38 cb10  엎드림: 판정 중심이 16 픽셀 낮다
        STB    <$2B,X                   ; 8B3A e7882b
loc_8B3D
        RTS                             ; 8B3D 39

* 무적, 아이템 줍기, 배리어를 처리한 뒤 $9B54 를 거쳐 상태 처리 루틴으로.
player_run_state
        JSR    player_blink             ; 8B3E bd9420  무적 동안 깜박인다
        JSR    player_items             ; 8B41 bd9181  아이템 줍기, 레이저 빔, 배리어
        JMP    player_dispatch          ; 8B44 7e9b54  죽는 중과 스테이지 끝은 거기서 갈라진다

* 통로 스테이지를 뺀 모든 스테이지의 보통 플레이; 스테이지 끝 걷기도 만들어 낸 입력으로 여기에 들어온다.
player_normal
        JSR    player_bottom_flag       ; 8B47 bd9179  그림 아래쪽에서 +$21 = 1
        CLR    <$1D,X                   ; 8B4A 6f881d  이 프레임에는 아직 쏘지 않음
        LDA    <<-3,X                   ; 8B4D a61d
        ANDA   #$0F                     ; 8B4F 840f
        STA    <$1A,X                   ; 8B51 a7881a  이 프레임 전의 방향, 총 회전에 필요
        LDA    <$17,X                   ; 8B54 a68817
        BEQ    loc_8B6D                 ; 8B57 2714  총이 이미 원하는 방향을 향한다
        LDA    <frame_count             ; 8B59 9618
        ANDA   #$07                     ; 8B5B 8407  8프레임마다 한 단계 돈다
        BNE    loc_8B6D                 ; 8B5D 260e
        DEC    <$17,X                   ; 8B5F 6a8817
        LDA    <$18,X                   ; 8B62 a68818
        ADDA   <$19,X                   ; 8B65 ab8819  각도 32 개 중 하나, 위나 아래로
        ANDA   #$1F                     ; 8B68 841f
        STA    <$18,X                   ; 8B6A a78818
loc_8B6D
        LDU    #player_state_table      ; 8B6D ce8b77
        LDA    <<-$0F,X                 ; 8B70 a611  상태
        LSLA                            ; 8B72 48
        JMP    [A,U]                    ; 8B73 6ed6

* 상태 -1(죽는 중)은 표 바로 앞의 워드. 쓰이지 않음: 이 표를 읽기 전에 $9B54 가 player_st_dying 으로 간다
        FDB    player_st_dying          ; 8B75

* 인덱스: 플레이어 상태 0-4.
player_state_table
        FDB    player_st_stand          ; 8B77
        FDB    player_st_air            ; 8B79
        FDB    player_st_lying          ; 8B7B
        FDB    player_st_water          ; 8B7D
        FDB    player_st_under_water    ; 8B7F

* 상태 4: 잠수, 맞지 않으며, $5F 프레임 뒤나 위를 누르면 올라온다.
player_st_under_water
        LDA    <$1E,X                   ; 8B81 a6881e
        BEQ    loc_8BA8                 ; 8B84 2722  잠수 애니메이션 끝
        DEC    <$1E,X                   ; 8B86 6a881e
        LBNE   player_locked            ; 8B89 10260304  아직 잠수하는 중
        LDA    #$BF                     ; 8B8D 86bf  b6 끔: 맞지 않음. 버그: 옆으로 헤엄치면 곧바로 b6:6414 가 다시 켠다(analysis/bugs/player.md)
        ANDA   <<-$10,X                 ; 8B8F a410
        STA    <<-$10,X                 ; 8B91 a710
        LDA    #$5F                     ; 8B93 865f
        STA    <$2C,X                   ; 8B95 a7882c  숨 95 프레임
        LDA    #$02                     ; 8B98 8602  아래를 본다, 몸이 향한 쪽은 유지
        LDB    <<-3,X                   ; 8B9A e61d
        BPL    loc_8BA0                 ; 8B9C 2a02
        LDA    #$82                     ; 8B9E 8682
loc_8BA0
        STA    <<-3,X                   ; 8BA0 a71d
        JSR    player_anim_body         ; 8BA2 bd9173
        JMP    player_floor_object      ; 8BA5 7e8ebd
loc_8BA8
        DEC    <$2C,X                   ; 8BA8 6a882c  남은 숨: 95 프레임, 그 뒤 저절로 올라온다
        BEQ    loc_8BC8                 ; 8BAB 271b
        LDA    <cur_input               ; 8BAD 9638
        ANDA   #$0F                     ; 8BAF 840f
        LBEQ   player_floor_object      ; 8BB1 10270308  방향 없음: 그대로
        LDU    #input_dir_table         ; 8BB5 ce8e3b
        LDA    A,U                      ; 8BB8 a6c6
        CMPA   #$FF                     ; 8BBA 81ff  불가능한 조합, 예: 왼쪽과 오른쪽
        LBEQ   player_floor_object      ; 8BBC 102702fd
        CMPA   #$02                     ; 8BC0 8102  아래: 저장된 방향으로 이동
        BEQ    loc_8BD9                 ; 8BC2 2715
        CMPA   #$06                     ; 8BC4 8106  위: 물 위로 올라온다
        BNE    loc_8BD9                 ; 8BC6 2611
loc_8BC8
        LDB    #$37                     ; 8BC8 c637  소리: 물
        JSR    sound_request            ; 8BCA bd89a3
        LDA    #$03                     ; 8BCD 8603  상태 3 로 복귀
        STA    <<-$0F,X                 ; 8BCF a711
        LDA    #$40                     ; 8BD1 8640  b6 켬: 다시 맞을 수 있음
        ORA    <<-$10,X                 ; 8BD3 aa10
        STA    <<-$10,X                 ; 8BD5 a710
        BRA    loc_8C29                 ; 8BD7 2050
loc_8BD9
        CMPA   <<-3,X                   ; 8BD9 a11d  전과 같은 방향: 헤엄친다; 새 방향이면 돌기만 한다
        LBEQ   loc_8BE7                 ; 8BDB 10270008
        STA    <<-3,X                   ; 8BDF a71d  새 방향
        JSR    player_anim_body         ; 8BE1 bd9173
        JMP    player_floor_object      ; 8BE4 7e8ebd
loc_8BE7
        LDU    #run_speed_slow          ; 8BE7 ce8e4b  다른 방향으로 스크롤하는 스테이지용 느린 속도
        LDA    <stage_type              ; 8BEA 96d4
        CMPA   #$03                     ; 8BEC 8103  스테이지 유형 3 = 옆으로 스크롤
        BEQ    loc_8BF3                 ; 8BEE 2703
        LDU    #run_speed_fast          ; 8BF0 ce8e5b  실행되는 일 없음: 물은 유형 3인 스테이지 0에만 있다
loc_8BF3
        LDA    <<-3,X                   ; 8BF3 a61d
        LSLA                            ; 8BF5 48  워드 인덱스; b7(향한 쪽)은 밀려 나간다
        LDD    A,U                      ; 8BF6 ecc6
        STD    <<-2,X                   ; 8BF8 ed1e  좌우 속도만
        CLR    ,X                       ; 8BFA 6f84
        CLR    <<1,X                    ; 8BFC 6f01
        JMP    player_move              ; 8BFE 7e9415

* 상태 3: 헤엄. 아래를 누르면 잠수(상태 4), 총을 쓸 수 있다.
player_st_water
        LDA    <$1E,X                   ; 8C01 a6881e
        BEQ    loc_8C3D                 ; 8C04 2737  애니메이션으로 고정되지 않음
        DEC    <$1E,X                   ; 8C06 6a881e
        LBNE   player_locked            ; 8C09 10260284  아직 물에 들어가거나 나오는 중
        LDA    <cur_input               ; 8C0D 9638
        ANDA   #$0F                     ; 8C0F 840f
        BNE    loc_8C43                 ; 8C11 2630
loc_8C13
        LDA    #$04                     ; 8C13 8604  누른 방향 없음: 총은 정면
        LDB    <<-3,X                   ; 8C15 e61d
        BPL    loc_8C1B                 ; 8C17 2a02  방향의 b7이 0 = 오른쪽을 본다
        LDA    #$80                     ; 8C19 8680
loc_8C1B
        CMPA   <<-3,X                   ; 8C1B a11d
        BEQ    loc_8C2C                 ; 8C1D 270d  이미 그렇다
        STA    <<-3,X                   ; 8C1F a71d  새 방향
        ANDA   #$0F                     ; 8C21 840f
        STA    <$15,X                   ; 8C23 a78815  원하는 총 방향
        JSR    player_turn_gun          ; 8C26 bd8e6b
loc_8C29
        JSR    player_anim_body         ; 8C29 bd9173  새 방향의 몸통 그림
loc_8C2C
        CLRA                            ; 8C2C 4f  멈춰 선다
        CLRB                            ; 8C2D 5f
        STD    <<-2,X                   ; 8C2E ed1e
        STD    ,X                       ; 8C30 ed84
        LDA    <cur_input               ; 8C32 9638
        ANDA   #$10                     ; 8C34 8410
        LBNE   player_shoot             ; 8C36 1026118e  버튼 1: 쏘기
        JMP    player_floor_object      ; 8C3A 7e8ebd
loc_8C3D
        LDA    <cur_input               ; 8C3D 9638
        ANDA   #$0F                     ; 8C3F 840f
        BEQ    loc_8C13                 ; 8C41 27d0
loc_8C43
        LDU    #input_dir_table         ; 8C43 ce8e3b
        LDA    A,U                      ; 8C46 a6c6
        CMPA   #$FF                     ; 8C48 81ff
        LBEQ   loc_8CB3                 ; 8C4A 10270065  불가능한 조합
        CMPA   #$06                     ; 8C4E 8106  위
        BEQ    loc_8C6F                 ; 8C50 271d
        LDB    <cur_input               ; 8C52 d638
        ANDB   #$08                     ; 8C54 c408  아래를 누름: 잠수
        BEQ    loc_8C8B                 ; 8C56 2733
        LDB    #$37                     ; 8C58 c637
        JSR    sound_request            ; 8C5A bd89a3
        LDA    #$04                     ; 8C5D 8604
        STA    <<-$0F,X                 ; 8C5F a711  상태 4
        LDA    #$0C                     ; 8C61 860c
        STA    <$1E,X                   ; 8C63 a7881e  잠수 애니메이션은 12 프레임
        LDU    #player_dive             ; 8C66 ce64b0  잠수 애니메이션
        JSR    script_set_body          ; 8C69 bdbe1e
        JMP    player_floor_object      ; 8C6C 7e8ebd
loc_8C6F
        LDB    <<-3,X                   ; 8C6F e61d  위를 겨눔, 향한 쪽 비트는 유지
        BPL    loc_8C75                 ; 8C71 2a02
        LDA    #$86                     ; 8C73 8686  왼쪽을 보면서 위(드묾: 플레이에서 관찰 안 됨)
loc_8C75
        CMPA   <<-3,X                   ; 8C75 a11d  이미 그렇다
        BEQ    loc_8C9C                 ; 8C77 2723
        STA    <<-3,X                   ; 8C79 a71d
        LDA    #$06                     ; 8C7B 8606
        STA    <$15,X                   ; 8C7D a78815  위
        BRA    loc_8C96                 ; 8C80 2014

* 쓰이지 않음: 어느 경로로도 닿지 않는 명령 네 개, $8C43-$8C4A 의 사본
        LDU    #input_dir_table         ; 8C82 ce8e3b
        LDA    A,U                      ; 8C85 a6c6
        CMPA   #$FF                     ; 8C87 81ff
        BEQ    loc_8CB3                 ; 8C89 2728
loc_8C8B
        CMPA   <<-3,X                   ; 8C8B a11d  방향 그대로: 이동만
        BEQ    loc_8C9C                 ; 8C8D 270d
        STA    <<-3,X                   ; 8C8F a71d
        ANDA   #$0F                     ; 8C91 840f
        STA    <$15,X                   ; 8C93 a78815  조준 방향 0-7
loc_8C96
        JSR    player_anim_body         ; 8C96 bd9173
        JSR    player_turn_gun          ; 8C99 bd8e6b  총을 돌리기 시작
loc_8C9C
        LDU    #run_speed_slow          ; 8C9C ce8e4b
        LDA    <stage_type              ; 8C9F 96d4
        CMPA   #$03                     ; 8CA1 8103  스테이지 유형 3 = 옆으로 스크롤
        BEQ    loc_8CA8                 ; 8CA3 2703
        LDU    #run_speed_fast          ; 8CA5 ce8e5b  실행되는 일 없음: 물은 유형 3인 스테이지 0에만 있다
loc_8CA8
        LDA    <<-3,X                   ; 8CA8 a61d
        LSLA                            ; 8CAA 48  방향 x 2
        LDD    A,U                      ; 8CAB ecc6
        STD    <<-2,X                   ; 8CAD ed1e
        CLR    ,X                       ; 8CAF 6f84  상하 이동 없음
        CLR    <<1,X                    ; 8CB1 6f01
loc_8CB3
        LDA    <cur_input               ; 8CB3 9638
        ANDA   #$10                     ; 8CB5 8410
        LBNE   player_shoot             ; 8CB7 1026110d  버튼 1: 쏘기
        JMP    player_move              ; 8CBB 7e9415  이동한 뒤 바닥 검사

* 상태 2: 바닥에 엎드림.
player_st_lying
        LDA    <$1E,X                   ; 8CBE a6881e
        BEQ    loc_8D00                 ; 8CC1 273d
        DEC    <$1E,X                   ; 8CC3 6a881e
        LBNE   player_locked            ; 8CC6 102601c7  자세가 아직 고정됨(방금 쏨)

* 상태 2로 들어간다: 총은 정면, 엎드린 그림.
player_lie_down
        LDA    #$02                     ; 8CCA 8602
        STA    <<-$0F,X                 ; 8CCC a711
        LDB    <stage_type              ; 8CCE d6d4
        BEQ    loc_8CE8                 ; 8CD0 2716  보스 방에는 총을 위로 든 전용 그림이 있다
loc_8CD2
        STA    <$1A,X                   ; 8CD2 a7881a
        JSR    player_anim_body         ; 8CD5 bd9173
        CLRA                            ; 8CD8 4f
        LDB    <<-3,X                   ; 8CD9 e61d
        BMI    loc_8CDF                 ; 8CDB 2b02  왼쪽을 봄: 각도 0
        LDA    #$10                     ; 8CDD 8610  오른쪽을 봄: 각도 $10
loc_8CDF
        STA    <$18,X                   ; 8CDF a78818
        CLR    <$17,X                   ; 8CE2 6f8817  진행 중인 총 회전을 멈춘다
        JMP    player_floor_object      ; 8CE5 7e8ebd
loc_8CE8
        LDB    <$1A,X                   ; 8CE8 e6881a
        CMPB   #$06                     ; 8CEB c106  위를 겨누고 있었다
        BNE    loc_8CD2                 ; 8CED 26e3
        LDU    #player_lying_back       ; 8CEF ce6560  엎드림, 뒤에서 본 모습
        JSR    script_set_body          ; 8CF2 bdbe1e
        LDA    #$18                     ; 8CF5 8618  각도 $18 = 위
        STA    <$18,X                   ; 8CF7 a78818
        CLR    <$17,X                   ; 8CFA 6f8817
        JMP    player_floor_object      ; 8CFD 7e8ebd
loc_8D00
        LDA    <cur_input               ; 8D00 9638
        BITA   #$07                     ; 8D02 8507  왼쪽, 오른쪽 또는 위: 일어선다
        BNE    loc_8D12                 ; 8D04 260c
        BITA   #$08                     ; 8D06 8508
        BEQ    player_stop              ; 8D08 270f  아래를 놓음: 일어선다
        BITA   #$20                     ; 8D0A 8520  아래와 점프: 바닥 아래로 내려간다
        LBNE   player_jump              ; 8D0C 10260379
        BRA    player_stand_fire        ; 8D10 2043
loc_8D12
        CLR    <<-$0F,X                 ; 8D12 6f11  상태 0
        CLR    <cur_input_prev          ; 8D14 0f39  이전 입력을 잊어 방향이 새것으로 처리되게 한다
        JMP    loc_8DA6                 ; 8D16 7e8da6

* 상태 0으로 멈춰 선다: 총은 정면(보스 방, 스테이지 유형 0에서는 위), 몸통과 다리는 선 그림.
player_stop
        CLR    <<-$0F,X                 ; 8D19 6f11
        LDA    <stage_type              ; 8D1B 96d4
        BEQ    loc_8D3F                 ; 8D1D 2720  보스 방: 항상 위를 본다
        LDA    #$04                     ; 8D1F 8604
        LDB    <<-3,X                   ; 8D21 e61d
        BPL    loc_8D27                 ; 8D23 2a02
        LDA    #$80                     ; 8D25 8680  왼쪽을 본다
loc_8D27
        STA    <<-3,X                   ; 8D27 a71d
        ANDA   #$04                     ; 8D29 8404  0 = 왼쪽, 4 = 오른쪽
        STA    <$15,X                   ; 8D2B a78815
        JSR    player_set_gun           ; 8D2E bd8e73  총 각도를 돌리지 않고 바로
        LDU    #player_body_stand       ; 8D31 ce6344  몸통, 서기
        JSR    script_set_body          ; 8D34 bdbe1e
        LDU    #player_legs_stand       ; 8D37 ce6360  다리, 서기
        JSR    script_set_upper         ; 8D3A bdbe0b
        BRA    loc_8D4F                 ; 8D3D 2010
loc_8D3F
        LDA    #$06                     ; 8D3F 8606  위를 본다
        STA    <<-3,X                   ; 8D41 a71d
        STA    <$15,X                   ; 8D43 a78815
        JSR    player_set_gun           ; 8D46 bd8e73
        LDU    #player_stand_back       ; 8D49 ce6600  뒤에서 본 모습, 몸통과 다리가 한 그림
        JSR    script_set_body          ; 8D4C bdbe1e
loc_8D4F
        CLRA                            ; 8D4F 4f  속도 없음
        CLRB                            ; 8D50 5f
        STD    <<-2,X                   ; 8D51 ed1e
        STD    ,X                       ; 8D53 ed84

* 이동 없음: 버튼 1이 눌렸으면 쏘고, 발밑의 바닥을 찾는다.
player_stand_fire
        LDA    <cur_input               ; 8D55 9638
        ANDA   #$10                     ; 8D57 8410
        LBNE   player_shoot             ; 8D59 1026106b
        LDA    <$1F,X                   ; 8D5D a6881f
        LBNE   player_follow_scroll     ; 8D60 1026016f  발판 물체는 스스로 플레이어를 나른다
        LDA    <<-$0C,X                 ; 8D64 a614
        SUBA   <scroll_dy               ; 8D66 90b9  이 프레임의 스크롤 뒤 위치를 본다
        ADDA   #$10                     ; 8D68 8b10  몸의 중간
        LDB    <<-$0A,X                 ; 8D6A e616
        SUBB   <scroll_dx               ; 8D6C d0b8
        ADDB   #$20                     ; 8D6E cb20  발, 32 픽셀 아래
        STD    <tmp54                   ; 8D70 dd54
        JSR    map_type_at              ; 8D72 bdc5a5  발 위치의 맵 코드
        LBNE   player_follow_scroll     ; 8D75 1026015a
        LDD    <tmp54                   ; 8D79 dc54
        JSR    platform_find            ; 8D7B bdcf90  바닥 구실을 하는 적 물체
        LBEQ   player_start_fall        ; 8D7E 10270373  없음: 떨어진다
        JMP    loc_8ECC                 ; 8D82 7e8ecc

* 상태 0: 서기 또는 달리기.
player_st_stand
        LDA    <$1E,X                   ; 8D85 a6881e
        BEQ    loc_8D97                 ; 8D88 270d
        DEC    <$1E,X                   ; 8D8A 6a881e
        LBNE   player_locked            ; 8D8D 10260100  자세가 아직 고정됨, 예: 방금 착지
        LDA    <cur_input               ; 8D91 9638
        CLR    <cur_input_prev          ; 8D93 0f39  고정 끝: 누르고 있는 방향을 새것으로 처리
        BRA    loc_8DA6                 ; 8D95 200f
loc_8D97
        LDD    <cur_input               ; 8D97 dc38
        BITA   #$2F                     ; 8D99 852f
        BNE    loc_8DA6                 ; 8D9B 2609  지금 방향이나 점프 버튼
        ANDB   #$2F                     ; 8D9D c42f
        LBEQ   player_stand_fire        ; 8D9F 1027ffb2  지금도 전에도 없음: 그대로
        JMP    player_stop              ; 8DA3 7e8d19  방금 놓음: 선 그림으로 바꾼다
loc_8DA6
        BITA   #$20                     ; 8DA6 8520
        LBNE   player_jump              ; 8DA8 102602dd  버튼 2: 점프
        ANDA   #$0F                     ; 8DAC 840f
        LBEQ   player_stop              ; 8DAE 1027ff67
        LDU    #input_dir_table         ; 8DB2 ce8e3b  조이스틱 비트 -> 방향
        LDA    A,U                      ; 8DB5 a6c6
        CMPA   #$FF                     ; 8DB7 81ff
        LBEQ   player_stop              ; 8DB9 1027ff5c  불가능한 조합: 선다
        CMPA   #$02                     ; 8DBD 8102
        LBEQ   player_lie_down          ; 8DBF 1027ff07  아래: 엎드린다
        CMPA   #$06                     ; 8DC3 8106  위: 달리기 속도 0, 총만 돈다
        BNE    loc_8DFD                 ; 8DC5 2636
        LDB    <stage_type              ; 8DC7 d6d4
        BEQ    loc_8DF0                 ; 8DC9 2725  보스 방
        LDB    <<-3,X                   ; 8DCB e61d
        BPL    loc_8DD1                 ; 8DCD 2a02
        LDA    #$86                     ; 8DCF 8686  위, 왼쪽을 봄
loc_8DD1
        LDB    <cur_input_prev          ; 8DD1 d639
        ANDB   #$0F                     ; 8DD3 c40f
        BEQ    loc_8DDB                 ; 8DD5 2704  방향을 새로 누름: 다시 그린다
        CMPA   <<-3,X                   ; 8DD7 a11d  그대로: 이동만
        BEQ    loc_8E19                 ; 8DD9 273e
loc_8DDB
        STA    <<-3,X                   ; 8DDB a71d
        LDA    #$06                     ; 8DDD 8606
        STA    <$15,X                   ; 8DDF a78815  위를 겨눔
        LDU    #player_body_up          ; 8DE2 ce6382  몸통, 총은 위로
        JSR    script_set_body          ; 8DE5 bdbe1e
        LDU    #player_legs_up          ; 8DE8 ce639e  다리, 서기
        JSR    script_set_upper         ; 8DEB bdbe0b
        BRA    loc_8E17                 ; 8DEE 2027
loc_8DF0
        STA    <<-3,X                   ; 8DF0 a71d
        STA    <$15,X                   ; 8DF2 a78815
        LDU    #player_stand_back       ; 8DF5 ce6600  뒤에서 본 모습
        JSR    script_set_body          ; 8DF8 bdbe1e
        BRA    loc_8E17                 ; 8DFB 201a
loc_8DFD
        LDB    <cur_input_prev          ; 8DFD d639
        ANDB   #$0F                     ; 8DFF c40f
        BEQ    loc_8E07                 ; 8E01 2704  새로 누름
        CMPA   <<-3,X                   ; 8E03 a11d
        BEQ    loc_8E19                 ; 8E05 2712  그대로: 이동만
loc_8E07
        STA    <<-3,X                   ; 8E07 a71d
        ANDA   #$07                     ; 8E09 8407
        STA    <$15,X                   ; 8E0B a78815  조준 방향
        JSR    player_anim_body         ; 8E0E bd9173
        LDU    #player_legs_run         ; 8E11 ce6024  다리, 달리기
        JSR    script_set_upper         ; 8E14 bdbe0b
loc_8E17
        BSR    player_turn_gun          ; 8E17 8d52  총을 돌린다
loc_8E19
        LDU    #run_speed_slow          ; 8E19 ce8e4b
        LDA    <stage_type              ; 8E1C 96d4
        CMPA   #$03                     ; 8E1E 8103
        BEQ    loc_8E25                 ; 8E20 2703  스테이지 유형 3 = 옆으로 스크롤
        LDU    #run_speed_fast          ; 8E22 ce8e5b  프레임당 1.5 픽셀
loc_8E25
        LDA    <<-3,X                   ; 8E25 a61d
        LSLA                            ; 8E27 48  방향 x 2, b7은 밀려 나간다
        LDD    A,U                      ; 8E28 ecc6
        STD    <<-2,X                   ; 8E2A ed1e
        CLR    ,X                       ; 8E2C 6f84  상하 이동 없음
        CLR    <<1,X                    ; 8E2E 6f01
        LDA    <cur_input               ; 8E30 9638  버튼 1, 이동 여부와 무관
        ANDA   #$10                     ; 8E32 8410
        LBNE   player_shoot             ; 8E34 10260f90  버튼 1: 쏘기
        JMP    player_move              ; 8E38 7e9415

* 조이스틱 4비트(b0 왼쪽, b1 오른쪽, b2 위, b3 아래)에 대한 방향: b0-2 방향 0-7, b7 왼쪽을 봄; $FF = 없음 또는 불가능.
input_dir_table
        FCB    $FF,$80,$04,$FF,$06,$87,$05,$06 ; 8E3B
        FCB    $02,$81,$03,$02,$FF,$80,$04,$FF ; 8E43

* 방향 0-7의 좌우 속도(양수 = 왼쪽): 프레임당 1픽셀, 스테이지 유형 3.
run_speed_slow
        FDB    $0100,$0100,$0000,$FF00  ; 8E4B
        FDB    $FF00,$FF00,$0000,$0100  ; 8E53

* 같음, 프레임당 1.5픽셀, 나머지 모든 스테이지 유형.
run_speed_fast
        FDB    $0180,$0180,$0000,$FE80  ; 8E5B
        FDB    $FE80,$FE80,$0000,$0180  ; 8E63

* 총 각도 +$18 을 방향 +$15 에 맞춘다: 이전 방향의 이웃이면 8프레임짜리 3단계로, 아니면 바로.
player_turn_gun
        LDA    #$06                     ; 8E6B 8606
        STA    IO_BANKSWITCH            ; 8E6D b77000
        JMP    plr_aim_turn             ; 8E70 7e6134

* 총 각도 +$18 = 방향 +$15 x 4로 바로 설정한다.
player_set_gun
        LDA    #$06                     ; 8E73 8606
        STA    IO_BANKSWITCH            ; 8E75 b77000
        JMP    plr_aim_set              ; 8E78 7e6164

* 버튼 1을 눌렀지만 쏘지 못한 경우의 계속: 상태에 따라 이동을 이어 간다.
player_no_shot
        LDA    <<-$0F,X                 ; 8E7B a611
        CMPA   #$01                     ; 8E7D 8101
        LBEQ   player_move              ; 8E7F 10270592  공중: 항상 이동
        CMPA   #$02                     ; 8E83 8102
        BEQ    player_floor_object      ; 8E85 2736  엎드림: 바닥 검사만
        LDA    <cur_input               ; 8E87 9638
        ANDA   #$0F                     ; 8E89 840f
        LBNE   player_move              ; 8E8B 10260586  방향을 누르고 있으면 이동
        BRA    player_floor_object      ; 8E8F 202c

* 자세 타이머 +$1E 가 도는 동안: 달리던 플레이어는 계속 달린다; 총을 쓸 수 있다.
player_locked
        LDA    <<-2,X                   ; 8E91 a61e
        BEQ    player_floor_object      ; 8E93 2728  서 있다
        CLR    ,X                       ; 8E95 6f84
        CLR    <<1,X                    ; 8E97 6f01
        LDA    <cur_input               ; 8E99 9638
        BITA   #$10                     ; 8E9B 8510
        LBEQ   player_move              ; 8E9D 10270574  탄 없음
        ANDA   #$0F                     ; 8EA1 840f
        LBEQ   player_shoot             ; 8EA3 10270f21  방향 없음: 이전 각도로 쏜다
        LDU    #input_dir_table         ; 8EA7 ce8e3b
        LDA    A,U                      ; 8EAA a6c6
        CMPA   #$FF                     ; 8EAC 81ff
        LBEQ   player_shoot             ; 8EAE 10270f16  불가능한 조합: 이전 각도로 쏜다
        ANDA   #$07                     ; 8EB2 8407
        STA    <$15,X                   ; 8EB4 a78815  새 총 방향
        JSR    player_turn_gun          ; 8EB7 bd8e6b
        JMP    player_shoot             ; 8EBA 7e9dc8  쏘기

* 스스로는 움직이지 않음: 바닥 구실을 하는 적 물체를 따라간 뒤 스크롤을 따라간다.
player_floor_object
        LDA    <<-$0C,X                 ; 8EBD a614
        SUBA   <scroll_dy               ; 8EBF 90b9
        ADDA   #$10                     ; 8EC1 8b10  스크롤 뒤 몸의 중간
        LDB    <<-$0A,X                 ; 8EC3 e616
        SUBB   <scroll_dx               ; 8EC5 d0b8
        ADDB   #$20                     ; 8EC7 cb20  발
        JSR    platform_find            ; 8EC9 bdcf90
loc_8ECC
        CMPA   #$04                     ; 8ECC 8104
        BNE    player_follow_scroll     ; 8ECE 2603  4 = 움직이는 바닥
        JSR    floor_moving             ; 8ED0 bd9023  그 속도를 더한다

* 위치에서 이 프레임의 스크롤을 빼고, 왼쪽 경계 $D8 로 제한하고, 애니메이션을 진행한다.
player_follow_scroll
        LDA    <<-$0A,X                 ; 8ED3 a616
        SUBA   <scroll_dx               ; 8ED5 90b8
        STA    <<-$0A,X                 ; 8ED7 a716
        LDA    <<-$0C,X                 ; 8ED9 a614
        SUBA   <scroll_dy               ; 8EDB 90b9
        CMPA   #$D8                     ; 8EDD 81d8  그림의 왼쪽 경계
        BLS    loc_8EE3                 ; 8EDF 2302
        LDA    #$D8                     ; 8EE1 86d8
loc_8EE3
        STA    <<-$0C,X                 ; 8EE3 a714
        JMP    obj_animate              ; 8EE5 7ebe39

* 이동(b6:632E) 뒤: 아래 경계에서 죽음, 그다음 발밑의 맵 코드에 반응한다.
player_after_move
        LDA    <<3,X                    ; 8EE8 a603
        ASRA                            ; 8EEA 47
        LBCS   obj_animate              ; 8EEB 10252f4a  위 경계보다 위: 검사 없음
        LDA    <<-$0A,X                 ; 8EEF a616
        CMPA   #$E0                     ; 8EF1 81e0  $E0 보다 아래 = 그림 밖으로 떨어짐
        BLS    loc_8EFF                 ; 8EF3 230a
        LDA    boss_dead                ; 8EF5 b63b2d
        LBEQ   player_kill              ; 8EF8 10270720  예: 죽는다, 스테이지가 끝난 경우는 제외
        JMP    obj_animate              ; 8EFC 7ebe39
loc_8EFF
        LDA    <$1F,X                   ; 8EFF a6881f
        LBNE   player_on_platform       ; 8F02 1026016d  발판 물체가 나르는 중
player_floor_test
        LDA    <<-$0C,X                 ; 8F06 a614
        ADDA   #$10                     ; 8F08 8b10  몸의 중간
        LDB    <<-$0A,X                 ; 8F0A e616
        ADDB   #$20                     ; 8F0C cb20  발
        STD    <tmp54                   ; 8F0E dd54
        JSR    map_type_at              ; 8F10 bdc5a5
        BNE    loc_8F1A                 ; 8F13 2605  맵이 우선
        LDD    <tmp54                   ; 8F15 dc54
        JSR    platform_find            ; 8F17 bdcf90  아니면 적 물체, 0 = 없음
loc_8F1A
        STA    <$2F,X                   ; 8F1A a7882f  코드를 기억한다
        LSLA                            ; 8F1D 48
        LDU    #floor_code_table        ; 8F1E ce8f23
        JMP    [A,U]                    ; 8F21 6ed6

* 인덱스: 발 위치의 바닥 코드, 유형 맵 $4800 (맵 A)이나 물체에서 온다. 0 빈 곳; 1 턱, 아래에서 통과되고 아래로 내려갈 수 있음; 2 수면(스테이지 0); 3 벽, 옆을 막음; 4 움직이는 발판(물체에서만, $CF90); 5 단, 게임의 어느 맵에도 없음; 6 아래로 내려갈 수 없는 바닥(스테이지 3, 6); 7 블록, 아래에서도 막음(스테이지 6의 격납고 벽뿐, 거리 D18-D27).
* 스테이지별 코드: 0: 1 2 3; 2와 5: 1; 3: 1 3 6; 6: 1 3 6 7; 통로 스테이지 1과 4는 묻지 않는다. 맵과 실행 중인 게임 화면으로 확인함(analysis/pseudocode/02_player.c).
floor_code_table
        FDB    floor_air                ; 8F23
        FDB    floor_solid              ; 8F25
        FDB    floor_water              ; 8F27
        FDB    floor_wall               ; 8F29
        FDB    floor_moving             ; 8F2B
        FDB    floor_step               ; 8F2D
        FDB    floor_bottom             ; 8F2F
        FDB    floor_block              ; 8F31

* 코드 0: 떨어지기 시작.
floor_air
        CLR    <$23,X                   ; 8F33 6f8823  스테이지로 떨어져 들어오다 빈 공중에 이르렀다: 이제부터 바닥이 유효
player_in_air
        LDA    ,X                       ; 8F36 a684
        BMI    loc_8F3C                 ; 8F38 2b02  아직 올라가는 중
        CLR    <<9,X                    ; 8F3A 6f09  내려가는 중: 착지할 수 있다
loc_8F3C
        JSR    obj_animate              ; 8F3C bdbe39
        LDA    <<-$0F,X                 ; 8F3F a611
        CMPA   #$01                     ; 8F41 8101
        BNE    loc_8F46                 ; 8F43 2601  이미 공중
        RTS                             ; 8F45 39
loc_8F46
        LDA    #$01                     ; 8F46 8601
        LDB    <<-3,X                   ; 8F48 e61d  가장자리를 넘어 걸었다: 보는 방향으로 프레임당 1픽셀
        BMI    loc_8F4E                 ; 8F4A 2b02
        LDA    #$FF                     ; 8F4C 86ff
loc_8F4E
        CLRB                            ; 8F4E 5f
        STD    <<-2,X                   ; 8F4F ed1e
        CLRA                            ; 8F51 4f
        STD    ,X                       ; 8F52 ed84  낙하는 속도 0으로 시작

* 회전 애니메이션을 하는 상태 1.
player_fall
        LDA    #$01                     ; 8F54 8601
        STA    <<9,X                    ; 8F56 a709  +9 = 1, 발이 빈 칸 위에 올 때까지 바닥을 무시한다. 단순 낙하에는 버그: 첫 프레임에 되돌아서면 턱을 뚫고 가라앉는다(analysis/bugs/player.md)
        STA    <<-$0F,X                 ; 8F58 a711
        LDU    #player_body_jump        ; 8F5A ce642d  점프 애니메이션, 몸통만
        JMP    script_set_body          ; 8F5D 7ebe1e

* 코드 1, 4, 6: 그 위에 선다. 반응은 상태에 따라 다르다.
floor_solid
        LDU    #floor_solid_table       ; 8F60 ce8f68
        LDA    <<-$0F,X                 ; 8F63 a611
        LSLA                            ; 8F65 48
        JMP    [A,U]                    ; 8F66 6ed6

* 인덱스: 플레이어 상태 0-4.
floor_solid_table
        FDB    obj_animate              ; 8F68
        FDB    player_land              ; 8F6A
        FDB    obj_animate              ; 8F6C
        FDB    player_leave_water       ; 8F6E
        FDB    player_leave_water       ; 8F70

player_land
        LDA    <<9,X                    ; 8F72 a609
        LBNE   obj_animate              ; 8F74 10262ec1  올라가는 중: 아래에서 바닥을 통과한다
        JSR    player_fit_floor         ; 8F78 bd8f90  발을 정확히 바닥에 맞춘다
player_landed
        CLR    <$23,X                   ; 8F7B 6f8823
        CLR    <<-$0F,X                 ; 8F7E 6f11  상태 0
        LDB    #$05                     ; 8F80 c605  소리: 착지
        JSR    sound_request            ; 8F82 bd89a3
        LDA    #$03                     ; 8F85 8603  자세를 3프레임 고정
        STA    <$1E,X                   ; 8F87 a7881e
        LDU    #player_landing          ; 8F8A ce644c  착지 그림
        JMP    script_set_body          ; 8F8D 7ebe1e

* 이전 위치에서 아래로 한 픽셀씩 내려가며 첫 바닥을 찾아 그 위에 선다.
player_fit_floor
        LDA    <$1F,X                   ; 8F90 a6881f
        BNE    loc_8FB5                 ; 8F93 2620  발판 물체에서는 하지 않음
        LDA    <<-$0C,X                 ; 8F95 a614
        ADDA   #$10                     ; 8F97 8b10
        LDB    <<7,X                    ; 8F99 e607  이동 전의 위치 바이트
        INCB                            ; 8F9B 5c
        STB    <<7,X                    ; 8F9C e707
        ADDB   #$1F                     ; 8F9E cb1f  32 픽셀 아래 = 발
        STD    <tmp54                   ; 8FA0 dd54
        JSR    map_type_at              ; 8FA2 bdc5a5
        BNE    loc_8FAE                 ; 8FA5 2607  맵 바닥을 찾음
        LDD    <tmp54                   ; 8FA7 dc54
        JSR    platform_find            ; 8FA9 bdcf90
        BEQ    player_fit_floor         ; 8FAC 27e2  아직 없음: 다음 픽셀
loc_8FAE
        LDA    <<7,X                    ; 8FAE a607
        CLRB                            ; 8FB0 5f
        SUBD   <scroll_dx               ; 8FB1 93b8  이 프레임의 스크롤을 한 워드 dx:dy로 뺀다: 좌우 스크롤은 소수부에 들어가 발이 1픽셀 높게 선다(측정함)
        STD    <<-$0A,X                 ; 8FB3 ed16
loc_8FB5
        RTS                             ; 8FB5 39

* 헤엄치는 플레이어 밑의 바닥: 올라온다, 29 프레임.
player_leave_water
        LDB    #$37                     ; 8FB6 c637  소리: 물
        JSR    sound_request            ; 8FB8 bd89a3
        CLR    <<-$0F,X                 ; 8FBB 6f11  상태 0
        LDA    #$1D                     ; 8FBD 861d
        STA    <$1E,X                   ; 8FBF a7881e
        LDU    #player_climb_out        ; 8FC2 ce6489  올라오는 애니메이션
        JMP    script_set_body          ; 8FC5 7ebe1e

* 코드 2: 물.
floor_water
        LDA    boss_dead                ; 8FC8 b63b2d
        BNE    loc_8FFA                 ; 8FCB 262d  스테이지 끝남: 헤엄치지 않고 뛰어넘는다
        LDU    #floor_water_table       ; 8FCD ce8fd5
        LDA    <<-$0F,X                 ; 8FD0 a611
        LSLA                            ; 8FD2 48
        JMP    [A,U]                    ; 8FD3 6ed6

* 인덱스: 플레이어 상태 0-4.
floor_water_table
        FDB    player_enter_water       ; 8FD5
        FDB    player_fall_in_water     ; 8FD7
        FDB    player_water_nop         ; 8FD9
        FDB    obj_animate              ; 8FDB
        FDB    obj_animate              ; 8FDD

player_fall_in_water
        JSR    player_fit_floor         ; 8FDF bd8f90  수면이 정확히 발 위치
        CLR    <$23,X                   ; 8FE2 6f8823

* 상태 3으로 바꾼다, 12 프레임 동안 물보라.
player_enter_water
        LDB    #$37                     ; 8FE5 c637  소리: 물
        JSR    sound_request            ; 8FE7 bd89a3
        LDA    #$03                     ; 8FEA 8603
        STA    <<-$0F,X                 ; 8FEC a711  상태 3
        LDA    #$0C                     ; 8FEE 860c
        STA    <$1E,X                   ; 8FF0 a7881e
        LDU    #player_splash           ; 8FF3 ce6471  물보라 애니메이션
        JMP    script_set_body          ; 8FF6 7ebe1e

* 물 위에서 상태 2(엎드림): 실행되는 일 없음, 거기서는 아무도 엎드릴 수 없다.
player_water_nop
        RTS                             ; 8FF9 39
loc_8FFA
        LDA    <<-$0F,X                 ; 8FFA a611
        CMPA   #$01                     ; 8FFC 8101
        BEQ    floor_step               ; 8FFE 2732  점프 중: 코드 5처럼
        LDD    #$FF00                   ; 9000 ccff00  오른쪽으로 뛰어내린다: 옆으로 1픽셀, 위로 2픽셀
        STD    <<-2,X                   ; 9003 ed1e
        LDA    #$FE                     ; 9005 86fe
        STD    ,X                       ; 9007 ed84
        LDA    #$01                     ; 9009 8601
        STA    <<-$0F,X                 ; 900B a711
        LDU    #player_body_jump        ; 900D ce642d  점프 애니메이션
        JMP    script_set_body          ; 9010 7ebe1e

* 코드 3: 벽. 좌우 이동을 되돌리고 다시 검사한다.
* 버그, 증명됨: 검사가 제한 없이 되풀이된다. 위에서 벽 속으로 가라앉으면 이전 위치도 벽이다: 워치독이 기계를 리셋할 때까지 무한 반복(스테이지 6, 거리 2F8 에서 관찰; analysis/bugs/player.md).
floor_wall
        LDA    <$23,X                   ; 9013 a68823
        LBNE   player_in_air            ; 9016 1026ff1c  아직 스테이지로 떨어져 들어오는 중
        LDD    <<6,X                    ; 901A ec06  이전 좌우 위치(이전 높이 바이트가 소수부가 된다)
        SUBA   <scroll_dy               ; 901C 90b9  스크롤을 뺀다
        STD    <<-$0C,X                 ; 901E ed14
        JMP    player_floor_test        ; 9020 7e8f06

* 코드 4: 움직이는 바닥. $10A6 / $10A4 = $CF90 이 찾은 물체의 속도 워드.
floor_moving
        LDD    <<-$0C,X                 ; 9023 ec14
        ADDD   <tmpa6                   ; 9025 d3a6  좌우
        STD    <<-$0C,X                 ; 9027 ed14
        LDD    <<-$0A,X                 ; 9029 ec16
        ADDD   <tmpa4                   ; 902B d3a4  높이
        STD    <<-$0A,X                 ; 902D ed16
        JMP    floor_solid              ; 902F 7e8f60  그 뒤는 보통 바닥처럼

* 코드 5: 올라가는 중이 아니면 좌우 이동을 되돌리고 다시 검사한다, 많아야 한 번(+$34). 플레이 영역에 이 코드가 있는 맵은 없다; $8FFE 에서만 온다(스테이지를 깬 뒤 물로 점프).
floor_step
        LDA    <<9,X                    ; 9032 a609
        LBNE   obj_animate              ; 9034 10262e01  올라가는 중: 무시
        LDD    <<6,X                    ; 9038 ec06  이전 좌우 위치
        SUBA   <scroll_dy               ; 903A 90b9
        STD    <<-$0C,X                 ; 903C ed14
        LDA    <$34,X                   ; 903E a68834
        BNE    loc_9049                 ; 9041 2606  두 번째: 포기
        INC    <$34,X                   ; 9043 6c8834
        JMP    player_floor_test        ; 9046 7e8f06  한 번 더 검사
loc_9049
        CLR    <$34,X                   ; 9049 6f8834
        JMP    obj_animate              ; 904C 7ebe39

* 코드 6: 아래로 내려갈 수 없는 바닥.
floor_bottom
        LDA    #$01                     ; 904F 8601
        STA    <$21,X                   ; 9051 a78821
        JMP    floor_solid              ; 9054 7e8f60

* 코드 7: 단단한 블록. 좌우 이동을 되돌리고, 올라가는 중이면 상하 이동도 되돌린다. 스테이지 6의 거리 DA3 에서 관찰: 격납고 벽에 대고 점프하면 거기서 멈춘다.
floor_block
        LDA    <$23,X                   ; 9057 a68823
        LBNE   player_in_air            ; 905A 1026fed8  아직 스테이지로 떨어져 들어오는 중
        LDD    <<6,X                    ; 905E ec06
        SUBA   <scroll_dy               ; 9060 90b9
        STD    <<-$0C,X                 ; 9062 ed14
        LDA    ,X                       ; 9064 a684
        LBPL   player_floor_test        ; 9066 102afe9c  떨어지는 중이거나 서 있음: 다시 검사
        LDD    <<7,X                    ; 906A ec07  이전 높이
        SUBA   <scroll_dx               ; 906C 90b8
        STD    <<-$0A,X                 ; 906E ed16
        JMP    player_floor_test        ; 9070 7e8f06

* 발판 물체 위에 서 있음(+$1F, $AFC1 이 설정).
player_on_platform
        LDA    <<-$0F,X                 ; 9073 a611
        BEQ    loc_907C                 ; 9075 2705  이미 서 있다
        CLR    <<-$0F,X                 ; 9077 6f11
        JMP    player_landed            ; 9079 7e8f7b  착지 소리와 그림
loc_907C
        LDA    <<-$0C,X                 ; 907C a614
        CMPA   #$D8                     ; 907E 81d8  왼쪽 경계
        BLS    loc_9086                 ; 9080 2304
        LDA    #$D8                     ; 9082 86d8
        STA    <<-$0C,X                 ; 9084 a714
loc_9086
        JMP    obj_animate              ; 9086 7ebe39

* 버튼 2. 아래만 함께 누르면: 바닥 아래로 내려간다. 아니면 점프: 프레임당 위로 4픽셀, 옆으로 1픽셀.
player_jump
        LDA    <cur_input               ; 9089 9638
        BITA   #$07                     ; 908B 8507  왼쪽, 오른쪽 또는 위를 누름: 보통 점프
        BNE    loc_9093                 ; 908D 2604
        ANDA   #$08                     ; 908F 8408
        BNE    player_drop              ; 9091 264e  아래만
loc_9093
        LDU    #jump_speed_table        ; 9093 ce90dd
        LDA    <cur_input               ; 9096 9638
        ANDA   #$03                     ; 9098 8403  왼쪽 / 오른쪽 비트
        LDA    A,U                      ; 909A a6c6
        CLRB                            ; 909C 5f
        STD    <<-2,X                   ; 909D ed1e  좌우 속도
        LDD    #$FC00                   ; 909F ccfc00  위로 속도, -4.0
        STD    ,X                       ; 90A2 ed84
        LDA    <<5,X                    ; 90A4 a605
        ANDA   #$40                     ; 90A6 8440  참이 되는 일 없음: 무기 바이트의 b6 = 점프 속도 -5.0, 높이 66 대신 102 픽셀(강제로 켜서 측정함). 설정하는 아이템 없음: $F4E7 의 내용은 20 02 04 0A 14 80
        BEQ    loc_90AC                 ; 90A8 2702
        DEC    ,X                       ; 90AA 6a84
loc_90AC
        LDA    <cur_input               ; 90AC 9638
        ANDA   #$0F                     ; 90AE 840f
        BEQ    loc_90C7                 ; 90B0 2715  방향 없음: 보는 쪽 유지
        LDU    #input_dir_table         ; 90B2 ce8e3b
        LDA    A,U                      ; 90B5 a6c6
        CMPA   #$FF                     ; 90B7 81ff
        BEQ    loc_90C7                 ; 90B9 270c
        CMPA   #$06                     ; 90BB 8106  위: 향한 쪽 비트를 유지
        BNE    loc_90C5                 ; 90BD 2606
        LDB    <<-3,X                   ; 90BF e61d
        BPL    loc_90C5                 ; 90C1 2a02
        LDA    #$86                     ; 90C3 8686
loc_90C5
        STA    <<-3,X                   ; 90C5 a71d
loc_90C7
        CLRA                            ; 90C7 4f
        STA    <$1F,X                   ; 90C8 a7881f  발판에서 벗어남
        STA    <$4E,X                   ; 90CB a7884e  발판 포인터를 잊는다
        STA    <$4F,X                   ; 90CE a7884f
        LDA    #$01                     ; 90D1 8601
        STA    <<9,X                    ; 90D3 a709  올라가는 중: 바닥은 무시
        STA    <<-$0F,X                 ; 90D5 a711  상태 1
        JSR    player_anim_body         ; 90D7 bd9173
        JMP    player_move              ; 90DA 7e9415

* 좌우 속도의 상위 바이트; 인덱스 = 왼쪽 / 오른쪽 비트.
jump_speed_table
        FCB    $00,$01,$FF,$00          ; 90DD
player_drop
        LDA    <$21,X                   ; 90E1 a68821
        LBNE   player_lie_down          ; 90E4 1026fbe2  여기서는 내려갈 수 없음: 엎드린다
        LDA    <$1F,X                   ; 90E8 a6881f
        LBNE   player_lie_down          ; 90EB 1026fbdb  발판 물체: 엎드린다
        LDA    <<-$0A,X                 ; 90EF a616
        ADDA   #$10                     ; 90F1 8b10  다시 찾지 않도록 바닥 속으로 옮긴다
        STA    <<-$0A,X                 ; 90F3 a716

* 선 자세에서 곧장 아래로 떨어진다.
player_start_fall
        CLRA                            ; 90F5 4f
        CLRB                            ; 90F6 5f
        STD    <<-2,X                   ; 90F7 ed1e
        STD    ,X                       ; 90F9 ed84
        JSR    player_fall              ; 90FB bd8f54
        JMP    player_floor_object      ; 90FE 7e8ebd

* 상태 1: 점프 또는 낙하. 공중에서 방향을 바꿀 수 있다.
player_st_air
        LDA    <cur_input               ; 9101 9638
        ANDA   #$0F                     ; 9103 840f
        BEQ    loc_9147                 ; 9105 2740  방향 없음: 속도 유지
        LDU    #input_dir_table         ; 9107 ce8e3b
        LDA    A,U                      ; 910A a6c6
        CMPA   #$FF                     ; 910C 81ff
        BEQ    loc_9147                 ; 910E 2737
        CMPA   #$02                     ; 9110 8102
        BEQ    loc_9118                 ; 9112 2704  아래
        CMPA   #$06                     ; 9114 8106
        BNE    loc_9120                 ; 9116 2608  위
loc_9118
        LDB    <<-3,X                   ; 9118 e61d
        ANDB   #$80                     ; 911A c480  위와 아래는 몸이 향한 쪽을 유지한다
        STB    <tmp54                   ; 911C d754
        ORA    <tmp54                   ; 911E 9a54
loc_9120
        LDB    <cur_input_prev          ; 9120 d639
        ANDB   #$0F                     ; 9122 c40f
        BEQ    loc_912A                 ; 9124 2704  새로 누름
        CMPA   <<-3,X                   ; 9126 a11d
        BEQ    loc_9134                 ; 9128 270a  그대로
loc_912A
        STA    <<-3,X                   ; 912A a71d
        ANDA   #$07                     ; 912C 8407
        STA    <$15,X                   ; 912E a78815  총 방향
        JSR    player_turn_gun          ; 9131 bd8e6b
loc_9134
        LDU    #run_speed_slow          ; 9134 ce8e4b
        LDA    <stage_type              ; 9137 96d4
        CMPA   #$03                     ; 9139 8103  스테이지 유형 3 = 옆으로 스크롤
        BEQ    loc_9140                 ; 913B 2703
        LDU    #run_speed_fast          ; 913D ce8e5b  프레임당 1.5 픽셀
loc_9140
        LDA    <<-3,X                   ; 9140 a61d
        LSLA                            ; 9142 48
        LDD    A,U                      ; 9143 ecc6
        STD    <<-2,X                   ; 9145 ed1e  좌우 속도는 바로 적용, 관성 없음
loc_9147
        LDD    #$0020                   ; 9147 cc0020  중력: 프레임당 1/8픽셀
        ADDD   ,X                       ; 914A e384
        CMPA   #$08                     ; 914C 8108  한계는 프레임당 8픽셀
        BEQ    loc_9152                 ; 914E 2702
        STD    ,X                       ; 9150 ed84
loc_9152
        LDA    <cur_input               ; 9152 9638
        ANDA   #$10                     ; 9154 8410
        LBEQ   player_move              ; 9156 102702bb  탄 없음
        LDA    <$18,X                   ; 915A a68818
        CMPA   #$11                     ; 915D 8111  총이 위를 향하고(각도가 $11 보다 큼) 플레이어가 위 경계에 있음: 쏘지 않음
        BLS    loc_9169                 ; 915F 2308
        LDA    <<-$0A,X                 ; 9161 a616
        CMPA   #$15                     ; 9163 8115
        LBLS   player_move              ; 9165 102302ac  위 경계에 너무 가깝다
loc_9169
        LDA    <<3,X                    ; 9169 a603
        ASRA                            ; 916B 47
        LBCS   player_move              ; 916C 102502a5  몸이 그림 밖: 쏘지 않음
        JMP    player_shoot             ; 9170 7e9dc8

* bA:6000 의 표에서 플레이어, 상태, 무기에 맞는 몸통 그림. 기록 포인터: [플레이어] -> [상태] -> [무기 & 6] -> 스크립트.
player_anim_body
        LDU    #player_body_by_state    ; 9173 ce6000
        JMP    player_set_body          ; 9176 7ebddd

* 높이 $AF 아래에서 +$21 = 1, 거기 바닥에서는 아래로 내려갈 수 없다.
player_bottom_flag
        LDA    #$06                     ; 9179 8606
        STA    IO_BANKSWITCH            ; 917B b77000
        JMP    plr_check_low            ; 917E 7e6172

* 주운 아이템(+$22)을 적용하고, 레이저 빔을 이어 가고, 배리어를 진행한다. 값: $20 "R" 빠른 탄(추가), $02 레이저, $04 기관총, $0A 스프레드, $14 파이어(종류를 교체), $80 배리어(추가).
player_items
        LDA    <$22,X                   ; 9181 a68822
        LBEQ   loc_91BC                 ; 9184 10270034  주운 것 없음
        LDB    #$35                     ; 9188 c635  소리: 아이템
        JSR    sound_request            ; 918A bd89a3
        LDA    <$22,X                   ; 918D a68822
        BITA   #$1F                     ; 9190 851f  b0-4 = 새 무기
        BNE    loc_91A2                 ; 9192 260e
        BITA   #$80                     ; 9194 8580  b7 = 배리어: 시간 $FF = 시작
        BEQ    loc_919C                 ; 9196 2704
        LDB    #$FF                     ; 9198 c6ff  b6:6220 의 시작값
        STB    <<$0A,X                  ; 919A e70a
loc_919C
        ORA    <<5,X                    ; 919C aa05  b5 빠른 탄 / b7 배리어: 무기에 더한다
        STA    <<5,X                    ; 919E a705
        BRA    loc_91B9                 ; 91A0 2017
loc_91A2
        LDB    <<5,X                    ; 91A2 e605  새 무기, 추가 기능 b5-b7은 유지
        ANDB   #$E0                     ; 91A4 c4e0
        STB    <<5,X                    ; 91A6 e705
        ORA    <<5,X                    ; 91A8 aa05
        STA    <<5,X                    ; 91AA a705
        LDA    boss_dead                ; 91AC b63b2d
        BNE    loc_91B9                 ; 91AF 2608  스테이지 끝: 새 그림 없음
        LDA    <<-$0F,X                 ; 91B1 a611
        ANDA   #$05                     ; 91B3 8405  상태 0과 2만
        BNE    loc_91B9                 ; 91B5 2602
        BSR    player_redraw            ; 91B7 8d08  새 총을 든 그림
loc_91B9
        CLR    <$22,X                   ; 91B9 6f8822
loc_91BC
        BSR    laser_extend             ; 91BC 8d55  레이저 빔
        JMP    player_barrier           ; 91BE 7e9405

* 무기가 바뀐 뒤 누르고 있는 방향에 맞는 새 몸통과 다리 그림.
player_redraw
        LDA    <$2D,X                   ; 91C1 a6882d
        BNE    loc_91F8                 ; 91C4 2632  통로 스테이지
        LDA    <cur_input               ; 91C6 9638
        BITA   #$0F                     ; 91C8 850f
        BEQ    loc_91EB                 ; 91CA 271f
        ANDA   #$0B                     ; 91CC 840b  왼쪽, 오른쪽 또는 아래
        BEQ    loc_91DE                 ; 91CE 270e
        JSR    player_anim_body         ; 91D0 bd9173
        LDA    <<-$0F,X                 ; 91D3 a611
        BNE    loc_9212                 ; 91D5 263b  엎드림: 다리 없음
        LDU    #player_legs_run         ; 91D7 ce6024  다리, 달리기
        JSR    script_set_upper         ; 91DA bdbe0b
        RTS                             ; 91DD 39
loc_91DE
        LDU    #player_body_up          ; 91DE ce6382  몸통, 총은 위로
        JSR    script_set_body          ; 91E1 bdbe1e
        LDU    #player_legs_up          ; 91E4 ce639e  다리, 서기
        JSR    script_set_upper         ; 91E7 bdbe0b
        RTS                             ; 91EA 39
loc_91EB
        LDU    #player_body_stand       ; 91EB ce6344  몸통, 서기
        JSR    script_set_body          ; 91EE bdbe1e
        LDU    #player_legs_stand       ; 91F1 ce6360  다리, 서기
        JSR    script_set_upper         ; 91F4 bdbe0b
        RTS                             ; 91F7 39
loc_91F8
        LDA    <cur_input               ; 91F8 9638
        ANDA   #$0B                     ; 91FA 840b
        BEQ    loc_920C                 ; 91FC 270e
        JSR    corridor_anim_body       ; 91FE bd98e3
        LDA    <<-$0F,X                 ; 9201 a611
        BNE    loc_9212                 ; 9203 260d
        LDU    #player_legs_run         ; 9205 ce6024  다리, 달리기
        JSR    script_set_upper         ; 9208 bdbe0b
        RTS                             ; 920B 39
loc_920C
        LDU    #player_stand_back       ; 920C ce6600  통로: 뒤에서 본 모습
        JSR    script_set_body          ; 920F bdbe1e
loc_9212
        RTS                             ; 9212 39

* 레이저: 첫 탄 기록이 +2에서 빔 길이를 센다; 두 프레임마다 뒤에 마디가 하나씩 붙는다.
laser_extend
        LDA    <<5,X                    ; 9213 a605
        ANDA   #$1F                     ; 9215 841f
        CMPA   #$02                     ; 9217 8102
        BEQ    loc_9220                 ; 9219 2705  레이저
        RTS                             ; 921B 39

* 플레이어 0 / 1의 첫 탄 기록.
laser_shot_ptrs
        FDB    p1_shots                 ; 921C
        FDB    p2_shots                 ; 921E
loc_9220
        LDY    #laser_shot_ptrs         ; 9220 108e921c
        LDA    <<-$0D,X                 ; 9224 a613
        LSLA                            ; 9226 48  플레이어 번호 x 2
        LDY    A,Y                      ; 9227 10aea6
        LDA    <<2,Y                    ; 922A a622
        BEQ    loc_9247                 ; 922C 2719  빔 완성
        DEC    <<2,Y                    ; 922E 6a22
        LDA    <<2,Y                    ; 9230 a622
        ANDA   #$01                     ; 9232 8401  두 프레임마다
        BNE    loc_9247                 ; 9234 2611
        TFR    Y,U                      ; 9236 1f23  U가 나머지 탄 기록을 훑는다
        LDA    #$08                     ; 9238 8608  나머지 기록 8개
        STA    <tmp56                   ; 923A 9756
loc_923C
        LEAU   <$18,U                   ; 923C 33c818
        LDA    <<-$10,U                 ; 923F a650
        BPL    laser_add_segment        ; 9241 2a05  빈 기록
        DEC    <tmp56                   ; 9243 0a56
        BNE    loc_923C                 ; 9245 26f5
loc_9247
        RTS                             ; 9247 39
laser_add_segment
        LDA    #$06                     ; 9248 8606
        STA    IO_BANKSWITCH            ; 924A b77000
        JSR    shot_beam_copy           ; 924D bd6189  빔 시작점의 위치, 속도, 방향을 복사
        PSHS   U,Y,X                    ; 9250 3470  애니메이션 호출에는 X가 탄을 가리켜야 한다
        LDA    <$2D,X                   ; 9252 a6882d
        BNE    loc_9265                 ; 9255 260e  통로 스테이지
        TFR    U,X                      ; 9257 1f31
        LDU    #pshot_laser_mid_pics    ; 9259 ce6714  빔 마디, 보통 스테이지
        LDA    <<2,Y                    ; 925C a622
        BNE    loc_9271                 ; 925E 2611
        LDU    #pshot_laser_end_pics    ; 9260 ce6732  빔의 끝
        BRA    loc_9271                 ; 9263 200c
loc_9265
        TFR    U,X                      ; 9265 1f31
        LDU    #cpshot_laser_mid_pics   ; 9267 ce6792  빔 마디, 통로
        LDA    <<2,Y                    ; 926A a622
        BNE    loc_9271                 ; 926C 2603
        LDU    #cpshot_laser_end_pics   ; 926E ce67b0  빔의 끝
loc_9271
        JSR    script_set_by_dir        ; 9271 bdbe41  방향별 그림
        PULS   X,Y,U                    ; 9274 3570
        RTS                             ; 9276 39
