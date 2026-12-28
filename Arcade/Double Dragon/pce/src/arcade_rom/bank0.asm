; Bank 0 of the arcade ROM ($4000-$7FFF), HuCard banks 16-17. The game reads tables and data here at their old addresses; words are high byte first.
; The 6809 code between them is never run. It stays because some routines of the original read behind the end of a table.

        .segment "ARC0"

; 6809 code 4000-402F, not run: v_input_read, v_object_direction8, v_object_delta_xy, v_object_move, v_ballistic_start, v_speed_x_negate, v_random,
; v_object_on_screen, v_sound_play, v_score_add, object_move (code0/bank0.asm)
        .byte $7E,$44,$49,$7E,$46,$E0,$7E,$45,$D7,$7E,$40,$1E,$7E,$48,$04,$7E
        .byte $47,$DB,$7E,$45,$B1,$7E,$46,$A3,$7E,$44,$CD,$7E,$42,$D3,$34,$7E
        .byte $4F,$1F,$8B,$A6,$84,$84,$0F,$48,$10,$8E,$40,$30,$AD,$B6,$35,$FE

object_move_tbl:
        .dbyt $403A                      ; 4030  move_xz  mode 0: straight speeds in X and Z; only a record that has just been freed gets here
        .dbyt $4073                      ; 4032  move_angle_xy  mode 1: angle and speed on the ground (X and Y): walking, bullets
        .dbyt $40B2                      ; 4034  move_ballistic  mode 2: ballistic, +$11 = speed upwards: jumps, throws, falls
        .dbyt $40B2                      ; 4036  move_ballistic  mode 3: ballistic, +$11 = speed downwards; no code sets this mode
        .dbyt $411A                      ; 4038  move_angle_xz  mode 4: angle and speed in the X/Z plane; no code sets this mode

; 6809 code 403A-41B6, not run: move_xz (code0/bank0.asm), move_angle_xy (code3/bank0.asm), move_ballistic (code0/bank0.asm), move_angle_xz
; (code0/bank0.asm), angle_to_velocity (code3/bank0.asm)
        .byte $34,$7E,$A6,$05,$E6,$0A,$E3,$0F,$A7,$05,$E7,$0A,$A6,$04,$89,$00
        .byte $A7,$04,$A6,$0F,$2A,$06,$A6,$04,$8B,$FF,$A7,$04,$A6,$09,$E6,$0C
        .byte $E3,$88,$11,$A7,$09,$E7,$0C,$A6,$08,$89,$00,$A7,$08,$A6,$0F,$2A
        .byte $06,$A6,$08,$8B,$FF,$A7,$08,$35,$FE,$34,$7E,$E6,$0E,$A6,$0D,$17
        .byte $00,$DD,$A6,$05,$E6,$0A,$D3,$00,$E7,$0A,$A7,$05,$A6,$04,$89,$00
        .byte $A7,$04,$96,$00,$2A,$06,$A6,$04,$8B,$FF,$A7,$04,$E6,$0B,$A6,$07
        .byte $D3,$02,$E7,$0B,$A7,$07,$A6,$06,$89,$00,$A7,$06,$96,$02,$2A,$06
        .byte $A6,$06,$8B,$FF,$A7,$06,$35,$FE,$34,$7E,$E6,$0A,$A6,$05,$E3,$0F
        .byte $E7,$0A,$A7,$05,$A6,$04,$89,$00,$A7,$04,$A6,$0F,$2A,$06,$A6,$04
        .byte $8B,$FF,$A7,$04,$A6,$84,$84,$0F,$81,$03,$26,$1E,$E6,$0C,$A6,$09
        .byte $A3,$88,$11,$E7,$0C,$A7,$09,$A6,$08,$82,$00,$A7,$08,$A6,$88,$11
        .byte $2A,$24,$A6,$08,$8B,$01,$A7,$08,$20,$1C,$E6,$0C,$A6,$09,$E3,$88
        .byte $11,$E7,$0C,$A7,$09,$A6,$08,$89,$00,$A7,$08,$A6,$88,$11,$2A,$06
        .byte $A6,$08,$8B,$FF,$A7,$08,$EC,$88,$11,$A3,$0D,$ED,$88,$11,$35,$FE
        .byte $34,$7E,$E6,$0E,$A6,$0D,$17,$00,$36,$A6,$05,$E6,$0A,$D3,$00,$E7
        .byte $0A,$A7,$05,$A6,$04,$89,$00,$A7,$04,$96,$00,$2A,$06,$A6,$04,$8B
        .byte $FF,$A7,$04,$E6,$0C,$A6,$09,$D3,$02,$E7,$0C,$A7,$09,$A6,$08,$89
        .byte $00,$A7,$08,$96,$02,$2A,$06,$A6,$08,$8B,$FF,$A7,$08,$35,$FE,$34
        .byte $36,$32,$78,$44,$44,$44,$44,$44,$A7,$E4,$1F,$89,$A6,$68,$84,$1F
        .byte $A7,$61,$8E,$41,$B7,$E6,$85,$E7,$62,$C4,$01,$CB,$03,$A6,$61,$6D
        .byte $62,$2A,$04,$43,$84,$1F,$4C,$A7,$E5,$C8,$07,$86,$20,$A7,$E5,$A6
        .byte $64,$E6,$69,$3D,$DD,$02,$A6,$63,$E6,$69,$3D,$DD,$00,$A6,$68,$2A
        .byte $07,$CC,$00,$00,$93,$00,$DD,$00,$A6,$68,$81,$40,$25,$0B,$81,$C0
        .byte $24,$07,$CC,$00,$00,$93,$02,$DD,$02,$32,$68,$35,$B6

; Per octant: b0 = which component is the ramp, b7 = ramp falls
octant_tbl:
        .byte $00,$81,$01,$80,$00,$81,$01,$80 ; 41B7

; 6809 code 41BF-43B2, not run: mem_clear, clear_zp_tail, clear_bg_vram, clear_fg_vram, sprites_hide_rest, clear_sprites, copy_sprites, msg_slots_run
; (code0/bank0.asm), sound_queue_old, flip_screen_set, score_add (code5/bank0.asm)
        .byte $34,$31,$6F,$80,$31,$3F,$26,$FA,$35,$B1,$34,$31,$8E,$00,$20,$10
        .byte $8E,$0E,$53,$8D,$EB,$35,$B1,$34,$31,$8E,$30,$00,$10,$8E,$08,$00
        .byte $8D,$DE,$35,$B1,$34,$31,$8E,$18,$00,$10,$8E,$08,$00,$8D,$D1,$35
        .byte $B1,$34,$57,$1F,$98,$F0,$21,$FD,$23,$18,$34,$04,$C6,$05,$3D,$CE
        .byte $20,$81,$33,$CB,$35,$04,$8E,$00,$00,$86,$00,$36,$10,$36,$12,$5A
        .byte $26,$F9,$35,$D7,$34,$77,$7F,$21,$FD,$7F,$03,$A1,$7F,$03,$A2,$C6
        .byte $4C,$8D,$CE,$CC,$01,$80,$8E,$28,$00,$6F,$80,$83,$00,$01,$26,$F9
        .byte $35,$F7,$8E,$20,$81,$10,$8E,$28,$00,$EC,$81,$ED,$A1,$8C,$21,$FD
        .byte $25,$F7,$39,$34,$48,$32,$7F,$4F,$1F,$8B,$A7,$E4,$A6,$E4,$C6,$04
        .byte $3D,$C3,$00,$60,$1F,$03,$A6,$C4,$27,$1E,$2A,$04,$6A,$41,$26,$18
        .byte $E6,$42,$4F,$1F,$01,$E6,$43,$1F,$02,$A6,$C4,$BD,$FC,$50,$A6,$C4
        .byte $88,$80,$A7,$C4,$2B,$02,$6F,$C4,$6C,$E4,$E6,$E4,$C1,$04,$10,$25
        .byte $FF,$CA,$32,$61,$35,$C8,$34,$37,$D6,$26,$26,$09,$F6,$38,$04,$C4
        .byte $04,$26,$02,$0F,$56,$96,$56,$27,$1A,$96,$58,$B7,$3A,$08,$5F,$8E
        .byte $00,$59,$10,$8E,$00,$58,$A6,$85,$A7,$A5,$5C,$C1,$03,$25,$F7,$0A
        .byte $56,$26,$E6,$35,$B7,$34,$07,$B6,$38,$03,$43,$C6,$01,$85,$40,$27
        .byte $02,$C6,$01,$85,$80,$27,$02,$C8,$01,$58,$58,$DA,$3A,$D7,$3A,$F7
        .byte $38,$08,$35,$87,$34,$77,$D6,$26,$10,$27,$00,$D6,$C6,$03,$3D,$10
        .byte $8E,$43,$BF,$31,$AB,$A6,$22,$AB,$88,$4B,$19,$A7,$88,$4B,$A6,$21
        .byte $A9,$88,$4A,$19,$A7,$88,$4A,$A6,$A4,$A9,$88,$49,$19,$A7,$88,$49
        .byte $24,$0D,$86,$99,$A7,$88,$49,$A7,$88,$4A,$86,$90,$A7,$88,$4B,$96
        .byte $26,$10,$27,$00,$9D,$4F,$BD,$FC,$78,$86,$05,$BD,$FC,$78,$B6,$38
        .byte $04,$43,$84,$30,$44,$44,$44,$44,$6D,$88,$4D,$26,$09,$48,$10,$8E
        .byte $43,$B3,$EC,$A6,$20,$36,$1F,$89,$C5,$02,$27,$07,$A6,$88,$4D,$81
        .byte $01,$24,$4F,$10,$8E,$43,$BB,$31,$A6,$32,$7D,$A6,$88,$4D,$A7,$E4
        .byte $58,$34,$20,$10,$8E,$43,$B3,$EC,$A5,$35,$20,$ED,$61,$A6,$61,$AB
        .byte $A4,$19,$A7,$61,$6A,$E4,$26,$F5,$EC,$61,$32,$63,$32,$7E,$ED,$E4
        .byte $EC,$88,$49,$10,$A3,$E4,$32,$62,$25,$18,$A6,$88,$48,$8B,$01,$19
        .byte $24,$02,$86,$99,$A7,$88,$48,$6C,$88,$4D,$86,$04,$BD,$44,$CD,$BD
        .byte $FA,$70,$96,$25,$A0,$88,$4B,$96,$24,$A2,$88,$4A,$96,$23,$A2,$88
        .byte $49,$24,$0F,$EC,$88,$49,$DD,$23,$A6,$88,$4B,$97,$25,$86,$01,$BD
        .byte $FC,$78,$35,$F7

; Upper two BCD bytes of the first extra life limit by setting: 30000, 40000, 20000, 40000
bonus_first_tbl:
        .dbyt $0300,$0400,$0200,$0400    ; 43B3  DSW1 b5/b4 = 11 (delivered setting), 10, 01, 00

; Distance to the next extra life in 10000 points: 60000 for setting 0, 80000 for setting 1; the last two are never used
bonus_step_tbl:
        .byte $06,$08,$08,$08            ; 43BB

; Points, 3 BCD bytes per entry, 46 entries. Entries 0-$2A are a scale, the last four fill gaps of it.
score_tbl:
        .byte $00,$00,$00                ; 43BF  $00: no points
        .byte $00,$00,$10                ; 43C2
        .byte $00,$00,$20                ; 43C5
        .byte $00,$00,$30                ; 43C8
        .byte $00,$00,$40                ; 43CB
        .byte $00,$00,$50                ; 43CE  $05: 50 (punch, throw, knee)
        .byte $00,$00,$60                ; 43D1
        .byte $00,$00,$70                ; 43D4
        .byte $00,$00,$80                ; 43D7
        .byte $00,$00,$90                ; 43DA
        .byte $00,$01,$00                ; 43DD  $0A: 100
        .byte $00,$02,$00                ; 43E0  $0B: 200
        .byte $00,$03,$00                ; 43E3  $0C: 300
        .byte $00,$04,$00                ; 43E6
        .byte $00,$05,$00                ; 43E9
        .byte $00,$06,$00                ; 43EC
        .byte $00,$07,$00                ; 43EF
        .byte $00,$08,$00                ; 43F2
        .byte $00,$09,$00                ; 43F5
        .byte $00,$10,$00                ; 43F8
        .byte $00,$20,$00                ; 43FB
        .byte $00,$30,$00                ; 43FE  $15: 3000, bonus for mission 0
        .byte $00,$40,$00                ; 4401
        .byte $00,$50,$00                ; 4404  $17: 5000, bonus for mission 1
        .byte $00,$60,$00                ; 4407
        .byte $00,$70,$00                ; 440A
        .byte $00,$80,$00                ; 440D  $1A: 8000, bonus for mission 2
        .byte $00,$90,$00                ; 4410
        .byte $01,$00,$00                ; 4413
        .byte $02,$00,$00                ; 4416
        .byte $03,$00,$00                ; 4419
        .byte $04,$00,$00                ; 441C
        .byte $05,$00,$00                ; 441F
        .byte $06,$00,$00                ; 4422
        .byte $07,$00,$00                ; 4425
        .byte $08,$00,$00                ; 4428
        .byte $09,$00,$00                ; 442B
        .byte $10,$00,$00                ; 442E
        .byte $20,$00,$00                ; 4431
        .byte $30,$00,$00                ; 4434
        .byte $40,$00,$00                ; 4437  $28: 400000
        .byte $00,$01,$50                ; 443A  $29: 150
        .byte $00,$15,$00                ; 443D  $2A: 1500
        .byte $50,$00,$00                ; 4440  $2B: 500000
        .byte $00,$01,$20                ; 4443  $2C: 120
        .byte $00,$01,$80                ; 4446  $2D: 180

; 6809 code 4449-455F, not run: input_read (code0/bank0.asm), input_record, sound_play, palette_queue_add (code4/bank0.asm)
        .byte $96,$26,$26,$11,$A6,$88,$5C,$27,$05,$6A,$88,$5C,$20,$03,$17,$B6
        .byte $46,$A6,$88,$5A,$39,$10,$8E,$38,$00,$D6,$2A,$A6,$A5,$43,$84,$3F
        .byte $1F,$89,$84,$30,$34,$02,$4F,$54,$49,$54,$49,$54,$49,$54,$49,$AA
        .byte $E4,$A7,$E4,$B6,$38,$02,$43,$84,$06,$44,$44,$46,$46,$0D,$2A,$27
        .byte $01,$46,$84,$40,$AA,$E4,$32,$61,$39,$A7,$88,$5A,$A1,$88,$5B,$26
        .byte $0E,$6C,$88,$5C,$A6,$88,$5C,$81,$FF,$27,$04,$A6,$88,$5A,$39,$17
        .byte $B6,$0D,$6F,$88,$5C,$A6,$88,$5A,$A7,$88,$5B,$E6,$88,$5D,$CB,$01
        .byte $E7,$88,$5D,$A6,$88,$33,$89,$00,$A7,$88,$33,$10,$83,$04,$00,$25
        .byte $DA,$7E,$44,$CA,$D6,$26,$26,$07,$F6,$38,$04,$C4,$04,$27,$03,$B7
        .byte $38,$0E,$39,$34,$76,$32,$78,$9E,$00,$96,$02,$84,$03,$10,$8E,$45
        .byte $60,$48,$10,$AE,$A6,$1F,$23,$0D,$02,$2B,$34,$B6,$0B,$C0,$81,$10
        .byte $10,$24,$00,$5F,$7C,$0B,$C0,$C6,$04,$3D,$10,$8E,$0B,$80,$31,$AB
        .byte $96,$03,$C6,$10,$3D,$33,$CB,$96,$04,$33,$C6,$EF,$A1,$EC,$81,$34
        .byte $04,$58,$49,$58,$49,$58,$49,$58,$49,$35,$04,$ED,$A4,$20,$34,$B6
        .byte $0D,$E1,$81,$10,$24,$2D,$7C,$0D,$E1,$C6,$22,$3D,$10,$8E,$0B,$C1
        .byte $31,$AB,$96,$03,$C6,$10,$3D,$33,$CB,$EF,$A1,$86,$10,$A7,$62,$EC
        .byte $81,$34,$04,$58,$49,$58,$49,$58,$49,$58,$49,$35,$04,$ED,$A1,$6A
        .byte $62,$26,$EC,$32,$68,$35,$F6

; Palette RAM start by group: 0 = sprites, 1 = background, 2 = text
palette_group_tbl:
        .dbyt $1080,$1100,$1000          ; 4560

; 6809 code 4566-469E, not run: palette_queue_flush, random (code0/bank0.asm), object_delta_xy (code2/bank0.asm), object_delta_xyz, object_angle_old
        .byte $34,$76,$B6,$0B,$C0,$27,$1B,$8E,$0B,$80,$C6,$04,$4A,$3D,$30,$8B
        .byte $10,$AE,$81,$A6,$80,$A7,$A4,$A6,$80,$A7,$A9,$02,$00,$7A,$0B,$C0
        .byte $20,$E0,$B6,$0D,$E1,$27,$22,$8E,$0B,$C1,$C6,$22,$4A,$3D,$30,$8B
        .byte $10,$AE,$81,$C6,$10,$A6,$80,$A7,$A4,$A6,$80,$A7,$A9,$02,$00,$31
        .byte $21,$5A,$26,$F1,$7A,$0D,$E1,$20,$D9,$35,$F6,$34,$0C,$4F,$1F,$8B
        .byte $C6,$04,$0C,$43,$0C,$45,$06,$44,$06,$45,$06,$46,$25,$06,$96,$45
        .byte $99,$43,$97,$45,$5A,$26,$EF,$96,$44,$99,$46,$97,$46,$99,$45,$35
        .byte $8C,$34,$7E,$10,$9E,$00,$0F,$00,$EC,$26,$A3,$06,$DD,$03,$2A,$0D
        .byte $96,$00,$8A,$02,$97,$00,$CC,$00,$00,$93,$03,$DD,$03,$EC,$24,$A3
        .byte $04,$DD,$01,$2A,$0D,$96,$00,$8A,$01,$97,$00,$CC,$00,$00,$93,$01
        .byte $DD,$01,$35,$FE,$34,$7E,$10,$9E,$00,$0F,$00,$EC,$26,$A3,$06,$DD
        .byte $03,$2A,$0D,$96,$00,$8A,$02,$97,$00,$CC,$00,$00,$93,$03,$DD,$03
        .byte $EC,$24,$A3,$04,$DD,$01,$2A,$0D,$96,$00,$8A,$01,$97,$00,$CC,$00
        .byte $00,$93,$01,$DD,$01,$EC,$28,$A3,$08,$DD,$05,$2A,$0D,$96,$00,$8A
        .byte $04,$97,$00,$CC,$00,$00,$93,$05,$DD,$05,$35,$FE,$34,$7E,$32,$71
        .byte $BD,$45,$D7,$BD,$46,$A3,$25,$3D,$D6,$02,$0D,$01,$27,$02,$C6,$FF
        .byte $4F,$ED,$E4,$D6,$04,$0D,$03,$27,$02,$C6,$FF,$4F,$ED,$62,$E3,$E4
        .byte $ED,$64,$E6,$61,$96,$00,$27,$06,$81,$03,$27,$02,$E6,$63,$86,$40
        .byte $3D,$10,$AE,$64,$BD,$48,$B1,$ED,$64,$10,$8E,$46,$9F,$96,$00,$A6
        .byte $A6,$AB,$65,$1C,$FE,$32,$6F,$35,$FE

; Start angle by signs: b0 = left, b1 = towards the viewer
angle_quadrant_tbl:
        .byte $00,$40,$C0,$80            ; 469F

; 6809 code 46A3-4725, not run: object_on_screen (code0/bank0.asm), object_direction8 (code2/bank0.asm)
        .byte $32,$7C,$EC,$04,$ED,$E4,$EC,$06,$E3,$08,$ED,$62,$EC,$E4,$C3,$00
        .byte $20,$81,$FF,$27,$25,$10,$93,$3C,$25,$20,$DC,$3C,$C3,$01,$20,$10
        .byte $A3,$E4,$25,$16,$EC,$62,$C3,$00,$20,$81,$FF,$27,$0D,$10,$93,$3F
        .byte $25,$08,$DC,$3F,$C3,$01,$20,$10,$A3,$62,$32,$64,$39,$34,$34,$32
        .byte $7B,$BD,$45,$D7,$96,$00,$1F,$89,$48,$48,$48,$84,$08,$97,$00,$58
        .byte $C4,$04,$DA,$00,$D7,$00,$DC,$01,$10,$93,$03,$25,$0F,$0C,$00,$0C
        .byte $00,$44,$56,$10,$93,$03,$24,$0F,$0C,$00,$20,$0B,$DC,$03,$44,$56
        .byte $10,$93,$01,$24,$02,$0C,$00,$10,$8E,$47,$26,$D6,$00,$A6,$A5,$32
        .byte $65,$35,$B4

; Index: b3 = to the left, b2 = towards the viewer, b0-1 = class: 0 mostly Y, 1 and 3 diagonal, 2 mostly X
direction8_tbl:
        .byte $00,$20,$40,$20            ; 4726  right, away
        .byte $80,$60,$40,$60            ; 472A  right, towards the viewer
        .byte $00,$E0,$C0,$E0            ; 472E  left, away
        .byte $80,$A0,$C0,$A0            ; 4732  left, towards the viewer

; 6809 code 4736-482D, not run: draw_list_add_old, byte_queue_old_add, speed_x_negate (code1/bank0.asm), speed_x_halve, speed_x_min_one,
; ballistic_start (code1/bank0.asm)
        .byte $34,$66,$32,$7F,$EE,$88,$2D,$A6,$02,$84,$7F,$81,$7F,$10,$27,$00
        .byte $7F,$10,$8E,$02,$81,$B6,$03,$A1,$81,$10,$10,$24,$00,$72,$C6,$08
        .byte $3D,$31,$AB,$A6,$88,$16,$84,$06,$27,$0C,$E6,$41,$E7,$A4,$84,$02
        .byte $27,$08,$A6,$42,$20,$06,$A6,$01,$A7,$A4,$A6,$02,$A7,$21,$EC,$04
        .byte $ED,$22,$EC,$06,$ED,$24,$EC,$08,$ED,$26,$A6,$88,$1B,$84,$3F,$81
        .byte $06,$27,$16,$81,$0A,$27,$12,$81,$08,$27,$0E,$86,$07,$26,$22,$A6
        .byte $01,$81,$04,$25,$1C,$81,$08,$24,$18,$A6,$01,$81,$02,$25,$08,$A6
        .byte $41,$81,$01,$26,$0C,$27,$04,$81,$00,$27,$06,$A6,$A4,$8A,$80,$A7
        .byte $A4,$CE,$03,$81,$B6,$03,$A1,$C6,$02,$3D,$10,$AF,$CB,$7C,$03,$A1
        .byte $32,$61,$35,$E6,$34,$36,$D6,$35,$C1,$04,$24,$07,$8E,$00,$31,$A7
        .byte $85,$0C,$35,$35,$B6,$CC,$00,$00,$A3,$0F,$ED,$0F,$39,$67,$0F,$66
        .byte $88,$10,$39,$A6,$0F,$2B,$0A,$81,$01,$24,$12,$CC,$01,$00,$ED,$0F
        .byte $39,$EC,$0F,$83,$00,$00,$25,$05,$CC,$FF,$00,$ED,$0F,$39,$34,$7E
        .byte $97,$00,$D6,$00,$58,$58,$DB,$00,$DB,$00,$4F,$10,$8E,$48,$2E,$31
        .byte $AB,$EC,$A1,$ED,$88,$11,$EC,$A1,$ED,$0F,$EC,$A1,$ED,$0D,$A6,$84
        .byte $84,$F0,$8A,$02,$A7,$84,$35,$FE

; 15 presets: Z speed +$11, X speed +$0F, gravity +$0D, all 8.8. The user is given where one is known.
ballistic_tbl:
        .dbyt $0100,$0100,$0090          ; 482E
        .dbyt $0100,$FF00,$0090          ; 4834
        .dbyt $0100,$0000,$0090          ; 483A
        .dbyt $0800,$0300,$00C0          ; 4840
        .dbyt $0100,$0000,$0090          ; 4846
        .dbyt $0600,$0200,$0090          ; 484C
        .dbyt $0100,$0300,$0090          ; 4852
        .dbyt $0000,$0000,$0050          ; 4858  7: drop, pits of missions 0, 2 and 3 ($A390)
        .dbyt $0A00,$0200,$00D0          ; 485E  8: jump of an enemy over an item ($AC2D)
        .dbyt $0900,$0200,$0100          ; 4864  9: jump kick of an enemy ($ACCD)
        .dbyt $0700,$0000,$00E0          ; 486A
        .dbyt $09F0,$0200,$0100          ; 4870  $0B: jump of a player ($9530)
        .dbyt $0700,$0000,$00E0          ; 4876  $0C: jump on the spot ($967C)
        .dbyt $0700,$0000,$00E0          ; 487C
        .dbyt $0000,$0180,$0050          ; 4882  $0E: pit of mission 1 ($A390), away from the edge

; Unreferenced; decodes as PSHS X,DP,B,A,CC / PULS CC,A,B,DP,X,PC, an empty routine
        .byte $34,$1F,$35,$9F            ; 4888

; 6809 code 488C-49C9, not run: msg_slot_add_old, div16, div16_8, div8, mul16, title_sequence (code5/bank0.asm), title_step (code5/bank0.asm)
        .byte $34,$37,$8E,$00,$60,$6D,$84,$26,$12,$A7,$84,$E7,$01,$84,$40,$27
        .byte $12,$A6,$64,$A7,$02,$A6,$66,$A7,$03,$35,$B7,$C6,$04,$3A,$8C,$00
        .byte $80,$25,$E2,$35,$B7,$10,$83,$00,$00,$27,$2D,$10,$8C,$00,$00,$27
        .byte $27,$32,$7B,$ED,$E4,$10,$AF,$62,$86,$10,$A7,$64,$4F,$5F,$68,$61
        .byte $69,$E4,$59,$49,$10,$A3,$62,$25,$04,$A3,$62,$6C,$61,$6A,$64,$26
        .byte $ED,$1F,$02,$EC,$E4,$32,$65,$39,$8E,$00,$00,$CC,$00,$00,$39,$8C
        .byte $00,$00,$27,$29,$C1,$00,$27,$25,$32,$71,$AF,$E4,$E7,$62,$86,$10
        .byte $A7,$63,$4F,$5F,$68,$61,$69,$E4,$59,$49,$E1,$62,$25,$04,$E0,$62
        .byte $6C,$61,$6A,$63,$26,$EE,$1F,$02,$AE,$E4,$32,$6F,$39,$8E,$00,$00
        .byte $10,$8E,$00,$00,$39,$81,$00,$27,$28,$C1,$00,$27,$24,$32,$71,$A7
        .byte $E4,$E7,$61,$86,$08,$A7,$62,$6F,$63,$4F,$68,$63,$58,$49,$A1,$E4
        .byte $25,$04,$A0,$E4,$6C,$63,$6A,$62,$26,$F0,$1F,$89,$A6,$63,$32,$6F
        .byte $39,$4F,$5F,$39,$8C,$00,$00,$27,$43,$10,$8C,$00,$00,$27,$3D,$32
        .byte $71,$6F,$64,$6F,$65,$6F,$66,$6F,$67,$AF,$E4,$10,$AF,$62,$A6,$61
        .byte $E6,$63,$3D,$ED,$66,$A6,$E4,$E6,$63,$3D,$E3,$65,$ED,$65,$A6,$61
        .byte $E6,$62,$3D,$E3,$65,$ED,$65,$24,$02,$6C,$64,$A6,$E4,$E6,$62,$3D
        .byte $E3,$64,$ED,$64,$10,$AE,$64,$AE,$66,$32,$6F,$39,$8E,$00,$00,$10
        .byte $8E,$00,$00,$39,$7F,$0A,$F5,$7F,$0A,$F6,$BD,$4A,$58,$86,$20,$BD
        .byte $FE,$23,$BD,$49,$C0,$B6,$0A,$F6,$81,$02,$27,$07,$86,$01,$BD,$FE
        .byte $23,$20,$EF,$39,$8E,$49,$CA,$F6,$0A,$F6,$58,$AD,$95,$39

title_step_tbl:
        .dbyt $49CE                      ; 49CA  title_step_fade_in
        .dbyt $4A08                      ; 49CC  title_step_flash

; 6809 code 49CE-4A53, not run: title_step_fade_in (code5/bank0.asm), title_fade_wait (code5/bank0.asm), title_step_flash (code5/bank0.asm),
; title_flash_wait (code5/bank0.asm), title_flash_colour (code5/bank0.asm)
        .byte $B6,$0A,$F5,$2B,$14,$7F,$0A,$F7,$7F,$0A,$F8,$BD,$4B,$2E,$BD,$FF
        .byte $B5,$B6,$0A,$F5,$8A,$80,$B7,$0A,$F5,$7C,$0A,$F7,$B6,$0A,$F7,$81
        .byte $0C,$26,$16,$7F,$0A,$F7,$7C,$0A,$F8,$BD,$FF,$B5,$B6,$0A,$F8,$81
        .byte $05,$26,$06,$7C,$0A,$F6,$7F,$0A,$F5,$39,$B6,$0A,$F5,$2B,$0E,$7F
        .byte $0A,$F7,$7F,$0A,$F8,$B6,$0A,$F5,$8A,$80,$B7,$0A,$F5,$7C,$0A,$F7
        .byte $B6,$0A,$F7,$81,$04,$26,$16,$7F,$0A,$F7,$7C,$0A,$F8,$BD,$4A,$3C
        .byte $B6,$0A,$F8,$81,$0A,$26,$D2,$7C,$0A,$F6,$7F,$0A,$F5,$39,$8E,$4A
        .byte $54,$F6,$0A,$F8,$C4,$01,$58,$EC,$85,$B7,$11,$0C,$F7,$13,$0C,$B7
        .byte $10,$8C,$F7,$12,$8C,$39

; Low plane byte GGGGRRRR, high plane byte with blue
title_flash_tbl:
        .byte $00,$00                    ; 4A54  black
        .byte $FF,$04                    ; 4A56  yellow: red and green $F, blue 4

