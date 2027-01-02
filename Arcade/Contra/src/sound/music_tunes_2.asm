* music_tunes_2 - 시작 주소 $A9D9
* 곡 데이터 2.

* 곡 $43, 채널 3: 도입부 1.4초, 그 뒤 30960틱(62.0초) 무한 반복
music_43_ch3
        FCB    $09,$0F,$08,$01,$DD,$DD,$DD,$4D,$DE,$DE ; A9D9  템포 15 드럼 d13:4 d13:4 d13:4 d13:12 d14:4 d14:4
        FCB    $DE,$D5,$D5,$D5          ; A9E3  d14:4 d5:4 d5:4 d5:4
music_43_ch3_l1
        FCB    $49,$4D,$E9,$D9,$4D,$0D,$00,$07 ; A9E7  d9:12 d13:12 d9:8 d9:4 d13:12 총 7회 연주, 시작점:
        FDB    music_43_ch3_l1          ; A9EF
        FCB    $DE,$DE,$DE,$4E,$D5,$D5,$D5,$D5 ; A9F1  d14:4 d14:4 d14:4 d14:12 d5:4 d5:4 d5:4 d5:4
        FCB    $D5,$D5                  ; A9F9  d5:4 d5:4
music_43_ch3_l2
        FCB    $E9,$D9,$4D,$49,$4D,$E9,$D9,$4D ; A9FB  d9:8 d9:4 d13:12 d9:12 d13:12 d9:8 d9:4 d13:12
        FCB    $49,$4D,$E9,$D9,$4D,$49,$4D,$49 ; AA03  d9:12 d13:12 d9:8 d9:4 d13:12 d9:12 d13:12 d9:12
        FCB    $4D,$E9,$D9,$DD,$DD,$DD  ; AA0B  d13:12 d9:8 d9:4 d13:4 d13:4 d13:4
        FCB    $0D,$00,$02              ; AA11  총 2회 연주, 시작점:
        FDB    music_43_ch3_l2          ; AA14
        FCB    $6D,$5D,$DE,$DE,$DE,$D5,$D5,$D5 ; AA16  d13:48 d13:24 d14:4 d14:4 d14:4 d5:4 d5:4 d5:4
music_43_ch3_l3
        FCB    $49,$4D,$E9,$D9,$4D,$0D,$00,$07 ; AA1E  d9:12 d13:12 d9:8 d9:4 d13:12 총 7회 연주, 시작점:
        FDB    music_43_ch3_l3          ; AA26
        FCB    $DE,$DE,$DE,$4E,$D5,$D5,$D5,$D5 ; AA28  d14:4 d14:4 d14:4 d14:12 d5:4 d5:4 d5:4 d5:4
        FCB    $D5,$D5,$E9,$D9,$E9,$D9,$E9,$D9 ; AA30  d5:4 d5:4 d9:8 d9:4 d9:8 d9:4 d9:8 d9:4
        FCB    $4D,$E9,$D9,$E9,$D9,$E9,$D9,$ED ; AA38  d13:12 d9:8 d9:4 d9:8 d9:4 d9:8 d9:4 d13:8
        FCB    $DD,$E9,$D9,$E9,$D9,$E9,$D9,$4D ; AA40  d13:4 d9:8 d9:4 d9:8 d9:4 d9:8 d9:4 d13:12
        FCB    $E9,$D9,$4D,$DD,$DD,$DD,$DD,$DD ; AA48  d9:8 d9:4 d13:12 d13:4 d13:4 d13:4 d13:4 d13:4
        FCB    $DD,$E9,$D9,$E9,$D9,$E9,$D9,$4D ; AA50  d13:4 d9:8 d9:4 d9:8 d9:4 d9:8 d9:4 d13:12
        FCB    $E9,$D9,$E9,$D9,$E9,$D9,$ED,$DD ; AA58  d9:8 d9:4 d9:8 d9:4 d9:8 d9:4 d13:8 d13:4
        FCB    $E9,$D9,$E9,$D9,$E9,$D9,$4D,$49 ; AA60  d9:8 d9:4 d9:8 d9:4 d9:8 d9:4 d13:12 d9:12
        FCB    $40,$D0,$DD,$DD,$DD,$DD,$DD,$D9 ; AA68  r:12 r:4 d13:4 d13:4 d13:4 d13:4 d13:4 d9:4
        FCB    $D9,$D9,$4D,$D9,$D9,$D9,$ED,$DD ; AA70  d9:4 d9:4 d13:12 d9:4 d9:4 d9:4 d13:8 d13:4
        FCB    $D9,$D9,$D9,$4D,$D9,$D9,$D9,$4D ; AA78  d9:4 d9:4 d9:4 d13:12 d9:4 d9:4 d9:4 d13:12
        FCB    $D9,$D9,$D9,$4D,$D9,$D9,$D9,$ED ; AA80  d9:4 d9:4 d9:4 d13:12 d9:4 d9:4 d9:4 d13:8
        FCB    $DD,$D9,$D9,$D9,$4D,$D9,$D9,$D9 ; AA88  d13:4 d9:4 d9:4 d9:4 d13:12 d9:4 d9:4 d9:4
        FCB    $DD,$DD,$DD,$D9,$D9,$D9,$4D,$D9 ; AA90  d13:4 d13:4 d13:4 d9:4 d9:4 d9:4 d13:12 d9:4
        FCB    $D9,$D9,$ED,$DD,$D9,$D9,$D9,$4D ; AA98  d9:4 d9:4 d13:8 d13:4 d9:4 d9:4 d9:4 d13:12
        FCB    $D9,$D9,$D9,$4D,$DE,$DE,$DE,$D5 ; AAA0  d9:4 d9:4 d9:4 d13:12 d14:4 d14:4 d14:4 d5:4
        FCB    $D5,$D5,$45,$DE,$DE,$DE,$D5,$D5 ; AAA8  d5:4 d5:4 d5:12 d14:4 d14:4 d14:4 d5:4 d5:4
        FCB    $D5,$45,$ED,$DD,$40,$DD,$DD,$DD ; AAB0  d5:4 d5:12 d13:8 d13:4 r:12 d13:4 d13:4 d13:4
        FCB    $DD,$DD,$DD,$DE,$DE,$DE,$D5,$D5 ; AAB8  d13:4 d13:4 d13:4 d14:4 d14:4 d14:4 d5:4 d5:4
        FCB    $D5,$0D,$00,$00          ; AAC0  d5:4 무한 반복, 시작점:
        FDB    music_43_ch3_l1          ; AAC4

* 곡 $43, 채널 4: 도입부 1.4초, 그 뒤 30960틱(62.0초) 무한 반복
music_43_ch4
        FCB    $09,$0F,$0E              ; AAC6  템포 15 음색
        FDB    music_voice_39           ; AAC9
        FCB    $0A,$08,$08,$0B,$60,$03,$50,$40,$D5,$D6 ; AACB  음량 8 게이트 96 o2 r:24 r:12 E2:4 F2:4
        FCB    $D8                      ; AAD5  G2:4
music_43_ch4_l1
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$EA,$DA ; AAD6  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 A2:8 A2:4
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$EA,$DA ; AADE  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 A2:8 A2:4
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$EA,$DA ; AAE6  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 A2:8 A2:4
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$D5,$D6 ; AAEE  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 E2:4 F2:4
        FCB    $D8,$0D,$00,$02          ; AAF6  G2:4 총 2회 연주, 시작점:
        FDB    music_43_ch4_l1          ; AAFA
        FCB    $0E                      ; AAFC  음색
        FDB    music_voice_39           ; AAFD
        FCB    $0A,$08,$08,$0B,$40,$03  ; AAFF  음량 8 게이트 64 o2
music_43_ch4_l2
        FCB    $4A,$48,$4B,$45,$0D,$00,$04 ; AB05  A2:12 G2:12 A#2:12 E2:12 총 4회 연주, 시작점:
        FDB    music_43_ch4_l2          ; AB0C
music_43_ch4_l3
        FCB    $04,$45,$43,$46,$03,$4C  ; AB0E  o3 E3:12 D3:12 F3:12 o2 B2:12
        FCB    $0D,$00,$03              ; AB14  총 3회 연주, 시작점:
        FDB    music_43_ch4_l3          ; AB17
        FCB    $04,$45,$43,$46,$48,$03,$6A,$68 ; AB19  o3 E3:12 D3:12 F3:12 G3:12 o2 A2:48 G2:48
        FCB    $0E                      ; AB21  음색
        FDB    music_voice_39           ; AB22
        FCB    $0A,$08,$08,$0B,$60,$03  ; AB24  음량 8 게이트 96 o2
