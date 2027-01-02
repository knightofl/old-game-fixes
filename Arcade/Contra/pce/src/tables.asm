; 아케이드의 고정 ROM($8000-$FFFF)에 있던 표. 여기서는 $8000부터 모아 놓는다. 오른쪽의 숫자 = 아케이드의 주소. 워드는 상위 바이트가 먼저(.dbyt)

; 타일 코드는 ASCII - $30: "O", 빈칸, "K"
boot_tiles_ok:
        .byte $1F,$10,$1B                      ; 80BF

; "B", "A", "D"
boot_tiles_bad:
        .byte $12,$11,$14                      ; 80C2
        .byte $4F,$5F,$B7,$00,$1E,$EB,$A2,$89,$00,$30,$1F,$26,$F5,$39,$96,$5E ; 표 뒤의 원본 바이트 80C5

; 기대하는 합: ROM 17A (뱅크 0-7), ROM 18A (뱅크 8-B와 고정 ROM), 셋째 워드는 읽지 않음. 앞의 둘은 ROM 이미지를 더한 합과 일치한다.
rom_checksums:
        .byte $E6,$86                          ; 80E6
        .byte $51,$06                          ; 80E8
        .byte $86,$8A                          ; 80EA
        .byte $C6,$70,$96,$2D,$85,$08,$27,$02,$C6,$71,$BD,$89,$A3,$8D,$5A,$96 ; 표 뒤의 원본 바이트 80EC

; 타이틀용 명령: 명령, 매개변수; 끝 FF. 숫자 색 0, 보너스 목숨 문구, 글자 색 0, 숫자 색 0, 크레디트 줄.
title_cmd_list:
        .byte $03,$00                          ; 82B7
        .byte $0E,$00                          ; 82B9
        .byte $02,$00                          ; 82BB
        .byte $03,$00                          ; 82BD
        .byte $0A,$00                          ; 82BF
        .byte $FF                              ; 82C1
        .byte $96,$1A,$91,$1B,$27,$10,$86,$3C,$97,$04,$CC,$03,$00,$BD,$84,$A1 ; 표 뒤의 원본 바이트 82C2

; 색, 그다음 글자: ASCII, 40 = 공백, 끝 3F. "GAME OVER"
str_demo_game_over:
        .byte $00,$47,$41,$4D,$45,$40,$4F,$56,$45,$52,$3F ; 8380

; 같은 길이의 공백
str_demo_blank:
        .byte $00,$40,$40,$40,$40,$40,$40,$40,$40,$40,$3F ; 838B
        .byte $0D,$6E,$26,$CF,$BD,$82,$AA,$BD,$83,$B1,$B6,$00,$15,$43,$97,$2C ; 표 뒤의 원본 바이트 8396

; 명령: 숫자 색 0, 크레디트 줄, 글자 색 0, 메시지 7, 순위; 끝 FF
ranking_cmd_list:
        .byte $03,$00                          ; 8401
        .byte $0A,$00                          ; 8403
        .byte $02,$00                          ; 8405
        .byte $01,$07                          ; 8407
        .byte $0D,$00                          ; 8409
        .byte $FF                              ; 840B
        .byte $96,$F7,$27,$05,$0F,$F7,$7E,$82,$D9,$96,$05,$10,$8E,$84,$1E,$48 ; 표 뒤의 원본 바이트 840C

; 음악의 소리 번호, 인덱스 = stage_type
stage_music_table:
        .byte $47,$42,$47,$40,$40,$44          ; 852C  인덱스 = stage_type
        .byte $0D,$E4,$27,$F1,$B6,$3B,$63,$CE,$85,$3E,$20,$E9,$46,$43,$43,$48 ; 표 뒤의 원본 바이트 8532

; 유형 3의 둘째 스테이지 음악의 소리 번호, 인덱스 = 구간 0-3
stage_music_type3_second:
        .byte $46,$43,$43,$48                  ; 853E
        .byte $BD,$88,$56,$4F,$B7,$70,$00,$BD,$6E,$5A,$CC,$10,$03,$0D,$17,$27 ; 표 뒤의 원본 바이트 8542

; 인덱스 = stage_variant; 항목은 모두 같다
generators_type0_table:
        .dbyt generators_type0_pair      ; 88BB
        .dbyt generators_type0_pair      ; 88BD
        .dbyt generators_type0_pair      ; 88BF
        .dbyt generators_type0_pair      ; 88C1

; 첫째와 둘째 그룹
generators_type0_pair:
        .dbyt generators_type0_a         ; 88C3
        .dbyt generators_type0_b         ; 88C5

; 생성기마다 5바이트: x, y, 타이머, 방향(b7), 종류
generators_type0_a:
        .byte $F8,$48,$00,$80,$00              ; 88C7
        .byte $F8,$48,$40,$80,$01              ; 88CC
        .byte $F8,$78,$80,$80,$00              ; 88D1
        .byte $F8,$78,$60,$80,$02              ; 88D6

; 둘째 그룹, 형식은 위와 같다
generators_type0_b:
        .byte $E8,$48,$00,$00,$00              ; 88DB
        .byte $E8,$48,$C0,$00,$01              ; 88E0
        .byte $E8,$78,$80,$00,$00              ; 88E5
        .byte $E8,$78,$D0,$00,$02              ; 88EA
        .byte $CC,$A4,$84,$A7,$14,$E7,$16,$A7,$05,$6F,$1D,$30,$88,$18,$CC,$3C ; 표 뒤의 원본 바이트 88EF

; 스테이지 유형 3, 첫째 그룹: x, y, 타이머, 방향(b7), 종류
generators_type3_a:
        .byte $0A,$40,$40,$80,$00              ; 8954
        .byte $0A,$80,$60,$80,$00              ; 8959
        .byte $0A,$A8,$80,$80,$00              ; 895E
        .byte $0A,$E8,$A0,$80,$00              ; 8963

; 스테이지 유형 3, 둘째 그룹
generators_type3_b:
        .byte $F4,$40,$C0,$00,$00              ; 8968
        .byte $F4,$80,$D0,$00,$00              ; 896D
        .byte $F4,$A8,$E0,$00,$00              ; 8972
        .byte $F4,$E8,$F0,$00,$00              ; 8977
        .byte $4F,$B7,$70,$00,$BD,$6D,$A7,$B6,$3B,$2D,$26,$0A,$BD,$8A,$86,$4F ; 표 뒤의 원본 바이트 897C

; 조이스틱 4비트(b0 왼쪽, b1 오른쪽, b2 위, b3 아래)에 대한 방향: b0-2 방향 0-7, b7 왼쪽을 봄; $FF = 없음 또는 불가능.
input_dir_table:
        .byte $FF,$80,$04,$FF,$06,$87,$05,$06  ; 8E3B
        .byte $02,$81,$03,$02,$FF,$80,$04,$FF  ; 8E43

; 방향 0-7의 좌우 속도(양수 = 왼쪽): 프레임당 1픽셀, 스테이지 유형 3.
run_speed_slow:
        .byte $01,$00,$01,$00,$00,$00,$FF,$00  ; 8E4B
        .byte $FF,$00,$FF,$00,$00,$00,$01,$00  ; 8E53

; 같음, 프레임당 1.5픽셀, 나머지 모든 스테이지 유형.
run_speed_fast:
        .byte $01,$80,$01,$80,$00,$00,$FE,$80  ; 8E5B
        .byte $FE,$80,$FE,$80,$00,$00,$01,$80  ; 8E63
        .byte $86,$06,$B7,$70,$00,$7E,$61,$34,$86,$06,$B7,$70,$00,$7E,$61,$64 ; 표 뒤의 원본 바이트 8E6B

; 좌우 속도의 상위 바이트; 인덱스 = 왼쪽 / 오른쪽 비트.
jump_speed_table:
        .byte $00,$01,$FF,$00                  ; 90DD
        .byte $A6,$88,$21,$10,$26,$FB,$E2,$A6,$88,$1F,$10,$26,$FB,$DB,$A6,$16 ; 표 뒤의 원본 바이트 90E1

; 플레이어 0 / 1의 첫 탄 기록.
laser_shot_ptrs:
        .dbyt p1_shots                   ; 921C
        .dbyt p2_shots                   ; 921E
        .byte $10,$8E,$92,$1C,$A6,$13,$48,$10,$AE,$A6,$A6,$22,$27,$19,$6A,$22 ; 표 뒤의 원본 바이트 9220

; 레이저 색(상위 니블), 4프레임마다 바뀐다.
laser_colours:
        .byte $00,$10,$00,$20                  ; 929A
        .byte $A6,$07,$81,$08,$10,$27,$00,$C6,$84,$1A,$27,$34,$E6,$19,$C4,$0F ; 표 뒤의 원본 바이트 929E

; 플레이어 0 / 1의 목숨 카운터; 플레이어 1의 항목은 다음 표의 첫 워드이다.
lives_ptrs:
        .dbyt p1_lives                   ; 960E

; 플레이어 0 / 1에 대한 상대 플레이어의 목숨 카운터.
lives_other_ptrs:
        .dbyt p2_lives                   ; 9610
        .dbyt p1_lives                   ; 9612
        .byte $6A,$88,$1E,$26,$02,$6A,$12,$39,$86,$81,$A7,$10,$CC,$FF,$00,$ED ; 표 뒤의 원본 바이트 9614

; $8E3B 와 같지만 대각선은 왼쪽($80)과 오른쪽($04)으로 친다.
corridor_dir_table:
        .byte $FF,$80,$04,$FF,$06,$80,$04,$06  ; 9800
        .byte $02,$80,$04,$02,$FF,$80,$04,$FF  ; 9808

; 좌우 속도 왼쪽 / 오른쪽, 프레임당 1.5픽셀.
corridor_run_speed:
        .byte $01,$80,$FE,$80                  ; 9810
        .byte $A6,$11,$81,$01,$10,$27,$00,$0F,$81,$02,$27,$08,$96,$38,$84,$0F ; 표 뒤의 원본 바이트 9814

; 인덱스: 방의 방향 0-3 -> 4바이트 표.
heading_ptrs:
        .dbyt heading_turn_0             ; 9895
        .dbyt heading_turn_1             ; 9897
        .dbyt heading_turn_2             ; 9899
        .dbyt heading_turn_3             ; 989B

; 플레이어가 방향 0을 볼 때 왼쪽, 아래, 오른쪽, 위의 맵 방향.
heading_turn_0:
        .byte $03,$01,$02,$00                  ; 989D

; 방향 1 에 대해서도 같음.
heading_turn_1:
        .byte $02,$00,$03,$01                  ; 98A1

; 방향 2 에 대해서도 같음.
heading_turn_2:
        .byte $00,$03,$01,$02                  ; 98A5

; 방향 3 에 대해서도 같음.
heading_turn_3:
        .byte $01,$02,$00,$03                  ; 98A9
        .byte $CE,$98,$E9,$96,$38,$84,$03,$48,$EC,$C6,$ED,$1E,$CC,$FD,$00,$ED ; 표 뒤의 원본 바이트 98AD

; 좌우 속도; 인덱스 = 왼쪽 / 오른쪽 비트.
corridor_jump_speed:
        .byte $00,$00,$01,$80,$FE,$80,$00,$00  ; 98E9
        .byte $96,$39,$84,$10,$27,$12,$A6,$05,$84,$1F,$81,$04,$10,$26,$FF,$13 ; 표 뒤의 원본 바이트 98F1

; 플레이어 0 / 1의 첫 탄 기록.
corridor_shot_ptrs:
        .dbyt p1_shots                   ; 992F
        .dbyt p2_shots                   ; 9931
        .byte $A6,$05,$85,$10,$26,$39,$84,$04,$26,$0E,$34,$20,$C6,$0E,$BD,$89 ; 표 뒤의 원본 바이트 9933

; 소총 탄: 코드, 속성; 인덱스 = 상태 0-2(서기, 공중, 엎드림).
rifle_pictures:
        .byte $E9,$0A                          ; 9966
        .byte $72,$03                          ; 9968
        .byte $F1,$0A                          ; 996A

; 기관총 탄, 같은 배치.
machine_gun_pictures:
        .byte $EC,$0A                          ; 996C
        .byte $73,$03                          ; 996E
        .byte $F4,$0A                          ; 9970
        .byte $4F,$E6,$11,$C1,$02,$27,$02,$86,$03,$A7,$22,$34,$20,$C6,$12,$BD ; 표 뒤의 원본 바이트 9972

; 인덱스: (좌우 위치 - $28) / 16. b0-3 그림 0-4, b5 = 좌우 반전.
laser_slant_table:
        .byte $00,$01,$02,$03,$04,$23,$22,$21,$20 ; 9A13
        .byte $CC,$05,$09,$DD,$55,$34,$20,$C6,$13,$BD,$89,$A3,$35,$20,$A6,$30 ; 표 뒤의 원본 바이트 9A1C

; 상태별 탄 필드 -$0D: 1 서기, 2 공중, 0 엎드림.
corridor_shot_class:
        .byte $01,$02,$00                      ; 9ACD
        .byte $96,$38,$85,$0F,$27,$10,$84,$0B,$27,$0C,$6F,$88,$1E,$CE,$65,$82 ; 표 뒤의 원본 바이트 9AD0

