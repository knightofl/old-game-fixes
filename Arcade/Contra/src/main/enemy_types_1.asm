* enemy_types_1 - 시작 주소 $D599
* 배치형 적 종류별 처리 1: 비행 상자, 포대, 다리, 기지의 표적.

* ===== 적 종류 0, 7, 8-E, 10-14, 16-19, 1C-1E, 24, 27, 28, 2A, 2B =====
* 모든 처리기: X = 기록, B = 상태 * 2(-$0E 에서), CD1A 의 루프가 매 프레임 부른다.
* 좌표: x = 워드 -$0D (모니터 가로, 0 = 오른쪽 끝), y = +3 의 b0과 -$0A (모니터 세로, 0 = 맨 위).
* 반폭: +$0D 는 플레이어 접촉용, +$0F 는 플레이어 탄용. +$1A = 내구력. 상태 b6 설정 = 맞을 수 있음, b5 = 맞았음, b2 = 죽는 중.
* tmp $10A1 = 애니메이션 / 팔레트 / 경로 스크립트의 이벤트 비트: b0 = 표시에 도달, b7 = 스크립트의 끝.
* 종류 0: 구불구불 나는 비행체. 죽으면 같은 변형(+$16)의 아이템(종류 7)을 남긴다. 관찰: 붉은 십자가 있는 회색 캡슐, 스테이지 0, 3, 6.
flyer_main
        JSR    enemy_damage_drop_item   ; D599 bdd067  피해와 죽음. 죽는 동안은 여기로 복귀하지 않는다
        LDU    #flyer_states            ; D59C cef4be
        JMP    [B,U]                    ; D59F 6ed5  상태 0 초기화, 1 비행

* 비행체, 상태 0: 플레이어들의 +5 비트(무기)가 통틀어 0 또는 $20 일 때만 만들어지고, 두 비행 방향 중 하나를 택한다.
flyer_init
        LDA    weapon_bits              ; D5A1 b63b61  두 플레이어 +5 의 OR(b0 제외), BE9E 에서 만든다
        BEQ    loc_D5AD                 ; D5A4 2707
        CMPA   #$20                     ; D5A6 8120  $20 = 연사. 다른 무기나 배리어($80)가 있으면 비행체가 나오지 않는다
        BEQ    loc_D5AD                 ; D5A8 2703
        JMP    enemy_free               ; D5AA 7ecfd5  아니면 기록을 바로 해제
loc_D5AD
        LDU    #flyer_00_anims          ; D5AD ce693e  애니메이션: 코드 F0, F4, 각 8프레임
        JSR    enemy_anim_start         ; D5B0 bdd28b
        LDU    #flyer_init_data         ; D5B3 cef4c2  크기 0 / $0C, 내구력 1. 상태도 다음으로 넘긴다
        JSR    set_sizes_hp             ; D5B6 bde3f3
        LDA    <stage_type              ; D5B9 96d4
        CMPA   #$01                     ; D5BB 8101  스테이지 종류 1은 모니터 아래쪽으로 스크롤한다
        BEQ    loc_D5DE                 ; D5BD 271f
        LDD    ,U++                     ; D5BF ecc1  다른 스테이지: x 속도 -1.5픽셀(오른쪽으로)
        STD    <<-2,X                   ; D5C1 ed1e
        CLR    ,X                       ; D5C3 6f84  y 속도는 0에서 시작
        CLR    <<1,X                    ; D5C5 6f01
        LDD    ,U++                     ; D5C7 ecc1
        STD    <$12,X                   ; D5C9 ed8812  y 가속도 $0026
        LDD    ,U++                     ; D5CC ecc1
        STD    <$1E,X                   ; D5CE ed881e  y 속도의 한계: 프레임마다 3픽셀
        LDA    <<-$0A,X                 ; D5D1 a616
        ANDA   #$07                     ; D5D3 8407  시작 y의 하위 3비트가 아이템을 고른다
        STA    <$16,X                   ; D5D5 a78816  +$16 = 아이템 변형
        LDD    #$00F0                   ; D5D8 cc00f0  x = $F0, 왼쪽 끝에서 시작
        STD    <<-$0D,X                 ; D5DB ed13
        RTS                             ; D5DD 39
loc_D5DE
        LDD    ,U++                     ; D5DE ecc1  스테이지 종류 1: y 속도 -1.5픽셀(위로)
        STD    ,X                       ; D5E0 ed84
        CLR    <<-2,X                   ; D5E2 6f1e  x 속도는 0에서 시작
        CLR    <<-1,X                   ; D5E4 6f1f
        LDD    ,U++                     ; D5E6 ecc1
        STD    <<6,X                    ; D5E8 ed06  x 가속도
        LDD    ,U++                     ; D5EA ecc1
        STD    <$1E,X                   ; D5EC ed881e  x 속도의 한계
        LDA    <<-$0C,X                 ; D5EF a614  시작 x의 하위 3비트가 아이템을 고른다
        ANDA   #$07                     ; D5F1 8407
        STA    <$16,X                   ; D5F3 a78816
        LDA    <<3,X                    ; D5F6 a603
        ANDA   #$FE                     ; D5F8 84fe  y의 b8을 지운다
        LDB    #$E0                     ; D5FA c6e0  y = $E0, 맨 아래에서 시작
        STA    <<3,X                    ; D5FC a703
        STB    <<-$0A,X                 ; D5FE e716
        RTS                             ; D600 39

* 비행체, 상태 1: 구불구불 난다. 창 안에 있을 때만 맞을 수 있다.
flyer_fly
        JSR    enemy_anim_step          ; D601 bdd2e8
        LDA    <<-$10,X                 ; D604 a610
        ANDA   #$BF                     ; D606 84bf  밖이라고 가정: 맞을 수 없음
        STA    <<-$10,X                 ; D608 a710
        LDU    #flyer_window            ; D60A cef4cb  두 축 모두 창 0-$F0
        JSR    in_window                ; D60D bdd58d
        BCC    loc_D618                 ; D610 2406  캐리 해제 = 밖
        LDA    <<-$10,X                 ; D612 a610
        ORA    #$40                     ; D614 8a40  안: 맞을 수 있음
        STA    <<-$10,X                 ; D616 a710
loc_D618
        LDA    <stage_type              ; D618 96d4
        CMPA   #$01                     ; D61A 8101
        BEQ    loc_D624                 ; D61C 2706  스테이지 종류 1은 x 방향으로 흔들린다
        JSR    enemy_swing_y_move       ; D61E bdd361  y를 가속하고, 한계에서 뒤집고, 이동
        JMP    enemy_free_if_outside    ; D621 7ecfc9  화면을 벗어나면 기록을 해제
loc_D624
        JSR    enemy_swing_x_move       ; D624 bdd343  x를 가속하고, 한계에서 뒤집고, 이동
        JMP    enemy_free_if_outside    ; D627 7ecfc9

* 종류 7: 아이템. 튀어나와 떨어진 뒤, 플레이어가 건드리거나 스크롤로 사라질 때까지 바닥에 놓여 있다. 관찰: 글자 R, S, F, B가 있는 붉은 매 휘장(변형 0, 3, 4, 5) 또는 휘장 없는 총(1 레이저, 2 기관총).
item_main
        LDU    #item_states             ; D62A cef4d3
        JMP    [B,U]                    ; D62D 6ed5  상태 0 초기화, 1 낙하 / 놓임

* 아이템, 상태 0: item_init_type1 (스테이지 종류 1) 또는 item_init_other 의 속도, 이어서 변형의 획득 코드.
item_init
        LDU    #item_init_type1         ; D62F cef4df  스테이지 종류 1: x 속도 -0.5
        LDA    <stage_type              ; D632 96d4
        CMPA   #$01                     ; D634 8101
        BEQ    loc_D63B                 ; D636 2703
        LDU    #item_init_other         ; D638 cef4d7  다른 스테이지: x 속도 -1
loc_D63B
        LDD    ,U++                     ; D63B ecc1
        STA    <<$0D,X                  ; D63D a70d  접촉 판정 반폭 $1A
        STB    <<$0F,X                  ; D63F e70f  0: 탄이 통과한다
        LDD    ,U++                     ; D641 ecc1
        STD    <<-2,X                   ; D643 ed1e  x 속도
        LDD    ,U++                     ; D645 ecc1
        STD    ,X                       ; D647 ed84  y 속도 -3: 위로 튀어 오른다
        LDD    ,U++                     ; D649 ecc1
        STD    <$12,X                   ; D64B ed8812  중력: 프레임마다 $0010
        LDA    <stage_type              ; D64E 96d4
        CMPA   #$01                     ; D650 8101
        BNE    loc_D661                 ; D652 260d  다른 스테이지 종류는 항상 오른쪽으로 간다
        LDA    <<-$0C,X                 ; D654 a614
        BMI    loc_D661                 ; D656 2b09  화면 왼쪽 절반: 계속 오른쪽으로
        LDD    <<-2,X                   ; D658 ec1e
        COMA                            ; D65A 43  오른쪽 절반: x 속도의 부호를 바꿔 왼쪽으로
        COMB                            ; D65B 53
        ADDD   #$0001                   ; D65C c30001
        STD    <<-2,X                   ; D65F ed1e
loc_D661
        LDU    #item_pickup_codes       ; D661 cef4e7  변형별 획득 코드
        LDB    <$16,X                   ; D664 e68816  변형 0-5. 6이나 7을 만드는 곳은 없다(상자 0-5, 보병 1-4, 비행체의 목록 위치 0 1 2 3 5)
        LDA    B,U                      ; D667 a6c5
        STA    <$17,X                   ; D669 a78817  +$17 = 가져간 플레이어의 +$22 에 쓰는 값(bB:6F73)
        INC    <<-$0E,X                 ; D66C 6c12

* 입력: B = 변형. 아이템 애니메이션을 (다시) 시작한다. 바닥에서는 매 프레임 불리므로 첫 그림이 그대로 멈춰 있다.
loc_D66E
        LDU    #item_tumble_anims       ; D66E ce6832  변형별 구르는 애니메이션
        LSLB                            ; D671 58
        LEAU   B,U                      ; D672 33c5
        JSR    enemy_anim_start         ; D674 bdd28b
        JMP    enemy_free_if_outside    ; D677 7ecfc9

* 아이템, 상태 1: 획득 검사, 바닥 검사, 낙하.
item_fall
        STA    <saved_a                 ; D67A 97e7
        LDA    #$0B                     ; D67C 860b  뱅크 B를 직접 선택, 이 호출은 보조 루틴을 거치지 않는다
        STA    IO_BANKSWITCH            ; D67E b77000
        LDA    <saved_a                 ; D681 96e7
        JSR    item_touch_player        ; D683 bd6f43  플레이어가 아이템을 건드리면 상태 b5를 설정
        BSR    item_taken_check         ; D686 8d49  획득됨: 기록을 해제하고도 여기로 복귀한다
        LDD    <<-$0D,X                 ; D688 ec13
        ADDD   #$0010                   ; D68A c30010  중심에서 왼쪽으로 16 픽셀인 점
        ANDA   #$01                     ; D68D 8401
        STD    <tmpa4                   ; D68F dda4
        TSTA                            ; D691 4d
        BNE    loc_D6CE                 ; D692 263a  x = 255 를 넘음: 전혀 움직이지 않는다
        LDA    <<3,X                    ; D694 a603
        LDB    <<-$0A,X                 ; D696 e616
        ADDD   #$001C                   ; D698 c3001c  중심에서 아래로 28 픽셀인 점
        ANDA   #$01                     ; D69B 8401
        BNE    loc_D6C8                 ; D69D 2629  화면 아래: 이동만 한다
        LDA    ,X                       ; D69F a684
        BMI    loc_D6C8                 ; D6A1 2b25  아직 상승 중: 바닥 검사 안 함
        LDA    <tmpa5                   ; D6A3 96a5
        JSR    map_type_at              ; D6A5 bdc5a5  A = x, B = y의 충돌 종류
        BEQ    loc_D6B3                 ; D6A8 2709
        CMPA   #$03                     ; D6AA 8103  종류 0과 3은 단단하지 않다
        BEQ    loc_D6B3                 ; D6AC 2705
loc_D6AE
        LDB    <$16,X                   ; D6AE e68816  단단한 바닥: 멈춰 선다
        BRA    loc_D66E                 ; D6B1 20bb
loc_D6B3
        LDD    <tmpa4                   ; D6B3 dca4
        JSR    platform_find            ; D6B5 bdcf90  이 점에 발판 물체가 있는가?
        BEQ    loc_D6C8                 ; D6B8 270e  없음: 계속 떨어진다
        LDD    <<-$0C,X                 ; D6BA ec14
        ADDD   <tmpa6                   ; D6BC d3a6  탑승: 발판의 x 속도를 더한다
        STD    <<-$0C,X                 ; D6BE ed14
        LDD    <<-$0A,X                 ; D6C0 ec16
        ADDD   <tmpa4                   ; D6C2 d3a4  그리고 y 속도도
        STD    <<-$0A,X                 ; D6C4 ed16
        BRA    loc_D6AE                 ; D6C6 20e6
