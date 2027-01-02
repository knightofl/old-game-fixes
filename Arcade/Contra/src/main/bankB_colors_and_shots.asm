* bankB_colors_and_shots - 시작 주소 $7202, 뱅크 B
* 팔레트 애니메이션 스크립트와 탄의 모양 데이터.

* 돌아야 할 단계 수(turn_amount, D3A9). 행: 지금 방향, 열: 원하는 방향; 부호 있음, -7 ~ 8.
turn_table
        FCB    $00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF ; 7202  방향 0
        FCB    $FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE ; 7212  방향 1
        FCB    $FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD ; 7222  방향 2
        FCB    $FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC ; 7232  방향 3
        FCB    $FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB ; 7242  방향 4
        FCB    $FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA ; 7252  방향 5
        FCB    $FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9 ; 7262  방향 6
        FCB    $F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08 ; 7272  방향 7
        FCB    $08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07 ; 7282  방향 8
        FCB    $07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06 ; 7292  방향 9
        FCB    $06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05 ; 72A2  방향 A
        FCB    $05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04 ; 72B2  방향 B
        FCB    $04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03 ; 72C2  방향 C
        FCB    $03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02 ; 72D2  방향 D
        FCB    $02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01 ; 72E2  방향 E
        FCB    $01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00 ; 72F2  방향 F

* 사분면 안의 각도, 0-4 (en_direction_to_target, bB:70C3). 행: -$0C 축의 거리 / 16, 열: -$0A 축의 거리 / 16.
angle_table
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7302  거리 00
        FCB    $04,$02,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7312  거리 10
        FCB    $04,$03,$02,$02,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00 ; 7322  거리 20
        FCB    $04,$03,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7332  거리 30
        FCB    $04,$03,$03,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7342  거리 40
        FCB    $04,$04,$03,$03,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01 ; 7352  거리 50
        FCB    $04,$04,$03,$03,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01 ; 7362  거리 60
        FCB    $04,$04,$03,$03,$03,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01 ; 7372  거리 70
        FCB    $04,$04,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01 ; 7382  거리 80
        FCB    $04,$04,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02,$01,$01 ; 7392  거리 90
        FCB    $04,$04,$04,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02,$01 ; 73A2  거리 A0
        FCB    $04,$04,$04,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02,$02 ; 73B2  거리 B0
        FCB    $04,$04,$04,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02 ; 73C2  거리 C0
        FCB    $04,$04,$04,$03,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02 ; 73D2  거리 D0
        FCB    $04,$04,$04,$03,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02 ; 73E2  거리 E0
        FCB    $04,$04,$04,$03,$03,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02 ; 73F2  거리 F0

* 내구력에 따른 유형 $3A 의 그림당 프레임 수(EB76)
boss_3a_pulse_frames
        FCB    $02,$02,$03,$04,$05,$06,$07,$08 ; 7402  내구력 0 이상
        FCB    $09,$0A,$0B,$0C,$0D,$0E,$0F,$10 ; 740A  내구력 8 이상
        FCB    $11,$12,$13,$14,$15,$16,$17,$18 ; 7412  내구력 16 이상
        FCB    $1A,$1C,$1E,$20,$22,$24,$26,$28 ; 741A  내구력 24 이상
        FCB    $2A,$2C,$2E,$30,$32,$34,$36,$38 ; 7422  내구력 32 이상
        FCB    $3A                      ; 742A  내구력 40 이상

* 표적 쪽으로의 속도 변화, 1/256 픽셀(en_speed_to_target, bB:71C1). 자기 축의 거리 16 픽셀마다 두 줄, 열: 다른 축의 거리 / 16.
pull_table
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 742B  자기 축 거리 00
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 743B  다른 축 거리 80 이상
        FDB    $0040,$0030,$0026,$0013,$000B,$0007,$0005,$0003 ; 744B  자기 축 거리 10
        FDB    $0002,$0002,$0001,$0001,$0001,$0001,$0000,$0000 ; 745B  다른 축 거리 80 이상
        FDB    $0030,$0026,$0018,$000E,$0009,$0006,$0004,$0003 ; 746B  자기 축 거리 20
        FDB    $0002,$0002,$0001,$0001,$0001,$0001,$0000,$0000 ; 747B  다른 축 거리 80 이상
        FDB    $0015,$0013,$000E,$000A,$0007,$0005,$0004,$0003 ; 748B  자기 축 거리 30
        FDB    $0002,$0002,$0001,$0001,$0001,$0001,$0000,$0000 ; 749B  다른 축 거리 80 이상
        FDB    $000C,$000B,$0009,$0007,$0006,$0004,$0003,$0002 ; 74AB  자기 축 거리 40
        FDB    $0002,$0001,$0001,$0001,$0001,$0001,$0000,$0000 ; 74BB  다른 축 거리 80 이상
        FDB    $0007,$0007,$0006,$0005,$0004,$0003,$0003,$0002 ; 74CB  자기 축 거리 50
        FDB    $0002,$0001,$0001,$0001,$0001,$0000,$0000,$0000 ; 74DB  다른 축 거리 80 이상
        FDB    $0005,$0005,$0004,$0004,$0003,$0003,$0002,$0002 ; 74EB  자기 축 거리 60
        FDB    $0001,$0001,$0001,$0001,$0001,$0000,$0000,$0000 ; 74FB  다른 축 거리 80 이상
        FDB    $0003,$0003,$0003,$0003,$0002,$0002,$0002,$0001 ; 750B  자기 축 거리 70
        FDB    $0001,$0001,$0001,$0001,$0000,$0000,$0000,$0000 ; 751B  다른 축 거리 80 이상
        FDB    $0003,$0002,$0002,$0002,$0002,$0002,$0001,$0001 ; 752B  자기 축 거리 80
        FDB    $0001,$0001,$0001,$0001,$0000,$0000,$0000,$0000 ; 753B  다른 축 거리 80 이상
        FDB    $0002,$0002,$0002,$0002,$0001,$0001,$0001,$0001 ; 754B  자기 축 거리 90
        FDB    $0001,$0001,$0001,$0000,$0000,$0000,$0000,$0000 ; 755B  다른 축 거리 80 이상
        FDB    $0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001 ; 756B  자기 축 거리 A0
        FDB    $0001,$0001,$0000,$0000,$0000,$0000,$0000,$0000 ; 757B  다른 축 거리 80 이상
        FDB    $0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001 ; 758B  자기 축 거리 B0
        FDB    $0001,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 759B  다른 축 거리 80 이상
        FDB    $0001,$0001,$0001,$0001,$0001,$0001,$0001,$0000 ; 75AB  자기 축 거리 C0
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75BB  다른 축 거리 80 이상
        FDB    $0001,$0001,$0001,$0001,$0001,$0000,$0000,$0000 ; 75CB  자기 축 거리 D0
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75DB  다른 축 거리 80 이상
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75EB  자기 축 거리 E0
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75FB  다른 축 거리 80 이상
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 760B  자기 축 거리 F0
        FDB    $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 761B  다른 축 거리 80 이상

* 스테이지 0 (CC80)
* 색 순환(C9AC 가 시작, CA00 이 진행). 스크립트: 색 번호(b0-4, b5 = 칩 2), 이어서 weapon_box_colors 와 같은 단계와 끝 기록.
stage0_cycles_list
        FDB    stage0_cycles_0          ; 762B  색 23, 칩 1
        FDB    stage0_cycles_1          ; 762D  색 24, 칩 1
        FDB    stage0_cycles_2          ; 762F  색 17, 칩 2
        FDB    stage0_cycles_3          ; 7631  색 18, 칩 2
        FDB    stage0_cycles_4          ; 7633  색 19, 칩 2
        FDB    stage0_cycles_5          ; 7635  색 20, 칩 2
        FDB    stage0_cycles_6          ; 7637  색 21, 칩 2
        FDB    stage0_cycles_7          ; 7639  색 22, 칩 2