music_43_ch4_l4
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$EA,$DA ; AB2A  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 A2:8 A2:4
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$EA,$DA ; AB32  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 A2:8 A2:4
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$EA,$DA ; AB3A  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 A2:8 A2:4
        FCB    $EA,$DA,$EA,$DA,$EA,$DA,$D5,$D6 ; AB42  A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 E2:4 F2:4
        FCB    $D8,$0D,$00,$02          ; AB4A  G2:4 총 2회 연주, 시작점:
        FDB    music_43_ch4_l4          ; AB4E
        FCB    $E6,$D6,$E6,$D6,$E6,$D6,$D6,$D8 ; AB50  F2:8 F2:4 F2:8 F2:4 F2:8 F2:4 F2:4 G2:4
        FCB    $D9,$EA,$DA,$EA,$DA,$EA,$DA,$DA ; AB58  G#2:4 A2:8 A2:4 A2:8 A2:4 A2:8 A2:4 A2:4
        FCB    $DC,$DD,$E6,$D6,$E6,$D6,$E6,$D6 ; AB60  B2:4 C3:4 F2:8 F2:4 F2:8 F2:4 F2:8 F2:4
        FCB    $D6,$D8,$D9,$EA,$DA,$EA,$DA,$DA ; AB68  F2:4 G2:4 G#2:4 A2:8 A2:4 A2:8 A2:4 A2:4
        FCB    $DA,$DA,$DD,$DD,$DD,$E6,$D6,$E6 ; AB70  A2:4 A2:4 C3:4 C3:4 C3:4 F2:8 F2:4 F2:8
        FCB    $D6,$E6,$D6,$D6,$D8,$D9,$EA,$DA ; AB78  F2:4 F2:8 F2:4 F2:4 G2:4 G#2:4 A2:8 A2:4
        FCB    $EA,$DA,$EA,$DA,$DA,$DC,$DD,$04 ; AB80  A2:8 A2:4 A2:8 A2:4 A2:4 B2:4 C3:4 o3
        FCB    $E3,$D3,$E1,$D1,$03,$EC,$DC,$EA ; AB88  D3:8 D3:4 C3:8 C3:4 o2 B2:8 B2:4 A2:8
        FCB    $DA,$E5,$D5,$40,$50      ; AB90  A2:4 E2:8 E2:4 r:12 r:24
music_43_ch4_l5
        FCB    $E8,$D8,$04,$D3,$D6,$D8,$03,$E8 ; AB95  G2:8 G2:4 o3 D3:4 F3:4 G3:4 o2 G2:8
        FCB    $D8,$04,$D3,$D6,$D8,$03,$E6,$D6 ; AB9D  G2:4 o3 D3:4 F3:4 G3:4 o2 F2:8 F2:4
        FCB    $04,$D1,$D4,$D6,$03,$E6,$D6,$04 ; ABA5  o3 C3:4 D#3:4 F3:4 o2 F2:8 F2:4 o3
        FCB    $D1,$D4,$D6,$03,$0D,$00,$03 ; ABAD  C3:4 D#3:4 F3:4 o2 총 3회 연주, 시작점:
        FDB    music_43_ch4_l5          ; ABB4
        FCB    $DA,$04,$D1,$D3,$D5,$D4,$D3,$D1 ; ABB6  A2:4 o3 C3:4 D3:4 E3:4 D#3:4 D3:4 C3:4
        FCB    $D0,$D0,$D3,$D5,$D6,$DC,$DB,$DA ; ABBE  r:4 r:4 D3:4 E3:4 F3:4 B3:4 A#3:4 A3:4
        FCB    $D8,$D0,$D0,$E5,$D5,$40,$50,$40 ; ABC6  G3:4 r:4 r:4 E3:8 E3:4 r:12 r:24 r:12
        FCB    $03,$D5,$D6,$D8,$0D,$00,$00 ; ABCE  o2 E2:4 F2:4 G2:4 무한 반복, 시작점:
        FDB    music_43_ch4_l1          ; ABD5

* 곡 $43, 채널 5: 도입부 1.4초, 그 뒤 30960틱(62.0초) 무한 반복
music_43_ch5
        FCB    $09,$0F,$60              ; ABD7  템포 15 r:48
music_43_ch5_l1
        FCB    $0E                      ; ABDA  음색
        FDB    music_voice_14           ; ABDB
        FCB    $0A,$19,$19,$0B,$80      ; ABDD  음량 25 게이트 128
music_43_ch5_l2
        FCB    $05,$DA,$DD,$DC,$06,$D1,$D6,$D5 ; ABE2  o4 A4:4 C5:4 B4:4 o5 C5:4 F5:4 E5:4
        FCB    $05,$DA,$DD,$DC,$06,$D1,$D6,$D5 ; ABEA  o4 A4:4 C5:4 B4:4 o5 C5:4 F5:4 E5:4
        FCB    $0D,$00,$08              ; ABF2  총 8회 연주, 시작점:
        FDB    music_43_ch5_l2          ; ABF5
        FCB    $0E                      ; ABF7  음색
        FDB    music_voice_15           ; ABF8
        FCB    $0A,$12,$16,$0B,$80,$06  ; ABFA  음량 18/22 게이트 128 o5
music_43_ch5_l3
        FCB    $E5,$D5,$40,$50,$0D,$00,$07 ; AC00  E5:8 E5:4 r:12 r:24 총 7회 연주, 시작점:
        FDB    music_43_ch5_l3          ; AC07
        FCB    $05,$E5,$D5,$40,$D6,$D6,$D6,$D8 ; AC09  o4 E4:8 E4:4 r:12 F4:4 F4:4 F4:4 G4:4
        FCB    $D8,$D8,$0E              ; AC11  G4:4 G4:4 음색
        FDB    music_voice_14           ; AC14
        FCB    $0A,$16,$16,$0B,$80,$07,$DA,$D5,$D1,$D5 ; AC16  음량 22 게이트 128 o6 A6:4 E6:4 C6:4 E6:4
        FCB    $D1,$06,$DA,$DD,$DA,$D5,$DA,$D5 ; AC20  C6:4 o5 A5:4 C6:4 A5:4 E5:4 A5:4 E5:4
        FCB    $D1,$DA,$D5,$D1,$D5,$D1,$05,$DA ; AC28  C5:4 A5:4 E5:4 C5:4 E5:4 C5:4 o4 A4:4
        FCB    $DD,$DA,$D5,$DA,$D5,$D1,$0A,$1A,$1A ; AC30  C5:4 A4:4 E4:4 A4:4 E4:4 C4:4 음량 26
