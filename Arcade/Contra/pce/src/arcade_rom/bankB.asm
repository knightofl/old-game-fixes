; 아케이드 ROM의 뱅크 B. 게임은 여기의 표와 자료를 예전 주소 그대로 $6000의 창에서 읽는다. 워드는 상위 바이트가 먼저(.dbyt).
; 사이에 있는 6809 코드는 실행되지 않는다(주소를 지키려고 남겨 두었다. 표의 끝 뒤를 읽는 루틴도 있다). [이름] = ram.inc 에 주소가 있는 이름

        .segment "ARCB"

; bankB_enemy_anims - 시작 주소 $6000, 뱅크 B
; 배치형 적의 애니메이션 스크립트 1.

; 스테이지 적의 애니메이션 스크립트(enemy_anim_start D28B 가 시작, enemy_anim_step D2E8 이 진행).
; 목록에는 물체에서 상태 바이트의 b1이 선 부분마다 포인터가 하나씩 있다. 스크립트: 속성, 스프라이트 둘째 바이트(색, 코드 비트 8-9), 이어서 지속 시간, 코드로 된 단계들.
; 지속 시간 0은 끝 기록: 0, 플래그, [b6이면 스프라이트 둘째 바이트], [b5이면 속성], 다음 단계의 포인터; 나머지 플래그는 script_event 로 간다(b7 = 끝남).
; 자기 자신을 가리키는 끝 기록은 스크립트를 멈춘다. 첫 단계의 지속 시간이 0이면 바뀌지 않는 그림이다.
; 적의 죽음, F461 표의 종류 0(D13C 에서 읽음): 유형 $1, $2, $3, $4, $5, $6, $12, $14, $1A, $1B, $28, $2F, $35, $38, $39
; [enemy_death_0_anims]
        .dbyt $600C                      ; 6000  -> enemy_death_0_anim_0  부분 0
        .dbyt $600C                      ; 6002  -> enemy_death_0_anim_0  부분 1

; 적의 죽음, F461 표의 종류 1(D13C 에서 읽음): 유형 $D, $1C
; [enemy_death_1_anims]
        .dbyt $6060                      ; 6004  -> enemy_death_1_anim_0  부분 0
        .dbyt $606A                      ; 6006  -> enemy_death_1_anim_1  부분 1

; 유형 $18 뒤의 폭발(D9FD); 하나뿐인 부분이 첫 포인터를 쓴다
; [core18_blast_anims]
        .dbyt $6038                      ; 6008  -> core18_blast_anim_0  부분 0
        .dbyt $6030                      ; 600A  -> core18_blast_anim_1  부분 1
; [enemy_death_0_anim_0]
        .byte $88,$02                    ; 600C  속성, 스프라이트 둘째 바이트
        .byte $06,$54,$06,$70,$06,$74,$06,$78 ; 600E
        .byte $06,$7C,$06,$78,$06,$74,$06,$70 ; 6016
        .byte $06,$74,$06,$78,$06,$7C,$06,$78 ; 601E
        .byte $06,$74,$06,$70,$06,$54    ; 6026
; [enemy_death_0_anim_0_end]
        .byte $00,$80                    ; 602C  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $602C                      ; 602E  -> enemy_death_0_anim_0_end
; [core18_blast_anim_1]
        .byte $88,$01                    ; 6030  속성, 스프라이트 둘째 바이트
; [core18_blast_anim_1_loop]
        .byte $FF,$A0                    ; 6032
; [core18_blast_anim_1_end]
        .byte $00,$00                    ; 6034  끝 기록: 여기서 멈춤
        .dbyt $6034                      ; 6036  -> core18_blast_anim_1_end
; [core18_blast_anim_0]
        .byte $88,$02                    ; 6038  속성, 스프라이트 둘째 바이트
        .byte $06,$54,$06,$70,$06,$74    ; 603A
        .byte $00,$01                    ; 6040  끝 기록: 이벤트 01
        .dbyt $6044                      ; 6042  -> core18_blast_anim_0_part2
; [core18_blast_anim_0_part2]
        .byte $06,$78,$06,$7C,$06,$78,$06,$74 ; 6044
        .byte $06,$70,$06,$74,$06,$78,$06,$7C ; 604C
        .byte $06,$78,$06,$74,$06,$70,$06,$54 ; 6054
; [core18_blast_anim_0_part2_end]
        .byte $00,$80                    ; 605C  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $605C                      ; 605E  -> core18_blast_anim_0_part2_end
; [enemy_death_1_anim_0]
        .byte $88,$02                    ; 6060  속성, 스프라이트 둘째 바이트
        .byte $18,$24,$FF,$38            ; 6062
; [enemy_death_1_anim_0_end]
        .byte $00,$00                    ; 6066  끝 기록: 여기서 멈춤
        .dbyt $6066                      ; 6068  -> enemy_death_1_anim_0_end
; [enemy_death_1_anim_1]
        .byte $88,$02                    ; 606A  속성, 스프라이트 둘째 바이트
        .byte $06,$54,$06,$70,$06,$74,$06,$78 ; 606C
        .byte $06,$7C,$06,$78,$06,$74,$06,$70 ; 6074
        .byte $06,$74,$06,$78,$06,$7C,$06,$78 ; 607C
        .byte $06,$74,$06,$70,$06,$54    ; 6084
        .byte $00,$40,$01                ; 608A  끝 기록: 코드 바이트 01
        .dbyt $6032                      ; 608D  -> core18_blast_anim_1_loop

; 유형 $0F, 맵 위의 표시(CBA8)
; [map_marker_anims]
        .dbyt $6091                      ; 608F  -> map_marker_anim  한 부분
; [map_marker_anim]
        .byte $C0,$01                    ; 6091  속성, 스프라이트 둘째 바이트
; [map_marker_anim_loop]
        .byte $08,$7C,$08,$7D,$08,$7E,$08,$7F ; 6093
        .byte $08,$7E,$08,$7D            ; 609B
        .byte $00,$00                    ; 609F  끝 기록
        .dbyt $6093                      ; 60A1  -> map_marker_anim_loop

; 유형 1-6, 무기 상자: 열림(D50E)
; [weapon_box_opening_anims]
        .dbyt $60A7                      ; 60A3  -> weapon_box_opening_anim  한 부분

; 무기 상자: 닫힘(D565)
; [weapon_box_closing_anims]
        .dbyt $60C1                      ; 60A5  -> weapon_box_closing_anim  한 부분
; [weapon_box_opening_anim]
        .byte $88,$01                    ; 60A7  속성, 스프라이트 둘째 바이트
; [weapon_box_opening_anim_loop]
        .byte $08,$40,$08,$44,$08,$48,$08,$4C ; 60A9
        .byte $00,$61,$02,$C8            ; 60B1  끝 기록: 코드 바이트 02, 속성 C8, 이벤트 01
        .dbyt $60B7                      ; 60B5  -> weapon_box_opening_anim_part2
; [weapon_box_opening_anim_part2]
        .byte $08,$B8,$08,$BC,$08,$C0    ; 60B7
; [weapon_box_opening_anim_part2_end]
        .byte $00,$80                    ; 60BD  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $60BD                      ; 60BF  -> weapon_box_opening_anim_part2_end
; [weapon_box_closing_anim]
        .byte $C8,$02                    ; 60C1  속성, 스프라이트 둘째 바이트
        .byte $08,$C0,$08,$BC,$08,$B8    ; 60C3
        .byte $00,$61,$01,$88            ; 60C9  끝 기록: 코드 바이트 01, 속성 88, 이벤트 01
        .dbyt $60CF                      ; 60CD  -> weapon_box_closing_anim_part2
; [weapon_box_closing_anim_part2]
        .byte $08,$4C,$08,$48,$08,$44,$60,$40 ; 60CF
        .byte $00,$80                    ; 60D7  끝 기록: 이벤트: 끝남
        .dbyt $60A9                      ; 60D9  -> weapon_box_opening_anim_loop

; 폭발 전의 유형 8, $B: 빈 그림(D88D)
; [blast_wait_anims]
        .dbyt $60F2                      ; 60DB  -> blast_wait_anim_0  부분 0
        .dbyt $60E3                      ; 60DD  -> blast_wait_anim_1  부분 1
        .dbyt $60F2                      ; 60DF  -> blast_wait_anim_0  부분 2
        .dbyt $60F2                      ; 60E1  -> blast_wait_anim_0  부분 3
; [blast_wait_anim_1]
        .byte $88,$01                    ; 60E3  속성, 스프라이트 둘째 바이트
; [blast_wait_anim_1_loop]
        .byte $04,$A0                    ; 60E5
        .byte $00,$40,$02                ; 60E7  끝 기록: 코드 바이트 02
        .dbyt $60EC                      ; 60EA  -> blast_wait_anim_1_part2
; [blast_wait_anim_1_part2]
        .byte $FF,$3C                    ; 60EC
; [blast_wait_anim_1_part2_end]
        .byte $00,$00                    ; 60EE  끝 기록: 여기서 멈춤
        .dbyt $60EE                      ; 60F0  -> blast_wait_anim_1_part2_end
; [blast_wait_anim_0]
        .byte $88,$01                    ; 60F2  속성, 스프라이트 둘째 바이트
; [blast_wait_anim_0_loop]
        .byte $FF,$A0                    ; 60F4
; [blast_wait_anim_0_end]
        .byte $00,$00                    ; 60F6  끝 기록: 여기서 멈춤
        .dbyt $60F6                      ; 60F8  -> blast_wait_anim_0_end

; 유형 8, 9, $A, $B 의 폭발, 네 부분, 78 프레임(D8C5)
; [blast_anims]
        .dbyt $6102                      ; 60FA  -> blast_anim_0  부분 0
        .dbyt $6126                      ; 60FC  -> blast_anim_1  부분 1
        .dbyt $6142                      ; 60FE  -> blast_anim_2  부분 2
        .dbyt $615E                      ; 6100  -> blast_anim_3  부분 3
; [blast_anim_0]
        .byte $88,$01                    ; 6102  속성, 스프라이트 둘째 바이트
; [blast_anim_0_loop]
        .byte $06,$90,$06,$80,$06,$70    ; 6104
        .byte $00,$01                    ; 610A  끝 기록: 이벤트 01
        .dbyt $610E                      ; 610C  -> blast_anim_0_part2
; [blast_anim_0_part2]
        .byte $06,$60,$06,$70,$06,$80,$06,$70 ; 610E
        .byte $06,$60                    ; 6116
        .byte $00,$01                    ; 6118  끝 기록: 이벤트 01
        .dbyt $611C                      ; 611A  -> blast_anim_0_part3
; [blast_anim_0_part3]
        .byte $06,$70,$06,$80,$06,$90    ; 611C
        .byte $00,$80                    ; 6122  끝 기록: 이벤트: 끝남
        .dbyt $60F4                      ; 6124  -> blast_wait_anim_0_loop
; [blast_anim_1]
        .byte $88,$01                    ; 6126  속성, 스프라이트 둘째 바이트
; [blast_anim_1_loop]
        .byte $06,$98,$06,$88,$06,$78,$06,$68 ; 6128
        .byte $06,$78,$06,$88,$06,$78,$06,$68 ; 6130
        .byte $06,$78,$06,$88,$06,$98    ; 6138
        .byte $00,$00                    ; 613E  끝 기록
        .dbyt $60E5                      ; 6140  -> blast_wait_anim_1_loop
; [blast_anim_2]
        .byte $88,$01                    ; 6142  속성, 스프라이트 둘째 바이트
; [blast_anim_2_loop]
        .byte $06,$94,$06,$84,$06,$74,$06,$64 ; 6144
        .byte $06,$74,$06,$84,$06,$74,$06,$64 ; 614C
        .byte $06,$74,$06,$84,$06,$94    ; 6154
        .byte $00,$00                    ; 615A  끝 기록
        .dbyt $60F4                      ; 615C  -> blast_wait_anim_0_loop
; [blast_anim_3]
        .byte $88,$01                    ; 615E  속성, 스프라이트 둘째 바이트
; [blast_anim_3_loop]
        .byte $06,$9C,$06,$8C,$06,$7C,$06,$6C ; 6160
        .byte $06,$7C,$06,$8C,$06,$7C,$06,$6C ; 6168
        .byte $06,$7C,$06,$8C,$06,$9C    ; 6170
        .byte $00,$00                    ; 6176  끝 기록
        .dbyt $60F4                      ; 6178  -> blast_wait_anim_0_loop

; 유형 $0C, 네 부분으로 된 문; 폭발로 이어진다(DA5F)
; [core0c_anims]
        .dbyt $6182                      ; 617A  -> core0c_anim_0  부분 0
        .dbyt $618D                      ; 617C  -> core0c_anim_1  부분 1
        .dbyt $6198                      ; 617E  -> core0c_anim_2  부분 2
        .dbyt $61A3                      ; 6180  -> core0c_anim_3  부분 3
; [core0c_anim_0]
        .byte $88,$03                    ; 6182  속성, 스프라이트 둘째 바이트
        .byte $01,$00,$18,$10            ; 6184
        .byte $00,$42,$01                ; 6188  끝 기록: 코드 바이트 01, 이벤트 02
        .dbyt $6104                      ; 618B  -> blast_anim_0_loop
; [core0c_anim_1]
        .byte $88,$03                    ; 618D  속성, 스프라이트 둘째 바이트
        .byte $01,$08,$18,$18            ; 618F
        .byte $00,$40,$01                ; 6193  끝 기록: 코드 바이트 01
        .dbyt $6128                      ; 6196  -> blast_anim_1_loop
; [core0c_anim_2]
        .byte $88,$03                    ; 6198  속성, 스프라이트 둘째 바이트
        .byte $01,$04,$18,$14            ; 619A
        .byte $00,$40,$01                ; 619E  끝 기록: 코드 바이트 01
        .dbyt $6144                      ; 61A1  -> blast_anim_2_loop
; [core0c_anim_3]
        .byte $88,$03                    ; 61A3  속성, 스프라이트 둘째 바이트
        .byte $01,$0C,$18,$1C            ; 61A5
        .byte $00,$40,$01                ; 61A9  끝 기록: 코드 바이트 01
        .dbyt $6160                      ; 61AC  -> blast_anim_3_loop

; 포 유형 $D, $1C 열림(DBBB)
; [gun_d_opening_anims]
        .dbyt $61B2                      ; 61AE  -> gun_d_opening_anim_0  부분 0
        .dbyt $61C6                      ; 61B0  -> gun_d_opening_anim_1  부분 1
; [gun_d_opening_anim_0]
        .byte $88,$02                    ; 61B2  속성, 스프라이트 둘째 바이트
        .byte $04,$34,$04,$30,$04,$2C    ; 61B4
        .byte $00,$01                    ; 61BA  끝 기록: 이벤트 01
        .dbyt $61BE                      ; 61BC  -> gun_d_opening_anim_0_part2
; [gun_d_opening_anim_0_part2]
        .byte $04,$28,$04,$24            ; 61BE
; [gun_d_opening_anim_0_part2_end]
        .byte $00,$80                    ; 61C2  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $61C2                      ; 61C4  -> gun_d_opening_anim_0_part2_end
; [gun_d_opening_anim_1]
        .byte $88,$01                    ; 61C6  속성, 스프라이트 둘째 바이트
        .byte $FF,$A0                    ; 61C8
; [gun_d_opening_anim_1_end]
        .byte $00,$00                    ; 61CA  끝 기록: 여기서 멈춤
        .dbyt $61CA                      ; 61CC  -> gun_d_opening_anim_1_end

; 포 유형 $D, $1C: 포신이 올라옴(DBD7)
; [gun_d_raise_anims]
        .dbyt $61D2                      ; 61CE  -> gun_d_raise_anim_0  부분 0
        .dbyt $61DA                      ; 61D0  -> gun_d_raise_anim_1  부분 1
; [gun_d_raise_anim_0]
        .byte $88,$02                    ; 61D2  속성, 스프라이트 둘째 바이트
        .byte $01,$24                    ; 61D4
; [gun_d_raise_anim_0_end]
        .byte $00,$00                    ; 61D6  끝 기록: 여기서 멈춤
        .dbyt $61D6                      ; 61D8  -> gun_d_raise_anim_0_end
; [gun_d_raise_anim_1]
        .byte $88,$02                    ; 61DA  속성, 스프라이트 둘째 바이트
        .byte $04,$20,$04,$1C,$04,$18,$04,$14 ; 61DC
        .byte $01,$00                    ; 61E4
; [gun_d_raise_anim_1_end]
        .byte $00,$01                    ; 61E6  끝 기록: 이벤트 01, 여기서 멈춤
        .dbyt $61E6                      ; 61E8  -> gun_d_raise_anim_1_end

; 포 유형 $D, $1C 의 포신(DC41). 인덱스: 방향 -3, 부분 2에만
; [gun_d_aim_anims]
        .dbyt $620A                      ; 61EA  -> gun_d_aim_anim_0  방향 0
        .dbyt $6214                      ; 61EC  -> gun_d_aim_anim_1  방향 1
        .dbyt $621E                      ; 61EE  -> gun_d_aim_anim_2  방향 2
        .dbyt $6228                      ; 61F0  -> gun_d_aim_anim_3  방향 3
        .dbyt $6232                      ; 61F2  -> gun_d_aim_anim_4  방향 4
        .dbyt $623C                      ; 61F4  -> gun_d_aim_anim_5  방향 5
        .dbyt $6246                      ; 61F6  -> gun_d_aim_anim_6  방향 6
        .dbyt $6250                      ; 61F8  -> gun_d_aim_anim_7  방향 7
        .dbyt $625A                      ; 61FA  -> gun_d_aim_anim_8  방향 8
        .dbyt $6264                      ; 61FC  -> gun_d_aim_anim_9  방향 9
        .dbyt $626E                      ; 61FE  -> gun_d_aim_anim_10  방향 A
        .dbyt $6278                      ; 6200  -> gun_d_aim_anim_11  방향 B
        .dbyt $6282                      ; 6202  -> gun_d_aim_anim_12  방향 C
        .dbyt $628C                      ; 6204  -> gun_d_aim_anim_13  방향 D
        .dbyt $6296                      ; 6206  -> gun_d_aim_anim_14  방향 E
        .dbyt $62A0                      ; 6208  -> gun_d_aim_anim_15  방향 F
; [gun_d_aim_anim_0]
        .byte $88,$02                    ; 620A  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_0_loop]
        .byte $01,$10,$04,$50            ; 620C
        .byte $00,$01                    ; 6210  끝 기록: 이벤트 01
        .dbyt $620C                      ; 6212  -> gun_d_aim_anim_0_loop
; [gun_d_aim_anim_1]
        .byte $A8,$02                    ; 6214  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_1_loop]
        .byte $01,$0C,$04,$4C            ; 6216
        .byte $00,$01                    ; 621A  끝 기록: 이벤트 01
        .dbyt $6216                      ; 621C  -> gun_d_aim_anim_1_loop
; [gun_d_aim_anim_2]
        .byte $A8,$02                    ; 621E  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_2_loop]
        .byte $01,$08,$04,$48            ; 6220
        .byte $00,$01                    ; 6224  끝 기록: 이벤트 01
        .dbyt $6220                      ; 6226  -> gun_d_aim_anim_2_loop
; [gun_d_aim_anim_3]
        .byte $A8,$02                    ; 6228  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_3_loop]
        .byte $01,$04,$04,$44            ; 622A
        .byte $00,$01                    ; 622E  끝 기록: 이벤트 01
        .dbyt $622A                      ; 6230  -> gun_d_aim_anim_3_loop
; [gun_d_aim_anim_4]
        .byte $A8,$02                    ; 6232  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_4_loop]
        .byte $01,$00,$04,$40            ; 6234
        .byte $00,$01                    ; 6238  끝 기록: 이벤트 01
        .dbyt $6234                      ; 623A  -> gun_d_aim_anim_4_loop
; [gun_d_aim_anim_5]
        .byte $B8,$02                    ; 623C  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_5_loop]
        .byte $01,$04,$04,$44            ; 623E
        .byte $00,$01                    ; 6242  끝 기록: 이벤트 01
        .dbyt $623E                      ; 6244  -> gun_d_aim_anim_5_loop
; [gun_d_aim_anim_6]
        .byte $B8,$02                    ; 6246  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_6_loop]
        .byte $01,$08,$04,$48            ; 6248
        .byte $00,$01                    ; 624C  끝 기록: 이벤트 01
        .dbyt $6248                      ; 624E  -> gun_d_aim_anim_6_loop
; [gun_d_aim_anim_7]
        .byte $B8,$02                    ; 6250  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_7_loop]
        .byte $01,$0C,$04,$4C            ; 6252
        .byte $00,$01                    ; 6256  끝 기록: 이벤트 01
        .dbyt $6252                      ; 6258  -> gun_d_aim_anim_7_loop
; [gun_d_aim_anim_8]
        .byte $98,$02                    ; 625A  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_8_loop]
        .byte $01,$10,$04,$50            ; 625C
        .byte $00,$01                    ; 6260  끝 기록: 이벤트 01
        .dbyt $625C                      ; 6262  -> gun_d_aim_anim_8_loop
; [gun_d_aim_anim_9]
        .byte $98,$02                    ; 6264  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_9_loop]
        .byte $01,$0C,$04,$4C            ; 6266
        .byte $00,$01                    ; 626A  끝 기록: 이벤트 01
        .dbyt $6266                      ; 626C  -> gun_d_aim_anim_9_loop
; [gun_d_aim_anim_10]
        .byte $98,$02                    ; 626E  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_10_loop]
        .byte $01,$08,$04,$48            ; 6270
        .byte $00,$01                    ; 6274  끝 기록: 이벤트 01
        .dbyt $6270                      ; 6276  -> gun_d_aim_anim_10_loop
; [gun_d_aim_anim_11]
        .byte $98,$02                    ; 6278  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_11_loop]
        .byte $01,$04,$04,$44            ; 627A
        .byte $00,$01                    ; 627E  끝 기록: 이벤트 01
        .dbyt $627A                      ; 6280  -> gun_d_aim_anim_11_loop
; [gun_d_aim_anim_12]
        .byte $88,$02                    ; 6282  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_12_loop]
        .byte $01,$00,$04,$40            ; 6284
        .byte $00,$01                    ; 6288  끝 기록: 이벤트 01
        .dbyt $6284                      ; 628A  -> gun_d_aim_anim_12_loop
; [gun_d_aim_anim_13]
        .byte $88,$02                    ; 628C  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_13_loop]
        .byte $01,$04,$04,$44            ; 628E
        .byte $00,$01                    ; 6292  끝 기록: 이벤트 01
        .dbyt $628E                      ; 6294  -> gun_d_aim_anim_13_loop
; [gun_d_aim_anim_14]
        .byte $88,$02                    ; 6296  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_14_loop]
        .byte $01,$08,$04,$48            ; 6298
        .byte $00,$01                    ; 629C  끝 기록: 이벤트 01
        .dbyt $6298                      ; 629E  -> gun_d_aim_anim_14_loop
; [gun_d_aim_anim_15]
        .byte $88,$02                    ; 62A0  속성, 스프라이트 둘째 바이트
; [gun_d_aim_anim_15_loop]
        .byte $01,$0C,$04,$4C            ; 62A2
        .byte $00,$01                    ; 62A6  끝 기록: 이벤트 01
        .dbyt $62A2                      ; 62A8  -> gun_d_aim_anim_15_loop

; 포 유형 $D, $1C 닫힘, 44 프레임(DC6C)
; [gun_d_closing_anims]
        .dbyt $62AE                      ; 62AA  -> gun_d_closing_anim_0  부분 0
        .dbyt $62C4                      ; 62AC  -> gun_d_closing_anim_1  부분 1
; [gun_d_closing_anim_0]
        .byte $88,$02                    ; 62AE  속성, 스프라이트 둘째 바이트
        .byte $18,$24,$04,$24,$04,$28    ; 62B0
        .byte $00,$01                    ; 62B6  끝 기록: 이벤트 01
        .dbyt $62BA                      ; 62B8  -> gun_d_closing_anim_0_part2
; [gun_d_closing_anim_0_part2]
        .byte $04,$2C,$04,$30,$04,$34    ; 62BA
; [gun_d_closing_anim_0_part2_end]
        .byte $00,$80                    ; 62C0  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $62C0                      ; 62C2  -> gun_d_closing_anim_0_part2_end
; [gun_d_closing_anim_1]
        .byte $88,$02                    ; 62C4  속성, 스프라이트 둘째 바이트
        .byte $04,$00,$04,$14,$04,$18,$04,$1C ; 62C6
        .byte $04,$20                    ; 62CE
        .byte $00,$40,$01                ; 62D0  끝 기록: 코드 바이트 01
        .dbyt $62D5                      ; 62D3  -> gun_d_closing_anim_1_part2
; [gun_d_closing_anim_1_part2]
        .byte $FF,$A0                    ; 62D5
; [gun_d_closing_anim_1_part2_end]
        .byte $00,$00                    ; 62D7  끝 기록: 여기서 멈춤
        .dbyt $62D7                      ; 62D9  -> gun_d_closing_anim_1_part2_end

; 포 유형 $E 열림(DCB9)
; [gun_e_opening_anims]
        .dbyt $62DF                      ; 62DB  -> gun_e_opening_anim_0  부분 0
        .dbyt $62F5                      ; 62DD  -> gun_e_opening_anim_1  부분 1
