; 아케이드 ROM의 뱅크 6. 게임은 여기의 표와 자료를 예전 주소 그대로 $6000의 창에서 읽는다. 워드는 상위 바이트가 먼저(.dbyt).
; 사이에 있는 6809 코드는 실행되지 않는다(주소를 지키려고 남겨 두었다. 표의 끝 뒤를 읽는 루틴도 있다). [이름] = ram.inc 에 주소가 있는 이름

        .segment "ARC6"

; 6809 코드 6000-620F, 실행되지 않음: input_system (code3/input_player.asm), coin_update (code3/input_player.asm), coin_counter_pulse
; (code3/input_player.asm), coin_detect (code3/input_player.asm), coin_to_credit (code3/input_player.asm), coin_accept (code3/input_player.asm),
; input_players (code3/input_player.asm), scroll_auto (code1/input_player.asm), room_change_timer (code1/input_player.asm), plr_aim_turn
; (code6/input_player.asm), plr_aim_set (code6/input_player.asm), plr_check_low (code2/input_player.asm), shot_beam_copy (code5/input_player.asm),
; shot_spiral_move (code5/input_player.asm)
        .byte $96,$36,$97,$37,$96,$32,$97,$36,$96,$2E,$97,$32,$B6,$00,$10,$43
        .byte $97,$2E,$8D,$01,$39,$8E,$10,$1C,$CE,$10,$3D,$8D,$30,$D6,$F3,$6D
        .byte $C4,$27,$04,$CA,$01,$20,$02,$C4,$FE,$D7,$F3,$F7,$00,$18,$30,$05
        .byte $CE,$10,$3F,$8D,$18,$D6,$F3,$6D,$C4,$27,$04,$CA,$02,$20,$02,$C4
        .byte $FD,$D7,$F3,$F7,$00,$18,$8D,$22,$D7,$F5,$8D,$33,$39,$4F,$E6,$02
        .byte $27,$0A,$5A,$E7,$02,$C1,$1E,$26,$10,$A7,$C4,$39,$E6,$84,$27,$09
        .byte $6A,$84,$4C,$A7,$C4,$C6,$3C,$E7,$02,$39,$D6,$2E,$DA,$32,$53,$D4
        .byte $36,$D4,$37,$C4,$07,$27,$3E,$34,$04,$0D,$17,$26,$00,$35,$84,$D6
        .byte $F5,$C5,$01,$27,$05,$8E,$10,$1C,$8D,$2C,$D6,$F5,$C5,$02,$27,$05
        .byte $8E,$10,$21,$8D,$21,$D6,$F5,$C5,$04,$27,$1A,$86,$01,$97,$F7,$96
        .byte $01,$81,$02,$27,$0A,$86,$01,$91,$03,$27,$04,$97,$03,$0F,$07,$0C
        .byte $1A,$26,$02,$0A,$1A,$39,$6C,$84,$6C,$01,$A6,$01,$A1,$03,$26,$F5
        .byte $86,$01,$97,$F7,$A6,$04,$9B,$1A,$25,$02,$97,$1A,$6F,$01,$39,$96
        .byte $2F,$97,$33,$96,$30,$97,$34,$B6,$00,$11,$43,$F6,$00,$12,$53,$84
        .byte $3F,$C4,$3F,$DD,$2F,$39,$96,$C6,$81,$03,$26,$09,$CC,$FF,$00,$F3
        .byte $3B,$42,$FD,$3B,$42,$96,$E5,$27,$1B,$D6,$D4,$C1,$01,$26,$06,$9B
        .byte $D0,$97,$D0,$20,$0F,$9B,$D2,$97,$D2,$96,$E5,$5F,$47,$56,$F3,$3B
        .byte $44,$FD,$3B,$44,$B6,$5B,$07,$26,$0B,$B6,$5B,$05,$27,$05,$86,$18
        .byte $B7,$5B,$07,$39,$7A,$5B,$07,$26,$0A,$0C,$E0,$B6,$5B,$08,$97,$E1
        .byte $7F,$5B,$05,$39,$C6,$01,$A6,$88,$15,$4A,$84,$07,$A1,$88,$1A,$27
        .byte $0D,$A6,$88,$15,$4C,$84,$07,$A1,$88,$1A,$26,$18,$C6,$FF,$E7,$88
        .byte $19,$86,$03,$A7,$88,$17,$A6,$88,$1A,$48,$48,$AB,$88,$19,$84,$1F
        .byte $A7,$88,$18,$39,$6F,$88,$17,$A6,$88,$15,$48,$48,$84,$1F,$A7,$88
        .byte $18,$39,$A6,$16,$81,$AF,$23,$06,$86,$01,$A7,$88,$21,$39,$A6,$88
        .byte $2F,$81,$06,$27,$03,$6F,$88,$21,$39,$86,$80,$D6,$D4,$C1,$05,$27
        .byte $02,$86,$C0,$A7,$50,$A6,$C8,$D9,$A7,$51,$A6,$88,$32,$A7,$52,$A6
        .byte $C8,$DB,$A7,$53,$86,$02,$A7,$47,$A6,$C8,$E5,$A7,$5D,$A6,$88,$30
        .byte $A7,$54,$A6,$88,$31,$A7,$56,$EC,$88,$42,$ED,$5E,$EC,$88,$44,$ED
        .byte $C4,$39,$CE,$5B,$10,$96,$54,$48,$48,$33,$C6,$EC,$1E,$47,$56,$E3
        .byte $C4,$ED,$C4,$EC,$84,$47,$56,$E3,$42,$90,$B8,$ED,$42,$A6,$02,$BD
        .byte $62,$D5,$AB,$C4,$A7,$14,$A6,$02,$8B,$04,$BD,$62,$D5,$E6,$03,$C4
        .byte $FE,$D7,$A0,$1F,$89,$AB,$42,$A7,$16,$1D,$A9,$03,$84,$01,$9A,$A0
        .byte $A7,$03,$CE,$62,$10,$A6,$02,$84,$0F,$A6,$C6,$A7,$18,$6C,$02,$39

; 나선 탄의 스프라이트 코드, 인덱스 = 각도(0-15).
; [shot_spiral_codes]
        .byte $BB,$BB,$BB,$BF,$BF,$BF,$F7,$F7,$F7,$B8,$B8,$B8,$B9,$B9,$BA,$BA ; 6210

; 6809 코드 6220-6276, 실행되지 않음: orbit_update (code1/input_player.asm), orbit_start (code1/input_player.asm), orbit_part_init (code5/input_player.asm),
; orbit_part_picture (code5/input_player.asm)
        .byte $A6,$05,$84,$80,$26,$01,$39,$31,$88,$60,$A6,$0A,$10,$27,$00,$C9
        .byte $81,$FF,$27,$0F,$81,$02,$27,$06,$81,$01,$26,$4E,$6F,$28,$6F,$A8
        .byte $20,$20,$47,$CC,$07,$FF,$ED,$0A,$86,$03,$97,$54,$8D,$08,$31,$A8
        .byte $18,$0A,$54,$26,$F7,$39,$86,$80,$A7,$30,$CE,$62,$77,$96,$54,$4A
        .byte $A6,$C6,$A7,$22,$CE,$62,$7A,$A6,$22,$84,$0F,$A6,$C6,$C6,$01,$ED
        .byte $38,$CC,$80,$0C,$ED,$23,$39

; 스프라이트 세 개의 시작 각도, 인덱스 = tmp54 - 1.
; [orbit_start_angles]
        .byte $15,$0A,$00                ; 6277

; 도는 스프라이트의 스프라이트 코드, 인덱스 = 각도(0-15).
; [orbit_codes]
        .byte $3E,$3E,$3D,$3D,$3D,$3D,$3C,$3F,$3F,$3C,$3D,$3D,$3D,$3D,$3E,$3E ; 627A

; 6809 코드 628A-62F3, 실행되지 않음: orbit_move_all (code1/input_player.asm), orbit_part_move (code5/input_player.asm), sine16 (code5/input_player.asm),
; sine16_half (code5/input_player.asm)
        .byte $86,$03,$97,$54,$A6,$30,$2A,$02,$8D,$0F,$31,$A8,$18,$0A,$54,$26
        .byte $F3,$EC,$0A,$83,$00,$01,$ED,$0A,$39,$8D,$BF,$A6,$22,$8D,$2C,$AB
        .byte $14,$8B,$09,$A7,$34,$A6,$22,$8B,$04,$8D,$20,$47,$47,$E6,$11,$C1
        .byte $01,$22,$08,$8B,$F0,$E6,$22,$C4,$3F,$20,$04,$E6,$22,$C4,$1F,$54
        .byte $D7,$55,$9B,$55,$AB,$16,$A7,$36,$6C,$22,$39,$85,$08,$27,$04,$8D
        .byte $02,$40,$39,$85,$04,$27,$01,$43,$84,$03,$1F,$89,$5C,$34,$40,$CE
        .byte $62,$F4,$A6,$C6,$AB,$C5,$46,$35,$40,$39

; 사인파의 4분의 1, 진폭 $13.
; [sine16_table]
        .byte $00,$07,$0D,$10,$13        ; 62F4

; 6809 코드 62F9-6301, 실행되지 않음: orbit_end (code1/input_player.asm)
        .byte $6F,$30,$A6,$05,$84,$7F,$A7,$05,$39

; 플레이어의 한계, 1인일 때. 인덱스: 스테이지 유형 * 4. 열: 최소 y, 최대 y, 화면이 스크롤하기 시작하는 x(이보다 작을 때), 0.
; 스테이지 유형 3에서 첫 열은 이보다 작으면 화면이 스크롤하는 y이다.
; [plr_limits_one]
        .byte $14,$CF,$00,$00            ; 6302
        .byte $0C,$D8,$40,$00            ; 6306
        .byte $00,$00,$00,$00            ; 630A
        .byte $80,$C0,$04,$00            ; 630E
        .byte $00,$00,$00,$00            ; 6312

; 같은 표, 2인일 때.
; [plr_limits_two]
        .byte $14,$CF,$00,$00            ; 6316
        .byte $0C,$D8,$30,$00            ; 631A
        .byte $00,$00,$00,$00            ; 631E
        .byte $48,$C8,$04,$00            ; 6322
        .byte $00,$00,$00,$00            ; 6326

; 같은 표, 화면이 더 스크롤할 수 없을 때(보스, 또는 $10E3 이 스크롤을 잠갔을 때).
; [plr_limits_locked]
        .byte $0C,$D8,$00,$00            ; 632A

; 6809 코드 632E-6368, 실행되지 않음: plr_move (code2/input_player.asm)
        .byte $CE,$63,$2A,$96,$E3,$26,$24,$B6,$3B,$2D,$26,$1F,$CE,$63,$02,$96
        .byte $15,$81,$03,$26,$10,$CE,$63,$16,$10,$8E,$12,$D0,$8C,$12,$10,$27
        .byte $04,$10,$8E,$12,$10,$96,$D4,$48,$48,$33,$C6,$EC,$C4,$DD,$54,$EC
        .byte $42,$DD,$56,$CE,$63,$69,$96,$D4,$48,$6E,$D6

; 스테이지 유형 0-4별 이동. 스테이지 유형 5는 여기에 오지 않는다.
; [plr_move_table]
        .dbyt $6374                      ; 6369  -> plr_move_fixed
        .dbyt $6389                      ; 636B  -> plr_move_up
        .dbyt $6373                      ; 636D  -> plr_move_none
        .dbyt $63C5                      ; 636F  -> plr_move_right
        .dbyt $6373                      ; 6371  -> plr_move_none

