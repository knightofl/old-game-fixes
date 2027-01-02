* enemy_common - 시작 주소 $CD01
* 배치형 적(포대, 벽, 보스)의 공통 루틴: 생성, 이동, 피격, 폭발.

* 매 프레임: 새 적을 배치한 뒤 적 슬롯 38 개를 모두 실행한다.
* 이 파일의 좌표: x = 바이트 -$0D b0 / -$0C = 칩 y = 모니터 가로, 오른쪽 끝이 0이고 왼쪽으로 커진다.
* y = 바이트 +3 b0 / -$0A = 칩 x = 모니터 세로, 아래로 커진다. x는 scroll_y, y는 scroll_x 를 따른다.
enemy_update
        LDU    #enemy_list_ptrs         ; CD01 cefcf4  스테이지의 적 목록. 항목 7개, 스테이지 7은 목록이 없고 그 종류는 아무것도 배치하지 않는다
        LDA    <stage                   ; CD04 96c6
        LSLA                            ; CD06 48
        LDU    A,U                      ; CD07 eec6
        STU    <tmpac                   ; CD09 dfac  배치 루틴의 루프용으로 보존
        LDY    #enemy_place_table       ; CD0B 108ef34c
        LDA    <stage_type              ; CD0F 96d4
        LSLA                            ; CD11 48
        JSR    [A,Y]                    ; CD12 adb6  스테이지 종류의 배치 루틴
        CLR    enemy_color_done         ; CD14 7f3b16  공용 색 순환을 다시 진행할 수 있다
        LDX    #enemies                 ; CD17 8e19c0  첫 적 슬롯
loc_CD1A
        LDA    <<-$10,X                 ; CD1A a610  0 = 빈 슬롯
        BEQ    loc_CD36                 ; CD1C 2718
        LDB    <<-$0E,X                 ; CD1E e612  상태 0: 이번 프레임에 만들어져 이미 제자리에 있다
        BEQ    loc_CD25                 ; CD20 2703
        JSR    enemy_scroll             ; CD22 bdcfe1  배경과 함께 옮긴다
loc_CD25
        LDU    #enemy_handler_table     ; CD25 cefa6d
        CLRA                            ; CD28 4f
        LDB    <<-$0F,X                 ; CD29 e611  유형
        LSLB                            ; CD2B 58
        LEAU   D,U                      ; CD2C 33cb
        LDB    <<-$0E,X                 ; CD2E e612  처리기 점프 표용 상태 * 2, 부호 있음
        LSLB                            ; CD30 58
        JSR    [,U]                     ; CD31 add4  처리기, X를 유지해야 한다
        JSR    enemy_finish             ; CD33 bdcfed  다른 부분들을 놓는다. 이후 X = 이 적의 마지막 슬롯
loc_CD36
        LEAX   <$18,X                   ; CD36 308818
        CMPX   #$1D50                   ; CD39 8c1d50  슬롯 38 개의 끝
        BNE    loc_CD1A                 ; CD3C 26dc
        CLR    player_died              ; CD3E 7f3b0c  $9488 의 이벤트 플래그, 한 프레임 동안 유효
        RTS                             ; CD41 39

* 스테이지 종류 0(고정 화면): 화면이 시작될 때 목록(종류, x, y, 끝은 $FF)의 적을 모두 만든다.
place_screen
        LDA    still_stage_new          ; CD42 b63b19  고정 화면 스테이지가 시작될 때 $C06D 에서 설정
        BNE    loc_CD48                 ; CD45 2601
        RTS                             ; CD47 39
loc_CD48
        CLR    still_stage_new          ; CD48 7f3b19
loc_CD4B
        CLRA                            ; CD4B 4f  상위 바이트 0: 화면 안
        LDB    <<1,U                    ; CD4C e641  x
        STD    spawn_x                  ; CD4E fd3b02
        LDB    <<2,U                    ; CD51 e642  y
        STD    spawn_y                  ; CD53 fd3b04
        LDY    #enemy_layouts           ; CD56 108efaf3  종류별 배치
        LDA    ,U                       ; CD5A a6c4  유형
        LDB    A,Y                      ; CD5C e6a6
        STD    spawn_type               ; CD5E fd3b06  spawn_type 과 spawn_layout
        JSR    enemy_spawn              ; CD61 bdce22
        BCS    loc_CD67                 ; CD64 2501  캐리 = 만들어짐
        RTS                             ; CD66 39  빈 슬롯 없음: 목록의 나머지를 잃는다. 그런 일은 없다: 목록에는 슬롯 26 개 중 18 개(스테이지 2)와 14 개(스테이지 5)가 필요하고 그때는 모두 비어 있다
loc_CD67
        LEAU   <<3,U                    ; CD67 3343  다음 항목
        LDA    ,U                       ; CD69 a6c4
        INCA                            ; CD6B 4c  $FF 가 목록을 끝낸다
        BNE    loc_CD4B                 ; CD6C 26dd
        RTS                             ; CD6E 39

* 스테이지 종류 1(모니터 세로로 스크롤): 거리에 도달한 적을 만든다. 항목: 거리 워드, x, 종류.
place_scroll_x
        CLRA                            ; CD6F 4f
        LDB    spawn_list_pos           ; CD70 f63b00  다음 항목의 번호
        LSLB                            ; CD73 58  * 4바이트
        ROLA                            ; CD74 49
        LSLB                            ; CD75 58
        ROLA                            ; CD76 49
        LEAU   D,U                      ; CD77 33cb
        LDD    ,U                       ; CD79 ecc4
        SUBD   #$0058                   ; CD7B 830058  위치에 도달하기 $58 픽셀 전
        STD    <tmpa4                   ; CD7E dda4
        LDD    <scroll_x_dist           ; CD80 dcb4
        SUBD   <tmpa4                   ; CD82 93a4  그 뒤로 지난 픽셀
        BCC    loc_CD87                 ; CD84 2401  도달함. 끝 표시 $FFFF 에는 결코 도달하지 않는다
        RTS                             ; CD86 39
loc_CD87
        ADDD   #$01A0                   ; CD87 c301a0  y = -$60 (화면 위) + 그 뒤로 지난 픽셀
        ANDA   #$01                     ; CD8A 8401  9비트
        STD    spawn_y                  ; CD8C fd3b04
        CLRA                            ; CD8F 4f
        LDB    <<2,U                    ; CD90 e642  x
        STD    spawn_x                  ; CD92 fd3b02
        LDY    #enemy_layouts           ; CD95 108efaf3  종류별 배치
        LDA    <<3,U                    ; CD99 a643  유형
        LDB    A,Y                      ; CD9B e6a6
        STD    spawn_type               ; CD9D fd3b06
        JSR    enemy_spawn              ; CDA0 bdce22
        BCS    loc_CDA6                 ; CDA3 2501  만들었음
        RTS                             ; CDA5 39  빈 슬롯 없음: 다음 프레임에 다시 시도. 관찰된 적 없음, 슬롯 26 개 중 최대 20 개가 쓰였다
loc_CDA6
        INC    spawn_list_pos           ; CDA6 7c3b00  항목 완료, 다음 항목을 본다
        LDU    <tmpac                   ; CDA9 deac
        BRA    place_scroll_x           ; CDAB 20c2

* 스테이지 종류 3(모니터 가로로 스크롤): scroll_y 로 같은 일을 한다. 항목: 거리 워드, y, 종류.
place_scroll_y
        CLRA                            ; CDAD 4f
        LDB    spawn_list_pos           ; CDAE f63b00  다음 항목의 번호
        LSLB                            ; CDB1 58  * 4바이트
        ROLA                            ; CDB2 49
        LSLB                            ; CDB3 58
        ROLA                            ; CDB4 49
        LEAU   D,U                      ; CDB5 33cb
        LDD    ,U                       ; CDB7 ecc4
        SUBD   #$0058                   ; CDB9 830058  $58 픽셀 일찍
        STD    <tmpa4                   ; CDBC dda4
        LDD    <scroll_y_dist           ; CDBE dcb0
        SUBD   <tmpa4                   ; CDC0 93a4
        BCC    loc_CDC5                 ; CDC2 2401  도달함
        RTS                             ; CDC4 39
loc_CDC5
        ADDD   #$01B0                   ; CDC5 c301b0  x = -$50 (오른쪽 끝 너머) + 그 뒤로 지난 픽셀
        ANDA   #$01                     ; CDC8 8401
        STD    spawn_x                  ; CDCA fd3b02
        CLRA                            ; CDCD 4f
        LDB    <<2,U                    ; CDCE e642  y
        STD    spawn_y                  ; CDD0 fd3b04
        LDY    #enemy_layouts           ; CDD3 108efaf3  종류별 배치
        LDA    <<3,U                    ; CDD7 a643  유형
        LDB    A,Y                      ; CDD9 e6a6
        STD    spawn_type               ; CDDB fd3b06
        JSR    enemy_spawn              ; CDDE bdce22
        BCS    loc_CDE4                 ; CDE1 2501
        RTS                             ; CDE3 39  빈 슬롯 없음: 다음 프레임에 다시 시도
loc_CDE4
        INC    spawn_list_pos           ; CDE4 7c3b00  다음 항목
        LDU    <tmpac                   ; CDE7 deac
        BRA    place_scroll_y           ; CDE9 20c2

* 스테이지 종류 2와 4: 배치 없음.
place_none
        RTS                             ; CDEB 39

* 스테이지 종류 5(기지): 방에 들어가면 그 배치의 적을 만든다. 스테이지의 목록이 각 방의 배치를 알려 준다.
place_room
        LDA    maze_boss_new            ; CDEC b63b18  핵이 있는 방을 그릴 때 $C322 에서 설정. 다른 방은 여기서 적이 나오지 않는다
        BNE    loc_CDF2                 ; CDEF 2601
        RTS                             ; CDF1 39