; 왼쪽 / 오른쪽: 0, 방향, 속도 워드.
run_side_table:
        .byte $00,$80,$01,$80                  ; 9C5D
        .byte $00,$04,$FE,$80                  ; 9C61
        .byte $81,$03,$10,$27,$01,$0C,$CE,$9C,$73,$96,$C6,$48,$6E,$D6,$9B,$A1 ; 표 뒤의 원본 바이트 9C65

; 그림이 바뀌는 높이들.
walk_away_lines:
        .byte $B1,$A1,$91,$81                  ; 9CB2
        .byte $A6,$88,$37,$81,$02,$27,$5D,$CC,$10,$CE,$97,$54,$96,$C6,$81,$02 ; 표 뒤의 원본 바이트 9CB6

; 플레이어 0 / 1의 첫 탄 기록.
player_shot_ptrs:
        .dbyt p1_shots                   ; 9E06
        .dbyt p2_shots                   ; 9E08
        .byte $CE,$9E,$50,$A6,$88,$18,$44,$44,$A6,$C6,$A7,$3D,$A6,$05,$85,$10 ; 표 뒤의 원본 바이트 9E0A

; 인덱스: 총 각도 / 4. b0-3 그림 번호, b4 / b5 +3용 뒤집기 비트.
shot_flip_8:
        .byte $22,$21,$00,$01,$02,$11,$10,$31  ; 9E50

; 인덱스: 총 각도 / 2, 레이저용: 같은 비트, 그림 5장.
shot_flip_16:
        .byte $20,$11,$12,$13,$14,$33,$32,$31  ; 9E58
        .byte $00,$21,$22,$23,$24,$03,$02,$01  ; 9E60
        .byte $CE,$9E,$B8,$A6,$1D,$84,$07,$A6,$C6,$A7,$22,$34,$20,$C6,$12,$BD ; 표 뒤의 원본 바이트 9E68

; 방향 0-7에 따른 원의 시작 위상 0-15.
fire_phase_table:
        .byte $0C,$0A,$08,$06,$04,$02,$00,$0E  ; 9EB8
        .byte $84,$08,$26,$52,$34,$20,$CC,$00,$09,$A7,$30,$31,$A8,$18,$5A,$26 ; 표 뒤의 원본 바이트 9EC0

; 다음 탄의 각도 오프셋; 인덱스 = 아직 만들 탄의 수 - 1.
spread_angles:
        .byte $00,$02,$FE,$01,$FF              ; 9F92
        .byte $86,$06,$B7,$70,$00,$BD,$65,$84,$BD,$65,$B6,$A6,$88,$1E,$10,$26 ; 표 뒤의 원본 바이트 9F97

; 인덱스 = 방향 & 7 (45 도 섹터, 오른쪽부터 반시계 방향); dx, dy 부호 있음
muzzle_offset_table:
        .byte $20,$FC                          ; A111
        .byte $14,$F0                          ; A113
        .byte $10,$E8                          ; A115
        .byte $03,$EF                          ; A117
        .byte $F8,$FC                          ; A119
        .byte $02,$10                          ; A11B
        .byte $10,$10                          ; A11D
        .byte $16,$10                          ; A11F
        .byte $8E,$15,$40,$86,$0C,$97,$54,$A6,$10,$27,$0C,$A6,$11,$48,$CE,$A1 ; 표 뒤의 원본 바이트 A121

; 세 파편의 x 속도: 프레임당 +0.75, -0.25, -1.5 픽셀
eshot3_piece_speeds:
        .byte $00,$C0                          ; A2C4
        .byte $FF,$C0                          ; A2C6
        .byte $FE,$80                          ; A2C8
        .byte $CE,$A2,$D0,$7E,$A1,$91,$A2,$D4,$A2,$01,$86,$C1,$A7,$10,$BD,$BE ; 표 뒤의 원본 바이트 A2CA

; 발사 사이의 프레임, 인덱스 = 난이도 difficulty / 2
foe8_interval_table:
        .byte $A0,$90,$80,$70                  ; AA7D
        .byte $39,$CE,$AA,$8C,$58,$6E,$D5,$AC,$43,$AC,$05,$AA,$94,$AA,$9C,$AA ; 표 뒤의 원본 바이트 AA81

; 쓰이지 않음: 아래 두 표의 포인터
cfoe2_place_ptrs:
        .dbyt cfoe2_places_from_left     ; B365
        .dbyt cfoe2_places_from_right    ; B367

; 다섯 명: 시작 x, 첫째 자리, 둘째 자리
cfoe2_places_from_left:
        .byte $48,$76,$8C                      ; B369
        .byte $45,$73,$7E                      ; B36C
        .byte $42,$70,$70                      ; B36F
        .byte $3F,$6D,$62                      ; B372
        .byte $3C,$6A,$54                      ; B375

; 오른쪽에서 오는 보병도 같은 형식
cfoe2_places_from_right:
        .byte $98,$6A,$54                      ; B378
        .byte $9B,$6D,$66                      ; B37B
        .byte $9E,$70,$70                      ; B37E
        .byte $A1,$73,$7E                      ; B381
        .byte $A4,$76,$8C                      ; B384
        .byte $BD,$A7,$5B,$BD,$BE,$39,$A6,$14,$A0,$88,$12,$8B,$02,$81,$05,$22 ; 표 뒤의 원본 바이트 B387

; 출현 목록; 인덱스 stage_type, 그다음 stage_variant. 스테이지 종류 1과 3만 읽는다
spawn_list_table:
        .dbyt spawn_lists_h              ; B84E
        .dbyt spawn_lists_v              ; B850
        .dbyt spawn_lists_h              ; B852
        .dbyt spawn_lists_h              ; B854
        .dbyt spawn_lists_h              ; B856
        .dbyt spawn_lists_h              ; B858

; 인덱스 stage_variant. 항목 1-4는 같다
spawn_lists_h:
        .dbyt spawn_list_h0              ; B85A
        .dbyt spawn_list_h1              ; B85C
        .dbyt spawn_list_h1              ; B85E
        .dbyt spawn_list_h1              ; B860
        .dbyt spawn_list_h1              ; B862

; 첫째 변형; 항목: 위치 + 쪽 / y / 종류 * 4 + 난이도; 256 픽셀마다 한 페이지
spawn_list_h0:
        .byte $E0,$60,$00                      ; B864  페이지 0
        .byte $F0,$60,$00                      ; B867
        .byte $00                              ; B86A
        .byte $10,$60,$00                      ; B86B  페이지 1
        .byte $50,$60,$00                      ; B86E
        .byte $60,$60,$00                      ; B871
        .byte $80,$60,$01                      ; B874
        .byte $A8,$C8,$12                      ; B877
        .byte $C0,$C8,$13                      ; B87A
        .byte $C8,$60,$00                      ; B87D
        .byte $00                              ; B880
        .byte $38,$60,$01                      ; B881  페이지 2
        .byte $50,$60,$03                      ; B884
        .byte $00                              ; B887
        .byte $68,$60,$00                      ; B888  페이지 3
        .byte $70,$60,$00                      ; B88B
        .byte $78,$60,$02                      ; B88E
        .byte $98,$20,$00                      ; B891
        .byte $B8,$20,$00                      ; B894
        .byte $00                              ; B897
        .byte $40,$C8,$0C                      ; B898  페이지 4
        .byte $48,$C8,$02                      ; B89B
        .byte $48,$60,$00                      ; B89E
        .byte $50,$C8,$01                      ; B8A1
        .byte $50,$60,$00                      ; B8A4
        .byte $60,$60,$3B                      ; B8A7
        .byte $80,$60,$38                      ; B8AA
        .byte $00                              ; B8AD
        .byte $08,$60,$00                      ; B8AE  페이지 5
        .byte $20,$60,$02                      ; B8B1
        .byte $40,$60,$38                      ; B8B4
        .byte $C8,$20,$28                      ; B8B7
        .byte $00                              ; B8BA

; 둘째 변형; 항목: 위치 + 쪽 / y / 종류 * 4 + 난이도; 256 픽셀마다 한 페이지
spawn_list_h1:
        .byte $C0,$70,$20                      ; B8BB  페이지 0
        .byte $D0,$70,$00                      ; B8BE
        .byte $E0,$70,$00                      ; B8C1
        .byte $F0,$70,$00                      ; B8C4
        .byte $00                              ; B8C7
        .byte $10,$70,$09                      ; B8C8  페이지 1
        .byte $30,$70,$01                      ; B8CB
        .byte $50,$70,$00                      ; B8CE
        .byte $80,$70,$01                      ; B8D1
        .byte $90,$70,$01                      ; B8D4
        .byte $F0,$70,$20                      ; B8D7
        .byte $00                              ; B8DA
        .byte $30,$70,$09                      ; B8DB  페이지 2
        .byte $40,$30,$00                      ; B8DE
        .byte $80,$70,$0A                      ; B8E1
        .byte $80,$30,$2F                      ; B8E4
        .byte $A0,$70,$08                      ; B8E7
        .byte $00                              ; B8EA
        .byte $68,$60,$0C                      ; B8EB  페이지 3
        .byte $90,$60,$01                      ; B8EE
        .byte $A0,$B0,$30                      ; B8F1
        .byte $B8,$60,$03                      ; B8F4
        .byte $E0,$B0,$30                      ; B8F7
        .byte $E0,$A0,$00                      ; B8FA
        .byte $F8,$A8,$1C                      ; B8FD
        .byte $00                              ; B900
        .byte $40,$B0,$1D                      ; B901  페이지 4
        .byte $90,$70,$00                      ; B904
        .byte $B0,$A8,$1C                      ; B907
        .byte $00                              ; B90A
        .byte $10,$70,$0D                      ; B90B  페이지 5
        .byte $20,$70,$00                      ; B90E
        .byte $50,$70,$05                      ; B911
        .byte $70,$70,$00                      ; B914
        .byte $A0,$70,$00                      ; B917
        .byte $00                              ; B91A
        .byte $00,$70,$00                      ; B91B  페이지 6: 보병 없음
        .byte $00                              ; B91E
        .byte $00,$70,$00                      ; B91F  페이지 7: 보병 없음
        .byte $00                              ; B922
        .byte $60,$B0,$0E                      ; B923  페이지 8
        .byte $D0,$70,$30                      ; B926
        .byte $00                              ; B929
        .byte $40,$B0,$31                      ; B92A  페이지 9
        .byte $60,$B0,$00                      ; B92D
        .byte $C0,$30,$0E                      ; B930
        .byte $C0,$B0,$00                      ; B933
        .byte $E0,$70,$2C                      ; B936
        .byte $00                              ; B939
        .byte $60,$B0,$2D                      ; B93A  페이지 10
        .byte $80,$70,$02                      ; B93D
        .byte $80,$70,$00                      ; B940
        .byte $A0,$B0,$01                      ; B943
        .byte $E0,$70,$0E                      ; B946
        .byte $00                              ; B949
        .byte $20,$70,$0A                      ; B94A  페이지 11
        .byte $40,$B0,$30                      ; B94D
        .byte $60,$B0,$01                      ; B950
        .byte $80,$B0,$00                      ; B953
        .byte $B0,$70,$00                      ; B956
        .byte $00                              ; B959
        .byte $00,$70,$00                      ; B95A  페이지 12: 보병 없음
        .byte $00                              ; B95D
        .byte $F8,$48,$00                      ; B95E  페이지 13
        .byte $00                              ; B961
        .byte $70,$B0,$05                      ; B962  페이지 14
        .byte $A0,$B0,$07                      ; B965
        .byte $E0,$B0,$30                      ; B968
        .byte $00                              ; B96B
        .byte $90,$B0,$0C                      ; B96C  페이지 15
        .byte $A0,$B0,$0F                      ; B96F
        .byte $C0,$B0,$50                      ; B972
        .byte $00                              ; B975
        .byte $80,$B0,$08                      ; B976  페이지 16
        .byte $90,$70,$0D                      ; B979
        .byte $B0,$48,$00                      ; B97C
        .byte $B0,$B0,$00                      ; B97F
        .byte $F0,$B0,$2D                      ; B982
        .byte $00                              ; B985
        .byte $20,$48,$08                      ; B986  페이지 17
        .byte $40,$B0,$51                      ; B989
        .byte $60,$48,$04                      ; B98C
        .byte $70,$48,$00                      ; B98F
        .byte $70,$B0,$54                      ; B992
        .byte $90,$B0,$08                      ; B995
        .byte $A0,$B0,$55                      ; B998
        .byte $C0,$B0,$30                      ; B99B
        .byte $00                              ; B99E
        .byte $00,$70,$00                      ; B99F  페이지 18: 보병 없음
        .byte $00                              ; B9A2
        .byte $00,$70,$00                      ; B9A3  페이지 19: 보병 없음
        .byte $00                              ; B9A6
        .byte $00,$70,$00                      ; B9A7  페이지 20: 보병 없음
        .byte $00                              ; B9AA
        .byte $00,$70,$00                      ; B9AB  페이지 21: 보병 없음
        .byte $00                              ; B9AE
        .byte $00,$70,$00                      ; B9AF  페이지 22: 보병 없음
        .byte $00                              ; B9B2
        .byte $00,$60,$00                      ; B9B3  페이지 23: 보병 없음
        .byte $00                              ; B9B6
        .byte $CE,$B9,$BF,$96,$D4,$48,$6E,$D6,$B9,$CB,$BC,$37,$BA,$36,$BA,$B9 ; 표 뒤의 원본 바이트 B9B7

