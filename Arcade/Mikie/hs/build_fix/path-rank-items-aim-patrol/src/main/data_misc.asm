* data_misc.asm - $F26E 부터

* ---- door_tile_ptr: 문 그림의 타일 묶음 18개. draw_door가 door_gfx_idx(문 번호별 표)의 첫 바이트로 고른다
door_tile_ptr
        FDB    door_tiles               ; F26E
        FDB    door_tiles_1             ; F270
        FDB    door_tiles_2             ; F272
        FDB    door_tiles_3             ; F274
        FDB    door_tiles_4             ; F276
        FDB    door_tiles_5             ; F278
        FDB    door_tiles_6             ; F27A
        FDB    door_tiles_7             ; F27C
        FDB    door_tiles_8             ; F27E
        FDB    door_tiles_9             ; F280
        FDB    door_tiles_10            ; F282
        FDB    door_tiles_11            ; F284
        FDB    door_tiles_12            ; F286
        FDB    door_tiles_13            ; F288
        FDB    door_tiles_14            ; F28A
        FDB    door_tiles_15            ; F28C
        FDB    door_tiles_16            ; F28E
        FDB    door_tiles_17            ; F290

* ---- door_color_ptr: 문 그림의 색 묶음 7개. 표의 둘째 바이트로 고른다
door_color_ptr
        FDB    door_colors              ; F292
        FDB    door_colors_1            ; F294
        FDB    door_colors_2            ; F296
        FDB    door_colors_3            ; F298
        FDB    door_colors_4            ; F29A
        FDB    door_colors_5            ; F29C
        FDB    door_colors_6            ; F29E

* ---- door_tiles: 문 타일 묶음, 한 묶음은 20바이트(세로 5칸 x 4줄). 한 줄이 비디오 RAM의 연속한 5바이트다
door_tiles
        FCB    $6A,$44,$34,$14,$14      ; F2A0          묶음 0
        FCB    $6A,$EE,$71,$E4,$D4      ; F2A5
        FCB    $6A,$48,$DC,$DB,$E1      ; F2AA
        FCB    $6A,$E6,$E5,$F1,$EF      ; F2AF
door_tiles_1
        FCB    $6A,$51,$13,$AB,$A2      ; F2B4          묶음 1
        FCB    $6A,$EE,$71,$E4,$A6      ; F2B9
        FCB    $6A,$46,$1C,$9E,$C6      ; F2BE
        FCB    $6A,$44,$34,$14,$14      ; F2C3
door_tiles_2
        FCB    $92,$91,$88,$87,$86      ; F2C8          묶음 2
        FCB    $EE,$9B,$9A,$96,$95      ; F2CD
        FCB    $EE,$6A,$6A,$9D,$9C      ; F2D2
        FCB    $F4,$D5,$D1,$D0,$C7      ; F2D7
door_tiles_3
        FCB    $B5,$B4,$B0,$AC,$82      ; F2DC          묶음 3
        FCB    $C2,$C1,$BB,$C0,$B6      ; F2E1
        FCB    $EE,$6A,$6A,$9D,$C3      ; F2E6
        FCB    $EE,$6A,$6A,$9D,$9C      ; F2EB
door_tiles_4
        FCB    $AF,$91,$88,$78,$78      ; F2F0          묶음 4
        FCB    $EE,$37,$36,$36,$36      ; F2F5
        FCB    $EE,$FF,$FF,$FF,$FF      ; F2FA
        FCB    $F4,$47,$45,$38,$38      ; F2FF
door_tiles_5
        FCB    $F8,$1D,$1E,$1B,$A1      ; F304          묶음 5
        FCB    $F8,$1D,$DE,$DE,$B2      ; F309
        FCB    $F8,$1D,$CD,$CD,$B3      ; F30E
        FCB    $F8,$1D,$1E,$1B,$A1      ; F313
door_tiles_6
        FCB    $6A,$44,$34,$14,$14      ; F318          묶음 6
        FCB    $6A,$45,$35,$25,$15      ; F31D
        FCB    $6A,$45,$36,$26,$16      ; F322
        FCB    $6A,$47,$27,$17,$17      ; F327
door_tiles_7
        FCB    $6A,$47,$37,$17,$17      ; F32C          묶음 7
        FCB    $6A,$45,$36,$26,$16      ; F331
        FCB    $6A,$45,$36,$25,$15      ; F336
        FCB    $6A,$44,$34,$14,$14      ; F33B
door_tiles_8
        FCB    $9F,$44,$34,$14,$14      ; F340          묶음 8
        FCB    $EE,$45,$36,$25,$15      ; F345
        FCB    $EE,$45,$36,$26,$16      ; F34A
        FCB    $F4,$47,$37,$17,$17      ; F34F
door_tiles_9
        FCB    $1D,$1E,$1B,$A1,$A1      ; F354          묶음 9
        FCB    $F4,$47,$CE,$17,$17      ; F359
        FCB    $EE,$45,$36,$26,$16      ; F35E
        FCB    $EE,$45,$CC,$25,$15      ; F363
door_tiles_10
        FCB    $AF,$44,$34,$14,$14      ; F368          묶음 10
        FCB    $EE,$45,$36,$36,$36      ; F36D
        FCB    $EE,$45,$36,$36,$36      ; F372
        FCB    $F4,$47,$37,$17,$17      ; F377
door_tiles_11
        FCB    $F8,$EB,$EB,$A7,$A3      ; F37C          묶음 11
        FCB    $F8,$1D,$1E,$1B,$A1      ; F381
        FCB    $F8,$1D,$CD,$CD,$B3      ; F386
        FCB    $F8,$1D,$DE,$DE,$B2      ; F38B
door_tiles_12
        FCB    $F8,$1D,$1E,$1B,$A1      ; F390          묶음 12
        FCB    $F8,$1D,$B2,$B1,$B1      ; F395
        FCB    $F8,$1D,$B3,$93,$93      ; F39A
        FCB    $F8,$1D,$1E,$1B,$A1      ; F39F
door_tiles_13
        FCB    $F8,$EB,$EB,$A7,$A3      ; F3A4          묶음 13
        FCB    $F8,$1D,$1E,$1B,$A1      ; F3A9
        FCB    $F8,$1D,$B3,$93,$93      ; F3AE
        FCB    $F8,$1D,$B2,$B1,$B1      ; F3B3
door_tiles_14
        FCB    $92,$91,$88,$78,$78      ; F3B8          묶음 14
        FCB    $EE,$37,$36,$36,$36      ; F3BD
        FCB    $EE,$FF,$FF,$FF,$FF      ; F3C2
        FCB    $F4,$47,$45,$38,$38      ; F3C7
door_tiles_15
        FCB    $B5,$B4,$B0,$77,$77      ; F3CC          묶음 15
        FCB    $C2,$76,$58,$48,$48      ; F3D1
        FCB    $EE,$FF,$FF,$FF,$FF      ; F3D6
        FCB    $EE,$FF,$FF,$FF,$FF      ; F3DB
door_tiles_16
        FCB    $9F,$44,$34,$14,$14      ; F3E0          묶음 16
        FCB    $EE,$45,$36,$36,$36      ; F3E5
        FCB    $EE,$45,$36,$36,$36      ; F3EA
        FCB    $F4,$47,$37,$17,$17      ; F3EF
door_tiles_17
        FCB    $1D,$1E,$1B,$A1,$A1      ; F3F4          묶음 17
        FCB    $F4,$47,$CE,$17,$17      ; F3F9
        FCB    $EE,$45,$36,$36,$36      ; F3FE
        FCB    $EE,$45,$CC,$36,$36      ; F403

* ---- door_colors: 문 색 묶음(색 RAM 값), 배열은 door_tiles와 같다
door_colors
        FCB    $E0,$E0,$E0,$E0,$E0      ; F408          묶음 0
        FCB    $E0,$E0,$E0,$E0,$E0      ; F40D
        FCB    $E0,$E0,$E0,$E0,$E0      ; F412
        FCB    $E0,$E0,$E0,$E0,$E0      ; F417
door_colors_1
        FCB    $60,$60,$60,$60,$60      ; F41C          묶음 1
        FCB    $60,$60,$60,$60,$60      ; F421
        FCB    $60,$60,$60,$60,$60      ; F426
        FCB    $60,$60,$60,$60,$60      ; F42B
door_colors_2
        FCB    $F0,$E0,$E0,$E0,$E0      ; F430          묶음 2
        FCB    $E0,$E0,$E0,$E0,$E0      ; F435
        FCB    $E0,$E0,$E0,$E0,$E0      ; F43A
        FCB    $E0,$E0,$E0,$E0,$E0      ; F43F
door_colors_3
        FCB    $F0,$E0,$E0,$C0,$C0      ; F444          묶음 3
        FCB    $E0,$C0,$C0,$C0,$C0      ; F449
        FCB    $E0,$E0,$E0,$E0,$E0      ; F44E
        FCB    $E0,$C0,$C0,$C0,$C0      ; F453