music_43_ch5_l4
        FCB    $05,$DA,$DD,$DC,$06,$D1,$D6,$D5 ; AC39  o4 A4:4 C5:4 B4:4 o5 C5:4 F5:4 E5:4
        FCB    $05,$DA,$DD,$DC,$06,$D1,$D6,$D5 ; AC41  o4 A4:4 C5:4 B4:4 o5 C5:4 F5:4 E5:4
        FCB    $0D,$00,$08              ; AC49  총 8회 연주, 시작점:
        FDB    music_43_ch5_l4          ; AC4C
        FCB    $0E                      ; AC4E  음색
        FDB    music_voice_1C           ; AC4F
        FCB    $0A,$15,$15,$0B,$20,$06,$D6,$DA,$DD,$DA ; AC51  음량 21 게이트 32 o5 F5:4 A5:4 C6:4 A5:4
        FCB    $DD,$07,$D6,$D1,$D6,$DA,$D6,$DA ; AC5B  C6:4 o6 F6:4 C6:4 F6:4 A6:4 F6:4 A6:4
        FCB    $DD,$06,$DA,$07,$D1,$D5,$D1,$D5 ; AC63  C7:4 o5 A5:4 o6 C6:4 E6:4 C6:4 E6:4
        FCB    $DA,$D5,$DA,$DD,$DD,$DC,$DA,$06 ; AC6B  A6:4 E6:4 A6:4 C7:4 C7:4 B6:4 A6:4 o5
        FCB    $D6,$DA,$DD,$DA,$DD,$07,$D6,$D1 ; AC73  F5:4 A5:4 C6:4 A5:4 C6:4 o6 F6:4 C6:4
        FCB    $D6,$DA,$D6,$DA,$DD,$D5,$D6,$D8 ; AC7B  F6:4 A6:4 F6:4 A6:4 C7:4 E6:4 F6:4 G6:4
        FCB    $D8,$D6,$D5,$D6,$D5,$D3,$D1,$D3 ; AC83  G6:4 F6:4 E6:4 F6:4 E6:4 D6:4 C6:4 D6:4
        FCB    $D5,$06,$D6,$DA,$DD,$DA,$DD,$07 ; AC8B  E6:4 o5 F5:4 A5:4 C6:4 A5:4 C6:4 o6
        FCB    $D6,$D1,$D6,$DA,$D6,$DA,$DD,$06 ; AC93  F6:4 C6:4 F6:4 A6:4 F6:4 A6:4 C7:4 o5
        FCB    $DA,$07,$D1,$D5,$D1,$D5,$DA,$D5 ; AC9B  A5:4 o6 C6:4 E6:4 C6:4 E6:4 A6:4 E6:4
        FCB    $DA,$DD,$DD,$DC,$DA,$0B,$00,$46,$0B,$60 ; ACA3  A6:4 C7:4 C7:4 B6:4 A6:4 게이트 0 F6:12 게이트 96
        FCB    $D6,$D6,$D5,$0B,$00,$46,$0B,$60,$D6,$D5 ; ACAD  F6:4 F6:4 E6:4 게이트 0 F6:12 게이트 96 F6:4 E6:4
        FCB    $D6,$D8,$DA,$DC,$DC,$07,$D1,$D3 ; ACB7  F6:4 G6:4 A6:4 B6:4 B6:4 o6 C6:4 D6:4
        FCB    $45,$43,$0E              ; ACBF  E6:12 D6:12 음색
        FDB    music_voice_04           ; ACC2
        FCB    $0A,$11,$11,$0B,$40,$60,$05,$D3,$D3,$D0 ; ACC4  음량 17 게이트 64 r:48 o4 D4:4 D4:4 r:4
        FCB    $D5,$D5,$D0,$D0,$D1,$D1,$D5,$D5 ; ACCE  E4:4 E4:4 r:4 r:4 C4:4 C4:4 E4:4 E4:4
        FCB    $D3,$60,$04,$DA,$DC,$05,$D1,$D3 ; ACD6  D4:4 r:48 o3 A3:4 B3:4 o4 C4:4 D4:4
        FCB    $D1,$04,$DC,$DA,$05,$D2,$D3,$D5 ; ACDE  C4:4 o3 B3:4 A3:4 o4 C#4:4 D4:4 E4:4
        FCB    $D3,$D2,$60,$05,$D3,$D3,$D0,$D5 ; ACE6  D4:4 C#4:4 r:48 o4 D4:4 D4:4 r:4 E4:4
        FCB    $D5,$D0,$D0,$D1,$D1,$D5,$D5,$D3 ; ACEE  E4:4 r:4 r:4 C4:4 C4:4 E4:4 E4:4 D4:4
        FCB    $04,$DA,$05,$D1,$D3,$D5,$D4,$D3 ; ACF6  o3 A3:4 o4 C4:4 D4:4 E4:4 D#4:4 D4:4
        FCB    $D1,$D0,$D0,$D3,$D5,$D6,$DC,$DB ; ACFE  C4:4 r:4 r:4 D4:4 E4:4 F4:4 B4:4 A#4:4
        FCB    $DA,$D8,$D0,$D0,$0E      ; AD06  A4:4 G4:4 r:4 r:4 음색
        FDB    music_voice_2B           ; AD0B
        FCB    $0A,$15,$15,$0B,$40,$05,$E3,$D3,$40,$60 ; AD0D  음량 21 게이트 64 o4 D4:8 D4:4 r:12 r:48
        FCB    $0D,$00,$00              ; AD17  무한 반복, 시작점:
        FDB    music_43_ch5_l1          ; AD1A

* 곡 $43, 채널 6: 도입부 1.4초, 그 뒤 30960틱(62.0초) 무한 반복
music_43_ch6
        FCB    $09,$0F,$0E              ; AD1C  템포 15 음색
        FDB    music_voice_2B           ; AD1F
        FCB    $0A,$15,$15,$0B,$40,$03,$50,$40,$DC,$04 ; AD21  음량 21 게이트 64 o2 r:24 r:12 B2:4 o3
        FCB    $D1,$D3                  ; AD2B  C3:4 D3:4
music_43_ch6_l1
        FCB    $0E                      ; AD2D  음색
        FDB    music_voice_2B           ; AD2E
        FCB    $0A,$15,$15,$0B,$40      ; AD30  음량 21 게이트 64
music_43_ch6_l2
        FCB    $04,$A5,$D5,$D6,$D8,$EC,$0B,$00,$DA ; AD35  o3 E3:36 E3:4 F3:4 G3:4 B3:8 게이트 0 A3:4
        FCB    $0B,$60,$5A,$DA,$D8,$D6,$E8,$0B,$00,$D6 ; AD3E  게이트 96 A3:24 A3:4 G3:4 F3:4 G3:8 게이트 0 F3:4
        FCB    $0B,$60,$A6,$E8,$0B,$00,$D6,$0B,$60,$46 ; AD48  게이트 96 F3:36 G3:8 게이트 0 F3:4 게이트 96 F3:12
        FCB    $E3,$03,$0B,$00,$DC,$0B,$60,$4C ; AD52  D3:8 o2 게이트 0 B2:4 게이트 96 B2:12
        FCB    $0D,$00,$02              ; AD5A  총 2회 연주, 시작점:
        FDB    music_43_ch6_l2          ; AD5D
        FCB    $0E                      ; AD5F  음색
        FDB    music_voice_16           ; AD60
        FCB    $0A,$12,$16,$0B,$80,$05  ; AD62  음량 18/22 게이트 128 o4
music_43_ch6_l3
        FCB    $EA,$DA,$40,$50,$0D,$00,$04 ; AD68  A4:8 A4:4 r:12 r:24 총 4회 연주, 시작점:
        FDB    music_43_ch6_l3          ; AD6F
music_43_ch6_l4
        FCB    $EC,$DC,$40,$50,$0D,$00,$03 ; AD71  B4:8 B4:4 r:12 r:24 총 3회 연주, 시작점:
        FDB    music_43_ch6_l4          ; AD78
        FCB    $EC,$DC,$40,$06,$D1,$D1,$D1,$D3 ; AD7A  B4:8 B4:4 r:12 o5 C5:4 C5:4 C5:4 D5:4
        FCB    $D3,$D3,$0E              ; AD82  D5:4 D5:4 음색
        FDB    music_voice_2A           ; AD85
        FCB    $0A,$0F,$0F,$0B,$40,$05,$65,$63 ; AD87  음량 15 게이트 64 o4 E4:48 D4:48
        FCB    $0E                      ; AD8F  음색
        FDB    music_voice_2B           ; AD90
        FCB    $0A,$15,$15,$0B,$40      ; AD92  음량 21 게이트 64