loc_D6C8
        JSR    enemy_anim_step          ; D6C8 bdd2e8  낙하 중: 애니메이션을 돌린다
        JSR    enemy_accel_y_move       ; D6CB bdd388  중력을 더하고 이동
loc_D6CE
        JMP    enemy_free_if_outside    ; D6CE 7ecfc9

* 플레이어가 아이템을 건드렸으면 난이도 랭크를 1 올리고(최대 $0F) 기록을 해제한다.
item_taken_check
        LDA    <<-$10,X                 ; D6D1 a610
        ANDA   #$20                     ; D6D3 8420  b5 = 건드림
        BNE    loc_D6D8                 ; D6D5 2601
        RTS                             ; D6D7 39
loc_D6D8
        LDA    diff_level               ; D6D8 b63fc0  난이도 랭크, 탄 지연 표의 인덱스
        ADDA   #$01                     ; D6DB 8b01
        CMPA   #$0F                     ; D6DD 810f
        BCS    loc_D6E3                 ; D6DF 2502
        LDA    #$0F                     ; D6E1 860f  최고 랭크
loc_D6E3
        STA    diff_level               ; D6E3 b73fc0
        JMP    enemy_free               ; D6E6 7ecfd5  기록을 비운다

* 보병의 자리에 종류 24 아이템을 만든다. 입력: A = 변형(호출한 쪽 8AE0: 난수 1-4), U = 보병 기록. X는 유지.
item_drop_24
        PSHS   X                        ; D6E9 3410
        STA    <tmpa0                   ; D6EB 97a0  변형
        CLRA                            ; D6ED 4f
        LDB    <<-$0C,U                 ; D6EE e654
        STD    spawn_x                  ; D6F0 fd3b02  새 물체의 x
        LDB    <<-$0A,U                 ; D6F3 e656
        STD    spawn_y                  ; D6F5 fd3b04  y
        LDA    #$24                     ; D6F8 8624  유형 $24
        LDB    #$00                     ; D6FA c600  한 부분짜리 물체
        STD    spawn_type               ; D6FC fd3b06
        JSR    enemy_spawn              ; D6FF bdce22
        BCC    loc_D709                 ; D702 2405  빈 기록 없음: 아이템 없음
        LDA    <tmpa0                   ; D704 96a0
        STA    <$16,X                   ; D706 a78816  +$16 = 변형
loc_D709
        PULS   X,PC                     ; D709 3590

* 종류 24: 기지 스테이지에서 보병이 떨어뜨리는 아이템(8AE0 에서 호출, 핵이 있는 방마다 최대 하나). y = $D0 까지 떨어진 뒤 플레이어를 기다린다. 그림은 종류 7과 같고 변형은 1-4.
item24_main
        JSR    room_change_remove       ; D70B bdd785  방이 바뀌면 아이템을 제거하고, 그때는 여기로 복귀하지 않는다
        LDU    #item24_states           ; D70E cef4ed
        JMP    [B,U]                    ; D711 6ed5  상태 0 초기화, 1 낙하, 2 바닥에 있음

* 아이템 24, 상태 0.
item24_init
        LDU    #item24_init_data        ; D713 cef4f3
        LDD    ,U++                     ; D716 ecc1
        STA    <<$0D,X                  ; D718 a70d  접촉 판정 반폭 $1A
        STB    <<$0F,X                  ; D71A e70f  탄이 통과한다
        LDA    <<-$10,X                 ; D71C a610
        ANDA   #$03                     ; D71E 8403  "사용 중" 비트 두 개만 유지
        STA    <<-$10,X                 ; D720 a710
        LDD    ,U++                     ; D722 ecc1
        STD    <<-2,X                   ; D724 ed1e  x 속도 -0.125
        LDD    ,U++                     ; D726 ecc1
        STD    ,X                       ; D728 ed84  y 속도 -1.75: 위로 튀어 오른다
        LDD    ,U++                     ; D72A ecc1
        STD    <$12,X                   ; D72C ed8812  중력 $0010
        LDA    <<-$0C,X                 ; D72F a614
        ADDA   #$10                     ; D731 8b10
        BPL    loc_D73E                 ; D733 2a09  x가 $70 미만: 계속 오른쪽으로 흐른다
        LDD    <<-2,X                   ; D735 ec1e
        COMA                            ; D737 43  아니면 왼쪽으로 흐른다
        COMB                            ; D738 53
        ADDD   #$0001                   ; D739 c30001
        STD    <<-2,X                   ; D73C ed1e
loc_D73E
        LDU    #item_pickup_codes       ; D73E cef4e7  변형별 획득 코드
        LDB    <$16,X                   ; D741 e68816
        LDA    B,U                      ; D744 a6c5
        STA    <$17,X                   ; D746 a78817  +$17 = 획득 코드
        LDU    #item24_appear_anims     ; D749 ce6826  나타나는 애니메이션, 구르는 애니메이션으로 이어진다
        LSLB                            ; D74C 58
        LEAU   B,U                      ; D74D 33c5
        JSR    enemy_anim_start         ; D74F bdd28b
        INC    <<-$0E,X                 ; D752 6c12
        JMP    enemy_free_if_outside    ; D754 7ecfc9

* 아이템 24, 상태 1: y = $D0 까지 떨어진다.
item24_fall
        LDA    <<-$0A,X                 ; D757 a616
        CMPA   #$D0                     ; D759 81d0  방의 바닥
        BCS    loc_D76D                 ; D75B 2510
        LDU    #item_tumble_anims       ; D75D ce6832  바닥에 있음: 구르는 애니메이션, 더는 진행하지 않는다
        LDB    <$16,X                   ; D760 e68816
        LSLB                            ; D763 58
        LEAU   B,U                      ; D764 33c5
        JSR    enemy_anim_start         ; D766 bdd28b
        INC    <<-$0E,X                 ; D769 6c12
        BRA    item24_wait              ; D76B 2006
loc_D76D
        JSR    enemy_anim_step          ; D76D bdd2e8  아직 낙하 중
        JSR    enemy_accel_y_move       ; D770 bdd388  중력을 더하고 이동

* 아이템 24, 상태 2(그리고 상태 1의 끝): 획득 검사만.
item24_wait
        STA    <saved_a                 ; D773 97e7
        LDA    #$0B                     ; D775 860b
        STA    IO_BANKSWITCH            ; D777 b77000
        LDA    <saved_a                 ; D77A 96e7
        JSR    item_touch_player        ; D77C bd6f43  플레이어가 아이템을 건드리면 상태 b5를 설정
        JSR    item_taken_check         ; D77F bdd6d1  획득됨: 랭크 + 1, 기록 해제
        JMP    enemy_free_if_outside    ; D782 7ecfc9

* $3B17 (기지 방이 바뀌는 동안 C219 에서 설정)이 0이 아니면 호출한 쪽의 복귀 주소를 버리고 기록을 해제한다.
room_change_remove
        LDA    maze_room_new            ; D785 b63b17  방 바뀜 플래그
        BNE    loc_D78B                 ; D788 2601
        RTS                             ; D78A 39
loc_D78B
        LEAS   <<2,S                    ; D78B 3262  처리기의 나머지를 건너뛴다
        JMP    enemy_free               ; D78D 7ecfd5  기록을 비운다

* 종류 19: x 방향으로 오가는 발판. 상태 b3은 밟고 설 수 있다는 표시다(CF90 에서 검사). 관찰: 윗면이 노란 떠 있는 바위, 스테이지 3에 네 개.
platform_main
        LDU    #platform_states         ; D790 cef4fb
        JMP    [B,U]                    ; D793 6ed5  상태 0 초기화, 1 이동

* 발판, 상태 0.
platform_init
        LDU    #platform_sizes          ; D795 cef4ff
        LDD    ,U++                     ; D798 ecc1
        STA    <<$0D,X                  ; D79A a70d  x 길이의 절반 $20
        STB    <<$0F,X                  ; D79C e70f  y 높이의 절반 4
        LDA    ,U+                      ; D79E a6c0
        STA    <$1A,X                   ; D7A0 a7881a  4: CF90 이 바닥의 종류로 돌려주는 값
        INC    <<-$0E,X                 ; D7A3 6c12
        LDU    #platform_19_anims       ; D7A5 ce694a  정지한 부분 둘, 32 픽셀 간격
        JSR    enemy_anim_start         ; D7A8 bdd28b
        LDU    #platform_path           ; D7AB cef502  경로: 프레임마다 +-0.5픽셀, 한 구간에 64 프레임, 이후 128 프레임
        JMP    motion_script_start      ; D7AE 7ed462

* 발판, 상태 1: y가 0-$F8 일 때만 단단하고 움직인다.
platform_move
        LDA    <<-$10,X                 ; D7B1 a610
        ANDA   #$F7                     ; D7B3 84f7  밖이라고 가정: 아무도 태울 수 없음
        STA    <<-$10,X                 ; D7B5 a710
        LDU    #platform_window         ; D7B7 cef515  창
        JSR    in_window                ; D7BA bdd58d
        BCC    loc_D7CB                 ; D7BD 240c  밖: 단단하지도 움직이지도 않는다
        LDA    <<-$10,X                 ; D7BF a610
        ORA    #$08                     ; D7C1 8a08  b3 = 플레이어를 태울 수 있음
        STA    <<-$10,X                 ; D7C3 a710
        JSR    motion_script_step       ; D7C5 bdd474  경로 스크립트의 다음 단계
        JSR    enemy_move               ; D7C8 bdd38f  속도를 더한다
loc_D7CB
        JMP    enemy_free_if_outside    ; D7CB 7ecfc9  화면을 벗어나면 기록을 해제

* 종류 16, 2A, 2B: 접촉이 전혀 없는 반복 그림. 애니메이션만 서로 다르다(코드 D0.., D4.., D8..). 관찰: 스테이지 3 첫 다리의 낮은 불꽃 줄, 각각 32 픽셀 구간 하나.
loop16_main
        LDU    #loop16_states           ; D7CE cef51d
        JMP    [B,U]                    ; D7D1 6ed5  상태 0 초기화, 1 창을 기다림, 2 지연, 3 실행

* 종류 2A, 종류 16 참조.
loop2a_main
        LDU    #loop2a_states           ; D7D3 cef525
        JMP    [B,U]                    ; D7D6 6ed5  종류 16 과 같은 상태들

* 종류 2B, 종류 16 참조.
loop2b_main
        LDU    #loop2b_states           ; D7D8 cef52d
        JMP    [B,U]                    ; D7DB 6ed5  종류 16 과 같은 상태들

* 종류 2B, 상태 0.
loop2b_init
        LDU    #loop2b_anims            ; D7DD ce6984  코드 D8, E4, F0, E4
        BRA    loc_D7EA                 ; D7E0 2008

* 종류 2A, 상태 0.
loop2a_init
        LDU    #loop2a_anims            ; D7E2 ce696d  코드 D4, E0, EC, E0
        BRA    loc_D7EA                 ; D7E5 2003

* 종류 16, 상태 0. 공통 부분은 D7EA 에서 시작한다.
loop16_init
        LDU    #loop16_anims            ; D7E7 ce6956  코드 D0, DC, E8, DC
loc_D7EA
        JSR    enemy_anim_start         ; D7EA bdd28b
        LDU    #loop_sizes              ; D7ED cef535  크기 0: 접촉이 전혀 없음
        LDD    ,U++                     ; D7F0 ecc1
        STA    <<$0D,X                  ; D7F2 a70d
        STB    <<$0F,X                  ; D7F4 e70f
        LDA    ,U+                      ; D7F6 a6c0
        STA    <$1A,X                   ; D7F8 a7881a  내구력 $FF, 절대 줄지 않는다
        INC    <<-$0E,X                 ; D7FB 6c12
        RTS                             ; D7FD 39

* 종류 16, 2A, 2B, 상태 1: 물체가 화면 안 $10-$D0 에 들 때까지 기다린다.
loop_wait_window
        LDU    #loop_window             ; D7FE cef538
        JSR    in_window                ; D801 bdd58d
        BCC    loc_D81B                 ; D804 2415  아직 아님
        INC    <<-$0E,X                 ; D806 6c12
        LDA    #$7F                     ; D808 867f  그다음 127프레임 대기
        STA    <$15,X                   ; D80A a78815
        BRA    loc_D81B                 ; D80D 200c

* 상태 2: 지연을 센다.
loop_delay
        DEC    <$15,X                   ; D80F 6a8815
        BNE    loc_D81B                 ; D812 2607  끝나지 않음
        INC    <<-$0E,X                 ; D814 6c12
        BRA    loc_D81B                 ; D816 2003

* 상태 3: 애니메이션을 끝없이 돌린다.
loop_run
        JSR    enemy_anim_step          ; D818 bdd2e8
loc_D81B
        JMP    enemy_free_if_outside    ; D81B 7ecfc9  화면을 벗어나면 기록을 해제

