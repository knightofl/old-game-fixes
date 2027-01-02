; 아케이드 ROM의 뱅크 A. 게임은 여기의 표와 자료를 예전 주소 그대로 $6000의 창에서 읽는다. 워드는 상위 바이트가 먼저(.dbyt).
; 사이에 있는 6809 코드는 실행되지 않는다(주소를 지키려고 남겨 두었다. 표의 끝 뒤를 읽는 루틴도 있다). [이름] = ram.inc 에 주소가 있는 이름

        .segment "ARCA"

; bankA_player1_sprites - 시작 주소 $6000, 뱅크 A
; 플레이어 1의 스프라이트 스크립트.

; 플레이어의 몸 스크립트. 인덱스: 플레이어 번호 -$0D, 상태 -$0F, 무기(+5 & 6). 9173 에서 읽음
; 뱅크 A의 합성 스프라이트 스크립트. 표가 스크립트를 가리킨다; 형식은 comp_start (bA:72CA)에 설명:
; 속성, 종류와 코드 비트 8-11; 스프라이트 코드 1, 3, 4개 + 지속 시간으로 된 프레임들; 마지막 지속 시간의 b7, 그 뒤 다음 프레임의 포인터.
; 포인터 없는 지속 시간 FF: 그림이 남고, 주인이 제때 스크립트를 바꾼다.
; [player_body_by_state]
        .dbyt $6004                      ; 6000  -> player_body_by_state_p1  플레이어 1
        .dbyt $6806                      ; 6002  -> player_body_by_state_p2  플레이어 2
; [player_body_by_state_p1]
        .dbyt $600E                      ; 6004  -> player_body_by_state_p1_stand  상태 0: 서 있음
        .dbyt $6082                      ; 6006  -> player_body_by_state_p1_air  상태 1: 공중
        .dbyt $60A4                      ; 6008  -> player_body_by_state_p1_lying  상태 2: 엎드림
        .dbyt $60C2                      ; 600A  -> player_body_by_state_p1_water  상태 3: 물속에 있음
        .dbyt $60EA                      ; 600C  -> player_body_by_state_p1_dive  상태 4: 잠수
; [player_body_by_state_p1_stand]
        .dbyt $6014                      ; 600E  -> player_body_by_state_p1_stand_w0  무기 0: 소총
        .dbyt $6014                      ; 6010  -> player_body_by_state_p1_stand_w0  무기 2: 레이저, 스프레드
        .dbyt $6014                      ; 6012  -> player_body_by_state_p1_stand_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p1_stand_w0]
        .byte $88,$10                    ; 6014  종류 1: 부분 0만, 6프레임
; [player_body_by_state_p1_stand_w0_loop]
        .byte $00,$06,$04,$06,$08,$06,$0C,$06 ; 6016
        .byte $10,$06,$14,$86            ; 601E
        .dbyt $6016                      ; 6022  -> player_body_by_state_p1_stand_w0_loop

; 다리, 달리기. 이 표와 비슷한 표들의 인덱스: 플레이어 번호 -$0D, 이어서 무기(+5 & 6)
; [player_legs_run]
        .dbyt $6028                      ; 6024  -> player_legs_run_p1  플레이어 1
        .dbyt $6826                      ; 6026  -> player_legs_run_p2  플레이어 2
; [player_legs_run_p1]
        .dbyt $602E                      ; 6028  -> player_legs_run_p1_w0  무기 0: 소총
        .dbyt $604A                      ; 602A  -> player_legs_run_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6066                      ; 602C  -> player_legs_run_p1_w4  무기 4: 기관총, 파이어
; [player_legs_run_p1_w0]
        .byte $80,$70                    ; 602E  종류 7: 하반부, 부분 1-3, 6프레임
; [player_legs_run_p1_w0_loop]
        .byte $18,$19,$1F,$06            ; 6030
        .byte $1A,$1B,$1E,$06            ; 6034
        .byte $1C,$1D,$1F,$06            ; 6038
        .byte $20,$21,$1F,$06            ; 603C
        .byte $22,$23,$1E,$06            ; 6040
        .byte $24,$25,$1F,$86            ; 6044
        .dbyt $6030                      ; 6048  -> player_legs_run_p1_w0_loop
; [player_legs_run_p1_w2]
        .byte $80,$31                    ; 604A  종류 3: 하반부, 부분 1-3, 6프레임
; [player_legs_run_p1_w2_loop]
        .byte $75,$76,$77,$06            ; 604C
        .byte $78,$79,$7A,$06            ; 6050
        .byte $7B,$7C,$7D,$06            ; 6054
        .byte $80,$81,$82,$06            ; 6058
        .byte $83,$84,$85,$06            ; 605C
        .byte $86,$87,$88,$86            ; 6060
        .dbyt $604C                      ; 6064  -> player_legs_run_p1_w2_loop
; [player_legs_run_p1_w4]
        .byte $80,$72                    ; 6066  종류 7: 하반부, 부분 1-3, 6프레임
; [player_legs_run_p1_w4_loop]
        .byte $30,$31,$32,$06            ; 6068
        .byte $33,$34,$35,$06            ; 606C
        .byte $38,$39,$3A,$06            ; 6070
        .byte $3B,$3C,$3D,$06            ; 6074
        .byte $36,$37,$3E,$06            ; 6078
        .byte $40,$41,$42,$86            ; 607C
        .dbyt $6068                      ; 6080  -> player_legs_run_p1_w4_loop
; [player_body_by_state_p1_air]
        .dbyt $6088                      ; 6082  -> player_body_by_state_p1_air_w0  무기 0: 소총
        .dbyt $6088                      ; 6084  -> player_body_by_state_p1_air_w0  무기 2: 레이저, 스프레드
        .dbyt $6088                      ; 6086  -> player_body_by_state_p1_air_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p1_air_w0]
        .byte $88,$00                    ; 6088  종류 0: 부분 3개, 6프레임
; [player_body_by_state_p1_air_w0_loop]
        .byte $40,$58,$59,$05            ; 608A
        .byte $44,$1F,$1F,$04            ; 608E
        .byte $48,$1F,$1F,$04            ; 6092
        .byte $4C,$1F,$1F,$05            ; 6096
        .byte $50,$1F,$1F,$05            ; 609A
        .byte $54,$7B,$1F,$86            ; 609E
        .dbyt $608A                      ; 60A2  -> player_body_by_state_p1_air_w0_loop
; [player_body_by_state_p1_lying]
        .dbyt $60AA                      ; 60A4  -> player_body_by_state_p1_lying_w0  무기 0: 소총
        .dbyt $60B2                      ; 60A6  -> player_body_by_state_p1_lying_w2  무기 2: 레이저, 스프레드
        .dbyt $60BA                      ; 60A8  -> player_body_by_state_p1_lying_w4  무기 4: 기관총, 파이어
; [player_body_by_state_p1_lying_w0]
        .byte $88,$20                    ; 60AA  종류 2: 부분 3개, 1프레임
; [player_body_by_state_p1_lying_w0_loop]
        .byte $60,$1F,$6D,$FF            ; 60AC
        .dbyt $60AC                      ; 60B0  -> player_body_by_state_p1_lying_w0_loop
; [player_body_by_state_p1_lying_w2]
        .byte $88,$21                    ; 60B2  종류 2: 부분 3개, 1프레임
; [player_body_by_state_p1_lying_w2_loop]
        .byte $A4,$3F,$A1,$FF            ; 60B4
        .dbyt $60B4                      ; 60B8  -> player_body_by_state_p1_lying_w2_loop
; [player_body_by_state_p1_lying_w4]
        .byte $88,$22                    ; 60BA  종류 2: 부분 3개, 1프레임
; [player_body_by_state_p1_lying_w4_loop]
        .byte $18,$3F,$21,$FF            ; 60BC
        .dbyt $60BC                      ; 60C0  -> player_body_by_state_p1_lying_w4_loop
; [player_body_by_state_p1_water]
        .dbyt $60C8                      ; 60C2  -> player_body_by_state_p1_water_w0  무기 0: 소총
        .dbyt $60C8                      ; 60C4  -> player_body_by_state_p1_water_w0  무기 2: 레이저, 스프레드
        .dbyt $60C8                      ; 60C6  -> player_body_by_state_p1_water_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p1_water_w0]
        .byte $88,$81                    ; 60C8  종류 8: 부분 4개, 6프레임
; [player_body_by_state_p1_water_w0_loop]
        .byte $00,$3F,$3F,$3F,$06        ; 60CA
        .byte $04,$3F,$3F,$3F,$06        ; 60CF
        .byte $08,$3F,$3F,$3F,$06        ; 60D4
        .byte $0C,$3F,$3F,$3F,$06        ; 60D9
        .byte $10,$3F,$3F,$3F,$06        ; 60DE
        .byte $14,$3F,$3F,$3F,$86        ; 60E3
        .dbyt $60CA                      ; 60E8  -> player_body_by_state_p1_water_w0_loop
; [player_body_by_state_p1_dive]
        .dbyt $60F0                      ; 60EA  -> player_body_by_state_p1_dive_w0  무기 0: 소총
        .dbyt $60F0                      ; 60EC  -> player_body_by_state_p1_dive_w0  무기 2: 레이저, 스프레드
        .dbyt $60F0                      ; 60EE  -> player_body_by_state_p1_dive_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p1_dive_w0]
        .byte $88,$B1                    ; 60F0  종류 B: 부분 1개, 2프레임
; [player_body_by_state_p1_dive_w0_loop]
        .byte $20,$06,$24,$86            ; 60F2
        .dbyt $60F2                      ; 60F6  -> player_body_by_state_p1_dive_w0_loop

; 다리, 달리기, 방향에 따라 시작. 인덱스: 플레이어, 무기, 방향 -3. 9FD2 (pl_anim_ground)에서 읽음
; [pl_anim_legs_by_dir]
        .dbyt $60FC                      ; 60F8  -> pl_anim_legs_by_dir_p1  플레이어 1
        .dbyt $68F6                      ; 60FA  -> pl_anim_legs_by_dir_p2  플레이어 2
; [pl_anim_legs_by_dir_p1]
        .dbyt $6102                      ; 60FC  -> pl_anim_legs_by_dir_p1_w0  무기 0: 소총
        .dbyt $6136                      ; 60FE  -> pl_anim_legs_by_dir_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $616A                      ; 6100  -> pl_anim_legs_by_dir_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_by_dir_p1_w0]
        .dbyt $6112                      ; 6102  -> pl_anim_legs_by_dir_p1_w0_d0  방향 0
        .dbyt $611E                      ; 6104  -> pl_anim_legs_by_dir_p1_w0_d1  방향 1
        .dbyt $612A                      ; 6106  -> pl_anim_legs_by_dir_p1_w0_d2  방향 2
        .dbyt $611E                      ; 6108  -> pl_anim_legs_by_dir_p1_w0_d1  방향 3
        .dbyt $6112                      ; 610A  -> pl_anim_legs_by_dir_p1_w0_d0  방향 4
        .dbyt $612A                      ; 610C  -> pl_anim_legs_by_dir_p1_w0_d2  방향 5
        .dbyt $612A                      ; 610E  -> pl_anim_legs_by_dir_p1_w0_d2  방향 6
        .dbyt $612A                      ; 6110  -> pl_anim_legs_by_dir_p1_w0_d2  방향 7
; [pl_anim_legs_by_dir_p1_w0_d0]
        .byte $80,$60                    ; 6112  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $28,$29,$38,$06            ; 6114
        .byte $2A,$2B,$39,$86            ; 6118
        .dbyt $6030                      ; 611C  -> player_legs_run_p1_w0_loop
; [pl_anim_legs_by_dir_p1_w0_d1]
        .byte $80,$60                    ; 611E  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $34,$35,$3E,$06            ; 6120
        .byte $36,$37,$3F,$86            ; 6124
        .dbyt $6030                      ; 6128  -> player_legs_run_p1_w0_loop
; [pl_anim_legs_by_dir_p1_w0_d2]
        .byte $80,$60                    ; 612A  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $2C,$2D,$3A,$06            ; 612C
        .byte $2E,$2F,$3B,$86            ; 6130
        .dbyt $6030                      ; 6134  -> player_legs_run_p1_w0_loop
; [pl_anim_legs_by_dir_p1_w2]
        .dbyt $6146                      ; 6136  -> pl_anim_legs_by_dir_p1_w2_d0  방향 0
        .dbyt $6152                      ; 6138  -> pl_anim_legs_by_dir_p1_w2_d1  방향 1
        .dbyt $615E                      ; 613A  -> pl_anim_legs_by_dir_p1_w2_d2  방향 2
        .dbyt $6152                      ; 613C  -> pl_anim_legs_by_dir_p1_w2_d1  방향 3
        .dbyt $6146                      ; 613E  -> pl_anim_legs_by_dir_p1_w2_d0  방향 4
        .dbyt $615E                      ; 6140  -> pl_anim_legs_by_dir_p1_w2_d2  방향 5
        .dbyt $615E                      ; 6142  -> pl_anim_legs_by_dir_p1_w2_d2  방향 6
        .dbyt $615E                      ; 6144  -> pl_anim_legs_by_dir_p1_w2_d2  방향 7
; [pl_anim_legs_by_dir_p1_w2_d0]
        .byte $80,$61                    ; 6146  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $89,$8A,$8B,$06            ; 6148
        .byte $8C,$8D,$8E,$86            ; 614C
        .dbyt $604C                      ; 6150  -> player_legs_run_p1_w2_loop
; [pl_anim_legs_by_dir_p1_w2_d1]
        .byte $80,$61                    ; 6152  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $9B,$9C,$9D,$06            ; 6154
        .byte $9E,$9F,$A0,$86            ; 6158
        .dbyt $604C                      ; 615C  -> player_legs_run_p1_w2_loop
; [pl_anim_legs_by_dir_p1_w2_d2]
        .byte $80,$61                    ; 615E  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $8F,$90,$91,$06            ; 6160
        .byte $92,$93,$94,$86            ; 6164
        .dbyt $604C                      ; 6168  -> player_legs_run_p1_w2_loop
; [pl_anim_legs_by_dir_p1_w4]
        .dbyt $617A                      ; 616A  -> pl_anim_legs_by_dir_p1_w4_d0  방향 0
        .dbyt $6186                      ; 616C  -> pl_anim_legs_by_dir_p1_w4_d1  방향 1
        .dbyt $6192                      ; 616E  -> pl_anim_legs_by_dir_p1_w4_d2  방향 2
        .dbyt $6186                      ; 6170  -> pl_anim_legs_by_dir_p1_w4_d1  방향 3
        .dbyt $617A                      ; 6172  -> pl_anim_legs_by_dir_p1_w4_d0  방향 4
        .dbyt $6192                      ; 6174  -> pl_anim_legs_by_dir_p1_w4_d2  방향 5
        .dbyt $6192                      ; 6176  -> pl_anim_legs_by_dir_p1_w4_d2  방향 6
        .dbyt $6192                      ; 6178  -> pl_anim_legs_by_dir_p1_w4_d2  방향 7
; [pl_anim_legs_by_dir_p1_w4_d0]
        .byte $80,$62                    ; 617A  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $00,$01,$02,$03            ; 617C
        .byte $03,$04,$05,$83            ; 6180
        .dbyt $6068                      ; 6184  -> player_legs_run_p1_w4_loop
; [pl_anim_legs_by_dir_p1_w4_d1]
        .byte $80,$62                    ; 6186  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $12,$13,$14,$03            ; 6188
        .byte $15,$16,$17,$83            ; 618C
        .dbyt $6068                      ; 6190  -> player_legs_run_p1_w4_loop
; [pl_anim_legs_by_dir_p1_w4_d2]
        .byte $80,$62                    ; 6192  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $0C,$0D,$0E,$03            ; 6194
        .byte $0F,$10,$11,$83            ; 6198
        .dbyt $6068                      ; 619C  -> player_legs_run_p1_w4_loop

; 몸, 방향키를 누르지 않음(pl_anim_idle, 9FF2)
; [pl_anim_body_idle]
        .dbyt $61A2                      ; 619E  -> pl_anim_body_idle_p1  플레이어 1
        .dbyt $6998                      ; 61A0  -> pl_anim_body_idle_p2  플레이어 2
; [pl_anim_body_idle_p1]
        .dbyt $61A8                      ; 61A2  -> pl_anim_body_idle_p1_w0  무기 0: 소총
        .dbyt $61B0                      ; 61A4  -> pl_anim_body_idle_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $61B8                      ; 61A6  -> pl_anim_body_idle_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_body_idle_p1_w0]
        .byte $88,$10                    ; 61A8  종류 1: 부분 0만, 2프레임
        .byte $AC,$06,$A8,$FF            ; 61AA
        .dbyt $6350                      ; 61AE  -> player_body_stand_p1_w0_loop
; [pl_anim_body_idle_p1_w2]
        .byte $88,$11                    ; 61B0  종류 1: 부분 0만, 2프레임
        .byte $E8,$06,$E4,$FF            ; 61B2
        .dbyt $6356                      ; 61B6  -> player_body_stand_p1_w2_loop
; [pl_anim_body_idle_p1_w4]
        .byte $88,$11                    ; 61B8  종류 1: 부분 0만, 2프레임
        .byte $E8,$03,$E4,$FF            ; 61BA
        .dbyt $635C                      ; 61BE  -> unused_sprite_script_635a_loop

; 다리, 방향키를 누르지 않음(pl_anim_idle, 9FF8)
; [pl_anim_legs_idle]
        .dbyt $61C4                      ; 61C0  -> pl_anim_legs_idle_p1  플레이어 1
        .dbyt $69B6                      ; 61C2  -> pl_anim_legs_idle_p2  플레이어 2
; [pl_anim_legs_idle_p1]
        .dbyt $61CA                      ; 61C4  -> pl_anim_legs_idle_p1_w0  무기 0: 소총
        .dbyt $61D6                      ; 61C6  -> pl_anim_legs_idle_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $61E2                      ; 61C8  -> pl_anim_legs_idle_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_idle_p1_w0]
        .byte $88,$70                    ; 61CA  종류 7: 하반부, 부분 1-3, 2프레임
        .byte $BA,$BB,$C1,$06            ; 61CC
        .byte $B8,$B9,$C0,$FF            ; 61D0
        .dbyt $636C                      ; 61D4  -> player_legs_stand_p1_w0_loop
; [pl_anim_legs_idle_p1_w2]
        .byte $88,$71                    ; 61D6  종류 7: 하반부, 부분 1-3, 2프레임
        .byte $CC,$CD,$BE,$06            ; 61D8
        .byte $BC,$BD,$AF,$FF            ; 61DC
        .dbyt $6374                      ; 61E0  -> player_legs_stand_p1_w2_loop
; [pl_anim_legs_idle_p1_w4]
        .byte $88,$71                    ; 61E2  종류 7: 하반부, 부분 1-3, 2프레임
        .byte $EE,$EF,$E3,$03            ; 61E4
        .byte $EC,$ED,$E2,$FF            ; 61E8
        .dbyt $637C                      ; 61EC  -> player_legs_stand_p1_w4_loop

; 몸, 위만 누름(pl_anim_up, 9FDF)
; [pl_anim_body_up]
        .dbyt $61F2                      ; 61EE  -> pl_anim_body_up_p1  플레이어 1
        .dbyt $69E0                      ; 61F0  -> pl_anim_body_up_p2  플레이어 2
; [pl_anim_body_up_p1]
        .dbyt $61F8                      ; 61F2  -> pl_anim_body_up_p1_w0  무기 0: 소총
        .dbyt $6200                      ; 61F4  -> pl_anim_body_up_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6208                      ; 61F6  -> pl_anim_body_up_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_body_up_p1_w0]
        .byte $88,$10                    ; 61F8  종류 1: 부분 0만, 2프레임
        .byte $AC,$06,$A8,$86            ; 61FA
        .dbyt $638E                      ; 61FE  -> player_body_up_p1_w0_loop
; [pl_anim_body_up_p1_w2]
        .byte $88,$11                    ; 6200  종류 1: 부분 0만, 2프레임
        .byte $C8,$06,$C4,$86            ; 6202
        .dbyt $6394                      ; 6206  -> player_body_up_p1_w2_loop
; [pl_anim_body_up_p1_w4]
        .byte $88,$11                    ; 6208  종류 1: 부분 0만, 2프레임
        .byte $E8,$03,$E4,$83            ; 620A
        .dbyt $639A                      ; 620E  -> player_body_up_p1_w4_loop

; 다리, 위만 누름(pl_anim_up, 9FE5)
; [pl_anim_legs_up]
        .dbyt $6214                      ; 6210  -> pl_anim_legs_up_p1  플레이어 1
        .dbyt $69FE                      ; 6212  -> pl_anim_legs_up_p2  플레이어 2
; [pl_anim_legs_up_p1]
        .dbyt $621A                      ; 6214  -> pl_anim_legs_up_p1_w0  무기 0: 소총
        .dbyt $6226                      ; 6216  -> pl_anim_legs_up_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6232                      ; 6218  -> pl_anim_legs_up_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_up_p1_w0]
        .byte $88,$40                    ; 621A  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $BE,$BF,$C3,$06            ; 621C
        .byte $BC,$BD,$C2,$86            ; 6220
        .dbyt $63AA                      ; 6224  -> player_legs_up_p1_w0_loop
; [pl_anim_legs_up_p1_w2]
        .byte $88,$41                    ; 6226  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $D0,$D1,$D3,$06            ; 6228
        .byte $CE,$CF,$D2,$86            ; 622C
        .dbyt $63B2                      ; 6230  -> player_legs_up_p1_w2_loop
; [pl_anim_legs_up_p1_w4]
        .byte $88,$41                    ; 6232  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $E0,$E1,$DF,$03            ; 6234
        .byte $DC,$DD,$DE,$83            ; 6238
        .dbyt $63BA                      ; 623C  -> player_legs_up_p1_w4_loop

; 상태 2의 온몸(pl_anim_state2, A015)
; [pl_anim_body_lying]
        .dbyt $6242                      ; 623E  -> pl_anim_body_lying_p1  플레이어 1
        .dbyt $6A28                      ; 6240  -> pl_anim_body_lying_p2  플레이어 2