music_43_ch6_l5
        FCB    $04,$A5,$D5,$D6,$D8,$EC,$0B,$00,$DA ; AD97  o3 E3:36 E3:4 F3:4 G3:4 B3:8 게이트 0 A3:4
        FCB    $0B,$60,$5A,$DA,$D8,$D6,$E8,$0B,$00,$D6 ; ADA0  게이트 96 A3:24 A3:4 G3:4 F3:4 G3:8 게이트 0 F3:4
        FCB    $0B,$60,$A6,$E8,$0B,$00,$D6,$0B,$60,$46 ; ADAA  게이트 96 F3:36 G3:8 게이트 0 F3:4 게이트 96 F3:12
        FCB    $E3,$03,$0B,$00,$DC,$0B,$60,$4C ; ADB4  D3:8 o2 게이트 0 B2:4 게이트 96 B2:12
        FCB    $0D,$00,$02              ; ADBC  총 2회 연주, 시작점:
        FDB    music_43_ch6_l5          ; ADBF
        FCB    $0E                      ; ADC1  음색
        FDB    music_voice_2B           ; ADC2
        FCB    $0A,$14,$14,$0B,$40,$04,$A1,$D1,$D3,$D5 ; ADC4  음량 20 게이트 64 o3 C3:36 C3:4 D3:4 E3:4
        FCB    $E6,$0B,$00,$D5,$0B,$60,$45,$D5,$D6,$D8 ; ADCE  F3:8 게이트 0 E3:4 게이트 96 E3:12 E3:4 F3:4 G3:4
        FCB    $D8,$D6,$D5,$A1,$D1,$D3,$D5,$D8 ; ADD8  G3:4 F3:4 E3:4 C3:36 C3:4 D3:4 E3:4 G3:4
        FCB    $DA,$DC,$DC,$DA,$D8,$DA,$D8,$D6 ; ADE0  A3:4 B3:4 B3:4 A3:4 G3:4 A3:4 G3:4 F3:4
        FCB    $D8,$D6,$D5,$04,$A1,$D1,$D3,$D5 ; ADE8  G3:4 F3:4 E3:4 o3 C3:36 C3:4 D3:4 E3:4
        FCB    $E6,$0B,$00,$D5,$0B,$60,$45,$D8,$DA,$DC ; ADF0  F3:8 게이트 0 E3:4 게이트 96 E3:12 G3:4 A3:4 B3:4
        FCB    $05,$D3,$D1,$04,$DC,$0B,$00,$4A,$0B,$60 ; ADFA  o4 D4:4 C4:4 o3 B3:4 게이트 0 A3:12 게이트 96
        FCB    $DA,$DA,$D8,$0B,$00,$4A,$0B,$60,$DA,$D8 ; AE04  A3:4 A3:4 G3:4 게이트 0 A3:12 게이트 96 A3:4 G3:4
        FCB    $DA,$DC,$05,$D1,$D3,$D3,$D5,$D6 ; AE0E  A3:4 B3:4 o4 C4:4 D4:4 D4:4 E4:4 F4:4
        FCB    $0B,$18,$48,$48,$0B,$40,$0E ; AE16  게이트 24 G4:12 G4:12 게이트 64 음색
        FDB    music_voice_2B           ; AE1D
        FCB    $0A,$15,$15,$0B,$40,$04,$D8,$D8,$D3,$E3 ; AE1F  음량 21 게이트 64 o3 G3:4 G3:4 D3:4 D3:8
        FCB    $0B,$00,$D3,$0B,$60,$53,$0E ; AE29  게이트 0 D3:4 게이트 96 D3:24 음색
        FDB    music_voice_04           ; AE30
        FCB    $0A,$11,$11,$0B,$40,$04,$DA,$DA,$D0,$DC ; AE32  음량 17 게이트 64 o3 A3:4 A3:4 r:4 B3:4
        FCB    $DC,$D0,$D0,$D8,$D8,$DC,$DC,$DA ; AE3C  B3:4 r:4 r:4 G3:4 G3:4 B3:4 B3:4 A3:4
        FCB    $0E                      ; AE44  음색
        FDB    music_voice_2B           ; AE45
        FCB    $0A,$15,$15,$0B,$40,$04,$D3,$D3,$D0,$E6 ; AE47  음량 21 게이트 64 o3 D3:4 D3:4 r:4 F3:8
        FCB    $0B,$00,$D3,$0B,$60,$53,$0E ; AE51  게이트 0 D3:4 게이트 96 D3:24 음색
        FDB    music_voice_04           ; AE58
        FCB    $0A,$11,$11,$0B,$40,$05,$D1,$D3,$D5,$D6 ; AE5A  음량 17 게이트 64 o4 C4:4 D4:4 E4:4 F4:4
        FCB    $D5,$D3,$D1,$D5,$D6,$D8,$D6,$D5 ; AE64  E4:4 D4:4 C4:4 E4:4 F4:4 G4:4 F4:4 E4:4
        FCB    $0E                      ; AE6C  음색
        FDB    music_voice_2B           ; AE6D
        FCB    $0A,$15,$15,$0B,$40,$04,$D8,$D8,$D3,$E3 ; AE6F  음량 21 게이트 64 o3 G3:4 G3:4 D3:4 D3:8
        FCB    $0B,$00,$D3,$0B,$60,$53,$0E ; AE79  게이트 0 D3:4 게이트 96 D3:24 음색
        FDB    music_voice_04           ; AE80
        FCB    $0A,$11,$11,$0B,$40,$04,$DA,$DA,$D0,$DC ; AE82  음량 17 게이트 64 o3 A3:4 A3:4 r:4 B3:4
        FCB    $DC,$D0,$D0,$D8,$D8,$DC,$DC,$DA ; AE8C  B3:4 r:4 r:4 G3:4 G3:4 B3:4 B3:4 A3:4
        FCB    $D1,$D5,$D6,$D8,$DA,$D6,$D5,$D0 ; AE94  C3:4 E3:4 F3:4 G3:4 A3:4 F3:4 E3:4 r:4
        FCB    $D0,$D6,$D8,$DA,$06,$D3,$D2,$D1 ; AE9C  r:4 F3:4 G3:4 A3:4 o5 D5:4 C#5:4 C5:4
        FCB    $05,$DC,$D0,$D0,$0E      ; AEA4  o4 B4:4 r:4 r:4 음색
        FDB    music_voice_2B           ; AEA9
        FCB    $0A,$15,$15,$0B,$40,$05,$E5,$D5,$40,$03 ; AEAB  음량 21 게이트 64 o4 E4:8 E4:4 r:12 o2
        FCB    $50,$40,$DC,$04,$D1,$D3  ; AEB5  r:24 r:12 B2:4 o3 C3:4 D3:4
        FCB    $0D,$00,$00              ; AEBB  무한 반복, 시작점:
        FDB    music_43_ch6_l1          ; AEBE

* 곡 $43, 채널 7: 도입부 1.4초, 그 뒤 30960틱(62.0초) 무한 반복
music_43_ch7
        FCB    $09,$0F,$0E              ; AEC0  템포 15 음색
        FDB    music_voice_2B           ; AEC3
        FCB    $0A,$13,$13,$0B,$40,$04,$50,$40,$D5,$D6 ; AEC5  음량 19 게이트 64 o3 r:24 r:12 E3:4 F3:4
        FCB    $D8                      ; AECF  G3:4
music_43_ch7_l1
        FCB    $0E                      ; AED0  음색
        FDB    music_voice_2B           ; AED1
        FCB    $0A,$13,$13,$0B,$40      ; AED3  음량 19 게이트 64
music_43_ch7_l2
        FCB    $04,$AA,$DA,$DC,$DD,$05,$E5,$0B,$00 ; AED8  o3 A3:36 A3:4 B3:4 C4:4 o4 E4:8 게이트 0
        FCB    $D3,$0B,$60,$53,$D3,$D1,$04,$DC,$ED ; AEE1  D4:4 게이트 96 D4:24 D4:4 C4:4 o3 B3:4 C4:8
        FCB    $0B,$00,$DC,$0B,$60,$AC,$ED,$0B,$00,$DC ; AEEA  게이트 0 B3:4 게이트 96 B3:36 C4:8 게이트 0 B3:4
        FCB    $0B,$60,$4C,$E8,$0B,$00,$D5,$0B,$60,$45 ; AEF4  게이트 96 B3:12 G3:8 게이트 0 E3:4 게이트 96 E3:12
        FCB    $0D,$00,$02              ; AEFE  총 2회 연주, 시작점:
        FDB    music_43_ch7_l2          ; AF01
        FCB    $0E                      ; AF03  음색
        FDB    music_voice_2A           ; AF04
        FCB    $0A,$0F,$0F,$0B,$20,$04,$0A,$0D,$0D ; AF06  음량 15 게이트 32 o3 음량 13
music_43_ch7_l3
        FCB    $4A,$48,$4B,$45,$0D,$00,$04 ; AF0F  A3:12 G3:12 A#3:12 E3:12 총 4회 연주, 시작점:
        FDB    music_43_ch7_l3          ; AF16
music_43_ch7_l4
        FCB    $04,$45,$43,$46,$03,$4C  ; AF18  o3 E3:12 D3:12 F3:12 o2 B2:12
        FCB    $0D,$00,$03              ; AF1E  총 3회 연주, 시작점:
        FDB    music_43_ch7_l4          ; AF21
        FCB    $04,$45,$43,$46,$48,$0A,$0E,$0E,$05,$6A ; AF23  o3 E3:12 D3:12 F3:12 G3:12 음량 14 o4 A4:48
        FCB    $68,$0E                  ; AF2D  G4:48 음색
        FDB    music_voice_2B           ; AF2F
        FCB    $0A,$11,$11,$0B,$40      ; AF31  음량 17 게이트 64