stage0_cycles_0
        FCB    $17                      ; 763B  색 23, 칩 1
stage0_cycles_0_loop
        FCB    $08,$59,$46,$08,$5D,$65,$08,$59,$46 ; 763C
        FCB    $08,$61,$65              ; 7645
        FCB    $00,$00                  ; 7648  끝 기록
        FDB    stage0_cycles_0_loop     ; 764A
stage0_cycles_1
        FCB    $18                      ; 764C  색 24, 칩 1
stage0_cycles_1_loop
        FCB    $08,$61,$64,$08,$61,$66,$08,$61,$65 ; 764D
        FCB    $08,$61,$46              ; 7656
        FCB    $00,$00                  ; 7659  끝 기록
        FDB    stage0_cycles_1_loop     ; 765B
stage0_cycles_2
        FCB    $31                      ; 765D  색 17, 칩 2
stage0_cycles_2_loop
        FCB    $08,$35,$26,$08,$39,$28,$08,$39,$2A ; 765E
        FCB    $08,$3D,$2C,$08,$39,$2A,$08,$39,$28 ; 7667
        FCB    $00,$00                  ; 7670  끝 기록
        FDB    stage0_cycles_2_loop     ; 7672
stage0_cycles_3
        FCB    $32                      ; 7674  색 18, 칩 2
stage0_cycles_3_loop
        FCB    $08,$39,$46,$08,$31,$49,$08,$31,$4B ; 7675
        FCB    $08,$2D,$4C,$08,$31,$4B,$08,$31,$49 ; 767E
        FCB    $00,$00                  ; 7687  끝 기록
        FDB    stage0_cycles_3_loop     ; 7689
stage0_cycles_4
        FCB    $33                      ; 768B  색 19, 칩 2
stage0_cycles_4_loop
        FCB    $08,$41,$67,$08,$45,$6A,$08,$45,$6C ; 768C
        FCB    $08,$49,$8E,$08,$45,$6C,$08,$45,$6A ; 7695
        FCB    $00,$00                  ; 769E  끝 기록
        FDB    stage0_cycles_4_loop     ; 76A0
stage0_cycles_5
        FCB    $34                      ; 76A2  색 20, 칩 2
stage0_cycles_5_loop
        FCB    $08,$45,$A8,$08,$49,$AA,$08,$4D,$AC ; 76A3
        FCB    $08,$51,$AE,$08,$4D,$AC,$08,$49,$AA ; 76AC
        FCB    $00,$00                  ; 76B5  끝 기록
        FDB    stage0_cycles_5_loop     ; 76B7
stage0_cycles_6
        FCB    $35                      ; 76B9  색 21, 칩 2
stage0_cycles_6_loop
        FCB    $08,$56,$2B,$08,$56,$2D,$08,$56,$2F ; 76BA
        FCB    $08,$4A,$31,$08,$56,$2F,$08,$56,$2D ; 76C3
        FCB    $00,$00                  ; 76CC  끝 기록
        FDB    stage0_cycles_6_loop     ; 76CE
stage0_cycles_7
        FCB    $36                      ; 76D0  색 22, 칩 2
stage0_cycles_7_loop
        FCB    $08,$5D,$6E,$08,$5D,$B2,$08,$5D,$F5 ; 76D1
        FCB    $08,$5E,$55,$08,$5D,$F2,$08,$5D,$B2 ; 76DA
        FCB    $00,$00                  ; 76E3  끝 기록
        FDB    stage0_cycles_7_loop     ; 76E5

* 스테이지 2 (CC90)
stage2_cycles_list
        FDB    stage2_cycles_0          ; 76E7  색 6, 칩 1
        FDB    stage2_cycles_1          ; 76E9  색 7, 칩 1
        FDB    stage2_cycles_2          ; 76EB  색 17, 칩 2
        FDB    stage2_cycles_3          ; 76ED  색 18, 칩 2
        FDB    stage2_cycles_4          ; 76EF  색 19, 칩 2
        FDB    stage2_cycles_5          ; 76F1  색 20, 칩 2
        FDB    stage2_cycles_6          ; 76F3  색 21, 칩 2
        FDB    stage2_cycles_7          ; 76F5  색 22, 칩 2
        FDB    stage2_cycles_8          ; 76F7  색 23, 칩 2
        FDB    stage2_cycles_9          ; 76F9  색 24, 칩 2
        FDB    stage2_cycles_10         ; 76FB  색 25, 칩 2
        FDB    stage2_cycles_11         ; 76FD  색 26, 칩 2
        FDB    stage2_cycles_12         ; 76FF  색 27, 칩 2
        FDB    stage2_cycles_13         ; 7701  색 28, 칩 2
        FDB    stage2_cycles_14         ; 7703  색 29, 칩 2
        FDB    stage2_cycles_15         ; 7705  색 30, 칩 2
        FDB    stage2_cycles_16         ; 7707  색 31, 칩 2
        FDB    stage2_cycles_17         ; 7709  색 23, 칩 1
        FDB    stage2_cycles_18         ; 770B  색 24, 칩 1
        FDB    stage2_cycles_19         ; 770D  색 30, 칩 1
stage2_cycles_0
        FCB    $06                      ; 770F  색 6, 칩 1
stage2_cycles_0_loop
        FCB    $04,$20,$00,$04,$28,$20,$04,$34,$60 ; 7710
        FCB    $04,$40,$A0,$04,$48,$E0,$04,$61,$20 ; 7719
        FCB    $04,$6D,$60,$04,$75,$A0,$04,$7E,$00 ; 7722
        FCB    $04,$75,$A0,$04,$6D,$60,$04,$61,$20 ; 772B
        FCB    $04,$48,$E0,$04,$40,$A0,$04,$34,$60 ; 7734
        FCB    $04,$28,$20              ; 773D
        FCB    $00,$00                  ; 7740  끝 기록
        FDB    stage2_cycles_0_loop     ; 7742
stage2_cycles_1
        FCB    $07                      ; 7744  색 7, 칩 1
stage2_cycles_1_loop
        FCB    $02,$00,$06,$02,$00,$0A,$02,$00,$0E ; 7745
        FCB    $02,$00,$14,$02,$00,$17,$02,$00,$BB ; 774E
        FCB    $02,$01,$9E,$02,$02,$1F,$02,$03,$5F ; 7757
        FCB    $02,$02,$1F,$02,$01,$9E,$02,$00,$BB ; 7760
        FCB    $02,$00,$17,$02,$00,$14,$02,$00,$0E ; 7769
        FCB    $02,$00,$0A              ; 7772
        FCB    $00,$00                  ; 7775  끝 기록
        FDB    stage2_cycles_1_loop     ; 7777
stage2_cycles_2
        FCB    $31                      ; 7779  색 17, 칩 2
        FCB    $30,$00,$00,$10,$0C,$63,$10,$1C,$E7 ; 777A
        FCB    $0C,$29,$4A,$0C,$39,$CE  ; 7783
stage2_cycles_2_end
        FCB    $00,$00                  ; 7789  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_2_end      ; 778B
stage2_cycles_3
        FCB    $32                      ; 778D  색 18, 칩 2
        FCB    $30,$00,$00,$10,$0C,$63,$10,$18,$C6 ; 778E
        FCB    $0C,$25,$29,$0C,$31,$8C  ; 7797
stage2_cycles_3_end
        FCB    $00,$00                  ; 779D  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_3_end      ; 779F
