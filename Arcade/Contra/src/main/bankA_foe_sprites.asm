* bankA_foe_sprites - 시작 주소 $6E8A, 뱅크 A
* 보병의 스프라이트 스크립트.

* 보병 유형 1, 2가 달림(A614 A670 A6F7 A746)
foe_run_gunner_script
        FCB    $88,$50                  ; 6E8A  종류 5: 부분 3개, 6프레임
foe_run_gunner_script_loop
        FCB    $00,$18,$20,$06          ; 6E8C
        FCB    $04,$19,$21,$06          ; 6E90
        FCB    $08,$1A,$22,$06          ; 6E94
        FCB    $0C,$1B,$23,$06          ; 6E98
        FCB    $10,$1C,$24,$06          ; 6E9C
        FCB    $14,$1D,$25,$86          ; 6EA0
        FDB    foe_run_gunner_script_loop ; 6EA4

* 달리는 보병이 점프(A56F A5FE A6D7 AACE)
foe_jump_script
        FCB    $88,$00                  ; 6EA6  종류 0: 부분 3개, 4프레임, 포인터 없음
        FCB    $64,$74,$75,$06          ; 6EA8
        FCB    $68,$76,$77,$16          ; 6EAC
        FCB    $6C,$78,$79,$7F          ; 6EB0
        FCB    $6C,$78,$79,$FF          ; 6EB4

* 읽는 곳을 찾지 못함
unused_sprite_script_6eb8
        FCB    $88,$00                  ; 6EB8  종류 0: 부분 3개, 4프레임, 포인터 없음
        FCB    $7C,$88,$89,$06          ; 6EBA
        FCB    $80,$8A,$8B,$0A          ; 6EBE
        FCB    $84,$8C,$8D,$0A          ; 6EC2
        FCB    $7C,$88,$89,$FF          ; 6EC6

* 보병이 물에 가라앉음(foe_sink, A589)
foe_sink_script
        FCB    $88,$01                  ; 6ECA  종류 0: 부분 3개, 4프레임, 포인터 없음
        FCB    $A8,$3F,$3F,$0A          ; 6ECC
        FCB    $AC,$3F,$3F,$06          ; 6ED0
        FCB    $B0,$3F,$3F,$08          ; 6ED4
        FCB    $B4,$3F,$3F,$FF          ; 6ED8

* 보병이 맞음; 4, $14, $15 를 뺀 모든 유형(foe_die_start, AC17)
foe_die_script
        FCB    $88,$01                  ; 6EDC  종류 0: 부분 3개, 9프레임, 포인터 없음
        FCB    $28,$3E,$3F,$08          ; 6EDE
        FCB    $2C,$3F,$3F,$06          ; 6EE2
        FCB    $1C,$3F,$3F,$05          ; 6EE6
        FCB    $20,$3F,$3F,$05          ; 6EEA
        FCB    $24,$3F,$3F,$05          ; 6EEE
        FCB    $0C,$3F,$3F,$05          ; 6EF2
        FCB    $10,$3F,$3F,$04          ; 6EF6
        FCB    $14,$3F,$3F,$03          ; 6EFA
        FCB    $18,$3F,$3F,$FF          ; 6EFE

* 보병 유형 1, 낮게 쏘려고 기다림(A5E1 A65E). 포인터 없는 끝 표시, 영향 없음(analysis/bugs/boss.md); 첫 프레임이 134 프레임 동안 이어져 충분히 길다
foe1_wait_pic
        FCB    $88,$20                  ; 6F02  종류 2: 부분 3개, 1프레임, 포인터 없음
        FCB    $5C,$1F,$26,$86          ; 6F04

* 보병 유형 1 발사(A64F). 여기도 포인터 없음
foe1_fire_pic
        FCB    $88,$20                  ; 6F08  종류 2: 부분 3개, 1프레임, 포인터 없음
        FCB    $60,$1F,$27,$86          ; 6F0A

