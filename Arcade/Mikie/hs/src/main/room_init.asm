* room_init.asm - $78E6 부터

* ---- room3_init: 방 3(계단으로 이어진 층 구조)의 초기 배치
* obj16에 고정 그림 하나, obj13에 추격자 하나를 놓는다. 추격자의 나머지는 방 1과 같은 코드(hall_chaser_init)가 정한다.
room3_init
        LDU    #room3_prop16            ; 78E6 ced5c9   고정 그림(obj16)의 견본
        LDX    #obj16_on                ; 78E9 8e2f80
        JSR    load_object              ; 78EC bd7811   견본을 객체로 복사
        LDX    #obj13_ix                ; 78EF 8e2ee8   추격자 obj13
        INC    <<-$10,X                 ; 78F2 6c10     첫째 스프라이트 켜기
        INC    <$18,X                   ; 78F4 6c8818   둘째 스프라이트 켜기
        LDA    <entry_y                 ; 78F7 9688     들어온 문의 y를 기준으로
        SUBA   #$0C                     ; 78F9 800c     문보다 $0C 아래(값이 작을수록 화면 아래)
        STA    <<-$0A,X                 ; 78FB a716     첫째 스프라이트의 y
        ADDA   #$10                     ; 78FD 8b10     둘째 스프라이트는 16픽셀 위
        STA    <$1E,X                   ; 78FF a7881e   둘째 스프라이트의 y
        LDA    #$E0                     ; 7902 86e0     일단 오른쪽 끝에 둔다. 곧 $D437 표의 값으로 바뀐다
        STA    <<-$0C,X                 ; 7904 a714     첫째 스프라이트의 x
        STA    <$1C,X                   ; 7906 a7881c
        JMP    hall_chaser_init         ; 7909 7e7882   속도, 시작 x, 애니메이션은 방 1과 함께 처리

* ---- room4_init: 방 4의 초기 배치
* 가로 2장짜리 고정 물체 5개(obj5-obj8, obj14)와 추격자 둘(obj9, obj13)을 놓고, 세 곳의 남은 개수를 채운다.
room4_init
        LDU    #room4_props             ; 790C ced5f5   물체 5개의 좌표 (x1, y1, x2, y2)
        LDA    #$05                     ; 790F 8605     물체 5개
        STA    <tmp_50                  ; 7911 9750
loc_7913
        LDX    #room4_prop_objs         ; 7913 8ed609   어느 객체 칸을 쓸지 정한 포인터 표
        LDA    #$05                     ; 7916 8605     5 - 남은 수 = 몇 번째 물체인지
        SUBA   <tmp_50                  ; 7918 9050
        LSLA                            ; 791A 48
        LDX    A,X                      ; 791B ae86     X = 그 객체의 +$10
        LDD    ,U++                     ; 791D ecc1     첫째 스프라이트 좌표
        STA    <<-$0C,X                 ; 791F a714
        STB    <<-$0A,X                 ; 7921 e716
        LDD    ,U++                     ; 7923 ecc1     둘째 스프라이트 좌표 (첫째의 오른쪽 16픽셀)
        STA    <$1C,X                   ; 7925 a7881c
        STB    <$1E,X                   ; 7928 e7881e
        LDA    #$30                     ; 792B 8630     속성 $30
        STA    <<-7,X                   ; 792D a719
        STA    <$21,X                   ; 792F a78821
        LDA    #$E7                     ; 7932 86e7     두 장 모두 타일 $E7
        STA    <<-8,X                   ; 7934 a718
        STA    <$20,X                   ; 7936 a78820
        INC    <$18,X                   ; 7939 6c8818   둘째 스프라이트 켜기
        INC    <<-$10,X                 ; 793C 6c10     첫째 스프라이트 켜기
        DEC    <tmp_50                  ; 793E 0a50     다음 물체로
        BNE    loc_7913                 ; 7940 26d1
        LDX    #obj9_on                 ; 7942 8e2df8   추격자 1: obj9
        LDB    #$02                     ; 7945 c602     속도 표에서 2번 줄
        LDY    #level_tbl_room4         ; 7947 108eee88
        JSR    level_param              ; 794B bdadb9   난이도에 맞는 속도 번호를 B로 받는다
        ORB    #$40                     ; 794E ca40     애니메이션 표 2번($DEF9)을 쓰는 캐릭터
        LDA    #$01                     ; 7950 8601     +$26 = 1: 추적 방식 선택($AF6D에서 검사)
        STD    <$26,X                   ; 7952 ed8826   +$26과 +$27을 함께 저장
        LDU    #room4_chaser9           ; 7955 ced55b   시작 위치와 모습
        JSR    load_object              ; 7958 bd7811
        LDX    #obj13_on                ; 795B 8e2ed8   추격자 2: obj13
        LDB    #$01                     ; 795E c601     속도 표에서 1번 줄
        LDY    #level_tbl_room4         ; 7960 108eee88
        JSR    level_param              ; 7964 bdadb9
        LDA    #$01                     ; 7967 8601     +$26 = 1
        ORB    #$60                     ; 7969 ca60     애니메이션 표 3번($DCDF)
        STD    <$26,X                   ; 796B ed8826
        LDU    #room4_chaser13          ; 796E ced4ed   obj13의 견본
        JSR    load_object              ; 7971 bd7811
        LDA    #$03                     ; 7974 8603     처음에는 위를 본다
        STA    obj13_dir                ; 7976 b72ee5
        LDA    <visits_stage4           ; 7979 968e     방 4를 지금까지 얼마나 했는지에 따라
        CMPA   #$02                     ; 797B 8102     2 이상이면 아래 세 곳을 채우지 않는다
        BCC    loc_7988                 ; 797D 2409