; [pl_anim_body_lying_p1]
        .dbyt $6248                      ; 6242  -> pl_anim_body_lying_p1_w0  무기 0: 소총
        .dbyt $6250                      ; 6244  -> pl_anim_body_lying_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6258                      ; 6246  -> pl_anim_body_lying_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_body_lying_p1_w0]
        .byte $88,$20                    ; 6248  종류 2: 부분 3개, 1프레임
        .byte $64,$1F,$6E,$86            ; 624A
        .dbyt $60AC                      ; 624E  -> player_body_by_state_p1_lying_w0_loop
; [pl_anim_body_lying_p1_w2]
        .byte $88,$21                    ; 6250  종류 2: 부분 3개, 1프레임
        .byte $A8,$3F,$A2,$86            ; 6252
        .dbyt $60B4                      ; 6256  -> player_body_by_state_p1_lying_w2_loop
; [pl_anim_body_lying_p1_w4]
        .byte $88,$22                    ; 6258  종류 2: 부분 3개, 1프레임
        .byte $18,$3F,$20,$83            ; 625A
        .dbyt $60BC                      ; 625E  -> player_body_by_state_p1_lying_w4_loop

; 상태 3의 몸(pl_anim_state3, 9FB9)
; [pl_anim_body_water]
        .dbyt $6264                      ; 6260  -> pl_anim_body_water_p1  플레이어 1
        .dbyt $6A46                      ; 6262  -> pl_anim_body_water_p2  플레이어 2
; [pl_anim_body_water_p1]
        .dbyt $626A                      ; 6264  -> pl_anim_body_water_p1_w0  무기 0: 소총
        .dbyt $626A                      ; 6266  -> pl_anim_body_water_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $6272                      ; 6268  -> pl_anim_body_water_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_body_water_p1_w0]
        .byte $88,$10                    ; 626A  종류 1: 부분 0만, 2프레임
        .byte $B0,$06,$B4,$86            ; 626C
        .dbyt $60CA                      ; 6270  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_body_water_p1_w4]
        .byte $88,$10                    ; 6272  종류 1: 부분 0만, 2프레임
        .byte $B0,$03,$B4,$83            ; 6274
        .dbyt $60CA                      ; 6278  -> player_body_by_state_p1_water_w0_loop

; 방향에 따른 상태 3의 다리(pl_anim_state3, 9FBF)
; [pl_anim_legs_water_by_dir]
        .dbyt $627E                      ; 627A  -> pl_anim_legs_water_by_dir_p1  플레이어 1
        .dbyt $6A5C                      ; 627C  -> pl_anim_legs_water_by_dir_p2  플레이어 2
; [pl_anim_legs_water_by_dir_p1]
        .dbyt $6284                      ; 627E  -> pl_anim_legs_water_by_dir_p1_w0  무기 0: 소총
        .dbyt $62C4                      ; 6280  -> pl_anim_legs_water_by_dir_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6304                      ; 6282  -> pl_anim_legs_water_by_dir_p1_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_water_by_dir_p1_w0]
        .dbyt $6294                      ; 6284  -> pl_anim_legs_water_by_dir_p1_w0_d0  방향 0
        .dbyt $62A0                      ; 6286  -> pl_anim_legs_water_by_dir_p1_w0_d1  방향 1
        .dbyt $62AC                      ; 6288  -> pl_anim_legs_water_by_dir_p1_w0_d2  방향 2
        .dbyt $62A0                      ; 628A  -> pl_anim_legs_water_by_dir_p1_w0_d1  방향 3
        .dbyt $6294                      ; 628C  -> pl_anim_legs_water_by_dir_p1_w0_d0  방향 4
        .dbyt $62B8                      ; 628E  -> pl_anim_legs_water_by_dir_p1_w0_d5  방향 5
        .dbyt $62AC                      ; 6290  -> pl_anim_legs_water_by_dir_p1_w0_d2  방향 6
        .dbyt $62B8                      ; 6292  -> pl_anim_legs_water_by_dir_p1_w0_d5  방향 7
; [pl_anim_legs_water_by_dir_p1_w0_d0]
        .byte $80,$E0                    ; 6294  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $28,$29,$38,$06            ; 6296
        .byte $2A,$2B,$39,$86            ; 629A
        .dbyt $60CA                      ; 629E  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w0_d1]
        .byte $80,$E0                    ; 62A0  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $34,$35,$3E,$06            ; 62A2
        .byte $36,$37,$3F,$86            ; 62A6
        .dbyt $60CA                      ; 62AA  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w0_d2]
        .byte $88,$E0                    ; 62AC  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $BE,$BF,$C3,$06            ; 62AE
        .byte $BC,$BD,$C2,$86            ; 62B2
        .dbyt $60CA                      ; 62B6  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w0_d5]
        .byte $80,$E0                    ; 62B8  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $2C,$2D,$3A,$06            ; 62BA
        .byte $2E,$2F,$3B,$86            ; 62BE
        .dbyt $60CA                      ; 62C2  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w2]
        .dbyt $62D4                      ; 62C4  -> pl_anim_legs_water_by_dir_p1_w2_d0  방향 0
        .dbyt $62E0                      ; 62C6  -> pl_anim_legs_water_by_dir_p1_w2_d1  방향 1
        .dbyt $62EC                      ; 62C8  -> pl_anim_legs_water_by_dir_p1_w2_d2  방향 2
        .dbyt $62E0                      ; 62CA  -> pl_anim_legs_water_by_dir_p1_w2_d1  방향 3
        .dbyt $62D4                      ; 62CC  -> pl_anim_legs_water_by_dir_p1_w2_d0  방향 4
        .dbyt $62F8                      ; 62CE  -> pl_anim_legs_water_by_dir_p1_w2_d5  방향 5
        .dbyt $62EC                      ; 62D0  -> pl_anim_legs_water_by_dir_p1_w2_d2  방향 6
        .dbyt $62F8                      ; 62D2  -> pl_anim_legs_water_by_dir_p1_w2_d5  방향 7
; [pl_anim_legs_water_by_dir_p1_w2_d0]
        .byte $80,$E1                    ; 62D4  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $89,$8A,$8B,$06            ; 62D6
        .byte $8C,$8D,$8E,$86            ; 62DA
        .dbyt $60CA                      ; 62DE  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w2_d1]
        .byte $80,$E1                    ; 62E0  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $9B,$9C,$9D,$06            ; 62E2
        .byte $9E,$9F,$A0,$86            ; 62E6
        .dbyt $60CA                      ; 62EA  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w2_d2]
        .byte $88,$E1                    ; 62EC  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $D0,$D1,$D3,$06            ; 62EE
        .byte $CE,$CF,$D2,$86            ; 62F2
        .dbyt $60CA                      ; 62F6  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w2_d5]
        .byte $80,$E1                    ; 62F8  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $8F,$90,$91,$06            ; 62FA
        .byte $92,$93,$94,$86            ; 62FE
        .dbyt $60CA                      ; 6302  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w4]
        .dbyt $6314                      ; 6304  -> pl_anim_legs_water_by_dir_p1_w4_d0  방향 0
        .dbyt $6320                      ; 6306  -> pl_anim_legs_water_by_dir_p1_w4_d1  방향 1
        .dbyt $632C                      ; 6308  -> pl_anim_legs_water_by_dir_p1_w4_d2  방향 2
        .dbyt $6320                      ; 630A  -> pl_anim_legs_water_by_dir_p1_w4_d1  방향 3
        .dbyt $6314                      ; 630C  -> pl_anim_legs_water_by_dir_p1_w4_d0  방향 4
        .dbyt $6338                      ; 630E  -> pl_anim_legs_water_by_dir_p1_w4_d5  방향 5
        .dbyt $632C                      ; 6310  -> pl_anim_legs_water_by_dir_p1_w4_d2  방향 6
        .dbyt $6338                      ; 6312  -> pl_anim_legs_water_by_dir_p1_w4_d5  방향 7
; [pl_anim_legs_water_by_dir_p1_w4_d0]
        .byte $80,$E2                    ; 6314  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $00,$01,$02,$03            ; 6316
        .byte $03,$04,$05,$83            ; 631A
        .dbyt $60CA                      ; 631E  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w4_d1]
        .byte $80,$E2                    ; 6320  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $12,$13,$14,$03            ; 6322
        .byte $15,$16,$17,$83            ; 6326
        .dbyt $60CA                      ; 632A  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w4_d2]
        .byte $88,$E1                    ; 632C  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $E0,$E1,$DF,$03            ; 632E
        .byte $DC,$DD,$DE,$83            ; 6332
        .dbyt $60CA                      ; 6336  -> player_body_by_state_p1_water_w0_loop
; [pl_anim_legs_water_by_dir_p1_w4_d5]
        .byte $80,$E2                    ; 6338  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $0C,$0D,$0E,$03            ; 633A
        .byte $0F,$10,$11,$83            ; 633E
        .dbyt $60CA                      ; 6342  -> player_body_by_state_p1_water_w0_loop

; 몸, 서 있음(player_stop 등)
; [player_body_stand]
        .dbyt $6348                      ; 6344  -> player_body_stand_p1  플레이어 1
        .dbyt $6B22                      ; 6346  -> player_body_stand_p2  플레이어 2
; [player_body_stand_p1]
        .dbyt $634E                      ; 6348  -> player_body_stand_p1_w0  무기 0: 소총
        .dbyt $6354                      ; 634A  -> player_body_stand_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $634E                      ; 634C  -> player_body_stand_p1_w0  무기 4: 기관총, 파이어
; [player_body_stand_p1_w0]
        .byte $88,$10                    ; 634E  종류 1: 부분 0만, 1프레임
; [player_body_stand_p1_w0_loop]
        .byte $A8,$FF                    ; 6350
        .dbyt $6350                      ; 6352  -> player_body_stand_p1_w0_loop
; [player_body_stand_p1_w2]
        .byte $88,$11                    ; 6354  종류 1: 부분 0만, 1프레임
; [player_body_stand_p1_w2_loop]
        .byte $E4,$FF                    ; 6356
        .dbyt $6356                      ; 6358  -> player_body_stand_p1_w2_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_635a]
        .byte $88,$11                    ; 635A  종류 1: 부분 0만, 1프레임
; [unused_sprite_script_635a_loop]
        .byte $E4,$FF                    ; 635C
        .dbyt $635C                      ; 635E  -> unused_sprite_script_635a_loop

; 다리, 서 있음
; [player_legs_stand]
        .dbyt $6364                      ; 6360  -> player_legs_stand_p1  플레이어 1
        .dbyt $6B3A                      ; 6362  -> player_legs_stand_p2  플레이어 2
; [player_legs_stand_p1]
        .dbyt $636A                      ; 6364  -> player_legs_stand_p1_w0  무기 0: 소총
        .dbyt $6372                      ; 6366  -> player_legs_stand_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $637A                      ; 6368  -> player_legs_stand_p1_w4  무기 4: 기관총, 파이어
; [player_legs_stand_p1_w0]
        .byte $88,$70                    ; 636A  종류 7: 하반부, 부분 1-3, 1프레임
; [player_legs_stand_p1_w0_loop]
        .byte $B8,$B9,$C0,$FF            ; 636C
        .dbyt $636C                      ; 6370  -> player_legs_stand_p1_w0_loop
; [player_legs_stand_p1_w2]
        .byte $88,$71                    ; 6372  종류 7: 하반부, 부분 1-3, 1프레임
; [player_legs_stand_p1_w2_loop]
        .byte $BC,$BD,$AF,$FF            ; 6374
        .dbyt $6374                      ; 6378  -> player_legs_stand_p1_w2_loop
; [player_legs_stand_p1_w4]
        .byte $88,$71                    ; 637A  종류 7: 하반부, 부분 1-3, 1프레임
; [player_legs_stand_p1_w4_loop]
        .byte $EC,$ED,$E2,$FF            ; 637C
        .dbyt $637C                      ; 6380  -> player_legs_stand_p1_w4_loop

; 몸, 총을 위로(player_st_stand, 8DE2)
; [player_body_up]
        .dbyt $6386                      ; 6382  -> player_body_up_p1  플레이어 1
        .dbyt $6B58                      ; 6384  -> player_body_up_p2  플레이어 2
; [player_body_up_p1]
        .dbyt $638C                      ; 6386  -> player_body_up_p1_w0  무기 0: 소총
        .dbyt $6392                      ; 6388  -> player_body_up_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6398                      ; 638A  -> player_body_up_p1_w4  무기 4: 기관총, 파이어
; [player_body_up_p1_w0]
        .byte $88,$10                    ; 638C  종류 1: 부분 0만, 1프레임
; [player_body_up_p1_w0_loop]
        .byte $A8,$FF                    ; 638E
        .dbyt $638E                      ; 6390  -> player_body_up_p1_w0_loop
; [player_body_up_p1_w2]
        .byte $88,$11                    ; 6392  종류 1: 부분 0만, 1프레임
; [player_body_up_p1_w2_loop]
        .byte $C4,$FF                    ; 6394
        .dbyt $6394                      ; 6396  -> player_body_up_p1_w2_loop
; [player_body_up_p1_w4]
        .byte $88,$11                    ; 6398  종류 1: 부분 0만, 1프레임
; [player_body_up_p1_w4_loop]
        .byte $E4,$FF                    ; 639A
        .dbyt $639A                      ; 639C  -> player_body_up_p1_w4_loop

; 다리, 서 있음, 총을 위로(8DE8)
; [player_legs_up]
        .dbyt $63A2                      ; 639E  -> player_legs_up_p1  플레이어 1
        .dbyt $6B70                      ; 63A0  -> player_legs_up_p2  플레이어 2
; [player_legs_up_p1]
        .dbyt $63A8                      ; 63A2  -> player_legs_up_p1_w0  무기 0: 소총
        .dbyt $63B0                      ; 63A4  -> player_legs_up_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $63B8                      ; 63A6  -> player_legs_up_p1_w4  무기 4: 기관총, 파이어
; [player_legs_up_p1_w0]
        .byte $88,$40                    ; 63A8  종류 4: 하반부, 부분 1-3, 1프레임
; [player_legs_up_p1_w0_loop]
        .byte $BC,$BD,$C2,$FF            ; 63AA
        .dbyt $63AA                      ; 63AE  -> player_legs_up_p1_w0_loop
; [player_legs_up_p1_w2]
        .byte $88,$41                    ; 63B0  종류 4: 하반부, 부분 1-3, 1프레임
; [player_legs_up_p1_w2_loop]
        .byte $CE,$CF,$D2,$FF            ; 63B2
        .dbyt $63B2                      ; 63B6  -> player_legs_up_p1_w2_loop
; [player_legs_up_p1_w4]
        .byte $88,$41                    ; 63B8  종류 4: 하반부, 부분 1-3, 1프레임
; [player_legs_up_p1_w4_loop]
        .byte $DC,$DD,$DE,$FF            ; 63BA
        .dbyt $63BA                      ; 63BE  -> player_legs_up_p1_w4_loop

; 죽음, 옆에서 본 모습(dying_start, 9458)
; [player_dying_side]
        .dbyt $63C4                      ; 63C0  -> player_dying_side_p1  플레이어 1
        .dbyt $6B8E                      ; 63C2  -> player_dying_side_p2  플레이어 2
; [player_dying_side_p1]
        .dbyt $63CA                      ; 63C4  -> player_dying_side_p1_w0  무기 0: 소총
        .dbyt $63CA                      ; 63C6  -> player_dying_side_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $63CA                      ; 63C8  -> player_dying_side_p1_w0  무기 4: 기관총, 파이어
; [player_dying_side_p1_w0]
        .byte $88,$A3                    ; 63CA  종류 A: 부분 4개, 10프레임, 포인터 없음
        .byte $00,$40,$41,$3E,$05        ; 63CC
        .byte $04,$3E,$3E,$3E,$05        ; 63D1
        .byte $08,$3E,$3E,$3E,$05        ; 63D6
        .byte $0C,$3E,$3E,$3E,$05        ; 63DB
        .byte $10,$3E,$3E,$3E,$05        ; 63E0
        .byte $14,$3E,$3E,$3E,$05        ; 63E5
        .byte $18,$3E,$3E,$3E,$05        ; 63EA
        .byte $1C,$3E,$3E,$3E,$05        ; 63EF
        .byte $08,$3E,$3E,$3E,$05        ; 63F4
        .byte $20,$3E,$3E,$42,$FF        ; 63F9

; 가라앉음 (dying_water, 9525)
; [player_dying_water]
        .dbyt $6402                      ; 63FE  -> player_dying_water_p1  플레이어 1
        .dbyt $6BC3                      ; 6400  -> player_dying_water_p2  플레이어 2
; [player_dying_water_p1]
        .dbyt $6408                      ; 6402  -> player_dying_water_p1_w0  무기 0: 소총
        .dbyt $6408                      ; 6404  -> player_dying_water_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $6408                      ; 6406  -> player_dying_water_p1_w0  무기 4: 기관총, 파이어
; [player_dying_water_p1_w0]
        .byte $88,$A3                    ; 6408  종류 A: 부분 4개, 7프레임, 포인터 없음
        .byte $24,$3E,$3E,$43,$08        ; 640A
        .byte $28,$3E,$3E,$44,$08        ; 640F
        .byte $2C,$3E,$3E,$45,$08        ; 6414
        .byte $30,$3E,$3E,$46,$08        ; 6419
        .byte $34,$3E,$3E,$3E,$08        ; 641E
        .byte $38,$3E,$3E,$3E,$08        ; 6423
        .byte $3C,$3E,$3E,$3E,$FF        ; 6428

; 점프 애니메이션(player_fall 8F5A, player_water_nop 900D)
; [player_body_jump]
        .dbyt $6431                      ; 642D  -> player_body_jump_p1  플레이어 1
        .dbyt $6BE9                      ; 642F  -> player_body_jump_p2  플레이어 2
; [player_body_jump_p1]
        .dbyt $6437                      ; 6431  -> player_body_jump_p1_w0  무기 0: 소총
        .dbyt $643E                      ; 6433  -> player_body_jump_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6445                      ; 6435  -> player_body_jump_p1_w4  무기 4: 기관총, 파이어
; [player_body_jump_p1_w0]
        .byte $88,$90                    ; 6437  종류 9: 부분 4개, 1프레임, 포인터 없음
        .byte $70,$78,$79,$7A,$FF        ; 6439
; [player_body_jump_p1_w2]
        .byte $88,$91                    ; 643E  종류 9: 부분 4개, 1프레임, 포인터 없음
        .byte $B4,$AC,$AD,$A3,$FF        ; 6440
; [player_body_jump_p1_w4]
        .byte $88,$92                    ; 6445  종류 9: 부분 4개, 1프레임, 포인터 없음
        .byte $24,$22,$23,$28,$FF        ; 6447

; 착지 그림(player_landed, 8F8A)
; [player_landing]
        .dbyt $6450                      ; 644C  -> player_landing_p1  플레이어 1
        .dbyt $6C04                      ; 644E  -> player_landing_p2  플레이어 2
; [player_landing_p1]
        .dbyt $6456                      ; 6450  -> player_landing_p1_w0  무기 0: 소총
        .dbyt $645F                      ; 6452  -> player_landing_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6468                      ; 6454  -> player_landing_p1_w4  무기 4: 기관총, 파이어
; [player_landing_p1_w0]
        .byte $88,$90                    ; 6456  종류 9: 부분 4개, 1프레임
        .byte $74,$7B,$1F,$1F,$83        ; 6458
        .dbyt $6016                      ; 645D  -> player_body_by_state_p1_stand_w0_loop
; [player_landing_p1_w2]
        .byte $88,$91                    ; 645F  종류 9: 부분 4개, 1프레임
        .byte $B0,$AE,$3F,$3F,$83        ; 6461
        .dbyt $6016                      ; 6466  -> player_body_by_state_p1_stand_w0_loop
; [player_landing_p1_w4]
        .byte $88,$92                    ; 6468  종류 9: 부분 4개, 1프레임
        .byte $2C,$29,$3F,$3F,$83        ; 646A
        .dbyt $6016                      ; 646F  -> player_body_by_state_p1_stand_w0_loop

; 물에 떨어짐(player_enter_water, 8FF3)
; [player_splash]
        .dbyt $6475                      ; 6471  -> player_splash_p1  플레이어 1
        .dbyt $6C25                      ; 6473  -> player_splash_p2  플레이어 2
; [player_splash_p1]
        .dbyt $647B                      ; 6475  -> player_splash_p1_w0  무기 0: 소총
        .dbyt $647B                      ; 6477  -> player_splash_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $647B                      ; 6479  -> player_splash_p1_w0  무기 4: 기관총, 파이어
; [player_splash_p1_w0]
        .byte $88,$90                    ; 647B  종류 9: 부분 4개, 2프레임
        .byte $C4,$1F,$CC,$1F,$06        ; 647D
        .byte $C8,$1F,$1F,$1F,$86        ; 6482
        .dbyt $60CA                      ; 6487  -> player_body_by_state_p1_water_w0_loop

; 물에서 올라옴(player_leave_water, 8FC2)
; [player_climb_out]
        .dbyt $648D                      ; 6489  -> player_climb_out_p1  플레이어 1
        .dbyt $6C55                      ; 648B  -> player_climb_out_p2  플레이어 2
; [player_climb_out_p1]
        .dbyt $6493                      ; 648D  -> player_climb_out_p1_w0  무기 0: 소총
        .dbyt $6493                      ; 648F  -> player_climb_out_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $6493                      ; 6491  -> player_climb_out_p1_w0  무기 4: 기관총, 파이어
; [player_climb_out_p1_w0]
        .byte $88,$81                    ; 6493  종류 8: 부분 4개, 5프레임
        .byte $28,$3F,$3F,$3F,$06        ; 6495
        .byte $2C,$3F,$3F,$3F,$06        ; 649A
        .byte $30,$3F,$3F,$3F,$06        ; 649F
        .byte $34,$3F,$3F,$3F,$06        ; 64A4
        .byte $38,$40,$41,$3F,$86        ; 64A9
        .dbyt $6016                      ; 64AE  -> player_body_by_state_p1_stand_w0_loop

; 잠수 (player_st_water, 8C66)
; [player_dive]
        .dbyt $64B4                      ; 64B0  -> player_dive_p1  플레이어 1
        .dbyt $6C78                      ; 64B2  -> player_dive_p2  플레이어 2
; [player_dive_p1]
        .dbyt $64BA                      ; 64B4  -> player_dive_p1_w0  무기 0: 소총
        .dbyt $64BA                      ; 64B6  -> player_dive_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $64BA                      ; 64B8  -> player_dive_p1_w0  무기 4: 기관총, 파이어