music_43_ch7_l5
        FCB    $04,$AA,$DA,$DC,$DD,$05,$E5,$0B,$00 ; AF36  o3 A3:36 A3:4 B3:4 C4:4 o4 E4:8 게이트 0
        FCB    $D3,$0B,$60,$53,$D3,$D1,$04,$DC,$ED ; AF3F  D4:4 게이트 96 D4:24 D4:4 C4:4 o3 B3:4 C4:8
        FCB    $0B,$00,$DC,$0B,$60,$AC,$ED,$0B,$00,$DC ; AF48  게이트 0 B3:4 게이트 96 B3:36 C4:8 게이트 0 B3:4
        FCB    $0B,$60,$4C,$E8,$0B,$00,$D5,$0B,$60,$45 ; AF52  게이트 96 B3:12 G3:8 게이트 0 E3:4 게이트 96 E3:12
        FCB    $0D,$00,$02              ; AF5C  총 2회 연주, 시작점:
        FDB    music_43_ch7_l5          ; AF5F
        FCB    $0E                      ; AF61  음색
        FDB    music_voice_2B           ; AF62
        FCB    $0A,$11,$11,$0B,$40,$04,$A6,$D6,$D8,$DA ; AF64  음량 17 게이트 64 o3 F3:36 F3:4 G3:4 A3:4
        FCB    $EC,$0B,$00,$DA,$0B,$60,$4A,$DA,$DC,$DD ; AF6E  B3:8 게이트 0 A3:4 게이트 96 A3:12 A3:4 B3:4 C4:4
        FCB    $DD,$DC,$DA,$A6,$D6,$D8,$DA,$05 ; AF78  C4:4 B3:4 A3:4 F3:36 F3:4 G3:4 A3:4 o4
        FCB    $D1,$D3,$D5,$D5,$D3,$D1,$D3,$D1 ; AF80  C4:4 D4:4 E4:4 E4:4 D4:4 C4:4 D4:4 C4:4
        FCB    $04,$DC,$DD,$DC,$DA,$A6,$D6,$D8 ; AF88  o3 B3:4 C4:4 B3:4 A3:4 F3:36 F3:4 G3:4
        FCB    $DA,$EC,$0B,$00,$DA,$0B,$60,$4A,$05,$D1 ; AF90  A3:4 B3:8 게이트 0 A3:4 게이트 96 A3:12 o4 C4:4
        FCB    $D3,$D5,$D8,$D6,$D5,$0B,$00,$43,$0B,$60 ; AF9A  D4:4 E4:4 G4:4 F4:4 E4:4 게이트 0 D4:12 게이트 96
        FCB    $D3,$D3,$D1,$0B,$00,$43,$0B,$60,$D3,$D1 ; AFA4  D4:4 D4:4 C4:4 게이트 0 D4:12 게이트 96 D4:4 C4:4
        FCB    $D3,$D5,$D6,$D8,$D8,$DA,$DC,$0B,$18 ; AFAE  D4:4 E4:4 F4:4 G4:4 G4:4 A4:4 B4:4 게이트 24
        FCB    $4D,$4C,$0B,$40,$0E      ; AFB7  C5:12 B4:12 게이트 64 음색
        FDB    music_voice_2B           ; AFBC
        FCB    $0A,$11,$11,$0B,$40,$04,$DD,$DC,$D8,$E8 ; AFBE  음량 17 게이트 64 o3 C4:4 B3:4 G3:4 G3:8
        FCB    $0B,$00,$D6,$0B,$60,$56,$05,$D3,$D3,$D0 ; AFC8  게이트 0 F3:4 게이트 96 F3:24 o4 D4:4 D4:4 r:4
        FCB    $D5,$D5,$D0,$D0,$D1,$D1,$D5,$D5 ; AFD2  E4:4 E4:4 r:4 r:4 C4:4 C4:4 E4:4 E4:4
        FCB    $D3,$04,$D6,$D6,$D0,$EA,$0B,$00,$D8 ; AFDA  D4:4 o3 F3:4 F3:4 r:4 A3:8 게이트 0 G3:4
        FCB    $0B,$60,$58,$05,$DA,$DC,$06,$D1,$D3 ; AFE3  게이트 96 G3:24 o4 A4:4 B4:4 o5 C5:4 D5:4
        FCB    $D1,$05,$DC,$DA,$06,$D2,$D3,$D5 ; AFEC  C5:4 o4 B4:4 A4:4 o5 C#5:4 D5:4 E5:4
        FCB    $D3,$D2,$04,$DD,$DC,$D8,$E8,$0B,$00 ; AFF4  D5:4 C#5:4 o3 C4:4 B3:4 G3:4 G3:8 게이트 0
        FCB    $D6,$0B,$60,$56,$05,$D3,$D3,$D0,$D5 ; AFFD  F3:4 게이트 96 F3:24 o4 D4:4 D4:4 r:4 E4:4
        FCB    $D5,$D0,$D0,$D1,$D1,$D5,$D5,$D3 ; B006  E4:4 r:4 r:4 C4:4 C4:4 E4:4 E4:4 D4:4
        FCB    $04,$DA,$05,$D1,$D3,$D5,$D4,$D3 ; B00E  o3 A3:4 o4 C4:4 D4:4 E4:4 D#4:4 D4:4
        FCB    $D1,$D0,$D0,$D3,$D5,$D6,$DC,$DB ; B016  C4:4 r:4 r:4 D4:4 E4:4 F4:4 B4:4 A#4:4
        FCB    $DA,$D8,$D0,$D0,$EC,$DC,$40,$04 ; B01E  A4:4 G4:4 r:4 r:4 B4:8 B4:4 r:12 o3
        FCB    $50,$40,$D5,$D6,$D8,$0D,$00,$00 ; B026  r:24 r:12 E3:4 F3:4 G3:4 무한 반복, 시작점:
        FDB    music_43_ch7_l1          ; B02E

* 곡 $44, 채널 3: 도입부 13.1초, 그 뒤 22848틱(45.8초) 무한 반복
music_44_ch3
        FCB    $09,$11,$08,$01          ; B030  템포 17 드럼
music_44_ch3_l1
        FCB    $39,$39,$40,$50,$0D,$00,$03 ; B034  d9:6 d9:6 r:12 r:24 총 3회 연주, 시작점:
        FDB    music_44_ch3_l1          ; B03B
        FCB    $39,$39,$50,$2D,$2D,$3D  ; B03D  d9:6 d9:6 r:24 d13:3 d13:3 d13:6
music_44_ch3_l2
        FCB    $39,$39,$3D,$39,$39,$39,$3D,$39 ; B043  d9:6 d9:6 d13:6 d9:6 d9:6 d9:6 d13:6 d9:6
        FCB    $0D,$00,$03              ; B04B  총 3회 연주, 시작점:
        FDB    music_44_ch3_l2          ; B04E
        FCB    $39,$39,$3D,$39,$39,$39,$3D,$2D ; B050  d9:6 d9:6 d13:6 d9:6 d9:6 d9:6 d13:6 d13:3
        FCB    $2D                      ; B058  d13:3
music_44_ch3_l3
        FCB    $2D,$2D,$20,$8D,$39,$39,$39,$4D ; B059  d13:3 d13:3 r:3 d13:9 d9:6 d9:6 d9:6 d13:12
        FCB    $0D,$00,$03              ; B061  총 3회 연주, 시작점:
        FDB    music_44_ch3_l3          ; B064
        FCB    $2D,$2D,$20,$8D,$39,$2D,$2D,$30 ; B066  d13:3 d13:3 r:3 d13:9 d9:6 d13:3 d13:3 r:6
        FCB    $2D,$2D,$30              ; B06E  d13:3 d13:3 r:6
music_44_ch3_l4
        FCB    $49,$4D,$39,$39,$4D,$0D,$00,$03 ; B071  d9:12 d13:12 d9:6 d9:6 d13:12 총 3회 연주, 시작점:
        FDB    music_44_ch3_l4          ; B079
        FCB    $49,$4D,$39,$39,$3D,$2D,$2D ; B07B  d9:12 d13:12 d9:6 d9:6 d13:6 d13:3 d13:3
