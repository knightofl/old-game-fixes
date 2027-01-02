* music_drums - 시작 주소 $8653
* 드럼 소리 루틴.

* 드럼 루틴 1-15 (music_drum_table). 드럼 모드 트랙의 음표 바이트가 시작한다. 입력: X = 트랙 기록. 기록의 +9에 다음 틱부터 쓸 루틴이 들어간다.
* 각 루틴은 매개변수 블록을 싣고 음높이를 정한 뒤 단계적으로 떨어뜨리며, 끝나면 키 오프. 트랙의 다음 이벤트가 그 전에 끊을 수도 있다.
* 드럼 3: 음높이 50반음, 8틱마다 -1/2반음, 64단계. 어느 곡도 쓰지 않음
drum3_start
        LDU    #drum3_params            ; 8653 ce8638
        JSR    ym_load_drum             ; 8656 bd83fc
        LDD    #$0C80                   ; 8659 cc0c80  음높이
        STD    >drum3_pitch             ; 865C fd60bb
        JSR    ym_set_pitch             ; 865F bd850c
        LDA    #$40                     ; 8662 8640  단계 수
        STA    >drum3_steps             ; 8664 b760ba
        LDA    #$08                     ; 8667 8608  단계당 틱
        STA    >drum3_timer             ; 8669 b760bd
        LDU    #drum3_tick              ; 866C ce8674  다음 틱부터
        STU    <<9,X                    ; 866F ef09
        JSR    ym_key_on                ; 8671 bd84e3
drum3_tick
        DEC    >drum3_timer             ; 8674 7a60bd
        BNE    loc_8697                 ; 8677 261e  단계가 안 끝남
        LDA    #$08                     ; 8679 8608
        STA    >drum3_timer             ; 867B b760bd
        LDD    #$FFE0                   ; 867E ccffe0  반음의 절반 아래로
        ADDD   >drum3_pitch             ; 8681 f360bb
        STD    >drum3_pitch             ; 8684 fd60bb
        JSR    ym_set_pitch             ; 8687 bd850c
        DEC    >drum3_steps             ; 868A 7a60ba  마지막 단계?
        BNE    loc_8697                 ; 868D 2608
        JSR    ym_key_off               ; 868F bd84fc  끝: 무음
        LDU    #drum_idle               ; 8692 ce86f7  더 할 일 없음
        STU    <<9,X                    ; 8695 ef09
loc_8697
        RTS                             ; 8697 39

* 드럼 1의 매개변수 블록
drum1_params
        FCB    $FE,$00,$00              ; 8698  왼쪽+오른쪽, 피드백 7, 연결 6
        FCB    $0F,$0A,$1F,$00,$00,$F8  ; 869B  M1: DT1 0 MUL 15, TL 10, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 15 RR 8
        FCB    $00,$8C,$1F,$16,$00,$F8  ; 86A1  C1 (캐리어): DT1 0 MUL 0, TL 12 + 감쇠, KS 0 AR 31, D1R 22, DT2 0 D2R 0, D1L 15 RR 8
        FCB    $01,$90,$1F,$12,$00,$F8  ; 86A7  M2 (캐리어): DT1 0 MUL 1, TL 16 + 감쇠, KS 0 AR 31, D1R 18, DT2 0 D2R 0, D1L 15 RR 8
        FCB    $01,$90,$1F,$12,$00,$F8  ; 86AD  C2 (캐리어): DT1 0 MUL 1, TL 16 + 감쇠, KS 0 AR 31, D1R 18, DT2 0 D2R 0, D1L 15 RR 8

* 드럼 1: 음높이 29 반음, 4틱마다 -1/4반음, 128 단계(117 단계 뒤 0 아래로 내려감). 어느 곡도 쓰지 않음
drum1_start
        LDU    #drum1_params            ; 86B3 ce8698
        JSR    ym_load_drum             ; 86B6 bd83fc
        LDD    #$0750                   ; 86B9 cc0750  음높이
        STD    >drum1_pitch             ; 86BC fd60be
        JSR    ym_set_pitch             ; 86BF bd850c
        LDA    #$80                     ; 86C2 8680  단계 수
        STA    >drum1_steps             ; 86C4 b760c0
        LDA    #$04                     ; 86C7 8604  단계당 틱
        STA    >drum1_timer             ; 86C9 b760c1
        LDU    #drum1_tick              ; 86CC ce86d4  다음 틱부터
        STU    <<9,X                    ; 86CF ef09
        JSR    ym_key_on                ; 86D1 bd84e3
drum1_tick
        DEC    >drum1_timer             ; 86D4 7a60c1
        BNE    drum_idle                ; 86D7 261e  단계가 안 끝남
        LDA    #$04                     ; 86D9 8604
        STA    >drum1_timer             ; 86DB b760c1
        LDD    #$FFF0                   ; 86DE ccfff0  반음의 1/4 아래로
        ADDD   >drum1_pitch             ; 86E1 f360be
        STD    >drum1_pitch             ; 86E4 fd60be
        JSR    ym_set_pitch             ; 86E7 bd850c
        DEC    >drum1_steps             ; 86EA 7a60c0  마지막 단계?
        BNE    drum_idle                ; 86ED 2608
        JSR    ym_key_off               ; 86EF bd84fc
        LDU    #drum_idle               ; 86F2 ce86f7  끝
        STU    <<9,X                    ; 86F5 ef09

* 끝난 모든 드럼의 틱 루틴
drum_idle
        RTS                             ; 86F7 39

* 드럼 2의 매개변수 블록
drum2_params
        FCB    $C3,$00,$00              ; 86F8  왼쪽+오른쪽, 피드백 0, 연결 3
        FCB    $46,$2A,$14,$00,$00,$FF  ; 86FB  M1: DT1 4 MUL 6, TL 42, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $45,$08,$1E,$07,$C8,$89  ; 8701  C1: DT1 4 MUL 5, TL 8, KS 0 AR 30, D1R 7, DT2 3 D2R 8, D1L 8 RR 9
        FCB    $43,$08,$1C,$14,$00,$FF  ; 8707  M2: DT1 4 MUL 3, TL 8, KS 0 AR 28, D1R 20, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $40,$95,$12,$12,$C0,$F5  ; 870D  C2 (캐리어): DT1 4 MUL 0, TL 21 + 감쇠, KS 0 AR 18, D1R 18, DT2 3 D2R 0, D1L 15 RR 5

