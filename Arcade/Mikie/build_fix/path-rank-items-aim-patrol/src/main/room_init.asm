* room_init.asm - $78FB 부터

* ---- room3_init: 방 3(계단으로 이어진 층 구조)의 초기 배치
* obj16에 고정 그림 하나, obj13에 추격자 하나를 놓는다. 추격자의 나머지는 방 1과 같은 코드(hall_chaser_init)가 정한다.
room3_init
        LDU    #room3_prop16            ; 78FB ced747   고정 그림(obj16)의 견본
        LDX    #obj16_on                ; 78FE 8e2f80
        JSR    load_object              ; 7901 bd7826   견본을 객체로 복사
        LDX    #obj13_ix                ; 7904 8e2ee8   추격자 obj13
        INC    <<-$10,X                 ; 7907 6c10     첫째 스프라이트 켜기
        INC    <$18,X                   ; 7909 6c8818   둘째 스프라이트 켜기
        LDA    <entry_y                 ; 790C 9688     들어온 문의 y를 기준으로
        SUBA   #$0C                     ; 790E 800c     문보다 $0C 아래(값이 작을수록 화면 아래)
        STA    <<-$0A,X                 ; 7910 a716     첫째 스프라이트의 y
        ADDA   #$10                     ; 7912 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 7914 a7881e   둘째 스프라이트의 y
        LDA    #$E0                     ; 7917 86e0     일단 오른쪽 끝에 둔다. 곧 $D5B5 표의 값으로 바뀐다
        STA    <<-$0C,X                 ; 7919 a714     첫째 스프라이트의 x
        STA    <$1C,X                   ; 791B a7881c
        JMP    hall_chaser_init         ; 791E 7e7897   속도, 시작 x, 애니메이션은 방 1과 함께 처리

* ---- room4_init: 방 4의 초기 배치
* 가로 2장짜리 고정 물체 5개(obj5-obj8, obj14)와 추격자 둘(obj9, obj13)을 놓고, 세 곳의 남은 개수를 채운다.
room4_init
        LDU    #room4_props             ; 7921 ced773   물체 5개의 좌표 (x1, y1, x2, y2)
        LDA    #$05                     ; 7924 8605     물체 5개
        STA    <tmp_50                  ; 7926 9750
loc_7928
        LDX    #room4_prop_objs         ; 7928 8ed787   어느 객체 칸을 쓸지 정한 포인터 표
        LDA    #$05                     ; 792B 8605     5 - 남은 수 = 몇 번째 물체인지
        SUBA   <tmp_50                  ; 792D 9050
        LSLA                            ; 792F 48
        LDX    A,X                      ; 7930 ae86     X = 그 객체의 +$10
        LDD    ,U++                     ; 7932 ecc1     첫째 스프라이트 좌표
        STA    <<-$0C,X                 ; 7934 a714
        STB    <<-$0A,X                 ; 7936 e716
        LDD    ,U++                     ; 7938 ecc1     둘째 스프라이트 좌표 (첫째의 오른쪽 16픽셀)
        STA    <$1C,X                   ; 793A a7881c
        STB    <$1E,X                   ; 793D e7881e
        LDA    #$30                     ; 7940 8630     속성 $30
        STA    <<-7,X                   ; 7942 a719
        STA    <$21,X                   ; 7944 a78821
        LDA    #$E7                     ; 7947 86e7     두 장 모두 타일 $E7
        STA    <<-8,X                   ; 7949 a718
        STA    <$20,X                   ; 794B a78820
        INC    <$18,X                   ; 794E 6c8818   둘째 스프라이트 켜기
        INC    <<-$10,X                 ; 7951 6c10     첫째 스프라이트 켜기
        DEC    <tmp_50                  ; 7953 0a50     다음 물체로
        BNE    loc_7928                 ; 7955 26d1
        LDX    #obj9_on                 ; 7957 8e2df8   추격자 1: obj9
        LDB    #$02                     ; 795A c602     속도 표에서 2번 줄
        LDY    #level_tbl_room4         ; 795C 108ef044
        JSR    level_param              ; 7960 bdadbf   난이도에 맞는 속도 번호를 B로 받는다
        ORB    #$40                     ; 7963 ca40     애니메이션 표 2번($E0A9)을 쓰는 캐릭터
        LDA    #$01                     ; 7965 8601     +$26 = 1: 추적 방식 선택($AF8C에서 검사)
        STD    <$26,X                   ; 7967 ed8826   +$26과 +$27을 함께 저장
        LDU    #room4_chaser9           ; 796A ced6d9   시작 위치와 모습
        JSR    load_object              ; 796D bd7826
        LDX    #obj13_on                ; 7970 8e2ed8   추격자 2: obj13
        LDB    #$01                     ; 7973 c601     속도 표에서 1번 줄
        LDY    #level_tbl_room4         ; 7975 108ef044
        JSR    level_param              ; 7979 bdadbf
        LDA    #$01                     ; 797C 8601     +$26 = 1
        ORB    #$60                     ; 797E ca60     애니메이션 표 3번($DE73)
        STD    <$26,X                   ; 7980 ed8826
        LDU    #room4_chaser13          ; 7983 ced66b   obj13의 견본
        JSR    load_object              ; 7986 bd7826
        LDA    #$03                     ; 7989 8603     처음에는 위를 본다
        STA    obj13_dir                ; 798B b72ee5
        LDA    <visits_stage4           ; 798E 968e     방 4를 지금까지 얼마나 했는지에 따라
        CMPA   #$02                     ; 7990 8102     2 이상이면 아래 세 곳을 채우지 않는다
        BCC    loc_799D                 ; 7992 2409