; 출현 지점의 인덱스 +4 -> 랭크 / 2 별 간격, 2프레임 단위
spawn_type0_intervals:
        .dbyt spawn_type0_interval0      ; BA0F
        .dbyt spawn_type0_interval1      ; BA11
        .dbyt spawn_type0_interval2      ; BA13
spawn_type0_interval0:
        .byte $A0,$90,$88,$80,$78,$70,$68,$60  ; BA15
spawn_type0_interval1:
        .byte $F0,$E0,$D0,$C0,$B0,$A0,$98,$80  ; BA1D
spawn_type0_interval2:
        .byte $D0,$C8,$C0,$B8,$B0,$A8,$A0,$98  ; BA25
        .byte $C6,$20,$A6,$04,$26,$02,$C6,$21,$39,$39,$96,$E3,$27,$15,$B6,$3B ; 표 뒤의 원본 바이트 BA2D

; 인덱스 랭크 / 2, 4프레임 단위
spawn_h_interval_left:
        .byte $58,$50,$4C,$48,$43,$3C,$36,$30  ; BB37
spawn_h_interval_right:
        .byte $A8,$A0,$98,$90,$88,$80,$68,$60  ; BB3F
        .byte $96,$59,$26,$10,$96,$E4,$27,$0C,$7C,$34,$C8,$F6,$34,$C8,$C4,$03 ; 표 뒤의 원본 바이트 BB47

; 항목 3개: 스크롤 위치(워드), 유형 0-2, 쓰이지 않는 바이트
big_obj_list:
        .byte $01,$A0                          ; BC2B
        .byte $01,$00                          ; BC2D
        .byte $08,$00                          ; BC2F
        .byte $00,$00                          ; BC31
        .byte $0C,$A0                          ; BC33
        .byte $02,$00                          ; BC35
        .byte $8D,$07,$8D,$4C,$8D,$68,$7E,$BD,$39,$B6,$34,$1F,$27,$41,$7F,$34 ; 표 뒤의 원본 바이트 BC37

; 인덱스 랭크 / 2, 4프레임 단위
spawn_v_intervals:
        .byte $60,$58,$50,$48,$40,$38,$30,$28  ; BD96
        .byte $F6,$12,$04,$39,$86,$01,$97,$59,$8E,$34,$30,$7E,$BD,$48,$BD,$B6 ; 표 뒤의 원본 바이트 BD9E

; 인덱스 stage_variant, 모두 같은 목록
spawn_lists_v:
        .dbyt spawn_list_v               ; BDAC
        .dbyt spawn_list_v               ; BDAE
        .dbyt spawn_list_v               ; BDB0
        .dbyt spawn_list_v               ; BDB2
        .dbyt spawn_list_v               ; BDB4

; 세로 스테이지; 바이트 1이 x; 항목: 위치 + 쪽 / x / 종류 * 4 + 난이도; 256 픽셀마다 한 페이지
spawn_list_v:
        .byte $E6,$20,$0C                      ; BDB6  페이지 0
        .byte $E6,$50,$0E                      ; BDB9
        .byte $E6,$80,$0C                      ; BDBC
        .byte $00                              ; BDBF
        .byte $58,$80,$44                      ; BDC0  페이지 1
        .byte $B8,$20,$0D                      ; BDC3
        .byte $00                              ; BDC6
        .byte $D0,$30,$0D                      ; BDC7  페이지 2
        .byte $F0,$78,$44                      ; BDCA
        .byte $00                              ; BDCD
        .byte $A8,$28,$0E                      ; BDCE  페이지 3
        .byte $D8,$B0,$0C                      ; BDD1
        .byte $00                              ; BDD4
        .byte $00,$50,$00                      ; BDD5  페이지 4: 보병 없음
        .byte $00                              ; BDD8
        .byte $00,$50,$00                      ; BDD9  페이지 5: 보병 없음
        .byte $00                              ; BDDC
        .byte $86,$0A,$B7,$70,$00,$A6,$13,$48,$EE,$C6,$A6,$11,$48,$EE,$C6,$A6 ; 표 뒤의 원본 바이트 BDDD

; diff_level 이 1 오를 때까지의 프레임 수. 인덱스: 난이도 DIP 설정 0-3 (3000, 2700, 2400, 2100)
diff_step_times:
        .byte $0B,$B8,$0A,$8C,$09,$60,$08,$34  ; F200

; diff_floor 가 1 오를 때까지의 프레임 수. 인덱스: 난이도 DIP 설정 0-3 (6000, 5400, 4800, 4200)
diff_floor_times:
        .byte $17,$70,$15,$18,$12,$C0,$10,$68  ; F208

; 쓰이지 않음: 읽는 곳을 찾지 못함. BCD로 된 수 0-15
bcd_0_to_15:
        .byte $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$11,$12,$13,$14,$15,$16 ; F210

; 인덱스: 스테이지 0-7. 스테이지 유형: 0 정지 화면, 1 x 스크롤 감소, 2 x 스크롤 증가, 3 y 스크롤 감소, 4 y 스크롤 증가, 5 미로
stage_type_by_stage:
        .byte $03,$05,$00,$01,$05,$00,$03,$02  ; F220

; 인덱스: 스테이지 0-7. 1 = 맵 B가 768 픽셀마다 반복
stage_bg_repeats:
        .byte $01,$00,$00,$01,$00,$00,$00,$00  ; F228

; 인덱스: 스테이지 0-7. 맵 A의 뱅크(stage_map_a_ptrs)
stage_map_a_banks:
        .byte $05,$09,$05,$05,$09,$05,$05,$05  ; F230

; 인덱스: 스테이지 0-7. stage_variant: 0 또는 1 = 같은 종류의 첫째 또는 둘째 스테이지
stage_variants:
        .byte $00,$00,$00,$00,$01,$01,$01,$00  ; F238

; 인덱스: 스테이지 0-7. 워드 0: 늘 0, 읽는 곳 없음. 워드 1: 스테이지가 끝나는 스크롤 거리(픽셀, 0 = 스크롤하지 않는 스테이지)
stage_lengths:
        .byte $00,$00,$06,$54                  ; F240  스테이지 0
        .byte $00,$00,$00,$00                  ; F244  스테이지 1
        .byte $00,$00,$00,$00                  ; F248  스테이지 2
        .byte $00,$00,$04,$EE                  ; F24C  스테이지 3
        .byte $00,$00,$00,$00                  ; F250  스테이지 4
        .byte $00,$00,$00,$00                  ; F254  스테이지 5
        .byte $00,$00,$17,$DE                  ; F258  스테이지 6
        .byte $00,$00,$05,$FF                  ; F25C  스테이지 7

; 인덱스: 스테이지 0-7. 맵 A(바닥, 벽), 뱅크는 stage_map_a_banks 에서: 띠 번호, 블록 번호(스테이지 2, 5) 또는 미로 칸(스테이지 1, 4)
stage_map_a_ptrs:
        .dbyt map_a_stage0               ; F260  스테이지 0, 뱅크 5
        .dbyt maze_stage1                ; F262  스테이지 1, 뱅크 9
        .dbyt map_a_stage2               ; F264  스테이지 2, 뱅크 5
        .dbyt map_a_stage3               ; F266  스테이지 3, 뱅크 5
        .dbyt maze_stage4                ; F268  스테이지 4, 뱅크 9
        .dbyt map_a_stage5               ; F26A  스테이지 5, 뱅크 5
        .dbyt map_a_stage6               ; F26C  스테이지 6, 뱅크 5
        .dbyt map_a_stage7               ; F26E  스테이지 7, 뱅크 5

; 인덱스: 스테이지 0-7. 맵 B(배경 레이어): 정지 스테이지 2, 5는 뱅크 5, 나머지는 뱅크 9. 미로 스테이지 1, 4는 쓰지 않음
stage_map_b_ptrs:
        .dbyt map_b_stage0               ; F270  스테이지 0, 뱅크 9
        .dbyt map_b_stage0               ; F272  스테이지 1, 뱅크 9
        .dbyt map_b_stage2               ; F274  스테이지 2, 뱅크 5
        .dbyt map_b_stage3               ; F276  스테이지 3, 뱅크 9
        .dbyt map_b_stage0               ; F278  스테이지 4, 뱅크 9
        .dbyt map_b_stage5               ; F27A  스테이지 5, 뱅크 5
        .dbyt map_b_stage6               ; F27C  스테이지 6, 뱅크 9
        .dbyt map_b_stage7               ; F27E  스테이지 7, 뱅크 9

; stage_draw_first 의 기록들. 인덱스: 스테이지 유형 - 1(유형 1-4)
first_draw_ptrs:
        .dbyt first_draw_x_down          ; F280  스테이지 종류 1
        .dbyt first_draw_x_up            ; F282  스테이지 종류 2
        .dbyt first_draw_y_down          ; F284  스테이지 종류 3
        .dbyt first_draw_y_up            ; F286  스테이지 종류 4

; 스테이지 유형 1: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_x_down:
        .byte $FF,$00                          ; F288
        .dbyt scroll_x_dist              ; F28A
        .dbyt bg_scroll_x_dist           ; F28C
        .dbyt scroll_x_next              ; F28E
        .dbyt bg_scroll_x_next           ; F290
        .byte $F8                              ; F292

; 스테이지 유형 2: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_x_up:
        .byte $01,$00                          ; F293
        .dbyt scroll_x_dist              ; F295
        .dbyt bg_scroll_x_dist           ; F297
        .dbyt scroll_x_next              ; F299
        .dbyt bg_scroll_x_next           ; F29B
        .byte $08                              ; F29D

; 스테이지 유형 3: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_y_down:
        .byte $00,$FF                          ; F29E
        .dbyt scroll_y_dist              ; F2A0
        .dbyt bg_scroll_y_dist           ; F2A2
        .dbyt scroll_y_next              ; F2A4
        .dbyt bg_scroll_y_next           ; F2A6
        .byte $F8                              ; F2A8

; 스테이지 유형 4: scroll_dx 와 scroll_dy 의 부호; 거리 A, 거리 B, 스크롤 A, 스크롤 B의 RAM 주소; 스크롤 단계(+8 또는 -8)
first_draw_y_up:
        .byte $00,$01                          ; F2A9
        .dbyt scroll_y_dist              ; F2AB
        .dbyt bg_scroll_y_dist           ; F2AD
        .dbyt scroll_y_next              ; F2AF
        .dbyt bg_scroll_y_next           ; F2B1
        .byte $08                              ; F2B3

; 한 방 앞으로 갈 때 칸 배열의 부호 있는 주소 증분. 인덱스: 방향(0 열-1, 1 열+1, 2 행+1, 3 행-1)
maze_cell_steps:
        .byte $C0,$40,$04,$FC                  ; F2C8

; 행과 열의 부호 있는 증분. 인덱스: 방향
maze_row_col_steps:
        .byte $00,$FF                          ; F2CC  방향 0
        .byte $00,$01                          ; F2CE  방향 1
        .byte $01,$00                          ; F2D0  방향 2
        .byte $FF,$00                          ; F2D2  방향 3

; 첫 방의 행과 열. 인덱스: stage_variant; 셋째 항목은 쓰이지 않음
maze_start_cells:
        .byte $00,$0A                          ; F2D4
        .byte $00,$0A                          ; F2D6
        .byte $00,$0A                          ; F2D8

; 첫 방향. 인덱스: stage_variant; 셋째 항목은 쓰이지 않음
maze_start_dirs:
        .byte $00,$02,$00                      ; F2DA

; 팔레트 블록 4개(색 32 개씩)의 팔레트 RAM. 인덱스: 제어 레지스터 6 사본의 비트 4-5
color_anim_palettes:
        .dbyt PALETTE                    ; F2F1
        .dbyt PALETTE+$40                ; F2F3
        .dbyt PALETTE+$80                ; F2F5
        .dbyt PALETTE+$C0                ; F2F7

; 제어 레지스터 6 사본의 RAM 주소. 인덱스: 칩
ctrl6_shadow_ptrs:
        .dbyt shadow_k1_ctrl6            ; F2F9  칩 1
        .dbyt shadow_k2_ctrl6            ; F2FB  칩 2

; 미로 평면도의 모서리(픽셀): x(칩 y), y(칩 x). 인덱스: stage_variant; 셋째 항목은 쓰이지 않음
base_map_corners:
        .byte $62,$14                          ; F30D
        .byte $62,$14                          ; F30F
        .byte $54,$1A                          ; F311

; 카운트다운의 시작 값: 분, 십초 자리, 초. 인덱스: stage_variant
base_timer_start_times:
        .byte $01,$01,$00                      ; F317  스테이지 1: 1:10
        .byte $01,$05,$00                      ; F31A  스테이지 4: 1:50