; [gun_e_opening_anim_0]
        .byte $88,$02                    ; 62DF  속성, 스프라이트 둘째 바이트
        .byte $04,$C0,$04,$C4,$04,$C8    ; 62E1
        .byte $00,$01                    ; 62E7  끝 기록: 이벤트 01
        .dbyt $62EB                      ; 62E9  -> gun_e_opening_anim_0_part2
; [gun_e_opening_anim_0_part2]
        .byte $04,$CC,$04,$D0,$01,$D4    ; 62EB
; [gun_e_opening_anim_0_part2_end]
        .byte $00,$00                    ; 62F1  끝 기록: 여기서 멈춤
        .dbyt $62F1                      ; 62F3  -> gun_e_opening_anim_0_part2_end
; [gun_e_opening_anim_1]
        .byte $88,$01                    ; 62F5  속성, 스프라이트 둘째 바이트
        .byte $14,$A0                    ; 62F7
        .byte $00,$40,$02                ; 62F9  끝 기록: 코드 바이트 02
        .dbyt $62FE                      ; 62FC  -> gun_e_opening_anim_1_part2
; [gun_e_opening_anim_1_part2]
        .byte $01,$D8                    ; 62FE
; [gun_e_opening_anim_1_part2_end]
        .byte $00,$80                    ; 6300  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $6300                      ; 6302  -> gun_e_opening_anim_1_part2_end

; 포 유형 $E 의 포신(DD4D). 인덱스: 방향 - $0C, 부분 2에만
; [gun_e_aim_anims]
        .dbyt $630A                      ; 6304  -> gun_e_aim_anim_0  방향 C
        .dbyt $6314                      ; 6306  -> gun_e_aim_anim_1  방향 D
        .dbyt $631E                      ; 6308  -> gun_e_aim_anim_2  방향 E
; [gun_e_aim_anim_0]
        .byte $88,$02                    ; 630A  속성, 스프라이트 둘째 바이트
; [gun_e_aim_anim_0_loop]
        .byte $01,$D8,$04,$F4            ; 630C
        .byte $00,$01                    ; 6310  끝 기록: 이벤트 01
        .dbyt $630C                      ; 6312  -> gun_e_aim_anim_0_loop
; [gun_e_aim_anim_1]
        .byte $88,$02                    ; 6314  속성, 스프라이트 둘째 바이트
; [gun_e_aim_anim_1_loop]
        .byte $01,$DC,$04,$F8            ; 6316
        .byte $00,$01                    ; 631A  끝 기록: 이벤트 01
        .dbyt $6316                      ; 631C  -> gun_e_aim_anim_1_loop
; [gun_e_aim_anim_2]
        .byte $88,$02                    ; 631E  속성, 스프라이트 둘째 바이트
; [gun_e_aim_anim_2_loop]
        .byte $01,$E0,$04,$FF            ; 6320
        .byte $00,$01                    ; 6324  끝 기록: 이벤트 01
        .dbyt $6320                      ; 6326  -> gun_e_aim_anim_2_loop

; 포 유형 $E 닫힘, 40 프레임(DD62)
; [gun_e_closing_anims]
        .dbyt $632C                      ; 6328  -> gun_e_closing_anim_0  부분 0
        .dbyt $6340                      ; 632A  -> gun_e_closing_anim_1  부분 1
; [gun_e_closing_anim_0]
        .byte $88,$02                    ; 632C  속성, 스프라이트 둘째 바이트
        .byte $18,$D0,$04,$CC,$04,$C8    ; 632E
        .byte $00,$01                    ; 6334  끝 기록: 이벤트 01
        .dbyt $6338                      ; 6336  -> gun_e_closing_anim_0_part2
; [gun_e_closing_anim_0_part2]
        .byte $04,$C4,$04,$C0            ; 6338
; [gun_e_closing_anim_0_part2_end]
        .byte $00,$80                    ; 633C  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $633C                      ; 633E  -> gun_e_closing_anim_0_part2_end
; [gun_e_closing_anim_1]
        .byte $88,$01                    ; 6340  속성, 스프라이트 둘째 바이트
        .byte $FF,$A0                    ; 6342
; [gun_e_closing_anim_1_end]
        .byte $00,$00                    ; 6344  끝 기록: 여기서 멈춤
        .dbyt $6344                      ; 6346  -> gun_e_closing_anim_1_end

; 마지막 미로 방: 색 순환 다섯 개(core_state_start, C8E6)
; 색 순환(C9AC 가 시작, CA00 이 진행). 스크립트: 색 번호(b0-4, b5 = 칩 2), 이어서 weapon_box_colors 와 같은 단계와 끝 기록.
; [core_room_cycles_list]
        .dbyt $6352                      ; 6348  -> core_room_cycles_0  색 30, 칩 1
        .dbyt $6369                      ; 634A  -> core_room_cycles_1  색 28, 칩 1
        .dbyt $6380                      ; 634C  -> core_room_cycles_2  색 27, 칩 1
        .dbyt $6397                      ; 634E  -> core_room_cycles_3  색 26, 칩 1
        .dbyt $63AE                      ; 6350  -> core_room_cycles_4  색 25, 칩 1
; [core_room_cycles_0]
        .byte $1E                        ; 6352  색 30, 칩 1
; [core_room_cycles_0_loop]
        .byte $03,$4A,$4D,$03,$5A,$4D,$03,$4A,$4D ; 6353
        .byte $03,$4A,$4D,$03,$5A,$4D,$03,$4A,$4D ; 635C
        .byte $00,$00                    ; 6365  끝 기록
        .dbyt $6353                      ; 6367  -> core_room_cycles_0_loop
; [core_room_cycles_1]
        .byte $1C                        ; 6369  색 28, 칩 1
; [core_room_cycles_1_loop]
        .byte $03,$12,$BA,$03,$3E,$BA,$03,$2D,$50 ; 636A
        .byte $03,$43,$17,$03,$3E,$BA,$03,$2D,$50 ; 6373
        .byte $00,$00                    ; 637C  끝 기록
        .dbyt $636A                      ; 637E  -> core_room_cycles_1_loop
; [core_room_cycles_2]
        .byte $1B                        ; 6380  색 27, 칩 1
; [core_room_cycles_2_loop]
        .byte $03,$5F,$3A,$03,$57,$18,$03,$4D,$D1 ; 6381
        .byte $03,$56,$F8,$03,$5F,$3A,$03,$57,$18 ; 638A
        .byte $00,$00                    ; 6393  끝 기록
        .dbyt $6381                      ; 6395  -> core_room_cycles_2_loop
; [core_room_cycles_3]
        .byte $1A                        ; 6397  색 26, 칩 1
; [core_room_cycles_3_loop]
        .byte $03,$16,$55,$03,$2E,$31,$03,$41,$08 ; 6398
        .byte $03,$3A,$4C,$03,$16,$55,$03,$2E,$31 ; 63A1
        .byte $00,$00                    ; 63AA  끝 기록
        .dbyt $6398                      ; 63AC  -> core_room_cycles_3_loop
; [core_room_cycles_4]
        .byte $19                        ; 63AE  색 25, 칩 1
; [core_room_cycles_4_loop]
        .byte $03,$2D,$D3,$03,$47,$D3,$03,$2D,$CD ; 63AF
        .byte $03,$3D,$CB,$03,$2D,$D3,$03,$47,$D3 ; 63B8
        .byte $00,$00                    ; 63C1  끝 기록
        .dbyt $63AF                      ; 63C3  -> core_room_cycles_4_loop

; 스테이지 1, 4, 통로: 색 순환 하나(base_color_anim, CC88)
; [base_cycles_list]
        .dbyt $63C7                      ; 63C5  -> base_cycles_0  색 24, 칩 2
; [base_cycles_0]
        .byte $38                        ; 63C7  색 24, 칩 2
; [base_cycles_0_loop]
        .byte $03,$00,$01,$03,$00,$04,$03,$00,$08 ; 63C8
        .byte $03,$00,$0C,$03,$00,$10,$03,$00,$14 ; 63D1
        .byte $03,$00,$18,$03,$00,$1C,$03,$00,$1F ; 63DA
        .byte $03,$00,$1C,$03,$00,$18,$03,$00,$14 ; 63E3
        .byte $03,$00,$10,$03,$00,$0C,$03,$00,$08 ; 63EC
        .byte $03,$00,$04                ; 63F5
        .byte $00,$00                    ; 63F8  끝 기록
        .dbyt $63C8                      ; 63FA  -> base_cycles_0_loop

; 닫힌 무기 상자: 색 순환(D52B)
; 색 스크립트(enemy_color_start D20B 가 시작, enemy_color_step D244 가 진행): 색 번호, 이어서 지속 시간, 색(xBGR 555, 상위 바이트 먼저)으로 된 단계들.
; 지속 시간 0 = 끝 기록: 0, script_event 에 줄 플래그, 다음 단계의 포인터.
; [weapon_box_colors]
        .byte $08                        ; 63FC  색 8, 칩 1
; [weapon_box_colors_loop]
        .byte $03,$01,$40,$03,$01,$E0,$03,$02,$40 ; 63FD
        .byte $03,$02,$C0,$03,$3B,$6F,$03,$53,$F6 ; 6406
        .byte $03,$3B,$6F,$03,$02,$C0,$03,$02,$40 ; 640F
        .byte $03,$01,$E0                ; 6418
        .byte $00,$00                    ; 641B  끝 기록
        .dbyt $63FD                      ; 641D  -> weapon_box_colors_loop

; 유형 8: 빛남, 10 단계(D874)
; [blast_colors]
        .byte $08                        ; 641F  색 8, 칩 1
; [blast_colors_loop]
        .byte $03,$00,$0A,$03,$00,$0F,$03,$00,$12 ; 6420
        .byte $03,$00,$16,$03,$39,$FB,$03,$52,$DF ; 6429
        .byte $03,$39,$FB,$03,$00,$16,$03,$00,$12 ; 6432
        .byte $03,$00,$0F                ; 643B
        .byte $00,$00                    ; 643E  끝 기록
        .dbyt $6420                      ; 6440  -> blast_colors_loop

; 유형 $18, $C: 느린 맥동(D967 DA67)
; [core_pulse_colors]
        .byte $08                        ; 6442  색 8, 칩 1
        .byte $03,$00,$00                ; 6443
; [core_pulse_colors_step1]
        .byte $06,$2C,$00,$06,$34,$00    ; 6446
        .byte $00,$01                    ; 644C  끝 기록: 이벤트 01
        .dbyt $6450                      ; 644E  -> core_pulse_colors_part2
; [core_pulse_colors_part2]
        .byte $06,$44,$00,$06,$4C,$00    ; 6450
; [core_pulse_colors_part2_step2]
        .byte $06,$44,$00,$06,$34,$00,$06,$2C,$00 ; 6456
        .byte $00,$00                    ; 645F  끝 기록
        .dbyt $6446                      ; 6461  -> core_pulse_colors_step1

; 유형 $18, $C 가 맞음: 번쩍인 뒤 다시 맥동으로(D9BE DACB)
; [core_hit_colors]
        .byte $08                        ; 6463  색 8, 칩 1
        .byte $03,$02,$5F,$03,$4C,$00,$03,$02,$5F ; 6464
        .byte $03,$4C,$00,$03,$02,$5F,$03,$4C,$00 ; 646D
        .byte $00,$00                    ; 6476  끝 기록
        .dbyt $6456                      ; 6478  -> core_pulse_colors_part2_step2

; 유형 $18, $C, 약해짐: 더 빠른 맥동(D9C7 DAD4)
; [core_weak_colors]
        .byte $08                        ; 647A  색 8, 칩 1
; [core_weak_colors_loop]
        .byte $04,$00,$0B,$04,$00,$0E    ; 647B
        .byte $00,$01                    ; 6481  끝 기록: 이벤트 01
        .dbyt $6485                      ; 6483  -> core_weak_colors_part2
; [core_weak_colors_part2]
        .byte $04,$00,$14,$04,$00,$1E,$04,$01,$BF ; 6485
        .byte $04,$02,$5F,$04,$02,$DF,$04,$03,$5F ; 648E
        .byte $04,$02,$DF,$04,$02,$5F,$04,$01,$BF ; 6497
        .byte $04,$00,$1E,$04,$00,$14,$04,$00,$0E ; 64A0
        .byte $00,$00                    ; 64A9  끝 기록
        .dbyt $647B                      ; 64AB  -> core_weak_colors_loop

; 유형 $18, $C 파괴됨: 한 가지 색, 끝 기록 없는 지속 시간 FF(D9F7 DB07)
; [core_dead_color]
        .byte $08                        ; 64AD  색 8, 칩 1
        .byte $FF,$00,$1F                ; 64AE

; 포 유형 $E: 고정된 한 가지 색(DCBF)
; [gun_e_color]
        .byte $08                        ; 64B1  색 8, 칩 1
        .byte $00,$2A,$29                ; 64B2  바뀌지 않음

; 적의 죽음, F461 표의 종류 4(D13C에서 읽음): 유형 $10
; [enemy_death_4_anims]
        .dbyt $64B7                      ; 64B5  -> enemy_death_4_anim  한 부분
; [enemy_death_4_anim]
        .byte $C8,$00                    ; 64B7  속성, 스프라이트 둘째 바이트
        .byte $04,$00,$04,$04,$04,$08,$04,$0C ; 64B9
        .byte $04,$10,$04,$14,$04,$18,$04,$1C ; 64C1
        .byte $04,$20                    ; 64C9
; [enemy_death_4_anim_end]
        .byte $00,$80                    ; 64CB  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $64CB                      ; 64CD  -> enemy_death_4_anim_end

; 적의 죽음, F461 표의 종류 5(D13C에서 읽음): 유형 $13
; [enemy_death_5_anims]
        .dbyt $64D3                      ; 64CF  -> enemy_death_5_anim_0  부분 0
        .dbyt $6503                      ; 64D1  -> enemy_death_2_anim_1  부분 1
; [enemy_death_5_anim_0]
        .byte $C8,$00                    ; 64D3  속성, 스프라이트 둘째 바이트
        .byte $1D,$40                    ; 64D5
; [enemy_death_5_anim_0_step1]
        .byte $08,$34,$08,$38,$08,$3C,$08,$38 ; 64D7
        .byte $00,$00                    ; 64DF  끝 기록
        .dbyt $64D7                      ; 64E1  -> enemy_death_5_anim_0_step1

; 적의 죽음, F461 표의 종류 2(D13C에서 읽음): 유형 $E
; [enemy_death_2_anims]
        .dbyt $64E7                      ; 64E3  -> enemy_death_2_anim_0  부분 0
        .dbyt $6503                      ; 64E5  -> enemy_death_2_anim_1  부분 1
; [enemy_death_2_anim_0]
        .byte $88,$02                    ; 64E7  속성, 스프라이트 둘째 바이트
        .byte $1D,$D0                    ; 64E9
        .byte $00,$60,$00,$C8            ; 64EB  끝 기록: 코드 바이트 00, 속성 C8
        .dbyt $64F1                      ; 64EF  -> enemy_death_2_anim_0_part2
; [enemy_death_2_anim_0_part2]
        .byte $08,$6C,$08,$70,$08,$74,$08,$78 ; 64F1
        .byte $08,$7C,$08,$80,$08,$84    ; 64F9
        .byte $00,$00                    ; 64FF  끝 기록
        .dbyt $64F1                      ; 6501  -> enemy_death_2_anim_0_part2
; [enemy_death_2_anim_1]
        .byte $88,$02                    ; 6503  속성, 스프라이트 둘째 바이트
        .byte $06,$54,$06,$70,$06,$74,$06,$78 ; 6505
        .byte $06,$7C,$06,$78,$06,$74,$06,$70 ; 650D
        .byte $06,$74,$06,$78,$06,$7C,$06,$78 ; 6515
        .byte $06,$74,$06,$70,$06,$54    ; 651D
        .byte $00,$40,$01                ; 6523  끝 기록: 코드 바이트 01
        .dbyt $6528                      ; 6526  -> enemy_death_2_anim_1_part2
; [enemy_death_2_anim_1_part2]
        .byte $FF,$A0                    ; 6528
; [enemy_death_2_anim_1_part2_end]
        .byte $00,$00                    ; 652A  끝 기록: 여기서 멈춤
        .dbyt $652A                      ; 652C  -> enemy_death_2_anim_1_part2_end

; 네 부분으로 된 폭발, 유형 $21, $2C, $3A-$3C (E88E EAD7)
; [blast_4part_anims]
        .dbyt $6536                      ; 652E  -> blast_4part_anim_0  부분 0
        .dbyt $6556                      ; 6530  -> blast_4part_anim_1  부분 1
        .dbyt $6576                      ; 6532  -> blast_4part_anim_2  부분 2
        .dbyt $6596                      ; 6534  -> blast_4part_anim_3  부분 3
; [blast_4part_anim_0]
        .byte $88,$01                    ; 6536  속성, 스프라이트 둘째 바이트
        .byte $06,$90,$06,$80,$06,$70    ; 6538
        .byte $00,$01                    ; 653E  끝 기록: 이벤트 01
        .dbyt $6542                      ; 6540  -> blast_4part_anim_0_part2
; [blast_4part_anim_0_part2]
        .byte $06,$60,$06,$70,$06,$80,$06,$70 ; 6542
        .byte $06,$60,$06,$70,$06,$80,$06,$90 ; 654A
; [blast_4part_anim_0_part2_end]
        .byte $00,$80                    ; 6552  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $6552                      ; 6554  -> blast_4part_anim_0_part2_end
; [blast_4part_anim_1]
        .byte $88,$01                    ; 6556  속성, 스프라이트 둘째 바이트
        .byte $06,$98,$06,$88,$06,$78    ; 6558
        .byte $00,$00                    ; 655E  끝 기록
        .dbyt $6562                      ; 6560  -> blast_4part_anim_1_part2
; [blast_4part_anim_1_part2]
        .byte $06,$68,$06,$78,$06,$88,$06,$78 ; 6562
        .byte $06,$68,$06,$78,$06,$88,$06,$98 ; 656A
; [blast_4part_anim_1_part2_end]
        .byte $00,$00                    ; 6572  끝 기록: 여기서 멈춤
        .dbyt $6572                      ; 6574  -> blast_4part_anim_1_part2_end
; [blast_4part_anim_2]
        .byte $88,$01                    ; 6576  속성, 스프라이트 둘째 바이트
        .byte $06,$94,$06,$84,$06,$74    ; 6578
        .byte $00,$00                    ; 657E  끝 기록
        .dbyt $6582                      ; 6580  -> blast_4part_anim_2_part2
; [blast_4part_anim_2_part2]
        .byte $06,$64,$06,$74,$06,$84,$06,$74 ; 6582
        .byte $06,$64,$06,$74,$06,$84,$06,$94 ; 658A
; [blast_4part_anim_2_part2_end]
        .byte $00,$00                    ; 6592  끝 기록: 여기서 멈춤
        .dbyt $6592                      ; 6594  -> blast_4part_anim_2_part2_end
; [blast_4part_anim_3]
        .byte $88,$01                    ; 6596  속성, 스프라이트 둘째 바이트
        .byte $06,$9C,$06,$8C,$06,$7C    ; 6598
        .byte $00,$00                    ; 659E  끝 기록
        .dbyt $65A2                      ; 65A0  -> blast_4part_anim_3_part2
; [blast_4part_anim_3_part2]
        .byte $06,$6C,$06,$7C,$06,$8C,$06,$7C ; 65A2
        .byte $06,$6C,$06,$7C,$06,$8C,$06,$9C ; 65AA
; [blast_4part_anim_3_part2_end]
        .byte $00,$00                    ; 65B2  끝 기록: 여기서 멈춤
        .dbyt $65B2                      ; 65B4  -> blast_4part_anim_3_part2_end

; 적의 죽음, F461 표의 종류 6(D13C에서 읽음): 유형 $34
; [enemy_death_6_anims]
        .dbyt $65CA                      ; 65B6  -> enemy_death_6_anim_0  부분 0
        .dbyt $65E6                      ; 65B8  -> enemy_death_6_anim_1  부분 1
        .dbyt $6602                      ; 65BA  -> enemy_death_6_anim_2  부분 2
        .dbyt $661E                      ; 65BC  -> enemy_death_6_anim_3  부분 3

; 적의 죽음, F461 표의 종류 8(D13C에서 읽음): 유형 $20
; [enemy_death_8_anims]
        .dbyt $663A                      ; 65BE  -> enemy_death_8_anim_0  부분 0
        .dbyt $65CA                      ; 65C0  -> enemy_death_6_anim_0  부분 1
        .dbyt $65E6                      ; 65C2  -> enemy_death_6_anim_1  부분 2
        .dbyt $663A                      ; 65C4  -> enemy_death_8_anim_0  부분 3
        .dbyt $6602                      ; 65C6  -> enemy_death_6_anim_2  부분 4
        .dbyt $661E                      ; 65C8  -> enemy_death_6_anim_3  부분 5
; [enemy_death_6_anim_0]
        .byte $88,$01                    ; 65CA  속성, 스프라이트 둘째 바이트
        .byte $06,$90,$06,$80,$06,$70,$06,$60 ; 65CC
        .byte $06,$70,$06,$80,$06,$70,$06,$60 ; 65D4
        .byte $06,$70,$06,$80,$06,$90    ; 65DC
; [enemy_death_6_anim_0_end]
        .byte $00,$80                    ; 65E2  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $65E2                      ; 65E4  -> enemy_death_6_anim_0_end
; [enemy_death_6_anim_1]
        .byte $88,$01                    ; 65E6  속성, 스프라이트 둘째 바이트
        .byte $06,$98,$06,$88,$06,$78,$06,$68 ; 65E8
        .byte $06,$78,$06,$88,$06,$78,$06,$68 ; 65F0
        .byte $06,$78,$06,$88,$06,$98    ; 65F8
; [enemy_death_6_anim_1_end]
        .byte $00,$00                    ; 65FE  끝 기록: 여기서 멈춤
        .dbyt $65FE                      ; 6600  -> enemy_death_6_anim_1_end
; [enemy_death_6_anim_2]
        .byte $88,$01                    ; 6602  속성, 스프라이트 둘째 바이트
        .byte $06,$94,$06,$84,$06,$74,$06,$64 ; 6604
        .byte $06,$74,$06,$84,$06,$74,$06,$64 ; 660C
        .byte $06,$74,$06,$84,$06,$94    ; 6614
; [enemy_death_6_anim_2_end]
        .byte $00,$00                    ; 661A  끝 기록: 여기서 멈춤
        .dbyt $661A                      ; 661C  -> enemy_death_6_anim_2_end
; [enemy_death_6_anim_3]
        .byte $88,$01                    ; 661E  속성, 스프라이트 둘째 바이트
        .byte $06,$9C,$06,$8C,$06,$7C,$06,$6C ; 6620
        .byte $06,$7C,$06,$8C,$06,$7C,$06,$6C ; 6628
        .byte $06,$7C,$06,$8C,$06,$9C    ; 6630
; [enemy_death_6_anim_3_end]
        .byte $00,$00                    ; 6636  끝 기록: 여기서 멈춤
        .dbyt $6636                      ; 6638  -> enemy_death_6_anim_3_end
; [enemy_death_8_anim_0]
        .byte $88,$01                    ; 663A  속성, 스프라이트 둘째 바이트
        .byte $00,$A0                    ; 663C  바뀌지 않음

; 적의 죽음, F461 표의 종류 9(D13C에서 읽음): 유형 $27
; [enemy_death_9_anims]
        .dbyt $6640                      ; 663E  -> enemy_death_9_anim  한 부분
; [enemy_death_9_anim]
        .byte $C8,$02                    ; 6640  속성, 스프라이트 둘째 바이트
        .byte $06,$1C,$06,$20,$06,$24    ; 6642
        .byte $00,$01                    ; 6648  끝 기록: 이벤트 01
        .dbyt $664C                      ; 664A  -> enemy_death_9_anim_part2
; [enemy_death_9_anim_part2]
        .byte $06,$28,$06,$24,$06,$20,$06,$24 ; 664C
        .byte $06,$28,$06,$2C,$06,$30,$06,$34 ; 6654
        .byte $06,$1C                    ; 665C
; [enemy_death_9_anim_part2_end]
        .byte $00,$80                    ; 665E  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $665E                      ; 6660  -> enemy_death_9_anim_part2_end

; 적의 죽음, F461 표의 종류 10 (D13C 에서 읽음): 쓰는 유형을 찾지 못함
; [enemy_death_10_anims]
        .dbyt $6664                      ; 6662  -> enemy_death_10_anim  한 부분
; [enemy_death_10_anim]
        .byte $C8,$02                    ; 6664  속성, 스프라이트 둘째 바이트
        .byte $06,$1C,$06,$20,$06,$24,$06,$28 ; 6666
        .byte $06,$24,$06,$20,$06,$24,$06,$28 ; 666E
        .byte $06,$2C,$06,$30,$06,$34,$06,$1C ; 6676
; [enemy_death_10_anim_end]
        .byte $00,$80                    ; 667E  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $667E                      ; 6680  -> enemy_death_10_anim_end

; 적의 죽음, F461 표의 종류 11 (D13C 에서 읽음): 유형 $0, $1E, $1F, $2E, $36, $37, $40
; [enemy_death_11_anims]
        .dbyt $6684                      ; 6682  -> enemy_death_11_anim  한 부분