; 6809 code 4A58-4B3D, not run: title_draw_dark (code5/bank0.asm), title_draw (code5/bank0.asm), title_letters_black (code5/bank0.asm), title_bg_blank,
; scroll_home, title_palettes (code5/bank0.asm), title_bg_draw, title_sprites_draw, title_letters_draw
        .byte $BD,$4A,$97,$BD,$4A,$A5,$BD,$4A,$B7,$BD,$4A,$7E,$BD,$4A,$C7,$BD
        .byte $4A,$E4,$39,$BD,$4A,$97,$BD,$4A,$A5,$BD,$4A,$B7,$BD,$4A,$C7,$BD
        .byte $4A,$E4,$BD,$4B,$2E,$39,$8E,$10,$10,$10,$8E,$10,$70,$6F,$89,$02
        .byte $00,$6F,$80,$6F,$A9,$02,$00,$6F,$A0,$8C,$10,$20,$26,$EF,$39,$8E
        .byte $30,$00,$CC,$07,$FF,$ED,$81,$8C,$38,$00,$26,$F9,$39,$C6,$00,$F7
        .byte $38,$09,$F7,$38,$0A,$96,$3A,$84,$FC,$97,$3A,$B7,$38,$08,$39,$86
        .byte $04,$97,$4B,$86,$00,$97,$4D,$86,$0A,$97,$4F,$BD,$FE,$36,$39,$8E
        .byte $4D,$16,$C6,$09,$D7,$00,$C6,$04,$D7,$01,$10,$AE,$81,$86,$07,$E6
        .byte $80,$ED,$A1,$0A,$01,$26,$F8,$0A,$00,$26,$EB,$39,$32,$7E,$8E,$4D
        .byte $4C,$10,$8E,$28,$00,$86,$0D,$A7,$E4,$86,$0D,$A7,$61,$A6,$84,$81
        .byte $FF,$26,$04,$30,$01,$20,$1C,$A6,$E4,$48,$48,$48,$48,$A7,$A0,$86
        .byte $80,$A7,$A0,$86,$03,$A7,$A0,$A6,$80,$A7,$A0,$A6,$61,$48,$48,$48
        .byte $48,$A7,$A0,$6A,$61,$A6,$61,$81,$04,$26,$D2,$6A,$E4,$A6,$E4,$81
        .byte $04,$26,$C6,$32,$62,$39,$5F,$10,$8E,$4B,$3E,$AE,$A1,$BD,$4B,$46
        .byte $5C,$C1,$04,$26,$F6,$39

; The four letter blocks. 1 and 2 use colour 1 (tiles $1xx), 3 (tiles $2xx) also colour 1, 4 colour 7.
title_block_tbl:
        .dbyt title_block_1              ; 4B3E
        .dbyt title_block_2              ; 4B40
        .dbyt title_block_3              ; 4B42
        .dbyt title_block_4              ; 4B44

; 6809 code 4B46-4B79, not run: text_block_draw
        .byte $34,$36,$EC,$81,$DD,$00,$EC,$81,$DD,$02,$DD,$04,$A6,$80,$97,$06
        .byte $10,$9E,$00,$96,$06,$E6,$80,$C1,$FF,$26,$02,$4F,$5F,$ED,$A1,$0A
        .byte $04,$26,$F0,$96,$02,$97,$04,$DC,$00,$C3,$00,$40,$DD,$00,$0A,$05
        .byte $26,$DE,$35,$B6

; Screen address; width, height, attribute; tiles
title_block_1:
        .dbyt $1BC2                      ; 4B7A
        .byte $09,$0B,$21                ; 4B7C
        .byte $FF,$FF,$00,$01,$02,$FF,$FF,$FF,$FF ; 4B7F
        .byte $03,$04,$05,$06,$07,$08,$FF,$FF,$FF ; 4B88
        .byte $09,$0A,$0B,$0C,$0D,$0E,$0F,$10,$FF ; 4B91
        .byte $FF,$11,$12,$13,$14,$15,$16,$17,$FF ; 4B9A
        .byte $FF,$FF,$18,$19,$1A,$1B,$1C,$1D,$1E ; 4BA3
        .byte $FF,$1F,$20,$21,$22,$FF,$23,$24,$25 ; 4BAC
        .byte $26,$27,$28,$29,$2A,$2B,$2C,$2D,$2E ; 4BB5
        .byte $2F,$30,$31,$32,$33,$34,$35,$36,$FF ; 4BBE
        .byte $37,$38,$39,$3A,$3B,$3C,$3D,$3E,$3F ; 4BC7
        .byte $40,$41,$42,$43,$44,$45,$46,$47,$48 ; 4BD0
        .byte $FF,$49,$FF,$FF,$FF,$4A,$4B,$4C,$4D ; 4BD9
title_block_2:
        .dbyt $1B96                      ; 4BE2
        .byte $09,$0C,$21                ; 4BE4
        .byte $FF,$FF,$FF,$FF,$4E,$FF,$FF,$FF,$FF ; 4BE7
        .byte $FF,$4F,$50,$51,$52,$53,$54,$55,$FF ; 4BF0
        .byte $56,$57,$58,$59,$5A,$5B,$5C,$5D,$FF ; 4BF9
        .byte $5E,$5F,$60,$61,$62,$63,$64,$65,$FF ; 4C02
        .byte $66,$67,$68,$69,$6A,$6B,$6C,$6D,$FF ; 4C0B
        .byte $6E,$6F,$70,$71,$72,$73,$74,$FF,$FF ; 4C14
        .byte $75,$76,$77,$78,$79,$7A,$7B,$7C,$FF ; 4C1D
        .byte $7D,$7E,$7F,$80,$81,$82,$83,$84,$FF ; 4C26
        .byte $FF,$85,$86,$87,$88,$89,$8A,$8B,$8C ; 4C2F
        .byte $FF,$8D,$8E,$8F,$90,$91,$92,$93,$94 ; 4C38
        .byte $95,$96,$97,$98,$99,$9A,$9B,$9C,$9D ; 4C41
        .byte $9E,$9F,$A0,$A1,$A2,$FF,$A3,$A4,$A5 ; 4C4A
title_block_3:
        .dbyt $1BEA                      ; 4C53
        .byte $0A,$0B,$22                ; 4C55
        .byte $FF,$00,$01,$02,$FF,$03,$04,$FF,$FF,$FF ; 4C58
        .byte $FF,$05,$06,$07,$08,$09,$0A,$0B,$FF,$FF ; 4C62
        .byte $0C,$0D,$0E,$0F,$10,$11,$12,$13,$14,$FF ; 4C6C
        .byte $FF,$15,$16,$17,$18,$19,$1A,$1B,$FF,$FF ; 4C76
        .byte $1C,$1D,$1E,$1F,$20,$21,$22,$23,$24,$FF ; 4C80
        .byte $25,$26,$27,$28,$29,$2A,$2B,$2C,$2D,$FF ; 4C8A
        .byte $FF,$2E,$2F,$30,$31,$32,$33,$34,$35,$FF ; 4C94
        .byte $FF,$36,$37,$38,$39,$3A,$3B,$3C,$3D,$FF ; 4C9E
        .byte $FF,$3E,$3F,$40,$41,$42,$43,$44,$45,$46 ; 4CA8
        .byte $FF,$47,$48,$49,$4A,$4B,$4C,$4D,$4E,$4F ; 4CB2
        .byte $FF,$50,$51,$52,$53,$54,$55,$56,$57,$58 ; 4CBC
title_block_4:
        .dbyt $1AC8                      ; 4CC6
        .byte $19,$03,$E2                ; 4CC8
        .byte $59,$5A,$5B,$5C,$5D,$5E,$5F,$60,$61,$62,$63,$64,$7D,$7E,$7F,$80,$81,$82,$83,$84,$95,$96,$97,$98,$99 ; 4CCB
        .byte $65,$66,$67,$68,$69,$6A,$6B,$6C,$6D,$6E,$6F,$70,$85,$86,$87,$88,$89,$8A,$8B,$8C,$9A,$9B,$9C,$9D,$9E ; 4CE4
        .byte $71,$72,$73,$74,$75,$76,$77,$78,$79,$7A,$7B,$7C,$8D,$8E,$8F,$90,$91,$92,$93,$94,$9F,$A0,$A1,$A2,$A3 ; 4CFD

; Background address and 4 tile codes per row
title_bg_tbl:
        .byte $30,$96,$E8,$E9,$EA,$FF    ; 4D16
        .byte $30,$B6,$EB,$EC,$ED,$FF    ; 4D1C
        .byte $30,$D6,$EE,$EF,$F0,$FF    ; 4D22
        .byte $30,$F6,$FF,$F1,$F2,$FF    ; 4D28
        .byte $31,$16,$FF,$F3,$F4,$FF    ; 4D2E
        .byte $31,$36,$F5,$F6,$FF,$F7    ; 4D34
        .byte $31,$56,$F8,$F9,$FA,$FF    ; 4D3A
        .byte $31,$76,$FB,$FC,$FF,$FF    ; 4D40
        .byte $31,$96,$FD,$FE,$FF,$FF    ; 4D46

; Low byte of the sprite codes $3xx, 9 per row, $FF = none
title_sprite_tbl:
        .byte $FF,$CA,$CB,$98,$99,$9A,$9B,$FF,$FF ; 4D4C
        .byte $FF,$CE,$CF,$9C,$9D,$9E,$9F,$A0,$FF ; 4D55
        .byte $FF,$D3,$D4,$A1,$A2,$A3,$A4,$A5,$A6 ; 4D5E
        .byte $FF,$C8,$C9,$A7,$A8,$A9,$AA,$AB,$AC ; 4D67
        .byte $FF,$CC,$CD,$AD,$AE,$AF,$B0,$B1,$B2 ; 4D70
        .byte $D0,$D1,$D2,$B3,$B4,$B5,$B6,$B7,$B8 ; 4D79
        .byte $D5,$D6,$D7,$B9,$BA,$BB,$BC,$BD,$BE ; 4D82
        .byte $FF,$FF,$FF,$BF,$C0,$C1,$C2,$C3,$C4 ; 4D8B
        .byte $FF,$FF,$FF,$FF,$FF,$FF,$C5,$C6,$C7 ; 4D94

; 6809 code 4D9D-4DEE, not run: areas_init (code4/bank0.asm), mission_events_run (code0/bank0.asm)
        .byte $D6,$38,$26,$0C,$7F,$0A,$55,$7F,$0B,$02,$7F,$0A,$F1,$7F,$0A,$EC
        .byte $0F,$00,$7F,$0B,$22,$7F,$0A,$BC,$7F,$0A,$EC,$7F,$0A,$FB,$7F,$0B
        .byte $11,$7F,$0B,$14,$7F,$0B,$19,$7F,$0B,$1B,$7F,$0B,$1C,$7F,$0B,$1D
        .byte $7F,$0B,$1E,$7F,$0B,$1F,$7F,$0B,$21,$7F,$0B,$20,$BD,$4E,$56,$39
        .byte $B6,$0B,$03,$84,$C0,$81,$C0,$27,$08,$8E,$4D,$EF,$96,$36,$48,$AD
        .byte $96,$39

mission_events_tbl:
        .dbyt $4DF7                      ; 4DEF  mission0_events
        .dbyt $4E04                      ; 4DF1  mission1_events
        .dbyt $4E0E                      ; 4DF3  mission2_events
        .dbyt $4E18                      ; 4DF5  mission3_events

; 6809 code 4DF7-4EBC, not run: mission0_events (code0/bank0.asm), mission1_events (code0/bank0.asm), mission2_events (code0/bank0.asm),
; mission3_events (code0/bank0.asm), mission3_music (code2/bank0.asm), area_advance (code4/bank0.asm), area_load (code4/bank0.asm), scroll_mode_apply
; (code4/bank0.asm)
        .byte $BD,$50,$6C,$BD,$5B,$1F,$BD,$58,$8F,$BD,$51,$E5,$39,$BD,$50,$71
        .byte $BD,$FE,$33,$BD,$5C,$93,$39,$BD,$50,$76,$BD,$51,$E5,$BD,$54,$B3
        .byte $39,$BD,$50,$7B,$96,$38,$81,$01,$27,$0B,$BD,$5B,$1F,$BD,$58,$8F
        .byte $BD,$FF,$AB,$20,$06,$BD,$54,$B3,$BD,$4E,$33,$39,$B6,$0B,$21,$2B
        .byte $12,$DC,$3C,$10,$83,$19,$60,$25,$0A,$86,$01,$BD,$44,$CD,$86,$80
        .byte $B7,$0B,$21,$39,$7D,$0A,$54,$27,$25,$7F,$0A,$54,$7C,$0A,$55,$8E
        .byte $4F,$BA,$D6,$36,$58,$AE,$85,$86,$05,$F6,$0A,$55,$3D,$30,$8B,$A6
        .byte $80,$B7,$0A,$56,$EC,$81,$FD,$0A,$57,$EC,$81,$FD,$0A,$59,$39,$F6
        .byte $0A,$56,$C1,$00,$26,$08,$CC,$00,$00,$FD,$0A,$42,$20,$37,$F6,$0A
        .byte $56,$C1,$01,$26,$0D,$7D,$0A,$42,$2A,$2B,$CC,$00,$00,$FD,$0A,$42
        .byte $20,$23,$F6,$0A,$56,$C1,$02,$26,$0D,$7D,$0A,$42,$2B,$17,$CC,$00
        .byte $00,$FD,$0A,$42,$20,$0F,$F6,$0A,$56,$C1,$04,$26,$08,$8E,$4E,$BD
        .byte $D6,$36,$58,$AD,$95,$39

scroll_script_tbl:
        .dbyt $4EC5                      ; 4EBD  scroll_script_m0
        .dbyt $4EDA                      ; 4EBF  scroll_script_m1
        .dbyt $4F36                      ; 4EC1  scroll_script_m2
        .dbyt $4F6B                      ; 4EC3  scroll_script_m3

; 6809 code 4EC5-4FB9, not run: scroll_script_m0 (code4/bank0.asm), scroll_script_m1 (code4/bank0.asm), scroll_m1_ride (code4/bank0.asm),
; scroll_script_m2 (code4/bank0.asm), scroll_script_m3 (code4/bank0.asm), scroll_limit (code4/bank0.asm), scroll_limit_right (code4/bank0.asm),
; scroll_limit_left (code4/bank0.asm)
        .byte $FC,$0A,$5F,$10,$83,$05,$00,$24,$08,$CC,$01,$00,$FD,$0A,$42,$20
        .byte $03,$7F,$0A,$56,$39,$CC,$00,$00,$FD,$0A,$42,$FD,$0A,$44,$FC,$0A
        .byte $5F,$10,$83,$08,$00,$24,$08,$CC,$01,$00,$FD,$0A,$42,$20,$41,$B6
        .byte $0B,$02,$2B,$05,$8A,$80,$B7,$0B,$02,$FC,$0A,$62,$10,$83,$02,$70
        .byte $23,$08,$CC,$FF,$00,$FD,$0A,$44,$20,$26,$FC,$0A,$5F,$10,$83,$08
        .byte $00,$25,$1D,$B6,$0E,$1A,$84,$03,$81,$03,$26,$14,$FC,$0A,$62,$10
        .byte $83,$01,$80,$23,$08,$CC,$FF,$00,$FD,$0A,$44,$20,$03,$7F,$0A,$56
        .byte $39,$B6,$0B,$02,$85,$01,$26,$19,$FC,$0A,$5F,$10,$83,$11,$02,$24
        .byte $08,$CC,$01,$00,$FD,$0A,$42,$20,$1C,$B6,$0B,$02,$8A,$01,$B7,$0B
        .byte $02,$FC,$0A,$62,$10,$83,$01,$28,$23,$08,$CC,$FF,$00,$FD,$0A,$44
        .byte $20,$03,$73,$0A,$54,$39,$FC,$0A,$5F,$10,$83,$1A,$05,$23,$08,$CC
        .byte $FE,$00,$FD,$0A,$42,$20,$03,$73,$0A,$54,$39,$F6,$0A,$56,$C1,$01
        .byte $26,$05,$BD,$4F,$A0,$20,$13,$C1,$02,$26,$05,$BD,$4F,$AD,$20,$0A
        .byte $C1,$03,$26,$06,$BD,$4F,$A0,$BD,$4F,$AD,$39,$FC,$0A,$59,$10,$B3
        .byte $0A,$46,$24,$03,$FD,$0A,$46,$39,$FC,$0A,$57,$10,$B3,$0A,$46,$23
        .byte $03,$FD,$0A,$46,$39

; Scroll area records per mission: scroll_mode, scroll_min_x, scroll_max_x (5 bytes). The condition that ends each area is in area_trig_tbl_m0-m3.
area_tbl:
        .dbyt areas_m0                   ; 4FBA
        .dbyt areas_m1                   ; 4FBC
        .dbyt areas_m2                   ; 4FBE
        .dbyt areas_m3                   ; 4FC0

; Mission 0. An unused limit is 0 or $FFFF.
areas_m0:
        .byte $01,$00,$00,$00,$D4        ; 4FC2  0: to the right; ends at cam_x $00D4
        .byte $00,$00,$00,$FF,$FF        ; 4FC7  1: stand still; ends when the enemies are dead
        .byte $01,$00,$D4,$01,$CE        ; 4FCC  2: to the right; ends at $01CE
        .byte $03,$01,$CE,$02,$C8        ; 4FD1  3: free over 250 pixels (conveyor belt); ends when the enemies are dead
        .byte $01,$00,$00,$FF,$FF        ; 4FD6  4: to the right; ends at $0380
        .byte $03,$03,$80,$04,$00        ; 4FDB  5: fight with the boss; the stage end sequence ($AF44) ends it
        .byte $04,$00,$00,$FF,$FF        ; 4FE0  6: scripted way out
        .byte $FF,$00,$00,$FF,$FF        ; 4FE5  7: end of the list, not used
areas_m1:
        .byte $01,$05,$00,$FF,$FF        ; 4FEA  0: to the right; ends at view_x $057C
        .byte $03,$05,$7C,$06,$1E        ; 4FEF  1: free; ends when the enemies are dead
        .byte $03,$05,$7C,$FF,$FF        ; 4FF4  2: free to the right; ends at $0750
        .byte $03,$07,$50,$08,$00        ; 4FF9  3: lift, fight with the boss; the stage end sequence ends it
        .byte $04,$00,$00,$FF,$FF        ; 4FFE  4: scripted, ride on the lift
        .byte $FF,$00,$00,$FF,$FF        ; 5003  5: end of the list, not used
areas_m2:
        .byte $01,$08,$00,$09,$09        ; 5008  0: to the right; ends at view_x $0909
        .byte $00,$00,$00,$FF,$FF        ; 500D  1: stand still at the door; ends when the enemies are dead
        .byte $01,$09,$09,$0B,$10        ; 5012  2: to the right; ends at cam_x $0B10
        .byte $00,$00,$00,$FF,$FF        ; 5017  3: stand still; ends when the enemies are dead
        .byte $01,$00,$00,$0D,$E6        ; 501C  4: to the right; ends at $0DE6
        .byte $03,$0D,$E6,$0E,$29        ; 5021  5: free; ends when the enemies are dead
        .byte $01,$00,$00,$10,$00        ; 5026  6: to the right; ends at $1000
        .byte $03,$10,$00,$10,$22        ; 502B  7: last wave of the first part; the stage end sequence ends it
        .byte $04,$00,$00,$FF,$FF        ; 5030  8: scripted way down
        .byte $01,$00,$00,$12,$00        ; 5035  9: to the right; ends at $1200
        .byte $03,$12,$00,$12,$41        ; 503A  10: ends at $1241, the right limit
        .byte $01,$00,$00,$13,$08        ; 503F  11: to the right; ends at $1308
        .byte $03,$13,$08,$13,$29        ; 5044  12: gate with the boss; ends when the enemies are dead; there is no record 13
areas_m3:
        .byte $01,$00,$00,$18,$DE        ; 5049  0: to the right; ends at view_x $18DE
        .byte $03,$18,$DE,$19,$05        ; 504E  1: free over 39 pixels; ends when the enemies are dead
        .byte $01,$00,$00,$1A,$05        ; 5053  2: to the right; ends at $1A05
        .byte $03,$1A,$05,$FF,$FF        ; 5058  3: hall of the last boss
        .byte $04,$00,$00,$FF,$FF        ; 505D  4: ending with one player: scripted to the left
        .byte $00,$00,$00,$FF,$FF        ; 5062  5: stand still during the ending
        .byte $FF,$00,$00,$FF,$FF        ; 5067  6: end of the list, not used

; 6809 code 506C-5089, not run: area_triggers_m0 (code0/bank0.asm), area_triggers_m1 (code0/bank0.asm), area_triggers_m2 (code0/bank0.asm),
; area_triggers_m3 (code0/bank0.asm), area_trigger_run (code0/bank0.asm)
        .byte $8E,$50,$8A,$20,$0F,$8E,$50,$9A,$20,$0A,$8E,$50,$A4,$20,$05,$8E
        .byte $50,$C0,$20,$00,$BD,$51,$AB,$F6,$0A,$55,$58,$AD,$95,$39

; End condition by area. cam_x is the view position of the last frame, view_x the one of this frame; both have the same value here.
area_trig_tbl_m0:
        .dbyt $50CE                      ; 508A  area_trig_cam_00D4
        .dbyt $50DA                      ; 508C  area_trig_enemies_dead
        .dbyt $50E8                      ; 508E  area_trig_cam_01CE
        .dbyt $50DA                      ; 5090  area_trig_enemies_dead
        .dbyt $50F4                      ; 5092  area_trig_cam_0380
        .dbyt $7C99                      ; 5094  no_event  area 5: nothing, the sequence at the stage end goes on
        .dbyt $7C99                      ; 5096  no_event
        .dbyt $7C99                      ; 5098  no_event
area_trig_tbl_m1:
        .dbyt $5100                      ; 509A  area_trig_view_057C
        .dbyt $50DA                      ; 509C  area_trig_enemies_dead
        .dbyt $510D                      ; 509E  area_trig_view_0750
        .dbyt $7C99                      ; 50A0  no_event  lift and boss
        .dbyt $7C99                      ; 50A2  no_event
area_trig_tbl_m2:
        .dbyt $511A                      ; 50A4  area_trig_view_0909
        .dbyt $50DA                      ; 50A6  area_trig_enemies_dead
        .dbyt $5127                      ; 50A8  area_trig_cam_0B10
        .dbyt $50DA                      ; 50AA  area_trig_enemies_dead
        .dbyt $5133                      ; 50AC  area_trig_cam_0DE6
        .dbyt $50DA                      ; 50AE  area_trig_enemies_dead
        .dbyt $513F                      ; 50B0  area_trig_cam_1000
        .dbyt $514B                      ; 50B2  area_trig_m2_wave_end
        .dbyt $7C99                      ; 50B4  no_event  scripted
        .dbyt $5161                      ; 50B6  area_trig_cam_1200
        .dbyt $516D                      ; 50B8  area_trig_cam_1241
        .dbyt $5179                      ; 50BA  area_trig_cam_1308
        .dbyt $5185                      ; 50BC  area_trig_enemies_dead_same_wave
        .dbyt $7C99                      ; 50BE  no_event  area 13, after the last one
area_trig_tbl_m3:
        .dbyt $5191                      ; 50C0  area_trig_view_18DE
        .dbyt $50DA                      ; 50C2  area_trig_enemies_dead
        .dbyt $519E                      ; 50C4  area_trig_view_1A05
        .dbyt $7C99                      ; 50C6  no_event  hall of the last boss and ending
        .dbyt $7C99                      ; 50C8  no_event
        .dbyt $7C99                      ; 50CA  no_event
        .dbyt $7C99                      ; 50CC  no_event

; 6809 code 50CE-522C, not run: area_trig_cam_00D4 (code5/bank0.asm), area_trig_enemies_dead (code0/bank0.asm), wave_next (code0/bank0.asm),
; area_trig_cam_01CE (code5/bank0.asm), area_trig_cam_0380 (code5/bank0.asm), area_trig_view_057C (code4/bank0.asm), area_trig_view_0750
; (code5/bank0.asm), area_trig_view_0909 (code5/bank0.asm), area_trig_cam_0B10 (code5/bank0.asm), area_trig_cam_0DE6 (code5/bank0.asm),
; area_trig_cam_1000 (code5/bank0.asm), area_trig_m2_wave_end (code5/bank0.asm), area_trig_cam_1200 (code5/bank0.asm), area_trig_cam_1241
; (code5/bank0.asm), area_trig_cam_1308 (code5/bank0.asm), area_trig_enemies_dead_same_wave (code5/bank0.asm), area_trig_view_18DE (code5/bank0.asm),
; area_trig_view_1A05 (code5/bank0.asm), go_sign_check (code0/bank0.asm), door_spawn_run (code0/bank0.asm), door_spawn_init (code5/bank0.asm),
; door_spawn_step_run (code4/bank0.asm)
        .byte $DC,$3C,$10,$83,$00,$D4,$25,$03,$73,$0A,$54,$39,$B6,$09,$EF,$26
        .byte $08,$73,$0A,$54,$0C,$38,$7F,$0B,$1F,$39,$DC,$3C,$10,$83,$01,$CE
        .byte $25,$03,$73,$0A,$54,$39,$DC,$3C,$10,$83,$03,$80,$25,$03,$73,$0A
        .byte $54,$39,$FC,$0A,$5F,$10,$83,$05,$7C,$25,$03,$73,$0A,$54,$39,$FC
        .byte $0A,$5F,$10,$83,$07,$50,$25,$03,$73,$0A,$54,$39,$FC,$0A,$5F,$10
        .byte $83,$09,$09,$25,$03,$73,$0A,$54,$39,$DC,$3C,$10,$83,$0B,$10,$25
        .byte $03,$73,$0A,$54,$39,$DC,$3C,$10,$83,$0D,$E6,$25,$F7,$73,$0A,$54
        .byte $39,$DC,$3C,$10,$83,$10,$00,$25,$EB,$73,$0A,$54,$39,$7D,$09,$EF
        .byte $26,$10,$7D,$09,$F2,$2B,$0B,$BD,$50,$E2,$B6,$09,$F2,$8A,$80,$B7
        .byte $09,$F2,$39,$DC,$3C,$10,$83,$12,$00,$25,$03,$73,$0A,$54,$39,$DC
        .byte $3C,$10,$83,$12,$41,$25,$03,$73,$0A,$54,$39,$DC,$3C,$10,$83,$13
        .byte $08,$25,$03,$73,$0A,$54,$39,$B6,$09,$EF,$26,$06,$73,$0A,$54,$7F
        .byte $0B,$1F,$39,$FC,$0A,$5F,$10,$83,$18,$DE,$25,$03,$73,$0A,$54,$39
        .byte $FC,$0A,$5F,$10,$83,$1A,$05,$25,$03,$73,$0A,$54,$39,$B6,$09,$F2
        .byte $2B,$34,$96,$36,$D6,$38,$10,$83,$03,$01,$24,$2A,$10,$83,$00,$02
        .byte $27,$24,$10,$83,$01,$01,$27,$1E,$10,$83,$02,$03,$27,$18,$10,$83
        .byte $02,$04,$27,$12,$7D,$0B,$1F,$26,$0D,$7D,$09,$EF,$26,$08,$7C,$0B
        .byte $1F,$86,$01,$B7,$0E,$3F,$39,$B6,$0A,$FB,$85,$01,$26,$24,$85,$80
        .byte $26,$03,$BD,$52,$11,$8E,$54,$0B,$96,$36,$48,$AE,$86,$DC,$3C,$10
        .byte $A3,$02,$24,$0E,$C3,$00,$C0,$10,$A3,$84,$25,$06,$BD,$52,$23,$BD
        .byte $53,$B0,$39,$7F,$0A,$FC,$7F,$0A,$FD,$7F,$0B,$0F,$7F,$0B,$10,$86
        .byte $80,$B7,$0A,$FB,$39,$8E,$52,$2D,$F6,$0A,$FC,$58,$AD,$95,$39

door_spawn_tbl:
        .dbyt $5237                      ; 522D  door_step_open
        .dbyt $5340                      ; 522F  door_step_release
        .dbyt $537B                      ; 5231  door_step_close
        .dbyt $538F                      ; 5233  door_step_wait_closed
        .dbyt $539F                      ; 5235  door_step_end

; 6809 code 5237-5303, not run: door_step_open (code4/bank0.asm), door_enemies_create (code4/bank0.asm)
        .byte $B6,$0A,$FD,$26,$18,$BD,$52,$58,$24,$16,$86,$80,$D6,$36,$27,$02
        .byte $8A,$01,$B7,$0E,$17,$7C,$0A,$FC,$7F,$0A,$FD,$20,$03,$7A,$0A,$FD
        .byte $39,$32,$78,$7F,$0B,$0F,$10,$8E,$53,$04,$BD,$45,$B1,$84,$07,$C6
        .byte $03,$3D,$31,$AB,$10,$AF,$E4,$10,$8E,$53,$1C,$96,$36,$27,$04,$10
        .byte $8E,$53,$2E,$10,$AF,$62,$86,$01,$A7,$64,$8E,$04,$5E,$6D,$84,$2A
        .byte $0A,$30,$88,$55,$8C,$07,$06,$26,$F4,$20,$64,$86,$81,$A7,$84,$BD
        .byte $63,$50,$6F,$88,$45,$10,$AE,$E4,$A6,$A0,$A7,$01,$BD,$64,$80,$80
        .byte $02,$A7,$88,$17,$10,$AF,$E4,$86,$57,$A7,$88,$1B,$10,$AE,$62,$EC
        .byte $A1,$ED,$04,$EC,$A1,$ED,$06,$EC,$A1,$ED,$08,$10,$AF,$62,$A6,$01
        .byte $BD,$64,$19,$E7,$88,$1F,$B6,$0B,$0F,$26,$0C,$A6,$88,$17,$81,$08
        .byte $26,$05,$86,$07,$BD,$63,$94,$B6,$0B,$0F,$48,$10,$8E,$0B,$06,$31
        .byte $A6,$AF,$A4,$7C,$09,$EF,$7C,$0B,$0F,$6A,$64,$A6,$64,$26,$8E,$B6
        .byte $0B,$0F,$27,$04,$1A,$01,$20,$02,$1C,$FE,$32,$68,$39

; 8 rows of three enemy types, chosen at random. The door uses the first type of a row only, the lift ($5D0B) all three.
door_type_tbl:
        .byte $0A,$09,$08                ; 5304
        .byte $0A,$09,$08                ; 5307
        .byte $0A,$08,$09                ; 530A
        .byte $0A,$08,$09                ; 530D
        .byte $0A,$0A,$09                ; 5310
        .byte $0A,$0A,$09                ; 5313
        .byte $0A,$0A,$08                ; 5316
        .byte $0A,$09,$09                ; 5319

; X, Y, Z start positions for mission 0; only the first one is used
door_pos_tbl_m0:
        .dbyt $0238,$0140,$0100          ; 531C
        .dbyt $023B,$0140,$0100          ; 5322
        .dbyt $0235,$0140,$0100          ; 5328

