* bank0_aim_collision - 시작 주소 $74F7, 뱅크 0
* 조준 각도와 속도 계산, 물체 사이의 충돌 판정.

* 한 점에서 다른 점으로의 방향과 속도.
* 입력: A,B = 자기 위치(-$0C, -$0A), U = 표적, 같은 순서. X는 보존.
* 출력: aim_angle: 0 = 모니터 왼쪽(-$0C 에서 +), $40 = 위, $80 = 오른쪽, $C0 = 아래; aim_speed $3334 (기록 -2용), $3336 (기록 0용): 프레임당 약 1.5픽셀, 부호 있는 8.8.
aim_velocity
        PSHS   X                        ; 74F7 3410  매개변수는 작업 영역으로
        LDX    #aim_from_y              ; 74F9 8e3328
        STD    ,X                       ; 74FC ed84
        STU    <<2,X                    ; 74FE ef02
        CLR    <<$0A,X                  ; 7500 6f0a  0: 세로 거리가 더 크다
        LDB    #$00                     ; 7502 c600  사분면 비트
        LDA    <<2,X                    ; 7504 a602  -$0C의 거리
        SUBA   ,X                       ; 7506 a084
        BCC    b0_loc_750C              ; 7508 2402  표적이 더 왼쪽
        INCB                            ; 750A 5c  b0: 표적이 오른쪽
        NEGA                            ; 750B 40
b0_loc_750C
        STA    <<4,X                    ; 750C a704  절댓값
        LDA    <<3,X                    ; 750E a603  -$0A의 거리
        SUBA   <<1,X                    ; 7510 a001
        BCC    b0_loc_7517              ; 7512 2403  표적이 더 아래
        ORB    #$02                     ; 7514 ca02  b1: 표적이 더 위
        NEGA                            ; 7516 40
b0_loc_7517
        STA    <<5,X                    ; 7517 a705  절댓값
        STB    <<6,X                    ; 7519 e706
        LDB    <<4,X                    ; 751B e604
        CMPA   <<4,X                    ; 751D a104  어느 거리가 더 큰가?
        BCC    b0_loc_7525              ; 751F 2404
        INC    <<$0A,X                  ; 7521 6c0a  가로가 더 크다 ...
        EXG    A,B                      ; 7523 1e89  ... 맞바꾼다: A = 큰 쪽, B = 작은 쪽
b0_loc_7525
        LSRA                            ; 7525 44  큰 쪽이 16 미만이 될 때까지 둘 다 반으로
        LSRB                            ; 7526 54
        CMPA   #$10                     ; 7527 8110
        BCC    b0_loc_7525              ; 7529 24fa
        LSLA                            ; 752B 48
        LDU    #atan_rows               ; 752C ce75f2  행 = 큰 거리
        LDU    A,U                      ; 752F eec6
        LDA    B,U                      ; 7531 a6c5  열 = 작은 거리: 작은 거리의 축에 대한 각도, $20-$40
        LDB    <<$0A,X                  ; 7533 e60a  맞바꿨나?
        BNE    b0_loc_7546              ; 7535 260f
        LDB    <<6,X                    ; 7537 e606
        CMPB   #$01                     ; 7539 c101  사분면 1과 2는 각도를 그대로 쓴다
        BEQ    b0_loc_7551              ; 753B 2714
        CMPB   #$02                     ; 753D c102
        BEQ    b0_loc_7551              ; 753F 2710
        NEGA                            ; 7541 40  나머지: $40 - 각도
        ADDA   #$40                     ; 7542 8b40
        BRA    b0_loc_7551              ; 7544 200b
b0_loc_7546
        LDB    <<6,X                    ; 7546 e606  맞바꿈: 사분면 0과 3이 그대로 쓴다
        BEQ    b0_loc_7551              ; 7548 2707
        CMPB   #$03                     ; 754A c103
        BEQ    b0_loc_7551              ; 754C 2703
        NEGA                            ; 754E 40  나머지: $40 - 각도
        ADDA   #$40                     ; 754F 8b40
b0_loc_7551
        LDB    <<6,X                    ; 7551 e606  사분면의 시작을 더한다
        BNE    b0_loc_7559              ; 7553 2604
        ADDA   #$C0                     ; 7555 8bc0  0: 왼쪽 아래, $C0-$FF
        BRA    b0_loc_7565              ; 7557 200c
b0_loc_7559
        DECB                            ; 7559 5a
        BNE    b0_loc_7560              ; 755A 2604
        ADDA   #$80                     ; 755C 8b80  1: 오른쪽 아래, $80-$BF
        BRA    b0_loc_7565              ; 755E 2005
b0_loc_7560
        DECB                            ; 7560 5a
        BEQ    b0_loc_7565              ; 7561 2702  2: 왼쪽 위, $00-$3F
        ADDA   #$40                     ; 7563 8b40  3: 오른쪽 위, $40-$7F
b0_loc_7565
        STA    <<$0B,X                  ; 7565 a70b
        LDU    #$0202                   ; 7567 ce0202  두 성분 모두 속도 2
        JSR    polar_to_xy              ; 756A bd7574
        STD    <<$0C,X                  ; 756D ed0c  결과
        STU    <<$0E,X                  ; 756F ef0e
        PULS   X                        ; 7571 3510
        RTS                             ; 7573 39

* 각도를 속도로 바꾼다. 입력: A = 각도(256 = 한 바퀴), U = 두 성분의 길이(상위 바이트 가로, 하위 바이트 세로).
* 출력: D = 3/4 * 길이 * cos(각도), U = -3/4 * 길이 * sin(각도), 부호 있는 8.8 고정 소수점. X는 보존.
polar_to_xy
        PSHS   X                        ; 7574 3410  둘째 작업 영역
        LDX    #vec_angle               ; 7576 8e3340
        STA    ,X                       ; 7579 a784
        STU    <<2,X                    ; 757B ef02
        LDB    ,X                       ; 757D e684
        ANDA   #$3F                     ; 757F 843f  사분면 안의 각도
        LDU    #sine_table              ; 7581 ce7712
        BITB   #$40                     ; 7584 c540  사분면 1과 3은 사인 표를 위로 읽는다
        BNE    b0_loc_758C              ; 7586 2604
        LDU    #cosine_table_end        ; 7588 ce7751  사분면 0과 2: 끝에서 거꾸로 = 코사인
        NEGA                            ; 758B 40