; [enemy_death_11_anim]
        .byte $88,$00                    ; 6684  속성, 스프라이트 둘째 바이트
        .byte $04,$E8,$04,$EC,$04,$F0,$04,$F4 ; 6686
        .byte $04,$F8,$04,$FC            ; 668E
; [enemy_death_11_anim_end]
        .byte $00,$80                    ; 6692  끝 기록: 이벤트: 끝남, 여기서 멈춤
        .dbyt $6692                      ; 6694  -> enemy_death_11_anim_end

; bankB_enemy_anims2 - 시작 주소 $6696, 뱅크 B
; 배치형 적의 애니메이션 스크립트 2.

; 유형 $1B (E3BC)
; [sway_1b_anims]
        .dbyt $6698                      ; 6696  -> sway_1b_anim  한 부분
; [sway_1b_anim]
        .byte $C8,$01                    ; 6698  속성, 스프라이트 둘째 바이트
; [sway_1b_anim_loop]
        .byte $10,$68,$10,$6C,$10,$70,$10,$6C ; 669A
        .byte $00,$00                    ; 66A2  끝 기록
        .dbyt $669A                      ; 66A4  -> sway_1b_anim_loop

; 유형 $1A (E3E7)
; [dropper_1a_anims]
        .dbyt $66A8                      ; 66A6  -> dropper_1a_anim  한 부분
; [dropper_1a_anim]
        .byte $88,$02                    ; 66A8  속성, 스프라이트 둘째 바이트
        .byte $00,$BC                    ; 66AA  바뀌지 않음

; 유형 $1F, 매달림(E434)
; [bouncer_1f_hang_anims]
        .dbyt $66AE                      ; 66AC  -> bouncer_1f_hang_anim  한 부분
; [bouncer_1f_hang_anim]
        .byte $88,$01                    ; 66AE  속성, 스프라이트 둘째 바이트
; [bouncer_1f_hang_anim_loop]
        .byte $08,$F8,$08,$FC            ; 66B0
        .byte $00,$00                    ; 66B4  끝 기록
        .dbyt $66B0                      ; 66B6  -> bouncer_1f_hang_anim_loop

; 유형 $1F, 구름(E463)
; [bouncer_1f_roll_anims]
        .dbyt $66BA                      ; 66B8  -> bouncer_1f_roll_anim  한 부분
; [bouncer_1f_roll_anim]
        .byte $C8,$00                    ; 66BA  속성, 스프라이트 둘째 바이트
; [bouncer_1f_roll_anim_loop]
        .byte $04,$20,$04,$24,$04,$28,$04,$2C ; 66BC
        .byte $00,$00                    ; 66C4  끝 기록
        .dbyt $66BC                      ; 66C6  -> bouncer_1f_roll_anim_loop

; 유형 $2E (E7D4)
; [homing_2e_anims]
        .dbyt $66CA                      ; 66C8  -> homing_2e_anim  한 부분
; [homing_2e_anim]
        .byte $80,$01                    ; 66CA  속성, 스프라이트 둘째 바이트
; [homing_2e_anim_loop]
        .byte $04,$42,$04,$4C,$04,$4D,$04,$4E ; 66CC
        .byte $04,$4F,$04,$7E,$04,$7F,$04,$C0 ; 66D4
        .byte $04,$C1,$04,$C2,$04,$C3,$04,$D4 ; 66DC
        .byte $00,$00                    ; 66E4  끝 기록
        .dbyt $66CC                      ; 66E6  -> homing_2e_anim_loop

; 유형 $2E, 따라감(E857)
; [homing_2e_fast_anims]
        .dbyt $66EA                      ; 66E8  -> homing_2e_fast_anim  한 부분
; [homing_2e_fast_anim]
        .byte $80,$01                    ; 66EA  속성, 스프라이트 둘째 바이트
; [homing_2e_fast_anim_loop]
        .byte $02,$42,$02,$4D,$02,$4E,$02,$7E ; 66EC
        .byte $02,$7F,$02,$C1,$02,$C2,$02,$D4 ; 66F4
        .byte $00,$00                    ; 66FC  끝 기록
        .dbyt $66EC                      ; 66FE  -> homing_2e_fast_anim_loop

; 유형 $40 (E7BC)
; [homing_40_anims]
        .dbyt $6702                      ; 6700  -> homing_40_anim  한 부분
; [homing_40_anim]
        .byte $80,$01                    ; 6702  속성, 스프라이트 둘째 바이트
        .byte $08,$DA,$08,$D9,$08,$D8,$08,$D7 ; 6704
        .byte $08,$D6                    ; 670C
; [homing_40_anim_step5]
        .byte $08,$D5,$08,$D6,$08,$D7,$08,$D8 ; 670E
        .byte $08,$D7,$08,$D6            ; 6716
        .byte $00,$00                    ; 671A  끝 기록
        .dbyt $670E                      ; 671C  -> homing_40_anim_step5

; 유형 $40, 따라감(E860)
; [homing_40_fast_anims]
        .dbyt $6720                      ; 671E  -> homing_40_fast_anim  한 부분
; [homing_40_fast_anim]
        .byte $80,$01                    ; 6720  속성, 스프라이트 둘째 바이트
; [homing_40_fast_anim_loop]
        .byte $04,$D5,$04,$D6,$04,$D7,$04,$D8 ; 6722
        .byte $04,$D7,$04,$D6            ; 672A
        .byte $00,$00                    ; 672E  끝 기록
        .dbyt $6722                      ; 6730  -> homing_40_fast_anim_loop

; 유형 $30-$33 (E908). 인덱스: 유형 - $30
; [emitter_anims]
        .dbyt $673A                      ; 6732  -> emitter_anim_0  유형 30
        .dbyt $673A                      ; 6734  -> emitter_anim_0  유형 31
        .dbyt $673A                      ; 6736  -> emitter_anim_0  유형 32
        .dbyt $673A                      ; 6738  -> emitter_anim_0  유형 33
; [emitter_anim_0]
        .byte $C0,$02                    ; 673A  속성, 스프라이트 둘째 바이트
; [emitter_anim_0_loop]
        .byte $06,$C4,$06,$C5,$06,$C6,$06,$C7 ; 673C
        .byte $06,$C8,$06,$C9            ; 6744
        .byte $00,$00                    ; 6748  끝 기록
        .dbyt $673C                      ; 674A  -> emitter_anim_0_loop

; 유형 $3D-$3F, 정지한 두 부분(E9EE)
; [press_3d_anims]
        .dbyt $6750                      ; 674C  -> press_3d_anim_0  부분 0
        .dbyt $6754                      ; 674E  -> press_3d_anim_1  부분 1
; [press_3d_anim_0]
        .byte $80,$00                    ; 6750  속성, 스프라이트 둘째 바이트
        .byte $00,$8E                    ; 6752  바뀌지 않음
; [press_3d_anim_1]
        .byte $80,$00                    ; 6754  속성, 스프라이트 둘째 바이트
        .byte $00,$8F                    ; 6756  바뀌지 않음

; 유형 $3A, 네 부분으로 된 보스(EA2C)
; [boss_3a_anims]
        .dbyt $6760                      ; 6758  -> boss_3a_anim_0  부분 0
        .dbyt $676E                      ; 675A  -> boss_3a_anim_1  부분 1
        .dbyt $6778                      ; 675C  -> boss_3a_anim_2  부분 2
        .dbyt $6782                      ; 675E  -> boss_3a_anim_3  부분 3
; [boss_3a_anim_0]
        .byte $C8,$03                    ; 6760  속성, 스프라이트 둘째 바이트
; [boss_3a_anim_0_loop]
        .byte $01,$90                    ; 6762
        .byte $00,$01                    ; 6764  끝 기록: 이벤트 01
        .dbyt $6768                      ; 6766  -> boss_3a_anim_0_part2
; [boss_3a_anim_0_part2]
        .byte $01,$A0                    ; 6768
        .byte $00,$01                    ; 676A  끝 기록: 이벤트 01
        .dbyt $6762                      ; 676C  -> boss_3a_anim_0_loop
; [boss_3a_anim_1]
        .byte $C8,$03                    ; 676E  속성, 스프라이트 둘째 바이트
; [boss_3a_anim_1_loop]
        .byte $01,$98,$01,$A8            ; 6770
        .byte $00,$00                    ; 6774  끝 기록
        .dbyt $6770                      ; 6776  -> boss_3a_anim_1_loop
; [boss_3a_anim_2]
        .byte $C8,$03                    ; 6778  속성, 스프라이트 둘째 바이트
; [boss_3a_anim_2_loop]
        .byte $01,$94,$01,$A4            ; 677A
        .byte $00,$00                    ; 677E  끝 기록
        .dbyt $677A                      ; 6780  -> boss_3a_anim_2_loop
; [boss_3a_anim_3]
        .byte $C8,$03                    ; 6782  속성, 스프라이트 둘째 바이트
; [boss_3a_anim_3_loop]
        .byte $01,$9C,$01,$AC            ; 6784
        .byte $00,$00                    ; 6788  끝 기록
        .dbyt $6784                      ; 678A  -> boss_3a_anim_3_loop

; 유형 $34, 네 부분으로 된 보스(ED92)
; [boss_34_anims]
        .dbyt $6794                      ; 678C  -> boss_34_anim_0  부분 0
        .dbyt $67A2                      ; 678E  -> boss_34_anim_1  부분 1
        .dbyt $67B0                      ; 6790  -> boss_34_anim_2  부분 2
        .dbyt $67BE                      ; 6792  -> boss_34_anim_3  부분 3
; [boss_34_anim_0]
        .byte $C8,$03                    ; 6794  속성, 스프라이트 둘째 바이트
; [boss_34_anim_0_loop]
        .byte $01,$6C                    ; 6796
        .byte $00,$01                    ; 6798  끝 기록: 이벤트 01
        .dbyt $679C                      ; 679A  -> boss_34_anim_0_part2
; [boss_34_anim_0_part2]
        .byte $01,$80                    ; 679C
        .byte $00,$01                    ; 679E  끝 기록: 이벤트 01
        .dbyt $6796                      ; 67A0  -> boss_34_anim_0_loop
; [boss_34_anim_1]
        .byte $C8,$03                    ; 67A2  속성, 스프라이트 둘째 바이트
; [boss_34_anim_1_loop]
        .byte $01,$74                    ; 67A4
        .byte $00,$00                    ; 67A6  끝 기록
        .dbyt $67AA                      ; 67A8  -> boss_34_anim_1_part2
; [boss_34_anim_1_part2]
        .byte $01,$88                    ; 67AA
        .byte $00,$00                    ; 67AC  끝 기록
        .dbyt $67A4                      ; 67AE  -> boss_34_anim_1_loop
; [boss_34_anim_2]
        .byte $C8,$03                    ; 67B0  속성, 스프라이트 둘째 바이트
; [boss_34_anim_2_loop]
        .byte $01,$70                    ; 67B2
        .byte $00,$00                    ; 67B4  끝 기록
        .dbyt $67B8                      ; 67B6  -> boss_34_anim_2_part2
; [boss_34_anim_2_part2]
        .byte $01,$84                    ; 67B8
        .byte $00,$00                    ; 67BA  끝 기록
        .dbyt $67B2                      ; 67BC  -> boss_34_anim_2_loop
; [boss_34_anim_3]
        .byte $C8,$03                    ; 67BE  속성, 스프라이트 둘째 바이트
; [boss_34_anim_3_loop]
        .byte $01,$78                    ; 67C0
        .byte $00,$00                    ; 67C2  끝 기록
        .dbyt $67C6                      ; 67C4  -> boss_34_anim_3_part2
; [boss_34_anim_3_part2]
        .byte $01,$8C                    ; 67C6
        .byte $00,$00                    ; 67C8  끝 기록
        .dbyt $67C0                      ; 67CA  -> boss_34_anim_3_loop

; 유형 $2D, 보스(E60F)
; [boss_2d_anims]
        .dbyt $67CE                      ; 67CC  -> boss_2d_anim  한 부분
; [boss_2d_anim]
        .byte $88,$01                    ; 67CE  속성, 스프라이트 둘째 바이트
        .byte $30,$A0                    ; 67D0
        .byte $00,$60,$03,$C8            ; 67D2  끝 기록: 코드 바이트 03, 속성 C8
        .dbyt $67D8                      ; 67D6  -> boss_2d_anim_part2
; [boss_2d_anim_part2]
        .byte $0E,$F4,$0E,$F0,$0E,$EC,$0E,$E0 ; 67D8
        .byte $00,$01                    ; 67E0  끝 기록: 이벤트 01
        .dbyt $67E4                      ; 67E2  -> boss_2d_hit_anim_part2
; [boss_2d_hit_anim_part2]
        .byte $08,$E0,$08,$E4,$08,$E8,$08,$E4 ; 67E4
        .byte $00,$00                    ; 67EC  끝 기록
        .dbyt $67E4                      ; 67EE  -> boss_2d_hit_anim_part2

; 유형 $2D이 맞음(E694)
; [boss_2d_hit_anims]
        .dbyt $67F2                      ; 67F0  -> boss_2d_hit_anim  한 부분
; [boss_2d_hit_anim]
        .byte $C8,$03                    ; 67F2  속성, 스프라이트 둘째 바이트
        .byte $04,$D0,$04,$D4,$04,$D8,$08,$DC ; 67F4
        .byte $04,$D8,$04,$D4,$04,$D0,$04,$D4 ; 67FC
        .byte $04,$D8,$08,$DC,$04,$D8,$04,$D4 ; 6804
        .byte $04,$D0                    ; 680C
        .byte $00,$00                    ; 680E  끝 기록
        .dbyt $67E4                      ; 6810  -> boss_2d_hit_anim_part2

; 유형 $2D, 손상됨(E69A)
; [boss_2d_damaged_anims]
        .dbyt $6814                      ; 6812  -> boss_2d_damaged_anim  한 부분
; [boss_2d_damaged_anim]
        .byte $C8,$03                    ; 6814  속성, 스프라이트 둘째 바이트
; [boss_2d_damaged_anim_loop]
        .byte $06,$D0,$06,$D4,$06,$D8,$06,$DC ; 6816
        .byte $06,$D8,$06,$D4            ; 681E
        .byte $00,$00                    ; 6822  끝 기록
        .dbyt $6816                      ; 6824  -> boss_2d_damaged_anim_loop

; 무기 아이템, 유형 $24, 나타난 뒤 구르는 스크립트로 이어짐(D749). 인덱스: 변형 +$16
; [item24_appear_anims]
        .dbyt $683E                      ; 6826  -> item24_appear_anim_0  변형 0
        .dbyt $6869                      ; 6828  -> item24_appear_anim_1  변형 1
        .dbyt $6893                      ; 682A  -> item24_appear_anim_2  변형 2
        .dbyt $68BD                      ; 682C  -> item24_appear_anim_3  변형 3
        .dbyt $68E8                      ; 682E  -> item24_appear_anim_4  변형 4
        .dbyt $6913                      ; 6830  -> item24_appear_anim_5  변형 5

; 무기 아이템, 유형 7(D66E)과 바닥에 놓인 유형 $24 (D75D). 인덱스: 변형 +$16
; [item_tumble_anims]
        .dbyt $684D                      ; 6832  -> item_tumble_anim_0  변형 0
        .dbyt $6877                      ; 6834  -> item_tumble_anim_1  변형 1
        .dbyt $68A1                      ; 6836  -> item_tumble_anim_2  변형 2
        .dbyt $68CC                      ; 6838  -> item_tumble_anim_3  변형 3
        .dbyt $68F7                      ; 683A  -> item_tumble_anim_4  변형 4
        .dbyt $6922                      ; 683C  -> item_tumble_anim_5  변형 5
; [item24_appear_anim_0]
        .byte $88,$03                    ; 683E  속성, 스프라이트 둘째 바이트
        .byte $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 6840
        .byte $00,$20,$48                ; 6848  끝 기록: 속성 48
        .dbyt $684F                      ; 684B  -> item_tumble_anim_0_loop
; [item_tumble_anim_0]
        .byte $48,$03                    ; 684D  속성, 스프라이트 둘째 바이트
; [item_tumble_anim_0_loop]
        .byte $03,$30,$03,$34,$03,$38,$03,$3C ; 684F
        .byte $00,$20,$78                ; 6857  끝 기록: 속성 78
        .dbyt $685C                      ; 685A  -> item_tumble_anim_0_part2
; [item_tumble_anim_0_part2]
        .byte $03,$30,$03,$34,$03,$38,$03,$3C ; 685C
        .byte $00,$20,$48                ; 6864  끝 기록: 속성 48
        .dbyt $684F                      ; 6867  -> item_tumble_anim_0_loop
; [item24_appear_anim_1]
        .byte $88,$03                    ; 6869  속성, 스프라이트 둘째 바이트
        .byte $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 686B
        .byte $00,$00                    ; 6873  끝 기록
        .dbyt $6879                      ; 6875  -> item_tumble_anim_1_loop
; [item_tumble_anim_1]
        .byte $88,$03                    ; 6877  속성, 스프라이트 둘째 바이트
; [item_tumble_anim_1_loop]
        .byte $03,$D0,$03,$D4,$03,$D8,$03,$DC ; 6879
        .byte $00,$20,$B8                ; 6881  끝 기록: 속성 B8
        .dbyt $6886                      ; 6884  -> item_tumble_anim_1_part2
; [item_tumble_anim_1_part2]
        .byte $03,$D0,$03,$D4,$03,$D8,$03,$DC ; 6886
        .byte $00,$20,$88                ; 688E  끝 기록: 속성 88
        .dbyt $6879                      ; 6891  -> item_tumble_anim_1_loop
; [item24_appear_anim_2]
        .byte $88,$03                    ; 6893  속성, 스프라이트 둘째 바이트
        .byte $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 6895
        .byte $00,$00                    ; 689D  끝 기록
        .dbyt $68A3                      ; 689F  -> item_tumble_anim_2_loop
; [item_tumble_anim_2]
        .byte $88,$03                    ; 68A1  속성, 스프라이트 둘째 바이트
; [item_tumble_anim_2_loop]
        .byte $03,$C0,$03,$C4,$03,$C8,$03,$CC ; 68A3
        .byte $00,$20,$B8                ; 68AB  끝 기록: 속성 B8
        .dbyt $68B0                      ; 68AE  -> item_tumble_anim_2_part2
; [item_tumble_anim_2_part2]
        .byte $03,$C0,$03,$C4,$03,$C8,$03,$CC ; 68B0
        .byte $00,$20,$88                ; 68B8  끝 기록: 속성 88
        .dbyt $68A3                      ; 68BB  -> item_tumble_anim_2_loop
; [item24_appear_anim_3]
        .byte $88,$03                    ; 68BD  속성, 스프라이트 둘째 바이트
        .byte $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 68BF
        .byte $00,$20,$48                ; 68C7  끝 기록: 속성 48
        .dbyt $68CE                      ; 68CA  -> item_tumble_anim_3_loop
; [item_tumble_anim_3]
        .byte $48,$03                    ; 68CC  속성, 스프라이트 둘째 바이트
; [item_tumble_anim_3_loop]
        .byte $03,$00,$03,$04,$03,$08,$03,$0C ; 68CE
        .byte $00,$20,$78                ; 68D6  끝 기록: 속성 78
        .dbyt $68DB                      ; 68D9  -> item_tumble_anim_3_part2
; [item_tumble_anim_3_part2]
        .byte $03,$00,$03,$04,$03,$08,$03,$0C ; 68DB
        .byte $00,$20,$48                ; 68E3  끝 기록: 속성 48
        .dbyt $68CE                      ; 68E6  -> item_tumble_anim_3_loop
; [item24_appear_anim_4]
        .byte $88,$03                    ; 68E8  속성, 스프라이트 둘째 바이트
        .byte $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 68EA
        .byte $00,$20,$48                ; 68F2  끝 기록: 속성 48
        .dbyt $68F9                      ; 68F5  -> item_tumble_anim_4_loop
; [item_tumble_anim_4]
        .byte $48,$03                    ; 68F7  속성, 스프라이트 둘째 바이트
; [item_tumble_anim_4_loop]
        .byte $03,$10,$03,$14,$03,$18,$03,$1C ; 68F9
        .byte $00,$20,$78                ; 6901  끝 기록: 속성 78
        .dbyt $6906                      ; 6904  -> item_tumble_anim_4_part2
; [item_tumble_anim_4_part2]
        .byte $03,$10,$03,$14,$03,$18,$03,$1C ; 6906
        .byte $00,$20,$48                ; 690E  끝 기록: 속성 48
        .dbyt $68F9                      ; 6911  -> item_tumble_anim_4_loop
; [item24_appear_anim_5]
        .byte $88,$03                    ; 6913  속성, 스프라이트 둘째 바이트
        .byte $06,$B0,$06,$B4,$06,$B8,$06,$BC ; 6915
        .byte $00,$20,$48                ; 691D  끝 기록: 속성 48
        .dbyt $6924                      ; 6920  -> item_tumble_anim_5_loop
; [item_tumble_anim_5]
        .byte $48,$03                    ; 6922  속성, 스프라이트 둘째 바이트
; [item_tumble_anim_5_loop]
        .byte $03,$20,$03,$24,$03,$28,$03,$2C ; 6924
        .byte $00,$20,$78                ; 692C  끝 기록: 속성 78
        .dbyt $6931                      ; 692F  -> item_tumble_anim_5_part2
; [item_tumble_anim_5_part2]
        .byte $03,$20,$03,$24,$03,$28,$03,$2C ; 6931
        .byte $00,$20,$48                ; 6939  끝 기록: 속성 48
        .dbyt $6924                      ; 693C  -> item_tumble_anim_5_loop

; 유형 0 (D5AD)
; [flyer_00_anims]
        .dbyt $6940                      ; 693E  -> flyer_00_anim  한 부분
; [flyer_00_anim]
        .byte $48,$02                    ; 6940  속성, 스프라이트 둘째 바이트
; [flyer_00_anim_loop]
        .byte $08,$F0,$08,$F4            ; 6942
        .byte $00,$00                    ; 6946  끝 기록
        .dbyt $6942                      ; 6948  -> flyer_00_anim_loop

; 유형 $19, 정지한 두 부분(D7A5)
; [platform_19_anims]
        .dbyt $694E                      ; 694A  -> platform_19_anim_0  부분 0
        .dbyt $6952                      ; 694C  -> platform_19_anim_1  부분 1
; [platform_19_anim_0]
        .byte $C8,$01                    ; 694E  속성, 스프라이트 둘째 바이트
        .byte $00,$C4                    ; 6950  바뀌지 않음
; [platform_19_anim_1]
        .byte $C8,$01                    ; 6952  속성, 스프라이트 둘째 바이트
        .byte $00,$C0                    ; 6954  바뀌지 않음

; 유형 $16 (D7E7)
; [loop16_anims]
        .dbyt $6958                      ; 6956  -> loop16_anim  한 부분
; [loop16_anim]
        .byte $88,$01                    ; 6958  속성, 스프라이트 둘째 바이트
        .byte $01,$A0                    ; 695A
        .byte $00,$20,$C8                ; 695C  끝 기록: 속성 C8
        .dbyt $6961                      ; 695F  -> loop16_anim_part2
; [loop16_anim_part2]
        .byte $08,$D0,$08,$DC,$08,$E8,$08,$DC ; 6961
        .byte $00,$00                    ; 6969  끝 기록
        .dbyt $6961                      ; 696B  -> loop16_anim_part2

; 유형 $2A (D7E2)
; [loop2a_anims]
        .dbyt $696F                      ; 696D  -> loop2a_anim  한 부분
; [loop2a_anim]
        .byte $88,$01                    ; 696F  속성, 스프라이트 둘째 바이트
        .byte $01,$A0                    ; 6971
        .byte $00,$20,$C8                ; 6973  끝 기록: 속성 C8
        .dbyt $6978                      ; 6976  -> loop2a_anim_part2
; [loop2a_anim_part2]
        .byte $08,$D4,$08,$E0,$08,$EC,$08,$E0 ; 6978
        .byte $00,$00                    ; 6980  끝 기록
        .dbyt $6978                      ; 6982  -> loop2a_anim_part2

; 유형 $2B (D7DD)
; [loop2b_anims]
        .dbyt $6986                      ; 6984  -> loop2b_anim  한 부분
; [loop2b_anim]
        .byte $88,$01                    ; 6986  속성, 스프라이트 둘째 바이트
        .byte $01,$A0                    ; 6988
        .byte $00,$20,$C8                ; 698A  끝 기록: 속성 C8
        .dbyt $698F                      ; 698D  -> loop2b_anim_part2
; [loop2b_anim_part2]
        .byte $08,$D8,$08,$E4,$08,$F0,$08,$E4 ; 698F
        .byte $00,$00                    ; 6997  끝 기록
        .dbyt $698F                      ; 6999  -> loop2b_anim_part2

; 유형 $17 (D833)
; [mover17_anims]
        .dbyt $699D                      ; 699B  -> mover17_anim  한 부분
; [mover17_anim]
        .byte $88,$01                    ; 699D  속성, 스프라이트 둘째 바이트
        .byte $01,$A0                    ; 699F
        .byte $00,$20,$C8                ; 69A1  끝 기록: 속성 C8
        .dbyt $69A6                      ; 69A4  -> mover17_anim_part2