; [player_dive_p1_w0]
        .byte $88,$81                    ; 64BA  종류 8: 부분 4개, 2프레임
        .byte $18,$3F,$3F,$3F,$06        ; 64BC
        .byte $1C,$3F,$3F,$3F,$86        ; 64C1
        .dbyt $60F2                      ; 64C6  -> player_body_by_state_p1_dive_w0_loop

; 통로 스테이지의 몸 스크립트; 인덱스는 player_body_by_state 와 같고 상태 0-2만. 98E3 에서 읽음
; [corridor_body_by_state]
        .dbyt $64CC                      ; 64C8  -> corridor_body_by_state_p1  플레이어 1
        .dbyt $6C8C                      ; 64CA  -> corridor_body_by_state_p2  플레이어 2
; [corridor_body_by_state_p1]
        .dbyt $64D2                      ; 64CC  -> corridor_body_by_state_p1_stand  상태 0: 서 있음
        .dbyt $6082                      ; 64CE  -> player_body_by_state_p1_air  상태 1: 공중
        .dbyt $6564                      ; 64D0  -> corridor_body_by_state_p1_lying  상태 2: 엎드림
; [corridor_body_by_state_p1_stand]
        .dbyt $64D8                      ; 64D2  -> corridor_body_by_state_p1_stand_w0  무기 0: 소총
        .dbyt $64D8                      ; 64D4  -> corridor_body_by_state_p1_stand_w0  무기 2: 레이저, 스프레드
        .dbyt $64D8                      ; 64D6  -> corridor_body_by_state_p1_stand_w0  무기 4: 기관총, 파이어
; [corridor_body_by_state_p1_stand_w0]
        .byte $88,$13                    ; 64D8  종류 1: 부분 0만, 6프레임
; [corridor_body_by_state_p1_stand_w0_loop]
        .byte $74,$06,$78,$06,$7C,$06,$80,$06 ; 64DA
        .byte $84,$06,$88,$86            ; 64E2
        .dbyt $64DA                      ; 64E6  -> corridor_body_by_state_p1_stand_w0_loop

; 몸, 다음 방으로 걸어감(player_corridor, 966F)
; [corridor_body_walk_away]
        .dbyt $64EC                      ; 64E8  -> corridor_body_walk_away_p1  플레이어 1
        .dbyt $6CA8                      ; 64EA  -> corridor_body_walk_away_p2  플레이어 2
; [corridor_body_walk_away_p1]
        .dbyt $64F2                      ; 64EC  -> corridor_body_walk_away_p1_w0  무기 0: 소총
        .dbyt $64F2                      ; 64EE  -> corridor_body_walk_away_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $64F2                      ; 64F0  -> corridor_body_walk_away_p1_w0  무기 4: 기관총, 파이어
; [corridor_body_walk_away_p1_w0]
        .byte $88,$13                    ; 64F2  종류 1: 부분 0만, 6프레임
; [corridor_body_walk_away_p1_w0_loop]
        .byte $48,$06,$4C,$06,$50,$06,$54,$06 ; 64F4
        .byte $58,$06,$5C,$86            ; 64FC
        .dbyt $64F4                      ; 6500  -> corridor_body_walk_away_p1_w0_loop

; 다리, 다음 방으로 걸어감(player_corridor, 9675)
; [corridor_legs_walk_away]
        .dbyt $6506                      ; 6502  -> corridor_legs_walk_away_p1  플레이어 1
        .dbyt $6CBE                      ; 6504  -> corridor_legs_walk_away_p2  플레이어 2
; [corridor_legs_walk_away_p1]
        .dbyt $650C                      ; 6506  -> corridor_legs_walk_away_p1_w0  무기 0: 소총
        .dbyt $6528                      ; 6508  -> corridor_legs_walk_away_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $6544                      ; 650A  -> corridor_legs_walk_away_p1_w4  무기 4: 기관총, 파이어
; [corridor_legs_walk_away_p1_w0]
        .byte $88,$43                    ; 650C  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $8C,$8D,$98,$06            ; 650E
        .byte $8E,$8F,$99,$06            ; 6512
        .byte $90,$91,$9A,$06            ; 6516
        .byte $92,$93,$9B,$06            ; 651A
        .byte $94,$95,$9C,$06            ; 651E
        .byte $96,$97,$9D,$86            ; 6522
        .dbyt $660C                      ; 6526  -> player_stand_back_p1_w0_loop
; [corridor_legs_walk_away_p1_w2]
        .byte $88,$43                    ; 6528  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $9E,$9F,$AA,$06            ; 652A
        .byte $A0,$A1,$AB,$06            ; 652E
        .byte $A2,$A3,$AC,$06            ; 6532
        .byte $A4,$A5,$AD,$06            ; 6536
        .byte $A6,$A7,$AE,$06            ; 653A
        .byte $A8,$A9,$AF,$86            ; 653E
        .dbyt $6614                      ; 6542  -> player_stand_back_p1_w2_loop
; [corridor_legs_walk_away_p1_w4]
        .byte $88,$43                    ; 6544  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $60,$61,$6C,$06            ; 6546
        .byte $62,$63,$6D,$06            ; 654A
        .byte $64,$65,$6E,$06            ; 654E
        .byte $66,$67,$6F,$06            ; 6552
        .byte $68,$69,$70,$06            ; 6556
        .byte $6A,$6B,$71,$86            ; 655A
        .dbyt $661C                      ; 655E  -> player_stand_back_p1_w4_loop

; 엎드림, 뒤에서 본 모습(player_lie_down, 8CEF)
; [player_lying_back]
        .dbyt $6564                      ; 6560  -> corridor_body_by_state_p1_lying  플레이어 1
        .dbyt $6D18                      ; 6562  -> corridor_body_by_state_p2_lying  플레이어 2
; [corridor_body_by_state_p1_lying]
        .dbyt $656A                      ; 6564  -> corridor_body_by_state_p1_lying_w0  무기 0: 소총
        .dbyt $6572                      ; 6566  -> corridor_body_by_state_p1_lying_w2  무기 2: 레이저, 스프레드
        .dbyt $657A                      ; 6568  -> corridor_body_by_state_p1_lying_w4  무기 4: 기관총, 파이어
; [corridor_body_by_state_p1_lying_w0]
        .byte $88,$02                    ; 656A  종류 0: 부분 3개, 1프레임
; [corridor_body_by_state_p1_lying_w0_loop]
        .byte $84,$3F,$3F,$FF            ; 656C
        .dbyt $656C                      ; 6570  -> corridor_body_by_state_p1_lying_w0_loop
; [corridor_body_by_state_p1_lying_w2]
        .byte $88,$02                    ; 6572  종류 0: 부분 3개, 1프레임
; [corridor_body_by_state_p1_lying_w2_loop]
        .byte $94,$3F,$3F,$FF            ; 6574
        .dbyt $6574                      ; 6578  -> corridor_body_by_state_p1_lying_w2_loop
; [corridor_body_by_state_p1_lying_w4]
        .byte $88,$02                    ; 657A  종류 0: 부분 3개, 1프레임
; [corridor_body_by_state_p1_lying_w4_loop]
        .byte $8C,$3F,$3F,$FF            ; 657C
        .dbyt $657C                      ; 6580  -> corridor_body_by_state_p1_lying_w4_loop

; 다리, 통로에서 달리며 발사(corridor_pose_stand, 9ADD)
; [corridor_legs_run_fire]
        .dbyt $6586                      ; 6582  -> corridor_legs_run_fire_p1  플레이어 1
        .dbyt $6D36                      ; 6584  -> corridor_legs_run_fire_p2  플레이어 2
; [corridor_legs_run_fire_p1]
        .dbyt $658C                      ; 6586  -> corridor_legs_run_fire_p1_w0  무기 0: 소총
        .dbyt $6598                      ; 6588  -> corridor_legs_run_fire_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $65A4                      ; 658A  -> corridor_legs_run_fire_p1_w4  무기 4: 기관총, 파이어
; [corridor_legs_run_fire_p1_w0]
        .byte $80,$42                    ; 658C  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $60,$61,$64,$06            ; 658E
        .byte $62,$63,$65,$86            ; 6592
        .dbyt $6030                      ; 6596  -> player_legs_run_p1_w0_loop
; [corridor_legs_run_fire_p1_w2]
        .byte $80,$42                    ; 6598  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $70,$71,$6C,$06            ; 659A
        .byte $72,$73,$6D,$86            ; 659E
        .dbyt $604C                      ; 65A2  -> player_legs_run_p1_w2_loop
; [corridor_legs_run_fire_p1_w4]
        .byte $80,$42                    ; 65A4  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $68,$69,$66,$03            ; 65A6
        .byte $6A,$6B,$67,$83            ; 65AA
        .dbyt $6068                      ; 65AE  -> player_legs_run_p1_w4_loop

; 통로에서 서서 발사(9AE6); A001 도
; [corridor_stand_fire]
        .dbyt $65B4                      ; 65B0  -> corridor_stand_fire_p1  플레이어 1
        .dbyt $6D60                      ; 65B2  -> corridor_stand_fire_p2  플레이어 2
; [corridor_stand_fire_p1]
        .dbyt $65BA                      ; 65B4  -> corridor_stand_fire_p1_w0  무기 0: 소총
        .dbyt $65C6                      ; 65B6  -> corridor_stand_fire_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $65D2                      ; 65B8  -> corridor_stand_fire_p1_w4  무기 4: 기관총, 파이어
; [corridor_stand_fire_p1_w0]
        .byte $88,$02                    ; 65BA  종류 0: 부분 3개, 2프레임
        .byte $4C,$45,$46,$06            ; 65BC
        .byte $48,$43,$44,$FF            ; 65C0
        .dbyt $660C                      ; 65C4  -> player_stand_back_p1_w0_loop
; [corridor_stand_fire_p1_w2]
        .byte $88,$02                    ; 65C6  종류 0: 부분 3개, 2프레임
        .byte $54,$5E,$5F,$06            ; 65C8
        .byte $50,$5C,$5D,$FF            ; 65CC
        .dbyt $6614                      ; 65D0  -> player_stand_back_p1_w2_loop
; [corridor_stand_fire_p1_w4]
        .byte $88,$02                    ; 65D2  종류 0: 부분 3개, 2프레임
        .byte $54,$5A,$5B,$03            ; 65D4
        .byte $50,$58,$59,$FF            ; 65D8
        .dbyt $661C                      ; 65DC  -> player_stand_back_p1_w4_loop

; 통로에서 엎드려 발사(corridor_pose_lying, 9AEF); A025 도
; [corridor_lying_fire]
        .dbyt $65E2                      ; 65DE  -> corridor_lying_fire_p1  플레이어 1
        .dbyt $6D8A                      ; 65E0  -> corridor_lying_fire_p2  플레이어 2
; [corridor_lying_fire_p1]
        .dbyt $65E8                      ; 65E2  -> corridor_lying_fire_p1_w0  무기 0: 소총
        .dbyt $65F0                      ; 65E4  -> corridor_lying_fire_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $65F8                      ; 65E6  -> corridor_lying_fire_p1_w4  무기 4: 기관총, 파이어
; [corridor_lying_fire_p1_w0]
        .byte $88,$02                    ; 65E8  종류 0: 부분 3개, 1프레임
        .byte $88,$D3,$D4,$FF            ; 65EA
        .dbyt $656C                      ; 65EE  -> corridor_body_by_state_p1_lying_w0_loop
; [corridor_lying_fire_p1_w2]
        .byte $88,$02                    ; 65F0  종류 0: 부분 3개, 1프레임
        .byte $98,$3F,$3F,$FF            ; 65F2
        .dbyt $6574                      ; 65F6  -> corridor_body_by_state_p1_lying_w2_loop
; [corridor_lying_fire_p1_w4]
        .byte $88,$02                    ; 65F8  종류 0: 부분 3개, 1프레임
        .byte $90,$D5,$D6,$FF            ; 65FA
        .dbyt $657C                      ; 65FE  -> corridor_body_by_state_p1_lying_w4_loop

; 서 있음, 뒤에서 본 모습(player_stop 등)
; [player_stand_back]
        .dbyt $6604                      ; 6600  -> player_stand_back_p1  플레이어 1
        .dbyt $6DA8                      ; 6602  -> player_stand_back_p2  플레이어 2
; [player_stand_back_p1]
        .dbyt $660A                      ; 6604  -> player_stand_back_p1_w0  무기 0: 소총
        .dbyt $6612                      ; 6606  -> player_stand_back_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $661A                      ; 6608  -> player_stand_back_p1_w4  무기 4: 기관총, 파이어
; [player_stand_back_p1_w0]
        .byte $88,$02                    ; 660A  종류 0: 부분 3개, 1프레임
; [player_stand_back_p1_w0_loop]
        .byte $48,$43,$44,$FF            ; 660C
        .dbyt $660C                      ; 6610  -> player_stand_back_p1_w0_loop
; [player_stand_back_p1_w2]
        .byte $88,$02                    ; 6612  종류 0: 부분 3개, 1프레임
; [player_stand_back_p1_w2_loop]
        .byte $50,$5C,$5D,$FF            ; 6614
        .dbyt $6614                      ; 6618  -> player_stand_back_p1_w2_loop
; [player_stand_back_p1_w4]
        .byte $88,$02                    ; 661A  종류 0: 부분 3개, 1프레임
; [player_stand_back_p1_w4_loop]
        .byte $50,$58,$59,$FF            ; 661C
        .dbyt $661C                      ; 6620  -> player_stand_back_p1_w4_loop

; 죽음, 뒤에서 본 모습(dying_start, 9461)
; [player_dying_back]
        .dbyt $6626                      ; 6622  -> player_dying_back_p1  플레이어 1
        .dbyt $6DC6                      ; 6624  -> player_dying_back_p2  플레이어 2
; [player_dying_back_p1]
        .dbyt $662C                      ; 6626  -> player_dying_back_p1_w0  무기 0: 소총
        .dbyt $662C                      ; 6628  -> player_dying_back_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $662C                      ; 662A  -> player_dying_back_p1_w0  무기 4: 기관총, 파이어
; [player_dying_back_p1_w0]
        .byte $88,$02                    ; 662C  종류 0: 부분 3개, 8프레임, 포인터 없음
        .byte $9C,$BC,$BD,$08            ; 662E
        .byte $A0,$BE,$BF,$08            ; 6632
        .byte $A4,$3F,$3F,$08            ; 6636
        .byte $A8,$3F,$3F,$08            ; 663A
        .byte $AC,$2A,$2B,$08            ; 663E
        .byte $B0,$3F,$47,$08            ; 6642
        .byte $B4,$3F,$3F,$08            ; 6646
        .byte $B8,$3F,$3F,$FF            ; 664A

; 감전(corridor_up, 97C9)
; [player_shock]
        .dbyt $6652                      ; 664E  -> player_shock_p1  플레이어 1
        .dbyt $6DEE                      ; 6650  -> player_shock_p2  플레이어 2
; [player_shock_p1]
        .dbyt $6658                      ; 6652  -> player_shock_p1_w0  무기 0: 소총
        .dbyt $6658                      ; 6654  -> player_shock_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $6658                      ; 6656  -> player_shock_p1_w0  무기 4: 기관총, 파이어
; [player_shock_p1_w0]
        .byte $88,$03                    ; 6658  종류 0: 부분 3개, 3프레임
; [player_shock_p1_w0_loop]
        .byte $E0,$EC,$ED,$06            ; 665A
        .byte $E4,$EE,$EF,$06            ; 665E
        .byte $E8,$F0,$F1,$86            ; 6662
        .dbyt $665A                      ; 6666  -> player_shock_p1_w0_loop

; 몸, 통로 스테이지 끝에서 걸어 나감(stage_end_walk_away, 9C0D)
; [stage_end_body_walk_away]
        .dbyt $666C                      ; 6668  -> stage_end_body_walk_away_p1  플레이어 1
        .dbyt $6E04                      ; 666A  -> stage_end_body_walk_away_p2  플레이어 2
; [stage_end_body_walk_away_p1]
        .dbyt $6672                      ; 666C  -> stage_end_body_walk_away_p1_w0  무기 0: 소총
        .dbyt $6672                      ; 666E  -> stage_end_body_walk_away_p1_w0  무기 2: 레이저, 스프레드
        .dbyt $6672                      ; 6670  -> stage_end_body_walk_away_p1_w0  무기 4: 기관총, 파이어
; [stage_end_body_walk_away_p1_w0]
        .byte $88,$13                    ; 6672  종류 1: 부분 0만, 6프레임
        .byte $48,$0B,$4C,$0B,$50,$0B,$54,$0B ; 6674
        .byte $58,$0B,$5C,$8B            ; 667C
        .dbyt $66E2                      ; 6680  -> unused_sprite_script_66e0_loop

; 그 다리(9C13)
; [stage_end_legs_walk_away]
        .dbyt $6686                      ; 6682  -> stage_end_legs_walk_away_p1  플레이어 1
        .dbyt $6E1A                      ; 6684  -> stage_end_legs_walk_away_p2  플레이어 2
; [stage_end_legs_walk_away_p1]
        .dbyt $668C                      ; 6686  -> stage_end_legs_walk_away_p1_w0  무기 0: 소총
        .dbyt $66A8                      ; 6688  -> stage_end_legs_walk_away_p1_w2  무기 2: 레이저, 스프레드
        .dbyt $66C4                      ; 668A  -> stage_end_legs_walk_away_p1_w4  무기 4: 기관총, 파이어
; [stage_end_legs_walk_away_p1_w0]
        .byte $88,$43                    ; 668C  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $8C,$8D,$98,$0B            ; 668E
        .byte $8E,$8F,$99,$0B            ; 6692
        .byte $90,$91,$9A,$0B            ; 6696
        .byte $92,$93,$9B,$0B            ; 669A
        .byte $94,$95,$9C,$0B            ; 669E
        .byte $96,$97,$9D,$8B            ; 66A2
        .dbyt $66E2                      ; 66A6  -> unused_sprite_script_66e0_loop
; [stage_end_legs_walk_away_p1_w2]
        .byte $88,$43                    ; 66A8  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $9E,$9F,$AA,$0B            ; 66AA
        .byte $A0,$A1,$AB,$0B            ; 66AE
        .byte $A2,$A3,$AC,$0B            ; 66B2
        .byte $A4,$A5,$AD,$0B            ; 66B6
        .byte $A6,$A7,$AE,$0B            ; 66BA
        .byte $A8,$A9,$AF,$8B            ; 66BE
        .dbyt $66E2                      ; 66C2  -> unused_sprite_script_66e0_loop
; [stage_end_legs_walk_away_p1_w4]
        .byte $88,$43                    ; 66C4  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $60,$61,$6C,$0B            ; 66C6
        .byte $62,$63,$6D,$0B            ; 66CA
        .byte $64,$65,$6E,$0B            ; 66CE
        .byte $66,$67,$6F,$0B            ; 66D2
        .byte $68,$69,$70,$0B            ; 66D6
        .byte $6A,$6B,$71,$8B            ; 66DA
        .dbyt $66E2                      ; 66DE  -> unused_sprite_script_66e0_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_66e0]
        .byte $C8,$80                    ; 66E0  종류 8: 부분 4개, 4프레임, 포인터 없음
; [unused_sprite_script_66e0_loop]
        .byte $00,$18,$19,$8E,$0B        ; 66E2
        .byte $04,$8E,$8E,$8E,$0A        ; 66E7
        .byte $08,$8E,$8E,$8E,$09        ; 66EC
        .byte $0C,$8E,$8E,$8E,$FF        ; 66F1

; 플레이어 탄 그림: 인덱스 = 방향 -3의 b0-3; 가리키는 것은 모두 끝나지 않는 한 프레임짜리 스크립트(shot_set_picture, bA:7662 가 읽음).
; 레이저, 첫 조각, 보통 스테이지(shoot_laser, 9EEF)
; [pshot_laser_pics]
        .dbyt $6700                      ; 66F6  -> pshot_laser_pic_0  방향 0
        .dbyt $670C                      ; 66F8  -> pshot_laser_pic_1  방향 1
        .dbyt $6708                      ; 66FA  -> pshot_laser_pic_2  방향 2
        .dbyt $6704                      ; 66FC  -> pshot_laser_pic_3  방향 3
        .dbyt $6710                      ; 66FE  -> pshot_laser_pic_4  방향 4
; [pshot_laser_pic_0]
        .byte $80,$C1                    ; 6700  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6A,$FF                    ; 6702
; [pshot_laser_pic_3]
        .byte $80,$C1                    ; 6704  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $70,$FF                    ; 6706
; [pshot_laser_pic_2]
        .byte $80,$C1                    ; 6708  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $54,$FF                    ; 670A
; [pshot_laser_pic_1]
        .byte $80,$C1                    ; 670C  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6B,$FF                    ; 670E
; [pshot_laser_pic_4]
        .byte $80,$C1                    ; 6710  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $57,$FF                    ; 6712

; 레이저, 가운데 조각, 보통 스테이지(laser_add_segment, 9259)
; [pshot_laser_mid_pics]
        .dbyt $671E                      ; 6714  -> pshot_laser_mid_pic_0  방향 0
        .dbyt $672A                      ; 6716  -> pshot_laser_mid_pic_1  방향 1
        .dbyt $6726                      ; 6718  -> pshot_laser_mid_pic_2  방향 2
        .dbyt $6722                      ; 671A  -> pshot_laser_mid_pic_3  방향 3
        .dbyt $672E                      ; 671C  -> pshot_laser_mid_pic_4  방향 4
; [pshot_laser_mid_pic_0]
        .byte $80,$C1                    ; 671E  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $69,$FF                    ; 6720
; [pshot_laser_mid_pic_3]
        .byte $80,$C1                    ; 6722  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $73,$FF                    ; 6724
; [pshot_laser_mid_pic_2]
        .byte $80,$C1                    ; 6726  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $55,$FF                    ; 6728
; [pshot_laser_mid_pic_1]
        .byte $80,$C1                    ; 672A  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6C,$FF                    ; 672C
; [pshot_laser_mid_pic_4]
        .byte $80,$C1                    ; 672E  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6F,$FF                    ; 6730

; 레이저, 마지막 조각, 보통 스테이지(9260)
; [pshot_laser_end_pics]
        .dbyt $673C                      ; 6732  -> pshot_laser_end_pic_0  방향 0
        .dbyt $6748                      ; 6734  -> pshot_laser_end_pic_1  방향 1
        .dbyt $6744                      ; 6736  -> pshot_laser_end_pic_2  방향 2
        .dbyt $6740                      ; 6738  -> pshot_laser_end_pic_3  방향 3
        .dbyt $674C                      ; 673A  -> pshot_laser_end_pic_4  방향 4
