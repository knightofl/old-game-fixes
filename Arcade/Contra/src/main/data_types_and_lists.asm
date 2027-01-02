* data_types_and_lists - 시작 주소 $FA6D
* 적 종류의 기본값과 스테이지별 등장 목록.

* 적 처리기. 인덱스: 적 유형 00-42 (-$0F). 매 프레임 X = 기록, B = 상태 * 2로 호출
enemy_handler_table
        FDB    flyer_main               ; FA6D  유형 00
        FDB    enemy_01_weapon_box      ; FA6F  유형 01
        FDB    enemy_01_weapon_box      ; FA71  유형 02
        FDB    enemy_01_weapon_box      ; FA73  유형 03
        FDB    enemy_01_weapon_box      ; FA75  유형 04
        FDB    enemy_01_weapon_box      ; FA77  유형 05
        FDB    enemy_01_weapon_box      ; FA79  유형 06
        FDB    item_main                ; FA7B  유형 07
        FDB    blast_main               ; FA7D  유형 08
        FDB    blast_main               ; FA7F  유형 09
        FDB    blast_main               ; FA81  유형 0A
        FDB    blast_b_main             ; FA83  유형 0B
        FDB    core0c_main              ; FA85  유형 0C
        FDB    gun_d_main               ; FA87  유형 0D
        FDB    gun_e_main               ; FA89  유형 0E
        FDB    enemy_0f_map_marker      ; FA8B  유형 0F
        FDB    target_10_main           ; FA8D  유형 10
        FDB    target_11_main           ; FA8F  유형 11
        FDB    after_blast_main         ; FA91  유형 12
        FDB    gun_13_main              ; FA93  유형 13
        FDB    gun_14_main              ; FA95  유형 14
        FDB    boss_15_main             ; FA97  유형 15
        FDB    loop16_main              ; FA99  유형 16
        FDB    mover17_main             ; FA9B  유형 17
        FDB    core18_main              ; FA9D  유형 18
        FDB    platform_main            ; FA9F  유형 19
        FDB    dropper_1a_main          ; FAA1  유형 1A
        FDB    sway_1b_main             ; FAA3  유형 1B
        FDB    gun_1c_main              ; FAA5  유형 1C
        FDB    gun_1d_main              ; FAA7  유형 1D
        FDB    target_1e_main           ; FAA9  유형 1E
        FDB    bouncer_1f_main          ; FAAB  유형 1F
        FDB    car_main                 ; FAAD  유형 20
        FDB    blast_21_main            ; FAAF  유형 21
        FDB    lift_right_main          ; FAB1  유형 22
        FDB    lift_left_main           ; FAB3  유형 23
        FDB    item24_main              ; FAB5  유형 24
        FDB    target_25_main           ; FAB7  유형 25
        FDB    thrown_26_main           ; FAB9  유형 26
        FDB    burst_27_main            ; FABB  유형 27
        FDB    burst_28_main            ; FABD  유형 28
        FDB    enemy_29_timer_digit     ; FABF  유형 29
        FDB    loop2a_main              ; FAC1  유형 2A
        FDB    loop2b_main              ; FAC3  유형 2B
        FDB    boss_blast_main          ; FAC5  유형 2C
        FDB    boss_2d_main             ; FAC7  유형 2D
        FDB    homing_2e_main           ; FAC9  유형 2E
        FDB    hatch_2f_main            ; FACB  유형 2F
        FDB    emitter_main             ; FACD  유형 30
        FDB    emitter_main             ; FACF  유형 31
        FDB    emitter_main             ; FAD1  유형 32
        FDB    emitter_main             ; FAD3  유형 33
        FDB    boss_34_main             ; FAD5  유형 34
        FDB    flyer_35_main            ; FAD7  유형 35
        FDB    egg_36_main              ; FAD9  유형 36
        FDB    egg_37_main              ; FADB  유형 37
        FDB    creature_38_main         ; FADD  유형 38
        FDB    creature_39_main         ; FADF  유형 39
        FDB    boss_3a_main             ; FAE1  유형 3A
        FDB    blast_3b_main            ; FAE3  유형 3B
        FDB    blast_3b_main            ; FAE5  유형 3C
        FDB    press_3d_main            ; FAE7  유형 3D
        FDB    press_3e_main            ; FAE9  유형 3E
        FDB    press_3f_main            ; FAEB  유형 3F
        FDB    homing_40_main           ; FAED  유형 40
        FDB    switch_41_main           ; FAEF  유형 41
        FDB    switch_42_main           ; FAF1  유형 42