b0_loc_758C
        LDB    A,U                      ; 758C e6c6
        LDA    <<2,X                    ; 758E a602  길이 * 코사인
        MUL                             ; 7590 3d
        STD    <<4,X                    ; 7591 ed04
        LDA    ,X                       ; 7593 a684  코사인의 부호
        ANDA   #$C0                     ; 7595 84c0
        BEQ    b0_loc_75A6              ; 7597 270d  사분면 0: 양수
        CMPA   #$C0                     ; 7599 81c0  사분면 3: 양수
        BEQ    b0_loc_75A6              ; 759B 2709
        LDD    <<4,X                    ; 759D ec04
        COMA                            ; 759F 43  사분면 1, 2: 부호 반전
        COMB                            ; 75A0 53
        ADDD   #$0001                   ; 75A1 c30001
        STD    <<4,X                    ; 75A4 ed04
b0_loc_75A6
        LDA    ,X                       ; 75A6 a684  이제 사인
        LDB    ,X                       ; 75A8 e684
        ANDA   #$3F                     ; 75AA 843f
        LDU    #sine_table              ; 75AC ce7712
        BITB   #$40                     ; 75AF c540  사분면 0과 2: 표를 위로
        BEQ    b0_loc_75B7              ; 75B1 2704
        LDU    #cosine_table_end        ; 75B3 ce7751  사분면 1과 3: 거꾸로
        NEGA                            ; 75B6 40
b0_loc_75B7
        LDB    A,U                      ; 75B7 e6c6
        LDA    <<3,X                    ; 75B9 a603  길이 * 사인
        MUL                             ; 75BB 3d
        STD    <<6,X                    ; 75BC ed06
        LDA    ,X                       ; 75BE a684
        BITA   #$80                     ; 75C0 8580  각도 $80-$FF: 양수 = 아래로
        BNE    b0_loc_75CD              ; 75C2 2609
        LDD    <<6,X                    ; 75C4 ec06
        COMA                            ; 75C6 43  각도 $00-$7F: 음수 = 위로
        COMB                            ; 75C7 53
        ADDD   #$0001                   ; 75C8 c30001
        STD    <<6,X                    ; 75CB ed06
b0_loc_75CD
        LDD    <<4,X                    ; 75CD ec04  값 / 4 ...
        ASRA                            ; 75CF 47
        RORB                            ; 75D0 56
        ASRA                            ; 75D1 47
        RORB                            ; 75D2 56
        SUBD   <<4,X                    ; 75D3 a304  ... - 값, 부호 반전: 값의 3/4
        COMA                            ; 75D5 43
        COMB                            ; 75D6 53
        ADDD   #$0001                   ; 75D7 c30001
        STD    <<4,X                    ; 75DA ed04
        LDD    <<6,X                    ; 75DC ec06  세로 성분도 같음
        ASRA                            ; 75DE 47
        RORB                            ; 75DF 56
        ASRA                            ; 75E0 47
        RORB                            ; 75E1 56
        SUBD   <<6,X                    ; 75E2 a306
        COMA                            ; 75E4 43
        COMB                            ; 75E5 53
        ADDD   #$0001                   ; 75E6 c30001
        TFR    D,U                      ; 75E9 1f03  세로 성분은 U로 돌려준다
        STU    <<6,X                    ; 75EB ef06
        LDD    <<4,X                    ; 75ED ec04  가로 성분은 D로
        PULS   X                        ; 75EF 3510
        RTS                             ; 75F1 39

* 아크탄젠트: 행 = 큰 거리(0-15), 열 = 작은 거리(0-15). 값 = 각도, $40 = 90 도: 열 0은 $3F, 거리가 같으면 $20.
atan_rows
        FDB    atan_row_0               ; 75F2
        FDB    atan_row_1               ; 75F4
        FDB    atan_row_2               ; 75F6
        FDB    atan_row_3               ; 75F8
        FDB    atan_row_4               ; 75FA
        FDB    atan_row_5               ; 75FC
        FDB    atan_row_6               ; 75FE
        FDB    atan_row_7               ; 7600
        FDB    atan_row_8               ; 7602
        FDB    atan_row_9               ; 7604
        FDB    atan_row_10              ; 7606
        FDB    atan_row_11              ; 7608
        FDB    atan_row_12              ; 760A
        FDB    atan_row_13              ; 760C
        FDB    atan_row_14              ; 760E
        FDB    atan_row_15              ; 7610
atan_row_0
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7612  거리 0: 각도 0
atan_row_1
        FCB    $3F,$20,$13,$0D,$0A,$08,$07,$06,$05,$05,$04,$04,$03,$03,$03,$03 ; 7622  행 번호보다 큰 열은 읽는 곳 없음
atan_row_2
        FCB    $3F,$2D,$20,$18,$13,$10,$0D,$0B,$0A,$09,$08,$07,$07,$06,$06,$05 ; 7632
atan_row_3
        FCB    $3F,$33,$28,$20,$1A,$16,$13,$10,$0F,$0D,$0C,$0B,$0A,$09,$09,$08 ; 7642
atan_row_4
        FCB    $3F,$36,$2D,$26,$20,$1B,$18,$15,$13,$11,$10,$0E,$0D,$0C,$0B,$0B ; 7652
atan_row_5
        FCB    $3F,$38,$30,$2A,$25,$20,$1C,$19,$17,$15,$13,$11,$10,$0F,$0E,$0D ; 7662
atan_row_6
        FCB    $3F,$39,$33,$2D,$28,$24,$20,$1D,$1A,$18,$16,$14,$13,$12,$10,$10 ; 7672
atan_row_7
        FCB    $3F,$3A,$35,$30,$2B,$27,$23,$20,$1D,$1B,$19,$17,$16,$14,$13,$12 ; 7682
