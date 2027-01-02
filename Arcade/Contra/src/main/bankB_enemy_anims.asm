* bankB_enemy_anims - 시작 주소 $6000, 뱅크 B
* 배치형 적의 애니메이션 스크립트 1.

* 스테이지 적의 애니메이션 스크립트(enemy_anim_start D28B 가 시작, enemy_anim_step D2E8 이 진행).
* 목록에는 물체에서 상태 바이트의 b1이 선 부분마다 포인터가 하나씩 있다. 스크립트: 속성, 스프라이트 둘째 바이트(색, 코드 비트 8-9), 이어서 지속 시간, 코드로 된 단계들.
* 지속 시간 0은 끝 기록: 0, 플래그, [b6이면 스프라이트 둘째 바이트], [b5이면 속성], 다음 단계의 포인터; 나머지 플래그는 script_event 로 간다(b7 = 끝남).
* 자기 자신을 가리키는 끝 기록은 스크립트를 멈춘다. 첫 단계의 지속 시간이 0이면 바뀌지 않는 그림이다.
* 적의 죽음, F461 표의 종류 0(D13C 에서 읽음): 유형 $1, $2, $3, $4, $5, $6, $12, $14, $1A, $1B, $28, $2F, $35, $38, $39
enemy_death_0_anims
        FDB    enemy_death_0_anim_0     ; 6000  부분 0
        FDB    enemy_death_0_anim_0     ; 6002  부분 1

* 적의 죽음, F461 표의 종류 1(D13C 에서 읽음): 유형 $D, $1C
enemy_death_1_anims
        FDB    enemy_death_1_anim_0     ; 6004  부분 0
        FDB    enemy_death_1_anim_1     ; 6006  부분 1

* 유형 $18 뒤의 폭발(D9FD); 하나뿐인 부분이 첫 포인터를 쓴다
core18_blast_anims
        FDB    core18_blast_anim_0      ; 6008  부분 0
        FDB    core18_blast_anim_1      ; 600A  부분 1
enemy_death_0_anim_0
        FCB    $88,$02                  ; 600C  속성, 스프라이트 둘째 바이트
        FCB    $06,$54,$06,$70,$06,$74,$06,$78 ; 600E
        FCB    $06,$7C,$06,$78,$06,$74,$06,$70 ; 6016
        FCB    $06,$74,$06,$78,$06,$7C,$06,$78 ; 601E
        FCB    $06,$74,$06,$70,$06,$54  ; 6026
enemy_death_0_anim_0_end
        FCB    $00,$80                  ; 602C  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    enemy_death_0_anim_0_end ; 602E
core18_blast_anim_1
        FCB    $88,$01                  ; 6030  속성, 스프라이트 둘째 바이트
core18_blast_anim_1_loop
        FCB    $FF,$A0                  ; 6032
core18_blast_anim_1_end
        FCB    $00,$00                  ; 6034  끝 기록: 여기서 멈춤
        FDB    core18_blast_anim_1_end  ; 6036
core18_blast_anim_0
        FCB    $88,$02                  ; 6038  속성, 스프라이트 둘째 바이트
        FCB    $06,$54,$06,$70,$06,$74  ; 603A
        FCB    $00,$01                  ; 6040  끝 기록: 이벤트 01
        FDB    core18_blast_anim_0_part2 ; 6042
core18_blast_anim_0_part2
        FCB    $06,$78,$06,$7C,$06,$78,$06,$74 ; 6044
        FCB    $06,$70,$06,$74,$06,$78,$06,$7C ; 604C
        FCB    $06,$78,$06,$74,$06,$70,$06,$54 ; 6054
core18_blast_anim_0_part2_end
        FCB    $00,$80                  ; 605C  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    core18_blast_anim_0_part2_end ; 605E
enemy_death_1_anim_0
        FCB    $88,$02                  ; 6060  속성, 스프라이트 둘째 바이트
        FCB    $18,$24,$FF,$38          ; 6062
enemy_death_1_anim_0_end
        FCB    $00,$00                  ; 6066  끝 기록: 여기서 멈춤
        FDB    enemy_death_1_anim_0_end ; 6068
enemy_death_1_anim_1
        FCB    $88,$02                  ; 606A  속성, 스프라이트 둘째 바이트
        FCB    $06,$54,$06,$70,$06,$74,$06,$78 ; 606C
        FCB    $06,$7C,$06,$78,$06,$74,$06,$70 ; 6074
        FCB    $06,$74,$06,$78,$06,$7C,$06,$78 ; 607C
        FCB    $06,$74,$06,$70,$06,$54  ; 6084
        FCB    $00,$40,$01              ; 608A  끝 기록: 코드 바이트 01
        FDB    core18_blast_anim_1_loop ; 608D

* 유형 $0F, 맵 위의 표시(CBA8)
map_marker_anims
        FDB    map_marker_anim          ; 608F  한 부분
map_marker_anim
        FCB    $C0,$01                  ; 6091  속성, 스프라이트 둘째 바이트
map_marker_anim_loop
        FCB    $08,$7C,$08,$7D,$08,$7E,$08,$7F ; 6093
        FCB    $08,$7E,$08,$7D          ; 609B
        FCB    $00,$00                  ; 609F  끝 기록
        FDB    map_marker_anim_loop     ; 60A1

* 유형 1-6, 무기 상자: 열림(D50E)
weapon_box_opening_anims
        FDB    weapon_box_opening_anim  ; 60A3  한 부분

* 무기 상자: 닫힘(D565)
weapon_box_closing_anims
        FDB    weapon_box_closing_anim  ; 60A5  한 부분
weapon_box_opening_anim
        FCB    $88,$01                  ; 60A7  속성, 스프라이트 둘째 바이트