; 6809 코드 6373-6451, 실행되지 않음: plr_move_none (code2/input_player.asm), plr_move_fixed (code2/input_player.asm), plr_move_up (code2/input_player.asm),
; plr_move_right (code5/input_player.asm), plr_above_screen (code5/input_player.asm), plr_scroll (code5/input_player.asm)
        .byte $39,$EC,$14,$E3,$1E,$91,$54,$23,$06,$91,$55,$22,$02,$ED,$14,$EC
        .byte $16,$E3,$84,$ED,$16,$39,$A6,$84,$2B,$0A,$EC,$16,$E3,$84,$90,$B8
        .byte $ED,$16,$20,$1D,$EC,$16,$E3,$84,$91,$56,$22,$11,$96,$15,$81,$03
        .byte $26,$06,$A6,$36,$81,$D0,$22,$09,$BD,$64,$3A,$20,$04,$90,$B8,$ED
        .byte $16,$EC,$14,$E3,$1E,$91,$54,$23,$08,$91,$55,$22,$04,$90,$B9,$ED
        .byte $14,$39,$A6,$1E,$2B,$0E,$EC,$14,$E3,$1E,$91,$55,$22,$04,$90,$B9
        .byte $ED,$14,$20,$1C,$EC,$14,$E3,$1E,$91,$54,$22,$10,$96,$15,$81,$03
        .byte $26,$06,$A6,$34,$91,$55,$24,$08,$8D,$4D,$20,$04,$90,$B9,$ED,$14
        .byte $A6,$03,$84,$FE,$97,$A0,$EC,$84,$E3,$16,$ED,$16,$E6,$84,$1D,$A9
        .byte $03,$84,$01,$9A,$A0,$A7,$03,$47,$25,$0E,$A6,$88,$36,$10,$26,$00
        .byte $06,$A6,$10,$8A,$40,$A7,$10,$39,$A6,$10,$84,$BF,$A7,$10,$A6,$88
        .byte $1B,$8A,$01,$A7,$88,$1B,$A7,$88,$33,$A7,$88,$4B,$A7,$88,$63,$A7
        .byte $88,$7B,$A7,$89,$00,$93,$39,$96,$E5,$26,$1E,$96,$E3,$26,$1A,$B6
        .byte $5B,$09,$26,$15,$7C,$5B,$09,$CE,$64,$52,$96,$D4,$48,$6E,$D6

; 스테이지 유형 0-4별 스크롤 루틴.
; [plr_scroll_table]
        .dbyt $645C                      ; 6452  -> plr_scroll_none
        .dbyt $645D                      ; 6454  -> plr_scroll_up
        .dbyt $645C                      ; 6456  -> plr_scroll_none
        .dbyt $6475                      ; 6458  -> plr_scroll_right
        .dbyt $645C                      ; 645A  -> plr_scroll_none

; 6809 코드 645C-64D8, 실행되지 않음: plr_scroll_none (code5/input_player.asm), plr_scroll_up (code5/input_player.asm), plr_scroll_right
; (code5/input_player.asm), plr_blink (code1/input_player.asm)
        .byte $39,$A6,$84,$81,$FD,$22,$02,$86,$FD,$5F,$DD,$58,$D3,$D0,$DD,$D0
        .byte $DC,$58,$F3,$3B,$42,$FD,$3B,$42,$39,$DC,$D2,$E3,$1E,$DD,$D2,$EC
        .byte $1E,$47,$56,$F3,$3B,$44,$FD,$3B,$44,$39,$A6,$88,$35,$27,$22,$6A
        .byte $88,$36,$26,$1E,$A6,$10,$8A,$40,$A7,$10,$A6,$19,$84,$0F,$A7,$19
        .byte $A6,$88,$11,$84,$0F,$A7,$88,$11,$A7,$88,$29,$A7,$88,$41,$6F,$88
        .byte $35,$39,$A6,$19,$84,$0F,$A7,$19,$A6,$88,$11,$84,$0F,$A7,$88,$11
        .byte $CE,$64,$D9,$96,$18,$84,$06,$44,$A6,$C6,$1F,$89,$EA,$19,$E7,$19
        .byte $AA,$88,$11,$A7,$88,$11,$A7,$88,$29,$A7,$88,$41,$39

; 깜박이는 플레이어의 팔레트 비트, 인덱스 = 프레임 / 2를 4로 나눈 나머지.
; [plr_blink_colors]
        .byte $00,$30,$00,$40            ; 64D9

; 6809 코드 64DD-6520, 실행되지 않음: shot_far_target (code4/input_player.asm)
        .byte $CE,$65,$21,$A6,$11,$48,$48,$33,$C6,$A6,$C4,$A7,$32,$A7,$88,$32
        .byte $A6,$42,$E6,$05,$C4,$08,$27,$0B,$34,$40,$CE,$65,$2D,$D6,$55,$AB
        .byte $C5,$35,$40,$E6,$43,$1F,$03,$A6,$11,$81,$01,$26,$16,$A6,$16,$80
        .byte $C8,$47,$97,$57,$07,$57,$AB,$32,$A7,$32,$A7,$88,$32,$1F,$30,$DB
        .byte $57,$1F,$03,$39

; 인덱스: 플레이어 상태 * 4. 열: 수명, 쓰지 않음, 표적 y, 표적 x.
; [shot_far_table]
        .byte $90,$00,$78,$70            ; 6521
        .byte $90,$00,$78,$70            ; 6525
        .byte $98,$00,$78,$70            ; 6529

; 스프레드 탄: 표적 y의 오프셋, 인덱스 = 탄의 번호, 5-1(항목 0은 쓰지 않음).
; [shot_far_spread]
        .byte $00,$18,$E8,$0C,$F4,$00    ; 652D

; 6809 코드 6533-6603, 실행되지 않음: shot_far_start (code3/input_player.asm), plr_leave_stage (code6/input_player.asm), plr_wait_leave
; (code6/input_player.asm), shot_side_init (code2/input_player.asm), shot_side_start (code5/input_player.asm)
        .byte $A6,$14,$8B,$08,$A7,$34,$A6,$16,$8B,$F0,$E6,$11,$C1,$02,$26,$02
        .byte $8B,$0C,$A7,$36,$39,$A6,$03,$8A,$01,$A7,$03,$4F,$A7,$08,$A7,$88
        .byte $20,$A7,$88,$38,$A7,$88,$50,$A7,$88,$68,$A7,$89,$00,$80,$A7,$11
        .byte $A7,$84,$A7,$01,$86,$03,$A7,$88,$37,$A6,$13,$4C,$BA,$5B,$04,$B7
        .byte $5B,$04,$B6,$5B,$04,$91,$15,$26,$07,$7F,$5B,$04,$86,$01,$97,$D9
        .byte $39,$86,$C0,$A7,$30,$A6,$13,$A7,$31,$86,$01,$A7,$88,$1D,$A6,$05
        .byte $84,$3F,$A7,$27,$CE,$66,$04,$A6,$88,$18,$84,$1F,$E6,$05,$C4,$1F
        .byte $C1,$02,$26,$02,$84,$1E,$48,$48,$33,$C6,$EC,$C4,$ED,$3E,$EC,$42
        .byte $ED,$A4,$39,$EC,$3E,$58,$49,$58,$49,$58,$49,$AB,$14,$8B,$0C,$A7
        .byte $34,$96,$D4,$27,$1B,$A6,$88,$15,$81,$06,$26,$14,$86,$FA,$E6,$1D
        .byte $2A,$0A,$86,$04,$E6,$05,$C4,$02,$27,$02,$86,$FF,$AB,$34,$A7,$34
        .byte $EC,$A4,$58,$49,$58,$49,$58,$49,$AB,$16,$E6,$11,$C1,$02,$27,$04
        .byte $C1,$03,$26,$02,$8B,$12,$E6,$05,$C4,$02,$27,$02,$8B,$FC,$A7,$36
        .byte $39

; 탄의 속도, 프레임당 3 픽셀. 인덱스 = 조준(0-31, 0 = 왼쪽, 8 = 아래, 16 = 오른쪽, 24 = 위). 열: y 속도, x 속도(8.8).
; [shot_speeds]
        .dbyt $0300,$0000                ; 6604
        .dbyt $02F0,$00A0                ; 6608
        .dbyt $02C0,$0130                ; 660C
        .dbyt $0280,$01B0                ; 6610
        .dbyt $0220,$0220                ; 6614
        .dbyt $01B0,$0280                ; 6618
        .dbyt $0130,$02C0                ; 661C
        .dbyt $00A0,$02F0                ; 6620
        .dbyt $0000,$0300                ; 6624
        .dbyt $FF60,$02F0                ; 6628
        .dbyt $FED0,$02C0                ; 662C
        .dbyt $FE50,$0280                ; 6630
        .dbyt $FDE0,$0220                ; 6634
        .dbyt $FD80,$01B0                ; 6638
        .dbyt $FD40,$0130                ; 663C
        .dbyt $FD10,$00A0                ; 6640
        .dbyt $FD00,$0000                ; 6644
        .dbyt $FD10,$FF60                ; 6648
        .dbyt $FD40,$FED0                ; 664C
        .dbyt $FD80,$FE50                ; 6650
        .dbyt $FDE0,$FDE0                ; 6654
        .dbyt $FE50,$FD80                ; 6658
        .dbyt $FED0,$FD40                ; 665C
        .dbyt $FF60,$FD10                ; 6660
        .dbyt $0000,$FD00                ; 6664
        .dbyt $00A0,$FD10                ; 6668
        .dbyt $0130,$FD40                ; 666C
        .dbyt $01B0,$FD80                ; 6670
        .dbyt $0220,$FDE0                ; 6674
        .dbyt $0280,$FE50                ; 6678
        .dbyt $02C0,$FED0                ; 667C
        .dbyt $02F0,$FF60                ; 6680

; 6809 코드 6684-66C0, 실행되지 않음: boss_update (code1/boss_jumper.asm), boss_remove (code1/boss_jumper.asm)
        .byte $8E,$1D,$50,$A6,$10,$27,$35,$BD,$6C,$E2,$8D,$37,$A6,$88,$39,$48
        .byte $CE,$66,$C1,$AD,$D6,$8D,$42,$8E,$1D,$50,$A6,$02,$81,$02,$25,$1C
        .byte $A6,$14,$81,$08,$25,$16,$5F,$E7,$11,$E7,$12,$E7,$02,$E7,$88,$1A
        .byte $E7,$88,$32,$E7,$88,$4A,$E7,$88,$62,$7E,$67,$55,$39

; 변형(+$39)별 루틴: 0과 2는 점프형, 1은 투하형.
; [boss_variant_table]
        .dbyt $670C                      ; 66C1  -> jumper_update
        .dbyt $6D64                      ; 66C3  -> dropper_update
        .dbyt $670C                      ; 66C5  -> jumper_update

; 6809 코드 66C7-6713, 실행되지 않음: boss_save_y (code1/boss_jumper.asm), boss_edge_check (code6/boss_jumper.asm), jumper_update (code1/boss_jumper.asm)
        .byte $A6,$14,$A7,$04,$A6,$0C,$A7,$88,$1C,$A6,$88,$24,$A7,$88,$34,$A6
        .byte $88,$3C,$A7,$88,$4C,$39,$C6,$04,$A6,$04,$81,$F0,$24,$12,$A6,$14
        .byte $81,$F0,$25,$0C,$6C,$02,$A6,$02,$81,$01,$27,$0B,$81,$02,$27,$0F
        .byte $30,$88,$18,$5A,$26,$E2,$39,$A6,$10,$8A,$80,$A7,$10,$20,$F1,$86
        .byte $01,$A7,$10,$20,$EB,$A6,$11,$48,$CE,$67,$14,$6E,$D6

; [jumper_state_table]
        .dbyt $671A                      ; 6714  -> boss_setup
        .dbyt $6869                      ; 6716  -> boss_walk_in
        .dbyt $6891                      ; 6718  -> jumper_fight