* 보병 유형 2, 3이 서 있음(A6BA A734 A78B A82B). 포인터 없음; 뒤의 워드는 foe3_fire_by_dir 의 항목 0
foe_stand_pic
        FCB    $88,$00                  ; 6F0E  종류 0: 부분 3개, 1프레임, 포인터 없음
foe_stand_pic_loop
        FCB    $58,$1F,$56,$86          ; 6F10

* 보병 유형 3 발사(A7C6). 인덱스: 방향 -3 (0-7)
foe3_fire_by_dir
        FDB    foe3_fire_script_0       ; 6F14  방향 0
        FDB    foe3_fire_script_1       ; 6F16  방향 1
        FDB    foe3_fire_script_2       ; 6F18  방향 2
        FDB    foe3_fire_script_1       ; 6F1A  방향 3
        FDB    foe3_fire_script_0       ; 6F1C  방향 4
        FDB    foe3_fire_script_5       ; 6F1E  방향 5
        FDB    foe3_fire_script_5       ; 6F20  방향 6
        FDB    foe3_fire_script_5       ; 6F22  방향 7
foe3_fire_script_0
        FCB    $88,$00                  ; 6F24  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $30,$4A,$4B,$06          ; 6F26
        FCB    $34,$4C,$4D,$06          ; 6F2A
        FCB    $30,$4A,$4B,$FF          ; 6F2E
foe3_fire_script_2
        FCB    $88,$F0                  ; 6F32  종류 F: 부분 3개, 3프레임, 포인터 없음
        FCB    $40,$52,$53,$06          ; 6F34
        FCB    $44,$54,$55,$06          ; 6F38
        FCB    $40,$52,$53,$FF          ; 6F3C
foe3_fire_script_5
        FCB    $88,$00                  ; 6F40  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $28,$48,$1F,$06          ; 6F42
        FCB    $2C,$49,$1F,$06          ; 6F46
        FCB    $28,$48,$1F,$FF          ; 6F4A
foe3_fire_script_1
        FCB    $88,$00                  ; 6F4E  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $38,$4E,$4F,$06          ; 6F50
        FCB    $3C,$50,$51,$06          ; 6F54
        FCB    $38,$4E,$4F,$FF          ; 6F58

* 달리는 보병(foe_start_run A50C, 그리고 A596 AAE4 AB95)
foe_run_script
        FCB    $88,$00                  ; 6F5C  종류 0: 부분 3개, 6프레임
foe_run_script_loop
        FCB    $A0,$9C,$9D,$06          ; 6F5E
        FCB    $A4,$9E,$9F,$06          ; 6F62
        FCB    $A8,$B8,$B9,$06          ; 6F66
        FCB    $AC,$BA,$BB,$06          ; 6F6A
        FCB    $B0,$BC,$BD,$06          ; 6F6E
        FCB    $B4,$BE,$BF,$86          ; 6F72
        FDB    foe_run_script_loop      ; 6F76

* 보병 유형 $0B 서 있음(AAAF AB7D)
foeB_stand_pic
        FCB    $88,$00                  ; 6F78  종류 0: 부분 3개, 1프레임, 포인터 없음
        FCB    $C0,$D4,$1F,$FF          ; 6F7A

* 보병 유형 $0B 던짐(AB37); 유형 2, 3의 서 있는 그림으로 끝남
foeB_throw_script
        FCB    $88,$00                  ; 6F7E  종류 0: 부분 3개, 4프레임
        FCB    $C4,$1F,$D5,$06          ; 6F80
        FCB    $C8,$D6,$D7,$06          ; 6F84
        FCB    $CC,$D8,$D9,$06          ; 6F88
        FCB    $D0,$DA,$DB,$86          ; 6F8C
        FDB    foe_stand_pic_loop       ; 6F90