* 드럼 2: 일정한 음높이, 74 반음, 87 틱. 어느 곡도 쓰지 않음
drum2_start
        LDU    #drum2_params            ; 8713 ce86f8
        JSR    ym_load_drum             ; 8716 bd83fc
        LDD    #$1280                   ; 8719 cc1280  음높이
        JSR    ym_set_pitch             ; 871C bd850c
        LDA    #$57                     ; 871F 8657  길이(틱)
        STA    >drum2_timer             ; 8721 b760c2
        LDU    #drum2_tick              ; 8724 ce872c  다음 틱부터
        STU    <<9,X                    ; 8727 ef09
        JSR    ym_key_on                ; 8729 bd84e3
drum2_tick
        DEC    >drum2_timer             ; 872C 7a60c2
        BNE    loc_8739                 ; 872F 2608  아직 울림
        JSR    ym_key_off               ; 8731 bd84fc
        LDU    #drum_idle               ; 8734 ce86f7  끝
        STU    <<9,X                    ; 8737 ef09
loc_8739
        RTS                             ; 8739 39

* 아래의 쓰이지 않는 드럼의 매개변수 블록
drumu1_params
        FCB    $FC,$00,$00              ; 873A  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $0F,$08,$1F,$00,$00,$F8  ; 873D  M1: DT1 0 MUL 15, TL 8, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 15 RR 8
        FCB    $00,$8B,$17,$11,$11,$DC  ; 8743  C1 (캐리어): DT1 0 MUL 0, TL 11 + 감쇠, KS 0 AR 23, D1R 17, DT2 0 D2R 17, D1L 13 RR 12
        FCB    $00,$08,$1F,$18,$00,$48  ; 8749  M2: DT1 0 MUL 0, TL 8, KS 0 AR 31, D1R 24, DT2 0 D2R 0, D1L 4 RR 8
        FCB    $00,$9B,$1F,$13,$10,$DC  ; 874F  C2 (캐리어): DT1 0 MUL 0, TL 27 + 감쇠, KS 0 AR 31, D1R 19, DT2 0 D2R 16, D1L 13 RR 12

* 쓰이지 않음: 표 항목 없음. 15 번과 비슷한 드럼: 50 반음, 8틱마다 -1/2반음, 64 단계
drumu1_start
        LDU    #drumu1_params           ; 8755 ce873a
        JSR    ym_load_drum             ; 8758 bd83fc
        LDD    #$0C80                   ; 875B cc0c80  음높이
        STD    >drumu1_pitch            ; 875E fd60c4
        JSR    ym_set_pitch             ; 8761 bd850c
        LDA    #$40                     ; 8764 8640  단계 수
        STA    >drumu1_steps            ; 8766 b760c3
        LDA    #$08                     ; 8769 8608  단계당 틱
        STA    >drumu1_timer            ; 876B b760c6
        LDU    #drumu1_tick             ; 876E ce8776  다음 틱부터
        STU    <<9,X                    ; 8771 ef09
        JSR    ym_key_on                ; 8773 bd84e3
drumu1_tick
        DEC    >drumu1_timer            ; 8776 7a60c6
        BNE    loc_8799                 ; 8779 261e  단계가 안 끝남
        LDA    #$08                     ; 877B 8608
        STA    >drumu1_timer            ; 877D b760c6
        LDD    #$FFE0                   ; 8780 ccffe0  반음의 절반 아래로
        ADDD   >drumu1_pitch            ; 8783 f360c4
        STD    >drumu1_pitch            ; 8786 fd60c4
        JSR    ym_set_pitch             ; 8789 bd850c
        DEC    >drumu1_steps            ; 878C 7a60c3  마지막 단계?
        BNE    loc_8799                 ; 878F 2608
        JSR    ym_key_off               ; 8791 bd84fc
        LDU    #drum_idle               ; 8794 ce86f7  끝
        STU    <<9,X                    ; 8797 ef09
loc_8799
        RTS                             ; 8799 39

* 아래의 쓰이지 않는 드럼의 매개변수 블록
drumu2_params
        FCB    $F2,$00,$00              ; 879A  왼쪽+오른쪽, 피드백 6, 연결 2
        FCB    $4F,$04,$1A,$10,$04,$15  ; 879D  M1: DT1 4 MUL 15, TL 4, KS 0 AR 26, D1R 16, DT2 0 D2R 4, D1L 1 RR 5
        FCB    $40,$17,$12,$10,$12,$6C  ; 87A3  C1: DT1 4 MUL 0, TL 23, KS 0 AR 18, D1R 16, DT2 0 D2R 18, D1L 6 RR 12
        FCB    $40,$1A,$10,$10,$12,$78  ; 87A9  M2: DT1 4 MUL 0, TL 26, KS 0 AR 16, D1R 16, DT2 0 D2R 18, D1L 7 RR 8
        FCB    $40,$A0,$10,$0A,$12,$29  ; 87AF  C2 (캐리어): DT1 4 MUL 0, TL 32 + 감쇠, KS 0 AR 16, D1R 10, DT2 0 D2R 18, D1L 2 RR 9

* 쓰이지 않음: 표 항목 없음. 일정한 음높이, 72 반음, 192 틱
drumu2_start
        LDU    #drumu2_params           ; 87B5 ce879a
        JSR    ym_load_drum             ; 87B8 bd83fc
        LDD    #$1200                   ; 87BB cc1200  음높이
        JSR    ym_set_pitch             ; 87BE bd850c
        LDA    #$C0                     ; 87C1 86c0  길이(틱)
        STA    >drumu2_timer            ; 87C3 b760c7
        LDU    #drumu2_tick             ; 87C6 ce87ce  다음 틱부터
        STU    <<9,X                    ; 87C9 ef09
        JSR    ym_key_on                ; 87CB bd84e3