loc_CDF2
        CLR    maze_boss_new            ; CDF2 7f3b18
        LDB    <scroll_y_dist           ; CDF5 d6b0  방 번호 = 거리 워드의 상위 바이트
        LDB    B,U                      ; CDF7 e6c5  방의 배치 번호
        LDU    #room_layout_ptrs        ; CDF9 ceff06  배치 10 개의 목록
        LSLB                            ; CDFC 58
        LDU    B,U                      ; CDFD eec5
loc_CDFF
        CLRA                            ; CDFF 4f  항목: 종류, x, y
        LDB    <<1,U                    ; CE00 e641
        STD    spawn_x                  ; CE02 fd3b02
        LDB    <<2,U                    ; CE05 e642  y
        STD    spawn_y                  ; CE07 fd3b04
        LDY    #enemy_layouts           ; CE0A 108efaf3  종류별 배치
        LDA    ,U                       ; CE0E a6c4  유형
        LDB    A,Y                      ; CE10 e6a6
        STD    spawn_type               ; CE12 fd3b06
        BSR    enemy_spawn              ; CE15 8d0b
        BCS    loc_CE1A                 ; CE17 2501  만들었음
        RTS                             ; CE19 39  빈 슬롯 없음: 나머지를 잃는다. 그런 일은 없다: 칩 1은 슬롯 26 개 중 2 + 8개, 칩 2는 최대로 숫자 6 + 아이템 2 + 판 4 = 12 개 중 12 개가 필요하다
loc_CE1A
        LEAU   <<3,U                    ; CE1A 3343  다음 항목
        LDA    ,U                       ; CE1C a6c4
        INCA                            ; CE1E 4c  $FF 가 목록을 끝낸다
        BNE    loc_CDFF                 ; CE1F 26de
        RTS                             ; CE21 39

* 적을 만든다. 입력: A = 종류, B = 배치, 같은 쌍을 spawn_type / spawn_layout 에도. spawn_x, spawn_y.
* 출력: 캐리 설정, X = 그 기록(spawn_last 에도). 캐리 해제 = 자리 없음. U는 유지.
* 적 하나는 이웃한 슬롯 2-9개를 쓴다. 배치 0이면 둘째 슬롯은 스프라이트가 아니고 그 바이트(기록의 +8 ~ +$1F)에 변수를 담는다.
enemy_spawn
        LDY    #enemy_chips             ; CE22 108efb79  어느 칩이 이 종류를 그리는가?
        LDA    A,Y                      ; CE26 a6a6
        BNE    loc_CE88                 ; CE28 265e  1 = 칩 1
        LDY    #layout_slots            ; CE2A 108ef358  배치에 필요한 슬롯 수
        LDB    B,Y                      ; CE2E e6a5
        STB    spawn_slots              ; CE30 f73b08
        STB    <tmpa2                   ; CE33 d7a2
        LDX    #enemies                 ; CE35 8e19c0  칩 2의 풀: 슬롯 12개
loc_CE38
        LDA    <<-$10,X                 ; CE38 a610  비었나?
        BEQ    loc_CE40                 ; CE3A 2704
        LDB    <tmpa2                   ; CE3C d6a2  아님: 이웃을 다시 센다
        BRA    loc_CE70                 ; CE3E 2030
loc_CE40
        DECB                            ; CE40 5a  빈 이웃이 충분한가?
        BNE    loc_CE70                 ; CE41 262d
loc_CE43
        LDA    #$03                     ; CE43 8603  X = 묶음의 마지막 슬롯, 거꾸로 채운다. 상태: 사용 중, 스프라이트 있음
        STA    <<-$10,X                 ; CE45 a710
        LDD    spawn_type               ; CE47 fc3b06  모든 슬롯이 종류와 배치를 받는다
        STA    <<-$0F,X                 ; CE4A a711
        STB    <<4,X                    ; CE4C e704
        LDA    spawn_slots              ; CE4E b63b08
        STA    <<5,X                    ; CE51 a705  슬롯 수
        CLR    <<-$0E,X                 ; CE53 6f12  상태 0
        CLR    <<2,X                    ; CE55 6f02  플래그
        LDD    spawn_x                  ; CE57 fc3b02  x와 그 소수부
        STD    <<-$0D,X                 ; CE5A ed13
        CLR    <<-$0B,X                 ; CE5C 6f15
        LDD    spawn_y                  ; CE5E fc3b04
        STA    <<3,X                    ; CE61 a703  b0 = y의 비트 8, 나머지 스프라이트 비트는 0
        STB    <<-$0A,X                 ; CE63 e716
        CLR    <<-9,X                   ; CE65 6f17  y의 소수부
        DEC    <tmpa2                   ; CE67 0aa2  첫 슬롯에 도달
        BEQ    loc_CE7A                 ; CE69 270f
        LEAX   <-$18,X                  ; CE6B 3088e8  앞 슬롯
        BRA    loc_CE43                 ; CE6E 20d3
loc_CE70
        LEAX   <$18,X                   ; CE70 308818
        CMPX   #$1AE0                   ; CE73 8c1ae0  칩 2 풀의 끝
        BNE    loc_CE38                 ; CE76 26c0
loc_CE78
        CLRA                            ; CE78 4f  캐리 해제: 실패
        RTS                             ; CE79 39
loc_CE7A
        STX    spawn_last               ; CE7A bf3b5d  호출한 쪽이 찾을 수 있게
        LDA    spawn_layout             ; CE7D b63b07
        BNE    loc_CE86                 ; CE80 2604  나머지 슬롯은 실제 부분
        LDA    #$01                     ; CE82 8601  배치 0: 둘째 슬롯은 사용 중이지만 스프라이트가 아니다
        STA    <<8,X                    ; CE84 a708
loc_CE86
        COMA                            ; CE86 43  캐리 설정: 만들어짐
        RTS                             ; CE87 39
loc_CE88
        LDY    #layout_slots            ; CE88 108ef358  필요한 슬롯 수
        LDB    B,Y                      ; CE8C e6a5
        STB    spawn_slots              ; CE8E f73b08
        STB    <tmpa2                   ; CE91 d7a2
        LDX    #enemies_chip1           ; CE93 8e1ae0  칩 1의 풀: 슬롯 26개
loc_CE96
        LDA    <<-$10,X                 ; CE96 a610  비었나?
        BEQ    loc_CE9E                 ; CE98 2704
        LDB    <tmpa2                   ; CE9A d6a2  아님: 다시 센다
        BRA    loc_CEA3                 ; CE9C 2005
loc_CE9E
        DECB                            ; CE9E 5a
        BNE    loc_CEA3                 ; CE9F 2602
        BRA    loc_CE43                 ; CEA1 20a0  찾음
loc_CEA3
        LEAX   <$18,X                   ; CEA3 308818
        CMPX   #$1D50                   ; CEA6 8c1d50  풀의 끝
        BNE    loc_CE96                 ; CEA9 26eb
        BRA    loc_CE78                 ; CEAB 20cb

* 매 프레임: 플레이어의 탄과 적, 이어서 적과 플레이어의 충돌을 검사한다.
* 상태 b7(화면 안)과 b6(맞을 수 있음)이 켜진 기록만 대상이다. 거리는 중심끼리 재며, 반폭 +$0F (탄) 또는 +$0D (플레이어)인 정사각형이다.
enemy_collisions
        LDX    #enemies                 ; CEAD 8e19c0  첫 적 슬롯
loc_CEB0
        LDA    <<-$10,X                 ; CEB0 a610
        CMPA   #$C0                     ; CEB2 81c0  화면 안이고 맞을 수 있음
        BCS    loc_CF31                 ; CEB4 257b
        LDY    #p1_shots                ; CEB6 108e1390  첫 탄
loc_CEBA
        LDA    <<-$10,Y                 ; CEBA a630
        CMPA   #$C0                     ; CEBC 81c0  탄이 사용 중인가?
        BCS    loc_CF28                 ; CEBE 2568
        LDD    <<9,X                    ; CEC0 ec09  적의 중심 x와 y
        SUBB   <<6,Y                    ; CEC2 e026  8비트뿐: 화면 위(y -$60 ~ -1)의 적이 아래쪽에 있는 것처럼 비교된다, D51C 참조
        BHI    loc_CEC7                 ; CEC4 2201
        NEGB                            ; CEC6 50
loc_CEC7
        CMPB   <<$0F,X                  ; CEC7 e10f  피격 판정 반폭
        BHI    loc_CF28                 ; CEC9 225d
        SUBA   <<5,Y                    ; CECB a025  x 거리
        BHI    loc_CED0                 ; CECD 2201
        NEGA                            ; CECF 40
loc_CED0
        CMPA   <<$0F,X                  ; CED0 a10f
        BHI    loc_CF28                 ; CED2 2254
        LDA    <<$0F,X                  ; CED4 a60f  크기 0: 탄이 통과한다
        BEQ    loc_CF28                 ; CED6 2750
        LDA    <<-$10,X                 ; CED8 a610
        ANDA   #$BF                     ; CEDA 84bf  처리기가 실행되기 전에는 다시 맞지 않는다
        ORA    #$30                     ; CEDC 8a30  b5 명중, b4 탄에 의한 것
        STA    <<-$10,X                 ; CEDE a710
        LDA    <<2,X                    ; CEE0 a602
        ANDA   #$FD                     ; CEE2 84fd  b1: 점수를 얻는 쪽
        CMPY   #$1468                   ; CEE4 108c1468  탄 0-8은 플레이어 1, 9-17 은 플레이어 2의 것
        BCS    loc_CEEC                 ; CEE8 2502
        ORA    #$02                     ; CEEA 8a02  플레이어 2
loc_CEEC
        STA    <<2,X                    ; CEEC a702
        LDA    <<-$10,Y                 ; CEEE a630
        ANDA   #$BF                     ; CEF0 84bf  탄이 소모된다
        STA    <<-$10,Y                 ; CEF2 a730
        LDA    <<2,X                    ; CEF4 a602
        BITA   #$10                     ; CEF6 8510  b4 = 장갑 있음: 탄은 그냥 사라진다
        BNE    loc_CF24                 ; CEF8 262a
        LDA    <stage_type              ; CEFA 96d4  탄의 착탄 그림은 시점에 따라 다르다
        BEQ    loc_CF0D                 ; CEFC 270f
        CMPA   #$05                     ; CEFE 8105  종류 5 = 기지
        BEQ    loc_CF0D                 ; CF00 270b
        LDA    <<7,Y                    ; CF02 a627  무기의 종류
        CMPA   #$02                     ; CF04 8102  종류 2 = 레이저, 착탄 매개변수가 따로 있다
        BEQ    loc_CF16                 ; CF06 270e
        LDD    #$0008                   ; CF08 cc0008  다른 무기
        BRA    loc_CF19                 ; CF0B 200c