* ---- fill_three_stocks: 방 4, 5의 세 곳에 있는 남은 개수를 각각 3으로 채운다
* $2B0D-$2B0F는 $8A31 부근에서 0인지 검사되고, 방을 나갈 때($C385) 합계가 보너스 점수 표의 색인이 된다.
fill_three_stocks
        LDD    #$0303                   ; 7994 cc0303   두 곳을 한 번에 3으로
        STD    item_stock0              ; 7997 fd2b0d
        STA    item_stock2              ; 799A b72b0f   나머지 한 곳도 3
loc_799D
        RTS                             ; 799D 39

* ---- room5_init: 방 5의 초기 배치
* 추격자 셋(obj9, obj13, obj10)과 고정 물체 다섯(obj5-obj8, obj14)을 놓는다.
room5_init
        LDX    #obj9_on                 ; 799E 8e2df8   추격자 1: obj9
        LDB    #$02                     ; 79A1 c602     속도 표에서 2번 줄
        BSR    set_room5_chaser_speed   ; 79A3 8d33     속도와 애니메이션 종류
        LDU    #room5_chaser9           ; 79A5 ced697   시작 위치와 모습
        JSR    load_object              ; 79A8 bd7826
        LDX    #obj13_on                ; 79AB 8e2ed8   추격자 2: obj13
        LDB    #$01                     ; 79AE c601     속도 표에서 1번 줄
        BSR    set_room5_chaser_speed   ; 79B0 8d26
        LDU    #room5_chaser13          ; 79B2 ced6c3   obj13의 견본
        JSR    load_object              ; 79B5 bd7826
        TST    <retry_flag              ; 79B8 0d82     방을 처음부터 시작하는 때가 아니면
        BNE    loc_79C1                 ; 79BA 2605     방향은 견본 그대로 둔다
        LDA    #$03                     ; 79BC 8603     처음 시작이면 위를 본다
        STA    obj13_dir                ; 79BE b72ee5
loc_79C1
        LDA    <visits_room5            ; 79C1 968f     방 5의 진행 정도
        CMPA   #$02                     ; 79C3 8102     2 미만일 때만
        BCC    loc_79C9                 ; 79C5 2402
        BSR    fill_three_stocks        ; 79C7 8dcb     세 곳에 3개씩 채운다
loc_79C9
        LDX    #obj10_on                ; 79C9 8e2e30   추격자 3: obj10
        LDB    #$04                     ; 79CC c604     속도 표에서 4번 줄
        BSR    set_room5_chaser_speed   ; 79CE 8d08
        LDU    #room5_chaser10          ; 79D0 ced6ad   obj10의 견본
        JSR    load_object              ; 79D3 bd7826
        BRA    loc_79E7                 ; 79D6 200f     이어서 고정 물체를 놓는다