* 종류 17: x 방향으로 오가며 닿으면 해로운 물체(접촉 판정 반폭 $10), 쏠 수 없다. 관찰: 스테이지 3 시작 부분의 불타는 다리에서 돌아다니는 더 높은 불꽃.
mover17_main
        LDU    #mover17_states          ; D81E cef540
        JMP    [B,U]                    ; D821 6ed5  상태 0 초기화, 1 창을 기다림, 2 지연, 3 이동

* 종류 17, 상태 0.
mover17_init
        LDU    #mover17_sizes           ; D823 cef548
        LDD    ,U++                     ; D826 ecc1
        STA    <<$0D,X                  ; D828 a70d  접촉 판정 반폭 $10
        STB    <<$0F,X                  ; D82A e70f  0: 탄이 통과한다
        LDA    ,U+                      ; D82C a6c0
        STA    <$1A,X                   ; D82E a7881a
        INC    <<-$0E,X                 ; D831 6c12
        LDU    #mover17_anims           ; D833 ce699b  그림 3개로 나타난 뒤 F4, F8, FC, F8 을 반복
        JMP    enemy_anim_start         ; D836 7ed28b

* 종류 17, 상태 1: 화면 안 $10-$D0 에 들 때까지 기다린다.
mover17_wait_window
        LDU    #loop_window             ; D839 cef538
        JSR    in_window                ; D83C bdd58d
        BCC    loc_D86C                 ; D83F 242b  아직 아님
        INC    <<-$0E,X                 ; D841 6c12
        LDA    #$7F                     ; D843 867f  그다음 127프레임 대기
        STA    <$15,X                   ; D845 a78815
        BRA    loc_D86C                 ; D848 2022

* 종류 17, 상태 2: 지연 뒤 경로를 시작한다.
mover17_delay
        DEC    <$15,X                   ; D84A 6a8815
        BNE    loc_D86C                 ; D84D 261d  끝나지 않음
        LDU    #mover17_path            ; D84F cef54b  경로: x로 프레임마다 +-0.5픽셀
        JSR    motion_script_start      ; D852 bdd462
        INC    <<-$0E,X                 ; D855 6c12
        BRA    loc_D86C                 ; D857 2013

* 종류 17, 상태 3: 애니메이션과 이동.
mover17_run
        JSR    enemy_anim_step          ; D859 bdd2e8
        LDA    <script_event            ; D85C 96a1
        BEQ    loc_D866                 ; D85E 2706  아직 표시 없음
        LDA    <<-$10,X                 ; D860 a610  나타나는 그림 뒤의 표시: 접촉을 켠다
        ORA    #$40                     ; D862 8a40
        STA    <<-$10,X                 ; D864 a710
loc_D866
        JSR    motion_script_step       ; D866 bdd474  경로 스크립트의 다음 단계
        JSR    enemy_move               ; D869 bdd38f  속도를 더한다
loc_D86C
        JMP    enemy_free_if_outside    ; D86C 7ecfc9

* 종류 8, 9, A: 배경 한 줄을 한 단계에 64 픽셀씩 파괴하는 연쇄 폭발. 한 물체가 종류 8로 시작해 9와 A로 바뀐다. 관찰: 스테이지 0의 다리가 왼쪽에서 오른쪽으로 폭파된다.
* blast_step ($3B09)이 조각을 세어 이 물체와 둘째 물체(종류 B)가 번갈아 진행하게 한다. 영역 $3B00-$3FBF 는 86A8 에서 지워진다.
blast_main
        LDU    #blast_states            ; D86F cef55e
        JMP    [B,U]                    ; D872 6ed5  상태 0 초기화 ... 9 마지막 폭발. 종류 9는 상태 5, 종류 A는 상태 9로 들어온다

* 종류 8, 상태 0. 종류 B는 팔레트 스크립트 없이 D87A 로 들어온다.
blast_init
        LDU    #blast_colors            ; D874 ce641f  팔레트 스크립트: 색 8이 빛난다, 3프레임씩 10 단계
        JSR    enemy_color_start        ; D877 bdd20b

* 종류 8과 B의 공통 시작: 크기, 64 픽셀 이동량, 첫 애니메이션.
blast_init_common
        LDU    #blast_init_data         ; D87A cef572
        LDD    ,U++                     ; D87D ecc1
        STA    <<$0D,X                  ; D87F a70d  접촉 판정 반폭 $0C
        STB    <<$0F,X                  ; D881 e70f  0: 쏠 수 없음
        LDD    ,U++                     ; D883 ecc1
        STD    <<-2,X                   ; D885 ed1e  x "속도" -64: 프레임마다가 아니라 폭발마다 한 번 쓴다
        LDD    ,U++                     ; D887 ecc1
        STD    ,X                       ; D889 ed84  y 이동 없음
        INC    <<-$0E,X                 ; D88B 6c12
        LDU    #blast_wait_anims        ; D88D ce60db  네 부분, 빈 그림. 부분 2는 4프레임 뒤 코드 3C 를 보인다
        JMP    enemy_anim_start         ; D890 7ed28b

* 종류 8, 상태 1: x가 $50-$A0 에 들 때까지 기다린다(스테이지 종류 0-2는 y).
blast_wait_window
        LDU    #blast_window            ; D893 cef578
        JSR    in_window                ; D896 bdd58d
        BCC    loc_D8A2                 ; D899 2407  아직 아님
        LDA    #$01                     ; D89B 8601  거의 바로 시작
        STA    <$15,X                   ; D89D a78815
        INC    <<-$0E,X                 ; D8A0 6c12
loc_D8A2
        JSR    enemy_color_step         ; D8A2 bdd244  빛나는 색을 진행한다
        JSR    enemy_anim_step          ; D8A5 bdd2e8
        JMP    enemy_free_if_outside    ; D8A8 7ecfc9

* 다음 폭발 전 지연을 56 프레임으로 설정하고 다음 상태로 간다. 종류 B도 쓴다.
loc_D8AB
        LDA    #$1C                     ; D8AB 861c  다음 폭발까지의 간격: $1C * 2프레임
        STA    <$15,X                   ; D8AD a78815
        INC    <<-$0E,X                 ; D8B0 6c12
        JMP    enemy_free_if_outside    ; D8B2 7ecfc9

* 상태 2와 6(종류 B: 2): 2프레임 단위로 지연한 뒤 폭발을 시작한다.
blast_delay
        JSR    enemy_color_step         ; D8B5 bdd244
        JSR    enemy_anim_step          ; D8B8 bdd2e8
        LDA    <frame_count             ; D8BB 9618
        LSRA                            ; D8BD 44  두 프레임에 한 번만 센다
        BCC    loc_D8D2                 ; D8BE 2412
        DEC    <$15,X                   ; D8C0 6a8815
        BNE    loc_D8D2                 ; D8C3 260d  끝나지 않음
        LDU    #blast_anims             ; D8C5 ce60fa  네 부분짜리 폭발, 78 프레임
        JSR    enemy_anim_start         ; D8C8 bdd28b
        LDB    #$2E                     ; D8CB c62e  폭발 소리
        JSR    sound_request            ; D8CD bd89a3
        INC    <<-$0E,X                 ; D8D0 6c12
loc_D8D2
        JMP    enemy_free_if_outside    ; D8D2 7ecfc9

* 상태 3과 7(종류 B: 3): 폭발이 첫 표시에 도달하면 그 아래의 배경을 교체한다.
blast_replace
        JSR    enemy_anim_step          ; D8D5 bdd2e8
        LDA    <script_event            ; D8D8 96a1
        BEQ    loc_D8E4                 ; D8DA 2708  18 프레임 뒤의 표시
        JSR    map_replace_blocks       ; D8DC bdc72d  이 종류에 속하는 블록을 그린다
        INC    blast_step               ; D8DF 7c3b09  조각이 하나 더 사라졌다
        INC    <<-$0E,X                 ; D8E2 6c12
loc_D8E4
        JMP    enemy_free_if_outside    ; D8E4 7ecfc9

* 종류 8, 상태 4: 폭발이 끝날 때까지 해롭고, 그다음 오른쪽으로 64 픽셀 옮겨 종류 9가 된다.
blast_step_1
        LDA    <<-$10,X                 ; D8E7 a610
        ORA    #$40                     ; D8E9 8a40  접촉 켜짐
        STA    <<-$10,X                 ; D8EB a710
        JSR    enemy_anim_step          ; D8ED bdd2e8
        LDA    <script_event            ; D8F0 96a1
        BPL    loc_D902                 ; D8F2 2a0e  끝 표시 b7을 기다린다
        LDA    <<-$10,X                 ; D8F4 a610
        ANDA   #$BF                     ; D8F6 84bf  접촉 꺼짐
        STA    <<-$10,X                 ; D8F8 a710
        JSR    enemy_move               ; D8FA bdd38f  x - 64
        INC    <<-$0F,X                 ; D8FD 6c11  종류 8 -> 9
        JMP    loc_D8AB                 ; D8FF 7ed8ab  상태 6에 쓸 지연 56 프레임. 다음은 상태 5
loc_D902
        JMP    enemy_free_if_outside    ; D902 7ecfc9

* 종류 9, 상태 5: 조각 두 개가 사라질 때까지 기다린다(둘째 것은 종류 B가 없앤다).
blast_wait_other
        LDA    blast_step               ; D905 b63b09
        CMPA   #$02                     ; D908 8102  정확히 2
        BNE    loc_D90E                 ; D90A 2602
        INC    <<-$0E,X                 ; D90C 6c12
loc_D90E
        JMP    enemy_free_if_outside    ; D90E 7ecfc9

* 종류 9, 상태 8: 해롭다. 첫 표시에서 종류 A가 되어 같은 자리의 셋째 조각을 교체한다.
blast_step_2
        LDA    <<-$10,X                 ; D911 a610
        ORA    #$40                     ; D913 8a40  접촉 켜짐
        STA    <<-$10,X                 ; D915 a710
        JSR    enemy_anim_step          ; D917 bdd2e8
        LDA    <script_event            ; D91A 96a1
        BEQ    loc_D925                 ; D91C 2707  아직 표시 없음
        INC    <<-$0F,X                 ; D91E 6c11  종류 9 -> A
        JSR    map_replace_blocks       ; D920 bdc72d  종류 A의 블록
        INC    <<-$0E,X                 ; D923 6c12
loc_D925
        JMP    enemy_free_if_outside    ; D925 7ecfc9

* 종류 A 상태 9, 종류 B 상태 4: 폭발이 끝날 때까지 해롭고, 그다음 기록을 해제한다.
blast_last
        LDA    <<-$10,X                 ; D928 a610
        ORA    #$40                     ; D92A 8a40  접촉 켜짐
        STA    <<-$10,X                 ; D92C a710
        JSR    enemy_anim_step          ; D92E bdd2e8
        LDA    <script_event            ; D931 96a1
        BPL    loc_D938                 ; D933 2a03  아직 끝 표시가 아님
        JSR    enemy_free               ; D935 bdcfd5  기록을 비운다
loc_D938
        JMP    enemy_free_if_outside    ; D938 7ecfc9

* 종류 B: 연쇄의 둘째 폭발(스테이지 0의 다리). 첫 조각이 사라지면 시작한다.
blast_b_main
        LDU    #blast_b_states          ; D93B cef580
        JMP    [B,U]                    ; D93E 6ed5  상태 0 초기화, 1 대기, 2 지연, 3 교체, 4 끝

* 종류 B, 상태 1: 조각이 정확히 하나 사라질 때까지 기다린다.
blast_b_wait
        LDA    blast_step               ; D940 b63b09
        DECA                            ; D943 4a
        BNE    loc_D949                 ; D944 2603  1 아님
        JMP    loc_D8AB                 ; D946 7ed8ab  지연 56 프레임, 다음 상태
loc_D949
        JMP    enemy_free_if_outside    ; D949 7ecfc9

* 종류 18: 스테이지 인덱스 3의 보스 핵(목록 FE8A 의 끝에 한 번 배치). 내구력 22, 색 8로 나타낸다. 관찰: 외계 관문 한가운데의 심장 모양 문장, 파랑이다가 나중에 빨강과 노랑.
core18_main
        LDU    #core18_states           ; D94C cef58a
        JMP    [B,U]                    ; D94F 6ed5  상태 0 초기화, 1 대기, 2 온전함, 3 약해짐, 4 폭발, 5 끝

* 종류 18, 상태 0.
core18_init
        LDU    #core18_sizes            ; D951 cef596
        LDD    ,U++                     ; D954 ecc1
        STA    <<$0D,X                  ; D956 a70d  0: 닿아도 무해
        STB    <<$0F,X                  ; D958 e70f  피격 판정 반폭 $0C
        LDA    ,U+                      ; D95A a6c0
        STA    <$1A,X                   ; D95C a7881a  $16 = 내구력 22
        LDU    #core18_anims            ; D95F ce69bc  정지 그림 하나, 코드 78
        JSR    enemy_anim_start         ; D962 bdd28b
        INC    <<-$0E,X                 ; D965 6c12
        LDU    #core_pulse_colors       ; D967 ce6442  팔레트 스크립트: 색 8이 천천히 맥동한다
        JMP    enemy_color_start        ; D96A 7ed20b