* 배치 0-6: 자리 수(layout_slots)와 부분들의 위치(layout_offset_ptrs). 인덱스: 적 유형 00-42
enemy_layouts
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$02,$02,$02,$02,$02,$04,$04,$00 ; FAF3  유형 00-0F
        FCB    $00,$00,$00,$04,$00,$00,$00,$00,$00,$01,$00,$00,$04,$00,$00,$00 ; FB03  유형 10-1F
        FCB    $05,$02,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$02,$00,$00,$00 ; FB13  유형 20-2F
        FCB    $00,$00,$00,$00,$02,$00,$00,$00,$00,$00,$02,$02,$02,$06,$06,$06 ; FB23  유형 30-3F
        FCB    $00,$00,$00              ; FB33  유형 40-42

* 적 위치의 맵 변경: b0-6 map_replacements 의 기록, b7 = 칩 2의 레이어. 이를 묻지 않는 유형도 0. 인덱스: 적 유형 00-42
enemy_replacements
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05,$00,$00,$00 ; FB36  유형 00-0F
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$07,$00,$00,$00,$00,$00,$00,$00 ; FB46  유형 10-1F
        FCB    $00,$00,$00,$00,$00,$86,$00,$86,$00,$00,$00,$00,$08,$00,$00,$00 ; FB56  유형 20-2F
        FCB    $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0B,$09,$0A,$00,$00,$00 ; FB66  유형 30-3F
        FCB    $00,$00,$00              ; FB76  유형 40-42

* 적을 그리는 칩: 0 = 칩 2(19C0 부터 자리 12 개), 1 = 칩 1(1AE0 부터 자리 26 개). 인덱스: 적 유형 00-42
enemy_chips
        FCB    $00,$01,$01,$01,$01,$01,$01,$00,$01,$01,$01,$01,$01,$01,$01,$01 ; FB79  유형 00-0F
        FCB    $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$00,$00 ; FB89  유형 10-1F
        FCB    $01,$01,$01,$01,$00,$01,$00,$01,$01,$00,$01,$01,$01,$01,$00,$01 ; FB99  유형 20-2F
        FCB    $01,$01,$01,$01,$01,$01,$00,$00,$01,$01,$01,$01,$01,$01,$01,$01 ; FBA9  유형 30-3F
        FCB    $00,$01,$01              ; FBB9  유형 40-42

* 첫 부분을 기준으로 한 적의 중심, 충돌용: x, y(8비트 덧셈). 인덱스: 적 유형 00-42
enemy_centres
        FCB    $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; FBBC  유형 00-07
        FCB    $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$10,$10,$10,$10,$10,$10 ; FBCC  유형 08-0F
        FCB    $10,$10,$10,$10,$10,$10,$10,$18,$08,$18,$10,$10,$10,$10,$10,$10 ; FBDC  유형 10-17
        FCB    $10,$10,$20,$08,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; FBEC  유형 18-1F
        FCB    $38,$20,$20,$20,$20,$0C,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; FBFC  유형 20-27
        FCB    $20,$00,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$08,$08,$10,$10 ; FC0C  유형 28-2F
        FCB    $10,$10,$10,$10,$10,$10,$10,$10,$20,$10,$10,$10,$10,$10,$10,$10 ; FC1C  유형 30-37
        FCB    $10,$10,$10,$10,$20,$20,$20,$20,$20,$20,$08,$21,$08,$21,$08,$21 ; FC2C  유형 38-3F
        FCB    $08,$08,$00,$00,$00,$00  ; FC3C  유형 40-42