; 6809 코드 671A-67BA, 실행되지 않음: boss_setup (code5/boss_jumper.asm), jumper_walk_start (code5/boss_jumper.asm), boss_set_status (code5/boss_jumper.asm),
; anim4_start (code5/boss_jumper.asm), boss_set_color (code5/boss_jumper.asm), anim4_update (code5/boss_jumper.asm)
        .byte $96,$90,$A7,$88,$37,$C6,$01,$8D,$32,$86,$1C,$9B,$4C,$A7,$88,$2F
        .byte $CC,$0A,$15,$ED,$88,$54,$CC,$1C,$39,$ED,$88,$56,$CC,$E8,$70,$A7
        .byte $14,$E7,$16,$E7,$07,$BD,$68,$A2,$6C,$11,$6F,$13,$CC,$00,$C0,$ED
        .byte $1E,$CC,$00,$00,$ED,$84,$CE,$67,$BB,$20,$0B,$E7,$10,$E7,$08,$E7
        .byte $88,$20,$E7,$88,$38,$39,$33,$42,$EF,$1A,$EC,$5E,$A7,$03,$A7,$88
        .byte $1B,$A7,$88,$33,$A7,$88,$4B,$8D,$16,$EC,$C1,$A7,$18,$E7,$88,$10
        .byte $EC,$C1,$A7,$88,$28,$E7,$88,$40,$E6,$C4,$C4,$7F,$E7,$1C,$39,$E7
        .byte $19,$E7,$88,$11,$E7,$88,$29,$E7,$88,$41,$39,$6A,$1C,$26,$21,$EE
        .byte $1A,$33,$45,$A6,$5F,$2A,$02,$EE,$C4,$EF,$1A,$EC,$C4,$A7,$18,$E7
        .byte $88,$10,$EC,$42,$A7,$88,$28,$E7,$88,$40,$E6,$44,$C4,$7F,$E7,$1C
        .byte $39

; 네 부분짜리 애니메이션. 머리: 속성, 색. 항목: 부분 1-4의 코드, 프레임 수(b7 = 마지막, 그다음 항목의 포인터).
; 프레임 수가 $FF 인 항목에는 포인터가 없다: 127 프레임이 지나기 전에 동작이 끝난다.
; 걷기, 그림 4개, 반복.
; [boss_anim_walk]
        .byte $48,$02                    ; 67BB
; [boss_anim_walk_loop]
        .byte $20,$24,$28,$2C,$0C        ; 67BD
        .byte $34,$38,$3C,$58,$0C        ; 67C2
        .byte $5C,$60,$64,$68,$0C        ; 67C7
        .byte $34,$38,$3C,$58,$8C        ; 67CC
        .dbyt $67BD                      ; 67D1  -> boss_anim_walk_loop

; 땅에서 던지기.
; [boss_anim_throw]
        .byte $48,$02                    ; 67D3
        .byte $5C,$60,$64,$68,$06        ; 67D5
        .byte $6C,$70,$74,$78,$0C        ; 67DA
        .byte $7C,$80,$84,$88,$06        ; 67DF
        .byte $8C,$90,$94,$98,$FF        ; 67E4

; 공중.
; [boss_anim_air]
        .byte $48,$02                    ; 67E9
        .byte $AC,$B0,$74,$78,$FF        ; 67EB

; 점프 앞뒤의 웅크리기.
; [boss_anim_crouch]
        .byte $48,$02                    ; 67F0
        .byte $9C,$A0,$A4,$A8,$FF        ; 67F2

; 폭발: 부분 1-3이 폭발을 하나씩 보여 준다. 부분 4의 코드는 $30 이며 boss_explode_start 가 끈다. 관찰: L자 모양의 폭발 세 개(왼쪽 아래, 오른쪽 아래, 왼쪽 위).
; [boss_anim_explode]
        .byte $88,$00                    ; 67F7
        .byte $F0,$F0,$F0,$30,$08        ; 67F9
        .byte $F4,$F4,$F4,$30,$08        ; 67FE
        .byte $F8,$F8,$F8,$30,$08        ; 6803
        .byte $FC,$FC,$FC,$30,$FF        ; 6808

; 공중에서 던지기.
; [boss_anim_air_throw]
        .byte $48,$02                    ; 680D
        .byte $6C,$70,$74,$78,$08        ; 680F
        .byte $7C,$80,$84,$88,$0F        ; 6814
        .byte $8C,$90,$94,$98,$FF        ; 6819

; 한 부분짜리 애니메이션, 항목: 코드, 프레임 수(b7 = 마지막, 그다음 포인터). 머리(속성, 색)가 있으며 보병 $16 과 $17 의 anim1_explosion 이 시작한다.
; [launch_anim_explode]
        .byte $88,$B1                    ; 681E
        .byte $1C,$05                    ; 6820
        .byte $20,$05                    ; 6822
        .byte $24,$05                    ; 6824
        .byte $0C,$05                    ; 6826
        .byte $10,$04                    ; 6828
        .byte $14,$03                    ; 682A
        .byte $18,$FF                    ; 682C

; 맨 왼쪽에서 떠오르는 던진 공(도는 원반). 머리 없음, anim1_set 이 시작한다.
; [disc_anim_up]
        .byte $12,$02                    ; 682E
        .byte $13,$82                    ; 6830
        .dbyt $682E                      ; 6832  -> disc_anim_up

; 던진 직후 내려가는 공(관찰: 가시 달린 공).
; [disc_anim_down]
        .byte $B4,$02                    ; 6834
        .byte $B5,$82                    ; 6836
        .dbyt $6834                      ; 6838  -> disc_anim_down

; 땅을 따라 감(관찰: 도는 납작한 원반).
; [disc_anim_level]
        .byte $B6,$02                    ; 683A
        .byte $B7,$82                    ; 683C
        .dbyt $683A                      ; 683E  -> disc_anim_level

; 투하형(변형 1), 네 부분, 반복.
; [dropper_anim]
        .byte $48,$02                    ; 6840
; [dropper_anim_loop]
        .byte $E0,$E4,$B8,$CC,$0C        ; 6842
        .byte $E8,$EC,$B8,$CC,$8C        ; 6847
        .dbyt $6842                      ; 684C  -> dropper_anim_loop

; 6809 코드 684E-68D7, 실행되지 않음: anim1_set (code5/boss_jumper.asm), anim1_update (code5/boss_jumper.asm), boss_walk_in (code5/boss_jumper.asm),
; jumper_fight (code5/boss_jumper.asm), boss_place_parts (code5/boss_jumper.asm), obj_add_speed (code5/boss_jumper.asm)
        .byte $EF,$1A,$EC,$C4,$A7,$18,$C4,$7F,$E7,$1C,$39,$6A,$1C,$26,$FB,$EE
        .byte $1A,$33,$42,$A6,$5F,$2A,$E9,$EE,$C4,$20,$E5,$BD,$67,$95,$8D,$5D
        .byte $8D,$32,$A6,$02,$81,$01,$26,$1A,$A6,$14,$8B,$12,$81,$40,$25,$12
        .byte $CC,$00,$00,$ED,$12,$A7,$88,$4F,$CC,$C0,$40,$A7,$10,$E7,$88,$4E
        .byte $6C,$11,$39,$96,$18,$84,$FF,$26,$03,$6C,$88,$4F,$CE,$68,$DC,$A6
        .byte $12,$48,$AD,$D6,$96,$B9,$40,$AB,$14,$A7,$14,$96,$B9,$40,$AB,$88
        .byte $4E,$A7,$88,$4E,$E6,$14,$E7,$88,$24,$C0,$20,$E7,$0C,$E7,$88,$3C
        .byte $A6,$16,$A7,$0E,$80,$20,$A7,$88,$26,$A7,$88,$3E,$39,$EC,$14,$E3
        .byte $1E,$ED,$14,$EC,$16,$E3,$84,$ED,$16,$39

; 점프형의 동작. -2 폭발, -1 방금 파괴됨, 0 걷기, 1 제자리에서 위로 점프, 2 뒤로 점프(오른쪽, 선택되는 일 없음), 3 앞으로 점프(왼쪽),
; 4 원반을 던짐, 5 공 세 개를 한꺼번에 던짐. 항목 -2와 -1은 레이블 jumper_action_table 앞에 있다.
        .dbyt $6C98                      ; 68D8  -> boss_explode
        .dbyt $6C75                      ; 68DA  -> boss_explode_start
; [jumper_action_table]
        .dbyt $698D                      ; 68DC  -> jumper_walk
        .dbyt $6B02                      ; 68DE  -> jumper_jump
        .dbyt $6B02                      ; 68E0  -> jumper_jump
        .dbyt $6B02                      ; 68E2  -> jumper_jump
        .dbyt $68E8                      ; 68E4  -> jumper_throw
        .dbyt $68E8                      ; 68E6  -> jumper_throw

; 6809 코드 68E8-68EF, 실행되지 않음: jumper_throw (code5/boss_jumper.asm)
        .byte $CE,$68,$F0,$A6,$13,$48,$6E,$D6

; [jumper_throw_steps]
        .dbyt $68F6                      ; 68F0  -> jumper_throw_begin
        .dbyt $6912                      ; 68F2  -> jumper_throw_wait
        .dbyt $6923                      ; 68F4  -> jumper_throw_release

; 6809 코드 68F6-6994, 실행되지 않음: jumper_throw_begin (code5/boss_jumper.asm), jumper_throw_wait (code5/boss_jumper.asm), jumper_throw_release
; (code5/boss_jumper.asm), boss_throw (code5/boss_jumper.asm), jumper_walk (code5/boss_jumper.asm)
        .byte $86,$10,$A7,$05,$86,$02,$E6,$88,$2F,$C1,$14,$22,$02,$86,$03,$E6
        .byte $12,$C1,$05,$26,$02,$86,$03,$A7,$06,$6C,$13,$39,$6A,$05,$26,$0C
        .byte $6C,$13,$86,$20,$A7,$05,$CE,$67,$D3,$BD,$67,$60,$39,$BD,$67,$95
        .byte $6A,$05,$26,$F8,$8D,$11,$6A,$06,$26,$06,$CC,$00,$00,$ED,$12,$39
        .byte $6A,$13,$86,$01,$A7,$05,$39,$CE,$15,$40,$86,$08,$E6,$50,$26,$3F
        .byte $10,$8E,$09,$00,$E6,$12,$C1,$05,$26,$09,$A6,$06,$4A,$A7,$53,$10
        .byte $8E,$0A,$00,$10,$AF,$51,$A6,$14,$8B,$18,$A7,$54,$A6,$16,$8B,$F8
        .byte $A7,$56,$86,$C0,$A7,$50,$CC,$40,$02,$A7,$43,$E7,$59,$86,$04,$A7
        .byte $44,$34,$50,$1F,$31,$CE,$68,$34,$BD,$68,$4E,$35,$50,$43,$39,$33
        .byte $C8,$18,$4A,$26,$B7,$4F,$39,$CE,$69,$95,$A6,$13,$48,$6E,$D6

; [jumper_walk_steps]
        .dbyt $6999                      ; 6995  -> jumper_walk_begin
        .dbyt $69D2                      ; 6997  -> jumper_walk_step

; 6809 코드 6999-6A20, 실행되지 않음: jumper_walk_begin (code5/boss_jumper.asm), jumper_random_time (code5/boss_jumper.asm), jumper_walk_step
; (code5/boss_jumper.asm)
        .byte $6C,$13,$BD,$67,$46,$A6,$14,$81,$48,$25,$09,$EC,$1E,$43,$53,$C3
        .byte $00,$01,$ED,$1E,$8D,$12,$E6,$88,$2F,$C4,$F0,$26,$0A,$44,$81,$0C
        .byte $22,$05,$86,$0C,$A7,$88,$1A,$39,$A6,$88,$2C,$48,$AB,$88,$2C,$8B
        .byte $5D,$A7,$88,$2C,$44,$A7,$88,$1A,$39,$BD,$6A,$CA,$A6,$88,$4F,$81
        .byte $09,$22,$F5,$B6,$12,$01,$BA,$12,$C1,$2B,$ED,$B6,$12,$45,$BA,$13
        .byte $05,$26,$E5,$96,$15,$81,$03,$27,$10,$B6,$12,$15,$84,$FE,$97,$54
        .byte $B6,$12,$D5,$84,$FE,$9A,$54,$27,$03,$4F,$20,$0A,$A6,$88,$2F,$44
        .byte $44,$44,$84,$02,$26,$08,$34,$02,$8D,$12,$35,$02,$25,$BA,$6A,$88
        .byte $1A,$26,$B5,$CE,$6A,$21,$6E,$D6