drumu2_tick
        DEC    >drumu2_timer            ; 87CE 7a60c7
        BNE    loc_87DB                 ; 87D1 2608  아직 울림
        JSR    ym_key_off               ; 87D3 bd84fc
        LDU    #drum_idle               ; 87D6 ce86f7  끝
        STU    <<9,X                    ; 87D9 ef09
loc_87DB
        RTS                             ; 87DB 39

* 드럼 4, 7, 8의 음색, ym_load_voice 가 싣는다: TL에 마스터 음량이 빠져 있고 페이드되지 않음
drum4_params
        FCB    $FC,$00,$50              ; 87DC  왼쪽+오른쪽, 피드백 7, 연결 4, PMS 5 AMS 0
        FCB    $31,$2D,$1F,$8F,$C0,$F9  ; 87DF  M1: DT1 3 MUL 1, TL 45, KS 0 AR 31, AM D1R 15, DT2 3 D2R 0, D1L 15 RR 9
        FCB    $42,$2A,$0F,$88,$00,$09  ; 87E5  C1 (캐리어): DT1 4 MUL 2, TL 42, KS 0 AR 15, AM D1R 8, DT2 0 D2R 0, D1L 0 RR 9
        FCB    $30,$2D,$19,$90,$40,$79  ; 87EB  M2: DT1 3 MUL 0, TL 45, KS 0 AR 25, AM D1R 16, DT2 1 D2R 0, D1L 7 RR 9
        FCB    $42,$15,$0D,$88,$00,$19  ; 87F1  C2 (캐리어): DT1 4 MUL 2, TL 21, KS 0 AR 13, AM D1R 8, DT2 0 D2R 0, D1L 1 RR 9

* YM 레지스터, 값의 쌍: 드럼 4와 7의 비브라토. 0, 0 = 끝
drum4_lfo
        FCB    $18,$C8                  ; 87F7  LFO 주파수
        FCB    $19,$D6                  ; 87F9  음높이 변조 깊이 $56
        FCB    $19,$00                  ; 87FB  진폭 변조 깊이 0
        FCB    $1B,$02                  ; 87FD  삼각파
        FCB    $00,$00                  ; 87FF

* 드럼 4와 7: 비브라토가 있는 음, 256 틱: 4틱짜리 42 단계는 일정, 그 뒤 하강. 어느 곡도 쓰지 않음
drum4_start
        LDD    #$14C0                   ; 8801 cc14c0  83반음
        JMP    loc_880A                 ; 8804 7e880a

drum7_start
        LDD    #$1500                   ; 8807 cc1500  84반음
loc_880A
        STD    >drum4_pitch             ; 880A fd60ca
        JSR    ym_set_pitch             ; 880D bd850c
        LDU    #drum4_lfo               ; 8810 ce87f7  LFO: 모든 채널에 적용됨
        JSR    ym_write_list            ; 8813 bd839d
        LDU    #drum4_params            ; 8816 ce87dc  음색
        JSR    ym_load_voice            ; 8819 bd83a8
        LDA    #$04                     ; 881C 8604  단계당 틱
        STA    >drum4_timer             ; 881E b760c8
        LDA    #$40                     ; 8821 8640  단계 수
        STA    >drum4_steps             ; 8823 b760c9
        CLR    >drum4_falling           ; 8826 7f60cc  아직 하강 전
        LDU    #drum4_tick              ; 8829 ce8831  다음 틱부터
        STU    <<9,X                    ; 882C ef09
        JSR    ym_key_on                ; 882E bd84e3
drum4_tick
        DEC    >drum4_timer             ; 8831 7a60c8
        BNE    loc_8864                 ; 8834 262e  단계가 안 끝남
        LDA    #$04                     ; 8836 8604
        STA    >drum4_timer             ; 8838 b760c8
        LDA    >drum4_falling           ; 883B b660cc
        BEQ    loc_884C                 ; 883E 270c  음높이 아직 일정
        LDD    >drum4_pitch             ; 8840 fc60ca
        ADDD   #$FFDB                   ; 8843 c3ffdb  약 0.6반음 아래로
        STD    >drum4_pitch             ; 8846 fd60ca
        JSR    ym_set_pitch             ; 8849 bd850c
loc_884C
        DEC    >drum4_steps             ; 884C 7a60c9  마지막 단계?
        BEQ    loc_885C                 ; 884F 270b
        LDA    #$16                     ; 8851 8616  22 단계 남음: 하강 시작
        CMPA   >drum4_steps             ; 8853 b160c9
        BNE    loc_8864                 ; 8856 260c
        INC    >drum4_falling           ; 8858 7c60cc
        RTS                             ; 885B 39
loc_885C
        JSR    ym_key_off               ; 885C bd84fc
        LDU    #drum_idle               ; 885F ce86f7  끝
        STU    <<9,X                    ; 8862 ef09
loc_8864
        RTS                             ; 8864 39

* 드럼 8: 사이렌 같은 미끄러짐: 68 반음에서 83.5 까지 오르고 67.5 까지 내렸다가 80.5 까지 오름. 3틱마다 1/2반음. 어느 곡도 쓰지 않음
drum8_start
        LDU    #drum4_params            ; 8865 ce87dc  드럼 4와 같은 음색
        JSR    ym_load_voice            ; 8868 bd83a8
        LDD    #$1100                   ; 886B cc1100  음높이
        STD    >drum8_pitch             ; 886E fd60cf
        JSR    ym_set_pitch             ; 8871 bd850c
        LDA    #$03                     ; 8874 8603  단계당 틱
        STA    >drum8_timer             ; 8876 b760cd
        LDA    #$28                     ; 8879 8628  40 단계, 마지막 9단계는 변화 없음
        STA    >drum8_steps             ; 887B b760ce
        JSR    ym_key_on                ; 887E bd84e3
        LDU    #drum8_up                ; 8881 ce8886  다음 틱부터: 상승
        STU    <<9,X                    ; 8884 ef09