* 부분들의 오프셋. 인덱스: 배치. 첫 부분을 기준으로 한 워드 x, y의 목록, 둘째 부분부터
layout_offset_ptrs
        FDB    layout_offsets_0_3       ; FC42  배치 0, 자리 2개
        FDB    layout_offsets_0_3       ; FC44  배치 1, 자리 2개
        FDB    layout_offsets_0_3       ; FC46  배치 2, 자리 4개
        FDB    layout_offsets_0_3       ; FC48  배치 3, 자리 9개
        FDB    layout_offsets_4         ; FC4A  배치 4, 자리 2개
        FDB    layout_offsets_5         ; FC4C  배치 5, 자리 6개
        FDB    layout_offsets_6         ; FC4E  배치 6, 자리 2개

* 배치 0-3: 32 픽셀 격자에 놓인 부분들. 배치 1은 항목 1개, 배치 2는 3개, 배치 3은 8개 모두 씀
layout_offsets_0_3
        FDB    $0020,$0000              ; FC50
        FDB    $0000,$0020              ; FC54
        FDB    $0020,$0020              ; FC58
        FDB    $0040,$0000              ; FC5C
        FDB    $0040,$0020              ; FC60
        FDB    $0000,$0040              ; FC64
        FDB    $0020,$0040              ; FC68
        FDB    $0040,$0040              ; FC6C

* 배치 4: 같은 자리에 두 부분
layout_offsets_4
        FDB    $0000,$0000              ; FC70

* 배치 5: 항목 5개; 마지막 두 항목에는 도달하지 않음
layout_offsets_5
        FDB    $0020,$0000              ; FC74
        FDB    $0040,$0000              ; FC78
        FDB    $0000,$0020              ; FC7C
        FDB    $0020,$0020              ; FC80
        FDB    $0040,$0020              ; FC84
        FDB    $0010,$0020              ; FC88  쓰이지 않음
        FDB    $0030,$0020              ; FC8C  쓰이지 않음

* 배치 6
layout_offsets_6
        FDB    $0000,$0010              ; FC90

* 맵 변경(map_replace_blocks). 인덱스: enemy_replacements b0-6. 적을 기준으로 한 부호 있는 칩 y, 칩 x 오프셋, 세로 블록 수, 가로 블록 수(칩 방향),
* 열 단위로 저장된 블록 번호의 포인터(기록 0-8: 뱅크 5, 9-0B: 아래)
map_replacements
        FCB    $F0,$F0,$02,$02          ; FC94  기록 0
        FDB    blocks_replace_0         ; FC98
        FCB    $20,$F8,$01,$02          ; FC9A  기록 1
        FDB    blocks_replace_1         ; FC9E
        FCB    $20,$F8,$01,$02          ; FCA0  기록 2
        FDB    blocks_replace_2         ; FCA4
        FCB    $00,$F8,$01,$02          ; FCA6  기록 3
        FDB    blocks_replace_3         ; FCAA
        FCB    $20,$F8,$01,$02          ; FCAC  기록 4
        FDB    blocks_replace_4         ; FCB0
        FCB    $D8,$F0,$03,$03          ; FCB2  기록 5
        FDB    blocks_replace_5         ; FCB6
        FCB    $00,$00,$01,$01          ; FCB8  기록 6
        FDB    blocks_replace_6         ; FCBC
        FCB    $F0,$08,$02,$01          ; FCBE  기록 7
        FDB    blocks_replace_7         ; FCC2
        FCB    $00,$00,$02,$02          ; FCC4  기록 8
        FDB    blocks_replace_8         ; FCC8
        FCB    $00,$00,$02,$02          ; FCCA  기록 9
        FDB    blocks_replace_9         ; FCCE
        FCB    $00,$00,$02,$02          ; FCD0  기록 0A
        FDB    blocks_replace_0a        ; FCD4
        FCB    $00,$00,$02,$02          ; FCD6  기록 0B
        FDB    blocks_replace_0b        ; FCDA

* map_replacements 의 기록 9에 쓰는 블록 번호, 2 x 2 블록, 열 단위
blocks_replace_9
        FDB    $0145,$0144              ; FCDC
        FDB    $0147,$0146              ; FCE0

* map_replacements 의 기록 0A에 쓰는 블록 번호, 2 x 2 블록, 열 단위
blocks_replace_0a
        FDB    $0000,$0000              ; FCE4
        FDB    $02C7,$02D6              ; FCE8

* map_replacements 의 기록 0B에 쓰는 블록 번호, 2 x 2 블록, 열 단위
blocks_replace_0b
        FDB    $0141,$0140              ; FCEC
        FDB    $0143,$0142              ; FCF0

* 스테이지에 놓인 적. 인덱스: 스테이지; 스테이지 7은 항목이 없고, 대신 읽히는 워드는 첫 목록의 것이며 쓰이지 않는다(그 스테이지 유형은 아무것도 놓지 않는다)
enemy_list_ptrs
        FDB    enemy_list_stage0        ; FCF4  스테이지 0
        FDB    room_layouts_stage1      ; FCF6  스테이지 1
        FDB    enemy_list_stage2        ; FCF8  스테이지 2
        FDB    enemy_list_stage3        ; FCFA  스테이지 3
        FDB    room_layouts_stage4      ; FCFC  스테이지 4
        FDB    enemy_list_stage5        ; FCFE  스테이지 5
        FDB    enemy_list_stage6        ; FD00  스테이지 6

* 스테이지 0의 적. 항목: 워드 스크롤 거리, y(바이트), 적 유형. 그 거리보다 $58픽셀 앞에 이르면 적이 나타난다; 끝 FFFF
enemy_list_stage0
        FCB    $01,$20,$88,$02          ; FD02  거리 288: y 136, weapon_box
        FCB    $01,$E0,$1B,$00          ; FD06  거리 480: y 27, flyer
        FCB    $01,$F8,$68,$08          ; FD0A  거리 504: y 104, blast
        FCB    $02,$18,$68,$0B          ; FD0E  거리 536: y 104, blast_b
        FCB    $02,$A0,$80,$0D          ; FD12  거리 672: y 128, gun_d
        FCB    $03,$00,$58,$0D          ; FD16  거리 768: y 88, gun_d
        FCB    $03,$78,$60,$05          ; FD1A  거리 888: y 96, weapon_box
        FCB    $04,$90,$88,$0E          ; FD1E  거리 1168: y 136, gun_e
        FCB    $04,$B0,$C8,$0E          ; FD22  거리 1200: y 200, gun_e
        FCB    $04,$D8,$A0,$03          ; FD26  거리 1240: y 160, weapon_box
        FCB    $05,$40,$B8,$0D          ; FD2A  거리 1344: y 184, gun_d
        FCB    $05,$A4,$60,$14          ; FD2E  거리 1444: y 96, gun_14
        FCB    $05,$D0,$90,$0C          ; FD32  거리 1488: y 144, core0c
        FCB    $05,$E8,$60,$13          ; FD36  거리 1512: y 96, gun_13
        FCB    $05,$F0,$90,$12          ; FD3A  거리 1520: y 144, after_blast
        FCB    $06,$00,$A0,$12          ; FD3E  거리 1536: y 160, after_blast
        FCB    $06,$20,$88,$12          ; FD42  거리 1568: y 136, after_blast
        FCB    $06,$30,$98,$12          ; FD46  거리 1584: y 152, after_blast
        FCB    $06,$50,$A0,$12          ; FD4A  거리 1616: y 160, after_blast
        FCB    $FF,$FF,$80,$03          ; FD4E  끝, 스크롤 거리가 여기까지 오지 않음; 마지막 두 바이트는 의미 없음