weapon_box_opening_anim_loop
        FCB    $08,$40,$08,$44,$08,$48,$08,$4C ; 60A9
        FCB    $00,$61,$02,$C8          ; 60B1  끝 기록: 코드 바이트 02, 속성 C8, 이벤트 01
        FDB    weapon_box_opening_anim_part2 ; 60B5
weapon_box_opening_anim_part2
        FCB    $08,$B8,$08,$BC,$08,$C0  ; 60B7
weapon_box_opening_anim_part2_end
        FCB    $00,$80                  ; 60BD  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    weapon_box_opening_anim_part2_end ; 60BF
weapon_box_closing_anim
        FCB    $C8,$02                  ; 60C1  속성, 스프라이트 둘째 바이트
        FCB    $08,$C0,$08,$BC,$08,$B8  ; 60C3
        FCB    $00,$61,$01,$88          ; 60C9  끝 기록: 코드 바이트 01, 속성 88, 이벤트 01
        FDB    weapon_box_closing_anim_part2 ; 60CD
weapon_box_closing_anim_part2
        FCB    $08,$4C,$08,$48,$08,$44,$60,$40 ; 60CF
        FCB    $00,$80                  ; 60D7  끝 기록: 이벤트: 끝남
        FDB    weapon_box_opening_anim_loop ; 60D9

* 폭발 전의 유형 8, $B: 빈 그림(D88D)
blast_wait_anims
        FDB    blast_wait_anim_0        ; 60DB  부분 0
        FDB    blast_wait_anim_1        ; 60DD  부분 1
        FDB    blast_wait_anim_0        ; 60DF  부분 2
        FDB    blast_wait_anim_0        ; 60E1  부분 3
blast_wait_anim_1
        FCB    $88,$01                  ; 60E3  속성, 스프라이트 둘째 바이트
blast_wait_anim_1_loop
        FCB    $04,$A0                  ; 60E5
        FCB    $00,$40,$02              ; 60E7  끝 기록: 코드 바이트 02
        FDB    blast_wait_anim_1_part2  ; 60EA
blast_wait_anim_1_part2
        FCB    $FF,$3C                  ; 60EC
blast_wait_anim_1_part2_end
        FCB    $00,$00                  ; 60EE  끝 기록: 여기서 멈춤
        FDB    blast_wait_anim_1_part2_end ; 60F0
blast_wait_anim_0
        FCB    $88,$01                  ; 60F2  속성, 스프라이트 둘째 바이트
blast_wait_anim_0_loop
        FCB    $FF,$A0                  ; 60F4
blast_wait_anim_0_end
        FCB    $00,$00                  ; 60F6  끝 기록: 여기서 멈춤
        FDB    blast_wait_anim_0_end    ; 60F8

* 유형 8, 9, $A, $B 의 폭발, 네 부분, 78 프레임(D8C5)
blast_anims
        FDB    blast_anim_0             ; 60FA  부분 0
        FDB    blast_anim_1             ; 60FC  부분 1
        FDB    blast_anim_2             ; 60FE  부분 2
        FDB    blast_anim_3             ; 6100  부분 3
blast_anim_0
        FCB    $88,$01                  ; 6102  속성, 스프라이트 둘째 바이트
blast_anim_0_loop
        FCB    $06,$90,$06,$80,$06,$70  ; 6104
        FCB    $00,$01                  ; 610A  끝 기록: 이벤트 01
        FDB    blast_anim_0_part2       ; 610C
blast_anim_0_part2
        FCB    $06,$60,$06,$70,$06,$80,$06,$70 ; 610E
        FCB    $06,$60                  ; 6116
        FCB    $00,$01                  ; 6118  끝 기록: 이벤트 01
        FDB    blast_anim_0_part3       ; 611A
blast_anim_0_part3
        FCB    $06,$70,$06,$80,$06,$90  ; 611C
        FCB    $00,$80                  ; 6122  끝 기록: 이벤트: 끝남
        FDB    blast_wait_anim_0_loop   ; 6124
blast_anim_1
        FCB    $88,$01                  ; 6126  속성, 스프라이트 둘째 바이트
blast_anim_1_loop
        FCB    $06,$98,$06,$88,$06,$78,$06,$68 ; 6128
        FCB    $06,$78,$06,$88,$06,$78,$06,$68 ; 6130
        FCB    $06,$78,$06,$88,$06,$98  ; 6138
        FCB    $00,$00                  ; 613E  끝 기록
        FDB    blast_wait_anim_1_loop   ; 6140
blast_anim_2
        FCB    $88,$01                  ; 6142  속성, 스프라이트 둘째 바이트
blast_anim_2_loop
        FCB    $06,$94,$06,$84,$06,$74,$06,$64 ; 6144
        FCB    $06,$74,$06,$84,$06,$74,$06,$64 ; 614C
        FCB    $06,$74,$06,$84,$06,$94  ; 6154
        FCB    $00,$00                  ; 615A  끝 기록
        FDB    blast_wait_anim_0_loop   ; 615C
blast_anim_3
        FCB    $88,$01                  ; 615E  속성, 스프라이트 둘째 바이트
blast_anim_3_loop
        FCB    $06,$9C,$06,$8C,$06,$7C,$06,$6C ; 6160
        FCB    $06,$7C,$06,$8C,$06,$7C,$06,$6C ; 6168
        FCB    $06,$7C,$06,$8C,$06,$9C  ; 6170
        FCB    $00,$00                  ; 6176  끝 기록
        FDB    blast_wait_anim_0_loop   ; 6178

* 유형 $0C, 네 부분으로 된 문; 폭발로 이어진다(DA5F)
core0c_anims
        FDB    core0c_anim_0            ; 617A  부분 0
        FDB    core0c_anim_1            ; 617C  부분 1
        FDB    core0c_anim_2            ; 617E  부분 2
        FDB    core0c_anim_3            ; 6180  부분 3
