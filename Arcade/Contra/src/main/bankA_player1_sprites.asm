* bankA_player1_sprites - 시작 주소 $6000, 뱅크 A
* 플레이어 1의 스프라이트 스크립트.

* 플레이어의 몸 스크립트. 인덱스: 플레이어 번호 -$0D, 상태 -$0F, 무기(+5 & 6). 9173 에서 읽음
* 뱅크 A의 합성 스프라이트 스크립트. 표가 스크립트를 가리킨다; 형식은 comp_start (bA:72CA)에 설명:
* 속성, 종류와 코드 비트 8-11; 스프라이트 코드 1, 3, 4개 + 지속 시간으로 된 프레임들; 마지막 지속 시간의 b7, 그 뒤 다음 프레임의 포인터.
* 포인터 없는 지속 시간 FF: 그림이 남고, 주인이 제때 스크립트를 바꾼다.
player_body_by_state
        FDB    player_body_by_state_p1  ; 6000  플레이어 1
        FDB    player_body_by_state_p2  ; 6002  플레이어 2
player_body_by_state_p1
        FDB    player_body_by_state_p1_stand ; 6004  상태 0: 서 있음
        FDB    player_body_by_state_p1_air ; 6006  상태 1: 공중
        FDB    player_body_by_state_p1_lying ; 6008  상태 2: 엎드림
        FDB    player_body_by_state_p1_water ; 600A  상태 3: 물속에 있음
        FDB    player_body_by_state_p1_dive ; 600C  상태 4: 잠수
player_body_by_state_p1_stand
        FDB    player_body_by_state_p1_stand_w0 ; 600E  무기 0: 소총
        FDB    player_body_by_state_p1_stand_w0 ; 6010  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p1_stand_w0 ; 6012  무기 4: 기관총, 파이어
player_body_by_state_p1_stand_w0
        FCB    $88,$10                  ; 6014  종류 1: 부분 0만, 6프레임
player_body_by_state_p1_stand_w0_loop
        FCB    $00,$06,$04,$06,$08,$06,$0C,$06 ; 6016
        FCB    $10,$06,$14,$86          ; 601E
        FDB    player_body_by_state_p1_stand_w0_loop ; 6022

* 다리, 달리기. 이 표와 비슷한 표들의 인덱스: 플레이어 번호 -$0D, 이어서 무기(+5 & 6)
player_legs_run
        FDB    player_legs_run_p1       ; 6024  플레이어 1
        FDB    player_legs_run_p2       ; 6026  플레이어 2
player_legs_run_p1
        FDB    player_legs_run_p1_w0    ; 6028  무기 0: 소총
        FDB    player_legs_run_p1_w2    ; 602A  무기 2: 레이저, 스프레드
        FDB    player_legs_run_p1_w4    ; 602C  무기 4: 기관총, 파이어
player_legs_run_p1_w0
        FCB    $80,$70                  ; 602E  종류 7: 하반부, 부분 1-3, 6프레임
player_legs_run_p1_w0_loop
        FCB    $18,$19,$1F,$06          ; 6030
        FCB    $1A,$1B,$1E,$06          ; 6034
        FCB    $1C,$1D,$1F,$06          ; 6038
        FCB    $20,$21,$1F,$06          ; 603C
        FCB    $22,$23,$1E,$06          ; 6040
        FCB    $24,$25,$1F,$86          ; 6044
        FDB    player_legs_run_p1_w0_loop ; 6048
player_legs_run_p1_w2
        FCB    $80,$31                  ; 604A  종류 3: 하반부, 부분 1-3, 6프레임
player_legs_run_p1_w2_loop
        FCB    $75,$76,$77,$06          ; 604C
        FCB    $78,$79,$7A,$06          ; 6050
        FCB    $7B,$7C,$7D,$06          ; 6054
        FCB    $80,$81,$82,$06          ; 6058
        FCB    $83,$84,$85,$06          ; 605C
        FCB    $86,$87,$88,$86          ; 6060
        FDB    player_legs_run_p1_w2_loop ; 6064
player_legs_run_p1_w4
        FCB    $80,$72                  ; 6066  종류 7: 하반부, 부분 1-3, 6프레임
player_legs_run_p1_w4_loop
        FCB    $30,$31,$32,$06          ; 6068
        FCB    $33,$34,$35,$06          ; 606C
        FCB    $38,$39,$3A,$06          ; 6070
        FCB    $3B,$3C,$3D,$06          ; 6074
        FCB    $36,$37,$3E,$06          ; 6078
        FCB    $40,$41,$42,$86          ; 607C
        FDB    player_legs_run_p1_w4_loop ; 6080
player_body_by_state_p1_air
        FDB    player_body_by_state_p1_air_w0 ; 6082  무기 0: 소총
        FDB    player_body_by_state_p1_air_w0 ; 6084  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p1_air_w0 ; 6086  무기 4: 기관총, 파이어
player_body_by_state_p1_air_w0
        FCB    $88,$00                  ; 6088  종류 0: 부분 3개, 6프레임
player_body_by_state_p1_air_w0_loop
        FCB    $40,$58,$59,$05          ; 608A
        FCB    $44,$1F,$1F,$04          ; 608E
        FCB    $48,$1F,$1F,$04          ; 6092
        FCB    $4C,$1F,$1F,$05          ; 6096
        FCB    $50,$1F,$1F,$05          ; 609A
        FCB    $54,$7B,$1F,$86          ; 609E
        FDB    player_body_by_state_p1_air_w0_loop ; 60A2
player_body_by_state_p1_lying
        FDB    player_body_by_state_p1_lying_w0 ; 60A4  무기 0: 소총
        FDB    player_body_by_state_p1_lying_w2 ; 60A6  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p1_lying_w4 ; 60A8  무기 4: 기관총, 파이어
player_body_by_state_p1_lying_w0
        FCB    $88,$20                  ; 60AA  종류 2: 부분 3개, 1프레임
player_body_by_state_p1_lying_w0_loop
        FCB    $60,$1F,$6D,$FF          ; 60AC
        FDB    player_body_by_state_p1_lying_w0_loop ; 60B0
player_body_by_state_p1_lying_w2
        FCB    $88,$21                  ; 60B2  종류 2: 부분 3개, 1프레임
player_body_by_state_p1_lying_w2_loop
        FCB    $A4,$3F,$A1,$FF          ; 60B4
        FDB    player_body_by_state_p1_lying_w2_loop ; 60B8
player_body_by_state_p1_lying_w4
        FCB    $88,$22                  ; 60BA  종류 2: 부분 3개, 1프레임
player_body_by_state_p1_lying_w4_loop
        FCB    $18,$3F,$21,$FF          ; 60BC
        FDB    player_body_by_state_p1_lying_w4_loop ; 60C0
player_body_by_state_p1_water
        FDB    player_body_by_state_p1_water_w0 ; 60C2  무기 0: 소총
        FDB    player_body_by_state_p1_water_w0 ; 60C4  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p1_water_w0 ; 60C6  무기 4: 기관총, 파이어
player_body_by_state_p1_water_w0
        FCB    $88,$81                  ; 60C8  종류 8: 부분 4개, 6프레임
player_body_by_state_p1_water_w0_loop
        FCB    $00,$3F,$3F,$3F,$06      ; 60CA
        FCB    $04,$3F,$3F,$3F,$06      ; 60CF
        FCB    $08,$3F,$3F,$3F,$06      ; 60D4
        FCB    $0C,$3F,$3F,$3F,$06      ; 60D9
        FCB    $10,$3F,$3F,$3F,$06      ; 60DE
        FCB    $14,$3F,$3F,$3F,$86      ; 60E3
        FDB    player_body_by_state_p1_water_w0_loop ; 60E8
player_body_by_state_p1_dive
        FDB    player_body_by_state_p1_dive_w0 ; 60EA  무기 0: 소총
        FDB    player_body_by_state_p1_dive_w0 ; 60EC  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p1_dive_w0 ; 60EE  무기 4: 기관총, 파이어
player_body_by_state_p1_dive_w0
        FCB    $88,$B1                  ; 60F0  종류 B: 부분 1개, 2프레임
player_body_by_state_p1_dive_w0_loop
        FCB    $20,$06,$24,$86          ; 60F2
        FDB    player_body_by_state_p1_dive_w0_loop ; 60F6

* 다리, 달리기, 방향에 따라 시작. 인덱스: 플레이어, 무기, 방향 -3. 9FD2 (pl_anim_ground)에서 읽음
pl_anim_legs_by_dir
        FDB    pl_anim_legs_by_dir_p1   ; 60F8  플레이어 1
        FDB    pl_anim_legs_by_dir_p2   ; 60FA  플레이어 2