door_colors_4
        FCB    $E0,$E0,$E0,$C0,$C0      ; F458          묶음 4
        FCB    $E0,$C0,$C0,$C0,$C0      ; F45D
        FCB    $E0,$E0,$E0,$E0,$E0      ; F462
        FCB    $E0,$C0,$C0,$C0,$C0      ; F467
door_colors_5
        FCB    $60,$60,$60,$C0,$C0      ; F46C          묶음 5
        FCB    $60,$C0,$C0,$C0,$C0      ; F471
        FCB    $60,$60,$60,$60,$60      ; F476
        FCB    $60,$60,$60,$60,$60      ; F47B
door_colors_6
        FCB    $60,$60,$60,$60,$60      ; F480          묶음 6
        FCB    $6B,$6B,$6B,$6B,$6B      ; F485
        FCB    $6B,$6B,$6B,$6B,$6B      ; F48A
        FCB    $6B,$6B,$6B,$6B,$6B      ; F48F

* ---- door_dest: 문을 나가면 가는 곳. 마친 바퀴 수의 하위 2비트로 네 배치 가운데 하나를 고른다
door_dest
        FDB    door_dest_maps           ; F494
        FDB    door_dest_map1           ; F496
        FDB    door_dest_map2           ; F498
        FDB    door_dest_map3           ; F49A

* ---- door_dest_maps: 배치마다 방 0-6의 행선지 목록 포인터 7개
door_dest_maps
        FDB    door_dest_lists          ; F49C          배치 0
        FDB    door_dest_0_1            ; F49E
        FDB    door_dest_0_2            ; F4A0
        FDB    door_dest_0_3            ; F4A2
        FDB    door_dest_0_4            ; F4A4
        FDB    door_dest_0_5            ; F4A6
        FDB    door_dest_0_6            ; F4A8
door_dest_map1
        FDB    door_dest_1_0            ; F4AA          배치 1
        FDB    door_dest_1_1            ; F4AC
        FDB    door_dest_1_2            ; F4AE
        FDB    door_dest_1_3            ; F4B0
        FDB    door_dest_1_4            ; F4B2
        FDB    door_dest_1_5            ; F4B4
        FDB    door_dest_1_6            ; F4B6
door_dest_map2
        FDB    door_dest_2_0            ; F4B8          배치 2
        FDB    door_dest_2_1            ; F4BA
        FDB    door_dest_2_2            ; F4BC
        FDB    door_dest_2_3            ; F4BE
        FDB    door_dest_2_4            ; F4C0
        FDB    door_dest_2_5            ; F4C2
        FDB    door_dest_2_6            ; F4C4
door_dest_map3
        FDB    door_dest_3_0            ; F4C6          배치 3
        FDB    door_dest_3_1            ; F4C8
        FDB    door_dest_3_2            ; F4CA
        FDB    door_dest_3_3            ; F4CC
        FDB    door_dest_3_4            ; F4CE
        FDB    door_dest_3_5            ; F4D0
        FDB    door_dest_3_6            ; F4D2

* ---- door_zone_ptr: 방 0-6의 문 영역 목록 포인터
door_zone_ptr
        FDB    door_zones               ; F4D4
        FDB    door_zones_1             ; F4D6
        FDB    door_zones_2             ; F4D8
        FDB    door_zones_3             ; F4DA
        FDB    door_zones_4             ; F4DC
        FDB    door_zones_5             ; F4DE
        FDB    door_zones_6             ; F4E0

* ---- door_zones: 문 영역, 항목 4바이트 = 문 번호(비트 7 = 목록의 마지막), 문턱 Y, X 최소, X 최대
* find_door가 위쪽 문부터 차례로 찾고, door_timer_step은 문 번호로 바로 읽는다.
door_zones
        FCB    $01,$AC,$38,$4C          ; F4E2          방 0
        FCB    $82,$AC,$B4,$C8          ; F4E6
door_zones_1
        FCB    $03,$A4,$23,$40          ; F4EA          방 1 (문 3-12)
        FCB    $04,$A4,$5C,$78          ; F4EE
        FCB    $05,$A4,$94,$B0          ; F4F2
        FCB    $06,$A4,$CC,$E7          ; F4F6
        FCB    $07,$5C,$5C,$78          ; F4FA
        FCB    $08,$5C,$94,$B0          ; F4FE
        FCB    $09,$5C,$CC,$E7          ; F502
        FCB    $0A,$12,$18,$38          ; F506
        FCB    $0B,$12,$94,$B0          ; F50A
        FCB    $8C,$12,$CC,$E7          ; F50E