* ---- set_room5_chaser_speed: 방 5 추격자의 +$26, +$27을 정한다
* 입력: X = 객체 시작, B = 속도 표($F08C)의 줄 번호
set_room5_chaser_speed
        LDY    #level_tbl_room5         ; 79D8 108ef08c
        JSR    level_param              ; 79DC bdadbf   난이도에 맞는 속도 번호 -> B
        LDA    #$01                     ; 79DF 8601     +$26 = 1
        ORB    #$40                     ; 79E1 ca40     애니메이션 표 2번
        STD    <$26,X                   ; 79E3 ed8826   +$26, +$27 저장
        RTS                             ; 79E6 39
loc_79E7
        LDU    #room5_props             ; 79E7 ced5bb   고정 물체 5개의 좌표
        LDX    #obj5_on                 ; 79EA 8e2d18   네 개는 obj5부터 연달아
        LDA    #$04                     ; 79ED 8604
        BSR    place_wide_props         ; 79EF 8d05     네 개를 놓는다
        LDA    #$01                     ; 79F1 8601     마지막 하나는
        LDX    #obj14_on                ; 79F3 8e2f10   떨어져 있는 obj14 칸에 놓고 끝낸다

* ---- place_wide_props: 좌우 대칭인 고정 물체를 A개 놓는다
* 입력: U = (x, y) 목록, X = 첫 객체의 시작, A = 개수. 같은 타일 $D3을 뒤집어 오른쪽 반쪽으로 쓴다.
place_wide_props
        STA    <tmp_50                  ; 79F6 9750     남은 개수
loc_79F8
        LDD    ,U++                     ; 79F8 ecc1     A = x, B = y
        STA    ,X                       ; 79FA a784     x가 0이 아니므로 그대로 사용 중 표시가 된다
        STA    <$28,X                   ; 79FC a78828   둘째 스프라이트도 켜기
        STA    <<4,X                    ; 79FF a704
        ADDA   #$10                     ; 7A01 8b10     오른쪽 반쪽은 16픽셀 옆
        STA    <$2C,X                   ; 7A03 a7882c
        STB    <<6,X                    ; 7A06 e706     두 장의 y는 같다
        STB    <$2E,X                   ; 7A08 e7882e
        LDD    #$D370                   ; 7A0B ccd370   타일 $D3, 속성 $70
        STD    <<8,X                    ; 7A0E ed08
        LDB    #$50                     ; 7A10 c650     오른쪽은 속성 $50 (비트 5만 다르다)
        STD    <$30,X                   ; 7A12 ed8830
        LEAX   <$38,X                   ; 7A15 308838   다음 객체
        DEC    <tmp_50                  ; 7A18 0a50     개수만큼 되풀이
        BNE    loc_79F8                 ; 7A1A 26dc
        RTS                             ; 7A1C 39

* ---- room6_init: 방 6의 초기 배치
* 고정 물체 여섯(obj4-obj9)과 추격자 셋(obj1-obj3)을 놓는다.
room6_init
        LDU    #room6_props             ; 7A1D ced5c5   고정 물체의 (x, y) 목록
        LDX    #obj4_ix                 ; 7A20 8e2cf0   obj4부터
        LDA    #$06                     ; 7A23 8606     여섯 개
        STA    <tmp_50                  ; 7A25 9750
