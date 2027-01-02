* bankA_player2_sprites - 시작 주소 $6806, 뱅크 A
* 플레이어 2의 스프라이트 스크립트.

player_body_by_state_p2
        FDB    player_body_by_state_p2_stand ; 6806  상태 0: 서 있음
        FDB    player_body_by_state_p2_air ; 6808  상태 1: 공중
        FDB    player_body_by_state_p2_lying ; 680A  상태 2: 엎드림
        FDB    player_body_by_state_p2_water ; 680C  상태 3: 물속에 있음
        FDB    player_body_by_state_p2_dive ; 680E  상태 4: 잠수
player_body_by_state_p2_stand
        FDB    player_body_by_state_p2_stand_w0 ; 6810  무기 0: 소총
        FDB    player_body_by_state_p2_stand_w0 ; 6812  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p2_stand_w0 ; 6814  무기 4: 기관총, 파이어
player_body_by_state_p2_stand_w0
        FCB    $48,$13                  ; 6816  종류 1: 부분 0만, 6프레임
player_body_by_state_p2_stand_w0_loop
        FCB    $40,$06,$44,$06,$48,$06,$4C,$06 ; 6818
        FCB    $50,$06,$54,$86          ; 6820
        FDB    player_body_by_state_p2_stand_w0_loop ; 6824
player_legs_run_p2
        FDB    player_legs_run_p2_w0    ; 6826  무기 0: 소총
        FDB    player_legs_run_p2_w2    ; 6828  무기 2: 레이저, 스프레드
        FDB    player_legs_run_p2_w4    ; 682A  무기 4: 기관총, 파이어
player_legs_run_p2_w0
        FCB    $C8,$71                  ; 682C  종류 7: 하반부, 부분 1-3, 6프레임
player_legs_run_p2_w0_loop
        FCB    $00,$01,$C0,$06          ; 682E
        FCB    $02,$03,$C0,$06          ; 6832
        FCB    $04,$05,$C0,$06          ; 6836
        FCB    $06,$07,$C0,$06          ; 683A
        FCB    $08,$09,$C0,$06          ; 683E
        FCB    $0A,$0B,$C0,$86          ; 6842
        FDB    player_legs_run_p2_w0_loop ; 6846
player_legs_run_p2_w2
        FCB    $C8,$31                  ; 6848  종류 3: 하반부, 부분 1-3, 6프레임
player_legs_run_p2_w2_loop
        FCB    $1A,$1B,$26,$06          ; 684A
        FCB    $1C,$1D,$27,$06          ; 684E
        FCB    $1E,$1F,$26,$06          ; 6852
        FCB    $20,$21,$27,$06          ; 6856
        FCB    $22,$23,$26,$06          ; 685A
        FCB    $24,$25,$27,$86          ; 685E
        FDB    player_legs_run_p2_w2_loop ; 6862
player_legs_run_p2_w4
        FCB    $C8,$71                  ; 6864  종류 7: 하반부, 부분 1-3, 6프레임
player_legs_run_p2_w4_loop
        FCB    $0C,$0D,$18,$06          ; 6866
        FCB    $0E,$0F,$19,$06          ; 686A
        FCB    $10,$11,$18,$06          ; 686E
        FCB    $12,$13,$19,$06          ; 6872
        FCB    $14,$15,$18,$06          ; 6876
        FCB    $16,$17,$19,$86          ; 687A
        FDB    player_legs_run_p2_w4_loop ; 687E
player_body_by_state_p2_air
        FDB    player_body_by_state_p2_air_w0 ; 6880  무기 0: 소총
        FDB    player_body_by_state_p2_air_w0 ; 6882  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p2_air_w0 ; 6884  무기 4: 기관총, 파이어
player_body_by_state_p2_air_w0
        FCB    $C8,$01                  ; 6886  종류 0: 부분 3개, 6프레임
player_body_by_state_p2_air_w0_loop
        FCB    $9C,$F5,$F6,$05          ; 6888
        FCB    $A0,$C0,$C0,$04          ; 688C
        FCB    $A4,$C0,$C0,$04          ; 6890
        FCB    $A8,$C0,$C0,$05          ; 6894
        FCB    $AC,$C0,$C0,$05          ; 6898
        FCB    $90,$8B,$C0,$86          ; 689C
        FDB    player_body_by_state_p2_air_w0_loop ; 68A0
player_body_by_state_p2_lying
        FDB    player_body_by_state_p2_lying_w0 ; 68A2  무기 0: 소총
        FDB    player_body_by_state_p2_lying_w2 ; 68A4  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p2_lying_w4 ; 68A6  무기 4: 기관총, 파이어
player_body_by_state_p2_lying_w0
        FCB    $C8,$21                  ; 68A8  종류 2: 부분 3개, 1프레임
player_body_by_state_p2_lying_w0_loop
        FCB    $70,$C0,$78,$FF          ; 68AA
        FDB    player_body_by_state_p2_lying_w0_loop ; 68AE
player_body_by_state_p2_lying_w2
        FCB    $C8,$21                  ; 68B0  종류 2: 부분 3개, 1프레임
player_body_by_state_p2_lying_w2_loop
        FCB    $70,$C0,$7C,$FF          ; 68B2
        FDB    player_body_by_state_p2_lying_w2_loop ; 68B6
player_body_by_state_p2_lying_w4
        FCB    $C8,$21                  ; 68B8  종류 2: 부분 3개, 1프레임
player_body_by_state_p2_lying_w4_loop
        FCB    $70,$C0,$7A,$FF          ; 68BA
        FDB    player_body_by_state_p2_lying_w4_loop ; 68BE
player_body_by_state_p2_water
        FDB    player_body_by_state_p2_water_w0 ; 68C0  무기 0: 소총
        FDB    player_body_by_state_p2_water_w0 ; 68C2  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p2_water_w0 ; 68C4  무기 4: 기관총, 파이어
player_body_by_state_p2_water_w0
        FCB    $C8,$81                  ; 68C6  종류 8: 부분 4개, 6프레임
player_body_by_state_p2_water_w0_loop
        FCB    $BC,$BE,$BE,$BE,$06      ; 68C8
        FCB    $C0,$BE,$BE,$BE,$06      ; 68CD
        FCB    $C4,$BE,$BE,$BE,$06      ; 68D2
        FCB    $C8,$BE,$BE,$BE,$06      ; 68D7
        FCB    $C4,$BE,$BE,$BE,$06      ; 68DC
        FCB    $C0,$BE,$BE,$BE,$86      ; 68E1
        FDB    player_body_by_state_p2_water_w0_loop ; 68E6
player_body_by_state_p2_dive
        FDB    player_body_by_state_p2_dive_w0 ; 68E8  무기 0: 소총
        FDB    player_body_by_state_p2_dive_w0 ; 68EA  무기 2: 레이저, 스프레드
        FDB    player_body_by_state_p2_dive_w0 ; 68EC  무기 4: 기관총, 파이어
