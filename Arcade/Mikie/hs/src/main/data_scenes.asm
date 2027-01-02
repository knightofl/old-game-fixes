* data_scenes.asm - $F10B 부터

* ---- thrown_stops_r1: 방 1에서 던진 물건이 부딪혀 멈추는 자리 (X, Y) 세 곳. thrown_fly($B9BE)가 읽는다
thrown_stops_r1
        FCB    $66,$52                  ; F10B          구간 0의 아랫길
        FCB    $77,$12                  ; F10D          구간 5의 윗길
        FCB    $33,$12                  ; F10F          구간 5의 윗길

* ---- thrown_stops_r3: 방 3의 같은 표 ($B9E6)
thrown_stops_r3
        FCB    $98,$9A                  ; F111          구간 0의 아랫길
        FCB    $8B,$5A                  ; F113          구간 5의 윗길
        FCB    $CC,$5A                  ; F115          구간 5의 윗길

* ---- quarter_sine: 4분의 1바퀴를 넷으로 나눈 (sin, cos) x $80. set_circle_velocity가 읽는다
quarter_sine
        FCB    $00,$80                  ; F117          0도
        FCB    $31,$76                  ; F119          22.5도
        FCB    $5B,$5B                  ; F11B          45도
        FCB    $76,$31                  ; F11D          67.5도

* ---- snd_seq_tbl: 소리 번호 $00-$2C마다 (snd_cmds 안의 시작 위치, 명령 수). snd_dispatch가 읽는다
* $BC85의 LDD B,X에서 A(첫 바이트)는 LEAX A,X의 변위, B(둘째 바이트)는 snd_seq_left가 된다.
* 한 줄에 번호 네 개.
snd_seq_tbl
        FCB    $00,$01,$01,$02,$03,$02,$05,$02 ; F11F          번호 $00-$03
        FCB    $07,$01,$08,$01,$09,$01,$0A,$01 ; F127          번호 $04-$07
        FCB    $0B,$01,$0C,$02,$0E,$02,$10,$02 ; F12F          번호 $08-$0B
        FCB    $12,$01,$13,$01,$14,$01,$15,$02 ; F137          번호 $0C-$0F
        FCB    $17,$01,$18,$01,$19,$01,$1A,$01 ; F13F          번호 $10-$13
        FCB    $1B,$02,$1D,$02,$1F,$02,$21,$02 ; F147          번호 $14-$17
        FCB    $23,$01,$24,$02,$26,$01,$27,$01 ; F14F          번호 $18-$1B
        FCB    $28,$01,$29,$01,$2A,$01,$2B,$01 ; F157          번호 $1C-$1F
        FCB    $2C,$01,$2D,$01,$2E,$01,$2F,$01 ; F15F          번호 $20-$23
        FCB    $30,$02,$32,$01,$33,$01,$34,$01 ; F167          번호 $24-$27
        FCB    $35,$02,$37,$01,$38,$02  ; F16F          번호 $28-$2B
        FCB    $3A,$01                  ; F175          번호 $2C

* ---- snd_cmds: 사운드 CPU로 보내는 명령 바이트를 이어 붙인 목록 (59바이트)
* 00 = 모든 채널 정지. 곡 앞에는 대부분 00이 붙어 있다. 01-0B, 13-1F 효과음, 0D/0F/11 두 채널 효과음,
* 21-29 네 채널 곡, 2A-2F 여섯 채널 배경음악, 3F 2A 곡의 되풀이 끝내기 (사운드 CPU 쪽 분석). 번호가 큰 명령이 우선한다.
snd_cmds
        FCB    $00,$00,$2B,$00,$26,$00,$2D,$0D ; F177
        FCB    $0F,$07,$2C,$1E,$00,$25,$00,$24 ; F17F
        FCB    $00,$21,$09,$05,$17,$00,$22,$08 ; F187
        FCB    $19,$1D,$18,$00,$27,$00,$23,$00 ; F18F
        FCB    $2A,$00,$2E,$03,$00,$2F,$06,$1A ; F197
        FCB    $1F,$0B,$11,$02,$04,$14,$15,$16 ; F19F
        FCB    $00,$29,$3F,$01,$1B,$00,$28,$0A ; F1A7
        FCB    $00,$1C,$13              ; F1AF

