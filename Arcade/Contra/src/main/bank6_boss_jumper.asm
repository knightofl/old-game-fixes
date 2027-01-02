* bank6_boss_jumper - 시작 주소 $6684, 뱅크 6
* 스테이지 6의 큰 적 가운데 뛰며 던지는 변형.

* boss_obj (X = $1D50)의 큰 적, $A3B0 이 매 프레임 호출한다. $BC1A 가 스테이지 6의 세 곳에서 만든다.
* 관찰: 변형 1(거리 $1A0, 눈밭) = 화면 위쪽의 둥근 비행 발사대: 양옆 문에서 제트팩을 멘 병사(보병 $16, $17)가 나오고, 바닥에서 빛나는 공을 떨어뜨린다.
* 변형 0(거리 $800)과 2($CA0), 금속 발판 위 = 빨간 헬멧을 쓴 거대한 장갑 병사, 점프하며 가시 달린 강철 공을 던진다. 변형 2는 한꺼번에 세 개를 던지기도 하고 공중에서도 던진다.
* 기록: -$0F 상태(0 준비, 1 걸어 들어옴, 2 싸움), -$0E 동작(동작 표의 인덱스, -1 파괴됨, -2 폭발 중), -$0D 동작의 단계,
* +$1A 다음 던지기까지의 프레임, +$2F 남은 내구력, +$39 변형, +$4E 걸어 다니는 중심 y, +$4F 시간(256 프레임 단위), +$54-+$57 피격 상자
* (b0:7805 가 읽음: y 오프셋, y 크기, x 오프셋, x 크기). 그림은 2 x 2 부분이다: 부분 k는 X+$18*k. 부분의 +4 = 한 프레임 전의 y, +2 = 화면 가장자리를 지난 횟수.
boss_update
        LDX    #boss_mid                ; 6684 8e1d50
        LDA    <<-$10,X                 ; 6687 a610  보스 없음
        BEQ    b6_loc_66C0              ; 6689 2735
        JSR    boss_flash               ; 668B bd6ce2  색, 거의 파괴되면 번쩍임
        BSR    boss_save_y              ; 668E 8d37  위치를 기억
        LDA    <$39,X                   ; 6690 a68839  변형
        LSLA                            ; 6693 48
        LDU    #boss_variant_table      ; 6694 ce66c1
        JSR    [A,U]                    ; 6697 add6
        BSR    boss_edge_check          ; 6699 8d42  화면 가장자리를 지난 부분들
        LDX    #boss_mid                ; 669B 8e1d50
        LDA    <<2,X                    ; 669E a602  가장자리를 두 번 지남 = 반대쪽으로 나갔음
        CMPA   #$02                     ; 66A0 8102
        BCS    b6_loc_66C0              ; 66A2 251c
        LDA    <<-$0C,X                 ; 66A4 a614
        CMPA   #$08                     ; 66A6 8108  아직 오른쪽 가장자리에 너무 가까움
        BCS    b6_loc_66C0              ; 66A8 2516

* 보스를 없앤다.
boss_remove
        CLRB                            ; 66AA 5f
        STB    <<-$0F,X                 ; 66AB e711  상태와 동작 0
        STB    <<-$0E,X                 ; 66AD e712
        STB    <<2,X                    ; 66AF e702  부분들의 가장자리 카운터
        STB    <$1A,X                   ; 66B1 e7881a
        STB    <$32,X                   ; 66B4 e78832
        STB    <$4A,X                   ; 66B7 e7884a
        STB    <$62,X                   ; 66BA e78862
        JMP    boss_set_status          ; 66BD 7e6755  부분들의 상태 = 0 (B)
b6_loc_66C0
        RTS                             ; 66C0 39

* 변형(+$39)별 루틴: 0과 2는 점프형, 1은 투하형.
boss_variant_table
        FDB    jumper_update            ; 66C1
        FDB    dropper_update           ; 66C3
        FDB    jumper_update            ; 66C5

* boss_edge_check 를 위해 네 부분의 y를 보관한다.
boss_save_y
        LDA    <<-$0C,X                 ; 66C7 a614  부분 1
        STA    <<4,X                    ; 66C9 a704
        LDA    <<$0C,X                  ; 66CB a60c  부분 2
        STA    <$1C,X                   ; 66CD a7881c
        LDA    <$24,X                   ; 66D0 a68824  부분 3
        STA    <$34,X                   ; 66D3 a78834
        LDA    <$3C,X                   ; 66D6 a6883c  부분 4
        STA    <$4C,X                   ; 66D9 a7884c
        RTS                             ; 66DC 39

* 부분의 y가 처음 $F0-$FF 에 들어오면 보이게 하고(오른쪽 가장자리로 들어옴), 두 번째에는 숨긴다(왼쪽 가장자리).
boss_edge_check
        LDB    #$04                     ; 66DD c604  네 부분
b6_loc_66DF
        LDA    <<4,X                    ; 66DF a604  한 프레임 전의 y
        CMPA   #$F0                     ; 66E1 81f0
        BCC    b6_loc_66F7              ; 66E3 2412  이미 거기 있었음
        LDA    <<-$0C,X                 ; 66E5 a614
        CMPA   #$F0                     ; 66E7 81f0
        BCS    b6_loc_66F7              ; 66E9 250c  지금은 거기 없음
        INC    <<2,X                    ; 66EB 6c02  지난 횟수를 센다
        LDA    <<2,X                    ; 66ED a602
        CMPA   #$01                     ; 66EF 8101
        BEQ    b6_loc_66FE              ; 66F1 270b
        CMPA   #$02                     ; 66F3 8102
        BEQ    b6_loc_6706              ; 66F5 270f
b6_loc_66F7
        LEAX   <$18,X                   ; 66F7 308818  다음 부분
        DECB                            ; 66FA 5a
        BNE    b6_loc_66DF              ; 66FB 26e2
        RTS                             ; 66FD 39
b6_loc_66FE
        LDA    <<-$10,X                 ; 66FE a610  첫 번째 지남: 보임
        ORA    #$80                     ; 6700 8a80
        STA    <<-$10,X                 ; 6702 a710
        BRA    b6_loc_66F7              ; 6704 20f1
b6_loc_6706
        LDA    #$01                     ; 6706 8601  두 번째 지남: 더 그리지 않음
        STA    <<-$10,X                 ; 6708 a710
        BRA    b6_loc_66F7              ; 670A 20eb

* 상태별 변형 0과 2.
jumper_update
        LDA    <<-$0F,X                 ; 670C a611  상태
        LSLA                            ; 670E 48
        LDU    #jumper_state_table      ; 670F ce6714
        JMP    [A,U]                    ; 6712 6ed6
jumper_state_table
        FDB    boss_setup               ; 6714
        FDB    boss_walk_in             ; 6716
        FDB    jumper_fight             ; 6718

* 상태 0: 보스를 오른쪽 가장자리 밖에 준비하고 걸어 들어오게 한다. 두 변형 모두 쓴다.
boss_setup
        LDA    <rank                    ; 671A 9690  나타날 때의 게임 레벨
        STA    <$37,X                   ; 671C a78837
        LDB    #$01                     ; 671F c601  상태 1: 사용 중, 아직 보이지 않음
        BSR    boss_set_status          ; 6721 8d32
        LDA    #$1C                     ; 6723 861c  내구력 28 + 난이도 스위치에 따라 0, 2, 4 또는 6
        ADDA   <difficulty              ; 6725 9b4c
        STA    <$2F,X                   ; 6727 a7882f
        LDD    #$0A15                   ; 672A cc0a15  피격 상자: y - $0A ... + $15
        STD    <$54,X                   ; 672D ed8854
        LDD    #$1C39                   ; 6730 cc1c39  x - $1C ... + $39
        STD    <$56,X                   ; 6733 ed8856
        LDD    #$E870                   ; 6736 cce870  시작: y = $E8, x = $70 (땅)
        STA    <<-$0C,X                 ; 6739 a714
        STB    <<-$0A,X                 ; 673B e716
        STB    <<7,X                    ; 673D e707
        JSR    boss_place_parts         ; 673F bd68a2  다른 부분들을 배치
        INC    <<-$0F,X                 ; 6742 6c11  상태 1
        CLR    <<-$0D,X                 ; 6744 6f13