player_body_by_state_p2_dive_w0
        FCB    $C8,$B1                  ; 68EE  종류 B: 부분 1개, 2프레임
player_body_by_state_p2_dive_w0_loop
        FCB    $D8,$06,$DC,$86          ; 68F0
        FDB    player_body_by_state_p2_dive_w0_loop ; 68F4
pl_anim_legs_by_dir_p2
        FDB    pl_anim_legs_by_dir_p2_w0 ; 68F6  무기 0: 소총
        FDB    pl_anim_legs_by_dir_p2_w2 ; 68F8  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_by_dir_p2_w4 ; 68FA  무기 4: 기관총, 파이어
pl_anim_legs_by_dir_p2_w0
        FDB    pl_anim_legs_by_dir_p2_w0_d0 ; 68FC  방향 0
        FDB    pl_anim_legs_by_dir_p2_w0_d1 ; 68FE  방향 1
        FDB    pl_anim_legs_by_dir_p2_w0_d2 ; 6900  방향 2
        FDB    pl_anim_legs_by_dir_p2_w0_d1 ; 6902  방향 3
        FDB    pl_anim_legs_by_dir_p2_w0_d0 ; 6904  방향 4
        FDB    pl_anim_legs_by_dir_p2_w0_d2 ; 6906  방향 5
        FDB    pl_anim_legs_by_dir_p2_w0_d2 ; 6908  방향 6
        FDB    pl_anim_legs_by_dir_p2_w0_d2 ; 690A  방향 7
pl_anim_legs_by_dir_p2_w0_d0
        FCB    $C8,$61                  ; 690C  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $28,$29,$2C,$06          ; 690E
        FCB    $2A,$2B,$2D,$86          ; 6912
        FDB    player_legs_run_p2_w0_loop ; 6916
pl_anim_legs_by_dir_p2_w0_d1
        FCB    $C8,$61                  ; 6918  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $5E,$5F,$62,$06          ; 691A
        FCB    $60,$61,$63,$86          ; 691E
        FDB    player_legs_run_p2_w0_loop ; 6922
pl_anim_legs_by_dir_p2_w0_d2
        FCB    $C8,$61                  ; 6924  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $3A,$3B,$3E,$06          ; 6926
        FCB    $3C,$3D,$3F,$86          ; 692A
        FDB    player_legs_run_p2_w0_loop ; 692E
pl_anim_legs_by_dir_p2_w2
        FDB    pl_anim_legs_by_dir_p2_w2_d0 ; 6930  방향 0
        FDB    pl_anim_legs_by_dir_p2_w2_d1 ; 6932  방향 1
        FDB    pl_anim_legs_by_dir_p2_w2_d2 ; 6934  방향 2
        FDB    pl_anim_legs_by_dir_p2_w2_d1 ; 6936  방향 3
        FDB    pl_anim_legs_by_dir_p2_w2_d0 ; 6938  방향 4
        FDB    pl_anim_legs_by_dir_p2_w2_d2 ; 693A  방향 5
        FDB    pl_anim_legs_by_dir_p2_w2_d2 ; 693C  방향 6
        FDB    pl_anim_legs_by_dir_p2_w2_d2 ; 693E  방향 7
pl_anim_legs_by_dir_p2_w2_d0
        FCB    $C8,$61                  ; 6940  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $34,$35,$38,$06          ; 6942
        FCB    $36,$37,$39,$86          ; 6946
        FDB    player_legs_run_p2_w2_loop ; 694A
pl_anim_legs_by_dir_p2_w2_d1
        FCB    $C8,$61                  ; 694C  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $6A,$6B,$6E,$06          ; 694E
        FCB    $6C,$6D,$6F,$86          ; 6952
        FDB    player_legs_run_p2_w2_loop ; 6956
pl_anim_legs_by_dir_p2_w2_d2
        FCB    $C8,$61                  ; 6958  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $46,$47,$4A,$06          ; 695A
        FCB    $48,$49,$4B,$86          ; 695E
        FDB    player_legs_run_p2_w2_loop ; 6962
pl_anim_legs_by_dir_p2_w4
        FDB    pl_anim_legs_by_dir_p2_w4_d0 ; 6964  방향 0
        FDB    pl_anim_legs_by_dir_p2_w4_d1 ; 6966  방향 1
        FDB    pl_anim_legs_by_dir_p2_w4_d2 ; 6968  방향 2
        FDB    pl_anim_legs_by_dir_p2_w4_d1 ; 696A  방향 3
        FDB    pl_anim_legs_by_dir_p2_w4_d0 ; 696C  방향 4
        FDB    pl_anim_legs_by_dir_p2_w4_d2 ; 696E  방향 5
        FDB    pl_anim_legs_by_dir_p2_w4_d2 ; 6970  방향 6
        FDB    pl_anim_legs_by_dir_p2_w4_d2 ; 6972  방향 7
pl_anim_legs_by_dir_p2_w4_d0
        FCB    $C8,$61                  ; 6974  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $2E,$2F,$32,$03          ; 6976
        FCB    $30,$31,$33,$83          ; 697A
        FDB    player_legs_run_p2_w4_loop ; 697E
pl_anim_legs_by_dir_p2_w4_d1
        FCB    $C8,$61                  ; 6980  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $64,$65,$68,$03          ; 6982
        FCB    $66,$67,$69,$83          ; 6986
        FDB    player_legs_run_p2_w4_loop ; 698A
pl_anim_legs_by_dir_p2_w4_d2
        FCB    $C8,$61                  ; 698C  종류 6: 하반부, 부분 1-3, 2프레임
        FCB    $40,$41,$44,$03          ; 698E
        FCB    $42,$43,$45,$83          ; 6992
        FDB    player_legs_run_p2_w4_loop ; 6996
pl_anim_body_idle_p2
        FDB    pl_anim_body_idle_p2_w0  ; 6998  무기 0: 소총
        FDB    pl_anim_body_idle_p2_w2  ; 699A  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_idle_p2_w4  ; 699C  무기 4: 기관총, 파이어
pl_anim_body_idle_p2_w0
        FCB    $C8,$11                  ; 699E  종류 1: 부분 0만, 2프레임
        FCB    $FC,$06,$CC,$86          ; 69A0
        FDB    player_body_stand_p2_w0_loop ; 69A4
pl_anim_body_idle_p2_w2
        FCB    $C8,$11                  ; 69A6  종류 1: 부분 0만, 2프레임
        FCB    $FC,$06,$CC,$86          ; 69A8
        FDB    player_body_stand_p2_w2_loop ; 69AC