; [mover17_anim_part2]
        .byte $04,$D4,$04,$E0,$04,$EC    ; 69A6
        .byte $00,$01                    ; 69AC  끝 기록: 이벤트 01
        .dbyt $69B0                      ; 69AE  -> mover17_anim_part3
; [mover17_anim_part3]
        .byte $04,$F4,$04,$F8,$04,$FC,$04,$F8 ; 69B0
        .byte $00,$00                    ; 69B8  끝 기록
        .dbyt $69B0                      ; 69BA  -> mover17_anim_part3

; 유형 $18 (D95F); 끝 기록 없는 지속 시간 FF, 그만큼 오래 진행되는 일은 없음
; [core18_anims]
        .dbyt $69BE                      ; 69BC  -> core18_anim  한 부분
; [core18_anim]
        .byte $C8,$01                    ; 69BE  속성, 스프라이트 둘째 바이트
        .byte $FF,$78                    ; 69C0

; 유형 $12, 거듭해서 나타남(DB73)
; [after_blast_12_anims]
        .dbyt $69C4                      ; 69C2  -> after_blast_12_anim  한 부분
; [after_blast_12_anim]
        .byte $88,$01                    ; 69C4  속성, 스프라이트 둘째 바이트
        .byte $10,$A0                    ; 69C6
        .byte $00,$40,$03                ; 69C8  끝 기록: 코드 바이트 03
        .dbyt $69CD                      ; 69CB  -> after_blast_12_anim_part2
; [after_blast_12_anim_part2]
        .byte $08,$20,$08,$24,$08,$28,$08,$2C ; 69CD
        .byte $08,$30,$08,$34,$08,$38,$08,$3C ; 69D5
        .byte $00,$40,$01                ; 69DD  끝 기록: 코드 바이트 01
        .dbyt $69E2                      ; 69E0  -> after_blast_12_anim_part3
; [after_blast_12_anim_part3]
        .byte $10,$A0                    ; 69E2
        .byte $00,$40,$03                ; 69E4  끝 기록: 코드 바이트 03
        .dbyt $69CD                      ; 69E7  -> after_blast_12_anim_part2

; 포 유형 $13, 반동(DD75)
; [gun_13_anims]
        .dbyt $69ED                      ; 69E9  -> gun_13_anim_0  부분 0
        .dbyt $69FD                      ; 69EB  -> gun_13_anim_1  부분 1
; [gun_13_anim_0]
        .byte $C8,$00                    ; 69ED  속성, 스프라이트 둘째 바이트
; [gun_13_anim_0_loop]
        .byte $01,$40,$03,$44,$03,$48,$03,$4C ; 69EF
        .byte $03,$50                    ; 69F7
        .byte $00,$01                    ; 69F9  끝 기록: 이벤트 01
        .dbyt $69EF                      ; 69FB  -> gun_13_anim_0_loop
; [gun_13_anim_1]
        .byte $86,$01                    ; 69FD  속성, 스프라이트 둘째 바이트
        .byte $00,$A0                    ; 69FF  바뀌지 않음

; 포 유형 $14 (DDB8)
; [gun_14_anims]
        .dbyt $6A03                      ; 6A01  -> gun_14_anim  한 부분
; [gun_14_anim]
        .byte $C8,$00                    ; 6A03  속성, 스프라이트 둘째 바이트
; [gun_14_anim_loop]
        .byte $01,$54,$03,$58,$03,$5C,$03,$60 ; 6A05
        .byte $03,$64                    ; 6A0D
        .byte $00,$01                    ; 6A0F  끝 기록: 이벤트 01
        .dbyt $6A05                      ; 6A11  -> gun_14_anim_loop

; 유형 $1E, 손상 정도마다 한 단계(DDD2)
; [target_1e_anims]
        .dbyt $6A15                      ; 6A13  -> target_1e_anim  한 부분
; [target_1e_anim]
        .byte $48,$02                    ; 6A15  속성, 스프라이트 둘째 바이트
        .byte $01,$14,$01,$18,$FF,$1C    ; 6A17
; [target_1e_anim_end]
        .byte $00,$00                    ; 6A1D  끝 기록: 여기서 멈춤
        .dbyt $6A1D                      ; 6A1F  -> target_1e_anim_end

; 포 유형 $1D, 168 프레임 뒤에 나타남(DE1E)
; [gun_1d_appear_anims]
        .dbyt $6A23                      ; 6A21  -> gun_1d_appear_anim  한 부분
; [gun_1d_appear_anim]
        .byte $88,$02                    ; 6A23  속성, 스프라이트 둘째 바이트
        .byte $A8,$58,$08,$5C,$08,$60,$08,$64 ; 6A25
        .byte $00,$61,$00,$C8            ; 6A2D  끝 기록: 코드 바이트 00, 속성 C8, 이벤트 01
        .dbyt $6A33                      ; 6A31  -> gun_1d_recoil_anim_part2
; [gun_1d_recoil_anim_part2]
        .byte $08,$BC,$08,$C0            ; 6A33
        .byte $00,$00                    ; 6A37  끝 기록
        .dbyt $6A33                      ; 6A39  -> gun_1d_recoil_anim_part2

; 포 유형 $1D, 반동(DE43)
; [gun_1d_recoil_anims]
        .dbyt $6A3D                      ; 6A3B  -> gun_1d_recoil_anim  한 부분
; [gun_1d_recoil_anim]
        .byte $C8,$00                    ; 6A3D  속성, 스프라이트 둘째 바이트
        .byte $02,$A8,$02,$AC,$03,$B0,$02,$AC ; 6A3F
        .byte $02,$A8                    ; 6A47
        .byte $00,$80                    ; 6A49  끝 기록: 이벤트: 끝남
        .dbyt $6A33                      ; 6A4B  -> gun_1d_recoil_anim_part2

; 유형 $10 나타남(DE65)
; [target_10_appear_anims]
        .dbyt $6A4F                      ; 6A4D  -> target_10_appear_anim  한 부분
; [target_10_appear_anim]
        .byte $C8,$01                    ; 6A4F  속성, 스프라이트 둘째 바이트
        .byte $A8,$B8,$08,$BC,$08,$C8,$08,$CC ; 6A51
        .byte $00,$61,$03,$88            ; 6A59  끝 기록: 코드 바이트 03, 속성 88, 이벤트 01
        .dbyt $6A5F                      ; 6A5D  -> target_10_appear_anim_part2
; [target_10_appear_anim_part2]
        .byte $08,$F0,$08,$F4,$08,$E4,$08,$F4 ; 6A5F
        .byte $00,$00                    ; 6A67  끝 기록
        .dbyt $6A5F                      ; 6A69  -> target_10_appear_anim_part2

; 유형 $10, 다음 손상 정도(DE81)
; [target_10_level1_anims]
        .dbyt $6A6D                      ; 6A6B  -> target_10_level1_anim  한 부분
; [target_10_level1_anim]
        .byte $88,$03                    ; 6A6D  속성, 스프라이트 둘째 바이트
; [target_10_level1_anim_loop]
        .byte $06,$E8,$06,$EC,$06,$E4,$06,$EC ; 6A6F
        .byte $00,$00                    ; 6A77  끝 기록
        .dbyt $6A6F                      ; 6A79  -> target_10_level1_anim_loop

; 유형 $10, 마지막 정도(DE88)
; [target_10_level2_anims]
        .dbyt $6A7D                      ; 6A7B  -> target_10_level2_anim  한 부분
; [target_10_level2_anim]
        .byte $88,$03                    ; 6A7D  속성, 스프라이트 둘째 바이트
; [target_10_level2_anim_loop]
        .byte $04,$DC,$04,$E0,$04,$E4,$04,$E0 ; 6A7F
        .byte $00,$00                    ; 6A87  끝 기록
        .dbyt $6A7F                      ; 6A89  -> target_10_level2_anim_loop

; 유형 $11 나타남(DEBD)
; [target_11_appear_anims]
        .dbyt $6A8D                      ; 6A8B  -> target_11_appear_anim  한 부분
; [target_11_appear_anim]
        .byte $C8,$00                    ; 6A8D  속성, 스프라이트 둘째 바이트
        .byte $C0,$24,$06,$28,$06,$2C,$06,$30 ; 6A8F
        .byte $06,$88,$06,$8C,$06,$90,$06,$94 ; 6A97
        .byte $06,$98                    ; 6A9F
        .byte $00,$01                    ; 6AA1  끝 기록: 이벤트 01
        .dbyt $6AA5                      ; 6AA3  -> target_11_hit_anim_part2
; [target_11_hit_anim_part2]
        .byte $08,$B4,$08,$98,$08,$B8,$08,$98 ; 6AA5
        .byte $00,$00                    ; 6AAD  끝 기록
        .dbyt $6AA5                      ; 6AAF  -> target_11_hit_anim_part2

; 유형 $11 이 맞은 뒤 계속함(DEF9)
; [target_11_hit_anims]
        .dbyt $6AB3                      ; 6AB1  -> target_11_hit_anim  한 부분
; [target_11_hit_anim]
        .byte $C8,$00                    ; 6AB3  속성, 스프라이트 둘째 바이트
        .byte $04,$98,$04,$9C,$04,$98,$04,$9C ; 6AB5
        .byte $04,$98                    ; 6ABD
        .byte $00,$00                    ; 6ABF  끝 기록
        .dbyt $6AA5                      ; 6AC1  -> target_11_hit_anim_part2

; 내구력이 4 남은 유형 $11 (DEFF)
; [target_11_weak_anims]
        .dbyt $6AC5                      ; 6AC3  -> target_11_weak_anim  한 부분
; [target_11_weak_anim]
        .byte $C8,$00                    ; 6AC5  속성, 스프라이트 둘째 바이트
; [target_11_weak_anim_loop]
        .byte $06,$98,$06,$9C,$06,$A0,$06,$A4 ; 6AC7
        .byte $06,$A0,$06,$9C            ; 6ACF
        .byte $00,$00                    ; 6AD3  끝 기록
        .dbyt $6AC7                      ; 6AD5  -> target_11_weak_anim_loop

; 유형 $27, 모든 상태에 스크립트 하나; 이벤트로 나뉜다(DF1B)
; [burst_27_anims]
        .dbyt $6AD9                      ; 6AD7  -> burst_27_anim  한 부분
; [burst_27_anim]
        .byte $88,$01                    ; 6AD9  속성, 스프라이트 둘째 바이트
        .byte $80,$A0                    ; 6ADB
        .byte $00,$21,$C8                ; 6ADD  끝 기록: 속성 C8, 이벤트 01
        .dbyt $6AE2                      ; 6AE0  -> burst_27_anim_part2
; [burst_27_anim_part2]
        .byte $06,$48,$06,$4C,$06,$50,$06,$54 ; 6AE2
        .byte $06,$58                    ; 6AEA
        .byte $00,$01                    ; 6AEC  끝 기록: 이벤트 01
        .dbyt $6AF0                      ; 6AEE  -> burst_27_anim_part3
; [burst_27_anim_part3]
        .byte $01,$5C,$0A,$60            ; 6AF0
        .byte $00,$01                    ; 6AF4  끝 기록: 이벤트 01
        .dbyt $6AF8                      ; 6AF6  -> burst_27_anim_part4
; [burst_27_anim_part4]
        .byte $06,$5C,$06,$58,$06,$54,$06,$50 ; 6AF8
        .byte $06,$4C                    ; 6B00
        .byte $00,$01                    ; 6B02  끝 기록: 이벤트 01
        .dbyt $6AE2                      ; 6B04  -> burst_27_anim_part2

; 유형 $28, 두 부분(E06F)
; [burst_28_anims]
        .dbyt $6B0A                      ; 6B06  -> burst_28_anim_0  부분 0
        .dbyt $6B38                      ; 6B08  -> burst_28_anim_1  부분 1
; [burst_28_anim_0]
        .byte $C8,$01                    ; 6B0A  속성, 스프라이트 둘째 바이트
; [burst_28_anim_0_loop]
        .byte $04,$84,$04,$84,$04,$84,$04,$94 ; 6B0C
        .byte $04,$9C,$04,$A4,$04,$A8    ; 6B14
        .byte $00,$01                    ; 6B1A  끝 기록: 이벤트 01
        .dbyt $6B1E                      ; 6B1C  -> burst_28_anim_0_part2
; [burst_28_anim_0_part2]
        .byte $01,$AC,$09,$B4            ; 6B1E
        .byte $00,$01                    ; 6B22  끝 기록: 이벤트 01
        .dbyt $6B26                      ; 6B24  -> burst_28_anim_0_part3
; [burst_28_anim_0_part3]
        .byte $04,$AC,$04,$A8,$04,$A4,$04,$9C ; 6B26
        .byte $04,$94,$04,$84,$04,$84    ; 6B2E
        .byte $00,$01                    ; 6B34  끝 기록: 이벤트 01
        .dbyt $6B0C                      ; 6B36  -> burst_28_anim_0_loop
; [burst_28_anim_1]
        .byte $C8,$01                    ; 6B38  속성, 스프라이트 둘째 바이트
; [burst_28_anim_1_loop]
        .byte $04,$80,$04,$88,$04,$8C,$04,$90 ; 6B3A
        .byte $04,$98,$04,$A0,$04,$A0    ; 6B42
        .byte $00,$00                    ; 6B48  끝 기록
        .dbyt $6B4C                      ; 6B4A  -> burst_28_anim_1_part2
; [burst_28_anim_1_part2]
        .byte $01,$A0,$09,$B0            ; 6B4C
        .byte $00,$00                    ; 6B50  끝 기록
        .dbyt $6B54                      ; 6B52  -> burst_28_anim_1_part3
; [burst_28_anim_1_part3]
        .byte $04,$A0,$04,$A0,$04,$A0,$04,$98 ; 6B54
        .byte $04,$90,$04,$8C,$04,$88    ; 6B5C
        .byte $00,$00                    ; 6B62  끝 기록
        .dbyt $6B3A                      ; 6B64  -> burst_28_anim_1_loop

; 유형 $25 (E0B2)
; [target_25_anims]
        .dbyt $6B68                      ; 6B66  -> target_25_anim  한 부분
; [target_25_anim]
        .byte $88,$01                    ; 6B68  속성, 스프라이트 둘째 바이트
        .byte $80,$A0                    ; 6B6A
        .byte $00,$21,$C8                ; 6B6C  끝 기록: 속성 C8, 이벤트 01
        .dbyt $6B71                      ; 6B6F  -> target_25_anim_part2
; [target_25_anim_part2]
        .byte $08,$64,$08,$00,$08,$04,$08,$08 ; 6B71
        .byte $08,$0C                    ; 6B79
; [target_25_hit_anim_part2]
        .byte $FF,$10                    ; 6B7B
        .byte $00,$00                    ; 6B7D  끝 기록
        .dbyt $6B7B                      ; 6B7F  -> target_25_hit_anim_part2

; 유형 $25이 맞음(E12F)
; [target_25_hit_anims]
        .dbyt $6B83                      ; 6B81  -> target_25_hit_anim  한 부분
; [target_25_hit_anim]
        .byte $C8,$01                    ; 6B83  속성, 스프라이트 둘째 바이트
        .byte $08,$14                    ; 6B85
        .byte $00,$00                    ; 6B87  끝 기록
        .dbyt $6B7B                      ; 6B89  -> target_25_hit_anim_part2

; 유형 $25, 손상됨(E135)
; [target_25_damaged_anims]
        .dbyt $6B8D                      ; 6B8B  -> target_25_damaged_anim  한 부분
; [target_25_damaged_anim]
        .byte $C8,$01                    ; 6B8D  속성, 스프라이트 둘째 바이트
; [target_25_damaged_anim_loop]
        .byte $FF,$14                    ; 6B8F
        .byte $00,$00                    ; 6B91  끝 기록
        .dbyt $6B8F                      ; 6B93  -> target_25_damaged_anim_loop

; 유형 $15, 보스(E15F)
; [boss_15_anims]
        .dbyt $6B97                      ; 6B95  -> boss_15_anim  한 부분
; [boss_15_anim]
        .byte $88,$01                    ; 6B97  속성, 스프라이트 둘째 바이트
        .byte $30,$A0                    ; 6B99
        .byte $00,$20,$C8                ; 6B9B  끝 기록: 속성 C8
        .dbyt $6BA0                      ; 6B9E  -> boss_15_anim_part2
; [boss_15_anim_part2]
        .byte $0E,$18,$0E,$1C,$0E,$20,$0E,$24 ; 6BA0
        .byte $00,$01                    ; 6BA8  끝 기록: 이벤트 01
        .dbyt $6BAC                      ; 6BAA  -> boss_15_hit_anim_part2
; [boss_15_hit_anim_part2]
        .byte $08,$28,$08,$2C,$08,$30,$08,$2C ; 6BAC
        .byte $00,$00                    ; 6BB4  끝 기록
        .dbyt $6BAC                      ; 6BB6  -> boss_15_hit_anim_part2

; 유형 $15이 맞음(E1C1)
; [boss_15_hit_anims]
        .dbyt $6BBA                      ; 6BB8  -> boss_15_hit_anim  한 부분
; [boss_15_hit_anim]
        .byte $C8,$01                    ; 6BBA  속성, 스프라이트 둘째 바이트
        .byte $04,$34,$04,$38,$04,$3C,$08,$40 ; 6BBC
        .byte $04,$3C,$04,$38,$04,$34,$04,$38 ; 6BC4
        .byte $04,$3C,$08,$40,$04,$3C,$04,$38 ; 6BCC
        .byte $04,$34                    ; 6BD4
        .byte $00,$00                    ; 6BD6  끝 기록
        .dbyt $6BAC                      ; 6BD8  -> boss_15_hit_anim_part2

; 유형 $15, 손상됨(E1C7)
; [boss_15_damaged_anims]
        .dbyt $6BDC                      ; 6BDA  -> boss_15_damaged_anim  한 부분
; [boss_15_damaged_anim]
        .byte $C8,$01                    ; 6BDC  속성, 스프라이트 둘째 바이트
; [boss_15_damaged_anim_loop]
        .byte $06,$34,$06,$38,$06,$3C,$06,$40 ; 6BDE
        .byte $06,$3C,$06,$38            ; 6BE6
        .byte $00,$00                    ; 6BEA  끝 기록
        .dbyt $6BDE                      ; 6BEC  -> boss_15_damaged_anim_loop

; 유형 $26, 던져진 물체(E28C)
; [thrown_26_anims]
        .dbyt $6BF0                      ; 6BEE  -> thrown_26_anim  한 부분
; [thrown_26_anim]
        .byte $C8,$00                    ; 6BF0  속성, 스프라이트 둘째 바이트
        .byte $06,$30,$06,$34,$06,$38,$06,$3C ; 6BF2
; [thrown_26_anim_step4]
        .byte $02,$40,$02,$44,$02,$48,$02,$4C ; 6BFA
        .byte $00,$00                    ; 6C02  끝 기록
        .dbyt $6BFA                      ; 6C04  -> thrown_26_anim_step4

; 유형 $22, $23, 승강기, 정지 그림 하나(E313 E32A)
; [lift_anims]
        .dbyt $6C08                      ; 6C06  -> lift_anim  한 부분
; [lift_anim]
        .byte $C8,$01                    ; 6C08  속성, 스프라이트 둘째 바이트
        .byte $00,$74                    ; 6C0A  바뀌지 않음

; 기지 카운트다운의 숫자, 유형 $29 (CC4E). 인덱스: 숫자
; [digit_anims]
        .dbyt $6C20                      ; 6C0C  -> digit_anim_0  0번째 자리
        .dbyt $6C30                      ; 6C0E  -> digit_anim_1  1번째 자리
        .dbyt $6C40                      ; 6C10  -> digit_anim_2  2번째 자리
        .dbyt $6C50                      ; 6C12  -> digit_anim_3  3번째 자리
        .dbyt $6C60                      ; 6C14  -> digit_anim_4  4번째 자리
        .dbyt $6C70                      ; 6C16  -> digit_anim_5  5번째 자리
        .dbyt $6C80                      ; 6C18  -> digit_anim_6  6번째 자리
        .dbyt $6C90                      ; 6C1A  -> digit_anim_7  7번째 자리
        .dbyt $6CA0                      ; 6C1C  -> digit_anim_8  8번째 자리
        .dbyt $6CB0                      ; 6C1E  -> digit_anim_9  9번째 자리
; [digit_anim_0]
        .byte $80,$03                    ; 6C20  속성, 스프라이트 둘째 바이트
; [digit_anim_0_loop]
        .byte $30,$FB                    ; 6C22
        .byte $00,$40,$00                ; 6C24  끝 기록: 코드 바이트 00
        .dbyt $6C29                      ; 6C27  -> digit_anim_0_part2
; [digit_anim_0_part2]
        .byte $0D,$1F                    ; 6C29
        .byte $00,$40,$03                ; 6C2B  끝 기록: 코드 바이트 03
        .dbyt $6C22                      ; 6C2E  -> digit_anim_0_loop
; [digit_anim_1]
        .byte $80,$03                    ; 6C30  속성, 스프라이트 둘째 바이트
; [digit_anim_1_loop]
        .byte $30,$F2                    ; 6C32
        .byte $00,$40,$00                ; 6C34  끝 기록: 코드 바이트 00
        .dbyt $6C39                      ; 6C37  -> digit_anim_1_part2
; [digit_anim_1_part2]
        .byte $0D,$1F                    ; 6C39
        .byte $00,$40,$03                ; 6C3B  끝 기록: 코드 바이트 03
        .dbyt $6C32                      ; 6C3E  -> digit_anim_1_loop
; [digit_anim_2]
        .byte $80,$03                    ; 6C40  속성, 스프라이트 둘째 바이트
; [digit_anim_2_loop]
        .byte $30,$F3                    ; 6C42
        .byte $00,$40,$00                ; 6C44  끝 기록: 코드 바이트 00
        .dbyt $6C49                      ; 6C47  -> digit_anim_2_part2
; [digit_anim_2_part2]
        .byte $0D,$1F                    ; 6C49
        .byte $00,$40,$03                ; 6C4B  끝 기록: 코드 바이트 03
        .dbyt $6C42                      ; 6C4E  -> digit_anim_2_loop
; [digit_anim_3]
        .byte $80,$03                    ; 6C50  속성, 스프라이트 둘째 바이트
; [digit_anim_3_loop]
        .byte $30,$F4                    ; 6C52
        .byte $00,$40,$00                ; 6C54  끝 기록: 코드 바이트 00
        .dbyt $6C59                      ; 6C57  -> digit_anim_3_part2
; [digit_anim_3_part2]
        .byte $0D,$1F                    ; 6C59
        .byte $00,$40,$03                ; 6C5B  끝 기록: 코드 바이트 03
        .dbyt $6C52                      ; 6C5E  -> digit_anim_3_loop
; [digit_anim_4]
        .byte $80,$03                    ; 6C60  속성, 스프라이트 둘째 바이트
; [digit_anim_4_loop]
        .byte $30,$F5                    ; 6C62
        .byte $00,$40,$00                ; 6C64  끝 기록: 코드 바이트 00
        .dbyt $6C69                      ; 6C67  -> digit_anim_4_part2
; [digit_anim_4_part2]
        .byte $0D,$1F                    ; 6C69
        .byte $00,$40,$03                ; 6C6B  끝 기록: 코드 바이트 03
        .dbyt $6C62                      ; 6C6E  -> digit_anim_4_loop
; [digit_anim_5]
        .byte $80,$03                    ; 6C70  속성, 스프라이트 둘째 바이트
; [digit_anim_5_loop]
        .byte $30,$F6                    ; 6C72
        .byte $00,$40,$00                ; 6C74  끝 기록: 코드 바이트 00
        .dbyt $6C79                      ; 6C77  -> digit_anim_5_part2
; [digit_anim_5_part2]
        .byte $0D,$1F                    ; 6C79
        .byte $00,$40,$03                ; 6C7B  끝 기록: 코드 바이트 03
        .dbyt $6C72                      ; 6C7E  -> digit_anim_5_loop
; [digit_anim_6]
        .byte $80,$03                    ; 6C80  속성, 스프라이트 둘째 바이트
; [digit_anim_6_loop]
        .byte $30,$F7                    ; 6C82
        .byte $00,$40,$00                ; 6C84  끝 기록: 코드 바이트 00
        .dbyt $6C89                      ; 6C87  -> digit_anim_6_part2
; [digit_anim_6_part2]
        .byte $0D,$1F                    ; 6C89
        .byte $00,$40,$03                ; 6C8B  끝 기록: 코드 바이트 03
        .dbyt $6C82                      ; 6C8E  -> digit_anim_6_loop
; [digit_anim_7]
        .byte $80,$03                    ; 6C90  속성, 스프라이트 둘째 바이트
; [digit_anim_7_loop]
        .byte $30,$F8                    ; 6C92
        .byte $00,$40,$00                ; 6C94  끝 기록: 코드 바이트 00
        .dbyt $6C99                      ; 6C97  -> digit_anim_7_part2
; [digit_anim_7_part2]
        .byte $0D,$1F                    ; 6C99
        .byte $00,$40,$03                ; 6C9B  끝 기록: 코드 바이트 03
        .dbyt $6C92                      ; 6C9E  -> digit_anim_7_loop
; [digit_anim_8]
        .byte $80,$03                    ; 6CA0  속성, 스프라이트 둘째 바이트