stage2_cycles_4
        FCB    $33                      ; 77A1  색 19, 칩 2
        FCB    $30,$00,$00,$10,$14,$A5,$10,$2D,$6B ; 77A2
        FCB    $0C,$42,$10,$0C,$5E,$F7  ; 77AB
stage2_cycles_4_end
        FCB    $00,$00                  ; 77B1  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_4_end      ; 77B3
stage2_cycles_5
        FCB    $34                      ; 77B5  색 20, 칩 2
        FCB    $30,$00,$00,$10,$10,$84,$10,$21,$08 ; 77B6
        FCB    $0C,$31,$8C,$0C,$46,$31  ; 77BF
stage2_cycles_5_end
        FCB    $00,$00                  ; 77C5  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_5_end      ; 77C7
stage2_cycles_6
        FCB    $35                      ; 77C9  색 21, 칩 2
        FCB    $30,$00,$00,$10,$08,$42,$10,$0C,$63 ; 77CA
        FCB    $0C,$14,$A5,$0C,$1C,$E7  ; 77D3
stage2_cycles_6_end
        FCB    $00,$00                  ; 77D9  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_6_end      ; 77DB
stage2_cycles_7
        FCB    $36                      ; 77DD  색 22, 칩 2
        FCB    $30,$00,$00,$10,$0C,$63,$10,$14,$A5 ; 77DE
        FCB    $0C,$21,$08,$0C,$29,$4A  ; 77E7
stage2_cycles_7_end
        FCB    $00,$00                  ; 77ED  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_7_end      ; 77EF
stage2_cycles_8
        FCB    $37                      ; 77F1  색 23, 칩 2
        FCB    $30,$00,$00,$10,$0C,$63,$10,$1C,$E7 ; 77F2
        FCB    $0C,$29,$4A,$0C,$35,$AD  ; 77FB
stage2_cycles_8_end
        FCB    $00,$00                  ; 7801  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_8_end      ; 7803
stage2_cycles_9
        FCB    $38                      ; 7805  색 24, 칩 2
        FCB    $30,$00,$00,$10,$0C,$84,$10,$18,$E8 ; 7806
        FCB    $0C,$25,$4C,$0C,$31,$CF  ; 780F
stage2_cycles_9_end
        FCB    $00,$00                  ; 7815  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_9_end      ; 7817
stage2_cycles_10
        FCB    $39                      ; 7819  색 25, 칩 2
        FCB    $30,$00,$00,$10,$00,$45,$10,$00,$8A ; 781A
        FCB    $0C,$00,$D0,$0C,$01,$35  ; 7823
stage2_cycles_10_end
        FCB    $00,$00                  ; 7829  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_10_end     ; 782B
stage2_cycles_11
        FCB    $3A                      ; 782D  색 26, 칩 2
        FCB    $30,$00,$00,$10,$04,$06,$10,$08,$0D ; 782E
        FCB    $0C,$0C,$13,$0C,$10,$1A  ; 7837
stage2_cycles_11_end
        FCB    $00,$00                  ; 783D  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_11_end     ; 783F
stage2_cycles_12
        FCB    $3B                      ; 7841  색 27, 칩 2
        FCB    $30,$00,$00,$10,$00,$05,$10,$00,$29 ; 7842
        FCB    $0C,$00,$4D,$0C,$00,$71  ; 784B
stage2_cycles_12_end
        FCB    $00,$00                  ; 7851  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_12_end     ; 7853
stage2_cycles_13
        FCB    $3C                      ; 7855  색 28, 칩 2
        FCB    $30,$00,$00,$10,$00,$42,$10,$00,$A4 ; 7856
        FCB    $0C,$01,$06,$0C,$01,$47  ; 785F
stage2_cycles_13_end
        FCB    $00,$00                  ; 7865  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_13_end     ; 7867
stage2_cycles_14
        FCB    $3D                      ; 7869  색 29, 칩 2
        FCB    $30,$00,$00,$10,$14,$62,$10,$24,$83 ; 786A
        FCB    $0C,$3C,$C4,$0C,$4D,$05  ; 7873
stage2_cycles_14_end
        FCB    $00,$00                  ; 7879  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_14_end     ; 787B
stage2_cycles_15
        FCB    $3E                      ; 787D  색 30, 칩 2
        FCB    $30,$00,$00,$10,$20,$60,$10,$3C,$A1 ; 787E
        FCB    $0C,$59,$02,$0C,$75,$63  ; 7887
stage2_cycles_15_end
        FCB    $00,$00                  ; 788D  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_15_end     ; 788F
stage2_cycles_16
        FCB    $3F                      ; 7891  색 31, 칩 2
        FCB    $30,$00,$00,$10,$00,$04,$10,$00,$08 ; 7892
        FCB    $0C,$00,$0C,$0C,$00,$11  ; 789B
stage2_cycles_16_end
        FCB    $00,$00                  ; 78A1  끝 기록: 여기서 멈춤
        FDB    stage2_cycles_16_end     ; 78A3
stage2_cycles_17
        FCB    $17                      ; 78A5  색 23, 칩 1
stage2_cycles_17_loop
        FCB    $07,$51,$89,$07,$45,$8A,$07,$4D,$AA ; 78A6
        FCB    $00,$00                  ; 78AF  끝 기록
        FDB    stage2_cycles_17_loop    ; 78B1
stage2_cycles_18
        FCB    $18                      ; 78B3  색 24, 칩 1
stage2_cycles_18_loop
        FCB    $07,$61,$64,$07,$59,$64,$07,$54,$AC ; 78B4
        FCB    $00,$00                  ; 78BD  끝 기록
        FDB    stage2_cycles_18_loop    ; 78BF
stage2_cycles_19
        FCB    $1E                      ; 78C1  색 30, 칩 1
stage2_cycles_19_loop
        FCB    $07,$5A,$12,$07,$59,$52,$07,$4E,$F6 ; 78C2
        FCB    $00,$00                  ; 78CB  끝 기록
        FDB    stage2_cycles_19_loop    ; 78CD

* 스테이지 3 (CC98)
stage3_cycles_list
        FDB    stage3_cycles_0          ; 78CF  색 21, 칩 2
        FDB    stage3_cycles_1          ; 78D1  색 22, 칩 2
        FDB    stage3_cycles_2          ; 78D3  색 23, 칩 2
        FDB    stage3_cycles_3          ; 78D5  색 29, 칩 2
        FDB    stage3_cycles_4          ; 78D7  색 30, 칩 2
        FDB    stage3_cycles_5          ; 78D9  색 31, 칩 2
        FDB    stage3_cycles_6          ; 78DB  색 25, 칩 1
        FDB    stage3_cycles_7          ; 78DD  색 26, 칩 1
stage3_cycles_0
        FCB    $35                      ; 78DF  색 21, 칩 2
stage3_cycles_0_loop
        FCB    $07,$5E,$F5,$07,$56,$71,$07,$5E,$F5 ; 78E0
        FCB    $07,$56,$71              ; 78E9
        FCB    $00,$00                  ; 78EC  끝 기록
        FDB    stage3_cycles_0_loop     ; 78EE
stage3_cycles_1
        FCB    $36                      ; 78F0  색 22, 칩 2
stage3_cycles_1_loop
        FCB    $07,$56,$71,$07,$5E,$F5,$07,$56,$71 ; 78F1
        FCB    $07,$5E,$F5              ; 78FA
        FCB    $00,$00                  ; 78FD  끝 기록
        FDB    stage3_cycles_1_loop     ; 78FF
stage3_cycles_2
        FCB    $37                      ; 7901  색 23, 칩 2
stage3_cycles_2_loop
        FCB    $07,$52,$6F,$07,$4D,$CD,$07,$4E,$0C ; 7902
        FCB    $07,$4E,$0C              ; 790B
        FCB    $00,$00                  ; 790E  끝 기록
        FDB    stage3_cycles_2_loop     ; 7910
