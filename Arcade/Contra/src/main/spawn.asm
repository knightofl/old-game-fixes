* spawn - 시작 주소 $B73F
* 스크롤 위치와 시간에 따른 적의 등장.

* 통로 제외: 스테이지가 $39 단위(약 4분) 지속되면 128 프레임마다 옆에서 조준탄 4발
penalty_shots
        LDA    <stage_type              ; B73F 96d4
        CMPA   #$05                     ; B741 8105  통로: 자체 시계가 있다
        BEQ    loc_B7A9                 ; B743 2764
        LDA    <stage_time              ; B745 9619
        CMPA   #$39                     ; B747 8139  $39 * 256 프레임
        BCS    loc_B7A9                 ; B749 255e
        LDB    <frame_count             ; B74B d618
        ANDB   #$7F                     ; B74D c47f  128 프레임마다
        BNE    loc_B7A9                 ; B74F 2658
        LDX    #enemy_shots             ; B751 8e1540  기록 0과 1: 오른쪽, y = $40 과 $C0
        LDD    #$E840                   ; B754 cce840
        BSR    penalty_shot_pair        ; B757 8d06
        LDX    #enemy_shot2             ; B759 8e1570  기록 2와 3: 왼쪽, y = $50 과 $D0
        LDD    #$0850                   ; B75C cc0850

* 입력: X = 두 탄 기록 중 첫째, A = x, B = y. 둘째는 128 픽셀 아래에서 시작
penalty_shot_pair
        STD    <tmp55                   ; B75F dd55
        LDA    #$02                     ; B761 8602  탄 2발
        STA    <tmp54                   ; B763 9754
loc_B765
        LDA    <<-$10,X                 ; B765 a610  쓰고 있는 기록
        BNE    loc_B7A2                 ; B767 2639
        LDD    #$C0FF                   ; B769 ccc0ff  상태 바이트 $C0, 종류 -1 = 조준탄
        STD    <<-$10,X                 ; B76C ed10
        CLR    <<-$0E,X                 ; B76E 6f12  상태 0
        LDD    #$4004                   ; B770 cc4004  속성, 스크립트 유형
        STD    <<3,X                    ; B773 ed03
        LDA    #$02                     ; B775 8602  스프라이트 코드, 상위 부분
        STA    <<-7,X                   ; B777 a719
        LDD    <tmp55                   ; B779 dc55  위치
        STA    <<-$0C,X                 ; B77B a714
        STB    <<-$0A,X                 ; B77D e716
        ADDB   #$80                     ; B77F cb80  화면의 다른 쪽 절반
        STB    <tmp56                   ; B781 d756
        LDA    p1_obj                   ; B783 b61200  플레이어 1이 게임 중인가?
        BEQ    loc_B796                 ; B786 270e
        LDA    p1_pos_h                 ; B788 b61204  표적 = 플레이어 1의 가운데
        ADDA   #$10                     ; B78B 8b10
        LDB    p1_pos_v                 ; B78D f61206
        ADDB   #$0C                     ; B790 cb0c
        STD    <<-2,X                   ; B792 ed1e  상태 0이 속도 워드에서 읽는다
        BRA    loc_B7A2                 ; B794 200c
loc_B796
        LDA    p2_pos_h                 ; B796 b612c4  아니면 플레이어 2
        ADDA   #$10                     ; B799 8b10
        LDB    p2_pos_v                 ; B79B f612c6
        ADDB   #$0C                     ; B79E cb0c
        STD    <<-2,X                   ; B7A0 ed1e
loc_B7A2
        LEAX   <$18,X                   ; B7A2 308818  다음 기록
        DEC    <tmp54                   ; B7A5 0a54
        BNE    loc_B765                 ; B7A7 26bc
loc_B7A9
        RTS                             ; B7A9 39

* 가로 스테이지: 출현 목록의 위치에 도달한 보병을 만든다. 입력: X = 첫 보병 기록, B = 기록 수
* 목록: 256 픽셀 단위의 페이지. 항목은 3바이트: b0 1 = 반대쪽에서 나옴, b3-7 위치 / y / b0-1 최소 난이도 / 2, b2-7 종류. 0 바이트가 페이지를 끝낸다
* x가 0 근처면 모니터의 오른쪽 경계(거기서 x는 왼쪽으로 커진다): 이 파일의 주석에서 "오른쪽"은 x가 큰 쪽을 뜻한다
spawn_from_list_h
        LDU    spawn_list_ptr           ; B7AA fe3320  다음 항목
        STB    <tmp54                   ; B7AD d754  시도할 빈 기록 수
        LDD    <scroll_y_dist           ; B7AF dcb0  화면의 위치 + 15
        ADDD   #$000F                   ; B7B1 c3000f
        STD    <tmp55                   ; B7B4 dd55
        LDA    spawn_list_page          ; B7B6 b63322  항목의 위치, 8의 배수
        LDB    ,U                       ; B7B9 e6c4
        ANDB   #$F8                     ; B7BB c4f8
        STD    spawn_entry_pos          ; B7BD fd3350
        CMPD   <tmp55                   ; B7C0 109355  도달했나?
        BHI    loc_B82C                 ; B7C3 2267  아직 아님
loc_B7C5
        LDB    ,U                       ; B7C5 e6c4  빈 페이지
        BEQ    loc_B80B                 ; B7C7 2742
        LDB    <<2,U                    ; B7C9 e642  항목에 필요한 난이도
        ANDB   #$03                     ; B7CB c403
        LSLB                            ; B7CD 58
        CMPB   <difficulty              ; B7CE d14c  이 설정에는 너무 어려움
        BHI    loc_B80B                 ; B7D0 2239
        LDB    <<-$10,X                 ; B7D2 e610  이 기록이 비었나?
        BNE    loc_B823                 ; B7D4 264d
        BSR    foe_choose_target        ; B7D6 8d55  표적 플레이어를 고른다
        LDD    <tmp55                   ; B7D8 dc55  얼마나 늦었는지
        SUBD   spawn_entry_pos          ; B7DA b33350
        SUBB   #$0B                     ; B7DD c00b  오른쪽 경계 바로 바깥
        STB    <<-$0C,X                 ; B7DF e714
        LDD    #$0100                   ; B7E1 cc0100  내구력 1, 상태 바이트 1: 아직 보이지 않음
        STA    <$2E,X                   ; B7E4 a7882e
        JSR    foe_set_status           ; B7E7 bda413  세 부분 모두의 상태 바이트
        STB    <<-$0E,X                 ; B7EA e712  상태와 하위 상태 0
        STB    <<-$0D,X                 ; B7EC e713
        LDB    #$80                     ; B7EE c680  방향 오른쪽
        STB    <<-3,X                   ; B7F0 e71d
        LDD    <<1,U                    ; B7F2 ec41  A = y, B = 종류와 난이도
        ANDA   #$F8                     ; B7F4 84f8
        STA    <<-$0A,X                 ; B7F6 a716
        LSRB                            ; B7F8 54  b2-7 = 종류
        LSRB                            ; B7F9 54
        STB    <<-$0F,X                 ; B7FA e711
        LDA    ,U                       ; B7FC a6c4  b0: 다른 유형
        LSRA                            ; B7FE 44
        BCC    loc_B80B                 ; B7FF 240a
        LDA    <<-$0C,X                 ; B801 a614  8픽셀 더 왼쪽
        SUBA   #$08                     ; B803 8008
        STA    <<-$0C,X                 ; B805 a714
        LDA    #$04                     ; B807 8604  방향 왼쪽
        STA    <<-3,X                   ; B809 a71d
