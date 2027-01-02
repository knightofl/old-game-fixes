; 아케이드 ROM의 자료(원본: src/main/data_misc.asm). 내용도 주소도 아케이드 그대로다. 워드는 상위 바이트가 먼저(.dbyt). -> 이름 = 가리키는 표나 루틴

        .segment "ARC_HIGH"

; data_misc.asm - $F43C 부터

; ---- door_tile_ptr: 문 그림의 타일 묶음 18개. draw_door가 door_gfx_idx(문 번호별 표)의 첫 바이트로 고른다
door_tile_ptr:
        .dbyt $F46E                      ; F43C  -> door_tiles
        .dbyt $F482                      ; F43E  -> door_tiles_1
        .dbyt $F496                      ; F440  -> door_tiles_2
        .dbyt $F4AA                      ; F442  -> door_tiles_3
        .dbyt $F4BE                      ; F444  -> door_tiles_4
        .dbyt $F4D2                      ; F446  -> door_tiles_5
        .dbyt $F4E6                      ; F448  -> door_tiles_6
        .dbyt $F4FA                      ; F44A  -> door_tiles_7
        .dbyt $F50E                      ; F44C  -> door_tiles_8
        .dbyt $F522                      ; F44E  -> door_tiles_9
        .dbyt $F536                      ; F450  -> door_tiles_10
        .dbyt $F54A                      ; F452  -> door_tiles_11
        .dbyt $F55E                      ; F454  -> door_tiles_12
        .dbyt $F572                      ; F456  -> door_tiles_13
        .dbyt $F586                      ; F458  -> door_tiles_14
        .dbyt $F59A                      ; F45A  -> door_tiles_15
        .dbyt $F5AE                      ; F45C  -> door_tiles_16
        .dbyt $F5C2                      ; F45E  -> door_tiles_17

; ---- door_color_ptr: 문 그림의 색 묶음 7개. 표의 둘째 바이트로 고른다
door_color_ptr:
        .dbyt $F5D6                      ; F460  -> door_colors
        .dbyt $F5EA                      ; F462  -> door_colors_1
        .dbyt $F5FE                      ; F464  -> door_colors_2
        .dbyt $F612                      ; F466  -> door_colors_3
        .dbyt $F626                      ; F468  -> door_colors_4
        .dbyt $F63A                      ; F46A  -> door_colors_5
        .dbyt $F64E                      ; F46C  -> door_colors_6

; ---- door_tiles: 문 타일 묶음, 한 묶음은 20바이트(세로 5칸 x 4줄). 한 줄이 비디오 RAM의 연속한 5바이트다
door_tiles:
        .byte $6A,$44,$34,$14,$14        ; F46E  묶음 0
        .byte $6A,$EE,$71,$E4,$D4        ; F473
        .byte $6A,$48,$DC,$DB,$E1        ; F478
        .byte $6A,$E6,$E5,$F1,$EF        ; F47D
door_tiles_1:
        .byte $6A,$51,$13,$AB,$A2        ; F482  묶음 1
        .byte $6A,$EE,$71,$E4,$A6        ; F487
        .byte $6A,$46,$1C,$9E,$C6        ; F48C
        .byte $6A,$44,$34,$14,$14        ; F491
door_tiles_2:
        .byte $92,$91,$88,$87,$86        ; F496  묶음 2
        .byte $EE,$9B,$9A,$96,$95        ; F49B
        .byte $EE,$6A,$6A,$9D,$9C        ; F4A0
        .byte $F4,$D5,$D1,$D0,$C7        ; F4A5
door_tiles_3:
        .byte $B5,$B4,$B0,$AC,$82        ; F4AA  묶음 3
        .byte $C2,$C1,$BB,$C0,$B6        ; F4AF
        .byte $EE,$6A,$6A,$9D,$C3        ; F4B4
        .byte $EE,$6A,$6A,$9D,$9C        ; F4B9
door_tiles_4:
        .byte $AF,$91,$88,$78,$78        ; F4BE  묶음 4
        .byte $EE,$37,$36,$36,$36        ; F4C3
        .byte $EE,$FF,$FF,$FF,$FF        ; F4C8
        .byte $F4,$47,$45,$38,$38        ; F4CD
door_tiles_5:
        .byte $F8,$1D,$1E,$1B,$A1        ; F4D2  묶음 5
        .byte $F8,$1D,$DE,$DE,$B2        ; F4D7
        .byte $F8,$1D,$CD,$CD,$B3        ; F4DC
        .byte $F8,$1D,$1E,$1B,$A1        ; F4E1
door_tiles_6:
        .byte $6A,$44,$34,$14,$14        ; F4E6  묶음 6
        .byte $6A,$45,$35,$25,$15        ; F4EB
        .byte $6A,$45,$36,$26,$16        ; F4F0
        .byte $6A,$47,$27,$17,$17        ; F4F5