; 숫자의 x: 분, 십초 자리, 초
base_timer_digit_x:
        .byte $38,$28,$20                      ; F31D

; base_timer_text 의 글: "@" = 빈칸, $3F 로 끝남
text_time_up:
        .byte $40,$54,$49,$4D,$45,$40,$55,$50,$40,$3F ; F320

; 빈칸 아홉 개, 같은 형식
text_time_up_erase:
        .byte $40,$40,$40,$40,$40,$40,$40,$40,$40,$3F ; F32A

; 적 하나가 쓰는 기록 자리 수. 인덱스: 배치 0-6 (enemy_layouts)
layout_slots:
        .byte $02,$02,$04,$09,$02,$06,$02      ; F358

; 대부분의 적이 쓰는 죽음 기록: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_normal:
        .dbyt 0                          ; F35F  점프 표 T_D0FD의 위치: snd_die_28
        .dbyt 0                          ; F361  점프 표 T_D101의 위치: snd_die_29
        .dbyt enemy_scores               ; F363
        .dbyt enemy_explosions           ; F365
        .dbyt 4                          ; F367  점프 표 T_D13E의 위치: die_start
        .dbyt 2                          ; F369  점프 표 T_D141의 위치: dying

; 유형 1D, 1E, 27 의 죽음 기록(enemy_damage_snd1f): x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_snd1f:
        .dbyt 4                          ; F36B  점프 표 T_D0FD의 위치: snd_die_1f
        .dbyt 4                          ; F36D  점프 표 T_D101의 위치: snd_die_29b
        .dbyt enemy_scores               ; F36F
        .dbyt enemy_explosions           ; F371
        .dbyt 4                          ; F373  점프 표 T_D13E의 위치: die_start
        .dbyt 2                          ; F375  점프 표 T_D141의 위치: dying

; 유형 10, 11 의 죽음 기록: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_core:
        .dbyt 6                          ; F377  점프 표 T_D0FD의 위치: snd_die_22
        .dbyt 6                          ; F379  점프 표 T_D101의 위치: snd_die_23
        .dbyt enemy_scores               ; F37B
        .dbyt enemy_explosions           ; F37D
        .dbyt 4                          ; F37F  점프 표 T_D13E의 위치: die_start
        .dbyt 4                          ; F381  점프 표 T_D141의 위치: dying_boss

; 유형 15 (E19F)와 2D (E662, E679)의 죽음 기록; D079 의 로더는 쓰이지 않음: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_boss:
        .dbyt 6                          ; F383  점프 표 T_D0FD의 위치: snd_die_22
        .dbyt 6                          ; F385  점프 표 T_D101의 위치: snd_die_23
        .dbyt enemy_scores               ; F387
        .dbyt enemy_explosions           ; F389
        .dbyt 4                          ; F38B  점프 표 T_D13E의 위치: die_start
        .dbyt 6                          ; F38D  점프 표 T_D141의 위치: dying_stage_boss

; 유형 20의 죽음 기록: x >= $80일 때 소리, x < $80일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_car:
        .dbyt 2                          ; F38F  점프 표 T_D0FD의 위치: snd_die_2d
        .dbyt 2                          ; F391  점프 표 T_D101의 위치: snd_die_2d
        .dbyt enemy_scores               ; F393
        .dbyt enemy_explosions           ; F395
        .dbyt 4                          ; F397  점프 표 T_D13E의 위치: die_start
        .dbyt 2                          ; F399  점프 표 T_D141의 위치: dying

; 유형 34의 죽음 기록: x >= $80일 때 소리, x < $80일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_split:
        .dbyt 2                          ; F39B  점프 표 T_D0FD의 위치: snd_die_2d
        .dbyt 2                          ; F39D  점프 표 T_D101의 위치: snd_die_2d
        .dbyt enemy_scores               ; F39F
        .dbyt enemy_explosions           ; F3A1
        .dbyt 2                          ; F3A3  점프 표 T_D13E의 위치: die_split
        .dbyt 0                          ; F3A5  점프 표 T_D141의 위치: dying_split

; 유형 0-6의 죽음 기록: 무기 아이템이 나타남: x >= $80 일 때 소리, x < $80 일 때 소리, 점수 표, 폭발 부류 표, 죽음 시작, 죽음 진행
death_drop_item:
        .dbyt 0                          ; F3A7  점프 표 T_D0FD의 위치: snd_die_28
        .dbyt 0                          ; F3A9  점프 표 T_D101의 위치: snd_die_29
        .dbyt enemy_scores               ; F3AB
        .dbyt enemy_explosions           ; F3AD
        .dbyt 0                          ; F3AF  점프 표 T_D13E의 위치: die_drop_item
        .dbyt 2                          ; F3B1  점프 표 T_D141의 위치: dying