* 종류 18, 상태 1: 화면 안에 들어오면 맞을 수 있게 되고 자동 스크롤을 시작한다.
core18_wait
        LDU    #core18_window           ; D96D cef599
        JSR    in_window                ; D970 bdd58d
        BCC    loc_D97D                 ; D973 2408  아직 아님
        LDA    <<-$10,X                 ; D975 a610
        ORA    #$40                     ; D977 8a40  맞을 수 있음
        STA    <<-$10,X                 ; D979 a710
        INC    <<-$0E,X                 ; D97B 6c12
loc_D97D
        LDA    <auto_scroll             ; D97D 96e5  자동 스크롤($10E5). 0이 아니면 새 보병도 막는다(AECB)
        BNE    loc_D985                 ; D97F 2604  이미 진행 중
        LDA    #$FF                     ; D981 86ff
        STA    <auto_scroll             ; D983 97e5
loc_D985
        JMP    enemy_free_if_outside    ; D985 7ecfc9

* 종류 18, 상태 2: 자체 명중 처리, 내구력이 8 남을 때까지.
core18_full
        LDA    <<-$10,X                 ; D988 a610
        BITA   #$20                     ; D98A 8520  b5 = 이번 프레임에 탄에 맞음
        BEQ    loc_D9AA                 ; D98C 271c  맞지 않음
        ANDA   #$DF                     ; D98E 84df
        ORA    #$40                     ; D990 8a40  명중 비트를 지운다, 다시 맞을 수 있다
        STA    <<-$10,X                 ; D992 a710
        LDB    <$1A,X                   ; D994 e6881a
        SUBB   #$01                     ; D997 c001  탄마다 내구력 1
        STB    <$1A,X                   ; D999 e7881a
        CMPB   #$08                     ; D99C c108  8 이하로 남았는가?
        BLS    loc_D9C7                 ; D99E 2327
        LDB    #$15                     ; D9A0 c615  명중 소리
        JSR    sound_request            ; D9A2 bd89a3
        LDA    #$01                     ; D9A5 8601  아래의 섬광을 요청
        STA    <$16,X                   ; D9A7 a78816
loc_D9AA
        JSR    enemy_color_step         ; D9AA bdd244  팔레트 스크립트를 진행
        LDA    <script_event            ; D9AD 96a1
        BEQ    loc_D9B6                 ; D9AF 2705  표시 = 가장 밝은 순간
        LDB    #$30                     ; D9B1 c630  맥동 소리
        JSR    sound_request            ; D9B3 bd89a3
loc_D9B6
        LDA    <$16,X                   ; D9B6 a68816
        BEQ    loc_D9C4                 ; D9B9 2709  이번 프레임에 명중 없음
        CLR    <$16,X                   ; D9BB 6f8816
        LDU    #core_hit_colors         ; D9BE ce6463  섬광 스크립트, 그다음 다시 맥동으로
        JSR    enemy_color_start        ; D9C1 bdd20b
loc_D9C4
        JMP    enemy_free_if_outside    ; D9C4 7ecfc9
loc_D9C7
        LDU    #core_weak_colors        ; D9C7 ce647a  약해짐: 다른 색의 더 빠른 스크립트
        JSR    enemy_color_start        ; D9CA bdd20b
        INC    <<-$0E,X                 ; D9CD 6c12  상태 3으로
        BRA    loc_D9C4                 ; D9CF 20f3

* 종류 18, 상태 3: 마지막 내구력 8.
core18_weak
        LDA    <<-$10,X                 ; D9D1 a610
        BITA   #$20                     ; D9D3 8520
        BEQ    loc_DA08                 ; D9D5 2731  맞지 않음
        ANDA   #$DF                     ; D9D7 84df
        STA    <<-$10,X                 ; D9D9 a710  b6은 이미 지워져 있다
        LDB    <$1A,X                   ; D9DB e6881a
        SUBB   #$01                     ; D9DE c001  탄마다 내구력 1
        STB    <$1A,X                   ; D9E0 e7881a
        BLS    loc_D9F0                 ; D9E3 230b  파괴됨
        ORA    #$40                     ; D9E5 8a40  다시 맞을 수 있음
        STA    <<-$10,X                 ; D9E7 a710
        LDB    #$15                     ; D9E9 c615  명중 소리
        JSR    sound_request            ; D9EB bd89a3
        BRA    loc_DA08                 ; D9EE 2018
loc_D9F0
        ORA    #$04                     ; D9F0 8a04  b2 = 죽는 중
        STA    <<-$10,X                 ; D9F2 a710
        JSR    enemy_score              ; D9F4 bdd4f2  마지막 탄을 쏜 플레이어의 점수
        LDU    #core_dead_color         ; D9F7 ce64ad  색 8은 $001F 로 남는다
        JSR    enemy_color_start        ; D9FA bdd20b
        LDU    #core18_blast_anims      ; D9FD ce6008  폭발, 90 프레임
        JSR    enemy_anim_start         ; DA00 bdd28b
        INC    <<-$0E,X                 ; DA03 6c12
        JMP    enemy_free_if_outside    ; DA05 7ecfc9
loc_DA08
        JSR    enemy_color_step         ; DA08 bdd244  팔레트 스크립트를 진행
        LDA    <script_event            ; DA0B 96a1
        BEQ    loc_DA14                 ; DA0D 2705  표시 없음
        LDB    #$31                     ; DA0F c631  둘째 맥동 소리
        JSR    sound_request            ; DA11 bd89a3
loc_DA14
        JMP    enemy_free_if_outside    ; DA14 7ecfc9

* 종류 18, 상태 4: 폭발의 첫 표시에서 다른 모든 적이 죽는다.
core18_explode
        JSR    enemy_anim_step          ; DA17 bdd2e8
        LDA    <script_event            ; DA1A 96a1
        BEQ    loc_DA36                 ; DA1C 2718  18 프레임 뒤의 표시
        LDB    #$2E                     ; DA1E c62e  폭발 소리
        JSR    sound_request            ; DA20 bd89a3
        LDB    #$80                     ; DA23 c680  소리 $80, 보스가 죽을 때 항상 요청된다
        JSR    sound_request            ; DA25 bd89a3
        INC    kill_all_enemies         ; DA28 7c3b2c  $3B2C: D08F 루틴을 쓰는 적이 모두 죽는다
        INC    spawning_off             ; DA2B 7c3b62  $3B62: 보스가 죽었다
        JSR    foes_kill_all            ; DA2E bdaed9  보병을 죽인다
        JSR    shots_clear              ; DA31 bd85f0  탄을 모두 없앤다
        INC    <<-$0E,X                 ; DA34 6c12
loc_DA36
        JMP    enemy_free_if_outside    ; DA36 7ecfc9

* 유형 18, 상태 5: 폭발이 끝나면 유형 2C 물체를 만들고 사라진다.
core18_end
        JSR    enemy_anim_step          ; DA39 bdd2e8
        LDA    <script_event            ; DA3C 96a1
        BPL    loc_DA49                 ; DA3E 2a09  끝 표시 b7을 기다린다
        LDU    #core18_blast_script     ; DA40 cef5a1  항목 하나: 유형 $2C, 위치 x - $10, y + $78
        JSR    spawn_script_start       ; DA43 bdd480  바로 만든다
        JMP    enemy_free               ; DA46 7ecfd5  기록을 비운다
loc_DA49
        JMP    enemy_free_if_outside    ; DA49 7ecfc9

* 유형 C: 스테이지 인덱스 0의 보스 핵(목록 FD02). 4부분, 내구력 20. 죽음 처리는 자체 코드. 관찰: 요새 벽 아래쪽의 둥근 핵, 파란색이고 약해지면 빨간색. 벽에 구멍이 남는다.
core0c_main
        LDU    #core0c_states           ; DA4C cef5a6
        JMP    [B,U]                    ; DA4F 6ed5  상태 0 초기화, 1 대기, 2 스크롤이 끝나기를 대기, 3 온전함, 4 약해짐, 5 폭발, 6 끝

* 유형 C, 상태 0.
core0c_init
        LDU    #core0c_sizes            ; DA51 cef5b4
        LDD    ,U++                     ; DA54 ecc1
        STA    <<$0D,X                  ; DA56 a70d  0: 닿아도 무해
        STB    <<$0F,X                  ; DA58 e70f  피격 판정 반폭 $0A
        LDA    ,U+                      ; DA5A a6c0
        STA    <$1A,X                   ; DA5C a7881a  $14 = 내구력 20
        LDU    #core0c_anims            ; DA5F ce617a  4부분으로 된 문. 스크립트는 폭발로 이어진다
        JSR    enemy_anim_start         ; DA62 bdd28b
        INC    <<-$0E,X                 ; DA65 6c12
        LDU    #core_pulse_colors       ; DA67 ce6442  팔레트 스크립트: 색 8이 천천히 맥동한다
        JMP    enemy_color_start        ; DA6A 7ed20b

* 유형 C, 상태 1: 화면에 들어오면 자동 스크롤이 시작된다.
core0c_wait
        LDU    #core0c_window           ; DA6D cef5b7
        JSR    in_window                ; DA70 bdd58d
        BCC    loc_DA7B                 ; DA73 2406  아직 아님
        LDA    #$FF                     ; DA75 86ff
        STA    <auto_scroll             ; DA77 97e5  자동 스크롤, 속도 -1 (b0:60F5 에서 읽음). 그동안 새 보병 없음
        INC    <<-$0E,X                 ; DA79 6c12
loc_DA7B
        JMP    enemy_free_if_outside    ; DA7B 7ecfc9

* 유형 C, 상태 2: 스테이지가 끝까지 스크롤되면 전투가 시작된다.
core0c_wait_scroll
        LDD    <scroll_y_dist           ; DA7E dcb0
        CMPD   #$05FE                   ; DA80 108305fe  $5FE 픽셀 = 스테이지의 끝
        BCS    loc_DA92                 ; DA84 250c
        LDA    <<-$10,X                 ; DA86 a610
        ORA    #$40                     ; DA88 8a40  맞을 수 있음
        STA    <<-$10,X                 ; DA8A a710
        CLR    <auto_scroll             ; DA8C 0fe5  자동 스크롤을 멈춘다
        INC    <fight_lock              ; DA8E 0ce3  보스전 플래그
        INC    <<-$0E,X                 ; DA90 6c12
loc_DA92
        JMP    enemy_free_if_outside    ; DA92 7ecfc9

* 유형 C, 상태 3: D988 처럼 자체 명중 처리, 내구력이 8 남을 때까지.
core0c_full
        LDA    <<-$10,X                 ; DA95 a610
        BITA   #$20                     ; DA97 8520  b5 = 이번 프레임에 탄에 맞음
        BEQ    loc_DAB7                 ; DA99 271c  맞지 않음
        ANDA   #$DF                     ; DA9B 84df
        ORA    #$40                     ; DA9D 8a40  명중 비트를 지운다, 다시 맞을 수 있다
        STA    <<-$10,X                 ; DA9F a710
        LDB    <$1A,X                   ; DAA1 e6881a
        SUBB   #$01                     ; DAA4 c001  탄마다 내구력 1
        STB    <$1A,X                   ; DAA6 e7881a
        CMPB   #$08                     ; DAA9 c108  8 이하로 남았는가?
        BLS    loc_DAD4                 ; DAAB 2327
        LDB    #$15                     ; DAAD c615  명중 소리
        JSR    sound_request            ; DAAF bd89a3
        LDA    #$01                     ; DAB2 8601  아래의 섬광을 요청
        STA    <$16,X                   ; DAB4 a78816
loc_DAB7
        JSR    enemy_color_step         ; DAB7 bdd244  팔레트 스크립트를 진행
        LDA    <script_event            ; DABA 96a1
        BEQ    loc_DAC3                 ; DABC 2705  표시 = 가장 밝은 순간
        LDB    #$30                     ; DABE c630  맥동 소리
        JSR    sound_request            ; DAC0 bd89a3
loc_DAC3
        LDA    <$16,X                   ; DAC3 a68816
        BEQ    loc_DAD1                 ; DAC6 2709  이번 프레임에 명중 없음
        CLR    <$16,X                   ; DAC8 6f8816
        LDU    #core_hit_colors         ; DACB ce6463  섬광 스크립트, 그다음 다시 맥동으로
        JSR    enemy_color_start        ; DACE bdd20b
loc_DAD1
        JMP    enemy_free_if_outside    ; DAD1 7ecfc9
loc_DAD4
        LDU    #core_weak_colors        ; DAD4 ce647a  약해짐: 다른 색의 더 빠른 스크립트
        JSR    enemy_color_start        ; DAD7 bdd20b
        INC    <<-$0E,X                 ; DADA 6c12
        BRA    loc_DAD1                 ; DADC 20f3