stage3_cycles_3
        FCB    $3D                      ; 7912  색 29, 칩 2
stage3_cycles_3_loop
        FCB    $07,$4E,$0E,$07,$56,$71,$07,$4E,$0E ; 7913
        FCB    $07,$4D,$CD              ; 791C
        FCB    $00,$00                  ; 791F  끝 기록
        FDB    stage3_cycles_3_loop     ; 7921
stage3_cycles_4
        FCB    $3E                      ; 7923  색 30, 칩 2
stage3_cycles_4_loop
        FCB    $07,$4E,$0C,$07,$4E,$0E,$07,$52,$6F ; 7924
        FCB    $07,$4E,$0E              ; 792D
        FCB    $00,$00                  ; 7930  끝 기록
        FDB    stage3_cycles_4_loop     ; 7932
stage3_cycles_5
        FCB    $3F                      ; 7934  색 31, 칩 2
stage3_cycles_5_loop
        FCB    $07,$4D,$CD,$07,$4E,$0C,$07,$4D,$CD ; 7935
        FCB    $07,$52,$6F              ; 793E
        FCB    $00,$00                  ; 7941  끝 기록
        FDB    stage3_cycles_5_loop     ; 7943
stage3_cycles_6
        FCB    $19                      ; 7945  색 25, 칩 1
stage3_cycles_6_loop
        FCB    $07,$56,$92,$07,$56,$2C  ; 7946
        FCB    $00,$00                  ; 794C  끝 기록
        FDB    stage3_cycles_6_loop     ; 794E
stage3_cycles_7
        FCB    $1A                      ; 7950  색 26, 칩 1
stage3_cycles_7_loop
        FCB    $07,$56,$2C,$07,$56,$92  ; 7951
        FCB    $00,$00                  ; 7957  끝 기록
        FDB    stage3_cycles_7_loop     ; 7959

* 스테이지 5 (CCA0)
stage5_cycles_list
        FDB    stage5_cycles_0          ; 795B  색 29, 칩 2
        FDB    stage5_cycles_1          ; 795D  색 30, 칩 2
        FDB    stage2_cycles_0          ; 795F  색 6, 칩 1
        FDB    stage2_cycles_1          ; 7961  색 7, 칩 1
stage5_cycles_0
        FCB    $3D                      ; 7963  색 29, 칩 2
stage5_cycles_0_loop
        FCB    $08,$28,$20,$08,$2C,$20,$08,$30,$20 ; 7964
        FCB    $08,$34,$20,$08,$38,$20,$08,$3C,$20 ; 796D
        FCB    $08,$40,$20,$08,$44,$20,$08,$40,$20 ; 7976
        FCB    $08,$3C,$20,$08,$38,$20,$08,$34,$20 ; 797F
        FCB    $08,$30,$20,$08,$2C,$20  ; 7988
        FCB    $00,$00                  ; 798E  끝 기록
        FDB    stage5_cycles_0_loop     ; 7990
stage5_cycles_1
        FCB    $3E                      ; 7992  색 30, 칩 2
stage5_cycles_1_loop
        FCB    $08,$18,$82,$08,$18,$A2,$08,$18,$C2 ; 7993
        FCB    $08,$18,$E2,$08,$19,$02,$08,$19,$22 ; 799C
        FCB    $08,$19,$42,$08,$19,$62,$08,$19,$42 ; 79A5
        FCB    $08,$19,$22,$08,$19,$02,$08,$18,$E2 ; 79AE
        FCB    $08,$18,$C2,$08,$18,$A2  ; 79B7
        FCB    $00,$00                  ; 79BD  끝 기록
        FDB    stage5_cycles_1_loop     ; 79BF

* 스크롤 거리 $440 부터의 스테이지 3: 고정된 색 세 개(CA89)
stage3_late_colors_list
        FDB    stage3_late_colors_0     ; 79C1  색 24, 칩 1
        FDB    stage3_late_colors_1     ; 79C3  색 25, 칩 1
        FDB    stage3_late_colors_2     ; 79C5  색 26, 칩 1
stage3_late_colors_0
        FCB    $18                      ; 79C7  색 24, 칩 1
        FCB    $00,$2D,$54              ; 79C8  바뀌지 않음
stage3_late_colors_0_end
        FCB    $00,$00                  ; 79CB  끝 기록: 도달하지 않음
        FDB    stage3_late_colors_0_end ; 79CD
stage3_late_colors_1
        FCB    $19                      ; 79CF  색 25, 칩 1
        FCB    $00,$21,$B5              ; 79D0  바뀌지 않음
stage3_late_colors_1_end
        FCB    $00,$00                  ; 79D3  끝 기록: 도달하지 않음
        FDB    stage3_late_colors_1_end ; 79D5
stage3_late_colors_2
        FCB    $1A                      ; 79D7  색 26, 칩 1
        FCB    $00,$26,$14              ; 79D8  바뀌지 않음
stage3_late_colors_2_end
        FCB    $00,$00                  ; 79DB  끝 기록: 도달하지 않음
        FDB    stage3_late_colors_2_end ; 79DD

* 유형 $25 파괴됨(E109). 인덱스: 파괴된 표적 수, 저마다 스크립트 하나
target_25_cycles_list
        FDB    target_25_cycles_0       ; 79DF  색 31, 칩 2
        FDB    target_25_cycles_1       ; 79E1  색 31, 칩 2
        FDB    target_25_cycles_2       ; 79E3  색 31, 칩 2
        FDB    target_25_cycles_3       ; 79E5  색 31, 칩 2
target_25_cycles_0
        FCB    $3F                      ; 79E7  색 31, 칩 2
target_25_cycles_0_loop
        FCB    $08,$32,$6C,$08,$3A,$AC,$08,$2A,$F8 ; 79E8
        FCB    $08,$3E,$C6,$08,$2A,$F8,$08,$3A,$AC ; 79F1
        FCB    $00,$00                  ; 79FA  끝 기록
        FDB    target_25_cycles_0_loop  ; 79FC
target_25_cycles_1
        FCB    $3F                      ; 79FE  색 31, 칩 2
target_25_cycles_1_loop
        FCB    $06,$50,$00,$06,$51,$E0,$06,$52,$C0 ; 79FF
        FCB    $06,$50,$09,$06,$52,$C0,$06,$51,$E0 ; 7A08
        FCB    $00,$00                  ; 7A11  끝 기록
        FDB    target_25_cycles_1_loop  ; 7A13
target_25_cycles_2
        FCB    $3F                      ; 7A15  색 31, 칩 2
target_25_cycles_2_loop
        FCB    $04,$04,$F6,$04,$01,$D8,$04,$39,$97 ; 7A16
        FCB    $04,$31,$59,$04,$39,$97,$04,$01,$D8 ; 7A1F
        FCB    $00,$00                  ; 7A28  끝 기록
        FDB    target_25_cycles_2_loop  ; 7A2A
target_25_cycles_3
        FCB    $3F                      ; 7A2C  색 31, 칩 2
target_25_cycles_3_loop
        FCB    $02,$5B,$36,$02,$4D,$CF,$02,$59,$C7 ; 7A2D
        FCB    $02,$3A,$79,$02,$59,$C7,$02,$4D,$CF ; 7A36
        FCB    $00,$00                  ; 7A3F  끝 기록
        FDB    target_25_cycles_3_loop  ; 7A41

* 보스 $15, $2D 가 싸움을 시작: 고정된 색 두 개(E17B E62E)
boss_fight_colors_list
        FDB    boss_fight_colors_0      ; 7A43  색 6, 칩 1
        FDB    boss_fight_colors_1      ; 7A45  색 7, 칩 1