; [pshot_laser_end_pic_0]
        .byte $80,$C1                    ; 673C  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $68,$FF                    ; 673E
; [pshot_laser_end_pic_3]
        .byte $80,$C1                    ; 6740  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $74,$FF                    ; 6742
; [pshot_laser_end_pic_2]
        .byte $80,$C1                    ; 6744  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $56,$FF                    ; 6746
; [pshot_laser_end_pic_1]
        .byte $80,$C1                    ; 6748  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6D,$FF                    ; 674A
; [pshot_laser_end_pic_4]
        .byte $80,$C1                    ; 674C  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6E,$FF                    ; 674E

; 소총 탄(player_shoot, 9E2D)
; [pshot_rifle_pics]
        .dbyt $6756                      ; 6750  -> pshot_rifle_pic_0  방향 0
        .dbyt $675A                      ; 6752  -> pshot_rifle_pic_1  방향 1
        .dbyt $675E                      ; 6754  -> pshot_rifle_pic_2  방향 2
; [pshot_rifle_pic_0]
        .byte $86,$DA                    ; 6756  종류 D: 부분 1개, 1프레임, 포인터 없음
        .byte $DA,$FF                    ; 6758
; [pshot_rifle_pic_1]
        .byte $86,$DA                    ; 675A  종류 D: 부분 1개, 1프레임, 포인터 없음
        .byte $D9,$FF                    ; 675C
; [pshot_rifle_pic_2]
        .byte $86,$DA                    ; 675E  종류 D: 부분 1개, 1프레임, 포인터 없음
        .byte $D8,$FF                    ; 6760

; 기관총 탄(player_shoot, 9E45)
; [pshot_machine_gun_pics]
        .dbyt $6768                      ; 6762  -> pshot_machine_gun_pic_0  방향 0
        .dbyt $676C                      ; 6764  -> pshot_machine_gun_pic_1  방향 1
        .dbyt $6770                      ; 6766  -> pshot_machine_gun_pic_2  방향 2
; [pshot_machine_gun_pic_0]
        .byte $86,$DA                    ; 6768  종류 D: 부분 1개, 1프레임, 포인터 없음
        .byte $E2,$FF                    ; 676A
; [pshot_machine_gun_pic_1]
        .byte $86,$DA                    ; 676C  종류 D: 부분 1개, 1프레임, 포인터 없음
        .byte $E1,$FF                    ; 676E
; [pshot_machine_gun_pic_2]
        .byte $86,$DA                    ; 6770  종류 D: 부분 1개, 1프레임, 포인터 없음
        .byte $E0,$FF                    ; 6772

; 레이저, 첫 조각, 통로(corridor_shoot_laser, 99EC)
; [cpshot_laser_pics]
        .dbyt $677E                      ; 6774  -> cpshot_laser_pic_0  방향 0
        .dbyt $6782                      ; 6776  -> cpshot_laser_pic_1  방향 1
        .dbyt $6786                      ; 6778  -> cpshot_laser_pic_2  방향 2
        .dbyt $678A                      ; 677A  -> cpshot_laser_pic_3  방향 3
        .dbyt $678E                      ; 677C  -> cpshot_laser_pic_4  방향 4
; [cpshot_laser_pic_0]
        .byte $80,$C1                    ; 677E  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $54,$FF                    ; 6780
; [cpshot_laser_pic_1]
        .byte $80,$C1                    ; 6782  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $F4,$FF                    ; 6784
; [cpshot_laser_pic_2]
        .byte $80,$C1                    ; 6786  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $70,$FF                    ; 6788
; [cpshot_laser_pic_3]
        .byte $80,$C1                    ; 678A  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $F2,$FF                    ; 678C
; [cpshot_laser_pic_4]
        .byte $80,$C1                    ; 678E  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $57,$FF                    ; 6790

; 레이저, 가운데 조각, 통로(9267)
; [cpshot_laser_mid_pics]
        .dbyt $679C                      ; 6792  -> cpshot_laser_mid_pic_0  방향 0
        .dbyt $67A0                      ; 6794  -> cpshot_laser_mid_pic_1  방향 1
        .dbyt $67A4                      ; 6796  -> cpshot_laser_mid_pic_2  방향 2
        .dbyt $67A8                      ; 6798  -> cpshot_laser_mid_pic_3  방향 3
        .dbyt $67AC                      ; 679A  -> cpshot_laser_mid_pic_4  방향 4
; [cpshot_laser_mid_pic_0]
        .byte $80,$C1                    ; 679C  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $55,$FF                    ; 679E
; [cpshot_laser_mid_pic_1]
        .byte $80,$C1                    ; 67A0  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $F5,$FF                    ; 67A2
; [cpshot_laser_mid_pic_2]
        .byte $80,$C1                    ; 67A4  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $73,$FF                    ; 67A6
; [cpshot_laser_mid_pic_3]
        .byte $80,$C1                    ; 67A8  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $F0,$FF                    ; 67AA
; [cpshot_laser_mid_pic_4]
        .byte $80,$C1                    ; 67AC  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6F,$FF                    ; 67AE

; 레이저, 마지막 조각, 통로(926E)
; [cpshot_laser_end_pics]
        .dbyt $67BA                      ; 67B0  -> cpshot_laser_end_pic_0  방향 0
        .dbyt $67BE                      ; 67B2  -> cpshot_laser_end_pic_1  방향 1
        .dbyt $67C2                      ; 67B4  -> cpshot_laser_end_pic_2  방향 2
        .dbyt $67C6                      ; 67B6  -> cpshot_laser_end_pic_3  방향 3
        .dbyt $67CA                      ; 67B8  -> cpshot_laser_end_pic_4  방향 4
; [cpshot_laser_end_pic_0]
        .byte $80,$C1                    ; 67BA  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $56,$FF                    ; 67BC
; [cpshot_laser_end_pic_1]
        .byte $80,$C1                    ; 67BE  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $F6,$FF                    ; 67C0
; [cpshot_laser_end_pic_2]
        .byte $80,$C1                    ; 67C2  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $74,$FF                    ; 67C4
; [cpshot_laser_end_pic_3]
        .byte $80,$C1                    ; 67C6  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $F3,$FF                    ; 67C8
; [cpshot_laser_end_pic_4]
        .byte $80,$C1                    ; 67CA  종류 C: 부분 1개, 1프레임, 포인터 없음
        .byte $6E,$FF                    ; 67CC

; 스프레드 탄, 커진 뒤 그대로 있음(9A32, 9F3D)
; [pshot_spread_script]
        .byte $80,$C1                    ; 67CE  종류 C: 부분 1개, 4프레임
; [pshot_spread_script_loop]
        .byte $48,$04,$49,$06,$4A,$08,$4B,$FF ; 67D0
        .dbyt $67D0                      ; 67D8  -> pshot_spread_script_loop

; 적 탄 유형 1, 날아가다 떨어짐(A1A2, A1C8)
; [eshot1_script]
        .byte $40,$C2                    ; 67DA  종류 C: 부분 1개, 2프레임
; [eshot1_script_loop]
        .byte $12,$02,$13,$82            ; 67DC
        .dbyt $67DC                      ; 67E0  -> eshot1_script_loop

; 조준탄, 유형 -1과 $0B (B701)
; [eshot_aimed_script]
        .byte $40,$C2                    ; 67E2  종류 C: 부분 1개, 16프레임
; [eshot_aimed_script_loop]
        .byte $B4,$02,$B5,$02,$B4,$02,$B5,$02 ; 67E4
        .byte $B6,$02,$B7,$02,$B6,$02,$B7,$02 ; 67EC
        .byte $12,$02,$13,$02,$12,$02,$13,$02 ; 67F4
        .byte $B6,$02,$B7,$02,$B6,$02,$B7,$82 ; 67FC
        .dbyt $67E4                      ; 6804  -> eshot_aimed_script_loop

; bankA_player2_sprites - 시작 주소 $6806, 뱅크 A
; 플레이어 2의 스프라이트 스크립트.

; [player_body_by_state_p2]
        .dbyt $6810                      ; 6806  -> player_body_by_state_p2_stand  상태 0: 서 있음
        .dbyt $6880                      ; 6808  -> player_body_by_state_p2_air  상태 1: 공중
        .dbyt $68A2                      ; 680A  -> player_body_by_state_p2_lying  상태 2: 엎드림
        .dbyt $68C0                      ; 680C  -> player_body_by_state_p2_water  상태 3: 물속에 있음
        .dbyt $68E8                      ; 680E  -> player_body_by_state_p2_dive  상태 4: 잠수
; [player_body_by_state_p2_stand]
        .dbyt $6816                      ; 6810  -> player_body_by_state_p2_stand_w0  무기 0: 소총
        .dbyt $6816                      ; 6812  -> player_body_by_state_p2_stand_w0  무기 2: 레이저, 스프레드
        .dbyt $6816                      ; 6814  -> player_body_by_state_p2_stand_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p2_stand_w0]
        .byte $48,$13                    ; 6816  종류 1: 부분 0만, 6프레임
; [player_body_by_state_p2_stand_w0_loop]
        .byte $40,$06,$44,$06,$48,$06,$4C,$06 ; 6818
        .byte $50,$06,$54,$86            ; 6820
        .dbyt $6818                      ; 6824  -> player_body_by_state_p2_stand_w0_loop
; [player_legs_run_p2]
        .dbyt $682C                      ; 6826  -> player_legs_run_p2_w0  무기 0: 소총
        .dbyt $6848                      ; 6828  -> player_legs_run_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6864                      ; 682A  -> player_legs_run_p2_w4  무기 4: 기관총, 파이어
; [player_legs_run_p2_w0]
        .byte $C8,$71                    ; 682C  종류 7: 하반부, 부분 1-3, 6프레임
; [player_legs_run_p2_w0_loop]
        .byte $00,$01,$C0,$06            ; 682E
        .byte $02,$03,$C0,$06            ; 6832
        .byte $04,$05,$C0,$06            ; 6836
        .byte $06,$07,$C0,$06            ; 683A
        .byte $08,$09,$C0,$06            ; 683E
        .byte $0A,$0B,$C0,$86            ; 6842
        .dbyt $682E                      ; 6846  -> player_legs_run_p2_w0_loop
; [player_legs_run_p2_w2]
        .byte $C8,$31                    ; 6848  종류 3: 하반부, 부분 1-3, 6프레임
; [player_legs_run_p2_w2_loop]
        .byte $1A,$1B,$26,$06            ; 684A
        .byte $1C,$1D,$27,$06            ; 684E
        .byte $1E,$1F,$26,$06            ; 6852
        .byte $20,$21,$27,$06            ; 6856
        .byte $22,$23,$26,$06            ; 685A
        .byte $24,$25,$27,$86            ; 685E
        .dbyt $684A                      ; 6862  -> player_legs_run_p2_w2_loop
; [player_legs_run_p2_w4]
        .byte $C8,$71                    ; 6864  종류 7: 하반부, 부분 1-3, 6프레임
; [player_legs_run_p2_w4_loop]
        .byte $0C,$0D,$18,$06            ; 6866
        .byte $0E,$0F,$19,$06            ; 686A
        .byte $10,$11,$18,$06            ; 686E
        .byte $12,$13,$19,$06            ; 6872
        .byte $14,$15,$18,$06            ; 6876
        .byte $16,$17,$19,$86            ; 687A
        .dbyt $6866                      ; 687E  -> player_legs_run_p2_w4_loop
; [player_body_by_state_p2_air]
        .dbyt $6886                      ; 6880  -> player_body_by_state_p2_air_w0  무기 0: 소총
        .dbyt $6886                      ; 6882  -> player_body_by_state_p2_air_w0  무기 2: 레이저, 스프레드
        .dbyt $6886                      ; 6884  -> player_body_by_state_p2_air_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p2_air_w0]
        .byte $C8,$01                    ; 6886  종류 0: 부분 3개, 6프레임
; [player_body_by_state_p2_air_w0_loop]
        .byte $9C,$F5,$F6,$05            ; 6888
        .byte $A0,$C0,$C0,$04            ; 688C
        .byte $A4,$C0,$C0,$04            ; 6890
        .byte $A8,$C0,$C0,$05            ; 6894
        .byte $AC,$C0,$C0,$05            ; 6898
        .byte $90,$8B,$C0,$86            ; 689C
        .dbyt $6888                      ; 68A0  -> player_body_by_state_p2_air_w0_loop
; [player_body_by_state_p2_lying]
        .dbyt $68A8                      ; 68A2  -> player_body_by_state_p2_lying_w0  무기 0: 소총
        .dbyt $68B0                      ; 68A4  -> player_body_by_state_p2_lying_w2  무기 2: 레이저, 스프레드
        .dbyt $68B8                      ; 68A6  -> player_body_by_state_p2_lying_w4  무기 4: 기관총, 파이어
; [player_body_by_state_p2_lying_w0]
        .byte $C8,$21                    ; 68A8  종류 2: 부분 3개, 1프레임
; [player_body_by_state_p2_lying_w0_loop]
        .byte $70,$C0,$78,$FF            ; 68AA
        .dbyt $68AA                      ; 68AE  -> player_body_by_state_p2_lying_w0_loop
; [player_body_by_state_p2_lying_w2]
        .byte $C8,$21                    ; 68B0  종류 2: 부분 3개, 1프레임
; [player_body_by_state_p2_lying_w2_loop]
        .byte $70,$C0,$7C,$FF            ; 68B2
        .dbyt $68B2                      ; 68B6  -> player_body_by_state_p2_lying_w2_loop
; [player_body_by_state_p2_lying_w4]
        .byte $C8,$21                    ; 68B8  종류 2: 부분 3개, 1프레임
; [player_body_by_state_p2_lying_w4_loop]
        .byte $70,$C0,$7A,$FF            ; 68BA
        .dbyt $68BA                      ; 68BE  -> player_body_by_state_p2_lying_w4_loop
; [player_body_by_state_p2_water]
        .dbyt $68C6                      ; 68C0  -> player_body_by_state_p2_water_w0  무기 0: 소총
        .dbyt $68C6                      ; 68C2  -> player_body_by_state_p2_water_w0  무기 2: 레이저, 스프레드
        .dbyt $68C6                      ; 68C4  -> player_body_by_state_p2_water_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p2_water_w0]
        .byte $C8,$81                    ; 68C6  종류 8: 부분 4개, 6프레임
; [player_body_by_state_p2_water_w0_loop]
        .byte $BC,$BE,$BE,$BE,$06        ; 68C8
        .byte $C0,$BE,$BE,$BE,$06        ; 68CD
        .byte $C4,$BE,$BE,$BE,$06        ; 68D2
        .byte $C8,$BE,$BE,$BE,$06        ; 68D7
        .byte $C4,$BE,$BE,$BE,$06        ; 68DC
        .byte $C0,$BE,$BE,$BE,$86        ; 68E1
        .dbyt $68C8                      ; 68E6  -> player_body_by_state_p2_water_w0_loop
; [player_body_by_state_p2_dive]
        .dbyt $68EE                      ; 68E8  -> player_body_by_state_p2_dive_w0  무기 0: 소총
        .dbyt $68EE                      ; 68EA  -> player_body_by_state_p2_dive_w0  무기 2: 레이저, 스프레드
        .dbyt $68EE                      ; 68EC  -> player_body_by_state_p2_dive_w0  무기 4: 기관총, 파이어
; [player_body_by_state_p2_dive_w0]
        .byte $C8,$B1                    ; 68EE  종류 B: 부분 1개, 2프레임
; [player_body_by_state_p2_dive_w0_loop]
        .byte $D8,$06,$DC,$86            ; 68F0
        .dbyt $68F0                      ; 68F4  -> player_body_by_state_p2_dive_w0_loop
; [pl_anim_legs_by_dir_p2]
        .dbyt $68FC                      ; 68F6  -> pl_anim_legs_by_dir_p2_w0  무기 0: 소총
        .dbyt $6930                      ; 68F8  -> pl_anim_legs_by_dir_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6964                      ; 68FA  -> pl_anim_legs_by_dir_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_by_dir_p2_w0]
        .dbyt $690C                      ; 68FC  -> pl_anim_legs_by_dir_p2_w0_d0  방향 0
        .dbyt $6918                      ; 68FE  -> pl_anim_legs_by_dir_p2_w0_d1  방향 1
        .dbyt $6924                      ; 6900  -> pl_anim_legs_by_dir_p2_w0_d2  방향 2
        .dbyt $6918                      ; 6902  -> pl_anim_legs_by_dir_p2_w0_d1  방향 3
        .dbyt $690C                      ; 6904  -> pl_anim_legs_by_dir_p2_w0_d0  방향 4
        .dbyt $6924                      ; 6906  -> pl_anim_legs_by_dir_p2_w0_d2  방향 5
        .dbyt $6924                      ; 6908  -> pl_anim_legs_by_dir_p2_w0_d2  방향 6
        .dbyt $6924                      ; 690A  -> pl_anim_legs_by_dir_p2_w0_d2  방향 7
; [pl_anim_legs_by_dir_p2_w0_d0]
        .byte $C8,$61                    ; 690C  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $28,$29,$2C,$06            ; 690E
        .byte $2A,$2B,$2D,$86            ; 6912
        .dbyt $682E                      ; 6916  -> player_legs_run_p2_w0_loop
; [pl_anim_legs_by_dir_p2_w0_d1]
        .byte $C8,$61                    ; 6918  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $5E,$5F,$62,$06            ; 691A
        .byte $60,$61,$63,$86            ; 691E
        .dbyt $682E                      ; 6922  -> player_legs_run_p2_w0_loop
; [pl_anim_legs_by_dir_p2_w0_d2]
        .byte $C8,$61                    ; 6924  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $3A,$3B,$3E,$06            ; 6926
        .byte $3C,$3D,$3F,$86            ; 692A
        .dbyt $682E                      ; 692E  -> player_legs_run_p2_w0_loop
; [pl_anim_legs_by_dir_p2_w2]
        .dbyt $6940                      ; 6930  -> pl_anim_legs_by_dir_p2_w2_d0  방향 0
        .dbyt $694C                      ; 6932  -> pl_anim_legs_by_dir_p2_w2_d1  방향 1
        .dbyt $6958                      ; 6934  -> pl_anim_legs_by_dir_p2_w2_d2  방향 2
        .dbyt $694C                      ; 6936  -> pl_anim_legs_by_dir_p2_w2_d1  방향 3
        .dbyt $6940                      ; 6938  -> pl_anim_legs_by_dir_p2_w2_d0  방향 4
        .dbyt $6958                      ; 693A  -> pl_anim_legs_by_dir_p2_w2_d2  방향 5
        .dbyt $6958                      ; 693C  -> pl_anim_legs_by_dir_p2_w2_d2  방향 6
        .dbyt $6958                      ; 693E  -> pl_anim_legs_by_dir_p2_w2_d2  방향 7
; [pl_anim_legs_by_dir_p2_w2_d0]
        .byte $C8,$61                    ; 6940  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $34,$35,$38,$06            ; 6942
        .byte $36,$37,$39,$86            ; 6946
        .dbyt $684A                      ; 694A  -> player_legs_run_p2_w2_loop
; [pl_anim_legs_by_dir_p2_w2_d1]
        .byte $C8,$61                    ; 694C  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $6A,$6B,$6E,$06            ; 694E
        .byte $6C,$6D,$6F,$86            ; 6952
        .dbyt $684A                      ; 6956  -> player_legs_run_p2_w2_loop
; [pl_anim_legs_by_dir_p2_w2_d2]
        .byte $C8,$61                    ; 6958  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $46,$47,$4A,$06            ; 695A
        .byte $48,$49,$4B,$86            ; 695E
        .dbyt $684A                      ; 6962  -> player_legs_run_p2_w2_loop
; [pl_anim_legs_by_dir_p2_w4]
        .dbyt $6974                      ; 6964  -> pl_anim_legs_by_dir_p2_w4_d0  방향 0
        .dbyt $6980                      ; 6966  -> pl_anim_legs_by_dir_p2_w4_d1  방향 1
        .dbyt $698C                      ; 6968  -> pl_anim_legs_by_dir_p2_w4_d2  방향 2
        .dbyt $6980                      ; 696A  -> pl_anim_legs_by_dir_p2_w4_d1  방향 3
        .dbyt $6974                      ; 696C  -> pl_anim_legs_by_dir_p2_w4_d0  방향 4
        .dbyt $698C                      ; 696E  -> pl_anim_legs_by_dir_p2_w4_d2  방향 5
        .dbyt $698C                      ; 6970  -> pl_anim_legs_by_dir_p2_w4_d2  방향 6
        .dbyt $698C                      ; 6972  -> pl_anim_legs_by_dir_p2_w4_d2  방향 7
; [pl_anim_legs_by_dir_p2_w4_d0]
        .byte $C8,$61                    ; 6974  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $2E,$2F,$32,$03            ; 6976
        .byte $30,$31,$33,$83            ; 697A
        .dbyt $6866                      ; 697E  -> player_legs_run_p2_w4_loop
; [pl_anim_legs_by_dir_p2_w4_d1]
        .byte $C8,$61                    ; 6980  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $64,$65,$68,$03            ; 6982
        .byte $66,$67,$69,$83            ; 6986
        .dbyt $6866                      ; 698A  -> player_legs_run_p2_w4_loop
; [pl_anim_legs_by_dir_p2_w4_d2]
        .byte $C8,$61                    ; 698C  종류 6: 하반부, 부분 1-3, 2프레임
        .byte $40,$41,$44,$03            ; 698E
        .byte $42,$43,$45,$83            ; 6992
        .dbyt $6866                      ; 6996  -> player_legs_run_p2_w4_loop
; [pl_anim_body_idle_p2]
        .dbyt $699E                      ; 6998  -> pl_anim_body_idle_p2_w0  무기 0: 소총
        .dbyt $69A6                      ; 699A  -> pl_anim_body_idle_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $69AE                      ; 699C  -> pl_anim_body_idle_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_body_idle_p2_w0]
        .byte $C8,$11                    ; 699E  종류 1: 부분 0만, 2프레임
        .byte $FC,$06,$CC,$86            ; 69A0
        .dbyt $6B2A                      ; 69A4  -> player_body_stand_p2_w0_loop