pl_anim_legs_by_dir_p1
        FDB    pl_anim_legs_by_dir_p1_w0 ; 60FC  무기 0: 소총
        FDB    pl_anim_legs_by_dir_p1_w2 ; 60FE  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_by_dir_p1_w4 ; 6100  무기 4: 기관총, 파이어
pl_anim_legs_by_dir_p1_w0
        FDB    pl_anim_legs_by_dir_p1_w0_d0 ; 6102  방향 0
        FDB    pl_anim_legs_by_dir_p1_w0_d1 ; 6104  방향 1
        FDB    pl_anim_legs_by_dir_p1_w0_d2 ; 6106  방향 2
        FDB    pl_anim_legs_by_dir_p1_w0_d1 ; 6108  방향 3
        FDB    pl_anim_legs_by_dir_p1_w0_d0 ; 610A  방향 4
        FDB    pl_anim_legs_by_dir_p1_w0_d2 ; 610C  방향 5
        FDB    pl_anim_legs_by_dir_p1_w0_d2 ; 610E  방향 6
        FDB    pl_anim_legs_by_dir_p1_w0_d2 ; 6110  방향 7
pl_anim_legs_by_dir_p1_w0_d0
        FCB    $80,$60                  ; 6112  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $28,$29,$38,$06          ; 6114
        FCB    $2A,$2B,$39,$86          ; 6118
        FDB    player_legs_run_p1_w0_loop ; 611C
pl_anim_legs_by_dir_p1_w0_d1
        FCB    $80,$60                  ; 611E  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $34,$35,$3E,$06          ; 6120
        FCB    $36,$37,$3F,$86          ; 6124
        FDB    player_legs_run_p1_w0_loop ; 6128
pl_anim_legs_by_dir_p1_w0_d2
        FCB    $80,$60                  ; 612A  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $2C,$2D,$3A,$06          ; 612C
        FCB    $2E,$2F,$3B,$86          ; 6130
        FDB    player_legs_run_p1_w0_loop ; 6134
pl_anim_legs_by_dir_p1_w2
        FDB    pl_anim_legs_by_dir_p1_w2_d0 ; 6136  방향 0
        FDB    pl_anim_legs_by_dir_p1_w2_d1 ; 6138  방향 1
        FDB    pl_anim_legs_by_dir_p1_w2_d2 ; 613A  방향 2
        FDB    pl_anim_legs_by_dir_p1_w2_d1 ; 613C  방향 3
        FDB    pl_anim_legs_by_dir_p1_w2_d0 ; 613E  방향 4
        FDB    pl_anim_legs_by_dir_p1_w2_d2 ; 6140  방향 5
        FDB    pl_anim_legs_by_dir_p1_w2_d2 ; 6142  방향 6
        FDB    pl_anim_legs_by_dir_p1_w2_d2 ; 6144  방향 7
pl_anim_legs_by_dir_p1_w2_d0
        FCB    $80,$61                  ; 6146  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $89,$8A,$8B,$06          ; 6148
        FCB    $8C,$8D,$8E,$86          ; 614C
        FDB    player_legs_run_p1_w2_loop ; 6150
pl_anim_legs_by_dir_p1_w2_d1
        FCB    $80,$61                  ; 6152  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $9B,$9C,$9D,$06          ; 6154
        FCB    $9E,$9F,$A0,$86          ; 6158
        FDB    player_legs_run_p1_w2_loop ; 615C
pl_anim_legs_by_dir_p1_w2_d2
        FCB    $80,$61                  ; 615E  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $8F,$90,$91,$06          ; 6160
        FCB    $92,$93,$94,$86          ; 6164
        FDB    player_legs_run_p1_w2_loop ; 6168
pl_anim_legs_by_dir_p1_w4
        FDB    pl_anim_legs_by_dir_p1_w4_d0 ; 616A  방향 0
        FDB    pl_anim_legs_by_dir_p1_w4_d1 ; 616C  방향 1
        FDB    pl_anim_legs_by_dir_p1_w4_d2 ; 616E  방향 2
        FDB    pl_anim_legs_by_dir_p1_w4_d1 ; 6170  방향 3
        FDB    pl_anim_legs_by_dir_p1_w4_d0 ; 6172  방향 4
        FDB    pl_anim_legs_by_dir_p1_w4_d2 ; 6174  방향 5
        FDB    pl_anim_legs_by_dir_p1_w4_d2 ; 6176  방향 6
        FDB    pl_anim_legs_by_dir_p1_w4_d2 ; 6178  방향 7
pl_anim_legs_by_dir_p1_w4_d0
        FCB    $80,$62                  ; 617A  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $00,$01,$02,$03          ; 617C
        FCB    $03,$04,$05,$83          ; 6180
        FDB    player_legs_run_p1_w4_loop ; 6184
pl_anim_legs_by_dir_p1_w4_d1
        FCB    $80,$62                  ; 6186  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $12,$13,$14,$03          ; 6188
        FCB    $15,$16,$17,$83          ; 618C
        FDB    player_legs_run_p1_w4_loop ; 6190
pl_anim_legs_by_dir_p1_w4_d2
        FCB    $80,$62                  ; 6192  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $0C,$0D,$0E,$03          ; 6194
        FCB    $0F,$10,$11,$83          ; 6198
        FDB    player_legs_run_p1_w4_loop ; 619C

* 몸, 방향키를 누르지 않음(pl_anim_idle, 9FF2)
pl_anim_body_idle
        FDB    pl_anim_body_idle_p1     ; 619E  플레이어 1
        FDB    pl_anim_body_idle_p2     ; 61A0  플레이어 2
pl_anim_body_idle_p1
        FDB    pl_anim_body_idle_p1_w0  ; 61A2  무기 0: 소총
        FDB    pl_anim_body_idle_p1_w2  ; 61A4  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_idle_p1_w4  ; 61A6  무기 4: 기관총, 파이어
pl_anim_body_idle_p1_w0
        FCB    $88,$10                  ; 61A8  종류 1: 부분 0만, 2프레임
        FCB    $AC,$06,$A8,$FF          ; 61AA
        FDB    player_body_stand_p1_w0_loop ; 61AE
pl_anim_body_idle_p1_w2
        FCB    $88,$11                  ; 61B0  종류 1: 부분 0만, 2프레임
        FCB    $E8,$06,$E4,$FF          ; 61B2
        FDB    player_body_stand_p1_w2_loop ; 61B6
pl_anim_body_idle_p1_w4
        FCB    $88,$11                  ; 61B8  종류 1: 부분 0만, 2프레임
        FCB    $E8,$03,$E4,$FF          ; 61BA
        FDB    unused_sprite_script_635a_loop ; 61BE

* 다리, 방향키를 누르지 않음(pl_anim_idle, 9FF8)
pl_anim_legs_idle
        FDB    pl_anim_legs_idle_p1     ; 61C0  플레이어 1
        FDB    pl_anim_legs_idle_p2     ; 61C2  플레이어 2
pl_anim_legs_idle_p1
        FDB    pl_anim_legs_idle_p1_w0  ; 61C4  무기 0: 소총
        FDB    pl_anim_legs_idle_p1_w2  ; 61C6  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_idle_p1_w4  ; 61C8  무기 4: 기관총, 파이어
pl_anim_legs_idle_p1_w0
        FCB    $88,$70                  ; 61CA  종류 7: 하반부, 부분 1-3, 2프레임
        FCB    $BA,$BB,$C1,$06          ; 61CC
        FCB    $B8,$B9,$C0,$FF          ; 61D0
        FDB    player_legs_stand_p1_w0_loop ; 61D4
pl_anim_legs_idle_p1_w2
        FCB    $88,$71                  ; 61D6  종류 7: 하반부, 부분 1-3, 2프레임
        FCB    $CC,$CD,$BE,$06          ; 61D8
        FCB    $BC,$BD,$AF,$FF          ; 61DC
        FDB    player_legs_stand_p1_w2_loop ; 61E0
pl_anim_legs_idle_p1_w4
        FCB    $88,$71                  ; 61E2  종류 7: 하반부, 부분 1-3, 2프레임
        FCB    $EE,$EF,$E3,$03          ; 61E4
        FCB    $EC,$ED,$E2,$FF          ; 61E8
        FDB    player_legs_stand_p1_w4_loop ; 61EC

* 몸, 위만 누름(pl_anim_up, 9FDF)
pl_anim_body_up
        FDB    pl_anim_body_up_p1       ; 61EE  플레이어 1
        FDB    pl_anim_body_up_p2       ; 61F0  플레이어 2
pl_anim_body_up_p1
        FDB    pl_anim_body_up_p1_w0    ; 61F2  무기 0: 소총
        FDB    pl_anim_body_up_p1_w2    ; 61F4  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_up_p1_w4    ; 61F6  무기 4: 기관총, 파이어