* 보병 유형 $0C 발사(ACB0)
foeC_fire_script
        FCB    $88,$20                  ; 6F92  종류 2: 부분 3개, 3프레임, 포인터 없음
        FCB    $E0,$EA,$EB,$0C          ; 6F94
        FCB    $E4,$EC,$ED,$0C          ; 6F98
        FCB    $E0,$EA,$EB,$FF          ; 6F9C

* 보병 유형 $0C 기다림(ACA6 ACF0)
foeC_wait_pic
        FCB    $88,$20                  ; 6FA0  종류 2: 부분 3개, 1프레임, 포인터 없음
        FCB    $DC,$E8,$E9,$FF          ; 6FA2

* 보병 유형 4, 7, 닫힌 그림 또는 첫 그림(A8A5 A97C AA16)
foe7_closed_script
        FCB    $88,$B1                  ; 6FA6  종류 B: 부분 1개, 4프레임
foe7_closed_script_loop
        FCB    $B8,$09,$BC,$09,$C0,$09,$C4,$89 ; 6FA8
        FDB    foe7_closed_script_loop  ; 6FB0

* 보병 유형 7 닫힘(AA01)
foe7_closing_script
        FCB    $88,$01                  ; 6FB2  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $38,$3C,$3D,$0C          ; 6FB4
        FCB    $34,$3F,$3F,$0C          ; 6FB8
        FCB    $30,$3F,$3F,$FF          ; 6FBC

* 보병 유형 7 열림(A998)
foe7_opening_script
        FCB    $88,$01                  ; 6FC0  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $30,$3F,$3F,$0C          ; 6FC2
        FCB    $34,$3F,$3F,$0C          ; 6FC6
        FCB    $38,$3C,$3D,$FF          ; 6FCA

* 보병 유형 7, 쏜 뒤(A9E7)
foe7_fired_script
        FCB    $88,$01                  ; 6FCE  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $38,$3C,$3D,$06          ; 6FD0
        FCB    $5C,$A4,$A5,$06          ; 6FD4
        FCB    $38,$3C,$3D,$FF          ; 6FD8

* 읽는 곳을 찾지 못함
unused_sprite_script_6fdc
        FCB    $88,$B1                  ; 6FDC  종류 B: 부분 1개, 5프레임, 포인터 없음
        FCB    $C8,$06,$CC,$06,$D0,$06,$D4,$06 ; 6FDE
        FCB    $A0,$FF                  ; 6FE6

* 보병 유형 4, 점프 전(A8BF)
foe4_before_jump_script
        FCB    $88,$02                  ; 6FE8  종류 0: 부분 3개, 8프레임
        FCB    $80,$3F,$3F,$06          ; 6FEA
        FCB    $84,$3F,$3F,$06          ; 6FEE
        FCB    $88,$3F,$3F,$06          ; 6FF2
        FCB    $8C,$3F,$3F,$06          ; 6FF6
        FCB    $90,$3F,$3F,$06          ; 6FFA
        FCB    $94,$3F,$3F,$06          ; 6FFE
        FCB    $98,$B4,$B5,$06          ; 7002
foe4_before_jump_script_step7
        FCB    $9C,$B6,$B7,$86          ; 7006
        FDB    foe4_before_jump_script_step7 ; 700A

* 보병 유형 4 착지(A8FC)
foe4_landing_pic
        FCB    $88,$02                  ; 700C  종류 0: 부분 3개, 1프레임, 포인터 없음
        FCB    $A0,$A4,$A5,$FF          ; 700E

* 보병 유형 4 공격(A90E A930)
foe4_strike_script
        FCB    $88,$02                  ; 7012  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $A8,$A6,$A7,$08          ; 7014
        FCB    $AC,$B8,$B9,$08          ; 7018
        FCB    $B0,$BA,$BB,$FF          ; 701C

