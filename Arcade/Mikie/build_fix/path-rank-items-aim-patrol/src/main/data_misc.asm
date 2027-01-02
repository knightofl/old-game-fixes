* data_misc.asm - $F43C 부터

* ---- door_tile_ptr: 문 그림의 타일 묶음 18개. draw_door가 door_gfx_idx(문 번호별 표)의 첫 바이트로 고른다
door_tile_ptr
        FDB    door_tiles               ; F43C
        FDB    door_tiles_1             ; F43E
        FDB    door_tiles_2             ; F440
        FDB    door_tiles_3             ; F442
        FDB    door_tiles_4             ; F444
        FDB    door_tiles_5             ; F446
        FDB    door_tiles_6             ; F448
        FDB    door_tiles_7             ; F44A
        FDB    door_tiles_8             ; F44C
        FDB    door_tiles_9             ; F44E
        FDB    door_tiles_10            ; F450
        FDB    door_tiles_11            ; F452
        FDB    door_tiles_12            ; F454
        FDB    door_tiles_13            ; F456
        FDB    door_tiles_14            ; F458
        FDB    door_tiles_15            ; F45A
        FDB    door_tiles_16            ; F45C
        FDB    door_tiles_17            ; F45E

* ---- door_color_ptr: 문 그림의 색 묶음 7개. 표의 둘째 바이트로 고른다
door_color_ptr
        FDB    door_colors              ; F460
        FDB    door_colors_1            ; F462
        FDB    door_colors_2            ; F464
        FDB    door_colors_3            ; F466
        FDB    door_colors_4            ; F468
        FDB    door_colors_5            ; F46A
        FDB    door_colors_6            ; F46C

* ---- door_tiles: 문 타일 묶음, 한 묶음은 20바이트(세로 5칸 x 4줄). 한 줄이 비디오 RAM의 연속한 5바이트다
door_tiles
        FCB    $6A,$44,$34,$14,$14      ; F46E          묶음 0
        FCB    $6A,$EE,$71,$E4,$D4      ; F473
        FCB    $6A,$48,$DC,$DB,$E1      ; F478
        FCB    $6A,$E6,$E5,$F1,$EF      ; F47D
door_tiles_1
        FCB    $6A,$51,$13,$AB,$A2      ; F482          묶음 1
        FCB    $6A,$EE,$71,$E4,$A6      ; F487
        FCB    $6A,$46,$1C,$9E,$C6      ; F48C
        FCB    $6A,$44,$34,$14,$14      ; F491
door_tiles_2
        FCB    $92,$91,$88,$87,$86      ; F496          묶음 2
        FCB    $EE,$9B,$9A,$96,$95      ; F49B
        FCB    $EE,$6A,$6A,$9D,$9C      ; F4A0
        FCB    $F4,$D5,$D1,$D0,$C7      ; F4A5
door_tiles_3
        FCB    $B5,$B4,$B0,$AC,$82      ; F4AA          묶음 3
        FCB    $C2,$C1,$BB,$C0,$B6      ; F4AF
        FCB    $EE,$6A,$6A,$9D,$C3      ; F4B4
        FCB    $EE,$6A,$6A,$9D,$9C      ; F4B9
door_tiles_4
        FCB    $AF,$91,$88,$78,$78      ; F4BE          묶음 4
        FCB    $EE,$37,$36,$36,$36      ; F4C3
        FCB    $EE,$FF,$FF,$FF,$FF      ; F4C8
        FCB    $F4,$47,$45,$38,$38      ; F4CD
door_tiles_5
        FCB    $F8,$1D,$1E,$1B,$A1      ; F4D2          묶음 5
        FCB    $F8,$1D,$DE,$DE,$B2      ; F4D7
        FCB    $F8,$1D,$CD,$CD,$B3      ; F4DC
        FCB    $F8,$1D,$1E,$1B,$A1      ; F4E1
door_tiles_6
        FCB    $6A,$44,$34,$14,$14      ; F4E6          묶음 6
        FCB    $6A,$45,$35,$25,$15      ; F4EB
        FCB    $6A,$45,$36,$26,$16      ; F4F0
        FCB    $6A,$47,$27,$17,$17      ; F4F5
door_tiles_7
        FCB    $6A,$47,$37,$17,$17      ; F4FA          묶음 7
        FCB    $6A,$45,$36,$26,$16      ; F4FF
        FCB    $6A,$45,$36,$25,$15      ; F504
        FCB    $6A,$44,$34,$14,$14      ; F509
door_tiles_8
        FCB    $9F,$44,$34,$14,$14      ; F50E          묶음 8
        FCB    $EE,$45,$36,$25,$15      ; F513
        FCB    $EE,$45,$36,$26,$16      ; F518
        FCB    $F4,$47,$37,$17,$17      ; F51D