atan_row_8
        FCB    $3F,$3B,$36,$31,$2D,$29,$26,$23,$20,$1E,$1B,$1A,$18,$16,$15,$14 ; 7692
atan_row_9
        FCB    $3F,$3B,$37,$33,$2F,$2B,$28,$25,$22,$20,$1E,$1C,$1A,$19,$17,$16 ; 76A2
atan_row_10
        FCB    $3F,$3C,$38,$34,$30,$2D,$2A,$27,$25,$22,$20,$1E,$1C,$1B,$19,$18 ; 76B2
atan_row_11
        FCB    $3F,$3C,$39,$35,$32,$2F,$2C,$29,$26,$24,$22,$20,$1E,$1D,$1B,$1A ; 76C2
atan_row_12
        FCB    $3F,$3D,$39,$36,$33,$30,$2D,$2A,$28,$26,$24,$22,$20,$1E,$1D,$1B ; 76D2
atan_row_13
        FCB    $3F,$3D,$3A,$37,$34,$31,$2E,$2C,$2A,$27,$25,$23,$22,$20,$1E,$1D ; 76E2
atan_row_14
        FCB    $3F,$3D,$3A,$37,$35,$32,$30,$2D,$2B,$29,$27,$25,$23,$22,$20,$1F ; 76F2
atan_row_15
        FCB    $3F,$3D,$3B,$38,$35,$33,$30,$2E,$2C,$2A,$28,$26,$25,$23,$21,$20 ; 7702

* 255 * 사인, 0에서 90 도까지 64 단계. 여기서 위로(사인) 또는 7751 에서 아래로(코사인) 읽는다.
sine_table
        FCB    $00,$06,$0C,$12,$19,$1F,$25,$2B,$31,$38,$3E,$44,$4A,$50,$56,$5C ; 7712  0에서 21 도
        FCB    $61,$67,$6D,$73,$78,$7E,$83,$88,$8E,$93,$98,$9D,$A2,$A7,$AB,$B0 ; 7722  23도부터
        FCB    $B5,$B9,$BD,$C1,$C5,$C9,$CD,$D1,$D4,$D8,$DB,$DE,$E1,$E4,$E7,$EA ; 7732  46도부터
        FCB    $EC,$EE,$F1,$F3,$F4,$F6,$F8,$F9,$FB,$FC,$FD,$FE,$FE,$FF,$FF ; 7742  90 도까지
cosine_table_end
        FCB    $FF                      ; 7751  사인의 마지막 항목, 코사인의 항목 0

* 플레이어 탄(X = $1390 부터 기록 18 개)과 U = $1660 부터 $48 바이트짜리 기록 10 개의 적을 판정한다. 5를 뺀 모든 스테이지 종류.
* 같은 루프에서 탄마다 $1D50 의 보스와도 검사한다(7805).
hit_shots_soldiers
        LDX    #p1_shots                ; 7752 8e1390
        LDA    #$12                     ; 7755 8612  탄 18 개, 처음 9개는 플레이어 1의 것
        STA    <tmp54                   ; 7757 9754
b0_loc_7759
        LDA    <<-$10,X                 ; 7759 a610  $C0: 활성이고 맞힐 수 있음
        CMPA   #$C0                     ; 775B 81c0
        BCS    b0_loc_77D1              ; 775D 2572
        LDU    #soldiers                ; 775F ce1660
        LDA    #$0A                     ; 7762 860a  적 10개
        STA    <tmp55                   ; 7764 9755
b0_loc_7766
        LDA    <<-$10,U                 ; 7766 a650  적이 활성이고 맞을 수 있어야 한다
        CMPA   #$C0                     ; 7768 81c0
        BCS    b0_loc_77C6              ; 776A 255a
        LDY    #soldier_boxes           ; 776C 108e77d9  +4의 그림 그룹으로 얻는 판정 상자
        LDA    <<4,U                    ; 7770 a644
        LSLA                            ; 7772 48
        LDY    A,Y                      ; 7773 10aea6
        LDA    <<-$0C,U                 ; 7776 a654  적의 중심, 가로
        ADDA   ,Y                       ; 7778 aba4
        LDB    <<-$0A,U                 ; 777A e656  중심, 세로
        ADDB   <<1,Y                    ; 777C eb21
        SUBA   <<5,X                    ; 777E a005  탄 위치 +5, +6까지의 거리
        ADDA   #$04                     ; 7780 8b04  4픽셀: 탄의 오프셋
        ADDA   <<2,Y                    ; 7782 ab22  + 반폭, 그러면 전체 폭과 부호 없는 비교 한 번으로 된다
        CMPA   <<4,Y                    ; 7784 a124
        BHI    b0_loc_77C6              ; 7786 223e  너무 멀다: 다음 적
        SUBB   <<6,X                    ; 7788 e006  세로도 같음
        ADDB   #$04                     ; 778A cb04
        ADDB   <<3,Y                    ; 778C eb23
        CMPB   <<5,Y                    ; 778E e125
        BHI    b0_loc_77C6              ; 7790 2234  너무 멀다
        LDA    <<-$10,X                 ; 7792 a610  명중: 이 탄은 다시 맞히지 못한다
        ANDA   #$BF                     ; 7794 84bf
        STA    <<-$10,X                 ; 7796 a710
        LDD    #$0408                   ; 7798 cc0408  탄 단계 4(착탄), 8프레임
        STA    <<-$0D,X                 ; 779B a713
        STB    <<7,X                    ; 779D e707
        DEC    <$2E,U                   ; 779F 6ac82e  적의 내구력
        BNE    b0_loc_77D1              ; 77A2 262d  아직 안 죽음
        LDD    #$FF00                   ; 77A4 ccff00  적 단계 -1: 죽는 중
        STD    <<-$0E,U                 ; 77A7 ed52
        LDA    <<-$10,U                 ; 77A9 a650  다시 맞지 않는다
        ANDA   #$BF                     ; 77AB 84bf
        STA    <<-$10,U                 ; 77AD a750
        PSHS   U                        ; 77AF 3440
        LDB    #$27                     ; 77B1 c627  사운드 $27
        JSR    sound_request_b0_mapped  ; 77B3 bd7aa5
        PULS   U                        ; 77B6 3540
        LDD    #$0482                   ; 77B8 cc0482  명령 4 항목 2: 플레이어 2에게 500 점(b7)
        TST    <<-$0F,X                 ; 77BB 6d11  탄의 주인
        BNE    b0_loc_77C1              ; 77BD 2602
        LDB    #$02                     ; 77BF c602  플레이어 1에게 500점