* 읽는 곳을 찾지 못함
unused_sprite_script_7020
        FCB    $88,$01                  ; 7020  종류 0: 부분 3개, 2프레임, 포인터 없음
        FCB    $00,$08,$09,$06          ; 7022
        FCB    $04,$0A,$0B,$FF          ; 7026

* 보병 유형 $0A 열림(ADD6)
foeA_open_script
        FCB    $88,$01                  ; 702A  종류 0: 부분 3개, 4프레임, 포인터 없음
        FCB    $A0,$3F,$3F,$06          ; 702C
        FCB    $50,$A6,$3F,$06          ; 7030
        FCB    $54,$A7,$3F,$06          ; 7034
        FCB    $58,$FE,$FF,$FF          ; 7038

* 보병 유형 $0A 닫힘(AE83)
foeA_close_script
        FCB    $88,$01                  ; 703C  종류 0: 부분 3개, 4프레임, 포인터 없음
        FCB    $58,$FE,$FF,$06          ; 703E
        FCB    $54,$A7,$3F,$06          ; 7042
        FCB    $50,$A6,$3F,$06          ; 7046
        FCB    $A0,$3F,$3F,$FF          ; 704A

* 보병 유형 $0A 열린 채 있음(AE61)
foeA_open_pic
        FCB    $88,$01                  ; 704E  종류 0: 부분 3개, 1프레임
foeA_open_pic_loop
        FCB    $58,$FE,$FF,$FF          ; 7050
        FDB    foeA_open_pic_loop       ; 7054

* 보병 유형 $0A, 수평으로 발사(AE19)
foeA_fire_level_script
        FCB    $88,$01                  ; 7056  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $D8,$F8,$F9,$06          ; 7058
        FCB    $DC,$FA,$FB,$06          ; 705C
        FCB    $D8,$F8,$F9,$FF          ; 7060

* 보병 유형 $0A, 나머지 모든 방향으로 발사(AE22)
foeA_fire_other_script
        FCB    $88,$01                  ; 7064  종류 0: 부분 3개, 3프레임, 포인터 없음
        FCB    $E0,$FC,$3F,$06          ; 7066
        FCB    $E4,$FD,$3F,$06          ; 706A
        FCB    $E0,$FC,$3F,$FF          ; 706E

* 보병 유형 $0E 열림(ADC8)
foeE_open_script
        FCB    $88,$B1                  ; 7072  종류 B: 부분 1개, 3프레임, 포인터 없음
        FCB    $E8,$06,$EC,$06,$F0,$FF  ; 7074

* 보병 유형 $0E 닫힘(AE8C)
foeE_close_script
        FCB    $88,$B1                  ; 707A  종류 B: 부분 1개, 3프레임, 포인터 없음
        FCB    $F0,$06,$EC,$06,$E8,$FF  ; 707C

* 보병 유형 $0E 발사(AE3F)
foeE_fire_script
        FCB    $88,$B1                  ; 7082  종류 B: 부분 1개, 3프레임, 포인터 없음
        FCB    $F0,$06,$F4,$06,$F0,$FF  ; 7084

* 보병 유형 $0E 열린 채 있음(AE6A)
foeE_open_pic
        FCB    $88,$B1                  ; 708A  종류 B: 부분 1개, 1프레임
foeE_open_pic_loop
        FCB    $F0,$FF                  ; 708C
        FDB    foeE_open_pic_loop       ; 708E

* 적 탄의 폭발(A1E8 A344 A38A B0BC)
eshot_explosion_script
        FCB    $88,$B0                  ; 7090  종류 B: 부분 1개, 6프레임, 포인터 없음
        FCB    $E8,$06,$EC,$06,$F0,$06,$F4,$06 ; 7092
        FCB    $F8,$06,$FC,$FF          ; 709A

* 통로 보병 유형 2: 다섯 명 무리가 달림(B355)
cfoe2_run_script
        FCB    $88,$B3                  ; 709E  종류 B: 부분 1개, 6프레임