* 유형 C, 상태 4: 마지막 내구력 8, D9D1 과 같다.
core0c_weak
        LDA    <<-$10,X                 ; DADE a610
        BITA   #$20                     ; DAE0 8520
        BEQ    loc_DB12                 ; DAE2 272e  맞지 않음
        ANDA   #$DF                     ; DAE4 84df
        STA    <<-$10,X                 ; DAE6 a710  b6은 이미 지워져 있다
        LDB    <$1A,X                   ; DAE8 e6881a
        SUBB   #$01                     ; DAEB c001  탄마다 내구력 1
        STB    <$1A,X                   ; DAED e7881a
        BLS    loc_DAFD                 ; DAF0 230b  파괴됨
        ORA    #$40                     ; DAF2 8a40  다시 맞을 수 있음
        STA    <<-$10,X                 ; DAF4 a710
        LDB    #$15                     ; DAF6 c615  명중 소리
        JSR    sound_request            ; DAF8 bd89a3
        BRA    loc_DB12                 ; DAFB 2015
loc_DAFD
        ORA    #$04                     ; DAFD 8a04  b2 = 죽는 중
        STA    <<-$10,X                 ; DAFF a710
        JSR    enemy_score              ; DB01 bdd4f2  마지막 탄을 쏜 플레이어의 점수
        JSR    enemy_anim_step          ; DB04 bdd2e8  첫 그림을 벗어난다. 여기부터 스크립트는 폭발이다
        LDU    #core_dead_color         ; DB07 ce64ad  색 8은 $001F 로 남는다
        JSR    enemy_color_start        ; DB0A bdd20b
        INC    <<-$0E,X                 ; DB0D 6c12
        JMP    enemy_free_if_outside    ; DB0F 7ecfc9
loc_DB12
        JSR    enemy_color_step         ; DB12 bdd244  팔레트 스크립트를 진행
        LDA    <script_event            ; DB15 96a1
        BEQ    loc_DB1E                 ; DB17 2705  표시 없음
        LDB    #$31                     ; DB19 c631  둘째 맥동 소리
        JSR    sound_request            ; DB1B bd89a3
loc_DB1E
        JMP    enemy_free_if_outside    ; DB1E 7ecfc9

* 유형 C, 상태 5: 이벤트 값 2(25 프레임)에서 전투가 끝나고, 값 1(18 프레임 뒤)에서 배경을 바꾼다.
core0c_explode
        JSR    enemy_anim_step          ; DB21 bdd2e8
        LDA    <script_event            ; DB24 96a1
        BEQ    loc_DB4E                 ; DB26 2726  이벤트 없음
        DECA                            ; DB28 4a  값이 1인가?
        BEQ    loc_DB49                 ; DB29 271e
        LDB    #$2E                     ; DB2B c62e  폭발 소리
        JSR    sound_request            ; DB2D bd89a3
        LDB    #$80                     ; DB30 c680  소리 $80, 보스가 죽을 때 항상 요청된다
        JSR    sound_request            ; DB32 bd89a3
        CLR    <fight_lock              ; DB35 0fe3  전투가 끝났다
        LDA    #$FF                     ; DB37 86ff  다시 자동 스크롤. 새 보병 없음
        STA    <auto_scroll             ; DB39 97e5
        INC    boss_dead                ; DB3B 7c3b2d  $3B2D: 스테이지 승리, 플레이어 코드(897C, C20D)가 쓴다
        INC    kill_all_enemies         ; DB3E 7c3b2c  $3B2C: D08F 루틴을 쓰는 적이 모두 죽는다
        JSR    foes_kill_all            ; DB41 bdaed9  보병을 죽인다
        JSR    shots_clear              ; DB44 bd85f0  탄을 모두 없앤다
        BRA    loc_DB4E                 ; DB47 2005
loc_DB49
        JSR    map_replace_blocks       ; DB49 bdc72d  부서진 벽을 그린다
        INC    <<-$0E,X                 ; DB4C 6c12
loc_DB4E
        JMP    enemy_free_if_outside    ; DB4E 7ecfc9

* 유형 C, 상태 6: 폭발이 끝나면 기록을 비운다.
core0c_end
        JSR    enemy_anim_step          ; DB51 bdd2e8
        LDA    <script_event            ; DB54 96a1
        BPL    loc_DB5B                 ; DB56 2a03  아직 끝 표시가 아님
        JMP    enemy_free               ; DB58 7ecfd5
loc_DB5B
        JMP    enemy_free_if_outside    ; DB5B 7ecfc9

* 유형 12: 보스가 죽은 뒤($3B2D) 무작위 시점에 시작해 되풀이되는 폭발. 관찰: 핵이 부서진 뒤 스테이지 0의 벽에 다섯 개.
after_blast_main
        LDU    #after_blast_states      ; DB5E cef5bb
        JMP    [B,U]                    ; DB61 6ed5  상태 0 초기화, 1 대기, 2 지연, 3 실행

* 유형 12, 상태 0: 크기와 내구력 0, 그림은 비어 있다.
after_blast_init
        LDU    #after_blast_sizes       ; DB63 cef5c3
        LDD    ,U++                     ; DB66 ecc1
        STA    <<$0D,X                  ; DB68 a70d  플레이어와 접촉 없음
        STB    <<$0F,X                  ; DB6A e70f  탄과도 접촉 없음
        LDA    ,U+                      ; DB6C a6c0
        STA    <$1A,X                   ; DB6E a7881a
        INC    <<-$0E,X                 ; DB71 6c12
        LDU    #after_blast_12_anims    ; DB73 ce69c2  16 프레임 비어 있다가 8프레임짜리 그림 8장, 반복
        JMP    enemy_anim_start         ; DB76 7ed28b

* 유형 12, 상태 1: 보스가 끝나기를 기다린다.
after_blast_wait
        LDA    boss_dead                ; DB79 b63b2d  0이 아니면 스테이지 승리
        BEQ    loc_DB96                 ; DB7C 2718
        JSR    random                   ; DB7E bdd423  난수
        ANDA   #$3F                     ; DB81 843f  0-63 프레임. 0은 256 으로 센다
        STA    <$15,X                   ; DB83 a78815
        INC    <<-$0E,X                 ; DB86 6c12
        BRA    loc_DB96                 ; DB88 200c

* 유형 12, 상태 2: 지연을 센다.
after_blast_delay
        DEC    <$15,X                   ; DB8A 6a8815
        BNE    loc_DB96                 ; DB8D 2607  끝나지 않음
        INC    <<-$0E,X                 ; DB8F 6c12
        BRA    loc_DB96                 ; DB91 2003

* 유형 12, 상태 3: 폭발을 되풀이한다.
after_blast_run
        JSR    enemy_anim_step          ; DB93 bdd2e8
loc_DB96
        JMP    enemy_free_if_outside    ; DB96 7ecfc9

* 유형 D: 회전포, 화면 안에 들어올 때까지 숨어 있다. 가장 가까운 플레이어 쪽으로 돌고 방향이 맞으면 쏜다. 관찰: 둥근 바위판 뒤의 둥근 포, 스테이지 0과 3.
* 포의 필드: -3 방향 0-15 (모니터에서 0 위, 4 오른쪽, 8 아래, $0C 왼쪽), +$15 다음 회전 단계까지의 프레임, +$16 탄 종류 * 2, +$18 원하는 방향, +$1E 표적 플레이어.
gun_d_main
        JSR    enemy_damage             ; DB99 bdd08b  피해와 죽음. 죽는 동안은 여기로 복귀하지 않는다
        LDU    #gun_d_states            ; DB9C cef5c6
        JMP    [B,U]                    ; DB9F 6ed5  상태 0 초기화, 1 대기, 2 열기, 3 올리기, 4 조준, 5 반동, 6 되돌리기, 7 닫기, 8 휴지

* 유형 D, 상태 0. 유형 1C 는 자기 표를 가지고 DBA4 로 들어온다.
gun_d_init
        LDU    #gun_d_sizes             ; DBA1 cef5d8
loc_DBA4
        LDD    ,U++                     ; DBA4 ecc1
        STA    <<$0D,X                  ; DBA6 a70d  0: 닿아도 무해
        STB    <<$0F,X                  ; DBA8 e70f  피격 판정 반폭 $0C
        LDD    ,U++                     ; DBAA ecc1
        ADDA   dip_difficulty           ; DBAC bb3fc3  내구력 + DSW2 의 난이도(0-3)
        STA    <$1A,X                   ; DBAF a7881a
        JSR    eshoot_init              ; DBB2 bdf0c4  B = 탄 종류: +$16 과 첫 발사 지연
        LDA    #$0C                     ; DBB5 860c  왼쪽을 본다
        STA    <<-3,X                   ; DBB7 a71d
        INC    <<-$0E,X                 ; DBB9 6c12
        LDU    #gun_d_opening_anims     ; DBBB ce61ae  그림 5장으로 열린다
        JMP    enemy_anim_start         ; DBBE 7ed28b

* 유형 D와 1C, 상태 1: x $10-$D0 을 기다린다(스테이지 유형 0-2 에서는 y 8-$C0). 유형 E는 다른 범위로 DBC4 에 들어온다.
gun_wait_window
        LDU    #gun_d_window            ; DBC1 cef5dc
loc_DBC4
        JSR    in_window                ; DBC4 bdd58d
        BCC    loc_DBCB                 ; DBC7 2402  아직 아님
        INC    <<-$0E,X                 ; DBC9 6c12
loc_DBCB
        JMP    enemy_free_if_outside    ; DBCB 7ecfc9

* 유형 D와 1C, 상태 2: 열기.
gun_open
        JSR    enemy_anim_step          ; DBCE bdd2e8
        LDA    <script_event            ; DBD1 96a1
        BEQ    loc_DBE7                 ; DBD3 2712  이벤트 없음
        BPL    loc_DBE1                 ; DBD5 2a0a  표식, 끝은 아님
        LDU    #gun_d_raise_anims       ; DBD7 ce61ce  열림: 둘째 부분인 포신이 올라온다
        JSR    enemy_anim_start         ; DBDA bdd28b
        INC    <<-$0E,X                 ; DBDD 6c12
        BRA    loc_DBE7                 ; DBDF 2006
loc_DBE1
        LDA    <<-$10,X                 ; DBE1 a610
        ORA    #$40                     ; DBE3 8a40  반쯤 열림: 이제부터 맞을 수 있다
        STA    <<-$10,X                 ; DBE5 a710
loc_DBE7
        JMP    enemy_free_if_outside    ; DBE7 7ecfc9

* 유형 D와 1C, 상태 3: 포신이 올라오고 나서 시작 방향을 보인다.
gun_raise
        JSR    enemy_anim_step          ; DBEA bdd2e8
        LDA    <script_event            ; DBED 96a1
        BEQ    loc_DBF5                 ; DBEF 2704  17프레임
        INC    <<-$0E,X                 ; DBF1 6c12
        BRA    loc_DC36                 ; DBF3 2041
loc_DBF5
        JMP    enemy_free_if_outside    ; DBF5 7ecfc9

* 유형 D, 상태 4: 가장 가까운 플레이어 쪽으로 돌고 방향이 맞으면 쏜다. 범위 밖이면 되돌리고 닫는다.
gun_d_aim
        LDU    #gun_d_window            ; DBF8 cef5dc
        JSR    in_window                ; DBFB bdd58d
        BCS    loc_DC0B                 ; DBFE 250b  아직 범위 안
loc_DC00
        LDA    #$0C                     ; DC00 860c  범위 밖: 원하는 방향 = 왼쪽
        STA    <$18,X                   ; DC02 a78818
        INC    <<-$0E,X                 ; DC05 6c12  두 상태 뒤: 6, 되돌리기
        INC    <<-$0E,X                 ; DC07 6c12
        BRA    loc_DC58                 ; DC09 204d
loc_DC0B
        JSR    target_nearest_player    ; DC0B bdd3ba  +$1E = 가장 가까운 활동 중인 플레이어
        JSR    aim_at_target            ; DC0E bdd417  +$18 = 그 플레이어로 향하는 방향
        JSR    turn_amount              ; DC11 bdd39b  A = 필요한 회전, 부호 있음
        BNE    loc_DC21                 ; DC14 260b  방향이 맞지 않음
loc_DC16
        JSR    eshoot_step              ; DC16 bdef36  발사 지연과 발사. 이벤트 1 = 쏘았다
        LDA    <script_event            ; DC19 96a1
        BEQ    loc_DC21                 ; DC1B 2704
        INC    <<-$0E,X                 ; DC1D 6c12  반동
        BRA    loc_DC58                 ; DC1F 2037
loc_DC21
        DEC    <$15,X                   ; DC21 6a8815  다음 단계까지의 프레임
        BNE    loc_DC58                 ; DC24 2632
        LDB    <turn_step               ; DC26 d6da  D39B 에서 온 부호 있는 회전
        BEQ    loc_DC36                 ; DC28 270c  방향이 맞음: 다시 그리기만 한다
        LDA    #$01                     ; DC2A 8601  시계 방향으로 한 단계, 22.5 도
        TSTB                            ; DC2C 5d
        BPL    loc_DC30                 ; DC2D 2a01
        NEGA                            ; DC2F 40  또는 반시계 방향