core0c_anim_0
        FCB    $88,$03                  ; 6182  속성, 스프라이트 둘째 바이트
        FCB    $01,$00,$18,$10          ; 6184
        FCB    $00,$42,$01              ; 6188  끝 기록: 코드 바이트 01, 이벤트 02
        FDB    blast_anim_0_loop        ; 618B
core0c_anim_1
        FCB    $88,$03                  ; 618D  속성, 스프라이트 둘째 바이트
        FCB    $01,$08,$18,$18          ; 618F
        FCB    $00,$40,$01              ; 6193  끝 기록: 코드 바이트 01
        FDB    blast_anim_1_loop        ; 6196
core0c_anim_2
        FCB    $88,$03                  ; 6198  속성, 스프라이트 둘째 바이트
        FCB    $01,$04,$18,$14          ; 619A
        FCB    $00,$40,$01              ; 619E  끝 기록: 코드 바이트 01
        FDB    blast_anim_2_loop        ; 61A1
core0c_anim_3
        FCB    $88,$03                  ; 61A3  속성, 스프라이트 둘째 바이트
        FCB    $01,$0C,$18,$1C          ; 61A5
        FCB    $00,$40,$01              ; 61A9  끝 기록: 코드 바이트 01
        FDB    blast_anim_3_loop        ; 61AC

* 포 유형 $D, $1C 열림(DBBB)
gun_d_opening_anims
        FDB    gun_d_opening_anim_0     ; 61AE  부분 0
        FDB    gun_d_opening_anim_1     ; 61B0  부분 1
gun_d_opening_anim_0
        FCB    $88,$02                  ; 61B2  속성, 스프라이트 둘째 바이트
        FCB    $04,$34,$04,$30,$04,$2C  ; 61B4
        FCB    $00,$01                  ; 61BA  끝 기록: 이벤트 01
        FDB    gun_d_opening_anim_0_part2 ; 61BC
gun_d_opening_anim_0_part2
        FCB    $04,$28,$04,$24          ; 61BE
gun_d_opening_anim_0_part2_end
        FCB    $00,$80                  ; 61C2  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    gun_d_opening_anim_0_part2_end ; 61C4
gun_d_opening_anim_1
        FCB    $88,$01                  ; 61C6  속성, 스프라이트 둘째 바이트
        FCB    $FF,$A0                  ; 61C8
gun_d_opening_anim_1_end
        FCB    $00,$00                  ; 61CA  끝 기록: 여기서 멈춤
        FDB    gun_d_opening_anim_1_end ; 61CC

* 포 유형 $D, $1C: 포신이 올라옴(DBD7)
gun_d_raise_anims
        FDB    gun_d_raise_anim_0       ; 61CE  부분 0
        FDB    gun_d_raise_anim_1       ; 61D0  부분 1
gun_d_raise_anim_0
        FCB    $88,$02                  ; 61D2  속성, 스프라이트 둘째 바이트
        FCB    $01,$24                  ; 61D4
gun_d_raise_anim_0_end
        FCB    $00,$00                  ; 61D6  끝 기록: 여기서 멈춤
        FDB    gun_d_raise_anim_0_end   ; 61D8
gun_d_raise_anim_1
        FCB    $88,$02                  ; 61DA  속성, 스프라이트 둘째 바이트
        FCB    $04,$20,$04,$1C,$04,$18,$04,$14 ; 61DC
        FCB    $01,$00                  ; 61E4
gun_d_raise_anim_1_end
        FCB    $00,$01                  ; 61E6  끝 기록: 이벤트 01, 여기서 멈춤
        FDB    gun_d_raise_anim_1_end   ; 61E8

* 포 유형 $D, $1C 의 포신(DC41). 인덱스: 방향 -3, 부분 2에만
gun_d_aim_anims
        FDB    gun_d_aim_anim_0         ; 61EA  방향 0
        FDB    gun_d_aim_anim_1         ; 61EC  방향 1
        FDB    gun_d_aim_anim_2         ; 61EE  방향 2
        FDB    gun_d_aim_anim_3         ; 61F0  방향 3
        FDB    gun_d_aim_anim_4         ; 61F2  방향 4
        FDB    gun_d_aim_anim_5         ; 61F4  방향 5
        FDB    gun_d_aim_anim_6         ; 61F6  방향 6
        FDB    gun_d_aim_anim_7         ; 61F8  방향 7
        FDB    gun_d_aim_anim_8         ; 61FA  방향 8
        FDB    gun_d_aim_anim_9         ; 61FC  방향 9
        FDB    gun_d_aim_anim_10        ; 61FE  방향 A
        FDB    gun_d_aim_anim_11        ; 6200  방향 B
        FDB    gun_d_aim_anim_12        ; 6202  방향 C
        FDB    gun_d_aim_anim_13        ; 6204  방향 D
        FDB    gun_d_aim_anim_14        ; 6206  방향 E
        FDB    gun_d_aim_anim_15        ; 6208  방향 F
gun_d_aim_anim_0
        FCB    $88,$02                  ; 620A  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_0_loop
        FCB    $01,$10,$04,$50          ; 620C
        FCB    $00,$01                  ; 6210  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_0_loop    ; 6212
gun_d_aim_anim_1
        FCB    $A8,$02                  ; 6214  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_1_loop
        FCB    $01,$0C,$04,$4C          ; 6216
        FCB    $00,$01                  ; 621A  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_1_loop    ; 621C
gun_d_aim_anim_2
        FCB    $A8,$02                  ; 621E  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_2_loop
        FCB    $01,$08,$04,$48          ; 6220
        FCB    $00,$01                  ; 6224  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_2_loop    ; 6226
gun_d_aim_anim_3
        FCB    $A8,$02                  ; 6228  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_3_loop
        FCB    $01,$04,$04,$44          ; 622A
        FCB    $00,$01                  ; 622E  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_3_loop    ; 6230
gun_d_aim_anim_4
        FCB    $A8,$02                  ; 6232  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_4_loop
        FCB    $01,$00,$04,$40          ; 6234
        FCB    $00,$01                  ; 6238  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_4_loop    ; 623A