loc_B80B
        LEAU   <<3,U                    ; B80B 3343  다음 항목
        LDA    ,U                       ; B80D a6c4  페이지 끝
        BEQ    loc_B81A                 ; B80F 2709
        CMPA   <<-3,U                   ; B811 a15d  같은 위치: 이 프레임에 보병 하나 더
        BNE    loc_B81F                 ; B813 260a
        STU    spawn_list_ptr           ; B815 ff3320
        BRA    loc_B823                 ; B818 2009
loc_B81A
        INC    spawn_list_page          ; B81A 7c3322  다음 페이지
        LEAU   <<1,U                    ; B81D 3341
loc_B81F
        STU    spawn_list_ptr           ; B81F ff3320
        RTS                             ; B822 39
loc_B823
        LEAX   <$48,X                   ; B823 308848  다음 기록
        DEC    <tmp54                   ; B826 0a54
        BNE    loc_B7C5                 ; B828 269b
        BRA    loc_B80B                 ; B82A 20df  남은 기록 없음: 이 항목은 잃는다
loc_B82C
        RTS                             ; B82C 39

* 보병 X의 +9 = 표적 플레이어 기록의 가운데. 2인이면 번갈아 맡는다
foe_choose_target
        LDA    <players_active          ; B82D 9615
        CMPA   #$01                     ; B82F 8101  플레이어 1만
        BEQ    loc_B842                 ; B831 270f
        CMPA   #$02                     ; B833 8102  플레이어 2만
        BEQ    loc_B848                 ; B835 2711
        LDA    target_toggle            ; B837 b63369  지난번과 다른 플레이어
        EORA   #$01                     ; B83A 8801
        STA    target_toggle            ; B83C b73369
        TSTA                            ; B83F 4d
        BNE    loc_B848                 ; B840 2606
loc_B842
        LDD    #p1_rec                  ; B842 cc1210  플레이어 1의 가운데
        STD    <<9,X                    ; B845 ed09
        RTS                             ; B847 39
loc_B848
        LDD    #p2_rec                  ; B848 cc12d0  플레이어 2의 가운데
        STD    <<9,X                    ; B84B ed09
        RTS                             ; B84D 39

* 출현 목록; 인덱스 stage_type, 그다음 stage_variant. 스테이지 종류 1과 3만 읽는다
spawn_list_table
        FDB    spawn_lists_h            ; B84E
        FDB    spawn_lists_v            ; B850
        FDB    spawn_lists_h            ; B852
        FDB    spawn_lists_h            ; B854
        FDB    spawn_lists_h            ; B856
        FDB    spawn_lists_h            ; B858

* 인덱스 stage_variant. 항목 1-4는 같다
spawn_lists_h
        FDB    spawn_list_h0            ; B85A
        FDB    spawn_list_h1            ; B85C
        FDB    spawn_list_h1            ; B85E
        FDB    spawn_list_h1            ; B860
        FDB    spawn_list_h1            ; B862

* 첫째 변형; 항목: 위치 + 쪽 / y / 종류 * 4 + 난이도; 256 픽셀마다 한 페이지
spawn_list_h0
        FCB    $E0,$60,$00              ; B864  페이지 0
        FCB    $F0,$60,$00              ; B867
        FCB    $00                      ; B86A
        FCB    $10,$60,$00              ; B86B  페이지 1
        FCB    $50,$60,$00              ; B86E
        FCB    $60,$60,$00              ; B871
        FCB    $80,$60,$01              ; B874
        FCB    $A8,$C8,$12              ; B877
        FCB    $C0,$C8,$13              ; B87A
        FCB    $C8,$60,$00              ; B87D
        FCB    $00                      ; B880
        FCB    $38,$60,$01              ; B881  페이지 2
        FCB    $50,$60,$03              ; B884
        FCB    $00                      ; B887
        FCB    $68,$60,$00              ; B888  페이지 3
        FCB    $70,$60,$00              ; B88B
        FCB    $78,$60,$02              ; B88E
        FCB    $98,$20,$00              ; B891
        FCB    $B8,$20,$00              ; B894
        FCB    $00                      ; B897
        FCB    $40,$C8,$0C              ; B898  페이지 4
        FCB    $48,$C8,$02              ; B89B
        FCB    $48,$60,$00              ; B89E
        FCB    $50,$C8,$01              ; B8A1
        FCB    $50,$60,$00              ; B8A4
        FCB    $60,$60,$3B              ; B8A7
        FCB    $80,$60,$38              ; B8AA
        FCB    $00                      ; B8AD
        FCB    $08,$60,$00              ; B8AE  페이지 5
        FCB    $20,$60,$02              ; B8B1
        FCB    $40,$60,$38              ; B8B4
        FCB    $C8,$20,$28              ; B8B7
        FCB    $00                      ; B8BA