* ---- fill_three_stocks: 방 4, 5의 세 곳에 있는 남은 개수를 각각 3으로 채운다
* $2B0D-$2B0F는 $8A28 부근에서 0인지 검사되고, 방을 나갈 때($C27E) 합계가 보너스 점수 표의 색인이 된다.
fill_three_stocks
        LDD    #$0303                   ; 797F cc0303   두 곳을 한 번에 3으로
        STD    item_stock0              ; 7982 fd2b0d
        STA    item_stock2              ; 7985 b72b0f   나머지 한 곳도 3
loc_7988
        RTS                             ; 7988 39

* ---- room5_init: 방 5의 초기 배치
* 추격자 셋(obj9, obj13, obj10)과 고정 물체 다섯(obj5-obj8, obj14)을 놓는다.
room5_init
        LDX    #obj9_on                 ; 7989 8e2df8   추격자 1: obj9
        LDB    #$02                     ; 798C c602     속도 표에서 2번 줄
        BSR    set_room5_chaser_speed   ; 798E 8d33     속도와 애니메이션 종류
        LDU    #room5_chaser9           ; 7990 ced519   시작 위치와 모습
        JSR    load_object              ; 7993 bd7811
        LDX    #obj13_on                ; 7996 8e2ed8   추격자 2: obj13
        LDB    #$01                     ; 7999 c601     속도 표에서 1번 줄
        BSR    set_room5_chaser_speed   ; 799B 8d26
        LDU    #room5_chaser13          ; 799D ced545   obj13의 견본
        JSR    load_object              ; 79A0 bd7811
        TST    <retry_flag              ; 79A3 0d82     방을 처음부터 시작하는 때가 아니면
        BNE    loc_79AC                 ; 79A5 2605     방향은 견본 그대로 둔다
        LDA    #$03                     ; 79A7 8603     처음 시작이면 위를 본다
        STA    obj13_dir                ; 79A9 b72ee5
loc_79AC
        LDA    <visits_room5            ; 79AC 968f     방 5의 진행 정도
        CMPA   #$02                     ; 79AE 8102     2 미만일 때만
        BCC    loc_79B4                 ; 79B0 2402
        BSR    fill_three_stocks        ; 79B2 8dcb     세 곳에 3개씩 채운다
loc_79B4
        LDX    #obj10_on                ; 79B4 8e2e30   추격자 3: obj10
        LDB    #$04                     ; 79B7 c604     속도 표에서 4번 줄
        BSR    set_room5_chaser_speed   ; 79B9 8d08
        LDU    #room5_chaser10          ; 79BB ced52f   obj10의 견본
        JSR    load_object              ; 79BE bd7811
        BRA    loc_79D2                 ; 79C1 200f     이어서 고정 물체를 놓는다

* ---- set_room5_chaser_speed: 방 5 추격자의 +$26, +$27을 정한다
* 입력: X = 객체 시작, B = 속도 표($EED0)의 줄 번호
set_room5_chaser_speed
        LDY    #level_tbl_room5         ; 79C3 108eeed0
        JSR    level_param              ; 79C7 bdadb9   난이도에 맞는 속도 번호 -> B
        LDA    #$01                     ; 79CA 8601     +$26 = 1
        ORB    #$40                     ; 79CC ca40     애니메이션 표 2번
        STD    <$26,X                   ; 79CE ed8826   +$26, +$27 저장
        RTS                             ; 79D1 39
loc_79D2
        LDU    #room5_props             ; 79D2 ced43d   고정 물체 5개의 좌표
        LDX    #obj5_on                 ; 79D5 8e2d18   네 개는 obj5부터 연달아
        LDA    #$04                     ; 79D8 8604
        BSR    place_wide_props         ; 79DA 8d05     네 개를 놓는다
        LDA    #$01                     ; 79DC 8601     마지막 하나는
        LDX    #obj14_on                ; 79DE 8e2f10   떨어져 있는 obj14 칸에 놓고 끝낸다

* ---- place_wide_props: 좌우 대칭인 고정 물체를 A개 놓는다
* 입력: U = (x, y) 목록, X = 첫 객체의 시작, A = 개수. 같은 타일 $D3을 뒤집어 오른쪽 반쪽으로 쓴다.
place_wide_props
        STA    <tmp_50                  ; 79E1 9750     남은 개수
loc_79E3
        LDD    ,U++                     ; 79E3 ecc1     A = x, B = y
        STA    ,X                       ; 79E5 a784     x가 0이 아니므로 그대로 사용 중 표시가 된다
        STA    <$28,X                   ; 79E7 a78828   둘째 스프라이트도 켜기
        STA    <<4,X                    ; 79EA a704
        ADDA   #$10                     ; 79EC 8b10     오른쪽 반쪽은 16픽셀 옆
        STA    <$2C,X                   ; 79EE a7882c
        STB    <<6,X                    ; 79F1 e706     두 장의 y는 같다
        STB    <$2E,X                   ; 79F3 e7882e
        LDD    #$D370                   ; 79F6 ccd370   타일 $D3, 속성 $70
        STD    <<8,X                    ; 79F9 ed08
        LDB    #$50                     ; 79FB c650     오른쪽은 속성 $50 (비트 5만 다르다)
        STD    <$30,X                   ; 79FD ed8830
        LEAX   <$38,X                   ; 7A00 308838   다음 객체
        DEC    <tmp_50                  ; 7A03 0a50     개수만큼 되풀이
        BNE    loc_79E3                 ; 7A05 26dc
        RTS                             ; 7A07 39

* ---- room6_init: 방 6의 초기 배치
* 고정 물체 여섯(obj4-obj9)과 추격자 셋(obj1-obj3)을 놓는다.
room6_init
        LDU    #room6_props             ; 7A08 ced447   고정 물체의 (x, y) 목록
        LDX    #obj4_ix                 ; 7A0B 8e2cf0   obj4부터
        LDA    #$06                     ; 7A0E 8606     여섯 개
        STA    <tmp_50                  ; 7A10 9750