loc_DC30
        ADDA   <<-3,X                   ; DC30 ab1d
        ANDA   #$0F                     ; DC32 840f  16 방향
        STA    <<-3,X                   ; DC34 a71d
loc_DC36
        LDU    #gun_d_turn_times        ; DC36 cef5e4  회전 단계 사이의 지연, 랭크별
        LDB    diff_level               ; DC39 f63fc0
        LDA    B,U                      ; DC3C a6c5
        STA    <$15,X                   ; DC3E a78815
        LDU    #gun_d_aim_anims         ; DC41 ce61ea  포신 그림, 방향마다 포인터 하나
        LDA    <<-3,X                   ; DC44 a61d
        LSLA                            ; DC46 48  포인터당 2바이트
        LEAU   A,U                      ; DC47 33c6
loc_DC49
        LDA    <<-$10,X                 ; DC49 a610  공통 끝부분: U = 그림의 포인터, 부분 2만 바꾼다
        ANDA   #$FD                     ; DC4B 84fd  부분 1을 애니메이션 시작에서 뺀다
        STA    <<-$10,X                 ; DC4D a710
        JSR    enemy_anim_start         ; DC4F bdd28b
        LDA    <<-$10,X                 ; DC52 a610
        ORA    #$02                     ; DC54 8a02  부분 1을 다시 넣는다
        STA    <<-$10,X                 ; DC56 a710
loc_DC58
        JMP    enemy_free_if_outside    ; DC58 7ecfc9

* 유형 D, 1C, E, 상태 5: 5프레임 반동 뒤 다시 조준.
gun_recoil
        JSR    enemy_anim_step          ; DC5B bdd2e8
        LDA    <script_event            ; DC5E 96a1
        BEQ    loc_DC64                 ; DC60 2702  끝나지 않음
        DEC    <<-$0E,X                 ; DC62 6a12  상태 4 로 복귀
loc_DC64
        JMP    enemy_free_if_outside    ; DC64 7ecfc9

* 유형 D와 1C, 상태 6: 왼쪽으로 돌고 나서 닫는다.
gun_turn_back
        JSR    turn_amount              ; DC67 bdd39b
        BNE    loc_DC21                 ; DC6A 26b5  아직 아님: 다음 단계
        LDU    #gun_d_closing_anims     ; DC6C ce62aa  닫기, 44프레임
        JSR    enemy_anim_start         ; DC6F bdd28b
        INC    <<-$0E,X                 ; DC72 6c12
        JMP    enemy_free_if_outside    ; DC74 7ecfc9

* 유형 D, 1C, E, 상태 7: 닫기.
gun_close
        JSR    enemy_anim_step          ; DC77 bdd2e8
        LDA    <script_event            ; DC7A 96a1
        BEQ    gun_rest                 ; DC7C 270c  이벤트 없음
        BPL    loc_DC84                 ; DC7E 2a04  표식, 끝은 아님
        INC    <<-$0E,X                 ; DC80 6c12  완전히 닫혔다
        BRA    gun_rest                 ; DC82 2006
loc_DC84
        LDA    <<-$10,X                 ; DC84 a610
        ANDA   #$BF                     ; DC86 84bf  더는 맞지 않음
        STA    <<-$10,X                 ; DC88 a710

* 유형 D, 1C, E, 마지막 상태: 화면을 벗어날 때까지 아무것도 안 한다.
gun_rest
        JMP    enemy_free_if_outside    ; DC8A 7ecfc9

* 유형 1C: 유형 D와 같지만 아무 방향으로나 쏘고, 방향이 맞기를 기다리지 않으며, 내구력이 9다. 관찰: 같은 둥근 포, 스테이지 3의 외계인 문 왼쪽과 오른쪽.
gun_1c_main
        JSR    enemy_damage             ; DC8D bdd08b  피해와 죽음
        LDU    #gun_1c_states           ; DC90 cef5f4
        JMP    [B,U]                    ; DC93 6ed5  상태는 유형 D와 같다

* 종류 1C, 상태 0.
gun_1c_init
        LDU    #gun_1c_sizes            ; DC95 cef606
        JMP    loc_DBA4                 ; DC98 7edba4  내구력 9, 탄 종류 0

* 종류 1C, 상태 4.
gun_1c_aim
        LDU    #gun_d_window            ; DC9B cef5dc
        JSR    in_window                ; DC9E bdd58d
        LBCC   loc_DC00                 ; DCA1 1024ff5b  범위 밖: 되돌리고 닫는다
        JSR    target_nearest_player    ; DCA5 bdd3ba  +$1E = 가장 가까운 활동 중인 플레이어
        JSR    aim_at_target            ; DCA8 bdd417  +$18 = 그 플레이어로 향하는 방향
        JSR    turn_amount              ; DCAB bdd39b  회전을 $10DA 에 남긴다
        JMP    loc_DC16                 ; DCAE 7edc16  먼저 쏘고 그다음에 돈다

* 유형 E: 왼쪽과 그 위 두 단계 사이(방향 $0C-$0E)에서만 도는 포. 탄 종류 1, 내구력 7. 관찰: 땅에서 솟아오르는 흰색과 금색 대포, 스테이지 0과 3.
gun_e_main
        JSR    enemy_damage             ; DCB1 bdd08b  피해와 죽음
        LDU    #gun_e_states            ; DCB4 cef60a
        JMP    [B,U]                    ; DCB7 6ed5  상태 0 초기화, 1 대기, 2 열기, 3 조준, 4 반동, 5 되돌리기, 6 닫기, 7 휴지

* 유형 E, 상태 0. 유형 13 과 14 는 U = 표, A = 방향으로 DCCA 에 들어온다.
gun_e_init
        LDU    #gun_e_opening_anims     ; DCB9 ce62db  그림 7장으로 열린다
        JSR    enemy_anim_start         ; DCBC bdd28b
        LDU    #gun_e_color             ; DCBF ce64b1  고정 색 하나, 스크립트 없음
        JSR    enemy_color_start        ; DCC2 bdd20b
        LDU    #gun_e_sizes             ; DCC5 cef61a
        LDA    #$0C                     ; DCC8 860c  왼쪽을 본다
loc_DCCA
        STA    <<-3,X                   ; DCCA a71d
        LDD    ,U++                     ; DCCC ecc1
        STA    <<$0D,X                  ; DCCE a70d  0: 닿아도 무해
        STB    <<$0F,X                  ; DCD0 e70f  피격 판정 반폭
        LDD    ,U++                     ; DCD2 ecc1
        ADDA   dip_difficulty           ; DCD4 bb3fc3  내구력 + DSW2 의 난이도(0-3)
        STA    <$1A,X                   ; DCD7 a7881a
        JSR    eshoot_init              ; DCDA bdf0c4  B = 탄 종류: +$16 과 첫 발사 지연
        INC    <<-$0E,X                 ; DCDD 6c12
        RTS                             ; DCDF 39

* 유형 E, 상태 1: x $20-$A0 을 기다린다(스테이지 유형 0-2 에서는 y $40-$C0).
gun_e_wait
        LDU    #gun_e_window            ; DCE0 cef61e
        JMP    loc_DBC4                 ; DCE3 7edbc4

* 유형 E, 상태 2: 열기.
gun_e_open
        JSR    enemy_anim_step          ; DCE6 bdd2e8
        LDA    <script_event            ; DCE9 96a1
        BEQ    loc_DCF9                 ; DCEB 270c  이벤트 없음
        BPL    loc_DCF3                 ; DCED 2a04  표식, 끝은 아님
        INC    <<-$0E,X                 ; DCEF 6c12  열림: 첫 회전 지연과 그림
        BRA    loc_DD42                 ; DCF1 204f
loc_DCF3
        LDA    <<-$10,X                 ; DCF3 a610
        ORA    #$40                     ; DCF5 8a40  반쯤 열림: 이제부터 맞을 수 있다
        STA    <<-$10,X                 ; DCF7 a710
loc_DCF9
        JMP    enemy_free_if_outside    ; DCF9 7ecfc9

* 유형 E, 상태 3: DBF8 과 같고 방향 수가 적다.
gun_e_aim
        LDU    #gun_e_window            ; DCFC cef61e
        JSR    in_window                ; DCFF bdd58d
        BCS    loc_DD0F                 ; DD02 250b  아직 범위 안
        LDA    #$0C                     ; DD04 860c  범위 밖: 원하는 방향 = 왼쪽
        STA    <$18,X                   ; DD06 a78818
        INC    <<-$0E,X                 ; DD09 6c12  두 상태 뒤: 5, 되돌리기
        INC    <<-$0E,X                 ; DD0B 6c12
        BRA    loc_DD5A                 ; DD0D 204b
loc_DD0F
        JSR    target_nearest_player    ; DD0F bdd3ba  +$1E = 가장 가까운 활동 중인 플레이어
        JSR    aim_at_target            ; DD12 bdd417  +$18 = 그 플레이어로 향하는 방향
        JSR    turn_amount              ; DD15 bdd39b
        BNE    loc_DD25                 ; DD18 260b  방향이 맞지 않음
        JSR    eshoot_step              ; DD1A bdef36  발사 지연과 발사
        LDA    <script_event            ; DD1D 96a1
        BEQ    loc_DD25                 ; DD1F 2704
        INC    <<-$0E,X                 ; DD21 6c12  반동
        BRA    loc_DD5A                 ; DD23 2035
loc_DD25
        DEC    <$15,X                   ; DD25 6a8815  다음 단계까지의 프레임
        BNE    loc_DD5A                 ; DD28 2630
        LDB    <turn_step               ; DD2A d6da  D39B 에서 온 부호 있는 회전
        BEQ    loc_DD42                 ; DD2C 2714
        LDA    #$01                     ; DD2E 8601  시계 방향으로 한 단계
        TSTB                            ; DD30 5d
        BPL    loc_DD34                 ; DD31 2a01
        NEGA                            ; DD33 40  또는 반시계 방향
loc_DD34
        ADDA   <<-3,X                   ; DD34 ab1d
        ANDA   #$0F                     ; DD36 840f
        CMPA   #$0B                     ; DD38 810b  왼쪽 아래: 불가능
        BEQ    loc_DD42                 ; DD3A 2706
        CMPA   #$0F                     ; DD3C 810f  바로 위는 방향 0, $0F 는 불가능
        BEQ    loc_DD42                 ; DD3E 2702
        STA    <<-3,X                   ; DD40 a71d
loc_DD42
        LDU    #gun_e_turn_times        ; DD42 cef626  회전 단계 사이의 지연, 랭크별
        LDB    diff_level               ; DD45 f63fc0
        LDA    B,U                      ; DD48 a6c5
        STA    <$15,X                   ; DD4A a78815
        LDU    #gun_e_aim_anims         ; DD4D ce6304  $0C, $0D, $0E 의 포신 그림
        LDA    <<-3,X                   ; DD50 a61d
        SUBA   #$0C                     ; DD52 800c
        LSLA                            ; DD54 48
        LEAU   A,U                      ; DD55 33c6
        JMP    loc_DC49                 ; DD57 7edc49  공통 끝부분으로 그린다
loc_DD5A
        JMP    enemy_free_if_outside    ; DD5A 7ecfc9

* 유형 E, 상태 5: 왼쪽으로 돌고 나서 닫는다.
gun_e_turn_back
        JSR    turn_amount              ; DD5D bdd39b
        BNE    loc_DD25                 ; DD60 26c3  아직 아님
        LDU    #gun_e_closing_anims     ; DD62 ce6328  닫기, 40프레임
        JSR    enemy_anim_start         ; DD65 bdd28b
        INC    <<-$0E,X                 ; DD68 6c12
        JMP    enemy_free_if_outside    ; DD6A 7ecfc9

* 유형 13: 두 부분으로 된 고정포, 내구력 15, 탄 종류 2. 관찰: 스테이지 0 요새 벽의 오른쪽 대포.
gun_13_main
        JSR    enemy_damage             ; DD6D bdd08b  피해와 죽음
        LDU    #gun_13_states           ; DD70 cef636
        JMP    [B,U]                    ; DD73 6ed5  상태 0 초기화, 1 대기, 2 발사, 3 반동

* 종류 13, 상태 0.
gun_13_init
        LDU    #gun_13_anims            ; DD75 ce69e9  13 프레임 동안 그림 5장, 반동 중에만 진행
        JSR    enemy_anim_start         ; DD78 bdd28b
        LDU    #gun_13_sizes            ; DD7B cef63e
        CLRA                            ; DD7E 4f  방향 0
        JMP    loc_DCCA                 ; DD7F 7edcca

* 유형 13 과 14, 상태 1: x가 9-$D0 이면 피격 가능.
gun_fixed_wait
        LDU    #gun_fixed_window        ; DD82 cef642
        JSR    in_window                ; DD85 bdd58d
        BCC    loc_DD92                 ; DD88 2408  아직 아님
        LDA    <<-$10,X                 ; DD8A a610
        ORA    #$40                     ; DD8C 8a40  맞을 수 있음
        STA    <<-$10,X                 ; DD8E a710
        INC    <<-$0E,X                 ; DD90 6c12