* 둘째 변형; 항목: 위치 + 쪽 / y / 종류 * 4 + 난이도; 256 픽셀마다 한 페이지
spawn_list_h1
        FCB    $C0,$70,$20              ; B8BB  페이지 0
        FCB    $D0,$70,$00              ; B8BE
        FCB    $E0,$70,$00              ; B8C1
        FCB    $F0,$70,$00              ; B8C4
        FCB    $00                      ; B8C7
        FCB    $10,$70,$09              ; B8C8  페이지 1
        FCB    $30,$70,$01              ; B8CB
        FCB    $50,$70,$00              ; B8CE
        FCB    $80,$70,$01              ; B8D1
        FCB    $90,$70,$01              ; B8D4
        FCB    $F0,$70,$20              ; B8D7
        FCB    $00                      ; B8DA
        FCB    $30,$70,$09              ; B8DB  페이지 2
        FCB    $40,$30,$00              ; B8DE
        FCB    $80,$70,$0A              ; B8E1
        FCB    $80,$30,$2F              ; B8E4
        FCB    $A0,$70,$08              ; B8E7
        FCB    $00                      ; B8EA
        FCB    $68,$60,$0C              ; B8EB  페이지 3
        FCB    $90,$60,$01              ; B8EE
        FCB    $A0,$B0,$30              ; B8F1
        FCB    $B8,$60,$03              ; B8F4
        FCB    $E0,$B0,$30              ; B8F7
        FCB    $E0,$A0,$00              ; B8FA
        FCB    $F8,$A8,$1C              ; B8FD
        FCB    $00                      ; B900
        FCB    $40,$B0,$1D              ; B901  페이지 4
        FCB    $90,$70,$00              ; B904
        FCB    $B0,$A8,$1C              ; B907
        FCB    $00                      ; B90A
        FCB    $10,$70,$0D              ; B90B  페이지 5
        FCB    $20,$70,$00              ; B90E
        FCB    $50,$70,$05              ; B911
        FCB    $70,$70,$00              ; B914
        FCB    $A0,$70,$00              ; B917
        FCB    $00                      ; B91A
        FCB    $00,$70,$00              ; B91B  페이지 6: 보병 없음
        FCB    $00                      ; B91E
        FCB    $00,$70,$00              ; B91F  페이지 7: 보병 없음
        FCB    $00                      ; B922
        FCB    $60,$B0,$0E              ; B923  페이지 8
        FCB    $D0,$70,$30              ; B926
        FCB    $00                      ; B929
        FCB    $40,$B0,$31              ; B92A  페이지 9
        FCB    $60,$B0,$00              ; B92D
        FCB    $C0,$30,$0E              ; B930
        FCB    $C0,$B0,$00              ; B933
        FCB    $E0,$70,$2C              ; B936
        FCB    $00                      ; B939
        FCB    $60,$B0,$2D              ; B93A  페이지 10
        FCB    $80,$70,$02              ; B93D
        FCB    $80,$70,$00              ; B940
        FCB    $A0,$B0,$01              ; B943
        FCB    $E0,$70,$0E              ; B946
        FCB    $00                      ; B949
        FCB    $20,$70,$0A              ; B94A  페이지 11
        FCB    $40,$B0,$30              ; B94D
        FCB    $60,$B0,$01              ; B950
        FCB    $80,$B0,$00              ; B953
        FCB    $B0,$70,$00              ; B956
        FCB    $00                      ; B959
        FCB    $00,$70,$00              ; B95A  페이지 12: 보병 없음
        FCB    $00                      ; B95D
        FCB    $F8,$48,$00              ; B95E  페이지 13
        FCB    $00                      ; B961
        FCB    $70,$B0,$05              ; B962  페이지 14
        FCB    $A0,$B0,$07              ; B965
        FCB    $E0,$B0,$30              ; B968
        FCB    $00                      ; B96B
        FCB    $90,$B0,$0C              ; B96C  페이지 15
        FCB    $A0,$B0,$0F              ; B96F
        FCB    $C0,$B0,$50              ; B972
        FCB    $00                      ; B975
        FCB    $80,$B0,$08              ; B976  페이지 16
        FCB    $90,$70,$0D              ; B979
        FCB    $B0,$48,$00              ; B97C
        FCB    $B0,$B0,$00              ; B97F
        FCB    $F0,$B0,$2D              ; B982
        FCB    $00                      ; B985
        FCB    $20,$48,$08              ; B986  페이지 17
        FCB    $40,$B0,$51              ; B989
        FCB    $60,$48,$04              ; B98C
        FCB    $70,$48,$00              ; B98F
        FCB    $70,$B0,$54              ; B992
        FCB    $90,$B0,$08              ; B995
        FCB    $A0,$B0,$55              ; B998
        FCB    $C0,$B0,$30              ; B99B
        FCB    $00                      ; B99E
        FCB    $00,$70,$00              ; B99F  페이지 18: 보병 없음
        FCB    $00                      ; B9A2
        FCB    $00,$70,$00              ; B9A3  페이지 19: 보병 없음
        FCB    $00                      ; B9A6
        FCB    $00,$70,$00              ; B9A7  페이지 20: 보병 없음
        FCB    $00                      ; B9AA
        FCB    $00,$70,$00              ; B9AB  페이지 21: 보병 없음
        FCB    $00                      ; B9AE
        FCB    $00,$70,$00              ; B9AF  페이지 22: 보병 없음
        FCB    $00                      ; B9B2
        FCB    $00,$60,$00              ; B9B3  페이지 23: 보병 없음
        FCB    $00                      ; B9B6

* 새 보병을 만든다, 스테이지 종류별
spawn_update
        LDU    #spawn_update_table      ; B9B7 ceb9bf
        LDA    <stage_type              ; B9BA 96d4
        LSLA                            ; B9BC 48
        JMP    [A,U]                    ; B9BD 6ed6

* 인덱스 = stage_type
spawn_update_table
        FDB    spawn_type0              ; B9BF
        FDB    spawn_vertical           ; B9C1
        FDB    spawn_none               ; B9C3
        FDB    spawn_horizontal         ; B9C5
        FDB    spawn_none               ; B9C7
        FDB    spawn_corridor           ; B9C9

* 스테이지 종류 0, 둘째 변형만(스테이지 5): 싸움 내내 양쪽에서 종류 $20 과 $21 보병이 달려온다
spawn_type0
        LDA    <stage_variant           ; B9CB 96e4
        BEQ    loc_B9EE                 ; B9CD 271f  이 종류의 둘째 스테이지에서만
        LDA    boss_dead                ; B9CF b63b2d  스테이지를 이겼음
        BNE    loc_B9EE                 ; B9D2 261a
        LDA    spawning_off             ; B9D4 b63b62  출현이 꺼짐
        BNE    loc_B9EE                 ; B9D7 2615
        LDX    #spawn_points            ; B9D9 8e33a0  왼쪽 출현 지점
        BSR    spawn_type0_side         ; B9DC 8d03
        LDX    #spawn_points_right      ; B9DE 8e3430  오른쪽 출현 지점

spawn_type0_side
        LDA    #$04                     ; B9E1 8604  출현 지점 4개
        STA    <tmp55                   ; B9E3 9755
loc_B9E5
        BSR    spawn_type0_point        ; B9E5 8d08
        LEAX   <$18,X                   ; B9E7 308818
        DEC    <tmp55                   ; B9EA 0a55
        BNE    loc_B9E5                 ; B9EC 26f7
loc_B9EE
        RTS                             ; B9EE 39

spawn_type0_point
        LDA    <frame_count             ; B9EF 9618  타이머는 두 프레임마다 센다
        ANDA   #$01                     ; B9F1 8401
        BEQ    loc_BA63                 ; B9F3 276e
        DEC    <<5,X                    ; B9F5 6a05  아직 아님
        BNE    loc_BA63                 ; B9F7 266a
        LDU    #spawn_type0_intervals   ; B9F9 ceba0f  유형과 랭크별 간격
        LDA    <<4,X                    ; B9FC a604  출현 지점의 유형
        LSLA                            ; B9FE 48
        LDU    A,U                      ; B9FF eec6
        LDB    <rank                    ; BA01 d690  랭크 / 2
        LSRB                            ; BA03 54
        LDA    B,U                      ; BA04 a6c5
        STA    <<5,X                    ; BA06 a705  이 지점의 다음 보병
        BSR    spawn_type0_pick         ; BA08 8d23  B = 종류
        LDA    #$0A                     ; BA0A 860a  기록 10개
        BSR    spawn_foe                ; BA0C 8d6f
        RTS                             ; BA0E 39