b0_loc_77C1
        JSR    cmd_add_b0               ; 77C1 bd6d94
        BRA    b0_loc_77D1              ; 77C4 200b  탄 하나는 적 하나만 맞힌다

* 빗나간 적마다 그 뒤에 보스를 검사한다, 탄당 최대 10 번.
b0_loc_77C6
        BSR    hit_shot_boss            ; 77C6 8d3d
        BCS    b0_loc_77D1              ; 77C8 2507  캐리: 명중, 탄 소모됨
        LEAU   <$48,U                   ; 77CA 33c848  다음 적
        DEC    <tmp55                   ; 77CD 0a55
        BNE    b0_loc_7766              ; 77CF 2695
b0_loc_77D1
        LEAX   <$18,X                   ; 77D1 308818  다음 탄
        DEC    <tmp54                   ; 77D4 0a54
        BNE    b0_loc_7759              ; 77D6 2681
        RTS                             ; 77D8 39

* $48 바이트 기록에 있는 적의 판정 상자, 인덱스 = +4(그림 그룹). 그룹 2만 자기 상자가 있다.
soldier_boxes
        FDB    soldier_box_tall         ; 77D9
        FDB    soldier_box_tall         ; 77DB
        FDB    soldier_box_low          ; 77DD
        FDB    soldier_box_tall         ; 77DF
        FDB    soldier_box_tall         ; 77E1
        FDB    soldier_box_tall         ; 77E3
        FDB    soldier_box_tall         ; 77E5
        FDB    soldier_box_tall         ; 77E7
        FDB    soldier_box_tall         ; 77E9
        FDB    soldier_box_tall         ; 77EB
        FDB    soldier_box_tall         ; 77ED
        FDB    soldier_box_tall         ; 77EF
        FDB    soldier_box_tall         ; 77F1
        FDB    soldier_box_tall         ; 77F3
        FDB    soldier_box_tall         ; 77F5
        FDB    soldier_box_tall         ; 77F7

* 열: 중심까지의 오프셋 가로, 세로; 반폭 가로, 세로; 전체 폭 가로, 세로.
soldier_box_tall
        FCB    $0F,$0B,$0C,$12,$18,$24  ; 77F9  24 x 36 픽셀
soldier_box_low
        FCB    $0F,$15,$10,$0B,$20,$16  ; 77FF  32 x 22 픽셀, 중심은 10 픽셀 아래

* 플레이어 탄 X 하나와 $1D50 의 보스를 판정한다(6090 이 여기부터 기록 6개를 그린다). 출력: 캐리 1 = 명중.
hit_shot_boss
        LDY    #boss_mid                ; 7805 108e1d50
        LDA    <<-$10,Y                 ; 7809 a630  활성이고 맞을 수 있나?
        CMPA   #$C0                     ; 780B 81c0
        BCS    b0_loc_785A              ; 780D 254b
        LDA    <<-$0C,X                 ; 780F a614  가로 거리
        SUBA   <<-$0C,Y                 ; 7811 a034
        ADDA   <$54,Y                   ; 7813 aba854  상자의 +$54 오프셋, +$55 너비
        CMPA   <$55,Y                   ; 7816 a1a855
        BHI    b0_loc_785A              ; 7819 223f
        LDB    <<-$0A,X                 ; 781B e616  세로 거리
        SUBB   <<-$0A,Y                 ; 781D e036
        ADDB   <$56,Y                   ; 781F eba856  +$56 오프셋, +$57 높이
        CMPB   <$57,Y                   ; 7822 e1a857
        BHI    b0_loc_785A              ; 7825 2233
        LDA    #$80                     ; 7827 8680  탄은 계속 보이지만 맞히지 못한다
        STA    <<-$10,X                 ; 7829 a710
        LDD    #$0408                   ; 782B cc0408  착탄 단계, 8프레임
        STA    <<-$0D,X                 ; 782E a713
        STB    <<7,X                    ; 7830 e707
        DEC    <$2F,Y                   ; 7832 6aa82f  보스의 내구력
        BNE    b0_loc_7858              ; 7835 2621  아직 파괴되지 않음
        PSHS   U,Y                      ; 7837 3460
        LDB    #$27                     ; 7839 c627  사운드 $27
        JSR    sound_request_b0_mapped  ; 783B bd7aa5
        PULS   Y,U                      ; 783E 3560
        PSHS   Y                        ; 7840 3420
        LDD    #$0486                   ; 7842 cc0486  5000점, 플레이어 2
        TST    <<-$0F,X                 ; 7845 6d11  탄의 주인
        BNE    b0_loc_784B              ; 7847 2602
        LDB    #$06                     ; 7849 c606  5000점, 플레이어 1
b0_loc_784B
        JSR    cmd_add_b0               ; 784B bd6d94
        PULS   Y                        ; 784E 3520
        LDA    #$80                     ; 7850 8680  보임, 맞지 않음
        STA    <<-$10,Y                 ; 7852 a730
        LDA    #$FF                     ; 7854 86ff  단계 -1: 파괴되는 중
        STA    <<-$0E,Y                 ; 7856 a732
b0_loc_7858
        COMA                            ; 7858 43  캐리 1: 명중
        RTS                             ; 7859 39
b0_loc_785A
        CLRA                            ; 785A 4f  캐리 0: 빗나감
        RTS                             ; 785B 39

* 적탄(U = $1540 부터 기록 12 개)과 두 플레이어를 판정한다, 5를 뺀 모든 스테이지 종류.
hit_bullets_players
        LDX    #p1_rec                  ; 785C 8e1210
        BSR    hit_bullets_player       ; 785F 8d03
        LDX    #p2_rec                  ; 7861 8e12d0  플레이어 2용 루틴으로 이어짐

hit_bullets_player
        LDU    #enemy_shots             ; 7864 ce1540
        LDA    #$0C                     ; 7867 860c  적탄 12 개
        STA    <tmp54                   ; 7869 9754
        LDD    <<-$10,X                 ; 786B ec10  플레이어의 상태 바이트와 상태
        CMPA   #$C0                     ; 786D 81c0  플레이어가 맞을 수 있나?
        BCS    b0_loc_78AC              ; 786F 253b
        CMPB   #$04                     ; 7871 c104  상태 4: 맞지 않음
        BEQ    b0_loc_78AC              ; 7873 2737
        BSR    player_box               ; 7875 8d36  플레이어의 상자를 tmp55-tmp58로
b0_loc_7877
        LDA    <<-$10,U                 ; 7877 a650  탄이 활성이고 위험한가?
        CMPA   #$C0                     ; 7879 81c0
        BCS    b0_loc_78A5              ; 787B 2528
        BSR    bullet_box               ; 787D 8d57  탄의 상자를 반폭에 더한다
        SUBA   <tmp55                   ; 787F 9055  중심 사이의 가로 거리
        ADDA   <tmp59                   ; 7881 9b59  +반폭, 전체 폭과 비교
        CMPA   <tmp5a                   ; 7883 915a
        BHI    b0_loc_78A5              ; 7885 221e
        SUBB   <tmp56                   ; 7887 d056  세로 거리
        ADDB   <tmp5b                   ; 7889 db5b
        CMPB   <tmp5c                   ; 788B d15c
        BHI    b0_loc_78A5              ; 788D 2216
        LDA    <<5,X                    ; 788F a605  +5 b7: 플레이어 보호됨
        BMI    b0_loc_78A3              ; 7891 2b10
        LDA    <<-$10,X                 ; 7893 a610  플레이어 피격: 다시 맞지 않는다
        ANDA   #$BF                     ; 7895 84bf
        STA    <<-$10,X                 ; 7897 a710
        LDA    #$FF                     ; 7899 86ff  플레이어 상태 -1: 죽는 중
        STA    <<-$0F,X                 ; 789B a711
        CLRA                            ; 789D 4f  죽음의 단계 0
        STA    <<-$0E,X                 ; 789E a712
        STA    <<-$10,U                 ; 78A0 a750  탄을 없앤다
        RTS                             ; 78A2 39
b0_loc_78A3
        CLR    <<-$10,U                 ; 78A3 6f50  보호됨: 탄만 사라진다
b0_loc_78A5
        LEAU   <$18,U                   ; 78A5 33c818  다음 탄
        DEC    <tmp54                   ; 78A8 0a54
        BNE    b0_loc_7877              ; 78AA 26cb
b0_loc_78AC
        RTS                             ; 78AC 39

* 출력: tmp55, tmp56 = 플레이어 X의 중심, tmp57, tmp58 = 반폭, 플레이어 상태에 따름.
player_box
        LDY    #player_boxes            ; 78AD 108e78c6
        LDA    <<-$0F,X                 ; 78B1 a611  상태당 4바이트
        LSLA                            ; 78B3 48
        LSLA                            ; 78B4 48
        LEAY   A,Y                      ; 78B5 31a6
        LDA    <<-$0C,X                 ; 78B7 a614  중심 가로
        ADDA   ,Y                       ; 78B9 aba4
        LDB    <<-$0A,X                 ; 78BB e616  중심 세로
        ADDB   <<1,Y                    ; 78BD eb21
        STD    <tmp55                   ; 78BF dd55
        LDD    <<2,Y                    ; 78C1 ec22  반폭
        STD    <tmp57                   ; 78C3 dd57
        RTS                             ; 78C5 39

* 인덱스: 플레이어 상태 0-3. 열: 중심까지의 오프셋 가로, 세로; 반폭 가로, 세로.
player_boxes
        FCB    $0F,$0B,$07,$0C          ; 78C6  상태 0: 서 있음
        FCB    $0F,$0C,$06,$06          ; 78CA  상태 1: 점프 중, 작은 상자
        FCB    $0F,$17,$0B,$07          ; 78CE  상태 2: 엎드림, 넓고 낮음
        FCB    $0F,$17,$07,$07          ; 78D2  상태 3

* 출력: $1059 가로 반폭, $105A 가로 전체 폭, $105B, $105C 는 세로 = 적탄 U만큼 넓힌 플레이어 상자; A,B = 탄의 중심.
bullet_box
        LDA    <<3,U                    ; 78D6 a643  스프라이트 속성의 b3-2: 크기
        ANDA   #$0C                     ; 78D8 840c
        ASRA                            ; 78DA 47  2배: 항목당 2바이트
        LDY    #bullet_boxes            ; 78DB 108e78fc
        LEAY   A,Y                      ; 78DF 31a6
        LDA    <tmp57                   ; 78E1 9657  플레이어 + 탄의 반폭, 가로
        ADDA   <<1,Y                    ; 78E3 ab21
        STA    <tmp59                   ; 78E5 9759
        LSLA                            ; 78E7 48  전체 폭
        STA    <tmp5a                   ; 78E8 975a
        LDA    <tmp58                   ; 78EA 9658  세로
        ADDA   <<1,Y                    ; 78EC ab21
        STA    <tmp5b                   ; 78EE 975b
        LSLA                            ; 78F0 48  전체 폭
        STA    <tmp5c                   ; 78F1 975c
        LDA    <<-$0C,U                 ; 78F3 a654  탄의 중심
        ADDA   ,Y                       ; 78F5 aba4
        LDB    <<-$0A,U                 ; 78F7 e656
        ADDB   ,Y                       ; 78F9 eba4
        RTS                             ; 78FB 39