pl_anim_body_up_p1_w0
        FCB    $88,$10                  ; 61F8  종류 1: 부분 0만, 2프레임
        FCB    $AC,$06,$A8,$86          ; 61FA
        FDB    player_body_up_p1_w0_loop ; 61FE
pl_anim_body_up_p1_w2
        FCB    $88,$11                  ; 6200  종류 1: 부분 0만, 2프레임
        FCB    $C8,$06,$C4,$86          ; 6202
        FDB    player_body_up_p1_w2_loop ; 6206
pl_anim_body_up_p1_w4
        FCB    $88,$11                  ; 6208  종류 1: 부분 0만, 2프레임
        FCB    $E8,$03,$E4,$83          ; 620A
        FDB    player_body_up_p1_w4_loop ; 620E

* 다리, 위만 누름(pl_anim_up, 9FE5)
pl_anim_legs_up
        FDB    pl_anim_legs_up_p1       ; 6210  플레이어 1
        FDB    pl_anim_legs_up_p2       ; 6212  플레이어 2
pl_anim_legs_up_p1
        FDB    pl_anim_legs_up_p1_w0    ; 6214  무기 0: 소총
        FDB    pl_anim_legs_up_p1_w2    ; 6216  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_up_p1_w4    ; 6218  무기 4: 기관총, 파이어
pl_anim_legs_up_p1_w0
        FCB    $88,$40                  ; 621A  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $BE,$BF,$C3,$06          ; 621C
        FCB    $BC,$BD,$C2,$86          ; 6220
        FDB    player_legs_up_p1_w0_loop ; 6224
pl_anim_legs_up_p1_w2
        FCB    $88,$41                  ; 6226  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $D0,$D1,$D3,$06          ; 6228
        FCB    $CE,$CF,$D2,$86          ; 622C
        FDB    player_legs_up_p1_w2_loop ; 6230
pl_anim_legs_up_p1_w4
        FCB    $88,$41                  ; 6232  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $E0,$E1,$DF,$03          ; 6234
        FCB    $DC,$DD,$DE,$83          ; 6238
        FDB    player_legs_up_p1_w4_loop ; 623C

* 상태 2의 온몸(pl_anim_state2, A015)
pl_anim_body_lying
        FDB    pl_anim_body_lying_p1    ; 623E  플레이어 1
        FDB    pl_anim_body_lying_p2    ; 6240  플레이어 2
pl_anim_body_lying_p1
        FDB    pl_anim_body_lying_p1_w0 ; 6242  무기 0: 소총
        FDB    pl_anim_body_lying_p1_w2 ; 6244  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_lying_p1_w4 ; 6246  무기 4: 기관총, 파이어
pl_anim_body_lying_p1_w0
        FCB    $88,$20                  ; 6248  종류 2: 부분 3개, 1프레임
        FCB    $64,$1F,$6E,$86          ; 624A
        FDB    player_body_by_state_p1_lying_w0_loop ; 624E
pl_anim_body_lying_p1_w2
        FCB    $88,$21                  ; 6250  종류 2: 부분 3개, 1프레임
        FCB    $A8,$3F,$A2,$86          ; 6252
        FDB    player_body_by_state_p1_lying_w2_loop ; 6256
pl_anim_body_lying_p1_w4
        FCB    $88,$22                  ; 6258  종류 2: 부분 3개, 1프레임
        FCB    $18,$3F,$20,$83          ; 625A
        FDB    player_body_by_state_p1_lying_w4_loop ; 625E

* 상태 3의 몸(pl_anim_state3, 9FB9)
pl_anim_body_water
        FDB    pl_anim_body_water_p1    ; 6260  플레이어 1
        FDB    pl_anim_body_water_p2    ; 6262  플레이어 2
pl_anim_body_water_p1
        FDB    pl_anim_body_water_p1_w0 ; 6264  무기 0: 소총
        FDB    pl_anim_body_water_p1_w0 ; 6266  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_water_p1_w4 ; 6268  무기 4: 기관총, 파이어
pl_anim_body_water_p1_w0
        FCB    $88,$10                  ; 626A  종류 1: 부분 0만, 2프레임
        FCB    $B0,$06,$B4,$86          ; 626C
        FDB    player_body_by_state_p1_water_w0_loop ; 6270
pl_anim_body_water_p1_w4
        FCB    $88,$10                  ; 6272  종류 1: 부분 0만, 2프레임
        FCB    $B0,$03,$B4,$83          ; 6274
        FDB    player_body_by_state_p1_water_w0_loop ; 6278

* 방향에 따른 상태 3의 다리(pl_anim_state3, 9FBF)
pl_anim_legs_water_by_dir
        FDB    pl_anim_legs_water_by_dir_p1 ; 627A  플레이어 1
        FDB    pl_anim_legs_water_by_dir_p2 ; 627C  플레이어 2
pl_anim_legs_water_by_dir_p1
        FDB    pl_anim_legs_water_by_dir_p1_w0 ; 627E  무기 0: 소총
        FDB    pl_anim_legs_water_by_dir_p1_w2 ; 6280  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_water_by_dir_p1_w4 ; 6282  무기 4: 기관총, 파이어
pl_anim_legs_water_by_dir_p1_w0
        FDB    pl_anim_legs_water_by_dir_p1_w0_d0 ; 6284  방향 0
        FDB    pl_anim_legs_water_by_dir_p1_w0_d1 ; 6286  방향 1
        FDB    pl_anim_legs_water_by_dir_p1_w0_d2 ; 6288  방향 2
        FDB    pl_anim_legs_water_by_dir_p1_w0_d1 ; 628A  방향 3
        FDB    pl_anim_legs_water_by_dir_p1_w0_d0 ; 628C  방향 4
        FDB    pl_anim_legs_water_by_dir_p1_w0_d5 ; 628E  방향 5
        FDB    pl_anim_legs_water_by_dir_p1_w0_d2 ; 6290  방향 6
        FDB    pl_anim_legs_water_by_dir_p1_w0_d5 ; 6292  방향 7
pl_anim_legs_water_by_dir_p1_w0_d0
        FCB    $80,$E0                  ; 6294  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $28,$29,$38,$06          ; 6296
        FCB    $2A,$2B,$39,$86          ; 629A
        FDB    player_body_by_state_p1_water_w0_loop ; 629E
pl_anim_legs_water_by_dir_p1_w0_d1
        FCB    $80,$E0                  ; 62A0  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $34,$35,$3E,$06          ; 62A2
        FCB    $36,$37,$3F,$86          ; 62A6
        FDB    player_body_by_state_p1_water_w0_loop ; 62AA
pl_anim_legs_water_by_dir_p1_w0_d2
        FCB    $88,$E0                  ; 62AC  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $BE,$BF,$C3,$06          ; 62AE
        FCB    $BC,$BD,$C2,$86          ; 62B2
        FDB    player_body_by_state_p1_water_w0_loop ; 62B6
pl_anim_legs_water_by_dir_p1_w0_d5
        FCB    $80,$E0                  ; 62B8  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $2C,$2D,$3A,$06          ; 62BA
        FCB    $2E,$2F,$3B,$86          ; 62BE
        FDB    player_body_by_state_p1_water_w0_loop ; 62C2
pl_anim_legs_water_by_dir_p1_w2
        FDB    pl_anim_legs_water_by_dir_p1_w2_d0 ; 62C4  방향 0
        FDB    pl_anim_legs_water_by_dir_p1_w2_d1 ; 62C6  방향 1
        FDB    pl_anim_legs_water_by_dir_p1_w2_d2 ; 62C8  방향 2
        FDB    pl_anim_legs_water_by_dir_p1_w2_d1 ; 62CA  방향 3
        FDB    pl_anim_legs_water_by_dir_p1_w2_d0 ; 62CC  방향 4
        FDB    pl_anim_legs_water_by_dir_p1_w2_d5 ; 62CE  방향 5
        FDB    pl_anim_legs_water_by_dir_p1_w2_d2 ; 62D0  방향 6
        FDB    pl_anim_legs_water_by_dir_p1_w2_d5 ; 62D2  방향 7
pl_anim_legs_water_by_dir_p1_w2_d0
        FCB    $80,$E1                  ; 62D4  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $89,$8A,$8B,$06          ; 62D6
        FCB    $8C,$8D,$8E,$86          ; 62DA
        FDB    player_body_by_state_p1_water_w0_loop ; 62DE
pl_anim_legs_water_by_dir_p1_w2_d1
        FCB    $80,$E1                  ; 62E0  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $9B,$9C,$9D,$06          ; 62E2
        FCB    $9E,$9F,$A0,$86          ; 62E6
        FDB    player_body_by_state_p1_water_w0_loop ; 62EA