drum8_up
        DEC    >drum8_timer             ; 8886 7a60cd
        BNE    loc_88F8                 ; 8889 266d  단계가 안 끝남
        LDA    #$03                     ; 888B 8603
        STA    >drum8_timer             ; 888D b760cd
        LDD    >drum8_pitch             ; 8890 fc60cf
        ADDD   #$0020                   ; 8893 c30020  반음의 절반 위로
        CMPD   #$1500                   ; 8896 10831500  한계: 84 반음
        BEQ    loc_88A2                 ; 889A 2706
        STD    >drum8_pitch             ; 889C fd60cf
        JSR    ym_set_pitch             ; 889F bd850c
loc_88A2
        DEC    >drum8_steps             ; 88A2 7a60ce
        BNE    loc_88F8                 ; 88A5 2651  단계가 남음
        LDA    #$20                     ; 88A7 8620  32 단계 하강
        STA    >drum8_steps             ; 88A9 b760ce
        LDU    #drum8_down              ; 88AC ce88b2  다음 부분
        STU    <<9,X                    ; 88AF ef09
        RTS                             ; 88B1 39
drum8_down
        DEC    >drum8_timer             ; 88B2 7a60cd
        BNE    loc_88F8                 ; 88B5 2641  단계가 안 끝남
        LDA    #$03                     ; 88B7 8603
        STA    >drum8_timer             ; 88B9 b760cd
        LDD    >drum8_pitch             ; 88BC fc60cf
        ADDD   #$FFE0                   ; 88BF c3ffe0  반음의 절반 아래로
        STD    >drum8_pitch             ; 88C2 fd60cf
        JSR    ym_set_pitch             ; 88C5 bd850c
        DEC    >drum8_steps             ; 88C8 7a60ce
        BNE    loc_88F8                 ; 88CB 262b  단계가 남음
        LDU    #drum8_up2               ; 88CD ce88d3  다음 부분
        STU    <<9,X                    ; 88D0 ef09
        RTS                             ; 88D2 39
drum8_up2
        DEC    >drum8_timer             ; 88D3 7a60cd
        BNE    loc_88F8                 ; 88D6 2620  단계가 안 끝남
        LDA    #$03                     ; 88D8 8603
        STA    >drum8_timer             ; 88DA b760cd
        LDD    >drum8_pitch             ; 88DD fc60cf
        ADDD   #$0020                   ; 88E0 c30020  반음의 절반 위로
        CMPD   #$1440                   ; 88E3 10831440  81 반음에서 끝
        BEQ    loc_88F0                 ; 88E7 2707
        STD    >drum8_pitch             ; 88E9 fd60cf
        JSR    ym_set_pitch             ; 88EC bd850c
        RTS                             ; 88EF 39
loc_88F0
        JSR    ym_key_off               ; 88F0 bd84fc  끝: 무음
        LDU    #drum_idle               ; 88F3 ce86f7
        STU    <<9,X                    ; 88F6 ef09
loc_88F8
        RTS                             ; 88F8 39

* 드럼 9의 매개변수 블록
drum9_params
        FCB    $FE,$00,$00              ; 88F9  왼쪽+오른쪽, 피드백 7, 연결 6
        FCB    $40,$00,$1F,$00,$00,$0C  ; 88FC  M1: DT1 4 MUL 0, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $41,$86,$18,$18,$00,$FB  ; 8902  C1 (캐리어): DT1 4 MUL 1, TL 6 + 감쇠, KS 0 AR 24, D1R 24, DT2 0 D2R 0, D1L 15 RR 11
        FCB    $41,$88,$1D,$18,$0C,$16  ; 8908  M2 (캐리어): DT1 4 MUL 1, TL 8 + 감쇠, KS 0 AR 29, D1R 24, DT2 0 D2R 12, D1L 1 RR 6
        FCB    $41,$88,$1A,$18,$0C,$16  ; 890E  C2 (캐리어): DT1 4 MUL 1, TL 8 + 감쇠, KS 0 AR 26, D1R 24, DT2 0 D2R 12, D1L 1 RR 6

* 드럼 9: 음높이 44 반음, 2틱마다 -1/4반음, 128 단계
drum9_start
        LDU    #drum9_params            ; 8914 ce88f9
        JSR    ym_load_drum             ; 8917 bd83fc
        LDD    #$0B00                   ; 891A cc0b00  음높이
        STD    >drum9_pitch             ; 891D fd60d1
        JSR    ym_set_pitch             ; 8920 bd850c
        LDA    #$80                     ; 8923 8680  단계 수
        STA    >drum9_steps             ; 8925 b760d3
        LDA    #$02                     ; 8928 8602  단계당 틱
        STA    >drum9_timer             ; 892A b760d4
        LDU    #drum9_tick              ; 892D ce8935  다음 틱부터
        STU    <<9,X                    ; 8930 ef09
        JSR    ym_key_on                ; 8932 bd84e3
drum9_tick
        DEC    >drum9_timer             ; 8935 7a60d4
        BNE    loc_8958                 ; 8938 261e  단계가 안 끝남
        LDA    #$02                     ; 893A 8602
        STA    >drum9_timer             ; 893C b760d4
        LDD    #$FFF0                   ; 893F ccfff0  반음의 1/4 아래로
        ADDD   >drum9_pitch             ; 8942 f360d1
        STD    >drum9_pitch             ; 8945 fd60d1
        JSR    ym_set_pitch             ; 8948 bd850c
        DEC    >drum9_steps             ; 894B 7a60d3  마지막 단계?
        BNE    loc_8958                 ; 894E 2608
        JSR    ym_key_off               ; 8950 bd84fc
        LDU    #drum_idle               ; 8953 ce86f7  끝
        STU    <<9,X                    ; 8956 ef09
loc_8958
        RTS                             ; 8958 39