door_tiles_9
        FCB    $1D,$1E,$1B,$A1,$A1      ; F522          묶음 9
        FCB    $F4,$47,$CE,$17,$17      ; F527
        FCB    $EE,$45,$36,$26,$16      ; F52C
        FCB    $EE,$45,$CC,$25,$15      ; F531
door_tiles_10
        FCB    $AF,$44,$34,$14,$14      ; F536          묶음 10
        FCB    $EE,$45,$36,$36,$36      ; F53B
        FCB    $EE,$45,$36,$36,$36      ; F540
        FCB    $F4,$47,$37,$17,$17      ; F545
door_tiles_11
        FCB    $F8,$EB,$EB,$A7,$A3      ; F54A          묶음 11
        FCB    $F8,$1D,$1E,$1B,$A1      ; F54F
        FCB    $F8,$1D,$CD,$CD,$B3      ; F554
        FCB    $F8,$1D,$DE,$DE,$B2      ; F559
door_tiles_12
        FCB    $F8,$1D,$1E,$1B,$A1      ; F55E          묶음 12
        FCB    $F8,$1D,$B2,$B1,$B1      ; F563
        FCB    $F8,$1D,$B3,$93,$93      ; F568
        FCB    $F8,$1D,$1E,$1B,$A1      ; F56D
door_tiles_13
        FCB    $F8,$EB,$EB,$A7,$A3      ; F572          묶음 13
        FCB    $F8,$1D,$1E,$1B,$A1      ; F577
        FCB    $F8,$1D,$B3,$93,$93      ; F57C
        FCB    $F8,$1D,$B2,$B1,$B1      ; F581
door_tiles_14
        FCB    $92,$91,$88,$78,$78      ; F586          묶음 14
        FCB    $EE,$37,$36,$36,$36      ; F58B
        FCB    $EE,$FF,$FF,$FF,$FF      ; F590
        FCB    $F4,$47,$45,$38,$38      ; F595
door_tiles_15
        FCB    $B5,$B4,$B0,$77,$77      ; F59A          묶음 15
        FCB    $C2,$76,$58,$48,$48      ; F59F
        FCB    $EE,$FF,$FF,$FF,$FF      ; F5A4
        FCB    $EE,$FF,$FF,$FF,$FF      ; F5A9
door_tiles_16
        FCB    $9F,$44,$34,$14,$14      ; F5AE          묶음 16
        FCB    $EE,$45,$36,$36,$36      ; F5B3
        FCB    $EE,$45,$36,$36,$36      ; F5B8
        FCB    $F4,$47,$37,$17,$17      ; F5BD
door_tiles_17
        FCB    $1D,$1E,$1B,$A1,$A1      ; F5C2          묶음 17
        FCB    $F4,$47,$CE,$17,$17      ; F5C7
        FCB    $EE,$45,$36,$36,$36      ; F5CC
        FCB    $EE,$45,$CC,$36,$36      ; F5D1

* ---- door_colors: 문 색 묶음(색 RAM 값), 배열은 door_tiles와 같다
door_colors
        FCB    $E0,$E0,$E0,$E0,$E0      ; F5D6          묶음 0
        FCB    $E0,$E0,$E0,$E0,$E0      ; F5DB
        FCB    $E0,$E0,$E0,$E0,$E0      ; F5E0
        FCB    $E0,$E0,$E0,$E0,$E0      ; F5E5
door_colors_1
        FCB    $60,$60,$60,$60,$60      ; F5EA          묶음 1
        FCB    $60,$60,$60,$60,$60      ; F5EF
        FCB    $60,$60,$60,$60,$60      ; F5F4
        FCB    $60,$60,$60,$60,$60      ; F5F9
door_colors_2
        FCB    $F0,$E0,$E0,$E0,$E0      ; F5FE          묶음 2
        FCB    $E0,$E0,$E0,$E0,$E0      ; F603
        FCB    $E0,$E0,$E0,$E0,$E0      ; F608
        FCB    $E0,$E0,$E0,$E0,$E0      ; F60D
door_colors_3
        FCB    $F0,$E0,$E0,$C0,$C0      ; F612          묶음 3
        FCB    $E0,$C0,$C0,$C0,$C0      ; F617
        FCB    $E0,$E0,$E0,$E0,$E0      ; F61C
        FCB    $E0,$C0,$C0,$C0,$C0      ; F621
door_colors_4
        FCB    $E0,$E0,$E0,$C0,$C0      ; F626          묶음 4
        FCB    $E0,$C0,$C0,$C0,$C0      ; F62B
        FCB    $E0,$E0,$E0,$E0,$E0      ; F630
        FCB    $E0,$C0,$C0,$C0,$C0      ; F635