door_tiles_7:
        .byte $6A,$47,$37,$17,$17        ; F4FA  묶음 7
        .byte $6A,$45,$36,$26,$16        ; F4FF
        .byte $6A,$45,$36,$25,$15        ; F504
        .byte $6A,$44,$34,$14,$14        ; F509
door_tiles_8:
        .byte $9F,$44,$34,$14,$14        ; F50E  묶음 8
        .byte $EE,$45,$36,$25,$15        ; F513
        .byte $EE,$45,$36,$26,$16        ; F518
        .byte $F4,$47,$37,$17,$17        ; F51D
door_tiles_9:
        .byte $1D,$1E,$1B,$A1,$A1        ; F522  묶음 9
        .byte $F4,$47,$CE,$17,$17        ; F527
        .byte $EE,$45,$36,$26,$16        ; F52C
        .byte $EE,$45,$CC,$25,$15        ; F531
door_tiles_10:
        .byte $AF,$44,$34,$14,$14        ; F536  묶음 10
        .byte $EE,$45,$36,$36,$36        ; F53B
        .byte $EE,$45,$36,$36,$36        ; F540
        .byte $F4,$47,$37,$17,$17        ; F545
door_tiles_11:
        .byte $F8,$EB,$EB,$A7,$A3        ; F54A  묶음 11
        .byte $F8,$1D,$1E,$1B,$A1        ; F54F
        .byte $F8,$1D,$CD,$CD,$B3        ; F554
        .byte $F8,$1D,$DE,$DE,$B2        ; F559
door_tiles_12:
        .byte $F8,$1D,$1E,$1B,$A1        ; F55E  묶음 12
        .byte $F8,$1D,$B2,$B1,$B1        ; F563
        .byte $F8,$1D,$B3,$93,$93        ; F568
        .byte $F8,$1D,$1E,$1B,$A1        ; F56D
door_tiles_13:
        .byte $F8,$EB,$EB,$A7,$A3        ; F572  묶음 13
        .byte $F8,$1D,$1E,$1B,$A1        ; F577
        .byte $F8,$1D,$B3,$93,$93        ; F57C
        .byte $F8,$1D,$B2,$B1,$B1        ; F581
door_tiles_14:
        .byte $92,$91,$88,$78,$78        ; F586  묶음 14
        .byte $EE,$37,$36,$36,$36        ; F58B
        .byte $EE,$FF,$FF,$FF,$FF        ; F590
        .byte $F4,$47,$45,$38,$38        ; F595
door_tiles_15:
        .byte $B5,$B4,$B0,$77,$77        ; F59A  묶음 15
        .byte $C2,$76,$58,$48,$48        ; F59F
        .byte $EE,$FF,$FF,$FF,$FF        ; F5A4
        .byte $EE,$FF,$FF,$FF,$FF        ; F5A9
door_tiles_16:
        .byte $9F,$44,$34,$14,$14        ; F5AE  묶음 16
        .byte $EE,$45,$36,$36,$36        ; F5B3
        .byte $EE,$45,$36,$36,$36        ; F5B8
        .byte $F4,$47,$37,$17,$17        ; F5BD
door_tiles_17:
        .byte $1D,$1E,$1B,$A1,$A1        ; F5C2  묶음 17
        .byte $F4,$47,$CE,$17,$17        ; F5C7
        .byte $EE,$45,$36,$36,$36        ; F5CC
        .byte $EE,$45,$CC,$36,$36        ; F5D1

; ---- door_colors: 문 색 묶음(색 RAM 값), 배열은 door_tiles와 같다
door_colors:
        .byte $E0,$E0,$E0,$E0,$E0        ; F5D6  묶음 0
        .byte $E0,$E0,$E0,$E0,$E0        ; F5DB
        .byte $E0,$E0,$E0,$E0,$E0        ; F5E0
        .byte $E0,$E0,$E0,$E0,$E0        ; F5E5
door_colors_1:
        .byte $60,$60,$60,$60,$60        ; F5EA  묶음 1
        .byte $60,$60,$60,$60,$60        ; F5EF
        .byte $60,$60,$60,$60,$60        ; F5F4
        .byte $60,$60,$60,$60,$60        ; F5F9
door_colors_2:
        .byte $F0,$E0,$E0,$E0,$E0        ; F5FE  묶음 2
        .byte $E0,$E0,$E0,$E0,$E0        ; F603
        .byte $E0,$E0,$E0,$E0,$E0        ; F608
        .byte $E0,$E0,$E0,$E0,$E0        ; F60D
door_colors_3:
        .byte $F0,$E0,$E0,$C0,$C0        ; F612  묶음 3
        .byte $E0,$C0,$C0,$C0,$C0        ; F617
        .byte $E0,$E0,$E0,$E0,$E0        ; F61C
        .byte $E0,$C0,$C0,$C0,$C0        ; F621