pl_anim_body_idle_p2_w4
        FCB    $C8,$11                  ; 69AE  종류 1: 부분 0만, 2프레임
        FCB    $FC,$03,$CC,$83          ; 69B0
        FDB    unused_sprite_script_6b34_loop ; 69B4
pl_anim_legs_idle_p2
        FDB    pl_anim_legs_idle_p2_w0  ; 69B6  무기 0: 소총
        FDB    pl_anim_legs_idle_p2_w2  ; 69B8  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_idle_p2_w4  ; 69BA  무기 4: 기관총, 파이어
pl_anim_legs_idle_p2_w0
        FCB    $C8,$71                  ; 69BC  종류 7: 하반부, 부분 1-3, 2프레임
        FCB    $2A,$2B,$2D,$06          ; 69BE
        FCB    $28,$29,$2C,$86          ; 69C2
        FDB    player_legs_stand_p2_w0_loop ; 69C6
pl_anim_legs_idle_p2_w2
        FCB    $C8,$71                  ; 69C8  종류 7: 하반부, 부분 1-3, 2프레임
        FCB    $36,$37,$39,$06          ; 69CA
        FCB    $34,$35,$38,$86          ; 69CE
        FDB    player_legs_stand_p2_w2_loop ; 69D2
pl_anim_legs_idle_p2_w4
        FCB    $C8,$71                  ; 69D4  종류 7: 하반부, 부분 1-3, 2프레임
        FCB    $30,$31,$33,$03          ; 69D6
        FCB    $2E,$2F,$32,$83          ; 69DA
        FDB    player_legs_stand_p2_w4_loop ; 69DE
pl_anim_body_up_p2
        FDB    pl_anim_body_up_p2_w0    ; 69E0  무기 0: 소총
        FDB    pl_anim_body_up_p2_w2    ; 69E2  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_up_p2_w4    ; 69E4  무기 4: 기관총, 파이어
pl_anim_body_up_p2_w0
        FCB    $C8,$11                  ; 69E6  종류 1: 부분 0만, 2프레임
        FCB    $FC,$06,$CC,$86          ; 69E8
        FDB    player_body_up_p2_w0_loop ; 69EC
pl_anim_body_up_p2_w2
        FCB    $C8,$11                  ; 69EE  종류 1: 부분 0만, 2프레임
        FCB    $FC,$06,$CC,$86          ; 69F0
        FDB    player_body_up_p2_w2_loop ; 69F4
pl_anim_body_up_p2_w4
        FCB    $C8,$11                  ; 69F6  종류 1: 부분 0만, 2프레임
        FCB    $FC,$03,$CC,$83          ; 69F8
        FDB    player_body_up_p2_w4_loop ; 69FC
pl_anim_legs_up_p2
        FDB    pl_anim_legs_up_p2_w0    ; 69FE  무기 0: 소총
        FDB    pl_anim_legs_up_p2_w2    ; 6A00  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_up_p2_w4    ; 6A02  무기 4: 기관총, 파이어
pl_anim_legs_up_p2_w0
        FCB    $C8,$41                  ; 6A04  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $4E,$4F,$51,$06          ; 6A06
        FCB    $4C,$4D,$50,$86          ; 6A0A
        FDB    player_legs_up_p2_w0_loop ; 6A0E
pl_anim_legs_up_p2_w2
        FCB    $C8,$41                  ; 6A10  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $5A,$5B,$5D,$06          ; 6A12
        FCB    $58,$59,$5C,$86          ; 6A16
        FDB    player_legs_up_p2_w2_loop ; 6A1A
pl_anim_legs_up_p2_w4
        FCB    $C8,$41                  ; 6A1C  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $54,$55,$57,$03          ; 6A1E
        FCB    $52,$53,$56,$83          ; 6A22
        FDB    player_legs_up_p2_w4_loop ; 6A26
pl_anim_body_lying_p2
        FDB    pl_anim_body_lying_p2_w0 ; 6A28  무기 0: 소총
        FDB    pl_anim_body_lying_p2_w2 ; 6A2A  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_lying_p2_w4 ; 6A2C  무기 4: 기관총, 파이어
pl_anim_body_lying_p2_w0
        FCB    $C8,$21                  ; 6A2E  종류 2: 부분 3개, 1프레임
        FCB    $74,$C0,$79,$86          ; 6A30
        FDB    player_body_by_state_p2_lying_w0_loop ; 6A34
pl_anim_body_lying_p2_w2
        FCB    $C8,$21                  ; 6A36  종류 2: 부분 3개, 1프레임
        FCB    $74,$C0,$7D,$86          ; 6A38
        FDB    player_body_by_state_p2_lying_w2_loop ; 6A3C
pl_anim_body_lying_p2_w4
        FCB    $C8,$21                  ; 6A3E  종류 2: 부분 3개, 1프레임
        FCB    $74,$C0,$7B,$83          ; 6A40
        FDB    player_body_by_state_p2_lying_w4_loop ; 6A44
pl_anim_body_water_p2
        FDB    pl_anim_body_water_p2_w0 ; 6A46  무기 0: 소총
        FDB    pl_anim_body_water_p2_w0 ; 6A48  무기 2: 레이저, 스프레드
        FDB    pl_anim_body_water_p2_w4 ; 6A4A  무기 4: 기관총, 파이어
pl_anim_body_water_p2_w0
        FCB    $88,$10                  ; 6A4C  종류 1: 부분 0만, 2프레임
        FCB    $B0,$06,$B4,$86          ; 6A4E
        FDB    player_body_by_state_p2_water_w0_loop ; 6A52
pl_anim_body_water_p2_w4
        FCB    $88,$10                  ; 6A54  종류 1: 부분 0만, 2프레임
        FCB    $B0,$03,$B4,$83          ; 6A56
        FDB    player_body_by_state_p2_water_w0_loop ; 6A5A
pl_anim_legs_water_by_dir_p2
        FDB    pl_anim_legs_water_by_dir_p2_w0 ; 6A5C  무기 0: 소총
        FDB    pl_anim_legs_water_by_dir_p2_w2 ; 6A5E  무기 2: 레이저, 스프레드
        FDB    pl_anim_legs_water_by_dir_p2_w4 ; 6A60  무기 4: 기관총, 파이어
pl_anim_legs_water_by_dir_p2_w0
        FDB    pl_anim_legs_water_by_dir_p2_w0_d0 ; 6A62  방향 0
        FDB    pl_anim_legs_water_by_dir_p2_w0_d1 ; 6A64  방향 1
        FDB    pl_anim_legs_water_by_dir_p2_w0_d2 ; 6A66  방향 2
        FDB    pl_anim_legs_water_by_dir_p2_w0_d1 ; 6A68  방향 3
        FDB    pl_anim_legs_water_by_dir_p2_w0_d0 ; 6A6A  방향 4
        FDB    pl_anim_legs_water_by_dir_p2_w0_d5 ; 6A6C  방향 5
        FDB    pl_anim_legs_water_by_dir_p2_w0_d2 ; 6A6E  방향 6
        FDB    pl_anim_legs_water_by_dir_p2_w0_d5 ; 6A70  방향 7