cfoe2_run_script_loop
        FCB    $44,$06,$48,$06,$4C,$06,$50,$06 ; 70A0
        FCB    $54,$06,$58,$86          ; 70A8
        FDB    cfoe2_run_script_loop    ; 70AC

* 통로 보병이 걸음(B178)
cfoe_walk_script
        FCB    $88,$B3                  ; 70AE  종류 B: 부분 1개, 6프레임
cfoe_walk_script_loop
        FCB    $5C,$06,$60,$06,$64,$06,$68,$06 ; 70B0
        FCB    $6C,$06,$70,$86          ; 70B8
        FDB    cfoe_walk_script_loop    ; 70BC

* 통로 보병이 점프 뒤 서 있음(B2C0 B529)
cfoe_stand_script
        FCB    $88,$B3                  ; 70BE  종류 B: 부분 1개, 3프레임, 포인터 없음
        FCB    $74,$06,$78,$06,$74,$FF  ; 70C0

* 통로 보병 유형 1 점프(B29F B2EC)
cfoe1_jump_script
        FCB    $88,$B3                  ; 70C6  종류 B: 부분 1개, 8프레임, 포인터 없음
        FCB    $80,$06,$84,$06,$88,$06,$8C,$06 ; 70C8
        FCB    $90,$06,$94,$06,$98,$06,$9C,$FF ; 70D0

* 읽는 곳을 찾지 못함
unused_sprite_script_70d8
        FCB    $88,$B3                  ; 70D8  종류 B: 부분 1개, 4프레임
        FCB    $D0,$06                  ; 70DA
unused_sprite_script_70d8_step1
        FCB    $D4,$06,$D8,$06,$D4,$86  ; 70DC
        FDB    unused_sprite_script_70d8_step1 ; 70E2

* 통로 보병이 맞음(B465)
cfoe_die_script
        FCB    $88,$B3                  ; 70E4  종류 B: 부분 1개, 11프레임, 포인터 없음
        FCB    $A0,$06,$A4,$06,$A8,$06,$AC,$06 ; 70E6
        FCB    $B0,$06,$B4,$06,$B8,$06,$BC,$06 ; 70EE
        FCB    $C0,$06,$C4,$06,$C8,$FF  ; 70F6

* 핵이 있는 모든 미로 방의 정지 스프라이트(core_state_start, C91B)
core_room_sprites_1
        FCB    $88,$03                  ; 70FC  종류 0: 부분 3개, 1프레임
core_room_sprites_1_loop
        FCB    $CC,$FA,$FB,$86          ; 70FE
        FDB    core_room_sprites_1_loop ; 7102

* 핵이 있는 모든 미로 방의 정지 스프라이트, 다른 묶음(C912)
core_room_sprites_2
        FCB    $88,$03                  ; 7104  종류 0: 부분 3개, 1프레임
core_room_sprites_2_loop
        FCB    $7C,$F8,$F9,$86          ; 7106
        FDB    core_room_sprites_2_loop ; 710A

* 읽는 곳을 찾지 못함
unused_sprite_script_710c
        FCB    $88,$00                  ; 710C  종류 0: 부분 3개, 7프레임, 포인터 없음
        FCB    $90,$1F,$1F,$06          ; 710E
        FCB    $94,$1F,$1F,$06          ; 7112
        FCB    $98,$1F,$1F,$06          ; 7116
        FCB    $F0,$1F,$1F,$06          ; 711A
        FCB    $F4,$1F,$1F,$06          ; 711E
        FCB    $F8,$EE,$EF,$06          ; 7122
        FCB    $7C,$88,$89,$FF          ; 7126

* 탄 유형 3이 꼭대기에서 터짐(A252)
eshot3_burst_script
        FCB    $88,$B1                  ; 712A  종류 B: 부분 1개, 8프레임, 포인터 없음
        FCB    $50,$04,$58,$04,$5C,$04,$60,$0E ; 712C
        FCB    $64,$0F,$5C,$0A,$58,$06,$50,$FF ; 7134