door_zones_2
        FCB    $01,$AC,$38,$4C          ; F512          방 2
        FCB    $82,$AC,$B4,$C8          ; F516
door_zones_3
        FCB    $0D,$A4,$19,$34          ; F51A          방 3 (문 13-22)
        FCB    $0E,$A4,$51,$6C          ; F51E
        FCB    $0F,$A4,$89,$A4          ; F522
        FCB    $10,$5A,$19,$34          ; F526
        FCB    $11,$5A,$51,$6C          ; F52A
        FCB    $12,$5A,$C8,$E8          ; F52E
        FCB    $13,$12,$19,$34          ; F532
        FCB    $14,$12,$51,$6C          ; F536
        FCB    $15,$12,$89,$A4          ; F53A
        FCB    $96,$12,$C1,$DC          ; F53E
door_zones_4
        FCB    $01,$AC,$38,$4C          ; F542          방 4
        FCB    $82,$AC,$B4,$C8          ; F546
door_zones_5
        FCB    $01,$AC,$38,$4C          ; F54A          방 5
        FCB    $82,$AC,$B4,$C8          ; F54E
door_zones_6
        FCB    $80,$00,$00,$00          ; F552          방 6: 문 없음

* ---- door_dest_lists: 행선지 목록, 항목 3바이트 = 도착할 문 번호, 방 번호, 시작 위치 번호
* 문 영역 목록과 같은 순서다. 도착할 문 번호가 0이면 열리기만 하고 나갈 수 없는 문이다.
* 방 1과 3은 복도이고, 방 0, 4, 5가 붙는 문은 배치마다 바뀐다. 방 2는 늘 문 11과 19, 방 6은 늘 문 22 뒤에 있다.
door_dest_lists
        FCB    $05,$01,$03              ; F556          배치 0, 방 0
        FCB    $03,$01,$02              ; F559
door_dest_0_1
        FCB    $02,$00,$01              ; F55C          배치 0, 방 1
        FCB    $00,$00,$00              ; F55F
        FCB    $01,$00,$00              ; F562
        FCB    $02,$04,$01              ; F565
        FCB    $00,$00,$00              ; F568
        FCB    $02,$05,$01              ; F56B
        FCB    $00,$00,$00              ; F56E
        FCB    $00,$00,$00              ; F571
        FCB    $02,$02,$01              ; F574
        FCB    $00,$00,$00              ; F577
door_dest_0_2
        FCB    $13,$03,$09              ; F57A          배치 0, 방 2
        FCB    $0B,$01,$08              ; F57D
door_dest_0_3
        FCB    $00,$00,$00              ; F580          배치 0, 방 3
        FCB    $01,$04,$00              ; F583
        FCB    $00,$00,$00              ; F586
        FCB    $01,$05,$00              ; F589
        FCB    $00,$00,$00              ; F58C
        FCB    $00,$00,$00              ; F58F
        FCB    $01,$02,$00              ; F592
        FCB    $00,$00,$00              ; F595
        FCB    $00,$00,$00              ; F598
        FCB    $13,$06,$09              ; F59B
door_dest_0_4
        FCB    $0E,$03,$05              ; F59E          배치 0, 방 4
        FCB    $06,$01,$04              ; F5A1
door_dest_0_5
        FCB    $10,$03,$07              ; F5A4          배치 0, 방 5
        FCB    $08,$01,$06              ; F5A7
door_dest_0_6
        FCB    $00,$00,$00              ; F5AA          배치 0, 방 6
door_dest_1_0
        FCB    $0E,$03,$05              ; F5AD          배치 1, 방 0
        FCB    $06,$01,$04              ; F5B0
door_dest_1_1
        FCB    $02,$04,$01              ; F5B3          배치 1, 방 1
        FCB    $00,$00,$00              ; F5B6
        FCB    $01,$04,$00              ; F5B9
        FCB    $02,$00,$01              ; F5BC
        FCB    $00,$00,$00              ; F5BF
        FCB    $02,$05,$01              ; F5C2
        FCB    $00,$00,$00              ; F5C5
        FCB    $00,$00,$00              ; F5C8
        FCB    $02,$02,$01              ; F5CB
        FCB    $00,$00,$00              ; F5CE
door_dest_1_2
        FCB    $13,$03,$09              ; F5D1          배치 1, 방 2
        FCB    $0B,$01,$08              ; F5D4
door_dest_1_3
        FCB    $00,$00,$00              ; F5D7          배치 1, 방 3
        FCB    $01,$00,$00              ; F5DA
        FCB    $00,$00,$00              ; F5DD
        FCB    $01,$05,$00              ; F5E0
        FCB    $00,$00,$00              ; F5E3
        FCB    $00,$00,$00              ; F5E6
        FCB    $01,$02,$00              ; F5E9
        FCB    $00,$00,$00              ; F5EC
        FCB    $00,$00,$00              ; F5EF
        FCB    $13,$06,$09              ; F5F2
door_dest_1_4
        FCB    $05,$01,$03              ; F5F5          배치 1, 방 4
        FCB    $03,$01,$02              ; F5F8
door_dest_1_5
        FCB    $10,$03,$07              ; F5FB          배치 1, 방 5
        FCB    $08,$01,$06              ; F5FE
door_dest_1_6
        FCB    $00,$00,$00              ; F601          배치 1, 방 6
door_dest_2_0
        FCB    $0E,$03,$05              ; F604          배치 2, 방 0
        FCB    $06,$01,$04              ; F607
door_dest_2_1
        FCB    $02,$05,$01              ; F60A          배치 2, 방 1
        FCB    $00,$00,$00              ; F60D
        FCB    $01,$05,$00              ; F610
        FCB    $02,$00,$01              ; F613
        FCB    $00,$00,$00              ; F616
        FCB    $02,$04,$01              ; F619
        FCB    $00,$00,$00              ; F61C
        FCB    $00,$00,$00              ; F61F
        FCB    $02,$02,$01              ; F622
        FCB    $00,$00,$00              ; F625
door_dest_2_2
        FCB    $13,$03,$09              ; F628          배치 2, 방 2
        FCB    $0B,$01,$08              ; F62B
door_dest_2_3
        FCB    $00,$00,$00              ; F62E          배치 2, 방 3
        FCB    $01,$00,$00              ; F631
        FCB    $00,$00,$00              ; F634
        FCB    $01,$04,$00              ; F637
        FCB    $00,$00,$00              ; F63A
        FCB    $00,$00,$00              ; F63D
        FCB    $01,$02,$00              ; F640
        FCB    $00,$00,$00              ; F643
        FCB    $00,$00,$00              ; F646
        FCB    $13,$06,$09              ; F649
door_dest_2_4
        FCB    $10,$03,$07              ; F64C          배치 2, 방 4
        FCB    $08,$01,$06              ; F64F
door_dest_2_5
        FCB    $05,$01,$03              ; F652          배치 2, 방 5
        FCB    $03,$01,$02              ; F655
door_dest_2_6
        FCB    $00,$00,$00              ; F658          배치 2, 방 6
door_dest_3_0
        FCB    $10,$03,$07              ; F65B          배치 3, 방 0
        FCB    $08,$01,$06              ; F65E
door_dest_3_1
        FCB    $02,$05,$01              ; F661          배치 3, 방 1
        FCB    $00,$00,$00              ; F664
        FCB    $01,$05,$00              ; F667
        FCB    $02,$04,$01              ; F66A
        FCB    $00,$00,$00              ; F66D
        FCB    $02,$00,$01              ; F670
        FCB    $00,$00,$00              ; F673
        FCB    $00,$00,$00              ; F676
        FCB    $02,$02,$01              ; F679
        FCB    $00,$00,$00              ; F67C
door_dest_3_2
        FCB    $13,$03,$09              ; F67F          배치 3, 방 2
        FCB    $0B,$01,$08              ; F682
door_dest_3_3
        FCB    $00,$00,$00              ; F685          배치 3, 방 3
        FCB    $01,$04,$00              ; F688
        FCB    $00,$00,$00              ; F68B
        FCB    $01,$00,$00              ; F68E
        FCB    $00,$00,$00              ; F691
        FCB    $00,$00,$00              ; F694
        FCB    $01,$02,$00              ; F697
        FCB    $00,$00,$00              ; F69A
        FCB    $00,$00,$00              ; F69D
        FCB    $13,$06,$09              ; F6A0
door_dest_3_4
        FCB    $0E,$03,$05              ; F6A3          배치 3, 방 4
        FCB    $06,$01,$04              ; F6A6
door_dest_3_5
        FCB    $05,$01,$03              ; F6A9          배치 3, 방 5
        FCB    $03,$01,$02              ; F6AC