gun_d_aim_anim_5
        FCB    $B8,$02                  ; 623C  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_5_loop
        FCB    $01,$04,$04,$44          ; 623E
        FCB    $00,$01                  ; 6242  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_5_loop    ; 6244
gun_d_aim_anim_6
        FCB    $B8,$02                  ; 6246  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_6_loop
        FCB    $01,$08,$04,$48          ; 6248
        FCB    $00,$01                  ; 624C  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_6_loop    ; 624E
gun_d_aim_anim_7
        FCB    $B8,$02                  ; 6250  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_7_loop
        FCB    $01,$0C,$04,$4C          ; 6252
        FCB    $00,$01                  ; 6256  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_7_loop    ; 6258
gun_d_aim_anim_8
        FCB    $98,$02                  ; 625A  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_8_loop
        FCB    $01,$10,$04,$50          ; 625C
        FCB    $00,$01                  ; 6260  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_8_loop    ; 6262
gun_d_aim_anim_9
        FCB    $98,$02                  ; 6264  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_9_loop
        FCB    $01,$0C,$04,$4C          ; 6266
        FCB    $00,$01                  ; 626A  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_9_loop    ; 626C
gun_d_aim_anim_10
        FCB    $98,$02                  ; 626E  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_10_loop
        FCB    $01,$08,$04,$48          ; 6270
        FCB    $00,$01                  ; 6274  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_10_loop   ; 6276
gun_d_aim_anim_11
        FCB    $98,$02                  ; 6278  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_11_loop
        FCB    $01,$04,$04,$44          ; 627A
        FCB    $00,$01                  ; 627E  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_11_loop   ; 6280
gun_d_aim_anim_12
        FCB    $88,$02                  ; 6282  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_12_loop
        FCB    $01,$00,$04,$40          ; 6284
        FCB    $00,$01                  ; 6288  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_12_loop   ; 628A
gun_d_aim_anim_13
        FCB    $88,$02                  ; 628C  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_13_loop
        FCB    $01,$04,$04,$44          ; 628E
        FCB    $00,$01                  ; 6292  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_13_loop   ; 6294
gun_d_aim_anim_14
        FCB    $88,$02                  ; 6296  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_14_loop
        FCB    $01,$08,$04,$48          ; 6298
        FCB    $00,$01                  ; 629C  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_14_loop   ; 629E
gun_d_aim_anim_15
        FCB    $88,$02                  ; 62A0  속성, 스프라이트 둘째 바이트
gun_d_aim_anim_15_loop
        FCB    $01,$0C,$04,$4C          ; 62A2
        FCB    $00,$01                  ; 62A6  끝 기록: 이벤트 01
        FDB    gun_d_aim_anim_15_loop   ; 62A8

* 포 유형 $D, $1C 닫힘, 44 프레임(DC6C)
gun_d_closing_anims
        FDB    gun_d_closing_anim_0     ; 62AA  부분 0
        FDB    gun_d_closing_anim_1     ; 62AC  부분 1
gun_d_closing_anim_0
        FCB    $88,$02                  ; 62AE  속성, 스프라이트 둘째 바이트
        FCB    $18,$24,$04,$24,$04,$28  ; 62B0
        FCB    $00,$01                  ; 62B6  끝 기록: 이벤트 01
        FDB    gun_d_closing_anim_0_part2 ; 62B8
gun_d_closing_anim_0_part2
        FCB    $04,$2C,$04,$30,$04,$34  ; 62BA
gun_d_closing_anim_0_part2_end
        FCB    $00,$80                  ; 62C0  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    gun_d_closing_anim_0_part2_end ; 62C2
gun_d_closing_anim_1
        FCB    $88,$02                  ; 62C4  속성, 스프라이트 둘째 바이트
        FCB    $04,$00,$04,$14,$04,$18,$04,$1C ; 62C6
        FCB    $04,$20                  ; 62CE
        FCB    $00,$40,$01              ; 62D0  끝 기록: 코드 바이트 01
        FDB    gun_d_closing_anim_1_part2 ; 62D3
gun_d_closing_anim_1_part2
        FCB    $FF,$A0                  ; 62D5
gun_d_closing_anim_1_part2_end
        FCB    $00,$00                  ; 62D7  끝 기록: 여기서 멈춤
        FDB    gun_d_closing_anim_1_part2_end ; 62D9

* 포 유형 $E 열림(DCB9)
gun_e_opening_anims
        FDB    gun_e_opening_anim_0     ; 62DB  부분 0
        FDB    gun_e_opening_anim_1     ; 62DD  부분 1
gun_e_opening_anim_0
        FCB    $88,$02                  ; 62DF  속성, 스프라이트 둘째 바이트
        FCB    $04,$C0,$04,$C4,$04,$C8  ; 62E1
        FCB    $00,$01                  ; 62E7  끝 기록: 이벤트 01
        FDB    gun_e_opening_anim_0_part2 ; 62E9
gun_e_opening_anim_0_part2
        FCB    $04,$CC,$04,$D0,$01,$D4  ; 62EB
gun_e_opening_anim_0_part2_end
        FCB    $00,$00                  ; 62F1  끝 기록: 여기서 멈춤
        FDB    gun_e_opening_anim_0_part2_end ; 62F3
gun_e_opening_anim_1
        FCB    $88,$01                  ; 62F5  속성, 스프라이트 둘째 바이트
        FCB    $14,$A0                  ; 62F7
        FCB    $00,$40,$02              ; 62F9  끝 기록: 코드 바이트 02
        FDB    gun_e_opening_anim_1_part2 ; 62FC
gun_e_opening_anim_1_part2
        FCB    $01,$D8                  ; 62FE
gun_e_opening_anim_1_part2_end
        FCB    $00,$80                  ; 6300  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    gun_e_opening_anim_1_part2_end ; 6302