loc_7A27
        BSR    place_room6_prop         ; 7A27 8d51     하나 놓고
        LEAX   <$38,X                   ; 7A29 308838   다음 객체로
        DEC    <tmp_50                  ; 7A2C 0a50
        BNE    loc_7A27                 ; 7A2E 26f7
        LDX    #obj1_on                 ; 7A30 8e2c38   추격자 1: obj1
        LDB    #$02                     ; 7A33 c602     속도 표에서 2번 줄
        LDY    #level_tbl_room4         ; 7A35 108ef044
        JSR    level_param              ; 7A39 bdadbf   난이도에 맞는 속도 번호
        ORB    #$A0                     ; 7A3C caa0     애니메이션 표 5번($E12D)
        CLRA                            ; 7A3E 4f       +$26 = 0
        STD    <$26,X                   ; 7A3F ed8826
        LDU    #room6_chaser1           ; 7A42 ced6ef   시작 위치와 모습
        JSR    load_object              ; 7A45 bd7826
        LDX    #obj2_on                 ; 7A48 8e2c70   추격자 2: obj2
        LDB    #$01                     ; 7A4B c601     속도 표에서 1번 줄
        LDY    #level_tbl_room4         ; 7A4D 108ef044
        JSR    level_param              ; 7A51 bdadbf
        CLRA                            ; 7A54 4f       +$26 = 0
        ORB    #$A0                     ; 7A55 caa0     애니메이션 표 5번
        STD    <$26,X                   ; 7A57 ed8826
        LDU    #room6_chaser2           ; 7A5A ced705   obj2의 견본
        JSR    load_object              ; 7A5D bd7826
        LDX    #obj3_on                 ; 7A60 8e2ca8   추격자 3: obj3
        LDB    #$01                     ; 7A63 c601     속도 표에서 1번 줄
        LDY    #level_tbl_room4         ; 7A65 108ef044
        JSR    level_param              ; 7A69 bdadbf
        LDA    #$01                     ; 7A6C 8601     셋 중 이것만 +$26 = 1
        ORB    #$A0                     ; 7A6E caa0     애니메이션 표 5번
        STD    <$26,X                   ; 7A70 ed8826
        LDU    #room6_chaser3           ; 7A73 ced71b   obj3의 견본
        JSR    load_object              ; 7A76 bd7826
        RTS                             ; 7A79 39

* ---- place_room6_prop: 방 6의 고정 물체 하나를 놓는다 (X = 객체+$10, U = 좌표)
place_room6_prop
        LDD    ,U++                     ; 7A7A ecc1     A = x, B = y
        STA    <<-$10,X                 ; 7A7C a710     x를 그대로 사용 중 표시로 쓴다
        STA    <$18,X                   ; 7A7E a78818
        STA    <<-$0C,X                 ; 7A81 a714
        ADDA   #$10                     ; 7A83 8b10     오른쪽 반쪽은 16픽셀 옆
        STA    <$1C,X                   ; 7A85 a7881c
        STB    <<-$0A,X                 ; 7A88 e716     두 장의 y는 같다
        STB    <$1E,X                   ; 7A8A e7881e
        LDD    #$F470                   ; 7A8D ccf470   타일 $F4, 속성 $70
        STD    <<-8,X                   ; 7A90 ed18
        LDB    #$50                     ; 7A92 c650     오른쪽 반쪽은 속성 $50으로 뒤집는다
        STD    <$20,X                   ; 7A94 ed8820
        RTS                             ; 7A97 39

* ---- player_room_init: 방을 시작할 때 문 표와 주인공을 준비한다
* 시작 위치는 세 가지다. (1) 방 0을 처음부터 시작: 7번 자리에 앉은 채. (2) 계단 방(1, 3)이거나 다른 방에서
* 걸어 들어온 때(retry_flag가 0이 아님): $D641 표의 문 앞. (3) 그 밖의 방을 다시 시작: 기억해 둔 문 앞(entry_x, entry_y).
player_room_init
        JSR    init_door_table          ; 7A98 bd7b8d   문 22개의 표를 만든다
        CLR    <stage_ready             ; 7A9B 0f85     등장 연출이 아직 끝나지 않음
        LDB    #$05                     ; 7A9D c605     속도 번호 5 = 기본 속도
        LDA    <obj11_joined            ; 7A9F 9684     ? obj11이 따라다니는 상태인가 (obj11_joined는 $98AD에서 켜진다)
        BEQ    loc_7AB0                 ; 7AA1 270d
        LDB    #$04                     ; 7AA3 c604     그렇다면 속도 번호 4 = 15/16 배로 조금 느리게
        LDA    #$01                     ; 7AA5 8601     두 스프라이트 모두 켠다
        STA    obj11_on                 ; 7AA7 b72e68   obj11을 다시 켠다
        STA    obj11_on2                ; 7AAA b72e90
        CLR    obj11_dir                ; 7AAD 7f2e75   obj11은 오른쪽을 본다