* 드럼 10의 매개변수 블록
drum10_params
        FCB    $C3,$00,$00              ; 8959  왼쪽+오른쪽, 피드백 0, 연결 3
        FCB    $46,$2A,$1F,$00,$00,$FF  ; 895C  M1: DT1 4 MUL 6, TL 42, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $45,$0F,$14,$07,$C8,$88  ; 8962  C1: DT1 4 MUL 5, TL 15, KS 0 AR 20, D1R 7, DT2 3 D2R 8, D1L 8 RR 8
        FCB    $43,$0F,$14,$14,$00,$FF  ; 8968  M2: DT1 4 MUL 3, TL 15, KS 0 AR 20, D1R 20, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $40,$86,$14,$12,$C0,$F5  ; 896E  C2 (캐리어): DT1 4 MUL 0, TL 6 + 감쇠, KS 0 AR 20, D1R 18, DT2 3 D2R 0, D1L 15 RR 5

* 드럼 10 : 일정한 음높이, 72 반음, 87 틱
drum10_start
        LDU    #drum10_params           ; 8974 ce8959
        JSR    ym_load_drum             ; 8977 bd83fc
        LDD    #$1200                   ; 897A cc1200  음높이
        JSR    ym_set_pitch             ; 897D bd850c
        LDA    #$57                     ; 8980 8657  길이(틱)
        STA    >drum10_timer            ; 8982 b760d5
        LDU    #drum10_tick             ; 8985 ce898d  다음 틱부터
        STU    <<9,X                    ; 8988 ef09
        JSR    ym_key_on                ; 898A bd84e3
drum10_tick
        DEC    >drum10_timer            ; 898D 7a60d5
        BNE    loc_899A                 ; 8990 2608  아직 울림
        JSR    ym_key_off               ; 8992 bd84fc
        LDU    #drum_idle               ; 8995 ce86f7  끝
        STU    <<9,X                    ; 8998 ef09
loc_899A
        RTS                             ; 899A 39

* 드럼 11의 매개변수 블록
drum11_params
        FCB    $FC,$00,$00              ; 899B  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $4E,$0E,$1F,$1F,$40,$10  ; 899E  M1: DT1 4 MUL 14, TL 14, KS 0 AR 31, D1R 31, DT2 1 D2R 0, D1L 1 RR 0
        FCB    $42,$88,$9F,$1F,$84,$12  ; 89A4  C1 (캐리어): DT1 4 MUL 2, TL 8 + 감쇠, KS 2 AR 31, D1R 31, DT2 2 D2R 4, D1L 1 RR 2
        FCB    $71,$08,$19,$1C,$85,$33  ; 89AA  M2: DT1 7 MUL 1, TL 8, KS 0 AR 25, D1R 28, DT2 2 D2R 5, D1L 3 RR 3
        FCB    $40,$8A,$9F,$1F,$C5,$72  ; 89B0  C2 (캐리어): DT1 4 MUL 0, TL 10 + 감쇠, KS 2 AR 31, D1R 31, DT2 3 D2R 5, D1L 7 RR 2

* 드럼 11 : 일정한 음높이, 74 반음
drum11_start
        LDU    #drum11_params           ; 89B6 ce899b
        JSR    ym_load_drum             ; 89B9 bd83fc
        LDD    #$1280                   ; 89BC cc1280  음높이
        JSR    ym_set_pitch             ; 89BF bd850c
        LDA    #$2B                     ; 89C2 862b  버그, 입증됨: 43 틱을 의도했지만 이것은 드럼 10 의 타이머다. 아래에서 쓰는 타이머는 설정되지 않는다: 27-255 틱으로 측정함, 거의 들리지 않음
        STA    >drum10_timer            ; 89C4 b760d5
        LDU    #drum11_tick             ; 89C7 ce89cf  다음 틱부터
        STU    <<9,X                    ; 89CA ef09
        JSR    ym_key_on                ; 89CC bd84e3
drum11_tick
        DEC    >drum11_timer            ; 89CF 7a60d6  0부터, 또는 지난 타격이 끊긴 값부터 센다
        BNE    loc_89DC                 ; 89D2 2608
        JSR    ym_key_off               ; 89D4 bd84fc
        LDU    #drum_idle               ; 89D7 ce86f7  끝
        STU    <<9,X                    ; 89DA ef09
loc_89DC
        RTS                             ; 89DC 39

* 드럼 12의 매개변수 블록
drum12_params
        FCB    $C4,$00,$00              ; 89DD  왼쪽+오른쪽, 피드백 0, 연결 4
        FCB    $46,$13,$1F,$1F,$00,$05  ; 89E0  M1: DT1 4 MUL 6, TL 19, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $32,$92,$1F,$0A,$80,$F5  ; 89E6  C1 (캐리어): DT1 3 MUL 2, TL 18 + 감쇠, KS 0 AR 31, D1R 10, DT2 2 D2R 0, D1L 15 RR 5
        FCB    $46,$08,$1F,$1F,$00,$01  ; 89EC  M2: DT1 4 MUL 6, TL 8, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 1
        FCB    $72,$92,$1F,$0A,$40,$F5  ; 89F2  C2 (캐리어): DT1 7 MUL 2, TL 18 + 감쇠, KS 0 AR 31, D1R 10, DT2 1 D2R 0, D1L 15 RR 5

* 드럼 12 : 일정한 음높이, 81 반음. 어느 곡도 쓰지 않음
drum12_start
        LDU    #drum12_params           ; 89F8 ce89dd
        JSR    ym_load_drum             ; 89FB bd83fc
        LDD    #$1440                   ; 89FE cc1440  음높이
        JSR    ym_set_pitch             ; 8A01 bd850c
        LDA    #$40                     ; 8A04 8640  드럼 11 과 같은 버그: 64 틱을 드럼 10 의 타이머에 쓴다. 영향 없음, 이 드럼을 쓰는 곡이 없음
        STA    >drum10_timer            ; 8A06 b760d5
        LDU    #drum12_tick             ; 8A09 ce8a11  다음 틱부터
        STU    <<9,X                    ; 8A0C ef09
        JSR    ym_key_on                ; 8A0E bd84e3