boss_fight_colors_0
        FCB    $06                      ; 7A47  색 6, 칩 1
        FCB    $01,$2D,$20              ; 7A48
boss_fight_colors_0_end
        FCB    $00,$00                  ; 7A4B  끝 기록: 여기서 멈춤
        FDB    boss_fight_colors_0_end  ; 7A4D
boss_fight_colors_1
        FCB    $07                      ; 7A4F  색 7, 칩 1
        FCB    $01,$3D,$60              ; 7A50
boss_fight_colors_1_end
        FCB    $00,$00                  ; 7A53  끝 기록: 여기서 멈춤
        FDB    boss_fight_colors_1_end  ; 7A55

* 유형 $3A, 보통(EA16); enemy_color_step 이 진행
boss_3a_colors
        FCB    $08                      ; 7A57  색 8, 칩 1
boss_3a_colors_loop
        FCB    $03,$2D,$7F              ; 7A58
boss_3a_colors_step1
        FCB    $03,$29,$5E,$03,$25,$3B,$03,$21,$18 ; 7A5B
        FCB    $03,$1C,$F5,$03,$14,$B2,$03,$0C,$6F ; 7A64
        FCB    $03,$00,$0D,$03,$0C,$6F,$03,$14,$B2 ; 7A6D
        FCB    $03,$1C,$F5,$03,$21,$18,$03,$25,$3B ; 7A76
        FCB    $03,$29,$5E              ; 7A7F
        FCB    $00,$00                  ; 7A82  끝 기록
        FDB    boss_3a_colors_loop      ; 7A84

* 유형 $3A 가 맞은 뒤 다시 보통 순환으로(EA92)
boss_3a_hit_colors
        FCB    $08                      ; 7A86  색 8, 칩 1
        FCB    $02,$68,$F0,$02,$2D,$7F,$02,$68,$F0 ; 7A87
        FCB    $02,$2D,$7F,$02,$68,$F0  ; 7A90
        FCB    $00,$00                  ; 7A96  끝 기록
        FDB    boss_3a_colors_step1     ; 7A98

* 유형 $3A, 마지막 국면(EA9B)
boss_3a_weak_colors
        FCB    $08                      ; 7A9A  색 8, 칩 1
boss_3a_weak_colors_loop
        FCB    $02,$04,$EB,$02,$00,$8E,$02,$00,$13 ; 7A9B
        FCB    $02,$00,$1F,$02,$01,$DF,$02,$02,$1F ; 7AA4
        FCB    $02,$2E,$9F,$02,$42,$BF,$02,$2E,$9F ; 7AAD
        FCB    $02,$02,$1F,$02,$01,$DF,$02,$00,$1F ; 7AB6
        FCB    $02,$00,$13,$02,$00,$8E  ; 7ABF
        FCB    $00,$00                  ; 7AC5  끝 기록
        FDB    boss_3a_weak_colors_loop ; 7AC7

* 유형 $20 (E4DF), 명중할 때마다 진행
car_colors
        FCB    $08                      ; 7AC9  색 8, 칩 1
        FCB    $01,$31,$8C              ; 7ACA
        FCB    $01,$29,$4F              ; 7ACD
        FCB    $01,$25,$30              ; 7AD0
        FCB    $01,$21,$11              ; 7AD3
        FCB    $01,$1C,$F2              ; 7AD6
        FCB    $01,$18,$D3              ; 7AD9
        FCB    $01,$10,$94              ; 7ADC
        FCB    $01,$08,$58              ; 7ADF
        FCB    $00,$00,$1F              ; 7AE2  데이터 오류, 아마 눈에 띄는 영향 없음(analysis/bugs/enemies_b.md): 마지막 단계의 지속 시간이 0: 끝 기록으로 여겨져, 그 포인터를 다음 두 바이트에서 읽는다(1F7A, RAM)

* 스테이지 6, 셋째 구간(CB22)
stage6_end_cycle_list
        FDB    stage6_end_cycle_0       ; 7AE5  색 27, 칩 1
stage6_end_cycle_0
        FCB    $1B                      ; 7AE7  색 27, 칩 1
stage6_end_cycle_0_loop
        FCB    $08,$25,$76,$08,$1D,$34,$08,$14,$F2 ; 7AE8
        FCB    $08,$0C,$B0,$08,$04,$6E,$08,$0C,$B0 ; 7AF1
        FCB    $08,$14,$F2,$08,$1D,$34  ; 7AFA
        FCB    $00,$00                  ; 7B00  끝 기록
        FDB    stage6_end_cycle_0_loop  ; 7B02

* 유형 $34, 보통(ED98)
boss_34_cycle_list
        FDB    boss_34_cycle_0          ; 7B04  색 21, 칩 1

* 유형 $34 가 맞음(ED80); 보통 순환으로 이어짐
boss_34_hit_cycle_list
        FDB    boss_34_hit_cycle_0      ; 7B06  색 21, 칩 1
boss_34_cycle_0
        FCB    $15                      ; 7B08  색 21, 칩 1
boss_34_cycle_0_loop
        FCB    $FF,$5E,$F7              ; 7B09
boss_34_cycle_0_end
        FCB    $00,$00                  ; 7B0C  끝 기록: 여기서 멈춤
        FDB    boss_34_cycle_0_end      ; 7B0E
boss_34_hit_cycle_0
        FCB    $15                      ; 7B10  색 21, 칩 1
        FCB    $02,$57,$3A,$02,$24,$FD,$02,$5D,$5E ; 7B11
        FCB    $02,$24,$FD,$02,$57,$3A,$02,$24,$FD ; 7B1A
        FCB    $02,$5D,$5E,$02,$24,$FD,$02,$57,$3A ; 7B23
        FCB    $00,$00                  ; 7B2C  끝 기록
        FDB    boss_34_cycle_0_loop     ; 7B2E

* 스테이지 6, 셋째 구간: 색 16 개가 단계별로 나타남(CB2A)
stage6_end_fade_in_list
        FDB    stage6_end_fade_in_0     ; 7B30  색 16, 칩 2
        FDB    stage6_end_fade_in_1     ; 7B32  색 17, 칩 2
        FDB    stage6_end_fade_in_2     ; 7B34  색 18, 칩 2
        FDB    stage6_end_fade_in_3     ; 7B36  색 19, 칩 2
        FDB    stage6_end_fade_in_4     ; 7B38  색 20, 칩 2
        FDB    stage6_end_fade_in_5     ; 7B3A  색 21, 칩 2
        FDB    stage6_end_fade_in_6     ; 7B3C  색 22, 칩 2
        FDB    stage6_end_fade_in_7     ; 7B3E  색 23, 칩 2
        FDB    stage6_end_fade_in_8     ; 7B40  색 24, 칩 2
        FDB    stage6_end_fade_in_9     ; 7B42  색 25, 칩 2
        FDB    stage6_end_fade_in_10    ; 7B44  색 26, 칩 2
        FDB    stage6_end_fade_in_11    ; 7B46  색 27, 칩 2
        FDB    stage6_end_fade_in_12    ; 7B48  색 28, 칩 2
        FDB    stage6_end_fade_in_13    ; 7B4A  색 29, 칩 2
        FDB    stage6_end_fade_in_14    ; 7B4C  색 30, 칩 2
        FDB    stage6_end_fade_in_15    ; 7B4E  색 31, 칩 2
stage6_end_fade_in_0
        FCB    $30                      ; 7B50  색 16, 칩 2
        FCB    $00,$00,$00              ; 7B51  바뀌지 않음
stage6_end_fade_in_0_end
        FCB    $00,$00                  ; 7B54  끝 기록: 도달하지 않음
        FDB    stage6_end_fade_in_0_end ; 7B56