* 출현 지점의 인덱스 +4 -> 랭크 / 2 별 간격, 2프레임 단위
spawn_type0_intervals
        FDB    spawn_type0_interval0    ; BA0F
        FDB    spawn_type0_interval1    ; BA11
        FDB    spawn_type0_interval2    ; BA13
spawn_type0_interval0
        FCB    $A0,$90,$88,$80,$78,$70,$68,$60 ; BA15
spawn_type0_interval1
        FCB    $F0,$E0,$D0,$C0,$B0,$A0,$98,$80 ; BA1D
spawn_type0_interval2
        FCB    $D0,$C8,$C0,$B8,$B0,$A8,$A0,$98 ; BA25

* 출력: B = 보병 종류, 유형 0 지점은 $21 (3발), 나머지는 $20 (뛰어내림)
spawn_type0_pick
        LDB    #$20                     ; BA2D c620
        LDA    <<4,X                    ; BA2F a604
        BNE    loc_BA35                 ; BA31 2602
        LDB    #$21                     ; BA33 c621
loc_BA35
        RTS                             ; BA35 39

* 스테이지 종류 2와 4: 할 일 없음
spawn_none
        RTS                             ; BA36 39

* 통로 스테이지: 벽이 닫혀 있는 동안 두 문에서 보병이 나온다
spawn_corridor
        LDA    <fight_lock              ; BA37 96e3
        BEQ    loc_BA50                 ; BA39 2715  벽이 열림: 아무도 나오지 않는다
        LDA    spawning_off             ; BA3B b63b62  출현이 꺼짐
        BNE    loc_BA50                 ; BA3E 2610
        LDX    #spawn_points            ; BA40 8e33a0  문 두 개
        LDA    #$02                     ; BA43 8602
        STA    <tmp55                   ; BA45 9755
loc_BA47
        BSR    spawn_corridor_door      ; BA47 8d08
        LEAX   <$18,X                   ; BA49 308818
        DEC    <tmp55                   ; BA4C 0a55
        BNE    loc_BA47                 ; BA4E 26f7
loc_BA50
        RTS                             ; BA50 39

spawn_corridor_door
        LDA    <frame_count             ; BA51 9618  두 프레임마다
        ANDA   #$01                     ; BA53 8401
        BEQ    loc_BA63                 ; BA55 270c
        DEC    <<5,X                    ; BA57 6a05  문 타이머
        BNE    loc_BA63                 ; BA59 2608
        LDA    #$50                     ; BA5B 8650  다음 것까지 160 프레임
        STA    <<5,X                    ; BA5D a705
        BSR    spawn_corridor_pick      ; BA5F 8d03  B = 종류
        BSR    spawn_foe_of_8           ; BA61 8d18
loc_BA63
        RTS                             ; BA63 39

* 출력: B = 다음 종류, 0-7 차례로. 종류 5는 핵이 있는 방마다 한 번만(C972 가 플래그를 지움), 그 뒤에는 대신 6
spawn_corridor_pick
        INC    spawn_points             ; BA64 7c33a0  카운터는 첫 출현 지점의 바이트 0에 있다
        LDB    spawn_points             ; BA67 f633a0
        ANDB   #$07                     ; BA6A c407
        CMPB   #$05                     ; BA6C c105  특별한 보병
        BNE    loc_BA7A                 ; BA6E 260a
        LDA    corridor_type5_done      ; BA70 b6336f  이미 내보냈나?
        BNE    loc_BA79                 ; BA73 2604
        INC    corridor_type5_done      ; BA75 7c336f  지금 내보냄
        RTS                             ; BA78 39
loc_BA79
        INCB                            ; BA79 5c  5 대신 6
loc_BA7A
        RTS                             ; BA7A 39

* spawn_foe 와 같고 통로 스테이지의 기록 8개를 쓴다
spawn_foe_of_8
        LDA    #$08                     ; BA7B 8608

* 출현 지점 X에 보병을 만든다. 입력: A = 시도할 기록 수, B = 종류
spawn_foe
        LDU    #soldiers                ; BA7D ce1660
        STA    <tmp54                   ; BA80 9754
loc_BA82
        LDA    <<-$10,U                 ; BA82 a650
        BNE    loc_BAB1                 ; BA84 262b  사용 중
        STB    <<-$0F,U                 ; BA86 e751  유형
        PSHS   X                        ; BA88 3410
        TFR    U,X                      ; BA8A 1f31
        JSR    foe_choose_target        ; BA8C bdb82d  표적 플레이어를 고른다
        PULS   X                        ; BA8F 3510
        LDA    <<-$0C,X                 ; BA91 a614  출현 지점의 위치
        LDB    <<-$0A,X                 ; BA93 e616
        STA    <<-$0C,U                 ; BA95 a754
        STB    <<-$0A,U                 ; BA97 e756
        LDD    #$C100                   ; BA99 ccc100  상태 바이트 $C1: 보임, 맞을 수 있음; 상태 0
        STA    <<-$10,U                 ; BA9C a750
        STB    <<-$0E,U                 ; BA9E e752
        STB    <<-$0D,U                 ; BAA0 e753
        INCB                            ; BAA2 5c  내구력 1
        STB    <$2E,U                   ; BAA3 e7c82e
        LDB    #$80                     ; BAA6 c680  오른쪽
        LDA    <<-3,X                   ; BAA8 a61d  출현 지점의 방향
        BMI    loc_BAAE                 ; BAAA 2b02
        LDB    #$04                     ; BAAC c604  왼쪽
loc_BAAE
        STB    <<-3,U                   ; BAAE e75d
        RTS                             ; BAB0 39
loc_BAB1
        LEAU   <$48,U                   ; BAB1 33c848  다음 기록
        DEC    <tmp54                   ; BAB4 0a54
        BNE    loc_BA82                 ; BAB6 26ca
        RTS                             ; BAB8 39  빈 기록 없음; 플레이에서 관찰되지 않음

* 스테이지 종류 3: 목록의 보병, 출현 지점의 보병, 큰 물체
spawn_horizontal
        LDA    <auto_scroll             ; BAB9 96e5  자동 스크롤 중: 새 보병 없음
        BNE    loc_BACB                 ; BABB 260e
        LDX    #soldiers                ; BABD 8e1660  보병 기록 10 개
        LDB    #$0A                     ; BAC0 c60a
        JSR    spawn_from_list_h        ; BAC2 bdb7aa
        JSR    spawn_h_points           ; BAC5 bdbacc
        JSR    big_obj_trigger          ; BAC8 bdbbf3
loc_BACB
        RTS                             ; BACB 39