loc_CF0D
        LDA    #$01                     ; CF0D 8601  고정 화면과 기지: 탄은 상태 1로 간다
        STA    <<-$0E,Y                 ; CF0F a732
        LDD    #$FF08                   ; CF11 ccff08
        BRA    loc_CF19                 ; CF14 2003
loc_CF16
        LDD    #$0408                   ; CF16 cc0408  종류 2
loc_CF19
        STA    <<-$0D,Y                 ; CF19 a733  탄의 처리기에 줄 착탄 매개변수
        STB    <<7,Y                    ; CF1B e727
        LDA    <$1A,X                   ; CF1D a6881a  이번 명중 전의 내구력
        CMPA   #$01                     ; CF20 8101
        BHI    loc_CF26                 ; CF22 2202  적이 살아남는다: 착탄을 보인다
loc_CF24
        CLR    <<-$10,Y                 ; CF24 6f30  폭발할 것이다: 탄을 제거
loc_CF26
        BRA    loc_CF31                 ; CF26 2009  한 프레임에 적 하나당 탄은 최대 하나
loc_CF28
        LEAY   <$18,Y                   ; CF28 31a818  다음 탄
        CMPY   #$1540                   ; CF2B 108c1540
        BNE    loc_CEBA                 ; CF2F 2689
loc_CF31
        LEAX   <$18,X                   ; CF31 308818  다음 적
        CMPX   #$1D50                   ; CF34 8c1d50
        LBNE   loc_CEB0                 ; CF37 1026ff75
        LDX    #enemies                 ; CF3B 8e19c0  둘째 부분: 플레이어와의 접촉
loc_CF3E
        LDA    <<-$10,X                 ; CF3E a610
        CMPA   #$C0                     ; CF40 81c0  화면 안이고 위험함
        BCS    loc_CF87                 ; CF42 2543
        LDY    #p1_rec                  ; CF44 108e1210  플레이어 1 먼저
        LDB    #$02                     ; CF48 c602
        STB    <tmpa2                   ; CF4A d7a2
loc_CF4C
        LDA    <<-$10,Y                 ; CF4C a630
        CMPA   #$C0                     ; CF4E 81c0  플레이어가 화면 안이고 맞을 수 있음
        BCS    loc_CF7F                 ; CF50 252d
        LDD    <<9,X                    ; CF52 ec09  적의 중심
        SUBB   <$2B,Y                   ; CF54 e0a82b  플레이어 중심까지의 y 거리
        BHI    loc_CF5A                 ; CF57 2201
        NEGB                            ; CF59 50
loc_CF5A
        CMPB   <<$0D,X                  ; CF5A e10d  접촉 판정 반폭
        BHI    loc_CF7F                 ; CF5C 2221
        SUBA   <$2A,Y                   ; CF5E a0a82a  x 거리
        BHI    loc_CF64                 ; CF61 2201
        NEGA                            ; CF63 40
loc_CF64
        CMPA   <<$0D,X                  ; CF64 a10d
        BHI    loc_CF7F                 ; CF66 2217
        LDA    <<$0D,X                  ; CF68 a60d  크기 0: 무해
        BEQ    loc_CF7F                 ; CF6A 2713
        LDA    <<5,Y                    ; CF6C a625  플레이어 +5 의 b7: 무적
        BMI    loc_CF7F                 ; CF6E 2b0f
        LDA    <<-$10,Y                 ; CF70 a630
        ANDA   #$BF                     ; CF72 84bf  플레이어는 더는 맞지 않는다
        STA    <<-$10,Y                 ; CF74 a730
        LDA    #$FF                     ; CF76 86ff  플레이어 종류 $FF, 상태 0 = 죽는 중
        STA    <<-$0F,Y                 ; CF78 a731
        CLRA                            ; CF7A 4f
        STA    <<-$0E,Y                 ; CF7B a732
        BRA    loc_CF87                 ; CF7D 2008  적은 한 프레임에 플레이어 한 명만 맞힌다
loc_CF7F
        LDY    #p2_rec                  ; CF7F 108e12d0  플레이어 2
        DEC    <tmpa2                   ; CF83 0aa2
        BNE    loc_CF4C                 ; CF85 26c5
loc_CF87
        LEAX   <$18,X                   ; CF87 308818  다음 적
        CMPX   #$1D50                   ; CF8A 8c1d50
        BNE    loc_CF3E                 ; CF8D 26af
        RTS                             ; CF8F 39

* 한 점 아래에서 밟고 설 수 있는 적(상태 b3과 b7)을 찾는다. 입력: A = x, B = y.
* 출력: A = 그 종류(바이트 +$1A), 0 = 없음. Y = 기록, tmpa6 = 그 x 속도, tmpa4 = 그 y 속도, 둘 다 8.8.
platform_find
        STD    <tmpa4                   ; CF90 dda4  그 점
        LDY    #enemies                 ; CF92 108e19c0
loc_CF96
        LDA    <<-$10,Y                 ; CF96 a630
        ANDA   #$88                     ; CF98 8488  화면 안이고 단단함
        CMPA   #$88                     ; CF9A 8188
        BCS    loc_CFBE                 ; CF9C 2520
        LDD    <tmpa4                   ; CF9E dca4
        SUBB   <<$0A,Y                  ; CFA0 e02a  y 거리
        BHI    loc_CFA5                 ; CFA2 2201
        NEGB                            ; CFA4 50
loc_CFA5
        CMPB   <<$0F,Y                  ; CFA5 e12f  높이의 절반
        BHI    loc_CFBE                 ; CFA7 2215
        SUBA   <<9,Y                    ; CFA9 a029  x 거리
        BHI    loc_CFAE                 ; CFAB 2201
        NEGA                            ; CFAD 40
loc_CFAE
        CMPA   <<$0D,Y                  ; CFAE a12d  폭의 절반
        BHI    loc_CFBE                 ; CFB0 220c
        LDD    <<-2,Y                   ; CFB2 ec3e  x 속도, 플레이어가 함께 실려 간다
        STD    <tmpa6                   ; CFB4 dda6
        LDD    ,Y                       ; CFB6 eca4  y 속도
        STD    <tmpa4                   ; CFB8 dda4
        LDA    <$1A,Y                   ; CFBA a6a81a  바닥의 종류, 배경과 같은 번호($C5A5)
        RTS                             ; CFBD 39
loc_CFBE
        LEAY   <$18,Y                   ; CFBE 31a818
        CMPY   #$1D50                   ; CFC1 108c1d50
        BNE    loc_CF96                 ; CFC5 26cf
        CLRA                            ; CFC7 4f  아무것도 찾지 못함
        RTS                             ; CFC8 39

* 적이 x -$50..$F0 / y -$60..$F0 (9비트 값) 밖에 있으면 해제한다. 적 처리기의 보통 마무리.
enemy_free_if_outside
        STA    <saved_a                 ; CFC9 97e7
        LDA    #$0B                     ; CFCB 860b
        STA    IO_BANKSWITCH            ; CFCD b77000
        LDA    <saved_a                 ; CFD0 96e7
        JMP    en_free_if_outside       ; CFD2 7e703b  코드는 뱅크 B에 있다

* 적 X의 슬롯을 모두 해제한다.
enemy_free
        STA    <saved_a                 ; CFD5 97e7
        LDA    #$0B                     ; CFD7 860b
        STA    IO_BANKSWITCH            ; CFD9 b77000
        LDA    <saved_a                 ; CFDC 96e7
        JMP    en_free                  ; CFDE 7e704b  코드는 뱅크 B에 있다

* 위치에서 이번 프레임의 스크롤 양을 뺀다.
enemy_scroll
        STA    <saved_a                 ; CFE1 97e7
        LDA    #$0B                     ; CFE3 860b
        STA    IO_BANKSWITCH            ; CFE5 b77000
        LDA    <saved_a                 ; CFE8 96e7
        JMP    en_follow_scroll         ; CFEA 7e706b  코드는 뱅크 B에 있다

* 처리기 다음: 충돌용 중심, 모든 부분의 위치, 상태 b7 = 화면 안. 출력: X = 적의 마지막 슬롯.
enemy_finish
        LDA    <<-$10,X                 ; CFED a610
        BNE    loc_CFF2                 ; CFEF 2601  적이 제거되었다
        RTS                             ; CFF1 39
loc_CFF2
        LDA    <<3,X                    ; CFF2 a603
        ANDA   #$01                     ; CFF4 8401  y의 비트 8
        LDB    <<-$0A,X                 ; CFF6 e616
        STD    <tmpa4                   ; CFF8 dda4  첫 부분의 y
        LDD    <<-$0D,X                 ; CFFA ec13
        STD    <tmpa6                   ; CFFC dda6  첫 부분의 x
        LDU    #enemy_centres           ; CFFE cefbbc  첫 부분에 대한 중심의 상대 위치, 종류별
        CLRA                            ; D001 4f
        LDB    <<-$0F,X                 ; D002 e611
        LSLB                            ; D004 58
        LDD    D,U                      ; D005 eccb
        ADDA   <<-$0C,X                 ; D007 ab14  x 중심
        ADDB   <<-$0A,X                 ; D009 eb16  y 중심
        STD    <<9,X                    ; D00B ed09
        LDB    <<5,X                    ; D00D e605  슬롯 수
        STB    <tmpa2                   ; D00F d7a2
        CLR    <tmpa3                   ; D011 0fa3  부분의 번호
        BRA    loc_D042                 ; D013 202d  첫 부분은 이미 제자리에 있다