* 포 유형 $E 의 포신(DD4D). 인덱스: 방향 - $0C, 부분 2에만
gun_e_aim_anims
        FDB    gun_e_aim_anim_0         ; 6304  방향 C
        FDB    gun_e_aim_anim_1         ; 6306  방향 D
        FDB    gun_e_aim_anim_2         ; 6308  방향 E
gun_e_aim_anim_0
        FCB    $88,$02                  ; 630A  속성, 스프라이트 둘째 바이트
gun_e_aim_anim_0_loop
        FCB    $01,$D8,$04,$F4          ; 630C
        FCB    $00,$01                  ; 6310  끝 기록: 이벤트 01
        FDB    gun_e_aim_anim_0_loop    ; 6312
gun_e_aim_anim_1
        FCB    $88,$02                  ; 6314  속성, 스프라이트 둘째 바이트
gun_e_aim_anim_1_loop
        FCB    $01,$DC,$04,$F8          ; 6316
        FCB    $00,$01                  ; 631A  끝 기록: 이벤트 01
        FDB    gun_e_aim_anim_1_loop    ; 631C
gun_e_aim_anim_2
        FCB    $88,$02                  ; 631E  속성, 스프라이트 둘째 바이트
gun_e_aim_anim_2_loop
        FCB    $01,$E0,$04,$FF          ; 6320
        FCB    $00,$01                  ; 6324  끝 기록: 이벤트 01
        FDB    gun_e_aim_anim_2_loop    ; 6326

* 포 유형 $E 닫힘, 40 프레임(DD62)
gun_e_closing_anims
        FDB    gun_e_closing_anim_0     ; 6328  부분 0
        FDB    gun_e_closing_anim_1     ; 632A  부분 1
gun_e_closing_anim_0
        FCB    $88,$02                  ; 632C  속성, 스프라이트 둘째 바이트
        FCB    $18,$D0,$04,$CC,$04,$C8  ; 632E
        FCB    $00,$01                  ; 6334  끝 기록: 이벤트 01
        FDB    gun_e_closing_anim_0_part2 ; 6336
gun_e_closing_anim_0_part2
        FCB    $04,$C4,$04,$C0          ; 6338
gun_e_closing_anim_0_part2_end
        FCB    $00,$80                  ; 633C  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    gun_e_closing_anim_0_part2_end ; 633E
gun_e_closing_anim_1
        FCB    $88,$01                  ; 6340  속성, 스프라이트 둘째 바이트
        FCB    $FF,$A0                  ; 6342
gun_e_closing_anim_1_end
        FCB    $00,$00                  ; 6344  끝 기록: 여기서 멈춤
        FDB    gun_e_closing_anim_1_end ; 6346

* 마지막 미로 방: 색 순환 다섯 개(core_state_start, C8E6)
* 색 순환(C9AC 가 시작, CA00 이 진행). 스크립트: 색 번호(b0-4, b5 = 칩 2), 이어서 weapon_box_colors 와 같은 단계와 끝 기록.
core_room_cycles_list
        FDB    core_room_cycles_0       ; 6348  색 30, 칩 1
        FDB    core_room_cycles_1       ; 634A  색 28, 칩 1
        FDB    core_room_cycles_2       ; 634C  색 27, 칩 1
        FDB    core_room_cycles_3       ; 634E  색 26, 칩 1
        FDB    core_room_cycles_4       ; 6350  색 25, 칩 1
core_room_cycles_0
        FCB    $1E                      ; 6352  색 30, 칩 1
core_room_cycles_0_loop
        FCB    $03,$4A,$4D,$03,$5A,$4D,$03,$4A,$4D ; 6353
        FCB    $03,$4A,$4D,$03,$5A,$4D,$03,$4A,$4D ; 635C
        FCB    $00,$00                  ; 6365  끝 기록
        FDB    core_room_cycles_0_loop  ; 6367
core_room_cycles_1
        FCB    $1C                      ; 6369  색 28, 칩 1
core_room_cycles_1_loop
        FCB    $03,$12,$BA,$03,$3E,$BA,$03,$2D,$50 ; 636A
        FCB    $03,$43,$17,$03,$3E,$BA,$03,$2D,$50 ; 6373
        FCB    $00,$00                  ; 637C  끝 기록
        FDB    core_room_cycles_1_loop  ; 637E
core_room_cycles_2
        FCB    $1B                      ; 6380  색 27, 칩 1
core_room_cycles_2_loop
        FCB    $03,$5F,$3A,$03,$57,$18,$03,$4D,$D1 ; 6381
        FCB    $03,$56,$F8,$03,$5F,$3A,$03,$57,$18 ; 638A
        FCB    $00,$00                  ; 6393  끝 기록
        FDB    core_room_cycles_2_loop  ; 6395
core_room_cycles_3
        FCB    $1A                      ; 6397  색 26, 칩 1
core_room_cycles_3_loop
        FCB    $03,$16,$55,$03,$2E,$31,$03,$41,$08 ; 6398
        FCB    $03,$3A,$4C,$03,$16,$55,$03,$2E,$31 ; 63A1
        FCB    $00,$00                  ; 63AA  끝 기록
        FDB    core_room_cycles_3_loop  ; 63AC
core_room_cycles_4
        FCB    $19                      ; 63AE  색 25, 칩 1
core_room_cycles_4_loop
        FCB    $03,$2D,$D3,$03,$47,$D3,$03,$2D,$CD ; 63AF
        FCB    $03,$3D,$CB,$03,$2D,$D3,$03,$47,$D3 ; 63B8
        FCB    $00,$00                  ; 63C1  끝 기록
        FDB    core_room_cycles_4_loop  ; 63C3

* 스테이지 1, 4, 통로: 색 순환 하나(base_color_anim, CC88)
base_cycles_list
        FDB    base_cycles_0            ; 63C5  색 24, 칩 2