spawn_h_points
        LDA    spawning_off             ; BACC b63b62  출현이 꺼짐
        BNE    loc_BACB                 ; BACF 26fa
        LDA    boss_obj                 ; BAD1 b61d40  큰 물체가 있는 동안은 안 함
        BNE    loc_BACB                 ; BAD4 26f5
        BSR    spawn_h_left             ; BAD6 8d03  왼쪽, 다음에 오른쪽
        JMP    spawn_h_right            ; BAD8 7ebbcb

spawn_h_left
        CLR    <tmp59                   ; BADB 0f59  쪽 0 = 왼쪽
        LDX    #spawn_points            ; BADD 8e33a0

* 입력: X = 출현 지점 4개 중 첫째, tmp59 = 쪽
spawn_h_side
        LDA    #$04                     ; BAE0 8604
        STA    <tmp55                   ; BAE2 9755
loc_BAE4
        BSR    spawn_point_ready        ; BAE4 8d10  때가 됐고 거기 바닥이 있나?
        BCC    loc_BAEE                 ; BAE6 2406
        BSR    spawn_h_set_timer        ; BAE8 8d32  다음 간격
        BSR    spawn_h_pick             ; BAEA 8d5b  B = 종류
        BSR    foe_new                  ; BAEC 8d70  보병을 만든다
loc_BAEE
        LEAX   <$18,X                   ; BAEE 308818  다음 지점
        DEC    <tmp55                   ; BAF1 0a55
        BNE    loc_BAE4                 ; BAF3 26ef
        RTS                             ; BAF5 39

* 출력: 캐리 1 = 출현 지점 X의 타이머가 다 됐고 그 8픽셀 안쪽에 바닥이 있다
spawn_point_ready
        LDA    <frame_count             ; BAF6 9618  타이머는 네 프레임마다 센다
        ANDA   #$03                     ; BAF8 8403
        BNE    loc_BB1A                 ; BAFA 261e
        DEC    <<5,X                    ; BAFC 6a05  아직 아님
        BNE    loc_BB1A                 ; BAFE 261a
        LDA    #$08                     ; BB00 8608  안쪽으로 8픽셀
        TST    <tmp59                   ; BB02 0d59  오른쪽: 반대 방향
        BEQ    loc_BB07                 ; BB04 2701
        NEGA                            ; BB06 40
loc_BB07
        ADDA   <<-$0C,X                 ; BB07 ab14
        LDB    <<-$0A,X                 ; BB09 e616
        JSR    map_type_at              ; BB0B bdc5a5  이 점의 맵 코드
        CMPA   #$01                     ; BB0E 8101  1 또는 6 = 바닥
        BEQ    loc_BB16                 ; BB10 2704
        CMPA   #$06                     ; BB12 8106
        BNE    loc_BB18                 ; BB14 2602
loc_BB16
        COMA                            ; BB16 43  준비됨
        RTS                             ; BB17 39
loc_BB18
        INC    <<5,X                    ; BB18 6c05  바닥 없음: 4프레임 뒤 다시 시도
loc_BB1A
        CLRA                            ; BB1A 4f
        RTS                             ; BB1B 39

* 출현 지점 X의 다음 간격, 쪽과 랭크별
spawn_h_set_timer
        LDB    <tmp59                   ; BB1C d659
        BNE    loc_BB2B                 ; BB1E 260b  오른쪽
        LDU    #spawn_h_interval_left   ; BB20 cebb37
loc_BB23
        LDA    <rank                    ; BB23 9690  랭크 / 2
        LSRA                            ; BB25 44
        LDA    A,U                      ; BB26 a6c6
        STA    <<5,X                    ; BB28 a705  4 프레임 단위
        RTS                             ; BB2A 39
loc_BB2B
        LDU    #spawn_h_interval_right  ; BB2B cebb3f
        LDB    <fight_lock              ; BB2E d6e3  마지막 싸움 동안:
        BEQ    loc_BB23                 ; BB30 27f1
        LDA    #$60                     ; BB32 8660  일정하게 384 프레임
        STA    <<5,X                    ; BB34 a705
        RTS                             ; BB36 39

* 인덱스 랭크 / 2, 4프레임 단위
spawn_h_interval_left
        FCB    $58,$50,$4C,$48,$43,$3C,$36,$30 ; BB37
spawn_h_interval_right
        FCB    $A8,$A0,$98,$90,$88,$80,$68,$60 ; BB3F

* 출력: B = 종류. 오른쪽과 첫째 변형은 항상 0; 아니면 1, 2, 0, 0 차례로
spawn_h_pick
        LDA    <tmp59                   ; BB47 9659
        BNE    loc_BB5B                 ; BB49 2610  오른쪽
        LDA    <stage_variant           ; BB4B 96e4  첫째 변형
        BEQ    loc_BB5B                 ; BB4D 270c
        INC    spawn_type_count         ; BB4F 7c34c8
        LDB    spawn_type_count         ; BB52 f634c8
        ANDB   #$03                     ; BB55 c403  카운트 0-3
        CMPB   #$03                     ; BB57 c103
        BNE    loc_BB5D                 ; BB59 2602  3은 0으로 친다
loc_BB5B
        LDB    #$00                     ; BB5B c600
loc_BB5D
        RTS                             ; BB5D 39

* X의 8픽셀 왼쪽, 32 위에 보병을 만든다. 입력: B = 종류, tmp59 = 쪽. 출력: 캐리 1이고 U = 기록, 또는 캐리 0
foe_new LDU    #soldiers                ; BB5E ce1660
        PSHS   B                        ; BB61 3404
        LDA    #$0A                     ; BB63 860a
        LDB    <stage_type              ; BB65 d6d4  기록 10개
        CMPB   #$01                     ; BB67 c101
        BNE    loc_BB75                 ; BB69 260a  세로 스테이지가 아님
        LDA    #$04                     ; BB6B 8604  세로 스테이지: 최고 랭크에서 보병 4명
        LDB    <rank                    ; BB6D d690
        CMPB   #$0F                     ; BB6F c10f
        BEQ    loc_BB75                 ; BB71 2702
        LDA    #$03                     ; BB73 8603  그 밖에는 3명
loc_BB75
        STA    <tmp54                   ; BB75 9754
        PULS   B                        ; BB77 3504