; 시간이 다했을 때 할 일: 0 강한 상대이거나 보스가 손상됨, 2 약한 상대.
; [jumper_choose_table]
        .dbyt $6A88                      ; 6A21  -> jumper_choose_strong
        .dbyt $6A73                      ; 6A23  -> jumper_choose_weak

; 6809 코드 6A25-6B09, 실행되지 않음: jumper_dodge (code5/boss_jumper.asm), jumper_choose_weak (code5/boss_jumper.asm), jumper_set_action
; (code5/boss_jumper.asm), jumper_choose_strong (code5/boss_jumper.asm), jumper_player_near (code5/boss_jumper.asm), jumper_pace
; (code5/boss_jumper.asm), jumper_jump (code5/boss_jumper.asm)
        .byte $96,$18,$84,$03,$26,$04,$8D,$76,$25,$3B,$10,$8E,$13,$90,$C6,$03
        .byte $A6,$30,$27,$32,$A6,$34,$A0,$14,$8B,$40,$81,$81,$22,$28,$A6,$36
        .byte $A0,$16,$8B,$28,$81,$51,$22,$1E,$6C,$88,$1F,$A6,$88,$1F,$84,$03
        .byte $26,$0D,$6D,$88,$39,$26,$04,$86,$04,$20,$06,$86,$05,$20,$02,$86
        .byte $01,$5F,$ED,$12,$43,$39,$31,$A8,$18,$5A,$26,$C4,$4F,$39,$86,$04
        .byte $6D,$88,$39,$27,$0A,$6C,$88,$2B,$E4,$88,$2B,$26,$02,$86,$05,$5F
        .byte $ED,$12,$39,$8D,$19,$25,$3D,$6D,$88,$39,$27,$0E,$6C,$88,$35,$A6
        .byte $88,$35,$85,$03,$26,$04,$86,$05,$20,$E5,$86,$04,$20,$E1,$CE,$12
        .byte $10,$C6,$02,$A6,$50,$27,$16,$A6,$54,$A0,$14,$8B,$48,$81,$91,$22
        .byte $0C,$A6,$51,$81,$01,$27,$06,$86,$03,$8D,$C4,$43,$39,$CE,$12,$D0
        .byte $5A,$26,$E0,$4F,$39,$BD,$67,$95,$A6,$88,$4F,$81,$09,$22,$26,$BD
        .byte $68,$CB,$C6,$16,$A6,$1E,$2A,$08,$E6,$14,$C1,$23,$25,$0D,$C6,$EA
        .byte $EB,$88,$4E,$E0,$14,$CB,$04,$C1,$09,$22,$09,$EC,$1E,$43,$53,$C3
        .byte $00,$01,$ED,$1E,$39,$CC,$01,$20,$ED,$1E,$7E,$68,$CB,$CE,$6B,$0A
        .byte $A6,$13,$48,$6E,$D6

; [jumper_jump_steps]
        .dbyt $6B14                      ; 6B0A  -> jumper_jump_begin
        .dbyt $6B3F                      ; 6B0C  -> jumper_jump_takeoff
        .dbyt $6B4B                      ; 6B0E  -> jumper_jump_air
        .dbyt $6BF1                      ; 6B10  -> jumper_jump_end
        .dbyt $6C01                      ; 6B12  -> jumper_jump_fall

; 6809 코드 6B14-6B32, 실행되지 않음: jumper_jump_begin (code5/boss_jumper.asm)
        .byte $CE,$67,$F0,$BD,$67,$60,$A6,$12,$4A,$48,$48,$CE,$6B,$33,$33,$C6
        .byte $EC,$C4,$ED,$1E,$EC,$42,$ED,$84,$86,$06,$A7,$05,$6C,$13,$39

; 점프 속도, 인덱스 = 동작 - 1. 동작 2는 선택되는 일 없음. 열: y 속도(음수 = 오른쪽), x 속도(음수 = 위).
; [jumper_jump_speeds]
        .dbyt $0000,$FB60                ; 6B33
        .dbyt $FE80,$FAA0                ; 6B37
        .dbyt $0180,$FC00                ; 6B3B

; 6809 코드 6B3F-6C30, 실행되지 않음: jumper_jump_takeoff (code5/boss_jumper.asm), jumper_jump_air (code5/boss_jumper.asm), jumper_land
; (code5/boss_jumper.asm), jumper_air_throw (code5/boss_jumper.asm), jumper_jump_end (code5/boss_jumper.asm), jumper_jump_fall (code5/boss_jumper.asm),
; disc_update (code5/boss_jumper.asm)
        .byte $6A,$05,$26,$3D,$6C,$13,$CE,$67,$E9,$7E,$67,$60,$EC,$84,$C3,$00
        .byte $2C,$ED,$84,$BD,$68,$CB,$BD,$67,$95,$A6,$84,$2B,$24,$6D,$88,$39
        .byte $27,$0D,$A6,$12,$81,$01,$26,$07,$A6,$88,$2F,$84,$F0,$27,$13,$A6
        .byte $16,$81,$70,$25,$0C,$CE,$67,$F0,$BD,$67,$60,$86,$06,$A7,$05,$6C
        .byte $13,$39,$CE,$68,$0D,$BD,$67,$60,$86,$04,$A7,$13,$BD,$69,$3D,$CC
        .byte $0B,$00,$ED,$51,$B6,$12,$00,$81,$C0,$25,$21,$B6,$12,$04,$A0,$14
        .byte $25,$1A,$97,$54,$F6,$12,$C0,$C1,$C0,$25,$0B,$F6,$12,$C4,$E0,$14
        .byte $25,$04,$D1,$54,$25,$14,$10,$8E,$12,$10,$20,$1A,$B6,$12,$C0,$81
        .byte $C0,$25,$0D,$B6,$12,$C4,$A0,$14,$25,$06,$10,$8E,$12,$D0,$20,$06
        .byte $CC,$B0,$80,$ED,$5E,$39,$A6,$34,$8B,$0F,$A7,$5E,$C6,$78,$A6,$31
        .byte $81,$01,$26,$0B,$6C,$88,$2A,$A6,$88,$2A,$44,$27,$02,$C6,$60,$E7
        .byte $5F,$39,$6A,$05,$26,$0B,$CC,$00,$00,$ED,$12,$CE,$67,$BB,$BD,$67
        .byte $60,$39,$EC,$84,$C3,$00,$2C,$ED,$84,$BD,$68,$CB,$BD,$67,$95,$A6
        .byte $84,$2B,$EE,$A6,$16,$81,$70,$25,$E8,$86,$02,$A7,$13,$7E,$6B,$74
        .byte $CE,$6C,$31,$A6,$12,$27,$06,$BD,$68,$CB,$A6,$12,$48,$AD,$D6,$7E
        .byte $68,$59

; [disc_state_table]
        .dbyt $6C3B                      ; 6C31  -> disc_begin
        .dbyt $6C44                      ; 6C33  -> disc_flatter
        .dbyt $6C52                      ; 6C35  -> disc_level
        .dbyt $6C60                      ; 6C37  -> disc_rise
        .dbyt $6C51                      ; 6C39  -> disc_fly

; 6809 코드 6C3B-6CD5, 실행되지 않음: disc_begin (code5/boss_jumper.asm), disc_flatter (code5/boss_jumper.asm), disc_fly (code5/boss_jumper.asm), disc_level
; (code5/boss_jumper.asm), disc_rise (code5/boss_jumper.asm), disc_dir_down (code5/boss_jumper.asm), boss_explode_start (code5/boss_jumper.asm),
; boss_center_part2 (code5/boss_jumper.asm), boss_explode (code1/boss_jumper.asm), triple_begin (code6/boss_jumper.asm), triple_middle_disc
; (code6/boss_jumper.asm)
        .byte $6C,$12,$86,$02,$A7,$1D,$7E,$6C,$F9,$A6,$16,$81,$6E,$25,$07,$8D
        .byte $1F,$BD,$6C,$F9,$6C,$12,$39,$A6,$16,$81,$76,$25,$F9,$CE,$68,$3A
        .byte $BD,$68,$4E,$20,$EA,$A6,$14,$81,$C0,$25,$EB,$CE,$68,$2E,$20,$F0
        .byte $A6,$1D,$4A,$2A,$02,$86,$0F,$A7,$1D,$39,$CE,$67,$F7,$BD,$67,$60
        .byte $8D,$0E,$CC,$20,$00,$A7,$05,$E7,$88,$38,$E7,$88,$50,$6A,$12,$39
        .byte $A6,$14,$80,$10,$A7,$0C,$E6,$16,$C0,$10,$E7,$0E,$39,$BD,$68,$A2
        .byte $8D,$EE,$BD,$67,$95,$6A,$05,$10,$27,$FA,$04,$39,$CE,$6C,$D6,$A6
        .byte $13,$8D,$14,$25,$11,$48,$48,$33,$C6,$EC,$C4,$ED,$1E,$EC,$42,$ED
        .byte $84,$CC,$01,$02,$ED,$11,$39,$81,$01,$26,$0E,$F6,$1D,$7F,$C1,$0F
        .byte $22,$07,$CE,$09,$00,$EF,$11,$53,$39,$5F,$39

; 공 세 개의 속도, 인덱스 = 번호(0-2). 열: y 속도(양수 = 왼쪽), x 속도(음수 = 위).
; [triple_speeds]
        .dbyt $0220,$FC00                ; 6CD6
        .dbyt $0180,$FD00                ; 6CDA
        .dbyt $0100,$FE20                ; 6CDE

; 6809 코드 6CE2-6D23, 실행되지 않음: boss_flash (code5/boss_jumper.asm), obj_speed_dir16 (code5/boss_jumper.asm)
        .byte $A6,$88,$2F,$27,$0B,$81,$05,$22,$07,$E6,$19,$CB,$20,$7E,$67,$89
        .byte $E6,$19,$C4,$0F,$7E,$67,$89,$A6,$1D,$84,$0F,$CE,$6D,$24,$48,$48
        .byte $33,$C6,$EC,$C4,$ED,$1E,$EC,$42,$ED,$84,$B6,$1D,$7F,$81,$0F,$22
        .byte $10,$EC,$1E,$47,$56,$E3,$1E,$ED,$1E,$EC,$84,$47,$56,$E3,$84,$ED
        .byte $84,$39

; 속도 벡터, 인덱스 = 방향(0-15, 0 = 왼쪽, 4 = 아래, 8 = 오른쪽, 12 = 위). 열: y 속도, x 속도(8.8).
; [speeds_dir16]
        .dbyt $027D,$0000                ; 6D24
        .dbyt $0250,$00F5                ; 6D28
        .dbyt $01C4,$01C4                ; 6D2C
        .dbyt $00F5,$0250                ; 6D30
        .dbyt $0000,$027D                ; 6D34
        .dbyt $FF0B,$0250                ; 6D38
        .dbyt $FE3C,$01C4                ; 6D3C
        .dbyt $FDB0,$00F5                ; 6D40
        .dbyt $FD83,$0000                ; 6D44
        .dbyt $FDB0,$FF0B                ; 6D48
        .dbyt $FE3C,$FE3C                ; 6D4C
        .dbyt $FF0B,$FDB0                ; 6D50
        .dbyt $0000,$FD83                ; 6D54
        .dbyt $00F5,$FDB0                ; 6D58
        .dbyt $01C4,$FE3C                ; 6D5C
        .dbyt $0250,$FF0B                ; 6D60