pl_anim_legs_water_by_dir_p1_w2_d2
        FCB    $88,$E1                  ; 62EC  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $D0,$D1,$D3,$06          ; 62EE
        FCB    $CE,$CF,$D2,$86          ; 62F2
        FDB    player_body_by_state_p1_water_w0_loop ; 62F6
pl_anim_legs_water_by_dir_p1_w2_d5
        FCB    $80,$E1                  ; 62F8  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $8F,$90,$91,$06          ; 62FA
        FCB    $92,$93,$94,$86          ; 62FE
        FDB    player_body_by_state_p1_water_w0_loop ; 6302
pl_anim_legs_water_by_dir_p1_w4
        FDB    pl_anim_legs_water_by_dir_p1_w4_d0 ; 6304  방향 0
        FDB    pl_anim_legs_water_by_dir_p1_w4_d1 ; 6306  방향 1
        FDB    pl_anim_legs_water_by_dir_p1_w4_d2 ; 6308  방향 2
        FDB    pl_anim_legs_water_by_dir_p1_w4_d1 ; 630A  방향 3
        FDB    pl_anim_legs_water_by_dir_p1_w4_d0 ; 630C  방향 4
        FDB    pl_anim_legs_water_by_dir_p1_w4_d5 ; 630E  방향 5
        FDB    pl_anim_legs_water_by_dir_p1_w4_d2 ; 6310  방향 6
        FDB    pl_anim_legs_water_by_dir_p1_w4_d5 ; 6312  방향 7
pl_anim_legs_water_by_dir_p1_w4_d0
        FCB    $80,$E2                  ; 6314  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $00,$01,$02,$03          ; 6316
        FCB    $03,$04,$05,$83          ; 631A
        FDB    player_body_by_state_p1_water_w0_loop ; 631E
pl_anim_legs_water_by_dir_p1_w4_d1
        FCB    $80,$E2                  ; 6320  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $12,$13,$14,$03          ; 6322
        FCB    $15,$16,$17,$83          ; 6326
        FDB    player_body_by_state_p1_water_w0_loop ; 632A
pl_anim_legs_water_by_dir_p1_w4_d2
        FCB    $88,$E1                  ; 632C  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $E0,$E1,$DF,$03          ; 632E
        FCB    $DC,$DD,$DE,$83          ; 6332
        FDB    player_body_by_state_p1_water_w0_loop ; 6336
pl_anim_legs_water_by_dir_p1_w4_d5
        FCB    $80,$E2                  ; 6338  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $0C,$0D,$0E,$03          ; 633A
        FCB    $0F,$10,$11,$83          ; 633E
        FDB    player_body_by_state_p1_water_w0_loop ; 6342

* 몸, 서 있음(player_stop 등)
player_body_stand
        FDB    player_body_stand_p1     ; 6344  플레이어 1
        FDB    player_body_stand_p2     ; 6346  플레이어 2
player_body_stand_p1
        FDB    player_body_stand_p1_w0  ; 6348  무기 0: 소총
        FDB    player_body_stand_p1_w2  ; 634A  무기 2: 레이저, 스프레드
        FDB    player_body_stand_p1_w0  ; 634C  무기 4: 기관총, 파이어
player_body_stand_p1_w0
        FCB    $88,$10                  ; 634E  종류 1: 부분 0만, 1프레임
player_body_stand_p1_w0_loop
        FCB    $A8,$FF                  ; 6350
        FDB    player_body_stand_p1_w0_loop ; 6352
player_body_stand_p1_w2
        FCB    $88,$11                  ; 6354  종류 1: 부분 0만, 1프레임
player_body_stand_p1_w2_loop
        FCB    $E4,$FF                  ; 6356
        FDB    player_body_stand_p1_w2_loop ; 6358

* 읽는 곳을 찾지 못함
unused_sprite_script_635a
        FCB    $88,$11                  ; 635A  종류 1: 부분 0만, 1프레임
unused_sprite_script_635a_loop
        FCB    $E4,$FF                  ; 635C
        FDB    unused_sprite_script_635a_loop ; 635E

* 다리, 서 있음
player_legs_stand
        FDB    player_legs_stand_p1     ; 6360  플레이어 1
        FDB    player_legs_stand_p2     ; 6362  플레이어 2
player_legs_stand_p1
        FDB    player_legs_stand_p1_w0  ; 6364  무기 0: 소총
        FDB    player_legs_stand_p1_w2  ; 6366  무기 2: 레이저, 스프레드
        FDB    player_legs_stand_p1_w4  ; 6368  무기 4: 기관총, 파이어
player_legs_stand_p1_w0
        FCB    $88,$70                  ; 636A  종류 7: 하반부, 부분 1-3, 1프레임
player_legs_stand_p1_w0_loop
        FCB    $B8,$B9,$C0,$FF          ; 636C
        FDB    player_legs_stand_p1_w0_loop ; 6370
player_legs_stand_p1_w2
        FCB    $88,$71                  ; 6372  종류 7: 하반부, 부분 1-3, 1프레임
player_legs_stand_p1_w2_loop
        FCB    $BC,$BD,$AF,$FF          ; 6374
        FDB    player_legs_stand_p1_w2_loop ; 6378
player_legs_stand_p1_w4
        FCB    $88,$71                  ; 637A  종류 7: 하반부, 부분 1-3, 1프레임
player_legs_stand_p1_w4_loop
        FCB    $EC,$ED,$E2,$FF          ; 637C
        FDB    player_legs_stand_p1_w4_loop ; 6380

* 몸, 총을 위로(player_st_stand, 8DE2)
player_body_up
        FDB    player_body_up_p1        ; 6382  플레이어 1
        FDB    player_body_up_p2        ; 6384  플레이어 2
player_body_up_p1
        FDB    player_body_up_p1_w0     ; 6386  무기 0: 소총
        FDB    player_body_up_p1_w2     ; 6388  무기 2: 레이저, 스프레드
        FDB    player_body_up_p1_w4     ; 638A  무기 4: 기관총, 파이어
player_body_up_p1_w0
        FCB    $88,$10                  ; 638C  종류 1: 부분 0만, 1프레임
player_body_up_p1_w0_loop
        FCB    $A8,$FF                  ; 638E
        FDB    player_body_up_p1_w0_loop ; 6390
player_body_up_p1_w2
        FCB    $88,$11                  ; 6392  종류 1: 부분 0만, 1프레임
player_body_up_p1_w2_loop
        FCB    $C4,$FF                  ; 6394
        FDB    player_body_up_p1_w2_loop ; 6396
player_body_up_p1_w4
        FCB    $88,$11                  ; 6398  종류 1: 부분 0만, 1프레임
player_body_up_p1_w4_loop
        FCB    $E4,$FF                  ; 639A
        FDB    player_body_up_p1_w4_loop ; 639C

* 다리, 서 있음, 총을 위로(8DE8)
player_legs_up
        FDB    player_legs_up_p1        ; 639E  플레이어 1
        FDB    player_legs_up_p2        ; 63A0  플레이어 2
player_legs_up_p1
        FDB    player_legs_up_p1_w0     ; 63A2  무기 0: 소총
        FDB    player_legs_up_p1_w2     ; 63A4  무기 2: 레이저, 스프레드
        FDB    player_legs_up_p1_w4     ; 63A6  무기 4: 기관총, 파이어
player_legs_up_p1_w0
        FCB    $88,$40                  ; 63A8  종류 4: 하반부, 부분 1-3, 1프레임
player_legs_up_p1_w0_loop
        FCB    $BC,$BD,$C2,$FF          ; 63AA
        FDB    player_legs_up_p1_w0_loop ; 63AE
player_legs_up_p1_w2
        FCB    $88,$41                  ; 63B0  종류 4: 하반부, 부분 1-3, 1프레임
player_legs_up_p1_w2_loop
        FCB    $CE,$CF,$D2,$FF          ; 63B2
        FDB    player_legs_up_p1_w2_loop ; 63B6
player_legs_up_p1_w4
        FCB    $88,$41                  ; 63B8  종류 4: 하반부, 부분 1-3, 1프레임
player_legs_up_p1_w4_loop
        FCB    $DC,$DD,$DE,$FF          ; 63BA
        FDB    player_legs_up_p1_w4_loop ; 63BE

* 죽음, 옆에서 본 모습(dying_start, 9458)
player_dying_side
        FDB    player_dying_side_p1     ; 63C0  플레이어 1
        FDB    player_dying_side_p2     ; 63C2  플레이어 2
player_dying_side_p1
        FDB    player_dying_side_p1_w0  ; 63C4  무기 0: 소총
        FDB    player_dying_side_p1_w0  ; 63C6  무기 2: 레이저, 스프레드
        FDB    player_dying_side_p1_w0  ; 63C8  무기 4: 기관총, 파이어