door_colors_5
        FCB    $60,$60,$60,$C0,$C0      ; F63A          묶음 5
        FCB    $60,$C0,$C0,$C0,$C0      ; F63F
        FCB    $60,$60,$60,$60,$60      ; F644
        FCB    $60,$60,$60,$60,$60      ; F649
door_colors_6
        FCB    $60,$60,$60,$60,$60      ; F64E          묶음 6
        FCB    $6B,$6B,$6B,$6B,$6B      ; F653
        FCB    $6B,$6B,$6B,$6B,$6B      ; F658
        FCB    $6B,$6B,$6B,$6B,$6B      ; F65D

* ---- door_dest: 문을 나가면 가는 곳. 마친 바퀴 수의 하위 2비트로 네 배치 가운데 하나를 고른다
door_dest
        FDB    door_dest_maps           ; F662
        FDB    door_dest_map1           ; F664
        FDB    door_dest_map2           ; F666
        FDB    door_dest_map3           ; F668

* ---- door_dest_maps: 배치마다 방 0-6의 행선지 목록 포인터 7개
door_dest_maps
        FDB    door_dest_lists          ; F66A          배치 0
        FDB    door_dest_0_1            ; F66C
        FDB    door_dest_0_2            ; F66E
        FDB    door_dest_0_3            ; F670
        FDB    door_dest_0_4            ; F672
        FDB    door_dest_0_5            ; F674
        FDB    door_dest_0_6            ; F676
door_dest_map1
        FDB    door_dest_1_0            ; F678          배치 1
        FDB    door_dest_1_1            ; F67A
        FDB    door_dest_1_2            ; F67C
        FDB    door_dest_1_3            ; F67E
        FDB    door_dest_1_4            ; F680
        FDB    door_dest_1_5            ; F682
        FDB    door_dest_1_6            ; F684
door_dest_map2
        FDB    door_dest_2_0            ; F686          배치 2
        FDB    door_dest_2_1            ; F688
        FDB    door_dest_2_2            ; F68A
        FDB    door_dest_2_3            ; F68C
        FDB    door_dest_2_4            ; F68E
        FDB    door_dest_2_5            ; F690
        FDB    door_dest_2_6            ; F692
door_dest_map3
        FDB    door_dest_3_0            ; F694          배치 3
        FDB    door_dest_3_1            ; F696
        FDB    door_dest_3_2            ; F698
        FDB    door_dest_3_3            ; F69A
        FDB    door_dest_3_4            ; F69C
        FDB    door_dest_3_5            ; F69E
        FDB    door_dest_3_6            ; F6A0

* ---- door_zone_ptr: 방 0-6의 문 영역 목록 포인터
door_zone_ptr
        FDB    door_zones               ; F6A2
        FDB    door_zones_1             ; F6A4
        FDB    door_zones_2             ; F6A6
        FDB    door_zones_3             ; F6A8
        FDB    door_zones_4             ; F6AA
        FDB    door_zones_5             ; F6AC
        FDB    door_zones_6             ; F6AE

* ---- door_zones: 문 영역, 항목 4바이트 = 문 번호(비트 7 = 목록의 마지막), 문턱 Y, X 최소, X 최대
* find_door가 위쪽 문부터 차례로 찾고, door_timer_step은 문 번호로 바로 읽는다.
door_zones
        FCB    $01,$AC,$38,$4C          ; F6B0          방 0
        FCB    $82,$AC,$B4,$C8          ; F6B4
door_zones_1
        FCB    $03,$A4,$23,$40          ; F6B8          방 1 (문 3-12)
        FCB    $04,$A4,$5C,$78          ; F6BC
        FCB    $05,$A4,$94,$B0          ; F6C0
        FCB    $06,$A4,$CC,$E7          ; F6C4
        FCB    $07,$5C,$5C,$78          ; F6C8
        FCB    $08,$5C,$94,$B0          ; F6CC
        FCB    $09,$5C,$CC,$E7          ; F6D0
        FCB    $0A,$12,$18,$38          ; F6D4
        FCB    $0B,$12,$94,$B0          ; F6D8
        FCB    $8C,$12,$CC,$E7          ; F6DC
door_zones_2
        FCB    $01,$AC,$38,$4C          ; F6E0          방 2
        FCB    $82,$AC,$B4,$C8          ; F6E4
door_zones_3
        FCB    $0D,$A4,$19,$34          ; F6E8          방 3 (문 13-22)
        FCB    $0E,$A4,$51,$6C          ; F6EC
        FCB    $0F,$A4,$89,$A4          ; F6F0
        FCB    $10,$5A,$19,$34          ; F6F4
        FCB    $11,$5A,$51,$6C          ; F6F8
        FCB    $12,$5A,$C8,$E8          ; F6FC
        FCB    $13,$12,$19,$34          ; F700
        FCB    $14,$12,$51,$6C          ; F704
        FCB    $15,$12,$89,$A4          ; F708
        FCB    $96,$12,$C1,$DC          ; F70C