* ---- secret_text1-3: 숨은 저작권 문구 세 줄. 화면 위치(2바이트), 글자, $3F. secret_copyright가 읽는다
secret_text1
        FDB    $3CFA                    ; F1B2          화면 위치
        FCC    "THIS@SOFTWARE@IS?"      ; F1B4          글자: 'THIS SOFTWARE IS'
secret_text2
        FDB    $3CD7                    ; F1C5          화면 위치
        FCC    "AN@ORIGINAL@PRODUCT?"   ; F1C7          글자: 'AN ORIGINAL PRODUCT'
secret_text3
        FDB    $3E34                    ; F1DB          화면 위치
        FCC    "OF@KONAMI?"             ; F1DD          글자: 'OF KONAMI'

* ---- cloud1_sprites: 방 6, 7에서 흐르는 물체 1의 두 스프라이트 (X, Y, 타일, 속성)
cloud1_sprites
        FCB    $F8,$C8,$A8,$70          ; F1E7          왼쪽 절반
        FCB    $08,$C8,$A9,$70          ; F1EB          오른쪽 절반

* ---- end_step_tbl: 방 7 연출의 단계별 처리. ending_scene이 end_step으로 고른다
end_step_tbl
        FDB    end_step0                ; F1EF
        FDB    end_step1                ; F1F1
        FDB    end_step2                ; F1F3
        FDB    end_step3                ; F1F5
        FDB    end_step4                ; F1F7
        FDB    end_step5                ; F1F9
        FDB    end_step6                ; F1FB
        FDB    end_step7                ; F1FD

* ---- demo_over_tiles: GAME OVER의 타일 번호 (ASCII - $30). 네 글자씩 두 낱말
demo_over_tiles
        FCB    $17,$11,$1D,$15          ; F1FF          GAME
        FCB    $1F,$26,$15,$22          ; F203          OVER

* ---- stock_bonus_tbl: 방을 나갈 때 남은 던질 물건 수(1-9)별 점수 종류. leave_room이 작업 4의 인자로 쓴다
* 1-4개 200점, 5-6개 1000점, 7개 2000점, 8개 3000점, 9개 5000점 (점수 표 $D1A2에서 확인).
stock_bonus_tbl
        FCB    $01,$01,$01,$01,$05,$05,$09,$0A,$08 ; F207

* ---- entry_seg_r1: 방 1에 들어갈 때 입구 높이(위층, 가운데층, 아래층)별 구간 번호
entry_seg_r1
        FCB    $06,$00,$05              ; F210

* ---- entry_seg_r3: 방 3의 같은 표
entry_seg_r3
        FCB    $00,$05,$06              ; F213

* ---- door_gfx_idx: 문 그림 44개마다 (타일 묶음 번호, 색 묶음 번호). draw_door($C33D)가 읽는다
* 앞의 22개는 열린 문 1-22, 뒤의 22개는 닫힌 문 1-22. 묶음 번호는 $F26E(타일)와 $F292(색) 포인터 표의 색인.
* 한 줄에 문 네 개.
door_gfx_idx
        FCB    $00,$00,$01,$01,$02,$00,$0E,$04 ; F216          열린 문 1-4
        FCB    $02,$00,$02,$00,$04,$03,$02,$00 ; F21E          열린 문 5-8
        FCB    $0E,$04,$05,$00,$02,$00,$0E,$04 ; F226          열린 문 9-12
        FCB    $0F,$05,$03,$01,$0F,$05,$03,$01 ; F22E          열린 문 13-16
        FCB    $0F,$05,$0B,$01,$03,$01,$0F,$05 ; F236          열린 문 17-20
        FCB    $0F,$05,$03,$06,$06,$00,$07,$01 ; F23E          열린 문 21, 22와 닫힌 문 1, 2
        FCB    $08,$00,$10,$00,$08,$00,$08,$00 ; F246          닫힌 문 3-6
        FCB    $0A,$02,$08,$00,$10,$00,$0C,$00 ; F24E          닫힌 문 7-10
        FCB    $08,$00,$10,$00,$11,$01,$09,$01 ; F256          닫힌 문 11-14
        FCB    $11,$01,$09,$01,$11,$01,$0D,$01 ; F25E          닫힌 문 15-18
        FCB    $09,$01,$11,$01,$11,$01,$09,$01 ; F266          닫힌 문 19-22