* 스테이지 6의 적. 항목: 워드 스크롤 거리, y(바이트), 적 유형. 그 거리보다 $58픽셀 앞에 이르면 적이 나타난다; 끝 FFFF
enemy_list_stage6
        FCB    $01,$50,$98,$04          ; FD52  거리 336: y 152, weapon_box
        FCB    $05,$E0,$A2,$00          ; FD56  거리 1504: y 162, flyer
        FCB    $05,$F0,$00,$00          ; FD5A  거리 1520: y 0, flyer
        FCB    $06,$00,$00,$41          ; FD5E  거리 1536: y 0, switch_41
        FCB    $06,$40,$50,$20          ; FD62  거리 1600: y 80, car
        FCB    $07,$00,$50,$20          ; FD66  거리 1792: y 80, car
        FCB    $07,$80,$00,$41          ; FD6A  거리 1920: y 0, switch_41
        FCB    $08,$DC,$68,$32          ; FD6E  거리 2268: y 104, emitter
        FCB    $08,$EC,$A8,$32          ; FD72  거리 2284: y 168, emitter
        FCB    $09,$98,$D0,$31          ; FD76  거리 2456: y 208, emitter
        FCB    $09,$98,$20,$30          ; FD7A  거리 2456: y 32, emitter
        FCB    $09,$E0,$70,$31          ; FD7E  거리 2528: y 112, emitter
        FCB    $0A,$40,$70,$30          ; FD82  거리 2624: y 112, emitter
        FCB    $0A,$80,$20,$30          ; FD86  거리 2688: y 32, emitter
        FCB    $0A,$80,$68,$02          ; FD8A  거리 2688: y 104, weapon_box
        FCB    $0A,$C0,$B8,$33          ; FD8E  거리 2752: y 184, emitter
        FCB    $0B,$38,$70,$33          ; FD92  거리 2872: y 112, emitter
        FCB    $0B,$58,$20,$30          ; FD96  거리 2904: y 32, emitter
        FCB    $0B,$90,$B0,$32          ; FD9A  거리 2960: y 176, emitter
        FCB    $0B,$98,$A1,$00          ; FD9E  거리 2968: y 161, flyer
        FCB    $0D,$88,$20,$3E          ; FDA2  거리 3464: y 32, press_3e
        FCB    $0D,$98,$80,$3D          ; FDA6  거리 3480: y 128, press_3d
        FCB    $0D,$A8,$20,$3D          ; FDAA  거리 3496: y 32, press_3d
        FCB    $0D,$D8,$80,$3E          ; FDAE  거리 3544: y 128, press_3e
        FCB    $0E,$18,$80,$3D          ; FDB2  거리 3608: y 128, press_3d
        FCB    $0E,$58,$00,$3F          ; FDB6  거리 3672: y 0, press_3f
        FCB    $0E,$D8,$80,$3D          ; FDBA  거리 3800: y 128, press_3d
        FCB    $0E,$F8,$80,$3E          ; FDBE  거리 3832: y 128, press_3e
        FCB    $0E,$E0,$05,$00          ; FDC2  거리 3808: y 5, flyer
        FCB    $0F,$08,$20,$3D          ; FDC6  거리 3848: y 32, press_3d
        FCB    $0F,$18,$20,$3E          ; FDCA  거리 3864: y 32, press_3e
        FCB    $0F,$18,$80,$3E          ; FDCE  거리 3864: y 128, press_3e
        FCB    $0F,$28,$20,$3E          ; FDD2  거리 3880: y 32, press_3e
        FCB    $0F,$38,$20,$3E          ; FDD6  거리 3896: y 32, press_3e
        FCB    $0F,$38,$80,$3E          ; FDDA  거리 3896: y 128, press_3e
        FCB    $0F,$58,$80,$3D          ; FDDE  거리 3928: y 128, press_3d
        FCB    $0F,$A8,$20,$3F          ; FDE2  거리 4008: y 32, press_3f
        FCB    $0F,$B8,$20,$3F          ; FDE6  거리 4024: y 32, press_3f
        FCB    $0F,$C8,$20,$3F          ; FDEA  거리 4040: y 32, press_3f
        FCB    $0F,$D8,$20,$3F          ; FDEE  거리 4056: y 32, press_3f
        FCB    $13,$80,$D0,$00          ; FDF2  거리 4992: y 208, flyer
        FCB    $14,$00,$00,$41          ; FDF6  거리 5120: y 0, switch_41
        FCB    $14,$08,$20,$35          ; FDFA  거리 5128: y 32, flyer_35
        FCB    $14,$28,$30,$35          ; FDFE  거리 5160: y 48, flyer_35
        FCB    $14,$30,$20,$35          ; FE02  거리 5168: y 32, flyer_35
        FCB    $14,$38,$20,$35          ; FE06  거리 5176: y 32, flyer_35
        FCB    $14,$3C,$C0,$35          ; FE0A  거리 5180: y 192, flyer_35
        FCB    $14,$40,$C0,$35          ; FE0E  거리 5184: y 192, flyer_35
        FCB    $14,$48,$3E,$34          ; FE12  거리 5192: y 62, boss_34
        FCB    $14,$F4,$00,$2F          ; FE16  거리 5364: y 0, hatch_2f
        FCB    $15,$14,$00,$2F          ; FE1A  거리 5396: y 0, hatch_2f
        FCB    $15,$74,$00,$2F          ; FE1E  거리 5492: y 0, hatch_2f
        FCB    $15,$94,$00,$2F          ; FE22  거리 5524: y 0, hatch_2f
        FCB    $15,$F4,$00,$2F          ; FE26  거리 5620: y 0, hatch_2f
        FCB    $15,$F4,$D0,$2F          ; FE2A  거리 5620: y 208, hatch_2f
        FCB    $16,$14,$00,$2F          ; FE2E  거리 5652: y 0, hatch_2f
        FCB    $16,$74,$D0,$2F          ; FE32  거리 5748: y 208, hatch_2f
        FCB    $16,$94,$00,$2F          ; FE36  거리 5780: y 0, hatch_2f
        FCB    $16,$E0,$00,$42          ; FE3A  거리 5856: y 0, switch_42
        FCB    $17,$00,$8E,$38          ; FE3E  거리 5888: y 142, creature_38
        FCB    $17,$10,$8E,$38          ; FE42  거리 5904: y 142, creature_38
        FCB    $17,$30,$24,$39          ; FE46  거리 5936: y 36, creature_39
        FCB    $17,$80,$8E,$36          ; FE4A  거리 6016: y 142, egg_36
        FCB    $17,$80,$8E,$38          ; FE4E  거리 6016: y 142, creature_38
        FCB    $17,$88,$24,$37          ; FE52  거리 6024: y 36, egg_37
        FCB    $17,$90,$24,$39          ; FE56  거리 6032: y 36, creature_39
        FCB    $17,$A0,$8C,$36          ; FE5A  거리 6048: y 140, egg_36
        FCB    $17,$A0,$20,$37          ; FE5E  거리 6048: y 32, egg_37
        FCB    $17,$A4,$8E,$38          ; FE62  거리 6052: y 142, creature_38
        FCB    $17,$B0,$8E,$38          ; FE66  거리 6064: y 142, creature_38
        FCB    $17,$B8,$90,$36          ; FE6A  거리 6072: y 144, egg_36
        FCB    $17,$B8,$48,$3A          ; FE6E  거리 6072: y 72, boss_3a
        FCB    $17,$C0,$20,$37          ; FE72  거리 6080: y 32, egg_37
        FCB    $17,$C1,$24,$39          ; FE76  거리 6081: y 36, creature_39
        FCB    $17,$90,$00,$2F          ; FE7A  거리 6032: y 0, hatch_2f
        FCB    $17,$91,$D0,$2F          ; FE7E  거리 6033: y 208, hatch_2f
        FCB    $17,$C8,$00,$42          ; FE82  거리 6088: y 0, switch_42
        FCB    $FF,$FF,$80,$03          ; FE86  끝, 스크롤 거리가 여기까지 오지 않음; 마지막 두 바이트는 의미 없음