door_zones_4
        FCB    $01,$AC,$38,$4C          ; F710          방 4
        FCB    $82,$AC,$B4,$C8          ; F714
door_zones_5
        FCB    $01,$AC,$38,$4C          ; F718          방 5
        FCB    $82,$AC,$B4,$C8          ; F71C
door_zones_6
        FCB    $80,$00,$00,$00          ; F720          방 6: 문 없음

* ---- door_dest_lists: 행선지 목록, 항목 3바이트 = 도착할 문 번호, 방 번호, 시작 위치 번호
* 문 영역 목록과 같은 순서다. 도착할 문 번호가 0이면 열리기만 하고 나갈 수 없는 문이다.
* 방 1과 3은 복도이고, 방 0, 4, 5가 붙는 문은 배치마다 바뀐다. 방 2는 늘 문 11과 19, 방 6은 늘 문 22 뒤에 있다.
door_dest_lists
        FCB    $05,$01,$03              ; F724          배치 0, 방 0
        FCB    $03,$01,$02              ; F727
door_dest_0_1
        FCB    $02,$00,$01              ; F72A          배치 0, 방 1
        FCB    $00,$00,$00              ; F72D
        FCB    $01,$00,$00              ; F730
        FCB    $02,$04,$01              ; F733
        FCB    $00,$00,$00              ; F736
        FCB    $02,$05,$01              ; F739
        FCB    $00,$00,$00              ; F73C
        FCB    $00,$00,$00              ; F73F
        FCB    $02,$02,$01              ; F742
        FCB    $00,$00,$00              ; F745
door_dest_0_2
        FCB    $13,$03,$09              ; F748          배치 0, 방 2
        FCB    $0B,$01,$08              ; F74B
door_dest_0_3
        FCB    $00,$00,$00              ; F74E          배치 0, 방 3
        FCB    $01,$04,$00              ; F751
        FCB    $00,$00,$00              ; F754
        FCB    $01,$05,$00              ; F757
        FCB    $00,$00,$00              ; F75A
        FCB    $00,$00,$00              ; F75D
        FCB    $01,$02,$00              ; F760
        FCB    $00,$00,$00              ; F763
        FCB    $00,$00,$00              ; F766
        FCB    $13,$06,$09              ; F769
door_dest_0_4
        FCB    $0E,$03,$05              ; F76C          배치 0, 방 4
        FCB    $06,$01,$04              ; F76F
door_dest_0_5
        FCB    $10,$03,$07              ; F772          배치 0, 방 5
        FCB    $08,$01,$06              ; F775
door_dest_0_6
        FCB    $00,$00,$00              ; F778          배치 0, 방 6
door_dest_1_0
        FCB    $0E,$03,$05              ; F77B          배치 1, 방 0
        FCB    $06,$01,$04              ; F77E
door_dest_1_1
        FCB    $02,$04,$01              ; F781          배치 1, 방 1
        FCB    $00,$00,$00              ; F784
        FCB    $01,$04,$00              ; F787
        FCB    $02,$00,$01              ; F78A
        FCB    $00,$00,$00              ; F78D
        FCB    $02,$05,$01              ; F790
        FCB    $00,$00,$00              ; F793
        FCB    $00,$00,$00              ; F796
        FCB    $02,$02,$01              ; F799
        FCB    $00,$00,$00              ; F79C
door_dest_1_2
        FCB    $13,$03,$09              ; F79F          배치 1, 방 2
        FCB    $0B,$01,$08              ; F7A2
door_dest_1_3
        FCB    $00,$00,$00              ; F7A5          배치 1, 방 3
        FCB    $01,$00,$00              ; F7A8
        FCB    $00,$00,$00              ; F7AB
        FCB    $01,$05,$00              ; F7AE
        FCB    $00,$00,$00              ; F7B1
        FCB    $00,$00,$00              ; F7B4
        FCB    $01,$02,$00              ; F7B7
        FCB    $00,$00,$00              ; F7BA
        FCB    $00,$00,$00              ; F7BD
        FCB    $13,$06,$09              ; F7C0
door_dest_1_4
        FCB    $05,$01,$03              ; F7C3          배치 1, 방 4
        FCB    $03,$01,$02              ; F7C6
door_dest_1_5
        FCB    $10,$03,$07              ; F7C9          배치 1, 방 5
        FCB    $08,$01,$06              ; F7CC
door_dest_1_6
        FCB    $00,$00,$00              ; F7CF          배치 1, 방 6