door_colors_4:
        .byte $E0,$E0,$E0,$C0,$C0        ; F626  묶음 4
        .byte $E0,$C0,$C0,$C0,$C0        ; F62B
        .byte $E0,$E0,$E0,$E0,$E0        ; F630
        .byte $E0,$C0,$C0,$C0,$C0        ; F635
door_colors_5:
        .byte $60,$60,$60,$C0,$C0        ; F63A  묶음 5
        .byte $60,$C0,$C0,$C0,$C0        ; F63F
        .byte $60,$60,$60,$60,$60        ; F644
        .byte $60,$60,$60,$60,$60        ; F649
door_colors_6:
        .byte $60,$60,$60,$60,$60        ; F64E  묶음 6
        .byte $6B,$6B,$6B,$6B,$6B        ; F653
        .byte $6B,$6B,$6B,$6B,$6B        ; F658
        .byte $6B,$6B,$6B,$6B,$6B        ; F65D

; ---- door_dest: 문을 나가면 가는 곳. 마친 바퀴 수의 하위 2비트로 네 배치 가운데 하나를 고른다
door_dest:
        .dbyt $F66A                      ; F662  -> door_dest_maps
        .dbyt $F678                      ; F664  -> door_dest_map1
        .dbyt $F686                      ; F666  -> door_dest_map2
        .dbyt $F694                      ; F668  -> door_dest_map3

; ---- door_dest_maps: 배치마다 방 0-6의 행선지 목록 포인터 7개
door_dest_maps:
        .dbyt $F724                      ; F66A  -> door_dest_lists  배치 0
        .dbyt $F72A                      ; F66C  -> door_dest_0_1
        .dbyt $F748                      ; F66E  -> door_dest_0_2
        .dbyt $F74E                      ; F670  -> door_dest_0_3
        .dbyt $F76C                      ; F672  -> door_dest_0_4
        .dbyt $F772                      ; F674  -> door_dest_0_5
        .dbyt $F778                      ; F676  -> door_dest_0_6
door_dest_map1:
        .dbyt $F77B                      ; F678  -> door_dest_1_0  배치 1
        .dbyt $F781                      ; F67A  -> door_dest_1_1
        .dbyt $F79F                      ; F67C  -> door_dest_1_2
        .dbyt $F7A5                      ; F67E  -> door_dest_1_3
        .dbyt $F7C3                      ; F680  -> door_dest_1_4
        .dbyt $F7C9                      ; F682  -> door_dest_1_5
        .dbyt $F7CF                      ; F684  -> door_dest_1_6
door_dest_map2:
        .dbyt $F7D2                      ; F686  -> door_dest_2_0  배치 2
        .dbyt $F7D8                      ; F688  -> door_dest_2_1
        .dbyt $F7F6                      ; F68A  -> door_dest_2_2
        .dbyt $F7FC                      ; F68C  -> door_dest_2_3
        .dbyt $F81A                      ; F68E  -> door_dest_2_4
        .dbyt $F820                      ; F690  -> door_dest_2_5
        .dbyt $F826                      ; F692  -> door_dest_2_6
door_dest_map3:
        .dbyt $F829                      ; F694  -> door_dest_3_0  배치 3
        .dbyt $F82F                      ; F696  -> door_dest_3_1
        .dbyt $F84D                      ; F698  -> door_dest_3_2
        .dbyt $F853                      ; F69A  -> door_dest_3_3
        .dbyt $F871                      ; F69C  -> door_dest_3_4
        .dbyt $F877                      ; F69E  -> door_dest_3_5
        .dbyt $F87D                      ; F6A0  -> door_dest_3_6

; ---- door_zone_ptr: 방 0-6의 문 영역 목록 포인터
door_zone_ptr:
        .dbyt $F6B0                      ; F6A2  -> door_zones
        .dbyt $F6B8                      ; F6A4  -> door_zones_1
        .dbyt $F6E0                      ; F6A6  -> door_zones_2
        .dbyt $F6E8                      ; F6A8  -> door_zones_3
        .dbyt $F710                      ; F6AA  -> door_zones_4
        .dbyt $F718                      ; F6AC  -> door_zones_5
        .dbyt $F720                      ; F6AE  -> door_zones_6

; ---- door_zones: 문 영역, 항목 4바이트 = 문 번호(비트 7 = 목록의 마지막), 문턱 Y, X 최소, X 최대
; find_door가 위쪽 문부터 차례로 찾고, door_timer_step은 문 번호로 바로 읽는다.
door_zones:
        .byte $01,$AC,$38,$4C            ; F6B0  방 0
        .byte $82,$AC,$B4,$C8            ; F6B4
door_zones_1:
        .byte $03,$A4,$23,$40            ; F6B8  방 1 (문 3-12)
        .byte $04,$A4,$5C,$78            ; F6BC
        .byte $05,$A4,$94,$B0            ; F6C0
        .byte $06,$A4,$CC,$E7            ; F6C4
        .byte $07,$5C,$5C,$78            ; F6C8
        .byte $08,$5C,$94,$B0            ; F6CC
        .byte $09,$5C,$CC,$E7            ; F6D0
        .byte $0A,$12,$18,$38            ; F6D4
        .byte $0B,$12,$94,$B0            ; F6D8
        .byte $8C,$12,$CC,$E7            ; F6DC