loc_7AB0
        STB    obj0_speed               ; 7AB0 f72c27   주인공의 속도 번호
        LDX    #obj0_on                 ; 7AB3 8e2c00
        LDU    #player_template         ; 7AB6 ced627   주인공 견본(앉아 있는 모습)
        LBSR   load_object              ; 7AB9 17fd6a
        TST    <stage                   ; 7ABC 0d71     자리가 있는 방 0만
        BNE    loc_7AC9                 ; 7ABE 2609
        LDX    #obj14_on                ; 7AC0 8e2f10   빈 의자 그림(obj14)을
        LDU    #chair_template          ; 7AC3 ced63d   7번 자리에 준비한다
        LBSR   load_sprite              ; 7AC6 17fd6b   둘째 스프라이트 없이 좌표와 타일만
loc_7AC9
        LDX    #obj0_ix                 ; 7AC9 8e2c10   이제부터 X = 주인공+$10
        LDD    #$441B                   ; 7ACC cc441b   7번 자리의 좌표 (x $44, y $1B)
        STD    <<$0E,X                  ; 7ACF ed0e     마지막으로 앉은 자리의 좌표
        STD    <$12,X                   ; 7AD1 ed8812
        LDA    #$07                     ; 7AD4 8607     ? 자리 번호 7
        STA    <$14,X                   ; 7AD6 a78814
        LDA    <retry_flag              ; 7AD9 9682     이미 진행 중에 옮겨 온 방이면
        BNE    loc_7B21                 ; 7ADB 2644     문 앞에서 시작
        LDA    <stage                   ; 7ADD 9671     처음부터 시작하는 경우
        CMPA   #$01                     ; 7ADF 8101     계단 방 1은
        BEQ    loc_7B21                 ; 7AE1 273e     항상 문 앞에서 시작
        CMPA   #$03                     ; 7AE3 8103
        BEQ    loc_7B21                 ; 7AE5 273a     계단 방 3도 마찬가지
        CMPA   #$00                     ; 7AE7 8100
        BNE    loc_7AFD                 ; 7AE9 2612     방 2, 4, 5, 6은 기억해 둔 문 앞에서
        LDA    #$01                     ; 7AEB 8601     방 0: 상태 1 = 자리에 있음
        STA    <<-$0F,X                 ; 7AED a711
        LDA    #$05                     ; 7AEF 8605     비트 0 = 앉음, 비트 2 = 자리 앞 구역 안
        STA    <<2,X                    ; 7AF1 a702
        LDD    #seat_row3               ; 7AF3 cce1d7   7번 자리의 구역 기록
        STD    <<4,X                    ; 7AF6 ed04
        LDA    #$1E                     ; 7AF8 861e     일어설 때 돌아갈 y
        STA    <<$0D,X                  ; 7AFA a70d
        RTS                             ; 7AFC 39
loc_7AFD
        LDB    #$01                     ; 7AFD c601     화면 아래쪽을 보고
        STB    <<-3,X                   ; 7AFF e71d
        LDU    #anim_player             ; 7B01 cedd71   걷는 모습
        JSR    anim_set                 ; 7B04 bd6679
        JSR    set_dir_velocity         ; 7B07 bd7de9   방향에 맞는 속도를 정한다
        JSR    stub_8729                ; 7B0A bd8729   빈 루틴 (아무 일도 하지 않음)
        JSR    stub_8728                ; 7B0D bd8728   이것도 빈 루틴
        LDD    <entry_x                 ; 7B10 dc87     A = 문의 x, B = 문의 y (entry_x, entry_y)
        STA    <<-$0C,X                 ; 7B12 a714     두 스프라이트의 x
        STA    <$1C,X                   ; 7B14 a7881c
        SUBB   #$0A                     ; 7B17 c00a     문보다 10픽셀 아래
        STB    <<-$0A,X                 ; 7B19 e716     첫째 스프라이트의 y
        ADDB   #$10                     ; 7B1B cb10     둘째 스프라이트는 16픽셀 위
        STB    <$1E,X                   ; 7B1D e7881e
        RTS                             ; 7B20 39
loc_7B21
        LDX    #obj0_ix                 ; 7B21 8e2c10
        LDA    <entry_pos               ; 7B24 9672     어느 문으로 들어왔는지
        ANDA   #$0F                     ; 7B26 840f     하위 4비트만 위치 번호
        LDU    #door_front_pos          ; 7B28 ced641   문 앞 좌표 표, 항목은 (y, x)
        LSLA                            ; 7B2B 48
        LEAU   A,U                      ; 7B2C 33c6
        LDD    ,U                       ; 7B2E ecc4     A = y, B = x
        STB    <<-$0C,X                 ; 7B30 e714     첫째 스프라이트의 x
        STA    <<-$0A,X                 ; 7B32 a716     첫째 스프라이트의 y
        ADDA   #$10                     ; 7B34 8b10     둘째 스프라이트는 16픽셀 위
        STB    <$1C,X                   ; 7B36 e7881c
        STA    <$1E,X                   ; 7B39 a7881e
        LDB    #$01                     ; 7B3C c601     화면 아래쪽을 본다
        STB    <<-3,X                   ; 7B3E e71d
        LDU    #anim_player             ; 7B40 cedd71
        JSR    anim_set                 ; 7B43 bd6679
        JSR    set_dir_velocity         ; 7B46 bd7de9   방향에 맞는 속도
        JSR    stub_8729                ; 7B49 bd8729   빈 루틴
        JSR    stub_8728                ; 7B4C bd8728
        LDA    <entry_zone              ; 7B4F 968a     들어온 문이 있는 층의 구간 번호
        STA    <<-$0E,X                 ; 7B51 a712     계단 방에서 쓰는 구간 번호(+2)로
        RTS                             ; 7B53 39

* ---- init_student_params: 방 0의 자리 9개(obj2-obj10)에 밀기 관련 수치를 넣는다
* 마친 바퀴 수(최대 2)로 $D5D1 표에서 4바이트 묶음 두 개를 고른다. 1번과 9번 자리만 둘째 묶음을 쓴다.
init_student_params
        LDX    #obj2_ix                 ; 7B54 8e2c80   1번 자리의 학생부터
        LDU    #student_param_tbl       ; 7B57 ced5d1
        LDA    <loops_done              ; 7B5A 9683     바퀴를 많이 돌았을수록
        CMPA   #$02                     ; 7B5C 8102     세 단계까지만
        BLS    loc_7B62                 ; 7B5E 2302
        LDA    #$02                     ; 7B60 8602
loc_7B62
        LSLA                            ; 7B62 48       2바이트 포인터 색인
        LDU    A,U                      ; 7B63 eec6
        TFR    U,Y                      ; 7B65 1f32     Y = 이 단계의 수치 묶음
        LDA    #$09                     ; 7B67 8609     자리 9개
        STA    <tmp_50                  ; 7B69 9750
loc_7B6B
        TFR    Y,U                      ; 7B6B 1f23     묶음의 처음으로 되돌리고
        LDA    <tmp_50                  ; 7B6D 9650
        CMPA   #$09                     ; 7B6F 8109     9가 남음 = 1번 자리
        BEQ    loc_7B77                 ; 7B71 2704
        CMPA   #$01                     ; 7B73 8101     1이 남음 = 9번 자리
        BNE    loc_7B79                 ; 7B75 2602
loc_7B77
        LEAU   <<4,U                    ; 7B77 3344     두 자리는 덜 밀리는 둘째 묶음
loc_7B79
        LDD    ,U                       ; 7B79 ecc4     앞 두 바이트
        STA    <<3,X                    ; 7B7B a703     +$13, +$14: 밀릴 때 한 프레임에 움직이는 양(8.8)
        STB    <<4,X                    ; 7B7D e704
        LDD    <<2,U                    ; 7B7F ec42     나머지 두 바이트
        STA    <<$0D,X                  ; 7B81 a70d     +$1D: 밀쳐진 뒤 쉬는 시간의 한도
        STB    <<$0F,X                  ; 7B83 e70f     +$1F: 용도 미확인
        LEAX   <$38,X                   ; 7B85 308838   다음 자리
        DEC    <tmp_50                  ; 7B88 0a50
        BNE    loc_7B6B                 ; 7B8A 26df
        RTS                             ; 7B8C 39

* ---- init_door_table: 문 22개의 상태 표($3120, 8바이트씩)를 만든다
* +0 문 번호(1부터), +1 열림, +2 열린 뒤 지난 시간, +3 색 RAM 주소. 끝 표시는 마지막 바이트의 비트 7.
init_door_table
        LDX    #door_slots              ; 7B8D 8e3120   문 표
        LDU    #door_color_addr         ; 7B90 ced5fb   문마다의 색 RAM 주소
        LDD    #$0080                   ; 7B93 cc0080   A = 문 번호, B = 끝 표시 $80
loc_7B96
        INCA                            ; 7B96 4c       번호는 1부터
        CMPA   #$17                     ; 7B97 8117     22개를 다 했으면 끝
        BEQ    loc_7BA7                 ; 7B99 270c
        LDY    ,U++                     ; 7B9B 10aec1
        STY    <<3,X                    ; 7B9E 10af03   문이 그려진 위치
        STA    ,X                       ; 7BA1 a784     문 번호 저장
        LEAX   <<8,X                    ; 7BA3 3008     8바이트씩
        BRA    loc_7B96                 ; 7BA5 20ef
loc_7BA7
        STB    door_tbl_end             ; 7BA7 f731cf   마지막 항목의 +7에 끝 표시
        RTS                             ; 7BAA 39

* ---- player_frame: 매 프레임 주인공 쪽 처리의 입구
player_frame
        LDA    <stage                   ; 7BAB 9671
        CMPA   #$04                     ; 7BAD 8104     던질 물건이 있는 방 4와
        BEQ    loc_7BBC                 ; 7BAF 270b
        CMPA   #$05                     ; 7BB1 8105     방 5에서는
        BEQ    loc_7BBC                 ; 7BB3 2707
loc_7BB5
        JSR    player_update            ; 7BB5 bd7c4a   주인공의 상태와 이동
        JSR    update_enemies           ; 7BB8 bda71c   이어서 주인공 주변을 살피는 처리($A71C)
        RTS                             ; 7BBB 39
loc_7BBC
        JSR    items_update             ; 7BBC bd872a   먼저 물건 집기와 던지기를 처리
        BRA    loc_7BB5                 ; 7BBF 20f4

* ---- draw_attract_pics: 대기 화면에서 가운데를 지우고 4x4 그림 두 개를 그린다
draw_attract_pics
        JSR    clear_play_area          ; 7BC1 bd7c25   가운데를 빈칸으로
        BSR    draw_pic_a               ; 7BC4 8d03     그림 1
        JMP    loc_7C13                 ; 7BC6 7e7c13   그림 2

* ---- draw_pic_a: 타일 4x4 그림 1을 VRAM에 그린다
draw_pic_a
        LDX    #vram_pic_a              ; 7BC9 8e3d28   그림 1의 위치
        STX    <tmp_51                  ; 7BCC 9f51     색칠할 때 쓰도록 위치를 남긴다
        LDU    #pic_a_tiles             ; 7BCE ced989   그림 1의 타일

* ---- draw_4x4: U의 타일 16개를 X부터 4칸씩 4줄 그린다 (한 줄 간격 $20)
draw_4x4
        LDA    #$04                     ; 7BD1 8604     네 줄
        STA    <tmp_50                  ; 7BD3 9750
loc_7BD5
        LDD    ,U++                     ; 7BD5 ecc1     한 줄의 앞 두 칸
        STD    ,X++                     ; 7BD7 ed81
        LDD    ,U++                     ; 7BD9 ecc1     뒤 두 칸
        STD    ,X                       ; 7BDB ed84
        LEAX   <$1E,X                   ; 7BDD 30881e   다음 줄의 첫 칸으로
        DEC    <tmp_50                  ; 7BE0 0a50
        BNE    loc_7BD5                 ; 7BE2 26f1
        RTS                             ; 7BE4 39