stage6_end_fade_in_1
        FCB    $31                      ; 7B58  색 17, 칩 2
        FCB    $30,$0C,$03,$30,$18,$26,$30,$1C,$27 ; 7B59
        FCB    $30,$20,$48,$30,$28,$4A  ; 7B62
stage6_end_fade_in_1_end
        FCB    $00,$00                  ; 7B68  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_1_end ; 7B6A
stage6_end_fade_in_2
        FCB    $32                      ; 7B6C  색 18, 칩 2
        FCB    $30,$08,$22,$30,$10,$44,$30,$18,$46 ; 7B6D
        FCB    $30,$20,$68,$30,$2C,$6B  ; 7B76
stage6_end_fade_in_2_end
        FCB    $00,$00                  ; 7B7C  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_2_end ; 7B7E
stage6_end_fade_in_3
        FCB    $33                      ; 7B80  색 19, 칩 2
        FCB    $30,$08,$22,$30,$10,$44,$30,$18,$46 ; 7B81
        FCB    $30,$20,$68,$30,$30,$8C  ; 7B8A
stage6_end_fade_in_3_end
        FCB    $00,$00                  ; 7B90  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_3_end ; 7B92
stage6_end_fade_in_4
        FCB    $34                      ; 7B94  색 20, 칩 2
        FCB    $30,$08,$22,$30,$14,$45,$30,$1C,$67 ; 7B95
        FCB    $30,$28,$8A,$30,$34,$AD  ; 7B9E
stage6_end_fade_in_4_end
        FCB    $00,$00                  ; 7BA4  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_4_end ; 7BA6
stage6_end_fade_in_5
        FCB    $35                      ; 7BA8  색 21, 칩 2
        FCB    $30,$10,$24,$30,$18,$46,$30,$20,$68 ; 7BA9
        FCB    $30,$28,$8A,$30,$38,$CE  ; 7BB2
stage6_end_fade_in_5_end
        FCB    $00,$00                  ; 7BB8  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_5_end ; 7BBA
stage6_end_fade_in_6
        FCB    $36                      ; 7BBC  색 22, 칩 2
        FCB    $30,$10,$44,$30,$20,$68,$30,$28,$8A ; 7BBD
        FCB    $30,$30,$AC,$30,$3C,$EF  ; 7BC6
stage6_end_fade_in_6_end
        FCB    $00,$00                  ; 7BCC  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_6_end ; 7BCE
stage6_end_fade_in_7
        FCB    $37                      ; 7BD0  색 23, 칩 2
        FCB    $30,$10,$44,$30,$20,$88,$30,$28,$AA ; 7BD1
        FCB    $30,$30,$CC,$30,$41,$10  ; 7BDA
stage6_end_fade_in_7_end
        FCB    $00,$00                  ; 7BE0  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_7_end ; 7BE2
stage6_end_fade_in_8
        FCB    $38                      ; 7BE4  색 24, 칩 2
        FCB    $30,$08,$02,$30,$10,$04,$30,$14,$25 ; 7BE5
        FCB    $30,$18,$26,$30,$24,$29  ; 7BEE
stage6_end_fade_in_8_end
        FCB    $00,$00                  ; 7BF4  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_8_end ; 7BF6
stage6_end_fade_in_9
        FCB    $39                      ; 7BF8  색 25, 칩 2
        FCB    $30,$04,$23,$30,$0C,$66,$30,$10,$A7 ; 7BF9
        FCB    $30,$18,$C9,$30,$25,$2B  ; 7C02
stage6_end_fade_in_9_end
        FCB    $00,$00                  ; 7C08  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_9_end ; 7C0A
stage6_end_fade_in_10
        FCB    $3A                      ; 7C0C  색 26, 칩 2
        FCB    $30,$0C,$44,$30,$18,$C8,$30,$21,$0A ; 7C0D
        FCB    $30,$29,$4C,$30,$35,$AF  ; 7C16
stage6_end_fade_in_10_end
        FCB    $00,$00                  ; 7C1C  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_10_end ; 7C1E
stage6_end_fade_in_11
        FCB    $3B                      ; 7C20  색 27, 칩 2
        FCB    $30,$10,$84,$30,$21,$0A,$30,$29,$4C ; 7C21
        FCB    $30,$31,$8E,$30,$42,$12  ; 7C2A
stage6_end_fade_in_11_end
        FCB    $00,$00                  ; 7C30  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_11_end ; 7C32
stage6_end_fade_in_12
        FCB    $3C                      ; 7C34  색 28, 칩 2
        FCB    $30,$0C,$64,$30,$18,$C8,$30,$21,$0A ; 7C35
        FCB    $30,$25,$2C,$30,$2D,$6F  ; 7C3E
stage6_end_fade_in_12_end
        FCB    $00,$00                  ; 7C44  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_12_end ; 7C46
stage6_end_fade_in_13
        FCB    $3D                      ; 7C48  색 29, 칩 2
        FCB    $30,$10,$84,$30,$21,$08,$30,$2D,$6C ; 7C49
        FCB    $30,$39,$D0,$30,$4E,$76  ; 7C52
stage6_end_fade_in_13_end
        FCB    $00,$00                  ; 7C58  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_13_end ; 7C5A
stage6_end_fade_in_14
        FCB    $3E                      ; 7C5C  색 30, 칩 2
        FCB    $30,$10,$84,$30,$21,$08,$30,$29,$4B ; 7C5D
        FCB    $30,$31,$8E,$30,$45,$D3  ; 7C66
stage6_end_fade_in_14_end
        FCB    $00,$00                  ; 7C6C  끝 기록: 여기서 멈춤
        FDB    stage6_end_fade_in_14_end ; 7C6E
stage6_end_fade_in_15
        FCB    $3F                      ; 7C70  색 31, 칩 2
        FCB    $00,$00,$01              ; 7C71  바뀌지 않음
stage6_end_fade_in_15_end
        FCB    $00,$00                  ; 7C74  끝 기록: 도달하지 않음
        FDB    stage6_end_fade_in_15_end ; 7C76

* 어트랙트 그림(picture_draw, 8448)
attract_picture_cycles_list
        FDB    attract_picture_cycles_0 ; 7C78  색 18, 칩 2
        FDB    attract_picture_cycles_1 ; 7C7A  색 23, 칩 2
        FDB    attract_picture_cycles_2 ; 7C7C  색 24, 칩 2
        FDB    attract_picture_cycles_3 ; 7C7E  색 25, 칩 2
        FDB    attract_picture_cycles_4 ; 7C80  색 27, 칩 2
attract_picture_cycles_0
        FCB    $32                      ; 7C82  색 18, 칩 2
attract_picture_cycles_0_loop
        FCB    $06,$00,$12,$06,$00,$14,$06,$00,$17 ; 7C83
        FCB    $06,$00,$19,$06,$00,$1C,$06,$00,$1F ; 7C8C
        FCB    $06,$00,$1C,$06,$00,$19,$06,$00,$17 ; 7C95
        FCB    $06,$00,$14              ; 7C9E
        FCB    $00,$00                  ; 7CA1  끝 기록
        FDB    attract_picture_cycles_0_loop ; 7CA3
attract_picture_cycles_1
        FCB    $37                      ; 7CA5  색 23, 칩 2
attract_picture_cycles_1_loop
        FCB    $06,$02,$5C,$06,$02,$1A,$06,$01,$D9 ; 7CA6
        FCB    $06,$01,$76,$06,$01,$13,$06,$00,$B1 ; 7CAF
        FCB    $06,$01,$13,$06,$01,$76,$06,$01,$D9 ; 7CB8
        FCB    $06,$02,$1A              ; 7CC1
        FCB    $00,$00                  ; 7CC4  끝 기록
        FDB    attract_picture_cycles_1_loop ; 7CC6