; X, Y, Z start positions for mission 2; only the first one is used
door_pos_tbl_m2:
        .dbyt $09B8,$00E0,$0100          ; 532E
        .dbyt $09BB,$00E0,$0100          ; 5334
        .dbyt $09B5,$00E0,$0100          ; 533A

; 6809 code 5340-540A, not run: door_step_release (code4/bank0.asm), door_step_close (code4/bank0.asm), door_step_wait_closed (code4/bank0.asm),
; door_step_end (code4/bank0.asm), door_tiles_draw (code5/bank0.asm)
        .byte $B6,$0E,$18,$85,$01,$27,$33,$B6,$0A,$FD,$26,$21,$8E,$0B,$06,$B6
        .byte $0B,$10,$48,$AE,$86,$A6,$84,$8A,$40,$A7,$84,$7C,$0B,$10,$B6,$0B
        .byte $10,$B1,$0B,$0F,$27,$0C,$86,$20,$B7,$0A,$FD,$20,$0D,$7A,$0A,$FD
        .byte $20,$08,$7C,$0A,$FC,$86,$80,$B7,$0A,$FD,$39,$7A,$0A,$FD,$26,$0E
        .byte $86,$40,$D6,$36,$27,$02,$8A,$01,$B7,$0E,$17,$7C,$0A,$FC,$39,$B6
        .byte $0E,$18,$85,$01,$26,$08,$86,$FF,$B7,$0A,$FD,$7C,$0A,$FC,$39,$7A
        .byte $0A,$FD,$26,$0B,$7F,$0A,$FC,$B6,$0A,$FB,$8A,$01,$B7,$0A,$FB,$39
        .byte $32,$79,$96,$51,$84,$03,$26,$50,$8E,$54,$0B,$96,$36,$48,$AE,$86
        .byte $EC,$84,$ED,$E4,$EC,$04,$ED,$62,$6F,$66,$A6,$66,$48,$10,$8E,$54
        .byte $1F,$31,$A6,$4F,$E6,$A0,$E3,$E4,$1F,$01,$4F,$E6,$A0,$E3,$62,$1F
        .byte $02,$BD,$FE,$30,$ED,$64,$10,$8E,$54,$3D,$96,$36,$48,$10,$AE,$A6
        .byte $B6,$0A,$FC,$48,$10,$AE,$A6,$A6,$66,$48,$EC,$A6,$AE,$64,$ED,$84
        .byte $6C,$66,$A6,$66,$81,$0F,$26,$C2,$32,$67,$39

; Door by mission; missions 1 and 3 have none, their entries are not used
door_place_tbl:
        .dbyt door_place_a               ; 540B
        .dbyt door_place_a               ; 540D
        .dbyt door_place_b               ; 540F
        .dbyt door_place_b               ; 5411

; Left edge X, X where it is out of the view, bottom Y
door_place_a:
        .dbyt $0220,$0250,$0240          ; 5413
door_place_b:
        .dbyt $09A0,$09D0,$01E0          ; 5419

; X and Y offset of the 15 tiles in pixels, top row first
door_cell_tbl:
        .byte $00,$40,$10,$40,$20,$40    ; 541F
        .byte $00,$30,$10,$30,$20,$30    ; 5425
        .byte $00,$20,$10,$20,$20,$20    ; 542B
        .byte $00,$10,$10,$10,$20,$10    ; 5431
        .byte $00,$00,$10,$00,$20,$00    ; 5437

; Tiles by mission; again only missions 0 and 2 count
door_tiles_tbl:
        .dbyt door_tiles_a               ; 543D
        .dbyt door_tiles_a               ; 543F
        .dbyt door_tiles_b               ; 5441
        .dbyt door_tiles_b               ; 5443

; Tile set per door step
door_tiles_a:
        .dbyt door_closed_a              ; 5445  step 0: closed
        .dbyt door_open                  ; 5447  steps 1-3: open
        .dbyt door_open                  ; 5449
        .dbyt door_open                  ; 544B
        .dbyt door_closed_a              ; 544D  step 4: closed
door_tiles_b:
        .dbyt door_closed_b              ; 544F
        .dbyt door_open                  ; 5451
        .dbyt door_open                  ; 5453
        .dbyt door_open                  ; 5455
        .dbyt door_closed_b              ; 5457

; Tiles of the closed door of mission 0
door_closed_a:
        .dbyt $0011,$0012,$0013          ; 5459
        .dbyt $0014,$0015,$0016          ; 545F
        .dbyt $0017,$0018,$0019          ; 5465
        .dbyt $001A,$001B,$001C          ; 546B
        .dbyt $001D,$001E,$001F          ; 5471

; Tiles of the closed door of mission 2: the same picture with colour 1
door_closed_b:
        .dbyt $0811,$0812,$0813          ; 5477
        .dbyt $0814,$0815,$0816          ; 547D
        .dbyt $0817,$0818,$0819          ; 5483
        .dbyt $081A,$081B,$081C          ; 5489
        .dbyt $081D,$081E,$081F          ; 548F

; Open door: tile 0 everywhere, the door item of bank 5 is seen in its place
door_open:
        .dbyt $0000,$0000,$0000          ; 5495
        .dbyt $0000,$0000,$0000          ; 549B
        .dbyt $0000,$0000,$0000          ; 54A1
        .dbyt $0000,$0000,$0000          ; 54A7
        .dbyt $0000,$0000,$0000          ; 54AD

; 6809 code 54B3-5537, not run: gate_run (code0/bank0.asm), gate_boss_run (code4/bank0.asm), gate_init (code4/bank0.asm)
        .byte $FC,$0B,$04,$10,$83,$02,$04,$27,$15,$10,$83,$03,$01,$27,$0F,$96
        .byte $36,$D6,$38,$10,$83,$03,$01,$27,$05,$B6,$0E,$2D,$27,$09,$BD,$54
        .byte $DB,$BD,$56,$14,$BD,$56,$7B,$39,$B6,$0A,$F1,$2B,$1A,$FC,$0B,$04
        .byte $10,$83,$03,$01,$27,$0E,$10,$83,$02,$04,$27,$08,$10,$83,$03,$02
        .byte $27,$02,$20,$12,$BD,$55,$0A,$96,$36,$81,$03,$24,$09,$BD,$55,$3E
        .byte $BD,$55,$73,$BD,$56,$14,$39,$7F,$0A,$EC,$7F,$0A,$ED,$7F,$0A,$EE
        .byte $7F,$0A,$F2,$8E,$56,$EC,$F6,$0B,$04,$10,$8E,$55,$38,$E6,$A5,$58
        .byte $AE,$85,$BF,$0A,$EF,$F6,$0B,$04,$C1,$02,$26,$03,$7C,$09,$EF,$86
        .byte $80,$B7,$0A,$F1,$39

; Entry of gate_tbl by mission; only the entries 2 and 3 are used, the table has room for 6 missions
gate_index_tbl:
        .byte $02,$02,$02,$03,$03,$03    ; 5538

; 6809 code 553E-5581, not run: gate_boss_trigger (code4/bank0.asm), gate_boss_step_run (code4/bank0.asm)
        .byte $B6,$0A,$F1,$85,$40,$26,$2D,$96,$36,$81,$02,$26,$19,$CC,$13,$00
        .byte $10,$93,$3C,$24,$1F,$B6,$09,$EF,$81,$07,$22,$18,$86,$03,$BD,$44
        .byte $CD,$86,$80,$B7,$0A,$EC,$7F,$0A,$ED,$7F,$0A,$F2,$B6,$0A,$F1,$8A
        .byte $40,$B7,$0A,$F1,$39,$B6,$0A,$F1,$2A,$09,$B6,$0A,$F2,$48,$8E,$55
        .byte $82,$AD,$96,$39

gate_boss_tbl:
        .dbyt $5588                      ; 5582  gate_boss_enter
        .dbyt $559B                      ; 5584  gate_boss_wait  close the gate behind him
        .dbyt $55B1                      ; 5586  gate_boss_end  wait until it is closed

; 6809 code 5588-560C, not run: gate_boss_enter (code4/bank0.asm), gate_boss_wait (code4/bank0.asm), gate_boss_end (code4/bank0.asm), boss_create
; (code4/bank0.asm)
        .byte $B6,$0A,$EC,$85,$01,$27,$0B,$BD,$55,$C1,$24,$06,$7C,$0A,$F2,$7F
        .byte $0A,$ED,$39,$7C,$0A,$ED,$B6,$0A,$ED,$81,$80,$25,$0B,$B6,$0A,$EC
        .byte $8A,$80,$B7,$0A,$EC,$7C,$0A,$F2,$39,$B6,$0A,$EC,$85,$01,$26,$08
        .byte $B6,$0A,$F1,$8A,$01,$B7,$0A,$F1,$39,$34,$30,$8E,$07,$06,$6D,$84
        .byte $2A,$04,$1C,$FE,$20,$3D,$10,$8E,$56,$0D,$BD,$63,$50,$6F,$88,$45
        .byte $86,$C1,$A7,$84,$86,$57,$A7,$88,$1B,$A6,$A0,$A7,$01,$BD,$64,$80
        .byte $80,$02,$A7,$88,$17,$EC,$A1,$ED,$04,$EC,$A1,$ED,$06,$EC,$A1,$ED
        .byte $08,$A6,$01,$BD,$64,$19,$E7,$88,$1F,$A6,$88,$17,$8A,$80,$A7,$88
        .byte $17,$1A,$01,$35,$B0

; Type 7, then X $13C8, Y $0138, Z $0130 (inside the gate)
gate_boss_pos:
        .byte $07,$13,$C8,$01,$38,$01,$30 ; 560D

; 6809 code 5614-56EB, not run: gate_animate (code4/bank0.asm), gate_in_view (code4/bank0.asm), gate_anim_reset (code4/bank0.asm), gate_anim_step
; (code4/bank0.asm), gate_draw (code4/bank0.asm)
        .byte $B6,$0A,$EC,$85,$40,$26,$14,$85,$80,$27,$13,$B6,$0A,$EC,$8A,$40
        .byte $B7,$0A,$EC,$BD,$56,$4C,$BD,$56,$33,$24,$03,$BD,$56,$53,$39,$BE
        .byte $0A,$EF,$DC,$3C,$10,$A3,$04,$24,$0C,$C3,$01,$00,$10,$A3,$84,$25
        .byte $04,$1A,$01,$20,$02,$1C,$FE,$39,$7F,$0A,$EE,$7F,$0A,$ED,$39,$7C
        .byte $0A,$ED,$B6,$0A,$ED,$BE,$0A,$EF,$A1,$06,$25,$1A,$7F,$0A,$ED,$7C
        .byte $0A,$EE,$B6,$0A,$EE,$A1,$07,$25,$0D,$B6,$0A,$EC,$88,$01,$84,$01
        .byte $B7,$0A,$EC,$7F,$0A,$EE,$39,$32,$71,$96,$51,$84,$03,$26,$66,$BD
        .byte $56,$33,$24,$61,$BE,$0A,$EF,$B6,$0A,$EE,$F6,$0A,$EC,$C5,$01,$27
        .byte $03,$43,$AB,$07,$A7,$E4,$48,$8B,$0B,$10,$AE,$86,$10,$AF,$61,$10
        .byte $AE,$09,$10,$AF,$63,$6F,$65,$A6,$08,$A7,$66,$EC,$84,$ED,$67,$EC
        .byte $02,$ED,$69,$AE,$63,$4F,$E6,$84,$C4,$F0,$E3,$67,$ED,$6B,$4F,$E6
        .byte $80,$58,$58,$58,$58,$E3,$69,$ED,$6D,$AF,$63,$AE,$6B,$10,$AE,$6D
        .byte $BD,$FE,$30,$1F,$02,$AE,$61,$EC,$81,$AF,$61,$ED,$A4,$6C,$65,$A6
        .byte $65,$A1,$66,$26,$CE,$32,$6F,$39

; By gate_index_tbl: gate of mission 2 (three times), gate of mission 3
gate_tbl:
        .dbyt gate_a                     ; 56EC
        .dbyt gate_a                     ; 56EE
        .dbyt gate_a                     ; 56F0
        .dbyt gate_b                     ; 56F2

; Gate of mission 2: left X, bottom Y, right X; ticks per frame, frames, tiles; list of cell offsets, then the frames
gate_a:
        .dbyt $13A0,$0270,$13F0          ; 56F4
        .byte $10,$04,$1E                ; 56FA  16 ticks, 4 frames, 30 tiles
        .dbyt gate_a_cells               ; 56FD  cell offsets
        .dbyt gate_a_frame0              ; 56FF  frames, closed to open
        .dbyt gate_a_frame1              ; 5701
        .dbyt gate_a_frame2              ; 5703
        .dbyt gate_a_frame3              ; 5705

; Gate of mission 3, behind the last boss; same format
gate_b:
        .dbyt $1AC0,$01B0,$1AF0          ; 5707
        .byte $10,$03,$0F                ; 570D  16 ticks, 3 frames, 15 tiles
        .dbyt gate_b_cells               ; 5710  cell offsets
        .dbyt gate_b_frame0              ; 5712  frames, closed to open
        .dbyt gate_b_frame1              ; 5714
        .dbyt gate_b_frame2              ; 5716

; Cell offsets, high nibble X, low nibble Y in tiles; 5 x 6 tiles, top row first
gate_a_cells:
        .byte $05,$15,$25,$35,$45        ; 5718
        .byte $04,$14,$24,$34,$44        ; 571D
        .byte $03,$13,$23,$33,$43        ; 5722
        .byte $02,$12,$22,$32,$42        ; 5727
        .byte $01,$11,$21,$31,$41        ; 572C
        .byte $00,$10,$20,$30,$40        ; 5731

; 3 x 5 tiles, top row first
gate_b_cells:
        .byte $04,$14,$24                ; 5736
        .byte $03,$13,$23                ; 5739
        .byte $02,$12,$22                ; 573C
        .byte $01,$11,$21                ; 573F
        .byte $00,$10,$20                ; 5742

; Tile words of the gate frames, in the order of gate_a_cells. Frame 0: closed. gate_b continues at $5835
gate_a_frame0:
        .dbyt $3770,$3771,$3772,$3773,$3774 ; 5745
        .dbyt $3775,$3776,$3777,$3778,$3779 ; 574F
        .dbyt $377A,$377B,$377C,$377D,$377E ; 5759
        .dbyt $377F,$3780,$3781,$3782,$3783 ; 5763
        .dbyt $3784,$3785,$3786,$3787,$3788 ; 576D
        .dbyt $3789,$378A,$378B,$378C,$378D ; 5777

; Frame 1: one third open; b6 of the high byte mirrors the tile for the right half
gate_a_frame1:
        .dbyt $378E,$378F,$37AC,$778F,$778E ; 5781
        .dbyt $3793,$3794,$37AC,$7794,$7793 ; 578B
        .dbyt $3798,$3799,$37AC,$7799,$7798 ; 5795
        .dbyt $379D,$379E,$37AC,$779E,$779D ; 579F
        .dbyt $37A2,$37A3,$37AC,$77A3,$77A2 ; 57A9
        .dbyt $37A7,$37A8,$37AC,$77A8,$77A7 ; 57B3

; Frame 2: two thirds open
gate_a_frame2:
        .dbyt $3790,$3791,$37AC,$7791,$7790 ; 57BD
        .dbyt $3795,$3796,$37AC,$7796,$7795 ; 57C7
        .dbyt $379A,$379B,$37AC,$779B,$779A ; 57D1
        .dbyt $379F,$37A0,$37AC,$77A0,$779F ; 57DB
        .dbyt $37A4,$37A5,$37AC,$77A5,$77A4 ; 57E5
        .dbyt $37A9,$37AA,$37AC,$77AA,$77A9 ; 57EF

; Frame 3: open, only the edges are left
gate_a_frame3:
        .dbyt $3792,$3700,$3700,$3700,$7792 ; 57F9
        .dbyt $3797,$3700,$3700,$3700,$7797 ; 5803
        .dbyt $379C,$3700,$3700,$3700,$779C ; 580D
        .dbyt $37A1,$3700,$3700,$3700,$77A1 ; 5817
        .dbyt $37A6,$3700,$3700,$3700,$77A6 ; 5821
        .dbyt $37AB,$3700,$3700,$3700,$77AB ; 582B

; Background tiles of gate_b (b0:5707), 3 frames of 15 tiles.
gate_b_frame0:
        .dbyt $57D8,$17D7,$17D8          ; 5835
        .dbyt $57DB,$17DA,$17DB          ; 583B
        .dbyt $57DE,$17DD,$17DE          ; 5841
        .dbyt $57E1,$17E0,$17E1          ; 5847
        .dbyt $57E4,$17E3,$17E4          ; 584D
gate_b_frame1:
        .dbyt $57D9,$17E5,$17D9          ; 5853
        .dbyt $57DC,$17E5,$17DC          ; 5859
        .dbyt $57DF,$17E5,$17DF          ; 585F
        .dbyt $57E2,$17E5,$17E2          ; 5865
        .dbyt $57E6,$17E5,$17E6          ; 586B
gate_b_frame2:
        .dbyt $17E5,$17E5,$17E5          ; 5871
        .dbyt $17E5,$17E5,$17E5          ; 5877
        .dbyt $17E5,$17E5,$17E5          ; 587D
        .dbyt $17E5,$17E5,$17E5          ; 5883
        .dbyt $17E5,$17E5,$17E5          ; 5889

; 6809 code 588F-5983, not run: wall_event (code0/bank0.asm), wall_event_m0 (code4/bank0.asm), wall_player_near (code4/bank0.asm), wall_break_start
; (code4/bank0.asm)
        .byte $B6,$0B,$19,$2B,$2C,$96,$36,$D6,$38,$10,$83,$00,$01,$27,$08,$10
        .byte $83,$03,$00,$27,$0C,$20,$43,$B6,$09,$EF,$8B,$01,$B7,$09,$EF,$20
        .byte $08,$B6,$09,$EF,$8B,$02,$B7,$09,$EF,$B6,$0B,$19,$8A,$80,$B7,$0B
        .byte $19,$96,$36,$81,$00,$26,$19,$B6,$0E,$15,$85,$02,$26,$1C,$B6,$0E
        .byte $14,$84,$41,$81,$41,$27,$13,$86,$01,$97,$00,$BD,$58,$EA,$20,$0A
        .byte $81,$03,$26,$06,$BD,$59,$DD,$BD,$5A,$47,$39,$10,$8E,$59,$95,$8E
        .byte $03,$A2,$BD,$59,$07,$24,$05,$BD,$59,$35,$20,$0B,$8E,$04,$00,$BD
        .byte $59,$07,$24,$03,$BD,$59,$35,$39,$34,$10,$EC,$04,$A3,$A4,$2A,$05
        .byte $43,$53,$C3,$00,$01,$10,$83,$00,$28,$24,$17,$8E,$04,$5E,$6D,$84
        .byte $2A,$0A,$30,$88,$55,$8C,$07,$06,$26,$F4,$20,$06,$9F,$01,$1A,$01
        .byte $20,$02,$1C,$FE,$35,$90,$34,$30,$8E,$0E,$13,$96,$00,$30,$86,$84
        .byte $01,$8A,$80,$A7,$84,$8E,$0A,$98,$10,$8E,$59,$84,$96,$00,$27,$07
        .byte $8E,$0A,$9E,$10,$8E,$59,$88,$A6,$84,$2B,$0A,$34,$30,$10,$AE,$22
        .byte $BD,$59,$9E,$35,$30,$86,$80,$A7,$84,$6F,$01,$A6,$A4,$A7,$02,$A6
        .byte $21,$A7,$03,$81,$01,$23,$06,$A6,$84,$8A,$20,$A7,$84,$10,$AE,$22
        .byte $10,$AF,$04,$35,$B0

; For wall_rec: 0, count, pointer to the start position of the enemy (x, y, z).
wall_rec_init1:
        .byte $00,$01                    ; 5984
        .dbyt wall0_enemy_pos            ; 5986  wall 0 is never requested, so this enemy never appears
wall_rec_init2:
        .byte $00,$01                    ; 5988
        .dbyt wall1_enemy_pos            ; 598A
wall0_enemy_pos:
        .dbyt $0258,$014C,$0170          ; 598C  x, y, z of the enemy
        .byte $00,$00,$00                ; 5992  not used
wall1_enemy_pos:
        .dbyt $02E8,$0140,$0100          ; 5995  x also serves as the place where the player starts the break
        .byte $00,$00,$00                ; 599B  not used

; 6809 code 599E-5A16, not run: wall_enemy_create (code4/bank0.asm), walls_pick_m3 (code0/bank0.asm)
        .byte $9E,$01,$86,$C1,$A7,$84,$86,$04,$D6,$36,$27,$02,$86,$07,$A7,$01
        .byte $80,$02,$A7,$88,$17,$86,$17,$A7,$88,$1B,$86,$00,$A7,$03,$EC,$A1
        .byte $ED,$04,$EC,$A1,$ED,$06,$EC,$A1,$ED,$08,$6F,$0A,$6F,$0B,$6F,$0C
        .byte $A6,$01,$BD,$64,$19,$E7,$88,$1F,$BD,$63,$50,$6F,$88,$45,$39,$B6
        .byte $0A,$95,$2B,$34,$DC,$3C,$10,$83,$18,$C0,$25,$2C,$BD,$45,$B1,$84
        .byte $1F,$8E,$5A,$27,$A6,$86,$8E,$5A,$17,$48,$30,$86,$A6,$80,$B7,$0E
        .byte $13,$86,$00,$B7,$0A,$96,$E6,$84,$F7,$0E,$14,$C6,$80,$F7,$0A,$97
        .byte $B6,$0A,$95,$8A,$80,$B7,$0A,$95,$39

; Pairs of walls: first to break, second to break.
wall_pairs:
        .byte $03,$02                    ; 5A17  pair 0, chosen in 5 of 32 cases
        .byte $04,$02                    ; 5A19  pair 1, 7 of 32
        .byte $05,$02                    ; 5A1B  pair 2, 5 of 32
        .byte $03,$04                    ; 5A1D  pair 3, 1 of 32
        .byte $04,$03                    ; 5A1F  pair 4, 4 of 32
        .byte $03,$05                    ; 5A21  pair 5, 3 of 32
        .byte $02,$04                    ; 5A23  pair 6, 2 of 32
        .byte $05,$03                    ; 5A25  pair 7, 5 of 32

; Pair number by random value 0-31.
wall_pair_weights:
        .byte $00,$00,$00,$00,$00,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02 ; 5A27
        .byte $02,$03,$04,$04,$04,$04,$05,$05,$05,$06,$06,$07,$07,$07,$07,$07 ; 5A37

; 6809 code 5A47-5A8A, not run: walls_run_m3 (code0/bank0.asm)
        .byte $B6,$0A,$95,$2A,$3E,$B6,$0E,$13,$84,$07,$8E,$5A,$8B,$A6,$86,$34
        .byte $02,$B6,$0E,$15,$A5,$E0,$26,$0C,$B6,$0E,$13,$85,$C0,$26,$05,$0F
        .byte $00,$BD,$5A,$91,$B6,$0E,$14,$84,$07,$8E,$5A,$8B,$A6,$86,$34,$02
        .byte $B6,$0E,$15,$A5,$E0,$26,$0C,$B6,$0E,$14,$85,$C0,$26,$05,$86,$01
        .byte $BD,$5A,$BB,$39

; Bit in wall_broken by wall number 0-5. Walls 0 and 1 are not looked up here; bank 5 has its own table at b5:5E1D.
wall_bits:
        .byte $00,$00,$01,$02,$04,$08    ; 5A8B

; 6809 code 5A91-5AFA, not run: wall_start_1 (code4/bank0.asm), wall_start_2 (code4/bank0.asm), enemy_find_free (code4/bank0.asm)
        .byte $B6,$0A,$96,$26,$21,$BD,$5A,$E5,$24,$1F,$9F,$01,$10,$8E,$5A,$FB
        .byte $B6,$0E,$13,$84,$07,$48,$10,$AE,$A6,$BD,$59,$9E,$B6,$0E,$13,$8A
        .byte $80,$B7,$0E,$13,$20,$03,$7A,$0A,$96,$39,$B6,$0A,$97,$26,$21,$BD
        .byte $5A,$E5,$24,$1F,$9F,$01,$10,$8E,$5A,$FB,$B6,$0E,$14,$84,$07,$48
        .byte $10,$AE,$A6,$BD,$59,$9E,$B6,$0E,$14,$8A,$80,$B7,$0E,$14,$20,$03
        .byte $7A,$0A,$97,$39,$8E,$04,$5E,$6D,$84,$2A,$0C,$30,$88,$55,$8C,$07
        .byte $06,$26,$F4,$1C,$FE,$20,$02,$1A,$01,$39

; Start position (x, y, z) by wall number. 0-2 share one entry.
wall_enemy_pos_tbl:
        .dbyt wall2_enemy_pos            ; 5AFB
        .dbyt wall2_enemy_pos            ; 5AFD
        .dbyt wall2_enemy_pos            ; 5AFF
        .dbyt wall3_enemy_pos            ; 5B01
        .dbyt wall4_enemy_pos            ; 5B03
        .dbyt wall5_enemy_pos            ; 5B05
wall2_enemy_pos:
        .dbyt $1938,$0058,$0100          ; 5B07
wall3_enemy_pos:
        .dbyt $1968,$0058,$0100          ; 5B0D
wall4_enemy_pos:
        .dbyt $1998,$0058,$0100          ; 5B13
wall5_enemy_pos:
        .dbyt $19C8,$0058,$0100          ; 5B19

; 6809 code 5B1F-5B6E, not run: wall_holes_draw (code0/bank0.asm)
        .byte $7F,$0A,$92,$86,$01,$B7,$0A,$93,$B6,$0E,$15,$B4,$0A,$93,$27,$0F
        .byte $0D,$36,$27,$0B,$B6,$0A,$92,$8B,$02,$B7,$0A,$92,$BD,$5B,$73,$78
        .byte $0A,$93,$7C,$0A,$92,$8E,$5B,$6F,$96,$36,$A6,$86,$B1,$0A,$92,$26
        .byte $D7,$B6,$0E,$13,$85,$40,$27,$08,$84,$0F,$B7,$0A,$92,$BD,$5B,$73
        .byte $B6,$0E,$14,$85,$40,$27,$08,$84,$0F,$B7,$0A,$92,$BD,$5B,$73,$39

; End value of the loop by mission; the routine is not called in missions 1 and 2.
wall_count_tbl:
        .byte $02,$00,$00,$04            ; 5B6F

; 6809 code 5B73-5BEA, not run: wall_hole_draw (code4/bank0.asm)
        .byte $32,$7A,$96,$51,$84,$07,$26,$6D,$8E,$5B,$EB,$B6,$0A,$92,$48,$AE
        .byte $86,$7F,$0A,$94,$DC,$3C,$C3,$01,$00,$10,$A3,$84,$25,$08,$B6,$0A
        .byte $94,$8A,$40,$B7,$0A,$94,$EC,$02,$10,$93,$3C,$25,$08,$B6,$0A,$94
        .byte $8A,$20,$B7,$0A,$94,$B6,$0A,$94,$88,$60,$26,$39,$A6,$06,$97,$00
        .byte $10,$AE,$07,$96,$00,$48,$31,$A6,$4F,$E6,$A4,$E3,$84,$ED,$E4,$4F
        .byte $E6,$21,$E3,$04,$ED,$62,$36,$30,$AE,$E4,$10,$AE,$62,$BD,$FE,$30
        .byte $ED,$64,$37,$30,$10,$AE,$09,$96,$00,$48,$EC,$A6,$10,$AE,$64,$ED
        .byte $A4,$0A,$00,$2A,$CB,$32,$66,$39

; By wall number 0-5.
wall_hole_tbl:
        .dbyt wall_hole_0                ; 5BEB
        .dbyt wall_hole_1                ; 5BED
        .dbyt wall_hole_2                ; 5BEF
        .dbyt wall_hole_3                ; 5BF1
        .dbyt wall_hole_4                ; 5BF3
        .dbyt wall_hole_5                ; 5BF5

; Hole record: x range (left, right), y of the lowest row, number of tiles - 1, pointer to the tile offsets, pointer to the tile words.
wall_hole_0:
        .dbyt $0240,$0270,$02C0          ; 5BF7  wall 0, mission 0: never broken
        .byte $0E                        ; 5BFD
        .dbyt hole_offsets               ; 5BFE
        .dbyt hole_tiles_m0              ; 5C00
wall_hole_1:
        .dbyt $02D0,$0300,$0240          ; 5C02  wall 1, mission 0
        .byte $0E                        ; 5C08
        .dbyt hole_offsets               ; 5C09
        .dbyt hole_tiles_m0              ; 5C0B
wall_hole_2:
        .dbyt $1920,$1950,$0160          ; 5C0D  walls 2-5, mission 3: 48 pixels each, side by side
        .byte $0E                        ; 5C13
        .dbyt hole_offsets               ; 5C14
        .dbyt hole_tiles_m3              ; 5C16
wall_hole_3:
        .dbyt $1950,$1980,$0160          ; 5C18
        .byte $0E                        ; 5C1E
        .dbyt hole_offsets               ; 5C1F
        .dbyt hole_tiles_m3              ; 5C21
wall_hole_4:
        .dbyt $1980,$19B0,$0160          ; 5C23
        .byte $0E                        ; 5C29
        .dbyt hole_offsets               ; 5C2A
        .dbyt hole_tiles_m3              ; 5C2C
wall_hole_5:
        .dbyt $19B0,$19E0,$0160          ; 5C2E
        .byte $0E                        ; 5C34
        .dbyt hole_offsets               ; 5C35
        .dbyt hole_tiles_m3              ; 5C37

; x and y offset of 15 tiles of 16 x 16 pixels, 3 per row, top row first.
hole_offsets:
        .byte $00,$40,$10,$40,$20,$40    ; 5C39
        .byte $00,$30,$10,$30,$20,$30    ; 5C3F
        .byte $00,$20,$10,$20,$20,$20    ; 5C45
        .byte $00,$10,$10,$10,$20,$10    ; 5C4B
        .byte $00,$00,$10,$00,$20,$00    ; 5C51

; Tile words of the hole in mission 0; 0 = black tile.
hole_tiles_m0:
        .dbyt $27C9,$27CA,$27CB          ; 5C57
        .dbyt $27CC,$0000,$27CD          ; 5C5D
        .dbyt $27CE,$0000,$27CF          ; 5C63
        .dbyt $27D0,$0000,$27D1          ; 5C69
        .dbyt $27D4,$27D5,$27D6          ; 5C6F