; [pl_anim_body_idle_p2_w2]
        .byte $C8,$11                    ; 69A6  종류 1: 부분 0만, 2프레임
        .byte $FC,$06,$CC,$86            ; 69A8
        .dbyt $6B30                      ; 69AC  -> player_body_stand_p2_w2_loop
; [pl_anim_body_idle_p2_w4]
        .byte $C8,$11                    ; 69AE  종류 1: 부분 0만, 2프레임
        .byte $FC,$03,$CC,$83            ; 69B0
        .dbyt $6B36                      ; 69B4  -> unused_sprite_script_6b34_loop
; [pl_anim_legs_idle_p2]
        .dbyt $69BC                      ; 69B6  -> pl_anim_legs_idle_p2_w0  무기 0: 소총
        .dbyt $69C8                      ; 69B8  -> pl_anim_legs_idle_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $69D4                      ; 69BA  -> pl_anim_legs_idle_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_idle_p2_w0]
        .byte $C8,$71                    ; 69BC  종류 7: 하반부, 부분 1-3, 2프레임
        .byte $2A,$2B,$2D,$06            ; 69BE
        .byte $28,$29,$2C,$86            ; 69C2
        .dbyt $6B42                      ; 69C6  -> player_legs_stand_p2_w0_loop
; [pl_anim_legs_idle_p2_w2]
        .byte $C8,$71                    ; 69C8  종류 7: 하반부, 부분 1-3, 2프레임
        .byte $36,$37,$39,$06            ; 69CA
        .byte $34,$35,$38,$86            ; 69CE
        .dbyt $6B4A                      ; 69D2  -> player_legs_stand_p2_w2_loop
; [pl_anim_legs_idle_p2_w4]
        .byte $C8,$71                    ; 69D4  종류 7: 하반부, 부분 1-3, 2프레임
        .byte $30,$31,$33,$03            ; 69D6
        .byte $2E,$2F,$32,$83            ; 69DA
        .dbyt $6B52                      ; 69DE  -> player_legs_stand_p2_w4_loop
; [pl_anim_body_up_p2]
        .dbyt $69E6                      ; 69E0  -> pl_anim_body_up_p2_w0  무기 0: 소총
        .dbyt $69EE                      ; 69E2  -> pl_anim_body_up_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $69F6                      ; 69E4  -> pl_anim_body_up_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_body_up_p2_w0]
        .byte $C8,$11                    ; 69E6  종류 1: 부분 0만, 2프레임
        .byte $FC,$06,$CC,$86            ; 69E8
        .dbyt $6B60                      ; 69EC  -> player_body_up_p2_w0_loop
; [pl_anim_body_up_p2_w2]
        .byte $C8,$11                    ; 69EE  종류 1: 부분 0만, 2프레임
        .byte $FC,$06,$CC,$86            ; 69F0
        .dbyt $6B66                      ; 69F4  -> player_body_up_p2_w2_loop
; [pl_anim_body_up_p2_w4]
        .byte $C8,$11                    ; 69F6  종류 1: 부분 0만, 2프레임
        .byte $FC,$03,$CC,$83            ; 69F8
        .dbyt $6B6C                      ; 69FC  -> player_body_up_p2_w4_loop
; [pl_anim_legs_up_p2]
        .dbyt $6A04                      ; 69FE  -> pl_anim_legs_up_p2_w0  무기 0: 소총
        .dbyt $6A10                      ; 6A00  -> pl_anim_legs_up_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6A1C                      ; 6A02  -> pl_anim_legs_up_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_up_p2_w0]
        .byte $C8,$41                    ; 6A04  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $4E,$4F,$51,$06            ; 6A06
        .byte $4C,$4D,$50,$86            ; 6A0A
        .dbyt $6B78                      ; 6A0E  -> player_legs_up_p2_w0_loop
; [pl_anim_legs_up_p2_w2]
        .byte $C8,$41                    ; 6A10  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $5A,$5B,$5D,$06            ; 6A12
        .byte $58,$59,$5C,$86            ; 6A16
        .dbyt $6B80                      ; 6A1A  -> player_legs_up_p2_w2_loop
; [pl_anim_legs_up_p2_w4]
        .byte $C8,$41                    ; 6A1C  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $54,$55,$57,$03            ; 6A1E
        .byte $52,$53,$56,$83            ; 6A22
        .dbyt $6B88                      ; 6A26  -> player_legs_up_p2_w4_loop
; [pl_anim_body_lying_p2]
        .dbyt $6A2E                      ; 6A28  -> pl_anim_body_lying_p2_w0  무기 0: 소총
        .dbyt $6A36                      ; 6A2A  -> pl_anim_body_lying_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6A3E                      ; 6A2C  -> pl_anim_body_lying_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_body_lying_p2_w0]
        .byte $C8,$21                    ; 6A2E  종류 2: 부분 3개, 1프레임
        .byte $74,$C0,$79,$86            ; 6A30
        .dbyt $68AA                      ; 6A34  -> player_body_by_state_p2_lying_w0_loop
; [pl_anim_body_lying_p2_w2]
        .byte $C8,$21                    ; 6A36  종류 2: 부분 3개, 1프레임
        .byte $74,$C0,$7D,$86            ; 6A38
        .dbyt $68B2                      ; 6A3C  -> player_body_by_state_p2_lying_w2_loop
; [pl_anim_body_lying_p2_w4]
        .byte $C8,$21                    ; 6A3E  종류 2: 부분 3개, 1프레임
        .byte $74,$C0,$7B,$83            ; 6A40
        .dbyt $68BA                      ; 6A44  -> player_body_by_state_p2_lying_w4_loop
; [pl_anim_body_water_p2]
        .dbyt $6A4C                      ; 6A46  -> pl_anim_body_water_p2_w0  무기 0: 소총
        .dbyt $6A4C                      ; 6A48  -> pl_anim_body_water_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6A54                      ; 6A4A  -> pl_anim_body_water_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_body_water_p2_w0]
        .byte $88,$10                    ; 6A4C  종류 1: 부분 0만, 2프레임
        .byte $B0,$06,$B4,$86            ; 6A4E
        .dbyt $68C8                      ; 6A52  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_body_water_p2_w4]
        .byte $88,$10                    ; 6A54  종류 1: 부분 0만, 2프레임
        .byte $B0,$03,$B4,$83            ; 6A56
        .dbyt $68C8                      ; 6A5A  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2]
        .dbyt $6A62                      ; 6A5C  -> pl_anim_legs_water_by_dir_p2_w0  무기 0: 소총
        .dbyt $6AA2                      ; 6A5E  -> pl_anim_legs_water_by_dir_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6AE2                      ; 6A60  -> pl_anim_legs_water_by_dir_p2_w4  무기 4: 기관총, 파이어
; [pl_anim_legs_water_by_dir_p2_w0]
        .dbyt $6A72                      ; 6A62  -> pl_anim_legs_water_by_dir_p2_w0_d0  방향 0
        .dbyt $6A7E                      ; 6A64  -> pl_anim_legs_water_by_dir_p2_w0_d1  방향 1
        .dbyt $6A8A                      ; 6A66  -> pl_anim_legs_water_by_dir_p2_w0_d2  방향 2
        .dbyt $6A7E                      ; 6A68  -> pl_anim_legs_water_by_dir_p2_w0_d1  방향 3
        .dbyt $6A72                      ; 6A6A  -> pl_anim_legs_water_by_dir_p2_w0_d0  방향 4
        .dbyt $6A96                      ; 6A6C  -> pl_anim_legs_water_by_dir_p2_w0_d5  방향 5
        .dbyt $6A8A                      ; 6A6E  -> pl_anim_legs_water_by_dir_p2_w0_d2  방향 6
        .dbyt $6A96                      ; 6A70  -> pl_anim_legs_water_by_dir_p2_w0_d5  방향 7
; [pl_anim_legs_water_by_dir_p2_w0_d0]
        .byte $C8,$E1                    ; 6A72  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $28,$29,$2C,$06            ; 6A74
        .byte $2A,$2B,$2D,$86            ; 6A78
        .dbyt $68C8                      ; 6A7C  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w0_d1]
        .byte $C8,$E1                    ; 6A7E  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $5E,$5F,$62,$06            ; 6A80
        .byte $60,$61,$63,$86            ; 6A84
        .dbyt $68C8                      ; 6A88  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w0_d2]
        .byte $C8,$E1                    ; 6A8A  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $4E,$4F,$51,$06            ; 6A8C
        .byte $4C,$4D,$50,$86            ; 6A90
        .dbyt $68C8                      ; 6A94  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w0_d5]
        .byte $C8,$E1                    ; 6A96  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $3A,$3B,$3E,$06            ; 6A98
        .byte $3C,$3D,$3F,$86            ; 6A9C
        .dbyt $68C8                      ; 6AA0  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w2]
        .dbyt $6AB2                      ; 6AA2  -> pl_anim_legs_water_by_dir_p2_w2_d0  방향 0
        .dbyt $6ABE                      ; 6AA4  -> pl_anim_legs_water_by_dir_p2_w2_d1  방향 1
        .dbyt $6ACA                      ; 6AA6  -> pl_anim_legs_water_by_dir_p2_w2_d2  방향 2
        .dbyt $6ABE                      ; 6AA8  -> pl_anim_legs_water_by_dir_p2_w2_d1  방향 3
        .dbyt $6AB2                      ; 6AAA  -> pl_anim_legs_water_by_dir_p2_w2_d0  방향 4
        .dbyt $6AD6                      ; 6AAC  -> pl_anim_legs_water_by_dir_p2_w2_d5  방향 5
        .dbyt $6ACA                      ; 6AAE  -> pl_anim_legs_water_by_dir_p2_w2_d2  방향 6
        .dbyt $6AD6                      ; 6AB0  -> pl_anim_legs_water_by_dir_p2_w2_d5  방향 7
; [pl_anim_legs_water_by_dir_p2_w2_d0]
        .byte $C8,$E1                    ; 6AB2  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $34,$35,$38,$06            ; 6AB4
        .byte $36,$37,$39,$86            ; 6AB8
        .dbyt $68C8                      ; 6ABC  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w2_d1]
        .byte $C8,$E1                    ; 6ABE  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $6A,$6B,$6E,$06            ; 6AC0
        .byte $6C,$6D,$6F,$86            ; 6AC4
        .dbyt $68C8                      ; 6AC8  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w2_d2]
        .byte $C8,$E1                    ; 6ACA  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $5A,$5B,$5D,$06            ; 6ACC
        .byte $58,$59,$5C,$86            ; 6AD0
        .dbyt $68C8                      ; 6AD4  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w2_d5]
        .byte $C8,$E1                    ; 6AD6  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $46,$47,$4A,$06            ; 6AD8
        .byte $48,$49,$4B,$86            ; 6ADC
        .dbyt $68C8                      ; 6AE0  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w4]
        .dbyt $6AF2                      ; 6AE2  -> pl_anim_legs_water_by_dir_p2_w4_d0  방향 0
        .dbyt $6AFE                      ; 6AE4  -> pl_anim_legs_water_by_dir_p2_w4_d1  방향 1
        .dbyt $6B0A                      ; 6AE6  -> pl_anim_legs_water_by_dir_p2_w4_d2  방향 2
        .dbyt $6AFE                      ; 6AE8  -> pl_anim_legs_water_by_dir_p2_w4_d1  방향 3
        .dbyt $6AF2                      ; 6AEA  -> pl_anim_legs_water_by_dir_p2_w4_d0  방향 4
        .dbyt $6B16                      ; 6AEC  -> pl_anim_legs_water_by_dir_p2_w4_d5  방향 5
        .dbyt $6B0A                      ; 6AEE  -> pl_anim_legs_water_by_dir_p2_w4_d2  방향 6
        .dbyt $6B16                      ; 6AF0  -> pl_anim_legs_water_by_dir_p2_w4_d5  방향 7
; [pl_anim_legs_water_by_dir_p2_w4_d0]
        .byte $C8,$E1                    ; 6AF2  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $2E,$2F,$32,$03            ; 6AF4
        .byte $30,$31,$33,$83            ; 6AF8
        .dbyt $68C8                      ; 6AFC  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w4_d1]
        .byte $C8,$E1                    ; 6AFE  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $64,$65,$68,$03            ; 6B00
        .byte $66,$67,$69,$83            ; 6B04
        .dbyt $68C8                      ; 6B08  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w4_d2]
        .byte $C8,$E1                    ; 6B0A  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $54,$55,$57,$03            ; 6B0C
        .byte $52,$53,$56,$83            ; 6B10
        .dbyt $68C8                      ; 6B14  -> player_body_by_state_p2_water_w0_loop
; [pl_anim_legs_water_by_dir_p2_w4_d5]
        .byte $C8,$E1                    ; 6B16  종류 E: 하반부, 부분 1-3, 2프레임
        .byte $40,$41,$44,$03            ; 6B18
        .byte $42,$43,$45,$83            ; 6B1C
        .dbyt $68C8                      ; 6B20  -> player_body_by_state_p2_water_w0_loop
; [player_body_stand_p2]
        .dbyt $6B28                      ; 6B22  -> player_body_stand_p2_w0  무기 0: 소총
        .dbyt $6B2E                      ; 6B24  -> player_body_stand_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6B28                      ; 6B26  -> player_body_stand_p2_w0  무기 4: 기관총, 파이어
; [player_body_stand_p2_w0]
        .byte $C8,$11                    ; 6B28  종류 1: 부분 0만, 1프레임
; [player_body_stand_p2_w0_loop]
        .byte $FC,$FF                    ; 6B2A
        .dbyt $6B2A                      ; 6B2C  -> player_body_stand_p2_w0_loop
; [player_body_stand_p2_w2]
        .byte $C8,$11                    ; 6B2E  종류 1: 부분 0만, 1프레임
; [player_body_stand_p2_w2_loop]
        .byte $FC,$FF                    ; 6B30
        .dbyt $6B30                      ; 6B32  -> player_body_stand_p2_w2_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_6b34]
        .byte $C8,$11                    ; 6B34  종류 1: 부분 0만, 1프레임
; [unused_sprite_script_6b34_loop]
        .byte $FC,$FF                    ; 6B36
        .dbyt $6B36                      ; 6B38  -> unused_sprite_script_6b34_loop
; [player_legs_stand_p2]
        .dbyt $6B40                      ; 6B3A  -> player_legs_stand_p2_w0  무기 0: 소총
        .dbyt $6B48                      ; 6B3C  -> player_legs_stand_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6B50                      ; 6B3E  -> player_legs_stand_p2_w4  무기 4: 기관총, 파이어
; [player_legs_stand_p2_w0]
        .byte $C8,$71                    ; 6B40  종류 7: 하반부, 부분 1-3, 1프레임
; [player_legs_stand_p2_w0_loop]
        .byte $28,$29,$2C,$FF            ; 6B42
        .dbyt $6B42                      ; 6B46  -> player_legs_stand_p2_w0_loop
; [player_legs_stand_p2_w2]
        .byte $C8,$71                    ; 6B48  종류 7: 하반부, 부분 1-3, 1프레임
; [player_legs_stand_p2_w2_loop]
        .byte $34,$35,$38,$FF            ; 6B4A
        .dbyt $6B4A                      ; 6B4E  -> player_legs_stand_p2_w2_loop
; [player_legs_stand_p2_w4]
        .byte $C8,$71                    ; 6B50  종류 7: 하반부, 부분 1-3, 1프레임
; [player_legs_stand_p2_w4_loop]
        .byte $2E,$2F,$32,$FF            ; 6B52
        .dbyt $6B52                      ; 6B56  -> player_legs_stand_p2_w4_loop
; [player_body_up_p2]
        .dbyt $6B5E                      ; 6B58  -> player_body_up_p2_w0  무기 0: 소총
        .dbyt $6B64                      ; 6B5A  -> player_body_up_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6B6A                      ; 6B5C  -> player_body_up_p2_w4  무기 4: 기관총, 파이어
; [player_body_up_p2_w0]
        .byte $C8,$11                    ; 6B5E  종류 1: 부분 0만, 1프레임
; [player_body_up_p2_w0_loop]
        .byte $FC,$FF                    ; 6B60
        .dbyt $6B60                      ; 6B62  -> player_body_up_p2_w0_loop
; [player_body_up_p2_w2]
        .byte $C8,$11                    ; 6B64  종류 1: 부분 0만, 1프레임
; [player_body_up_p2_w2_loop]
        .byte $FC,$FF                    ; 6B66
        .dbyt $6B66                      ; 6B68  -> player_body_up_p2_w2_loop
; [player_body_up_p2_w4]
        .byte $C8,$11                    ; 6B6A  종류 1: 부분 0만, 1프레임
; [player_body_up_p2_w4_loop]
        .byte $FC,$FF                    ; 6B6C
        .dbyt $6B6C                      ; 6B6E  -> player_body_up_p2_w4_loop
; [player_legs_up_p2]
        .dbyt $6B76                      ; 6B70  -> player_legs_up_p2_w0  무기 0: 소총
        .dbyt $6B7E                      ; 6B72  -> player_legs_up_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6B86                      ; 6B74  -> player_legs_up_p2_w4  무기 4: 기관총, 파이어
; [player_legs_up_p2_w0]
        .byte $C8,$41                    ; 6B76  종류 4: 하반부, 부분 1-3, 1프레임
; [player_legs_up_p2_w0_loop]
        .byte $4C,$4D,$50,$FF            ; 6B78
        .dbyt $6B78                      ; 6B7C  -> player_legs_up_p2_w0_loop
; [player_legs_up_p2_w2]
        .byte $C8,$41                    ; 6B7E  종류 4: 하반부, 부분 1-3, 1프레임
; [player_legs_up_p2_w2_loop]
        .byte $58,$59,$5C,$FF            ; 6B80
        .dbyt $6B80                      ; 6B84  -> player_legs_up_p2_w2_loop
; [player_legs_up_p2_w4]
        .byte $C8,$41                    ; 6B86  종류 4: 하반부, 부분 1-3, 1프레임
; [player_legs_up_p2_w4_loop]
        .byte $52,$53,$56,$FF            ; 6B88
        .dbyt $6B88                      ; 6B8C  -> player_legs_up_p2_w4_loop
; [player_dying_side_p2]
        .dbyt $6B94                      ; 6B8E  -> player_dying_side_p2_w0  무기 0: 소총
        .dbyt $6B94                      ; 6B90  -> player_dying_side_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6B94                      ; 6B92  -> player_dying_side_p2_w0  무기 4: 기관총, 파이어
; [player_dying_side_p2_w0]
        .byte $88,$A0                    ; 6B94  종류 A: 부분 4개, 9프레임, 포인터 없음
        .byte $80,$5E,$5F,$1F,$06        ; 6B96
        .byte $98,$1F,$1F,$1F,$06        ; 6B9B
        .byte $94,$1F,$1F,$1F,$06        ; 6BA0
        .byte $90,$1F,$1F,$1F,$06        ; 6BA5
        .byte $8C,$1F,$1F,$1F,$06        ; 6BAA
        .byte $88,$1F,$1F,$1F,$06        ; 6BAF
        .byte $84,$1F,$1F,$1F,$06        ; 6BB4
        .byte $94,$1F,$1F,$1F,$06        ; 6BB9
        .byte $7C,$1F,$1F,$CD,$FF        ; 6BBE
; [player_dying_water_p2]
        .dbyt $6BC9                      ; 6BC3  -> player_dying_water_p2_w0  무기 0: 소총
        .dbyt $6BC9                      ; 6BC5  -> player_dying_water_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6BC9                      ; 6BC7  -> player_dying_water_p2_w0  무기 4: 기관총, 파이어
; [player_dying_water_p2_w0]
        .byte $88,$A0                    ; 6BC9  종류 A: 부분 4개, 6프레임, 포인터 없음
        .byte $9C,$1F,$1F,$CE,$08        ; 6BCB
        .byte $A0,$1F,$1F,$CF,$08        ; 6BD0
        .byte $A4,$1F,$1F,$3D,$08        ; 6BD5
        .byte $D0,$1F,$1F,$3C,$08        ; 6BDA
        .byte $D4,$1F,$1F,$1F,$08        ; 6BDF
        .byte $D8,$1F,$1F,$1F,$FF        ; 6BE4
; [player_body_jump_p2]
        .dbyt $6BEF                      ; 6BE9  -> player_body_jump_p2_w0  무기 0: 소총
        .dbyt $6BF6                      ; 6BEB  -> player_body_jump_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6BFD                      ; 6BED  -> player_body_jump_p2_w4  무기 4: 기관총, 파이어
; [player_body_jump_p2_w0]
        .byte $C8,$91                    ; 6BEF  종류 9: 부분 4개, 1프레임, 포인터 없음
        .byte $80,$88,$89,$8A,$FF        ; 6BF1
; [player_body_jump_p2_w2]
        .byte $C8,$91                    ; 6BF6  종류 9: 부분 4개, 1프레임, 포인터 없음
        .byte $80,$7E,$7F,$8F,$FF        ; 6BF8
; [player_body_jump_p2_w4]
        .byte $C8,$91                    ; 6BFD  종류 9: 부분 4개, 1프레임, 포인터 없음
        .byte $80,$8C,$8D,$8E,$FF        ; 6BFF
; [player_landing_p2]
        .dbyt $6C0A                      ; 6C04  -> player_landing_p2_w0  무기 0: 소총
        .dbyt $6C13                      ; 6C06  -> player_landing_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6C1C                      ; 6C08  -> player_landing_p2_w4  무기 4: 기관총, 파이어
; [player_landing_p2_w0]
        .byte $C8,$91                    ; 6C0A  종류 9: 부분 4개, 1프레임
        .byte $84,$8B,$C0,$C0,$83        ; 6C0C
        .dbyt $6818                      ; 6C11  -> player_body_by_state_p2_stand_w0_loop
; [player_landing_p2_w2]
        .byte $C8,$91                    ; 6C13  종류 9: 부분 4개, 1프레임
        .byte $98,$8B,$C0,$C0,$83        ; 6C15
        .dbyt $6818                      ; 6C1A  -> player_body_by_state_p2_stand_w0_loop
; [player_landing_p2_w4]
        .byte $C8,$91                    ; 6C1C  종류 9: 부분 4개, 1프레임
        .byte $94,$8B,$C0,$C0,$83        ; 6C1E
        .dbyt $6818                      ; 6C23  -> player_body_by_state_p2_stand_w0_loop