drum12_tick
        DEC    >drum12_timer            ; 8A11 7a60d7  설정되지 않음
        BNE    loc_8A1E                 ; 8A14 2608
        JSR    ym_key_off               ; 8A16 bd84fc
        LDU    #drum_idle               ; 8A19 ce86f7  끝
        STU    <<9,X                    ; 8A1C ef09
loc_8A1E
        RTS                             ; 8A1E 39

* 드럼 13의 매개변수 블록
drum13_params
        FCB    $F6,$00,$00              ; 8A1F  왼쪽+오른쪽, 피드백 6, 연결 6
        FCB    $46,$00,$1F,$00,$00,$0C  ; 8A22  M1: DT1 4 MUL 6, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $41,$80,$1A,$11,$00,$FF  ; 8A28  C1 (캐리어): DT1 4 MUL 1, TL 0 + 감쇠, KS 0 AR 26, D1R 17, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $41,$80,$1D,$10,$13,$1F  ; 8A2E  M2 (캐리어): DT1 4 MUL 1, TL 0 + 감쇠, KS 0 AR 29, D1R 16, DT2 0 D2R 19, D1L 1 RR 15
        FCB    $41,$80,$1A,$10,$13,$1F  ; 8A34  C2 (캐리어): DT1 4 MUL 1, TL 0 + 감쇠, KS 0 AR 26, D1R 16, DT2 0 D2R 19, D1L 1 RR 15

* 드럼 13 : 음 $38 (옥타브 3, 반음 8), 그 뒤 8틱마다 5씩 감소: 거친 하강. 하위 니블이 15 까지 세고 값 12-15 는 다음 옥타브의 음이기 때문
drum13_start
        LDU    #drum13_params           ; 8A3A ce8a1f
        JSR    ym_load_drum             ; 8A3D bd83fc
        LDA    #$38                     ; 8A40 8638  옥타브 3, A
        STA    >drum13_note             ; 8A42 b760d9
        JSR    ym_set_note              ; 8A45 bdf39d
        LDA    #$40                     ; 8A48 8640  단계 수. 12 단계 뒤 음이 0 아래로 넘어가 옥타브 7이 됨
        STA    >drum13_steps            ; 8A4A b760d8
        LDA    #$08                     ; 8A4D 8608  단계당 틱
        STA    >drum13_timer            ; 8A4F b760db
        LDU    #drum13_tick             ; 8A52 ce8a5a  다음 틱부터
        STU    <<9,X                    ; 8A55 ef09
        JSR    ym_key_on                ; 8A57 bd84e3
drum13_tick
        DEC    >drum13_timer            ; 8A5A 7a60db
        BNE    loc_8A7C                 ; 8A5D 261d  단계가 안 끝남
        LDA    #$08                     ; 8A5F 8608
        STA    >drum13_timer            ; 8A61 b760db
        LDA    #$FB                     ; 8A64 86fb  음 코드 - 5
        ADDA   >drum13_note             ; 8A66 bb60d9
        STA    >drum13_note             ; 8A69 b760d9
        JSR    ym_set_note              ; 8A6C bdf39d
        DEC    >drum13_steps            ; 8A6F 7a60d8  마지막 단계?
        BNE    loc_8A7C                 ; 8A72 2608
        JSR    ym_key_off               ; 8A74 bd84fc
        LDU    #drum_idle               ; 8A77 ce86f7  끝
        STU    <<9,X                    ; 8A7A ef09
loc_8A7C
        RTS                             ; 8A7C 39

* 드럼 14의 매개변수 블록, 모노: 양쪽
drum14_params
        FCB    $FE,$00,$00              ; 8A7D  왼쪽+오른쪽, 피드백 7, 연결 6
        FCB    $4F,$00,$1F,$00,$00,$0C  ; 8A80  M1: DT1 4 MUL 15, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $42,$87,$1F,$18,$00,$FB  ; 8A86  C1 (캐리어): DT1 4 MUL 2, TL 7 + 감쇠, KS 0 AR 31, D1R 24, DT2 0 D2R 0, D1L 15 RR 11
        FCB    $42,$87,$1F,$18,$0C,$16  ; 8A8C  M2 (캐리어): DT1 4 MUL 2, TL 7 + 감쇠, KS 0 AR 31, D1R 24, DT2 0 D2R 12, D1L 1 RR 6
        FCB    $42,$87,$1F,$18,$0C,$16  ; 8A92  C2 (캐리어): DT1 4 MUL 2, TL 7 + 감쇠, KS 0 AR 31, D1R 24, DT2 0 D2R 12, D1L 1 RR 6

* 드럼 14 의 매개변수 블록, 스테레오: 왼쪽
drum14_params_stereo
        FCB    $7E,$00,$00              ; 8A98  왼쪽, 피드백 7, 연결 6
        FCB    $4F,$00,$1F,$00,$00,$0C  ; 8A9B  M1: DT1 4 MUL 15, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $42,$84,$1F,$18,$00,$FB  ; 8AA1  C1 (캐리어): DT1 4 MUL 2, TL 4 + 감쇠, KS 0 AR 31, D1R 24, DT2 0 D2R 0, D1L 15 RR 11
        FCB    $42,$84,$1F,$18,$0C,$16  ; 8AA7  M2 (캐리어): DT1 4 MUL 2, TL 4 + 감쇠, KS 0 AR 31, D1R 24, DT2 0 D2R 12, D1L 1 RR 6
        FCB    $42,$84,$1F,$18,$0C,$16  ; 8AAD  C2 (캐리어): DT1 4 MUL 2, TL 4 + 감쇠, KS 0 AR 31, D1R 24, DT2 0 D2R 12, D1L 1 RR 6

* 드럼 14 : 음높이 40 반음, 틱마다 -1/16 반음, 192 단계. 스테레오에서는 왼쪽
drum14_start
        TST    >stereo_mode             ; 8AB3 7d6035  스테레오?
        BEQ    loc_8ABD                 ; 8AB6 2705
        LDU    #drum14_params_stereo    ; 8AB8 ce8a98
        BRA    loc_8AC0                 ; 8ABB 2003
loc_8ABD
        LDU    #drum14_params           ; 8ABD ce8a7d