loc_7A12
        BSR    place_room6_prop         ; 7A12 8d51     하나 놓고
        LEAX   <$38,X                   ; 7A14 308838   다음 객체로
        DEC    <tmp_50                  ; 7A17 0a50
        BNE    loc_7A12                 ; 7A19 26f7
        LDX    #obj1_on                 ; 7A1B 8e2c38   추격자 1: obj1
        LDB    #$02                     ; 7A1E c602     속도 표에서 2번 줄
        LDY    #level_tbl_room4         ; 7A20 108eee88
        JSR    level_param              ; 7A24 bdadb9   난이도에 맞는 속도 번호
        ORB    #$A0                     ; 7A27 caa0     애니메이션 표 5번($DF75)
        CLRA                            ; 7A29 4f       +$26 = 0
        STD    <$26,X                   ; 7A2A ed8826
        LDU    #room6_chaser1           ; 7A2D ced571   시작 위치와 모습
        JSR    load_object              ; 7A30 bd7811
        LDX    #obj2_on                 ; 7A33 8e2c70   추격자 2: obj2
        LDB    #$01                     ; 7A36 c601     속도 표에서 1번 줄
        LDY    #level_tbl_room4         ; 7A38 108eee88
        JSR    level_param              ; 7A3C bdadb9
        CLRA                            ; 7A3F 4f       +$26 = 0
        ORB    #$A0                     ; 7A40 caa0     애니메이션 표 5번
        STD    <$26,X                   ; 7A42 ed8826
        LDU    #room6_chaser2           ; 7A45 ced587   obj2의 견본
        JSR    load_object              ; 7A48 bd7811
        LDX    #obj3_on                 ; 7A4B 8e2ca8   추격자 3: obj3
        LDB    #$01                     ; 7A4E c601     속도 표에서 1번 줄
        LDY    #level_tbl_room4         ; 7A50 108eee88
        JSR    level_param              ; 7A54 bdadb9
        LDA    #$01                     ; 7A57 8601     셋 중 이것만 +$26 = 1
        ORB    #$A0                     ; 7A59 caa0     애니메이션 표 5번
        STD    <$26,X                   ; 7A5B ed8826
        LDU    #room6_chaser3           ; 7A5E ced59d   obj3의 견본
        JSR    load_object              ; 7A61 bd7811
        RTS                             ; 7A64 39

* ---- place_room6_prop: 방 6의 고정 물체 하나를 놓는다 (X = 객체+$10, U = 좌표)
place_room6_prop
        LDD    ,U++                     ; 7A65 ecc1     A = x, B = y
        STA    <<-$10,X                 ; 7A67 a710     x를 그대로 사용 중 표시로 쓴다
        STA    <$18,X                   ; 7A69 a78818
        STA    <<-$0C,X                 ; 7A6C a714
        ADDA   #$10                     ; 7A6E 8b10     오른쪽 반쪽은 16픽셀 옆
        STA    <$1C,X                   ; 7A70 a7881c
        STB    <<-$0A,X                 ; 7A73 e716     두 장의 y는 같다
        STB    <$1E,X                   ; 7A75 e7881e
        LDD    #$F470                   ; 7A78 ccf470   타일 $F4, 속성 $70
        STD    <<-8,X                   ; 7A7B ed18
        LDB    #$50                     ; 7A7D c650     오른쪽 반쪽은 속성 $50으로 뒤집는다
        STD    <$20,X                   ; 7A7F ed8820
        RTS                             ; 7A82 39

* ---- player_room_init: 방을 시작할 때 문 표와 주인공을 준비한다
* 시작 위치는 세 가지다. (1) 방 0을 처음부터 시작: 7번 자리에 앉은 채. (2) 계단 방(1, 3)이거나 다른 방에서
* 걸어 들어온 때(retry_flag가 0이 아님): $D4C3 표의 문 앞. (3) 그 밖의 방을 다시 시작: 기억해 둔 문 앞(entry_x, entry_y).
player_room_init
        JSR    init_door_table          ; 7A83 bd7b78   문 22개의 표를 만든다
        CLR    <stage_ready             ; 7A86 0f85     등장 연출이 아직 끝나지 않음
        LDB    #$05                     ; 7A88 c605     속도 번호 5 = 기본 속도
        LDA    <obj11_joined            ; 7A8A 9684     ? obj11이 따라다니는 상태인가 (obj11_joined는 $98BF에서 켜진다)
        BEQ    loc_7A9B                 ; 7A8C 270d
        LDB    #$04                     ; 7A8E c604     그렇다면 속도 번호 4 = 15/16 배로 조금 느리게
        LDA    #$01                     ; 7A90 8601     두 스프라이트 모두 켠다
        STA    obj11_on                 ; 7A92 b72e68   obj11을 다시 켠다
        STA    obj11_on2                ; 7A95 b72e90
        CLR    obj11_dir                ; 7A98 7f2e75   obj11은 오른쪽을 본다