door_zones_2:
        .byte $01,$AC,$38,$4C            ; F6E0  방 2
        .byte $82,$AC,$B4,$C8            ; F6E4
door_zones_3:
        .byte $0D,$A4,$19,$34            ; F6E8  방 3 (문 13-22)
        .byte $0E,$A4,$51,$6C            ; F6EC
        .byte $0F,$A4,$89,$A4            ; F6F0
        .byte $10,$5A,$19,$34            ; F6F4
        .byte $11,$5A,$51,$6C            ; F6F8
        .byte $12,$5A,$C8,$E8            ; F6FC
        .byte $13,$12,$19,$34            ; F700
        .byte $14,$12,$51,$6C            ; F704
        .byte $15,$12,$89,$A4            ; F708
        .byte $96,$12,$C1,$DC            ; F70C
door_zones_4:
        .byte $01,$AC,$38,$4C            ; F710  방 4
        .byte $82,$AC,$B4,$C8            ; F714
door_zones_5:
        .byte $01,$AC,$38,$4C            ; F718  방 5
        .byte $82,$AC,$B4,$C8            ; F71C
door_zones_6:
        .byte $80,$00,$00,$00            ; F720  방 6: 문 없음

; ---- door_dest_lists: 행선지 목록, 항목 3바이트 = 도착할 문 번호, 방 번호, 시작 위치 번호
; 문 영역 목록과 같은 순서다. 도착할 문 번호가 0이면 열리기만 하고 나갈 수 없는 문이다.
; 방 1과 3은 복도이고, 방 0, 4, 5가 붙는 문은 배치마다 바뀐다. 방 2는 늘 문 11과 19, 방 6은 늘 문 22 뒤에 있다.
door_dest_lists:
        .byte $05,$01,$03                ; F724  배치 0, 방 0
        .byte $03,$01,$02                ; F727
door_dest_0_1:
        .byte $02,$00,$01                ; F72A  배치 0, 방 1
        .byte $00,$00,$00                ; F72D
        .byte $01,$00,$00                ; F730
        .byte $02,$04,$01                ; F733
        .byte $00,$00,$00                ; F736
        .byte $02,$05,$01                ; F739
        .byte $00,$00,$00                ; F73C
        .byte $00,$00,$00                ; F73F
        .byte $02,$02,$01                ; F742
        .byte $00,$00,$00                ; F745
door_dest_0_2:
        .byte $13,$03,$09                ; F748  배치 0, 방 2
        .byte $0B,$01,$08                ; F74B
door_dest_0_3:
        .byte $00,$00,$00                ; F74E  배치 0, 방 3
        .byte $01,$04,$00                ; F751
        .byte $00,$00,$00                ; F754
        .byte $01,$05,$00                ; F757
        .byte $00,$00,$00                ; F75A
        .byte $00,$00,$00                ; F75D
        .byte $01,$02,$00                ; F760
        .byte $00,$00,$00                ; F763
        .byte $00,$00,$00                ; F766
        .byte $13,$06,$09                ; F769
door_dest_0_4:
        .byte $0E,$03,$05                ; F76C  배치 0, 방 4
        .byte $06,$01,$04                ; F76F
door_dest_0_5:
        .byte $10,$03,$07                ; F772  배치 0, 방 5
        .byte $08,$01,$06                ; F775
door_dest_0_6:
        .byte $00,$00,$00                ; F778  배치 0, 방 6
door_dest_1_0:
        .byte $0E,$03,$05                ; F77B  배치 1, 방 0
        .byte $06,$01,$04                ; F77E
door_dest_1_1:
        .byte $02,$04,$01                ; F781  배치 1, 방 1
        .byte $00,$00,$00                ; F784
        .byte $01,$04,$00                ; F787
        .byte $02,$00,$01                ; F78A
        .byte $00,$00,$00                ; F78D
        .byte $02,$05,$01                ; F790
        .byte $00,$00,$00                ; F793
        .byte $00,$00,$00                ; F796
        .byte $02,$02,$01                ; F799
        .byte $00,$00,$00                ; F79C
door_dest_1_2:
        .byte $13,$03,$09                ; F79F  배치 1, 방 2
        .byte $0B,$01,$08                ; F7A2
door_dest_1_3:
        .byte $00,$00,$00                ; F7A5  배치 1, 방 3
        .byte $01,$00,$00                ; F7A8
        .byte $00,$00,$00                ; F7AB
        .byte $01,$05,$00                ; F7AE
        .byte $00,$00,$00                ; F7B1
        .byte $00,$00,$00                ; F7B4
        .byte $01,$02,$00                ; F7B7
        .byte $00,$00,$00                ; F7BA
        .byte $00,$00,$00                ; F7BD
        .byte $13,$06,$09                ; F7C0