player_dying_side_p1_w0
        FCB    $88,$A3                  ; 63CA  종류 A: 부분 4개, 10프레임, 포인터 없음
        FCB    $00,$40,$41,$3E,$05      ; 63CC
        FCB    $04,$3E,$3E,$3E,$05      ; 63D1
        FCB    $08,$3E,$3E,$3E,$05      ; 63D6
        FCB    $0C,$3E,$3E,$3E,$05      ; 63DB
        FCB    $10,$3E,$3E,$3E,$05      ; 63E0
        FCB    $14,$3E,$3E,$3E,$05      ; 63E5
        FCB    $18,$3E,$3E,$3E,$05      ; 63EA
        FCB    $1C,$3E,$3E,$3E,$05      ; 63EF
        FCB    $08,$3E,$3E,$3E,$05      ; 63F4
        FCB    $20,$3E,$3E,$42,$FF      ; 63F9

* 가라앉음 (dying_water, 9525)
player_dying_water
        FDB    player_dying_water_p1    ; 63FE  플레이어 1
        FDB    player_dying_water_p2    ; 6400  플레이어 2
player_dying_water_p1
        FDB    player_dying_water_p1_w0 ; 6402  무기 0: 소총
        FDB    player_dying_water_p1_w0 ; 6404  무기 2: 레이저, 스프레드
        FDB    player_dying_water_p1_w0 ; 6406  무기 4: 기관총, 파이어
player_dying_water_p1_w0
        FCB    $88,$A3                  ; 6408  종류 A: 부분 4개, 7프레임, 포인터 없음
        FCB    $24,$3E,$3E,$43,$08      ; 640A
        FCB    $28,$3E,$3E,$44,$08      ; 640F
        FCB    $2C,$3E,$3E,$45,$08      ; 6414
        FCB    $30,$3E,$3E,$46,$08      ; 6419
        FCB    $34,$3E,$3E,$3E,$08      ; 641E
        FCB    $38,$3E,$3E,$3E,$08      ; 6423
        FCB    $3C,$3E,$3E,$3E,$FF      ; 6428

* 점프 애니메이션(player_fall 8F5A, player_water_nop 900D)
player_body_jump
        FDB    player_body_jump_p1      ; 642D  플레이어 1
        FDB    player_body_jump_p2      ; 642F  플레이어 2
player_body_jump_p1
        FDB    player_body_jump_p1_w0   ; 6431  무기 0: 소총
        FDB    player_body_jump_p1_w2   ; 6433  무기 2: 레이저, 스프레드
        FDB    player_body_jump_p1_w4   ; 6435  무기 4: 기관총, 파이어
player_body_jump_p1_w0
        FCB    $88,$90                  ; 6437  종류 9: 부분 4개, 1프레임, 포인터 없음
        FCB    $70,$78,$79,$7A,$FF      ; 6439
player_body_jump_p1_w2
        FCB    $88,$91                  ; 643E  종류 9: 부분 4개, 1프레임, 포인터 없음
        FCB    $B4,$AC,$AD,$A3,$FF      ; 6440
player_body_jump_p1_w4
        FCB    $88,$92                  ; 6445  종류 9: 부분 4개, 1프레임, 포인터 없음
        FCB    $24,$22,$23,$28,$FF      ; 6447

* 착지 그림(player_landed, 8F8A)
player_landing
        FDB    player_landing_p1        ; 644C  플레이어 1
        FDB    player_landing_p2        ; 644E  플레이어 2
player_landing_p1
        FDB    player_landing_p1_w0     ; 6450  무기 0: 소총
        FDB    player_landing_p1_w2     ; 6452  무기 2: 레이저, 스프레드
        FDB    player_landing_p1_w4     ; 6454  무기 4: 기관총, 파이어
player_landing_p1_w0
        FCB    $88,$90                  ; 6456  종류 9: 부분 4개, 1프레임
        FCB    $74,$7B,$1F,$1F,$83      ; 6458
        FDB    player_body_by_state_p1_stand_w0_loop ; 645D
player_landing_p1_w2
        FCB    $88,$91                  ; 645F  종류 9: 부분 4개, 1프레임
        FCB    $B0,$AE,$3F,$3F,$83      ; 6461
        FDB    player_body_by_state_p1_stand_w0_loop ; 6466
player_landing_p1_w4
        FCB    $88,$92                  ; 6468  종류 9: 부분 4개, 1프레임
        FCB    $2C,$29,$3F,$3F,$83      ; 646A
        FDB    player_body_by_state_p1_stand_w0_loop ; 646F

* 물에 떨어짐(player_enter_water, 8FF3)
player_splash
        FDB    player_splash_p1         ; 6471  플레이어 1
        FDB    player_splash_p2         ; 6473  플레이어 2
player_splash_p1
        FDB    player_splash_p1_w0      ; 6475  무기 0: 소총
        FDB    player_splash_p1_w0      ; 6477  무기 2: 레이저, 스프레드
        FDB    player_splash_p1_w0      ; 6479  무기 4: 기관총, 파이어
player_splash_p1_w0
        FCB    $88,$90                  ; 647B  종류 9: 부분 4개, 2프레임
        FCB    $C4,$1F,$CC,$1F,$06      ; 647D
        FCB    $C8,$1F,$1F,$1F,$86      ; 6482
        FDB    player_body_by_state_p1_water_w0_loop ; 6487

* 물에서 올라옴(player_leave_water, 8FC2)
player_climb_out
        FDB    player_climb_out_p1      ; 6489  플레이어 1
        FDB    player_climb_out_p2      ; 648B  플레이어 2
player_climb_out_p1
        FDB    player_climb_out_p1_w0   ; 648D  무기 0: 소총
        FDB    player_climb_out_p1_w0   ; 648F  무기 2: 레이저, 스프레드
        FDB    player_climb_out_p1_w0   ; 6491  무기 4: 기관총, 파이어
player_climb_out_p1_w0
        FCB    $88,$81                  ; 6493  종류 8: 부분 4개, 5프레임
        FCB    $28,$3F,$3F,$3F,$06      ; 6495
        FCB    $2C,$3F,$3F,$3F,$06      ; 649A
        FCB    $30,$3F,$3F,$3F,$06      ; 649F
        FCB    $34,$3F,$3F,$3F,$06      ; 64A4
        FCB    $38,$40,$41,$3F,$86      ; 64A9
        FDB    player_body_by_state_p1_stand_w0_loop ; 64AE

* 잠수 (player_st_water, 8C66)
player_dive
        FDB    player_dive_p1           ; 64B0  플레이어 1
        FDB    player_dive_p2           ; 64B2  플레이어 2
player_dive_p1
        FDB    player_dive_p1_w0        ; 64B4  무기 0: 소총
        FDB    player_dive_p1_w0        ; 64B6  무기 2: 레이저, 스프레드
        FDB    player_dive_p1_w0        ; 64B8  무기 4: 기관총, 파이어
player_dive_p1_w0
        FCB    $88,$81                  ; 64BA  종류 8: 부분 4개, 2프레임
        FCB    $18,$3F,$3F,$3F,$06      ; 64BC
        FCB    $1C,$3F,$3F,$3F,$86      ; 64C1
        FDB    player_body_by_state_p1_dive_w0_loop ; 64C6

* 통로 스테이지의 몸 스크립트; 인덱스는 player_body_by_state 와 같고 상태 0-2만. 98E3 에서 읽음
corridor_body_by_state
        FDB    corridor_body_by_state_p1 ; 64C8  플레이어 1
        FDB    corridor_body_by_state_p2 ; 64CA  플레이어 2
corridor_body_by_state_p1
        FDB    corridor_body_by_state_p1_stand ; 64CC  상태 0: 서 있음
        FDB    player_body_by_state_p1_air ; 64CE  상태 1: 공중
        FDB    corridor_body_by_state_p1_lying ; 64D0  상태 2: 엎드림
corridor_body_by_state_p1_stand
        FDB    corridor_body_by_state_p1_stand_w0 ; 64D2  무기 0: 소총
        FDB    corridor_body_by_state_p1_stand_w0 ; 64D4  무기 2: 레이저, 스프레드
        FDB    corridor_body_by_state_p1_stand_w0 ; 64D6  무기 4: 기관총, 파이어
corridor_body_by_state_p1_stand_w0
        FCB    $88,$13                  ; 64D8  종류 1: 부분 0만, 6프레임
corridor_body_by_state_p1_stand_w0_loop
        FCB    $74,$06,$78,$06,$7C,$06,$80,$06 ; 64DA
        FCB    $84,$06,$88,$86          ; 64E2
        FDB    corridor_body_by_state_p1_stand_w0_loop ; 64E6

* 몸, 다음 방으로 걸어감(player_corridor, 966F)
corridor_body_walk_away
        FDB    corridor_body_walk_away_p1 ; 64E8  플레이어 1
        FDB    corridor_body_walk_away_p2 ; 64EA  플레이어 2