; 6809 코드 6D64-6D7B, 실행되지 않음: dropper_update (code5/boss_dropper.asm)
        .byte $A6,$11,$48,$CE,$6D,$7C,$AD,$D6,$EC,$18,$81,$C0,$27,$05,$C4,$0F
        .byte $7E,$67,$89,$CA,$20,$7E,$67,$89

; [dropper_state_table]
        .dbyt $6D82                      ; 6D7C  -> dropper_setup
        .dbyt $6DA2                      ; 6D7E  -> dropper_move_in
        .dbyt $6DC0                      ; 6D80  -> dropper_fight

; 6809 코드 6D82-6DD5, 실행되지 않음: dropper_setup (code5/boss_dropper.asm), dropper_move_in (code5/boss_dropper.asm), dropper_fight (code5/boss_dropper.asm)
        .byte $BD,$67,$1A,$CC,$14,$29,$ED,$88,$54,$CC,$16,$2D,$ED,$88,$56,$86
        .byte $0E,$9B,$4C,$A7,$88,$2F,$86,$20,$A7,$16,$CE,$68,$40,$7E,$67,$60
        .byte $BD,$68,$69,$A6,$11,$81,$02,$26,$14,$6F,$88,$2A,$6F,$88,$2B,$86
        .byte $01,$A7,$88,$1F,$CC,$10,$30,$A7,$88,$35,$E7,$88,$2D,$39,$8D,$1A
        .byte $96,$18,$84,$FF,$26,$03,$6C,$88,$4F,$CE,$6D,$DA,$A6,$12,$48,$AD
        .byte $D6,$7E,$68,$A2

; 투하형의 동작. 항목 -2(폭발)와 -1(방금 파괴됨)은 레이블 dropper_action_table 앞에 있다.
        .dbyt $6C98                      ; 6DD6  -> boss_explode
        .dbyt $6C75                      ; 6DD8  -> boss_explode_start
; [dropper_action_table]
        .dbyt $6DFE                      ; 6DDA  -> dropper_action

; 6809 코드 6DDC-6DF3, 실행되지 않음: dropper_flutter (code5/boss_dropper.asm)
        .byte $A6,$12,$2B,$0E,$96,$18,$84,$04,$27,$09,$CC,$E0,$E4,$A7,$18,$E7
        .byte $88,$10,$39,$CC,$E8,$EC,$20,$F5

; 발사대 B의 그림, 닫힘에서 열림까지(부분 3).
; [launch_b_codes]
        .byte $B8,$BC,$C0,$C4,$C8        ; 6DF4

; 발사대 A의 그림, 닫힘에서 열림까지(부분 4).
; [launch_a_codes]
        .byte $CC,$D0,$D4,$D8,$DC        ; 6DF9

; 6809 코드 6DFE-6E3F, 실행되지 않음: dropper_action (code5/boss_dropper.asm), dropper_drop (code5/boss_dropper.asm), launch_a_update (code5/boss_dropper.asm)
        .byte $8D,$14,$8D,$35,$BD,$6F,$0F,$A6,$88,$4F,$81,$04,$25,$2A,$CC,$00
        .byte $30,$ED,$1E,$7E,$68,$CB,$6A,$88,$1F,$26,$1D,$BD,$69,$3D,$24,$13
        .byte $B6,$1D,$44,$80,$10,$A7,$54,$B6,$1D,$46,$8B,$20,$A7,$56,$CC,$01
        .byte $04,$ED,$51,$86,$10,$A7,$88,$1F,$39,$CE,$6E,$40,$A6,$88,$2A,$48
        .byte $6E,$D6

; [launch_a_steps]
        .dbyt $6E46                      ; 6E40  -> launch_a_wait
        .dbyt $6E57                      ; 6E42  -> launch_a_open
        .dbyt $6E7F                      ; 6E44  -> launch_a_close

; 6809 코드 6E46-6EA0, 실행되지 않음: launch_a_wait (code5/boss_dropper.asm), launch_a_open (code5/boss_dropper.asm), launch_a_close (code5/boss_dropper.asm)
        .byte $6A,$88,$35,$26,$0B,$6F,$88,$19,$6C,$88,$2A,$86,$03,$A7,$88,$35
        .byte $39,$6A,$88,$35,$26,$FA,$CE,$6D,$F9,$6C,$88,$19,$A6,$88,$19,$E6
        .byte $C6,$E7,$88,$40,$81,$04,$26,$E3,$8D,$4D,$24,$04,$86,$16,$A7,$51
        .byte $86,$08,$A7,$88,$35,$6C,$88,$2A,$39,$6A,$88,$35,$26,$1C,$CE,$6D
        .byte $F9,$6A,$88,$19,$A6,$88,$19,$E6,$C6,$E7,$88,$40,$4D,$26,$BC,$CE
        .byte $6E,$A1,$8D,$0B,$E7,$88,$35,$6F,$88,$2A,$39

; 발사대 A의 멈춤 시간(프레임), 인덱스 = $104C / 2(난이도 스위치, 0-3).
; [launch_a_pauses]
        .byte $1C,$16,$10,$0C            ; 6EA1

; 6809 코드 6EA5-6F17, 실행되지 않음: launch_pause (code5/boss_dropper.asm), launch_new_enemy (code5/boss_dropper.asm), launch_choose_target
; (code5/boss_dropper.asm), launch_b_update (code5/boss_dropper.asm)
        .byte $D6,$4C,$54,$E6,$C5,$B6,$12,$15,$84,$FE,$97,$54,$B6,$12,$D5,$84
        .byte $FE,$9A,$54,$27,$02,$C0,$04,$39,$CE,$16,$60,$86,$0A,$E6,$50,$26
        .byte $20,$CC,$01,$00,$A7,$50,$E7,$52,$A6,$14,$80,$24,$A7,$54,$A6,$16
        .byte $80,$1E,$A7,$56,$86,$01,$A7,$C8,$2E,$34,$40,$8D,$0C,$35,$40,$43
        .byte $39,$33,$C8,$48,$4A,$26,$D6,$4F,$39,$96,$15,$81,$01,$27,$0F,$81
        .byte $02,$27,$11,$B6,$33,$69,$88,$01,$B7,$33,$69,$4D,$26,$06,$CC,$12
        .byte $10,$ED,$49,$39,$CC,$12,$D0,$ED,$49,$39,$CE,$6F,$18,$A6,$88,$2B
        .byte $48,$6E,$D6

; [launch_b_steps]
        .dbyt $6F1E                      ; 6F18  -> launch_b_wait
        .dbyt $6F2F                      ; 6F1A  -> launch_b_open
        .dbyt $6F58                      ; 6F1C  -> launch_b_close

; 6809 코드 6F1E-6F7A, 실행되지 않음: launch_b_wait (code5/boss_dropper.asm), launch_b_open (code5/boss_dropper.asm), launch_b_close (code5/boss_dropper.asm)
        .byte $6A,$88,$2D,$26,$0B,$6F,$88,$18,$6C,$88,$2B,$86,$03,$A7,$88,$2D
        .byte $39,$6A,$88,$2D,$26,$23,$CE,$6D,$F4,$6C,$88,$18,$A6,$88,$18,$E6
        .byte $C6,$E7,$88,$28,$81,$04,$26,$E3,$BD,$6E,$BD,$24,$04,$86,$17,$A7
        .byte $51,$86,$08,$A7,$88,$2D,$6C,$88,$2B,$39,$6A,$88,$2D,$26,$FA,$CE
        .byte $6D,$F4,$6A,$88,$18,$A6,$88,$18,$E6,$C6,$E7,$88,$28,$4D,$26,$BB
        .byte $CE,$6F,$7B,$BD,$6E,$A5,$E7,$88,$2D,$6F,$88,$2B,$39

; 발사대 B의 멈춤 시간(프레임), 인덱스 = $104C / 2.
; [launch_b_pauses]
        .byte $24,$20,$1C,$16            ; 6F7B

; 6809 코드 6F7F-6F91, 실행되지 않음: unused_make_type1, lander_update (code1/boss_dropper.asm)
        .byte $CC,$00,$00,$ED,$84,$CC,$01,$02,$ED,$11,$39,$A6,$12,$48,$CE,$6F
        .byte $96,$6E,$D6

; 유형 $16 의 상태들; -2와 -1(폭발)은 라벨 lander_state_table 앞에 있다.
        .dbyt $70BE                      ; 6F92  -> launch_explode
        .dbyt $70B1                      ; 6F94  -> launch_explode_start
; [lander_state_table]
        .dbyt $6F9E                      ; 6F96  -> lander_begin
        .dbyt $6FB5                      ; 6F98  -> lander_fall
        .dbyt $7000                      ; 6F9A  -> lander_settle
        .dbyt $7010                      ; 6F9C  -> lander_run

; 6809 코드 6F9E-6FF5, 실행되지 않음: lander_begin (code5/boss_dropper.asm), lander_fall (code5/boss_dropper.asm), lander_land (code5/boss_dropper.asm)
        .byte $CE,$70,$D8,$BD,$70,$F2,$86,$C0,$A7,$10,$CC,$FF,$80,$ED,$84,$CC
        .byte $00,$00,$ED,$1E,$6C,$12,$39,$BD,$68,$59,$EC,$84,$C3,$00,$28,$ED
        .byte $84,$BD,$68,$CB,$A6,$16,$81,$70,$25,$2D,$CE,$6F,$F6,$B6,$12,$15
        .byte $84,$FE,$97,$54,$B6,$12,$D5,$84,$FE,$9A,$54,$27,$04,$86,$08,$20
        .byte $02,$96,$4C,$EC,$C6,$ED,$1E,$86,$80,$A7,$1D,$CE,$70,$E8,$BD,$70
        .byte $F2,$86,$08,$A7,$05,$6C,$12,$39

; 바닥에서의 y 속도, 바이트 인덱스 = $104C (0, 2, 4, 6), 플레이어에게 더 좋은 무기가 있으면 8.
; [lander_speeds]
        .dbyt $0100,$0140,$0180,$01C0,$0200 ; 6FF6

; 6809 코드 7000-701D, 실행되지 않음: lander_settle (code5/boss_dropper.asm), lander_run (code5/boss_dropper.asm), diver_update (code1/boss_dropper.asm)
        .byte $6A,$05,$26,$F1,$86,$C0,$A7,$05,$CC,$00,$00,$ED,$84,$6C,$12,$39
        .byte $BD,$68,$59,$7E,$68,$CB,$A6,$12,$48,$CE,$70,$22,$6E,$D6

; 유형 $17 의 상태들; -2와 -1(폭발)은 라벨 diver_state_table 앞에 있다. 상태 5(똑바로 계속)는 이 뱅크에서 설정되는 일이 없다.
        .dbyt $70BE                      ; 701E  -> launch_explode
        .dbyt $70B1                      ; 7020  -> launch_explode_start
; [diver_state_table]
        .dbyt $702E                      ; 7022  -> diver_begin
        .dbyt $7048                      ; 7024  -> diver_fly
        .dbyt $707A                      ; 7026  -> diver_dive
        .dbyt $7000                      ; 7028  -> lander_settle
        .dbyt $709A                      ; 702A  -> diver_roll
        .dbyt $68CB                      ; 702C  -> obj_add_speed