door_dest_2_0
        FCB    $0E,$03,$05              ; F7D2          배치 2, 방 0
        FCB    $06,$01,$04              ; F7D5
door_dest_2_1
        FCB    $02,$05,$01              ; F7D8          배치 2, 방 1
        FCB    $00,$00,$00              ; F7DB
        FCB    $01,$05,$00              ; F7DE
        FCB    $02,$00,$01              ; F7E1
        FCB    $00,$00,$00              ; F7E4
        FCB    $02,$04,$01              ; F7E7
        FCB    $00,$00,$00              ; F7EA
        FCB    $00,$00,$00              ; F7ED
        FCB    $02,$02,$01              ; F7F0
        FCB    $00,$00,$00              ; F7F3
door_dest_2_2
        FCB    $13,$03,$09              ; F7F6          배치 2, 방 2
        FCB    $0B,$01,$08              ; F7F9
door_dest_2_3
        FCB    $00,$00,$00              ; F7FC          배치 2, 방 3
        FCB    $01,$00,$00              ; F7FF
        FCB    $00,$00,$00              ; F802
        FCB    $01,$04,$00              ; F805
        FCB    $00,$00,$00              ; F808
        FCB    $00,$00,$00              ; F80B
        FCB    $01,$02,$00              ; F80E
        FCB    $00,$00,$00              ; F811
        FCB    $00,$00,$00              ; F814
        FCB    $13,$06,$09              ; F817
door_dest_2_4
        FCB    $10,$03,$07              ; F81A          배치 2, 방 4
        FCB    $08,$01,$06              ; F81D
door_dest_2_5
        FCB    $05,$01,$03              ; F820          배치 2, 방 5
        FCB    $03,$01,$02              ; F823
door_dest_2_6
        FCB    $00,$00,$00              ; F826          배치 2, 방 6
door_dest_3_0
        FCB    $10,$03,$07              ; F829          배치 3, 방 0
        FCB    $08,$01,$06              ; F82C
door_dest_3_1
        FCB    $02,$05,$01              ; F82F          배치 3, 방 1
        FCB    $00,$00,$00              ; F832
        FCB    $01,$05,$00              ; F835
        FCB    $02,$04,$01              ; F838
        FCB    $00,$00,$00              ; F83B
        FCB    $02,$00,$01              ; F83E
        FCB    $00,$00,$00              ; F841
        FCB    $00,$00,$00              ; F844
        FCB    $02,$02,$01              ; F847
        FCB    $00,$00,$00              ; F84A
door_dest_3_2
        FCB    $13,$03,$09              ; F84D          배치 3, 방 2
        FCB    $0B,$01,$08              ; F850
door_dest_3_3
        FCB    $00,$00,$00              ; F853          배치 3, 방 3
        FCB    $01,$04,$00              ; F856
        FCB    $00,$00,$00              ; F859
        FCB    $01,$00,$00              ; F85C
        FCB    $00,$00,$00              ; F85F
        FCB    $00,$00,$00              ; F862
        FCB    $01,$02,$00              ; F865
        FCB    $00,$00,$00              ; F868
        FCB    $00,$00,$00              ; F86B
        FCB    $13,$06,$09              ; F86E
door_dest_3_4
        FCB    $0E,$03,$05              ; F871          배치 3, 방 4
        FCB    $06,$01,$04              ; F874
door_dest_3_5
        FCB    $05,$01,$03              ; F877          배치 3, 방 5
        FCB    $03,$01,$02              ; F87A
door_dest_3_6
        FCB    $00,$00,$00              ; F87D          배치 3, 방 6

* ---- player_hit_tbl: 방 0-6의 주인공 충돌 검사 루틴 (check_player_hit)
player_hit_tbl
        FDB    hit_room0                ; F880
        FDB    hit_room1                ; F882
        FDB    hit_room2                ; F884
        FDB    hit_room3                ; F886
        FDB    hit_room4                ; F888
        FDB    hit_room5                ; F88A
        FDB    hit_room6                ; F88C

* ---- enemy_hit_tbl: 방 0-6의 적 명중 검사 루틴 (check_enemy_hit)
enemy_hit_tbl
        FDB    enemy_hit_none           ; F88E
        FDB    enemy_hit_none           ; F890
        FDB    enemy_hit_none           ; F892
        FDB    enemy_hit_none           ; F894
        FDB    enemy_hit_scan           ; F896
        FDB    enemy_hit_scan           ; F898
        FDB    enemy_hit_scan           ; F89A

* ---- test_page_tbl: 테스트 화면 0-3 (test_mode)
test_page_tbl
        FDB    test_io                  ; F89C
        FDB    test_counter1            ; F89E
        FDB    test_counter2            ; F8A0
        FDB    test_dips                ; F8A2