; die_drop_item 의 생성 스크립트: 유형 7, 바로 만듦(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
item_drop_script:
        .byte $00,$07,$00,$00                  ; F3B3  0 뒤 유형 07, 위치 +0, +0
        .byte $00                              ; F3B7  끝

; die_split 의 생성 스크립트, 유형 34 (spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
split_script:
        .byte $01,$3B,$10,$E0                  ; F3B8  1 뒤 유형 3B, 위치 +16, -32
        .byte $04,$3C,$30,$48                  ; F3BC  4 뒤 유형 3C, 위치 +48, +72
        .byte $00                              ; F3C0  끝

; 폭발 부류(explosion_anims). 인덱스: 적 유형; 00-42 만 유형이고 나머지는 0
enemy_explosions:
        .byte $0B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$00 ; F3C1  유형 00-0F
        .byte $04,$03,$00,$05,$00,$0A,$00,$00,$00,$00,$00,$00,$01,$03,$0B,$0B ; F3D1  유형 10-1F
        .byte $08,$00,$00,$00,$00,$09,$0B,$09,$00,$00,$00,$00,$00,$0A,$0B,$00 ; F3E1  유형 20-2F
        .byte $00,$00,$00,$00,$06,$00,$0B,$0B,$00,$00,$00,$00,$00,$00,$00,$00 ; F3F1  유형 30-3F
        .byte $0B,$00,$00,$00,$00,$00,$0B,$0B,$00,$00,$00,$00,$00,$00,$00,$00 ; F401  유형 40-4F

; 명령 4(b0:6790)에 줄 점수 번호: 1 = 300, 2 = 500, 3 = 700, 4 = 1000, 5 = 2000, 6 = 5000, 7 = 7000, 8 = 10000, 9 = 1000000. 인덱스: 적 유형; 00-42 만 유형
enemy_scores:
        .byte $01,$04,$04,$04,$04,$04,$04,$04,$01,$01,$01,$01,$08,$05,$05,$01 ; F411  유형 00-0F
        .byte $05,$07,$01,$05,$05,$08,$01,$01,$08,$01,$01,$01,$05,$05,$02,$01 ; F421  유형 10-1F
        .byte $06,$01,$01,$01,$04,$04,$01,$05,$05,$01,$01,$01,$01,$08,$01,$05 ; F431  유형 20-2F
        .byte $01,$01,$01,$01,$08,$02,$05,$05,$02,$02,$09,$01,$01,$01,$01,$01 ; F441  유형 30-3F
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01 ; F451  유형 40-4F

; 뱅크 B의 애니메이션 목록(부류 3은 고정 ROM). 인덱스: 폭발 부류; 부류 7은 없음
explosion_anims:
        .dbyt enemy_death_0_anims        ; F461  부류 0
        .dbyt enemy_death_1_anims        ; F463  부류 1
        .dbyt enemy_death_2_anims        ; F465  부류 2
        .dbyt explosion_3_list           ; F467  부류 3
        .dbyt enemy_death_4_anims        ; F469  부류 4
        .dbyt enemy_death_5_anims        ; F46B  부류 5
        .dbyt enemy_death_6_anims        ; F46D  부류 6
        .byte $00,$00                          ; F46F  부류 7
        .dbyt enemy_death_8_anims        ; F471  부류 8
        .dbyt enemy_death_9_anims        ; F473  부류 9
        .dbyt enemy_death_10_anims       ; F475  부류 0A
        .dbyt enemy_death_11_anims       ; F477  부류 0B

; 폭발 부류 3: 부분마다 애니메이션 포인터 하나
explosion_3_list:
        .dbyt explosion_3_anim           ; F479
        .dbyt explosion_3_anim           ; F47B

; 애니메이션: 속성, 색 바이트, 프레임 수, 코드; 프레임 수와 코드로 된 항목들; 끝 00, 플래그(b7 = 끝남), 포인터
explosion_3_anim:
        .byte $C8,$00,$06,$00                  ; F47D
        .byte $06,$04                          ; F481
        .byte $06,$08                          ; F483
        .byte $06,$0C                          ; F485
        .byte $06,$10                          ; F487
        .byte $06,$D0                          ; F489
        .byte $06,$D4                          ; F48B
        .byte $06,$D8                          ; F48D
        .byte $06,$D4                          ; F48F
        .byte $06,$D0                          ; F491
        .byte $06,$10                          ; F493
        .byte $06,$0C                          ; F495
        .byte $06,$08                          ; F497
        .byte $06,$04                          ; F499
        .byte $06,$00                          ; F49B

; 끝 기록이 자기 자신을 가리킨다: 첫 바이트가 0이므로 애니메이션은 멈춘 채로 있다
explosion_3_end:
        .byte $00,$80                          ; F49D
        .dbyt explosion_3_end            ; F49F

; 칩 1의 팔레트 블록 4개의 팔레트 RAM. 인덱스: shadow_k1_ctrl6 의 비트 4-5
enemy_color_palettes:
        .dbyt PALETTE                    ; F4A1
        .dbyt PALETTE+$40                ; F4A3
        .dbyt PALETTE+$80                ; F4A5
        .dbyt PALETTE+$C0                ; F4A7

; 유형 1-6: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
weapon_box_sizes:
        .byte $00,$0C,$FF                      ; F4B3

; in_window_middle 의 창, 경계 포함, in_window 용
middle_window:
        .byte $00,$20,$00,$E0                  ; F4B6  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$10,$00,$E0                  ; F4BA  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 0: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 이어서 워드: 비행 방향의 속도, 흔들리는 축의 가속도, 그 속도 한계
flyer_init_data:
        .byte $00,$0C,$01                      ; F4C2
        .byte $FE,$80,$00,$26,$03,$00          ; F4C5

; 유형 0의 창, 경계 포함, in_window 용
flyer_window:
        .byte $00,$00,$00,$F0                  ; F4CB  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$F0                  ; F4CF  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 7, 스테이지 유형이 1이 아닐 때: 접촉 판정 반폭, 피격 판정 반폭(0 = 탄이 통과); 워드: x 속도, y 속도(위로), y 가속도
item_init_other:
        .byte $1A,$00                          ; F4D7
        .byte $FF,$00,$FD,$00,$00,$10          ; F4D9

; 유형 7, 스테이지 유형 1: 접촉 판정 반폭, 피격 판정 반폭(0 = 탄이 통과); 워드: x 속도, y 속도(위로), y 가속도
item_init_type1:
        .byte $1A,$00                          ; F4DF
        .byte $FF,$80,$FD,$00,$00,$10          ; F4E1

; 아이템을 집은 플레이어의 +$22 에 넣을 값. 인덱스: 아이템 변형 0-5 (+$16)
item_pickup_codes:
        .byte $20,$02,$04,$0A,$14,$80          ; F4E7

; 유형 24: 접촉 판정 반폭, 피격 판정 반폭(0 = 탄이 통과); 워드: x 속도, y 속도(위로), y 가속도
item24_init_data:
        .byte $1A,$00                          ; F4F3
        .byte $FF,$E0,$FE,$40,$00,$10          ; F4F5

; 유형 19: 길이 절반, 높이 절반, 바닥 종류(+$1A, platform_find 가 돌려줌)
platform_sizes:
        .byte $20,$04,$04                      ; F4FF

; 유형 19의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
platform_path:
        .byte $40,$00,$80,$00,$00              ; F502  64프레임, x +0.5, y +0
platform_path_loop:
        .byte $80,$FF,$80,$00,$00              ; F507  128프레임, x -0.5, y +0
        .byte $80,$00,$80,$00,$00              ; F50C  128프레임, x +0.5, y +0
        .byte $00,$00                          ; F511  끝, 플래그 00
        .dbyt platform_path_loop         ; F513

; 유형 19의 창, 경계 포함, in_window 용
platform_window:
        .byte $00,$00,$00,$00                  ; F515  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$F8                  ; F519  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 16, 2A, 2B: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
loop_sizes:
        .byte $00,$00,$FF                      ; F535

; 유형 16, 17, 2A, 2B 의 창, 경계 포함, in_window 용
loop_window:
        .byte $00,$10,$00,$D0                  ; F538  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$D0                  ; F53C  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 17: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
mover17_sizes:
        .byte $10,$00,$FF                      ; F548

; 유형 17의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
mover17_path:
        .byte $40,$00,$80,$00,$00              ; F54B  64프레임, x +0.5, y +0
mover17_path_loop:
        .byte $80,$FF,$80,$00,$00              ; F550  128프레임, x -0.5, y +0
        .byte $80,$00,$80,$00,$00              ; F555  128프레임, x +0.5, y +0
        .byte $00,$00                          ; F55A  끝, 플래그 00
        .dbyt mover17_path_loop          ; F55C

; 유형 8, B: 접촉 판정 반폭, 피격 판정 반폭; 워드: 폭발마다 x 이동량(-64 픽셀), y 이동량
blast_init_data:
        .byte $0C,$00                          ; F572
        .byte $C0,$00,$00,$00                  ; F574

; 유형 8의 창, 경계 포함, in_window 용
blast_window:
        .byte $00,$50,$00,$A0                  ; F578  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$50,$00,$A0                  ; F57C  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 18: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
core18_sizes:
        .byte $00,$0C,$16                      ; F596

; 유형 18의 창, 경계 포함, in_window 용
core18_window:
        .byte $00,$20,$00,$A0                  ; F599  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$B0                  ; F59D  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 18 의 폭발이 끝날 때의 생성 스크립트(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
core18_blast_script:
        .byte $00,$2C,$F0,$78                  ; F5A1  0 뒤 유형 2C, 위치 -16, +120
        .byte $00                              ; F5A5  끝

; 유형 0C: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
core0c_sizes:
        .byte $00,$0A,$14                      ; F5B4

; 유형 3 스테이지에만 있는 유형 0C 의 창, 경계 포함, in_window 용
core0c_window:
        .byte $00,$10,$00,$A0                  ; F5B7  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 12: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
after_blast_sizes:
        .byte $00,$00,$00                      ; F5C3

; 유형 0D: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_d_sizes:
        .byte $00,$0C,$05,$00                  ; F5D8

; 유형 0D, 1C의 창, 경계 포함, in_window 용
gun_d_window:
        .byte $00,$10,$00,$D0                  ; F5DC  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$08,$00,$C0                  ; F5E0  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 0D, 1C: 두 회전 단계 사이의 프레임 수. 인덱스: diff_level 0-15
gun_d_turn_times:
        .byte $20,$1E,$1A,$18,$16,$14,$12,$10,$0E,$0C,$0A,$09,$08,$07,$06,$04 ; F5E4

; 유형 1C: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_1c_sizes:
        .byte $00,$0C,$09,$00                  ; F606

; 유형 0E: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_e_sizes:
        .byte $00,$0F,$07,$01                  ; F61A

; 유형 0E의 창, 경계 포함, in_window 용
gun_e_window:
        .byte $00,$20,$00,$A0                  ; F61E  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$40,$00,$C0                  ; F622  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 0E: 두 회전 단계 사이의 프레임 수. 인덱스: diff_level 0-15
gun_e_turn_times:
        .byte $10,$10,$0F,$0E,$0D,$0C,$0B,$0A,$08,$06,$06,$04,$04,$04,$04,$04 ; F626

; 유형 13: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_13_sizes:
        .byte $00,$08,$0F,$02                  ; F63E

; 유형 13, 14의 창, 경계 포함, in_window 용
gun_fixed_window:
        .byte $00,$09,$00,$D0                  ; F642  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$D0                  ; F646  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 14: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력 + 난이도, 탄 종류(eshoot_init)
gun_14_sizes:
        .byte $00,$06,$0F,$03                  ; F652

; 유형 1E: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
target_1e_sizes:
        .byte $00,$0C,$FF                      ; F65C

; 유형 1D: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력, 탄 종류(eshoot_init)
gun_1d_sizes:
        .byte $00,$07,$06,$04                  ; F667

; 유형 10: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
target_10_sizes:
        .byte $00,$07,$FF                      ; F675

; 유형 11: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
target_11_sizes:
        .byte $00,$08,$FF                      ; F67E

; 유형 27: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
burst_27_sizes:
        .byte $00,$0C,$06                      ; F68D

; 유형 27, 28: 탄 유형, 상태 바이트, 탄의 +2 플래그
burst_shot_record:
        .byte $00,$C1,$00                      ; F690

; 유형 27, 28: 연발 뒤 해치가 열려 있는 프레임 수. 인덱스: diff_level 0-15
burst_open_times:
        .byte $C0,$B8,$B0,$A8,$A0,$98,$90,$88,$80,$78,$70,$68,$50,$40,$30,$20 ; F693

; 유형 27, 28: 해치가 다시 열릴 때까지의 프레임 수, 무작위 0-127 을 더함. 인덱스: diff_level 0-15
burst_delay_table:
        .byte $70,$6E,$6C,$6A,$68,$60,$50,$40,$30,$2C,$2A,$28,$26,$24,$22,$20 ; F6A3

; 유형 27: 탄의 부호 있는 x, y 오프셋. 인덱스: 탄 번호 0-2
burst_27_offsets:
        .byte $14,$0C                          ; F6B3
        .byte $08,$0C                          ; F6B5
        .byte $FC,$0C                          ; F6B7

; 유형 27: 탄의 방향 0-15. 인덱스: 탄 번호
burst_27_dirs:
        .byte $09,$08,$07                      ; F6B9

; 유형 28: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
burst_28_sizes:
        .byte $00,$1E,$0E                      ; F6C8

; 유형 28의 창, 경계 포함, in_window 용
burst_28_window:
        .byte $00,$20,$00,$C0                  ; F6CB  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$C0                  ; F6CF  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 28: 탄의 부호 있는 x, y 오프셋. 인덱스: 탄 번호 0-4
burst_28_offsets:
        .byte $04,$10                          ; F6D3
        .byte $10,$10                          ; F6D5
        .byte $1C,$10                          ; F6D7
        .byte $28,$10                          ; F6D9
        .byte $34,$10                          ; F6DB

; 유형 28: 탄의 방향 0-15. 인덱스: 탄 번호
burst_28_dirs:
        .byte $06,$07,$08,$09,$0A              ; F6DD

; 유형 25: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
target_25_sizes:
        .byte $00,$0C,$06                      ; F6E8

; 유형 15: 접촉 판정 반폭, 피격 판정 반폭, 내구력 + 2 * 난이도; 워드 x 속도(왼쪽으로 1픽셀)
boss_15_init_data:
        .byte $00,$0A,$20                      ; F6F1
        .byte $01,$00                          ; F6F4

; 유형 15: 두 번 던지는 사이의 프레임 수, 무작위 0-15을 더함. 인덱스: diff_level / 2 + boss_rate, 최대 15
boss_15_throw_times:
        .byte $C0,$B8,$B0,$A0,$90,$80,$70,$60,$50,$40,$30,$20,$18,$14,$10,$0D ; F6F6

; 유형 26: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
thrown_26_sizes:
        .byte $0E,$0C,$02                      ; F70C

; 유형 22, 23: 길이 절반, 높이 절반, 바닥 종류(+$1A)
lift_sizes:
        .byte $10,$04,$04                      ; F71F

; 유형 1B: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
sway_1b_sizes:
        .byte $10,$10,$01                      ; F726

; 유형 1B의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_1b:
        .byte $10,$00,$40,$01,$00              ; F729  16프레임, x +0.25, y +1
        .byte $08,$FF,$80,$01,$00              ; F72E  8프레임, x -0.5, y +1
        .byte $04,$00,$10,$01,$00              ; F733  4프레임, x +0.062, y +1
        .byte $04,$FF,$F0,$01,$00              ; F738  4프레임, x -0.062, y +1
        .byte $03,$01,$00,$00,$40              ; F73D  3프레임, x +1, y +0.25
        .byte $0C,$FF,$C0,$01,$00              ; F742  12프레임, x -0.25, y +1
        .byte $00,$00                          ; F747  끝, 플래그 00
        .dbyt path_1b                    ; F749

; 유형 1B의 창, 경계 포함, in_window 용
sway_1b_window:
        .byte $00,$00,$00,$00                  ; F74B  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$C8                  ; F74F  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 1A: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
dropper_1a_sizes:
        .byte $00,$00,$FF                      ; F757

; 유형 1A의 창, 경계 포함, in_window 용
dropper_1a_window:
        .byte $00,$00,$00,$00                  ; F75A  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$D0                  ; F75E  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 1A 의 생성 스크립트, 지연은 dropper_delay_table 값으로 바뀜(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
dropper_1a_script:
        .byte $01,$1F,$00,$00                  ; F762  1 뒤 유형 1F, 위치 +0, +0
        .byte $00                              ; F766  끝

; 유형 1A: 다음 유형 1F 까지의 프레임 수, 무작위 0-31 을 더함. 인덱스: diff_level 0-15
dropper_delay_table:
        .byte $E0,$DE,$DC,$DA,$D8,$D4,$D0,$CC,$C8,$C4,$C0,$BC,$B8,$B4,$B0,$70 ; F767

; 유형 1F: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 워드: x 속도, y 가속도
bouncer_1f_init_data:
        .byte $0E,$0E,$08                      ; F77F
        .byte $00,$20,$00,$10                  ; F782

; 유형 20: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 워드 x 속도; 탄 종류
car_init_data:
        .byte $20,$1A,$39                      ; F78E
        .byte $00,$C0                          ; F791
        .byte $05                              ; F793

; 유형 20: 프레임 수, 기준 높이에서의 부호 있는 y 오프셋; 끝 00, 그 뒤 처음부터
car_bobbing:
        .byte $0C,$FE                          ; F794
        .byte $10,$00                          ; F796
        .byte $04,$FF                          ; F798
        .byte $18,$00                          ; F79A
        .byte $08,$FF                          ; F79C
        .byte $02,$FE                          ; F79E
        .byte $04,$FF                          ; F7A0
        .byte $04,$00                          ; F7A2
        .byte $00                              ; F7A4  끝

; 유형 20 의 창(스테이지 유형 3, y 쌍은 0), 경계 포함, in_window 용
car_window:
        .byte $00,$00,$00,$BF                  ; F7A5  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$00                  ; F7A9  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 2D: 접촉 판정 반폭, 피격 판정 반폭, 내구력 + 2 * 난이도; x 속도용 워드, 이 유형은 전혀 쓰지 않음
boss_2d_init_data:
        .byte $00,$08,$0E                      ; F7BD
        .byte $00,$40                          ; F7C0

; 유형 2D: 한 국면의 프레임 수. 인덱스: 그림이 하나일 때 boss_rate 0-15 (E6BE), 분신들이 떨어져 있을 때 15 - boss_rate (E6EA)
boss_2d_phase_times:
        .byte $20,$1F,$1E,$1D,$1C,$1B,$1A,$19,$18,$17,$16,$15,$14,$13,$12,$11 ; F7C2

; 유형 2D: 두 번 던지는 사이의 프레임 수, 무작위 0-15을 더함. 인덱스: diff_level / 2 + boss_rate, 최대 15
boss_2d_throw_times:
        .byte $A0,$9C,$98,$90,$88,$84,$80,$78,$70,$68,$60,$58,$50,$30,$20,$08 ; F7D2

; 유형 2E, 40: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
homing_sizes:
        .byte $09,$06,$01                      ; F7F2

; 유형 30, 31의 창, 경계 포함, in_window 용
emitter_30_window:
        .byte $00,$20,$00,$D8                  ; F805  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 32의 창, 경계 포함, in_window 용
emitter_32_window:
        .byte $00,$20,$00,$80                  ; F809  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 33의 창, 경계 포함, in_window 용
emitter_33_window:
        .byte $00,$80,$00,$D8                  ; F80D  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 30-33: 다음 탄 줄까지의 프레임 수. 인덱스: 무작위 0-7
emitter_delays:
        .byte $80,$90,$A0,$B0,$C0,$D0,$E0,$F0  ; F811

; 적 탄 유형 7: 워드 x 속도, y 속도. 인덱스: 방향(-3)
eshot7_speeds:
        .byte $00,$00,$04,$00                  ; F821  아래
        .byte $00,$00,$FC,$00                  ; F825  위
        .byte $04,$00,$00,$00                  ; F829  왼쪽
        .byte $FC,$00,$00,$00                  ; F82D  오른쪽

; 적 탄 유형 7. 인덱스: 조각 번호 0-5 (+6)
eshot7_time_ptrs:
        .dbyt eshot7_times_0             ; F831  조각 0
        .dbyt eshot7_times_1             ; F833  조각 1
        .dbyt eshot7_times_2             ; F835  조각 2
        .dbyt eshot7_times_3             ; F837  조각 3
        .dbyt eshot7_times_4             ; F839  조각 4
        .dbyt eshot7_times_5             ; F83B  조각 5

; 한 조각의 상태 1(기다림), 2(나감), 3(서 있음)의 프레임 수
eshot7_times_0:
        .byte $01,$14,$19                      ; F83D
eshot7_times_1:
        .byte $04,$10,$18                      ; F840
eshot7_times_2:
        .byte $08,$0C,$17                      ; F843
eshot7_times_3:
        .byte $0C,$08,$16                      ; F846
eshot7_times_4:
        .byte $10,$04,$15                      ; F849
eshot7_times_5:
        .byte $14,$01,$14                      ; F84C

; 유형 3D-3F: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
press_sizes:
        .byte $07,$00,$04                      ; F85B

; 유형 3D-3F 의 창, 경계 포함, in_window 용
press_window:
        .byte $00,$00,$00,$E0                  ; F85E  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 3D의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_3d:
        .byte $60,$00,$00,$00,$40              ; F862  96프레임, x +0, y +0.25
        .byte $60,$00,$00,$FF,$C0              ; F867  96 프레임, x +0, y -0.25
        .byte $00,$01                          ; F86C  끝, 플래그 01
        .dbyt path_3d                    ; F86E

; 유형 3E의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_3e:
        .byte $18,$00,$00,$01,$00              ; F870  24프레임, x +0, y +1
        .byte $60,$00,$00,$00,$00              ; F875  96프레임, x +0, y +0
        .byte $18,$00,$00,$FF,$00              ; F87A  24프레임, x +0, y -1
        .byte $60,$00,$00,$00,$00              ; F87F  96프레임, x +0, y +0
        .byte $00,$01                          ; F884  끝, 플래그 01
        .dbyt path_3e                    ; F886

; 유형 3F의 이동 스크립트(motion_script_start): 프레임 수, 워드 x 속도, 워드 y 속도(8.8); 끝 00, 플래그, 이어 갈 단계의 포인터
path_3f:
        .byte $0C,$00,$00,$02,$00              ; F888  12프레임, x +0, y +2
        .byte $80,$00,$00,$00,$00              ; F88D  128프레임, x +0, y +0
        .byte $0C,$00,$00,$FE,$00              ; F892  12프레임, x +0, y -2
        .byte $80,$00,$00,$00,$00              ; F897  128프레임, x +0, y +0
        .byte $00,$01                          ; F89C  끝, 플래그 01
        .dbyt path_3f                    ; F89E

; 유형 3A: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
boss_3a_sizes:
        .byte $00,$18,$20                      ; F8B0

; 유형 3A의 창, 경계 포함, in_window 용
boss_3a_window:
        .byte $00,$00,$00,$A0                  ; F8B3  x(워드 -$0D), 스테이지 유형 3-5에서 읽음
        .byte $00,$00,$00,$B0                  ; F8B7  y(+3 b0, -$0A), 스테이지 유형 0-2에서 읽음

; 유형 3A 의 생성 스크립트: 보스 둘레의 폭발(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
boss_3a_chain_script:
        .byte $08,$21,$E0,$E0                  ; F8BB  8 뒤 유형 21, 위치 -32, -32
        .byte $10,$21,$10,$20                  ; F8BF  16 뒤 유형 21, 위치 +16, +32
        .byte $10,$21,$20,$F0                  ; F8C3  16 뒤 유형 21, 위치 +32, -16
        .byte $18,$21,$F0,$10                  ; F8C7  24 뒤 유형 21, 위치 -16, +16
        .byte $10,$21,$00,$D0                  ; F8CB  16 뒤 유형 21, 위치 +0, -48
        .byte $10,$21,$40,$C0                  ; F8CF  16 뒤 유형 21, 위치 +64, -64
        .byte $10,$21,$38,$28                  ; F8D3  16 뒤 유형 21, 위치 +56, +40
        .byte $10,$21,$10,$40                  ; F8D7  16 뒤 유형 21, 위치 +16, +64
        .byte $10,$21,$60,$00                  ; F8DB  16 뒤 유형 21, 위치 +96, +0
        .byte $10,$21,$F0,$B0                  ; F8DF  16 뒤 유형 21, 위치 -16, -80
        .byte $10,$21,$40,$60                  ; F8E3  16 뒤 유형 21, 위치 +64, +96
        .byte $10,$21,$00,$70                  ; F8E7  16 뒤 유형 21, 위치 +0, +112
        .byte $10,$21,$E0,$40                  ; F8EB  16 뒤 유형 21, 위치 -32, +64
        .byte $10,$21,$10,$40                  ; F8EF  16 뒤 유형 21, 위치 +16, +64
        .byte $00                              ; F8F3  끝

; 폭발 뒤의 유형 3A: 네 부분 모두 같은 정지 그림
boss_3a_blank_list:
        .dbyt boss_3a_blank_anim         ; F8F4
        .dbyt boss_3a_blank_anim         ; F8F6
        .dbyt boss_3a_blank_anim         ; F8F8
        .dbyt boss_3a_blank_anim         ; F8FA

; 애니메이션 머리: 속성, 색 바이트, 프레임 수(0 = 정지), 코드
boss_3a_blank_anim:
        .byte $86,$01,$00,$A0                  ; F8FC

; 유형 2F: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
hatch_2f_sizes:
        .byte $00,$0D,$04                      ; F906

; 유형 2F의 창, 경계 포함, in_window 용
hatch_2f_window:
        .byte $00,$10,$00,$D8                  ; F909  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 2F: 다음 유형 40 까지의 프레임 수. 인덱스: 무작위 0-3
hatch_2f_delays:
        .byte $60,$B2,$80,$C4                  ; F90D

; 유형 2F 의 생성 스크립트, 지연은 hatch_2f_delays 값으로 바뀜(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
hatch_2f_script:
        .byte $01,$40,$08,$08                  ; F911  1 뒤 유형 40, 위치 +8, +8
        .byte $00                              ; F915  끝

; 유형 2F: 한 부분짜리 애니메이션 목록
hatch_2f_anim_list:
        .dbyt hatch_2f_anim              ; F916

; 애니메이션: 속성, 색 바이트, 이어서 프레임 수와 코드로 된 항목들; 끝 00, 플래그, 포인터
hatch_2f_anim:
        .byte $08,$03                          ; F918
hatch_2f_anim_loop:
        .byte $08,$40                          ; F91A
        .byte $08,$44                          ; F91C
        .byte $08,$48                          ; F91E
        .byte $08,$4C                          ; F920
        .byte $08,$48                          ; F922
        .byte $08,$44                          ; F924
        .byte $00,$00                          ; F926  끝
        .dbyt hatch_2f_anim_loop         ; F928

; 유형 36, 37: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
egg_sizes:
        .byte $00,$0C,$10                      ; F934

; 유형 36, 37의 창, 경계 포함, in_window 용
egg_window:
        .byte $00,$00,$00,$D8                  ; F937  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 36: 닫힌 그림의 프레임 수. 인덱스: 무작위 0-3, 게임 중인 플레이어가 없으면 + 4; 두 절반은 같다
egg_36_closed_times:
        .byte $22,$10,$14,$80                  ; F93B
        .byte $22,$10,$14,$80                  ; F93F

; 유형 37: 닫힌 그림의 프레임 수. 인덱스: 무작위 0-3, 게임 중인 플레이어가 없으면 + 4; 두 절반은 같다
egg_37_closed_times:
        .byte $E2,$C0,$EC,$F8                  ; F943
        .byte $E2,$C0,$EC,$F8                  ; F947

; 유형 36, 37: 표시점에서 다음 그림의 프레임 수. 인덱스: 무작위 0-3
egg_pulse_times:
        .byte $04,$08,$0A,$02                  ; F94B

; 유형 36의 생성 스크립트(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
egg_36_script:
        .byte $01,$38,$00,$00                  ; F94F  1 뒤 유형 38, 위치 +0, +0
        .byte $00                              ; F953  끝

; 유형 37의 생성 스크립트(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
egg_37_script:
        .byte $01,$39,$00,$00                  ; F954  1 뒤 유형 39, 위치 +0, +0
        .byte $00                              ; F958  끝

; 유형 38, 39: 접촉 판정 반폭, 피격 판정 반폭, 내구력; 워드: x 속도, y 속도, y 가속도(유형 39 는 y 값의 부호를 뒤집음)
creature_init_data:
        .byte $0E,$0A,$02                      ; F96D
        .byte $00,$C0,$FD,$00,$00,$20          ; F970

; 유형 34: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A) + 2 * 난이도
boss_34_sizes:
        .byte $20,$18,$28                      ; F9F7

; 유형 34의 창, 경계 포함, in_window 용
boss_34_window:
        .byte $00,$00,$00,$D8                  ; F9FA  x(워드 -$0D), 스테이지 유형 3-5에서 읽음; y 쌍은 생략됨

; 유형 34: 한 그림의 프레임 수. 인덱스: 무작위 0-3
boss_34_picture_times:
        .byte $14,$1E,$10,$24                  ; F9FE

; 유형 34: 첫 무기를 가진 플레이어 한 명일 때의 멈춤 프레임 수. 인덱스: 난이도 DIP 설정 0-3
boss_34_pauses_easy:
        .byte $80,$60,$40,$10                  ; FA02

; 두 명이거나 다른 무기를 가진 플레이어일 때의 같은 표
boss_34_pauses_hard:
        .byte $30,$20,$10,$08                  ; FA06

; 유형 34 의 생성 스크립트, 첫 무기를 가진 플레이어 한 명: 물체 6개(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
boss_34_group_easy:
        .byte $04,$35,$18,$08                  ; FA0A  4 뒤 유형 35, 위치 +24, +8
        .byte $40,$35,$18,$08                  ; FA0E  64 뒤 유형 35, 위치 +24, +8
        .byte $3C,$35,$18,$08                  ; FA12  60 뒤 유형 35, 위치 +24, +8
        .byte $24,$35,$18,$08                  ; FA16  36 뒤 유형 35, 위치 +24, +8
        .byte $20,$35,$18,$08                  ; FA1A  32 뒤 유형 35, 위치 +24, +8
        .byte $1E,$35,$18,$08                  ; FA1E  30 뒤 유형 35, 위치 +24, +8
        .byte $00                              ; FA22  끝

; 유형 34 의 생성 스크립트, 두 명이거나 다른 무기: 물체 8개(spawn_script_start): 지연 프레임 수, 적 유형, 부호 있는 x, y 오프셋; 끝 00
boss_34_group_hard:
        .byte $04,$35,$18,$08                  ; FA23  4 뒤 유형 35, 위치 +24, +8
        .byte $30,$35,$18,$08                  ; FA27  48 뒤 유형 35, 위치 +24, +8
        .byte $0C,$35,$18,$08                  ; FA2B  12 뒤 유형 35, 위치 +24, +8
        .byte $22,$35,$18,$08                  ; FA2F  34 뒤 유형 35, 위치 +24, +8
        .byte $0E,$35,$18,$08                  ; FA33  14 뒤 유형 35, 위치 +24, +8
        .byte $1E,$35,$18,$08                  ; FA37  30 뒤 유형 35, 위치 +24, +8
        .byte $10,$35,$18,$08                  ; FA3B  16 뒤 유형 35, 위치 +24, +8
        .byte $0B,$35,$18,$08                  ; FA3F  11 뒤 유형 35, 위치 +24, +8
        .byte $00                              ; FA43  끝

; 유형 35: 접촉 판정 반폭(+$0D), 피격 판정 반폭(+$0F), 내구력(+$1A)
flyer_35_sizes:
        .byte $0D,$0C,$02                      ; FA4A

; 유형 35: 한 그림의 프레임 수. 인덱스: 무작위 0-3
flyer_35_picture_times:
        .byte $03,$06,$02,$0A                  ; FA4D

; 유형 35: 두 회전 사이의 프레임 수, 난이도 0-1. 인덱스: 무작위 0-3
flyer_35_turns_easy:
        .byte $10,$16,$18,$1E                  ; FA51

; 난이도 2-3의 같은 표
flyer_35_turns_hard:
        .byte $0B,$10,$12,$14                  ; FA55

; 플레이어를 향하지 않는 동안의 유형 35: 뱅크 B의 속도 표(2.5, 2.5, 2.25 또는 3.5픽셀, 읽는 쪽이 반으로 줄임). 인덱스: 무작위 0-3
flyer_35_speed_ptrs:
        .dbyt speeds_2_5px               ; FA59
        .dbyt speeds_2_5px               ; FA5B
        .dbyt speeds_2_25px              ; FA5D
        .dbyt speeds_3_5px               ; FA5F

; 배치 0-6: 자리 수(layout_slots)와 부분들의 위치(layout_offset_ptrs). 인덱스: 적 유형 00-42
enemy_layouts:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$02,$02,$02,$02,$02,$04,$04,$00 ; FAF3  유형 00-0F
        .byte $00,$00,$00,$04,$00,$00,$00,$00,$00,$01,$00,$00,$04,$00,$00,$00 ; FB03  유형 10-1F
        .byte $05,$02,$00,$00,$00,$00,$00,$00,$01,$00,$00,$00,$02,$00,$00,$00 ; FB13  유형 20-2F
        .byte $00,$00,$00,$00,$02,$00,$00,$00,$00,$00,$02,$02,$02,$06,$06,$06 ; FB23  유형 30-3F
        .byte $00,$00,$00                      ; FB33  유형 40-42

; 적 위치의 맵 변경: b0-6 map_replacements 의 기록, b7 = 칩 2의 레이어. 이를 묻지 않는 유형도 0. 인덱스: 적 유형 00-42
enemy_replacements:
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$01,$02,$03,$04,$05,$00,$00,$00 ; FB36  유형 00-0F
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$07,$00,$00,$00,$00,$00,$00,$00 ; FB46  유형 10-1F
        .byte $00,$00,$00,$00,$00,$86,$00,$86,$00,$00,$00,$00,$08,$00,$00,$00 ; FB56  유형 20-2F
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$0B,$09,$0A,$00,$00,$00 ; FB66  유형 30-3F
        .byte $00,$00,$00                      ; FB76  유형 40-42

; 적을 그리는 칩: 0 = 칩 2(19C0 부터 자리 12 개), 1 = 칩 1(1AE0 부터 자리 26 개). 인덱스: 적 유형 00-42
enemy_chips:
        .byte $00,$01,$01,$01,$01,$01,$01,$00,$01,$01,$01,$01,$01,$01,$01,$01 ; FB79  유형 00-0F
        .byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$00,$00 ; FB89  유형 10-1F
        .byte $01,$01,$01,$01,$00,$01,$00,$01,$01,$00,$01,$01,$01,$01,$00,$01 ; FB99  유형 20-2F
        .byte $01,$01,$01,$01,$01,$01,$00,$00,$01,$01,$01,$01,$01,$01,$01,$01 ; FBA9  유형 30-3F
        .byte $00,$01,$01                      ; FBB9  유형 40-42

; 첫 부분을 기준으로 한 적의 중심, 충돌용: x, y(8비트 덧셈). 인덱스: 적 유형 00-42
enemy_centres:
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; FBBC  유형 00-07
        .byte $20,$20,$20,$20,$20,$20,$20,$20,$20,$20,$10,$10,$10,$10,$10,$10 ; FBCC  유형 08-0F
        .byte $10,$10,$10,$10,$10,$10,$10,$18,$08,$18,$10,$10,$10,$10,$10,$10 ; FBDC  유형 10-17
        .byte $10,$10,$20,$08,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; FBEC  유형 18-1F
        .byte $38,$20,$20,$20,$20,$0C,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10 ; FBFC  유형 20-27
        .byte $20,$00,$10,$10,$10,$10,$10,$10,$10,$10,$10,$10,$08,$08,$10,$10 ; FC0C  유형 28-2F
        .byte $10,$10,$10,$10,$10,$10,$10,$10,$20,$10,$10,$10,$10,$10,$10,$10 ; FC1C  유형 30-37
        .byte $10,$10,$10,$10,$20,$20,$20,$20,$20,$20,$08,$21,$08,$21,$08,$21 ; FC2C  유형 38-3F
        .byte $08,$08,$00,$00,$00,$00          ; FC3C  유형 40-42

; 부분들의 오프셋. 인덱스: 배치. 첫 부분을 기준으로 한 워드 x, y의 목록, 둘째 부분부터
layout_offset_ptrs:
        .dbyt layout_offsets_0_3         ; FC42  배치 0, 자리 2개
        .dbyt layout_offsets_0_3         ; FC44  배치 1, 자리 2개
        .dbyt layout_offsets_0_3         ; FC46  배치 2, 자리 4개
        .dbyt layout_offsets_0_3         ; FC48  배치 3, 자리 9개
        .dbyt layout_offsets_4           ; FC4A  배치 4, 자리 2개
        .dbyt layout_offsets_5           ; FC4C  배치 5, 자리 6개
        .dbyt layout_offsets_6           ; FC4E  배치 6, 자리 2개

; 배치 0-3: 32 픽셀 격자에 놓인 부분들. 배치 1은 항목 1개, 배치 2는 3개, 배치 3은 8개 모두 씀
layout_offsets_0_3:
        .byte $00,$20,$00,$00                  ; FC50
        .byte $00,$00,$00,$20                  ; FC54
        .byte $00,$20,$00,$20                  ; FC58
        .byte $00,$40,$00,$00                  ; FC5C
        .byte $00,$40,$00,$20                  ; FC60
        .byte $00,$00,$00,$40                  ; FC64
        .byte $00,$20,$00,$40                  ; FC68
        .byte $00,$40,$00,$40                  ; FC6C

; 배치 4: 같은 자리에 두 부분
layout_offsets_4:
        .byte $00,$00,$00,$00                  ; FC70

; 배치 5: 항목 5개; 마지막 두 항목에는 도달하지 않음
layout_offsets_5:
        .byte $00,$20,$00,$00                  ; FC74
        .byte $00,$40,$00,$00                  ; FC78
        .byte $00,$00,$00,$20                  ; FC7C
        .byte $00,$20,$00,$20                  ; FC80
        .byte $00,$40,$00,$20                  ; FC84
        .byte $00,$10,$00,$20                  ; FC88  쓰이지 않음
        .byte $00,$30,$00,$20                  ; FC8C  쓰이지 않음

; 배치 6
layout_offsets_6:
        .byte $00,$00,$00,$10                  ; FC90

; 맵 변경(map_replace_blocks). 인덱스: enemy_replacements b0-6. 적을 기준으로 한 부호 있는 칩 y, 칩 x 오프셋, 세로 블록 수, 가로 블록 수(칩 방향),
; 열 단위로 저장된 블록 번호의 포인터(기록 0-8: 뱅크 5, 9-0B: 아래)
map_replacements:
        .byte $F0,$F0,$02,$02                  ; FC94  기록 0
        .dbyt blocks_replace_0           ; FC98
        .byte $20,$F8,$01,$02                  ; FC9A  기록 1
        .dbyt blocks_replace_1           ; FC9E
        .byte $20,$F8,$01,$02                  ; FCA0  기록 2
        .dbyt blocks_replace_2           ; FCA4
        .byte $00,$F8,$01,$02                  ; FCA6  기록 3
        .dbyt blocks_replace_3           ; FCAA
        .byte $20,$F8,$01,$02                  ; FCAC  기록 4
        .dbyt blocks_replace_4           ; FCB0
        .byte $D8,$F0,$03,$03                  ; FCB2  기록 5
        .dbyt blocks_replace_5           ; FCB6
        .byte $00,$00,$01,$01                  ; FCB8  기록 6
        .dbyt blocks_replace_6           ; FCBC
        .byte $F0,$08,$02,$01                  ; FCBE  기록 7
        .dbyt blocks_replace_7           ; FCC2
        .byte $00,$00,$02,$02                  ; FCC4  기록 8
        .dbyt blocks_replace_8           ; FCC8
        .byte $00,$00,$02,$02                  ; FCCA  기록 9
        .dbyt blocks_replace_9           ; FCCE
        .byte $00,$00,$02,$02                  ; FCD0  기록 0A
        .dbyt blocks_replace_0a          ; FCD4
        .byte $00,$00,$02,$02                  ; FCD6  기록 0B
        .dbyt blocks_replace_0b          ; FCDA

; map_replacements 의 기록 9에 쓰는 블록 번호, 2 x 2 블록, 열 단위
blocks_replace_9:
        .byte $01,$45,$01,$44                  ; FCDC
        .byte $01,$47,$01,$46                  ; FCE0

; map_replacements 의 기록 0A에 쓰는 블록 번호, 2 x 2 블록, 열 단위
blocks_replace_0a:
        .byte $00,$00,$00,$00                  ; FCE4
        .byte $02,$C7,$02,$D6                  ; FCE8

; map_replacements 의 기록 0B에 쓰는 블록 번호, 2 x 2 블록, 열 단위
blocks_replace_0b:
        .byte $01,$41,$01,$40                  ; FCEC
        .byte $01,$43,$01,$42                  ; FCF0

; 스테이지에 놓인 적. 인덱스: 스테이지; 스테이지 7은 항목이 없고, 대신 읽히는 워드는 첫 목록의 것이며 쓰이지 않는다(그 스테이지 유형은 아무것도 놓지 않는다)
enemy_list_ptrs:
        .dbyt enemy_list_stage0          ; FCF4  스테이지 0
        .dbyt room_layouts_stage1        ; FCF6  스테이지 1
        .dbyt enemy_list_stage2          ; FCF8  스테이지 2
        .dbyt enemy_list_stage3          ; FCFA  스테이지 3
        .dbyt room_layouts_stage4        ; FCFC  스테이지 4
        .dbyt enemy_list_stage5          ; FCFE  스테이지 5
        .dbyt enemy_list_stage6          ; FD00  스테이지 6

; 스테이지 0의 적. 항목: 워드 스크롤 거리, y(바이트), 적 유형. 그 거리보다 $58픽셀 앞에 이르면 적이 나타난다; 끝 FFFF
enemy_list_stage0:
        .byte $01,$20,$88,$02                  ; FD02  거리 288: y 136, weapon_box
        .byte $01,$E0,$1B,$00                  ; FD06  거리 480: y 27, flyer
        .byte $01,$F8,$68,$08                  ; FD0A  거리 504: y 104, blast
        .byte $02,$18,$68,$0B                  ; FD0E  거리 536: y 104, blast_b
        .byte $02,$A0,$80,$0D                  ; FD12  거리 672: y 128, gun_d
        .byte $03,$00,$58,$0D                  ; FD16  거리 768: y 88, gun_d
        .byte $03,$78,$60,$05                  ; FD1A  거리 888: y 96, weapon_box
        .byte $04,$90,$88,$0E                  ; FD1E  거리 1168: y 136, gun_e
        .byte $04,$B0,$C8,$0E                  ; FD22  거리 1200: y 200, gun_e
        .byte $04,$D8,$A0,$03                  ; FD26  거리 1240: y 160, weapon_box
        .byte $05,$40,$B8,$0D                  ; FD2A  거리 1344: y 184, gun_d
        .byte $05,$A4,$60,$14                  ; FD2E  거리 1444: y 96, gun_14
        .byte $05,$D0,$90,$0C                  ; FD32  거리 1488: y 144, core0c
        .byte $05,$E8,$60,$13                  ; FD36  거리 1512: y 96, gun_13
        .byte $05,$F0,$90,$12                  ; FD3A  거리 1520: y 144, after_blast
        .byte $06,$00,$A0,$12                  ; FD3E  거리 1536: y 160, after_blast
        .byte $06,$20,$88,$12                  ; FD42  거리 1568: y 136, after_blast
        .byte $06,$30,$98,$12                  ; FD46  거리 1584: y 152, after_blast
        .byte $06,$50,$A0,$12                  ; FD4A  거리 1616: y 160, after_blast
        .byte $FF,$FF,$80,$03                  ; FD4E  끝, 스크롤 거리가 여기까지 오지 않음; 마지막 두 바이트는 의미 없음

; 스테이지 6의 적. 항목: 워드 스크롤 거리, y(바이트), 적 유형. 그 거리보다 $58픽셀 앞에 이르면 적이 나타난다; 끝 FFFF
enemy_list_stage6:
        .byte $01,$50,$98,$04                  ; FD52  거리 336: y 152, weapon_box
        .byte $05,$E0,$A2,$00                  ; FD56  거리 1504: y 162, flyer
        .byte $05,$F0,$00,$00                  ; FD5A  거리 1520: y 0, flyer
        .byte $06,$00,$00,$41                  ; FD5E  거리 1536: y 0, switch_41
        .byte $06,$40,$50,$20                  ; FD62  거리 1600: y 80, car
        .byte $07,$00,$50,$20                  ; FD66  거리 1792: y 80, car
        .byte $07,$80,$00,$41                  ; FD6A  거리 1920: y 0, switch_41
        .byte $08,$DC,$68,$32                  ; FD6E  거리 2268: y 104, emitter
        .byte $08,$EC,$A8,$32                  ; FD72  거리 2284: y 168, emitter
        .byte $09,$98,$D0,$31                  ; FD76  거리 2456: y 208, emitter
        .byte $09,$98,$20,$30                  ; FD7A  거리 2456: y 32, emitter
        .byte $09,$E0,$70,$31                  ; FD7E  거리 2528: y 112, emitter
        .byte $0A,$40,$70,$30                  ; FD82  거리 2624: y 112, emitter
        .byte $0A,$80,$20,$30                  ; FD86  거리 2688: y 32, emitter
        .byte $0A,$80,$68,$02                  ; FD8A  거리 2688: y 104, weapon_box
        .byte $0A,$C0,$B8,$33                  ; FD8E  거리 2752: y 184, emitter
        .byte $0B,$38,$70,$33                  ; FD92  거리 2872: y 112, emitter
        .byte $0B,$58,$20,$30                  ; FD96  거리 2904: y 32, emitter
        .byte $0B,$90,$B0,$32                  ; FD9A  거리 2960: y 176, emitter
        .byte $0B,$98,$A1,$00                  ; FD9E  거리 2968: y 161, flyer
        .byte $0D,$88,$20,$3E                  ; FDA2  거리 3464: y 32, press_3e
        .byte $0D,$98,$80,$3D                  ; FDA6  거리 3480: y 128, press_3d
        .byte $0D,$A8,$20,$3D                  ; FDAA  거리 3496: y 32, press_3d
        .byte $0D,$D8,$80,$3E                  ; FDAE  거리 3544: y 128, press_3e
        .byte $0E,$18,$80,$3D                  ; FDB2  거리 3608: y 128, press_3d
        .byte $0E,$58,$00,$3F                  ; FDB6  거리 3672: y 0, press_3f
        .byte $0E,$D8,$80,$3D                  ; FDBA  거리 3800: y 128, press_3d
        .byte $0E,$F8,$80,$3E                  ; FDBE  거리 3832: y 128, press_3e
        .byte $0E,$E0,$05,$00                  ; FDC2  거리 3808: y 5, flyer
        .byte $0F,$08,$20,$3D                  ; FDC6  거리 3848: y 32, press_3d
        .byte $0F,$18,$20,$3E                  ; FDCA  거리 3864: y 32, press_3e
        .byte $0F,$18,$80,$3E                  ; FDCE  거리 3864: y 128, press_3e
        .byte $0F,$28,$20,$3E                  ; FDD2  거리 3880: y 32, press_3e
        .byte $0F,$38,$20,$3E                  ; FDD6  거리 3896: y 32, press_3e
        .byte $0F,$38,$80,$3E                  ; FDDA  거리 3896: y 128, press_3e
        .byte $0F,$58,$80,$3D                  ; FDDE  거리 3928: y 128, press_3d
        .byte $0F,$A8,$20,$3F                  ; FDE2  거리 4008: y 32, press_3f
        .byte $0F,$B8,$20,$3F                  ; FDE6  거리 4024: y 32, press_3f
        .byte $0F,$C8,$20,$3F                  ; FDEA  거리 4040: y 32, press_3f
        .byte $0F,$D8,$20,$3F                  ; FDEE  거리 4056: y 32, press_3f
        .byte $13,$80,$D0,$00                  ; FDF2  거리 4992: y 208, flyer
        .byte $14,$00,$00,$41                  ; FDF6  거리 5120: y 0, switch_41
        .byte $14,$08,$20,$35                  ; FDFA  거리 5128: y 32, flyer_35
        .byte $14,$28,$30,$35                  ; FDFE  거리 5160: y 48, flyer_35
        .byte $14,$30,$20,$35                  ; FE02  거리 5168: y 32, flyer_35
        .byte $14,$38,$20,$35                  ; FE06  거리 5176: y 32, flyer_35
        .byte $14,$3C,$C0,$35                  ; FE0A  거리 5180: y 192, flyer_35
        .byte $14,$40,$C0,$35                  ; FE0E  거리 5184: y 192, flyer_35
        .byte $14,$48,$3E,$34                  ; FE12  거리 5192: y 62, boss_34
        .byte $14,$F4,$00,$2F                  ; FE16  거리 5364: y 0, hatch_2f
        .byte $15,$14,$00,$2F                  ; FE1A  거리 5396: y 0, hatch_2f
        .byte $15,$74,$00,$2F                  ; FE1E  거리 5492: y 0, hatch_2f
        .byte $15,$94,$00,$2F                  ; FE22  거리 5524: y 0, hatch_2f
        .byte $15,$F4,$00,$2F                  ; FE26  거리 5620: y 0, hatch_2f
        .byte $15,$F4,$D0,$2F                  ; FE2A  거리 5620: y 208, hatch_2f
        .byte $16,$14,$00,$2F                  ; FE2E  거리 5652: y 0, hatch_2f
        .byte $16,$74,$D0,$2F                  ; FE32  거리 5748: y 208, hatch_2f
        .byte $16,$94,$00,$2F                  ; FE36  거리 5780: y 0, hatch_2f
        .byte $16,$E0,$00,$42                  ; FE3A  거리 5856: y 0, switch_42
        .byte $17,$00,$8E,$38                  ; FE3E  거리 5888: y 142, creature_38
        .byte $17,$10,$8E,$38                  ; FE42  거리 5904: y 142, creature_38
        .byte $17,$30,$24,$39                  ; FE46  거리 5936: y 36, creature_39
        .byte $17,$80,$8E,$36                  ; FE4A  거리 6016: y 142, egg_36
        .byte $17,$80,$8E,$38                  ; FE4E  거리 6016: y 142, creature_38
        .byte $17,$88,$24,$37                  ; FE52  거리 6024: y 36, egg_37
        .byte $17,$90,$24,$39                  ; FE56  거리 6032: y 36, creature_39
        .byte $17,$A0,$8C,$36                  ; FE5A  거리 6048: y 140, egg_36
        .byte $17,$A0,$20,$37                  ; FE5E  거리 6048: y 32, egg_37
        .byte $17,$A4,$8E,$38                  ; FE62  거리 6052: y 142, creature_38
        .byte $17,$B0,$8E,$38                  ; FE66  거리 6064: y 142, creature_38
        .byte $17,$B8,$90,$36                  ; FE6A  거리 6072: y 144, egg_36
        .byte $17,$B8,$48,$3A                  ; FE6E  거리 6072: y 72, boss_3a
        .byte $17,$C0,$20,$37                  ; FE72  거리 6080: y 32, egg_37
        .byte $17,$C1,$24,$39                  ; FE76  거리 6081: y 36, creature_39
        .byte $17,$90,$00,$2F                  ; FE7A  거리 6032: y 0, hatch_2f
        .byte $17,$91,$D0,$2F                  ; FE7E  거리 6033: y 208, hatch_2f
        .byte $17,$C8,$00,$42                  ; FE82  거리 6088: y 0, switch_42
        .byte $FF,$FF,$80,$03                  ; FE86  끝, 스크롤 거리가 여기까지 오지 않음; 마지막 두 바이트는 의미 없음

; 스테이지 3의 적. 항목: 워드 스크롤 거리, x(바이트), 적 유형. 그 거리보다 $58 픽셀 앞에 이르면 적이 나타난다; 끝 FFFF
enemy_list_stage3:
        .byte $00,$F4,$78,$17                  ; FE8A  거리 244: x 120, mover17
        .byte $00,$F4,$98,$16                  ; FE8E  거리 244: x 152, loop16
        .byte $00,$F4,$78,$2A                  ; FE92  거리 244: x 120, loop2a
        .byte $00,$F4,$58,$2B                  ; FE96  거리 244: x 88, loop2b
        .byte $01,$10,$90,$19                  ; FE9A  거리 272: x 144, platform
        .byte $01,$50,$20,$05                  ; FE9E  거리 336: x 32, weapon_box
        .byte $01,$80,$75,$00                  ; FEA2  거리 384: x 117, flyer
        .byte $01,$A0,$30,$00                  ; FEA6  거리 416: x 48, flyer
        .byte $01,$E8,$20,$0E                  ; FEAA  거리 488: x 32, gun_e
        .byte $02,$68,$30,$19                  ; FEAE  거리 616: x 48, platform
        .byte $02,$70,$C0,$0D                  ; FEB2  거리 624: x 192, gun_d
        .byte $03,$08,$A8,$1A                  ; FEB6  거리 776: x 168, dropper_1a
        .byte $02,$E0,$20,$0E                  ; FEBA  거리 736: x 32, gun_e
        .byte $03,$10,$58,$19                  ; FEBE  거리 784: x 88, platform
        .byte $03,$50,$30,$0D                  ; FEC2  거리 848: x 48, gun_d
        .byte $03,$78,$18,$04                  ; FEC6  거리 888: x 24, weapon_box
        .byte $03,$80,$30,$19                  ; FECA  거리 896: x 48, platform
        .byte $03,$88,$A0,$1A                  ; FECE  거리 904: x 160, dropper_1a
        .byte $04,$78,$3C,$1C                  ; FED2  거리 1144: x 60, gun_1c
        .byte $04,$78,$A4,$1C                  ; FED6  거리 1144: x 164, gun_1c
        .byte $04,$96,$5F,$28                  ; FEDA  거리 1174: x 95, burst_28
        .byte $04,$D8,$70,$18                  ; FEDE  거리 1240: x 112, core18
        .byte $FF,$FF,$80,$03                  ; FEE2  끝, 스크롤 거리가 여기까지 오지 않음; 마지막 두 바이트는 의미 없음

; 스테이지 1: 방의 적 배치(room_layout_ptrs). 인덱스: scroll_y_dist 의 상위 바이트 = 미로에서 방의 행
room_layouts_stage1:
        .byte $00,$00,$00,$00,$00,$01,$03,$00,$00,$00,$08,$00,$00,$00,$00,$00 ; FEE6

; 스테이지 4: 같음
room_layouts_stage4:
        .byte $00,$00,$00,$00,$00,$05,$04,$00,$00,$00,$03,$07,$00,$00,$00,$09 ; FEF6

; 미로 방의 적. 인덱스: 배치 0-9. 적 유형, x, y의 목록; 끝 FF
room_layout_ptrs:
        .dbyt room_layout_0              ; FF06  배치 0
        .dbyt room_layout_1              ; FF08  배치 1
        .dbyt room_layout_2              ; FF0A  배치 2
        .dbyt room_layout_3              ; FF0C  배치 3
        .dbyt room_layout_4              ; FF0E  배치 4
        .dbyt room_layout_5              ; FF10  배치 5
        .dbyt room_layout_6              ; FF12  배치 6
        .dbyt room_layout_7              ; FF14  배치 7
        .dbyt room_layout_8              ; FF16  배치 8
        .dbyt room_layout_9              ; FF18  배치 9
room_layout_0:
        .byte $10,$70,$80                      ; FF1A  target_10
        .byte $FF                              ; FF1D  끝
room_layout_1:
        .byte $10,$58,$80                      ; FF1E  target_10
        .byte $1D,$88,$80                      ; FF21  gun_1d
        .byte $FF                              ; FF24  끝
room_layout_2:
        .byte $10,$88,$80                      ; FF25  target_10
        .byte $1D,$58,$80                      ; FF28  gun_1d
        .byte $1E,$70,$8C                      ; FF2B  target_1e
        .byte $FF                              ; FF2E  끝
room_layout_3:
        .byte $10,$70,$8C                      ; FF2F  target_10
        .byte $1D,$70,$78                      ; FF32  gun_1d
        .byte $1E,$58,$8C                      ; FF35  target_1e
        .byte $FF                              ; FF38  끝
room_layout_4:
        .byte $10,$70,$80                      ; FF39  target_10
        .byte $1D,$5C,$80                      ; FF3C  gun_1d
        .byte $1D,$84,$80                      ; FF3F  gun_1d
        .byte $FF                              ; FF42  끝
room_layout_5:
        .byte $10,$58,$6C                      ; FF43  target_10
        .byte $1D,$58,$80                      ; FF46  gun_1d
        .byte $1D,$88,$80                      ; FF49  gun_1d
        .byte $FF                              ; FF4C  끝
room_layout_6:
        .byte $10,$70,$6C                      ; FF4D  target_10
        .byte $1D,$58,$78                      ; FF50  gun_1d
        .byte $1D,$88,$78                      ; FF53  gun_1d
        .byte $FF                              ; FF56  끝
room_layout_7:
        .byte $10,$70,$6C                      ; FF57  target_10
        .byte $1D,$58,$78                      ; FF5A  gun_1d
        .byte $1D,$70,$7C                      ; FF5D  gun_1d
        .byte $1D,$88,$78                      ; FF60  gun_1d
        .byte $1E,$88,$8C                      ; FF63  target_1e
        .byte $1E,$58,$8C                      ; FF66  target_1e
        .byte $FF                              ; FF69  끝
room_layout_8:
        .byte $11,$70,$80                      ; FF6A  target_11
        .byte $1D,$58,$80                      ; FF6D  gun_1d
        .byte $1D,$88,$80                      ; FF70  gun_1d
        .byte $FF                              ; FF73  끝
room_layout_9:
        .byte $11,$70,$80                      ; FF74  target_11
        .byte $1D,$58,$78                      ; FF77  gun_1d
        .byte $1D,$88,$78                      ; FF7A  gun_1d
        .byte $1E,$70,$8C                      ; FF7D  target_1e
        .byte $FF                              ; FF80  끝

; 스테이지 2의 적, 모두 시작할 때 만듦: 유형, x, y; 끝 FF
enemy_list_stage2:
        .byte $15,$70,$3C                      ; FF81  boss_15
        .byte $25,$70,$60                      ; FF84  target_25
        .byte $25,$48,$88                      ; FF87  target_25
        .byte $25,$70,$88                      ; FF8A  target_25
        .byte $25,$98,$88                      ; FF8D  target_25
        .byte $27,$48,$60                      ; FF90  burst_27
        .byte $27,$98,$60                      ; FF93  burst_27
        .byte $22,$18,$D4                      ; FF96  lift_right
        .byte $23,$C8,$D4                      ; FF99  lift_left
        .byte $FF                              ; FF9C  끝

; 스테이지 5의 적, 같은 형식
enemy_list_stage5:
        .byte $2D,$5C,$10                      ; FF9D  boss_2d
        .byte $2D,$84,$10                      ; FFA0  boss_2d
        .byte $25,$50,$68                      ; FFA3  target_25
        .byte $25,$70,$68                      ; FFA6  target_25
        .byte $25,$90,$68                      ; FFA9  target_25
        .byte $25,$70,$A0                      ; FFAC  target_25
        .byte $27,$70,$30                      ; FFAF  burst_27
        .byte $FF                              ; FFB2  끝