attract_picture_cycles_2
        FCB    $38                      ; 7CC8  색 24, 칩 2
attract_picture_cycles_2_loop
        FCB    $06,$0C,$F1,$06,$08,$D0,$06,$04,$AF ; 7CC9
        FCB    $06,$00,$8D,$06,$00,$6B,$06,$00,$4A ; 7CD2
        FCB    $06,$00,$6B,$06,$00,$8D,$06,$04,$AF ; 7CDB
        FCB    $06,$08,$D0              ; 7CE4
        FCB    $00,$00                  ; 7CE7  끝 기록
        FDB    attract_picture_cycles_2_loop ; 7CE9
attract_picture_cycles_3
        FCB    $39                      ; 7CEB  색 25, 칩 2
attract_picture_cycles_3_loop
        FCB    $06,$00,$0C,$06,$00,$0B,$06,$00,$0A ; 7CEC
        FCB    $06,$00,$09,$06,$00,$08,$06,$00,$07 ; 7CF5
        FCB    $06,$00,$08,$06,$00,$09,$06,$00,$0A ; 7CFE
        FCB    $06,$00,$0B              ; 7D07
        FCB    $00,$00                  ; 7D0A  끝 기록
        FDB    attract_picture_cycles_3_loop ; 7D0C
attract_picture_cycles_4
        FCB    $3B                      ; 7D0E  색 27, 칩 2
attract_picture_cycles_4_loop
        FCB    $06,$02,$DF,$06,$02,$9D,$06,$02,$5B ; 7D0F
        FCB    $06,$01,$F8,$06,$01,$95,$06,$01,$52 ; 7D18
        FCB    $06,$01,$95,$06,$01,$F8,$06,$02,$5B ; 7D21
        FCB    $06,$02,$9D              ; 7D2A
        FCB    $00,$00                  ; 7D2D  끝 기록
        FDB    attract_picture_cycles_4_loop ; 7D2F

* 스테이지 적의 탄, eshoot_burst_table 까지 모든 표의 인덱스: 탄 종류 +$16 (0, 2 .. $A). 이 표: 탄의 유형, 상태 바이트, 속도 바이트(EFB8).
eshoot_record_table
        FDB    eshoot_record_0          ; 7D31  탄 종류 0
        FDB    eshoot_record_0          ; 7D33  탄 종류 1
        FDB    eshoot_record_2          ; 7D35  탄 종류 2
        FDB    eshoot_record_3          ; 7D37  탄 종류 3
        FDB    eshoot_record_4          ; 7D39  탄 종류 4
        FDB    eshoot_record_5          ; 7D3B  탄 종류 5

* 탄의 시작 위치, -$0C 와 -$0A 에 더할 부호 있는 오프셋(EF5D F004)
eshoot_muzzle_table
        FDB    eshoot_muzzle_0          ; 7D3D  탄 종류 0
        FDB    eshoot_muzzle_1          ; 7D3F  탄 종류 1
        FDB    eshoot_muzzle_2          ; 7D41  탄 종류 2
        FDB    eshoot_muzzle_3          ; 7D43  탄 종류 3
        FDB    eshoot_muzzle_4          ; 7D45  탄 종류 4
        FDB    eshoot_muzzle_5          ; 7D47  탄 종류 5

* 표적이 적어도 이만큼 떨어져 있어야 함, 두 거리의 합(EF85). 인덱스: 탄 종류 / 2
eshoot_min_distance
        FCB    $10,$10,$01,$01,$01,$01  ; 7D49

* 랭크 0-5의 속도 표(F05A)
eshoot_slow_speed_table
        FDB    speeds_2px               ; 7D4F  탄 종류 0
        FDB    speeds_2px               ; 7D51  탄 종류 1
        FDB    speeds_2px               ; 7D53  탄 종류 2
        FDB    speeds_2px               ; 7D55  탄 종류 3
        FDB    speeds_2px               ; 7D57  탄 종류 4
        FDB    speeds_2px               ; 7D59  탄 종류 5

* 랭크별 연발 사이의 프레임 수, 무작위 0-15 프레임을 더함(F0AE)
eshoot_pause_table
        FDB    eshoot_frames_a          ; 7D5B  탄 종류 0
        FDB    eshoot_frames_a          ; 7D5D  탄 종류 1
        FDB    eshoot_frames_a          ; 7D5F  탄 종류 2
        FDB    eshoot_frames_a          ; 7D61  탄 종류 3
        FDB    eshoot_frames_a          ; 7D63  탄 종류 4
        FDB    eshoot_frames_b          ; 7D65  탄 종류 5

* 랭크별 연발 안의 탄 사이 프레임 수(F086)
eshoot_delay_table
        FDB    eshoot_frames_c          ; 7D67  탄 종류 0
        FDB    eshoot_frames_c          ; 7D69  탄 종류 1
        FDB    eshoot_frames_a          ; 7D6B  탄 종류 2
        FDB    eshoot_frames_a          ; 7D6D  탄 종류 3
        FDB    eshoot_frames_a          ; 7D6F  탄 종류 4
        FDB    eshoot_frames_c          ; 7D71  탄 종류 5

* 랭크별 연발당 탄 수(F09E)
eshoot_burst_table
        FDB    eshoot_burst_0           ; 7D73  탄 종류 0
        FDB    eshoot_burst_1           ; 7D75  탄 종류 1
        FDB    eshoot_burst_2           ; 7D77  탄 종류 2
        FDB    eshoot_burst_2           ; 7D79  탄 종류 3
        FDB    eshoot_burst_4           ; 7D7B  탄 종류 4
        FDB    eshoot_burst_5           ; 7D7D  탄 종류 5

* 1 = 시작 위치가 방향 -3에 따라 다름(EF51). 인덱스: 탄 종류 / 2
eshoot_muzzle_by_dir
        FCB    $01,$01,$00,$00,$00,$01  ; 7D7F

* 읽는 곳을 찾지 못함; 아래 행들처럼 줄어드는 값 16 개
unused_delays_7d85
        FCB    $DC,$DB,$DA,$D8,$D6,$D4,$D2,$D0,$CE,$CC,$CA,$C8,$C6,$C0,$A0,$80 ; 7D85

* 읽는 곳을 찾지 못함
unused_delays_7d95
        FCB    $A0,$98,$90,$88,$80,$78,$70,$68,$60,$58,$50,$48,$40,$38,$30,$28 ; 7D95

* 랭크 0-15 별 프레임 수
eshoot_frames_a
        FCB    $A0,$90,$54,$4E,$48,$42,$3C,$36,$30,$2E,$2C,$2A,$28,$26,$24,$22 ; 7DA5

* 랭크 0-15 별 프레임 수
eshoot_frames_b
        FCB    $40,$38,$1E,$1D,$1C,$1B,$1A,$19,$18,$17,$16,$14,$10,$0E,$08,$06 ; 7DB5

* 랭크 0-15 별 프레임 수
eshoot_frames_c
        FCB    $0C,$0C,$0C,$0B,$0B,$0B,$0A,$0A,$0A,$09,$09,$09,$08,$08,$07,$06 ; 7DC5