door_dest_1_4:
        .byte $05,$01,$03                ; F7C3  배치 1, 방 4
        .byte $03,$01,$02                ; F7C6
door_dest_1_5:
        .byte $10,$03,$07                ; F7C9  배치 1, 방 5
        .byte $08,$01,$06                ; F7CC
door_dest_1_6:
        .byte $00,$00,$00                ; F7CF  배치 1, 방 6
door_dest_2_0:
        .byte $0E,$03,$05                ; F7D2  배치 2, 방 0
        .byte $06,$01,$04                ; F7D5
door_dest_2_1:
        .byte $02,$05,$01                ; F7D8  배치 2, 방 1
        .byte $00,$00,$00                ; F7DB
        .byte $01,$05,$00                ; F7DE
        .byte $02,$00,$01                ; F7E1
        .byte $00,$00,$00                ; F7E4
        .byte $02,$04,$01                ; F7E7
        .byte $00,$00,$00                ; F7EA
        .byte $00,$00,$00                ; F7ED
        .byte $02,$02,$01                ; F7F0
        .byte $00,$00,$00                ; F7F3
door_dest_2_2:
        .byte $13,$03,$09                ; F7F6  배치 2, 방 2
        .byte $0B,$01,$08                ; F7F9
door_dest_2_3:
        .byte $00,$00,$00                ; F7FC  배치 2, 방 3
        .byte $01,$00,$00                ; F7FF
        .byte $00,$00,$00                ; F802
        .byte $01,$04,$00                ; F805
        .byte $00,$00,$00                ; F808
        .byte $00,$00,$00                ; F80B
        .byte $01,$02,$00                ; F80E
        .byte $00,$00,$00                ; F811
        .byte $00,$00,$00                ; F814
        .byte $13,$06,$09                ; F817
door_dest_2_4:
        .byte $10,$03,$07                ; F81A  배치 2, 방 4
        .byte $08,$01,$06                ; F81D
door_dest_2_5:
        .byte $05,$01,$03                ; F820  배치 2, 방 5
        .byte $03,$01,$02                ; F823
door_dest_2_6:
        .byte $00,$00,$00                ; F826  배치 2, 방 6
door_dest_3_0:
        .byte $10,$03,$07                ; F829  배치 3, 방 0
        .byte $08,$01,$06                ; F82C
door_dest_3_1:
        .byte $02,$05,$01                ; F82F  배치 3, 방 1
        .byte $00,$00,$00                ; F832
        .byte $01,$05,$00                ; F835
        .byte $02,$04,$01                ; F838
        .byte $00,$00,$00                ; F83B
        .byte $02,$00,$01                ; F83E
        .byte $00,$00,$00                ; F841
        .byte $00,$00,$00                ; F844
        .byte $02,$02,$01                ; F847
        .byte $00,$00,$00                ; F84A
door_dest_3_2:
        .byte $13,$03,$09                ; F84D  배치 3, 방 2
        .byte $0B,$01,$08                ; F850
door_dest_3_3:
        .byte $00,$00,$00                ; F853  배치 3, 방 3
        .byte $01,$04,$00                ; F856
        .byte $00,$00,$00                ; F859
        .byte $01,$00,$00                ; F85C
        .byte $00,$00,$00                ; F85F
        .byte $00,$00,$00                ; F862
        .byte $01,$02,$00                ; F865
        .byte $00,$00,$00                ; F868
        .byte $00,$00,$00                ; F86B
        .byte $13,$06,$09                ; F86E
door_dest_3_4:
        .byte $0E,$03,$05                ; F871  배치 3, 방 4
        .byte $06,$01,$04                ; F874
door_dest_3_5:
        .byte $05,$01,$03                ; F877  배치 3, 방 5
        .byte $03,$01,$02                ; F87A
door_dest_3_6:
        .byte $00,$00,$00                ; F87D  배치 3, 방 6

; ---- player_hit_tbl: 방 0-6의 주인공 충돌 검사 루틴 (check_player_hit)
player_hit_tbl:
        .dbyt $C52F                      ; F880  -> hit_room0
        .dbyt $C5E6                      ; F882  -> hit_room1
        .dbyt $C619                      ; F884  -> hit_room2
        .dbyt $C61B                      ; F886  -> hit_room3
        .dbyt $C61D                      ; F888  -> hit_room4
        .dbyt $C638                      ; F88A  -> hit_room5
        .dbyt $C660                      ; F88C  -> hit_room6