base_cycles_0
        FCB    $38                      ; 63C7  색 24, 칩 2
base_cycles_0_loop
        FCB    $03,$00,$01,$03,$00,$04,$03,$00,$08 ; 63C8
        FCB    $03,$00,$0C,$03,$00,$10,$03,$00,$14 ; 63D1
        FCB    $03,$00,$18,$03,$00,$1C,$03,$00,$1F ; 63DA
        FCB    $03,$00,$1C,$03,$00,$18,$03,$00,$14 ; 63E3
        FCB    $03,$00,$10,$03,$00,$0C,$03,$00,$08 ; 63EC
        FCB    $03,$00,$04              ; 63F5
        FCB    $00,$00                  ; 63F8  끝 기록
        FDB    base_cycles_0_loop       ; 63FA

* 닫힌 무기 상자: 색 순환(D52B)
* 색 스크립트(enemy_color_start D20B 가 시작, enemy_color_step D244 가 진행): 색 번호, 이어서 지속 시간, 색(xBGR 555, 상위 바이트 먼저)으로 된 단계들.
* 지속 시간 0 = 끝 기록: 0, script_event 에 줄 플래그, 다음 단계의 포인터.
weapon_box_colors
        FCB    $08                      ; 63FC  색 8, 칩 1
weapon_box_colors_loop
        FCB    $03,$01,$40,$03,$01,$E0,$03,$02,$40 ; 63FD
        FCB    $03,$02,$C0,$03,$3B,$6F,$03,$53,$F6 ; 6406
        FCB    $03,$3B,$6F,$03,$02,$C0,$03,$02,$40 ; 640F
        FCB    $03,$01,$E0              ; 6418
        FCB    $00,$00                  ; 641B  끝 기록
        FDB    weapon_box_colors_loop   ; 641D

* 유형 8: 빛남, 10 단계(D874)
blast_colors
        FCB    $08                      ; 641F  색 8, 칩 1
blast_colors_loop
        FCB    $03,$00,$0A,$03,$00,$0F,$03,$00,$12 ; 6420
        FCB    $03,$00,$16,$03,$39,$FB,$03,$52,$DF ; 6429
        FCB    $03,$39,$FB,$03,$00,$16,$03,$00,$12 ; 6432
        FCB    $03,$00,$0F              ; 643B
        FCB    $00,$00                  ; 643E  끝 기록
        FDB    blast_colors_loop        ; 6440

* 유형 $18, $C: 느린 맥동(D967 DA67)
core_pulse_colors
        FCB    $08                      ; 6442  색 8, 칩 1
        FCB    $03,$00,$00              ; 6443
core_pulse_colors_step1
        FCB    $06,$2C,$00,$06,$34,$00  ; 6446
        FCB    $00,$01                  ; 644C  끝 기록: 이벤트 01
        FDB    core_pulse_colors_part2  ; 644E
core_pulse_colors_part2
        FCB    $06,$44,$00,$06,$4C,$00  ; 6450
core_pulse_colors_part2_step2
        FCB    $06,$44,$00,$06,$34,$00,$06,$2C,$00 ; 6456
        FCB    $00,$00                  ; 645F  끝 기록
        FDB    core_pulse_colors_step1  ; 6461

* 유형 $18, $C 가 맞음: 번쩍인 뒤 다시 맥동으로(D9BE DACB)
core_hit_colors
        FCB    $08                      ; 6463  색 8, 칩 1
        FCB    $03,$02,$5F,$03,$4C,$00,$03,$02,$5F ; 6464
        FCB    $03,$4C,$00,$03,$02,$5F,$03,$4C,$00 ; 646D
        FCB    $00,$00                  ; 6476  끝 기록
        FDB    core_pulse_colors_part2_step2 ; 6478

* 유형 $18, $C, 약해짐: 더 빠른 맥동(D9C7 DAD4)
core_weak_colors
        FCB    $08                      ; 647A  색 8, 칩 1
core_weak_colors_loop
        FCB    $04,$00,$0B,$04,$00,$0E  ; 647B
        FCB    $00,$01                  ; 6481  끝 기록: 이벤트 01
        FDB    core_weak_colors_part2   ; 6483
core_weak_colors_part2
        FCB    $04,$00,$14,$04,$00,$1E,$04,$01,$BF ; 6485
        FCB    $04,$02,$5F,$04,$02,$DF,$04,$03,$5F ; 648E
        FCB    $04,$02,$DF,$04,$02,$5F,$04,$01,$BF ; 6497
        FCB    $04,$00,$1E,$04,$00,$14,$04,$00,$0E ; 64A0
        FCB    $00,$00                  ; 64A9  끝 기록
        FDB    core_weak_colors_loop    ; 64AB

* 유형 $18, $C 파괴됨: 한 가지 색, 끝 기록 없는 지속 시간 FF(D9F7 DB07)
core_dead_color
        FCB    $08                      ; 64AD  색 8, 칩 1
        FCB    $FF,$00,$1F              ; 64AE

* 포 유형 $E: 고정된 한 가지 색(DCBF)
gun_e_color
        FCB    $08                      ; 64B1  색 8, 칩 1
        FCB    $00,$2A,$29              ; 64B2  바뀌지 않음

* 적의 죽음, F461 표의 종류 4(D13C에서 읽음): 유형 $10
enemy_death_4_anims
        FDB    enemy_death_4_anim       ; 64B5  한 부분
enemy_death_4_anim
        FCB    $C8,$00                  ; 64B7  속성, 스프라이트 둘째 바이트
        FCB    $04,$00,$04,$04,$04,$08,$04,$0C ; 64B9
        FCB    $04,$10,$04,$14,$04,$18,$04,$1C ; 64C1
        FCB    $04,$20                  ; 64C9
enemy_death_4_anim_end
        FCB    $00,$80                  ; 64CB  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    enemy_death_4_anim_end   ; 64CD