loc_D015
        LEAX   <$18,X                   ; D015 308818  다음 부분
        LDU    #layout_offset_ptrs      ; D018 cefc42  부분들의 오프셋, 배치별
        LDB    <<4,X                    ; D01B e604
        LSLB                            ; D01D 58
        LDU    B,U                      ; D01E eec5
        LDB    <tmpa3                   ; D020 d6a3
        LSLB                            ; D022 58  4바이트: x와 y 오프셋
        LSLB                            ; D023 58
        LEAU   B,U                      ; D024 33c5
        LDD    <tmpa6                   ; D026 dca6  첫 부분의 x
        ADDD   ,U                       ; D028 e3c4
        ANDA   #$01                     ; D02A 8401  9비트
        STD    <<-$0D,X                 ; D02C ed13
        LDA    <<3,X                    ; D02E a603
        ANDA   #$FE                     ; D030 84fe  크기와 뒤집기 비트는 유지
        STA    <tmpa0                   ; D032 97a0
        LDD    <tmpa4                   ; D034 dca4
        ADDD   <<2,U                    ; D036 e342  y
        ANDA   #$01                     ; D038 8401  y의 비트 8은 스프라이트 속성의 b0으로 간다
        ORA    <tmpa0                   ; D03A 9aa0
        STA    <<3,X                    ; D03C a703
        STB    <<-$0A,X                 ; D03E e716
        INC    <tmpa3                   ; D040 0ca3
loc_D042
        LDD    <<-$0D,X                 ; D042 ec13
        CMPD   #$00F0                   ; D044 108300f0  보임: x 0-$F0 ..
        BLS    loc_D058                 ; D048 230e
        CMPD   #$01F0                   ; D04A 108301f0  .. 또는 -$10 ~ -1
        BCC    loc_D058                 ; D04E 2408
        LDB    <<-$10,X                 ; D050 e610
        ANDB   #$7F                     ; D052 c47f  밖: 그리지 않고 맞지도 않는다
        STB    <<-$10,X                 ; D054 e710
        BRA    loc_D062                 ; D056 200a
loc_D058
        LDB    <<-$10,X                 ; D058 e610
        BITB   #$02                     ; D05A c502  b1: 스프라이트 있음
        BEQ    loc_D062                 ; D05C 2704
        ORB    #$80                     ; D05E ca80  보임
        STB    <<-$10,X                 ; D060 e710
loc_D062
        DEC    <tmpa2                   ; D062 0aa2  다음 부분
        BNE    loc_D015                 ; D064 26af
        RTS                             ; D066 39

* 종류 0-6용 enemy_damage: 적이 죽은 자리에 무기 아이템이 나온다.
enemy_damage_drop_item
        LDY    #death_drop_item         ; D067 108ef3a7
        BRA    enemy_damage_y           ; D06B 2022

* 종류 $34 용 enemy_damage: 새 적 둘(종류 $3B, $3C)이 나온다.
enemy_damage_split
        LDY    #death_split             ; D06D 108ef39b
        BRA    enemy_damage_y           ; D071 201c

* 종류 $20 용 enemy_damage, 전용 소리.
enemy_damage_type20
        LDY    #death_car               ; D073 108ef38f
        BRA    enemy_damage_y           ; D077 2016
        LDY    #death_boss              ; D079 108ef383  실행된 적 없음: 호출한 쪽 없음. 종류 15 와 2D 는 이 기록($F383)을 직접 읽는다
        BRA    enemy_damage_y           ; D07D 2010

* 종류 $10 과 $11 용 enemy_damage: 폭발이 끝나면 다른 적도 모두 죽는다.
enemy_damage_boss
        LDY    #death_core              ; D07F 108ef377
        BRA    enemy_damage_y           ; D083 200a

* 소리 $1F 또는 $29 를 쓰는 enemy_damage.
enemy_damage_snd1f
        LDY    #death_snd1f             ; D085 108ef36b
        BRA    enemy_damage_y           ; D089 2004

* 대부분의 적 처리기가 처음 부르는 루틴: 명중을 판정하고 적의 죽음을 진행한다. 입력: X, B(유지).
* 적이 계속 살아 있을 때만 복귀한다. 아니면 소리, 점수, 폭발을 처리한 뒤 자기 복귀 주소를 버리고 처리기를 호출한 쪽으로 복귀한다.
enemy_damage
        LDY    #death_normal            ; D08B 108ef35f

* 입력: Y = 포인터 6개의 기록: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 표, 죽음 시작, 죽음 진행.
enemy_damage_y
        LDA    <<-$10,X                 ; D08F a610
        BITA   #$20                     ; D091 8520  b5: 맞았거나 죽는 중
        BNE    loc_D0B9                 ; D093 2624
        TST    kill_all_enemies         ; D095 7d3b2c  모두 죽어야 하는가?
        BNE    loc_D0A8                 ; D098 260e
        LDA    <<-$0F,X                 ; D09A a611
        CMPA   #$35                     ; D09C 8135  종류 $35 는 종류 $34 와 함께 죽는다
        BNE    loc_D0A7                 ; D09E 2607
        LDA    <<-$10,X                 ; D0A0 a610
        TST    type34_dying             ; D0A2 7d3b5f
        BNE    loc_D0A8                 ; D0A5 2601
loc_D0A7
        RTS                             ; D0A7 39  맞지 않음: 처리기를 계속한다
loc_D0A8
        ORA    #$30                     ; D0A8 8a30  탄에 맞음 ..
        ANDA   #$BF                     ; D0AA 84bf  .. 맞을 수 없음
        STA    <<-$10,X                 ; D0AC a710
        CLR    <$1A,X                   ; D0AE 6f881a  내구력이 남지 않음
        LDA    <<2,X                    ; D0B1 a602
        ORA    #$0C                     ; D0B3 8a0c  b2 점수 없음, b3 소리 없음
        STA    <<2,X                    ; D0B5 a702
        LDA    <<-$10,X                 ; D0B7 a610
loc_D0B9
        PSHS   B                        ; D0B9 3404
        BITA   #$04                     ; D0BB 8504  b2: 폭발이 이미 진행 중
        LBNE   enemy_die_run            ; D0BD 10260080
        BITA   #$10                     ; D0C1 8510  탄에 맞았는가?
        BEQ    enemy_die                ; D0C3 272b  아님, 플레이어가 건드림: 바로 죽는다
        LDB    <$1A,X                   ; D0C5 e6881a  내구력
        SUBB   #$01                     ; D0C8 c001  탄은 모두 1로 친다
        BRA    loc_D0D1                 ; D0CA 2005
        LDB    <$1A,X                   ; D0CC e6881a  실행된 적 없음: 여기로 오는 길이 없다. 16 점짜리 명중
        SUBB   #$10                     ; D0CF c010
loc_D0D1
        STB    <$1A,X                   ; D0D1 e7881a
        BLS    enemy_die                ; D0D4 231a  남지 않음(0에서 시작해도)
        ANDA   #$DF                     ; D0D6 84df  살아남음: 명중을 지우고 ..
        ORA    #$40                     ; D0D8 8a40  .. 다시 맞을 수 있다
        STA    <<-$10,X                 ; D0DA a710
        LDB    <<2,X                    ; D0DC e602
        BITB   #$10                     ; D0DE c510  b4: 장갑 있음
        BNE    loc_D0E9                 ; D0E0 2607
        LDB    #$15                     ; D0E2 c615  보통 명중의 소리
        JSR    sound_request            ; D0E4 bd89a3
        PULS   B,PC                     ; D0E7 3584  처리기로 돌아간다
loc_D0E9
        LDB    #$04                     ; D0E9 c604  장갑에 맞은 소리
        JSR    sound_request            ; D0EB bd89a3
        PULS   B,PC                     ; D0EE 3584
enemy_die
        LDA    <<2,X                    ; D0F0 a602  b3: 소리 없이 죽는다
        BITA   #$08                     ; D0F2 8508
        BNE    loc_D107                 ; D0F4 2611
        STY    <tmpaa                   ; D0F6 109faa  보존, 소리 루틴이 Y를 망가뜨린다
        LDA    <<-$0C,X                 ; D0F9 a614  모니터의 왼쪽 절반인가 오른쪽 절반인가
        BPL    loc_D101                 ; D0FB 2a04
        JSR    [,Y]                     ; D0FD adb4  x >= $80 = 왼쪽 절반
        BRA    loc_D104                 ; D0FF 2003
loc_D101
        JSR    [<2,Y]                   ; D101 adb802  오른쪽 절반
loc_D104
        LDY    <tmpaa                   ; D104 109eaa
loc_D107
        LDA    <<2,X                    ; D107 a602
        BITA   #$04                     ; D109 8504  b2: 점수 없음
        BNE    loc_D126                 ; D10B 2619
        LDU    <<4,Y                    ; D10D ee24  점수 표
        LDA    <<-$0F,X                 ; D10F a611
        LDB    A,U                      ; D111 e6c6  종류별 점수 번호
        LDA    <<2,X                    ; D113 a602
        BITA   #$02                     ; D115 8502  b1: 플레이어 2가 맞힘
        BEQ    loc_D11B                 ; D117 2702
        ORB    #$80                     ; D119 ca80  인자 b7 = 플레이어 2
loc_D11B
        STY    <tmpaa                   ; D11B 109faa
        LDA    #$04                     ; D11E 8604  명령 4: 점수를 더한다
        JSR    cmd_add                  ; D120 bd84a1
        LDY    <tmpaa                   ; D123 109eaa
loc_D126
        LDA    <<-$10,X                 ; D126 a610
        ORA    #$04                     ; D128 8a04  b2: 이제부터 죽는 중
        STA    <<-$10,X                 ; D12A a710
        LDU    <<6,Y                    ; D12C ee26  종류별 폭발
        LDA    <<-$0F,X                 ; D12E a611
        LDB    <<3,X                    ; D130 e603
        ANDB   #$CF                     ; D132 c4cf  뒤집기 없음
        STB    <<3,X                    ; D134 e703
        LDA    A,U                      ; D136 a6c6
        LSLA                            ; D138 48
        LDU    #explosion_anims         ; D139 cef461
        LDU    A,U                      ; D13C eec6  U = 폭발의 애니메이션 목록
        JMP    [<8,Y]                   ; D13E 6eb808  죽음 시작
enemy_die_run
        JMP    [<$0A,Y]                 ; D141 6eb80a  죽음 진행

* 죽음 시작, 종류 0-6: 폭발과 무기 아이템(종류 7).
die_drop_item
        JSR    enemy_anim_start         ; D144 bdd28b  적 대신 폭발
        LDU    #item_drop_script        ; D147 cef3b3  항목 하나: 같은 자리에 종류 7, 바로
        JSR    spawn_script_start       ; D14A bdd480
        LDA    <script_event            ; D14D 96a1
        BEQ    loc_D15B                 ; D14F 270a  빈 슬롯 없음: 아이템 없음
        LDY    spawn_last               ; D151 10be3b5d  아이템의 기록
        LDA    <$16,X                   ; D155 a68816  무기의 종류가 아이템으로 넘어간다
        STA    <$16,Y                   ; D158 a7a816
loc_D15B
        BRA    loc_D17E                 ; D15B 2021

* 죽음 시작, 종류 $34: 폭발과 새 적 둘의 목록.
die_split
        JSR    enemy_anim_start         ; D15D bdd28b
        CLR    <fight_lock              ; D160 0fe3  화면이 다시 스크롤할 수 있고(b6:6331, b6:643E) 보병이 전투 전처럼 나온다(BB2E)
        LDU    #split_script            ; D162 cef3b8  1프레임 뒤 종류 $3B, 다시 4프레임 뒤 종류 $3C
        JSR    spawn_script_start       ; D165 bdd480
        BRA    loc_D17E                 ; D168 2014

* 죽음 시작, 보통: 폭발.
die_start
        JSR    enemy_anim_start         ; D16A bdd28b
        BRA    loc_D17E                 ; D16D 200f

* 죽음 진행, 종류 $34: 새 적의 목록을 계속한다.
dying_split
        JSR    spawn_script_step        ; D16F bdd48c

* 죽음 진행, 보통: 폭발을 돌린다. 양수 플래그는 배경을 바꾸고 b7은 끝낸다.
dying   JSR    enemy_anim_step          ; D172 bdd2e8
        LDA    <script_event            ; D175 96a1
        BMI    loc_D186                 ; D177 2b0d  b7: 폭발이 끝났다
loc_D179
        BEQ    loc_D17E                 ; D179 2703  이번 프레임에는 특별한 일 없음
        JSR    map_replace_blocks       ; D17B bdc72d  적 아래의 배경을 교체(종류별)
loc_D17E
        JSR    enemy_free_if_outside    ; D17E bdcfc9
        PULS   B                        ; D181 3504  enemy_damage 가 저장한 B
        LEAS   <<2,S                    ; D183 3262  처리기로 가는 복귀 주소를 버린다
        RTS                             ; D185 39
loc_D186
        PULS   B                        ; D186 3504
        JSR    enemy_free               ; D188 bdcfd5  적을 제거한다
        LEAS   <<2,S                    ; D18B 3262
        RTS                             ; D18D 39

* 죽음 진행, 종류 $10 과 $11: 폭발이 끝나면 나머지 모두가 죽는다.
dying_boss
        JSR    enemy_anim_step          ; D18E bdd2e8
        LDA    <script_event            ; D191 96a1
        BPL    loc_D179                 ; D193 2ae4  아직 끝나지 않음
        PULS   B                        ; D195 3504
        LDA    <<-$0F,X                 ; D197 a611
        CMPA   #$11                     ; D199 8111  종류 $11 만 전투를 끝낸다
        BNE    loc_D1AD                 ; D19B 2610
        INC    spawning_off             ; D19D 7c3b62  적 종류 $42 ($E8DD) 등을 막는다
        INC    boss_dead                ; D1A0 7c3b2d
        LDB    #$24                     ; D1A3 c624  큰 폭발 소리
        JSR    sound_request            ; D1A5 bd89a3
        LDB    #$80                     ; D1A8 c680  소리 명령 $80
        JSR    sound_request            ; D1AA bd89a3
loc_D1AD
        JSR    kill_everything          ; D1AD bdd444  다른 모든 적
        INC    core_state               ; D1B0 7c3b21  $F2E9 에 있는 기지 진행의 단계
        JSR    enemy_free               ; D1B3 bdcfd5
        LEAS   <<2,S                    ; D1B6 3262  처리기로 가는 복귀 주소를 버린다
        RTS                             ; D1B8 39

* 죽음 기록 $F383 의 마지막 단계(종류 $15 와 $2D: E19F, E1A8, E662, E679): 자체 소리가 없는 보스의 죽음, 스테이지를 끝낸다.
dying_stage_boss
        JSR    enemy_anim_step          ; D1B9 bdd2e8
        LDA    <script_event            ; D1BC 96a1
        BPL    loc_D179                 ; D1BE 2ab9
        PULS   B                        ; D1C0 3504
        INC    boss_dead                ; D1C2 7c3b2d  보스 뒤와 같다
        INC    kill_all_enemies         ; D1C5 7c3b2c  모든 적이 죽는다
        JSR    enemy_free               ; D1C8 bdcfd5
        JSR    foes_kill_all            ; D1CB bdaed9
        JSR    shots_clear              ; D1CE bd85f0  플레이어의 탄을 제거
        LEAS   <<2,S                    ; D1D1 3262
        RTS                             ; D1D3 39
        JSR    enemy_anim_step_one      ; D1D4 bdd2db  실행된 적 없음: 참조 없음. 죽음 진행과 비슷하지만 한 부분만 다루고 끝이 없다
        LDA    <script_event            ; D1D7 96a1
        BEQ    loc_D1DE                 ; D1D9 2703
        JSR    map_replace_blocks       ; D1DB bdc72d
loc_D1DE
        PULS   B                        ; D1DE 3504
        LEAS   <<2,S                    ; D1E0 3262
        RTS                             ; D1E2 39

* 죽음 소리, 죽음 기록의 첫 두 워드를 통해 불린다.
snd_die_28
        LDB    #$28                     ; D1E3 c628
        JMP    sound_request            ; D1E5 7e89a3

* 위와 같음.
snd_die_29
        LDB    #$29                     ; D1E8 c629
        JMP    sound_request            ; D1EA 7e89a3

* 위와 같음, 양쪽 절반 모두 같은 소리.
snd_die_2d
        LDB    #$2D                     ; D1ED c62d
        JMP    sound_request            ; D1EF 7e89a3

* 위와 같음.
snd_die_1f
        LDB    #$1F                     ; D1F2 c61f
        JMP    sound_request            ; D1F4 7e89a3

* 위와 같음.
snd_die_29b
        LDB    #$29                     ; D1F7 c629
        JMP    sound_request            ; D1F9 7e89a3

* 위와 같음, 보스의 부분들.
snd_die_22
        LDB    #$22                     ; D1FC c622
        JMP    sound_request            ; D1FE 7e89a3

* 위와 같음, 보스의 부분들.
snd_die_23
        LDB    #$23                     ; D201 c623
        JMP    sound_request            ; D203 7e89a3
        LDA    enemy_color_done         ; D206 b63b16  실행된 적 없음: 여기로 오는 길이 없다. 같은 프레임의 두 번째 시작을 건너뛰었을 것이다
        BNE    loc_D243                 ; D209 2638

* 모든 적이 공유하는 색 순환을 시작한다. 입력: U = 뱅크 B의 스크립트: 색 번호, 이어서 프레임 + 색 항목들, 그다음 0, 플래그, 포인터.
enemy_color_start
        STA    <saved_a                 ; D20B 97e7
        LDA    #$0B                     ; D20D 860b
        STA    IO_BANKSWITCH            ; D20F b77000  스크립트는 뱅크 B에 있다
        LDA    <saved_a                 ; D212 96e7
        LDB    ,U                       ; D214 e6c4  색 번호
        LDA    <<1,U                    ; D216 a641  첫 색의 프레임 수
        STD    enemy_color_timer        ; D218 fd3b10
        LDD    <<2,U                    ; D21B ec42  색
        STD    enemy_color_value        ; D21D fd3b12
        LEAU   <<4,U                    ; D220 3344  다음 항목
        STU    enemy_color_ptr          ; D222 ff3b14
        INC    enemy_color_done         ; D225 7c3b16  이번 프레임에는 다시 하지 않는다
loc_D228
        LDY    #enemy_color_palettes    ; D228 108ef4a1  칩 1이 표시하는 팔레트 뱅크에 색을 쓴다
        LDB    <shadow_k1_ctrl6         ; D22C d6fc
        ANDB   #$30                     ; D22E c430  팔레트 뱅크
        LSRB                            ; D230 54
        LSRB                            ; D231 54
        LSRB                            ; D232 54
        LDY    B,Y                      ; D233 10aea5  그 칩의 팔레트 RAM
        LDB    enemy_color_index        ; D236 f63b11
        LSLB                            ; D239 58  색마다 2바이트
        LEAY   B,Y                      ; D23A 31a5
        LDD    enemy_color_value        ; D23C fc3b12
        STB    ,Y                       ; D23F e7a4  하위 바이트 먼저
        STA    <<1,Y                    ; D241 a721
loc_D243
        RTS                             ; D243 39

* 공용 색 순환을 진행한다. 몇 명의 적이 불러도 프레임마다 한 번. 출력: script_event.
enemy_color_step
        STA    <saved_a                 ; D244 97e7
        LDA    #$0B                     ; D246 860b
        STA    IO_BANKSWITCH            ; D248 b77000
        LDA    <saved_a                 ; D24B 96e7
        CLR    <script_event            ; D24D 0fa1
        LDA    enemy_color_done         ; D24F b63b16  이번 프레임에 이미 했다
        BNE    loc_D28A                 ; D252 2636
        INC    enemy_color_done         ; D254 7c3b16
        LDA    enemy_color_timer        ; D257 b63b10  0 = 순환 없음
        BEQ    loc_D28A                 ; D25A 272e
        DEC    enemy_color_timer        ; D25C 7a3b10
        BNE    loc_D28A                 ; D25F 2629  색 그대로
        LDU    enemy_color_ptr          ; D261 fe3b14
        LDA    ,U                       ; D264 a6c4  다음 색의 프레임 수
        BNE    loc_D276                 ; D266 260e
        LDB    <<1,U                    ; D268 e641  끝 기록: 플래그
        BEQ    loc_D270                 ; D26A 2704
        ORB    <script_event            ; D26C daa1  보고한다
        STB    <script_event            ; D26E d7a1
loc_D270
        LDU    <<2,U                    ; D270 ee42  이 항목에서 계속
        LDA    ,U                       ; D272 a6c4
        BEQ    loc_D282                 ; D274 270c  0 = 순환이 멈춘다
loc_D276
        LDB    <<1,U                    ; D276 e641  새 색
        STB    enemy_color_value        ; D278 f73b12
        LDB    <<2,U                    ; D27B e642
        STB    K1_SPRITES1+$313         ; D27D f73b13
        LEAU   <<3,U                    ; D280 3343
loc_D282
        STA    enemy_color_timer        ; D282 b73b10  프레임 수와 위치
        STU    enemy_color_ptr          ; D285 ff3b14
        BRA    loc_D228                 ; D288 209e
loc_D28A
        RTS                             ; D28A 39

* 애니메이션을 시작한다. 입력: U = 뱅크 B의 목록, 스프라이트가 있는 부분마다 포인터 하나.
* 애니메이션: 속성, 색 바이트, 프레임, 코드. 프레임 + 코드 항목들. 그다음 0, 플래그, 선택적인 새 색 바이트(플래그 b6), 선택적인 속성(b5), 포인터.
enemy_anim_start
        STA    <saved_a                 ; D28B 97e7
        LDA    #$0B                     ; D28D 860b
        STA    IO_BANKSWITCH            ; D28F b77000  애니메이션은 뱅크 B에 있다
        LDA    <saved_a                 ; D292 96e7
        LDB    <<5,X                    ; D294 e605  슬롯 수
        STX    <tmpa8                   ; D296 9fa8
        STB    <tmpa2                   ; D298 d7a2
loc_D29A
        LDA    <<-$10,X                 ; D29A a610
        ANDA   #$02                     ; D29C 8402  b1: 슬롯에 스프라이트가 있다
        BEQ    loc_D2C4                 ; D29E 2724
        LDY    ,U++                     ; D2A0 10aec1  이 부분의 애니메이션
loc_D2A3
        LDA    <<3,X                    ; D2A3 a603  y의 비트 8만 유지
        ANDA   #$01                     ; D2A5 8401
        ORA    ,Y                       ; D2A7 aaa4  크기, 뒤집기, 코드 상위 비트
        STA    <<3,X                    ; D2A9 a703
        LDB    <<1,Y                    ; D2AB e621  스프라이트 바이트 1: 색과 하위 타일
        LDA    <<3,Y                    ; D2AD a623  스프라이트 바이트 0: 코드
        STD    <<-8,X                   ; D2AF ed18
        LDA    <<2,Y                    ; D2B1 a622  프레임 수
        STA    <<-4,X                   ; D2B3 a71c
        LEAY   <<4,Y                    ; D2B5 3124  첫 항목
        STY    <<-6,X                   ; D2B7 10af1a
loc_D2BA
        LEAX   <$18,X                   ; D2BA 308818  다음 부분
        DEC    <tmpa2                   ; D2BD 0aa2
        BNE    loc_D29A                 ; D2BF 26d9
        LDX    <tmpa8                   ; D2C1 9ea8  X는 유지
        RTS                             ; D2C3 39
loc_D2C4
        CLR    <<-4,X                   ; D2C4 6f1c  스프라이트 없음: 애니메이션 없음
        BRA    loc_D2BA                 ; D2C6 20f2

* 슬롯 하나에만 같은 일을 한다. 입력: X = 슬롯, U = 애니메이션 자체.
enemy_anim_start_one
        STA    <saved_a                 ; D2C8 97e7
        LDA    #$0B                     ; D2CA 860b
        STA    IO_BANKSWITCH            ; D2CC b77000
        LDA    <saved_a                 ; D2CF 96e7
        LEAY   ,U                       ; D2D1 31c4  포인터 목록 없음
        LDB    #$01                     ; D2D3 c601  한 부분
        STX    <tmpa8                   ; D2D5 9fa8
        STB    <tmpa2                   ; D2D7 d7a2
        BRA    loc_D2A3                 ; D2D9 20c8

* 슬롯 X에만 하는 enemy_anim_step.
enemy_anim_step_one
        STA    <saved_a                 ; D2DB 97e7
        LDA    #$0B                     ; D2DD 860b
        STA    IO_BANKSWITCH            ; D2DF b77000
        LDA    <saved_a                 ; D2E2 96e7
        LDB    #$01                     ; D2E4 c601
        BRA    loc_D2F3                 ; D2E6 200b

* 모든 부분의 애니메이션을 진행한다. 출력: script_event = 이번 프레임에 만난 플래그 바이트들. 관례상 b7 = 끝남, 다른 값 = 이벤트.
enemy_anim_step
        STA    <saved_a                 ; D2E8 97e7
        LDA    #$0B                     ; D2EA 860b
        STA    IO_BANKSWITCH            ; D2EC b77000
        LDA    <saved_a                 ; D2EF 96e7
        LDB    <<5,X                    ; D2F1 e605
loc_D2F3
        CLR    <script_event            ; D2F3 0fa1  아직 이벤트 없음
        STB    <tmpa2                   ; D2F5 d7a2
        STX    <tmpa8                   ; D2F7 9fa8
loc_D2F9
        LDA    <<-4,X                   ; D2F9 a61c  이 그림의 남은 프레임
        BEQ    loc_D339                 ; D2FB 273c  0 = 애니메이션 정지
        DEC    <<-4,X                   ; D2FD 6a1c
        BNE    loc_D339                 ; D2FF 2638
        LDU    <<-6,X                   ; D301 ee1a  다음 항목
        LDA    ,U                       ; D303 a6c4
        BNE    loc_D32F                 ; D305 2628  보통 항목
        LDB    <<1,U                    ; D307 e641  끝 기록: 플래그
        BEQ    loc_D329                 ; D309 271e
        BITB   #$40                     ; D30B c540  b6: 새 색 바이트가 뒤따른다
        BEQ    loc_D315                 ; D30D 2706
        LDA    <<2,U                    ; D30F a642  스프라이트 바이트 1
        STA    <<-7,X                   ; D311 a719
        LEAU   <<1,U                    ; D313 3341
loc_D315
        BITB   #$20                     ; D315 c520  b5: 새 속성이 뒤따른다
        BEQ    loc_D323                 ; D317 270a
        LDA    <<3,X                    ; D319 a603  y의 비트 8 유지
        ANDA   #$01                     ; D31B 8401
        ORA    <<2,U                    ; D31D aa42
        STA    <<3,X                    ; D31F a703
        LEAU   <<1,U                    ; D321 3341
loc_D323
        ANDB   #$9F                     ; D323 c49f  나머지는 호출한 쪽의 것
        ORB    <script_event            ; D325 daa1  모든 부분의 플래그를 합친 것
        STB    <script_event            ; D327 d7a1
loc_D329
        LDU    <<2,U                    ; D329 ee42  애니메이션은 여기서 계속된다
        LDA    ,U                       ; D32B a6c4
        BEQ    loc_D335                 ; D32D 2706  0 = 멈춘다
loc_D32F
        LDB    <<1,U                    ; D32F e641  다음 그림의 코드
        STB    <<-8,X                   ; D331 e718
        LEAU   <<2,U                    ; D333 3342
loc_D335
        STA    <<-4,X                   ; D335 a71c  프레임 수와 위치
        STU    <<-6,X                   ; D337 ef1a
loc_D339
        LEAX   <$18,X                   ; D339 308818  다음 부분
        DEC    <tmpa2                   ; D33C 0aa2
        BNE    loc_D2F9                 ; D33E 26b9
        LDX    <tmpa8                   ; D340 9ea8
        RTS                             ; D342 39

* x 방향으로 왕복: 속도 += 가속도(+6). 한계(+$1E)에서 가속도가 반대로 바뀐다. 그다음 이동.
enemy_swing_x_move
        LDD    <<6,X                    ; D343 ec06
        ADDD   <<-2,X                   ; D345 e31e  x 속도
        STD    <<-2,X                   ; D347 ed1e
        BPL    loc_D350                 ; D349 2a05  절댓값
        COMA                            ; D34B 43
        COMB                            ; D34C 53
        ADDD   #$0001                   ; D34D c30001
loc_D350
        CMPD   <$1E,X                   ; D350 10a3881e  한계에 도달했는가?
        BCS    enemy_move               ; D354 2539
        LDD    <<6,X                    ; D356 ec06  가속도를 뒤집는다
        COMA                            ; D358 43
        COMB                            ; D359 53
        ADDD   #$0001                   ; D35A c30001
        STD    <<6,X                    ; D35D ed06
        BRA    enemy_move               ; D35F 202e

* y 방향으로 왕복: y 속도와 가속도 +$12 로 같은 일을 한다.
enemy_swing_y_move
        LDD    <$12,X                   ; D361 ec8812
        ADDD   ,X                       ; D364 e384  y 속도
        STD    ,X                       ; D366 ed84
        BPL    loc_D36F                 ; D368 2a05  절댓값
        COMA                            ; D36A 43
        COMB                            ; D36B 53
        ADDD   #$0001                   ; D36C c30001
loc_D36F
        CMPD   <$1E,X                   ; D36F 10a3881e  한계에 도달했는가?
        BCS    enemy_move               ; D373 251a
        LDD    <$12,X                   ; D375 ec8812  가속도를 뒤집는다
        COMA                            ; D378 43
        COMB                            ; D379 53
        ADDD   #$0001                   ; D37A c30001
        STD    <$12,X                   ; D37D ed8812
        BRA    enemy_move               ; D380 200d

* 가속도 +6(x)과 +$12 (y)를 속도에 더한 뒤 이동한다.
enemy_accel_xy_move
        LDD    <<6,X                    ; D382 ec06
        ADDD   <<-2,X                   ; D384 e31e  x 속도
        STD    <<-2,X                   ; D386 ed1e

* 가속도 +$12 를 y 속도에 더한 뒤(낙하) 이동한다.
enemy_accel_y_move
        LDD    <$12,X                   ; D388 ec8812
        ADDD   ,X                       ; D38B e384  y 속도
        STD    ,X                       ; D38D ed84

* 속도를 위치에 더한다: x += 워드 -2, y += 워드 0, 프레임마다 8.8 픽셀.
enemy_move
        STA    <saved_a                 ; D38F 97e7
        LDA    #$0B                     ; D391 860b
        STA    IO_BANKSWITCH            ; D393 b77000
        LDA    <saved_a                 ; D396 96e7
        JMP    en_move                  ; D398 7e7092  코드는 뱅크 B에 있다

* 바라보는 방향(-3)에서 원하는 방향(+$18)까지 가장 짧은 회전. 방향 0-15. 출력: B = turn_step = -7 ~ 8.
turn_amount
        STA    <saved_a                 ; D39B 97e7
        LDA    #$0B                     ; D39D 860b
        STA    IO_BANKSWITCH            ; D39F b77000  표는 뱅크 B에 있다
        LDA    <saved_a                 ; D3A2 96e7
        LDA    <<-3,X                   ; D3A4 a61d  바라보는 방향: 표의 행
        LDB    <$18,X                   ; D3A6 e68818  방향: 열
        LDU    #turn_table              ; D3A9 ce7202
        LSLA                            ; D3AC 48  16열
        LSLA                            ; D3AD 48
        LSLA                            ; D3AE 48
        LSLA                            ; D3AF 48
        STA    <tmpa0                   ; D3B0 97a0
        ADDB   <tmpa0                   ; D3B2 dba0
        CLRA                            ; D3B4 4f
        LDB    D,U                      ; D3B5 e6cb  부호 있는 단계 수
        STB    <turn_step               ; D3B7 d7da
        RTS                             ; D3B9 39

* 공격할 플레이어를 고른다: 맞을 수 있는 쪽 중 가까운 플레이어. 출력: Y와 워드 +$1E = 플레이어 기록, +2 의 플래그 b1 = 플레이어 2.
target_nearest_player
        LDA    p1_obj                   ; D3BA b61200
        ANDA   #$40                     ; D3BD 8440  플레이어 1: 맞을 수 있는가?
        BEQ    loc_D408                 ; D3BF 2747  아님: 상태와 관계없이 플레이어 2
        LDA    p2_obj                   ; D3C1 b612c0
        ANDA   #$40                     ; D3C4 8440  플레이어 2: 맞을 수 있는가?
        BEQ    loc_D3F9                 ; D3C6 2731  아님: 플레이어 1
        CLRA                            ; D3C8 4f
        LDB    <<-$0C,X                 ; D3C9 e614
        SUBB   p1_pos_h                 ; D3CB f01204  둘 다: 플레이어 1까지의 x 거리(하위 바이트)
        BCC    loc_D3D1                 ; D3CE 2401
        NEGB                            ; D3D0 50
loc_D3D1
        STD    <tmpa2                   ; D3D1 dda2
        LDB    <<-$0A,X                 ; D3D3 e616
        SUBB   p1_pos_v                 ; D3D5 f01206  y 거리
        BCC    loc_D3DB                 ; D3D8 2401
        NEGB                            ; D3DA 50
loc_D3DB
        ADDD   <tmpa2                   ; D3DB d3a2  둘의 합
        STD    <tmpa2                   ; D3DD dda2
        CLRA                            ; D3DF 4f
        LDB    <<-$0C,X                 ; D3E0 e614
        SUBB   p2_pos_h                 ; D3E2 f012c4  플레이어 2도 같음
        BCC    loc_D3E8                 ; D3E5 2401
        NEGB                            ; D3E7 50
loc_D3E8
        STD    <tmpa4                   ; D3E8 dda4
        LDB    <<-$0A,X                 ; D3EA e616
        SUBB   p2_pos_v                 ; D3EC f012c6  y 거리
        BCC    loc_D3F2                 ; D3EF 2401
        NEGB                            ; D3F1 50
loc_D3F2
        ADDD   <tmpa4                   ; D3F2 d3a4  합
        CMPD   <tmpa2                   ; D3F4 1093a2  플레이어 2가 더 가까운가?
        BCS    loc_D408                 ; D3F7 250f
loc_D3F9
        LDY    #p1_rec                  ; D3F9 108e1210  플레이어 1
        LDA    <<2,X                    ; D3FD a602
        ANDA   #$FD                     ; D3FF 84fd  b1 = 0: 플레이어 1
        STA    <<2,X                    ; D401 a702
        STY    <$1E,X                   ; D403 10af881e
        RTS                             ; D407 39
loc_D408
        LDY    #p2_rec                  ; D408 108e12d0  플레이어 2
        LDA    <<2,X                    ; D40C a602
        ORA    #$02                     ; D40E 8a02  b1 = 1: 플레이어 2
        STA    <<2,X                    ; D410 a702
        STY    <$1E,X                   ; D412 10af881e
        RTS                             ; D416 39

* 출력: 바이트 +$18 = 적에서 표적(+$1E)으로 향하는 방향 0-15. 표적이 맞을 수 없으면 그대로.
aim_at_target
        STA    <saved_a                 ; D417 97e7
        LDA    #$0B                     ; D419 860b
        STA    IO_BANKSWITCH            ; D41B b77000
        LDA    <saved_a                 ; D41E 96e7
        JMP    en_direction_to_target   ; D420 7e70b9  코드는 뱅크 B에 있다

* 출력: A = 의사 난수. 스크롤 거리, 두 플레이어의 x, 프레임 카운터, 직전 값으로 만든다.
random  LDA    <scroll_y_dist_lo        ; D423 96b1  스크롤 거리의 하위 바이트
        ADDA   <scroll_x_dist_lo        ; D425 9bb5
        ADDA   p1_pos_h                 ; D427 bb1204  플레이어 1의 x
        ADDA   p2_pos_h                 ; D42A bb12c4  플레이어 2의 x
        RORA                            ; D42D 46  비트를 섞는다
        RORA                            ; D42E 46
        RORA                            ; D42F 46
        ADDA   random_state             ; D430 bb3fc1  직전 값
        ADDA   <frame_count             ; D433 9b18
        LSLA                            ; D435 48  * 4 + 프레임 카운터
        LSLA                            ; D436 48
        ADDA   <frame_count             ; D437 9b18
        RORA                            ; D439 46
        RORA                            ; D43A 46
        RORA                            ; D43B 46
        STA    random_state             ; D43C b73fc1  새 상태
        RORA                            ; D43F 46
        EORA   random_state             ; D440 b83fc1
        RTS                             ; D443 39

* 보스가 죽음: 모든 적을 죽게 하고 다른 물체를 제거한다.
kill_everything
        INC    kill_all_enemies         ; D444 7c3b2c  enemy_damage_y 참조
        CLR    group1_part0             ; D447 7f1920  기록 6개의 상태, X=$1930 ~ $19A8
        CLR    group1_part1             ; D44A 7f1938
        CLR    group1_part2             ; D44D 7f1950
        CLR    group2_part0             ; D450 7f1968
        CLR    group2_part1             ; D453 7f1980
        CLR    group2_part2             ; D456 7f1998
        JSR    foes_kill_all            ; D459 bdaed9  $1660 의 기록 10 개를 상태 -1로 만든다
        JSR    cshots_blow_up           ; D45C bdb539
        JMP    shots_clear              ; D45F 7e85f0  플레이어의 탄

* 움직임 스크립트를 시작한다. 입력: U = 5바이트 단계들: 프레임, x 속도, y 속도. 끝: 0, 플래그, 포인터.
motion_script_start
        LDA    ,U                       ; D462 a6c4
        STA    <$1D,X                   ; D464 a7881d  이 단계의 프레임 수
        LDD    <<1,U                    ; D467 ec41
        STD    <<-2,X                   ; D469 ed1e  x 속도
        LDD    <<3,U                    ; D46B ec43
        STD    ,X                       ; D46D ed84  y 속도
        LEAU   <<5,U                    ; D46F 3345
        STU    <<6,X                    ; D471 ef06  다음 단계
        RTS                             ; D473 39

* 단계의 프레임을 줄이고 다음 속도를 읽는다. 출력: script_event. 플래그 b4는 x를, b5는 y를 멈추고 나머지는 호출한 쪽으로 간다. 적을 옮기지는 않는다.
motion_script_step
        STA    <saved_a                 ; D474 97e7
        LDA    #$0B                     ; D476 860b
        STA    IO_BANKSWITCH            ; D478 b77000
        LDA    <saved_a                 ; D47B 96e7
        JMP    en_move_script           ; D47D 7e7127  코드는 뱅크 B에 있다

* 이 적이 만들 적들의 목록을 시작한다. 입력: U = 항목들: 지연, 종류, x 오프셋, y 오프셋(부호 있음). 지연 0이 목록을 끝낸다.
* 출력: script_event, spawn_script_step 과 같다. 첫 지연이 0이면 첫 적을 바로 만든다.
spawn_script_start
        CLR    <script_event            ; D480 0fa1
        STU    <<6,X                    ; D482 ef06  목록 안의 위치, x 가속도의 바이트를 쓴다
        LDA    ,U                       ; D484 a6c4  프레임 단위 지연
        STA    <$1D,X                   ; D486 a7881d
        BEQ    loc_D49C                 ; D489 2711  바로
        RTS                             ; D48B 39

* 목록이 진행되는 동안 매 프레임. 출력: script_event 0 = 대기 중, 1 = 적이 만들어짐(spawn_last), $FF = 목록이 끝남.
spawn_script_step
        CLR    <script_event            ; D48C 0fa1
        LDA    <$1D,X                   ; D48E a6881d  지연
        BEQ    loc_D499                 ; D491 2706  0 = 목록이 끝남
        DEC    <$1D,X                   ; D493 6a881d
        BEQ    loc_D49C                 ; D496 2704  만들 때가 됨
        RTS                             ; D498 39
loc_D499
        DEC    <script_event            ; D499 0aa1  $FF
        RTS                             ; D49B 39
loc_D49C
        LDU    <<6,X                    ; D49C ee06
        LDA    <<1,U                    ; D49E a641  유형
        LDU    #enemy_layouts           ; D4A0 cefaf3  종류별 배치
        LDB    A,U                      ; D4A3 e6c6
        STD    spawn_type               ; D4A5 fd3b06
        LDU    <<6,X                    ; D4A8 ee06  다시 목록 항목
        LDB    <<2,U                    ; D4AA e642  x 오프셋
        SEX                             ; D4AC 1d  부호 있음
        ADDD   <<-$0D,X                 ; D4AD e313
        ANDA   #$01                     ; D4AF 8401  9비트
        STD    spawn_x                  ; D4B1 fd3b02
        LDA    <<3,X                    ; D4B4 a603  A = 속성, 그 b0 = y의 비트 8
        LDB    <<-$0A,X                 ; D4B6 e616
        STD    <tmpa4                   ; D4B8 dda4
        LDB    <<3,U                    ; D4BA e643  y 오프셋
        SEX                             ; D4BC 1d
        ADDD   <tmpa4                   ; D4BD d3a4
        ANDA   #$01                     ; D4BF 8401  비트 8만 유지
        STD    spawn_y                  ; D4C1 fd3b04
        LDD    spawn_type               ; D4C4 fc3b06  종류와 배치
        STX    <tmpa8                   ; D4C7 9fa8  enemy_spawn 이 X를 바꾼다
        JSR    enemy_spawn              ; D4C9 bdce22
        BCS    loc_D4D6                 ; D4CC 2508  만들었음
        LDX    <tmpa8                   ; D4CE 9ea8
        LDA    #$01                     ; D4D0 8601  빈 슬롯 없음: 다음 프레임에 다시 시도
        STA    <$1D,X                   ; D4D2 a7881d
        RTS                             ; D4D5 39
loc_D4D6
        LDX    <tmpa8                   ; D4D6 9ea8
        LDU    <<6,X                    ; D4D8 ee06  다음 항목
        LEAU   <<4,U                    ; D4DA 3344
        STU    <<6,X                    ; D4DC ef06
        LDA    ,U                       ; D4DE a6c4
        STA    <$1D,X                   ; D4E0 a7881d  그 지연, 0이면 목록 끝
        INC    <script_event            ; D4E3 0ca1  1 = 만들어짐
        RTS                             ; D4E5 39

* 출력: 표적 +$1E 쪽으로 향하는 가속도 +6(x)과 +$12 (y), 거리별 표에서.
accel_to_target
        STA    <saved_a                 ; D4E6 97e7
        LDA    #$0B                     ; D4E8 860b
        STA    IO_BANKSWITCH            ; D4EA b77000
        LDA    <saved_a                 ; D4ED 96e7
        JMP    en_speed_to_target       ; D4EF 7e71a3  코드는 뱅크 B에 있다

* 이 적 종류의 점수를 +2 의 플래그 b1이 가리키는 플레이어에게 준다.
enemy_score
        LDA    <<2,X                    ; D4F2 a602
        LDB    <<-$0F,X                 ; D4F4 e611
        LDU    #enemy_scores            ; D4F6 cef411  종류별 점수 번호
        LDB    B,U                      ; D4F9 e6c5
        BITA   #$02                     ; D4FB 8502  플레이어 2?
        BEQ    loc_D501                 ; D4FD 2702
        ORB    #$80                     ; D4FF ca80  인자 b7 = 플레이어 2
loc_D501
        LDA    #$04                     ; D501 8604  명령 4: 점수를 더한다
        JMP    cmd_add                  ; D503 7e84a1

* 적 종류 1-6: 배경 속에서 열리고 닫히는 상자. 종류가 떨어뜨릴 무기 아이템을 정한다: 1 연사, 2 레이저, 3 기관총, 4 스프레드, 5 파이어, 6 배리어. 1과 6은 어느 목록에도 없다.
* 닫혀 있으면 장갑이 있고 내구력 255, 열려 있으면 한 번 맞고 파괴된다.
* 관찰: 팔각형 상자, 닫히면 파란 바탕에 붉은 매, 움직이는 동안 초록, 열리면 어두운 빨강. 스테이지 0, 3, 6.
enemy_01_weapon_box
        JSR    enemy_damage_drop_item   ; D506 bdd067  파괴되면 아이템이 나온다
        LDU    #weapon_box_states       ; D509 cef4a9
        JMP    [B,U]                    ; D50C 6ed5

* 상태 0: 그림, 아이템의 종류, 크기.
weapon_box_init
        LDU    #weapon_box_opening_anims ; D50E ce60a3
        JSR    enemy_anim_start         ; D511 bdd28b
        LDA    <<-$0F,X                 ; D514 a611  종류 1-6이 ..
        DECA                            ; D516 4a
        STA    <$16,X                   ; D517 a78816  .. 아이템 0-5를 준다
        LDA    <<-$10,X                 ; D51A a610
        ORA    #$40                     ; D51C 8a40  맞을 수 있다. 버그: 바로, 화면 위에서도. 스테이지 3에서 닫힌 상자가 자기 자리보다 약 256 픽셀 아래의 탄을 받는다(중심이 8비트)
        STA    <<-$10,X                 ; D51E a710
        LDU    #weapon_box_sizes        ; D520 cef4b3  플레이어에게 무해, 피격 판정 반폭 12, 내구력 $FF
        JMP    set_sizes_hp             ; D523 7ee3f3  그 값을 설정하고 상태 1로 간다

* 상태 1: 닫힘, 화면 안쪽으로 충분히 들어올 때까지 기다린다.
weapon_box_closed
        JSR    in_window_middle         ; D526 bdd58a  창 안인가?
        BCC    loc_D533                 ; D529 2408  아니오
        LDU    #weapon_box_colors       ; D52B ce63fc  방패가 붉은 독수리가 있는 파랑에서 초록과 어두운 빨강으로 바뀐다
        JSR    enemy_color_start        ; D52E bdd20b
        INC    <<-$0E,X                 ; D531 6c12  상태 2: 열기
loc_D533
        JMP    enemy_free_if_outside    ; D533 7ecfc9

* 상태 2: 열리는 애니메이션.
weapon_box_opening
        JSR    enemy_color_step         ; D536 bdd244
        JSR    enemy_anim_step          ; D539 bdd2e8
        LDA    <script_event            ; D53C 96a1
        BEQ    loc_D555                 ; D53E 2715  이벤트 없음
        BMI    loc_D549                 ; D540 2b07  b7: 열림
        LDA    #$01                     ; D542 8601  이벤트 1: 이제부터 한 번 맞으면 충분하다
        STA    <$1A,X                   ; D544 a7881a
        BRA    loc_D555                 ; D547 200c
loc_D549
        LDA    #$40                     ; D549 8640  64 프레임 동안 열림
        STA    <$15,X                   ; D54B a78815
        LDB    #$2F                     ; D54E c62f
        JSR    sound_request            ; D550 bd89a3
        INC    <<-$0E,X                 ; D553 6c12  상태 3
loc_D555
        JMP    enemy_free_if_outside    ; D555 7ecfc9

* 상태 3: 열림. 64 프레임 뒤나 화면 가장자리 근처에서 닫힌다.
weapon_box_open
        JSR    in_window_middle         ; D558 bdd58a
        BCC    loc_D565                 ; D55B 2408  창을 벗어남: 닫는다
        JSR    enemy_color_step         ; D55D bdd244
        DEC    <$15,X                   ; D560 6a8815  시간이 다 됐나?
        BNE    loc_D56D                 ; D563 2608
loc_D565
        LDU    #weapon_box_closing_anims ; D565 ce60a5  닫히는 애니메이션
        JSR    enemy_anim_start         ; D568 bdd28b
        INC    <<-$0E,X                 ; D56B 6c12  상태 4
loc_D56D
        JMP    enemy_free_if_outside    ; D56D 7ecfc9

* 상태 4: 닫히는 애니메이션, 그다음 다시 상태 1.
weapon_box_closing
        JSR    enemy_color_step         ; D570 bdd244
        JSR    enemy_anim_step          ; D573 bdd2e8
        LDA    <script_event            ; D576 96a1
        BEQ    loc_D587                 ; D578 270d  이벤트 없음
        BMI    loc_D583                 ; D57A 2b07  b7: 닫힘
        LDA    #$FF                     ; D57C 86ff  이벤트 1: 다시 장갑 있음
        STA    <$1A,X                   ; D57E a7881a
        BRA    loc_D587                 ; D581 2004
loc_D583
        LDA    #$01                     ; D583 8601  상태 1 로 복귀
        STA    <<-$0E,X                 ; D585 a712
loc_D587
        JMP    enemy_free_if_outside    ; D587 7ecfc9

* 창 x $20-$E0, y $10-$E0 으로 하는 in_window.
in_window_middle
        LDU    #middle_window           ; D58A cef4b6

* 입력: U = x 최소, x 최대, y 최소, y 최대(워드). 출력: 캐리 설정 = 안. 스크롤 방향만 검사한다: 스테이지 종류 0-2는 y, 3-5는 x.
* script_event를 0으로 한다.
in_window
        STA    <saved_a                 ; D58D 97e7
        LDA    #$0B                     ; D58F 860b
        STA    IO_BANKSWITCH            ; D591 b77000
        LDA    <saved_a                 ; D594 96e7
        JMP    en_in_range              ; D596 7e6f18  코드는 뱅크 B에 있다