pl_anim_legs_water_by_dir_p2_w0_d0
        FCB    $C8,$E1                  ; 6A72  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $28,$29,$2C,$06          ; 6A74
        FCB    $2A,$2B,$2D,$86          ; 6A78
        FDB    player_body_by_state_p2_water_w0_loop ; 6A7C
pl_anim_legs_water_by_dir_p2_w0_d1
        FCB    $C8,$E1                  ; 6A7E  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $5E,$5F,$62,$06          ; 6A80
        FCB    $60,$61,$63,$86          ; 6A84
        FDB    player_body_by_state_p2_water_w0_loop ; 6A88
pl_anim_legs_water_by_dir_p2_w0_d2
        FCB    $C8,$E1                  ; 6A8A  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $4E,$4F,$51,$06          ; 6A8C
        FCB    $4C,$4D,$50,$86          ; 6A90
        FDB    player_body_by_state_p2_water_w0_loop ; 6A94
pl_anim_legs_water_by_dir_p2_w0_d5
        FCB    $C8,$E1                  ; 6A96  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $3A,$3B,$3E,$06          ; 6A98
        FCB    $3C,$3D,$3F,$86          ; 6A9C
        FDB    player_body_by_state_p2_water_w0_loop ; 6AA0
pl_anim_legs_water_by_dir_p2_w2
        FDB    pl_anim_legs_water_by_dir_p2_w2_d0 ; 6AA2  방향 0
        FDB    pl_anim_legs_water_by_dir_p2_w2_d1 ; 6AA4  방향 1
        FDB    pl_anim_legs_water_by_dir_p2_w2_d2 ; 6AA6  방향 2
        FDB    pl_anim_legs_water_by_dir_p2_w2_d1 ; 6AA8  방향 3
        FDB    pl_anim_legs_water_by_dir_p2_w2_d0 ; 6AAA  방향 4
        FDB    pl_anim_legs_water_by_dir_p2_w2_d5 ; 6AAC  방향 5
        FDB    pl_anim_legs_water_by_dir_p2_w2_d2 ; 6AAE  방향 6
        FDB    pl_anim_legs_water_by_dir_p2_w2_d5 ; 6AB0  방향 7
pl_anim_legs_water_by_dir_p2_w2_d0
        FCB    $C8,$E1                  ; 6AB2  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $34,$35,$38,$06          ; 6AB4
        FCB    $36,$37,$39,$86          ; 6AB8
        FDB    player_body_by_state_p2_water_w0_loop ; 6ABC
pl_anim_legs_water_by_dir_p2_w2_d1
        FCB    $C8,$E1                  ; 6ABE  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $6A,$6B,$6E,$06          ; 6AC0
        FCB    $6C,$6D,$6F,$86          ; 6AC4
        FDB    player_body_by_state_p2_water_w0_loop ; 6AC8
pl_anim_legs_water_by_dir_p2_w2_d2
        FCB    $C8,$E1                  ; 6ACA  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $5A,$5B,$5D,$06          ; 6ACC
        FCB    $58,$59,$5C,$86          ; 6AD0
        FDB    player_body_by_state_p2_water_w0_loop ; 6AD4
pl_anim_legs_water_by_dir_p2_w2_d5
        FCB    $C8,$E1                  ; 6AD6  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $46,$47,$4A,$06          ; 6AD8
        FCB    $48,$49,$4B,$86          ; 6ADC
        FDB    player_body_by_state_p2_water_w0_loop ; 6AE0
pl_anim_legs_water_by_dir_p2_w4
        FDB    pl_anim_legs_water_by_dir_p2_w4_d0 ; 6AE2  방향 0
        FDB    pl_anim_legs_water_by_dir_p2_w4_d1 ; 6AE4  방향 1
        FDB    pl_anim_legs_water_by_dir_p2_w4_d2 ; 6AE6  방향 2
        FDB    pl_anim_legs_water_by_dir_p2_w4_d1 ; 6AE8  방향 3
        FDB    pl_anim_legs_water_by_dir_p2_w4_d0 ; 6AEA  방향 4
        FDB    pl_anim_legs_water_by_dir_p2_w4_d5 ; 6AEC  방향 5
        FDB    pl_anim_legs_water_by_dir_p2_w4_d2 ; 6AEE  방향 6
        FDB    pl_anim_legs_water_by_dir_p2_w4_d5 ; 6AF0  방향 7
pl_anim_legs_water_by_dir_p2_w4_d0
        FCB    $C8,$E1                  ; 6AF2  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $2E,$2F,$32,$03          ; 6AF4
        FCB    $30,$31,$33,$83          ; 6AF8
        FDB    player_body_by_state_p2_water_w0_loop ; 6AFC
pl_anim_legs_water_by_dir_p2_w4_d1
        FCB    $C8,$E1                  ; 6AFE  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $64,$65,$68,$03          ; 6B00
        FCB    $66,$67,$69,$83          ; 6B04
        FDB    player_body_by_state_p2_water_w0_loop ; 6B08
pl_anim_legs_water_by_dir_p2_w4_d2
        FCB    $C8,$E1                  ; 6B0A  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $54,$55,$57,$03          ; 6B0C
        FCB    $52,$53,$56,$83          ; 6B10
        FDB    player_body_by_state_p2_water_w0_loop ; 6B14
pl_anim_legs_water_by_dir_p2_w4_d5
        FCB    $C8,$E1                  ; 6B16  종류 E: 하반부, 부분 1-3, 2프레임
        FCB    $40,$41,$44,$03          ; 6B18
        FCB    $42,$43,$45,$83          ; 6B1C
        FDB    player_body_by_state_p2_water_w0_loop ; 6B20
player_body_stand_p2
        FDB    player_body_stand_p2_w0  ; 6B22  무기 0: 소총
        FDB    player_body_stand_p2_w2  ; 6B24  무기 2: 레이저, 스프레드
        FDB    player_body_stand_p2_w0  ; 6B26  무기 4: 기관총, 파이어
player_body_stand_p2_w0
        FCB    $C8,$11                  ; 6B28  종류 1: 부분 0만, 1프레임
player_body_stand_p2_w0_loop
        FCB    $FC,$FF                  ; 6B2A
        FDB    player_body_stand_p2_w0_loop ; 6B2C
player_body_stand_p2_w2
        FCB    $C8,$11                  ; 6B2E  종류 1: 부분 0만, 1프레임