door_dest_3_6
        FCB    $00,$00,$00              ; F6AF          배치 3, 방 6

* ---- player_hit_tbl: 방 0-6의 주인공 충돌 검사 루틴 (check_player_hit)
player_hit_tbl
        FDB    hit_room0                ; F6B2
        FDB    hit_room1                ; F6B4
        FDB    hit_room2                ; F6B6
        FDB    hit_room3                ; F6B8
        FDB    hit_room4                ; F6BA
        FDB    hit_room5                ; F6BC
        FDB    hit_room6                ; F6BE

* ---- enemy_hit_tbl: 방 0-6의 적 명중 검사 루틴 (check_enemy_hit)
enemy_hit_tbl
        FDB    enemy_hit_none           ; F6C0
        FDB    enemy_hit_none           ; F6C2
        FDB    enemy_hit_none           ; F6C4
        FDB    enemy_hit_none           ; F6C6
        FDB    enemy_hit_scan           ; F6C8
        FDB    enemy_hit_scan           ; F6CA
        FDB    enemy_hit_scan           ; F6CC

* ---- test_page_tbl: 테스트 화면 0-3 (test_mode)
test_page_tbl
        FDB    test_io                  ; F6CE
        FDB    test_counter1            ; F6D0
        FDB    test_counter2            ; F6D2
        FDB    test_dips                ; F6D4

* ---- test_io_tbl: 입력 검사 화면의 단계 0-2
test_io_tbl
        FDB    test_io_draw             ; F6D6
        FDB    test_io_show             ; F6D8
        FDB    test_next_page           ; F6DA

* ---- test_cnt1_tbl: 코인 카운터 1 화면의 단계 0-3
test_cnt1_tbl
        FDB    test_cnt1_draw           ; F6DC
        FDB    test_cnt1_pulse          ; F6DE
        FDB    test_cnt_wait            ; F6E0
        FDB    test_cnt_next            ; F6E2

* ---- test_cnt2_tbl: 코인 카운터 2 화면의 단계 0-3
test_cnt2_tbl
        FDB    test_cnt2_draw           ; F6E4
        FDB    test_cnt2_pulse          ; F6E6
        FDB    test_cnt_wait            ; F6E8
        FDB    test_cnt_next            ; F6EA

* ---- test_dips_tbl: DIP 스위치 화면의 단계 0-2
test_dips_tbl
        FDB    test_dips_draw           ; F6EC
        FDB    test_dips_show           ; F6EE
        FDB    test_first_page          ; F6F0

* ---- test_bonus_tbl: 보너스 설정 0-3의 표시값, 항목 7바이트
* +0 = 둘째 보너스가 있으면 1, +1..+3 = 첫 보너스 점수 숫자, +4..+6 = 그 뒤 되풀이되는 점수 숫자. 화면에서는 뒤에 "00"이 붙는다.
test_bonus_tbl
        FCB    $01,$02,$00,$00,$05,$00,$00 ; F6F2          20000점, 그 뒤 50000점마다
        FCB    $01,$03,$00,$00,$06,$00,$00 ; F6F9          30000점, 그 뒤 60000점마다
        FCB    $00,$03,$00,$00,$00,$00,$00 ; F700          30000점 한 번만
        FCB    $00,$04,$00,$00,$00,$00,$00 ; F707          40000점 한 번만

* ---- 테스트 화면 메시지: 화면 위치 2바이트 + 글자, "/" = 새 위치, "?" = 끝 (print_at). 문구 사이의 $00은 읽히지 않는다
msg_test_cnt1
        FDB    $3D1F                    ; F70E          화면 위치
        FCC    "IO@TEST/"               ; F710          글자: 'IO TEST'
        FDB    $3D21                    ; F718          화면 위치
        FCC    "@@@@@@@@@@@@@/"         ; F71A          글자: '             '
        FDB    $3D50                    ; F728          화면 위치
        FCC    "COIN@COUNTER1?"         ; F72A          글자: 'COIN COUNTER1'
        FCB    $00                      ; F738
msg_test_cnt2
        FDB    $3D1F                    ; F739          화면 위치
        FCC    "IO@TEST/"               ; F73B          글자: 'IO TEST'
        FDB    $3D21                    ; F743          화면 위치
        FCC    "@@@@@@@@@@@@@/"         ; F745          글자: '             '
        FDB    $3D50                    ; F753          화면 위치
        FCC    "COIN@COUNTER2?"         ; F755          글자: 'COIN COUNTER2'
        FCB    $00                      ; F763