* 인덱스: 스프라이트 크기 비트. 열: 중심까지의 오프셋, 반폭(두 방향 공통).
bullet_boxes
        FCB    $07,$04                  ; 78FC  16 x 16 픽셀(또는 16 x 8)
        FCB    $03,$02                  ; 78FE  8 x 8 (또는 8 x 16 )
        FCB    $0F,$0C                  ; 7900  32 x 32

* 몸체와 두 플레이어를 판정한다, 5를 뺀 모든 스테이지 종류: 먼저 $1D50 의 보스, 이어서 $1660 의 기록 10 개.
hit_soldiers_players
        BSR    hit_boss_players         ; 7902 8d71  $1D50 의 보스
        LDX    #p1_rec                  ; 7904 8e1210
        BSR    hit_soldiers_player      ; 7907 8d03
        LDX    #p2_rec                  ; 7909 8e12d0  플레이어 2용 루틴으로 이어짐

hit_soldiers_player
        LDU    #soldiers                ; 790C ce1660
        LDA    #$0A                     ; 790F 860a  적 10개
        STA    <tmp54                   ; 7911 9754
        LDA    <<-$10,X                 ; 7913 a610  플레이어가 맞을 수 있나?
        CMPA   #$C0                     ; 7915 81c0
        BCS    b0_loc_7974              ; 7917 255b
b0_loc_7919
        LDA    <<-$10,U                 ; 7919 a650  적이 활성이고 위험한가?
        CMPA   #$C0                     ; 791B 81c0
        BCS    b0_loc_796D              ; 791D 254e
        LDA    <<-$0C,U                 ; 791F a654  적의 중심
        ADDA   #$10                     ; 7921 8b10
        SUBA   <$2A,X                   ; 7923 a0882a  +$2A: 플레이어의 중심, 8B2F 에서
        ADDA   #$10                     ; 7926 8b10
        CMPA   #$21                     ; 7928 8121  최대 16픽셀 간격
        BHI    b0_loc_796D              ; 792A 2241
        LDA    <<-$0A,U                 ; 792C a656
        ADDA   #$10                     ; 792E 8b10
        SUBA   <$2B,X                   ; 7930 a0882b  +$2B: 중심 세로, 엎드리면 16 아래
        ADDA   #$0C                     ; 7933 8b0c
        CMPA   #$19                     ; 7935 8119  최대 12픽셀 간격
        BHI    b0_loc_796D              ; 7937 2234

* 플레이어 X가 적 U에 닿음: 플레이어가 죽고, 보호 중이면 적이 죽는다.
* 버그: 79A2 에서 $1D50 의 보스용으로도 들어오는데, 이때 U와 tmp54 는 7864 에서 남은 값이다: 플레이어 2가 맞을 수 없으면 $1540 / 12, 아니면 $1660 / 0. 그러면 보호된 플레이어(배리어)가 첫 적탄을
* 죽는 중(상태 $FF)으로 표시한다; 그 탄이 종류 1이면 탄 코드가 A196 앞의 워드를 거쳐 6ED6 으로 점프해 기계가 리셋된다(관찰). 그 밖에는 접촉한 프레임마다 500 점. 원리, 범위, 수정: analysis/bugs/maps.md
body_touch
        LDA    <<5,X                    ; 7939 a605  b7: 보호됨
        BPL    b0_loc_795F              ; 793B 2a22
        LDD    #$FF00                   ; 793D ccff00  적 단계 -1: 죽는 중
        STD    <<-$0E,U                 ; 7940 ed52
        LDA    <<-$10,U                 ; 7942 a650  다시 맞지 않는다
        ANDA   #$BF                     ; 7944 84bf
        STA    <<-$10,U                 ; 7946 a750
        PSHS   U                        ; 7948 3440
        LDB    #$27                     ; 794A c627  사운드 $27
        JSR    sound_request_b0_mapped  ; 794C bd7aa5
        PULS   U                        ; 794F 3540
        LDD    #$0482                   ; 7951 cc0482  플레이어 2에게 500점
        TST    <<-$0D,X                 ; 7954 6d13  플레이어 번호
        BNE    b0_loc_795A              ; 7956 2602
        LDB    #$02                     ; 7958 c602  플레이어 1에게 500점
b0_loc_795A
        JSR    cmd_add_b0               ; 795A bd6d94
        BRA    b0_loc_796D              ; 795D 200e
b0_loc_795F
        LDA    <<-$10,X                 ; 795F a610  플레이어 피격: 다시 맞지 않는다
        ANDA   #$BF                     ; 7961 84bf
        STA    <<-$10,X                 ; 7963 a710
        LDA    #$FF                     ; 7965 86ff  플레이어 상태 -1: 죽는 중
        STA    <<-$0F,X                 ; 7967 a711
        CLRA                            ; 7969 4f  죽음의 단계 0
        STA    <<-$0E,X                 ; 796A a712
        RTS                             ; 796C 39
b0_loc_796D
        LEAU   <$48,U                   ; 796D 33c848  다음 적
        DEC    <tmp54                   ; 7970 0a54
        BNE    b0_loc_7919              ; 7972 26a5
b0_loc_7974
        RTS                             ; 7974 39

* $1D50 의 보스와 두 플레이어를 판정한다.
hit_boss_players
        LDX    #p1_rec                  ; 7975 8e1210
        BSR    hit_boss_player          ; 7978 8d03
        LDX    #p2_rec                  ; 797A 8e12d0  플레이어 2용 루틴으로 이어짐

hit_boss_player
        LDA    <<-$10,X                 ; 797D a610
        CMPA   #$C0                     ; 797F 81c0  플레이어가 맞을 수 있나?
        BCS    b0_loc_79A4              ; 7981 2521
        LDB    boss_obj                 ; 7983 f61d40
        CMPB   #$C0                     ; 7986 c1c0  보스가 활성이고 위험한가?
        BCS    b0_loc_79A4              ; 7988 251a
        LDA    <<-$0C,X                 ; 798A a614  가로: 최대 28픽셀
        ADDA   #$10                     ; 798C 8b10
        SUBA   boss_y                   ; 798E b01d44
        ADDA   #$1C                     ; 7991 8b1c
        CMPA   #$39                     ; 7993 8139
        BHI    b0_loc_79A4              ; 7995 220d
        LDA    <<-$0A,X                 ; 7997 a616  세로: 최대 36픽셀
        ADDA   #$10                     ; 7999 8b10
        SUBA   boss_x                   ; 799B b01d46
        ADDA   #$24                     ; 799E 8b24
        CMPA   #$49                     ; 79A0 8149
        BLS    body_touch               ; 79A2 2395  접촉: 여기서 U는 설정되지 않는다, 7939 참조