loc_8AC0
        JSR    ym_load_drum             ; 8AC0 bd83fc
        LDD    #$0A00                   ; 8AC3 cc0a00  음높이
        STD    >drum14_pitch            ; 8AC6 fd60dd
        JSR    ym_set_pitch             ; 8AC9 bd850c
        LDA    #$C0                     ; 8ACC 86c0  단계 수
        STA    >drum14_steps            ; 8ACE b760dc
        LDA    #$01                     ; 8AD1 8601  틱마다 한 단계
        STA    >drum14_timer            ; 8AD3 b760df
        LDU    #drum14_tick             ; 8AD6 ce8ade  다음 틱부터
        STU    <<9,X                    ; 8AD9 ef09
        JSR    ym_key_on                ; 8ADB bd84e3
drum14_tick
        DEC    >drum14_timer            ; 8ADE 7a60df
        BNE    loc_8B01                 ; 8AE1 261e  분기하지 않음: 단계당 1틱
        LDA    #$01                     ; 8AE3 8601
        STA    >drum14_timer            ; 8AE5 b760df
        LDD    #$FFFC                   ; 8AE8 ccfffc  1/16반음 아래로
        ADDD   >drum14_pitch            ; 8AEB f360dd
        STD    >drum14_pitch            ; 8AEE fd60dd
        JSR    ym_set_pitch             ; 8AF1 bd850c
        DEC    >drum14_steps            ; 8AF4 7a60dc  마지막 단계?
        BNE    loc_8B01                 ; 8AF7 2608
        JSR    ym_key_off               ; 8AF9 bd84fc
        LDU    #drum_idle               ; 8AFC ce86f7  끝
        STU    <<9,X                    ; 8AFF ef09
loc_8B01
        RTS                             ; 8B01 39

* 드럼 15의 매개변수 블록
drum15_params
        FCB    $FC,$00,$00              ; 8B02  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $0F,$06,$1F,$00,$00,$F8  ; 8B05  M1: DT1 0 MUL 15, TL 6, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 15 RR 8
        FCB    $00,$88,$17,$0E,$11,$D4  ; 8B0B  C1 (캐리어): DT1 0 MUL 0, TL 8 + 감쇠, KS 0 AR 23, D1R 14, DT2 0 D2R 17, D1L 13 RR 4
        FCB    $00,$08,$1F,$18,$00,$48  ; 8B11  M2: DT1 0 MUL 0, TL 8, KS 0 AR 31, D1R 24, DT2 0 D2R 0, D1L 4 RR 8
        FCB    $00,$94,$1F,$13,$10,$D4  ; 8B17  C2 (캐리어): DT1 0 MUL 0, TL 20 + 감쇠, KS 0 AR 31, D1R 19, DT2 0 D2R 16, D1L 13 RR 4

* 드럼 15: 음높이 50반음, 8틱마다 -5/16반음, 64단계. 어느 곡도 쓰지 않음
drum15_start
        LDU    #drum15_params           ; 8B1D ce8b02
        JSR    ym_load_drum             ; 8B20 bd83fc
        LDD    #$0C80                   ; 8B23 cc0c80  음높이
        STD    >drum15_pitch            ; 8B26 fd60e1
        JSR    ym_set_pitch             ; 8B29 bd850c
        LDA    #$40                     ; 8B2C 8640  단계 수
        STA    >drum15_steps            ; 8B2E b760e0
        LDA    #$08                     ; 8B31 8608  단계당 틱
        STA    >drum15_timer            ; 8B33 b760e3
        LDU    #drum15_tick             ; 8B36 ce8b3e  다음 틱부터
        STU    <<9,X                    ; 8B39 ef09
        JSR    ym_key_on                ; 8B3B bd84e3
drum15_tick
        DEC    >drum15_timer            ; 8B3E 7a60e3
        BNE    loc_8B61                 ; 8B41 261e  단계가 안 끝남
        LDA    #$08                     ; 8B43 8608
        STA    >drum15_timer            ; 8B45 b760e3
        LDD    #$FFEC                   ; 8B48 ccffec  5/16반음 아래로
        ADDD   >drum15_pitch            ; 8B4B f360e1
        STD    >drum15_pitch            ; 8B4E fd60e1
        JSR    ym_set_pitch             ; 8B51 bd850c
        DEC    >drum15_steps            ; 8B54 7a60e0  마지막 단계?
        BNE    loc_8B61                 ; 8B57 2608
        JSR    ym_key_off               ; 8B59 bd84fc
        LDU    #drum_idle               ; 8B5C ce86f7  끝
        STU    <<9,X                    ; 8B5F ef09
loc_8B61
        RTS                             ; 8B61 39

* 드럼 6의 매개변수 블록
drum6_params
        FCB    $FE,$00,$00              ; 8B62  왼쪽+오른쪽, 피드백 7, 연결 6
        FCB    $4F,$00,$1F,$00,$00,$0C  ; 8B65  M1: DT1 4 MUL 15, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $42,$85,$18,$18,$00,$FB  ; 8B6B  C1 (캐리어): DT1 4 MUL 2, TL 5 + 감쇠, KS 0 AR 24, D1R 24, DT2 0 D2R 0, D1L 15 RR 11
        FCB    $42,$85,$1D,$18,$0C,$16  ; 8B71  M2 (캐리어): DT1 4 MUL 2, TL 5 + 감쇠, KS 0 AR 29, D1R 24, DT2 0 D2R 12, D1L 1 RR 6
        FCB    $42,$85,$1A,$18,$0C,$16  ; 8B77  C2 (캐리어): DT1 4 MUL 2, TL 5 + 감쇠, KS 0 AR 26, D1R 24, DT2 0 D2R 12, D1L 1 RR 6