music_44_ch3_l5
        FCB    $39,$39,$3D,$39,$39,$39,$3D,$39 ; B082  d9:6 d9:6 d13:6 d9:6 d9:6 d9:6 d13:6 d9:6
        FCB    $0D,$00,$03              ; B08A  총 3회 연주, 시작점:
        FDB    music_44_ch3_l5          ; B08D
        FCB    $39,$39,$3D,$39,$2D,$2D,$3D,$3D ; B08F  d9:6 d9:6 d13:6 d9:6 d13:3 d13:3 d13:6 d13:6
        FCB    $2D,$2D,$39,$39,$4D,$39,$39,$4D ; B097  d13:3 d13:3 d9:6 d9:6 d13:12 d9:6 d9:6 d13:12
        FCB    $49,$4D,$39,$39,$4D,$39,$39,$4D ; B09F  d9:12 d13:12 d9:6 d9:6 d13:12 d9:6 d9:6 d13:12
        FCB    $39,$39,$4D,$49,$4D,$39,$39,$2D ; B0A7  d9:6 d9:6 d13:12 d9:12 d13:12 d9:6 d9:6 d13:3
        FCB    $2D,$2D,$2D,$39,$39,$3D,$39,$39 ; B0AF  d13:3 d13:3 d13:3 d9:6 d9:6 d13:6 d9:6 d9:6
        FCB    $39,$3D,$39,$39,$39,$3D,$39,$39 ; B0B7  d9:6 d13:6 d9:6 d9:6 d9:6 d13:6 d9:6 d9:6
        FCB    $39,$3D,$3D,$39,$39,$3D,$39,$39 ; B0BF  d9:6 d13:6 d13:6 d9:6 d9:6 d13:6 d9:6 d9:6
        FCB    $39,$3D,$39,$39,$39,$3D,$39,$2D ; B0C7  d9:6 d13:6 d9:6 d9:6 d9:6 d13:6 d9:6 d13:3
        FCB    $2D,$3D,$2D,$2D,$2D,$2D  ; B0CF  d13:3 d13:6 d13:3 d13:3 d13:3 d13:3
music_44_ch3_l6
        FCB    $49,$4D,$39,$39,$4D,$0D,$00,$03 ; B0D5  d9:12 d13:12 d9:6 d9:6 d13:12 총 3회 연주, 시작점:
        FDB    music_44_ch3_l6          ; B0DD
        FCB    $49,$4D,$39,$39,$3D,$2D,$2D ; B0DF  d9:12 d13:12 d9:6 d9:6 d13:6 d13:3 d13:3
music_44_ch3_l7
        FCB    $39,$39,$3D,$39,$39,$39,$3D,$39 ; B0E6  d9:6 d9:6 d13:6 d9:6 d9:6 d9:6 d13:6 d9:6
        FCB    $0D,$00,$03              ; B0EE  총 3회 연주, 시작점:
        FDB    music_44_ch3_l7          ; B0F1
        FCB    $39,$39,$3D,$39,$2D,$2D,$3D,$3D ; B0F3  d9:6 d9:6 d13:6 d9:6 d13:3 d13:3 d13:6 d13:6
        FCB    $2D,$2D,$0D,$00,$00      ; B0FB  d13:3 d13:3 무한 반복, 시작점:
        FDB    music_44_ch3_l3          ; B100

* 곡 $44, 채널 4: 도입부 13.1초, 그 뒤 22848틱(45.8초) 무한 반복
music_44_ch4
        FCB    $09,$11                  ; B102  템포 17
music_44_ch4_l1
        FCB    $0E                      ; B104  음색
        FDB    music_voice_39           ; B105
        FCB    $0A,$0A,$0A,$0B,$60,$03,$2A,$20,$2A,$20 ; B107  음량 10 게이트 96 o2 A2:3 r:3 A2:3 r:3
        FCB    $40,$50,$0D,$00,$04      ; B111  r:12 r:24 총 4회 연주, 시작점:
        FDB    music_44_ch4_l1          ; B116
music_44_ch4_l2
        FCB    $2C,$20,$2C,$20,$2C,$20,$2C,$20 ; B118  B2:3 r:3 B2:3 r:3 B2:3 r:3 B2:3 r:3
        FCB    $2C,$20,$2C,$20,$2C,$20,$2C,$20 ; B120  B2:3 r:3 B2:3 r:3 B2:3 r:3 B2:3 r:3
        FCB    $0D,$00,$04              ; B128  총 4회 연주, 시작점:
        FDB    music_44_ch4_l2          ; B12B
music_44_ch4_l3
        FCB    $0E                      ; B12D  음색
        FDB    music_voice_39           ; B12E
        FCB    $0A,$0A,$0A,$0B,$60,$03,$26,$26,$20 ; B130  음량 10 게이트 96 o2 F2:3 F2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B139  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4E           ; B140
        FCB    $0A,$05,$05,$0B,$40,$05,$33,$33,$45 ; B142  음량 5 게이트 64 o4 D4:6 D4:6 E4:12
        FCB    $0E                      ; B14B  음색
        FDB    music_voice_39           ; B14C
        FCB    $0A,$0A,$0A,$0B,$60,$03,$23,$23,$20 ; B14E  음량 10 게이트 96 o2 D2:3 D2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B157  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4D           ; B15E
        FCB    $0A,$05,$05,$0B,$40,$05,$36,$36,$48 ; B160  음량 5 게이트 64 o4 F4:6 F4:6 G4:12
        FCB    $0E                      ; B169  음색
        FDB    music_voice_39           ; B16A
        FCB    $0A,$0A,$0A,$0B,$60,$03,$26,$26,$20 ; B16C  음량 10 게이트 96 o2 F2:3 F2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B175  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4E           ; B17C
        FCB    $0A,$05,$05,$0B,$40,$05,$3A,$3A,$4C ; B17E  음량 5 게이트 64 o4 A4:6 A4:6 B4:12
        FCB    $0E                      ; B187  음색
        FDB    music_voice_39           ; B188
        FCB    $0A,$0A,$0A,$0B,$60,$03,$23,$23,$20 ; B18A  음량 10 게이트 96 o2 D2:3 D2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B193  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4D           ; B19A
        FCB    $0A,$05,$05,$0B,$40,$06,$23,$83 ; B19C  음량 5 게이트 64 o5 D5:3 D5:9
        FCB    $0E                      ; B1A4  음색
        FDB    music_voice_4E           ; B1A5
        FCB    $0A,$05,$05,$0B,$40,$06,$25,$85 ; B1A7  음량 5 게이트 64 o5 E5:3 E5:9
        FCB    $0E                      ; B1AF  음색
        FDB    music_voice_39           ; B1B0
        FCB    $0A,$0A,$0A,$0B,$60,$03  ; B1B2  음량 10 게이트 96 o2
music_44_ch4_l4
        FCB    $4A,$4A,$4A,$4A,$0D,$00,$04 ; B1B8  A2:12 A2:12 A2:12 A2:12 총 4회 연주, 시작점:
        FDB    music_44_ch4_l4          ; B1BF
music_44_ch4_l5
        FCB    $3C,$2C,$20,$3C,$2C,$20,$3C,$2C ; B1C1  B2:6 B2:3 r:3 B2:6 B2:3 r:3 B2:6 B2:3
        FCB    $20,$3C,$2C,$20,$0D,$00,$04 ; B1C9  r:3 B2:6 B2:3 r:3 총 4회 연주, 시작점:
        FDB    music_44_ch4_l5          ; B1D0
        FCB    $0E                      ; B1D2  음색
        FDB    music_voice_39           ; B1D3
        FCB    $0A,$08,$08,$0B,$60,$03  ; B1D5  음량 8 게이트 96 o2
music_44_ch4_l6
        FCB    $41,$4A,$04,$42,$03,$4A  ; B1DB  C2:12 A2:12 o3 C#3:12 o2 A2:12
        FCB    $0D,$00,$04              ; B1E1  총 4회 연주, 시작점:
        FDB    music_44_ch4_l6          ; B1E4