loc_BB79
        LDA    <<-$10,U                 ; BB79 a650  사용 중
        BNE    loc_BBBA                 ; BB7B 263d
        STB    <<-$0F,U                 ; BB7D e751  유형
        PSHS   X                        ; BB7F 3410
        TFR    U,X                      ; BB81 1f31
        JSR    foe_choose_target        ; BB83 bdb82d  표적 플레이어를 고른다
        PULS   X                        ; BB86 3510
        LDA    <<-$0C,X                 ; BB88 a614  보병의 발을 바닥 점에 맞춘다
        SUBA   #$08                     ; BB8A 8008
        LDB    <<-$0A,X                 ; BB8C e616
        SUBB   #$20                     ; BB8E c020
        STA    <<-$0C,U                 ; BB90 a754
        STB    <<-$0A,U                 ; BB92 e756
        CLR    <<-3,U                   ; BB94 6f5d  방향 왼쪽
        LDA    <tmp59                   ; BB96 9659
        BNE    loc_BBAC                 ; BB98 2612  오른쪽
        LDB    #$80                     ; BB9A c680  버그: 왼쪽, 오른쪽으로 달림. 그런데 이것이 BBA1 에 필요한 B, 곧 보병의 높이를 덮어쓴다
        STB    <<-3,U                   ; BB9C e75d
        LDY    <<9,U                    ; BB9E 10ae49  그 표적
        SUBB   <<-$0A,Y                 ; BBA1 e036  의도: 표적이 보병과 비슷한 높이인가? BB9A 때문에 상수 $80 과 비교된다: 보병이 어디 있든 표적이 $70-$90 에 있어야 한다
        ADDB   #$10                     ; BBA3 cb10
        CMPB   #$21                     ; BBA5 c121  16 픽셀 이내
        BCS    loc_BBAC                 ; BBA7 2503
        CLRB                            ; BBA9 5f  아니오: 종류 0, 쏘지 않는다
        STB    <<-$0F,U                 ; BBAA e751
loc_BBAC
        LDD    #$0100                   ; BBAC cc0100  내구력 1, 상태 바이트 1: 아직 보이지 않음
        STA    <$2E,U                   ; BBAF a7c82e
        BSR    foe_set_status_u         ; BBB2 8d0f
        STB    <<-$0E,U                 ; BBB4 e752  상태와 하위 상태 0
        STB    <<-$0D,U                 ; BBB6 e753
        COMB                            ; BBB8 53  만들었음
        RTS                             ; BBB9 39
loc_BBBA
        LEAU   <$48,U                   ; BBBA 33c848  다음 기록
        DEC    <tmp54                   ; BBBD 0a54
        BNE    loc_BB79                 ; BBBF 26b8
        CLRB                            ; BBC1 5f  빈 것 없음
        RTS                             ; BBC2 39

* 보병 U의 세 부분에 상태 바이트 A
foe_set_status_u
        STA    <<-$10,U                 ; BBC3 a750
        STA    <<8,U                    ; BBC5 a748
        STA    <$20,U                   ; BBC7 a7c820
loc_BBCA
        RTS                             ; BBCA 39

* 오른쪽: 첫째 변형은 난이도 6이거나 $2D 시간 단위 뒤에만; 둘째 변형은 구간 1과 2에서는 안 나옴
spawn_h_right
        LDA    <stage_variant           ; BBCB 96e4
        BNE    loc_BBE5                 ; BBCD 2616  둘째 변형
        LDA    <stage_time              ; BBCF 9619
        CMPA   #$2D                     ; BBD1 812d  $2D * 256 프레임, 약 3분
        BCC    loc_BBDB                 ; BBD3 2406
        LDA    <difficulty              ; BBD5 964c
        CMPA   #$04                     ; BBD7 8104  난이도 6만
        BLS    loc_BBCA                 ; BBD9 23ef
loc_BBDB
        LDA    #$01                     ; BBDB 8601  쪽 1 = 오른쪽
        STA    <tmp59                   ; BBDD 9759
        LDX    #spawn_points_right      ; BBDF 8e3430
        JMP    spawn_h_side             ; BBE2 7ebae0
loc_BBE5
        LDA    stage6_section           ; BBE5 b63b63  스테이지의 구간(팔레트 변경 횟수)
        DECA                            ; BBE8 4a
        CMPA   #$01                     ; BBE9 8101  구간 1과 2: 이쪽에서는 아무도 안 나옴
        BLS    loc_BBCA                 ; BBEB 23dd
        LDA    boss_obj                 ; BBED b61d40  큰 물체가 있는 동안은 안 함
        BEQ    loc_BBDB                 ; BBF0 27e9
        RTS                             ; BBF2 39

* 스테이지 종류 3의 둘째 변형: 스테이지의 세 위치에서 큰 물체를 시작한다
big_obj_trigger
        LDA    <stage_variant           ; BBF3 96e4
        BEQ    loc_BC2A                 ; BBF5 2733
        LDA    boss_obj                 ; BBF7 b61d40  이미 하나 있음
        BNE    loc_BC2A                 ; BBFA 262e
        LDU    #big_obj_list            ; BBFC cebc2b
        LDA    big_obj_index            ; BBFF b634b8  다음 항목
        LSLA                            ; BC02 48  항목당 4바이트
        LSLA                            ; BC03 48
        LEAU   A,U                      ; BC04 33c6
        LDD    <scroll_y_dist           ; BC06 dcb0  스크롤 위치
        SUBD   ,U                       ; BC08 a3c4
        ADDD   #$0003                   ; BC0A c30003
        CMPD   #$0007                   ; BC0D 10830007  3 픽셀 이내
        BHI    loc_BC2A                 ; BC11 2217
        INC    big_obj_index            ; BC13 7c34b8  다음번에는 다음 항목
        LDA    big_obj_index            ; BC16 b634b8
        CMPA   #$03                     ; BC19 8103  셋째 다음은 다시 첫째
        BCS    loc_BC20                 ; BC1B 2503
        CLR    big_obj_index            ; BC1D 7f34b8
loc_BC20
        LDA    <<2,U                    ; BC20 a642  그 유형
        STA    boss_variant             ; BC22 b71d89
        LDA    #$01                     ; BC25 8601  상태 바이트 1; 나머지는 뱅크 6이 한다
        STA    boss_obj                 ; BC27 b71d40
loc_BC2A
        RTS                             ; BC2A 39

* 항목 3개: 스크롤 위치(워드), 유형 0-2, 쓰이지 않는 바이트
big_obj_list
        FDB    $01A0                    ; BC2B
        FCB    $01,$00                  ; BC2D
        FDB    $0800                    ; BC2F
        FCB    $00,$00                  ; BC31
        FDB    $0CA0                    ; BC33
        FCB    $02,$00                  ; BC35

* 스테이지 종류 1: 화면이 스크롤되는 동안 맵에서 출현 지점을 찾는다
spawn_vertical
        BSR    spawn_v_find_points      ; BC37 8d07  새 출현 지점
        BSR    spawn_v_move_points      ; BC39 8d4c  출현 지점을 화면과 함께 옮긴다
        BSR    spawn_from_list_v        ; BC3B 8d68  목록의 보병
        JMP    spawn_v_points           ; BC3D 7ebd39  출현 지점의 보병