* ---- test_io_tbl: 입력 검사 화면의 단계 0-2
test_io_tbl
        FDB    test_io_draw             ; F8A4
        FDB    test_io_show             ; F8A6
        FDB    test_next_page           ; F8A8

* ---- test_cnt1_tbl: 코인 카운터 1 화면의 단계 0-3
test_cnt1_tbl
        FDB    test_cnt1_draw           ; F8AA
        FDB    test_cnt1_pulse          ; F8AC
        FDB    test_cnt_wait            ; F8AE
        FDB    test_cnt_next            ; F8B0

* ---- test_cnt2_tbl: 코인 카운터 2 화면의 단계 0-3
test_cnt2_tbl
        FDB    test_cnt2_draw           ; F8B2
        FDB    test_cnt2_pulse          ; F8B4
        FDB    test_cnt_wait            ; F8B6
        FDB    test_cnt_next            ; F8B8

* ---- test_dips_tbl: DIP 스위치 화면의 단계 0-2
test_dips_tbl
        FDB    test_dips_draw           ; F8BA
        FDB    test_dips_show           ; F8BC
        FDB    test_first_page          ; F8BE

* ---- test_bonus_tbl: 보너스 설정 0-3의 표시값, 항목 7바이트
* +0 = 둘째 보너스가 있으면 1, +1..+3 = 첫 보너스 점수 숫자, +4..+6 = 그 뒤 되풀이되는 점수 숫자. 화면에서는 뒤에 "00"이 붙는다.
test_bonus_tbl
        FCB    $01,$02,$00,$00,$05,$00,$00 ; F8C0          20000점, 그 뒤 50000점마다
        FCB    $01,$03,$00,$00,$06,$00,$00 ; F8C7          30000점, 그 뒤 60000점마다
        FCB    $00,$03,$00,$00,$00,$00,$00 ; F8CE          30000점 한 번만
        FCB    $00,$04,$00,$00,$00,$00,$00 ; F8D5          40000점 한 번만

* ---- 테스트 화면 메시지: 화면 위치 2바이트 + 글자, "/" = 새 위치, "?" = 끝 (print_at). 문구 사이의 $00은 읽히지 않는다
msg_test_cnt1
        FDB    $3D1F                    ; F8DC          화면 위치
        FCC    "IO@TEST/"               ; F8DE          글자: 'IO TEST'
        FDB    $3D21                    ; F8E6          화면 위치
        FCC    "@@@@@@@@@@@@@/"         ; F8E8          글자: '             '
        FDB    $3D50                    ; F8F6          화면 위치
        FCC    "COIN@COUNTER1?"         ; F8F8          글자: 'COIN COUNTER1'
        FCB    $00                      ; F906
msg_test_cnt2
        FDB    $3D1F                    ; F907          화면 위치
        FCC    "IO@TEST/"               ; F909          글자: 'IO TEST'
        FDB    $3D21                    ; F911          화면 위치
        FCC    "@@@@@@@@@@@@@/"         ; F913          글자: '             '
        FDB    $3D50                    ; F921          화면 위치
        FCC    "COIN@COUNTER2?"         ; F923          글자: 'COIN COUNTER2'
        FCB    $00                      ; F931
msg_test_io
        FDB    $3D1F                    ; F932          화면 위치
        FCC    "IO@TEST/"               ; F934          글자: 'IO TEST'
        FDB    $3C9A                    ; F93C          화면 위치
        FCC    "1P@LEFT/"               ; F93E          글자: '1P LEFT'
        FDB    $3C98                    ; F946          화면 위치
        FCC    "1P@RIGHT/"              ; F948          글자: '1P RIGHT'
        FDB    $3C96                    ; F951          화면 위치
        FCC    "1P@UP/"                 ; F953          글자: '1P UP'
        FDB    $3C94                    ; F959          화면 위치
        FCC    "1P@DOWN/"               ; F95B          글자: '1P DOWN'
        FDB    $3C92                    ; F963          화면 위치
        FCC    "1P@DOOR/"               ; F965          글자: '1P DOOR'
        FDB    $3C90                    ; F96D          화면 위치
        FCC    "1P@HEAD/"               ; F96F          글자: '1P HEAD'
        FDB    $3E3A                    ; F977          화면 위치
        FCC    "2P@LEFT/"               ; F979          글자: '2P LEFT'
        FDB    $3E38                    ; F981          화면 위치
        FCC    "2P@RIGHT/"              ; F983          글자: '2P RIGHT'
        FDB    $3E36                    ; F98C          화면 위치
        FCC    "2P@UP/"                 ; F98E          글자: '2P UP'
        FDB    $3E34                    ; F994          화면 위치
        FCC    "2P@DOWN/"               ; F996          글자: '2P DOWN'
        FDB    $3E32                    ; F99E          화면 위치
        FCC    "2P@DOOR/"               ; F9A0          글자: '2P DOOR'
        FDB    $3E30                    ; F9A8          화면 위치
        FCC    "2P@HEAD/"               ; F9AA          글자: '2P HEAD'
        FDB    $3D4B                    ; F9B2          화면 위치
        FCC    "COIN1/"                 ; F9B4          글자: 'COIN1'
        FDB    $3D49                    ; F9BA          화면 위치
        FCC    "COIN2/"                 ; F9BC          글자: 'COIN2'
        FDB    $3D47                    ; F9C2          화면 위치
        FCC    "SERVICE/"               ; F9C4          글자: 'SERVICE'
        FDB    $3D45                    ; F9CC          화면 위치
        FCC    "1P@START/"              ; F9CE          글자: '1P START'
        FDB    $3D21                    ; F9D7          화면 위치
        FCC    "@@@@@@@@@@@@@/"         ; F9D9          글자: '             '
        FDB    $3D43                    ; F9E7          화면 위치
        FCC    "2P@START?"              ; F9E9          글자: '2P START'
        FCB    $00                      ; F9F2