* 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 2픽셀(eshoot_place, 랭크 0-5)
speeds_2px
        FDB    $0000,$FE00              ; 7DD5  방향 0, 위
        FDB    $FF3C,$FE28              ; 7DD9  방향 1
        FDB    $FE96,$FE96              ; 7DDD  방향 2
        FDB    $FE28,$FF3C              ; 7DE1  방향 3
        FDB    $FE00,$0000              ; 7DE5  방향 4, 오른쪽
        FDB    $FE28,$00C4              ; 7DE9  방향 5
        FDB    $FE96,$016A              ; 7DED  방향 6
        FDB    $FF3C,$01D8              ; 7DF1  방향 7
        FDB    $0000,$0200              ; 7DF5  방향 8, 아래
        FDB    $00C4,$01D8              ; 7DF9  방향 9
        FDB    $016A,$016A              ; 7DFD  방향 A
        FDB    $01D8,$00C4              ; 7E01  방향 B
        FDB    $0200,$0000              ; 7E05  방향 C, 왼쪽
        FDB    $01D8,$FF3C              ; 7E09  방향 D
        FDB    $016A,$FE96              ; 7E0D  방향 E
        FDB    $00C4,$FE28              ; 7E11  방향 F

* 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 2.25 픽셀(E2A7 E7E6 F04E)
speeds_2_25px
        FDB    $0000,$FDC0              ; 7E15  방향 0, 위
        FDB    $FF24,$FDED              ; 7E19  방향 1
        FDB    $FE69,$FE69              ; 7E1D  방향 2
        FDB    $FDED,$FF24              ; 7E21  방향 3
        FDB    $FDC0,$0000              ; 7E25  방향 4, 오른쪽
        FDB    $FDED,$00DC              ; 7E29  방향 5
        FDB    $FE69,$0197              ; 7E2D  방향 6
        FDB    $FF24,$0213              ; 7E31  방향 7
        FDB    $0000,$0240              ; 7E35  방향 8, 아래
        FDB    $00DC,$0213              ; 7E39  방향 9
        FDB    $0197,$0197              ; 7E3D  방향 A
        FDB    $0213,$00DC              ; 7E41  방향 B
        FDB    $0240,$0000              ; 7E45  방향 C, 왼쪽
        FDB    $0213,$FF24              ; 7E49  방향 D
        FDB    $0197,$FE69              ; 7E4D  방향 E
        FDB    $00DC,$FDED              ; 7E51  방향 F

* 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 2.5 픽셀(E002 E7C7 ED1E F055)
speeds_2_5px
        FDB    $0000,$FD80              ; 7E55  방향 0, 위
        FDB    $FF0B,$FDB2              ; 7E59  방향 1
        FDB    $FE3C,$FE3C              ; 7E5D  방향 2
        FDB    $FDB2,$FF0B              ; 7E61  방향 3
        FDB    $FD80,$0000              ; 7E65  방향 4, 오른쪽
        FDB    $FDB2,$00F5              ; 7E69  방향 5
        FDB    $FE3C,$01C4              ; 7E6D  방향 6
        FDB    $FF0B,$024E              ; 7E71  방향 7
        FDB    $0000,$0280              ; 7E75  방향 8, 아래
        FDB    $00F5,$024E              ; 7E79  방향 9
        FDB    $01C4,$01C4              ; 7E7D  방향 A
        FDB    $024E,$00F5              ; 7E81  방향 B
        FDB    $0280,$0000              ; 7E85  방향 C, 왼쪽
        FDB    $024E,$FF0B              ; 7E89  방향 D
        FDB    $01C4,$FE3C              ; 7E8D  방향 E
        FDB    $00F5,$FDB2              ; 7E91  방향 F

* 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 3.5 픽셀(EEC3)
speeds_3_5px
        FDB    $0000,$FC80              ; 7E95  방향 0, 위
        FDB    $FEA9,$FCC6              ; 7E99  방향 1
        FDB    $FD87,$FD87              ; 7E9D  방향 2
        FDB    $FCC6,$FEA9              ; 7EA1  방향 3
        FDB    $FC80,$0000              ; 7EA5  방향 4, 오른쪽
        FDB    $FCC6,$0157              ; 7EA9  방향 5
        FDB    $FD87,$0279              ; 7EAD  방향 6
        FDB    $FEA9,$033A              ; 7EB1  방향 7
        FDB    $0000,$0380              ; 7EB5  방향 8, 아래
        FDB    $0157,$033A              ; 7EB9  방향 9
        FDB    $0279,$0279              ; 7EBD  방향 A
        FDB    $033A,$0157              ; 7EC1  방향 B
        FDB    $0380,$0000              ; 7EC5  방향 C, 왼쪽
        FDB    $033A,$FEA9              ; 7EC9  방향 D
        FDB    $0279,$FD87              ; 7ECD  방향 E
        FDB    $0157,$FCC6              ; 7ED1  방향 F

* 탄 종류 0, 1: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
eshoot_record_0
        FCB    $00,$C1,$00              ; 7ED5

* 탄 종류 0: 방향 0-15 별 오프셋, 한 줄에 네 쌍
eshoot_muzzle_0
        FCB    $0D,$00,$05,$01,$02,$03,$00,$08 ; 7ED8
        FCB    $FF,$0D,$00,$12,$02,$17,$05,$19 ; 7EE0
        FCB    $0D,$1A,$13,$19,$16,$17,$18,$12 ; 7EE8
        FCB    $19,$0D,$18,$08,$16,$03,$13,$01 ; 7EF0

* 탄 종류 0: 랭크별 연발당 탄 수
eshoot_burst_0
        FCB    $01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; 7EF8

* 탄 종류 1: 방향 0-15 별 오프셋, 한 줄에 네 쌍
eshoot_muzzle_1
        FCB    $0C,$FE,$09,$01,$06,$04,$03,$07 ; 7F08
        FCB    $00,$0A,$03,$0D,$06,$10,$09,$13 ; 7F10
        FCB    $0C,$16,$0F,$13,$12,$10,$15,$0D ; 7F18
        FCB    $1D,$0A,$1B,$04,$18,$00,$13,$01 ; 7F20

* 탄 종류 1: 랭크별 연발당 탄 수
eshoot_burst_1
        FCB    $02,$02,$02,$03,$03,$03,$03,$03,$03,$04,$04,$04,$05,$05,$06,$06 ; 7F28

* 탄 종류 2: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
eshoot_record_2
        FCB    $05,$C1,$00              ; 7F38

* 탄 종류 2: 모든 방향의 오프셋
eshoot_muzzle_2
        FCB    $1C,$08                  ; 7F3B

* 탄 종류 2, 3: 랭크별 연발당 탄 수
eshoot_burst_2
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7F3D

* 탄 종류 3: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
eshoot_record_3
        FCB    $05,$C1,$01              ; 7F4D

* 탄 종류 3: 모든 방향의 오프셋
eshoot_muzzle_3
        FCB    $04,$08                  ; 7F50

* 탄 종류 4: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
eshoot_record_4
        FCB    $00,$81,$00              ; 7F52

* 탄 종류 4: 모든 방향의 오프셋
eshoot_muzzle_4
        FCB    $09,$12                  ; 7F55

* 탄 종류 4: 랭크별 연발당 탄 수
eshoot_burst_4
        FCB    $01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; 7F57

* 탄 종류 5: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
eshoot_record_5
        FCB    $00,$C1,$00              ; 7F67

* 탄 종류 5: 방향 0-15 별 오프셋, 한 줄에 네 쌍
eshoot_muzzle_5
        FCB    $50,$04,$4D,$07,$4A,$0A,$47,$0D ; 7F6A
        FCB    $44,$10,$47,$13,$4A,$16,$4D,$19 ; 7F72
        FCB    $50,$1C,$53,$19,$58,$1A,$5B,$18 ; 7F7A
        FCB    $5E,$08,$59,$0D,$56,$0A,$53,$07 ; 7F82

* 탄 종류 5: 랭크별 연발당 탄 수
eshoot_burst_5
        FCB    $03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$04,$05 ; 7F8A

* 빈 곳: 뱅크 끝까지 $FF
        FILL   $FF,102                  ; 7F9A