msg_test_io
        FDB    $3D1F                    ; F764          화면 위치
        FCC    "IO@TEST/"               ; F766          글자: 'IO TEST'
        FDB    $3C9A                    ; F76E          화면 위치
        FCC    "1P@LEFT/"               ; F770          글자: '1P LEFT'
        FDB    $3C98                    ; F778          화면 위치
        FCC    "1P@RIGHT/"              ; F77A          글자: '1P RIGHT'
        FDB    $3C96                    ; F783          화면 위치
        FCC    "1P@UP/"                 ; F785          글자: '1P UP'
        FDB    $3C94                    ; F78B          화면 위치
        FCC    "1P@DOWN/"               ; F78D          글자: '1P DOWN'
        FDB    $3C92                    ; F795          화면 위치
        FCC    "1P@DOOR/"               ; F797          글자: '1P DOOR'
        FDB    $3C90                    ; F79F          화면 위치
        FCC    "1P@FRIGHT/"             ; F7A1          글자: '1P FRIGHT'
        FDB    $3E3A                    ; F7AB          화면 위치
        FCC    "2P@LEFT/"               ; F7AD          글자: '2P LEFT'
        FDB    $3E38                    ; F7B5          화면 위치
        FCC    "2P@RIGHT/"              ; F7B7          글자: '2P RIGHT'
        FDB    $3E36                    ; F7C0          화면 위치
        FCC    "2P@UP/"                 ; F7C2          글자: '2P UP'
        FDB    $3E34                    ; F7C8          화면 위치
        FCC    "2P@DOWN/"               ; F7CA          글자: '2P DOWN'
        FDB    $3E32                    ; F7D2          화면 위치
        FCC    "2P@DOOR/"               ; F7D4          글자: '2P DOOR'
        FDB    $3E30                    ; F7DC          화면 위치
        FCC    "2P@FRIGHT/"             ; F7DE          글자: '2P FRIGHT'
        FDB    $3D4B                    ; F7E8          화면 위치
        FCC    "COIN1/"                 ; F7EA          글자: 'COIN1'
        FDB    $3D49                    ; F7F0          화면 위치
        FCC    "COIN2/"                 ; F7F2          글자: 'COIN2'
        FDB    $3D47                    ; F7F8          화면 위치
        FCC    "SERVICE/"               ; F7FA          글자: 'SERVICE'
        FDB    $3D45                    ; F802          화면 위치
        FCC    "1P@START/"              ; F804          글자: '1P START'
        FDB    $3D21                    ; F80D          화면 위치
        FCC    "@@@@@@@@@@@@@/"         ; F80F          글자: '             '
        FDB    $3D43                    ; F81D          화면 위치
        FCC    "2P@START?"              ; F81F          글자: '2P START'
        FCB    $00                      ; F828
msg_test_dips
        FDB    $3D3C                    ; F829          화면 위치
        FCC    "DIPSW@@@SELECT/"        ; F82B          글자: 'DIPSW   SELECT'
        FDB    $3C94                    ; F83A          화면 위치
        FCC    "BONUS@@POINT/"          ; F83C          글자: 'BONUS  POINT'
        FDB    $3D31                    ; F849          화면 위치
        FCC    "FIRST/"                 ; F84B          글자: 'FIRST'
        FDB    $3EB1                    ; F851          화면 위치
        FCC    "00@POINTS/"             ; F853          글자: '00 POINTS'
        FDB    $3C8B                    ; F85D          화면 위치
        FCC    "DEMO@@SOUND/"           ; F85F          글자: 'DEMO  SOUND'
        FDB    $3CC3                    ; F86B          화면 위치
        FCC    "LEVEL/"                 ; F86D          글자: 'LEVEL'
        FDB    $3C89                    ; F873          화면 위치
        FCC    "PLAYER/"                ; F875          글자: 'PLAYER'
        FDB    $3D21                    ; F87C          화면 위치
        FCC    "@@@@@@@@@@@@@?"         ; F87E          글자: '             '
        FCB    $00                      ; F88C
msg_table
        FDB    $3CC7                    ; F88D          화면 위치
        FCC    "TABLE@@@?"              ; F88F          글자: 'TABLE   '
msg_upright
        FDB    $3CC7                    ; F898          화면 위치
        FCC    "UP@RIGHT?"              ; F89A          글자: 'UP RIGHT'

* ---- msg_free_play: 둘째 줄은 코인 2 요금을 지우는 빈칸이다
msg_free_play
        FDB    $3C99                    ; F8A3          화면 위치
        FCC    "FREE@@PLAY@@@@@@@@@@@@@/" ; F8A5          글자: 'FREE  PLAY             '
        FDB    $3C97                    ; F8BD          화면 위치
        FCC    "@@@@@@@@@@@@@@@@@@@@@@@?" ; F8BF          글자: '                       '
msg_coin2_none
        FDB    $3C97                    ; F8D7          화면 위치
        FCC    "COIN2@@INVALIDITY@@@@@@?" ; F8D9          글자: 'COIN2  INVALIDITY      '
msg_coin1_rate
        FDB    $3C99                    ; F8F1          화면 위치
        FCC    "COIN1@@/"               ; F8F3          글자: 'COIN1  '
        FDB    $3D99                    ; F8FB          화면 위치
        FCC    "@@COIN@@/"              ; F8FD          글자: '  COIN  '
        FDB    $3EB9                    ; F906          화면 위치
        FCC    "@@PLAY?"                ; F908          글자: '  PLAY'
msg_coin2_rate
        FDB    $3C97                    ; F90F          화면 위치
        FCC    "COIN2@@/"               ; F911          글자: 'COIN2  '
        FDB    $3D97                    ; F919          화면 위치
        FCC    "@@COIN@@/"              ; F91B          글자: '  COIN  '
        FDB    $3EB7                    ; F924          화면 위치
        FCC    "@@PLAY?"                ; F926          글자: '  PLAY'
msg_on  FDB    $3E4B                    ; F92D          화면 위치
        FCC    "ON@?"                   ; F92F          글자: 'ON '
msg_off FDB    $3E4B                    ; F933          화면 위치
        FCC    "OFF?"                   ; F935          글자: 'OFF'
msg_bonus_every
        FDB    $3D2D                    ; F939          화면 위치
        FCC    "EVERY/"                 ; F93B          글자: 'EVERY'
        FDB    $3EAD                    ; F941          화면 위치
        FCC    "00@POINTS?"             ; F943          글자: '00 POINTS'

* ---- msg_only_unused: "ONLY". 참조하는 곳이 없다 (보너스가 한 번뿐일 때 쓰려던 문구로 보임)
msg_only_unused
        FDB    $3F0D                    ; F94D          화면 위치
        FCC    "ONLY?"                  ; F94F          글자: 'ONLY'

* ---- msg_level: 난이도 이름 네 개, 15바이트 간격 (show_dsw2가 번호 x 15로 찾는다)
msg_level
        FDB    $3DA3                    ; F954          화면 위치
        FCC    "1@EASY@@@@@@?"          ; F956          글자: '1 EASY      '
        FDB    $3DA3                    ; F963          화면 위치
        FCC    "2@@@@@@@@@@@?"          ; F965          글자: '2           '
        FDB    $3DA3                    ; F972          화면 위치
        FCC    "3@@@@@@@@@@@?"          ; F974          글자: '3           '
        FDB    $3DA3                    ; F981          화면 위치
        FCC    "4@DIFFICULTY?"          ; F983          글자: '4 DIFFICULTY'

* ---- tiles_ram_check: "RAM CHECK"의 타일 번호, 0으로 끝남 (stack_ram_bad)
tiles_ram_check
        FCB    $22,$11,$1D,$10,$13,$18,$15,$13,$1B,$00 ; F990

* ---- tiles_ram1_bad: "RAM1 BAD"의 타일 번호, 0으로 끝남 (stack_ram_bad)
tiles_ram1_bad
        FCB    $22,$11,$1D,$01,$10,$12,$11,$14,$00 ; F99A

* ---- rom_sums: 8KB 구간별 바이트 합 16비트, $6000부터 다섯 구간 (selftest_rom)
* 덤프에서 따로 계산한 합과 다섯 값이 모두 같다(독립 검증).
rom_sums
        FDB    $307B,$CDEF,$BD9D,$7187,$19DD  ; 고친 ROM의 합

* ---- rom_sum_pad: 참조하는 곳이 없는 2바이트. ? 마지막 구간의 합이 표 자신을 포함해도 맞도록 넣은 보정값일 수 있다
rom_sum_pad
        FCB    $6E,$80                  ; F9AD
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
        LBEQ   loc_8B95                 ; FIX items
        JMP    loc_8B80                 ; FIX items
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
        FILL   $00,229
        FCB    $43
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