* 스테이지 3의 적. 항목: 워드 스크롤 거리, x(바이트), 적 유형. 그 거리보다 $58 픽셀 앞에 이르면 적이 나타난다; 끝 FFFF
enemy_list_stage3
        FCB    $00,$F4,$78,$17          ; FE8A  거리 244: x 120, mover17
        FCB    $00,$F4,$98,$16          ; FE8E  거리 244: x 152, loop16
        FCB    $00,$F4,$78,$2A          ; FE92  거리 244: x 120, loop2a
        FCB    $00,$F4,$58,$2B          ; FE96  거리 244: x 88, loop2b
        FCB    $01,$10,$90,$19          ; FE9A  거리 272: x 144, platform
        FCB    $01,$50,$20,$05          ; FE9E  거리 336: x 32, weapon_box
        FCB    $01,$80,$75,$00          ; FEA2  거리 384: x 117, flyer
        FCB    $01,$A0,$30,$00          ; FEA6  거리 416: x 48, flyer
        FCB    $01,$E8,$20,$0E          ; FEAA  거리 488: x 32, gun_e
        FCB    $02,$68,$30,$19          ; FEAE  거리 616: x 48, platform
        FCB    $02,$70,$C0,$0D          ; FEB2  거리 624: x 192, gun_d
        FCB    $03,$08,$A8,$1A          ; FEB6  거리 776: x 168, dropper_1a
        FCB    $02,$E0,$20,$0E          ; FEBA  거리 736: x 32, gun_e
        FCB    $03,$10,$58,$19          ; FEBE  거리 784: x 88, platform
        FCB    $03,$50,$30,$0D          ; FEC2  거리 848: x 48, gun_d
        FCB    $03,$78,$18,$04          ; FEC6  거리 888: x 24, weapon_box
        FCB    $03,$80,$30,$19          ; FECA  거리 896: x 48, platform
        FCB    $03,$88,$A0,$1A          ; FECE  거리 904: x 160, dropper_1a
        FCB    $04,$78,$3C,$1C          ; FED2  거리 1144: x 60, gun_1c
        FCB    $04,$78,$A4,$1C          ; FED6  거리 1144: x 164, gun_1c
        FCB    $04,$96,$5F,$28          ; FEDA  거리 1174: x 95, burst_28
        FCB    $04,$D8,$70,$18          ; FEDE  거리 1240: x 112, core18
        FCB    $FF,$FF,$80,$03          ; FEE2  끝, 스크롤 거리가 여기까지 오지 않음; 마지막 두 바이트는 의미 없음