; ---- enemy_hit_tbl: 방 0-6의 적 명중 검사 루틴 (check_enemy_hit)
enemy_hit_tbl:
        .dbyt $C9F4                      ; F88E  -> enemy_hit_none
        .dbyt $C9F4                      ; F890  -> enemy_hit_none
        .dbyt $C9F4                      ; F892  -> enemy_hit_none
        .dbyt $C9F4                      ; F894  -> enemy_hit_none
        .dbyt $C9F5                      ; F896  -> enemy_hit_scan
        .dbyt $C9F5                      ; F898  -> enemy_hit_scan
        .dbyt $C9F5                      ; F89A  -> enemy_hit_scan

; ---- test_page_tbl: 테스트 화면 0-3 (test_mode)
test_page_tbl:
        .dbyt $CADA                      ; F89C  -> test_io
        .dbyt $CB28                      ; F89E  -> test_counter1
        .dbyt $CB35                      ; F8A0  -> test_counter2
        .dbyt $CB99                      ; F8A2  -> test_dips

; ---- test_io_tbl: 입력 검사 화면의 단계 0-2
test_io_tbl:
        .dbyt $CAE7                      ; F8A4  -> test_io_draw
        .dbyt $CAF5                      ; F8A6  -> test_io_show
        .dbyt $CB11                      ; F8A8  -> test_next_page

; ---- test_cnt1_tbl: 코인 카운터 1 화면의 단계 0-3
test_cnt1_tbl:
        .dbyt $CB42                      ; F8AA  -> test_cnt1_draw
        .dbyt $CB5D                      ; F8AC  -> test_cnt1_pulse
        .dbyt $CB62                      ; F8AE  -> test_cnt_wait
        .dbyt $CB6B                      ; F8B0  -> test_cnt_next

; ---- test_cnt2_tbl: 코인 카운터 2 화면의 단계 0-3
test_cnt2_tbl:
        .dbyt $CB55                      ; F8B2  -> test_cnt2_draw
        .dbyt $CB72                      ; F8B4  -> test_cnt2_pulse
        .dbyt $CB62                      ; F8B6  -> test_cnt_wait
        .dbyt $CB6B                      ; F8B8  -> test_cnt_next

; ---- test_dips_tbl: DIP 스위치 화면의 단계 0-2
test_dips_tbl:
        .dbyt $CBA6                      ; F8BA  -> test_dips_draw
        .dbyt $CBB4                      ; F8BC  -> test_dips_show
        .dbyt $CBB9                      ; F8BE  -> test_first_page

; ---- test_bonus_tbl: 보너스 설정 0-3의 표시값, 항목 7바이트
; +0 = 둘째 보너스가 있으면 1, +1..+3 = 첫 보너스 점수 숫자, +4..+6 = 그 뒤 되풀이되는 점수 숫자. 화면에서는 뒤에 "00"이 붙는다.
test_bonus_tbl:
        .byte $01,$02,$00,$00,$05,$00,$00 ; F8C0  20000점, 그 뒤 50000점마다
        .byte $01,$03,$00,$00,$06,$00,$00 ; F8C7  30000점, 그 뒤 60000점마다
        .byte $00,$03,$00,$00,$00,$00,$00 ; F8CE  30000점 한 번만
        .byte $00,$04,$00,$00,$00,$00,$00 ; F8D5  40000점 한 번만

; ---- 테스트 화면 메시지: 화면 위치 2바이트 + 글자, "/" = 새 위치, "?" = 끝 (print_at). 문구 사이의 $00은 읽히지 않는다
msg_test_cnt1:
        .dbyt $3D1F                      ; F8DC  화면 위치
        .byte $49,$4F,$40,$54,$45,$53,$54,$2F ; F8DE  글자: 'IO TEST'
        .dbyt $3D21                      ; F8E6  화면 위치
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$2F ; F8E8  글자: '             '
        .dbyt $3D50                      ; F8F6  화면 위치
        .byte $43,$4F,$49,$4E,$40,$43,$4F,$55,$4E,$54,$45,$52,$31,$3F ; F8F8  글자: 'COIN COUNTER1'
        .byte $00                        ; F906
msg_test_cnt2:
        .dbyt $3D1F                      ; F907  화면 위치
        .byte $49,$4F,$40,$54,$45,$53,$54,$2F ; F909  글자: 'IO TEST'
        .dbyt $3D21                      ; F911  화면 위치
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$2F ; F913  글자: '             '
        .dbyt $3D50                      ; F921  화면 위치
        .byte $43,$4F,$49,$4E,$40,$43,$4F,$55,$4E,$54,$45,$52,$32,$3F ; F923  글자: 'COIN COUNTER2'
        .byte $00                        ; F931