; 6809 코드 702E-70C7, 실행되지 않음: diver_begin (code5/boss_dropper.asm), diver_fly (code5/boss_dropper.asm), diver_turn (code5/boss_dropper.asm),
; diver_dir_next (code5/boss_dropper.asm), obj_half_speed (code5/boss_dropper.asm), diver_dive (code5/boss_dropper.asm), diver_roll
; (code5/boss_dropper.asm), launch_explode_start (code5/boss_dropper.asm), launch_explode (code5/boss_dropper.asm)
        .byte $6C,$12,$CC,$80,$C0,$A7,$1D,$E7,$10,$A6,$14,$8B,$28,$A7,$14,$CE
        .byte $70,$C8,$BD,$70,$F2,$BD,$6C,$F9,$20,$25,$BD,$68,$59,$BD,$68,$CB
        .byte $A6,$14,$81,$A0,$25,$0D,$6C,$12,$8D,$0A,$BD,$6C,$F9,$8D,$10,$86
        .byte $08,$A7,$05,$39,$6C,$1D,$A6,$1D,$81,$85,$25,$02,$6A,$1D,$39,$EC
        .byte $1E,$47,$56,$ED,$1E,$EC,$84,$47,$56,$ED,$84,$39,$BD,$68,$59,$BD
        .byte $68,$CB,$BD,$71,$0D,$A6,$16,$81,$71,$22,$07,$6A,$05,$26,$02,$8D
        .byte $C7,$39,$CC,$FF,$00,$ED,$1E,$6F,$1D,$7E,$6F,$E9,$BD,$70,$10,$96
        .byte $18,$84,$01,$26,$0D,$6A,$05,$26,$09,$86,$B8,$A7,$18,$CC,$FF,$80
        .byte $ED,$84,$39,$CE,$68,$1E,$BD,$70,$F2,$86,$20,$A7,$05,$6A,$12,$39
        .byte $BD,$68,$59,$6A,$05,$26,$02,$6F,$10,$39

; 머리(속성, 색)가 있는 한 부분짜리 애니메이션; 항목: 코드, 프레임 수(b7 = 마지막, 뒤에 포인터). 비행 중인 유형 $17, 마지막 그림이 남는다.
; [diver_anim_fly]
        .byte $C8,$B3                    ; 70C8
        .byte $7C,$18                    ; 70CA
        .byte $B0,$18                    ; 70CC
        .byte $B4,$18                    ; 70CE
        .byte $B8,$18                    ; 70D0
        .byte $BC,$18                    ; 70D2
; [diver_anim_fly_end]
        .byte $C0,$FF                    ; 70D4
        .dbyt $70D4                      ; 70D6  -> diver_anim_fly_end

; 떨어지는 유형 $16, 마지막 그림이 남는다.
; [lander_anim_fall]
        .byte $C8,$B3                    ; 70D8
        .byte $7C,$16                    ; 70DA
        .byte $B0,$16                    ; 70DC
        .byte $B4,$16                    ; 70DE
        .byte $B8,$16                    ; 70E0
        .byte $BC,$16                    ; 70E2
; [lander_anim_fall_end]
        .byte $C0,$FF                    ; 70E4
        .dbyt $70E4                      ; 70E6  -> lander_anim_fall_end

; 바닥에 있는 두 유형, 반복한다.
; [lander_anim_ground]
        .byte $C8,$B3                    ; 70E8
; [lander_anim_ground_loop]
        .byte $C4,$06                    ; 70EA
        .byte $C8,$06                    ; 70EC
        .byte $CC,$86                    ; 70EE
        .dbyt $70EA                      ; 70F0  -> lander_anim_ground_loop

; 6809 코드 70F2-718A, 실행되지 않음: anim1_start (code5/boss_dropper.asm), diver_tile_at_player (code5/boss_dropper.asm), title_draw_tiles,
; title_draw_chip1, title_draw_block
        .byte $33,$42,$EF,$1A,$86,$0B,$A7,$04,$A6,$5E,$A7,$03,$A6,$41,$84,$7F
        .byte $A7,$1C,$A6,$C4,$E6,$5F,$C4,$0F,$ED,$18,$39,$A6,$16,$EE,$09,$A0
        .byte $56,$8B,$10,$81,$21,$22,$24,$A6,$14,$8B,$10,$E6,$16,$CB,$20,$CE
        .byte $48,$00,$DD,$A4,$4F,$D6,$BC,$DB,$A4,$C4,$F8,$58,$49,$58,$49,$84
        .byte $03,$33,$CB,$D6,$A5,$54,$54,$54,$A6,$C5,$39,$4F,$39,$8D,$12,$86
        .byte $58,$CE,$71,$8B,$97,$58,$8E,$47,$A0,$86,$0D,$C6,$1C,$DD,$56,$20
        .byte $10,$8E,$26,$ED,$CE,$75,$CF,$86,$0C,$C6,$14,$DD,$56,$86,$B8,$97
        .byte $58,$D6,$56,$D7,$54,$D6,$57,$D7,$55,$D6,$58,$A6,$C0,$A7,$84,$E7
        .byte $89,$FC,$00,$30,$88,$E0,$0A,$55,$26,$F1,$96,$57,$C6,$20,$3D,$C3
        .byte $00,$01,$30,$8B,$0A,$54,$26,$DD,$39

; 둘째 칩의 타이틀 그림: 타일 코드, 28 개씩 13 행.
; [title_tiles_chip2]
        .byte $00,$00,$00,$00,$A0,$A1,$A2,$A3,$A4,$A5,$A6,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 718B
        .byte $00,$00,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 71A7
        .byte $00,$00,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 71C3
        .byte $00,$00,$20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 71DF
        .byte $00,$00,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$0C,$0D,$0E,$0F,$4C,$4D,$4E,$4F,$8C,$8D,$8E,$8F,$00,$00 ; 71FB
        .byte $00,$00,$40,$41,$42,$43,$44,$45,$46,$47,$48,$49,$4A,$4B,$1C,$1D,$1E,$1F,$5C,$5D,$5E,$5F,$9C,$9D,$9E,$9F,$00,$00 ; 7217
        .byte $00,$00,$50,$51,$52,$53,$54,$55,$56,$57,$58,$59,$5A,$5B,$2C,$2D,$2E,$2F,$6C,$6D,$6E,$6F,$AC,$AD,$AE,$AF,$00,$00 ; 7233
        .byte $00,$00,$60,$61,$62,$63,$64,$65,$66,$67,$68,$69,$6A,$6B,$3C,$3D,$3E,$3F,$7C,$7D,$7E,$7F,$BC,$BD,$BE,$BF,$00,$00 ; 724F
        .byte $00,$00,$70,$71,$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 726B
        .byte $00,$00,$00,$00,$B0,$B1,$B2,$B3,$B4,$B5,$B6,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$2A,$2B,$00,$00 ; 7287
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 72A3
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 72BF
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 72DB

; contra에서는 쓰이지 않음: GRYZOR 타이틀, 타일 코드 28 개씩 13 행, 같은 형식, 색 바이트 $D0. 유럽판 세트가 그린다; contrae는 $1004 의 값으로 고를 수 있지만 그 값은 늘 0이다(docs/set-differences.md).
; [title_tiles_gryzor]
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 72F7
        .byte $00,$00,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F,$80,$81,$82,$83,$84,$85,$86,$87,$88,$00 ; 7313
        .byte $00,$00,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F,$90,$91,$92,$93,$94,$95,$96,$97,$98,$00 ; 732F
        .byte $00,$00,$20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$A8,$00 ; 734B
        .byte $00,$00,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E,$3F,$B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$00 ; 7367
        .byte $00,$00,$40,$41,$42,$43,$44,$45,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F,$C0,$C1,$C2,$C3,$C4,$C5,$C6,$C7,$C8,$00 ; 7383
        .byte $00,$00,$50,$51,$52,$53,$54,$55,$56,$57,$58,$59,$5A,$5B,$5C,$5D,$5E,$5F,$D0,$D1,$D2,$D3,$D4,$D5,$D6,$D7,$D8,$00 ; 739F
        .byte $00,$00,$60,$61,$62,$63,$64,$65,$66,$67,$68,$69,$6A,$6B,$6C,$6D,$6E,$6F,$E0,$E1,$E2,$E3,$E4,$E5,$E6,$E7,$E8,$00 ; 73BB
        .byte $00,$00,$70,$71,$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$7C,$7D,$7E,$7F,$F0,$F1,$F2,$F3,$F4,$F5,$F6,$F7,$F8,$00 ; 73D7
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 73F3
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 740F
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 742B
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 7447

; contra에서는 쓰이지 않음; 타일 코드 28 개씩 13 행인 셋째 블록, 타일 9 = 배경. 일본어 글자로 된 타이틀, 색 바이트 $D8: 일본판 세트(contraj, contraj1)가 그린다(docs/set-differences.md).
; [title_tiles_japan]
        .byte $09,$09,$09,$09,$09,$09,$09,$84,$85,$09,$09,$09,$09,$09,$09,$86,$87,$09,$94,$95,$09,$09,$09,$09,$96,$97,$09,$09 ; 7463
        .byte $09,$09,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F,$88,$89,$8A,$8B,$8C,$8D,$8E,$8F,$83,$09 ; 747F
        .byte $09,$09,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F,$98,$99,$9A,$9B,$9C,$9D,$9E,$9F,$93,$09 ; 749B
        .byte $09,$09,$20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$A8,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$A3,$09 ; 74B7
        .byte $09,$82,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E,$3F,$B8,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$B3,$09 ; 74D3
        .byte $09,$09,$40,$41,$42,$43,$44,$45,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F,$C8,$C9,$CA,$CB,$CC,$CD,$CE,$CF,$C3,$09 ; 74EF
        .byte $09,$92,$50,$51,$52,$53,$54,$55,$56,$57,$58,$59,$5A,$5B,$5C,$5D,$5E,$5F,$D8,$D9,$DA,$DB,$DC,$DD,$DE,$DF,$09,$09 ; 750B
        .byte $09,$A2,$60,$61,$62,$63,$64,$65,$66,$67,$68,$69,$6A,$6B,$6C,$6D,$6E,$6F,$E8,$E9,$EA,$EB,$EC,$ED,$EE,$EF,$D3,$09 ; 7527
        .byte $09,$09,$70,$71,$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$7C,$7D,$7E,$7F,$F8,$F9,$FA,$FB,$FC,$FD,$FE,$FF,$E3,$E4 ; 7543
        .byte $09,$09,$09,$09,$A4,$A5,$09,$A6,$A7,$B4,$B5,$09,$09,$09,$B6,$B7,$C4,$09,$C5,$C6,$C7,$D4,$D5,$D6,$D7,$E5,$F3,$F4 ; 755F
        .byte $09,$09,$09,$09,$09,$09,$09,$09,$09,$80,$81,$09,$A0,$A1,$09,$C0,$C1,$09,$E0,$E1,$09,$09,$09,$09,$09,$09,$09,$09 ; 757B
        .byte $09,$09,$09,$09,$09,$09,$09,$09,$09,$90,$91,$09,$B0,$B1,$09,$D0,$D1,$09,$F0,$F1,$09,$09,$09,$09,$09,$09,$09,$09 ; 7597
        .byte $09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09,$09 ; 75B3

; 첫째 칩의 타이틀 그림: 타일 코드, 20 개씩 12 행.
; [title_tiles_chip1]
        .byte $00,$00,$00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0A,$0B,$0C,$0D,$0E,$0F,$00,$00 ; 75CF
        .byte $00,$00,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1A,$1B,$1C,$1D,$1E,$1F,$00,$00 ; 75E3
        .byte $00,$00,$20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E,$2F,$00,$00 ; 75F7
        .byte $00,$00,$30,$31,$32,$33,$34,$35,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$3E,$3F,$00,$00 ; 760B
        .byte $00,$00,$40,$41,$42,$43,$44,$45,$46,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F,$00,$00 ; 761F
        .byte $00,$00,$50,$51,$52,$53,$54,$55,$56,$57,$58,$59,$5A,$5B,$5C,$5D,$5E,$5F,$C1,$C0 ; 7633
        .byte $C0,$C1,$60,$61,$62,$63,$64,$65,$66,$67,$68,$69,$6A,$6B,$6C,$6D,$6E,$6F,$00,$00 ; 7647
        .byte $00,$00,$70,$71,$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$7C,$7D,$7E,$7F,$00,$00 ; 765B
        .byte $00,$00,$80,$81,$82,$83,$84,$85,$86,$87,$88,$89,$8A,$8B,$8C,$8D,$8E,$8F,$00,$00 ; 766F
        .byte $00,$00,$90,$91,$92,$93,$94,$95,$96,$97,$98,$99,$9A,$9B,$9C,$9D,$9E,$9F,$00,$00 ; 7683
        .byte $00,$00,$A0,$A1,$A2,$A3,$A4,$A5,$A6,$A7,$A8,$A9,$AA,$AB,$AC,$AD,$AE,$AF,$00,$00 ; 7697
        .byte $00,$00,$B0,$B1,$B2,$B3,$B4,$B5,$B6,$B7,$B8,$B9,$BA,$BB,$BC,$BD,$BE,$BF,$00,$00 ; 76AB

; 데모 게임의 녹화된 입력: 입력(b0 왼쪽, b1 오른쪽, b2 위, b3 아래, b4 버튼 1, b5 버튼 2)과 프레임 수의 쌍.
; $8311 이 demo_p1_script 에 넣고 $87D3 이 읽는다. 프레임 수가 0인 쌍에서 녹화가 끝난다: 그때 플레이어 1을 맞은 것으로 표시한다($87E1).
; 플레이어 1: 249 쌍, 2226 프레임.
; [demo_input_p1]
        .byte $00,$18,$02,$0A,$12,$03,$02,$07,$12,$02,$02,$05,$12,$03,$02,$35 ; 76BF
        .byte $0A,$1E,$1A,$03,$0A,$05,$1A,$03,$0A,$05,$1A,$03,$0A,$06,$1A,$02 ; 76CF
        .byte $0A,$04,$00,$01,$10,$02,$00,$05,$10,$03,$00,$14,$02,$08,$12,$02 ; 76DF
        .byte $18,$01,$08,$43,$0A,$02,$02,$4B,$12,$03,$02,$07,$12,$03,$02,$05 ; 76EF
        .byte $0A,$08,$08,$06,$18,$15,$08,$06,$18,$06,$08,$06,$18,$04,$08,$07 ; 76FF
        .byte $18,$05,$08,$05,$18,$02,$19,$04,$09,$28,$08,$04,$0A,$05,$1A,$03 ; 770F
        .byte $0A,$01,$08,$01,$00,$03,$10,$04,$00,$1E,$02,$21,$00,$14,$01,$0D ; 771F
        .byte $09,$02,$08,$09,$28,$10,$08,$16,$0A,$2B,$02,$03,$00,$01,$04,$03 ; 772F
        .byte $06,$05,$16,$14,$06,$11,$16,$13,$06,$1A,$16,$15,$06,$0A,$16,$09 ; 773F
        .byte $14,$02,$04,$09,$06,$05,$16,$1A,$06,$27,$16,$10,$02,$04,$00,$06 ; 774F
        .byte $10,$09,$00,$05,$02,$07,$06,$0E,$16,$0B,$14,$05,$04,$07,$14,$14 ; 775F
        .byte $04,$05,$06,$0D,$16,$11,$06,$16,$16,$0A,$36,$02,$26,$17,$06,$10 ; 776F
        .byte $16,$05,$14,$09,$04,$0E,$06,$11,$26,$01,$06,$01,$26,$0E,$22,$06 ; 777F
        .byte $02,$1D,$12,$0B,$02,$19,$0A,$03,$08,$12,$18,$18,$08,$06,$0A,$02 ; 778F
        .byte $02,$07,$06,$12,$26,$07,$22,$10,$2A,$01,$0A,$04,$1A,$08,$0A,$26 ; 779F
        .byte $08,$14,$28,$0C,$08,$10,$18,$06,$10,$09,$00,$09,$08,$0E,$28,$10 ; 77AF
        .byte $08,$13,$0A,$05,$02,$0B,$12,$02,$16,$02,$06,$06,$16,$03,$06,$03 ; 77BF
        .byte $02,$05,$00,$0A,$10,$04,$00,$05,$10,$03,$00,$0D,$02,$1B,$12,$04 ; 77CF
        .byte $02,$05,$16,$04,$06,$05,$16,$03,$06,$02,$02,$04,$12,$03,$02,$05 ; 77DF
        .byte $12,$03,$02,$05,$12,$03,$02,$06,$12,$02,$16,$01,$06,$05,$16,$03 ; 77EF
        .byte $06,$06,$16,$03,$06,$06,$16,$03,$06,$06,$16,$03,$06,$06,$16,$02 ; 77FF
        .byte $06,$06,$16,$03,$06,$05,$16,$04,$06,$05,$16,$04,$06,$05,$16,$04 ; 780F
        .byte $06,$05,$16,$03,$06,$02,$04,$04,$14,$03,$04,$05,$14,$03,$04,$06 ; 781F
        .byte $14,$02,$16,$01,$06,$05,$02,$01,$12,$03,$02,$06,$10,$03,$00,$05 ; 782F
        .byte $10,$04,$00,$04,$10,$04,$00,$05,$10,$03,$00,$06,$10,$03,$00,$05 ; 783F
        .byte $10,$03,$00,$08,$10,$03,$18,$02,$08,$06,$18,$03,$08,$06,$18,$03 ; 784F
        .byte $08,$06,$18,$03,$08,$05,$18,$03,$08,$07,$18,$02,$08,$0F,$02,$01 ; 785F
        .byte $12,$02,$02,$02,$06,$05,$16,$03,$06,$05,$16,$04,$06,$05,$16,$03 ; 786F
        .byte $06,$06,$16,$03,$06,$05,$16,$04,$06,$05,$16,$03,$06,$02,$04,$05 ; 787F
        .byte $14,$01,$04,$18,$06,$05,$26,$12,$24,$07,$26,$06,$06,$17,$04,$01 ; 788F
        .byte $24,$04,$25,$09,$05,$01,$04,$07,$00,$01,$02,$0A,$00,$30,$02,$08 ; 789F
        .byte $00,$3A                    ; 78AF

; 끝 표시와 채움.
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 78B1

; 이 첫 쌍은 건너뛴다: $8316 은 한 쌍 뒤에서 시작한다. 워드로 보면 $012E 이고, 플레이어 2가 들어오기 전의 지연(302 프레임)으로 $8567 이 넣는 수와 같다.
; [demo_input_p2_skipped]
        .byte $01,$2E                    ; 78BB

; 플레이어 2, $8316 이 넣고 $87F6 이 읽는다(끝 표시 검사가 없다). 플레이어 2는 $5B0E 의 카운트다운이 끝나면 들어온다($8795).
; [demo_input_p2]
        .byte $00,$38,$10,$05,$00,$07,$10,$03,$00,$05,$10,$03,$00,$04,$06,$12 ; 78BD
        .byte $16,$05,$06,$20,$02,$06,$00,$0F,$02,$18,$00,$13,$02,$1A,$00,$61 ; 78CD
        .byte $02,$2C,$12,$02,$10,$05,$00,$04,$10,$04,$00,$04,$10,$08,$00,$04 ; 78DD
        .byte $10,$04,$00,$04,$10,$04,$00,$06,$02,$0A,$12,$03,$02,$09,$00,$0A ; 78ED
        .byte $10,$05,$00,$0B,$10,$06,$00,$02,$02,$05,$12,$06,$02,$0B,$22,$03 ; 78FD
        .byte $32,$05,$22,$02,$02,$04,$12,$06,$02,$03,$12,$05,$02,$05,$12,$04 ; 790D
        .byte $02,$21,$22,$07,$02,$05,$12,$06,$02,$0B,$12,$05,$02,$09,$12,$05 ; 791D
        .byte $02,$09,$12,$05,$02,$07,$12,$04,$02,$07,$12,$04,$02,$07,$12,$04 ; 792D
        .byte $02,$05,$12,$04,$02,$01,$0A,$04,$1A,$04,$0A,$04,$1A,$04,$0A,$04 ; 793D
        .byte $1A,$04,$0A,$04,$1A,$04,$0A,$04,$1A,$04,$0A,$04,$1A,$04,$0A,$03 ; 794D
        .byte $08,$04,$18,$03,$08,$05,$00,$04,$10,$03,$00,$22,$10,$06,$00,$07 ; 795D
        .byte $04,$04,$14,$05,$04,$07,$14,$04,$04,$03,$00,$04,$10,$01,$12,$03 ; 796D
        .byte $02,$07,$12,$04,$02,$02,$00,$03,$10,$04,$00,$04,$10,$05,$00,$04 ; 797D
        .byte $10,$05,$00,$0D,$02,$01,$06,$14,$26,$07,$06,$28,$16,$03,$12,$02 ; 798D
        .byte $02,$07,$00,$0B,$10,$06,$00,$07,$08,$01,$0A,$01,$1A,$05,$0A,$06 ; 799D
        .byte $1A,$04,$0A,$05,$1A,$04,$0A,$12,$1A,$03,$18,$02,$08,$04,$00,$0B ; 79AD
        .byte $10,$06,$00,$07,$02,$0B,$12,$04,$02,$02,$00,$0C,$02,$01,$0A,$0C ; 79BD
        .byte $2A,$09,$0A,$0A,$08,$0B,$0A,$32,$2A,$0B,$0A,$01,$08,$47,$28,$08 ; 79CD
        .byte $08,$0C,$02,$03,$12,$06,$02,$08,$12,$03,$02,$06,$12,$04,$02,$0D ; 79DD
        .byte $12,$03,$02,$08,$12,$04,$02,$06,$12,$04,$02,$05,$12,$04,$02,$05 ; 79ED
        .byte $12,$03,$02,$05,$12,$03,$02,$06,$12,$03,$02,$07,$12,$03,$02,$22 ; 79FD
        .byte $12,$05,$02,$08,$00,$01,$10,$04,$00,$06,$10,$04,$00,$05,$10,$05 ; 7A0D
        .byte $00,$04,$10,$04,$00,$04,$10,$04,$00,$03,$10,$04,$00,$04,$10,$01 ; 7A1D
        .byte $18,$02,$08,$10,$28,$09,$08,$1E,$10,$05,$00,$0A,$10,$04,$00,$07 ; 7A2D
        .byte $10,$04,$00,$05,$10,$04,$00,$02,$02,$01,$06,$05,$16,$04,$06,$09 ; 7A3D
        .byte $16,$04,$06,$0A,$16,$04,$06,$09,$16,$05,$06,$06,$16,$05,$06,$06 ; 7A4D
        .byte $16,$04,$06,$05,$16,$04,$06,$05,$16,$03,$06,$02,$04,$03,$00,$0F ; 7A5D
        .byte $10,$06,$00,$15,$10,$06,$00,$14,$10,$05,$00,$02,$04,$01,$06,$07 ; 7A6D
        .byte $16,$04,$06,$07,$16,$03,$06,$07,$16,$03,$06,$0E,$16,$04,$06,$06 ; 7A7D
        .byte $16,$03,$06,$0D,$02,$3C,$00,$B9 ; 7A8D

; 끝 표시와 채움.
        .byte $00,$00,$00,$00,$00,$00    ; 7A95

; contra에서는 쓰이지 않음; 또 다른 녹화, 일본판 세트가 스테이지 1의 데모로 재생한다(docs/set-differences.md), 288쌍, 2531프레임.
; [demo_input_unused1]
        .byte $00,$32,$04,$1D,$14,$05,$04,$06,$14,$04,$04,$05,$14,$01,$04,$06 ; 7A9B
        .byte $14,$02,$04,$31,$14,$06,$04,$05,$14,$05,$04,$01,$00,$01,$02,$02 ; 7AAB
        .byte $12,$04,$02,$05,$12,$03,$02,$02,$12,$03,$02,$03,$12,$05,$02,$0A ; 7ABB
        .byte $12,$05,$02,$05,$12,$03,$02,$02,$12,$05,$02,$04,$12,$0F,$02,$02 ; 7ACB
        .byte $00,$15,$01,$1F,$11,$06,$01,$05,$11,$03,$10,$01,$00,$06,$10,$01 ; 7ADB
        .byte $00,$04,$10,$04,$00,$03,$10,$02,$00,$05,$10,$03,$00,$06,$10,$04 ; 7AEB
        .byte $00,$09,$10,$03,$00,$05,$10,$04,$00,$03,$10,$02,$00,$04,$10,$04 ; 7AFB
        .byte $00,$01,$02,$04,$12,$04,$02,$01,$12,$05,$02,$04,$12,$04,$02,$01 ; 7B0B
        .byte $00,$03,$10,$03,$00,$02,$01,$01,$11,$03,$01,$05,$11,$03,$01,$05 ; 7B1B
        .byte $11,$01,$01,$05,$11,$03,$01,$0E,$00,$0B,$02,$2F,$00,$0A,$10,$09 ; 7B2B
        .byte $00,$06,$10,$04,$00,$05,$10,$04,$01,$03,$11,$02,$01,$04,$11,$04 ; 7B3B
        .byte $01,$09,$11,$04,$01,$0A,$11,$03,$01,$04,$11,$03,$00,$04,$10,$03 ; 7B4B
        .byte $00,$04,$10,$03,$00,$05,$11,$02,$01,$05,$11,$03,$01,$05,$11,$02 ; 7B5B
        .byte $10,$07,$00,$05,$10,$01,$12,$04,$02,$11,$00,$03,$01,$07,$00,$0E ; 7B6B
        .byte $02,$18,$12,$01,$10,$04,$00,$04,$10,$04,$00,$03,$10,$09,$00,$04 ; 7B7B
        .byte $10,$04,$00,$08,$10,$04,$00,$04,$10,$04,$00,$09,$10,$04,$00,$05 ; 7B8B
        .byte $10,$04,$00,$31,$04,$63,$00,$01,$02,$18,$22,$08,$02,$04,$00,$1F ; 7B9B
        .byte $01,$14,$11,$01,$10,$04,$00,$05,$10,$05,$00,$07,$02,$03,$12,$04 ; 7BAB
        .byte $02,$04,$00,$01,$10,$04,$00,$09,$10,$02,$00,$05,$10,$0A,$00,$03 ; 7BBB
        .byte $10,$05,$00,$01,$10,$06,$00,$01,$10,$04,$00,$05,$10,$03,$00,$03 ; 7BCB
        .byte $10,$03,$00,$05,$10,$03,$00,$04,$10,$03,$00,$01,$01,$04,$11,$03 ; 7BDB
        .byte $01,$04,$11,$02,$01,$05,$11,$03,$01,$05,$11,$04,$01,$04,$10,$01 ; 7BEB
        .byte $00,$05,$10,$04,$01,$06,$11,$03,$01,$05,$11,$04,$01,$04,$11,$03 ; 7BFB
        .byte $01,$04,$11,$03,$01,$04,$00,$01,$10,$03,$00,$04,$12,$02,$02,$05 ; 7C0B
        .byte $12,$03,$02,$05,$12,$04,$02,$08,$00,$06,$10,$02,$12,$02,$02,$06 ; 7C1B
        .byte $12,$04,$02,$0A,$10,$05,$11,$02,$01,$06,$11,$05,$01,$0B,$11,$06 ; 7C2B
        .byte $01,$08,$00,$0A,$10,$06,$00,$13,$10,$08,$00,$09,$08,$11,$18,$08 ; 7C3B
        .byte $08,$12,$18,$06,$08,$1C,$0A,$05,$02,$11,$00,$0F,$08,$88,$00,$03 ; 7C4B
        .byte $02,$08,$12,$01,$10,$05,$00,$05,$10,$01,$12,$06,$02,$0F,$12,$04 ; 7C5B
        .byte $10,$02,$00,$14,$10,$06,$00,$10,$10,$07,$00,$12,$10,$02,$00,$2B ; 7C6B
        .byte $04,$60,$01,$56,$00,$0E,$02,$15,$12,$06,$02,$10,$12,$04,$10,$03 ; 7C7B
        .byte $00,$10,$10,$09,$00,$01,$02,$11,$00,$07,$10,$07,$00,$10,$10,$07 ; 7C8B
        .byte $08,$0D,$18,$05,$08,$11,$18,$05,$08,$0F,$18,$05,$08,$10,$18,$05 ; 7C9B
        .byte $08,$12,$18,$04,$08,$11,$18,$05,$08,$11,$18,$05,$08,$12,$18,$05 ; 7CAB
        .byte $08,$14,$18,$05,$08,$14,$18,$05,$08,$12,$18,$06,$08,$0F,$18,$07 ; 7CBB
        .byte $08,$01,$00,$01,$01,$16,$00,$06,$10,$07,$00,$1B,$04,$18,$00,$32 ; 7CCB

; 끝 표시와 채움.
        .byte $00,$00,$00,$00,$00,$00    ; 7CDB

; contra에서는 쓰이지 않음; 또 다른 녹화, 일본판 세트가 스테이지 6의 데모로 재생한다(docs/set-differences.md), 342쌍, 1418프레임.
; [demo_input_unused2]
        .byte $00,$1A,$02,$04,$12,$04,$02,$05,$12,$04,$02,$04,$12,$03,$02,$08 ; 7CE1
        .byte $12,$04,$02,$03,$12,$04,$02,$07,$00,$23,$10,$04,$00,$1A,$02,$17 ; 7CF1
        .byte $22,$08,$02,$02,$12,$01,$1A,$04,$0A,$03,$1A,$03,$0A,$03,$1A,$03 ; 7D01
        .byte $0A,$04,$1A,$02,$0A,$04,$1A,$03,$18,$01,$08,$03,$19,$03,$01,$04 ; 7D11
        .byte $11,$01,$15,$07,$05,$05,$15,$03,$05,$04,$15,$03,$04,$01,$00,$01 ; 7D21
        .byte $02,$01,$12,$01,$1A,$03,$0A,$03,$1A,$04,$0A,$02,$1A,$04,$0A,$02 ; 7D31
        .byte $1A,$04,$0A,$03,$1A,$04,$0A,$03,$1A,$03,$0A,$03,$1A,$04,$0A,$03 ; 7D41
        .byte $1A,$05,$0A,$03,$1A,$03,$0A,$02,$02,$01,$12,$03,$16,$01,$06,$03 ; 7D51
        .byte $02,$01,$12,$03,$02,$03,$12,$04,$02,$02,$0A,$02,$1A,$03,$0A,$04 ; 7D61
        .byte $1A,$03,$0A,$04,$1A,$03,$0A,$04,$1A,$03,$0A,$04,$1A,$03,$0A,$04 ; 7D71
        .byte $1A,$03,$0A,$04,$1A,$03,$02,$03,$16,$05,$06,$03,$16,$04,$06,$02 ; 7D81
        .byte $16,$05,$06,$03,$16,$04,$06,$03,$16,$03,$06,$03,$16,$04,$06,$03 ; 7D91
        .byte $16,$05,$06,$03,$16,$04,$06,$03,$16,$04,$06,$03,$16,$03,$12,$01 ; 7DA1
        .byte $02,$03,$12,$05,$02,$02,$12,$04,$04,$03,$14,$05,$04,$02,$14,$03 ; 7DB1
        .byte $15,$02,$05,$01,$15,$05,$04,$02,$14,$04,$04,$03,$14,$04,$04,$01 ; 7DC1
        .byte $05,$01,$15,$04,$05,$03,$11,$04,$01,$02,$05,$01,$15,$05,$05,$03 ; 7DD1
        .byte $15,$03,$05,$03,$04,$01,$10,$01,$12,$01,$1A,$01,$0A,$04,$1A,$04 ; 7DE1
        .byte $0A,$02,$08,$02,$18,$01,$19,$02,$09,$04,$19,$03,$09,$04,$19,$03 ; 7DF1
        .byte $11,$03,$15,$04,$05,$03,$15,$04,$14,$02,$04,$01,$06,$01,$16,$05 ; 7E01
        .byte $06,$03,$16,$03,$06,$01,$04,$03,$14,$04,$04,$03,$14,$01,$16,$02 ; 7E11
        .byte $06,$02,$02,$01,$12,$01,$1A,$02,$18,$02,$08,$03,$18,$04,$08,$03 ; 7E21
        .byte $18,$04,$08,$03,$18,$05,$08,$01,$18,$05,$09,$01,$01,$01,$11,$02 ; 7E31
        .byte $15,$08,$05,$01,$04,$03,$14,$05,$04,$03,$16,$04,$12,$01,$02,$01 ; 7E41
        .byte $0A,$01,$18,$04,$08,$03,$18,$04,$08,$03,$18,$04,$08,$03,$18,$04 ; 7E51
        .byte $19,$01,$09,$02,$01,$01,$11,$02,$15,$01,$04,$04,$16,$05,$06,$03 ; 7E61
        .byte $16,$05,$06,$03,$16,$04,$06,$03,$16,$05,$06,$03,$16,$04,$06,$02 ; 7E71
        .byte $04,$04,$00,$02,$10,$01,$12,$05,$02,$04,$12,$04,$02,$0B,$12,$04 ; 7E81
        .byte $02,$04,$06,$01,$16,$03,$06,$04,$16,$04,$06,$04,$04,$02,$14,$03 ; 7E91
        .byte $04,$05,$14,$03,$04,$0E,$00,$01,$02,$04,$12,$05,$02,$04,$12,$04 ; 7EA1
        .byte $02,$01,$04,$04,$05,$02,$01,$02,$00,$0F,$02,$05,$12,$04,$02,$06 ; 7EB1
        .byte $12,$02,$02,$03,$00,$0E,$02,$0B,$12,$0E,$02,$01,$22,$06,$02,$03 ; 7EC1
        .byte $1A,$05,$0A,$04,$1A,$02,$0A,$04,$1A,$04,$0A,$03,$1A,$04,$0A,$04 ; 7ED1
        .byte $1A,$02,$0A,$04,$1A,$05,$0A,$07,$1A,$04,$0A,$05,$1A,$03,$0A,$05 ; 7EE1
        .byte $1A,$03,$0A,$08,$02,$03,$12,$02,$02,$04,$0A,$0B,$1A,$04,$0A,$05 ; 7EF1
        .byte $1A,$06,$0A,$06,$1A,$05,$0A,$05,$08,$10,$28,$04,$2A,$04,$0A,$09 ; 7F01
        .byte $1A,$05,$0A,$04,$1A,$04,$0A,$04,$02,$01,$12,$02,$10,$01,$00,$04 ; 7F11
        .byte $10,$01,$12,$02,$02,$05,$12,$04,$02,$04,$12,$02,$02,$05,$12,$02 ; 7F21
        .byte $02,$06,$12,$03,$02,$06,$12,$02,$02,$02,$00,$08,$10,$03,$00,$03 ; 7F31
        .byte $02,$03,$12,$04,$02,$05,$12,$04,$02,$05,$12,$02,$02,$05,$12,$03 ; 7F41
        .byte $02,$05,$00,$17,$01,$01,$05,$03,$15,$01,$14,$03,$04,$04,$14,$04 ; 7F51
        .byte $04,$18,$00,$01,$12,$05,$02,$05,$00,$0B,$01,$03,$11,$03,$01,$03 ; 7F61
        .byte $00,$03,$10,$01,$12,$03,$02,$1B,$00,$20,$02,$01,$12,$05,$02,$0F ; 7F71
        .byte $08,$06,$09,$0A,$19,$03,$18,$06,$08,$06,$0A,$01 ; 7F81

; 끝 표시.
        .byte $00,$00                    ; 7F8D

; 6809 코드 7F8F-7FFF, 실행되지 않음
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF,$FF
        .byte $FF