msg_test_dips
        FDB    $3D3C                    ; F9F3          화면 위치
        FCC    "DIPSW@@@SELECT/"        ; F9F5          글자: 'DIPSW   SELECT'
        FDB    $3C94                    ; FA04          화면 위치
        FCC    "BONUS@@POINT/"          ; FA06          글자: 'BONUS  POINT'
        FDB    $3D31                    ; FA13          화면 위치
        FCC    "FIRST/"                 ; FA15          글자: 'FIRST'
        FDB    $3EB1                    ; FA1B          화면 위치
        FCC    "00@POINTS/"             ; FA1D          글자: '00 POINTS'
        FDB    $3C8B                    ; FA27          화면 위치
        FCC    "DEMO@@SOUND/"           ; FA29          글자: 'DEMO  SOUND'
        FDB    $3CC3                    ; FA35          화면 위치
        FCC    "LEVEL/"                 ; FA37          글자: 'LEVEL'
        FDB    $3C89                    ; FA3D          화면 위치
        FCC    "PLAYER/"                ; FA3F          글자: 'PLAYER'
        FDB    $3D21                    ; FA46          화면 위치
        FCC    "@@@@@@@@@@@@@?"         ; FA48          글자: '             '
        FCB    $00                      ; FA56
msg_table
        FDB    $3CC7                    ; FA57          화면 위치
        FCC    "TABLE@@@?"              ; FA59          글자: 'TABLE   '
msg_upright
        FDB    $3CC7                    ; FA62          화면 위치
        FCC    "UP@RIGHT?"              ; FA64          글자: 'UP RIGHT'

* ---- msg_free_play: 둘째 줄은 코인 2 요금을 지우는 빈칸이다
msg_free_play
        FDB    $3C99                    ; FA6D          화면 위치
        FCC    "FREE@@PLAY@@@@@@@@@@@@@/" ; FA6F          글자: 'FREE  PLAY             '
        FDB    $3C97                    ; FA87          화면 위치
        FCC    "@@@@@@@@@@@@@@@@@@@@@@@?" ; FA89          글자: '                       '
msg_coin2_none
        FDB    $3C97                    ; FAA1          화면 위치
        FCC    "COIN2@@INVALIDITY@@@@@@?" ; FAA3          글자: 'COIN2  INVALIDITY      '
msg_coin1_rate
        FDB    $3C99                    ; FABB          화면 위치
        FCC    "COIN1@@/"               ; FABD          글자: 'COIN1  '
        FDB    $3D99                    ; FAC5          화면 위치
        FCC    "@@COIN@@/"              ; FAC7          글자: '  COIN  '
        FDB    $3EB9                    ; FAD0          화면 위치
        FCC    "@@PLAY?"                ; FAD2          글자: '  PLAY'
msg_coin2_rate
        FDB    $3C97                    ; FAD9          화면 위치
        FCC    "COIN2@@/"               ; FADB          글자: 'COIN2  '
        FDB    $3D97                    ; FAE3          화면 위치
        FCC    "@@COIN@@/"              ; FAE5          글자: '  COIN  '
        FDB    $3EB7                    ; FAEE          화면 위치
        FCC    "@@PLAY?"                ; FAF0          글자: '  PLAY'
msg_on  FDB    $3E4B                    ; FAF7          화면 위치
        FCC    "ON@?"                   ; FAF9          글자: 'ON '
msg_off FDB    $3E4B                    ; FAFD          화면 위치
        FCC    "OFF?"                   ; FAFF          글자: 'OFF'
msg_bonus_every
        FDB    $3D2D                    ; FB03          화면 위치
        FCC    "EVERY/"                 ; FB05          글자: 'EVERY'
        FDB    $3EAD                    ; FB0B          화면 위치
        FCC    "00@POINTS?"             ; FB0D          글자: '00 POINTS'

* ---- msg_only_unused: "ONLY". 참조하는 곳이 없다 (보너스가 한 번뿐일 때 쓰려던 문구로 보임)
msg_only_unused
        FDB    $3F0D                    ; FB17          화면 위치
        FCC    "ONLY?"                  ; FB19          글자: 'ONLY'

* ---- msg_level: 난이도 이름 네 개, 15바이트 간격 (show_dsw2가 번호 x 15로 찾는다)
msg_level
        FDB    $3DA3                    ; FB1E          화면 위치
        FCC    "1@EASY@@@@@@?"          ; FB20          글자: '1 EASY      '
        FDB    $3DA3                    ; FB2D          화면 위치
        FCC    "2@@@@@@@@@@@?"          ; FB2F          글자: '2           '
        FDB    $3DA3                    ; FB3C          화면 위치
        FCC    "3@@@@@@@@@@@?"          ; FB3E          글자: '3           '
        FDB    $3DA3                    ; FB4B          화면 위치
        FCC    "4@DIFFICULTY?"          ; FB4D          글자: '4 DIFFICULTY'

* ---- tiles_ram_check: "RAM CHECK"의 타일 번호, 0으로 끝남 (stack_ram_bad)
tiles_ram_check
        FCB    $22,$11,$1D,$10,$13,$18,$15,$13,$1B,$00 ; FB5A

* ---- tiles_ram1_bad: "RAM1 BAD"의 타일 번호, 0으로 끝남 (stack_ram_bad)
tiles_ram1_bad
        FCB    $22,$11,$1D,$01,$10,$12,$11,$14,$00 ; FB64

* ---- rom_sums: 8KB 구간별 바이트 합 16비트, $6000부터 다섯 구간 (selftest_rom)
* 덤프에서 따로 계산한 합과 다섯 값이 모두 같다(독립 검증).
rom_sums
        FDB    $404B,$C80A,$BAA9,$60AA,$2DAF  ; 고친 ROM의 합

* ---- rom_sum_pad: 참조하는 곳이 없는 2바이트. ? 마지막 구간의 합이 표 자신을 포함해도 맞도록 넣은 보정값일 수 있다
rom_sum_pad
        FCB    $2C,$80                  ; FB77
* 물건이 2개 이상 남은 자리도 한 자리로 센다. 1개면 부른 곳으로 돌아가지 않고 그리기로 간다
item_slot_skip
        CMPA   #$01                     ; FIX items
        BEQ    item_slot_one            ; FIX items
        DEC    <tmp_51                  ; FIX items
        RTS                             ; FIX items
item_slot_one
        LEAS   <<2,S                    ; FIX items
        LDA    <stage                   ; FIX items
        CMPA   #$05                     ; FIX items
        LBEQ   loc_8B9E                 ; FIX items
        JMP    loc_8B89                 ; FIX items
* 쓰고 있지 않은 객체(+0 = 0)는 조준 후보에 넣지 않는다
aim_add_check
        TST    <-$28,Y                  ; FIX aim
        BEQ    aim_add_none             ; FIX aim
        CLRA                            ; FIX aim
        LDB    <<4,U                    ; FIX aim
        JMP    aim_add_go               ; FIX aim
aim_add_none
        RTS                             ; FIX aim
* 멈춰 있었으면(방향 0) 마지막 가로 방향으로 다시 걷는다
patrol_start_dir
        LDA    <<8,X                    ; FIX patrol
        BNE    patrol_start_ok          ; FIX patrol
        LDA    <<7,X                    ; FIX patrol
        STA    <<8,X                    ; FIX patrol
patrol_start_ok
        LSRA                            ; FIX patrol
        LSLA                            ; FIX patrol
        RTS                             ; FIX patrol
* 자가 진단의 합을 맞추는 값
        FILL   $00,227
        FCB    $21
        FILL   $FF,$FFF0-*

* ---- 6809 벡터: 예약, SWI3, SWI2, FIRQ, IRQ, SWI, NMI, RESET. IRQ만 irq_handler이고 나머지는 모두 reset이다
vectors FDB    reset                    ; FFF0          예약
        FDB    reset                    ; FFF2          SWI3
        FDB    reset                    ; FFF4          SWI2
        FDB    reset                    ; FFF6          FIRQ
        FDB    irq_handler              ; FFF8          IRQ (수직 귀선)
        FDB    reset                    ; FFFA          SWI
        FDB    reset                    ; FFFC          NMI
        FDB    reset                    ; FFFE          RESET