; Tile words of the hole in mission 3.
hole_tiles_m3:
        .dbyt $03DB,$03DC,$03DD          ; 5C75
        .dbyt $03DE,$03DF,$03E0          ; 5C7B
        .dbyt $03E1,$03E2,$03E3          ; 5C81
        .dbyt $03E4,$03E5,$03E6          ; 5C87
        .dbyt $03E7,$03E8,$03E9          ; 5C8D

; 6809 code 5C93-5CC6, not run: lift_event (code4/bank0.asm), lift_event_init (code4/bank0.asm), lift_event_run (code4/bank0.asm)
        .byte $B6,$0A,$EC,$85,$04,$26,$0B,$B6,$0A,$EC,$2B,$03,$BD,$5C,$A6,$BD
        .byte $5C,$B5,$39,$7F,$0A,$EE,$7F,$0A,$F1,$BD,$5C,$D5,$86,$80,$B7,$0A
        .byte $EC,$39,$BD,$5C,$D5,$BD,$5C,$EC,$24,$09,$8E,$5C,$C7,$B6,$0A,$EE
        .byte $48,$AD,$96,$39

lift_steps:
        .dbyt $5CFB                      ; 5CC7  lift_step0_create  0: create the wave
        .dbyt $5E12                      ; 5CC9  lift_step1_up  1: lamps run up
        .dbyt $5E05                      ; 5CCB  lift_step2_open  2: open the door
        .dbyt $5E47                      ; 5CCD  lift_step3_release  3: let the enemies out
        .dbyt $5E98                      ; 5CCF  lift_step4_close  4: close the door
        .dbyt $5EAE                      ; 5CD1  lift_step5_down  5: lamps run down
        .dbyt $5EEC                      ; 5CD3  lift_step6_next  6: next wave

; 6809 code 5CD5-5CE8, not run: lift_lamps (code4/bank0.asm)
        .byte $B6,$0E,$16,$84,$F8,$8E,$5C,$E9,$F6,$0A,$F1,$AA,$85,$B7,$0E,$16
        .byte $BD,$5F,$2B,$39

; Bit by lamp number.
lift_lamp_bits:
        .byte $04,$02,$01                ; 5CE9

; 6809 code 5CEC-5D89, not run: lift_in_view (code4/bank0.asm), lift_step0_create (code4/bank0.asm), lift_wave_size (code4/bank0.asm)
        .byte $DC,$3C,$10,$83,$07,$50,$25,$04,$1A,$01,$20,$02,$1C,$FE,$39,$32
        .byte $7F,$B6,$09,$EF,$81,$02,$22,$58,$BD,$5D,$6F,$A7,$E4,$27,$54,$10
        .byte $8E,$53,$04,$BD,$45,$B1,$84,$07,$C6,$03,$3D,$31,$AB,$10,$9F,$00
        .byte $10,$8E,$5D,$FF,$10,$9F,$02,$CC,$00,$00,$FD,$0A,$F5,$FD,$0A,$F7
        .byte $FD,$0A,$F9,$10,$8E,$0A,$F5,$7F,$0A,$F3,$8E,$04,$5E,$6D,$84,$2B
        .byte $0F,$AF,$A1,$BD,$5D,$90,$7C,$0A,$F3,$B6,$0A,$F3,$A1,$E4,$27,$0D
        .byte $30,$88,$55,$8C,$07,$06,$26,$E5,$B6,$0A,$F3,$27,$03,$7C,$0A,$EE
        .byte $32,$61,$39,$B6,$0A,$EC,$8A,$40,$B7,$0A,$EC,$7F,$0A,$EE,$7F,$0A
        .byte $F4,$20,$ED,$34,$10,$96,$29,$88,$03,$84,$03,$27,$05,$8E,$5D,$8A
        .byte $20,$03,$8E,$5D,$8D,$B6,$0A,$EC,$84,$03,$A6,$86,$35,$90

; Enemies of wave 0, 1, 2 with one player.
lift_wave_sizes_1p:
        .byte $03,$02,$00                ; 5D8A

; The same with two players.
lift_wave_sizes_2p:
        .byte $03,$02,$02                ; 5D8D

; 6809 code 5D90-5DFE, not run: lift_enemy_create (code4/bank0.asm)
        .byte $34,$36,$B6,$0A,$F3,$48,$8E,$0A,$F5,$AE,$86,$86,$81,$A7,$84,$7C
        .byte $09,$EF,$34,$20,$10,$9E,$00,$A6,$A0,$10,$9F,$00,$35,$20,$A7,$01
        .byte $BD,$64,$80,$80,$02,$A7,$88,$17,$86,$57,$A7,$88,$1B,$34,$20,$10
        .byte $9E,$02,$EC,$A1,$10,$9F,$02,$35,$20,$ED,$04,$CC,$01,$40,$ED,$06
        .byte $CC,$01,$C0,$ED,$08,$A6,$01,$BD,$64,$19,$E7,$88,$1F,$BD,$63,$50
        .byte $6F,$88,$45,$BC,$0A,$F5,$26,$15,$B6,$0A,$EC,$84,$03,$81,$02,$24
        .byte $0C,$A6,$88,$17,$81,$08,$26,$05,$86,$07,$BD,$63,$94,$35,$B6

; x of the three enemies in the lift.
lift_enemy_x:
        .dbyt $07E6,$07EC,$07E0          ; 5DFF

; 6809 code 5E05-5F5E, not run: lift_step2_open (code4/bank0.asm), lift_step1_up (code4/bank0.asm), lift_step3_release (code4/bank0.asm),
; lift_step4_close (code4/bank0.asm), lift_step5_down (code4/bank0.asm), lift_step6_next (code4/bank0.asm), lift_wave_count (code4/bank0.asm),
; lift_lamp_colors (code4/bank0.asm)
        .byte $B6,$0E,$16,$84,$C7,$8A,$10,$B7,$0E,$16,$7C,$0A,$EE,$B6,$0A,$EC
        .byte $85,$10,$26,$0B,$7F,$0A,$ED,$B6,$0A,$EC,$8A,$10,$B7,$0A,$EC,$7C
        .byte $0A,$ED,$B6,$0A,$ED,$81,$18,$25,$18,$7F,$0A,$ED,$7C,$0A,$F1,$B6
        .byte $0A,$F1,$81,$02,$25,$0B,$7C,$0A,$EE,$B6,$0A,$EC,$84,$EF,$B7,$0A
        .byte $EC,$39,$B6,$0A,$F3,$27,$4B,$B6,$0E,$16,$2A,$46,$B6,$0A,$EC,$85
        .byte $10,$26,$0E,$7F,$0A,$F4,$7F,$0A,$ED,$B6,$0A,$EC,$8A,$10,$B7,$0A
        .byte $EC,$B6,$0A,$ED,$26,$1A,$B6,$0A,$F4,$48,$8E,$0A,$F5,$AE,$86,$A6
        .byte $84,$8A,$40,$A7,$84,$7C,$0A,$F4,$B6,$0A,$F4,$B1,$0A,$F3,$27,$0F
        .byte $7C,$0A,$ED,$B6,$0A,$ED,$81,$30,$26,$08,$7F,$0A,$ED,$20,$03,$7C
        .byte $0A,$EE,$39,$B6,$0E,$16,$84,$C7,$8A,$08,$B7,$0E,$16,$7C,$0A,$EE
        .byte $B6,$0A,$EC,$84,$EF,$B7,$0A,$EC,$39,$B6,$0E,$16,$2B,$38,$B6,$0A
        .byte $EC,$85,$10,$26,$11,$7F,$0A,$ED,$CC,$5F,$7D,$FD,$0A,$EF,$B6,$0A
        .byte $EC,$8A,$10,$B7,$0A,$EC,$7C,$0A,$ED,$B6,$0A,$ED,$81,$18,$25,$16
        .byte $7F,$0A,$ED,$7A,$0A,$F1,$2A,$0E,$7C,$0A,$EE,$7F,$0A,$F1,$B6,$0A
        .byte $EC,$84,$EF,$B7,$0A,$EC,$39,$32,$7F,$7C,$0A,$EC,$B6,$0A,$EC,$84
        .byte $03,$81,$03,$27,$0E,$BD,$5F,$19,$A7,$E4,$B6,$0A,$EC,$84,$03,$A1
        .byte $E4,$25,$08,$B6,$0A,$EC,$8A,$04,$B7,$0A,$EC,$7F,$0A,$EE,$7F,$0A
        .byte $F4,$32,$61,$39,$34,$10,$96,$29,$88,$03,$84,$03,$27,$04,$86,$02
        .byte $20,$02,$86,$03,$35,$90,$32,$7F,$86,$02,$A7,$E4,$86,$01,$97,$02
        .byte $8E,$5F,$77,$A6,$E4,$48,$30,$86,$A6,$84,$97,$03,$A6,$01,$97,$04
        .byte $8E,$5F,$5F,$B6,$0A,$F1,$48,$AE,$86,$A6,$E4,$48,$30,$86,$9F,$00
        .byte $BD,$44,$DC,$6A,$E4,$2A,$D5,$32,$61,$39

; Colour words by lit lamp: $0FF0 lit, $0777 dark.
lift_lamp_color_tbl:
        .dbyt lift_lamp_lit0             ; 5F5F
        .dbyt lift_lamp_lit1             ; 5F61
        .dbyt lift_lamp_lit2             ; 5F63
lift_lamp_lit0:
        .dbyt $0FF0,$0777,$0777          ; 5F65
lift_lamp_lit1:
        .dbyt $0777,$0FF0,$0777          ; 5F6B
lift_lamp_lit2:
        .dbyt $0777,$0777,$0FF0          ; 5F71

; Palette row and colour number of lamp 0-2.
lift_lamp_entries:
        .byte $01,$0D                    ; 5F77
        .byte $01,$0E                    ; 5F79
        .byte $01,$0F                    ; 5F7B

; Stored in gate_rec at b0:5EC0; the mission 1 code does not read it.
lift_rec:
        .dbyt $07E0,$0135,$01C0,$0800    ; 5F7D

; 6809 code 5F85-5FF2, not run: enemies_spawn (code4/spawn.asm)
        .byte $34,$40,$B6,$0E,$2D,$27,$20,$81,$FF,$27,$30,$96,$36,$D6,$38,$10
        .byte $83,$02,$04,$27,$12,$96,$36,$4C,$5F,$10,$B3,$0B,$04,$27,$1C,$FD
        .byte $0B,$04,$7F,$0A,$AE,$20,$14,$96,$36,$D6,$38,$10,$B3,$0B,$04,$23
        .byte $0A,$96,$36,$D6,$38,$FD,$0B,$04,$7F,$0A,$AE,$B6,$0E,$52,$26,$05
        .byte $B6,$09,$F2,$2B,$27,$BD,$60,$EE,$BD,$5F,$F7,$BD,$78,$A2,$BD,$64
        .byte $E0,$BD,$64,$87,$8E,$04,$5E,$A6,$84,$85,$80,$27,$07,$85,$10,$27
        .byte $03,$BD,$61,$EC,$30,$88,$55,$8C,$07,$5B,$26,$EB,$35,$C0

; Not referenced by any code or table; meaning unknown.
        .byte $04,$08,$14,$1A            ; 5FF3

; 6809 code 5FF7-6344, not run: zone_spawn (code4/spawn.asm), section_spawn (code4/spawn.asm), spawn_trigger (code4/spawn.asm)
        .byte $34,$40,$B6,$0A,$B6,$2B,$08,$10,$8E,$66,$D2,$10,$BF,$0A,$BA,$10
        .byte $BE,$0A,$BA,$DC,$3C,$10,$A3,$A4,$24,$04,$31,$3C,$20,$F5,$10,$A3
        .byte $24,$25,$04,$31,$24,$20,$EC,$10,$BC,$0A,$BA,$23,$11,$10,$BF,$0A
        .byte $BA,$10,$AE,$22,$B6,$0A,$B6,$84,$80,$B7,$0A,$B6,$20,$15,$10,$AE
        .byte $22,$B6,$0A,$B6,$2A,$0D,$B6,$0A,$B6,$84,$40,$10,$27,$00,$9E,$10
        .byte $BE,$0A,$B7,$8E,$04,$5E,$A6,$A4,$81,$FF,$10,$27,$00,$87,$81,$FC
        .byte $26,$13,$B6,$0A,$B6,$8A,$40,$B7,$0A,$B6,$31,$21,$A6,$A4,$B7,$0A
        .byte $B9,$31,$21,$20,$E1,$81,$FB,$26,$05,$10,$AE,$21,$20,$D8,$B6,$0A
        .byte $B6,$84,$40,$27,$68,$B6,$0A,$B5,$B1,$0A,$B9,$24,$4A,$A6,$84,$84
        .byte $80,$26,$3C,$10,$AF,$88,$43,$A6,$84,$8A,$91,$A7,$84,$7C,$09,$EF
        .byte $6F,$88,$47,$6F,$88,$46,$6F,$88,$4A,$6F,$88,$45,$B6,$0A,$B6,$84
        .byte $40,$27,$06,$6A,$88,$45,$7C,$0A,$B5,$A6,$24,$84,$40,$1C,$FE,$48
        .byte $48,$49,$5F,$D3,$3C,$C3,$00,$30,$A7,$88,$48,$31,$2A,$20,$87,$30
        .byte $88,$55,$8C,$07,$06,$25,$A7,$10,$BF,$0A,$B7,$B6,$0A,$B6,$8A,$20
        .byte $B7,$0A,$B6,$20,$08,$B6,$0A,$B6,$84,$9F,$B7,$0A,$B6,$B6,$0A,$B6
        .byte $8A,$80,$B7,$0A,$B6,$35,$C0,$34,$40,$B6,$0A,$AE,$10,$2B,$00,$F3
        .byte $B6,$0B,$04,$48,$10,$8E,$65,$52,$10,$AE,$A6,$B6,$0B,$05,$48,$10
        .byte $AE,$A6,$8E,$04,$5E,$A6,$A4,$81,$FF,$10,$27,$00,$C6,$81,$FE,$26
        .byte $11,$B6,$0A,$AE,$84,$F0,$AA,$21,$8A,$10,$B7,$0A,$AE,$31,$22,$16
        .byte $FF,$E3,$81,$FD,$26,$04,$31,$21,$20,$DB,$81,$FC,$26,$04,$31,$21
        .byte $20,$D3,$81,$FB,$26,$05,$10,$AE,$21,$20,$CA,$B6,$0A,$AE,$84,$40
        .byte $27,$08,$B6,$0A,$B5,$B1,$0A,$B4,$24,$7B,$A6,$84,$84,$80,$26,$6B
        .byte $10,$AF,$88,$43,$A6,$84,$8A,$91,$A7,$84,$86,$07,$A7,$02,$7C,$09
        .byte $EF,$86,$00,$A7,$88,$47,$A7,$88,$46,$A7,$88,$4A,$A7,$88,$45,$B6
        .byte $0A,$AE,$84,$40,$27,$06,$6A,$88,$45,$7C,$0A,$B5,$A6,$24,$84,$40
        .byte $1C,$FE,$48,$48,$49,$BB,$0A,$AF,$A7,$88,$48,$6F,$88,$49,$B6,$0A
        .byte $AE,$84,$10,$27,$21,$6A,$88,$49,$B6,$0A,$B3,$A7,$88,$47,$7C,$0A
        .byte $B3,$7A,$0A,$AE,$B6,$0A,$AE,$84,$0F,$26,$90,$B6,$0A,$AE,$84,$EF
        .byte $B7,$0A,$AE,$7F,$0A,$B3,$31,$2A,$16,$FF,$4A,$30,$88,$55,$8C,$07
        .byte $06,$10,$25,$FF,$76,$10,$BF,$0A,$B0,$B6,$0A,$AE,$8A,$20,$B7,$0A
        .byte $AE,$20,$08,$B6,$0A,$AE,$84,$9F,$B7,$0A,$AE,$B6,$0A,$AE,$8A,$80
        .byte $B7,$0A,$AE,$35,$C0,$34,$50,$32,$7C,$10,$AE,$88,$43,$A6,$88,$4A
        .byte $85,$90,$10,$2B,$01,$3D,$26,$7F,$A6,$88,$45,$26,$15,$BD,$63,$50
        .byte $A6,$29,$E6,$A4,$ED,$04,$6F,$0A,$EC,$21,$1E,$89,$84,$0F,$ED,$06
        .byte $6F,$0B,$EC,$26,$84,$03,$ED,$08,$6F,$0C,$A6,$22,$84,$F0,$A7,$88
        .byte $46,$A6,$24,$84,$1F,$A7,$88,$17,$CE,$63,$45,$E6,$C6,$E7,$01,$86
        .byte $80,$A7,$03,$A6,$28,$84,$C0,$AA,$88,$17,$A7,$88,$17,$A6,$26,$1F
        .byte $89,$59,$59,$59,$C4,$03,$E7,$88,$3E,$44,$44,$44,$84,$07,$A7,$88
        .byte $4B,$A6,$28,$84,$0F,$BD,$63,$94,$A6,$25,$A7,$88,$1B,$2A,$10,$48
        .byte $CE,$66,$D2,$EE,$C6,$BD,$45,$B1,$A4,$C0,$A6,$C6,$A7,$88,$1B,$A6
        .byte $88,$4A,$8A,$10,$A7,$88,$4A,$A6,$88,$45,$26,$55,$6F,$62,$EC,$04
        .byte $93,$3C,$2A,$0B,$ED,$E4,$86,$20,$A7,$62,$CC,$00,$00,$A3,$E4,$ED
        .byte $E4,$A6,$24,$A8,$62,$84,$20,$10,$26,$00,$98,$4F,$E6,$23,$58,$49
        .byte $58,$49,$58,$49,$10,$A3,$E4,$A6,$24,$84,$20,$26,$06,$10,$25,$00
        .byte $82,$20,$04,$10,$24,$00,$7C,$20,$18,$DC,$3F,$C3,$00,$60,$A3,$06
        .byte $2A,$07,$ED,$E4,$CC,$00,$00,$A3,$E4,$10,$83,$00,$A0,$10,$24,$00
        .byte $62,$A6,$88,$46,$27,$05,$6A,$88,$46,$20,$58,$B6,$0E,$2D,$26,$53
        .byte $A6,$88,$47,$27,$0A,$6A,$88,$47,$86,$08,$A7,$88,$46,$20,$44,$A6
        .byte $88,$45,$27,$1C,$DC,$3C,$4C,$ED,$E4,$E6,$A4,$A6,$24,$84,$20,$27
        .byte $02,$6A,$E4,$1D,$E3,$E4,$ED,$04,$A6,$22,$84,$0F,$E6,$21,$ED,$06
        .byte $A6,$01,$BD,$64,$19,$E7,$88,$1F,$96,$36,$81,$01,$26,$05,$A6,$88
        .byte $17,$2B,$06,$A6,$84,$8A,$40,$A7,$84,$A6,$88,$4A,$84,$EF,$8A,$80
        .byte $A7,$88,$4A,$32,$64,$35,$D0,$7A,$09,$EF,$6F,$84,$20,$F5

; Object type by type index +$17.
enemy_type_tbl:
        .byte $02,$03,$04,$05,$06,$07,$08,$09,$0A,$22,$23 ; 6345  0-8: types 2-$0A, 9-$0A: types $22 and $23 (variants of types $0B and $0C in all tables)

; 6809 code 6350-6408, not run: object_reset (code4/spawn.asm), object_clear_bits (code4/spawn.asm), give_item (code4/spawn.asm)
        .byte $6F,$88,$4B,$6F,$88,$21,$6F,$88,$41,$6F,$88,$42,$CC,$00,$FF,$ED
        .byte $88,$29,$A7,$88,$2B,$4F,$A7,$88,$24,$A7,$88,$25,$A7,$88,$2F,$A7
        .byte $88,$31,$A6,$84,$85,$10,$27,$06,$A6,$28,$85,$20,$26,$04,$86,$07
        .byte $20,$02,$86,$67,$A7,$02,$4F,$A7,$88,$13,$A7,$88,$14,$A7,$88,$15
        .byte $A7,$88,$16,$39,$34,$76,$32,$7F,$A7,$E4,$4D,$27,$68,$10,$8E,$07
        .byte $5B,$A6,$A4,$2A,$0B,$31,$A8,$21,$10,$8C,$09,$6B,$26,$F3,$20,$55
        .byte $10,$AF,$88,$41,$A6,$E4,$A7,$88,$21,$34,$10,$86,$80,$A7,$A8,$16
        .byte $86,$80,$A7,$A4,$AF,$A8,$1F,$CC,$FF,$FF,$ED,$24,$CC,$00,$00,$ED
        .byte $26,$6F,$22,$A6,$03,$84,$80,$A7,$23,$A6,$88,$21,$48,$8E,$64,$09
        .byte $30,$86,$A6,$80,$A7,$A8,$17,$A6,$80,$A7,$21,$6F,$A8,$1B,$35,$10
        .byte $A6,$A8,$17,$84,$1F,$81,$05,$27,$04,$81,$06,$26,$08,$A6,$88,$17
        .byte $8A,$20,$A7,$88,$17,$32,$61,$35,$F6

; By item code +$21: item kind (+$17) and item type (+1).
item_code_tbl:
        .byte $00,$00                    ; 6409  code 0: none
        .byte $06,$0F                    ; 640B  1: knife, kind 6
        .byte $07,$10                    ; 640D  2: baseball bat, kind 7
        .byte $00,$0C                    ; 640F  3: kind 0, heavy, never given to an enemy
        .byte $05,$11                    ; 6411  4: dynamite, kind 5
        .byte $04,$0D                    ; 6413  5: kind 4, heavy
        .byte $03,$0E                    ; 6415  6: kind 3, heavy
        .byte $0E,$12                    ; 6417  7: whip, kind $0E

; 6809 code 6419-6439, not run: enemy_energy (code4/spawn.asm)
        .byte $34,$32,$BD,$64,$80,$80,$02,$2B,$14,$8E,$64,$3A,$48,$AE,$86,$B6
        .byte $0B,$04,$E6,$86,$8E,$64,$7C,$96,$55,$EB,$86,$20,$02,$C6,$0A,$35
        .byte $B2

; By type - 2 (types $22 and $23 follow type $0A): pointer to the energy in the missions 0-3.
enemy_energy_tbl:
        .dbyt energy_type_2              ; 643A
        .dbyt energy_type_3              ; 643C
        .dbyt energy_type_4              ; 643E
        .dbyt energy_type_5              ; 6440
        .dbyt energy_type_6              ; 6442
        .dbyt energy_type_7              ; 6444
        .dbyt energy_type_8              ; 6446
        .dbyt energy_type_9              ; 6448
        .dbyt energy_type_A              ; 644A
        .dbyt energy_type_22             ; 644C
        .dbyt energy_type_23             ; 644E
energy_type_2:
        .byte $3C,$3C,$3C,$3C            ; 6450
energy_type_3:
        .byte $34,$34,$38,$3C            ; 6454
energy_type_4:
        .byte $22,$26,$2C,$2E            ; 6458
energy_type_5:
        .byte $28,$2C,$30,$34            ; 645C
energy_type_6:
        .byte $2C,$30,$32,$38            ; 6460
energy_type_7:
        .byte $30,$34,$38,$3C            ; 6464
energy_type_8:
        .byte $0C,$12,$18,$1E            ; 6468
energy_type_9:
        .byte $0C,$14,$18,$1E            ; 646C
energy_type_A:
        .byte $08,$0C,$10,$14            ; 6470
energy_type_22:
        .byte $10,$16,$1E,$26            ; 6474
energy_type_23:
        .byte $10,$16,$1E,$26            ; 6478

; Added energy by difficulty 0-3.
energy_bonus:
        .byte $00,$04,$08,$0C            ; 647C

; 6809 code 6480-652F, not run: type_to_index (code4/spawn.asm), boss_spawn_m0 (code4/spawn.asm), boss_spawn (code4/spawn.asm)
        .byte $81,$22,$25,$02,$80,$17,$39,$B6,$09,$F2,$85,$01,$26,$51,$FC,$0B
        .byte $04,$10,$83,$00,$02,$26,$48,$B6,$09,$EF,$81,$02,$22,$41,$8E,$07
        .byte $06,$86,$C1,$A7,$84,$BD,$63,$50,$86,$85,$A7,$88,$17,$8B,$02,$84
        .byte $7F,$A7,$01,$BD,$64,$19,$E7,$88,$1F,$86,$00,$A7,$88,$1B,$DC,$3C
        .byte $C3,$01,$08,$ED,$04,$CC,$01,$40,$ED,$06,$CC,$01,$00,$ED,$08,$B6
        .byte $09,$F2,$8A,$01,$B7,$09,$F2,$7C,$09,$EF,$86,$03,$BD,$44,$CD,$39
        .byte $B6,$09,$F2,$85,$01,$26,$48,$8E,$65,$30,$B6,$0B,$04,$A6,$86,$B1
        .byte $0B,$05,$26,$3B,$8E,$07,$06,$10,$8E,$65,$34,$96,$36,$48,$10,$AE
        .byte $A6,$A6,$A4,$81,$FF,$27,$28,$10,$AF,$88,$43,$A6,$84,$8A,$91,$A7
        .byte $84,$7C,$09,$EF,$A6,$29,$A7,$88,$48,$86,$00,$A7,$88,$47,$A7,$88
        .byte $46,$A7,$88,$4A,$A7,$88,$45,$B6,$09,$F2,$8A,$01,$B7,$09,$F2,$39

; Section of the boss by mission.
boss_section_tbl:
        .byte $02,$01,$04,$01            ; 6530

; Spawn record of the boss by mission; first byte $FF = created elsewhere.
boss_script_tbl:
        .dbyt boss_m0                    ; 6534
        .dbyt boss_m1                    ; 6536
        .dbyt boss_m2                    ; 6538
        .dbyt boss_m3                    ; 653A
boss_m0:
        .byte $FF                        ; 653C
boss_m1:
        .byte $4C,$F5,$00,$24,$41,$00,$01,$07,$C0,$08 ; 653D  type $03, x $084C, y $00F5, z $0100, boss
boss_m2:
        .byte $FF                        ; 6547
boss_m3:
        .byte $8C,$95,$00,$24,$40,$19,$01,$60,$C0,$1B ; 6548  type $02, x $1B8C, y $0095, z $0160, state $19, boss

; Spawn scripts by mission and section. Format: see section_spawn.
spawn_script_tbl:
        .dbyt spawn_scripts_m0           ; 6552
        .dbyt spawn_scripts_m1           ; 6554
        .dbyt spawn_scripts_m2           ; 6556
        .dbyt spawn_scripts_m3           ; 6558
spawn_scripts_m0:
        .dbyt spawn_m0_0                 ; 655A
        .dbyt spawn_m0_1                 ; 655C
        .dbyt spawn_m0_2                 ; 655E
spawn_scripts_m1:
        .dbyt spawn_m1_0                 ; 6560
        .dbyt spawn_m1_1                 ; 6562
spawn_scripts_m2:
        .dbyt spawn_m2_0                 ; 6564
        .dbyt spawn_m2_1                 ; 6566
        .dbyt spawn_m2_2                 ; 6568
        .dbyt spawn_m2_3                 ; 656A
        .dbyt spawn_m2_4                 ; 656C
spawn_scripts_m3:
        .dbyt spawn_m3_0                 ; 656E
        .dbyt spawn_m3_1                 ; 6570
spawn_m0_0:
        .byte $20,$30,$01,$24,$46,$00,$01,$00,$00,$01 ; 6572  type $08, x $0120, y $0130, z $0100
        .byte $40,$20,$01,$24,$4A,$00,$01,$00,$00,$01 ; 657C  type $23, x $0140, y $0120, z $0100
        .byte $FF                        ; 6586
spawn_m0_1:
        .byte $F0,$40,$01,$24,$46,$10,$09,$70,$20,$01 ; 6587  type $08, x $01F0, y $0140, z $0170, state $10
        .byte $FF                        ; 6591
spawn_m0_2:
        .byte $46,$80,$01,$24,$46,$10,$11,$70,$20,$04 ; 6592  type $08, x $0446, y $0180, z $0170, state $10
        .byte $30,$48,$01,$24,$4A,$00,$01,$00,$41,$04 ; 659C  type $23, x $0430, y $0148, z $0100, item code 1, +$17 b6
        .byte $D0,$18,$01,$24,$4A,$00,$01,$00,$40,$04 ; 65A6  type $23, x $04D0, y $0118, z $0100, +$17 b6
        .byte $FF                        ; 65B0
spawn_m1_0:
        .byte $90,$4F,$01,$24,$49,$10,$11,$70,$24,$05 ; 65B1  type $22, x $0590, y $014F, z $0170, state $10, item code 4
        .byte $1A,$4C,$01,$24,$47,$00,$01,$30,$04,$06 ; 65BB  type $09, x $061A, y $014C, z $0130, item code 4
        .byte $7E,$16,$01,$24,$09,$00,$01,$60,$02,$06 ; 65C5  type $22, x $067E, y $0116, z $0160, item code 2
        .byte $B2,$41,$01,$24,$07,$00,$01,$74,$00,$06 ; 65CF  type $09, x $06B2, y $0141, z $0174
        .byte $FF                        ; 65D9
spawn_m1_1:
        .byte $FF                        ; 65DA
spawn_m2_0:
        .byte $01,$C4,$00,$24,$46,$00,$01,$00,$02,$09 ; 65DB  type $08, x $0901, y $00C4, z $0100, item code 2
        .byte $13,$9F,$00,$24,$4A,$00,$01,$00,$00,$09 ; 65E5  type $23, x $0913, y $009F, z $0100
        .byte $61,$BF,$00,$24,$4A,$00,$01,$00,$00,$09 ; 65EF  type $23, x $0961, y $00BF, z $0100
        .byte $FF                        ; 65F9
spawn_m2_1:
        .byte $6D,$BF,$00,$24,$47,$00,$01,$00,$00,$0A ; 65FA  type $09, x $0A6D, y $00BF, z $0100
        .byte $30,$D5,$00,$24,$46,$10,$09,$63,$00,$0B ; 6604  type $08, x $0B30, y $00D5, z $0163, state $10
        .byte $8B,$D5,$00,$24,$46,$10,$11,$63,$01,$0B ; 660E  type $08, x $0B8B, y $00D5, z $0163, state $10, item code 1
        .byte $DB,$93,$00,$24,$46,$10,$20,$F0,$01,$0B ; 6618  type $08, x $0BDB, y $0093, z $00F0, state $10, item code 1
        .byte $FF                        ; 6622