; [digit_anim_8_loop]
        .byte $30,$F9                    ; 6CA2
        .byte $00,$40,$00                ; 6CA4  끝 기록: 코드 바이트 00
        .dbyt $6CA9                      ; 6CA7  -> digit_anim_8_part2
; [digit_anim_8_part2]
        .byte $0D,$1F                    ; 6CA9
        .byte $00,$40,$03                ; 6CAB  끝 기록: 코드 바이트 03
        .dbyt $6CA2                      ; 6CAE  -> digit_anim_8_loop
; [digit_anim_9]
        .byte $80,$03                    ; 6CB0  속성, 스프라이트 둘째 바이트
; [digit_anim_9_loop]
        .byte $30,$FA                    ; 6CB2
        .byte $00,$40,$00                ; 6CB4  끝 기록: 코드 바이트 00
        .dbyt $6CB9                      ; 6CB7  -> digit_anim_9_part2
; [digit_anim_9_part2]
        .byte $0D,$1F                    ; 6CB9
        .byte $00,$40,$03                ; 6CBB  끝 기록: 코드 바이트 03
        .dbyt $6CB2                      ; 6CBE  -> digit_anim_9_loop

; 적 탄 유형 7, 여섯 조각(eshot7_init, E984). 인덱스: 조각 +6, 이어서 방향 -3
; [eshot7_by_piece]
        .dbyt $6CCC                      ; 6CC0  -> eshot7_first_anims  조각 0
        .dbyt $6D04                      ; 6CC2  -> eshot7_middle_anims  조각 1
        .dbyt $6D04                      ; 6CC4  -> eshot7_middle_anims  조각 2
        .dbyt $6D04                      ; 6CC6  -> eshot7_middle_anims  조각 3
        .dbyt $6D04                      ; 6CC8  -> eshot7_middle_anims  조각 4
        .dbyt $6D3C                      ; 6CCA  -> eshot7_last_anims  조각 5
; [eshot7_first_anims]
        .dbyt $6CD4                      ; 6CCC  -> eshot7_first_anim_0  방향 0
        .dbyt $6CE0                      ; 6CCE  -> eshot7_first_anim_1  방향 1
        .dbyt $6CEC                      ; 6CD0  -> eshot7_first_anim_2  방향 2
        .dbyt $6CF8                      ; 6CD2  -> eshot7_first_anim_3  방향 3
; [eshot7_first_anim_0]
        .byte $50,$02                    ; 6CD4  속성, 스프라이트 둘째 바이트
; [eshot7_first_anim_0_loop]
        .byte $08,$09,$06,$0C,$FF,$0F    ; 6CD6
        .byte $00,$00                    ; 6CDC  끝 기록
        .dbyt $6CD6                      ; 6CDE  -> eshot7_first_anim_0_loop
; [eshot7_first_anim_1]
        .byte $40,$02                    ; 6CE0  속성, 스프라이트 둘째 바이트
; [eshot7_first_anim_1_loop]
        .byte $08,$09,$06,$0C,$FF,$0F    ; 6CE2
        .byte $00,$00                    ; 6CE8  끝 기록
        .dbyt $6CE2                      ; 6CEA  -> eshot7_first_anim_1_loop
; [eshot7_first_anim_2]
        .byte $40,$02                    ; 6CEC  속성, 스프라이트 둘째 바이트
; [eshot7_first_anim_2_loop]
        .byte $08,$00,$06,$03,$FF,$06    ; 6CEE
        .byte $00,$00                    ; 6CF4  끝 기록
        .dbyt $6CEE                      ; 6CF6  -> eshot7_first_anim_2_loop
; [eshot7_first_anim_3]
        .byte $60,$02                    ; 6CF8  속성, 스프라이트 둘째 바이트
; [eshot7_first_anim_3_loop]
        .byte $08,$00,$06,$03,$FF,$06    ; 6CFA
        .byte $00,$00                    ; 6D00  끝 기록
        .dbyt $6CFA                      ; 6D02  -> eshot7_first_anim_3_loop
; [eshot7_middle_anims]
        .dbyt $6D0C                      ; 6D04  -> eshot7_middle_anim_0  방향 0
        .dbyt $6D18                      ; 6D06  -> eshot7_middle_anim_1  방향 1
        .dbyt $6D24                      ; 6D08  -> eshot7_middle_anim_2  방향 2
        .dbyt $6D30                      ; 6D0A  -> eshot7_middle_anim_3  방향 3
; [eshot7_middle_anim_0]
        .byte $50,$02                    ; 6D0C  속성, 스프라이트 둘째 바이트
; [eshot7_middle_anim_0_loop]
        .byte $08,$0A,$06,$0D,$FF,$10    ; 6D0E
        .byte $00,$00                    ; 6D14  끝 기록
        .dbyt $6D0E                      ; 6D16  -> eshot7_middle_anim_0_loop
; [eshot7_middle_anim_1]
        .byte $40,$02                    ; 6D18  속성, 스프라이트 둘째 바이트
; [eshot7_middle_anim_1_loop]
        .byte $08,$0A,$06,$0D,$FF,$10    ; 6D1A
        .byte $00,$00                    ; 6D20  끝 기록
        .dbyt $6D1A                      ; 6D22  -> eshot7_middle_anim_1_loop
; [eshot7_middle_anim_2]
        .byte $40,$02                    ; 6D24  속성, 스프라이트 둘째 바이트
; [eshot7_middle_anim_2_loop]
        .byte $08,$01,$06,$04,$FF,$07    ; 6D26
        .byte $00,$00                    ; 6D2C  끝 기록
        .dbyt $6D26                      ; 6D2E  -> eshot7_middle_anim_2_loop
; [eshot7_middle_anim_3]
        .byte $60,$02                    ; 6D30  속성, 스프라이트 둘째 바이트
; [eshot7_middle_anim_3_loop]
        .byte $08,$01,$06,$04,$FF,$07    ; 6D32
        .byte $00,$00                    ; 6D38  끝 기록
        .dbyt $6D32                      ; 6D3A  -> eshot7_middle_anim_3_loop
; [eshot7_last_anims]
        .dbyt $6D44                      ; 6D3C  -> eshot7_last_anim_0  방향 0
        .dbyt $6D50                      ; 6D3E  -> eshot7_last_anim_1  방향 1
        .dbyt $6D5C                      ; 6D40  -> eshot7_last_anim_2  방향 2
        .dbyt $6D68                      ; 6D42  -> eshot7_last_anim_3  방향 3
; [eshot7_last_anim_0]
        .byte $50,$02                    ; 6D44  속성, 스프라이트 둘째 바이트
; [eshot7_last_anim_0_loop]
        .byte $08,$0B,$06,$0E,$FF,$11    ; 6D46
        .byte $00,$00                    ; 6D4C  끝 기록
        .dbyt $6D46                      ; 6D4E  -> eshot7_last_anim_0_loop
; [eshot7_last_anim_1]
        .byte $40,$02                    ; 6D50  속성, 스프라이트 둘째 바이트
; [eshot7_last_anim_1_loop]
        .byte $08,$0B,$06,$0E,$FF,$11    ; 6D52
        .byte $00,$00                    ; 6D58  끝 기록
        .dbyt $6D52                      ; 6D5A  -> eshot7_last_anim_1_loop
; [eshot7_last_anim_2]
        .byte $40,$02                    ; 6D5C  속성, 스프라이트 둘째 바이트
; [eshot7_last_anim_2_loop]
        .byte $08,$02,$06,$05,$FF,$08    ; 6D5E
        .byte $00,$00                    ; 6D64  끝 기록
        .dbyt $6D5E                      ; 6D66  -> eshot7_last_anim_2_loop
; [eshot7_last_anim_3]
        .byte $60,$02                    ; 6D68  속성, 스프라이트 둘째 바이트
; [eshot7_last_anim_3_loop]
        .byte $08,$02,$06,$05,$FF,$08    ; 6D6A
        .byte $00,$00                    ; 6D70  끝 기록
        .dbyt $6D6A                      ; 6D72  -> eshot7_last_anim_3_loop

; 유형 $20, 여섯 부분(E4D9)
; [car_20_anims]
        .dbyt $6D80                      ; 6D74  -> car_20_anim_0  부분 0
        .dbyt $6D84                      ; 6D76  -> car_20_anim_1  부분 1
        .dbyt $6DB6                      ; 6D78  -> car_20_anim_2  부분 2
        .dbyt $6D88                      ; 6D7A  -> car_20_anim_3  부분 3
        .dbyt $6D92                      ; 6D7C  -> car_20_anim_4  부분 4
        .dbyt $6D9C                      ; 6D7E  -> car_20_anim_5  부분 5
; [car_20_anim_0]
        .byte $C8,$02                    ; 6D80  속성, 스프라이트 둘째 바이트
        .byte $00,$D8                    ; 6D82  바뀌지 않음
; [car_20_anim_1]
        .byte $C8,$02                    ; 6D84  속성, 스프라이트 둘째 바이트
        .byte $00,$E0                    ; 6D86  바뀌지 않음
; [car_20_anim_3]
        .byte $C8,$02                    ; 6D88  속성, 스프라이트 둘째 바이트
; [car_20_anim_3_loop]
        .byte $04,$DC,$04,$F8            ; 6D8A
        .byte $00,$00                    ; 6D8E  끝 기록
        .dbyt $6D8A                      ; 6D90  -> car_20_anim_3_loop
; [car_20_anim_4]
        .byte $C8,$02                    ; 6D92  속성, 스프라이트 둘째 바이트
; [car_20_anim_4_loop]
        .byte $04,$E4,$04,$FC            ; 6D94
        .byte $00,$00                    ; 6D98  끝 기록
        .dbyt $6D94                      ; 6D9A  -> car_20_anim_4_loop
; [car_20_anim_5]
        .byte $C8,$02                    ; 6D9C  속성, 스프라이트 둘째 바이트
        .byte $00,$EC                    ; 6D9E  바뀌지 않음

; 차의 포, 유형 $20 (E557; 한 부분에만 시작). 인덱스: 방향 - $0A
; [car_gun_anims]
        .dbyt $6DA6                      ; 6DA0  -> car_gun_anim_0  방향 A
        .dbyt $6DAE                      ; 6DA2  -> car_gun_anim_1  방향 B
        .dbyt $6DB6                      ; 6DA4  -> car_20_anim_2  방향 C
; [car_gun_anim_0]
        .byte $C8,$02                    ; 6DA6  속성, 스프라이트 둘째 바이트
; [car_gun_anim_0_loop]
        .byte $FF,$F4                    ; 6DA8
; [car_gun_anim_0_end]
        .byte $00,$00                    ; 6DAA  끝 기록: 여기서 멈춤
        .dbyt $6DAA                      ; 6DAC  -> car_gun_anim_0_end
; [car_gun_anim_1]
        .byte $C8,$02                    ; 6DAE  속성, 스프라이트 둘째 바이트
; [car_gun_anim_1_loop]
        .byte $FF,$F0                    ; 6DB0
; [car_gun_anim_1_end]
        .byte $00,$00                    ; 6DB2  끝 기록: 여기서 멈춤
        .dbyt $6DB2                      ; 6DB4  -> car_gun_anim_1_end
; [car_20_anim_2]
        .byte $C8,$02                    ; 6DB6  속성, 스프라이트 둘째 바이트
; [car_20_anim_2_loop]
        .byte $FF,$E8                    ; 6DB8
; [car_20_anim_2_end]
        .byte $00,$00                    ; 6DBA  끝 기록: 여기서 멈춤
        .dbyt $6DBA                      ; 6DBC  -> car_20_anim_2_end

; 같은 것, 반동 있음(E571)
; [car_gun_recoil_anims]
        .dbyt $6DC4                      ; 6DBE  -> car_gun_recoil_anim_0  방향 A
        .dbyt $6DCC                      ; 6DC0  -> car_gun_recoil_anim_1  방향 B
        .dbyt $6DD4                      ; 6DC2  -> car_gun_recoil_anim_2  방향 C
; [car_gun_recoil_anim_0]
        .byte $C8,$02                    ; 6DC4  속성, 스프라이트 둘째 바이트
        .byte $04,$F4                    ; 6DC6
        .byte $00,$00                    ; 6DC8  끝 기록
        .dbyt $6DA8                      ; 6DCA  -> car_gun_anim_0_loop
; [car_gun_recoil_anim_1]
        .byte $C8,$02                    ; 6DCC  속성, 스프라이트 둘째 바이트
        .byte $04,$F0                    ; 6DCE
        .byte $00,$00                    ; 6DD0  끝 기록
        .dbyt $6DB0                      ; 6DD2  -> car_gun_anim_1_loop
; [car_gun_recoil_anim_2]
        .byte $C8,$02                    ; 6DD4  속성, 스프라이트 둘째 바이트
        .byte $04,$E8                    ; 6DD6
        .byte $00,$00                    ; 6DD8  끝 기록
        .dbyt $6DB8                      ; 6DDA  -> car_20_anim_2_loop

; 유형 $36 (EBD4)
; [egg_36_anims]
        .dbyt $6DDE                      ; 6DDC  -> egg_36_anim  한 부분
; [egg_36_anim]
        .byte $48,$02                    ; 6DDE  속성, 스프라이트 둘째 바이트
        .byte $10,$40,$0E,$44,$0C,$48,$0A,$4C ; 6DE0
        .byte $08,$50                    ; 6DE8
        .byte $00,$01                    ; 6DEA  끝 기록: 이벤트 01
        .dbyt $6DEE                      ; 6DEC  -> egg_37_anim_part2
; [egg_37_anim_part2]
        .byte $01,$50                    ; 6DEE
        .byte $00,$01                    ; 6DF0  끝 기록: 이벤트 01
        .dbyt $6DF4                      ; 6DF2  -> egg_37_anim_part3
; [egg_37_anim_part3]
        .byte $01,$54                    ; 6DF4
        .byte $00,$01                    ; 6DF6  끝 기록: 이벤트 01
        .dbyt $6DFA                      ; 6DF8  -> egg_37_anim_part4
; [egg_37_anim_part4]
        .byte $01,$50                    ; 6DFA
        .byte $00,$01                    ; 6DFC  끝 기록: 이벤트 01
        .dbyt $6E00                      ; 6DFE  -> egg_37_anim_part5
; [egg_37_anim_part5]
        .byte $01,$54                    ; 6E00
        .byte $00,$01                    ; 6E02  끝 기록: 이벤트 01
        .dbyt $6E06                      ; 6E04  -> egg_37_anim_part6
; [egg_37_anim_part6]
        .byte $01,$50                    ; 6E06
        .byte $00,$01                    ; 6E08  끝 기록: 이벤트 01
        .dbyt $6E0C                      ; 6E0A  -> egg_37_anim_part7
; [egg_37_anim_part7]
        .byte $01,$54                    ; 6E0C
        .byte $00,$80                    ; 6E0E  끝 기록: 이벤트: 끝남
        .dbyt $6DEE                      ; 6E10  -> egg_37_anim_part2

; 유형 $37, 유형 $36 의 스크립트로 합류(EC78)
; [egg_37_anims]
        .dbyt $6E14                      ; 6E12  -> egg_37_anim  한 부분
; [egg_37_anim]
        .byte $58,$02                    ; 6E14  속성, 스프라이트 둘째 바이트
        .byte $10,$40,$0E,$44,$0C,$48,$0A,$4C ; 6E16
        .byte $08,$50                    ; 6E1E
        .byte $00,$01                    ; 6E20  끝 기록: 이벤트 01
        .dbyt $6DEE                      ; 6E22  -> egg_37_anim_part2

; 유형 $38, 바닥에서(EC92)
; [creature_38_run_anims]
        .dbyt $6E26                      ; 6E24  -> creature_38_run_anim  한 부분
; [creature_38_run_anim]
        .byte $C8,$03                    ; 6E26  속성, 스프라이트 둘째 바이트
        .byte $1C,$20,$08,$24,$08,$28    ; 6E28
; [creature_38_run_anim_step3]
        .byte $03,$00,$03,$04,$03,$08,$03,$0C ; 6E2E
        .byte $03,$10,$03,$14            ; 6E36
        .byte $00,$00                    ; 6E3A  끝 기록
        .dbyt $6E2E                      ; 6E3C  -> creature_38_run_anim_step3

; 유형 $38 도약(ED0B)
; [creature_38_leap_anims]
        .dbyt $6E40                      ; 6E3E  -> creature_38_leap_anim  한 부분
; [creature_38_leap_anim]
        .byte $C8,$03                    ; 6E40  속성, 스프라이트 둘째 바이트
        .byte $06,$00,$06,$18,$FF,$1C    ; 6E42
; [creature_38_leap_anim_end]
        .byte $00,$00                    ; 6E48  끝 기록: 여기서 멈춤
        .dbyt $6E48                      ; 6E4A  -> creature_38_leap_anim_end

; 유형 $38, 천장에서, 뒤집힘(ED4F)
; [creature_38_ceiling_anims]
        .dbyt $6E4E                      ; 6E4C  -> creature_38_ceiling_anim  한 부분
; [creature_38_ceiling_anim]
        .byte $D8,$03                    ; 6E4E  속성, 스프라이트 둘째 바이트
        .byte $08,$28                    ; 6E50
        .byte $00,$00                    ; 6E52  끝 기록
        .dbyt $6E60                      ; 6E54  -> creature_39_ceiling_anim_step3

; 유형 $39, 천장에서(F980)
; [creature_39_ceiling_anims]
        .dbyt $6E58                      ; 6E56  -> creature_39_ceiling_anim  한 부분
; [creature_39_ceiling_anim]
        .byte $D8,$03                    ; 6E58  속성, 스프라이트 둘째 바이트
        .byte $1C,$20,$08,$24,$08,$28    ; 6E5A
; [creature_39_ceiling_anim_step3]
        .byte $03,$00,$03,$04,$03,$08,$03,$0C ; 6E60
        .byte $03,$10,$03,$14            ; 6E68
        .byte $00,$00                    ; 6E6C  끝 기록
        .dbyt $6E60                      ; 6E6E  -> creature_39_ceiling_anim_step3

; 유형 $39, 아래로 도약(F9C6)
; [creature_39_leap_anims]
        .dbyt $6E72                      ; 6E70  -> creature_39_leap_anim  한 부분
; [creature_39_leap_anim]
        .byte $D8,$03                    ; 6E72  속성, 스프라이트 둘째 바이트
        .byte $06,$00,$06,$18,$FF,$1C    ; 6E74
; [creature_39_leap_anim_end]
        .byte $00,$00                    ; 6E7A  끝 기록: 여기서 멈춤
        .dbyt $6E7A                      ; 6E7C  -> creature_39_leap_anim_end

; 유형 $39, 바닥에서(F9E5)
; [creature_39_floor_anims]
        .dbyt $6E80                      ; 6E7E  -> creature_39_floor_anim  한 부분
; [creature_39_floor_anim]
        .byte $C8,$03                    ; 6E80  속성, 스프라이트 둘째 바이트
        .byte $08,$28                    ; 6E82
        .byte $00,$00                    ; 6E84  끝 기록
        .dbyt $6E2E                      ; 6E86  -> creature_38_run_anim_step3

; 유형 $35 (EEE8). 인덱스: 방향 -3 & $0E, 그래서 짝수 항목만 쓰인다; 마지막 포인터는 코드를 가리킨다
; [flyer_35_anims]
        .dbyt $6EA8                      ; 6E88  -> flyer_35_anim_0  방향 0
        .dbyt $6EB6                      ; 6E8A  -> flyer_35_anim_1  방향 1, 선택되지 않음
        .dbyt $6EB6                      ; 6E8C  -> flyer_35_anim_1  방향 2
        .dbyt $6EC4                      ; 6E8E  -> flyer_35_anim_3  방향 3, 선택되지 않음
        .dbyt $6EC4                      ; 6E90  -> flyer_35_anim_3  방향 4
        .dbyt $6ED2                      ; 6E92  -> flyer_35_anim_5  방향 5, 선택되지 않음
        .dbyt $6ED2                      ; 6E94  -> flyer_35_anim_5  방향 6
        .dbyt $6EE0                      ; 6E96  -> flyer_35_anim_7  방향 7, 선택되지 않음
        .dbyt $6EE0                      ; 6E98  -> flyer_35_anim_7  방향 8
        .dbyt $6EEE                      ; 6E9A  -> flyer_35_anim_9  방향 9, 선택되지 않음
        .dbyt $6EEE                      ; 6E9C  -> flyer_35_anim_9  방향 A
        .dbyt $6EFC                      ; 6E9E  -> flyer_35_anim_11  방향 B, 선택되지 않음
        .dbyt $6EFC                      ; 6EA0  -> flyer_35_anim_11  방향 C
        .dbyt $6F0A                      ; 6EA2  -> flyer_35_anim_13  방향 D, 선택되지 않음
        .dbyt $6F0A                      ; 6EA4  -> flyer_35_anim_13  방향 E
        .dbyt $6F18                      ; 6EA6  -> en_in_range  방향 F, 선택되지 않음
; [flyer_35_anim_0]
        .byte $C8,$03                    ; 6EA8  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_0_loop]
        .byte $01,$44                    ; 6EAA
        .byte $00,$01                    ; 6EAC  끝 기록: 이벤트 01
        .dbyt $6EB0                      ; 6EAE  -> flyer_35_anim_0_part2
; [flyer_35_anim_0_part2]
        .byte $01,$64                    ; 6EB0
        .byte $00,$01                    ; 6EB2  끝 기록: 이벤트 01
        .dbyt $6EAA                      ; 6EB4  -> flyer_35_anim_0_loop
; [flyer_35_anim_1]
        .byte $C8,$03                    ; 6EB6  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_1_loop]
        .byte $01,$40                    ; 6EB8
        .byte $00,$01                    ; 6EBA  끝 기록: 이벤트 01
        .dbyt $6EBE                      ; 6EBC  -> flyer_35_anim_1_part2
; [flyer_35_anim_1_part2]
        .byte $01,$60                    ; 6EBE
        .byte $00,$01                    ; 6EC0  끝 기록: 이벤트 01
        .dbyt $6EB8                      ; 6EC2  -> flyer_35_anim_1_loop
; [flyer_35_anim_3]
        .byte $C8,$03                    ; 6EC4  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_3_loop]
        .byte $01,$3C                    ; 6EC6
        .byte $00,$01                    ; 6EC8  끝 기록: 이벤트 01
        .dbyt $6ECC                      ; 6ECA  -> flyer_35_anim_3_part2
; [flyer_35_anim_3_part2]
        .byte $01,$5C                    ; 6ECC
        .byte $00,$01                    ; 6ECE  끝 기록: 이벤트 01
        .dbyt $6EC6                      ; 6ED0  -> flyer_35_anim_3_loop
; [flyer_35_anim_5]
        .byte $C8,$03                    ; 6ED2  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_5_loop]
        .byte $01,$38                    ; 6ED4
        .byte $00,$01                    ; 6ED6  끝 기록: 이벤트 01
        .dbyt $6EDA                      ; 6ED8  -> flyer_35_anim_5_part2
; [flyer_35_anim_5_part2]
        .byte $01,$58                    ; 6EDA
        .byte $00,$01                    ; 6EDC  끝 기록: 이벤트 01
        .dbyt $6ED4                      ; 6EDE  -> flyer_35_anim_5_loop
; [flyer_35_anim_7]
        .byte $C8,$03                    ; 6EE0  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_7_loop]
        .byte $01,$34                    ; 6EE2
        .byte $00,$01                    ; 6EE4  끝 기록: 이벤트 01
        .dbyt $6EE8                      ; 6EE6  -> flyer_35_anim_7_part2
; [flyer_35_anim_7_part2]
        .byte $01,$54                    ; 6EE8
        .byte $00,$01                    ; 6EEA  끝 기록: 이벤트 01
        .dbyt $6EE2                      ; 6EEC  -> flyer_35_anim_7_loop
; [flyer_35_anim_9]
        .byte $C8,$03                    ; 6EEE  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_9_loop]
        .byte $01,$30                    ; 6EF0
        .byte $00,$01                    ; 6EF2  끝 기록: 이벤트 01
        .dbyt $6EF6                      ; 6EF4  -> flyer_35_anim_9_part2
; [flyer_35_anim_9_part2]
        .byte $01,$50                    ; 6EF6
        .byte $00,$01                    ; 6EF8  끝 기록: 이벤트 01
        .dbyt $6EF0                      ; 6EFA  -> flyer_35_anim_9_loop
; [flyer_35_anim_11]
        .byte $C8,$03                    ; 6EFC  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_11_loop]
        .byte $01,$2C                    ; 6EFE
        .byte $00,$01                    ; 6F00  끝 기록: 이벤트 01
        .dbyt $6F04                      ; 6F02  -> flyer_35_anim_11_part2
; [flyer_35_anim_11_part2]
        .byte $01,$4C                    ; 6F04
        .byte $00,$01                    ; 6F06  끝 기록: 이벤트 01
        .dbyt $6EFE                      ; 6F08  -> flyer_35_anim_11_loop
; [flyer_35_anim_13]
        .byte $C8,$03                    ; 6F0A  속성, 스프라이트 둘째 바이트
; [flyer_35_anim_13_loop]
        .byte $01,$48                    ; 6F0C
        .byte $00,$01                    ; 6F0E  끝 기록: 이벤트 01
        .dbyt $6F12                      ; 6F10  -> flyer_35_anim_13_part2