; [player_splash_p2]
        .dbyt $6C2B                      ; 6C25  -> player_splash_p2_w0  무기 0: 소총
        .dbyt $6C39                      ; 6C27  -> player_splash_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6C47                      ; 6C29  -> player_splash_p2_w4  무기 4: 기관총, 파이어
; [player_splash_p2_w0]
        .byte $C8,$91                    ; 6C2B  종류 9: 부분 4개, 2프레임
        .byte $80,$88,$89,$8A,$06        ; 6C2D
        .byte $F0,$C0,$C0,$C0,$86        ; 6C32
        .dbyt $68C8                      ; 6C37  -> player_body_by_state_p2_water_w0_loop
; [player_splash_p2_w2]
        .byte $C8,$91                    ; 6C39  종류 9: 부분 4개, 2프레임
        .byte $80,$7E,$7F,$8F,$06        ; 6C3B
        .byte $F0,$C0,$C0,$C0,$86        ; 6C40
        .dbyt $68C8                      ; 6C45  -> player_body_by_state_p2_water_w0_loop
; [player_splash_p2_w4]
        .byte $C8,$91                    ; 6C47  종류 9: 부분 4개, 2프레임
        .byte $80,$8C,$8D,$8E,$06        ; 6C49
        .byte $F0,$C0,$C0,$C0,$86        ; 6C4E
        .dbyt $68C8                      ; 6C53  -> player_body_by_state_p2_water_w0_loop
; [player_climb_out_p2]
        .dbyt $6C5B                      ; 6C55  -> player_climb_out_p2_w0  무기 0: 소총
        .dbyt $6C5B                      ; 6C57  -> player_climb_out_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6C5B                      ; 6C59  -> player_climb_out_p2_w0  무기 4: 기관총, 파이어
; [player_climb_out_p2_w0]
        .byte $C8,$81                    ; 6C5B  종류 8: 부분 4개, 5프레임
        .byte $B0,$C0,$C0,$BE,$06        ; 6C5D
        .byte $E0,$C0,$C0,$BE,$06        ; 6C62
        .byte $E4,$C0,$C0,$BE,$06        ; 6C67
        .byte $E8,$C0,$C0,$BE,$06        ; 6C6C
        .byte $EC,$F8,$F9,$BE,$86        ; 6C71
        .dbyt $6818                      ; 6C76  -> player_body_by_state_p2_stand_w0_loop
; [player_dive_p2]
        .dbyt $6C7E                      ; 6C78  -> player_dive_p2_w0  무기 0: 소총
        .dbyt $6C7E                      ; 6C7A  -> player_dive_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6C7E                      ; 6C7C  -> player_dive_p2_w0  무기 4: 기관총, 파이어
; [player_dive_p2_w0]
        .byte $C8,$81                    ; 6C7E  종류 8: 부분 4개, 2프레임
        .byte $D0,$BE,$BE,$BE,$06        ; 6C80
        .byte $D4,$BE,$BE,$BE,$86        ; 6C85
        .dbyt $68F0                      ; 6C8A  -> player_body_by_state_p2_dive_w0_loop
; [corridor_body_by_state_p2]
        .dbyt $6C92                      ; 6C8C  -> corridor_body_by_state_p2_stand  상태 0: 서 있음
        .dbyt $6880                      ; 6C8E  -> player_body_by_state_p2_air  상태 1: 공중
        .dbyt $6D18                      ; 6C90  -> corridor_body_by_state_p2_lying  상태 2: 엎드림
; [corridor_body_by_state_p2_stand]
        .dbyt $6C98                      ; 6C92  -> corridor_body_by_state_p2_stand_w0  무기 0: 소총
        .dbyt $6C98                      ; 6C94  -> corridor_body_by_state_p2_stand_w0  무기 2: 레이저, 스프레드
        .dbyt $6C98                      ; 6C96  -> corridor_body_by_state_p2_stand_w0  무기 4: 기관총, 파이어
; [corridor_body_by_state_p2_stand_w0]
        .byte $C8,$10                    ; 6C98  종류 1: 부분 0만, 6프레임
; [corridor_body_by_state_p2_stand_w0_loop]
        .byte $1C,$06,$EC,$06,$F0,$06,$F4,$06 ; 6C9A
        .byte $F8,$06,$FC,$86            ; 6CA2
        .dbyt $6C9A                      ; 6CA6  -> corridor_body_by_state_p2_stand_w0_loop
; [corridor_body_walk_away_p2]
        .dbyt $6CAE                      ; 6CA8  -> corridor_body_walk_away_p2_w0  무기 0: 소총
        .dbyt $6CAE                      ; 6CAA  -> corridor_body_walk_away_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6CAE                      ; 6CAC  -> corridor_body_walk_away_p2_w0  무기 4: 기관총, 파이어
; [corridor_body_walk_away_p2_w0]
        .byte $C8,$10                    ; 6CAE  종류 1: 부분 0만, 6프레임
; [corridor_body_walk_away_p2_w0_loop]
        .byte $90,$06,$94,$06,$98,$06,$9C,$06 ; 6CB0
        .byte $A0,$06,$A4,$86            ; 6CB8
        .dbyt $6CB0                      ; 6CBC  -> corridor_body_walk_away_p2_w0_loop
; [corridor_legs_walk_away_p2]
        .dbyt $6CC4                      ; 6CBE  -> corridor_legs_walk_away_p2_w0  무기 0: 소총
        .dbyt $6CE0                      ; 6CC0  -> corridor_legs_walk_away_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6CFC                      ; 6CC2  -> corridor_legs_walk_away_p2_w4  무기 4: 기관총, 파이어
; [corridor_legs_walk_away_p2_w0]
        .byte $C8,$40                    ; 6CC4  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $A8,$A9,$8E,$06            ; 6CC6
        .byte $AA,$AB,$14,$06            ; 6CCA
        .byte $AC,$AD,$8E,$06            ; 6CCE
        .byte $AE,$AF,$14,$06            ; 6CD2
        .byte $B0,$B1,$8E,$06            ; 6CD6
        .byte $B2,$B3,$14,$86            ; 6CDA
        .dbyt $6DB0                      ; 6CDE  -> player_stand_back_p2_w0_loop
; [corridor_legs_walk_away_p2_w2]
        .byte $C8,$40                    ; 6CE0  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $BA,$BB,$16,$06            ; 6CE2
        .byte $BC,$BD,$17,$06            ; 6CE6
        .byte $BE,$BF,$16,$06            ; 6CEA
        .byte $C0,$C1,$17,$06            ; 6CEE
        .byte $C2,$C3,$16,$06            ; 6CF2
        .byte $C4,$C5,$17,$86            ; 6CF6
        .dbyt $6DB8                      ; 6CFA  -> player_stand_back_p2_w2_loop
; [corridor_legs_walk_away_p2_w4]
        .byte $C8,$40                    ; 6CFC  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $A8,$B4,$8E,$06            ; 6CFE
        .byte $AA,$B5,$15,$06            ; 6D02
        .byte $AC,$B6,$8E,$06            ; 6D06
        .byte $AE,$B7,$15,$06            ; 6D0A
        .byte $B0,$B8,$8E,$06            ; 6D0E
        .byte $B2,$B9,$15,$86            ; 6D12
        .dbyt $6DC0                      ; 6D16  -> player_stand_back_p2_w4_loop
; [corridor_body_by_state_p2_lying]
        .dbyt $6D1E                      ; 6D18  -> corridor_body_by_state_p2_lying_w0  무기 0: 소총
        .dbyt $6D26                      ; 6D1A  -> corridor_body_by_state_p2_lying_w2  무기 2: 레이저, 스프레드
        .dbyt $6D2E                      ; 6D1C  -> corridor_body_by_state_p2_lying_w4  무기 4: 기관총, 파이어
; [corridor_body_by_state_p2_lying_w0]
        .byte $C8,$00                    ; 6D1E  종류 0: 부분 3개, 1프레임
; [corridor_body_by_state_p2_lying_w0_loop]
        .byte $50,$8E,$8E,$FF            ; 6D20
        .dbyt $6D20                      ; 6D24  -> corridor_body_by_state_p2_lying_w0_loop
; [corridor_body_by_state_p2_lying_w2]
        .byte $C8,$00                    ; 6D26  종류 0: 부분 3개, 1프레임
; [corridor_body_by_state_p2_lying_w2_loop]
        .byte $58,$8E,$8E,$FF            ; 6D28
        .dbyt $6D28                      ; 6D2C  -> corridor_body_by_state_p2_lying_w2_loop
; [corridor_body_by_state_p2_lying_w4]
        .byte $C8,$00                    ; 6D2E  종류 0: 부분 3개, 1프레임
; [corridor_body_by_state_p2_lying_w4_loop]
        .byte $54,$8E,$8E,$FF            ; 6D30
        .dbyt $6D30                      ; 6D34  -> corridor_body_by_state_p2_lying_w4_loop
; [corridor_legs_run_fire_p2]
        .dbyt $6D3C                      ; 6D36  -> corridor_legs_run_fire_p2_w0  무기 0: 소총
        .dbyt $6D48                      ; 6D38  -> corridor_legs_run_fire_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6D54                      ; 6D3A  -> corridor_legs_run_fire_p2_w4  무기 4: 기관총, 파이어
; [corridor_legs_run_fire_p2_w0]
        .byte $C8,$40                    ; 6D3C  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $DC,$DD,$C6,$06            ; 6D3E
        .byte $DE,$DF,$C7,$86            ; 6D42
        .dbyt $682E                      ; 6D46  -> player_legs_run_p2_w0_loop
; [corridor_legs_run_fire_p2_w2]
        .byte $C8,$40                    ; 6D48  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $E6,$E7,$EA,$06            ; 6D4A
        .byte $E8,$E9,$EB,$86            ; 6D4E
        .dbyt $684A                      ; 6D52  -> player_legs_run_p2_w2_loop
; [corridor_legs_run_fire_p2_w4]
        .byte $C8,$40                    ; 6D54  종류 4: 하반부, 부분 1-3, 2프레임
        .byte $E0,$E1,$E4,$03            ; 6D56
        .byte $E2,$E3,$E5,$83            ; 6D5A
        .dbyt $6866                      ; 6D5E  -> player_legs_run_p2_w4_loop
; [corridor_stand_fire_p2]
        .dbyt $6D66                      ; 6D60  -> corridor_stand_fire_p2_w0  무기 0: 소총
        .dbyt $6D72                      ; 6D62  -> corridor_stand_fire_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6D7E                      ; 6D64  -> corridor_stand_fire_p2_w4  무기 4: 기관총, 파이어
; [corridor_stand_fire_p2_w0]
        .byte $C8,$00                    ; 6D66  종류 0: 부분 3개, 2프레임
        .byte $C8,$D0,$D1,$06            ; 6D68
        .byte $CC,$D2,$D3,$FF            ; 6D6C
        .dbyt $6DB0                      ; 6D70  -> player_stand_back_p2_w0_loop
; [corridor_stand_fire_p2_w2]
        .byte $C8,$00                    ; 6D72  종류 0: 부분 3개, 2프레임
        .byte $C8,$D8,$D9,$06            ; 6D74
        .byte $CC,$DA,$DB,$FF            ; 6D78
        .dbyt $6DB8                      ; 6D7C  -> player_stand_back_p2_w2_loop
; [corridor_stand_fire_p2_w4]
        .byte $C8,$00                    ; 6D7E  종류 0: 부분 3개, 2프레임
        .byte $C8,$D4,$D5,$03            ; 6D80
        .byte $CC,$D6,$D7,$FF            ; 6D84
        .dbyt $6DC0                      ; 6D88  -> player_stand_back_p2_w4_loop
; [corridor_lying_fire_p2]
        .dbyt $6D90                      ; 6D8A  -> corridor_lying_fire_p2_w0  무기 0: 소총
        .dbyt $6D98                      ; 6D8C  -> corridor_lying_fire_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6DA0                      ; 6D8E  -> corridor_lying_fire_p2_w4  무기 4: 기관총, 파이어
; [corridor_lying_fire_p2_w0]
        .byte $C8,$00                    ; 6D90  종류 0: 부분 3개, 1프레임
        .byte $5C,$10,$11,$FF            ; 6D92
        .dbyt $6D20                      ; 6D96  -> corridor_body_by_state_p2_lying_w0_loop
; [corridor_lying_fire_p2_w2]
        .byte $C8,$00                    ; 6D98  종류 0: 부분 3개, 1프레임
        .byte $64,$8E,$8E,$FF            ; 6D9A
        .dbyt $6D28                      ; 6D9E  -> corridor_body_by_state_p2_lying_w2_loop
; [corridor_lying_fire_p2_w4]
        .byte $C8,$00                    ; 6DA0  종류 0: 부분 3개, 1프레임
        .byte $60,$12,$13,$FF            ; 6DA2
        .dbyt $6D30                      ; 6DA6  -> corridor_body_by_state_p2_lying_w4_loop
; [player_stand_back_p2]
        .dbyt $6DAE                      ; 6DA8  -> player_stand_back_p2_w0  무기 0: 소총
        .dbyt $6DB6                      ; 6DAA  -> player_stand_back_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6DBE                      ; 6DAC  -> player_stand_back_p2_w4  무기 4: 기관총, 파이어
; [player_stand_back_p2_w0]
        .byte $C8,$00                    ; 6DAE  종류 0: 부분 3개, 1프레임
; [player_stand_back_p2_w0_loop]
        .byte $C8,$D0,$D1,$FF            ; 6DB0
        .dbyt $6DB0                      ; 6DB4  -> player_stand_back_p2_w0_loop
; [player_stand_back_p2_w2]
        .byte $C8,$00                    ; 6DB6  종류 0: 부분 3개, 1프레임
; [player_stand_back_p2_w2_loop]
        .byte $C8,$D8,$D9,$FF            ; 6DB8
        .dbyt $6DB8                      ; 6DBC  -> player_stand_back_p2_w2_loop
; [player_stand_back_p2_w4]
        .byte $C8,$00                    ; 6DBE  종류 0: 부분 3개, 1프레임
; [player_stand_back_p2_w4_loop]
        .byte $C8,$D4,$D5,$FF            ; 6DC0
        .dbyt $6DC0                      ; 6DC4  -> player_stand_back_p2_w4_loop
; [player_dying_back_p2]
        .dbyt $6DCC                      ; 6DC6  -> player_dying_back_p2_w0  무기 0: 소총
        .dbyt $6DCC                      ; 6DC8  -> player_dying_back_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6DCC                      ; 6DCA  -> player_dying_back_p2_w0  무기 4: 기관총, 파이어
; [player_dying_back_p2_w0]
        .byte $C8,$00                    ; 6DCC  종류 0: 부분 3개, 8프레임, 포인터 없음
        .byte $6C,$68,$69,$08            ; 6DCE
        .byte $70,$6A,$6B,$08            ; 6DD2
        .byte $74,$8E,$8E,$08            ; 6DD6
        .byte $78,$8E,$8E,$08            ; 6DDA
        .byte $7C,$8C,$8D,$08            ; 6DDE
        .byte $80,$8E,$8F,$08            ; 6DE2
        .byte $84,$8E,$8E,$08            ; 6DE6
        .byte $86,$8E,$8E,$FF            ; 6DEA
; [player_shock_p2]
        .dbyt $6DF4                      ; 6DEE  -> player_shock_p2_w0  무기 0: 소총
        .dbyt $6DF4                      ; 6DF0  -> player_shock_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6DF4                      ; 6DF2  -> player_shock_p2_w0  무기 4: 기관총, 파이어
; [player_shock_p2_w0]
        .byte $88,$00                    ; 6DF4  종류 0: 부분 3개, 3프레임
; [player_shock_p2_w0_loop]
        .byte $30,$5A,$5B,$06            ; 6DF6
        .byte $E0,$5C,$5D,$06            ; 6DFA
        .byte $E4,$DC,$DD,$86            ; 6DFE
        .dbyt $6DF6                      ; 6E02  -> player_shock_p2_w0_loop
; [stage_end_body_walk_away_p2]
        .dbyt $6E0A                      ; 6E04  -> stage_end_body_walk_away_p2_w0  무기 0: 소총
        .dbyt $6E0A                      ; 6E06  -> stage_end_body_walk_away_p2_w0  무기 2: 레이저, 스프레드
        .dbyt $6E0A                      ; 6E08  -> stage_end_body_walk_away_p2_w0  무기 4: 기관총, 파이어
; [stage_end_body_walk_away_p2_w0]
        .byte $C8,$10                    ; 6E0A  종류 1: 부분 0만, 6프레임
        .byte $90,$0B,$94,$0B,$98,$0B,$9C,$0B ; 6E0C
        .byte $A0,$0B,$A4,$8B            ; 6E14
        .dbyt $6E76                      ; 6E18  -> unused_sprite_script_6e74_loop
; [stage_end_legs_walk_away_p2]
        .dbyt $6E20                      ; 6E1A  -> stage_end_legs_walk_away_p2_w0  무기 0: 소총
        .dbyt $6E3C                      ; 6E1C  -> stage_end_legs_walk_away_p2_w2  무기 2: 레이저, 스프레드
        .dbyt $6E58                      ; 6E1E  -> stage_end_legs_walk_away_p2_w4  무기 4: 기관총, 파이어
; [stage_end_legs_walk_away_p2_w0]
        .byte $C8,$40                    ; 6E20  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $A8,$A9,$8E,$0B            ; 6E22
        .byte $AA,$AB,$14,$0B            ; 6E26
        .byte $AC,$AD,$8E,$0B            ; 6E2A
        .byte $AE,$AF,$14,$0B            ; 6E2E
        .byte $B0,$B1,$8E,$0B            ; 6E32
        .byte $B2,$B3,$14,$8B            ; 6E36
        .dbyt $6E76                      ; 6E3A  -> unused_sprite_script_6e74_loop
; [stage_end_legs_walk_away_p2_w2]
        .byte $C8,$40                    ; 6E3C  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $BA,$BB,$16,$0B            ; 6E3E
        .byte $BC,$BD,$17,$0B            ; 6E42
        .byte $BE,$BF,$16,$0B            ; 6E46
        .byte $C0,$C1,$17,$0B            ; 6E4A
        .byte $C2,$C3,$16,$0B            ; 6E4E
        .byte $C4,$C5,$17,$8B            ; 6E52
        .dbyt $6E76                      ; 6E56  -> unused_sprite_script_6e74_loop
; [stage_end_legs_walk_away_p2_w4]
        .byte $C8,$40                    ; 6E58  종류 4: 하반부, 부분 1-3, 6프레임
        .byte $A8,$B4,$8E,$0B            ; 6E5A
        .byte $AA,$B5,$15,$0B            ; 6E5E
        .byte $AC,$B6,$8E,$0B            ; 6E62
        .byte $AE,$B7,$15,$0B            ; 6E66
        .byte $B0,$B8,$8E,$0B            ; 6E6A
        .byte $B2,$B9,$15,$8B            ; 6E6E
        .dbyt $6E76                      ; 6E72  -> unused_sprite_script_6e74_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_6e74]
        .byte $88,$82                    ; 6E74  종류 8: 부분 4개, 4프레임, 포인터 없음
; [unused_sprite_script_6e74_loop]
        .byte $08,$06,$07,$3F,$0B        ; 6E76
        .byte $74,$3F,$3F,$3F,$0A        ; 6E7B
        .byte $78,$3F,$3F,$3F,$09        ; 6E80
        .byte $7C,$3F,$3F,$3F,$FF        ; 6E85

; bankA_foe_sprites - 시작 주소 $6E8A, 뱅크 A
; 보병의 스프라이트 스크립트.

; 보병 유형 1, 2가 달림(A614 A670 A6F7 A746)
; [foe_run_gunner_script]
        .byte $88,$50                    ; 6E8A  종류 5: 부분 3개, 6프레임
; [foe_run_gunner_script_loop]
        .byte $00,$18,$20,$06            ; 6E8C
        .byte $04,$19,$21,$06            ; 6E90
        .byte $08,$1A,$22,$06            ; 6E94
        .byte $0C,$1B,$23,$06            ; 6E98
        .byte $10,$1C,$24,$06            ; 6E9C
        .byte $14,$1D,$25,$86            ; 6EA0
        .dbyt $6E8C                      ; 6EA4  -> foe_run_gunner_script_loop

; 달리는 보병이 점프(A56F A5FE A6D7 AACE)
; [foe_jump_script]
        .byte $88,$00                    ; 6EA6  종류 0: 부분 3개, 4프레임, 포인터 없음
        .byte $64,$74,$75,$06            ; 6EA8
        .byte $68,$76,$77,$16            ; 6EAC
        .byte $6C,$78,$79,$7F            ; 6EB0
        .byte $6C,$78,$79,$FF            ; 6EB4

; 읽는 곳을 찾지 못함
; [unused_sprite_script_6eb8]
        .byte $88,$00                    ; 6EB8  종류 0: 부분 3개, 4프레임, 포인터 없음
        .byte $7C,$88,$89,$06            ; 6EBA
        .byte $80,$8A,$8B,$0A            ; 6EBE
        .byte $84,$8C,$8D,$0A            ; 6EC2
        .byte $7C,$88,$89,$FF            ; 6EC6

; 보병이 물에 가라앉음(foe_sink, A589)
; [foe_sink_script]
        .byte $88,$01                    ; 6ECA  종류 0: 부분 3개, 4프레임, 포인터 없음
        .byte $A8,$3F,$3F,$0A            ; 6ECC
        .byte $AC,$3F,$3F,$06            ; 6ED0
        .byte $B0,$3F,$3F,$08            ; 6ED4
        .byte $B4,$3F,$3F,$FF            ; 6ED8

; 보병이 맞음; 4, $14, $15 를 뺀 모든 유형(foe_die_start, AC17)
; [foe_die_script]
        .byte $88,$01                    ; 6EDC  종류 0: 부분 3개, 9프레임, 포인터 없음
        .byte $28,$3E,$3F,$08            ; 6EDE
        .byte $2C,$3F,$3F,$06            ; 6EE2
        .byte $1C,$3F,$3F,$05            ; 6EE6
        .byte $20,$3F,$3F,$05            ; 6EEA
        .byte $24,$3F,$3F,$05            ; 6EEE
        .byte $0C,$3F,$3F,$05            ; 6EF2
        .byte $10,$3F,$3F,$04            ; 6EF6
        .byte $14,$3F,$3F,$03            ; 6EFA
        .byte $18,$3F,$3F,$FF            ; 6EFE