b0_loc_79A4
        RTS                             ; 79A4 39

* 스테이지 종류 5: 적탄($1540 부터 기록 12 개)과 두 플레이어를 판정한다(8A79 에서 점프).
hit_bullets_type5
        LDX    #p1_rec                  ; 79A5 8e1210
        BSR    hit_bullets_type5_player ; 79A8 8d03
        LDX    #p2_rec                  ; 79AA 8e12d0  플레이어 2용 루틴으로 이어짐

hit_bullets_type5_player
        LDU    #enemy_shots             ; 79AD ce1540
        LDA    #$0C                     ; 79B0 860c  기록 12개
        STA    <tmp54                   ; 79B2 9754
        LDA    <<-$10,X                 ; 79B4 a610  플레이어가 맞을 수 있나?
        CMPA   #$C0                     ; 79B6 81c0
        BCS    b0_loc_7A2B              ; 79B8 2571
        LDA    <<-$0C,X                 ; 79BA a614  플레이어의 중심
        ADDA   #$0F                     ; 79BC 8b0f
        LDB    <<-$0A,X                 ; 79BE e616  세로
        ADDB   #$12                     ; 79C0 cb12
        STD    <tmp55                   ; 79C2 dd55
b0_loc_79C4
        LDA    <<-$10,U                 ; 79C4 a650  탄이 활성이고 위험한가?
        CMPA   #$C0                     ; 79C6 81c0
        BCS    b0_loc_7A24              ; 79C8 255a
        LDA    <<-$0F,U                 ; 79CA a651  종류 1은 엎드린 플레이어도 맞힌다
        CMPA   #$01                     ; 79CC 8101
        BEQ    b0_loc_79DA              ; 79CE 270a
        LDA    <<-$0F,X                 ; 79D0 a611  플레이어 상태 2: 엎드림
        CMPA   #$02                     ; 79D2 8102
        BNE    b0_loc_79DA              ; 79D4 2604
        LDA    <<2,U                    ; 79D6 a642  +2 b7: 이 물체는 엎드린 플레이어도 맞힌다
        BPL    b0_loc_7A24              ; 79D8 2a4a
b0_loc_79DA
        LDA    <<-$0C,U                 ; 79DA a654  중심 사이의 가로 거리
        ADDA   #$08                     ; 79DC 8b08
        SUBA   <tmp55                   ; 79DE 9055
        LDB    <<3,U                    ; 79E0 e643  스프라이트 속성: 32 x 32 픽셀?
        ANDB   #$08                     ; 79E2 c408
        BEQ    b0_loc_79EE              ; 79E4 2708
        ADDA   #$16                     ; 79E6 8b16  큼: 최대 22 픽셀
        CMPA   #$2D                     ; 79E8 812d
        BHI    b0_loc_7A24              ; 79EA 2238
        BRA    b0_loc_79F4              ; 79EC 2006
b0_loc_79EE
        ADDA   #$0A                     ; 79EE 8b0a  작음: 최대 10픽셀
        CMPA   #$15                     ; 79F0 8115
        BHI    b0_loc_7A24              ; 79F2 2230
b0_loc_79F4
        LDA    <<-$0A,U                 ; 79F4 a656  세로 거리
        ADDA   #$02                     ; 79F6 8b02
        SUBA   <tmp56                   ; 79F8 9056
        LDB    <<3,U                    ; 79FA e643  다시 큼 또는 작음
        ANDB   #$08                     ; 79FC c408
        BEQ    b0_loc_7A08              ; 79FE 2708
        ADDA   #$16                     ; 7A00 8b16  큼: 최대 22 픽셀
        CMPA   #$2D                     ; 7A02 812d
        BHI    b0_loc_7A24              ; 7A04 221e
        BRA    b0_loc_7A0E              ; 7A06 2006
b0_loc_7A08
        ADDA   #$0C                     ; 7A08 8b0c  작음: 최대 12픽셀
        CMPA   #$19                     ; 7A0A 8119
        BHI    b0_loc_7A24              ; 7A0C 2216
b0_loc_7A0E
        LDA    <<5,X                    ; 7A0E a605  b7: 보호됨
        BMI    b0_loc_7A22              ; 7A10 2b10
        LDA    <<-$10,X                 ; 7A12 a610  플레이어 피격: 다시 맞지 않는다
        ANDA   #$BF                     ; 7A14 84bf
        STA    <<-$10,X                 ; 7A16 a710
        LDA    #$FF                     ; 7A18 86ff  플레이어 상태 -1: 죽는 중
        STA    <<-$0F,X                 ; 7A1A a711
        CLRA                            ; 7A1C 4f  죽음의 단계 0
        STA    <<-$0E,X                 ; 7A1D a712
        STA    <<-$10,U                 ; 7A1F a750  탄을 없앤다
        RTS                             ; 7A21 39
b0_loc_7A22
        CLR    <<-$10,U                 ; 7A22 6f50  보호됨: 탄만 사라진다
b0_loc_7A24
        LEAU   <$18,U                   ; 7A24 33c818  다음 탄
        DEC    <tmp54                   ; 7A27 0a54
        BNE    b0_loc_79C4              ; 7A29 2699
b0_loc_7A2B
        RTS                             ; 7A2B 39