* 드럼 6: 음높이 36 반음, 틱마다 -1/16 반음, 192 단계
drum6_start
        LDU    #drum6_params            ; 8B7D ce8b62
        JSR    ym_load_drum             ; 8B80 bd83fc
        LDD    #$0900                   ; 8B83 cc0900  음높이
        STD    >drum6_pitch             ; 8B86 fd60e5
        JSR    ym_set_pitch             ; 8B89 bd850c
        LDA    #$C0                     ; 8B8C 86c0  단계 수
        STA    >drum6_steps             ; 8B8E b760e4
        LDA    #$01                     ; 8B91 8601  틱마다 한 단계
        STA    >drum6_timer             ; 8B93 b760e7
        LDU    #drum6_tick              ; 8B96 ce8b9e  다음 틱부터
        STU    <<9,X                    ; 8B99 ef09
        JSR    ym_key_on                ; 8B9B bd84e3
drum6_tick
        DEC    >drum6_timer             ; 8B9E 7a60e7
        BNE    loc_8BC1                 ; 8BA1 261e  분기하지 않음: 단계당 1틱
        LDA    #$01                     ; 8BA3 8601
        STA    >drum6_timer             ; 8BA5 b760e7
        LDD    #$FFFC                   ; 8BA8 ccfffc  1/16반음 아래로
        ADDD   >drum6_pitch             ; 8BAB f360e5
        STD    >drum6_pitch             ; 8BAE fd60e5
        JSR    ym_set_pitch             ; 8BB1 bd850c
        DEC    >drum6_steps             ; 8BB4 7a60e4  마지막 단계?
        BNE    loc_8BC1                 ; 8BB7 2608
        JSR    ym_key_off               ; 8BB9 bd84fc
        LDU    #drum_idle               ; 8BBC ce86f7  끝
        STU    <<9,X                    ; 8BBF ef09
loc_8BC1
        RTS                             ; 8BC1 39

* 드럼 5의 매개변수 블록, 모노: 양쪽
drum5_params
        FCB    $FE,$00,$00              ; 8BC2  왼쪽+오른쪽, 피드백 7, 연결 6
        FCB    $4F,$00,$1F,$00,$00,$0C  ; 8BC5  M1: DT1 4 MUL 15, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $42,$87,$18,$18,$00,$FB  ; 8BCB  C1 (캐리어): DT1 4 MUL 2, TL 7 + 감쇠, KS 0 AR 24, D1R 24, DT2 0 D2R 0, D1L 15 RR 11
        FCB    $42,$87,$1D,$18,$0C,$16  ; 8BD1  M2 (캐리어): DT1 4 MUL 2, TL 7 + 감쇠, KS 0 AR 29, D1R 24, DT2 0 D2R 12, D1L 1 RR 6
        FCB    $42,$87,$1A,$18,$0C,$16  ; 8BD7  C2 (캐리어): DT1 4 MUL 2, TL 7 + 감쇠, KS 0 AR 26, D1R 24, DT2 0 D2R 12, D1L 1 RR 6

* 드럼 5의 매개변수 블록, 스테레오: 오른쪽
drum5_params_stereo
        FCB    $BE,$00,$00              ; 8BDD  오른쪽, 피드백 7, 연결 6
        FCB    $4F,$00,$1F,$00,$00,$0C  ; 8BE0  M1: DT1 4 MUL 15, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 12
        FCB    $42,$84,$18,$18,$00,$FB  ; 8BE6  C1 (캐리어): DT1 4 MUL 2, TL 4 + 감쇠, KS 0 AR 24, D1R 24, DT2 0 D2R 0, D1L 15 RR 11
        FCB    $42,$84,$1D,$18,$0C,$16  ; 8BEC  M2 (캐리어): DT1 4 MUL 2, TL 4 + 감쇠, KS 0 AR 29, D1R 24, DT2 0 D2R 12, D1L 1 RR 6
        FCB    $42,$84,$1A,$18,$0C,$16  ; 8BF2  C2 (캐리어): DT1 4 MUL 2, TL 4 + 감쇠, KS 0 AR 26, D1R 24, DT2 0 D2R 12, D1L 1 RR 6

* 드럼 5: 음높이 38 반음, 틱마다 -1/16 반음, 192 단계. 스테레오에서는 오른쪽
drum5_start
        TST    >stereo_mode             ; 8BF8 7d6035  스테레오?
        BEQ    loc_8C02                 ; 8BFB 2705
        LDU    #drum5_params_stereo     ; 8BFD ce8bdd
        BRA    loc_8C05                 ; 8C00 2003
loc_8C02
        LDU    #drum5_params            ; 8C02 ce8bc2
loc_8C05
        JSR    ym_load_drum             ; 8C05 bd83fc
        LDD    #$0980                   ; 8C08 cc0980  음높이
        STD    >drum5_pitch             ; 8C0B fd60e9
        JSR    ym_set_pitch             ; 8C0E bd850c
        LDA    #$C0                     ; 8C11 86c0  단계 수
        STA    >drum5_steps             ; 8C13 b760e8
        LDA    #$01                     ; 8C16 8601  틱마다 한 단계
        STA    >drum5_timer             ; 8C18 b760eb
        LDU    #drum5_tick              ; 8C1B ce8c23  다음 틱부터
        STU    <<9,X                    ; 8C1E ef09
        JSR    ym_key_on                ; 8C20 bd84e3
drum5_tick
        DEC    >drum5_timer             ; 8C23 7a60eb
        BNE    loc_8C46                 ; 8C26 261e  분기하지 않음: 단계당 1틱
        LDA    #$01                     ; 8C28 8601
        STA    >drum5_timer             ; 8C2A b760eb
        LDD    #$FFFC                   ; 8C2D ccfffc  1/16반음 아래로
        ADDD   >drum5_pitch             ; 8C30 f360e9
        STD    >drum5_pitch             ; 8C33 fd60e9
        JSR    ym_set_pitch             ; 8C36 bd850c
        DEC    >drum5_steps             ; 8C39 7a60e8  마지막 단계?
        BNE    loc_8C46                 ; 8C3C 2608
        JSR    ym_key_off               ; 8C3E bd84fc
        LDU    #drum_idle               ; 8C41 ce86f7  끝
        STU    <<9,X                    ; 8C44 ef09
loc_8C46
        RTS                             ; 8C46 39