; 보병 유형 1, 낮게 쏘려고 기다림(A5E1 A65E). 포인터 없는 끝 표시, 영향 없음(analysis/bugs/boss.md); 첫 프레임이 134 프레임 동안 이어져 충분히 길다
; [foe1_wait_pic]
        .byte $88,$20                    ; 6F02  종류 2: 부분 3개, 1프레임, 포인터 없음
        .byte $5C,$1F,$26,$86            ; 6F04

; 보병 유형 1 발사(A64F). 여기도 포인터 없음
; [foe1_fire_pic]
        .byte $88,$20                    ; 6F08  종류 2: 부분 3개, 1프레임, 포인터 없음
        .byte $60,$1F,$27,$86            ; 6F0A

; 보병 유형 2, 3이 서 있음(A6BA A734 A78B A82B). 포인터 없음; 뒤의 워드는 foe3_fire_by_dir 의 항목 0
; [foe_stand_pic]
        .byte $88,$00                    ; 6F0E  종류 0: 부분 3개, 1프레임, 포인터 없음
; [foe_stand_pic_loop]
        .byte $58,$1F,$56,$86            ; 6F10

; 보병 유형 3 발사(A7C6). 인덱스: 방향 -3 (0-7)
; [foe3_fire_by_dir]
        .dbyt $6F24                      ; 6F14  -> foe3_fire_script_0  방향 0
        .dbyt $6F4E                      ; 6F16  -> foe3_fire_script_1  방향 1
        .dbyt $6F32                      ; 6F18  -> foe3_fire_script_2  방향 2
        .dbyt $6F4E                      ; 6F1A  -> foe3_fire_script_1  방향 3
        .dbyt $6F24                      ; 6F1C  -> foe3_fire_script_0  방향 4
        .dbyt $6F40                      ; 6F1E  -> foe3_fire_script_5  방향 5
        .dbyt $6F40                      ; 6F20  -> foe3_fire_script_5  방향 6
        .dbyt $6F40                      ; 6F22  -> foe3_fire_script_5  방향 7
; [foe3_fire_script_0]
        .byte $88,$00                    ; 6F24  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $30,$4A,$4B,$06            ; 6F26
        .byte $34,$4C,$4D,$06            ; 6F2A
        .byte $30,$4A,$4B,$FF            ; 6F2E
; [foe3_fire_script_2]
        .byte $88,$F0                    ; 6F32  종류 F: 부분 3개, 3프레임, 포인터 없음
        .byte $40,$52,$53,$06            ; 6F34
        .byte $44,$54,$55,$06            ; 6F38
        .byte $40,$52,$53,$FF            ; 6F3C
; [foe3_fire_script_5]
        .byte $88,$00                    ; 6F40  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $28,$48,$1F,$06            ; 6F42
        .byte $2C,$49,$1F,$06            ; 6F46
        .byte $28,$48,$1F,$FF            ; 6F4A
; [foe3_fire_script_1]
        .byte $88,$00                    ; 6F4E  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $38,$4E,$4F,$06            ; 6F50
        .byte $3C,$50,$51,$06            ; 6F54
        .byte $38,$4E,$4F,$FF            ; 6F58

; 달리는 보병(foe_start_run A50C, 그리고 A596 AAE4 AB95)
; [foe_run_script]
        .byte $88,$00                    ; 6F5C  종류 0: 부분 3개, 6프레임
; [foe_run_script_loop]
        .byte $A0,$9C,$9D,$06            ; 6F5E
        .byte $A4,$9E,$9F,$06            ; 6F62
        .byte $A8,$B8,$B9,$06            ; 6F66
        .byte $AC,$BA,$BB,$06            ; 6F6A
        .byte $B0,$BC,$BD,$06            ; 6F6E
        .byte $B4,$BE,$BF,$86            ; 6F72
        .dbyt $6F5E                      ; 6F76  -> foe_run_script_loop

; 보병 유형 $0B 서 있음(AAAF AB7D)
; [foeB_stand_pic]
        .byte $88,$00                    ; 6F78  종류 0: 부분 3개, 1프레임, 포인터 없음
        .byte $C0,$D4,$1F,$FF            ; 6F7A

; 보병 유형 $0B 던짐(AB37); 유형 2, 3의 서 있는 그림으로 끝남
; [foeB_throw_script]
        .byte $88,$00                    ; 6F7E  종류 0: 부분 3개, 4프레임
        .byte $C4,$1F,$D5,$06            ; 6F80
        .byte $C8,$D6,$D7,$06            ; 6F84
        .byte $CC,$D8,$D9,$06            ; 6F88
        .byte $D0,$DA,$DB,$86            ; 6F8C
        .dbyt $6F10                      ; 6F90  -> foe_stand_pic_loop

; 보병 유형 $0C 발사(ACB0)
; [foeC_fire_script]
        .byte $88,$20                    ; 6F92  종류 2: 부분 3개, 3프레임, 포인터 없음
        .byte $E0,$EA,$EB,$0C            ; 6F94
        .byte $E4,$EC,$ED,$0C            ; 6F98
        .byte $E0,$EA,$EB,$FF            ; 6F9C

; 보병 유형 $0C 기다림(ACA6 ACF0)
; [foeC_wait_pic]
        .byte $88,$20                    ; 6FA0  종류 2: 부분 3개, 1프레임, 포인터 없음
        .byte $DC,$E8,$E9,$FF            ; 6FA2

; 보병 유형 4, 7, 닫힌 그림 또는 첫 그림(A8A5 A97C AA16)
; [foe7_closed_script]
        .byte $88,$B1                    ; 6FA6  종류 B: 부분 1개, 4프레임
; [foe7_closed_script_loop]
        .byte $B8,$09,$BC,$09,$C0,$09,$C4,$89 ; 6FA8
        .dbyt $6FA8                      ; 6FB0  -> foe7_closed_script_loop

; 보병 유형 7 닫힘(AA01)
; [foe7_closing_script]
        .byte $88,$01                    ; 6FB2  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $38,$3C,$3D,$0C            ; 6FB4
        .byte $34,$3F,$3F,$0C            ; 6FB8
        .byte $30,$3F,$3F,$FF            ; 6FBC

; 보병 유형 7 열림(A998)
; [foe7_opening_script]
        .byte $88,$01                    ; 6FC0  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $30,$3F,$3F,$0C            ; 6FC2
        .byte $34,$3F,$3F,$0C            ; 6FC6
        .byte $38,$3C,$3D,$FF            ; 6FCA

; 보병 유형 7, 쏜 뒤(A9E7)
; [foe7_fired_script]
        .byte $88,$01                    ; 6FCE  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $38,$3C,$3D,$06            ; 6FD0
        .byte $5C,$A4,$A5,$06            ; 6FD4
        .byte $38,$3C,$3D,$FF            ; 6FD8

; 읽는 곳을 찾지 못함
; [unused_sprite_script_6fdc]
        .byte $88,$B1                    ; 6FDC  종류 B: 부분 1개, 5프레임, 포인터 없음
        .byte $C8,$06,$CC,$06,$D0,$06,$D4,$06 ; 6FDE
        .byte $A0,$FF                    ; 6FE6

; 보병 유형 4, 점프 전(A8BF)
; [foe4_before_jump_script]
        .byte $88,$02                    ; 6FE8  종류 0: 부분 3개, 8프레임
        .byte $80,$3F,$3F,$06            ; 6FEA
        .byte $84,$3F,$3F,$06            ; 6FEE
        .byte $88,$3F,$3F,$06            ; 6FF2
        .byte $8C,$3F,$3F,$06            ; 6FF6
        .byte $90,$3F,$3F,$06            ; 6FFA
        .byte $94,$3F,$3F,$06            ; 6FFE
        .byte $98,$B4,$B5,$06            ; 7002
; [foe4_before_jump_script_step7]
        .byte $9C,$B6,$B7,$86            ; 7006
        .dbyt $7006                      ; 700A  -> foe4_before_jump_script_step7

; 보병 유형 4 착지(A8FC)
; [foe4_landing_pic]
        .byte $88,$02                    ; 700C  종류 0: 부분 3개, 1프레임, 포인터 없음
        .byte $A0,$A4,$A5,$FF            ; 700E

; 보병 유형 4 공격(A90E A930)
; [foe4_strike_script]
        .byte $88,$02                    ; 7012  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $A8,$A6,$A7,$08            ; 7014
        .byte $AC,$B8,$B9,$08            ; 7018
        .byte $B0,$BA,$BB,$FF            ; 701C

; 읽는 곳을 찾지 못함
; [unused_sprite_script_7020]
        .byte $88,$01                    ; 7020  종류 0: 부분 3개, 2프레임, 포인터 없음
        .byte $00,$08,$09,$06            ; 7022
        .byte $04,$0A,$0B,$FF            ; 7026

; 보병 유형 $0A 열림(ADD6)
; [foeA_open_script]
        .byte $88,$01                    ; 702A  종류 0: 부분 3개, 4프레임, 포인터 없음
        .byte $A0,$3F,$3F,$06            ; 702C
        .byte $50,$A6,$3F,$06            ; 7030
        .byte $54,$A7,$3F,$06            ; 7034
        .byte $58,$FE,$FF,$FF            ; 7038

; 보병 유형 $0A 닫힘(AE83)
; [foeA_close_script]
        .byte $88,$01                    ; 703C  종류 0: 부분 3개, 4프레임, 포인터 없음
        .byte $58,$FE,$FF,$06            ; 703E
        .byte $54,$A7,$3F,$06            ; 7042
        .byte $50,$A6,$3F,$06            ; 7046
        .byte $A0,$3F,$3F,$FF            ; 704A

; 보병 유형 $0A 열린 채 있음(AE61)
; [foeA_open_pic]
        .byte $88,$01                    ; 704E  종류 0: 부분 3개, 1프레임
; [foeA_open_pic_loop]
        .byte $58,$FE,$FF,$FF            ; 7050
        .dbyt $7050                      ; 7054  -> foeA_open_pic_loop

; 보병 유형 $0A, 수평으로 발사(AE19)
; [foeA_fire_level_script]
        .byte $88,$01                    ; 7056  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $D8,$F8,$F9,$06            ; 7058
        .byte $DC,$FA,$FB,$06            ; 705C
        .byte $D8,$F8,$F9,$FF            ; 7060

; 보병 유형 $0A, 나머지 모든 방향으로 발사(AE22)
; [foeA_fire_other_script]
        .byte $88,$01                    ; 7064  종류 0: 부분 3개, 3프레임, 포인터 없음
        .byte $E0,$FC,$3F,$06            ; 7066
        .byte $E4,$FD,$3F,$06            ; 706A
        .byte $E0,$FC,$3F,$FF            ; 706E

; 보병 유형 $0E 열림(ADC8)
; [foeE_open_script]
        .byte $88,$B1                    ; 7072  종류 B: 부분 1개, 3프레임, 포인터 없음
        .byte $E8,$06,$EC,$06,$F0,$FF    ; 7074

; 보병 유형 $0E 닫힘(AE8C)
; [foeE_close_script]
        .byte $88,$B1                    ; 707A  종류 B: 부분 1개, 3프레임, 포인터 없음
        .byte $F0,$06,$EC,$06,$E8,$FF    ; 707C

; 보병 유형 $0E 발사(AE3F)
; [foeE_fire_script]
        .byte $88,$B1                    ; 7082  종류 B: 부분 1개, 3프레임, 포인터 없음
        .byte $F0,$06,$F4,$06,$F0,$FF    ; 7084

; 보병 유형 $0E 열린 채 있음(AE6A)
; [foeE_open_pic]
        .byte $88,$B1                    ; 708A  종류 B: 부분 1개, 1프레임
; [foeE_open_pic_loop]
        .byte $F0,$FF                    ; 708C
        .dbyt $708C                      ; 708E  -> foeE_open_pic_loop

; 적 탄의 폭발(A1E8 A344 A38A B0BC)
; [eshot_explosion_script]
        .byte $88,$B0                    ; 7090  종류 B: 부분 1개, 6프레임, 포인터 없음
        .byte $E8,$06,$EC,$06,$F0,$06,$F4,$06 ; 7092
        .byte $F8,$06,$FC,$FF            ; 709A

; 통로 보병 유형 2: 다섯 명 무리가 달림(B355)
; [cfoe2_run_script]
        .byte $88,$B3                    ; 709E  종류 B: 부분 1개, 6프레임
; [cfoe2_run_script_loop]
        .byte $44,$06,$48,$06,$4C,$06,$50,$06 ; 70A0
        .byte $54,$06,$58,$86            ; 70A8
        .dbyt $70A0                      ; 70AC  -> cfoe2_run_script_loop

; 통로 보병이 걸음(B178)
; [cfoe_walk_script]
        .byte $88,$B3                    ; 70AE  종류 B: 부분 1개, 6프레임
; [cfoe_walk_script_loop]
        .byte $5C,$06,$60,$06,$64,$06,$68,$06 ; 70B0
        .byte $6C,$06,$70,$86            ; 70B8
        .dbyt $70B0                      ; 70BC  -> cfoe_walk_script_loop

; 통로 보병이 점프 뒤 서 있음(B2C0 B529)
; [cfoe_stand_script]
        .byte $88,$B3                    ; 70BE  종류 B: 부분 1개, 3프레임, 포인터 없음
        .byte $74,$06,$78,$06,$74,$FF    ; 70C0

; 통로 보병 유형 1 점프(B29F B2EC)
; [cfoe1_jump_script]
        .byte $88,$B3                    ; 70C6  종류 B: 부분 1개, 8프레임, 포인터 없음
        .byte $80,$06,$84,$06,$88,$06,$8C,$06 ; 70C8
        .byte $90,$06,$94,$06,$98,$06,$9C,$FF ; 70D0

; 읽는 곳을 찾지 못함
; [unused_sprite_script_70d8]
        .byte $88,$B3                    ; 70D8  종류 B: 부분 1개, 4프레임
        .byte $D0,$06                    ; 70DA
; [unused_sprite_script_70d8_step1]
        .byte $D4,$06,$D8,$06,$D4,$86    ; 70DC
        .dbyt $70DC                      ; 70E2  -> unused_sprite_script_70d8_step1

; 통로 보병이 맞음(B465)
; [cfoe_die_script]
        .byte $88,$B3                    ; 70E4  종류 B: 부분 1개, 11프레임, 포인터 없음
        .byte $A0,$06,$A4,$06,$A8,$06,$AC,$06 ; 70E6
        .byte $B0,$06,$B4,$06,$B8,$06,$BC,$06 ; 70EE
        .byte $C0,$06,$C4,$06,$C8,$FF    ; 70F6

; 핵이 있는 모든 미로 방의 정지 스프라이트(core_state_start, C91B)
; [core_room_sprites_1]
        .byte $88,$03                    ; 70FC  종류 0: 부분 3개, 1프레임
; [core_room_sprites_1_loop]
        .byte $CC,$FA,$FB,$86            ; 70FE
        .dbyt $70FE                      ; 7102  -> core_room_sprites_1_loop

; 핵이 있는 모든 미로 방의 정지 스프라이트, 다른 묶음(C912)
; [core_room_sprites_2]
        .byte $88,$03                    ; 7104  종류 0: 부분 3개, 1프레임
; [core_room_sprites_2_loop]
        .byte $7C,$F8,$F9,$86            ; 7106
        .dbyt $7106                      ; 710A  -> core_room_sprites_2_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_710c]
        .byte $88,$00                    ; 710C  종류 0: 부분 3개, 7프레임, 포인터 없음
        .byte $90,$1F,$1F,$06            ; 710E
        .byte $94,$1F,$1F,$06            ; 7112
        .byte $98,$1F,$1F,$06            ; 7116
        .byte $F0,$1F,$1F,$06            ; 711A
        .byte $F4,$1F,$1F,$06            ; 711E
        .byte $F8,$EE,$EF,$06            ; 7122
        .byte $7C,$88,$89,$FF            ; 7126

; 탄 유형 3이 꼭대기에서 터짐(A252)
; [eshot3_burst_script]
        .byte $88,$B1                    ; 712A  종류 B: 부분 1개, 8프레임, 포인터 없음
        .byte $50,$04,$58,$04,$5C,$04,$60,$0E ; 712C
        .byte $64,$0F,$5C,$0A,$58,$06,$50,$FF ; 7134

; 탄 유형 4 폭발(A2FF)
; [eshot4_explosion_script]
        .byte $80,$C1                    ; 713C  종류 C: 부분 1개, 7프레임, 포인터 없음
        .byte $43,$06,$44,$06,$45,$06,$46,$06 ; 713E
        .byte $47,$06,$44,$06,$43,$FF    ; 7146

; 보병 유형 $0B 가 던진 탄(AB2F)
; [foeB_shot_script]
        .byte $80,$C2                    ; 714C  종류 C: 부분 1개, 4프레임
; [foeB_shot_script_loop]
        .byte $C3,$02,$C4,$02,$C5,$02,$C6,$86 ; 714E
        .dbyt $714E                      ; 7156  -> foeB_shot_script_loop

; 보병 유형 7의 탄(A9DA). 영향 없는 데이터 오류, 로켓은 애니메이션을 돌리지 않는다(analysis/bugs/foes.md): 넷째 지속 시간이 84 가 아니라 04 이다: 포인터 바이트 71 5A 가 프레임(코드 $71, 90 프레임)으로 재생되고, 이어서 86 DA; 그 뒤에 읽는 포인터는 C186
; [foe7_shot_script]
        .byte $80,$C2                    ; 7158  종류 C: 부분 1개, 4프레임
; [foe7_shot_script_loop]
        .byte $F8,$04,$F9,$04,$FA,$04,$FB,$04 ; 715A
        .dbyt $715A                      ; 7162  -> foe7_shot_script_loop

; 터진 탄 유형 3의 조각(A2AD). 포인터 없는 끝 표시, 영향 없음(analysis/bugs/boss.md); 첫 프레임이 134 프레임 동안 이어짐
; [eshot3_piece_pic]
        .byte $86,$DA                    ; 7164  종류 D: 부분 1개, 1프레임, 포인터 없음
        .byte $C1,$86                    ; 7166

; 보통 적 탄, 깜박이며 나타나 그대로 있음(A08A EFE5)
; [eshot_script]
        .byte $86,$DA                    ; 7168  종류 D: 부분 1개, 4프레임
        .byte $D0,$04,$D1,$04,$D2,$04    ; 716A
; [eshot_script_step3]
        .byte $C0,$86                    ; 7170
        .dbyt $7170                      ; 7172  -> eshot_script_step3

; 보병 유형 $0C 의 탄(ACD7)과 +2의 b0이 선 통로 탄(B24F)
; [eshot_large_pic]
        .byte $80,$C2                    ; 7174  종류 C: 부분 1개, 1프레임
; [eshot_large_pic_loop]
        .byte $C2,$86                    ; 7176
        .dbyt $7176                      ; 7178  -> eshot_large_pic_loop

; +2의 b0이 꺼진 통로 탄(B247)
; [cshot_small_pic]
        .byte $80,$DA                    ; 717A  종류 D: 부분 1개, 1프레임
; [cshot_small_pic_loop]
        .byte $CF,$86                    ; 717C
        .dbyt $717C                      ; 717E  -> cshot_small_pic_loop

; 플레이어 탄이 맞은 자리의 섬광(93D8 93F8)
; [pshot_flash_script]
        .byte $86,$DA                    ; 7180  종류 D: 부분 1개, 7프레임, 포인터 없음
        .byte $C8,$04,$C9,$04,$CA,$04,$CB,$04 ; 7182
        .byte $CC,$04,$CD,$04,$CE,$FF    ; 718A

; 읽는 곳을 찾지 못함
; [unused_sprite_script_7190]
        .byte $88,$30                    ; 7190  종류 3: 하반부, 부분 1-3, 4프레임, 포인터 없음
        .byte $00,$18,$19,$06            ; 7192
        .byte $04,$1A,$1B,$06            ; 7196
        .byte $10,$20,$21,$06            ; 719A
        .byte $14,$22,$23,$FF            ; 719E

; 읽는 곳을 찾지 못함
; [unused_sprite_script_71a2]
        .byte $88,$30                    ; 71A2  종류 3: 하반부, 부분 1-3, 4프레임, 포인터 없음
        .byte $14,$22,$23,$06            ; 71A4
        .byte $10,$20,$21,$06            ; 71A8
        .byte $04,$1A,$1B,$06            ; 71AC
        .byte $00,$18,$19,$F6            ; 71B0

; 읽는 곳을 찾지 못함
; [unused_sprite_script_71b4]
        .byte $88,$30                    ; 71B4  종류 3: 하반부, 부분 1-3, 1프레임, 포인터 없음
        .byte $00,$18,$19,$86            ; 71B6

; 읽는 곳을 찾지 못함
; [unused_sprite_script_71ba]
        .byte $88,$B0                    ; 71BA  종류 B: 부분 1개, 6프레임, 포인터 없음
        .byte $E8,$06,$EC,$06,$F0,$06,$F4,$06 ; 71BC
        .byte $F8,$06,$FC,$FF            ; 71C4

; 읽는 곳을 찾지 못함
; [unused_sprite_script_71c8]
        .byte $80,$CA                    ; 71C8  종류 C: 부분 1개, 4프레임
; [unused_sprite_script_71c8_loop]
        .byte $FB,$05,$F8,$05,$F9,$05,$FA,$86 ; 71CA
        .dbyt $71CA                      ; 71D2  -> unused_sprite_script_71c8_loop

; 탄 유형 5(A31A)와 연발 적의 탄(DFD4)
; [eshot5_script]
        .byte $80,$D2                    ; 71D4  종류 D: 부분 1개, 4프레임
; [eshot5_script_loop]
        .byte $FC,$05,$FD,$05,$FE,$05,$FF,$86 ; 71D6
        .dbyt $71D6                      ; 71DE  -> eshot5_script_loop

; 스테이지 = 3일 때의 보통 적 탄(A093 EFEE)
; [eshot_stage3_pic]
        .byte $86,$DA                    ; 71E0  종류 D: 부분 1개, 1프레임
; [eshot_stage3_pic_loop]
        .byte $F7,$86                    ; 71E2
        .dbyt $71E2                      ; 71E4  -> eshot_stage3_pic_loop

; 포물선 탄: 유형 8(A35A), 통로 유형 1(B0D4)
; [eshot8_script]
        .byte $80,$C2                    ; 71E6  종류 C: 부분 1개, 10프레임
        .byte $DE,$05,$DF,$05,$E6,$05    ; 71E8