* 스테이지 종류 5: 플레이어 탄과 U = $1600 부터 기록에 있는 물체 4개($1540 의 12 개 중 마지막 4개)를 판정한다. 물체마다 5번 맞아야 한다.
hit_shots_objects
        LDX    #p1_shots                ; 7A2C 8e1390
        LDA    #$12                     ; 7A2F 8612  플레이어 탄 18 개
        STA    <tmp54                   ; 7A31 9754
b0_loc_7A33
        LDA    <<-$10,X                 ; 7A33 a610  탄이 사용 중인가?
        BPL    b0_loc_7A8A              ; 7A35 2a53
        LDA    <<-$0D,X                 ; 7A37 a613  단계 0: 아직 나는 중
        BNE    b0_loc_7A8A              ; 7A39 264f
        LDU    #enemy_shots_last4       ; 7A3B ce1600
        LDA    #$04                     ; 7A3E 8604  물체 4개
        STA    <tmp55                   ; 7A40 9755
b0_loc_7A42
        LDA    <<-$10,U                 ; 7A42 a650  물체가 사용 중인가?
        BPL    b0_loc_7A83              ; 7A44 2a3d
        LDA    <<-$0E,U                 ; 7A46 a652  음수 단계: 이미 폭발 중
        BMI    b0_loc_7A83              ; 7A48 2b39
        LDA    <<-$0C,U                 ; 7A4A a654  물체의 중심
        ADDA   #$08                     ; 7A4C 8b08
        LDB    <<-$0A,U                 ; 7A4E e656
        ADDB   #$08                     ; 7A50 cb08
        SUBA   <<5,X                    ; 7A52 a005  가로: 최대 8픽셀
        ADDA   #$08                     ; 7A54 8b08
        CMPA   #$11                     ; 7A56 8111
        BHI    b0_loc_7A83              ; 7A58 2229
        SUBB   <<6,X                    ; 7A5A e006  세로: 최대 8픽셀
        ADDB   #$08                     ; 7A5C cb08
        CMPB   #$11                     ; 7A5E c111
        BHI    b0_loc_7A83              ; 7A60 2221
        LDA    #$08                     ; 7A62 8608  명중: 8프레임
        STA    <<7,X                    ; 7A64 a707
        LDD    #$01FF                   ; 7A66 cc01ff  탄 단계 -1, 상태 1
        STD    <<-$0E,X                 ; 7A69 ed12
        INC    <<-$0D,U                 ; 7A6B 6c53  명중 수를 센다
        LDA    <<-$0D,U                 ; 7A6D a653
        CMPA   #$05                     ; 7A6F 8105  다섯 번째에 파괴된다
        BCS    b0_loc_7A8A              ; 7A71 2517
        BSR    object_explode           ; 7A73 8d1d
        LDD    #$0485                   ; 7A75 cc0485  플레이어 2에게 2000점
        TST    <<-$0F,X                 ; 7A78 6d11  탄의 주인
        BNE    b0_loc_7A7E              ; 7A7A 2602
        LDB    #$05                     ; 7A7C c605  플레이어 1에게 2000점
b0_loc_7A7E
        JSR    cmd_add_b0               ; 7A7E bd6d94
        BRA    b0_loc_7A8A              ; 7A81 2007  탄 하나는 물체 하나만 맞힌다
b0_loc_7A83
        LEAU   <$18,U                   ; 7A83 33c818  다음 물체
        DEC    <tmp55                   ; 7A86 0a55
        BNE    b0_loc_7A42              ; 7A88 26b8
b0_loc_7A8A
        LEAX   <$18,X                   ; 7A8A 308818  다음 탄
        DEC    <tmp54                   ; 7A8D 0a54
        BNE    b0_loc_7A33              ; 7A8F 26a2
        RTS                             ; 7A91 39

* 물체 U를 폭발시킨다; 사운드 $21.
* 시험 실행에서 한 번도 실행되지 않음: 물체 하나가 땅에 닿기 전에 5번 맞아야 한다(드묾).
object_explode
        LDD    #$FE00                   ; 7A92 ccfe00  단계 -2, 상태 0
        STD    <<-$0E,U                 ; 7A95 ed52
        LDA    #$20                     ; 7A97 8620  $20프레임
        STA    <<5,U                    ; 7A99 a745
        PSHS   U                        ; 7A9B 3440
        LDB    #$21                     ; 7A9D c621  사운드 $21
        JSR    sound_request_b0_mapped  ; 7A9F bd7aa5
        PULS   U                        ; 7AA2 3540
        RTS                             ; 7AA4 39

* 사운드 B를 요청한다, 고정 ROM의 89A3 과 같다. 번호는 모든 번호를 그대로 대응시키는 표 7ACA 를 거친다.
sound_request_b0_mapped
        LDA    <dsw3_inv                ; 7AA5 962d  DSW3 b2: 서비스 모드
        BITA   #$04                     ; 7AA7 8504
        BNE    b0_loc_7AB3              ; 7AA9 2608
        TST    <demo_sound_on           ; 7AAB 0d4a  데모 소리 켜짐
        BNE    b0_loc_7AB3              ; 7AAD 2604
        TST    <game_running            ; 7AAF 0d17  어트랙트 모드에서는 무음
        BEQ    b0_loc_7AC9              ; 7AB1 2716
b0_loc_7AB3
        LDU    <snd_q_write             ; 7AB3 de10
        LDY    #sound_map_identity      ; 7AB5 108e7aca
        CLRA                            ; 7AB9 4f
        LDB    D,Y                      ; 7ABA e6ab  항등: B는 그대로
        STB    ,U+                      ; 7ABC e7c0
        CMPU   #$11EF                   ; 7ABE 118311ef  큐 끝에서 되감기
        BLS    b0_loc_7AC7              ; 7AC2 2303
        LDU    #snd_queue               ; 7AC4 ce11b0
b0_loc_7AC7
        STU    <snd_q_write             ; 7AC7 df10
b0_loc_7AC9
        RTS                             ; 7AC9 39

* 사운드 번호 0-$2F 를 보낼 번호로. 모든 항목이 인덱스와 같다.
sound_map_identity
        FCB    $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F ; 7ACA
        FCB    $10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F ; 7ADA
        FCB    $20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F ; 7AEA