msg_test_io:
        .dbyt $3D1F                      ; F932  화면 위치
        .byte $49,$4F,$40,$54,$45,$53,$54,$2F ; F934  글자: 'IO TEST'
        .dbyt $3C9A                      ; F93C  화면 위치
        .byte $31,$50,$40,$4C,$45,$46,$54,$2F ; F93E  글자: '1P LEFT'
        .dbyt $3C98                      ; F946  화면 위치
        .byte $31,$50,$40,$52,$49,$47,$48,$54,$2F ; F948  글자: '1P RIGHT'
        .dbyt $3C96                      ; F951  화면 위치
        .byte $31,$50,$40,$55,$50,$2F    ; F953  글자: '1P UP'
        .dbyt $3C94                      ; F959  화면 위치
        .byte $31,$50,$40,$44,$4F,$57,$4E,$2F ; F95B  글자: '1P DOWN'
        .dbyt $3C92                      ; F963  화면 위치
        .byte $31,$50,$40,$44,$4F,$4F,$52,$2F ; F965  글자: '1P DOOR'
        .dbyt $3C90                      ; F96D  화면 위치
        .byte $31,$50,$40,$48,$45,$41,$44,$2F ; F96F  글자: '1P HEAD'
        .dbyt $3E3A                      ; F977  화면 위치
        .byte $32,$50,$40,$4C,$45,$46,$54,$2F ; F979  글자: '2P LEFT'
        .dbyt $3E38                      ; F981  화면 위치
        .byte $32,$50,$40,$52,$49,$47,$48,$54,$2F ; F983  글자: '2P RIGHT'
        .dbyt $3E36                      ; F98C  화면 위치
        .byte $32,$50,$40,$55,$50,$2F    ; F98E  글자: '2P UP'
        .dbyt $3E34                      ; F994  화면 위치
        .byte $32,$50,$40,$44,$4F,$57,$4E,$2F ; F996  글자: '2P DOWN'
        .dbyt $3E32                      ; F99E  화면 위치
        .byte $32,$50,$40,$44,$4F,$4F,$52,$2F ; F9A0  글자: '2P DOOR'
        .dbyt $3E30                      ; F9A8  화면 위치
        .byte $32,$50,$40,$48,$45,$41,$44,$2F ; F9AA  글자: '2P HEAD'
        .dbyt $3D4B                      ; F9B2  화면 위치
        .byte $43,$4F,$49,$4E,$31,$2F    ; F9B4  글자: 'COIN1'
        .dbyt $3D49                      ; F9BA  화면 위치
        .byte $43,$4F,$49,$4E,$32,$2F    ; F9BC  글자: 'COIN2'
        .dbyt $3D47                      ; F9C2  화면 위치
        .byte $53,$45,$52,$56,$49,$43,$45,$2F ; F9C4  글자: 'SERVICE'
        .dbyt $3D45                      ; F9CC  화면 위치
        .byte $31,$50,$40,$53,$54,$41,$52,$54,$2F ; F9CE  글자: '1P START'
        .dbyt $3D21                      ; F9D7  화면 위치
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$2F ; F9D9  글자: '             '
        .dbyt $3D43                      ; F9E7  화면 위치
        .byte $32,$50,$40,$53,$54,$41,$52,$54,$3F ; F9E9  글자: '2P START'
        .byte $00                        ; F9F2
msg_test_dips:
        .dbyt $3D3C                      ; F9F3  화면 위치
        .byte $44,$49,$50,$53,$57,$40,$40,$40,$53,$45,$4C,$45,$43,$54,$2F ; F9F5  글자: 'DIPSW   SELECT'
        .dbyt $3C94                      ; FA04  화면 위치
        .byte $42,$4F,$4E,$55,$53,$40,$40,$50,$4F,$49,$4E,$54,$2F ; FA06  글자: 'BONUS  POINT'
        .dbyt $3D31                      ; FA13  화면 위치
        .byte $46,$49,$52,$53,$54,$2F    ; FA15  글자: 'FIRST'
        .dbyt $3EB1                      ; FA1B  화면 위치
        .byte $30,$30,$40,$50,$4F,$49,$4E,$54,$53,$2F ; FA1D  글자: '00 POINTS'
        .dbyt $3C8B                      ; FA27  화면 위치
        .byte $44,$45,$4D,$4F,$40,$40,$53,$4F,$55,$4E,$44,$2F ; FA29  글자: 'DEMO  SOUND'
        .dbyt $3CC3                      ; FA35  화면 위치
        .byte $4C,$45,$56,$45,$4C,$2F    ; FA37  글자: 'LEVEL'
        .dbyt $3C89                      ; FA3D  화면 위치
        .byte $50,$4C,$41,$59,$45,$52,$2F ; FA3F  글자: 'PLAYER'
        .dbyt $3D21                      ; FA46  화면 위치
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$3F ; FA48  글자: '             '
        .byte $00                        ; FA56
msg_table:
        .dbyt $3CC7                      ; FA57  화면 위치
        .byte $54,$41,$42,$4C,$45,$40,$40,$40,$3F ; FA59  글자: 'TABLE   '
msg_upright:
        .dbyt $3CC7                      ; FA62  화면 위치
        .byte $55,$50,$40,$52,$49,$47,$48,$54,$3F ; FA64  글자: 'UP RIGHT'