loc_DD92
        JMP    enemy_free_if_outside    ; DD92 7ecfc9

* 유형 13 과 14, 상태 2: 발사 지연. 이벤트 1 = 쏘았다.
gun_fixed_shoot
        JSR    target_nearest_player    ; DD95 bdd3ba  가장 가까운 플레이어가 표적
        JSR    eshoot_step              ; DD98 bdef36  지연이 끝나면 쏜다
        LDA    <script_event            ; DD9B 96a1
        BEQ    loc_DDA1                 ; DD9D 2702  탄 없음
        INC    <<-$0E,X                 ; DD9F 6c12
loc_DDA1
        JMP    enemy_free_if_outside    ; DDA1 7ecfc9

* 유형 13 과 14, 상태 3: 그림을 한 번 돌리고 다시 쏜다.
gun_fixed_recoil
        JSR    enemy_anim_step          ; DDA4 bdd2e8
        LDA    <script_event            ; DDA7 96a1
        BEQ    loc_DDAD                 ; DDA9 2702  끝나지 않음
        DEC    <<-$0E,X                 ; DDAB 6a12  상태 2 로 복귀
loc_DDAD
        JMP    enemy_free_if_outside    ; DDAD 7ecfc9

* 유형 14: 유형 13 과 같고 한 부분, 피격 판정 반폭 6, 탄 종류 3. 관찰: 같은 벽의 왼쪽 대포, 포구만 내밀고 있다.
gun_14_main
        JSR    enemy_damage             ; DDB0 bdd08b  피해와 죽음
        LDU    #gun_14_states           ; DDB3 cef64a
        JMP    [B,U]                    ; DDB6 6ed5  상태는 유형 13 과 같다

* 종류 14, 상태 0.
gun_14_init
        LDU    #gun_14_anims            ; DDB8 ce6a01  코드 54-64
        JSR    enemy_anim_start         ; DDBB bdd28b
        LDU    #gun_14_sizes            ; DDBE cef652
        CLRA                            ; DDC1 4f  방향 0
        JMP    loc_DCCA                 ; DDC2 7edcca

* 유형 1E: 내구력 12, 손상 그림 세 장의 표적. 움직이거나 쏘지 않고, 화면을 벗어나도 기록이 비워지지 않는다. 관찰: 기지 방의 벽 앞에 서 있다가 금이 가는 장갑판(스테이지 1과 4).
target_1e_main
        LDA    <<-$10,X                 ; DDC5 a610  명중 비트를 보관한다, 피해 루틴이 지우기 때문
        STA    <$1D,X                   ; DDC7 a7881d
        JSR    enemy_damage_snd1f       ; DDCA bdd085  피해와 죽음
        LDU    #target_1e_states        ; DDCD cef656
        JMP    [B,U]                    ; DDD0 6ed5  상태 0 초기화, 1 지연, 2 명중 대기

* 종류 1E, 상태 0.
target_1e_init
        LDU    #target_1e_anims         ; DDD2 ce6a13  코드 14, 18, 1C: 손상 정도마다 한 단계
        JSR    enemy_anim_start         ; DDD5 bdd28b
        LDU    #target_1e_sizes         ; DDD8 cef65c  시작할 때는 내구력 $FF
        JMP    loc_DE6E                 ; DDDB 7ede6e  크기, 피격 가능, 다음 상태

* 유형 1E, 상태 1. +$15 필드는 초기화 코드도 enemy_spawn 도 설정하지 않는다. 지워진 RAM에서, 그리고 끝까지 셀 때마다 0이므로 장갑판은 256 프레임 동안 안전하다.
* 방의 핵이 시작 후 256 프레임이 되기 전(최소 236)에 죽을 때만 남은 수가 슬롯에 남아, 다음 방의 장갑판은 그 짧은 시간만 안전하다(관찰: 20 프레임, 강제로 만든 경우).
target_1e_delay
        DEC    <$15,X                   ; DDDE 6a8815
        BNE    loc_DDEA                 ; DDE1 2607  끝나지 않음
        LDA    #$0C                     ; DDE3 860c  실제 내구력: 12
        STA    <$1A,X                   ; DDE5 a7881a
        INC    <<-$0E,X                 ; DDE8 6c12
loc_DDEA
        RTS                             ; DDEA 39

* 유형 1E, 상태 2: 내구력이 11 또는 6이 되면 다음 그림.
target_1e_hit
        LDA    <$1D,X                   ; DDEB a6881d
        BITA   #$20                     ; DDEE 8520  이 프레임에 맞았는가?
        BEQ    loc_DDFD                 ; DDF0 270b
        LDB    <$1A,X                   ; DDF2 e6881a
        CMPB   #$0B                     ; DDF5 c10b  첫 명중
        BEQ    loc_DDFE                 ; DDF7 2705
        CMPB   #$06                     ; DDF9 c106  내구력의 절반
        BEQ    loc_DDFE                 ; DDFB 2701
loc_DDFD
        RTS                             ; DDFD 39
loc_DDFE
        JMP    enemy_anim_step          ; DDFE 7ed2e8  스크립트 한 단계

* 유형 1D: 192 프레임 뒤에 나타나는 고정포. 내구력 6, 탄 종류 4. 관찰: 붉은 매가 그려진 벽판이 열려 포가 된다, 스테이지 1과 4의 기지 방.
gun_1d_main
        JSR    enemy_damage_snd1f       ; DE01 bdd085  피해와 죽음
        LDU    #gun_1d_states           ; DE04 cef65f
        JMP    [B,U]                    ; DE07 6ed5  상태 0 초기화, 1 등장, 2 발사, 3 반동

* 종류 1D, 상태 0.
gun_1d_init
        LDU    #gun_1d_sizes            ; DE09 cef667
        LDD    ,U++                     ; DE0C ecc1
        STA    <<$0D,X                  ; DE0E a70d  0: 닿아도 무해
        STB    <<$0F,X                  ; DE10 e70f  피격 판정 반폭 7
        LDD    ,U++                     ; DE12 ecc1
        STA    <$1A,X                   ; DE14 a7881a  내구력 6, 난이도 가산 없음
        JSR    eshoot_init              ; DE17 bdf0c4  B = 탄 종류 4
        CLR    <<-3,X                   ; DE1A 6f1d  방향 0
        INC    <<-$0E,X                 ; DE1C 6c12
        LDU    #gun_1d_appear_anims     ; DE1E ce6a21  168 프레임 동안 빈 벽, 그다음 8프레임짜리 그림 3장
        JMP    enemy_anim_start         ; DE21 7ed28b

* 유형 1D, 상태 1: 밖으로 나오면 피격 가능.
gun_1d_appear
        JSR    enemy_anim_step          ; DE24 bdd2e8
        LDA    <script_event            ; DE27 96a1
        BEQ    loc_DE33                 ; DE29 2708  아직 아님
        LDA    <<-$10,X                 ; DE2B a610
        ORA    #$40                     ; DE2D 8a40  맞을 수 있음
        STA    <<-$10,X                 ; DE2F a710
        INC    <<-$0E,X                 ; DE31 6c12
loc_DE33
        JMP    enemy_free_if_outside    ; DE33 7ecfc9

* 종류 1D, 상태 2.
gun_1d_shoot
        JSR    enemy_anim_step          ; DE36 bdd2e8
        JSR    target_nearest_player    ; DE39 bdd3ba  가장 가까운 플레이어가 표적
        JSR    eshoot_step              ; DE3C bdef36  지연이 끝나면 쏜다
        LDA    <script_event            ; DE3F 96a1
        BEQ    loc_DE4B                 ; DE41 2708  탄 없음
        LDU    #gun_1d_recoil_anims     ; DE43 ce6a3b  반동, 11 프레임, 이어서 대기 반복으로 간다
        JSR    enemy_anim_start         ; DE46 bdd28b
        INC    <<-$0E,X                 ; DE49 6c12
loc_DE4B
        JMP    enemy_free_if_outside    ; DE4B 7ecfc9

* 종류 1D, 상태 3.
gun_1d_recoil
        JSR    enemy_anim_step          ; DE4E bdd2e8
        LDA    <script_event            ; DE51 96a1
        BEQ    loc_DE57                 ; DE53 2702  끝나지 않음
        DEC    <<-$0E,X                 ; DE55 6a12  상태 2 로 복귀
loc_DE57
        JMP    enemy_free_if_outside    ; DE57 7ecfc9

* 유형 10: 벽의 주 표적(D07F: 죽으면 D18E 에서 전투가 끝난다). 내구력 8, 손상 세 단계. 관찰: 붉은 매가 그려진 작은 둥근 판, 그다음 빛나는 고리. 도중의 기지 방(스테이지 1과 4).
target_10_main
        JSR    enemy_damage_boss        ; DE5A bdd07f  피해와 죽음
        LDU    #target_10_states        ; DE5D cef66b
        LDA    <$1A,X                   ; DE60 a6881a  상태 처리기는 A로 내구력을 받는다
        JMP    [B,U]                    ; DE63 6ed5  상태 0 초기화, 1 등장, 2-4 손상 단계

* 유형 10, 상태 0. DE6E 는 유형 10 과 1E 의 공통 끝부분.
target_10_init
        LDU    #target_10_appear_anims  ; DE65 ce6a4d  168 + 24 프레임 뒤에 나타난다
        JSR    enemy_anim_start         ; DE68 bdd28b
        LDU    #target_10_sizes         ; DE6B cef675  크기 0 / 7, 나타나는 동안 내구력 $FF
loc_DE6E
        JSR    target_init_common       ; DE6E bddec6
        RTS                             ; DE71 39

* 종류 10, 상태 1.
target_10_appear
        JSR    enemy_anim_step          ; DE72 bdd2e8
        LDA    <script_event            ; DE75 96a1
        BEQ    loc_DE80                 ; DE77 2707  아직 나오지 않음
        LDA    #$08                     ; DE79 8608  실제 내구력: 8, 그전에 무엇을 맞았든 상관없다
        STA    <$1A,X                   ; DE7B a7881a
        INC    <<-$0E,X                 ; DE7E 6c12
loc_DE80
        RTS                             ; DE80 39

* 유형 10, 상태 2: 첫 명중까지 손상 없음. 입력: A = 내구력.
target_10_level1
        LDU    #target_10_level1_anims  ; DE81 ce6a6b  다음 단계의 그림
        CMPA   #$07                     ; DE84 8107  7 이하: 다음 단계
        BRA    loc_DE9A                 ; DE86 2012

* 종류 10, 상태 3.
target_10_level2
        LDU    #target_10_level2_anims  ; DE88 ce6a7b  마지막 단계의 더 빠른 그림
        CMPA   #$03                     ; DE8B 8103  3 이하: 다음 단계
        BRA    loc_DE9A                 ; DE8D 200b

* 유형 10, 상태 4: 64 프레임마다 소리.
target_10_level3
        JSR    enemy_anim_step          ; DE8F bdd2e8
        LDA    <frame_count             ; DE92 9618
        ANDA   #$3F                     ; DE94 843f
        BNE    loc_DEAF                 ; DE96 2617  아직 아님
        BRA    loc_DEAA                 ; DE98 2010
loc_DE9A
        BHI    loc_DEA1                 ; DE9A 2205  비교의 플래그: 더 크면 이 단계에 머문다
        INC    <<-$0E,X                 ; DE9C 6c12  더 작음: 다음 단계, U = 그 애니메이션
        JMP    enemy_anim_start         ; DE9E 7ed28b
loc_DEA1
        JSR    enemy_anim_step          ; DEA1 bdd2e8
        LDA    <frame_count             ; DEA4 9618
        ANDA   #$7F                     ; DEA6 847f  128 프레임마다 소리
        BNE    loc_DEAF                 ; DEA8 2605
loc_DEAA
        LDB    #$32                     ; DEAA c632  표적의 웅웅거리는 소리
        JMP    sound_request            ; DEAC 7e89a3
loc_DEAF
        RTS                             ; DEAF 39

* 유형 11: 주 표적, 내구력 16. 죽으면 $3B62 와 $3B2D 도 설정한다(D199). 관찰: 붉은 매가 그려진 큰 팔각 방패가 열려 노란 핵이 나온다, 스테이지 1과 4의 마지막 방.
target_11_main
        LDA    <<-$10,X                 ; DEB0 a610  명중 비트를 보관한다, 피해 루틴이 지우기 때문
        STA    <$1D,X                   ; DEB2 a7881d
        JSR    enemy_damage_boss        ; DEB5 bdd07f  피해와 죽음
        LDU    #target_11_states        ; DEB8 cef678
        JMP    [B,U]                    ; DEBB 6ed5  상태 0 초기화, 1 등장, 2 전투

* 종류 11, 상태 0.
target_11_init
        LDU    #target_11_appear_anims  ; DEBD ce6a8b  그림 9장으로 나타난다, 첫 장은 192 프레임
        JSR    enemy_anim_start         ; DEC0 bdd28b
        LDU    #target_11_sizes         ; DEC3 cef67e  크기 0 / 8, 나타나는 동안 내구력 $FF