player_body_stand_p2_w2_loop
        FCB    $FC,$FF                  ; 6B30
        FDB    player_body_stand_p2_w2_loop ; 6B32

* 읽는 곳을 찾지 못함
unused_sprite_script_6b34
        FCB    $C8,$11                  ; 6B34  종류 1: 부분 0만, 1프레임
unused_sprite_script_6b34_loop
        FCB    $FC,$FF                  ; 6B36
        FDB    unused_sprite_script_6b34_loop ; 6B38
player_legs_stand_p2
        FDB    player_legs_stand_p2_w0  ; 6B3A  무기 0: 소총
        FDB    player_legs_stand_p2_w2  ; 6B3C  무기 2: 레이저, 스프레드
        FDB    player_legs_stand_p2_w4  ; 6B3E  무기 4: 기관총, 파이어
player_legs_stand_p2_w0
        FCB    $C8,$71                  ; 6B40  종류 7: 하반부, 부분 1-3, 1프레임
player_legs_stand_p2_w0_loop
        FCB    $28,$29,$2C,$FF          ; 6B42
        FDB    player_legs_stand_p2_w0_loop ; 6B46
player_legs_stand_p2_w2
        FCB    $C8,$71                  ; 6B48  종류 7: 하반부, 부분 1-3, 1프레임
player_legs_stand_p2_w2_loop
        FCB    $34,$35,$38,$FF          ; 6B4A
        FDB    player_legs_stand_p2_w2_loop ; 6B4E
player_legs_stand_p2_w4
        FCB    $C8,$71                  ; 6B50  종류 7: 하반부, 부분 1-3, 1프레임
player_legs_stand_p2_w4_loop
        FCB    $2E,$2F,$32,$FF          ; 6B52
        FDB    player_legs_stand_p2_w4_loop ; 6B56
player_body_up_p2
        FDB    player_body_up_p2_w0     ; 6B58  무기 0: 소총
        FDB    player_body_up_p2_w2     ; 6B5A  무기 2: 레이저, 스프레드
        FDB    player_body_up_p2_w4     ; 6B5C  무기 4: 기관총, 파이어
player_body_up_p2_w0
        FCB    $C8,$11                  ; 6B5E  종류 1: 부분 0만, 1프레임
player_body_up_p2_w0_loop
        FCB    $FC,$FF                  ; 6B60
        FDB    player_body_up_p2_w0_loop ; 6B62
player_body_up_p2_w2
        FCB    $C8,$11                  ; 6B64  종류 1: 부분 0만, 1프레임
player_body_up_p2_w2_loop
        FCB    $FC,$FF                  ; 6B66
        FDB    player_body_up_p2_w2_loop ; 6B68
player_body_up_p2_w4
        FCB    $C8,$11                  ; 6B6A  종류 1: 부분 0만, 1프레임
player_body_up_p2_w4_loop
        FCB    $FC,$FF                  ; 6B6C
        FDB    player_body_up_p2_w4_loop ; 6B6E
player_legs_up_p2
        FDB    player_legs_up_p2_w0     ; 6B70  무기 0: 소총
        FDB    player_legs_up_p2_w2     ; 6B72  무기 2: 레이저, 스프레드
        FDB    player_legs_up_p2_w4     ; 6B74  무기 4: 기관총, 파이어
player_legs_up_p2_w0
        FCB    $C8,$41                  ; 6B76  종류 4: 하반부, 부분 1-3, 1프레임
player_legs_up_p2_w0_loop
        FCB    $4C,$4D,$50,$FF          ; 6B78
        FDB    player_legs_up_p2_w0_loop ; 6B7C
player_legs_up_p2_w2
        FCB    $C8,$41                  ; 6B7E  종류 4: 하반부, 부분 1-3, 1프레임
player_legs_up_p2_w2_loop
        FCB    $58,$59,$5C,$FF          ; 6B80
        FDB    player_legs_up_p2_w2_loop ; 6B84
player_legs_up_p2_w4
        FCB    $C8,$41                  ; 6B86  종류 4: 하반부, 부분 1-3, 1프레임
player_legs_up_p2_w4_loop
        FCB    $52,$53,$56,$FF          ; 6B88
        FDB    player_legs_up_p2_w4_loop ; 6B8C
player_dying_side_p2
        FDB    player_dying_side_p2_w0  ; 6B8E  무기 0: 소총
        FDB    player_dying_side_p2_w0  ; 6B90  무기 2: 레이저, 스프레드
        FDB    player_dying_side_p2_w0  ; 6B92  무기 4: 기관총, 파이어
player_dying_side_p2_w0
        FCB    $88,$A0                  ; 6B94  종류 A: 부분 4개, 9프레임, 포인터 없음
        FCB    $80,$5E,$5F,$1F,$06      ; 6B96
        FCB    $98,$1F,$1F,$1F,$06      ; 6B9B
        FCB    $94,$1F,$1F,$1F,$06      ; 6BA0
        FCB    $90,$1F,$1F,$1F,$06      ; 6BA5
        FCB    $8C,$1F,$1F,$1F,$06      ; 6BAA
        FCB    $88,$1F,$1F,$1F,$06      ; 6BAF
        FCB    $84,$1F,$1F,$1F,$06      ; 6BB4
        FCB    $94,$1F,$1F,$1F,$06      ; 6BB9
        FCB    $7C,$1F,$1F,$CD,$FF      ; 6BBE
player_dying_water_p2
        FDB    player_dying_water_p2_w0 ; 6BC3  무기 0: 소총
        FDB    player_dying_water_p2_w0 ; 6BC5  무기 2: 레이저, 스프레드
        FDB    player_dying_water_p2_w0 ; 6BC7  무기 4: 기관총, 파이어
player_dying_water_p2_w0
        FCB    $88,$A0                  ; 6BC9  종류 A: 부분 4개, 6프레임, 포인터 없음
        FCB    $9C,$1F,$1F,$CE,$08      ; 6BCB
        FCB    $A0,$1F,$1F,$CF,$08      ; 6BD0
        FCB    $A4,$1F,$1F,$3D,$08      ; 6BD5
        FCB    $D0,$1F,$1F,$3C,$08      ; 6BDA
        FCB    $D4,$1F,$1F,$1F,$08      ; 6BDF
        FCB    $D8,$1F,$1F,$1F,$FF      ; 6BE4
player_body_jump_p2
        FDB    player_body_jump_p2_w0   ; 6BE9  무기 0: 소총
        FDB    player_body_jump_p2_w2   ; 6BEB  무기 2: 레이저, 스프레드
        FDB    player_body_jump_p2_w4   ; 6BED  무기 4: 기관총, 파이어
player_body_jump_p2_w0
        FCB    $C8,$91                  ; 6BEF  종류 9: 부분 4개, 1프레임, 포인터 없음
        FCB    $80,$88,$89,$8A,$FF      ; 6BF1