; [eshot8_script_step3]
        .byte $E7,$05,$EE,$05,$EF,$05,$F6,$05 ; 71EE
        .byte $D7,$05,$FA,$05,$FB,$86    ; 71F6
        .dbyt $71EE                      ; 71FC  -> eshot8_script_step3

; 보병 유형 4가 맞음(AC1C)
; [foe4_die_script]
        .byte $C8,$00                    ; 71FE  종류 0: 부분 3개, 8프레임, 포인터 없음
        .byte $C4,$5F,$5F,$06            ; 7200
        .byte $C8,$5F,$5F,$06            ; 7204
        .byte $CC,$5F,$5F,$06            ; 7208
        .byte $24,$3F,$3F,$06            ; 720C
        .byte $0C,$3F,$3F,$06            ; 7210
        .byte $10,$3F,$3F,$06            ; 7214
        .byte $14,$3F,$3F,$06            ; 7218
        .byte $18,$3F,$3F,$FF            ; 721C

; 느린 통로 탄(B258)
; [cshot_slow_script]
        .byte $80,$C3                    ; 7220  종류 C: 부분 1개, 3프레임
; [cshot_slow_script_loop]
        .byte $FC,$06,$FD,$06,$FE,$86    ; 7222
        .dbyt $7222                      ; 7228  -> cshot_slow_script_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_722a]
        .byte $C8,$B0                    ; 722A  종류 B: 부분 1개, 4프레임
; [unused_sprite_script_722a_loop]
        .byte $20,$04,$24,$04,$28,$04,$2C,$86 ; 722C
        .dbyt $722C                      ; 7234  -> unused_sprite_script_722a_loop

; 보병 $20 달림(B5B2)
; [foe20_run_script]
        .byte $C8,$B2                    ; 7236  종류 B: 부분 1개, 6프레임
; [foe20_run_script_loop]
        .byte $38,$06,$3C,$06,$40,$06,$44,$06 ; 7238
        .byte $48,$06,$4C,$86            ; 7240
        .dbyt $7238                      ; 7244  -> foe20_run_script_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_7246]
        .byte $C8,$B2                    ; 7246  종류 B: 부분 1개, 7프레임
; [unused_sprite_script_7246_loop]
        .byte $54,$06,$58,$06,$5C,$06,$60,$06 ; 7248
        .byte $64,$06,$68,$06,$6C,$86    ; 7250
        .dbyt $7248                      ; 7256  -> unused_sprite_script_7246_loop

; 보병 $20 점프(B5F2)
; [foe20_jump_script]
        .byte $C8,$02                    ; 7258  종류 0: 부분 3개, 5프레임
        .byte $50,$87,$87,$0A            ; 725A
        .byte $74,$87,$87,$0C            ; 725E
        .byte $78,$87,$87,$0A            ; 7262
        .byte $7C,$85,$86,$06            ; 7266
; [foe20_jump_script_step4]
        .byte $80,$CA,$CB,$FF            ; 726A
        .dbyt $726A                      ; 726E  -> foe20_jump_script_step4

; 보병 $21 달림(B620 B6BF)
; [foe21_run_script]
        .byte $C8,$B2                    ; 7270  종류 B: 부분 1개, 6프레임
; [foe21_run_script_loop]
        .byte $88,$06,$8C,$06,$90,$06,$94,$06 ; 7272
        .byte $98,$06,$9C,$86            ; 727A
        .dbyt $7272                      ; 727E  -> foe21_run_script_loop

; 읽는 곳을 찾지 못함
; [unused_sprite_script_7280]
        .byte $C8,$B2                    ; 7280  종류 B: 부분 1개, 6프레임, 포인터 없음
        .byte $AC,$06,$B0,$06,$B4,$06,$64,$06 ; 7282
        .byte $68,$06,$6C,$FF            ; 728A

; 보병 $21 발사(B6A7)
; [foe21_fire_script]
        .byte $C8,$B2                    ; 728E  종류 B: 부분 1개, 4프레임, 포인터 없음
        .byte $A8,$04,$A0,$05,$A4,$05,$A0,$FF ; 7290

; 보병 유형 $14 를 나르는 물체(AF43)
; [foe14_carrier_script]
        .byte $C8,$22                    ; 7298  종류 2: 부분 3개, 2프레임
; [foe14_carrier_script_loop]
        .byte $CC,$D4,$D5,$06            ; 729A
        .byte $D0,$D6,$D7,$86            ; 729E
        .dbyt $729A                      ; 72A2  -> foe14_carrier_script_loop

; 보병 유형 $14, $15 가 맞음(AC21)
; [foe14_die_script]
        .byte $88,$01                    ; 72A4  종류 0: 부분 3개, 5프레임, 포인터 없음
        .byte $24,$3F,$3F,$05            ; 72A6
        .byte $0C,$3F,$3F,$05            ; 72AA
        .byte $10,$3F,$3F,$04            ; 72AE
        .byte $14,$3F,$3F,$03            ; 72B2
        .byte $18,$3F,$3F,$FF            ; 72B6

; 명중 뒤의 폭발(foe_die_with, AC3E)
; [foe_explosion_script]
        .byte $C8,$B2                    ; 72BA  종류 B: 부분 1개, 7프레임, 포인터 없음
        .byte $00,$06,$04,$06,$08,$06,$0C,$06 ; 72BC
        .byte $10,$06,$14,$06,$18,$FF    ; 72C4

; 6809 코드 72CA-72FC, 실행되지 않음: comp_start (code2/sprite_engine.asm), comp_start_frame (code2/sprite_engine.asm), comp_start_lower_by_dir
; (code2/sprite_engine.asm), comp_start_lower (code2/sprite_engine.asm), comp_start_lower_frame (code2/sprite_engine.asm)
        .byte $33,$42,$EF,$1A,$A6,$5F,$44,$44,$44,$44,$A7,$04,$48,$10,$8E,$72
        .byte $FD,$AD,$B6,$7E,$74,$96,$E6,$1D,$58,$EE,$C5,$33,$42,$EF,$88,$12
        .byte $A6,$5F,$44,$44,$44,$44,$A7,$88,$1C,$48,$10,$8E,$72,$FD,$AD,$B6
        .byte $7E,$74,$96

; 종류 0-F별 불러오기 루틴
; [comp_load_table]
        .dbyt $731D                      ; 72FD  -> comp_load_parts012
        .dbyt $7398                      ; 72FF  -> comp_load_part0
        .dbyt $731D                      ; 7301  -> comp_load_parts012
        .dbyt $734D                      ; 7303  -> comp_load_parts123
        .dbyt $734D                      ; 7305  -> comp_load_parts123
        .dbyt $731D                      ; 7307  -> comp_load_parts012
        .dbyt $734D                      ; 7309  -> comp_load_parts123
        .dbyt $734D                      ; 730B  -> comp_load_parts123
        .dbyt $7378                      ; 730D  -> comp_load_parts0123
        .dbyt $7378                      ; 730F  -> comp_load_parts0123
        .dbyt $7378                      ; 7311  -> comp_load_parts0123
        .dbyt $7398                      ; 7313  -> comp_load_part0
        .dbyt $7398                      ; 7315  -> comp_load_part0
        .dbyt $7398                      ; 7317  -> comp_load_part0
        .dbyt $734D                      ; 7319  -> comp_load_parts123
        .dbyt $731D                      ; 731B  -> comp_load_parts012

; 6809 코드 731D-73BD, 실행되지 않음: comp_load_parts012 (code2/sprite_engine.asm), comp_put_codes012 (code2/sprite_engine.asm), comp_load_parts123
; (code2/sprite_engine.asm), comp_load_parts0123 (code2/sprite_engine.asm), comp_load_part0 (code2/sprite_engine.asm), comp_animate
; (code2/sprite_engine.asm)
        .byte $A6,$5E,$84,$F1,$64,$88,$1B,$24,$01,$4C,$A7,$88,$1B,$A7,$88,$33
        .byte $A6,$43,$A7,$1C,$A6,$5E,$64,$03,$24,$01,$4C,$A7,$03,$A6,$C4,$E6
        .byte $5F,$C4,$0F,$ED,$18,$A6,$41,$ED,$88,$10,$A6,$42,$ED,$88,$28,$39
        .byte $86,$80,$A7,$88,$38,$A6,$5E,$84,$F1,$A7,$88,$1B,$A7,$88,$33,$A7
        .byte $88,$4B,$A6,$43,$A7,$88,$14,$A6,$C4,$E6,$5F,$C4,$0F,$ED,$88,$10
        .byte $A6,$41,$ED,$88,$28,$A6,$42,$ED,$88,$40,$39,$86,$80,$A7,$88,$38
        .byte $A6,$5E,$A7,$03,$84,$F1,$A7,$88,$1B,$A7,$88,$33,$A7,$88,$4B,$A6
        .byte $44,$A7,$1C,$8D,$A8,$A6,$43,$ED,$88,$40,$39,$A6,$41,$A7,$1C,$A6
        .byte $5E,$A7,$03,$A6,$C4,$E6,$5F,$C4,$0F,$ED,$18,$39,$A6,$04,$81,$01
        .byte $26,$06,$BD,$76,$50,$A6,$88,$1C,$48,$CE,$73,$BE,$AD,$D6,$7E,$74
        .byte $96

; 종류 0-F별 진행 루틴
; [comp_step_table]
        .dbyt $73DE                      ; 73BE  -> comp_step_parts012
        .dbyt $740E                      ; 73C0  -> comp_step_none
        .dbyt $73DE                      ; 73C2  -> comp_step_parts012
        .dbyt $740F                      ; 73C4  -> comp_step_two_scripts
        .dbyt $740F                      ; 73C6  -> comp_step_two_scripts
        .dbyt $73DE                      ; 73C8  -> comp_step_parts012
        .dbyt $740F                      ; 73CA  -> comp_step_two_scripts
        .dbyt $740F                      ; 73CC  -> comp_step_two_scripts
        .dbyt $7448                      ; 73CE  -> comp_step_parts0123
        .dbyt $7448                      ; 73D0  -> comp_step_parts0123
        .dbyt $7448                      ; 73D2  -> comp_step_parts0123
        .dbyt $747B                      ; 73D4  -> comp_step_part0
        .dbyt $747B                      ; 73D6  -> comp_step_part0
        .dbyt $747B                      ; 73D8  -> comp_step_part0
        .dbyt $740F                      ; 73DA  -> comp_step_two_scripts
        .dbyt $73DE                      ; 73DC  -> comp_step_parts012

; 6809 코드 73DE-74A4, 실행되지 않음: comp_step_parts012 (code2/sprite_engine.asm), comp_step_none (code2/sprite_engine.asm), comp_step_two_scripts
; (code2/sprite_engine.asm), comp_step_parts0123 (code2/sprite_engine.asm), comp_step_part0 (code2/sprite_engine.asm), comp_place
; (code2/sprite_engine.asm)
        .byte $6A,$1C,$26,$2B,$EE,$1A,$33,$44,$E6,$5F,$2A,$0F,$EE,$C4,$A6,$5F
        .byte $47,$47,$47,$47,$A1,$04,$27,$03,$7E,$72,$CC,$EF,$1A,$A6,$43,$84
        .byte $7F,$A7,$1C,$EC,$C4,$A7,$18,$E7,$88,$10,$A6,$42,$A7,$88,$28,$39
        .byte $39,$BD,$74,$7B,$6A,$88,$14,$26,$30,$EE,$88,$12,$33,$44,$E6,$5F
        .byte $2A,$10,$EE,$C4,$A6,$5F,$47,$47,$47,$47,$A1,$88,$1C,$27,$03,$7E
        .byte $72,$E7,$EF,$88,$12,$A6,$43,$84,$7F,$A7,$88,$14,$EC,$C4,$A7,$88
        .byte $10,$E7,$88,$28,$A6,$42,$A7,$88,$40,$39,$6A,$1C,$26,$2E,$EE,$1A
        .byte $33,$45,$E6,$5F,$2A,$0F,$EE,$C4,$A6,$5F,$47,$47,$47,$47,$A1,$04
        .byte $27,$03,$7E,$72,$CC,$EF,$1A,$A6,$44,$84,$7F,$A7,$1C,$EC,$C4,$A7
        .byte $18,$E7,$88,$10,$EC,$42,$A7,$88,$28,$E7,$88,$40,$39,$6A,$1C,$26
        .byte $16,$EE,$1A,$33,$42,$E6,$5F,$2A,$02,$EE,$C4,$EF,$1A,$A6,$41,$84
        .byte $7F,$A7,$1C,$A6,$C4,$A7,$18,$39,$A6,$04,$81,$01,$26,$03,$A6,$88
        .byte $1C,$48,$CE,$74,$A5,$6E,$D6

; 종류 0-F별 배치
; [comp_place_table]
        .dbyt $74C5                      ; 74A5  -> comp_place_0
        .dbyt $751D                      ; 74A7  -> comp_place_none
        .dbyt $751E                      ; 74A9  -> comp_place_2
        .dbyt $7552                      ; 74AB  -> comp_place_3
        .dbyt $7560                      ; 74AD  -> comp_place_4
        .dbyt $756E                      ; 74AF  -> comp_place_5
        .dbyt $758A                      ; 74B1  -> comp_place_6
        .dbyt $75D5                      ; 74B3  -> comp_place_7
        .dbyt $75FA                      ; 74B5  -> comp_place_8
        .dbyt $760F                      ; 74B7  -> comp_place_9
        .dbyt $761C                      ; 74B9  -> comp_place_a
        .dbyt $7650                      ; 74BB  -> comp_flip_part0
        .dbyt $7650                      ; 74BD  -> comp_flip_part0
        .dbyt $7650                      ; 74BF  -> comp_flip_part0
        .dbyt $7629                      ; 74C1  -> comp_place_e
        .dbyt $757C                      ; 74C3  -> comp_place_f

; 6809 코드 74C5-7514, 실행되지 않음: comp_place_0 (code2/sprite_engine.asm), comp_place_parts12 (code2/sprite_engine.asm), comp_flip_parts012
; (code2/sprite_engine.asm)
        .byte $CE,$75,$15,$8D,$17,$EC,$C1,$AB,$14,$A7,$0C,$EB,$16,$E7,$0E,$EC
        .byte $C4,$AB,$14,$A7,$88,$24,$EB,$16,$E7,$88,$26,$39,$A6,$1D,$2A,$19
        .byte $33,$44,$A6,$03,$8A,$20,$A7,$03,$A6,$88,$1B,$8A,$20,$A7,$88,$1B
        .byte $A6,$88,$33,$8A,$20,$A7,$88,$33,$39,$A6,$03,$84,$DF,$A7,$03,$A6
        .byte $88,$1B,$84,$DF,$A7,$88,$1B,$A6,$88,$33,$84,$DF,$A7,$88,$33,$39

; 부분 1, 2의 오프셋. 둘째 줄: 반전
; [comp_offs_0]
        .byte $10,$F0,$00,$F0            ; 7515
        .byte $00,$F0,$10,$F0            ; 7519

; 6809 코드 751D-7549, 실행되지 않음: comp_place_none (code2/sprite_engine.asm), comp_place_2 (code2/sprite_engine.asm)
        .byte $39,$CE,$75,$4A,$BD,$74,$C8,$A6,$1D,$2B,$12,$A6,$14,$8B,$10,$2B
        .byte $1B,$E6,$0C,$CB,$10,$2A,$15,$6F,$08,$6F,$88,$20,$39,$A6,$14,$8B
        .byte $10,$2A,$09,$E6,$0C,$2B,$05,$6F,$08,$6F,$88,$20,$39

; 부분 1, 2의 오프셋. 둘째 줄: 반전
; [comp_offs_2]
        .byte $F0,$00,$F0,$10            ; 754A
        .byte $20,$00,$20,$10            ; 754E

; 6809 코드 7552-755B, 실행되지 않음: comp_place_3 (code2/sprite_engine.asm)
        .byte $CE,$75,$EE,$10,$8E,$75,$5C,$7E,$75,$DC

; 부분 3의 오프셋: 정상, 반전
; [comp_offs_3]
        .byte $F8,$F0                    ; 755C
        .byte $18,$F0                    ; 755E

; 6809 코드 7560-7569, 실행되지 않음: comp_place_4 (code2/sprite_engine.asm)
        .byte $CE,$75,$EE,$10,$8E,$75,$6A,$7E,$75,$DC

; 부분 3의 오프셋: 정상, 반전
; [comp_offs_4]
        .byte $08,$E8                    ; 756A
        .byte $08,$E8                    ; 756C

; 6809 코드 756E-7573, 실행되지 않음: comp_place_5 (code2/sprite_engine.asm)
        .byte $CE,$75,$74,$7E,$74,$C8

; 부분 1, 2의 오프셋. 둘째 줄: 반전
; [comp_offs_5]
        .byte $00,$F0,$F0,$00            ; 7574
        .byte $10,$F0,$20,$00            ; 7578

; 6809 코드 757C-7581, 실행되지 않음: comp_place_f (code2/sprite_engine.asm)
        .byte $CE,$75,$82,$7E,$74,$C8

; 부분 1, 2의 오프셋. 둘째 줄: 반전
; [comp_offs_f]
        .byte $10,$F0,$10,$E0            ; 7582
        .byte $00,$F0,$00,$E0            ; 7586

; 6809 코드 758A-75BC, 실행되지 않음: comp_place_6 (code2/sprite_engine.asm), comp_place_part3_dir (code2/sprite_engine.asm), comp_flip_part3
; (code2/sprite_engine.asm)
        .byte $CE,$75,$BD,$BD,$74,$C8,$8D,$13,$CE,$75,$C5,$A6,$1D,$48,$EC,$C6
        .byte $AB,$14,$A7,$88,$3C,$EB,$16,$E7,$88,$3E,$39,$A6,$1D,$2A,$0B,$31
        .byte $22,$A6,$88,$4B,$8A,$20,$A7,$88,$4B,$39,$A6,$88,$4B,$84,$DF,$A7
        .byte $88,$4B,$39

; 부분 1, 2의 오프셋. 둘째 줄: 반전
; [comp_offs_6]
        .byte $10,$F8,$00,$F8            ; 75BD
        .byte $00,$F8,$10,$F8            ; 75C1

; 부분 3의 오프셋, 방향 0-7마다 한 쌍
; [comp_offs_6_part3]
        .byte $20,$F8                    ; 75C5
        .byte $10,$08                    ; 75C7
        .byte $00,$00                    ; 75C9
        .byte $00,$08                    ; 75CB
        .byte $F0,$F8                    ; 75CD
        .byte $F8,$E8                    ; 75CF
        .byte $00,$00                    ; 75D1
        .byte $18,$E8                    ; 75D3

; 6809 코드 75D5-75ED, 실행되지 않음: comp_place_7 (code2/sprite_engine.asm), comp_place_parts123 (code2/sprite_engine.asm)
        .byte $CE,$75,$EE,$10,$8E,$75,$F6,$BD,$74,$C8,$8D,$C4,$EC,$A4,$AB,$14
        .byte $A7,$88,$3C,$EB,$16,$E7,$88,$3E,$39

; 종류 3, 4, 7의 부분 1, 2 오프셋. 둘째 줄: 반전
; [comp_offs_347]
        .byte $10,$F8,$00,$F8            ; 75EE
        .byte $00,$F8,$10,$F8            ; 75F2

; 부분 3의 오프셋: 정상, 반전
; [comp_offs_7]
        .byte $F0,$F8                    ; 75F6
        .byte $20,$F8                    ; 75F8

; 6809 코드 75FA-7602, 실행되지 않음: comp_place_8 (code2/sprite_engine.asm)
        .byte $CE,$76,$03,$10,$8E,$76,$0B,$20,$D9

; 종류 8-A의 부분 1, 2 오프셋. 둘째 줄: 반전
; [comp_offs_89a]
        .byte $10,$F0,$00,$F0            ; 7603
        .byte $00,$F0,$10,$F0            ; 7607

; 부분 3의 오프셋: 정상, 반전
; [comp_offs_8]
        .byte $F0,$00                    ; 760B
        .byte $20,$00                    ; 760D

; 6809 코드 760F-7617, 실행되지 않음: comp_place_9 (code2/sprite_engine.asm)
        .byte $CE,$76,$03,$10,$8E,$76,$18,$20,$C4

; 부분 3의 오프셋: 정상, 반전
; [comp_offs_9]
        .byte $F8,$E8                    ; 7618
        .byte $18,$E8                    ; 761A

; 6809 코드 761C-7624, 실행되지 않음: comp_place_a (code2/sprite_engine.asm)
        .byte $CE,$76,$03,$10,$8E,$76,$25,$20,$B7

; 부분 3의 오프셋: 정상, 반전
; [comp_offs_a]
        .byte $20,$10                    ; 7625
        .byte $F0,$10                    ; 7627

; 6809 코드 7629-7637, 실행되지 않음: comp_place_e (code2/sprite_engine.asm)
        .byte $CE,$76,$38,$BD,$74,$C8,$BD,$75,$A5,$CE,$76,$40,$7E,$75,$95

; 부분 1, 2의 오프셋. 둘째 줄: 반전
; [comp_offs_e]
        .byte $10,$0C,$00,$0C            ; 7638
        .byte $00,$0C,$10,$0C            ; 763C

; 부분 3의 오프셋, 방향 0-7마다 한 쌍
; [comp_offs_e_part3]
        .byte $20,$0C                    ; 7640
        .byte $00,$00                    ; 7642
        .byte $00,$00                    ; 7644
        .byte $00,$00                    ; 7646
        .byte $F0,$0C                    ; 7648
        .byte $F8,$FC                    ; 764A
        .byte $08,$00                    ; 764C
        .byte $18,$FC                    ; 764E

; 6809 코드 7650-7FFF, 실행되지 않음: comp_flip_part0 (code2/sprite_engine.asm), shot_set_picture (code2/sprite_engine.asm)
        .byte $A6,$1D,$2A,$07,$A6,$03,$8A,$20,$A7,$03,$39,$A6,$03,$84,$DF,$A7
        .byte $03,$39,$E6,$1D,$C4,$0F,$58,$EE,$C5,$33,$42,$A6,$5F,$44,$44,$44
        .byte $44,$A7,$04,$A6,$41,$A7,$1C,$A6,$5E,$A7,$03,$A6,$C4,$E6,$5F,$C4
        .byte $0F,$ED,$18,$A6,$1D,$84,$30,$AA,$03,$A7,$03,$39,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