spawn_m2_2:
        .byte $3D,$C1,$00,$24,$42,$00,$01,$00,$00,$0C ; 6623  type $04, x $0C3D, y $00C1, z $0100
        .byte $93,$BB,$00,$24,$43,$00,$01,$00,$00,$0D ; 662D  type $05, x $0D93, y $00BB, z $0100
        .byte $31,$C5,$00,$24,$46,$10,$29,$43,$01,$0E ; 6637  type $08, x $0E31, y $00C5, z $0143, state $10, item code 1
        .byte $2B,$92,$00,$24,$46,$10,$30,$F0,$00,$0E ; 6641  type $08, x $0E2B, y $0092, z $00F0, state $10
        .byte $FF                        ; 664B
spawn_m2_3:
        .byte $6F,$AD,$00,$24,$46,$00,$01,$00,$00,$10 ; 664C  type $08, x $106F, y $00AD, z $0100
        .byte $01,$C4,$00,$24,$42,$00,$01,$00,$00,$11 ; 6656  type $04, x $1101, y $00C4, z $0100
        .byte $01,$A0,$00,$24,$42,$00,$01,$00,$00,$11 ; 6660  type $04, x $1101, y $00A0, z $0100
        .byte $FF                        ; 666A
spawn_m2_4:
        .byte $62,$C9,$00,$24,$41,$00,$00,$90,$00,$11 ; 666B  type $03, x $1162, y $00C9, z $0090
        .byte $92,$C9,$00,$24,$41,$00,$00,$90,$00,$12 ; 6675  type $03, x $1292, y $00C9, z $0090
        .byte $F8,$E9,$00,$24,$47,$00,$01,$30,$04,$12 ; 667F  type $09, x $12F8, y $00E9, z $0130, item code 4
        .byte $68,$1D,$01,$24,$41,$10,$39,$50,$00,$13 ; 6689  type $03, x $1368, y $011D, z $0150, state $10
        .byte $96,$E3,$00,$24,$46,$00,$01,$30,$00,$13 ; 6693  type $08, x $1396, y $00E3, z $0130
        .byte $FF                        ; 669D
spawn_m3_0:
        .byte $B1,$40,$00,$24,$46,$13,$21,$00,$04,$17 ; 669E  type $08, x $17B1, y $0040, z $0100, state $13, item code 4
        .byte $C1,$40,$00,$24,$47,$14,$29,$00,$00,$17 ; 66A8  type $09, x $17C1, y $0040, z $0100, state $14
        .byte $FF                        ; 66B2
spawn_m3_1:
        .byte $8A,$A5,$00,$24,$47,$00,$01,$00,$00,$1A ; 66B3  type $09, x $1A8A, y $00A5, z $0100
        .byte $00,$80,$00,$24,$49,$00,$01,$00,$02,$1B ; 66BD  type $22, x $1B00, y $0080, z $0100, item code 2
        .byte $70,$8F,$00,$24,$42,$00,$01,$00,$00,$1B ; 66C7  type $04, x $1B70, y $008F, z $0100
        .byte $FF                        ; 66D1

; Zones: first cam_x, pointer to a list of camera relative spawn records. The last entry stops the search. Format: see section_spawn.
zone_spawn_tbl:
        .dbyt $0000                      ; 66D2  missions 0-3 share one x axis: $0000 mission 0
        .dbyt zone_spawn_0               ; 66D4
        .dbyt $0080                      ; 66D6
        .dbyt zone_spawn_1               ; 66D8
        .dbyt $0200                      ; 66DA
        .dbyt zone_spawn_2               ; 66DC
        .dbyt $0520                      ; 66DE  mission 1
        .dbyt zone_spawn_3               ; 66E0
        .dbyt $0820                      ; 66E2  mission 2
        .dbyt zone_spawn_4               ; 66E4
        .dbyt $0CE0                      ; 66E6
        .dbyt zone_spawn_5               ; 66E8
        .dbyt $0FA0                      ; 66EA
        .dbyt zone_spawn_6               ; 66EC
        .dbyt $17A0                      ; 66EE  mission 3
        .dbyt zone_spawn_7               ; 66F0
        .dbyt $FFFF                      ; 66F2  end of the table
        .dbyt zone_spawn_0               ; 66F4
zone_spawn_0:
        .byte $FF                        ; 66F6
zone_spawn_1:
        .byte $FC,$02                    ; 66F7  at most 2 of them alive; the list is worked off once
        .byte $F8,$18,$01,$24,$27,$00,$01,$00,$00,$00 ; 66F9  type $09, x cam_x-8, y $0118, z $0100
        .byte $08,$18,$01,$24,$06,$00,$01,$00,$00,$00 ; 6703  type $08, x cam_x+264, y $0118, z $0100
        .byte $FF                        ; 670D
zone_spawn_2:
        .byte $FC,$01                    ; 670E  at most 1 of them alive; the list is worked off once
        .byte $08,$18,$01,$24,$06,$00,$01,$00,$02,$00 ; 6710  type $08, x cam_x+264, y $0118, z $0100, item code 2
        .byte $FF                        ; 671A
zone_spawn_3:
        .byte $FC,$01                    ; 671B  at most 1 of them alive; the list is worked off once
        .byte $F8,$30,$01,$24,$26,$00,$01,$00,$00,$00 ; 671D  type $08, x cam_x-8, y $0130, z $0100
        .byte $FF                        ; 6727
zone_spawn_4:
        .byte $FC,$01                    ; 6728  at most 1 of them alive; the list is worked off once
        .byte $F8,$B8,$00,$24,$27,$00,$01,$00,$00,$00 ; 672A  type $09, x cam_x-8, y $00B8, z $0100
        .byte $FF                        ; 6734
zone_spawn_5:
        .byte $FC,$01                    ; 6735  at most 1 of them alive; the list is worked off once
        .byte $0E,$B8,$00,$24,$07,$00,$01,$00,$01,$00 ; 6737  type $09, x cam_x+270, y $00B8, z $0100, item code 1
        .byte $FF                        ; 6741
zone_spawn_6:
        .byte $FC,$01                    ; 6742  at most 1 of them alive; the list is worked off once
        .byte $F8,$B0,$00,$24,$27,$00,$01,$00,$00,$00 ; 6744  type $09, x cam_x-8, y $00B0, z $0100
        .byte $FF                        ; 674E
        .byte $FF                        ; 674F  extra end mark, not used
zone_spawn_7:
        .byte $FC,$01                    ; 6750  at most 1 of them alive; the list is worked off once
        .byte $F8,$35,$00,$24,$29,$00,$01,$00,$01,$00 ; 6752  type $22, x cam_x-8, y $0035, z $0100, item code 1
        .byte $FF                        ; 675C

; 6809 code 675D-6A75, not run: damage_apply (code0/hit.asm), hit_release_partner (code3/hit.asm), hits_check (code5/hit.asm), hits_player_enemies
; (code5/hit.asm), hits_a_enemies (code5/hit.asm), hits_player_player (code5/hit.asm), hit_roles (code5/hit.asm), hit_set_get (code5/hit.asm)
        .byte $A6,$88,$15,$84,$01,$27,$60,$A6,$88,$23,$2B,$2E,$A6,$01,$81,$22
        .byte $25,$02,$80,$17,$48,$10,$8E,$6E,$BA,$10,$AE,$A6,$A6,$02,$84,$7F
        .byte $81,$7F,$26,$08,$10,$AE,$88,$2D,$A6,$22,$84,$7F,$97,$00,$4F,$E6
        .byte $A6,$2B,$07,$D1,$00,$27,$2F,$4C,$20,$F5,$A6,$88,$1B,$97,$00,$84
        .byte $7F,$81,$0A,$27,$40,$A6,$88,$23,$84,$7F,$A7,$88,$1B,$BD,$67,$EC
        .byte $A6,$88,$15,$84,$FE,$A7,$88,$15,$A6,$88,$1F,$27,$09,$A0,$88,$20
        .byte $24,$01,$4F,$A7,$88,$1F,$39,$A6,$88,$24,$27,$08,$6A,$88,$24,$26
        .byte $03,$6F,$88,$25,$A6,$88,$1B,$84,$7F,$81,$02,$27,$11,$81,$03,$27
        .byte $0D,$81,$0A,$27,$09,$CC,$FF,$FF,$ED,$88,$29,$A7,$88,$2B,$39,$A6
        .byte $88,$1B,$81,$0A,$27,$18,$10,$AE,$88,$2D,$96,$00,$84,$7F,$81,$09
        .byte $27,$0D,$81,$0A,$27,$09,$81,$06,$27,$05,$81,$08,$27,$01,$39,$A6
        .byte $A8,$1B,$84,$7F,$81,$0C,$26,$F6,$86,$00,$A7,$88,$1B,$39,$34,$40
        .byte $86,$00,$B7,$0A,$6B,$8E,$03,$A2,$BF,$0A,$71,$BD,$68,$46,$FC,$0A
        .byte $71,$C3,$00,$5E,$FD,$0A,$71,$7C,$0A,$6B,$B6,$0A,$6B,$81,$02,$26
        .byte $EA,$BD,$69,$0F,$BD,$79,$EB,$35,$C0,$BE,$0A,$71,$A6,$84,$84,$C0
        .byte $81,$C0,$10,$26,$00,$BB,$A6,$88,$1B,$10,$2A,$00,$B4,$A6,$02,$84
        .byte $7F,$81,$7F,$26,$03,$AE,$88,$2D,$BD,$6A,$1F,$10,$BF,$0A,$6D,$86
        .byte $02,$B7,$0A,$6C,$8E,$04,$5E,$BF,$0A,$73,$BE,$0A,$73,$A6,$88,$1B
        .byte $27,$12,$81,$07,$27,$0E,$85,$80,$10,$27,$00,$70,$84,$7F,$81,$05
        .byte $10,$27,$00,$68,$A6,$84,$10,$2A,$00,$62,$85,$40,$10,$27,$00,$5C
        .byte $10,$BE,$0A,$71,$A6,$A8,$31,$AA,$88,$31,$85,$18,$27,$0E,$F6,$0A
        .byte $6B,$58,$CB,$3B,$A6,$85,$81,$08,$24,$42,$20,$0C,$F6,$0A,$6B,$58
        .byte $CB,$3B,$A6,$85,$81,$08,$24,$34,$F6,$0A,$6B,$58,$CB,$3A,$A6,$85
        .byte $81,$30,$24,$28,$BD,$6A,$1F,$10,$BF,$0A,$6F,$B6,$0A,$6B,$81,$02
        .byte $24,$0D,$C6,$02,$86,$01,$BD,$69,$E2,$BD,$6A,$9A,$BD,$6D,$91,$C6
        .byte $00,$86,$00,$BD,$69,$E2,$BD,$6A,$9A,$BD,$6D,$91,$FC,$0A,$73,$C3
        .byte $00,$55,$FD,$0A,$73,$7C,$0A,$6C,$B6,$0A,$6C,$81,$0B,$10,$26,$FF
        .byte $69,$39,$B6,$03,$A2,$84,$C0,$81,$C0,$10,$26,$00,$C7,$B6,$04,$00
        .byte $84,$C0,$81,$C0,$10,$26,$00,$BC,$86,$00,$B7,$0A,$6B,$8E,$03,$A2
        .byte $BF,$0A,$71,$A6,$88,$1B,$10,$2A,$00,$AA,$84,$7F,$81,$06,$26,$0C
        .byte $10,$AE,$88,$2D,$10,$8C,$04,$00,$10,$27,$00,$98,$A6,$02,$84,$7F
        .byte $81,$7F,$26,$0A,$AE,$88,$2D,$8C,$04,$00,$10,$26,$00,$86,$BD,$6A
        .byte $1F,$10,$BF,$0A,$6D,$86,$01,$B7,$0A,$6C,$8E,$04,$00,$BF,$0A,$73
        .byte $A6,$88,$1B,$2A,$6F,$84,$7F,$81,$06,$26,$0C,$10,$AE,$88,$2D,$10
        .byte $8C,$03,$A2,$10,$27,$00,$5D,$A6,$02,$84,$7F,$81,$7F,$26,$03,$AE
        .byte $88,$2D,$BD,$6A,$1F,$10,$BF,$0A,$6F,$BE,$0A,$71,$10,$BE,$0A,$73
        .byte $EC,$06,$A3,$26,$2A,$03,$BD,$6E,$9D,$A6,$88,$31,$AA,$A8,$31,$85
        .byte $18,$27,$06,$C1,$08,$24,$2D,$20,$04,$C1,$08,$24,$27,$EC,$04,$A3
        .byte $24,$2A,$03,$BD,$6E,$9D,$C1,$30,$24,$1A,$C6,$02,$86,$01,$BD,$69
        .byte $E2,$BD,$6A,$9A,$BD,$6D,$91,$C6,$00,$86,$00,$BD,$69,$E2,$BD,$6A
        .byte $9A,$BD,$6D,$91,$39,$8E,$0A,$6D,$AE,$85,$BF,$0A,$78,$8E,$0A,$71
        .byte $AE,$85,$BF,$0A,$76,$34,$02,$8E,$0A,$6B,$A6,$86,$B7,$0A,$75,$35
        .byte $02,$C8,$02,$88,$01,$8E,$0A,$6D,$AE,$85,$BF,$0A,$85,$8E,$0A,$71
        .byte $AE,$85,$BF,$0A,$83,$34,$02,$8E,$0A,$6B,$A6,$86,$B7,$0A,$82,$35
        .byte $02,$39,$32,$7E,$A6,$88,$16,$84,$06,$81,$02,$27,$0E,$81,$04,$27
        .byte $18,$A6,$01,$A7,$E4,$A6,$02,$A7,$61,$20,$1A,$10,$AE,$88,$2D,$A6
        .byte $21,$A7,$E4,$A6,$22,$A7,$61,$20,$0C,$A6,$02,$A7,$61,$10,$AE,$88
        .byte $2D,$A6,$21,$A7,$E4,$A6,$61,$84,$7F,$48,$1F,$89,$4F,$10,$8E,$6E
        .byte $E0,$10,$AE,$AB,$36,$20,$10,$8E,$6A,$76,$A6,$E4,$84,$3F,$A6,$A6
        .byte $48,$37,$20,$10,$AE,$A6,$32,$62,$39

; Class by type 0-$23: 0 = players, 1 = type 2 (last boss), 2 = type 3, 3 = types 4-7, 4 = types 8-$0B, $22, $23.
hit_class_tbl:
        .byte $00,$00,$01,$02,$03,$03,$03,$03,$04,$04,$04,$04,$00,$00,$00,$00 ; 6A76
        .byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00 ; 6A86
        .byte $00,$00,$04,$04            ; 6A96

; 6809 code 6A9A-6DC8, not run: hit_test (code5/hit.asm), hits_thrown_enemy, hit_effects (code5/hit.asm)
        .byte $B6,$0A,$75,$B1,$0A,$82,$10,$27,$02,$BD,$BE,$0A,$76,$10,$BE,$0A
        .byte $83,$A6,$88,$1B,$A4,$A8,$1B,$2B,$15,$A6,$88,$1B,$27,$10,$81,$07
        .byte $27,$0C,$A6,$A8,$1B,$27,$07,$81,$07,$27,$03,$7E,$6D,$61,$B6,$0A
        .byte $82,$81,$01,$22,$07,$A6,$88,$14,$10,$2B,$02,$8B,$BE,$0A,$78,$10
        .byte $BE,$0A,$85,$A6,$84,$A1,$A4,$10,$2B,$02,$7C,$26,$06,$81,$00,$10
        .byte $27,$02,$74,$BE,$0A,$76,$10,$BE,$0A,$83,$EC,$A8,$2A,$10,$B3,$0A
        .byte $76,$26,$2C,$AE,$A8,$2A,$A6,$88,$1B,$84,$7F,$81,$00,$27,$20,$81
        .byte $07,$26,$0B,$A6,$88,$1E,$81,$07,$27,$15,$81,$08,$27,$11,$BE,$0A
        .byte $76,$10,$BE,$0A,$83,$A6,$A8,$29,$A1,$88,$1D,$10,$27,$02,$38,$BE
        .byte $0A,$78,$EC,$04,$FD,$0A,$7E,$BE,$0A,$85,$EC,$02,$FD,$0A,$8D,$10
        .byte $83,$77,$96,$10,$27,$02,$20,$BE,$0A,$7E,$A6,$84,$E6,$02,$BE,$0A
        .byte $76,$BD,$6E,$6F,$FD,$0A,$7A,$BE,$0A,$8D,$A6,$84,$E6,$02,$BE,$0A
        .byte $83,$BD,$6E,$6F,$FD,$0A,$87,$FC,$0A,$7A,$10,$B3,$0A,$87,$25,$0B
        .byte $BE,$0A,$8D,$FC,$0A,$7A,$B3,$0A,$87,$20,$09,$BE,$0A,$7E,$FC,$0A
        .byte $87,$B3,$0A,$7A,$E1,$02,$10,$22,$01,$DD,$BE,$0A,$76,$10,$BE,$0A
        .byte $7E,$4F,$E6,$21,$E3,$08,$FD,$0A,$7C,$BE,$0A,$83,$10,$BE,$0A,$8D
        .byte $4F,$E6,$21,$E3,$08,$FD,$0A,$89,$FC,$0A,$7C,$10,$B3,$0A,$89,$25
        .byte $0B,$BE,$0A,$8D,$FC,$0A,$7C,$B3,$0A,$89,$20,$09,$BE,$0A,$7E,$FC
        .byte $0A,$89,$B3,$0A,$7C,$E1,$03,$10,$22,$01,$9C,$10,$BE,$0A,$78,$10
        .byte $AE,$26,$10,$BF,$0A,$8F,$BE,$0A,$83,$A6,$A4,$81,$FD,$10,$27,$01
        .byte $86,$81,$FC,$27,$1C,$81,$FE,$27,$2E,$81,$FF,$27,$3C,$A6,$A4,$BD
        .byte $6E,$A3,$34,$02,$A6,$01,$BD,$6E,$A3,$A1,$E0,$27,$1A,$31,$22,$20
        .byte $24,$31,$21,$A6,$A4,$BD,$6E,$A3,$34,$02,$A6,$01,$BD,$6E,$A3,$A1
        .byte $E0,$26,$04,$31,$21,$20,$0E,$31,$21,$A6,$02,$84,$7F,$A1,$A4,$27
        .byte $08,$31,$21,$20,$00,$31,$24,$20,$B0,$31,$21,$BE,$0A,$76,$A6,$88
        .byte $15,$88,$04,$84,$04,$48,$97,$04,$A6,$03,$BE,$0A,$83,$A8,$03,$84
        .byte $80,$26,$02,$31,$22,$A6,$A0,$81,$FF,$10,$27,$01,$1A,$81,$FC,$27
        .byte $10,$81,$10,$10,$24,$01,$10,$A7,$88,$23,$A6,$A4,$A7,$88,$22,$20
        .byte $3E,$A6,$A4,$A7,$88,$22,$86,$01,$A7,$88,$23,$A6,$88,$16,$84,$F9
        .byte $A7,$88,$16,$86,$10,$A7,$88,$25,$34,$20,$10,$AE,$88,$2D,$A6,$88
        .byte $22,$84,$01,$88,$01,$A7,$A8,$22,$86,$01,$A7,$A8,$1B,$A6,$A8,$16
        .byte $84,$F9,$A7,$A8,$16,$86,$10,$A7,$A8,$25,$35,$20,$7E,$6D,$2B,$A6
        .byte $88,$23,$81,$0C,$27,$0C,$81,$09,$27,$46,$81,$FF,$10,$27,$00,$B7
        .byte $20,$7F,$10,$BE,$0A,$76,$E6,$88,$21,$EA,$A8,$21,$27,$06,$6F,$88
        .byte $23,$7E,$6D,$61,$E6,$01,$C1,$0A,$10,$27,$00,$9B,$A7,$88,$1B,$8A
        .byte $80,$A7,$88,$23,$86,$00,$A7,$88,$25,$FC,$0A,$76,$ED,$88,$2D,$10
        .byte $BE,$0A,$76,$86,$06,$A7,$A8,$1B,$FC,$0A,$83,$ED,$A8,$2D,$20,$41
        .byte $10,$BE,$0A,$76,$EC,$24,$A3,$04,$24,$04,$86,$80,$20,$01,$4F,$A8
        .byte $23,$84,$80,$10,$27,$00,$60,$A6,$01,$81,$0A,$27,$5A,$86,$0A,$A7
        .byte $88,$1B,$8A,$80,$A7,$88,$23,$86,$00,$A7,$88,$25,$FC,$0A,$76,$ED
        .byte $88,$2D,$10,$BE,$0A,$76,$86,$09,$A7,$A8,$1B,$FC,$0A,$83,$ED,$A8
        .byte $2D,$10,$BE,$0A,$78,$A6,$21,$A7,$88,$20,$A6,$88,$15,$84,$F7,$9A
        .byte $04,$8A,$01,$A7,$88,$15,$10,$BE,$0A,$76,$A6,$A8,$1D,$A7,$88,$29
        .byte $10,$AF,$88,$2A,$B6,$0A,$75,$81,$01,$23,$08,$86,$80,$AA,$A8,$14
        .byte $A7,$A8,$14,$1A,$01,$20,$02,$1C,$FE,$39,$34,$10,$A6,$88,$1B,$84
        .byte $7F,$81,$01,$26,$20,$A6,$88,$22,$84,$0F,$81,$06,$26,$17,$A6,$88
        .byte $11,$2A,$00,$A6,$0F,$27,$0E,$B6,$09,$F0,$8B,$02,$B7,$0A,$6B,$BF
        .byte $0A,$71,$BD,$68,$65,$35,$90,$24,$5D,$BE,$0A,$76,$A6,$88,$1B,$84
        .byte $7F,$81,$07,$26,$52,$BD,$6D,$F7,$BD,$6E,$0F,$10,$BE,$0A,$83,$A6
        .byte $A8,$1B,$84,$7F,$81,$0A,$26,$05,$A6,$A8,$22,$20,$14,$A6,$88,$1E
        .byte $84,$0F,$81,$02,$25,$0B,$F6,$0A,$75,$C1,$02,$24,$04,$20,$27

; Not reached: LDA #1.
        .byte $86,$01                    ; 6DC9

; 6809 code 6DCB-6E24, not run: hit_sound (code5/hit.asm), hit_score (code5/hit.asm)
        .byte $97,$0F,$BE,$0A,$83,$A6,$01,$84,$3F,$81,$22,$25,$02,$80,$17,$48
        .byte $9A,$0F,$10,$8E,$6E,$3D,$A6,$A6,$27,$0B,$AB,$88,$25,$A7,$88,$25
        .byte $86,$40,$A7,$88,$24,$39,$86,$80,$BD,$44,$CD,$39,$10,$8E,$6E,$57
        .byte $BE,$0A,$76,$A6,$88,$1E,$2B,$0B,$84,$1F,$A6,$A6,$81,$00,$27,$03
        .byte $BD,$44,$CD,$39,$B6,$0A,$75,$81,$01,$22,$0E,$A6,$88,$1E,$84,$1F
        .byte $10,$8E,$6E,$25,$A6,$A6,$BD,$42,$D3,$39

; By attack 0-$17: index into the score table of b0:42D3.
hit_score_codes:
        .byte $05,$0A,$0A,$00,$00,$2D,$0B,$0C,$0C,$00,$00,$0B,$00,$00,$0B,$0B ; 6E25
        .byte $00,$00,$00,$0C,$00,$00,$00,$00 ; 6E35

; Hits to add to +$25, by type and attack (0/1). All are 2, and 5 hits or more in a row knock down (obj_hit_stays_up).
hit_count_tbl:
        .byte $02,$02                    ; 6E3D
        .byte $02,$02                    ; 6E3F
        .byte $02,$02                    ; 6E41
        .byte $02,$02                    ; 6E43
        .byte $02,$02                    ; 6E45
        .byte $02,$02                    ; 6E47
        .byte $02,$02                    ; 6E49
        .byte $02,$02                    ; 6E4B
        .byte $02,$02                    ; 6E4D
        .byte $02,$02                    ; 6E4F
        .byte $02,$02                    ; 6E51
        .byte $02,$02                    ; 6E53
        .byte $02,$02                    ; 6E55

; By attack 0-$17: sound, 0 = none.
hit_sounds:
        .byte $80,$81,$81,$81,$80,$80,$81,$80,$81,$00,$00,$80,$00,$00,$00,$00 ; 6E57
        .byte $00,$00,$81,$81,$00,$81,$00,$00 ; 6E67

; 6809 code 6E6F-6EB9, not run: box_left_edge (code5/hit.asm), hit_negate_d (code5/hit.asm), type_same_player (code5/hit.asm)
        .byte $32,$7A,$36,$04,$1F,$89,$1D,$ED,$E4,$37,$04,$6F,$62,$E7,$63,$EC
        .byte $04,$ED,$64,$A6,$03,$2A,$10,$EC,$62,$BD,$6E,$9D,$E3,$64,$ED,$64
        .byte $EC,$E4,$BD,$6E,$9D,$ED,$E4,$EC,$64,$E3,$E4,$32,$66,$39,$43,$53
        .byte $C3,$00,$01,$39,$84,$3F,$81,$01,$26,$01,$4F,$39,$34,$30,$84,$7F
        .byte $48,$58,$8E,$6E,$E0,$AE,$86,$EC,$85,$35,$B0

; By type 0-$0C (types $22, $23 folded): poses that cannot be hit. All types share one list.
immune_pose_tbl:
        .dbyt immune_poses               ; 6EBA
        .dbyt immune_poses               ; 6EBC
        .dbyt immune_poses               ; 6EBE
        .dbyt immune_poses               ; 6EC0
        .dbyt immune_poses               ; 6EC2
        .dbyt immune_poses               ; 6EC4
        .dbyt immune_poses               ; 6EC6
        .dbyt immune_poses               ; 6EC8
        .dbyt immune_poses               ; 6ECA
        .dbyt immune_poses               ; 6ECC
        .dbyt immune_poses               ; 6ECE
        .dbyt immune_poses               ; 6ED0
        .dbyt immune_poses               ; 6ED2

; Poses in which a hit has to wait: end poses of attacks, a pose of getting up and of the holds. Ends with $FF.
immune_poses:
        .byte $15,$12,$1C,$20,$44,$1E,$66,$2D,$36,$39,$57,$FF ; 6ED4

; By pose: list of 6 hit sets, one per type class (hit_class_tbl); class 5 is never selected.
; Hit set: priority of the attack (0 = no attack), damage, body box, attack box, reaction list.
; Box: signed x offset, z offset, width, height.
hit_pose_tbl:
        .dbyt hit_pose_00                ; 6EE0  pose $00: standing and walking
        .dbyt hit_pose_00                ; 6EE2
        .dbyt hit_pose_00                ; 6EE4
        .dbyt hit_pose_00                ; 6EE6
        .dbyt hit_pose_00                ; 6EE8
        .dbyt hit_pose_00                ; 6EEA
        .dbyt hit_pose_00                ; 6EEC
        .dbyt hit_pose_00                ; 6EEE
        .dbyt hit_pose_none              ; 6EF0
        .dbyt hit_pose_none              ; 6EF2
        .dbyt hit_pose_none              ; 6EF4
        .dbyt hit_pose_none              ; 6EF6
        .dbyt hit_pose_none              ; 6EF8
        .dbyt hit_pose_none              ; 6EFA
        .dbyt hit_pose_none              ; 6EFC
        .dbyt hit_pose_0F                ; 6EFE  pose $0F: dazed
        .dbyt hit_pose_none              ; 6F00
        .dbyt hit_pose_11                ; 6F02  pose $11: attack 0, last pose
        .dbyt hit_pose_12                ; 6F04  pose $12: attack 0, draws back
        .dbyt hit_pose_13                ; 6F06  pose $13: attack 0, hits
        .dbyt hit_pose_14                ; 6F08  pose $14: attack 0, end of the first blow
        .dbyt hit_pose_15                ; 6F0A  pose $15: attack 0, other hand draws back
        .dbyt hit_pose_16                ; 6F0C  pose $16: attack 0, other hand hits
        .dbyt hit_pose_17                ; 6F0E
        .dbyt hit_pose_18                ; 6F10
        .dbyt hit_pose_19                ; 6F12  pose $19: jump kick
        .dbyt hit_pose_1A                ; 6F14  pose $1A: attack $0A/$0B
        .dbyt hit_pose_1B                ; 6F16  pose $1B: attack $0A/$0B: hits
        .dbyt hit_pose_1C                ; 6F18  pose $1C: attack 5
        .dbyt hit_pose_1D                ; 6F1A  pose $1D: attack 5: hits
        .dbyt hit_pose_1E                ; 6F1C  pose $1E: attack 1
        .dbyt hit_pose_1F                ; 6F1E  pose $1F: attack 1: hits
        .dbyt hit_pose_20                ; 6F20
        .dbyt hit_pose_21                ; 6F22
        .dbyt hit_pose_22                ; 6F24
        .dbyt hit_pose_23                ; 6F26
        .dbyt hit_pose_24                ; 6F28
        .dbyt hit_pose_25                ; 6F2A
        .dbyt hit_pose_26                ; 6F2C
        .dbyt hit_pose_27                ; 6F2E
        .dbyt hit_pose_28                ; 6F30
        .dbyt hit_pose_29                ; 6F32
        .dbyt hit_pose_none              ; 6F34
        .dbyt hit_pose_none              ; 6F36
        .dbyt hit_pose_2C                ; 6F38  pose $2C: attack 7
        .dbyt hit_pose_2D                ; 6F3A  pose $2D: attack 7: hits
        .dbyt hit_pose_2E                ; 6F3C  pose $2E: attack 7: last pose
        .dbyt hit_pose_2F                ; 6F3E
        .dbyt hit_pose_30                ; 6F40
        .dbyt hit_pose_31                ; 6F42
        .dbyt hit_pose_32                ; 6F44
        .dbyt hit_pose_33                ; 6F46
        .dbyt hit_pose_34                ; 6F48
        .dbyt hit_pose_35                ; 6F4A
        .dbyt hit_pose_36                ; 6F4C  pose $36: attacks 3 and 6
        .dbyt hit_pose_37                ; 6F4E  pose $37: attacks 3 and 6, hits
        .dbyt hit_pose_38                ; 6F50
        .dbyt hit_pose_39                ; 6F52
        .dbyt hit_pose_3A                ; 6F54  pose $3A: attack 8, turning blow, hits
        .dbyt hit_pose_3B                ; 6F56
        .dbyt hit_pose_none              ; 6F58
        .dbyt hit_pose_none              ; 6F5A
        .dbyt hit_pose_none              ; 6F5C
        .dbyt hit_pose_none              ; 6F5E
        .dbyt hit_pose_none              ; 6F60
        .dbyt hit_pose_41                ; 6F62
        .dbyt hit_pose_none              ; 6F64
        .dbyt hit_pose_43                ; 6F66
        .dbyt hit_pose_44                ; 6F68  pose $44: a weapon is swung, or attack 2 of types 4-7
        .dbyt hit_pose_45                ; 6F6A  pose $45: the same, the weapon hits
        .dbyt hit_pose_46                ; 6F6C  pose $46: the same, the fist of types 4-7 hits
        .dbyt hit_pose_47                ; 6F6E
        .dbyt hit_pose_48                ; 6F70
        .dbyt hit_pose_49                ; 6F72
        .dbyt hit_pose_4A                ; 6F74
        .dbyt hit_pose_4B                ; 6F76
        .dbyt hit_pose_4C                ; 6F78
        .dbyt hit_pose_4D                ; 6F7A
        .dbyt hit_pose_4E                ; 6F7C
        .dbyt hit_pose_4F                ; 6F7E
        .dbyt hit_pose_50                ; 6F80
        .dbyt hit_pose_51                ; 6F82
        .dbyt hit_pose_52                ; 6F84
        .dbyt hit_pose_53                ; 6F86
        .dbyt hit_pose_53                ; 6F88
        .dbyt hit_pose_53                ; 6F8A
        .dbyt hit_pose_53                ; 6F8C
        .dbyt hit_pose_none              ; 6F8E
        .dbyt hit_pose_none              ; 6F90
        .dbyt hit_pose_59                ; 6F92  pose $59: pair of holder and victim
        .dbyt hit_pose_5A                ; 6F94
        .dbyt hit_pose_5B                ; 6F96
        .dbyt hit_pose_5C                ; 6F98
        .dbyt hit_pose_none              ; 6F9A
        .dbyt hit_pose_none              ; 6F9C
        .dbyt hit_pose_59                ; 6F9E
        .dbyt hit_pose_59                ; 6FA0
        .dbyt hit_pose_59                ; 6FA2
        .dbyt hit_pose_59                ; 6FA4
        .dbyt hit_pose_63                ; 6FA6
        .dbyt hit_pose_none              ; 6FA8
        .dbyt hit_pose_none              ; 6FAA
        .dbyt hit_pose_none              ; 6FAC
        .dbyt hit_pose_none              ; 6FAE
        .dbyt hit_pose_none              ; 6FB0
        .dbyt hit_pose_none              ; 6FB2
        .dbyt hit_pose_none              ; 6FB4
        .dbyt hit_pose_none              ; 6FB6
        .dbyt hit_pose_none              ; 6FB8
        .dbyt hit_pose_none              ; 6FBA
        .dbyt hit_pose_none              ; 6FBC
        .dbyt hit_pose_none              ; 6FBE
        .dbyt hit_pose_none              ; 6FC0
        .dbyt hit_pose_none              ; 6FC2
        .dbyt hit_pose_none              ; 6FC4
        .dbyt hit_pose_none              ; 6FC6
        .dbyt hit_pose_none              ; 6FC8
        .dbyt hit_pose_none              ; 6FCA
        .dbyt hit_pose_none              ; 6FCC
        .dbyt hit_pose_none              ; 6FCE
        .dbyt hit_pose_none              ; 6FD0
        .dbyt hit_pose_none              ; 6FD2
        .dbyt hit_pose_none              ; 6FD4
        .dbyt hit_pose_none              ; 6FD6
        .dbyt hit_pose_none              ; 6FD8
        .dbyt hit_pose_none              ; 6FDA
        .dbyt hit_pose_none              ; 6FDC