; [flyer_35_anim_13_part2]
        .byte $01,$68                    ; 6F12
        .byte $00,$01                    ; 6F14  끝 기록: 이벤트 01
        .dbyt $6F0C                      ; 6F16  -> flyer_35_anim_13_loop

; 6809 코드 6F18-6F3E, 실행되지 않음: en_in_range (code0/enemy_helpers.asm)
        .byte $10,$8E,$6F,$3F,$5F,$D7,$A1,$96,$D4,$81,$03,$24,$04,$C6,$02,$33
        .byte $44,$EC,$A5,$A6,$86,$84,$01,$E6,$85,$10,$A3,$C4,$24,$02,$4F,$39
        .byte $10,$A3,$42,$22,$F9,$43,$39

; 부호 있는 기록 오프셋(상위, 하위): -$0D, -$0C / +3, -$0A
; [en_range_offsets]
        .byte $F3,$F4                    ; 6F3F
        .byte $03,$F6                    ; 6F41

; 6809 코드 6F43-7122, 실행되지 않음: item_touch_player (code0/enemy_helpers.asm), shot_group_spawn (code5/enemy_helpers.asm), fade_step
; (code5/enemy_helpers.asm), en_free_if_outside (code0/enemy_helpers.asm), en_free (code0/enemy_helpers.asm), en_follow_scroll
; (code1/enemy_helpers.asm), en_move (code0/enemy_helpers.asm), en_direction_to_target (code0/enemy_helpers.asm)
        .byte $10,$8E,$12,$10,$C6,$02,$D7,$A2,$A6,$30,$2A,$2C,$A6,$31,$2B,$28
        .byte $EC,$09,$E0,$A8,$2B,$22,$01,$50,$E1,$0D,$22,$1C,$A0,$A8,$2A,$22
        .byte $01,$40,$A1,$0D,$22,$12,$A6,$0D,$27,$0E,$A6,$10,$8A,$20,$A7,$10
        .byte $A6,$88,$17,$A7,$A8,$22,$20,$08,$10,$8E,$12,$D0,$0A,$A2,$26,$C8
        .byte $39,$B7,$3B,$06,$D7,$A2,$10,$8E,$15,$40,$A6,$30,$27,$04,$D6,$A2
        .byte $20,$3F,$5A,$26,$3C,$86,$C3,$A7,$30,$FC,$3B,$06,$A7,$31,$86,$01
        .byte $A7,$25,$96,$A2,$4A,$A7,$26,$A6,$1D,$A7,$3D,$6F,$32,$FC,$3B,$02
        .byte $ED,$33,$6F,$35,$FC,$3B,$04,$A7,$23,$E7,$36,$6F,$37,$CC,$1F,$00
        .byte $ED,$38,$86,$86,$AA,$23,$A7,$23,$0A,$A2,$27,$10,$31,$A8,$E8,$20
        .byte $C4,$31,$A8,$18,$10,$8C,$16,$60,$26,$B0,$4F,$39,$43,$39,$0F,$A1
        .byte $FE,$3F,$E2,$31,$C8,$10,$10,$9F,$A6,$11,$83,$0C,$00,$26,$05,$86
        .byte $01,$B7,$3F,$E4,$E6,$C4,$A6,$41,$85,$7C,$27,$03,$83,$04,$00,$85
        .byte $03,$26,$04,$C5,$E0,$27,$03,$83,$00,$20,$C5,$1F,$27,$03,$83,$00
        .byte $01,$E7,$C0,$A7,$C0,$10,$83,$00,$00,$27,$03,$7F,$3F,$E4,$11,$93
        .byte $A6,$25,$D1,$FF,$3F,$E2,$11,$83,$0D,$00,$26,$0B,$CE,$0C,$00,$FF
        .byte $3F,$E2,$B6,$3F,$E4,$97,$A1,$39,$A6,$13,$E6,$14,$10,$83,$00,$F0
        .byte $23,$13,$10,$83,$01,$B0,$24,$0D,$E6,$05,$31,$84,$6F,$30,$31,$A8
        .byte $18,$5A,$26,$F8,$39,$A6,$03,$84,$01,$E6,$16,$10,$83,$00,$F0,$23
        .byte $06,$10,$83,$01,$A0,$25,$E1,$39,$A6,$03,$84,$FE,$97,$A0,$A6,$03
        .byte $84,$01,$E6,$16,$DD,$A4,$D6,$B8,$50,$1D,$D3,$A4,$84,$01,$9A,$A0
        .byte $A7,$03,$E7,$16,$D6,$B9,$50,$1D,$E3,$13,$84,$01,$ED,$13,$39,$EC
        .byte $1E,$E3,$14,$ED,$14,$E6,$1E,$1D,$A9,$13,$84,$01,$A7,$13,$A6,$03
        .byte $84,$FE,$97,$A0,$EC,$84,$E3,$16,$ED,$16,$E6,$84,$1D,$A9,$03,$84
        .byte $01,$9A,$A0,$A7,$03,$39,$10,$AE,$88,$1E,$A6,$30,$85,$40,$27,$5F
        .byte $CE,$73,$02,$4F,$97,$A4,$97,$A5,$E6,$13,$A6,$09,$A0,$A8,$2A,$C9
        .byte $00,$54,$24,$06,$C6,$02,$D7,$A4,$0C,$A5,$E6,$09,$E1,$A8,$2A,$24
        .byte $01,$40,$84,$F0,$97,$A0,$A6,$03,$84,$01,$E6,$0A,$E0,$A8,$2B,$89
        .byte $00,$44,$24,$04,$0C,$A4,$0C,$A5,$A6,$0A,$A1,$A8,$2B,$24,$01,$50
        .byte $54,$54,$54,$54,$DB,$A0,$4F,$E6,$CB,$0A,$A5,$26,$06,$D7,$A5,$C6
        .byte $04,$D0,$A5,$CE,$71,$23,$96,$A4,$EB,$C6,$C4,$0F,$E7,$88,$18,$39

; 사분면의 첫 방향. 인덱스 b1 = 표적의 -$0C 가 더 큼, b0 = -$0A 가 더 큼
; [en_quadrant_base]
        .byte $00,$04,$0C,$08            ; 7123

; 6809 코드 7127-7201, 실행되지 않음: en_move_script (code0/enemy_helpers.asm), en_shake_grow (code0/enemy_helpers.asm), en_shake_apply
; (code0/enemy_helpers.asm), en_shake_shrink (code0/enemy_helpers.asm), en_speed_to_target (code5/enemy_helpers.asm)
        .byte $0F,$A1,$A6,$88,$1D,$27,$38,$6A,$88,$1D,$26,$33,$EE,$06,$A6,$C4
        .byte $26,$1C,$E6,$41,$C5,$10,$27,$04,$6F,$1E,$6F,$1F,$C5,$20,$27,$04
        .byte $6F,$84,$6F,$01,$C4,$8F,$DA,$A1,$D7,$A1,$EE,$42,$A6,$C4,$A7,$88
        .byte $1D,$27,$0A,$EC,$41,$ED,$1E,$EC,$43,$ED,$84,$33,$45,$EF,$06,$39
        .byte $0F,$A1,$A6,$88,$12,$E6,$88,$12,$2A,$01,$40,$A1,$88,$13,$25,$04
        .byte $0C,$A1,$20,$0B,$E6,$88,$12,$2B,$04,$CB,$01,$20,$02,$CB,$FF,$50
        .byte $E7,$88,$12,$EB,$14,$E7,$14,$39,$0F,$A1,$E6,$88,$12,$26,$03,$0C
        .byte $A1,$39,$2B,$04,$CB,$FF,$20,$E7,$CB,$01,$20,$E3,$10,$AE,$88,$1E
        .byte $0F,$A4,$A6,$14,$A0,$34,$24,$03,$40,$0C,$A4,$97,$A6,$0F,$A5,$E6
        .byte $16,$E0,$36,$24,$03,$0C,$A5,$50,$D7,$A7,$CE,$74,$2B,$84,$F0,$54
        .byte $54,$54,$54,$D7,$A0,$9B,$A0,$1F,$89,$4F,$58,$49,$EC,$CB,$0D,$A4
        .byte $26,$05,$43,$53,$C3,$00,$01,$ED,$06,$96,$A7,$D6,$A6,$84,$F0,$54
        .byte $54,$54,$54,$D7,$A0,$9B,$A0,$1F,$89,$4F,$58,$49,$EC,$CB,$0D,$A5
        .byte $26,$05,$43,$53,$C3,$00,$01,$ED,$88,$12,$39

; bankB_colors_and_shots - 시작 주소 $7202, 뱅크 B
; 팔레트 애니메이션 스크립트와 탄의 모양 데이터.

; 돌아야 할 단계 수(turn_amount, D3A9). 행: 지금 방향, 열: 원하는 방향; 부호 있음, -7 ~ 8.
; [turn_table]
        .byte $00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF ; 7202  방향 0
        .byte $FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE ; 7212  방향 1
        .byte $FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD ; 7222  방향 2
        .byte $FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC ; 7232  방향 3
        .byte $FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB ; 7242  방향 4
        .byte $FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA ; 7252  방향 5
        .byte $FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08,$F9 ; 7262  방향 6
        .byte $F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07,$08 ; 7272  방향 7
        .byte $08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06,$07 ; 7282  방향 8
        .byte $07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05,$06 ; 7292  방향 9
        .byte $06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04,$05 ; 72A2  방향 A
        .byte $05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03,$04 ; 72B2  방향 B
        .byte $04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02,$03 ; 72C2  방향 C
        .byte $03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01,$02 ; 72D2  방향 D
        .byte $02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00,$01 ; 72E2  방향 E
        .byte $01,$02,$03,$04,$05,$06,$07,$08,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$00 ; 72F2  방향 F

; 사분면 안의 각도, 0-4 (en_direction_to_target, bB:70C3). 행: -$0C 축의 거리 / 16, 열: -$0A 축의 거리 / 16.
; [angle_table]
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7302  거리 00
        .byte $04,$02,$01,$01,$01,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7312  거리 10
        .byte $04,$03,$02,$02,$01,$01,$01,$01,$01,$01,$01,$00,$00,$00,$00,$00 ; 7322  거리 20
        .byte $04,$03,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7332  거리 30
        .byte $04,$03,$03,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7342  거리 40
        .byte $04,$04,$03,$03,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01,$01 ; 7352  거리 50
        .byte $04,$04,$03,$03,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01,$01,$01 ; 7362  거리 60
        .byte $04,$04,$03,$03,$03,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01,$01 ; 7372  거리 70
        .byte $04,$04,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$01,$01,$01,$01 ; 7382  거리 80
        .byte $04,$04,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02,$01,$01 ; 7392  거리 90
        .byte $04,$04,$04,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02,$01 ; 73A2  거리 A0
        .byte $04,$04,$04,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02,$02 ; 73B2  거리 B0
        .byte $04,$04,$04,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02,$02 ; 73C2  거리 C0
        .byte $04,$04,$04,$03,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02 ; 73D2  거리 D0
        .byte $04,$04,$04,$03,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02,$02 ; 73E2  거리 E0
        .byte $04,$04,$04,$03,$03,$03,$03,$03,$03,$03,$02,$02,$02,$02,$02,$02 ; 73F2  거리 F0

; 내구력에 따른 유형 $3A 의 그림당 프레임 수(EB76)
; [boss_3a_pulse_frames]
        .byte $02,$02,$03,$04,$05,$06,$07,$08 ; 7402  내구력 0 이상
        .byte $09,$0A,$0B,$0C,$0D,$0E,$0F,$10 ; 740A  내구력 8 이상
        .byte $11,$12,$13,$14,$15,$16,$17,$18 ; 7412  내구력 16 이상
        .byte $1A,$1C,$1E,$20,$22,$24,$26,$28 ; 741A  내구력 24 이상
        .byte $2A,$2C,$2E,$30,$32,$34,$36,$38 ; 7422  내구력 32 이상
        .byte $3A                        ; 742A  내구력 40 이상

; 표적 쪽으로의 속도 변화, 1/256 픽셀(en_speed_to_target, bB:71C1). 자기 축의 거리 16 픽셀마다 두 줄, 열: 다른 축의 거리 / 16.
; [pull_table]
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 742B  자기 축 거리 00
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 743B  다른 축 거리 80 이상
        .dbyt $0040,$0030,$0026,$0013,$000B,$0007,$0005,$0003 ; 744B  자기 축 거리 10
        .dbyt $0002,$0002,$0001,$0001,$0001,$0001,$0000,$0000 ; 745B  다른 축 거리 80 이상
        .dbyt $0030,$0026,$0018,$000E,$0009,$0006,$0004,$0003 ; 746B  자기 축 거리 20
        .dbyt $0002,$0002,$0001,$0001,$0001,$0001,$0000,$0000 ; 747B  다른 축 거리 80 이상
        .dbyt $0015,$0013,$000E,$000A,$0007,$0005,$0004,$0003 ; 748B  자기 축 거리 30
        .dbyt $0002,$0002,$0001,$0001,$0001,$0001,$0000,$0000 ; 749B  다른 축 거리 80 이상
        .dbyt $000C,$000B,$0009,$0007,$0006,$0004,$0003,$0002 ; 74AB  자기 축 거리 40
        .dbyt $0002,$0001,$0001,$0001,$0001,$0001,$0000,$0000 ; 74BB  다른 축 거리 80 이상
        .dbyt $0007,$0007,$0006,$0005,$0004,$0003,$0003,$0002 ; 74CB  자기 축 거리 50
        .dbyt $0002,$0001,$0001,$0001,$0001,$0000,$0000,$0000 ; 74DB  다른 축 거리 80 이상
        .dbyt $0005,$0005,$0004,$0004,$0003,$0003,$0002,$0002 ; 74EB  자기 축 거리 60
        .dbyt $0001,$0001,$0001,$0001,$0001,$0000,$0000,$0000 ; 74FB  다른 축 거리 80 이상
        .dbyt $0003,$0003,$0003,$0003,$0002,$0002,$0002,$0001 ; 750B  자기 축 거리 70
        .dbyt $0001,$0001,$0001,$0001,$0000,$0000,$0000,$0000 ; 751B  다른 축 거리 80 이상
        .dbyt $0003,$0002,$0002,$0002,$0002,$0002,$0001,$0001 ; 752B  자기 축 거리 80
        .dbyt $0001,$0001,$0001,$0001,$0000,$0000,$0000,$0000 ; 753B  다른 축 거리 80 이상
        .dbyt $0002,$0002,$0002,$0002,$0001,$0001,$0001,$0001 ; 754B  자기 축 거리 90
        .dbyt $0001,$0001,$0001,$0000,$0000,$0000,$0000,$0000 ; 755B  다른 축 거리 80 이상
        .dbyt $0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001 ; 756B  자기 축 거리 A0
        .dbyt $0001,$0001,$0000,$0000,$0000,$0000,$0000,$0000 ; 757B  다른 축 거리 80 이상
        .dbyt $0001,$0001,$0001,$0001,$0001,$0001,$0001,$0001 ; 758B  자기 축 거리 B0
        .dbyt $0001,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 759B  다른 축 거리 80 이상
        .dbyt $0001,$0001,$0001,$0001,$0001,$0001,$0001,$0000 ; 75AB  자기 축 거리 C0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75BB  다른 축 거리 80 이상
        .dbyt $0001,$0001,$0001,$0001,$0001,$0000,$0000,$0000 ; 75CB  자기 축 거리 D0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75DB  다른 축 거리 80 이상
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75EB  자기 축 거리 E0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 75FB  다른 축 거리 80 이상
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 760B  자기 축 거리 F0
        .dbyt $0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000 ; 761B  다른 축 거리 80 이상

; 스테이지 0 (CC80)
; 색 순환(C9AC 가 시작, CA00 이 진행). 스크립트: 색 번호(b0-4, b5 = 칩 2), 이어서 weapon_box_colors 와 같은 단계와 끝 기록.
; [stage0_cycles_list]
        .dbyt $763B                      ; 762B  -> stage0_cycles_0  색 23, 칩 1
        .dbyt $764C                      ; 762D  -> stage0_cycles_1  색 24, 칩 1
        .dbyt $765D                      ; 762F  -> stage0_cycles_2  색 17, 칩 2
        .dbyt $7674                      ; 7631  -> stage0_cycles_3  색 18, 칩 2
        .dbyt $768B                      ; 7633  -> stage0_cycles_4  색 19, 칩 2
        .dbyt $76A2                      ; 7635  -> stage0_cycles_5  색 20, 칩 2
        .dbyt $76B9                      ; 7637  -> stage0_cycles_6  색 21, 칩 2
        .dbyt $76D0                      ; 7639  -> stage0_cycles_7  색 22, 칩 2
; [stage0_cycles_0]
        .byte $17                        ; 763B  색 23, 칩 1
; [stage0_cycles_0_loop]
        .byte $08,$59,$46,$08,$5D,$65,$08,$59,$46 ; 763C
        .byte $08,$61,$65                ; 7645
        .byte $00,$00                    ; 7648  끝 기록
        .dbyt $763C                      ; 764A  -> stage0_cycles_0_loop
; [stage0_cycles_1]
        .byte $18                        ; 764C  색 24, 칩 1
; [stage0_cycles_1_loop]
        .byte $08,$61,$64,$08,$61,$66,$08,$61,$65 ; 764D
        .byte $08,$61,$46                ; 7656
        .byte $00,$00                    ; 7659  끝 기록
        .dbyt $764D                      ; 765B  -> stage0_cycles_1_loop
; [stage0_cycles_2]
        .byte $31                        ; 765D  색 17, 칩 2
; [stage0_cycles_2_loop]
        .byte $08,$35,$26,$08,$39,$28,$08,$39,$2A ; 765E
        .byte $08,$3D,$2C,$08,$39,$2A,$08,$39,$28 ; 7667
        .byte $00,$00                    ; 7670  끝 기록
        .dbyt $765E                      ; 7672  -> stage0_cycles_2_loop
; [stage0_cycles_3]
        .byte $32                        ; 7674  색 18, 칩 2
; [stage0_cycles_3_loop]
        .byte $08,$39,$46,$08,$31,$49,$08,$31,$4B ; 7675
        .byte $08,$2D,$4C,$08,$31,$4B,$08,$31,$49 ; 767E
        .byte $00,$00                    ; 7687  끝 기록
        .dbyt $7675                      ; 7689  -> stage0_cycles_3_loop
; [stage0_cycles_4]
        .byte $33                        ; 768B  색 19, 칩 2
; [stage0_cycles_4_loop]
        .byte $08,$41,$67,$08,$45,$6A,$08,$45,$6C ; 768C
        .byte $08,$49,$8E,$08,$45,$6C,$08,$45,$6A ; 7695
        .byte $00,$00                    ; 769E  끝 기록
        .dbyt $768C                      ; 76A0  -> stage0_cycles_4_loop
; [stage0_cycles_5]
        .byte $34                        ; 76A2  색 20, 칩 2
; [stage0_cycles_5_loop]
        .byte $08,$45,$A8,$08,$49,$AA,$08,$4D,$AC ; 76A3
        .byte $08,$51,$AE,$08,$4D,$AC,$08,$49,$AA ; 76AC
        .byte $00,$00                    ; 76B5  끝 기록
        .dbyt $76A3                      ; 76B7  -> stage0_cycles_5_loop
; [stage0_cycles_6]
        .byte $35                        ; 76B9  색 21, 칩 2
; [stage0_cycles_6_loop]
        .byte $08,$56,$2B,$08,$56,$2D,$08,$56,$2F ; 76BA
        .byte $08,$4A,$31,$08,$56,$2F,$08,$56,$2D ; 76C3
        .byte $00,$00                    ; 76CC  끝 기록
        .dbyt $76BA                      ; 76CE  -> stage0_cycles_6_loop
; [stage0_cycles_7]
        .byte $36                        ; 76D0  색 22, 칩 2
; [stage0_cycles_7_loop]
        .byte $08,$5D,$6E,$08,$5D,$B2,$08,$5D,$F5 ; 76D1
        .byte $08,$5E,$55,$08,$5D,$F2,$08,$5D,$B2 ; 76DA
        .byte $00,$00                    ; 76E3  끝 기록
        .dbyt $76D1                      ; 76E5  -> stage0_cycles_7_loop

; 스테이지 2 (CC90)
; [stage2_cycles_list]
        .dbyt $770F                      ; 76E7  -> stage2_cycles_0  색 6, 칩 1
        .dbyt $7744                      ; 76E9  -> stage2_cycles_1  색 7, 칩 1
        .dbyt $7779                      ; 76EB  -> stage2_cycles_2  색 17, 칩 2
        .dbyt $778D                      ; 76ED  -> stage2_cycles_3  색 18, 칩 2
        .dbyt $77A1                      ; 76EF  -> stage2_cycles_4  색 19, 칩 2
        .dbyt $77B5                      ; 76F1  -> stage2_cycles_5  색 20, 칩 2
        .dbyt $77C9                      ; 76F3  -> stage2_cycles_6  색 21, 칩 2
        .dbyt $77DD                      ; 76F5  -> stage2_cycles_7  색 22, 칩 2
        .dbyt $77F1                      ; 76F7  -> stage2_cycles_8  색 23, 칩 2
        .dbyt $7805                      ; 76F9  -> stage2_cycles_9  색 24, 칩 2
        .dbyt $7819                      ; 76FB  -> stage2_cycles_10  색 25, 칩 2
        .dbyt $782D                      ; 76FD  -> stage2_cycles_11  색 26, 칩 2
        .dbyt $7841                      ; 76FF  -> stage2_cycles_12  색 27, 칩 2
        .dbyt $7855                      ; 7701  -> stage2_cycles_13  색 28, 칩 2
        .dbyt $7869                      ; 7703  -> stage2_cycles_14  색 29, 칩 2
        .dbyt $787D                      ; 7705  -> stage2_cycles_15  색 30, 칩 2
        .dbyt $7891                      ; 7707  -> stage2_cycles_16  색 31, 칩 2
        .dbyt $78A5                      ; 7709  -> stage2_cycles_17  색 23, 칩 1
        .dbyt $78B3                      ; 770B  -> stage2_cycles_18  색 24, 칩 1
        .dbyt $78C1                      ; 770D  -> stage2_cycles_19  색 30, 칩 1
; [stage2_cycles_0]
        .byte $06                        ; 770F  색 6, 칩 1
; [stage2_cycles_0_loop]
        .byte $04,$20,$00,$04,$28,$20,$04,$34,$60 ; 7710
        .byte $04,$40,$A0,$04,$48,$E0,$04,$61,$20 ; 7719
        .byte $04,$6D,$60,$04,$75,$A0,$04,$7E,$00 ; 7722
        .byte $04,$75,$A0,$04,$6D,$60,$04,$61,$20 ; 772B
        .byte $04,$48,$E0,$04,$40,$A0,$04,$34,$60 ; 7734
        .byte $04,$28,$20                ; 773D
        .byte $00,$00                    ; 7740  끝 기록
        .dbyt $7710                      ; 7742  -> stage2_cycles_0_loop
; [stage2_cycles_1]
        .byte $07                        ; 7744  색 7, 칩 1
; [stage2_cycles_1_loop]
        .byte $02,$00,$06,$02,$00,$0A,$02,$00,$0E ; 7745
        .byte $02,$00,$14,$02,$00,$17,$02,$00,$BB ; 774E
        .byte $02,$01,$9E,$02,$02,$1F,$02,$03,$5F ; 7757
        .byte $02,$02,$1F,$02,$01,$9E,$02,$00,$BB ; 7760
        .byte $02,$00,$17,$02,$00,$14,$02,$00,$0E ; 7769
        .byte $02,$00,$0A                ; 7772
        .byte $00,$00                    ; 7775  끝 기록
        .dbyt $7745                      ; 7777  -> stage2_cycles_1_loop
; [stage2_cycles_2]
        .byte $31                        ; 7779  색 17, 칩 2
        .byte $30,$00,$00,$10,$0C,$63,$10,$1C,$E7 ; 777A
        .byte $0C,$29,$4A,$0C,$39,$CE    ; 7783
; [stage2_cycles_2_end]
        .byte $00,$00                    ; 7789  끝 기록: 여기서 멈춤
        .dbyt $7789                      ; 778B  -> stage2_cycles_2_end
; [stage2_cycles_3]
        .byte $32                        ; 778D  색 18, 칩 2
        .byte $30,$00,$00,$10,$0C,$63,$10,$18,$C6 ; 778E
        .byte $0C,$25,$29,$0C,$31,$8C    ; 7797
; [stage2_cycles_3_end]
        .byte $00,$00                    ; 779D  끝 기록: 여기서 멈춤
        .dbyt $779D                      ; 779F  -> stage2_cycles_3_end
; [stage2_cycles_4]
        .byte $33                        ; 77A1  색 19, 칩 2
        .byte $30,$00,$00,$10,$14,$A5,$10,$2D,$6B ; 77A2
        .byte $0C,$42,$10,$0C,$5E,$F7    ; 77AB
; [stage2_cycles_4_end]
        .byte $00,$00                    ; 77B1  끝 기록: 여기서 멈춤
        .dbyt $77B1                      ; 77B3  -> stage2_cycles_4_end
; [stage2_cycles_5]
        .byte $34                        ; 77B5  색 20, 칩 2
        .byte $30,$00,$00,$10,$10,$84,$10,$21,$08 ; 77B6
        .byte $0C,$31,$8C,$0C,$46,$31    ; 77BF