* 스테이지 1: 방의 적 배치(room_layout_ptrs). 인덱스: scroll_y_dist 의 상위 바이트 = 미로에서 방의 행
room_layouts_stage1
        FCB    $00,$00,$00,$00,$00,$01,$03,$00,$00,$00,$08,$00,$00,$00,$00,$00 ; FEE6

* 스테이지 4: 같음
room_layouts_stage4
        FCB    $00,$00,$00,$00,$00,$05,$04,$00,$00,$00,$03,$07,$00,$00,$00,$09 ; FEF6

* 미로 방의 적. 인덱스: 배치 0-9. 적 유형, x, y의 목록; 끝 FF
room_layout_ptrs
        FDB    room_layout_0            ; FF06  배치 0
        FDB    room_layout_1            ; FF08  배치 1
        FDB    room_layout_2            ; FF0A  배치 2
        FDB    room_layout_3            ; FF0C  배치 3
        FDB    room_layout_4            ; FF0E  배치 4
        FDB    room_layout_5            ; FF10  배치 5
        FDB    room_layout_6            ; FF12  배치 6
        FDB    room_layout_7            ; FF14  배치 7
        FDB    room_layout_8            ; FF16  배치 8
        FDB    room_layout_9            ; FF18  배치 9
room_layout_0
        FCB    $10,$70,$80              ; FF1A  target_10
        FCB    $FF                      ; FF1D  끝
room_layout_1
        FCB    $10,$58,$80              ; FF1E  target_10
        FCB    $1D,$88,$80              ; FF21  gun_1d
        FCB    $FF                      ; FF24  끝
room_layout_2
        FCB    $10,$88,$80              ; FF25  target_10
        FCB    $1D,$58,$80              ; FF28  gun_1d
        FCB    $1E,$70,$8C              ; FF2B  target_1e
        FCB    $FF                      ; FF2E  끝
room_layout_3
        FCB    $10,$70,$8C              ; FF2F  target_10
        FCB    $1D,$70,$78              ; FF32  gun_1d
        FCB    $1E,$58,$8C              ; FF35  target_1e
        FCB    $FF                      ; FF38  끝