* 적의 죽음, F461 표의 종류 5(D13C에서 읽음): 유형 $13
enemy_death_5_anims
        FDB    enemy_death_5_anim_0     ; 64CF  부분 0
        FDB    enemy_death_2_anim_1     ; 64D1  부분 1
enemy_death_5_anim_0
        FCB    $C8,$00                  ; 64D3  속성, 스프라이트 둘째 바이트
        FCB    $1D,$40                  ; 64D5
enemy_death_5_anim_0_step1
        FCB    $08,$34,$08,$38,$08,$3C,$08,$38 ; 64D7
        FCB    $00,$00                  ; 64DF  끝 기록
        FDB    enemy_death_5_anim_0_step1 ; 64E1

* 적의 죽음, F461 표의 종류 2(D13C에서 읽음): 유형 $E
enemy_death_2_anims
        FDB    enemy_death_2_anim_0     ; 64E3  부분 0
        FDB    enemy_death_2_anim_1     ; 64E5  부분 1
enemy_death_2_anim_0
        FCB    $88,$02                  ; 64E7  속성, 스프라이트 둘째 바이트
        FCB    $1D,$D0                  ; 64E9
        FCB    $00,$60,$00,$C8          ; 64EB  끝 기록: 코드 바이트 00, 속성 C8
        FDB    enemy_death_2_anim_0_part2 ; 64EF
enemy_death_2_anim_0_part2
        FCB    $08,$6C,$08,$70,$08,$74,$08,$78 ; 64F1
        FCB    $08,$7C,$08,$80,$08,$84  ; 64F9
        FCB    $00,$00                  ; 64FF  끝 기록
        FDB    enemy_death_2_anim_0_part2 ; 6501
enemy_death_2_anim_1
        FCB    $88,$02                  ; 6503  속성, 스프라이트 둘째 바이트
        FCB    $06,$54,$06,$70,$06,$74,$06,$78 ; 6505
        FCB    $06,$7C,$06,$78,$06,$74,$06,$70 ; 650D
        FCB    $06,$74,$06,$78,$06,$7C,$06,$78 ; 6515
        FCB    $06,$74,$06,$70,$06,$54  ; 651D
        FCB    $00,$40,$01              ; 6523  끝 기록: 코드 바이트 01
        FDB    enemy_death_2_anim_1_part2 ; 6526
enemy_death_2_anim_1_part2
        FCB    $FF,$A0                  ; 6528
enemy_death_2_anim_1_part2_end
        FCB    $00,$00                  ; 652A  끝 기록: 여기서 멈춤
        FDB    enemy_death_2_anim_1_part2_end ; 652C

* 네 부분으로 된 폭발, 유형 $21, $2C, $3A-$3C (E88E EAD7)
blast_4part_anims
        FDB    blast_4part_anim_0       ; 652E  부분 0
        FDB    blast_4part_anim_1       ; 6530  부분 1
        FDB    blast_4part_anim_2       ; 6532  부분 2
        FDB    blast_4part_anim_3       ; 6534  부분 3
blast_4part_anim_0
        FCB    $88,$01                  ; 6536  속성, 스프라이트 둘째 바이트
        FCB    $06,$90,$06,$80,$06,$70  ; 6538
        FCB    $00,$01                  ; 653E  끝 기록: 이벤트 01
        FDB    blast_4part_anim_0_part2 ; 6540
blast_4part_anim_0_part2
        FCB    $06,$60,$06,$70,$06,$80,$06,$70 ; 6542
        FCB    $06,$60,$06,$70,$06,$80,$06,$90 ; 654A
blast_4part_anim_0_part2_end
        FCB    $00,$80                  ; 6552  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    blast_4part_anim_0_part2_end ; 6554
blast_4part_anim_1
        FCB    $88,$01                  ; 6556  속성, 스프라이트 둘째 바이트
        FCB    $06,$98,$06,$88,$06,$78  ; 6558
        FCB    $00,$00                  ; 655E  끝 기록
        FDB    blast_4part_anim_1_part2 ; 6560
blast_4part_anim_1_part2
        FCB    $06,$68,$06,$78,$06,$88,$06,$78 ; 6562
        FCB    $06,$68,$06,$78,$06,$88,$06,$98 ; 656A
blast_4part_anim_1_part2_end
        FCB    $00,$00                  ; 6572  끝 기록: 여기서 멈춤
        FDB    blast_4part_anim_1_part2_end ; 6574
blast_4part_anim_2
        FCB    $88,$01                  ; 6576  속성, 스프라이트 둘째 바이트
        FCB    $06,$94,$06,$84,$06,$74  ; 6578
        FCB    $00,$00                  ; 657E  끝 기록
        FDB    blast_4part_anim_2_part2 ; 6580
blast_4part_anim_2_part2
        FCB    $06,$64,$06,$74,$06,$84,$06,$74 ; 6582
        FCB    $06,$64,$06,$74,$06,$84,$06,$94 ; 658A
blast_4part_anim_2_part2_end
        FCB    $00,$00                  ; 6592  끝 기록: 여기서 멈춤
        FDB    blast_4part_anim_2_part2_end ; 6594
blast_4part_anim_3
        FCB    $88,$01                  ; 6596  속성, 스프라이트 둘째 바이트
        FCB    $06,$9C,$06,$8C,$06,$7C  ; 6598
        FCB    $00,$00                  ; 659E  끝 기록
        FDB    blast_4part_anim_3_part2 ; 65A0
blast_4part_anim_3_part2
        FCB    $06,$6C,$06,$7C,$06,$8C,$06,$7C ; 65A2
        FCB    $06,$6C,$06,$7C,$06,$8C,$06,$9C ; 65AA
blast_4part_anim_3_part2_end
        FCB    $00,$00                  ; 65B2  끝 기록: 여기서 멈춤
        FDB    blast_4part_anim_3_part2_end ; 65B4