corridor_body_walk_away_p1
        FDB    corridor_body_walk_away_p1_w0 ; 64EC  무기 0: 소총
        FDB    corridor_body_walk_away_p1_w0 ; 64EE  무기 2: 레이저, 스프레드
        FDB    corridor_body_walk_away_p1_w0 ; 64F0  무기 4: 기관총, 파이어
corridor_body_walk_away_p1_w0
        FCB    $88,$13                  ; 64F2  종류 1: 부분 0만, 6프레임
corridor_body_walk_away_p1_w0_loop
        FCB    $48,$06,$4C,$06,$50,$06,$54,$06 ; 64F4
        FCB    $58,$06,$5C,$86          ; 64FC
        FDB    corridor_body_walk_away_p1_w0_loop ; 6500

* 다리, 다음 방으로 걸어감(player_corridor, 9675)
corridor_legs_walk_away
        FDB    corridor_legs_walk_away_p1 ; 6502  플레이어 1
        FDB    corridor_legs_walk_away_p2 ; 6504  플레이어 2
corridor_legs_walk_away_p1
        FDB    corridor_legs_walk_away_p1_w0 ; 6506  무기 0: 소총
        FDB    corridor_legs_walk_away_p1_w2 ; 6508  무기 2: 레이저, 스프레드
        FDB    corridor_legs_walk_away_p1_w4 ; 650A  무기 4: 기관총, 파이어
corridor_legs_walk_away_p1_w0
        FCB    $88,$43                  ; 650C  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $8C,$8D,$98,$06          ; 650E
        FCB    $8E,$8F,$99,$06          ; 6512
        FCB    $90,$91,$9A,$06          ; 6516
        FCB    $92,$93,$9B,$06          ; 651A
        FCB    $94,$95,$9C,$06          ; 651E
        FCB    $96,$97,$9D,$86          ; 6522
        FDB    player_stand_back_p1_w0_loop ; 6526
corridor_legs_walk_away_p1_w2
        FCB    $88,$43                  ; 6528  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $9E,$9F,$AA,$06          ; 652A
        FCB    $A0,$A1,$AB,$06          ; 652E
        FCB    $A2,$A3,$AC,$06          ; 6532
        FCB    $A4,$A5,$AD,$06          ; 6536
        FCB    $A6,$A7,$AE,$06          ; 653A
        FCB    $A8,$A9,$AF,$86          ; 653E
        FDB    player_stand_back_p1_w2_loop ; 6542
corridor_legs_walk_away_p1_w4
        FCB    $88,$43                  ; 6544  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $60,$61,$6C,$06          ; 6546
        FCB    $62,$63,$6D,$06          ; 654A
        FCB    $64,$65,$6E,$06          ; 654E
        FCB    $66,$67,$6F,$06          ; 6552
        FCB    $68,$69,$70,$06          ; 6556
        FCB    $6A,$6B,$71,$86          ; 655A
        FDB    player_stand_back_p1_w4_loop ; 655E

* 엎드림, 뒤에서 본 모습(player_lie_down, 8CEF)
player_lying_back
        FDB    corridor_body_by_state_p1_lying ; 6560  플레이어 1
        FDB    corridor_body_by_state_p2_lying ; 6562  플레이어 2
corridor_body_by_state_p1_lying
        FDB    corridor_body_by_state_p1_lying_w0 ; 6564  무기 0: 소총
        FDB    corridor_body_by_state_p1_lying_w2 ; 6566  무기 2: 레이저, 스프레드
        FDB    corridor_body_by_state_p1_lying_w4 ; 6568  무기 4: 기관총, 파이어
corridor_body_by_state_p1_lying_w0
        FCB    $88,$02                  ; 656A  종류 0: 부분 3개, 1프레임
corridor_body_by_state_p1_lying_w0_loop
        FCB    $84,$3F,$3F,$FF          ; 656C
        FDB    corridor_body_by_state_p1_lying_w0_loop ; 6570
corridor_body_by_state_p1_lying_w2
        FCB    $88,$02                  ; 6572  종류 0: 부분 3개, 1프레임
corridor_body_by_state_p1_lying_w2_loop
        FCB    $94,$3F,$3F,$FF          ; 6574
        FDB    corridor_body_by_state_p1_lying_w2_loop ; 6578
corridor_body_by_state_p1_lying_w4
        FCB    $88,$02                  ; 657A  종류 0: 부분 3개, 1프레임
corridor_body_by_state_p1_lying_w4_loop
        FCB    $8C,$3F,$3F,$FF          ; 657C
        FDB    corridor_body_by_state_p1_lying_w4_loop ; 6580

* 다리, 통로에서 달리며 발사(corridor_pose_stand, 9ADD)
corridor_legs_run_fire
        FDB    corridor_legs_run_fire_p1 ; 6582  플레이어 1
        FDB    corridor_legs_run_fire_p2 ; 6584  플레이어 2
corridor_legs_run_fire_p1
        FDB    corridor_legs_run_fire_p1_w0 ; 6586  무기 0: 소총
        FDB    corridor_legs_run_fire_p1_w2 ; 6588  무기 2: 레이저, 스프레드
        FDB    corridor_legs_run_fire_p1_w4 ; 658A  무기 4: 기관총, 파이어
corridor_legs_run_fire_p1_w0
        FCB    $80,$42                  ; 658C  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $60,$61,$64,$06          ; 658E
        FCB    $62,$63,$65,$86          ; 6592
        FDB    player_legs_run_p1_w0_loop ; 6596
corridor_legs_run_fire_p1_w2
        FCB    $80,$42                  ; 6598  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $70,$71,$6C,$06          ; 659A
        FCB    $72,$73,$6D,$86          ; 659E
        FDB    player_legs_run_p1_w2_loop ; 65A2
corridor_legs_run_fire_p1_w4
        FCB    $80,$42                  ; 65A4  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $68,$69,$66,$03          ; 65A6
        FCB    $6A,$6B,$67,$83          ; 65AA
        FDB    player_legs_run_p1_w4_loop ; 65AE

* 통로에서 서서 발사(9AE6); A001 도
corridor_stand_fire
        FDB    corridor_stand_fire_p1   ; 65B0  플레이어 1
        FDB    corridor_stand_fire_p2   ; 65B2  플레이어 2
corridor_stand_fire_p1
        FDB    corridor_stand_fire_p1_w0 ; 65B4  무기 0: 소총
        FDB    corridor_stand_fire_p1_w2 ; 65B6  무기 2: 레이저, 스프레드
        FDB    corridor_stand_fire_p1_w4 ; 65B8  무기 4: 기관총, 파이어
corridor_stand_fire_p1_w0
        FCB    $88,$02                  ; 65BA  종류 0: 부분 3개, 2프레임
        FCB    $4C,$45,$46,$06          ; 65BC
        FCB    $48,$43,$44,$FF          ; 65C0
        FDB    player_stand_back_p1_w0_loop ; 65C4
corridor_stand_fire_p1_w2
        FCB    $88,$02                  ; 65C6  종류 0: 부분 3개, 2프레임
        FCB    $54,$5E,$5F,$06          ; 65C8
        FCB    $50,$5C,$5D,$FF          ; 65CC
        FDB    player_stand_back_p1_w2_loop ; 65D0
corridor_stand_fire_p1_w4
        FCB    $88,$02                  ; 65D2  종류 0: 부분 3개, 2프레임
        FCB    $54,$5A,$5B,$03          ; 65D4
        FCB    $50,$58,$59,$FF          ; 65D8
        FDB    player_stand_back_p1_w4_loop ; 65DC

* 통로에서 엎드려 발사(corridor_pose_lying, 9AEF); A025 도
corridor_lying_fire
        FDB    corridor_lying_fire_p1   ; 65DE  플레이어 1
        FDB    corridor_lying_fire_p2   ; 65E0  플레이어 2
corridor_lying_fire_p1
        FDB    corridor_lying_fire_p1_w0 ; 65E2  무기 0: 소총
        FDB    corridor_lying_fire_p1_w2 ; 65E4  무기 2: 레이저, 스프레드
        FDB    corridor_lying_fire_p1_w4 ; 65E6  무기 4: 기관총, 파이어
corridor_lying_fire_p1_w0
        FCB    $88,$02                  ; 65E8  종류 0: 부분 3개, 1프레임
        FCB    $88,$D3,$D4,$FF          ; 65EA
        FDB    corridor_body_by_state_p1_lying_w0_loop ; 65EE
corridor_lying_fire_p1_w2
        FCB    $88,$02                  ; 65F0  종류 0: 부분 3개, 1프레임
        FCB    $98,$3F,$3F,$FF          ; 65F2
        FDB    corridor_body_by_state_p1_lying_w2_loop ; 65F6