* 여기($7BE5)와 $7BF1은 들어오는 곳이 없다. 그림 1에도 색과 여백을 칠하던 코드로 보이지만 지금은 쓰이지 않는다.
        LDB    #$E0                     ; 7BE5 c6e0     그림 1의 색 (쓰이지 않음)
loc_7BE7
        LDX    <tmp_51                  ; 7BE7 9e51     그림의 VRAM 주소에서
        LEAX   >-$440,X                 ; 7BE9 3089fbc0 $400을 빼면 색 RAM, $40을 더 빼면 두 줄 앞
        LDA    #$08                     ; 7BED 8608     여백까지 여덟 줄
        BRA    loc_7C02                 ; 7BEF 2011
        LDB    #$6A                     ; 7BF1 c66a     빈칸 타일 (쓰이지 않음)

* ---- fill_pic_margin: 그림 위아래의 두 줄씩을 B 타일로 채운다
fill_pic_margin
        LDX    <tmp_51                  ; 7BF3 9e51
        LEAX   <-$40,X                  ; 7BF5 3088c0   그림보다 두 줄 앞
        BSR    fill_rows4               ; 7BF8 8d06
        LDX    <tmp_51                  ; 7BFA 9e51
        LEAX   >$80,X                   ; 7BFC 30890080 그림이 끝난 다음 줄

* ---- fill_rows4: 4칸짜리 줄을 B로 채운다 (X = 시작, $7C00은 두 줄, loc_7C02는 A줄)
fill_rows4
        LDA    #$02                     ; 7C00 8602     두 줄
loc_7C02
        STA    <tmp_50                  ; 7C02 9750
loc_7C04
        LDA    #$04                     ; 7C04 8604     한 줄에 네 칸
loc_7C06
        STB    ,X+                      ; 7C06 e780     한 칸 채우기
        DECA                            ; 7C08 4a
        BNE    loc_7C06                 ; 7C09 26fb
        LEAX   <$1C,X                   ; 7C0B 30881c   다음 줄로
        DEC    <tmp_50                  ; 7C0E 0a50
        BNE    loc_7C04                 ; 7C10 26f2
        RTS                             ; 7C12 39
loc_7C13
        LDX    #vram_pic_b              ; 7C13 8e3e6a   그림 2의 위치
        STX    <tmp_51                  ; 7C16 9f51     색칠할 때 쓰도록 남긴다
        LDU    #pic_b_tiles             ; 7C18 ced999   그림 2의 타일
        BSR    draw_4x4                 ; 7C1B 8db4
        LDB    #$EA                     ; 7C1D c6ea     여백 타일 $EA
        BSR    fill_pic_margin          ; 7C1F 8dd2
        LDB    #$C0                     ; 7C21 c6c0     색 $C0
        BRA    loc_7BE7                 ; 7C23 20c2     여백까지 여덟 줄을 칠한다

* ---- clear_play_area: 화면 가운데 13칸 x 28줄을 빈칸 타일과 색 $E0으로 채운다
clear_play_area
        LDX    #vram_play_area          ; 7C25 8e3c46
        LEAU   >-$400,X                 ; 7C28 3389fc00 U = 같은 자리의 색 RAM
        LDA    #$1C                     ; 7C2C 861c     28줄
        STA    <tmp_51                  ; 7C2E 9751
loc_7C30
        LDA    #$0D                     ; 7C30 860d     한 줄에 13칸
        STA    <tmp_50                  ; 7C32 9750
        LDD    #$6AE0                   ; 7C34 cc6ae0   A = 빈칸 타일 $6A, B = 색 $E0
loc_7C37
        STA    ,X+                      ; 7C37 a780
        STB    ,U+                      ; 7C39 e7c0
        DEC    <tmp_50                  ; 7C3B 0a50
        BNE    loc_7C37                 ; 7C3D 26f8     13칸을 다 채울 때까지
        LEAX   <$13,X                   ; 7C3F 308813   다음 줄의 첫 칸
        LEAU   <$13,U                   ; 7C42 33c813
        DEC    <tmp_51                  ; 7C45 0a51     줄 수만큼 되풀이
        BNE    loc_7C30                 ; 7C47 26e7
        RTS                             ; 7C49 39