; [stage2_cycles_5_end]
        .byte $00,$00                    ; 77C5  끝 기록: 여기서 멈춤
        .dbyt $77C5                      ; 77C7  -> stage2_cycles_5_end
; [stage2_cycles_6]
        .byte $35                        ; 77C9  색 21, 칩 2
        .byte $30,$00,$00,$10,$08,$42,$10,$0C,$63 ; 77CA
        .byte $0C,$14,$A5,$0C,$1C,$E7    ; 77D3
; [stage2_cycles_6_end]
        .byte $00,$00                    ; 77D9  끝 기록: 여기서 멈춤
        .dbyt $77D9                      ; 77DB  -> stage2_cycles_6_end
; [stage2_cycles_7]
        .byte $36                        ; 77DD  색 22, 칩 2
        .byte $30,$00,$00,$10,$0C,$63,$10,$14,$A5 ; 77DE
        .byte $0C,$21,$08,$0C,$29,$4A    ; 77E7
; [stage2_cycles_7_end]
        .byte $00,$00                    ; 77ED  끝 기록: 여기서 멈춤
        .dbyt $77ED                      ; 77EF  -> stage2_cycles_7_end
; [stage2_cycles_8]
        .byte $37                        ; 77F1  색 23, 칩 2
        .byte $30,$00,$00,$10,$0C,$63,$10,$1C,$E7 ; 77F2
        .byte $0C,$29,$4A,$0C,$35,$AD    ; 77FB
; [stage2_cycles_8_end]
        .byte $00,$00                    ; 7801  끝 기록: 여기서 멈춤
        .dbyt $7801                      ; 7803  -> stage2_cycles_8_end
; [stage2_cycles_9]
        .byte $38                        ; 7805  색 24, 칩 2
        .byte $30,$00,$00,$10,$0C,$84,$10,$18,$E8 ; 7806
        .byte $0C,$25,$4C,$0C,$31,$CF    ; 780F
; [stage2_cycles_9_end]
        .byte $00,$00                    ; 7815  끝 기록: 여기서 멈춤
        .dbyt $7815                      ; 7817  -> stage2_cycles_9_end
; [stage2_cycles_10]
        .byte $39                        ; 7819  색 25, 칩 2
        .byte $30,$00,$00,$10,$00,$45,$10,$00,$8A ; 781A
        .byte $0C,$00,$D0,$0C,$01,$35    ; 7823
; [stage2_cycles_10_end]
        .byte $00,$00                    ; 7829  끝 기록: 여기서 멈춤
        .dbyt $7829                      ; 782B  -> stage2_cycles_10_end
; [stage2_cycles_11]
        .byte $3A                        ; 782D  색 26, 칩 2
        .byte $30,$00,$00,$10,$04,$06,$10,$08,$0D ; 782E
        .byte $0C,$0C,$13,$0C,$10,$1A    ; 7837
; [stage2_cycles_11_end]
        .byte $00,$00                    ; 783D  끝 기록: 여기서 멈춤
        .dbyt $783D                      ; 783F  -> stage2_cycles_11_end
; [stage2_cycles_12]
        .byte $3B                        ; 7841  색 27, 칩 2
        .byte $30,$00,$00,$10,$00,$05,$10,$00,$29 ; 7842
        .byte $0C,$00,$4D,$0C,$00,$71    ; 784B
; [stage2_cycles_12_end]
        .byte $00,$00                    ; 7851  끝 기록: 여기서 멈춤
        .dbyt $7851                      ; 7853  -> stage2_cycles_12_end
; [stage2_cycles_13]
        .byte $3C                        ; 7855  색 28, 칩 2
        .byte $30,$00,$00,$10,$00,$42,$10,$00,$A4 ; 7856
        .byte $0C,$01,$06,$0C,$01,$47    ; 785F
; [stage2_cycles_13_end]
        .byte $00,$00                    ; 7865  끝 기록: 여기서 멈춤
        .dbyt $7865                      ; 7867  -> stage2_cycles_13_end
; [stage2_cycles_14]
        .byte $3D                        ; 7869  색 29, 칩 2
        .byte $30,$00,$00,$10,$14,$62,$10,$24,$83 ; 786A
        .byte $0C,$3C,$C4,$0C,$4D,$05    ; 7873
; [stage2_cycles_14_end]
        .byte $00,$00                    ; 7879  끝 기록: 여기서 멈춤
        .dbyt $7879                      ; 787B  -> stage2_cycles_14_end
; [stage2_cycles_15]
        .byte $3E                        ; 787D  색 30, 칩 2
        .byte $30,$00,$00,$10,$20,$60,$10,$3C,$A1 ; 787E
        .byte $0C,$59,$02,$0C,$75,$63    ; 7887
; [stage2_cycles_15_end]
        .byte $00,$00                    ; 788D  끝 기록: 여기서 멈춤
        .dbyt $788D                      ; 788F  -> stage2_cycles_15_end
; [stage2_cycles_16]
        .byte $3F                        ; 7891  색 31, 칩 2
        .byte $30,$00,$00,$10,$00,$04,$10,$00,$08 ; 7892
        .byte $0C,$00,$0C,$0C,$00,$11    ; 789B
; [stage2_cycles_16_end]
        .byte $00,$00                    ; 78A1  끝 기록: 여기서 멈춤
        .dbyt $78A1                      ; 78A3  -> stage2_cycles_16_end
; [stage2_cycles_17]
        .byte $17                        ; 78A5  색 23, 칩 1
; [stage2_cycles_17_loop]
        .byte $07,$51,$89,$07,$45,$8A,$07,$4D,$AA ; 78A6
        .byte $00,$00                    ; 78AF  끝 기록
        .dbyt $78A6                      ; 78B1  -> stage2_cycles_17_loop
; [stage2_cycles_18]
        .byte $18                        ; 78B3  색 24, 칩 1
; [stage2_cycles_18_loop]
        .byte $07,$61,$64,$07,$59,$64,$07,$54,$AC ; 78B4
        .byte $00,$00                    ; 78BD  끝 기록
        .dbyt $78B4                      ; 78BF  -> stage2_cycles_18_loop
; [stage2_cycles_19]
        .byte $1E                        ; 78C1  색 30, 칩 1
; [stage2_cycles_19_loop]
        .byte $07,$5A,$12,$07,$59,$52,$07,$4E,$F6 ; 78C2
        .byte $00,$00                    ; 78CB  끝 기록
        .dbyt $78C2                      ; 78CD  -> stage2_cycles_19_loop

; 스테이지 3 (CC98)
; [stage3_cycles_list]
        .dbyt $78DF                      ; 78CF  -> stage3_cycles_0  색 21, 칩 2
        .dbyt $78F0                      ; 78D1  -> stage3_cycles_1  색 22, 칩 2
        .dbyt $7901                      ; 78D3  -> stage3_cycles_2  색 23, 칩 2
        .dbyt $7912                      ; 78D5  -> stage3_cycles_3  색 29, 칩 2
        .dbyt $7923                      ; 78D7  -> stage3_cycles_4  색 30, 칩 2
        .dbyt $7934                      ; 78D9  -> stage3_cycles_5  색 31, 칩 2
        .dbyt $7945                      ; 78DB  -> stage3_cycles_6  색 25, 칩 1
        .dbyt $7950                      ; 78DD  -> stage3_cycles_7  색 26, 칩 1
; [stage3_cycles_0]
        .byte $35                        ; 78DF  색 21, 칩 2
; [stage3_cycles_0_loop]
        .byte $07,$5E,$F5,$07,$56,$71,$07,$5E,$F5 ; 78E0
        .byte $07,$56,$71                ; 78E9
        .byte $00,$00                    ; 78EC  끝 기록
        .dbyt $78E0                      ; 78EE  -> stage3_cycles_0_loop
; [stage3_cycles_1]
        .byte $36                        ; 78F0  색 22, 칩 2
; [stage3_cycles_1_loop]
        .byte $07,$56,$71,$07,$5E,$F5,$07,$56,$71 ; 78F1
        .byte $07,$5E,$F5                ; 78FA
        .byte $00,$00                    ; 78FD  끝 기록
        .dbyt $78F1                      ; 78FF  -> stage3_cycles_1_loop
; [stage3_cycles_2]
        .byte $37                        ; 7901  색 23, 칩 2
; [stage3_cycles_2_loop]
        .byte $07,$52,$6F,$07,$4D,$CD,$07,$4E,$0C ; 7902
        .byte $07,$4E,$0C                ; 790B
        .byte $00,$00                    ; 790E  끝 기록
        .dbyt $7902                      ; 7910  -> stage3_cycles_2_loop
; [stage3_cycles_3]
        .byte $3D                        ; 7912  색 29, 칩 2
; [stage3_cycles_3_loop]
        .byte $07,$4E,$0E,$07,$56,$71,$07,$4E,$0E ; 7913
        .byte $07,$4D,$CD                ; 791C
        .byte $00,$00                    ; 791F  끝 기록
        .dbyt $7913                      ; 7921  -> stage3_cycles_3_loop
; [stage3_cycles_4]
        .byte $3E                        ; 7923  색 30, 칩 2
; [stage3_cycles_4_loop]
        .byte $07,$4E,$0C,$07,$4E,$0E,$07,$52,$6F ; 7924
        .byte $07,$4E,$0E                ; 792D
        .byte $00,$00                    ; 7930  끝 기록
        .dbyt $7924                      ; 7932  -> stage3_cycles_4_loop
; [stage3_cycles_5]
        .byte $3F                        ; 7934  색 31, 칩 2
; [stage3_cycles_5_loop]
        .byte $07,$4D,$CD,$07,$4E,$0C,$07,$4D,$CD ; 7935
        .byte $07,$52,$6F                ; 793E
        .byte $00,$00                    ; 7941  끝 기록
        .dbyt $7935                      ; 7943  -> stage3_cycles_5_loop
; [stage3_cycles_6]
        .byte $19                        ; 7945  색 25, 칩 1
; [stage3_cycles_6_loop]
        .byte $07,$56,$92,$07,$56,$2C    ; 7946
        .byte $00,$00                    ; 794C  끝 기록
        .dbyt $7946                      ; 794E  -> stage3_cycles_6_loop
; [stage3_cycles_7]
        .byte $1A                        ; 7950  색 26, 칩 1
; [stage3_cycles_7_loop]
        .byte $07,$56,$2C,$07,$56,$92    ; 7951
        .byte $00,$00                    ; 7957  끝 기록
        .dbyt $7951                      ; 7959  -> stage3_cycles_7_loop

; 스테이지 5 (CCA0)
; [stage5_cycles_list]
        .dbyt $7963                      ; 795B  -> stage5_cycles_0  색 29, 칩 2
        .dbyt $7992                      ; 795D  -> stage5_cycles_1  색 30, 칩 2
        .dbyt $770F                      ; 795F  -> stage2_cycles_0  색 6, 칩 1
        .dbyt $7744                      ; 7961  -> stage2_cycles_1  색 7, 칩 1
; [stage5_cycles_0]
        .byte $3D                        ; 7963  색 29, 칩 2
; [stage5_cycles_0_loop]
        .byte $08,$28,$20,$08,$2C,$20,$08,$30,$20 ; 7964
        .byte $08,$34,$20,$08,$38,$20,$08,$3C,$20 ; 796D
        .byte $08,$40,$20,$08,$44,$20,$08,$40,$20 ; 7976
        .byte $08,$3C,$20,$08,$38,$20,$08,$34,$20 ; 797F
        .byte $08,$30,$20,$08,$2C,$20    ; 7988
        .byte $00,$00                    ; 798E  끝 기록
        .dbyt $7964                      ; 7990  -> stage5_cycles_0_loop
; [stage5_cycles_1]
        .byte $3E                        ; 7992  색 30, 칩 2
; [stage5_cycles_1_loop]
        .byte $08,$18,$82,$08,$18,$A2,$08,$18,$C2 ; 7993
        .byte $08,$18,$E2,$08,$19,$02,$08,$19,$22 ; 799C
        .byte $08,$19,$42,$08,$19,$62,$08,$19,$42 ; 79A5
        .byte $08,$19,$22,$08,$19,$02,$08,$18,$E2 ; 79AE
        .byte $08,$18,$C2,$08,$18,$A2    ; 79B7
        .byte $00,$00                    ; 79BD  끝 기록
        .dbyt $7993                      ; 79BF  -> stage5_cycles_1_loop

; 스크롤 거리 $440 부터의 스테이지 3: 고정된 색 세 개(CA89)
; [stage3_late_colors_list]
        .dbyt $79C7                      ; 79C1  -> stage3_late_colors_0  색 24, 칩 1
        .dbyt $79CF                      ; 79C3  -> stage3_late_colors_1  색 25, 칩 1
        .dbyt $79D7                      ; 79C5  -> stage3_late_colors_2  색 26, 칩 1
; [stage3_late_colors_0]
        .byte $18                        ; 79C7  색 24, 칩 1
        .byte $00,$2D,$54                ; 79C8  바뀌지 않음
; [stage3_late_colors_0_end]
        .byte $00,$00                    ; 79CB  끝 기록: 도달하지 않음
        .dbyt $79CB                      ; 79CD  -> stage3_late_colors_0_end
; [stage3_late_colors_1]
        .byte $19                        ; 79CF  색 25, 칩 1
        .byte $00,$21,$B5                ; 79D0  바뀌지 않음
; [stage3_late_colors_1_end]
        .byte $00,$00                    ; 79D3  끝 기록: 도달하지 않음
        .dbyt $79D3                      ; 79D5  -> stage3_late_colors_1_end
; [stage3_late_colors_2]
        .byte $1A                        ; 79D7  색 26, 칩 1
        .byte $00,$26,$14                ; 79D8  바뀌지 않음
; [stage3_late_colors_2_end]
        .byte $00,$00                    ; 79DB  끝 기록: 도달하지 않음
        .dbyt $79DB                      ; 79DD  -> stage3_late_colors_2_end

; 유형 $25 파괴됨(E109). 인덱스: 파괴된 표적 수, 저마다 스크립트 하나
; [target_25_cycles_list]
        .dbyt $79E7                      ; 79DF  -> target_25_cycles_0  색 31, 칩 2
        .dbyt $79FE                      ; 79E1  -> target_25_cycles_1  색 31, 칩 2
        .dbyt $7A15                      ; 79E3  -> target_25_cycles_2  색 31, 칩 2
        .dbyt $7A2C                      ; 79E5  -> target_25_cycles_3  색 31, 칩 2
; [target_25_cycles_0]
        .byte $3F                        ; 79E7  색 31, 칩 2
; [target_25_cycles_0_loop]
        .byte $08,$32,$6C,$08,$3A,$AC,$08,$2A,$F8 ; 79E8
        .byte $08,$3E,$C6,$08,$2A,$F8,$08,$3A,$AC ; 79F1
        .byte $00,$00                    ; 79FA  끝 기록
        .dbyt $79E8                      ; 79FC  -> target_25_cycles_0_loop
; [target_25_cycles_1]
        .byte $3F                        ; 79FE  색 31, 칩 2
; [target_25_cycles_1_loop]
        .byte $06,$50,$00,$06,$51,$E0,$06,$52,$C0 ; 79FF
        .byte $06,$50,$09,$06,$52,$C0,$06,$51,$E0 ; 7A08
        .byte $00,$00                    ; 7A11  끝 기록
        .dbyt $79FF                      ; 7A13  -> target_25_cycles_1_loop
; [target_25_cycles_2]
        .byte $3F                        ; 7A15  색 31, 칩 2
; [target_25_cycles_2_loop]
        .byte $04,$04,$F6,$04,$01,$D8,$04,$39,$97 ; 7A16
        .byte $04,$31,$59,$04,$39,$97,$04,$01,$D8 ; 7A1F
        .byte $00,$00                    ; 7A28  끝 기록
        .dbyt $7A16                      ; 7A2A  -> target_25_cycles_2_loop
; [target_25_cycles_3]
        .byte $3F                        ; 7A2C  색 31, 칩 2
; [target_25_cycles_3_loop]
        .byte $02,$5B,$36,$02,$4D,$CF,$02,$59,$C7 ; 7A2D
        .byte $02,$3A,$79,$02,$59,$C7,$02,$4D,$CF ; 7A36
        .byte $00,$00                    ; 7A3F  끝 기록
        .dbyt $7A2D                      ; 7A41  -> target_25_cycles_3_loop

; 보스 $15, $2D 가 싸움을 시작: 고정된 색 두 개(E17B E62E)
; [boss_fight_colors_list]
        .dbyt $7A47                      ; 7A43  -> boss_fight_colors_0  색 6, 칩 1
        .dbyt $7A4F                      ; 7A45  -> boss_fight_colors_1  색 7, 칩 1
; [boss_fight_colors_0]
        .byte $06                        ; 7A47  색 6, 칩 1
        .byte $01,$2D,$20                ; 7A48
; [boss_fight_colors_0_end]
        .byte $00,$00                    ; 7A4B  끝 기록: 여기서 멈춤
        .dbyt $7A4B                      ; 7A4D  -> boss_fight_colors_0_end
; [boss_fight_colors_1]
        .byte $07                        ; 7A4F  색 7, 칩 1
        .byte $01,$3D,$60                ; 7A50
; [boss_fight_colors_1_end]
        .byte $00,$00                    ; 7A53  끝 기록: 여기서 멈춤
        .dbyt $7A53                      ; 7A55  -> boss_fight_colors_1_end

; 유형 $3A, 보통(EA16); enemy_color_step 이 진행
; [boss_3a_colors]
        .byte $08                        ; 7A57  색 8, 칩 1
; [boss_3a_colors_loop]
        .byte $03,$2D,$7F                ; 7A58
; [boss_3a_colors_step1]
        .byte $03,$29,$5E,$03,$25,$3B,$03,$21,$18 ; 7A5B
        .byte $03,$1C,$F5,$03,$14,$B2,$03,$0C,$6F ; 7A64
        .byte $03,$00,$0D,$03,$0C,$6F,$03,$14,$B2 ; 7A6D
        .byte $03,$1C,$F5,$03,$21,$18,$03,$25,$3B ; 7A76
        .byte $03,$29,$5E                ; 7A7F
        .byte $00,$00                    ; 7A82  끝 기록
        .dbyt $7A58                      ; 7A84  -> boss_3a_colors_loop

; 유형 $3A 가 맞은 뒤 다시 보통 순환으로(EA92)
; [boss_3a_hit_colors]
        .byte $08                        ; 7A86  색 8, 칩 1
        .byte $02,$68,$F0,$02,$2D,$7F,$02,$68,$F0 ; 7A87
        .byte $02,$2D,$7F,$02,$68,$F0    ; 7A90
        .byte $00,$00                    ; 7A96  끝 기록
        .dbyt $7A5B                      ; 7A98  -> boss_3a_colors_step1

; 유형 $3A, 마지막 국면(EA9B)
; [boss_3a_weak_colors]
        .byte $08                        ; 7A9A  색 8, 칩 1
; [boss_3a_weak_colors_loop]
        .byte $02,$04,$EB,$02,$00,$8E,$02,$00,$13 ; 7A9B
        .byte $02,$00,$1F,$02,$01,$DF,$02,$02,$1F ; 7AA4
        .byte $02,$2E,$9F,$02,$42,$BF,$02,$2E,$9F ; 7AAD
        .byte $02,$02,$1F,$02,$01,$DF,$02,$00,$1F ; 7AB6
        .byte $02,$00,$13,$02,$00,$8E    ; 7ABF
        .byte $00,$00                    ; 7AC5  끝 기록
        .dbyt $7A9B                      ; 7AC7  -> boss_3a_weak_colors_loop

; 유형 $20 (E4DF), 명중할 때마다 진행
; [car_colors]
        .byte $08                        ; 7AC9  색 8, 칩 1
        .byte $01,$31,$8C                ; 7ACA
        .byte $01,$29,$4F                ; 7ACD
        .byte $01,$25,$30                ; 7AD0
        .byte $01,$21,$11                ; 7AD3
        .byte $01,$1C,$F2                ; 7AD6
        .byte $01,$18,$D3                ; 7AD9
        .byte $01,$10,$94                ; 7ADC
        .byte $01,$08,$58                ; 7ADF
        .byte $00,$00,$1F                ; 7AE2  데이터 오류, 아마 눈에 띄는 영향 없음(analysis/bugs/enemies_b.md): 마지막 단계의 지속 시간이 0: 끝 기록으로 여겨져, 그 포인터를 다음 두 바이트에서 읽는다(1F7A, RAM)

; 스테이지 6, 셋째 구간(CB22)
; [stage6_end_cycle_list]
        .dbyt $7AE7                      ; 7AE5  -> stage6_end_cycle_0  색 27, 칩 1
; [stage6_end_cycle_0]
        .byte $1B                        ; 7AE7  색 27, 칩 1
; [stage6_end_cycle_0_loop]
        .byte $08,$25,$76,$08,$1D,$34,$08,$14,$F2 ; 7AE8
        .byte $08,$0C,$B0,$08,$04,$6E,$08,$0C,$B0 ; 7AF1
        .byte $08,$14,$F2,$08,$1D,$34    ; 7AFA
        .byte $00,$00                    ; 7B00  끝 기록
        .dbyt $7AE8                      ; 7B02  -> stage6_end_cycle_0_loop

; 유형 $34, 보통(ED98)
; [boss_34_cycle_list]
        .dbyt $7B08                      ; 7B04  -> boss_34_cycle_0  색 21, 칩 1

; 유형 $34 가 맞음(ED80); 보통 순환으로 이어짐
; [boss_34_hit_cycle_list]
        .dbyt $7B10                      ; 7B06  -> boss_34_hit_cycle_0  색 21, 칩 1
; [boss_34_cycle_0]
        .byte $15                        ; 7B08  색 21, 칩 1
; [boss_34_cycle_0_loop]
        .byte $FF,$5E,$F7                ; 7B09
; [boss_34_cycle_0_end]
        .byte $00,$00                    ; 7B0C  끝 기록: 여기서 멈춤
        .dbyt $7B0C                      ; 7B0E  -> boss_34_cycle_0_end
; [boss_34_hit_cycle_0]
        .byte $15                        ; 7B10  색 21, 칩 1
        .byte $02,$57,$3A,$02,$24,$FD,$02,$5D,$5E ; 7B11
        .byte $02,$24,$FD,$02,$57,$3A,$02,$24,$FD ; 7B1A
        .byte $02,$5D,$5E,$02,$24,$FD,$02,$57,$3A ; 7B23
        .byte $00,$00                    ; 7B2C  끝 기록
        .dbyt $7B09                      ; 7B2E  -> boss_34_cycle_0_loop

; 스테이지 6, 셋째 구간: 색 16 개가 단계별로 나타남(CB2A)
; [stage6_end_fade_in_list]
        .dbyt $7B50                      ; 7B30  -> stage6_end_fade_in_0  색 16, 칩 2
        .dbyt $7B58                      ; 7B32  -> stage6_end_fade_in_1  색 17, 칩 2
        .dbyt $7B6C                      ; 7B34  -> stage6_end_fade_in_2  색 18, 칩 2
        .dbyt $7B80                      ; 7B36  -> stage6_end_fade_in_3  색 19, 칩 2
        .dbyt $7B94                      ; 7B38  -> stage6_end_fade_in_4  색 20, 칩 2
        .dbyt $7BA8                      ; 7B3A  -> stage6_end_fade_in_5  색 21, 칩 2
        .dbyt $7BBC                      ; 7B3C  -> stage6_end_fade_in_6  색 22, 칩 2
        .dbyt $7BD0                      ; 7B3E  -> stage6_end_fade_in_7  색 23, 칩 2
        .dbyt $7BE4                      ; 7B40  -> stage6_end_fade_in_8  색 24, 칩 2
        .dbyt $7BF8                      ; 7B42  -> stage6_end_fade_in_9  색 25, 칩 2
        .dbyt $7C0C                      ; 7B44  -> stage6_end_fade_in_10  색 26, 칩 2
        .dbyt $7C20                      ; 7B46  -> stage6_end_fade_in_11  색 27, 칩 2
        .dbyt $7C34                      ; 7B48  -> stage6_end_fade_in_12  색 28, 칩 2
        .dbyt $7C48                      ; 7B4A  -> stage6_end_fade_in_13  색 29, 칩 2
        .dbyt $7C5C                      ; 7B4C  -> stage6_end_fade_in_14  색 30, 칩 2
        .dbyt $7C70                      ; 7B4E  -> stage6_end_fade_in_15  색 31, 칩 2
; [stage6_end_fade_in_0]
        .byte $30                        ; 7B50  색 16, 칩 2
        .byte $00,$00,$00                ; 7B51  바뀌지 않음
; [stage6_end_fade_in_0_end]
        .byte $00,$00                    ; 7B54  끝 기록: 도달하지 않음
        .dbyt $7B54                      ; 7B56  -> stage6_end_fade_in_0_end
; [stage6_end_fade_in_1]
        .byte $31                        ; 7B58  색 17, 칩 2
        .byte $30,$0C,$03,$30,$18,$26,$30,$1C,$27 ; 7B59
        .byte $30,$20,$48,$30,$28,$4A    ; 7B62