corridor_lying_fire_p1_w4
        FCB    $88,$02                  ; 65F8  종류 0: 부분 3개, 1프레임
        FCB    $90,$D5,$D6,$FF          ; 65FA
        FDB    corridor_body_by_state_p1_lying_w4_loop ; 65FE

* 서 있음, 뒤에서 본 모습(player_stop 등)
player_stand_back
        FDB    player_stand_back_p1     ; 6600  플레이어 1
        FDB    player_stand_back_p2     ; 6602  플레이어 2
player_stand_back_p1
        FDB    player_stand_back_p1_w0  ; 6604  무기 0: 소총
        FDB    player_stand_back_p1_w2  ; 6606  무기 2: 레이저, 스프레드
        FDB    player_stand_back_p1_w4  ; 6608  무기 4: 기관총, 파이어
player_stand_back_p1_w0
        FCB    $88,$02                  ; 660A  종류 0: 부분 3개, 1프레임
player_stand_back_p1_w0_loop
        FCB    $48,$43,$44,$FF          ; 660C
        FDB    player_stand_back_p1_w0_loop ; 6610
player_stand_back_p1_w2
        FCB    $88,$02                  ; 6612  종류 0: 부분 3개, 1프레임
player_stand_back_p1_w2_loop
        FCB    $50,$5C,$5D,$FF          ; 6614
        FDB    player_stand_back_p1_w2_loop ; 6618
player_stand_back_p1_w4
        FCB    $88,$02                  ; 661A  종류 0: 부분 3개, 1프레임
player_stand_back_p1_w4_loop
        FCB    $50,$58,$59,$FF          ; 661C
        FDB    player_stand_back_p1_w4_loop ; 6620

* 죽음, 뒤에서 본 모습(dying_start, 9461)
player_dying_back
        FDB    player_dying_back_p1     ; 6622  플레이어 1
        FDB    player_dying_back_p2     ; 6624  플레이어 2
player_dying_back_p1
        FDB    player_dying_back_p1_w0  ; 6626  무기 0: 소총
        FDB    player_dying_back_p1_w0  ; 6628  무기 2: 레이저, 스프레드
        FDB    player_dying_back_p1_w0  ; 662A  무기 4: 기관총, 파이어
player_dying_back_p1_w0
        FCB    $88,$02                  ; 662C  종류 0: 부분 3개, 8프레임, 포인터 없음
        FCB    $9C,$BC,$BD,$08          ; 662E
        FCB    $A0,$BE,$BF,$08          ; 6632
        FCB    $A4,$3F,$3F,$08          ; 6636
        FCB    $A8,$3F,$3F,$08          ; 663A
        FCB    $AC,$2A,$2B,$08          ; 663E
        FCB    $B0,$3F,$47,$08          ; 6642
        FCB    $B4,$3F,$3F,$08          ; 6646
        FCB    $B8,$3F,$3F,$FF          ; 664A

* 감전(corridor_up, 97C9)
player_shock
        FDB    player_shock_p1          ; 664E  플레이어 1
        FDB    player_shock_p2          ; 6650  플레이어 2
player_shock_p1
        FDB    player_shock_p1_w0       ; 6652  무기 0: 소총
        FDB    player_shock_p1_w0       ; 6654  무기 2: 레이저, 스프레드
        FDB    player_shock_p1_w0       ; 6656  무기 4: 기관총, 파이어
player_shock_p1_w0
        FCB    $88,$03                  ; 6658  종류 0: 부분 3개, 3프레임
player_shock_p1_w0_loop
        FCB    $E0,$EC,$ED,$06          ; 665A
        FCB    $E4,$EE,$EF,$06          ; 665E
        FCB    $E8,$F0,$F1,$86          ; 6662
        FDB    player_shock_p1_w0_loop  ; 6666

* 몸, 통로 스테이지 끝에서 걸어 나감(stage_end_walk_away, 9C0D)
stage_end_body_walk_away
        FDB    stage_end_body_walk_away_p1 ; 6668  플레이어 1
        FDB    stage_end_body_walk_away_p2 ; 666A  플레이어 2
stage_end_body_walk_away_p1
        FDB    stage_end_body_walk_away_p1_w0 ; 666C  무기 0: 소총
        FDB    stage_end_body_walk_away_p1_w0 ; 666E  무기 2: 레이저, 스프레드
        FDB    stage_end_body_walk_away_p1_w0 ; 6670  무기 4: 기관총, 파이어
stage_end_body_walk_away_p1_w0
        FCB    $88,$13                  ; 6672  종류 1: 부분 0만, 6프레임
        FCB    $48,$0B,$4C,$0B,$50,$0B,$54,$0B ; 6674
        FCB    $58,$0B,$5C,$8B          ; 667C
        FDB    unused_sprite_script_66e0_loop ; 6680

* 그 다리(9C13)
stage_end_legs_walk_away
        FDB    stage_end_legs_walk_away_p1 ; 6682  플레이어 1
        FDB    stage_end_legs_walk_away_p2 ; 6684  플레이어 2
stage_end_legs_walk_away_p1
        FDB    stage_end_legs_walk_away_p1_w0 ; 6686  무기 0: 소총
        FDB    stage_end_legs_walk_away_p1_w2 ; 6688  무기 2: 레이저, 스프레드
        FDB    stage_end_legs_walk_away_p1_w4 ; 668A  무기 4: 기관총, 파이어
stage_end_legs_walk_away_p1_w0
        FCB    $88,$43                  ; 668C  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $8C,$8D,$98,$0B          ; 668E
        FCB    $8E,$8F,$99,$0B          ; 6692
        FCB    $90,$91,$9A,$0B          ; 6696
        FCB    $92,$93,$9B,$0B          ; 669A
        FCB    $94,$95,$9C,$0B          ; 669E
        FCB    $96,$97,$9D,$8B          ; 66A2
        FDB    unused_sprite_script_66e0_loop ; 66A6
stage_end_legs_walk_away_p1_w2
        FCB    $88,$43                  ; 66A8  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $9E,$9F,$AA,$0B          ; 66AA
        FCB    $A0,$A1,$AB,$0B          ; 66AE
        FCB    $A2,$A3,$AC,$0B          ; 66B2
        FCB    $A4,$A5,$AD,$0B          ; 66B6
        FCB    $A6,$A7,$AE,$0B          ; 66BA
        FCB    $A8,$A9,$AF,$8B          ; 66BE
        FDB    unused_sprite_script_66e0_loop ; 66C2
stage_end_legs_walk_away_p1_w4
        FCB    $88,$43                  ; 66C4  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $60,$61,$6C,$0B          ; 66C6
        FCB    $62,$63,$6D,$0B          ; 66CA
        FCB    $64,$65,$6E,$0B          ; 66CE
        FCB    $66,$67,$6F,$0B          ; 66D2
        FCB    $68,$69,$70,$0B          ; 66D6
        FCB    $6A,$6B,$71,$8B          ; 66DA
        FDB    unused_sprite_script_66e0_loop ; 66DE

* 읽는 곳을 찾지 못함
unused_sprite_script_66e0
        FCB    $C8,$80                  ; 66E0  종류 8: 부분 4개, 4프레임, 포인터 없음
unused_sprite_script_66e0_loop
        FCB    $00,$18,$19,$8E,$0B      ; 66E2
        FCB    $04,$8E,$8E,$8E,$0A      ; 66E7
        FCB    $08,$8E,$8E,$8E,$09      ; 66EC
        FCB    $0C,$8E,$8E,$8E,$FF      ; 66F1

* 플레이어 탄 그림: 인덱스 = 방향 -3의 b0-3; 가리키는 것은 모두 끝나지 않는 한 프레임짜리 스크립트(shot_set_picture, bA:7662 가 읽음).
* 레이저, 첫 조각, 보통 스테이지(shoot_laser, 9EEF)
pshot_laser_pics
        FDB    pshot_laser_pic_0        ; 66F6  방향 0
        FDB    pshot_laser_pic_1        ; 66F8  방향 1
        FDB    pshot_laser_pic_2        ; 66FA  방향 2
        FDB    pshot_laser_pic_3        ; 66FC  방향 3
        FDB    pshot_laser_pic_4        ; 66FE  방향 4
pshot_laser_pic_0
        FCB    $80,$C1                  ; 6700  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6A,$FF                  ; 6702
pshot_laser_pic_3
        FCB    $80,$C1                  ; 6704  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $70,$FF                  ; 6706
pshot_laser_pic_2
        FCB    $80,$C1                  ; 6708  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $54,$FF                  ; 670A
pshot_laser_pic_1
        FCB    $80,$C1                  ; 670C  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6B,$FF                  ; 670E
pshot_laser_pic_4
        FCB    $80,$C1                  ; 6710  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $57,$FF                  ; 6712