; Pose without any boxes; code also tests for this address.
hit_pose_none:
        .dbyt hit_set_none               ; 6FDE
        .dbyt hit_set_none               ; 6FE0
        .dbyt hit_set_none               ; 6FE2
        .dbyt hit_set_none               ; 6FE4
        .dbyt hit_set_none               ; 6FE6
        .dbyt hit_set_none               ; 6FE8

; Reaction list: entry = type, pose, then state +$23 and reaction +$22 for a hit from the front and from behind.
; $FE, pose = every type; $FF without pose = always; $FD = end, no hit. State $FF = no hit, $FC = hold is broken.
hit_set_none:
        .byte $00,$00                    ; 6FEA
        .dbyt body_box_none              ; 6FEC
        .dbyt attack_box_none            ; 6FEE
        .dbyt react_none                 ; 6FF0
react_none:
        .byte $FF,$FF,$FF,$FF,$FF        ; 6FF2  anybody: no hit
        .byte $FD                        ; 6FF7  end of the list

; Poses $00-$07.
hit_pose_00:
        .dbyt hit_set_7004               ; 6FF8
        .dbyt hit_set_700C               ; 6FFA
        .dbyt hit_set_7014               ; 6FFC
        .dbyt hit_set_701C               ; 6FFE
        .dbyt hit_set_7014               ; 7000
        .dbyt hit_set_none               ; 7002
hit_set_7004:
        .byte $01,$00                    ; 7004  attack, damage 0; pose 0-7 (walking into somebody) of players
        .dbyt body_box_17                ; 7006  body box, attack box, reactions
        .dbyt attack_box_01              ; 7008
        .dbyt react_7024                 ; 700A
hit_set_700C:
        .byte $00,$00                    ; 700C
        .dbyt body_box_38                ; 700E
        .dbyt attack_box_none            ; 7010
        .dbyt react_none                 ; 7012
hit_set_7014:
        .byte $00,$00                    ; 7014
        .dbyt body_box_17                ; 7016
        .dbyt attack_box_none            ; 7018
        .dbyt react_none                 ; 701A
hit_set_701C:
        .byte $00,$00                    ; 701C
        .dbyt body_box_31                ; 701E
        .dbyt attack_box_none            ; 7020
        .dbyt react_none                 ; 7022
react_7024:
        .byte $00,$0F,$0C,$00,$FF,$FF    ; 7024  player in pose $0F: from the front grabbed (state $0C); from behind no hit
        .byte $02,$0F,$0C,$00,$FF,$FF    ; 702A  type $02 in pose $0F: from the front grabbed (state $0C); from behind no hit
        .byte $03,$0F,$0C,$00,$FF,$FF    ; 7030  type $03 in pose $0F: from the front grabbed (state $0C); from behind no hit
        .byte $08,$0F,$0C,$00,$FF,$FF    ; 7036  type $08 in pose $0F: from the front grabbed (state $0C); from behind no hit
        .byte $09,$0F,$0C,$00,$FF,$FF    ; 703C  type $09 in pose $0F: from the front grabbed (state $0C); from behind no hit
        .byte $22,$0F,$0C,$00,$FF,$FF    ; 7042  type $22 in pose $0F: from the front grabbed (state $0C); from behind no hit
        .byte $23,$0F,$0C,$00,$FF,$FF    ; 7048  type $23 in pose $0F: from the front grabbed (state $0C); from behind no hit
        .byte $FD                        ; 704E  end of the list
hit_pose_0F:
        .dbyt hit_set_705B               ; 704F
        .dbyt hit_set_7063               ; 7051
        .dbyt hit_set_7063               ; 7053
        .dbyt hit_set_706B               ; 7055
        .dbyt hit_set_7063               ; 7057
        .dbyt hit_set_none               ; 7059
hit_set_705B:
        .byte $00,$00                    ; 705B
        .dbyt body_box_39                ; 705D
        .dbyt attack_box_none            ; 705F
        .dbyt react_none                 ; 7061
hit_set_7063:
        .byte $00,$00                    ; 7063
        .dbyt body_box_16                ; 7065
        .dbyt attack_box_none            ; 7067
        .dbyt react_none                 ; 7069
hit_set_706B:
        .byte $00,$00                    ; 706B
        .dbyt body_box_33                ; 706D
        .dbyt attack_box_none            ; 706F
        .dbyt react_none                 ; 7071
react_7073:
        .byte $FF,$0C,$FF,$FF,$FF        ; 7073  anybody: from the front grabbed (state $0C); from behind no hit
        .byte $FD                        ; 7078  end of the list
hit_pose_11:
        .dbyt hit_set_7085               ; 7079
        .dbyt hit_set_none               ; 707B
        .dbyt hit_set_7085               ; 707D
        .dbyt hit_set_708D               ; 707F
        .dbyt hit_set_7085               ; 7081
        .dbyt hit_set_none               ; 7083
hit_set_7085:
        .byte $00,$00                    ; 7085
        .dbyt body_box_13                ; 7087
        .dbyt attack_box_none            ; 7089
        .dbyt react_7073                 ; 708B
hit_set_708D:
        .byte $00,$00                    ; 708D
        .dbyt body_box_28                ; 708F
        .dbyt attack_box_none            ; 7091
        .dbyt react_7073                 ; 7093
hit_pose_12:
        .dbyt hit_set_7085               ; 7095
        .dbyt hit_set_none               ; 7097
        .dbyt hit_set_7085               ; 7099
        .dbyt hit_set_708D               ; 709B
        .dbyt hit_set_7085               ; 709D
        .dbyt hit_set_none               ; 709F
hit_pose_13:
        .dbyt hit_set_70AD               ; 70A1
        .dbyt hit_set_none               ; 70A3
        .dbyt hit_set_70AD               ; 70A5
        .dbyt hit_set_70B5               ; 70A7
        .dbyt hit_set_70AD               ; 70A9
        .dbyt hit_set_none               ; 70AB
hit_set_70AD:
        .byte $01,$02                    ; 70AD  attack, damage 2; pose $13, $16 of players, type 3, types 8 and up
        .dbyt body_box_13                ; 70AF  body box, attack box, reactions
        .dbyt attack_box_02              ; 70B1
        .dbyt react_70BD                 ; 70B3
hit_set_70B5:
        .byte $01,$02                    ; 70B5  attack, damage 2; pose $13, $16 of types 4-7
        .dbyt body_box_28                ; 70B7  body box, attack box, reactions
        .dbyt attack_box_16              ; 70B9
        .dbyt react_70BD                 ; 70BB
react_70BD:
        .byte $FE,$22,$01,$00,$01,$00    ; 70BD  anybody in pose $22: state 1 (knocked down), reaction 0
        .byte $FE,$23,$01,$00,$01,$00    ; 70C3  anybody in pose $23: state 1 (knocked down), reaction 0
        .byte $FE,$24,$01,$00,$01,$00    ; 70C9  anybody in pose $24: state 1 (knocked down), reaction 0
        .byte $FE,$25,$01,$00,$01,$00    ; 70CF  anybody in pose $25: state 1 (knocked down), reaction 0
        .byte $FE,$26,$01,$00,$01,$00    ; 70D5  anybody in pose $26: state 1 (knocked down), reaction 0
        .byte $00,$5B,$01,$00,$01,$00    ; 70DB  player in pose $5B: state 1 (knocked down), reaction 0
        .byte $03,$5B,$01,$00,$01,$00    ; 70E1  type $03 in pose $5B: state 1 (knocked down), reaction 0
        .byte $08,$5B,$01,$00,$01,$00    ; 70E7  type $08 in pose $5B: state 1 (knocked down), reaction 0
        .byte $09,$5B,$01,$00,$01,$00    ; 70ED  type $09 in pose $5B: state 1 (knocked down), reaction 0
        .byte $22,$5B,$01,$00,$01,$00    ; 70F3  type $22 in pose $5B: state 1 (knocked down), reaction 0
        .byte $23,$5B,$01,$00,$01,$00    ; 70F9  type $23 in pose $5B: state 1 (knocked down), reaction 0
        .byte $03,$59,$01,$00,$01,$00    ; 70FF  type $03 in pose $59: state 1 (knocked down), reaction 0
        .byte $08,$59,$01,$00,$01,$00    ; 7105  type $08 in pose $59: state 1 (knocked down), reaction 0
        .byte $09,$59,$01,$00,$01,$00    ; 710B  type $09 in pose $59: state 1 (knocked down), reaction 0
        .byte $22,$59,$01,$00,$01,$00    ; 7111  type $22 in pose $59: state 1 (knocked down), reaction 0
        .byte $23,$59,$01,$00,$01,$00    ; 7117  type $23 in pose $59: state 1 (knocked down), reaction 0
        .byte $FF,$02,$00,$03,$01        ; 711D  anybody else: from the front state 2 (reels), reaction 0; from behind state 3 (dazed), reaction 1
        .byte $FD                        ; 7122  end of the list
hit_pose_14:
        .dbyt hit_set_7085               ; 7123
        .dbyt hit_set_none               ; 7125
        .dbyt hit_set_7085               ; 7127
        .dbyt hit_set_708D               ; 7129
        .dbyt hit_set_7085               ; 712B
        .dbyt hit_set_none               ; 712D
hit_pose_15:
        .dbyt hit_set_7085               ; 712F
        .dbyt hit_set_none               ; 7131
        .dbyt hit_set_7085               ; 7133
        .dbyt hit_set_708D               ; 7135
        .dbyt hit_set_7085               ; 7137
        .dbyt hit_set_none               ; 7139
hit_pose_16:
        .dbyt hit_set_70AD               ; 713B
        .dbyt hit_set_none               ; 713D
        .dbyt hit_set_70AD               ; 713F
        .dbyt hit_set_70B5               ; 7141
        .dbyt hit_set_70AD               ; 7143
        .dbyt hit_set_none               ; 7145
hit_pose_17:
        .dbyt hit_set_7153               ; 7147
        .dbyt hit_set_715B               ; 7149
        .dbyt hit_set_7153               ; 714B
        .dbyt hit_set_none               ; 714D
        .dbyt hit_set_7153               ; 714F
        .dbyt hit_set_none               ; 7151
hit_set_7153:
        .byte $00,$00                    ; 7153
        .dbyt body_box_02                ; 7155
        .dbyt attack_box_none            ; 7157
        .dbyt react_none                 ; 7159
hit_set_715B:
        .byte $00,$00                    ; 715B
        .dbyt body_box_38                ; 715D
        .dbyt attack_box_none            ; 715F
        .dbyt react_none                 ; 7161
hit_pose_18:
        .dbyt hit_set_716F               ; 7163
        .dbyt hit_set_7177               ; 7165
        .dbyt hit_set_716F               ; 7167
        .dbyt hit_set_none               ; 7169
        .dbyt hit_set_716F               ; 716B
        .dbyt hit_set_none               ; 716D
hit_set_716F:
        .byte $00,$00                    ; 716F
        .dbyt body_box_14                ; 7171
        .dbyt attack_box_none            ; 7173
        .dbyt react_none                 ; 7175
hit_set_7177:
        .byte $00,$00                    ; 7177
        .dbyt body_box_41                ; 7179
        .dbyt attack_box_none            ; 717B
        .dbyt react_none                 ; 717D
hit_pose_19:
        .dbyt hit_set_718B               ; 717F
        .dbyt hit_set_none               ; 7181
        .dbyt hit_set_7193               ; 7183
        .dbyt hit_set_none               ; 7185
        .dbyt hit_set_7193               ; 7187
        .dbyt hit_set_none               ; 7189
hit_set_718B:
        .byte $01,$03                    ; 718B  attack, damage 3; pose $19 of players
        .dbyt body_box_22                ; 718D  body box, attack box, reactions
        .dbyt attack_box_03              ; 718F
        .dbyt react_71A1                 ; 7191
hit_set_7193:
        .byte $01,$03                    ; 7193  attack, damage 3; pose $19 of type 3, types 8 and up
        .dbyt body_box_22                ; 7195  body box, attack box, reactions
        .dbyt attack_box_03              ; 7197
        .dbyt react_719B                 ; 7199
react_719B:
        .byte $FF,$01,$00,$01,$01        ; 719B  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 71A0  end of the list
react_71A1:
        .byte $03,$59,$FC,$00,$FC,$01    ; 71A1  type $03 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $08,$59,$FC,$00,$FC,$01    ; 71A7  type $08 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $09,$59,$FC,$00,$FC,$01    ; 71AD  type $09 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $22,$59,$FC,$00,$FC,$01    ; 71B3  type $22 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $23,$59,$FC,$00,$FC,$01    ; 71B9  type $23 in pose $59: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $03,$5B,$FC,$00,$FC,$01    ; 71BF  type $03 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $08,$5B,$FC,$00,$FC,$01    ; 71C5  type $08 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $09,$5B,$FC,$00,$FC,$01    ; 71CB  type $09 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $22,$5B,$FC,$00,$FC,$01    ; 71D1  type $22 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $23,$5B,$FC,$00,$FC,$01    ; 71D7  type $23 in pose $5B: from the front the hold breaks, both fall, reaction 0; from behind the hold breaks, both fall, reaction 1
        .byte $FF,$01,$00,$01,$01        ; 71DD  anybody else: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 71E2  end of the list
hit_pose_1A:
        .dbyt hit_set_71EF               ; 71E3
        .dbyt hit_set_none               ; 71E5
        .dbyt hit_set_71EF               ; 71E7
        .dbyt hit_set_none               ; 71E9
        .dbyt hit_set_none               ; 71EB
        .dbyt hit_set_none               ; 71ED
hit_set_71EF:
        .byte $01,$00                    ; 71EF  attack, damage 0; pose $1A of players, type 3
        .dbyt body_box_15                ; 71F1  body box, attack box, reactions
        .dbyt attack_box_none            ; 71F3
        .dbyt react_none                 ; 71F5
hit_pose_1B:
        .dbyt hit_set_7203               ; 71F7
        .dbyt hit_set_none               ; 71F9
        .dbyt hit_set_7203               ; 71FB
        .dbyt hit_set_none               ; 71FD
        .dbyt hit_set_none               ; 71FF
        .dbyt hit_set_none               ; 7201
hit_set_7203:
        .byte $01,$03                    ; 7203  attack, damage 3; pose $1B of players, type 3
        .dbyt body_box_03                ; 7205  body box, attack box, reactions
        .dbyt attack_box_04              ; 7207
        .dbyt react_719B                 ; 7209
hit_pose_1C:
        .dbyt hit_set_7217               ; 720B
        .dbyt hit_set_none               ; 720D
        .dbyt hit_set_7217               ; 720F
        .dbyt hit_set_none               ; 7211
        .dbyt hit_set_none               ; 7213
        .dbyt hit_set_none               ; 7215
hit_set_7217:
        .byte $00,$00                    ; 7217
        .dbyt body_box_16                ; 7219
        .dbyt attack_box_none            ; 721B
        .dbyt react_none                 ; 721D
hit_pose_1D:
        .dbyt hit_set_722B               ; 721F
        .dbyt hit_set_7233               ; 7221
        .dbyt hit_set_722B               ; 7223
        .dbyt hit_set_none               ; 7225
        .dbyt hit_set_none               ; 7227
        .dbyt hit_set_none               ; 7229
hit_set_722B:
        .byte $01,$05                    ; 722B  attack, damage 5; pose $1D of players, type 3
        .dbyt body_box_17                ; 722D  body box, attack box, reactions
        .dbyt attack_box_05              ; 722F
        .dbyt react_723B                 ; 7231
hit_set_7233:
        .byte $00,$00                    ; 7233
        .dbyt body_box_38                ; 7235
        .dbyt attack_box_none            ; 7237
        .dbyt react_none                 ; 7239
react_723B:
        .byte $FF,$01,$01,$01,$01        ; 723B  anybody: state 1 (knocked down), reaction 1
        .byte $FD                        ; 7240  end of the list
hit_pose_1E:
        .dbyt hit_set_724D               ; 7241
        .dbyt hit_set_7233               ; 7243
        .dbyt hit_set_724D               ; 7245
        .dbyt hit_set_none               ; 7247
        .dbyt hit_set_none               ; 7249
        .dbyt hit_set_none               ; 724B
hit_set_724D:
        .byte $00,$00                    ; 724D
        .dbyt body_box_18                ; 724F
        .dbyt attack_box_none            ; 7251
        .dbyt react_none                 ; 7253
hit_pose_1F:
        .dbyt hit_set_7261               ; 7255
        .dbyt hit_set_7233               ; 7257
        .dbyt hit_set_7261               ; 7259
        .dbyt hit_set_none               ; 725B
        .dbyt hit_set_none               ; 725D
        .dbyt hit_set_none               ; 725F
hit_set_7261:
        .byte $01,$03                    ; 7261  attack, damage 3; pose $1F of players, type 3
        .dbyt body_box_18                ; 7263  body box, attack box, reactions
        .dbyt attack_box_06              ; 7265
        .dbyt react_7269                 ; 7267
react_7269:
        .byte $FE,$59,$01,$01,$FF,$00    ; 7269  anybody in pose $59: from the front state 1 (knocked down), reaction 1; from behind no hit
        .byte $FE,$5B,$01,$01,$FF,$00    ; 726F  anybody in pose $5B: from the front state 1 (knocked down), reaction 1; from behind no hit
        .byte $FF,$03,$00,$03,$01        ; 7275  anybody else: from the front state 3 (dazed), reaction 0; from behind state 3 (dazed), reaction 1
        .byte $FD                        ; 727A  end of the list
hit_pose_20:
        .dbyt hit_set_7287               ; 727B
        .dbyt hit_set_728F               ; 727D
        .dbyt hit_set_7287               ; 727F
        .dbyt hit_set_none               ; 7281
        .dbyt hit_set_none               ; 7283
        .dbyt hit_set_none               ; 7285
hit_set_7287:
        .byte $00,$00                    ; 7287
        .dbyt body_box_11                ; 7289
        .dbyt attack_box_none            ; 728B
        .dbyt react_none                 ; 728D
hit_set_728F:
        .byte $00,$00                    ; 728F
        .dbyt body_box_42                ; 7291
        .dbyt attack_box_none            ; 7293
        .dbyt react_none                 ; 7295
hit_pose_21:
        .dbyt hit_set_72A3               ; 7297
        .dbyt hit_set_7233               ; 7299
        .dbyt hit_set_72A3               ; 729B
        .dbyt hit_set_none               ; 729D
        .dbyt hit_set_none               ; 729F
        .dbyt hit_set_none               ; 72A1
hit_set_72A3:
        .byte $01,$01                    ; 72A3  attack, damage 1; pose $21 of players, type 3
        .dbyt body_box_16                ; 72A5  body box, attack box, reactions
        .dbyt attack_box_07              ; 72A7
        .dbyt react_72AB                 ; 72A9
react_72AB:
        .byte $FF,$03,$00,$03,$01        ; 72AB  anybody: from the front state 3 (dazed), reaction 0; from behind state 3 (dazed), reaction 1
        .byte $FD                        ; 72B0  end of the list
hit_pose_22:
        .dbyt hit_set_72BD               ; 72B1
        .dbyt hit_set_7233               ; 72B3
        .dbyt hit_set_72BD               ; 72B5
        .dbyt hit_set_none               ; 72B7
        .dbyt hit_set_72BD               ; 72B9
        .dbyt hit_set_none               ; 72BB
hit_set_72BD:
        .byte $00,$00                    ; 72BD
        .dbyt body_box_17                ; 72BF
        .dbyt attack_box_none            ; 72C1
        .dbyt react_none                 ; 72C3
hit_pose_23:
        .dbyt hit_set_72BD               ; 72C5
        .dbyt hit_set_72D1               ; 72C7
        .dbyt hit_set_72BD               ; 72C9
        .dbyt hit_set_none               ; 72CB
        .dbyt hit_set_72BD               ; 72CD
        .dbyt hit_set_none               ; 72CF
hit_set_72D1:
        .byte $01,$01                    ; 72D1  attack, damage 1; pose $23 of type 2
        .dbyt body_box_38                ; 72D3  body box, attack box, reactions
        .dbyt attack_box_19              ; 72D5
        .dbyt react_72D9                 ; 72D7
react_72D9:
        .byte $FF,$01,$00,$01,$01        ; 72D9  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 72DE  end of the list
hit_pose_24:
        .dbyt hit_set_72BD               ; 72DF
        .dbyt hit_set_7233               ; 72E1
        .dbyt hit_set_72BD               ; 72E3
        .dbyt hit_set_none               ; 72E5
        .dbyt hit_set_72BD               ; 72E7
        .dbyt hit_set_none               ; 72E9
hit_pose_25:
        .dbyt hit_set_72F7               ; 72EB
        .dbyt hit_set_7233               ; 72ED
        .dbyt hit_set_72F7               ; 72EF
        .dbyt hit_set_none               ; 72F1
        .dbyt hit_set_72F7               ; 72F3
        .dbyt hit_set_none               ; 72F5
hit_set_72F7:
        .byte $00,$00                    ; 72F7
        .dbyt body_box_04                ; 72F9
        .dbyt attack_box_none            ; 72FB
        .dbyt react_none                 ; 72FD
hit_pose_26:
        .dbyt hit_set_730B               ; 72FF
        .dbyt hit_set_7313               ; 7301
        .dbyt hit_set_730B               ; 7303
        .dbyt hit_set_none               ; 7305
        .dbyt hit_set_730B               ; 7307
        .dbyt hit_set_none               ; 7309
hit_set_730B:
        .byte $00,$00                    ; 730B
        .dbyt body_box_05                ; 730D
        .dbyt attack_box_none            ; 730F
        .dbyt react_none                 ; 7311
hit_set_7313:
        .byte $01,$00                    ; 7313  attack, damage 0; pose $26 of type 2
        .dbyt body_box_38                ; 7315  body box, attack box, reactions
        .dbyt attack_box_20              ; 7317
        .dbyt react_731B                 ; 7319
react_731B:
        .byte $00,$1F,$01,$09,$FF,$FF    ; 731B  player in pose $1F: from the front state 1 (knocked down), reaction 9; from behind no hit
        .byte $00,$3A,$01,$09,$FF,$FF    ; 7321  player in pose $3A: from the front state 1 (knocked down), reaction 9; from behind no hit
        .byte $FD                        ; 7327  end of the list
hit_pose_27:
        .dbyt hit_set_7334               ; 7328
        .dbyt hit_set_733C               ; 732A
        .dbyt hit_set_7334               ; 732C
        .dbyt hit_set_none               ; 732E
        .dbyt hit_set_7334               ; 7330
        .dbyt hit_set_none               ; 7332
hit_set_7334:
        .byte $00,$00                    ; 7334
        .dbyt body_box_16                ; 7336
        .dbyt attack_box_none            ; 7338
        .dbyt react_none                 ; 733A
hit_set_733C:
        .byte $00,$00                    ; 733C
        .dbyt body_box_43                ; 733E
        .dbyt attack_box_none            ; 7340
        .dbyt react_none                 ; 7342
hit_pose_28:
        .dbyt hit_set_7350               ; 7344
        .dbyt hit_set_7358               ; 7346
        .dbyt hit_set_7350               ; 7348
        .dbyt hit_set_none               ; 734A
        .dbyt hit_set_7350               ; 734C
        .dbyt hit_set_none               ; 734E
hit_set_7350:
        .byte $00,$00                    ; 7350
        .dbyt body_box_16                ; 7352
        .dbyt attack_box_none            ; 7354
        .dbyt react_none                 ; 7356
hit_set_7358:
        .byte $01,$04                    ; 7358  attack, damage 4; pose $28 of type 2
        .dbyt body_box_44                ; 735A  body box, attack box, reactions
        .dbyt attack_box_21              ; 735C
        .dbyt react_7360                 ; 735E
react_7360:
        .byte $FF,$01,$00,$01,$01        ; 7360  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 7365  end of the list
hit_pose_29:
        .dbyt hit_set_7372               ; 7366
        .dbyt hit_set_none               ; 7368
        .dbyt hit_set_7372               ; 736A
        .dbyt hit_set_none               ; 736C
        .dbyt hit_set_7372               ; 736E
        .dbyt hit_set_none               ; 7370
hit_set_7372:
        .byte $00,$00                    ; 7372
        .dbyt body_box_16                ; 7374
        .dbyt attack_box_none            ; 7376
        .dbyt react_none                 ; 7378
hit_pose_2C:
        .dbyt hit_set_7386               ; 737A
        .dbyt hit_set_none               ; 737C
        .dbyt hit_set_7386               ; 737E
        .dbyt hit_set_738E               ; 7380
        .dbyt hit_set_7396               ; 7382
        .dbyt hit_set_none               ; 7384
hit_set_7386:
        .byte $00,$00                    ; 7386
        .dbyt body_box_16                ; 7388
        .dbyt attack_box_none            ; 738A
        .dbyt react_none                 ; 738C
hit_set_738E:
        .byte $00,$00                    ; 738E
        .dbyt body_box_35                ; 7390
        .dbyt attack_box_none            ; 7392
        .dbyt react_none                 ; 7394
hit_set_7396:
        .byte $00,$00                    ; 7396
        .dbyt body_box_37                ; 7398
        .dbyt attack_box_none            ; 739A
        .dbyt react_none                 ; 739C
hit_pose_2D:
        .dbyt hit_set_73AA               ; 739E
        .dbyt hit_set_none               ; 73A0
        .dbyt hit_set_73AA               ; 73A2
        .dbyt hit_set_738E               ; 73A4
        .dbyt hit_set_7396               ; 73A6
        .dbyt hit_set_none               ; 73A8
hit_set_73AA:
        .byte $01,$06                    ; 73AA  attack, damage 6; pose $2D of players, type 3
        .dbyt body_box_07                ; 73AC  body box, attack box, reactions
        .dbyt attack_box_09              ; 73AE
        .dbyt react_73B2                 ; 73B0
react_73B2:
        .byte $FF,$01,$00,$01,$01        ; 73B2  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 73B7  end of the list
hit_pose_2E:
        .dbyt hit_set_73C4               ; 73B8
        .dbyt hit_set_none               ; 73BA
        .dbyt hit_set_73C4               ; 73BC
        .dbyt hit_set_73CC               ; 73BE
        .dbyt hit_set_73D4               ; 73C0
        .dbyt hit_set_none               ; 73C2
hit_set_73C4:
        .byte $00,$00                    ; 73C4
        .dbyt body_box_17                ; 73C6
        .dbyt attack_box_none            ; 73C8
        .dbyt react_none                 ; 73CA
hit_set_73CC:
        .byte $01,$01                    ; 73CC  attack, damage 1; pose $2E of types 4-7
        .dbyt body_box_35                ; 73CE  body box, attack box, reactions
        .dbyt attack_box_15              ; 73D0
        .dbyt react_73DC                 ; 73D2
hit_set_73D4:
        .byte $01,$01                    ; 73D4  attack, damage 1; pose $2E of types 8 and up
        .dbyt body_box_37                ; 73D6  body box, attack box, reactions
        .dbyt attack_box_18              ; 73D8
        .dbyt react_73E2                 ; 73DA
react_73DC:
        .byte $FF,$01,$00,$01,$01        ; 73DC  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 73E1  end of the list
react_73E2:
        .byte $FF,$03,$00,$01,$01        ; 73E2  anybody: from the front state 3 (dazed), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 73E7  end of the list