; ---- msg_free_play: 둘째 줄은 코인 2 요금을 지우는 빈칸이다
msg_free_play:
        .dbyt $3C99                      ; FA6D  화면 위치
        .byte $46,$52,$45,$45,$40,$40,$50,$4C,$41,$59,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$2F ; FA6F  글자: 'FREE  PLAY             '
        .dbyt $3C97                      ; FA87  화면 위치
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$3F ; FA89  글자: '                       '
msg_coin2_none:
        .dbyt $3C97                      ; FAA1  화면 위치
        .byte $43,$4F,$49,$4E,$32,$40,$40,$49,$4E,$56,$41,$4C,$49,$44,$49,$54,$59,$40,$40,$40,$40,$40,$40,$3F ; FAA3  글자: 'COIN2  INVALIDITY      '
msg_coin1_rate:
        .dbyt $3C99                      ; FABB  화면 위치
        .byte $43,$4F,$49,$4E,$31,$40,$40,$2F ; FABD  글자: 'COIN1  '
        .dbyt $3D99                      ; FAC5  화면 위치
        .byte $40,$40,$43,$4F,$49,$4E,$40,$40,$2F ; FAC7  글자: '  COIN  '
        .dbyt $3EB9                      ; FAD0  화면 위치
        .byte $40,$40,$50,$4C,$41,$59,$3F ; FAD2  글자: '  PLAY'
msg_coin2_rate:
        .dbyt $3C97                      ; FAD9  화면 위치
        .byte $43,$4F,$49,$4E,$32,$40,$40,$2F ; FADB  글자: 'COIN2  '
        .dbyt $3D97                      ; FAE3  화면 위치
        .byte $40,$40,$43,$4F,$49,$4E,$40,$40,$2F ; FAE5  글자: '  COIN  '
        .dbyt $3EB7                      ; FAEE  화면 위치
        .byte $40,$40,$50,$4C,$41,$59,$3F ; FAF0  글자: '  PLAY'
msg_on:
        .dbyt $3E4B                      ; FAF7  화면 위치
        .byte $4F,$4E,$40,$3F            ; FAF9  글자: 'ON '
msg_off:
        .dbyt $3E4B                      ; FAFD  화면 위치
        .byte $4F,$46,$46,$3F            ; FAFF  글자: 'OFF'
msg_bonus_every:
        .dbyt $3D2D                      ; FB03  화면 위치
        .byte $45,$56,$45,$52,$59,$2F    ; FB05  글자: 'EVERY'
        .dbyt $3EAD                      ; FB0B  화면 위치
        .byte $30,$30,$40,$50,$4F,$49,$4E,$54,$53,$3F ; FB0D  글자: '00 POINTS'

; ---- msg_only_unused: "ONLY". 참조하는 곳이 없다 (보너스가 한 번뿐일 때 쓰려던 문구로 보임)
msg_only_unused:
        .dbyt $3F0D                      ; FB17  화면 위치
        .byte $4F,$4E,$4C,$59,$3F        ; FB19  글자: 'ONLY'

; ---- msg_level: 난이도 이름 네 개, 15바이트 간격 (show_dsw2가 번호 x 15로 찾는다)
msg_level:
        .dbyt $3DA3                      ; FB1E  화면 위치
        .byte $31,$40,$45,$41,$53,$59,$40,$40,$40,$40,$40,$40,$3F ; FB20  글자: '1 EASY      '
        .dbyt $3DA3                      ; FB2D  화면 위치
        .byte $32,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$3F ; FB2F  글자: '2           '
        .dbyt $3DA3                      ; FB3C  화면 위치
        .byte $33,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$40,$3F ; FB3E  글자: '3           '
        .dbyt $3DA3                      ; FB4B  화면 위치
        .byte $34,$40,$44,$49,$46,$46,$49,$43,$55,$4C,$54,$59,$3F ; FB4D  글자: '4 DIFFICULTY'

; ---- tiles_ram_check: "RAM CHECK"의 타일 번호, 0으로 끝남 (stack_ram_bad)
tiles_ram_check:
        .byte $22,$11,$1D,$10,$13,$18,$15,$13,$1B,$00 ; FB5A

; ---- tiles_ram1_bad: "RAM1 BAD"의 타일 번호, 0으로 끝남 (stack_ram_bad)
tiles_ram1_bad:
        .byte $22,$11,$1D,$01,$10,$12,$11,$14,$00 ; FB64

; ---- rom_sums: 8KB 구간별 바이트 합 16비트, $6000부터 다섯 구간 (selftest_rom)
; 덤프에서 따로 계산한 합과 다섯 값이 모두 같다(독립 검증).
rom_sums:
        .dbyt $4050,$C2B3,$B97E,$60AA,$2DAF ; FB6D

; ---- rom_sum_pad: 참조하는 곳이 없는 2바이트. ? 마지막 구간의 합이 표 자신을 포함해도 맞도록 넣은 보정값일 수 있다
rom_sum_pad:
        .byte $2C,$80                    ; FB77