* 레이저, 가운데 조각, 보통 스테이지(laser_add_segment, 9259)
pshot_laser_mid_pics
        FDB    pshot_laser_mid_pic_0    ; 6714  방향 0
        FDB    pshot_laser_mid_pic_1    ; 6716  방향 1
        FDB    pshot_laser_mid_pic_2    ; 6718  방향 2
        FDB    pshot_laser_mid_pic_3    ; 671A  방향 3
        FDB    pshot_laser_mid_pic_4    ; 671C  방향 4
pshot_laser_mid_pic_0
        FCB    $80,$C1                  ; 671E  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $69,$FF                  ; 6720
pshot_laser_mid_pic_3
        FCB    $80,$C1                  ; 6722  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $73,$FF                  ; 6724
pshot_laser_mid_pic_2
        FCB    $80,$C1                  ; 6726  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $55,$FF                  ; 6728
pshot_laser_mid_pic_1
        FCB    $80,$C1                  ; 672A  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6C,$FF                  ; 672C
pshot_laser_mid_pic_4
        FCB    $80,$C1                  ; 672E  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6F,$FF                  ; 6730

* 레이저, 마지막 조각, 보통 스테이지(9260)
pshot_laser_end_pics
        FDB    pshot_laser_end_pic_0    ; 6732  방향 0
        FDB    pshot_laser_end_pic_1    ; 6734  방향 1
        FDB    pshot_laser_end_pic_2    ; 6736  방향 2
        FDB    pshot_laser_end_pic_3    ; 6738  방향 3
        FDB    pshot_laser_end_pic_4    ; 673A  방향 4
pshot_laser_end_pic_0
        FCB    $80,$C1                  ; 673C  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $68,$FF                  ; 673E
pshot_laser_end_pic_3
        FCB    $80,$C1                  ; 6740  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $74,$FF                  ; 6742
pshot_laser_end_pic_2
        FCB    $80,$C1                  ; 6744  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $56,$FF                  ; 6746
pshot_laser_end_pic_1
        FCB    $80,$C1                  ; 6748  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6D,$FF                  ; 674A
pshot_laser_end_pic_4
        FCB    $80,$C1                  ; 674C  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6E,$FF                  ; 674E

* 소총 탄(player_shoot, 9E2D)
pshot_rifle_pics
        FDB    pshot_rifle_pic_0        ; 6750  방향 0
        FDB    pshot_rifle_pic_1        ; 6752  방향 1
        FDB    pshot_rifle_pic_2        ; 6754  방향 2
pshot_rifle_pic_0
        FCB    $86,$DA                  ; 6756  종류 D: 부분 1개, 1프레임, 포인터 없음
        FCB    $DA,$FF                  ; 6758
pshot_rifle_pic_1
        FCB    $86,$DA                  ; 675A  종류 D: 부분 1개, 1프레임, 포인터 없음
        FCB    $D9,$FF                  ; 675C
pshot_rifle_pic_2
        FCB    $86,$DA                  ; 675E  종류 D: 부분 1개, 1프레임, 포인터 없음
        FCB    $D8,$FF                  ; 6760

* 기관총 탄(player_shoot, 9E45)
pshot_machine_gun_pics
        FDB    pshot_machine_gun_pic_0  ; 6762  방향 0
        FDB    pshot_machine_gun_pic_1  ; 6764  방향 1
        FDB    pshot_machine_gun_pic_2  ; 6766  방향 2
pshot_machine_gun_pic_0
        FCB    $86,$DA                  ; 6768  종류 D: 부분 1개, 1프레임, 포인터 없음
        FCB    $E2,$FF                  ; 676A
pshot_machine_gun_pic_1
        FCB    $86,$DA                  ; 676C  종류 D: 부분 1개, 1프레임, 포인터 없음
        FCB    $E1,$FF                  ; 676E
pshot_machine_gun_pic_2
        FCB    $86,$DA                  ; 6770  종류 D: 부분 1개, 1프레임, 포인터 없음
        FCB    $E0,$FF                  ; 6772

* 레이저, 첫 조각, 통로(corridor_shoot_laser, 99EC)
cpshot_laser_pics
        FDB    cpshot_laser_pic_0       ; 6774  방향 0
        FDB    cpshot_laser_pic_1       ; 6776  방향 1
        FDB    cpshot_laser_pic_2       ; 6778  방향 2
        FDB    cpshot_laser_pic_3       ; 677A  방향 3
        FDB    cpshot_laser_pic_4       ; 677C  방향 4
cpshot_laser_pic_0
        FCB    $80,$C1                  ; 677E  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $54,$FF                  ; 6780
cpshot_laser_pic_1
        FCB    $80,$C1                  ; 6782  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $F4,$FF                  ; 6784
cpshot_laser_pic_2
        FCB    $80,$C1                  ; 6786  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $70,$FF                  ; 6788
cpshot_laser_pic_3
        FCB    $80,$C1                  ; 678A  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $F2,$FF                  ; 678C
cpshot_laser_pic_4
        FCB    $80,$C1                  ; 678E  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $57,$FF                  ; 6790

* 레이저, 가운데 조각, 통로(9267)
cpshot_laser_mid_pics
        FDB    cpshot_laser_mid_pic_0   ; 6792  방향 0
        FDB    cpshot_laser_mid_pic_1   ; 6794  방향 1
        FDB    cpshot_laser_mid_pic_2   ; 6796  방향 2
        FDB    cpshot_laser_mid_pic_3   ; 6798  방향 3
        FDB    cpshot_laser_mid_pic_4   ; 679A  방향 4
cpshot_laser_mid_pic_0
        FCB    $80,$C1                  ; 679C  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $55,$FF                  ; 679E
cpshot_laser_mid_pic_1
        FCB    $80,$C1                  ; 67A0  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $F5,$FF                  ; 67A2
cpshot_laser_mid_pic_2
        FCB    $80,$C1                  ; 67A4  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $73,$FF                  ; 67A6
cpshot_laser_mid_pic_3
        FCB    $80,$C1                  ; 67A8  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $F0,$FF                  ; 67AA
cpshot_laser_mid_pic_4
        FCB    $80,$C1                  ; 67AC  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6F,$FF                  ; 67AE

* 레이저, 마지막 조각, 통로(926E)
cpshot_laser_end_pics
        FDB    cpshot_laser_end_pic_0   ; 67B0  방향 0
        FDB    cpshot_laser_end_pic_1   ; 67B2  방향 1
        FDB    cpshot_laser_end_pic_2   ; 67B4  방향 2
        FDB    cpshot_laser_end_pic_3   ; 67B6  방향 3
        FDB    cpshot_laser_end_pic_4   ; 67B8  방향 4
cpshot_laser_end_pic_0
        FCB    $80,$C1                  ; 67BA  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $56,$FF                  ; 67BC
cpshot_laser_end_pic_1
        FCB    $80,$C1                  ; 67BE  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $F6,$FF                  ; 67C0
cpshot_laser_end_pic_2
        FCB    $80,$C1                  ; 67C2  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $74,$FF                  ; 67C4
cpshot_laser_end_pic_3
        FCB    $80,$C1                  ; 67C6  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $F3,$FF                  ; 67C8
cpshot_laser_end_pic_4
        FCB    $80,$C1                  ; 67CA  종류 C: 부분 1개, 1프레임, 포인터 없음
        FCB    $6E,$FF                  ; 67CC

* 스프레드 탄, 커진 뒤 그대로 있음(9A32, 9F3D)
pshot_spread_script
        FCB    $80,$C1                  ; 67CE  종류 C: 부분 1개, 4프레임
pshot_spread_script_loop
        FCB    $48,$04,$49,$06,$4A,$08,$4B,$FF ; 67D0
        FDB    pshot_spread_script_loop ; 67D8

* 적 탄 유형 1, 날아가다 떨어짐(A1A2, A1C8)
eshot1_script
        FCB    $40,$C2                  ; 67DA  종류 C: 부분 1개, 2프레임
eshot1_script_loop
        FCB    $12,$02,$13,$82          ; 67DC
        FDB    eshot1_script_loop       ; 67E0

* 조준탄, 유형 -1과 $0B (B701)
eshot_aimed_script
        FCB    $40,$C2                  ; 67E2  종류 C: 부분 1개, 16프레임
eshot_aimed_script_loop
        FCB    $B4,$02,$B5,$02,$B4,$02,$B5,$02 ; 67E4
        FCB    $B6,$02,$B7,$02,$B6,$02,$B7,$02 ; 67EC
        FCB    $12,$02,$13,$02,$12,$02,$13,$02 ; 67F4
        FCB    $B6,$02,$B7,$02,$B6,$02,$B7,$82 ; 67FC
        FDB    eshot_aimed_script_loop  ; 6804