music_44_ch4_l7
        FCB    $31,$31,$3A,$3A,$04,$32,$32,$03 ; B1E6  C2:6 C2:6 A2:6 A2:6 o3 C#3:6 C#3:6 o2
        FCB    $3A,$3A,$0D,$00,$04      ; B1EE  A2:6 A2:6 총 4회 연주, 시작점:
        FDB    music_44_ch4_l7          ; B1F3
music_44_ch4_l8
        FCB    $4A,$4A,$4A,$4A,$0D,$00,$04 ; B1F5  A2:12 A2:12 A2:12 A2:12 총 4회 연주, 시작점:
        FDB    music_44_ch4_l8          ; B1FC
music_44_ch4_l9
        FCB    $3C,$2C,$20,$3C,$2C,$20,$3C,$2C ; B1FE  B2:6 B2:3 r:3 B2:6 B2:3 r:3 B2:6 B2:3
        FCB    $20,$3C,$2C,$20,$0D,$00,$04 ; B206  r:3 B2:6 B2:3 r:3 총 4회 연주, 시작점:
        FDB    music_44_ch4_l9          ; B20D
        FCB    $0D,$00,$00              ; B20F  무한 반복, 시작점:
        FDB    music_44_ch4_l3          ; B212

* 곡 $44, 채널 7: 도입부 13.1초, 그 뒤 22848틱(45.8초) 무한 반복
music_44_ch7
        FCB    $09,$11                  ; B214  템포 17
music_44_ch7_l1
        FCB    $0E                      ; B216  음색
        FDB    music_voice_39           ; B217
        FCB    $0A,$0C,$0C,$0B,$60,$03,$2A,$20,$2A,$20 ; B219  음량 12 게이트 96 o2 A2:3 r:3 A2:3 r:3
        FCB    $40,$50,$0D,$00,$04      ; B223  r:12 r:24 총 4회 연주, 시작점:
        FDB    music_44_ch7_l1          ; B228
music_44_ch7_l2
        FCB    $2C,$20,$2C,$20,$2C,$20,$2C,$20 ; B22A  B2:3 r:3 B2:3 r:3 B2:3 r:3 B2:3 r:3
        FCB    $2C,$20,$2C,$20,$2C,$20,$2C,$20 ; B232  B2:3 r:3 B2:3 r:3 B2:3 r:3 B2:3 r:3
        FCB    $0D,$00,$04              ; B23A  총 4회 연주, 시작점:
        FDB    music_44_ch7_l2          ; B23D
music_44_ch7_l3
        FCB    $0E                      ; B23F  음색
        FDB    music_voice_39           ; B240
        FCB    $0A,$0C,$0C,$0B,$60,$03,$26,$26,$20 ; B242  음량 12 게이트 96 o2 F2:3 F2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B24B  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4E           ; B252
        FCB    $0A,$05,$05,$0B,$40,$04,$3A,$3A,$4C ; B254  음량 5 게이트 64 o3 A3:6 A3:6 B3:12
        FCB    $0E                      ; B25D  음색
        FDB    music_voice_39           ; B25E
        FCB    $0A,$0C,$0C,$0B,$60,$03,$23,$23,$20 ; B260  음량 12 게이트 96 o2 D2:3 D2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B269  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4D           ; B270
        FCB    $0A,$05,$05,$0B,$40,$05,$31,$31,$43 ; B272  음량 5 게이트 64 o4 C4:6 C4:6 D4:12
        FCB    $0E                      ; B27B  음색
        FDB    music_voice_39           ; B27C
        FCB    $0A,$0C,$0C,$0B,$60,$03,$26,$26,$20 ; B27E  음량 12 게이트 96 o2 F2:3 F2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B287  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4E           ; B28E
        FCB    $0A,$05,$05,$0B,$40,$05,$35,$35,$46 ; B290  음량 5 게이트 64 o4 E4:6 E4:6 F4:12
        FCB    $0E                      ; B299  음색
        FDB    music_voice_39           ; B29A
        FCB    $0A,$0C,$0C,$0B,$60,$03,$23,$23,$20 ; B29C  음량 12 게이트 96 o2 D2:3 D2:3 r:3
        FCB    $0B,$00,$45,$0B,$60,$25,$0E ; B2A5  게이트 0 E2:12 게이트 96 E2:3 음색
        FDB    music_voice_4D           ; B2AC
        FCB    $0A,$05,$05,$0B,$40,$05,$2A,$8A,$2C,$8C ; B2AE  음량 5 게이트 64 o4 A4:3 A4:9 B4:3 B4:9
        FCB    $0E                      ; B2B8  음색
        FDB    music_voice_39           ; B2B9
        FCB    $0A,$0C,$0C,$0B,$60,$03  ; B2BB  음량 12 게이트 96 o2
music_44_ch7_l4
        FCB    $4A,$4A,$4A,$4A,$0D,$00,$04 ; B2C1  A2:12 A2:12 A2:12 A2:12 총 4회 연주, 시작점:
        FDB    music_44_ch7_l4          ; B2C8
music_44_ch7_l5
        FCB    $3C,$2C,$20,$3C,$2C,$20,$3C,$2C ; B2CA  B2:6 B2:3 r:3 B2:6 B2:3 r:3 B2:6 B2:3
        FCB    $20,$3C,$2C,$20,$0D,$00,$04 ; B2D2  r:3 B2:6 B2:3 r:3 총 4회 연주, 시작점:
        FDB    music_44_ch7_l5          ; B2D9
music_44_ch7_l6
        FCB    $0E                      ; B2DB  음색
        FDB    music_voice_4F           ; B2DC
        FCB    $0A,$0A,$0A,$0B,$30,$06,$30,$4A,$49,$4A ; B2DE  음량 10 게이트 48 o5 r:6 A5:12 G#5:12 A5:12
        FCB    $3B,$0D,$00,$08          ; B2E8  A#5:6 총 8회 연주, 시작점:
        FDB    music_44_ch7_l6          ; B2EC
        FCB    $0E                      ; B2EE  음색
        FDB    music_voice_39           ; B2EF
        FCB    $0A,$0C,$0C,$0B,$60,$03  ; B2F1  음량 12 게이트 96 o2
music_44_ch7_l7
        FCB    $4A,$4A,$4A,$4A,$0D,$00,$04 ; B2F7  A2:12 A2:12 A2:12 A2:12 총 4회 연주, 시작점:
        FDB    music_44_ch7_l7          ; B2FE
music_44_ch7_l8
        FCB    $3C,$2C,$20,$3C,$2C,$20,$3C,$2C ; B300  B2:6 B2:3 r:3 B2:6 B2:3 r:3 B2:6 B2:3
        FCB    $20,$3C,$2C,$20,$0D,$00,$04 ; B308  r:3 B2:6 B2:3 r:3 총 4회 연주, 시작점:
        FDB    music_44_ch7_l8          ; B30F
        FCB    $0D,$00,$00              ; B311  무한 반복, 시작점:
        FDB    music_44_ch7_l3          ; B314

* 곡 $44, 채널 5: 22848틱(45.8초) 무한 반복
music_44_ch5
        FCB    $09,$11,$0E              ; B316  템포 17 음색
        FDB    music_voice_0D           ; B319
        FCB    $0A,$0F,$0F,$0B,$40      ; B31B  음량 15 게이트 64
music_44_ch5_l1
        FCB    $05,$25,$20,$25,$20,$38,$35,$8B ; B320  o4 E4:3 r:3 E4:3 r:3 G4:6 E4:6 A#4:9
        FCB    $8A,$38,$0D,$00,$03      ; B328  A4:9 G4:6 총 3회 연주, 시작점:
        FDB    music_44_ch5_l1          ; B32D
        FCB    $05,$25,$20,$25,$20,$38,$35,$8A ; B32F  o4 E4:3 r:3 E4:3 r:3 G4:6 E4:6 A4:9
        FCB    $8B,$3C                  ; B337  A#4:9 B4:6
music_44_ch5_l2
        FCB    $05,$26,$20,$26,$20,$3A,$36,$8D ; B339  o4 F4:3 r:3 F4:3 r:3 A4:6 F4:6 C5:9
        FCB    $8C,$3A,$0D,$00,$03      ; B341  B4:9 A4:6 총 3회 연주, 시작점:
        FDB    music_44_ch5_l2          ; B346
        FCB    $05,$26,$20,$26,$20,$3A,$36,$8C ; B348  o4 F4:3 r:3 F4:3 r:3 A4:6 F4:6 B4:9
        FCB    $8D,$06,$32,$0E          ; B350  C5:9 o5 C#5:6 음색
        FDB    music_voice_2F           ; B354
        FCB    $0A,$0F,$0F,$0B,$40,$05  ; B356  음량 15 게이트 64 o4