* 입력: U -> 3바이트: 접촉 판정 반폭, 피격 판정 반폭, 내구력. 물체를 피격 가능하게 하고 다음 상태로.
target_init_common
        LDD    ,U++                     ; DEC6 ecc1
        STA    <<$0D,X                  ; DEC8 a70d  닿아도 해가 없다
        STB    <<$0F,X                  ; DECA e70f  피격 판정 반폭
        LDA    ,U+                      ; DECC a6c0
        STA    <$1A,X                   ; DECE a7881a
        LDA    <<-$10,X                 ; DED1 a610
        ORA    #$40                     ; DED3 8a40  맞을 수 있음
        STA    <<-$10,X                 ; DED5 a710
        INC    <<-$0E,X                 ; DED7 6c12
        RTS                             ; DED9 39

* 종류 11, 상태 1.
target_11_appear
        JSR    enemy_anim_step          ; DEDA bdd2e8
        LDA    <script_event            ; DEDD 96a1
        BEQ    loc_DEE8                 ; DEDF 2707  아직 나오지 않음
        LDA    #$10                     ; DEE1 8610  실제 내구력: 16
        STA    <$1A,X                   ; DEE3 a7881a
        INC    <<-$0E,X                 ; DEE6 6c12
loc_DEE8
        RTS                             ; DEE8 39

* 유형 11, 상태 2: 맞을 때마다 명중 그림, 64 프레임마다 소리.
target_11_fight
        LDA    <$1D,X                   ; DEE9 a6881d
        BITA   #$20                     ; DEEC 8520
        BEQ    loc_DF05                 ; DEEE 2715  이 프레임에 맞지 않음
        LDB    <$1A,X                   ; DEF0 e6881a
        CMPB   #$04                     ; DEF3 c104  4 미만 남음: 더 바뀌지 않는다
        BCS    loc_DF05                 ; DEF5 250e
        BEQ    loc_DEFF                 ; DEF7 2706  정확히 4
        LDU    #target_11_hit_anims     ; DEF9 ce6ab1  짧은 명중 애니메이션, 그다음 보통 반복
        JMP    enemy_anim_start         ; DEFC 7ed28b
loc_DEFF
        LDU    #target_11_weak_anims    ; DEFF ce6ac3  4 남음: 끝까지 이 반복을 계속한다
        JMP    enemy_anim_start         ; DF02 7ed28b
loc_DF05
        LDA    <frame_count             ; DF05 9618
        ANDA   #$3F                     ; DF07 843f  아직 아님
        BNE    loc_DF10                 ; DF09 2605
        LDB    #$33                     ; DF0B c633  표적의 웅웅거리는 소리
        JSR    sound_request            ; DF0D bd89a3
loc_DF10
        JMP    enemy_anim_step          ; DF10 7ed2e8

* 유형 27: 열리고, 아래로 3발을 연발하고, 닫히는 해치. 내구력 6 + 2 * 난이도, 열린 동안만. 관찰: 덧문 뒤에 둥근 포구 셋이 있는 상자, 스테이지 2에 둘, 스테이지 5에 하나.
* 필드: +$15 지연, +$17 다음 탄까지의 프레임, +$19 연발 안의 탄 번호, +$1A 내구력, +$1D 닫힌 동안의 실제 내구력(+$1A 에는 $FF).
burst_27_main
        JSR    enemy_damage_snd1f       ; DF13 bdd085  피해와 죽음
        LDU    #burst_27_states         ; DF16 cef681
        JMP    [B,U]                    ; DF19 6ed5  상태 0 초기화, 1 등장, 2 열기, 3 연발, 4 멈춤 그림, 5 닫기

* 유형 27, 상태 0. 유형 28 은 자기 표를 가지고 DF26 으로 들어온다.
burst_27_init
        LDU    #burst_27_anims          ; DF1B ce6ad7  모든 상태에 스크립트 하나, 각 부분은 표식으로 끝난다
        JSR    enemy_anim_start         ; DF1E bdd28b
        BSR    stage5_skip_wait         ; DF21 8d19  스테이지 인덱스 5에서는 첫 대기가 없다
        LDU    #burst_27_sizes          ; DF23 cef68d
burst_init_sizes
        LDD    ,U++                     ; DF26 ecc1
        STA    <<$0D,X                  ; DF28 a70d  0: 닿아도 무해
        STB    <<$0F,X                  ; DF2A e70f  피격 판정 반폭
        LDA    ,U+                      ; DF2C a6c0
        ADDA   dip_difficulty_x2        ; DF2E bb3fc8  DSW2 의 2 * 난이도
        STA    <$1D,X                   ; DF31 a7881d  실제 내구력
        LDA    #$FF                     ; DF34 86ff  닫힘: 사실상 안전
        STA    <$1A,X                   ; DF36 a7881a
        INC    <<-$0E,X                 ; DF39 6c12
        RTS                             ; DF3B 39

* 스테이지 인덱스 5에서만: 애니메이션의 첫 그림이 1프레임만 간다. 유형 27 과 25 가 호출한다(E0B8).
stage5_skip_wait
        LDA    <stage                   ; DF3C 96c6
        CMPA   #$05                     ; DF3E 8105
        BEQ    loc_DF43                 ; DF40 2701  스테이지 인덱스 5
        RTS                             ; DF42 39
loc_DF43
        LDA    #$01                     ; DF43 8601
        STA    <<-4,X                   ; DF45 a71c  부분 1의 애니메이션 타이머
        RTS                             ; DF47 39

* 종류 27, 상태 1.
burst_27_appear
        JSR    enemy_anim_step          ; DF48 bdd2e8
        LDA    <script_event            ; DF4B 96a1
        BEQ    loc_DF5D                 ; DF4D 270e  아직 아님
        LDA    <<-$10,X                 ; DF4F a610
        ORA    #$40                     ; DF51 8a40  맞을 수 있음
        STA    <<-$10,X                 ; DF53 a710
        JSR    burst_restart            ; DF55 bde021  첫 탄, 2프레임 남음
        CLR    <$15,X                   ; DF58 6f8815  바로 연다
        INC    <<-$0E,X                 ; DF5B 6c12
loc_DF5D
        RTS                             ; DF5D 39

* 유형 27 과 28, 상태 2: 지연 뒤에 연다.
burst_open
        LDA    <$15,X                   ; DF5E a68815
        BEQ    loc_DF69                 ; DF61 2706  남은 지연 없음
        DEC    <$15,X                   ; DF63 6a8815
        BEQ    loc_DF69                 ; DF66 2701  지금 0이 된다
        RTS                             ; DF68 39
loc_DF69
        JSR    enemy_anim_step          ; DF69 bdd2e8
        LDA    <script_event            ; DF6C 96a1
        BEQ    loc_DF78                 ; DF6E 2708  아직 열리는 중
        LDA    <$1D,X                   ; DF70 a6881d  열림: 실제 내구력이 적용된다
        STA    <$1A,X                   ; DF73 a7881a
        INC    <<-$0E,X                 ; DF76 6c12
loc_DF78
        RTS                             ; DF78 39

* 유형 27, 상태 3: 연발을 쏜다. DF7B 는 유형 28 과 함께 쓴다.
burst_27_fire
        BSR    burst_3_step             ; DF79 8d13
burst_end_check
        LDA    <script_event            ; DF7B 96a1
        BNE    loc_DF80                 ; DF7D 2601  연발이 끝나지 않음
        RTS                             ; DF7F 39
loc_DF80
        LDU    #burst_open_times        ; DF80 cef693  열려 있는 시간, 랭크별
        LDB    diff_level               ; DF83 f63fc0  랭크 0-15
        LDA    B,U                      ; DF86 a6c5
        STA    <$15,X                   ; DF88 a78815  +$15 = 지연
        INC    <<-$0E,X                 ; DF8B 6c12
        RTS                             ; DF8D 39

* 3발 연발의 매개변수를 설정하고 한 프레임을 실행한다(burst_step 으로 이어짐).
burst_3_step
        LDU    #burst_shot_record       ; DF8E cef690  탄 기록: 유형 0, 상태 바이트 $C1, 플래그 0
        STU    burst_shot_ptr           ; DF91 ff3b53
        LDU    #burst_27_offsets        ; DF94 cef6b3  시작 오프셋
        STU    burst_offset_ptr         ; DF97 ff3b55
        LDU    #burst_27_dirs           ; DF9A cef6b9  방향 9, 8, 7: 아래로 퍼지는 부채꼴
        STU    burst_dir_ptr            ; DF9D ff3b57
        LDA    #$03                     ; DFA0 8603  탄 3 개
        STA    burst_count              ; DFA2 b73b28

* 매개변수 $3B28, $3B53, $3B55, $3B57 로 연발의 한 프레임을 처리. 출력: 마지막 탄이 나갔거나 빈 탄 기록이 없으면 $10A1 = 1.
burst_step
        CLR    <script_event            ; DFA5 0fa1
        DEC    <$17,X                   ; DFA7 6a8817  다음 탄까지의 프레임
        BEQ    loc_DFAD                 ; DFAA 2701
        RTS                             ; DFAC 39
loc_DFAD
        STA    <saved_a                 ; DFAD 97e7
        LDA    #$0B                     ; DFAF 860b
        STA    IO_BANKSWITCH            ; DFB1 b77000
        LDA    <saved_a                 ; DFB4 96e7
        JSR    eshot_find_free          ; DFB6 bdf0ca  Y = $1540 에 있는 적 탄의 빈 기록
        BCS    loc_E01C                 ; DFB9 2561  빈 기록 없음: 연발은 여기서 끝난다
        LDU    burst_shot_ptr           ; DFBB fe3b53
        LDA    ,U                       ; DFBE a6c4
        STA    <<-$0F,Y                 ; DFC0 a731  탄 유형
        CLR    <<-$0E,Y                 ; DFC2 6f32  상태 0
        LDA    <<1,U                    ; DFC4 a641
        STA    <<-$10,Y                 ; DFC6 a730  상태 바이트 $C1: 활동 중, 맞힐 수 있음
        LDA    <<2,U                    ; DFC8 a642
        STA    <<-2,Y                   ; DFCA a73e  효과 없음, E00B 에서 덮어쓴다: 플래그라면 -2가 아니라 +2여야 한다(어차피 값은 0)
        LDA    #$01                     ; DFCC 8601
        STA    <<5,Y                    ; DFCE a725  한 부분
        PSHS   Y,X                      ; DFD0 3430
        LEAX   ,Y                       ; DFD2 30a4
        LDU    #eshot5_script           ; DFD4 ce71d4  탄 그림
        JSR    script_set               ; DFD7 bdbe31  애니메이션 시작(뱅크 A)
        PULS   X,Y                      ; DFDA 3530
        LDU    burst_offset_ptr         ; DFDC fe3b55  이 탄의 시작 오프셋
        LDB    <$19,X                   ; DFDF e68819  탄 번호
        LSLB                            ; DFE2 58
        LEAU   B,U                      ; DFE3 33c5
        LDA    <<-$0C,X                 ; DFE5 a614
        ADDA   ,U                       ; DFE7 abc4  x + 오프셋
        STA    <<-$0C,Y                 ; DFE9 a734
        LDA    <<-$0A,X                 ; DFEB a616
        ADDA   <<1,U                    ; DFED ab41  y + 오프셋
        STA    <<-$0A,Y                 ; DFEF a736
        LDU    burst_dir_ptr            ; DFF1 fe3b57  이 탄의 방향
        LDB    <$19,X                   ; DFF4 e68819
        LDB    B,U                      ; DFF7 e6c5
        STA    <saved_a                 ; DFF9 97e7
        LDA    #$0B                     ; DFFB 860b
        STA    IO_BANKSWITCH            ; DFFD b77000
        LDA    <saved_a                 ; E000 96e7  다시 뱅크 B (BE31 이 뱅크 A를 골랐다)
        LDU    #speeds_2_5px            ; E002 ce7e55  빠른 속도, 방향당 4바이트
        LSLB                            ; E005 58
        LSLB                            ; E006 58
        LEAU   B,U                      ; E007 33c5
        LDD    ,U                       ; E009 ecc4
        STD    <<-2,Y                   ; E00B ed3e  x 속도
        LDD    <<2,U                    ; E00D ec42
        STD    ,Y                       ; E00F eda4  y 속도
        INC    <$19,X                   ; E011 6c8819  다음 탄
        LDA    <$19,X                   ; E014 a68819
        CMPA   burst_count              ; E017 b13b28  연발의 탄을 다 쏘았는가?
        BCS    burst_next_shot          ; E01A 2506  아니오: 2프레임 뒤에 다음 탄
loc_E01C
        INC    <script_event            ; E01C 0ca1  끝을 알린다
        JSR    eshoot_sound_0c          ; E01E bdf0fe  발사음, 연발마다 한 번. 그다음 E021 이 연발 카운터를 초기화한다