* 탄 유형 4 폭발(A2FF)
eshot4_explosion_script
        FCB    $80,$C1                  ; 713C  종류 C: 부분 1개, 7프레임, 포인터 없음
        FCB    $43,$06,$44,$06,$45,$06,$46,$06 ; 713E
        FCB    $47,$06,$44,$06,$43,$FF  ; 7146

* 보병 유형 $0B 가 던진 탄(AB2F)
foeB_shot_script
        FCB    $80,$C2                  ; 714C  종류 C: 부분 1개, 4프레임
foeB_shot_script_loop
        FCB    $C3,$02,$C4,$02,$C5,$02,$C6,$86 ; 714E
        FDB    foeB_shot_script_loop    ; 7156

* 보병 유형 7의 탄(A9DA). 영향 없는 데이터 오류, 로켓은 애니메이션을 돌리지 않는다(analysis/bugs/foes.md): 넷째 지속 시간이 84 가 아니라 04 이다: 포인터 바이트 71 5A 가 프레임(코드 $71, 90 프레임)으로 재생되고, 이어서 86 DA; 그 뒤에 읽는 포인터는 C186
foe7_shot_script
        FCB    $80,$C2                  ; 7158  종류 C: 부분 1개, 4프레임
foe7_shot_script_loop
        FCB    $F8,$04,$F9,$04,$FA,$04,$FB,$04 ; 715A
        FDB    foe7_shot_script_loop    ; 7162

* 터진 탄 유형 3의 조각(A2AD). 포인터 없는 끝 표시, 영향 없음(analysis/bugs/boss.md); 첫 프레임이 134 프레임 동안 이어짐
eshot3_piece_pic
        FCB    $86,$DA                  ; 7164  종류 D: 부분 1개, 1프레임, 포인터 없음
        FCB    $C1,$86                  ; 7166

* 보통 적 탄, 깜박이며 나타나 그대로 있음(A08A EFE5)
eshot_script
        FCB    $86,$DA                  ; 7168  종류 D: 부분 1개, 4프레임
        FCB    $D0,$04,$D1,$04,$D2,$04  ; 716A
eshot_script_step3
        FCB    $C0,$86                  ; 7170
        FDB    eshot_script_step3       ; 7172

* 보병 유형 $0C 의 탄(ACD7)과 +2의 b0이 선 통로 탄(B24F)
eshot_large_pic
        FCB    $80,$C2                  ; 7174  종류 C: 부분 1개, 1프레임
eshot_large_pic_loop
        FCB    $C2,$86                  ; 7176
        FDB    eshot_large_pic_loop     ; 7178

* +2의 b0이 꺼진 통로 탄(B247)
cshot_small_pic
        FCB    $80,$DA                  ; 717A  종류 D: 부분 1개, 1프레임
cshot_small_pic_loop
        FCB    $CF,$86                  ; 717C
        FDB    cshot_small_pic_loop     ; 717E

* 플레이어 탄이 맞은 자리의 섬광(93D8 93F8)
pshot_flash_script
        FCB    $86,$DA                  ; 7180  종류 D: 부분 1개, 7프레임, 포인터 없음
        FCB    $C8,$04,$C9,$04,$CA,$04,$CB,$04 ; 7182
        FCB    $CC,$04,$CD,$04,$CE,$FF  ; 718A

* 읽는 곳을 찾지 못함
unused_sprite_script_7190
        FCB    $88,$30                  ; 7190  종류 3: 하반부, 부분 1-3, 4프레임, 포인터 없음
        FCB    $00,$18,$19,$06          ; 7192
        FCB    $04,$1A,$1B,$06          ; 7196
        FCB    $10,$20,$21,$06          ; 719A
        FCB    $14,$22,$23,$FF          ; 719E