* 8픽셀 스크롤 뒤: 왼쪽이나 오른쪽 경계에 바닥이 있나? 있으면 출현 지점을 만든다
spawn_v_find_points
        LDA    spawn_row_new            ; BC40 b6341f  새 줄이 들어왔을 때만
        BEQ    loc_BC86                 ; BC43 2741
        CLR    spawn_row_new            ; BC45 7f341f
        LDD    #$1332                   ; BC48 cc1332  왼쪽 경계: x = $13, y = $32
        JSR    map_type_at              ; BC4B bdc5a5
        CMPA   #$01                     ; BC4E 8101  1 = 바닥
        BNE    loc_BC5E                 ; BC50 260c
        LDX    #spawn_points            ; BC52 8e33a0  왼쪽 묶음
        LDA    #$04                     ; BC55 8604
        STA    <tmp54                   ; BC57 9754
        LDD    #$0A32                   ; BC59 cc0a32  새 지점의 위치
        BSR    spawn_v_add_point        ; BC5C 8d14
loc_BC5E
        LDD    #$EA32                   ; BC5E ccea32  오른쪽 경계: x = $EA, y = $32
        JSR    map_type_at              ; BC61 bdc5a5
        CMPA   #$01                     ; BC64 8101
        BNE    loc_BC86                 ; BC66 261e
        LDX    #spawn_points_right      ; BC68 8e3430  오른쪽 묶음
        LDA    #$04                     ; BC6B 8604
        STA    <tmp54                   ; BC6D 9754
        LDD    #$F412                   ; BC6F ccf412  버그: y = $12. 양쪽 모두 y = $32 를 검사하는데 왼쪽은 $32 다. 지점 아래에 바닥이 없어 스테이지 3에서는 이쪽에서 보병이 거의 나오지 않는다(42-91 대 0-9)

* 입력: X = 묶음의 첫 출현 지점, A = x, B = y, tmp54 = 시도할 기록 수
spawn_v_add_point
        TST    <<-$10,X                 ; BC72 6d10  비었나?
        BNE    loc_BC7F                 ; BC74 2609
        STA    <<-$0C,X                 ; BC76 a714
        STB    <<-$0A,X                 ; BC78 e716
        LDA    #$01                     ; BC7A 8601  이제 사용 중
        STA    <<-$10,X                 ; BC7C a710
        RTS                             ; BC7E 39
loc_BC7F
        LEAX   <$18,X                   ; BC7F 308818  다음 기록
        DEC    <tmp54                   ; BC82 0a54
        BNE    spawn_v_add_point        ; BC84 26ec
loc_BC86
        RTS                             ; BC86 39

* 출현 지점 12 개를 스크롤하고, 화면 아래로 벗어난 것을 비운다
spawn_v_move_points
        LDX    #spawn_points            ; BC87 8e33a0
        LDA    #$0C                     ; BC8A 860c  기록 12개
        STA    <tmp54                   ; BC8C 9754
loc_BC8E
        LDB    <<-$10,X                 ; BC8E e610  사용 중인가?
        BEQ    loc_BC9D                 ; BC90 270b
        JSR    obj_follow_scroll        ; BC92 bda140  스크롤을 따라간다
        LDA    <<-$0A,X                 ; BC95 a616
        CMPA   #$E6                     ; BC97 81e6  아래쪽 끝
        BCS    loc_BC9D                 ; BC99 2502
        CLR    <<-$10,X                 ; BC9B 6f10
loc_BC9D
        LEAX   <$18,X                   ; BC9D 308818  다음 지점
        DEC    <tmp54                   ; BCA0 0a54
        BNE    loc_BC8E                 ; BCA2 26ea
loc_BCA4
        RTS                             ; BCA4 39

* 세로 스테이지: spawn_from_list_h 와 같지만 목록의 위치가 스크롤 높이이고 바이트 1이 x다
spawn_from_list_v
        LDX    #soldiers                ; BCA5 8e1660
        LDB    #$05                     ; BCA8 c605  앞의 보병 기록 5개만
        LDU    spawn_list_ptr           ; BCAA fe3320
        STB    <tmp54                   ; BCAD d754
        LDD    <scroll_x_dist           ; BCAF dcb4  화면의 위치
        STD    <tmp55                   ; BCB1 dd55
        LDA    spawn_list_page          ; BCB3 b63322  항목의 위치
        LDB    ,U                       ; BCB6 e6c4
        ANDB   #$F8                     ; BCB8 c4f8
        STD    spawn_entry_pos          ; BCBA fd3350
        CMPD   <scroll_x_dist           ; BCBD 1093b4  도달했나?
        BHI    loc_BCA4                 ; BCC0 22e2
loc_BCC2
        LDB    ,U                       ; BCC2 e6c4  빈 페이지
        BEQ    loc_BD18                 ; BCC4 2752
        LDB    <<2,U                    ; BCC6 e642  항목에 필요한 난이도
        ANDB   #$03                     ; BCC8 c403
        LSLB                            ; BCCA 58
        CMPB   <difficulty              ; BCCB d14c
        BHI    loc_BD18                 ; BCCD 2249  이 설정에는 너무 어려움
        LDB    <<-$10,X                 ; BCCF e610  이 기록이 비었나?
        BNE    loc_BD30                 ; BCD1 265d
        JSR    foe_choose_target        ; BCD3 bdb82d  표적 플레이어를 고른다
        LDD    <tmp55                   ; BCD6 dc55
        SUBD   spawn_entry_pos          ; BCD8 b33350  얼마나 늦었는지
        SUBB   #$18                     ; BCDB c018  화면보다 24 픽셀 위
        STB    <<-$0A,X                 ; BCDD e716
        LDA    #$01                     ; BCDF 8601  아직 위쪽: y 비트 8을 켠다
        CMPB   #$D0                     ; BCE1 c1d0
        BHI    loc_BCE6                 ; BCE3 2201
        CLRA                            ; BCE5 4f  화면 안
loc_BCE6
        STA    <<3,X                    ; BCE6 a703  세 부분에
        STA    <$1B,X                   ; BCE8 a7881b
        STA    <$33,X                   ; BCEB a78833
        LDD    #$0100                   ; BCEE cc0100  내구력 1, 상태 바이트 1: 아직 보이지 않음
        STA    <$2E,X                   ; BCF1 a7882e
        JSR    foe_set_status           ; BCF4 bda413
        STB    <<-$0E,X                 ; BCF7 e712  상태와 하위 상태 0
        STB    <<-$0D,X                 ; BCF9 e713
        LDB    #$80                     ; BCFB c680  방향 오른쪽
        STB    <<-3,X                   ; BCFD e71d
        LDD    <<1,U                    ; BCFF ec41  A = x, B = 종류와 난이도
        ANDA   #$F8                     ; BD01 84f8
        STA    <<-$0C,X                 ; BD03 a714
        LSRB                            ; BD05 54
        LSRB                            ; BD06 54
        STB    <<-$0F,X                 ; BD07 e711  b2-7 = 종류
        LDA    ,U                       ; BD09 a6c4
        LSRA                            ; BD0B 44  b0: 다른 유형
        BCC    loc_BD18                 ; BD0C 240a
        LDA    <<-$0A,X                 ; BD0E a616
        SUBA   #$08                     ; BD10 8008  8 픽셀 더 높음
        STA    <<-$0A,X                 ; BD12 a716
        LDA    #$04                     ; BD14 8604  방향 왼쪽
        STA    <<-3,X                   ; BD16 a71d
loc_BD18
        LEAU   <<3,U                    ; BD18 3343  다음 항목
        LDA    ,U                       ; BD1A a6c4
        BEQ    loc_BD27                 ; BD1C 2709  페이지 끝
        CMPA   <<-3,U                   ; BD1E a15d  같은 위치: 이 프레임에 보병 하나 더
        BNE    loc_BD2C                 ; BD20 260a
        STU    spawn_list_ptr           ; BD22 ff3320
        BRA    loc_BD30                 ; BD25 2009
loc_BD27
        INC    spawn_list_page          ; BD27 7c3322  다음 페이지
        LEAU   <<1,U                    ; BD2A 3341
loc_BD2C
        STU    spawn_list_ptr           ; BD2C ff3320
        RTS                             ; BD2F 39
loc_BD30
        LEAX   <$48,X                   ; BD30 308848  다음 기록
        DEC    <tmp54                   ; BD33 0a54
        BNE    loc_BCC2                 ; BD35 268b
        BRA    loc_BD18                 ; BD37 20df  남은 기록 없음: 이 항목은 잃는다
spawn_v_points
        LDA    spawning_off             ; BD39 b63b62  출현이 꺼짐
        BNE    loc_BD6C                 ; BD3C 262e
        BSR    spawn_v_left             ; BD3E 8d03  왼쪽, 다음에 오른쪽
        JMP    spawn_v_right            ; BD40 7ebda2

spawn_v_left
        CLR    <tmp59                   ; BD43 0f59  쪽 0 = 왼쪽
        LDX    #spawn_points            ; BD45 8e33a0
spawn_v_side
        LDA    #$05                     ; BD48 8605  출현 지점 5개(여섯째는 여기서 쓰이지 않는다)
        STA    <tmp55                   ; BD4A 9755
loc_BD4C
        LDA    <<-$10,X                 ; BD4C a610  사용 중인가?
        BEQ    loc_BD65                 ; BD4E 2715
        JSR    spawn_point_ready        ; BD50 bdbaf6  때가 됐고 거기 바닥이 있나?
        BCC    loc_BD65                 ; BD53 2410
        PSHS   U                        ; BD55 3440
        BSR    spawn_v_set_timer        ; BD57 8d14  다음 간격
        PULS   U                        ; BD59 3540
        BSR    spawn_v_get_x            ; BD5B 8d41  B는 아래에서 덮어쓴다
        JSR    foe_new                  ; BD5D bdbb5e  보병을 만든다
        BCC    loc_BD65                 ; BD60 2403
        CLRB                            ; BD62 5f  항상 종류 0
        STB    <<-$0F,U                 ; BD63 e751
loc_BD65
        LEAX   <$18,X                   ; BD65 308818  다음 지점
        DEC    <tmp55                   ; BD68 0a55
        BNE    loc_BD4C                 ; BD6A 26e0
loc_BD6C
        RTS                             ; BD6C 39

* 출현 지점 X의 다음 간격; 4프레임 단위
spawn_v_set_timer
        LDB    <fight_lock              ; BD6D d6e3
        BNE    loc_BD7C                 ; BD6F 260b  마지막 싸움 동안은 다른 간격
loc_BD71
        LDU    #spawn_v_intervals       ; BD71 cebd96
        LDA    <rank                    ; BD74 9690  랭크 / 2
        LSRA                            ; BD76 44
        LDA    A,U                      ; BD77 a6c6
        STA    <<5,X                    ; BD79 a705
        RTS                             ; BD7B 39
loc_BD7C
        LDB    <<-$0C,X                 ; BD7C e614  오른쪽
        BMI    loc_BD8B                 ; BD7E 2b0b
        LDB    p1_shot1_pos_h           ; BD80 f61384  플레이어 1 첫 탄의 x, b0 을 난수 비트로
        LSRB                            ; BD83 54
        BCC    loc_BD71                 ; BD84 24eb
        LDA    #$10                     ; BD86 8610  64프레임
        STA    <<5,X                    ; BD88 a705
        RTS                             ; BD8A 39
loc_BD8B
        LDB    <frame_count             ; BD8B d618  오른쪽: 항상 이쪽으로 간다. spawn_point_ready 가 이 비트들이 0인 프레임만 통과시킨다
        ANDB   #$03                     ; BD8D c403
        BNE    loc_BD71                 ; BD8F 26e0
        LDA    #$18                     ; BD91 8618  96프레임
        STA    <<5,X                    ; BD93 a705
        RTS                             ; BD95 39

* 인덱스 랭크 / 2, 4프레임 단위
spawn_v_intervals
        FCB    $60,$58,$50,$48,$40,$38,$30,$28 ; BD96

* 쓰이지 않는 결과: B = 플레이어 1의 x. foe_new 가 종류로 받지만 호출한 쪽이 나중에 종류를 지운다
spawn_v_get_x
        LDB    p1_pos_h                 ; BD9E f61204
        RTS                             ; BDA1 39
spawn_v_right
        LDA    #$01                     ; BDA2 8601  쪽 1 = 오른쪽
        STA    <tmp59                   ; BDA4 9759
        LDX    #spawn_points_right      ; BDA6 8e3430  오른쪽 묶음
        JMP    spawn_v_side             ; BDA9 7ebd48

* 인덱스 stage_variant, 모두 같은 목록
spawn_lists_v
        FDB    spawn_list_v             ; BDAC
        FDB    spawn_list_v             ; BDAE
        FDB    spawn_list_v             ; BDB0
        FDB    spawn_list_v             ; BDB2
        FDB    spawn_list_v             ; BDB4

* 세로 스테이지; 바이트 1이 x; 항목: 위치 + 쪽 / x / 종류 * 4 + 난이도; 256 픽셀마다 한 페이지
spawn_list_v
        FCB    $E6,$20,$0C              ; BDB6  페이지 0
        FCB    $E6,$50,$0E              ; BDB9
        FCB    $E6,$80,$0C              ; BDBC
        FCB    $00                      ; BDBF
        FCB    $58,$80,$44              ; BDC0  페이지 1
        FCB    $B8,$20,$0D              ; BDC3
        FCB    $00                      ; BDC6
        FCB    $D0,$30,$0D              ; BDC7  페이지 2
        FCB    $F0,$78,$44              ; BDCA
        FCB    $00                      ; BDCD
        FCB    $A8,$28,$0E              ; BDCE  페이지 3
        FCB    $D8,$B0,$0C              ; BDD1
        FCB    $00                      ; BDD4
        FCB    $00,$50,$00              ; BDD5  페이지 4: 보병 없음
        FCB    $00                      ; BDD8
        FCB    $00,$50,$00              ; BDD9  페이지 5: 보병 없음
        FCB    $00                      ; BDDC