hit_pose_2F:
        .dbyt hit_set_73F4               ; 73E8
        .dbyt hit_set_none               ; 73EA
        .dbyt hit_set_73F4               ; 73EC
        .dbyt hit_set_none               ; 73EE
        .dbyt hit_set_73FC               ; 73F0
        .dbyt hit_set_none               ; 73F2
hit_set_73F4:
        .byte $01,$01                    ; 73F4  attack, damage 1; pose $2F of players, type 3
        .dbyt body_box_16                ; 73F6  body box, attack box, reactions
        .dbyt attack_box_14              ; 73F8
        .dbyt react_7404                 ; 73FA
hit_set_73FC:
        .byte $00,$00                    ; 73FC
        .dbyt body_box_16                ; 73FE
        .dbyt attack_box_none            ; 7400
        .dbyt react_none                 ; 7402
react_7404:
        .byte $FF,$03,$00,$01,$01        ; 7404  anybody: from the front state 3 (dazed), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 7409  end of the list
hit_pose_30:
        .dbyt hit_set_7416               ; 740A
        .dbyt hit_set_none               ; 740C
        .dbyt hit_set_7416               ; 740E
        .dbyt hit_set_none               ; 7410
        .dbyt hit_set_7416               ; 7412
        .dbyt hit_set_none               ; 7414
hit_set_7416:
        .byte $00,$00                    ; 7416
        .dbyt body_box_03                ; 7418
        .dbyt attack_box_none            ; 741A
        .dbyt react_none                 ; 741C
hit_pose_31:
        .dbyt hit_set_742A               ; 741E
        .dbyt hit_set_none               ; 7420
        .dbyt hit_set_742A               ; 7422
        .dbyt hit_set_none               ; 7424
        .dbyt hit_set_742A               ; 7426
        .dbyt hit_set_none               ; 7428
hit_set_742A:
        .byte $00,$00                    ; 742A
        .dbyt body_box_15                ; 742C
        .dbyt attack_box_none            ; 742E
        .dbyt react_none                 ; 7430
hit_pose_32:
        .dbyt hit_set_743E               ; 7432
        .dbyt hit_set_none               ; 7434
        .dbyt hit_set_743E               ; 7436
        .dbyt hit_set_none               ; 7438
        .dbyt hit_set_743E               ; 743A
        .dbyt hit_set_none               ; 743C
hit_set_743E:
        .byte $00,$00                    ; 743E
        .dbyt body_box_04                ; 7440
        .dbyt attack_box_none            ; 7442
        .dbyt react_none                 ; 7444
hit_pose_33:
        .dbyt hit_set_7452               ; 7446
        .dbyt hit_set_none               ; 7448
        .dbyt hit_set_7452               ; 744A
        .dbyt hit_set_none               ; 744C
        .dbyt hit_set_7452               ; 744E
        .dbyt hit_set_none               ; 7450
hit_set_7452:
        .byte $00,$00                    ; 7452
        .dbyt body_box_17                ; 7454
        .dbyt attack_box_none            ; 7456
        .dbyt react_none                 ; 7458
hit_pose_34:
        .dbyt hit_set_none               ; 745A
        .dbyt hit_set_none               ; 745C
        .dbyt hit_set_7466               ; 745E
        .dbyt hit_set_none               ; 7460
        .dbyt hit_set_none               ; 7462
        .dbyt hit_set_none               ; 7464
hit_set_7466:
        .byte $00,$00                    ; 7466
        .dbyt body_box_26                ; 7468
        .dbyt attack_box_none            ; 746A
        .dbyt react_none                 ; 746C
hit_pose_35:
        .dbyt hit_set_none               ; 746E
        .dbyt hit_set_none               ; 7470
        .dbyt hit_set_none               ; 7472
        .dbyt hit_set_747A               ; 7474
        .dbyt hit_set_none               ; 7476
        .dbyt hit_set_none               ; 7478
hit_set_747A:
        .byte $00,$00                    ; 747A
        .dbyt body_box_31                ; 747C
        .dbyt attack_box_none            ; 747E
        .dbyt react_none                 ; 7480
hit_pose_36:
        .dbyt hit_set_748E               ; 7482
        .dbyt hit_set_none               ; 7484
        .dbyt hit_set_748E               ; 7486
        .dbyt hit_set_7496               ; 7488
        .dbyt hit_set_none               ; 748A
        .dbyt hit_set_none               ; 748C
hit_set_748E:
        .byte $00,$00                    ; 748E
        .dbyt body_box_08                ; 7490
        .dbyt attack_box_none            ; 7492
        .dbyt react_none                 ; 7494
hit_set_7496:
        .byte $00,$00                    ; 7496
        .dbyt body_box_31                ; 7498
        .dbyt attack_box_none            ; 749A
        .dbyt react_none                 ; 749C
hit_pose_37:
        .dbyt hit_set_74AA               ; 749E
        .dbyt hit_set_none               ; 74A0
        .dbyt hit_set_74AA               ; 74A2
        .dbyt hit_set_74B2               ; 74A4
        .dbyt hit_set_none               ; 74A6
        .dbyt hit_set_none               ; 74A8
hit_set_74AA:
        .byte $01,$03                    ; 74AA  attack, damage 3; pose $37 of players, type 3
        .dbyt body_box_08                ; 74AC  body box, attack box, reactions
        .dbyt attack_box_10              ; 74AE
        .dbyt react_74BA                 ; 74B0
hit_set_74B2:
        .byte $00,$00                    ; 74B2
        .dbyt body_box_31                ; 74B4
        .dbyt attack_box_none            ; 74B6
        .dbyt react_none                 ; 74B8
react_74BA:
        .byte $FF,$01,$00,$01,$01        ; 74BA  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 74BF  end of the list
hit_pose_38:
        .dbyt hit_set_74CC               ; 74C0
        .dbyt hit_set_none               ; 74C2
        .dbyt hit_set_74CC               ; 74C4
        .dbyt hit_set_none               ; 74C6
        .dbyt hit_set_none               ; 74C8
        .dbyt hit_set_none               ; 74CA
hit_set_74CC:
        .byte $00,$00                    ; 74CC
        .dbyt body_box_15                ; 74CE
        .dbyt attack_box_none            ; 74D0
        .dbyt react_none                 ; 74D2
hit_pose_39:
        .dbyt hit_set_74E0               ; 74D4
        .dbyt hit_set_none               ; 74D6
        .dbyt hit_set_74E0               ; 74D8
        .dbyt hit_set_none               ; 74DA
        .dbyt hit_set_none               ; 74DC
        .dbyt hit_set_none               ; 74DE
hit_set_74E0:
        .byte $00,$00                    ; 74E0
        .dbyt body_box_23                ; 74E2
        .dbyt attack_box_none            ; 74E4
        .dbyt react_none                 ; 74E6
hit_pose_3A:
        .dbyt hit_set_74F4               ; 74E8
        .dbyt hit_set_none               ; 74EA
        .dbyt hit_set_74FC               ; 74EC
        .dbyt hit_set_none               ; 74EE
        .dbyt hit_set_none               ; 74F0
        .dbyt hit_set_none               ; 74F2
hit_set_74F4:
        .byte $01,$04                    ; 74F4  attack, damage 4; pose $3A of players
        .dbyt body_box_24                ; 74F6  body box, attack box, reactions
        .dbyt attack_box_11              ; 74F8
        .dbyt react_750A                 ; 74FA
hit_set_74FC:
        .byte $01,$04                    ; 74FC  attack, damage 4; pose $3A of type 3
        .dbyt body_box_24                ; 74FE  body box, attack box, reactions
        .dbyt attack_box_11              ; 7500
        .dbyt react_7504                 ; 7502
react_7504:
        .byte $FF,$01,$00,$01,$01        ; 7504  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 7509  end of the list
react_750A:
        .byte $FF,$01,$00,$01,$01        ; 750A  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 750F  end of the list
hit_pose_3B:
        .dbyt hit_set_751C               ; 7510
        .dbyt hit_set_none               ; 7512
        .dbyt hit_set_751C               ; 7514
        .dbyt hit_set_none               ; 7516
        .dbyt hit_set_none               ; 7518
        .dbyt hit_set_none               ; 751A
hit_set_751C:
        .byte $00,$00                    ; 751C
        .dbyt body_box_16                ; 751E
        .dbyt attack_box_none            ; 7520
        .dbyt react_none                 ; 7522
hit_pose_41:
        .dbyt hit_set_7530               ; 7524
        .dbyt hit_set_none               ; 7526
        .dbyt hit_set_7530               ; 7528
        .dbyt hit_set_none               ; 752A
        .dbyt hit_set_7530               ; 752C
        .dbyt hit_set_none               ; 752E
hit_set_7530:
        .byte $00,$00                    ; 7530
        .dbyt body_box_21                ; 7532
        .dbyt attack_box_none            ; 7534
        .dbyt react_none                 ; 7536
hit_pose_43:
        .dbyt hit_set_7544               ; 7538
        .dbyt hit_set_none               ; 753A
        .dbyt hit_set_7544               ; 753C
        .dbyt hit_set_754C               ; 753E
        .dbyt hit_set_7544               ; 7540
        .dbyt hit_set_none               ; 7542
hit_set_7544:
        .byte $00,$00                    ; 7544
        .dbyt body_box_03                ; 7546
        .dbyt attack_box_none            ; 7548
        .dbyt react_none                 ; 754A
hit_set_754C:
        .byte $00,$00                    ; 754C
        .dbyt body_box_29                ; 754E
        .dbyt attack_box_none            ; 7550
        .dbyt react_none                 ; 7552
hit_pose_44:
        .dbyt hit_set_7560               ; 7554
        .dbyt hit_set_none               ; 7556
        .dbyt hit_set_7560               ; 7558
        .dbyt hit_set_7568               ; 755A
        .dbyt hit_set_7560               ; 755C
        .dbyt hit_set_none               ; 755E
hit_set_7560:
        .byte $00,$00                    ; 7560
        .dbyt body_box_03                ; 7562
        .dbyt attack_box_none            ; 7564
        .dbyt react_none                 ; 7566
hit_set_7568:
        .byte $00,$00                    ; 7568
        .dbyt body_box_25                ; 756A
        .dbyt attack_box_none            ; 756C
        .dbyt react_none                 ; 756E
hit_pose_45:
        .dbyt hit_set_757C               ; 7570
        .dbyt hit_set_none               ; 7572
        .dbyt hit_set_757C               ; 7574
        .dbyt hit_set_none               ; 7576
        .dbyt hit_set_757C               ; 7578
        .dbyt hit_set_none               ; 757A
hit_set_757C:
        .byte $01,$05                    ; 757C  attack, damage 5; pose $45 of players, type 3, types 8 and up
        .dbyt body_box_12                ; 757E  body box, attack box, reactions
        .dbyt attack_box_12              ; 7580
        .dbyt react_7584                 ; 7582
react_7584:
        .byte $03,$59,$01,$01,$FC,$00    ; 7584  type $03 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $08,$59,$01,$01,$FC,$00    ; 758A  type $08 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $09,$59,$01,$01,$FC,$00    ; 7590  type $09 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $22,$59,$01,$01,$FC,$00    ; 7596  type $22 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $23,$59,$01,$01,$FC,$00    ; 759C  type $23 in pose $59: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $03,$5B,$01,$01,$FC,$00    ; 75A2  type $03 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $08,$5B,$01,$01,$FC,$00    ; 75A8  type $08 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $09,$5B,$01,$01,$FC,$00    ; 75AE  type $09 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $22,$5B,$01,$01,$FC,$00    ; 75B4  type $22 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $23,$5B,$01,$01,$FC,$00    ; 75BA  type $23 in pose $5B: from the front state 1 (knocked down), reaction 1; from behind the hold breaks, both fall, reaction 0
        .byte $FF,$01,$00,$01,$01        ; 75C0  anybody else: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 75C5  end of the list
hit_pose_46:
        .dbyt hit_set_75D2               ; 75C6
        .dbyt hit_set_none               ; 75C8
        .dbyt hit_set_75D2               ; 75CA
        .dbyt hit_set_75DA               ; 75CC
        .dbyt hit_set_75D2               ; 75CE
        .dbyt hit_set_none               ; 75D0
hit_set_75D2:
        .byte $00,$00                    ; 75D2
        .dbyt body_box_03                ; 75D4
        .dbyt attack_box_none            ; 75D6
        .dbyt react_none                 ; 75D8
hit_set_75DA:
        .byte $01,$01                    ; 75DA  attack, damage 1; pose $46 of types 4-7
        .dbyt body_box_27                ; 75DC  body box, attack box, reactions
        .dbyt attack_box_17              ; 75DE
        .dbyt react_75E2                 ; 75E0
react_75E2:
        .byte $FF,$01,$00,$01,$01        ; 75E2  anybody: from the front state 1 (knocked down), reaction 0; from behind state 1 (knocked down), reaction 1
        .byte $FD                        ; 75E7  end of the list
hit_pose_47:
        .dbyt hit_set_75F4               ; 75E8
        .dbyt hit_set_none               ; 75EA
        .dbyt hit_set_75F4               ; 75EC
        .dbyt hit_set_75FC               ; 75EE
        .dbyt hit_set_75F4               ; 75F0
        .dbyt hit_set_none               ; 75F2
hit_set_75F4:
        .byte $00,$00                    ; 75F4
        .dbyt body_box_19                ; 75F6
        .dbyt attack_box_none            ; 75F8
        .dbyt react_none                 ; 75FA
hit_set_75FC:
        .byte $00,$00                    ; 75FC
        .dbyt body_box_32                ; 75FE
        .dbyt attack_box_none            ; 7600
        .dbyt react_none                 ; 7602
hit_pose_48:
        .dbyt hit_set_7610               ; 7604
        .dbyt hit_set_none               ; 7606
        .dbyt hit_set_7610               ; 7608
        .dbyt hit_set_7618               ; 760A
        .dbyt hit_set_7610               ; 760C
        .dbyt hit_set_none               ; 760E
hit_set_7610:
        .byte $00,$00                    ; 7610
        .dbyt body_box_20                ; 7612
        .dbyt attack_box_none            ; 7614
        .dbyt react_none                 ; 7616
hit_set_7618:
        .byte $00,$00                    ; 7618
        .dbyt body_box_33                ; 761A
        .dbyt attack_box_none            ; 761C
        .dbyt react_none                 ; 761E
hit_pose_49:
        .dbyt hit_set_762C               ; 7620
        .dbyt hit_set_none               ; 7622
        .dbyt hit_set_762C               ; 7624
        .dbyt hit_set_7634               ; 7626
        .dbyt hit_set_762C               ; 7628
        .dbyt hit_set_none               ; 762A
hit_set_762C:
        .byte $00,$00                    ; 762C
        .dbyt body_box_12                ; 762E
        .dbyt attack_box_none            ; 7630
        .dbyt react_none                 ; 7632
hit_set_7634:
        .byte $00,$00                    ; 7634
        .dbyt body_box_36                ; 7636
        .dbyt attack_box_none            ; 7638
        .dbyt react_none                 ; 763A
hit_pose_4A:
        .dbyt hit_set_7648               ; 763C
        .dbyt hit_set_none               ; 763E
        .dbyt hit_set_7648               ; 7640
        .dbyt hit_set_7650               ; 7642
        .dbyt hit_set_7648               ; 7644
        .dbyt hit_set_none               ; 7646
hit_set_7648:
        .byte $00,$00                    ; 7648
        .dbyt body_box_16                ; 764A
        .dbyt attack_box_none            ; 764C
        .dbyt react_none                 ; 764E
hit_set_7650:
        .byte $00,$00                    ; 7650
        .dbyt body_box_34                ; 7652
        .dbyt attack_box_none            ; 7654
        .dbyt react_none                 ; 7656
hit_pose_4B:
        .dbyt hit_set_7664               ; 7658
        .dbyt hit_set_none               ; 765A
        .dbyt hit_set_7664               ; 765C
        .dbyt hit_set_7650               ; 765E
        .dbyt hit_set_7664               ; 7660
        .dbyt hit_set_none               ; 7662
hit_set_7664:
        .byte $00,$00                    ; 7664
        .dbyt body_box_16                ; 7666
        .dbyt attack_box_none            ; 7668
        .dbyt react_none                 ; 766A
hit_pose_4C:
        .dbyt hit_set_7678               ; 766C
        .dbyt hit_set_none               ; 766E
        .dbyt hit_set_7678               ; 7670
        .dbyt hit_set_7650               ; 7672
        .dbyt hit_set_7678               ; 7674
        .dbyt hit_set_none               ; 7676
hit_set_7678:
        .byte $00,$00                    ; 7678
        .dbyt body_box_16                ; 767A
        .dbyt attack_box_none            ; 767C
        .dbyt react_none                 ; 767E
hit_pose_4D:
        .dbyt hit_set_768C               ; 7680
        .dbyt hit_set_none               ; 7682
        .dbyt hit_set_768C               ; 7684
        .dbyt hit_set_7650               ; 7686
        .dbyt hit_set_768C               ; 7688
        .dbyt hit_set_none               ; 768A
hit_set_768C:
        .byte $00,$00                    ; 768C
        .dbyt body_box_16                ; 768E
        .dbyt attack_box_none            ; 7690
        .dbyt react_none                 ; 7692
hit_pose_4E:
        .dbyt hit_set_76A0               ; 7694
        .dbyt hit_set_none               ; 7696
        .dbyt hit_set_76A0               ; 7698
        .dbyt hit_set_7650               ; 769A
        .dbyt hit_set_76A0               ; 769C
        .dbyt hit_set_none               ; 769E
hit_set_76A0:
        .byte $00,$00                    ; 76A0
        .dbyt body_box_16                ; 76A2
        .dbyt attack_box_none            ; 76A4
        .dbyt react_none                 ; 76A6
hit_pose_4F:
        .dbyt hit_set_76B4               ; 76A8
        .dbyt hit_set_none               ; 76AA
        .dbyt hit_set_76B4               ; 76AC
        .dbyt hit_set_7650               ; 76AE
        .dbyt hit_set_76B4               ; 76B0
        .dbyt hit_set_none               ; 76B2
hit_set_76B4:
        .byte $00,$00                    ; 76B4
        .dbyt body_box_16                ; 76B6
        .dbyt attack_box_none            ; 76B8
        .dbyt react_none                 ; 76BA
hit_pose_50:
        .dbyt hit_set_76C8               ; 76BC
        .dbyt hit_set_none               ; 76BE
        .dbyt hit_set_76C8               ; 76C0
        .dbyt hit_set_7650               ; 76C2
        .dbyt hit_set_76C8               ; 76C4
        .dbyt hit_set_none               ; 76C6
hit_set_76C8:
        .byte $00,$00                    ; 76C8
        .dbyt body_box_16                ; 76CA
        .dbyt attack_box_none            ; 76CC
        .dbyt react_none                 ; 76CE
hit_pose_51:
        .dbyt hit_set_76DC               ; 76D0
        .dbyt hit_set_none               ; 76D2
        .dbyt hit_set_76DC               ; 76D4
        .dbyt hit_set_7650               ; 76D6
        .dbyt hit_set_76DC               ; 76D8
        .dbyt hit_set_none               ; 76DA
hit_set_76DC:
        .byte $00,$00                    ; 76DC
        .dbyt body_box_16                ; 76DE
        .dbyt attack_box_none            ; 76E0
        .dbyt react_none                 ; 76E2
hit_pose_52:
        .dbyt hit_set_76F0               ; 76E4
        .dbyt hit_set_none               ; 76E6
        .dbyt hit_set_76F0               ; 76E8
        .dbyt hit_set_7650               ; 76EA
        .dbyt hit_set_76F0               ; 76EC
        .dbyt hit_set_none               ; 76EE
hit_set_76F0:
        .byte $00,$00                    ; 76F0
        .dbyt body_box_09                ; 76F2
        .dbyt attack_box_none            ; 76F4
        .dbyt react_none                 ; 76F6

; Poses $53-$56.
hit_pose_53:
        .dbyt hit_set_773C               ; 76F8
        .dbyt hit_set_none               ; 76FA
        .dbyt hit_set_773C               ; 76FC
        .dbyt hit_set_none               ; 76FE
        .dbyt hit_set_773C               ; 7700
        .dbyt hit_set_none               ; 7702

; Not referenced.
        .byte $00,$00                    ; 7704
        .dbyt body_box_none              ; 7706
        .dbyt attack_box_none            ; 7708
        .dbyt react_none                 ; 770A

; Pose list that hit_pose_tbl does not refer to.
hit_pose_x770C:
        .dbyt hit_set_none               ; 770C
        .dbyt hit_set_none               ; 770E
        .dbyt hit_set_none               ; 7710
        .dbyt hit_set_none               ; 7712
        .dbyt hit_set_none               ; 7714
        .dbyt hit_set_none               ; 7716

; Pose list that hit_pose_tbl does not refer to.
hit_pose_x7718:
        .dbyt hit_set_none               ; 7718
        .dbyt hit_set_none               ; 771A
        .dbyt hit_set_none               ; 771C
        .dbyt hit_set_none               ; 771E
        .dbyt hit_set_none               ; 7720
        .dbyt hit_set_none               ; 7722

; Pose list that hit_pose_tbl does not refer to.
hit_pose_x7724:
        .dbyt hit_set_none               ; 7724
        .dbyt hit_set_none               ; 7726
        .dbyt hit_set_none               ; 7728
        .dbyt hit_set_none               ; 772A
        .dbyt hit_set_none               ; 772C
        .dbyt hit_set_none               ; 772E

; Poses $59, $5F-$62.
hit_pose_59:
        .dbyt hit_set_773C               ; 7730
        .dbyt hit_set_none               ; 7732
        .dbyt hit_set_773C               ; 7734
        .dbyt hit_set_none               ; 7736
        .dbyt hit_set_773C               ; 7738
        .dbyt hit_set_none               ; 773A
hit_set_773C:
        .byte $00,$00                    ; 773C
        .dbyt body_box_10                ; 773E
        .dbyt attack_box_none            ; 7740
        .dbyt react_none                 ; 7742
hit_pose_5A:
        .dbyt hit_set_773C               ; 7744
        .dbyt hit_set_none               ; 7746
        .dbyt hit_set_773C               ; 7748
        .dbyt hit_set_none               ; 774A
        .dbyt hit_set_773C               ; 774C
        .dbyt hit_set_none               ; 774E
hit_pose_5B:
        .dbyt hit_set_773C               ; 7750
        .dbyt hit_set_none               ; 7752
        .dbyt hit_set_773C               ; 7754
        .dbyt hit_set_none               ; 7756
        .dbyt hit_set_773C               ; 7758
        .dbyt hit_set_none               ; 775A
hit_pose_5C:
        .dbyt hit_set_773C               ; 775C
        .dbyt hit_set_none               ; 775E
        .dbyt hit_set_773C               ; 7760
        .dbyt hit_set_none               ; 7762
        .dbyt hit_set_773C               ; 7764
        .dbyt hit_set_none               ; 7766

; Pose list that hit_pose_tbl does not refer to.
hit_pose_x7768:
        .dbyt hit_set_none               ; 7768
        .dbyt hit_set_none               ; 776A
        .dbyt hit_set_7774               ; 776C
        .dbyt hit_set_none               ; 776E
        .dbyt hit_set_7774               ; 7770
        .dbyt hit_set_none               ; 7772
hit_set_7774:
        .byte $01,$04                    ; 7774  priority 1, damage 4
        .dbyt body_box_10                ; 7776
        .dbyt attack_box_none            ; 7778
        .dbyt react_none                 ; 777A
hit_pose_63:
        .dbyt hit_set_none               ; 777C
        .dbyt hit_set_none               ; 777E
        .dbyt hit_set_7788               ; 7780
        .dbyt hit_set_none               ; 7782
        .dbyt hit_set_7788               ; 7784
        .dbyt hit_set_none               ; 7786
hit_set_7788:
        .byte $01,$04                    ; 7788  attack, damage 4; pose $63 of type 3, types 8 and up
        .dbyt body_box_10                ; 778A  body box, attack box, reactions
        .dbyt attack_box_13              ; 778C
        .dbyt react_7790                 ; 778E
react_7790:
        .byte $FF,$03,$00,$03,$01        ; 7790  anybody: from the front state 3 (dazed), reaction 0; from behind state 3 (dazed), reaction 1
        .byte $FD                        ; 7795  end of the list

; Body boxes: signed x offset (mirrored with the facing), z offset, width, height in pixels.
body_box_none:
        .byte $00,$00,$00,$00            ; 7796  no body: cannot be hit
body_box_01:
        .byte $08,$00,$20,$0C            ; 779A  x +8, z 0, 32 wide, 12 high; not used by any set
body_box_02:
        .byte $00,$10,$0C,$38            ; 779E  x +0, z 16, 12 wide, 56 high
body_box_03:
        .byte $00,$00,$0C,$38            ; 77A2  x +0, z 0, 12 wide, 56 high
body_box_04:
        .byte $00,$00,$08,$38            ; 77A6  x +0, z 0, 8 wide, 56 high
body_box_05:
        .byte $00,$10,$0C,$28            ; 77AA  x +0, z 16, 12 wide, 40 high
body_box_06:
        .byte $00,$10,$10,$28            ; 77AE  x +0, z 16, 16 wide, 40 high; not used by any set
body_box_07:
        .byte $00,$00,$08,$38            ; 77B2  x +0, z 0, 8 wide, 56 high
body_box_08:
        .byte $00,$20,$10,$10            ; 77B6  x +0, z 32, 16 wide, 16 high
body_box_09:
        .byte $00,$10,$10,$20            ; 77BA  x +0, z 16, 16 wide, 32 high
body_box_10:
        .byte $00,$00,$08,$38            ; 77BE  x +0, z 0, 8 wide, 56 high
body_box_11:
        .byte $FC,$00,$0C,$38            ; 77C2  x -4, z 0, 12 wide, 56 high
body_box_12:
        .byte $FC,$00,$08,$38            ; 77C6  x -4, z 0, 8 wide, 56 high
body_box_13:
        .byte $F8,$00,$28,$38            ; 77CA  x -8, z 0, 40 wide, 56 high
body_box_14:
        .byte $F8,$10,$10,$18            ; 77CE  x -8, z 16, 16 wide, 24 high
body_box_15:
        .byte $F8,$00,$08,$38            ; 77D2  x -8, z 0, 8 wide, 56 high
body_box_16:
        .byte $F8,$00,$10,$38            ; 77D6  x -8, z 0, 16 wide, 56 high
body_box_17:
        .byte $FA,$08,$0A,$2A            ; 77DA  x -6, z 8, 10 wide, 42 high
body_box_18:
        .byte $F8,$18,$0C,$20            ; 77DE  x -8, z 24, 12 wide, 32 high
body_box_19:
        .byte $F8,$00,$10,$20            ; 77E2  x -8, z 0, 16 wide, 32 high
body_box_20:
        .byte $F8,$00,$10,$30            ; 77E6  x -8, z 0, 16 wide, 48 high
body_box_21:
        .byte $F8,$08,$10,$18            ; 77EA  x -8, z 8, 16 wide, 24 high
body_box_22:
        .byte $F0,$10,$10,$18            ; 77EE  x -16, z 16, 16 wide, 24 high
body_box_23:
        .byte $F0,$00,$10,$38            ; 77F2  x -16, z 0, 16 wide, 56 high
body_box_24:
        .byte $F0,$18,$10,$20            ; 77F6  x -16, z 24, 16 wide, 32 high
body_box_25:
        .byte $04,$10,$10,$30            ; 77FA  x +4, z 16, 16 wide, 48 high
body_box_26:
        .byte $00,$00,$10,$40            ; 77FE  x +0, z 0, 16 wide, 64 high
body_box_27:
        .byte $00,$10,$10,$38            ; 7802  x +0, z 16, 16 wide, 56 high
body_box_28:
        .byte $FC,$18,$0C,$30            ; 7806  x -4, z 24, 12 wide, 48 high
body_box_29:
        .byte $FC,$10,$10,$30            ; 780A  x -4, z 16, 16 wide, 48 high
body_box_30:
        .byte $FC,$10,$10,$38            ; 780E  x -4, z 16, 16 wide, 56 high; not used by any set
body_box_31:
        .byte $F8,$00,$10,$48            ; 7812  x -8, z 0, 16 wide, 72 high
body_box_32:
        .byte $F8,$00,$18,$28            ; 7816  x -8, z 0, 24 wide, 40 high
body_box_33:
        .byte $F8,$00,$10,$38            ; 781A  x -8, z 0, 16 wide, 56 high
body_box_34:
        .byte $F8,$18,$10,$30            ; 781E  x -8, z 24, 16 wide, 48 high
body_box_35:
        .byte $F4,$00,$0C,$48            ; 7822  x -12, z 0, 12 wide, 72 high
body_box_36:
        .byte $F8,$18,$10,$30            ; 7826  x -8, z 24, 16 wide, 48 high
body_box_37:
        .byte $F8,$00,$10,$18            ; 782A  x -8, z 0, 16 wide, 24 high
body_box_38:
        .byte $F8,$00,$10,$38            ; 782E  x -8, z 0, 16 wide, 56 high
body_box_39:
        .byte $F4,$00,$10,$30            ; 7832  x -12, z 0, 16 wide, 48 high
body_box_40:
        .byte $00,$00,$10,$28            ; 7836  x +0, z 0, 16 wide, 40 high; not used by any set
body_box_41:
        .byte $F8,$04,$10,$20            ; 783A  x -8, z 4, 16 wide, 32 high
body_box_42:
        .byte $00,$00,$10,$38            ; 783E  x +0, z 0, 16 wide, 56 high
body_box_43:
        .byte $F4,$10,$10,$28            ; 7842  x -12, z 16, 16 wide, 40 high
body_box_44:
        .byte $00,$18,$10,$20            ; 7846  x +0, z 24, 16 wide, 32 high

; Attack boxes, same format; x is in front of the object, negative = behind it.
attack_box_none:
        .byte $00,$00,$00,$00            ; 784A  no attack
attack_box_01:
        .byte $FC,$00,$14,$38            ; 784E  x -4, z 0, 20 wide, 56 high
attack_box_02:
        .byte $0C,$30,$10,$08            ; 7852  x +12, z 48, 16 wide, 8 high
attack_box_03:
        .byte $08,$10,$0C,$0C            ; 7856  x +8, z 16, 12 wide, 12 high
attack_box_04:
        .byte $08,$28,$0E,$0E            ; 785A  x +8, z 40, 14 wide, 14 high
attack_box_05:
        .byte $DC,$20,$10,$10            ; 785E  x -36, z 32, 16 wide, 16 high
attack_box_06:
        .byte $0C,$30,$0C,$0C            ; 7862  x +12, z 48, 12 wide, 12 high