loc_7A9B
        STB    obj0_speed               ; 7A9B f72c27   주인공의 속도 번호
        LDX    #obj0_on                 ; 7A9E 8e2c00
        LDU    #player_template         ; 7AA1 ced4a9   주인공 견본(앉아 있는 모습)
        LBSR   load_object              ; 7AA4 17fd6a
        TST    <stage                   ; 7AA7 0d71     자리가 있는 방 0만
        BNE    loc_7AB4                 ; 7AA9 2609
        LDX    #obj14_on                ; 7AAB 8e2f10   빈 의자 그림(obj14)을
        LDU    #chair_template          ; 7AAE ced4bf   7번 자리에 준비한다
        LBSR   load_sprite              ; 7AB1 17fd6b   둘째 스프라이트 없이 좌표와 타일만
loc_7AB4
        LDX    #obj0_ix                 ; 7AB4 8e2c10   이제부터 X = 주인공+$10
        LDD    #$441B                   ; 7AB7 cc441b   7번 자리의 좌표 (x $44, y $1B)
        STD    <<$0E,X                  ; 7ABA ed0e     마지막으로 앉은 자리의 좌표
        STD    <$12,X                   ; 7ABC ed8812
        LDA    #$07                     ; 7ABF 8607     ? 자리 번호 7
        STA    <$14,X                   ; 7AC1 a78814
        LDA    <retry_flag              ; 7AC4 9682     이미 진행 중에 옮겨 온 방이면
        BNE    loc_7B0C                 ; 7AC6 2644     문 앞에서 시작
        LDA    <stage                   ; 7AC8 9671     처음부터 시작하는 경우
        CMPA   #$01                     ; 7ACA 8101     계단 방 1은
        BEQ    loc_7B0C                 ; 7ACC 273e     항상 문 앞에서 시작
        CMPA   #$03                     ; 7ACE 8103
        BEQ    loc_7B0C                 ; 7AD0 273a     계단 방 3도 마찬가지
        CMPA   #$00                     ; 7AD2 8100
        BNE    loc_7AE8                 ; 7AD4 2612     방 2, 4, 5, 6은 기억해 둔 문 앞에서
        LDA    #$01                     ; 7AD6 8601     방 0: 상태 1 = 자리에 있음
        STA    <<-$0F,X                 ; 7AD8 a711
        LDA    #$05                     ; 7ADA 8605     비트 0 = 앉음, 비트 2 = 자리 앞 구역 안
        STA    <<2,X                    ; 7ADC a702
        LDD    #seat_row3               ; 7ADE cce01b   7번 자리의 구역 기록
        STD    <<4,X                    ; 7AE1 ed04
        LDA    #$1E                     ; 7AE3 861e     일어설 때 돌아갈 y
        STA    <<$0D,X                  ; 7AE5 a70d
        RTS                             ; 7AE7 39
loc_7AE8
        LDB    #$01                     ; 7AE8 c601     화면 아래쪽을 보고
        STB    <<-3,X                   ; 7AEA e71d
        LDU    #anim_player             ; 7AEC cedbdd   걷는 모습
        JSR    anim_set                 ; 7AEF bd6660
        JSR    set_dir_velocity         ; 7AF2 bd7dd4   방향에 맞는 속도를 정한다
        JSR    stub_8714                ; 7AF5 bd8714   빈 루틴 (아무 일도 하지 않음)
        JSR    stub_8713                ; 7AF8 bd8713   이것도 빈 루틴
        LDD    <entry_x                 ; 7AFB dc87     A = 문의 x, B = 문의 y (entry_x, entry_y)
        STA    <<-$0C,X                 ; 7AFD a714     두 스프라이트의 x
        STA    <$1C,X                   ; 7AFF a7881c
        SUBB   #$0A                     ; 7B02 c00a     문보다 10픽셀 아래
        STB    <<-$0A,X                 ; 7B04 e716     첫째 스프라이트의 y
        ADDB   #$10                     ; 7B06 cb10     둘째 스프라이트는 16픽셀 위
        STB    <$1E,X                   ; 7B08 e7881e
        RTS                             ; 7B0B 39