player_body_jump_p2_w2
        FCB    $C8,$91                  ; 6BF6  종류 9: 부분 4개, 1프레임, 포인터 없음
        FCB    $80,$7E,$7F,$8F,$FF      ; 6BF8
player_body_jump_p2_w4
        FCB    $C8,$91                  ; 6BFD  종류 9: 부분 4개, 1프레임, 포인터 없음
        FCB    $80,$8C,$8D,$8E,$FF      ; 6BFF
player_landing_p2
        FDB    player_landing_p2_w0     ; 6C04  무기 0: 소총
        FDB    player_landing_p2_w2     ; 6C06  무기 2: 레이저, 스프레드
        FDB    player_landing_p2_w4     ; 6C08  무기 4: 기관총, 파이어
player_landing_p2_w0
        FCB    $C8,$91                  ; 6C0A  종류 9: 부분 4개, 1프레임
        FCB    $84,$8B,$C0,$C0,$83      ; 6C0C
        FDB    player_body_by_state_p2_stand_w0_loop ; 6C11
player_landing_p2_w2
        FCB    $C8,$91                  ; 6C13  종류 9: 부분 4개, 1프레임
        FCB    $98,$8B,$C0,$C0,$83      ; 6C15
        FDB    player_body_by_state_p2_stand_w0_loop ; 6C1A
player_landing_p2_w4
        FCB    $C8,$91                  ; 6C1C  종류 9: 부분 4개, 1프레임
        FCB    $94,$8B,$C0,$C0,$83      ; 6C1E
        FDB    player_body_by_state_p2_stand_w0_loop ; 6C23
player_splash_p2
        FDB    player_splash_p2_w0      ; 6C25  무기 0: 소총
        FDB    player_splash_p2_w2      ; 6C27  무기 2: 레이저, 스프레드
        FDB    player_splash_p2_w4      ; 6C29  무기 4: 기관총, 파이어
player_splash_p2_w0
        FCB    $C8,$91                  ; 6C2B  종류 9: 부분 4개, 2프레임
        FCB    $80,$88,$89,$8A,$06      ; 6C2D
        FCB    $F0,$C0,$C0,$C0,$86      ; 6C32
        FDB    player_body_by_state_p2_water_w0_loop ; 6C37
player_splash_p2_w2
        FCB    $C8,$91                  ; 6C39  종류 9: 부분 4개, 2프레임
        FCB    $80,$7E,$7F,$8F,$06      ; 6C3B
        FCB    $F0,$C0,$C0,$C0,$86      ; 6C40
        FDB    player_body_by_state_p2_water_w0_loop ; 6C45
player_splash_p2_w4
        FCB    $C8,$91                  ; 6C47  종류 9: 부분 4개, 2프레임
        FCB    $80,$8C,$8D,$8E,$06      ; 6C49
        FCB    $F0,$C0,$C0,$C0,$86      ; 6C4E
        FDB    player_body_by_state_p2_water_w0_loop ; 6C53
player_climb_out_p2
        FDB    player_climb_out_p2_w0   ; 6C55  무기 0: 소총
        FDB    player_climb_out_p2_w0   ; 6C57  무기 2: 레이저, 스프레드
        FDB    player_climb_out_p2_w0   ; 6C59  무기 4: 기관총, 파이어
player_climb_out_p2_w0
        FCB    $C8,$81                  ; 6C5B  종류 8: 부분 4개, 5프레임
        FCB    $B0,$C0,$C0,$BE,$06      ; 6C5D
        FCB    $E0,$C0,$C0,$BE,$06      ; 6C62
        FCB    $E4,$C0,$C0,$BE,$06      ; 6C67
        FCB    $E8,$C0,$C0,$BE,$06      ; 6C6C
        FCB    $EC,$F8,$F9,$BE,$86      ; 6C71
        FDB    player_body_by_state_p2_stand_w0_loop ; 6C76
player_dive_p2
        FDB    player_dive_p2_w0        ; 6C78  무기 0: 소총
        FDB    player_dive_p2_w0        ; 6C7A  무기 2: 레이저, 스프레드
        FDB    player_dive_p2_w0        ; 6C7C  무기 4: 기관총, 파이어
player_dive_p2_w0
        FCB    $C8,$81                  ; 6C7E  종류 8: 부분 4개, 2프레임
        FCB    $D0,$BE,$BE,$BE,$06      ; 6C80
        FCB    $D4,$BE,$BE,$BE,$86      ; 6C85
        FDB    player_body_by_state_p2_dive_w0_loop ; 6C8A
corridor_body_by_state_p2
        FDB    corridor_body_by_state_p2_stand ; 6C8C  상태 0: 서 있음
        FDB    player_body_by_state_p2_air ; 6C8E  상태 1: 공중
        FDB    corridor_body_by_state_p2_lying ; 6C90  상태 2: 엎드림
corridor_body_by_state_p2_stand
        FDB    corridor_body_by_state_p2_stand_w0 ; 6C92  무기 0: 소총
        FDB    corridor_body_by_state_p2_stand_w0 ; 6C94  무기 2: 레이저, 스프레드
        FDB    corridor_body_by_state_p2_stand_w0 ; 6C96  무기 4: 기관총, 파이어
corridor_body_by_state_p2_stand_w0
        FCB    $C8,$10                  ; 6C98  종류 1: 부분 0만, 6프레임
corridor_body_by_state_p2_stand_w0_loop
        FCB    $1C,$06,$EC,$06,$F0,$06,$F4,$06 ; 6C9A
        FCB    $F8,$06,$FC,$86          ; 6CA2
        FDB    corridor_body_by_state_p2_stand_w0_loop ; 6CA6
corridor_body_walk_away_p2
        FDB    corridor_body_walk_away_p2_w0 ; 6CA8  무기 0: 소총
        FDB    corridor_body_walk_away_p2_w0 ; 6CAA  무기 2: 레이저, 스프레드
        FDB    corridor_body_walk_away_p2_w0 ; 6CAC  무기 4: 기관총, 파이어
corridor_body_walk_away_p2_w0
        FCB    $C8,$10                  ; 6CAE  종류 1: 부분 0만, 6프레임
corridor_body_walk_away_p2_w0_loop
        FCB    $90,$06,$94,$06,$98,$06,$9C,$06 ; 6CB0
        FCB    $A0,$06,$A4,$86          ; 6CB8
        FDB    corridor_body_walk_away_p2_w0_loop ; 6CBC
corridor_legs_walk_away_p2
        FDB    corridor_legs_walk_away_p2_w0 ; 6CBE  무기 0: 소총
        FDB    corridor_legs_walk_away_p2_w2 ; 6CC0  무기 2: 레이저, 스프레드
        FDB    corridor_legs_walk_away_p2_w4 ; 6CC2  무기 4: 기관총, 파이어
corridor_legs_walk_away_p2_w0
        FCB    $C8,$40                  ; 6CC4  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $A8,$A9,$8E,$06          ; 6CC6
        FCB    $AA,$AB,$14,$06          ; 6CCA
        FCB    $AC,$AD,$8E,$06          ; 6CCE
        FCB    $AE,$AF,$14,$06          ; 6CD2
        FCB    $B0,$B1,$8E,$06          ; 6CD6
        FCB    $B2,$B3,$14,$86          ; 6CDA
        FDB    player_stand_back_p2_w0_loop ; 6CDE
corridor_legs_walk_away_p2_w2
        FCB    $C8,$40                  ; 6CE0  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $BA,$BB,$16,$06          ; 6CE2
        FCB    $BC,$BD,$17,$06          ; 6CE6
        FCB    $BE,$BF,$16,$06          ; 6CEA
        FCB    $C0,$C1,$17,$06          ; 6CEE
        FCB    $C2,$C3,$16,$06          ; 6CF2
        FCB    $C4,$C5,$17,$86          ; 6CF6
        FDB    player_stand_back_p2_w2_loop ; 6CFA
corridor_legs_walk_away_p2_w4
        FCB    $C8,$40                  ; 6CFC  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $A8,$B4,$8E,$06          ; 6CFE
        FCB    $AA,$B5,$15,$06          ; 6D02
        FCB    $AC,$B6,$8E,$06          ; 6D06
        FCB    $AE,$B7,$15,$06          ; 6D0A
        FCB    $B0,$B8,$8E,$06          ; 6D0E
        FCB    $B2,$B9,$15,$86          ; 6D12
        FDB    player_stand_back_p2_w4_loop ; 6D16
corridor_body_by_state_p2_lying
        FDB    corridor_body_by_state_p2_lying_w0 ; 6D18  무기 0: 소총
        FDB    corridor_body_by_state_p2_lying_w2 ; 6D1A  무기 2: 레이저, 스프레드
        FDB    corridor_body_by_state_p2_lying_w4 ; 6D1C  무기 4: 기관총, 파이어
corridor_body_by_state_p2_lying_w0
        FCB    $C8,$00                  ; 6D1E  종류 0: 부분 3개, 1프레임
corridor_body_by_state_p2_lying_w0_loop
        FCB    $50,$8E,$8E,$FF          ; 6D20
        FDB    corridor_body_by_state_p2_lying_w0_loop ; 6D24
corridor_body_by_state_p2_lying_w2
        FCB    $C8,$00                  ; 6D26  종류 0: 부분 3개, 1프레임
corridor_body_by_state_p2_lying_w2_loop
        FCB    $58,$8E,$8E,$FF          ; 6D28
        FDB    corridor_body_by_state_p2_lying_w2_loop ; 6D2C
corridor_body_by_state_p2_lying_w4
        FCB    $C8,$00                  ; 6D2E  종류 0: 부분 3개, 1프레임
corridor_body_by_state_p2_lying_w4_loop
        FCB    $54,$8E,$8E,$FF          ; 6D30
        FDB    corridor_body_by_state_p2_lying_w4_loop ; 6D34
corridor_legs_run_fire_p2
        FDB    corridor_legs_run_fire_p2_w0 ; 6D36  무기 0: 소총
        FDB    corridor_legs_run_fire_p2_w2 ; 6D38  무기 2: 레이저, 스프레드
        FDB    corridor_legs_run_fire_p2_w4 ; 6D3A  무기 4: 기관총, 파이어
corridor_legs_run_fire_p2_w0
        FCB    $C8,$40                  ; 6D3C  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $DC,$DD,$C6,$06          ; 6D3E
        FCB    $DE,$DF,$C7,$86          ; 6D42
        FDB    player_legs_run_p2_w0_loop ; 6D46
corridor_legs_run_fire_p2_w2
        FCB    $C8,$40                  ; 6D48  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $E6,$E7,$EA,$06          ; 6D4A
        FCB    $E8,$E9,$EB,$86          ; 6D4E
        FDB    player_legs_run_p2_w2_loop ; 6D52
corridor_legs_run_fire_p2_w4
        FCB    $C8,$40                  ; 6D54  종류 4: 하반부, 부분 1-3, 2프레임
        FCB    $E0,$E1,$E4,$03          ; 6D56
        FCB    $E2,$E3,$E5,$83          ; 6D5A
        FDB    player_legs_run_p2_w4_loop ; 6D5E
corridor_stand_fire_p2
        FDB    corridor_stand_fire_p2_w0 ; 6D60  무기 0: 소총
        FDB    corridor_stand_fire_p2_w2 ; 6D62  무기 2: 레이저, 스프레드
        FDB    corridor_stand_fire_p2_w4 ; 6D64  무기 4: 기관총, 파이어
corridor_stand_fire_p2_w0
        FCB    $C8,$00                  ; 6D66  종류 0: 부분 3개, 2프레임
        FCB    $C8,$D0,$D1,$06          ; 6D68
        FCB    $CC,$D2,$D3,$FF          ; 6D6C
        FDB    player_stand_back_p2_w0_loop ; 6D70
corridor_stand_fire_p2_w2
        FCB    $C8,$00                  ; 6D72  종류 0: 부분 3개, 2프레임
        FCB    $C8,$D8,$D9,$06          ; 6D74
        FCB    $CC,$DA,$DB,$FF          ; 6D78
        FDB    player_stand_back_p2_w2_loop ; 6D7C
corridor_stand_fire_p2_w4
        FCB    $C8,$00                  ; 6D7E  종류 0: 부분 3개, 2프레임
        FCB    $C8,$D4,$D5,$03          ; 6D80
        FCB    $CC,$D6,$D7,$FF          ; 6D84
        FDB    player_stand_back_p2_w4_loop ; 6D88
corridor_lying_fire_p2
        FDB    corridor_lying_fire_p2_w0 ; 6D8A  무기 0: 소총
        FDB    corridor_lying_fire_p2_w2 ; 6D8C  무기 2: 레이저, 스프레드
        FDB    corridor_lying_fire_p2_w4 ; 6D8E  무기 4: 기관총, 파이어
corridor_lying_fire_p2_w0
        FCB    $C8,$00                  ; 6D90  종류 0: 부분 3개, 1프레임
        FCB    $5C,$10,$11,$FF          ; 6D92
        FDB    corridor_body_by_state_p2_lying_w0_loop ; 6D96
corridor_lying_fire_p2_w2
        FCB    $C8,$00                  ; 6D98  종류 0: 부분 3개, 1프레임
        FCB    $64,$8E,$8E,$FF          ; 6D9A
        FDB    corridor_body_by_state_p2_lying_w2_loop ; 6D9E