* 읽는 곳을 찾지 못함
unused_sprite_script_71a2
        FCB    $88,$30                  ; 71A2  종류 3: 하반부, 부분 1-3, 4프레임, 포인터 없음
        FCB    $14,$22,$23,$06          ; 71A4
        FCB    $10,$20,$21,$06          ; 71A8
        FCB    $04,$1A,$1B,$06          ; 71AC
        FCB    $00,$18,$19,$F6          ; 71B0

* 읽는 곳을 찾지 못함
unused_sprite_script_71b4
        FCB    $88,$30                  ; 71B4  종류 3: 하반부, 부분 1-3, 1프레임, 포인터 없음
        FCB    $00,$18,$19,$86          ; 71B6

* 읽는 곳을 찾지 못함
unused_sprite_script_71ba
        FCB    $88,$B0                  ; 71BA  종류 B: 부분 1개, 6프레임, 포인터 없음
        FCB    $E8,$06,$EC,$06,$F0,$06,$F4,$06 ; 71BC
        FCB    $F8,$06,$FC,$FF          ; 71C4

* 읽는 곳을 찾지 못함
unused_sprite_script_71c8
        FCB    $80,$CA                  ; 71C8  종류 C: 부분 1개, 4프레임
unused_sprite_script_71c8_loop
        FCB    $FB,$05,$F8,$05,$F9,$05,$FA,$86 ; 71CA
        FDB    unused_sprite_script_71c8_loop ; 71D2

* 탄 유형 5(A31A)와 연발 적의 탄(DFD4)
eshot5_script
        FCB    $80,$D2                  ; 71D4  종류 D: 부분 1개, 4프레임
eshot5_script_loop
        FCB    $FC,$05,$FD,$05,$FE,$05,$FF,$86 ; 71D6
        FDB    eshot5_script_loop       ; 71DE

* 스테이지 = 3일 때의 보통 적 탄(A093 EFEE)
eshot_stage3_pic
        FCB    $86,$DA                  ; 71E0  종류 D: 부분 1개, 1프레임
eshot_stage3_pic_loop
        FCB    $F7,$86                  ; 71E2
        FDB    eshot_stage3_pic_loop    ; 71E4

* 포물선 탄: 유형 8(A35A), 통로 유형 1(B0D4)
eshot8_script
        FCB    $80,$C2                  ; 71E6  종류 C: 부분 1개, 10프레임
        FCB    $DE,$05,$DF,$05,$E6,$05  ; 71E8
eshot8_script_step3
        FCB    $E7,$05,$EE,$05,$EF,$05,$F6,$05 ; 71EE
        FCB    $D7,$05,$FA,$05,$FB,$86  ; 71F6
        FDB    eshot8_script_step3      ; 71FC

* 보병 유형 4가 맞음(AC1C)
foe4_die_script
        FCB    $C8,$00                  ; 71FE  종류 0: 부분 3개, 8프레임, 포인터 없음
        FCB    $C4,$5F,$5F,$06          ; 7200
        FCB    $C8,$5F,$5F,$06          ; 7204
        FCB    $CC,$5F,$5F,$06          ; 7208
        FCB    $24,$3F,$3F,$06          ; 720C
        FCB    $0C,$3F,$3F,$06          ; 7210
        FCB    $10,$3F,$3F,$06          ; 7214
        FCB    $14,$3F,$3F,$06          ; 7218
        FCB    $18,$3F,$3F,$FF          ; 721C

* 느린 통로 탄(B258)
cshot_slow_script
        FCB    $80,$C3                  ; 7220  종류 C: 부분 1개, 3프레임
cshot_slow_script_loop
        FCB    $FC,$06,$FD,$06,$FE,$86  ; 7222
        FDB    cshot_slow_script_loop   ; 7228

* 읽는 곳을 찾지 못함
unused_sprite_script_722a
        FCB    $C8,$B0                  ; 722A  종류 B: 부분 1개, 4프레임