loc_7B0C
        LDX    #obj0_ix                 ; 7B0C 8e2c10
        LDA    <entry_pos               ; 7B0F 9672     어느 문으로 들어왔는지
        ANDA   #$0F                     ; 7B11 840f     하위 4비트만 위치 번호
        LDU    #door_front_pos          ; 7B13 ced4c3   문 앞 좌표 표, 항목은 (y, x)
        LSLA                            ; 7B16 48
        LEAU   A,U                      ; 7B17 33c6
        LDD    ,U                       ; 7B19 ecc4     A = y, B = x
        STB    <<-$0C,X                 ; 7B1B e714     첫째 스프라이트의 x
        STA    <<-$0A,X                 ; 7B1D a716     첫째 스프라이트의 y
        ADDA   #$10                     ; 7B1F 8b10     둘째 스프라이트는 16픽셀 위
        STB    <$1C,X                   ; 7B21 e7881c
        STA    <$1E,X                   ; 7B24 a7881e
        LDB    #$01                     ; 7B27 c601     화면 아래쪽을 본다
        STB    <<-3,X                   ; 7B29 e71d
        LDU    #anim_player             ; 7B2B cedbdd
        JSR    anim_set                 ; 7B2E bd6660
        JSR    set_dir_velocity         ; 7B31 bd7dd4   방향에 맞는 속도
        JSR    stub_8714                ; 7B34 bd8714   빈 루틴
        JSR    stub_8713                ; 7B37 bd8713
        LDA    <entry_zone              ; 7B3A 968a     들어온 문이 있는 층의 구간 번호
        STA    <<-$0E,X                 ; 7B3C a712     계단 방에서 쓰는 구간 번호(+2)로
        RTS                             ; 7B3E 39

* ---- init_student_params: 방 0의 자리 9개(obj2-obj10)에 밀기 관련 수치를 넣는다
* 마친 바퀴 수(최대 2)로 $D453 표에서 4바이트 묶음 두 개를 고른다. 1번과 9번 자리만 둘째 묶음을 쓴다.
init_student_params
        LDX    #obj2_ix                 ; 7B3F 8e2c80   1번 자리의 학생부터
        LDU    #student_param_tbl       ; 7B42 ced453
        LDA    <loops_done              ; 7B45 9683     바퀴를 많이 돌았을수록
        CMPA   #$02                     ; 7B47 8102     세 단계까지만
        BLS    loc_7B4D                 ; 7B49 2302
        LDA    #$02                     ; 7B4B 8602
loc_7B4D
        LSLA                            ; 7B4D 48       2바이트 포인터 색인
        LDU    A,U                      ; 7B4E eec6
        TFR    U,Y                      ; 7B50 1f32     Y = 이 단계의 수치 묶음
        LDA    #$09                     ; 7B52 8609     자리 9개
        STA    <tmp_50                  ; 7B54 9750
loc_7B56
        TFR    Y,U                      ; 7B56 1f23     묶음의 처음으로 되돌리고
        LDA    <tmp_50                  ; 7B58 9650
        CMPA   #$09                     ; 7B5A 8109     9가 남음 = 1번 자리
        BEQ    loc_7B62                 ; 7B5C 2704
        CMPA   #$01                     ; 7B5E 8101     1이 남음 = 9번 자리
        BNE    loc_7B64                 ; 7B60 2602
loc_7B62
        LEAU   <<4,U                    ; 7B62 3344     두 자리는 덜 밀리는 둘째 묶음
loc_7B64
        LDD    ,U                       ; 7B64 ecc4     앞 두 바이트
        STA    <<3,X                    ; 7B66 a703     +$13, +$14: 밀릴 때 한 프레임에 움직이는 양(8.8)
        STB    <<4,X                    ; 7B68 e704
        LDD    <<2,U                    ; 7B6A ec42     나머지 두 바이트
        STA    <<$0D,X                  ; 7B6C a70d     +$1D: 밀쳐진 뒤 쉬는 시간의 한도
        STB    <<$0F,X                  ; 7B6E e70f     +$1F: 용도 미확인
        LEAX   <$38,X                   ; 7B70 308838   다음 자리
        DEC    <tmp_50                  ; 7B73 0a50
        BNE    loc_7B56                 ; 7B75 26df
        RTS                             ; 7B77 39

* ---- init_door_table: 문 22개의 상태 표($3120, 8바이트씩)를 만든다
* +0 문 번호(1부터), +1 열림, +2 열린 뒤 지난 시간, +3 색 RAM 주소. 끝 표시는 마지막 바이트의 비트 7.
init_door_table
        LDX    #door_slots              ; 7B78 8e3120   문 표
        LDU    #door_color_addr         ; 7B7B ced47d   문마다의 색 RAM 주소
        LDD    #$0080                   ; 7B7E cc0080   A = 문 번호, B = 끝 표시 $80
loc_7B81
        INCA                            ; 7B81 4c       번호는 1부터
        CMPA   #$17                     ; 7B82 8117     22개를 다 했으면 끝
        BEQ    loc_7B92                 ; 7B84 270c
        LDY    ,U++                     ; 7B86 10aec1
        STY    <<3,X                    ; 7B89 10af03   문이 그려진 위치
        STA    ,X                       ; 7B8C a784     문 번호 저장
        LEAX   <<8,X                    ; 7B8E 3008     8바이트씩
        BRA    loc_7B81                 ; 7B90 20ef
loc_7B92
        STB    door_tbl_end             ; 7B92 f731cf   마지막 항목의 +7에 끝 표시
        RTS                             ; 7B95 39

* ---- player_frame: 매 프레임 주인공 쪽 처리의 입구
player_frame
        LDA    <stage                   ; 7B96 9671
        CMPA   #$04                     ; 7B98 8104     던질 물건이 있는 방 4와
        BEQ    loc_7BA7                 ; 7B9A 270b
        CMPA   #$05                     ; 7B9C 8105     방 5에서는
        BEQ    loc_7BA7                 ; 7B9E 2707
loc_7BA0
        JSR    player_update            ; 7BA0 bd7c35   주인공의 상태와 이동
        JSR    update_enemies           ; 7BA3 bda721   이어서 주인공 주변을 살피는 처리($A721)
        RTS                             ; 7BA6 39
loc_7BA7
        JSR    items_update             ; 7BA7 bd8715   먼저 물건 집기와 던지기를 처리
        BRA    loc_7BA0                 ; 7BAA 20f4

* ---- draw_attract_pics: 대기 화면에서 가운데를 지우고 4x4 그림 두 개를 그린다
draw_attract_pics
        JSR    clear_play_area          ; 7BAC bd7c10   가운데를 빈칸으로
        BSR    draw_pic_a               ; 7BAF 8d03     그림 1
        JMP    loc_7BFE                 ; 7BB1 7e7bfe   그림 2

* ---- draw_pic_a: 타일 4x4 그림 1을 VRAM에 그린다
draw_pic_a
        LDX    #vram_pic_a              ; 7BB4 8e3d28   그림 1의 위치
        STX    <tmp_51                  ; 7BB7 9f51     색칠할 때 쓰도록 위치를 남긴다
        LDU    #pic_a_tiles             ; 7BB9 ced80b   그림 1의 타일

* ---- draw_4x4: U의 타일 16개를 X부터 4칸씩 4줄 그린다 (한 줄 간격 $20)
draw_4x4
        LDA    #$04                     ; 7BBC 8604     네 줄
        STA    <tmp_50                  ; 7BBE 9750
loc_7BC0
        LDD    ,U++                     ; 7BC0 ecc1     한 줄의 앞 두 칸
        STD    ,X++                     ; 7BC2 ed81
        LDD    ,U++                     ; 7BC4 ecc1     뒤 두 칸
        STD    ,X                       ; 7BC6 ed84
        LEAX   <$1E,X                   ; 7BC8 30881e   다음 줄의 첫 칸으로
        DEC    <tmp_50                  ; 7BCB 0a50
        BNE    loc_7BC0                 ; 7BCD 26f1
        RTS                             ; 7BCF 39

* 여기($7BD0)와 $7BDC은 들어오는 곳이 없다. 그림 1에도 색과 여백을 칠하던 코드로 보이지만 지금은 쓰이지 않는다.
        LDB    #$E0                     ; 7BD0 c6e0     그림 1의 색 (쓰이지 않음)
loc_7BD2
        LDX    <tmp_51                  ; 7BD2 9e51     그림의 VRAM 주소에서
        LEAX   >-$440,X                 ; 7BD4 3089fbc0 $400을 빼면 색 RAM, $40을 더 빼면 두 줄 앞
        LDA    #$08                     ; 7BD8 8608     여백까지 여덟 줄
        BRA    loc_7BED                 ; 7BDA 2011
        LDB    #$6A                     ; 7BDC c66a     빈칸 타일 (쓰이지 않음)

* ---- fill_pic_margin: 그림 위아래의 두 줄씩을 B 타일로 채운다
fill_pic_margin
        LDX    <tmp_51                  ; 7BDE 9e51
        LEAX   <-$40,X                  ; 7BE0 3088c0   그림보다 두 줄 앞
        BSR    fill_rows4               ; 7BE3 8d06
        LDX    <tmp_51                  ; 7BE5 9e51
        LEAX   >$80,X                   ; 7BE7 30890080 그림이 끝난 다음 줄

* ---- fill_rows4: 4칸짜리 줄을 B로 채운다 (X = 시작, $7BEB은 두 줄, loc_7BED는 A줄)
fill_rows4
        LDA    #$02                     ; 7BEB 8602     두 줄
loc_7BED
        STA    <tmp_50                  ; 7BED 9750
loc_7BEF
        LDA    #$04                     ; 7BEF 8604     한 줄에 네 칸
loc_7BF1
        STB    ,X+                      ; 7BF1 e780     한 칸 채우기
        DECA                            ; 7BF3 4a
        BNE    loc_7BF1                 ; 7BF4 26fb
        LEAX   <$1C,X                   ; 7BF6 30881c   다음 줄로
        DEC    <tmp_50                  ; 7BF9 0a50
        BNE    loc_7BEF                 ; 7BFB 26f2
        RTS                             ; 7BFD 39
loc_7BFE
        LDX    #vram_pic_b              ; 7BFE 8e3e6a   그림 2의 위치
        STX    <tmp_51                  ; 7C01 9f51     색칠할 때 쓰도록 남긴다
        LDU    #pic_b_tiles             ; 7C03 ced81b   그림 2의 타일
        BSR    draw_4x4                 ; 7C06 8db4
        LDB    #$EA                     ; 7C08 c6ea     여백 타일 $EA
        BSR    fill_pic_margin          ; 7C0A 8dd2
        LDB    #$C0                     ; 7C0C c6c0     색 $C0
        BRA    loc_7BD2                 ; 7C0E 20c2     여백까지 여덟 줄을 칠한다

* ---- clear_play_area: 화면 가운데 13칸 x 28줄을 빈칸 타일과 색 $E0으로 채운다
clear_play_area
        LDX    #vram_play_area          ; 7C10 8e3c46
        LEAU   >-$400,X                 ; 7C13 3389fc00 U = 같은 자리의 색 RAM
        LDA    #$1C                     ; 7C17 861c     28줄
        STA    <tmp_51                  ; 7C19 9751
loc_7C1B
        LDA    #$0D                     ; 7C1B 860d     한 줄에 13칸
        STA    <tmp_50                  ; 7C1D 9750
        LDD    #$6AE0                   ; 7C1F cc6ae0   A = 빈칸 타일 $6A, B = 색 $E0
loc_7C22
        STA    ,X+                      ; 7C22 a780
        STB    ,U+                      ; 7C24 e7c0
        DEC    <tmp_50                  ; 7C26 0a50
        BNE    loc_7C22                 ; 7C28 26f8     13칸을 다 채울 때까지
        LEAX   <$13,X                   ; 7C2A 308813   다음 줄의 첫 칸
        LEAU   <$13,U                   ; 7C2D 33c813
        DEC    <tmp_51                  ; 7C30 0a51     줄 수만큼 되풀이
        BNE    loc_7C1B                 ; 7C32 26e7
        RTS                             ; 7C34 39