room_layout_4
        FCB    $10,$70,$80              ; FF39  target_10
        FCB    $1D,$5C,$80              ; FF3C  gun_1d
        FCB    $1D,$84,$80              ; FF3F  gun_1d
        FCB    $FF                      ; FF42  끝
room_layout_5
        FCB    $10,$58,$6C              ; FF43  target_10
        FCB    $1D,$58,$80              ; FF46  gun_1d
        FCB    $1D,$88,$80              ; FF49  gun_1d
        FCB    $FF                      ; FF4C  끝
room_layout_6
        FCB    $10,$70,$6C              ; FF4D  target_10
        FCB    $1D,$58,$78              ; FF50  gun_1d
        FCB    $1D,$88,$78              ; FF53  gun_1d
        FCB    $FF                      ; FF56  끝
room_layout_7
        FCB    $10,$70,$6C              ; FF57  target_10
        FCB    $1D,$58,$78              ; FF5A  gun_1d
        FCB    $1D,$70,$7C              ; FF5D  gun_1d
        FCB    $1D,$88,$78              ; FF60  gun_1d
        FCB    $1E,$88,$8C              ; FF63  target_1e
        FCB    $1E,$58,$8C              ; FF66  target_1e
        FCB    $FF                      ; FF69  끝
room_layout_8
        FCB    $11,$70,$80              ; FF6A  target_11
        FCB    $1D,$58,$80              ; FF6D  gun_1d
        FCB    $1D,$88,$80              ; FF70  gun_1d
        FCB    $FF                      ; FF73  끝
room_layout_9
        FCB    $11,$70,$80              ; FF74  target_11
        FCB    $1D,$58,$78              ; FF77  gun_1d
        FCB    $1D,$88,$78              ; FF7A  gun_1d
        FCB    $1E,$70,$8C              ; FF7D  target_1e
        FCB    $FF                      ; FF80  끝

* 스테이지 2의 적, 모두 시작할 때 만듦: 유형, x, y; 끝 FF
enemy_list_stage2
        FCB    $15,$70,$3C              ; FF81  boss_15
        FCB    $25,$70,$60              ; FF84  target_25
        FCB    $25,$48,$88              ; FF87  target_25
        FCB    $25,$70,$88              ; FF8A  target_25
        FCB    $25,$98,$88              ; FF8D  target_25
        FCB    $27,$48,$60              ; FF90  burst_27
        FCB    $27,$98,$60              ; FF93  burst_27
        FCB    $22,$18,$D4              ; FF96  lift_right
        FCB    $23,$C8,$D4              ; FF99  lift_left
        FCB    $FF                      ; FF9C  끝

* 스테이지 5의 적, 같은 형식
enemy_list_stage5
        FCB    $2D,$5C,$10              ; FF9D  boss_2d
        FCB    $2D,$84,$10              ; FFA0  boss_2d
        FCB    $25,$50,$68              ; FFA3  target_25
        FCB    $25,$70,$68              ; FFA6  target_25
        FCB    $25,$90,$68              ; FFA9  target_25
        FCB    $25,$70,$A0              ; FFAC  target_25
        FCB    $27,$70,$30              ; FFAF  burst_27
        FCB    $FF                      ; FFB2  끝

* 쓰이지 않음, 모두 FF
fixed_free_2
        FILL   $FF,61                   ; FFB3

* CPU 벡터. IRQ를 뺀 모든 인터럽트는 기계를 다시 시작한다
vectors FDB    boot_reset               ; FFF0  예약됨(6309: 잘못된 명령, 0으로 나누기)
        FDB    boot_reset               ; FFF2  SWI3
        FDB    boot_reset               ; FFF4  SWI2
        FDB    boot_reset               ; FFF6  FIRQ
        FDB    irq_handler              ; FFF8  IRQ
        FDB    boot_reset               ; FFFA  SWI
        FDB    boot_reset               ; FFFC  NMI
        FDB    boot_reset               ; FFFE  RESET