unused_sprite_script_722a_loop
        FCB    $20,$04,$24,$04,$28,$04,$2C,$86 ; 722C
        FDB    unused_sprite_script_722a_loop ; 7234

* 보병 $20 달림(B5B2)
foe20_run_script
        FCB    $C8,$B2                  ; 7236  종류 B: 부분 1개, 6프레임
foe20_run_script_loop
        FCB    $38,$06,$3C,$06,$40,$06,$44,$06 ; 7238
        FCB    $48,$06,$4C,$86          ; 7240
        FDB    foe20_run_script_loop    ; 7244

* 읽는 곳을 찾지 못함
unused_sprite_script_7246
        FCB    $C8,$B2                  ; 7246  종류 B: 부분 1개, 7프레임
unused_sprite_script_7246_loop
        FCB    $54,$06,$58,$06,$5C,$06,$60,$06 ; 7248
        FCB    $64,$06,$68,$06,$6C,$86  ; 7250
        FDB    unused_sprite_script_7246_loop ; 7256

* 보병 $20 점프(B5F2)
foe20_jump_script
        FCB    $C8,$02                  ; 7258  종류 0: 부분 3개, 5프레임
        FCB    $50,$87,$87,$0A          ; 725A
        FCB    $74,$87,$87,$0C          ; 725E
        FCB    $78,$87,$87,$0A          ; 7262
        FCB    $7C,$85,$86,$06          ; 7266
foe20_jump_script_step4
        FCB    $80,$CA,$CB,$FF          ; 726A
        FDB    foe20_jump_script_step4  ; 726E

* 보병 $21 달림(B620 B6BF)
foe21_run_script
        FCB    $C8,$B2                  ; 7270  종류 B: 부분 1개, 6프레임
foe21_run_script_loop
        FCB    $88,$06,$8C,$06,$90,$06,$94,$06 ; 7272
        FCB    $98,$06,$9C,$86          ; 727A
        FDB    foe21_run_script_loop    ; 727E

* 읽는 곳을 찾지 못함
unused_sprite_script_7280
        FCB    $C8,$B2                  ; 7280  종류 B: 부분 1개, 6프레임, 포인터 없음
        FCB    $AC,$06,$B0,$06,$B4,$06,$64,$06 ; 7282
        FCB    $68,$06,$6C,$FF          ; 728A

* 보병 $21 발사(B6A7)
foe21_fire_script
        FCB    $C8,$B2                  ; 728E  종류 B: 부분 1개, 4프레임, 포인터 없음
        FCB    $A8,$04,$A0,$05,$A4,$05,$A0,$FF ; 7290

* 보병 유형 $14 를 나르는 물체(AF43)
foe14_carrier_script
        FCB    $C8,$22                  ; 7298  종류 2: 부분 3개, 2프레임
foe14_carrier_script_loop
        FCB    $CC,$D4,$D5,$06          ; 729A
        FCB    $D0,$D6,$D7,$86          ; 729E
        FDB    foe14_carrier_script_loop ; 72A2

* 보병 유형 $14, $15 가 맞음(AC21)
foe14_die_script
        FCB    $88,$01                  ; 72A4  종류 0: 부분 3개, 5프레임, 포인터 없음
        FCB    $24,$3F,$3F,$05          ; 72A6
        FCB    $0C,$3F,$3F,$05          ; 72AA
        FCB    $10,$3F,$3F,$04          ; 72AE
        FCB    $14,$3F,$3F,$03          ; 72B2
        FCB    $18,$3F,$3F,$FF          ; 72B6

* 명중 뒤의 폭발(foe_die_with, AC3E)
foe_explosion_script
        FCB    $C8,$B2                  ; 72BA  종류 B: 부분 1개, 7프레임, 포인터 없음
        FCB    $00,$06,$04,$06,$08,$06,$0C,$06 ; 72BC
        FCB    $10,$06,$14,$06,$18,$FF  ; 72C4