* 왼쪽으로 걷기 시작한다. 입력: X = 보스.
jumper_walk_start
        LDD    #$00C0                   ; 6746 cc00c0  왼쪽으로 프레임당 0.75 픽셀
        STD    <<-2,X                   ; 6749 ed1e
        LDD    #$0000                   ; 674B cc0000  x 속도 0
        STD    ,X                       ; 674E ed84
        LDU    #boss_anim_walk          ; 6750 ce67bb
        BRA    anim4_start              ; 6753 200b

* 네 부분의 상태 바이트에 B를 쓴다.
boss_set_status
        STB    <<-$10,X                 ; 6755 e710
        STB    <<8,X                    ; 6757 e708
        STB    <$20,X                   ; 6759 e78820
        STB    <$38,X                   ; 675C e78838
        RTS                             ; 675F 39

* 네 부분짜리 애니메이션을 시작한다. 입력: X = 물체, U = 데이터: 속성, 색, 그다음 5바이트 항목(부분 1-4의 코드, 프레임 수).
* 프레임 수의 비트 7: 마지막 항목. 다음 항목의 포인터가 뒤따른다.
anim4_start
        LEAU   <<2,U                    ; 6760 3342  첫 항목
        STU    <<-6,X                   ; 6762 ef1a
        LDD    <<-2,U                   ; 6764 ec5e  속성과 색
        STA    <<3,X                    ; 6766 a703  모든 부분의 속성
        STA    <$1B,X                   ; 6768 a7881b
        STA    <$33,X                   ; 676B a78833
        STA    <$4B,X                   ; 676E a7884b
        BSR    boss_set_color           ; 6771 8d16  모든 부분의 색(B)
        LDD    ,U++                     ; 6773 ecc1  부분 1과 2의 코드
        STA    <<-8,X                   ; 6775 a718
        STB    <$10,X                   ; 6777 e78810
        LDD    ,U++                     ; 677A ecc1  부분 3과 4의 코드
        STA    <$28,X                   ; 677C a78828
        STB    <$40,X                   ; 677F e78840
        LDB    ,U                       ; 6782 e6c4
        ANDB   #$7F                     ; 6784 c47f  끝 표시를 뺀 값
        STB    <<-4,X                   ; 6786 e71c  프레임 수
        RTS                             ; 6788 39

* 네 부분의 색 바이트에 B를 쓴다.
boss_set_color
        STB    <<-7,X                   ; 6789 e719
        STB    <$11,X                   ; 678B e78811
        STB    <$29,X                   ; 678E e78829
        STB    <$41,X                   ; 6791 e78841
        RTS                             ; 6794 39

* 네 부분짜리 애니메이션의 다음 프레임. 입력: X = 물체, -6 = 항목, -4 = 남은 프레임.
anim4_update
        DEC    <<-4,X                   ; 6795 6a1c
        BNE    b6_loc_67BA              ; 6797 2621  이 그림 유지
        LDU    <<-6,X                   ; 6799 ee1a  다음 항목
        LEAU   <<5,U                    ; 679B 3345
        LDA    <<-1,U                   ; 679D a65f  이전 항목의 프레임 수, b7 = 마지막
        BPL    b6_loc_67A3              ; 679F 2a02
        LDU    ,U                       ; 67A1 eec4  포인터를 따라간다
b6_loc_67A3
        STU    <<-6,X                   ; 67A3 ef1a
        LDD    ,U                       ; 67A5 ecc4  부분 1과 2의 코드
        STA    <<-8,X                   ; 67A7 a718
        STB    <$10,X                   ; 67A9 e78810
        LDD    <<2,U                    ; 67AC ec42  부분 3과 4의 코드
        STA    <$28,X                   ; 67AE a78828
        STB    <$40,X                   ; 67B1 e78840
        LDB    <<4,U                    ; 67B4 e644  프레임 수
        ANDB   #$7F                     ; 67B6 c47f
        STB    <<-4,X                   ; 67B8 e71c
b6_loc_67BA
        RTS                             ; 67BA 39

* 네 부분짜리 애니메이션. 머리: 속성, 색. 항목: 부분 1-4의 코드, 프레임 수(b7 = 마지막, 그다음 항목의 포인터).
* 프레임 수가 $FF 인 항목에는 포인터가 없다: 127 프레임이 지나기 전에 동작이 끝난다.
* 걷기, 그림 4개, 반복.
boss_anim_walk
        FCB    $48,$02                  ; 67BB
boss_anim_walk_loop
        FCB    $20,$24,$28,$2C,$0C      ; 67BD
        FCB    $34,$38,$3C,$58,$0C      ; 67C2
        FCB    $5C,$60,$64,$68,$0C      ; 67C7
        FCB    $34,$38,$3C,$58,$8C      ; 67CC
        FDB    boss_anim_walk_loop      ; 67D1

* 땅에서 던지기.
boss_anim_throw
        FCB    $48,$02                  ; 67D3
        FCB    $5C,$60,$64,$68,$06      ; 67D5
        FCB    $6C,$70,$74,$78,$0C      ; 67DA
        FCB    $7C,$80,$84,$88,$06      ; 67DF
        FCB    $8C,$90,$94,$98,$FF      ; 67E4

* 공중.
boss_anim_air
        FCB    $48,$02                  ; 67E9
        FCB    $AC,$B0,$74,$78,$FF      ; 67EB

* 점프 앞뒤의 웅크리기.
boss_anim_crouch
        FCB    $48,$02                  ; 67F0
        FCB    $9C,$A0,$A4,$A8,$FF      ; 67F2

* 폭발: 부분 1-3이 폭발을 하나씩 보여 준다. 부분 4의 코드는 $30 이며 boss_explode_start 가 끈다. 관찰: L자 모양의 폭발 세 개(왼쪽 아래, 오른쪽 아래, 왼쪽 위).
boss_anim_explode
        FCB    $88,$00                  ; 67F7
        FCB    $F0,$F0,$F0,$30,$08      ; 67F9
        FCB    $F4,$F4,$F4,$30,$08      ; 67FE
        FCB    $F8,$F8,$F8,$30,$08      ; 6803
        FCB    $FC,$FC,$FC,$30,$FF      ; 6808

* 공중에서 던지기.
boss_anim_air_throw
        FCB    $48,$02                  ; 680D
        FCB    $6C,$70,$74,$78,$08      ; 680F
        FCB    $7C,$80,$84,$88,$0F      ; 6814
        FCB    $8C,$90,$94,$98,$FF      ; 6819

* 한 부분짜리 애니메이션, 항목: 코드, 프레임 수(b7 = 마지막, 그다음 포인터). 머리(속성, 색)가 있으며 보병 $16 과 $17 의 anim1_explosion 이 시작한다.
launch_anim_explode
        FCB    $88,$B1                  ; 681E
        FCB    $1C,$05                  ; 6820
        FCB    $20,$05                  ; 6822
        FCB    $24,$05                  ; 6824
        FCB    $0C,$05                  ; 6826
        FCB    $10,$04                  ; 6828
        FCB    $14,$03                  ; 682A
        FCB    $18,$FF                  ; 682C

* 맨 왼쪽에서 떠오르는 던진 공(도는 원반). 머리 없음, anim1_set 이 시작한다.
disc_anim_up
        FCB    $12,$02                  ; 682E
        FCB    $13,$82                  ; 6830
        FDB    disc_anim_up             ; 6832

* 던진 직후 내려가는 공(관찰: 가시 달린 공).
disc_anim_down
        FCB    $B4,$02                  ; 6834
        FCB    $B5,$82                  ; 6836
        FDB    disc_anim_down           ; 6838

* 땅을 따라 감(관찰: 도는 납작한 원반).
disc_anim_level
        FCB    $B6,$02                  ; 683A
        FCB    $B7,$82                  ; 683C
        FDB    disc_anim_level          ; 683E

* 투하형(변형 1), 네 부분, 반복.
dropper_anim
        FCB    $48,$02                  ; 6840
dropper_anim_loop
        FCB    $E0,$E4,$B8,$CC,$0C      ; 6842
        FCB    $E8,$EC,$B8,$CC,$8C      ; 6847
        FDB    dropper_anim_loop        ; 684C

* 한 부분짜리 애니메이션의 항목 하나를 보여 준다. 입력: X = 물체, U = 항목(코드, 프레임 수).
anim1_set
        STU    <<-6,X                   ; 684E ef1a
        LDD    ,U                       ; 6850 ecc4
        STA    <<-8,X                   ; 6852 a718  스프라이트 코드
        ANDB   #$7F                     ; 6854 c47f  b7 = 마지막 항목
        STB    <<-4,X                   ; 6856 e71c
b6_loc_6858
        RTS                             ; 6858 39

* 한 부분짜리 애니메이션의 다음 프레임. 입력: X = 물체.
anim1_update
        DEC    <<-4,X                   ; 6859 6a1c
        BNE    b6_loc_6858              ; 685B 26fb  이 그림 유지
        LDU    <<-6,X                   ; 685D ee1a
        LEAU   <<2,U                    ; 685F 3342
        LDA    <<-1,U                   ; 6861 a65f  이전 항목의 프레임 수, b7 = 마지막
        BPL    anim1_set                ; 6863 2ae9
        LDU    ,U                       ; 6865 eec4  포인터를 따라간다
        BRA    anim1_set                ; 6867 20e5

* 상태 1: 오른쪽 가장자리에서 y = $2E 까지 걸어 들어온 뒤 싸움이 시작된다.
boss_walk_in
        JSR    anim4_update             ; 6869 bd6795
        BSR    obj_add_speed            ; 686C 8d5d
        BSR    boss_place_parts         ; 686E 8d32  다른 부분들, 스크롤
        LDA    <<2,X                    ; 6870 a602  부분 1이 오른쪽 가장자리로 들어왔나?
        CMPA   #$01                     ; 6872 8101
        BNE    b6_loc_6890              ; 6874 261a
        LDA    <<-$0C,X                 ; 6876 a614
        ADDA   #$12                     ; 6878 8b12
        CMPA   #$40                     ; 687A 8140  y가 아직 $2E 미만
        BCS    b6_loc_6890              ; 687C 2512
        LDD    #$0000                   ; 687E cc0000  동작 0, 단계 0
        STD    <<-$0E,X                 ; 6881 ed12
        STA    <$4F,X                   ; 6883 a7884f  시간 = 0
        LDD    #$C040                   ; 6886 ccc040  맞을 수 있음, y = $40 을 중심으로 걸어 다님
        STA    <<-$10,X                 ; 6889 a710
        STB    <$4E,X                   ; 688B e7884e
        INC    <<-$0F,X                 ; 688E 6c11  상태 2
b6_loc_6890
        RTS                             ; 6890 39

* 상태 2: 시간을 세고, 동작을 실행하고, 부분들을 배치한다.
jumper_fight
        LDA    <frame_count             ; 6891 9618
        ANDA   #$FF                     ; 6893 84ff  256 프레임에 한 번
        BNE    b6_loc_689A              ; 6895 2603
        INC    <$4F,X                   ; 6897 6c884f  시간 + 1
b6_loc_689A
        LDU    #jumper_action_table     ; 689A ce68dc
        LDA    <<-$0E,X                 ; 689D a612  동작, -2부터 5까지
        LSLA                            ; 689F 48
        JSR    [A,U]                    ; 68A0 add6

* 보스를 화면과 함께 옮기고 부분 2-4를 부분 1 둘레에 놓는다(오른쪽 그리고/또는 위로 32 픽셀).
boss_place_parts
        LDA    <scroll_dy               ; 68A2 96b9  화면의 y 이동량
        NEGA                            ; 68A4 40
        ADDA   <<-$0C,X                 ; 68A5 ab14
        STA    <<-$0C,X                 ; 68A7 a714
        LDA    <scroll_dy               ; 68A9 96b9  걸어 다니는 중심점도 옮겨짐
        NEGA                            ; 68AB 40
        ADDA   <$4E,X                   ; 68AC ab884e
        STA    <$4E,X                   ; 68AF a7884e
        LDB    <<-$0C,X                 ; 68B2 e614
        STB    <$24,X                   ; 68B4 e78824  부분 3: 같은 y
        SUBB   #$20                     ; 68B7 c020  부분 2와 4: 오른쪽으로 32 픽셀
        STB    <<$0C,X                  ; 68B9 e70c
        STB    <$3C,X                   ; 68BB e7883c
        LDA    <<-$0A,X                 ; 68BE a616
        STA    <<$0E,X                  ; 68C0 a70e  부분 2: 같은 x
        SUBA   #$20                     ; 68C2 8020  부분 3과 4: 32 픽셀 더 높음
        STA    <$26,X                   ; 68C4 a78826
        STA    <$3E,X                   ; 68C7 a7883e
        RTS                             ; 68CA 39

* 속도를 위치에 더한다. 입력: X = 물체.
obj_add_speed
        LDD    <<-$0C,X                 ; 68CB ec14
        ADDD   <<-2,X                   ; 68CD e31e  y
        STD    <<-$0C,X                 ; 68CF ed14
        LDD    <<-$0A,X                 ; 68D1 ec16
        ADDD   ,X                       ; 68D3 e384  x
        STD    <<-$0A,X                 ; 68D5 ed16
        RTS                             ; 68D7 39

* 점프형의 동작. -2 폭발, -1 방금 파괴됨, 0 걷기, 1 제자리에서 위로 점프, 2 뒤로 점프(오른쪽, 선택되는 일 없음), 3 앞으로 점프(왼쪽),
* 4 원반을 던짐, 5 공 세 개를 한꺼번에 던짐. 항목 -2와 -1은 레이블 jumper_action_table 앞에 있다.
        FDB    boss_explode             ; 68D8
        FDB    boss_explode_start       ; 68DA
jumper_action_table
        FDB    jumper_walk              ; 68DC
        FDB    jumper_jump              ; 68DE
        FDB    jumper_jump              ; 68E0
        FDB    jumper_jump              ; 68E2
        FDB    jumper_throw             ; 68E4
        FDB    jumper_throw             ; 68E6

* 동작 4와 5: 던지기, 단계별.
jumper_throw
        LDU    #jumper_throw_steps      ; 68E8 ce68f0
        LDA    <<-$0D,X                 ; 68EB a613
        LSLA                            ; 68ED 48
        JMP    [A,U]                    ; 68EE 6ed6
jumper_throw_steps
        FDB    jumper_throw_begin       ; 68F0
        FDB    jumper_throw_wait        ; 68F2
        FDB    jumper_throw_release     ; 68F4

* 단계 0: 몇 번 던질지.
jumper_throw_begin
        LDA    #$10                     ; 68F6 8610  16 프레임 쉼
        STA    <<5,X                    ; 68F8 a705
        LDA    #$02                     ; 68FA 8602  두 번 던짐
        LDB    <$2F,X                   ; 68FC e6882f
        CMPB   #$14                     ; 68FF c114  남은 내구력이 20 보다 큰가?
        BHI    b6_loc_6905              ; 6901 2202
        LDA    #$03                     ; 6903 8603  손상되었으면 세 번
b6_loc_6905
        LDB    <<-$0E,X                 ; 6905 e612
        CMPB   #$05                     ; 6907 c105  동작 5
        BNE    b6_loc_690D              ; 6909 2602
        LDA    #$03                     ; 690B 8603  항상 세 번
b6_loc_690D
        STA    <<6,X                    ; 690D a706
        INC    <<-$0D,X                 ; 690F 6c13
        RTS                             ; 6911 39

* 단계 1: 쉼, 그다음 팔 동작.
jumper_throw_wait
        DEC    <<5,X                    ; 6912 6a05
        BNE    b6_loc_6922              ; 6914 260c
        INC    <<-$0D,X                 ; 6916 6c13  단계 2
        LDA    #$20                     ; 6918 8620  공이 손을 떠날 때까지 32 프레임
        STA    <<5,X                    ; 691A a705
        LDU    #boss_anim_throw         ; 691C ce67d3
        JSR    anim4_start              ; 691F bd6760
b6_loc_6922
        RTS                             ; 6922 39

* 단계 2: 타이머가 다하면 던진다. 한 번 더 던지거나 걷기로 돌아간다.
jumper_throw_release
        JSR    anim4_update             ; 6923 bd6795
        DEC    <<5,X                    ; 6926 6a05
        BNE    b6_loc_6922              ; 6928 26f8
        BSR    boss_throw               ; 692A 8d11  새 물체
        DEC    <<6,X                    ; 692C 6a06  남은 던지기 횟수
        BNE    b6_loc_6936              ; 692E 2606
        LDD    #$0000                   ; 6930 cc0000  끝: 동작 0, 단계 0
        STD    <<-$0E,X                 ; 6933 ed12
        RTS                             ; 6935 39
b6_loc_6936
        DEC    <<-$0D,X                 ; 6936 6a13  단계 1로 돌아감 ...
        LDA    #$01                     ; 6938 8601  ... 거의 쉬지 않고
        STA    <<5,X                    ; 693A a705
        RTS                             ; 693C 39

* 보스가 던지는 공을 적탄 목록(X = $1540, 12 개 중 앞 8개)에 만든다. 입력: X = 보스.
* 유형 9 = 원반이 되는 가시 공. 유형 $0A = 동작이 5일 때 셋 중 하나. 출력: C = 1이면 U = 물체, 빈 슬롯이 없으면 C = 0.
boss_throw
        LDU    #enemy_shots             ; 693D ce1540
        LDA    #$08                     ; 6940 8608  슬롯 8개
b6_loc_6942
        LDB    <<-$10,U                 ; 6942 e650
        BNE    b6_loc_6985              ; 6944 263f  사용 중
        LDY    #$0900                   ; 6946 108e0900  유형 9, 상태 0
        LDB    <<-$0E,X                 ; 694A e612
        CMPB   #$05                     ; 694C c105  동작 5인가?
        BNE    b6_loc_6959              ; 694E 2609
        LDA    <<6,X                    ; 6950 a606
        DECA                            ; 6952 4a  던지기 번호, 2-0: 속도를 고름
        STA    <<-$0D,U                 ; 6953 a753
        LDY    #$0A00                   ; 6955 108e0a00  유형 $0A
b6_loc_6959
        STY    <<-$0F,U                 ; 6959 10af51
        LDA    <<-$0C,X                 ; 695C a614
        ADDA   #$18                     ; 695E 8b18  손: 왼쪽으로 24 픽셀
        STA    <<-$0C,U                 ; 6960 a754
        LDA    <<-$0A,X                 ; 6962 a616
        ADDA   #$F8                     ; 6964 8bf8  위로 8 픽셀
        STA    <<-$0A,U                 ; 6966 a756
        LDA    #$C0                     ; 6968 86c0  활성, 맞을 수 있음
        STA    <<-$10,U                 ; 696A a750
        LDD    #$4002                   ; 696C cc4002  속성 $40, 색 2
        STA    <<3,U                    ; 696F a743
        STB    <<-7,U                   ; 6971 e759
        LDA    #$04                     ; 6973 8604  크기
        STA    <<4,U                    ; 6975 a744
        PSHS   U,X                      ; 6977 3450  anim1_set 은 물체를 X로 받음
        TFR    U,X                      ; 6979 1f31
        LDU    #disc_anim_down          ; 697B ce6834
        JSR    anim1_set                ; 697E bd684e
        PULS   X,U                      ; 6981 3550
        COMA                            ; 6983 43  C = 1: 만듦
        RTS                             ; 6984 39
b6_loc_6985
        LEAU   <$18,U                   ; 6985 33c818  다음 슬롯
        DECA                            ; 6988 4a
        BNE    b6_loc_6942              ; 6989 26b7
        CLRA                            ; 698B 4f  C = 0: 모두 사용 중. 관찰되지 않음: 늘 빈 슬롯이 있었음
        RTS                             ; 698C 39

* 동작 0: 왔다 갔다 걷기, 단계별.
jumper_walk
        LDU    #jumper_walk_steps       ; 698D ce6995
        LDA    <<-$0D,X                 ; 6990 a613
        LSLA                            ; 6992 48
        JMP    [A,U]                    ; 6993 6ed6
jumper_walk_steps
        FDB    jumper_walk_begin        ; 6995
        FDB    jumper_walk_step         ; 6997

* 단계 0: 방향과 다음 던지기까지의 시간.
jumper_walk_begin
        INC    <<-$0D,X                 ; 6999 6c13
        JSR    jumper_walk_start        ; 699B bd6746  왼쪽으로
        LDA    <<-$0C,X                 ; 699E a614
        CMPA   #$48                     ; 69A0 8148  이미 y = $48 보다 왼쪽인가?
        BCS    b6_loc_69AD              ; 69A2 2509
        LDD    <<-2,X                   ; 69A4 ec1e
        COMA                            ; 69A6 43  그러면 오른쪽으로: 속도의 부호를 바꿈
        COMB                            ; 69A7 53
        ADDD   #$0001                   ; 69A8 c30001
        STD    <<-2,X                   ; 69AB ed1e
b6_loc_69AD
        BSR    jumper_random_time       ; 69AD 8d12
        LDB    <$2F,X                   ; 69AF e6882f  남은 내구력
        ANDB   #$F0                     ; 69B2 c4f0
        BNE    b6_loc_69C0              ; 69B4 260a  16 이상: 시간 유지
        LSRA                            ; 69B6 44  손상됨: 시간의 절반
        CMPA   #$0C                     ; 69B7 810c
        BHI    b6_loc_69C0              ; 69B9 2205  BUG: 반으로 줄인 시간은 비교만 하고 저장하지 않음. 관찰: 내구력이 10 남아도 쉬는 시간은 58, 68, 92, 122 그대로. 분기는 STA로 가야 함(22 02)
        LDA    #$0C                     ; 69BB 860c  최소 12 프레임
        STA    <$1A,X                   ; 69BD a7881a
b6_loc_69C0
        RTS                             ; 69C0 39

* 다음 던지기까지의 무작위 시간. 출력: A = +$1A = 0-127 프레임.
jumper_random_time
        LDA    <$2C,X                   ; 69C1 a6882c
        LSLA                            ; 69C4 48  r = 3 * r + $5D
        ADDA   <$2C,X                   ; 69C5 ab882c
        ADDA   #$5D                     ; 69C8 8b5d
        STA    <$2C,X                   ; 69CA a7882c
        LSRA                            ; 69CD 44  그 절반
        STA    <$1A,X                   ; 69CE a7881a
b6_loc_69D1
        RTS                             ; 69D1 39

* 단계 1: 걸으며 플레이어와 탄을 피하고, 시간이 다하면 던진다.
jumper_walk_step
        JSR    jumper_pace              ; 69D2 bd6aca
        LDA    <$4F,X                   ; 69D5 a6884f
        CMPA   #$09                     ; 69D8 8109  10 * 256 프레임이 지나면 싸우지 않고 떠남
        BHI    b6_loc_69D1              ; 69DA 22f5
        LDA    p1_state                 ; 69DC b61201  플레이어가 맞는 중
        ORA    p2_state                 ; 69DF ba12c1
        BMI    b6_loc_69D1              ; 69E2 2bed
        LDA    p1_blink                 ; 69E4 b61245  플레이어가 깜박이는 중
        ORA    p2_blink                 ; 69E7 ba1305
        BNE    b6_loc_69D1              ; 69EA 26e5
        LDA    <players_active          ; 69EC 9615  두 플레이어인가?
        CMPA   #$03                     ; 69EE 8103
        BEQ    b6_loc_6A02              ; 69F0 2710
        LDA    p1_weapon                ; 69F2 b61215  더 좋은 무기를 가진 플레이어가 있나? (비트 0은 치지 않음)
        ANDA   #$FE                     ; 69F5 84fe
        STA    <tmp54                   ; 69F7 9754
        LDA    p2_weapon                ; 69F9 b612d5
        ANDA   #$FE                     ; 69FC 84fe
        ORA    <tmp54                   ; 69FE 9a54
        BEQ    b6_loc_6A05              ; 6A00 2703  보통 무기뿐
b6_loc_6A02
        CLRA                            ; 6A02 4f  0 = 강한 상대
        BRA    b6_loc_6A0F              ; 6A03 200a
b6_loc_6A05
        LDA    <$2F,X                   ; 6A05 a6882f  남은 내구력의 비트 4를 비트 1로 옮긴 것
        LSRA                            ; 6A08 44
        LSRA                            ; 6A09 44
        LSRA                            ; 6A0A 44
        ANDA   #$02                     ; 6A0B 8402
        BNE    b6_loc_6A17              ; 6A0D 2608  약한 플레이어이고 내구력이 16-31 남음: 피하지 않음(어려운 설정에서 가능한 32-34 는 피함)
b6_loc_6A0F
        PSHS   A                        ; 6A0F 3402  A = jumper_choose_table 의 인덱스
        BSR    jumper_dodge             ; 6A11 8d12
        PULS   A                        ; 6A13 3502
        BCS    b6_loc_69D1              ; 6A15 25ba  피함, 동작은 이미 정해짐
b6_loc_6A17
        DEC    <$1A,X                   ; 6A17 6a881a  다음 던지기까지의 프레임
        BNE    b6_loc_69D1              ; 6A1A 26b5
        LDU    #jumper_choose_table     ; 6A1C ce6a21
        JMP    [A,U]                    ; 6A1F 6ed6

* 시간이 다했을 때 할 일: 0 강한 상대이거나 보스가 손상됨, 2 약한 상대.
jumper_choose_table
        FDB    jumper_choose_strong     ; 6A21
        FDB    jumper_choose_weak       ; 6A23

* 피한다. 출력: 새 동작을 골랐으면 C = 1.
jumper_dodge
        LDA    <frame_count             ; 6A25 9618  4프레임마다:
        ANDA   #$03                     ; 6A27 8403
        BNE    b6_loc_6A2F              ; 6A29 2604
        BSR    jumper_player_near       ; 6A2B 8d76  가까이에 플레이어가 있나?
        BCS    b6_loc_6A6A              ; 6A2D 253b
b6_loc_6A2F
        LDY    #p1_shots                ; 6A2F 108e1390  플레이어 1의 탄 ...
        LDB    #$03                     ; 6A33 c603  ... 앞의 세 슬롯만
b6_loc_6A35
        LDA    <<-$10,Y                 ; 6A35 a630  탄 없음
        BEQ    b6_loc_6A6B              ; 6A37 2732
        LDA    <<-$0C,Y                 ; 6A39 a634
        SUBA   <<-$0C,X                 ; 6A3B a014  y 거리
        ADDA   #$40                     ; 6A3D 8b40
        CMPA   #$81                     ; 6A3F 8181
        BHI    b6_loc_6A6B              ; 6A41 2228  64 픽셀 초과
        LDA    <<-$0A,Y                 ; 6A43 a636
        SUBA   <<-$0A,X                 ; 6A45 a016  x 거리
        ADDA   #$28                     ; 6A47 8b28
        CMPA   #$51                     ; 6A49 8151
        BHI    b6_loc_6A6B              ; 6A4B 221e  40 픽셀 초과
        INC    <$1F,X                   ; 6A4D 6c881f
        LDA    <$1F,X                   ; 6A50 a6881f  4번에 한 번은 점프 대신 던짐
        ANDA   #$03                     ; 6A53 8403
        BNE    b6_loc_6A64              ; 6A55 260d
        TST    <$39,X                   ; 6A57 6d8839  변형
        BNE    b6_loc_6A60              ; 6A5A 2604
        LDA    #$04                     ; 6A5C 8604  변형 0: 원반
        BRA    b6_loc_6A66              ; 6A5E 2006
b6_loc_6A60
        LDA    #$05                     ; 6A60 8605  변형 2: 한꺼번에 세 개. 관찰되지 않음: 변형 2의 4번째마다의 회피
        BRA    b6_loc_6A66              ; 6A62 2002
b6_loc_6A64
        LDA    #$01                     ; 6A64 8601  제자리에서 위로 점프
b6_loc_6A66
        CLRB                            ; 6A66 5f  단계 0
        STD    <<-$0E,X                 ; 6A67 ed12
        COMA                            ; 6A69 43  C = 1
b6_loc_6A6A
        RTS                             ; 6A6A 39
b6_loc_6A6B
        LEAY   <$18,Y                   ; 6A6B 31a818  다음 탄
        DECB                            ; 6A6E 5a
        BNE    b6_loc_6A35              ; 6A6F 26c4
        CLRA                            ; 6A71 4f
        RTS                             ; 6A72 39

* 시간이 다함, 약한 상대: 원반, 변형 2는 가끔 한꺼번에 세 개.
jumper_choose_weak
        LDA    #$04                     ; 6A73 8604  원반
        TST    <$39,X                   ; 6A75 6d8839
        BEQ    jumper_set_action        ; 6A78 270a
        INC    <$2B,X                   ; 6A7A 6c882b
        ANDB   <$2B,X                   ; 6A7D e4882b  BUG: B를 불러오지 않음: jumper_pace 에서 남은 값(전환점까지의 거리 + 4, 또는 방향을 바꾼 뒤에는 $40 / $C0). 관찰: 8번 던지는 중 공 세 개가 1번과 3번
        BNE    jumper_set_action        ; 6A80 2602
        LDA    #$05                     ; 6A82 8605  한꺼번에 세 개

* 새 동작. 입력: X = 보스, A = 동작.
jumper_set_action
        CLRB                            ; 6A84 5f  단계 0
        STD    <<-$0E,X                 ; 6A85 ed12
        RTS                             ; 6A87 39

* 시간이 다함, 강한 상대: 플레이어가 가까우면 점프, 아니면 던진다.
jumper_choose_strong
        BSR    jumper_player_near       ; 6A88 8d19
        BCS    b6_loc_6AC9              ; 6A8A 253d  이미 점프함
        TST    <$39,X                   ; 6A8C 6d8839
        BEQ    b6_loc_6A9F              ; 6A8F 270e
        INC    <$35,X                   ; 6A91 6c8835  변형 2: 던진 횟수를 센다
        LDA    <$35,X                   ; 6A94 a68835
        BITA   #$03                     ; 6A97 8503  4번째마다
        BNE    b6_loc_6A9F              ; 6A99 2604
        LDA    #$05                     ; 6A9B 8605  한꺼번에 세 개
        BRA    jumper_set_action        ; 6A9D 20e5
b6_loc_6A9F
        LDA    #$04                     ; 6A9F 8604  원반
        BRA    jumper_set_action        ; 6AA1 20e1

* 땅에 있는 플레이어가 72 픽셀 안에 있으면 앞으로 점프한다. 출력: 점프하면 C = 1.
jumper_player_near
        LDU    #p1_rec                  ; 6AA3 ce1210  플레이어 1
        LDB    #$02                     ; 6AA6 c602
b6_loc_6AA8
        LDA    <<-$10,U                 ; 6AA8 a650  없음
        BEQ    b6_loc_6AC2              ; 6AAA 2716
        LDA    <<-$0C,U                 ; 6AAC a654
        SUBA   <<-$0C,X                 ; 6AAE a014  y 거리
        ADDA   #$48                     ; 6AB0 8b48
        CMPA   #$91                     ; 6AB2 8191
        BHI    b6_loc_6AC2              ; 6AB4 220c  너무 멀다
        LDA    <<-$0F,U                 ; 6AB6 a651  공중의 플레이어는 치지 않음
        CMPA   #$01                     ; 6AB8 8101
        BEQ    b6_loc_6AC2              ; 6ABA 2706
        LDA    #$03                     ; 6ABC 8603  동작 3: 플레이어를 넘어 왼쪽으로
        BSR    jumper_set_action        ; 6ABE 8dc4
        COMA                            ; 6AC0 43
        RTS                             ; 6AC1 39
b6_loc_6AC2
        LDU    #p2_rec                  ; 6AC2 ce12d0  플레이어 2
        DECB                            ; 6AC5 5a
        BNE    b6_loc_6AA8              ; 6AC6 26e0
        CLRA                            ; 6AC8 4f  C = 0
b6_loc_6AC9
        RTS                             ; 6AC9 39

* y0 - 22 와 y0 + 22 사이를 걷는다(y0 = +$4E). 시간이 다하면 왼쪽으로 떠난다.
jumper_pace
        JSR    anim4_update             ; 6ACA bd6795
        LDA    <$4F,X                   ; 6ACD a6884f
        CMPA   #$09                     ; 6AD0 8109  10 * 256 프레임이 지남
        BHI    b6_loc_6AFA              ; 6AD2 2226
        JSR    obj_add_speed            ; 6AD4 bd68cb
        LDB    #$16                     ; 6AD7 c616  전환점의 거리
        LDA    <<-2,X                   ; 6AD9 a61e  왼쪽으로 걷는 중인가?
        BPL    b6_loc_6AE5              ; 6ADB 2a08
        LDB    <<-$0C,X                 ; 6ADD e614
        CMPB   #$23                     ; 6ADF c123  오른쪽 가장자리에 너무 가까움: 바로 방향을 바꿈
        BCS    b6_loc_6AF0              ; 6AE1 250d
        LDB    #$EA                     ; 6AE3 c6ea  오른쪽 전환점: -22
b6_loc_6AE5
        ADDB   <$4E,X                   ; 6AE5 eb884e  전환점
        SUBB   <<-$0C,X                 ; 6AE8 e014  거기까지의 거리
        ADDB   #$04                     ; 6AEA cb04
        CMPB   #$09                     ; 6AEC c109
        BHI    b6_loc_6AF9              ; 6AEE 2209  4 픽셀 안이 아님
b6_loc_6AF0
        LDD    <<-2,X                   ; 6AF0 ec1e  방향을 바꿈
        COMA                            ; 6AF2 43
        COMB                            ; 6AF3 53
        ADDD   #$0001                   ; 6AF4 c30001
        STD    <<-2,X                   ; 6AF7 ed1e
b6_loc_6AF9
        RTS                             ; 6AF9 39
b6_loc_6AFA
        LDD    #$0120                   ; 6AFA cc0120  프레임당 1.125 픽셀로 떠남
        STD    <<-2,X                   ; 6AFD ed1e
        JMP    obj_add_speed            ; 6AFF 7e68cb

* 동작 1-3: 점프, 단계별.
jumper_jump
        LDU    #jumper_jump_steps       ; 6B02 ce6b0a
        LDA    <<-$0D,X                 ; 6B05 a613
        LSLA                            ; 6B07 48
        JMP    [A,U]                    ; 6B08 6ed6
jumper_jump_steps
        FDB    jumper_jump_begin        ; 6B0A
        FDB    jumper_jump_takeoff      ; 6B0C
        FDB    jumper_jump_air          ; 6B0E
        FDB    jumper_jump_end          ; 6B10
        FDB    jumper_jump_fall         ; 6B12

* 단계 0: 웅크림, 동작별 속도.
jumper_jump_begin
        LDU    #boss_anim_crouch        ; 6B14 ce67f0
        JSR    anim4_start              ; 6B17 bd6760
        LDA    <<-$0E,X                 ; 6B1A a612  동작 1-3
        DECA                            ; 6B1C 4a
        LSLA                            ; 6B1D 48
        LSLA                            ; 6B1E 48
        LDU    #jumper_jump_speeds      ; 6B1F ce6b33
        LEAU   A,U                      ; 6B22 33c6
        LDD    ,U                       ; 6B24 ecc4
        STD    <<-2,X                   ; 6B26 ed1e  y 속도
        LDD    <<2,U                    ; 6B28 ec42
        STD    ,X                       ; 6B2A ed84  x 속도
        LDA    #$06                     ; 6B2C 8606  6프레임 동안 웅크림
        STA    <<5,X                    ; 6B2E a705
        INC    <<-$0D,X                 ; 6B30 6c13
        RTS                             ; 6B32 39

* 점프 속도, 인덱스 = 동작 - 1. 동작 2는 선택되는 일 없음. 열: y 속도(음수 = 오른쪽), x 속도(음수 = 위).
jumper_jump_speeds
        FDB    $0000,$FB60              ; 6B33
        FDB    $FE80,$FAA0              ; 6B37
        FDB    $0180,$FC00              ; 6B3B

* 단계 1: 기다렸다가 뛰어오른다.
jumper_jump_takeoff
        DEC    <<5,X                    ; 6B3F 6a05
        BNE    b6_loc_6B80              ; 6B41 263d
        INC    <<-$0D,X                 ; 6B43 6c13
        LDU    #boss_anim_air           ; 6B45 ce67e9
        JMP    anim4_start              ; 6B48 7e6760

* 단계 2: 공중. 변형 2는 손상되었으면 가장 높은 곳에서 던진다.
jumper_jump_air
        LDD    ,X                       ; 6B4B ec84
        ADDD   #$002C                   ; 6B4D c3002c  중력
        STD    ,X                       ; 6B50 ed84
        JSR    obj_add_speed            ; 6B52 bd68cb
        JSR    anim4_update             ; 6B55 bd6795
        LDA    ,X                       ; 6B58 a684
        BMI    b6_loc_6B80              ; 6B5A 2b24  아직 올라가는 중
        TST    <$39,X                   ; 6B5C 6d8839  변형 0은 공중에서 던지지 않음
        BEQ    b6_loc_6B6E              ; 6B5F 270d
        LDA    <<-$0E,X                 ; 6B61 a612
        CMPA   #$01                     ; 6B63 8101  제자리에서 위로 점프할 때만
        BNE    b6_loc_6B6E              ; 6B65 2607
        LDA    <$2F,X                   ; 6B67 a6882f  남은 내구력
        ANDA   #$F0                     ; 6B6A 84f0
        BEQ    jumper_air_throw         ; 6B6C 2713  16 미만
b6_loc_6B6E
        LDA    <<-$0A,X                 ; 6B6E a616
        CMPA   #$70                     ; 6B70 8170  땅은 x = $70
        BCS    b6_loc_6B80              ; 6B72 250c

* 착지: 6프레임 동안 웅크림, 단계 + 1.
jumper_land
        LDU    #boss_anim_crouch        ; 6B74 ce67f0
        JSR    anim4_start              ; 6B77 bd6760
        LDA    #$06                     ; 6B7A 8606  프레임 수
        STA    <<5,X                    ; 6B7C a705
        INC    <<-$0D,X                 ; 6B7E 6c13
b6_loc_6B80
        RTS                             ; 6B80 39

* 공중에서 더 가까운 플레이어에게 공 하나(유형 $0B)를 던진다.
jumper_air_throw
        LDU    #boss_anim_air_throw     ; 6B81 ce680d
        JSR    anim4_start              ; 6B84 bd6760
        LDA    #$04                     ; 6B87 8604  단계 4: 던진 뒤 낙하
        STA    <<-$0D,X                 ; 6B89 a713
        JSR    boss_throw               ; 6B8B bd693d  BUG: C를 검사하지 않음. 빈 슬롯이 없으면 U는 9번째 슬롯($1600)이고 그 유형과 속도가 바뀐다. 강제로 시험: 공이 사라질 뿐 다른 일은 없음. 강제하지 않고는 관찰되지 않음
        LDD    #$0B00                   ; 6B8E cc0b00  유형 $0B, 상태 0
        STD    <<-$0F,U                 ; 6B91 ed51
        LDA    p1_obj                   ; 6B93 b61200  플레이어 1 활성?
        CMPA   #$C0                     ; 6B96 81c0
        BCS    b6_loc_6BBB              ; 6B98 2521
        LDA    p1_pos_h                 ; 6B9A b61204
        SUBA   <<-$0C,X                 ; 6B9D a014
        BCS    b6_loc_6BBB              ; 6B9F 251a  플레이어 1이 보스 뒤에 있음
        STA    <tmp54                   ; 6BA1 9754  플레이어 1의 거리
        LDB    p2_obj                   ; 6BA3 f612c0  플레이어 2 활성?
        CMPB   #$C0                     ; 6BA6 c1c0
        BCS    b6_loc_6BB5              ; 6BA8 250b
        LDB    p2_pos_h                 ; 6BAA f612c4  두 플레이어 모두 보스 앞: 가까운 쪽이 표적(위치를 고정해 관찰)
        SUBB   <<-$0C,X                 ; 6BAD e014
        BCS    b6_loc_6BB5              ; 6BAF 2504  보스 뒤에 있음
        CMPB   <tmp54                   ; 6BB1 d154
        BCS    b6_loc_6BC9              ; 6BB3 2514  플레이어 2가 더 가까움
b6_loc_6BB5
        LDY    #p1_rec                  ; 6BB5 108e1210  플레이어 1을 조준
        BRA    b6_loc_6BD5              ; 6BB9 201a
b6_loc_6BBB
        LDA    p2_obj                   ; 6BBB b612c0  플레이어 2만 가능
        CMPA   #$C0                     ; 6BBE 81c0
        BCS    b6_loc_6BCF              ; 6BC0 250d
        LDA    p2_pos_h                 ; 6BC2 b612c4  플레이어 1은 보스 뒤이거나 활동하지 않고, 플레이어 2는 앞(위치를 $6B93 에서 설정해 관찰)
        SUBA   <<-$0C,X                 ; 6BC5 a014
        BCS    b6_loc_6BCF              ; 6BC7 2506  역시 보스 뒤에 있음
b6_loc_6BC9
        LDY    #p2_rec                  ; 6BC9 108e12d0  플레이어 2을 조준
        BRA    b6_loc_6BD5              ; 6BCD 2006
b6_loc_6BCF
        LDD    #$B080                   ; 6BCF ccb080  아무도 없음: 고정된 점, y = $B0, x = $80
        STD    <<-2,U                   ; 6BD2 ed5e  유형 $0B 의 표적, $B6FD 가 사용
        RTS                             ; 6BD4 39
b6_loc_6BD5
        LDA    <<-$0C,Y                 ; 6BD5 a634  플레이어의 y
        ADDA   #$0F                     ; 6BD7 8b0f
        STA    <<-2,U                   ; 6BD9 a75e
        LDB    #$78                     ; 6BDB c678  표적의 x: 땅 근처
        LDA    <<-$0F,Y                 ; 6BDD a631  플레이어가 공중에 있나?
        CMPA   #$01                     ; 6BDF 8101
        BNE    b6_loc_6BEE              ; 6BE1 260b
        INC    <$2A,X                   ; 6BE3 6c882a  이런 던지기를 센다
        LDA    <$2A,X                   ; 6BE6 a6882a
        LSRA                            ; 6BE9 44
        BEQ    b6_loc_6BEE              ; 6BEA 2702  첫 번째는 그래도 땅을 조준
        LDB    #$60                     ; 6BEC c660  그 뒤로는 24 픽셀 더 높게
b6_loc_6BEE
        STB    <<-1,U                   ; 6BEE e75f
        RTS                             ; 6BF0 39

* 단계 3: 웅크리기 끝, 걷기로 돌아감.
jumper_jump_end
        DEC    <<5,X                    ; 6BF1 6a05
        BNE    b6_loc_6C00              ; 6BF3 260b
        LDD    #$0000                   ; 6BF5 cc0000  동작 0, 단계 0
        STD    <<-$0E,X                 ; 6BF8 ed12
        LDU    #boss_anim_walk          ; 6BFA ce67bb
        JSR    anim4_start              ; 6BFD bd6760
b6_loc_6C00
        RTS                             ; 6C00 39

* 단계 4: 공중에서 던진 뒤 떨어진다.
jumper_jump_fall
        LDD    ,X                       ; 6C01 ec84
        ADDD   #$002C                   ; 6C03 c3002c  중력
        STD    ,X                       ; 6C06 ed84
        JSR    obj_add_speed            ; 6C08 bd68cb
        JSR    anim4_update             ; 6C0B bd6795
        LDA    ,X                       ; 6C0E a684  아직 올라가는 중
        BMI    b6_loc_6C00              ; 6C10 2bee
        LDA    <<-$0A,X                 ; 6C12 a616
        CMPA   #$70                     ; 6C14 8170  땅은 x = $70
        BCS    b6_loc_6C00              ; 6C16 25e8
        LDA    #$02                     ; 6C18 8602  jumper_land 가 이것을 단계 3으로 만듦
        STA    <<-$0D,X                 ; 6C1A a713
        JMP    jumper_land              ; 6C1C 7e6b74

* 적탄 목록의 유형 9($A163): 점프형이 던진 원반. 왼쪽 아래로 날다가 땅을 따라가고, 그다음 조금 위로 간다.
* 입력: X = 물체. -$0E = 상태, -3 = 방향(0-15, 0 = 왼쪽, 4 = 아래).
disc_update
        LDU    #disc_state_table        ; 6C1F ce6c31
        LDA    <<-$0E,X                 ; 6C22 a612  상태 0: 아직 움직이지 않음
        BEQ    b6_loc_6C2C              ; 6C24 2706
        JSR    obj_add_speed            ; 6C26 bd68cb
        LDA    <<-$0E,X                 ; 6C29 a612
        LSLA                            ; 6C2B 48
b6_loc_6C2C
        JSR    [A,U]                    ; 6C2C add6  상태 루틴
        JMP    anim1_update             ; 6C2E 7e6859  그림
disc_state_table
        FDB    disc_begin               ; 6C31
        FDB    disc_flatter             ; 6C33
        FDB    disc_level               ; 6C35
        FDB    disc_rise                ; 6C37
        FDB    disc_fly                 ; 6C39

* 상태 0: 방향 2 = 왼쪽 아래.
disc_begin
        INC    <<-$0E,X                 ; 6C3B 6c12
        LDA    #$02                     ; 6C3D 8602
        STA    <<-3,X                   ; 6C3F a71d
        JMP    obj_speed_dir16          ; 6C41 7e6cf9

* 상태 1: 땅 위 10 픽셀에서 더 완만해진다.
disc_flatter
        LDA    <<-$0A,X                 ; 6C44 a616
        CMPA   #$6E                     ; 6C46 816e  높이에 이르렀나?
        BCS    disc_fly                 ; 6C48 2507
b6_loc_6C4A
        BSR    disc_dir_down            ; 6C4A 8d1f  한 방향 더 위로
        JSR    obj_speed_dir16          ; 6C4C bd6cf9  새 방향의 속도
        INC    <<-$0E,X                 ; 6C4F 6c12

* 상태 4: 화면을 벗어날 때까지 곧장 간다.
disc_fly
        RTS                             ; 6C51 39

* 상태 2: 땅 근처에서 수평으로 난다.
disc_level
        LDA    <<-$0A,X                 ; 6C52 a616
        CMPA   #$76                     ; 6C54 8176  x = $76
        BCS    disc_fly                 ; 6C56 25f9
        LDU    #disc_anim_level         ; 6C58 ce683a
b6_loc_6C5B
        JSR    anim1_set                ; 6C5B bd684e
        BRA    b6_loc_6C4A              ; 6C5E 20ea

* 상태 3: 왼쪽 멀리에서 올라간다.
disc_rise
        LDA    <<-$0C,X                 ; 6C60 a614
        CMPA   #$C0                     ; 6C62 81c0  y = $C0
        BCS    disc_fly                 ; 6C64 25eb
        LDU    #disc_anim_up            ; 6C66 ce682e
        BRA    b6_loc_6C5B              ; 6C69 20f0

* 방향 - 1, 0 다음은 15.
disc_dir_down
        LDA    <<-3,X                   ; 6C6B a61d
        DECA                            ; 6C6D 4a
        BPL    b6_loc_6C72              ; 6C6E 2a02
        LDA    #$0F                     ; 6C70 860f
b6_loc_6C72
        STA    <<-3,X                   ; 6C72 a71d
        RTS                             ; 6C74 39

* 동작 -1, 두 변형 모두: 폭발을 시작한다.
boss_explode_start
        LDU    #boss_anim_explode       ; 6C75 ce67f7
        JSR    anim4_start              ; 6C78 bd6760
        BSR    boss_center_part2        ; 6C7B 8d0e  효과 없음: jumper_fight 와 dropper_fight 가 동작 바로 뒤에 boss_place_parts 를 호출해 부분 2를 되돌려 놓는다(BUG, 관찰: 가운데에 폭발이 없음)
        LDD    #$2000                   ; 6C7D cc2000  32 프레임. B = 0
        STA    <<5,X                    ; 6C80 a705
        STB    <$38,X                   ; 6C82 e78838  부분 4과 5 끔
        STB    <$50,X                   ; 6C85 e78850
        DEC    <<-$0E,X                 ; 6C88 6a12  동작 -2
        RTS                             ; 6C8A 39

* 부분 2를 부분 1에서 오른쪽과 위로 16 픽셀 되는 곳(2 x 2 그림의 가운데)에 놓는다.
boss_center_part2
        LDA    <<-$0C,X                 ; 6C8B a614
        SUBA   #$10                     ; 6C8D 8010
        STA    <<$0C,X                  ; 6C8F a70c
        LDB    <<-$0A,X                 ; 6C91 e616
        SUBB   #$10                     ; 6C93 c010
        STB    <<$0E,X                  ; 6C95 e70e
        RTS                             ; 6C97 39

* 동작 -2, 두 변형 모두: 폭발, 그다음 보스를 없앤다.
boss_explode
        JSR    boss_place_parts         ; 6C98 bd68a2  화면과 함께 움직임
        BSR    boss_center_part2        ; 6C9B 8dee
        JSR    anim4_update             ; 6C9D bd6795  그림
        DEC    <<5,X                    ; 6CA0 6a05
        LBEQ   boss_remove              ; 6CA2 1027fa04  시간이 다 됨
        RTS                             ; 6CA6 39

* 유형 $0A ($A165): 하나씩 이어서 던지는 공 세 개 중 하나. 번호에 따라 속도를 정하고 유형 1이 된다.
triple_begin
        LDU    #triple_speeds           ; 6CA7 ce6cd6
        LDA    <<-$0D,X                 ; 6CAA a613  번호, 0-2
        BSR    triple_middle_disc       ; 6CAC 8d14
        BCS    b6_loc_6CC1              ; 6CAE 2511  원반이 되었음
        LSLA                            ; 6CB0 48
        LSLA                            ; 6CB1 48
        LEAU   A,U                      ; 6CB2 33c6
        LDD    ,U                       ; 6CB4 ecc4
        STD    <<-2,X                   ; 6CB6 ed1e  y 속도
        LDD    <<2,U                    ; 6CB8 ec42
        STD    ,X                       ; 6CBA ed84  x 속도
        LDD    #$0102                   ; 6CBC cc0102  유형 1, 상태 2 ($A1A0)
        STD    <<-$0F,X                 ; 6CBF ed11
b6_loc_6CC1
        RTS                             ; 6CC1 39

* 보스가 손상되었으면 번호 1은 원반이 된다. 입력: A = 번호. 출력: 바뀌었으면 C = 1.
triple_middle_disc
        CMPA   #$01                     ; 6CC2 8101
        BNE    b6_loc_6CD4              ; 6CC4 260e
        LDB    boss_hits                ; 6CC6 f61d7f  남은 내구력
        CMPB   #$0F                     ; 6CC9 c10f
        BHI    b6_loc_6CD4              ; 6CCB 2207  16 이상
        LDU    #$0900                   ; 6CCD ce0900  유형 9, 상태 0. 내구력을 14 로 고정하고 관찰(공 세 개 중 가운데 것이 원반이 됨)
        STU    <<-$0F,X                 ; 6CD0 ef11
        COMB                            ; 6CD2 53  C = 1
        RTS                             ; 6CD3 39
b6_loc_6CD4
        CLRB                            ; 6CD4 5f
        RTS                             ; 6CD5 39

* 공 세 개의 속도, 인덱스 = 번호(0-2). 열: y 속도(양수 = 왼쪽), x 속도(음수 = 위).
triple_speeds
        FDB    $0220,$FC00              ; 6CD6
        FDB    $0180,$FD00              ; 6CDA
        FDB    $0100,$FE20              ; 6CDE

* 보스의 색: 내구력이 1-5 남으면 팔레트 번호가 매 프레임 바뀐다.
boss_flash
        LDA    <$2F,X                   ; 6CE2 a6882f  남은 내구력
        BEQ    b6_loc_6CF2              ; 6CE5 270b
        CMPA   #$05                     ; 6CE7 8105  5 초과: 보통
        BHI    b6_loc_6CF2              ; 6CE9 2207
        LDB    <<-7,X                   ; 6CEB e619
        ADDB   #$20                     ; 6CED cb20  팔레트 두 개 앞으로
        JMP    boss_set_color           ; 6CEF 7e6789
b6_loc_6CF2
        LDB    <<-7,X                   ; 6CF2 e619
        ANDB   #$0F                     ; 6CF4 c40f  팔레트 번호 0
        JMP    boss_set_color           ; 6CF6 7e6789

* 방향별 속도, 프레임당 2.5 픽셀. 보스의 남은 내구력이 16 미만이면 1.5배 빠르다. 입력: X = 물체, -3 = 방향(0-15).
obj_speed_dir16
        LDA    <<-3,X                   ; 6CF9 a61d
        ANDA   #$0F                     ; 6CFB 840f
        LDU    #speeds_dir16            ; 6CFD ce6d24
        LSLA                            ; 6D00 48  방향당 4바이트
        LSLA                            ; 6D01 48
        LEAU   A,U                      ; 6D02 33c6
        LDD    ,U                       ; 6D04 ecc4
        STD    <<-2,X                   ; 6D06 ed1e  y 속도
        LDD    <<2,U                    ; 6D08 ec42
        STD    ,X                       ; 6D0A ed84  x 속도
        LDA    boss_hits                ; 6D0C b61d7f  남은 내구력
        CMPA   #$0F                     ; 6D0F 810f
        BHI    b6_loc_6D23              ; 6D11 2210  보통 속도
        LDD    <<-2,X                   ; 6D13 ec1e  y * 1.5
        ASRA                            ; 6D15 47
        RORB                            ; 6D16 56
        ADDD   <<-2,X                   ; 6D17 e31e
        STD    <<-2,X                   ; 6D19 ed1e
        LDD    ,X                       ; 6D1B ec84  x * 1.5
        ASRA                            ; 6D1D 47
        RORB                            ; 6D1E 56
        ADDD   ,X                       ; 6D1F e384
        STD    ,X                       ; 6D21 ed84
b6_loc_6D23
        RTS                             ; 6D23 39

* 속도 벡터, 인덱스 = 방향(0-15, 0 = 왼쪽, 4 = 아래, 8 = 오른쪽, 12 = 위). 열: y 속도, x 속도(8.8).
speeds_dir16
        FDB    $027D,$0000              ; 6D24
        FDB    $0250,$00F5              ; 6D28
        FDB    $01C4,$01C4              ; 6D2C
        FDB    $00F5,$0250              ; 6D30
        FDB    $0000,$027D              ; 6D34
        FDB    $FF0B,$0250              ; 6D38
        FDB    $FE3C,$01C4              ; 6D3C
        FDB    $FDB0,$00F5              ; 6D40
        FDB    $FD83,$0000              ; 6D44
        FDB    $FDB0,$FF0B              ; 6D48
        FDB    $FE3C,$FE3C              ; 6D4C
        FDB    $FF0B,$FDB0              ; 6D50
        FDB    $0000,$FD83              ; 6D54
        FDB    $00F5,$FDB0              ; 6D58
        FDB    $01C4,$FE3C              ; 6D5C
        FDB    $0250,$FF0B              ; 6D60