attack_box_07:
        .byte $04,$00,$08,$08            ; 7866  x +4, z 0, 8 wide, 8 high
attack_box_08:
        .byte $00,$00,$08,$10            ; 786A  x +0, z 0, 8 wide, 16 high; not used by any set
attack_box_09:
        .byte $0C,$24,$0C,$10            ; 786E  x +12, z 36, 12 wide, 16 high
attack_box_10:
        .byte $EC,$20,$0C,$08            ; 7872  x -20, z 32, 12 wide, 8 high
attack_box_11:
        .byte $10,$2C,$0C,$0C            ; 7876  x +16, z 44, 12 wide, 12 high
attack_box_12:
        .byte $08,$20,$1D,$08            ; 787A  x +8, z 32, 29 wide, 8 high
attack_box_13:
        .byte $10,$18,$14,$10            ; 787E  x +16, z 24, 20 wide, 16 high
attack_box_14:
        .byte $08,$20,$04,$08            ; 7882  x +8, z 32, 4 wide, 8 high
attack_box_15:
        .byte $08,$30,$0C,$0C            ; 7886  x +8, z 48, 12 wide, 12 high
attack_box_16:
        .byte $18,$10,$0C,$10            ; 788A  x +24, z 16, 12 wide, 16 high
attack_box_17:
        .byte $0C,$20,$1C,$0C            ; 788E  x +12, z 32, 28 wide, 12 high
attack_box_18:
        .byte $14,$1C,$0C,$08            ; 7892  x +20, z 28, 12 wide, 8 high
attack_box_19:
        .byte $0C,$28,$18,$18            ; 7896  x +12, z 40, 24 wide, 24 high
attack_box_20:
        .byte $08,$20,$30,$20            ; 789A  x +8, z 32, 48 wide, 32 high
attack_box_21:
        .byte $E0,$20,$20,$10            ; 789E  x -32, z 32, 32 wide, 16 high

; 6809 code 78A2-7931, not run: items_place (code4/items.asm)
        .byte $B6,$0A,$AE,$85,$40,$10,$26,$00,$86,$10,$8E,$79,$7B,$B6,$0B,$04
        .byte $48,$10,$AE,$A6,$F6,$0B,$05,$58,$10,$AE,$A5,$8E,$07,$5B,$A6,$A4
        .byte $81,$FF,$27,$63,$A6,$84,$85,$80,$26,$55,$A6,$A4,$97,$00,$BD,$79
        .byte $42,$24,$46,$BD,$63,$86,$86,$80,$A7,$84,$CC,$FF,$FF,$ED,$04,$CC
        .byte $00,$00,$ED,$06,$96,$00,$A7,$88,$17,$34,$20,$10,$8E,$79,$32,$84
        .byte $1F,$A6,$A6,$A7,$01,$35,$20,$6F,$02,$EC,$21,$ED,$04,$6F,$0A,$EC
        .byte $23,$ED,$06,$6F,$0B,$EC,$25,$ED,$08,$6F,$0C,$86,$05,$A7,$88,$1B
        .byte $6F,$88,$16,$6F,$88,$1F,$6F,$88,$20,$31,$A9,$00,$07,$20,$9F,$30
        .byte $88,$21,$8C,$09,$6B,$26,$9D,$B6,$0A,$AE,$8A,$40,$B7,$0A,$AE,$39

; Item type (+1) by kind 0-$0F; 0 = kind that no list contains.
item_place_types:
        .byte $0C,$00,$00,$0E,$0D,$11,$0F,$10,$00,$00,$00,$00,$00,$00,$12,$00 ; 7932

; 6809 code 7942-797A, not run: item_limit (code4/items.asm)
        .byte $81,$00,$27,$0A,$81,$04,$27,$12,$81,$03,$27,$1A,$20,$28,$B6,$0E
        .byte $39,$81,$02,$24,$21,$7C,$0E,$39,$20,$18,$B6,$0E,$3A,$81,$02,$24
        .byte $15,$7C,$0E,$3A,$20,$0C,$B6,$0E,$3B,$81,$02,$24,$09,$7C,$0E,$3B
        .byte $20,$00,$1A,$01,$20,$02,$1C,$FE,$39

; By mission 0-2, then by section. No entry for mission 3.
item_place_tbl:
        .dbyt item_places_m0             ; 797B
        .dbyt item_places_m1             ; 797D
        .dbyt item_places_m2             ; 797F
item_places_m0:
        .dbyt items_m0_0                 ; 7981
        .dbyt items_m0_1                 ; 7983
        .dbyt items_m0_2                 ; 7985
item_places_m1:
        .dbyt items_m1_0                 ; 7987
        .dbyt items_m1_1                 ; 7989
item_places_m2:
        .dbyt items_m2_0                 ; 798B
        .dbyt items_m2_1                 ; 798D
        .dbyt items_m2_2                 ; 798F
        .dbyt items_m2_3                 ; 7991
        .dbyt items_m2_4                 ; 7993
        .dbyt items_m2_5                 ; 7995
        .dbyt items_m2_6                 ; 7997

; Lists: kind, then x, y, z; $FF ends. The bytes $7999-$799C are also what mission 3 reads as pointers.
items_m0_0:
        .byte $FF                        ; 7999
items_m0_1:
        .byte $FF                        ; 799A
items_m0_2:
        .byte $00                        ; 799B  oil drum at x $0455, y $0139, z $0100
        .dbyt $0455,$0139,$0100          ; 799C
        .byte $00                        ; 79A2  oil drum at x $04C1, y $011D, z $0100
        .dbyt $04C1,$011D,$0100          ; 79A3
        .byte $FF                        ; 79A9
items_m1_0:
        .byte $04                        ; 79AA  box at x $05A2, y $0135, z $0100
        .dbyt $05A2,$0135,$0100          ; 79AB
        .byte $FF                        ; 79B1
items_m1_1:
        .byte $04                        ; 79B2  box at x $07A4, y $0120, z $01C0
        .dbyt $07A4,$0120,$01C0          ; 79B3
        .byte $FF                        ; 79B9
items_m2_0:
        .byte $00                        ; 79BA  oil drum at x $0953, y $00A3, z $0100
        .dbyt $0953,$00A3,$0100          ; 79BB
        .byte $FF                        ; 79C1
items_m2_1:
        .byte $FF                        ; 79C2
items_m2_2:
        .byte $FF                        ; 79C3
items_m2_3:
        .byte $03                        ; 79C4  rock at x $1098, y $00B2, z $0100
        .dbyt $1098,$00B2,$0100          ; 79C5
        .byte $03                        ; 79CB  rock at x $10D0, y $00D0, z $0100
        .dbyt $10D0,$00D0,$0100          ; 79CC
        .byte $FF                        ; 79D2
items_m2_4:
        .byte $03                        ; 79D3  rock at x $129A, y $00E7, z $0130
        .dbyt $129A,$00E7,$0130          ; 79D4
        .byte $03                        ; 79DA  rock at x $1364, y $00FD, z $0130
        .dbyt $1364,$00FD,$0130          ; 79DB
        .byte $03                        ; 79E1  rock at x $13A6, y $0119, z $0130
        .dbyt $13A6,$0119,$0130          ; 79E2
        .byte $FF                        ; 79E8
items_m2_5:
        .byte $FF                        ; 79E9
items_m2_6:
        .byte $FF                        ; 79EA

; 6809 code 79EB-7B0C, not run: items_check (code5/items.asm), item_check (code5/items.asm)
        .byte $34,$76,$10,$8E,$07,$5B,$A6,$A4,$2A,$7F,$34,$10,$8E,$7B,$0D,$A6
        .byte $A8,$17,$84,$1F,$A6,$86,$35,$10,$26,$6F,$A6,$22,$84,$7F,$81,$7F
        .byte $27,$67,$A6,$A8,$1B,$84,$7F,$81,$03,$27,$5E,$DC,$3C,$10,$A3,$24
        .byte $24,$57,$C3,$01,$00,$10,$A3,$24,$25,$4F,$A6,$A8,$17,$84,$3F,$81
        .byte $0E,$26,$10,$A6,$22,$84,$7F,$81,$13,$27,$08,$A6,$A8,$1D,$84,$3F
        .byte $A7,$A8,$1D,$86,$01,$97,$00,$8E,$03,$A2,$A6,$84,$84,$C0,$81,$C0
        .byte $26,$03,$BD,$7A,$81,$86,$01,$97,$00,$8E,$04,$00,$A6,$84,$84,$C0
        .byte $81,$C0,$26,$03,$BD,$7A,$81,$86,$02,$97,$00,$8E,$04,$5E,$BD,$7A
        .byte $81,$30,$88,$55,$8C,$07,$5B,$26,$F5,$31,$A8,$21,$10,$8C,$09,$6B
        .byte $10,$26,$FF,$72,$35,$F6,$A6,$84,$10,$2A,$00,$85,$84,$C0,$81,$C0
        .byte $10,$26,$00,$7D,$A6,$A8,$17,$84,$1F,$34,$20,$10,$8E,$7B,$0D,$A6
        .byte $A6,$35,$20,$26,$6C,$DC,$3C,$10,$A3,$04,$24,$65,$C3,$01,$30,$10
        .byte $A3,$04,$25,$5D,$96,$00,$27,$08,$10,$AC,$88,$1F,$27,$53,$20,$09
        .byte $A6,$88,$1B,$84,$7F,$81,$03,$27,$48,$BD,$7D,$14,$24,$43,$BD,$7D
        .byte $92,$25,$05,$BD,$7C,$AA,$20,$39,$BD,$7B,$2D,$A6,$88,$34,$2A,$31
        .byte $A6,$88,$34,$84,$FD,$A7,$88,$34,$A6,$A8,$34,$84,$FE,$A7,$A8,$34
        .byte $E6,$A8,$1B,$C4,$7F,$C1,$02,$26,$08,$A6,$A8,$34,$8A,$01,$A7,$A8
        .byte $34,$34,$20,$10,$8E,$7B,$21,$A6,$88,$34,$AA,$A5,$A7,$88,$34,$35
        .byte $20,$39

; By item kind 0-$13: not 0 = takes no part (lift 1, roller 2, effect 8, wall $0A, door panels $0C and $0D, pictures $10 up).
item_skip_tbl:
        .byte $00,$FF,$FF,$00,$00,$00,$00,$00,$FF,$00,$FF,$00,$FF,$FF,$00,$00 ; 7B0D
        .byte $FF,$FF,$FF,$FF            ; 7B1D

; By item state 0-$0B: b1 for +$34 of the object = the item moves (1 ejected, 2 thrown, 6 rolling, 7 rebound).
item_moving_tbl:
        .byte $00,$02,$02,$00,$00,$00,$02,$02,$00,$00,$00,$00 ; 7B21

; 6809 code 7B2D-7B4D, not run: item_contact (code5/items.asm)
        .byte $34,$30,$10,$9F,$0E,$A6,$A8,$1B,$84,$7F,$81,$05,$26,$05,$BD,$7C
        .byte $9A,$20,$0C,$A6,$A8,$17,$84,$1F,$48,$10,$8E,$7B,$4E,$AD,$B6,$35
        .byte $B0

; By item kind 0-$0F. no_event = kinds that never come here.
item_contact_tbl:
        .dbyt $7B6E                      ; 7B4E  item_contact_0  0 oil drum
        .dbyt $7C99                      ; 7B50  no_event  1 lift
        .dbyt $7C99                      ; 7B52  no_event  2 roller
        .dbyt $7B77                      ; 7B54  item_contact_3  3 rock
        .dbyt $7B80                      ; 7B56  item_contact_4  4 box
        .dbyt $7B89                      ; 7B58  item_contact_5  5 dynamite
        .dbyt $7BB4                      ; 7B5A  item_contact_6  6 knife
        .dbyt $7BC9                      ; 7B5C  item_contact_7  7 bat, hits through the pose of its owner
        .dbyt $7C99                      ; 7B5E  no_event  8 short effect
        .dbyt $7BD9                      ; 7B60  item_contact_9  9 statue with spear
        .dbyt $7C99                      ; 7B62  no_event  $0A breaking wall
        .dbyt $7BEF                      ; 7B64  item_contact_B  $0B stone block out of the wall
        .dbyt $7C99                      ; 7B66  no_event  $0C door panel
        .dbyt $7C99                      ; 7B68  no_event  $0D lift door
        .dbyt $7C05                      ; 7B6A  item_contact_E  $0E whip
        .dbyt $7C66                      ; 7B6C  item_contact_F  $0F bullet

; 6809 code 7B6E-7E2F, not run: item_contact_0 (code5/items.asm), item_contact_3 (code5/items.asm), item_contact_4 (code5/items.asm), item_contact_5
; (code5/items.asm), item_contact_6 (code5/items.asm), item_contact_7 (code5/items.asm), item_contact_9 (code5/items.asm), item_contact_B
; (code5/items.asm), item_contact_E (code5/items.asm), item_contact_F (code5/items.asm), set_hit_pending (code5/items.asm), no_event (code0/items.asm),
; set_item_touched (code5/items.asm), item_hit_in_flight (code5/items.asm), item_boxes (code5/items.asm), item_overlap (code5/items.asm)
        .byte $86,$06,$A7,$88,$20,$BD,$7C,$9A,$39,$86,$06,$A7,$88,$20,$BD,$7C
        .byte $9A,$39,$86,$05,$A7,$88,$20,$BD,$7C,$9A,$39,$10,$9E,$0E,$A6,$A8
        .byte $1B,$84,$7F,$81,$01,$27,$1E,$81,$04,$26,$17,$86,$20,$A7,$88,$20
        .byte $86,$01,$A7,$88,$23,$86,$01,$A7,$88,$22,$86,$10,$A7,$88,$25,$BD
        .byte $7C,$90,$BD,$7C,$9A,$39,$10,$9E,$0E,$A6,$A8,$1B,$84,$7F,$81,$01
        .byte $27,$08,$86,$10,$A7,$88,$20,$BD,$7C,$9A,$39,$10,$9E,$0E,$A6,$A8
        .byte $1B,$84,$7F,$81,$05,$26,$03,$BD,$7C,$9A,$39,$86,$20,$A7,$88,$20
        .byte $86,$07,$A7,$88,$22,$86,$01,$A7,$88,$23,$BD,$7C,$90,$BD,$7C,$9A
        .byte $39,$86,$14,$A7,$88,$20,$86,$07,$A7,$88,$22,$86,$01,$A7,$88,$23
        .byte $BD,$7C,$90,$BD,$7C,$9A,$39,$10,$9E,$0E,$A6,$A8,$1B,$84,$7F,$81
        .byte $05,$27,$51,$81,$00,$26,$50,$A6,$22,$84,$7F,$81,$13,$26,$48,$A6
        .byte $01,$84,$3F,$81,$08,$24,$0A,$C6,$03,$E7,$88,$23,$6C,$88,$25,$20
        .byte $05,$86,$01,$A7,$88,$23,$86,$03,$A7,$88,$20,$86,$00,$A7,$88,$22
        .byte $34,$30,$AE,$A8,$1F,$A6,$01,$81,$01,$22,$12,$A6,$A8,$1D,$2B,$0D
        .byte $86,$0B,$BD,$42,$D3,$A6,$A8,$1D,$8A,$80,$A7,$A8,$1D,$35,$30,$BD
        .byte $7C,$90,$26,$03,$BD,$7C,$9A,$39,$10,$9E,$0E,$A6,$01,$84,$3F,$81
        .byte $01,$22,$1E,$A6,$22,$84,$7F,$81,$00,$26,$16,$A6,$88,$1F,$A7,$88
        .byte $20,$86,$01,$A7,$88,$23,$86,$01,$A7,$88,$22,$BD,$7C,$90,$BD,$7C
        .byte $9A,$39,$A6,$88,$15,$8A,$01,$A7,$88,$15,$39,$39,$10,$9E,$0E,$A6
        .byte $88,$34,$8A,$80,$A7,$88,$34,$10,$AF,$88,$35,$39,$96,$00,$81,$01
        .byte $26,$61,$A6,$A8,$17,$84,$1F,$81,$06,$26,$58,$A6,$A8,$1B,$84,$7F
        .byte $81,$02,$26,$4F,$E6,$02,$C4,$7F,$C1,$19,$27,$0E,$C1,$1F,$27,$0A
        .byte $C1,$37,$27,$06,$C1,$3A,$27,$02,$20,$39,$34,$20,$58,$4F,$10,$8E
        .byte $6E,$E0,$10,$AE,$AB,$10,$AE,$A4,$10,$AE,$24,$EC,$A1,$97,$07,$D7
        .byte $09,$CC,$00,$06,$97,$08,$D7,$0B,$EC,$A1,$97,$0A,$D7,$0C,$35,$20
        .byte $BD,$7D,$92,$24,$0E,$86,$01,$A7,$A8,$1B,$86,$90,$BD,$44,$CD,$1A
        .byte $01,$20,$02,$1C,$FE,$39,$34,$70,$CE,$7E,$30,$A6,$A8,$17,$84,$1F
        .byte $48,$EE,$C6,$4F,$E6,$22,$C4,$7F,$C1,$7F,$27,$64,$58,$49,$EE,$CB
        .byte $A6,$C0,$97,$01,$A6,$C0,$97,$02,$A6,$C0,$97,$03,$A6,$C0,$97,$04
        .byte $A6,$C0,$97,$05,$A6,$C0,$97,$06,$E6,$02,$C4,$7F,$C1,$7F,$27,$40
        .byte $58,$4F,$CE,$6E,$E0,$EE,$CB,$11,$83,$6F,$DE,$27,$33,$34,$20,$10
        .byte $8E,$6A,$76,$A6,$01,$A6,$A6,$48,$35,$20,$EE,$C6,$11,$83,$6F,$EA
        .byte $27,$1E,$EE,$42,$A6,$C0,$97,$07,$86,$00,$97,$08,$A6,$C0,$97,$09
        .byte $A6,$C0,$97,$0A,$86,$04,$97,$0B,$A6,$C0,$97,$0C,$1A,$01,$20,$02
        .byte $1C,$FE,$35,$F0,$96,$01,$D6,$04,$34,$10,$1F,$21,$BD,$6E,$6F,$35
        .byte $10,$FD,$0A,$7A,$96,$07,$D6,$0A,$BD,$6E,$6F,$FD,$0A,$87,$FC,$0A
        .byte $7A,$10,$B3,$0A,$87,$25,$0C,$FC,$0A,$7A,$B3,$0A,$87,$D1,$0A,$22
        .byte $6E,$20,$0A,$FC,$0A,$87,$B3,$0A,$7A,$D1,$04,$22,$62,$D6,$02,$1D
        .byte $E3,$26,$FD,$0A,$7C,$D6,$08,$1D,$E3,$06,$FD,$0A,$89,$FC,$0A,$7C
        .byte $10,$B3,$0A,$89,$25,$0C,$FC,$0A,$7C,$B3,$0A,$89,$D1,$0B,$22,$3F
        .byte $20,$0A,$FC,$0A,$89,$B3,$0A,$7C,$D1,$05,$22,$33,$D6,$03,$1D,$E3
        .byte $28,$FD,$0A,$7C,$D6,$09,$1D,$E3,$08,$FD,$0A,$89,$FC,$0A,$7C,$10
        .byte $B3,$0A,$89,$25,$0C,$FC,$0A,$7C,$B3,$0A,$89,$D1,$0C,$22,$10,$20
        .byte $0A,$FC,$0A,$89,$B3,$0A,$7C,$D1,$06,$22,$04,$1A,$01,$20,$02,$1C
        .byte $FE,$39

; Item boxes by kind and pose. Box: signed offsets x, y, z, sizes x, y, z. All sizes 0 = no contact in this pose.
item_box_tbl:
        .dbyt item_box_kind0             ; 7E30
        .dbyt item_box_kind1             ; 7E32
        .dbyt item_box_kind1             ; 7E34
        .dbyt item_box_kind1             ; 7E36
        .dbyt item_box_kind4             ; 7E38
        .dbyt item_box_kind5             ; 7E3A
        .dbyt item_box_kind6             ; 7E3C
        .dbyt item_box_kind7             ; 7E3E
        .dbyt item_box_kind8             ; 7E40
        .dbyt item_box_kind8             ; 7E42
        .dbyt item_box_kindA             ; 7E44
        .dbyt item_box_kindA             ; 7E46
        .dbyt item_box_kindC             ; 7E48
        .dbyt item_box_kindC             ; 7E4A
        .dbyt item_box_kindC             ; 7E4C
        .dbyt item_box_kindF             ; 7E4E

; Oil drum (kind 0): box by pose, poses 0-$F.
item_box_kind0:
        .dbyt item_box_none              ; 7E50
        .dbyt item_box_none              ; 7E52
        .dbyt item_box_none              ; 7E54
        .dbyt item_box_none              ; 7E56
        .dbyt item_box_7E76              ; 7E58
        .dbyt item_box_7E76              ; 7E5A
        .dbyt item_box_7E76              ; 7E5C
        .dbyt item_box_7E76              ; 7E5E
        .dbyt item_box_7E76              ; 7E60
        .dbyt item_box_7E76              ; 7E62
        .dbyt item_box_7E76              ; 7E64
        .dbyt item_box_7E76              ; 7E66
        .dbyt item_box_7E76              ; 7E68
        .dbyt item_box_7E76              ; 7E6A
        .dbyt item_box_7E7C              ; 7E6C
        .dbyt item_box_7E82              ; 7E6E
item_box_none:
        .byte $00,$00,$00,$00,$00,$00    ; 7E70  no box
item_box_7E76:
        .byte $FE,$F0,$FE,$18,$30,$18    ; 7E76
item_box_7E7C:
        .byte $E0,$00,$00,$20,$14,$14    ; 7E7C
item_box_7E82:
        .byte $F0,$00,$08,$18,$14,$20    ; 7E82

; Lift, roller and rock (kinds 1-3): box by pose, poses 0-4; used for the rock only.
item_box_kind1:
        .dbyt item_box_7E92              ; 7E88
        .dbyt item_box_7E92              ; 7E8A
        .dbyt item_box_7E92              ; 7E8C
        .dbyt item_box_none              ; 7E8E
        .dbyt item_box_7E92              ; 7E90
item_box_7E92:
        .byte $FE,$FA,$FE,$16,$1C,$16    ; 7E92

; Box (kind 4): box by pose, poses 0-5.
item_box_kind4:
        .dbyt item_box_7EA4              ; 7E98
        .dbyt item_box_none              ; 7E9A
        .dbyt item_box_7EA4              ; 7E9C
        .dbyt item_box_7EA4              ; 7E9E
        .dbyt item_box_7EA4              ; 7EA0
        .dbyt item_box_none              ; 7EA2
item_box_7EA4:
        .byte $FE,$EE,$FE,$16,$34,$16    ; 7EA4

; Dynamite (kind 5): box by pose, poses 0-$1E; $1A-$1E = explosion.
item_box_kind5:
        .dbyt item_box_none              ; 7EAA
        .dbyt item_box_none              ; 7EAC
        .dbyt item_box_none              ; 7EAE
        .dbyt item_box_none              ; 7EB0
        .dbyt item_box_none              ; 7EB2
        .dbyt item_box_none              ; 7EB4
        .dbyt item_box_none              ; 7EB6
        .dbyt item_box_none              ; 7EB8
        .dbyt item_box_none              ; 7EBA
        .dbyt item_box_none              ; 7EBC
        .dbyt item_box_none              ; 7EBE
        .dbyt item_box_none              ; 7EC0
        .dbyt item_box_none              ; 7EC2
        .dbyt item_box_none              ; 7EC4
        .dbyt item_box_none              ; 7EC6
        .dbyt item_box_none              ; 7EC8
        .dbyt item_box_none              ; 7ECA
        .dbyt item_box_none              ; 7ECC
        .dbyt item_box_none              ; 7ECE
        .dbyt item_box_none              ; 7ED0
        .dbyt item_box_none              ; 7ED2
        .dbyt item_box_none              ; 7ED4
        .dbyt item_box_7EE8              ; 7ED6
        .dbyt item_box_none              ; 7ED8
        .dbyt item_box_none              ; 7EDA
        .dbyt item_box_none              ; 7EDC
        .dbyt item_box_7EEE              ; 7EDE
        .dbyt item_box_7EEE              ; 7EE0
        .dbyt item_box_7EEE              ; 7EE2
        .dbyt item_box_7EEE              ; 7EE4
        .dbyt item_box_7EEE              ; 7EE6
item_box_7EE8:
        .byte $FA,$FC,$00,$0C,$08,$06    ; 7EE8  lying stick
item_box_7EEE:
        .byte $F1,$F1,$F1,$1E,$1E,$1E    ; 7EEE  explosion: 30 pixels each way

; Knife (kind 6): box by pose, poses 0-$18; $11-$15 = flying and lying.
item_box_kind6:
        .dbyt item_box_none              ; 7EF4
        .dbyt item_box_none              ; 7EF6
        .dbyt item_box_none              ; 7EF8
        .dbyt item_box_none              ; 7EFA
        .dbyt item_box_none              ; 7EFC
        .dbyt item_box_none              ; 7EFE
        .dbyt item_box_none              ; 7F00
        .dbyt item_box_none              ; 7F02
        .dbyt item_box_none              ; 7F04
        .dbyt item_box_none              ; 7F06
        .dbyt item_box_none              ; 7F08
        .dbyt item_box_none              ; 7F0A
        .dbyt item_box_none              ; 7F0C
        .dbyt item_box_none              ; 7F0E
        .dbyt item_box_none              ; 7F10
        .dbyt item_box_none              ; 7F12
        .dbyt item_box_none              ; 7F14
        .dbyt item_box_7F26              ; 7F16
        .dbyt item_box_7F26              ; 7F18
        .dbyt item_box_7F26              ; 7F1A
        .dbyt item_box_7F26              ; 7F1C
        .dbyt item_box_7F26              ; 7F1E
        .dbyt item_box_none              ; 7F20
        .dbyt item_box_none              ; 7F22
        .dbyt item_box_none              ; 7F24
item_box_7F26:
        .byte $FA,$FA,$FE,$0C,$0C,$08    ; 7F26

; Bat (kind 7): box by pose, poses 0-$F; $0A = lying.
item_box_kind7:
        .dbyt item_box_none              ; 7F2C
        .dbyt item_box_none              ; 7F2E
        .dbyt item_box_none              ; 7F30
        .dbyt item_box_none              ; 7F32
        .dbyt item_box_none              ; 7F34
        .dbyt item_box_none              ; 7F36
        .dbyt item_box_none              ; 7F38
        .dbyt item_box_none              ; 7F3A
        .dbyt item_box_none              ; 7F3C
        .dbyt item_box_none              ; 7F3E
        .dbyt item_box_7F4C              ; 7F40
        .dbyt item_box_none              ; 7F42
        .dbyt item_box_none              ; 7F44
        .dbyt item_box_none              ; 7F46
        .dbyt item_box_none              ; 7F48
        .dbyt item_box_none              ; 7F4A
item_box_7F4C:
        .byte $F4,$FC,$00,$18,$08,$08    ; 7F4C

; Kinds 8 and 9: box by pose, poses 0-2; statue with the spear out = pose 1.
item_box_kind8:
        .dbyt item_box_none              ; 7F52
        .dbyt item_box_7F58              ; 7F54
        .dbyt item_box_none              ; 7F56
item_box_7F58:
        .byte $90,$F0,$B0,$18,$18,$10    ; 7F58  spear: x -112 to -88, mirrored with the facing

; Kinds $0A and $0B: box by pose, poses 0-6; the stone block grows out of the wall.
item_box_kindA:
        .dbyt item_box_none              ; 7F5E
        .dbyt item_box_none              ; 7F60
        .dbyt item_box_7F6C              ; 7F62
        .dbyt item_box_7F72              ; 7F64
        .dbyt item_box_7F78              ; 7F66
        .dbyt item_box_7F7E              ; 7F68
        .dbyt item_box_7F84              ; 7F6A
item_box_7F6C:
        .byte $10,$F8,$DB,$14,$0C,$25    ; 7F6C
item_box_7F72:
        .byte $14,$F0,$DB,$14,$14,$25    ; 7F72
item_box_7F78:
        .byte $18,$E8,$DB,$14,$1C,$25    ; 7F78
item_box_7F7E:
        .byte $1C,$E0,$DB,$14,$24,$25    ; 7F7E
item_box_7F84:
        .byte $20,$D8,$DB,$14,$2C,$25    ; 7F84

; Kinds $0C-$0E: box by pose, poses 0-$16; whip stretched out = $13, lying = $16.
item_box_kindC:
        .dbyt item_box_none              ; 7F8A
        .dbyt item_box_none              ; 7F8C
        .dbyt item_box_none              ; 7F8E
        .dbyt item_box_none              ; 7F90
        .dbyt item_box_none              ; 7F92
        .dbyt item_box_none              ; 7F94
        .dbyt item_box_none              ; 7F96
        .dbyt item_box_none              ; 7F98
        .dbyt item_box_none              ; 7F9A
        .dbyt item_box_none              ; 7F9C
        .dbyt item_box_none              ; 7F9E
        .dbyt item_box_none              ; 7FA0
        .dbyt item_box_none              ; 7FA2
        .dbyt item_box_none              ; 7FA4
        .dbyt item_box_none              ; 7FA6
        .dbyt item_box_none              ; 7FA8
        .dbyt item_box_none              ; 7FAA
        .dbyt item_box_none              ; 7FAC
        .dbyt item_box_none              ; 7FAE
        .dbyt item_box_7FBE              ; 7FB0
        .dbyt item_box_none              ; 7FB2
        .dbyt item_box_none              ; 7FB4
        .dbyt item_box_7FB8              ; 7FB6
item_box_7FB8:
        .byte $F4,$FC,$00,$18,$08,$08    ; 7FB8
item_box_7FBE:
        .byte $F6,$FD,$00,$0F,$05,$16    ; 7FBE  lash

; Bullet (kind $0F): box by pose, poses 0-8; only the flying bullet has one.
item_box_kindF:
        .dbyt item_box_7FD6              ; 7FC4
        .dbyt item_box_none              ; 7FC6
        .dbyt item_box_none              ; 7FC8
        .dbyt item_box_none              ; 7FCA
        .dbyt item_box_none              ; 7FCC
        .dbyt item_box_none              ; 7FCE
        .dbyt item_box_none              ; 7FD0
        .dbyt item_box_none              ; 7FD2
        .dbyt item_box_none              ; 7FD4
item_box_7FD6:
        .byte $FC,$FC,$FC,$08,$08,$08    ; 7FD6

; End of the data of the bank; no code reads this byte.
        .byte $DC                        ; 7FDC
        .res 35,$00                      ; 7FDD