corridor_lying_fire_p2_w4
        FCB    $C8,$00                  ; 6DA0  종류 0: 부분 3개, 1프레임
        FCB    $60,$12,$13,$FF          ; 6DA2
        FDB    corridor_body_by_state_p2_lying_w4_loop ; 6DA6
player_stand_back_p2
        FDB    player_stand_back_p2_w0  ; 6DA8  무기 0: 소총
        FDB    player_stand_back_p2_w2  ; 6DAA  무기 2: 레이저, 스프레드
        FDB    player_stand_back_p2_w4  ; 6DAC  무기 4: 기관총, 파이어
player_stand_back_p2_w0
        FCB    $C8,$00                  ; 6DAE  종류 0: 부분 3개, 1프레임
player_stand_back_p2_w0_loop
        FCB    $C8,$D0,$D1,$FF          ; 6DB0
        FDB    player_stand_back_p2_w0_loop ; 6DB4
player_stand_back_p2_w2
        FCB    $C8,$00                  ; 6DB6  종류 0: 부분 3개, 1프레임
player_stand_back_p2_w2_loop
        FCB    $C8,$D8,$D9,$FF          ; 6DB8
        FDB    player_stand_back_p2_w2_loop ; 6DBC
player_stand_back_p2_w4
        FCB    $C8,$00                  ; 6DBE  종류 0: 부분 3개, 1프레임
player_stand_back_p2_w4_loop
        FCB    $C8,$D4,$D5,$FF          ; 6DC0
        FDB    player_stand_back_p2_w4_loop ; 6DC4
player_dying_back_p2
        FDB    player_dying_back_p2_w0  ; 6DC6  무기 0: 소총
        FDB    player_dying_back_p2_w0  ; 6DC8  무기 2: 레이저, 스프레드
        FDB    player_dying_back_p2_w0  ; 6DCA  무기 4: 기관총, 파이어
player_dying_back_p2_w0
        FCB    $C8,$00                  ; 6DCC  종류 0: 부분 3개, 8프레임, 포인터 없음
        FCB    $6C,$68,$69,$08          ; 6DCE
        FCB    $70,$6A,$6B,$08          ; 6DD2
        FCB    $74,$8E,$8E,$08          ; 6DD6
        FCB    $78,$8E,$8E,$08          ; 6DDA
        FCB    $7C,$8C,$8D,$08          ; 6DDE
        FCB    $80,$8E,$8F,$08          ; 6DE2
        FCB    $84,$8E,$8E,$08          ; 6DE6
        FCB    $86,$8E,$8E,$FF          ; 6DEA
player_shock_p2
        FDB    player_shock_p2_w0       ; 6DEE  무기 0: 소총
        FDB    player_shock_p2_w0       ; 6DF0  무기 2: 레이저, 스프레드
        FDB    player_shock_p2_w0       ; 6DF2  무기 4: 기관총, 파이어
player_shock_p2_w0
        FCB    $88,$00                  ; 6DF4  종류 0: 부분 3개, 3프레임
player_shock_p2_w0_loop
        FCB    $30,$5A,$5B,$06          ; 6DF6
        FCB    $E0,$5C,$5D,$06          ; 6DFA
        FCB    $E4,$DC,$DD,$86          ; 6DFE
        FDB    player_shock_p2_w0_loop  ; 6E02
stage_end_body_walk_away_p2
        FDB    stage_end_body_walk_away_p2_w0 ; 6E04  무기 0: 소총
        FDB    stage_end_body_walk_away_p2_w0 ; 6E06  무기 2: 레이저, 스프레드
        FDB    stage_end_body_walk_away_p2_w0 ; 6E08  무기 4: 기관총, 파이어
stage_end_body_walk_away_p2_w0
        FCB    $C8,$10                  ; 6E0A  종류 1: 부분 0만, 6프레임
        FCB    $90,$0B,$94,$0B,$98,$0B,$9C,$0B ; 6E0C
        FCB    $A0,$0B,$A4,$8B          ; 6E14
        FDB    unused_sprite_script_6e74_loop ; 6E18
stage_end_legs_walk_away_p2
        FDB    stage_end_legs_walk_away_p2_w0 ; 6E1A  무기 0: 소총
        FDB    stage_end_legs_walk_away_p2_w2 ; 6E1C  무기 2: 레이저, 스프레드
        FDB    stage_end_legs_walk_away_p2_w4 ; 6E1E  무기 4: 기관총, 파이어
stage_end_legs_walk_away_p2_w0
        FCB    $C8,$40                  ; 6E20  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $A8,$A9,$8E,$0B          ; 6E22
        FCB    $AA,$AB,$14,$0B          ; 6E26
        FCB    $AC,$AD,$8E,$0B          ; 6E2A
        FCB    $AE,$AF,$14,$0B          ; 6E2E
        FCB    $B0,$B1,$8E,$0B          ; 6E32
        FCB    $B2,$B3,$14,$8B          ; 6E36
        FDB    unused_sprite_script_6e74_loop ; 6E3A
stage_end_legs_walk_away_p2_w2
        FCB    $C8,$40                  ; 6E3C  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $BA,$BB,$16,$0B          ; 6E3E
        FCB    $BC,$BD,$17,$0B          ; 6E42
        FCB    $BE,$BF,$16,$0B          ; 6E46
        FCB    $C0,$C1,$17,$0B          ; 6E4A
        FCB    $C2,$C3,$16,$0B          ; 6E4E
        FCB    $C4,$C5,$17,$8B          ; 6E52
        FDB    unused_sprite_script_6e74_loop ; 6E56
stage_end_legs_walk_away_p2_w4
        FCB    $C8,$40                  ; 6E58  종류 4: 하반부, 부분 1-3, 6프레임
        FCB    $A8,$B4,$8E,$0B          ; 6E5A
        FCB    $AA,$B5,$15,$0B          ; 6E5E
        FCB    $AC,$B6,$8E,$0B          ; 6E62
        FCB    $AE,$B7,$15,$0B          ; 6E66
        FCB    $B0,$B8,$8E,$0B          ; 6E6A
        FCB    $B2,$B9,$15,$8B          ; 6E6E
        FDB    unused_sprite_script_6e74_loop ; 6E72

* 읽는 곳을 찾지 못함
unused_sprite_script_6e74
        FCB    $88,$82                  ; 6E74  종류 8: 부분 4개, 4프레임, 포인터 없음
unused_sprite_script_6e74_loop
        FCB    $08,$06,$07,$3F,$0B      ; 6E76
        FCB    $74,$3F,$3F,$3F,$0A      ; 6E7B
        FCB    $78,$3F,$3F,$3F,$09      ; 6E80
        FCB    $7C,$3F,$3F,$3F,$FF      ; 6E85