music_44_ch5_l3
        FCB    $2D,$2D,$20,$0B,$00,$2C,$0B,$40,$AC,$2A ; B35C  C5:3 C5:3 r:3 게이트 0 B4:3 게이트 64 B4:36 A4:3
        FCB    $2A,$20,$0B,$00,$2C,$0B,$40,$AC ; B366  A4:3 r:3 게이트 0 B4:3 게이트 64 B4:36
        FCB    $0D,$00,$02              ; B36E  총 2회 연주, 시작점:
        FDB    music_44_ch5_l3          ; B371
        FCB    $0E                      ; B373  음색
        FDB    music_voice_18           ; B374
        FCB    $0A,$16,$16,$0B,$40      ; B376  음량 22 게이트 64
music_44_ch5_l4
        FCB    $05,$25,$20,$25,$20,$38,$35,$8B ; B37B  o4 E4:3 r:3 E4:3 r:3 G4:6 E4:6 A#4:9
        FCB    $8A,$38,$0D,$00,$03      ; B383  A4:9 G4:6 총 3회 연주, 시작점:
        FDB    music_44_ch5_l4          ; B388
        FCB    $05,$25,$20,$25,$20,$38,$35,$8A ; B38A  o4 E4:3 r:3 E4:3 r:3 G4:6 E4:6 A4:9
        FCB    $8B,$3C                  ; B392  A#4:9 B4:6
music_44_ch5_l5
        FCB    $05,$26,$20,$26,$20,$3A,$36,$8D ; B394  o4 F4:3 r:3 F4:3 r:3 A4:6 F4:6 C5:9
        FCB    $8C,$3A,$0D,$00,$03      ; B39C  B4:9 A4:6 총 3회 연주, 시작점:
        FDB    music_44_ch5_l5          ; B3A1
        FCB    $05,$26,$20,$26,$20,$3A,$36,$8C ; B3A3  o4 F4:3 r:3 F4:3 r:3 A4:6 F4:6 B4:9
        FCB    $8D,$06,$32,$0E          ; B3AB  C5:9 o5 C#5:6 음색
        FDB    music_voice_2A           ; B3AF
        FCB    $0A,$14,$14,$0B,$40,$05  ; B3B1  음량 20 게이트 64 o4
music_44_ch5_l6
        FCB    $48,$45,$49,$45,$0D,$00,$04 ; B3B7  G4:12 E4:12 G#4:12 E4:12 총 4회 연주, 시작점:
        FDB    music_44_ch5_l6          ; B3BE
music_44_ch5_l7
        FCB    $38,$38,$35,$35,$39,$39,$35,$35 ; B3C0  G4:6 G4:6 E4:6 E4:6 G#4:6 G#4:6 E4:6 E4:6
        FCB    $0D,$00,$04              ; B3C8  총 4회 연주, 시작점:
        FDB    music_44_ch5_l7          ; B3CB
        FCB    $0D,$00,$00              ; B3CD  무한 반복, 시작점:
        FDB    music_44_ch5             ; B3D0

* 곡 $44, 채널 6: 22848틱(45.8초) 무한 반복
music_44_ch6
        FCB    $09,$11,$0E              ; B3D2  템포 17 음색
        FDB    music_voice_0D           ; B3D5
        FCB    $0A,$0F,$0F,$0B,$40      ; B3D7  음량 15 게이트 64
music_44_ch6_l1
        FCB    $05,$2A,$20,$2A,$20,$3D,$3A,$06 ; B3DC  o4 A4:3 r:3 A4:3 r:3 C5:6 A4:6 o5
        FCB    $84,$83,$31,$0D,$00,$03  ; B3E4  D#5:9 D5:9 C5:6 총 3회 연주, 시작점:
        FDB    music_44_ch6_l1          ; B3EA
        FCB    $05,$2A,$20,$2A,$20,$3D,$3A,$06 ; B3EC  o4 A4:3 r:3 A4:3 r:3 C5:6 A4:6 o5
        FCB    $83,$84,$35              ; B3F4  D5:9 D#5:9 E5:6
music_44_ch6_l2
        FCB    $05,$2C,$20,$2C,$20,$06,$33,$05 ; B3F7  o4 B4:3 r:3 B4:3 r:3 o5 D5:6 o4
        FCB    $3C,$06,$86,$85,$33,$0D,$00,$03 ; B3FF  B4:6 o5 F5:9 E5:9 D5:6 총 3회 연주, 시작점:
        FDB    music_44_ch6_l2          ; B407
        FCB    $05,$2C,$20,$2C,$20,$06,$33,$05 ; B409  o4 B4:3 r:3 B4:3 r:3 o5 D5:6 o4
        FCB    $3C,$06,$85,$86,$37,$0E  ; B411  B4:6 o5 E5:9 F5:9 F#5:6 음색
        FDB    music_voice_2F           ; B417
        FCB    $0A,$0F,$0F,$0B,$40,$06  ; B419  음량 15 게이트 64 o5
music_44_ch6_l3
        FCB    $26,$26,$20,$0B,$00,$25,$0B,$40,$A5,$23 ; B41F  F5:3 F5:3 r:3 게이트 0 E5:3 게이트 64 E5:36 D5:3
        FCB    $23,$20,$0B,$00,$25,$0B,$40,$A5 ; B429  D5:3 r:3 게이트 0 E5:3 게이트 64 E5:36
        FCB    $0D,$00,$02              ; B431  총 2회 연주, 시작점:
        FDB    music_44_ch6_l3          ; B434
        FCB    $0E                      ; B436  음색
        FDB    music_voice_18           ; B437
        FCB    $0A,$16,$16,$0B,$40      ; B439  음량 22 게이트 64
music_44_ch6_l4
        FCB    $05,$2A,$20,$2A,$20,$3D,$3A,$06 ; B43E  o4 A4:3 r:3 A4:3 r:3 C5:6 A4:6 o5
        FCB    $84,$83,$31,$0D,$00,$03  ; B446  D#5:9 D5:9 C5:6 총 3회 연주, 시작점:
        FDB    music_44_ch6_l4          ; B44C
        FCB    $05,$2A,$20,$2A,$20,$3D,$3A,$06 ; B44E  o4 A4:3 r:3 A4:3 r:3 C5:6 A4:6 o5
        FCB    $83,$84,$35              ; B456  D5:9 D#5:9 E5:6
music_44_ch6_l5
        FCB    $05,$2C,$20,$2C,$20,$06,$33,$05 ; B459  o4 B4:3 r:3 B4:3 r:3 o5 D5:6 o4
        FCB    $3C,$06,$86,$85,$33,$0D,$00,$03 ; B461  B4:6 o5 F5:9 E5:9 D5:6 총 3회 연주, 시작점:
        FDB    music_44_ch6_l5          ; B469
        FCB    $05,$2C,$20,$2C,$20,$06,$33,$05 ; B46B  o4 B4:3 r:3 B4:3 r:3 o5 D5:6 o4
        FCB    $3C,$06,$85,$86,$37,$0E  ; B473  B4:6 o5 E5:9 F5:9 F#5:6 음색
        FDB    music_voice_2A           ; B479
        FCB    $0A,$14,$14,$0B,$40,$05  ; B47B  음량 20 게이트 64 o4
music_44_ch6_l6
        FCB    $4D,$4A,$06,$42,$05,$4A  ; B481  C5:12 A4:12 o5 C#5:12 o4 A4:12
        FCB    $0D,$00,$04              ; B487  총 4회 연주, 시작점:
        FDB    music_44_ch6_l6          ; B48A
music_44_ch6_l7
        FCB    $3D,$3D,$3A,$3A,$06,$32,$32,$05 ; B48C  C5:6 C5:6 A4:6 A4:6 o5 C#5:6 C#5:6 o4
        FCB    $3A,$3A,$0D,$00,$04      ; B494  A4:6 A4:6 총 4회 연주, 시작점:
        FDB    music_44_ch6_l7          ; B499
        FCB    $0D,$00,$00              ; B49B  무한 반복, 시작점:
        FDB    music_44_ch6             ; B49E