; [stage6_end_fade_in_1_end]
        .byte $00,$00                    ; 7B68  끝 기록: 여기서 멈춤
        .dbyt $7B68                      ; 7B6A  -> stage6_end_fade_in_1_end
; [stage6_end_fade_in_2]
        .byte $32                        ; 7B6C  색 18, 칩 2
        .byte $30,$08,$22,$30,$10,$44,$30,$18,$46 ; 7B6D
        .byte $30,$20,$68,$30,$2C,$6B    ; 7B76
; [stage6_end_fade_in_2_end]
        .byte $00,$00                    ; 7B7C  끝 기록: 여기서 멈춤
        .dbyt $7B7C                      ; 7B7E  -> stage6_end_fade_in_2_end
; [stage6_end_fade_in_3]
        .byte $33                        ; 7B80  색 19, 칩 2
        .byte $30,$08,$22,$30,$10,$44,$30,$18,$46 ; 7B81
        .byte $30,$20,$68,$30,$30,$8C    ; 7B8A
; [stage6_end_fade_in_3_end]
        .byte $00,$00                    ; 7B90  끝 기록: 여기서 멈춤
        .dbyt $7B90                      ; 7B92  -> stage6_end_fade_in_3_end
; [stage6_end_fade_in_4]
        .byte $34                        ; 7B94  색 20, 칩 2
        .byte $30,$08,$22,$30,$14,$45,$30,$1C,$67 ; 7B95
        .byte $30,$28,$8A,$30,$34,$AD    ; 7B9E
; [stage6_end_fade_in_4_end]
        .byte $00,$00                    ; 7BA4  끝 기록: 여기서 멈춤
        .dbyt $7BA4                      ; 7BA6  -> stage6_end_fade_in_4_end
; [stage6_end_fade_in_5]
        .byte $35                        ; 7BA8  색 21, 칩 2
        .byte $30,$10,$24,$30,$18,$46,$30,$20,$68 ; 7BA9
        .byte $30,$28,$8A,$30,$38,$CE    ; 7BB2
; [stage6_end_fade_in_5_end]
        .byte $00,$00                    ; 7BB8  끝 기록: 여기서 멈춤
        .dbyt $7BB8                      ; 7BBA  -> stage6_end_fade_in_5_end
; [stage6_end_fade_in_6]
        .byte $36                        ; 7BBC  색 22, 칩 2
        .byte $30,$10,$44,$30,$20,$68,$30,$28,$8A ; 7BBD
        .byte $30,$30,$AC,$30,$3C,$EF    ; 7BC6
; [stage6_end_fade_in_6_end]
        .byte $00,$00                    ; 7BCC  끝 기록: 여기서 멈춤
        .dbyt $7BCC                      ; 7BCE  -> stage6_end_fade_in_6_end
; [stage6_end_fade_in_7]
        .byte $37                        ; 7BD0  색 23, 칩 2
        .byte $30,$10,$44,$30,$20,$88,$30,$28,$AA ; 7BD1
        .byte $30,$30,$CC,$30,$41,$10    ; 7BDA
; [stage6_end_fade_in_7_end]
        .byte $00,$00                    ; 7BE0  끝 기록: 여기서 멈춤
        .dbyt $7BE0                      ; 7BE2  -> stage6_end_fade_in_7_end
; [stage6_end_fade_in_8]
        .byte $38                        ; 7BE4  색 24, 칩 2
        .byte $30,$08,$02,$30,$10,$04,$30,$14,$25 ; 7BE5
        .byte $30,$18,$26,$30,$24,$29    ; 7BEE
; [stage6_end_fade_in_8_end]
        .byte $00,$00                    ; 7BF4  끝 기록: 여기서 멈춤
        .dbyt $7BF4                      ; 7BF6  -> stage6_end_fade_in_8_end
; [stage6_end_fade_in_9]
        .byte $39                        ; 7BF8  색 25, 칩 2
        .byte $30,$04,$23,$30,$0C,$66,$30,$10,$A7 ; 7BF9
        .byte $30,$18,$C9,$30,$25,$2B    ; 7C02
; [stage6_end_fade_in_9_end]
        .byte $00,$00                    ; 7C08  끝 기록: 여기서 멈춤
        .dbyt $7C08                      ; 7C0A  -> stage6_end_fade_in_9_end
; [stage6_end_fade_in_10]
        .byte $3A                        ; 7C0C  색 26, 칩 2
        .byte $30,$0C,$44,$30,$18,$C8,$30,$21,$0A ; 7C0D
        .byte $30,$29,$4C,$30,$35,$AF    ; 7C16
; [stage6_end_fade_in_10_end]
        .byte $00,$00                    ; 7C1C  끝 기록: 여기서 멈춤
        .dbyt $7C1C                      ; 7C1E  -> stage6_end_fade_in_10_end
; [stage6_end_fade_in_11]
        .byte $3B                        ; 7C20  색 27, 칩 2
        .byte $30,$10,$84,$30,$21,$0A,$30,$29,$4C ; 7C21
        .byte $30,$31,$8E,$30,$42,$12    ; 7C2A
; [stage6_end_fade_in_11_end]
        .byte $00,$00                    ; 7C30  끝 기록: 여기서 멈춤
        .dbyt $7C30                      ; 7C32  -> stage6_end_fade_in_11_end
; [stage6_end_fade_in_12]
        .byte $3C                        ; 7C34  색 28, 칩 2
        .byte $30,$0C,$64,$30,$18,$C8,$30,$21,$0A ; 7C35
        .byte $30,$25,$2C,$30,$2D,$6F    ; 7C3E
; [stage6_end_fade_in_12_end]
        .byte $00,$00                    ; 7C44  끝 기록: 여기서 멈춤
        .dbyt $7C44                      ; 7C46  -> stage6_end_fade_in_12_end
; [stage6_end_fade_in_13]
        .byte $3D                        ; 7C48  색 29, 칩 2
        .byte $30,$10,$84,$30,$21,$08,$30,$2D,$6C ; 7C49
        .byte $30,$39,$D0,$30,$4E,$76    ; 7C52
; [stage6_end_fade_in_13_end]
        .byte $00,$00                    ; 7C58  끝 기록: 여기서 멈춤
        .dbyt $7C58                      ; 7C5A  -> stage6_end_fade_in_13_end
; [stage6_end_fade_in_14]
        .byte $3E                        ; 7C5C  색 30, 칩 2
        .byte $30,$10,$84,$30,$21,$08,$30,$29,$4B ; 7C5D
        .byte $30,$31,$8E,$30,$45,$D3    ; 7C66
; [stage6_end_fade_in_14_end]
        .byte $00,$00                    ; 7C6C  끝 기록: 여기서 멈춤
        .dbyt $7C6C                      ; 7C6E  -> stage6_end_fade_in_14_end
; [stage6_end_fade_in_15]
        .byte $3F                        ; 7C70  색 31, 칩 2
        .byte $00,$00,$01                ; 7C71  바뀌지 않음
; [stage6_end_fade_in_15_end]
        .byte $00,$00                    ; 7C74  끝 기록: 도달하지 않음
        .dbyt $7C74                      ; 7C76  -> stage6_end_fade_in_15_end

; 어트랙트 그림(picture_draw, 8448)
; [attract_picture_cycles_list]
        .dbyt $7C82                      ; 7C78  -> attract_picture_cycles_0  색 18, 칩 2
        .dbyt $7CA5                      ; 7C7A  -> attract_picture_cycles_1  색 23, 칩 2
        .dbyt $7CC8                      ; 7C7C  -> attract_picture_cycles_2  색 24, 칩 2
        .dbyt $7CEB                      ; 7C7E  -> attract_picture_cycles_3  색 25, 칩 2
        .dbyt $7D0E                      ; 7C80  -> attract_picture_cycles_4  색 27, 칩 2
; [attract_picture_cycles_0]
        .byte $32                        ; 7C82  색 18, 칩 2
; [attract_picture_cycles_0_loop]
        .byte $06,$00,$12,$06,$00,$14,$06,$00,$17 ; 7C83
        .byte $06,$00,$19,$06,$00,$1C,$06,$00,$1F ; 7C8C
        .byte $06,$00,$1C,$06,$00,$19,$06,$00,$17 ; 7C95
        .byte $06,$00,$14                ; 7C9E
        .byte $00,$00                    ; 7CA1  끝 기록
        .dbyt $7C83                      ; 7CA3  -> attract_picture_cycles_0_loop
; [attract_picture_cycles_1]
        .byte $37                        ; 7CA5  색 23, 칩 2
; [attract_picture_cycles_1_loop]
        .byte $06,$02,$5C,$06,$02,$1A,$06,$01,$D9 ; 7CA6
        .byte $06,$01,$76,$06,$01,$13,$06,$00,$B1 ; 7CAF
        .byte $06,$01,$13,$06,$01,$76,$06,$01,$D9 ; 7CB8
        .byte $06,$02,$1A                ; 7CC1
        .byte $00,$00                    ; 7CC4  끝 기록
        .dbyt $7CA6                      ; 7CC6  -> attract_picture_cycles_1_loop
; [attract_picture_cycles_2]
        .byte $38                        ; 7CC8  색 24, 칩 2
; [attract_picture_cycles_2_loop]
        .byte $06,$0C,$F1,$06,$08,$D0,$06,$04,$AF ; 7CC9
        .byte $06,$00,$8D,$06,$00,$6B,$06,$00,$4A ; 7CD2
        .byte $06,$00,$6B,$06,$00,$8D,$06,$04,$AF ; 7CDB
        .byte $06,$08,$D0                ; 7CE4
        .byte $00,$00                    ; 7CE7  끝 기록
        .dbyt $7CC9                      ; 7CE9  -> attract_picture_cycles_2_loop
; [attract_picture_cycles_3]
        .byte $39                        ; 7CEB  색 25, 칩 2
; [attract_picture_cycles_3_loop]
        .byte $06,$00,$0C,$06,$00,$0B,$06,$00,$0A ; 7CEC
        .byte $06,$00,$09,$06,$00,$08,$06,$00,$07 ; 7CF5
        .byte $06,$00,$08,$06,$00,$09,$06,$00,$0A ; 7CFE
        .byte $06,$00,$0B                ; 7D07
        .byte $00,$00                    ; 7D0A  끝 기록
        .dbyt $7CEC                      ; 7D0C  -> attract_picture_cycles_3_loop
; [attract_picture_cycles_4]
        .byte $3B                        ; 7D0E  색 27, 칩 2
; [attract_picture_cycles_4_loop]
        .byte $06,$02,$DF,$06,$02,$9D,$06,$02,$5B ; 7D0F
        .byte $06,$01,$F8,$06,$01,$95,$06,$01,$52 ; 7D18
        .byte $06,$01,$95,$06,$01,$F8,$06,$02,$5B ; 7D21
        .byte $06,$02,$9D                ; 7D2A
        .byte $00,$00                    ; 7D2D  끝 기록
        .dbyt $7D0F                      ; 7D2F  -> attract_picture_cycles_4_loop

; 스테이지 적의 탄, eshoot_burst_table 까지 모든 표의 인덱스: 탄 종류 +$16 (0, 2 .. $A). 이 표: 탄의 유형, 상태 바이트, 속도 바이트(EFB8).
; [eshoot_record_table]
        .dbyt $7ED5                      ; 7D31  -> eshoot_record_0  탄 종류 0
        .dbyt $7ED5                      ; 7D33  -> eshoot_record_0  탄 종류 1
        .dbyt $7F38                      ; 7D35  -> eshoot_record_2  탄 종류 2
        .dbyt $7F4D                      ; 7D37  -> eshoot_record_3  탄 종류 3
        .dbyt $7F52                      ; 7D39  -> eshoot_record_4  탄 종류 4
        .dbyt $7F67                      ; 7D3B  -> eshoot_record_5  탄 종류 5

; 탄의 시작 위치, -$0C 와 -$0A 에 더할 부호 있는 오프셋(EF5D F004)
; [eshoot_muzzle_table]
        .dbyt $7ED8                      ; 7D3D  -> eshoot_muzzle_0  탄 종류 0
        .dbyt $7F08                      ; 7D3F  -> eshoot_muzzle_1  탄 종류 1
        .dbyt $7F3B                      ; 7D41  -> eshoot_muzzle_2  탄 종류 2
        .dbyt $7F50                      ; 7D43  -> eshoot_muzzle_3  탄 종류 3
        .dbyt $7F55                      ; 7D45  -> eshoot_muzzle_4  탄 종류 4
        .dbyt $7F6A                      ; 7D47  -> eshoot_muzzle_5  탄 종류 5

; 표적이 적어도 이만큼 떨어져 있어야 함, 두 거리의 합(EF85). 인덱스: 탄 종류 / 2
; [eshoot_min_distance]
        .byte $10,$10,$01,$01,$01,$01    ; 7D49

; 랭크 0-5의 속도 표(F05A)
; [eshoot_slow_speed_table]
        .dbyt $7DD5                      ; 7D4F  -> speeds_2px  탄 종류 0
        .dbyt $7DD5                      ; 7D51  -> speeds_2px  탄 종류 1
        .dbyt $7DD5                      ; 7D53  -> speeds_2px  탄 종류 2
        .dbyt $7DD5                      ; 7D55  -> speeds_2px  탄 종류 3
        .dbyt $7DD5                      ; 7D57  -> speeds_2px  탄 종류 4
        .dbyt $7DD5                      ; 7D59  -> speeds_2px  탄 종류 5

; 랭크별 연발 사이의 프레임 수, 무작위 0-15 프레임을 더함(F0AE)
; [eshoot_pause_table]
        .dbyt $7DA5                      ; 7D5B  -> eshoot_frames_a  탄 종류 0
        .dbyt $7DA5                      ; 7D5D  -> eshoot_frames_a  탄 종류 1
        .dbyt $7DA5                      ; 7D5F  -> eshoot_frames_a  탄 종류 2
        .dbyt $7DA5                      ; 7D61  -> eshoot_frames_a  탄 종류 3
        .dbyt $7DA5                      ; 7D63  -> eshoot_frames_a  탄 종류 4
        .dbyt $7DB5                      ; 7D65  -> eshoot_frames_b  탄 종류 5

; 랭크별 연발 안의 탄 사이 프레임 수(F086)
; [eshoot_delay_table]
        .dbyt $7DC5                      ; 7D67  -> eshoot_frames_c  탄 종류 0
        .dbyt $7DC5                      ; 7D69  -> eshoot_frames_c  탄 종류 1
        .dbyt $7DA5                      ; 7D6B  -> eshoot_frames_a  탄 종류 2
        .dbyt $7DA5                      ; 7D6D  -> eshoot_frames_a  탄 종류 3
        .dbyt $7DA5                      ; 7D6F  -> eshoot_frames_a  탄 종류 4
        .dbyt $7DC5                      ; 7D71  -> eshoot_frames_c  탄 종류 5

; 랭크별 연발당 탄 수(F09E)
; [eshoot_burst_table]
        .dbyt $7EF8                      ; 7D73  -> eshoot_burst_0  탄 종류 0
        .dbyt $7F28                      ; 7D75  -> eshoot_burst_1  탄 종류 1
        .dbyt $7F3D                      ; 7D77  -> eshoot_burst_2  탄 종류 2
        .dbyt $7F3D                      ; 7D79  -> eshoot_burst_2  탄 종류 3
        .dbyt $7F57                      ; 7D7B  -> eshoot_burst_4  탄 종류 4
        .dbyt $7F8A                      ; 7D7D  -> eshoot_burst_5  탄 종류 5

; 1 = 시작 위치가 방향 -3에 따라 다름(EF51). 인덱스: 탄 종류 / 2
; [eshoot_muzzle_by_dir]
        .byte $01,$01,$00,$00,$00,$01    ; 7D7F

; 읽는 곳을 찾지 못함; 아래 행들처럼 줄어드는 값 16 개
; [unused_delays_7d85]
        .byte $DC,$DB,$DA,$D8,$D6,$D4,$D2,$D0,$CE,$CC,$CA,$C8,$C6,$C0,$A0,$80 ; 7D85

; 읽는 곳을 찾지 못함
; [unused_delays_7d95]
        .byte $A0,$98,$90,$88,$80,$78,$70,$68,$60,$58,$50,$48,$40,$38,$30,$28 ; 7D95

; 랭크 0-15 별 프레임 수
; [eshoot_frames_a]
        .byte $A0,$90,$54,$4E,$48,$42,$3C,$36,$30,$2E,$2C,$2A,$28,$26,$24,$22 ; 7DA5

; 랭크 0-15 별 프레임 수
; [eshoot_frames_b]
        .byte $40,$38,$1E,$1D,$1C,$1B,$1A,$19,$18,$17,$16,$14,$10,$0E,$08,$06 ; 7DB5

; 랭크 0-15 별 프레임 수
; [eshoot_frames_c]
        .byte $0C,$0C,$0C,$0B,$0B,$0B,$0A,$0A,$0A,$09,$09,$09,$08,$08,$07,$06 ; 7DC5

; 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 2픽셀(eshoot_place, 랭크 0-5)
; [speeds_2px]
        .dbyt $0000,$FE00                ; 7DD5  방향 0, 위
        .dbyt $FF3C,$FE28                ; 7DD9  방향 1
        .dbyt $FE96,$FE96                ; 7DDD  방향 2
        .dbyt $FE28,$FF3C                ; 7DE1  방향 3
        .dbyt $FE00,$0000                ; 7DE5  방향 4, 오른쪽
        .dbyt $FE28,$00C4                ; 7DE9  방향 5
        .dbyt $FE96,$016A                ; 7DED  방향 6
        .dbyt $FF3C,$01D8                ; 7DF1  방향 7
        .dbyt $0000,$0200                ; 7DF5  방향 8, 아래
        .dbyt $00C4,$01D8                ; 7DF9  방향 9
        .dbyt $016A,$016A                ; 7DFD  방향 A
        .dbyt $01D8,$00C4                ; 7E01  방향 B
        .dbyt $0200,$0000                ; 7E05  방향 C, 왼쪽
        .dbyt $01D8,$FF3C                ; 7E09  방향 D
        .dbyt $016A,$FE96                ; 7E0D  방향 E
        .dbyt $00C4,$FE28                ; 7E11  방향 F

; 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 2.25 픽셀(E2A7 E7E6 F04E)
; [speeds_2_25px]
        .dbyt $0000,$FDC0                ; 7E15  방향 0, 위
        .dbyt $FF24,$FDED                ; 7E19  방향 1
        .dbyt $FE69,$FE69                ; 7E1D  방향 2
        .dbyt $FDED,$FF24                ; 7E21  방향 3
        .dbyt $FDC0,$0000                ; 7E25  방향 4, 오른쪽
        .dbyt $FDED,$00DC                ; 7E29  방향 5
        .dbyt $FE69,$0197                ; 7E2D  방향 6
        .dbyt $FF24,$0213                ; 7E31  방향 7
        .dbyt $0000,$0240                ; 7E35  방향 8, 아래
        .dbyt $00DC,$0213                ; 7E39  방향 9
        .dbyt $0197,$0197                ; 7E3D  방향 A
        .dbyt $0213,$00DC                ; 7E41  방향 B
        .dbyt $0240,$0000                ; 7E45  방향 C, 왼쪽
        .dbyt $0213,$FF24                ; 7E49  방향 D
        .dbyt $0197,$FE69                ; 7E4D  방향 E
        .dbyt $00DC,$FDED                ; 7E51  방향 F

; 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 2.5 픽셀(E002 E7C7 ED1E F055)
; [speeds_2_5px]
        .dbyt $0000,$FD80                ; 7E55  방향 0, 위
        .dbyt $FF0B,$FDB2                ; 7E59  방향 1
        .dbyt $FE3C,$FE3C                ; 7E5D  방향 2
        .dbyt $FDB2,$FF0B                ; 7E61  방향 3
        .dbyt $FD80,$0000                ; 7E65  방향 4, 오른쪽
        .dbyt $FDB2,$00F5                ; 7E69  방향 5
        .dbyt $FE3C,$01C4                ; 7E6D  방향 6
        .dbyt $FF0B,$024E                ; 7E71  방향 7
        .dbyt $0000,$0280                ; 7E75  방향 8, 아래
        .dbyt $00F5,$024E                ; 7E79  방향 9
        .dbyt $01C4,$01C4                ; 7E7D  방향 A
        .dbyt $024E,$00F5                ; 7E81  방향 B
        .dbyt $0280,$0000                ; 7E85  방향 C, 왼쪽
        .dbyt $024E,$FF0B                ; 7E89  방향 D
        .dbyt $01C4,$FE3C                ; 7E8D  방향 E
        .dbyt $00F5,$FDB2                ; 7E91  방향 F

; 방향 0-15 별 속도: -2와 0에 넣을 워드, 1/256 픽셀; 프레임당 3.5 픽셀(EEC3)
; [speeds_3_5px]
        .dbyt $0000,$FC80                ; 7E95  방향 0, 위
        .dbyt $FEA9,$FCC6                ; 7E99  방향 1
        .dbyt $FD87,$FD87                ; 7E9D  방향 2
        .dbyt $FCC6,$FEA9                ; 7EA1  방향 3
        .dbyt $FC80,$0000                ; 7EA5  방향 4, 오른쪽
        .dbyt $FCC6,$0157                ; 7EA9  방향 5
        .dbyt $FD87,$0279                ; 7EAD  방향 6
        .dbyt $FEA9,$033A                ; 7EB1  방향 7
        .dbyt $0000,$0380                ; 7EB5  방향 8, 아래
        .dbyt $0157,$033A                ; 7EB9  방향 9
        .dbyt $0279,$0279                ; 7EBD  방향 A
        .dbyt $033A,$0157                ; 7EC1  방향 B
        .dbyt $0380,$0000                ; 7EC5  방향 C, 왼쪽
        .dbyt $033A,$FEA9                ; 7EC9  방향 D
        .dbyt $0279,$FD87                ; 7ECD  방향 E
        .dbyt $0157,$FCC6                ; 7ED1  방향 F

; 탄 종류 0, 1: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
; [eshoot_record_0]
        .byte $00,$C1,$00                ; 7ED5

; 탄 종류 0: 방향 0-15 별 오프셋, 한 줄에 네 쌍
; [eshoot_muzzle_0]
        .byte $0D,$00,$05,$01,$02,$03,$00,$08 ; 7ED8
        .byte $FF,$0D,$00,$12,$02,$17,$05,$19 ; 7EE0
        .byte $0D,$1A,$13,$19,$16,$17,$18,$12 ; 7EE8
        .byte $19,$0D,$18,$08,$16,$03,$13,$01 ; 7EF0

; 탄 종류 0: 랭크별 연발당 탄 수
; [eshoot_burst_0]
        .byte $01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; 7EF8

; 탄 종류 1: 방향 0-15 별 오프셋, 한 줄에 네 쌍
; [eshoot_muzzle_1]
        .byte $0C,$FE,$09,$01,$06,$04,$03,$07 ; 7F08
        .byte $00,$0A,$03,$0D,$06,$10,$09,$13 ; 7F10
        .byte $0C,$16,$0F,$13,$12,$10,$15,$0D ; 7F18
        .byte $1D,$0A,$1B,$04,$18,$00,$13,$01 ; 7F20

; 탄 종류 1: 랭크별 연발당 탄 수
; [eshoot_burst_1]
        .byte $02,$02,$02,$03,$03,$03,$03,$03,$03,$04,$04,$04,$05,$05,$06,$06 ; 7F28

; 탄 종류 2: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
; [eshoot_record_2]
        .byte $05,$C1,$00                ; 7F38

; 탄 종류 2: 모든 방향의 오프셋
; [eshoot_muzzle_2]
        .byte $1C,$08                    ; 7F3B

; 탄 종류 2, 3: 랭크별 연발당 탄 수
; [eshoot_burst_2]
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; 7F3D

; 탄 종류 3: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
; [eshoot_record_3]
        .byte $05,$C1,$01                ; 7F4D

; 탄 종류 3: 모든 방향의 오프셋
; [eshoot_muzzle_3]
        .byte $04,$08                    ; 7F50

; 탄 종류 4: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
; [eshoot_record_4]
        .byte $00,$81,$00                ; 7F52

; 탄 종류 4: 모든 방향의 오프셋
; [eshoot_muzzle_4]
        .byte $09,$12                    ; 7F55

; 탄 종류 4: 랭크별 연발당 탄 수
; [eshoot_burst_4]
        .byte $01,$01,$01,$01,$02,$02,$02,$02,$02,$02,$02,$03,$03,$03,$03,$03 ; 7F57

; 탄 종류 5: 탄 유형, 상태 바이트, -2 워드의 상위 바이트
; [eshoot_record_5]
        .byte $00,$C1,$00                ; 7F67

; 탄 종류 5: 방향 0-15 별 오프셋, 한 줄에 네 쌍
; [eshoot_muzzle_5]
        .byte $50,$04,$4D,$07,$4A,$0A,$47,$0D ; 7F6A
        .byte $44,$10,$47,$13,$4A,$16,$4D,$19 ; 7F72
        .byte $50,$1C,$53,$19,$58,$1A,$5B,$18 ; 7F7A
        .byte $5E,$08,$59,$0D,$56,$0A,$53,$07 ; 7F82

; 탄 종류 5: 랭크별 연발당 탄 수
; [eshoot_burst_5]
        .byte $03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$03,$04,$05 ; 7F8A

; 6809 코드 7F9A-7FFF, 실행되지 않음
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF
