* music_voices - 시작 주소 $8C47
* 음색(YM2151 레지스터 값) 표.

* 음색 $00, 쓰는 곡: $4D
music_voice_00
        FCB    $F3,$00,$00              ; 8C47  왼쪽+오른쪽, 피드백 6, 연결 3
        FCB    $71,$23,$08,$88,$C1,$A3  ; 8C4A  M1: DT1 7 MUL 1, TL 35, KS 0 AR 8, AM D1R 8, DT2 3 D2R 1, D1L 10 RR 3
        FCB    $70,$08,$14,$87,$41,$A3  ; 8C50  C1: DT1 7 MUL 0, TL 8, KS 0 AR 20, AM D1R 7, DT2 1 D2R 1, D1L 10 RR 3
        FCB    $35,$19,$0A,$89,$40,$61  ; 8C56  M2: DT1 3 MUL 5, TL 25, KS 0 AR 10, AM D1R 9, DT2 1 D2R 0, D1L 6 RR 1
        FCB    $30,$08,$0D,$86,$00,$33  ; 8C5C  C2 (캐리어): DT1 3 MUL 0, TL 8, KS 0 AR 13, AM D1R 6, DT2 0 D2R 0, D1L 3 RR 3

* 음색 $01, 쓰이지 않음: 고르는 트랙 없음
music_voice_01
        FCB    $C3,$00,$00              ; 8C62  왼쪽+오른쪽, 피드백 0, 연결 3
        FCB    $23,$2A,$03,$88,$C1,$13  ; 8C65  M1: DT1 2 MUL 3, TL 42, KS 0 AR 3, AM D1R 8, DT2 3 D2R 1, D1L 1 RR 3
        FCB    $71,$08,$06,$87,$41,$A4  ; 8C6B  C1: DT1 7 MUL 1, TL 8, KS 0 AR 6, AM D1R 7, DT2 1 D2R 1, D1L 10 RR 4
        FCB    $32,$19,$06,$89,$80,$61  ; 8C71  M2: DT1 3 MUL 2, TL 25, KS 0 AR 6, AM D1R 9, DT2 2 D2R 0, D1L 6 RR 1
        FCB    $63,$08,$08,$86,$00,$35  ; 8C77  C2 (캐리어): DT1 6 MUL 3, TL 8, KS 0 AR 8, AM D1R 6, DT2 0 D2R 0, D1L 3 RR 5

* 음색 $02, 쓰이지 않음: 고르는 트랙 없음
music_voice_02
        FCB    $C6,$00,$00              ; 8C7D  왼쪽+오른쪽, 피드백 0, 연결 6
        FCB    $77,$19,$07,$05,$01,$55  ; 8C80  M1: DT1 7 MUL 7, TL 25, KS 0 AR 7, D1R 5, DT2 0 D2R 1, D1L 5 RR 5
        FCB    $32,$21,$07,$05,$81,$55  ; 8C86  C1 (캐리어): DT1 3 MUL 2, TL 33, KS 0 AR 7, D1R 5, DT2 2 D2R 1, D1L 5 RR 5
        FCB    $74,$21,$07,$05,$41,$55  ; 8C8C  M2 (캐리어): DT1 7 MUL 4, TL 33, KS 0 AR 7, D1R 5, DT2 1 D2R 1, D1L 5 RR 5
        FCB    $74,$10,$08,$05,$01,$45  ; 8C92  C2 (캐리어): DT1 7 MUL 4, TL 16, KS 0 AR 8, D1R 5, DT2 0 D2R 1, D1L 4 RR 5

* 음색 $03, 쓰는 곡: $49
music_voice_03
        FCB    $FA,$00,$00              ; 8C98  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $20,$21,$5E,$01,$00,$15  ; 8C9B  M1: DT1 2 MUL 0, TL 33, KS 1 AR 30, D1R 1, DT2 0 D2R 0, D1L 1 RR 5
        FCB    $32,$33,$5F,$01,$00,$15  ; 8CA1  C1: DT1 3 MUL 2, TL 51, KS 1 AR 31, D1R 1, DT2 0 D2R 0, D1L 1 RR 5
        FCB    $31,$27,$5E,$01,$00,$15  ; 8CA7  M2: DT1 3 MUL 1, TL 39, KS 1 AR 30, D1R 1, DT2 0 D2R 0, D1L 1 RR 5
        FCB    $71,$10,$4D,$02,$00,$06  ; 8CAD  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 1 AR 13, D1R 2, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $04, 쓰는 곡: $43 $45
music_voice_04
        FCB    $DC,$00,$00              ; 8CB3  왼쪽+오른쪽, 피드백 3, 연결 4
        FCB    $3B,$23,$DF,$0E,$00,$FF  ; 8CB6  M1: DT1 3 MUL 11, TL 35, KS 3 AR 31, D1R 14, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $01,$1C,$DE,$09,$07,$16  ; 8CBC  C1 (캐리어): DT1 0 MUL 1, TL 28, KS 3 AR 30, D1R 9, DT2 0 D2R 7, D1L 1 RR 6
        FCB    $07,$18,$5F,$10,$05,$A0  ; 8CC2  M2: DT1 0 MUL 7, TL 24, KS 1 AR 31, D1R 16, DT2 0 D2R 5, D1L 10 RR 0
        FCB    $71,$10,$DE,$07,$04,$17  ; 8CC8  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 3 AR 30, D1R 7, DT2 0 D2R 4, D1L 1 RR 7

* 음색 $05, 쓰는 곡: $45
music_voice_05
        FCB    $9C,$00,$00              ; 8CCE  오른쪽, 피드백 3, 연결 4
        FCB    $3B,$23,$DF,$0E,$00,$FF  ; 8CD1  M1: DT1 3 MUL 11, TL 35, KS 3 AR 31, D1R 14, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $01,$1C,$DE,$09,$07,$16  ; 8CD7  C1 (캐리어): DT1 0 MUL 1, TL 28, KS 3 AR 30, D1R 9, DT2 0 D2R 7, D1L 1 RR 6
        FCB    $07,$18,$5F,$10,$05,$A0  ; 8CDD  M2: DT1 0 MUL 7, TL 24, KS 1 AR 31, D1R 16, DT2 0 D2R 5, D1L 10 RR 0
        FCB    $71,$10,$DE,$07,$04,$17  ; 8CE3  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 3 AR 30, D1R 7, DT2 0 D2R 4, D1L 1 RR 7

* 음색 $06, 쓰는 곡: $45
music_voice_06
        FCB    $5C,$00,$00              ; 8CE9  왼쪽, 피드백 3, 연결 4
        FCB    $3B,$23,$DF,$0E,$00,$FF  ; 8CEC  M1: DT1 3 MUL 11, TL 35, KS 3 AR 31, D1R 14, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $01,$1C,$DE,$09,$07,$16  ; 8CF2  C1 (캐리어): DT1 0 MUL 1, TL 28, KS 3 AR 30, D1R 9, DT2 0 D2R 7, D1L 1 RR 6
        FCB    $07,$18,$5F,$10,$05,$A0  ; 8CF8  M2: DT1 0 MUL 7, TL 24, KS 1 AR 31, D1R 16, DT2 0 D2R 5, D1L 10 RR 0
        FCB    $71,$10,$DE,$07,$04,$17  ; 8CFE  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 3 AR 30, D1R 7, DT2 0 D2R 4, D1L 1 RR 7

* 음색 $07, 쓰는 곡: $40
music_voice_07
        FCB    $DC,$18,$00              ; 8D04  왼쪽+오른쪽, 피드백 3, 연결 4, KF 6
        FCB    $3B,$23,$DF,$0E,$00,$FF  ; 8D07  M1: DT1 3 MUL 11, TL 35, KS 3 AR 31, D1R 14, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $01,$1C,$DE,$09,$07,$14  ; 8D0D  C1 (캐리어): DT1 0 MUL 1, TL 28, KS 3 AR 30, D1R 9, DT2 0 D2R 7, D1L 1 RR 4
        FCB    $07,$18,$5F,$10,$05,$A0  ; 8D13  M2: DT1 0 MUL 7, TL 24, KS 1 AR 31, D1R 16, DT2 0 D2R 5, D1L 10 RR 0
        FCB    $71,$10,$DE,$07,$04,$14  ; 8D19  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 3 AR 30, D1R 7, DT2 0 D2R 4, D1L 1 RR 4

* 음색 $08, 쓰는 곡: $49 $4A
music_voice_08
        FCB    $F4,$00,$00              ; 8D1F  왼쪽+오른쪽, 피드백 6, 연결 4
        FCB    $33,$23,$5B,$04,$00,$F6  ; 8D22  M1: DT1 3 MUL 3, TL 35, KS 1 AR 27, D1R 4, DT2 0 D2R 0, D1L 15 RR 6
        FCB    $41,$10,$9F,$07,$00,$F7  ; 8D28  C1 (캐리어): DT1 4 MUL 1, TL 16, KS 2 AR 31, D1R 7, DT2 0 D2R 0, D1L 15 RR 7
        FCB    $7E,$29,$5F,$07,$00,$E4  ; 8D2E  M2: DT1 7 MUL 14, TL 41, KS 1 AR 31, D1R 7, DT2 0 D2R 0, D1L 14 RR 4
        FCB    $74,$17,$1F,$08,$00,$F7  ; 8D34  C2 (캐리어): DT1 7 MUL 4, TL 23, KS 0 AR 31, D1R 8, DT2 0 D2R 0, D1L 15 RR 7

* 음색 $09, 쓰는 곡: $48 $4C $4D
music_voice_09
        FCB    $F9,$00,$00              ; 8D3A  왼쪽+오른쪽, 피드백 7, 연결 1
        FCB    $30,$1D,$1D,$06,$08,$F4  ; 8D3D  M1: DT1 3 MUL 0, TL 29, KS 0 AR 29, D1R 6, DT2 0 D2R 8, D1L 15 RR 4
        FCB    $10,$18,$1D,$00,$48,$04  ; 8D43  C1: DT1 1 MUL 0, TL 24, KS 0 AR 29, D1R 0, DT2 1 D2R 8, D1L 0 RR 4
        FCB    $30,$28,$1D,$0D,$08,$24  ; 8D49  M2: DT1 3 MUL 0, TL 40, KS 0 AR 29, D1R 13, DT2 0 D2R 8, D1L 2 RR 4
        FCB    $40,$00,$1F,$00,$0A,$05  ; 8D4F  C2 (캐리어): DT1 4 MUL 0, TL 0, KS 0 AR 31, D1R 0, DT2 0 D2R 10, D1L 0 RR 5

* 음색 $0A, 쓰는 곡: $47 $48 $4B
music_voice_0A
        FCB    $FD,$00,$30              ; 8D55  왼쪽+오른쪽, 피드백 7, 연결 5, PMS 3 AMS 0
        FCB    $41,$1B,$14,$08,$00,$12  ; 8D58  M1: DT1 4 MUL 1, TL 27, KS 0 AR 20, D1R 8, DT2 0 D2R 0, D1L 1 RR 2
        FCB    $42,$10,$0E,$05,$00,$17  ; 8D5E  C1 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 14, D1R 5, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $42,$10,$8C,$02,$00,$17  ; 8D64  M2 (캐리어): DT1 4 MUL 2, TL 16, KS 2 AR 12, D1R 2, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $42,$10,$0E,$05,$00,$17  ; 8D6A  C2 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 14, D1R 5, DT2 0 D2R 0, D1L 1 RR 7

* 음색 $0B, 쓰는 곡: $47 $4B
music_voice_0B
        FCB    $BD,$00,$30              ; 8D70  오른쪽, 피드백 7, 연결 5, PMS 3 AMS 0
        FCB    $41,$1B,$14,$08,$00,$12  ; 8D73  M1: DT1 4 MUL 1, TL 27, KS 0 AR 20, D1R 8, DT2 0 D2R 0, D1L 1 RR 2
        FCB    $42,$10,$0E,$05,$00,$17  ; 8D79  C1 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 14, D1R 5, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $42,$10,$8C,$02,$00,$17  ; 8D7F  M2 (캐리어): DT1 4 MUL 2, TL 16, KS 2 AR 12, D1R 2, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $42,$10,$0E,$05,$00,$17  ; 8D85  C2 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 14, D1R 5, DT2 0 D2R 0, D1L 1 RR 7

* 음색 $0C, 쓰는 곡: $47 $4B
music_voice_0C
        FCB    $7D,$00,$30              ; 8D8B  왼쪽, 피드백 7, 연결 5, PMS 3 AMS 0
        FCB    $41,$1B,$14,$08,$00,$12  ; 8D8E  M1: DT1 4 MUL 1, TL 27, KS 0 AR 20, D1R 8, DT2 0 D2R 0, D1L 1 RR 2
        FCB    $42,$10,$0E,$05,$00,$17  ; 8D94  C1 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 14, D1R 5, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $42,$10,$8C,$02,$00,$17  ; 8D9A  M2 (캐리어): DT1 4 MUL 2, TL 16, KS 2 AR 12, D1R 2, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $42,$10,$0E,$05,$00,$17  ; 8DA0  C2 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 14, D1R 5, DT2 0 D2R 0, D1L 1 RR 7

* 음색 $0D, 쓰는 곡: $40 $42 $44
music_voice_0D
        FCB    $FA,$00,$00              ; 8DA6  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $52,$15,$8F,$06,$02,$18  ; 8DA9  M1: DT1 5 MUL 2, TL 21, KS 2 AR 15, D1R 6, DT2 0 D2R 2, D1L 1 RR 8
        FCB    $41,$1A,$58,$08,$00,$18  ; 8DAF  C1: DT1 4 MUL 1, TL 26, KS 1 AR 24, D1R 8, DT2 0 D2R 0, D1L 1 RR 8
        FCB    $32,$17,$1C,$0E,$00,$28  ; 8DB5  M2: DT1 3 MUL 2, TL 23, KS 0 AR 28, D1R 14, DT2 0 D2R 0, D1L 2 RR 8
        FCB    $72,$00,$5F,$03,$00,$25  ; 8DBB  C2 (캐리어): DT1 7 MUL 2, TL 0, KS 1 AR 31, D1R 3, DT2 0 D2R 0, D1L 2 RR 5

* 음색 $0E, 쓰이지 않음: 고르는 트랙 없음
music_voice_0E
        FCB    $BA,$00,$00              ; 8DC1  오른쪽, 피드백 7, 연결 2
        FCB    $52,$15,$8F,$06,$02,$18  ; 8DC4  M1: DT1 5 MUL 2, TL 21, KS 2 AR 15, D1R 6, DT2 0 D2R 2, D1L 1 RR 8
        FCB    $41,$1A,$58,$08,$00,$18  ; 8DCA  C1: DT1 4 MUL 1, TL 26, KS 1 AR 24, D1R 8, DT2 0 D2R 0, D1L 1 RR 8
        FCB    $32,$17,$1C,$0E,$00,$28  ; 8DD0  M2: DT1 3 MUL 2, TL 23, KS 0 AR 28, D1R 14, DT2 0 D2R 0, D1L 2 RR 8
        FCB    $72,$00,$5F,$03,$00,$25  ; 8DD6  C2 (캐리어): DT1 7 MUL 2, TL 0, KS 1 AR 31, D1R 3, DT2 0 D2R 0, D1L 2 RR 5

* 음색 $0F, 쓰이지 않음: 고르는 트랙 없음
music_voice_0F
        FCB    $7A,$00,$00              ; 8DDC  왼쪽, 피드백 7, 연결 2
        FCB    $52,$15,$8F,$06,$02,$18  ; 8DDF  M1: DT1 5 MUL 2, TL 21, KS 2 AR 15, D1R 6, DT2 0 D2R 2, D1L 1 RR 8
        FCB    $41,$1A,$58,$08,$00,$18  ; 8DE5  C1: DT1 4 MUL 1, TL 26, KS 1 AR 24, D1R 8, DT2 0 D2R 0, D1L 1 RR 8
        FCB    $32,$17,$1C,$0E,$00,$28  ; 8DEB  M2: DT1 3 MUL 2, TL 23, KS 0 AR 28, D1R 14, DT2 0 D2R 0, D1L 2 RR 8
        FCB    $72,$00,$5F,$03,$00,$25  ; 8DF1  C2 (캐리어): DT1 7 MUL 2, TL 0, KS 1 AR 31, D1R 3, DT2 0 D2R 0, D1L 2 RR 5

* 음색 $10, 쓰는 곡: $4C
music_voice_10
        FCB    $C4,$00,$00              ; 8DF7  왼쪽+오른쪽, 피드백 0, 연결 4
        FCB    $42,$1A,$1F,$07,$00,$13  ; 8DFA  M1: DT1 4 MUL 2, TL 26, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $12,$10,$0F,$1F,$00,$06  ; 8E00  C1 (캐리어): DT1 1 MUL 2, TL 16, KS 0 AR 15, D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $51,$0C,$1F,$07,$00,$13  ; 8E06  M2: DT1 5 MUL 1, TL 12, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $76,$10,$15,$1F,$00,$06  ; 8E0C  C2 (캐리어): DT1 7 MUL 6, TL 16, KS 0 AR 21, D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $11, 쓰는 곡: $42 $46
music_voice_11
        FCB    $FC,$00,$00              ; 8E12  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $32,$1E,$1F,$07,$00,$13  ; 8E15  M1: DT1 3 MUL 2, TL 30, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $32,$10,$0F,$1F,$00,$06  ; 8E1B  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 15, D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $71,$0C,$1F,$07,$00,$13  ; 8E21  M2: DT1 7 MUL 1, TL 12, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $42,$10,$1A,$1F,$00,$06  ; 8E27  C2 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $12, 쓰는 곡: $46
music_voice_12
        FCB    $BC,$00,$00              ; 8E2D  오른쪽, 피드백 7, 연결 4
        FCB    $32,$1E,$1F,$07,$00,$13  ; 8E30  M1: DT1 3 MUL 2, TL 30, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $32,$10,$0F,$1F,$00,$06  ; 8E36  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 15, D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $71,$0C,$1F,$07,$00,$13  ; 8E3C  M2: DT1 7 MUL 1, TL 12, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $42,$10,$1A,$1F,$00,$06  ; 8E42  C2 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $13, 쓰는 곡: $46
music_voice_13
        FCB    $7C,$00,$00              ; 8E48  왼쪽, 피드백 7, 연결 4
        FCB    $32,$1E,$1F,$07,$00,$13  ; 8E4B  M1: DT1 3 MUL 2, TL 30, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $32,$10,$0F,$1F,$00,$06  ; 8E51  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 15, D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $71,$0C,$1F,$07,$00,$13  ; 8E57  M2: DT1 7 MUL 1, TL 12, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 1 RR 3
        FCB    $42,$10,$1A,$1F,$00,$06  ; 8E5D  C2 (캐리어): DT1 4 MUL 2, TL 16, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $14, 쓰는 곡: $40 $43
music_voice_14
        FCB    $C4,$00,$00              ; 8E63  왼쪽+오른쪽, 피드백 0, 연결 4
        FCB    $73,$14,$1F,$0D,$00,$50  ; 8E66  M1: DT1 7 MUL 3, TL 20, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 5 RR 0
        FCB    $32,$10,$14,$0A,$01,$56  ; 8E6C  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 20, D1R 10, DT2 0 D2R 1, D1L 5 RR 6
        FCB    $34,$14,$1F,$0D,$00,$10  ; 8E72  M2: DT1 3 MUL 4, TL 20, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 1 RR 0
        FCB    $72,$10,$0F,$02,$01,$26  ; 8E78  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 15, D1R 2, DT2 0 D2R 1, D1L 2 RR 6

* 음색 $15, 쓰는 곡: $43
music_voice_15
        FCB    $84,$00,$00              ; 8E7E  오른쪽, 피드백 0, 연결 4
        FCB    $73,$14,$1F,$0D,$00,$50  ; 8E81  M1: DT1 7 MUL 3, TL 20, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 5 RR 0
        FCB    $32,$10,$14,$0A,$01,$56  ; 8E87  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 20, D1R 10, DT2 0 D2R 1, D1L 5 RR 6
        FCB    $34,$14,$1F,$0D,$00,$10  ; 8E8D  M2: DT1 3 MUL 4, TL 20, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 1 RR 0
        FCB    $72,$10,$0F,$02,$01,$26  ; 8E93  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 15, D1R 2, DT2 0 D2R 1, D1L 2 RR 6

* 음색 $16, 쓰는 곡: $43
music_voice_16
        FCB    $44,$00,$00              ; 8E99  왼쪽, 피드백 0, 연결 4
        FCB    $73,$14,$1F,$0D,$00,$50  ; 8E9C  M1: DT1 7 MUL 3, TL 20, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 5 RR 0
        FCB    $32,$10,$14,$0A,$01,$56  ; 8EA2  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 20, D1R 10, DT2 0 D2R 1, D1L 5 RR 6
        FCB    $34,$14,$1F,$0D,$00,$10  ; 8EA8  M2: DT1 3 MUL 4, TL 20, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 1 RR 0
        FCB    $72,$10,$0F,$02,$01,$26  ; 8EAE  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 15, D1R 2, DT2 0 D2R 1, D1L 2 RR 6

* 음색 $17, 쓰는 곡: $45
music_voice_17
        FCB    $FD,$00,$00              ; 8EB4  왼쪽+오른쪽, 피드백 7, 연결 5
        FCB    $01,$1C,$9F,$0A,$0E,$F3  ; 8EB7  M1: DT1 0 MUL 1, TL 28, KS 2 AR 31, D1R 10, DT2 0 D2R 14, D1L 15 RR 3
        FCB    $02,$10,$1F,$0C,$0E,$F8  ; 8EBD  C1 (캐리어): DT1 0 MUL 2, TL 16, KS 0 AR 31, D1R 12, DT2 0 D2R 14, D1L 15 RR 8
        FCB    $02,$10,$9F,$0C,$0E,$F8  ; 8EC3  M2 (캐리어): DT1 0 MUL 2, TL 16, KS 2 AR 31, D1R 12, DT2 0 D2R 14, D1L 15 RR 8
        FCB    $02,$10,$1F,$0C,$0E,$F8  ; 8EC9  C2 (캐리어): DT1 0 MUL 2, TL 16, KS 0 AR 31, D1R 12, DT2 0 D2R 14, D1L 15 RR 8

* 음색 $18, 쓰는 곡: $44
music_voice_18
        FCB    $DF,$00,$20              ; 8ECF  왼쪽+오른쪽, 피드백 3, 연결 7, PMS 2 AMS 0
        FCB    $66,$0F,$1C,$92,$00,$FF  ; 8ED2  M1 (캐리어): DT1 6 MUL 6, TL 15, KS 0 AR 28, AM D1R 18, DT2 0 D2R 0, D1L 15 RR 15
        FCB    $31,$08,$98,$8F,$00,$0F  ; 8ED8  C1 (캐리어): DT1 3 MUL 1, TL 8, KS 2 AR 24, AM D1R 15, DT2 0 D2R 0, D1L 0 RR 15
        FCB    $73,$08,$1F,$8F,$00,$0F  ; 8EDE  M2 (캐리어): DT1 7 MUL 3, TL 8, KS 0 AR 31, AM D1R 15, DT2 0 D2R 0, D1L 0 RR 15
        FCB    $22,$16,$1F,$8F,$00,$0F  ; 8EE4  C2 (캐리어): DT1 2 MUL 2, TL 22, KS 0 AR 31, AM D1R 15, DT2 0 D2R 0, D1L 0 RR 15

* 음색 $19, 쓰는 곡: $40
music_voice_19
        FCB    $EC,$00,$20              ; 8EEA  왼쪽+오른쪽, 피드백 5, 연결 4, PMS 2 AMS 0
        FCB    $72,$20,$1F,$00,$00,$00  ; 8EED  M1: DT1 7 MUL 2, TL 32, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $74,$10,$1F,$0A,$00,$17  ; 8EF3  C1 (캐리어): DT1 7 MUL 4, TL 16, KS 0 AR 31, D1R 10, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $32,$10,$1F,$00,$00,$00  ; 8EF9  M2: DT1 3 MUL 2, TL 16, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $34,$10,$1F,$0A,$00,$17  ; 8EFF  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 31, D1R 10, DT2 0 D2R 0, D1L 1 RR 7

* 음색 $1A, 쓰는 곡: $48
music_voice_1A
        FCB    $AC,$00,$20              ; 8F05  오른쪽, 피드백 5, 연결 4, PMS 2 AMS 0
        FCB    $72,$20,$1F,$00,$00,$00  ; 8F08  M1: DT1 7 MUL 2, TL 32, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $74,$10,$1F,$0A,$00,$17  ; 8F0E  C1 (캐리어): DT1 7 MUL 4, TL 16, KS 0 AR 31, D1R 10, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $32,$10,$1F,$00,$00,$00  ; 8F14  M2: DT1 3 MUL 2, TL 16, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $34,$10,$1F,$0A,$00,$17  ; 8F1A  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 31, D1R 10, DT2 0 D2R 0, D1L 1 RR 7

* 음색 $1B, 쓰는 곡: $48
music_voice_1B
        FCB    $6C,$00,$20              ; 8F20  왼쪽, 피드백 5, 연결 4, PMS 2 AMS 0
        FCB    $72,$20,$1F,$00,$00,$00  ; 8F23  M1: DT1 7 MUL 2, TL 32, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $74,$10,$1F,$0A,$00,$17  ; 8F29  C1 (캐리어): DT1 7 MUL 4, TL 16, KS 0 AR 31, D1R 10, DT2 0 D2R 0, D1L 1 RR 7
        FCB    $32,$10,$1F,$00,$00,$00  ; 8F2F  M2: DT1 3 MUL 2, TL 16, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $34,$10,$1F,$0A,$00,$17  ; 8F35  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 31, D1R 10, DT2 0 D2R 0, D1L 1 RR 7

* 음색 $1C, 쓰는 곡: $43
music_voice_1C
        FCB    $C4,$00,$00              ; 8F3B  왼쪽+오른쪽, 피드백 0, 연결 4
        FCB    $52,$08,$D5,$05,$05,$2C  ; 8F3E  M1: DT1 5 MUL 2, TL 8, KS 3 AR 21, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $32,$10,$55,$05,$05,$2C  ; 8F44  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 1 AR 21, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $20,$10,$15,$05,$05,$2C  ; 8F4A  M2: DT1 2 MUL 0, TL 16, KS 0 AR 21, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $71,$10,$55,$05,$05,$2C  ; 8F50  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 1 AR 21, D1R 5, DT2 0 D2R 5, D1L 2 RR 12

* 음색 $1D, 쓰는 곡: $4A
music_voice_1D
        FCB    $C4,$00,$00              ; 8F56  왼쪽+오른쪽, 피드백 0, 연결 4
        FCB    $52,$08,$DA,$05,$05,$2C  ; 8F59  M1: DT1 5 MUL 2, TL 8, KS 3 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $32,$10,$5A,$05,$05,$2C  ; 8F5F  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 1 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $20,$10,$1A,$05,$05,$2C  ; 8F65  M2: DT1 2 MUL 0, TL 16, KS 0 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $71,$10,$5A,$05,$05,$2C  ; 8F6B  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 1 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12

* 음색 $1E, 쓰는 곡: $4A
music_voice_1E
        FCB    $84,$00,$00              ; 8F71  오른쪽, 피드백 0, 연결 4
        FCB    $52,$08,$DA,$05,$05,$2C  ; 8F74  M1: DT1 5 MUL 2, TL 8, KS 3 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $32,$10,$5A,$05,$05,$2C  ; 8F7A  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 1 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $20,$10,$1A,$05,$05,$2C  ; 8F80  M2: DT1 2 MUL 0, TL 16, KS 0 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $71,$10,$5A,$05,$05,$2C  ; 8F86  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 1 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12

* 음색 $1F, 쓰는 곡: $4A
music_voice_1F
        FCB    $44,$00,$00              ; 8F8C  왼쪽, 피드백 0, 연결 4
        FCB    $52,$08,$DA,$05,$05,$2C  ; 8F8F  M1: DT1 5 MUL 2, TL 8, KS 3 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $32,$10,$5A,$05,$05,$2C  ; 8F95  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 1 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $20,$10,$1A,$05,$05,$2C  ; 8F9B  M2: DT1 2 MUL 0, TL 16, KS 0 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12
        FCB    $71,$10,$5A,$05,$05,$2C  ; 8FA1  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 1 AR 26, D1R 5, DT2 0 D2R 5, D1L 2 RR 12

* 음색 $20, 쓰는 곡: $46 $4D
music_voice_20
        FCB    $EC,$00,$00              ; 8FA7  왼쪽+오른쪽, 피드백 5, 연결 4
        FCB    $72,$16,$1F,$00,$00,$00  ; 8FAA  M1: DT1 7 MUL 2, TL 22, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $78,$10,$12,$0A,$00,$16  ; 8FB0  C1 (캐리어): DT1 7 MUL 8, TL 16, KS 0 AR 18, D1R 10, DT2 0 D2R 0, D1L 1 RR 6
        FCB    $34,$17,$1F,$00,$00,$00  ; 8FB6  M2: DT1 3 MUL 4, TL 23, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $34,$10,$12,$0A,$00,$16  ; 8FBC  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 18, D1R 10, DT2 0 D2R 0, D1L 1 RR 6

* 음색 $21, 쓰이지 않음: 고르는 트랙 없음
music_voice_21
        FCB    $AC,$00,$00              ; 8FC2  오른쪽, 피드백 5, 연결 4
        FCB    $72,$16,$1F,$00,$00,$00  ; 8FC5  M1: DT1 7 MUL 2, TL 22, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $78,$10,$12,$0A,$00,$16  ; 8FCB  C1 (캐리어): DT1 7 MUL 8, TL 16, KS 0 AR 18, D1R 10, DT2 0 D2R 0, D1L 1 RR 6
        FCB    $34,$17,$1F,$00,$00,$00  ; 8FD1  M2: DT1 3 MUL 4, TL 23, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $34,$10,$12,$0A,$00,$16  ; 8FD7  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 18, D1R 10, DT2 0 D2R 0, D1L 1 RR 6

* 음색 $22, 쓰는 곡: $42
music_voice_22
        FCB    $6C,$00,$00              ; 8FDD  왼쪽, 피드백 5, 연결 4
        FCB    $72,$16,$1F,$00,$00,$00  ; 8FE0  M1: DT1 7 MUL 2, TL 22, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $78,$10,$12,$0A,$00,$16  ; 8FE6  C1 (캐리어): DT1 7 MUL 8, TL 16, KS 0 AR 18, D1R 10, DT2 0 D2R 0, D1L 1 RR 6
        FCB    $34,$17,$1F,$00,$00,$00  ; 8FEC  M2: DT1 3 MUL 4, TL 23, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 0
        FCB    $34,$10,$12,$0A,$00,$16  ; 8FF2  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 18, D1R 10, DT2 0 D2R 0, D1L 1 RR 6

* 음색 $23, 쓰이지 않음: 고르는 트랙 없음
music_voice_23
        FCB    $FA,$00,$00              ; 8FF8  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $11,$19,$59,$0A,$00,$15  ; 8FFB  M1: DT1 1 MUL 1, TL 25, KS 1 AR 25, D1R 10, DT2 0 D2R 0, D1L 1 RR 5
        FCB    $15,$0F,$59,$0B,$00,$58  ; 9001  C1: DT1 1 MUL 5, TL 15, KS 1 AR 25, D1R 11, DT2 0 D2R 0, D1L 5 RR 8
        FCB    $0F,$35,$5C,$0D,$00,$26  ; 9007  M2: DT1 0 MUL 15, TL 53, KS 1 AR 28, D1R 13, DT2 0 D2R 0, D1L 2 RR 6
        FCB    $11,$10,$52,$04,$00,$06  ; 900D  C2 (캐리어): DT1 1 MUL 1, TL 16, KS 1 AR 18, D1R 4, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $24, 쓰는 곡: $47
music_voice_24
        FCB    $FA,$00,$00              ; 9013  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $32,$1E,$1F,$00,$00,$03  ; 9016  M1: DT1 3 MUL 2, TL 30, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $71,$19,$1F,$00,$00,$03  ; 901C  C1: DT1 7 MUL 1, TL 25, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $72,$19,$1F,$00,$00,$03  ; 9022  M2: DT1 7 MUL 2, TL 25, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $41,$10,$1F,$00,$01,$08  ; 9028  C2 (캐리어): DT1 4 MUL 1, TL 16, KS 0 AR 31, D1R 0, DT2 0 D2R 1, D1L 0 RR 8

* 음색 $25, 쓰이지 않음: 고르는 트랙 없음
music_voice_25
        FCB    $EC,$00,$00              ; 902E  왼쪽+오른쪽, 피드백 5, 연결 4
        FCB    $44,$19,$1B,$06,$0B,$A4  ; 9031  M1: DT1 4 MUL 4, TL 25, KS 0 AR 27, D1R 6, DT2 0 D2R 11, D1L 10 RR 4
        FCB    $44,$10,$1E,$07,$01,$F4  ; 9037  C1 (캐리어): DT1 4 MUL 4, TL 16, KS 0 AR 30, D1R 7, DT2 0 D2R 1, D1L 15 RR 4
        FCB    $34,$19,$1B,$06,$0B,$A4  ; 903D  M2: DT1 3 MUL 4, TL 25, KS 0 AR 27, D1R 6, DT2 0 D2R 11, D1L 10 RR 4
        FCB    $34,$10,$1E,$07,$01,$F4  ; 9043  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 30, D1R 7, DT2 0 D2R 1, D1L 15 RR 4

* 음색 $26, 쓰이지 않음: 고르는 트랙 없음
music_voice_26
        FCB    $AC,$00,$00              ; 9049  오른쪽, 피드백 5, 연결 4
        FCB    $44,$19,$1B,$06,$0B,$A4  ; 904C  M1: DT1 4 MUL 4, TL 25, KS 0 AR 27, D1R 6, DT2 0 D2R 11, D1L 10 RR 4
        FCB    $44,$10,$1E,$07,$01,$F4  ; 9052  C1 (캐리어): DT1 4 MUL 4, TL 16, KS 0 AR 30, D1R 7, DT2 0 D2R 1, D1L 15 RR 4
        FCB    $34,$19,$1B,$06,$0B,$A4  ; 9058  M2: DT1 3 MUL 4, TL 25, KS 0 AR 27, D1R 6, DT2 0 D2R 11, D1L 10 RR 4
        FCB    $34,$10,$1E,$07,$01,$F4  ; 905E  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 30, D1R 7, DT2 0 D2R 1, D1L 15 RR 4

* 음색 $27, 쓰는 곡: $49
music_voice_27
        FCB    $6C,$00,$00              ; 9064  왼쪽, 피드백 5, 연결 4
        FCB    $44,$19,$1B,$06,$0B,$A4  ; 9067  M1: DT1 4 MUL 4, TL 25, KS 0 AR 27, D1R 6, DT2 0 D2R 11, D1L 10 RR 4
        FCB    $44,$10,$1E,$07,$01,$F4  ; 906D  C1 (캐리어): DT1 4 MUL 4, TL 16, KS 0 AR 30, D1R 7, DT2 0 D2R 1, D1L 15 RR 4
        FCB    $34,$19,$1B,$06,$0B,$A4  ; 9073  M2: DT1 3 MUL 4, TL 25, KS 0 AR 27, D1R 6, DT2 0 D2R 11, D1L 10 RR 4
        FCB    $34,$10,$1E,$07,$01,$F4  ; 9079  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 0 AR 30, D1R 7, DT2 0 D2R 1, D1L 15 RR 4

* 음색 $28, 쓰는 곡: $40
music_voice_28
        FCB    $C4,$00,$00              ; 907F  왼쪽+오른쪽, 피드백 0, 연결 4
        FCB    $77,$20,$1F,$00,$00,$F0  ; 9082  M1: DT1 7 MUL 7, TL 32, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 15 RR 0
        FCB    $32,$10,$1F,$08,$01,$56  ; 9088  C1 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 31, D1R 8, DT2 0 D2R 1, D1L 5 RR 6
        FCB    $37,$20,$1F,$00,$00,$F0  ; 908E  M2: DT1 3 MUL 7, TL 32, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 15 RR 0
        FCB    $72,$10,$1F,$08,$01,$56  ; 9094  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 31, D1R 8, DT2 0 D2R 1, D1L 5 RR 6

* 음색 $29, 쓰는 곡: $40 $46
music_voice_29
        FCB    $D2,$00,$00              ; 909A  왼쪽+오른쪽, 피드백 2, 연결 2
        FCB    $00,$0F,$1F,$1F,$00,$0A  ; 909D  M1: DT1 0 MUL 0, TL 15, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 10
        FCB    $04,$1A,$1F,$0C,$0C,$8B  ; 90A3  C1: DT1 0 MUL 4, TL 26, KS 0 AR 31, D1R 12, DT2 0 D2R 12, D1L 8 RR 11
        FCB    $00,$20,$1F,$0E,$0A,$38  ; 90A9  M2: DT1 0 MUL 0, TL 32, KS 0 AR 31, D1R 14, DT2 0 D2R 10, D1L 3 RR 8
        FCB    $00,$10,$1E,$8B,$09,$1C  ; 90AF  C2 (캐리어): DT1 0 MUL 0, TL 16, KS 0 AR 30, AM D1R 11, DT2 0 D2R 9, D1L 1 RR 12

* 음색 $2A, 쓰는 곡: $43 $44 $46 $48
music_voice_2A
        FCB    $FC,$00,$00              ; 90B5  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $30,$20,$9F,$0E,$00,$DF  ; 90B8  M1: DT1 3 MUL 0, TL 32, KS 2 AR 31, D1R 14, DT2 0 D2R 0, D1L 13 RR 15
        FCB    $24,$00,$1F,$0D,$00,$DF  ; 90BE  C1 (캐리어): DT1 2 MUL 4, TL 0, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 13 RR 15
        FCB    $40,$01,$1F,$09,$00,$D7  ; 90C4  M2: DT1 4 MUL 0, TL 1, KS 0 AR 31, D1R 9, DT2 0 D2R 0, D1L 13 RR 7
        FCB    $70,$00,$1F,$89,$00,$D8  ; 90CA  C2 (캐리어): DT1 7 MUL 0, TL 0, KS 0 AR 31, AM D1R 9, DT2 0 D2R 0, D1L 13 RR 8

* 음색 $2B, 쓰는 곡: $43
music_voice_2B
        FCB    $C0,$00,$00              ; 90D0  왼쪽+오른쪽, 피드백 0, 연결 0
        FCB    $34,$20,$D0,$0F,$00,$33  ; 90D3  M1: DT1 3 MUL 4, TL 32, KS 3 AR 16, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $52,$14,$13,$1F,$00,$05  ; 90D9  C1: DT1 5 MUL 2, TL 20, KS 0 AR 19, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $02,$16,$1A,$10,$00,$03  ; 90DF  M2: DT1 0 MUL 2, TL 22, KS 0 AR 26, D1R 16, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $04,$10,$1B,$10,$00,$08  ; 90E5  C2 (캐리어): DT1 0 MUL 4, TL 16, KS 0 AR 27, D1R 16, DT2 0 D2R 0, D1L 0 RR 8

* 음색 $2C, 쓰이지 않음: 고르는 트랙 없음
music_voice_2C
        FCB    $80,$00,$00              ; 90EB  오른쪽, 피드백 0, 연결 0
        FCB    $34,$20,$D0,$0F,$00,$33  ; 90EE  M1: DT1 3 MUL 4, TL 32, KS 3 AR 16, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $52,$14,$13,$1F,$00,$05  ; 90F4  C1: DT1 5 MUL 2, TL 20, KS 0 AR 19, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $02,$16,$1A,$10,$00,$03  ; 90FA  M2: DT1 0 MUL 2, TL 22, KS 0 AR 26, D1R 16, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $04,$10,$1B,$10,$00,$08  ; 9100  C2 (캐리어): DT1 0 MUL 4, TL 16, KS 0 AR 27, D1R 16, DT2 0 D2R 0, D1L 0 RR 8

* 음색 $2D, 쓰이지 않음: 고르는 트랙 없음
music_voice_2D
        FCB    $40,$00,$00              ; 9106  왼쪽, 피드백 0, 연결 0
        FCB    $34,$20,$D0,$0F,$00,$33  ; 9109  M1: DT1 3 MUL 4, TL 32, KS 3 AR 16, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $52,$14,$13,$1F,$00,$05  ; 910F  C1: DT1 5 MUL 2, TL 20, KS 0 AR 19, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $02,$16,$1A,$10,$00,$03  ; 9115  M2: DT1 0 MUL 2, TL 22, KS 0 AR 26, D1R 16, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $04,$10,$1B,$10,$00,$08  ; 911B  C2 (캐리어): DT1 0 MUL 4, TL 16, KS 0 AR 27, D1R 16, DT2 0 D2R 0, D1L 0 RR 8

* 음색 $2E, 쓰는 곡: $42
music_voice_2E
        FCB    $F8,$00,$00              ; 9121  왼쪽+오른쪽, 피드백 7, 연결 0
        FCB    $33,$20,$D0,$0F,$00,$33  ; 9124  M1: DT1 3 MUL 3, TL 32, KS 3 AR 16, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $01,$14,$13,$1F,$00,$05  ; 912A  C1: DT1 0 MUL 1, TL 20, KS 0 AR 19, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $01,$16,$1A,$1F,$00,$03  ; 9130  M2: DT1 0 MUL 1, TL 22, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $01,$10,$1B,$1F,$00,$0B  ; 9136  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 0 AR 27, D1R 31, DT2 0 D2R 0, D1L 0 RR 11

* 음색 $2F, 쓰는 곡: $44
music_voice_2F
        FCB    $F8,$00,$00              ; 913C  왼쪽+오른쪽, 피드백 7, 연결 0
        FCB    $31,$12,$DF,$0F,$00,$33  ; 913F  M1: DT1 3 MUL 1, TL 18, KS 3 AR 31, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $51,$18,$1F,$1F,$00,$05  ; 9145  C1: DT1 5 MUL 1, TL 24, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $21,$16,$1F,$1F,$00,$03  ; 914B  M2: DT1 2 MUL 1, TL 22, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $71,$05,$1F,$1F,$00,$0B  ; 9151  C2 (캐리어): DT1 7 MUL 1, TL 5, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 11

* 음색 $30, 쓰는 곡: $42 $45 $46 $48
music_voice_30
        FCB    $FA,$00,$00              ; 9157  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $71,$14,$1F,$0E,$00,$45  ; 915A  M1: DT1 7 MUL 1, TL 20, KS 0 AR 31, D1R 14, DT2 0 D2R 0, D1L 4 RR 5
        FCB    $41,$18,$0C,$00,$00,$05  ; 9160  C1: DT1 4 MUL 1, TL 24, KS 0 AR 12, D1R 0, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $32,$18,$0C,$0E,$00,$55  ; 9166  M2: DT1 3 MUL 2, TL 24, KS 0 AR 12, D1R 14, DT2 0 D2R 0, D1L 5 RR 5
        FCB    $72,$10,$10,$02,$01,$35  ; 916C  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 16, D1R 2, DT2 0 D2R 1, D1L 3 RR 5

* 음색 $31, 쓰는 곡: $40
music_voice_31
        FCB    $C5,$00,$00              ; 9172  왼쪽+오른쪽, 피드백 0, 연결 5
        FCB    $40,$10,$5F,$0A,$07,$50  ; 9175  M1: DT1 4 MUL 0, TL 16, KS 1 AR 31, D1R 10, DT2 0 D2R 7, D1L 5 RR 0
        FCB    $12,$10,$5F,$02,$00,$09  ; 917B  C1 (캐리어): DT1 1 MUL 2, TL 16, KS 1 AR 31, D1R 2, DT2 0 D2R 0, D1L 0 RR 9
        FCB    $51,$10,$5F,$1F,$07,$09  ; 9181  M2 (캐리어): DT1 5 MUL 1, TL 16, KS 1 AR 31, D1R 31, DT2 0 D2R 7, D1L 0 RR 9
        FCB    $71,$10,$5F,$0D,$07,$09  ; 9187  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 1 AR 31, D1R 13, DT2 0 D2R 7, D1L 0 RR 9

* 음색 $32, 쓰는 곡: $40 $4B
music_voice_32
        FCB    $FD,$00,$00              ; 918D  왼쪽+오른쪽, 피드백 7, 연결 5
        FCB    $21,$16,$50,$04,$07,$48  ; 9190  M1: DT1 2 MUL 1, TL 22, KS 1 AR 16, D1R 4, DT2 0 D2R 7, D1L 4 RR 8
        FCB    $51,$10,$15,$09,$00,$07  ; 9196  C1 (캐리어): DT1 5 MUL 1, TL 16, KS 0 AR 21, D1R 9, DT2 0 D2R 0, D1L 0 RR 7
        FCB    $21,$10,$50,$11,$04,$08  ; 919C  M2 (캐리어): DT1 2 MUL 1, TL 16, KS 1 AR 16, D1R 17, DT2 0 D2R 4, D1L 0 RR 8
        FCB    $72,$10,$54,$06,$08,$48  ; 91A2  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 1 AR 20, D1R 6, DT2 0 D2R 8, D1L 4 RR 8

* 음색 $33, 쓰는 곡: $48 $4A
music_voice_33
        FCB    $F8,$00,$00              ; 91A8  왼쪽+오른쪽, 피드백 7, 연결 0
        FCB    $31,$1B,$10,$0F,$00,$33  ; 91AB  M1: DT1 3 MUL 1, TL 27, KS 0 AR 16, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $51,$1C,$13,$1F,$00,$05  ; 91B1  C1: DT1 5 MUL 1, TL 28, KS 0 AR 19, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $21,$1B,$1A,$1F,$00,$03  ; 91B7  M2: DT1 2 MUL 1, TL 27, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $71,$10,$1B,$9F,$00,$08  ; 91BD  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 0 AR 27, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 8

* 음색 $34, 쓰는 곡: $48
music_voice_34
        FCB    $B8,$00,$00              ; 91C3  오른쪽, 피드백 7, 연결 0
        FCB    $31,$1B,$10,$0F,$00,$33  ; 91C6  M1: DT1 3 MUL 1, TL 27, KS 0 AR 16, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $51,$1C,$13,$1F,$00,$05  ; 91CC  C1: DT1 5 MUL 1, TL 28, KS 0 AR 19, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $21,$1B,$1A,$1F,$00,$03  ; 91D2  M2: DT1 2 MUL 1, TL 27, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $71,$10,$1B,$9F,$00,$08  ; 91D8  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 0 AR 27, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 8

* 음색 $35, 쓰는 곡: $48
music_voice_35
        FCB    $78,$00,$00              ; 91DE  왼쪽, 피드백 7, 연결 0
        FCB    $31,$1B,$10,$0F,$00,$33  ; 91E1  M1: DT1 3 MUL 1, TL 27, KS 0 AR 16, D1R 15, DT2 0 D2R 0, D1L 3 RR 3
        FCB    $51,$1C,$13,$1F,$00,$05  ; 91E7  C1: DT1 5 MUL 1, TL 28, KS 0 AR 19, D1R 31, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $21,$1B,$1A,$1F,$00,$03  ; 91ED  M2: DT1 2 MUL 1, TL 27, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $71,$10,$1B,$9F,$00,$08  ; 91F3  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 0 AR 27, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 8

* 음색 $36, 쓰이지 않음: 고르는 트랙 없음
music_voice_36
        FCB    $EA,$00,$00              ; 91F9  왼쪽+오른쪽, 피드백 5, 연결 2
        FCB    $72,$08,$9D,$0D,$09,$16  ; 91FC  M1: DT1 7 MUL 2, TL 8, KS 2 AR 29, D1R 13, DT2 0 D2R 9, D1L 1 RR 6
        FCB    $31,$08,$5F,$12,$02,$34  ; 9202  C1: DT1 3 MUL 1, TL 8, KS 1 AR 31, D1R 18, DT2 0 D2R 2, D1L 3 RR 4
        FCB    $71,$0F,$1F,$05,$07,$C9  ; 9208  M2: DT1 7 MUL 1, TL 15, KS 0 AR 31, D1R 5, DT2 0 D2R 7, D1L 12 RR 9
        FCB    $34,$10,$5F,$80,$0A,$B6  ; 920E  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 1 AR 31, AM D1R 0, DT2 0 D2R 10, D1L 11 RR 6

* 음색 $37, 쓰는 곡: $47
music_voice_37
        FCB    $AA,$00,$00              ; 9214  오른쪽, 피드백 5, 연결 2
        FCB    $72,$08,$9D,$0D,$09,$16  ; 9217  M1: DT1 7 MUL 2, TL 8, KS 2 AR 29, D1R 13, DT2 0 D2R 9, D1L 1 RR 6
        FCB    $31,$08,$5F,$12,$02,$34  ; 921D  C1: DT1 3 MUL 1, TL 8, KS 1 AR 31, D1R 18, DT2 0 D2R 2, D1L 3 RR 4
        FCB    $71,$0F,$1F,$05,$07,$C9  ; 9223  M2: DT1 7 MUL 1, TL 15, KS 0 AR 31, D1R 5, DT2 0 D2R 7, D1L 12 RR 9
        FCB    $34,$10,$5F,$80,$0A,$B6  ; 9229  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 1 AR 31, AM D1R 0, DT2 0 D2R 10, D1L 11 RR 6

* 음색 $38, 쓰는 곡: $47
music_voice_38
        FCB    $6A,$00,$00              ; 922F  왼쪽, 피드백 5, 연결 2
        FCB    $72,$08,$9D,$0D,$09,$16  ; 9232  M1: DT1 7 MUL 2, TL 8, KS 2 AR 29, D1R 13, DT2 0 D2R 9, D1L 1 RR 6
        FCB    $31,$08,$5F,$12,$02,$34  ; 9238  C1: DT1 3 MUL 1, TL 8, KS 1 AR 31, D1R 18, DT2 0 D2R 2, D1L 3 RR 4
        FCB    $71,$0F,$1F,$05,$07,$C9  ; 923E  M2: DT1 7 MUL 1, TL 15, KS 0 AR 31, D1R 5, DT2 0 D2R 7, D1L 12 RR 9
        FCB    $34,$10,$5F,$80,$0A,$B6  ; 9244  C2 (캐리어): DT1 3 MUL 4, TL 16, KS 1 AR 31, AM D1R 0, DT2 0 D2R 10, D1L 11 RR 6

* 음색 $39, 쓰는 곡: $42 $43 $44 $46 $47 $48 $49 $4A $4B
music_voice_39
        FCB    $D8,$00,$00              ; 924A  왼쪽+오른쪽, 피드백 3, 연결 0
        FCB    $06,$22,$DF,$0F,$07,$23  ; 924D  M1: DT1 0 MUL 6, TL 34, KS 3 AR 31, D1R 15, DT2 0 D2R 7, D1L 2 RR 3
        FCB    $05,$2A,$DF,$0D,$06,$23  ; 9253  C1: DT1 0 MUL 5, TL 42, KS 3 AR 31, D1R 13, DT2 0 D2R 6, D1L 2 RR 3
        FCB    $00,$18,$9F,$1F,$05,$03  ; 9259  M2: DT1 0 MUL 0, TL 24, KS 2 AR 31, D1R 31, DT2 0 D2R 5, D1L 0 RR 3
        FCB    $01,$10,$9F,$9F,$02,$06  ; 925F  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 2 AR 31, AM D1R 31, DT2 0 D2R 2, D1L 0 RR 6

* 음색 $3A, 쓰이지 않음: 고르는 트랙 없음
music_voice_3A
        FCB    $98,$00,$00              ; 9265  오른쪽, 피드백 3, 연결 0
        FCB    $06,$22,$DF,$0F,$07,$23  ; 9268  M1: DT1 0 MUL 6, TL 34, KS 3 AR 31, D1R 15, DT2 0 D2R 7, D1L 2 RR 3
        FCB    $05,$2A,$DF,$0D,$06,$23  ; 926E  C1: DT1 0 MUL 5, TL 42, KS 3 AR 31, D1R 13, DT2 0 D2R 6, D1L 2 RR 3
        FCB    $00,$18,$9F,$1F,$05,$03  ; 9274  M2: DT1 0 MUL 0, TL 24, KS 2 AR 31, D1R 31, DT2 0 D2R 5, D1L 0 RR 3
        FCB    $01,$10,$9F,$9F,$02,$06  ; 927A  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 2 AR 31, AM D1R 31, DT2 0 D2R 2, D1L 0 RR 6

* 음색 $3B, 쓰이지 않음: 고르는 트랙 없음
music_voice_3B
        FCB    $58,$00,$00              ; 9280  왼쪽, 피드백 3, 연결 0
        FCB    $06,$22,$DF,$0F,$07,$23  ; 9283  M1: DT1 0 MUL 6, TL 34, KS 3 AR 31, D1R 15, DT2 0 D2R 7, D1L 2 RR 3
        FCB    $05,$2A,$DF,$0D,$06,$23  ; 9289  C1: DT1 0 MUL 5, TL 42, KS 3 AR 31, D1R 13, DT2 0 D2R 6, D1L 2 RR 3
        FCB    $00,$18,$9F,$1F,$05,$03  ; 928F  M2: DT1 0 MUL 0, TL 24, KS 2 AR 31, D1R 31, DT2 0 D2R 5, D1L 0 RR 3
        FCB    $01,$10,$9F,$9F,$02,$06  ; 9295  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 2 AR 31, AM D1R 31, DT2 0 D2R 2, D1L 0 RR 6

* 음색 $3C, 쓰는 곡: $42 $46 $48 $4D
music_voice_3C
        FCB    $FC,$00,$00              ; 929B  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $31,$1B,$1F,$1F,$00,$02  ; 929E  M1: DT1 3 MUL 1, TL 27, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $72,$10,$14,$9F,$00,$06  ; 92A4  C1 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 20, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $70,$16,$1F,$1F,$00,$02  ; 92AA  M2: DT1 7 MUL 0, TL 22, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $30,$10,$14,$9F,$00,$06  ; 92B0  C2 (캐리어): DT1 3 MUL 0, TL 16, KS 0 AR 20, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $3D, 쓰는 곡: $42 $48 $49
music_voice_3D
        FCB    $BC,$00,$00              ; 92B6  오른쪽, 피드백 7, 연결 4
        FCB    $31,$1B,$1F,$1F,$00,$02  ; 92B9  M1: DT1 3 MUL 1, TL 27, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $72,$10,$14,$9F,$00,$06  ; 92BF  C1 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 20, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $70,$16,$1F,$1F,$00,$02  ; 92C5  M2: DT1 7 MUL 0, TL 22, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $30,$10,$14,$9F,$00,$06  ; 92CB  C2 (캐리어): DT1 3 MUL 0, TL 16, KS 0 AR 20, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $3E, 쓰는 곡: $42 $48 $49
music_voice_3E
        FCB    $7C,$00,$00              ; 92D1  왼쪽, 피드백 7, 연결 4
        FCB    $31,$1B,$1F,$1F,$00,$02  ; 92D4  M1: DT1 3 MUL 1, TL 27, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $72,$10,$14,$9F,$00,$06  ; 92DA  C1 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 20, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $70,$16,$1F,$1F,$00,$02  ; 92E0  M2: DT1 7 MUL 0, TL 22, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $30,$10,$14,$9F,$00,$06  ; 92E6  C2 (캐리어): DT1 3 MUL 0, TL 16, KS 0 AR 20, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $3F, 쓰는 곡: $40 $4C
music_voice_3F
        FCB    $FC,$00,$00              ; 92EC  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $32,$19,$9F,$0F,$00,$12  ; 92EF  M1: DT1 3 MUL 2, TL 25, KS 2 AR 31, D1R 15, DT2 0 D2R 0, D1L 1 RR 2
        FCB    $74,$11,$1F,$80,$00,$08  ; 92F5  C1 (캐리어): DT1 7 MUL 4, TL 17, KS 0 AR 31, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 8
        FCB    $74,$19,$9F,$00,$00,$02  ; 92FB  M2: DT1 7 MUL 4, TL 25, KS 2 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $32,$10,$1F,$80,$00,$07  ; 9301  C2 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 31, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 7

* 음색 $40, 쓰는 곡: $48
music_voice_40
        FCB    $BC,$00,$00              ; 9307  오른쪽, 피드백 7, 연결 4
        FCB    $32,$19,$9F,$0F,$00,$12  ; 930A  M1: DT1 3 MUL 2, TL 25, KS 2 AR 31, D1R 15, DT2 0 D2R 0, D1L 1 RR 2
        FCB    $74,$11,$1F,$80,$00,$08  ; 9310  C1 (캐리어): DT1 7 MUL 4, TL 17, KS 0 AR 31, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 8
        FCB    $74,$19,$9F,$00,$00,$02  ; 9316  M2: DT1 7 MUL 4, TL 25, KS 2 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $32,$10,$1F,$80,$00,$07  ; 931C  C2 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 31, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 7

* 음색 $41, 쓰이지 않음: 고르는 트랙 없음
music_voice_41
        FCB    $7C,$00,$00              ; 9322  왼쪽, 피드백 7, 연결 4
        FCB    $32,$19,$9F,$0F,$00,$12  ; 9325  M1: DT1 3 MUL 2, TL 25, KS 2 AR 31, D1R 15, DT2 0 D2R 0, D1L 1 RR 2
        FCB    $74,$11,$1F,$80,$00,$08  ; 932B  C1 (캐리어): DT1 7 MUL 4, TL 17, KS 0 AR 31, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 8
        FCB    $74,$19,$9F,$00,$00,$02  ; 9331  M2: DT1 7 MUL 4, TL 25, KS 2 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $32,$10,$1F,$80,$00,$07  ; 9337  C2 (캐리어): DT1 3 MUL 2, TL 16, KS 0 AR 31, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 7

* 음색 $42, 쓰는 곡: $40
music_voice_42
        FCB    $C0,$00,$00              ; 933D  왼쪽+오른쪽, 피드백 0, 연결 0
        FCB    $34,$23,$14,$00,$00,$03  ; 9340  M1: DT1 3 MUL 4, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $76,$23,$14,$00,$00,$03  ; 9346  C1: DT1 7 MUL 6, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $73,$23,$14,$00,$00,$03  ; 934C  M2: DT1 7 MUL 3, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $31,$10,$14,$80,$00,$07  ; 9352  C2 (캐리어): DT1 3 MUL 1, TL 16, KS 0 AR 20, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 7

* 음색 $43, 쓰이지 않음: 고르는 트랙 없음
music_voice_43
        FCB    $80,$00,$00              ; 9358  오른쪽, 피드백 0, 연결 0
        FCB    $34,$23,$14,$00,$00,$03  ; 935B  M1: DT1 3 MUL 4, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $76,$23,$14,$00,$00,$03  ; 9361  C1: DT1 7 MUL 6, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $73,$23,$14,$00,$00,$03  ; 9367  M2: DT1 7 MUL 3, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $31,$10,$14,$80,$00,$07  ; 936D  C2 (캐리어): DT1 3 MUL 1, TL 16, KS 0 AR 20, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 7

* 음색 $44, 쓰이지 않음: 고르는 트랙 없음
music_voice_44
        FCB    $40,$00,$00              ; 9373  왼쪽, 피드백 0, 연결 0
        FCB    $34,$23,$14,$00,$00,$03  ; 9376  M1: DT1 3 MUL 4, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $76,$23,$14,$00,$00,$03  ; 937C  C1: DT1 7 MUL 6, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $73,$23,$14,$00,$00,$03  ; 9382  M2: DT1 7 MUL 3, TL 35, KS 0 AR 20, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $31,$10,$14,$80,$00,$07  ; 9388  C2 (캐리어): DT1 3 MUL 1, TL 16, KS 0 AR 20, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 7

* 음색 $45, 쓰이지 않음: 고르는 트랙 없음
music_voice_45
        FCB    $F8,$00,$00              ; 938E  왼쪽+오른쪽, 피드백 7, 연결 0
        FCB    $31,$1B,$1F,$1F,$00,$06  ; 9391  M1: DT1 3 MUL 1, TL 27, KS 0 AR 31, D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $51,$1C,$1A,$1F,$00,$07  ; 9397  C1: DT1 5 MUL 1, TL 28, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 7
        FCB    $21,$1B,$1A,$1F,$00,$06  ; 939D  M2: DT1 2 MUL 1, TL 27, KS 0 AR 26, D1R 31, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $72,$10,$1F,$9F,$00,$07  ; 93A3  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 31, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 7

* 음색 $46, 쓰는 곡: $40 $47
music_voice_46
        FCB    $FA,$00,$00              ; 93A9  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $11,$1B,$59,$0A,$00,$15  ; 93AC  M1: DT1 1 MUL 1, TL 27, KS 1 AR 25, D1R 10, DT2 0 D2R 0, D1L 1 RR 5
        FCB    $15,$0F,$59,$0B,$00,$58  ; 93B2  C1: DT1 1 MUL 5, TL 15, KS 1 AR 25, D1R 11, DT2 0 D2R 0, D1L 5 RR 8
        FCB    $01,$2F,$5C,$0D,$00,$26  ; 93B8  M2: DT1 0 MUL 1, TL 47, KS 1 AR 28, D1R 13, DT2 0 D2R 0, D1L 2 RR 6
        FCB    $11,$10,$4E,$84,$00,$06  ; 93BE  C2 (캐리어): DT1 1 MUL 1, TL 16, KS 1 AR 14, AM D1R 4, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $47, 쓰이지 않음: 고르는 트랙 없음
music_voice_47
        FCB    $BA,$00,$00              ; 93C4  오른쪽, 피드백 7, 연결 2
        FCB    $11,$1B,$59,$0A,$00,$15  ; 93C7  M1: DT1 1 MUL 1, TL 27, KS 1 AR 25, D1R 10, DT2 0 D2R 0, D1L 1 RR 5
        FCB    $15,$0F,$59,$0B,$00,$58  ; 93CD  C1: DT1 1 MUL 5, TL 15, KS 1 AR 25, D1R 11, DT2 0 D2R 0, D1L 5 RR 8
        FCB    $01,$2F,$5C,$0D,$00,$26  ; 93D3  M2: DT1 0 MUL 1, TL 47, KS 1 AR 28, D1R 13, DT2 0 D2R 0, D1L 2 RR 6
        FCB    $11,$10,$4E,$84,$00,$06  ; 93D9  C2 (캐리어): DT1 1 MUL 1, TL 16, KS 1 AR 14, AM D1R 4, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $48, 쓰이지 않음: 고르는 트랙 없음
music_voice_48
        FCB    $7A,$00,$00              ; 93DF  왼쪽, 피드백 7, 연결 2
        FCB    $11,$1B,$59,$0A,$00,$15  ; 93E2  M1: DT1 1 MUL 1, TL 27, KS 1 AR 25, D1R 10, DT2 0 D2R 0, D1L 1 RR 5
        FCB    $15,$0F,$59,$0B,$00,$58  ; 93E8  C1: DT1 1 MUL 5, TL 15, KS 1 AR 25, D1R 11, DT2 0 D2R 0, D1L 5 RR 8
        FCB    $01,$2F,$5C,$0D,$00,$26  ; 93EE  M2: DT1 0 MUL 1, TL 47, KS 1 AR 28, D1R 13, DT2 0 D2R 0, D1L 2 RR 6
        FCB    $11,$10,$4E,$84,$00,$06  ; 93F4  C2 (캐리어): DT1 1 MUL 1, TL 16, KS 1 AR 14, AM D1R 4, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $49, 쓰는 곡: $48 $49
music_voice_49
        FCB    $FA,$00,$00              ; 93FA  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $32,$20,$5D,$1F,$00,$02  ; 93FD  M1: DT1 3 MUL 2, TL 32, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $04,$1D,$5D,$1F,$00,$03  ; 9403  C1: DT1 0 MUL 4, TL 29, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $76,$25,$5D,$1F,$00,$03  ; 9409  M2: DT1 7 MUL 6, TL 37, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $04,$10,$4B,$9F,$00,$06  ; 940F  C2 (캐리어): DT1 0 MUL 4, TL 16, KS 1 AR 11, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $4A, 쓰는 곡: $49
music_voice_4A
        FCB    $BA,$00,$00              ; 9415  오른쪽, 피드백 7, 연결 2
        FCB    $32,$20,$5D,$1F,$00,$02  ; 9418  M1: DT1 3 MUL 2, TL 32, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $04,$1D,$5D,$1F,$00,$03  ; 941E  C1: DT1 0 MUL 4, TL 29, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $76,$25,$5D,$1F,$00,$03  ; 9424  M2: DT1 7 MUL 6, TL 37, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $04,$10,$4B,$9F,$00,$06  ; 942A  C2 (캐리어): DT1 0 MUL 4, TL 16, KS 1 AR 11, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $4B, 쓰이지 않음: 고르는 트랙 없음
music_voice_4B
        FCB    $7A,$00,$00              ; 9430  왼쪽, 피드백 7, 연결 2
        FCB    $32,$20,$5D,$1F,$00,$02  ; 9433  M1: DT1 3 MUL 2, TL 32, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 2
        FCB    $04,$1D,$5D,$1F,$00,$03  ; 9439  C1: DT1 0 MUL 4, TL 29, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $76,$25,$5D,$1F,$00,$03  ; 943F  M2: DT1 7 MUL 6, TL 37, KS 1 AR 29, D1R 31, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $04,$10,$4B,$9F,$00,$06  ; 9445  C2 (캐리어): DT1 0 MUL 4, TL 16, KS 1 AR 11, AM D1R 31, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $4C, 쓰이지 않음: 고르는 트랙 없음
music_voice_4C
        FCB    $C2,$00,$00              ; 944B  왼쪽+오른쪽, 피드백 0, 연결 2
        FCB    $0D,$17,$1F,$1B,$00,$F5  ; 944E  M1: DT1 0 MUL 13, TL 23, KS 0 AR 31, D1R 27, DT2 0 D2R 0, D1L 15 RR 5
        FCB    $08,$20,$1F,$0D,$00,$F5  ; 9454  C1: DT1 0 MUL 8, TL 32, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 15 RR 5
        FCB    $08,$20,$1F,$12,$00,$F4  ; 945A  M2: DT1 0 MUL 8, TL 32, KS 0 AR 31, D1R 18, DT2 0 D2R 0, D1L 15 RR 4
        FCB    $01,$10,$1F,$8C,$00,$F6  ; 9460  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 0 AR 31, AM D1R 12, DT2 0 D2R 0, D1L 15 RR 6

* 음색 $4D, 쓰는 곡: $42 $44
music_voice_4D
        FCB    $82,$00,$00              ; 9466  오른쪽, 피드백 0, 연결 2
        FCB    $0D,$17,$1F,$1B,$00,$F5  ; 9469  M1: DT1 0 MUL 13, TL 23, KS 0 AR 31, D1R 27, DT2 0 D2R 0, D1L 15 RR 5
        FCB    $08,$20,$1F,$0D,$00,$F5  ; 946F  C1: DT1 0 MUL 8, TL 32, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 15 RR 5
        FCB    $08,$20,$1F,$12,$00,$F4  ; 9475  M2: DT1 0 MUL 8, TL 32, KS 0 AR 31, D1R 18, DT2 0 D2R 0, D1L 15 RR 4
        FCB    $01,$10,$1F,$8C,$00,$F6  ; 947B  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 0 AR 31, AM D1R 12, DT2 0 D2R 0, D1L 15 RR 6

* 음색 $4E, 쓰는 곡: $44
music_voice_4E
        FCB    $42,$00,$00              ; 9481  왼쪽, 피드백 0, 연결 2
        FCB    $0D,$17,$1F,$1B,$00,$F5  ; 9484  M1: DT1 0 MUL 13, TL 23, KS 0 AR 31, D1R 27, DT2 0 D2R 0, D1L 15 RR 5
        FCB    $08,$20,$1F,$0D,$00,$F5  ; 948A  C1: DT1 0 MUL 8, TL 32, KS 0 AR 31, D1R 13, DT2 0 D2R 0, D1L 15 RR 5
        FCB    $08,$20,$1F,$12,$00,$F4  ; 9490  M2: DT1 0 MUL 8, TL 32, KS 0 AR 31, D1R 18, DT2 0 D2R 0, D1L 15 RR 4
        FCB    $01,$10,$1F,$8C,$00,$F6  ; 9496  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 0 AR 31, AM D1R 12, DT2 0 D2R 0, D1L 15 RR 6

* 음색 $4F, 쓰는 곡: $44 $48
music_voice_4F
        FCB    $F8,$00,$00              ; 949C  왼쪽+오른쪽, 피드백 7, 연결 0
        FCB    $33,$20,$DA,$08,$05,$22  ; 949F  M1: DT1 3 MUL 3, TL 32, KS 3 AR 26, D1R 8, DT2 0 D2R 5, D1L 2 RR 2
        FCB    $34,$20,$DD,$05,$04,$12  ; 94A5  C1: DT1 3 MUL 4, TL 32, KS 3 AR 29, D1R 5, DT2 0 D2R 4, D1L 1 RR 2
        FCB    $31,$1F,$DC,$04,$02,$32  ; 94AB  M2: DT1 3 MUL 1, TL 31, KS 3 AR 28, D1R 4, DT2 0 D2R 2, D1L 3 RR 2
        FCB    $31,$10,$DF,$8A,$03,$11  ; 94B1  C2 (캐리어): DT1 3 MUL 1, TL 16, KS 3 AR 31, AM D1R 10, DT2 0 D2R 3, D1L 1 RR 1

* 음색 $50, 쓰는 곡: $49
music_voice_50
        FCB    $F9,$00,$00              ; 94B7  왼쪽+오른쪽, 피드백 7, 연결 1
        FCB    $03,$1E,$1F,$0F,$0E,$5A  ; 94BA  M1: DT1 0 MUL 3, TL 30, KS 0 AR 31, D1R 15, DT2 0 D2R 14, D1L 5 RR 10
        FCB    $05,$22,$98,$0E,$05,$44  ; 94C0  C1: DT1 0 MUL 5, TL 34, KS 2 AR 24, D1R 14, DT2 0 D2R 5, D1L 4 RR 4
        FCB    $01,$39,$1F,$0E,$08,$66  ; 94C6  M2: DT1 0 MUL 1, TL 57, KS 0 AR 31, D1R 14, DT2 0 D2R 8, D1L 6 RR 6
        FCB    $01,$10,$5F,$91,$05,$05  ; 94CC  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 1 AR 31, AM D1R 17, DT2 0 D2R 5, D1L 0 RR 5

* 음색 $51, 쓰는 곡: $49
music_voice_51
        FCB    $B9,$00,$00              ; 94D2  오른쪽, 피드백 7, 연결 1
        FCB    $03,$1E,$1F,$0F,$0E,$5A  ; 94D5  M1: DT1 0 MUL 3, TL 30, KS 0 AR 31, D1R 15, DT2 0 D2R 14, D1L 5 RR 10
        FCB    $05,$22,$98,$0E,$05,$44  ; 94DB  C1: DT1 0 MUL 5, TL 34, KS 2 AR 24, D1R 14, DT2 0 D2R 5, D1L 4 RR 4
        FCB    $01,$39,$1F,$0E,$08,$66  ; 94E1  M2: DT1 0 MUL 1, TL 57, KS 0 AR 31, D1R 14, DT2 0 D2R 8, D1L 6 RR 6
        FCB    $01,$10,$5F,$91,$05,$05  ; 94E7  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 1 AR 31, AM D1R 17, DT2 0 D2R 5, D1L 0 RR 5

* 음색 $52, 쓰이지 않음: 고르는 트랙 없음
music_voice_52
        FCB    $79,$00,$00              ; 94ED  왼쪽, 피드백 7, 연결 1
        FCB    $03,$1E,$1F,$0F,$0E,$5A  ; 94F0  M1: DT1 0 MUL 3, TL 30, KS 0 AR 31, D1R 15, DT2 0 D2R 14, D1L 5 RR 10
        FCB    $05,$22,$98,$0E,$05,$44  ; 94F6  C1: DT1 0 MUL 5, TL 34, KS 2 AR 24, D1R 14, DT2 0 D2R 5, D1L 4 RR 4
        FCB    $01,$39,$1F,$0E,$08,$66  ; 94FC  M2: DT1 0 MUL 1, TL 57, KS 0 AR 31, D1R 14, DT2 0 D2R 8, D1L 6 RR 6
        FCB    $01,$10,$5F,$91,$05,$05  ; 9502  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 1 AR 31, AM D1R 17, DT2 0 D2R 5, D1L 0 RR 5

* 음색 $53, 쓰이지 않음: 고르는 트랙 없음
music_voice_53
        FCB    $FC,$00,$00              ; 9508  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $31,$1D,$48,$03,$01,$26  ; 950B  M1: DT1 3 MUL 1, TL 29, KS 1 AR 8, D1R 3, DT2 0 D2R 1, D1L 2 RR 6
        FCB    $71,$10,$8D,$81,$01,$24  ; 9511  C1 (캐리어): DT1 7 MUL 1, TL 16, KS 2 AR 13, AM D1R 1, DT2 0 D2R 1, D1L 2 RR 4
        FCB    $3E,$2A,$96,$0C,$08,$44  ; 9517  M2: DT1 3 MUL 14, TL 42, KS 2 AR 22, D1R 12, DT2 0 D2R 8, D1L 4 RR 4
        FCB    $71,$10,$96,$84,$01,$24  ; 951D  C2 (캐리어): DT1 7 MUL 1, TL 16, KS 2 AR 22, AM D1R 4, DT2 0 D2R 1, D1L 2 RR 4

* 음색 $54, 쓰는 곡: $46 $49 $4D
music_voice_54
        FCB    $F4,$00,$00              ; 9523  왼쪽+오른쪽, 피드백 6, 연결 4
        FCB    $30,$13,$0C,$07,$03,$05  ; 9526  M1: DT1 3 MUL 0, TL 19, KS 0 AR 12, D1R 7, DT2 0 D2R 3, D1L 0 RR 5
        FCB    $70,$18,$57,$8D,$00,$05  ; 952C  C1 (캐리어): DT1 7 MUL 0, TL 24, KS 1 AR 23, AM D1R 13, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $30,$0C,$0E,$07,$02,$16  ; 9532  M2: DT1 3 MUL 0, TL 12, KS 0 AR 14, D1R 7, DT2 0 D2R 2, D1L 1 RR 6
        FCB    $70,$18,$56,$8D,$00,$06  ; 9538  C2 (캐리어): DT1 7 MUL 0, TL 24, KS 1 AR 22, AM D1R 13, DT2 0 D2R 0, D1L 0 RR 6

* 음색 $55, 쓰는 곡: $48 $4C
music_voice_55
        FCB    $FA,$00,$00              ; 953E  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $22,$23,$1F,$07,$00,$06  ; 9541  M1: DT1 2 MUL 2, TL 35, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $03,$14,$03,$07,$00,$3F  ; 9547  C1: DT1 0 MUL 3, TL 20, KS 0 AR 3, D1R 7, DT2 0 D2R 0, D1L 3 RR 15
        FCB    $73,$14,$1F,$07,$00,$53  ; 954D  M2: DT1 7 MUL 3, TL 20, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 5 RR 3
        FCB    $22,$10,$1F,$8F,$00,$05  ; 9553  C2 (캐리어): DT1 2 MUL 2, TL 16, KS 0 AR 31, AM D1R 15, DT2 0 D2R 0, D1L 0 RR 5

* 음색 $56, 쓰는 곡: $4C
music_voice_56
        FCB    $BA,$00,$00              ; 9559  오른쪽, 피드백 7, 연결 2
        FCB    $22,$23,$1F,$07,$00,$06  ; 955C  M1: DT1 2 MUL 2, TL 35, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $03,$14,$03,$07,$00,$3F  ; 9562  C1: DT1 0 MUL 3, TL 20, KS 0 AR 3, D1R 7, DT2 0 D2R 0, D1L 3 RR 15
        FCB    $73,$14,$1F,$07,$00,$53  ; 9568  M2: DT1 7 MUL 3, TL 20, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 5 RR 3
        FCB    $22,$10,$1F,$8F,$00,$05  ; 956E  C2 (캐리어): DT1 2 MUL 2, TL 16, KS 0 AR 31, AM D1R 15, DT2 0 D2R 0, D1L 0 RR 5

* 음색 $57, 쓰는 곡: $49 $4C
music_voice_57
        FCB    $7A,$00,$00              ; 9574  왼쪽, 피드백 7, 연결 2
        FCB    $22,$23,$1F,$07,$00,$06  ; 9577  M1: DT1 2 MUL 2, TL 35, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 0 RR 6
        FCB    $03,$14,$03,$07,$00,$3F  ; 957D  C1: DT1 0 MUL 3, TL 20, KS 0 AR 3, D1R 7, DT2 0 D2R 0, D1L 3 RR 15
        FCB    $73,$14,$1F,$07,$00,$53  ; 9583  M2: DT1 7 MUL 3, TL 20, KS 0 AR 31, D1R 7, DT2 0 D2R 0, D1L 5 RR 3
        FCB    $22,$10,$1F,$8F,$00,$05  ; 9589  C2 (캐리어): DT1 2 MUL 2, TL 16, KS 0 AR 31, AM D1R 15, DT2 0 D2R 0, D1L 0 RR 5

* 음색 $58, 쓰는 곡: $42
music_voice_58
        FCB    $FA,$00,$00              ; 958F  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $31,$18,$9F,$0A,$01,$12  ; 9592  M1: DT1 3 MUL 1, TL 24, KS 2 AR 31, D1R 10, DT2 0 D2R 1, D1L 1 RR 2
        FCB    $23,$28,$4F,$08,$00,$18  ; 9598  C1: DT1 2 MUL 3, TL 40, KS 1 AR 15, D1R 8, DT2 0 D2R 0, D1L 1 RR 8
        FCB    $3E,$2B,$96,$0C,$08,$44  ; 959E  M2: DT1 3 MUL 14, TL 43, KS 2 AR 22, D1R 12, DT2 0 D2R 8, D1L 4 RR 4
        FCB    $71,$18,$96,$84,$01,$25  ; 95A4  C2 (캐리어): DT1 7 MUL 1, TL 24, KS 2 AR 22, AM D1R 4, DT2 0 D2R 1, D1L 2 RR 5

* 음색 $59, 쓰이지 않음: 고르는 트랙 없음
music_voice_59
        FCB    $BA,$00,$00              ; 95AA  오른쪽, 피드백 7, 연결 2
        FCB    $31,$18,$9F,$0A,$01,$12  ; 95AD  M1: DT1 3 MUL 1, TL 24, KS 2 AR 31, D1R 10, DT2 0 D2R 1, D1L 1 RR 2
        FCB    $23,$28,$4F,$08,$00,$18  ; 95B3  C1: DT1 2 MUL 3, TL 40, KS 1 AR 15, D1R 8, DT2 0 D2R 0, D1L 1 RR 8
        FCB    $3E,$2B,$96,$0C,$08,$44  ; 95B9  M2: DT1 3 MUL 14, TL 43, KS 2 AR 22, D1R 12, DT2 0 D2R 8, D1L 4 RR 4
        FCB    $71,$18,$96,$84,$01,$25  ; 95BF  C2 (캐리어): DT1 7 MUL 1, TL 24, KS 2 AR 22, AM D1R 4, DT2 0 D2R 1, D1L 2 RR 5

* 음색 $5A, 쓰이지 않음: 고르는 트랙 없음
music_voice_5A
        FCB    $7A,$00,$00              ; 95C5  왼쪽, 피드백 7, 연결 2
        FCB    $31,$18,$9F,$0A,$01,$12  ; 95C8  M1: DT1 3 MUL 1, TL 24, KS 2 AR 31, D1R 10, DT2 0 D2R 1, D1L 1 RR 2
        FCB    $23,$28,$4F,$08,$00,$18  ; 95CE  C1: DT1 2 MUL 3, TL 40, KS 1 AR 15, D1R 8, DT2 0 D2R 0, D1L 1 RR 8
        FCB    $3E,$2B,$96,$0C,$08,$44  ; 95D4  M2: DT1 3 MUL 14, TL 43, KS 2 AR 22, D1R 12, DT2 0 D2R 8, D1L 4 RR 4
        FCB    $71,$18,$96,$84,$01,$25  ; 95DA  C2 (캐리어): DT1 7 MUL 1, TL 24, KS 2 AR 22, AM D1R 4, DT2 0 D2R 1, D1L 2 RR 5

* 음색 $5B, 쓰이지 않음: 고르는 트랙 없음
music_voice_5B
        FCB    $C1,$00,$00              ; 95E0  왼쪽+오른쪽, 피드백 0, 연결 1
        FCB    $32,$1A,$1F,$00,$00,$03  ; 95E3  M1: DT1 3 MUL 2, TL 26, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $73,$20,$13,$00,$00,$03  ; 95E9  C1: DT1 7 MUL 3, TL 32, KS 0 AR 19, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $72,$19,$17,$00,$00,$03  ; 95EF  M2: DT1 7 MUL 2, TL 25, KS 0 AR 23, D1R 0, DT2 0 D2R 0, D1L 0 RR 3
        FCB    $01,$10,$1F,$00,$01,$07  ; 95F5  C2 (캐리어): DT1 0 MUL 1, TL 16, KS 0 AR 31, D1R 0, DT2 0 D2R 1, D1L 0 RR 7

* 음색 $5C, 쓰이지 않음: 고르는 트랙 없음
music_voice_5C
        FCB    $FA,$00,$00              ; 95FB  왼쪽+오른쪽, 피드백 7, 연결 2
        FCB    $71,$1F,$1F,$0E,$00,$45  ; 95FE  M1: DT1 7 MUL 1, TL 31, KS 0 AR 31, D1R 14, DT2 0 D2R 0, D1L 4 RR 5
        FCB    $41,$18,$1F,$00,$00,$05  ; 9604  C1: DT1 4 MUL 1, TL 24, KS 0 AR 31, D1R 0, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $32,$18,$1F,$0E,$00,$55  ; 960A  M2: DT1 3 MUL 2, TL 24, KS 0 AR 31, D1R 14, DT2 0 D2R 0, D1L 5 RR 5
        FCB    $72,$10,$1F,$02,$01,$36  ; 9610  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 0 AR 31, D1R 2, DT2 0 D2R 1, D1L 3 RR 6

* 음색 $5D, 쓰는 곡: $4B
music_voice_5D
        FCB    $BD,$00,$00              ; 9616  오른쪽, 피드백 7, 연결 5
        FCB    $21,$16,$50,$04,$07,$48  ; 9619  M1: DT1 2 MUL 1, TL 22, KS 1 AR 16, D1R 4, DT2 0 D2R 7, D1L 4 RR 8
        FCB    $51,$10,$15,$09,$00,$07  ; 961F  C1 (캐리어): DT1 5 MUL 1, TL 16, KS 0 AR 21, D1R 9, DT2 0 D2R 0, D1L 0 RR 7
        FCB    $21,$10,$50,$11,$04,$08  ; 9625  M2 (캐리어): DT1 2 MUL 1, TL 16, KS 1 AR 16, D1R 17, DT2 0 D2R 4, D1L 0 RR 8
        FCB    $72,$10,$54,$06,$08,$48  ; 962B  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 1 AR 20, D1R 6, DT2 0 D2R 8, D1L 4 RR 8

* 음색 $5E, 쓰는 곡: $4B
music_voice_5E
        FCB    $7D,$00,$00              ; 9631  왼쪽, 피드백 7, 연결 5
        FCB    $21,$16,$50,$04,$07,$48  ; 9634  M1: DT1 2 MUL 1, TL 22, KS 1 AR 16, D1R 4, DT2 0 D2R 7, D1L 4 RR 8
        FCB    $51,$10,$15,$09,$00,$07  ; 963A  C1 (캐리어): DT1 5 MUL 1, TL 16, KS 0 AR 21, D1R 9, DT2 0 D2R 0, D1L 0 RR 7
        FCB    $21,$10,$50,$11,$04,$08  ; 9640  M2 (캐리어): DT1 2 MUL 1, TL 16, KS 1 AR 16, D1R 17, DT2 0 D2R 4, D1L 0 RR 8
        FCB    $72,$10,$54,$06,$08,$48  ; 9646  C2 (캐리어): DT1 7 MUL 2, TL 16, KS 1 AR 20, D1R 6, DT2 0 D2R 8, D1L 4 RR 8

* 음색 $5F, 쓰이지 않음: 고르는 트랙 없음
music_voice_5F
        FCB    $FC,$00,$00              ; 964C  왼쪽+오른쪽, 피드백 7, 연결 4
        FCB    $5A,$21,$16,$00,$00,$07  ; 964F  M1: DT1 5 MUL 10, TL 33, KS 0 AR 22, D1R 0, DT2 0 D2R 0, D1L 0 RR 7
        FCB    $72,$18,$8F,$80,$00,$05  ; 9655  C1 (캐리어): DT1 7 MUL 2, TL 24, KS 2 AR 15, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $70,$08,$98,$00,$00,$05  ; 965B  M2: DT1 7 MUL 0, TL 8, KS 2 AR 24, D1R 0, DT2 0 D2R 0, D1L 0 RR 5
        FCB    $30,$18,$8C,$80,$00,$05  ; 9661  C2 (캐리어): DT1 3 MUL 0, TL 24, KS 2 AR 12, AM D1R 0, DT2 0 D2R 0, D1L 0 RR 5