* 적의 죽음, F461 표의 종류 6(D13C에서 읽음): 유형 $34
enemy_death_6_anims
        FDB    enemy_death_6_anim_0     ; 65B6  부분 0
        FDB    enemy_death_6_anim_1     ; 65B8  부분 1
        FDB    enemy_death_6_anim_2     ; 65BA  부분 2
        FDB    enemy_death_6_anim_3     ; 65BC  부분 3

* 적의 죽음, F461 표의 종류 8(D13C에서 읽음): 유형 $20
enemy_death_8_anims
        FDB    enemy_death_8_anim_0     ; 65BE  부분 0
        FDB    enemy_death_6_anim_0     ; 65C0  부분 1
        FDB    enemy_death_6_anim_1     ; 65C2  부분 2
        FDB    enemy_death_8_anim_0     ; 65C4  부분 3
        FDB    enemy_death_6_anim_2     ; 65C6  부분 4
        FDB    enemy_death_6_anim_3     ; 65C8  부분 5
enemy_death_6_anim_0
        FCB    $88,$01                  ; 65CA  속성, 스프라이트 둘째 바이트
        FCB    $06,$90,$06,$80,$06,$70,$06,$60 ; 65CC
        FCB    $06,$70,$06,$80,$06,$70,$06,$60 ; 65D4
        FCB    $06,$70,$06,$80,$06,$90  ; 65DC
enemy_death_6_anim_0_end
        FCB    $00,$80                  ; 65E2  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    enemy_death_6_anim_0_end ; 65E4
enemy_death_6_anim_1
        FCB    $88,$01                  ; 65E6  속성, 스프라이트 둘째 바이트
        FCB    $06,$98,$06,$88,$06,$78,$06,$68 ; 65E8
        FCB    $06,$78,$06,$88,$06,$78,$06,$68 ; 65F0
        FCB    $06,$78,$06,$88,$06,$98  ; 65F8
enemy_death_6_anim_1_end
        FCB    $00,$00                  ; 65FE  끝 기록: 여기서 멈춤
        FDB    enemy_death_6_anim_1_end ; 6600
enemy_death_6_anim_2
        FCB    $88,$01                  ; 6602  속성, 스프라이트 둘째 바이트
        FCB    $06,$94,$06,$84,$06,$74,$06,$64 ; 6604
        FCB    $06,$74,$06,$84,$06,$74,$06,$64 ; 660C
        FCB    $06,$74,$06,$84,$06,$94  ; 6614
enemy_death_6_anim_2_end
        FCB    $00,$00                  ; 661A  끝 기록: 여기서 멈춤
        FDB    enemy_death_6_anim_2_end ; 661C
enemy_death_6_anim_3
        FCB    $88,$01                  ; 661E  속성, 스프라이트 둘째 바이트
        FCB    $06,$9C,$06,$8C,$06,$7C,$06,$6C ; 6620
        FCB    $06,$7C,$06,$8C,$06,$7C,$06,$6C ; 6628
        FCB    $06,$7C,$06,$8C,$06,$9C  ; 6630
enemy_death_6_anim_3_end
        FCB    $00,$00                  ; 6636  끝 기록: 여기서 멈춤
        FDB    enemy_death_6_anim_3_end ; 6638
enemy_death_8_anim_0
        FCB    $88,$01                  ; 663A  속성, 스프라이트 둘째 바이트
        FCB    $00,$A0                  ; 663C  바뀌지 않음

* 적의 죽음, F461 표의 종류 9(D13C에서 읽음): 유형 $27
enemy_death_9_anims
        FDB    enemy_death_9_anim       ; 663E  한 부분
enemy_death_9_anim
        FCB    $C8,$02                  ; 6640  속성, 스프라이트 둘째 바이트
        FCB    $06,$1C,$06,$20,$06,$24  ; 6642
        FCB    $00,$01                  ; 6648  끝 기록: 이벤트 01
        FDB    enemy_death_9_anim_part2 ; 664A
enemy_death_9_anim_part2
        FCB    $06,$28,$06,$24,$06,$20,$06,$24 ; 664C
        FCB    $06,$28,$06,$2C,$06,$30,$06,$34 ; 6654
        FCB    $06,$1C                  ; 665C
enemy_death_9_anim_part2_end
        FCB    $00,$80                  ; 665E  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    enemy_death_9_anim_part2_end ; 6660

* 적의 죽음, F461 표의 종류 10 (D13C 에서 읽음): 쓰는 유형을 찾지 못함
enemy_death_10_anims
        FDB    enemy_death_10_anim      ; 6662  한 부분
enemy_death_10_anim
        FCB    $C8,$02                  ; 6664  속성, 스프라이트 둘째 바이트
        FCB    $06,$1C,$06,$20,$06,$24,$06,$28 ; 6666
        FCB    $06,$24,$06,$20,$06,$24,$06,$28 ; 666E
        FCB    $06,$2C,$06,$30,$06,$34,$06,$1C ; 6676
enemy_death_10_anim_end
        FCB    $00,$80                  ; 667E  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    enemy_death_10_anim_end  ; 6680

* 적의 죽음, F461 표의 종류 11 (D13C 에서 읽음): 유형 $0, $1E, $1F, $2E, $36, $37, $40
enemy_death_11_anims
        FDB    enemy_death_11_anim      ; 6682  한 부분
enemy_death_11_anim
        FCB    $88,$00                  ; 6684  속성, 스프라이트 둘째 바이트
        FCB    $04,$E8,$04,$EC,$04,$F0,$04,$F4 ; 6686
        FCB    $04,$F8,$04,$FC          ; 668E
enemy_death_11_anim_end
        FCB    $00,$80                  ; 6692  끝 기록: 이벤트: 끝남, 여기서 멈춤
        FDB    enemy_death_11_anim_end  ; 6694
